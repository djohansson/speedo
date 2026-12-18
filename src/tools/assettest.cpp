// imports models and images the way the client does (asset::mesh::Import, asset::image::Import) and checks the results.
// usage: assettest [--models-only | --images-only] <file, directory or zip archive>...; assettest --ocean-dump <file>;
// assettest --air-dump <file>
// directories (and zip archives, extracted to a temporary directory) are searched recursively for models (.obj, .gltf, .glb) and images. the textures that models' materials name are
// checked too. prints one line per asset (PASS, WARN or FAIL, with details) and a summary, and exits with 1 if any
// asset failed.

#include <gfx/environment.h>
#include <gfx/environmentbrdf.h>
#include <gfx/lens.h>
#include <asset/shaders/vertex.h>
#include <gfx/shaders/types/lens.h>
#include <gfx/shaders/types/ocean.h>
#include <gfx/shaders/types/sky.h>
#include "environmentkernels.h"
#include "bvhkernelsbridge.h"
#include "oceankernelsbridge.h"
#include <gfx/ocean.h>
#include <gfx/bvh.h>
#include <asset/environment.h>
#include <asset/imageimport.h>
#include <asset/gltfimport.h>
#include <asset/meshimport.h>
#include <asset/sceneanimation.h>
#include <world/air.h>
#include <world/bodies.h>
#include <world/physics.h>
#include <world/sea.h>
#include <core/taskexecutor.h>
#include <core/zip.h>

#define BCDEC_IMPLEMENTATION
#define BCDEC_STATIC
#include <bcdec.h>

#include <glm/glm.hpp>
#include <glm/gtc/packing.hpp>
#include <glm/gtc/type_ptr.hpp>
#include <xxhash.h>

#include <core/file.h>
#include <core/math.h>
#include <core/utils.h>

#include <algorithm>
#include <array>
#include <bit>
#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <format>
#include <iterator>
#include <limits>
#include <mutex>
#include <numbers>
#include <optional>
#include <print>
#include <random>
#include <string>
#include <string_view>
#include <tuple>
#include <thread>
#include <vector>

namespace
{

enum class Result : uint8_t
{
	kPass,
	kWarn,
	kFail,
};

struct Report
{
	Result result = Result::kPass;
	std::vector<std::string> notes;

	template <typename... Args>
	void Warn(std::format_string<Args...> fmt, Args&&... args)
	{
		result = std::max(result, Result::kWarn);
		notes.push_back("warn: " + std::format(fmt, std::forward<Args>(args)...));
	}

	template <typename... Args>
	void Fail(std::format_string<Args...> fmt, Args&&... args)
	{
		result = Result::kFail;
		notes.push_back("FAIL: " + std::format(fmt, std::forward<Args>(args)...));
	}

	template <typename... Args>
	void Info(std::format_string<Args...> fmt, Args&&... args)
	{
		notes.push_back(std::format(fmt, std::forward<Args>(args)...));
	}
};

constexpr std::string_view ToString(Result result)
{
	switch (result)
	{
	case Result::kPass: return "PASS";
	case Result::kWarn: return "WARN";
	case Result::kFail: return "FAIL";
	}
	return "?";
}

uint32_t IndicesPerPrimitive(asset::PrimitiveTopology topology)
{
	switch (topology)
	{
	case asset::PrimitiveTopology::kTriangleList: return 3;
	case asset::PrimitiveTopology::kLineList: return 2;
	case asset::PrimitiveTopology::kPointList: return 1;
	}
	return 3;
}

std::string Lower(std::string str)
{
	std::ranges::transform(str, str.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
	return str;
}

bool IsModel(const std::filesystem::path& path) { return asset::mesh::IsModelFile(path); }

bool IsImage(const std::filesystem::path& path)
{
	static constexpr std::array<std::string_view, 13> kExtensions{
		".png", ".jpg", ".jpeg", ".tga", ".bmp", ".psd", ".gif", ".pic", ".pnm", ".ppm", ".pgm", ".webp", ".ktx2"};
	return std::ranges::contains(kExtensions, Lower(path.extension().string()));
}

// environment panoramas (see gfx::environment), which the client loads as such rather than as images
bool IsEnvironment(const std::filesystem::path& path) { return Lower(path.extension().string()) == ".hdr"; }

// a vertex's three floats in double precision
glm::dvec3 ToDvec3(const float* v) { return glm::dvec3(glm::make_vec3(v)); }

// an image (a file, or an image the gltf file at the path embeds, see TextureRef::embeddedImage), with the usage it is
// checked for, and its bump scale for kBump
using ImageCheck = std::tuple<std::filesystem::path, std::optional<uint32_t>, asset::image::Usage, float>;

// the images to check, each (with its usage and bump scale) once
using ImageChecks = core::UnorderedMap<std::string, ImageCheck>;

void Add(ImageChecks& checks, std::filesystem::path path, std::optional<uint32_t> embeddedImage, asset::image::Usage usage, float bumpScale)
{
	auto key = std::format("{}|{}|{}|{}", path.string(), embeddedImage.value_or(~0U), std::to_underlying(usage), bumpScale);
	checks.try_emplace(std::move(key), std::move(path), embeddedImage, usage, bumpScale);
}

void Add(ImageChecks& checks, const asset::TextureRef& texture, asset::image::Usage usage, float bumpScale)
{
	Add(checks, std::filesystem::weakly_canonical(texture.path), texture.embeddedImage, usage, bumpScale);
}

// counts of each Result
using ResultCounts = std::array<size_t, 3>;

[[nodiscard]] size_t& Count(ResultCounts& counts, Result result) { return counts[static_cast<size_t>(result)]; }

// what an import produced, to compare the encodings of a model with (see CheckEncodings)
struct ModelSummary
{
	size_t triangles = 0;
	size_t vertices = 0;
	size_t materials = 0;
	size_t submeshes = 0;
	size_t textures = 0; // texture slots the materials use
	glm::dvec3 min{0.0};
	glm::dvec3 max{0.0};
};

// the indirect lighting's BVHs (gfx::bvh::Build, and BuildBinary in the moving BVH's layout) of the triangle lists (what
// moves at rest), as bvh.slang traverses them (on the cpu, see bvhkernelsbridge.h), against testing every triangle (in double precision): rays from random points of the
// bounds, at random triangles and in random directions; their nearest hits, which side of the triangle they met (where
// both found the same one: coplanar triangles tie), and any hits ending short of the nearest and past it. a ray along a shared edge may slip between its triangles in one and not the other
// (neither test is watertight), so a few disagreements only warn (two, or a hundredth of the rays). the binary layout's only
// warn: its Moller and Trumbore test misses slivers the CWBVH's Baldwin and Weber test doesn't (it serves the moving BVH,
// refit characters, not such meshes). a mesh whose triangles overlap everything (geodesic.zip's duals of faces of hundreds
// of corners) has a tree deeper than the traversal's stack holds, and a ray drops what doesn't fit (one in 40 with the
// stack of 24, none with 512); with BVH_STACK_SIZE 48 most of its rays reach the step cap instead, which only warns: a
// capped ray is the traversal's bound on such meshes (see BVH_MAX_STEP_COUNT), not compared
void CheckBvh(const asset::mesh::Mesh& mesh, core::TaskExecutor& executor, Report& report)
{
	std::vector<gfx::bvh::Triangle> triangles;
	for (const auto& submesh : mesh.submeshes)
	{
		if (submesh.topology != asset::PrimitiveTopology::kTriangleList || submesh.firstIndex + submesh.indexCount > mesh.indices.size() ||
			submesh.firstInstance + submesh.instanceCount > mesh.instances.size())
			continue;
		for (uint32_t instanceIt = submesh.firstInstance; instanceIt < submesh.firstInstance + submesh.instanceCount; instanceIt++)
			for (uint32_t indexIt = 0; indexIt + 2 < submesh.indexCount; indexIt += 3)
			{
				auto& triangle = triangles.emplace_back();
				for (uint32_t cornerIt = 0; cornerIt < 3; cornerIt++)
				{
					auto index = mesh.indices[submesh.firstIndex + indexIt + cornerIt];
					const auto& position = mesh.vertices[std::min<size_t>(index, mesh.vertices.size() - 1)].position;
					triangle.corners[cornerIt] = glm::vec3(mesh.instances[instanceIt] * glm::vec4(glm::make_vec3(position), 1.0F));
				}
			}
	}
	if (triangles.empty())
		return;
	auto forEach = [&executor](uint32_t count, core::std_extra::function_ref<void(uint32_t)> body)
	{ executor.ForEach(count, [&body](size_t index) { body(static_cast<uint32_t>(index)); }); };

	// rays: as many as brute force tests in about 4e8 triangle tests, from random points of the triangles' bounds
	glm::vec3 low(std::numeric_limits<float>::max());
	glm::vec3 high(std::numeric_limits<float>::lowest());
	for (const auto& triangle : triangles)
		for (const auto& corner : triangle.corners)
		{
			low = glm::min(low, corner);
			high = glm::max(high, corner);
		}
	auto rayCount = static_cast<uint32_t>(std::clamp<size_t>(400'000'000 / triangles.size(), 64, 2048));
	std::mt19937 random(12345);
	std::uniform_real_distribution<float> unit(0.0F, 1.0F);
	std::vector<bvhkernels::bridge::Ray> rays(rayCount);
	for (uint32_t rayIt = 0; rayIt < rayCount; rayIt++)
	{
		glm::vec3 origin = low + (high - low) * glm::vec3(unit(random), unit(random), unit(random));
		glm::vec3 direction;
		if (rayIt % 2 == 0)
		{
			const auto& target = triangles[std::min<size_t>(static_cast<size_t>(unit(random) * static_cast<float>(triangles.size())), triangles.size() - 1)];
			direction = (target.corners[0] + target.corners[1] + target.corners[2]) / 3.0F - origin;
		}
		else
			direction = glm::vec3(unit(random), unit(random), unit(random)) * 2.0F - 1.0F;
		direction = glm::length(direction) > 0.0F ? glm::normalize(direction) : glm::vec3(0.0F, 0.0F, 1.0F);
		rays[rayIt] = {.origin = {origin.x, origin.y, origin.z}, .end = 1e30F, .direction = {direction.x, direction.y, direction.z}};
	}

	// brute force: the nearest triangle each ray meets (Moller and Trumbore, in doubles), and whether from its front
	constexpr double kNothing = std::numeric_limits<double>::infinity();
	struct Reference
	{
		double t = kNothing;
		bool frontFace = false;
		uint32_t primitive = ~0U;
		glm::dvec2 barycentrics{0.0}; // the weights of the second and third corners
	};
	std::vector<Reference> references(rayCount);
	executor.ForEach(
		rayCount,
		[&](size_t rayIt)
		{
			glm::dvec3 origin = glm::make_vec3(rays[rayIt].origin.data());
			glm::dvec3 direction = glm::make_vec3(rays[rayIt].direction.data());
			auto& reference = references[rayIt];
			for (uint32_t triangleIt = 0; triangleIt < triangles.size(); triangleIt++)
			{
				const auto& triangle = triangles[triangleIt];
				glm::dvec3 v0(triangle.corners[0]);
				glm::dvec3 e1 = glm::dvec3(triangle.corners[1]) - v0;
				glm::dvec3 e2 = glm::dvec3(triangle.corners[2]) - v0;
				glm::dvec3 p = glm::cross(direction, e2);
				double determinant = glm::dot(e1, p);
				if (std::abs(determinant) < 1e-300)
					continue;
				glm::dvec3 s = origin - v0;
				double u = glm::dot(s, p) / determinant;
				glm::dvec3 q = glm::cross(s, e1);
				double v = glm::dot(direction, q) / determinant;
				double t = glm::dot(e2, q) / determinant;
				if (u >= 0.0 && v >= 0.0 && u + v <= 1.0 && t > 0.0 && t < reference.t)
					reference = {
						.t = t, .frontFace = glm::dot(glm::cross(e1, e2), direction) < 0.0, .primitive = triangleIt, .barycentrics = {u, v}};
			}
		});

	// both layouts: the static BVH's (a CWBVH) and the moving BVH's (binary)
	for (bool binary : {false, true})
	{
		auto bvh = binary ? gfx::bvh::BuildBinary(triangles, executor) : gfx::bvh::Build(triangles, executor);
		auto nearest = bvhkernels::bridge::Trace(
			std::span(reinterpret_cast<const std::array<float, 4>*>(bvh.nodes.data()), bvh.nodes.size()),
			std::span(reinterpret_cast<const std::array<float, 4>*>(bvh.triangles.data()), bvh.triangles.size()),
			rays, binary, forEach);
		// and any hits of the rays that hit: ending at half the nearest (none) and at one and a half times it (one)
		std::vector<bvhkernels::bridge::Ray> anyRays;
		for (uint32_t rayIt = 0; rayIt < rayCount; rayIt++)
			if (references[rayIt].t < kNothing)
				for (double scale : {0.5, 1.5})
				{
					auto& ray = anyRays.emplace_back(rays[rayIt]);
					ray.end = static_cast<float>(references[rayIt].t * scale);
					ray.anyHit = true;
				}
		auto any = bvhkernels::bridge::Trace(
			std::span(reinterpret_cast<const std::array<float, 4>*>(bvh.nodes.data()), bvh.nodes.size()),
			std::span(reinterpret_cast<const std::array<float, 4>*>(bvh.triangles.data()), bvh.triangles.size()),
			anyRays, binary, forEach);

		double size = glm::length(high - low);
		uint32_t hits = 0;
		uint32_t misses = 0;
		uint32_t hitMismatches = 0;
		uint32_t distanceMismatches = 0;
		uint32_t faceMismatches = 0;
		uint32_t barycentricMismatches = 0;
		uint32_t capped = 0; // stopped at the step cap (BVH_MAX_STEP_COUNT): not compared
		uint32_t tinyMismatches = 0; // on a triangle too small for the float tests (see below): only warns
		uint32_t ties = 0; // another triangle at the same distance (coplanar ones, e.g. back to back)
		for (uint32_t rayIt = 0; rayIt < rayCount; rayIt++)
		{
			const auto& reference = references[rayIt];
			const auto& hit = nearest[rayIt];
			if (hit.capped)
			{
				capped++;
				continue;
			}
			bool referenceHit = reference.t < kNothing;
			bool bvhHit = hit.primitive != ~0U;
			if (referenceHit != bvhHit)
			{
				hitMismatches++;
				continue;
			}
			if (!referenceHit)
			{
				misses++;
				continue;
			}
			hits++;
			// a triangle far smaller than the scene (under a millimetre in a room) is past what the float tests resolve:
			// its barycentrics come out wrong by tens of percent, and a ray may miss it for one behind
			const auto& corners = triangles[reference.primitive].corners;
			bool tiny = std::min({glm::distance(corners[0], corners[1]), glm::distance(corners[1], corners[2]), glm::distance(corners[2], corners[0])}) <
						1e-4 * size;
			bool distanceDiffers = std::abs(static_cast<double>(hit.t) - reference.t) > 1e-4 * (size + reference.t);
			// (where on the triangle, by the points the two barycentrics give, within what the distance's test allows: by the
			// barycentrics, within a twentieth, the glTF research scenes' triangles of a few millimetres in rooms of 7 and 14
			// m, a little over the tiny ones' bound, failed by a few tenths of a millimetre, the distances the same)
			auto at = [&](glm::dvec2 barycentrics)
			{
				return glm::dvec3(corners[0]) * (1.0 - barycentrics.x - barycentrics.y) + glm::dvec3(corners[1]) * barycentrics.x +
					   glm::dvec3(corners[2]) * barycentrics.y;
			};
			bool whereDiffers = hit.primitive == reference.primitive &&
								glm::distance(at(glm::dvec2(hit.barycentrics[0], hit.barycentrics[1])), at(reference.barycentrics)) > 1e-4 * (size + reference.t);
			if (tiny && (distanceDiffers || whereDiffers))
				tinyMismatches++;
			else if (distanceDiffers)
				distanceMismatches++;
			else if (hit.primitive != reference.primitive)
				ties++;
			else if (hit.frontFace != reference.frontFace)
				faceMismatches++;
			else if (whereDiffers)
				barycentricMismatches++;
		}
		uint32_t anyMismatches = 0;
		for (size_t rayIt = 0; rayIt < anyRays.size(); rayIt++)
			if (any[rayIt].capped)
				capped++;
			else
				anyMismatches += (any[rayIt].primitive != ~0U) != (rayIt % 2 == 1) ? 1 : 0;

		uint32_t mismatches = hitMismatches + distanceMismatches + faceMismatches + barycentricMismatches + anyMismatches;
		auto message = std::format(
			"{}: {} rays ({} hit, {} missed, {} at a triangle tied with another): {} disagree on hitting, {} on the distance, {} "
			"on the side, {} on where, {} of {} any hits; {} capped, {} on tiny triangles",
			binary ? "moving BVH" : "BVH", rayCount, hits, misses, ties, hitMismatches, distanceMismatches, faceMismatches, barycentricMismatches,
			anyMismatches, anyRays.size(), capped, tinyMismatches);
		if (!binary && mismatches * 100 > rayCount && mismatches > 2)
			report.Fail("{}", message);
		else if (mismatches > 0 || capped > 0 || tinyMismatches > 0)
			report.Warn("{}", message);
		else
			report.Info("{}", message);
	}
}

Report CheckModel(
	const std::filesystem::path& path, core::TaskExecutor& executor, ImageChecks& texturesOut, std::optional<ModelSummary>& summaryOut)
{
	Report report;

	// embedded gltf images are checked like the others, read from the file (see TextureRef::embeddedImage)
	auto mesh = asset::mesh::Import(
		path, {});
	if (!mesh)
	{
		report.Fail("{}", mesh.error());
		return report;
	}

	const auto& stats = mesh->stats;

	// the file's other scenes import too (the checks below are of the default one)
	if (mesh->scenes.size() > 1)
	{
		report.Info("{} scenes, scene {} ({}) is checked", mesh->scenes.size(), mesh->scene, mesh->scenes[mesh->scene]);
		for (size_t sceneIt = 0; sceneIt < mesh->scenes.size(); sceneIt++)
		{
			if (sceneIt == mesh->scene)
				continue;
			auto other = asset::mesh::Import(
				path,
				{.scene = sceneIt});
			if (!other)
				report.Fail("scene {} ({}): {}", sceneIt, mesh->scenes[sceneIt], other.error());
			else if (other->scene != sceneIt)
				report.Fail("scene {} ({}): scene {} was imported instead", sceneIt, mesh->scenes[sceneIt], other->scene);
			else if (other->indices.empty())
				report.Warn("scene {} ({}) has no primitives", sceneIt, mesh->scenes[sceneIt]);
			else
				report.Info(
					"scene {} ({}): {} triangles, {} vertices", sceneIt, mesh->scenes[sceneIt], other->stats.triangleCount,
					other->vertices.size());
		}
	}

	{
		auto& summary = summaryOut.emplace();
		summary.triangles = stats.triangleCount;
		summary.vertices = mesh->vertices.size();
		summary.materials = mesh->materials.size();
		summary.submeshes = mesh->submeshes.size();
		for (const auto& material : mesh->materials)
			for (const auto* texture : {&material.diffuseTexture, &material.alphaTexture, &material.normalTexture, &material.bumpTexture})
				summary.textures += texture->empty() ? 0 : 1;
		summary.min = glm::dvec3(mesh->bounds.GetMin());
		summary.max = glm::dvec3(mesh->bounds.GetMax());
	}

	report.Info(
		"{} triangles{}, {} vertices, {} materials, {} submeshes, normals: {}, tangents: {}, texcoords: {}, colors: {}",
		stats.triangleCount,
		stats.lineCount + stats.pointCount > 0 ? std::format(", {} lines, {} points", stats.lineCount, stats.pointCount) : "",
		mesh->vertices.size(), mesh->materials.size(), mesh->submeshes.size(),
		mesh->hasNormals ? "file" : "generated", mesh->hasTangents ? "file" : stats.generatedTangents > 0 ? "generated" : "derived", mesh->hasTexCoords ? "yes" : "no", mesh->hasColors ? "yes" : "no");

	// split into chunks for culling, as the client does: the checks below see what it draws. each chunk that doesn't move
	// must lie within its bounds at each of its instances, or a view could cull it while it is in sight
	{
		auto submeshCount = mesh->submeshes.size();
		asset::mesh::Chunk(*mesh);
		auto moving = std::ranges::count_if(mesh->submeshes, [](const asset::mesh::Submesh& submesh) { return submesh.moves; });
		report.Info("{} chunks of {} submeshes ({} move: not culled)", mesh->submeshes.size(), submeshCount, moving);

		size_t outside = 0;
		for (const auto& submesh : mesh->submeshes)
		{
			if (submesh.moves || submesh.firstIndex + submesh.indexCount > mesh->indices.size() ||
				submesh.firstInstance + submesh.instanceCount > mesh->instances.size())
				continue;
			auto epsilon = 1e-4F * std::max(1.0F, submesh.bounds.Radius());
			for (uint32_t instanceIt = submesh.firstInstance; instanceIt < submesh.firstInstance + submesh.instanceCount; instanceIt++)
			{
				const auto& transform = mesh->instances[instanceIt];
				for (auto index : std::span(mesh->indices).subspan(submesh.firstIndex, submesh.indexCount))
				{
					if (index >= mesh->vertices.size())
						continue;
					const auto& position = mesh->vertices[index].position;
					auto point = Bounds3f::VectorType(transform * glm::vec4(glm::make_vec3(position), 1.0F));
					auto min = submesh.bounds.GetMin();
					auto max = submesh.bounds.GetMax();
					bool inside = true;
					for (glm::length_t axis = 0; axis < 3; axis++)
						inside = inside && point[axis] >= min[axis] - epsilon && point[axis] <= max[axis] + epsilon;
					outside += inside ? 0 : 1;
				}
			}
		}
		if (outside > 0)
			report.Fail("{} chunk vertices outside their chunk's bounds", outside);
	}


	if (mesh->instances.size() > 1)
		report.Info("{} instances (EXT_mesh_gpu_instancing, or of moving nodes)", mesh->instances.size() - 1);
	if (const auto& animation = mesh->animation; !animation.Empty())
		report.Info(
			"{} skins ({} joints), {} animations, {} instances follow nodes", animation.skins.size(), animation.jointCount,
			animation.animations.size(), animation.instanceLinks.size());
	// every animation evaluates to finite transforms, and crossfading from the rest pose starts at it and ends at the
	// animation's own pose
	if (const auto& animation = mesh->animation; !animation.Empty())
	{
		auto maxDifference = [](const std::vector<asset::SceneMatrix>& a, const std::vector<asset::SceneMatrix>& b)
		{
			double difference = 0.0;
			for (size_t nodeIt = 0; nodeIt < std::min(a.size(), b.size()); nodeIt++)
				for (glm::length_t col = 0; col < 4; col++)
				{
					auto column = glm::abs(a[nodeIt][col] - b[nodeIt][col]);
					difference = std::max(difference, static_cast<double>(std::max({column.x, column.y, column.z, column.w})));
				}
			return difference;
		};
		auto rest = asset::EvaluateNodes(animation, animation.animations.size(), 0.0F);
		for (size_t animationIt = 0; animationIt < animation.animations.size(); animationIt++)
		{
			const auto& clip = animation.animations[animationIt];
			for (auto fraction : {0.0F, 0.37F, 0.81F})
			{
				auto time = fraction * clip.duration;
				auto worlds = asset::EvaluateNodes(animation, animationIt, time);
				auto finite = [](const asset::SceneMatrix& m)
				{
					return std::ranges::all_of(std::span(glm::value_ptr(m), 16), [](float v) { return std::isfinite(v); });
				};
				if (!std::ranges::all_of(worlds, finite))
				{
					report.Fail("animation {} ({}) has non-finite transforms at {:.2f}s", animationIt, clip.name, time);
					break;
				}
				asset::ScenePose pose{.animation = animationIt, .time = time};
				if (auto d = maxDifference(asset::EvaluateNodes(animation, pose, {}, 1.0F), worlds); d > 1e-4)
					report.Fail("animation {} ({}): a finished crossfade differs from it by {:.3g}", animationIt, clip.name, d);
				if (auto d = maxDifference(asset::EvaluateNodes(animation, pose, {}, 0.0F), rest); d > 1e-4)
					report.Fail("animation {} ({}): a crossfade's start differs from the rest pose by {:.3g}", animationIt, clip.name, d);

				if (!animation.pointerTargets.empty())
				{
					auto values = asset::EvaluatePointers(animation, pose, {}, 1.0F);
					if (values.size() != animation.pointerDefaults.size() || std::ranges::any_of(values, [](float v) { return !std::isfinite(v); }))
						report.Fail("animation {} ({}) has non-finite or missing pointer values at {:.2f}s", animationIt, clip.name, time);
					auto start = asset::EvaluatePointers(animation, pose, {}, 0.0F);
					if (!std::ranges::equal(start, animation.pointerDefaults, [](float a, float b) { return std::abs(a - b) <= 1e-5F; }))
						report.Fail("animation {} ({}): a crossfade's start differs from the pointer values at rest", animationIt, clip.name);
				}

				if (animation.morphs.empty())
					continue;
				auto weights = asset::EvaluateWeights(animation, mesh->morphWeights, pose, {}, 1.0F);
				if (weights.size() != mesh->morphWeights.size() || std::ranges::any_of(weights, [](float w) { return !std::isfinite(w); }))
					report.Fail("animation {} ({}) has {} non-finite or missing morph weights at {:.2f}s", animationIt, clip.name, weights.size(), time);
				auto start = asset::EvaluateWeights(animation, mesh->morphWeights, pose, {}, 0.0F);
				if (!std::ranges::equal(start, mesh->morphWeights, [](float a, float b) { return std::abs(a - b) <= 1e-5F; }))
					report.Fail("animation {} ({}): a crossfade's start differs from the default morph weights", animationIt, clip.name);
			}
		}
	}

	// each submesh with morph targets reads a row of deltas per vertex and its weights
	for (const auto& submesh : mesh->submeshes)
	{
		if (submesh.morphTargetCount == 0 || submesh.firstIndex + submesh.indexCount > mesh->indices.size())
			continue;
		if (submesh.morphWeightBase + submesh.morphTargetCount > mesh->morphWeights.size())
			report.Fail("submesh morph weights {}+{} out of range ({})", submesh.morphWeightBase, submesh.morphTargetCount, mesh->morphWeights.size());
		for (auto index : std::span(mesh->indices).subspan(submesh.firstIndex, submesh.indexCount))
			if (index < submesh.morphFirstVertex ||
				submesh.morphDeltaBase + (static_cast<size_t>(index - submesh.morphFirstVertex) + 1) * submesh.morphTargetCount > mesh->morphDeltas.size())
			{
				report.Fail("submesh morph deltas out of range for vertex {}", index);
				break;
			}
	}

	if (!mesh->skinVertices.empty() && mesh->skinVertices.size() != mesh->vertices.size())
		report.Fail("{} skin vertices for {} vertices", mesh->skinVertices.size(), mesh->vertices.size());

	if (mesh->indices.empty())
	{
		report.Fail("no primitives");
		return report;
	}

	if (auto it = std::ranges::find_if(mesh->indices, [&mesh](uint32_t index) { return index >= mesh->vertices.size(); });
		it != mesh->indices.end())
		report.Fail("index {} out of range ({} vertices)", *it, mesh->vertices.size());

	uint32_t submeshIndices = 0;
	for (const auto& submesh : mesh->submeshes)
	{
		if (submesh.firstIndex != submeshIndices)
			report.Fail("submeshes are not contiguous at index {}", submesh.firstIndex);
		submeshIndices = submesh.firstIndex + submesh.indexCount;
		if (submesh.material >= static_cast<int32_t>(mesh->materials.size()))
			report.Fail("submesh material {} out of range", submesh.material);
		if (auto size = IndicesPerPrimitive(submesh.topology); submesh.indexCount % size != 0)
			report.Fail("submesh index count {} is not a multiple of {}", submesh.indexCount, size);
	}

	// the triangle submeshes' indices (lines and points are only checked for their indices and vertices). vertices of
	// lines and points may have zero normals (none in the file: drawn unlit), those of triangles may not
	std::vector<uint32_t> triangleIndices;
	for (const auto& submesh : mesh->submeshes)
		if (submesh.topology == asset::PrimitiveTopology::kTriangleList && submesh.firstIndex + submesh.indexCount <= mesh->indices.size())
			triangleIndices.insert(
				triangleIndices.end(), mesh->indices.begin() + submesh.firstIndex,
				mesh->indices.begin() + submesh.firstIndex + submesh.indexCount);
	std::vector<bool> inTriangles(mesh->vertices.size(), false);
	for (auto index : triangleIndices)
		if (index < inTriangles.size())
			inTriangles[index] = true;
	if (submeshIndices != mesh->indices.size())
		report.Fail("submeshes cover {} of {} indices", submeshIndices, mesh->indices.size());

	size_t nonFinite = 0;
	size_t badNormals = 0;
	size_t badTangents = 0; // not unit length, or w not +-1 (0, no tangent, is fine)
	size_t skewedTangents = 0; // far from perpendicular to the normal
	for (size_t vertexIt = 0; vertexIt < mesh->vertices.size(); vertexIt++)
	{
		const auto& vertex = mesh->vertices[vertexIt];
		auto values = {
			vertex.position[0], vertex.position[1], vertex.position[2],
			vertex.normal[0], vertex.normal[1], vertex.normal[2],
			vertex.tangent[0], vertex.tangent[1], vertex.tangent[2], vertex.tangent[3],
			vertex.texCoord01[0], vertex.texCoord01[1],
			vertex.color[0], vertex.color[1], vertex.color[2], vertex.color[3]};
		if (std::ranges::any_of(values, [](float v) { return !std::isfinite(v); }))
			nonFinite++;

		auto n = ToDvec3(vertex.normal);
		auto normalLength = glm::length(n);
		if (std::abs(normalLength - 1.0) > 1e-3 && (inTriangles[vertexIt] || normalLength != 0.0))
			badNormals++;

		if (vertex.tangent[3] != 0.0F)
		{
			auto t = ToDvec3(vertex.tangent);
			auto length = glm::length(t);
			if (std::abs(length - 1.0) > 1e-3 || std::abs(vertex.tangent[3]) != 1.0F)
				badTangents++;
			else if (std::abs(glm::dot(t, n)) > 0.5)
				skewedTangents++;
		}
	}
	if (badTangents > 0)
		report.Fail("{} tangents are not unit length with w = +-1", badTangents);
	// the shader makes them perpendicular (and uses the derived frame for parallel ones), but far off they say little
	// about the surface. a property of the file, not of the importer
	if (skewedTangents > 0)
		report.Warn("{} tangents are more than 30 degrees from perpendicular to their normal", skewedTangents);
	if (nonFinite > 0)
		report.Fail("{} vertices have non-finite values", nonFinite);
	if (badNormals > 0)
		report.Fail("{} vertices have normals that aren't unit length (or zero, for lines and points)", badNormals);

	// what the triangles' geometric (counter-clockwise) normals say about the vertex normals and the up axis
	std::array<double, 6> axisArea{}; // area facing +x, -x, +y, -y, +z, -z
	double agreeing = 0.0;
	double total = 0.0;
	double signedVolume = 0.0; // positive if the counter-clockwise side faces out, for closed meshes
	for (size_t i = 0; i + 2 < triangleIndices.size(); i += 3)
	{
		const auto& v0 = mesh->vertices[triangleIndices[i]];
		const auto& v1 = mesh->vertices[triangleIndices[i + 1]];
		const auto& v2 = mesh->vertices[triangleIndices[i + 2]];
		auto p0 = ToDvec3(v0.position);
		auto c = glm::cross(ToDvec3(v1.position) - p0, ToDvec3(v2.position) - p0);
		auto area = glm::length(c);
		if (!(area > 0.0))
			continue;

		signedVolume += glm::dot(p0 - glm::dvec3(mesh->bounds.Center()), c) / 6.0;

		auto n = ToDvec3(v0.normal) + ToDvec3(v1.normal) + ToDvec3(v2.normal);
		total += area;
		if (glm::dot(c, n) > 0.0)
			agreeing += area;

		for (glm::length_t k = 0; k < 3; k++)
		{
			auto cosine = c[k] / area;
			if (cosine > 0.9)
				axisArea[2 * k] += area;
			else if (cosine < -0.9)
				axisArea[(2 * k) + 1] += area;
		}
	}

	// stray vertices: far away from the rest, which a broken export leaves (spikes, and bounds, and so a camera framing,
	// far larger than the model). measured from the median point, which they don't drag along as they do the bounds. at
	// rest, in world space: instanced submeshes keep their vertices in their node's space (by their first instance), and
	// skinned ones in their mesh's (by their joints at rest).
	if (!mesh->vertices.empty())
	{
		std::vector<glm::dvec3> positions(mesh->vertices.size());
		for (size_t vertexIt = 0; vertexIt < mesh->vertices.size(); vertexIt++)
			positions[vertexIt] = ToDvec3(mesh->vertices[vertexIt].position);
		auto restJoints = mesh->skinVertices.empty() ? std::vector<asset::SceneMatrix>{} : asset::RestJoints(mesh->animation);
		for (const auto& submesh : mesh->submeshes)
		{
			if (submesh.firstIndex + submesh.indexCount > mesh->indices.size())
				continue;
			const auto& transform = mesh->instances[std::min<size_t>(submesh.firstInstance, mesh->instances.size() - 1)];
			for (auto index : std::span(mesh->indices).subspan(submesh.firstIndex, submesh.indexCount))
			{
				if (index >= positions.size())
					continue;
				auto position = glm::make_vec3(mesh->vertices[index].position);
				if (submesh.skin >= 0 && !mesh->skinVertices.empty())
					position = asset::SkinPosition(restJoints, mesh->animation.skins[submesh.skin].jointBase, mesh->skinVertices[index], position);
				positions[index] = glm::dvec3(transform * glm::vec4(position, 1.0F));
			}
		}

		auto medianOf = [](std::vector<double> values)
		{
			auto middle = values.begin() + static_cast<std::ptrdiff_t>(values.size() / 2);
			std::ranges::nth_element(values, middle);
			return *middle;
		};
		glm::dvec3 median(0.0);
		std::vector<double> values(positions.size());
		for (glm::length_t axis = 0; axis < 3; axis++)
		{
			std::ranges::transform(positions, values.begin(), [axis](const auto& position) { return position[axis]; });
			median[axis] = medianOf(values);
		}
		std::ranges::transform(positions, values.begin(), [&median](const auto& position)
		{
			return glm::distance(position, median);
		});
		auto medianDistance = medianOf(values);
		constexpr double kStrayFactor = 100.0; // large ground planes and backdrops reach about 20 (mori_knob)
		auto stray = std::ranges::count_if(values, [medianDistance](double d) { return d > kStrayFactor * medianDistance; });
		if (medianDistance > 0.0 && stray > 0)
			report.Warn(
				"{} vertices are more than {:.0f} times as far from the median point as the median vertex (stray vertices?)",
				stray, kStrayFactor);
	}

	CheckBvh(*mesh, executor, report);

	auto size = mesh->bounds.Size();
	if (auto boundsVolume = static_cast<double>(size.x) * size.y * size.z; boundsVolume > 0.0)
		report.Info("signed volume {:.3g} of bounds", signedVolume / boundsVolume);

	if (stats.flippedParts > 0)
		report.Info("{} parts were wound clockwise relative to their normals, and were flipped", stats.flippedParts);

	if (stats.windingAgreement >= 0.0)
	{
		report.Info("winding agrees with file normals: {:.1f}%", 100.0 * stats.windingAgreement);
		if (stats.windingAgreement < 0.5)
			report.Warn("winding is mostly clockwise relative to the file's normals (flipped winding or normals)");
		else if (stats.windingAgreement < 0.9)
			report.Warn("winding disagrees with the file's normals on {:.1f}% of the area", 100.0 * (1.0 - stats.windingAgreement));
	}
	if (stats.normalAlignment >= 0.0)
		report.Info("file normals follow their faces: cosine {:.2f}", stats.normalAlignment);
	if (stats.regeneratedParts > 0)
		report.Warn("{} parts' file normals don't follow their faces: generated instead", stats.regeneratedParts);
	// generated normals follow the winding, so this checks the importer rather than the file
	if (!mesh->hasNormals && total > 0.0 && agreeing / total < 0.99)
		report.Fail("winding disagrees with the generated normals on {:.1f}% of the area", 100.0 * (1.0 - (agreeing / total)));

	// floors, ceilings and the flat bottoms of objects are horizontal: if much of the area faces along an axis (either
	// way), the axis with the most is likely vertical
	static constexpr std::array<std::string_view, 3> kAxes{"x", "y", "z"};
	std::array<double, 3> pairArea{axisArea[0] + axisArea[1], axisArea[2] + axisArea[3], axisArea[4] + axisArea[5]};
	auto verticalIt = std::ranges::max_element(pairArea) - pairArea.begin();
	double axisAligned = pairArea[0] + pairArea[1] + pairArea[2];
	if (total > 0.0 && axisAligned / total > 0.2)
	{
		report.Info(
			"axis aligned area: x {:.0f}%, y {:.0f}% (up {:.0f}%), z {:.0f}%", 100.0 * pairArea[0] / axisAligned,
			100.0 * pairArea[1] / axisAligned, 100.0 * axisArea[2] / axisAligned, 100.0 * pairArea[2] / axisAligned);
		// only a hint: the long walls of a building or the sides of a flat object can outweigh the floors
		if (verticalIt != 1 && pairArea[verticalIt] > 1.5 * pairArea[1])
			report.Info("{} may be the vertical axis rather than y", kAxes[verticalIt]);
	}

	const auto& min = mesh->bounds.GetMin();
	const auto& max = mesh->bounds.GetMax();
	report.Info("bounds [{:.3g} {:.3g} {:.3g}] - [{:.3g} {:.3g} {:.3g}]", min.x, min.y, min.z, max.x, max.y, max.z);

	auto vertexBytes = mesh->vertices.size() * sizeof(VertexP3fN3fTa4fT014fC4f);
	report.Info("vertex buffer {:.1f} MiB, index buffer {:.1f} MiB", vertexBytes / 1048576.0, mesh->indices.size() * 4 / 1048576.0);

	if (stats.droppedTriangles > 0)
		report.Warn("{} triangles dropped (invalid vertex index)", stats.droppedTriangles);
	if (stats.degenerateTriangles > 0)
		report.Info("{} degenerate triangles", stats.degenerateTriangles);
	if (stats.repairedNormals > 0)
		report.Warn("{} unusable normals in the file replaced", stats.repairedNormals);
	if (stats.generatedTangents > 0)
		report.Info("{} vertices with generated (MikkTSpace) tangents", stats.generatedTangents);
	if (stats.invalidTangents > 0)
		report.Warn("{} unusable tangents in the file, left to the shader", stats.invalidTangents);
	if (stats.nonFiniteValues > 0)
		report.Warn("{} non-finite values in the file replaced", stats.nonFiniteValues);
	if (stats.missingTextures > 0)
		report.Warn("{} textures not found", stats.missingTextures);
	for (const auto& warning : stats.warnings)
		report.Info("parser: {}", warning);

	// with the usage the client loads them with
	for (const auto& material : mesh->materials)
	{
		if (!material.diffuseTexture.empty())
			Add(texturesOut, material.diffuseTexture, asset::image::Usage::kColor, 1.0F);
		if (!material.alphaTexture.empty())
			Add(texturesOut, material.alphaTexture, asset::image::Usage::kMask, 1.0F);
		if (!material.occlusionTexture.empty())
			Add(texturesOut, material.occlusionTexture, asset::image::Usage::kOcclusion, 1.0F);
		if (!material.metallicRoughnessTexture.empty())
			Add(texturesOut, material.metallicRoughnessTexture, asset::image::Usage::kMetallicRoughness, 1.0F);
		if (!material.specularTexture.empty())
			Add(texturesOut, material.specularTexture, asset::image::Usage::kAlpha, 1.0F);
		if (!material.specularColorTexture.empty())
			Add(texturesOut, material.specularColorTexture, asset::image::Usage::kColor, 1.0F);
		if (!material.clearcoatTexture.empty())
			Add(texturesOut, material.clearcoatTexture, asset::image::Usage::kOcclusion, 1.0F);
		if (!material.clearcoatRoughnessTexture.empty())
			Add(texturesOut, material.clearcoatRoughnessTexture, asset::image::Usage::kMetallicRoughness, 1.0F);
		if (!material.clearcoatNormalTexture.empty())
			Add(texturesOut, material.clearcoatNormalTexture, asset::image::Usage::kNormal, 1.0F);
		if (!material.sheenColorTexture.empty())
			Add(texturesOut, material.sheenColorTexture, asset::image::Usage::kColor, 1.0F);
		if (!material.sheenRoughnessTexture.empty())
			Add(texturesOut, material.sheenRoughnessTexture, asset::image::Usage::kAlpha, 1.0F);
		if (!material.transmissionTexture.empty())
			Add(texturesOut, material.transmissionTexture, asset::image::Usage::kOcclusion, 1.0F);
		if (!material.thicknessTexture.empty())
			Add(texturesOut, material.thicknessTexture, asset::image::Usage::kMetallicRoughness, 1.0F);
		if (!material.anisotropyTexture.empty())
			Add(texturesOut, material.anisotropyTexture, asset::image::Usage::kLinear, 1.0F);
		if (!material.iridescenceTexture.empty())
			Add(texturesOut, material.iridescenceTexture, asset::image::Usage::kOcclusion, 1.0F);
		if (!material.iridescenceThicknessTexture.empty())
			Add(texturesOut, material.iridescenceThicknessTexture, asset::image::Usage::kMetallicRoughness, 1.0F);
		if (!material.diffuseTransmissionTexture.empty())
			Add(texturesOut, material.diffuseTransmissionTexture, asset::image::Usage::kAlpha, 1.0F);
		if (!material.diffuseTransmissionColorTexture.empty())
			Add(texturesOut, material.diffuseTransmissionColorTexture, asset::image::Usage::kColor, 1.0F);
		if (!material.retroreflectionTexture.empty())
			Add(texturesOut, material.retroreflectionTexture, asset::image::Usage::kOcclusion, 1.0F);
		if (!material.multiscatterColorTexture.empty())
			Add(texturesOut, material.multiscatterColorTexture, asset::image::Usage::kColor, 1.0F);
		if (!material.normalTexture.empty())
			Add(texturesOut, material.normalTexture, asset::image::Usage::kNormal, 1.0F);
		else if (!material.bumpTexture.empty())
			Add(texturesOut, material.bumpTexture, asset::image::Usage::kBump, material.bumpScale);
	}

	return report;
}

// the encodings of one model should import to the same mesh: files named after the model's directory, in its
// subdirectories, as the gltf sample models come (Duck/glTF/Duck.gltf, Duck/glTF-Binary/Duck.glb, ...). they only warn if they don't, since a
// variant can legitimately be another export (ABeautifulGame's glb has 1152 fewer triangles than its gltf).
Report CheckEncodings(const std::vector<std::pair<std::filesystem::path, ModelSummary>>& encodings)
{
	Report report;

	auto variant = [](const std::filesystem::path& path) { return path.parent_path().filename().string(); };
	std::string names;
	for (const auto& [path, summary] : encodings)
		names += (names.empty() ? "" : ", ") + variant(path);
	report.Info("{} encodings: {}", encodings.size(), names);

	auto compare = [&](std::string_view what, auto field)
	{
		const auto& [firstPath, first] = encodings.front();
		std::string values;
		bool differ = false;
		for (const auto& [path, summary] : encodings)
		{
			differ |= field(summary) != field(first);
			values += std::format("{}{} {}", values.empty() ? "" : ", ", variant(path), field(summary));
		}
		if (differ)
			report.Warn("{} differ: {}", what, values);
	};
	compare("triangle counts", [](const ModelSummary& summary) { return summary.triangles; });
	compare("vertex counts", [](const ModelSummary& summary) { return summary.vertices; });
	compare("material counts", [](const ModelSummary& summary) { return summary.materials; });
	compare("submesh counts", [](const ModelSummary& summary) { return summary.submeshes; });
	compare("texture counts", [](const ModelSummary& summary) { return summary.textures; });

	// within 1% of the extent: quantized encodings (KHR_mesh_quantization) round positions
	const auto& first = encodings.front().second;
	auto size = first.max - first.min;
	double extent = std::max({0.0, size.x, size.y, size.z});
	for (const auto& [path, summary] : encodings)
	{
		auto off = glm::max(glm::abs(summary.min - first.min), glm::abs(summary.max - first.max));
		double offBy = std::max({0.0, off.x, off.y, off.z});
		if (offBy > 0.01 * extent)
			report.Warn("{}'s bounds differ from {}'s by {:.3g} ({:.1f}% of the extent)", variant(path), variant(encodings.front().first), offBy, 100.0 * offBy / extent);
	}

	return report;
}

constexpr std::string_view ToString(asset::image::Format format)
{
	switch (format)
	{
	case asset::image::Format::kBC1: return "BC1";
	case asset::image::Format::kBC3: return "BC3";
	case asset::image::Format::kBC4: return "BC4";
	case asset::image::Format::kBC5: return "BC5";
	case asset::image::Format::kBC7: return "BC7";
	}
	return "?";
}

constexpr std::string_view ToString(asset::image::Usage usage)
{
	switch (usage)
	{
	case asset::image::Usage::kColor: return "color";
	case asset::image::Usage::kLinear: return "linear";
	case asset::image::Usage::kNormal: return "normal";
	case asset::image::Usage::kBump: return "bump";
	case asset::image::Usage::kMask: return "mask";
	case asset::image::Usage::kOcclusion: return "occlusion";
	case asset::image::Usage::kMetallicRoughness: return "metallic-roughness";
	case asset::image::Usage::kAlpha: return "alpha";
	}
	return "?";
}

Report CheckImage(const std::filesystem::path& path, std::optional<uint32_t> embeddedImage, const asset::image::Options& options)
{
	using asset::image::Usage;

	Report report;

	// the image's bytes: its file's, or a gltf file's embedded image
	std::vector<std::byte> bytes;
	if (embeddedImage)
	{
		auto embedded = asset::gltf::EmbeddedImage(path, *embeddedImage);
		if (!embedded)
		{
			report.Fail("{}", embedded.error());
			return report;
		}
		bytes = std::move(*embedded);
	}
	else
	{
		auto file = core::file::Map(path);
		if (!file)
		{
			report.Fail("failed to read {}: {}", path.string(), file.error().message());
			return report;
		}
		bytes.assign(file->begin(), file->end());
	}
	auto name = embeddedImage ? std::format("{}#image{}", path.string(), *embeddedImage) : path.string();

	static constexpr std::byte kFill{0xcd};
	std::vector<std::byte> data;
	auto image = asset::image::Import(
		bytes,
		name,
		options,
		[&data](size_t size)
		{
			data.assign(size, kFill);
			return data.data();
		});
	if (!image)
	{
		report.Fail("{}", image.error());
		return report;
	}

	// what Import compressed: the image prepared for the usage
	auto reference = asset::image::Decode(bytes, name, options);
	if (!reference)
	{
		report.Fail("reference decode failed: {}", reference.error());
		return report;
	}
	auto width = reference->width;
	auto height = reference->height;
	const auto& pixels = reference->rgba;

	auto format = image->format;
	// a file's own blocks and mips (KTX2) only warn: their quality is the file's (and libktx's transcoder's), not the
	// importer's
	auto failOrWarn = [&report, ownBlocks = image->ownBlocks](const std::string& what)
	{
		if (ownBlocks)
			report.Warn("{} (the file's own blocks and mips)", what);
		else
			report.Fail("{}", what);
	};
	report.Info(
		"{}x{}, {} channels, as {}{}: {}, {} mips", width, height, reference->channelCount, ToString(options.usage),
		image->fromHeight ? std::format(" (from a height map, scale {})", options.bumpScale) : "", ToString(format),
		image->mipLevels.size());

	auto expectedLevels = static_cast<size_t>(std::bit_width(std::max(width, height)));
	if (image->mipLevels.size() != expectedLevels)
		report.Fail("{} mip levels, expected {}", image->mipLevels.size(), expectedLevels);

	auto blockSize = asset::image::BlockSize(format);
	size_t offset = 0;
	for (size_t levelIt = 0; levelIt < image->mipLevels.size(); levelIt++)
	{
		const auto& level = image->mipLevels[levelIt];
		auto expectedWidth = std::max(width >> levelIt, 1U);
		auto expectedHeight = std::max(height >> levelIt, 1U);
		if (level.width != expectedWidth || level.height != expectedHeight)
			report.Fail("mip {} is {}x{}, expected {}x{}", levelIt, level.width, level.height, expectedWidth, expectedHeight);
		auto expectedSize = ((level.width + 3) / 4) * ((level.height + 3) / 4) * blockSize;
		if (level.size != expectedSize || level.offset != offset)
			report.Fail("mip {} has size {} at {}, expected {} at {}", levelIt, level.size, level.offset, expectedSize, offset);
		offset += level.size;
	}
	if (offset != image->size || data.size() != image->size)
		report.Fail("size {} (allocated {}), mips add up to {}", image->size, data.size(), offset);

	// any block still holding the fill pattern was never written
	size_t unwritten = 0;
	for (size_t blockIt = 0; blockIt + blockSize <= data.size(); blockIt += blockSize)
		if (std::all_of(&data[blockIt], &data[blockIt] + blockSize, [](std::byte b) { return b == kFill; }))
			unwritten++;
	if (unwritten > 0)
		report.Fail("{} blocks were not written", unwritten);

	if (image->mipLevels.empty() || unwritten > 0)
		return report;

	// decode the blocks back, and compare level 0 to the reference, and the average of each level to level 0's
	auto decodeLevel = [&](const asset::image::MipLevel& level)
	{
		std::vector<uint8_t> rgba(static_cast<size_t>(level.width) * level.height * 4);
		auto blockCols = (level.width + 3) / 4;
		std::array<uint8_t, 64> block{};
		for (uint32_t by = 0; by < (level.height + 3) / 4; by++)
		{
			for (uint32_t bx = 0; bx < blockCols; bx++)
			{
				auto compressed = std::span(data).subspan(level.offset + (((by * blockCols) + bx) * blockSize), blockSize);
				// bc7 (only from KTX2 files) with bcdec, the others as asset::image decodes them
				if (format == asset::image::Format::kBC7)
					bcdec_bc7(compressed.data(), block.data(), 4 * 4);
				else
					asset::image::DecompressBlock(format, compressed, block);
				// a normal map's y as the shader flips it (see asset::image::Image::normalYUp)
				if (image->normalYUp)
					for (uint32_t pixelIt = 0; pixelIt < 16; pixelIt++)
						block[(pixelIt * 4) + 1] = static_cast<uint8_t>(255 - block[(pixelIt * 4) + 1]);
				// sampled with the image's channels (see asset::image::Image::channels)
				if (image->channels != std::array<uint8_t, 4>{0, 1, 2, 3})
					for (uint32_t pixelIt = 0; pixelIt < 16; pixelIt++)
					{
						std::array<uint8_t, 4> texel;
						std::copy_n(&block[pixelIt * 4], 4, texel.begin());
						for (size_t channel = 0; channel < 4; channel++)
							block[(pixelIt * 4) + channel] = image->channels[channel] == asset::image::Image::kZero  ? 0
															 : image->channels[channel] == asset::image::Image::kOne ? 255
																													: texel[image->channels[channel]];
					}
				for (uint32_t y = 0; y < 4 && (by * 4) + y < level.height; y++)
					for (uint32_t x = 0; x < 4 && (bx * 4) + x < level.width; x++)
						std::copy_n(&block[((y * 4) + x) * 4], 4, &rgba[((((by * 4) + y) * level.width) + (bx * 4) + x) * 4]);
			}
		}
		return rgba;
	};

	auto level0 = decodeLevel(image->mipLevels[0]);
	auto pixelCount = static_cast<size_t>(width) * height;

	// the channels the shader samples: one for the single channel usages (bc4), x and y of normal maps (whose z is
	// reconstructed) and of metallic-roughness textures (bc5, or a KTX2 file's bc7 with those swizzled in), else rgb
	using asset::image::Usage;
	size_t channelCount = options.usage == Usage::kMask || options.usage == Usage::kOcclusion || options.usage == Usage::kAlpha ? 1
						  : options.usage == Usage::kNormal || options.usage == Usage::kBump || options.usage == Usage::kMetallicRoughness ? 2
																																		   : 3;
	double squaredError = 0.0;
	for (size_t i = 0; i < pixelCount; i++)
	{
		for (size_t ch = 0; ch < channelCount; ch++)
		{
			double d = static_cast<double>(level0[(i * 4) + ch]) - pixels[(i * 4) + ch];
			squaredError += d * d;
		}
	}
	auto mse = squaredError / static_cast<double>(pixelCount * channelCount);
	auto psnr = mse > 0.0 ? 10.0 * core::Log10(255.0 * 255.0 / mse) : 99.0;
	report.Info("level 0 psnr {:.1f} dB", psnr);
	// bc1 can't do much better on noisy textures
	if (psnr < 18.0)
		failOrWarn(std::format("level 0 psnr {:.1f} dB is too low", psnr));
	else if (psnr < 22.0)
		report.Warn("level 0 psnr {:.1f} dB is low", psnr);

	auto decodeSigned = [](uint8_t value) { return (value / 255.0 * 2.0) - 1.0; };

	if (options.usage == Usage::kNormal || options.usage == Usage::kBump)
	{
		// the angle between the reconstructed normals and the reference ones, and how many point below the surface. bc5
		// keeps x and y, and z is reconstructed as positive: a reference normal below the surface (z < 0, which a valid
		// normal map doesn't have) comes back mirrored, so it is compared mirrored, and counted.
		double angleSum = 0.0;
		double maxAngle = 0.0;
		size_t belowSurface = 0;
		for (size_t i = 0; i < pixelCount; i++)
		{
			glm::dvec3 a(decodeSigned(level0[i * 4]), decodeSigned(level0[(i * 4) + 1]), decodeSigned(level0[(i * 4) + 2]));
			glm::dvec3 b(decodeSigned(pixels[i * 4]), decodeSigned(pixels[(i * 4) + 1]), decodeSigned(pixels[(i * 4) + 2]));
			if (b.z < 0.0)
			{
				belowSurface++;
				b.z = -b.z;
			}
			auto dot = glm::dot(a, b);
			auto lengths = glm::length(a) * glm::length(b);
			auto angle = core::Acos(std::clamp(lengths > 0.0 ? dot / lengths : 1.0, -1.0, 1.0)) * 180.0 / std::numbers::pi;
			angleSum += angle;
			maxAngle = std::max(maxAngle, angle);
		}
		auto meanAngle = angleSum / static_cast<double>(pixelCount);
		report.Info("level 0 normals off by {:.2f} degrees on average, {:.1f} at most", meanAngle, maxAngle);
		if (auto share = static_cast<double>(belowSurface) / static_cast<double>(pixelCount); share > 0.01)
			report.Warn("{:.1f}% of the source normals point below the surface, and are drawn mirrored", 100.0 * share);
		if (meanAngle > 5.0)
			report.Fail("level 0 normals are off by {:.2f} degrees on average", meanAngle);
		return report;
	}

	if (options.usage == Usage::kColor || options.usage == Usage::kLinear)
	{
		uint32_t maxAlphaError = 0;
		for (size_t i = 0; i < pixelCount; i++)
		{
			bool hasAlpha = format == asset::image::Format::kBC3 || format == asset::image::Format::kBC7;
			auto sourceAlpha = hasAlpha ? pixels[(i * 4) + 3] : 255;
			maxAlphaError = std::max(maxAlphaError, static_cast<uint32_t>(std::abs(level0[(i * 4) + 3] - sourceAlpha)));
		}
		if (maxAlphaError > 24)
			failOrWarn(std::format("max alpha error {} is too high", maxAlphaError));

		// bc7 holds alpha whether the image has it or not
		if (format != asset::image::Format::kBC7 && reference->alpha != (format == asset::image::Format::kBC3))
			report.Fail("alpha {} but format is {}", reference->alpha ? "present" : "absent", ToString(format));
	}

	// rgb weighted by alpha (the resize doesn't let the color of transparent pixels bleed into the mips), and alpha. for
	// color in linear space, where the mips are filtered, and back to srgb for comparing.
	bool srgb = options.usage == Usage::kColor;
	auto toLinear = [srgb](double c)
	{
		c /= 255.0;
		return !srgb ? c : c <= 0.04045 ? c / 12.92 : core::Pow((c + 0.055) / 1.055, 2.4);
	};
	auto fromLinear = [srgb](double c)
	{
		return 255.0 * (!srgb ? c : c <= 0.0031308 ? c * 12.92 : (1.055 * core::Pow(c, 1.0 / 2.4)) - 0.055);
	};
	auto average = [&toLinear, &fromLinear](const std::vector<uint8_t>& rgba)
	{
		std::array<double, 4> sum{};
		for (size_t i = 0; i < rgba.size(); i += 4)
		{
			for (size_t ch = 0; ch < 3; ch++)
				sum[ch] += toLinear(rgba[i + ch]) * (rgba[i + 3] / 255.0);
			sum[3] += rgba[i + 3];
		}
		for (size_t ch = 0; ch < 3; ch++)
			sum[ch] = sum[3] > 0.0 ? fromLinear(sum[ch] * 255.0 / sum[3]) : 0.0;
		sum[3] /= static_cast<double>(rgba.size() / 4);
		return sum;
	};

	// a level of one block (4x4 or smaller) holds at most four colors, on a line for bc1: one whose pixels have more
	// distinct colors than that can't keep their average, however well it is filtered, so it only warns
	auto levelAverage0 = average(level0);
	double worst = 0.0;
	size_t worstLevel = 0;
	double worstSingleBlock = 0.0;
	size_t worstSingleBlockLevel = 0;
	for (size_t levelIt = 1; levelIt < image->mipLevels.size(); levelIt++)
	{
		const auto& level = image->mipLevels[levelIt];
		bool singleBlock = level.width <= 4 && level.height <= 4;
		auto levelAverage = average(decodeLevel(level));
		for (size_t ch = 0; ch < 4; ch++)
		{
			// only the channels the format holds, and alpha: bc5's blue is a normal's z, reconstructed from x and y,
			// whose average doesn't carry over to the mips for what isn't a normal map (e.g. metallic-roughness)
			if (ch < 3 && ch >= channelCount)
				continue;
			auto d = std::abs(levelAverage[ch] - levelAverage0[ch]);
			auto& levelWorst = singleBlock ? worstSingleBlock : worst;
			if (d > levelWorst)
			{
				levelWorst = d;
				(singleBlock ? worstSingleBlockLevel : worstLevel) = levelIt;
			}
		}
	}
	// odd extents drop a row or column per level, so small drifts are expected
	if (worst > 24.0)
		failOrWarn(std::format("mip {} average is off by {:.1f}", worstLevel, worst));
	else if (worst > 12.0)
		report.Warn("mip {} average is off by {:.1f}", worstLevel, worst);
	if (worstSingleBlock > 12.0)
		report.Warn("mip {} (a single block) average is off by {:.1f}", worstSingleBlockLevel, worstSingleBlock);

	return report;
}

// prefilters an environment panorama and checks the result: every level there and finite, each level's mean radiance as the
// panorama's (filtering moves light around, it doesn't add or remove any), and the irradiance's mean over the sphere
// (its constant term) the panorama's mean too
// an environment prefiltered as the client does it: its dominant lights taken out on the cpu, and its levels and
// irradiance from the gpu's kernels, run on the cpu (see environmentkernels). panorama: a file's, or the sky's with its sun
// added (skySun: then the kernels draw it for that sun, without it, and its sun is expectedLight, which the dominant light
// found in its panorama must match)
Report CheckEnvironment(
	core::TaskExecutor& executor,
	const gfx::environment::Panorama& panorama,
	std::optional<glm::vec3> skySun = std::nullopt,
	const std::optional<gfx::environment::DominantLight>& expectedLight = std::nullopt)
{
	using namespace gfx::environment;

	Report report;
	std::vector<std::byte> data;
	auto lighting = panorama;
	auto dominantLights = ExtractDominantLights(lighting);
	std::optional<Environment> environment = environmentkernels::Prefilter(
		skySun ? environmentkernels::Source{.skySun = skySun, .skyWidth = panorama.width}
					   : environmentkernels::Source{.original = &panorama, .lighting = &lighting},
		data,
		executor);
	environment->dominantLights = std::move(dominantLights);

	auto luminance = [](const glm::dvec3& rgb) { return glm::dot(rgb, glm::dvec3(0.2126, 0.7152, 0.0722)); };
	auto mean = luminance(MeanRadiance(panorama));
	report.Info("{}x{}, mean radiance {:.4g}", panorama.width, panorama.height, mean);
	if (!(mean > 0.0) || !std::isfinite(mean))
	{
		report.Fail("the panorama is black, or not finite");
		return report;
	}

	// the dominant lights: taken out of the lighting (all but level 0), whose mean is the panorama's less their share
	// (their irradiance spread over the sphere)
	const auto& dominants = environment->dominantLights;
	auto irradianceOf = [&luminance](const DominantLight& light)
	{ return luminance(light.irradiance); };
	double dominantIrradiance = 0.0;
	for (const auto& dominant : dominants)
	{
		auto irradiance = irradianceOf(dominant);
		dominantIrradiance += irradiance;
		report.Info(
			"dominant light ({:.3f}, {:.3f}, {:.3f}), irradiance {:.4g} ({:.1f}% of the mean)",
			dominant.direction.x,
			dominant.direction.y,
			dominant.direction.z,
			irradiance,
			100.0 * irradiance / (4.0 * std::numbers::pi * mean));
		if (!dominant)
			report.Fail("a dominant light without irradiance");
	}
	auto lightingMean = mean - (dominantIrradiance / (4.0 * std::numbers::pi));
	if (dominants.size() > kMaxDominantLights)
		report.Fail("{} dominant lights, at most {}", dominants.size(), kMaxDominantLights);
	if (!std::isfinite(dominantIrradiance) || lightingMean <= 0.0)
		report.Fail("the dominant lights' irradiance {:.4g} isn't finite, or more than the panorama has", dominantIrradiance);
	if (expectedLight)
	{
		const auto& expected = *expectedLight;
		auto expectedIrradiance = irradianceOf(expected);
		if (dominants.size() != 1)
			report.Fail("{} dominant lights found, expected one of irradiance {:.4g}", dominants.size(), expectedIrradiance);
		else
		{
			const auto& dominant = dominants.front();
			auto cosine = glm::dot(dominant.direction, expected.direction);
			if (cosine < core::Cos(glm::radians(0.5)))
				report.Fail("the dominant light is {:.2f} degrees off", glm::degrees(core::Acos(std::min(cosine, 1.0F))));
			else if (auto error = std::abs((irradianceOf(dominant) / expectedIrradiance) - 1.0); error > 0.03)
				report.Fail("the dominant light's irradiance {:.4g} is off by {:.1f}%", irradianceOf(dominant), error * 100.0);
		}
	}

	// how much a level varies (the standard deviation of its luminance, by solid angle): rougher levels are smoother
	auto deviation = [&data, &luminance](const asset::image::MipLevel& level)
	{
		const auto* texels = reinterpret_cast<const uint16_t*>(data.data() + level.offset);
		double sum = 0.0;
		double sum2 = 0.0;
		double weight = 0.0;
		for (uint32_t y = 0; y < level.height; y++)
		{
			double w = core::Sin((y + 0.5) / level.height * std::numbers::pi);
			for (uint32_t x = 0; x < level.width; x++)
			{
				const auto* texel = &texels[(static_cast<size_t>(y) * level.width + x) * 4];
				auto l = luminance(glm::dvec3(glm::unpackHalf1x16(texel[0]), glm::unpackHalf1x16(texel[1]), glm::unpackHalf1x16(texel[2])));
				sum += l * w;
				sum2 += l * l * w;
				weight += w;
			}
		}
		auto mean = sum / weight;
		return std::sqrt(std::max(sum2 / weight - mean * mean, 0.0));
	};
	std::vector<double> deviations;
	for (const auto& level : environment->levels)
		deviations.push_back(deviation(level));
	report.Info("level deviations {}", deviations);
	for (size_t levelIt = 1; levelIt < deviations.size(); levelIt++)
		if (deviations[levelIt] > deviations[levelIt - 1] * 1.02)
			report.Fail("level {} varies more than level {} ({:.4g} > {:.4g}): it isn't filtered", levelIt, levelIt - 1, deviations[levelIt], deviations[levelIt - 1]);

	if (environment->levels.size() != kLevelCount || environment->size != data.size())
		report.Fail("{} levels of {} bytes, expected {} of {}", environment->levels.size(), data.size(), kLevelCount, environment->size);
	for (size_t levelIt = 0; levelIt < environment->levels.size(); levelIt++)
	{
		const auto& level = environment->levels[levelIt];
		auto levelMean = luminance(MeanRadiance(level, data));
		// level 0 is the panorama, dominant lights included (but the sky's has no sun: the shader draws it)
		auto error = std::abs(levelMean / (levelIt == 0 && !skySun ? mean : lightingMean) - 1.0);
		if (!std::isfinite(levelMean))
			report.Fail("level {} has values that aren't finite", levelIt);
		else if (error > 0.1)
			report.Fail("level {} ({}x{}) mean radiance {:.4g} is off by {:.1f}%", levelIt, level.width, level.height, levelMean, error * 100.0);
		else if (error > 0.03)
			report.Warn("level {} ({}x{}) mean radiance {:.4g} is off by {:.1f}%", levelIt, level.width, level.height, levelMean, error * 100.0);
	}

	// the sheen levels too (the Charlie lobe moves light around as the GGX one does)
	for (size_t levelIt = 0; levelIt < environment->sheenLevels.size(); levelIt++)
	{
		const auto& level = environment->sheenLevels[levelIt];
		auto levelMean = luminance(MeanRadiance(level, data));
		auto error = std::abs(levelMean / lightingMean - 1.0);
		if (!std::isfinite(levelMean))
			report.Fail("sheen level {} has values that aren't finite", levelIt);
		else if (error > 0.1)
			report.Fail("sheen level {} ({}x{}) mean radiance {:.4g} is off by {:.1f}%", levelIt, level.width, level.height, levelMean, error * 100.0);
		else if (error > 0.03)
			report.Warn("sheen level {} ({}x{}) mean radiance {:.4g} is off by {:.1f}%", levelIt, level.width, level.height, levelMean, error * 100.0);
	}

	// the constant band, times its basis function, is the mean over the sphere
	constexpr double kY00 = 0.282095;
	auto irradianceMean = glm::dvec3(glm::make_vec3(environment->irradiance[0].data())) * kY00;
	if (auto error = std::abs(luminance(irradianceMean) / lightingMean - 1.0); error > 0.02)
		report.Fail("the irradiance's mean {:.4g} is off by {:.1f}%", luminance(irradianceMean), error * 100.0);
	auto up = EvaluateIrradiance(*environment, glm::vec3(0.0F, 1.0F, 0.0F));
	auto down = EvaluateIrradiance(*environment, glm::vec3(0.0F, -1.0F, 0.0F));
	report.Info("irradiance up {:.4g}, down {:.4g}", luminance(up), luminance(down));

	return report;
}

// the sky (the client's default environment, see sky.h), as the kernels draw it on the cpu: for the default time of day,
// its panorama with its sun added checked as any environment (its sun the one dominant light found, where and as bright as
// it was put), and the atmosphere: the transmittance table against gfx::environment::SunTransmittance (which the sun's
// light is), the zenith bluer than red at noon, the sun red near the horizon, the sky's share of the light at noon as a
// clear sky's, and the night dark
// the lenses (gfx/lens.h): each traced at the d line, its effective focal length its nominal (Scale), its focus behind
// its last surface, its widest aperture and its vignetting at a full frame's corner wide open, its red and blue images'
// scale against the green's, and its ghosts' count and the brightest's share
Report CheckLenses()
{
	using namespace gfx::lens;
	Report report;
	float halfDiagonal = 0.5F * std::sqrt(36.0F * 36.0F + 24.0F * 24.0F);
	for (const auto& lens : Lenses())
	{
		if (IsPinhole(lens))
			continue;
		auto traced = Trace(lens, 587.6F);
		auto appearance = Appear(lens, lens.widestAperture, halfDiagonal);
		auto ghosts = Ghosts(lens, lens.widestAperture);
		float brightest = 0.0F;
		for (const auto& ghost : ghosts)
			brightest = std::max(brightest, std::max(ghost.reflectance.x, std::max(ghost.reflectance.y, ghost.reflectance.z)));
		report.Info(
			"{} ({}): {} surfaces, f {:.2f} mm, back focus {:.2f} mm, pupil {:.2f} mm, f/{:.2f} wide open, corner {:.3f} of the axis at {:.1f} degrees, red "
			"{:.5f} blue {:.5f} of green, {} ghosts, the brightest {:.2e}, spherical aberration {:.2e} mm/mm^3 (the bokeh's rim near {:.2f} far {:.2f}, "
			"the center {:.2f} and {:.2f}, at a circle of {:.3f} mm)",
			lens.name, lens.key, lens.surfaces.size(), traced.focalLength, traced.backFocalDistance, traced.entrancePupilRadius * 2.0F, lens.widestAperture,
			appearance.vignetting.back(), glm::degrees(appearance.fieldAngle), appearance.redScale, appearance.blueScale, ghosts.size(), brightest,
			appearance.sphericalAberration, appearance.bokehNear.back(), appearance.bokehFar.back(), appearance.bokehNear.front(), appearance.bokehFar.front(),
			appearance.bokehReference);
		// a ray down the axis reaches the sensor (the exact trace, see lens::TraceRay), and the marginal one too
		for (float share : {0.01F, 0.7F})
		{
			size_t cutAt = 0;
			if (!gfx::lens::TraceRay(lens, 550.0F, share * traced.entrancePupilRadius, 0.0F, 0.0F, &cutAt))
				report.Fail("{}: a ray at {:.2f} of the pupil doesn't reach the sensor, cut at surface {}", lens.name, share, cutAt);
		}
		if (std::abs(traced.focalLength - lens.focalLength) > 0.01F * lens.focalLength)
			report.Fail("{}: traces to {:.2f} mm rather than {:.2f}", lens.name, traced.focalLength, lens.focalLength);
		if (traced.backFocalDistance <= 0.0F)
			report.Fail("{}: its focus is {:.2f} mm behind its last surface", lens.name, traced.backFocalDistance);
		// the corner keeps some light (the 12 mm's corner is at 61 degrees, where the natural cos^4 alone leaves 0.056)
		if (!(appearance.vignetting.front() > 0.999F && appearance.vignetting.back() > 0.04F && appearance.vignetting.back() < 1.0F))
			report.Fail("{}: vignetting {:.3f} on the axis, {:.3f} at the corner", lens.name, appearance.vignetting.front(), appearance.vignetting.back());
		if (std::abs(appearance.redScale - 1.0F) > 0.02F || std::abs(appearance.blueScale - 1.0F) > 0.02F)
			report.Fail("{}: a lateral chromatic aberration of {:.4f} and {:.4f}", lens.name, appearance.redScale, appearance.blueScale);
		if (ghosts.empty() || brightest <= 0.0F || brightest > 0.1F)
			report.Fail("{}: {} ghosts, the brightest {:.2e}", lens.name, ghosts.size(), brightest);
		// the gpu's capacity for them (FrameLens fails hard past it)
		if (ghosts.size() > SHADER_TYPES_LENS_GHOST_COUNT)
			report.Fail("{}: {} ghosts, more than SHADER_TYPES_LENS_GHOST_COUNT ({})", lens.name, ghosts.size(), SHADER_TYPES_LENS_GHOST_COUNT);
		if (Streaks(lens, lens.widestAperture).size() > SHADER_TYPES_LENS_STREAK_COUNT)
			report.Fail("{}: more streaks than SHADER_TYPES_LENS_STREAK_COUNT ({})", lens.name, SHADER_TYPES_LENS_STREAK_COUNT);
	}
	return report;
}

// the ocean's simulation (gfx/ocean.h, world/shaders/waves.h), its kernels run on the cpu: its inverse FFT against a direct
// DFT, the default wind's sea's and a swell's variance over the cascades against their spectra's (their significant
// heights), and a wave's surface, made as the gpu makes it, against its closed form at two times, a day apart
Report CheckOcean(core::TaskExecutor& executor)
{
	using namespace oceankernels::bridge;
	Report report;
	auto forEach = [&executor](uint32_t count, core::std_extra::function_ref<void(uint32_t)> body)
	{ executor.ForEach(count, [&body](size_t index) { body(static_cast<uint32_t>(index)); }); };

	// core::Erfc and ErfcScaled (the foam's model's Mills's ratio, see ocean::BandFoamOf) against erfc's values at a
	// negative, either side of where their series meets their continued fraction and in the tail, within 1e-14 of each
	{
		constexpr std::array<std::array<double, 2>, 5> kErfc{{{-1.0, 1.8427007929497149}, {0.5, 0.47950012218695346}, {1.0, 0.15729920705028513}, {2.0, 0.0046777349810472658}, {5.0, 1.5374597944280349e-12}}};
		for (auto [x, erfc] : kErfc)
		{
			double scaled = erfc * core::Exp(x * x);
			if (std::abs(core::Erfc(x) / erfc - 1.0) > 1e-14 || std::abs(core::ErfcScaled(x) / scaled - 1.0) > 1e-14)
				report.Fail("erfc({}) is {:.17g} and scaled {:.17g}, not {:.17g} and {:.17g}", x, core::Erfc(x), core::ErfcScaled(x), erfc, scaled);
		}
	}

	// the FFT: a row of the gpu's length, of numbers from a hash
	{
		constexpr uint32_t kSize = SHADER_TYPES_OCEAN_SIZE;
		std::vector<Complex> row(kSize);
		uint32_t state = 12345;
		auto next = [&state]
		{
			state = state * 1664525U + 1013904223U;
			return (static_cast<float>(state >> 8) / 16777216.0F) * 2.0F - 1.0F;
		};
		for (auto& value : row)
			value = {next(), next()};
		auto transformed = row;
		Transform(transformed, kSize);
		double most = 0.0;
		double error = 0.0;
		for (uint32_t j = 0; j < kSize; j++)
		{
			std::array<double, 2> sum{};
			for (uint32_t k = 0; k < kSize; k++)
			{
				double angle = 2.0 * std::numbers::pi * static_cast<double>((j * k) % kSize) / kSize;
				double c = core::Cos(angle);
				double s = core::Sin(angle);
				sum[0] += (row[k][0] * c) - (row[k][1] * s);
				sum[1] += (row[k][0] * s) + (row[k][1] * c);
			}
			most = std::max(most, std::sqrt((sum[0] * sum[0]) + (sum[1] * sum[1])));
			std::array<double, 2> off{sum[0] - transformed[j][0], sum[1] - transformed[j][1]};
			error = std::max(error, std::sqrt((off[0] * off[0]) + (off[1] * off[1])));
		}
		report.Info("the inverse FFT of {} numbers off the DFT's by {:.2e} of its largest", kSize, error / most);
		if (error > 1e-5 * most)
			report.Fail("the inverse FFT of {} numbers is off the DFT's by {:.2e} of its largest", kSize, error / most);
	}

	// the cascades' variance: twice their texels' mean square amplitudes (each's and its mirror's), against the spectrum's
	// integral (its spread a unit integral over the directions), as significant heights (4 times their roots); and the same
	// sea's from another direction, within 0.5% (a wind along the texels' rows took 5.6% more of the variance than from 45, see
	// OceanAmplitude2)
	auto height = [&](const gfx::ocean::Waves& waves)
	{
		OceanData data{};
		gfx::ocean::SetWaves(data, waves);
		auto amplitudes = Amplitudes(data, forEach);
		double variance = 0.0;
		for (float amplitude : amplitudes)
			variance += 2.0 * amplitude;
		return 4.0 * std::sqrt(variance);
	};
	{
		gfx::ocean::Waves waves{.sea = {.swellHeight = 0.0F}};
		auto [alpha, peak] = world::ocean::WindJonswap(waves.sea.windSpeed, waves.sea.fetch * 1e3);
		double expected = 4.0 * std::sqrt(world::ocean::JonswapVariance(alpha, peak, world::ocean::kGamma, waves.sea.chop));
		double made = height(waves);
		report.Info("the wind's sea at {} m/s over {} km: significant height {:.3f} m, its spectrum's {:.3f}", waves.sea.windSpeed, waves.sea.fetch, made, expected);
		if (std::abs(made / expected - 1.0) > 0.02)
			report.Fail("the wind's sea's significant height is {:.3f} m, its spectrum's {:.3f}", made, expected);
		auto turned = waves;
		turned.sea.windDirection += 45.0F;
		double madeTurned = height(turned);
		report.Info("from {} degrees: significant height {:.3f} m", turned.sea.windDirection, madeTurned);
		if (std::abs(madeTurned / made - 1.0) > 0.005)
			report.Fail("the wind's sea's significant height from {} degrees is {:.3f} m, from {} degrees {:.3f}", turned.sea.windDirection, madeTurned, waves.sea.windDirection, made);
	}
	{
		gfx::ocean::Waves waves{.sea = {.windSpeed = 0.0F, .swellHeight = 2.0F, .swellPeriod = 12.0F}};
		double made = height(waves);
		report.Info("a swell of {} m and {} s: significant height {:.3f} m", waves.sea.swellHeight, waves.sea.swellPeriod, made);
		if (std::abs(made / waves.sea.swellHeight - 1.0) > 0.02)
			report.Fail("a swell of {} m has a significant height of {:.3f} m", waves.sea.swellHeight, made);
	}
	// the Beaufort presets: each force's mean wind over its fetch raises its probable wave height (the cascades' sea, deep,
	// without swell, its short waves JONSWAP's own, which the fetches are fitted to), or a fully developed sea under it; and
	// each wind is the force of the band it is in
	for (size_t force = 1; force < world::ocean::kBeaufort.size(); force++)
	{
		const auto& beaufort = world::ocean::kBeaufort[force];
		gfx::ocean::Waves waves{.sea = {.windSpeed = beaufort.wind, .fetch = world::ocean::BeaufortFetch(force), .swellHeight = 0.0F, .chop = 1.0F}};
		bool developed = waves.sea.fetch * 1e3 >= world::ocean::FullyDevelopedFetch(beaufort.wind) * (1.0 - 1e-4);
		double made = height(waves);
		report.Info(
			"Beaufort {} ({}): {} m/s over {:.4g} km{}, significant height {:.3f} m, the table's {}",
			force,
			beaufort.name,
			beaufort.wind,
			waves.sea.fetch,
			developed ? " (fully developed)" : "",
			made,
			beaufort.height);
		if (developed ? made > beaufort.height * 1.03 : std::abs(made / beaufort.height - 1.0) > 0.03)
			report.Fail("Beaufort {}'s preset raises a significant height of {:.3f} m, the table's {}", force, made, beaufort.height);
		if (world::ocean::BeaufortOf(beaufort.wind) != force || world::ocean::BeaufortOf(beaufort.leastWind) != force ||
			world::ocean::BeaufortOf(beaufort.leastWind - 0.05F) != force - 1)
			report.Fail("the wind of Beaufort {} ({} to its mean {} m/s) isn't its force", force, beaufort.leastWind, beaufort.wind);
	}
	// the slopes' variance the shading's lobe stands for (see OceanPixelAt): the cascades' (twice their texels' mean square
	// amplitudes times k^2) and the waves' shorter than the finest's (OceanData::surface's z), against Cox and Munk 1954's
	// mean square slope of the sun's glitter at the wind, 0.003 + 5.12e-3 U (both ways together; clean sea; their scatter
	// about it +-0.004), within a quarter, for the presets of a gentle breeze, a fresh one and a near gale; and along the wind
	// and across it (the cascades' by their wave vectors' parts along it, the shorter waves' by OceanData::surface's w), against
	// their 3.16e-3 U (+-0.004) and 0.003 + 1.92e-3 U (+-0.002), each within a quarter. their wind was at mast height, 12.5 m:
	// the wind at 10 m by a logarithmic profile over a roughness length of 0.2 mm, 2% faster. the sea's short waves JONSWAP's
	// own (a chop of 1), which the measurements are met at: steeper ones are a look
	for (size_t force : {3U, 5U, 7U})
	{
		const auto& beaufort = world::ocean::kBeaufort[force];
		gfx::ocean::Waves waves{.sea = {.windSpeed = beaufort.wind, .fetch = world::ocean::BeaufortFetch(force), .swellHeight = 0.0F, .chop = 1.0F}};
		OceanData data{};
		gfx::ocean::SetWaves(data, waves);
		// (and its surface after, as the renderer fills it, which leaves the shorter waves' slopes as they are)
		(void)gfx::ocean::SetSurface(data, 0.0F, {}, gfx::ocean::kDefaultWater);
		auto amplitudes = Amplitudes(data, forEach);
		constexpr size_t kTexelCount = SHADER_TYPES_OCEAN_SIZE * SHADER_TYPES_OCEAN_SIZE;
		double resolved = 0.0;
		double resolvedUpwind = 0.0;
		for (size_t index = 0; index < amplitudes.size(); index++)
		{
			double step = 2.0 * std::numbers::pi / data.waves.cascadeSizes[index / kTexelCount];
			double kx = (static_cast<double>(index % SHADER_TYPES_OCEAN_SIZE) - (SHADER_TYPES_OCEAN_SIZE / 2)) * step;
			double ky = (static_cast<double>((index / SHADER_TYPES_OCEAN_SIZE) % SHADER_TYPES_OCEAN_SIZE) - (SHADER_TYPES_OCEAN_SIZE / 2)) * step;
			double along = (kx * data.waves.wind[0]) + (ky * data.waves.wind[1]);
			resolved += 2.0 * amplitudes[index] * ((kx * kx) + (ky * ky));
			resolvedUpwind += 2.0 * amplitudes[index] * along * along;
		}
		double unresolved = data.surface[2];
		double upwind = resolvedUpwind + (0.5 * unresolved * (1.0 + data.surface[3]));
		double crosswind = (resolved - resolvedUpwind) + (0.5 * unresolved * (1.0 - data.surface[3]));
		constexpr double kRoughnessLength = 2e-4;
		double mastWind = beaufort.wind * core::Log2(12.5 / kRoughnessLength) / core::Log2(10.0 / kRoughnessLength);
		double measured = 0.003 + (5.12e-3 * mastWind);
		double ratio = (resolved + unresolved) / measured;
		report.Info(
			"the slopes' variance at {} m/s (Beaufort {}): the cascades' {:.4f} and shorter waves' {:.4f}, {:.2f} times Cox and Munk's {:.4f}",
			beaufort.wind,
			force,
			resolved,
			unresolved,
			ratio,
			measured);
		if (std::abs(ratio - 1.0) > 0.25)
			report.Fail("the slopes' variance at {} m/s is {:.2f} times Cox and Munk's", beaufort.wind, ratio);
		double measuredUpwind = 3.16e-3 * mastWind;
		double measuredCrosswind = 0.003 + (1.92e-3 * mastWind);
		report.Info(
			"along the wind {:.4f} and across it {:.4f}, {:.2f} and {:.2f} times Cox and Munk's {:.4f} and {:.4f}",
			upwind,
			crosswind,
			upwind / measuredUpwind,
			crosswind / measuredCrosswind,
			measuredUpwind,
			measuredCrosswind);
		if (data.surface[3] <= 0.0F)
			report.Fail("the shorter waves' slopes at {} m/s are no more along the wind than across it ({})", beaufort.wind, data.surface[3]);
		if (std::abs((upwind / measuredUpwind) - 1.0) > 0.25 || std::abs((crosswind / measuredCrosswind) - 1.0) > 0.25)
			report.Fail(
				"the slopes' variance at {} m/s along the wind is {:.2f} times Cox and Munk's, across it {:.2f} times",
				beaufort.wind,
				upwind / measuredUpwind,
				crosswind / measuredCrosswind);
	}
	// and the cpu's integral of the spectrum's slopes (what the sky's sea goes by, see ocean::SlopeVariance) against the
	// cascades', within 3%: the default sea, and a swell over water 20 m deep (TMA's factor, the swell's spectrum)
	for (const auto& waves : {gfx::ocean::Waves{}, gfx::ocean::Waves{.sea = {.depth = 20.0F, .swellHeight = 2.0F, .swellPeriod = 12.0F}}})
	{
		OceanData data{};
		gfx::ocean::SetWaves(data, waves);
		auto amplitudes = Amplitudes(data, forEach);
		constexpr size_t kTexelCount = SHADER_TYPES_OCEAN_SIZE * SHADER_TYPES_OCEAN_SIZE;
		double resolved = 0.0;
		for (size_t index = 0; index < amplitudes.size(); index++)
		{
			double step = 2.0 * std::numbers::pi / data.waves.cascadeSizes[index / kTexelCount];
			double kx = (static_cast<double>(index % SHADER_TYPES_OCEAN_SIZE) - (SHADER_TYPES_OCEAN_SIZE / 2)) * step;
			double ky = (static_cast<double>((index / SHADER_TYPES_OCEAN_SIZE) % SHADER_TYPES_OCEAN_SIZE) - (SHADER_TYPES_OCEAN_SIZE / 2)) * step;
			resolved += 2.0 * amplitudes[index] * ((kx * kx) + (ky * ky));
		}
		double integrated = gfx::ocean::SlopeVariance(data) - data.surface[2];
		report.Info(
			"the spectrum's slopes' variance ({} m/s, swell {} m, depth {} m): integrated {:.4f}, the cascades' {:.4f}",
			waves.sea.windSpeed,
			waves.sea.swellHeight,
			waves.sea.depth,
			integrated,
			resolved);
		if (std::abs(integrated / resolved - 1.0) > 0.03)
			report.Fail("the spectrum's slopes' variance integrated is {:.4f}, the cascades' {:.4f}", integrated, resolved);
	}

	// the foam (ocean::WhitecapThreshold, from the cpu's integral of the slopes, as the scene finds it) at the presets of
	// forces 3, 5 and 7, and at force 5's with whitecaps from 3 m (three cascades breaking, the third's band cut): of each
	// cascade that breaks into foam, its derivatives and how fast they change a Gaussian of the covariances its amplitudes of
	// the waves longer than the whitecap scale make (sampled; deep water, as the presets'), the share of the sea's area (as the
	// waves move it: each place's Jacobian's) whose Jacobian is under the threshold, and how often a place's whitecap ends
	// (its Jacobian rising through the threshold, a second) times the foam its texels keep after (ocean::BandFoamOf's, which
	// prints with them); foam where any cascade's is, against Monahan and O'Muircheartaigh's coverage, within 15% (the
	// model's exact for the spectrum's integral, the cascades' texels a little more of its variance, a few percent more of
	// the tail; and at force 3 the whitecaps that end are rare, a tenth's noise in their count). the presets' whitecaps from
	// where the third cascade's band begins (the first two breaking whole), a Foam of 1 (Monahan's own), over a swell of 1 m
	// of spread 0.5 and a chop of 4: not the settings' defaults, which are a look's
	constexpr float kWholeBands = world::ocean::kCascadeSizes[2] / world::ocean::kBandStepCount;
	for (auto [force, whitecapScale] : std::to_array<std::pair<size_t, float>>(
			 {{3, kWholeBands}, {5, kWholeBands}, {7, kWholeBands}, {5, 3.0F}}))
	{
		const auto& beaufort = world::ocean::kBeaufort[force];
		gfx::ocean::Waves waves{
			.sea = {.windSpeed = beaufort.wind, .fetch = world::ocean::BeaufortFetch(force), .swellHeight = 1.0F, .swellSpread = 0.5F, .chop = 4.0F},
			.foam = 1.0F,
			.whitecapScale = whitecapScale};
		OceanData data{};
		gfx::ocean::SetWaves(data, waves);
		auto amplitudes = Amplitudes(data, forEach);
		float threshold = gfx::ocean::WhitecapThreshold(waves, data);
		auto bands = gfx::ocean::FoamBands(data);
		constexpr size_t kTexelCount = SHADER_TYPES_OCEAN_SIZE * SHADER_TYPES_OCEAN_SIZE;
		double bare = 1.0;
		std::string cascades;
		double whitecapWaveNumber2 = static_cast<double>(data.whitecapWaveNumber) * data.whitecapWaveNumber;
		for (size_t cascadeIt = 0; cascadeIt < gfx::ocean::FoamCascadeCount(data); cascadeIt++)
		{
			// (Dxx Dxx, Dzz Dzz, Dxz Dxz, Dxx Dzz, Dxx Dxz, Dzz Dxz, of the derivatives and of their rates, each wave's its
			// frequency squared times its own: a rate is uncorrelated with the derivatives)
			std::array<std::array<double, 6>, 2> covariances{};
			double step = 2.0 * std::numbers::pi / data.waves.cascadeSizes[cascadeIt];
			for (size_t texel = 0; texel < kTexelCount; texel++)
			{
				double kx = (static_cast<double>(texel % SHADER_TYPES_OCEAN_SIZE) - (SHADER_TYPES_OCEAN_SIZE / 2)) * step;
				double kz = (static_cast<double>(texel / SHADER_TYPES_OCEAN_SIZE) - (SHADER_TYPES_OCEAN_SIZE / 2)) * step;
				double k2 = (kx * kx) + (kz * kz);
				if (k2 <= 0.0 || k2 >= whitecapWaveNumber2)
					continue;
				double weight = 2.0 * amplitudes[(cascadeIt * kTexelCount) + texel] * data.waves.choppiness * data.waves.choppiness / k2;
				std::array<double, 6> terms{kx * kx * kx * kx, kz * kz * kz * kz, kx * kx * kz * kz, kx * kx * kz * kz, kx * kx * kx * kz, kx * kz * kz * kz};
				for (size_t termIt = 0; termIt < terms.size(); termIt++)
				{
					covariances[0][termIt] += weight * terms[termIt];
					covariances[1][termIt] += weight * 9.81 * std::sqrt(k2) * terms[termIt];
				}
			}
			// (each covariance's Cholesky factor, rows Dxx, Dzz, Dxz)
			std::array<std::array<double, 6>, 2> factors{};
			for (size_t factorIt = 0; factorIt < 2; factorIt++)
			{
				const auto& c = covariances[factorIt];
				auto& l = factors[factorIt];
				l[0] = std::sqrt(c[0]);
				l[1] = c[3] / l[0];
				l[2] = std::sqrt(c[1] - (l[1] * l[1]));
				l[3] = c[4] / l[0];
				l[4] = (c[5] - (l[3] * l[1])) / l[2];
				l[5] = std::sqrt(c[2] - (l[3] * l[3]) - (l[4] * l[4]));
			}
			// (in chunks on the executor, each its own random numbers; the ends counted within kNear of the threshold)
			constexpr uint32_t kChunkCount = 64;
			constexpr size_t kChunkSampleCount = size_t{1} << 16U;
			constexpr double kNear = 0.005;
			std::array<std::array<double, 2>, kChunkCount> sums{};
			forEach(
				kChunkCount,
				[&](uint32_t chunk)
				{
					uint32_t state = 2463534242U + (chunk * 2654435761U);
					auto uniform = [&state]
					{
						state ^= state << 13U;
						state ^= state >> 17U;
						state ^= state << 5U;
						return (static_cast<double>(state) + 1.0) / 4294967297.0;
					};
					auto normal = [&uniform]
					{
						double radius = std::sqrt(-2.0 * core::Log2(uniform()) * std::numbers::ln2);
						return radius * core::Cos(2.0 * std::numbers::pi * uniform());
					};
					auto correlated = [&normal](const std::array<double, 6>& l)
					{
						double g0 = normal();
						double g1 = normal();
						double g2 = normal();
						return std::array<double, 3>{l[0] * g0, (l[1] * g0) + (l[2] * g1), (l[3] * g0) + (l[4] * g1) + (l[5] * g2)};
					};
					for (size_t sampleIt = 0; sampleIt < kChunkSampleCount; sampleIt++)
					{
						auto [dxx, dzz, dxz] = correlated(factors[0]);
						auto [rxx, rzz, rxz] = correlated(factors[1]);
						double jacobian = ((1.0 + dxx) * (1.0 + dzz)) - (dxz * dxz);
						sums[chunk][0] += jacobian < threshold ? jacobian : 0.0;
						if (std::abs(jacobian - threshold) < kNear)
							sums[chunk][1] += std::max((rxx * (1.0 + dzz)) + ((1.0 + dxx) * rzz) - (2.0 * dxz * rxz), 0.0);
					}
				});
			double area = 0.0;
			double ends = 0.0;
			for (const auto& sum : sums)
			{
				area += sum[0];
				ends += sum[1];
			}
			area /= static_cast<double>(kChunkCount * kChunkSampleCount);
			ends /= 2.0 * kNear * static_cast<double>(kChunkCount * kChunkSampleCount);
			auto model = gfx::ocean::BandFoamOf(bands[cascadeIt], data.waves.choppiness, threshold);
			bare *= 1.0 - std::min(area + (ends * model.kept), 1.0);
			cascades += std::format(
				"{}{}: whitecaps {:.3f}% (the model's {:.3f}%), ending {:.5f} a second ({:.5f}), foam kept {:.2f} s",
				cascadeIt == 0 ? "" : "; ",
				cascadeIt,
				100.0 * area,
				100.0 * model.whitecaps,
				ends,
				model.ends,
				model.kept);
		}
		double coverage = 1.0 - bare;
		double monahan = gfx::ocean::kWhitecapCoefficient * core::Pow(static_cast<double>(beaufort.wind), gfx::ocean::kWhitecapPower);
		report.Info(
			"foam at {} m/s (Beaufort {}, whitecaps from {:.3g} m): Jacobian under {:.4f}, {:.3f}% of the sea, Monahan's {:.3f}% ({})",
			beaufort.wind,
			force,
			whitecapScale,
			threshold,
			100.0 * coverage,
			100.0 * monahan,
			cascades);
		if (std::abs(coverage / monahan - 1.0) > 0.15)
			report.Fail("foam at {} m/s covers {:.3f}% of the sea, Monahan's {:.3f}%", beaufort.wind, 100.0 * coverage, 100.0 * monahan);
	}

	// the open ocean's water's color (IB) against its reflectance's made linear sRGB with the CIE's tables at 1 nm (the 1931
	// observer and D65, the spectrum linear between Solonenko and Mobley's wavelengths), within 1%: no red (a little under
	// zero, past sRGB's gamut), green 0.00523 and blue 0.02108
	{
		constexpr uint8_t kOpenOcean = 2; // gfx::ocean::kWaterTypes' IB
		auto color = gfx::ocean::WaterColor(kOpenOcean);
		report.Info("the open ocean's water's color (IB): {:.5f} {:.5f} {:.5f}", color[0], color[1], color[2]);
		if (color[0] != 0.0F || std::abs(color[1] / 0.00523F - 1.0F) > 0.01F || std::abs(color[2] / 0.02108F - 1.0F) > 0.01F)
			report.Fail("the open ocean's water's color (IB) is {:.5f} {:.5f} {:.5f}, not 0 0.00523 0.02108", color[0], color[1], color[2]);
	}

	// the water's light against a Monte Carlo of it (step 3's reference): a deep sea under a flat surface, the sun overhead,
	// its remote sensing reflectance seen straight down. photons enter through the surface (Fresnel's, seawater's index), take
	// exponential steps of the water's attenuation, are weighted by its albedo at each scattering, scatter by pure water's
	// phase function (1 + 0.9249 cos^2: a depolarization of 0.039, Zhang et al. 2009, as the Ocean Optics Web Book gives it)
	// or the particles' (Fournier and Forand's of n 1.10 and mu 3.5835, whose backscattering share is Petzold's average
	// particle's 0.0183, as the book gives them), and reflect back down from under the surface (Fresnel's, all of it past the
	// critical angle). each scattering adds what it sends straight up to the radiance under the surface (the local
	// estimate), which goes out through it. the particles' phase function is tabulated (its cumulative over the angle, to
	// sample it): it must integrate to 1 and its backscattering share be 0.0183, within 1% and 2%. WaterReflectance, fitted
	// to this over the types' wavelengths, against it where pure water's backscattering leads (I at 450 nm), where the
	// particles' does (III at 550 nm) and the open ocean's blue (IB at 450 nm), within 4%
	{
		constexpr double kIndex = gfx::ocean::kSeaWaterIndex;
		constexpr double kWaterAnisotropy = (1.0 - 0.039) / (1.0 + 0.039);
		constexpr double kParticleIndex = 1.10;
		constexpr double kParticleSlope = 3.5835;
		constexpr double kPi = std::numbers::pi;
		auto log = [](double value) { return core::Log2(value) * std::numbers::ln2; };
		// (unpolarized, from a medium of index from into one of index to, at an angle's cosine: 1 past the critical angle)
		auto fresnel = [](double cosine, double from, double to)
		{
			double sine = from / to * std::sqrt(std::max(1.0 - (cosine * cosine), 0.0));
			if (sine >= 1.0)
				return 1.0;
			double cosineOut = std::sqrt(1.0 - (sine * sine));
			double s = ((from * cosine) - (to * cosineOut)) / ((from * cosine) + (to * cosineOut));
			double p = ((from * cosineOut) - (to * cosine)) / ((from * cosineOut) + (to * cosine));
			return 0.5 * ((s * s) + (p * p));
		};
		auto waterPhase = [](double cosine) { return (1.0 + (kWaterAnisotropy * cosine * cosine)) / (4.0 * kPi * (1.0 + (kWaterAnisotropy / 3.0))); };
		// Fournier and Forand's per steradian at an angle (rad), as Fournier and Jonasz 1999 write it (the book's eqs. 1 and 2);
		// at delta 1, where its first part is 0 over 0, the mean of either side
		auto particlePhase = [](double angle)
		{
			constexpr double kNu = (3.0 - kParticleSlope) / 2.0;
			constexpr double kDeltaScale = 4.0 / (3.0 * (kParticleIndex - 1.0) * (kParticleIndex - 1.0));
			auto at = [](double psi)
			{
				double halfSine = core::Sin(0.5 * psi);
				double sine2 = halfSine * halfSine;
				double delta = kDeltaScale * sine2;
				double deltaNu = core::Pow(delta, kNu);
				double first = ((kNu * (1.0 - delta)) - (1.0 - deltaNu) + (((delta * (1.0 - deltaNu)) - (kNu * (1.0 - delta))) / sine2)) /
							   (4.0 * kPi * (1.0 - delta) * (1.0 - delta) * deltaNu);
				double back = core::Pow(kDeltaScale, kNu);
				double cosine = core::Cos(psi);
				return first + ((1.0 - back) / (16.0 * kPi * (kDeltaScale - 1.0) * back) * ((3.0 * cosine * cosine) - 1.0));
			};
			double delta = kDeltaScale * core::Sin(0.5 * angle) * core::Sin(0.5 * angle);
			if (std::abs(1.0 - delta) > 1e-5)
				return at(angle);
			return 0.5 * (at(angle * (1.0 - 1e-4)) + at(angle * (1.0 + 1e-4)));
		};
		// (the table: angles pi t^3 over kTableCount steps of t, dense toward 0, where the phase function grows as about
		// angle^-1.42; its values there, and its cumulative by the trapezoids of 2 pi p sin)
		constexpr size_t kTableCount = 8192;
		std::vector<double> angles(kTableCount + 1);
		std::vector<double> phases(kTableCount + 1);
		std::vector<double> cumulative(kTableCount + 1);
		for (size_t index = 1; index <= kTableCount; index++)
		{
			double t = static_cast<double>(index) / kTableCount;
			angles[index] = kPi * t * t * t;
			phases[index] = particlePhase(angles[index]);
			double previous = index == 1 ? 0.0 : 2.0 * kPi * phases[index - 1] * core::Sin(angles[index - 1]);
			cumulative[index] = cumulative[index - 1] + (0.5 * (previous + (2.0 * kPi * phases[index] * core::Sin(angles[index]))) * (angles[index] - angles[index - 1]));
		}
		phases[0] = phases[1];
		double total = cumulative[kTableCount];
		size_t right = static_cast<size_t>(std::lround(core::Cbrt(0.5) * kTableCount));
		double backShare = (total - cumulative[right]) / total;
		report.Info("Fournier and Forand's phase function (n {}, mu {}): integral {:.5f}, backscattering share {:.5f}", kParticleIndex, kParticleSlope, total, backShare);
		if (std::abs(total - 1.0) > 0.01 || std::abs((backShare / 0.0183) - 1.0) > 0.02)
			report.Fail("Fournier and Forand's phase function integrates to {:.5f} with a backscattering share of {:.5f}, not 1 and 0.0183", total, backShare);
		auto particleAt = [&](double angle)
		{
			double t = core::Cbrt(std::clamp(angle, 0.0, kPi) / kPi) * kTableCount;
			size_t index = std::min(static_cast<size_t>(t), kTableCount - 1);
			double share = t - static_cast<double>(index);
			return (phases[index] + ((phases[index + 1] - phases[index]) * share)) / total;
		};
		// (its local estimate: within 5 degrees of the way it goes, where it grows without bound and the estimate's variance with
		// it, its mean over that cone, which the light coming up, smooth over so few degrees, sees alike)
		size_t coneIndex = static_cast<size_t>(std::lround(core::Cbrt(5.0 / 180.0) * kTableCount));
		double coneAngle = angles[coneIndex];
		double coneMean = cumulative[coneIndex] / (total * 2.0 * kPi * (1.0 - core::Cos(coneAngle)));
		auto particleSeen = [&](double angle) { return angle < coneAngle ? coneMean : particleAt(angle); };
		auto sampleParticle = [&](double uniform)
		{
			double target = uniform * total;
			size_t index = static_cast<size_t>(std::upper_bound(cumulative.begin(), cumulative.end(), target) - cumulative.begin());
			index = std::clamp<size_t>(index, 1, kTableCount);
			double width = cumulative[index] - cumulative[index - 1];
			double share = width > 0.0 ? (target - cumulative[index - 1]) / width : 0.0;
			return angles[index - 1] + ((angles[index] - angles[index - 1]) * share);
		};

		// what the reference's paths scatter by (shaders/ocean.h's, on the cpu) against this table. the shader's table of the
		// particles' cumulative, at the angles pi (i / 64)^3, and its cone, a node's angle and the table's value there, within
		// 2e-5. per ring between the table's nodes, at the middle of its cosines: the phase function a scattering sees (none
		// within the cone, past it the particles' over what the cone leaves of their light; and by 10 degrees, where its first
		// part is 0 over 0), within 0.5%, and how densely the angles are drawn (past the cone the ring's share of what it
		// leaves, over the ring's directions), within 0.1%. per number drawn, the middle of each 64th: the particles' angle, by
		// this table's cumulative there against the number's share of the light past the cone, within 0.01, and pure water's
		// cosine, by its cumulative's closed form against the number, within 1e-5. and a water's optics as a scattering sees
		// them (the default water's green): its absorption and pure water's scattering as they were, the particles' without
		// the cone's share, each within 1e-4 of itself
		constexpr size_t kNodeCount = 65;
		constexpr size_t kNodeStep = kTableCount / (kNodeCount - 1);
		// (degrees: the first part is 0 over 0 at 9.936)
		constexpr std::array kNearOneAngles{9.9, 9.936, 10.0};
		std::vector<oceankernels::bridge::ScatterCase> scatterCases;
		for (size_t ringIt = 0; ringIt + 1 < kNodeCount; ringIt++)
			scatterCases.push_back(
				{.cosine = static_cast<float>(0.5 * (core::Cos(angles[ringIt * kNodeStep]) + core::Cos(angles[(ringIt + 1) * kNodeStep]))),
				 .number = static_cast<float>((static_cast<double>(ringIt) + 0.5) / (kNodeCount - 1)),
				});
		for (double angle : kNearOneAngles)
			scatterCases.push_back({.cosine = static_cast<float>(core::Cos(angle * kPi / 180.0)), .number = 0.5F});
		auto scatterOptics = gfx::ocean::WaterOpticsAt(gfx::ocean::kDefaultWater, 6);
		double scatterAttenuation = scatterOptics.absorption + scatterOptics.scattering;
		auto scatter = oceankernels::bridge::ScatterOf(
			scatterCases,
			{static_cast<float>(scatterAttenuation), static_cast<float>(scatterOptics.scattering / scatterAttenuation), static_cast<float>(scatterOptics.pureScattering / scatterOptics.scattering)});
		// (the shader's cone in this table: where it ends and the particles' light within it)
		size_t coneOutIndex = std::min<size_t>(scatter.coneNode, kNodeCount - 1) * kNodeStep;
		double coneOutShare = cumulative[coneOutIndex] / total;
		if (scatter.nodeCount != kNodeCount || scatter.cumulative.size() != kNodeCount)
		{
			report.Fail("the shader's table of the particles' cumulative has {} nodes, not {}", scatter.nodeCount, kNodeCount);
		}
		else
		{
			double tableOff = 0.0;
			for (size_t nodeIt = 0; nodeIt < kNodeCount; nodeIt++)
				tableOff = std::max(tableOff, std::abs(static_cast<double>(scatter.cumulative[nodeIt]) - (cumulative[nodeIt * kNodeStep] / total)));
			double coneOff = std::max(std::abs(static_cast<double>(scatter.cone) - angles[coneOutIndex]), std::abs(static_cast<double>(scatter.coneShare) - coneOutShare));
			double phaseOff = 0.0;
			double drawnOff = 0.0;
			double particleOff = 0.0;
			double pureOff = 0.0;
			for (size_t caseIt = 0; caseIt < scatterCases.size(); caseIt++)
			{
				const auto& result = scatter.cases[caseIt];
				double angle = core::Acos(static_cast<double>(scatterCases[caseIt].cosine));
				bool past = angle > angles[coneOutIndex];
				double phase = past ? particleAt(angle) / (1.0 - coneOutShare) : 0.0;
				phaseOff = std::max(phaseOff, past ? std::abs((static_cast<double>(result.phase) / phase) - 1.0) : std::abs(static_cast<double>(result.phase)));
				if (caseIt + 1 >= kNodeCount)
					continue;
				size_t low = caseIt * kNodeStep;
				size_t high = low + kNodeStep;
				double drawn = past ? (cumulative[high] - cumulative[low]) / (total * (1.0 - coneOutShare) * 2.0 * kPi * (core::Cos(angles[low]) - core::Cos(angles[high]))) : 0.0;
				drawnOff = std::max(drawnOff, past ? std::abs((static_cast<double>(result.drawn) / drawn) - 1.0) : std::abs(static_cast<double>(result.drawn)));
				double drawnAngle = core::Acos(std::clamp(static_cast<double>(result.particleCosine), -1.0, 1.0));
				double tableAt = core::Cbrt(drawnAngle / kPi) * kTableCount;
				size_t index = std::min(static_cast<size_t>(tableAt), kTableCount - 1);
				double reached = cumulative[index] + ((cumulative[index + 1] - cumulative[index]) * (tableAt - static_cast<double>(index)));
				auto number = static_cast<double>(scatterCases[caseIt].number);
				particleOff = std::max(particleOff, std::abs((((reached / total) - coneOutShare) / (1.0 - coneOutShare)) - number));
				auto cosine = static_cast<double>(result.pureCosine);
				double pure = (cosine + (kWaterAnisotropy * cosine * cosine * cosine / 3.0) + 1.0 + (kWaterAnisotropy / 3.0)) / (2.0 * (1.0 + (kWaterAnisotropy / 3.0)));
				pureOff = std::max(pureOff, std::abs(pure - number));
			}
			auto seenAttenuation = static_cast<double>(scatter.optics[0]);
			double seenScattering = seenAttenuation * static_cast<double>(scatter.optics[1]);
			auto seenPure = static_cast<double>(scatter.optics[2]);
			double particlesLeft = (scatterOptics.scattering - scatterOptics.pureScattering) * (1.0 - coneOutShare);
			double opticsOff = std::max(
				{std::abs(((seenAttenuation - seenScattering) / scatterOptics.absorption) - 1.0),
				 std::abs((seenScattering * seenPure / scatterOptics.pureScattering) - 1.0),
				 std::abs((seenScattering * (1.0 - seenPure) / particlesLeft) - 1.0),
				});
			report.Info(
				"the reference's scattering: the shader's table within {:.1e} of this one, its cone ({:.2f} degrees, {:.4f} of the particles' light) within {:.1e}; the phase function seen within {:.2f}%, the angles' density within {:.3f}%; the particles' angles drawn within {:.4f} of their numbers, pure water's cosines within {:.1e}; the optics seen within {:.1e}",
				tableOff,
				angles[coneOutIndex] * 180.0 / kPi,
				coneOutShare,
				coneOff,
				100.0 * phaseOff,
				100.0 * drawnOff,
				particleOff,
				pureOff,
				opticsOff);
			if (tableOff > 2e-5 || coneOff > 2e-5)
				report.Fail("the shader's table of the particles' cumulative is {:.1e} off this one, its cone {:.1e}", tableOff, coneOff);
			if (phaseOff > 0.005 || drawnOff > 0.001)
				report.Fail("the particles' phase function as a scattering sees it is {:.2f}% off, the angles' density {:.3f}%", 100.0 * phaseOff, 100.0 * drawnOff);
			if (particleOff > 0.01 || pureOff > 1e-5)
				report.Fail("the particles' angles drawn are {:.4f} off their numbers, pure water's cosines {:.1e}", particleOff, pureOff);
			if (opticsOff > 1e-4)
				report.Fail("a water's optics as a scattering sees them are {:.1e} off", opticsOff);
			// (the Ocean Light volume's blur's cone, gfx::ocean's: the shader's share within 2e-5, and the mean square of the
			// angles within it, by the trapezoids of 2 pi p sin angle^2 over the cumulative there, within 0.5%)
			double coneSquares = 0.0;
			for (size_t index = 1; index <= coneOutIndex; index++)
			{
				auto squares = [&](size_t at) { return 2.0 * kPi * phases[at] * core::Sin(angles[at]) * angles[at] * angles[at]; };
				coneSquares += 0.5 * (squares(index - 1) + squares(index)) * (angles[index] - angles[index - 1]);
			}
			double coneSquare = coneSquares / cumulative[coneOutIndex];
			double blurShareOff = std::abs(gfx::ocean::kParticleConeShare - coneOutShare);
			double blurSquareOff = std::abs((gfx::ocean::kParticleConeAngleSquare / coneSquare) - 1.0);
			report.Info("the Ocean Light volume's blur's cone: its share within {:.1e}, the mean square of its angles ({:.4e} rad^2) within {:.3f}%", blurShareOff, coneSquare, 100.0 * blurSquareOff);
			if (blurShareOff > 2e-5 || blurSquareOff > 0.005)
				report.Fail(
					"the Ocean Light volume's blur's cone (ocean::kParticleConeShare, kParticleConeAngleSquare) is {:.1e} off the particles' share within it, {:.3f}% off the mean square of its angles ({:.4e} rad^2)",
					blurShareOff,
					100.0 * blurSquareOff,
					coneSquare);
		}

		// (the Monte Carlo of a type at a wavelength, the sun sunZenith (rad) from overhead: the radiance under the surface toward
		// each view (the way the light goes up to it under the surface, a unit vector: z down, x the sun's light's way across the
		// sea) over the irradiance above it, and its standard error by its chunks' spread; kChunkCount chunks of
		// kChunkPhotonCount photons, each its own random numbers. coneOut: the particles' light within the shader's cone goes
		// on as it went, neither scattered nor lost, as the reference's paths take it)
		constexpr uint32_t kChunkCount = 64;
		constexpr size_t kChunkPhotonCount = size_t{1} << 14U;
		auto carlo = [&](const gfx::ocean::WaterOptics& optics, double sunZenith, std::span<const glm::dvec3> views, bool coneOut = false)
		{
			double coneShare = coneOut ? coneOutShare : 0.0;
			double scattering = optics.scattering - (coneShare * (optics.scattering - optics.pureScattering));
			double attenuation = optics.absorption + scattering;
			double albedo = scattering / attenuation;
			double pureShare = optics.pureScattering / scattering;
			double sunCosine = core::Cos(sunZenith);
			double sunSine = core::Sin(sunZenith) / kIndex;
			std::vector<double> sums(kChunkCount * views.size());
			forEach(
				kChunkCount,
				[&](uint32_t chunk)
				{
					// (xorshift64*, seeded by the chunk)
					uint64_t state = 0x9E3779B97F4A7C15ULL * (static_cast<uint64_t>(chunk) + 1U);
					auto uniform = [&state]
					{
						state ^= state >> 12U;
						state ^= state << 25U;
						state ^= state >> 27U;
						return (static_cast<double>((state * 2685821657736338717ULL) >> 11U) + 0.5) / 9007199254740992.0;
					};
					std::span<double> sum(sums.data() + (chunk * views.size()), views.size());
					for (size_t photonIt = 0; photonIt < kChunkPhotonCount; photonIt++)
					{
						glm::dvec3 direction(sunSine, 0.0, std::sqrt(1.0 - (sunSine * sunSine)));
						double depth = 0.0;
						double weight = 1.0 - fresnel(sunCosine, 1.0, kIndex);
						for (;;)
						{
							double next = depth - (log(uniform()) / attenuation * direction.z);
							if (next < 0.0)
							{
								// (up through the surface: what it reflects goes on down, the rest of the step mirrored)
								weight *= fresnel(-direction.z, kIndex, 1.0);
								direction.z = -direction.z;
								depth = -next;
								continue;
							}
							depth = next;
							weight *= albedo;
							// (what this scattering sends toward each view, to the surface: the local estimate)
							for (size_t viewIt = 0; viewIt < views.size(); viewIt++)
							{
								double toward = glm::dot(direction, views[viewIt]);
								double mu = -views[viewIt].z;
								double angle = 2.0 * core::Asin(std::min(0.5 * std::sqrt(std::max(2.0 * (1.0 - toward), 0.0)), 1.0));
								double particle = particleSeen(angle);
								if (coneOut)
									particle = angle < angles[coneOutIndex] ? 0.0 : particleAt(angle) / (1.0 - coneShare);
								sum[viewIt] += weight * ((pureShare * waterPhase(toward)) + ((1.0 - pureShare) * particle)) * core::Exp(-attenuation * depth / mu) / mu;
							}
							// (the scattering: pure water's, by rejection, or the particles', by the table, about the way it went)
							double cosine = 0.0;
							if (uniform() < pureShare)
							{
								do
									cosine = (2.0 * uniform()) - 1.0;
								while (uniform() * (1.0 + kWaterAnisotropy) > 1.0 + (kWaterAnisotropy * cosine * cosine));
							}
							else
								cosine = core::Cos(sampleParticle(coneShare + (uniform() * (1.0 - coneShare))));
							double sine = std::sqrt(std::max(1.0 - (cosine * cosine), 0.0));
							double turn = 2.0 * kPi * uniform();
							glm::dvec3 across = std::abs(direction.z) < 0.9 ? glm::dvec3(0.0, 0.0, 1.0) : glm::dvec3(1.0, 0.0, 0.0);
							glm::dvec3 tangent = glm::normalize(glm::cross(direction, across));
							glm::dvec3 bitangent = glm::cross(direction, tangent);
							direction = glm::normalize((direction * cosine) + (tangent * (sine * core::Cos(turn))) + (bitangent * (sine * core::Sin(turn))));
							// (Russian roulette under a thousandth)
							if (weight < 1e-3)
							{
								if (uniform() >= 0.1)
									break;
								weight *= 10.0;
							}
						}
					}
					for (double& viewSum : sum)
						viewSum /= static_cast<double>(kChunkPhotonCount);
				});
			std::vector<std::array<double, 2>> results(views.size());
			for (size_t viewIt = 0; viewIt < views.size(); viewIt++)
			{
				double mean = 0.0;
				for (uint32_t chunkIt = 0; chunkIt < kChunkCount; chunkIt++)
					mean += sums[(chunkIt * views.size()) + viewIt] / kChunkCount;
				double variance = 0.0;
				for (uint32_t chunkIt = 0; chunkIt < kChunkCount; chunkIt++)
				{
					double off = sums[(chunkIt * views.size()) + viewIt] - mean;
					variance += off * off / static_cast<double>(kChunkCount * (kChunkCount - 1));
				}
				results[viewIt] = {mean, std::sqrt(variance)};
			}
			return results;
		};
		struct Point
		{
			size_t water;
			size_t sample;
			// (also with the particles' light within the shader's cone unscattered)
			bool coneOut;
		};
		for (const auto& point : {Point{0, 2, false}, Point{2, 2, false}, Point{4, 6, true}})
		{
			auto optics = gfx::ocean::WaterOpticsAt(point.water, point.sample);
			const std::array up{glm::dvec3(0.0, 0.0, -1.0)};
			auto [under, error] = carlo(optics, 0.0, up)[0];
			double through = (1.0 - fresnel(1.0, kIndex, 1.0)) / (kIndex * kIndex);
			double reflectance = under * through;
			double closed = gfx::ocean::WaterReflectance(optics);
			double wavelength = 400.0 + (25.0 * static_cast<double>(point.sample));
			report.Info(
				"the water's reflectance ({} at {} nm), the sun overhead, seen straight down: {:.6f}/sr by the Monte Carlo (+- {:.1f}%), {:.6f} by its fit ({:.3f} times)",
				gfx::ocean::kWaterTypes[point.water].name,
				wavelength,
				reflectance,
				100.0 * error / under,
				closed,
				closed / reflectance);
			if (std::abs((closed / reflectance) - 1.0) > 0.04)
				report.Fail(
					"the water's reflectance ({} at {} nm) is {:.6f}/sr by its fit, {:.6f} by the Monte Carlo",
					gfx::ocean::kWaterTypes[point.water].name,
					wavelength,
					closed,
					reflectance);
			if (!point.coneOut)
				continue;
			// (the reference's paths take the particles' light within the shader's cone as unscattered: the Monte Carlo so
			// against itself with all of the phase function, within 5%, where the particles' scattering leads and the light
			// scattered many times with it)
			auto [without, withoutError] = carlo(optics, 0.0, up, true)[0];
			report.Info(
				"the water's light ({} at {} nm), the sun overhead, seen straight down, with the particles' light within the cone unscattered: {:.3f} times the Monte Carlo's with all of it (+- {:.1f}%)",
				gfx::ocean::kWaterTypes[point.water].name,
				wavelength,
				without / under,
				100.0 * withoutError / without);
			if (std::abs((without / under) - 1.0) > 0.05)
				report.Fail(
					"the water's light ({} at {} nm) with the particles' light within the cone unscattered is {:.3f} times the Monte Carlo's with all of it",
					gfx::ocean::kWaterTypes[point.water].name,
					wavelength,
					without / under);
		}

		// the water's light by angle (the shader's OceanWaterAngles, on the cpu) against it, the sun 60 degrees from overhead,
		// seen straight down, 40 degrees from it toward the sun and away from it, 60 degrees across and 70 toward the sun: in
		// the clearest water's blue (I at 450 nm), where pure water's single scattering is most of it, and in the default
		// type's green (1C at 550 nm), where the particles' scattering leads and the light scattered many times with it, which
		// a view toward a low sun sees most of (the Monte Carlo's own error there under 2%): within 7%
		{
			constexpr double kSunZenith = kPi / 3.0;
			struct Water
			{
				size_t water;
				size_t sample;
			};
			constexpr std::array kWaters{Water{0, 2}, Water{gfx::ocean::kDefaultWater, 6}};
			struct View
			{
				// (the eye's way from straight up, in the air, and its azimuth: 0 looking toward the sun (rad))
				double zenith;
				double azimuth;
				std::string_view name;
			};
			constexpr std::array kViews{
				View{0.0, 0.0, "straight down"},
				View{2.0 * kPi / 9.0, 0.0, "40 degrees from it toward the sun"},
				View{2.0 * kPi / 9.0, kPi, "40 degrees from it away from the sun"},
				View{kPi / 3.0, 0.5 * kPi, "60 degrees from it across"},
				View{7.0 * kPi / 18.0, 0.0, "70 degrees from it toward the sun"}};
			// (the kernel's y up, the sun's light going along x; the Monte Carlo's z down)
			std::vector<oceankernels::bridge::WaterRay> rays;
			std::vector<glm::dvec3> viewsUnder;
			auto toLight = std::array{static_cast<float>(-core::Sin(kSunZenith)), static_cast<float>(core::Cos(kSunZenith)), 0.0F};
			for (const auto& view : kViews)
			{
				double sine = core::Sin(view.zenith);
				rays.push_back({.view = {static_cast<float>(sine * core::Cos(view.azimuth)), static_cast<float>(core::Cos(view.zenith)), static_cast<float>(sine * core::Sin(view.azimuth))}, .toLight = toLight});
				double sineUnder = sine / kIndex;
				viewsUnder.emplace_back(sineUnder * core::Cos(view.azimuth), sineUnder * core::Sin(view.azimuth), -std::sqrt(1.0 - (sineUnder * sineUnder)));
			}
			for (const auto& water : kWaters)
			{
				auto optics = gfx::ocean::WaterOpticsAt(water.water, water.sample);
				auto light = gfx::ocean::WaterLightOf(optics);
				OceanData data{};
				for (size_t channelIt = 0; channelIt < 3; channelIt++)
				{
					data.waterPure[channelIt] = static_cast<float>(light.pure / light.under);
					data.waterMany[channelIt] = static_cast<float>(light.many / light.under);
				}
				auto angles = oceankernels::bridge::WaterAngles(data, rays);
				auto carlos = carlo(optics, kSunZenith, viewsUnder);
				for (size_t viewIt = 0; viewIt < kViews.size(); viewIt++)
				{
					auto [under, error] = carlos[viewIt];
					// (both under the surface over the irradiance above it: OceanWaterAngles' is over the light with the sun
					// overhead, which let in all but Fresnel's straight down, and one color for every angle is that light at any sun)
					double straightIn = light.under * (1.0 - fresnel(1.0, 1.0, kIndex));
					double model = straightIn * angles[viewIt][0];
					report.Info(
						"the water's light ({} at {} nm), the sun {:.0f} degrees from overhead, seen {}: {:.6f} by the Monte Carlo (+- {:.1f}%), {:.3f} times that by its angles, {:.3f} by one color for every angle",
						gfx::ocean::kWaterTypes[water.water].name,
						400.0 + (25.0 * static_cast<double>(water.sample)),
						kSunZenith * 180.0 / kPi,
						kViews[viewIt].name,
						under,
						100.0 * error / under,
						model / under,
						straightIn / under);
					if (std::abs((model / under) - 1.0) > 0.07)
						report.Fail(
							"the water's light by angle ({} at {} nm, seen {}) is {:.3f} times the Monte Carlo's",
							gfx::ocean::kWaterTypes[water.water].name,
							400.0 + (25.0 * static_cast<double>(water.sample)),
							kViews[viewIt].name,
							model / under);
				}
			}
		}

		// the water's light under a sky alike in every direction as the shader has it (OceanWaterSkyAt's table, on the cpu)
		// against OceanWaterAngles' mean over the sky by quadrature (256 cosines of the light by 128 directions about the eye's
		// way, either side alike), at the table's cosines of the eye's way under the surface and halfway between them: each
		// part's error times the largest coefficient it takes among the water types within 0.5% of the particles' part (a
		// water's light whose light straight down is all theirs)
		{
			constexpr int kSeenCount = 65;
			constexpr int kZenithCount = 256;
			constexpr int kAzimuthCount = 128;
			constexpr double kEta = 1.0 / kIndex;
			double straightIn = 1.0 - fresnel(1.0, 1.0, kIndex);
			std::vector<float> seenUps;
			for (int seenIt = 0; seenIt < kSeenCount; seenIt++)
				seenUps.push_back(static_cast<float>(seenIt) / static_cast<float>(kSeenCount - 1));
			auto shader = oceankernels::bridge::WaterSkies(seenUps);
			// (the coefficients: pure water's share, the particles' the rest of 1, and the light scattered many times)
			double mostPure = 0.0;
			double mostParticles = 0.0;
			double mostMany = 0.0;
			for (size_t typeIt = 0; typeIt < gfx::ocean::kWaterTypes.size(); typeIt++)
			{
				OceanData typeData{};
				(void)gfx::ocean::SetSurface(typeData, 0.0F, {}, typeIt);
				for (size_t channelIt = 0; channelIt < 3; channelIt++)
				{
					mostPure = std::max(mostPure, std::abs(static_cast<double>(typeData.waterPure[channelIt])));
					mostParticles = std::max(mostParticles, std::abs(1.0 - static_cast<double>(typeData.waterPure[channelIt])));
					mostMany = std::max(mostMany, std::abs(static_cast<double>(typeData.waterMany[channelIt])));
				}
			}
			double worst = 0.0;
			double worstSeen = 0.0;
			std::array<double, 2> ends{};
			std::string nodes;
			for (int seenIt = 0; seenIt < kSeenCount; seenIt++)
			{
				double seenUp = seenUps[seenIt];
				glm::dvec3 seen(std::sqrt(1.0 - (seenUp * seenUp)), seenUp, 0.0);
				std::array<double, 3> parts{};
				for (int zenithIt = 0; zenithIt < kZenithCount; zenithIt++)
				{
					double upDotL = (zenithIt + 0.5) / kZenithCount;
					double sine = std::sqrt(1.0 - (upDotL * upDotL));
					double underL = std::sqrt(1.0 - (kEta * kEta * (1.0 - (upDotL * upDotL))));
					double weight = upDotL * (1.0 - fresnel(upDotL, 1.0, kIndex)) / straightIn / (underL + seenUp) * 2.0 / (kZenithCount * kAzimuthCount);
					for (int azimuthIt = 0; azimuthIt < kAzimuthCount; azimuthIt++)
					{
						double azimuth = kPi * (azimuthIt + 0.5) / kAzimuthCount;
						glm::dvec3 toLight(sine * core::Cos(azimuth), upDotL, sine * core::Sin(azimuth));
						glm::dvec3 back = (kEta * toLight) + ((underL - (kEta * upDotL)) * glm::dvec3(0.0, 1.0, 0.0));
						double cosine = -glm::dot(back, seen);
						double angle = 2.0 * core::Asin(std::min(0.5 * std::sqrt(std::max(2.0 * (1.0 - cosine), 0.0)), 1.0));
						parts[0] += weight * 2.0 * waterPhase(cosine) / waterPhase(-1.0);
						parts[1] += weight * 2.0 * particleAt(angle) / particleAt(kPi);
						parts[2] += weight * 2.0 * (1.0 - (cosine * cosine));
					}
				}
				double error = ((std::abs(shader[seenIt][0] - parts[0]) * mostPure) + (std::abs(shader[seenIt][1] - parts[1]) * mostParticles) + (std::abs(shader[seenIt][2] - parts[2]) * mostMany)) / parts[1];
				if (error > worst)
				{
					worst = error;
					worstSeen = seenUp;
				}
				if (seenIt % 2 == 0)
					nodes += std::format("float3({:.7g}, {:.7g}, {:.7g}), ", parts[0], parts[1], parts[2]);
				if (seenIt == 0 || seenIt == kSeenCount - 1)
					ends[seenIt == 0 ? 0 : 1] = parts[1];
			}
			report.Info(
				"the water's light under a sky alike in every direction, the shader's table against the quadrature: at most {:.3f}% off (seen at {:.4f}; the largest coefficients pure {:.2f}, particles {:.2f}, scattered many times {:.2f}), the particles' part {:.3f} seen along the surface, {:.3f} straight down",
				100.0 * worst,
				worstSeen,
				mostPure,
				mostParticles,
				mostMany,
				ends[0],
				ends[1]);
			if (worst > 0.005)
				report.Fail("the shader's table of the water's light under a sky is {:.3f}% off the quadrature; its nodes by the quadrature: {}", 100.0 * worst, nodes);
		}

		// the water's light through a sea's waves as the shader has it (OceanWaterLit, on the cpu), in the default water's
		// green under a sun 10 degrees up, seen 12 degrees down toward it, 40 degrees beside it, across its way and away
		// from it. with no lobe over a flat sea it is OceanWaterAngles' times the light's cosine. and its five slopes along
		// the light's azimuth against a sum over both slopes of the lobe's facets (Gaussian, of a deviation of 0.1 and of
		// 0.2 each way: 161 each way out to five deviations), each facet taking the light by the area it shows it, letting
		// it in by Fresnel's and bending it its own way: within 3%
		{
			constexpr double kEta = 1.0 / kIndex;
			constexpr double kSunElevation = kPi / 18.0;
			constexpr double kPitch = kPi / 15.0;
			constexpr std::array<double, 4> kAzimuths{0.0, 2.0 * kPi / 9.0, 0.5 * kPi, kPi};
			constexpr std::array<double, 3> kDeviations{0.0, 0.1, 0.2};
			constexpr int kSlopeCount = 161;
			auto optics = gfx::ocean::WaterOpticsAt(gfx::ocean::kDefaultWater, 6);
			auto light = gfx::ocean::WaterLightOf(optics);
			double pure = light.pure / light.under;
			double many = light.many / light.under;
			OceanData data{};
			for (size_t channelIt = 0; channelIt < 3; channelIt++)
			{
				data.waterPure[channelIt] = static_cast<float>(pure);
				data.waterMany[channelIt] = static_cast<float>(many);
			}
			// (the kernel's y up, the sun's light going along x: an azimuth of 0 looks toward the sun)
			glm::dvec3 up(0.0, 1.0, 0.0);
			glm::dvec3 toLight(-core::Cos(kSunElevation), core::Sin(kSunElevation), 0.0);
			glm::dvec3 toward(-1.0, 0.0, 0.0);
			glm::dvec3 across(0.0, 0.0, 1.0);
			std::vector<oceankernels::bridge::WaterRay> flatRays;
			std::vector<oceankernels::bridge::WaterLitRay> rays;
			std::vector<glm::dvec3> views;
			for (double azimuth : kAzimuths)
			{
				glm::dvec3 view(core::Cos(kPitch) * core::Cos(azimuth), core::Sin(kPitch), core::Cos(kPitch) * core::Sin(azimuth));
				views.push_back(view);
				auto viewArray = std::array{static_cast<float>(view.x), static_cast<float>(view.y), static_cast<float>(view.z)};
				auto toLightArray = std::array{static_cast<float>(toLight.x), static_cast<float>(toLight.y), static_cast<float>(toLight.z)};
				flatRays.push_back({.view = viewArray, .toLight = toLightArray});
				for (double deviation : kDeviations)
					rays.push_back({.view = viewArray, .toLight = toLightArray, .deviation = static_cast<float>(deviation)});
			}
			auto flat = oceankernels::bridge::WaterAngles(data, flatRays);
			auto lit = oceankernels::bridge::WaterLit(data, rays);
			double straightIn = 1.0 - fresnel(1.0, 1.0, kIndex);
			double worstFlat = 0.0;
			double worstLobe = 0.0;
			std::string lobes;
			for (size_t viewIt = 0; viewIt < views.size(); viewIt++)
			{
				const auto& view = views[viewIt];
				double flatLit = static_cast<double>(flat[viewIt][1]) * toLight.y;
				worstFlat = std::max(worstFlat, std::abs((static_cast<double>(lit[viewIt * kDeviations.size()][1]) / flatLit) - 1.0));
				// (the eye's way under a flat surface, toward it)
				glm::dvec3 seen = (kEta * view) + ((std::sqrt(1.0 - (kEta * kEta * (1.0 - (view.y * view.y)))) - (kEta * view.y)) * up);
				for (size_t deviationIt = 1; deviationIt < kDeviations.size(); deviationIt++)
				{
					double deviation = kDeviations[deviationIt];
					double sum = 0.0;
					double shares = 0.0;
					for (int alongIt = 0; alongIt < kSlopeCount; alongIt++)
						for (int acrossIt = 0; acrossIt < kSlopeCount; acrossIt++)
						{
							double slopeAlong = (((alongIt + 0.5) / kSlopeCount) - 0.5) * 10.0 * deviation;
							double slopeAcross = (((acrossIt + 0.5) / kSlopeCount) - 0.5) * 10.0 * deviation;
							// (a facet whose surface rises toward the light leans away from it)
							glm::dvec3 facet = glm::normalize(up - (slopeAlong * toward) - (slopeAcross * across));
							double facetDotL = glm::dot(facet, toLight);
							if (facetDotL <= 0.0)
								continue;
							double share = core::Exp(-0.5 * ((slopeAlong * slopeAlong) + (slopeAcross * slopeAcross)) / (deviation * deviation)) * facetDotL / facet.y;
							shares += share;
							double underL = std::sqrt(1.0 - (kEta * kEta * (1.0 - (facetDotL * facetDotL))));
							glm::dvec3 back = (kEta * toLight) + ((underL - (kEta * facetDotL)) * facet);
							if (back.y <= 0.0)
								continue;
							double cosine = -glm::dot(back, seen);
							double angle = std::max(2.0 * core::Asin(std::min(0.5 * std::sqrt(std::max(2.0 * (1.0 - cosine), 0.0)), 1.0)), static_cast<double>(scatter.cone));
							double particles = particleAt(angle) / particleAt(kPi);
							sum += share * 2.0 * (particles + (pure * ((waterPhase(cosine) / waterPhase(-1.0)) - particles)) + (many * (1.0 - (cosine * cosine)))) / (back.y + seen.y) *
								   (1.0 - fresnel(facetDotL, 1.0, kIndex));
						}
					double fine = sum / shares * toLight.y / straightIn;
					double shader = lit[(viewIt * kDeviations.size()) + deviationIt][1];
					worstLobe = std::max(worstLobe, std::abs((shader / fine) - 1.0));
					lobes += std::format("{}{:.0f} degrees from the sun, deviation {}: {:.3f} times the flat sea's, {:.3f} of the sum's", lobes.empty() ? "" : "; ", kAzimuths[viewIt] * 180.0 / kPi, deviation, shader / flatLit, shader / fine);
				}
			}
			report.Info("the water's light through a sea's waves, the sun 10 degrees up, seen 12 degrees down: with no lobe {:.1e} off the flat sea's; {}", worstFlat, lobes);
			if (worstFlat > 1e-5)
				report.Fail("the water's light through a flat sea with no lobe is {:.1e} off OceanWaterAngles' times the light's cosine", worstFlat);
			if (worstLobe > 0.03)
				report.Fail("the water's light through a lobe by five slopes is {:.1f}% off the sum over its facets ({})", 100.0 * worstLobe, lobes);
			// how far the light reaches in the default water (OceanData::water's a: how wide a surface the light seen at
			// a point came in through), a mean of its wavelengths' lengths: between the least and the greatest of them
			OceanData reachData{};
			(void)gfx::ocean::SetSurface(reachData, 0.0F, {}, gfx::ocean::kDefaultWater);
			double reach = reachData.water[3];
			double leastReach = 1e30;
			double mostReach = 0.0;
			for (size_t sampleIt = 0; sampleIt < gfx::ocean::kWaterSampleCount; sampleIt++)
			{
				auto sample = gfx::ocean::WaterOpticsAt(gfx::ocean::kDefaultWater, sampleIt);
				double length = 1.0 / (sample.absorption + sample.backscattering);
				leastReach = std::min(leastReach, length);
				mostReach = std::max(mostReach, length);
			}
			report.Info("the light's reach in the default water: {:.1f} m (its wavelengths' {:.1f} to {:.1f} m)", reach, leastReach, mostReach);
			if (!(reach > leastReach && reach < mostReach))
				report.Fail("the light's reach in the default water, {:.2f} m, is outside its wavelengths' ({:.2f} to {:.2f} m)", reach, leastReach, mostReach);
		}

		// the sea's lobe as the shader has it (OceanLobeDistribution, OceanLobeSeen, on the cpu: the lights' glitter's and
		// the reference's), Beckmann's: its facets' areas along the surface sum to 1, and those a direction sees, by the
		// areas they show it, to the surface's own toward it (Smith's share of them seen made for that), over the facets'
		// slopes to six deviations (201 each way): a round lobe seen 80 degrees from its normal, a stretched one seen 85
		// degrees from it at 30 degrees from its stretch, and a narrow one seen 60 degrees from it across the stretch
		{
			struct Lobe
			{
				std::array<float, 2> alphas{};
				double fromNormal = 0.0;
				double azimuth = 0.0;
			};
			constexpr std::array<Lobe, 3> kLobes{{{{0.25F, 0.25F}, 80.0, 0.0}, {{0.4F, 0.1F}, 85.0, 30.0}, {{0.05F, 0.02F}, 60.0, 90.0}}};
			constexpr int kSlopeCount = 201;
			double worstArea = 0.0;
			double worstSeen = 0.0;
			std::string seens;
			for (const auto& lobe : kLobes)
			{
				double fromNormal = lobe.fromNormal * kPi / 180.0;
				double azimuth = lobe.azimuth * kPi / 180.0;
				glm::dvec3 direction(core::Sin(fromNormal) * core::Cos(azimuth), core::Sin(fromNormal) * core::Sin(azimuth), core::Cos(fromNormal));
				std::vector<oceankernels::bridge::LobeCase> cases;
				std::vector<double> areas;
				std::vector<double> shown;
				// (a facet of slopes x and y: its normal (-x, -y, 1) over its length, its area along the surface the
				// slopes' cell times the density times the normal's z to the fourth)
				glm::dvec2 cell(12.0 * lobe.alphas[0] / std::sqrt(2.0) / kSlopeCount, 12.0 * lobe.alphas[1] / std::sqrt(2.0) / kSlopeCount);
				for (int xIt = 0; xIt < kSlopeCount; xIt++)
					for (int yIt = 0; yIt < kSlopeCount; yIt++)
					{
						glm::dvec3 facet = glm::normalize(glm::dvec3(-(xIt + 0.5 - (0.5 * kSlopeCount)) * cell.x, -(yIt + 0.5 - (0.5 * kSlopeCount)) * cell.y, 1.0));
						cases.push_back({.facet = {static_cast<float>(facet.x), static_cast<float>(facet.y), static_cast<float>(facet.z)},
										 .direction = {static_cast<float>(direction.x), static_cast<float>(direction.y), static_cast<float>(direction.z)},
										 .alphas = lobe.alphas});
						areas.push_back(cell.x * cell.y * facet.z * facet.z * facet.z * facet.z);
						shown.push_back(std::max(glm::dot(facet, direction), 0.0) / facet.z);
					}
				auto lobes = oceankernels::bridge::Lobes(cases);
				double area = 0.0;
				double seen = 0.0;
				for (size_t caseIt = 0; caseIt < cases.size(); caseIt++)
				{
					area += static_cast<double>(lobes[caseIt][0]) * areas[caseIt];
					seen += static_cast<double>(lobes[caseIt][0]) * areas[caseIt] * shown[caseIt];
				}
				seen *= static_cast<double>(lobes[0][1]) / direction.z;
				worstArea = std::max(worstArea, std::abs(area - 1.0));
				worstSeen = std::max(worstSeen, std::abs(seen - 1.0));
				seens += std::format("{}alphas {} and {} seen {:.0f} degrees from the normal: areas {:.4f}, seen {:.4f} of the surface's (Smith's share {:.4f})", seens.empty() ? "" : "; ",
									 lobe.alphas[0], lobe.alphas[1], lobe.fromNormal, area, seen, lobes[0][1]);
			}
			report.Info("the sea's lobe: {}", seens);
			if (worstArea > 0.001)
				report.Fail("the sea's lobe's facets' areas along the surface sum {:.2f}% off 1 ({})", 100.0 * worstArea, seens);
			if (worstSeen > 0.001)
				report.Fail("the sea's lobe's facets a direction sees show it {:.2f}% off the surface's own area toward it ({})", 100.0 * worstSeen, seens);
		}
	}

	// a cascade's tiles (OceanTilesAt): their weights none under 0 and their squares summing to 1, and each weight's gradient its
	// central differences (a neighbor whose triangle hasn't the corner has its weight 0) within 0.5% of one over the size, at
	// places across the sea in units of the size, either side of the origin and up to a hundred sizes out, one on a
	// triangle's edge and one by a lattice point, for each cascade. (the step is a 200th of the size each way, the float places'
	// own: the weights are smooth to their second derivatives, so a difference is off by the step's square's share)
	{
		constexpr std::array<std::array<double, 2>, 6> kPlaces{{{0.37, -1.29}, {-15.13, 4.72}, {61.25, -98.01}, {-2.34, 37.77}, {3.3, 3.3}, {0.004, -0.003}}};
		constexpr double kStep = 0.005;
		std::vector<oceankernels::bridge::TilesCase> cases;
		for (size_t cascadeIt = 0; cascadeIt < world::ocean::kCascadeSizes.size(); cascadeIt++)
		{
			double size = world::ocean::kCascadeSizes[cascadeIt];
			for (const auto& place : kPlaces)
				for (const auto& offset : std::array<std::array<double, 2>, 5>{{{0.0, 0.0}, {kStep, 0.0}, {-kStep, 0.0}, {0.0, kStep}, {0.0, -kStep}}})
					cases.push_back({{static_cast<float>((place[0] + offset[0]) * size), static_cast<float>((place[1] + offset[1]) * size)}, static_cast<uint32_t>(cascadeIt), static_cast<float>(size)});
		}
		auto tiles = oceankernels::bridge::TilesAt(cases);
		// (a lattice point's weight at a place's tiles: 0 where it isn't one of their corners)
		auto weightOf = [](const oceankernels::bridge::Tiles& at, const std::array<int32_t, 2>& corner)
		{
			for (size_t cornerIt = 0; cornerIt < at.corners.size(); cornerIt++)
				if (at.corners[cornerIt] == corner)
					return static_cast<double>(at.weights[cornerIt]);
			return 0.0;
		};
		double worstNorm = 0.0;
		double worstGradient = 0.0;
		double least = 0.0;
		size_t worstAt = 0;
		for (size_t placeIt = 0; placeIt < cases.size(); placeIt += 5)
		{
			const auto& at = tiles[placeIt];
			double size = cases[placeIt].size;
			double stepX = static_cast<double>(cases[placeIt + 1].place[0]) - cases[placeIt + 2].place[0];
			double stepZ = static_cast<double>(cases[placeIt + 3].place[1]) - cases[placeIt + 4].place[1];
			double norm = 0.0;
			for (size_t cornerIt = 0; cornerIt < at.corners.size(); cornerIt++)
			{
				double weight = at.weights[cornerIt];
				norm += weight * weight;
				least = std::min(least, weight);
				double alongX = (weightOf(tiles[placeIt + 1], at.corners[cornerIt]) - weightOf(tiles[placeIt + 2], at.corners[cornerIt])) / stepX;
				double alongZ = (weightOf(tiles[placeIt + 3], at.corners[cornerIt]) - weightOf(tiles[placeIt + 4], at.corners[cornerIt])) / stepZ;
				double error = std::max(std::abs(at.gradients[cornerIt][0] - alongX), std::abs(at.gradients[cornerIt][1] - alongZ)) * size;
				if (error > worstGradient)
				{
					worstGradient = error;
					worstAt = placeIt;
				}
			}
			worstNorm = std::max(worstNorm, std::abs(norm - 1.0));
		}
		report.Info("the cascades' tiles: their weights' squares' sum within {:.2e} of 1, the least weight {}, each weight's gradient within {:.3f}% of one over the size of the central differences'", worstNorm, least, 100.0 * worstGradient);
		if (worstNorm > 1e-5 || least < 0.0 || worstGradient > 0.005)
			report.Fail("the cascades' tiles: their weights' squares' sum {:.2e} off 1, the least weight {}, a weight's gradient {:.3f}% of one over the size off the central differences' (at {}, {} m in the cascade of {} m)", worstNorm, least, 100.0 * worstGradient, cases[worstAt].place[0], cases[worstAt].place[1], cases[worstAt].size);
	}

	// a wave of amplitude a along k on a patch of 16 texels (16 m), as its mirror's texel holds its conjugate: the height
	// a cos(k.x - wt), its slopes and its horizontal displacement and derivatives from it (toward the crests), w its
	// angular frequency made a whole multiple of the period's
	{
		constexpr uint32_t kSize = 16;
		constexpr float kPatch = 16.0F;
		constexpr double kAmplitude = 0.5;
		constexpr double kChoppiness = 0.7;
		constexpr std::array<int, 2> kWave{2, 1};
		OceanData data{};
		data.waves.cascadeSizes[0] = kPatch;
		data.waves.choppiness = static_cast<float>(kChoppiness);
		std::vector<std::array<float, 4>> spectrum(kSize * kSize, std::array<float, 4>{});
		spectrum[((kSize / 2 + kWave[1]) * kSize) + (kSize / 2 + kWave[0])] = {static_cast<float>(kAmplitude / 2.0), 0.0F, 0.0F, 0.0F};
		spectrum[((kSize / 2 - kWave[1]) * kSize) + (kSize / 2 - kWave[0])] = {0.0F, 0.0F, static_cast<float>(kAmplitude / 2.0), 0.0F};
		double step = 2.0 * std::numbers::pi / kPatch;
		double kx = kWave[0] * step;
		double kz = kWave[1] * step;
		double k = std::sqrt((kx * kx) + (kz * kz));
		double omega = std::sqrt((9.81 * k) + (7.2e-5 * k * k * k));
		double period = SHADER_TYPES_OCEAN_PERIOD;
		double quantized = std::round(omega * period / (2.0 * std::numbers::pi)) * 2.0 * std::numbers::pi / period;
		for (double time : {7.3, 86400.0 + 7.3})
		{
			gfx::ocean::SetTime(data, time, 0.0F);
			auto texels = Surface(data, spectrum, kSize);
			double error = 0.0;
			for (uint32_t texelIt = 0; texelIt < texels.size(); texelIt++)
			{
				double x = (texelIt % kSize) * kPatch / kSize;
				double z = (texelIt / kSize) * kPatch / kSize;
				// (the phase's turns wrapped first: w t is thousands of turns a day on)
				double turns = (quantized * time) / (2.0 * std::numbers::pi);
				double theta = ((kx * x) + (kz * z)) - (2.0 * std::numbers::pi * (turns - std::floor(turns)));
				double c = kAmplitude * core::Cos(theta);
				double s = kAmplitude * core::Sin(theta);
				std::array<double, 8> expected{
					-kChoppiness * kx / k * s, c, -kChoppiness * kz / k * s, -kx * s, -kz * s,
					-kChoppiness * kx * kx / k * c, -kChoppiness * kz * kz / k * c, -kChoppiness * kx * kz / k * c};
				const auto& texel = texels[texelIt];
				std::array<double, 8> made{
					texel.displacement[0], texel.displacement[1], texel.displacement[2], texel.slope[0], texel.slope[1],
					texel.derivatives[0], texel.derivatives[1], texel.derivatives[2]};
				for (size_t fieldIt = 0; fieldIt < made.size(); fieldIt++)
					error = std::max(error, std::abs(made[fieldIt] - expected[fieldIt]));
			}
			report.Info("a wave of {} m along ({}, {}) at {} s: off its closed form by {:.2e} m", kAmplitude, kWave[0], kWave[1], time, error);
			if (error > 1e-3 * kAmplitude)
				report.Fail("a wave of {} m along ({}, {}) at {} s is off its closed form by {:.2e} m", kAmplitude, kWave[0], kWave[1], time, error);
		}
	}

	// the surface's clipmap, its levels past the finest about eyes here and there (by the origin, a level's cell's edges, far
	// off), as its vertices place them: a ring's quads cover its level but for a square hole of half its size, the grid points
	// around the edge of the level inside it all go whole to the coarser level's places (even ones), and those lie on the
	// hole's edge, whose own grid points stay: the levels meet at the same points, without cracks
	{
		constexpr int32_t kSize = SHADER_TYPES_OCEAN_GRID_SIZE;
		constexpr float kFinest = 2.0F * world::ocean::kCascadeSizes.back() / SHADER_TYPES_OCEAN_SIZE;
		constexpr std::array<std::array<float, 2>, 6> kEyes{
			{{0.0F, 0.0F}, {0.5F * kFinest, 0.25F * kFinest}, {3.999F * kFinest, 7.999F * kFinest}, {-0.001F * kFinest, -4.001F * kFinest}, {12345.67F, -6789.01F}, {-15.999F * kFinest, 31.999F * kFinest}}};
		constexpr uint32_t kLevelCount = 4;
		uint32_t checkedCount = 0;
		for (const auto& eye : kEyes)
			for (uint32_t level = 1; level <= kLevelCount; level++)
			{
				auto clipmap = Clipmap(eye, kFinest, level);
				auto where = [&] { return std::format("the ocean's level {} about ({:.4f}, {:.4f}) m", level, eye[0], eye[1]); };
				std::array<int32_t, 2> first{INT32_MAX, INT32_MAX};
				for (const auto& quad : clipmap.quads)
					first = {std::min(first[0], quad[0]), std::min(first[1], quad[1])};
				std::vector<bool> covered(static_cast<size_t>(kSize) * kSize, false);
				bool fits = true;
				for (const auto& quad : clipmap.quads)
				{
					int32_t x = quad[0] - first[0];
					int32_t z = quad[1] - first[1];
					size_t index = (static_cast<size_t>(z) * kSize) + x;
					fits = fits && x < kSize && z < kSize && !covered[index];
					if (x < kSize && z < kSize)
						covered[index] = true;
				}
				// the hole: what the ring leaves, a square of half the level each way
				std::array<int32_t, 2> holeLow{kSize, kSize};
				std::array<int32_t, 2> holeHigh{-1, -1};
				int32_t uncoveredCount = 0;
				for (int32_t z = 0; z < kSize; z++)
					for (int32_t x = 0; x < kSize; x++)
						if (!covered[(static_cast<size_t>(z) * kSize) + x])
						{
							uncoveredCount++;
							holeLow = {std::min(holeLow[0], x), std::min(holeLow[1], z)};
							holeHigh = {std::max(holeHigh[0], x + 1), std::max(holeHigh[1], z + 1)};
						}
				if (!fits || uncoveredCount != (kSize / 2) * (kSize / 2) || holeHigh[0] - holeLow[0] != kSize / 2 || holeHigh[1] - holeLow[1] != kSize / 2)
				{
					report.Fail("{}: its ring's quads don't cover it around a square hole of half its size", where());
					continue;
				}
				// the hole's edge's grid points (in the level's spacing from the world's origin), each met from both sides
				auto onEdge = [&](float x, float z)
				{
					float low0 = static_cast<float>(first[0] + holeLow[0]);
					float low1 = static_cast<float>(first[1] + holeLow[1]);
					float high0 = low0 + (kSize / 2);
					float high1 = low1 + (kSize / 2);
					bool inside = x >= low0 && x <= high0 && z >= low1 && z <= high1;
					return inside && (x == low0 || x == high0 || z == low1 || z == high1) && x == std::floor(x) && z == std::floor(z);
				};
				bool inner = std::ranges::all_of(
					clipmap.innerEdge,
					[&](const auto& point)
					{ return point[2] == 1.0F && std::fmod(point[0], 2.0F) == 0.0F && std::fmod(point[1], 2.0F) == 0.0F && onEdge(point[0] / 2.0F, point[1] / 2.0F); });
				bool hole = std::ranges::all_of(clipmap.holeEdge, [&](const auto& point) { return point[2] == 0.0F && onEdge(point[0], point[1]); });
				if (!inner)
					report.Fail("{}: the edge of the level inside it doesn't go whole onto its hole's edge's grid points", where());
				if (!hole)
					report.Fail("{}: its hole's edge's grid points move", where());
				checkedCount++;
			}
		report.Info(
			"the surface's levels 1 to {} about {} eyes: rings of {} quads around a hole of {} each way, the edge of the level inside ({} grid points) on its edge's, {} of {} whole",
			kLevelCount, kEyes.size(), kSize * kSize * 3 / 4, kSize / 2, 4 * kSize, checkedCount, kEyes.size() * kLevelCount);
		for (float eyeHeight : {1.0F, 2.0F, 100.0F, 1000.0F})
		{
			float spacing = gfx::ocean::FinestSpacing(eyeHeight);
			report.Info("an eye {} m over the sea: the finest spacing {:.4g} m, {} levels", eyeHeight, spacing, gfx::ocean::LevelCount(eyeHeight, spacing));
		}
	}

	// the sea's specular's reflectance of a uniform environment (gfx::kEnvironmentBrdfSea: the split sum's integral with
	// Fresnel's own of seawater's index at each facet) against that integral made here. a mirror's row, past its first
	// entry (0.06 degrees off the surface), against Fresnel's own at the view's cosine, within 0.2%; and entries from
	// grazing to straight down of a mirror's row, a near sea's and a far one's (roughness 0, 0.29 and 0.61), by 512
	// stratified samples of the GGX distribution each way, within 1%
	{
		constexpr double kIndex = gfx::ocean::kSeaWaterIndex;
		constexpr double kPi = std::numbers::pi;
		constexpr size_t kSize = gfx::kEnvironmentBrdfSize;
		constexpr size_t kSampleCount = 512;
		// (the table's lobes' least alphas: its first row's, and the shading's)
		constexpr double kMirrorAlpha = 1e-4;
		constexpr double kLeastAlpha = 1e-3;
		auto fresnel = [](double cosine)
		{
			double sine = std::sqrt(std::max(1.0 - (cosine * cosine), 0.0)) / kIndex;
			double cosineOut = std::sqrt(1.0 - (sine * sine));
			double s = (cosine - (kIndex * cosineOut)) / (cosine + (kIndex * cosineOut));
			double p = (cosineOut - (kIndex * cosine)) / (cosineOut + (kIndex * cosine));
			return 0.5 * ((s * s) + (p * p));
		};
		double mirrorOff = 0.0;
		for (size_t column = 1; column < kSize; column++)
		{
			double cosine = static_cast<double>(column) / (kSize - 1);
			mirrorOff = std::max(mirrorOff, std::abs((static_cast<double>(gfx::kEnvironmentBrdfSea[column]) / fresnel(cosine)) - 1.0));
		}
		double lobeOff = 0.0;
		for (size_t row : {size_t{0}, size_t{9}, size_t{19}})
			for (size_t column : {size_t{1}, size_t{5}, size_t{11}, size_t{20}, size_t{31}})
			{
				double roughness = static_cast<double>(row) / (kSize - 1);
				double alpha2 = std::max(roughness * roughness, row == 0 ? kMirrorAlpha : kLeastAlpha);
				alpha2 *= alpha2;
				double nDotV = static_cast<double>(column) / (kSize - 1);
				double viewAcross = std::sqrt(1.0 - (nDotV * nDotV));
				double sum = 0.0;
				for (size_t sampleIt = 0; sampleIt < kSampleCount * kSampleCount; sampleIt++)
				{
					double first = (static_cast<double>(sampleIt / kSampleCount) + 0.5) / kSampleCount;
					double second = (static_cast<double>(sampleIt % kSampleCount) + 0.5) / kSampleCount;
					double nDotH = std::sqrt((1.0 - first) / (1.0 + ((alpha2 - 1.0) * first)));
					double vDotH = (viewAcross * std::sqrt(std::max(1.0 - (nDotH * nDotH), 0.0)) * core::Cos(2.0 * kPi * second)) + (nDotV * nDotH);
					double nDotL = (2.0 * vDotH * nDotH) - nDotV;
					if (vDotH <= 0.0 || nDotL <= 0.0)
						continue;
					double visibility =
						0.5 / ((nDotL * std::sqrt((nDotV * nDotV * (1.0 - alpha2)) + alpha2)) + (nDotV * std::sqrt((nDotL * nDotL * (1.0 - alpha2)) + alpha2)));
					sum += fresnel(vDotH) * visibility * 4.0 * vDotH * nDotL / nDotH;
				}
				double here = sum / static_cast<double>(kSampleCount * kSampleCount);
				lobeOff = std::max(lobeOff, std::abs((static_cast<double>(gfx::kEnvironmentBrdfSea[(row * kSize) + column]) / here) - 1.0));
			}
		report.Info(
			"the sea's specular's table: a mirror's row within {:.3f}% of Fresnel's own, 15 entries of three rows within {:.2f}% of their integral made here",
			100.0 * mirrorOff, 100.0 * lobeOff);
		if (mirrorOff > 0.002 || lobeOff > 0.01)
			report.Fail("the sea's specular's table is {:.3f}% off Fresnel's own in a mirror's row, {:.2f}% off its integral elsewhere", 100.0 * mirrorOff, 100.0 * lobeOff);
	}

	// world's sea on the cpu (world/sea.h), of the default sea at its default time: its first cascade of 16 texels each way
	// against the surface the checked kernels above make of its spectrum (the same functions, with the platform's libm); its
	// heights at points along a line, the place displaced to each within a millimeter of it after 8 steps (and how far after
	// 2 and 4); 64 and 128 texels' heights against 256's, and the time each takes, for the resolution the physics is to
	// take; and the 64's displacements' fingerprint, which every platform's is to match
	{
		auto waves = world::ocean::WavesOf({});
		constexpr double kTime = world::ocean::kDefaultTime;
		{
			constexpr uint32_t kSize = 16;
			world::ocean::Sea sea(waves, kSize, executor);
			sea.Update(kTime, executor);
			OceanData data{};
			data.waves = waves;
			world::ocean::SetTime(data.waves, kTime);
			std::vector<std::array<float, 4>> spectrum(kSize * kSize);
			for (uint32_t texelIt = 0; texelIt < spectrum.size(); texelIt++)
			{
				const auto& texel = sea.GetSpectrum()[texelIt];
				spectrum[texelIt] = {texel.x, texel.y, texel.z, texel.w};
			}
			auto texels = Surface(data, spectrum, kSize);
			double off = 0.0;
			double largest = 0.0;
			for (uint32_t texelIt = 0; texelIt < texels.size(); texelIt++)
				for (uint32_t axisIt = 0; axisIt < 3; axisIt++)
				{
					off = std::max(off, static_cast<double>(std::abs(sea.GetDisplacements()[texelIt][axisIt] - texels[texelIt].displacement[axisIt])));
					largest = std::max(largest, static_cast<double>(std::abs(texels[texelIt].displacement[axisIt])));
				}
			report.Info("world's sea: its first cascade of {} texels off the checked kernels' surface by {:.2e} m (of {:.3f} m)", kSize, off, largest);
			if (off > 1e-5 * largest)
				report.Fail("world's sea's first cascade of {} texels is {:.2e} m off the checked kernels' surface (of {:.3f} m)", kSize, off, largest);
		}
		constexpr uint32_t kPointCount = 16;
		std::vector<glm::vec2> points(kPointCount);
		for (uint32_t pointIt = 0; pointIt < kPointCount; pointIt++)
			points[pointIt] = glm::vec2(7.3F * static_cast<float>(pointIt) - 41.0F, 3.1F * static_cast<float>(pointIt) + 12.0F);
		constexpr uint32_t kStepCount = 8;
		auto measure = [&](uint32_t size)
		{
			auto start = std::chrono::steady_clock::now();
			world::ocean::Sea sea(waves, size, executor);
			auto spectrumMade = std::chrono::steady_clock::now();
			sea.Update(kTime, executor);
			auto updated = std::chrono::steady_clock::now();
			auto heights = sea.HeightsAt(points, kStepCount, executor);
			auto measured = std::chrono::steady_clock::now();
			report.Info(
				"world's sea of {} texels: its spectrum made in {:.1f} ms, a surface in {:.1f} ms, {} heights in {:.2f} ms",
				size,
				std::chrono::duration<double, std::milli>(spectrumMade - start).count(),
				std::chrono::duration<double, std::milli>(updated - spectrumMade).count(),
				kPointCount,
				std::chrono::duration<double, std::milli>(measured - updated).count());
			return std::pair{std::move(sea), heights};
		};
		auto [full, fullHeights] = measure(SHADER_TYPES_OCEAN_SIZE);
		for (uint32_t stepCount : {2U, 4U, kStepCount})
		{
			auto heights = full.HeightsAt(points, stepCount, executor);
			float miss = 0.0F;
			for (const auto& height : heights)
				miss = std::max(miss, height.miss);
			report.Info("world's sea's heights at {} points, {} steps: the last step's place {:.2e} m off at most", kPointCount, stepCount, miss);
			if (stepCount == kStepCount && miss > 1e-3F)
				report.Fail("world's sea's heights: a point's place is {:.2e} m off after {} steps", miss, stepCount);
		}
		for (uint32_t size : {64U, 128U})
		{
			auto [sea, heights] = measure(size);
			double squares = 0.0;
			double most = 0.0;
			for (uint32_t pointIt = 0; pointIt < kPointCount; pointIt++)
			{
				double difference = heights[pointIt].height - fullHeights[pointIt].height;
				squares += difference * difference;
				most = std::max(most, std::abs(difference));
			}
			report.Info("world's sea of {} texels: its heights off 256's by {:.3f} m rms, {:.3f} m at most", size, std::sqrt(squares / kPointCount), most);
			if (size == 64)
			{
				auto displacements = sea.GetDisplacements();
				report.Info("world's sea of 64 texels' fingerprint: {:016x}", XXH3_64bits(displacements.data(), displacements.size_bytes()));
			}
		}
	}
	return report;
}

// world's sea against the gpu's (--ocean-dump <file>, a client's SPEEDO_OCEAN_DUMP: its last frame's cascades'
// displacements as its images took them, after the frame's time and waves): world's sea of as many texels at that time,
// each texel's displacement against the gpu's, per cascade, and how much of it the half floats' rounding alone makes; and
// the cascades within a tenth of their largest (see below)
Report CheckOceanDump(const std::filesystem::path& path, core::TaskExecutor& executor)
{
	Report report;
	constexpr size_t kTexelCount = size_t{SHADER_TYPES_OCEAN_SIZE} * SHADER_TYPES_OCEAN_SIZE;
	auto file = core::file::Map(path);
	if (!file)
	{
		report.Fail("couldn't map it: {}", file.error().message());
		return report;
	}
	if (file->size() != sizeof(gfx::ocean::OceanDump) + (SHADER_TYPES_OCEAN_CASCADE_COUNT * kTexelCount * 4 * sizeof(uint16_t)))
	{
		report.Fail("its size ({} bytes) isn't a dump's", file->size());
		return report;
	}
	gfx::ocean::OceanDump dump;
	std::memcpy(&dump, file->data(), sizeof(dump));
	auto waves = dump.waves;
	world::ocean::SetTime(waves, dump.time);
	if (waves.timeSteps != dump.waves.timeSteps || waves.timeRest != dump.waves.timeRest)
		report.Fail("its waves' time isn't its time's ({}: {} steps and {}, not {} and {})", dump.time, dump.waves.timeSteps, dump.waves.timeRest, waves.timeSteps, waves.timeRest);
	world::ocean::Sea sea(dump.waves, SHADER_TYPES_OCEAN_SIZE, executor);
	sea.Update(dump.time, executor);
	auto displacements = sea.GetDisplacements();
	std::vector<uint16_t> texels(SHADER_TYPES_OCEAN_CASCADE_COUNT * kTexelCount * 4);
	std::memcpy(texels.data(), file->data() + sizeof(dump), texels.size() * sizeof(uint16_t));
	for (uint32_t cascadeIt = 0; cascadeIt < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascadeIt++)
	{
		double squares = 0.0;
		double most = 0.0;
		double rounding = 0.0;
		double largest = 0.0;
		for (size_t texelIt = 0; texelIt < kTexelCount; texelIt++)
			for (uint32_t axisIt = 0; axisIt < 3; axisIt++)
			{
				size_t index = (cascadeIt * kTexelCount) + texelIt;
				float cpu = displacements[index][static_cast<glm::length_t>(axisIt)];
				double off = std::abs(static_cast<double>(glm::unpackHalf1x16(texels[(index * 4) + axisIt])) - cpu);
				squares += off * off;
				most = std::max(most, off);
				rounding = std::max(rounding, std::abs(static_cast<double>(glm::unpackHalf1x16(glm::packHalf1x16(cpu))) - cpu));
				largest = std::max(largest, static_cast<double>(std::abs(cpu)));
			}
		report.Info(
			"cascade {} ({:.0f} m): the gpu's texels off world's by {:.2e} m rms, {:.2e} m at most (of {:.3f} m; the half floats' rounding {:.2e} m at most)",
			cascadeIt, static_cast<double>(dump.waves.cascadeSizes[cascadeIt]), std::sqrt(squares / (3.0 * kTexelCount)), most, largest, rounding);
		// (a texel whose wave's whole frequency the gpu's relaxed math rounds to the next, OceanPhase's n, drifts from the cpu's by
		// the time over the sea's period: the finest cascade's, whose frequencies take the most of a float, are a few; past a
		// tenth of the cascade's largest, more than they make, it is the dump that is wrong)
		if (std::sqrt(squares / (3.0 * kTexelCount)) > 0.1 * largest)
			report.Fail("cascade {}: the gpu's texels are off world's by more than a tenth of its largest displacement", cascadeIt);
	}
	report.Info("at {:.3f} s ({} steps of the sea's)", dump.time, dump.waves.timeSteps);
	return report;
}

// world's air on the cpu (world/air.h): the client's default sky, fog and clouds, but the clouds covering half the sky
// (their images made for them, timed); straight up from the ground through the clouds, the air's, the fog's and the
// clouds' transmittance between nothing and all, less than without the clouds (the same medium, them off), and all of
// it along no way
Report CheckAir(core::TaskExecutor& executor)
{
	Report report;
	namespace environment = gfx::environment;
	AirMedium medium{};
	auto set = [](float* field, glm::vec4 value) { std::copy_n(glm::value_ptr(value), 4, field); };
	set(medium.sky, glm::vec4(environment::SkyAerosols(environment::kSkyDefaultVisibility), 0.0F, 0.0F, 0.0F));
	set(medium.fog.fog, glm::vec4(3.912F / environment::kFogDefaultVisibility, environment::kFogDefaultHeight * 1e-3F, 0.0F, 1.0F));
	set(medium.fog.fogBanks, glm::vec4(0.0F, 1.0F, 0.0F, 1.0F));
	set(medium.clouds.clouds, glm::vec4(0.5F, environment::kCloudDefaultBase, environment::kCloudDefaultThickness, 3.912F / (environment::kCloudDefaultVisibility * 1e-3F)));
	set(medium.clouds.cloudShape, glm::vec4(environment::kCloudDefaultFormation, environment::kCloudDefaultHeapSize, environment::kCloudDefaultHeapHeight, environment::kCloudDefaultIrregularity));
	set(medium.clouds.cloudDetail, glm::vec4(environment::kCloudDefaultBillows, environment::kCloudDefaultBillowSize, environment::kCloudDefaultDetail, environment::kCloudDefaultSoftness));
	auto start = std::chrono::steady_clock::now();
	world::air::Air air(medium, executor);
	report.Info("its clouds' images made in {:.2f} s", std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count());
	std::array segments{
		world::air::Air::Segment{.from = glm::vec3(0.0F), .to = glm::vec3(0.0F, 6000.0F, 0.0F)},
		world::air::Air::Segment{.from = glm::vec3(0.0F), .to = glm::vec3(0.0F)}};
	auto cloudy = air.TransmittancesAlong(segments, executor);
	medium.clouds.clouds[0] = 0.0F;
	air.SetMedium(medium, executor);
	auto clear = air.TransmittancesAlong(segments, executor);
	for (glm::length_t channelIt = 0; channelIt < 3; channelIt++)
	{
		if (!(cloudy[0][channelIt] >= 0.0F && cloudy[0][channelIt] < clear[0][channelIt] && clear[0][channelIt] <= 1.0F))
			report.Fail("up through the clouds, channel {}: {} let through, not between nothing and the clear sky's {}", channelIt, cloudy[0][channelIt], clear[0][channelIt]);
		if (cloudy[1][channelIt] != 1.0F)
			report.Fail("along no way, channel {}: {} let through, not all", channelIt, cloudy[1][channelIt]);
	}
	report.Info("up through the clouds {:.4f} let through (green), {:.4f} without them", cloudy[0].y, clear[0].y);
	return report;
}

// world's air against the gpu's (--air-dump <file>, a client's SPEEDO_AIR_DUMP: its last frame's medium and the
// transmittance it found along world's probes, see world/shaders/transmittance.h's AirProbe): world's air of that medium
// along the same segments, each probe's against the gpu's. its images hold what the gpu's do and are read as it reads
// them, but for the gpu's filter's fixed point weights and its relaxed math: past a tenth of all let through, it is the
// dump, or the images, that is wrong
Report CheckAirDump(const std::filesystem::path& path, core::TaskExecutor& executor)
{
	Report report;
	auto file = core::file::Map(path);
	if (!file)
	{
		report.Fail("couldn't map it: {}", file.error().message());
		return report;
	}
	if (file->size() != sizeof(AirDump))
	{
		report.Fail("its size ({} bytes) isn't a dump's ({})", file->size(), sizeof(AirDump));
		return report;
	}
	AirDump dump;
	std::memcpy(&dump, file->data(), sizeof(dump));
	world::air::Air air(dump.medium, executor);
	std::vector<world::air::Air::Segment> segments(SHADER_TYPES_AIR_PROBE_COUNT);
	for (size_t probeIt = 0; probeIt < SHADER_TYPES_AIR_PROBE_COUNT; probeIt++)
		segments[probeIt] = {.from = glm::make_vec3(dump.probes[probeIt * 3]), .to = glm::make_vec3(dump.probes[(probeIt * 3) + 1])};
	auto cpu = air.TransmittancesAlong(segments, executor);
	double most = 0.0;
	for (size_t probeIt = 0; probeIt < SHADER_TYPES_AIR_PROBE_COUNT; probeIt++)
	{
		auto gpu = glm::make_vec3(dump.probes[(probeIt * 3) + 2]);
		auto offs = glm::abs(glm::dvec3(gpu) - glm::dvec3(cpu[probeIt]));
		double off = std::max({offs.x, offs.y, offs.z});
		most = std::max(most, off);
		report.Info(
			"probe {} ({:.0f} m): the gpu's {:.5f} {:.5f} {:.5f}, world's {:.5f} {:.5f} {:.5f}, off by {:.2e}", probeIt,
			glm::distance(segments[probeIt].from, segments[probeIt].to), gpu.x, gpu.y, gpu.z, cpu[probeIt].x, cpu[probeIt].y, cpu[probeIt].z, off);
		if (!(off <= 0.1))
			report.Fail("probe {}: the gpu's transmittance is off world's by {:.3f}, more than a tenth", probeIt, off);
	}
	report.Info("off by {:.2e} at most; the clouds cover {:.2f}, the fog's banks {}", most, dump.medium.clouds.clouds[0], dump.medium.fog.fogBanks[0] > 0.0F ? "on" : "off");
	return report;
}

// world's rigid bodies alone (world/physics.h, Jolt): a box of half the water's density, let go partly under still water,
// floating half under (its middle at the water's level) once it has settled; a ball dropped onto a box standing on a
// floor, resting on it; and that drop run again, the same to the bit (and its fingerprint, which every platform's is to match);
// each of the extension's shapes made by world, resting where it should; and the materials' combining
Report CheckPhysics(core::TaskExecutor& executor)
{
	using namespace world::physics;
	using asset::physics::Motion;
	Report report;
	constexpr float kStepSeconds = 1.0F / 60.0F;
	constexpr float kStillSpeed = 0.01F; // m/s
	auto calm = [](std::span<const glm::vec2> /*points*/, std::span<float> heights) { std::ranges::fill(heights, 0.0F); };
	// a body of one collider, and one added (none: a failure)
	auto body = [](asset::physics::Shape shape, glm::vec3 position, std::optional<Motion> motion = Motion{})
	{ return asset::physics::Body{.position = position, .motion = motion, .colliders = {{.shape = std::move(shape)}}}; };
	auto added = [&report](std::expected<BodyId, std::string> result)
	{
		if (!result)
			report.Fail("a body isn't added: {}", result.error());
		return result.value_or(BodyId{});
	};
	{
		// (where it floats is the middle of its last swings, over the last 5 s of 10; by then its heave's damping has all but
		// stopped them, within a centimeter)
		Simulation simulation(1, executor);
		// (a cubic meter of half the water's density)
		BodyId box = added(simulation.Add(
			body(asset::physics::Box{}, glm::vec3(0.0F, 0.3F, 0.0F), Motion{.mass = 0.5F * kWaterDensity}), {}, true));
		constexpr uint32_t kStepCount = 600;
		float lowest = std::numeric_limits<float>::max();
		float highest = std::numeric_limits<float>::lowest();
		for (uint32_t stepIt = 0; stepIt < kStepCount; stepIt++)
		{
			simulation.Step(kStepSeconds, calm);
			if (stepIt >= kStepCount / 2)
			{
				float height = simulation.Get(box).position.y;
				lowest = std::min(lowest, height);
				highest = std::max(highest, height);
			}
		}
		float middle = 0.5F * (lowest + highest);
		report.Info(
			"a box of half the water's density, its last 5 s of 10: its middle {:.4f} m from the water's level, {:.4f} m either way of it",
			middle, 0.5F * (highest - lowest));
		if (std::abs(middle) > 0.005F)
			report.Fail("a box of half the water's density doesn't float half under: its middle {:.4f} m from the water's level", middle);
		if (0.5F * (highest - lowest) > 0.01F)
			report.Fail("a box of half the water's density is still bobbing {:.4f} m either way after 5 s", 0.5F * (highest - lowest));
	}
	auto drop = [&executor, &calm, &body, &added](std::array<BodyState, 2>& states)
	{
		Simulation simulation(3, executor);
		(void)added(simulation.Add(body(asset::physics::Box{.size = glm::vec3(10.0F, 1.0F, 10.0F)}, glm::vec3(0.0F, -0.5F, 0.0F), std::nullopt)));
		BodyId lower = added(simulation.Add(body(asset::physics::Box{}, glm::vec3(0.0F, 0.5F, 0.0F))));
		BodyId upper = added(simulation.Add(body(asset::physics::Sphere{}, glm::vec3(0.1F, 3.0F, 0.0F))));
		constexpr uint32_t kStepCount = 240;
		auto start = std::chrono::steady_clock::now();
		for (uint32_t stepIt = 0; stepIt < kStepCount; stepIt++)
			simulation.Step(kStepSeconds, calm);
		states = {simulation.Get(lower), simulation.Get(upper)};
		return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count() / kStepCount;
	};
	std::array<BodyState, 2> first{};
	std::array<BodyState, 2> second{};
	double stepMilliseconds = drop(first);
	(void)drop(second);
	report.Info(
		"a ball dropped onto a box after 4 s: the box's middle at {:.4f} m, the ball's at {:.4f} m, {:.4f} m/s; {:.3f} ms a step",
		first[0].position.y, first[1].position.y, glm::length(first[1].velocity), stepMilliseconds);
	if (std::abs(first[0].position.y - 0.5F) > 0.05F || std::abs(first[1].position.y - 1.5F) > 0.05F || glm::length(first[1].velocity) > kStillSpeed)
		report.Fail("a ball dropped onto a box isn't resting on it (its middle at {:.4f} m, the box's at {:.4f} m)", first[1].position.y, first[0].position.y);
	if (std::memcmp(first.data(), second.data(), sizeof(first)) != 0)
		report.Fail("a ball dropped onto a box came to rest elsewhere the second time");
	report.Info("its fingerprint: {:016x}", XXH3_64bits(first.data(), sizeof(first)));

	// each of the extension's shapes, as world makes it, dropped from 5 cm above where it would rest on a floor: an unbounded
	// plane, a mesh's triangles 1 m up and a one sided plane 2 m up; and a kinematic ball moving, a ball with no gravity, and
	// a dynamic body's unbounded plane, which it can't have
	{
		using namespace asset::physics;
		constexpr float kFall = 0.05F;
		constexpr glm::quat kOnItsSide(0.70710677F, 0.0F, 0.0F, 0.70710677F); // a quarter turn about z
		Simulation simulation(12, executor);
		(void)added(simulation.Add(body(Plane{}, glm::vec3(0.0F), std::nullopt)));
		Body triangles{.position = glm::vec3(20.0F, 1.0F, 0.0F)};
		triangles.colliders.push_back({
			.shape = Triangles{
				.positions = {{-2.0F, 0.0F, -2.0F}, {2.0F, 0.0F, -2.0F}, {2.0F, 0.0F, 2.0F}, {-2.0F, 0.0F, 2.0F}},
				.indices = {0, 2, 1, 0, 3, 2},
			},
		});
		(void)added(simulation.Add(triangles));
		(void)added(simulation.Add(body(Plane{.sizeX = 4.0F, .sizeZ = 4.0F}, glm::vec3(30.0F, 2.0F, 0.0F), std::nullopt)));
		// each with where its middle rests
		std::vector<std::pair<std::string_view, BodyId>> dropped;
		std::vector<float> rests;
		auto dropOne = [&](std::string_view name, Body&& one, float rest)
		{
			one.position.y = rest + kFall;
			dropped.emplace_back(name, added(simulation.Add(one)));
			rests.push_back(rest);
		};
		Body ball = body(Sphere{}, glm::vec3(0.0F));
		ball.colliders[0].scale = glm::vec3(2.0F);
		dropOne("a ball scaled 2", std::move(ball), 1.0F);
		Body capsule = body(Capsule{.height = 1.0F}, glm::vec3(3.0F, 0.0F, 0.0F));
		capsule.colliders[0].rotation = kOnItsSide;
		dropOne("a capsule on its side", std::move(capsule), 0.25F);
		dropOne("a cylinder", body(Cylinder{.height = 1.0F}, glm::vec3(6.0F, 0.0F, 0.0F)), 0.5F);
		// (two materials, the contacts' combining each collider's)
		Body pair = body(Box{}, glm::vec3(9.0F, 0.0F, 0.0F));
		pair.colliders.push_back({.shape = Box{}, .position = glm::vec3(0.5F, 0.0F, 0.0F), .material = 1});
		pair.colliders[0].position = glm::vec3(-0.5F, 0.0F, 0.0F);
		pair.colliders[0].material = 0;
		std::array<Material, 2> materials{Material{.frictionCombine = Combine::kMinimum}, Material{.restitution = 0.5F}};
		pair.position.y = 0.5F + kFall;
		dropped.emplace_back("two boxes side by side", added(simulation.Add(pair, materials)));
		rests.push_back(0.5F);
		Triangles hull{.convexHull = true};
		for (uint32_t corner = 0; corner < 8; corner++)
			hull.positions.emplace_back((corner & 1U) != 0 ? 0.5F : -0.5F, (corner & 2U) != 0 ? 0.5F : -0.5F, (corner & 4U) != 0 ? 0.5F : -0.5F);
		dropOne("a cube's convex hull", body(std::move(hull), glm::vec3(12.0F, 0.0F, 0.0F)), 0.5F);
		dropOne("a box on the triangles", body(Box{}, glm::vec3(20.0F, 0.0F, 0.0F)), 1.5F);
		dropOne("a ball on the plane", body(Sphere{}, glm::vec3(30.0F, 0.0F, 0.0F)), 2.5F);
		BodyId moving = added(simulation.Add(body(Sphere{}, glm::vec3(40.0F, 1.0F, 0.0F), Motion{.kinematic = true, .linearVelocity = {1.0F, 0.0F, 0.0F}})));
		BodyId weightless = added(simulation.Add(body(Sphere{}, glm::vec3(50.0F, 3.0F, 0.0F), Motion{.gravityFactor = 0.0F})));
		if (simulation.Add(body(Plane{}, glm::vec3(60.0F, 0.0F, 0.0F))))
			report.Fail("a dynamic body's unbounded plane is added");

		constexpr uint32_t kStepCount = 120;
		for (uint32_t stepIt = 0; stepIt < kStepCount; stepIt++)
			simulation.Step(kStepSeconds, calm);
		constexpr float kRestError = 0.02F; // m
		std::string heights;
		for (size_t droppedIt = 0; droppedIt < dropped.size(); droppedIt++)
		{
			BodyState state = simulation.Get(dropped[droppedIt].second);
			float error = state.position.y - rests[droppedIt];
			heights += std::format("{}{} {:+.4f} m ({:.4f} m/s)", droppedIt > 0 ? ", " : "", dropped[droppedIt].first, error, glm::length(state.velocity));
			if (std::abs(error) > kRestError || glm::length(state.velocity) > kStillSpeed)
				report.Fail("{} isn't resting: its middle {:.4f} m from where it would, {:.4f} m/s", dropped[droppedIt].first, error, glm::length(state.velocity));
		}
		float seconds = kStepCount * kStepSeconds;
		BodyState kinematic = simulation.Get(moving);
		if (std::abs(kinematic.position.x - (40.0F + seconds)) > 1e-3F || kinematic.position.y != 1.0F)
			report.Fail("a kinematic ball moving at 1 m/s for {} s is at ({:.4f} {:.4f})", seconds, kinematic.position.x, kinematic.position.y);
		if (simulation.Get(weightless).position.y != 3.0F)
			report.Fail("a ball with no gravity fell to {:.4f} m", simulation.Get(weightless).position.y);
		report.Info("shapes dropped 5 cm, after {} s above where they'd rest: {}", seconds, heights);
	}
	// joints (Simulation::Join): a ball on a line of 2 m from a point in the world, 1 m from it, after 3 s hanging at the
	// line's length below the point; two balls a joint joins, half inside each other and weightless, left so for a second
	// (they don't collide), and pushed apart where the joint says they collide; a joint of an angular limit refused
	{
		using asset::physics::Joint;
		using asset::physics::JointLimit;
		constexpr uint8_t kAllAxes = 7;
		Joint line{.position = glm::vec3(0.0F, 10.0F, 0.0F), .connectedBody = 0, .limits = {JointLimit{.linearAxes = kAllAxes, .max = 2.0F}}};
		Simulation hanging(1, executor);
		BodyId ball = added(hanging.Add(body(asset::physics::Sphere{.radius = 0.25F}, glm::vec3(1.0F, 10.0F, 0.0F))));
		if (auto joined = hanging.Join(line, std::nullopt, ball); !joined)
			report.Fail("a line from the world isn't joined: {}", joined.error());
		constexpr uint32_t kHangStepCount = 180;
		for (uint32_t stepIt = 0; stepIt < kHangStepCount; stepIt++)
			hanging.Step(kStepSeconds, calm);
		glm::vec3 place = hanging.Get(ball).position;
		float length = glm::length(place - line.position);
		report.Info("a ball on a line of 2 m after 3 s: {:.4f} m from where it hangs, {:.4f} m under it", length, line.position.y - place.y);
		if (length < 1.95F || length > 2.01F || place.y > 9.0F)
			report.Fail("a ball on a line of 2 m isn't hanging on it: {:.4f} m from its point, at {:.4f} m", length, place.y);
		auto overlapping = [&](bool collide)
		{
			Simulation simulation(2, executor);
			Motion weightless{.gravityFactor = 0.0F};
			BodyId first = added(simulation.Add(body(asset::physics::Sphere{.radius = 0.25F}, glm::vec3(0.0F, 5.0F, 0.0F), weightless)));
			BodyId second = added(simulation.Add(body(asset::physics::Sphere{.radius = 0.25F}, glm::vec3(0.25F, 5.0F, 0.0F), weightless)));
			Joint loose{.body = 0, .connectedBody = 1, .limits = {JointLimit{.linearAxes = kAllAxes, .max = 10.0F}}, .collide = collide};
			if (auto joined = simulation.Join(loose, first, second); !joined)
				report.Fail("two bodies aren't joined: {}", joined.error());
			constexpr uint32_t kStepCount = 60;
			for (uint32_t stepIt = 0; stepIt < kStepCount; stepIt++)
				simulation.Step(kStepSeconds, calm);
			return glm::length(simulation.Get(second).position - simulation.Get(first).position);
		};
		float apart = overlapping(false);
		float colliding = overlapping(true);
		if (std::abs(apart - 0.25F) > 1e-4F)
			report.Fail("two joined balls collided: {:.4f} m apart after 1 s, from 0.25", apart);
		report.Info("two balls joined, half inside each other: {:.4f} m apart after 1 s, {:.4f} where their joint says they collide", apart, colliding);
		// (pushed apart from 0.25 m to their radii's 0.5, less the 2 cm Jolt lets touching bodies sink into each other)
		if (colliding < 0.45F)
			report.Fail("two joined balls whose joint says they collide didn't: {:.4f} m apart after 1 s", colliding);
		Simulation turning(1, executor);
		BodyId turned = added(turning.Add(body(asset::physics::Sphere{}, glm::vec3(0.0F))));
		Joint hinge{.connectedBody = 0, .limits = {JointLimit{.angularAxes = 1, .min = 0.0F, .max = 1.0F}}};
		if (turning.Join(hinge, std::nullopt, turned))
			report.Fail("a joint of an angular limit is joined, which isn't simulated yet");
	}
	// world's bodies stepped by number (world/bodies.h, what the server is to run): a box of half the water's density on
	// world's default sea for 2 s, riding it (its middle within half its height of the water under it), its snapshots the
	// last two steps', the same to the bit stepped again; the time jumping ahead, at rest again; and a box in centimeters
	// dropped onto the frame's floor, without the sea, resting in centimeters where it would in meters; a ball in centimeters on a
	// line of 200 cm from a point in the world, hanging on it after 2 s
	{
		using asset::physics::Box;
		constexpr double kTime = world::ocean::kDefaultTime;
		auto waves = world::ocean::WavesOf({});
		asset::physics::Bodies floating{.bodies = {body(Box{}, glm::vec3(0.0F, 0.2F, 0.0F), Motion{.mass = 0.5F * kWaterDensity})}};
		// (2 s, a tenth at a time, as frames step them: kCatchUpSeconds at once would be a jump)
		auto stepTwoSeconds = [&kTime](world::Bodies& bodies)
		{
			constexpr uint32_t kTenthCount = 20;
			for (uint32_t tenth = 1; tenth <= kTenthCount; tenth++)
				bodies.StepTo(kTime + (0.1 * tenth));
		};
		auto ride = [&]()
		{
			world::Bodies bodies(floating, {}, waves, kTime, executor);
			stepTwoSeconds(bodies);
			return std::pair(bodies.GetBeforeLast(), bodies.GetLast());
		};
		auto [beforeLast, last] = ride();
		auto [againBeforeLast, again] = ride();
		auto first = static_cast<uint64_t>(kTime / world::Bodies::kStepSeconds);
		auto steps = static_cast<uint64_t>((kTime + 2.0) / world::Bodies::kStepSeconds);
		if (last.step != steps || beforeLast.step != steps - 1)
			report.Fail("the bodies' snapshots are steps {} and {}, not {} and {}", beforeLast.step, last.step, steps - 1, steps);
		world::ocean::Sea sea(waves, world::Bodies::kSeaTexelCount, executor);
		sea.Update(static_cast<double>(last.step) * world::Bodies::kStepSeconds, executor);
		glm::vec3 place = last.bodies[0].position;
		std::array points{glm::vec2(place.x, place.z)};
		float water = sea.HeightsAt(points, world::Bodies::kHeightStepCount, executor)[0].height;
		report.Info("a box of half the water's density on the default sea, after {} steps: its middle {:+.3f} m from the water under it", steps - first, place.y - water);
		if (std::abs(place.y - water) > 0.5F)
			report.Fail("a box of half the water's density on the default sea is {:+.3f} m from the water under it", place.y - water);
		if (std::memcmp(last.bodies.data(), again.bodies.data(), sizeof(BodyState)) != 0)
			report.Fail("the bodies stepped again aren't where they were");
		world::Bodies jumping(floating, {}, waves, kTime, executor);
		jumping.StepTo(kTime + 0.5);
		jumping.StepTo(kTime + 0.5 + 2.0 * world::Bodies::kCatchUpSeconds);
		if (jumping.GetLast().bodies[0].position != glm::vec3(0.0F, 0.2F, 0.0F) || jumping.GetLast().step != jumping.GetBeforeLast().step)
			report.Fail("the bodies stepped past a jump in time aren't at rest again");
		// (the frame's floor at 20 cm, a box of 100 cm dropped from 5 cm over it)
		asset::physics::Bodies centimeters{.bodies = {body(Box{.size = glm::vec3(100.0F)}, glm::vec3(0.0F, 75.0F, 0.0F))}};
		world::Bodies dropped(centimeters, {.metersPerUnit = 0.01F, .floor = 20.0F}, std::nullopt, kTime, executor);
		stepTwoSeconds(dropped);
		float rest = dropped.GetLast().bodies[0].position.y;
		if (!dropped.GetErrors().empty() || std::abs(rest - 70.0F) > 0.01F || glm::length(dropped.GetLast().bodies[0].velocity) > kStillSpeed)
			report.Fail("a box of 100 cm dropped onto a floor at 20 cm rests at {:.4f} cm, not 70", rest);
		constexpr uint8_t kAllLinearAxes = 7; // x, y and z
		// (the line from the world at 1000 cm high to the ball's middle, 100 cm aside)
		asset::physics::Bodies hung{
			.bodies = {body(asset::physics::Sphere{.radius = 25.0F}, glm::vec3(100.0F, 1000.0F, 0.0F))},
			.joints = {
				asset::physics::Joint{
					.position = glm::vec3(0.0F, 1000.0F, 0.0F),
					.connectedBody = 0,
					.limits = {asset::physics::JointLimit{.linearAxes = kAllLinearAxes, .max = 200.0F}},
				},
			},
		};
		world::Bodies hanging(hung, {.metersPerUnit = 0.01F}, std::nullopt, kTime, executor);
		stepTwoSeconds(hanging);
		float line = glm::length(hanging.GetLast().bodies[0].position - glm::vec3(0.0F, 1000.0F, 0.0F));
		report.Info("a ball in centimeters on a line of 200 cm after 2 s: {:.2f} cm from where it hangs", line);
		if (!hanging.GetErrors().empty() || std::abs(line - 200.0F) > 1.0F)
			report.Fail("a ball in centimeters on a line of 200 cm isn't hanging on it: {:.2f} cm from its point", line);
	}
	// the extension's combining's precedence: average, minimum, maximum, multiply; neither asking, the average
	{
		using asset::physics::Combine;
		using asset::physics::Combined;
		// (values a float holds exactly, and their products)
		if (Combined(0.25F, Combine::kMultiply, 0.75F, Combine::kAverage) != 0.5F ||
			Combined(0.25F, Combine::kMaximum, 0.75F, Combine::kMinimum) != 0.25F ||
			Combined(0.25F, Combine::kMultiply, 0.75F, Combine::kMaximum) != 0.75F ||
			Combined(0.25F, std::nullopt, 0.75F, Combine::kMultiply) != 0.1875F || Combined(0.25F, std::nullopt, 0.75F, std::nullopt) != 0.5F)
			report.Fail("materials' values aren't combined by the extension's precedence");
	}
	return report;
}

// the glTF importer's physics (KHR_physics_rigid_bodies with KHR_implicit_shapes), on a file made up for it: a moving body,
// scaled 2, with a box on a child node and a mesh collider's convex hull; a sphere and a capsule standing still, the
// capsule's node mirroring (its size the absolute of its scale) and joined to the moving body by a line of 2 m (its frame
// the world's: no motion above it; its drive isn't read, a warning); a sphere scaled to nothing, turned off (no body); a
// material
Report CheckPhysicsImport()
{
	Report report;
	// a triangle's positions, (0 0 0), (1 0 0) and (0 0 1)
	constexpr std::string_view kGltf = R"({"asset": {"version": "2.0"},
"extensionsUsed": ["KHR_physics_rigid_bodies", "KHR_implicit_shapes"],
"extensions": {
	"KHR_implicit_shapes": {"shapes": [{"type": "box", "box": {"size": [1, 2, 3]}}, {"type": "sphere", "sphere": {"radius": 0.25}},
		{"type": "capsule", "capsule": {"height": 1}}]},
	"KHR_physics_rigid_bodies": {"physicsMaterials": [{"staticFriction": 0.9, "dynamicFriction": 0.8, "restitution": 0.5,
		"frictionCombine": "minimum"}],
		"physicsJoints": [{"limits": [{"linearAxes": [0, 1, 2], "max": 2}],
			"drives": [{"type": "linear", "mode": "force", "axis": 0, "velocityTarget": 1, "damping": 1}]}]}},
"buffers": [{"byteLength": 36, "uri": "data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAAAAAAIA/"}],
"bufferViews": [{"buffer": 0, "byteLength": 36}],
"accessors": [{"bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3", "min": [0, 0, 0], "max": [1, 0, 1]}],
"meshes": [{"primitives": [{"attributes": {"POSITION": 0}}]}],
"scene": 0, "scenes": [{"nodes": [0, 3, 4, 5]}],
"nodes": [
	{"name": "body", "translation": [0, 2, 0], "scale": [2, 2, 2], "children": [1, 2],
		"extensions": {"KHR_physics_rigid_bodies": {"motion": {"mass": 3, "linearVelocity": [1, 0, 0]}}}},
	{"name": "box", "translation": [0, 0, 1],
		"extensions": {"KHR_physics_rigid_bodies": {"collider": {"geometry": {"shape": 0}, "physicsMaterial": 0}}}},
	{"name": "hull", "mesh": 0,
		"extensions": {"KHR_physics_rigid_bodies": {"collider": {"geometry": {"node": 2, "convexHull": true}}}}},
	{"name": "ball", "translation": [5, 0, 0], "extensions": {"KHR_physics_rigid_bodies": {"collider": {"geometry": {"shape": 1}}}}},
	{"name": "post", "scale": [1, -2, 3],
		"extensions": {"KHR_physics_rigid_bodies": {"collider": {"geometry": {"shape": 2}}, "joint": {"connectedNode": 0, "joint": 0}}}},
	{"name": "off", "scale": [0, 0, 0], "extensions": {"KHR_physics_rigid_bodies": {"collider": {"geometry": {"shape": 1}}}}}]})";
	auto directory = std::filesystem::temp_directory_path() / "assettest";
	std::error_code error;
	std::filesystem::create_directories(directory, error);
	auto path = directory / "physics.gltf";
	if (auto written = core::file::Write(path, std::as_bytes(std::span(kGltf))); !written)
	{
		report.Fail("can't write {}: {}", path.string(), written.error().message());
		return report;
	}
	auto mesh = asset::mesh::Import(path);
	std::filesystem::remove(path, error);
	if (!mesh)
	{
		report.Fail("{}", mesh.error());
		return report;
	}

	auto near = [](const glm::vec3& value, const glm::vec3& expected)
	{ return glm::all(glm::lessThan(glm::abs(value - expected), glm::vec3(1e-6F))); };
	const auto& bodies = mesh->physics.bodies;
	if (bodies.size() != 3)
	{
		report.Fail("{} bodies, not 3", bodies.size());
		return report;
	}
	const auto& moving = bodies[0];
	if (moving.node != 0 || !moving.motion || moving.motion->mass != 3.0F || !near(moving.motion->linearVelocity, {2, 0, 0}) ||
		!near(moving.position, {0, 2, 0}) || moving.colliders.size() != 2)
	{
		report.Fail("the moving body isn't node 0's at (0 2 0) of 3 kg moving at 2 m/s along x (its node scaled 2) with two colliders");
	}
	else
	{
		const auto& box = moving.colliders[0];
		const auto* boxShape = std::get_if<asset::physics::Box>(&box.shape);
		if (boxShape == nullptr || !near(boxShape->size, {1, 2, 3}) || !near(box.position, {0, 0, 2}) || !near(box.scale, {2, 2, 2}) ||
			box.material != 0)
			report.Fail("its box isn't of size (1 2 3) at (0 0 2) in it, scaled 2, of material 0");
		const auto* hull = std::get_if<asset::physics::Triangles>(&moving.colliders[1].shape);
		if (hull == nullptr || !hull->convexHull || hull->positions.size() != 3 || hull->indices.size() != 3 ||
			!near(hull->positions[1], {2, 0, 0}) || !near(hull->positions[2], {0, 0, 2}))
			report.Fail("its hull isn't the convex hull of the triangle scaled 2");
	}
	const auto* sphere = bodies[1].colliders.empty() ? nullptr : std::get_if<asset::physics::Sphere>(&bodies[1].colliders[0].shape);
	if (bodies[1].motion || sphere == nullptr || sphere->radius != 0.25F || !near(bodies[1].position, {5, 0, 0}))
		report.Fail("the ball isn't a still sphere of radius 0.25 at (5 0 0)");
	const auto* capsule = bodies[2].colliders.empty() ? nullptr : std::get_if<asset::physics::Capsule>(&bodies[2].colliders[0].shape);
	if (bodies[2].motion || capsule == nullptr || capsule->height != 1.0F || capsule->radiusTop != 0.25F ||
		!near(bodies[2].colliders[0].scale, {1, 2, 3}))
		report.Fail("the post isn't a still capsule of height 1, radii 0.25, scaled (1 2 3)");
	const auto& materials = mesh->physics.materials;
	if (materials.size() != 1 || materials[0].staticFriction != 0.9F || materials[0].dynamicFriction != 0.8F ||
		materials[0].restitution != 0.5F || materials[0].frictionCombine != asset::physics::Combine::kMinimum ||
		materials[0].restitutionCombine)
		report.Fail("the material isn't the file's");
	// the moving body's mesh follows its node, as an animated node's does
	if (mesh->animation.instanceLinks.size() != 1 || mesh->animation.instanceLinks[0].node != 2 || mesh->animation.nodes.size() != 6)
		report.Fail("the moving body's mesh isn't linked to its node");
	// and goes where its body is put: its node placed, scaled as it was, its child under it
	else
	{
		std::array placed{asset::ScenePlacement{.node = 0, .position = glm::vec3(1.0F, 2.0F, 3.0F), .scale = moving.scale}};
		auto worlds = asset::EvaluateNodes(mesh->animation, {}, {}, 1.0F, placed);
		if (!near(moving.scale, {2, 2, 2}) || !near(glm::vec3(worlds[2][3]), {1, 2, 3}) || std::abs(glm::length(glm::vec3(worlds[2][0])) - 2.0F) > 1e-6F)
			report.Fail("the moving body's mesh isn't where its body is put, its node's scale 2 kept");
	}
	// the joint: from the post, in the world (no motion above it), to the moving body's origin, a line of 2 m
	const auto& joints = mesh->physics.joints;
	constexpr uint8_t kAllAxes = 7;
	if (joints.size() != 1 || joints[0].node != 4 || joints[0].body != asset::physics::Joint::kWorld || joints[0].connectedBody != 0 ||
		!near(joints[0].position, {0, 0, 0}) || !near(joints[0].connectedPosition, {0, 0, 0}) || joints[0].limits.size() != 1 ||
		joints[0].limits[0].linearAxes != kAllAxes || joints[0].limits[0].max != 2.0F || joints[0].limits[0].min || joints[0].collide)
		report.Fail("the joint isn't the post's in the world to the moving body's origin, a line of 2 m");
	if (!std::ranges::any_of(mesh->stats.warnings, [](const std::string& warning) { return warning.contains("drives aren't read"); }))
		report.Fail("no warning of the joint's drive, which isn't read");
	// the model cache's round trip: read back, they write the same bytes
	std::vector<std::byte> bytes;
	std::vector<std::byte> again;
	asset::physics::Bodies read;
	if (zpp::bits::failure(zpp::bits::out(bytes)(mesh->physics)) || zpp::bits::failure(zpp::bits::in(bytes)(read)) ||
		zpp::bits::failure(zpp::bits::out(again)(read)) || bytes != again)
		report.Fail("the bodies don't come back from the cache as they went in");
	report.Info("3 bodies, 4 colliders, a material, a joint, the moving body's mesh on its node and where its body is put; {} bytes in the cache", bytes.size());
	return report;
}

Report CheckSky(core::TaskExecutor& executor)
{
	using namespace gfx::environment;

	auto luminance = [](const glm::dvec3& rgb) { return glm::dot(rgb, glm::dvec3(0.2126, 0.7152, 0.0722)); };
	auto sunAt = [](float timeOfDay) { return SunDirection(kSkyDefaultLatitude, kSkyDefaultDayOfYear, timeOfDay); };
	auto draw = [&executor](const glm::vec3& sun)
	{
		std::vector<std::byte> data;
		environmentkernels::Sky sky;
		(void)environmentkernels::Prefilter({.skySun = sun}, data, executor, &sky);
		return sky;
	};
	// the irradiance a panorama gives a surface facing up, by solid angle
	auto irradianceUp = [](const Panorama& panorama)
	{
		glm::dvec3 sum(0.0);
		for (uint32_t y = 0; y < panorama.height / 2; y++)
		{
			double theta = (y + 0.5) / panorama.height * std::numbers::pi;
			double solidAngle = (2.0 * std::numbers::pi / panorama.width) * (std::numbers::pi / panorama.height) * core::Sin(theta);
			for (uint32_t x = 0; x < panorama.width; x++)
				sum += glm::dvec3(glm::make_vec3(&panorama.rgb[(static_cast<size_t>(y) * panorama.width + x) * 3])) * (core::Cos(theta) * solidAngle);
		}
		return sum;
	};

	auto sun = sunAt(kSkyReferenceTimeOfDay);
	auto sky = draw(sun);
	auto panorama = sky.panorama;
	auto skySun = SkySun(sun);
	AddSun(panorama, skySun);
	auto report = CheckEnvironment(executor, panorama, sun, skySun);
	report.Info(
		"sun ({:.3f}, {:.3f}, {:.3f}), {:.1f} degrees up, irradiance ({:.3f}, {:.3f}, {:.3f})",
		sun.x, sun.y, sun.z, glm::degrees(core::Asin(sun.y)), skySun.irradiance.x, skySun.irradiance.y, skySun.irradiance.z);

	// the transmittance table where the sun's light is looked up (from the eye's altitude), against the cpu's: as sky.h's
	// SkyTransmittanceUv, bilinear
	auto tableAt = [&sky](double mu)
	{
		double bottom = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
		double top = SHADER_TYPES_ATMOSPHERE_TOP_RADIUS;
		double r = bottom + SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE;
		double h = std::sqrt((top * top) - (bottom * bottom));
		double rho = std::sqrt((r * r) - (bottom * bottom));
		double d = (-r * mu) + std::sqrt((r * r * ((mu * mu) - 1.0)) + (top * top));
		double xMu = (d - (top - r)) / (rho + h - (top - r));
		double xR = rho / h;
		auto width = static_cast<double>(sky.transmittanceWidth);
		auto height = static_cast<double>(sky.transmittanceHeight);
		double x = std::clamp(xMu, 0.0, 1.0) * (width - 1.0);
		double y = std::clamp(xR, 0.0, 1.0) * (height - 1.0);
		auto x0 = std::min(static_cast<uint32_t>(x), sky.transmittanceWidth - 2);
		auto y0 = std::min(static_cast<uint32_t>(y), sky.transmittanceHeight - 2);
		auto texel = [&sky](uint32_t tx, uint32_t ty) { return glm::dvec3(sky.transmittance[(static_cast<size_t>(ty) * sky.transmittanceWidth) + tx]); };
		double fx = x - x0;
		double fy = y - y0;
		return glm::mix(glm::mix(texel(x0, y0), texel(x0 + 1, y0), fx), glm::mix(texel(x0, y0 + 1), texel(x0 + 1, y0 + 1), fx), fy);
	};
	for (double elevation : {90.0, 30.0, 10.0, 3.0})
	{
		double mu = core::Sin(glm::radians(elevation));
		auto cpu = glm::dvec3(SunTransmittance(glm::vec3(static_cast<float>(std::sqrt(1.0 - (mu * mu))), static_cast<float>(mu), 0.0F)));
		auto table = tableAt(mu);
		double error = 0.0;
		for (int c = 0; c < 3; c++)
			error = std::max(error, std::abs(table[c] / std::max(cpu[c], 1e-6) - 1.0));
		report.Info("transmittance at {} degrees: ({:.4f}, {:.4f}, {:.4f}), the table's ({:.4f}, {:.4f}, {:.4f})", elevation, cpu.x, cpu.y, cpu.z, table.x, table.y, table.z);
		if (error > 0.05)
			report.Fail("the transmittance table is {:.1f}% off the sun's at {} degrees up", error * 100.0, elevation);
		else if (error > 0.02)
			report.Warn("the transmittance table is {:.1f}% off the sun's at {} degrees up", error * 100.0, elevation);
	}

	// noon: the zenith blue, and the sky's share of a horizontal surface's light a clear sky's (8%: Hillaire's atmosphere has
	// almost no aerosols, a very clear day's; hazier ones give 10 to 30%)
	auto noonSun = sunAt(12.0F);
	auto noon = draw(noonSun);
	glm::dvec3 zenith(0.0);
	for (uint32_t x = 0; x < noon.panorama.width; x++)
		zenith += glm::dvec3(glm::make_vec3(&noon.panorama.rgb[static_cast<size_t>(x) * 3]));
	report.Info("zenith at noon ({:.4f}, {:.4f}, {:.4f})", zenith.x / noon.panorama.width, zenith.y / noon.panorama.width, zenith.z / noon.panorama.width);
	if (!(zenith.z > zenith.y && zenith.y > zenith.x))
		report.Fail("the zenith at noon isn't blue");
	// the horizon (the panorama's middle row): the sky's last row above it and the ground's first below, each its mean (the
	// ground, albedo SHADER_TYPES_ATMOSPHERE_GROUND_ALBEDO lit by the sun, is a shade darker and warmer than the sky's horizon:
	// a line, as a plain's horizon is from eye height)
	auto rowMean = [&noon](uint32_t row)
	{
		glm::dvec3 mean(0.0);
		for (uint32_t x = 0; x < noon.panorama.width; x++)
			mean += glm::dvec3(glm::make_vec3(&noon.panorama.rgb[(static_cast<size_t>(row) * noon.panorama.width + x) * 3]));
		return mean / static_cast<double>(noon.panorama.width);
	};
	auto skyHorizon = rowMean(noon.panorama.height / 2 - 1);
	auto groundHorizon = rowMean(noon.panorama.height / 2);
	report.Info(
		"noon's horizon: the sky ({:.4f}, {:.4f}, {:.4f}), the ground ({:.4f}, {:.4f}, {:.4f})", skyHorizon.x, skyHorizon.y, skyHorizon.z, groundHorizon.x,
		groundHorizon.y, groundHorizon.z);
	auto skyLight = luminance(irradianceUp(noon.panorama));
	auto sunLight = luminance(glm::dvec3(SkySun(noonSun).irradiance)) * noonSun.y;
	auto share = skyLight / (skyLight + sunLight);
	report.Info("noon: the sky gives {:.3f} of a horizontal surface's {:.3f}, {:.1f}%", skyLight, skyLight + sunLight, share * 100.0);
	if (share < 0.05 || share > 0.4)
		report.Fail("the sky gives {:.1f}% of the light at noon, where a clear sky gives 5 to 30%", share * 100.0);

	// the sun near the horizon (3 degrees up): red
	float sunsetTime = 12.0F;
	while (sunsetTime < 24.0F && sunAt(sunsetTime).y > core::Sin(glm::radians(3.0F)))
		sunsetTime += 1.0F / 60.0F;
	auto evening = SkySun(sunAt(sunsetTime)).irradiance;
	report.Info("the sun at {:.2f} h, 3 degrees up: ({:.4f}, {:.4f}, {:.4f})", sunsetTime, evening.x, evening.y, evening.z);
	if (!(evening.x > evening.y && evening.y > evening.z))
		report.Fail("the sun 3 degrees up isn't red");

	// midnight (the sun 18 degrees down in June at Paris): dark, by a thousandth of noon at least, and no sun
	auto midnightSun = sunAt(0.0F);
	auto midnight = draw(midnightSun);
	auto night = luminance(MeanRadiance(midnight.panorama));
	auto day = luminance(MeanRadiance(noon.panorama));
	report.Info("midnight: the sun {:.1f} degrees up, the sky's mean radiance {:.3g} (noon's {:.3g})", glm::degrees(core::Asin(midnightSun.y)), night, day);
	if (SkySun(midnightSun) || !(night < day * 1e-3))
		report.Fail("the sky isn't dark at midnight");
	return report;
}

void Print(const std::filesystem::path& path, const Report& report, std::chrono::duration<double> time)
{
	std::println("{} {} ({:.2f}s)", ToString(report.result), path.string(), time.count());
	for (const auto& note : report.notes)
		std::println("    {}", note);
}

// runs ResultType check(i) for each i below count in jobs tasks on executor, and hands the results to report(i, result)
// on the calling thread (not a task: it waits) in order, as soon as each is in: the report reads as a serial run's (the
// checks don't share state)
template <typename ResultType, typename Check, typename Report>
void CheckInOrder(core::TaskExecutor& executor, size_t count, unsigned jobs, Check&& check, Report&& report)
{
	std::vector<std::optional<ResultType>> results(count);
	std::mutex mutex;
	std::condition_variable done;
	std::atomic_size_t next = 0;
	std::vector<core::TaskHandle> workers;
	std::vector<core::Future<void>> workerFutures;
	for (size_t workerIt = 0; workerIt < std::min<size_t>(jobs, count); workerIt++)
	{
		auto [worker, future] = core::CreateTask(
			[&]
			{
				for (size_t index = next++; index < count; index = next++)
				{
					auto result = check(index);
					{
						std::scoped_lock lock(mutex);
						results[index] = std::move(result);
					}
					done.notify_one();
				}
			});
		workers.push_back(worker);
		workerFutures.push_back(std::move(future));
	}
	executor.Submit(workers);
	for (size_t index = 0; index < count; index++)
	{
		std::unique_lock lock(mutex);
		done.wait(lock, [&results, index] { return results[index].has_value(); });
		auto result = std::move(*results[index]);
		results[index].reset();
		lock.unlock();
		report(index, result);
	}
	// the workers may still be on their way out, holding references to the above
	for (auto& future : workerFutures)
		(void)executor.Join(std::move(future));
}

} // namespace

int main(int argc, char* argv[])
{
	bool models = true;
	bool images = true;
	// the executor's threads: the hardware's, or SPEEDO_EXECUTOR_THREAD_COUNT's (a small machine's, see
	// core::ExecutorThreadCount: CI's 3-core macOS runner)
	const uint32_t threadCount = core::ExecutorThreadCount(std::max(1U, std::thread::hardware_concurrency()));
	// how many models or images are checked at once (--jobs N): a thread each, by default the executor's
	unsigned jobs = threadCount;
	bool archiveFailed = false;
	// runs the checks (see CheckInOrder), the environment kernels and the zip archives' extraction (an entry per thread, see
	// core::zip::ExtractAll)
	core::TaskExecutor executor(threadCount);
	std::vector<std::filesystem::path> modelFiles;
	std::vector<std::filesystem::path> environmentFiles;
	ImageChecks imageFiles;

	for (int argIt = 1; argIt < argc; argIt++)
	{
		std::string_view arg = argv[argIt]; //NOLINT(cppcoreguidelines-pro-bounds-pointer-arithmetic)
		if (arg == "--models-only")
		{
			images = false;
			continue;
		}
		if (arg == "--images-only")
		{
			models = false;
			continue;
		}
		// (that check alone, see CheckAirDump)
		if (arg == "--air-dump" && argIt + 1 < argc)
		{
			std::filesystem::path path(argv[++argIt]); //NOLINT(cppcoreguidelines-pro-bounds-pointer-arithmetic)
			auto start = std::chrono::steady_clock::now();
			auto report = CheckAirDump(path, executor);
			Print(path, report, std::chrono::steady_clock::now() - start);
			return report.result == Result::kFail ? 1 : 0;
		}
		// (that check alone, see CheckOceanDump)
		if (arg == "--ocean-dump" && argIt + 1 < argc)
		{
			std::filesystem::path path(argv[++argIt]); //NOLINT(cppcoreguidelines-pro-bounds-pointer-arithmetic)
			auto start = std::chrono::steady_clock::now();
			auto report = CheckOceanDump(path, executor);
			Print(path, report, std::chrono::steady_clock::now() - start);
			return report.result == Result::kFail ? 1 : 0;
		}
		if (arg == "--jobs" && argIt + 1 < argc)
		{
			jobs = std::max(1, std::atoi(argv[++argIt])); //NOLINT(cppcoreguidelines-pro-bounds-pointer-arithmetic)
			continue;
		}

		std::filesystem::path path(arg);

		// a zip archive is extracted (as the client does) to a temporary directory, which is then searched
		if (Lower(path.extension().string()) == ".zip")
		{
			auto directory = std::filesystem::temp_directory_path() / "assettest" / path.stem();
			std::error_code error;
			std::filesystem::remove_all(directory, error);
			auto start = std::chrono::steady_clock::now();
			if (auto result = core::zip::ExtractAll(path, directory, &executor); !result)
			{
				std::println("FAIL {}\n    {}", path.string(), result.error());
				archiveFailed = true;
				continue;
			}
			std::println(
				"PASS {} ({:.2f}s)\n    extracted to {}", path.string(),
				std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count(), directory.string());
			path = directory;
		}

		if (std::filesystem::is_directory(path))
		{
			for (auto it = std::filesystem::recursive_directory_iterator(path); it != std::filesystem::recursive_directory_iterator(); ++it)
			{
				const auto& entry = *it;
				// macOS resource forks, which zip archives made on macs often carry
				if (entry.path().filename() == "__MACOSX")
				{
					it.disable_recursion_pending();
					continue;
				}
				if (!entry.is_regular_file() || entry.path().filename().string().starts_with("._"))
					continue;
				if (IsModel(entry.path()))
					modelFiles.push_back(entry.path());
				else if (IsEnvironment(entry.path()))
					environmentFiles.push_back(entry.path());
				else if (IsImage(entry.path()))
					Add(imageFiles, std::filesystem::weakly_canonical(entry.path()), std::nullopt, asset::image::Usage::kColor, 1.0F);
			}
		}
		else if (IsModel(path))
		{
			modelFiles.push_back(path);
		}
		else if (IsEnvironment(path))
		{
			environmentFiles.push_back(path);
		}
		else if (IsImage(path))
		{
			Add(imageFiles, std::filesystem::weakly_canonical(path), std::nullopt, asset::image::Usage::kColor, 1.0F);
		}
		else
		{
			std::println(stderr, "not a model, image or directory: {}", arg);
			return 2;
		}
	}

	std::ranges::sort(modelFiles);

	ResultCounts modelResults{};
	ResultCounts encodingResults{};
	ResultCounts imageResults{};

	if (models)
	{
		// by the directory above theirs and their (lower case) name: the encodings of a model
		core::UnorderedMap<std::string, std::vector<std::pair<std::filesystem::path, ModelSummary>>> encodings;

		struct ModelCheck
		{
			Report report;
			ImageChecks textures;
			std::optional<ModelSummary> summary;
			std::chrono::duration<double> time{};
		};
		CheckInOrder<ModelCheck>(
			executor,
			modelFiles.size(),
			jobs,
			[&modelFiles, &executor](size_t index)
			{
				auto start = std::chrono::steady_clock::now();
				ModelCheck check;
				check.report = CheckModel(modelFiles[index], executor, check.textures, check.summary);
				check.time = std::chrono::steady_clock::now() - start;
				return check;
			},
			[&](size_t index, ModelCheck& check)
			{
				const auto& path = modelFiles[index];
				Print(path, check.report, check.time);
				Count(modelResults, check.report.result)++;
				if (images)
					imageFiles.insert(check.textures.begin(), check.textures.end());
				if (auto model = path.parent_path().parent_path();
					check.summary && Lower(model.filename().string()) == Lower(path.stem().string()))
					encodings[(model / Lower(path.stem().string())).string()].emplace_back(path, *check.summary);
			});

		// in order, for a stable report
		std::vector<std::string> models;
		for (const auto& [model, files] : encodings)
			models.push_back(model);
		std::ranges::sort(models);
		for (const auto& model : models)
		{
			const auto& files = encodings[model];
			core::UnorderedSet<std::string> directories;
			for (const auto& [path, summary] : files)
				directories.insert(path.parent_path().string());
			if (files.size() < 2 || directories.size() != files.size())
				continue;

			auto report = CheckEncodings(files);
			Print(model, report, {});
			Count(encodingResults, report.result)++;
		}
	}

	if (images)
	{
		// in order, for a stable report
		std::vector<ImageCheck> checks;
		checks.reserve(imageFiles.size());
		for (const auto& [key, check] : imageFiles)
			checks.push_back(check);
		std::ranges::sort(checks);
		CheckInOrder<std::pair<Report, std::chrono::duration<double>>>(
			executor,
			checks.size(),
			jobs,
			[&checks](size_t index)
			{
				const auto& [path, embeddedImage, usage, bumpScale] = checks[index];
				auto start = std::chrono::steady_clock::now();
				auto report = CheckImage(path, embeddedImage, {.usage = usage, .bumpScale = bumpScale});
				return std::pair{std::move(report), std::chrono::duration<double>(std::chrono::steady_clock::now() - start)};
			},
			[&](size_t index, std::pair<Report, std::chrono::duration<double>>& check)
			{
				const auto& [path, embeddedImage, usage, bumpScale] = checks[index];
				Print(embeddedImage ? std::filesystem::path(std::format("{}#image{}", path.string(), *embeddedImage)) : path, check.first,
					  check.second);
				Count(imageResults, check.first.result)++;
			});
	}

	// the sky (the client's default environment), and the environment files
	ResultCounts environmentResults{};
	if (images)
	{
		auto start = std::chrono::steady_clock::now();
		auto report = CheckSky(executor);
		Print("sky", report, std::chrono::steady_clock::now() - start);
		Count(environmentResults, report.result)++;
		start = std::chrono::steady_clock::now();
		auto lensReport = CheckLenses();
		Print("lenses", lensReport, std::chrono::steady_clock::now() - start);
		Count(environmentResults, lensReport.result)++;
		start = std::chrono::steady_clock::now();
		auto oceanReport = CheckOcean(executor);
		Print("ocean", oceanReport, std::chrono::steady_clock::now() - start);
		Count(environmentResults, oceanReport.result)++;
		start = std::chrono::steady_clock::now();
		auto airReport = CheckAir(executor);
		Print("air", airReport, std::chrono::steady_clock::now() - start);
		Count(environmentResults, airReport.result)++;
		start = std::chrono::steady_clock::now();
		auto physicsReport = CheckPhysics(executor);
		Print("physics", physicsReport, std::chrono::steady_clock::now() - start);
		Count(environmentResults, physicsReport.result)++;
		start = std::chrono::steady_clock::now();
		auto physicsImportReport = CheckPhysicsImport();
		Print("physics import", physicsImportReport, std::chrono::steady_clock::now() - start);
		Count(environmentResults, physicsImportReport.result)++;

		std::ranges::sort(environmentFiles);
		for (const auto& path : environmentFiles)
		{
			start = std::chrono::steady_clock::now();
			auto panorama = asset::environment::Import(path);
			Report report;
			if (!panorama)
				report.Fail("{}", panorama.error());
			else
				report = CheckEnvironment(executor, *panorama);
			Print(path, report, std::chrono::steady_clock::now() - start);
			Count(environmentResults, report.result)++;
		}
	}

	std::println(
		"models: {} pass, {} warn, {} fail. encodings: {} pass, {} warn. images: {} pass, {} warn, {} fail. environments: {} pass, {} warn, {} fail.",
		Count(modelResults, Result::kPass), Count(modelResults, Result::kWarn), Count(modelResults, Result::kFail),
		Count(encodingResults, Result::kPass), Count(encodingResults, Result::kWarn),
		Count(imageResults, Result::kPass), Count(imageResults, Result::kWarn), Count(imageResults, Result::kFail),
		Count(environmentResults, Result::kPass), Count(environmentResults, Result::kWarn), Count(environmentResults, Result::kFail));

	return archiveFailed ||
				   Count(modelResults, Result::kFail) + Count(imageResults, Result::kFail) + Count(environmentResults, Result::kFail) > 0
			   ? 1
			   : 0;
}
