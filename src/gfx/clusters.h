#pragma once

#include <core/bounds.h>
#include <gfx/shaders/types/lights.h>

#include <glm/glm.hpp>

#include <cstdint>
#include <span>
#include <vector>

// clustered lighting (see SHADER_TYPES_CLUSTER_COUNT in gfx/shaders/types/lights.h): which lights may reach each cluster
// of each view, planned on the cpu each frame from the views' view projections (what the gpu draws with) and the scene's
// bounds
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::clusters
{

// a frame's clusters: per view its slicing (gClusterViews), per cluster its first index and count (gClusters, pairs of
// uints, SHADER_TYPES_CLUSTER_COUNT per view), and the light indices (gClusterLights)
struct ClusterPlan
{
	std::vector<ClusterView> views;
	std::vector<uint32_t> ranges;
	std::vector<uint32_t> lights;
};

// bins lights (as the shader sees them) into the clusters of each view. a directional light reaches every cluster; a
// point light the clusters its range (a sphere) may touch, in the view's frustum: per depth slice, the tiles the sphere
// cut to the slice's depth reaches past each of a tile's planes (conservative: a cluster's corner may be listed that
// the sphere misses); a spot light those its cone may (the cone's bounding sphere, see LightReach), one without a range
// as far as the scene's farthest corner. depth is sliced from the near plane to the scene's farthest point (or the far
// plane). views whose lights don't fit in SHADER_TYPES_CLUSTER_LIGHT_INDEX_COUNT get none (enabled 0: they loop over all
// lights)
[[nodiscard]] ClusterPlan Plan(std::span<const LightData> lights, std::span<const glm::mat4> viewProjections, const Bounds3f& sceneBounds);

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::clusters
