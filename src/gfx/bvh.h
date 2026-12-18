#pragma once

#include <gfx/asset.h>
#include <asset/shaders/vertex.h>
#include <gfx/shaders/types/materials.h>

#include <glm/glm.hpp>

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>

namespace core
{
class TaskExecutor;
}

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{
struct ModelDesc;
}

// a ray tracing structure over a model's triangles, which the indirect lighting's rays traverse in compute (see
// gfx/shaders/bvh.slang and GiData::trace): tinybvh's compressed wide BVH (CWBVH, Ylitie et al. 2017), built on the cpu
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::bvh
{

// a CWBVH as the shaders read it (gBvhNodes, gBvhTriangles): nodes of 5 float4 (SHADER_TYPES_BVH_NODE_FLOAT4_COUNT), and
// triangles of 4 (SHADER_TYPES_BVH_TRIANGLE_FLOAT4_COUNT): Baldwin and Weber's transform to the triangle's space (3 rows), then x the
// sign of the normal's largest component (which the transform divides by, so its rows lose which way the triangle
// faces), y its SHADER_TYPES_BVH_TRIANGLE_FLAG_* bits (and material), z its first index and w its index among the triangles built,
// as float bits. empty if there were
// no triangles
struct Data
{
	std::vector<glm::vec4> nodes;
	std::vector<glm::vec4> triangles;
	uint32_t triangleCount = 0;
};

// a triangle to build over: its corners (world space), its SHADER_TYPES_BVH_TRIANGLE_FLAG_* bits (and material, see
// SHADER_TYPES_BVH_TRIANGLE_MATERIAL_SHIFT) and its first index in the model's index buffer
struct Triangle
{
	std::array<glm::vec3, 3> corners{};
	uint32_t flags = 0;
	uint32_t firstIndex = 0;
	// the model instance that placed it (gModelInstances'), by which a hit's vertex normals are placed; ~0 for none
	uint32_t instance = ~0U;
};

// what of a model the BVH holds: its triangle lists' triangles that don't move and aren't blended, at each of their
// instances: what the voxels hold of its static draws (see ComputeGiVoxelize), and its transmissive surfaces, flagged as
// glass (SHADER_TYPES_BVH_TRIANGLE_FLAG_GLASS), which the rays through glass alone meet (see BvhTraceInstances in bvhtrace.slang:
// where the device's ray queries trace instead, the glass is a structure of its own); not those of untraced, a
// material drawn alone (the ground plane's horizon, see ModelGround: triangles a million times the model's size, which
// made every ray of KosmicKrisp's structures ten times as dear)
[[nodiscard]] std::vector<Triangle> Triangles(
	const ModelDesc& desc,
	std::span<const uint32_t> indices,
	std::span<const VertexP3fN3fTa4fT014fC4f> vertices,
	std::optional<size_t> untraced = std::nullopt);

// a CWBVH over triangles, built on the executor's threads
[[nodiscard]] Data Build(std::span<const Triangle> triangles, core::TaskExecutor& executor);

// what the device's ray queries trace of what doesn't move instead (DeviceLimits::rayQuery, see
// gfx/accelerationstructures.h): no copy of its triangles, but the model's own indices and vertices, a geometry per
// triangle list and instance of those Triangles takes, placed by the instance's transform (alpha masked ones aren't
// opaque: the shaders test them); and per geometry what the shaders read of a hit (HARDWARE_RAY_QUERY_GEOMETRY_*)
struct RayQueryGeometry
{
	uint32_t flags = 0; // SHADER_TYPES_BVH_TRIANGLE_FLAG_* and the material
	uint32_t firstIndex = 0;
	uint32_t triangleCount = 0;
	uint32_t instance = 0; // what doesn't move: its instance; what moves: its first corner in a frame's corners
	// the instance its vertices' normals are placed by: what doesn't move's, what moves rigidly's (following a node), none
	// (~0) where skinned or morphed
	uint32_t normalInstance = ~0U;
};
[[nodiscard]] std::vector<RayQueryGeometry> RayQueryGeometries(const ModelDesc& desc, std::optional<size_t> untraced = std::nullopt);
// and of its transmissive surfaces that don't move (not blended), which the caustics' photons, the traced refractions and
// reflections go through (see GlassPath): a structure of their own, which the other rays don't query
// (SHADER_TYPES_BVH_TRACE_MASK_GLASS)
[[nodiscard]] std::vector<RayQueryGeometry> RayQueryGlassGeometries(const ModelDesc& desc);

// the same in the moving BVH's layout (tinybvh's BVH_GPU, see Moving; SHADER_TYPES_BVH2_NODE_FLOAT4_COUNT and
// SHADER_TYPES_BVH2_TRIANGLE_FLOAT4_COUNT), for assettest's check of its traversal (BvhTraverse2)
[[nodiscard]] Data BuildBinary(std::span<const Triangle> triangles, core::TaskExecutor& executor);

// a BVH of what of a model moves (skinned, morphed, or following animated nodes: ModelSubmesh::moves), which the static
// one leaves out: its triangle lists' triangles at each of their instances, in world space, placed each frame as the
// vertex shader places them (morphed, skinned, then by the instance, see WorldPosition) and the BVH refit to them (its
// tree is built once, where they are first placed), in tinybvh's binary GPU layout (BVH_GPU: copied from the refit tree,
// where encoding a CWBVH again took BrainStem's 61000 triangles 3 ms a frame). one BVH rather than one per submesh: a ray
// then traverses it once, where with a BVH each BrainStem's dozens of overlapping parts each took one. the shaders read
// it from a frame's buffers (gBvhMovingNodes, gBvhMovingTriangles). with a tree it holds the transmissive surfaces that
// move too (not blended), flagged as glass (SHADER_TYPES_BVH_TRIANGLE_FLAG_GLASS, as Triangles'). glass: of those alone instead, for
// the device's ray queries (no tree: their glass is a structure of its own), as RayQueryGlassGeometries' that don't move
class Moving
{
public:
	Moving(
		const ModelDesc& desc,
		std::span<const uint32_t> indices,
		std::span<const VertexP3fN3fTa4fT014fC4f> vertices,
		std::span<const SkinVertex> skinVertices,
		std::span<const MorphDelta> morphDeltas,
		core::TaskExecutor& executor,
		bool tree = true,
		bool glass = false);
	~Moving();
	Moving(const Moving&) = delete;
	Moving& operator=(const Moving&) = delete;

	[[nodiscard]] bool Empty() const noexcept;
	// the float4 counts of its nodes and triangles: the same every frame
	[[nodiscard]] size_t NodeFloat4Count() const noexcept;
	[[nodiscard]] size_t TriangleFloat4Count() const noexcept;

	// places the triangles where a frame's joint matrices (mesh to world), morph weights and instances put them (on the
	// executor's threads), and fits the BVH to them: the first time builds its tree (the counts above are known from
	// then on), later times refit it (without a tree, tree false at construction: what the device's ray queries
	// trace, WriteRayQueryCorners, needs none)
	void Place(std::span<const SceneMatrix> joints, std::span<const float> morphWeights, std::span<const ModelInstance> instances);

	// writes the BVH as placed last to a frame's buffers' memory (NodeFloat4Count and TriangleFloat4Count float4s)
	void Write(std::span<std::byte> nodes, std::span<std::byte> triangles) const;

	// what the device's ray queries trace of it instead: its parts as geometries (see RayQueryGeometry; their instance is
	// their first corner), and their corners as placed last, a float4 each (w 0), three a triangle
	[[nodiscard]] std::vector<RayQueryGeometry> RayQueryGeometries() const;
	[[nodiscard]] uint32_t CornerCount() const noexcept;
	void WriteRayQueryCorners(std::span<std::byte> corners) const;

private:
	struct Impl;
	std::unique_ptr<Impl> myImpl;
};

// a tag of what Build makes (tinybvh's version, and ours), for the caches that keep it (the model's, see Model::Load)
[[nodiscard]] std::string Version();

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::bvh
