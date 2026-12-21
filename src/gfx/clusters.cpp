#include "clusters.h"

#include <gfx/frustum.h>
#include <gfx/lightbounds.h>
#include <gfx/shaders/types/view.h>

#include <core/assert.h>
#include <core/math.h>
#include <core/profiling.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
#include <optional>
#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::clusters
{

namespace detail
{

constexpr uint32_t kTilesX = SHADER_TYPES_CLUSTER_TILES_X;
constexpr uint32_t kTilesY = SHADER_TYPES_CLUSTER_TILES_Y;
constexpr uint32_t kSlices = SHADER_TYPES_CLUSTER_SLICES;
// depth is sliced over this many units from the near plane (the first slices are thin, the last as deep as a 24th of
// log2(1 + kDepthUnits) of the range): a unit is the range over it
constexpr float kDepthUnits = 1023.0F;
// the boxes are widened by this much (of a tile, a slice), so that the shader's rounding near a boundary can't miss one
constexpr float kMargin = 1e-3F;

// a plane scaled to a unit normal (zero stays zero)
[[nodiscard]] glm::vec4 Normalized(const glm::vec4& plane)
{
	float length = glm::length(glm::vec3(plane));
	return length > 0.0F ? plane / length : glm::vec4(0.0F);
}

// the distance from the near plane where a slice (fractional) begins
[[nodiscard]] float SliceDistance(const ClusterView& view, float slice)
{
	return (core::Exp2(slice / view.depthScale) - 1.0F) / view.depthInverseUnit;
}

// a plane between tiles (unit normal: world units), with its normal's part along the view's depth (alpha) and across it
// (beta): what Section needs
struct TilePlane
{
	glm::vec4 plane{0.0F};
	float alpha = 0.0F;
	float beta = 0.0F;
};

// the plane through the eye where a clip space row (x or y) over w is ndc
[[nodiscard]] TilePlane MakeTilePlane(const glm::vec4& row, const glm::vec4& w, float ndc, const glm::vec3& depth)
{
	TilePlane tilePlane;
	tilePlane.plane = Normalized(row - (ndc * w));
	tilePlane.alpha = std::clamp(glm::dot(glm::vec3(tilePlane.plane), depth), -1.0F, 1.0F);
	tilePlane.beta = std::sqrt(1.0F - (tilePlane.alpha * tilePlane.alpha));
	return tilePlane;
}

// a sphere cut to a slab of depth: the slab's ends as offsets from the sphere's center along the depth, clamped to its
// radius (a plane's signed distance in it is taken from the center's, centerDistance)
struct Section
{
	float near = 0.0F;
	float far = 0.0F;
	float radius = 0.0F;

	// the most a plane's signed distance takes in the section (its support function): the sphere's point along the
	// plane's normal, or where its depth is clamped to the slab, the rim of the cut there (the distance is concave in the
	// depth, so its maximum on the slab is at the clamped unconstrained one's)
	[[nodiscard]] float Most(const TilePlane& tilePlane, float centerDistance) const
	{
		float depth = std::clamp(tilePlane.alpha * radius, near, far);
		return centerDistance + (tilePlane.alpha * depth) + (tilePlane.beta * std::sqrt(std::max((radius * radius) - (depth * depth), 0.0F)));
	}
	// the least (as Most of the plane turned around)
	[[nodiscard]] float Least(const TilePlane& tilePlane, float centerDistance) const
	{
		float depth = std::clamp(-tilePlane.alpha * radius, near, far);
		return centerDistance + (tilePlane.alpha * depth) - (tilePlane.beta * std::sqrt(std::max((radius * radius) - (depth * depth), 0.0F)));
	}
};

// the tiles along one axis a section touches, as first and last: tile i, between planes i and i + 1 (widened by the
// margin outward: lower[i] at its lower edge less it, upper[i + 1] at its upper edge plus it), is touched where the
// section reaches above lower[i] and below upper[i + 1]. the axis' outer edges are open, as the shader clamps a
// point beyond them into the tiles there. the planes turn monotonically, so the touched tiles are a run, found from
// both ends of within (a run a section holding this one touches: none outside it can be)
template <size_t N>
[[nodiscard]] std::pair<uint32_t, uint32_t> TouchedTiles(
	const Section& section,
	const glm::vec3& center,
	const std::array<TilePlane, N + 1>& lower,
	const std::array<TilePlane, N + 1>& upper,
	std::pair<uint32_t, uint32_t> within = {0, N - 1})
{
	auto distance = [&center](const TilePlane& tilePlane) { return glm::dot(glm::vec3(tilePlane.plane), center) + tilePlane.plane.w; };
	uint32_t first = within.first;
	while (first < within.second && section.Least(upper[first + 1], distance(upper[first + 1])) > 0.0F)
		first++;
	uint32_t last = within.second;
	while (last > first && section.Most(lower[last], distance(lower[last])) < 0.0F)
		last--;
	return {first, last};
}

// the tiles along one axis a sphere may touch, as first and last: as TouchedTiles, by the planes' distances from its
// center alone (a tile left out has the whole sphere beyond one of its planes), what the sections' runs are found within.
// from its center's tile outward where the whole sphere is in front of the eye (then a sphere beyond one plane is beyond
// those past it too), else from the axis' ends (a sphere around the eye)
template <size_t N>
[[nodiscard]] std::pair<uint32_t, uint32_t> SphereTiles(
	const glm::vec3& center,
	float radius,
	const std::array<TilePlane, N + 1>& lower,
	const std::array<TilePlane, N + 1>& upper,
	std::optional<uint32_t> centerTile)
{
	auto distance = [&center](const TilePlane& tilePlane) { return glm::dot(glm::vec3(tilePlane.plane), center) + tilePlane.plane.w; };
	if (centerTile)
	{
		uint32_t first = *centerTile;
		uint32_t last = *centerTile;
		while (first > 0 && distance(upper[first]) <= radius)
			first--;
		while (last + 1 < N && distance(lower[last + 1]) >= -radius)
			last++;
		return {first, last};
	}
	uint32_t first = 0;
	while (first + 1 < N && distance(upper[first + 1]) > radius)
		first++;
	uint32_t last = N - 1;
	while (last > first && distance(lower[last]) < -radius)
		last--;
	return {first, last};
}

// clusters of a view a light reaches, a box of tiles x, y and slices, each first and last
struct ClusterBox
{
	uint8_t x0 = 0;
	uint8_t x1 = 0;
	uint8_t y0 = 0;
	uint8_t y1 = 0;
	uint8_t slice0 = 0;
	uint8_t slice1 = 0;
};
static_assert(kTilesX <= 256 && kTilesY <= 256 && kSlices <= 256);

} // namespace detail

ClusterPlan Plan(std::span<const LightData> lights, std::span<const glm::mat4> viewProjections, const Bounds3f& sceneBounds)
{
	using namespace detail;

	ZoneScopedN("gfx::clusters::Plan");

	ENSURE(viewProjections.size() <= SHADER_TYPES_VIEW_COUNT);
	auto viewCount = viewProjections.size();
	ClusterPlan plan;
	plan.views.resize(SHADER_TYPES_VIEW_COUNT);
	plan.ranges.assign(viewCount * SHADER_TYPES_CLUSTER_COUNT * 2, 0);

	std::array<glm::vec3, 8> sceneCorners;
	for (size_t i = 0; i < sceneCorners.size(); i++)
		sceneCorners[i] = glm::vec3(
			(i & 1U) != 0 ? sceneBounds.GetMax().x : sceneBounds.GetMin().x,
			(i & 2U) != 0 ? sceneBounds.GetMax().y : sceneBounds.GetMin().y,
			(i & 4U) != 0 ? sceneBounds.GetMax().z : sceneBounds.GetMin().z);

	// per view: each cluster's lights, as a count then as ranges into one list
	std::vector<ClusterBox> boxes; // the lights' boxes in order, of a slice each but a directional light's
	std::vector<uint8_t> boxCounts(lights.size()); // per light, how many
	static_assert(kSlices <= std::numeric_limits<uint8_t>::max());
	for (size_t viewIt = 0; viewIt < viewCount; viewIt++)
	{
		const auto& viewProjection = viewProjections[viewIt];
		auto frustum = Frustum::FromViewProjection(viewProjection);
		auto& view = plan.views[viewIt];

		// depth: from the near plane along the view, to the scene's farthest point, or the far plane if it is nearer
		auto nearPlane = Normalized(frustum.planes[5]); // the depth reversed, see Frustum
		auto farPlane = Normalized(frustum.planes[4]);
		if (nearPlane == glm::vec4(0.0F))
			continue;
		float range = 0.0F;
		for (const auto& corner : sceneCorners)
			range = std::max(range, glm::dot(glm::vec3(nearPlane), corner) + nearPlane.w);
		if (farPlane != glm::vec4(0.0F))
		{
			// the far plane's distance from the near plane's point nearest the origin
			glm::vec3 onNear = -nearPlane.w * glm::vec3(nearPlane);
			range = std::min(range, glm::dot(glm::vec3(farPlane), onNear) + farPlane.w);
		}
		range = std::max(range, 1e-4F);
		std::copy_n(&nearPlane[0], 4, view.depthPlane);
		view.depthInverseUnit = kDepthUnits / range;
		view.depthScale = static_cast<float>(kSlices) / core::Log2(1.0F + kDepthUnits);

		// the planes between the tiles, each widened outward by the margin (see TouchedTiles), and where the slices begin
		// (widened likewise)
		glm::vec3 depth(nearPlane);
		auto row = [&viewProjection](glm::length_t index)
		{ return glm::vec4(viewProjection[0][index], viewProjection[1][index], viewProjection[2][index], viewProjection[3][index]); };
		glm::vec4 rowW = row(3); // clip space w: a point's depth in front of the eye, scaled
		std::array<TilePlane, kTilesX + 1> lowerX;
		std::array<TilePlane, kTilesX + 1> upperX;
		for (uint32_t x = 0; x <= kTilesX; x++)
		{
			float ndc = ((static_cast<float>(x) / static_cast<float>(kTilesX)) * 2.0F) - 1.0F;
			float margin = kMargin * 2.0F / static_cast<float>(kTilesX);
			lowerX[x] = MakeTilePlane(row(0), rowW, ndc - margin, depth);
			upperX[x] = MakeTilePlane(row(0), rowW, ndc + margin, depth);
		}
		std::array<TilePlane, kTilesY + 1> lowerY;
		std::array<TilePlane, kTilesY + 1> upperY;
		for (uint32_t y = 0; y <= kTilesY; y++)
		{
			float ndc = ((static_cast<float>(y) / static_cast<float>(kTilesY)) * 2.0F) - 1.0F;
			float margin = kMargin * 2.0F / static_cast<float>(kTilesY);
			lowerY[y] = MakeTilePlane(row(1), rowW, ndc - margin, depth);
			upperY[y] = MakeTilePlane(row(1), rowW, ndc + margin, depth);
		}
		// a slice's depth from the near plane (the first's from just before it: nothing nearer is drawn), to the next's
		// (the last's to infinity: the shader clamps a point beyond into it)
		std::array<float, kSlices> sliceNears;
		std::array<float, kSlices> sliceFars;
		for (uint32_t slice = 0; slice < kSlices; slice++)
		{
			sliceNears[slice] = SliceDistance(view, static_cast<float>(slice) - kMargin);
			sliceFars[slice] = slice + 1 < kSlices ? SliceDistance(view, static_cast<float>(slice + 1) + kMargin) : std::numeric_limits<float>::infinity();
		}

		// a light's boxes of clusters, after those of the lights before it: how many
		auto bin = [&](size_t lightIt) -> uint8_t
		{
			const auto& light = lights[lightIt];
			// what it can light: a point light's range, a spot light's cone in it (see LightReach). without a range (infinite),
			// as far as the scene's farthest corner: nothing beyond the scene is lit (as the shadows' reach)
			if (light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
			{
				boxes.push_back({0, kTilesX - 1, 0, kTilesY - 1, 0, kSlices - 1});
				return 1;
			}
			glm::vec3 position(light.positionRange[0], light.positionRange[1], light.positionRange[2]);
			float range = light.positionRange[3];
			if (range <= 0.0F)
				for (const auto& corner : sceneCorners)
					range = std::max(range, glm::distance(corner, position));
			if (!(range > 0.0F))
			{
				boxes.push_back({0, kTilesX - 1, 0, kTilesY - 1, 0, kSlices - 1});
				return 1;
			}
			auto reach = *LightReach(light, range);
			glm::vec3 center = reach.center;
			float radius = reach.radius;
			Bounds3f sphere;
			sphere.SetMin(center - glm::vec3(radius));
			sphere.SetMax(center + glm::vec3(radius));
			if (frustum.Excludes(sphere))
				return 0;

			// per slice the sphere reaches, the tiles its cut to the slice's depth touches (the cut against each tile's planes:
			// a tile its box reaches but not the sphere is left out, and a sphere around the eye has no special case)
			float distance = glm::dot(depth, center) + nearPlane.w;
			// (the slices whose depths it overlaps: the first that ends past its nearest, to the last that begins short of its
			// farthest)
			auto slice0 = static_cast<uint32_t>(std::ranges::lower_bound(sliceFars, distance - radius) - sliceFars.begin());
			auto slice1 = static_cast<uint32_t>(std::ranges::upper_bound(sliceNears, distance + radius) - sliceNears.begin());
			if (slice1 == 0 || slice0 >= slice1)
				return 0;
			slice1--;
			// (the slices' runs within the whole cut's: a light in one slice is cut once, the others scan from its tiles)
			auto cut = [&](uint32_t first, uint32_t last)
			{
				return Section{
					.near = std::max(sliceNears[first] - distance, -radius), .far = std::min(sliceFars[last] - distance, radius), .radius = radius};
			};
			Section whole = cut(slice0, slice1);
			if (whole.near > whole.far)
				return 0;
			std::optional<uint32_t> centerX;
			std::optional<uint32_t> centerY;
			if (glm::dot(glm::vec3(rowW), center) + rowW.w > radius * glm::length(glm::vec3(rowW)))
			{
				auto clip = viewProjection * glm::vec4(center, 1.0F);
				auto tile = [](float ndc, uint32_t tiles)
				{ return static_cast<uint32_t>(std::clamp(std::floor(((ndc * 0.5F) + 0.5F) * static_cast<float>(tiles)), 0.0F, static_cast<float>(tiles - 1))); };
				centerX = tile(clip.x / clip.w, kTilesX);
				centerY = tile(clip.y / clip.w, kTilesY);
			}
			auto wholeX = TouchedTiles<kTilesX>(whole, center, lowerX, upperX, SphereTiles<kTilesX>(center, radius, lowerX, upperX, centerX));
			auto wholeY = TouchedTiles<kTilesY>(whole, center, lowerY, upperY, SphereTiles<kTilesY>(center, radius, lowerY, upperY, centerY));
			uint8_t count = 0;
			for (uint32_t slice = slice0; slice <= slice1; slice++)
			{
				Section section = cut(slice, slice);
				if (section.near > section.far)
					continue;
				auto [x0, x1] = slice0 == slice1 ? wholeX : TouchedTiles<kTilesX>(section, center, lowerX, upperX, wholeX);
				auto [y0, y1] = slice0 == slice1 ? wholeY : TouchedTiles<kTilesY>(section, center, lowerY, upperY, wholeY);
				boxes.push_back(
					{static_cast<uint8_t>(x0),
					 static_cast<uint8_t>(x1),
					 static_cast<uint8_t>(y0),
					 static_cast<uint8_t>(y1),
					 static_cast<uint8_t>(slice),
					 static_cast<uint8_t>(slice)});
				count++;
			}
			return count;
		};
		boxes.clear();
		for (size_t lightIt = 0; lightIt < lights.size(); lightIt++)
			boxCounts[lightIt] = bin(lightIt);

		// the counts, then the ranges, then the lists (in light order within each cluster)
		auto* ranges = &plan.ranges[viewIt * SHADER_TYPES_CLUSTER_COUNT * 2];
		auto forEachCluster = [&](auto&& fn)
		{
			const auto* box = boxes.data();
			for (size_t lightIt = 0; lightIt < lights.size(); lightIt++)
				for (uint32_t boxIt = 0; boxIt < boxCounts[lightIt]; boxIt++, box++)
					for (uint32_t slice = box->slice0; slice <= box->slice1; slice++)
						for (uint32_t y = box->y0; y <= box->y1; y++)
							for (uint32_t x = box->x0; x <= box->x1; x++)
								fn((((slice * kTilesY) + y) * kTilesX) + x, static_cast<uint32_t>(lightIt));
		};
		size_t total = 0;
		forEachCluster(
			[&](uint32_t cluster, uint32_t)
			{
				ranges[(cluster * 2) + 1]++;
				total++;
			});
		ENSUREF(
			plan.lights.size() + total <= SHADER_TYPES_CLUSTER_LIGHT_INDEX_COUNT,
			"the clusters' light indices need {}, more than SHADER_TYPES_CLUSTER_LIGHT_INDEX_COUNT ({})",
			plan.lights.size() + total,
			SHADER_TYPES_CLUSTER_LIGHT_INDEX_COUNT);
		auto first = static_cast<uint32_t>(plan.lights.size());
		for (uint32_t cluster = 0; cluster < SHADER_TYPES_CLUSTER_COUNT; cluster++)
		{
			ranges[cluster * 2] = first;
			first += ranges[(cluster * 2) + 1];
			ranges[(cluster * 2) + 1] = 0;
		}
		plan.lights.resize(first);
		forEachCluster([&](uint32_t cluster, uint32_t lightIt) { plan.lights[ranges[cluster * 2] + ranges[(cluster * 2) + 1]++] = lightIt; });
		view.enabled = 1;
	}

	return plan;
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::clusters
