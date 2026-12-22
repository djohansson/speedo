#pragma once

#include <gfx/environment.h>
#include <gfx/framequeues.h>
#include <gfx/gpu.h>
#include <gfx/indirectlight.h>
#include <gfx/lens.h>
#include <gfx/asset.h>
#include <gfx/model.h>
#include <gfx/ocean.h>
#include <gfx/physicalcamera.h>
#include <gfx/renderoutput.h>
#include <gfx/shaderlayouts.h>
#include <gfx/shaders/types/frame.h>
#include <gfx/shaders/types/ui.h>
#include <gfx/shaders/types/view.h>
#include <gfx/upscaling.h>

#include <core/cancelled.h>
#include <core/concurrentaccess.h>
#include <core/std_extra.h>

#include <array>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <filesystem>
#include <limits>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace core
{
class TaskExecutor;
} // namespace core

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

// how the camera's autofocus picks what to focus at (see Scene::Settings::focusMode), as a system camera's modes:
// a single point at the view's center, a zone around it, the whole view (the nearest subject), or by hand
enum class FocusMode : uint8_t
{
	kSpot,
	kZone,
	kWide,
	kManual,
};

[[nodiscard]] constexpr std::string_view FocusModeName(FocusMode mode) noexcept
{
	switch (mode)
	{
	case FocusMode::kZone: return "zone";
	case FocusMode::kWide: return "wide";
	case FocusMode::kManual: return "manual";
	case FocusMode::kSpot:
	default: return "spot";
	}
}

[[nodiscard]] constexpr std::optional<FocusMode> ParseFocusMode(std::string_view text) noexcept
{
	for (auto mode : {FocusMode::kSpot, FocusMode::kZone, FocusMode::kWide, FocusMode::kManual})
		if (text == FocusModeName(mode))
			return mode;
	return std::nullopt;
}

class Renderer;
class Views;

// a view's physical camera (Scene::Settings::cameras: a view of the split screen each; the sensor, the focal length and
// the lens's pin are Views'), set from the ui, read by the draw thread
struct ViewCamera
{
	// its exposure (see gfx/physicalcamera.h): its mode (camera::ExposureMode; the camera popup > Mode: program against
	// manual and the priorities; SPEEDO_EXPOSURE_MODE, SPEEDO_AUTO_EXPOSURE=0 for manual; auto exposure on by default since
	// 2026-10-26, the user's call with the sky's time of day, and a program mode since 2026-11-05: the camera chooses its
	// aperture, shutter and ISO for the exposure auto exposure asks for, see camera::Choose) and what is set (the
	// aperture, shutter and ISO: all of them in manual, one of them pinned in a priority mode, none in program;
	// SPEEDO_APERTURE, SPEEDO_SHUTTER, SPEEDO_ISO; sunny sixteen by default, which exposes a unit of radiance as white, the
	// renderer's 0 stops: captures compared at a fixed exposure take SPEEDO_AUTO_EXPOSURE=0 as before); and the view's image
	// is scaled by 2^exposureStops more (the camera popup > Compensation: an exposure compensation)
	std::atomic<float> exposureStops = 0.0F;
	std::atomic<uint8_t> exposureMode = static_cast<uint8_t>(camera::ExposureMode::kProgram);
	std::atomic<float> aperture = camera::Exposure{}.aperture;
	std::atomic<float> shutter = camera::Exposure{}.shutter;
	std::atomic<float> iso = camera::Exposure{}.iso;
	[[nodiscard]] bool AutoExposure() const noexcept { return exposureMode.load(std::memory_order_relaxed) != static_cast<uint8_t>(camera::ExposureMode::kManual); }
	// its lens (see gfx/lens.h: an index into lens::Lenses(), lens::kDefaultLens by default, 0 the pinhole, which shows
	// the view as it is; the camera popup > Lens, SPEEDO_LENS=<key>): a prime pins the view's focal length (see
	// Views::SetLens) and the aperture's range (see Scene::GetExposureLimits), and the Lens pass draws what it does to the
	// view (its vignetting, its lateral chromatic aberration and its distortion, see LensData; the glare follows)
	std::atomic<uint32_t> lens = static_cast<uint32_t>(lens::DefaultLens());
	// and whether its glare is drawn (the bloom it veils the view with, the pinhole's too, and a prime's ghosts and
	// starbursts of the bright blobs the view holds, see lens.slang and flare.slang; the camera popup > Lens Glare,
	// SPEEDO_LENS_GLARE=0 without)
	std::atomic<bool> lensGlare = true;
	// and what it focuses at (the depth of field, see dof.slang; a real lens's, the pinhole's everything), as a system
	// camera's autofocus modes have it (FocusMode; the camera popup > Focus, SPEEDO_FOCUS=spot|zone|wide|<meters>, which
	// Copy Scene writes): what is under the view's center spot (SHADER_TYPES_FOCUS_SPOT of the view each way, a single
	// point's), its center zone (SHADER_TYPES_FOCUS_ZONE), the nearest thing anywhere in the view (wide: the nearest tenth
	// of its pixels, as an auto area picks the nearest subject), or focusDistance, meters (manual); and whether the
	// autofocus follows continuously (AF-C) or holds what it last acquired (AF-S: the camera popup > Focus > Focus Now
	// acquires again, SPEEDO_FOCUS_CONTINUOUS=0 holds the first)
	std::atomic<uint8_t> focusMode = static_cast<uint8_t>(FocusMode::kSpot);
	std::atomic<float> focusDistance = 2.0F;
	std::atomic<bool> focusContinuous = true;
	std::atomic<bool> focusAcquire = false; // a request (Focus Now), taken by the draw thread
	// and whether what moves while its shutter is open smears (the motion blur, see motionblur.slang; the camera popup >
	// Motion Blur, SPEEDO_MOTION_BLUR=0 without) and whether its sensor's shot noise at the ISO shows (the grain, see
	// SharpenLens; the camera popup > Grain, SPEEDO_GRAIN=0 without), each with a real lens, which Copy Scene writes
	std::atomic<bool> motionBlur = true;
	std::atomic<bool> grain = true;

	// sets every setting to another camera's (a view View > Layout adds takes the first view's; the request,
	// focusAcquire, isn't a setting)
	void CopyFrom(const ViewCamera& other) noexcept
	{
		auto copy = [](auto& target, const auto& source) { target.store(source.load(std::memory_order_relaxed), std::memory_order_relaxed); };
		copy(exposureStops, other.exposureStops);
		copy(exposureMode, other.exposureMode);
		copy(aperture, other.aperture);
		copy(shutter, other.shutter);
		copy(iso, other.iso);
		copy(lens, other.lens);
		copy(lensGlare, other.lensGlare);
		copy(focusMode, other.focusMode);
		copy(focusDistance, other.focusDistance);
		copy(focusContinuous, other.focusContinuous);
		copy(motionBlur, other.motionBlur);
		copy(grain, other.grain);
	}
};

// what is drawn, and how it is lit: the installed model (with its materials, textures, animation and lights), image
// (on the default material) and environment (and its dominant lights), the default resources standing in for what
// they don't have, and the renderer drawing them through the views. loads run in load tasks and install on the draw
// thread (through RHI::drawCalls); the ui reads and changes the settings and the animation.
class Scene final
{
public:
	// set from the ui, read by the draw thread
	struct Settings
	{
		// whether the dominant light merges with a model's light from the same direction (View > Environment...,
		// SPEEDO_MERGE_LIGHTS=0 to start without)
		std::atomic<bool> mergeLights = true;
		// whether the lights cast shadows (View > Rendering Features > Shadows, SPEEDO_SHADOWS=0 to start without)
		std::atomic<bool> shadows = true;
		// whether the brightest lights' shadows are traced through the model's BVHs (FrameInputs::tracedShadows; View >
		// Ray Traced Shadows, SPEEDO_TRACED_SHADOWS=0 to start with the atlas's alone)
		std::atomic<bool> tracedShadows = true;
		// and at every pixel rather than where the atlas isn't sure (SPEEDO_TRACED_SHADOWS=all, for comparisons)
		std::atomic<bool> tracedShadowsEverywhere = false;
		// whether the smooth surfaces' reflections and the transmissive ones' refractions are traced, through the device's
		// ray queries or, where it has none, gfx's BVHs (FrameInputs::tracedReflections and tracedRefractions; View >
		// Rendering Features > Ray Traced Reflections and Ray Traced Refractions, SPEEDO_TRACED_REFLECTIONS=0 and
		// SPEEDO_TRACED_REFRACTIONS=0 to start without)
		std::atomic<bool> tracedReflections = true;
		// (the refractions on through the BVHs too, as with ray queries: without, what glass shows behind it is looked up in
		// the frame drawn so far, which holds nothing out of view and bends nothing)
		std::atomic<bool> tracedRefractions = true;
		// how many transmissive surfaces a refraction's path, the visibility buffer's glossy reflection's and a caustic's
		// photon go through at most, 1 to SHADER_TYPES_GLASS_SURFACE_MOST (15; FrameInputs::glassSurfaceCount; View > Ray
		// Tracing..., SPEEDO_GLASS_SURFACE_COUNT), or 0 for the device's: 8 with ray queries, 4 through the BVHs
		// (Scene::GetGlassSurfaceCount)
		std::atomic<uint32_t> glassSurfaceCount = 0;
		// how many metals a reflection's path goes on off along their lobes, and a refraction's, 0 to
		// SHADER_TYPES_METAL_BOUNCE_MOST each (FrameInputs::reflectionMetalBounceCount, refractionMetalBounceCount; View >
		// Ray Tracing..., Metal Bounces under Reflections and under Refractions; SPEEDO_REFLECTION_METAL_BOUNCE_COUNT,
		// SPEEDO_REFRACTION_METAL_BOUNCE_COUNT): what a metal shows is its reflection, and where metals face each other,
		// each the other's; past the count a metal is shaded where the path met it, what it reflects the indirect
		// lighting's. a refraction's none by default: what glass shows of the metals behind it is costly where that is
		// most of it (glass-of-water's frame 19.9 to 24.3 ms at 1440p with one), and changed little
		static constexpr uint32_t kDefaultReflectionMetalBounceCount = 1;
		static constexpr uint32_t kDefaultRefractionMetalBounceCount = 0;
		std::atomic<uint32_t> reflectionMetalBounceCount = kDefaultReflectionMetalBounceCount;
		std::atomic<uint32_t> refractionMetalBounceCount = kDefaultRefractionMetalBounceCount;
		// whether a path takes the reflection of every glass surface it goes into, a ray each, where it takes none past the
		// first (FrameInputs::glassReflections; View > Ray Tracing..., Every Surface's Reflection under Glass Surfaces;
		// SPEEDO_GLASS_REFLECTIONS): what a glass's far surfaces mirror, the lights beside a carafe on its back wall. off by
		// default for its cost where glass is most of the view
		std::atomic<bool> glassReflections = false;
		// the glossy reflections' ray budget: a ray every n-th pixel each way, 1, 2 or 4 (FrameInputs::reflectionStride;
		// View > Ray Tracing..., SPEEDO_REFLECTION_STRIDE), or 0 for the device's: every 2nd with ray queries, every 4th
		// through the BVHs (Scene::GetReflectionStride)
		std::atomic<uint32_t> reflectionStride = 0;
		// how the rays are traced: the device's ray queries (1, where it has them: Scene::SupportsHardwareRayQueries), gfx's
		// BVHs (0), or -1 the default: the ray queries where the device has them, but on macOS, where they are opt in
		// (SPEEDO_RAY_QUERY=1: Metal's ray tracing restarts the gpu now and then). View > Rendering Features > Ray
		// Tracing..., Ray Queries. a change compiles the shaders' other variant and loads the model again with its
		// structures (Scene::TakeModelReload), then switches both at once (see Scene::IsSwitchingRayQueries)
		std::atomic<int32_t> hardwareRayQueries = -1;
		// whether the fragments' sharp reflections are traced too, a ray every pixel of the blended and transmissive
		// surfaces (FrameInputs::fragmentReflections; View > Ray Tracing..., SPEEDO_FRAGMENT_REFLECTIONS=0 or 1): 1, 0, or
		// -1 for the device's: on with ray queries, off through the BVHs (Bistro's windows at night: 19 ms a frame there)
		std::atomic<int32_t> fragmentReflections = -1;
		// whether transmission without KHR_materials_volume is a solid, refracting into it and out of it, rather than
		// glTF's infinitely thin wall, which bends nothing (FrameInputs::solidTransmission; View > Rendering Features >
		// Solid Transmission, SPEEDO_SOLID_TRANSMISSION=1): the glTF research set's dielectrics, pbrt's solids, which its
		// references' Cycles refracts as solids (on where a model comes with the set's conditions: the user's call,
		// 2026-11-22)
		std::atomic<bool> solidTransmission = false;
		// whether the transmissive surfaces refract the lights' light into caustics, traced as the refractions are
		// (FrameInputs::caustics; View > Rendering Features > Caustics, SPEEDO_CAUSTICS=0 to start without: they tint it as it goes straight through)
		// (on through the BVHs too, as with ray queries)
		std::atomic<bool> caustics = true;
		// whether emissive surfaces light the scene as lights do (FrameInputs::emissiveLights; View > Rendering Features > Global Illumination... > Emissive Lights,
		// SPEEDO_EMISSIVE_LIGHTS=0 to start without: the indirect lighting's rays then take their emission as they meet them)
		std::atomic<bool> emissiveLights = true;
		// whether the models loaded from now on get their BVHs (see ModelBvh), which the traced shadows, the emitters' light and the
		// indirect lighting's rays need (the renderer leaves those out without them): off for a scene that traces no rays
		// (the file browser's preview)
		std::atomic<bool> modelBvhs = true;
		// whether the views skip the draws outside their frustum (View > Rendering Features > Culling, SPEEDO_CULLING=0 to start without)
		std::atomic<bool> culling = true;
		// whether each fragment loops over only the lights that may reach its cluster (View > Rendering Features > Clustered Lights,
		// SPEEDO_CLUSTERED_LIGHTS=0 to start without: over all of them)
		std::atomic<bool> clusteredLights = true;
		// whether the renderer keeps a copy of each frame's lights and shadow views (Renderer::GetLightCapture), for the
		// ui's light gizmos (View > Lights)
		std::atomic<bool> captureLights = false;
		// each view's physical camera (see ViewCamera: a view of the split screen each)
		std::array<ViewCamera, SHADER_TYPES_SPLIT_VIEW_COUNT> cameras{};
		// the tonemapper (SHADER_TYPES_TONEMAPPER_*)
		std::atomic<uint32_t> tonemapper = SHADER_TYPES_TONEMAPPER_PBR_NEUTRAL;
		// what the views show (SHADER_TYPES_DEBUG_VIEW_*: the light, or a debug view of the surfaces or the lighting; View > Debug
		// View, SPEEDO_DEBUG_VIEW)
		std::atomic<uint32_t> debugView = SHADER_TYPES_DEBUG_VIEW_NONE;
		// whether the indirect lighting runs (see FrameInputs::indirectLighting; View > Rendering Features > Global Illumination... > Indirect Lighting; on by default
		// since 2026-10-22, SPEEDO_GI=0 to start without it)
		std::atomic<bool> indirectLighting = true;
		// whether its rays trace the model's triangles (its BVHs, see gfx/bvh.h) or walk the voxels (FrameInputs::traceTriangles;
		// View > Rendering Features > Global Illumination... > Rays; triangles by default, SPEEDO_GI_TRACE=voxels to start with the voxels)
		std::atomic<bool> traceTriangles = true;
		// the indirect lighting's voxels along the scene's longest axis (FrameInputs::giResolution; View > Rendering Features > Global Illumination...
		// > Resolution, SPEEDO_GI_RESOLUTION to start with another): 0, the default, for the quality's (Scene::GetGiQuality),
		// finer for light through narrow openings
		std::atomic<uint32_t> giResolution = 0;
		// the indirect lighting's quality (gi::kQualities; View > Rendering Features > Global Illumination... > Quality,
		// SPEEDO_GI_QUALITY to start with another): what the resolution, the warm-up's rays and the final gather's stride
		// are where they are left to it, and the probes' ray budget. 0, the default, for the rendering's quality's
		// (gi::QualityOf), else an index of gi::kQualities plus one
		std::atomic<uint8_t> giQuality = 0;
		// whether the surface cache refines the probes' light (FrameInputs::giSurfaceCache; View > Rendering Features > Global Illumination... > Surface
		// Cache; on by default, SPEEDO_GI_CACHE=0 to start without it)
		std::atomic<bool> giSurfaceCache = true;
		// and the rays a voxel traces an update while its cache warms up (FrameInputs::giCacheWarmRayCount; View > Rendering
		// Features > Global Illumination... > Warm-Up Rays, SPEEDO_GI_CACHE_WARM_RAYS to start with another): 0, the
		// default, for the quality's
		std::atomic<uint32_t> giCacheWarmRayCount = 0;
		// and where the surfaces' lookups take that light from (FrameInputs::giWorldGrid; View > Rendering Features > Global
		// Illumination... > Light Store, SPEEDO_GI_WORLD=1 to start with the grid): the clipmap's voxels, the default, or the
		// world cache's cells (docs/world-cache-plan.md), whose storage is only held while they are chosen
		std::atomic<bool> giWorldGrid = false;
		// whether the shading takes the near field's rays near other surfaces (FrameInputs::giNearField; View > Rendering
		// Features > Global Illumination... > Near Field; on by default, SPEEDO_GI_NEAR=0 to start without it)
		std::atomic<bool> giNearField = true;
		// and how near what its rays meet is a contact, in voxels (FrameInputs::giNearContact; View > Rendering Features > Global Illumination... > Near
		// Field Contact, SPEEDO_GI_NEAR_CONTACT to start with another)
		std::atomic<float> giNearContact = gi::kDefaultNearContact;
		// and every how many pixels each way its rays are traced (FrameInputs::giNearStride: 2, a quarter of the pixels, or 4, a
		// sixteenth, gi::kDefaultNearStride; View > Rendering Features > Global Illumination... > Near Field Rays, SPEEDO_GI_NEAR_STRIDE to start with another)
		std::atomic<uint32_t> giNearStride = gi::kDefaultNearStride;
		// and whether the near field is accumulated over frames (FrameInputs::giNearTemporal; View > Rendering Features > Global Illumination... > Near
		// Field Over Frames, SPEEDO_GI_NEAR_TEMPORAL=0 to start without)
		std::atomic<bool> giNearTemporal = true;
		// whether the opaque surfaces' indirect light is gathered by rays a pixel instead of read from the voxels around it
		// (FrameInputs::giGather; View > Rendering Features > Global Illumination... > Final Gather, SPEEDO_GI_GATHER=0 to
		// start without it; on by default, the user's call, 2026-11-27, having compared the two), and every how many
		// pixels each way its rays are traced (1, 2 or 4, or 0, the default, for the quality's, Scene::GetGatherStride;
		// Final Gather Rays, SPEEDO_GI_GATHER_STRIDE)
		std::atomic<bool> giGather = true;
		std::atomic<uint32_t> giGatherStride = 0;
		// the rendering's quality (quality::kLevels; View > Quality, SPEEDO_QUALITY=low|medium|high): the level the presets
		// left to it take, each its own of the same name (upscaling, giQuality, fogQuality, cloudQuality). 0, the default,
		// for the device's (low through the BVHs, high with ray queries, quality::LevelOf; Scene::GetQuality), else an
		// index of quality::kLevels plus one
		std::atomic<uint8_t> quality = 0;
		// temporal upscaling (FrameInputs::upscaling; View > Upscaling, SPEEDO_UPSCALING; by default the quality's,
		// Upscaling::kByQuality: performance, balanced or quality; Scene::GetUpscaling): a change resizes what is sized
		// after the output, before the next frame (see NeedsResize)
		std::atomic<Upscaling> upscaling = Upscaling::kByQuality;
		// the environment's intensity (radiance scale) and rotation about +y (degrees), and whether it is drawn as the
		// backdrop (see PushConstants::environmentIntensity)
		std::atomic<float> environmentIntensity = 1.0F;
		std::atomic<float> environmentRotationDegrees = 0.0F;
		std::atomic<bool> environmentBackdrop = true;
		// whether the physical sky stays on under a model's directional light, which otherwise replaces it, sun, sky and
		// air (View > Environment... > Sky with the Model's Lights, SPEEDO_SKY_WITH_MODEL_LIGHTS=1; off by default, the
		// user's call, 2026-11-22)
		std::atomic<bool> skyWithModelLights = false;
		// the sky's time of day (hours of local solar time, 0 to 24), latitude (degrees, north positive) and day of the
		// year, which put its sun (see environment::SunDirection; View > Environment..., SPEEDO_TIME_OF_DAY,
		// SPEEDO_LATITUDE, SPEEDO_DAY_OF_YEAR), and whether the time advances, and how fast, in multiples of real time
		// (View > Environment... > Advance Time and Time Speed, SPEEDO_TIME_SPEED: by default it advances, see
		// environment::kSkyDefaultTimeSpeed); the draw thread advances it
		std::atomic<float> timeOfDay = environment::kSkyDefaultTimeOfDay;
		std::atomic<float> latitude = environment::kSkyDefaultLatitude;
		std::atomic<float> dayOfYear = environment::kSkyDefaultDayOfYear;
		// and the year, which the moon's place and phase go by (and the stars' a little): this one by default, the user's
		// call (View > Environment... > Year, SPEEDO_YEAR, which Copy Scene always writes)
		std::atomic<int> year = environment::CurrentYear();
		std::atomic<bool> advanceTime = true;
		std::atomic<float> timeSpeed = environment::kSkyDefaultTimeSpeed;
		// how clear the sky's air is: how far one sees through it, km (see environment::SkyAerosols;
		// View > Environment... > Visibility, SPEEDO_VISIBILITY): the sky, its sun's light and the aerial perspective go
		// by it
		std::atomic<float> visibility = environment::kSkyDefaultVisibility;
		// the aerial perspective, where the environment is the sky (FrameInputs::aerialPerspective; View > Environment... >
		// Aerial Perspective, SPEEDO_AERIAL_PERSPECTIVE=0 to start without), and its light shafts, the sun's shadows in the air
		// (View > Environment... > Light Shafts, SPEEDO_LIGHT_SHAFTS=0); and the scene's unit in meters (see
		// gfx::SceneUnit; View > Units, SPEEDO_UNITS or SPEEDO_METERS_PER_UNIT), which the air's thickness, the lights'
		// falloff and the ground plane's checker go by
		std::atomic<bool> aerialPerspective = true;
		std::atomic<bool> lightShafts = true;
		std::atomic<float> metersPerUnit = 1.0F;
		// the fog near the ground, in the aerial perspective's air (see AerialPerspectiveData::fog;
		// View > Environment... > Fog, SPEEDO_FOG=0 to start without), its visibility at the ground (km; Fog Visibility,
		// SPEEDO_FOG_VISIBILITY) and the scale height its density falls by (m; Fog Height, SPEEDO_FOG_HEIGHT): a clear
		// day's by default
		std::atomic<bool> fog = true;
		// and whether there is fog where the physical sky doesn't light the scene (a panorama, a uniform environment, the
		// model's own outdoor lights: see IsSkyLighting), off by default (their light has its air already; SPEEDO_FOG=1 on),
		// lit by the strongest directional light and the light around (docs/volumetrics-plan.md, step 2). the fog's other
		// settings are the same either way
		std::atomic<bool> fogWithoutSky = false;
		std::atomic<float> fogVisibility = environment::kFogDefaultVisibility;
		std::atomic<float> fogHeight = environment::kFogDefaultHeight;
		// how finely its near volume is cut (environment::kFogQualities; Fog > Fog Quality, SPEEDO_FOG_QUALITY to start
		// with another): 0, the default, for the rendering's quality's (environment::FogQualityOf), else an index of
		// environment::kFogQualities plus one
		std::atomic<uint8_t> fogQuality = 0;
		// and what it scatters of what it takes, its colour, per channel 0 to 1 (Fog Colour, SPEEDO_FOG_COLOR=r,g,b), and its
		// phase's asymmetry (Fog Anisotropy, SPEEDO_FOG_ANISOTROPY; see environment::kFogDefaultAnisotropy)
		std::array<std::atomic<float>, 3> fogAlbedo{environment::kFogDefaultAlbedo, environment::kFogDefaultAlbedo, environment::kFogDefaultAlbedo};
		std::atomic<float> fogAnisotropy = environment::kFogDefaultAnisotropy;
		// and its banks, a second layer low and dense lying in banks and wisps, drifting with the wind (see
		// environment::kFogBankDefault*; Fog > Fog Banks, SPEEDO_FOG_BANKS=1 and SPEEDO_FOG_BANK_*), off by default, with the
		// fog alone: their visibility within a bank (km), their scale height (m), the share of the ground they cover, their
		// size (m); they drift with the wind (windSpeed)
		std::atomic<bool> fogBanks = true;
		std::atomic<float> fogBankVisibility = environment::kFogBankDefaultVisibility;
		std::atomic<float> fogBankHeight = environment::kFogBankDefaultHeight;
		std::atomic<float> fogBankCoverage = environment::kFogBankDefaultCoverage;
		std::atomic<float> fogBankSize = environment::kFogBankDefaultSize;
		// the wind (see environment::kDefaultWindSpeed; the Environment window's Wind, SPEEDO_WIND and SPEEDO_WIND_DIRECTION):
		// its speed 10 m up (m/s) and the direction it blows toward (degrees from +x toward +z), which carries the clouds
		// and the fog's banks and raises the ocean's waves
		std::atomic<float> windSpeed = environment::kDefaultWindSpeed;
		std::atomic<float> windDirection = environment::kDefaultWindDirection;
		// the clouds, a layer of the air between two altitudes, lit by the physical sky's sun (see
		// environment::kCloudDefault*; View > Environment... > Clouds, SPEEDO_CLOUDS=0 and SPEEDO_CLOUD_*), on by
		// default: how much of the sky they cover, their base's altitude and thickness (km), their visibility within a cloud
		// (m), drifting with the wind (windSpeed), and their shape (Cloud Shape,
		// SPEEDO_CLOUD_FORMATION and the rest: see environment::kCloudDefaultFormation)
		std::atomic<bool> clouds = true;
		std::atomic<float> cloudCoverage = environment::kCloudDefaultCoverage;
		std::atomic<float> cloudBase = environment::kCloudDefaultBase;
		std::atomic<float> cloudThickness = environment::kCloudDefaultThickness;
		std::atomic<float> cloudVisibility = environment::kCloudDefaultVisibility;
		std::atomic<float> cloudFormation = environment::kCloudDefaultFormation;
		std::atomic<float> cloudHeapSize = environment::kCloudDefaultHeapSize;
		std::atomic<float> cloudHeapHeight = environment::kCloudDefaultHeapHeight;
		std::atomic<float> cloudIrregularity = environment::kCloudDefaultIrregularity;
		std::atomic<float> cloudBillows = environment::kCloudDefaultBillows;
		std::atomic<float> cloudBillowSize = environment::kCloudDefaultBillowSize;
		std::atomic<float> cloudDetail = environment::kCloudDefaultDetail;
		std::atomic<float> cloudSoftness = environment::kCloudDefaultSoftness;
		// and how finely they are marched (Cloud Quality, SPEEDO_CLOUD_QUALITY): 0, the default, for the rendering's
		// quality's (environment::CloudQualityOf), else an index of environment::kCloudQualities plus one
		std::atomic<uint8_t> cloudQuality = 0;
		// and whether they shade the sun's (or the moon's) light on the scene and in the fog and the air under them (Cloud
		// Shadows, SPEEDO_CLOUD_SHADOWS=0 off)
		std::atomic<bool> cloudShadows = true;
		// whether a model opened stands on a ground plane where the scene's ground isn't the ocean (the Environment
		// window's Ground plane, SPEEDO_GROUND_PLANE=0 off: the wish, which the client loads by; SceneState::ground is
		// what the installed one stands on), and the plane's pattern (a GroundPattern, SPEEDO_GROUND_PATTERN), which
		// the installed model's plane follows at once
		// (on and the zigzag by default, the user's picks: the scene starts off the ocean, ocean::kDefaultOcean)
		std::atomic<bool> groundPlane = true;
		std::atomic<uint8_t> groundPattern = std::to_underlying(GroundPattern::kZigzag);
		// the ocean's waves (docs/ocean-plan.md, see gfx/ocean.h; ocean::Waves', SPEEDO_OCEAN_*), where the scene stands on
		// the ocean (SceneState::ground: SPEEDO_OCEAN), under the wind (windSpeed)
		std::atomic<float> oceanFetch = world::ocean::kDefaultFetch;
		std::atomic<float> oceanDepth = world::ocean::kDefaultDepth;
		std::atomic<float> oceanSeaLevel = ocean::kDefaultSeaLevel;
		std::atomic<float> oceanSwellHeight = world::ocean::kDefaultSwellHeight;
		std::atomic<float> oceanSwellPeriod = world::ocean::kDefaultSwellPeriod;
		std::atomic<float> oceanSwellDirection = world::ocean::kDefaultSwellDirection;
		std::atomic<float> oceanSwellSpread = world::ocean::kDefaultSwellSpread;
		std::atomic<float> oceanChoppiness = world::ocean::kDefaultChoppiness;
		std::atomic<float> oceanChop = world::ocean::kDefaultChop;
		std::atomic<float> oceanFoam = ocean::kDefaultFoam;
		std::atomic<float> oceanWhitecapScale = ocean::kDefaultWhitecapScale;
		std::atomic<float> oceanSpray = ocean::kDefaultSpray;
		std::atomic<float> oceanSprayHeight = ocean::kDefaultSprayHeight;
		std::atomic<float> oceanFroth = ocean::kDefaultFroth;
		std::atomic<float> oceanFrothSize = ocean::kDefaultFrothSize;
		std::atomic<float> oceanSprayDistance = ocean::kDefaultSprayDistance;
		std::atomic<float> oceanFoamTrails = ocean::kDefaultFoamTrails;
		std::atomic<float> oceanFoamTrailBlur = ocean::kDefaultFoamTrailBlur;
		std::atomic<float> oceanFoamTrailCurl = ocean::kDefaultFoamTrailCurl;
		std::atomic<float> oceanFoamTrailStreaks = ocean::kDefaultFoamTrailStreaks;
		std::atomic<float> oceanBreakLead = ocean::kDefaultBreakLead;
		// and its water's type (an index of ocean::kWaterTypes: the Ocean section's Water, SPEEDO_OCEAN_WATER), whose light it
		// gives back (ocean::WaterColor)
		std::atomic<uint8_t> oceanWater = ocean::kDefaultWater;
		// whether the sea throws the light it reflects onto what is over it (the Ocean section's Caustics Above,
		// SPEEDO_OCEAN_CAUSTICS_ABOVE=1 on; off by default: the Ocean Light volume's mirror, see LightMirror): a change remakes
		// the volume's images and buffers for its sides before the next frame (see NeedsResize)
		std::atomic<bool> oceanCausticsAbove = false;
		// and how finely its Ocean Light volume is made (ocean::kLightQualities: the Ocean section's Caustics Quality,
		// SPEEDO_OCEAN_LIGHT_QUALITY to start with another): 0, the default, for the rendering's quality's (ocean::LightQualityOf),
		// else an index of ocean::kLightQualities plus one; a change remakes its images and buffers likewise
		std::atomic<uint8_t> oceanLightQuality = 0;
		// a time for the waves to go to (s, the scene's), which the next frame takes (SPEEDO_OCEAN_TIME, the Ocean section's
		// Time: a moment of the sea reproduced, see Scene::GetOceanTime); NaN none
		std::atomic<double> oceanTime = std::numeric_limits<double>::quiet_NaN();
	};

	// which of the installed model's animations plays (see Model::Animate), and its clock. the ui thread reads and
	// changes it, the draw thread advances it.
	struct AnimationState
	{
		static constexpr double kCrossfade = 0.3; // seconds a switch of animation fades over

		std::vector<std::string> names;
		std::vector<float> durations; // each one's, in seconds, which its time wraps to (see sceneanimation.cpp)
		std::optional<size_t> selected; // nullopt: the rest pose
		bool playing = true;
		double time = 0.0; // seconds
		std::chrono::steady_clock::time_point last = std::chrono::steady_clock::now();
		// what is fading out after a switch (and still playing), and for how long it has
		std::optional<size_t> previous;
		double previousTime = 0.0;
		double fade = kCrossfade;

		// switches to an animation (or the rest pose), from its start, crossfading from the current one
		void Select(std::optional<size_t> animation)
		{
			if (animation == selected)
				return;
			previous = selected;
			previousTime = time;
			fade = 0.0;
			selected = animation;
			time = 0.0;
		}
	};

	// the installed model's file, its scenes and its material variants (a gltf file's, see ModelDesc::scenes and
	// variants), for View > Scene, Copy Scene and Paste Scene. the draw thread sets it, the ui thread reads it.
	struct SceneState
	{
		std::string filePath;
		// the files it was loaded from (one, or several as one, see Model::Load) and how several are arranged: what loads
		// it again (Copy Scene writes them)
		std::vector<std::string> filePaths;
		ModelArrangement arrangement = ModelArrangement::kSideBySide;
		std::vector<std::string> names;
		uint32_t current = 0;
		std::vector<std::string> variants;
		std::optional<uint32_t> variant; // none: the default materials
		// what the scene stands on: the installed model's ground (see Model::Load; the ground plane alone's, with no file
		// open), or with none installed the ocean alone (see SetGround)
		ModelGround ground = ModelGround::kNone;
		// where files' variants are laid out to compare (see LoadVariants): the variant of each of filePaths (none: the
		// default materials), empty otherwise
		std::vector<std::optional<uint32_t>> layout;
		Bounds3f bounds; // the model's, without its ground plane (Model::GetFramedBounds): what its unit is guessed by
	};

	// one of the installed environment's dominant lights, for the ui: its irradiance (lux, luminance) and whether the
	// model has the same light
	struct DominantLightInfo
	{
		float lux = 0.0F;
		bool merged = false;

		bool operator==(const DominantLightInfo&) const = default;
	};

	// what a frame is drawn into, and with (see Record). its callables are called during Record
	struct FrameTarget
	{
		// the frame's slot of the per frame buffers, which the gpu is done reading (see SHADER_TYPES_FRAME_COUNT),
		// and the output's image it is drawn into (a window's swapchain image: see RenderOutput)
		uint16_t frameIndex = 0;
		uint16_t outputIndex = 0;
		Queue* graphicsQueue = nullptr;
		uint64_t graphicsTimeline = 0;
		// record the ui's texture uploads and draws, over a window's frames (see SwapchainOutput: in target, the frame begun)
		core::std_extra::function_ref<void(CommandBufferHandle cmd)> prepareUi = NoUi;
		core::std_extra::function_ref<void(CommandBufferHandle cmd, IRenderTarget& target)> drawUi = NoUiDraw;
		// the ui's frosted panels, whose backdrop is blurred (see UiBlurRect: their rectangles and corners, in pixels of the
		// output; the threads are the renderer's to fill in). of the ui frame drawUi draws
		std::span<const UiBlurRect> uiBlurRects;
		// runs tasks in the background (pipelines created there), if given
		core::TaskExecutor* executor = nullptr;
	};

	// creates the default resources and starts compiling the shaders on the application's executor (tens of seconds on a
	// cold cache, see ShaderLoader), from which Prepare makes the pipeline layouts, binds them, and sizes the renderer
	// after output. draws with pipeline (its descriptor sets hold the scene's bindings, so each scene needs its own), into
	// views' viewports, and into output (the window's swapchain, or an image: see RenderOutput). views and output must
	// outlive the scene.
	Scene(RHI& rhi, Pipeline& pipeline, Views& views, RenderOutput& output);
	~Scene();

	Scene(const Scene&) = delete;
	Scene& operator=(const Scene&) = delete;

	// what the pipeline's descriptor sets are allocated from (see RHIInitializationData::descriptorPoolSizes)
	[[nodiscard]] static std::vector<rhi::DescriptorPoolSize> DescriptorPoolSizes();

	// load, and have the draw thread install, unless the load is cancelled (the application exits, or cancelled says so:
	// it is checked where the load takes long, and before the install). call from a load task (see core::LoadQueue).
	// a model, or several side by side as one (see Model::Load), with its materials' textures. options: a gltf file's
	// scene and material variant to load (one file only), else its default ones
	// several files are arranged as arrangement says (see ModelArrangement), and stand on ground (see ModelGround). returns the name of the model installed (see
	// SceneState::filePath: a file's path, or for several their directory and count), or nothing if the load failed or was
	// cancelled: it is installed once the draw thread has run the install
	std::optional<std::string> LoadModels(
		const std::vector<std::string>& filePaths,
		std::atomic_uint8_t& progress,
		const mesh::ImportOptions& options = {},
		ModelArrangement arrangement = ModelArrangement::kSideBySide,
		ModelGround ground = ModelGround::kNone,
		core::CancelledFn cancelled = core::NeverCancelled);
	// files' material variants (KHR_materials_variants) laid out to compare: copies of files (filePaths, a file's
	// together), each with its variant (variants, as many: none, the default materials), in scene (none: each file's
	// default, see mesh::ImportOptions::scene), arranged as arrangement says (one behind the other by default, the user's
	// call: each file's copies in a column, see ModelArrangement::kBehindEachOther), standing on ground; one copy alone
	// loads its file with its variant. as LoadModels otherwise
	std::optional<std::string> LoadVariants(
		std::span<const std::string> filePaths,
		std::span<const std::optional<uint32_t>> variants,
		std::optional<size_t> scene,
		std::atomic_uint8_t& progress,
		ModelArrangement arrangement = ModelArrangement::kBehindEachOther,
		ModelGround ground = ModelGround::kNone,
		core::CancelledFn cancelled = core::NeverCancelled);
	// an image, on the default material (material 0)
	void LoadImage(std::string_view filePath, std::atomic_uint8_t& progress);
	// an environment panorama (or without one, the sky)
	void LoadEnvironment(std::optional<std::string> filePath, std::atomic_uint8_t& progress, core::CancelledFn cancelled = core::NeverCancelled);

	// makes the rest once the shaders have compiled (the layouts, their bindings, the environment filter and the renderer,
	// sized after the output), and creates its compute pipelines on the executor: ready once they are all made. call before
	// each frame until it returns true, on the draw thread, holding the draw lock, before the frame is begun (what
	// it makes submits to the queue, and waits for it). until then the scene isn't ready: it draws the output cleared with the ui over it
	// (Record), its loads import but wait to install (LoadModels and the others), and it has no renderer
	bool Prepare();
	// whether the scene reloads its shaders when their sources change, between frames (in Prepare), keeping its state (a
	// checkout's window: see docs/shader-compile-plan.md, step 6). off by default
	void WatchShaders(bool watch) noexcept;
	// keeps the graphics pipelines its passes asked for in a run in path (a text file, written as the scene goes; see
	// Renderer::GetRequestedGraphicsPipelines), and asks for those the file names ahead, alongside the compute pipelines,
	// rather than once the scene is ready: a changed shader's graphics pipelines took 20 s after its compute pipelines'
	// 10 to 17 (2026-11-22). none by default (a preview's scene draws other passes in a profile it shares). before Prepare
	// first makes the pipelines, draw thread
	void KeepGraphicsPipelines(std::filesystem::path path);
	// what the last reload came to, for the ui: compiling, failed (message: the compiler's diagnostics), refused (its
	// layouts' resources changed: a restart loads them), or reloaded; at time (when it started compiling, else when it
	// ended); generation counts the reloads started. none where the scene doesn't watch its shaders. any thread
	struct ShaderReloadStatus
	{
		enum class State : uint8_t
		{
			kNone,
			kCompiling,
			kFailed,
			kNeedsRestart,
			kReloaded,
		};
		State state = State::kNone;
		std::string message;
		std::chrono::steady_clock::time_point time{};
		uint64_t generation = 0;
	};
	[[nodiscard]] ShaderReloadStatus GetShaderReloadStatus() const;
	// a layout others draw with (the ImGui renderer's), compiled with the scene's at each reload (one compile at a time,
	// see ShaderLoader) and handed out with them (GetReloadedShaders). before WatchShaders' first reload, draw thread
	void AddReloadedLayout(std::string name, ShaderLayout layout);
	// the sets of the last reload that compiled, by their layouts' names (the scene's and those added), and which it was
	// (generation, from 1; null before the first). draw thread
	struct ReloadedShaders
	{
		uint64_t generation = 0;
		std::vector<std::pair<std::string, rhi::ShaderSet>> layouts;
	};
	[[nodiscard]] std::shared_ptr<const ReloadedShaders> GetReloadedShaders() const noexcept;
	// takes source's reloads from now on, rather than watching the sources itself (a second scene drawn in the same window,
	// the file browser's preview: its layouts the same, compiled once), in Prepare. source outlives it. draw thread
	void FollowShaders(const Scene& source) noexcept;
	[[nodiscard]] bool IsReady() const noexcept;
	// how far the shaders' compile is, 0 to 1: the layouts done, and an estimate for those compiling (by how long the
	// last cold compile took)
	[[nodiscard]] float GetShaderProgress() const noexcept;
	// and then the compute pipelines' creation, before the first frame (see Pipeline::RequestComputePipelines): how many
	// are done, of how many (0 of 0 until the compile is done)
	[[nodiscard]] std::pair<uint32_t, uint32_t> GetPipelineProgress() const noexcept;
	// and once it is ready, the graphics pipelines its passes wait for, made on the executor at their first draw (see
	// Renderer::GetGraphicsPipelineProgress): how many are done, of how many (0 of 0 when none is missing). any thread
	[[nodiscard]] std::pair<uint32_t, uint32_t> GetGraphicsPipelineProgress() const noexcept;

	// resizes what is sized after the output (its render targets), after the output was (re)created (the window's
	// swapchain, or ImageOutput::Resize). call with the gpu idle, holding the draw lock.
	void Resize();
	// whether the render targets need resizing for a change of Settings::upscaling (the render size) or of the emissive
	// lights' traced pixels' stride (the indirect lighting's quality's, whose images are a share of the frame's): call
	// Resize, as for the output's, before the next frame. draw thread.
	[[nodiscard]] bool NeedsResize() const noexcept;

	// a view's capture: its frames draw the view alone into output (an image of its own, of the view's aspect ratio, which
	// must outlive the capture), as their only view, with the view's camera's settings and state (its exposure, lens and
	// focus, as the window shows it: the views' auto exposures and focus hold while it draws, see Views::Solo), without
	// the window's ui or present (see Renderer::SetCaptureOutput), until EndViewCapture draws into the scene's output
	// again. each sizes what is sized after the output for it, as Resize does (the frames' histories start over). the
	// caller reads output's image back after the frames it takes to settle. once ready; with the gpu idle, holding the
	// draw lock, between frames
	void BeginViewCapture(size_t view, RenderOutput& output);
	void EndViewCapture();

	// updates the frame's buffers for the frame about to be recorded, after its fence: the exposure histogram it read,
	// the animation and what it moves, and the lights (nothing until ready). draw thread.
	void Update(QueueRecorder& graphics, uint32_t frameIndex);

	// the frames' sequences and histories started again, as on the first frame drawn (see Renderer::RestartSequences; the
	// grain's frames too, and an animation that plays from its start; the views' jitter is the views', see
	// Views::RestartSequences): SPEEDO_REPEATABLE's, so that a capture as many frames after it is the same in every run.
	// and the scene's moment as it was when the model was installed, or as it was last asked for (Settings::oceanTime,
	// AskMoment): its time, the time of day, the wind's shift and the bodies at rest where they started. call on the draw
	// thread, before its frame's Update
	void RestartSequences();

	// whether an install a load queued (a model's, an image's, an environment's) is yet to be bound: queued to the draw
	// thread, or waiting for its uploads (TransitionThenBind). what an autoload exit waits for, with the pipelines, before
	// it counts its frames. any thread
	[[nodiscard]] bool HasPendingInstalls() const noexcept;

	// records the frame onto queues (see Renderer::Record; until ready, the output cleared and its final passes, on the
	// graphics queue). draw thread.
	void Record(FrameQueues& queues, const FrameTarget& target);

	[[nodiscard]] Settings& GetSettings() noexcept;
	[[nodiscard]] core::ConcurrentAccess<AnimationState>& GetAnimation() noexcept;
	[[nodiscard]] core::ConcurrentAccess<SceneState>& GetScenes() noexcept;
	// whether the installed environment is the sky (which the time of day moves the sun of, see Settings::timeOfDay)
	[[nodiscard]] bool IsSkyInstalled() const noexcept;
	// and whether it lights the scene: installed, and not replaced by the model's own outdoor lights (see
	// Settings::skyWithModelLights): which of the fog's switches applies (Settings::fog, else Settings::fogWithoutSky)
	[[nodiscard]] bool IsSkyLighting() const noexcept;
	// whether the shaders trace through the device's ray queries rather than gfx's BVHs (the variant in use, see
	// Settings::hardwareRayQueries): what the ray budgets' and the traced features' defaults go by
	[[nodiscard]] bool HasRayQueries() const noexcept;
	// whether the device has ray queries to trace with (DeviceLimits::rayQuery): what Settings::hardwareRayQueries may choose
	[[nodiscard]] bool SupportsHardwareRayQueries() const noexcept;
	// whether a change of Settings::hardwareRayQueries is being carried out (the other variant compiling, the model loading
	// again with its structures)
	[[nodiscard]] bool IsSwitchingRayQueries() const noexcept;
	// whether the installed model should be loaded again (LoadModelAgain), for the ray queries' variant being switched to:
	// true once a switch has started with a model that has structures to trace, then false until the next. any thread
	[[nodiscard]] bool TakeModelReload() noexcept;
	// loads the installed model again as it was last loaded (its files, scene, variants, arrangement and ground, or the
	// ground given: the Environment window's Ocean), with the structures of the ray queries' variant switched to, and installs
	// it with the views kept, switching the shaders with it. call from a load (see LoadModels). its path, or none where nothing
	// was loaded or it was cancelled
	std::optional<std::string> LoadModelAgain(
		std::atomic_uint8_t& progress, core::CancelledFn cancelled = core::NeverCancelled, std::optional<ModelGround> ground = std::nullopt);
	// what the scene stands on, switched (SceneState::ground; the Environment window's Ocean and Ground plane): the model
	// file open loaded again on it (LoadModelAgain), or with none the ground plane alone (Model::LoadGroundPlane), the
	// ocean alone or nothing. the sea is the scene's, a model on it or none: at the origin's height then; the views are
	// framed over what stands alone the first time. call from a load (see LoadModels). the model's path where it was
	// loaded again
	std::optional<std::string> SetGround(ModelGround ground, std::atomic_uint8_t& progress, core::CancelledFn cancelled = core::NeverCancelled);
	// the glossy reflections' stride in effect (Settings::reflectionStride, or the device's where that is 0: 2 with ray
	// queries, 4 through the BVHs)
	[[nodiscard]] uint32_t GetReflectionStride() const noexcept;
	// the rendering's quality in effect, an index of quality::kLevels (Settings::quality, or the device's where that is
	// 0: low through the BVHs, high with ray queries), and what the presets left to it are with it: the upscaling
	// (Settings::upscaling), the fog's and the clouds' qualities, indices of environment::kFogQualities and
	// kCloudQualities (Settings::fogQuality, cloudQuality), and the Ocean Light volume's, of ocean::kLightQualities
	// (Settings::oceanLightQuality)
	[[nodiscard]] uint8_t GetQuality() const noexcept;
	[[nodiscard]] Upscaling GetUpscaling() const noexcept;
	[[nodiscard]] uint8_t GetFogQuality() const noexcept;
	[[nodiscard]] uint8_t GetCloudQuality() const noexcept;
	[[nodiscard]] uint8_t GetOceanLightQuality() const noexcept;
	// the ocean's time the last frame simulated its waves at (s, the scene's, which goes as the time of day does: see
	// Settings::oceanTime)
	[[nodiscard]] double GetOceanTime() const noexcept;
	// what else of the scene's moment its time doesn't tell, for a pose's line to start from (SPEEDO_WIND_SHIFT,
	// SPEEDO_BODIES): how much farther the wind has carried the fog's banks and the clouds than its present speed and
	// direction would have by the time alone (m, x and z: where the wind changed), and where the moving bodies are (their
	// nodes, positions and rotations; their scales unused), at rest there when asked for
	struct Moment
	{
		glm::dvec2 windShift{0.0};
		std::vector<ScenePlacement> bodies;
	};
	// the last frame's. any thread
	[[nodiscard]] Moment GetMoment() const;
	// the next frame's: the bodies, the installed model's, at rest where it puts them (those it doesn't name at rest where
	// the model does); the start a restart goes back to (see RestartSequences). any thread
	void AskMoment(Moment moment);
	// the indirect lighting's quality in effect (Settings::giQuality, or the rendering's quality's where that is 0), and
	// with it the settings in effect that are left to it where they are 0: its
	// resolution (Settings::giResolution), its warm-up's rays (giCacheWarmRayCount) and the final gather's stride
	// (giGatherStride)
	[[nodiscard]] const gi::Quality& GetGiQuality() const noexcept;
	[[nodiscard]] uint32_t GetGiResolution() const noexcept;
	[[nodiscard]] uint32_t GetGiCacheWarmRayCount() const noexcept;
	[[nodiscard]] uint32_t GetGatherStride() const noexcept;
	// and whether the fragments' sharp reflections are traced (Settings::fragmentReflections, or the device's where that
	// is -1: with ray queries)
	[[nodiscard]] bool GetFragmentReflections() const noexcept;
	// whether the refractions and the caustics are traced (Settings::tracedRefractions and caustics)
	[[nodiscard]] bool GetTracedRefractions() const noexcept;
	[[nodiscard]] bool GetCaustics() const noexcept;
	// and the glass surfaces a path goes through at most (Settings::glassSurfaceCount, or the device's where that is 0)
	[[nodiscard]] uint32_t GetGlassSurfaceCount() const noexcept;
	[[nodiscard]] core::ConcurrentAccess<std::string>& GetEnvironmentName() noexcept;
	// and its file (empty for the sky), as it was loaded
	[[nodiscard]] core::ConcurrentAccess<std::string>& GetEnvironmentPath() noexcept;
	[[nodiscard]] core::ConcurrentAccess<std::vector<DominantLightInfo>>& GetEnvironmentLightInfo() noexcept;
	// the installed model's lights' sizes the ui set (LightData::size), by light: a directional light's angular radius in
	// degrees, a point or spot light's radius; NaN (or past the end) for the default, the sun's for a directional light
	// (environment::kSkySunRadius), 0 for a point or spot light (glTF's lights are punctual). cleared when a model is
	// installed
	[[nodiscard]] core::ConcurrentAccess<std::vector<float>>& GetLightSizes() noexcept;
	// the exposure a view's camera exposes with (see ViewCamera::exposureMode: what is set, or what it chose for auto
	// exposure's stops, see camera::Choose)
	[[nodiscard]] camera::Exposure GetViewExposure(size_t view) const noexcept;
	// and the limits it exposes within (camera::ExposureLimits): its lens's aperture range (ViewCamera::lens; the
	// pinhole's any), the rest the defaults
	[[nodiscard]] camera::ExposureLimits GetExposureLimits(size_t view) const noexcept;
	// and the distance it focused at the last frame (meters: ViewCamera::focusDistance, or the view's measure under
	// autofocus)
	[[nodiscard]] float GetFocusDistance(size_t view) const noexcept;
	// the bytes of device memory the renderer's transients take, and would take without aliasing
	[[nodiscard]] uint64_t GetTransientMemory() const noexcept;
	[[nodiscard]] uint64_t GetUnaliasedTransientMemory() const noexcept;
	// once ready (see Prepare)
	[[nodiscard]] const Renderer& GetRenderer() const noexcept;

private:
	struct Impl;
	std::unique_ptr<Impl> myImpl;
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
