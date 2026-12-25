#pragma once

#include <gfx/graphicsapi.h>
#include <gfx/shaders/types/frame.h>
#include <rhi/shaderset.h>
#include <rhi/vocabulary.h>

#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <string_view>
#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

// a layout's entry point of one stage and its name in the shaders. a pipeline names an entry point by its index among its
// stage's in the layout (GraphicsPipelineVariant::vertexShader and fragmentShader, ComputePipelineVariant::entryPoint):
// a stage's enum, and the layout is compiled from its names listed in that order (see InEnumOrder)
template <typename EntryPoint>
struct EntryPointName
{
	EntryPoint entryPoint;
	std::string_view name;
};

// whether a stage's names are its enum's, each once and in its order (the enum's kCount last)
template <typename EntryPoint, size_t Count>
consteval bool InEnumOrder(const std::array<EntryPointName<EntryPoint>, Count>& names)
{
	for (size_t nameIt = 0; nameIt < Count; nameIt++)
		if (std::to_underlying(names[nameIt].entryPoint) != nameIt)
			return false;
	return Count == std::to_underlying(EntryPoint::kCount);
}

// the main layout's vertex entry points (see the scene's shaders)
enum class MainVertexShader : uint8_t
{
	kMain,
	// the Ocean Light volume's beams' vertices: all they need and no more (two sides' millions of vertices a frame)
	kOceanLight,
	kCount
};
constexpr auto kMainVertexShaderNames = std::to_array<EntryPointName<MainVertexShader>>({
	{MainVertexShader::kMain, "VertexMain"},
	{MainVertexShader::kOceanLight, "VertexOceanLight"},
});
static_assert(InEnumOrder(kMainVertexShaderNames));

// and its fragment entry points
enum class MainFragmentShader : uint8_t
{
	kMain,
	// blended draws' fragments, into the per pixel lists of the order independent transparency (see OitNode)
	kTransparent,
	// the shadow pass's: depth only, cut out by alpha masks
	kShadow,
	// the scatter pass's: the light entering scattering materials, and their multiscatter color
	kScatter,
	// the pre-pass's: depth, cut out by alpha masks as the main pass's are, the geometry normal, the motion since the last
	// frame and the visibility buffer
	kPrepass,
	// the shadow transmittance's: what a transmissive surface lets through of a light, multiplied over the layers a texel
	// of the light's view sees, and the nearest one's depth (see SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE)
	kShadowTransmittance,
	// the ocean's spray's: its drops' light and coverage, and what they let through (see SHADER_TYPES_OCEAN_SPRAY_TEXTURE)
	kSpray,
	// the Ocean Light volume's beams': their light into its slices' image
	kOceanLight,
	kCount
};
constexpr auto kMainFragmentShaderNames = std::to_array<EntryPointName<MainFragmentShader>>({
	{MainFragmentShader::kMain, "FragmentMain"},
	{MainFragmentShader::kTransparent, "FragmentTransparent"},
	{MainFragmentShader::kShadow, "FragmentShadow"},
	{MainFragmentShader::kScatter, "FragmentScatter"},
	{MainFragmentShader::kPrepass, "FragmentPrepass"},
	{MainFragmentShader::kShadowTransmittance, "FragmentShadowTransmittance"},
	{MainFragmentShader::kSpray, "FragmentSpray"},
	{MainFragmentShader::kOceanLight, "FragmentOceanLight"},
});
static_assert(InEnumOrder(kMainFragmentShaderNames));

// and its compute entry points, the renderer's passes' kernels
enum class MainKernel : uint16_t
{
	// the backdrop, the transparency's resolve, exposure and tonemapping (the ComputeMain and Composite passes)
	kMain,
	// the scatter passes' blur and denoise
	kScatter,
	kScatterDenoise,
	// the ui's frosted panels' blur, along x then y
	kUiBlurX,
	kUiBlurY,
	// the gpu's culling: a job per draw list and view drawing it (the main pass's phases and the scatter passes' lists by
	// the main views, the shadows' by the shadow views), and the views, main then shadow
	kCull,
	kDepthPyramid,
	// the depth's reprojection
	kDepthSave,
	kDepthReproject,
	// the indirect lighting's (see gi.slang)
	kGiShift,
	kGiVoxelize,
	kGiLightStatic,
	kGiLight,
	kGiFlags,
	kGiTrace,
	kGiProbeUpdate,
	kGiResolve,
	kGiRestore,
	// the traced shadows' (see tracedshadows.slang)
	kShadowClassify,
	kShadowTrace,
	kShadowDenoiseX,
	kShadowDenoiseY,
	// the surface cache's pooling, after the resolve
	kGiCacheFilter,
	// and its storage's, before the resolve: the free pages, and those of the blocks no longer near a surface
	kGiCachePrepare,
	kGiCacheRelease,
	// the near field's (see ginear.slang): its rays, their filter along rows and columns, and their frames
	kGiNear,
	kGiNearX,
	kGiNearY,
	kGiNearTemporal,
	// the emitters' (see emitters.slang): the reservoirs, their reuse and shadow rays, the filter and the frames
	kEmitterSample,
	kEmitterShade,
	kEmitterX,
	kEmitterY,
	kEmitterTemporal,
	// temporal upscaling (FSR 3.1's, see upscale.slang)
	kUpscalePrepareInputs,
	kUpscaleShadingChangePyramid,
	kUpscaleShadingChange,
	kUpscalePrepareReactivity,
	kUpscaleLumaInstability,
	kUpscaleAccumulate,
	kSharpen,
	// the indirect lighting's resolve where the rays trace the BVHs
	kGiResolveTraced,
	// the visibility buffer's shading
	kMainVisibility,
	// and its tiles sorted by the kernel that shades them
	kMainVisibilityClassify,
	// the traced glossy reflections' filter and frames
	kReflectionX,
	kReflectionY,
	kReflectionTemporal,
	// the opaque scene into the transmission texture's level 0, compressed
	kTransmissionCopy,
	// the caustics' photons through the transmissive surfaces, and their light into the shadow transmittance
	kCaustics,
	kCausticsResolve,
	// the pixels whose reflection rays are traced, listed
	kReflectionList,
	// the visibility buffer's reflection rays, traced
	kReflectionTrace,
	// the aerial perspective's volume
	kAerialPerspective,
	// the sky's views from the eyes
	kSkyEyeView,
	kLens,
	// the lens's glare (see lens.slang): the bloom's chain down and up, and the glare's sources
	kBloomDown,
	kBloomUp,
	kFlareSources,
	// the depth of field (see dof.slang)
	kDofTiles,
	kDofTilesDilate,
	kDofPrepare,
	kDofGather,
	kDofComposite,
	// the motion blur (see motionblur.slang)
	kMotionVelocity,
	kMotionTiles,
	kMotionTilesDilate,
	kMotionBlur,
	// the glare's sources tracked from frame to frame
	kFlareTrack,
	// the starburst's near field: the tiles' brightest, and every pixel's spikes
	kStarTiles,
	kStarburst,
	// the glare's sources' sizes, after they are tracked
	kFlareSize,
	// an anamorphic lens's streaks' running sums
	kStreakScan,
	// the emitters' samples for what is newly seen
	kEmitterNew,
	// the surface cache's blocks the frame's pixels will read, before the resolve
	kGiSeen,
	// the world cache's frame of sums folded into its cells' means, and the cells it added to filtered
	kGiWorldFold,
	kGiWorldFilter,
	// the lookups' sides
	kGiSides,
	// the emitters' caustics' photons, their cells' frames folded, and the cells' light at the frame's pixels
	kEmitterCaustics,
	kEmitterCausticCells,
	kEmitterCausticLight,
	// the rough glass's light kept for the next frame
	kGlassHistory,
	// the fog's near volume: its cells lit, and summed along their rays, and how far each's pixels see, first
	kFogScattering,
	kFogIntegrate,
	kFogCull,
	// the clouds: their noises and weather, the frame's rays, and their image
	kCloudNoise,
	kClouds,
	kCloudsResolve,
	// and their shadow's map
	kCloudShadow,
	// and their map in the environment, and what they change of its irradiance
	kCloudEnvironment,
	kCloudIrradiance,
	// what the fog changes of the environment's irradiance, by height
	kFogIrradiance,
	// and their shadow's map's texels that entered at its seams
	kCloudShadowSeam,
	// the indirect lighting's path traced reference's samples, in GI Near's place while its view shows
	kGiNearReference,
	// the final gather's resampled rays' reuse
	kGiNearReuse,
	// the clouds' path traced reference, in the Clouds and Clouds Resolve passes' place while its view shows
	kCloudReference,
	// the clouds' volume about the eye
	kCloudVolume,
	// the ocean's spectrum, and its rows' and columns' transforms each frame
	kOceanSpectrum,
	kOceanRows,
	kOceanColumns,
	// its foam's steps' rows' and columns' transforms
	kOceanFoamRows,
	kOceanFoamColumns,
	// its spray's bursts, and their counts and draw
	kOceanSpray,
	kOceanSprayCount,
	// the sea's path traced reference, after Main Visibility while its view shows
	kOceanReference,
	// the Ocean Light volume's test of the air, its grid, and its blur
	kOceanLightTest,
	kOceanLightGrid,
	kOceanLightBlurX,
	kOceanLightBlurY,
	// diagnostic: the gpu's air at world's probes (SPEEDO_AIR_DUMP)
	kAirProbes,
	// the caustics put back into temporal upscaling's reconstruction
	kUpscaleCaustics,
	// the water's environment
	kOceanEnvironment,
	// diagnostic: the ray query replay's (see gfx/rayquerywatch.h), compiled only where the shaders have the watch: last
	kRayQueryReplay,
	kCount
};
constexpr auto kMainKernelNames = std::to_array<EntryPointName<MainKernel>>({
	{MainKernel::kMain, "ComputeMain"},
	{MainKernel::kScatter, "ComputeScatter"},
	{MainKernel::kScatterDenoise, "ComputeScatterDenoise"},
	{MainKernel::kUiBlurX, "ComputeUiBlurX"},
	{MainKernel::kUiBlurY, "ComputeUiBlurY"},
	{MainKernel::kCull, "ComputeCull"},
	{MainKernel::kDepthPyramid, "ComputeDepthPyramid"},
	{MainKernel::kDepthSave, "ComputeDepthSave"},
	{MainKernel::kDepthReproject, "ComputeDepthReproject"},
	{MainKernel::kGiShift, "ComputeGiShift"},
	{MainKernel::kGiVoxelize, "ComputeGiVoxelize"},
	{MainKernel::kGiLightStatic, "ComputeGiLightStatic"},
	{MainKernel::kGiLight, "ComputeGiLight"},
	{MainKernel::kGiFlags, "ComputeGiFlags"},
	{MainKernel::kGiTrace, "ComputeGiTrace"},
	{MainKernel::kGiProbeUpdate, "ComputeGiProbeUpdate"},
	{MainKernel::kGiResolve, "ComputeGiResolve"},
	{MainKernel::kGiRestore, "ComputeGiRestore"},
	{MainKernel::kShadowClassify, "ComputeShadowClassify"},
	{MainKernel::kShadowTrace, "ComputeShadowTrace"},
	{MainKernel::kShadowDenoiseX, "ComputeShadowDenoiseX"},
	{MainKernel::kShadowDenoiseY, "ComputeShadowDenoiseY"},
	{MainKernel::kGiCacheFilter, "ComputeGiCacheFilter"},
	{MainKernel::kGiCachePrepare, "ComputeGiCachePrepare"},
	{MainKernel::kGiCacheRelease, "ComputeGiCacheRelease"},
	{MainKernel::kGiNear, "ComputeGiNear"},
	{MainKernel::kGiNearX, "ComputeGiNearX"},
	{MainKernel::kGiNearY, "ComputeGiNearY"},
	{MainKernel::kGiNearTemporal, "ComputeGiNearTemporal"},
	{MainKernel::kEmitterSample, "ComputeEmitterSample"},
	{MainKernel::kEmitterShade, "ComputeEmitterShade"},
	{MainKernel::kEmitterX, "ComputeEmitterX"},
	{MainKernel::kEmitterY, "ComputeEmitterY"},
	{MainKernel::kEmitterTemporal, "ComputeEmitterTemporal"},
	{MainKernel::kUpscalePrepareInputs, "ComputeUpscalePrepareInputs"},
	{MainKernel::kUpscaleShadingChangePyramid, "ComputeUpscaleShadingChangePyramid"},
	{MainKernel::kUpscaleShadingChange, "ComputeUpscaleShadingChange"},
	{MainKernel::kUpscalePrepareReactivity, "ComputeUpscalePrepareReactivity"},
	{MainKernel::kUpscaleLumaInstability, "ComputeUpscaleLumaInstability"},
	{MainKernel::kUpscaleAccumulate, "ComputeUpscaleAccumulate"},
	{MainKernel::kSharpen, "ComputeSharpen"},
	{MainKernel::kGiResolveTraced, "ComputeGiResolveTraced"},
	{MainKernel::kMainVisibility, "ComputeMainVisibility"},
	{MainKernel::kMainVisibilityClassify, "ComputeMainVisibilityClassify"},
	{MainKernel::kReflectionX, "ComputeReflectionX"},
	{MainKernel::kReflectionY, "ComputeReflectionY"},
	{MainKernel::kReflectionTemporal, "ComputeReflectionTemporal"},
	{MainKernel::kTransmissionCopy, "ComputeTransmissionCopy"},
	{MainKernel::kCaustics, "ComputeCaustics"},
	{MainKernel::kCausticsResolve, "ComputeCausticsResolve"},
	{MainKernel::kReflectionList, "ComputeReflectionList"},
	{MainKernel::kReflectionTrace, "ComputeReflectionTrace"},
	{MainKernel::kAerialPerspective, "ComputeAerialPerspective"},
	{MainKernel::kSkyEyeView, "ComputeSkyEyeView"},
	{MainKernel::kLens, "ComputeLens"},
	{MainKernel::kBloomDown, "ComputeBloomDown"},
	{MainKernel::kBloomUp, "ComputeBloomUp"},
	{MainKernel::kFlareSources, "ComputeFlareSources"},
	{MainKernel::kDofTiles, "ComputeDofTiles"},
	{MainKernel::kDofTilesDilate, "ComputeDofTilesDilate"},
	{MainKernel::kDofPrepare, "ComputeDofPrepare"},
	{MainKernel::kDofGather, "ComputeDofGather"},
	{MainKernel::kDofComposite, "ComputeDofComposite"},
	{MainKernel::kMotionVelocity, "ComputeMotionVelocity"},
	{MainKernel::kMotionTiles, "ComputeMotionTiles"},
	{MainKernel::kMotionTilesDilate, "ComputeMotionTilesDilate"},
	{MainKernel::kMotionBlur, "ComputeMotionBlur"},
	{MainKernel::kFlareTrack, "ComputeFlareTrack"},
	{MainKernel::kStarTiles, "ComputeStarTiles"},
	{MainKernel::kStarburst, "ComputeStarburst"},
	{MainKernel::kFlareSize, "ComputeFlareSize"},
	{MainKernel::kStreakScan, "ComputeStreakScan"},
	{MainKernel::kEmitterNew, "ComputeEmitterNew"},
	{MainKernel::kGiSeen, "ComputeGiSeen"},
	{MainKernel::kGiWorldFold, "ComputeGiWorldFold"},
	{MainKernel::kGiWorldFilter, "ComputeGiWorldFilter"},
	{MainKernel::kGiSides, "ComputeGiSides"},
	{MainKernel::kEmitterCaustics, "ComputeEmitterCaustics"},
	{MainKernel::kEmitterCausticCells, "ComputeEmitterCausticCells"},
	{MainKernel::kEmitterCausticLight, "ComputeEmitterCausticLight"},
	{MainKernel::kGlassHistory, "ComputeGlassHistory"},
	{MainKernel::kFogScattering, "ComputeFogScattering"},
	{MainKernel::kFogIntegrate, "ComputeFogIntegrate"},
	{MainKernel::kFogCull, "ComputeFogCull"},
	{MainKernel::kCloudNoise, "ComputeCloudNoise"},
	{MainKernel::kClouds, "ComputeClouds"},
	{MainKernel::kCloudsResolve, "ComputeCloudsResolve"},
	{MainKernel::kCloudShadow, "ComputeCloudShadow"},
	{MainKernel::kCloudEnvironment, "ComputeCloudEnvironment"},
	{MainKernel::kCloudIrradiance, "ComputeCloudIrradiance"},
	{MainKernel::kFogIrradiance, "ComputeFogIrradiance"},
	{MainKernel::kCloudShadowSeam, "ComputeCloudShadowSeam"},
	{MainKernel::kGiNearReference, "ComputeGiNearReference"},
	{MainKernel::kGiNearReuse, "ComputeGiNearReuse"},
	{MainKernel::kCloudReference, "ComputeCloudReference"},
	{MainKernel::kCloudVolume, "ComputeCloudVolume"},
	{MainKernel::kOceanSpectrum, "ComputeOceanSpectrum"},
	{MainKernel::kOceanRows, "ComputeOceanRows"},
	{MainKernel::kOceanColumns, "ComputeOceanColumns"},
	{MainKernel::kOceanFoamRows, "ComputeOceanFoamRows"},
	{MainKernel::kOceanFoamColumns, "ComputeOceanFoamColumns"},
	{MainKernel::kOceanSpray, "ComputeOceanSpray"},
	{MainKernel::kOceanSprayCount, "ComputeOceanSprayCount"},
	{MainKernel::kOceanReference, "ComputeOceanReference"},
	{MainKernel::kOceanLightTest, "ComputeOceanLightTest"},
	{MainKernel::kOceanLightGrid, "ComputeOceanLightGrid"},
	{MainKernel::kOceanLightBlurX, "ComputeOceanLightBlurX"},
	{MainKernel::kOceanLightBlurY, "ComputeOceanLightBlurY"},
	{MainKernel::kAirProbes, "ComputeAirProbes"},
	{MainKernel::kUpscaleCaustics, "ComputeUpscaleCaustics"},
	{MainKernel::kOceanEnvironment, "ComputeOceanEnvironment"},
	{MainKernel::kRayQueryReplay, "ComputeRayQueryReplay"},
});
static_assert(InEnumOrder(kMainKernelNames));
static_assert(std::to_underlying(MainKernel::kRayQueryReplay) + 1 == std::to_underlying(MainKernel::kCount));

// an entry point compiled without some of the shaders' layer groups (skipped: SHADER_TYPES_LAYERS_*, the value of their
// specialization constant)
template <typename EntryPoint>
struct EntryPointSpecialization
{
	EntryPoint entryPoint;
	uint16_t skipped;
};

// what the main layout's entry points are compiled without for a format that has no specialization constants (DXIL:
// rhi::HasSpecializationConstants), beside whole: each a compile of its own (the forward fragments' the longest there
// are), so not what every frame could do without, but what weighs most in the frames there are. a frame draws with the one
// that leaves out most of what it can do without (Specialization). the forward fragments, for materials with and without
// an extended layer: without the traced paths' options that are off by default, and the sea (which most scenes don't stand
// on) or its mirror, and without the debug views (the world cache with them, off by default) or only those that trace rays
// of their own. whole they are twice the size, more than WARP compiles (docs/backends-plan.md)
namespace specializations
{
constexpr uint16_t kPaths = SHADER_TYPES_LAYERS_PATH_SAMPLES | SHADER_TYPES_LAYERS_GLASS_REFLECTIONS;
constexpr uint16_t kState = SHADER_TYPES_LAYERS_WORLD | SHADER_TYPES_LAYERS_DEBUG;
constexpr uint16_t kLand = SHADER_TYPES_LAYERS_OCEAN;
constexpr uint16_t kSea = SHADER_TYPES_LAYERS_OCEAN_MIRROR;
constexpr uint16_t kPlain = SHADER_TYPES_LAYERS_EXTENDED;
} // namespace specializations
constexpr auto kMainFragmentSpecializations = std::to_array<EntryPointSpecialization<MainFragmentShader>>({
	{MainFragmentShader::kMain, specializations::kPaths | specializations::kLand | specializations::kState},
	{MainFragmentShader::kMain, specializations::kPaths | specializations::kLand | specializations::kState | specializations::kPlain},
	{MainFragmentShader::kMain, specializations::kPaths | specializations::kLand | SHADER_TYPES_LAYERS_DEBUG_RAYS},
	{MainFragmentShader::kMain, specializations::kPaths | specializations::kLand | SHADER_TYPES_LAYERS_DEBUG_RAYS | specializations::kPlain},
	{MainFragmentShader::kMain, specializations::kPaths | specializations::kSea | specializations::kState},
	{MainFragmentShader::kMain, specializations::kPaths | specializations::kSea | specializations::kState | specializations::kPlain},
	{MainFragmentShader::kTransparent, specializations::kPaths | specializations::kLand | specializations::kState},
	{MainFragmentShader::kTransparent, specializations::kPaths | specializations::kLand | specializations::kState | specializations::kPlain},
	{MainFragmentShader::kTransparent, specializations::kPaths | specializations::kLand | SHADER_TYPES_LAYERS_DEBUG_RAYS},
	{MainFragmentShader::kTransparent, specializations::kPaths | specializations::kLand | SHADER_TYPES_LAYERS_DEBUG_RAYS | specializations::kPlain},
	{MainFragmentShader::kTransparent, specializations::kPaths | specializations::kSea | specializations::kState},
	{MainFragmentShader::kTransparent, specializations::kPaths | specializations::kSea | specializations::kState | specializations::kPlain},
	{MainFragmentShader::kScatter, specializations::kPlain},
});
constexpr auto kMainKernelSpecializations = std::to_array<EntryPointSpecialization<MainKernel>>({
	{MainKernel::kMainVisibility, specializations::kPlain},
	{MainKernel::kMainVisibility, specializations::kLand | specializations::kState},
	{MainKernel::kMainVisibility, specializations::kLand | specializations::kState | specializations::kPlain},
	{MainKernel::kMainVisibility, specializations::kSea | specializations::kState},
	{MainKernel::kMainVisibility, specializations::kSea | specializations::kState | specializations::kPlain},
	{MainKernel::kReflectionTrace, SHADER_TYPES_LAYERS_GLASS_REFLECTIONS},
	{MainKernel::kReflectionTrace, SHADER_TYPES_LAYERS_GLASS_REFLECTIONS | SHADER_TYPES_LAYERS_GLASS},
});

// of what an entry point is compiled without, the most a frame that can do without skipped can take (0, whole, where it
// can take none)
template <typename EntryPoint, size_t Count>
[[nodiscard]] constexpr uint16_t CompiledSpecialization(
	const std::array<EntryPointSpecialization<EntryPoint>, Count>& compiled, EntryPoint entryPoint, uint16_t skipped)
{
	// (without the glass, no path takes a reflection at it either)
	if ((skipped & SHADER_TYPES_LAYERS_GLASS) != 0)
		skipped |= SHADER_TYPES_LAYERS_GLASS_REFLECTIONS;
	uint16_t best = 0;
	for (const auto& specialization : compiled)
		if (specialization.entryPoint == entryPoint && (specialization.skipped & ~skipped) == 0 && std::popcount(specialization.skipped) > std::popcount(best))
			best = specialization.skipped;
	return best;
}
// (a frame's by default; one of a debug view, as the visual checks'; and one that needs everything)
static_assert(
	CompiledSpecialization(
		kMainFragmentSpecializations, MainFragmentShader::kTransparent,
		SHADER_TYPES_LAYERS_WORLD | SHADER_TYPES_LAYERS_DEBUG | SHADER_TYPES_LAYERS_OCEAN | SHADER_TYPES_LAYERS_GLASS | SHADER_TYPES_LAYERS_PATH_SAMPLES |
			SHADER_TYPES_LAYERS_EMITTERS) == (specializations::kPaths | specializations::kLand | specializations::kState));
static_assert(
	CompiledSpecialization(
		kMainFragmentSpecializations, MainFragmentShader::kMain,
		SHADER_TYPES_LAYERS_DEBUG_RAYS | SHADER_TYPES_LAYERS_CLOUDS | SHADER_TYPES_LAYERS_OCEAN | SHADER_TYPES_LAYERS_GLASS_REFLECTIONS | SHADER_TYPES_LAYERS_PATH_SAMPLES) ==
	(specializations::kPaths | specializations::kLand | SHADER_TYPES_LAYERS_DEBUG_RAYS));
static_assert(CompiledSpecialization(kMainFragmentSpecializations, MainFragmentShader::kMain, SHADER_TYPES_LAYERS_EXTENDED) == 0);
static_assert(CompiledSpecialization(kMainKernelSpecializations, MainKernel::kGiNear, SHADER_TYPES_LAYERS_HIT_BESIDE) == 0);

// the specialization a pipeline of the main layout's entry point takes in a frame that can do without skipped
// (SHADER_TYPES_LAYERS_*): all of it where the shaders have specialization constants, else of what is compiled
[[nodiscard]] constexpr uint16_t Specialization(MainFragmentShader fragmentShader, uint16_t skipped)
{
	return rhi::HasSpecializationConstants(kShaderFormat) ? skipped : CompiledSpecialization(kMainFragmentSpecializations, fragmentShader, skipped);
}
[[nodiscard]] constexpr uint16_t Specialization(MainKernel kernel, uint16_t skipped)
{
	return rhi::HasSpecializationConstants(kShaderFormat) ? skipped : CompiledSpecialization(kMainKernelSpecializations, kernel, skipped);
}

// a compute pipeline of the main layout's kernel, in a frame that can do without skipped
[[nodiscard]] constexpr rhi::ComputePipelineVariant KernelVariant(MainKernel kernel, uint16_t skipped = 0)
{
	return {.entryPoint = std::to_underlying(kernel), .specialization = Specialization(kernel, skipped)};
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
