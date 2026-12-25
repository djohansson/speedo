#include "renderer.h"

#include <gfx/entrypoints.h>
#include <gfx/model.h>
#include <gfx/rayquerywatch.h>

#include <core/assert.h>
#include <core/file.h>
#include <core/math.h>
#include <core/profiling.h>

#include <glm/glm.hpp>
#include <glm/gtc/type_ptr.hpp>

#include <algorithm>
#include <bit>
#include <atomic>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <numeric>
#include <optional>
#include <print>
#include <ranges>
#include <string_view>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

namespace renderer
{

// within the push constants every Vulkan device holds (maxPushConstantsSize is at least 128)
static_assert(sizeof(PushConstants) <= 128);

[[nodiscard]] uint64_t PixelCount(Extent2d extent)
{
	return std::max<uint64_t>(static_cast<uint64_t>(extent.width) * extent.height, 1);
}

[[nodiscard]] uint32_t OitNodeCapacity(Extent2d extent)
{
	return static_cast<uint32_t>(std::min<uint64_t>(PixelCount(extent) * SHADER_TYPES_OIT_NODES_PER_PIXEL, SHADER_TYPES_OIT_NONE - 1));
}

// the fog near the ground as AerialPerspectiveData::fog has it: its extinction at the ground (per km, Koschmieder's 3.912
// over its visibility) and its scale height (km), and its banks' mean (their extinction within a bank times the share of
// the ground they cover, and their scale height); none where the air isn't drawn
[[nodiscard]] std::array<float, 4> FogData(const FrameInputs& frame)
{
	if (!frame.aerialPerspective || !(frame.fogVisibility > 0.0F) || !(frame.fogHeight > 0.0F))
		return {0.0F, 1.0F, 0.0F, 1.0F};
	bool banks = frame.fogBankVisibility > 0.0F && frame.fogBankHeight > 0.0F;
	return {
		3.912F / frame.fogVisibility,
		frame.fogHeight * 1e-3F,
		banks ? 3.912F / frame.fogBankVisibility * std::clamp(frame.fogBankCoverage, 0.0F, 1.0F) : 0.0F,
		banks ? frame.fogBankHeight * 1e-3F : 1.0F};
}

// whether the frame has clouds (AerialPerspectiveData::clouds): on, where the physical sky lights the scene and its air is
// drawn
[[nodiscard]] bool Clouds(const FrameInputs& frame)
{
	return frame.aerialPerspective && frame.skyLighting && frame.cloudCoverage > 0.0F && frame.cloudThickness > 0.0F && frame.cloudVisibility > 0.0F;
}

// what the clouds' shadow on the scene and their light in the environment are by, for the indirect lighting, whose voxels
// keep the sun's light as it was when they were last lit and whose cache its rays' sky (see Renderer::myGiCloudShadow):
// whether they cast a shadow, and the clouds' settings; nothing where there are none. not where the wind has taken
// them: their drift is followed by how much it changes the shadow (see Renderer::myCloudShadowRate)
[[nodiscard]] std::array<float, 12> GiCloudShadow(const FrameInputs& frame)
{
	if (!Clouds(frame))
		return {};
	return {frame.cloudShadows ? 2.0F : 1.0F,
			frame.cloudCoverage,
			frame.cloudBase,
			frame.cloudThickness,
			frame.cloudVisibility,
			frame.cloudShape.x,
			frame.cloudShape.y,
			frame.cloudShape.z,
			frame.cloudShape.w,
			frame.cloudDetail.x,
			frame.cloudDetail.y,
			frame.cloudDetail.w};
}

// the clouds' shadow's drift (see Renderer::myCloudShadowRate, the mean change of the shadow near the eye a frame): the
// updates what holds the scene's light as a whole may hold while it changes (the world cache's window), those in which
// it changes by kCloudShadowFollowChange of the air's
// light (a tenth, on average: one cloud's edge crossing the ground about the eye at 10 m/s changes it by that in ten
// seconds, a storm's clouds in one), and how much of a change lights the indirect lighting's static voxels again (a
// five-hundredth: with that edge, every quarter second)
constexpr float kCloudShadowFollowChange = 0.1F;
constexpr float kCloudShadowRelightChange = 0.002F;
constexpr uint32_t kCloudShadowWindowMost = 0xFFFFU;
constexpr uint32_t kCloudShadowWindowLeast = 256; // (as the surface cache's entries': see GiCacheUpdate)
[[nodiscard]] uint32_t CloudShadowWindow(float rate)
{
	return rate * static_cast<float>(kCloudShadowWindowMost) > kCloudShadowFollowChange ? static_cast<uint32_t>(kCloudShadowFollowChange / rate)
																						 : kCloudShadowWindowMost;
}

// the aerial perspective's images' names (gAerialPerspective's)
constexpr std::array<std::string_view, 3> kAerialPerspectiveNames{"Aerial Perspective Light", "Aerial Perspective Transmittance", "Aerial Perspective Air Light"};
// how much of its history a slice of the volume keeps each frame (see AerialPerspectiveData::historyBlend)
constexpr float kAerialPerspectiveHistoryBlend = 0.9F;
// and a cell of the fog's near volume (see AerialPerspectiveData::fogHistoryBlend)
constexpr float kFogHistoryBlend = 0.95F;
// the fog's visibility at the ground (km) at which its near volume is made, and below: in a thinner fog its light within the
// scene's reach is a few percent of what is seen, the aerial perspective's volume holds it as well (the quick tier's
// captures in the default haze, 30 km, the same with it or without), and the near volume took 0.91 ms of Bistro's night at
// 2560x1440 there for nothing to show (2.42 before its emitters were sampled by the fog's density)
constexpr float kFogVolumeVisibility = 10.0F;
// the share of a frame's tiles with something drawn without a material with an extended layer from which sorting the
// tiles pays (see ComputeMainVisibilityClassify): at 1080p it costs 0.05 to 0.07 ms, and the specialized kernel saves
// 0.38 ms on a frame of them (VisibilityTiers, nearly every tile plain). below it the generic kernel shades every tile,
// and sorts them every
// kVisibilityRecountFrameCount-th frame anyway, to count them again
constexpr float kVisibilityTieredShare = 0.125F;
constexpr uint64_t kVisibilityRecountFrameCount = 16;
// the bytes of a page of the cache in each of its buffers (a uint4 of a block's 64 entries: see GiCacheStore), and the pages and records its
// pools grow by at least
constexpr uint64_t kGiCachePageSize = 64 * 4 * sizeof(uint32_t);
// (a page of a filter pass's records in each of their buffers: a uint4 a voxel, see GiCacheStoreTap)
constexpr uint64_t kGiCacheRecordPageSize = 64 * 4 * sizeof(uint32_t);
constexpr uint32_t kGiCachePageStep = 1024;
// the frames after a reset of the indirect lighting before its voxels take the probes' light (see InternalPlanGi), and
// where the rays trace the triangles, whose probes' depth maps aren't provisional
constexpr uint32_t kGiBounceDelayFrameCount = 32;
constexpr uint32_t kGiBounceDelayTracedFrameCount = 4;
// the updates after a clip's surface cache starts over (a load, the lights changed at once) during which it is cold:
// every block traced and filtered as if a lookup read it, and every clip updated every frame (see InternalPlanGi)
constexpr uint32_t kGiCacheColdFrameCount = 96;
// the frames after the surface cache starts over during which it traces 4 rays a voxel (see cacheRayCount in InternalPlanGi)
constexpr uint32_t kGiCacheWarmFrameCount = 256;
// the updates after the surface cache starts over after which it is settled, its voxels tracing every other update or
// less often where nothing moves (see GiData::cacheSettled, GiCachePeriod; SPEEDO_GI_CACHE_SETTLED_FRAMES): twice a
// window of 1024, which the time limit fills by then (a longer window, the default 4096, goes on filling at the settled
// rates)
constexpr uint32_t kGiCacheSettledUpdateCount = 2048;
// the frames after lights last changed gradually (see Renderer::myGiLightsGradual) for which the surface cache samples
// as where something moves, so that it follows them: about a second
constexpr uint32_t kGiLightsFollowFrameCount = 64;
// over how many of a clip's updates a gradual change of the lights relights its static voxels, a share of them each
// (see GiClipClock::relightPhase; SPEEDO_GI_RELIGHT_PHASE_COUNT, 1 for all at once): the sun moving every frame (600x)
// lit every voxel of every clip every frame, the shadow rays of GI Light Static most of what the time lapse cost
constexpr uint32_t kGiRelightPhaseCount = 4;

// at most: the main list's early and late jobs, the transmissive and the scatter lists' per main view, and the shadow
// list's early and late per shadow view
constexpr uint32_t kCullJobCount = (5 * SHADER_TYPES_VIEW_COUNT) + (2 * SHADER_TYPES_SHADOW_VIEW_COUNT);
constexpr uint32_t kCullViewCount = SHADER_TYPES_VIEW_COUNT + SHADER_TYPES_SHADOW_VIEW_COUNT;

// what Main draws of the main list where the visibility buffer's shading shades its opaque triangles (see
// ComputeMainVisibility): the rest, blended triangles, points and lines
[[nodiscard]] bool VisibilityUnshaded(const DrawItem& item) noexcept
{
	return item.variant.depthTest != DepthTest::kEqual || item.variant.topology != PrimitiveTopology::kTriangleList;
}

} // namespace renderer

// what the main pass's shading is specialized without where the frame is set as it is by default (see
// Renderer::myShadingSkipped): the world cache's lookups and the debug views
constexpr uint16_t kShadingSkipped = SHADER_TYPES_LAYERS_WORLD | SHADER_TYPES_LAYERS_DEBUG;
// the hit test GI Near's kernel is specialized without while its rays are the final gather's (see GiData::nearGather):
// the voxels beside looked at. far more of its hits than the near field's are where things are small, and looking beside
// was over half of them: on the Apple M4 Pro (Metal, hardware ray queries, 2560x1440 balanced, the glTF research set)
// GI Near 12.1 ms a frame for 5.4 in classroom, 4.2 for 2.8 in living-room and 2.4 for 1.8 in the bathroom, their
// pictures 0.6 to 1.5 of 255 from the gather's with it. the near field's rays keep it (it saves them nothing)
constexpr uint16_t kGatherHitSkipped = SHADER_TYPES_LAYERS_HIT_BESIDE;

namespace
{

// the hit tests a kernel's pipeline is specialized without (SHADER_TYPES_LAYERS_HIT_*; see GiHitVoxel), as a variable
// names them: far-side, apart, beside, coarser, separated by commas or plus signs. none where it isn't set
[[nodiscard]] uint16_t HitTestsSkipped(const char* variable)
{
	const char* value = std::getenv(variable);
	if (value == nullptr)
		return 0;
	static constexpr std::array kTests{
		std::pair{std::string_view("far-side"), uint16_t{SHADER_TYPES_LAYERS_HIT_FAR_SIDE}},
		std::pair{std::string_view("apart"), uint16_t{SHADER_TYPES_LAYERS_HIT_APART}},
		std::pair{std::string_view("beside"), uint16_t{SHADER_TYPES_LAYERS_HIT_BESIDE}},
		std::pair{std::string_view("coarser"), uint16_t{SHADER_TYPES_LAYERS_HIT_COARSER}}};
	uint16_t skipped = 0;
	for (std::string_view rest(value); !rest.empty();)
	{
		auto end = rest.find_first_of(",+");
		auto name = rest.substr(0, end);
		rest = end == std::string_view::npos ? std::string_view() : rest.substr(end + 1);
		if (name.empty())
			continue;
		auto test = std::ranges::find(kTests, name, [](const auto& entry) { return entry.first; });
		if (test != kTests.end())
			skipped |= test->second;
		else
			std::println("{}: no hit test is named {} (far-side, apart, beside, coarser)", variable, name);
	}
	return skipped;
}

// each pass's (SPEEDO_GI_HIT_SKIP: the probes' and the surface cache's rays, the GI pass's trace and traced resolve;
// SPEEDO_GI_NEAR_HIT_SKIP: the near field's and the final gather's, GI Near; SPEEDO_REFLECTION_HIT_SKIP: the Reflection
// Trace pass's hits; SPEEDO_FRAGMENT_HIT_SKIP: the fragments' traced rays' hits, the main pass's pipelines)
struct HitTestsSkippedByPass
{
	uint16_t gi = 0;
	uint16_t giNear = 0; // (not near: windows.h defines it away)
	uint16_t reflection = 0;
	uint16_t fragment = 0;
};

[[nodiscard]] HitTestsSkippedByPass HitTestsSkippedOfPasses()
{
	return {
		.gi = HitTestsSkipped("SPEEDO_GI_HIT_SKIP"),
		.giNear = HitTestsSkipped("SPEEDO_GI_NEAR_HIT_SKIP"),
		.reflection = HitTestsSkipped("SPEEDO_REFLECTION_HIT_SKIP"),
		.fragment = HitTestsSkipped("SPEEDO_FRAGMENT_HIT_SKIP")};
}

} // namespace

std::vector<ComputePipelineVariant> Renderer::ComputePipelineVariants(uint32_t entryPointCount)
{
	using namespace renderer;

	std::vector<ComputePipelineVariant> variants;
	for (uint32_t entryPointIt = 0; entryPointIt < entryPointCount; entryPointIt++)
		variants.push_back(ComputePipelineVariant{.entryPoint = static_cast<uint16_t>(entryPointIt)});
	variants.push_back(KernelVariant(MainKernel::kMainVisibility, SHADER_TYPES_LAYERS_EXTENDED));
	variants.push_back(KernelVariant(MainKernel::kReflectionTrace, SHADER_TYPES_LAYERS_GLASS));
	// and without what a frame as it is set leaves unused (myShadingSkipped, myResolveSkipped): every value a frame
	// may dispatch, so that none is made in the middle of one (some the same where the shaders are compiled without fewer
	// of the groups: gfx::Specialization)
	// (the Reflection Trace pass's without every glass surface's reflection, where it is off: myVisibilityNoGlass)
	variants.push_back(KernelVariant(MainKernel::kReflectionTrace, SHADER_TYPES_LAYERS_GLASS_REFLECTIONS));
	// (each with the clouds' lookups and without them, where there are none: myCloudsSkipped; the main pass's shading
	// each with the sea's code and without it, where the model doesn't stand on the ocean, SHADER_TYPES_LAYERS_OCEAN, and
	// with it without its mirror, where the caustics above are off, SHADER_TYPES_LAYERS_OCEAN_MIRROR)
	for (uint16_t clouds : {uint16_t{0}, uint16_t{SHADER_TYPES_LAYERS_CLOUDS}})
	{
		for (uint16_t layers : {uint16_t{0}, uint16_t{SHADER_TYPES_LAYERS_EXTENDED}})
			for (uint16_t ocean : {uint16_t{0}, uint16_t{SHADER_TYPES_LAYERS_OCEAN}, uint16_t{SHADER_TYPES_LAYERS_OCEAN_MIRROR}})
			{
				variants.push_back(KernelVariant(MainKernel::kMainVisibility, static_cast<uint16_t>(layers | kShadingSkipped | clouds | ocean)));
				if (clouds != 0 || ocean != 0)
					variants.push_back(
						KernelVariant(MainKernel::kMainVisibility, static_cast<uint16_t>(layers | clouds | ocean)));
			}
		if (clouds != 0)
			for (uint16_t glass : {uint16_t{0}, uint16_t{SHADER_TYPES_LAYERS_GLASS}, uint16_t{SHADER_TYPES_LAYERS_GLASS_REFLECTIONS}})
				variants.push_back(KernelVariant(MainKernel::kReflectionTrace, static_cast<uint16_t>(glass | clouds)));
	}
	for (uint16_t skipped : {SHADER_TYPES_LAYERS_WORLD, SHADER_TYPES_LAYERS_EMITTERS, SHADER_TYPES_LAYERS_WORLD | SHADER_TYPES_LAYERS_EMITTERS})
		variants.push_back(KernelVariant(MainKernel::kGiResolveTraced, skipped));
	// (and the indirect lighting's trace and traced resolve without the clouds' lookups, where there are none)
	variants.push_back(KernelVariant(MainKernel::kGiTrace, SHADER_TYPES_LAYERS_CLOUDS));
	for (uint16_t skipped : {0U, SHADER_TYPES_LAYERS_WORLD, SHADER_TYPES_LAYERS_EMITTERS, SHADER_TYPES_LAYERS_WORLD | SHADER_TYPES_LAYERS_EMITTERS})
		variants.push_back(
			KernelVariant(MainKernel::kGiResolveTraced, static_cast<uint16_t>(skipped | SHADER_TYPES_LAYERS_CLOUDS)));
	// and without the hit tests a pass is set to do without (myGiHitSkipped and its like): the same kernels again
	auto hits = HitTestsSkippedOfPasses();
	if (hits.gi != 0)
	{
		for (uint16_t clouds : {uint16_t{0}, uint16_t{SHADER_TYPES_LAYERS_CLOUDS}})
		{
			variants.push_back(KernelVariant(MainKernel::kGiTrace, static_cast<uint16_t>(hits.gi | clouds)));
			for (uint16_t skipped :
				 {0U, SHADER_TYPES_LAYERS_WORLD, SHADER_TYPES_LAYERS_EMITTERS, SHADER_TYPES_LAYERS_WORLD | SHADER_TYPES_LAYERS_EMITTERS})
				variants.push_back(KernelVariant(MainKernel::kGiResolveTraced, static_cast<uint16_t>(skipped | hits.gi | clouds)));
		}
	}
	// (GI Near's without what the final gather's rays do without too, kGatherHitSkipped)
	variants.push_back(KernelVariant(MainKernel::kGiNear, static_cast<uint16_t>(hits.giNear | kGatherHitSkipped)));
	if (hits.giNear != 0)
		variants.push_back(KernelVariant(MainKernel::kGiNear, hits.giNear));
	if (hits.reflection != 0)
		for (uint16_t clouds : {uint16_t{0}, uint16_t{SHADER_TYPES_LAYERS_CLOUDS}})
			for (uint16_t glass : {uint16_t{0}, uint16_t{SHADER_TYPES_LAYERS_GLASS}, uint16_t{SHADER_TYPES_LAYERS_GLASS_REFLECTIONS}})
				variants.push_back(KernelVariant(MainKernel::kReflectionTrace, static_cast<uint16_t>(glass | hits.reflection | clouds)));
	return variants;
}

Renderer::Renderer(Device& device, RenderOutput& output)
	: myRenderOutput(output)
{
	using namespace renderer;

	// (read before the passes, which ask for the compute queue by it)
	myAsyncComputeWork = device.GetLimits().asyncComputeWork;

	// linear: shading and blending happen in linear space, and ComputeMain applies the srgb curve when it copies the
	// result to the swapchain
	myColor = myGraph.CreateImage({.name = "Main Color", .format = Format::kR16G16B16A16Sfloat});
	myPrepassNormal = myGraph.CreateImage({.name = "Prepass Normal", .format = Format::kR8G8B8A8Unorm});
	// where each pixel's point was in the last frame, in the render target's pixels from it (see FragmentPrepass)
	myPrepassMotion = myGraph.CreateImage({.name = "Prepass Motion", .format = Format::kR16G16Sfloat});
	if (const char* visibility = std::getenv("SPEEDO_VISIBILITY_BUFFER"); visibility != nullptr)
		myVisibilityBuffer = std::string_view(visibility) != "0";
	// each pixel's draw record, and its triangle and instance, for the visibility buffer's shading (see FragmentPrepass),
	// and its tiles sorted by the kernel that shades them (see gVisibilityTiles: two lists of them, and their indirect
	// dispatches' thread group counts)
	if (myVisibilityBuffer)
	{
		myPrepassVisibility = myGraph.CreateImage({.name = "Prepass Visibility", .format = Format::kR32G32Uint});
		myVisibilityTiles = myGraph.CreateBuffer(
			{.name = "Visibility Tiles",
			 .sizeOf = [](Extent2d extent)
			 {
				 auto tiles = [](uint32_t pixels) { return (pixels + SHADER_TYPES_VISIBILITY_TILE_SIZE - 1) / SHADER_TYPES_VISIBILITY_TILE_SIZE; };
				 return (6 + (2 * static_cast<uint64_t>(tiles(extent.width)) * tiles(extent.height))) * sizeof(uint32_t);
			 }});
	}
	myShadowRaw = myGraph.CreateImage({.name = "Shadow Raw", .format = Format::kR8G8B8A8Unorm});
	myShadowBlocker = myGraph.CreateImage({.name = "Shadow Blocker", .format = Format::kR16G16B16A16Sfloat});
	myShadowRows = myGraph.CreateImage({.name = "Shadow Rows", .format = Format::kR8G8B8A8Unorm});
	myShadowMask = myGraph.CreateImage({.name = "Shadow Mask", .format = Format::kR8G8B8A8Unorm});
	// the indirect lighting's near field (see SHADER_TYPES_GI_NEAR_RAW_TEXTURE)
	myGiNearRaw = myGraph.CreateImage({.name = "GI Near Raw", .format = Format::kR16G16B16A16Sfloat});
	myGiNearRows = myGraph.CreateImage({.name = "GI Near Rows", .format = Format::kR16G16B16A16Sfloat});
	myGiNear = myGraph.CreateImage({.name = "GI Near", .format = Format::kR16G16B16A16Sfloat});
	myGiNearFarRaw = myGraph.CreateImage({.name = "GI Near Far Raw", .format = Format::kR16G16B16A16Sfloat});
	myGiNearFarRows = myGraph.CreateImage({.name = "GI Near Far Rows", .format = Format::kR16G16B16A16Sfloat});
	// with the final gather, which accumulates its rays before it filters them (see ginear.slang's GiNearAccumulated): what
	// the main pass shows of it and the far light's history, two of each by the frame's parity, and how the frame's rays
	// changed the histories at the traced pixels (see SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE)
	for (uint32_t parityIt = 0; parityIt < myGiNearShown.size(); parityIt++)
	{
		myGiNearShown[parityIt] = myGraph.CreateImage({.name = std::format("GI Near Shown {}", parityIt), .format = Format::kR16G16B16A16Sfloat, .persistent = true});
		myGiNearFarHistory[parityIt] =
			myGraph.CreateImage({.name = std::format("GI Near Far History {}", parityIt), .format = Format::kR16G16B16A16Sfloat, .persistent = true});
	}
	myGiNearChange = myGraph.CreateImage({.name = "GI Near Change", .format = Format::kR16G16B16A16Sfloat});
	myGiNearFarChange = myGraph.CreateImage({.name = "GI Near Far Change", .format = Format::kR16G16B16A16Sfloat});
	myGiNearFarShareRows = myGraph.CreateImage({.name = "GI Near Far Share Rows", .format = Format::kR16G16Sfloat}); // (and the frames the taps hold)
	// its filter's guide, kept for the frame after, and the rows of what it is made of (see SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE)
	myGiNearGuide = myGraph.CreateImage({.name = "GI Near Guide", .format = Format::kR16Sfloat, .persistent = true});
	myGiNearGuideRows = myGraph.CreateImage({.name = "GI Near Guide Rows", .format = Format::kR16G16B16A16Sfloat});
	myGiNearGuideShareRows = myGraph.CreateImage({.name = "GI Near Guide Share Rows", .format = Format::kR16Sfloat});
	// (and with the rays resampled, how far what moves moved and the share of the rays known, for the reuse pass)
	myGiNearGuideLast = myGraph.CreateImage({.name = "GI Near Guide Last", .format = Format::kR16G16B16A16Sfloat});
	// what the filter reads at its taps, packed at a stride of 2 or 4 (see SHADER_TYPES_GI_NEAR_SURFACE_TEXTURE)
	myGiNearSurface = myGraph.CreateImage({.name = "GI Near Surface", .format = Format::kR32G32B32A32Sfloat, .downscale = 2});
	// the resampled rays' reservoirs, a texel a square of traced pixels (at a stride of 2 or 4: see GiNearRestir)
	for (uint32_t reservoirIt = 0; reservoirIt < myGiNearReservoir.size(); reservoirIt++)
		myGiNearReservoir[reservoirIt] = myGraph.CreateImage(
			{.name = std::format("GI Near Reservoir {}", reservoirIt), .format = Format::kR32G32B32A32Sfloat, .downscale = 2, .persistent = true});
	// and the lookups' sides (see SHADER_TYPES_GI_SIDES_TEXTURE)
	myGiSides = myGraph.CreateImage({.name = "GI Sides", .format = Format::kR32G32Sfloat});
	for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
	{
		myGiNearHistory[historyIt] = myGraph.ImportImage(std::format("GI Near History {}", historyIt));
		myGiSidesHistory[historyIt] = myGraph.ImportImage(std::format("GI Sides History {}", historyIt));
		myGiNearHistoryDistance[historyIt] = myGraph.ImportImage(std::format("GI Near History Distance {}", historyIt));
	}
	// the traced glossy reflections (see SHADER_TYPES_REFLECTION_RAW_TEXTURE): the visibility buffer's shading's
	if (myVisibilityBuffer)
	{
		myReflectionRaw = myGraph.CreateImage({.name = "Reflection Raw", .format = Format::kR16G16B16A16Sfloat});
		myReflectionWeight = myGraph.CreateImage({.name = "Reflection Weight", .format = Format::kR16G16B16A16Sfloat});
		myReflectionRows = myGraph.CreateImage({.name = "Reflection Rows", .format = Format::kR16G16B16A16Sfloat});
		myReflectionFiltered = myGraph.CreateImage({.name = "Reflection Filtered", .format = Format::kR16G16B16A16Sfloat});
		// the direction and the lobe's normal, octahedral at 32 bits (see TracedReflectionRecord)
		myReflectionRay = myGraph.CreateImage({.name = "Reflection Ray", .format = Format::kR32G32B32A32Sfloat});
		myReflectionCoat = myGraph.CreateImage({.name = "Reflection Coat", .format = Format::kR16G16B16A16Sfloat});
		// the pixels the Reflection Trace pass traces (gReflectionList, see ComputeReflectionList): at most every pixel, at
		// a ray every pixel
		myReflectionList = myGraph.CreateBuffer(
			{.name = "Reflection List",
			 .sizeOf = [](Extent2d extent) { return (SHADER_TYPES_REFLECTION_LIST_FIRST_PIXEL_WORD + PixelCount(extent)) * sizeof(uint32_t); }});
		for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
		{
			myReflectionHistory[historyIt] = myGraph.ImportImage(std::format("Reflection History {}", historyIt));
			myReflectionSurface[historyIt] = myGraph.ImportImage(std::format("Reflection Surface {}", historyIt));
		}
	}
	// emissive surfaces as lights (see SHADER_TYPES_EMITTER_RAW_TEXTURE): a texel per traced pixel (every stride-th each way,
	// SPEEDO_EMITTER_STRIDE: 1, 2, 4 or 8; unset, the indirect lighting's quality's, see SetEmitterStride): its light,
	// filtered along rows and columns, and its surface; per pixel, the light over frames and its surface; and the
	// reservoirs (see Resize)
	if (const char* stride = std::getenv("SPEEDO_EMITTER_STRIDE"); stride != nullptr && *stride != '\0')
		myEmitterStride = myEmitterStrideAsked = std::bit_floor(std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(stride, nullptr, 10)), 1U, 8U));
	myEmitterRaw = myGraph.CreateImage({.name = "Emitter Raw", .format = Format::kR16G16B16A16Sfloat, .downscale = myEmitterStride});
	myEmitterRows = myGraph.CreateImage({.name = "Emitter Rows", .format = Format::kR16G16B16A16Sfloat, .downscale = myEmitterStride});
	myEmitterFiltered = myGraph.CreateImage({.name = "Emitter Filtered", .format = Format::kR16G16B16A16Sfloat, .downscale = myEmitterStride});
	myEmitterCausticLight = myGraph.CreateImage({.name = "Emitter Caustic Light", .format = Format::kR16G16B16A16Sfloat});
	for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
	{
		myEmitterHistory[historyIt] = myGraph.ImportImage(std::format("Emitter History {}", historyIt));
		myEmitterSurfaces[historyIt] = myGraph.ImportImage(std::format("Emitter Surface {}", historyIt));
		myEmitterPixelSurfaces[historyIt] = myGraph.ImportImage(std::format("Emitter Pixel Surface {}", historyIt));
		myEmitterSpecular[historyIt] = myGraph.ImportImage(std::format("Emitter Specular {}", historyIt));
	}
	myEmitterReservoirs = myGraph.ImportBuffer("Emitter Reservoirs");
	myEmitterCausticCells = myGraph.ImportBuffer("Emitter Caustic Cells");
	// the aerial perspective's volume (see AerialPerspectiveData): its in-scattering, its transmittance and the air's
	// in-scattering alone (see AerialPerspectiveAirAt), and its history (gAerialPerspectiveHistory, see
	// ComputeAerialPerspective: each slice's light per meter and the fog's share of it, kept over frames, the frame's and
	// the last's, AerialPerspectiveData::historySlot, of the first SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT
	// slices), made for the frame's views (InternalFitVolumes); the light's in three floats in 32 bits where the device
	// writes them so (rhi::FormatFeature::kStorageWrite)
	myAerialPerspectiveLightFormat = device.FindSupportedFormat(
		std::array{Format::kB10G11R11UfloatPack32, Format::kR16G16B16A16Sfloat}, ImageTiling::kOptimal, FormatFeature::kSampled | FormatFeature::kStorageWrite);
	ENSUREF(myAerialPerspectiveLightFormat != Format::kUndefined, "the device writes neither B10G11R11 nor R16G16B16A16 images without a format");
	for (uint32_t volumeIt = 0; volumeIt < myAerialPerspectiveImages.size(); volumeIt++)
		myAerialPerspective[volumeIt] = myGraph.ImportImage(std::string(renderer::kAerialPerspectiveNames[volumeIt]));
	for (uint32_t historyIt = 0; historyIt < myAerialPerspectiveHistoryImages.size(); historyIt++)
		myAerialPerspectiveHistory[historyIt] = myGraph.ImportImage(std::format("Aerial Perspective History {}", historyIt));
	// and what its shadows take of the backdrop (SHADER_TYPES_BACKDROP_SHADOWS_TEXTURE): a texel per cell, every split
	// view's stacked along y
	{
		ImageCreateDesc desc{device.CreateDeviceObjectCreateDesc("Backdrop Shadows")};
		desc.extent = {.width = SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, .height = SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT * SHADER_TYPES_SPLIT_VIEW_COUNT};
		desc.format = Format::kR16G16B16A16Sfloat;
		desc.tiling = ImageTiling::kOptimal;
		desc.usageFlags = ImageUsage::kStorage | ImageUsage::kSampled;
		desc.memoryFlags = MemoryProperty::kDeviceLocal;
		desc.imageAspectFlags = ImageAspect::kColor;
		desc.layout = ImageLayout::kUndefined;
		myBackdropShadowsImage.image = std::make_unique<Image>(std::move(desc));
		myBackdropShadowsImage.view = std::make_unique<ImageView>(ImageViewCreateDesc{
			device.CreateDeviceObjectCreateDesc("Backdrop Shadows View"), *myBackdropShadowsImage.image, Format::kR16G16B16A16Sfloat, ImageAspect::kColor});
		myBackdropShadows = myGraph.ImportImage("Backdrop Shadows");
	}
	// the fog's near volume (gFogVolume, see ComputeFogIntegrate) and its cells, the frame's and the last's (gFogScattering,
	// see ComputeFogScattering), made for the frame's views (InternalFitVolumes)
	myFogVolume = myGraph.ImportImage("Fog Volume");
	for (uint32_t cellsIt = 0; cellsIt < myFogScatteringImages.size(); cellsIt++)
		myFogScattering[cellsIt] = myGraph.ImportImage(std::format("Fog Scattering {}", cellsIt));
	// the clouds' noises (gCloudNoise: their shape's, their detail's, 3d) and their weather (2d), made by a kernel (see
	// ComputeCloudNoise), the frame's rays through them at a SHADER_TYPES_CLOUD_DOWNSCALE-th of its size (see ComputeClouds),
	// and their image at its size, the frame's and the last's (see ComputeCloudsResolve)
	auto createCloudImage = [&device](std::string_view name, Extent3d extent, Format format)
	{
		ImageCreateDesc desc{device.CreateDeviceObjectCreateDesc(name)};
		desc.extent = extent;
		desc.format = format;
		desc.tiling = ImageTiling::kOptimal;
		desc.usageFlags = ImageUsage::kStorage | ImageUsage::kSampled;
		desc.memoryFlags = MemoryProperty::kDeviceLocal;
		desc.imageAspectFlags = ImageAspect::kColor;
		desc.layout = ImageLayout::kUndefined;
		AerialPerspectiveVolume image;
		image.image = std::make_unique<Image>(std::move(desc));
		image.view = std::make_unique<ImageView>(ImageViewCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} View", name)), *image.image, format, ImageAspect::kColor});
		return image;
	};
	myCloudNoiseImages[0] = createCloudImage(
		"Cloud Shape",
		{.width = SHADER_TYPES_CLOUD_SHAPE_SIZE, .height = SHADER_TYPES_CLOUD_SHAPE_SIZE, .depth = SHADER_TYPES_CLOUD_SHAPE_SIZE},
		Format::kR8G8B8A8Unorm);
	myCloudNoiseImages[1] = createCloudImage(
		"Cloud Detail",
		{.width = SHADER_TYPES_CLOUD_DETAIL_SIZE, .height = SHADER_TYPES_CLOUD_DETAIL_SIZE, .depth = SHADER_TYPES_CLOUD_DETAIL_SIZE},
		Format::kR8G8B8A8Unorm);
	// (half floats: a cloud's height is the root of how far its heap rises over the coverage's cut, which 8 bits would step)
	myCloudWeatherImage = createCloudImage(
		"Cloud Weather", {.width = SHADER_TYPES_CLOUD_WEATHER_SIZE, .height = SHADER_TYPES_CLOUD_WEATHER_SIZE, .depth = 1}, Format::kR16G16B16A16Sfloat);
	// (and their shadow over the ground, a map per level about the eye: see ComputeCloudShadow)
	for (uint32_t levelIt = 0; levelIt < myCloudShadow.size(); levelIt++)
	{
		auto name = std::format("Cloud Shadow {}", levelIt);
		myCloudShadowImages[levelIt] =
			createCloudImage(name, {.width = SHADER_TYPES_CLOUD_SHADOW_SIZE, .height = SHADER_TYPES_CLOUD_SHADOW_SIZE, .depth = 1}, Format::kR16Sfloat);
		myCloudShadow[levelIt] = myGraph.ImportImage(name);
	}
	myCloudNoise[0] = myGraph.ImportImage("Cloud Shape");
	myCloudNoise[1] = myGraph.ImportImage("Cloud Detail");
	myCloudWeather = myGraph.ImportImage("Cloud Weather");
	// (their volume about the eye, its levels stacked along z: see ComputeCloudVolume)
	myCloudVolumeImage = createCloudImage(
		"Cloud Volume",
		{.width = SHADER_TYPES_CLOUD_VOLUME_SIZE,
		 .height = SHADER_TYPES_CLOUD_VOLUME_SIZE,
		 .depth = SHADER_TYPES_CLOUD_VOLUME_BAND_COUNT * SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT},
		Format::kR16G16B16A16Sfloat);
	myCloudVolume = myGraph.ImportImage("Cloud Volume");
	// (and in the environment: their map of the sky with its mips, a share of whose first level is made a frame, so kept,
	// and what they change of the environment's irradiance: see ComputeCloudEnvironment, ComputeCloudIrradiance)
	myCloudEnvironment = myGraph.CreateImage(
		{.name = "Cloud Environment",
		 .format = Format::kR16G16B16A16Sfloat,
		 .extent = {.width = SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE, .height = SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE},
		 .mipChain = true,
		 .persistent = true});
	// (and the fog's, a row per level below the last: see ComputeFogIrradiance)
	myIrradianceChangesImage =
		createCloudImage("Irradiance Changes", {.width = 9, .height = SHADER_TYPES_FOG_IRRADIANCE_LEVEL_COUNT, .depth = 1}, Format::kR32G32B32A32Sfloat);
	myIrradianceChanges = myGraph.ImportImage("Irradiance Changes");
	// (their light and what they let through, and their mean distance, which the image's history is reprojected by)
	myCloudRays[0] = myGraph.CreateImage({.name = "Cloud Rays", .format = Format::kR16G16B16A16Sfloat, .downscale = SHADER_TYPES_CLOUD_DOWNSCALE});
	myCloudRays[1] = myGraph.CreateImage({.name = "Cloud Ray Distances", .format = Format::kR32Sfloat, .downscale = SHADER_TYPES_CLOUD_DOWNSCALE});
	for (uint32_t cloudsIt = 0; cloudsIt < myClouds.size(); cloudsIt++)
		myClouds[cloudsIt] = myGraph.CreateImage({.name = std::format("Clouds {}", cloudsIt), .format = Format::kR16G16B16A16Sfloat, .persistent = true});
	// (the sea's path traced reference's image, each pixel's paths' mean and count: see ComputeOceanReference)
	myOceanReference = myGraph.CreateImage({.name = "Ocean Reference", .format = Format::kR16G16B16A16Sfloat, .persistent = true});
	// the ocean's (see OceanData, ocean.slang): its cascades' spectra and foam, kept (made here), the frame's transforms' fields
	// and its images' texels, and the cascades' images with their mips, kept for the next frame
	{
		constexpr uint64_t kTexelCount = uint64_t{SHADER_TYPES_OCEAN_SIZE} * SHADER_TYPES_OCEAN_SIZE;
		myOceanSpectrumBuffer = Buffer(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc("Ocean Spectrum"),
			SHADER_TYPES_OCEAN_CASCADE_COUNT * kTexelCount * 4 * sizeof(float),
			BufferUsage::kStorage,
			MemoryProperty::kDeviceLocal});
		myOceanSpectrum = myGraph.ImportBuffer("Ocean Spectrum");
		// (the frame's fields a cascade and the whitecaps' of the cascade the whitecap scale cuts in a cascade's place after
		// theirs, or the foam's steps' whitecaps' fields a cascade that breaks into foam)
		constexpr uint64_t kFftFieldCount = std::max(
			(SHADER_TYPES_OCEAN_CASCADE_COUNT + 1) * SHADER_TYPES_OCEAN_FIELD_COUNT,
			SHADER_TYPES_OCEAN_FOAM_STEP_COUNT * SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT * SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT);
		myOceanFft = myGraph.CreateBuffer({.name = "Ocean FFT", .size = kFftFieldCount * kTexelCount * 2 * sizeof(float)});
		for (uint32_t cascadeIt = 0; cascadeIt < SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT; cascadeIt++)
		{
			myOceanFoamBuffers[cascadeIt] = Buffer(BufferCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("Ocean Foam Texels {}", cascadeIt)),
				kTexelCount * 4 * sizeof(uint16_t),
				BufferUsage::kStorage | BufferUsage::kTransferSource,
				MemoryProperty::kDeviceLocal});
			myOceanFoamTexels[cascadeIt] = myGraph.ImportBuffer(std::format("Ocean Foam Texels {}", cascadeIt));
			myOceanFoamImages[cascadeIt] = myGraph.CreateImage(
				{.name = std::format("Ocean Foam {}", cascadeIt),
				 .format = Format::kR16G16B16A16Sfloat,
				 .extent = {.width = SHADER_TYPES_OCEAN_SIZE, .height = SHADER_TYPES_OCEAN_SIZE},
				 .mipChain = true,
				 .persistent = true});
		}
		// (each foam texel's last whitecap, kept with it)
		myOceanBreaksBuffer = Buffer(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc("Ocean Breaks"),
			SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT * kTexelCount * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kDeviceLocal});
		myOceanBreaks = myGraph.ImportBuffer("Ocean Breaks");
		// (its spray's: the bursts, their counts and their draw, its layer, and an instance's indices: two triangles a sprite)
		myOceanSpray = myGraph.CreateBuffer({.name = "Ocean Spray", .size = uint64_t{SHADER_TYPES_OCEAN_SPRAY_SLOT_COUNT} * sizeof(OceanSprayBurst)});
		myOceanSprayCounts = myGraph.CreateBuffer({.name = "Ocean Spray Counts", .size = SHADER_TYPES_OCEAN_SPRAY_COUNT_SIZE * sizeof(uint32_t)});
		myOceanSprayDraw = myGraph.CreateBuffer({.name = "Ocean Spray Draw", .size = SHADER_TYPES_OCEAN_SPRAY_DRAW_SIZE * sizeof(uint32_t)});
		myOceanSprayImages[0] = myGraph.CreateImage({.name = "Ocean Spray", .format = Format::kR16G16B16A16Sfloat});
		myOceanSprayImages[1] = myGraph.CreateImage({.name = "Ocean Spray Through", .format = Format::kR16Sfloat});
		{
			constexpr std::array<uint32_t, 6> kCorners{0, 1, 2, 2, 1, 3};
			std::array<uint32_t, kCorners.size() * SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES> indices{};
			for (uint32_t indexIt = 0; indexIt < indices.size(); indexIt++)
				indices[indexIt] = (4 * (indexIt / kCorners.size())) + kCorners[indexIt % kCorners.size()];
			myOceanSprayIndices = Buffer(BufferCreateDesc{
				device.CreateDeviceObjectCreateDesc("Ocean Spray Indices"), sizeof(indices), BufferUsage::kIndex, MemoryProperty::kHostVisible});
			auto memory = myOceanSprayIndices.Map();
			std::memcpy(memory.data(), indices.data(), sizeof(indices));
			myOceanSprayIndices.Flush(0, sizeof(indices));
			myOceanSprayIndices.Unmap();
		}
		// (its Ocean Light volume's: its levels' grids, its slices' images, blurred and as drawn, and its blur's buffers, sized
		// by its quality and the sides made, see InternalSizeOceanLight; its grid's cells' indices are made by Resize)
		{
			myOceanLightGrid = myGraph.CreateBuffer({.name = "Ocean Light Grid", .size = 1});
			// (the image: the light, and its mean over the waves' time, kept from frame to frame, see OceanLightMeansAfter)
			myOceanLightImage = myGraph.CreateImage(
				{.name = "Ocean Light", .format = Format::kR16G16Sfloat, .extent = {.width = 1, .height = 1}, .persistent = true});
			myOceanLightDrawn = myGraph.CreateImage({.name = "Ocean Light Drawn", .format = Format::kR16Sfloat, .extent = {.width = 1, .height = 1}});
			myOceanLightBlur = myGraph.CreateBuffer({.name = "Ocean Light Blur", .size = 1});
			myOceanLightTexels = myGraph.CreateBuffer({.name = "Ocean Light Texels", .size = 1});
			myOceanLightArgs = myGraph.CreateBuffer(
				{.name = "Ocean Light Args", .size = SHADER_TYPES_OCEAN_LIGHT_ARGS_WORD_COUNT * sizeof(uint32_t)});
			InternalSizeOceanLight();
		}
		for (uint32_t texelsIt = 0; texelsIt < myOceanTexels.size(); texelsIt++)
			myOceanTexels[texelsIt] = myGraph.CreateBuffer({.name = std::format("Ocean Texels {}", texelsIt), .size = kTexelCount * 4 * sizeof(uint16_t)});
		for (uint32_t imageIt = 0; imageIt < myOceanImages.size(); imageIt++)
			myOceanImages[imageIt] = myGraph.CreateImage(
				{.name = std::format("Ocean {}", imageIt),
				 .format = Format::kR16G16B16A16Sfloat,
				 .extent = {.width = SHADER_TYPES_OCEAN_SIZE, .height = SHADER_TYPES_OCEAN_SIZE},
				 .mipChain = true,
				 .persistent = true});
		// (the gpu's air at world's probes for the host, SPEEDO_AIR_DUMP's: see myAirDumpBuffers)
		if (const char* dump = std::getenv("SPEEDO_AIR_DUMP"); dump != nullptr && *dump != '\0')
			myAirDumpPath = dump;
		// (its displacements' texels for the host, SPEEDO_OCEAN_DUMP's)
		if (const char* dump = std::getenv("SPEEDO_OCEAN_DUMP"); dump != nullptr && *dump != '\0')
		{
			myOceanDumpPath = dump;
			for (uint32_t cascadeIt = 0; cascadeIt < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascadeIt++)
				myOceanDumpBuffers.emplace_back(BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc(std::format("Ocean Dump {}", cascadeIt)),
					kTexelCount * 4 * sizeof(uint16_t),
					BufferUsage::kTransferDestination,
					MemoryProperty::kHostVisible});
		}
	}
	// the sky's views from the eyes (see ComputeSkyEyeView): a table per split view, stacked along y
	{
		ImageCreateDesc desc{device.CreateDeviceObjectCreateDesc("Sky Eye View")};
		desc.extent = {.width = SHADER_TYPES_SKY_VIEW_WIDTH, .height = SHADER_TYPES_SKY_VIEW_HEIGHT * SHADER_TYPES_SPLIT_VIEW_COUNT};
		desc.format = Format::kR16G16B16A16Sfloat;
		desc.tiling = ImageTiling::kOptimal;
		desc.usageFlags = ImageUsage::kStorage | ImageUsage::kSampled;
		desc.memoryFlags = MemoryProperty::kDeviceLocal;
		desc.imageAspectFlags = ImageAspect::kColor;
		desc.layout = ImageLayout::kUndefined;
		mySkyEyeViewImage.image = std::make_unique<Image>(std::move(desc));
		mySkyEyeViewImage.view = std::make_unique<ImageView>(ImageViewCreateDesc{
			device.CreateDeviceObjectCreateDesc("Sky Eye View View"), *mySkyEyeViewImage.image, Format::kR16G16B16A16Sfloat, ImageAspect::kColor});
		mySkyEyeView = myGraph.ImportImage("Sky Eye View");
	}
	// the water's environment (see ComputeOceanEnvironment): a slice per depth of the diffuse light's tables, stacked along y
	{
		ImageCreateDesc desc{device.CreateDeviceObjectCreateDesc("Ocean Environment")};
		desc.extent = {.width = SHADER_TYPES_OCEAN_ENVIRONMENT_WIDTH, .height = SHADER_TYPES_OCEAN_ENVIRONMENT_HEIGHT * SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT};
		desc.format = Format::kR16G16B16A16Sfloat;
		desc.tiling = ImageTiling::kOptimal;
		desc.usageFlags = ImageUsage::kStorage | ImageUsage::kSampled;
		desc.memoryFlags = MemoryProperty::kDeviceLocal;
		desc.imageAspectFlags = ImageAspect::kColor;
		desc.layout = ImageLayout::kUndefined;
		myOceanEnvironmentImage.image = std::make_unique<Image>(std::move(desc));
		myOceanEnvironmentImage.view = std::make_unique<ImageView>(ImageViewCreateDesc{
			device.CreateDeviceObjectCreateDesc("Ocean Environment View"), *myOceanEnvironmentImage.image, Format::kR16G16B16A16Sfloat, ImageAspect::kColor});
		myOceanEnvironment = myGraph.ImportImage("Ocean Environment");
	}
	// the pixels whose shadows the atlas isn't sure of, for the rays (gShadowTraceList: a count, then a pixel each)
	myShadowTraceList = myGraph.CreateBuffer(
		{.name = "Shadow Trace List", .sizeOf = [](Extent2d extent) { return (PixelCount(extent) + 1) * sizeof(uint32_t); }});
	// and the 8x8 tiles within the filter's reach of them (gShadowTraceTiles), which the Shadow Denoise filters
	myShadowTraceTiles = myGraph.CreateBuffer(
		{.name = "Shadow Trace Tiles",
		 .sizeOf = [](Extent2d extent)
		 { return static_cast<uint64_t>((extent.width + 7) / 8) * ((extent.height + 7) / 8) * sizeof(uint32_t); }});
	myDepth = myGraph.CreateImage(
		{.name = "Main Depth",
		 .format = device.FindSupportedFormat(
			 std::array{Format::kD32SfloatS8Uint, Format::kD24UnormS8Uint}, ImageTiling::kOptimal, FormatFeature::kDepthStencilAttachment),
		 .aspect = ImageAspect::kDepth | ImageAspect::kStencil});
	// the opaque scene with mips, which transmissive materials refract (SHADER_TYPES_TRANSMISSION_TEXTURE)
	myTransmission = myGraph.CreateImage({.name = "Transmission", .format = Format::kR16G16B16A16Sfloat, .mipChain = true});
	// and its pixels' surfaces (SHADER_TYPES_TRANSMISSION_SURFACE_TEXTURE)
	myTransmissionSurface = myGraph.CreateImage({.name = "Transmission Surface", .format = Format::kR32G32Sfloat});
	// the rough glass's light, which the transmissive phase's fragments write beside the color, and the last frame's,
	// which they average theirs with while nothing changes (see GlassLight)
	myGlassLight = myGraph.CreateImage({.name = "Glass Light", .format = Format::kR16G16B16A16Sfloat});
	myGlassHistory = myGraph.CreateImage({.name = "Glass History", .format = Format::kR16G16B16A16Sfloat, .persistent = true});
	// the light scattering materials diffuse into their volume, and the material (+ 1, 0 is none) in alpha, which the
	// main pass blurs over their surfaces (SHADER_TYPES_SCATTER_TEXTURE), and their depth (SHADER_TYPES_SCATTER_DEPTH_TEXTURE)
	myScatter = myGraph.CreateImage({.name = "Scatter", .format = Format::kR16G16B16A16Sfloat});
	myScatterDepth = myGraph.CreateImage({.name = "Scatter Depth", .format = Format::kD32Sfloat, .aspect = ImageAspect::kDepth});
	// and their multiscatter color, which the blur's profile is scaled by (SHADER_TYPES_SCATTER_ALBEDO_TEXTURE): srgb, for
	// the dark ones' precision
	myScatterAlbedo = myGraph.CreateImage({.name = "Scatter Albedo", .format = Format::kR8G8B8A8Srgb});
	// and the depth of their nearest back faces, which their thickness is measured by (SHADER_TYPES_SCATTER_BACK_DEPTH_TEXTURE)
	myScatterBackDepth = myGraph.CreateImage({.name = "Scatter Back Depth", .format = Format::kD32Sfloat, .aspect = ImageAspect::kDepth});
	// the scattering light blurred, with noise (SHADER_TYPES_SCATTER_NOISY_TEXTURE), and denoised
	// (SHADER_TYPES_SCATTER_LIGHT_TEXTURE), which the main pass adds
	myScatterNoisy = myGraph.CreateImage({.name = "Scatter Noisy", .format = Format::kR16G16B16A16Sfloat});
	myScatterLight = myGraph.CreateImage({.name = "Scatter Light", .format = Format::kR16G16B16A16Sfloat});
	// the ui's frosted panels' backdrop, before and after its blur along x (SHADER_TYPES_UI_BLUR_SOURCE_TEXTURE): the
	// frame's size (only the panels and the blur's reach around them are used), placed over the transients the frame is
	// done with by then
	myUiBlurSource = myGraph.CreateImage({.name = "UI Blur Source", .format = Format::kR16G16B16A16Sfloat, .outputSized = true});
	myUiBlurRows = myGraph.CreateImage({.name = "UI Blur Rows", .format = Format::kR16G16B16A16Sfloat, .outputSized = true});
	// temporal upscaling (FSR 3.1's, see upscale.slang): the frame's composite at the render size, the Upscale passes'
	// images of the frame, and what they keep from frame to frame (see myUpscaleImages). the composite persists: GI Near,
	// before the frame's is made, reads the last frame's, the light the scene's surfaces sent the eye (see GiData's
	// SHADER_TYPES_GI_NEAR_GATHER_SCREEN)
	myComposite = myGraph.CreateImage({.name = "Composite", .format = Format::kR16G16B16A16Sfloat, .persistent = true});
	myUpscaleDilatedDepth = myGraph.CreateImage({.name = "Upscale Dilated Depth", .format = Format::kR32Sfloat});
	myUpscaleDilatedMotion = myGraph.CreateImage({.name = "Upscale Dilated Motion", .format = Format::kR16G16Sfloat});
	myUpscaleFarthestDepth = myGraph.CreateImage({.name = "Upscale Farthest Depth", .format = Format::kR16Sfloat});
	for (uint32_t levelIt = 0; levelIt < myUpscaleShadingChangeMips.size(); levelIt++)
		myUpscaleShadingChangeMips[levelIt] = myGraph.CreateImage(
			{.name = std::format("Upscale Shading Change Mip {}", levelIt), .format = Format::kR16G16Sfloat, .downscale = 2U << levelIt});
	myUpscaleFarthestDepthMip = myGraph.CreateImage({.name = "Upscale Farthest Depth Mip", .format = Format::kR16Sfloat, .downscale = 2});
	myUpscaleShadingChange = myGraph.CreateImage({.name = "Upscale Shading Change", .format = Format::kR16G16Sfloat, .downscale = 2});
	myUpscaleReactive = myGraph.CreateImage({.name = "Upscale Reactive", .format = Format::kR8G8B8A8Unorm});
	myUpscaleLumaInstability = myGraph.CreateImage({.name = "Upscale Luma Instability", .format = Format::kR16Sfloat});
	myUpscaleDepth = myGraph.CreateBuffer(
		{.name = "Upscale Depth", .sizeOf = [](Extent2d extent) { return PixelCount(extent) * sizeof(uint32_t); }});
	for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
	{
		myUpscaleLuma[historyIt] = myGraph.ImportImage(std::format("Upscale Luma {}", historyIt));
		myUpscaleAccumulation[historyIt] = myGraph.ImportImage(std::format("Upscale Accumulation {}", historyIt));
		myUpscaleLumaHistory[historyIt] = myGraph.ImportImage(std::format("Upscale Luma History {}", historyIt));
		myUpscaleColor[historyIt] = myGraph.ImportImage(std::format("Upscale Color {}", historyIt));
	}
	myUpscaleNewLocks = myGraph.ImportImage("Upscale New Locks");
	// (the caustics apart from the history: two halves of rgb a render pixel, then the reconstruction with them put back)
	myOceanBeam =
		myGraph.CreateBuffer({.name = "Ocean Beam", .sizeOf = [](Extent2d extent) { return PixelCount(extent) * 2 * sizeof(uint32_t); }});
	myUpscaleCaustics = myGraph.CreateImage({.name = "Upscale Caustics", .format = Format::kR16G16B16A16Sfloat, .outputSized = true});
	myLensed = myGraph.ImportImage("Lensed");
	// the lens's glare (see lens.slang, flare.slang): the bloom's chain, at half the output's size and down, the glare's
	// sources (how many, then the sources) and the flares drawn over black at the output's size
	myBloom = myGraph.CreateImage({.name = "Bloom", .format = Format::kR16G16B16A16Sfloat, .mipChain = true, .downscale = 2, .outputSized = true});
	// the sources' lists are kept from frame to frame (see ComputeFlareTrack): the renderer's own buffers, imported
	myLensSourceCount = myGraph.ImportBuffer("Lens Source Count");
	myLensSources = myGraph.ImportBuffer("Lens Sources");
	myLensSourceCountBuffer = std::make_unique<Buffer>(BufferCreateDesc{
		device.CreateDeviceObjectCreateDesc("Lens Source Count"),
		4 * sizeof(uint32_t),
		BufferUsage::kStorage | BufferUsage::kTransferDestination,
		MemoryProperty::kDeviceLocal});
	myLensSourceBuffer = std::make_unique<Buffer>(BufferCreateDesc{
		device.CreateDeviceObjectCreateDesc("Lens Sources"),
		SHADER_TYPES_LENS_SOURCE_BUFFER_COUNT * sizeof(LensSource),
		BufferUsage::kStorage | BufferUsage::kTransferDestination,
		MemoryProperty::kDeviceLocal});
	myFlare = myGraph.CreateImage({.name = "Flare", .format = Format::kR16G16B16A16Sfloat, .outputSized = true});
	myStar = myGraph.CreateImage({.name = "Star", .format = Format::kR16G16B16A16Sfloat, .downscale = 2, .outputSized = true});
	myStarSource = myGraph.CreateImage({.name = "Star Source", .format = Format::kR16G16B16A16Sfloat, .downscale = 2, .outputSized = true});
	myStreakSum = myGraph.CreateImage({.name = "Streak Sum", .format = Format::kR32G32B32A32Sfloat, .downscale = 2, .outputSized = true});
	myStarTiles =
		myGraph.CreateImage({.name = "Star Tiles", .format = Format::kR16Sfloat, .downscale = 2 * SHADER_TYPES_STAR_TILE_SIZE, .outputSized = true});
	// and the depth of field's (see dof.slang)
	myDofHalf = myGraph.CreateImage({.name = "DOF Half", .format = Format::kR16G16B16A16Sfloat, .downscale = 2, .outputSized = true});
	myDofBlur = myGraph.CreateImage({.name = "DOF Blur", .format = Format::kR16G16B16A16Sfloat, .downscale = 2, .outputSized = true});
	myDofTiles = myGraph.CreateImage({.name = "DOF Tiles", .format = Format::kR16Sfloat, .downscale = SHADER_TYPES_DOF_TILE_SIZE, .outputSized = true});
	myDofTilesDilated =
		myGraph.CreateImage({.name = "DOF Tiles Dilated", .format = Format::kR16Sfloat, .downscale = SHADER_TYPES_DOF_TILE_SIZE, .outputSized = true});
	myDofOut = myGraph.CreateImage({.name = "DOF", .format = Format::kR16G16B16A16Sfloat, .outputSized = true});
	// and the motion blur's (see motionblur.slang)
	myMotionVelocity = myGraph.CreateImage({.name = "Motion Velocity", .format = Format::kR16G16B16A16Sfloat, .outputSized = true});
	myMotionTiles =
		myGraph.CreateImage({.name = "Motion Tiles", .format = Format::kR16G16Sfloat, .downscale = SHADER_TYPES_MOTION_BLUR_TILE_SIZE, .outputSized = true});
	myMotionTilesDilated = myGraph.CreateImage(
		{.name = "Motion Tiles Dilated", .format = Format::kR16G16Sfloat, .downscale = SHADER_TYPES_MOTION_BLUR_TILE_SIZE, .outputSized = true});
	myMotionBlur = myGraph.CreateImage({.name = "Motion Blur", .format = Format::kR16G16B16A16Sfloat, .outputSized = true});
	// the order independent transparency's per pixel lists (see OitNode): their heads (a node index per pixel of the
	// render target), nodes and counter
	myOitHeads = myGraph.CreateBuffer(
		{.name = "OIT Heads", .sizeOf = [](Extent2d extent) { return PixelCount(extent) * sizeof(uint32_t); }});
	myOitNodes = myGraph.CreateBuffer(
		{.name = "OIT Nodes", .sizeOf = [](Extent2d extent) { return std::max<uint64_t>(OitNodeCapacity(extent), 1) * sizeof(OitNode); }});
	myOitCounter = myGraph.CreateBuffer({.name = "OIT Counter", .size = sizeof(uint32_t)});
	myOutput = myGraph.ImportImage("Output");
	myShadowAtlas = myGraph.CreateImage(
		{.name = "Shadow Atlas",
		 .format = Format::kD32Sfloat,
		 .aspect = ImageAspect::kDepth,
		 .extent = {.width = shadows::kAtlasSize, .height = shadows::kAtlasSize},
		 .persistent = true});
	// what the transmissive surfaces let through of the lights, in the atlas's tiles at half its size, kept with them
	// (see SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE)
	myShadowTransmittance = myGraph.CreateImage(
		{.name = "Shadow Transmittance",
		 .format = Format::kR16G16B16A16Sfloat,
		 .extent = {.width = shadows::kAtlasSize / 2, .height = shadows::kAtlasSize / 2},
		 .persistent = true});
	myCausticPhotons = myGraph.CreateBuffer(
		{.name = "Caustic Photons", .size = uint64_t{shadows::kAtlasSize / 2} * (shadows::kAtlasSize / 2) * 3 * sizeof(uint32_t)});
	for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
	{
		myShadowViewBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Shadow Views {}", frameIt)),
			SHADER_TYPES_SHADOW_VIEW_COUNT * sizeof(ShadowData),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myLightShadowBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Light Shadows {}", frameIt)),
			SHADER_TYPES_LIGHT_COUNT * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myShadowTraceBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Shadow Trace {}", frameIt)),
			sizeof(ShadowTraceData),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myEmitterDataBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Emitter Data {}", frameIt)),
			sizeof(EmitterData),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myAerialPerspectiveDataBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Aerial Perspective Data {}", frameIt)),
			sizeof(AerialPerspectiveData),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myOceanDataBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Ocean Data {}", frameIt)), sizeof(OceanData), BufferUsage::kStorage, MemoryProperty::kHostVisible});
		myLensDataBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Lens Data {}", frameIt)),
			SHADER_TYPES_SPLIT_VIEW_COUNT * sizeof(LensData),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myLensGhostBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Lens Ghosts {}", frameIt)),
			size_t{SHADER_TYPES_SPLIT_VIEW_COUNT} * SHADER_TYPES_LENS_GHOST_COUNT * sizeof(LensGhost),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myClusterViewBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Cluster Views {}", frameIt)),
			SHADER_TYPES_VIEW_COUNT * sizeof(ClusterView),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myClusterBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Clusters {}", frameIt)),
			SHADER_TYPES_VIEW_COUNT * SHADER_TYPES_CLUSTER_COUNT * 2 * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myClusterLightBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Cluster Lights {}", frameIt)),
			SHADER_TYPES_CLUSTER_LIGHT_INDEX_COUNT * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myUiBlurRectBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("UI Blur Rects {}", frameIt)),
			SHADER_TYPES_UI_BLUR_RECT_COUNT * sizeof(UiBlurRect),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myCullJobBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Cull Jobs {}", frameIt)),
			kCullJobCount * sizeof(CullJob),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myCullViewBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Cull Views {}", frameIt)),
			kCullViewCount * sizeof(CullView),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myCullStatisticsBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Cull Statistics {}", frameIt)),
			SHADER_TYPES_CULL_STATISTIC_COUNT * SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		if (myVisibilityBuffer)
		{
			// emptied from the start (the frames read and empty them after, see Record)
			auto& buffer = myVisibilityStatisticsBuffers.emplace_back(BufferCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("Visibility Statistics {}", frameIt)),
				SHADER_TYPES_VISIBILITY_STATISTIC_COUNT * sizeof(uint32_t),
				BufferUsage::kStorage,
				MemoryProperty::kHostVisible});
			auto memory = buffer.Map();
			std::memset(memory.data(), 0, SHADER_TYPES_VISIBILITY_STATISTIC_COUNT * sizeof(uint32_t));
			buffer.Flush(0, SHADER_TYPES_VISIBILITY_STATISTIC_COUNT * sizeof(uint32_t));
			buffer.Unmap();
		}
		myGiStatisticsBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("GI Statistics {}", frameIt)),
			(SHADER_TYPES_GI_STATISTIC_COUNT + SHADER_TYPES_GI_CLIP_COUNT * SHADER_TYPES_GI_DUMP_FLOAT_COUNT) * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
		myAirDumpBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("Air Dump {}", frameIt)), sizeof(AirDump), BufferUsage::kStorage, MemoryProperty::kHostVisible});
		myDrawStreams.emplace_back(device);
		// the statistics are read before a frame writes them, the first time each slot comes round: emptied (lavapipe's
		// memory held its allocator's bytes, which read as 538976288 capped rays)
		for (auto* buffer : {&myCullStatisticsBuffers.back(), &myGiStatisticsBuffers.back()})
		{
			auto memory = buffer->Map();
			std::memset(memory.data(), 0, memory.size());
			buffer->Flush(0, memory.size());
			buffer->Unmap();
		}
	}
	myDrawRecords = {.name = "Draw Records", .binding = "gDrawRecords", .elementSize = sizeof(DrawRecord)};
	InternalCreate(myDrawRecords, device, SHADER_TYPES_DRAW_RECORD_COUNT);
	myCullCandidates = {.name = "Cull Candidates", .binding = "gCullCandidates", .elementSize = sizeof(CullCandidate)};
	InternalCreate(myCullCandidates, device, SHADER_TYPES_DRAW_RECORD_COUNT);
	myCullCommandBuffers = {
		.name = "Cull Commands",
		.binding = "gCullCommands",
		.elementSize = sizeof(DrawIndexedIndirectCommand),
		.usage = BufferUsage::kStorage | BufferUsage::kIndirect,
		.memory = MemoryProperty::kDeviceLocal};
	InternalCreate(myCullCommandBuffers, device, SHADER_TYPES_DRAW_RECORD_COUNT);
	myCullCountBuffers = {
		.name = "Cull Counts",
		.binding = "gCullCounts",
		.elementSize = sizeof(uint32_t),
		.usage = BufferUsage::kStorage | BufferUsage::kIndirect | BufferUsage::kTransferDestination,
		.memory = MemoryProperty::kDeviceLocal};
	InternalCreate(myCullCountBuffers, device, SHADER_TYPES_DRAW_RECORD_COUNT);
	myExposureHistogram = myGraph.ImportBuffer("Exposure Histogram");
	myCullCommands = myGraph.ImportBuffer("Cull Commands");
	myCullCounts = myGraph.ImportBuffer("Cull Counts");
	myCullVisibility = myGraph.ImportBuffer("Cull Visibility");
	myCullStatisticsId = myGraph.ImportBuffer("Cull Statistics");
	if (myVisibilityBuffer)
		myVisibilityStatisticsId = myGraph.ImportBuffer("Visibility Statistics");
	myGiStatisticsId = myGraph.ImportBuffer("GI Statistics");
	// the indirect lighting's (see InternalPlanGi): the persistent buffers, a texel each until a model is voxelized
	myGiVoxels = {myGraph.ImportBuffer("GI Voxels"), myGraph.ImportBuffer("GI Voxel Emission")};
	myGiRadiance = myGraph.ImportBuffer("GI Radiance");
	myGiDirect = myGraph.ImportBuffer("GI Direct");
	myGiKept = myGraph.ImportBuffer("GI Kept");
	myGiAhead = myGraph.ImportBuffer("GI Ahead");
	myGiRays = myGraph.ImportBuffer("GI Rays");
	myGiIrradiance = myGraph.ImportBuffer("GI Irradiance");
	myGiProbeDepth = myGraph.ImportBuffer("GI Probe Depth");
	myGiFlags = myGraph.ImportBuffer("GI Flags");
	myGiVisibility = myGraph.ImportBuffer("GI Visibility");
	for (uint32_t wordIt = 0; wordIt < myGiCache.size(); wordIt++)
		myGiCache[wordIt] = myGraph.ImportBuffer(std::format("GI Cache {}", wordIt));
	for (uint32_t wordIt = 0; wordIt < myGiCacheRecords.size(); wordIt++)
		myGiCacheRecords[wordIt] = myGraph.ImportBuffer(std::format("GI Cache Records {}", wordIt));
	myGiCacheTables = myGraph.ImportBuffer("GI Cache Tables");
	myGiCacheFree = myGraph.ImportBuffer("GI Cache Free");
	myGiWorld = myGraph.ImportBuffer("GI World");
	for (uint32_t volumeIt = 0; volumeIt < SHADER_TYPES_GI_VOLUME_COUNT; volumeIt++)
		myGiVolumes[volumeIt] = myGraph.ImportImage(std::format("GI Volume {}", volumeIt));
	myGiStaticVoxels = {myGraph.ImportBuffer("GI Static Voxels"), myGraph.ImportBuffer("GI Static Voxel Emission")};
	for (auto [buffer, name, size] : std::array{
			 std::tuple{&myGiVoxelBuffers[0], "GI Voxels", sizeof(GiVoxelSurface)},
			 std::tuple{&myGiVoxelBuffers[1], "GI Voxel Emission", sizeof(GiVoxelEmission)},
			 std::tuple{&myGiStaticVoxelBuffers[0], "GI Static Voxels", sizeof(GiVoxelSurface)},
			 std::tuple{&myGiStaticVoxelBuffers[1], "GI Static Voxel Emission", sizeof(GiVoxelEmission)},
			 std::tuple{&myGiRadianceBuffer, "GI Radiance", 2 * sizeof(uint32_t)},
			 std::tuple{&myGiDirectBuffer, "GI Direct", 2 * sizeof(uint32_t)},
			 std::tuple{&myGiKeptBuffer, "GI Kept", 2 * sizeof(uint32_t)},
			 std::tuple{&myGiAheadBuffer, "GI Ahead", sizeof(uint32_t)},
			 std::tuple{&myGiRayBuffer, "GI Rays", 2 * sizeof(uint32_t)},
			 std::tuple{&myGiIrradianceBuffer, "GI Irradiance", SHADER_TYPES_GI_IRRADIANCE_COUNT * 4 * sizeof(float)},
			 std::tuple{&myGiProbeDepthBuffer, "GI Probe Depth", sizeof(uint32_t)},
			 std::tuple{&myGiFlagBuffer, "GI Flags", sizeof(uint32_t)},
			 std::tuple{&myGiVisibilityBuffer, "GI Visibility", sizeof(uint32_t)},
			 std::tuple{&myGiCacheBuffers[0], "GI Cache 0", 4 * sizeof(uint32_t)},
			 std::tuple{&myGiCacheBuffers[1], "GI Cache 1", 4 * sizeof(uint32_t)},
			 std::tuple{&myGiCacheBuffers[2], "GI Cache 2", 4 * sizeof(uint32_t)},
			 std::tuple{&myGiCacheBuffers[3], "GI Cache 3", 4 * sizeof(uint32_t)},
			 std::tuple{&myGiCacheRecordBuffers[0], "GI Cache Records 0", 4 * sizeof(uint32_t)},
			 std::tuple{&myGiCacheRecordBuffers[1], "GI Cache Records 1", 4 * sizeof(uint32_t)},
			 std::tuple{&myGiCacheRecordBuffers[2], "GI Cache Records 2", 4 * sizeof(uint32_t)},
			 std::tuple{&myGiCacheTableBuffer, "GI Cache Tables", sizeof(uint32_t)},
			 std::tuple{&myGiCacheFreeBuffer, "GI Cache Free", 2 * sizeof(uint32_t)},
			 std::tuple{&myGiWorldBuffer, "GI World", SHADER_TYPES_GI_WORLD_COUNTER_COUNT * sizeof(uint32_t)}})
		*buffer = Buffer(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(name),
			size,
			BufferUsage::kStorage | BufferUsage::kTransferSource | BufferUsage::kTransferDestination,
			MemoryProperty::kDeviceLocal});
	for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
		myGiDataBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("GI Data {}", frameIt)),
			SHADER_TYPES_GI_CLIP_COUNT * sizeof(GiData),
			BufferUsage::kStorage,
			MemoryProperty::kHostVisible});
	myGiJobs = {.name = "GI Jobs", .binding = "gGiJobs", .elementSize = 4 * sizeof(uint32_t)};
	InternalCreate(myGiJobs, device, 1024);
	myGiLightCells = {.name = "GI Light Cells", .binding = "gGiLightCells", .elementSize = 2 * sizeof(uint32_t)};
	InternalCreate(myGiLightCells, device, SHADER_TYPES_GI_LIGHT_GRID * SHADER_TYPES_GI_LIGHT_GRID * SHADER_TYPES_GI_LIGHT_GRID);
	myGiLightIndices = {.name = "GI Light Indices", .binding = "gGiLightIndices", .elementSize = sizeof(uint32_t)};
	InternalCreate(myGiLightIndices, device, 4096);
	myCullVisibilityCapacity = SHADER_TYPES_DRAW_RECORD_COUNT;
	myCullVisibilityBuffer = Buffer(BufferCreateDesc{
		device.CreateDeviceObjectCreateDesc("Cull Visibility"),
		myCullVisibilityCapacity * sizeof(uint32_t),
		BufferUsage::kStorage,
		MemoryProperty::kDeviceLocal});
	// the main depth's farthest per texel, by level (see ComputeDepthPyramid), which occlusion culling tests against
	myDepthPyramid = myGraph.CreateImage({.name = "Depth Pyramid", .format = Format::kR32Sfloat, .mipChain = true, .downscale = 2});
	myShadowDepthPyramid = myGraph.CreateImage(
		{.name = "Shadow Depth Pyramid",
		 .format = Format::kR32Sfloat,
		 .extent = {.width = shadows::kAtlasSize / 2, .height = shadows::kAtlasSize / 2},
		 .mipChain = true});
	// the depth reprojection's (see ComputeDepthReproject): the last frame's depth, kept (see Resize), and the frame's
	// reprojected
	myPreviousDepth = myGraph.ImportBuffer("Previous Depth");
	myReprojectedDepth = myGraph.CreateBuffer(
		{.name = "Reprojected Depth", .sizeOf = [](Extent2d extent) { return PixelCount(extent) * sizeof(uint32_t); }});

	constexpr auto kOitAccess = Access::kShaderRead | Access::kShaderWrite;
	auto useOitLists = [this](FrameGraph::PassBuilder& builder, PipelineStage stages, Access access)
	{
		builder.Use(myOitHeads, ResourceUse::Storage(stages, access));
		builder.Use(myOitNodes, ResourceUse::Storage(stages, stages == PipelineStage::kFragmentShader ? Access::kShaderWrite : access));
		builder.Use(myOitCounter, ResourceUse::Storage(stages, access));
	};

	// a compute entry point of the main layout bound in the pass's recorder's binding (which it returns), with its
	// descriptor sets and the frame's push constants (these of them set), for a dispatch
	auto bindKernel = [this](
						  FrameGraph::PassContext& context,
						  ComputePipelineVariant variant,
						  uint32_t cullJobBase = 0,
						  uint32_t depthPyramidLevel = 0,
						  uint32_t depthPyramidSource = 0,
						  uint32_t giStep = 0,
						  uint32_t giClip = 0,
						  std::optional<uint32_t> prepassImages = std::nullopt,
						  uint32_t visibilityTiles = SHADER_TYPES_VISIBILITY_TILES_ALL) -> PipelineBinding&
	{
		auto cmd = context.cmd;
		auto& binding = InternalBinding(context);
		binding.BindLayoutAuto(myFrame.mainLayout, PipelineBindPoint::kCompute);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		binding.BindPipelineAuto(cmd, variant);
		auto pushConstants = myFrame.inputs->pushConstants;
		pushConstants.cullJobBase = cullJobBase;
		pushConstants.depthPyramidLevel = depthPyramidLevel;
		pushConstants.depthPyramidSource = depthPyramidSource;
		pushConstants.giStep = giStep;
		pushConstants.giClip = giClip;
		if (prepassImages)
			pushConstants.prepassImages = *prepassImages;
		pushConstants.visibilityTiles = visibilityTiles;
		binding.PushConstants(cmd, std::as_bytes(std::span(&pushConstants, 1)));
		return binding;
	};
	// Main layout compute kernels, of width by height threads
	auto kernel = [bindKernel](
					  FrameGraph::PassContext& context,
					  ComputePipelineVariant variant,
					  uint32_t width,
					  uint32_t height,
					  uint32_t cullJobBase = 0,
					  uint32_t depthPyramidLevel = 0,
					  uint32_t depthPyramidSource = 0,
					  uint32_t giStep = 0,
					  uint32_t giClip = 0,
					  std::optional<uint32_t> prepassImages = std::nullopt)
	{
		auto cmd = context.cmd;
		auto& binding = bindKernel(context, variant, cullJobBase, depthPyramidLevel, depthPyramidSource, giStep, giClip, prepassImages);
		// diagnostic (see gfx/rayquerywatch.h): each dispatch a breadcrumb of its own within its pass's, so that a report
		// tells which kernel was in flight
		std::optional<CrashBreadcrumb> breadcrumb;
		if (RayQueryWatchOn())
			breadcrumb.emplace(cmd, std::format("{} (clip {}, step {})", kMainKernelNames[variant.entryPoint].name, giClip, giStep));
		CommandEncoder(cmd).DispatchThreads(binding.GetComputeLaunchParameters(variant), width, height);
	};

	// the sky's views from the eyes, at their altitudes (see ComputeSkyEyeView), for the backdrop, the mirrors and the
	// rays that meet nothing (SkyGlow): the views whose eye's altitude, sun or air changed since they were last made (see
	// AerialPerspectiveData::skyEyeViewRedraw). first in the frame, from nothing the frame makes, so that everything
	// that shades reads this frame's (each such pass declares it, as the cloud environment): the frame the sky comes on
	// is the image's first, and a pass before this read memory never written (on KosmicKrisp, a sky thousands of times
	// too bright, which the surface cache kept)
	mySkyEyeViewPass = myGraph.AddPass(
		"Sky Eye View",
		[this](FrameGraph::PassBuilder& builder)
		{ builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite)); },
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			ComputePipelineVariant variant = KernelVariant(MainKernel::kSkyEyeView);
			auto& binding = bindKernel(context, variant);
			auto viewCount = std::min<uint32_t>(static_cast<uint32_t>(myFrame.inputs->viewports.size()), SHADER_TYPES_SPLIT_VIEW_COUNT);
			CommandEncoder(context.cmd).DispatchThreads(
				binding.GetComputeLaunchParameters(variant), SHADER_TYPES_SKY_VIEW_WIDTH, SHADER_TYPES_SKY_VIEW_HEIGHT, viewCount);
		});

	// the ocean's waves (see OceanData, ocean.slang): their spectrum where its settings changed (see Record), then each frame
	// their fields at the frame's time transformed along the rows and the columns, the surfaces resolved into the cascades'
	// images' texels (and the whitecaps' of the cascade the whitecap scale cuts), which are copied into the images with their
	// mips (the frame's displacement's of its parity: every displacement image declared, the last frame's left as it is).
	// early, for whatever draws or traces the sea
	myOceanSpectrumPass = myGraph.AddPass(
		"Ocean Spectrum",
		[this](FrameGraph::PassBuilder& builder)
		{ builder.Use(myOceanSpectrum, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite)); },
		[kernel](FrameGraph::PassContext& context)
		{
			kernel(
				context,
				KernelVariant(MainKernel::kOceanSpectrum),
				SHADER_TYPES_OCEAN_SIZE,
				SHADER_TYPES_OCEAN_SIZE * SHADER_TYPES_OCEAN_CASCADE_COUNT);
		});
	myOceanRowsPass = myGraph.AddPass(
		"Ocean Rows",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanSpectrum, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanFft, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// (a group of half a row's threads per row and cascade, and the cut cascade's whitecaps')
			kernel(
				context,
				KernelVariant(MainKernel::kOceanRows),
				SHADER_TYPES_OCEAN_SIZE / 2 * SHADER_TYPES_OCEAN_SIZE,
				SHADER_TYPES_OCEAN_CASCADE_COUNT + (myOceanWhitecapCut < SHADER_TYPES_OCEAN_CASCADE_COUNT ? 1 : 0));
		});
	myOceanColumnsPass = myGraph.AddPass(
		"Ocean Columns",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanFft, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto texels : myOceanTexels)
				builder.Use(texels, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// (a group of half a column's threads per column and cascade, and the cut cascade's whitecaps')
			kernel(
				context,
				KernelVariant(MainKernel::kOceanColumns),
				SHADER_TYPES_OCEAN_SIZE / 2 * SHADER_TYPES_OCEAN_SIZE,
				SHADER_TYPES_OCEAN_CASCADE_COUNT + (myOceanWhitecapCut < SHADER_TYPES_OCEAN_CASCADE_COUNT ? 1 : 0));
		});
	myOceanImagesPass = myGraph.AddPass(
		"Ocean Images",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto texels : myOceanTexels)
				builder.Use(texels, ResourceUse::TransferSource());
			for (auto image : myOceanImages)
				builder.Use(image, ResourceUse::TransferDestination());
			// (the next frame's too: the displacement of this frame's parity is its last, the motion's)
			builder.SideEffects();
		},
		[this](FrameGraph::PassContext& context)
		{
			// the copies, then all the images' mips together (see Image::GenerateMips)
			std::array<const Image*, (SHADER_TYPES_OCEAN_CASCADE_COUNT * SHADER_TYPES_OCEAN_IMAGE_COUNT) + 1> images{};
			uint32_t imageCount = 0;
			for (uint32_t cascadeIt = 0; cascadeIt < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascadeIt++)
				for (uint32_t imageIt = 0; imageIt < SHADER_TYPES_OCEAN_IMAGE_COUNT; imageIt++)
				{
					// (the displacement's of the frame's parity, then the slopes' and the moments', past both displacements')
					uint32_t slot = (imageIt == 0 ? myOceanParity : imageIt + 1) * SHADER_TYPES_OCEAN_CASCADE_COUNT + cascadeIt;
					const auto& image = context.graph.GetImage(myOceanImages[slot]);
					CommandEncoder(context.cmd).CopyBufferToImage(
						context.graph.GetBuffer(myOceanTexels[(cascadeIt * SHADER_TYPES_OCEAN_IMAGE_COUNT) + imageIt]),
						image,
						Rect{.width = SHADER_TYPES_OCEAN_SIZE, .height = SHADER_TYPES_OCEAN_SIZE});
					images[imageCount++] = &image;
				}
			if (myOceanWhitecapCut < SHADER_TYPES_OCEAN_CASCADE_COUNT)
			{
				const auto& image = context.graph.GetImage(myOceanImages.back());
				CommandEncoder(context.cmd).CopyBufferToImage(
					context.graph.GetBuffer(myOceanTexels.back()), image, Rect{.width = SHADER_TYPES_OCEAN_SIZE, .height = SHADER_TYPES_OCEAN_SIZE});
				images[imageCount++] = &image;
			}
			Image::GenerateMips(context.cmd, std::span(images.data(), imageCount), ImageLayout::kTransferDestination);
			if (!myOceanDumpBuffers.empty())
			{
				// (after the last frame's copies, which wrote them too)
				CommandEncoder encoder(context.cmd);
				encoder.Barrier(PipelineStage::kTransfer, Access::kTransferWrite, PipelineStage::kTransfer, Access::kTransferWrite);
				for (uint32_t cascadeIt = 0; cascadeIt < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascadeIt++)
				{
					const auto& dump = myOceanDumpBuffers[cascadeIt];
					encoder.CopyBuffer(
						context.graph.GetBuffer(myOceanTexels[cascadeIt * SHADER_TYPES_OCEAN_IMAGE_COUNT]), dump, dump.GetDesc().size);
				}
				encoder.Barrier(PipelineStage::kTransfer, Access::kTransferWrite, PipelineStage::kHost, Access::kHostRead);
				myOceanDump = {.time = myFrame.inputs->oceanTime, .waves = myOceanData.waves};
			}
		});
	// its foam (see ComputeOceanFoamColumns): on the frames that take steps of it (see Record), each step's fields
	// transformed along the rows, then along the columns, each texel keeping its last whitecap (gOceanBreaks); and on every
	// frame its time moved, the columns' texels' cover at that time, copied into the images with their mips: of the cascades
	// that break into foam (the groups of the rest none)
	myOceanFoamRowsPass = myGraph.AddPass(
		"Ocean Foam Rows",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanSpectrum, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanFft, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// (a group of half a row's threads per row, cascade and step)
			kernel(
				context,
				KernelVariant(MainKernel::kOceanFoamRows),
				SHADER_TYPES_OCEAN_SIZE / 2 * SHADER_TYPES_OCEAN_SIZE,
				SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT * myOceanFoamStepCount);
		});
	myOceanFoamColumnsPass = myGraph.AddPass(
		"Ocean Foam Columns",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanFft, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto texels : myOceanFoamTexels)
				builder.Use(texels, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myOceanBreaks, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[kernel](FrameGraph::PassContext& context)
		{
			// (a group of half a column's threads per column and cascade)
			kernel(
				context,
				KernelVariant(MainKernel::kOceanFoamColumns),
				SHADER_TYPES_OCEAN_SIZE / 2 * SHADER_TYPES_OCEAN_SIZE,
				SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT);
		});
	myOceanFoamImagesPass = myGraph.AddPass(
		"Ocean Foam Images",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto texels : myOceanFoamTexels)
				builder.Use(texels, ResourceUse::TransferSource());
			for (auto image : myOceanFoamImages)
				builder.Use(image, ResourceUse::TransferDestination());
			// (the frames after's too, which take no steps)
			builder.SideEffects();
		},
		[this](FrameGraph::PassContext& context)
		{
			// (the copies, then their mips together)
			std::array<const Image*, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> images{};
			for (uint32_t cascadeIt = 0; cascadeIt < myOceanFoamCascadeCount; cascadeIt++)
			{
				const auto& image = context.graph.GetImage(myOceanFoamImages[cascadeIt]);
				CommandEncoder(context.cmd).CopyBufferToImage(
					context.graph.GetBuffer(myOceanFoamTexels[cascadeIt]), image, Rect{.width = SHADER_TYPES_OCEAN_SIZE, .height = SHADER_TYPES_OCEAN_SIZE});
				images[cascadeIt] = &image;
			}
			Image::GenerateMips(context.cmd, std::span(images.data(), myOceanFoamCascadeCount), ImageLayout::kTransferDestination);
		});
	// the water's environment (see ComputeOceanEnvironment), each frame the scene stands on the sea: what meets nothing
	// under it looks it up in the sky's place (OceanEnvironmentAt), each such pass declaring it beside the sky's views; and
	// the views' eyes' depths under the waves, for the backdrop. after the sky's views and the waves' images (the last
	// frame's clouds' environment, as the shading's)
	myOceanEnvironmentPass = myGraph.AddPass(
		"Ocean Environment",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto image : myOceanImages) // (the eyes' depths, see OceanDepthAt)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[bindKernel](FrameGraph::PassContext& context)
		{
			ComputePipelineVariant variant = KernelVariant(MainKernel::kOceanEnvironment);
			auto& binding = bindKernel(context, variant);
			CommandEncoder(context.cmd).DispatchThreads(
				binding.GetComputeLaunchParameters(variant),
				SHADER_TYPES_OCEAN_ENVIRONMENT_WIDTH,
				SHADER_TYPES_OCEAN_ENVIRONMENT_HEIGHT * SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT);
		});

	// the gpu's culling: each draw list's draws tested against each view drawing it, those in view compacted into their
	// run's commands and counted, for the passes after to draw (see CullCandidate, RecordCulledDrawList). the counts
	// emptied first, once the previous frame's draws have read them
	myCullClearPass = myGraph.AddPass(
		"Cull Clear",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myCullCounts, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder(context.cmd).FillBuffer(context.graph.GetBuffer(myCullCounts), 0, myCullCountCount * sizeof(uint32_t), 0);
		});
	// the depth pyramid's levels, from the main depth or the depth reprojected (each dispatch reads the one before:
	// barriers between them, within the pass)
	auto pyramid = [this, kernel](FrameGraph::PassContext& context, uint32_t source)
	{
		// source 2: the shadow atlas, into the shadow views' pyramid (see ComputeDepthPyramid)
		const auto& pyramid = context.graph.GetImage(source == 2 ? myShadowDepthPyramid : myDepthPyramid).GetDesc();
		auto levelCount = (source == 2 ? myShadowDepthPyramidViews : myDepthPyramidViews).size();
		for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
		{
			if (levelIt > 0)
				CommandEncoder(context.cmd).Barrier(
					PipelineStage::kComputeShader, Access::kShaderWrite, PipelineStage::kComputeShader, Access::kShaderRead);
			kernel(
				context,
				KernelVariant(MainKernel::kDepthPyramid),
				pyramid.LevelExtent(levelIt).width,
				pyramid.LevelExtent(levelIt).height,
				0,
				levelIt,
				source);
		}
	};
	// occlusion by the last frame's depth (see ComputeDepthReproject): the depth reprojected, from the far plane, and its
	// pyramid, which the Cull Reprojected pass culls by before the main pass draws
	myDepthReprojectClearPass = myGraph.AddPass(
		"Depth Reproject Clear",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myReprojectedDepth, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{
			constexpr uint32_t kFarPlane = 0; // 0.0F: depth reversed
			CommandEncoder(context.cmd).FillBuffer(context.graph.GetBuffer(myReprojectedDepth), 0, PixelCount(myGraph.GetExtent()) * sizeof(uint32_t), kFarPlane);
		});
	myDepthReprojectPass = myGraph.AddPass(
		"Depth Reproject",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myPreviousDepth, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myReprojectedDepth, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(context, KernelVariant(MainKernel::kDepthReproject), myPreviousExtent.width, myPreviousExtent.height);
		});
	myDepthPyramidReprojectedPass = myGraph.AddPass(
		"Depth Pyramid Reprojected",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myReprojectedDepth, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myDepthPyramid, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[pyramid](FrameGraph::PassContext& context) { pyramid(context, 1); });
	myCullReprojectedPass = myGraph.AddPass(
		"Cull Reprojected",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCullCounts, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullCommands, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myCullStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myDepthPyramid, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(context, KernelVariant(MainKernel::kCull), myCullMaxCandidateCount, myCullEarlyJobCount);
		});
	myCullPass = myGraph.AddPass(
		"Cull",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCullCounts, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullCommands, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myCullStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(context, KernelVariant(MainKernel::kCull), myCullMaxCandidateCount, myCullEarlyJobCount);
		});
	auto useCulled = [this](FrameGraph::PassBuilder& builder)
	{
		builder.Use(myCullCommands, ResourceUse::Indirect());
		builder.Use(myCullCounts, ResourceUse::Indirect());
	};

	// empty transparency lists, once the previous frame's ComputeMain has read them
	myGraph.AddPass(
		"OIT Clear",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOitHeads, ResourceUse::TransferDestination());
			builder.Use(myOitCounter, ResourceUse::TransferDestination());
		},
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder encoder(context.cmd);
			encoder.FillBuffer(context.graph.GetBuffer(myOitHeads), 0, 0, SHADER_TYPES_OIT_NONE);
			encoder.FillBuffer(context.graph.GetBuffer(myOitCounter), 0, 0, 0);
		});

	// the lights' shadows: each of their views in its tile of the atlas
	auto shadowDraws = [this](FrameGraph::PassContext& context, bool late)
	{
		const auto& inputs = *myFrame.inputs;
		auto& binding = InternalBinding(context);
		auto cmd = context.cmd;
		CommandEncoder encoder(cmd);

		binding.SetRenderTarget(*context.target);
		binding.BindLayoutAuto(myFrame.mainLayout, PipelineBindPoint::kGraphics);
		// drawn once the pipelines it binds exist (see InternalDrawViews), its tiles cleared meanwhile
		// (the shadows' own fragment shader, as its draws': without one named it was the main pass's, FragmentMain, the
		// largest kernel there is made for a bind no draw used, and on KosmicKrisp the atlas stayed cleared for the minute
		// or two it took to compile cold)
		const GraphicsPipelineVariant shadowVariant{.blend = kOpaqueBlend, .fragmentShader = std::to_underlying(MainFragmentShader::kShadow)};
		auto missingCount = InternalRequestDrawListPipelines(context, binding, myShadowDrawList, {&shadowVariant, 1}, inputs.executor);
		myMissingGraphicsPipelineCountThisFrame.fetch_add(missingCount, std::memory_order_relaxed);
		// tiles cleared rather than drawn: none of them may be kept (see InternalPlanShadowCache)
		if (missingCount > 0)
			myShadowCacheStale.store(true, std::memory_order_relaxed);
		encoder.BindIndexBuffer(*myShadowDrawList.indexBuffer, 0, IndexType::kUint32);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		if (missingCount == 0)
			binding.BindPipelineAuto(cmd, shadowVariant);

		auto pushConstants = inputs.pushConstants;
		for (uint32_t viewIt = 0; viewIt < myShadowPlan.views.size(); viewIt++)
		{
			if (myShadowViewKept[viewIt] != 0)
				continue;
			const auto& tile = myShadowPlan.tiles[viewIt];
			encoder.SetViewport(Viewport{
				.x = static_cast<float>(tile.x),
				.y = static_cast<float>(tile.y),
				.width = static_cast<float>(tile.size),
				.height = static_cast<float>(tile.size),
				.minDepth = 0.0F,
				.maxDepth = 1.0F});
			encoder.SetScissor(rhi::Rect{
				.x = static_cast<int32_t>(tile.x), .y = static_cast<int32_t>(tile.y), .width = tile.size, .height = tile.size});
			if (!late)
				context.target->ClearRect(
					cmd,
					ClearValue{.depth = 0.0F}, // the far plane: depth reversed
					0,
					rhi::Rect{.x = static_cast<int32_t>(tile.x), .y = static_cast<int32_t>(tile.y), .width = tile.size, .height = tile.size});
			if (missingCount > 0)
				continue;
			pushConstants.shadowView = viewIt;
			if (auto culled = InternalCulledDraws(ListId::kShadow, viewIt, late))
			{
				RecordCulledDrawList(cmd, binding, myShadowDrawList, pushConstants, 0, *culled);
				continue;
			}
			auto frustum = Frustum::FromViewProjection(glm::make_mat4(&myShadowPlan.views[viewIt].viewProjection[0][0]));
			RecordDrawList(cmd, binding, myShadowDrawList, pushConstants, 0, *myDrawStream, inputs.culling ? &frustum : nullptr);
		}
	};
	myShadowPass = myGraph.AddPass(
		"Shadows",
		[this, useCulled](FrameGraph::PassBuilder& builder)
		{
			builder.DepthAttachment(myShadowAtlas, LoadOp::kLoad); // the tiles kept (see InternalPlanShadowCache)
			useCulled(builder);
		},
		[shadowDraws](FrameGraph::PassContext& context) { shadowDraws(context, false); });

	// the shadow views' occlusion culling: what the shadow views saw last frame drew first, then the rest that a pyramid
	// of the atlas doesn't hide
	myShadowDepthPyramidPass = myGraph.AddPass(
		"Shadow Depth Pyramid",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowDepthPyramid, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[pyramid](FrameGraph::PassContext& context) { pyramid(context, 2); });
	myCullShadowsLatePass = myGraph.AddPass(
		"Cull Shadows Late",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCullCounts, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullCommands, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myCullStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myShadowDepthPyramid, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(
				context,
				KernelVariant(MainKernel::kCull),
				myCullShadowLateMaxCandidateCount,
				myCullShadowLateJobCount,
				myCullShadowLateJobBase);
		});
	myShadowsLatePass = myGraph.AddPass(
		"Shadows Late",
		[this, useCulled](FrameGraph::PassBuilder& builder)
		{
			builder.DepthAttachment(myShadowAtlas, LoadOp::kLoad);
			useCulled(builder);
		},
		[shadowDraws](FrameGraph::PassContext& context) { shadowDraws(context, true); });

	// what the transmissive surfaces let through of the lights: each shadow view drawn again in its tile of the
	// transmittance, at half the atlas's size, its transmissive draws alone (FragmentShadowTransmittance), cleared to all
	// let through and nothing in front, as the atlas's tiles are where it draws them
	myShadowTransmittancePass = myGraph.AddPass(
		"Shadow Transmittance",
		[this](FrameGraph::PassBuilder& builder)
		{ builder.ColorAttachment(myShadowTransmittance, LoadOp::kLoad, StoreOp::kStore); },
		[this](FrameGraph::PassContext& context)
		{
			const auto& inputs = *myFrame.inputs;
			auto& binding = InternalBinding(context);
			auto cmd = context.cmd;
			CommandEncoder encoder(cmd);

			binding.SetRenderTarget(*context.target);
			binding.BindLayoutAuto(myFrame.mainLayout, PipelineBindPoint::kGraphics);
			// drawn once the pipelines it binds exist (see InternalDrawViews), its tiles cleared meanwhile
			const GraphicsPipelineVariant transmittanceVariant{
				.blend = kShadowTransmittanceBlend, .fragmentShader = std::to_underlying(MainFragmentShader::kShadowTransmittance)};
			auto missingCount = InternalRequestDrawListPipelines(context, binding, myShadowTransmittanceList, {&transmittanceVariant, 1}, inputs.executor);
			myMissingGraphicsPipelineCountThisFrame.fetch_add(missingCount, std::memory_order_relaxed);
			if (missingCount > 0)
				myShadowCacheStale.store(true, std::memory_order_relaxed); // its tiles cleared too (see InternalPlanShadowCache)
			encoder.BindIndexBuffer(*myShadowTransmittanceList.indexBuffer, 0, IndexType::kUint32);
			binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS);
			binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
			binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW);
			binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);
			binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
			if (missingCount == 0)
				binding.BindPipelineAuto(cmd, transmittanceVariant);

			auto pushConstants = inputs.pushConstants;
			for (uint32_t viewIt = 0; viewIt < myShadowPlan.views.size(); viewIt++)
			{
				if (myShadowViewKept[viewIt] != 0)
					continue;
				const auto& tile = myShadowPlan.tiles[viewIt];
				rhi::Rect rect{
					.x = static_cast<int32_t>(tile.x / 2), .y = static_cast<int32_t>(tile.y / 2), .width = tile.size / 2, .height = tile.size / 2};
				encoder.SetViewport(Viewport{
					.x = static_cast<float>(rect.x),
					.y = static_cast<float>(rect.y),
					.width = static_cast<float>(rect.width),
					.height = static_cast<float>(rect.height),
					.minDepth = 0.0F,
					.maxDepth = 1.0F});
				encoder.SetScissor(rect);
				// with caustics, its rgb is theirs (see ComputeCausticsResolve): nothing let through where they bring none
				float through = myCausticsThisFrame ? 0.0F : 1.0F;
				context.target->ClearRect(cmd, ClearValue{.color = {through, through, through, 0.0F}}, 0, rect);
				if (missingCount > 0)
					continue;
				pushConstants.shadowView = viewIt;
				auto frustum = Frustum::FromViewProjection(glm::make_mat4(&myShadowPlan.views[viewIt].viewProjection[0][0]));
				RecordDrawList(cmd, binding, myShadowTransmittanceList, pushConstants, 0, *myDrawStream, inputs.culling ? &frustum : nullptr);
			}
		});

	// the ocean's Ocean Light volume (see OceanData::light), where the frame has it: its grid of the surface's points, the
	// light refracted at each (and reflected, its mirror's) and what the scene lets through of it (ComputeOceanLightGrid: the
	// shadow atlas, once drawn, and rays), and their cells' beams drawn into its slices (FragmentOceanLight, added), before
	// the passes that light what is under the surface read it (LightWater), and what is over it (LightMirror)
	// (first whether the air lets a beam to speak of through, an overcast sky or thick fog none: the grid, the beams and
	// Blur X then have no work, by their indirect arguments, and Blur Y writes the mean; see ComputeOceanLightTest)
	myOceanLightTestPass = myGraph.AddPass(
		"Ocean Light Test",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto image : myOceanImages) // the waves' over the views' eyes (see OceanEyeDepthAt)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOceanLightArgs, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[kernel](FrameGraph::PassContext& context)
		{
			constexpr uint32_t kTestSize = 16; // (ComputeOceanLightTest's points each way, a group of them)
			kernel(context, KernelVariant(MainKernel::kOceanLightTest), kTestSize, kTestSize);
		});
	myOceanLightGridPass = myGraph.AddPass(
		"Ocean Light Grid",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto image : myOceanImages)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOceanLightGrid, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myOceanLightArgs, ResourceUse::Indirect());
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			bindKernel(context, KernelVariant(MainKernel::kOceanLightGrid));
			CommandEncoder(context.cmd).DispatchIndirect(context.graph.GetBuffer(myOceanLightArgs), SHADER_TYPES_OCEAN_LIGHT_ARGS_GRID * sizeof(uint32_t));
		});
	myOceanLightDrawPass = myGraph.AddPass(
		"Ocean Light Draw",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.ColorAttachment(myOceanLightDrawn, LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
			builder.Use(myOceanLightGrid, ResourceUse::Storage(PipelineStage::kVertexShader, Access::kShaderRead));
			// (the draw's arguments, and how deep its slices are read, see OceanLightSliceUnread)
			builder.Use(
				myOceanLightArgs,
				{.stages = PipelineStage::kDrawIndirect | PipelineStage::kVertexShader, .access = Access::kIndirectCommandRead | Access::kShaderRead});
		},
		[this](FrameGraph::PassContext& context) { InternalDrawOceanLight(context); });
	// (and blurred, along x and then y, by each slice's light's disk and what the water spreads, see OceanData::lightBlurs;
	// into a buffer with each texel's mean over the waves' time, see OceanLightMeansAfter, copied into the image the lighting
	// reads)
	myOceanLightBlurXPass = myGraph.AddPass(
		"Ocean Light Blur X",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanLightDrawn, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOceanLightBlur, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(
				myOceanLightArgs,
				{.stages = PipelineStage::kDrawIndirect | PipelineStage::kComputeShader, .access = Access::kIndirectCommandRead | Access::kShaderRead});
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			bindKernel(context, KernelVariant(MainKernel::kOceanLightBlurX));
			CommandEncoder(context.cmd).DispatchIndirect(context.graph.GetBuffer(myOceanLightArgs), SHADER_TYPES_OCEAN_LIGHT_ARGS_BLUR * sizeof(uint32_t));
		});
	myOceanLightBlurYPass = myGraph.AddPass(
		"Ocean Light Blur Y",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanLightBlur, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightTexels, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myOceanLightArgs, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the last frame's means
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// (a thread two texels side by side)
			kernel(context, KernelVariant(MainKernel::kOceanLightBlurY), InternalOceanLightWidth() / 2, InternalOceanLightHeight());
		});
	myOceanLightImagesPass = myGraph.AddPass(
		"Ocean Light Images",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanLightTexels, ResourceUse::TransferSource());
			builder.Use(myOceanLightImage, ResourceUse::TransferDestination());
		},
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder(context.cmd).CopyBufferToImage(
				context.graph.GetBuffer(myOceanLightTexels),
				context.graph.GetImage(myOceanLightImage),
				Rect{.width = InternalOceanLightWidth(), .height = InternalOceanLightHeight()});
		});

	// the caustics (see ComputeCaustics): the photons' light emptied, the photons of each shadow view drawn again whose
	// frustum a transmissive draw is in traced, then their light into its tile of the transmittance
	myCausticsClearPass = myGraph.AddPass(
		"Caustics Clear",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myCausticPhotons, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{ CommandEncoder(context.cmd).FillBuffer(context.graph.GetBuffer(myCausticPhotons), 0, 0, 0); });
	myCausticsPass = myGraph.AddPass(
		"Caustics",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCausticPhotons, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myShadowTransmittance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			auto dispatch = [&](MainKernel entryPoint, uint32_t viewIt, uint32_t threadsPerTexel)
			{
				ComputePipelineVariant variant = KernelVariant(entryPoint);
				auto& binding = bindKernel(context, variant);
				auto pushConstants = myFrame.inputs->pushConstants;
				pushConstants.shadowView = viewIt;
				binding.PushConstants(context.cmd, std::as_bytes(std::span(&pushConstants, 1)));
				uint32_t texels = myShadowPlan.tiles[viewIt].size / 2;
				CommandEncoder(context.cmd)
					.DispatchThreads(binding.GetComputeLaunchParameters(variant), texels * threadsPerTexel, texels * threadsPerTexel);
			};
			for (auto viewIt : myCausticViews)
				dispatch(MainKernel::kCaustics, viewIt, SHADER_TYPES_CAUSTIC_PHOTONS_PER_AXIS);
			CommandEncoder(context.cmd).Barrier(PipelineStage::kComputeShader, Access::kShaderWrite, PipelineStage::kComputeShader, Access::kShaderRead);
			for (auto viewIt : myCausticViews)
				dispatch(MainKernel::kCausticsResolve, viewIt, 1);
		});

	// the scattering materials' back faces, depth only: how thick they are where the Scatter pass sees them
	myScatterBackPass = myGraph.AddPass(
		"Scatter Back",
		[this, useCulled](FrameGraph::PassBuilder& builder)
		{
			builder.DepthAttachment(myScatterBackDepth, LoadOp::kClear);
			useCulled(builder);
			builder.Contents(SubpassContents::kSecondaryCommandBuffers);
		},
		[this](FrameGraph::PassContext& context) { InternalDrawViews(context, *myFrame.inputs, ListId::kScatterBack); });

	// the scattering materials' surfaces, lit as the light entering them (FragmentScatter), which the main pass blurs
	// over them by their volume's radius (see SubsurfaceScattering in the shaders)
	myScatterPass = myGraph.AddPass(
		"Scatter",
		[this, useCulled](FrameGraph::PassBuilder& builder)
		{
			useCulled(builder);
			builder.ColorAttachment(myScatter, LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
			builder.ColorAttachment(myScatterAlbedo, LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
			builder.DepthAttachment(myScatterDepth, LoadOp::kClear);
			builder.Use(myScatterBackDepth, ResourceUse::Sampled(PipelineStage::kFragmentShader));
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kFragmentShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kFragmentShader)); // the Ocean Light volume's (see LightWater)
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kFragmentShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
			builder.Use(myShadowTransmittance, ResourceUse::Sampled(PipelineStage::kFragmentShader));
			builder.Contents(SubpassContents::kSecondaryCommandBuffers);
		},
		[this](FrameGraph::PassContext& context) { InternalDrawViews(context, *myFrame.inputs, ListId::kScatter); });

	// the scattering light blurred over the surfaces by their diffusion profile, once per pixel (ComputeScatter), then
	// denoised (ComputeScatterDenoise)
	auto scatterKernel = [this, kernel](FrameGraph::PassContext& context, ComputePipelineVariant variant)
	{
		auto extent = myGraph.GetExtent();
		kernel(context, variant, extent.width, extent.height);
	};
	myScatterBlurPass = myGraph.AddPass(
		"Scatter Blur",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myScatter, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myScatterDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myScatterAlbedo, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myScatterNoisy, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, scatterKernel](FrameGraph::PassContext& context)
		{
			scatterKernel(context, KernelVariant(MainKernel::kScatter));
		});
	myScatterDenoisePass = myGraph.AddPass(
		"Scatter Denoise",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myScatterNoisy, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myScatterDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myScatterLight, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, scatterKernel](FrameGraph::PassContext& context)
		{
			scatterKernel(context, KernelVariant(MainKernel::kScatterDenoise));
		});

	// the pre-pass: the main list's opaque draws' depth and geometry normals (the first phase, the draws seen last frame,
	// then the late ones, as the main pass's were: the occlusion culling's depth is the pre-pass's), which the main pass
	// then shades over, each pixel once (DepthTest::kEqual), and the traced shadows start from
	auto prepass = [&](bool late)
	{
		auto load = late ? LoadOp::kLoad : LoadOp::kClear;
		return myGraph.AddPass(
			late ? "Prepass Late" : "Prepass",
			[this, load, useCulled](FrameGraph::PassBuilder& builder)
			{
				useCulled(builder);
				builder.ColorAttachment(myPrepassNormal, load, StoreOp::kStore, ClearValue{.color = {0.5F, 0.5F, 1.0F, 0.0F}});
				builder.ColorAttachment(myPrepassMotion, load, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
				if (myVisibilityBuffer)
					builder.ColorAttachment(myPrepassVisibility, load, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
				builder.DepthAttachment(myDepth, load);
				builder.Contents(SubpassContents::kSecondaryCommandBuffers);
				// the sea's cascades, which its vertices are displaced by (see OceanPlaceVertex)
				for (auto image : myOceanImages)
					builder.Use(image, ResourceUse::Sampled(PipelineStage::kVertexShader));
			},
			[this, late](FrameGraph::PassContext& context)
			{ InternalDrawViews(context, *myFrame.inputs, ListId::kMain, late, true); });
	};
	// the main pass: the views, each in its viewport, over the pre-pass's depth. alpha 0 where nothing opaque is drawn
	// (opaque draws write alpha 1): there ComputeMain draws the environment
	auto mainPass = [&](MainPassPhase phase, bool late = false)
	{
		// (the visibility buffer's shading wrote the color first, see the Main Visibility pass)
		auto load = phase == MainPassPhase::kOpaque && !late && !myVisibilityBuffer ? LoadOp::kClear : LoadOp::kLoad;
		return myGraph.AddPass(
			late ? "Main Late" : (phase == MainPassPhase::kOpaque ? "Main" : "Main Transmissive"),
			[this, load, phase, &useOitLists, useCulled](FrameGraph::PassBuilder& builder)
			{
				useCulled(builder);
				// the indirect lighting's probes, and the voxels (where they are inside something)
				builder.Use(myGiIrradiance, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				for (auto buffer : myGiVoxels)
					builder.Use(buffer, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				// sampled in the general layout the resolve writes them in (see gGiVolumes)
				for (auto volume : myGiVolumes)
					builder.Use(volume, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				// the air between a surface and what its rays and its glass show (see AerialPerspectiveBetween), and the sky
				// from the eye in mirrors (SkyRadiance)
				for (auto volume : myAerialPerspective)
					builder.Use(volume, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
				builder.ColorAttachment(myColor, load, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
				// (the sea's cascades and foam, where its surface is drawn here: with no visibility buffer to shade it from; and
				// its cascades for the waterline on what it shades, see LightWaterAt)
				bool seaDrawn = phase == MainPassPhase::kOpaque && !myVisibilityBuffer;
				for (auto image : myOceanImages)
					builder.Use(image, ResourceUse::Sampled(seaDrawn ? PipelineStage::kVertexShader | PipelineStage::kFragmentShader : PipelineStage::kFragmentShader));
				if (seaDrawn)
					for (auto image : myOceanFoamImages)
						builder.Use(image, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				// (the transmissive phase's rough glass's light: none where no fragment keeps any)
				if (phase == MainPassPhase::kTransmissive)
					builder.ColorAttachment(myGlassLight, LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
				builder.DepthAttachment(myDepth, LoadOp::kLoad);
				useOitLists(builder, PipelineStage::kFragmentShader, kOitAccess);
				builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
					builder.Use(shadow, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kFragmentShader)); // the Ocean Light volume's (see LightWater)
				// (and what its focusing scales, where the caustics are apart from the upscaler's history: see OceanBeamApart)
				builder.Use(myOceanBeam, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderWrite));
				builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kFragmentShader)); // and in the environment (see CloudEnvironmentAt)
				builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myShadowTransmittance, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				if (phase == MainPassPhase::kTransmissive)
				{
					builder.Use(myTransmission, ResourceUse::Sampled(PipelineStage::kFragmentShader));
					builder.Use(myTransmissionSurface, ResourceUse::Sampled(PipelineStage::kFragmentShader));
					builder.Use(myGlassHistory, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				}
				builder.Use(myScatterLight, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				builder.Use(myShadowMask, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				for (auto image : myGiNearHistory)
					builder.Use(image, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				for (auto image : myGiNearShown) // (with the final gather, what it shows: see GiNearAtFragment)
					builder.Use(image, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				// (and the pixels' surfaces where a traced hit is on the screen takes what that shows, see TracedIndirectSeen)
				for (auto image : myGiNearHistoryDistance)
					builder.Use(image, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myGiSides, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				// the emitters' light, and the pixels' surfaces a traced hit's lookup of it checks (see TracedEmitterSeen), and
				// the traced pixels' points and surfaces the untraced specular takes their highlights of (EmitterSpecular)
				for (auto image : {myEmitterHistory[0], myEmitterHistory[1], myEmitterPixelSurfaces[0], myEmitterPixelSurfaces[1],
								   myEmitterSurfaces[0], myEmitterSurfaces[1]})
					builder.Use(image, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myEmitterReservoirs, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				// (and the caustics' cells, which a traced hit the screen hides takes, see TracedEmitterHidden)
				builder.Use(myEmitterCausticCells, ResourceUse::Storage(PipelineStage::kFragmentShader, Access::kShaderRead));
				builder.Use(myEmitterCausticLight, ResourceUse::Sampled(PipelineStage::kFragmentShader));
				builder.Contents(SubpassContents::kSecondaryCommandBuffers);
			},
			[this, phase, late](FrameGraph::PassContext& context)
			{
				InternalDrawViews(
					context,
					*myFrame.inputs,
					phase == MainPassPhase::kOpaque ? ListId::kMain : ListId::kMainTransmissive,
					late);
			});
	};
	// the indirect lighting (see gi.slang): the voxels (again when the model changes), lit, their levels, the probes'
	// rays through them, blended into the probes, and the probes resolved per voxel, which the main pass shades with.
	// each kernel's dispatches in a pass read what the one before wrote: barriers between them
	// a gi kernel over count threads, in rows (see GiThread)
	auto giKernel = [kernel](
						FrameGraph::PassContext& context, MainKernel entryPoint, uint64_t count, uint32_t clip, uint32_t step = 0, uint32_t jobBase = 0,
						uint16_t specialization = 0)
	{
		constexpr uint64_t kRow = SHADER_TYPES_GI_ROW;
		auto rows = (count + kRow - 1) / kRow;
		ENSUREF(rows <= 65535, "the indirect lighting's {} threads are more than a dispatch takes", count);
		kernel(
			context,
			KernelVariant(entryPoint, specialization),
			static_cast<uint32_t>(std::min(count, kRow)),
			static_cast<uint32_t>(std::max<uint64_t>(rows, 1)),
			jobBase,
			0,
			0,
			step,
			clip);
	};
	auto computeBarrier = [](CommandBufferHandle cmd)
	{
		CommandEncoder(cmd).Barrier(
			PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite, PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite);
	};
	// per clip updated this frame (see gi::MakeClipmap, GiData::updated): those moved or new are voxelized, every one is
	// lit and its probes updated
	auto clips = [this](auto&& fn)
	{
		for (uint32_t clipIt = 0; clipIt < myGiClipmap.clips.size(); clipIt++)
			if (clipIt >= myGiClipClocks.size() || myGiClipClocks[clipIt].updated)
				fn(clipIt, myGiClipmap.clips[clipIt]);
	};
	// the pre-pass before the indirect lighting's passes (it was after them): GI Seen reads its depth (see below), and
	// nothing of theirs is the pre-pass's
	prepass(false);

	// the clouds' noises and weather (see ComputeCloudNoise), when they are first on and when the weather's setting
	// changes, and their shadow's map (ComputeCloudShadow), a share of it each frame they cast one: before the passes
	// that light anything, which read it wherever they take the air's light (see LightClouds, CloudShadowAt)
	myCloudNoisePass = myGraph.AddPass(
		"Cloud Noise",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto noise : myCloudNoise)
				builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			ComputePipelineVariant variant = KernelVariant(MainKernel::kCloudNoise);
			auto& binding = bindKernel(context, variant);
			// (z the shape's slices, the detail's, then the weather's one: see ComputeCloudNoise)
			CommandEncoder(context.cmd).DispatchThreads(
				binding.GetComputeLaunchParameters(variant),
				std::max(SHADER_TYPES_CLOUD_WEATHER_SIZE, SHADER_TYPES_CLOUD_SHAPE_SIZE),
				std::max(SHADER_TYPES_CLOUD_WEATHER_SIZE, SHADER_TYPES_CLOUD_SHAPE_SIZE),
				SHADER_TYPES_CLOUD_SHAPE_SIZE + SHADER_TYPES_CLOUD_DETAIL_SIZE + 1);
		});
	myCloudShadowPass = myGraph.AddPass(
		"Cloud Shadow",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto noise : myCloudNoise)
				builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (read: what a texel held, for how much the shadow near the eye changes, counted for the host: see
			// myCloudShadowRate)
			for (auto shadow : myCloudShadow)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// (a texel of each block of the levels whose turn it is, or all of every level's, the levels side by side: see
			// ComputeCloudShadow; none while the turns rest, myCloudShadowTurnCount)
			uint32_t size = myCloudShadowAll ? SHADER_TYPES_CLOUD_SHADOW_SIZE : SHADER_TYPES_CLOUD_SHADOW_SIZE / SHADER_TYPES_CLOUD_SHADOW_TURN;
			uint32_t levels = myCloudShadowAll ? SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT : myCloudShadowTurnCount;
			if (levels > 0)
				kernel(context, KernelVariant(MainKernel::kCloudShadow), size * levels, size);
			// (and the texels that entered each level at its seams: a band either side of each, per level and axis; see
			// ComputeCloudShadowSeam)
			if (myCloudShadowBand != 0)
				kernel(
					context,
					KernelVariant(MainKernel::kCloudShadowSeam),
					SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT * 4 * myCloudShadowBand,
					SHADER_TYPES_CLOUD_SHADOW_SIZE);
		});
	// diagnostic: the gpu's air at world's probes from the first view's eye (SPEEDO_AIR_DUMP, see ComputeAirProbes), every
	// frame it is set (where the clouds' images are made, or there are no clouds), into the frame index's gAirDump, which
	// the host writes at exit
	myAirProbesPass = myGraph.AddPass(
		"Air Probes",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto noise : myCloudNoise)
				builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (what it writes is the host's, outside the graph)
			builder.SideEffects();
		},
		[kernel](FrameGraph::PassContext& context)
		{ kernel(context, KernelVariant(MainKernel::kAirProbes), SHADER_TYPES_AIR_PROBE_COUNT, 1); });
	// and their volume about the eye (see ComputeCloudVolume), all of it in the frames that make it again (see Record),
	// before the passes that light them (Cloud Environment, Clouds)
	myCloudVolumePass = myGraph.AddPass(
		"Cloud Volume",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto noise : myCloudNoise)
				builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// (a thread per column of each level, the levels side by side along x)
			kernel(
				context,
				KernelVariant(MainKernel::kCloudVolume),
				SHADER_TYPES_CLOUD_VOLUME_SIZE * SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT,
				SHADER_TYPES_CLOUD_VOLUME_SIZE);
		});
	// the buffers made for a clipmap hold whatever their memory held before: zero before anything reads them (the
	// kernels guard against what isn't finite, but a finite value that is wrong is light; made over Bistro's, the
	// volumes of the square were cyan and red for a while)
	myGiClearPass = myGraph.AddPass(
		"GI Clear",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : {myGiVoxels[0], myGiVoxels[1], myGiStaticVoxels[0], myGiStaticVoxels[1], myGiRadiance, myGiDirect, myGiKept, myGiAhead, myGiRays, myGiIrradiance, myGiProbeDepth, myGiFlags, myGiVisibility})
				builder.Use(buffer, ResourceUse::TransferDestination());
			for (auto buffer : myGiCache)
				builder.Use(buffer, ResourceUse::TransferDestination());
			// the volumes too: the resolve writes only the blocks near a surface, and a lookup's filter reaches into the
			// ones beside them
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::TransferDestination());
		},
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder encoder(context.cmd);
			for (auto buffer : {myGiVoxels[0], myGiVoxels[1], myGiStaticVoxels[0], myGiStaticVoxels[1], myGiRadiance, myGiDirect, myGiKept, myGiAhead, myGiRays, myGiIrradiance, myGiProbeDepth, myGiFlags, myGiVisibility})
				encoder.FillBuffer(context.graph.GetBuffer(buffer), 0, 0, 0);
			for (auto buffer : myGiCache)
				encoder.FillBuffer(context.graph.GetBuffer(buffer), 0, 0, 0);
			for (auto volume : myGiVolumes)
				context.graph.GetImage(volume).Clear(context.cmd, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}}, ImageLayout::kTransferDestination);
		});
	// a clip voxelized starts from the static voxels kept, shifted by how far it moved (none of them when all of it is
	// voxelized again), so that only what scrolled in is voxelized
	myGiShiftPass = myGraph.AddPass(
		"GI Shift",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : myGiStaticVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// (what the voxels kept, carried with them through the frame's radiance: see ComputeGiShift)
			builder.Use(myGiKept, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiRadiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// (and how far their entries' fast means are ahead, through the direct radiance)
			builder.Use(myGiAhead, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiDirect, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, giKernel, clips](FrameGraph::PassContext& context)
		{
			clips(
				[&](uint32_t clip, const gi::Layout& layout)
				{
					if (myGiClipJobs[clip].voxelize)
						giKernel(context, MainKernel::kGiShift, layout.voxelCount, clip);
				});
		});
	myGiVoxelizePass = myGraph.AddPass(
		"GI Voxelize",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, giKernel, clips](FrameGraph::PassContext& context)
		{
			clips(
				[&](uint32_t clip, const gi::Layout&)
				{
					const auto& jobs = myGiClipJobs[clip];
					if (jobs.voxelize && jobs.count > 0)
						giKernel(context, MainKernel::kGiVoxelize, jobs.triangleCount, clip, jobs.count, jobs.base);
				});
		});
	// the static voxels kept, and each frame what moves voxelized over a copy of them
	myGiKeepPass = myGraph.AddPass(
		"GI Keep",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::TransferSource());
			for (auto buffer : myGiStaticVoxels)
				builder.Use(buffer, ResourceUse::TransferDestination());
		},
		[this, clips](FrameGraph::PassContext& context)
		{
			// the clips voxelized this frame only: the others' voxels hold what moved last frame
			clips(
				[&](uint32_t clip, const gi::Layout& layout)
				{
					static_assert(sizeof(GiVoxelSurface) == sizeof(GiVoxelEmission));
					if (myGiClipJobs[clip].voxelize)
						for (size_t halfIt = 0; halfIt < myGiVoxelBuffers.size(); halfIt++)
							CommandEncoder(context.cmd).CopyBuffer(
								myGiVoxelBuffers[halfIt], myGiStaticVoxelBuffers[halfIt], layout.voxelCount * sizeof(GiVoxelSurface), layout.data.voxelFirst * sizeof(GiVoxelSurface));
				});
		});
	// the static voxels' direct light, kept (gGiDirect, and its part the lights don't change, gGiKept): when a clip is
	// voxelized, or the lights change
	myGiLightStaticPass = myGraph.AddPass(
		"GI Light Static",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (read: what the voxels kept, carried by GI Shift)
			builder.Use(myGiRadiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			// (read: how far the entries' fast means are ahead, carried by GI Shift, and written back)
			builder.Use(myGiDirect, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiAhead, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiKept, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, giKernel, clips](FrameGraph::PassContext& context)
		{
			clips(
				[&](uint32_t clip, const gi::Layout& layout)
				{
					// a thread per voxel, or per voxel of this update's share (see GiClipClock::relightPhase)
					if (myGiClipJobs[clip].voxelize || myGiClipClocks[clip].relight)
					{
						uint64_t phases = std::max<uint32_t>(myGiClipClocks[clip].relightPhaseCount, 1);
						giKernel(context, MainKernel::kGiLightStatic, (layout.voxelCount + phases - 1) / phases, clip);
					}
				});
		});
	myGiRestorePass = myGraph.AddPass(
		"GI Restore",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : myGiStaticVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiFlags, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[this, giKernel, clips](FrameGraph::PassContext& context)
		{
			// the blocks something moving was in last frame only
			clips([&](uint32_t clip, const gi::Layout& layout) { giKernel(context, MainKernel::kGiRestore, layout.flagCount, clip); });
		});
	myGiVoxelizeMovingPass = myGraph.AddPass(
		"GI Voxelize Moving",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, giKernel, clips](FrameGraph::PassContext& context)
		{
			clips(
				[&](uint32_t clip, const gi::Layout&)
				{ giKernel(
					  context, MainKernel::kGiVoxelize, uint64_t{myGiMovingTriangleCount} * SHADER_TYPES_GI_VOXELIZE_MOVING_PARTS, clip, myGiMovingJobCount, myGiMovingJobBase); });
		});
	// the voxels lit (by the lights, and by the probes' light of the last frame off them: the light bounces on, a bounce
	// a frame), their levels, the probes' rays, the probes blended from them, and each voxel's probes, for the shading and
	// the next frame's bounce. every clip is lit and has its levels before any is traced (rays go on into the coarser
	// clips), and every clip's probes are updated before any is resolved
	// the cache's pool grown (see InternalPlanGi): the pages it had copied into the new one, and its free list, which the
	// GI pass then adds the new pages to (ComputeGiCachePrepare)
	myGiCacheGrowPass = myGraph.AddPass(
		"GI Cache Grow",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto buffer : myGiCache)
				builder.Use(buffer, ResourceUse::TransferDestination());
			builder.Use(myGiCacheFree, ResourceUse::TransferDestination());
		},
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder encoder(context.cmd);
			// what the frames before wrote to the old buffers, under the ids the new ones are bound to now: the graph
			// tracks the ids, so their writes aren't made visible to these reads but here
			encoder.Barrier(PipelineStage::kComputeShader, Access::kShaderWrite, PipelineStage::kTransfer, Access::kTransferRead);
			for (size_t wordIt = 0; wordIt < myGiCache.size(); wordIt++)
				encoder.CopyBuffer(myGiCacheGrowPages[wordIt], context.graph.GetBuffer(myGiCache[wordIt]), myGiCacheGrowFirst * kGiCachePageSize);
			encoder.CopyBuffer(myGiCacheGrowFree, context.graph.GetBuffer(myGiCacheFree), (2 + static_cast<uint64_t>(myGiCacheGrowFirst)) * sizeof(uint32_t));
		});
	// the surface cache's blocks the frame's pixels' lookups will read, stamped from the pre-pass's depth before the GI
	// pass decides where its filter runs (see ComputeGiSeen)
	myGiSeenPass = myGraph.AddPass(
		"GI Seen",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto buffer : myGiStaticVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiFlags, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kGiSeen), extent.width, extent.height);
		});
	// the world cache (docs/world-cache-plan.md): the frame's counters emptied, and all of it where it is made anew, before
	// the GI pass's surface cache rays add their samples to it (see GiWorldAdd)
	myGiWorldClearPass = myGraph.AddPass(
		"GI World Clear",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myGiWorld, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder encoder(context.cmd);
			encoder.FillBuffer(context.graph.GetBuffer(myGiWorld), 0, myGiWorldInit ? 0 : SHADER_TYPES_GI_WORLD_COUNTER_COUNT * sizeof(uint32_t), 0);
		});
	myGiPass = myGraph.AddPass(
		"GI",
		[this](FrameGraph::PassBuilder& builder)
		{
			// on the compute queue where the device runs one apart and its gpus gain from this work there (Apple's,
			// AsyncComputeWork::kTracing): its work overlaps the graphics queue's passes up to the first that uses what it
			// wrote. with it the traced shadows' chain (Shadow Classify to Shadow Denoise Y): what gains is the two queues'
			// work in balance, and of the sets measured on Metal this one gave the shortest frame where the frame is long;
			// more chains beside them gave it back (docs/backends-plan.md, "Async compute")
			if (myAsyncComputeWork == AsyncComputeWork::kTracing)
				builder.AsyncCompute();
			builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiRadiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiDirect, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (the emitters' light the voxels keep: the frame's lighting takes it from the surface cache's entries, see
			// ComputeGiLight, and the rays' hits read it, GiHitLit)
			builder.Use(myGiKept, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			// (the surface cache's entries' lead, which its rays' hits read: GiCacheUpdate)
			builder.Use(myGiAhead, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiRays, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiIrradiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiProbeDepth, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiFlags, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			for (auto buffer : {myGiCache[0], myGiCache[1], myGiCache[2], myGiCache[3], myGiCacheRecords[0], myGiCacheRecords[1], myGiCacheRecords[2], myGiCacheTables, myGiCacheFree})
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			for (auto buffer : myGiStaticVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, giKernel, computeBarrier, clips](FrameGraph::PassContext& context)
		{
			auto cmd = context.cmd;
			// each step skippable by name, to measure it (framegraph::Skipped)
			using framegraph::Skipped;
			if (!Skipped("GI Light"))
				clips([&](uint32_t clip, const gi::Layout& layout) { giKernel(context, MainKernel::kGiLight, layout.voxelCount, clip); });
			// the flags: the blocks near a surface (by the blocks the lighting stamped), and that spread along each axis
			// (each step reads the one before's)
			for (uint32_t stepIt = 0; stepIt < 4 && !Skipped("GI Flags"); stepIt++)
			{
				computeBarrier(cmd);
				clips([&](uint32_t clip, const gi::Layout& layout) { giKernel(context, MainKernel::kGiFlags, layout.flagCount, clip, stepIt); });
			}
			computeBarrier(cmd);
			if (myGiProbes != 0 && !Skipped("GI Trace"))
				clips([&](uint32_t clip, const gi::Layout& layout)
					  {
						  giKernel(
							  context, MainKernel::kGiTrace, static_cast<uint64_t>(layout.probeCount) * myGiRayCountThisFrame, clip, 0, 0,
							  static_cast<uint16_t>((myGiTraceBvh ? myGiHitSkipped : 0U) | myCloudsSkipped));
					  });
			computeBarrier(cmd);
			constexpr uint64_t kTexelCount = SHADER_TYPES_GI_DEPTH_SIDE * SHADER_TYPES_GI_DEPTH_SIDE;
			if (myGiProbes != 0 && !Skipped("GI Probe Update"))
				clips([&](uint32_t clip, const gi::Layout& layout)
					  { giKernel(context, MainKernel::kGiProbeUpdate, static_cast<uint64_t>(layout.probeCount) * kTexelCount, clip); });
			computeBarrier(cmd);
			// the cache's storage: the free list made or grown, then the pages of the blocks no longer near a surface
			// freed, before the resolve takes pages for the blocks new to it (see GiCachePopPage)
			if (myGiSurfaceCacheOn && !Skipped("GI Cache Release"))
			{
				giKernel(context, MainKernel::kGiCachePrepare, myGiCachePrepareThreadCount, 0);
				computeBarrier(cmd);
				clips([&](uint32_t clip, const gi::Layout& layout) { giKernel(context, MainKernel::kGiCacheRelease, layout.flagCount, clip); });
				computeBarrier(cmd);
			}
			if (!Skipped("GI Resolve"))
			{
				// (the traced one without what the frame leaves unused, see myResolveSkipped)
				MainKernel resolve = myGiTraceBvh ? MainKernel::kGiResolveTraced : MainKernel::kGiResolve;
				uint16_t skipped = myGiTraceBvh ? static_cast<uint16_t>(myResolveSkipped | myGiHitSkipped) : uint16_t{0};
				clips([&](uint32_t clip, const gi::Layout& layout)
					  { giKernel(context, resolve, static_cast<uint64_t>(layout.flagCount) * SHADER_TYPES_GI_GROUP_SIZE, clip, 0, 0, skipped); });
			}
			// the surface cache's light filtered, a pass at a time (its noise first, see ComputeGiCacheFilter), and blended
			// into what the resolve wrote, where it is on
			if (myGiSurfaceCacheOn && !Skipped("GI Cache Filter"))
			{
				for (uint32_t passIt = 0; passIt <= myGiCacheFilterPassCount; passIt++)
				{
					computeBarrier(cmd);
					clips([&](uint32_t clip, const gi::Layout& layout)
						  { giKernel(context, MainKernel::kGiCacheFilter, static_cast<uint64_t>(layout.flagCount) * SHADER_TYPES_GI_GROUP_SIZE, clip, passIt); });
				}
			}
		});

	// and the world cache's frame of sums folded into its cells' means, a thread a slot (see ComputeGiWorldFold)
	myGiWorldFoldPass = myGraph.AddPass(
		"GI World Fold",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myGiStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, giKernel, computeBarrier](FrameGraph::PassContext& context)
		{
			giKernel(context, MainKernel::kGiWorldFold, myGiWorldSlotCount, 0);
			computeBarrier(context.cmd);
			// (its passes a-trous, each reading the one before's: see ComputeGiWorldFilter)
			for (uint32_t passIt = 0; passIt < 3; passIt++)
			{
				giKernel(context, MainKernel::kGiWorldFilter, myGiWorldSlotCount, 0, passIt);
				computeBarrier(context.cmd);
			}
		});

	// diagnostic (SPEEDO_RAY_QUERY_REPLAY, see gfx/rayquerywatch.h): the rays replayed, each so many times a frame, after
	// the indirect lighting's (whose rays they were)
	if (RayQueryReplayRayCount() > 0)
		myGraph.AddPass(
			"Ray Query Replay",
			[](FrameGraph::PassBuilder& builder) { builder.SideEffects(); },
			[kernel](FrameGraph::PassContext& context)
			{
				kernel(
					context, KernelVariant(MainKernel::kRayQueryReplay), RayQueryReplayRayCount(),
					RayQueryReplayRepeatCount());
			});

	// occlusion culling: the depth pyramid of what the pre-pass drew first (the draws seen last frame), level by level
	// (each dispatch reads the one before: barriers between them, within the pass)
	myDepthPyramidPass = myGraph.AddPass(
		"Depth Pyramid",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myDepthPyramid, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[pyramid](FrameGraph::PassContext& context) { pyramid(context, 0); });
	// then the rest of the main list's draws, those it doesn't hide (and the transmissive phase's)
	myCullLatePass = myGraph.AddPass(
		"Cull Late",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCullCounts, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullCommands, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myCullStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myCullVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myDepthPyramid, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(
				context,
				KernelVariant(MainKernel::kCull),
				myCullLateMaxCandidateCount,
				static_cast<uint32_t>(myCullJobs.size()) - myCullMainLateJobBase,
				myCullMainLateJobBase);
		});
	myPrepassLatePass = prepass(true);

	// the traced shadows (see tracedshadows.slang): a ray per pixel and traced light through the BVHs, from the pre-pass's
	// depth, then filtered over each penumbra's width (rows, then columns), for the main pass's opaque fragments
	auto screenKernel = [this, kernel](FrameGraph::PassContext& context, MainKernel entryPoint)
	{
		auto extent = myGraph.GetExtent();
		kernel(context, KernelVariant(entryPoint), extent.width, extent.height);
	};
	// the pixels the atlas is sure of decided, the others listed (see ComputeShadowClassify), then traced, each by a thread
	myShadowTraceClearPass = myGraph.AddPass(
		"Shadow Trace Clear",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myShadowTraceList, ResourceUse::TransferDestination());
			builder.Use(myShadowTraceTiles, ResourceUse::TransferDestination());
		},
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder encoder(context.cmd);
			encoder.FillBuffer(context.graph.GetBuffer(myShadowTraceList), 0, sizeof(uint32_t), 0);
			encoder.FillBuffer(context.graph.GetBuffer(myShadowTraceTiles), 0, 0, 0);
		});
	myShadowClassifyPass = myGraph.AddPass(
		"Shadow Classify",
		[this](FrameGraph::PassBuilder& builder)
		{
			if (myAsyncComputeWork == AsyncComputeWork::kTracing) // the traced shadows' chain, beside the GI pass (see there)
				builder.AsyncCompute();
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myShadowTraceList, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myShadowTraceTiles, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myShadowRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myShadowBlocker, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[screenKernel](FrameGraph::PassContext& context) { screenKernel(context, MainKernel::kShadowClassify); });
	myShadowTracePass = myGraph.AddPass(
		"Shadow Trace",
		[this](FrameGraph::PassBuilder& builder)
		{
			if (myAsyncComputeWork == AsyncComputeWork::kTracing) // (see Shadow Classify)
				builder.AsyncCompute();
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myShadowTraceList, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myShadowRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myShadowBlocker, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[kernel](FrameGraph::PassContext& context)
		{ kernel(context, KernelVariant(MainKernel::kShadowTrace), SHADER_TYPES_SHADOW_TRACE_THREAD_COUNT, 1); });
	myShadowDenoiseXPass = myGraph.AddPass(
		"Shadow Denoise X",
		[this](FrameGraph::PassBuilder& builder)
		{
			if (myAsyncComputeWork == AsyncComputeWork::kTracing) // (see Shadow Classify)
				builder.AsyncCompute();
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowRaw, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowBlocker, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowTraceTiles, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myShadowRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[screenKernel](FrameGraph::PassContext& context) { screenKernel(context, MainKernel::kShadowDenoiseX); });
	myShadowDenoiseYPass = myGraph.AddPass(
		"Shadow Denoise Y",
		[this](FrameGraph::PassBuilder& builder)
		{
			if (myAsyncComputeWork == AsyncComputeWork::kTracing) // (see Shadow Classify)
				builder.AsyncCompute();
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowBlocker, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowTraceTiles, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myShadowMask, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[screenKernel](FrameGraph::PassContext& context) { screenKernel(context, MainKernel::kShadowDenoiseY); });

	// the indirect lighting's near field (see ginear.slang): a ray from every other pixel each way of the pre-pass's depth
	// through the BVHs, a few voxels long (the radiance of what it meets, or the volume's light along it from its end),
	// then filtered over the traced pixels around on the same surface (rows, then columns), for the main pass's opaque
	// fragments
	myGiNearPass = myGraph.AddPass(
		"GI Near",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiRadiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (the environment, which the rays that meet nothing take: see GiNearTrace)
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myGiNearRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiNearFarRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// (the last frame's filter's guide, where each traced pixel's surface was then: see GiNearGuideLast)
			builder.Use(myGiNearGuide, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearGuideLast, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiNearSurface, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite)); // (for the filter's taps)
			// (the final gather's rays are blended into its histories first, see GiNearAccumulated: what the last frame
			// showed, for the light around a pixel, the far light's history, how the rays changed both, and the clouds'
			// shadow for how far a ray is blended in, GiNearLeastBlend)
			for (auto image : {myGiNearShown[0], myGiNearShown[1], myGiNearFarHistory[0], myGiNearFarHistory[1]})
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : {myGiNearChange, myGiNearFarChange})
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			for (auto shadow : myCloudShadow)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
			// (the final gather's: the frame before's light at each pixel, for what its rays meet that no voxel can light,
			// see GiNearTrace's around; the history images alternate, the last frame's the one GI Near Temporal doesn't write.
			// and the last frame's composite, what the surfaces sent the eye, with the motion to find a point in it)
			for (auto image : myGiNearHistory)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassMotion, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// (the resampled rays' reservoirs: the last frame's read, the frame's written, see GiNearRestir)
			for (auto image : myGiNearReservoir)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// every myGiNearStride-th pixel each way (see ComputeGiNear); the path traced reference's samples in the rays'
			// place while its view shows (ComputeGiNearReference: every pixel, its pipeline made when first shown)
			auto extent = myGraph.GetExtent();
			kernel(
				context,
				myGiPathReferenceOn
					? KernelVariant(MainKernel::kGiNearReference)
					: KernelVariant(
						  MainKernel::kGiNear,
						  static_cast<uint16_t>(myGiNearHitSkipped | (myGiGatherOn && myStateTiers ? kGatherHitSkipped : 0U))),
				(extent.width + myGiNearStride - 1) / myGiNearStride,
				(extent.height + myGiNearStride - 1) / myGiNearStride);
		});
	// the filter at the traced pixels, a thread each (see ComputeGiNearX)
	auto nearKernel = [this, kernel](FrameGraph::PassContext& context, MainKernel entryPoint)
	{
		auto extent = myGraph.GetExtent();
		kernel(
			context,
			KernelVariant(entryPoint),
			(extent.width + myGiNearStride - 1) / myGiNearStride,
			(extent.height + myGiNearStride - 1) / myGiNearStride);
	};
	// with the final gather's rays resampled, their reservoirs reused over the traced pixels around, and what they make
	// blended into the histories (see ComputeGiNearReuse), a thread a traced pixel
	myGiNearReusePass = myGraph.AddPass(
		"GI Near Reuse",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassMotion, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myGiNearReservoir)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiNearGuideLast, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : {myGiNearRaw, myGiNearFarRaw, myGiNearChange, myGiNearFarChange})
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			for (auto image : {myGiNearShown[0], myGiNearShown[1], myGiNearFarHistory[0], myGiNearFarHistory[1]})
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
			for (auto image : {myGiNearHistory[0], myGiNearHistory[1], myGiNearHistoryDistance[0], myGiNearHistoryDistance[1]})
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[nearKernel](FrameGraph::PassContext& context) { nearKernel(context, MainKernel::kGiNearReuse); });
	myGiNearXPass = myGraph.AddPass(
		"GI Near X",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearRaw, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearFarRaw, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearGuideLast, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearSurface, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiNearFarRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiNearFarShareRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiNearGuideRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiNearGuideShareRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[nearKernel](FrameGraph::PassContext& context) { nearKernel(context, MainKernel::kGiNearX); });
	myGiNearYPass = myGraph.AddPass(
		"GI Near Y",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearFarRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearFarShareRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearGuideRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearGuideShareRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearGuideLast, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearSurface, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearGuide, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myGiNear, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[nearKernel](FrameGraph::PassContext& context) { nearKernel(context, MainKernel::kGiNearY); });
	// then per pixel, upsampled from the traced pixels around and accumulated over frames: the last frame's history
	// reprojected and blended with this frame's (the images the frame's parity says, read and written in the general layout,
	// see SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE)
	myGiNearTemporalPass = myGraph.AddPass(
		"GI Near Temporal",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassMotion, ResourceUse::Sampled(PipelineStage::kComputeShader)); // what moves, by its motion
			builder.Use(myGiNear, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// (the final gather's rays as the rays' pass blended them and how they changed the histories, its far light's
			// history, and what the main pass shows: see GiNearAccumulated)
			builder.Use(myGiNearRaw, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGiNearFarRaw, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : {myGiNearShown[0], myGiNearShown[1], myGiNearFarHistory[0], myGiNearFarHistory[1]})
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			for (auto image : {myGiNearChange, myGiNearFarChange})
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds', for how fast it changes at a pixel (see CloudShadowFrames)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto image : {myGiNearHistory[0], myGiNearHistory[1], myGiNearHistoryDistance[0], myGiNearHistoryDistance[1]})
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kGiNearTemporal), extent.width, extent.height);
		});
	// the lookups' sides at every pixel of the pre-pass's depth (see ComputeGiSides): which voxels around it see its
	// point, traced where one of them is marked apart, for the main pass's opaque fragments' lookups (a ray query in the
	// main pass made it slower wherever it ran)
	myGiSidesPass = myGraph.AddPass(
		"GI Sides",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiDirect, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiSides, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			for (auto image : myGiSidesHistory)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kGiSides), extent.width, extent.height);
		});

	// emissive surfaces as lights (see emitters.slang): every stride-th pixel each way of the pre-pass's depth resamples
	// emitter points into its reservoir, reusing the last frame's (and its neighbors'), and traces the chosen one's shadow
	// ray through the BVHs; the light filtered over the traced pixels around on the same surface (rows, then columns), a
	// texel per traced pixel, then upsampled to every pixel and accumulated over frames there (the images of the frame's
	// parity), which the main pass's opaque fragments take
	auto tracedKernel = [this, kernel](FrameGraph::PassContext& context, MainKernel entryPoint)
	{
		auto extent = myGraph.GetExtent();
		uint32_t stride = myEmitterStride;
		kernel(context, KernelVariant(entryPoint), (extent.width + stride - 1) / stride, (extent.height + stride - 1) / stride);
	};
	myEmitterSamplePass = myGraph.AddPass(
		"Emitter Sample",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterReservoirs, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			for (auto image : myEmitterSurfaces)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[tracedKernel](FrameGraph::PassContext& context) { tracedKernel(context, MainKernel::kEmitterSample); });
	myEmitterShadePass = myGraph.AddPass(
		"Emitter Shade",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterReservoirs, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myEmitterRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			for (auto image : myEmitterSurfaces)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// the last frame's pixels' surfaces, for whether a traced pixel's point is newly seen (see EmitterNew)
			for (auto image : myEmitterPixelSurfaces)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		},
		[tracedKernel](FrameGraph::PassContext& context) { tracedKernel(context, MainKernel::kEmitterShade); });
	// more samples where the traced pixels are newly seen (see ComputeEmitterNew): a group of threads per traced pixel
	myEmitterNewPass = myGraph.AddPass(
		"Emitter New",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			uint32_t stride = myEmitterStride;
			kernel(
				context,
				KernelVariant(MainKernel::kEmitterNew),
				((extent.width + stride - 1) / stride) * SHADER_TYPES_EMITTER_NEW_THREAD_COUNT,
				(extent.height + stride - 1) / stride);
		});
	myEmitterXPass = myGraph.AddPass(
		"Emitter X",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterRaw, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[tracedKernel](FrameGraph::PassContext& context) { tracedKernel(context, MainKernel::kEmitterX); });
	myEmitterYPass = myGraph.AddPass(
		"Emitter Y",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterFiltered, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[tracedKernel](FrameGraph::PassContext& context) { tracedKernel(context, MainKernel::kEmitterY); });
	// the emitters' caustics (see ComputeEmitterCaustics): the cells of the world the photons land in (see
	// EmitterCausticCellFind), emptied where they hold nothing of this model's yet: made at a resize, the caustics just
	// begun, another model
	myEmitterCausticCellsClearPass = myGraph.AddPass(
		"Emitter Caustic Cells Clear",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myEmitterCausticCells, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{
			CommandEncoder(context.cmd)
				.FillBuffer(
					context.graph.GetBuffer(myEmitterCausticCells), 0,
					uint64_t{myEmitterCausticCellCount} * SHADER_TYPES_EMITTER_CAUSTIC_CELL_WORD_COUNT * sizeof(uint32_t), 0);
		});
	// the photons traced from the emitters through the glass into the cells
	myEmitterCausticsPass = myGraph.AddPass(
		"Emitter Caustics",
		[this](FrameGraph::PassBuilder& builder)
		{ builder.Use(myEmitterCausticCells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite)); },
		[this, kernel](FrameGraph::PassContext& context)
		{ kernel(context, KernelVariant(MainKernel::kEmitterCaustics), myEmitterCausticsThisFrame, 1); });
	// after them, the frame's share of the cells looked after (see ComputeEmitterCausticCells)
	myEmitterCausticCellsPass = myGraph.AddPass(
		"Emitter Caustic Cells",
		[this](FrameGraph::PassBuilder& builder)
		{ builder.Use(myEmitterCausticCells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite)); },
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(
				context, KernelVariant(MainKernel::kEmitterCausticCells),
				myEmitterCausticCellCount / SHADER_TYPES_EMITTER_CAUSTIC_CELL_SLICE_COUNT, 1);
		});
	// and the cells' light at every pixel (see ComputeEmitterCausticLight), which the readers of the emitters' light add
	myEmitterCausticLightPass = myGraph.AddPass(
		"Emitter Caustic Light",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// (written too: the cells a pixel takes are stamped as used)
			builder.Use(myEmitterCausticCells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myEmitterCausticLight, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kEmitterCausticLight), extent.width, extent.height);
		});
	// then per pixel: upsampled from the traced pixels around and accumulated over frames (see ComputeEmitterTemporal)
	myEmitterTemporalPass = myGraph.AddPass(
		"Emitter Temporal",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myEmitterFiltered, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myEmitterSurfaces)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// and the untraced specular's highlights: the last frame's gathered by the same reprojection into the frame's
			// image, which the visibility buffer's shading blends the frame's into (see EmitterSpecularOverFrames)
			for (auto image : {myEmitterHistory[0], myEmitterHistory[1], myEmitterPixelSurfaces[0], myEmitterPixelSurfaces[1],
							   myEmitterSpecular[0], myEmitterSpecular[1]})
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kEmitterTemporal), extent.width, extent.height);
		});

	// the clouds in the environment (see ComputeCloudEnvironment): their map of the sky from the eye, a share of its first
	// level each frame they are on, its mips, and what they change of the environment's irradiance. after the sky's
	// view from the eye, which the map's far clouds fade into; what shades before them in the frame takes the last
	// frame's
	myCloudEnvironmentPass = myGraph.AddPass(
		"Cloud Environment",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto noise : myCloudNoise)
				builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // (their light: see CloudLightAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myCloudEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// (a texel of each block in turn: see ComputeCloudEnvironment)
			uint32_t size = SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE / myCloudEnvironmentSide;
			kernel(context, KernelVariant(MainKernel::kCloudEnvironment), size, size);
		});
	myCloudEnvironmentMipsPass = myGraph.AddPass(
		"Cloud Environment Mips",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myCloudEnvironment, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{ context.graph.GetImage(myCloudEnvironment).GenerateMips(context.cmd, ImageLayout::kTransferDestination); });
	myCloudIrradiancePass = myGraph.AddPass(
		"Cloud Irradiance",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{ kernel(context, KernelVariant(MainKernel::kCloudIrradiance), SHADER_TYPES_CLOUD_IRRADIANCE_SIZE, SHADER_TYPES_CLOUD_IRRADIANCE_SIZE); });
	// and the fog's, by height (see ComputeFogIrradiance): a group per level below the last, after the clouds' map, which
	// the sky it changes has in front of it
	myFogIrradiancePass = myGraph.AddPass(
		"Fog Irradiance",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(
				context, KernelVariant(MainKernel::kFogIrradiance), SHADER_TYPES_FOG_IRRADIANCE_SIZE * (SHADER_TYPES_FOG_IRRADIANCE_LEVEL_COUNT - 1),
				SHADER_TYPES_FOG_IRRADIANCE_SIZE);
		});

	// the aerial perspective's volume, which ComputeMain applies (see ComputeAerialPerspective): a thread per cell and view,
	// lit through the sun's shadow views where they cast its light shafts. before the reflections' rays and the main
	// passes, whose rays and glass read it for the air between a surface and what they show (AerialPerspectiveBetween)
	myAerialPerspectivePass = myGraph.AddPass(
		"Aerial Perspective",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// the indirect lighting's light around the air (see AerialPerspectiveAmbient): the probes', which of them a voxel
			// sees, and the voxels' beside surfaces
			builder.Use(myGiIrradiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myAerialPerspective)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			for (auto history : myAerialPerspectiveHistory) // the last frame's read, the frame's written
				builder.Use(history, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myBackdropShadows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			ComputePipelineVariant variant = KernelVariant(MainKernel::kAerialPerspective);
			auto& binding = bindKernel(context, variant);
			auto viewCount = std::min<uint32_t>(static_cast<uint32_t>(myFrame.inputs->viewports.size()), SHADER_TYPES_SPLIT_VIEW_COUNT);
			CommandEncoder(context.cmd).DispatchThreads(
				binding.GetComputeLaunchParameters(variant), SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT, viewCount);
		});

	// the fog's near volume (see ComputeFogCull, ComputeFogScattering, ComputeFogIntegrate): how far each cell's pixels
	// see, from the main depth, then its cells lit, a thread per cell, through the shadow views, the probes and the BVHs as
	// the aerial perspective's, then summed along their rays, a thread per ray, which AerialPerspectiveAt reads with the
	// aerial perspective's volume
	myFogCullPass = myGraph.AddPass(
		"Fog Cull",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// (whether the eye is under the waves, OceanEyeDepth: the medium the cells hold, which their history checks)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto cells : myFogScattering)
				builder.Use(cells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			ComputePipelineVariant variant = KernelVariant(MainKernel::kFogCull);
			auto& binding = bindKernel(context, variant);
			auto viewCount = std::min<uint32_t>(static_cast<uint32_t>(myFrame.inputs->viewports.size()), SHADER_TYPES_SPLIT_VIEW_COUNT);
			CommandEncoder(context.cmd).DispatchThreads(binding.GetComputeLaunchParameters(variant), myFogVolumeSize[0], myFogVolumeSize[1], viewCount);
		});
	myFogScatteringPass = myGraph.AddPass(
		"Fog Scattering",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader)); // (a cell's point is before what its pixel sees)
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// the indirect lighting's light around the air (see AerialPerspectiveAmbient): the probes', which of them a voxel
			// sees, and the voxels' beside surfaces
			builder.Use(myGiIrradiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (under the sea, the water's diffuse light under the Ocean Light volume's shadow, see OceanCellDiffuse)
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto cells : myFogScattering) // the last frame's read, the frame's written
				builder.Use(cells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			ComputePipelineVariant variant = KernelVariant(MainKernel::kFogScattering);
			auto& binding = bindKernel(context, variant);
			auto viewCount = std::min<uint32_t>(static_cast<uint32_t>(myFrame.inputs->viewports.size()), SHADER_TYPES_SPLIT_VIEW_COUNT);
			// (a block wider each way across: the blocks are offset every frame)
			CommandEncoder(context.cmd).DispatchThreads(
				binding.GetComputeLaunchParameters(variant),
				myFogVolumeSize[0] + SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE,
				myFogVolumeSize[1] + SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE,
				myFogVolumeSize[2] * viewCount);
		});
	myFogIntegratePass = myGraph.AddPass(
		"Fog Integrate",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto cells : myFogScattering)
				builder.Use(cells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (under the sea the shafts: the Ocean Light volume, and whether the eye is under the waves, OceanEyeDepth)
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, bindKernel](FrameGraph::PassContext& context)
		{
			ComputePipelineVariant variant = KernelVariant(MainKernel::kFogIntegrate);
			auto& binding = bindKernel(context, variant);
			auto viewCount = std::min<uint32_t>(static_cast<uint32_t>(myFrame.inputs->viewports.size()), SHADER_TYPES_SPLIT_VIEW_COUNT);
			CommandEncoder(context.cmd).DispatchThreads(binding.GetComputeLaunchParameters(variant), myFogVolumeSize[0], myFogVolumeSize[1], viewCount);
		});

	// the clouds' rays, each frame they are on (see ComputeClouds: through the aerial perspective's and the fog's volumes
	// for the air in front of them), and their image (ComputeCloudsResolve), which the composite lays over the backdrop
	myCloudsPass = myGraph.AddPass(
		"Clouds",
		[this](FrameGraph::PassBuilder& builder)
		{
			// both on the compute queue where the device runs one apart and its gpus gain from this work there (PC's,
			// AsyncComputeWork::kVolumes): of the sets measured on NVIDIA's with Vulkan, these two took the most off the
			// frame (Bistro at 2560x1440 0.48 ms; docs/backends-plan.md, "Async compute")
			if (myAsyncComputeWork == AsyncComputeWork::kVolumes)
				builder.AsyncCompute();
			for (auto noise : myCloudNoise)
				builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // (their light: see CloudLightAt)
			for (auto volume : myAerialPerspective)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader)); // where a ray meets what is drawn
			for (auto rays : myCloudRays)
				builder.Use(rays, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(
				context,
				KernelVariant(MainKernel::kClouds),
				(extent.width + SHADER_TYPES_CLOUD_DOWNSCALE - 1) / SHADER_TYPES_CLOUD_DOWNSCALE,
				(extent.height + SHADER_TYPES_CLOUD_DOWNSCALE - 1) / SHADER_TYPES_CLOUD_DOWNSCALE);
		});
	myCloudsResolvePass = myGraph.AddPass(
		"Clouds Resolve",
		[this](FrameGraph::PassBuilder& builder)
		{
			if (myAsyncComputeWork == AsyncComputeWork::kVolumes) // (see Clouds)
				builder.AsyncCompute();
			for (auto rays : myCloudRays)
				builder.Use(rays, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto clouds : myClouds) // the last frame's read (through its storage view), the frame's written
				builder.Use(clouds, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kCloudsResolve), extent.width, extent.height);
		});
	// and their path traced reference in those two passes' place while its view shows (see ComputeCloudReference): a
	// path a pixel a frame into their image, the mean of the frames the view holds still
	myCloudReferencePass = myGraph.AddPass(
		"Cloud Reference",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto noise : myCloudNoise)
				builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myAerialPerspective)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // (the sky where a path leaves them, see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader)); // where a path meets what is drawn
			for (auto clouds : myClouds) // the last frame's read, the frame's written
				builder.Use(clouds, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kCloudReference), extent.width, extent.height);
		});

	// the visibility buffer's shading (see ComputeMainVisibility): the opaque triangles' pixels shaded from what the
	// pre-pass wrote, every view's at once, before Main draws the rest over them (the blended draws, points and lines),
	// loading the color. where the frame has materials with an extended layer and without, its tiles are sorted first (Main
	// Visibility Classify, into gVisibilityTiles, emptied before), and the kernel specialized without the extended layers
	// shades the tiles without them, the generic kernel those with, in the one pass (Main Visibility)
	if (myVisibilityBuffer)
	{
		auto visibilityUses = [this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myPrepassVisibility, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myColor, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// the sea's cascades, its pixels' corners displaced and their normals, roughness and foam (see OceanPlaceVertex,
			// OceanPixelAt)
			for (auto image : myOceanImages)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myOceanFoamImages)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// what Main's fragments read
			builder.Use(myGiIrradiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto buffer : myGiVoxels)
				builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
			// (and what its focusing scales, where the caustics are apart from the upscaler's history: see OceanBeamApart)
			builder.Use(myOceanBeam, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
			builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the sky from the eye (see SkyGlow)
			builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myShadowTransmittance, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myScatterLight, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowMask, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myGiNearHistory)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiSides, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myEmitterHistory)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myEmitterCausticCells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myEmitterCausticLight, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// the traced pixels' points and surfaces, which the untraced specular takes the emitters' highlights of (see
			// EmitterSpecular)
			builder.Use(myEmitterReservoirs, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto image : myEmitterSurfaces)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// and over frames: the last frame's Emitter Temporal gathered at the pixel, and the frame's written (see
			// EmitterSpecularOverFrames)
			for (auto image : myEmitterSpecular)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			// the traced reflections' rays, and what is predicted along the glossy one and its weight (see
			// TracedReflectionRecord, TracedCoatRecord)
			builder.Use(myReflectionRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myReflectionWeight, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myReflectionRay, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myReflectionCoat, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// a list's indirect dispatch and tiles (see VisibilityTileFirst)
			builder.Use(
				myVisibilityTiles,
				{.stages = PipelineStage::kDrawIndirect | PipelineStage::kComputeShader,
				 .access = Access::kIndirectCommandRead | Access::kShaderRead});
		};
		// what the main list's fragments take (see InternalDrawViews)
		auto prepassImages = [this]
		{
			return (myShadowsTraced ? SHADER_TYPES_PREPASS_IMAGE_SHADOW_MASK : 0U) | (myGiNearOn ? SHADER_TYPES_PREPASS_IMAGE_GI_NEAR : 0U) |
				   (myGiSidesOn ? SHADER_TYPES_PREPASS_IMAGE_GI_SIDES : 0U) | (myEmittersOn ? SHADER_TYPES_PREPASS_IMAGE_EMITTERS : 0U);
		};
		// a list of tiles' shading, by its kernel: its thread group counts the list's first three words or the next three
		auto shadeList = [this, bindKernel, prepassImages](FrameGraph::PassContext& context, uint32_t list, uint16_t specialization)
		{
			bindKernel(
				context,
				KernelVariant(MainKernel::kMainVisibility, static_cast<uint16_t>(specialization | myShadingSkipped)),
				0, 0, 0, 0, 0, prepassImages(), list);
			CommandEncoder(context.cmd)
				.DispatchIndirect(context.graph.GetBuffer(myVisibilityTiles), 3 * (list - SHADER_TYPES_VISIBILITY_TILES_SPECIALIZED) * sizeof(uint32_t));
		};
		myVisibilityClearPass = myGraph.AddPass(
			"Main Visibility Clear",
			[this](FrameGraph::PassBuilder& builder) { builder.Use(myVisibilityTiles, ResourceUse::TransferDestination()); },
			[this](FrameGraph::PassContext& context)
			{
				// no tiles in either list: thread group counts of 0, 1 and 1
				constexpr std::array<uint32_t, 6> kEmpty{0, 1, 1, 0, 1, 1};
				CommandEncoder(context.cmd).UpdateBuffer(context.graph.GetBuffer(myVisibilityTiles), 0, std::as_bytes(std::span(kEmpty)));
			});
		myVisibilityClassifyPass = myGraph.AddPass(
			"Main Visibility Classify",
			[this](FrameGraph::PassBuilder& builder)
			{
				builder.Use(myPrepassVisibility, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myVisibilityTiles, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
				builder.Use(myVisibilityStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			},
			[this, kernel](FrameGraph::PassContext& context)
			{
				// (a group's threads a pixel of each of its tiles: SHADER_TYPES_VISIBILITY_CLASSIFY_TILE_COUNT times fewer
				// each way)
				auto extent = myGraph.GetExtent();
				constexpr uint32_t kTileCount = SHADER_TYPES_VISIBILITY_CLASSIFY_TILE_COUNT;
				kernel(
					context,
					KernelVariant(MainKernel::kMainVisibilityClassify),
					(extent.width + (kTileCount * SHADER_TYPES_VISIBILITY_TILE_SIZE) - 1) / (kTileCount * SHADER_TYPES_VISIBILITY_TILE_SIZE) *
						SHADER_TYPES_VISIBILITY_TILE_SIZE,
					(extent.height + (kTileCount * SHADER_TYPES_VISIBILITY_TILE_SIZE) - 1) / (kTileCount * SHADER_TYPES_VISIBILITY_TILE_SIZE) *
						SHADER_TYPES_VISIBILITY_TILE_SIZE);
			});
		myGraph.AddPass(
			"Main Visibility",
			visibilityUses,
			[this, kernel, prepassImages, shadeList](FrameGraph::PassContext& context)
			{
				// both lists in one pass: their tiles are apart, so the dispatches need no barrier between them (as
				// passes of their own, the graph put one there, both writing the color)
				if (myVisibilityTiered)
				{
					shadeList(context, SHADER_TYPES_VISIBILITY_TILES_SPECIALIZED, SHADER_TYPES_LAYERS_EXTENDED);
					shadeList(context, SHADER_TYPES_VISIBILITY_TILES_GENERIC, 0);
					return;
				}
				auto extent = myGraph.GetExtent();
				kernel(
					context,
					KernelVariant(MainKernel::kMainVisibility, static_cast<uint16_t>(myVisibilitySpecialization | myShadingSkipped)),
					extent.width, extent.height, 0, 0, 0, 0, 0, prepassImages());
			});

		// the sea's path traced reference, while its view shows (see ComputeOceanReference): a path a sea pixel a frame
		// from where the visibility buffer has its surface (a large frame's pixels in turn), each pixel's paths' mean
		// while the view and the sea hold still in an image of its own, and from there in the main color in the
		// shading's place
		myOceanReferencePass = myGraph.AddPass(
			"Ocean Reference",
			[this](FrameGraph::PassBuilder& builder)
			{
				builder.Use(myPrepassVisibility, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
				for (auto image : myOceanImages)
					builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
				for (auto image : myOceanFoamImages)
					builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
				// (the sky where a path leaves the sea, its clouds and the fog toward it: see EnvironmentRadianceSeenFrom; and
				// the clouds' shadow on the sun's light, LightClouds)
				for (auto shadow : myCloudShadow)
					builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
				builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
				builder.Use(myOceanReference, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
				builder.Use(myColor, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			},
			[this, kernel](FrameGraph::PassContext& context)
			{
				auto extent = myGraph.GetExtent();
				kernel(context, KernelVariant(MainKernel::kOceanReference), extent.width, extent.height);
			});

		// the pixels with a ray the shading recorded, listed for the Reflection Trace pass (see ComputeReflectionList), the
		// list emptied first: no pixels, and thread group counts of 0, 1 and 1
		myReflectionListClearPass = myGraph.AddPass(
			"Reflection List Clear",
			[this](FrameGraph::PassBuilder& builder) { builder.Use(myReflectionList, ResourceUse::TransferDestination()); },
			[this](FrameGraph::PassContext& context)
			{
				constexpr std::array<uint32_t, SHADER_TYPES_REFLECTION_LIST_FIRST_PIXEL_WORD> kEmpty{0, 1, 1, 0};
				CommandEncoder(context.cmd).UpdateBuffer(context.graph.GetBuffer(myReflectionList), 0, std::as_bytes(std::span(kEmpty)));
			});
		myReflectionListPass = myGraph.AddPass(
			"Reflection List",
			[this](FrameGraph::PassBuilder& builder)
			{
				builder.Use(myReflectionWeight, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionCoat, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionList, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			},
			[this, kernel](FrameGraph::PassContext& context)
			{
				// a thread per pixel traced this frame: each stride's square's one (see ReflectionStride)
				auto extent = myGraph.GetExtent();
				uint32_t stride = 1U << ((myFrame.inputs->pushConstants.traced >> SHADER_TYPES_TRACED_STRIDE_SHIFT) & 3U);
				kernel(context, KernelVariant(MainKernel::kReflectionList), (extent.width + stride - 1) / stride, (extent.height + stride - 1) / stride);
			});

		// the reflections' rays the shading recorded, traced (see ComputeReflectionTrace): the glossy ones' samples, and the
		// clearcoat's difference added to the main color. a kernel of its own, so that the shading's has no ray queries
		// (each of its copies of a hit's shading took KosmicKrisp a minute to compile), specialized without the glass
		// where there is none (see TracedPath)
		myReflectionTracePass = myGraph.AddPass(
			"Reflection Trace",
			[this](FrameGraph::PassBuilder& builder)
			{
				builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionWeight, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionRay, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionCoat, ResourceUse::Sampled(PipelineStage::kComputeShader));
				// the pixels listed, and the dispatch's thread group counts (see ComputeReflectionList)
				builder.Use(
					myReflectionList,
					{.stages = PipelineStage::kDrawIndirect | PipelineStage::kComputeShader, .access = Access::kIndirectCommandRead | Access::kShaderRead});
				builder.Use(myReflectionRaw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
				builder.Use(myColor, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
				// what a hit's shading reads (see TracedHitRadiance), the air between the surface and the hit, and the sky
				// from the eye (SkyRadiance)
				builder.Use(myGiIrradiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				for (auto volume : myAerialPerspective)
					builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
				for (auto buffer : myGiVoxels)
					builder.Use(buffer, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				// the emitters' light the view gathered where a hit is on the screen (see TracedEmitterSeen), and the
				// caustics' cells where the screen hides it (TracedEmitterHidden)
				for (auto image : {myEmitterHistory[0], myEmitterHistory[1], myEmitterPixelSurfaces[0], myEmitterPixelSurfaces[1]})
					builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myEmitterCausticCells, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myEmitterCausticLight, ResourceUse::Sampled(PipelineStage::kComputeShader));
				// and the indirect light the final gather has where a hit is on the screen, and the pixels' surfaces it checks
				// (see TracedIndirectSeen)
				for (auto image : myGiNearShown)
					builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
				for (auto image : myGiNearHistoryDistance)
					builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				for (auto volume : myGiVolumes)
					builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
				for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
					builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the Ocean Light volume's (see LightWater)
				builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
				builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
				builder.Use(myShadowTransmittance, ResourceUse::Sampled(PipelineStage::kComputeShader));
			},
			[this, bindKernel](FrameGraph::PassContext& context)
			{
				bindKernel(
					context,
					KernelVariant(MainKernel::kReflectionTrace, static_cast<uint16_t>(myVisibilityNoGlass | myReflectionHitSkipped | myCloudsSkipped)));
				CommandEncoder(context.cmd).DispatchIndirect(context.graph.GetBuffer(myReflectionList), 0);
			});

		// the traced glossy reflections' samples (see traced.slang): filtered along rows, then columns, then over frames (the
		// history the frame's parity says), and added to the main color by the specular's weight, before what draws over it
		// or reads it (Main's blended surfaces and points, the transmission texture)
		auto reflectionKernel = [this, kernel](FrameGraph::PassContext& context, MainKernel entryPoint)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(entryPoint), extent.width, extent.height);
		};
		myReflectionXPass = myGraph.AddPass(
			"Reflection X",
			[this](FrameGraph::PassBuilder& builder)
			{
				builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionRaw, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionWeight, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			},
			[reflectionKernel](FrameGraph::PassContext& context) { reflectionKernel(context, MainKernel::kReflectionX); });
		myReflectionYPass = myGraph.AddPass(
			"Reflection Y",
			[this](FrameGraph::PassBuilder& builder)
			{
				builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionWeight, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionFiltered, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			},
			[reflectionKernel](FrameGraph::PassContext& context) { reflectionKernel(context, MainKernel::kReflectionY); });
		myReflectionTemporalPass = myGraph.AddPass(
			"Reflection Temporal",
			[this](FrameGraph::PassBuilder& builder)
			{
				builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionFiltered, ResourceUse::Sampled(PipelineStage::kComputeShader));
				builder.Use(myReflectionWeight, ResourceUse::Sampled(PipelineStage::kComputeShader));
				for (auto image : {myReflectionHistory[0], myReflectionHistory[1], myReflectionSurface[0], myReflectionSurface[1]})
					builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
				builder.Use(myColor, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			},
			[reflectionKernel](FrameGraph::PassContext& context) { reflectionKernel(context, MainKernel::kReflectionTemporal); });
	}

	myMainPass = mainPass(MainPassPhase::kOpaque);
	myMainLatePass = mainPass(MainPassPhase::kOpaque, true);

	// transmissive materials see the opaque scene behind them: copied, compressed by its brightness (see
	// TransmissionCompress), with mips for their roughness
	myTransmissionPass = myGraph.AddPass(
		"Transmission",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myColor, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myTransmission, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// the air between the eye and the opaque scene, at its depth; and the pixels' surfaces (myTransmissionSurface)
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myTransmissionSurface, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			for (auto volume : myAerialPerspective)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (and the caustics put back, where the main pass kept them apart: see OceanBeamApart)
			builder.Use(myOceanBeam, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myOceanImages) // (the waterline, see OceanSwingAt)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kTransmissionCopy), extent.width, extent.height);
		});
	myTransmissionMipsPass = myGraph.AddPass(
		"Transmission Mips",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myTransmission, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{ context.graph.GetImage(myTransmission).GenerateMips(context.cmd, ImageLayout::kTransferDestination); });
	// the transmissive phase's pre-pass: its transmissive draws' depth over the opaque scene's, which the phase then
	// shades at (DepthTest::kEqual, tested first: see FragmentMain), the nearest of them at each pixel once. writing
	// their depth as they were shaded, they were run before their depth test, as a fragment that may cut itself out
	// is: every one the opaque scene hides was shaded too, its rays traced, and then dropped (Bistro's windows on the
	// far sides of its buildings, most of the phase's time)
	myTransmissivePrepass = myGraph.AddPass(
		"Transmissive Prepass",
		[this, useCulled](FrameGraph::PassBuilder& builder)
		{
			useCulled(builder);
			builder.DepthAttachment(myDepth, LoadOp::kLoad);
			builder.Contents(SubpassContents::kSecondaryCommandBuffers);
		},
		[this](FrameGraph::PassContext& context)
		{ InternalDrawViews(context, *myFrame.inputs, ListId::kMainTransmissive, false, true); });
	myTransmissivePhase = mainPass(MainPassPhase::kTransmissive);
	// the rough glass's light the transmissive phase wrote, kept for the next frame's fragments to average theirs with
	// (see ComputeGlassHistory)
	myGlassHistoryPass = myGraph.AddPass(
		"Glass History",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myGlassLight, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myGlassHistory, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.SideEffects();
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kGlassHistory), extent.width, extent.height);
		});

	// the frame's depth of what doesn't move, for the next to reproject (see ComputeDepthSave)
	myDepthSavePass = myGraph.AddPass(
		"Depth Save",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPreviousDepth, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = myGraph.GetExtent();
			kernel(context, KernelVariant(MainKernel::kDepthSave), extent.width, extent.height);
		});

	// the sea's spray, where its whitecaps break (see ComputeOceanSpray): its slots' bursts, a thread a slot, each group's
	// live ones gathered and counted, lit as the air is (through the clouds, the fog and the shadows) and seen through it;
	// the groups' counts into their starts and the draw's arguments (ComputeOceanSprayCount); and their sprites into its
	// layer (FragmentSpray: weighted blended, faded where they near what is drawn behind them, by the main depth), which the
	// composite lays over the frame. after the main passes, for their depth
	myOceanSprayPass = myGraph.AddPass(
		"Ocean Spray",
		[this](FrameGraph::PassBuilder& builder)
		{
			// the surface's point under a burst, and whether it broke at its birth
			for (auto image : myOceanImages)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOceanBreaks, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// the air's light at a burst, and the environment's (see LightAttenuation, EnvironmentMean), and the air in front of it
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowTransmittance, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow) // the clouds' (see LightClouds)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myAerialPerspective)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanSpray, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myOceanSprayCounts, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[kernel](FrameGraph::PassContext& context)
		{ kernel(context, KernelVariant(MainKernel::kOceanSpray), SHADER_TYPES_OCEAN_SPRAY_SLOT_COUNT, 1); });
	myOceanSprayCountPass = myGraph.AddPass(
		"Ocean Spray Count",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myOceanSprayCounts, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myOceanSprayDraw, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[kernel](FrameGraph::PassContext& context)
		{ kernel(context, KernelVariant(MainKernel::kOceanSprayCount), SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE, 1); });
	myOceanSprayDrawPass = myGraph.AddPass(
		"Ocean Spray Draw",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.ColorAttachment(myOceanSprayImages[0], LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
			builder.ColorAttachment(myOceanSprayImages[1], LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {1.0F, 1.0F, 1.0F, 1.0F}});
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kVertexShader | PipelineStage::kFragmentShader));
			builder.Use(myOceanSpray, ResourceUse::Storage(PipelineStage::kVertexShader, Access::kShaderRead));
			builder.Use(myOceanSprayCounts, ResourceUse::Storage(PipelineStage::kVertexShader, Access::kShaderRead));
			builder.Use(myOceanSprayDraw, ResourceUse::Indirect());
		},
		[this](FrameGraph::PassContext& context) { InternalDrawSpray(context); });

	// the frame's exposure histogram, emptied for ComputeMain to count into
	myGraph.AddPass(
		"Exposure Clear",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myExposureHistogram, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{
			constexpr auto kHistogramSize = SHADER_TYPES_FRAME_HISTOGRAM_BINS * sizeof(uint32_t);
			CommandEncoder(context.cmd).FillBuffer(
				context.graph.GetBuffer(myExposureHistogram), myFrame.inputs->frameIndex * kHistogramSize, kHistogramSize, 0);
		});

	// the backdrop, the transparency's resolve, exposure and tonemapping, into the swapchain image (ComputeMain); or, with
	// temporal upscaling, the backdrop and the transparency's resolve at the render size (Composite), which the Upscale
	// passes reconstruct at the output's and Sharpen maps into the swapchain image (see upscale.slang). a thread per pixel of what
	// each writes; the output's image is bound in its slot before the frame records (see Record), and the passes that
	// write it declare it, so that it is in the general layout by then
	auto outputKernel = [this](FrameGraph::PassContext& context, ComputePipelineVariant variant, Extent2d extent)
	{
		const auto& inputs = *myFrame.inputs;
		auto cmd = context.cmd;
		auto& binding = InternalBinding(context);

		binding.BindLayoutAuto(myFrame.mainLayout, PipelineBindPoint::kCompute);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES);
		// the backdrop's: the views, the environment and its sampler; and the transparency lists
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW);
		binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		binding.BindPipelineAuto(cmd, variant);

		auto pushConstants = inputs.pushConstants;
		binding.PushConstants(cmd, std::as_bytes(std::span(&pushConstants, 1)));

		CommandEncoder(cmd).DispatchThreads(binding.GetComputeLaunchParameters(variant), extent.width, extent.height);
	};
	auto useComposited = [this, &useOitLists](FrameGraph::PassBuilder& builder)
	{
		builder.Use(myColor, ResourceUse::Sampled(PipelineStage::kComputeShader));
		builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the distances' histogram
		builder.Use(myGiStatisticsId, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite)); // the dump's pixel
		// the blocks the pixels' lookups read, for the surface cache (see GiMarkSeen)
		builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
		builder.Use(myGiFlags, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		useOitLists(builder, PipelineStage::kComputeShader, Access::kShaderRead);
		builder.Use(myExposureHistogram, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		for (auto volume : myAerialPerspective)
			builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		builder.Use(myFogVolume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		builder.Use(myGiWorld, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		builder.Use(mySkyEyeView, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // the backdrop's sky
		builder.Use(myOceanEnvironment, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and the water's (see OceanEnvironmentAt)
		builder.Use(myBackdropShadows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead)); // and its shafts
		for (auto clouds : myClouds) // and its clouds, filtered (see CloudsOver)
			builder.Use(clouds, ResourceUse::Sampled(PipelineStage::kComputeShader));
		builder.Use(myCloudEnvironment, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and in the environment (see CloudEnvironmentAt)
		builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		for (auto image : myOceanSprayImages) // the sea's spray's layer, where it has one
			builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
		// (and their noises, for what they let through of the sun's and the moon's disks: see CloudDiskTransmittance)
		for (auto noise : myCloudNoise)
			builder.Use(noise, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		builder.Use(myCloudWeather, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		// (what the waves' focusing scales, made its share of the composite, where the caustics are apart: see OceanBeamApart)
		builder.Use(myOceanBeam, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
	};
	myComputeMainPass = myGraph.AddPass(
		"ComputeMain",
		[this, &useComposited](FrameGraph::PassBuilder& builder)
		{
			useComposited(builder);
			builder.Use(myOutput, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myUiBlurSource, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, outputKernel](FrameGraph::PassContext& context)
		{ outputKernel(context, KernelVariant(MainKernel::kMain), GetOutput().GetTarget(myFrame.inputs->outputIndex).GetExtent()); });
	myCompositePass = myGraph.AddPass(
		"Composite",
		[this, &useComposited](FrameGraph::PassBuilder& builder)
		{
			useComposited(builder);
			builder.Use(myComposite, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, outputKernel](FrameGraph::PassContext& context) { outputKernel(context, KernelVariant(MainKernel::kMain), myGraph.GetExtent()); });
	// FSR 3.1's passes (see upscale.slang): the reconstructed previous depth cleared to the far plane; the inputs prepared
	// (the dilated depth and motion, the depth pushed to where the points were, the farthest depth, the luma); the shading
	// change's pyramid (and the farthest depth's mean) and the shading change; the reactivity (the dilated reactive masks,
	// the accumulation, the new locks); the luma instability; and the accumulation at the output's size. what is kept from
	// frame to frame, two of each, is declared both, read and written: the frame's parity picks which (see SHADER_TYPES_UPSCALE_PARITY)
	auto useKept = [this](FrameGraph::PassBuilder& builder, std::span<const FrameGraph::ImageId> images)
	{
		for (auto image : images)
			builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
	};
	auto upscaleKernel = [this, outputKernel](FrameGraph::PassContext& context, MainKernel entryPoint, Extent2d extent)
	{ outputKernel(context, KernelVariant(entryPoint), extent); };
	auto halfExtent = [this] { return Extent2d{.width = (myGraph.GetExtent().width + 1) / 2, .height = (myGraph.GetExtent().height + 1) / 2}; };
	myUpscalePasses[0] = myGraph.AddPass(
		"Upscale Clear",
		[this](FrameGraph::PassBuilder& builder) { builder.Use(myUpscaleDepth, ResourceUse::TransferDestination()); },
		[this](FrameGraph::PassContext& context)
		{
			constexpr uint32_t kFarPlane = 0; // 0.0F: depth reversed
			CommandEncoder(context.cmd).FillBuffer(context.graph.GetBuffer(myUpscaleDepth), 0, PixelCount(myGraph.GetExtent()) * sizeof(uint32_t), kFarPlane);
		});
	myUpscalePasses[1] = myGraph.AddPass(
		"Upscale Prepare Inputs",
		[this, useKept](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader)); // and its stencil: what moves
			builder.Use(myPrepassMotion, ResourceUse::Sampled(PipelineStage::kComputeShader)); // what moves, by its motion
			builder.Use(myUpscaleDepth, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			for (auto image : {myUpscaleDilatedDepth, myUpscaleDilatedMotion, myUpscaleFarthestDepth})
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			useKept(builder, myUpscaleLuma);
		},
		[this, upscaleKernel](FrameGraph::PassContext& context) { upscaleKernel(context, MainKernel::kUpscalePrepareInputs, myGraph.GetExtent()); });
	myUpscalePasses[2] = myGraph.AddPass(
		"Upscale Shading Change Pyramid",
		[this, useKept](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myUpscaleDilatedMotion, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myUpscaleFarthestDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			useKept(builder, myUpscaleLuma);
			for (auto image : myUpscaleShadingChangeMips)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myUpscaleFarthestDepthMip, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		// a thread per texel at half the render size (2x2 pixels), a group of 8x8 for 8x8, 4x4 and 2x2 of the levels
		[upscaleKernel, halfExtent](FrameGraph::PassContext& context) { upscaleKernel(context, MainKernel::kUpscaleShadingChangePyramid, halfExtent()); });
	myUpscalePasses[3] = myGraph.AddPass(
		"Upscale Shading Change",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto image : myUpscaleShadingChangeMips)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// (and the surface, the sun's shadow views and the clouds' shadow, for how its light changes: see the kernel's
			// relight)
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassNormal, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myShadowAtlas, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto shadow : myCloudShadow)
				builder.Use(shadow, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myIrradianceChanges, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// (the indirect lighting's light around it, as the air's: AerialPerspectiveAmbient)
			builder.Use(myGiIrradiance, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myGiVisibility, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			for (auto volume : myGiVolumes)
				builder.Use(volume, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myUpscaleShadingChange, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[upscaleKernel, halfExtent](FrameGraph::PassContext& context) { upscaleKernel(context, MainKernel::kUpscaleShadingChange, halfExtent()); });
	myUpscalePasses[4] = myGraph.AddPass(
		"Upscale Prepare Reactivity",
		[this, useKept](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader)); // the reactive mask
			for (auto image : {myUpscaleDilatedDepth, myUpscaleDilatedMotion, myUpscaleShadingChange})
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myUpscaleDepth, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myUpscaleReactive, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			useKept(builder, myUpscaleLuma);
			useKept(builder, myUpscaleAccumulation);
			useKept(builder, std::span(&myUpscaleNewLocks, 1));
		},
		[this, upscaleKernel](FrameGraph::PassContext& context) { upscaleKernel(context, MainKernel::kUpscalePrepareReactivity, myGraph.GetExtent()); });
	myUpscalePasses[5] = myGraph.AddPass(
		"Upscale Luma Instability",
		[this, useKept](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myUpscaleDilatedMotion, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myUpscaleReactive, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myUpscaleLumaInstability, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			useKept(builder, myUpscaleLuma);
			useKept(builder, myUpscaleLumaHistory);
			useKept(builder, myUpscaleAccumulation); // the luma's statistics
		},
		[this, upscaleKernel](FrameGraph::PassContext& context) { upscaleKernel(context, MainKernel::kUpscaleLumaInstability, myGraph.GetExtent()); });
	myUpscalePasses[6] = myGraph.AddPass(
		"Upscale Accumulate",
		[this, useKept](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader));
			// (the shading change's: the light's change its history is taken by, see ComputeUpscaleShadingChange)
			for (auto image : {myUpscaleDilatedMotion, myUpscaleReactive, myUpscaleLumaInstability, myUpscaleFarthestDepthMip, myUpscaleShadingChange})
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			useKept(builder, myUpscaleColor);
			useKept(builder, std::span(&myUpscaleNewLocks, 1));
		},
		[this, upscaleKernel](FrameGraph::PassContext& context)
		{ upscaleKernel(context, MainKernel::kUpscaleAccumulate, GetOutput().GetTarget(myFrame.inputs->outputIndex).GetExtent()); });
	// and the caustics put back into the reconstruction, where the frame kept them apart from its history (see
	// OceanBeamApart), for the passes after
	myUpscaleCausticsPass = myGraph.AddPass(
		"Upscale Caustics",
		[this](FrameGraph::PassBuilder& builder)
		{
			for (auto image : myUpscaleColor)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myOceanBeam, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader)); // (which sample's share)
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOceanLightImage, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myOceanImages) // (the waterline, see OceanSwingAt)
				builder.Use(image, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myUpscaleCaustics, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, upscaleKernel](FrameGraph::PassContext& context)
		{ upscaleKernel(context, MainKernel::kUpscaleCaustics, GetOutput().GetTarget(myFrame.inputs->outputIndex).GetExtent()); });
	// the depth of field (see dof.slang): the frame's circles of confusion from the main depth, the largest per tile
	// (and over its neighbors), the frame at half the output's size with its circles, gathered over each tile's reach,
	// and the frame recomposed through it, which the Lens pass takes in place of the frame; where a real lens is on
	auto dofFrame = [this](FrameGraph::PassBuilder& builder)
	{
		builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader));
		for (auto image : myUpscaleColor)
			builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
		builder.Use(myUpscaleCaustics, ResourceUse::Sampled(PipelineStage::kComputeShader)); // (see UpscaleFrameTexture)
		builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
	};
	auto dofKernel = [this, kernel](FrameGraph::PassContext& context, MainKernel entryPoint, FrameGraph::ImageId image)
	{
		auto extent = context.graph.GetImage(image).GetDesc().extent;
		kernel(context, KernelVariant(entryPoint), extent.width, extent.height);
	};
	myDofTilesPass = myGraph.AddPass(
		"DOF Tiles",
		[this, dofFrame](FrameGraph::PassBuilder& builder)
		{
			dofFrame(builder);
			builder.Use(myDofTiles, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kDofTiles, myDofTiles); });
	myDofTilesDilatePass = myGraph.AddPass(
		"DOF Tiles Dilate",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDofTiles, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myDofTilesDilated, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kDofTilesDilate, myDofTilesDilated); });
	myDofPreparePass = myGraph.AddPass(
		"DOF Prepare",
		[this, dofFrame](FrameGraph::PassBuilder& builder)
		{
			dofFrame(builder);
			builder.Use(myDofHalf, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kDofPrepare, myDofHalf); });
	myDofGatherPass = myGraph.AddPass(
		"DOF Gather",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDofHalf, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myDofTilesDilated, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myDofBlur, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kDofGather, myDofBlur); });
	myDofCompositePass = myGraph.AddPass(
		"DOF Composite",
		[this, dofFrame](FrameGraph::PassBuilder& builder)
		{
			dofFrame(builder);
			builder.Use(myDofBlur, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myDofOut, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kDofComposite, myDofOut); });
	// the motion blur (see motionblur.slang): each pixel's velocity over the shutter from the main depth and the
	// pre-pass's motion (the temporal upscaling's reprojection), the longest per tile and among its neighbors, and the
	// frame (through the depth of field) gathered along it, which the Lens pass takes; where a real lens is on
	myMotionVelocityPass = myGraph.AddPass(
		"Motion Velocity",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myPrepassMotion, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myMotionVelocity, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kMotionVelocity, myMotionVelocity); });
	myMotionTilesPass = myGraph.AddPass(
		"Motion Tiles",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myMotionVelocity, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myMotionTiles, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kMotionTiles, myMotionTiles); });
	myMotionTilesDilatePass = myGraph.AddPass(
		"Motion Tiles Dilate",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myMotionTiles, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myMotionTilesDilated, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kMotionTilesDilate, myMotionTilesDilated); });
	myMotionBlurPass = myGraph.AddPass(
		"Motion Blur",
		[this, dofFrame](FrameGraph::PassBuilder& builder)
		{
			dofFrame(builder);
			builder.Use(myDofOut, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myMotionVelocity, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myMotionTilesDilated, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myMotionBlur, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, dofKernel](FrameGraph::PassContext& context) { dofKernel(context, MainKernel::kMotionBlur, myMotionBlur); });
	// the camera's lens (see LensData, lens.slang): what it makes of the frame at the output's size, reconstructed (the
	// parity's) or composited at it, or through the depth of field and the motion blur, for the final pass; where the
	// lens is on
	myLensPass = myGraph.AddPass(
		"Lens",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader));
			for (auto image : myUpscaleColor)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myUpscaleCaustics, ResourceUse::Sampled(PipelineStage::kComputeShader)); // (see UpscaleFrameTexture)
			builder.Use(myDofOut, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myMotionBlur, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myLensed, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, outputKernel](FrameGraph::PassContext& context)
		{
			outputKernel(
				context, KernelVariant(MainKernel::kLens), GetOutput().GetTarget(myFrame.inputs->outputIndex).GetExtent());
		});
	// the lens's glare (see lens.slang, flare.slang): the lens's image blurred over itself (the Bloom pass: the chain's
	// levels down from it, then each summed back up into the one above, a dispatch each with a barrier between, as the
	// depth pyramid's), the frame's bright blobs found (the Flare Sources pass, into gLensSources, counted in
	// gLensSourceCount, which the Flare Clear pass empties first), and their ghosts and starbursts drawn over black (the
	// Flare pass: the Flare layout's quads, added); the final pass adds the bloom's share and the flares
	myBloomPass = myGraph.AddPass(
		"Bloom",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myLensed, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myBloom, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			const auto& bloom = context.graph.GetImage(myBloom).GetDesc();
			auto levelCount = static_cast<uint32_t>(myBloomViews.size());
			for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
			{
				if (levelIt > 0)
					CommandEncoder(context.cmd).Barrier(
						PipelineStage::kComputeShader, Access::kShaderWrite, PipelineStage::kComputeShader, Access::kShaderRead);
				kernel(
					context, KernelVariant(MainKernel::kBloomDown), bloom.LevelExtent(levelIt).width, bloom.LevelExtent(levelIt).height, 0, levelIt);
			}
			for (uint32_t levelIt = levelCount - 1; levelIt-- > 0;)
			{
				CommandEncoder(context.cmd).Barrier(
					PipelineStage::kComputeShader, Access::kShaderWrite, PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite);
				kernel(context, KernelVariant(MainKernel::kBloomUp), bloom.LevelExtent(levelIt).width, bloom.LevelExtent(levelIt).height, 0, levelIt);
			}
		});
	// the starburst's near field (see ComputeStarburst): the lens's image at half the output's size and each tile's
	// brightest (the Star Tiles pass), then every pixel's spikes gathered from it as far as the tiles around bound them (the
	// Starburst pass, which samples what the first wrote: two passes, since within one a sampled view of what a dispatch
	// wrote read stale memory on KosmicKrisp)
	myStarTilesPass = myGraph.AddPass(
		"Star Tiles",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myLensed, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myStarSource, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myStarTiles, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// a group per tile, a thread per half texel
			auto extent = context.graph.GetImage(myStarSource).GetDesc().extent;
			kernel(context, KernelVariant(MainKernel::kStarTiles), extent.width, extent.height);
		});
	// an anamorphic lens's streaks (see ComputeStreakScan): each row's running sum of the image at half the output's size,
	// a group a row
	myStreakScanPass = myGraph.AddPass(
		"Streak Scan",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myStarSource, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myStreakSum, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = context.graph.GetImage(myStreakSum).GetDesc().extent;
			kernel(context, KernelVariant(MainKernel::kStreakScan), SHADER_TYPES_STREAK_SCAN_THREAD_COUNT, extent.height);
		});
	myStarburstPass = myGraph.AddPass(
		"Starburst",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myLensed, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myStarSource, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myStarTiles, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myStreakSum, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myStar, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			auto extent = context.graph.GetImage(myStar).GetDesc().extent;
			kernel(context, KernelVariant(MainKernel::kStarburst), extent.width, extent.height);
		});
	myFlareClearPass = myGraph.AddPass(
		"Flare Clear",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myLensSourceCount, ResourceUse::TransferDestination());
			builder.Use(myLensSources, ResourceUse::TransferDestination());
		},
		[this](FrameGraph::PassContext& context)
		{
			// the candidates' count each frame; all of it once (the lists are kept from frame to frame)
			CommandEncoder encoder(context.cmd);
			if (!myLensSourcesCleared)
			{
				encoder.FillBuffer(*myLensSourceCountBuffer, 0, 0, 0);
				encoder.FillBuffer(*myLensSourceBuffer, 0, 0, 0);
				myLensSourcesCleared = true;
			}
			else
				encoder.FillBuffer(*myLensSourceCountBuffer, SHADER_TYPES_LENS_SOURCE_CANDIDATES * sizeof(uint32_t), sizeof(uint32_t), 0);
		});
	myFlareSourcesPass = myGraph.AddPass(
		"Flare Sources",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myBloom, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myLensSourceCount, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myLensSources, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			// the depth under each source (its point of the world, see ComputeFlareTrack)
			builder.Use(myDepth, ResourceUse::Sampled(PipelineStage::kComputeShader));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			// a thread per texel of the chain's third level (see ComputeFlareSources)
			const auto& bloom = context.graph.GetImage(myBloom).GetDesc();
			auto level = std::min(2U, bloom.levelCount - 1);
			kernel(context, KernelVariant(MainKernel::kFlareSources), bloom.LevelExtent(level).width, bloom.LevelExtent(level).height);
		});
	myFlareTrackPass = myGraph.AddPass(
		"Flare Track",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myLensSourceCount, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myLensSources, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite));
			builder.Use(myLensed, ResourceUse::Sampled(PipelineStage::kComputeShader));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(context, KernelVariant(MainKernel::kFlareTrack), 1, 1);
			// then each source's size (see ComputeFlareSize): a group of 16x16 threads a source
			CommandEncoder(context.cmd).Barrier(
				PipelineStage::kComputeShader, Access::kShaderWrite, PipelineStage::kComputeShader, Access::kShaderRead | Access::kShaderWrite);
			kernel(context, KernelVariant(MainKernel::kFlareSize), 16 * SHADER_TYPES_LENS_SOURCE_COUNT, 16);
		});
	myFlarePass = myGraph.AddPass(
		"Flare",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.ColorAttachment(myFlare, LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 0.0F}});
			builder.Use(myLensSourceCount, ResourceUse::Storage(PipelineStage::kVertexShader | PipelineStage::kFragmentShader, Access::kShaderRead));
			builder.Use(myLensSources, ResourceUse::Storage(PipelineStage::kVertexShader | PipelineStage::kFragmentShader, Access::kShaderRead));
		},
		[this](FrameGraph::PassContext& context) { InternalDrawFlares(context); });
	mySharpenPass = myGraph.AddPass(
		"Sharpen",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myComposite, ResourceUse::Sampled(PipelineStage::kComputeShader)); // without a reconstruction
			for (auto image : myUpscaleColor)
				builder.Use(image, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			builder.Use(myUpscaleCaustics, ResourceUse::Sampled(PipelineStage::kComputeShader)); // (see UpscaleFrameTexture)
			builder.Use(myLensed, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderRead));
			// sampled (which gives their images the usage: through gTextures a storage image read nothing, invalid)
			builder.Use(myBloom, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myFlare, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myStar, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOutput, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
			builder.Use(myUiBlurSource, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, outputKernel](FrameGraph::PassContext& context)
		{
			outputKernel(
				context, KernelVariant(MainKernel::kSharpen), GetOutput().GetTarget(myFrame.inputs->outputIndex).GetExtent());
		});

	// for the host to read the histogram once the frame is done (see UpdateAutoExposure)
	myGraph.AddPass(
		"Exposure Readback",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myExposureHistogram, ResourceUse::HostRead());
			builder.Use(myCullStatisticsId, ResourceUse::HostRead());
			builder.Use(myGiStatisticsId, ResourceUse::HostRead());
			if (myVisibilityBuffer)
				builder.Use(myVisibilityStatisticsId, ResourceUse::HostRead());
			builder.SideEffects();
		},
		[](FrameGraph::PassContext& /*context*/) {});

	// the ui's frosted panels (the menu bar, menus and popups, as macOS's): the output under them blurred, along x then y,
	// before the ui draws its translucent panels over it. a thread per pixel of each panel (see UiBlurRect), only while
	// there are any
	myUiBlurXPass = myGraph.AddPass(
		"UI Blur X",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myUiBlurSource, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myUiBlurRows, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(context, KernelVariant(MainKernel::kUiBlurX), myUiBlurThreadsX, 1);
		});
	myUiBlurYPass = myGraph.AddPass(
		"UI Blur Y",
		[this](FrameGraph::PassBuilder& builder)
		{
			builder.Use(myUiBlurSource, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myUiBlurRows, ResourceUse::Sampled(PipelineStage::kComputeShader));
			builder.Use(myOutput, ResourceUse::Storage(PipelineStage::kComputeShader, Access::kShaderWrite));
		},
		[this, kernel](FrameGraph::PassContext& context)
		{
			kernel(context, KernelVariant(MainKernel::kUiBlurY), myUiBlurThreadsY, 1);
		});

	// what ends the frame: the window's ui and present, or an image's hand-off to sampling
	myRenderOutputPasses = output.AddFinalPasses(myGraph, myOutput, myFrame);

	// the passes' gpu timings (see GetPassTimings)
	// each run of draws with the same pipeline and state as one indirect draw (see RecordDrawList), unless
	// SPEEDO_INDIRECT_DRAWS=0: direct draws
	const char* indirect = std::getenv("SPEEDO_INDIRECT_DRAWS");
	for (auto& stream : myDrawStreams)
		stream.indirect = indirect == nullptr || std::string_view(indirect) != "0";
	// the shadow atlas's tiles kept from frame to frame while their views don't change (see InternalPlanShadowCache),
	// unless SPEEDO_SHADOW_CACHE=0
	if (const char* cache = std::getenv("SPEEDO_SHADOW_CACHE"); cache != nullptr)
		myShadowCacheOn = std::string_view(cache) != "0";
	// the gpu culls the draws (the Cull passes) where the draws are indirect, unless SPEEDO_GPU_CULLING=0 (the cpu does,
	// by the frustum). it compacts the draws it keeps and counts them (DrawIndexedIndirectCount) where the count is native;
	// where it is emulated (KosmicKrisp: a compute kernel and an encoder split per count) every draw keeps its place, of
	// no instances if culled, drawn by plain indirect draws, which cost nothing measurable there (see CLAUDE.md)
	auto limits = device.GetLimits();
	myAsyncLargeLocalMemory = limits.asyncLargeLocalMemory;
	const char* gpuCulling = std::getenv("SPEEDO_GPU_CULLING");
	myGpuCulling = myDrawStreams.front().indirect && (gpuCulling == nullptr || std::string_view(gpuCulling) != "0");
	myCountEmulated = !limits.drawIndirectCount || limits.drawIndirectCountEmulated;
	// (SPEEDO_SHADER_STATE_TIERS=0: its pipelines and kernels aren't specialized without what the frame leaves unused, to
	// compare; see myShadingSkipped)
	const char* stateTiers = std::getenv("SPEEDO_SHADER_STATE_TIERS");
	myStateTiers = stateTiers == nullptr || std::string_view(stateTiers) != "0";
	// the hit tests each pass's kernel does without (see HitTestsSkipped; none where the shaders have no specialization
	// constants: no kernel is compiled without them)
	auto hits = HitTestsSkippedOfPasses();
	myGiHitSkipped = hits.gi;
	myGiNearHitSkipped = hits.giNear;
	myReflectionHitSkipped = hits.reflection;
	myFragmentHitSkipped = hits.fragment;
	myGiMaxVolumeSide = limits.maxImageDimension3d;
	// the indirect lighting, when FrameInputs::indirectLighting says (View > Rendering Features > Global Illumination... > Indirect Lighting, on by default, SPEEDO_GI=0
	// to start without it), at FrameInputs::giResolution voxels along the scene's longest axis (View > Rendering Features > Global Illumination... > Resolution,
	// SPEEDO_GI_RESOLUTION), and the surface cache's rays a voxel a frame and most samples (see GiData::cacheRayCount)
	if (const char* rays = std::getenv("SPEEDO_GI_CACHE_RAYS"); rays != nullptr && *rays != '\0')
		myGiCacheRayCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(rays, nullptr, 10)), 1U, 64U);
	if (const char* samples = std::getenv("SPEEDO_GI_CACHE_SAMPLES"); samples != nullptr && *samples != '\0')
		myGiCacheSampleCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(samples, nullptr, 10)), 1U, 0xFFFFU);
	if (const char* seen = std::getenv("SPEEDO_GI_CACHE_SEEN_SECONDS"); seen != nullptr && *seen != '\0')
		myGiCacheSeenSeconds = std::clamp(std::strtod(seen, nullptr), 0.0, 60.0);
	if (const char* fast = std::getenv("SPEEDO_GI_CACHE_FAST_SAMPLES"); fast != nullptr && *fast != '\0')
		myGiCacheFastSampleCount = std::min<uint32_t>(static_cast<uint32_t>(std::strtoul(fast, nullptr, 10)), 1024U);
	if (const char* passes = std::getenv("SPEEDO_GI_CACHE_FILTER_PASSES"); passes != nullptr && *passes != '\0')
		myGiCacheFilterPassCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(passes, nullptr, 10)), 1U, 4U);
	if (const char* sigma = std::getenv("SPEEDO_GI_CACHE_SIGMA"); sigma != nullptr && *sigma != '\0')
		myGiCacheSigma = std::max(std::strtof(sigma, nullptr), 0.0F);
	// the world cache (docs/world-cache-plan.md): on where the frame says (FrameInputs::giWorldGrid: View > Rendering
	// Features > Global Illumination... > Light Store, SPEEDO_GI_WORLD=1; off by default since its step 5, 2026-11-20: 1.3
	// to 3.4 ms a frame at 1080p for steadier walks), the clipmap's light where its cells don't cover a surface, its
	// cells (a power of two, SPEEDO_GI_WORLD_CELLS, rounded down) and levels (SPEEDO_GI_WORLD_LEVELS)
	if (const char* cells = std::getenv("SPEEDO_GI_WORLD_CELLS"); cells != nullptr && *cells != '\0')
		myGiWorldCellCount = std::bit_floor(std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(cells, nullptr, 10)), 1024U, 1U << 24));
	if (const char* levels = std::getenv("SPEEDO_GI_WORLD_LEVELS"); levels != nullptr && *levels != '\0')
		myGiWorldLevelCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(levels, nullptr, 10)), 1U, 8U);
	if (const char* settled = std::getenv("SPEEDO_GI_CACHE_SETTLED_FRAMES"); settled != nullptr && *settled != '\0')
		myGiCacheSettledFrameCount = static_cast<uint32_t>(std::strtoul(settled, nullptr, 10));
	if (const char* everywhere = std::getenv("SPEEDO_GI_CACHE_EVERYWHERE"); everywhere != nullptr)
		myGiCacheEverywhere = std::string_view(everywhere) == "1";
	if (const char* keep = std::getenv("SPEEDO_GI_CACHE_KEEP_FRAMES"); keep != nullptr && *keep != '\0')
		myGiCacheKeepFrameCount = static_cast<uint32_t>(std::strtoul(keep, nullptr, 10));
	if (const char* show = std::getenv("SPEEDO_GI_CACHE_SHOW"); show != nullptr)
		myGiCacheShow = std::string_view(show) == "1";
	if (const char* lookup = std::getenv("SPEEDO_GI_LOOKUP_LEVEL"); lookup != nullptr && *lookup != '\0')
		myGiLookupLevel = std::min<uint32_t>(static_cast<uint32_t>(std::strtoul(lookup, nullptr, 10)), SHADER_TYPES_GI_LEVEL_COUNT - 1) + 1;
	if (const char* thin = std::getenv("SPEEDO_GI_CACHE_THIN"); thin != nullptr)
		myGiCacheThin = static_cast<uint32_t>(std::clamp(std::atoi(thin), 0, 2));
	if (const char* probes = std::getenv("SPEEDO_GI_PROBES"); probes != nullptr)
		myGiProbes = static_cast<uint32_t>(std::clamp(std::atoi(probes), 0, 2));
	if (const char* interval = std::getenv("SPEEDO_GI_PROBE_AIR_INTERVAL"); interval != nullptr && *interval != '\0')
		myGiProbeAirInterval = static_cast<uint32_t>(std::clamp(std::atoi(interval), 1, 255));
	// the clipmap's levels (SPEEDO_GI_CLIP_COUNT, 3 by default: the scene's, and two of half and a quarter of its voxels
	// around the camera, each of split screen's views its own)
	if (const char* clipCount = std::getenv("SPEEDO_GI_CLIP_COUNT"); clipCount != nullptr && *clipCount != '\0')
		myGiLevelCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(clipCount, nullptr, 10)), 1, SHADER_TYPES_GI_LEVEL_COUNT);
	// how far ahead of the eye the finer clips are centered, as a share of their half size (SPEEDO_GI_LOOK_AHEAD, 0.75 by
	// default; 0 centers them on the eye), toward what the camera looks at (see gi::MakeClipmap)
	if (const char* lookAhead = std::getenv("SPEEDO_GI_LOOK_AHEAD"); lookAhead != nullptr && *lookAhead != '\0')
		myGiLookAhead = std::clamp(static_cast<float>(std::strtod(lookAhead, nullptr)), 0.0F, 1.0F);
	// how near an emitter a probe's ray takes its emission as from that far away, in probe spacings
	// (SPEEDO_GI_EMISSION_REACH, 0.5 by default, 0 for none: see GiMarch)
	if (const char* reach = std::getenv("SPEEDO_GI_EMISSION_REACH"); reach != nullptr && *reach != '\0')
		myGiEmissionReach = std::clamp(static_cast<float>(std::strtod(reach, nullptr)), 0.0F, 8.0F);
	// the near field's rays (see GiData::nearReach): how far they go, in voxels of the clips that light the point
	// (SPEEDO_GI_NEAR_REACH, 8 by default; how near what they meet is a contact is FrameInputs::giNearContact), the power of
	// the share of them that met no contact which the volume's lookup is weighed by against what they gathered
	// (SPEEDO_GI_NEAR_POWER, 2), and what the shading shows of them (SPEEDO_GI_NEAR_SHOW: 1 what they gathered alone, 2
	// the share that met no contact, 3 and 4 the gathered light of the rays that met something, and of those that didn't)
	if (const char* nearReach = std::getenv("SPEEDO_GI_NEAR_REACH"); nearReach != nullptr && *nearReach != '\0')
		myGiNearReach = std::clamp(static_cast<float>(std::strtod(nearReach, nullptr)), 0.0F, 64.0F);
	if (const char* nearPower = std::getenv("SPEEDO_GI_NEAR_POWER"); nearPower != nullptr && *nearPower != '\0')
		myGiNearPower = std::clamp(static_cast<float>(std::strtod(nearPower, nullptr)), 0.0F, 64.0F);
	if (const char* nearShow = std::getenv("SPEEDO_GI_NEAR_SHOW"); nearShow != nullptr && *nearShow != '\0')
		myGiNearShow = static_cast<uint32_t>(std::strtoul(nearShow, nullptr, 10));
	// the final gather's light from past the near field's reach filtered apart, wider (SPEEDO_GI_GATHER_FAR_APART=0
	// without, to judge it: see SHADER_TYPES_GI_NEAR_GATHER_FAR_APART)
	if (const char* farApart = std::getenv("SPEEDO_GI_GATHER_FAR_APART"); farApart != nullptr && *farApart != '\0')
		myGiGatherFarApart = std::string_view(farApart) != "0";
	// and its rays resampled (SPEEDO_GI_GATHER_RESTIR=0 without: see SHADER_TYPES_GI_NEAR_GATHER_RESTIR)
	if (const char* restir = std::getenv("SPEEDO_GI_GATHER_RESTIR"); restir != nullptr && *restir != '\0')
		myGiGatherRestir = std::string_view(restir) != "0";
	// and its filter guided by the last frame's light filtered without (SPEEDO_GI_GATHER_GUIDED=0 without: see
	// SHADER_TYPES_GI_NEAR_GATHER_GUIDED)
	if (const char* guided = std::getenv("SPEEDO_GI_GATHER_GUIDED"); guided != nullptr && *guided != '\0')
		myGiGatherGuided = std::strtoul(guided, nullptr, 10) != 0;
	// and the most rays a frame its traced pixels of what moves take (SPEEDO_GI_GATHER_MOVING_RAY_COUNT, 1 for a ray
	// each as what is still: see GiData::nearMovingRayCount)
	if (const char* rays = std::getenv("SPEEDO_GI_GATHER_MOVING_RAY_COUNT"); rays != nullptr && *rays != '\0')
		myGiGatherMovingRayCount = std::clamp(static_cast<uint32_t>(std::strtoul(rays, nullptr, 10)), 1U, SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT);
	// the near field over frames: its history the last this many frames, about (the frame's weight in it the reciprocal)
	if (const char* frames = std::getenv("SPEEDO_GI_NEAR_HISTORY_FRAME_COUNT"); frames != nullptr && *frames != '\0')
		myGiNearBlend = 1.0F / std::clamp(static_cast<float>(std::strtod(frames, nullptr)), 1.0F, 1024.0F);
	// and while the view is still and nothing may change its light (see GiData::nearStillBlend)
	if (const char* frames = std::getenv("SPEEDO_GI_NEAR_STILL_FRAME_COUNT"); frames != nullptr && *frames != '\0')
		myGiNearStillBlend = 1.0F / std::clamp(static_cast<float>(std::strtod(frames, nullptr)), 1.0F, 2048.0F);
	// every clip voxelized again every frame (SPEEDO_GI_REVOXELIZE=1): what the clips' scrolling must come to, for
	// comparing with it (slow)
	const char* revoxelize = std::getenv("SPEEDO_GI_REVOXELIZE");
	myGiRevoxelize = revoxelize != nullptr && std::string_view(revoxelize) == "1";
	// where the clips are centered, a point a frame and the last kept, in place of the camera (SPEEDO_GI_EYE_PATH=
	// <x>,<y>,<z>[,<look x>,<look y>,<look z>][;...], or @<file> of them, which an environment variable on Windows can't
	// hold more than 32767 characters of): the clips moved under a camera that doesn't, so that what changes is what their
	// moves change; with a look (see gi::MakeClipmap), the frames of a run replayed (SPEEDO_GI_EYE_LOG)
	if (const char* path = std::getenv("SPEEDO_GI_EYE_PATH"); path != nullptr && *path != '\0')
	{
		std::string text = path;
		if (text.front() == '@')
		{
			auto file = core::file::Map(text.substr(1));
			ENSUREF(file.has_value(), "SPEEDO_GI_EYE_PATH: couldn't read {}", text.substr(1));
			text.assign(reinterpret_cast<const char*>(file->data()), file->size());
		}
		for (const char* it = text.c_str(); *it != '\0';)
		{
			std::array<float, 6> values{};
			int valueIt = 0;
			for (; valueIt < 6 && *it != '\0' && *it != ';' && *it != '\n'; valueIt++)
			{
				char* end = nullptr;
				values[valueIt] = std::strtof(it, &end);
				if (end == it)
					break;
				it = *end == ',' ? end + 1 : end;
			}
			if (valueIt != 3 && valueIt != 6)
			{
				std::println(stderr, "SPEEDO_GI_EYE_PATH: expected x,y,z[,lx,ly,lz][;...], got {}", path);
				myGiEyePath.clear();
				break;
			}
			myGiEyePath.push_back(GiEyePoint{
				.eye = glm::vec3(values[0], values[1], values[2]),
				.look = valueIt == 6 ? std::optional<glm::vec3>(glm::vec3(values[3], values[4], values[5])) : std::nullopt});
			while (*it == ';' || *it == '\n' || *it == '\r')
				it++;
		}
	}
	// each frame's center and look printed (SPEEDO_GI_EYE_LOG=1), as SPEEDO_GI_EYE_PATH takes them, and each clip's scroll
	const char* eyeLog = std::getenv("SPEEDO_GI_EYE_LOG");
	myGiEyeLog = eyeLog != nullptr && std::string_view(eyeLog) == "1";
	// the probes' rays a frame (SPEEDO_GI_RAY_COUNT, 128 by default), over how many frames their sets of directions
	// repeat (SPEEDO_GI_RAY_PHASE_COUNT, 32), their spacing in voxels (SPEEDO_GI_PROBE_SPACING, 8, a multiple of 8), how much of what a
	// probe holds it keeps a frame (SPEEDO_GI_HYSTERESIS, 0.97: the rest is the frame's rays'), and whether the voxels
	// take the probes' light of the last frame (SPEEDO_GI_BOUNCE=0 for the lights' light alone)
	if (const char* rays = std::getenv("SPEEDO_GI_RAY_COUNT"); rays != nullptr && *rays != '\0')
		myGiRayCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(rays, nullptr, 10)), 8U, 1024U);
	// and at most this many rays a frame over all the probes traced (SPEEDO_GI_RAY_BUDGET; unset, the quality's,
	// FrameInputs::giRayBudget): a scene filling its clips with surfaces traces every probe near them (DamagedHelmet
	// 10400 of its 98000, which at 128 rays cost 10 ms)
	if (const char* budget = std::getenv("SPEEDO_GI_RAY_BUDGET"); budget != nullptr && *budget != '\0')
		myGiRayBudget = std::max<uint32_t>(static_cast<uint32_t>(std::strtoul(budget, nullptr, 10)), 1U);
	if (const char* phases = std::getenv("SPEEDO_GI_RAY_PHASE_COUNT"); phases != nullptr && *phases != '\0')
		myGiRayPhaseCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(phases, nullptr, 10)), 1U, 256U);
	if (const char* spacing = std::getenv("SPEEDO_GI_PROBE_SPACING"); spacing != nullptr && *spacing != '\0')
		myGiProbeSpacing = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(spacing, nullptr, 10)), 8U, 32U);
	// a multiple of 8: the resolve's blocks of 4 voxels then never span two probe cells (see ComputeGiResolve)
	ENSUREF(myGiProbeSpacing % 8 == 0, "SPEEDO_GI_PROBE_SPACING must be a multiple of 8, not {}", myGiProbeSpacing);
	if (const char* hysteresis = std::getenv("SPEEDO_GI_HYSTERESIS"); hysteresis != nullptr && *hysteresis != '\0')
		myGiHysteresis = std::clamp(std::strtof(hysteresis, nullptr), 0.0F, 0.99F);
	if (const char* timeBased = std::getenv("SPEEDO_GI_TIME_BASED"); timeBased != nullptr && *timeBased != '\0')
		myGiTimeBased = std::string_view(timeBased) != "0";
	if (const char* seconds = std::getenv("SPEEDO_TIME_FRAME_SECONDS"); seconds != nullptr && *seconds != '\0')
		myGiFixedFrameSeconds = std::clamp(std::strtod(seconds, nullptr), 1.0 / 480.0, 0.25);
	const char* bounce = std::getenv("SPEEDO_GI_BOUNCE");
	if (const char* rays = std::getenv("SPEEDO_GI_REFERENCE_RAYS"); rays != nullptr && *rays != '\0')
		myGiReferenceRayCount = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(rays, nullptr, 10)), 16U, 4096U);
	myGiBounce = bounce == nullptr || std::string_view(bounce) != "0";
	// and whether a probe blends faster through a change of the light (SPEEDO_GI_ADAPT=1; off: on a still scene the
	// same ray set returns every rayPhaseCount frames, and a ray that hits a sunlit patch tripped the test each time,
	// a jump of a quarter every 64 frames in Sponza's arcade)
	const char* adapt = std::getenv("SPEEDO_GI_ADAPT");
	myGiAdapt = adapt != nullptr && std::string_view(adapt) == "1";
	if (const char* freeze = std::getenv("SPEEDO_GI_PROBE_FREEZE"); freeze != nullptr)
		myGiProbeFreeze = std::string_view(freeze) != "0";
	if (const char* keep = std::getenv("SPEEDO_GI_SIDES_KEEP_FRAME_COUNT"); keep != nullptr && *keep != '\0')
		myGiSidesKeepFrameCount = static_cast<uint32_t>(std::clamp(std::atoi(keep), 0, 1024));
	if (const char* stagger = std::getenv("SPEEDO_GI_STAGGER"); stagger != nullptr)
	{
		myGiStagger = std::string_view(stagger) != "0";
		myGiStaggerFinest = std::string_view(stagger) != "coarser";
	}
	myGiRelightPhaseCount = kGiRelightPhaseCount;
	if (const char* phases = std::getenv("SPEEDO_GI_RELIGHT_PHASE_COUNT"); phases != nullptr && *phases != '\0')
		myGiRelightPhaseCount = static_cast<uint32_t>(std::clamp(std::strtol(phases, nullptr, 10), 1L, 64L));
	// a probe dumped at exit for debugging (SPEEDO_GI_DUMP=<x,y,z>, or pixel:<x>,<y> for the point under a pixel: per
	// clip the one nearest the point, see SHADER_TYPES_GI_DUMP_FLOAT_COUNT)
	if (const char* dump = std::getenv("SPEEDO_GI_DUMP"); dump != nullptr && *dump != '\0')
	{
		std::string_view text(dump);
		bool pixel = text.starts_with("pixel:");
		const char* it = dump + (pixel ? 6 : 0);
		int axisIt = 0;
		for (; axisIt < (pixel ? 2 : 3); axisIt++)
		{
			char* end = nullptr;
			myGiDumpPoint[axisIt] = std::strtof(it, &end);
			if (end == it)
				break;
			it = *end == ',' ? end + 1 : end;
		}
		myGiDump = axisIt == (pixel ? 2 : 3);
		if (myGiDump && pixel)
		{
			myGiDumpPixel = glm::ivec2(glm::round(glm::vec2(myGiDumpPoint)));
			myGiDumpPoint = glm::vec3(0.0F);
		}
	}
	// occlusion culling of the main pass (SPEEDO_OCCLUSION_CULLING=0 turns it off), and of the shadow views
	// (SPEEDO_SHADOW_OCCLUSION_CULLING=1 turns it on: off by default, since a shadow view sees few of the chunks hidden
	// behind others, 6 to 11 of Bistro's 560 to 800, and its pyramid and the atlas's second render pass cost 0.5 to 1 ms)
	const char* occlusion = std::getenv("SPEEDO_OCCLUSION_CULLING");
	myOcclusionCulling = myGpuCulling && (occlusion == nullptr || std::string_view(occlusion) != "0");
	const char* shadowOcclusion = std::getenv("SPEEDO_SHADOW_OCCLUSION_CULLING");
	myShadowOcclusionCulling = myGpuCulling && shadowOcclusion != nullptr && std::string_view(shadowOcclusion) == "1";
	if (const char* mode = std::getenv("SPEEDO_OCCLUSION_MODE"); mode != nullptr)
	{
		std::string_view name(mode);
		myOcclusionMode = name == "reprojected" ? OcclusionMode::kReprojected
						  : name == "hybrid"	? OcclusionMode::kHybrid
												: OcclusionMode::kTwoPhase;
	}
	// the emitters' sampling (see EmitterData): the candidates a traced pixel resamples each frame, a voxel's samples and
	// the candidates of each, the reservoirs' reuse, and the frames the light is accumulated over, about
	auto count = [](const char* name, uint32_t& value, uint32_t least, uint32_t most)
	{
		if (const char* text = std::getenv(name); text != nullptr && *text != '\0')
			value = std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(text, nullptr, 10)), least, most);
	};
	count("SPEEDO_EMITTER_CANDIDATE_COUNT", myEmitterCandidateCount, 1, 256);
	count("SPEEDO_EMITTER_VOXEL_SAMPLE_COUNT", myEmitterVoxelSampleCount, 1, 256);
	count("SPEEDO_EMITTER_VOXEL_CANDIDATE_COUNT", myEmitterVoxelCandidateCount, 1, 256);
	count("SPEEDO_EMITTER_SPATIAL_COUNT", myEmitterSpatialCount, 0, 8); // see kEmitterSpatialCountMost
	// the filter's reach, in pixels (at least a traced pixel each way)
	count("SPEEDO_EMITTER_FILTER_REACH", myEmitterFilterReach, 1, 64);
	if (const char* cap = std::getenv("SPEEDO_EMITTER_HISTORY_CAP"); cap != nullptr && *cap != '\0')
		myEmitterHistoryCap = std::clamp(std::strtof(cap, nullptr), 1.0F, 1000.0F);
	const char* reuse = std::getenv("SPEEDO_EMITTER_REUSE");
	myEmitterReuse = reuse != nullptr && std::string_view(reuse) == "1";
	if (const char* frames = std::getenv("SPEEDO_EMITTER_HISTORY_FRAME_COUNT"); frames != nullptr && *frames != '\0')
		myEmitterBlend = 1.0F / std::clamp(static_cast<float>(std::strtod(frames, nullptr)), 1.0F, 1024.0F);
	if (const char* frames = std::getenv("SPEEDO_EMITTER_STILL_FRAME_COUNT"); frames != nullptr && *frames != '\0')
		myEmitterStillBlend = 1.0F / std::clamp(static_cast<float>(std::strtod(frames, nullptr)), 1.0F, 2048.0F);
	if (const char* roulette = std::getenv("SPEEDO_EMITTER_ROULETTE"); roulette != nullptr && *roulette != '\0')
		myEmitterRoulette = std::max(std::strtof(roulette, nullptr), 0.0F);
	count("SPEEDO_EMITTER_VISIBILITY_FRAME_COUNT", myEmitterVisibilityFrameCount, 1, 1024);
	count("SPEEDO_EMITTER_NEW_SAMPLE_COUNT", myEmitterNewSampleCount, 1, 64);
	count("SPEEDO_EMITTER_NEW_CANDIDATE_COUNT", myEmitterNewCandidateCount, 1, 256);
	// (0 for none; at most a dispatch's 65535 groups of 64)
	count("SPEEDO_EMITTER_CAUSTIC_PHOTON_COUNT", myEmitterCausticPhotonCount, 0, 65535 * 64);
	count("SPEEDO_EMITTER_CAUSTIC_FRAME_COUNT", myEmitterCausticFrameCount, 1, 1U << 20);
	const char* collect = std::getenv("SPEEDO_GPU_TIMINGS");
	myCollectTimings = collect != nullptr && std::string_view(collect) == "1";
	if (myCollectTimings)
		myGraph.TimeRecording();
}

Renderer::~Renderer()
{
	// what the occlusion culling decided, on average per frame (SPEEDO_GPU_TIMINGS=1)
	if (myCollectTimings && myCullStatisticFrameCount > 0)
	{
		for (uint32_t groupIt = 0; groupIt < SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT; groupIt++)
		{
			auto mean = [this, groupIt](uint32_t statistic)
			{
				return static_cast<double>(myCullStatisticSums[(groupIt * SHADER_TYPES_CULL_STATISTIC_COUNT) + statistic]) /
					   static_cast<double>(myCullStatisticFrameCount);
			};
			std::println(
				"culling of the {} (occlusion {}), draws per frame: {:.1f} early, {:.1f} late ({:.1f} blended), {:.1f} hidden, {:.1f} outside "
				"the frustum, {:.0f} triangles drawn ({} frames)",
				groupIt == SHADER_TYPES_CULL_STATISTIC_MAIN ? "main views" : "shadow views",
				groupIt == SHADER_TYPES_CULL_STATISTIC_MAIN ? GetOcclusionModeName() : (myShadowOcclusionCulling ? "two-phase" : "off"),
				mean(SHADER_TYPES_CULL_STATISTIC_EARLY),
				mean(SHADER_TYPES_CULL_STATISTIC_LATE) + mean(SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED),
				mean(SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED),
				mean(SHADER_TYPES_CULL_STATISTIC_HIDDEN),
				mean(SHADER_TYPES_CULL_STATISTIC_FRUSTUM),
				mean(SHADER_TYPES_CULL_STATISTIC_TRIANGLES),
				myCullStatisticFrameCount);
		}
	}
	// and the indirect lighting's clips as they were last (origin, voxels, voxel size, the box around its center), its probes
	// traced and rays per probe, on average per frame
	if (myCollectTimings && myGiStatisticFrameCount > 0)
		for (const auto& clip : myGiClipmap.clips)
		{
			const auto& data = clip.data;
			std::println(
				"indirect lighting, clip {}: origin ({:.2f}, {:.2f}, {:.2f}), {}x{}x{} voxels of {:.3f}, probes {}x{}x{} every {}, its box around ({:.2f}, {:.2f}, {:.2f}) +- ({:.2f}, {:.2f}, {:.2f}) fading over {:.2f}",
				data.clip,
				static_cast<double>(data.volumeOrigin[0]),
				static_cast<double>(data.volumeOrigin[1]),
				static_cast<double>(data.volumeOrigin[2]),
				data.volumeSize[0],
				data.volumeSize[1],
				data.volumeSize[2],
				static_cast<double>(data.volumeOrigin[3]),
				data.probeSize[0],
				data.probeSize[1],
				data.probeSize[2],
				data.probeSize[3],
				static_cast<double>(data.fadeCenter[0]),
				static_cast<double>(data.fadeCenter[1]),
				static_cast<double>(data.fadeCenter[2]),
				static_cast<double>(data.fadeExtent[0]),
				static_cast<double>(data.fadeExtent[1]),
				static_cast<double>(data.fadeExtent[2]),
				static_cast<double>(data.fadeExtent[3]));
		}
	// and the gpu memory the indirect lighting's world structures hold, by structure (docs/world-cache-plan.md, step 0: the
	// clipmap's against the world cache's), as they were last: the buffers' sizes and the volumes' texels (packed, as
	// uploaded; what the driver pads or aligns them to isn't counted)
	if (myCollectTimings && myGiStatisticFrameCount > 0)
	{
		auto bytes = [](const Buffer& buffer) { return static_cast<uint64_t>(buffer.GetDesc().size); };
		uint64_t voxels = bytes(myGiVoxelBuffers[0]) + bytes(myGiVoxelBuffers[1]) + bytes(myGiStaticVoxelBuffers[0]) + bytes(myGiStaticVoxelBuffers[1]) + bytes(myGiRadianceBuffer) + bytes(myGiDirectBuffer) +
						  bytes(myGiKeptBuffer) + bytes(myGiAheadBuffer) + bytes(myGiFlagBuffer);
		uint64_t probes = bytes(myGiRayBuffer) + bytes(myGiIrradianceBuffer) + bytes(myGiProbeDepthBuffer) + bytes(myGiVisibilityBuffer);
		uint64_t volumes = 0;
		for (const auto& volume : myGiVolumeImages)
			if (volume.image)
				volumes += rhi::PackedByteCount(volume.image->GetDesc().format, volume.image->GetDesc().extent);
		uint64_t cache = bytes(myGiCacheTableBuffer) + bytes(myGiCacheFreeBuffer);
		for (const auto& entries : myGiCacheBuffers)
			cache += bytes(entries);
		for (const auto& records : myGiCacheRecordBuffers)
			cache += bytes(records);
		constexpr double kMiB = 1024.0 * 1024.0;
		std::println(
			"indirect lighting, memory: {:.1f} MB, the voxels {:.1f} (their radiance, direct and kept light, leads, flags), the probes "
			"{:.1f} (rays, irradiance, depth, visibility), the volumes {:.1f}, the surface cache {:.1f} (pages, the filter's records, "
			"tables, free list)",
			static_cast<double>(voxels + probes + volumes + cache) / kMiB, static_cast<double>(voxels) / kMiB, static_cast<double>(probes) / kMiB,
			static_cast<double>(volumes) / kMiB, static_cast<double>(cache) / kMiB);
		// the world cache's (docs/world-cache-plan.md), apart: it runs beside the clipmap's, not in its place yet
		if (myGiWorldSlotCount != 0)
		{
			auto frames = static_cast<double>(std::max(myGiWorldFrameCount, 1U));
			std::println(
				"indirect lighting, world cache: {:.1f} MB ({} cells, {} slots, {} levels), a frame {:.0f} samples into {:.0f} cells' slots (at most {}), "
				"{:.1f} cells made and {:.1f} taken back, {:.2f} samples' levels without a cell, {:.2f} without a slot and {:.2f} past a cell's {} (a cell "
				"takes samples every {} frames at the end)",
				static_cast<double>(bytes(myGiWorldBuffer)) / kMiB, myGiWorldCellCount, myGiWorldSlotCount, myGiWorldLevelCount,
				static_cast<double>(myGiWorldCounterSums[SHADER_TYPES_GI_WORLD_COUNTER_SAMPLES]) / frames, static_cast<double>(myGiWorldCounterSums[SHADER_TYPES_GI_WORLD_COUNTER_SLOTS]) / frames,
				myGiWorldMostSlots, static_cast<double>(myGiWorldCounterSums[SHADER_TYPES_GI_WORLD_COUNTER_CELLS_MADE]) / frames,
				static_cast<double>(myGiWorldCounterSums[SHADER_TYPES_GI_WORLD_COUNTER_CELLS_TAKEN]) / frames,
				static_cast<double>(myGiWorldCounterSums[SHADER_TYPES_GI_WORLD_COUNTER_NO_CELL]) / frames,
				static_cast<double>(myGiWorldCounterSums[SHADER_TYPES_GI_WORLD_COUNTER_NO_SLOT]) / frames,
				static_cast<double>(myGiWorldCounterSums[SHADER_TYPES_GI_WORLD_COUNTER_SLOT_FULL]) / frames, SHADER_TYPES_GI_WORLD_SLOT_SAMPLE_COUNT, myGiWorldStride);
			if (myGiWorldSweepFrameCount >= SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT)
			{
				uint32_t held = std::accumulate(myGiWorldHeld.begin(), myGiWorldHeld.end(), 0U);
				uint32_t live = std::accumulate(myGiWorldLive.begin(), myGiWorldLive.end(), 0U);
				auto share = [&](uint32_t cells) { return 100.0 * static_cast<double>(cells) / static_cast<double>(myGiWorldCellCount); };
				std::println("indirect lighting, world cache's table: {} cells held ({:.1f}%), {} of them live (still taken by the lookups, kGiWorldStaleReach: {:.1f}%; at most {}, {:.1f}%)",
							 held, share(held), live, share(live), myGiWorldMostLive, share(myGiWorldMostLive));
			}
		}
	}
	// and the dumped probes (SPEEDO_GI_DUMP), as they were last
	if (myGiDump)
		for (size_t clipIt = 0; clipIt < myGiClipmap.clips.size(); clipIt++)
		{
			const float* values = myGiDumpValues.data() + clipIt * SHADER_TYPES_GI_DUMP_FLOAT_COUNT;
			std::println(
				"indirect lighting, clip {}'s probe nearest ({:.2f}, {:.2f}, {:.2f}): at ({:.3f}, {:.3f}, {:.3f}), offset ({:.3f}, {:.3f}, {:.3f}), age {:.0f}, inside {:.0f}, {:.0f} of {:.0f} rays met a back; depth map (rows from the map's bottom, spacings, negative provisional; none where the rays trace the triangles):",
				clipIt, static_cast<double>(myGiDumpPoint.x), static_cast<double>(myGiDumpPoint.y), static_cast<double>(myGiDumpPoint.z),
				static_cast<double>(values[0]), static_cast<double>(values[1]), static_cast<double>(values[2]),
				static_cast<double>(values[3]), static_cast<double>(values[4]), static_cast<double>(values[5]),
				static_cast<double>(values[6]), static_cast<double>(values[7]), static_cast<double>(values[8]), static_cast<double>(values[9]));
			std::println(
				"  lattice point at voxel ({:.4f}, {:.4f}, {:.4f}); the column of voxels through it, 4 below to 3 above (1 occupied): {:08b}",
				static_cast<double>(values[10]), static_cast<double>(values[11]), static_cast<double>(values[12]), static_cast<uint32_t>(values[13]));
			std::println(
				"  straight down from where the rays were traced: the box exit at {:.3f} spacings, the walk meets a voxel at {:.3f}",
				static_cast<double>(values[14]), static_cast<double>(values[15]));
			std::string rays;
			for (uint32_t rayIt = 0; rayIt < 16; rayIt++)
				rays += std::format(" ({:+.2f}: {:.2f})", static_cast<double>(values[16 + 256 + rayIt * 2]), static_cast<double>(values[16 + 256 + rayIt * 2 + 1]));
			std::println("  the first rays (direction's y: depth):{}", rays);
			std::println(
				"  its light (luminance, bands 0 and 1) along +x {:.5f} -x {:.5f} +y {:.5f} -y {:.5f} +z {:.5f} -z {:.5f}; this frame's rays' mean {:.5f}",
				static_cast<double>(values[16 + 256 + 36]), static_cast<double>(values[16 + 256 + 37]), static_cast<double>(values[16 + 256 + 38]),
				static_cast<double>(values[16 + 256 + 39]), static_cast<double>(values[16 + 256 + 40]), static_cast<double>(values[16 + 256 + 41]), static_cast<double>(values[16 + 256 + 42]));
			std::println(
				"  the volumes at its voxel (last frame's resolve): red along +x, -x, +y, -y ({:.5f}, {:.5f}, {:.5f}, {:.5f}), blue along +z, -z ({:.5f}, {:.5f}, {:.5f}) and the weight {:.5f}",
				static_cast<double>(values[16 + 256 + 43]), static_cast<double>(values[16 + 256 + 44]), static_cast<double>(values[16 + 256 + 45]), static_cast<double>(values[16 + 256 + 46]),
				static_cast<double>(values[16 + 256 + 47]), static_cast<double>(values[16 + 256 + 48]), static_cast<double>(values[16 + 256 + 49]), static_cast<double>(values[16 + 256 + 50]));
			{
				std::string line = "  from the point along -z, per voxel (what wrote it: 1 and 2 a back and a front side, 4 a double sided one, from 8 the ways the undrawn sides face, from 200 the drawn ones'; red along +x, weight):";
				for (int stepIt = 0; stepIt < 16; stepIt++)
					line += std::format(" {}:{:x}/{:.3f}/{:.2f}", stepIt, static_cast<uint32_t>(values[16 + 256 + 51 + stepIt * 3]), static_cast<double>(values[16 + 256 + 52 + stepIt * 3]), static_cast<double>(values[16 + 256 + 53 + stepIt * 3]));
				std::println("{}", line);
			}
			// the 27 voxels around the point's (see SHADER_TYPES_GI_DUMP_AROUND_FIRST): what a lookup there reads
			std::println("  the voxels around the point's (offset: what wrote it, its normal; the volumes' light along +x -x +y -y +z -z, the marks, the weight; the voxel's own radiance and its fourth component):");
			for (int aroundIt = 0; aroundIt < 27; aroundIt++)
			{
				const float* v = &values[SHADER_TYPES_GI_DUMP_AROUND_FIRST + static_cast<size_t>(aroundIt) * SHADER_TYPES_GI_DUMP_AROUND_FLOAT_COUNT];
				auto d = [](float value) { return static_cast<double>(value); };
				std::println(
					"    ({:+d}, {:+d}, {:+d}): {:5x} ({:+.2f}, {:+.2f}, {:+.2f}); {:.3f} {:.3f} {:.3f} {:.3f} {:.3f} {:.3f}, {:.2f}, {:.3f}; {:.4f} {:.3f}",
					aroundIt % 3 - 1, (aroundIt / 3) % 3 - 1, aroundIt / 9 - 1, static_cast<uint32_t>(v[0]), d(v[1]), d(v[2]), d(v[3]),
					d(v[4]), d(v[5]), d(v[6]), d(v[7]), d(v[8]), d(v[9]), d(v[10]), d(v[11]), d(v[12]), d(v[13]));
			}
			for (int cornerIt = 0; cornerIt < 8; cornerIt++)
			{
				const float* v = &values[16 + 256 + 99 + cornerIt * 10];
				std::println("  the resolve at the point's voxel, probe {}: at ({:.1f}, {:.1f}, {:.1f}) facing {:.3f} visibility {:.3f} distance {:.3f} mean {:.3f} nearest {:.3f} weight {:.4f} red {:.3e}",
							 cornerIt, static_cast<double>(v[0]), static_cast<double>(v[1]), static_cast<double>(v[2]), static_cast<double>(v[3]), static_cast<double>(v[4]), static_cast<double>(v[5]),
							 static_cast<double>(v[6]), static_cast<double>(v[7]), static_cast<double>(v[8]), static_cast<double>(v[9]));
			}
			std::println(
				"  the walk straight down: distance {:.3f} m, ended in clip {:.0f} after {:.0f} steps, in voxel row {:.0f}",
				static_cast<double>(values[16 + 256 + 32]), static_cast<double>(values[16 + 256 + 33]), static_cast<double>(values[16 + 256 + 34]), static_cast<double>(values[16 + 256 + 35]));
			{
				// the point's voxel's surface cache entry, where it has one this frame (see SHADER_TYPES_GI_DUMP_CACHE_FIRST)
				const float* c = &values[SHADER_TYPES_GI_DUMP_CACHE_FIRST];
				auto d = [](float value) { return static_cast<double>(value); };
				if (c[0] == 0.0F && c[1] == 0.0F)
					std::println("  no surface cache entry at the point's voxel");
				else
				{
					std::println(
						"  the surface cache entry at the point's voxel: samples {:.0f}, inside {:.0f} (valid {:.0f}), surface {:.0f}, fresh {:.0f}, active {:.0f}, {:.0f} rays from ({:.3f}, {:.3f}, {:.3f}) walking clip {:.0f}; the voxel at ({:.3f}, {:.3f}, {:.3f}): occupied {:.0f}, written by {:x}, double sided {:.0f}, normal ({:.2f}, {:.2f}, {:.2f}), open side ({:.2f}, {:.2f}, {:.2f})",
						d(c[0]), d(c[1]), d(c[17]), d(c[18]), d(c[19]), d(c[20]), d(c[27]), d(c[2]), d(c[3]), d(c[4]), d(c[21]), d(c[5]), d(c[6]), d(c[7]),
						d(c[26]), static_cast<uint32_t>(c[25]), d(c[28]), d(c[22]), d(c[23]), d(c[24]), d(c[8]), d(c[9]), d(c[10]));
					std::println(
						"    its light (luminance) along +x {:.3g} -x {:.3g} +y {:.3g} -y {:.3g} +z {:.3g} -z {:.3g}", d(c[11]), d(c[12]), d(c[13]), d(c[14]), d(c[15]), d(c[16]));
					for (int rayIt = 0; rayIt < std::min(8, static_cast<int>(c[27])); rayIt++)
					{
						const float* r = &c[30 + rayIt * 6];
						std::println(
							"    ray {}: direction ({:+.2f}, {:+.2f}, {:+.2f}), distance {:.3f} (-1: met nothing), light {:.3g}, a surface's back {:.0f}",
							rayIt, d(r[0]), d(r[1]), d(r[2]), d(r[3]), d(r[4]), d(r[5]));
					}
				}
			}
			// (the probes keep no depth maps where the rays trace the triangles, see ComputeGiProbeUpdate)
			if (myGiTraceBvh)
				continue;
			{
				uint32_t emptyCount = 0;
				uint32_t provisionalCount = 0;
				for (uint32_t texelIt = 0; texelIt < SHADER_TYPES_GI_DEPTH_SIDE * SHADER_TYPES_GI_DEPTH_SIDE; texelIt++)
				{
					float mean = values[16 + texelIt];
					emptyCount += std::abs(mean) < 1e-3F ? 1 : 0;
					provisionalCount += mean < -1e-3F ? 1 : 0;
				}
				std::println("  texels: {} empty, {} provisional", emptyCount, provisionalCount);
			}
			for (uint32_t rowIt = 0; rowIt < SHADER_TYPES_GI_DEPTH_SIDE; rowIt++)
			{
				std::string row;
				for (uint32_t columnIt = 0; columnIt < SHADER_TYPES_GI_DEPTH_SIDE; columnIt++)
					row += std::format("{:6.2f}", static_cast<double>(values[16 + (rowIt * SHADER_TYPES_GI_DEPTH_SIDE) + columnIt]));
				std::println("  {}", row);
			}
		}
	if (myCollectTimings && myGiStatisticFrameCount > 0)
		std::println(
			"indirect lighting, per frame: {:.0f} probes traced, {:.1f} rays a probe ({} frames)",
			static_cast<double>(myGiActiveProbeSum) / static_cast<double>(myGiStatisticFrameCount),
			static_cast<double>(myGiRayCountSum) / static_cast<double>(myGiStatisticFrameCount),
			myGiStatisticFrameCount);
	// (every clip's, as each last counted, a sixteenth of the voxels counted: see GiResolve)
	if (myCollectTimings && myGiStatisticFrameCount > 0)
		std::println(
			"indirect lighting: the probes resolved into {:.0f} voxels a frame, {} at the end",
			static_cast<double>(myGiProbeVoxelSum) / static_cast<double>(myGiStatisticFrameCount),
			std::accumulate(myGiClipProbeVoxelCounts.begin(), myGiClipProbeVoxelCounts.end(), 0U));
	// the medians of the passes' timings, for experiments (SPEEDO_GPU_TIMINGS=1)
	if (!myCollectedTimings.empty())
	{
		std::println("gpu pass timings (median ms over the frames that ran them):");
		for (auto& [name, samples] : myCollectedTimings)
		{
			std::ranges::sort(samples);
			std::println("  {}: {:.3f} ({} frames)", name, samples[samples.size() / 2], samples.size());
		}
		// (a line of its own, after the list the scripts read)
		if (!myComputeQueuePasses.empty())
		{
			std::string passes;
			for (const auto& name : myComputeQueuePasses)
				passes += (passes.empty() ? "" : ", ") + name;
			std::println("gpu passes on the compute queue: {}", passes);
		}
	}
	// and what the passes take to record, on the cpu (see FrameGraph::TimeRecording): the longest, and all of them together
	if (auto times = myGraph.GetRecordTimes(); myCollectTimings && !times.empty())
	{
		constexpr size_t kListedCount = 12;
		double all = 0.0;
		std::string listed;
		for (size_t timeIt = 0; timeIt < times.size(); timeIt++)
		{
			all += times[timeIt].second;
			if (timeIt < kListedCount)
				listed += std::format("{}{} {:.3f}", listed.empty() ? "" : ", ", times[timeIt].first, times[timeIt].second);
		}
		std::println("pass recording (mean ms a frame on the cpu): all {} passes {:.3f}; {}", times.size(), all, listed);
	}
	// the last frame's displacements' texels (SPEEDO_OCEAN_DUMP; the gpu idle by now), after its time and waves
	if (!myOceanDumpBuffers.empty())
	{
		std::vector<std::byte> file(sizeof(myOceanDump));
		std::memcpy(file.data(), &myOceanDump, sizeof(myOceanDump));
		for (auto& dump : myOceanDumpBuffers)
		{
			auto size = static_cast<size_t>(dump.GetDesc().size);
			auto memory = dump.Map();
			dump.Invalidate(0, size);
			file.insert(file.end(), memory.begin(), memory.begin() + static_cast<ptrdiff_t>(size));
			dump.Unmap();
		}
		if (!core::file::Write(myOceanDumpPath, file))
			std::println(stderr, "SPEEDO_OCEAN_DUMP: couldn't write {}", myOceanDumpPath);
	}
	// the last frame's air at world's probes (SPEEDO_AIR_DUMP; the gpu idle by now)
	if (myAirDumpFrameIndex)
	{
		auto& dump = myAirDumpBuffers[*myAirDumpFrameIndex];
		auto memory = dump.Map();
		dump.Invalidate(0, sizeof(AirDump));
		std::vector<std::byte> file(memory.begin(), memory.begin() + sizeof(AirDump));
		dump.Unmap();
		if (!core::file::Write(myAirDumpPath, file))
			std::println(stderr, "SPEEDO_AIR_DUMP: couldn't write {}", myAirDumpPath);
	}
	else if (!myAirDumpPath.empty())
	{
		std::println(stderr, "SPEEDO_AIR_DUMP: no frame made its probes");
	}
}

LightCapture Renderer::GetLightCapture() const
{
	return myLightCapture.Read().Get();
}

std::array<uint32_t, SHADER_TYPES_CULL_STATISTIC_COUNT * SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT> Renderer::GetCullStatistics() const
{
	return myCullStatistics.Read().Get();
}

uint64_t Renderer::GetTimingGroup() const noexcept
{
	return myGraph.GetTimingGroup();
}

FrameStatistics Renderer::GetFrameStatistics() const
{
	return myFrameStatistics.Read().Get();
}

std::pair<uint32_t, uint32_t> Renderer::GetGraphicsPipelineProgress() const noexcept
{
	auto peak = myMissingGraphicsPipelinePeak.load(std::memory_order_relaxed);
	auto missing = std::min(myMissingGraphicsPipelineCount.load(std::memory_order_relaxed), peak);
	return {peak - missing, peak};
}

std::vector<Renderer::RequestedGraphicsPipeline> Renderer::GetRequestedGraphicsPipelines() const
{
	return myRequestedGraphicsPipelines.Read().Get();
}

std::vector<core::TaskHandle> Renderer::RequestGraphicsPipelinesAhead(Pipeline& pipeline, std::span<const RequestedGraphicsPipeline> pipelines)
{
	ZoneScopedN("Renderer::RequestGraphicsPipelinesAhead");

	std::vector<core::TaskHandle> creates;
	// (a binding of its own: the passes' are the recording's)
	PipelineBinding binding(pipeline);
	const auto mainLayout = pipeline.GetLayoutHandle("Main");
	for (const auto& [pass, variant] : pipelines)
	{
		auto* target = myGraph.GetRenderTarget(pass);
		if (target == nullptr)
			continue;
		binding.SetRenderTarget(*target);
		binding.BindLayoutAuto(mainLayout, PipelineBindPoint::kGraphics);
		if (auto request = binding.RequestGraphicsPipeline(variant); request.create)
			creates.push_back(request.create);
	}
	return creates;
}

uint32_t Renderer::InternalRequestDrawListPipelines(
	const FrameGraph::PassContext& context,
	PipelineBinding& binding,
	const DrawList& list,
	std::span<const GraphicsPipelineVariant> variants,
	core::TaskExecutor* executor,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include)
{
	std::vector<GraphicsPipelineVariant> requested;
	uint32_t standInCount = 0;
	auto missingCount = RequestDrawListPipelines(binding, list, variants, executor, include, &requested, &standInCount);
	// a variant drawn in its place meanwhile is still being made: the pass draws, but the progress (the exit's and a
	// repeatable capture's counts, the ui's) has it missing, so that they wait for what the scene draws with in the end
	// rather than what stands in for it now (another specialization: the generic one, or one a setting since changed)
	myMissingGraphicsPipelineCountThisFrame.fetch_add(standInCount, std::memory_order_relaxed);
	// (each pass asks every frame: noted once, the lock taken only for one not noted yet)
	auto noted = [&](const GraphicsPipelineVariant& requestedVariant)
	{
		auto pipelines = myRequestedGraphicsPipelines.Read();
		return std::ranges::any_of(
			pipelines.Get(), [&](const auto& entry) { return entry.first == context.pass && entry.second == requestedVariant; });
	};
	for (const auto& requestedVariant : requested)
		if (!noted(requestedVariant))
		{
			auto pipelines = myRequestedGraphicsPipelines.Write();
			if (std::ranges::none_of(pipelines.Get(), [&](const auto& entry) { return entry.first == context.pass && entry.second == requestedVariant; }))
				pipelines.Get().emplace_back(std::string(context.pass), requestedVariant);
		}
	return missingCount;
}

std::string_view Renderer::GetOcclusionModeName() const noexcept
{
	if (!myOcclusionCulling)
		return "off";
	switch (myOcclusionMode)
	{
	case OcclusionMode::kTwoPhase: return "two-phase";
	case OcclusionMode::kReprojected: return "reprojected";
	case OcclusionMode::kHybrid: return "hybrid";
	}
	return "";
}

std::vector<std::pair<std::string, double>> Renderer::GetPassTimings() const
{
	return myPassTimings.Read().Get();
}

void Renderer::SetEmitterStride(uint32_t stride)
{
	ENSUREF(std::has_single_bit(stride) && stride <= 8, "an emitter stride of {}: 1, 2, 4 or 8", stride);
	myEmitterStride = stride;
	for (auto image : {myEmitterRaw, myEmitterRows, myEmitterFiltered})
		myGraph.SetImageDownscale(image, stride);
}

void Renderer::SetOceanLightSideCount(uint32_t sideCount)
{
	ENSUREF(sideCount == 1 || sideCount == SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT, "an Ocean Light volume of {} sides: 1 or {}", sideCount, SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT);
	myOceanLightSideCount = sideCount;
	InternalSizeOceanLight();
}

void Renderer::SetOceanLightQuality(uint8_t quality)
{
	ENSUREF(quality < ocean::kLightQualities.size(), "an Ocean Light quality of {}: less than {}", quality, ocean::kLightQualities.size());
	myOceanLightQuality = quality;
	InternalSizeOceanLight();
}

uint32_t Renderer::InternalOceanLightGridSize() const
{
	return ocean::kLightQualities[myOceanLightQuality].size + (2 * SHADER_TYPES_OCEAN_LIGHT_MARGIN);
}

uint32_t Renderer::InternalOceanLightWidth() const
{
	return ocean::kLightQualities[myOceanLightQuality].size * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT;
}

uint32_t Renderer::InternalOceanLightHeight() const
{
	const auto& quality = ocean::kLightQualities[myOceanLightQuality];
	return quality.size * (quality.sliceCount / SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT) * quality.levelCount * myOceanLightSideCount;
}

void Renderer::InternalSizeOceanLight()
{
	// its levels' grids, two float4 a point; its images, a side's rows each; its blur's buffers, a word a texel (along x: both
	// Gaussians' sums; along y: the light and its mean)
	uint64_t gridSize = InternalOceanLightGridSize();
	constexpr uint64_t kPointSize = 2 * 4 * sizeof(float);
	uint64_t levelCount = uint64_t{ocean::kLightQualities[myOceanLightQuality].levelCount} * myOceanLightSideCount;
	myGraph.SetBufferSize(myOceanLightGrid, gridSize * gridSize * levelCount * kPointSize);
	for (auto image : {myOceanLightImage, myOceanLightDrawn})
		myGraph.SetImageExtent(image, {.width = InternalOceanLightWidth(), .height = InternalOceanLightHeight()});
	uint64_t texelCount = uint64_t{InternalOceanLightWidth()} * InternalOceanLightHeight();
	myGraph.SetBufferSize(myOceanLightBlur, texelCount * sizeof(uint32_t));
	myGraph.SetBufferSize(myOceanLightTexels, texelCount * sizeof(uint32_t));
}

void Renderer::InternalMakeOceanLightIndices(Device& device)
{
	// a grid's cells' indices: two triangles a cell, its corners 0, 1, across and across, 1, across + 1 (see
	// kOceanLightNeighbors), host visible and written once
	uint32_t gridSize = InternalOceanLightGridSize();
	if (gridSize == myOceanLightIndexGridSize)
		return;
	std::array<uint32_t, 6> corners{0, 1, gridSize, gridSize, 1, gridSize + 1};
	std::vector<uint32_t> indices(corners.size() * (gridSize - 1) * (gridSize - 1));
	for (uint32_t indexIt = 0; indexIt < indices.size(); indexIt++)
	{
		uint32_t cell = indexIt / corners.size();
		indices[indexIt] = ((cell / (gridSize - 1)) * gridSize) + (cell % (gridSize - 1)) + corners[indexIt % corners.size()];
	}
	myOceanLightIndices = Buffer(BufferCreateDesc{
		device.CreateDeviceObjectCreateDesc("Ocean Light Indices"), indices.size() * sizeof(uint32_t), BufferUsage::kIndex, MemoryProperty::kHostVisible});
	auto memory = myOceanLightIndices.Map();
	std::memcpy(memory.data(), indices.data(), indices.size() * sizeof(uint32_t));
	myOceanLightIndices.Flush(0, indices.size() * sizeof(uint32_t));
	myOceanLightIndices.Unmap();
	myOceanLightIndexGridSize = gridSize;
}

void Renderer::Resize(Device& device, Pipeline& pipeline, Extent2d extent, Extent2d outputExtent)
{
	ZoneScopedN("Renderer::Resize");

	if (!myGraph.Compile(device, extent, outputExtent))
		return;

	InternalMakeOceanLightIndices(device);
	myOitNodeCapacity = renderer::OitNodeCapacity(extent);

	// with the layouts the passes leave them in (so that later writes of the same are skipped as unchanged)
	const auto mainLayout = pipeline.GetLayoutHandle("Main");
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myColor), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_RENDER_TARGET_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myTransmission), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_TRANSMISSION_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myGlassHistory), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_GLASS_HISTORY_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myGlassLight), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_GLASS_LIGHT_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gRWTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myGlassHistory), .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
		SHADER_TYPES_GLASS_HISTORY_RW_TEXTURE);
	// the clouds' noises, weather and image, always in the general layout
	for (uint32_t noiseIt = 0; noiseIt < myCloudNoiseImages.size(); noiseIt++)
	{
		ImageBinding binding{.sampler = {}, .imageView = *myCloudNoiseImages[noiseIt].view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gCloudNoise", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, noiseIt);
		pipeline.SetDescriptorData(mainLayout, "gCloudNoiseImages", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, noiseIt);
	}
	{
		ImageBinding binding{.sampler = {}, .imageView = *myCloudWeatherImage.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, SHADER_TYPES_CLOUD_WEATHER_TEXTURE);
		pipeline.SetDescriptorData(mainLayout, "gRWTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, SHADER_TYPES_CLOUD_WEATHER_RW_TEXTURE);
	}
	{
		ImageBinding binding{.sampler = {}, .imageView = *myCloudVolumeImage.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gCloudVolume", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
		pipeline.SetDescriptorData(mainLayout, "gCloudVolumeImage", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES);
	}
	// (the clouds' map in the environment: its mips for the lookups, its first level for the kernel that makes it; and
	// what they change of its irradiance)
	myCloudEnvironmentLevelView = std::make_unique<ImageView>(ImageViewCreateDesc{
		device.CreateDeviceObjectCreateDesc("Cloud Environment Level 0"),
		myGraph.GetImage(myCloudEnvironment),
		Format::kR16G16B16A16Sfloat,
		ImageAspect::kColor,
		1,
		{},
		0});
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myCloudEnvironment), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gRWTextures",
		ImageBinding{.sampler = {}, .imageView = *myCloudEnvironmentLevelView, .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
		SHADER_TYPES_CLOUD_ENVIRONMENT_RW_TEXTURE);
	{
		ImageBinding binding{.sampler = {}, .imageView = *myIrradianceChangesImage.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, SHADER_TYPES_IRRADIANCE_CHANGES_TEXTURE);
		pipeline.SetDescriptorData(mainLayout, "gRWTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, SHADER_TYPES_IRRADIANCE_CHANGES_RW_TEXTURE);
	}
	for (uint32_t levelIt = 0; levelIt < myCloudShadowImages.size(); levelIt++)
	{
		ImageBinding binding{.sampler = {}, .imageView = *myCloudShadowImages[levelIt].view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, SHADER_TYPES_CLOUD_SHADOW_TEXTURE + levelIt);
		pipeline.SetDescriptorData(
			mainLayout, "gRWTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, SHADER_TYPES_CLOUD_SHADOW_RW_TEXTURE + levelIt);
	}
	// (the clouds' image and the frame's rays read by the composite and the Clouds Resolve pass, which leave them read only;
	// their storage views for the passes that write them, the Clouds Resolve pass reading the last frame's image through
	// it too)
	for (auto [image, slot, rwSlot] : std::array{
			 std::tuple{myClouds[0], uint32_t{SHADER_TYPES_CLOUD_TEXTURE}, uint32_t{SHADER_TYPES_CLOUD_RW_TEXTURE}},
			 std::tuple{myClouds[1], uint32_t{SHADER_TYPES_CLOUD_TEXTURE} + 1, uint32_t{SHADER_TYPES_CLOUD_RW_TEXTURE} + 1},
			 std::tuple{myCloudRays[0], uint32_t{SHADER_TYPES_CLOUD_RAYS_TEXTURE}, uint32_t{SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE}},
			 std::tuple{myCloudRays[1], uint32_t{SHADER_TYPES_CLOUD_RAYS_TEXTURE} + 1, uint32_t{SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE} + 1}})
	{
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			slot);
		pipeline.SetDescriptorData(
			mainLayout, "gRWTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kGeneral},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
			rwSlot);
	}
	{
		ImageBinding binding{.sampler = {}, .imageView = *mySkyEyeViewImage.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, SHADER_TYPES_SKY_EYE_VIEW_TEXTURE);
		pipeline.SetDescriptorData(mainLayout, "gRWTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, SHADER_TYPES_SKY_EYE_VIEW_RW_TEXTURE);
	}
	{
		ImageBinding binding{.sampler = {}, .imageView = *myOceanEnvironmentImage.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, SHADER_TYPES_OCEAN_ENVIRONMENT_TEXTURE);
		pipeline.SetDescriptorData(mainLayout, "gRWTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, SHADER_TYPES_OCEAN_ENVIRONMENT_RW_TEXTURE);
	}
	{
		ImageBinding binding{.sampler = {}, .imageView = *myBackdropShadowsImage.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, SHADER_TYPES_BACKDROP_SHADOWS_TEXTURE);
		pipeline.SetDescriptorData(mainLayout, "gRWTextures", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, SHADER_TYPES_BACKDROP_SHADOWS_RW_TEXTURE);
	}
	myTransmissionLevelView = std::make_unique<ImageView>(ImageViewCreateDesc{
		device.CreateDeviceObjectCreateDesc("Transmission Level 0"),
		myGraph.GetImage(myTransmission),
		Format::kR16G16B16A16Sfloat,
		ImageAspect::kColor,
		1,
		{},
		0});
	pipeline.SetDescriptorData(
		mainLayout, "gRWTextures",
		ImageBinding{.sampler = {}, .imageView = *myTransmissionLevelView, .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
		SHADER_TYPES_TRANSMISSION_RW_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myShadowAtlas), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_SHADOW_ATLAS_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myShadowTransmittance), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE);
	// and as the caustics write it (see ComputeCausticsResolve), from their photons
	pipeline.SetDescriptorData(
		mainLayout, "gShadowTransmittanceImage",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myShadowTransmittance), .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES);
	pipeline.SetDescriptorData(
		mainLayout, "gCausticPhotons", BufferBinding{.buffer = myGraph.GetBuffer(myCausticPhotons), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	// the ocean's buffers (see ocean.slang), and its cascades' images, in their gTextures slots' order
	static_assert(SHADER_TYPES_OCEAN_SLOPES_TEXTURE == SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + (2 * SHADER_TYPES_OCEAN_CASCADE_COUNT));
	static_assert(SHADER_TYPES_OCEAN_MOMENTS_TEXTURE == SHADER_TYPES_OCEAN_SLOPES_TEXTURE + SHADER_TYPES_OCEAN_CASCADE_COUNT);
	static_assert(SHADER_TYPES_OCEAN_WHITECAP_TEXTURE == SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + SHADER_TYPES_OCEAN_CASCADE_COUNT);
	for (uint32_t imageIt = 0; imageIt < myOceanImages.size(); imageIt++)
		pipeline.SetDescriptorData(
			mainLayout,
			"gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myOceanImages[imageIt]), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + imageIt);
	pipeline.SetDescriptorData(mainLayout, "gOceanSpectrum", BufferBinding{.buffer = myOceanSpectrumBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	pipeline.SetDescriptorData(
		mainLayout, "gOceanFft", BufferBinding{.buffer = myGraph.GetBuffer(myOceanFft), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	for (uint32_t texelsIt = 0; texelsIt < myOceanTexels.size(); texelsIt++)
		pipeline.SetDescriptorData(
			mainLayout,
			"gOceanImages",
			BufferBinding{.buffer = myGraph.GetBuffer(myOceanTexels[texelsIt]), .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
			texelsIt);
	// (its foam's: its texels, kept, and its images, after the cascades')
	static_assert(SHADER_TYPES_OCEAN_FOAM_TEXTURE == SHADER_TYPES_OCEAN_WHITECAP_TEXTURE + 1);
	for (uint32_t cascadeIt = 0; cascadeIt < SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT; cascadeIt++)
	{
		pipeline.SetDescriptorData(
			mainLayout, "gOceanFoam", BufferBinding{.buffer = myOceanFoamBuffers[cascadeIt], .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, cascadeIt);
		pipeline.SetDescriptorData(
			mainLayout,
			"gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myOceanFoamImages[cascadeIt]), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascadeIt);
	}
	// (its foam texels' last whitecaps, kept, and its spray's buffers and layer, after the foam's images)
	static_assert(SHADER_TYPES_OCEAN_SPRAY_TEXTURE == SHADER_TYPES_OCEAN_FOAM_TEXTURE + SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT);
	pipeline.SetDescriptorData(mainLayout, "gOceanBreaks", BufferBinding{.buffer = myOceanBreaksBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	for (auto [name, buffer] : std::to_array<std::pair<std::string_view, FrameGraph::BufferId>>(
			 {{"gOceanSpray", myOceanSpray}, {"gOceanSprayCounts", myOceanSprayCounts}, {"gOceanSprayDraw", myOceanSprayDraw}}))
		pipeline.SetDescriptorData(
			mainLayout, name, BufferBinding{.buffer = myGraph.GetBuffer(buffer), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	for (uint32_t imageIt = 0; imageIt < myOceanSprayImages.size(); imageIt++)
		pipeline.SetDescriptorData(
			mainLayout,
			"gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myOceanSprayImages[imageIt]), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_OCEAN_SPRAY_TEXTURE + imageIt);
	// (its Ocean Light volume's grid, blur and slices, blurred and as drawn, after the spray's)
	static_assert(SHADER_TYPES_OCEAN_LIGHT_TEXTURE == SHADER_TYPES_OCEAN_SPRAY_TEXTURE + 2);
	for (auto [name, buffer] : std::to_array<std::pair<std::string_view, FrameGraph::BufferId>>(
			 {{"gOceanLightGrid", myOceanLightGrid}, {"gOceanLightBlur", myOceanLightBlur}, {"gOceanLightTexels", myOceanLightTexels}, {"gOceanLightArgs", myOceanLightArgs}}))
		pipeline.SetDescriptorData(
			mainLayout, name, BufferBinding{.buffer = myGraph.GetBuffer(buffer), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	for (auto [image, slot] : {std::pair{myOceanLightImage, 0U}, std::pair{myOceanLightDrawn, 1U}})
		pipeline.SetDescriptorData(
			mainLayout,
			"gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_OCEAN_LIGHT_TEXTURE + slot);
	// (the pairs' type named: a slot is an enum's constant, or a range's later one a uint32_t)
	for (auto [image, slot] : std::to_array<std::pair<FrameGraph::ImageId, uint32_t>>({
			 std::pair{myScatter, SHADER_TYPES_SCATTER_TEXTURE},
			 std::pair{myScatterDepth, SHADER_TYPES_SCATTER_DEPTH_TEXTURE},
			 std::pair{myScatterBackDepth, SHADER_TYPES_SCATTER_BACK_DEPTH_TEXTURE},
			 std::pair{myScatterAlbedo, SHADER_TYPES_SCATTER_ALBEDO_TEXTURE},
			 std::pair{myScatterNoisy, SHADER_TYPES_SCATTER_NOISY_TEXTURE},
			 std::pair{myScatterLight, SHADER_TYPES_SCATTER_LIGHT_TEXTURE},
			 std::pair{myUiBlurSource, SHADER_TYPES_UI_BLUR_SOURCE_TEXTURE},
			 std::pair{myUiBlurRows, SHADER_TYPES_UI_BLUR_ROWS_TEXTURE},
			 std::pair{myPrepassNormal, SHADER_TYPES_PREPASS_NORMAL_TEXTURE},
			 std::pair{myPrepassMotion, SHADER_TYPES_PREPASS_MOTION_TEXTURE},
			 std::pair{myShadowRaw, SHADER_TYPES_SHADOW_RAW_TEXTURE},
			 std::pair{myShadowBlocker, SHADER_TYPES_SHADOW_BLOCKER_TEXTURE},
			 std::pair{myShadowRows, SHADER_TYPES_SHADOW_ROWS_TEXTURE},
			 std::pair{myShadowMask, SHADER_TYPES_SHADOW_MASK_TEXTURE},
			 std::pair{myGiNearRaw, SHADER_TYPES_GI_NEAR_RAW_TEXTURE},
			 std::pair{myGiNearRows, SHADER_TYPES_GI_NEAR_ROWS_TEXTURE},
			 std::pair{myGiNear, SHADER_TYPES_GI_NEAR_TEXTURE},
			 std::pair{myGiNearFarRaw, SHADER_TYPES_GI_NEAR_FAR_RAW_TEXTURE},
			 std::pair{myGiNearFarRows, SHADER_TYPES_GI_NEAR_FAR_ROWS_TEXTURE},
			 std::pair{myGiNearShown[0], SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE},
			 std::pair{myGiNearShown[1], SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE + 1},
			 std::pair{myGiNearFarHistory[0], SHADER_TYPES_GI_NEAR_FAR_HISTORY_TEXTURE},
			 std::pair{myGiNearFarHistory[1], SHADER_TYPES_GI_NEAR_FAR_HISTORY_TEXTURE + 1},
			 std::pair{myGiNearChange, SHADER_TYPES_GI_NEAR_CHANGE_TEXTURE},
			 std::pair{myGiNearFarChange, SHADER_TYPES_GI_NEAR_FAR_CHANGE_TEXTURE},
			 std::pair{myGiNearFarShareRows, SHADER_TYPES_GI_NEAR_FAR_SHARE_ROWS_TEXTURE},
			 std::pair{myGiNearGuide, SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE},
			 std::pair{myGiNearGuideLast, SHADER_TYPES_GI_NEAR_GUIDE_LAST_TEXTURE},
			 std::pair{myGiNearGuideRows, SHADER_TYPES_GI_NEAR_GUIDE_ROWS_TEXTURE},
			 std::pair{myGiNearGuideShareRows, SHADER_TYPES_GI_NEAR_GUIDE_SHARE_ROWS_TEXTURE},
			 std::pair{myGiNearSurface, SHADER_TYPES_GI_NEAR_SURFACE_TEXTURE},
			 std::pair{myGiSides, SHADER_TYPES_GI_SIDES_TEXTURE},
			 std::pair{myTransmissionSurface, SHADER_TYPES_TRANSMISSION_SURFACE_TEXTURE},
			 std::pair{myEmitterRaw, SHADER_TYPES_EMITTER_RAW_TEXTURE},
			 std::pair{myEmitterRows, SHADER_TYPES_EMITTER_ROWS_TEXTURE},
			 std::pair{myEmitterFiltered, SHADER_TYPES_EMITTER_FILTERED_TEXTURE},
			 std::pair{myEmitterCausticLight, SHADER_TYPES_EMITTER_CAUSTIC_TEXTURE},
			 std::pair{myComposite, SHADER_TYPES_COMPOSITE_TEXTURE},
			 std::pair{myUpscaleDilatedDepth, SHADER_TYPES_UPSCALE_DILATED_DEPTH_TEXTURE},
			 std::pair{myUpscaleDilatedMotion, SHADER_TYPES_UPSCALE_DILATED_MOTION_TEXTURE},
			 std::pair{myUpscaleFarthestDepth, SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_TEXTURE},
			 std::pair{myUpscaleShadingChangeMips[0], SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_TEXTURE},
			 std::pair{myUpscaleShadingChangeMips[1], SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_TEXTURE + 1},
			 std::pair{myUpscaleShadingChangeMips[2], SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_TEXTURE + 2},
			 std::pair{myUpscaleFarthestDepthMip, SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_MIP_TEXTURE},
			 std::pair{myUpscaleShadingChange, SHADER_TYPES_UPSCALE_SHADING_CHANGE_TEXTURE},
			 std::pair{myUpscaleReactive, SHADER_TYPES_UPSCALE_REACTIVE_TEXTURE},
			 std::pair{myUpscaleLumaInstability, SHADER_TYPES_UPSCALE_LUMA_INSTABILITY_TEXTURE}}))
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			slot);
	// the visibility buffer and the main color its shading writes (views only where the Main Visibility pass uses them)
	if (myVisibilityBuffer)
	{
		pipeline.SetDescriptorData(
			mainLayout, "gVisibility",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myPrepassVisibility), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
		pipeline.SetDescriptorData(
			mainLayout, "gMainColor",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myColor), .layout = ImageLayout::kGeneral},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES);
		// (and the sea's path traced reference's image, which its pass after the shading keeps: see ComputeOceanReference)
		pipeline.SetDescriptorData(
			mainLayout, "gOceanReference",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myOceanReference), .layout = ImageLayout::kGeneral},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES);
		// and the traced glossy reflections it samples, and their filter's
		for (auto [image, slot, rwSlot] : std::array{
				 std::tuple{myReflectionRaw, SHADER_TYPES_REFLECTION_RAW_TEXTURE, SHADER_TYPES_REFLECTION_RAW_RW_TEXTURE},
				 std::tuple{myReflectionWeight, SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE, SHADER_TYPES_REFLECTION_WEIGHT_RW_TEXTURE},
				 std::tuple{myReflectionRows, SHADER_TYPES_REFLECTION_ROWS_TEXTURE, SHADER_TYPES_REFLECTION_ROWS_RW_TEXTURE},
				 std::tuple{myReflectionFiltered, SHADER_TYPES_REFLECTION_FILTERED_TEXTURE, SHADER_TYPES_REFLECTION_FILTERED_RW_TEXTURE},
				 std::tuple{myReflectionRay, SHADER_TYPES_REFLECTION_RAY_TEXTURE, SHADER_TYPES_REFLECTION_RAY_RW_TEXTURE},
				 std::tuple{myReflectionCoat, SHADER_TYPES_REFLECTION_COAT_TEXTURE, SHADER_TYPES_REFLECTION_COAT_RW_TEXTURE}})
		{
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kShaderReadOnly},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				slot);
			pipeline.SetDescriptorData(
				mainLayout, "gRWTextures",
				ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				rwSlot);
		}
	}
	for (auto [image, slot] : std::to_array<std::pair<FrameGraph::ImageId, uint32_t>>({
			 std::pair{myScatterNoisy, SHADER_TYPES_SCATTER_NOISY_RW_TEXTURE},
			 std::pair{myScatterLight, SHADER_TYPES_SCATTER_LIGHT_RW_TEXTURE},
			 std::pair{myUiBlurSource, SHADER_TYPES_UI_BLUR_SOURCE_RW_TEXTURE},
			 std::pair{myUiBlurRows, SHADER_TYPES_UI_BLUR_ROWS_RW_TEXTURE},
			 std::pair{myShadowRaw, SHADER_TYPES_SHADOW_RAW_RW_TEXTURE},
			 std::pair{myShadowBlocker, SHADER_TYPES_SHADOW_BLOCKER_RW_TEXTURE},
			 std::pair{myShadowRows, SHADER_TYPES_SHADOW_ROWS_RW_TEXTURE},
			 std::pair{myShadowMask, SHADER_TYPES_SHADOW_MASK_RW_TEXTURE},
			 std::pair{myGiNearRaw, SHADER_TYPES_GI_NEAR_RAW_RW_TEXTURE},
			 std::pair{myGiNearRows, SHADER_TYPES_GI_NEAR_ROWS_RW_TEXTURE},
			 std::pair{myGiNear, SHADER_TYPES_GI_NEAR_RW_TEXTURE},
			 std::pair{myGiNearFarRaw, SHADER_TYPES_GI_NEAR_FAR_RAW_RW_TEXTURE},
			 std::pair{myGiNearFarRows, SHADER_TYPES_GI_NEAR_FAR_ROWS_RW_TEXTURE},
			 std::pair{myGiNearShown[0], SHADER_TYPES_GI_NEAR_SHOWN_RW_TEXTURE},
			 std::pair{myGiNearShown[1], SHADER_TYPES_GI_NEAR_SHOWN_RW_TEXTURE + 1},
			 std::pair{myGiNearFarHistory[0], SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE},
			 std::pair{myGiNearFarHistory[1], SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE + 1},
			 std::pair{myGiNearChange, SHADER_TYPES_GI_NEAR_CHANGE_RW_TEXTURE},
			 std::pair{myGiNearFarChange, SHADER_TYPES_GI_NEAR_FAR_CHANGE_RW_TEXTURE},
			 std::pair{myGiNearReservoir[0], SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE},
			 std::pair{myGiNearReservoir[1], SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE + 1},
			 std::pair{myGiNearReservoir[2], SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE + 2},
			 std::pair{myGiNearReservoir[3], SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE + 3},
			 std::pair{myGiNearReservoir[4], SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE + 4},
			 std::pair{myGiNearReservoir[5], SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE + 5},
			 std::pair{myGiNearFarShareRows, SHADER_TYPES_GI_NEAR_FAR_SHARE_ROWS_RW_TEXTURE},
			 std::pair{myGiNearGuide, SHADER_TYPES_GI_NEAR_GUIDE_RW_TEXTURE},
			 std::pair{myGiNearGuideLast, SHADER_TYPES_GI_NEAR_GUIDE_LAST_RW_TEXTURE},
			 std::pair{myGiNearGuideRows, SHADER_TYPES_GI_NEAR_GUIDE_ROWS_RW_TEXTURE},
			 std::pair{myGiNearGuideShareRows, SHADER_TYPES_GI_NEAR_GUIDE_SHARE_ROWS_RW_TEXTURE},
			 std::pair{myGiNearSurface, SHADER_TYPES_GI_NEAR_SURFACE_RW_TEXTURE},
			 std::pair{myGiSides, SHADER_TYPES_GI_SIDES_RW_TEXTURE},
			 std::pair{myTransmissionSurface, SHADER_TYPES_TRANSMISSION_SURFACE_RW_TEXTURE},
			 std::pair{myEmitterRaw, SHADER_TYPES_EMITTER_RAW_RW_TEXTURE},
			 std::pair{myEmitterRows, SHADER_TYPES_EMITTER_ROWS_RW_TEXTURE},
			 std::pair{myEmitterFiltered, SHADER_TYPES_EMITTER_FILTERED_RW_TEXTURE},
			 std::pair{myEmitterCausticLight, SHADER_TYPES_EMITTER_CAUSTIC_RW_TEXTURE},
			 std::pair{myComposite, SHADER_TYPES_COMPOSITE_RW_TEXTURE},
			 std::pair{myUpscaleDilatedDepth, SHADER_TYPES_UPSCALE_DILATED_DEPTH_RW_TEXTURE},
			 std::pair{myUpscaleDilatedMotion, SHADER_TYPES_UPSCALE_DILATED_MOTION_RW_TEXTURE},
			 std::pair{myUpscaleFarthestDepth, SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_RW_TEXTURE},
			 std::pair{myUpscaleShadingChangeMips[0], SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_RW_TEXTURE},
			 std::pair{myUpscaleShadingChangeMips[1], SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_RW_TEXTURE + 1},
			 std::pair{myUpscaleShadingChangeMips[2], SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_RW_TEXTURE + 2},
			 std::pair{myUpscaleFarthestDepthMip, SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_MIP_RW_TEXTURE},
			 std::pair{myUpscaleShadingChange, SHADER_TYPES_UPSCALE_SHADING_CHANGE_RW_TEXTURE},
			 std::pair{myUpscaleReactive, SHADER_TYPES_UPSCALE_REACTIVE_RW_TEXTURE},
			 std::pair{myUpscaleLumaInstability, SHADER_TYPES_UPSCALE_LUMA_INSTABILITY_RW_TEXTURE}}))
		pipeline.SetDescriptorData(
			mainLayout, "gRWTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kGeneral},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
			slot);
	for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
	{
		pipeline.SetDescriptorData(
			mainLayout, "gShadowViews",
			BufferBinding{.buffer = myShadowViewBuffers[frameIt], .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
			frameIt);
		pipeline.SetDescriptorData(
			mainLayout, "gLightShadows",
			BufferBinding{.buffer = myLightShadowBuffers[frameIt], .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
			frameIt);
		pipeline.SetDescriptorData(
			mainLayout, "gShadowTrace",
			BufferBinding{.buffer = myShadowTraceBuffers[frameIt], .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
			frameIt);
		pipeline.SetDescriptorData(
			mainLayout, "gEmitterData",
			BufferBinding{.buffer = myEmitterDataBuffers[frameIt], .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
			frameIt);
		pipeline.SetDescriptorData(
			mainLayout, "gAerialPerspectiveData",
			BufferBinding{.buffer = myAerialPerspectiveDataBuffers[frameIt], .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
			frameIt);
		pipeline.SetDescriptorData(
			mainLayout, "gOceanData", BufferBinding{.buffer = myOceanDataBuffers[frameIt], .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, frameIt);
		pipeline.SetDescriptorData(
			mainLayout, "gLensData", BufferBinding{.buffer = myLensDataBuffers[frameIt], .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, frameIt);
		pipeline.SetDescriptorData(
			mainLayout, "gLensGhosts", BufferBinding{.buffer = myLensGhostBuffers[frameIt], .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, frameIt);
		for (auto [name, buffers] : std::array{
				 std::pair{"gClusterViews", &myClusterViewBuffers},
				 std::pair{"gClusters", &myClusterBuffers},
				 std::pair{"gClusterLights", &myClusterLightBuffers},
				 std::pair{"gUiBlurRects", &myUiBlurRectBuffers},
				 std::pair{"gCullJobs", &myCullJobBuffers},
				 std::pair{"gCullStatistics", &myCullStatisticsBuffers},
				 std::pair{"gGiStatistics", &myGiStatisticsBuffers},
				 std::pair{"gAirDump", &myAirDumpBuffers},
				 std::pair{"gGi", &myGiDataBuffers},
				 std::pair{"gGiJobs", &myGiJobs.buffers},
				 std::pair{"gGiLightCells", &myGiLightCells.buffers},
				 std::pair{"gGiLightIndices", &myGiLightIndices.buffers},
				 std::pair{"gCullViews", &myCullViewBuffers},
				 std::pair{"gDrawRecords", &myDrawRecords.buffers},
				 std::pair{"gCullCandidates", &myCullCandidates.buffers},
				 std::pair{"gCullCommands", &myCullCommandBuffers.buffers},
				 std::pair{"gCullCounts", &myCullCountBuffers.buffers}})
			pipeline.SetDescriptorData(
				mainLayout, name, BufferBinding{.buffer = (*buffers)[frameIt], .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, frameIt);
		if (myVisibilityBuffer)
			pipeline.SetDescriptorData(
				mainLayout, "gVisibilityStatistics",
				BufferBinding{.buffer = myVisibilityStatisticsBuffers[frameIt], .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
	}
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myDepth), .layout = ImageLayout::kShaderReadOnly},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_MAIN_DEPTH_TEXTURE);
	// a storage view per level of the depth pyramid, each of gDepthPyramid's slots past them the last level's (bound, so
	// none names a view of an earlier size's pyramid)
	{
		const auto& pyramid = myGraph.GetImage(myDepthPyramid);
		auto levelCount = std::min<size_t>(pyramid.GetDesc().levelCount, SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT);
		myDepthPyramidViews.clear();
		for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
			myDepthPyramidViews.push_back(std::make_unique<ImageView>(ImageViewCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("Depth Pyramid Level {}", levelIt)),
				pyramid,
				Format::kR32Sfloat,
				ImageAspect::kColor,
				1,
				{},
				levelIt}));
		for (uint32_t slotIt = 0; slotIt < SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT; slotIt++)
			pipeline.SetDescriptorData(
				mainLayout, "gDepthPyramid",
				ImageBinding{
					.sampler = {}, .imageView = *myDepthPyramidViews[std::min<size_t>(slotIt, levelCount - 1)], .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				slotIt);
	}
	// and the shadow atlas's pyramid, likewise
	{
		const auto& pyramid = myGraph.GetImage(myShadowDepthPyramid);
		auto levelCount = std::min<size_t>(pyramid.GetDesc().levelCount, SHADER_TYPES_SHADOW_DEPTH_PYRAMID_LEVEL_COUNT);
		myShadowDepthPyramidViews.clear();
		for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
			myShadowDepthPyramidViews.push_back(std::make_unique<ImageView>(ImageViewCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("Shadow Depth Pyramid Level {}", levelIt)),
				pyramid,
				Format::kR32Sfloat,
				ImageAspect::kColor,
				1,
				{},
				levelIt}));
		for (uint32_t slotIt = 0; slotIt < SHADER_TYPES_SHADOW_DEPTH_PYRAMID_LEVEL_COUNT; slotIt++)
			pipeline.SetDescriptorData(
				mainLayout, "gShadowDepthPyramid",
				ImageBinding{
					.sampler = {},
					.imageView = *myShadowDepthPyramidViews[std::min<size_t>(slotIt, levelCount - 1)],
					.layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				slotIt);
	}
	pipeline.SetDescriptorData(
		mainLayout, "gCullVisibility", BufferBinding{.buffer = myCullVisibilityBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	for (auto [name, buffer] : std::array{
			 std::pair{"gGiVoxels", &myGiVoxelBuffers[0]},
			 std::pair{"gGiVoxelEmission", &myGiVoxelBuffers[1]},
			 std::pair{"gGiRadiance", &myGiRadianceBuffer},
			 std::pair{"gGiDirect", &myGiDirectBuffer},
			 std::pair{"gGiKept", &myGiKeptBuffer},
			 std::pair{"gGiAhead", &myGiAheadBuffer},
			 std::pair{"gGiRays", &myGiRayBuffer},
			 std::pair{"gGiIrradiance", &myGiIrradianceBuffer},
			 std::pair{"gGiProbeDepth", &myGiProbeDepthBuffer},
			 std::pair{"gGiFlags", &myGiFlagBuffer},
			 std::pair{"gGiVisibility", &myGiVisibilityBuffer},
			 std::pair{"gGiCacheBlocks", &myGiCacheTableBuffer},
			 std::pair{"gGiCacheFree", &myGiCacheFreeBuffer},
			 std::pair{"gGiWorld", &myGiWorldBuffer},
			 std::pair{"gGiStaticVoxels", &myGiStaticVoxelBuffers[0]},
			 std::pair{"gGiStaticVoxelEmission", &myGiStaticVoxelBuffers[1]}})
		pipeline.SetDescriptorData(mainLayout, name, BufferBinding{.buffer = *buffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	for (uint32_t wordIt = 0; wordIt < myGiCacheBuffers.size(); wordIt++)
		pipeline.SetDescriptorData(
			mainLayout, "gGiCache", BufferBinding{.buffer = myGiCacheBuffers[wordIt], .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, wordIt);
	for (uint32_t wordIt = 0; wordIt < myGiCacheRecordBuffers.size(); wordIt++)
		pipeline.SetDescriptorData(
			mainLayout, "gGiCacheRecords", BufferBinding{.buffer = myGiCacheRecordBuffers[wordIt], .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, wordIt);
	// a voxel each until a model is voxelized (a depth of 2: a volume)
	if (!myGiVolumeImages[0].image)
		InternalReplaceGiVolumes(pipeline, glm::uvec3(1, 1, 2));
	// the depth reprojection's: the main depth's stencil, and the last frame's depth at this size (none yet)
	{
		const auto& depth = myGraph.GetImage(myDepth);
		myStencilView = std::make_unique<ImageView>(
			ImageViewCreateDesc{device.CreateDeviceObjectCreateDesc("Main Stencil View"), depth, depth.GetDesc().format, ImageAspect::kStencil});
		pipeline.SetDescriptorData(
			mainLayout, "gMainStencil",
			ImageBinding{.sampler = {}, .imageView = *myStencilView, .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
		myPreviousDepthBuffer = Buffer(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc("Previous Depth"),
			renderer::PixelCount(extent) * sizeof(float),
			BufferUsage::kStorage,
			MemoryProperty::kDeviceLocal});
		pipeline.SetDescriptorData(
			mainLayout, "gPreviousDepth", BufferBinding{.buffer = myPreviousDepthBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		pipeline.SetDescriptorData(
			mainLayout, "gReprojectedDepth", BufferBinding{.buffer = myGraph.GetBuffer(myReprojectedDepth), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		pipeline.SetDescriptorData(
			mainLayout, "gUpscaleDepth", BufferBinding{.buffer = myGraph.GetBuffer(myUpscaleDepth), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		myPreviousValid = false;
	}
	// the near field's history at this size (holding nothing yet), bound once, both of each: the frame's parity picks
	// (and the emitters', with their traced pixels' surfaces, a texel per traced pixel)
	Extent2d traced{.width = (extent.width + myEmitterStride - 1) / myEmitterStride, .height = (extent.height + myEmitterStride - 1) / myEmitterStride};
	auto screenImage = [&device](const std::string& name, Format format, Extent2d size)
	{
		ScreenImage made;
		ImageCreateDesc desc{device.CreateDeviceObjectCreateDesc(name)};
		desc.extent = size;
		desc.format = format;
		desc.tiling = ImageTiling::kOptimal;
		desc.usageFlags = ImageUsage::kStorage | ImageUsage::kSampled;
		desc.memoryFlags = MemoryProperty::kDeviceLocal;
		desc.imageAspectFlags = ImageAspect::kColor;
		desc.layout = ImageLayout::kUndefined;
		made.image = std::make_unique<Image>(std::move(desc));
		made.view = std::make_unique<ImageView>(
			ImageViewCreateDesc{device.CreateDeviceObjectCreateDesc(name + " View"), *made.image, format, ImageAspect::kColor});
		return made;
	};
	for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
	{
		// the histories that average hundreds of frames while the view is still (the near field's, the emitters' light's and
		// their highlights': 1/256 of a frame blended in) in 32 bit floats: at half precision a frame's small step up was
		// rounded away while the rare large step down (a sample its shadow ray found hidden) was kept, and the light sank
		// with the history's length: veach-mis's emitters' view 0.109 stops darker at 1500 frames than at 64 (0.001 at
		// 32 bit), the furnace's light +0.884 stops of its +1 (+0.896), the glTF research set mostly nearer its references
		// (veach-mis 0.421 to 0.290 stops blurred, crown 0.581 to 0.491, modern-hall 0.235 to 0.177), some past them
		// (coffee-maker's backdrop 0.319 to 0.411). 0.08 ms a frame more at 1440p (Bistro at night: Emitter Temporal 0.05,
		// GI Near Temporal 0.02)
		myGiNearHistoryImages[historyIt] = screenImage(std::format("GI Near History {}", historyIt), Format::kR32G32B32A32Sfloat, extent);
		// and its pixels' surfaces (distance, and packed in a second float's bits the normal, the frames its history holds
		// and whether it moves: GiNearSurfacePack), which the next frame checks its history by
		myGiNearHistoryDistanceImages[historyIt] = screenImage(std::format("GI Near Surface {}", historyIt), Format::kR32G32Sfloat, extent);
		// and the lookups' sides with their pixels' surfaces (see SHADER_TYPES_GI_SIDES_HISTORY_TEXTURE)
		myGiSidesHistoryImages[historyIt] = screenImage(std::format("GI Sides History {}", historyIt), Format::kR32G32B32A32Sfloat, extent);
		// and the emitters' light's per pixel and the pixels' surfaces (distance and packed normal), and the traced
		// pixels' surfaces (see SHADER_TYPES_EMITTER_SURFACE_TEXTURE)
		myEmitterHistoryImages[historyIt] = screenImage(std::format("Emitter History {}", historyIt), Format::kR32G32B32A32Sfloat, extent);
		myEmitterPixelSurfaceImages[historyIt] = screenImage(std::format("Emitter Pixel Surface {}", historyIt), Format::kR32G32Sfloat, extent);
		myEmitterSurfaceImages[historyIt] = screenImage(std::format("Emitter Surface {}", historyIt), Format::kR32G32B32A32Sfloat, traced);
		// and their highlights on the untraced specular (see SHADER_TYPES_EMITTER_SPECULAR_TEXTURE)
		myEmitterSpecularImages[historyIt] = screenImage(std::format("Emitter Specular {}", historyIt), Format::kR32G32B32A32Sfloat, extent);
		for (auto [image, slot, rwSlot] : std::array{
				 std::tuple{&myGiNearHistoryImages[historyIt], SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE, SHADER_TYPES_GI_NEAR_HISTORY_RW_TEXTURE},
				 std::tuple{&myGiSidesHistoryImages[historyIt], SHADER_TYPES_GI_SIDES_HISTORY_TEXTURE, SHADER_TYPES_GI_SIDES_HISTORY_RW_TEXTURE},
				 std::tuple{
					 &myGiNearHistoryDistanceImages[historyIt],
					 SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE,
					 SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_RW_TEXTURE},
				 std::tuple{&myEmitterHistoryImages[historyIt], SHADER_TYPES_EMITTER_HISTORY_TEXTURE, SHADER_TYPES_EMITTER_HISTORY_RW_TEXTURE},
				 std::tuple{&myEmitterPixelSurfaceImages[historyIt], SHADER_TYPES_EMITTER_PIXEL_SURFACE_TEXTURE, SHADER_TYPES_EMITTER_PIXEL_SURFACE_RW_TEXTURE},
				 std::tuple{&myEmitterSurfaceImages[historyIt], SHADER_TYPES_EMITTER_SURFACE_TEXTURE, SHADER_TYPES_EMITTER_SURFACE_RW_TEXTURE},
				 std::tuple{&myEmitterSpecularImages[historyIt], SHADER_TYPES_EMITTER_SPECULAR_TEXTURE, SHADER_TYPES_EMITTER_SPECULAR_RW_TEXTURE}})
		{
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = *image->view, .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				slot + historyIt);
			pipeline.SetDescriptorData(
				mainLayout, "gRWTextures",
				ImageBinding{.sampler = {}, .imageView = *image->view, .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				rwSlot + historyIt);
		}
	}
	// the traced glossy reflections' history and its pixels' surfaces (as the near field's), with the visibility buffer
	for (uint32_t historyIt = 0; historyIt < 2 && myVisibilityBuffer; historyIt++)
	{
		myReflectionHistoryImages[historyIt] = screenImage(std::format("Reflection History {}", historyIt), Format::kR16G16B16A16Sfloat, extent);
		myReflectionSurfaceImages[historyIt] = screenImage(std::format("Reflection Surface {}", historyIt), Format::kR32G32B32A32Sfloat, extent);
		for (auto [image, slot, rwSlot] : std::array{
				 std::tuple{&myReflectionHistoryImages[historyIt], SHADER_TYPES_REFLECTION_HISTORY_TEXTURE, SHADER_TYPES_REFLECTION_HISTORY_RW_TEXTURE},
				 std::tuple{&myReflectionSurfaceImages[historyIt], SHADER_TYPES_REFLECTION_SURFACE_TEXTURE, SHADER_TYPES_REFLECTION_SURFACE_RW_TEXTURE}})
		{
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = *image->view, .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				slot + historyIt);
			pipeline.SetDescriptorData(
				mainLayout, "gRWTextures",
				ImageBinding{.sampler = {}, .imageView = *image->view, .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				rwSlot + historyIt);
		}
	}
	// what temporal upscaling keeps from frame to frame (holding nothing yet: the first frame takes no history, see
	// SHADER_TYPES_UPSCALE_HISTORY), bound once, both of each: the frame's parity picks. the luma, the accumulation (and the luma's
	// log mean and variance, see UpscaleGateShadingChange) and the luma history at the render size, the color at the output's
	for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
	{
		myUpscaleImages.luma[historyIt] = screenImage(std::format("Upscale Luma {}", historyIt), Format::kR16Sfloat, extent);
		myUpscaleImages.accumulation[historyIt] = screenImage(std::format("Upscale Accumulation {}", historyIt), Format::kR16G16B16A16Sfloat, extent);
		myUpscaleImages.lumaHistory[historyIt] = screenImage(std::format("Upscale Luma History {}", historyIt), Format::kR16G16B16A16Sfloat, extent);
		myUpscaleImages.color[historyIt] = screenImage(std::format("Upscale Color {}", historyIt), Format::kR16G16B16A16Sfloat, outputExtent);
		for (auto [image, slot, rwSlot] : std::array{
				 std::tuple{&myUpscaleImages.luma[historyIt], SHADER_TYPES_UPSCALE_LUMA_TEXTURE, SHADER_TYPES_UPSCALE_LUMA_RW_TEXTURE},
				 std::tuple{&myUpscaleImages.accumulation[historyIt], SHADER_TYPES_UPSCALE_ACCUMULATION_TEXTURE, SHADER_TYPES_UPSCALE_ACCUMULATION_RW_TEXTURE},
				 std::tuple{&myUpscaleImages.lumaHistory[historyIt], SHADER_TYPES_UPSCALE_LUMA_HISTORY_TEXTURE, SHADER_TYPES_UPSCALE_LUMA_HISTORY_RW_TEXTURE},
				 std::tuple{&myUpscaleImages.color[historyIt], SHADER_TYPES_UPSCALE_COLOR_TEXTURE, SHADER_TYPES_UPSCALE_COLOR_RW_TEXTURE}})
		{
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = *image->view, .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				slot + historyIt);
			pipeline.SetDescriptorData(
				mainLayout, "gRWTextures",
				ImageBinding{.sampler = {}, .imageView = *image->view, .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				rwSlot + historyIt);
		}
	}
	// the new locks: what the first frame's accumulation reads of them is garbage, but it reads none (no history), and
	// clears every pixel's
	myUpscaleImages.newLocks = screenImage("Upscale New Locks", Format::kR16Sfloat, outputExtent);
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = *myUpscaleImages.newLocks.view, .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_UPSCALE_NEW_LOCKS_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gRWTextures",
		ImageBinding{.sampler = {}, .imageView = *myUpscaleImages.newLocks.view, .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
		SHADER_TYPES_UPSCALE_NEW_LOCKS_RW_TEXTURE);
	// the lens pass's image at the output's size (see LensData), sampled by the final pass, written by the Lens pass
	myLensedImage = screenImage("Lensed", Format::kR16G16B16A16Sfloat, outputExtent);
	pipeline.SetDescriptorData(
		mainLayout, "gTextures",
		ImageBinding{.sampler = {}, .imageView = *myLensedImage.view, .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
		SHADER_TYPES_LENSED_TEXTURE);
	pipeline.SetDescriptorData(
		mainLayout, "gRWTextures",
		ImageBinding{.sampler = {}, .imageView = *myLensedImage.view, .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
		SHADER_TYPES_LENSED_RW_TEXTURE);
	// the bloom's chain (see ComputeBloomDown): sampled whole, and a storage view per level (the slots past them the
	// last's, bound, so none names a view of an earlier size's chain); and the flares' image
	{
		const auto& bloom = myGraph.GetImage(myBloom);
		auto levelCount = std::min<size_t>(bloom.GetDesc().levelCount, SHADER_TYPES_BLOOM_LEVEL_COUNT);
		myBloomViews.clear();
		for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
			myBloomViews.push_back(std::make_unique<ImageView>(ImageViewCreateDesc{
				device.CreateDeviceObjectCreateDesc(std::format("Bloom Level {}", levelIt)), bloom, Format::kR16G16B16A16Sfloat, ImageAspect::kColor, 1, {}, levelIt}));
		for (uint32_t slotIt = 0; slotIt < SHADER_TYPES_BLOOM_LEVEL_COUNT; slotIt++)
			pipeline.SetDescriptorData(
				mainLayout, "gBloomLevels",
				ImageBinding{.sampler = {}, .imageView = *myBloomViews[std::min<size_t>(slotIt, levelCount - 1)], .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				slotIt);
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myBloom), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_BLOOM_TEXTURE);
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = myGraph.GetView(myFlare), .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_FLARE_TEXTURE);
		// and the depth of field's, each sampled by a later pass and written as a storage image by its own
		for (auto [image, sampled, storage] : {
				 std::tuple{myDofOut, SHADER_TYPES_DOF_TEXTURE, SHADER_TYPES_DOF_RW_TEXTURE},
				 std::tuple{myDofHalf, SHADER_TYPES_DOF_HALF_TEXTURE, SHADER_TYPES_DOF_HALF_RW_TEXTURE},
				 std::tuple{myDofBlur, SHADER_TYPES_DOF_BLUR_TEXTURE, SHADER_TYPES_DOF_BLUR_RW_TEXTURE},
				 std::tuple{myDofTiles, SHADER_TYPES_DOF_TILES_TEXTURE, SHADER_TYPES_DOF_TILES_RW_TEXTURE},
				 std::tuple{myDofTilesDilated, SHADER_TYPES_DOF_TILES_DILATED_TEXTURE, SHADER_TYPES_DOF_TILES_DILATED_RW_TEXTURE},
				 std::tuple{myMotionBlur, SHADER_TYPES_MOTION_BLUR_TEXTURE, SHADER_TYPES_MOTION_BLUR_RW_TEXTURE},
				 std::tuple{myUpscaleCaustics, SHADER_TYPES_UPSCALE_CAUSTICS_TEXTURE, SHADER_TYPES_UPSCALE_CAUSTICS_RW_TEXTURE},
				 std::tuple{myMotionVelocity, SHADER_TYPES_MOTION_VELOCITY_TEXTURE, SHADER_TYPES_MOTION_VELOCITY_RW_TEXTURE},
				 std::tuple{myMotionTiles, SHADER_TYPES_MOTION_TILES_TEXTURE, SHADER_TYPES_MOTION_TILES_RW_TEXTURE},
				 std::tuple{myMotionTilesDilated, SHADER_TYPES_MOTION_TILES_DILATED_TEXTURE, SHADER_TYPES_MOTION_TILES_DILATED_RW_TEXTURE},
				 std::tuple{myStar, SHADER_TYPES_STAR_TEXTURE, SHADER_TYPES_STAR_RW_TEXTURE},
				 std::tuple{myStarTiles, SHADER_TYPES_STAR_TILES_TEXTURE, SHADER_TYPES_STAR_TILES_RW_TEXTURE},
				 std::tuple{myStarSource, SHADER_TYPES_STAR_SOURCE_TEXTURE, SHADER_TYPES_STAR_SOURCE_RW_TEXTURE},
				 std::tuple{myStreakSum, SHADER_TYPES_STREAK_SUM_TEXTURE, SHADER_TYPES_STREAK_SUM_RW_TEXTURE}})
		{
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kShaderReadOnly},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				sampled);
			pipeline.SetDescriptorData(
				mainLayout, "gRWTextures",
				ImageBinding{.sampler = {}, .imageView = myGraph.GetView(image), .layout = ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				storage);
		}
	}
	// the Flare layout's set (see flare.slang): the lens and its ghosts per frame index, and the glare's sources, the
	// same buffers as the main layout's
	{
		constexpr uint32_t kFlareSet = 1;
		const auto flareLayout = pipeline.GetLayoutHandle("Flare");
		for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
		{
			pipeline.SetDescriptorData(flareLayout, "gFlareLens", BufferBinding{.buffer = myLensDataBuffers[frameIt], .offset = 0}, kFlareSet, frameIt);
			pipeline.SetDescriptorData(flareLayout, "gFlareGhosts", BufferBinding{.buffer = myLensGhostBuffers[frameIt], .offset = 0}, kFlareSet, frameIt);
		}
		pipeline.SetDescriptorData(flareLayout, "gFlareSourceCount", BufferBinding{.buffer = *myLensSourceCountBuffer, .offset = 0}, kFlareSet);
		pipeline.SetDescriptorData(flareLayout, "gFlareSources", BufferBinding{.buffer = *myLensSourceBuffer, .offset = 0}, kFlareSet);
		pipeline.InvalidateDescriptorSets();
	}
	myUpscaleHistoryValid = false;
	myGiNearHistoryValid = false;
	myGiSidesHistoryValid = false;
	myEmitterHistoryValid = false;
	myReflectionHistoryValid = false;
	myGlassHistoryValid = false;
	// the emitters' reservoirs at this size (see ComputeEmitterShade): per traced pixel a uint4, in three parts: the frame's
	// before their spatial reuse, and after it the frame's and the last frame's; and two more, the frame's points as Emitter
	// Shade found them reaching their pixels (kEmitterPointsPart: where, and their light), which the untraced specular
	// takes their highlights of (EmitterSpecular)
	{
		uint64_t tracedCount = static_cast<uint64_t>(traced.width) * traced.height;
		myEmitterReservoirBuffer = Buffer(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc("Emitter Reservoirs"),
			std::max<uint64_t>(5 * tracedCount, 1) * 4 * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kDeviceLocal});
		pipeline.SetDescriptorData(
			mainLayout, "gEmitterReservoirs", BufferBinding{.buffer = myEmitterReservoirBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		// the caustics' cells (made with the rest: what is bound stays put while frames are in flight), emptied before their
		// first use (Emitter Caustic Cells Clear)
		// as many as hold the cells of a frame of this size: a third of its pixels (the finest cells 4 pixels each, the two
		// coarser levels a quarter and a sixteenth as many) and half as many again for what is in the views behind what
		// they show, in a table two thirds full at most (a power of two; whatever traces the photons, the ray queries or the BVHs).
		// 67 MB at 3840x2160 balanced, 34 at 2560x1440
		myEmitterCausticCellCount =
			std::bit_ceil(static_cast<uint32_t>(std::max<uint64_t>(renderer::PixelCount(extent) / 2, 1U << 16)));
		myEmitterCausticCellBuffer = Buffer(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc("Emitter Caustic Cells"),
			uint64_t{myEmitterCausticCellCount} * SHADER_TYPES_EMITTER_CAUSTIC_CELL_WORD_COUNT * sizeof(uint32_t),
			BufferUsage::kStorage | BufferUsage::kTransferDestination,
			MemoryProperty::kDeviceLocal});
		pipeline.SetDescriptorData(
			mainLayout, "gEmitterCausticCells", BufferBinding{.buffer = myEmitterCausticCellBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		myEmitterCausticCellsValid = false;
	}
	for (auto [name, buffer] : std::array{
			 std::pair{"gOitHeads", myOitHeads}, std::pair{"gOitNodes", myOitNodes}, std::pair{"gOitCounter", myOitCounter},
			 std::pair{"gOceanBeam", myOceanBeam}})
		pipeline.SetDescriptorData(
			mainLayout, name, BufferBinding{.buffer = myGraph.GetBuffer(buffer), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	if (myVisibilityBuffer)
		for (auto [name, buffer] : std::array{std::pair{"gVisibilityTiles", myVisibilityTiles}, std::pair{"gReflectionList", myReflectionList}})
			pipeline.SetDescriptorData(
				mainLayout, name, BufferBinding{.buffer = myGraph.GetBuffer(buffer), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	pipeline.SetDescriptorData(mainLayout, "gLensSourceCount", BufferBinding{.buffer = *myLensSourceCountBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	pipeline.SetDescriptorData(mainLayout, "gLensSources", BufferBinding{.buffer = *myLensSourceBuffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	pipeline.SetDescriptorData(
		mainLayout, "gShadowTraceList", BufferBinding{.buffer = myGraph.GetBuffer(myShadowTraceList), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	pipeline.SetDescriptorData(
		mainLayout, "gShadowTraceTiles", BufferBinding{.buffer = myGraph.GetBuffer(myShadowTraceTiles), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
}

void Renderer::Prepare(CommandBufferHandle cmd)
{
	// the transmission texture is only written in frames with transmissive materials, but bound in every one (as are the
	// shadow atlas, in frames with shadows, and the scatter targets, in frames with scattering materials)
	myGraph.GetImage(myTransmission).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor);
	myGraph.GetImage(myShadowAtlas).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kDepth);
	myGraph.GetImage(myShadowTransmittance).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor);
	myGraph.GetImage(myScatter).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor);
	myGraph.GetImage(myScatterDepth).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kDepth);
	myGraph.GetImage(myScatterBackDepth).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kDepth);
	myGraph.GetImage(myScatterAlbedo).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor);
	myGraph.GetImage(myScatterNoisy).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor);
	myGraph.GetImage(myScatterLight).Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor);
}

void Renderer::SetCaptureOutput(RenderOutput* output)
{
	myCaptureOutput = output;
	for (auto pass : myRenderOutputPasses)
		myGraph.SetEnabled(pass, output == nullptr);
}

void Renderer::RestartSequences()
{
	// the frames' counts, as Records start them
	mySequenceStart = myFrameCount;
	myUpscaleFrame = 0;
	myGiNearFrame = 0;
	myReflectionFrame = 0;
	myEmitterFrame = 0;
	// (and the caustics' cells, whose frames are counted by it, emptied)
	myEmitterCausticCellsValid = false;
	myEmitterReferenceFrameCount = 0;
	myGiStaggerFrame = 0;
	myGiStillFrameCount = 0;
	myGiCacheSettledFrameCount = 0;
	// the indirect lighting's clocks and frame length, and all of it made again as for a new scene (its clips voxelized,
	// its buffers cleared, the surface cache started over: see InternalPlanGi's changed)
	myGiClipClocks.clear();
	myGiFrameTime.reset();
	myGiFrameSeconds = myGiFixedFrameSeconds.value_or(1.0 / 60.0);
	myGiRestart = true;
	// the shadow views drawn again rather than kept
	myShadowCacheStale.store(true, std::memory_order_relaxed);
	// what the gpu counted (read back a frame index's SHADER_TYPES_FRAME_COUNT frames later), from its defaults again, and
	// the frames before the restart's counts skipped as they are read
	myStaleStatisticsCount = SHADER_TYPES_FRAME_COUNT;
	myVisibilityPlainShare = 1.0F;
	myGiActiveProbeCount = 0;
	myGiCacheBlocksCounted = 0;
	myGiCacheActiveBlocksCounted = 0;
	// what the passes keep from frame to frame, none of it kept
	myUpscaleHistoryValid = false;
	myGiNearHistoryValid = false;
	myGiSidesHistoryValid = false;
	myEmitterHistoryValid = false;
	myReflectionHistoryValid = false;
	myGlassHistoryValid = false;
	myAerialPerspectiveHistoryValid = false;
	myFogHistoryValid = false;
	myCloudHistoryValid = false;
	myCloudShadowWhole = false;
	myCloudEnvironmentMade = false;
	// the fog's irradiance and the Ocean Light's means (myOceanHistory) made again from this frame's, not kept from the
	// frames before, which differed from run to run with how the threads paced them
	myFogIrradianceMade = false;
	// and what the frames before it paced: the sea's foam and its surface's history, the clouds' pace and drift, the
	// turns their shadow's levels took and owe, and their volume about the eye (the scene's time goes back to its start
	// with the restart: see Scene::RestartSequences)
	myOceanFoamValid = false;
	myOceanHistory = false;
	myCloudDriftLast.reset();
	myCloudSpeed = 0.0F;
	myCloudFollow = false;
	myCloudShadowTurnNumbers = {};
	myCloudShadowRate = 0.0F;
	myGiCloudShadowChange = 0.0F;
	myCloudEnvironmentSameFrameCount = 0;
	myCloudVolumeMade = false;
}

void Renderer::Record(FrameQueues& queues, Pipeline& pipeline, const FrameInputs& inputs)
{
	ZoneScopedN("Renderer::Record");

	ENSURE(inputs.exposureHistogram && inputs.graphicsQueue && inputs.graphicsQueue == &queues.GetGraphicsQueue());

	// the passes' timings collected since the last frame (see GpuProfiler::Collect, in the frame loop): the ui's smoothed
	// (an exponential moving average over the frames that timed a pass, which may be few: the backend may not write every
	// timestamp), and shown until a pass hasn't been timed for a while, so that the list doesn't flicker. the compute
	// queue's passes are its profiler's
	auto* computeProfiler = queues.GetComputeQueue() != nullptr ? queues.GetComputeQueue()->GetProfiler() : nullptr;
	if (auto* profiler = inputs.graphicsQueue->GetProfiler())
	{
		constexpr double kSmoothing = 0.1;
		constexpr uint64_t kShownRecords = 240; // 2 seconds at 120 frames a second
		myRecordCount++;
		auto timings = profiler->TakeTimings(myGraph.GetTimingGroup());
		if (computeProfiler != nullptr)
		{
			auto computeTimings = computeProfiler->TakeTimings(myGraph.GetTimingGroup());
			if (myCollectTimings)
				for (const auto& [name, milliseconds] : computeTimings)
					if (!std::ranges::contains(myComputeQueuePasses, name))
						myComputeQueuePasses.emplace_back(name);
			std::ranges::move(computeTimings, std::back_inserter(timings));
		}
		for (const auto& [name, milliseconds] : timings)
		{
			auto it = std::ranges::find(mySmoothedTimings, name, [](const auto& timing) { return std::string_view(timing.name); });
			if (it == mySmoothedTimings.end())
				it = mySmoothedTimings.insert(mySmoothedTimings.end(), {.name = std::string(name), .milliseconds = milliseconds});
			else
				it->milliseconds += kSmoothing * (milliseconds - it->milliseconds);
			it->lastRecord = myRecordCount;
			if (myCollectTimings)
			{
				auto collected = std::ranges::find(myCollectedTimings, name, [](const auto& entry) { return std::string_view(entry.first); });
				if (collected == myCollectedTimings.end())
					collected = myCollectedTimings.insert(myCollectedTimings.end(), {std::string(name), {}});
				collected->second.push_back(milliseconds);
			}
		}
		std::vector<std::pair<std::string, double>> shown;
		for (const auto& timing : mySmoothedTimings)
			if (myRecordCount - timing.lastRecord <= kShownRecords)
				shown.emplace_back(timing.name, timing.milliseconds);
		myPassTimings.Write().Get() = std::move(shown);
	}

	// a frame index's statistics, for SHADER_TYPES_FRAME_COUNT frames after RestartSequences, are of frames recorded
	// before it, which vary from run to run: skipped (emptied all the same), so that what they steer (the visibility
	// buffer's sorting, the surface cache's pools) starts from the restart
	bool staleStatistics = myStaleStatisticsCount > 0;
	if (staleStatistics)
		myStaleStatisticsCount--;
	// what the occlusion culling decided the last time this frame index ran (the caller waited for it), and
	// emptied for this frame
	{
		auto& buffer = myCullStatisticsBuffers[inputs.frameIndex];
		auto memory = buffer.Map();
		std::array<uint32_t, SHADER_TYPES_CULL_STATISTIC_COUNT * SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT> statistics{};
		buffer.Invalidate(0, sizeof(statistics));
		std::memcpy(statistics.data(), memory.data(), sizeof(statistics));
		if (!staleStatistics && std::ranges::any_of(statistics, [](uint32_t count) { return count != 0; }))
		{
			myCullStatistics.Write().Get() = statistics;
			if (myCollectTimings)
			{
				for (size_t statisticIt = 0; statisticIt < statistics.size(); statisticIt++)
					myCullStatisticSums[statisticIt] += statistics[statisticIt];
				myCullStatisticFrameCount++;
			}
		}
		std::memset(memory.data(), 0, sizeof(statistics));
		buffer.Flush(0, sizeof(statistics));
		buffer.Unmap();
	}
	// and how the visibility buffer's tiles were sorted (see gVisibilityStatistics), where they were: the share of the tiles
	// with something drawn without a material with an extended layer, which decides whether the next frames sort them
	if (myVisibilityBuffer)
	{
		auto& buffer = myVisibilityStatisticsBuffers[inputs.frameIndex];
		auto memory = buffer.Map();
		std::array<uint32_t, SHADER_TYPES_VISIBILITY_STATISTIC_COUNT> statistics{};
		buffer.Invalidate(0, sizeof(statistics));
		std::memcpy(statistics.data(), memory.data(), sizeof(statistics));
		if (!staleStatistics && statistics[SHADER_TYPES_VISIBILITY_STATISTIC_PLAIN] + statistics[SHADER_TYPES_VISIBILITY_STATISTIC_EXTENDED] != 0)
		{
			auto extent = myGraph.GetExtent();
			auto tiles = [](uint32_t pixels) { return (pixels + SHADER_TYPES_VISIBILITY_TILE_SIZE - 1) / SHADER_TYPES_VISIBILITY_TILE_SIZE; };
			myVisibilityPlainShare = static_cast<float>(statistics[SHADER_TYPES_VISIBILITY_STATISTIC_PLAIN]) /
									 static_cast<float>(std::max(tiles(extent.width) * tiles(extent.height), 1U));
		}
		std::memset(memory.data(), 0, sizeof(statistics));
		buffer.Flush(0, sizeof(statistics));
		buffer.Unmap();
	}
	// and what the indirect lighting's probes counted (see gGiStatistics), emptied for this frame
	{
		auto& buffer = myGiStatisticsBuffers[inputs.frameIndex];
		auto memory = buffer.Map();
		std::array<uint32_t, SHADER_TYPES_GI_STATISTIC_COUNT> statistics{};
		buffer.Invalidate(0, sizeof(statistics));
		std::memcpy(statistics.data(), memory.data(), sizeof(statistics));
		// per clip, of those that frame updated (see GiData::updated): the rays per probe are budgeted by every clip's
		// probes, and the cache's pool holds every clip's pages; the records are taken by the frame's clips alone
		for (uint32_t clipIt = 0; clipIt < SHADER_TYPES_GI_CLIP_COUNT; clipIt++)
		{
			if ((myGiClipsUpdated[inputs.frameIndex] & (1U << clipIt)) == 0)
				continue;
			myGiClipProbeCounts[clipIt] = statistics[SHADER_TYPES_GI_STATISTIC_CLIP_FIRST + (SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT * clipIt)];
			myGiClipCacheBlockCounts[clipIt] = statistics[SHADER_TYPES_GI_STATISTIC_CLIP_FIRST + (SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT * clipIt) + 1];
			myGiClipProbeVoxelCounts[clipIt] = statistics[SHADER_TYPES_GI_STATISTIC_CLIP_FIRST + (SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT * clipIt) + 2];
		}
		myGiClipsUpdated[inputs.frameIndex] = 0;
		myGiActiveProbeCount = std::accumulate(myGiClipProbeCounts.begin(), myGiClipProbeCounts.end(), 0U);
		// what the surface cache's pools must hold (see InternalPlanGi)
		myGiCacheBlocksCounted = std::accumulate(myGiClipCacheBlockCounts.begin(), myGiClipCacheBlockCounts.end(), 0U);
		if (!staleStatistics)
			myGiCacheActiveBlocksCounted = statistics[SHADER_TYPES_GI_STATISTIC_CACHE_ACTIVE_BLOCKS];
		// the rays a frame the final gather's traced pixels of what moves take (GiData::nearMovingRayCount): as many
		// as that frame's pixels would have added no more than kGiNearMovingRayShare of the frame's rays with (each word
		// the pixels that wanted one more, SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS), and more than the frames take now
		// only once they add under three quarters of that, so that a count at the share's edge doesn't change the rays
		// from frame to frame
		if (!staleStatistics)
		{
			constexpr uint32_t kGiNearMovingRayShare = 4; // a quarter of the traced pixels' rays more at most
			auto extent = myGraph.GetExtent();
			uint32_t tracedPixelCount = ((extent.width + myGiNearStride - 1) / myGiNearStride) * ((extent.height + myGiNearStride - 1) / myGiNearStride);
			uint32_t fitCount = 1;
			uint32_t roomCount = 1;
			uint32_t addedCount = 0;
			for (uint32_t rayCount = 2; rayCount <= myGiGatherMovingRayCount; rayCount++)
			{
				addedCount += statistics[SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS + rayCount - 2];
				if (addedCount * kGiNearMovingRayShare <= tracedPixelCount)
					fitCount = rayCount;
				if (addedCount * kGiNearMovingRayShare * 4 <= tracedPixelCount * 3)
					roomCount = rayCount;
			}
			myGiNearMovingRayCount = std::min(fitCount, std::max(myGiNearMovingRayCount, roomCount));
		}
		// how much the clouds' shadow near the eye changes a frame (see ComputeCloudShadow, myCloudShadowRate): the mean
		// of what it differs by across SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH either side of a place along the wind, as
		// that frame's texels counted it, by how far the wind takes it a frame; a frame that made all of the map, or
		// without wind, counted none, and says nothing
		if (!staleStatistics && statistics[SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW + 1] != 0)
			myCloudShadowRate = static_cast<float>(statistics[SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW]) /
								(SHADER_TYPES_CLOUD_SHADOW_CHANGE_SCALE * static_cast<float>(statistics[SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW + 1])) *
								myCloudSpeed / (2.0F * SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH);
		// the world cache's counters (GI World Fold's copy of them). what a frame adds is a budget (see GiWorldAdd): where
		// a frame's cells take more than seven eighths of the slots, the cells take turns, every other update, then every
		// fourth (GiData::worldStride), and every update again once they take less than three eighths (half of what
		// brings the turns: twice as many then fit); a change is held for the frames whose counters are still of the
		// stride before, and a frame that added nothing (a settled cache traces every other one) says nothing. it failed
		// hard on a frame that ran out, which a cold cache did (every block traced, the review plan's step 5: Sponza
		// stopped three seconds after its load) and veach-bidir's view, most of whose cells are in it (415 thousand cells a
		// frame for 262 thousand slots), and 16 rays a voxel filled a coarse cell's sums
		if (myGiWorldSlotCount != 0)
		{
			const uint32_t* world = &statistics[SHADER_TYPES_GI_STATISTIC_WORLD_FIRST];
			constexpr uint32_t kGiWorldStrideMost = 64;
			constexpr uint32_t kGiWorldStrideHoldFrameCount = 8;
			uint32_t taken = world[SHADER_TYPES_GI_WORLD_COUNTER_SLOTS];
			if (myGiWorldStrideHoldFrameCount > 0)
				myGiWorldStrideHoldFrameCount--;
			else if (world[SHADER_TYPES_GI_WORLD_COUNTER_SAMPLES] == 0)
				;
			else if (taken > myGiWorldSlotCount / 8 * 7 && myGiWorldStride < kGiWorldStrideMost)
			{
				myGiWorldStride *= 2;
				myGiWorldStrideHoldFrameCount = kGiWorldStrideHoldFrameCount;
			}
			else if (taken < myGiWorldSlotCount / 8 * 3 && myGiWorldStride > 1)
			{
				myGiWorldStride /= 2;
				myGiWorldStrideHoldFrameCount = kGiWorldStrideHoldFrameCount;
			}
			if (myCollectTimings && world[SHADER_TYPES_GI_WORLD_COUNTER_SAMPLES] != 0)
			{
				for (uint32_t counterIt = 0; counterIt < SHADER_TYPES_GI_WORLD_COUNTER_COUNT; counterIt++)
					myGiWorldCounterSums[counterIt] += world[counterIt];
				myGiWorldMostSlots = std::max(myGiWorldMostSlots, world[SHADER_TYPES_GI_WORLD_COUNTER_SLOTS]);
				myGiWorldFrameCount++;
			}
			if (myCollectTimings)
			{
				uint32_t part = myGiWorldSweepFrameCount++ % SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT;
				myGiWorldHeld[part] = statistics[SHADER_TYPES_GI_STATISTIC_WORLD_HELD];
				myGiWorldLive[part] = statistics[SHADER_TYPES_GI_STATISTIC_WORLD_LIVE];
				if (myGiWorldSweepFrameCount >= SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT)
					myGiWorldMostLive = std::max(myGiWorldMostLive, std::accumulate(myGiWorldLive.begin(), myGiWorldLive.end(), 0U));
			}
		}
		if (statistics[SHADER_TYPES_GI_STATISTIC_CAPPED_RAYS] != 0)
		{
			auto f = [&](uint32_t index) { return std::bit_cast<float>(statistics[index]); };
			std::println(stderr, "indirect lighting: {} rays hit the walk's step cap, one from ({:.4f}, {:.4f}, {:.4f}) along ({:.6f}, {:.6f}, {:.6f})",
						 statistics[SHADER_TYPES_GI_STATISTIC_CAPPED_RAYS], f(SHADER_TYPES_GI_STATISTIC_CAPPED_ORIGIN), f(SHADER_TYPES_GI_STATISTIC_CAPPED_ORIGIN + 1), f(SHADER_TYPES_GI_STATISTIC_CAPPED_ORIGIN + 2),
						 f(SHADER_TYPES_GI_STATISTIC_CAPPED_DIRECTION), f(SHADER_TYPES_GI_STATISTIC_CAPPED_DIRECTION + 1), f(SHADER_TYPES_GI_STATISTIC_CAPPED_DIRECTION + 2));
			std::println(stderr, "  in clip {} at t {:.4f} of {:.4f} (box exit {:.4f}), voxel ({}, {}, {}), travelled {:.4f}", f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE),
						 f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE + 1), f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE + 2), f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE + 3), f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE + 4),
						 f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE + 5), f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE + 6), f(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE + 7));
		}
		if (statistics[SHADER_TYPES_GI_STATISTIC_CAPPED_BVH_RAYS] != 0)
			std::println(
				stderr, "indirect lighting: {} rays hit the BVH traversal's step cap (BVH_MAX_STEP_COUNT)", statistics[SHADER_TYPES_GI_STATISTIC_CAPPED_BVH_RAYS]);
		if (myGiDump)
		{
			constexpr size_t kDumpSize = SHADER_TYPES_GI_CLIP_COUNT * SHADER_TYPES_GI_DUMP_FLOAT_COUNT * sizeof(float);
			buffer.Invalidate(sizeof(statistics), kDumpSize);
			std::memcpy(myGiDumpValues.data(), memory.data() + sizeof(statistics), kDumpSize);
			// the point under the pixel, as ComputeMain found it (see GiData::dumpPixel)
			if (myGiDumpPixel && statistics[SHADER_TYPES_GI_STATISTIC_DUMP_POINT + 3] != 0)
				for (int axisIt = 0; axisIt < 3; axisIt++)
					myGiDumpPoint[axisIt] = std::bit_cast<float>(statistics[SHADER_TYPES_GI_STATISTIC_DUMP_POINT + static_cast<uint32_t>(axisIt)]);
		}
		if (myCollectTimings && statistics[SHADER_TYPES_GI_STATISTIC_ACTIVE_PROBES] > 0)
		{
			myGiActiveProbeSum += statistics[SHADER_TYPES_GI_STATISTIC_ACTIVE_PROBES];
			myGiRayCountSum += myGiRayCountThisFrame;
			myGiProbeVoxelSum += std::accumulate(myGiClipProbeVoxelCounts.begin(), myGiClipProbeVoxelCounts.end(), 0U);
			myGiStatisticFrameCount++;
		}
		std::memset(memory.data(), 0, sizeof(statistics));
		buffer.Flush(0, sizeof(statistics));
		buffer.Unmap();
	}

	FrameInputs frame = inputs;
	// (the frames in a row the model's pose has stayed as it was, which the still histories go by: InternalModelStillFrameCount)
	myModelStillFrameCount = inputs.modelStill ? std::min(myModelStillFrameCount + 1U, 0xFFFFU) : 0U;
	frame.pushConstants.framebufferWidth = myGraph.GetExtent().width;
	frame.pushConstants.oitNodeCapacity = myOitNodeCapacity;
	myFrame.inputs = &frame;
	myFrame.mainLayout = pipeline.GetLayoutHandle("Main");
	myFrame.flareLayout = pipeline.GetLayoutHandle("Flare");
	// a binding of the pipeline per recorder of the graph's (see FrameGraph::PassContext::recorder)
	if (myBindings.empty() || &myBindings.front().GetPipeline() != &pipeline)
		myBindings.clear();
	for (auto recorderCount = myGraph.GetRecorderCount(frame.executor); myBindings.size() < recorderCount;)
		myBindings.emplace_back(pipeline);
	myFrameStatisticsThisFrame = FrameStatistics{
		.culling = frame.culling,
		.gpuCulling = myGpuCulling,
		.mainViewCount = frame.grid.x * frame.grid.y,
		.lightCount = static_cast<uint32_t>(frame.lights.size()),
		.clusteredLights = frame.clusteredLights};

	// the scene's draws: in two phases if it has transmissive materials
	myTwoPhases = false;
	// (and whether any is glass to the traced rays: transmissive and not blended, as bvh::Triangles flags them)
	bool glass = false;
	if (frame.model != nullptr)
	{
		const auto& materials = frame.model->GetDesc().materials;
		for (size_t materialIt = 0; materialIt < materials.size(); materialIt++)
		{
			myTwoPhases |= !materials[materialIt].blend && frame.transmissive(materialIt);
			glass |= !materials[materialIt].blend && materials[materialIt].transmission > 0.0F;
		}
	}
	// what the frame as it is set leaves unused, which the main pass's shading is specialized without (see
	// myShadingSkipped), where the materials' pipelines are specialized at all (SPEEDO_SHADER_TIERS=0: none is). the
	// fragments' pipelines by their draws' variants (a pipeline asked for is drawn with once it exists, the generic one
	// meanwhile: a debug view switched on draws at once)
	bool specializes = myStateTiers && frame.specialization.has_value();
	// (the world cache on or off, as the frame says: its storage is made and given up as that changes, see InternalPlanGi)
	myGiWorldOn = frame.giWorldGrid;
	bool worldOff = !(myGiWorldOn && frame.giSurfaceCache);
	// (and the clouds' lookups where there are none, SHADER_TYPES_LAYERS_CLOUDS: the main pass's shading, here, the
	// Reflection Trace pass's kernel and the indirect lighting's trace and traced resolve)
	myCloudsSkipped = myStateTiers && !renderer::Clouds(frame) ? SHADER_TYPES_LAYERS_CLOUDS : 0;
	// (and the sea's where the scene doesn't stand on the ocean, SHADER_TYPES_LAYERS_OCEAN, else its mirror's where the
	// caustics above are off, SHADER_TYPES_LAYERS_OCEAN_MIRROR)
	bool ocean = frame.ocean;
	auto oceanSkipped = static_cast<uint16_t>(!ocean ? SHADER_TYPES_LAYERS_OCEAN : (myOceanLightSideCount < SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT ? SHADER_TYPES_LAYERS_OCEAN_MIRROR : 0U));
	myShadingSkipped = static_cast<uint16_t>(
		(specializes && worldOff && frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_NONE ? kShadingSkipped : 0U) | (specializes ? myCloudsSkipped : 0U) |
		(specializes ? oceanSkipped : 0U));
	// and the fragments' pipelines alone without what their traced rays do at glass where the model has none, and without
	// the emissive surfaces as lights where none lights the scene (as the resolve's kernel, myResolveSkipped). each is
	// code a fragment's rays never reach then, and a copy or several of the BVHs' traversal with what shades its hit: the
	// forward kernels are the largest there are (KosmicKrisp inlines every call: 12 MB of Metal source each with the
	// default's groups skipped, minutes to compile cold), and most models have neither
	bool emitters = frame.emissiveLights && frame.model != nullptr && frame.model->HasBvh() && frame.model->GetEmitterCount() > 0;
	// (and without the traced paths' light samples at their lobes where no refraction goes on off a metal: see
	// SHADER_TYPES_LAYERS_PATH_SAMPLES; and without the reflections at every glass surface where they are off:
	// SHADER_TYPES_LAYERS_GLASS_REFLECTIONS)
	// (and without the debug views that trace rays from each pixel, where another may be shown: SHADER_TYPES_LAYERS_DEBUG_RAYS.
	// where none is, their code went with the others')
	const auto debugView = frame.pushConstants.debugView;
	bool otherDebugViews = (myShadingSkipped & SHADER_TYPES_LAYERS_DEBUG) == 0 && debugView != SHADER_TYPES_DEBUG_VIEW_GI_SURFACE_REFERENCE &&
						   debugView != SHADER_TYPES_DEBUG_VIEW_GI_PROBE_STATE;
	uint16_t fragmentSkipped =
		specializes ? static_cast<uint16_t>(
						  (glass ? 0U : SHADER_TYPES_LAYERS_GLASS) | (emitters ? 0U : SHADER_TYPES_LAYERS_EMITTERS) |
						  (otherDebugViews ? SHADER_TYPES_LAYERS_DEBUG_RAYS : 0U) |
						  (frame.refractionMetalBounceCount > 0 ? 0U : SHADER_TYPES_LAYERS_PATH_SAMPLES) |
						  (glass && !frame.glassReflections ? SHADER_TYPES_LAYERS_GLASS_REFLECTIONS : 0U) | myFragmentHitSkipped)
					: uint16_t{0};
	auto shadingSpecialization = [&](size_t material)
	{
		return static_cast<uint16_t>((frame.specialization ? (*frame.specialization)(material) : uint16_t{0}) | myShadingSkipped | fragmentSkipped);
	};
	for (auto phase : {MainPassPhase::kOpaque, MainPassPhase::kTransmissive})
		myDrawLists[std::to_underlying(phase)] = frame.model != nullptr
			? BuildDrawList(
				  *frame.model, phase, myTwoPhases, frame.transmissive,
				  frame.specialization ? std::optional<core::std_extra::function_ref<uint16_t(size_t)>>(shadingSpecialization) : std::nullopt)
			: DrawList{};
	// the first phase's opaque draws shade what the pre-pass drew (the blended ones depth test as before, and the
	// transmissive phase's draws aren't in the pre-pass: the opaque scene behind them must be drawn), and the
	// transmissive phase's what its own drew (the Transmissive Prepass pass)
	for (auto& list : myDrawLists)
		for (auto& item : list.items)
			if (item.variant.fragmentShader == std::to_underlying(MainFragmentShader::kMain))
				item.variant.depthTest = DepthTest::kEqual;
	// the shadows: planned for the frame, and written for the shader to read once the frame's previous use of its
	// buffers is done (the caller waited for it)
	ENSURE(frame.lights.size() <= SHADER_TYPES_LIGHT_COUNT); // see Scene::UpdateLights
	// (none where the model casts none, the ground plane alone or glass: nothing draws the atlas then, whose tiles no pass
	// has cleared either, and what the views' readers found there was whatever its memory held: the fog's shafts, dark in
	// the cascades' square about the view over the empty ground on Apple's gpus. nothing for the rays to find then either)
	myShadowDrawList = frame.shadows && frame.model != nullptr ? BuildShadowDrawList(*frame.model, frame.transmissive) : DrawList{};
	bool casters = !myShadowDrawList.Empty();
	myShadowPlan = casters ? shadows::Plan(frame.lights, frame.cameras, frame.sceneBounds) : shadows::ShadowPlan{};
	if (myShadowPlan.views.empty())
		myShadowDrawList = {};
	myShadowPlan.lightShadows.resize(SHADER_TYPES_LIGHT_COUNT, SHADER_TYPES_NO_SHADOW);
	ENSURE(myShadowPlan.views.size() <= SHADER_TYPES_SHADOW_VIEW_COUNT);
	{
		auto& views = myShadowViewBuffers[frame.frameIndex];
		auto memory = views.Map();
		std::ranges::copy(std::as_bytes(std::span(myShadowPlan.views)), memory.begin());
		if (!myShadowPlan.views.empty())
			views.Flush(0, myShadowPlan.views.size() * sizeof(ShadowData));
		views.Unmap();
		auto& lightShadows = myLightShadowBuffers[frame.frameIndex];
		memory = lightShadows.Map();
		std::ranges::copy(std::as_bytes(std::span(myShadowPlan.lightShadows)), memory.begin());
		lightShadows.Flush(0, myShadowPlan.lightShadows.size() * sizeof(uint32_t));
		lightShadows.Unmap();
	}
	// the traced shadows: the directional lights' (the brightest first), then the point and spot lights' the atlas has
	// views of (in a view), the brightest at the nearest eye first, up to SHADER_TYPES_SHADOW_TRACE_SLOT_COUNT, where the model
	// has BVHs to trace
	{
		ShadowTraceData trace{};
		std::ranges::fill(trace.lights, SHADER_TYPES_NO_SHADOW);
		bool hasBvh = frame.model != nullptr && frame.model->HasBvh();
		if (frame.tracedShadows && casters && hasBvh)
		{
			std::vector<glm::vec3> eyes;
			for (const auto& camera : frame.cameras)
				eyes.emplace_back(glm::inverse(camera.view)[3]);
			std::vector<std::pair<float, uint32_t>> candidates;
			for (uint32_t lightIt = 0; lightIt < frame.lights.size(); lightIt++)
			{
				const auto& light = frame.lights[lightIt];
				float luminance = (0.2126F * light.intensity[0]) + (0.7152F * light.intensity[1]) + (0.0722F * light.intensity[2]);
				if (luminance <= 0.0F)
					continue;
				if (light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
					candidates.emplace_back(std::numeric_limits<float>::max() / 2.0F + luminance, lightIt);
				else if (myShadowPlan.lightShadows[lightIt] != SHADER_TYPES_NO_SHADOW)
				{
					// by its light at the nearest eye
					glm::vec3 position(light.positionRange[0], light.positionRange[1], light.positionRange[2]);
					float nearest = std::numeric_limits<float>::max();
					for (const auto& eye : eyes)
						nearest = std::min(nearest, glm::dot(position - eye, position - eye));
					candidates.emplace_back(luminance / std::max(nearest, 1e-6F), lightIt);
				}
			}
			std::ranges::sort(candidates, std::greater{});
			for (size_t slot = 0; slot < std::min<size_t>(candidates.size(), SHADER_TYPES_SHADOW_TRACE_SLOT_COUNT); slot++)
				trace.lights[slot] = candidates[slot].second;
			trace.movingBvh = frame.model->HasMovingBvh() ? 1U : 0U;
			trace.mapped = frame.tracedShadowsEverywhere ? 0U : 1U;
			// a thousandth of their size more each way, against rounding
			auto pad = glm::vec3(1e-3F * glm::length(frame.casterBounds.Size()));
			auto casterMin = frame.casterBounds.GetMin() - pad;
			auto casterMax = frame.casterBounds.GetMax() + pad;
			std::copy_n(glm::value_ptr(casterMin), 3, trace.casterMin);
			std::copy_n(glm::value_ptr(casterMax), 3, trace.casterMax);
		}
		myShadowsTraced = trace.lights[0] != SHADER_TYPES_NO_SHADOW;
		auto& buffer = myShadowTraceBuffers[frame.frameIndex];
		auto memory = buffer.Map();
		std::memcpy(memory.data(), &trace, sizeof(trace));
		buffer.Flush(0, sizeof(trace));
		buffer.Unmap();
		for (auto pass : {myShadowTraceClearPass, myShadowClassifyPass, myShadowTracePass, myShadowDenoiseXPass, myShadowDenoiseYPass})
			myGraph.SetEnabled(pass, myShadowsTraced);
	}
	// the aerial perspective (see AerialPerspectiveData): the light the air is lit by at the top of the atmosphere (the
	// sky's sun, or the moon at night), as the sky is lit, the planet's surface at the scene's lowest point, and the light
	// shafts where that light has shadow views
	{
		myGraph.SetEnabled(myAerialPerspectivePass, frame.aerialPerspective);
		InternalFitVolumes(pipeline, std::min<uint32_t>(static_cast<uint32_t>(frame.viewports.size()), SHADER_TYPES_SPLIT_VIEW_COUNT));
		AerialPerspectiveData data{};
		glm::vec3 airLight(frame.airLight);
		auto sun = glm::length(airLight) > 0.0F ? glm::normalize(airLight) : glm::vec3(0.0F, 1.0F, 0.0F);
		std::copy_n(glm::value_ptr(sun), 3, data.sun);
		// (the sky's sun's or moon's illuminance by the environment's intensity; a directional light's own, its colour's, in
		// airColor, the intensity in it already: see FrameInputs::airLight)
		data.sun[3] = frame.skyLighting ? frame.airLight.w * frame.pushConstants.environmentIntensity : 1.0F;
		std::copy_n(glm::value_ptr(glm::vec4(frame.skyLighting ? glm::vec3(1.0F) : frame.airLightColor, 0.0F)), 4, data.airColor);
		data.skyAir = frame.skyAir ? 1U : 0U;
		data.skyLighting = frame.skyLighting ? 1U : 0U;
		data.airLight = frame.airLightIndex && *frame.airLightIndex < frame.lights.size() ? *frame.airLightIndex : SHADER_TYPES_NO_SHADOW;
		data.metersPerUnit = frame.metersPerUnit > 0.0F ? frame.metersPerUnit : 1.0F;
		data.groundHeight = frame.sceneBounds.GetMin().y;
		data.enabled = frame.aerialPerspective ? 1U : 0U;
		data.shaftLight = frame.shaftLight && *frame.shaftLight < frame.lights.size() && frame.shadows ? *frame.shaftLight : SHADER_TYPES_NO_SHADOW;
		data.viewCount = std::min<uint32_t>(static_cast<uint32_t>(frame.viewports.size()), SHADER_TYPES_SPLIT_VIEW_COUNT);
		std::ranges::copy(renderer::FogData(frame), data.fog);
		// (what it changes of the environment's irradiance, where it is, the lookups taking it once it was made last frame:
		// see FogIrradianceAt)
		bool fogIrradiance = data.enabled != 0 && data.fog[0] > 0.0F;
		data.fogIrradiance = fogIrradiance && myFogIrradianceMade ? 1U : 0U;
		myGraph.SetEnabled(myFogIrradiancePass, fogIrradiance);
		myFogIrradianceMade = fogIrradiance;
		glm::vec3 albedo = glm::clamp(frame.fogAlbedo, glm::vec3(0.0F), glm::vec3(1.0F));
		float anisotropy = std::clamp(frame.fogAnisotropy, 0.0F, environment::kFogMostAnisotropy);
		std::copy_n(glm::value_ptr(glm::vec4(albedo, anisotropy)), 4, data.fogScattering);
		data.fogForwardShare = environment::FogForwardShare(anisotropy);
		// the history over frames: the last frame's where the pass ran then
		data.frame = static_cast<uint32_t>(myFrameCount - mySequenceStart);
		data.history = myAerialPerspectiveHistoryValid ? 1U : 0U;
		data.historySlot = static_cast<uint32_t>(myFrameCount & 1);
		data.historyBlend = renderer::kAerialPerspectiveHistoryBlend;
		myAerialPerspectiveHistoryValid = frame.aerialPerspective;
		// the sky's views from the eyes (see ComputeSkyEyeView): made again where an eye's altitude moved by more than a
		// hundredth of it (or a meter), or the sun or the air changed; sampled where the sky is the environment
		data.skyEyeView = frame.sky ? 1U : 0U;
		data.skyEyeViewRedraw = 0;
		bool skyChanged = frame.skySun != mySkyEyeViewSun || frame.skyAerosols != mySkyEyeViewAerosols;
		for (uint32_t viewIt = 0; viewIt < data.viewCount && viewIt < frame.cameras.size(); viewIt++)
		{
			float eyeY = glm::inverse(frame.cameras[viewIt].view)[3].y;
			float altitude = SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE + (std::max(eyeY - data.groundHeight, 0.0F) * data.metersPerUnit * 1e-3F);
			if (frame.sky && (skyChanged || std::abs(altitude - mySkyEyeViewAltitudes[viewIt]) > std::max(0.01F * altitude, 1e-3F)))
			{
				data.skyEyeViewRedraw |= 1U << viewIt;
				mySkyEyeViewAltitudes[viewIt] = altitude;
			}
		}
		if (frame.sky)
		{
			mySkyEyeViewSun = frame.skySun;
			mySkyEyeViewAerosols = frame.skyAerosols;
		}
		myGraph.SetEnabled(mySkyEyeViewPass, data.skyEyeViewRedraw != 0);
		// as far along each view as the scene goes, as the cascades reach (see shadows::Plan): nowhere without one (an empty
		// or flat box: no model, whose bounds are then a point at the origin, which took the scene as far as the origin was
		// ahead, nothing the other way, the fog's banks there with it, see fogReach)
		const auto& sceneMin = frame.sceneBounds.GetMin();
		const auto& sceneMax = frame.sceneBounds.GetMax();
		bool scene = glm::all(glm::lessThanEqual(sceneMin, sceneMax)) && glm::any(glm::lessThan(sceneMin, sceneMax));
		for (size_t viewIt = 0; viewIt < std::min<size_t>(frame.cameras.size(), SHADER_TYPES_SPLIT_VIEW_COUNT); viewIt++)
		{
			const auto& camera = frame.cameras[viewIt];
			float depth = 0.0F;
			for (uint32_t cornerIt = 0; scene && cornerIt < 8; cornerIt++)
			{
				glm::vec3 corner(
					(cornerIt & 1U) != 0 ? frame.sceneBounds.GetMax().x : frame.sceneBounds.GetMin().x,
					(cornerIt & 2U) != 0 ? frame.sceneBounds.GetMax().y : frame.sceneBounds.GetMin().y,
					(cornerIt & 4U) != 0 ? frame.sceneBounds.GetMax().z : frame.sceneBounds.GetMin().z);
				depth = std::max(depth, -(camera.view * glm::vec4(corner, 1.0F)).z);
			}
			data.sceneDepths[viewIt] = camera.farPlane > 0.0F ? std::min(depth, camera.farPlane) : depth;
		}
		// the fog's banks (see AerialPerspectiveData::fogBanks): their extinction within a bank (per km), scale height (km),
		// coverage and size (m), and where the wind has taken them
		bool banks = data.fog[2] > 0.0F;
		std::copy_n(
			glm::value_ptr(
				banks ? glm::vec4(3.912F / frame.fogBankVisibility, frame.fogBankHeight * 1e-3F, std::clamp(frame.fogBankCoverage, 0.0F, 1.0F), std::max(frame.fogBankSize, 1e-3F))
					  : glm::vec4(0.0F, 1.0F, 0.0F, 1.0F)),
			4,
			data.fogBanks);
		// (and their floor's altitude over the planet's surface, the scene's lowest point: km)
		float floor = std::max(frame.sceneFloor - data.groundHeight, 0.0F) * data.metersPerUnit * 1e-3F;
		std::copy_n(glm::value_ptr(glm::vec4(frame.fogBankDrift, floor)), 4, data.fogBankPlace);
		// the clouds (see AerialPerspectiveData::clouds): where they are on and the physical sky lights the scene (their
		// air is the aerial perspective's)
		bool clouds = renderer::Clouds(frame);
		std::copy_n(
			glm::value_ptr(
				clouds ? glm::vec4(std::min(frame.cloudCoverage, 1.0F), frame.cloudBase, frame.cloudThickness, 3.912F / (frame.cloudVisibility * 1e-3F))
					   : glm::vec4(0.0F)),
			4,
			data.clouds);
		// (their shape, within what the kernels divide by)
		std::copy_n(
			glm::value_ptr(glm::vec4(
				std::clamp(frame.cloudShape.x, 0.0F, 1.0F),
				std::max(frame.cloudShape.y, 1e-2F),
				std::max(frame.cloudShape.z, 1e-2F),
				std::clamp(frame.cloudShape.w, 0.0F, 1.0F))),
			4,
			data.cloudShape);
		std::copy_n(
			glm::value_ptr(glm::vec4(
				std::clamp(frame.cloudDetail.x, 0.0F, 1.0F),
				std::max(frame.cloudDetail.y, 1e-2F),
				std::clamp(frame.cloudDetail.z, 0.0F, 1.0F),
				std::clamp(frame.cloudDetail.w, 1e-3F, 1.0F))),
			4,
			data.cloudDetail);
		// (and how finely they are marched)
		const auto& quality = environment::kCloudQualities[std::min<size_t>(frame.cloudQuality, environment::kCloudQualities.size() - 1)];
		std::copy_n(
			glm::value_ptr(glm::vec4(quality.stepRate, quality.nearStep, static_cast<float>(quality.stepCount), static_cast<float>(quality.litStepCount))),
			4,
			data.cloudQuality);
		// (their noises and weather made the first frame they are on, and again where the heaps' irregularity, which the
		// weather is made with, has changed: see ComputeCloudNoise)
		bool cloudNoise = clouds && (!myCloudNoiseMade || data.cloudShape[3] != myCloudNoiseIrregularity);
		myGraph.SetEnabled(myCloudNoisePass, cloudNoise);
		if (cloudNoise)
		{
			myCloudNoiseMade = true;
			myCloudNoiseIrregularity = data.cloudShape[3];
		}
		// (or their path traced reference in those passes' place, while its view shows: see ComputeCloudReference)
		bool cloudReference = clouds && frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE;
		myGraph.SetEnabled(myCloudsPass, clouds && !cloudReference);
		myGraph.SetEnabled(myCloudsResolvePass, clouds && !cloudReference);
		myGraph.SetEnabled(myCloudReferencePass, cloudReference);
		// (the gpu's air at world's probes, SPEEDO_AIR_DUMP's: where the clouds' images are made, or the clouds are off and
		// it reads none)
		bool airProbes = !myAirDumpPath.empty() && (myCloudNoiseMade || !clouds);
		myGraph.SetEnabled(myAirProbesPass, airProbes);
		if (airProbes)
			myAirDumpFrameIndex = frame.frameIndex;
		// (their image's history where the passes ran last frame, the graph kept it, and their settings are as they were
		// then: a still view's pixels keep theirs as it is (see ComputeCloudsResolve), so a change starts the image over)
		std::array<float, 16> cloudSettings{};
		std::copy_n(data.clouds, 4, cloudSettings.data());
		std::copy_n(data.cloudShape, 4, cloudSettings.data() + 4);
		std::copy_n(data.cloudDetail, 4, cloudSettings.data() + 8);
		std::copy_n(data.cloudQuality, 4, cloudSettings.data() + 12);
		// (and none the frame the reference's view comes or goes: neither image is the other's history)
		bool cloudHistory = clouds && myCloudHistoryValid && cloudSettings == myCloudSettings && cloudReference == myCloudReferenceOn &&
			myGraph.IsPersistentValid(myClouds[(myFrameCount & 1) ^ 1]);
		// (with how far their billows have risen through them as their place's height, which the weather doesn't read: the
		// noises' lookups take it with the drift)
		glm::dvec3 cloudPlace(frame.cloudDrift.x, frame.cloudRise, frame.cloudDrift.z);
		std::copy_n(glm::value_ptr(glm::vec4(glm::vec3(cloudPlace), cloudHistory ? 1.0F : 0.0F)), 4, data.cloudPlace);
		myCloudReferenceFrameCount = cloudReference && cloudHistory ? myCloudReferenceFrameCount + 1 : 0;
		myCloudReferenceOn = cloudReference;
		data.cloudReferenceFrameCount = myCloudReferenceFrameCount;
		// how far the wind has taken them since the last frame (km), and whether what keeps them over frames follows it
		// (AerialPerspectiveData::cloudMotion): where it turns them about the eye by kCloudFollowAngle or more a frame at
		// their base overhead, half a pixel or so (a time lapse's drift, or a storm's); slower, their image holds them
		// as still (see ComputeCloudsResolve)
		constexpr double kCloudFollowAngle = 5e-4;
		glm::dvec3 cloudMotion = clouds && myCloudDriftLast ? frame.cloudDrift - *myCloudDriftLast : glm::dvec3(0.0);
		myCloudDriftLast = frame.cloudDrift;
		// (their pace by the frames' usual drift, a running mean of a frame's: the frames' lengths vary, a stall's many
		// times, and what goes by the pace, the histories' lengths and which way the images are kept, mustn't change
		// with one frame's; started where they stood still, and the following held until the pace falls a fifth under
		// what starts it)
		float speed = static_cast<float>(glm::length(cloudMotion));
		myCloudSpeed = myCloudSpeed > 0.0F && speed > 0.0F ? myCloudSpeed + ((speed - myCloudSpeed) / 8.0F) : speed;
		myCloudFollow = static_cast<double>(myCloudSpeed) >= kCloudFollowAngle * (myCloudFollow ? 0.8 : 1.0) * static_cast<double>(data.clouds[1]);
		std::copy_n(glm::value_ptr(glm::vec4(glm::vec3(cloudMotion), myCloudFollow ? 1.0F : 0.0F)), 4, data.cloudMotion);
		// their shadow (see ComputeCloudShadow), a map in the clouds' frame, carried with them: its texels hold the
		// clouds' places, so the wind changes none of them. the first view's eye moves through it (its own moving, and
		// the wind's against it), and the texels that enter a level at its seam are made the frame they do, a band either
		// side of it (ComputeCloudShadowSeam: as many texels as the eye went, of the finest level). the map is whole
		// where it was made last frame for these settings, the light hasn't jumped since (a turn of
		// kCloudShadowTurnDegrees: less, the frames' shares follow it) and the eye went less than half the finest level;
		// else all of it is made this frame
		{
			constexpr float kCloudShadowTurnDegrees = 2.0F;
			bool cloudShadow = clouds && frame.cloudShadows;
			glm::vec3 light = glm::make_vec3(data.sun);
			double km = static_cast<double>(data.metersPerUnit) * 1e-3;
			glm::dvec3 eyeWorld = frame.cameras.empty() ? glm::dvec3(0.0) : glm::dvec3(glm::inverse(frame.cameras[0].view)[3]) * km;
			// (its place in the map: where the light's ray from it leaves the layer's base, as CloudShadowAt takes a
			// point's; the levels are about that, so that the ground about the eye is in the finest whatever the light's
			// height. about the eye itself, a low sun's shadows on the scene were a coarse level's, kilometres from its
			// middle)
			glm::dvec3 along = glm::normalize(glm::dvec3(light.x, std::max(light.y, 0.08F), light.z)); // (CloudShadowDirection)
			double altitude = SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE + (std::max(eyeWorld.y / km - static_cast<double>(data.groundHeight), 0.0) * km);
			double under = std::max(static_cast<double>(data.clouds[1]) - altitude, 0.0);
			glm::dvec2 eye = glm::dvec2(eyeWorld.x, eyeWorld.z) + (glm::dvec2(along.x, along.z) * (under / along.y)) -
							 glm::dvec2(frame.cloudDrift.x, frame.cloudDrift.z);
			glm::dvec2 scroll = eye - myCloudShadowEye;
			double finest = SHADER_TYPES_CLOUD_WEATHER_TILE / core::Pow(SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE, static_cast<double>(SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT - 1));
			double went = std::max(std::abs(scroll.x), std::abs(scroll.y)) / (finest / SHADER_TYPES_CLOUD_SHADOW_SIZE);
			bool whole = cloudShadow && myCloudShadowWhole && cloudSettings == myCloudSettings &&
						 glm::dot(light, myCloudShadowLight) >= core::Cos(glm::radians(kCloudShadowTurnDegrees)) && went < SHADER_TYPES_CLOUD_SHADOW_SIZE / 2 - 2;
			myCloudShadowBand = whole && went > 0.0 ? static_cast<uint32_t>(std::ceil(went)) + 1 : 0;
			std::copy_n(
				glm::value_ptr(glm::vec4(cloudShadow ? 1.0F : 0.0F, whole ? 1.0F : 0.0F, static_cast<float>(myCloudShadowBand), myCloudSpeed)), 4, data.cloudShadow);
			// (and in the air and the fog with Light Shafts, whatever the scene's shadow views: CloudShaftAt)
			data.cloudShafts = cloudShadow && frame.shaftLight ? 1U : 0U;
			// (the clouds' frame's place in the world's, wrapped by the weather's tile, which every level's extent divides:
			// the same texels, in numbers a float holds to the millimetre however far the wind has gone)
			double tile = SHADER_TYPES_CLOUD_WEATHER_TILE;
			glm::dvec2 place(frame.cloudDrift.x - (std::floor(frame.cloudDrift.x / tile) * tile), frame.cloudDrift.z - (std::floor(frame.cloudDrift.z / tile) * tile));
			std::copy_n(glm::value_ptr(glm::vec4(glm::vec2(place), glm::vec2(scroll))), 4, data.cloudShadowPlace);
			// (the levels' middle in the clouds' frame as the shaders have it, the world's less the wrapped place)
			glm::dvec2 middle = eye + glm::dvec2(frame.cloudDrift.x, frame.cloudDrift.z) - place;
			std::copy_n(glm::value_ptr(glm::vec4(glm::vec2(middle), 0.0F, 0.0F)), 4, data.cloudShadowMiddle);
			// and their volume about the eye (see ComputeCloudVolume), in the same frame, about the eye's own place in it.
			// what it holds is the clouds' as they stand in their frame, which the wind carries: made again only where
			// that changes (their settings, their weather made again, their billows risen kCloudVolumeRiseTexels of its
			// finest texel since: the light's lookups no farther behind the shapes than that) or the eye goes into another
			// texel of its finest level (the eye's place it was made about is the lookups')
			constexpr double kCloudVolumeRiseTexels = 0.25;
			glm::dvec2 volumeMiddle = glm::dvec2(eyeWorld.x, eyeWorld.z) - place;
			glm::dvec2 volumeTexel = glm::floor(volumeMiddle / SHADER_TYPES_CLOUD_VOLUME_TEXEL);
			bool volume = clouds && !(myCloudVolumeMade && !cloudNoise && cloudSettings == myCloudVolumeSettings && volumeTexel == myCloudVolumeTexel &&
									  std::abs(frame.cloudRise - myCloudVolumeRise) < kCloudVolumeRiseTexels * SHADER_TYPES_CLOUD_VOLUME_TEXEL);
			myGraph.SetEnabled(myCloudVolumePass, volume);
			if (volume)
			{
				myCloudVolumeMade = true;
				myCloudVolumeSettings = cloudSettings;
				myCloudVolumeTexel = volumeTexel;
				myCloudVolumeMiddle = volumeMiddle;
				myCloudVolumeRise = frame.cloudRise;
			}
			std::copy_n(glm::value_ptr(glm::vec4(glm::vec2(myCloudVolumeMiddle), 0.0F, 0.0F)), 4, data.cloudVolume);
			// the turns: each level takes its own, as often as what it holds changes by its own texels (each level's 3 times
			// the one before's), which the billows' rise changes and the light's turning (by how far it moves the light's
			// way through the layer at its top); the wind changes none of it, the map being in the clouds' frame. a round
			// of turns (a texel of each block each) every kCloudShadowRoundTexels of that change, at most a turn a frame,
			// and after the change a round more, by which every texel holds what a turn would make again (the kernel's
			// steps are the texel's own): then the level rests, as all of them do while the clouds and the light stand
			// still (the scene's time, SPEEDO_TIME_SPEED: by default). made as often as the finest, the coarser levels
			// were made the same again many times over (Cloud Shadow 0.14 -> 0.02 ms a frame in ThousandsOfLights with
			// the time running). the finest turns every frame there is wind besides, its kernel counting the shadow's
			// change about the eye then (myCloudShadowRate: the rise's is slower, and not counted). a frame not the one
			// after the last counted is a change of every level; the map made whole owes nothing. the seams' texels are
			// made as before where the eye moves, and the pass is left out of a frame with neither
			static_assert(SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT <= 4, "AerialPerspectiveData::cloudShadowTurns holds 4 levels");
			constexpr uint32_t kTurnFrameCount = SHADER_TYPES_CLOUD_SHADOW_TURN * SHADER_TYPES_CLOUD_SHADOW_TURN;
			constexpr double kCloudShadowRoundTexels = 0.5;
			glm::dvec2 slant = glm::dvec2(along.x, along.z) / along.y;
			bool consecutive = data.frame == myCloudShadowTurnFrame + 1;
			double moved = std::abs(frame.cloudRise - myCloudShadowRise) + (static_cast<double>(data.clouds[2]) * glm::length(slant - myCloudShadowSlant));
			myCloudShadowTurnCount = 0;
			myCloudShadowTurnLevels.fill(~0U);
			for (uint32_t level = 0; level < SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT; level++)
			{
				if (!cloudShadow || !whole)
				{
					myCloudShadowChanges[level] = 0.0;
					myCloudShadowOwed[level] = 0;
					continue;
				}
				double texel = finest * core::Pow(SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE, static_cast<double>(level)) / SHADER_TYPES_CLOUD_SHADOW_SIZE;
				myCloudShadowChanges[level] += moved / texel;
				if (moved > 0.0 || !consecutive)
					myCloudShadowOwed[level] = kTurnFrameCount;
				bool turn = (level == 0 && myCloudSpeed > 0.0F) || myCloudShadowChanges[level] >= kCloudShadowRoundTexels / kTurnFrameCount ||
							(moved <= 0.0 && consecutive && myCloudShadowOwed[level] > 0);
				if (!turn)
					continue;
				myCloudShadowChanges[level] = 0.0;
				myCloudShadowOwed[level] = myCloudShadowOwed[level] > 0 ? myCloudShadowOwed[level] - 1 : 0;
				myCloudShadowTurnLevels[myCloudShadowTurnCount++] = level | (myCloudShadowTurnNumbers[level]++ << 8U);
			}
			std::copy_n(myCloudShadowTurnLevels.data(), 4, data.cloudShadowTurns);
			myCloudShadowTurnFrame = data.frame;
			myCloudShadowSlant = slant;
			myCloudShadowRise = frame.cloudRise;
			myGraph.SetEnabled(myCloudShadowPass, cloudShadow && (!whole || myCloudShadowTurnCount > 0 || myCloudShadowBand != 0));
			// (the wind changes the shadow on the scene as fast as it goes: none without either)
			if (!cloudShadow || myCloudSpeed <= 0.0F)
				myCloudShadowRate = 0.0F;
			myCloudShadowAll = !whole;
			myCloudShadowWhole = cloudShadow;
			myCloudShadowLight = light;
			myCloudShadowEye = eye;
		}
		// and in the environment (see ComputeCloudEnvironment): the lookups take their map once it was made, last frame or
		// before, and the graph kept it; else all of it is made this frame, for the next. a texel of each block of
		// SHADER_TYPES_CLOUD_ENVIRONMENT_TURN each way a frame, of smaller blocks where the wind carries the clouds
		// across more than kCloudEnvironmentStaleTexels of its texels (overhead, at their base) in a turn of them: every
		// texel a frame in a time lapse, whose map was else a patchwork of the last 16 frames' skies
		{
			constexpr double kCloudEnvironmentStaleTexels = 2.0;
			bool made = clouds && myCloudEnvironmentMade && myGraph.IsPersistentValid(myCloudEnvironment);
			double frames = myCloudSpeed > 0.0F ? kCloudEnvironmentStaleTexels * (2.5 / SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE) * static_cast<double>(data.clouds[1]) /
													  static_cast<double>(myCloudSpeed)
												: 1e9;
			myCloudEnvironmentSide = SHADER_TYPES_CLOUD_ENVIRONMENT_TURN;
			while (myCloudEnvironmentSide > 1 && (!made || frames < static_cast<double>(myCloudEnvironmentSide * myCloudEnvironmentSide)))
				myCloudEnvironmentSide /= 2;
			std::copy_n(glm::value_ptr(glm::vec4(made ? 1.0F : 0.0F, static_cast<float>(myCloudEnvironmentSide), 0.0F, 0.0F)), 4, data.cloudEnvironment);
			// the map rests, with its mips and its irradiance, once every texel is made from what it would be made from
			// again, while the clouds stand still: a texel is its direction's ray from the eye with steps of its own, the
			// same every time, through the clouds as set and placed, lit by the frame's sky. what it is made from: the
			// frame's data here (its frame numbers aside), the first view's eye, the environment's intensity and what the
			// scene wrote of the environment (FrameInputs::environmentVersion); the sky's view from the eye not made
			// again this frame. every texel is made from it when all were in one frame, or a round of turns has gone by
			// in frames one after another since any of it changed (the frame it changes not counted: the version is
			// the scene's count, taken when the frame's inputs were, not when its commands ran)
			constexpr uint32_t kTurnFrameCount = SHADER_TYPES_CLOUD_ENVIRONMENT_TURN * SHADER_TYPES_CLOUD_ENVIRONMENT_TURN;
			AerialPerspectiveData inputs = data;
			inputs.frame = 0;
			inputs.historySlot = 0;
			glm::vec3 eye = frame.cameras.empty() ? glm::vec3(0.0F) : glm::vec3(glm::inverse(frame.cameras[0].view)[3]);
			bool same = made && data.skyEyeViewRedraw == 0 && std::memcmp(&inputs, &myCloudEnvironmentData, sizeof(inputs)) == 0 && eye == myCloudEnvironmentEye &&
						frame.pushConstants.environmentIntensity == myCloudEnvironmentIntensity && frame.environmentVersion == myCloudEnvironmentVersion &&
						data.frame == myCloudEnvironmentTurnFrame + 1;
			bool rests = same && myCloudSpeed <= 0.0F && myCloudEnvironmentSameFrameCount >= kTurnFrameCount;
			if (!clouds)
				myCloudEnvironmentSameFrameCount = 0;
			else if (myCloudEnvironmentSide == 1 && data.skyEyeViewRedraw == 0)
				myCloudEnvironmentSameFrameCount = kTurnFrameCount;
			else if (!rests)
				myCloudEnvironmentSameFrameCount = same && myCloudEnvironmentSide == SHADER_TYPES_CLOUD_ENVIRONMENT_TURN ? std::min(myCloudEnvironmentSameFrameCount + 1, kTurnFrameCount) : 0;
			myCloudEnvironmentData = inputs;
			myCloudEnvironmentEye = eye;
			myCloudEnvironmentIntensity = frame.pushConstants.environmentIntensity;
			myCloudEnvironmentVersion = frame.environmentVersion;
			myCloudEnvironmentTurnFrame = data.frame;
			for (auto pass : {myCloudEnvironmentPass, myCloudEnvironmentMipsPass, myCloudIrradiancePass})
				myGraph.SetEnabled(pass, clouds && !rests);
			myCloudEnvironmentMade = clouds;
		}
		myCloudSettings = cloudSettings;
		myCloudHistoryValid = clouds;
		// the fog's near volume (see ComputeFogScattering): where the fog is on and as thick as kFogVolumeVisibility or
		// thicker, or has banks, or a view's eye may be under the sea (under its mean level, or over it by less than the
		// waves reach: the water takes the fog's place in the volume where the eye is under the waves, see
		// OceanWaterInVolume), to each view's reach (meters), the last frame's cells kept where the passes ran then: the
		// scene's, or its farthest over the ocean, which goes on past the scene to the horizon every way; for an eye that
		// may be under the sea, the water's (ten of its longest way to be absorbed, past which its light along the way is
		// its endless way's, see OceanWaterAlong)
		std::array<bool, 4> mayBeUnder{};
		if (frame.aerialPerspective && frame.ocean)
		{
			float metersPerUnit = frame.metersPerUnit > 0.0F ? frame.metersPerUnit : 1.0F;
			float seaLevel = frame.sceneFloor + (frame.oceanSeaLevel / metersPerUnit);
			float waves = myOceanData.seaHeight; // (the last frame's: SetWaves makes this frame's below)
			for (size_t viewIt = 0; viewIt < std::min<size_t>(frame.cameras.size(), mayBeUnder.size()); viewIt++)
				mayBeUnder[viewIt] = (glm::inverse(frame.cameras[viewIt].view)[3].y - seaLevel) * metersPerUnit < waves;
		}
		bool fogVolume = frame.aerialPerspective && (data.fog[0] >= 3.912F / renderer::kFogVolumeVisibility || banks || std::ranges::contains(mayBeUnder, true));
		auto waterReach = std::min(static_cast<float>(ocean::DiffuseDepthScale(frame.oceanWater)), static_cast<float>(SHADER_TYPES_FOG_VOLUME_FAR));
		data.fogVolume = fogVolume ? 1U : 0U;
		// (its cells: the quality's, the first of the images' each way; the last frame's of another size aren't its history)
		const auto& fogQuality = environment::kFogQualities[std::min<size_t>(frame.fogQuality, environment::kFogQualities.size() - 1)];
		std::array<uint32_t, 3> fogVolumeSize{
			std::min<uint32_t>(fogQuality.width, SHADER_TYPES_FOG_VOLUME_WIDTH), std::min<uint32_t>(fogQuality.height, SHADER_TYPES_FOG_VOLUME_HEIGHT),
			std::clamp<uint32_t>(fogQuality.sliceCount, 2, SHADER_TYPES_FOG_VOLUME_SLICE_COUNT)};
		myFogHistoryValid = myFogHistoryValid && fogVolumeSize == myFogVolumeSize;
		myFogVolumeSize = fogVolumeSize;
		std::copy_n(fogVolumeSize.data(), 3, data.fogVolumeSize);
		data.fogHistory = myFogHistoryValid && fogVolume ? 1U : 0U;
		data.fogHistoryBlend = renderer::kFogHistoryBlend;
		for (uint32_t viewIt = 0; viewIt < 4; viewIt++)
		{
			float reach = 0.0F;
			if (fogVolume && viewIt < data.viewCount)
			{
				if (mayBeUnder[viewIt])
					reach = waterReach;
				else
					reach = frame.ocean ? static_cast<float>(SHADER_TYPES_FOG_VOLUME_FAR)
										: std::min(data.sceneDepths[viewIt] * data.metersPerUnit, static_cast<float>(SHADER_TYPES_FOG_VOLUME_FAR));
			}
			data.fogReach[viewIt] = reach;
			data.fogPreviousReach[viewIt] = myFogReaches[viewIt];
			myFogReaches[viewIt] = reach;
		}
		myFogHistoryValid = fogVolume;
		myGraph.SetEnabled(myFogCullPass, fogVolume);
		myGraph.SetEnabled(myFogScatteringPass, fogVolume);
		myGraph.SetEnabled(myFogIntegratePass, fogVolume);
		auto& buffer = myAerialPerspectiveDataBuffers[frame.frameIndex];
		auto memory = buffer.Map();
		std::memcpy(memory.data(), &data, sizeof(data));
		buffer.Flush(0, sizeof(data));
		buffer.Unmap();
	}
	// the ocean's waves (see OceanData), where the scene stands on the ocean: their spectrum made again where its settings
	// changed, and the frame's at its time, into the images of its parity (the last frame's kept for its motion); and its
	// surface, at the model's floor, its levels by the views' eyes' heights over it (the frame's OceanData uploaded once its
	// spray's record is known, with the draws')
	{
		auto& data = myOceanData;
		data = OceanData{};
		bool simulated = frame.ocean;
		myOceanLevelCount = 0;
		mySeabedOn = false;
		myOceanFoamCascadeCount = 0;
		myOceanWhitecapCut = SHADER_TYPES_OCEAN_CASCADE_COUNT;
		data.present = simulated ? 1U : 0U;
		data.light = SHADER_TYPES_NO_SHADOW;
		if (simulated)
		{
			ocean::SetWaves(data, frame.oceanWaves);
			myOceanFoamCascadeCount = ocean::FoamCascadeCount(data);
			myOceanWhitecapCut = ocean::WhitecapCut(data);
			ocean::SetTime(data, frame.oceanTime, frame.oceanTimeStep);
			myOceanParity ^= 1U;
			data.parity = myOceanParity;
			data.history = myOceanHistory ? 1U : 0U;
			data.whitecapThreshold = frame.oceanWhitecapThreshold;
			std::ranges::copy(frame.oceanFoamLives, data.foamLives);
			std::ranges::copy(frame.oceanBreakingSpeeds, data.breakingSpeeds);
			data.shorterDivergence = frame.oceanShorterDivergence;
			data.slopeVariance = frame.oceanSlopeVariance;
			float metersPerUnit = frame.metersPerUnit > 0.0F ? frame.metersPerUnit : 1.0F;
			float seaLevel = frame.sceneFloor + (frame.oceanSeaLevel / metersPerUnit);
			std::array<float, SHADER_TYPES_SPLIT_VIEW_COUNT> heights{};
			size_t viewCount = std::min(frame.cameras.size(), heights.size());
			for (size_t viewIt = 0; viewIt < viewCount; viewIt++)
				heights[viewIt] = (glm::inverse(frame.cameras[viewIt].view)[3].y - seaLevel) * metersPerUnit;
			myOceanLevelCount = ocean::SetSurface(data, seaLevel, std::span(heights).first(viewCount), frame.oceanWater);
			myOceanMaterialSlot = frame.oceanMaterialSlot;
			float seabedDepth = data.waves.windSpectrum[3];
			mySeabedOn = myOceanLevelCount > 0 && seabedDepth > 0.0F;
			// (its Ocean Light volume, for the air's light where that is a directional light over the horizon)
			if (frame.airLightIndex && *frame.airLightIndex < frame.lights.size() && viewCount > 0)
			{
				const auto& light = frame.lights[*frame.airLightIndex];
				auto toLight = -glm::normalize(glm::vec3(light.direction[0], light.direction[1], light.direction[2]));
				if (light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL && toLight.y > ocean::kLightLeastHeight)
				{
					glm::vec3 eye(glm::inverse(frame.cameras[0].view)[3]);
					// (the seabed's depth where there is one, else how deep the water is over the model's lowest point:
					// under its water line, or under the plane's place at its lowest point, as much as the sea is raised;
					// with no model, as much as it is raised)
					float floorDepth = frame.oceanSeaLevel;
					if (mySeabedOn)
						floorDepth = seabedDepth;
					else if (frame.model != nullptr)
						floorDepth = std::max(seaLevel - frame.sceneBounds.GetMin().y, 0.0F) * metersPerUnit;
					// (as deep under the surface as what it lights can be: that floor, under a crest as high as the waves
					// reach; the volume's slices past it hold nothing anyone reads where no eye is under the waves, see
					// ComputeOceanLightTest)
					data.lightReach[0] = floorDepth + data.seaHeight;
					// (and how high its top is over the sea: the model's, none without one: negative)
					float ceilingHeight = -1.0F;
					if (frame.model != nullptr)
						ceilingHeight = std::max(frame.sceneBounds.GetMax().y - seaLevel, 0.0F) * metersPerUnit;
					const auto& quality = ocean::kLightQualities[myOceanLightQuality];
					ocean::SetLight(
						data,
						quality,
						{.index = *frame.airLightIndex, .toLight = {toLight.x, toLight.y, toLight.z}, .radius = light.size},
						{eye.x * metersPerUnit, eye.z * metersPerUnit},
						(seaLevel - eye.y) * metersPerUnit,
						floorDepth,
						ceilingHeight,
						frame.oceanWater);
					// (its beams' ways traced through the model where it has the structures, within its bounds, and its quality has
					// the rays)
					if (quality.rays && frame.model != nullptr && frame.model->HasBvh())
					{
						auto pad = glm::vec3(1e-3F * glm::length(frame.casterBounds.Size()));
						auto casterMin = frame.casterBounds.GetMin() - pad;
						auto casterMax = frame.casterBounds.GetMax() + pad;
						std::copy_n(glm::value_ptr(casterMin), 3, data.lightCasterMin);
						std::copy_n(glm::value_ptr(casterMax), 3, data.lightCasterMax);
						data.lightCasterMin[3] = 1.0F;
						data.lightCasterMax[3] = frame.model->HasMovingBvh() ? 1.0F : 0.0F;
					}
				}
			}
		}
		myOceanLightOn = data.light != SHADER_TYPES_NO_SHADOW;
		data.lightSideCount = myOceanLightSideCount;
		// (its levels as the last frame made them, which its image's means were at: none where it made none, the image
		// was made again since, or the sequences restarted, see RestartSequences)
		bool kept = myGraph.IsPersistentValid(myOceanLightImage) && myOceanHistory;
		for (size_t levelIt = 0; levelIt < myOceanLightLevelsBefore.size(); levelIt++)
		{
			if (kept)
				std::ranges::copy(myOceanLightLevelsBefore[levelIt], data.lightLevelsBefore[levelIt]);
			std::copy_n(data.lightLevels[levelIt], 4, myOceanLightLevelsBefore[levelIt].begin());
			if (!myOceanLightOn)
				myOceanLightLevelsBefore[levelIt] = {};
		}
		for (auto pass : {myOceanLightTestPass, myOceanLightGridPass, myOceanLightDrawPass, myOceanLightBlurXPass, myOceanLightBlurYPass, myOceanLightImagesPass})
			myGraph.SetEnabled(pass, myOceanLightOn);
		std::array<float, 28> spectrum{};
		static_assert(offsetof(OceanWaves, cascadeSizes) == 0 && offsetof(OceanWaves, swellShape) + sizeof(data.waves.swellShape) == sizeof(spectrum));
		std::memcpy(spectrum.data(), &data.waves, sizeof(spectrum));
		bool remake = simulated && myOceanSpectrumMade != spectrum;
		if (remake)
			myOceanSpectrumMade = spectrum;
		myOceanHistory = simulated;
		myGraph.SetEnabled(myOceanSpectrumPass, remake);
		for (auto pass : {myOceanRowsPass, myOceanColumnsPass, myOceanImagesPass, myOceanEnvironmentPass})
			myGraph.SetEnabled(pass, simulated);
		// (its foam's steps: those of the time since the last its texels took, at most SHADER_TYPES_OCEAN_FOAM_STEP_COUNT a
		// frame, from none SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS before the time where they hold nothing of it yet: on the first
		// frame, after the time jumped back or further than that, and for other waves, choppiness, threshold or whitecap scale)
		myOceanFoamStepCount = 0;
		if (simulated)
		{
			constexpr uint32_t kStepMask = SHADER_TYPES_OCEAN_TIME_STEPS - 1;
			constexpr double kStepsPerSecond = SHADER_TYPES_OCEAN_TIME_STEPS / SHADER_TYPES_OCEAN_PERIOD;
			std::array<float, 3> made{data.waves.choppiness, data.whitecapThreshold, data.whitecapWaveNumber};
			uint32_t behind = (data.waves.timeSteps - myOceanFoamStep) & kStepMask;
			bool reset = !myOceanFoamValid || remake || made != myOceanFoamMade || behind > SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS;
			if (reset)
			{
				myOceanFoamStep = (data.waves.timeSteps - SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS) & kStepMask;
				behind = SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS;
				myOceanFoamMade = made;
				myOceanFoamValid = true;
			}
			myOceanFoamStepCount = std::min(behind, SHADER_TYPES_OCEAN_FOAM_STEP_COUNT);
			data.foamFirstStep = (myOceanFoamStep + 1) & kStepMask;
			data.foamStepCount = myOceanFoamStepCount;
			data.foamReset = reset ? 1U : 0U;
			myOceanFoamStep = (myOceanFoamStep + myOceanFoamStepCount) & kStepMask;
			// (since its last step: the whole steps, and what is left of one)
			double steps = frame.oceanTime * kStepsPerSecond;
			data.foamAge = static_cast<float>(
				(static_cast<double>((data.waves.timeSteps - myOceanFoamStep) & kStepMask) + (steps - std::floor(steps))) / kStepsPerSecond);
		}
		else
		{
			myOceanFoamValid = false;
		}
		// (its texels' cover is by the frame's time: made on each frame that takes steps or is another time's)
		bool covers = myOceanFoamStepCount > 0 || (simulated && data.foamAge != myOceanFoamAge);
		if (simulated)
			myOceanFoamAge = data.foamAge;
		myGraph.SetEnabled(myOceanFoamRowsPass, myOceanFoamStepCount > 0);
		for (auto pass : {myOceanFoamColumnsPass, myOceanFoamImagesPass})
			myGraph.SetEnabled(pass, covers);
		// (its spray, where its Spray is on and a cascade breaks: else none in the frame's OceanData, which the composite asks)
		myOceanSprayOn = simulated && data.spray > 0.0F && myOceanFoamCascadeCount > 0;
		if (!myOceanSprayOn)
			data.spray = 0.0F;
		for (auto pass : {myOceanSprayPass, myOceanSprayCountPass, myOceanSprayDrawPass})
			myGraph.SetEnabled(pass, myOceanSprayOn);
		// (its path traced reference, while its view shows: see ComputeOceanReference. the frames its image holds the mean
		// of are those it has shown in a row with the graph keeping the image, the sea as it is and the lights as they
		// are: the sea's data but what a frame changes of it with its time still, the images' parity and the spray's record)
		if (myVisibilityBuffer)
		{
			bool reference = simulated && frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE;
			myGraph.SetEnabled(myOceanReferencePass, reference);
			// (copied whole, with the bytes between its fields: they are compared)
			OceanData sea{};
			std::memcpy(&sea, &data, sizeof(sea));
			sea.parity = 0;
			sea.history = 0;
			sea.sprayRecord = 0;
			bool same = reference && myOceanReferenceOn && myGraph.IsPersistentValid(myOceanReference) &&
				std::memcmp(&sea, &myOceanReferenceSea, sizeof(sea)) == 0 && frame.lights.size() == myOceanReferenceLights.size() &&
				std::memcmp(frame.lights.data(), myOceanReferenceLights.data(), frame.lights.size_bytes()) == 0;
			myOceanReferenceFrameCount = same ? myOceanReferenceFrameCount + 1 : 0;
			myOceanReferenceOn = reference;
			if (reference && !same)
			{
				std::memcpy(&myOceanReferenceSea, &sea, sizeof(sea));
				myOceanReferenceLights.assign(frame.lights.begin(), frame.lights.end());
			}
			data.referenceFrameCount = myOceanReferenceFrameCount;
		}
	}
	// the emissive surfaces as lights (see EmitterData), where the model has them and BVHs to trace their shadow rays
	// through; the last frame's reservoirs and history count if they lit it (at this size: Resize clears them)
	{
		bool hasBvh = frame.model != nullptr && frame.model->HasBvh();
		uint32_t emitterCount = frame.emissiveLights && hasBvh ? frame.model->GetEmitterCount() : 0;
		myEmittersOn = emitterCount > 0;
		// (and the resolve's kernel without the world cache's lookups where it is off, and without the emissive surfaces
		// as lights where none lights the scene: see myResolveSkipped)
		myResolveSkipped = static_cast<uint16_t>(
			(specializes ? (worldOff ? SHADER_TYPES_LAYERS_WORLD : 0U) | (myEmittersOn ? 0U : SHADER_TYPES_LAYERS_EMITTERS) : 0U) | myCloudsSkipped);
		for (auto pass : {myEmitterSamplePass, myEmitterShadePass, myEmitterXPass, myEmitterYPass, myEmitterTemporalPass})
			myGraph.SetEnabled(pass, myEmittersOn);
		myGraph.SetEnabled(myEmitterNewPass, myEmittersOn && myEmitterNewSampleCount > 1);
		bool history = myEmitterHistoryValid && myEmittersOn;
		EmitterData data{};
		data.count = emitterCount;
		data.candidateCount = myEmitterCandidateCount;
		data.voxelCandidateCount = myEmitterVoxelCandidateCount;
		data.voxelSampleCount = myEmitterVoxelSampleCount;
		data.frame = myEmitterFrame;
		data.temporalReuse = history && myEmitterReuse ? 1U : 0U;
		data.historyCap = myEmitterHistoryCap;
		data.spatialCount = myEmitterReuse ? myEmitterSpatialCount : 0U;
		data.spatialRadius = myEmitterSpatialRadius;
		data.blend = history ? myEmitterBlend : 1.0F;
		// a still view's history grows where nothing may change the emitters' light: what moves may shadow it, and an animated
		// material change it (the counts are half floats, exact to 2048), while the model's pose changes: no longer than
		// half the frames it has stayed as it was (InternalModelStillFrameCount, as the near field's still history)
		uint32_t modelStillFrameCount = InternalModelStillFrameCount(frame);
		data.stillBlend = history && modelStillFrameCount > 0
			? std::min(std::max(myEmitterStillBlend, 2.0F / static_cast<float>(modelStillFrameCount)), data.blend)
			: data.blend;
		data.movingBvh = myEmittersOn && frame.model->HasMovingBvh() ? 1U : 0U;
		data.filterReach = myEmitterFilterReach;
		data.stride = myEmitterStride;
		data.roulette = myEmitterRoulette;
		data.newSampleCount = myEmitterNewSampleCount;
		data.newCandidateCount = myEmitterNewCandidateCount;
		// the emitters' caustics, where some of the glass is solid (a volume's thickness, or all of it by the frame's
		// setting: see TransmissionSolid; thin walls let the emitters' shadow rays through, and Bistro's, all thin, would
		// trace photons for nothing) and the device's ray queries trace it (see ComputeEmitterCaustics), aimed at the sphere
		// about the transmissive phase's glass draws
		myEmitterCausticsThisFrame = 0;
		if (myEmittersOn && frame.caustics && myTwoPhases && frame.model->HasBvh())
		{
			const auto& materials = frame.model->GetDesc().materials;
			bool solid = false;
			std::optional<Bounds3f> glass;
			for (const auto& item : myDrawLists[std::to_underlying(MainPassPhase::kTransmissive)].items)
			{
				auto material = static_cast<int32_t>(item.materialSlot) - 1;
				if (item.variant.topology != PrimitiveTopology::kTriangleList || material < 0 || std::cmp_greater_equal(material, materials.size()))
					continue;
				const auto& desc = materials[static_cast<size_t>(material)];
				if (desc.blend || desc.transmission <= 0.0F)
					continue;
				solid = solid || frame.solidTransmission || desc.thickness > 0.0F;
				if (glass)
					glass->Merge(item.bounds);
				else
					glass = item.bounds;
			}
			if (solid && glass)
			{
				myEmitterCausticsThisFrame = myEmitterCausticPhotonCount;
				auto center = glass->Center();
				data.glass[0] = center.x;
				data.glass[1] = center.y;
				data.glass[2] = center.z;
				data.glass[3] = glass->Radius();
			}
		}
		data.causticPhotonCount = myEmitterCausticsThisFrame;
		myGraph.SetEnabled(myEmitterCausticsPass, myEmitterCausticsThisFrame > 0);
		// their cells, emptied where they hold nothing of this model's yet (see myEmitterCausticCellsValid), their sums from
		// then on in units of the exposure the frame has then (the first view's: what the frame shows as white some 4096
		// units a frame, whatever the scene's light)
		bool cellsKept = myEmitterCausticCellsValid && myEmitterCausticCellsModel == frame.model;
		if (myEmitterCausticsThisFrame > 0 && !cellsKept)
			myEmitterCausticUnit = static_cast<float>(SHADER_TYPES_EMITTER_CAUSTIC_FIXED_POINT_SCALE) * std::max(frame.exposure, 1e-20F);
		myGraph.SetEnabled(myEmitterCausticCellsClearPass, myEmitterCausticsThisFrame > 0 && !cellsKept);
		myGraph.SetEnabled(myEmitterCausticCellsPass, myEmitterCausticsThisFrame > 0);
		myGraph.SetEnabled(myEmitterCausticLightPass, myEmitterCausticsThisFrame > 0);
		myEmitterCausticCellsValid = myEmitterCausticsThisFrame > 0;
		myEmitterCausticCellsModel = frame.model;
		data.causticCellCount = myEmitterCausticCellCount;
		data.causticUnit = myEmitterCausticUnit;
		// (what moves may change where the photons go: the history's frames, as the emitters' light's, while the model's
		// pose changes, and no more than half the frames it has stayed as it was)
		uint32_t causticMovingFrameCap = std::max(static_cast<uint32_t>(std::lround(1.0F / std::max(myEmitterBlend, 1e-6F))), 1U);
		data.causticFrameCap = modelStillFrameCount == 0
			? causticMovingFrameCap
			: std::clamp(modelStillFrameCount / 2, std::min(causticMovingFrameCap, myEmitterCausticFrameCount), myEmitterCausticFrameCount);
		// fewer where something moves, which may come between a point and the pixel (not while its pose has stayed as it
		// was for twice the frames)
		data.visibilityFrameCount = data.movingBvh != 0U && modelStillFrameCount < 2 * myEmitterVisibilityFrameCount
			? std::max(myEmitterVisibilityFrameCount / 4, 1U)
			: myEmitterVisibilityFrameCount;
		data.raw = frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_EMITTERS_RAW ? 1U : (frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_EMITTERS_REFERENCE ? 2U : 0U);
		// the reference accumulates every frame it is shown, evenly (a still camera's: the history is reprojected)
		myEmitterReferenceFrameCount = data.raw == 2U && history ? myEmitterReferenceFrameCount + 1 : 0;
		if (data.raw == 2U)
			data.blend = data.stillBlend = 1.0F / static_cast<float>(myEmitterReferenceFrameCount + 1);
		auto& buffer = myEmitterDataBuffers[frame.frameIndex];
		auto memory = buffer.Map();
		std::memcpy(memory.data(), &data, sizeof(data));
		buffer.Flush(0, sizeof(data));
		buffer.Unmap();
		myEmitterHistoryValid = myEmittersOn;
		if (myEmittersOn)
			myEmitterFrame++;
	}
	// the lights' clusters per view, written as the shadows are
	{
		auto lights = frame.lights;
		auto plan = frame.clusteredLights ? clusters::Plan(lights, frame.viewProjections, frame.sceneBounds)
										  : clusters::ClusterPlan{.views = std::vector<ClusterView>(SHADER_TYPES_VIEW_COUNT)};
		auto write = [](Buffer& buffer, std::span<const std::byte> bytes)
		{
			if (bytes.empty())
				return;
			auto memory = buffer.Map();
			std::ranges::copy(bytes, memory.begin());
			buffer.Flush(0, bytes.size());
			buffer.Unmap();
		};
		auto& statistics = myFrameStatisticsThisFrame;
		statistics.clusterLightIndexCount = static_cast<uint32_t>(plan.lights.size());
		uint64_t reachedLights = 0;
		uint32_t reachedClusters = 0;
		for (size_t rangeIt = 1; rangeIt < plan.ranges.size(); rangeIt += 2)
			if (uint32_t count = plan.ranges[rangeIt]; count > 0)
			{
				statistics.clusterMaxLightCount = std::max(statistics.clusterMaxLightCount, count);
				reachedLights += count;
				reachedClusters++;
			}
		statistics.clusterMeanLightCount =
			reachedClusters > 0 ? static_cast<float>(static_cast<double>(reachedLights) / reachedClusters) : 0.0F;
		write(myClusterViewBuffers[frame.frameIndex], std::as_bytes(std::span(plan.views)));
		write(myClusterBuffers[frame.frameIndex], std::as_bytes(std::span(plan.ranges)));
		write(myClusterLightBuffers[frame.frameIndex], std::as_bytes(std::span(plan.lights)));
	}
	if (frame.captureLights)
	{
		auto capture = myLightCapture.Write();
		auto& lights = capture.Get();
		lights.lights.assign(frame.lights.begin(), frame.lights.end());
		lights.modelLightCount = frame.modelLightCount;
		lights.shadowViews = myShadowPlan.views;
		lights.lightShadows = myShadowPlan.lightShadows;
		lights.cascadeSets = std::max<uint32_t>(static_cast<uint32_t>(frame.cameras.size()), 1U);
		lights.sceneBounds = frame.sceneBounds;
	}
	bool shadowsDrawn = !myShadowDrawList.Empty();
	frame.pushConstants.shadows = shadowsDrawn || myShadowsTraced ? 1U : 0U;
	// what transmissive surfaces let through of the lights, where any are drawn (their records written below)
	myShadowTransmittanceList = shadowsDrawn && myTwoPhases
		? BuildShadowTransmittanceDrawList(*frame.model, myDrawLists[std::to_underlying(MainPassPhase::kTransmissive)])
		: DrawList{};
	if (!myShadowTransmittanceList.Empty())
		frame.pushConstants.shadows |= SHADER_TYPES_SHADOWS_TRANSMITTANCE;
	// and refract it into caustics, where the device's ray queries trace the model's structures (its transmissive surfaces
	// among them, those that move refit each frame: without, a model with one that moves kept the tint, whose photons would
	// have passed it untinted, IridescentDishWithOlives' dish under its lifting cover too). the views something moves in are
	// drawn every frame (see InternalPlanShadowCache), and their light's photons traced with them
	myCausticsThisFrame = !myShadowTransmittanceList.Empty() && frame.caustics && frame.model != nullptr &&
						  frame.model->HasBvh();
	if (myCausticsThisFrame)
		frame.pushConstants.shadows |= SHADER_TYPES_SHADOWS_CAUSTICS;
	frame.pushConstants.shadowView = SHADER_TYPES_NO_SHADOW;
	// the traced reflections and refractions, where the model has its structures (a model without, the file browser's
	// preview, has the default ones of nothing bound: its reflections would all be the environment's)
	bool traceable = frame.model != nullptr && frame.model->HasBvh();
	frame.pushConstants.traced = (traceable && frame.tracedReflections ? SHADER_TYPES_TRACED_REFLECTIONS : 0U) |
								 (traceable && frame.tracedRefractions ? SHADER_TYPES_TRACED_REFRACTIONS : 0U) |
								 (frame.solidTransmission ? SHADER_TYPES_TRACED_SOLID_TRANSMISSION : 0U) |
								 (traceable && frame.model->HasMovingBvh() ? SHADER_TYPES_TRACED_MOVING_BVH : 0U) |
								 (frame.fragmentReflections ? SHADER_TYPES_TRACED_FRAGMENT_REFLECTIONS : 0U) |
								 (std::clamp<uint32_t>(frame.glassSurfaceCount, 1, SHADER_TYPES_GLASS_SURFACE_MOST) << SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT) |
								 (std::min<uint32_t>(frame.reflectionMetalBounceCount, SHADER_TYPES_METAL_BOUNCE_MOST) << SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT) |
								 (std::min<uint32_t>(frame.refractionMetalBounceCount, SHADER_TYPES_METAL_BOUNCE_MOST) << SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT) |
								 (frame.glassReflections ? SHADER_TYPES_TRACED_GLASS_REFLECTIONS : 0U) |
								 ((frame.reflectionStride >= 4 ? 2U : (frame.reflectionStride >= 2 ? 1U : 0U)) << SHADER_TYPES_TRACED_STRIDE_SHIFT);
	// the visibility buffer's are glossy (see ComputeReflectionTemporal): their passes, whether the last frame's history holds
	// a frame (they ran, at this size), and the frames they have run (their rays' sampling, their history's parity)
	if (myVisibilityBuffer)
	{
		bool reflections = (frame.pushConstants.traced & SHADER_TYPES_TRACED_REFLECTIONS) != 0U;
		for (auto pass : {myReflectionListClearPass, myReflectionListPass, myReflectionTracePass, myReflectionXPass, myReflectionYPass, myReflectionTemporalPass})
			myGraph.SetEnabled(pass, reflections);
		if (reflections)
		{
			// as the near field's still history (see GiData::nearStillBlend), but for what moves, which the reflections
			// leave out where they meet it (see ReflectionPackDistance): ChronographWatch's seconds hand moves
			// (the light as good as still over the still history's frames, kReflectionFramesStill: see
			// myLightStillFrameCount)
			constexpr uint32_t kReflectionStillFrameCount = 64;
			bool settled = myLightStillFrameCount >= 2 * kReflectionStillFrameCount;
			frame.pushConstants.traced |= (myReflectionHistoryValid ? SHADER_TYPES_TRACED_REFLECTION_HISTORY : 0U) | (settled ? SHADER_TYPES_TRACED_SETTLED : 0U);
		}
		myReflectionHistoryValid = reflections;
	}
	// the frames the traced rays' sampling goes by (TracedFrame: the glossy reflections' rays and their history's parity,
	// and the rough refractions' rays of their lobes): counted while either is traced. counted with the reflections
	// alone, a rough refraction's ray was the same every frame without them, a pixel's grain standing still
	if ((frame.pushConstants.traced & (SHADER_TYPES_TRACED_REFRACTIONS | (myVisibilityBuffer ? SHADER_TYPES_TRACED_REFLECTIONS : 0U))) != 0U)
	{
		frame.pushConstants.traced |= myReflectionFrame << SHADER_TYPES_TRACED_FRAME_SHIFT;
		myReflectionFrame = (myReflectionFrame + 1) & ((1U << (32U - SHADER_TYPES_TRACED_FRAME_SHIFT)) - 1U);
	}
	// the rough glass's history (see GlassLight): averaged with while it holds the last frame's (the passes ran, the graph
	// kept it) and nothing but the view may have changed what the glass shows: the model's pose has stayed as it was over
	// twice the mean's frames (InternalModelStillFrameCount: a paused animation's too), the lights neither
	// changed nor are being followed (as the near field's still history, see GiData::nearStillBlend), and the frame is
	// drawn as the last one was (the debug view, what is traced and lit by what, and how far its paths go: a switch thrown
	// would otherwise fade in over the history's frames, as what this leaves out does)
	{
		uint32_t counts = (frame.pushConstants.traced >> SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT) & ((1U << (SHADER_TYPES_TRACED_FRAME_SHIFT - SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT)) - 1U);
		uint64_t key = (uint64_t{frame.pushConstants.debugView} << 32) |
					   (frame.pushConstants.traced & (SHADER_TYPES_TRACED_REFLECTIONS | SHADER_TYPES_TRACED_REFRACTIONS | SHADER_TYPES_TRACED_SOLID_TRANSMISSION)) |
					   (frame.indirectLighting ? 1U << 8 : 0U) | (frame.caustics ? 1U << 9 : 0U) | (frame.emissiveLights ? 1U << 10 : 0U) |
					   (frame.shadows ? 1U << 11 : 0U) | (frame.giSurfaceCache ? 1U << 12 : 0U) | (frame.giNearField ? 1U << 13 : 0U) |
					   (frame.giGather ? 1U << 14 : 0U) | (uint64_t{counts} << 16);
		// (the light as good as still over the mean's frames, kGlassFrameCount: see myLightStillFrameCount)
		constexpr uint32_t kGlassStillFrameCount = 128;
		bool still = myTwoPhases && myGlassHistoryValid && myGraph.IsPersistentValid(myGlassHistory) && key == myGlassHistoryKey &&
					 InternalModelStillFrameCount(frame) >= 2 * kGlassStillFrameCount && myLightStillFrameCount >= 2 * kGlassStillFrameCount;
		if (still)
			frame.pushConstants.traced |= SHADER_TYPES_TRACED_GLASS_STILL;
		myGlassHistoryValid = myTwoPhases;
		myGlassHistoryKey = key;
	}
	InternalPlanShadowCache(frame);
	myGraph.SetEnabled(myShadowPass, shadowsDrawn && std::ranges::contains(myShadowViewKept, uint8_t{0}));
	myGraph.SetEnabled(
		myShadowTransmittancePass, !myShadowTransmittanceList.Empty() && std::ranges::contains(myShadowViewKept, uint8_t{0}));
	// the caustics' photons in every view of a light one of which is drawn again, where a transmissive draw is in the frustum
	// of any: a lens throws its light sideways, into the views beside its own (see ComputeCaustics). by the views drawn
	// again alone, a cascade had the photons of the glass in its tile, and the clear sphere of CausticSpheres, across the
	// finest cascade's edge, focused its light past it, the ground inside lit by the half outside, which only the next
	// cascade traced: a straight cut through its caustic, dark on the finer side
	myCausticViews.clear();
	if (myCausticsThisFrame)
		for (uint32_t first = 0; first < myShadowPlan.views.size(); first += myShadowPlan.views[first].lightViews[1])
		{
			uint32_t count = myShadowPlan.views[first].lightViews[1];
			ENSUREF(myShadowPlan.views[first].lightViews[0] == first && count > 0, "shadow view {} names no views of its light", first);
			bool drawn = false;
			bool glass = false;
			for (auto viewIt = first; viewIt < first + count; viewIt++)
			{
				drawn = drawn || myShadowViewKept[viewIt] == 0;
				auto frustum = Frustum::FromViewProjection(glm::make_mat4(&myShadowPlan.views[viewIt].viewProjection[0][0]));
				glass = glass ||
						std::ranges::any_of(myShadowTransmittanceList.items, [&frustum](const DrawItem& item) { return !frustum.Excludes(item.bounds); });
			}
			if (drawn && glass)
				for (auto viewIt = first; viewIt < first + count; viewIt++)
					myCausticViews.push_back(viewIt);
		}
	myGraph.SetEnabled(myCausticsClearPass, !myCausticViews.empty());
	myGraph.SetEnabled(myCausticsPass, !myCausticViews.empty());

	// the scattering materials' light, if any are drawn
	myScatterDrawList = frame.model != nullptr
		? BuildScatterDrawList(*frame.model, frame.scatters, frame.specialization)
		: DrawList{};
	myScatterBackDrawList = BuildScatterBackDrawList(myScatterDrawList);
	frame.pushConstants.scatter = myScatterDrawList.Empty() ? 0U : 1U;
	myGraph.SetEnabled(myScatterPass, !myScatterDrawList.Empty());
	myGraph.SetEnabled(myScatterBackPass, !myScatterDrawList.Empty());
	myGraph.SetEnabled(myScatterBlurPass, !myScatterDrawList.Empty());
	myGraph.SetEnabled(myScatterDenoisePass, !myScatterDrawList.Empty());

	// the draws' per draw values, in the frame's buffer (its previous use is done: the caller waited for it). a frame with
	// more draws than it holds gets a bigger one (NodePerformanceTest's two encodings side by side have 40000), and the
	// old one is kept until the frames in flight, whose descriptor sets name it, are done
	{
		myFrameCount++;
		std::erase_if(
			myRetiredBuffers, [this](const auto& retired) { return myFrameCount > retired.first + SHADER_TYPES_FRAME_COUNT; });
		std::erase_if(
			myRetiredGiVolumes, [this](const auto& retired) { return myFrameCount > retired.first + SHADER_TYPES_FRAME_COUNT; });
		std::erase_if(myRetiredVolumes, [this](const auto& retired) { return myFrameCount > retired.first + SHADER_TYPES_FRAME_COUNT; });
		std::array<DrawList*, std::to_underlying(ListId::kCount)> lists{};
		size_t count = 0;
		for (uint8_t listIt = 0; listIt < lists.size(); listIt++)
		{
			lists[listIt] = &InternalList(static_cast<ListId>(listIt));
			count += lists[listIt]->items.size();
			PlanDrawRuns(*lists[listIt], myDrawStreams[frame.frameIndex].GetMaxDrawCount());
		}
		// (and the ocean's two, after them, the seabed's two, and its spray's)
		size_t listRecordCount = count;
		size_t oceanRecordCount = 0;
		if (myOceanLevelCount > 0)
			oceanRecordCount = mySeabedOn ? 4 : 2;
		count += oceanRecordCount;
		if (myOceanSprayOn)
			count++;
		auto& buffer = InternalReserve(myDrawRecords, pipeline, frame.frameIndex, count);
		std::vector<DrawRecord> records(count);
		WriteDrawRecords(lists, std::span(records).first(listRecordCount));
		for (uint32_t drawIt = 0; drawIt < oceanRecordCount; drawIt++)
		{
			auto record = static_cast<uint32_t>(listRecordCount + drawIt);
			ENSUREF(record < SHADER_TYPES_VISIBILITY_EXTENDED, "more than {} draws in a frame (the visibility buffer's record bits)", SHADER_TYPES_VISIBILITY_EXTENDED);
			// (as WriteDrawRecords lays a draw's primitives and instances out: the finest level alone, then the rings; the
			// seabed's as the surface's, laid flat, of the material after the sea's, and it stays where it is)
			uint32_t level = drawIt % 2;
			bool seabed = drawIt >= 2;
			uint32_t instanceCount = level == 0 ? 1 : myOceanLevelCount - 1;
			uint32_t primitiveBits = 32 - std::max<uint32_t>(std::bit_width(std::max(instanceCount, 1U) - 1U), 1);
			uint64_t primitiveCount = (level == 0 ? SHADER_TYPES_OCEAN_CENTER_VERTEX_COUNT : SHADER_TYPES_OCEAN_RING_VERTEX_COUNT) / 3;
			ENSUREF(primitiveCount <= (uint64_t{1} << primitiveBits), "the ocean's {} levels don't fit the visibility buffer's 32 bits", myOceanLevelCount);
			myOceanRecords[drawIt] = record;
			records[record] = DrawRecord{
				.materialId = myOceanMaterialSlot + (seabed ? 1 : 0),
				.jointBase = SHADER_TYPES_NOT_SKINNED,
				.flags = seabed ? SHADER_TYPES_DRAW_FLAG_SEABED | SHADER_TYPES_DRAW_FLAG_TRIANGLES
								: SHADER_TYPES_DRAW_FLAG_OCEAN | SHADER_TYPES_DRAW_FLAG_TRIANGLES | SHADER_TYPES_DRAW_FLAG_MOVES,
				.firstIndex = level,
				.primitiveBits = primitiveBits};
		}
		if (myOceanSprayOn)
		{
			myOceanSprayRecord = static_cast<uint32_t>(count - 1);
			myOceanData.sprayRecord = myOceanSprayRecord;
			records[myOceanSprayRecord] = DrawRecord{.materialId = myOceanMaterialSlot, .jointBase = SHADER_TYPES_NOT_SKINNED, .flags = SHADER_TYPES_DRAW_FLAG_SPRAY};
		}
		{
			auto& oceanBuffer = myOceanDataBuffers[frame.frameIndex];
			auto memory = oceanBuffer.Map();
			std::memcpy(memory.data(), &myOceanData, sizeof(myOceanData));
			oceanBuffer.Flush(0, sizeof(myOceanData));
			oceanBuffer.Unmap();
		}
		// the pre-pass's: the main list's, its opaque draws as the pre-pass's fragments, one pipeline a topology
		myPrepassList = myDrawLists[std::to_underlying(MainPassPhase::kOpaque)];
		for (auto& item : myPrepassList.items)
			if (item.variant.fragmentShader == std::to_underlying(MainFragmentShader::kMain))
				item.variant = {
					.topology = item.variant.topology, .blend = kPrepassBlend, .fragmentShader = std::to_underlying(MainFragmentShader::kPrepass)};
		// the transmissive phase's pre-pass's: its list's, its transmissive draws as depth alone, cut out as the shadows'
		myTransmissivePrepassList = myDrawLists[std::to_underlying(MainPassPhase::kTransmissive)];
		for (auto& item : myTransmissivePrepassList.items)
			if (item.variant.fragmentShader == std::to_underlying(MainFragmentShader::kMain))
				item.variant = {.topology = item.variant.topology, .blend = kOpaqueBlend, .fragmentShader = std::to_underlying(MainFragmentShader::kShadow)};
		// the shadow transmittance's: the transmissive phase's draws, with their records now
		if (!myShadowTransmittanceList.Empty())
			myShadowTransmittanceList =
				BuildShadowTransmittanceDrawList(*frame.model, myDrawLists[std::to_underlying(MainPassPhase::kTransmissive)]);
		if (!records.empty())
		{
			auto bytes = std::as_bytes(std::span(records));
			auto memory = buffer.Map();
			std::ranges::copy(bytes, memory.begin());
			buffer.Flush(0, bytes.size());
			buffer.Unmap();
		}
	}
	// what the frame draws, for the Statistics window
	{
		static_assert(FrameStatistics::kListNames.size() == std::to_underlying(ListId::kCount));
		auto& statistics = myFrameStatisticsThisFrame;
		for (uint8_t listIt = 0; listIt < std::to_underlying(ListId::kCount); listIt++)
		{
			const auto& list = InternalList(static_cast<ListId>(listIt));
			statistics.listDraws[listIt] = static_cast<uint32_t>(list.items.size());
			for (const auto& item : list.items)
				statistics.listTriangles[listIt] += static_cast<uint64_t>(item.indexCount / 3) * item.instanceCount;
		}
		statistics.shadowViewCount = static_cast<uint32_t>(myShadowPlan.views.size());
		statistics.shadowedLightCount = static_cast<uint32_t>(std::ranges::count_if(
			std::span(myShadowPlan.lightShadows).first(std::min(frame.lights.size(), myShadowPlan.lightShadows.size())),
			[](uint32_t first) { return first != SHADER_TYPES_NO_SHADOW; }));
	}

	// the ui's frosted panels: clipped to the output (their pixels are its: clipped to the render size, which temporal
	// upscaling makes smaller, a panel was blurred only within its share of the output, two thirds each way at balanced),
	// each a run of the UI Blur passes' threads, a pixel each (X's over the blur's reach above and below too)
	{
		auto extent = myGraph.GetOutputExtent();
		std::vector<UiBlurRect> rects;
		myUiBlurThreadsX = 0;
		myUiBlurThreadsY = 0;
		for (auto rect : frame.uiBlurRects)
		{
			ENSUREF(rects.size() < SHADER_TYPES_UI_BLUR_RECT_COUNT, "more than {} frosted ui panels (SHADER_TYPES_UI_BLUR_RECT_COUNT)", SHADER_TYPES_UI_BLUR_RECT_COUNT);
			rect.rect[0] = std::clamp(std::floor(rect.rect[0]), 0.0F, static_cast<float>(extent.width));
			rect.rect[1] = std::clamp(std::floor(rect.rect[1]), 0.0F, static_cast<float>(extent.height));
			rect.rect[2] = std::clamp(std::ceil(rect.rect[2]), 0.0F, static_cast<float>(extent.width));
			rect.rect[3] = std::clamp(std::ceil(rect.rect[3]), 0.0F, static_cast<float>(extent.height));
			auto width = static_cast<uint32_t>(rect.rect[2] - rect.rect[0]);
			auto height = static_cast<uint32_t>(rect.rect[3] - rect.rect[1]);
			if (width == 0 || height == 0)
				continue;
			rect.firstThreadX = myUiBlurThreadsX;
			rect.firstThreadY = myUiBlurThreadsY;
			myUiBlurThreadsX += width * (height + (2 * SHADER_TYPES_UI_BLUR_RADIUS));
			myUiBlurThreadsY += width * height;
			rects.push_back(rect);
		}
		if (!rects.empty())
		{
			auto& buffer = myUiBlurRectBuffers[frame.frameIndex];
			auto memory = buffer.Map();
			std::ranges::copy(std::as_bytes(std::span(rects)), memory.begin());
			buffer.Flush(0, rects.size() * sizeof(UiBlurRect));
			buffer.Unmap();
		}
		frame.pushConstants.uiBlurRectCount = static_cast<uint32_t>(rects.size());
		myGraph.SetEnabled(myUiBlurXPass, !rects.empty());
		myGraph.SetEnabled(myUiBlurYPass, !rects.empty());
	}

	myGraph.SetEnabled(myTransmissionPass, myTwoPhases);
	myGraph.SetEnabled(myTransmissionMipsPass, myTwoPhases);
	myGraph.SetEnabled(myTransmissivePrepass, myTwoPhases);
	myGraph.SetEnabled(myTransmissivePhase, myTwoPhases);
	myGraph.SetEnabled(myGlassHistoryPass, myTwoPhases);

	myGraph.Bind(myOutput, GetOutput().GetTarget(frame.outputIndex), 0);
	// and in its slot of the storage images, for the passes that write it (ComputeMain, Sharpen): in the general layout, as
	// they declare it. set here, before any pass records: the passes bind the set at once
	pipeline.SetDescriptorData(
		myFrame.mainLayout, "gRWTextures",
		ImageBinding{
			.sampler = {}, .imageView = GetOutput().GetTarget(frame.outputIndex).GetAttachments()[0], .layout = ImageLayout::kGeneral},
		SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
		frame.outputIndex);
	myGraph.Bind(myExposureHistogram, *frame.exposureHistogram);

	// temporal upscaling (see upscale.slang): the frame composited at the render size and reconstructed at the output's with
	// what it keeps, the frame's by its parity; else composited into the output
	// and the views' lenses (see LensData): the frame composited at the output's size for the Lens pass where there is
	// no reconstruction, then the final pass takes the lens's image rather than ComputeMain tonemapping the composite.
	// each pass runs where any view's lens wants it (the views whose lens doesn't pass through it); a pinhole with its
	// glare (see Scene's FrameLens) wants the Lens pass, which copies its pixels, and the bloom, none of the others
	myUpscaling = frame.upscaling;
	bool upscale = myUpscaling != Upscaling::kOff;
	auto lensViews = std::span(frame.lenses).first(std::min<size_t>(frame.viewports.size(), SHADER_TYPES_SPLIT_VIEW_COUNT));
	auto anyLens = [lensViews](auto predicate)
	{
		return std::ranges::any_of(lensViews, [&predicate](const LensData& data) { return (data.enabled != 0U || data.glare > 0.0F) && predicate(data); });
	};
	bool lens = anyLens([](const LensData&) { return true; });
	bool composite = upscale || lens;
	myGraph.SetEnabled(myComputeMainPass, !composite);
	myGraph.SetEnabled(myCompositePass, composite);
	// (which frame's picture the composite holds: the passes before the Composite pass read the last one it made, which is
	// no picture where a debug view's, and the frames' where the pass stopped running)
	myCompositeReadFrame = myCompositeMadeFrame;
	if (composite)
		myCompositeMadeFrame = frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_NONE ? myFrameCount : 0;
	for (auto pass : myUpscalePasses)
		myGraph.SetEnabled(pass, upscale);
	myGraph.SetEnabled(myLensPass, lens);
	// and its glare: the flares want the bloom's chain (their sources are found in it)
	bool flares = anyLens([](const LensData& data) { return data.flares != 0U; });
	bool bloom = anyLens([](const LensData& data) { return data.glare > 0.0F || data.flares != 0U; });
	myGraph.SetEnabled(myBloomPass, bloom);
	myGraph.SetEnabled(myStarTilesPass, flares);
	myGraph.SetEnabled(myStreakScanPass, anyLens([](const LensData& data) { return data.flares != 0U && data.streakCount != 0U; }));
	myGraph.SetEnabled(myStarburstPass, flares);
	myGraph.SetEnabled(myFlareClearPass, flares);
	myGraph.SetEnabled(myFlareSourcesPass, flares);
	myGraph.SetEnabled(myFlareTrackPass, flares);
	myGraph.SetEnabled(myFlarePass, flares);
	myGraph.Bind(myLensSourceCount, *myLensSourceCountBuffer);
	myGraph.Bind(myLensSources, *myLensSourceBuffer);
	// and the depth of field
	bool dof = anyLens([](const LensData& data) { return data.dof != 0U; });
	for (auto pass : {myDofTilesPass, myDofTilesDilatePass, myDofPreparePass, myDofGatherPass, myDofCompositePass})
		myGraph.SetEnabled(pass, dof);
	// and the motion blur
	bool motionBlur = anyLens([](const LensData& data) { return data.motionBlur != 0U; });
	for (auto pass : {myMotionVelocityPass, myMotionTilesPass, myMotionTilesDilatePass, myMotionBlurPass})
		myGraph.SetEnabled(pass, motionBlur);
	myGraph.SetEnabled(mySharpenPass, composite);
	frame.pushConstants.lens =
		(lens ? SHADER_TYPES_LENS_ACTIVE : 0U) | (dof ? SHADER_TYPES_LENS_DOF : 0U) | (motionBlur ? SHADER_TYPES_LENS_MOTION_BLUR : 0U);
	for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
	{
		myGraph.Bind(myUpscaleLuma[historyIt], *myUpscaleImages.luma[historyIt].image);
		myGraph.Bind(myUpscaleAccumulation[historyIt], *myUpscaleImages.accumulation[historyIt].image);
		myGraph.Bind(myUpscaleLumaHistory[historyIt], *myUpscaleImages.lumaHistory[historyIt].image);
		myGraph.Bind(myUpscaleColor[historyIt], *myUpscaleImages.color[historyIt].image);
	}
	myGraph.Bind(myUpscaleNewLocks, *myUpscaleImages.newLocks.image);
	myGraph.Bind(myLensed, *myLensedImage.image);
	frame.pushConstants.upscale = composite ? SHADER_TYPES_UPSCALE_COMPOSITE : 0U;
	if (upscale)
	{
		frame.pushConstants.upscale |= SHADER_TYPES_UPSCALE_SHARPEN | (myUpscaleHistoryValid ? SHADER_TYPES_UPSCALE_HISTORY : 0U) | ((myUpscaleFrame & 1U) != 0U ? SHADER_TYPES_UPSCALE_PARITY : 0U);
		myUpscaleFrame++;
	}
	// and the caustics apart from its history where the Ocean Light volume is made (see OceanBeamApart), for the light (not
	// a debug view's values)
	bool causticsApart = upscale && myOceanLightOn && frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_NONE;
	if (causticsApart)
		frame.pushConstants.upscale |= SHADER_TYPES_UPSCALE_CAUSTICS;
	myGraph.SetEnabled(myUpscaleCausticsPass, causticsApart);
	myUpscaleHistoryValid = upscale;
	// the views' lenses, for the Lens pass and the flares, and their ghosts (a view's from the view times
	// SHADER_TYPES_LENS_GHOST_COUNT)
	{
		auto& buffer = myLensDataBuffers[frame.frameIndex];
		auto memory = buffer.Map();
		std::memcpy(memory.data(), frame.lenses.data(), sizeof(frame.lenses));
		buffer.Flush(0, sizeof(frame.lenses));
		buffer.Unmap();
	}
	if (flares)
	{
		auto& buffer = myLensGhostBuffers[frame.frameIndex];
		auto memory = buffer.Map();
		for (size_t viewIt = 0; viewIt < lensViews.size(); viewIt++)
		{
			const auto& ghosts = frame.lensGhosts[viewIt];
			ENSUREF(
				ghosts.size() <= SHADER_TYPES_LENS_GHOST_COUNT,
				"view {} has {} lens ghosts, more than SHADER_TYPES_LENS_GHOST_COUNT ({})",
				viewIt,
				ghosts.size(),
				SHADER_TYPES_LENS_GHOST_COUNT);
			if (!ghosts.empty())
				std::memcpy(memory.data() + (viewIt * SHADER_TYPES_LENS_GHOST_COUNT * sizeof(LensGhost)), ghosts.data(), ghosts.size_bytes());
		}
		buffer.Flush(0, lensViews.size() * SHADER_TYPES_LENS_GHOST_COUNT * sizeof(LensGhost));
		buffer.Unmap();
	}

	// the depth reprojection's: the frame's height and main views, and the last frame's extent (see InternalPlanCulling)
	frame.pushConstants.framebufferHeight = myGraph.GetExtent().height;
	frame.pushConstants.mainViewCount = frame.grid.x * frame.grid.y;
	frame.pushConstants.previousWidth = myPreviousExtent.width;
	frame.pushConstants.previousHeight = myPreviousExtent.height;
	InternalPlanCulling(pipeline, frame);
	if (myVisibilityBuffer)
	{
		// with the visibility buffer, Main and Main Late draw only what its shading leaves (renderer::VisibilityUnshaded):
		// where that is nothing, they would load and store the color and depth for nothing
		const auto& items = InternalList(ListId::kMain).items;
		bool unshaded = std::ranges::any_of(items, renderer::VisibilityUnshaded);
		myGraph.SetEnabled(myMainPass, unshaded);
		if (!unshaded)
			myGraph.SetEnabled(myMainLatePass, false);
		// and its kernel is specialized without the extended layers where some triangle it shades doesn't need them (see
		// GraphicsPipelineVariant::specialization: none is, with SPEEDO_SHADER_TIERS=0); where others do, the tiles are
		// sorted first (Main Visibility Classify) and the generic kernel shades theirs, if the tiles of the others were enough
		// of the frame to pay for it the last time they were counted (renderer::kVisibilityTieredShare), and every
		// kVisibilityRecountFrameCount-th frame, to count them again; else the generic kernel shades every tile
		bool specialized = false;
		bool generic = false;
		for (const auto& item : items)
			if (!renderer::VisibilityUnshaded(item))
			{
				bool skips = (item.variant.specialization & SHADER_TYPES_LAYERS_EXTENDED) != 0;
				specialized |= skips;
				generic |= !skips;
			}
		myVisibilityTiered = specialized && generic &&
							 (myVisibilityPlainShare >= renderer::kVisibilityTieredShare || myFrameCount % renderer::kVisibilityRecountFrameCount == 0);
		// the Reflection Trace pass's kernel without what the traced reflections do at glass, where the model has none (see
		// SHADER_TYPES_LAYERS_GLASS), and without the reflections at every glass surface where they are off
		// (SHADER_TYPES_LAYERS_GLASS_REFLECTIONS)
		myVisibilityNoGlass = frame.model == nullptr || frame.model->GetAccelerationStructures() == nullptr ||
									  !frame.model->GetAccelerationStructures()->HasGlass()
			? SHADER_TYPES_LAYERS_GLASS
			: (frame.glassReflections || !myStateTiers ? 0 : SHADER_TYPES_LAYERS_GLASS_REFLECTIONS);
		myVisibilitySpecialization = specialized && (myVisibilityTiered || !generic) ? SHADER_TYPES_LAYERS_EXTENDED : 0;
		for (auto pass : {myVisibilityClearPass, myVisibilityClassifyPass})
			myGraph.SetEnabled(pass, myVisibilityTiered);
	}
	myGraph.Bind(myCullCommands, myCullCommandBuffers.buffers[frame.frameIndex]);
	myGraph.Bind(myCullCounts, myCullCountBuffers.buffers[frame.frameIndex]);
	myGraph.Bind(myCullVisibility, myCullVisibilityBuffer);
	myGraph.Bind(myOceanSpectrum, myOceanSpectrumBuffer);
	for (uint32_t cascadeIt = 0; cascadeIt < SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT; cascadeIt++)
		myGraph.Bind(myOceanFoamTexels[cascadeIt], myOceanFoamBuffers[cascadeIt]);
	myGraph.Bind(myOceanBreaks, myOceanBreaksBuffer);
	myGraph.Bind(myPreviousDepth, myPreviousDepthBuffer);
	myGraph.Bind(myCullStatisticsId, myCullStatisticsBuffers[frame.frameIndex]);
	if (myVisibilityBuffer)
		myGraph.Bind(myVisibilityStatisticsId, myVisibilityStatisticsBuffers[frame.frameIndex]);
	myGraph.Bind(myGiStatisticsId, myGiStatisticsBuffers[frame.frameIndex]);
	InternalPlanGi(pipeline, frame);
	myFrameStatisticsThisFrame.occlusion = myOcclusionThisFrame;
	myFrameStatisticsThisFrame.shadowOcclusion = myShadowOcclusionThisFrame;
	myFrameStatistics.Write().Get() = myFrameStatisticsThisFrame;
	for (size_t halfIt = 0; halfIt < myGiVoxels.size(); halfIt++)
		myGraph.Bind(myGiVoxels[halfIt], myGiVoxelBuffers[halfIt]);
	myGraph.Bind(myGiRadiance, myGiRadianceBuffer);
	myGraph.Bind(myGiDirect, myGiDirectBuffer);
	myGraph.Bind(myGiKept, myGiKeptBuffer);
	myGraph.Bind(myGiAhead, myGiAheadBuffer);
	myGraph.Bind(myGiRays, myGiRayBuffer);
	myGraph.Bind(myGiIrradiance, myGiIrradianceBuffer);
	myGraph.Bind(myGiProbeDepth, myGiProbeDepthBuffer);
	myGraph.Bind(myGiFlags, myGiFlagBuffer);
	myGraph.Bind(myGiVisibility, myGiVisibilityBuffer);
	for (uint32_t wordIt = 0; wordIt < myGiCache.size(); wordIt++)
		myGraph.Bind(myGiCache[wordIt], myGiCacheBuffers[wordIt]);
	for (uint32_t wordIt = 0; wordIt < myGiCacheRecords.size(); wordIt++)
		myGraph.Bind(myGiCacheRecords[wordIt], myGiCacheRecordBuffers[wordIt]);
	myGraph.Bind(myGiCacheTables, myGiCacheTableBuffer);
	myGraph.Bind(myGiCacheFree, myGiCacheFreeBuffer);
	myGraph.Bind(myGiWorld, myGiWorldBuffer);
	for (uint32_t volumeIt = 0; volumeIt < SHADER_TYPES_GI_VOLUME_COUNT; volumeIt++)
		myGraph.Bind(myGiVolumes[volumeIt], *myGiVolumeImages[volumeIt].image);
	for (uint32_t volumeIt = 0; volumeIt < myAerialPerspectiveImages.size(); volumeIt++)
		myGraph.Bind(myAerialPerspective[volumeIt], *myAerialPerspectiveImages[volumeIt].image);
	for (uint32_t historyIt = 0; historyIt < myAerialPerspectiveHistoryImages.size(); historyIt++)
		myGraph.Bind(myAerialPerspectiveHistory[historyIt], *myAerialPerspectiveHistoryImages[historyIt].image);
	myGraph.Bind(myBackdropShadows, *myBackdropShadowsImage.image);
	myGraph.Bind(myFogVolume, *myFogVolumeImage.image);
	for (uint32_t cellsIt = 0; cellsIt < myFogScatteringImages.size(); cellsIt++)
		myGraph.Bind(myFogScattering[cellsIt], *myFogScatteringImages[cellsIt].image);
	for (uint32_t noiseIt = 0; noiseIt < myCloudNoiseImages.size(); noiseIt++)
		myGraph.Bind(myCloudNoise[noiseIt], *myCloudNoiseImages[noiseIt].image);
	myGraph.Bind(myCloudWeather, *myCloudWeatherImage.image);
	myGraph.Bind(myCloudVolume, *myCloudVolumeImage.image);
	myGraph.Bind(myIrradianceChanges, *myIrradianceChangesImage.image);
	for (uint32_t levelIt = 0; levelIt < myCloudShadow.size(); levelIt++)
		myGraph.Bind(myCloudShadow[levelIt], *myCloudShadowImages[levelIt].image);
	myGraph.Bind(mySkyEyeView, *mySkyEyeViewImage.image);
	myGraph.Bind(myOceanEnvironment, *myOceanEnvironmentImage.image);
	for (uint32_t historyIt = 0; historyIt < 2; historyIt++)
	{
		myGraph.Bind(myGiNearHistory[historyIt], *myGiNearHistoryImages[historyIt].image);
		myGraph.Bind(myGiSidesHistory[historyIt], *myGiSidesHistoryImages[historyIt].image);
		myGraph.Bind(myGiNearHistoryDistance[historyIt], *myGiNearHistoryDistanceImages[historyIt].image);
		myGraph.Bind(myEmitterHistory[historyIt], *myEmitterHistoryImages[historyIt].image);
		myGraph.Bind(myEmitterSurfaces[historyIt], *myEmitterSurfaceImages[historyIt].image);
		if (myVisibilityBuffer)
		{
			myGraph.Bind(myReflectionHistory[historyIt], *myReflectionHistoryImages[historyIt].image);
			myGraph.Bind(myReflectionSurface[historyIt], *myReflectionSurfaceImages[historyIt].image);
		}
		myGraph.Bind(myEmitterPixelSurfaces[historyIt], *myEmitterPixelSurfaceImages[historyIt].image);
		myGraph.Bind(myEmitterSpecular[historyIt], *myEmitterSpecularImages[historyIt].image);
	}
	for (size_t halfIt = 0; halfIt < myGiStaticVoxels.size(); halfIt++)
		myGraph.Bind(myGiStaticVoxels[halfIt], myGiStaticVoxelBuffers[halfIt]);
	myGraph.Bind(myEmitterReservoirs, myEmitterReservoirBuffer);
	myGraph.Bind(myEmitterCausticCells, myEmitterCausticCellBuffer);

	// the indirect draws' commands, written as the passes record them (the frame index's previous use of them is done)
	myDrawStream = &myDrawStreams[frame.frameIndex];
	// the whole frame's gpu time too, in the passes' timing group (where a backend doesn't time every pass, see
	// GpuProfiler::Collect, it still times the frame: its two timestamps are outside every pass)
	static constexpr SourceLocationData kFrameLocation = SOURCE_LOCATION_DATA(frame);
	GpuProfiler::Scope frameScope;
	if (auto* profiler = inputs.graphicsQueue->GetProfiler())
		frameScope = profiler->Begin(queues.Graphics(), "Frame", kFrameLocation, myGraph.GetTimingGroup(), PipelineStage::kTopOfPipe);
	myMissingGraphicsPipelineCountThisFrame.store(0, std::memory_order_relaxed);
	// (the compute queue's passes on the graphics queue while the BVHs' traversals, of much local memory, run where the
	// device can't run that beside the other queue's work: DeviceLimits::asyncLargeLocalMemory)
	// on the executor's threads too, the passes recording at once (see FrameGraph::Execute)
	myGraph.Execute(
		queues, inputs.graphicsQueue->GetProfiler(), computeProfiler, myAsyncLargeLocalMemory || inputs.hardwareRayQueries, inputs.executor);
	// (in the graphics queue's open command buffer, after the graph's: see FrameQueues)
	frameScope.End(queues.Graphics());
	myDrawStream->End();
	myDrawStream = nullptr;
	// the passes' missing graphics pipelines (see RequestDrawListPipelines), for the ui's progress
	{
		auto missing = myMissingGraphicsPipelineCountThisFrame.load(std::memory_order_relaxed);
		myMissingGraphicsPipelineCount.store(missing, std::memory_order_relaxed);
		myMissingGraphicsPipelinePeak.store(
			missing == 0 ? 0 : std::max(myMissingGraphicsPipelinePeak.load(std::memory_order_relaxed), missing), std::memory_order_relaxed);
	}

	myFrame = {};
}

uint32_t Renderer::InternalModelStillFrameCount(const FrameInputs& frame) const noexcept
{
	if (frame.model == nullptr)
		return 0;
	return frame.model->Moves() ? myModelStillFrameCount : 0xFFFFU;
}

DrawList& Renderer::InternalList(ListId list) noexcept
{
	switch (list)
	{
	case ListId::kMain:
		return myDrawLists[0];
	case ListId::kMainTransmissive:
		return myDrawLists[1];
	case ListId::kShadow:
		return myShadowDrawList;
	case ListId::kScatter:
		return myScatterDrawList;
	case ListId::kScatterBack:
	case ListId::kCount:
		break;
	}
	return myScatterBackDrawList;
}

void Renderer::InternalCreate(GrowingBuffers& buffers, Device& device, size_t capacity)
{
	for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
	{
		buffers.buffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} {}", buffers.name, frameIt)),
			capacity * buffers.elementSize,
			buffers.usage,
			buffers.memory});
		buffers.capacities.push_back(capacity);
	}
}

Buffer& Renderer::InternalReserve(GrowingBuffers& buffers, Pipeline& pipeline, uint16_t frameIndex, size_t count)
{
	if (count > buffers.capacities[frameIndex])
	{
		auto capacity = std::bit_ceil(count);
		auto& device = pipeline.GetDevice();
		const auto mainLayout = pipeline.GetLayoutHandle("Main");
		Buffer grown(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("{} {}", buffers.name, frameIndex)),
			capacity * buffers.elementSize,
			buffers.usage,
			buffers.memory});
		pipeline.SetDescriptorData(
			mainLayout, buffers.binding, BufferBinding{.buffer = grown, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, frameIndex);
		myRetiredBuffers.emplace_back(myFrameCount, std::exchange(buffers.buffers[frameIndex], std::move(grown)));
		buffers.capacities[frameIndex] = capacity;
	}
	return buffers.buffers[frameIndex];
}

bool Renderer::InternalCullsOnGpu(ListId /*list*/, const FrameInputs& /*frame*/) const noexcept
{
	return myGpuCulling;
}

namespace renderer
{

// a main view's viewport: its grid cell, letterboxed to its camera's aspect ratio (FrameInputs::viewports)
[[nodiscard]] Viewport ViewportOf(const FrameInputs& inputs, Extent2d extent, uint32_t view)
{
	uint32_t deltaX = extent.width / std::max(inputs.grid.x, 1U);
	uint32_t deltaY = extent.height / std::max(inputs.grid.y, 1U);
	auto x = static_cast<int32_t>((view % inputs.grid.x) * deltaX);
	auto y = static_cast<int32_t>((view / inputs.grid.x) * deltaY);
	auto width = deltaX;
	auto height = deltaY;
	if (view < inputs.viewports.size() && inputs.viewports[view].width > 0 && inputs.viewports[view].height > 0)
	{
		x = inputs.viewports[view].x;
		y = inputs.viewports[view].y;
		width = inputs.viewports[view].width;
		height = inputs.viewports[view].height;
	}
	return Viewport{
		.x = static_cast<float>(x),
		.y = static_cast<float>(y),
		.width = static_cast<float>(width),
		.height = static_cast<float>(height),
		.minDepth = 0.0F,
		.maxDepth = 1.0F};
}

} // namespace renderer

void Renderer::InternalPlanShadowCache(const FrameInputs& frame)
{
	ZoneScopedN("Renderer::planShadowCache");

	// a view keeps its tile where the last frame had the same view (bytewise: view projection, tile, texel size) in it,
	// drawn from the same model and shadow draws, while the atlas holds what that frame left (see
	// FrameGraph::IsPersistentValid), unless something that moves is in its frustum (and moved: not where the model is
	// still, FrameInputs::modelStill: by the draws' may move alone, a paused animation's views were drawn every frame, and
	// their caustics traced, IridescentDishWithOlives' 1.27 ms a frame). the plan lays its views out the same while nothing
	// changes, so views are compared by their place in it: one moved elsewhere is drawn again. the transmittance's tiles
	// go with them (its transmissive draws the same, and moving ones count)
	// and none where the last frame cleared its tiles rather than drawing them, its pipelines still being made (the
	// shadow passes' and the transmittance's, see shadowDraws): those views were cached as drawn and kept empty for as
	// long as nothing changed, a still view's shadows missing from its first frames on (ShadowScene's softbox light, lit by
	// neutral.hdr, at 8 frames and at 120: found by the traced shadows against their reference, 2026-11-11)
	auto viewCount = myShadowPlan.views.size();
	myShadowViewKept.assign(viewCount, 0);
	bool transmittance = !myShadowTransmittanceList.Empty();
	bool stale = myShadowCacheStale.exchange(false, std::memory_order_relaxed);
	if (myShadowCacheOn && !stale && myGraph.IsPersistentValid(myShadowAtlas) && frame.model == myShadowCachedModel &&
		myShadowDrawList.items.size() == myShadowCachedDrawCount &&
		myShadowTransmittanceList.items.size() == myShadowCachedTransmittanceCount && myCausticsThisFrame == myShadowCachedCaustics &&
		(!transmittance || myGraph.IsPersistentValid(myShadowTransmittance)))
	{
		for (size_t viewIt = 0; viewIt < std::min(viewCount, myShadowCachedViews.size()); viewIt++)
		{
			const auto& view = myShadowPlan.views[viewIt];
			if (std::memcmp(&view, &myShadowCachedViews[viewIt], sizeof(ShadowData)) != 0)
				continue;
			auto frustum = Frustum::FromViewProjection(glm::make_mat4(&view.viewProjection[0][0]));
			auto inFrustum = [&frustum, still = frame.modelStill](const DrawItem& item)
			{ return item.moves && !still && !frustum.Excludes(item.bounds); };
			bool moving = std::ranges::any_of(myShadowDrawList.items, inFrustum) ||
						  std::ranges::any_of(myShadowTransmittanceList.items, inFrustum);
			myShadowViewKept[viewIt] = moving ? 0 : 1;
		}
	}
	myShadowCachedViews.assign(myShadowPlan.views.begin(), myShadowPlan.views.end());
	myShadowCachedModel = frame.model;
	myShadowCachedDrawCount = myShadowDrawList.items.size();
	myShadowCachedTransmittanceCount = myShadowTransmittanceList.items.size();
	myShadowCachedCaustics = myCausticsThisFrame;
}

void Renderer::InternalPlanCulling(Pipeline& pipeline, const FrameInputs& frame)
{
	ZoneScopedN("Renderer::planCulling");

	using namespace renderer;

	const auto mainLayout = pipeline.GetLayoutHandle("Main");

	myCullFirstJob.fill(kNoJob);
	myCullLateFirstJob.fill(kNoJob);
	myCullJobs.clear();
	myCullEarlyJobCount = 0;
	myCullCountCount = 0;
	myCullMaxCandidateCount = 0;
	myCullLateMaxCandidateCount = 0;
	myCullShadowLateMaxCandidateCount = 0;
	myCullShadowLateJobBase = 0;
	myCullShadowLateJobCount = 0;
	myCullMainLateJobBase = 0;
	const auto& mainList = InternalList(ListId::kMain);
	const auto& shadowList = InternalList(ListId::kShadow);
	myOcclusionThisFrame = myOcclusionCulling && frame.culling && !mainList.Empty();
	myShadowOcclusionThisFrame = myShadowOcclusionCulling && frame.culling && !shadowList.Empty() && !myShadowPlan.views.empty();
	auto disable = [this]
	{
		for (auto pass :
			 {myCullClearPass,
			  myCullPass,
			  myCullReprojectedPass,
			  myDepthReprojectClearPass,
			  myDepthReprojectPass,
			  myDepthPyramidReprojectedPass,
			  myDepthPyramidPass,
			  myCullLatePass,
			  myMainLatePass,
			  myDepthSavePass,
			  myShadowDepthPyramidPass,
			  myCullShadowsLatePass,
			  myShadowsLatePass})
			myGraph.SetEnabled(pass, false);
		myPreviousValid = false;
		myShadowOcclusionThisFrame = false;
	};
	bool anyOnGpu = false;
	for (uint8_t listIt = 0; listIt < std::to_underlying(ListId::kCount); listIt++)
		anyOnGpu |= InternalCullsOnGpu(static_cast<ListId>(listIt), frame) && !InternalList(static_cast<ListId>(listIt)).Empty();
	if (!anyOnGpu)
	{
		myOcclusionThisFrame = false;
		disable();
		return;
	}

	// the views: the main views', then the shadow views' frustums (all zeros, which culls nothing, without culling), and
	// the main views' view projections and viewports, for occlusion
	uint32_t mainViewCount = frame.grid.x * frame.grid.y;
	ENSUREF(mainViewCount <= SHADER_TYPES_SPLIT_VIEW_COUNT, "{} views, more than split screen's {} (SHADER_TYPES_SPLIT_VIEW_COUNT: each its own exposure)", mainViewCount, SHADER_TYPES_SPLIT_VIEW_COUNT);
	std::vector<CullView> views(mainViewCount + myShadowPlan.views.size());
	auto setView = [&views](size_t view, const glm::mat4& viewProjection)
	{
		auto frustum = Frustum::FromViewProjection(viewProjection);
		for (size_t planeIt = 0; planeIt < frustum.planes.size(); planeIt++)
			std::ranges::copy(std::span(glm::value_ptr(frustum.planes[planeIt]), 4), views[view].planes[planeIt]);
		std::ranges::copy(std::span(glm::value_ptr(viewProjection), 16), &views[view].viewProjection[0][0]);
	};
	if (frame.culling)
	{
		auto extent = myGraph.GetExtent();
		for (uint32_t viewIt = 0; viewIt < mainViewCount && viewIt < frame.viewProjections.size(); viewIt++)
		{
			setView(viewIt, frame.viewProjections[viewIt]);
			auto viewport = ViewportOf(frame, extent, viewIt);
			views[viewIt].viewport[0] = viewport.x;
			views[viewIt].viewport[1] = viewport.y;
			views[viewIt].viewport[2] = viewport.width;
			views[viewIt].viewport[3] = viewport.height;
			views[viewIt].occlusion = myOcclusionThisFrame ? 1U : 0U;
			views[viewIt].pyramid = 0;
			views[viewIt].maxLevel = SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT;
			if (myPreviousValid && myPreviousViewports.size() == mainViewCount)
			{
				const auto& previous = myPreviousViewports[viewIt];
				views[viewIt].previousValid = 1;
				std::ranges::copy(
					std::span(glm::value_ptr(myPreviousInverseViewProjections[viewIt]), 16), &views[viewIt].previousInverseViewProjection[0][0]);
				views[viewIt].previousViewport[0] = previous.x;
				views[viewIt].previousViewport[1] = previous.y;
				views[viewIt].previousViewport[2] = previous.width;
				views[viewIt].previousViewport[3] = previous.height;
			}
		}
		// the shadow views in their tiles of the atlas, occluded by its pyramid: a tile of size s is one texel at level
		// log2(s) - 1 (level 0 is half the atlas), aligned (see shadows::Plan), so no coarser level is read
		for (size_t viewIt = 0; viewIt < myShadowPlan.views.size(); viewIt++)
		{
			auto& view = views[mainViewCount + viewIt];
			setView(mainViewCount + viewIt, glm::make_mat4(&myShadowPlan.views[viewIt].viewProjection[0][0]));
			const auto& tile = myShadowPlan.tiles[viewIt];
			ENSURE(std::has_single_bit(tile.size) && tile.x % tile.size == 0 && tile.y % tile.size == 0);
			view.viewport[0] = static_cast<float>(tile.x);
			view.viewport[1] = static_cast<float>(tile.y);
			view.viewport[2] = static_cast<float>(tile.size);
			view.viewport[3] = static_cast<float>(tile.size);
			view.occlusion = myShadowOcclusionThisFrame ? 1U : 0U;
			view.pyramid = 1;
			view.maxLevel = static_cast<uint32_t>(std::bit_width(tile.size)) - 2;
		}
	}

	// the candidates, list after list, and a job per list and view: the Cull pass's first, then the Cull Late pass's
	std::vector<CullCandidate> candidates;
	std::array<uint32_t, std::to_underlying(ListId::kCount)> candidateBases{};
	for (uint8_t listIt = 0; listIt < std::to_underlying(ListId::kCount); listIt++)
	{
		auto listId = static_cast<ListId>(listIt);
		const auto& list = InternalList(listId);
		candidateBases[listIt] = static_cast<uint32_t>(candidates.size());
		if (list.Empty() || !InternalCullsOnGpu(listId, frame))
			continue;
		for (uint32_t runIt = 0; runIt < list.runs.size(); runIt++)
		{
			const auto& run = list.runs[runIt];
			for (uint32_t itemIt = run.first; itemIt < run.first + run.count; itemIt++)
			{
				const auto& item = list.items[itemIt];
				const auto& min = item.bounds.GetMin();
				const auto& max = item.bounds.GetMax();
				candidates.push_back(CullCandidate{
					.boundsMin = {min.x, min.y, min.z, item.cullable ? 1.0F : 0.0F},
					.boundsMax = {max.x, max.y, max.z, 0.0F},
					.record = item.record,
					.indexCount = item.indexCount,
					.instanceCount = item.instanceCount,
					.firstIndex = item.firstIndex,
					.run = runIt,
					.runFirst = run.first,
					.late = item.variant.fragmentShader == std::to_underlying(MainFragmentShader::kTransparent) ? 1U : 0U});
			}
		}
	}

	uint32_t commandCount = 0;
	// the visibility per draw and view, kept from frame to frame: the main views', first, so that its place holds as long
	// as the main list's draws and the views do, then the shadow views'
	bool mainVisibility = myOcclusionThisFrame && myOcclusionMode != OcclusionMode::kReprojected;
	auto shadowVisibilityBase = mainVisibility ? static_cast<uint32_t>(mainList.items.size()) * mainViewCount : 0U;
	auto visibilityCount =
		shadowVisibilityBase +
		(myShadowOcclusionThisFrame ? static_cast<uint32_t>(shadowList.items.size() * myShadowPlan.views.size()) : 0U);
	// a list's jobs, a job per view, of the Cull pass (before the shadows and the main pass), the Cull Shadows Late pass or
	// the Cull Late pass (after the main pass)
	enum class JobSet : uint8_t
	{
		kEarly,
		kShadowLate,
		kMainLate,
	};
	auto addJobs = [&](ListId listId, uint32_t kind, uint32_t visibilityBase, JobSet set = JobSet::kEarly)
	{
		bool late = set != JobSet::kEarly;
		auto& maxCandidateCount = set == JobSet::kEarly		  ? myCullMaxCandidateCount
								  : set == JobSet::kShadowLate ? myCullShadowLateMaxCandidateCount
															   : myCullLateMaxCandidateCount;
		const auto& list = InternalList(listId);
		auto listIt = std::to_underlying(listId);
		bool shadow = listId == ListId::kShadow;
		auto firstView = shadow ? mainViewCount : 0U;
		auto viewCount = shadow ? static_cast<uint32_t>(myShadowPlan.views.size()) : mainViewCount;
		auto itemCount = static_cast<uint32_t>(list.items.size());
		(late ? myCullLateFirstJob : myCullFirstJob)[listIt] = static_cast<uint32_t>(myCullJobs.size());
		for (uint32_t viewIt = 0; viewIt < viewCount; viewIt++)
		{
			myCullJobs.push_back(CullJob{
				.candidateBase = candidateBases[listIt],
				.candidateCount = itemCount,
				.view = firstView + viewIt,
				.commandBase = commandCount,
				.countBase = myCullCountCount,
				.kind = kind,
				.visibilityBase = visibilityBase + viewIt * itemCount,
				.compact = myCountEmulated ? 0U : 1U,
				.statistics = shadow ? SHADER_TYPES_CULL_STATISTIC_SHADOW : SHADER_TYPES_CULL_STATISTIC_MAIN});
			commandCount += itemCount;
			myCullCountCount += static_cast<uint32_t>(list.runs.size());
		}
		maxCandidateCount = std::max(maxCandidateCount, itemCount);
	};
	auto onGpu = [&](ListId listId) { return !InternalList(listId).Empty() && InternalCullsOnGpu(listId, frame); };
	for (uint8_t listIt = 0; listIt < std::to_underlying(ListId::kCount); listIt++)
	{
		auto listId = static_cast<ListId>(listIt);
		if (!onGpu(listId))
			continue;
		// what the culling tests: each draw once per view it is drawn in
		{
			bool shadow = listId == ListId::kShadow;
			auto viewCount = shadow ? myShadowPlan.views.size() : mainViewCount;
			auto group = shadow ? SHADER_TYPES_CULL_STATISTIC_SHADOW : SHADER_TYPES_CULL_STATISTIC_MAIN;
			const auto& list = InternalList(listId);
			myFrameStatisticsThisFrame.testedDraws[group] += list.items.size() * viewCount;
			for (const auto& item : list.items)
				myFrameStatisticsThisFrame.testedTriangles[group] += static_cast<uint64_t>(item.indexCount / 3) * item.instanceCount * viewCount;
		}
		if (myOcclusionThisFrame && listId == ListId::kMain)
		{
			// the main pass's first draws: two-phase, those seen last frame, by their visibility (kept from frame to frame:
			// the main list's comes first, so its place stays as long as its draws and the views do); reprojected, all it
			// draws, by the last frame's depth; hybrid, those that doesn't hide (marked in the visibility)
			switch (myOcclusionMode)
			{
			case OcclusionMode::kTwoPhase: addJobs(listId, SHADER_TYPES_CULL_JOB_EARLY, 0); break;
			case OcclusionMode::kReprojected: addJobs(listId, SHADER_TYPES_CULL_JOB_PYRAMID, 0); break;
			case OcclusionMode::kHybrid: addJobs(listId, SHADER_TYPES_CULL_JOB_HYBRID_EARLY, 0); break;
			}
			continue;
		}
		if (myShadowOcclusionThisFrame && listId == ListId::kShadow)
		{
			// the casters each shadow view saw last frame
			addJobs(listId, SHADER_TYPES_CULL_JOB_EARLY, shadowVisibilityBase);
			continue;
		}
		if (myOcclusionThisFrame && listId == ListId::kMainTransmissive)
		{
			if (myOcclusionMode == OcclusionMode::kReprojected)
				addJobs(listId, SHADER_TYPES_CULL_JOB_PYRAMID, 0);
			continue; // else after the pyramid of the main pass's depth
		}
		addJobs(listId, SHADER_TYPES_CULL_JOB_FRUSTUM, 0);
	}
	myCullEarlyJobCount = static_cast<uint32_t>(myCullJobs.size());
	myCullShadowLateJobBase = myCullEarlyJobCount;
	if (myShadowOcclusionThisFrame)
		addJobs(ListId::kShadow, SHADER_TYPES_CULL_JOB_LATE, shadowVisibilityBase, JobSet::kShadowLate);
	myCullShadowLateJobCount = static_cast<uint32_t>(myCullJobs.size()) - myCullShadowLateJobBase;
	myCullMainLateJobBase = static_cast<uint32_t>(myCullJobs.size());
	bool reprojected = myOcclusionThisFrame && myOcclusionMode != OcclusionMode::kTwoPhase;
	bool lateDraws = myOcclusionThisFrame && myOcclusionMode != OcclusionMode::kReprojected;
	if (lateDraws)
	{
		addJobs(ListId::kMain, myOcclusionMode == OcclusionMode::kHybrid ? SHADER_TYPES_CULL_JOB_HYBRID_LATE : SHADER_TYPES_CULL_JOB_LATE, 0, JobSet::kMainLate);
		if (onGpu(ListId::kMainTransmissive))
			addJobs(ListId::kMainTransmissive, SHADER_TYPES_CULL_JOB_PYRAMID, 0, JobSet::kMainLate);
	}
	ENSURE(myCullJobs.size() <= kCullJobCount && views.size() <= kCullViewCount);

	// written for the gpu to read once the frame's previous use of them is done (the caller waited for it). the
	// commands and counts grow with them (NodePerformanceTest's two encodings: 40000 draws a view), and the visibility
	// (whose contents a bigger buffer loses: every draw then waits for the pyramid, once)
	auto write = [](Buffer& buffer, std::span<const std::byte> bytes)
	{
		if (bytes.empty())
			return;
		auto memory = buffer.Map();
		std::ranges::copy(bytes, memory.begin());
		buffer.Flush(0, bytes.size());
		buffer.Unmap();
	};
	write(InternalReserve(myCullCandidates, pipeline, frame.frameIndex, candidates.size()), std::as_bytes(std::span(candidates)));
	write(myCullJobBuffers[frame.frameIndex], std::as_bytes(std::span(myCullJobs)));
	write(myCullViewBuffers[frame.frameIndex], std::as_bytes(std::span(views)));
	InternalReserve(myCullCommandBuffers, pipeline, frame.frameIndex, commandCount);
	InternalReserve(myCullCountBuffers, pipeline, frame.frameIndex, myCullCountCount);
	if (visibilityCount > myCullVisibilityCapacity)
	{
		myCullVisibilityCapacity = std::bit_ceil(static_cast<size_t>(visibilityCount));
		auto& device = pipeline.GetDevice();
		Buffer grown(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc("Cull Visibility"),
			myCullVisibilityCapacity * sizeof(uint32_t),
			BufferUsage::kStorage,
			MemoryProperty::kDeviceLocal});
		pipeline.SetDescriptorData(mainLayout, "gCullVisibility", BufferBinding{.buffer = grown, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		myRetiredBuffers.emplace_back(myFrameCount, std::exchange(myCullVisibilityBuffer, std::move(grown)));
	}

	myGraph.SetEnabled(myCullClearPass, myCullCountCount > 0 && !myCountEmulated);
	myGraph.SetEnabled(myCullPass, myCullEarlyJobCount > 0 && !reprojected);
	myGraph.SetEnabled(myCullReprojectedPass, myCullEarlyJobCount > 0 && reprojected);
	myGraph.SetEnabled(myDepthReprojectClearPass, reprojected);
	myGraph.SetEnabled(myDepthReprojectPass, reprojected && myPreviousValid);
	myGraph.SetEnabled(myDepthPyramidReprojectedPass, reprojected);
	myGraph.SetEnabled(myDepthPyramidPass, lateDraws);
	myGraph.SetEnabled(myCullLatePass, lateDraws);
	myGraph.SetEnabled(myPrepassLatePass, lateDraws);
	myGraph.SetEnabled(myMainLatePass, lateDraws);
	myGraph.SetEnabled(myDepthSavePass, reprojected);
	myGraph.SetEnabled(myShadowDepthPyramidPass, myShadowOcclusionThisFrame);
	myGraph.SetEnabled(myCullShadowsLatePass, myShadowOcclusionThisFrame);
	myGraph.SetEnabled(myShadowsLatePass, myShadowOcclusionThisFrame);

	// what the next frame reprojects: this frame's depth (once the Depth Save pass has run), from its views
	myPreviousValid = reprojected && frame.viewProjections.size() >= mainViewCount;
	myPreviousExtent = myGraph.GetExtent();
	myPreviousInverseViewProjections.clear();
	myPreviousViewports.clear();
	if (myPreviousValid)
		for (uint32_t viewIt = 0; viewIt < mainViewCount; viewIt++)
		{
			myPreviousInverseViewProjections.push_back(glm::inverse(frame.viewProjections[viewIt]));
			myPreviousViewports.push_back(ViewportOf(frame, myPreviousExtent, viewIt));
		}
}

std::optional<CulledDraws> Renderer::InternalCulledDraws(ListId list, uint32_t view, bool late) const
{
	// a list drawn by one pass has its jobs in one of the sets: the transmissive phase's are the Cull Late pass's, but for
	// one phase occlusion (after the pyramid of the main pass's depth)
	auto listIt = std::to_underlying(list);
	auto firstJob = late ? myCullLateFirstJob[listIt]
						 : (myCullFirstJob[listIt] != kNoJob || list != ListId::kMainTransmissive ? myCullFirstJob[listIt]
																								  : myCullLateFirstJob[listIt]);
	if (firstJob == kNoJob)
	{
		// the gpu culls it, so the cpu mustn't draw it as well
		ENSUREF(InternalList(list).Empty() || !InternalCullsOnGpu(list, *myFrame.inputs), "no cull job for a list the gpu culls");
		return std::nullopt;
	}
	ENSURE(firstJob + view < myCullJobs.size());
	const auto& job = myCullJobs[firstJob + view];
	auto frameIndex = myFrame.inputs->frameIndex;
	return CulledDraws{
		.commands = &myCullCommandBuffers.buffers[frameIndex],
		.counts = &myCullCountBuffers.buffers[frameIndex],
		.commandBase = job.commandBase,
		.countBase = job.countBase,
		.counted = job.compact != 0};
}

void Renderer::InternalReplaceBuffer(
	Buffer& buffer, Pipeline& pipeline, std::string_view name, std::string_view binding, size_t size, BufferUsage usage, uint32_t bindingIndex)
{
	auto& device = pipeline.GetDevice();
	Buffer replacement(BufferCreateDesc{
		device.CreateDeviceObjectCreateDesc(std::string(name)), std::max<size_t>(size, 16), usage, MemoryProperty::kDeviceLocal});
	if (!binding.empty())
		pipeline.SetDescriptorData(
			pipeline.GetLayoutHandle("Main"), binding, BufferBinding{.buffer = replacement, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, bindingIndex);
	myRetiredBuffers.emplace_back(myFrameCount, std::exchange(buffer, std::move(replacement)));
}

void Renderer::InternalReplaceGiVolumes(Pipeline& pipeline, const glm::uvec3& extent)
{
	auto& device = pipeline.GetDevice();
	const auto mainLayout = pipeline.GetLayoutHandle("Main");
	for (uint32_t volumeIt = 0; volumeIt < SHADER_TYPES_GI_VOLUME_COUNT; volumeIt++)
	{
		GiVolume volume;
		ImageCreateDesc desc{device.CreateDeviceObjectCreateDesc(std::format("GI Volume {}", volumeIt))};
		desc.extent = {.width = extent.x, .height = extent.y, .depth = extent.z};
		desc.format = Format::kR16G16B16A16Sfloat;
		desc.tiling = ImageTiling::kOptimal;
		desc.usageFlags = ImageUsage::kStorage | ImageUsage::kSampled | ImageUsage::kTransferDestination; // cleared by GI Clear
		desc.memoryFlags = MemoryProperty::kDeviceLocal;
		desc.imageAspectFlags = ImageAspect::kColor;
		desc.layout = ImageLayout::kUndefined;
		volume.image = std::make_unique<Image>(std::move(desc));
		volume.view = std::make_unique<ImageView>(ImageViewCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("GI Volume {} View", volumeIt)), *volume.image, Format::kR16G16B16A16Sfloat, ImageAspect::kColor});
		pipeline.SetDescriptorData(
			mainLayout, "gGiVolumes",
			ImageBinding{.sampler = {}, .imageView = *volume.view, .layout = ImageLayout::kGeneral},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			volumeIt);
		pipeline.SetDescriptorData(
			mainLayout, "gGiVolumeImages",
			ImageBinding{.sampler = {}, .imageView = *volume.view, .layout = ImageLayout::kGeneral},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
			volumeIt);
		if (myGiVolumeImages[volumeIt].image)
			myRetiredGiVolumes.emplace_back(myFrameCount, std::exchange(myGiVolumeImages[volumeIt], std::move(volume)));
		else
			myGiVolumeImages[volumeIt] = std::move(volume);
	}
}

void Renderer::InternalFitVolumes(Pipeline& pipeline, uint32_t viewCount)
{
	// the views' volumes stacked along z, as many as the frame has views (the shaders' AerialPerspectiveData::viewCount): a
	// split screen's four took three quarters of the bytes for nothing with one view, the fog's near volume's alone 300 MB
	viewCount = std::max(viewCount, 1U);
	if (viewCount == myVolumeViewCount)
		return;
	myVolumeViewCount = viewCount;
	auto& device = pipeline.GetDevice();
	const auto mainLayout = pipeline.GetLayoutHandle("Main");
	auto replace = [this, &device](AerialPerspectiveVolume& volume, std::string_view name, Extent3d extent, Format format)
	{
		ImageCreateDesc desc{device.CreateDeviceObjectCreateDesc(name)};
		desc.extent = extent;
		desc.format = format;
		desc.tiling = ImageTiling::kOptimal;
		desc.usageFlags = ImageUsage::kStorage | ImageUsage::kSampled;
		desc.memoryFlags = MemoryProperty::kDeviceLocal;
		desc.imageAspectFlags = ImageAspect::kColor;
		desc.layout = ImageLayout::kUndefined;
		AerialPerspectiveVolume made;
		made.image = std::make_unique<Image>(std::move(desc));
		made.view = std::make_unique<ImageView>(
			ImageViewCreateDesc{device.CreateDeviceObjectCreateDesc(std::format("{} View", name)), *made.image, format, ImageAspect::kColor});
		// (the replaced one kept until the frames in flight, whose descriptor sets name it, are done)
		if (volume.image)
			myRetiredVolumes.emplace_back(myFrameCount, std::exchange(volume, std::move(made)));
		else
			volume = std::move(made);
	};
	auto bind = [&pipeline, mainLayout](const AerialPerspectiveVolume& volume, std::string_view sampled, std::string_view storage, uint32_t index)
	{
		ImageBinding binding{.sampler = {}, .imageView = *volume.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, sampled, binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, index);
		pipeline.SetDescriptorData(mainLayout, storage, binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, index);
	};
	// the aerial perspective's light, transmittance and air light (in its coarser volume), and its history
	constexpr uint32_t kAirScale = SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE;
	static_assert(SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH % kAirScale == 0 && SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT % kAirScale == 0 &&
				  SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT % kAirScale == 0);
	const Extent3d volumeExtent{
		.width = SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, .height = SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT, .depth = SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT * viewCount};
	const Extent3d airExtent{
		.width = SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH / kAirScale,
		.height = SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT / kAirScale,
		.depth = SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT / kAirScale * viewCount};
	const std::array volumeExtents{volumeExtent, volumeExtent, airExtent};
	const std::array volumeFormats{myAerialPerspectiveLightFormat, Format::kR16G16B16A16Sfloat, myAerialPerspectiveLightFormat};
	for (uint32_t volumeIt = 0; volumeIt < myAerialPerspectiveImages.size(); volumeIt++)
	{
		auto& volume = myAerialPerspectiveImages[volumeIt];
		replace(volume, renderer::kAerialPerspectiveNames[volumeIt], volumeExtents[volumeIt], volumeFormats[volumeIt]);
		ImageBinding binding{.sampler = {}, .imageView = *volume.view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, "gAerialPerspective", binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, volumeIt);
	}
	for (auto [volumeIt, name, index] : {std::tuple{0U, "gAerialPerspectiveLightImages", 0U}, std::tuple{1U, "gAerialPerspectiveTransmittanceImage", 0U}, std::tuple{2U, "gAerialPerspectiveLightImages", 1U}})
	{
		ImageBinding binding{.sampler = {}, .imageView = *myAerialPerspectiveImages[volumeIt].view, .layout = ImageLayout::kGeneral};
		pipeline.SetDescriptorData(mainLayout, name, binding, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, index);
	}
	for (uint32_t historyIt = 0; historyIt < myAerialPerspectiveHistoryImages.size(); historyIt++)
	{
		replace(
			myAerialPerspectiveHistoryImages[historyIt],
			std::format("Aerial Perspective History {}", historyIt),
			{.width = SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, .height = SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT, .depth = SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT * viewCount},
			Format::kR16G16B16A16Sfloat);
		bind(myAerialPerspectiveHistoryImages[historyIt], "gAerialPerspectiveHistory", "gAerialPerspectiveHistoryImages", historyIt);
	}
	// the fog's near volume and its cells, as large as the highest quality's (environment::kFogQualities: the first cells
	// each way of them in use, see AerialPerspectiveData::fogVolumeSize)
	const Extent3d fogExtent{.width = SHADER_TYPES_FOG_VOLUME_WIDTH, .height = SHADER_TYPES_FOG_VOLUME_HEIGHT, .depth = SHADER_TYPES_FOG_VOLUME_SLICE_COUNT * viewCount};
	replace(myFogVolumeImage, "Fog Volume", fogExtent, Format::kR16G16B16A16Sfloat);
	bind(myFogVolumeImage, "gFogVolume", "gFogVolumeImage", 0);
	for (uint32_t cellsIt = 0; cellsIt < myFogScatteringImages.size(); cellsIt++)
	{
		replace(myFogScatteringImages[cellsIt], std::format("Fog Scattering {}", cellsIt), fogExtent, Format::kR16G16B16A16Sfloat);
		bind(myFogScatteringImages[cellsIt], "gFogScattering", "gFogScatteringImages", cellsIt);
	}
	// (none of it holds a history)
	myAerialPerspectiveHistoryValid = false;
	myFogHistoryValid = false;
}

void Renderer::InternalPlanGi(Pipeline& pipeline, const FrameInputs& frame)
{
	ZoneScopedN("Renderer::planGi");

	using namespace renderer;

	const auto mainLayout = pipeline.GetLayoutHandle("Main");

	myGiSurfaceCacheOn = frame.indirectLighting && frame.giSurfaceCache;
	myGiCacheWarming = false;

	const auto& mainList = InternalList(ListId::kMain);
	bool enabled = frame.indirectLighting && frame.model != nullptr && !mainList.Empty();
	auto write = [](Buffer& buffer, std::span<const std::byte> bytes)
	{
		if (bytes.empty())
			return;
		auto memory = buffer.Map();
		std::ranges::copy(bytes, memory.begin());
		buffer.Flush(0, bytes.size());
		buffer.Unmap();
	};
	for (auto pass : {myGiClearPass, myGiShiftPass, myGiVoxelizePass, myGiKeepPass, myGiLightStaticPass, myGiRestorePass, myGiVoxelizeMovingPass, myGiCacheGrowPass, myGiPass})
		myGraph.SetEnabled(pass, enabled);
	myGraph.SetEnabled(myGiSeenPass, enabled && frame.giSurfaceCache);
	// the world cache (docs/world-cache-plan.md) where it is on: its samples are the surface cache's rays'
	for (auto pass : {myGiWorldClearPass, myGiWorldFoldPass})
		myGraph.SetEnabled(pass, enabled && frame.giSurfaceCache && myGiWorldOn);
	// the near field (see GiData::nearReach), where the rays trace the model's BVHs
	bool hasBvh = frame.model != nullptr && frame.model->HasBvh();
	// the final gather (see GiData::nearGather): the near field's passes, whether or not the near field is on, their rays
	// as far as they go. a switch starts the frames over: the history's light is the other's
	bool gather = enabled && frame.giGather && frame.traceTriangles && hasBvh;
	if (gather != myGiGatherOn)
	{
		myGiGatherOn = gather;
		myGiNearHistoryValid = false;
	}
	// the path traced reference (SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE, see GiNearPath): while its view shows, the
	// near field's passes hold its samples in the rays' place, one at every pixel, unfiltered and averaged over the
	// frames the view holds still. a switch starts the frames over
	bool reference = enabled && frame.traceTriangles && hasBvh && frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE;
	if (reference != myGiPathReferenceOn)
	{
		myGiPathReferenceOn = reference;
		myGiNearHistoryValid = false;
	}
	myGiNearOn = enabled && frame.traceTriangles && hasBvh && (myGiGatherOn || reference || (frame.giNearField && myGiNearReach > 0.0F));
	// every how many pixels its rays are traced (FrameInputs::giNearStride, the gather's FrameInputs::giGatherStride): a
	// change starts the frames over, their history being laid out on the traced pixels
	if (uint32_t stride = reference      ? 1U
						  : myGiGatherOn ? (frame.giGatherStride == 1 ? 1U : frame.giGatherStride == 4 ? 4U : 2U)
										 : (frame.giNearStride == 4 ? 4U : 2U);
		stride != myGiNearStride)
	{
		myGiNearStride = stride;
		myGiNearHistoryValid = false;
	}
	for (auto pass : {myGiNearPass, myGiNearXPass, myGiNearYPass})
		myGraph.SetEnabled(pass, myGiNearOn);
	// (the filter's guide with the final gather alone: the path traced reference's samples pass through unfiltered. the
	// filter takes the last frame's where that frame kept one and the history holds it, the same view at the same size:
	// see GiData::nearGather)
	bool guideKept = myGiNearOn && myGiGatherOn && myGiGatherGuided && !reference;
	bool guideKnown = guideKept && myGiNearGuideKept && myGiNearHistoryValid && myGraph.IsPersistentValid(myGiNearGuide);
	myGiNearGuideKept = guideKept;
	// (its rays resampled with the final gather alone, at a stride of 2 or 4, which the reservoirs' images cover, and
	// from the last frame's reservoirs where it kept them, the same view at the same size: see GiNearRestir)
	bool restirKept = myGiNearOn && myGiGatherOn && myGiGatherRestir && !reference && myGiNearStride >= 2;
	bool restirKnown = restirKept && myGiNearRestirKept && myGiNearHistoryValid && myGraph.IsPersistentValid(myGiNearReservoir[0]);
	myGiNearRestirKept = restirKept;
	myGraph.SetEnabled(myGiNearReusePass, restirKept);
	// the lookups' sides, where the surface cache's entries are anchored (its rays trace the model's BVHs: see
	// GiCacheAnchored), whose apexes the voxels' marks are of
	// (not with the final gather, whose pixels read no voxels around them: the few it knows nothing of take the lookup
	// without sides)
	myGiSidesOn = enabled && frame.giSurfaceCache && frame.traceTriangles && hasBvh && !myGiGatherOn;
	myGraph.SetEnabled(myGiSidesPass, myGiSidesOn);
	// and kept over frames: last frame's count if the pass ran then (at this size: Resize clears it)
	myGiSidesKeptFrameCount = myGiSidesHistoryValid && myGiSidesOn ? myGiSidesKeepFrameCount : 0;
	myGiSidesHistoryValid = myGiSidesOn;
	if (myGiSidesOn)
		myGiSidesFrame++;
	// and over frames: last frame's history counts if the frames are on and it ran then (at this size: Resize clears it),
	// else this frame's rays alone start it over. the pass runs with the near field whether or not (the frame's alone:
	// blended by 1), since the main pass upsamples its traced pixels' surfaces
	myGiNearTemporalOn = myGiNearOn && (frame.giNearTemporal || reference);
	myGraph.SetEnabled(myGiNearTemporalPass, myGiNearOn);
	myGiNearFrameBlend = myGiNearHistoryValid && myGiNearTemporalOn ? myGiNearBlend : 1.0F;
	myGiNearHistoryValid = myGiNearTemporalOn;
	if (myGiNearOn)
		myGiNearFrame++;
	if (!enabled)
	{
		std::array<GiData, SHADER_TYPES_GI_CLIP_COUNT> data{};
		write(myGiDataBuffers[frame.frameIndex], std::as_bytes(std::span(data)));
		myGiModel = nullptr;
		// (the lights aren't followed without it)
		myLightStillFrameCount = renderer::kCloudShadowWindowMost;
		return;
	}
	// the static voxels are lit again when the lights change (any of them: the environment's rotation turns its dominant
	// lights, which are among them), and the fog they come through, and when the emissive surfaces start or stop lighting
	myGiEmittersToggled = myGiEmittersLit != myEmittersOn;
	auto fog = renderer::FogData(frame);
	// (and the clouds they come through, when their settings change: a change of the sun's light the lights don't show,
	// gradual as the sun's own turning is, below)
	auto cloudShadow = renderer::GiCloudShadow(frame);
	bool cloudShadowChanged = cloudShadow != myGiCloudShadow;
	// and as the wind takes their shadow over the scene, by how much it changes there (myCloudShadowRate: none under a
	// thick overcast or a clear sky, whose light the drift doesn't change): the static voxels are lit again each time
	// it has changed by kCloudShadowRelightChange since they were, the world cache's window holds no more updates than
	// it takes to change by kCloudShadowFollowChange, and the surface cache's entries and the near field's pixels each
	// follow the shadow at their own place (CloudShadowFrames). by the drift itself, every 5 m of it a change of the
	// lights, the lighting followed for as long as there was wind, an overcast's too: the cache's means of 64 samples
	// everywhere, the reflections' and the near field's histories their moving ones (the user's report: sparkling
	// reflections along Bistro's street under a 0.98 coverage, still with the wind at 0)
	myGiCloudWindow = renderer::CloudShadowWindow(myCloudShadowRate);
	myGiCloudShadowChange = myCloudShadowRate > 0.0F ? myGiCloudShadowChange + myCloudShadowRate : 0.0F;
	myGiCloudRelight = myGiCloudShadowChange >= renderer::kCloudShadowRelightChange;
	if (myGiCloudRelight)
		myGiCloudShadowChange = 0.0F;
	myGiLightsChanged = frame.lights.size() != myGiLights.size() || !std::ranges::equal(std::as_bytes(frame.lights), std::as_bytes(std::span(myGiLights))) ||
						fog != myGiFog || myGiEmittersLit != myEmittersOn || cloudShadowChanged;
	// a change is gradual where the same lights only turned and dimmed a little (the sky's sun as the time of day
	// advances, drawn again every 0.05 degrees): the surface cache then keeps what it has and follows them, sampling as
	// where something moves (at most 32 samples, see GiCacheUpdate), for kGiLightsFollowFrameCount frames after the
	// last change, rather than starting over every frame (one ray a voxel, never accumulated)
	myGiLightsGradual = myGiLightsChanged && frame.lights.size() == myGiLights.size() && fog == myGiFog && myGiEmittersLit == myEmittersOn &&
						std::ranges::all_of(
							std::views::iota(size_t{0}, frame.lights.size()),
							[&frame, this](size_t lightIt)
							{
								constexpr float kTurnDegrees = 2.0F;
								constexpr float kDimRatio = 1.25F;
								const auto& now = frame.lights[lightIt];
								const auto& last = myGiLights[lightIt];
								auto luminance = [](const LightData& light)
								{ return (0.2126F * light.intensity[0]) + (0.7152F * light.intensity[1]) + (0.0722F * light.intensity[2]); };
								float ratio = (luminance(now) + 1e-6F) / (luminance(last) + 1e-6F);
								return now.type == last.type && std::ranges::equal(now.positionRange, last.positionRange) && now.size == last.size &&
									   glm::dot(glm::make_vec3(now.direction), glm::make_vec3(last.direction)) >= core::Cos(glm::radians(kTurnDegrees)) &&
									   ratio <= kDimRatio && ratio >= 1.0F / kDimRatio;
							});
	// how many samples the cache's means are of while it follows the lights: as many frames as the lights take to turn
	// kFollowTurnDegrees or to dim by kFollowDimRatio, by this change and the frames since the last one (the sun is drawn
	// again every 0.05 degrees, 12 frames at 60 times real time: 480 samples there, 48 at 600 times), at least 32, which is
	// what a change after the lights stood still takes (its pace isn't known: see below). it was 32 whatever the pace: once the rays'
	// hits took the sun's light at the hit (GiHitLit), sharper than a voxel's, Sponza's corridor at 60 times real time
	// changed by a seventh of its light from one second to the next, in patches half a metre wide (a twentieth before)
	if (myGiLightsGradual)
	{
		constexpr float kFollowTurnDegrees = 2.0F;
		constexpr float kFollowDimRatio = 1.1F;
		float turn = 0.0F;
		float dim = 0.0F;
		for (size_t lightIt = 0; lightIt < frame.lights.size(); lightIt++)
		{
			const auto& now = frame.lights[lightIt];
			const auto& last = myGiLights[lightIt];
			auto luminance = [](const LightData& light)
			{ return (0.2126F * light.intensity[0]) + (0.7152F * light.intensity[1]) + (0.0722F * light.intensity[2]); };
			// (the angle by the cross product: the dot product of directions this close is 1 to a float's last digits)
			turn = std::max(turn, glm::degrees(glm::length(glm::cross(glm::make_vec3(now.direction), glm::make_vec3(last.direction)))));
			dim = std::max(dim, std::abs(core::Log2((luminance(now) + 1e-6F) / (luminance(last) + 1e-6F))));
		}
		float frames = static_cast<float>(myGiLightsStillFrames + 1);
		float window = 65535.0F;
		// (the clouds' settings: the cache's means over about a second while they change)
		constexpr float kCloudShadowFollowSampleCount = 64.0F;
		if (cloudShadowChanged)
			window = kCloudShadowFollowSampleCount;
		if (turn > 0.0F)
			window = std::min(window, kFollowTurnDegrees * frames / turn);
		if (dim > 0.0F)
			window = std::min(window, core::Log2(kFollowDimRatio) * frames / dim);
		// (a change after the lights stood still: 32, its pace not being known, unless the step itself is a small share,
		// kFollowStepShare, of what the cache follows them over: then by the frames it took to come. the sky's sun at
		// real time is drawn again every 12 seconds, a fortieth of the turn: taken as a change of unknown pace, each cut
		// the cache's means to 32 samples and held the still histories at their moving lengths for a second, a burst
		// of noise every 12 seconds; the user's report, Advance Time at 1x)
		constexpr float kFollowStepShare = 0.125F;
		bool slight = !cloudShadowChanged && turn <= kFollowTurnDegrees * kFollowStepShare && dim <= core::Log2(kFollowDimRatio) * kFollowStepShare;
		myGiLightsFollowSampleCount = myGiLightsFollowFrames > 0 || slight ? std::max(static_cast<uint32_t>(window), 32U) : 32U;
	}
	myGiLightsStillFrames = myGiLightsChanged ? 0 : myGiLightsStillFrames + 1;
	if (myGiLightsGradual)
		myGiLightsFollowFrames = kGiLightsFollowFrameCount;
	else if (myGiLightsChanged)
		myGiLightsFollowFrames = 0;
	else if (myGiLightsFollowFrames > 0)
		myGiLightsFollowFrames--;
	if (myGiLightsChanged)
	{
		myGiLights.assign(frame.lights.begin(), frame.lights.end());
		myGiFog = fog;
		myGiCloudShadow = cloudShadow;
	}
	// the frames over which the scene's light is as good as still, for the histories that hold it while nothing else
	// changes (the reflections' and the rough glass's still ones, the near field's): none on a change that isn't
	// gradual; while the lights are followed, as many as they take to turn or dim by what the cache follows them over
	// (myGiLightsFollowSampleCount: 32 at a first change, whose pace isn't known). a history is still where its
	// frames are half of these or fewer. not by the clouds' shadow's drift: giving way to it where it changed fast
	// about the eye, they sparkled each time a cloud's edge came by in a time lapse, the reflections above all (the
	// user's report), where held they trail it by a second at most. by whether the lights were followed
	// at all, the sky's time advancing at 60 times real time (the sun a quarter of a degree a second, drawn again
	// every 12 frames) held them at their moving lengths, the reflections' 24 frames clamped for 64: as noisy as with
	// the view moving (the user's report: the sparkle of the clouds' drift back with Advance Time)
	myLightStillFrameCount =
		myGiLightsChanged && !myGiLightsGradual ? 0U : (myGiLightsFollowFrames > 0 ? myGiLightsFollowSampleCount : renderer::kCloudShadowWindowMost);
	myGiEmittersLit = myEmittersOn;

	// the clipmap, made again (and voxelized) when the model, its bounds or its draws change; a clip that moves with the
	// camera is voxelized again. each view's eye (split screen's: each its own finer clips, see gi::MakeClipmap), and
	// toward what it looks at (the view's -z, as far as the last frame's pixels were, see FrameInputs::lookDistances)
	std::vector<gi::Eye> eyes;
	for (size_t viewIt = 0; viewIt < std::max<size_t>(std::min<size_t>(frame.cameras.size(), SHADER_TYPES_SPLIT_VIEW_COUNT), 1); viewIt++)
	{
		glm::mat4 cameraToWorld = glm::inverse(viewIt < frame.cameras.size() ? frame.cameras[viewIt].view : glm::mat4(1.0F));
		eyes.push_back(
			{.eye = glm::vec3(cameraToWorld[3]),
			 .look = -glm::normalize(glm::vec3(cameraToWorld[2])) * std::max(frame.lookDistances[viewIt], 0.0F)});
	}
	// (the first view's)
	if (!myGiEyePath.empty())
	{
		const auto& point = myGiEyePath[std::min(myGiEyePathNext++, myGiEyePath.size() - 1)];
		eyes.front().eye = point.eye;
		eyes.front().look = point.look.value_or(glm::vec3(0.0F));
	}
	if (myGiEyeLog)
		std::println("gi eye {},{},{},{},{},{}", eyes.front().eye.x, eyes.front().eye.y, eyes.front().eye.z, eyes.front().look.x, eyes.front().look.y, eyes.front().look.z);
	// another resolution: made again, as for another scene
	auto resolution = std::clamp<uint32_t>(frame.giResolution, gi::kMinResolution, gi::kMaxResolution);
	bool resolutionChanged = resolution != myGiResolution;
	myGiResolution = resolution;
	auto clipmap = gi::MakeClipmap(frame.casterBounds, eyes, myGiLookAhead, myGiResolution, myGiLevelCount, myGiProbeSpacing, myGiMaxVolumeSide);
	// and when split screen's views come or go (each its own clips), and when what the rays meet changes (the triangles
	// or the voxels: the probes keep their depth maps only for the voxels', see ComputeGiProbeUpdate)
	bool traceBvh = frame.traceTriangles && frame.model != nullptr && frame.model->HasBvh();
	bool changed = std::exchange(myGiRestart, false) || frame.model != myGiModel || frame.casterBounds.GetMin() != myGiBounds.GetMin() ||
				   frame.casterBounds.GetMax() != myGiBounds.GetMax() || mainList.items.size() != myGiItemCount || myGiRevoxelize || resolutionChanged ||
				   clipmap.clips.size() != myGiClipmap.clips.size() || traceBvh != myGiTraceBvh;
	// how far each clip moved, in voxels (whole probe cells, see gi::MakeClipmap): a voxel takes the one that was at its
	// place plus that. all of it is voxelized again when the scene changed, or when it moved by its size or more
	for (uint32_t clipIt = 0; clipIt < clipmap.clips.size(); clipIt++)
	{
		auto& jobs = myGiClipJobs[clipIt];
		const auto& data = clipmap.clips[clipIt].data;
		glm::ivec3 size(data.volumeSize[0], data.volumeSize[1], data.volumeSize[2]);
		jobs.scroll = size;
		if (!changed && clipIt < myGiClipmap.clips.size())
		{
			const auto& before = myGiClipmap.clips[clipIt].data.volumeOrigin;
			glm::vec3 moved = (glm::vec3(data.volumeOrigin[0], data.volumeOrigin[1], data.volumeOrigin[2]) - glm::vec3(before[0], before[1], before[2])) /
							  data.volumeOrigin[3];
			auto scroll = glm::ivec3(glm::round(moved));
			if (glm::all(glm::lessThan(glm::abs(scroll), size)))
				jobs.scroll = scroll;
		}
		jobs.voxelize = jobs.scroll != glm::ivec3(0);
		if (myGiEyeLog && jobs.voxelize)
			std::println("gi clip {} scrolled {},{},{}", clipIt, jobs.scroll.x, jobs.scroll.y, jobs.scroll.z);
	}
	if (changed)
	{
		myGiModel = frame.model;
		myGiBounds = frame.casterBounds;
		myGiItemCount = mainList.items.size();
		const auto& total = clipmap.total;
		const auto& previous = myGiClipmap.total;
		if (total.voxelCount != previous.voxelCount)
		{
			constexpr auto kVoxelUsage = BufferUsage::kStorage | BufferUsage::kTransferSource | BufferUsage::kTransferDestination;
			InternalReplaceBuffer(myGiVoxelBuffers[0], pipeline, "GI Voxels", "gGiVoxels", total.voxelCount * sizeof(GiVoxelSurface), kVoxelUsage);
			InternalReplaceBuffer(myGiVoxelBuffers[1], pipeline, "GI Voxel Emission", "gGiVoxelEmission", total.voxelCount * sizeof(GiVoxelEmission), kVoxelUsage);
			InternalReplaceBuffer(myGiStaticVoxelBuffers[0], pipeline, "GI Static Voxels", "gGiStaticVoxels", total.voxelCount * sizeof(GiVoxelSurface), kVoxelUsage);
			InternalReplaceBuffer(myGiStaticVoxelBuffers[1], pipeline, "GI Static Voxel Emission", "gGiStaticVoxelEmission", total.voxelCount * sizeof(GiVoxelEmission), kVoxelUsage);
			// which probes each voxel sees, in two halves as the probes (see GiData::visibilityFirst)
			InternalReplaceBuffer(
				myGiVisibilityBuffer, pipeline, "GI Visibility", "gGiVisibility", 2 * static_cast<uint64_t>(total.voxelCount) * sizeof(uint32_t), kVoxelUsage);
			// the voxels' radiance, a texel each in three buffers (see GiData::voxelFirst): one of three parts was past
			// maxStorageBufferRange where that is 128 MiB (lavapipe: 144 MiB at the default resolution)
			const size_t radianceSize = static_cast<size_t>(total.voxelCount) * 2 * sizeof(uint32_t);
			InternalReplaceBuffer(myGiRadianceBuffer, pipeline, "GI Radiance", "gGiRadiance", radianceSize);
			InternalReplaceBuffer(myGiDirectBuffer, pipeline, "GI Direct", "gGiDirect", radianceSize);
			InternalReplaceBuffer(myGiKeptBuffer, pipeline, "GI Kept", "gGiKept", radianceSize);
			InternalReplaceBuffer(myGiAheadBuffer, pipeline, "GI Ahead", "gGiAhead", static_cast<size_t>(total.voxelCount) * sizeof(uint32_t));
			const auto& size = clipmap.clips.front().data.volumeSize;
			InternalReplaceGiVolumes(
				pipeline, glm::uvec3(clipmap.clips.back().data.volumeImage[0], clipmap.clips.back().data.volumeImage[1], clipmap.clips.back().data.volumeImage[2]));
		}
		if (total.flagCount != previous.flagCount)
			InternalReplaceBuffer(myGiFlagBuffer, pipeline, "GI Flags", "gGiFlags", total.flagCount * SHADER_TYPES_GI_FLAG_WORD_COUNT * sizeof(uint32_t));
		// the probes' buffers in two halves (see GiData::probeFirst)
		if (total.probeCount != previous.probeCount)
		{
			InternalReplaceBuffer(myGiRayBuffer, pipeline, "GI Rays", "gGiRays", static_cast<uint64_t>(total.probeCount) * myGiRayCount * 2 * sizeof(uint32_t));
			InternalReplaceBuffer(
				myGiIrradianceBuffer, pipeline, "GI Irradiance", "gGiIrradiance", static_cast<uint64_t>(total.probeCount) * 6 * SHADER_TYPES_GI_IRRADIANCE_COUNT * 4 * sizeof(float));
			InternalReplaceBuffer(
				myGiProbeDepthBuffer,
				pipeline,
				"GI Probe Depth",
				"gGiProbeDepth",
				static_cast<uint64_t>(total.probeCount) * 2 * SHADER_TYPES_GI_DEPTH_SIDE * SHADER_TYPES_GI_DEPTH_SIDE * sizeof(uint32_t));
		}
		// nothing of the last frame's probes is kept, nor what the clips counted
		myGiReset = true;
		myGiClearBuffers = true;
		myGiClipsUpdated.fill(0);
		myGiClipProbeCounts.fill(0);
		myGiClipCacheBlockCounts.fill(0);
		myGiClipProbeVoxelCounts.fill(0);
	}
	ENSUREF(
		clipmap.total.voxelCount == myGiClipmap.total.voxelCount || changed,
		"the indirect lighting's clips changed their sizes without the scene changing");
	myGiClipmap = std::move(clipmap);
	// the surface cache's storage (see GiCachePopPage), only while it is on: a page for each block that holds entries and
	// was read lately, from a pool that starts at a thirty-second of the clipmap's blocks (all those near a surface were
	// three quarters of them at resolution 128 in Sponza's corridor, a third at 384) and grows to a quarter more than the
	// resolve counted wanting one (SHADER_TYPES_GI_STATISTIC_CACHE_BLOCKS), its pages copied over (the GI Cache Grow pass); the
	// filter's records likewise, for the blocks a lookup read (SHADER_TYPES_GI_STATISTIC_CACHE_ACTIVE_BLOCKS), from a sixty-fourth of
	// the clipmap's blocks, made anew (they last a frame). made for another clipmap, or when the cache is turned on, it
	// starts over (GiData::cacheInit). an entry for every voxel of every clip, as it was, took 6.4 GB at resolution 384;
	// a page for every block near a surface 1.1 GB; this, 0.3 GB
	if (myGiCacheGrowFree.IsValid())
	{
		for (auto& pages : myGiCacheGrowPages)
			myRetiredBuffers.emplace_back(myFrameCount, std::move(pages));
		myRetiredBuffers.emplace_back(myFrameCount, std::move(myGiCacheGrowFree));
	}
	myGiCacheInit = false;
	myGiCacheGrowFirst = 0;
	{
		constexpr auto kCacheUsage = BufferUsage::kStorage | BufferUsage::kTransferSource | BufferUsage::kTransferDestination;
		auto capacityFor = [](uint64_t count)
		{ return static_cast<uint32_t>((count * 5 / 4 + kGiCachePageStep) / kGiCachePageStep * kGiCachePageStep); };
		auto replace = [&](Buffer& buffer, std::string_view name, std::string_view binding, uint64_t size)
		{ InternalReplaceBuffer(buffer, pipeline, name, binding, size, kCacheUsage); };
		// the entries' pages, a buffer per uint4 of an entry
		auto replacePages = [&](uint64_t pageCount)
		{
			for (uint32_t wordIt = 0; wordIt < myGiCacheBuffers.size(); wordIt++)
				InternalReplaceBuffer(
					myGiCacheBuffers[wordIt], pipeline, std::format("GI Cache {}", wordIt), "gGiCache", pageCount * kGiCachePageSize, kCacheUsage, wordIt);
		};
		// the filter's records, in two halves, a buffer per uint4 of one
		auto replaceRecords = [&](uint64_t pageCount)
		{
			for (uint32_t wordIt = 0; wordIt < myGiCacheRecordBuffers.size(); wordIt++)
				InternalReplaceBuffer(
					myGiCacheRecordBuffers[wordIt], pipeline, std::format("GI Cache Records {}", wordIt), "gGiCacheRecords",
					2 * pageCount * kGiCacheRecordPageSize, kCacheUsage, wordIt);
		};
		uint32_t blockCount = myGiClipmap.total.flagCount;
		if (!frame.giSurfaceCache)
		{
			if (myGiCachePageCapacity != 0)
			{
				replacePages(0);
				replaceRecords(0);
				replace(myGiCacheTableBuffer, "GI Cache Tables", "gGiCacheBlocks", sizeof(uint32_t));
				replace(myGiCacheFreeBuffer, "GI Cache Free", "gGiCacheFree", 2 * sizeof(uint32_t));
				myGiCachePageCapacity = 0;
				myGiCacheRecordCapacity = 0;
				myGiCacheBlockCount = 0;
			}
		}
		else if (myGiCachePageCapacity == 0 || changed || blockCount != myGiCacheBlockCount)
		{
			myGiCachePageCapacity = capacityFor(blockCount / 32);
			myGiCacheRecordCapacity = capacityFor(blockCount / 64);
			myGiCacheBlockCount = blockCount;
			myGiCacheBlocksCounted = 0;
			myGiCacheActiveBlocksCounted = 0;
			replacePages(myGiCachePageCapacity);
			replaceRecords(myGiCacheRecordCapacity);
			// a frame's page table and the last frame's (two words a block), then the records'
			replace(myGiCacheTableBuffer, "GI Cache Tables", "gGiCacheBlocks", 5 * static_cast<uint64_t>(blockCount) * sizeof(uint32_t));
			replace(myGiCacheFreeBuffer, "GI Cache Free", "gGiCacheFree", (2 + static_cast<uint64_t>(myGiCachePageCapacity)) * sizeof(uint32_t));
			myGiCacheInit = true;
		}
		else
		{
			if (myGiCacheBlocksCounted > myGiCachePageCapacity)
			{
				// the new pool and free list, the old ones kept for this frame's copy (then retired)
				auto grow = [&](Buffer& buffer, Buffer& from, std::string_view name, std::string_view binding, uint64_t size, uint32_t bindingIndex)
				{
					auto& device = pipeline.GetDevice();
					Buffer replacement(
						BufferCreateDesc{device.CreateDeviceObjectCreateDesc(std::string(name)), size, kCacheUsage, MemoryProperty::kDeviceLocal});
					pipeline.SetDescriptorData(
						mainLayout, binding, BufferBinding{.buffer = replacement, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, bindingIndex);
					from = std::exchange(buffer, std::move(replacement));
				};
				uint32_t capacity = capacityFor(myGiCacheBlocksCounted);
				for (uint32_t wordIt = 0; wordIt < myGiCacheBuffers.size(); wordIt++)
					grow(myGiCacheBuffers[wordIt], myGiCacheGrowPages[wordIt], std::format("GI Cache {}", wordIt), "gGiCache", capacity * kGiCachePageSize, wordIt);
				grow(myGiCacheFreeBuffer, myGiCacheGrowFree, "GI Cache Free", "gGiCacheFree", (2 + static_cast<uint64_t>(capacity)) * sizeof(uint32_t), 0);
				myGiCacheGrowFirst = myGiCachePageCapacity;
				myGiCachePageCapacity = capacity;
			}
			if (myGiCacheActiveBlocksCounted > myGiCacheRecordCapacity)
			{
				myGiCacheRecordCapacity = capacityFor(myGiCacheActiveBlocksCounted);
				replaceRecords(myGiCacheRecordCapacity);
			}
		}
		myGiCachePrepareThreadCount = std::max(myGiCacheInit ? 5 * myGiCacheBlockCount : 0U, myGiCachePageCapacity);
		myGraph.SetEnabled(myGiCacheGrowPass, myGiCacheGrowFirst != 0);
	}
	// the world cache's storage (docs/world-cache-plan.md), only while it is on (its samples are the surface cache's rays'):
	// its counters, its cells and a frame's slots of sums, made when it is turned on and with each clipmap (another model,
	// another resolution), and zeroed then and when the lights change at once (its light is theirs; where they change
	// gradually its cells follow them as the cache's entries do, by the window, GiData::worldWindow). a slot a cell a
	// frame at most, and a quarter of the cells touched in a frame at most (Sponza's corridor took 90 thousand of a million in its busiest frame): a budget, which the
	// cells take turns to keep within where a frame's take most of it (myGiWorldStride, from GI World Fold's counters)
	{
		bool worldOn = myGiWorldOn && frame.giSurfaceCache;
		myGiWorldInit = false;
		if (worldOn != (myGiWorldSlotCount != 0) || (worldOn && changed))
		{
			myGiWorldSlotCount = worldOn ? myGiWorldCellCount / 4 : 0;
			uint64_t words = SHADER_TYPES_GI_WORLD_COUNTER_COUNT +
							 (worldOn ? (static_cast<uint64_t>(myGiWorldCellCount) * SHADER_TYPES_GI_WORLD_CELL_WORD_COUNT) +
											(static_cast<uint64_t>(myGiWorldSlotCount) * SHADER_TYPES_GI_WORLD_SLOT_WORD_COUNT)
									  : 0);
			InternalReplaceBuffer(
				myGiWorldBuffer, pipeline, "GI World", "gGiWorld", words * sizeof(uint32_t),
				BufferUsage::kStorage | BufferUsage::kTransferSource | BufferUsage::kTransferDestination);
			myGiWorldInit = worldOn;
		}
		if (worldOn && myGiLightsChanged && !myGiLightsGradual)
			myGiWorldInit = true;
		// (counted from its zeroing: its cells' stamps, and its window's time limit, as the cache's)
		if (myGiWorldInit)
		{
			myGiWorldFrame = 0;
			// (and its cells' turns start over, the counters of before it left alone: two runs then take the same)
			myGiWorldStride = 1;
			myGiWorldStrideHoldFrameCount = 8;
		}
		if (worldOn)
			myGiWorldFrame++;
	}
	bool voxelize = std::ranges::any_of(myGiClipJobs, [](const auto& jobs) { return jobs.voxelize; });

	// what the voxelizer reads, when it runs: the main list's triangles of what doesn't move (opaque or alpha masked), a
	// job per draw, then the triangle count
	myGraph.SetEnabled(myGiClearPass, std::exchange(myGiClearBuffers, false));
	myGraph.SetEnabled(myGiShiftPass, voxelize);
	myGraph.SetEnabled(myGiVoxelizePass, voxelize);
	myGraph.SetEnabled(myGiKeepPass, voxelize);
	{
		// a job per draw (its first thread of the run, a triangle each but what moves's, SHADER_TYPES_GI_VOXELIZE_MOVING_PARTS a
		// triangle; first index, DrawRecord and instances), the thread count after:
		// per clip voxelized, the static draws whose bounds reach it, then what moves, every frame (for every clip)
		std::vector<uint32_t> jobs;
		// not the ground plane's horizon (see Model::GetHorizonMaterial): its huge triangles reach every clip, and are drawn alone
		auto horizon = frame.model->GetHorizonMaterial();
		auto addJobs = [&jobs, &mainList, horizon](bool moving, std::span<const Bounds3f> reach, uint32_t& jobCount, uint32_t& triangleCount)
		{
			auto first = jobs.size();
			uint32_t triangles = 0;
			// (and their threads: what moves SHADER_TYPES_GI_VOXELIZE_MOVING_PARTS a triangle, see ComputeGiVoxelize)
			uint32_t threads = 0;
			for (const auto& item : mainList.items)
			{
				if (item.moves != moving || item.variant.topology != PrimitiveTopology::kTriangleList ||
					item.variant.fragmentShader != std::to_underlying(MainFragmentShader::kMain))
					continue;
				if (horizon && std::cmp_equal(static_cast<int32_t>(item.materialSlot) - 1, *horizon))
					continue;
				if (!moving && std::ranges::none_of(
								   reach,
								   [&item](const Bounds3f& box)
								   {
									   return !glm::any(glm::greaterThan(item.bounds.GetMin(), box.GetMax())) &&
											  !glm::any(glm::lessThan(item.bounds.GetMax(), box.GetMin()));
								   }))
					continue;
				// its instances, whether it moves (bit 31) and whether it is double sided (bit 30: see ComputeGiVoxelize)
				ENSUREF(item.instanceCount < 0x40000000U, "GI job instance count {} past 2^30", item.instanceCount);
				jobs.insert(
					jobs.end(),
					{threads,
					 item.firstIndex,
					 item.record,
					 item.instanceCount | (moving ? 0x80000000U : 0U) | (item.cullMode == CullMode::kNone ? 0x40000000U : 0U)});
				triangles += item.indexCount / 3;
				threads += item.indexCount / 3 * (moving ? SHADER_TYPES_GI_VOXELIZE_MOVING_PARTS : 1U);
			}
			jobCount = static_cast<uint32_t>((jobs.size() - first) / 4);
			triangleCount = triangles;
			jobs.insert(jobs.end(), {threads, 0U, 0U, 0U});
		};
		for (uint32_t clipIt = 0; clipIt < myGiClipmap.clips.size(); clipIt++)
		{
			auto& clipJobs = myGiClipJobs[clipIt];
			if (!clipJobs.voxelize)
				continue;
			// the slabs that scrolled in, per axis it moved along (all of it, when voxelized again)
			const auto& data = myGiClipmap.clips[clipIt].data;
			float voxelSize = data.volumeOrigin[3];
			glm::vec3 origin(data.volumeOrigin[0], data.volumeOrigin[1], data.volumeOrigin[2]);
			glm::ivec3 size(data.volumeSize[0], data.volumeSize[1], data.volumeSize[2]);
			std::vector<Bounds3f> slabs;
			for (int axisIt = 0; axisIt < 3; axisIt++)
			{
				int scroll = clipJobs.scroll[axisIt];
				if (scroll == 0)
					continue;
				glm::ivec3 low(0);
				glm::ivec3 high = size;
				if (scroll > 0)
					low[axisIt] = std::max(size[axisIt] - scroll, 0);
				else
					high[axisIt] = std::min(-scroll, size[axisIt]);
				slabs.emplace_back(origin + glm::vec3(low) * voxelSize - glm::vec3(voxelSize), origin + glm::vec3(high) * voxelSize + glm::vec3(voxelSize));
			}
			clipJobs.base = static_cast<uint32_t>(jobs.size() / 4);
			addJobs(false, slabs, clipJobs.count, clipJobs.triangleCount);
		}
		myGiMovingJobBase = static_cast<uint32_t>(jobs.size() / 4);
		// what moves, every frame but one its pose is the last's (paused: FrameInputs::modelStill) and nothing is voxelized
		// (a clip moved or started over, whose static voxels are made again without it): its voxels are kept as the last
		// voxelizing left them, and its blocks are moving no longer, so that the light about it settles (the user's ask,
		// 2026-11-18: MovingInterior paused kept its splotches on the sphere and cube, up to 25 of 255 from frame to frame
		// at frame 1500, where the room without its animation changed by 7 at most). its moving BVH is placed as before
		if (frame.modelStill && !voxelize && !myGiReset)
		{
			myGiMovingJobCount = 0;
			myGiMovingTriangleCount = 0;
		}
		else
			addJobs(true, {}, myGiMovingJobCount, myGiMovingTriangleCount);
		write(InternalReserve(myGiJobs, pipeline, frame.frameIndex, jobs.size() / 4), std::as_bytes(std::span(jobs)));
		myGraph.SetEnabled(myGiRestorePass, myGiMovingJobCount > 0);
		myGraph.SetEnabled(myGiVoxelizeMovingPass, myGiMovingJobCount > 0);
	}

	// the lights per cell of each clip, and the parameters: the probes' halves (this update's and the last's: swapped each
	// update), the rays' subset of the update (see GiData::rayPhase), and the blending's
	std::array<GiData, SHADER_TYPES_GI_CLIP_COUNT> data{};
	myGiFramesSinceReset = myGiReset ? 0 : myGiFramesSinceReset + 1;
	// and the frames the scene has been still: nothing reset, the lights unchanged and not being followed, nothing moving
	// (see GiData::probeFreeze)
	bool still = !myGiReset && !myGiLightsChanged && !myGiCloudRelight && !myGiEmittersToggled && myGiLightsFollowFrames == 0 && myGiMovingJobCount == 0 && !myGiAdapt;
	myGiStillFrameCount = still ? myGiStillFrameCount + 1 : 0;
	// the frames' length, smoothed over about ten (a stall shouldn't move the blend), and the probes' blend by it (see
	// myGiTimeBased): a probe takes as long to follow a change at any frame rate (by frames, five times as long at San
	// Miguel's 12 frames a second as at 60)
	auto frameTime = std::chrono::steady_clock::now();
	if (myGiFixedFrameSeconds)
		myGiFrameSeconds = *myGiFixedFrameSeconds;
	else if (myGiFrameTime)
	{
		double seconds = std::clamp(std::chrono::duration<double>(frameTime - *myGiFrameTime).count(), 1.0 / 480.0, 0.25);
		myGiFrameSeconds += (seconds - myGiFrameSeconds) * 0.1;
	}
	myGiFrameTime = frameTime;
	// which clips are updated this frame (see GiData::updated): the finest level's every frame, the coarser levels' in
	// turn, a level a frame (with 3 levels, the second's every other frame and the last's in the frames between), since
	// a clip costs about as much as another (its voxels near a surface, which each has about as many of: Bistro's evening
	// 38.4 ms with 3 clips, 33.9 with 2, 30.2 with 1; Sponza 22.3, 19.2 and 16.5); every clip in a frame that keeps
	// nothing of the last (a reset), starts the cache (its tables) or dumps (every clip's probe, as one frame has them);
	// and a clip voxelized (it moved) whenever, its buffers following its place. its clock advances (GiData::frameStamp)
	if (myGiClipClocks.size() != myGiClipmap.clips.size())
		myGiClipClocks.assign(myGiClipmap.clips.size(), GiClipClock{});
	uint32_t coarseLevelCount = std::max(myGiClipmap.clips.back().data.level, 1U);
	// and once every clip's surface cache is warm (kGiCacheWarmFrameCount updates each), the finest level in turn with
	// the others, a level a frame: a frame then updates one level's clips where it updated two, the finest's and a
	// coarser's (the glTF research set at 2560x1440 balanced on the M4 Pro, Metal: the bathroom's frame 47.2 ms to 44.4,
	// cornell-box's 22.3 to 17.7, breakfast-room's 31.1 to 27.0, classroom's 47.2 to 45.6; with the levels in turn from
	// the cache's 96th update, the GI pass's median 8.1 ms to 4.2, 14.1 to 4.1, 12.6 to 2.8 and 4.4 to 2.7). the picture
	// as it was, measured with the levels in turn from the 96th update: the still images 0.6, 0.1, 0.4 and 1.0 of 255
	// from those of the finest every frame (two runs alike 0.3, 0.04, 0.25 and 0.16), and in a walk and a turn through
	// the bathroom the moving frames as far from their poses' settled images either way (2.3 to 5.0 of 255). until every
	// cache is warm as before, so a start settles as it did: the cache's first means are of as many rays in as many
	// frames. SPEEDO_GI_STAGGER=coarser: the finest every frame
	bool warm = frame.giSurfaceCache && myGiTimeBased &&
				std::ranges::all_of(myGiClipClocks, [](const auto& clock) { return !clock.cacheReset && clock.updatesSinceCacheReset >= kGiCacheWarmFrameCount; });
	bool everyLevel = myGiStaggerFinest && warm;
	uint32_t turnCount = everyLevel ? myGiClipmap.clips.back().data.level + 1U : coarseLevelCount;
	myGiStaggerFrame = (myGiStaggerFrame + 1) % turnCount;
	// and every clip while something moves: a coarser clip's light then changed in steps on the frames it was updated, a
	// flicker at half the frame rate (CommercialRefrigerator's interior as its door swung). BrainStem's frame 4.6 to 5.2 ms
	// (2560x1440, RTX 4070 Ti SUPER); the refrigerator's 18.0 to 5.9 with the voxelizing it took (kGiVoxelizeSampledSteps)
	// and while a clip's cache is cold (kGiCacheColdFrameCount): the light bounces on an update at a time, and a level
	// updated every other frame built it up in twice the frames (the glTF research set's kitchen, lit by bounces of its
	// emitters' light: 17 of 255 under its settled light 2 seconds after a load with every block traced, 7 with every
	// clip updated too; the user's reports, 2026-11-23, "the GI is settling slowly")
	bool cold = frame.giSurfaceCache && myGiTimeBased &&
				std::ranges::any_of(myGiClipClocks, [](const auto& clock) { return clock.cacheReset || clock.updatesSinceCacheReset < kGiCacheColdFrameCount; });
	bool everyClip = !myGiStagger || myGiReset || myGiCacheInit || myGiDump || myGiMovingJobCount > 0 || cold;
	myGiClipsUpdated[frame.frameIndex] = 0;
	for (uint32_t clipIt = 0; clipIt < myGiClipmap.clips.size(); clipIt++)
	{
		auto& clock = myGiClipClocks[clipIt];
		uint32_t level = myGiClipmap.clips[clipIt].data.level;
		clock.frames += myGiTimeBased ? myGiFrameSeconds * 60.0 : 1.0;
		clock.lightsChanged = clock.lightsChanged || myGiLightsChanged || myGiCloudRelight;
		clock.relightAll = clock.relightAll || (myGiLightsChanged && !myGiLightsGradual);
		clock.emittersToggled = clock.emittersToggled || myGiEmittersToggled;
		clock.cacheReset = clock.cacheReset || (myGiLightsChanged && !myGiLightsGradual) || myGiCacheInit;
		bool turn = everyLevel ? level == myGiStaggerFrame : level == 0 || (level - 1) % coarseLevelCount == myGiStaggerFrame;
		clock.updated = everyClip || turn || myGiClipJobs[clipIt].voxelize;
		clock.relight = false;
		if (!clock.updated)
			continue;
		myGiClipsUpdated[frame.frameIndex] |= 1U << clipIt;
		clock.probeHalf ^= 1;
		clock.rayPhase = (clock.rayPhase + 1) % (2 * myGiRayPhaseCount);
		clock.frameStamp = (clock.frameStamp % 0xFFFFFF) + 1;
		// (what moves voxelized this update: the blocks of the last time it was are restored first, see GiData::restoreStamp)
		clock.restoreStamp = myGiReset ? 0 : clock.movingStamp;
		if (myGiMovingJobCount > 0)
			clock.movingStamp = clock.frameStamp;
		else if (myGiReset)
			clock.movingStamp = 0;
		clock.updatesSinceCacheReset = clock.cacheReset || myGiReset ? 0 : clock.updatesSinceCacheReset + 1;
		// the static voxels lit again for the lights changed since: every voxel at once where a change wasn't gradual, or
		// the clip is voxelized, the emitters toggled or everything starts over (the whole light is made then, see
		// GiData::lightsOnly), else a share of them, the next updates taking the rest (a change in the middle of the cycle
		// starts its count over, so the shares still to come take the newer light)
		if (myGiClipJobs[clipIt].voxelize || clock.relightAll || clock.emittersToggled || myGiReset)
		{
			clock.relight = clock.lightsChanged;
			clock.relightPhaseCount = 1;
			clock.relightLeft = 0;
		}
		else if (clock.lightsChanged || clock.relightLeft > 0)
		{
			clock.relight = true;
			clock.relightPhaseCount = myGiRelightPhaseCount;
			clock.relightPhase = (clock.relightPhase + 1) % myGiRelightPhaseCount;
			clock.relightLeft = clock.lightsChanged ? myGiRelightPhaseCount - 1 : clock.relightLeft - 1;
		}
		clock.relightAll = false;
	}
	myGraph.SetEnabled(myGiLightStaticPass, voxelize || std::ranges::any_of(myGiClipClocks, [](const auto& clock) { return clock.relight; }));
	// (while any clip's cache warms up, see IsLightingWarmingUp and the cache's rays below: the coarser levels, updated
	// in turn, take their warm-up rays for longer than the finest, and by the finest's alone a run of 600 frames timed
	// them as settled, a millisecond over a run of 1000)
	myGiCacheWarming = frame.giSurfaceCache && myGiTimeBased && myGiCacheRayCount < 4 &&
					   std::ranges::any_of(myGiClipClocks, [](const auto& clock) { return clock.updatesSinceCacheReset < kGiCacheWarmFrameCount; });
	// the rays per probe this frame: the budget over the probes every clip traced the last time it was updated (at least
	// 16, at most the count, in eights): the coarser clips updated in turn trace as many rays a probe as every frame
	myGiRayCountThisFrame = myGiRayCount;
	if (myGiActiveProbeCount > 0)
		myGiRayCountThisFrame = std::clamp(
			((myGiRayBudget != 0 ? myGiRayBudget : std::max(frame.giRayBudget, 1U)) / myGiActiveProbeCount) & ~7U, std::min(16U, myGiRayCount), myGiRayCount);
	constexpr uint32_t kDepthTexelCount = SHADER_TYPES_GI_DEPTH_SIDE * SHADER_TYPES_GI_DEPTH_SIDE;
	uint32_t probeTotal = myGiClipmap.total.probeCount;
	// (a model all of which moves has a moving BVH alone: its static one is the default, a node that holds nothing)
	// (a model all of which moves has a moving BVH alone; under ray queries the triangles' geometries stand for the BVH)
	myGiTraceBvh = frame.traceTriangles && frame.model != nullptr && frame.model->HasBvh();
	for (uint32_t clipIt = 0; clipIt < myGiClipmap.clips.size(); clipIt++)
	{
		auto& clip = data[clipIt];
		clip = myGiClipmap.clips[clipIt].data;
		for (int axisIt = 0; axisIt < 3; axisIt++)
			clip.scroll[axisIt] = myGiClipJobs[clipIt].scroll[axisIt];
		auto& clock = myGiClipClocks[clipIt];
		clip.updated = clock.updated ? 1U : 0U;
		clip.rayPhase = clock.rayPhase;
		clip.rayPhaseCount = myGiRayPhaseCount;
		// still for two laps of its own phases
		uint32_t interval = !myGiStagger ? 1U : everyLevel ? turnCount : clip.level > 0 ? coarseLevelCount : 1U;
		clip.probeFreeze = myGiProbeFreeze && myGiStillFrameCount >= 2 * myGiRayPhaseCount * interval && !myGiDump ? 1U : 0U;
		clip.frameStamp = clock.frameStamp;
		clip.restoreStamp = clock.restoreStamp;
		clip.cacheSeenFrameCount = static_cast<uint32_t>(std::clamp(myGiCacheSeenSeconds / (myGiFrameSeconds * interval), 2.0, 1024.0));
		clip.cacheFastCount = myGiCacheFastSampleCount;
		// the world cache's, the same in every clip: its finest cell the finest clip's voxel, its window the surface
		// cache's (at most half the frames since it started, at least 32; where lights change gradually, as few as the
		// cache follows them with)
		clip.worldOn = myGiWorldSlotCount != 0 ? 1U : 0U;
		clip.worldCellCount = myGiWorldCellCount;
		clip.worldSlotCount = myGiWorldSlotCount;
		clip.worldLevelCount = myGiWorldLevelCount;
		clip.worldCellSide = myGiClipmap.clips.front().data.volumeOrigin[3];
		{
			// (in updates: half the frames since it was zeroed, at least 8, at most as many as an entry's samples)
			uint32_t window = myGiTimeBased ? std::clamp(myGiWorldFrame / 2, std::min(8U, myGiCacheSampleCount), myGiCacheSampleCount) : myGiCacheSampleCount;
			clip.worldWindow =
				std::min(myGiLightsFollowFrames > 0 ? std::min(window, myGiLightsFollowSampleCount) : window, std::max(myGiCloudWindow, renderer::kCloudShadowWindowLeast));
		}
		clip.worldFrame = myGiWorldFrame;
		clip.worldStride = myGiWorldStride;
		uint32_t clipFirst = clip.probeFirst;
		clip.probeFirst = clock.probeHalf * probeTotal + clipFirst;
		clip.probePreviousFirst = (1 - clock.probeHalf) * probeTotal + clipFirst;
		clip.visibilityFirst = clock.probeHalf * myGiClipmap.total.voxelCount + clip.voxelFirst;
		clip.visibilityPreviousFirst = (1 - clock.probeHalf) * myGiClipmap.total.voxelCount + clip.voxelFirst;
		// the probes' cycle sums and means, past both halves of their irradiance (see GiData::cycleOffset)
		clip.cycleOffset = 2 * probeTotal;
		// the surface cache's window: at most half the updates since it started over (and at least 32), so that the samples
		// of its first updates, while the probes and the bounce build up (and overshoot), fall out as that ends rather than
		// as 1 over the samples: by its whole window from the start, a mean of up to 1024 samples, Sponza's interior still
		// darkened 1200 frames after a cold start, where without the cache it settled by 600 (docs/performance-plan.md)
		// (half the samples, not as many samples as half the updates: with the 4 rays a voxel of its warm up, or
		// SPEEDO_GI_CACHE_RAYS, the window held the last eighth of the updates, a mean of no more samples than with one
		// ray, so more rays made a start no smoother. the glTF research set's veach-bidir's left wall, lit by the spot its
		// floor lamp makes on the ceiling, which few rays meet, was streaked for most of a minute; the user's report,
		// 2026-11-23, "bright splotches")
		// (the warm up's rays: FrameInputs::giCacheWarmRayCount, 4 unless the user asks for more)
		uint32_t warmRayCount = std::max(myGiCacheRayCount, std::clamp(frame.giCacheWarmRayCount, 1U, gi::kMaxCacheWarmRayCount));
		uint32_t windowRayCount = myGiTimeBased && clock.updatesSinceCacheReset < kGiCacheWarmFrameCount ? warmRayCount : myGiCacheRayCount;
		if (clock.updated)
			clock.raysSinceCacheReset = clock.updatesSinceCacheReset == 0 ? 0 : std::min(clock.raysSinceCacheReset + windowRayCount, 1U << 30);
		uint32_t cacheSampleCount = myGiTimeBased ? std::clamp(clock.raysSinceCacheReset / 2, std::min(32U, myGiCacheSampleCount), myGiCacheSampleCount)
												  : myGiCacheSampleCount;
		// and 4 rays a voxel (at least, or as many as the user asks for: View > Rendering Features > Global Illumination... >
		// Warm-Up Rays) while the light settles, its first kGiCacheWarmFrameCount updates: what it averages
		// then is still moving, and the window being in samples, 4 a frame also forget it in a quarter of the frames (Sponza
		// within 10% of settled after 240 frames rather than 460, within 5% after 920 rather than 1460: 4 rays throughout
		// cost 4.8 ms of its 34 a frame, and were noisier, 0.011 against 0.007). while they last Bistro's frame takes 80 ms
		// rather than 65, San Miguel's 94 rather than 88, Sponza's 36 rather than 31 (see IsLightingWarmingUp)
		uint32_t cacheRayCount = myGiTimeBased && clock.updatesSinceCacheReset < kGiCacheWarmFrameCount ? warmRayCount : myGiCacheRayCount;
		// the surface cache (FrameInputs::giSurfaceCache), dropped when the lights change (their light is in it)
		clip.cacheRayCount = frame.giSurfaceCache ? cacheRayCount : 0U;
		// following lights that change gradually (see myGiLightsGradual) as where something moves
		clip.cacheSampleCount = myGiLightsFollowFrames > 0 ? std::min(cacheSampleCount, myGiLightsFollowSampleCount) : cacheSampleCount;
		// (kGiCacheIdleFrameCount: a voxel no lookup reads traces a ray every 8 frames)
		clip.cacheIdleSampleCount =
			myGiLightsFollowFrames > 0 ? std::min(clip.cacheSampleCount, std::max(myGiLightsFollowSampleCount / 8, 32U)) : clip.cacheSampleCount;
		clip.cacheReset = clock.updated && clock.cacheReset ? 1U : 0U;
		// (settled: its entries then trace less often, those with full enough means less still, see GiCachePeriod. with
		// SPEEDO_GI_CACHE_SETTLED_FRAMES every entry as one with a full mean, to measure in a short run what a cache
		// long settled costs)
		uint32_t settledFrameCount = myGiCacheSettledFrameCount > 0 ? myGiCacheSettledFrameCount : kGiCacheSettledUpdateCount;
		clip.cacheSettled = myGiTimeBased && myGiLightsFollowFrames == 0 && clock.updatesSinceCacheReset >= settledFrameCount ? (myGiCacheSettledFrameCount > 0 ? 2U : 1U) : 0U;
		clip.cacheShow = myGiCacheShow ? 1U : 0U;
		clip.lookupLevel = myGiLookupLevel;
		clip.cacheThin = myGiCacheThin;
		// (the air's voxels take the probes' light every so many updates, GiResolve: every one while the lights change,
		// gradually or just now, when the probes' light does by more than their hysteresis's few percent a frame)
		constexpr uint32_t kGiProbeQuietUpdateCount = 64;
		bool probesQuiet = myGiLightsFollowFrames == 0 && clock.updatesSinceCacheReset >= kGiProbeQuietUpdateCount;
		clip.probes = myGiProbes | ((probesQuiet ? myGiProbeAirInterval : 1U) << 8);
		// (a sixty-fourth of the last level's voxel off the surface, whatever the entry's level: 3.6 mm in Sponza)
		clip.cacheAnchorBias = myGiClipmap.clips.back().data.volumeOrigin[3] / 64.0F;
		// the filter's passes: anchored (GiCacheAnchored), two for the last level and one more per level finer, at most
		// SPEEDO_GI_CACHE_FILTER_PASSES (3: the two finest levels' of three). with every level's 3 it reached 7 voxels, 0.4
		// m at Sponza's finest level and 1.6 m at its last, where the light under the curtains spread over half the
		// corridor's floor; with one for the last level and one more per level finer (about as far in the world at every
		// level: each pass doubles its reach in voxels, each level halves the voxel) it reached a voxel there, less than
		// the blotches of a dim wall's few samples: MovingInterior's far wall, in its one level, stayed mottled (the mean
		// |pixel - the 33 pixels' mean around it| 5.0 of 255 at frame 500, 3.2 settled; the user's report, 2026-11-18:
		// "general noise levels in the dark areas"), 3.2 and 2.7 with two (3 voxels: 0.7 m at Sponza's last level, where
		// the curtains' light on the floor is as it was, by eye and within 0.5 of 255). the GI pass 0.58 to 0.67 ms there,
		// Sponza's 1.96 to 1.99, Bistro's 2.40 to 2.42, at night 2.28 to 2.32. now every level's SPEEDO_GI_CACHE_FILTER_PASSES
		// again (2026-11-20): the curtains' light spread along the floor through the taps that crossed under the arcade's
		// bases, which the taps past something crossing their way leave out now (GiCacheFilterBlocked), and with the last
		// level's two MovingInterior's far wall stayed blotchy at its last level (where it is from 3 m), its blotches a
		// pattern that more frames don't take away (the mean |pixel - the 33 pixels' mean around it| 0.49 of 255, 1.83 over
		// 121 pixels, settled and repeatable; the grid's 0.29 and 0.66): 0.31 and 0.79 with three. but Sponza's last level's
		// three (7 of its voxels of 0.27 m, 1.9 m) smoothed away the corridor floor's darker, bluish band along the arcade's
		// bases (the sky's light between them, the bases' shade), which the finer levels hold: the hand-over between them a
		// line on the floor that moved with the eye (the user's report, 2026-11-21). so the two for the last level and one
		// more per level finer again, and as many more as keep the reach within a metre (kGiCacheFilterReachMeters: a
		// scene's level of voxels under 0.14 m, MovingInterior's last level of 0.11 m): Sponza's and Bistro's levels 3, 3
		// and 2, MovingInterior's 3, 3 and 3
		constexpr float kGiCacheFilterReachMeters = 1.0F;
		uint32_t levelsCoarser = static_cast<uint32_t>(myGiClipmap.clips.back().data.level) - clip.level;
		uint32_t filterPassCount = std::min(2 + levelsCoarser, myGiCacheFilterPassCount);
		float voxelMeters = clip.volumeOrigin[3] * (frame.metersPerUnit > 0.0F ? frame.metersPerUnit : 1.0F);
		while (filterPassCount < myGiCacheFilterPassCount && static_cast<float>((2U << filterPassCount) - 1U) * voxelMeters <= kGiCacheFilterReachMeters)
			filterPassCount++;
		clip.cacheFilterPassCount = filterPassCount;
		bool anchored = myGiTraceBvh; // as GiCacheAnchored
		// the cache's tables (see GiData::cacheTableFirst): the clip's blocks from its first flag's
		uint32_t blockFirst = clip.flagFirst / SHADER_TYPES_GI_FLAG_WORD_COUNT;
		clip.cacheTableFirst = 2 * (clock.probeHalf * myGiCacheBlockCount + blockFirst);
		clip.cacheTablePreviousFirst = 2 * ((1 - clock.probeHalf) * myGiCacheBlockCount + blockFirst);
		clip.cacheRecordTableFirst = 4 * myGiCacheBlockCount + blockFirst;
		// (anchored, a block that holds a surface's voxels keeps its page whether a lookup reads it or not: see ComputeGiResolve)
		clip.cacheKeepFrameCount = anchored ? ~0U : myGiCacheKeepFrameCount;
		clip.cachePageCapacity = myGiCachePageCapacity;
		clip.cacheRecordCapacity = myGiCacheRecordCapacity;
		clip.cacheBlockCount = myGiCacheBlockCount;
		clip.cacheInit = myGiCacheInit ? 1U : 0U;
		clip.cacheGrowFirst = myGiCacheGrowFirst;
		clip.cacheSigma = myGiCacheSigma;
		// (and while the clip's cache is cold: what no lookup reads traces a ray in 8 updates and keeps every sample it
		// took, those of before the light had bounced too, and what the view shows is lit by it: the kitchen 24 of 255
		// under its settled light after 2 seconds, 10 with every block traced for the first 96 updates)
		clip.cacheEverywhere = myGiCacheEverywhere || (myGiTimeBased && clock.updatesSinceCacheReset < kGiCacheColdFrameCount) ? 1U : 0U;
		clip.depthFirst = clip.probeFirst * kDepthTexelCount;
		clip.depthPreviousFirst = clip.probePreviousFirst * kDepthTexelCount;
		clip.rayFirst = clipFirst * myGiRayCount;
		clip.rayCount = myGiRayCountThisFrame;
		// what a probe keeps of what it held an update: the blend a frame (by time, see myGiTimeBased: at 60 frames a second)
		// raised to the frames since the clip was last updated, so that a clip updated every other frame follows a change in
		// as long as one updated every frame
		auto hysteresis = static_cast<float>(core::Pow(static_cast<double>(myGiHysteresis), clock.frames));
		if (myGiTimeBased)
		{
			constexpr float kMinHysteresis = 0.8F;
			hysteresis = std::clamp(hysteresis, std::min(kMinHysteresis, myGiHysteresis), 0.995F);
		}
		clip.hysteresis = hysteresis;
		clip.reset = myGiReset ? 1 : 0;
		// the lights alone changed (since the clip was last updated): the part of the static voxels' light they don't change
		// is kept (gGiKept)
		clip.lightsOnly = clock.updated && clock.relight && !clock.emittersToggled && !myGiReset && !myGiClipJobs[clipIt].voxelize ? 1 : 0;
		clip.keptCarried = myGiClipJobs[clipIt].voxelize && !clock.emittersToggled && !myGiReset ? 1 : 0;
		clip.relightPhase = clock.relightPhase;
		clip.relightPhaseCount = clock.relightPhaseCount;
		if (clock.updated)
		{
			clock.frames = 0.0;
			clock.lightsChanged = false;
			clock.emittersToggled = false;
			clock.cacheReset = false;
		}
		// not for the first frames after a reset: the probes' depth maps are provisional then (see ComputeGiProbeUpdate),
		// and what leaked through them into the voxels fed the probes, which fed the voxels, for seconds (Sponza's arcade
		// started 8 times too bright and darkened over 200 frames)
		// (where the rays trace the triangles they read no depth maps: a few frames, for the volumes to hold the cache's
		// light. the 32 were half a second of every start with no light bounced at all)
		clip.bounce = myGiBounce && myGiFramesSinceReset >= (myGiTraceBvh ? kGiBounceDelayTracedFrameCount : kGiBounceDelayFrameCount) ? 1 : 0;
		clip.adapt = myGiAdapt ? 1 : 0;
		clip.moving = myGiMovingJobCount > 0 ? 1 : 0;
		clip.dumpProbe = ~0U;
		clip.emissionReach = myGiEmissionReach;
		clip.referenceRayCount = myGiReferenceRayCount;
		clip.trace = myGiTraceBvh ? SHADER_TYPES_GI_TRACE_BVH : SHADER_TYPES_GI_TRACE_VOXELS;
		clip.bvhMoving = frame.model != nullptr && frame.model->HasMovingBvh() ? 1 : 0;
		clip.nearReach = myGiNearOn ? myGiNearReach : 0.0F;
		clip.nearContact = std::clamp(frame.giNearContact, 0.0F, myGiNearReach);
		clip.nearPower = myGiNearPower;
		clip.nearShow = myGiNearShow;
		clip.nearTemporal = myGiNearTemporalOn ? 1U : 0U;
		// (the path traced reference's mean started over while the lights change, as by a frame without history: its
		// frames are counted per pixel, see ComputeGiNearTemporal)
		clip.nearBlend = myGiPathReferenceOn && myLightStillFrameCount == 0 ? 1.0F : myGiNearFrameBlend;
		// a still view's history grows where nothing may change the near field's light: what moves, and the lights changing
		// (the sun as the time of day advances: the volume it reads is lit again)
		// (the still history no longer than half the frames the light holds still over, myLightStillFrameCount)
		// (what moves: while its pose changes. a model whose animation is paused is as still as one without, for as many
		// frames as its pose has stayed as it was, myModelStillFrameCount, which the history is no longer than half of
		// either: by whether the model has an animation at all, MovingInterior paused held the 64 frames of a moving
		// scene, and the rim of its sphere, where the filter finds few rays on the surface, stayed speckled with their
		// noise, the user's report, 2026-12-07)
		uint32_t stillFrameCount = std::min(myLightStillFrameCount, InternalModelStillFrameCount(frame));
		clip.nearStillBlend = stillFrameCount > 0
			? std::min(std::max(myGiNearStillBlend, 2.0F / static_cast<float>(stillFrameCount)), myGiNearFrameBlend)
			: myGiNearFrameBlend;
		clip.nearFrame = myGiNearFrame;
		clip.sidesFrame = myGiSidesFrame;
		// (none kept across a reset or a cache made anew: the voxels' marks start over)
		clip.sidesKeepFrameCount = myGiReset || myGiCacheInit ? 0U : myGiSidesKeptFrameCount;
		clip.nearStride = myGiNearStride;
		clip.nearMovingRayCount = myGiNearMovingRayCount;
		// (and whether the composite holds the last frame's, SHADER_TYPES_GI_NEAR_GATHER_SCREEN: it does once a frame has made it since
		// the graph (re)created it, and not in a debug view, where it holds what the view shows: the indirect diffuse view's, a
		// white surface's light, went back into what the rays met at an albedo of 1, a glow at contacts over ten times the surface
		// reference's light by a pillar's foot in Sponza's corridor. made the frame before (see myCompositeReadFrame), and not
		// across a reset: the picture is the light of what the reset dropped, and the rays that take it put it back on the
		// screen, frame after frame, so that it outlived the reset, the surface cache's and SPEEDO_REPEATABLE's restart)
		bool screen = myGraph.IsPersistentValid(myComposite) && frame.pushConstants.debugView == SHADER_TYPES_DEBUG_VIEW_NONE &&
					  myCompositeReadFrame + 1 == myFrameCount && !myGiReset;
		clip.nearGather = myGiPathReferenceOn ? SHADER_TYPES_GI_NEAR_GATHER_ON | SHADER_TYPES_GI_NEAR_GATHER_REFERENCE
						  : myGiGatherOn      ? SHADER_TYPES_GI_NEAR_GATHER_ON | (screen ? SHADER_TYPES_GI_NEAR_GATHER_SCREEN : 0U) |
													(myGiGatherFarApart ? SHADER_TYPES_GI_NEAR_GATHER_FAR_APART : 0U) |
													(guideKept ? SHADER_TYPES_GI_NEAR_GATHER_GUIDED : 0U) |
													(guideKnown ? SHADER_TYPES_GI_NEAR_GATHER_GUIDE_KNOWN : 0U) |
													(restirKept ? SHADER_TYPES_GI_NEAR_GATHER_RESTIR : 0U) |
													(restirKnown ? SHADER_TYPES_GI_NEAR_GATHER_RESTIR_KNOWN : 0U)
											  : 0U;
		if (myGiDump)
		{
			// the probe nearest the dump point: by its lattice (the offsets are small)
			glm::vec3 origin(clip.probeOrigin[0], clip.probeOrigin[1], clip.probeOrigin[2]);
			glm::ivec3 nearest = glm::clamp(
				glm::ivec3(glm::floor((myGiDumpPoint - origin) / clip.probeOrigin[3])),
				glm::ivec3(0),
				glm::ivec3(clip.probeSize[0], clip.probeSize[1], clip.probeSize[2]) - 1);
			clip.dumpProbe = (static_cast<uint32_t>(nearest.z) * clip.probeSize[1] + static_cast<uint32_t>(nearest.y)) * clip.probeSize[0] + static_cast<uint32_t>(nearest.x);
			for (int axisIt = 0; axisIt < 3; axisIt++)
				clip.dumpPoint[axisIt] = myGiDumpPoint[axisIt];
			if (myGiDumpPixel)
			{
				// in the render target's pixels (the output's, scaled: see FrameInputs::upscaling)
				auto extent = myGraph.GetExtent();
				auto outputExtent = myGraph.GetOutputExtent();
				clip.dumpPixel[0] = static_cast<float>(myGiDumpPixel->x) * static_cast<float>(extent.width) / static_cast<float>(std::max(outputExtent.width, 1U));
				clip.dumpPixel[1] = static_cast<float>(myGiDumpPixel->y) * static_cast<float>(extent.height) / static_cast<float>(std::max(outputExtent.height, 1U));
				clip.dumpPixel[3] = 1.0F;
			}
		}
	}
	myGiReset = false;
	auto clipData = std::span(data).first(myGiClipmap.clips.size());
	auto cells = gi::BinLights(clipData, frame.lights);
	write(InternalReserve(myGiLightCells, pipeline, frame.frameIndex, cells.ranges.size() / 2), std::as_bytes(std::span(cells.ranges)));
	write(InternalReserve(myGiLightIndices, pipeline, frame.frameIndex, std::max<size_t>(cells.indices.size(), 1)), std::as_bytes(std::span(cells.indices)));
	// the debug view, which its references (6 and 7) trace for (see GiData::debug)
	uint32_t debugView = frame.pushConstants.debugView;
	uint32_t debug = debugView >= SHADER_TYPES_DEBUG_VIEW_GI_FIRST && debugView < SHADER_TYPES_DEBUG_VIEW_GI_END ? debugView - SHADER_TYPES_DEBUG_VIEW_GI_FIRST + 1 : 0;
	{
		auto& statistics = myFrameStatisticsThisFrame;
		statistics.indirectLighting = true;
		statistics.giClipCount = static_cast<uint32_t>(clipData.size());
		statistics.giProbeCount = probeTotal;
		statistics.giActiveProbeCount = myGiActiveProbeCount;
		statistics.giRayCount = myGiRayCountThisFrame;
		statistics.giHysteresis = myGiHysteresis;
		statistics.giTraceTriangles = !clipData.empty() && clipData.front().trace == SHADER_TYPES_GI_TRACE_BVH;
		for (size_t clipIt = 0; clipIt < clipData.size(); clipIt++)
		{
			statistics.giVoxelSize[clipIt] = clipData[clipIt].volumeOrigin[3];
			statistics.giVoxelCounts[clipIt] = {clipData[clipIt].volumeSize[0], clipData[clipIt].volumeSize[1], clipData[clipIt].volumeSize[2]};
			statistics.giClipsVoxelized += myGiClipJobs[clipIt].voxelize ? 1 : 0;
		}
		statistics.giMovingDraws = myGiMovingJobCount;
		statistics.giMovingTriangles = myGiMovingTriangleCount;
	}
	for (auto& clip : clipData)
	{
		clip.enabled = 1;
		clip.lightCount = static_cast<uint32_t>(frame.lights.size());
		clip.debug = debug;
	}
	write(myGiDataBuffers[frame.frameIndex], std::as_bytes(std::span(data)));
}

void Renderer::InternalDrawViews(FrameGraph::PassContext& context, const FrameInputs& inputs, ListId listId, bool late, bool prepass)
{
	const auto& list = !prepass ? InternalList(listId) : (listId == ListId::kMainTransmissive ? myTransmissivePrepassList : myPrepassList);
	auto& graphicsQueue = *inputs.graphicsQueue;
	auto& binding = InternalBinding(context);
	auto& device = binding.GetPipeline().GetDevice();

	binding.SetRenderTarget(*context.target);
	binding.BindLayoutAuto(myFrame.mainLayout, PipelineBindPoint::kGraphics);

	// the sea's surface (see SHADER_TYPES_DRAW_FLAG_OCEAN), where the scene stands on the ocean: by the pre-pass's first phase
	// (its depth the occlusion culling's), or by the main pass's where there is no visibility buffer to shade it from. with
	// no model installed it is all there is to draw
	bool ocean = myOceanLevelCount > 0 && listId == ListId::kMain && !late && (prepass || !myVisibilityBuffer);
	bool modelDrawn = inputs.model != nullptr && list.indexBuffer != nullptr;
	if (!modelDrawn && !ocean)
		return;

	ZoneScopedN("Renderer::drawViews");

	// a pre-pass skips the blended draws (its phase's list's, left as they are in its own)
	auto prepassed = [](const DrawItem& item) { return item.variant.fragmentShader != std::to_underlying(MainFragmentShader::kTransparent); };
	// and the main pass, where the visibility buffer's shading shades its opaque triangles, the rest
	auto unshaded = [](const DrawItem& item) { return renderer::VisibilityUnshaded(item); };
	std::optional<core::std_extra::function_ref<bool(const DrawItem&)>> include;
	if (prepass)
		include = prepassed;
	else if (listId == ListId::kMain && myVisibilityBuffer)
		include = unshaded;
	const GraphicsPipelineVariant oceanVariant =
		prepass ? GraphicsPipelineVariant{.blend = kPrepassBlend, .fragmentShader = std::to_underlying(MainFragmentShader::kPrepass)}
				: GraphicsPipelineVariant{.blend = kOpaqueBlend, .depthTest = DepthTest::kEqual};
	auto oceanVariants = ocean ? std::span<const GraphicsPipelineVariant>(&oceanVariant, 1) : std::span<const GraphicsPipelineVariant>{};
	// drawn once the pipelines it binds exist, made meanwhile on the executor (a first launch's, cold, take seconds each)
	if (auto missingCount = InternalRequestDrawListPipelines(context, binding, list, oceanVariants, inputs.executor, include); missingCount > 0)
	{
		myMissingGraphicsPipelineCountThisFrame.fetch_add(missingCount, std::memory_order_relaxed);
		return;
	}
	// the variant its first draw binds, bound ahead of the views' state below (none: it draws nothing). a variant of the
	// pass's own, the generic one most of its draws were of, was bound here, and so asked for and made whether or not a
	// draw used it: the forward fragments' largest, made cold before the specialized ones the frames draw with
	auto first = FirstDrawVariant(binding, list, inputs.executor, include);
	if (!first && !ocean)
		return;
	const GraphicsPipelineVariant variant = first ? *first : oceanVariant;

	const auto grid = inputs.grid;
	uint32_t viewCount = grid.x * grid.y;
	const auto extent = context.target->GetExtent();
	ASSERT(extent.width >= grid.x && extent.height >= grid.y);

	// the views, in a secondary command buffer run inside the pass's render target
	ENSUREF(context.pool != nullptr, "the views are recorded in a secondary command buffer, of the pass's command pool");
	auto cmd = context.pool->BeginSecondary(*context.beginInfo);
	CommandEncoder encoder(cmd);

	// vertices are pulled from gVertexBuffer by SV_VertexID, so there is no vertex input state to bind
	if (modelDrawn)
		encoder.BindIndexBuffer(*list.indexBuffer, 0, IndexType::kUint32);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	binding.BindPipelineAuto(cmd, variant);
	// the main list's fragments take the traced shadows and the indirect lighting's near field (at the pre-pass's depth:
	// its blended ones don't, see FragmentTransparent), the transmissive phase's don't
	auto pushConstants = inputs.pushConstants;
	pushConstants.prepassImages = 0;
	if (!prepass && listId == ListId::kMain)
		pushConstants.prepassImages = (myShadowsTraced ? SHADER_TYPES_PREPASS_IMAGE_SHADOW_MASK : 0U) | (myGiNearOn ? SHADER_TYPES_PREPASS_IMAGE_GI_NEAR : 0U) |
									   (myGiSidesOn ? SHADER_TYPES_PREPASS_IMAGE_GI_SIDES : 0U) | (myEmittersOn ? SHADER_TYPES_PREPASS_IMAGE_EMITTERS : 0U);

	for (uint32_t drawIt = 0; drawIt < viewCount; drawIt++)
	{
		ZoneScopedN("Renderer::drawView");

		auto viewIt = static_cast<uint16_t>(drawIt);
		auto viewport = renderer::ViewportOf(inputs, extent, viewIt);
		encoder.SetViewport(viewport);
		encoder.SetScissor(rhi::Rect{
			.x = static_cast<int32_t>(viewport.x),
			.y = static_cast<int32_t>(viewport.y),
			.width = static_cast<uint32_t>(viewport.width),
			.height = static_cast<uint32_t>(viewport.height)});

		if (auto culled = modelDrawn ? InternalCulledDraws(listId, viewIt, late) : std::nullopt)
			RecordCulledDrawList(cmd, binding, list, pushConstants, viewIt, *culled, inputs.executor, include);
		else if (modelDrawn)
		{
			std::optional<Frustum> frustum;
			if (inputs.culling && viewIt < inputs.viewProjections.size())
				frustum = Frustum::FromViewProjection(inputs.viewProjections[viewIt]);
			RecordDrawList(cmd, binding, list, pushConstants, viewIt, *myDrawStream, frustum ? &*frustum : nullptr, inputs.executor, include);
		}

		// the sea's two draws, its records' (no index buffer: its vertices are its own), seen from either side, marked as
		// what moves (see DrawState::Set: the depth reprojection leaves it out)
		if (ocean)
		{
			binding.BindPipelineAuto(cmd, oceanVariant);
			encoder.SetCullMode(CullMode::kNone);
			encoder.SetFrontFace(FrontFace::kCounterClockwise);
			encoder.SetStencilReference(1);
			auto oceanConstants = pushConstants;
			oceanConstants.viewId = viewIt;
			binding.PushConstants(cmd, std::as_bytes(std::span(&oceanConstants, 1)));
			// (and the seabed's two, under it)
			for (uint32_t first = 0; first < (mySeabedOn ? 4U : 2U); first += 2)
			{
				encoder.Draw(SHADER_TYPES_OCEAN_CENTER_VERTEX_COUNT, 1, 0, myOceanRecords[first]);
				if (myOceanLevelCount > 1)
					encoder.Draw(SHADER_TYPES_OCEAN_RING_VERTEX_COUNT, myOceanLevelCount - 1, 0, myOceanRecords[first + 1]);
			}
		}
	}

	std::vector<CommandBuffer> secondaries;
	secondaries.push_back(std::move(cmd));
	CommandEncoder(context.cmd).ExecuteCommands(std::move(secondaries));
}

void Renderer::InternalDrawSpray(FrameGraph::PassContext& context)
{
	ZoneScopedN("Renderer::InternalDrawSpray");

	// the Main layout's, through its record (see OceanSprayVertex), its instances' indices bound: drawn once its pipeline
	// exists (see InternalDrawViews), its layer left cleared meanwhile
	const auto& inputs = *myFrame.inputs;
	auto& binding = InternalBinding(context);
	auto cmd = context.cmd;
	binding.SetRenderTarget(*context.target);
	binding.BindLayoutAuto(myFrame.mainLayout, PipelineBindPoint::kGraphics);
	const GraphicsPipelineVariant variant{.blend = kSprayBlend, .fragmentShader = std::to_underlying(MainFragmentShader::kSpray)};
	if (auto missingCount = InternalRequestDrawListPipelines(context, binding, DrawList{}, {&variant, 1}, inputs.executor); missingCount > 0)
	{
		myMissingGraphicsPipelineCountThisFrame.fetch_add(missingCount, std::memory_order_relaxed);
		return;
	}
	CommandEncoder encoder(cmd);
	encoder.BindIndexBuffer(myOceanSprayIndices, 0, IndexType::kUint32);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	binding.BindPipelineAuto(cmd, variant);
	encoder.SetCullMode(CullMode::kNone);
	encoder.SetFrontFace(FrontFace::kCounterClockwise);
	encoder.SetStencilReference(0);
	const auto extent = context.target->GetExtent();
	auto pushConstants = inputs.pushConstants;
	for (uint32_t viewIt = 0; viewIt < inputs.grid.x * inputs.grid.y; viewIt++)
	{
		auto viewport = renderer::ViewportOf(inputs, extent, viewIt);
		encoder.SetViewport(viewport);
		encoder.SetScissor(rhi::Rect{
			.x = static_cast<int32_t>(viewport.x),
			.y = static_cast<int32_t>(viewport.y),
			.width = static_cast<uint32_t>(viewport.width),
			.height = static_cast<uint32_t>(viewport.height)});
		pushConstants.viewId = viewIt;
		binding.PushConstants(cmd, std::as_bytes(std::span(&pushConstants, 1)));
		encoder.DrawIndexedIndirect(context.graph.GetBuffer(myOceanSprayDraw), 0, 1, sizeof(DrawIndexedIndirectCommand));
	}
}

void Renderer::InternalDrawOceanLight(FrameGraph::PassContext& context)
{
	ZoneScopedN("Renderer::InternalDrawOceanLight");

	// the Main layout's, by its own vertex entry point (VertexOceanLight): its levels' grids' cells, an instance a slice, over
	// the whole image (each fragment keeps to its slice's tile). drawn once its pipeline exists (see InternalDrawViews), its
	// image left cleared meanwhile, as the mean
	const auto& inputs = *myFrame.inputs;
	auto& binding = InternalBinding(context);
	auto cmd = context.cmd;
	binding.SetRenderTarget(*context.target);
	binding.BindLayoutAuto(myFrame.mainLayout, PipelineBindPoint::kGraphics);
	const GraphicsPipelineVariant variant{
		.blend = kOceanLightBlend,
		.vertexShader = std::to_underlying(MainVertexShader::kOceanLight),
		.fragmentShader = std::to_underlying(MainFragmentShader::kOceanLight)};
	if (auto missingCount = InternalRequestDrawListPipelines(context, binding, DrawList{}, {&variant, 1}, inputs.executor); missingCount > 0)
	{
		myMissingGraphicsPipelineCountThisFrame.fetch_add(missingCount, std::memory_order_relaxed);
		return;
	}
	CommandEncoder encoder(cmd);
	encoder.BindIndexBuffer(myOceanLightIndices, 0, IndexType::kUint32);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);
	binding.BindDescriptorSetAuto(cmd, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
	binding.BindPipelineAuto(cmd, variant);
	encoder.SetCullMode(CullMode::kNone);
	encoder.SetFrontFace(FrontFace::kCounterClockwise);
	encoder.SetStencilReference(0);
	const auto extent = context.target->GetExtent();
	encoder.SetViewport(Viewport{.width = static_cast<float>(extent.width), .height = static_cast<float>(extent.height)});
	encoder.SetScissor(Rect{.width = extent.width, .height = extent.height});
	binding.PushConstants(cmd, std::as_bytes(std::span(&inputs.pushConstants, 1)));
	// (none where the air lets no beam through, see ComputeOceanLightTest)
	encoder.DrawIndexedIndirect(
		context.graph.GetBuffer(myOceanLightArgs), SHADER_TYPES_OCEAN_LIGHT_ARGS_DRAW * sizeof(uint32_t), 1, sizeof(DrawIndexedIndirectCommand));
}

void Renderer::InternalDrawFlares(FrameGraph::PassContext& context)
{
	ZoneScopedN("Renderer::InternalDrawFlares");

	// the Flare layout's quads (see flare.slang: a quad per source and ghost, and one per source for its starburst, the
	// unused degenerate), added over the flares' image the pass began
	auto& binding = InternalBinding(context);
	const auto& inputs = *myFrame.inputs;
	auto cmd = context.cmd;
	auto extent = context.target->GetExtent();
	binding.SetRenderTarget(*context.target);
	binding.BindLayoutAuto(myFrame.flareLayout, PipelineBindPoint::kGraphics);
	constexpr uint32_t kFlareSet = 1;
	binding.BindDescriptorSetAuto(cmd, kFlareSet);
	binding.BindPipelineAuto(cmd, GraphicsPipelineVariant{.blend = {BlendMode::kAdd}});
	CommandEncoder encoder(cmd);
	encoder.SetViewport(Viewport{.width = static_cast<float>(extent.width), .height = static_cast<float>(extent.height)});
	encoder.SetScissor(Rect{.width = extent.width, .height = extent.height});
	encoder.SetCullMode(CullMode::kNone);
	encoder.SetFrontFace(FrontFace::kCounterClockwise);
	encoder.SetStencilReference(0);
	// the most ghosts of the lenses of the views (a source's view's lens may have fewer, which it skips)
	uint32_t ghostCount = 0;
	for (size_t viewIt = 0; viewIt < std::min<size_t>(inputs.viewports.size(), SHADER_TYPES_SPLIT_VIEW_COUNT); viewIt++)
		if (const auto& lens = inputs.lenses[viewIt]; lens.enabled != 0U && lens.flares != 0U)
			ghostCount = std::max(ghostCount, std::min(lens.ghostCount, SHADER_TYPES_LENS_GHOST_COUNT));
	FlareConstants constants{.frame = inputs.frameIndex, .ghostCount = ghostCount, .width = extent.width, .height = extent.height};
	binding.PushConstants(cmd, std::as_bytes(std::span(&constants, 1)));
	encoder.Draw(6, SHADER_TYPES_LENS_SOURCE_COUNT * (ghostCount + 1));
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
