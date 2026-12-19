#include <gfx/model.h>
#include <gfx/accelerationstructures.h>
#include <gfx/bvh.h>
#include <gfx/emitters.h>
#include <gfx/asset.h>

#include <asset/shaders/vertex.h>
#include <gfx/shaders/types/gi.h>
#include <gfx/shaders/types/materials.h>
#include <gfx/shaders/types/slots.h>

#include <core/application.h>
#include <core/file.h>
#include <core/math.h>
#include <core/profiling.h>

#include <glm/glm.hpp>
#include <glm/gtc/matrix_transform.hpp>
#include <glm/gtc/type_ptr.hpp>

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <format>
#include <limits>
#include <optional>
#include <print>
#include <span>
#include <string>
#include <utility>
#include <vector>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

// what moves, from the nodes' world transforms: the linked instances' transforms, written at their instance index with
// their inverse transposes, as ModelInstance in gfx/shaders/types/materials.h; collapsed to a point where their node
// isn't visible, if visible isn't empty
static void WriteInstances(
	const SceneAnimationData& data, std::span<const SceneMatrix> worlds, std::span<const uint8_t> visible, std::span<std::byte> modelInstances)
{
	ZoneScopedN("gfx::WriteInstances");

	for (const auto& link : data.instanceLinks)
	{
		if (link.node >= worlds.size() || (link.instance + 1) * sizeof(ModelInstance) > modelInstances.size())
			continue;
		// hidden: collapsed to a point, which draws nothing
		auto transform = !visible.empty() && link.node < visible.size() && visible[link.node] == 0
							 ? glm::mat4(0.0F)
							 : worlds[link.node] * link.local;
		auto inverseTranspose = transform == glm::mat4(0.0F) ? transform : glm::transpose(glm::inverse(transform));
		ModelInstance instance;
		std::memcpy(&instance.modelTransform[0][0], glm::value_ptr(transform), sizeof(SceneMatrix));
		std::memcpy(&instance.inverseTransposeModelTransform[0][0], glm::value_ptr(inverseTranspose), sizeof(SceneMatrix));
		std::memcpy(modelInstances.data() + (link.instance * sizeof(ModelInstance)), &instance, sizeof(ModelInstance));
	}
}

Model::Model(
	ModelDesc&& desc,
	ModelBuffers&& buffers,
	const Upload& upload,
	std::unique_ptr<bvh::Moving>&& movingBvh,
	std::unique_ptr<bvh::Moving>&& movingGlass,
	std::unique_ptr<emitters::Moving>&& movingEmitters,
	std::optional<ModelRayQueries>&& rayQueries) noexcept
	: myDesc(std::move(desc))
	, myFramedBounds(myDesc.bounds)
	, myBuffers(std::move(buffers))
	, myUpload(upload)
	, myMovingBvh(std::move(movingBvh))
	, myMovingGlass(std::move(movingGlass))
	, myMovingEmitters(std::move(movingEmitters))
	, myJoints(myDesc.animation.jointCount > 0 ? RestJoints(myDesc.animation) : std::vector<SceneMatrix>{})
	, myPointerValues(myDesc.animation.pointerDefaults)
	, myLights(myDesc.lights)
	, myCameras(myDesc.cameras)
{
	// of the buffers where the model keeps them (the structures name them)
	if (rayQueries)
		myAccelerationStructures = std::make_unique<AccelerationStructures>(
			myBuffers.index.GetDevice(),
			myDesc.name,
			AccelerationStructures::Inputs{
				.vertices = &myBuffers.vertex,
				.vertexStride = sizeof(VertexP3fN3fTa4fT014fC4f),
				.vertexCount = myDesc.vertexCount,
				.indices = &myBuffers.index,
				.transforms = &myBuffers.bvhTransforms,
				.staticGeometries = std::move(rayQueries->staticGeometries),
				.movingCorners = myBuffers.bvhMovingTriangles,
				.movingGeometries = std::move(rayQueries->movingGeometries),
				.glassGeometries = std::move(rayQueries->glassGeometries),
				.movingGlassGeometries = std::move(rayQueries->movingGlassGeometries)});
}

// writes the moving BVH as placed to a frame's buffers (see bvh::Moving)
static void WriteMovingBvh(const bvh::Moving& moving, Buffer& nodes, Buffer& triangles)
{
	auto nodeMemory = nodes.Map();
	auto triangleMemory = triangles.Map();
	moving.Write(nodeMemory, triangleMemory);
	for (auto* buffer : {&nodes, &triangles})
	{
		buffer->Flush(0, buffer->GetDesc().size);
		buffer->Unmap();
	}
}

// writes the emitters that move where a frame puts them (its joint matrices, morph weights and instances) to its buffers of
// the emitters and their tree (see emitters::Moving)
static void WriteMovingEmitters(
	const emitters::Moving& moving, std::span<const SceneMatrix> joints, std::span<const float> morphWeights, std::span<const ModelInstance> instances,
	Buffer& triangles, Buffer& nodes)
{
	auto triangleMemory = triangles.Map();
	auto nodeMemory = nodes.Map();
	moving.Write(joints, morphWeights, instances, triangleMemory, nodeMemory);
	for (auto* buffer : {&triangles, &nodes})
	{
		buffer->Flush(0, buffer->GetDesc().size);
		buffer->Unmap();
	}
}

// writes what moves as placed to a frame's buffer of its corners, for the device's ray queries (see AccelerationStructures):
// the opaque surfaces' (moving, if any), then the transmissive surfaces' (glass, if any)
static void WriteMovingRayQueryCorners(const bvh::Moving* moving, const bvh::Moving* glass, Buffer& corners)
{
	auto memory = corners.Map();
	size_t opaque = moving != nullptr ? moving->CornerCount() * sizeof(glm::vec4) : 0;
	if (moving != nullptr)
		moving->WriteRayQueryCorners(memory);
	if (glass != nullptr)
		glass->WriteRayQueryCorners(memory.subspan(opaque));
	corners.Flush(0, corners.GetDesc().size);
	corners.Unmap();
}

bool Model::AnimatesLights() const noexcept
{
	const auto& animation = myDesc.animation;
	return !animation.lightLinks.empty() ||
		   std::ranges::any_of(animation.pointerTargets, [](const auto& target) { return target.kind == ScenePointerTarget::Kind::kLight; });
}

bool Model::AnimatesCameras() const noexcept
{
	return std::ranges::any_of(myDesc.cameras, &SceneCamera::animated);
}

std::vector<const Buffer*> Model::GetUploadedBuffers() const
{
	std::vector<const Buffer*> buffers{&myBuffers.index, &myBuffers.vertex};
	if (myBuffers.skin.IsValid())
		buffers.push_back(&myBuffers.skin);
	if (myBuffers.morphDeltas.IsValid())
		buffers.push_back(&myBuffers.morphDeltas);
	if (myBuffers.instances.size() == 1)
		buffers.push_back(&myBuffers.instances.front());
	for (const auto* bvh : {&myBuffers.bvhNodes, &myBuffers.bvhTriangles, &myBuffers.bvhTransforms})
		if (bvh->IsValid())
			buffers.push_back(bvh);
	// (the emitters' where none moves: else host visible, per frame)
	for (const auto* emitters : {&myBuffers.emitters, &myBuffers.emitterTree})
		if (emitters->size() == 1)
			buffers.push_back(&emitters->front());
	return buffers;
}

void Model::Animate(size_t frameIndex, const ScenePose& pose, const ScenePose& from, float weight, bool placeBvh, std::span<const ScenePlacement> bodies)
{
	ZoneScopedN("gfx::Model::Animate");

	if (myDesc.animation.Empty() || frameIndex >= myBuffers.instances.size() || frameIndex >= myBuffers.joints.size())
		return;

	auto worlds = EvaluateNodes(myDesc.animation, pose, from, weight, bodies);
	if (!myDesc.animation.pointerTargets.empty())
		myPointerValues = EvaluatePointers(myDesc.animation, pose, from, weight);
	auto visible = NodeVisibility(myDesc.animation, myPointerValues);

	if (!myJoints.empty())
		WriteJoints(myDesc.animation, worlds, myJoints);
	// the lights' values, then where their nodes put them
	if (AnimatesLights())
	{
		myLights = myDesc.lights;
		ApplyLightPointers(myDesc.animation, myPointerValues, myLights);
		if (!myDesc.animation.lightLinks.empty())
		{
			auto rest = myLights;
			WriteLights(myDesc.animation, worlds, visible, rest, myLights);
		}
	}
	if (AnimatesCameras())
	{
		myCameras = myDesc.cameras;
		ApplyCameraPointers(myDesc.animation, myPointerValues, myCameras);
		WriteCameras(worlds, myCameras);
	}

	auto& instances = myBuffers.instances[frameIndex];
	auto instanceMemory = instances.Map();
	WriteInstances(myDesc.animation, worlds, visible, instanceMemory);
	instances.Flush(0, instanceMemory.size());
	// the moving BVH and the emitters that move read the frame's instances
	std::vector<ModelInstance> placed;
	if (((myMovingBvh || myMovingGlass) && placeBvh) || myMovingEmitters)
	{
		placed.resize(myDesc.instances.size());
		std::memcpy(placed.data(), instanceMemory.data(), placed.size() * sizeof(ModelInstance));
	}
	instances.Unmap();

	auto& joints = myBuffers.joints[frameIndex];
	auto jointMemory = joints.Map();
	std::memcpy(jointMemory.data(), myJoints.data(), std::min(jointMemory.size(), myJoints.size() * sizeof(SceneMatrix)));
	joints.Flush(0, jointMemory.size());
	joints.Unmap();

	std::vector<float> weights;
	if (!myDesc.animation.morphs.empty() && frameIndex < myBuffers.morphWeights.size())
	{
		weights = EvaluateWeights(myDesc.animation, myDesc.morphWeights, pose, from, weight);
		auto& weightBuffer = myBuffers.morphWeights[frameIndex];
		auto weightMemory = weightBuffer.Map();
		std::memcpy(weightMemory.data(), weights.data(), std::min(weightMemory.size(), weights.size() * sizeof(float)));
		weightBuffer.Flush(0, weightMemory.size());
		weightBuffer.Unmap();
	}

	// what moves, where the frame puts it, for the rays (placeBvh: while they trace it), and the glass that moves, for the
	// device's ray queries' paths through the glass
	if ((myMovingBvh || myMovingGlass) && placeBvh && frameIndex < myBuffers.bvhMovingTriangles.size())
	{
		auto morphWeights = weights.empty() ? std::span<const float>(myDesc.morphWeights) : std::span<const float>(weights);
		for (auto* moving : {myMovingBvh.get(), myMovingGlass.get()})
			if (moving != nullptr)
				moving->Place(myJoints, morphWeights, placed);
		if (myAccelerationStructures)
			WriteMovingRayQueryCorners(myMovingBvh.get(), myMovingGlass.get(), myBuffers.bvhMovingTriangles[frameIndex]);
		else if (myMovingBvh)
			WriteMovingBvh(*myMovingBvh, myBuffers.bvhMovingNodes[frameIndex], myBuffers.bvhMovingTriangles[frameIndex]);
	}

	// the emitters that move, where the frame puts them, and their tree (see emitters::Moving)
	if (myMovingEmitters && frameIndex < myBuffers.emitters.size())
	{
		auto morphWeights = weights.empty() ? std::span<const float>(myDesc.morphWeights) : std::span<const float>(weights);
		WriteMovingEmitters(*myMovingEmitters, myJoints, morphWeights, placed, myBuffers.emitters[frameIndex], myBuffers.emitterTree[frameIndex]);
	}
}

Model::~Model() = default;

// the height of a mesh's floor (world space, its units): the lowest under which a tenth of its upward facing area lies (a
// street's, a floor's, a valley's bottom), by its triangles that face up (by more than 45 degrees, their winding's
// normal, mirrored instances' reversed) and don't move, their area by their middle's height in 1024 bins over its bounds.
// what lies on the ground (the fog's banks, see ModelDesc::floor) lies there rather than at its lowest point: Bistro's is
// 4.7 m under its street, a few stray vertices'
static float FloorHeight(const mesh::Mesh& mesh)
{
	ZoneScopedN("gfx::FloorHeight");

	constexpr size_t kBinCount = 1024;
	constexpr double kFloorShare = 0.1;
	float low = mesh.bounds.GetMin().y;
	float high = mesh.bounds.GetMax().y;
	if (!(high > low))
		return low;
	std::vector<double> areas(kBinCount, 0.0);
	double total = 0.0;
	for (const auto& submesh : mesh.submeshes)
	{
		if (submesh.topology != asset::PrimitiveTopology::kTriangleList || submesh.moves)
			continue;
		for (uint32_t instanceIt = 0; instanceIt < submesh.instanceCount; instanceIt++)
		{
			const auto& transform = mesh.instances[submesh.firstInstance + instanceIt];
			float winding = instanceIt >= submesh.instanceCount - submesh.mirroredInstanceCount ? -1.0F : 1.0F;
			for (uint32_t indexIt = submesh.firstIndex; indexIt + 2 < submesh.firstIndex + submesh.indexCount; indexIt += 3)
			{
				std::array<glm::vec3, 3> corners{};
				for (uint32_t cornerIt = 0; cornerIt < 3; cornerIt++)
					corners[cornerIt] = glm::vec3(transform * glm::vec4(glm::make_vec3(mesh.vertices[mesh.indices[indexIt + cornerIt]].position), 1.0F));
				glm::vec3 across = glm::cross(corners[1] - corners[0], corners[2] - corners[0]) * winding;
				float twiceArea = glm::length(across);
				if (!(twiceArea > 0.0F) || across.y < 0.7071F * twiceArea)
					continue;
				float height = (corners[0].y + corners[1].y + corners[2].y) / 3.0F;
				auto bin = static_cast<size_t>(std::clamp((height - low) / (high - low) * static_cast<float>(kBinCount), 0.0F, static_cast<float>(kBinCount - 1)));
				areas[bin] += 0.5 * twiceArea;
				total += 0.5 * twiceArea;
			}
		}
	}
	if (!(total > 0.0))
		return low;
	double below = 0.0;
	for (size_t binIt = 0; binIt < kBinCount; binIt++)
	{
		below += areas[binIt];
		if (below >= kFloorShare * total)
			return low + (static_cast<float>(binIt) + 0.5F) / static_cast<float>(kBinCount) * (high - low);
	}
	return low;
}

// grows bounds (a mesh's at rest) by where its animations take what moves: each animation sampled 30 times a second
// (at most 600 times), the linked instances' vertices' bounds (in their node's space) and the skinned vertices' bounds
// per joint (in bind space) where the sample puts them. so that the views frame all of it (see Views::FrameBounds).
// and grows each moving submesh's bounds by its instances' or its skin's joints' (and a tenth of their size: a
// crossfade between two animations' poses turns joints between them), so the views cull what moves too. a morphed
// submesh's bounds take its targets' reach (a skinned one's only at rest: its joints' boxes are of the unmorphed
// vertices, which the margin covers some of).
static void AnimatedBounds(mesh::Mesh& mesh, Bounds3f& bounds)
{
	ZoneScopedN("gfx::AnimatedBounds");

	// a morphed submesh's reach: each vertex with every target's delta at weights from 0 to 1, at its instances (its
	// vertices are kept unmorphed, see Mesh::morphDeltas)
	for (auto& submesh : mesh.submeshes)
	{
		if (submesh.morphTargetCount == 0 || submesh.firstIndex + submesh.indexCount > mesh.indices.size())
			continue;
		Bounds3f local{glm::vec3(std::numeric_limits<float>::max()), glm::vec3(std::numeric_limits<float>::lowest())};
		for (auto index : std::span(mesh.indices).subspan(submesh.firstIndex, submesh.indexCount))
		{
			if (index >= mesh.vertices.size() || index < submesh.morphFirstVertex)
				continue;
			auto position = glm::make_vec3(mesh.vertices[index].position);
			glm::vec3 low = position;
			glm::vec3 high = position;
			size_t row = submesh.morphDeltaBase + (static_cast<size_t>(index - submesh.morphFirstVertex) * submesh.morphTargetCount);
			for (uint32_t targetIt = 0; targetIt < submesh.morphTargetCount && row + targetIt < mesh.morphDeltas.size(); targetIt++)
			{
				auto delta = glm::make_vec3(mesh.morphDeltas[row + targetIt].position);
				low += glm::min(delta, glm::vec3(0.0F));
				high += glm::max(delta, glm::vec3(0.0F));
			}
			local.Merge(low);
			local.Merge(high);
		}
		if (local.GetMin().x > local.GetMax().x)
			continue;
		for (uint32_t instanceIt = submesh.firstInstance; instanceIt < submesh.firstInstance + submesh.instanceCount && instanceIt < mesh.instances.size(); instanceIt++)
			for (const auto& corner : local.Corners())
			{
				auto point = glm::vec3(mesh.instances[instanceIt] * glm::vec4(corner, 1.0F));
				submesh.bounds.Merge(point);
				bounds.Merge(point);
			}
	}

	const auto& animation = mesh.animation;
	if (animation.animations.empty() || (animation.instanceLinks.empty() && animation.skins.empty()))
		return;

	using Box = std::pair<glm::vec3, glm::vec3>;
	auto empty = [] { return Box{glm::vec3(std::numeric_limits<float>::max()), glm::vec3(std::numeric_limits<float>::lowest())}; };
	auto grow = [](Box& box, const glm::vec3& p)
	{
		box.first = glm::min(box.first, p);
		box.second = glm::max(box.second, p);
	};

	// the vertices' bounds per instance (of the submeshes drawn with it), and per joint (by the skinned vertices weighted
	// to it)
	std::vector<Box> instanceBoxes(mesh.instances.size(), empty());
	std::vector<Box> jointBoxes(animation.jointCount, empty());
	for (const auto& submesh : mesh.submeshes)
	{
		if (submesh.firstIndex + submesh.indexCount > mesh.indices.size())
			continue;
		Box box = empty();
		for (auto index : std::span(mesh.indices).subspan(submesh.firstIndex, submesh.indexCount))
		{
			if (index >= mesh.vertices.size())
				continue;
			auto position = glm::make_vec3(mesh.vertices[index].position);
			grow(box, position);
			if (submesh.skin >= 0 && std::cmp_less(submesh.skin, animation.skins.size()) && index < mesh.skinVertices.size())
			{
				const auto& skin = mesh.skinVertices[index];
				for (uint32_t i = 0; i < 4; i++)
				{
					auto shift = (i % 2) * 16;
					auto joint = animation.skins[submesh.skin].jointBase + ((skin.joints[i / 2] >> shift) & 0xffffU);
					if (((skin.weights[i / 2] >> shift) & 0xffffU) != 0 && joint < jointBoxes.size())
						grow(jointBoxes[joint], position);
				}
			}
		}
		if (submesh.skin < 0)
			for (uint32_t instanceIt = submesh.firstInstance; instanceIt < submesh.firstInstance + submesh.instanceCount && instanceIt < instanceBoxes.size(); instanceIt++)
			{
				grow(instanceBoxes[instanceIt], box.first);
				grow(instanceBoxes[instanceIt], box.second);
			}
	}

	// where each linked instance's and each joint's box went, over all samples
	const Bounds3f none{glm::vec3(std::numeric_limits<float>::max()), glm::vec3(std::numeric_limits<float>::lowest())};
	std::vector<Bounds3f> instanceReach(instanceBoxes.size(), none);
	std::vector<Bounds3f> jointReach(jointBoxes.size(), none);
	auto addBox = [](Bounds3f& reach, const Box& box, const glm::mat4& transform)
	{
		if (box.first.x > box.second.x)
			return;
		for (uint32_t corner = 0; corner < 8; corner++)
		{
			glm::vec4 local(
				(corner & 1U) != 0 ? box.second.x : box.first.x, (corner & 2U) != 0 ? box.second.y : box.first.y,
				(corner & 4U) != 0 ? box.second.z : box.first.z, 1.0F);
			auto world = glm::vec3(transform * local);
			if (std::isfinite(world.x) && std::isfinite(world.y) && std::isfinite(world.z))
				reach.Merge(world);
		}
	};

	constexpr float kSamplesPerSecond = 30.0F;
	constexpr uint32_t kMaxSamples = 600;
	std::vector<SceneMatrix> joints(animation.jointCount);
	for (size_t animationIt = 0; animationIt < animation.animations.size(); animationIt++)
	{
		auto duration = animation.animations[animationIt].duration;
		auto sampleCount = std::clamp(static_cast<uint32_t>(std::ceil(duration * kSamplesPerSecond)), 1U, kMaxSamples);
		for (uint32_t sampleIt = 0; sampleIt <= sampleCount; sampleIt++)
		{
			// the end too: the clip wraps around before it
			auto time = std::min(duration * static_cast<float>(sampleIt) / static_cast<float>(sampleCount), std::nextafter(duration, 0.0F));
			auto worlds = EvaluateNodes(animation, animationIt, std::max(time, 0.0F));
			for (const auto& link : animation.instanceLinks)
				if (link.instance < instanceBoxes.size() && link.node < worlds.size())
					addBox(instanceReach[link.instance], instanceBoxes[link.instance], worlds[link.node] * link.local);
			if (!joints.empty())
			{
				WriteJoints(animation, worlds, joints);
				for (size_t jointIt = 0; jointIt < joints.size(); jointIt++)
					addBox(jointReach[jointIt], jointBoxes[jointIt], joints[jointIt]);
			}
		}
	}
	auto merge = [](Bounds3f& into, const Bounds3f& from)
	{
		if (from.GetMin().x <= from.GetMax().x)
		{
			into.Merge(from.GetMin());
			into.Merge(from.GetMax());
		}
	};
	for (const auto& reach : instanceReach)
		merge(bounds, reach);
	for (const auto& reach : jointReach)
		merge(bounds, reach);

	for (auto& submesh : mesh.submeshes)
	{
		if (!submesh.moves)
			continue;
		Bounds3f reach = submesh.bounds;
		if (submesh.skin >= 0 && std::cmp_less(submesh.skin, animation.skins.size()))
		{
			const auto& skin = animation.skins[submesh.skin];
			for (size_t jointIt = skin.jointBase; jointIt < skin.jointBase + skin.joints.size() && jointIt < jointReach.size(); jointIt++)
				merge(reach, jointReach[jointIt]);
		}
		else
			for (uint32_t instanceIt = submesh.firstInstance; instanceIt < submesh.firstInstance + submesh.instanceCount && instanceIt < instanceReach.size(); instanceIt++)
				merge(reach, instanceReach[instanceIt]);
		auto margin = (reach.GetMax() - reach.GetMin()) * 0.1F;
		submesh.bounds = Bounds3f(reach.GetMin() - margin, reach.GetMax() + margin);
	}
}

//NOLINTBEGIN(readability-magic-numbers)
namespace model
{

// a model's desc, and its indices and vertices in staging buffers, before the upload
struct Staged
{
	ModelDesc desc;
	Buffer indexStaging;
	Buffer vertexStaging;
	Buffer skinStaging; // SkinVertex per vertex, if desc.skinned
	Buffer morphStaging; // MorphDelta, desc.morphDeltaCount of them, if any
	// the indirect lighting's BVH of what doesn't move (see gfx/bvh.h), kept in the model's cache: none for a merged set,
	// whose files are placed when merged (UploadStaged builds it)
	std::optional<bvh::Data> bvh;
	// a material drawn alone, which neither the BVH nor the ray queries' structures hold (see bvh::Triangles): the ground
	// plane's horizon (see AddGround), none otherwise
	std::optional<size_t> untracedMaterial;
};

// a model's BVH (see bvh::Build), timed
[[nodiscard]] static bvh::Data BuildBvh(
	const ModelDesc& desc,
	std::span<const uint32_t> indices,
	std::span<const VertexP3fN3fTa4fT014fC4f> vertices,
	std::string_view name,
	std::optional<size_t> untraced = std::nullopt)
{
	auto start = std::chrono::steady_clock::now();
	auto data = bvh::Build(bvh::Triangles(desc, indices, vertices, untraced), core::Application::Get()->GetExecutor());
	if (data.triangleCount > 0)
		std::println(
			"{}: a BVH of {} triangles, {} nodes ({:.1f} MB), built in {:.0f} ms",
			name,
			data.triangleCount,
			data.nodes.size() / SHADER_TYPES_BVH_NODE_FLOAT4_COUNT,
			static_cast<double>((data.nodes.size() + data.triangles.size()) * sizeof(glm::vec4)) / (1024.0 * 1024.0),
			std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count());
	return data;
}

// a BVH in the model's cache: its counts, then its nodes and triangles (see LoadStaged)
struct BvhCacheHeader
{
	uint32_t triangleCount = 0;
	uint32_t nodeFloat4Count = 0;
	uint32_t triangleFloat4Count = 0;
};

// the vertex and instance buffers are read by the shaders as storage buffers, which can't be larger than this
[[nodiscard]] static bool FitsDevice(const Device& device, const ModelDesc& desc, std::string_view name)
{
	auto limits = device.GetLimits();
	for (auto [buffer, size] : {
			 std::pair{"vertex", static_cast<uint64_t>(desc.vertexCount) * sizeof(VertexP3fN3fTa4fT014fC4f)},
			 std::pair{"instance", static_cast<uint64_t>(desc.instances.size()) * sizeof(ModelInstance)}})
	{
		if (size > limits.maxStorageBufferRange)
		{
			std::println(
				stderr, "{}: the {} buffer ({} bytes) is larger than the device's maxStorageBufferRange ({} bytes)", name,
				buffer, size, limits.maxStorageBufferRange);
			return false;
		}
	}
	return true;
}

// loads a model file through the asset cache into staging buffers, filled before the upload takes the transfer
// queue's lock. nothing if cancelled or failed (the reason is printed to stderr).
[[nodiscard]] static std::optional<Staged> LoadStaged(
	Device& device,
	std::string_view filePath,
	std::atomic_uint8_t& progress,
	const mesh::ImportOptions& importOptions,
	ModelBvh bvh,
	core::CancelledFn cancelledAlso)
{
	using namespace rhi;

	ZoneScopedN("gfx::Model::LoadStaged");

	// loading is given up when the application exits (only where it takes long; parsing itself can't be interrupted)
	auto app = core::Application::Get();
	ENSURE(app);
	auto cancelled = [&app, cancelledAlso] { return app->IsExitRequested() || cancelledAlso(); };

	auto fitsDevice = [&device, filePath](const ModelDesc& desc) { return FitsDevice(device, desc, filePath); };

	// the indices and vertices, in staging buffers: filled here, before the upload takes the transfer queue's lock
	ModelDesc desc;
	Buffer indexStaging;
	Buffer vertexStaging;
	Buffer skinStaging;
	Buffer morphStaging;
	bvh::Data bvhData;
	auto createStaging = [&]
	{
		if (desc.morphDeltaCount > 0)
			morphStaging = Buffer::CreateStaging(
				device.CreateDeviceObjectCreateDesc(std::format("{} (morph staging)", filePath)),
				desc.morphDeltaCount * sizeof(MorphDelta));
		if (desc.skinned)
			skinStaging = Buffer::CreateStaging(
				device.CreateDeviceObjectCreateDesc(std::format("{} (skin staging)", filePath)),
				desc.vertexCount * sizeof(SkinVertex));
		indexStaging = Buffer::CreateStaging(
			device.CreateDeviceObjectCreateDesc(std::format("{} (index staging)", filePath)), desc.indexCount * sizeof(uint32_t));
		vertexStaging = Buffer::CreateStaging(
			device.CreateDeviceObjectCreateDesc(std::format("{} (vertex staging)", filePath)),
			desc.vertexCount * sizeof(VertexP3fN3fTa4fT014fC4f));
	};
	auto releaseStaging = [&]
	{
		indexStaging = {};
		vertexStaging = {};
		skinStaging = {};
		morphStaging = {};
	};

	auto loadBin = [&](auto& inStream) -> std::error_code
	{
		ZoneScopedN("gfx::Model::loadBin");

		progress = 32;

		if (auto result = inStream(desc); failure(result))
			return std::make_error_code(result);

		if (!fitsDevice(desc))
			return std::make_error_code(std::errc::file_too_large);

		createStaging();

		for (auto* staging : {&indexStaging, &vertexStaging, &skinStaging, &morphStaging})
		{
			if (!staging->IsValid())
				continue;
			auto memory = staging->Map();
			auto result = inStream(std::span(reinterpret_cast<char*>(memory.data()), memory.size()));
			staging->Unmap();
			if (failure(result))
			{
				releaseStaging();
				return std::make_error_code(result);
			}

			progress = staging == &indexStaging ? 128 : 255;
		}

		// its BVH last, left unread where none is wanted
		if (bvh == ModelBvh::kNone)
			return {};
		BvhCacheHeader header;
		if (auto result = inStream(std::span(reinterpret_cast<char*>(&header), sizeof(header))); failure(result))
		{
			releaseStaging();
			return std::make_error_code(result);
		}
		bvhData = {
			.nodes = std::vector<glm::vec4>(header.nodeFloat4Count),
			.triangles = std::vector<glm::vec4>(header.triangleFloat4Count),
			.triangleCount = header.triangleCount};
		for (auto* values : {&bvhData.nodes, &bvhData.triangles})
			if (auto result = inStream(std::span(reinterpret_cast<char*>(values->data()), values->size() * sizeof(glm::vec4))); failure(result))
			{
				releaseStaging();
				return std::make_error_code(result);
			}

		return {};
	};

	auto saveBin = [&](auto& outStream) -> std::error_code
	{
		ZoneScopedN("gfx::Model::saveBin");

		if (auto result = outStream(desc); failure(result))
			return std::make_error_code(result);

		for (auto* staging : {&indexStaging, &vertexStaging, &skinStaging, &morphStaging})
		{
			if (!staging->IsValid())
				continue;
			auto memory = staging->Map();
			auto result = outStream(std::span(reinterpret_cast<const char*>(memory.data()), memory.size()));
			staging->Unmap();
			if (failure(result))
				return std::make_error_code(result);
		}

		BvhCacheHeader header{
			.triangleCount = bvhData.triangleCount,
			.nodeFloat4Count = static_cast<uint32_t>(bvhData.nodes.size()),
			.triangleFloat4Count = static_cast<uint32_t>(bvhData.triangles.size())};
		if (auto result = outStream(std::span(reinterpret_cast<const char*>(&header), sizeof(header))); failure(result))
			return std::make_error_code(result);
		for (const auto* values : {&bvhData.nodes, &bvhData.triangles})
			if (auto result = outStream(std::span(reinterpret_cast<const char*>(values->data()), values->size() * sizeof(glm::vec4)));
				failure(result))
				return std::make_error_code(result);

		// LoadAsset reports the rest, while hashing the saved cache
		return {};
	};

	auto loadModel = [&](auto& /*todo: use me: in*/) -> std::error_code
	{
		ZoneScopedN("gfx::Model::loadModel");

		progress = 32;

		auto mesh = mesh::Import(std::filesystem::path(filePath), importOptions, cancelled);
		if (!mesh)
		{
			if (cancelled())
				return std::make_error_code(std::errc::operation_canceled);

			std::println(stderr, "{}", mesh.error());
			return std::make_error_code(std::errc::invalid_argument);
		}

		for (const auto& warning : mesh->stats.warnings)
			std::println(stderr, "{}: {}", filePath, warning);

		if (mesh->indices.empty())
		{
			std::println(stderr, "{}: no triangles", filePath);
			return std::make_error_code(std::errc::invalid_argument);
		}

		// a draw per chunk of each submesh, which the views cull
		mesh::Chunk(*mesh);

		progress = 128;

		desc.bounds = mesh->bounds;
		desc.floor = FloorHeight(*mesh);
		desc.waterLine = mesh->waterLine;
		AnimatedBounds(*mesh, desc.bounds);
		desc.indexCount = static_cast<uint32_t>(mesh->indices.size());
		desc.vertexCount = static_cast<uint32_t>(mesh->vertices.size());
		desc.instances = mesh->instances;
		desc.animation = mesh->animation;
		desc.skinned = !mesh->skinVertices.empty();
		desc.morphDeltaCount = static_cast<uint32_t>(mesh->morphDeltas.size());
		desc.morphWeights = mesh->morphWeights;
		desc.scenes = mesh->scenes;
		desc.scene = mesh->scene;
		desc.variants = mesh->variants;
		desc.variant = mesh->variant;
		desc.cameras = mesh->cameras;
		desc.lights = mesh->lights;
		desc.physics = mesh->physics;
		for (const auto& submesh : mesh->submeshes)
		{
			desc.submeshes.push_back(ModelSubmesh{
				.firstIndex = submesh.firstIndex,
				.indexCount = submesh.indexCount,
				.material = submesh.material,
				.topology = ToRhi(submesh.topology),
				.firstInstance = submesh.firstInstance,
				.instanceCount = submesh.instanceCount,
				.mirroredInstanceCount = submesh.mirroredInstanceCount,
				.skin = submesh.skin,
				.morphTargetCount = submesh.morphTargetCount,
				.morphDeltaBase = submesh.morphDeltaBase,
				.morphFirstVertex = submesh.morphFirstVertex,
				.morphWeightBase = submesh.morphWeightBase,
				.bounds = submesh.bounds,
				.moves = submesh.moves});
		}
		for (const auto& material : mesh->materials)
			desc.materials.push_back({
				.name = material.name,
				.diffuseTexture = material.diffuseTexture,
				.alphaTexture = material.alphaTexture,
				.normalTexture = material.normalTexture,
				.normalScale = material.normalScale,
				.emissive = material.emissive,
				.emissiveTexture = material.emissiveTexture,
				.occlusionTexture = material.occlusionTexture,
				.occlusionStrength = material.occlusionStrength,
				.metallic = material.metallic,
				.roughness = material.roughness,
				.metallicRoughnessTexture = material.metallicRoughnessTexture,
				.specular = material.specular,
				.specularTexture = material.specularTexture,
				.specularColor = material.specularColor,
				.specularColorTexture = material.specularColorTexture,
				.ior = material.ior,
				.specularGlossiness = material.specularGlossiness,
				.glossiness = material.glossiness,
				.clearcoat = material.clearcoat,
				.clearcoatTexture = material.clearcoatTexture,
				.clearcoatRoughness = material.clearcoatRoughness,
				.clearcoatRoughnessTexture = material.clearcoatRoughnessTexture,
				.clearcoatNormalTexture = material.clearcoatNormalTexture,
				.clearcoatNormalScale = material.clearcoatNormalScale,
				.sheenColor = material.sheenColor,
				.sheenColorTexture = material.sheenColorTexture,
				.sheenRoughness = material.sheenRoughness,
				.sheenRoughnessTexture = material.sheenRoughnessTexture,
				.transmission = material.transmission,
				.transmissionTexture = material.transmissionTexture,
				.thickness = material.thickness,
				.thicknessTexture = material.thicknessTexture,
				.attenuationColor = material.attenuationColor,
				.attenuationDistance = material.attenuationDistance,
				.dispersion = material.dispersion,
				.anisotropy = material.anisotropy,
				.anisotropyRotation = material.anisotropyRotation,
				.anisotropyTexture = material.anisotropyTexture,
				.iridescence = material.iridescence,
				.iridescenceTexture = material.iridescenceTexture,
				.iridescenceIor = material.iridescenceIor,
				.iridescenceThicknessMin = material.iridescenceThicknessMin,
				.iridescenceThicknessMax = material.iridescenceThicknessMax,
				.iridescenceThicknessTexture = material.iridescenceThicknessTexture,
				.diffuseTransmission = material.diffuseTransmission,
				.diffuseTransmissionTexture = material.diffuseTransmissionTexture,
				.diffuseTransmissionColor = material.diffuseTransmissionColor,
				.diffuseTransmissionColorTexture = material.diffuseTransmissionColorTexture,
				.retroreflection = material.retroreflection,
				.retroreflectionTexture = material.retroreflectionTexture,
				.volumeScatter = material.volumeScatter,
				.multiscatterColor = material.multiscatterColor,
				.multiscatterColorTexture = material.multiscatterColorTexture,
				.unlit = material.unlit,
				.bumpTexture = material.bumpTexture,
				.bumpScale = material.bumpScale,
				.alphaCutoff = material.alphaCutoff,
				.doubleSided = material.doubleSided,
				.blend = material.blend});

		if (!fitsDevice(desc))
			return std::make_error_code(std::errc::file_too_large);

		createStaging();

		auto indices = indexStaging.Map();
		std::memcpy(indices.data(), mesh->indices.data(), indices.size());
		indexStaging.Unmap();

		progress = 192;

		auto vertices = vertexStaging.Map();
		std::memcpy(vertices.data(), mesh->vertices.data(), vertices.size());
		vertexStaging.Unmap();

		if (morphStaging.IsValid())
		{
			auto morphDeltas = morphStaging.Map();
			std::memcpy(morphDeltas.data(), mesh->morphDeltas.data(), morphDeltas.size());
			morphStaging.Unmap();
		}

		if (skinStaging.IsValid())
		{
			auto skinVertices = skinStaging.Map();
			std::memcpy(skinVertices.data(), mesh->skinVertices.data(), skinVertices.size());
			skinStaging.Unmap();
		}

		progress = 224;

		// the indirect lighting's BVH, from the imported triangles: built once, kept in the cache with the rest
		bvhData = BuildBvh(desc, mesh->indices, mesh->vertices, filePath);

		return {};
	};

	std::string params = mesh::ImportVersion(filePath);
	std::string paramsHash;
	// a scene or variant asked for is a cache entry of its own, the default ones' is the one without
	if (importOptions.scene)
		params.append(std::format("|scene-{}", *importOptions.scene));
	if (importOptions.variant)
		params.append(std::format("|variant-{}", *importOptions.variant));
	params.append(std::format("|chunks-{}", mesh::kChunkTriangles));
	params.append(std::format("|{}", bvh::Version()));
	params.append("|cache-v44"); // bump when the serialized layout (ModelDesc) changes, to invalidate stale caches
	static constexpr size_t kSha2Size = 32;
	std::array<uint8_t, kSha2Size> sha2;
	picosha2::hash256(params.cbegin(), params.cend(), sha2.begin(), sha2.end());
	picosha2::bytes_to_hex_string(sha2.cbegin(), sha2.cend(), paramsHash);
	// the materials are baked into the vertex colors, so a change to them (or a gltf file's buffers) must reimport it
	auto dependencies = [filePath] { return mesh::Dependencies(std::filesystem::path(filePath)); };
	auto loadResult = core::file::LoadAsset(filePath, loadModel, loadBin, saveBin, paramsHash, dependencies, &progress, cancelled);

	if (!loadResult || !indexStaging.IsValid() || !vertexStaging.IsValid())
	{
		// cancelled or failed (the staging buffers are released with it)
		if (!loadResult && loadResult.error() != std::errc::operation_canceled)
			std::println(stderr, "Failed to load model {}: {}", filePath, loadResult.error().message());

		return std::nullopt;
	}

	desc.name = std::string(filePath);

	return Staged{
		.desc = std::move(desc),
		.indexStaging = std::move(indexStaging),
		.vertexStaging = std::move(vertexStaging),
		.skinStaging = std::move(skinStaging),
		.morphStaging = std::move(morphStaging),
		.bvh = bvh != ModelBvh::kNone ? std::move(bvhData) : bvh::Data{}};
}

// what offsets a model's indices by in a set (see MergeAnimation): what the set held before it
struct MergeBases
{
	uint32_t instance = 0;
	uint32_t material = 0;
	uint32_t weight = 0;
	uint32_t skin = 0;
};

// a model's animation data (see SceneAnimationData) into a set's, its nodes under one placing them (placement: what its
// instances were premultiplied by, see Merge), and its indices (nodes, skins and their joints, instances, materials,
// morph weights, pointer targets and values) offset by what the set held before it. a set's k-th animation plays every
// model's k-th. a set has no lights or cameras (see ModelDesc::lights): their links, pointer targets and the channels
// setting them go. the textures whose transforms animate (TextureRef::animatedTransform, by their offset's target) are
// renamed in materials, the set's
static void MergeAnimation(
	SceneAnimationData& merged, const SceneAnimationData& model, const SceneMatrix& placement, const MergeBases& bases, std::span<ModelMaterial> materials)
{
	if (model.nodes.empty()) // nothing moves, nor is skinned
		return;

	auto nodeBase = static_cast<uint32_t>(merged.nodes.size());
	auto placementNode = static_cast<int32_t>(nodeBase + model.nodes.size());
	for (auto node : model.nodes)
	{
		node.parent = node.parent < 0 ? placementNode : node.parent + static_cast<int32_t>(nodeBase);
		merged.nodes.push_back(node);
	}
	merged.nodes.push_back(SceneNode{.hasMatrix = true, .matrix = placement});

	for (auto skin : model.skins)
	{
		for (auto& joint : skin.joints)
			joint += nodeBase;
		skin.jointBase += merged.jointCount;
		merged.skins.push_back(std::move(skin));
	}
	merged.jointCount += model.jointCount;

	for (auto link : model.instanceLinks)
	{
		link.instance += bases.instance;
		link.node += nodeBase;
		merged.instanceLinks.push_back(link);
	}
	for (auto morph : model.morphs)
	{
		morph.node += nodeBase;
		morph.weightBase += bases.weight;
		merged.morphs.push_back(morph);
	}

	// its pointer values whole (the targets' valueBase into them), and the targets the set keeps, by their new index
	auto valueBase = static_cast<uint32_t>(merged.pointerDefaults.size());
	merged.pointerDefaults.insert(merged.pointerDefaults.end(), model.pointerDefaults.begin(), model.pointerDefaults.end());
	std::vector<int64_t> targets(model.pointerTargets.size(), -1);
	for (size_t targetIt = 0; targetIt < model.pointerTargets.size(); targetIt++)
	{
		auto target = model.pointerTargets[targetIt];
		switch (target.kind)
		{
		case ScenePointerTarget::Kind::kLight:
		case ScenePointerTarget::Kind::kCamera:
			continue;
		case ScenePointerTarget::Kind::kNodeVisibility:
			target.index += nodeBase;
			break;
		case ScenePointerTarget::Kind::kMaterial:
		case ScenePointerTarget::Kind::kTextureOffset:
		case ScenePointerTarget::Kind::kTextureRotation:
		case ScenePointerTarget::Kind::kTextureScale:
			target.index += bases.material;
			break;
		}
		target.valueBase += valueBase;
		targets[targetIt] = static_cast<int64_t>(merged.pointerTargets.size());
		if (target.kind == ScenePointerTarget::Kind::kTextureOffset)
			MaterialTextureRef(materials[target.index], MaterialTexture{target.property}).animatedTransform =
				static_cast<int32_t>(merged.pointerTargets.size());
		merged.pointerTargets.push_back(target);
	}

	for (size_t animationIt = 0; animationIt < model.animations.size(); animationIt++)
	{
		const auto& animation = model.animations[animationIt];
		if (merged.animations.size() <= animationIt)
			merged.animations.push_back(SceneAnimation{.name = animation.name});
		auto& into = merged.animations[animationIt];
		into.duration = std::max(into.duration, animation.duration);
		for (auto channel : animation.channels)
		{
			if (channel.path == SceneAnimationChannel::Path::kPointer)
			{
				if (targets[channel.node] < 0)
					continue;
				channel.node = static_cast<uint32_t>(targets[channel.node]);
			}
			else
				channel.node += nodeBase;
			into.channels.push_back(std::move(channel));
		}
	}
}

// the models as one: their indices and vertices in new staging buffers, and their materials, instances and animation
// (see MergeAnimation: what moves keeps moving, skinned or by its nodes). side by side (ModelArrangement::kSideBySide),
// in a grid, each scaled (uniformly, so its normals stay) to the same size and centered in its cell: in the xy plane
// (facing +z, the cameras' default view), or on the ground (ModelGround::kPlane, or the ocean), in the xz plane with each model's
// lowest point on it, rows going back from the first; the files of a set needn't share a scale (sphere.zip's spheres have
// radius 1 and 115). or as authored, each where it is. or behind each other (ModelArrangement::kBehindEachOther): each
// group's models one behind the other in a column of its own (groups, a model's: a layout's file's copies, see Load of
// several; a set is one group)
[[nodiscard]] static std::optional<Staged> Merge(
	Device& device, std::vector<Staged>&& models, std::span<const size_t> groups, std::string name, ModelArrangement arrangement, ModelGround ground)
{
	ZoneScopedN("gfx::Model::Merge");

	if (models.size() == 1)
		return std::move(models.front());

	constexpr float kCell = 1.25F; // for models of size 1, with some space between them
	Staged merged;
	merged.desc.name = std::move(name);

	// placed by their instance transforms, which the vertices are drawn with: each model's become the placement times
	// its own, and its submeshes' instances move along. but a skinned submesh's, whose vertices its joints place (in the
	// world, through their nodes, which the placement is a parent of): its instances are its own (unplaced, after the
	// model's)
	// a column a group, behind each other (ModelArrangement::kBehindEachOther), else as square a grid as fits them
	bool behind = arrangement == ModelArrangement::kBehindEachOther;
	auto columns = static_cast<size_t>(std::ceil(std::sqrt(static_cast<double>(models.size()))));
	size_t groupFirst = 0; // the first model of modelIt's group
	for (size_t modelIt = 0; modelIt < models.size(); modelIt++)
	{
		const auto& desc = models[modelIt].desc;

		// left to right, then down (or back, on the ground)
		if (modelIt > 0 && groups[modelIt] != groups[modelIt - 1])
			groupFirst = modelIt;
		auto column = static_cast<float>(behind ? groups[modelIt] : modelIt % columns);
		auto row = static_cast<float>(behind ? modelIt - groupFirst : modelIt / columns);
		auto center = desc.bounds.Center();
		auto size = desc.bounds.Size();
		auto extent = std::max({size.x, size.y, size.z});
		auto scale = extent > 0.0F ? 1.0F / extent : 1.0F;
		glm::vec3 offset{0.0F};
		if (arrangement == ModelArrangement::kAsAuthored)
			scale = 1.0F;
		else if (ground != ModelGround::kNone)
			offset = glm::vec3((column * kCell) - (center.x * scale), -desc.bounds.GetMin().y * scale, (-row * kCell) - (center.z * scale));
		else
			offset = glm::vec3((column * kCell) - (center.x * scale), (-row * kCell) - (center.y * scale), -center.z * scale);
		auto place = [&](const glm::vec3& point) { return (point * scale) + offset; };
		// the placement, a uniform scale and an offset
		auto placement = glm::translate(glm::mat4(1.0F), offset) * glm::scale(glm::mat4(1.0F), glm::vec3(scale));

		MergeBases bases{
			.instance = static_cast<uint32_t>(merged.desc.instances.size()),
			.material = static_cast<uint32_t>(merged.desc.materials.size()),
			.weight = static_cast<uint32_t>(merged.desc.morphWeights.size()),
			.skin = static_cast<uint32_t>(merged.desc.animation.skins.size())};
		merged.desc.morphWeights.insert(merged.desc.morphWeights.end(), desc.morphWeights.begin(), desc.morphWeights.end());
		merged.desc.materials.insert(merged.desc.materials.end(), desc.materials.begin(), desc.materials.end());
		for (const auto& transform : desc.instances)
			merged.desc.instances.push_back(placement * transform);
		for (auto submesh : desc.submeshes)
		{
			submesh.firstIndex += merged.desc.indexCount;
			if (submesh.material >= 0)
				submesh.material += static_cast<int32_t>(bases.material);
			if (submesh.skin >= 0)
			{
				submesh.skin += static_cast<int32_t>(bases.skin);
				auto first = desc.instances.begin() + submesh.firstInstance;
				submesh.firstInstance = static_cast<uint32_t>(merged.desc.instances.size());
				merged.desc.instances.insert(merged.desc.instances.end(), first, first + submesh.instanceCount);
			}
			else
				submesh.firstInstance += bases.instance;
			// placed as its instances are (see place, below)
			submesh.bounds.SetMin(place(submesh.bounds.GetMin()));
			submesh.bounds.SetMax(place(submesh.bounds.GetMax()));
			if (submesh.morphTargetCount > 0)
			{
				submesh.morphDeltaBase += merged.desc.morphDeltaCount;
				submesh.morphFirstVertex += merged.desc.vertexCount;
				submesh.morphWeightBase += bases.weight;
			}
			merged.desc.submeshes.push_back(submesh);
		}
		MergeAnimation(merged.desc.animation, desc.animation, placement, bases, merged.desc.materials);
		merged.desc.skinned |= desc.skinned;

		auto placedMin = place(desc.bounds.GetMin());
		auto placedMax = place(desc.bounds.GetMax());
		// (the set's floor the lowest of its files', placed)
		float placedFloor = place(glm::vec3(desc.bounds.GetMin().x, desc.floor, desc.bounds.GetMin().z)).y;
		if (modelIt == 0)
		{
			merged.desc.bounds.SetMin(placedMin);
			merged.desc.bounds.SetMax(placedMax);
			merged.desc.floor = placedFloor;
		}
		else
		{
			merged.desc.bounds.Merge(placedMin);
			merged.desc.bounds.Merge(placedMax);
			merged.desc.floor = std::min(merged.desc.floor, placedFloor);
		}
		if (desc.waterLine && !merged.desc.waterLine)
			merged.desc.waterLine = place(glm::vec3(desc.bounds.GetMin().x, *desc.waterLine, desc.bounds.GetMin().z)).y;

		merged.desc.indexCount += desc.indexCount;
		merged.desc.vertexCount += desc.vertexCount;
		merged.desc.morphDeltaCount += desc.morphDeltaCount;
	}

	if (!FitsDevice(device, merged.desc, merged.desc.name))
		return std::nullopt;

	merged.indexStaging = Buffer::CreateStaging(
		device.CreateDeviceObjectCreateDesc(std::format("{} (index staging)", merged.desc.name)),
		merged.desc.indexCount * sizeof(uint32_t));
	merged.vertexStaging = Buffer::CreateStaging(
		device.CreateDeviceObjectCreateDesc(std::format("{} (vertex staging)", merged.desc.name)),
		merged.desc.vertexCount * sizeof(VertexP3fN3fTa4fT014fC4f));
	if (merged.desc.morphDeltaCount > 0)
		merged.morphStaging = Buffer::CreateStaging(
			device.CreateDeviceObjectCreateDesc(std::format("{} (morph staging)", merged.desc.name)),
			merged.desc.morphDeltaCount * sizeof(MorphDelta));
	// a skin vertex for every vertex, of no joints where its model has none (its submeshes aren't skinned)
	if (merged.desc.skinned)
		merged.skinStaging = Buffer::CreateStaging(
			device.CreateDeviceObjectCreateDesc(std::format("{} (skin staging)", merged.desc.name)),
			merged.desc.vertexCount * sizeof(SkinVertex));
	auto morphDeltas = merged.morphStaging.IsValid() ? merged.morphStaging.Map() : std::span<std::byte>{};
	auto skinVertices = merged.skinStaging.IsValid() ? merged.skinStaging.Map() : std::span<std::byte>{};

	auto indices = merged.indexStaging.Map();
	auto vertices = merged.vertexStaging.Map();
	auto* indexOut = reinterpret_cast<uint32_t*>(indices.data());
	auto* vertexOut = reinterpret_cast<VertexP3fN3fTa4fT014fC4f*>(vertices.data());

	uint32_t vertexBase = 0;
	uint32_t indexBase = 0;
	size_t morphOffset = 0;
	for (auto& model : models)
	{
		const auto& desc = model.desc;

		auto sourceIndices = model.indexStaging.Map();
		const auto* indexIn = reinterpret_cast<const uint32_t*>(sourceIndices.data());
		for (uint32_t i = 0; i < desc.indexCount; i++)
			indexOut[indexBase + i] = vertexBase + indexIn[i];
		model.indexStaging.Unmap();

		auto sourceVertices = model.vertexStaging.Map();
		std::memcpy(&vertexOut[vertexBase], sourceVertices.data(), desc.vertexCount * sizeof(VertexP3fN3fTa4fT014fC4f));
		model.vertexStaging.Unmap();

		if (model.morphStaging.IsValid())
		{
			auto sourceDeltas = model.morphStaging.Map();
			std::memcpy(morphDeltas.data() + morphOffset, sourceDeltas.data(), desc.morphDeltaCount * sizeof(MorphDelta));
			model.morphStaging.Unmap();
			morphOffset += desc.morphDeltaCount * sizeof(MorphDelta);
		}

		if (!skinVertices.empty())
		{
			auto skinOut = skinVertices.subspan(vertexBase * sizeof(SkinVertex), desc.vertexCount * sizeof(SkinVertex));
			if (model.skinStaging.IsValid())
			{
				auto sourceSkin = model.skinStaging.Map();
				std::memcpy(skinOut.data(), sourceSkin.data(), skinOut.size());
				model.skinStaging.Unmap();
			}
			else
				std::ranges::fill(skinOut, std::byte{0});
		}

		vertexBase += desc.vertexCount;
		indexBase += desc.indexCount;

		// the sources' staging memory goes as soon as it is copied
		model = {};
	}

	merged.indexStaging.Unmap();
	merged.vertexStaging.Unmap();
	if (merged.morphStaging.IsValid())
		merged.morphStaging.Unmap();
	if (merged.skinStaging.IsValid())
		merged.skinStaging.Unmap();

	return merged;
}

// where the ground goes under a model (see AddGround): a thousandth of its largest dimension below its lowest point (a floor
// of its own isn't fought), and its patch's tiles about its center, 1.25 times that dimension from the center to each side
// (where a shadow of its height falls with the sun 40 degrees up), of a round size (1, 2 or 5 times a power of ten: 10 to 25
// of them from the center to a side) aligned to the world's origin, from first up to last (each way, in tiles)
struct GroundPlace
{
	float height = 0.0F;
	float tile = 1.0F;
	glm::ivec2 first{0};
	glm::ivec2 last{0};
};

[[nodiscard]] static GroundPlace PlaceGround(const ModelDesc& desc)
{
	constexpr float kExtent = 1.25F;
	constexpr float kDepth = 1e-3F;
	constexpr float kTilesPerSide = 10.0F; // at least

	auto size = desc.bounds.Size();
	auto largest = std::max({size.x, size.y, size.z});
	if (!(largest > 0.0F))
		largest = 1.0F;
	auto halfExtent = kExtent * largest;
	auto target = halfExtent / kTilesPerSide;
	auto power = core::Pow(10.0F, std::floor(core::Log10(target)));
	GroundPlace place;
	place.tile = power * (target >= 5.0F * power ? 5.0F : (target >= 2.0F * power ? 2.0F : 1.0F));
	glm::vec2 center{desc.bounds.Center().x, desc.bounds.Center().z};
	place.first = glm::ivec2(glm::floor((center - halfExtent) / place.tile));
	place.last = glm::ivec2(glm::ceil((center + halfExtent) / place.tile));
	place.height = desc.bounds.GetMin().y - (kDepth * largest);
	return place;
}

// the ocean under the model (ModelGround::kOcean, docs/ocean-plan.md): nothing of it is the model's (the sea is the scene's,
// with a model on it or none, and the renderer draws its surface: see Scene's SceneState::ground,
// SHADER_TYPES_DRAW_FLAG_OCEAN) but its sea level, at its water line where it has one (a model made for the sea: its
// pier's posts go down to the seabed, its hull's bottom is under the water), else where the plane would be (under its lowest
// point, see PlaceGround), which is its floor, and its bounds taking in the plane's patch there (the shadows' cascades and
// the indirect lighting cover what the model casts on the sea about it)
static void AddOcean(Staged& staged)
{
	auto& desc = staged.desc;
	auto [height, tile, first, last] = PlaceGround(desc);
	height = desc.waterLine.value_or(height);
	desc.floor = height;
	desc.bounds.Merge(Bounds3f(
		glm::vec3(static_cast<float>(first.x) * tile, height, static_cast<float>(first.y) * tile),
		glm::vec3(static_cast<float>(last.x) * tile, height, static_cast<float>(last.y) * tile)));
}
// a plane under the model (ModelGround::kPlane), added to its staged triangles: a patch around its center, 1.25 times its
// largest dimension from the center to each side (where a shadow of its height falls with the sun 40 degrees up), a
// thousandth of that dimension below its lowest point (a floor of its own isn't fought), facing up, of tiles of a round
// size (1, 2 or 5 times a power of ten: 10 to 25 of them from the center to a side) aligned to the world's origin, two
// triangles each, then rings around it out to the horizon, each 4 times as far as the one inside it, to a million times
// the patch (kGroundRingCount): far enough that the sky's air hides its edge (see AerialPerspectiveData). light gray,
// checkered in squares of a unit (the texcoords are the place: the user's call, so that the squares measure the model),
// which the shading draws (MaterialData::checker, by kGroundChecker, filtered: thousands of squares to a pixel at the
// horizon, and a model a thousand units across sees its squares as its gray), and the vertex colors their mean, which
// what the shading doesn't draw sees (the indirect lighting's voxels, the rays' hits). a ring's inner edge has the
// vertices of the edge it meets (the patch's tiles' corners, or the ring inside's outer edge, scaled from them), so that
// no pixel falls between them. two submeshes and materials of its own, the patch's and the rings' (the same look), and an
// instance (the identity), so the model's are as they were; the rings are drawn alone (Model::GetHorizonMaterial: no
// shadows cast, no voxels, not in the rays' structures, Staged::untracedMaterial), the patch takes the model's shadows
// and light. the submeshes' bounds are their own (what the culling goes by), the model's take in the patch alone (the
// shadows' cascades and the views' framing). the BVH is built again with it (UploadStaged), unless none is wanted. false
// if it doesn't fit the device
[[nodiscard]] static bool AddGround(Device& device, Staged& staged, ModelBvh bvh)
{
	ZoneScopedN("gfx::Model::AddGround");

	constexpr float kGray = 0.45F; // the squares' mean linear base color (as the vertex colors are): 0.5 and 0.4
	constexpr float kRoughness = 0.8F;
	constexpr uint32_t kGroundRingCount = 10;
	constexpr float kRingScale = 4.0F;

	auto& desc = staged.desc;
	auto [height, tile, first, last] = PlaceGround(desc);
	// (what it stands on is its floor)
	desc.floor = height;
	auto tileCount = static_cast<uint32_t>((last.x - first.x) * (last.y - first.y));

	// the patch's edge, counter-clockwise seen from above, a vertex at each tile's corner (as the tiles place theirs),
	// and the rings' edges, each the one inside it scaled about the patch's center
	std::vector<glm::vec2> edge;
	auto corner = [tile](int32_t x, int32_t z) { return glm::vec2(static_cast<float>(x) * tile, static_cast<float>(z) * tile); };
	for (int32_t x = first.x; x < last.x; x++)
		edge.push_back(corner(x, first.y));
	for (int32_t z = first.y; z < last.y; z++)
		edge.push_back(corner(last.x, z));
	for (int32_t x = last.x; x > first.x; x--)
		edge.push_back(corner(x, last.y));
	for (int32_t z = last.y; z > first.y; z--)
		edge.push_back(corner(first.x, z));
	glm::vec2 patchCenter = 0.5F * (corner(first.x, first.y) + corner(last.x, last.y));
	auto edgeCount = static_cast<uint32_t>(edge.size());

	auto vertexCount = (4 * tileCount) + (kGroundRingCount * 2 * edgeCount);
	auto indexCount = (6 * tileCount) + (kGroundRingCount * 6 * edgeCount);

	// a staging buffer extra bytes larger, what it held copied over (and the rest zeroed), mapped
	auto grow = [&](Buffer& staging, size_t byteCount, size_t extra, std::string_view what)
	{
		auto grown = Buffer::CreateStaging(
			device.CreateDeviceObjectCreateDesc(std::format("{} ({} staging)", desc.name, what)), byteCount + extra);
		auto memory = grown.Map();
		if (byteCount > 0)
		{
			std::memcpy(memory.data(), staging.Map().data(), byteCount);
			staging.Unmap();
		}
		std::memset(memory.data() + byteCount, 0, extra);
		staging = std::move(grown);
		return memory;
	};
	auto* vertices = reinterpret_cast<VertexP3fN3fTa4fT014fC4f*>(
		grow(staged.vertexStaging, desc.vertexCount * sizeof(VertexP3fN3fTa4fT014fC4f), vertexCount * sizeof(VertexP3fN3fTa4fT014fC4f), "vertex").data());
	auto* indices = reinterpret_cast<uint32_t*>(
		grow(staged.indexStaging, desc.indexCount * sizeof(uint32_t), indexCount * sizeof(uint32_t), "index").data());
	if (desc.skinned) // its vertices of no joints (the ground's submesh isn't skinned)
	{
		(void)grow(staged.skinStaging, desc.vertexCount * sizeof(SkinVertex), vertexCount * sizeof(SkinVertex), "skin");
		staged.skinStaging.Unmap();
	}

	auto vertexIt = desc.vertexCount;
	auto indexIt = desc.indexCount;
	// a vertex at a place on the plane: facing up, its texcoords its place (the checker's squares a unit)
	auto addVertex = [&](const glm::vec2& place)
	{
		VertexP3fN3fTa4fT014fC4f vertex{};
		vertex.position[0] = place.x;
		vertex.position[1] = height;
		vertex.position[2] = place.y;
		vertex.normal[1] = 1.0F;
		vertex.texCoord01[0] = place.x;
		vertex.texCoord01[1] = place.y;
		vertex.color[0] = vertex.color[1] = vertex.color[2] = kGray;
		vertex.color[3] = 1.0F;
		vertices[vertexIt] = vertex;
		return vertexIt++;
	};
	for (int32_t z = first.y; z < last.y; z++)
	{
		for (int32_t x = first.x; x < last.x; x++)
		{
			// counter-clockwise seen from above (+y): (x, z), (x + 1, z), (x + 1, z + 1), (x, z + 1)
			std::array<uint32_t, 4> quad{
				addVertex(corner(x, z)), addVertex(corner(x + 1, z)), addVertex(corner(x + 1, z + 1)), addVertex(corner(x, z + 1))};
			for (uint32_t cornerIt : {0U, 3U, 2U, 0U, 2U, 1U})
				indices[indexIt++] = quad[cornerIt];
		}
	}
	// the rings: between each edge and the next, a quad per edge vertex, two triangles facing up
	std::vector<glm::vec2> outer(edge.size());
	auto scale = 1.0F;
	for (uint32_t ringIt = 0; ringIt < kGroundRingCount; ringIt++)
	{
		auto inner = ringIt == 0 ? edge : outer;
		scale *= kRingScale;
		for (size_t edgeIt = 0; edgeIt < edge.size(); edgeIt++)
			outer[edgeIt] = patchCenter + ((edge[edgeIt] - patchCenter) * scale);
		auto innerFirst = vertexIt;
		for (const auto& place : inner)
			(void)addVertex(place);
		auto outerFirst = vertexIt;
		for (const auto& place : outer)
			(void)addVertex(place);
		for (uint32_t edgeIt = 0; edgeIt < edgeCount; edgeIt++)
		{
			uint32_t next = (edgeIt + 1) % edgeCount;
			for (auto triangle : {std::array{innerFirst + edgeIt, innerFirst + next, outerFirst + next}, std::array{innerFirst + edgeIt, outerFirst + next, outerFirst + edgeIt}})
			{
				// facing up: the edges' order needn't say which way round the triangle goes
				auto at = [&](uint32_t index) { return glm::vec3(vertices[index].position[0], 0.0F, vertices[index].position[2]); };
				if (glm::cross(at(triangle[1]) - at(triangle[0]), at(triangle[2]) - at(triangle[0])).y < 0.0F)
					std::swap(triangle[1], triangle[2]);
				for (auto index : triangle)
					indices[indexIt++] = index;
			}
		}
	}
	ENSURE(vertexIt == desc.vertexCount + vertexCount && indexIt == desc.indexCount + indexCount);
	staged.vertexStaging.Unmap();
	staged.indexStaging.Unmap();

	Bounds3f patch(
		glm::vec3(static_cast<float>(first.x) * tile, height, static_cast<float>(first.y) * tile),
		glm::vec3(static_cast<float>(last.x) * tile, height, static_cast<float>(last.y) * tile));
	Bounds3f all = patch;
	for (const auto& place : outer)
		all.Merge(Bounds3f(glm::vec3(place.x, height, place.y), glm::vec3(place.x, height, place.y)));
	// the patch and the rings, each a submesh and a material of its own (the same look): the rings are drawn alone (see
	// Model::GetHorizonMaterial)
	auto patchIndexCount = 6 * tileCount;
	auto firstMaterial = static_cast<int32_t>(desc.materials.size());
	auto instance = static_cast<uint32_t>(desc.instances.size());
	desc.submeshes.push_back(ModelSubmesh{
		.firstIndex = desc.indexCount, .indexCount = patchIndexCount, .material = firstMaterial, .firstInstance = instance, .bounds = patch});
	desc.submeshes.push_back(ModelSubmesh{
		.firstIndex = desc.indexCount + patchIndexCount,
		.indexCount = indexCount - patchIndexCount,
		.material = firstMaterial + 1,
		.firstInstance = instance,
		.bounds = all});
	for (const char* name : {"Ground", "Ground Horizon"})
	{
		auto& material = desc.materials.emplace_back();
		material.name = name;
		material.roughness = kRoughness;
	}
	staged.untracedMaterial = static_cast<size_t>(firstMaterial + 1);
	desc.instances.emplace_back(1.0F);
	desc.bounds.Merge(patch);
	desc.indexCount += indexCount;
	desc.vertexCount += vertexCount;
	if (bvh != ModelBvh::kNone)
		staged.bvh.reset();

	return FitsDevice(device, desc, desc.name);
}

// uploads a model's staged indices and vertices on the transfer queue (see Model::Load)
// each instance's transform and its inverse transpose (for the normals), as ModelInstance
static void WriteRestInstances(const ModelDesc& desc, std::span<std::byte> memory)
{
	auto* instances = reinterpret_cast<ModelInstance*>(memory.data());
	for (size_t instanceIt = 0; instanceIt < desc.instances.size(); instanceIt++)
	{
		const auto& transform = desc.instances[instanceIt];
		auto inverseTranspose = glm::transpose(glm::inverse(transform));
		std::memcpy(&instances[instanceIt].modelTransform[0][0], glm::value_ptr(transform), sizeof(float) * 16);
		std::memcpy(&instances[instanceIt].inverseTransposeModelTransform[0][0], glm::value_ptr(inverseTranspose), sizeof(float) * 16);
	}
}

// uploads a model's staged indices, vertices and skin vertices on the transfer queue (see Model::Load). its instances
// go in a device local buffer too, unless it moves: then each frame has a host visible instance and joint buffer,
// which Model::Animate writes (starting at rest)
[[nodiscard]] static std::shared_ptr<Model> UploadStaged(Device& device, Staged&& staged, ModelBvh bvh)
{
	using namespace rhi;

	ZoneScopedN("gfx::Model::Upload");

	auto& [desc, indexStaging, vertexStaging, skinStaging, morphStaging, bvhData, untracedMaterial] = staged;
	std::string filePath = desc.name; // for the buffers' names: desc is moved into the model
	bool moves = !desc.animation.Empty();
	// the device's ray queries trace the triangles themselves where it has them (see AccelerationStructures), else gfx's BVHs
	bool rayQueries = bvh == ModelBvh::kRayQueries && device.GetLimits().rayQuery;
	std::optional<ModelRayQueries> rayQueryGeometries;
	std::vector<bvh::RayQueryGeometry> movingRayQueryGeometries; // their entries in the shaders' table, after what doesn't move's
	std::vector<bvh::RayQueryGeometry> movingGlassRayQueryGeometries; // and the glass that moves', after the glass's
	if (rayQueries)
		rayQueryGeometries.emplace();

	ModelBuffers buffers;
	Buffer instanceStaging;
	std::unique_ptr<bvh::Moving> movingBvh;
	std::unique_ptr<bvh::Moving> movingGlass;
	// (what moves at rest: the joint matrices and the instances, which the moving BVH and the emitters that move start from)
	std::vector<SceneMatrix> joints;
	std::vector<ModelInstance> restInstances;
	if (moves)
	{
		auto worlds = EvaluateNodes(desc.animation, desc.animation.animations.size(), 0.0F);
		auto visible = NodeVisibility(desc.animation, desc.animation.pointerDefaults);
		joints.assign(std::max<size_t>(desc.animation.jointCount, 1), mesh::kIdentityTransform);
		WriteJoints(desc.animation, worlds, joints);
		restInstances.resize(desc.instances.size());
		WriteRestInstances(desc, std::as_writable_bytes(std::span(restInstances)));
		WriteInstances(desc.animation, worlds, visible, std::as_writable_bytes(std::span(restInstances)));
		for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
		{
			auto& instances = buffers.instances.emplace_back(BufferCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("{} (instances {})", filePath, frameIt)),
				desc.instances.size() * sizeof(ModelInstance),
				BufferUsage::kStorage,
				MemoryProperty::kHostVisible});
			auto memory = instances.Map();
			WriteRestInstances(desc, memory);
			WriteInstances(desc.animation, worlds, visible, memory);
			instances.Flush(0, memory.size());
			instances.Unmap();

			auto& jointBuffer = buffers.joints.emplace_back(BufferCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("{} (joints {})", filePath, frameIt)),
				joints.size() * sizeof(SceneMatrix),
				BufferUsage::kStorage,
				MemoryProperty::kHostVisible});
			auto jointMemory = jointBuffer.Map();
			std::memcpy(jointMemory.data(), joints.data(), jointMemory.size());
			jointBuffer.Flush(0, jointMemory.size());
			jointBuffer.Unmap();
		}

		// the indirect lighting's BVH of what moves (see bvh::Moving), placed at rest: its tree, and every frame's buffers
		// until Animate places it, start there; and for the device's ray queries' paths through the glass, the transmissive
		// surfaces that move, their corners after what moves' in the same buffers
		// (none without the BVHs, see ModelBvh: what moves would then be traced alone)
		if (bvh != ModelBvh::kNone)
		{
			auto indices = indexStaging.Map();
			auto vertices = vertexStaging.Map();
			auto skinVertices = skinStaging.IsValid() ? skinStaging.Map() : std::span<std::byte>{};
			auto morphDeltas = morphStaging.IsValid() ? morphStaging.Map() : std::span<std::byte>{};
			auto makeMoving = [&](bool tree, bool glass)
			{
				auto moving = std::make_unique<bvh::Moving>(
					desc,
					std::span(reinterpret_cast<const uint32_t*>(indices.data()), desc.indexCount),
					std::span(reinterpret_cast<const VertexP3fN3fTa4fT014fC4f*>(vertices.data()), desc.vertexCount),
					std::span(reinterpret_cast<const SkinVertex*>(skinVertices.data()), skinVertices.size() / sizeof(SkinVertex)),
					std::span(reinterpret_cast<const MorphDelta*>(morphDeltas.data()), morphDeltas.size() / sizeof(MorphDelta)),
					core::Application::Get()->GetExecutor(),
					tree,
					glass);
				if (moving->Empty())
					return std::unique_ptr<bvh::Moving>();
				moving->Place(joints, desc.morphWeights, restInstances);
				return moving;
			};
			movingBvh = makeMoving(!rayQueries, false);
			if (rayQueries)
				movingGlass = makeMoving(false, true);
			for (auto* staging : {&indexStaging, &vertexStaging, &skinStaging, &morphStaging})
				if (staging->IsValid())
					staging->Unmap();
			uint32_t opaqueCornerCount = movingBvh ? movingBvh->CornerCount() : 0;
			uint32_t glassCornerCount = movingGlass ? movingGlass->CornerCount() : 0;
			if (movingBvh && rayQueries)
			{
				movingRayQueryGeometries = movingBvh->RayQueryGeometries();
				for (const auto& geometry : movingRayQueryGeometries)
					rayQueryGeometries->movingGeometries.push_back(AccelerationStructures::Geometry{
						.first = geometry.instance,
						.triangleCount = geometry.triangleCount,
						.opaque = (geometry.flags & SHADER_TYPES_BVH_TRIANGLE_FLAG_ALPHA_MASKED) == 0U});
			}
			if (movingGlass)
			{
				movingGlassRayQueryGeometries = movingGlass->RayQueryGeometries();
				for (auto& geometry : movingGlassRayQueryGeometries)
				{
					geometry.instance += opaqueCornerCount;
					rayQueryGeometries->movingGlassGeometries.push_back(
						AccelerationStructures::Geometry{.first = geometry.instance, .triangleCount = geometry.triangleCount});
				}
			}
			if (movingBvh || movingGlass)
				for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
				{
					auto hostVisible = [&](std::string_view what, size_t size, BufferUsage usage = BufferUsage::kStorage)
					{
						return Buffer(BufferCreateDesc{
							device.CreateDeviceObjectCreateDesc(std::format("{} ({} {})", filePath, what, frameIt)),
							size,
							usage,
							MemoryProperty::kHostVisible});
					};
					if (rayQueries)
					{
						auto& corners = buffers.bvhMovingTriangles.emplace_back(hostVisible(
							"moving ray query corners",
							static_cast<size_t>(opaqueCornerCount + glassCornerCount) * sizeof(glm::vec4),
							BufferUsage::kStorage | BufferUsage::kAccelerationStructureInput | BufferUsage::kDeviceAddress));
						WriteMovingRayQueryCorners(movingBvh.get(), movingGlass.get(), corners);
						continue;
					}
					buffers.bvhMovingNodes.push_back(hostVisible("moving bvh nodes", movingBvh->NodeFloat4Count() * sizeof(glm::vec4)));
					buffers.bvhMovingTriangles.push_back(
						hostVisible("moving bvh triangles", movingBvh->TriangleFloat4Count() * sizeof(glm::vec4)));
					WriteMovingBvh(*movingBvh, buffers.bvhMovingNodes.back(), buffers.bvhMovingTriangles.back());
				}
		}
	
	}
	else
	{
		// filled before taking the queue's lock
		instanceStaging = Buffer::CreateStaging(
			device.CreateDeviceObjectCreateDesc(std::format("{} (instance staging)", filePath)),
			desc.instances.size() * sizeof(ModelInstance));
		auto memory = instanceStaging.Map();
		WriteRestInstances(desc, memory);
		instanceStaging.Unmap();
	}

	// the morph weights, at their defaults until Model::Animate moves them (a merged set keeps them there)
	if (!desc.morphWeights.empty())
	{
		for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
		{
			auto& weightBuffer = buffers.morphWeights.emplace_back(BufferCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("{} (morph weights {})", filePath, frameIt)),
				desc.morphWeights.size() * sizeof(float),
				BufferUsage::kStorage,
				MemoryProperty::kHostVisible});
			auto weightMemory = weightBuffer.Map();
			std::memcpy(weightMemory.data(), desc.morphWeights.data(), weightMemory.size());
			weightBuffer.Flush(0, weightMemory.size());
			weightBuffer.Unmap();
		}
	}

	// the indirect lighting's BVH over what doesn't move, staged before taking the queue's lock
	Buffer bvhNodeStaging;
	Buffer bvhTriangleStaging;
	Buffer bvhTransformStaging; // the ray queries' (see AccelerationStructures)
	// the model's from its cache, a merged set's built now from the staged triangles
	bvh::Data bvhStatic;
	if (rayQueries)
	{
		// what the device's ray queries' structures are built of instead (see AccelerationStructures): the model's indices
		// and vertices, and per geometry its transform and its entry in the shaders' table (HARDWARE_RAY_QUERY_GEOMETRY_*): what
		// doesn't move's, what moves' (their entries were missing, so a ray meeting what moves read past the table: its
		// material none, and past its first geometry the wrong corners), then the glass's, then the glass's that moves
		auto geometries = bvh::RayQueryGeometries(desc, untracedMaterial);
		auto glassGeometries = bvh::RayQueryGlassGeometries(desc);
		if (!geometries.empty() || !movingRayQueryGeometries.empty() || !glassGeometries.empty() || !movingGlassRayQueryGeometries.empty())
		{
			std::vector<glm::uvec4> table;
			std::vector<std::array<float, 12>> transforms;
			auto place = [&](const bvh::RayQueryGeometry& geometry)
			{
				// the instance's rows (glm's columns' elements)
				const glm::mat4& transform = desc.instances[geometry.instance];
				auto& rows = transforms.emplace_back();
				for (int rowIt = 0; rowIt < 3; rowIt++)
					for (int columnIt = 0; columnIt < 4; columnIt++)
						rows[static_cast<size_t>((rowIt * 4) + columnIt)] = transform[columnIt][rowIt];
			};
			for (const auto& geometry : geometries)
			{
				rayQueryGeometries->staticGeometries.push_back(AccelerationStructures::Geometry{
					.first = geometry.firstIndex,
					.triangleCount = geometry.triangleCount,
					.opaque = (geometry.flags & SHADER_TYPES_BVH_TRIANGLE_FLAG_ALPHA_MASKED) == 0U});
				table.emplace_back(geometry.flags, geometry.firstIndex, geometry.instance, geometry.normalInstance);
				place(geometry);
			}
			for (const auto& geometry : movingRayQueryGeometries)
				table.emplace_back(geometry.flags, geometry.firstIndex, geometry.instance, geometry.normalInstance);
			for (const auto& geometry : glassGeometries)
			{
				rayQueryGeometries->glassGeometries.push_back(
					AccelerationStructures::Geometry{.first = geometry.firstIndex, .triangleCount = geometry.triangleCount});
				table.emplace_back(geometry.flags, geometry.firstIndex, geometry.instance, geometry.normalInstance);
				place(geometry);
			}
			for (const auto& geometry : movingGlassRayQueryGeometries)
				table.emplace_back(geometry.flags, geometry.firstIndex, geometry.instance, geometry.normalInstance);
			auto stage = [&](std::string_view what, std::span<const std::byte> bytes)
			{
				auto staging = Buffer::CreateStaging(device.CreateDeviceObjectCreateDesc(std::format("{} ({} staging)", filePath, what)), bytes.size());
				auto memory = staging.Map();
				std::memcpy(memory.data(), bytes.data(), bytes.size());
				staging.Unmap();
				return staging;
			};
			bvhTriangleStaging = stage("ray query geometries", std::as_bytes(std::span(table)));
			if (!transforms.empty())
				bvhTransformStaging = stage("ray query transforms", std::as_bytes(std::span(transforms)));
		}
	}
	else if (bvhData)
		bvhStatic = std::move(*bvhData);
	else
	{
		auto indices = indexStaging.Map();
		auto vertices = vertexStaging.Map();
		bvhStatic = BuildBvh(
			desc,
			std::span(reinterpret_cast<const uint32_t*>(indices.data()), desc.indexCount),
			std::span(reinterpret_cast<const VertexP3fN3fTa4fT014fC4f*>(vertices.data()), desc.vertexCount),
			filePath,
			untracedMaterial);
		vertexStaging.Unmap();
		indexStaging.Unmap();
	}
	if (bvhStatic.triangleCount > 0)
	{
		auto stage = [&](std::string_view what, std::span<const glm::vec4> values)
		{
			auto staging = Buffer::CreateStaging(
				device.CreateDeviceObjectCreateDesc(std::format("{} ({} staging)", filePath, what)), values.size_bytes());
			auto memory = staging.Map();
			std::memcpy(memory.data(), values.data(), values.size_bytes());
			staging.Unmap();
			return staging;
		};
		bvhNodeStaging = stage("bvh nodes", bvhStatic.nodes);
		bvhTriangleStaging = stage("bvh triangles", bvhStatic.triangles);
	}

	// its emissive triangles, as lights (see gfx/emitters.h), from the staged triangles: also before taking the queue's
	// lock. where some move, every frame's buffers, host visible, start with them at rest (Animate places them after)
	Buffer emitterStaging;
	Buffer emitterTreeStaging;
	uint32_t emitterCount = 0;
	std::unique_ptr<emitters::Moving> movingEmitters;
	{
		auto start = std::chrono::steady_clock::now();
		auto indices = indexStaging.Map();
		auto vertices = vertexStaging.Map();
		auto skinVertices = skinStaging.IsValid() ? skinStaging.Map() : std::span<std::byte>{};
		auto morphDeltas = morphStaging.IsValid() ? morphStaging.Map() : std::span<std::byte>{};
		auto built = emitters::Build(
			desc,
			std::span(reinterpret_cast<const uint32_t*>(indices.data()), desc.indexCount),
			std::span(reinterpret_cast<const VertexP3fN3fTa4fT014fC4f*>(vertices.data()), desc.vertexCount),
			std::span(reinterpret_cast<const SkinVertex*>(skinVertices.data()), skinVertices.size() / sizeof(SkinVertex)),
			std::span(reinterpret_cast<const MorphDelta*>(morphDeltas.data()), morphDeltas.size() / sizeof(MorphDelta)));
		for (auto* staging : {&indexStaging, &vertexStaging, &skinStaging, &morphStaging})
			if (staging->IsValid())
				staging->Unmap();
		if (!built.triangles.empty())
		{
			std::println(
				"{}: {} emitter triangles ({:.3g} of area of those that don't move), {} of them moving, a tree of {} nodes, in {:.0f} ms",
				filePath,
				built.triangles.size(),
				built.area,
				built.movingCount,
				built.nodes.size(),
				std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count());
			emitterCount = static_cast<uint32_t>(built.triangles.size());
			auto triangleBytes = std::as_bytes(std::span(built.triangles));
			auto nodeBytes = std::as_bytes(std::span(built.nodes));
			if (built.moving)
			{
				for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
					for (auto [what, bytes, frameBuffers] :
						 {std::tuple{"emitters", triangleBytes, &buffers.emitters}, std::tuple{"emitter tree", nodeBytes, &buffers.emitterTree}})
					{
						auto& buffer = frameBuffers->emplace_back(BufferCreateDesc{
							device.CreateDeviceObjectCreateDesc(std::format("{} ({} {})", filePath, what, frameIt)),
							bytes.size(),
							BufferUsage::kStorage,
							MemoryProperty::kHostVisible});
						auto memory = buffer.Map();
						std::memcpy(memory.data(), bytes.data(), bytes.size());
						buffer.Unmap();
					}
				movingEmitters = std::move(built.moving);
				for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
					WriteMovingEmitters(*movingEmitters, joints, desc.morphWeights, restInstances, buffers.emitters[frameIt], buffers.emitterTree[frameIt]);
			}
			else
			{
				auto stage = [&](std::string_view what, std::span<const std::byte> bytes)
				{
					auto staging = Buffer::CreateStaging(device.CreateDeviceObjectCreateDesc(std::format("{} ({} staging)", filePath, what)), bytes.size());
					auto memory = staging.Map();
					std::memcpy(memory.data(), bytes.data(), bytes.size());
					staging.Unmap();
					return staging;
				};
				emitterStaging = stage("emitters", triangleBytes);
				emitterTreeStaging = stage("emitter tree", nodeBytes);
			}
		}
	}

	// (the queues lock for their own submits: the upload is recorded from a pool of its own, beside whatever else records)
	auto graphicsQueueFamilyIndex = device.GetQueue(kQueueTypeGraphics).GetQueueFamilyIndex();

	std::shared_ptr<Model> model;
	{
		auto& transferQueue = device.GetQueue(kQueueTypeTransfer);

		// a command pool for the upload, handed back once it is submitted
		auto pool = transferQueue.AcquirePool();
		auto cmd = pool->Begin();

		std::vector<core::TaskHandle> timelineCallbacks;
		auto upload = [&](std::string_view what, uint64_t size, BufferUsage usage, Buffer&& staging)
		{
			core::TaskCreateInfo<void> transferDone;
			auto buffer = Buffer(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc(std::format("{} ({})", filePath, what)),
					size,
					usage | BufferUsage::kTransferDestination,
					MemoryProperty::kDeviceLocal},
				std::move(staging),
				cmd,
				transferDone);
			timelineCallbacks.emplace_back(transferDone.handle);
			return buffer;
		};
		// storage too: the indirect lighting's voxelizer reads the triangles in compute
		// and what the device's ray queries' structure of what doesn't move is built of (see AccelerationStructures)
		auto rayQueryInput = rayQueries ? BufferUsage::kAccelerationStructureInput | BufferUsage::kDeviceAddress : BufferUsage::kNone;
		buffers.index = upload(
			"indices", desc.indexCount * sizeof(uint32_t), BufferUsage::kIndex | BufferUsage::kStorage | rayQueryInput, std::move(indexStaging));
		buffers.vertex = upload(
			"vertices", desc.vertexCount * sizeof(VertexP3fN3fTa4fT014fC4f), BufferUsage::kVertex | BufferUsage::kStorage | rayQueryInput,
			std::move(vertexStaging));
		if (skinStaging.IsValid())
			buffers.skin = upload("skin vertices", desc.vertexCount * sizeof(SkinVertex), BufferUsage::kStorage, std::move(skinStaging));
		if (morphStaging.IsValid())
			buffers.morphDeltas =
				upload("morph deltas", desc.morphDeltaCount * sizeof(MorphDelta), BufferUsage::kStorage, std::move(morphStaging));
		if (!moves)
			buffers.instances.push_back(
				upload("instances", desc.instances.size() * sizeof(ModelInstance), BufferUsage::kStorage, std::move(instanceStaging)));
		if (bvhNodeStaging.IsValid())
		{
			auto nodeSize = bvhNodeStaging.GetDesc().size;
			auto triangleSize = bvhTriangleStaging.GetDesc().size;
			buffers.bvhNodes = upload("bvh nodes", nodeSize, BufferUsage::kStorage, std::move(bvhNodeStaging));
			buffers.bvhTriangles = upload("bvh triangles", triangleSize, BufferUsage::kStorage, std::move(bvhTriangleStaging));
		}
		else if (bvhTriangleStaging.IsValid()) // the ray queries' geometries
		{
			auto tableSize = bvhTriangleStaging.GetDesc().size;
			buffers.bvhTriangles = upload("ray query geometries", tableSize, BufferUsage::kStorage, std::move(bvhTriangleStaging));
			if (bvhTransformStaging.IsValid())
			{
				auto transformSize = bvhTransformStaging.GetDesc().size;
				buffers.bvhTransforms = upload(
					"ray query transforms", transformSize, BufferUsage::kAccelerationStructureInput | BufferUsage::kDeviceAddress,
					std::move(bvhTransformStaging));
			}
		}
		if (emitterStaging.IsValid())
		{
			auto size = emitterStaging.GetDesc().size;
			buffers.emitters.push_back(upload("emitters", size, BufferUsage::kStorage, std::move(emitterStaging)));
			auto treeSize = emitterTreeStaging.GetDesc().size;
			buffers.emitterTree.push_back(upload("emitter tree", treeSize, BufferUsage::kStorage, std::move(emitterTreeStaging)));
		}
		buffers.emitterCount = emitterCount;

		// (the value its submission signals is set once it is submitted, below)
		auto uploadInfo = Upload{
			.semaphore = &transferQueue.GetSemaphore(), .value = 0, .queueFamilyIndex = transferQueue.GetQueueFamilyIndex()};
		model = std::make_shared<Model>(
			std::move(desc), std::move(buffers), uploadInfo, std::move(movingBvh), std::move(movingGlass), std::move(movingEmitters),
			std::move(rayQueryGeometries));

		CommandEncoder encoder(cmd);
		for (const auto* buffer : model->GetUploadedBuffers())
			encoder.ReleaseOwnership(
				*buffer, uploadInfo.queueFamilyIndex, graphicsQueueFamilyIndex, PipelineStage::kTransfer, Access::kTransferWrite);
		cmd.End();

		// the caller may drop the model before the upload has completed, e.g. if the load it is part of is cancelled
		timelineCallbacks.emplace_back(core::CreateTask([model] {}).handle);

		auto syncInfo = transferQueue.AfterSubmitted(PipelineStage::kTransfer);
		syncInfo.callbacks = std::move(timelineCallbacks);
		model->SetUploadValue(transferQueue.Submit(std::move(syncInfo), std::move(cmd)));
	}

	return model;
}

} // namespace model

std::shared_ptr<Model> Model::Load(
	std::string_view filePath,
	std::atomic_uint8_t& progress,
	const mesh::ImportOptions& options,
	ModelBvh bvh,
	ModelGround ground,
	core::CancelledFn cancelled)
{
	ZoneScopedN("gfx::Model::Load");

	auto* rhi = rhi::GetRHI<kGraphicsApi>();
	ENSURE(rhi);
	auto& device = rhi->GetPrimaryDevice();

	auto staged = model::LoadStaged(device, filePath, progress, options, bvh, cancelled);
	if (!staged || cancelled()) // cancelled or failed
		return {};
	std::println("{}: its floor at {:.4g}, its lowest point at {:.4g} (its units)", filePath, staged->desc.floor, staged->desc.bounds.GetMin().y);
	auto framed = staged->desc.bounds;
	if (ground == ModelGround::kPlane && !model::AddGround(device, *staged, bvh))
		return {};
	if (ground == ModelGround::kOcean)
		model::AddOcean(*staged);
	auto model = model::UploadStaged(device, std::move(*staged), bvh);
	if (model)
	{
		model->myGround = ground;
		model->myFramedBounds = framed;
	}
	return model;
}

std::shared_ptr<Model> Model::LoadGroundPlane(ModelBvh bvh)
{
	ZoneScopedN("gfx::Model::LoadGroundPlane");

	auto* rhi = rhi::GetRHI<kGraphicsApi>();
	ENSURE(rhi);
	auto& device = rhi->GetPrimaryDevice();

	// (nothing but the plane: what it goes around is the room, see PlaceGround)
	model::Staged staged;
	staged.desc.name = "Ground plane";
	staged.desc.bounds = Bounds3f(
		glm::vec3(-0.5F * kGroundAloneRoom, 0.0F, -0.5F * kGroundAloneRoom), glm::vec3(0.5F * kGroundAloneRoom, kGroundAloneRoom, 0.5F * kGroundAloneRoom));
	auto framed = staged.desc.bounds;
	if (!model::AddGround(device, staged, bvh))
		return {};
	auto model = model::UploadStaged(device, std::move(staged), bvh);
	if (model)
	{
		model->myGround = ModelGround::kPlane;
		model->myFramedBounds = framed;
	}
	return model;
}

std::shared_ptr<Model> Model::Load(
	std::span<const std::string_view> filePaths,
	std::atomic_uint8_t& progress,
	ModelArrangement arrangement,
	ModelBvh bvh,
	ModelGround ground,
	core::CancelledFn cancelled,
	std::span<const mesh::ImportOptions> options)
{
	ZoneScopedN("gfx::Model::Load");

	ENSURE(!filePaths.empty());
	ENSURE(options.empty() || options.size() == filePaths.size());

	auto* rhi = rhi::GetRHI<kGraphicsApi>();
	ENSURE(rhi);
	auto& device = rhi->GetPrimaryDevice();

	// each file through its own cache entry, a set's on the executor's threads (see TaskExecutor::ForEach), kept in
	// their order (the arrangement's): the progress is the share of files done. in a set, files the importers don't
	// support (e.g. other encodings of a gltf model, see mesh::Unsupported) are left out; one that fails (or is
	// cancelled) fails the whole
	std::vector<std::optional<model::Staged>> loaded(filePaths.size());
	std::atomic_bool failed = false;
	std::atomic_size_t done = 0;
	auto loadFile = [&](size_t fileIt)
	{
		if (failed)
			return;

		if (filePaths.size() > 1)
		{
			if (auto reason = mesh::Unsupported(std::filesystem::path(filePaths[fileIt])))
			{
				std::println(stderr, "Skipped model {}: {}", filePaths[fileIt], *reason);
				progress = static_cast<uint8_t>(255 * ++done / filePaths.size());
				return;
			}
		}

		std::atomic_uint8_t fileProgress = 0;
		auto staged = model::LoadStaged(
			device, filePaths[fileIt], filePaths.size() == 1 ? progress : fileProgress, options.empty() ? mesh::ImportOptions{} : options[fileIt], bvh, cancelled);
		if (!staged) // cancelled or failed
		{
			failed = true;
			return;
		}
		loaded[fileIt] = std::move(*staged);
		progress = static_cast<uint8_t>(255 * ++done / filePaths.size());
	};
	if (filePaths.size() == 1)
		loadFile(0);
	else
		core::Application::Get()->GetExecutor().ForEach(filePaths.size(), loadFile);
	if (failed || cancelled())
		return {};

	std::vector<model::Staged> models;
	std::vector<size_t> modelFiles; // each model's file, its index in filePaths
	models.reserve(filePaths.size());
	for (size_t fileIt = 0; fileIt < loaded.size(); fileIt++)
		if (loaded[fileIt])
		{
			models.push_back(std::move(*loaded[fileIt]));
			modelFiles.push_back(fileIt);
		}
	if (models.empty())
	{
		std::println(stderr, "Failed to load model {}: none of its files are supported", filePaths.front());
		return {};
	}

	// copies of files, each with its variant (options given): their variants laid out, which keep the first file's scenes
	// and variants to choose from (a set has none), each file's copies in a group of their own (see Merge)
	bool variants = filePaths.size() > 1 && !options.empty();
	std::vector<size_t> groups(models.size(), 0);
	for (size_t modelIt = 1; variants && modelIt < models.size(); modelIt++)
		groups[modelIt] = groups[modelIt - 1] + (filePaths[modelFiles[modelIt]] == filePaths[modelFiles[modelIt - 1]] ? 0 : 1);
	auto scenes = models.front().desc.scenes;
	auto scene = models.front().desc.scene;
	auto variantNames = models.front().desc.variants;
	auto directory = std::filesystem::path(filePaths.front()).parent_path().string();
	auto name = filePaths.size() == 1 ? std::string(filePaths.front())
				: variants			  ? std::format("{} ({} variants)", groups.back() == 0 ? std::string(filePaths.front()) : directory, models.size())
									  : std::format("{} ({} models)", directory, filePaths.size());
	auto merged = model::Merge(device, std::move(models), groups, std::move(name), arrangement, ground);
	if (!merged)
		return {};
	if (variants)
	{
		merged->desc.scenes = std::move(scenes);
		merged->desc.scene = scene;
		merged->desc.variants = std::move(variantNames);
	}
	// its BVH built from the staged triangles once placed (by UploadStaged), unless none is wanted
	if (bvh == ModelBvh::kNone)
		merged->bvh = bvh::Data{};
	std::println("{}: its floor at {:.4g}, its lowest point at {:.4g} (its units)", merged->desc.name, merged->desc.floor, merged->desc.bounds.GetMin().y);
	auto framed = merged->desc.bounds;
	if (ground == ModelGround::kPlane && !model::AddGround(device, *merged, bvh))
		return {};
	if (ground == ModelGround::kOcean)
		model::AddOcean(*merged);

	auto model = model::UploadStaged(device, std::move(*merged), bvh);
	if (model)
	{
		model->myGround = ground;
		model->myFramedBounds = framed;
		if (variants)
			for (const auto& option : options)
				model->myLayout.push_back(option.variant ? std::optional<uint32_t>(static_cast<uint32_t>(*option.variant)) : std::nullopt);
	}
	return model;
}
//NOLINTEND(readability-magic-numbers)

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
