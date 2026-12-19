#pragma once

#include <asset/shaders/vertex.h>
#include <gfx/asset.h>
#include <gfx/shaders/types/lights.h>
#include <gfx/shaders/types/materials.h>

#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <vector>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{
struct ModelDesc;
}

// emissive surfaces as lights (see EmitterTriangle, gfx/shaders/emitters.slang): a model's emissive triangles, which the
// main pass's pixels and the indirect lighting's voxels sample points of, through a tree of them, for the light they give,
// shadowed by rays through the BVHs
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::emitters
{

// the emitters that move (ModelSubmesh::moves: following an animated node or a body, skinned or morphed): their triangles
// at rest, which each frame places where it puts their vertices (PlaceVertex, as bvh::Moving's), and the tree over them,
// built again each frame (a few: a buoy's lamp), under a root over it and the tree of those that don't move (see Data)
class Moving
{
public:
	struct Impl;
	explicit Moving(std::unique_ptr<Impl> impl);
	~Moving();
	Moving(const Moving&) = delete;
	Moving& operator=(const Moving&) = delete;

	// writes them where a frame puts them (its joint matrices, morph weights and instances), the tree over them and the root
	// over it and the static tree into a frame's buffers' memory, laid out as Data's (triangles and nodes: all of them)
	void Write(
		std::span<const SceneMatrix> joints, std::span<const float> morphWeights, std::span<const ModelInstance> instances, std::span<std::byte> triangles,
		std::span<std::byte> nodes) const;

private:
	std::unique_ptr<Impl> myImpl;
};

// what a model's emitters are: its triangle lists' triangles whose material emits (its emissive factor, times its
// strength; or an animation sets it, see MaterialProperty::kEmissive), at each of their instances, in world space (their
// corners in the order whose cross product faces their front, a mirroring instance's swapped), and the tree the shaders
// pick one through (see EmitterNode), built by pbrt's surface area orientation heuristic over their bounds and power
// (area times the luminance of the emission factor alone: the texture's isn't known here, and the shaders weigh each
// point by its own). those that don't move first, then those that do (moving: where each frame places them, their
// triangles here zero until Moving::Write); with both, the tree's first node a root over the static tree (from the
// second) and the moving one's (after it), whose nodes each frame writes. empty if none emits
struct Data
{
	std::vector<EmitterTriangle> triangles;
	std::vector<EmitterNode> nodes;
	std::unique_ptr<Moving> moving;
	double power = 0.0; // of those that don't move (luminance times area), for the log
	double area = 0.0;
	size_t movingCount = 0;
};

[[nodiscard]] Data Build(
	const ModelDesc& desc, std::span<const uint32_t> indices, std::span<const VertexP3fN3fTa4fT014fC4f> vertices,
	std::span<const SkinVertex> skinVertices, std::span<const MorphDelta> morphDeltas);

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::emitters
