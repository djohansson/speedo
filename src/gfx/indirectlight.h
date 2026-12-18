#pragma once

#include <core/bounds.h>
#include <gfx/quality.h>
#include <gfx/shaders/types/gi.h>
#include <gfx/shaders/types/lights.h>

#include <glm/glm.hpp>

#include <algorithm>
#include <array>
#include <cstdint>
#include <span>
#include <string_view>
#include <vector>

// indirect lighting (see GiData in gfx/shaders/types/gi.h and gi.slang): world space irradiance probes over a voxel radiance
// volume. what the cpu plans: the volume's and the probes' layout over the scene, and the lights per cell of it
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::gi
{

// how far a clip that follows the eye moves at a time: this many of its probes (see MakeClipmap; one of 8 voxels: the box
// around its center a clip holds is its half size less half a snap, and Sponza's thin clips lost all of their height to a
// snap of 4, so the finest clips lit nothing there)
inline constexpr uint32_t kSnapProbes = SHADER_TYPES_GI_SNAP_PROBE_COUNT;

// the last clip's voxels along the scene's longest axis (see MakeClipmap): by default at medium and high (see
// kQualities), and what View > Rendering Features > Global Illumination... > Resolution offers. finer resolves light through narrower openings (the sky under Sponza's curtains, which 128 drew as
// spots at the corridor's end that faded as the eye neared them: the coarser clips' probes, 1.8 m apart; the surface
// cache resolves it at the voxels' size, see ComputeGiCacheFilter) at a steep cost: Sponza's corridor without the cache
// 2.1 ms a frame at 64, 2.6 at 96, 3.5 at 128, 5.4 at 192, 8.2 at 256, 11.9 at 320, 17.8 at 384 (RTX 4070 Ti SUPER,
// 1920x1080), the cache 0.7 ms more at 64, 1.4 at 96, 2.3 at 128, and little memory at 128, 0.3 GB at 384
// (Renderer::myGiCacheBuffer)
inline constexpr uint32_t kDefaultResolution = 128;
inline constexpr std::array<uint32_t, 7> kResolutions{64, 96, 128, 192, 256, 320, 384};
// what SPEEDO_GI_RESOLUTION may ask for
inline constexpr uint32_t kMinResolution = 8;
inline constexpr uint32_t kMaxResolution = 512;

// the near field (see GiData::nearContact): how near what a pixel's ray meets is a contact, in voxels of the clips that
// light the point, by default and at most (View > Rendering Features > Global Illumination... > Near Field Contact, SPEEDO_GI_NEAR_CONTACT). 1.5 left
// the edges of the blocks under CornellBox's spheres faintly; wider takes more of the rays' light along every
// junction (Sponza's columns between the curtains lit a little more at 2.5)
inline constexpr float kDefaultNearContact = 2.5F;
inline constexpr float kMaxNearContact = 8.0F;
// every how many pixels each way the near field's rays are traced by default, 2 or 4 (see GiData::nearStride; View >
// Rendering Features > Global Illumination... > Near Field Rays, SPEEDO_GI_NEAR_STRIDE): 4, a sixteenth of the pixels, since 2026-10-31, the user's
// call: 1.3 to 3.2 ms less a frame at the benchmark poses than 2's quarter (Sponza 19.90 to 18.62, Bistro 37.06
// to 33.86, San Miguel 43.79 to 40.92), coarser at thin features' contacts
inline constexpr uint32_t kDefaultNearStride = 4;
// and the final gather's (see GiData::nearGather; Final Gather Rays, SPEEDO_GI_GATHER_STRIDE: 1, 2 or 4), where the
// setting leaves it to the quality (0, see kQualities): 2 at high, the device's with ray queries, a quarter of the
// pixels, its rays being all of the opaque surfaces' indirect light where the near field's are a contact's; 4 at medium
// and low, for the BVHs, whose rays cost several times theirs (as the reflections', Scene::GetReflectionStride)
inline constexpr uint32_t kRayQueryGatherStride = 2;
inline constexpr uint32_t kBvhGatherStride = 4;
// the rays a voxel of the surface cache traces an update while its cache warms up (its first updates after it starts
// over: a load, a light switched; see GiData::cacheRayCount, FrameInputs::giCacheWarmRayCount; View > Rendering
// Features > Global Illumination... > Warm-Up Rays, SPEEDO_GI_CACHE_WARM_RAYS), by default, the counts the menu offers,
// and at most. 4 by default at medium and high (the user's call, 2026-11-24; low's is 1, see kQualities): with 16 the first seconds are 25 to 45% less blotched (the
// glTF research set's veach-bidir's left wall smooth at 2 seconds rather than at 6 to 10), and while they last the
// indirect lighting takes 0.8 to 3.4 ms a frame more in that set's interiors at 1440p, 12 more in Sponza and 33 more
// in Bistro (14.1 to 47.1; 25.3 with 8)
inline constexpr uint32_t kDefaultCacheWarmRayCount = 4;
inline constexpr std::array<uint32_t, 3> kCacheWarmRayCounts{4, 8, 16};
inline constexpr uint32_t kMaxCacheWarmRayCount = 64;
// at most this many rays a frame over all the probes traced, by default (FrameInputs::giRayBudget, SPEEDO_GI_RAY_BUDGET)
inline constexpr uint32_t kDefaultRayBudget = 500000;

// the indirect lighting's quality (Scene::Settings::giQuality; View > Rendering Features > Global Illumination... >
// Quality, SPEEDO_GI_QUALITY=low|medium|high): what its settings are where they are left to it (the resolution, the
// warm-up's rays, the final gather's stride; each still set on its own) and the probes' ray budget. medium is what the
// settings' defaults were, high the same with the final gather from every 2nd pixel. low is for where the rays go
// through the BVHs, by what each was measured to give there and to show (an M4 at 1440p, the frame in Bistro by day in
// a 1 km fog with glass reflections and at Sponza's benchmark pose; the picture's difference from medium's in stops blurred
// over 8 pixels, two of medium's runs 0.013 and 0.025 apart): a resolution of 96, 4.6 and 2.5 ms less of 60.8 and
// 20.1 (0.037 and 0.086); half the probes' rays, 1.1 and 0.2 ms (nothing past two runs' difference); and a warm-up
// ray, 35 and 6 ms less while the caches warm up (110 and 32.5 then; nothing once they have). left out: a clip less
// (4.3 ms in Bistro, none in Sponza, 0.022 and 0.119), probes twice as far apart (4.1 and 0.8 ms, 0.068 and 0.094),
// and the final gather off, which costs more than it (the lookups' masks, 7 ms in Bistro). and the emissive lights'
// traced pixels (emitterStride: every how many pixels each way a pixel takes their light, where SPEEDO_EMITTER_STRIDE
// doesn't say; see EmitterData::stride): every 8th at low, a quarter of the others' 4th, 1.0 ms less of Bistro's 38.6
// by day there without the glass reflections (0.017, two runs as it was 0.013 apart) and 0.9 of 37.6 at night, where
// the lamps are most of the light (0.061, two runs 0.001 apart; moving, 0.145 where two runs are 0.095 apart): the
// user's call, 2026-12-04
struct Quality
{
	std::string_view name;
	uint32_t resolution = kDefaultResolution;
	uint32_t cacheWarmRayCount = kDefaultCacheWarmRayCount;
	uint32_t gatherStride = kBvhGatherStride;
	uint32_t rayBudget = kDefaultRayBudget;
	uint32_t emitterStride = 4;
};
inline constexpr std::array<Quality, 3> kQualities{{
	{.name = "low", .resolution = 96, .cacheWarmRayCount = 1, .gatherStride = 4, .rayBudget = 250000, .emitterStride = 8},
	{.name = "medium", .resolution = 128, .cacheWarmRayCount = 4, .gatherStride = 4, .rayBudget = 500000, .emitterStride = 4},
	{.name = "high", .resolution = 128, .cacheWarmRayCount = 4, .gatherStride = 2, .rayBudget = 500000, .emitterStride = 4},
}};
// the quality in effect for a setting (0: the rendering's quality's, level, see quality::LevelOf; else an index of
// kQualities plus one)
[[nodiscard]] constexpr const Quality& QualityOf(uint8_t setting, uint8_t level)
{
	return kQualities[quality::PresetOf(setting, level, kQualities.size())];
}

// a level's voxels per axis, of a volume of size voxels: rounded up, so that it covers all of it (as GiLevelVoxels)
[[nodiscard]] inline glm::uvec3 LevelVoxels(const glm::uvec3& size, uint32_t level)
{
	return glm::max((size + glm::uvec3((1U << level) - 1U)) >> level, glm::uvec3(1));
}

// a volume of size voxels from origin, and its probes: one every probeSpacing voxels. the counts are what the
// buffers hold for it: voxels (and as many texels in each radiance buffer, see GiData::voxelFirst), probes and
// flags (see GiData::flagFirst); its GiData's offsets are after first's
// counts (a clip before it in the buffers; the probes' halves and the rays' offsets are the renderer's, see
// GiData::probeFirst). origin is a whole number of voxels from anchor, the clipmap's corner
struct Layout
{
	GiData data{};
	uint32_t voxelCount = 0;
	uint32_t probeCount = 0;
	uint32_t flagCount = 0;
};
[[nodiscard]] Layout MakeLayout(
	const glm::vec3& origin, float voxelSize, const glm::uvec3& size, uint32_t probeSpacing, const Layout& first, const glm::vec3& anchor);

// a view's eye and how far it looks along where it looks (see FrameInputs::lookDistances), which its finer clips are
// centered ahead of
struct Eye
{
	glm::vec3 eye{0.0F};
	glm::vec3 look{0.0F};
};

// the clipmap (see SHADER_TYPES_GI_CLIP_COUNT): levelCount levels of volumes, finest first, of the voxel counts of the last,
// which is over bounds with at most resolution voxels along its longest axis (cubes) and a voxel of margin; each level
// before it of voxels half the size of the next, a clip per eye (split screen's views, all of a level's before the
// next's), centered ahead of the eye along its look by lookAhead of its half size at most (snapped to its probes' grid,
// kept inside the last). the clips' slabs of the resolve's volumes go along z, in columns along x where they would pass
// maxVolumeSide texels (the device's largest 3D image). total holds the counts of all (its data is unused)
struct Clipmap
{
	std::vector<Layout> clips;
	Layout total;
};
[[nodiscard]] Clipmap MakeClipmap(
	const Bounds3f& bounds,
	std::span<const Eye> eyes,
	float lookAhead,
	uint32_t resolution,
	uint32_t levelCount,
	uint32_t probeSpacing,
	uint32_t maxVolumeSide);

// the lights (as the shader sees them) that may reach each cell of the volume's SHADER_TYPES_GI_LIGHT_GRID^3: per cell
// its first index and count (pairs of uints), and the indices. a directional light reaches every cell, a point or spot
// light those its reach's sphere (see LightReach) touches, one without a range as far as the volume's farthest corner
struct LightCells
{
	std::vector<uint32_t> ranges;
	std::vector<uint32_t> indices;
};
[[nodiscard]] LightCells BinLights(const GiData& data, std::span<const LightData> lights);
// each clip's cells after the one before's (GiData::lightCellFirst, which it sets), their indices after its indices
[[nodiscard]] LightCells BinLights(std::span<GiData> clips, std::span<const LightData> lights);

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::gi
