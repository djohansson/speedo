#pragma once

#include <gfx/accelerationstructures.h>
#include <gfx/asset.h>
#include <gfx/gpu.h>
#include <gfx/upload.h>
#include <gfx/shaders/types/draws.h>

#include <asset/shaders/vertex.h>

#include <core/bounds.h>
#include <core/cancelled.h>

#include <algorithm>
#include <array>
#include <atomic>
#include <cstdint>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

namespace bvh
{
class Moving;
}
namespace emitters
{
class Moving;
}

// the indices drawn with one material and topology, contiguous in the index buffer
struct ModelSubmesh
{
	uint32_t firstIndex = 0;
	uint32_t indexCount = 0;
	int32_t material = -1; // index into ModelDesc::materials, or -1 for none
	rhi::PrimitiveTopology topology = rhi::PrimitiveTopology::kTriangleList; // see mesh::Submesh::topology
	uint32_t firstInstance = 0; // see mesh::Submesh::firstInstance
	uint32_t instanceCount = 1;
	uint32_t mirroredInstanceCount = 0;
	int32_t skin = -1; // see mesh::Submesh::skin
	uint32_t morphTargetCount = 0; // see mesh::Submesh::morphTargetCount
	uint32_t morphDeltaBase = 0;
	uint32_t morphFirstVertex = 0;
	uint32_t morphWeightBase = 0;
	Bounds3f bounds; // see mesh::Submesh::bounds
	bool moves = false;
};

// where a frame puts a vertex of a submesh at rest (position), as the vertex shader's WorldPosition places it: morphed by
// the frame's weights (morphWeights, the model's) and the vertex's row of the submesh's morph deltas (row:
// ModelSubmesh::morphTargetCount of them), skinned by its joints and weights (skin, by the frame's joint matrices from
// jointBase: its skin's first; SHADER_TYPES_NOT_SKINNED for none), then by its instance (transform), for what the rays
// trace (bvh::Moving) and the emitters that move (emitters::Moving)
inline glm::vec3 PlaceVertex(
	const ModelSubmesh& submesh, glm::vec3 position, std::span<const MorphDelta> row, std::span<const float> morphWeights, const SkinVertex& skin,
	uint32_t jointBase, std::span<const SceneMatrix> joints, const glm::mat4& transform)
{
	for (uint32_t targetIt = 0; targetIt < submesh.morphTargetCount; targetIt++)
		if (float weight = morphWeights[submesh.morphWeightBase + targetIt]; weight != 0.0F)
			position += weight * glm::vec3(row[targetIt].position[0], row[targetIt].position[1], row[targetIt].position[2]);
	if (jointBase != SHADER_TYPES_NOT_SKINNED)
	{
		glm::mat4 matrix(0.0F);
		for (uint32_t jointIt = 0; jointIt < 4; jointIt++)
		{
			uint32_t shift = (jointIt % 2) * 16;
			uint32_t joint = (skin.joints[jointIt / 2] >> shift) & 0xFFFFU;
			float weight = static_cast<float>((skin.weights[jointIt / 2] >> shift) & 0xFFFFU) / 65535.0F;
			if (weight > 0.0F)
				matrix += weight * joints[jointBase + joint];
		}
		position = glm::vec3(matrix * glm::vec4(position, 1.0F));
	}
	return glm::vec3(transform * glm::vec4(position, 1.0F));
}

// textures are empty (see TextureRef) if the material has none
struct ModelMaterial
{
	std::string name;
	TextureRef diffuseTexture; // its colors are multiplied with the vertex colors
	TextureRef alphaTexture; // a mask, alpha tested
	TextureRef normalTexture; // a normal map, used rather than bumpTexture if there are both
	float normalScale = 1.0F; // see mesh::Material::normalScale
	glm::vec3 emissive{0.0F, 0.0F, 0.0F}; // see mesh::Material::emissive
	TextureRef emissiveTexture;
	TextureRef occlusionTexture; // see mesh::Material::occlusionTexture
	float occlusionStrength = 1.0F;
	float metallic = 0.0F; // see mesh::Material::metallic
	float roughness = 1.0F;
	TextureRef metallicRoughnessTexture;
	float specular = 1.0F; // see mesh::Material::specular, and the fields below
	TextureRef specularTexture;
	glm::vec3 specularColor{1.0F, 1.0F, 1.0F};
	TextureRef specularColorTexture;
	float ior = 1.5F;
	bool specularGlossiness = false;
	float glossiness = 1.0F;
	// see mesh::Material::clearcoat and sheenColor
	float clearcoat = 0.0F;
	TextureRef clearcoatTexture;
	float clearcoatRoughness = 0.0F;
	TextureRef clearcoatRoughnessTexture;
	TextureRef clearcoatNormalTexture;
	float clearcoatNormalScale = 1.0F;
	glm::vec3 sheenColor{};
	TextureRef sheenColorTexture;
	float sheenRoughness = 0.0F;
	TextureRef sheenRoughnessTexture;
	// see mesh::Material::transmission, thickness and dispersion
	float transmission = 0.0F;
	TextureRef transmissionTexture;
	float thickness = 0.0F;
	TextureRef thicknessTexture;
	glm::vec3 attenuationColor{1.0F, 1.0F, 1.0F};
	float attenuationDistance = 0.0F;
	float dispersion = 0.0F;
	// see mesh::Material::anisotropy and iridescence
	float anisotropy = 0.0F;
	float anisotropyRotation = 0.0F;
	TextureRef anisotropyTexture;
	float iridescence = 0.0F;
	TextureRef iridescenceTexture;
	float iridescenceIor = 1.3F;
	float iridescenceThicknessMin = 100.0F;
	float iridescenceThicknessMax = 400.0F;
	TextureRef iridescenceThicknessTexture;
	// see mesh::Material::diffuseTransmission
	float diffuseTransmission = 0.0F;
	TextureRef diffuseTransmissionTexture;
	glm::vec3 diffuseTransmissionColor{1.0F, 1.0F, 1.0F};
	TextureRef diffuseTransmissionColorTexture;
	// see mesh::Material::retroreflection
	float retroreflection = 0.0F;
	TextureRef retroreflectionTexture;
	// see mesh::Material::volumeScatter
	bool volumeScatter = false;
	glm::vec3 multiscatterColor{0.0F, 0.0F, 0.0F};
	TextureRef multiscatterColorTexture;
	bool unlit = false;
	TextureRef bumpTexture; // a height map or a normal map
	float bumpScale = 1.0F; // for a bump texture that is a height map: see image::Options::bumpScale
	float alphaCutoff = 0.5F; // see mesh::Material::alphaCutoff
	bool doubleSided = false; // see mesh::Material::doubleSided
	bool blend = false; // see mesh::Material::blend
};

struct ModelDesc
{
	std::string name;
	Bounds3f bounds;
	// the height of its floor (world space, its units): the lowest under which a tenth of its upward facing area lies, what
	// lies on the ground lies on (the fog's banks); its bounds' lowest where nothing faces up
	float floor = 0.0F;
	// where the sea's mean surface is (world space, its units) for a model made for the sea, which says so (see
	// mesh::Mesh::waterLine; a set's the first of its files' that has one, placed): the ocean's sea level is over it, else
	// over its lowest point, as a ground plane would be (see AddOcean)
	std::optional<float> waterLine;
	uint32_t indexCount = 0; // uint32_t indices: triangle, line or point lists (see ModelSubmesh::topology)
	uint32_t vertexCount = 0; // VertexP3fN3fTa4fT014fC4f vertices (see asset/shaders/vertex.h)
	std::vector<ModelSubmesh> submeshes;
	std::vector<ModelMaterial> materials;
	// column major instance transforms (see mesh::Mesh::instances), in the model's instance buffer (gModelInstances)
	std::vector<glm::mat4> instances;
	// the file's scenes and which one this is (see mesh::Mesh::scenes). none for a set of several files
	std::vector<std::string> scenes;
	uint32_t scene = 0;
	// the file's material variants and which one this is (see mesh::Mesh::variants). none for a set of several files
	std::vector<std::string> variants;
	std::optional<uint32_t> variant;
	// the file's cameras (see mesh::Mesh::cameras). none for a set of several files (see Model::Load)
	std::vector<SceneCamera> cameras;
	// the file's lights (see mesh::Mesh::lights). none for a set of several files, which get the default light
	std::vector<SceneLight> lights;
	// what moves and collides (see mesh::Mesh::physics). none for a set of several files
	asset::physics::Bodies physics;
	// what moves (see mesh::Mesh::animation). a set of several files', each under a node placing it (see Model::Load)
	SceneAnimationData animation;
	bool skinned = false; // whether it has skin vertices (SkinVertex, vertexCount of them, in their own buffer)
	uint32_t morphDeltaCount = 0; // MorphDelta in their own buffer (see mesh::Mesh::morphDeltas)
	std::vector<float> morphWeights; // the default morph weights (see mesh::Mesh::morphWeights)
};

// a model's gpu buffers: the instance and joint buffers are one per frame (host visible, see Model::Animate) if it moves,
// else one device local instance buffer and no joints
struct ModelBuffers
{
	Buffer index;
	Buffer vertex;
	Buffer skin; // SkinVertex per vertex, if ModelDesc::skinned
	std::vector<Buffer> instances; // ModelInstance per ModelDesc::instances
	std::vector<Buffer> joints; // ModelDesc::animation.jointCount joint matrices (at least one)
	Buffer morphDeltas; // MorphDelta, ModelDesc::morphDeltaCount of them, if any
	std::vector<Buffer> morphWeights; // per frame, host visible: ModelDesc::morphWeights' count of weights, if any
	// the indirect lighting's ray tracing structure over what doesn't move (see gfx/bvh.h), if there is any (where the
	// device's ray queries trace instead, see AccelerationStructures: no nodes, the geometries' table in bvhTriangles,
	// HARDWARE_RAY_QUERY_GEOMETRY_*, and their transforms in bvhTransforms)
	Buffer bvhNodes;
	Buffer bvhTriangles;
	Buffer bvhTransforms;
	// and of what moves (see bvh::Moving), per frame, host visible: its nodes and triangles (with ray queries, its corners
	// alone, see bvh::Moving::WriteRayQueryCorners, then the transmissive surfaces' that move)
	std::vector<Buffer> bvhMovingNodes;
	std::vector<Buffer> bvhMovingTriangles;
	// its emissive triangles and the tree over them (see gfx/emitters.h), if any, and how many: one device local buffer of
	// each where none moves, else per frame, host visible, which Model::Animate writes those that move into (emitters::Moving)
	std::vector<Buffer> emitters;
	std::vector<Buffer> emitterTree;
	uint32_t emitterCount = 0;
};

// the geometries the device's ray queries trace of a model (see AccelerationStructures), of what doesn't move (the
// model's indices and vertices, placed by ModelBuffers::bvhTransforms) and of what moves (ModelBuffers::bvhMovingTriangles'
// corners)
struct ModelRayQueries
{
	std::vector<AccelerationStructures::Geometry> staticGeometries;
	std::vector<AccelerationStructures::Geometry> movingGeometries;
	std::vector<AccelerationStructures::Geometry> glassGeometries; // placed by bvhTransforms after what doesn't move's
	std::vector<AccelerationStructures::Geometry> movingGlassGeometries; // their corners after what moves'
};

// how several model files loaded as one (Model::Load of several) are placed: side by side in a grid in the xy plane,
// each scaled to the same size and centered in its cell (sets of variants, whose files needn't share a scale), as
// authored, each at its own coordinates (the parts of one scene), or one behind the other, going back from the camera
// (-z) as side by side's rows do: files' material variants laid out to compare (the user's call, see
// Scene::LoadVariants), each file's copies in a column, the files' columns side by side
enum class ModelArrangement : uint8_t
{
	kSideBySide,
	kAsAuthored,
	kBehindEachOther,
};

// what a model is loaded standing on (see Model::Load): nothing, or a plane of light gray squares, checkered, under
// it and out to the horizon, for its shadows and caustics to land on, and the sky's air to be seen over (the Environment
// window's Ground plane, on by default since 2026-11-04; alone with no model, see Model::LoadGroundPlane), or the ocean in its place (docs/ocean-plan.md: the scene's, drawn by the
// renderer with a model on it or none; a model on it has its floor at the plane's height, the sea level, and the plane's
// patch in its bounds, nothing else of it)
enum class ModelGround : uint8_t
{
	kNone,
	kPlane,
	kOcean,
};

// the room over a ground with no model on it, units a side, standing on the origin (Model::LoadGroundPlane, and the sea
// alone, see Scene::SetGround): what the views frame
constexpr float kGroundAloneRoom = 10.0F;

// the ground plane's pattern (MaterialData::groundPattern, GroundPattern in texturing.slang; the Environment window's):
// squares of a meter, checkered, or bands that zigzag
enum class GroundPattern : uint8_t
{
	kChecker,
	kZigzag,
};
constexpr std::array<std::string_view, 2> kGroundPatternNames{"checker", "zigzag"};

// the ground plane's pattern's contrast (see MaterialData::checker): its base color is its mean gray times 1 + this or
// 1 - this
constexpr float kGroundChecker = 1.0F / 9.0F;

// whether a model is loaded with its BVHs (see gfx/bvh.h), which its rays trace: the traced shadows, the emitters' shadows
// and the indirect lighting's (the renderer leaves out what needs them where a model has none). none for a scene that
// traces no rays (the file browser's preview): a file's isn't read from its cache, nor a set's built (seconds for San
// Miguel's archive, which a preview given up kept building)
// kRayQueries: for the device's ray queries, which then trace its triangles in place of the BVHs (see
// AccelerationStructures), where it has them: the scene's choice (Scene::Settings::hardwareRayQueries)
enum class ModelBvh : uint8_t
{
	kBuild,
	kNone,
	kRayQueries,
};

// a mesh on the gpu: its index, vertex and instance buffers, drawn a submesh (material, topology and instances) at a time
class Model final
{
public:
	// with rayQueries, makes the structures the device's ray queries trace (see AccelerationStructures) of buffers' triangles
	// (movingGlass: the transmissive surfaces that move, see bvh::Moving, null if none)
	Model(
		ModelDesc&& desc,
		ModelBuffers&& buffers,
		const Upload& upload,
		std::unique_ptr<bvh::Moving>&& movingBvh,
		std::unique_ptr<bvh::Moving>&& movingGlass,
		std::unique_ptr<emitters::Moving>&& movingEmitters,
		std::optional<ModelRayQueries>&& rayQueries = std::nullopt) noexcept;
	Model(const Model&) = delete;
	Model(Model&&) noexcept = delete;
	~Model();

	Model& operator=(const Model&) = delete;
	Model& operator=(Model&&) noexcept = delete;

	[[nodiscard]] const ModelDesc& GetDesc() const noexcept { return myDesc; }
	[[nodiscard]] const Buffer& GetIndexBuffer() const noexcept { return myBuffers.index; }
	[[nodiscard]] const Buffer& GetVertexBuffer() const noexcept { return myBuffers.vertex; }
	// SkinVertex per vertex, or null if it has no skinned submeshes
	[[nodiscard]] const Buffer* GetSkinBuffer() const noexcept { return myBuffers.skin.IsValid() ? &myBuffers.skin : nullptr; }
	// ModelInstance (gfx/shaders/types/materials.h) per ModelDesc::instances, for a frame: the transform and its inverse
	// transpose
	[[nodiscard]] const Buffer& GetInstanceBuffer(size_t frameIndex) const noexcept
	{
		return myBuffers.instances[myBuffers.instances.size() == 1 ? 0 : frameIndex];
	}
	// its morph deltas, and a frame's morph weights (see MorphDelta in asset/shaders/vertex.h), or null if it has none
	// whether its rays have anything to trace: a BVH, of what doesn't move or what moves (or the triangles the device's ray
	// queries trace instead, see GetAccelerationStructures)
	[[nodiscard]] bool HasBvh() const noexcept { return myBuffers.bvhNodes.IsValid() || myBuffers.bvhTriangles.IsValid() || myMovingBvh != nullptr; }
	// whether it has a BVH of what moves (see bvh::Moving), and a frame's buffers of it (see ModelBuffers)
	[[nodiscard]] bool HasMovingBvh() const noexcept { return myMovingBvh != nullptr; }
	[[nodiscard]] const Buffer* GetMovingBvhNodeBuffer(size_t frameIndex) const noexcept
	{
		return frameIndex < myBuffers.bvhMovingNodes.size() ? &myBuffers.bvhMovingNodes[frameIndex] : nullptr;
	}
	[[nodiscard]] const Buffer* GetMovingBvhTriangleBuffer(size_t frameIndex) const noexcept
	{
		return frameIndex < myBuffers.bvhMovingTriangles.size() ? &myBuffers.bvhMovingTriangles[frameIndex] : nullptr;
	}
	// what the device's ray queries trace of it (see AccelerationStructures), or null where they don't, or it has no BVHs
	[[nodiscard]] AccelerationStructures* GetAccelerationStructures() const noexcept { return myAccelerationStructures.get(); }
	// its emissive triangles (EmitterTriangle, see gfx/emitters.h) and their tree as a frame has them, or null if none emits,
	// and how many
	[[nodiscard]] const Buffer* GetEmitterBuffer(size_t frameIndex) const noexcept
	{
		return myBuffers.emitters.empty() ? nullptr : &myBuffers.emitters[std::min(frameIndex, myBuffers.emitters.size() - 1)];
	}
	[[nodiscard]] const Buffer* GetEmitterTreeBuffer(size_t frameIndex) const noexcept
	{
		return myBuffers.emitterTree.empty() ? nullptr : &myBuffers.emitterTree[std::min(frameIndex, myBuffers.emitterTree.size() - 1)];
	}
	[[nodiscard]] uint32_t GetEmitterCount() const noexcept { return myBuffers.emitterCount; }
	// the BVH's nodes and triangles (see bvh::Data), or null if it has none
	[[nodiscard]] const Buffer* GetBvhNodeBuffer() const noexcept { return myBuffers.bvhNodes.IsValid() ? &myBuffers.bvhNodes : nullptr; }
	[[nodiscard]] const Buffer* GetBvhTriangleBuffer() const noexcept
	{
		return myBuffers.bvhTriangles.IsValid() ? &myBuffers.bvhTriangles : nullptr;
	}
	[[nodiscard]] const Buffer* GetMorphDeltaBuffer() const noexcept { return myBuffers.morphDeltas.IsValid() ? &myBuffers.morphDeltas : nullptr; }
	[[nodiscard]] const Buffer* GetMorphWeightBuffer(size_t frameIndex) const noexcept
	{
		return frameIndex < myBuffers.morphWeights.size() ? &myBuffers.morphWeights[frameIndex] : nullptr;
	}
	// the joint matrices for a frame, or null if it doesn't move
	[[nodiscard]] const Buffer* GetJointBuffer(size_t frameIndex) const noexcept
	{
		return frameIndex < myBuffers.joints.size() ? &myBuffers.joints[frameIndex] : nullptr;
	}
	// the buffers the upload filled, which the graphics queue acquires (see GetUpload)
	[[nodiscard]] std::vector<const Buffer*> GetUploadedBuffers() const;
	[[nodiscard]] bool Moves() const noexcept { return !myDesc.animation.Empty(); }

	// writes a frame's instance and joint buffers with a pose (see ScenePose: an animation at a time, looping, or the rest
	// pose), crossfaded in over from by weight (see EvaluateNodes; 1: pose alone), its rigid bodies' nodes where they are
	// put. call on the draw thread, once the frame's previous use of its buffers is done.
	void Animate(
		size_t frameIndex, const ScenePose& pose, const ScenePose& from = {}, float weight = 1.0F, bool placeBvh = true,
		std::span<const ScenePlacement> bodies = {});
	// what the last Animate (or the rest pose) left: the pointer values (see ScenePointerTarget, for the materials and
	// texture transforms to follow), and the lights (ModelDesc::lights, the linked ones where their nodes are). call on
	// the draw thread.
	[[nodiscard]] std::span<const float> GetPointerValues() const noexcept { return myPointerValues; }
	[[nodiscard]] std::span<const SceneLight> GetLights() const noexcept { return myLights; }
	// and the cameras (ModelDesc::cameras, the animated ones as Animate left them)
	[[nodiscard]] std::span<const SceneCamera> GetCameras() const noexcept { return myCameras; }
	// whether Animate changes lights (that follow nodes, or whose values animate) or cameras (SceneCamera::animated)
	[[nodiscard]] bool AnimatesLights() const noexcept;
	[[nodiscard]] bool AnimatesCameras() const noexcept;
	// the upload of its buffers, which gpu work that uses them must wait for and acquire them from
	[[nodiscard]] const Upload& GetUpload() const noexcept { return myUpload; }
	// the value the upload's submission signals: the load's to set once it has submitted, the model its alone until then
	void SetUploadValue(uint64_t value) noexcept { myUpload.value = value; }

	// loads a model file (.obj, .gltf or .glb) through the asset cache (see core::file::LoadAsset and mesh::Import) and
	// uploads it on the
	// primary device's transfer queue. returns once the upload is submitted (see GetUpload), or null if the load was
	// cancelled (the application is exiting, or cancelled says so: a preview the browser no longer wants), or failed (the reason is printed to stderr).
	// options: a gltf file's scene and material variant to load (see mesh::ImportOptions), else its default ones.
	// ground: a plane added under it (see ModelGround), which its bounds take in, and GetFramedBounds leaves out
	[[nodiscard]] static std::shared_ptr<Model> Load(
		std::string_view filePath,
		std::atomic_uint8_t& progress,
		const mesh::ImportOptions& options = {},
		ModelBvh bvh = ModelBvh::kBuild,
		ModelGround ground = ModelGround::kNone,
		core::CancelledFn cancelled = core::NeverCancelled);
	// the ground plane alone, with no model file on it (the Environment window's Ground plane with no model open): its
	// patch and rings (see ModelGround::kPlane) about the origin, under a room of kGroundAloneRoom units a side over it,
	// which is what the views frame (GetFramedBounds). null if it doesn't fit the device
	[[nodiscard]] static std::shared_ptr<Model> LoadGroundPlane(ModelBvh bvh = ModelBvh::kBuild);

	// loads several model files (each through its own cache entry) as one, arranged (see ModelArrangement): side by side
	// for sets of variants, such as an archive's models, or the encodings of a gltf model. files the importers don't
	// support (see mesh::Unsupported) are skipped. options: each file's (a gltf file's scene and material variant), else
	// their defaults; given, they lay the files' variants out (copies of files, each with its variant, a file's copies
	// together: see GetLayout). null if any load is cancelled or fails.
	[[nodiscard]] static std::shared_ptr<Model> Load(
		std::span<const std::string_view> filePaths,
		std::atomic_uint8_t& progress,
		ModelArrangement arrangement = ModelArrangement::kSideBySide,
		ModelBvh bvh = ModelBvh::kBuild,
		ModelGround ground = ModelGround::kNone,
		core::CancelledFn cancelled = core::NeverCancelled,
		std::span<const mesh::ImportOptions> options = {});

	// what it was loaded standing on (see ModelGround), and its bounds without it: what the views frame and orbit
	// (ModelDesc::bounds has the ground's patch around it too, which the shadows and the indirect lighting take in, not
	// what reaches to the horizon; its submesh's bounds do, which the culling goes by)
	[[nodiscard]] ModelGround GetGround() const noexcept { return myGround; }
	// the ground's materials (its last two, see AddGround), if it stands on one: its patch around the model's, which takes
	// what it casts and the light it gives, and its rings out to the horizon's, which are drawn alone (no shadows cast, no
	// voxels, not in the rays' structures: their triangles, a million times the model's size, made every ray query of
	// KosmicKrisp's structures ten times as dear, the helmet on the ground 113 ms a frame, 20 without them)
	[[nodiscard]] std::optional<size_t> GetGroundMaterial() const noexcept
	{
		return myGround == ModelGround::kPlane && myDesc.materials.size() >= 2 ? std::optional<size_t>(myDesc.materials.size() - 2) : std::nullopt;
	}
	[[nodiscard]] std::optional<size_t> GetHorizonMaterial() const noexcept
	{
		return myGround == ModelGround::kPlane && myDesc.materials.size() >= 2 ? std::optional<size_t>(myDesc.materials.size() - 1) : std::nullopt;
	}

	[[nodiscard]] const Bounds3f& GetFramedBounds() const noexcept { return myFramedBounds; }
	// where it lays files' material variants out (see Load of several): the variant each of its files was loaded with, in
	// their order (none: its default materials; a file skipped too, see mesh::Unsupported), empty otherwise
	[[nodiscard]] std::span<const std::optional<uint32_t>> GetLayout() const noexcept { return myLayout; }

private:
	ModelDesc myDesc;
	ModelGround myGround = ModelGround::kNone;
	Bounds3f myFramedBounds;
	std::vector<std::optional<uint32_t>> myLayout;
	ModelBuffers myBuffers;
	Upload myUpload;
	std::unique_ptr<bvh::Moving> myMovingBvh; // placed by Animate, null if nothing moves (or the rays walk the voxels)
	std::unique_ptr<bvh::Moving> myMovingGlass; // placed by Animate, the device's ray queries' alone, null if no glass moves
	std::unique_ptr<emitters::Moving> myMovingEmitters; // placed by Animate, null if no emitter moves
	std::unique_ptr<AccelerationStructures> myAccelerationStructures; // see GetAccelerationStructures
	// the joint matrices Animate writes, kept between its calls
	std::vector<SceneMatrix> myJoints;
	std::vector<float> myPointerValues;
	std::vector<SceneLight> myLights;
	std::vector<SceneCamera> myCameras;
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
