#pragma once

#include <gfx/camera.h>
#include <gfx/clusters.h>
#include <gfx/drawlist.h>
#include <gfx/environment.h>
#include <gfx/framegraph.h>
#include <gfx/gpu.h>
#include <gfx/indirectlight.h>
#include <gfx/lightgizmos.h>
#include <gfx/ocean.h>
#include <gfx/renderoutput.h>
#include <gfx/shaders/types/draws.h>
#include <gfx/shaders/types/frame.h>
#include <gfx/shaders/types/gi.h>
#include <gfx/shaders/types/lens.h>
#include <gfx/shaders/types/lights.h>
#include <gfx/shaders/types/ocean.h>
#include <gfx/shaders/types/sky.h>
#include <gfx/shaders/types/slots.h>
#include <gfx/shaders/types/ui.h>
#include <gfx/shaders/types/view.h>
#include <gfx/shadows.h>
#include <gfx/upscaling.h>

#include <glm/glm.hpp>

#include <cstdint>
#include <core/concurrentaccess.h>
#include <core/std_extra.h>

#include <array>
#include <atomic>
#include <chrono>
#include <optional>
#include <string>
#include <utility>
#include <memory>
#include <span>
#include <vector>

namespace core
{
class TaskExecutor;
} // namespace core

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

class Model;

// for FrameInputs' callables (called during Record, see std_extra::function_ref): no material is
[[nodiscard]] inline bool NoMaterial(size_t /*material*/) noexcept { return false; }

// what a frame draws, and with what (see Renderer::Record). its callables are called during Record
struct FrameInputs
{
	// the frame's slot of the per frame buffers (see SHADER_TYPES_FRAME_COUNT), and the output's image it is drawn into
	// (see RenderOutput)
	uint16_t frameIndex = 0;
	uint16_t outputIndex = 0;
	PushConstants pushConstants{}; // the frame's (Record fills in what the render target decides)
	// the scene: the model (or none), and which of its materials are transmissive (drawn in the main pass's second phase)
	const Model* model = nullptr;
	// whether what of it may move is where the last frame had it (its pose the same: its animation paused or frozen), so
	// that the shadow views it is in can be kept (see InternalPlanShadowCache)
	bool modelStill = false;
	core::std_extra::function_ref<bool(size_t material)> transmissive = NoMaterial;
	// which scatter light under their surface (KHR_materials_volume_scatter: drawn first into the scatter pass's target too)
	core::std_extra::function_ref<bool(size_t material)> scatters = NoMaterial;
	// and which layer groups each material's pipeline can skip (see BuildDrawList): none, the generic ones, if not given
	std::optional<core::std_extra::function_ref<uint16_t(size_t material)>> specialization;
	// the views: their grid, and each one's viewport (its cell, letterboxed to its camera's aspect ratio)
	glm::uvec2 grid{1, 1};
	std::vector<ViewportCreateDesc> viewports;
	// each view's view projection, which its draws are culled by (and the shadow views by theirs), if culling
	std::vector<glm::mat4> viewProjections;
	bool culling = true;
	// whether the lights are binned into clusters per view, each fragment looping over its cluster's (else over all)
	bool clusteredLights = true;
	// whether the shaders trace through the device's ray queries rather than gfx's BVHs (the variant in use, see
	// Scene::HasRayQueries): the BVHs' traversals hold a stack a thread for each place a kernel traces from (8 KB in the
	// reflections' and the GI resolve's), which keeps the frame on the graphics queue where the device can't run that
	// beside the other queue's work (DeviceLimits::asyncLargeLocalMemory)
	bool hardwareRayQueries = false;
	// whether the indirect lighting runs (see gfx/indirectlight.h): turned off, its volumes are dropped, and turned on
	// again they are voxelized again
	bool indirectLighting = false;
	// whether its rays trace the model's BVHs (SHADER_TYPES_GI_TRACE_BVH, where it has them) or walk the voxels (SHADER_TYPES_GI_TRACE_VOXELS)
	bool traceTriangles = true;
	// its voxels along the scene's longest axis (see gi::MakeClipmap): a change makes the clipmap again
	uint32_t giResolution = gi::kDefaultResolution;
	// at most this many rays a frame over all the probes traced (the quality's, see gi::Quality; SPEEDO_GI_RAY_BUDGET's
	// instead where it is set)
	uint32_t giRayBudget = gi::kDefaultRayBudget;
	// whether the surface cache refines the probes' light (see GiData::cacheRayCount)
	bool giSurfaceCache = true;
	// and the rays a voxel traces an update while its cache warms up, where more than the cache's own (see
	// gi::kDefaultCacheWarmRayCount)
	uint32_t giCacheWarmRayCount = gi::kDefaultCacheWarmRayCount;
	// whether the surfaces' lookups take the surface cache's light from the world cache's cells (docs/world-cache-plan.md)
	// rather than the clipmap's voxels: its cells, slots and passes only while it is on
	bool giWorldGrid = false;
	// whether the main pass's opaque fragments take the near field's rays near other surfaces (see GiData::nearReach),
	// where the indirect lighting's rays trace the BVHs, and how near what they meet is a contact (GiData::nearContact)
	bool giNearField = true;
	float giNearContact = gi::kDefaultNearContact;
	// and every how many pixels each way its rays are traced (see GiData::nearStride: 2 or 4)
	uint32_t giNearStride = gi::kDefaultNearStride;
	// and whether the near field is accumulated over frames (see GiData::nearTemporal)
	bool giNearTemporal = true;
	// whether the main pass's opaque fragments' indirect light is what rays from their pixels gather, as far as they go,
	// instead of the volumes' lookup (see GiData::nearGather), where the rays trace the BVHs, and every how many pixels
	// each way those rays are traced (1, 2 or 4)
	bool giGather = true;
	uint32_t giGatherStride = gi::kRayQueryGatherStride;
	// the lights (gLights, as the shader sees them), and whether they cast shadows: fitted to the camera (the first view)
	// and the scene's bounds
	std::span<const LightData> lights;
	size_t modelLightCount = 0; // the first of lights are the model's, the rest the environment's (see LightCapture)
	bool captureLights = false; // keep a copy of them and their shadow views (see Renderer::GetLightCapture)
	bool shadows = true;
	// whether the brightest lights' shadows are traced through the model's BVHs (see ShadowTraceData), where it has them;
	// and at every pixel, rather than where the shadow atlas isn't sure (ShadowTraceData::mapped)
	bool tracedShadows = true;
	bool tracedShadowsEverywhere = false;
	// whether the smooth surfaces' reflections and the transmissive ones' refractions are traced (PushConstants::traced, see
	// traced.slang), where the model has what its rays trace (the device's ray queries' structures, or gfx's BVHs)
	bool tracedReflections = true;
	bool tracedRefractions = true;
	// the glossy reflections' ray budget: a ray every n-th pixel each way, 1, 2 or 4 (SHADER_TYPES_TRACED_STRIDE_SHIFT)
	uint32_t reflectionStride = 1;
	// whether the fragments' sharp reflections are traced too (SHADER_TYPES_TRACED_FRAGMENT_REFLECTIONS)
	bool fragmentReflections = true;
	// how many transmissive surfaces a refraction's path, the visibility buffer's glossy reflection's and a caustic's photon
	// go through at most (SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT), 1 to SHADER_TYPES_GLASS_SURFACE_MOST
	uint32_t glassSurfaceCount = SHADER_TYPES_CAUSTIC_SURFACE_COUNT;
	// how many metals a reflection's path goes on off (SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT), and a refraction's
	// (SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT), 0 to SHADER_TYPES_METAL_BOUNCE_MOST each
	uint32_t reflectionMetalBounceCount = 1;
	uint32_t refractionMetalBounceCount = 0;
	// whether a path takes the reflection of every glass surface it goes into (SHADER_TYPES_TRACED_GLASS_REFLECTIONS), a
	// ray each
	bool glassReflections = false;
	// whether transmission without a volume is a solid (SHADER_TYPES_TRACED_SOLID_TRANSMISSION, see Scene::Settings::solidTransmission)
	bool solidTransmission = false;
	// whether the transmissive surfaces refract the lights' light into caustics (see ComputeCaustics), where the model has
	// what its rays trace (the ray queries' structures, or the BVHs), else they tint it as it goes straight through
	bool caustics = true;
	// the first view's exposure (ViewData::exposure), which the emitters' caustics' cells take the unit of their sums from
	// when they are emptied (see EmitterData::causticUnit)
	float exposure = 1.0F;
	// whether the model's emissive surfaces light the scene (see EmitterData), where it has BVHs for their shadow rays
	bool emissiveLights = true;
	// the aerial perspective (see AerialPerspectiveData): whether its volume is between the eye and what it sees (the
	// sky's air or the fog), toward the sky's sun (a unit vector, the world's), the scene's unit in meters,
	// and the light of lights that is the sky's sun, whose shadow views cast its light shafts (none: no shafts); and the fog
	// near the ground (see AerialPerspectiveData::fog): its visibility at the ground (km, 0 for none) and scale height (m)
	bool aerialPerspective = false;
	// (the volume runs where either is on: the sky's air, its Aerial Perspective, where the physical sky lights the scene,
	// and the fog near the ground, by fogVisibility, whatever the environment: AerialPerspectiveData::skyAir, skyLighting)
	bool skyAir = false;
	bool skyLighting = false;
	glm::vec3 skySun{0.0F, 1.0F, 0.0F};
	// the light the air is lit by (AerialPerspectiveData::sun): toward it (the world's) and its illuminance at the top of
	// the atmosphere; the sun while it is above the horizon, else the moon (its shafts then the moon's). where the sky
	// doesn't light the scene, the strongest directional light: toward it, 1, and its colour times its illuminance
	// (airLightColor, AerialPerspectiveData::airColor; black where there is none)
	glm::vec4 airLight{0.0F, 1.0F, 0.0F, static_cast<float>(SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE)};
	glm::vec3 airLightColor{1.0F};
	float metersPerUnit = 1.0F;
	std::optional<uint32_t> shaftLight;
	// and which of lights is the air's own light (the sky's sun or moon, or the strongest directional light), whatever the
	// shafts: the punctual lights' scattering in the fog leaves it out (AerialPerspectiveData::airLight)
	std::optional<uint32_t> airLightIndex;
	float fogVisibility = 0.0F;
	float fogHeight = 0.0F;
	uint8_t fogQuality = 2; // of environment::kFogQualities: its near volume's cells (AerialPerspectiveData::fogVolumeSize)
	// and what it scatters of what it takes per channel, and its phase's asymmetry (AerialPerspectiveData::fogScattering)
	glm::vec3 fogAlbedo{environment::kFogDefaultAlbedo};
	float fogAnisotropy = environment::kFogDefaultAnisotropy;
	// and its banks (AerialPerspectiveData::fogBanks): their visibility within a bank at the ground (km, 0 for none), their
	// scale height (m), the share of the ground they cover, their size (m), and where the wind has taken them (meters, the
	// world's)
	float fogBankVisibility = 0.0F;
	float fogBankHeight = environment::kFogBankDefaultHeight;
	float fogBankCoverage = environment::kFogBankDefaultCoverage;
	float fogBankSize = environment::kFogBankDefaultSize;
	glm::vec3 fogBankDrift{0.0F};
	// the clouds (AerialPerspectiveData::clouds): how much of the sky they cover (0 for none), their base's altitude and
	// their layer's thickness (km), their visibility within a cloud (m), where the wind has taken them (km, the world's),
	// and their shape (AerialPerspectiveData::cloudShape and cloudDetail, in their order)
	float cloudCoverage = 0.0F;
	float cloudBase = environment::kCloudDefaultBase;
	float cloudThickness = environment::kCloudDefaultThickness;
	float cloudVisibility = environment::kCloudDefaultVisibility;
	glm::dvec3 cloudDrift{0.0}; // (doubles: a frame's drift is the difference of two, and a time lapse takes them far)
	double cloudRise = 0.0; // how far their billows have risen through them (km; a double as the drift)
	// another number whenever the environment's buffer or textures were written (an environment installed, the sky's
	// fields or tables made again): what is made from them and kept (the clouds in the environment) is made again then
	uint32_t environmentVersion = 0;
	glm::vec4 cloudShape{
		environment::kCloudDefaultFormation, environment::kCloudDefaultHeapSize, environment::kCloudDefaultHeapHeight, environment::kCloudDefaultIrregularity};
	glm::vec4 cloudDetail{
		environment::kCloudDefaultBillows, environment::kCloudDefaultBillowSize, environment::kCloudDefaultDetail, environment::kCloudDefaultSoftness};
	uint8_t cloudQuality = 1; // of environment::kCloudQualities
	bool cloudShadows = false; // whether they shade the air's light (AerialPerspectiveData::cloudShadow)
	// whether the sky is the environment (its views from the eyes are made then, see ComputeSkyEyeView), and the aerosols
	// its tables were made for (see environment::SkyAerosols: a change makes the views again)
	bool sky = false;
	float skyAerosols = 1.0F;
	// the ocean: whether the scene stands on it (a model on it or none: simulated and drawn then, at sceneFloor), its
	// material's place in gMaterialData (the scene's own; the seabed's the next), and its waves (see OceanData,
	// gfx/ocean.h): their settings, and their time (s, the scene's) and how far it went since the last frame; and
	// the water's type (an index of ocean::kWaterTypes); and the Jacobian under which its surface is a whitecap (see
	// ocean::WhitecapThreshold), how long each foam band's foam lasts (ocean::FoamLife), how fast its breaking waves go
	// (ocean::BreakingSpeed), the variance of the divergence of its waves too short to break (ocean::ShorterDivergence)
	// and its slopes' variance along a direction (half ocean::SlopeVariance)
	bool ocean = false;
	uint32_t oceanMaterialSlot = 0;
	ocean::Waves oceanWaves;
	float oceanWhitecapThreshold = ocean::kNoWhitecaps;
	std::array<float, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> oceanFoamLives{};
	std::array<float, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> oceanBreakingSpeeds{};
	float oceanShorterDivergence = 0.0F;
	float oceanSlopeVariance = 0.0F;
	double oceanTime = 0.0;
	float oceanTimeStep = 0.0F;
	uint8_t oceanWater = ocean::kDefaultWater;
	// and its level over sceneFloor (m, see ocean::kDefaultSeaLevel)
	float oceanSeaLevel = ocean::kDefaultSeaLevel;
	// each view's camera, as the frame draws it: what the shadows are fitted to (see shadows::Plan), and the indirect
	// lighting's clips follow (the first view's)
	std::vector<shadows::ShadowCamera> cameras;
	Bounds3f sceneBounds;
	// and the height of its floor (ModelDesc::floor), which the fog's banks lie on
	float sceneFloor = 0.0F;
	// and what casts shadows, which the indirect lighting covers: the model's bounds, without the ground plane under it
	// (Model::GetFramedBounds; the same where it has none). the ground takes their shadows and their light where they are
	// (the ground right under the model is in the clips' margin) and the sky's elsewhere: by its patch, every clip held a
	// plane of surface, and the helmet on the ground took 103 ms a frame without its traced shadows, 20 without the ground
	Bounds3f casterBounds;
	// how far what each view looks at is (the median distance of the last frame's drawn pixels from its eye, smoothed):
	// the indirect lighting's finer clips are centered that far ahead of the eye, at most a share of their size (see
	// gi::MakeClipmap)
	std::array<float, SHADER_TYPES_SPLIT_VIEW_COUNT> lookDistances{};
	// the frame's histograms (SHADER_TYPES_FRAME_HISTOGRAM_BINS per frame index: per view the exposure's bins, then the distances'),
	// host visible: ComputeMain counts into the frame's, which the host reads once the frame is done
	Buffer* exposureHistogram = nullptr;
	// the queue the frame is recorded for, and its timeline
	Queue* graphicsQueue = nullptr;
	uint64_t graphicsTimeline = 0;
	// the ui: records its uploads (outside of a render pass), and its draws (in target, the swapchain frame begun)
	core::std_extra::function_ref<void(CommandBufferHandle cmd)> prepareUi = NoUi;
	core::std_extra::function_ref<void(CommandBufferHandle cmd, IRenderTarget& target)> drawUi = NoUiDraw;
	// the ui's frosted panels (see Scene::FrameTarget::uiBlurRects)
	std::span<const UiBlurRect> uiBlurRects;
	// temporal upscaling (see upscale.slang): the frame is rendered at the extent Resize was given and reconstructed at the
	// output's, which Resize's extent must be RenderScale of, unless off
	Upscaling upscaling = Upscaling::kOff;
	// each view's camera's lens (see LensData, gfx/lens.h, a view of viewports each): what the Lens pass makes of the
	// view's part of the frame at the output's size where enabled (a frame without temporal upscaling is composited at
	// the output's size for it, see Renderer::Record)
	std::array<LensData, SHADER_TYPES_SPLIT_VIEW_COUNT> lenses{};
	// and their ghosts (LensData::ghostCount of them, see LensGhost, the Flare pass)
	std::array<std::span<const LensGhost>, SHADER_TYPES_SPLIT_VIEW_COUNT> lensGhosts{};
	// runs tasks in the background (creating pipelines, see RecordDrawList), if given
	core::TaskExecutor* executor = nullptr;
};

// what the renderer planned for a frame, on the cpu (see Renderer::GetFrameStatistics), for the Statistics window
struct FrameStatistics
{
	// the draw lists, in order (main, the main pass's transmissive phase, shadow, scatter, scatter back faces): per list
	// its draws (chunks of submeshes, see mesh::Chunk) and their triangles (times their instances), for one view
	static constexpr std::array<const char*, 5> kListNames{"Main", "Main Transmissive", "Shadow", "Scatter", "Scatter Back"};
	std::array<uint32_t, kListNames.size()> listDraws{};
	std::array<uint64_t, kListNames.size()> listTriangles{};
	// what the gpu's culling tested per group (SHADER_TYPES_CULL_STATISTIC_MAIN and _SHADOW): each list it culls by the views it is
	// drawn in (the counts the gpu's decisions, Renderer::GetCullStatistics, are out of)
	std::array<uint64_t, SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT> testedDraws{};
	std::array<uint64_t, SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT> testedTriangles{};
	bool culling = false; // whether the views cull at all (View > Rendering Features > Culling)
	bool gpuCulling = false; // else the cpu culls by the frustum, and the gpu's statistics stay as they were
	bool occlusion = false; // the main views' occlusion culling ran this frame (see Renderer::GetOcclusionModeName)
	bool shadowOcclusion = false;
	uint32_t mainViewCount = 0;
	// the lights: all of them, those with shadows and the shadow views they take (see shadows::Plan)
	uint32_t lightCount = 0;
	uint32_t shadowedLightCount = 0;
	uint32_t shadowViewCount = 0;
	// the clusters (see clusters::Plan): whether they are planned, the light indices of all views, and per cluster
	// reached by any light, the most lights and their mean
	bool clusteredLights = false;
	uint32_t clusterLightIndexCount = 0;
	uint32_t clusterMaxLightCount = 0;
	float clusterMeanLightCount = 0.0F;
	// the indirect lighting (see gfx/indirectlight.h): whether it ran, per clip its voxel size (world units) and voxels
	// per axis, how many clips were voxelized this frame (moved, or the scene changed), what moves (voxelized every
	// frame over the rest), the probes of all clips and the rays each traces a frame, and the hysteresis they blend by
	bool indirectLighting = false;
	bool giTraceTriangles = false; // whether the rays traced the BVHs this frame (see FrameInputs::traceTriangles)
	uint32_t giClipCount = 0;
	std::array<float, SHADER_TYPES_GI_CLIP_COUNT> giVoxelSize{};
	std::array<glm::uvec3, SHADER_TYPES_GI_CLIP_COUNT> giVoxelCounts{};
	uint32_t giClipsVoxelized = 0;
	uint32_t giMovingDraws = 0;
	uint32_t giMovingTriangles = 0;
	uint32_t giProbeCount = 0;
	uint32_t giActiveProbeCount = 0; // traced last frame (the lattice's near surfaces)
	uint32_t giRayCount = 0; // per probe this frame, by the budget
	float giHysteresis = 0.0F;
};

// draws frames: the lights' shadows (see gfx/shadows.h), the light under scattering materials' surfaces, the main pass (in two phases with transmissive materials), the order independent transparency's
// resolve, tonemapping and the backdrop in ComputeMain, and the ui, as a FrameGraph whose transients are the main render
// target, the transparency's lists and the transmission texture.
class Renderer final
{
public:
	// draws into output (see RenderOutput), which must outlive the renderer
	Renderer(Device& device, RenderOutput& output);
	~Renderer();

	// the compute pipelines its passes dispatch, of the main layout's entryPointCount compute entry points: each at
	// specialization 0, and those with others (the visibility buffer's tiers, the Reflection Trace pass's glassless one,
	// and the shading's and the resolve's without what a frame as it is set leaves unused, see myShadingSkipped: of
	// those, what the shaders are compiled without where they have no specialization constants, see gfx::Specialization),
	// made ahead of the first frames (see Scene::Prepare, Pipeline::RequestComputePipelines)
	[[nodiscard]] static std::vector<rhi::ComputePipelineVariant> ComputePipelineVariants(uint32_t entryPointCount);

	// (re)creates the transients for the extent frames are rendered at, and outputExtent, the output's, which they are
	// upscaled to (the same without upscaling, see FrameInputs::upscaling; the gpu must be done with the previous ones), and
	// points the descriptors at them: the render target's color (in every frame's slot), the transmission texture and the
	// transparency's lists. nothing if the extents are the same, and the emitters' stride (SetEmitterStride) and the Ocean
	// Light volume's sides and quality (SetOceanLightSideCount, SetOceanLightQuality) are.
	void Resize(Device& device, Pipeline& pipeline, rhi::Extent2d extent, rhi::Extent2d outputExtent);
	// the emissive lights' traced pixels' stride (see EmitterData::stride): what a quality's is in effect
	// (gi::Quality::emitterStride; SPEEDO_EMITTER_STRIDE's where it is set), what the transients were last made for, and
	// the one the next Resize makes them for, which then (re)creates them at the same extents too
	[[nodiscard]] uint32_t EmitterStrideOf(uint32_t quality) const noexcept { return myEmitterStrideAsked != 0 ? myEmitterStrideAsked : quality; }
	[[nodiscard]] uint32_t GetEmitterStride() const noexcept { return myEmitterStride; }
	void SetEmitterStride(uint32_t stride);
	// the Ocean Light volume's sides (OceanData::lightSideCount): what the transients were last made for, and what the next
	// Resize makes them for (its images and buffers, a side's rows each), which then (re)creates them at the same extents too
	[[nodiscard]] uint32_t GetOceanLightSideCount() const noexcept { return myOceanLightSideCount; }
	void SetOceanLightSideCount(uint32_t sideCount);
	// and its quality (an index of ocean::kLightQualities: its sizes), likewise
	[[nodiscard]] uint8_t GetOceanLightQuality() const noexcept { return myOceanLightQuality; }
	void SetOceanLightQuality(uint8_t quality);

	// puts the transients that are sampled without being written every frame in a layout their descriptors allow (call
	// after Resize, before the next frame)
	void Prepare(CommandBufferHandle cmd);

	// frames drawn into output instead of the renderer's own (a view's capture, see Scene::BeginViewCapture), without the
	// own's final passes that use its image (the ui drawn over it, its present: see RenderOutput::AddFinalPasses), or into
	// the own again (nullptr). the output must outlive its frames. between frames, the scene's resize after (Resize
	// takes the extents)
	void SetCaptureOutput(RenderOutput* output);
	[[nodiscard]] RenderOutput& GetOutput() noexcept { return myCaptureOutput != nullptr ? *myCaptureOutput : myRenderOutput; }

	// records a frame onto queues (its graph's compute passes on the compute queue where the frame has one, see
	// FrameGraph::Execute)
	void Record(FrameQueues& queues, Pipeline& pipeline, const FrameInputs& inputs);

	// the frames' sequences (each pass's frame counts, and the noise and candidates they seed, the indirect lighting's
	// clocks; the jitter's is the views', see Views::RestartSequences) and the histories over frames started again, as
	// on the first frame recorded: so that a capture as many frames after it is the same in every run, whatever came
	// before (the frames drawn while the model loaded and its pipelines were made, which vary: SPEEDO_REPEATABLE, see
	// Scene::RestartSequences). call on the draw thread, before recording a frame
	void RestartSequences();

	[[nodiscard]] const FrameGraph& GetGraph() const noexcept { return myGraph; }

	// how long each pass takes on the gpu (milliseconds, by name): a moving average over the frames that timed it, for
	// the passes timed in the last 2 seconds, in the order they were first timed. any thread.
	[[nodiscard]] std::vector<std::pair<std::string, double>> GetPassTimings() const;

	// the lights and shadow views of the last frame recorded with FrameInputs::captureLights, for debugging. any thread.
	[[nodiscard]] LightCapture GetLightCapture() const;

	// what the occlusion culling decided in the last frame the gpu finished (SHADER_TYPES_CULL_STATISTIC_*), and the occlusion mode's
	// name. any thread.
	[[nodiscard]] std::array<uint32_t, SHADER_TYPES_CULL_STATISTIC_COUNT * SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT> GetCullStatistics() const;
	[[nodiscard]] std::string_view GetOcclusionModeName() const noexcept;
	// what the cpu planned for the last frame recorded. any thread.
	[[nodiscard]] FrameStatistics GetFrameStatistics() const;
	// the graphics pipelines being made for the passes' draws (see RequestDrawListPipelines: a pass draws once its own
	// exist): how many are done, of the most missing since the last frame that missed none (0 of 0 then). any thread
	[[nodiscard]] std::pair<uint32_t, uint32_t> GetGraphicsPipelineProgress() const noexcept;
	// the graphics pipelines the passes asked for in this run (each pass's generic variants, see RequestDrawListPipelines),
	// by the pass's name, in the order first asked: kept with the profile, so that the next run asks for them ahead,
	// alongside the compute pipelines (RequestGraphicsPipelinesAhead), rather than once the scene is ready. any thread
	using RequestedGraphicsPipeline = std::pair<std::string, rhi::GraphicsPipelineVariant>;
	[[nodiscard]] std::vector<RequestedGraphicsPipeline> GetRequestedGraphicsPipelines() const;
	// tasks creating those of pipelines that don't exist yet, as their passes will ask for them (each pass's render target,
	// the main layout): a pass the graph doesn't have (any longer) skipped. for the caller to submit; the pipeline's
	// graphics state left as the last one's. draw thread, after Resize
	[[nodiscard]] std::vector<core::TaskHandle> RequestGraphicsPipelinesAhead(Pipeline& pipeline, std::span<const RequestedGraphicsPipeline> pipelines);
	// the gpu profiler's group its passes are timed in (see GpuProfiler::Begin), for work recorded outside the graph that
	// SPEEDO_GPU_TIMINGS should list with them (the sky's redraw)
	[[nodiscard]] uint64_t GetTimingGroup() const noexcept;
	// whether the last frame recorded traced the surface cache's warm-up rays (its first frames after it started over,
	// see InternalPlanGi): those frames cost more, so a measure of the settled frame time leaves them out. the draw thread's
	[[nodiscard]] bool IsLightingWarmingUp() const noexcept { return myGiCacheWarming; }

private:
	// the frame's draw lists, in the order their records and culling candidates are written
	enum class ListId : uint8_t
	{
		kMain,
		kMainTransmissive,
		kShadow,
		kScatter,
		kScatterBack,
		kCount,
	};
	[[nodiscard]] DrawList& InternalList(ListId list) noexcept;
	[[nodiscard]] const DrawList& InternalList(ListId list) const noexcept { return const_cast<Renderer*>(this)->InternalList(list); }

	// per frame index buffers bound as one array (binding), which grow to the next power of two when a frame needs more
	// than they hold: the replaced one is kept until no frame in flight can use it (myRetiredBuffers)
	struct GrowingBuffers
	{
		std::string name;
		std::string binding;
		size_t elementSize = 0;
		rhi::BufferUsage usage = rhi::BufferUsage::kStorage;
		rhi::MemoryProperty memory = rhi::MemoryProperty::kHostVisible;
		std::vector<Buffer> buffers;
		std::vector<size_t> capacities;
	};
	void InternalCreate(GrowingBuffers& buffers, Device& device, size_t capacity);
	Buffer& InternalReserve(GrowingBuffers& buffers, Pipeline& pipeline, uint16_t frameIndex, size_t count);
	// plans the gpu's culling of the frame's draw lists (see CullCandidate), and writes it
	void InternalPlanCulling(Pipeline& pipeline, const FrameInputs& frame);
	// where the gpu's culling put a list's draws for a view (of the views of its pass: the main views, or the shadow
	// views), if it culled them: the first draws (or all), or the late ones (see SHADER_TYPES_CULL_JOB_LATE)
	[[nodiscard]] std::optional<CulledDraws> InternalCulledDraws(ListId list, uint32_t view, bool late = false) const;
	// whether the gpu culls a list this frame (else the cpu does, by the frustum)
	[[nodiscard]] bool InternalCullsOnGpu(ListId list, const FrameInputs& frame) const noexcept;

	// the frames the model has been still over, for the still histories (see myModelStillFrameCount)
	[[nodiscard]] uint32_t InternalModelStillFrameCount(const FrameInputs& frame) const noexcept;
	// plans the frame's indirect lighting (see gfx/indirectlight.h): the volume for the model (voxelized again when it
	// changes), the lights per cell, and the passes
	void InternalPlanGi(Pipeline& pipeline, const FrameInputs& frame);
	// a persistent buffer of count elements of size bound as binding (all of the frame indices' slots if perFrame), the
	// one it replaces kept until no frame in flight can use it
	void InternalReplaceBuffer(
		Buffer& buffer, Pipeline& pipeline, std::string_view name, std::string_view binding, size_t size,
		rhi::BufferUsage usage = rhi::BufferUsage::kStorage | rhi::BufferUsage::kTransferDestination, // the GI Clear pass fills them
		uint32_t bindingIndex = 0); // its place in an array of buffers

	// records a list's draws for the views (each in its viewport); prepass: the main list's opaque draws as the pre-pass's
	// (myPrepassList, the same runs and culled commands), or the transmissive phase's as its own (myTransmissivePrepassList)
	void InternalDrawViews(FrameGraph::PassContext& context, const FrameInputs& inputs, ListId list, bool late = false, bool prepass = false);
	// RequestDrawListPipelines for a pass (its context's), noting what it asked for (see GetRequestedGraphicsPipelines)
	[[nodiscard]] uint32_t InternalRequestDrawListPipelines(
		const FrameGraph::PassContext& context,
		PipelineBinding& binding,
		const DrawList& list,
		std::span<const rhi::GraphicsPipelineVariant> variants,
		core::TaskExecutor* executor,
		std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include = std::nullopt);

	FrameGraph myGraph;
	FrameGraph::ImageId myColor;
	FrameGraph::ImageId myDepth;
	// the pre-pass's geometry normals (SHADER_TYPES_PREPASS_NORMAL_TEXTURE, see PrepassOutput), with the depth, which the
	// main pass then shades over (DepthTest::kEqual) and the traced shadows start from
	FrameGraph::ImageId myPrepassNormal;
	FrameGraph::ImageId myPrepassMotion; // SHADER_TYPES_PREPASS_MOTION_TEXTURE
	// the visibility buffer (gVisibility: see FragmentPrepass), and whether the main pass's opaque triangles are shaded from it
	// (the Main Visibility pass, ComputeMainVisibility; unless SPEEDO_VISIBILITY_BUFFER=0, read when the graph is made)
	// rather than drawn again over the pre-pass's depth
	FrameGraph::ImageId myPrepassVisibility;
	bool myVisibilityBuffer = true;
	// its tiles sorted by the kernel that shades them (gVisibilityTiles), emptied first: where the frame has materials with
	// an extended layer and without (myVisibilityTiered, see Record)
	FrameGraph::BufferId myVisibilityTiles;
	FrameGraph::PassId myVisibilityClearPass;
	FrameGraph::PassId myVisibilityClassifyPass;
	bool myVisibilityTiered = false;
	// how its tiles were sorted, per frame index (gVisibilityStatistics, host visible), and the share of the tiles with
	// something drawn without a material with an extended layer the last frame that sorted them counted (1 until then):
	// sorting pays where it is renderer::kVisibilityTieredShare or more (see Record)
	std::vector<Buffer> myVisibilityStatisticsBuffers;
	FrameGraph::BufferId myVisibilityStatisticsId;
	float myVisibilityPlainShare = 1.0F;
	// the layer groups the visibility buffer's kernel skips this frame (ComputePipelineVariant::specialization), and the
	// Reflection Trace pass's kernel (SHADER_TYPES_LAYERS_GLASS where the model has no glass)
	uint16_t myVisibilitySpecialization = 0;
	uint16_t myVisibilityNoGlass = 0;
	// what the frame as it is set leaves unused, which its pipelines and kernels are specialized without (SHADER_TYPES_
	// LAYERS_WORLD and after it; as far as they are compiled without where the shaders have no specialization constants,
	// see gfx::Specialization), unless told not to (myStateTiers) and where the materials' pipelines are specialized at
	// all (FrameInputs::specialization): the main pass's shading's (its fragments'
	// pipelines and the visibility buffer's kernel: the world cache and the debug views, where the one is off and none of
	// the others is shown, else neither) and the indirect lighting's resolve's (the world cache, and the emissive
	// surfaces as lights where none lights the scene)
	bool myStateTiers = true;
	uint16_t myShadingSkipped = 0;
	// the clouds' lookups where the frame has none (SHADER_TYPES_LAYERS_CLOUDS: the main pass's shading, in
	// myShadingSkipped, the Reflection Trace pass's kernel, and the indirect lighting's trace and traced resolve, in
	// myResolveSkipped)
	uint16_t myCloudsSkipped = 0;
	uint16_t myResolveSkipped = 0;
	// the tests of a hit's voxel choice (SHADER_TYPES_LAYERS_HIT_*, see GiHitVoxel) each pass's kernel is specialized
	// without, none by default: the probes' and the surface cache's rays (SPEEDO_GI_HIT_SKIP), the near field's and the
	// final gather's (SPEEDO_GI_NEAR_HIT_SKIP), the Reflection Trace pass's hits (SPEEDO_REFLECTION_HIT_SKIP) and the
	// fragments' traced rays' hits (SPEEDO_FRAGMENT_HIT_SKIP: the main pass's pipelines, where they are specialized at
	// all), to measure what a test costs a pass and what leaving it out shows
	uint16_t myGiHitSkipped = 0;
	uint16_t myGiNearHitSkipped = 0;
	uint16_t myReflectionHitSkipped = 0;
	uint16_t myFragmentHitSkipped = 0;
	// the traced shadows' (see SHADER_TYPES_SHADOW_RAW_TEXTURE): the rays' visibility and blockers' distances, the
	// visibility filtered along rows, and along columns (what the main pass takes); each a channel per traced light
	FrameGraph::ImageId myShadowRaw;
	FrameGraph::ImageId myShadowBlocker;
	FrameGraph::ImageId myShadowRows;
	FrameGraph::ImageId myShadowMask;
	FrameGraph::BufferId myShadowTraceList;
	FrameGraph::BufferId myShadowTraceTiles;
	// the indirect lighting's near field (see SHADER_TYPES_GI_NEAR_RAW_TEXTURE): the rays' radiance and whether they met no
	// contact, that filtered along rows, and along columns (what the main pass takes)
	FrameGraph::ImageId myGiNearRaw;
	FrameGraph::ImageId myGiNearRows;
	FrameGraph::ImageId myGiNear;
	// and the final gather's light from past the near field's reach, filtered wider (see SHADER_TYPES_GI_NEAR_FAR_RAW_TEXTURE):
	// those rays' radiance and share, that filtered along rows, and their share filtered along rows as the rest is
	FrameGraph::ImageId myGiNearFarRaw;
	FrameGraph::ImageId myGiNearFarRows;
	FrameGraph::ImageId myGiNearFarShareRows;
	FrameGraph::ImageId myGiNearGuide;
	FrameGraph::ImageId myGiNearGuideRows;
	FrameGraph::ImageId myGiNearGuideShareRows;
	FrameGraph::ImageId myGiNearGuideLast;
	FrameGraph::ImageId myGiNearSurface; // (see SHADER_TYPES_GI_NEAR_SURFACE_TEXTURE)
	// the indirect lighting's lookups' sides (see SHADER_TYPES_GI_SIDES_TEXTURE)
	FrameGraph::ImageId myGiSides;
	FrameGraph::ImageId myTransmission;
	std::unique_ptr<ImageView> myTransmissionLevelView; // a storage view of its level 0, which the Transmission pass writes
	FrameGraph::ImageId myTransmissionSurface; // its pixels' surfaces (see SHADER_TYPES_TRANSMISSION_SURFACE_TEXTURE)
	FrameGraph::ImageId myScatter;
	FrameGraph::ImageId myScatterDepth;
	FrameGraph::ImageId myScatterAlbedo;
	FrameGraph::ImageId myScatterBackDepth;
	FrameGraph::ImageId myScatterNoisy;
	FrameGraph::ImageId myScatterLight;
	// the ui's frosted panels' backdrop: the output under them and within the blur's reach (linear), and that blurred
	// along x (see SHADER_TYPES_UI_BLUR_SOURCE_TEXTURE)
	FrameGraph::ImageId myUiBlurSource;
	FrameGraph::ImageId myUiBlurRows;
	// temporal upscaling (FSR 3.1's, see upscale.slang): the frame's composite at the render size, which the Upscale
	// passes reconstruct at the output's (SHADER_TYPES_COMPOSITE_TEXTURE); their images of the frame (the dilated depth and
	// motion, the farthest depth, the shading change's pyramid and the farthest depth's mean, the shading change, the
	// dilated reactive masks, the luma instability) and the reconstructed previous depth; and what they keep from frame to
	// frame (see myUpscaleImages: at the render size the luma, the accumulation and the luma history, two of each by the
	// frame's parity; at the output's the accumulated color, two, and the new locks)
	FrameGraph::ImageId myComposite;
	FrameGraph::ImageId myUpscaleDilatedDepth;
	FrameGraph::ImageId myUpscaleDilatedMotion;
	FrameGraph::ImageId myUpscaleFarthestDepth;
	std::array<FrameGraph::ImageId, 3> myUpscaleShadingChangeMips{};
	FrameGraph::ImageId myUpscaleFarthestDepthMip;
	FrameGraph::ImageId myUpscaleShadingChange;
	FrameGraph::ImageId myUpscaleReactive;
	FrameGraph::ImageId myUpscaleLumaInstability;
	FrameGraph::BufferId myUpscaleDepth;
	std::array<FrameGraph::ImageId, 2> myUpscaleLuma{};
	std::array<FrameGraph::ImageId, 2> myUpscaleAccumulation{};
	std::array<FrameGraph::ImageId, 2> myUpscaleLumaHistory{};
	std::array<FrameGraph::ImageId, 2> myUpscaleColor{};
	FrameGraph::ImageId myUpscaleNewLocks;
	// the caustics apart from the upscaler's history (see OceanBeamApart): the light the waves' focusing scales per render
	// pixel, then its share of the composite (gOceanBeam); and the reconstruction with them put back, which the passes
	// after take (SHADER_TYPES_UPSCALE_CAUSTICS_TEXTURE), and its pass
	FrameGraph::BufferId myOceanBeam;
	FrameGraph::ImageId myUpscaleCaustics;
	FrameGraph::PassId myUpscaleCausticsPass;
	// the lens pass's image (see LensData): the frame at the output's size as the lens makes it, which the final pass
	// takes where the lens is on; imported, made with the upscaler's images (myLensedImage)
	FrameGraph::ImageId myLensed;
	FrameGraph::PassId myLensPass;
	// the lens's glare (see lens.slang, flare.slang): the bloom's chain (SHADER_TYPES_BLOOM_TEXTURE, a storage view per
	// level, see Resize), the glare's sources (gLensSourceCount, gLensSources) and the passes
	FrameGraph::ImageId myBloom;
	std::vector<std::unique_ptr<ImageView>> myBloomViews;
	FrameGraph::ImageId myFlare; // the flares over black (SHADER_TYPES_FLARE_TEXTURE)
	// the starburst's near field (see ComputeStarburst): every pixel's spikes at half the output's size, the tiles'
	// brightest, which bound its reach, and the lens's image at half the output's size, which it gathers from
	FrameGraph::ImageId myStar;
	FrameGraph::ImageId myStarTiles;
	FrameGraph::ImageId myStarSource;
	// an anamorphic lens's streaks (see ComputeStreakScan): each row's running sum of the image the near field gathers
	FrameGraph::ImageId myStreakSum;
	FrameGraph::PassId myStreakScanPass;
	FrameGraph::PassId myStarTilesPass;
	FrameGraph::PassId myStarburstPass;
	// the depth of field (see dof.slang): the frame and its circles at half the output's size, the gather's result, the
	// tiles' largest circles (and dilated), the frame through it at the output's size, and the passes
	FrameGraph::ImageId myDofHalf;
	FrameGraph::ImageId myDofBlur;
	FrameGraph::ImageId myDofTiles;
	FrameGraph::ImageId myDofTilesDilated;
	FrameGraph::ImageId myDofOut;
	FrameGraph::PassId myDofTilesPass;
	FrameGraph::PassId myDofTilesDilatePass;
	FrameGraph::PassId myDofPreparePass;
	FrameGraph::PassId myDofGatherPass;
	FrameGraph::PassId myDofCompositePass;
	// the motion blur (see motionblur.slang): each pixel's velocity over the shutter, the tiles' longest (and dilated),
	// the frame through it at the output's size, and the passes
	FrameGraph::ImageId myMotionVelocity;
	FrameGraph::ImageId myMotionTiles;
	FrameGraph::ImageId myMotionTilesDilated;
	FrameGraph::ImageId myMotionBlur;
	FrameGraph::PassId myMotionVelocityPass;
	FrameGraph::PassId myMotionTilesPass;
	FrameGraph::PassId myMotionTilesDilatePass;
	FrameGraph::PassId myMotionBlurPass;
	FrameGraph::BufferId myLensSourceCount;
	FrameGraph::BufferId myLensSources;
	FrameGraph::PassId myBloomPass;
	FrameGraph::PassId myFlareClearPass;
	FrameGraph::PassId myFlareSourcesPass;
	FrameGraph::PassId myFlareTrackPass;
	FrameGraph::PassId myFlarePass;
	// the sources' lists, kept from frame to frame (see ComputeFlareTrack: imported into the graph), and whether they
	// have been emptied once
	std::unique_ptr<Buffer> myLensSourceCountBuffer;
	std::unique_ptr<Buffer> myLensSourceBuffer;
	bool myLensSourcesCleared = false;
	// the Flare pass's draws (the Flare layout's quads, see flare.slang)
	void InternalDrawFlares(FrameGraph::PassContext& context);
	// the Ocean Spray Draw pass's: its bursts' sprites in each view (see SHADER_TYPES_DRAW_FLAG_SPRAY)
	void InternalDrawSpray(FrameGraph::PassContext& context);
	// the Ocean Light Draw pass's: its grid's beams into its slices (see VertexOceanLight)
	void InternalDrawOceanLight(FrameGraph::PassContext& context);
	// the Ocean Light volume's sizes by its quality and its sides made (as OceanLightGridSize, OceanLightImageWidth and
	// OceanLightImageHeight have them): its grids' points each way, and its image's columns and rows
	[[nodiscard]] uint32_t InternalOceanLightGridSize() const;
	[[nodiscard]] uint32_t InternalOceanLightWidth() const;
	[[nodiscard]] uint32_t InternalOceanLightHeight() const;
	// sizes its images and buffers by them (see SetOceanLightSideCount, SetOceanLightQuality)
	void InternalSizeOceanLight();
	// and (re)makes its grid's cells' indices for its grid size, where they aren't for it (see Resize)
	void InternalMakeOceanLightIndices(Device& device);
	RenderOutput& myRenderOutput;
	std::vector<FrameGraph::PassId> myRenderOutputPasses; // its final passes that use its image (see SetCaptureOutput)
	RenderOutput* myCaptureOutput = nullptr; // see SetCaptureOutput
	FrameGraph::ImageId myOutput;
	FrameGraph::ImageId myShadowAtlas;
	FrameGraph::ImageId myShadowTransmittance; // see SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE
	FrameGraph::BufferId myCausticPhotons; // see gCausticPhotons
	FrameGraph::BufferId myOitHeads;
	FrameGraph::BufferId myOitNodes;
	FrameGraph::BufferId myOitCounter;
	FrameGraph::BufferId myExposureHistogram;
	FrameGraph::PassId myTransmissionPass;
	FrameGraph::PassId myTransmissionMipsPass;
	FrameGraph::PassId myTransmissivePrepass;
	FrameGraph::PassId myTransmissivePhase;
	// the rough glass's light (SHADER_TYPES_GLASS_LIGHT_TEXTURE: the transmissive phase's second color attachment) and
	// its history, kept from frame to frame (the Glass History pass's copy of it); whether the history holds the last
	// frame's (the passes ran), and what that frame was drawn with (see SHADER_TYPES_TRACED_GLASS_STILL)
	FrameGraph::ImageId myGlassLight;
	FrameGraph::ImageId myGlassHistory;
	FrameGraph::PassId myGlassHistoryPass;
	bool myGlassHistoryValid = false;
	uint64_t myGlassHistoryKey = 0;
	FrameGraph::PassId myShadowPass;
	FrameGraph::PassId myShadowTransmittancePass;
	FrameGraph::PassId myCausticsClearPass;
	FrameGraph::PassId myCausticsPass;
	FrameGraph::PassId myScatterBackPass;
	FrameGraph::PassId myScatterPass;
	FrameGraph::PassId myScatterBlurPass;
	FrameGraph::PassId myScatterDenoisePass;
	FrameGraph::PassId myUiBlurXPass;
	FrameGraph::PassId myUiBlurYPass;
	// the frame's composite: into the output (ComputeMain), or at the render size and upscaled (Composite, then the Upscale
	// passes and Sharpen)
	FrameGraph::PassId myComputeMainPass;
	FrameGraph::PassId myCompositePass;
	// clear, prepare inputs, shading change pyramid, shading change, prepare reactivity, luma instability, accumulate
	std::array<FrameGraph::PassId, 7> myUpscalePasses{};
	FrameGraph::PassId mySharpenPass;

	// per frame index: the shadows' views and each light's first (gShadowViews, gLightShadows), host visible
	std::vector<Buffer> myShadowViewBuffers;
	std::vector<Buffer> myLightShadowBuffers;
	// the frame's traced shadows (gShadowTrace[frame], see ShadowTraceData), and whether any light's are
	std::vector<Buffer> myShadowTraceBuffers;
	bool myShadowsTraced = false;
	FrameGraph::PassId myShadowTraceClearPass;
	FrameGraph::PassId myShadowClassifyPass;
	FrameGraph::PassId myShadowTracePass;
	FrameGraph::PassId myShadowDenoiseXPass;
	FrameGraph::PassId myShadowDenoiseYPass;
	shadows::ShadowPlan myShadowPlan;
	// the atlas's tiles kept from frame to frame (the atlas is persistent, see FrameGraph::ImageDesc::persistent): the last
	// frame's views (tile and view projection), the model and shadow draws they were drawn from, and per view of this
	// frame's whether it keeps its tile (the same view in the same tile, nothing that moves in its frustum: see
	// InternalPlanShadowCache). SPEEDO_SHADOW_CACHE=0 draws every view every frame
	std::vector<ShadowData> myShadowCachedViews;
	const Model* myShadowCachedModel = nullptr;
	size_t myShadowCachedDrawCount = 0;
	size_t myShadowCachedTransmittanceCount = 0; // the transmissive draws the transmittance's tiles were drawn from
	bool myShadowCachedCaustics = false; // and whether their rgb is the caustics' (see SHADER_TYPES_SHADOWS_CAUSTICS)
	std::vector<uint8_t> myShadowViewKept;
	// a frame's shadow tiles were cleared rather than drawn (their pipelines still being made): the next keeps none. set by
	// the shadow passes as they record (any thread)
	std::atomic_bool myShadowCacheStale = false;
	bool myShadowCacheOn = true;
	void InternalPlanShadowCache(const FrameInputs& frame);
	// per frame index: the clusters' views, ranges and light indices (gClusterViews, gClusters, gClusterLights), host
	// visible
	std::vector<Buffer> myClusterViewBuffers;
	std::vector<Buffer> myClusterBuffers;
	std::vector<Buffer> myClusterLightBuffers;
	// per frame index: the ui's frosted panels (gUiBlurRects), host visible, and the UI Blur passes' thread counts
	std::vector<Buffer> myUiBlurRectBuffers;
	// per frame index, the draw lists' DrawRecords (gDrawRecords)
	GrowingBuffers myDrawRecords;
	// the gpu's culling (the Cull pass, see CullCandidate): per frame index its candidates (growing), jobs and views
	// (host visible), and the commands and counts it writes (growing, device local), bound for the passes drawing them
	// (myCullCommands, myCullCounts). each list's first job (kNoJob: not culled on the gpu), and the job count, and the
	// most candidates of a job, the Cull pass's dispatch
	static constexpr uint32_t kNoJob = ~0U;
	bool myGpuCulling = true; // where the draws are indirect, unless SPEEDO_GPU_CULLING=0 (the constructor decides)
	GrowingBuffers myCullCandidates;
	GrowingBuffers myCullCommandBuffers;
	GrowingBuffers myCullCountBuffers;
	std::vector<Buffer> myCullJobBuffers;
	std::vector<Buffer> myCullViewBuffers;
	FrameGraph::BufferId myCullCommands;
	FrameGraph::BufferId myCullCounts;
	FrameGraph::PassId myCullClearPass;
	FrameGraph::PassId myCullPass;
	std::array<uint32_t, std::to_underlying(ListId::kCount)> myCullFirstJob{};
	std::array<uint32_t, std::to_underlying(ListId::kCount)> myCullLateFirstJob{};
	// the Cull pass's (myCullEarlyJobCount), then the Cull Shadows Late pass's, then the Cull Late pass's
	std::vector<CullJob> myCullJobs;
	uint32_t myCullEarlyJobCount = 0;
	uint32_t myCullShadowLateJobBase = 0;
	uint32_t myCullShadowLateJobCount = 0;
	uint32_t myCullShadowLateMaxCandidateCount = 0;
	uint32_t myCullMainLateJobBase = 0;
	uint32_t myCullCountCount = 0;
	uint32_t myCullMaxCandidateCount = 0;
	uint32_t myCullLateMaxCandidateCount = 0;
	// occlusion culling (see the Depth Pyramid pass): whether it is wanted (SPEEDO_OCCLUSION_CULLING), and on this frame;
	// the main pass's draws seen last frame first, then a depth pyramid of the main depth, then the rest that it doesn't
	// hide (Main Late). the visibility per draw and main view (gCullVisibility), kept from frame to frame, growing
	bool myOcclusionCulling = true;
	bool myShadowOcclusionCulling = false; // SPEEDO_SHADOW_OCCLUSION_CULLING=1 (the constructor decides)
	bool myOcclusionThisFrame = false;
	// how what is hidden is found (SPEEDO_OCCLUSION_MODE): two-phase (the draws seen last frame, a pyramid of them, then
	// the rest), reprojected (one phase, against the last frame's depth reprojected, see ComputeDepthReproject) or hybrid
	// (what that doesn't hide first, then the rest against a pyramid of it)
	enum class OcclusionMode : uint8_t
	{
		kTwoPhase,
		kReprojected,
		kHybrid,
	};
	OcclusionMode myOcclusionMode = OcclusionMode::kTwoPhase;
	// the depth reprojection's: the last frame's depth of what doesn't move (gPreviousDepth, kept: recreated, and not
	// valid, on resizes), its extent and views, and the frame's reprojected (gReprojectedDepth, a transient), and the
	// main depth's stencil, which marks what moves
	FrameGraph::BufferId myPreviousDepth;
	FrameGraph::BufferId myReprojectedDepth;
	Buffer myPreviousDepthBuffer;
	rhi::Extent2d myPreviousExtent{};
	bool myPreviousValid = false;
	std::vector<glm::mat4> myPreviousInverseViewProjections;
	std::vector<rhi::Viewport> myPreviousViewports;
	std::unique_ptr<ImageView> myStencilView;
	FrameGraph::PassId myDepthReprojectClearPass;
	FrameGraph::PassId myDepthReprojectPass;
	FrameGraph::PassId myDepthPyramidReprojectedPass;
	FrameGraph::PassId myCullReprojectedPass;
	FrameGraph::PassId myDepthSavePass;
	// per frame index, what the occlusion culling decided (gCullStatistics), host visible: read after the frame's fence,
	// the last frame's kept, and with SPEEDO_GPU_TIMINGS=1 summed for the destructor's averages
	std::vector<Buffer> myCullStatisticsBuffers;
	FrameGraph::BufferId myCullStatisticsId;
	core::ConcurrentAccess<std::array<uint32_t, SHADER_TYPES_CULL_STATISTIC_COUNT * SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT>> myCullStatistics;
	std::array<uint64_t, SHADER_TYPES_CULL_STATISTIC_COUNT * SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT> myCullStatisticSums{};
	uint64_t myCullStatisticFrameCount = 0;
	FrameStatistics myFrameStatisticsThisFrame; // filled in while recording, then published
	core::ConcurrentAccess<FrameStatistics> myFrameStatistics;
	// the graphics pipelines the passes found missing (RequestDrawListPipelines): counted while recording, then published
	// with the most missing since a frame missed none (GetGraphicsPipelineProgress)
	std::atomic_uint32_t myMissingGraphicsPipelineCountThisFrame{0};
	std::atomic_uint32_t myMissingGraphicsPipelineCount{0};
	std::atomic_uint32_t myMissingGraphicsPipelinePeak{0};
	// see GetRequestedGraphicsPipelines
	core::ConcurrentAccess<std::vector<RequestedGraphicsPipeline>> myRequestedGraphicsPipelines;
	bool myCountEmulated = false;
	// what of the frame asks for the compute queue (the GI pass and the traced shadows' chain, or Clouds and Clouds Resolve):
	// DeviceLimits::asyncComputeWork, by the gpu's vendor
	rhi::AsyncComputeWork myAsyncComputeWork = rhi::AsyncComputeWork::kVolumes;
	FrameGraph::ImageId myDepthPyramid;
	std::vector<std::unique_ptr<ImageView>> myDepthPyramidViews; // a storage view per level
	FrameGraph::BufferId myCullVisibility;
	Buffer myCullVisibilityBuffer;
	size_t myCullVisibilityCapacity = 0;
	FrameGraph::PassId myDepthPyramidPass;
	FrameGraph::PassId myCullLatePass;
	FrameGraph::PassId myPrepassLatePass;
	FrameGraph::PassId myMainLatePass;
	// the main pass's opaque phase (see Main Visibility, which can leave it nothing)
	FrameGraph::PassId myMainPass;
	// the shadow views' occlusion culling, as the main pass's two-phase: the casters each saw last frame first (Shadows),
	// a pyramid of the atlas (Shadow Depth Pyramid), then the rest it doesn't hide (Cull Shadows Late, Shadows Late)
	bool myShadowOcclusionThisFrame = false;
	FrameGraph::ImageId myShadowDepthPyramid;
	std::vector<std::unique_ptr<ImageView>> myShadowDepthPyramidViews;
	FrameGraph::PassId myShadowDepthPyramidPass;
	FrameGraph::PassId myCullShadowsLatePass;
	FrameGraph::PassId myShadowsLatePass;

	// the indirect lighting (FrameInputs::indirectLighting; SPEEDO_GI_RESOLUTION voxels along the scene's longest axis, SPEEDO_GI_CLIP_COUNT
	// clips): its clipmap, what it was made for (the model, its bounds and its draws), the persistent buffers (voxels,
	// radiance, rays, the probes' irradiance and depth: see GiData), per frame index its parameters (host visible), and
	// what the voxelizer and the voxels' lighting read (growing). per clip, whether it is voxelized this frame (it moved,
	// or the scene changed) and its static jobs then (the first in gGiJobs, their count and triangles). the probes' rays
	// a frame (SPEEDO_GI_RAY_COUNT) and the frames their set of directions takes (SPEEDO_GI_RAY_PHASE_COUNT, and which
	// subset is the frame's: GiData::rayPhase), their spacing (SPEEDO_GI_PROBE_SPACING), what they keep of a frame
	// (SPEEDO_GI_HYSTERESIS), whether the voxels take their light (SPEEDO_GI_BOUNCE), which half of the probes' buffers
	// is the frame's (see GiData::probeFirst), and whether the frame keeps nothing of the last (GiData::reset)
	uint32_t myGiResolution = gi::kDefaultResolution; // the clipmap's (FrameInputs::giResolution, when it was made)
	// the clipmap's levels (SPEEDO_GI_CLIP_COUNT: a clip each, and each of split screen's views one of each level but the
	// last), and the device's largest 3D image, which the resolve's volumes stack the clips in (see gi::MakeClipmap)
	uint32_t myGiLevelCount = 3;
	uint32_t myGiMaxVolumeSide = 0;
	float myGiLookAhead = 0.75F; // SPEEDO_GI_LOOK_AHEAD: how far ahead of the eye the finer clips are centered, see gi::MakeClipmap
	float myGiEmissionReach = 0.5F; // SPEEDO_GI_EMISSION_REACH: see GiData::emissionReach
	uint32_t myGiRayCount = 128; // at most: SPEEDO_GI_RAY_COUNT
	uint32_t myGiRayBudget = 0; // rays a frame over all probes where SPEEDO_GI_RAY_BUDGET sets them (0: FrameInputs::giRayBudget)
	uint32_t myGiReferenceRayCount = 256; // SPEEDO_GI_REFERENCE_RAYS, see GiData::referenceRayCount
	uint32_t myGiRayCountThisFrame = 128;
	uint32_t myGiActiveProbeCount = 0; // what the last frame of this index counted (see gGiStatistics)
	uint64_t myGiActiveProbeSum = 0; // over the frames, for SPEEDO_GPU_TIMINGS' summary
	uint64_t myGiRayCountSum = 0;
	uint64_t myGiProbeVoxelSum = 0; // the voxels the probes were resolved into (myGiClipProbeVoxelCounts), for the summary too
	uint32_t myGiStatisticFrameCount = 0;
	std::vector<Buffer> myGiStatisticsBuffers;
	FrameGraph::BufferId myGiStatisticsId;
	uint32_t myGiRayPhaseCount = 32;
	// the coarser levels' clips updated in turn, a level a frame, the finest level's every frame (see GiData::updated),
	// and every clip in a frame that resets, starts the surface cache or dumps, and a clip voxelized (moved) whenever:
	// SPEEDO_GI_STAGGER=0 updates every clip every frame
	bool myGiStagger = true;
	// whether the finest level takes its turn with the coarser ones once every clip's surface cache is warm (see
	// InternalPlanGi): SPEEDO_GI_STAGGER=coarser keeps its clips updated every frame
	bool myGiStaggerFinest = true;
	uint32_t myGiStaggerFrame = 0;
	uint32_t myGiRelightPhaseCount = 4; // see kGiRelightPhaseCount
	// a clip's clock, which advances only in the frames it is updated, and what changed since it was last updated, which
	// its next update takes in (see GiData::frameStamp)
	struct GiClipClock
	{
		uint32_t frameStamp = 0; // see GiData::frameStamp
		// the frame stamps of the last update what moves was voxelized in, and of the one before it (GiData::restoreStamp)
		uint32_t movingStamp = 0;
		uint32_t restoreStamp = 0;
		uint32_t rayPhase = 0; // over two laps of the phases (see GiData::rayPhase)
		uint32_t probeHalf = 0; // which half of the probes' buffers and the cache's tables is this update's (see GiData::probeFirst)
		uint32_t updatesSinceCacheReset = 0; // since its surface cache last started over (GiData::cacheReset)
		uint32_t raysSinceCacheReset = 0; // the rays a voxel read every update has traced since (the cache's window is half of them)
		// since it was last updated: the frames (in sixtieths of a second where the probes blend by time, see
		// myGiTimeBased), which its blend is raised to, and whether the lights changed, the emitters started or stopped
		// lighting or the cache started over
		double frames = 0.0;
		bool lightsChanged = false;
		bool emittersToggled = false;
		bool cacheReset = false;
		bool updated = true; // this frame
		bool relight = false; // this frame: its static voxels lit again for the lights changed since (GI Light Static)
		// a gradual change of the lights (see myGiLightsGradual: the sun moving) is taken in over kGiRelightPhaseCount
		// updates, a share of the static voxels each (GiData::relightPhase): this update's share and how many are to
		// come for the last change; and whether a change since the last update was not gradual, which lights every voxel
		// at once (as does a voxelizing or the emitters toggling)
		uint32_t relightPhase = 0;
		uint32_t relightPhaseCount = 1;
		uint32_t relightLeft = 0;
		bool relightAll = false;
	};
	std::vector<GiClipClock> myGiClipClocks;
	// which clips each frame index's frame updated (a bit each), and what each counted the last time it was (its probes
	// traced and its cache's blocks wanting a page, see SHADER_TYPES_GI_STATISTIC_CLIP_FIRST): the ray budget and the cache's pool go
	// by every clip's
	std::array<uint32_t, SHADER_TYPES_FRAME_COUNT> myGiClipsUpdated{};
	std::array<uint32_t, SHADER_TYPES_GI_CLIP_COUNT> myGiClipProbeCounts{};
	std::array<uint32_t, SHADER_TYPES_GI_CLIP_COUNT> myGiClipCacheBlockCounts{};
	std::array<uint32_t, SHADER_TYPES_GI_CLIP_COUNT> myGiClipProbeVoxelCounts{}; // the voxels the probes were resolved into (GiData::probes)
	// the probes hold what they have every second lap once the scene has been still for two (see GiData::probeFreeze):
	// SPEEDO_GI_PROBE_FREEZE=0 for never, and the frames it has been still
	bool myGiProbeFreeze = true;
	uint32_t myGiStillFrameCount = 0;
	uint32_t myGiProbeSpacing = 8;
	float myGiHysteresis = 0.97F;
	// the probes' blend by time rather than frames, and the surface cache's window by the frames since it started over
	// (SPEEDO_GI_TIME_BASED=0 neither, as they were): SPEEDO_GI_HYSTERESIS is the blend at 60 frames a second, raised to the
	// frames' length in sixtieths, smoothed over about ten (myGiFrameSeconds)
	bool myGiTimeBased = true;
	double myGiFrameSeconds = 1.0 / 60.0;
	std::optional<std::chrono::steady_clock::time_point> myGiFrameTime;
	// SPEEDO_TIME_FRAME_SECONDS: a frame's length, fixed, rather than the time between frames, as the scene's clock takes it
	// (the probes' blend then the same in every run, whatever the frames took)
	std::optional<double> myGiFixedFrameSeconds;
	bool myGiBounce = true;
	bool myGiAdapt = false;
	bool myGiDump = false; // SPEEDO_GI_DUMP: a probe per clip dumped at exit
	glm::vec3 myGiDumpPoint{0.0F};
	std::optional<glm::ivec2> myGiDumpPixel; // SPEEDO_GI_DUMP=pixel:<x>,<y>: the point is what is under the pixel
	std::array<float, SHADER_TYPES_GI_CLIP_COUNT * SHADER_TYPES_GI_DUMP_FLOAT_COUNT> myGiDumpValues{};
	bool myGiReset = true;
	bool myGiRestart = false; // the next frame as if the scene had changed (RestartSequences)
	// whether the indirect lighting's buffers are new this frame, and so cleared before anything reads them (see the GI
	// Clear pass)
	bool myGiClearBuffers = true;
	uint32_t myGiFramesSinceReset = 0;
	bool myGiCacheWarming = false; // see IsLightingWarmingUp
	bool myGiRevoxelize = false; // SPEEDO_GI_REVOXELIZE=1: every clip voxelized again every frame
	// SPEEDO_GI_EYE_PATH: where the clips are centered, a point a frame, and toward what (see gi::MakeClipmap)
	struct GiEyePoint
	{
		glm::vec3 eye{0.0F};
		std::optional<glm::vec3> look;
	};
	std::vector<GiEyePoint> myGiEyePath;
	size_t myGiEyePathNext = 0;
	bool myGiEyeLog = false; // SPEEDO_GI_EYE_LOG=1: each frame's
	gi::Clipmap myGiClipmap;
	const Model* myGiModel = nullptr;
	Bounds3f myGiBounds;
	size_t myGiItemCount = 0;
	struct GiClipJobs
	{
		bool voxelize = false;
		glm::ivec3 scroll{0}; // see GiData::scroll
		uint32_t base = 0;
		uint32_t count = 0;
		uint32_t triangleCount = 0;
	};
	std::array<GiClipJobs, SHADER_TYPES_GI_CLIP_COUNT> myGiClipJobs{};
	// what moves (skinned, morphed, animated), voxelized each frame over the static voxels (kept, see GI Keep): its jobs
	// after the static ones (from myGiMovingJobBase)
	uint32_t myGiMovingJobBase = 0;
	uint32_t myGiMovingJobCount = 0;
	uint32_t myGiMovingTriangleCount = 0;
	std::array<Buffer, 2> myGiStaticVoxelBuffers; // as myGiVoxelBuffers
	std::array<FrameGraph::BufferId, 2> myGiStaticVoxels{};
	FrameGraph::PassId myGiKeepPass;
	// the static voxels' direct light (gGiDirect) is made again when the lights change: the last frame's lights,
	// and the fog they come through (see AerialPerspectiveData::fog)
	FrameGraph::PassId myGiLightStaticPass;
	std::vector<LightData> myGiLights;
	std::array<float, 4> myGiFog{};
	std::array<float, 12> myGiCloudShadow{}; // and the clouds they were lit under (renderer::GiCloudShadow)
	// and their shadow's drift (see InternalPlanGi): the updates the world cache's window may hold while it changes
	// (renderer::CloudShadowWindow of myCloudShadowRate), how much it has changed since the static voxels were last lit,
	// and whether they are lit again this frame
	uint32_t myGiCloudWindow = 0xFFFF;
	float myGiCloudShadowChange = 0.0F;
	bool myGiCloudRelight = false;
	bool myGiLightsChanged = false;
	// and whether they changed a little (the same lights, turned and dimmed a little: the sky's sun as the time of day
	// advances), for how many frames more the surface cache follows them rather than starting over (see
	// kGiLightsFollowFrameCount)
	bool myGiLightsGradual = false;
	uint32_t myGiLightsFollowFrames = 0;
	// while the cache follows them: the most samples a voxel's mean is of (see InternalPlanGi), and the frames since the
	// lights last changed
	uint32_t myGiLightsFollowSampleCount = 32;
	// the frames over which the scene's light is as good as still (see InternalPlanGi): what the still histories go by
	uint32_t myLightStillFrameCount = 0xFFFF;
	// the frames in a row the model's pose has stayed as it was (FrameInputs::modelStill: its animation paused or
	// frozen), counted by Record, and what the still histories go by (the near field's, the emitters' and their
	// caustics', the rough glass's): those frames for a model that has an animation, as many as there can be for one
	// that has none, 0 without a model. a still history is no longer than half of them, as of the light's
	// (myLightStillFrameCount): InternalModelStillFrameCount
	uint32_t myModelStillFrameCount = 0;
	uint32_t myGiLightsStillFrames = 0;
	// whether the emitters started or stopped lighting this frame (the static voxels' kept part of their light is then made
	// again, see GiData::lightsOnly)
	bool myGiEmittersToggled = false;
	Buffer myGiFlagBuffer;
	FrameGraph::BufferId myGiFlags;
	// per voxel which of its probes it sees, where the rays trace the BVHs (see ComputeGiResolve)
	Buffer myGiVisibilityBuffer;
	FrameGraph::BufferId myGiVisibility;
	// the surface cache (gGiCache, see GiData::cacheRayCount): FrameInputs::giSurfaceCache, SPEEDO_GI_CACHE_RAYS rays a voxel a
	// frame, SPEEDO_GI_CACHE_SAMPLES the most samples a voxel's mean is of, and its filter's passes and edge
	// (SPEEDO_GI_CACHE_FILTER_PASSES, SPEEDO_GI_CACHE_SIGMA: see GiData::cacheFilterPassCount)
	// its storage (see GiCachePopPage), only while it is on: the pages (gGiCache), the filter's records (gGiCacheRecords),
	// the blocks' page and record tables (gGiCacheBlocks) and the free pages (gGiCacheFree); the pages and records they
	// hold (0: none made), grown to what the resolve counted (SHADER_TYPES_GI_STATISTIC_CACHE_*, a frame or two behind), and the
	// blocks of the clipmap they were made for
	std::array<Buffer, SHADER_TYPES_GI_CACHE_WORD_COUNT> myGiCacheBuffers;
	std::array<FrameGraph::BufferId, SHADER_TYPES_GI_CACHE_WORD_COUNT> myGiCache{};
	std::array<Buffer, SHADER_TYPES_GI_CACHE_RECORD_WORD_COUNT> myGiCacheRecordBuffers;
	std::array<FrameGraph::BufferId, SHADER_TYPES_GI_CACHE_RECORD_WORD_COUNT> myGiCacheRecords{};
	Buffer myGiCacheTableBuffer;
	FrameGraph::BufferId myGiCacheTables;
	Buffer myGiCacheFreeBuffer;
	FrameGraph::BufferId myGiCacheFree;
	uint32_t myGiCachePageCapacity = 0;
	uint32_t myGiCacheRecordCapacity = 0;
	uint32_t myGiCacheBlockCount = 0;
	uint32_t myGiCacheBlocksCounted = 0; // the resolve's SHADER_TYPES_GI_STATISTIC_CACHE_BLOCKS
	uint32_t myGiCacheActiveBlocksCounted = 0; // and SHADER_TYPES_GI_STATISTIC_CACHE_ACTIVE_BLOCKS
	// this frame: whether the storage is made anew (GiData::cacheInit), the threads the prepare runs, and the pages and
	// free list the pool grew from (copied by the GI Cache Grow pass, then retired: GiData::cacheGrowFirst their count)
	bool myGiCacheInit = false;
	uint32_t myGiCachePrepareThreadCount = 0;
	uint32_t myGiCacheGrowFirst = 0;
	std::array<Buffer, SHADER_TYPES_GI_CACHE_WORD_COUNT> myGiCacheGrowPages;
	Buffer myGiCacheGrowFree;
	FrameGraph::PassId myGiCacheGrowPass;
	// the world cache (docs/world-cache-plan.md; GiData::worldOn): on (SPEEDO_GI_WORLD=1), its storage (gGiWorld, only while
	// it is on), its cells (SPEEDO_GI_WORLD_CELLS, a power of two), the frame's slots of sums and its levels
	// (SPEEDO_GI_WORLD_LEVELS); whether it is made anew this frame (all of it zeroed: GI World Clear), its frame count
	// (the cells' stamps), and over the frames timed, what it counted (SHADER_TYPES_GI_WORLD_COUNTER_*): summed, and the most slots a
	// frame took
	bool myGiWorldOn = false;
	Buffer myGiWorldBuffer;
	FrameGraph::BufferId myGiWorld;
	uint32_t myGiWorldCellCount = 1U << 20;
	uint32_t myGiWorldSlotCount = 0;
	uint32_t myGiWorldLevelCount = 5;
	bool myGiWorldInit = false;
	uint32_t myGiWorldFrame = 0;
	// every how many frames a cell takes samples (GiData::worldStride: a power of two), and the frames until it may change
	// again (those whose counters are still of the stride before)
	uint32_t myGiWorldStride = 1;
	uint32_t myGiWorldStrideHoldFrameCount = 0;
	FrameGraph::PassId myGiWorldClearPass;
	FrameGraph::PassId myGiWorldFoldPass;
	std::array<uint64_t, SHADER_TYPES_GI_WORLD_COUNTER_COUNT> myGiWorldCounterSums{};
	uint32_t myGiWorldMostSlots = 0;
	uint32_t myGiWorldFrameCount = 0;
	// the table's occupancy, the last SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT frames' parts of it (their sum a sweep of the whole),
	// and the most live cells a sweep counted
	std::array<uint32_t, SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT> myGiWorldHeld{};
	std::array<uint32_t, SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT> myGiWorldLive{};
	uint32_t myGiWorldSweepFrameCount = 0;
	uint32_t myGiWorldMostLive = 0;
	uint32_t myGiCacheRayCount = 1;
	// SPEEDO_GI_CACHE_SAMPLES: see GiData::cacheSampleCount. 4096: the far wall of MovingInterior's room, lit by the sun's patch on
	// the floor that few of its rays meet, held a blotchy noise of 0.9 of 255 between two seeds of the rays' directions
	// with 1024 that changed over half a minute, a pattern that stayed put (the user's report, 2026-11-19), 0.44 with
	// 4096. past 2048 the faces' halves rounded to the nearest climbed without end, see GiHalfDithered
	uint32_t myGiCacheSampleCount = 4096;
	uint32_t myGiCacheFastSampleCount = 16; // SPEEDO_GI_CACHE_FAST_SAMPLES: see GiData::cacheFastCount
	// how long after a lookup last read a block of the surface cache its filter still runs in it (SPEEDO_GI_CACHE_SEEN_SECONDS;
	// GiData::cacheSeenFrameCount, in the clip's updates by the frames' length): what something passing hides is back
	// within it (MovingInterior's sphere over the camera for a third of a second), and showed its unfiltered entries for a
	// frame with the 2 updates it was
	double myGiCacheSeenSeconds = 1.0;
	uint32_t myGiCacheFilterPassCount = 3;
	float myGiCacheSigma = 8.0F;
	// the frames since the cache started over after which it is settled (see GiData::cacheSettled):
	// SPEEDO_GI_CACHE_SETTLED_FRAMES, by default kGiCacheSettledUpdateCount (when a window of 1024 has them all: a
	// longer window goes on filling after, its cap rising half a sample an update as its rays come every other update);
	// set, every entry then traces as one with a full mean (GiData::cacheSettled's 2)
	uint32_t myGiCacheSettledFrameCount = 0;
	bool myGiCacheEverywhere = false; // SPEEDO_GI_CACHE_EVERYWHERE=1: see GiData::cacheEverywhere
	uint32_t myGiCacheKeepFrameCount = 1024; // SPEEDO_GI_CACHE_KEEP_FRAMES: see GiData::cacheKeepFrameCount
	bool myGiCacheShow = false; // SPEEDO_GI_CACHE_SHOW=1: see GiData::cacheShow
	uint32_t myGiLookupLevel = 0; // SPEEDO_GI_LOOKUP_LEVEL + 1: see GiData::lookupLevel
	uint32_t myGiCacheThin = 2; // SPEEDO_GI_CACHE_THIN: see GiData::cacheThin
	uint32_t myGiProbes = 1; // SPEEDO_GI_PROBES: see GiData::probes
	uint32_t myGiProbeAirInterval = 8; // SPEEDO_GI_PROBE_AIR_INTERVAL: its upper bits, while the lights are still
	bool myGiSurfaceCacheOn = false; // this frame (FrameInputs::giSurfaceCache), for the GI pass's filter
	bool myGiTraceBvh = false; // this frame: the rays trace the BVHs (SHADER_TYPES_GI_TRACE_BVH, see ComputeGiResolveTraced)
	// the near field (see GiData::nearReach): its rays' reach in voxels (SPEEDO_GI_NEAR_REACH), the power of the share that
	// met no contact the volume's lookup is weighed by (SPEEDO_GI_NEAR_POWER), what the shading shows of it
	// (SPEEDO_GI_NEAR_SHOW), whether it runs this frame (FrameInputs::giNearField, where the rays trace the BVHs), and its
	// passes
	float myGiNearReach = 8.0F;
	uint32_t myGiNearStride = gi::kDefaultNearStride; // the frame's FrameInputs::giNearStride (see GiData::nearStride)
	float myGiNearPower = 2.0F;
	uint32_t myGiNearShow = 0;
	bool myGiNearOn = false;
	// whether the near field's passes gather the opaque surfaces' indirect light this frame (FrameInputs::giGather, where
	// the rays trace the BVHs: see GiData::nearGather)
	bool myGiGatherOn = false;
	// whether they hold the path traced reference's samples instead this frame (SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE,
	// see GiNearPath)
	bool myGiPathReferenceOn = false;
	// whether its light from past the near field's reach is filtered apart (SPEEDO_GI_GATHER_FAR_APART, see
	// SHADER_TYPES_GI_NEAR_GATHER_FAR_APART)
	bool myGiGatherFarApart = true;
	// whether the lookups' sides are found this frame (the GI Sides pass), where the surface cache's entries are anchored
	bool myGiSidesOn = false;
	FrameGraph::PassId myGiNearPass;
	FrameGraph::PassId myGiNearXPass;
	FrameGraph::PassId myGiNearYPass;
	// whether the final gather's filter is guided (SPEEDO_GI_GATHER_GUIDED, see SHADER_TYPES_GI_NEAR_GATHER_GUIDED), and
	// whether the last frame's kept its guide for this one (see SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE)
	bool myGiGatherGuided = true;
	// the most rays a frame the final gather's traced pixels of what moves take (GiData::nearMovingRayCount): what
	// SPEEDO_GI_GATHER_MOVING_RAY_COUNT allows, and of that what the frames' counts let fit the rays' share
	uint32_t myGiGatherMovingRayCount = SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT;
	uint32_t myGiNearMovingRayCount = 1;
	// the final gather's: what it shows, its far light's history, and how its rays changed the histories (see
	// SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE)
	std::array<FrameGraph::ImageId, 2> myGiNearShown;
	std::array<FrameGraph::ImageId, 2> myGiNearFarHistory;
	FrameGraph::ImageId myGiNearChange;
	FrameGraph::ImageId myGiNearFarChange;
	bool myGiNearGuideKept = false;
	// whether its rays are resampled (SPEEDO_GI_GATHER_RESTIR, see SHADER_TYPES_GI_NEAR_GATHER_RESTIR), their reservoirs
	// (three by two, see SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE), whether the last frame's kept them for this one, and the
	// pass that reuses them (GI Near Reuse)
	bool myGiGatherRestir = true;
	std::array<FrameGraph::ImageId, 6> myGiNearReservoir;
	bool myGiNearRestirKept = false;
	FrameGraph::PassId myGiNearReusePass;
	// the near field accumulated over frames (see ComputeGiNearTemporal): its history, two of each (by the frame's parity:
	// SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE), made with the frame graph's transients; the frame's weight in it
	// (SPEEDO_GI_NEAR_HISTORY_FRAME_COUNT, its reciprocal), whether last frame's holds anything (it ran, at this size), and
	// the frames it has run (GiData::nearFrame)
	struct ScreenImage
	{
		std::unique_ptr<Image> image;
		std::unique_ptr<ImageView> view;
	};
	std::array<ScreenImage, 2> myGiNearHistoryImages;
	std::array<ScreenImage, 2> myGiNearHistoryDistanceImages;
	// the lookups' sides kept from frame to frame (see SHADER_TYPES_GI_SIDES_HISTORY_TEXTURE), as the near field's history:
	// whether last frame's holds anything (the pass ran, at this size), the frames it has run (GiData::sidesFrame), and
	// every how many frames a tile's are made again (SPEEDO_GI_SIDES_KEEP_FRAME_COUNT; 0: none kept)
	std::array<ScreenImage, 2> myGiSidesHistoryImages;
	std::array<FrameGraph::ImageId, 2> myGiSidesHistory{};
	bool myGiSidesHistoryValid = false;
	uint32_t myGiSidesFrame = 0;
	uint32_t myGiSidesKeepFrameCount = 16;
	uint32_t myGiSidesKeptFrameCount = 0; // this frame's (GiData::sidesKeepFrameCount)
	// what temporal upscaling keeps from frame to frame (see myUpscaleLuma and the rest), whether the last frame's hold a
	// frame at this size, and the frames upscaled (their parity)
	struct UpscaleImages
	{
		std::array<ScreenImage, 2> luma;
		std::array<ScreenImage, 2> accumulation;
		std::array<ScreenImage, 2> lumaHistory;
		std::array<ScreenImage, 2> color;
		ScreenImage newLocks;
	} myUpscaleImages;
	ScreenImage myLensedImage; // the lens pass's, at the output's size (see myLensed)
	bool myUpscaleHistoryValid = false;
	uint32_t myUpscaleFrame = 0;
	Upscaling myUpscaling = Upscaling::kOff; // the frame's (FrameInputs::upscaling)
	std::array<FrameGraph::ImageId, 2> myGiNearHistory{};
	std::array<FrameGraph::ImageId, 2> myGiNearHistoryDistance{};
	FrameGraph::PassId myGiNearTemporalPass;
	FrameGraph::PassId myGiSidesPass;
	// 1 over SPEEDO_GI_NEAR_HISTORY_FRAME_COUNT: the frames a moving view's history holds (64: a point's diffuse light
	// doesn't change as the view turns, and at 16 a frame of the final gather's sparse rays weighed a sixteenth of it
	// wherever the view moved, its light cloudy as it panned)
	float myGiNearBlend = 1.0F / 64.0F;
	float myGiNearStillBlend = 1.0F / 256.0F; // 1 over SPEEDO_GI_NEAR_STILL_FRAME_COUNT (see GiData::nearStillBlend)
	float myGiNearFrameBlend = 1.0F; // this frame's (GiData::nearBlend)
	bool myGiNearTemporalOn = false;
	bool myGiNearHistoryValid = false;
	uint32_t myGiNearFrame = 0;
	// the traced glossy reflections (see traced.slang, ComputeReflectionTemporal): the visibility buffer's shading's rays'
	// samples and the specular's weight of them (transients), filtered along rows and columns, and over frames: the
	// history and its pixels' surfaces, two of each (by the frame's parity, see SHADER_TYPES_TRACED_FRAME_SHIFT); whether last frame's
	// holds anything (the passes ran, at this size), and the frames they have run
	FrameGraph::ImageId myReflectionRaw;
	FrameGraph::ImageId myReflectionWeight;
	FrameGraph::ImageId myReflectionRows;
	FrameGraph::ImageId myReflectionFiltered;
	// the rays the visibility buffer's shading records and the Reflection Trace pass traces (see ComputeReflectionTrace):
	// the glossy one's, and the clearcoat's
	FrameGraph::ImageId myReflectionRay;
	FrameGraph::ImageId myReflectionCoat;
	// the pixels with a ray recorded, which the Reflection Trace pass traces (see gReflectionList), and the passes that empty
	// and fill the list
	FrameGraph::BufferId myReflectionList;
	FrameGraph::PassId myReflectionListClearPass;
	FrameGraph::PassId myReflectionListPass;
	FrameGraph::PassId myReflectionTracePass;
	std::array<FrameGraph::ImageId, 2> myReflectionHistory{};
	std::array<FrameGraph::ImageId, 2> myReflectionSurface{};
	std::array<ScreenImage, 2> myReflectionHistoryImages;
	std::array<ScreenImage, 2> myReflectionSurfaceImages;
	FrameGraph::PassId myReflectionXPass;
	FrameGraph::PassId myReflectionYPass;
	FrameGraph::PassId myReflectionTemporalPass;
	bool myReflectionHistoryValid = false;
	uint32_t myReflectionFrame = 0;
	// emissive surfaces as lights (see EmitterData, emitters.slang): the frame's (gEmitterData[frame], host visible); the
	// reservoirs per traced pixel (gEmitterReservoirs, three parts, see ComputeEmitterShade), made at the frame's size;
	// the traced pixels' light, filtered along rows, and columns, and their surfaces (two, by the frame's parity); the
	// light per pixel over frames, with each pixel's surface (two of each, by the frame's parity); the passes; the
	// candidates a traced pixel resamples (SPEEDO_EMITTER_CANDIDATE_COUNT) and a voxel's samples and their candidates
	// (SPEEDO_EMITTER_VOXEL_SAMPLE_COUNT, SPEEDO_EMITTER_VOXEL_CANDIDATE_COUNT), the reservoirs' reuse
	// (SPEEDO_EMITTER_REUSE=0 without: over frames, capped at a count of SPEEDO_EMITTER_HISTORY_CAP times the candidates,
	// and of SPEEDO_EMITTER_SPATIAL_COUNT traced pixels within spatialRadius of them), the filter's reach in pixels
	// (SPEEDO_EMITTER_FILTER_REACH), the frame's weight over frames (SPEEDO_EMITTER_HISTORY_FRAME_COUNT, its reciprocal),
	// whether they light this frame, whether the last frame's history and reservoirs hold anything (they lit it, at this
	// size), and the frames they have lit
	std::vector<Buffer> myEmitterDataBuffers;
	// the aerial perspective (see AerialPerspectiveData): the frame's, per frame index (gAerialPerspectiveData, host
	// visible), and its volume (gAerialPerspective: the light the air scatters toward the eye, and what it lets through),
	// room for every split view's, written every frame it is on, always in the general layout
	std::vector<Buffer> myAerialPerspectiveDataBuffers;
	// per frame index: the views' lenses (gLensData, see LensData, SHADER_TYPES_SPLIT_VIEW_COUNT) and their ghosts
	// (gLensGhosts, see LensGhost, SHADER_TYPES_LENS_GHOST_COUNT a view), host visible, written every frame (the ghosts
	// where there are flares)
	std::vector<Buffer> myLensDataBuffers;
	std::vector<Buffer> myLensGhostBuffers;
	// the ocean (see OceanData, ocean.slang): the frame's, per frame index (gOceanData, host visible); its cascades' spectra
	// (gOceanSpectrum), kept, made here; the frame's fields transformed along x (gOceanFft) and its
	// images' texels (gOceanImages), transient; the cascades' images, kept (gTextures from SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE
	// in this order: their displacement's, two by the frames' parity, their slopes' and their moments', then the whitecaps' of
	// the cascade the whitecap scale cuts); its passes; what the spectrum was made for (OceanData's cascades and spectrum:
	// none yet), the frame's parity, and whether the other parity's displacement images hold the last frame's
	std::vector<Buffer> myOceanDataBuffers;
	Buffer myOceanSpectrumBuffer;
	FrameGraph::BufferId myOceanSpectrum;
	FrameGraph::BufferId myOceanFft;
	std::array<FrameGraph::BufferId, (SHADER_TYPES_OCEAN_CASCADE_COUNT * SHADER_TYPES_OCEAN_IMAGE_COUNT) + 1> myOceanTexels{};
	std::array<FrameGraph::ImageId, ((SHADER_TYPES_OCEAN_IMAGE_COUNT + 1) * SHADER_TYPES_OCEAN_CASCADE_COUNT) + 1> myOceanImages{};
	FrameGraph::PassId myOceanSpectrumPass;
	FrameGraph::PassId myOceanRowsPass;
	FrameGraph::PassId myOceanColumnsPass;
	FrameGraph::PassId myOceanImagesPass;
	// SPEEDO_OCEAN_DUMP=<path>: the cascades' displacements' texels as the images take them, copied by every frame's Ocean
	// Images pass, written at exit after the last frame's time and waves (see OceanDump), which assettest compares world's
	// sea with (--ocean-dump)
	std::string myOceanDumpPath;
	std::vector<Buffer> myOceanDumpBuffers;
	ocean::OceanDump myOceanDump;
	std::optional<std::array<float, 28>> myOceanSpectrumMade;
	// its foam (see ComputeOceanFoamColumns): each cascade's that breaks into it, its texels, kept (gOceanFoam), and its
	// images (gTextures from SHADER_TYPES_OCEAN_FOAM_TEXTURE), kept; its passes; the last step its texels took (a whole step
	// of the time), whether they hold the steps before it, what made them (the waves' choppiness, the whitecaps' threshold
	// and their scale's wave number, besides the spectrum), how many steps the frame takes, how many cascades break into it
	// and which of them the whitecap scale cuts (ocean::FoamCascadeCount, ocean::WhitecapCut)
	std::array<Buffer, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> myOceanFoamBuffers;
	std::array<FrameGraph::BufferId, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> myOceanFoamTexels{};
	std::array<FrameGraph::ImageId, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> myOceanFoamImages{};
	FrameGraph::PassId myOceanFoamRowsPass;
	FrameGraph::PassId myOceanFoamColumnsPass;
	FrameGraph::PassId myOceanFoamImagesPass;
	uint32_t myOceanFoamStep = 0;
	bool myOceanFoamValid = false;
	std::array<float, 3> myOceanFoamMade{};
	uint32_t myOceanFoamStepCount = 0;
	// (OceanData::foamAge of the frame its foam's cover was last made for)
	float myOceanFoamAge = 0.0F;
	uint32_t myOceanFoamCascadeCount = 0;
	uint32_t myOceanWhitecapCut = SHADER_TYPES_OCEAN_CASCADE_COUNT;
	// its foam's texels' last whitecaps (gOceanBreaks), kept as its texels are; its spray (see ComputeOceanSpray): the frame's
	// bursts, their counts and their draw's arguments (gOceanSpray, gOceanSprayCounts, gOceanSprayDraw), transient; its layer,
	// at the frame's size (gTextures from SHADER_TYPES_OCEAN_SPRAY_TEXTURE: its light and coverage, and what it lets through);
	// the indices of an instance of its bursts' sprites (see SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES), host visible, written
	// here; its passes; whether the frame has it (the sea simulated, its Spray on, and a cascade that breaks), and its draw's
	// record (see SHADER_TYPES_DRAW_FLAG_SPRAY), after the surface's; and the frame's OceanData, uploaded once that is known
	Buffer myOceanBreaksBuffer;
	FrameGraph::BufferId myOceanBreaks;
	FrameGraph::BufferId myOceanSpray;
	FrameGraph::BufferId myOceanSprayCounts;
	FrameGraph::BufferId myOceanSprayDraw;
	std::array<FrameGraph::ImageId, 2> myOceanSprayImages{};
	Buffer myOceanSprayIndices;
	FrameGraph::PassId myOceanSprayPass;
	FrameGraph::PassId myOceanSprayCountPass;
	FrameGraph::PassId myOceanSprayDrawPass;
	bool myOceanSprayOn = false;
	uint32_t myOceanSprayRecord = 0;
	// its Ocean Light volume (see OceanData::light): its grid of the surface's points (gOceanLightGrid), its slices' image
	// blurred and as drawn (SHADER_TYPES_OCEAN_LIGHT_TEXTURE and the next), its blur's buffers (gOceanLightBlur,
	// gOceanLightTexels) and what its passes do this frame (gOceanLightArgs, see ComputeOceanLightTest), transient but the
	// image, which keeps its light's mean over the waves' time from frame to frame (see OceanLightMeansAfter); the indices
	// of its grid's cells' triangles, host visible, written here; its passes; whether the frame has it (the sea simulated,
	// and a directional light over the horizon to hold the beam of: the air's); and its levels as the last frame made them
	// (OceanData::lightLevelsBefore: none where it made none, or the image was made again since)
	FrameGraph::BufferId myOceanLightGrid;
	FrameGraph::ImageId myOceanLightImage;
	FrameGraph::ImageId myOceanLightDrawn;
	FrameGraph::BufferId myOceanLightBlur;
	FrameGraph::BufferId myOceanLightTexels;
	FrameGraph::BufferId myOceanLightArgs;
	Buffer myOceanLightIndices;
	FrameGraph::PassId myOceanLightTestPass;
	FrameGraph::PassId myOceanLightGridPass;
	FrameGraph::PassId myOceanLightDrawPass;
	FrameGraph::PassId myOceanLightBlurXPass;
	FrameGraph::PassId myOceanLightBlurYPass;
	FrameGraph::PassId myOceanLightImagesPass;
	bool myOceanLightOn = false;
	std::array<std::array<float, 4>, size_t{SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT} * SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT> myOceanLightLevelsBefore{};
	// and how many of its sides are made (1: the under side alone; SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT with its mirror,
	// OceanData::lightSideCount; see SetOceanLightSideCount): its images and buffers are theirs alone, its passes run over them
	uint32_t myOceanLightSideCount = 1;
	// and its quality (see SetOceanLightQuality), and the grid size its cells' indices are for (remade by Resize as it changes)
	uint8_t myOceanLightQuality = 0;
	uint32_t myOceanLightIndexGridSize = 0;
	// its path traced reference (see ComputeOceanReference): its image (each pixel's paths' mean and count, kept), its pass,
	// whether it ran last frame, the frames it has accumulated (OceanData::referenceFrameCount), and what they are of: the
	// sea (its frame's data, but what a frame changes of it with the sea as it is) and the scene's lights
	FrameGraph::ImageId myOceanReference;
	FrameGraph::PassId myOceanReferencePass;
	bool myOceanReferenceOn = false;
	uint32_t myOceanReferenceFrameCount = 0;
	OceanData myOceanReferenceSea{};
	std::vector<LightData> myOceanReferenceLights;
	OceanData myOceanData{};
	// its surface's levels the frame draws (see ocean::SetSurface; 0: none), the material it is drawn with, whether the
	// seabed is drawn too (the water's depth set, see SeabedPlaceVertex: its material the next), and their draws' records
	// (the surface's finest level's and rings', SHADER_TYPES_DRAW_FLAG_OCEAN, then the seabed's,
	// SHADER_TYPES_DRAW_FLAG_SEABED), after the draw lists' in gDrawRecords
	uint32_t myOceanLevelCount = 0;
	uint32_t myOceanMaterialSlot = 0;
	bool mySeabedOn = false;
	std::array<uint32_t, 4> myOceanRecords{};
	uint32_t myOceanParity = 0;
	bool myOceanHistory = false;
	struct AerialPerspectiveVolume
	{
		std::unique_ptr<Image> image;
		std::unique_ptr<ImageView> view;
	};
	std::array<AerialPerspectiveVolume, 3> myAerialPerspectiveImages;
	std::array<FrameGraph::ImageId, 3> myAerialPerspective{};
	rhi::Format myAerialPerspectiveLightFormat = rhi::Format::kUndefined; // its light's and its air's (see the constructor)
	// the views the volumes (the aerial perspective's, its history, the fog's near volume and its cells) are made for, and
	// those replaced, kept until the frames in flight are done
	uint32_t myVolumeViewCount = 0;
	std::vector<std::pair<uint64_t, AerialPerspectiveVolume>> myRetiredVolumes;
	void InternalFitVolumes(Pipeline& pipeline, uint32_t viewCount);
	FrameGraph::PassId myAerialPerspectivePass;
	// and its history over frames (gAerialPerspectiveHistory, see AerialPerspectiveData::history): the frame's and the
	// last's, by the frame's parity, valid where the pass ran last frame
	std::array<AerialPerspectiveVolume, 2> myAerialPerspectiveHistoryImages;
	std::array<FrameGraph::ImageId, 2> myAerialPerspectiveHistory{};
	bool myAerialPerspectiveHistoryValid = false;
	// and what its shadows take of the backdrop (gTextures' SHADER_TYPES_BACKDROP_SHADOWS_TEXTURE): a texel per cell, the
	// views' stacked along y, written with it
	AerialPerspectiveVolume myBackdropShadowsImage;
	FrameGraph::ImageId myBackdropShadows{};
	// the fog's near volume (gFogVolume, see AerialPerspectiveData::fogVolume) and its cells over frames (gFogScattering:
	// the frame's and the last's, by the frame's parity, valid where the passes ran last frame), and the views' reaches
	// the last frame's were made to (meters)
	AerialPerspectiveVolume myFogVolumeImage;
	FrameGraph::ImageId myFogVolume{};
	std::array<AerialPerspectiveVolume, 2> myFogScatteringImages;
	std::array<FrameGraph::ImageId, 2> myFogScattering{};
	FrameGraph::PassId myFogCullPass;
	FrameGraph::PassId myFogScatteringPass;
	FrameGraph::PassId myFogIntegratePass;
	bool myFogHistoryValid = false;
	std::array<float, 4> myFogReaches{};
	// its cells across a view and its slices, the frame's (FrameInputs::fogQuality's: the passes' threads; the last
	// frame's cells aren't valid where they were of another size)
	std::array<uint32_t, 3> myFogVolumeSize{SHADER_TYPES_FOG_VOLUME_WIDTH, SHADER_TYPES_FOG_VOLUME_HEIGHT, SHADER_TYPES_FOG_VOLUME_SLICE_COUNT};
	// the clouds' noises (gCloudNoise: their shape's and their detail's) and their weather, made when the clouds are
	// first on and when the heaps' irregularity, which the weather is made with, changes (see ComputeCloudNoise), the
	// frame's rays through them (see ComputeClouds), and their image, the frame's and the last's (see
	// ComputeCloudsResolve), whose history is valid where the passes ran last frame, the graph kept it and the clouds'
	// settings are as they were
	std::array<AerialPerspectiveVolume, 2> myCloudNoiseImages;
	AerialPerspectiveVolume myCloudWeatherImage;
	std::array<FrameGraph::ImageId, 2> myCloudNoise{};
	FrameGraph::ImageId myCloudWeather{};
	// and their volume about the eye (gCloudVolume, see ComputeCloudVolume): whether it was made, and for what (their
	// settings, the texel of its finest level the eye was in, the eye's place it was made about: the clouds' frame's,
	// km, AerialPerspectiveData::cloudVolume; and how far their billows had risen, FrameInputs::cloudRise)
	AerialPerspectiveVolume myCloudVolumeImage;
	FrameGraph::ImageId myCloudVolume{};
	FrameGraph::PassId myCloudVolumePass;
	bool myCloudVolumeMade = false;
	std::array<float, 16> myCloudVolumeSettings{};
	glm::dvec2 myCloudVolumeTexel{0.0};
	glm::dvec2 myCloudVolumeMiddle{0.0};
	double myCloudVolumeRise = 0.0;
	std::array<FrameGraph::ImageId, 2> myCloudRays{};
	std::array<FrameGraph::ImageId, 2> myClouds{};
	FrameGraph::PassId myCloudNoisePass;
	FrameGraph::PassId myCloudsPass;
	FrameGraph::PassId myCloudsResolvePass;
	// SPEEDO_AIR_DUMP=<path>: the gpu's air at world's probes, per frame index (gAirDump, see ComputeAirProbes), made by the
	// Air Probes pass every frame (where the clouds' images are made, or there are no clouds), the last frame's written at
	// exit, which assettest compares world's air with (--air-dump); and that frame's index
	std::string myAirDumpPath;
	std::vector<Buffer> myAirDumpBuffers;
	FrameGraph::PassId myAirProbesPass;
	std::optional<uint32_t> myAirDumpFrameIndex;
	// the clouds' path traced reference (see ComputeCloudReference): its pass, whether it ran last frame, and the frames
	// it has accumulated (AerialPerspectiveData::cloudReferenceFrameCount)
	FrameGraph::PassId myCloudReferencePass;
	bool myCloudReferenceOn = false;
	uint32_t myCloudReferenceFrameCount = 0;
	bool myCloudNoiseMade = false;
	float myCloudNoiseIrregularity = 0.0F; // the shape's the weather was made with
	bool myCloudHistoryValid = false;
	std::array<float, 16> myCloudSettings{}; // the last frame's (AerialPerspectiveData's clouds, cloudShape, cloudDetail, cloudQuality)
	// the clouds' shadow's maps, a level each (see ComputeCloudShadow), whether they were made last frame (whole), whether
	// all of their texels are made this frame, and the light's direction and the eye's place (km) they were last made for
	std::array<AerialPerspectiveVolume, SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT> myCloudShadowImages;
	std::array<FrameGraph::ImageId, SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT> myCloudShadow{};
	FrameGraph::PassId myCloudShadowPass;
	bool myCloudShadowWhole = false;
	bool myCloudShadowAll = false;
	glm::vec3 myCloudShadowLight{0.0F, 1.0F, 0.0F};
	glm::dvec2 myCloudShadowEye{0.0}; // the first view's eye in the clouds' frame the frame before (km across the ground)
	uint32_t myCloudShadowBand = 0; // the texels either side of a level's seam made this frame (ComputeCloudShadowSeam)
	// each level's turns (see Record's clouds): how many it took (its next's number, CloudShadowTurn), how far what it
	// holds changed since its last (its texels), and how many it owes since the last change (a round's: every texel made
	// for the clouds and the light as they are); the frame they were last counted in (AerialPerspectiveData::frame), the
	// levels whose turn is made this frame (AerialPerspectiveData::cloudShadowTurns) and how many, and the light's way
	// through the layer the frame before (CloudShadowDirection's xz over its y) and the billows' rise (km)
	std::array<uint32_t, SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT> myCloudShadowTurnNumbers{};
	std::array<double, SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT> myCloudShadowChanges{};
	std::array<uint32_t, SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT> myCloudShadowOwed{};
	uint32_t myCloudShadowTurnFrame = 0;
	std::array<uint32_t, 4> myCloudShadowTurnLevels{};
	uint32_t myCloudShadowTurnCount = 0;
	glm::dvec2 myCloudShadowSlant{0.0};
	double myCloudShadowRise = 0.0;
	// how fast the shadow changes near the eye: the mean change a frame of what the layer lets through of the air's light
	// over the ground about the eye, as the kernel counted it a few frames ago (see ComputeCloudShadow's count,
	// SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW); 0 without the shadow
	float myCloudShadowRate = 0.0F;
	// where the wind had taken the clouds the frame before (FrameInputs::cloudDrift; none after a restart), and how far it
	// takes them a frame (km)
	std::optional<glm::dvec3> myCloudDriftLast;
	float myCloudSpeed = 0.0F; // (a running mean of the frames': their usual pace)
	bool myCloudFollow = false; // whether what keeps the clouds over frames follows their drift (cloudMotion's w)
	// the clouds in the environment (see ComputeCloudEnvironment): their map of the sky with its mips, its first level's
	// view for the kernel that makes it, what they and the fog change of the environment's irradiance (a row the clouds'
	// then the fog's levels': ComputeCloudIrradiance, ComputeFogIrradiance), whether the map was made last frame, and the
	// blocks a texel of which is made this frame
	FrameGraph::ImageId myCloudEnvironment{};
	std::unique_ptr<ImageView> myCloudEnvironmentLevelView;
	AerialPerspectiveVolume myIrradianceChangesImage;
	FrameGraph::ImageId myIrradianceChanges{};
	FrameGraph::PassId myCloudEnvironmentPass;
	FrameGraph::PassId myCloudEnvironmentMipsPass;
	FrameGraph::PassId myCloudIrradiancePass;
	FrameGraph::PassId myFogIrradiancePass;
	bool myFogIrradianceMade = false; // (whether it ran last frame)
	bool myCloudEnvironmentMade = false;
	// what the map's texels were last made from (the frame's AerialPerspectiveData without its frame numbers, the first
	// view's eye, the environment's intensity and version), the frames in a row whose turns' texels were made from the
	// same (as many as a round of turns once every texel is), and the last of them: the map rests then (see Record's
	// clouds)
	AerialPerspectiveData myCloudEnvironmentData{};
	glm::vec3 myCloudEnvironmentEye{0.0F};
	float myCloudEnvironmentIntensity = 0.0F;
	uint32_t myCloudEnvironmentVersion = 0;
	uint32_t myCloudEnvironmentSameFrameCount = 0;
	uint32_t myCloudEnvironmentTurnFrame = 0;
	uint32_t myCloudEnvironmentSide = 1; // the texels each way of the blocks a texel of which is made this frame
	// the sky's view of itself from each split view's eye (gTextures' SHADER_TYPES_SKY_EYE_VIEW_TEXTURE, see
	// ComputeSkyEyeView): the views' tables stacked along y, each made again when its eye's altitude, the sun or the air
	// changed, by what each was made for (the altitude, km, -1 never; the sun; the aerosols)
	AerialPerspectiveVolume mySkyEyeViewImage;
	FrameGraph::ImageId mySkyEyeView{};
	FrameGraph::PassId mySkyEyeViewPass;
	std::array<float, SHADER_TYPES_SPLIT_VIEW_COUNT> mySkyEyeViewAltitudes{-1.0F, -1.0F, -1.0F, -1.0F};
	glm::vec3 mySkyEyeViewSun{0.0F};
	float mySkyEyeViewAerosols = -1.0F;
	// the water's environment at the diffuse light's tables' depths (gTextures' SHADER_TYPES_OCEAN_ENVIRONMENT_TEXTURE, see
	// ComputeOceanEnvironment), made each frame the scene stands on the sea, which what meets nothing under it looks up
	AerialPerspectiveVolume myOceanEnvironmentImage;
	FrameGraph::ImageId myOceanEnvironment{};
	FrameGraph::PassId myOceanEnvironmentPass;
	Buffer myEmitterReservoirBuffer;
	FrameGraph::BufferId myEmitterReservoirs;
	FrameGraph::ImageId myEmitterRaw;
	FrameGraph::ImageId myEmitterRows;
	FrameGraph::ImageId myEmitterFiltered;
	std::array<ScreenImage, 2> myEmitterHistoryImages;
	std::array<ScreenImage, 2> myEmitterSurfaceImages;
	std::array<ScreenImage, 2> myEmitterPixelSurfaceImages;
	std::array<ScreenImage, 2> myEmitterSpecularImages;
	std::array<FrameGraph::ImageId, 2> myEmitterSpecular{};
	std::array<FrameGraph::ImageId, 2> myEmitterHistory{};
	std::array<FrameGraph::ImageId, 2> myEmitterSurfaces{};
	std::array<FrameGraph::ImageId, 2> myEmitterPixelSurfaces{};
	FrameGraph::PassId myEmitterSamplePass;
	FrameGraph::PassId myEmitterShadePass;
	FrameGraph::PassId myEmitterNewPass;
	FrameGraph::PassId myEmitterXPass;
	FrameGraph::PassId myEmitterYPass;
	FrameGraph::PassId myEmitterTemporalPass;
	// the emitters' caustics (see ComputeEmitterCaustics): their photons traced each frame there is solid glass to trace
	// them through, and how many a frame (SPEEDO_EMITTER_CAUSTIC_PHOTON_COUNT, see EmitterData::causticPhotonCount)
	FrameGraph::PassId myEmitterCausticsPass;
	// the cells of the world they land in (gEmitterCausticCells, kept from frame to frame: as many as
	// myEmitterCausticCellCount, by the frame's size), emptied where they hold nothing of this model's yet (made at a
	// resize, the caustics just begun, another model: with the unit their sums are in from then on,
	// EmitterData::causticUnit), a share of them looked after each frame (see ComputeEmitterCausticCells), and their light
	// at every pixel (the Emitter Caustic Light pass, SHADER_TYPES_EMITTER_CAUSTIC_TEXTURE)
	Buffer myEmitterCausticCellBuffer;
	FrameGraph::BufferId myEmitterCausticCells;
	FrameGraph::PassId myEmitterCausticCellsClearPass;
	FrameGraph::PassId myEmitterCausticCellsPass;
	FrameGraph::ImageId myEmitterCausticLight;
	FrameGraph::PassId myEmitterCausticLightPass;
	bool myEmitterCausticCellsValid = false;
	const Model* myEmitterCausticCellsModel = nullptr;
	uint32_t myEmitterCausticCellCount = 1;
	float myEmitterCausticUnit = 1.0F;
	// the frames a cell's light is the mean of at most while the model is still (SPEEDO_EMITTER_CAUSTIC_FRAME_COUNT)
	uint32_t myEmitterCausticFrameCount = 4096;
	uint32_t myEmitterCausticPhotonCount = 1U << 18;
	uint32_t myEmitterCausticsThisFrame = 0; // the photons the frame traces
	uint32_t myEmitterCandidateCount = 8;
	uint32_t myEmitterVoxelSampleCount = 4;
	uint32_t myEmitterVoxelCandidateCount = 8;
	bool myEmitterReuse = false; // SPEEDO_EMITTER_REUSE=1, see ComputeEmitterSample
	float myEmitterHistoryCap = 20.0F;
	uint32_t myEmitterSpatialCount = 0;
	float myEmitterSpatialRadius = 8.0F;
	uint32_t myEmitterFilterReach = 16;
	// the traced pixels: every stride-th each way, each a texel of the emitters' images (SetEmitterStride; what
	// SPEEDO_EMITTER_STRIDE asked for, 0 for nothing: see EmitterStrideOf); and how
	// many frames a point found visible stays so under a still camera (SPEEDO_EMITTER_VISIBILITY_FRAME_COUNT, see
	// EmitterData::visibilityFrameCount; a quarter of it where something moves)
	uint32_t myEmitterStride = 4;
	uint32_t myEmitterStrideAsked = 0;
	uint32_t myEmitterVisibilityFrameCount = 8;
	// the samples a newly seen traced pixel's light is the mean of, and the candidates each resamples
	// (SPEEDO_EMITTER_NEW_SAMPLE_COUNT, SPEEDO_EMITTER_NEW_CANDIDATE_COUNT, see EmitterData::newSampleCount)
	uint32_t myEmitterNewSampleCount = 16;
	uint32_t myEmitterNewCandidateCount = 8;
	// the light below which a shadow ray is traced by chance (SPEEDO_EMITTER_ROULETTE, see EmitterData::roulette)
	float myEmitterRoulette = 0.02F;
	float myEmitterBlend = 1.0F / 32.0F; // 1 over SPEEDO_EMITTER_HISTORY_FRAME_COUNT
	float myEmitterStillBlend = 1.0F / 256.0F; // 1 over SPEEDO_EMITTER_STILL_FRAME_COUNT (see EmitterData::stillBlend)
	bool myEmittersOn = false;
	bool myEmitterHistoryValid = false;
	uint32_t myEmitterFrame = 0;
	uint32_t myEmitterReferenceFrameCount = 0; // the frames the reference (SHADER_TYPES_DEBUG_VIEW_EMITTERS_REFERENCE) has accumulated
	// whether the static voxels' kept light (see ComputeGiLightStatic) has the emitters' in it: it is made again when
	// that changes
	bool myGiEmittersLit = false;
	FrameGraph::PassId myGiRestorePass;
	FrameGraph::PassId myGiVoxelizeMovingPass;
	std::array<Buffer, 2> myGiVoxelBuffers; // the voxels' halves: GiVoxelSurface, GiVoxelEmission
	Buffer myGiRadianceBuffer; // the voxels' radiance: the frame's, the static voxels' direct, its kept part (GiData::voxelFirst)
	Buffer myGiDirectBuffer;
	Buffer myGiKeptBuffer;
	Buffer myGiAheadBuffer; // a word a voxel: its surface cache entry's fast mean's lead and where its rays start (gGiAhead)
	Buffer myGiRayBuffer;
	Buffer myGiIrradianceBuffer;
	Buffer myGiProbeDepthBuffer;
	FrameGraph::BufferId myGiProbeDepth;
	// each voxel's resolved probes (gGiVolumes, see ComputeGiResolve): the clips stacked along z, made again with the
	// clipmap's sizes (the replaced ones kept as the buffers are)
	struct GiVolume
	{
		std::unique_ptr<Image> image;
		std::unique_ptr<ImageView> view;
	};
	std::array<GiVolume, SHADER_TYPES_GI_VOLUME_COUNT> myGiVolumeImages;
	std::array<FrameGraph::ImageId, SHADER_TYPES_GI_VOLUME_COUNT> myGiVolumes{};
	std::vector<std::pair<uint64_t, GiVolume>> myRetiredGiVolumes;
	void InternalReplaceGiVolumes(Pipeline& pipeline, const glm::uvec3& extent);
	std::vector<Buffer> myGiDataBuffers;
	GrowingBuffers myGiJobs;
	GrowingBuffers myGiLightCells;
	GrowingBuffers myGiLightIndices;
	std::array<FrameGraph::BufferId, 2> myGiVoxels{};
	FrameGraph::BufferId myGiRadiance;
	FrameGraph::BufferId myGiDirect;
	FrameGraph::BufferId myGiKept;
	FrameGraph::BufferId myGiAhead;
	FrameGraph::BufferId myGiRays;
	FrameGraph::BufferId myGiIrradiance;
	FrameGraph::PassId myGiClearPass;
	FrameGraph::PassId myGiShiftPass;
	FrameGraph::PassId myGiVoxelizePass;
	FrameGraph::PassId myGiPass;
	FrameGraph::PassId myGiSeenPass;
	// the buffers replaced by bigger ones, with the Record that replaced them
	std::vector<std::pair<uint64_t, Buffer>> myRetiredBuffers;
	// per frame index, the indirect draws' commands (see RecordDrawList), and the one the frame recording takes from
	std::vector<DrawStream> myDrawStreams;
	DrawStream* myDrawStream = nullptr;
	uint32_t myUiBlurThreadsX = 0;
	uint32_t myUiBlurThreadsY = 0;
	DrawList myShadowDrawList;
	// the transmissive phase's transmissive draws, for the Shadow Transmittance pass (FragmentShadowTransmittance)
	DrawList myShadowTransmittanceList;
	// whether the frame traces the caustics (SHADER_TYPES_SHADOWS_CAUSTICS), and the shadow views it traces them in: those
	// drawn again whose frustum a transmissive draw is in
	bool myCausticsThisFrame = false;
	std::vector<uint32_t> myCausticViews;

	// what Record's passes (and the output's) read of the frame they record
	RecordingFrame myFrame;
	// what each of the graph's recorders has bound of the frame's pipeline (see rhi::Pipeline::Binding): a pass's callback
	// binds and draws through its recorder's (FrameGraph::PassContext::recorder), so that passes record side by side
	std::vector<PipelineBinding> myBindings;
	[[nodiscard]] PipelineBinding& InternalBinding(const FrameGraph::PassContext& context) noexcept { return myBindings[context.recorder]; }
	uint32_t myOitNodeCapacity = 0;

	// the passes' gpu timings, for the ui (see GetPassTimings), and with SPEEDO_GPU_TIMINGS=1 every frame's, whose medians
	// the destructor prints
	core::ConcurrentAccess<std::vector<std::pair<std::string, double>>> myPassTimings;
	struct SmoothedTiming
	{
		std::string name;
		double milliseconds = 0.0; // an exponential moving average of the frames that timed the pass
		uint64_t lastRecord = 0; // the Record that last timed it
	};
	std::vector<SmoothedTiming> mySmoothedTimings; // in the order the passes were first timed
	uint64_t myRecordCount = 0; // of the frames that timed passes (see GetPassTimings)
	uint64_t myFrameCount = 0; // Records, every one
	// the frame whose picture the composite holds, made by the Composite pass outside a debug view (0: none), and the one
	// it held as this frame's passes before that pass read it (see SHADER_TYPES_GI_NEAR_GATHER_SCREEN)
	uint64_t myCompositeMadeFrame = 0;
	uint64_t myCompositeReadFrame = 0;
	uint64_t mySequenceStart = 0; // myFrameCount at the last RestartSequences, which the frames' sequences count from
	uint32_t myStaleStatisticsCount = 0; // the frame indices' statistics left to skip after RestartSequences (see Record)
	core::ConcurrentAccess<LightCapture> myLightCapture;
	bool myCollectTimings = false;
	std::vector<std::pair<std::string, std::vector<double>>> myCollectedTimings;
	std::vector<std::string> myComputeQueuePasses; // the collected passes the compute queue's profiler timed
	// whether the frame's compute queue passes may run on it while the BVHs' traversals are in use (FrameInputs::
	// hardwareRayQueries false): DeviceLimits::asyncLargeLocalMemory
	bool myAsyncLargeLocalMemory = true;

	// the frame's draw lists, per phase
	bool myTwoPhases = false;
	std::array<DrawList, 2> myDrawLists;
	// the main list's opaque draws as the pre-pass draws them (MainFragmentShader::kPrepass; the blended ones left as they
	// are, for InternalDrawViews to skip): its items, runs and records, so the main list's culled commands draw it
	DrawList myPrepassList;
	// and the transmissive phase's transmissive draws as its pre-pass draws them (MainFragmentShader::kShadow: depth alone),
	// likewise
	DrawList myTransmissivePrepassList;
	DrawList myScatterBackDrawList;
	DrawList myScatterDrawList;
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
