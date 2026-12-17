#pragma once

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays)

#ifdef __cplusplus
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	include <cstdint>
#	include <climits>
#endif
extern "C"
{
#else
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	include <stdint.h>
#	include <limits.h>
#endif
#endif

// the scalars are FLOAT1, UINT1 and INT1, not FLOAT, UINT and INT: windows.h writes its typedefs of those names as
// `UINT (CALLBACK *YIELDPROC)(...)`, which a function like macro of the same name rewrites
//
// a struct a buffer holds pads explicitly where std430 would (a field after a FLOAT3 or a smaller one before a 16 byte
// aligned one, and the tail up to the struct's alignment), with padding fields: slang lays out every buffer of Metal's
// packed (each value at its scalar's alignment, a struct's size not rounded up), Vulkan's std430, and the C++ side as
// std430 by its alignas, so the backends read the same bytes only where the two agree. the shader compiler checks every
// buffer of every layout it compiles (gfx/shadercompiler.cpp, CheckPackedLayout)
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	define FLOAT4X4(name) float name[4][4]
#	define FLOAT4_ARRAY(name, count) float name[count][4]
#	define FLOAT4(name) float name[4]
#	define FLOAT3(name) float name[3]
#	define FLOAT2(name) float name[2]
#	define FLOAT1(name) float name
#	define UINT1(name) uint32_t name
#	define UINT2(name) uint32_t name[2]
#	define UINT3(name) uint32_t name[3]
#	define UINT4(name) uint32_t name[4]
#	define INT1(name) int32_t name
#	define INT2(name) int32_t name[2]
#	define INT3(name) int32_t name[3]
#	define INT4(name) int32_t name[4]
#else
#	define alignas(x)
#	define FLT_MAX 3.402823466e+38
#	define FLT_MIN 1.175494351e-38
#	define DBL_MAX 1.7976931348623158e+308
#	define DBL_MIN 2.2250738585072014e-308
#	define FLOAT4X4(name) float4x4 name
#	define FLOAT4_ARRAY(name, count) float4 name[count]
#	define FLOAT4(name) float4 name
#	define FLOAT3(name) float3 name
#	define FLOAT2(name) float2 name
#	define FLOAT1(name) float name
#	define UINT1(name) uint name
#	define UINT2(name) uint2 name
#	define UINT3(name) uint3 name
#	define UINT4(name) uint4 name
#	define INT1(name) int name
#	define INT2(name) int2 name
#	define INT3(name) int3 name
#	define INT4(name) int4 name
#endif

#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL 0
#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS 1
#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES 2
#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES 3
#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS 4
#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW 5
#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL 6
#define SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES 7

#define SHADER_TYPES_GLOBAL_TEXTURE_INDEX_BITS 10u
#define SHADER_TYPES_GLOBAL_TEXTURE_COUNT (1u << SHADER_TYPES_GLOBAL_TEXTURE_INDEX_BITS)
#define SHADER_TYPES_GLOBAL_RW_TEXTURE_INDEX_BITS 7u
#define SHADER_TYPES_GLOBAL_RW_TEXTURE_COUNT (1u << SHADER_TYPES_GLOBAL_RW_TEXTURE_INDEX_BITS)
#define SHADER_TYPES_GLOBAL_SAMPLER_INDEX_BITS 6u
#define SHADER_TYPES_GLOBAL_SAMPLER_COUNT (1u << SHADER_TYPES_GLOBAL_SAMPLER_INDEX_BITS)
// the frames' slots: every per frame buffer and descriptor slot is kept by a frame's slot (PushConstants::frameIndex),
// which the frames take in turn. a frame reads its own and the one before it (where what moves was a frame ago), so one
// fewer frames are in flight (see WindowedApplication::Draw)
#define SHADER_TYPES_FRAME_INDEX_BITS 2u
#define SHADER_TYPES_FRAME_COUNT (1u << SHADER_TYPES_FRAME_INDEX_BITS)
// gRWTextures slots 0 to this - 1: the output's images (a window's swapchain images), by PushConstants::outputIndex. a
// window's swapchain is asked for at most this many (RHIInitializationData::maxSwapchainImageCount)
#define SHADER_TYPES_OUTPUT_IMAGE_COUNT 8u
// the levels of the clouds' shadow's map about the eye (see SHADER_TYPES_CLOUD_SHADOW_TEXTURE), each a slot
#define SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT 4u
// the ocean's waves (see ocean.h, ocean.slang, OceanData; docs/ocean-plan.md): SHADER_TYPES_OCEAN_CASCADE_COUNT cascades,
// square patches of the sea SHADER_TYPES_OCEAN_SIZE texels each way, each holding the waves of a band of wave numbers, made
// each frame by inverse FFTs of SHADER_TYPES_OCEAN_FIELD_COUNT complex fields (pairs of the real ones the surface is made of,
// see OceanEvolve) and resolved into SHADER_TYPES_OCEAN_IMAGE_COUNT images a cascade (its displacement and its divergence
// squared, its slopes, and its slopes' moments: see ComputeOceanColumns); and of the cascade whose band the whitecap scale cuts
// (see OceanData::whitecapWaveNumber, OceanWhitecapCut), its whitecaps' SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT more (its
// derivatives' fields of the waves longer than the scale) transformed past the cascades', resolved into an image
#define SHADER_TYPES_OCEAN_CASCADE_COUNT 4u
#define SHADER_TYPES_OCEAN_SIZE 256u
#define SHADER_TYPES_OCEAN_FIELD_COUNT 4u
#define SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT 2u
#define SHADER_TYPES_OCEAN_IMAGE_COUNT 3u
// the period the sea repeats over (s), 2^16: its waves' frequencies are whole multiples of its own, so that their phases
// stay exact however long the sea runs (see OceanPhase); its time is given in SHADER_TYPES_OCEAN_TIME_STEPS steps of the
// period, 2^20 (OceanData::timeSteps), and what is left of one
#define SHADER_TYPES_OCEAN_PERIOD 65536.0
#define SHADER_TYPES_OCEAN_TIME_STEPS 1048576u
// the whitecaps' foam (see ComputeOceanFoamColumns, OceanData::foamFirstStep): the waves longer than the whitecap scale break
// into it (OceanData::whitecapWaveNumber: the shorter's whitecaps are small and short, and scattered over the sea with no
// longer waves' crests gathering them, as a sea's do, they read as specks), of at most the first
// SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT cascades (the finest's, under a couple of meters, break without the air that whitens
// it), those that hold any (see OceanBreaks), and each texel of theirs keeps how many steps of the time (1/16 s each, the
// time's own) it has been since its surface was a whitecap, up to SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS (16 s: none left; see
// gOceanBreaks); a frame
// takes at most SHADER_TYPES_OCEAN_FOAM_STEP_COUNT steps, which catches up with a time that jumped over a few frames
#define SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT 3u
#define SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS 256u
#define SHADER_TYPES_OCEAN_FOAM_STEP_COUNT 8u
// the wavelengths the water's optics are given at (see OceanData::waterOptics): every 25 nm from 400 nm, as its types' spectra
// are (ocean::kWaterSampleCount)
#define SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT 13u
// the spray (see ComputeOceanSpray, docs/ocean-plan.md): drops thrown up where whitecaps break, particles in slots of grids
// about the first view's eye, SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT levels of SHADER_TYPES_OCEAN_SPRAY_CELLS cells each way,
// each twice as coarse as the one inside it, a slot a cell, its burst begun as a whitecap's front passes it and living
// SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS steps of the time (3 s); a whitecap that stops for at most
// SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS steps goes on as the same (see gOceanBreaks). ComputeOceanSpray gathers each group's live
// bursts (of SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE slots) at the start of its slots, and ComputeOceanSprayCount the groups'
// counts into where each group's bursts start among the drawn and the draw's instance count (a burst
// SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES sprites, wisps of mist and droplets, an instance
// SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES of them, six indices a sprite, see OceanSprayVertex: so that a vertex shader's
// wave holds many sprites' corners)
#define SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT 5u
#define SHADER_TYPES_OCEAN_SPRAY_CELLS 256u
#define SHADER_TYPES_OCEAN_SPRAY_SLOT_COUNT (SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT * SHADER_TYPES_OCEAN_SPRAY_CELLS * SHADER_TYPES_OCEAN_SPRAY_CELLS)
#define SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE 256u
#define SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT (SHADER_TYPES_OCEAN_SPRAY_SLOT_COUNT / SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE)
#define SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS 48u
#define SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS 4u
#define SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES 64u
#define SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES 128u
// gOceanSprayCounts: each group's live bursts, then where each group's start among the drawn; gOceanSprayDraw the draw's
// indexed indirect arguments (its index count, its instance count, its first index, its vertex offset, its first instance)
#define SHADER_TYPES_OCEAN_SPRAY_STARTS SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT
#define SHADER_TYPES_OCEAN_SPRAY_COUNT_SIZE (2u * SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT)
#define SHADER_TYPES_OCEAN_SPRAY_DRAW_SIZE 5u
// the Ocean Light volume (see OceanData::light, docs/notes/ocean.md): the direct beam under the surface as a share of its
// mean: the waves' focusing, and what the scene lets through. SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT levels about the eye,
// each four times as far across as the one inside it (see ocean::kLightWidth), each of SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT
// horizontal slices of SHADER_TYPES_OCEAN_LIGHT_SIZE texels each way, side by side in its image,
// SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT a row, a level's rows under the finer one's; drawn from a grid of the surface's points
// a level at its texels' spacing (see ComputeOceanLightGrid, OceanLightVertex), SHADER_TYPES_OCEAN_LIGHT_MARGIN of them past
// a slice's edges on each side (for the beams that land inside it from outside)
#define SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT 2u
#define SHADER_TYPES_OCEAN_LIGHT_SIZE 256u
#define SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT 16u
#define SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT 4u
#define SHADER_TYPES_OCEAN_LIGHT_MARGIN 16u
#define SHADER_TYPES_OCEAN_LIGHT_GRID_SIZE (SHADER_TYPES_OCEAN_LIGHT_SIZE + 2u * SHADER_TYPES_OCEAN_LIGHT_MARGIN)
// its image's size (texels: its slices' tiles side by side, its levels' under each other)
#define SHADER_TYPES_OCEAN_LIGHT_IMAGE_WIDTH (SHADER_TYPES_OCEAN_LIGHT_SIZE * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT)
#define SHADER_TYPES_OCEAN_LIGHT_LEVEL_HEIGHT (SHADER_TYPES_OCEAN_LIGHT_SIZE * (SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT / SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT))
#define SHADER_TYPES_OCEAN_LIGHT_IMAGE_HEIGHT (SHADER_TYPES_OCEAN_LIGHT_LEVEL_HEIGHT * SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT)
// the ocean's surface (docs/ocean-plan.md, step 2; see OceanPlaceVertex): a clipmap about each view's eye, levels of quads
// SHADER_TYPES_OCEAN_GRID_SIZE each way, each level twice as coarse as the one inside it, whose middle it leaves out; its two
// draws' vertex counts: the finest level whole, and each coarser level's ring (three quarters of its quads)
#define SHADER_TYPES_OCEAN_GRID_SIZE 128u
#define SHADER_TYPES_OCEAN_CENTER_VERTEX_COUNT (6u * SHADER_TYPES_OCEAN_GRID_SIZE * SHADER_TYPES_OCEAN_GRID_SIZE)
#define SHADER_TYPES_OCEAN_RING_VERTEX_COUNT (6u * SHADER_TYPES_OCEAN_GRID_SIZE * SHADER_TYPES_OCEAN_GRID_SIZE * 3u / 4u)
// the gTextures and gRWTextures slots: each list's constants an enum's, each the slot after the one before it, the counter
// both languages keep, so that no two constants are one slot and the models' textures, from SHADER_TYPES_FIXED_TEXTURE_
// COUNT, come after them all (as #defines, a slot's number was its writer's to keep apart from the others'). a constant
// that takes more slots than one (a pair kept from frame to frame, by the frame's parity, or a chain of levels) is
// SHADER_TYPES_SLOTS(name, count), its count of them from name up. Slang's enums are scoped unless told otherwise
// ([UnscopedEnum]): a constant is a name of its own, as a #define's was. a new slot is a constant added before the count
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	define SHADER_TYPES_SLOT_ENUM(name) enum name : uint32_t // NOLINT(performance-enum-size)
#else
#	define SHADER_TYPES_SLOT_ENUM(name) [UnscopedEnum] enum name : uint
#endif
#define SHADER_TYPES_SLOTS(name, count) name, name##_LAST = name + (count) - 1u // NOLINT(bugprone-macro-parentheses)

// the gTextures slots of the renderer's images and the scene's, in the order they were added
SHADER_TYPES_SLOT_ENUM(ShaderTypesTexture) // NOLINT(readability-enum-initial-value)
{
	// the main pass's color, which ComputeMain reads
	SHADER_TYPES_RENDER_TARGET_TEXTURE,
	// temporal upscaling (FSR 3.1's, see upscale.slang, PushConstants::upscale): the frame's composite at the render size
	// (linear, before exposure: ComputeMain's output there; a: the reactive mask, the blended layers' coverage and where
	// transmissive surfaces move, see TransmissiveMotionReactivity), and the accumulated color at the output's size (two,
	// the frame's by its parity: rgb the light, before exposure; a: the lock)
	SHADER_TYPES_COMPOSITE_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_COLOR_TEXTURE, 2u),
	// the main pass's depth (the depth pyramid's source)
	SHADER_TYPES_MAIN_DEPTH_TEXTURE,
	// KHR_materials_volume_scatter: the depth of the scattering materials' nearest back faces, from the Scatter Back pass,
	// which the Scatter pass measures their thickness by; the scattering light of their front surfaces (rgb; a: the
	// material index plus 1, 0 where there is none), and their depth, from the Scatter pass, which the Scatter Blur pass
	// blurs (see SubsurfaceScattering), into the noisy light (the Scatter Blur pass, ComputeScatter), which the Scatter
	// Denoise pass (ComputeScatterDenoise) filters into the light the main pass adds: each written as a storage image in
	// gRWTextures. the multiscatter color per pixel of the Scatter pass (its second color attachment): the albedo the
	// blur's profile is scaled by
	SHADER_TYPES_SCATTER_ALBEDO_TEXTURE,
	SHADER_TYPES_SCATTER_NOISY_TEXTURE,
	SHADER_TYPES_SCATTER_LIGHT_TEXTURE,
	SHADER_TYPES_SCATTER_BACK_DEPTH_TEXTURE,
	SHADER_TYPES_SCATTER_TEXTURE,
	SHADER_TYPES_SCATTER_DEPTH_TEXTURE,
	// the shadow atlas (see ShadowData)
	SHADER_TYPES_SHADOW_ATLAS_TEXTURE,
	// the environment's prefiltered panorama (see EnvironmentData)
	SHADER_TYPES_ENVIRONMENT_TEXTURE,
	// the opaque scene, with mips, which transmissive materials refract (see the main pass's phases), compressed by each
	// texel's brightness (see TransmissionCompress); the Transmission pass writes its level 0 (ComputeTransmissionCopy,
	// SHADER_TYPES_TRANSMISSION_RW_TEXTURE) before the mips are made
	SHADER_TYPES_TRANSMISSION_TEXTURE,
	// the environment's panorama prefiltered for sheen (see EnvironmentData)
	SHADER_TYPES_ENVIRONMENT_SHEEN_TEXTURE,
	// the default material's texture: material 0, for models (or parts of them) without one, samples it, and opening an
	// image replaces it
	SHADER_TYPES_MATERIAL_TEXTURE,
	// the ui's frosted panels (the menu bar, menus and popups, as macOS's: see UiBlurRect and the UI Blur passes): the
	// output under them and the blur's reach around them, which ComputeMain writes, blurred along x (ComputeUiBlurX), then
	// along y into the output (ComputeUiBlurY), a gaussian of SHADER_TYPES_UI_BLUR_RADIUS
	SHADER_TYPES_UI_BLUR_SOURCE_TEXTURE,
	SHADER_TYPES_UI_BLUR_ROWS_TEXTURE,
	// the traced shadows (see ShadowTraceData): the pre-pass's geometry normals (see PrepassOutput); each traced light's
	// visibility at each pixel, a ray toward a point of the light (Shadow Trace, ComputeShadowTrace), and where it met
	// something, how far from the pixel (for the penumbra's width); the visibility filtered along rows, and then columns
	// (Shadow Denoise, ComputeShadowDenoiseX and Y): what the main pass's opaque fragments take (ShadowFactor). a channel
	// a traced light (by its slot, see ShadowTraceData::lights), each written as a storage image in gRWTextures
	SHADER_TYPES_PREPASS_NORMAL_TEXTURE,
	SHADER_TYPES_SHADOW_RAW_TEXTURE,
	SHADER_TYPES_SHADOW_BLOCKER_TEXTURE,
	SHADER_TYPES_SHADOW_ROWS_TEXTURE,
	SHADER_TYPES_SHADOW_MASK_TEXTURE,
	// the indirect lighting's near field (see ginear.slang): per traced pixel of the pre-pass's depth (every
	// GiData::nearStride-th each way: the others hold nothing), what its ray from the surface met within a few voxels (rgb:
	// its radiance; a: 1 if it met nothing, 0 if it did, -1 where there is nothing to know) (GI Near, ComputeGiNear), that
	// filtered along rows, and then columns (GI Near X and Y): the light the surface gathers (rgb) and the share of its
	// rays that met nothing near (a), each written as a storage image in gRWTextures
	SHADER_TYPES_GI_NEAR_RAW_TEXTURE,
	SHADER_TYPES_GI_NEAR_ROWS_TEXTURE,
	SHADER_TYPES_GI_NEAR_TEXTURE,
	// the final gather's light from past the near field's reach (GiData::nearReach voxels, where
	// SHADER_TYPES_GI_NEAR_GATHER_FAR_APART), which its filter takes wider than the rest (see GiNearFilter), at the same
	// traced pixels: a ray's radiance where it went past the reach or met nothing (rgb) and whether it did, what it met
	// known (a: 1, else 0, -1 where there is nothing to know) (GI Near), that filtered along rows over the wider reach, and
	// the share of such rays filtered along rows as the rest is (R16F) (GI Near X), which GI Near Y takes along columns into
	// SHADER_TYPES_GI_NEAR_TEXTURE
	SHADER_TYPES_GI_NEAR_FAR_RAW_TEXTURE,
	SHADER_TYPES_GI_NEAR_FAR_ROWS_TEXTURE,
	SHADER_TYPES_GI_NEAR_FAR_SHARE_ROWS_TEXTURE,
	// the final gather's filter's guide (SHADER_TYPES_GI_NEAR_GATHER_GUIDED, see GiNearFilter): the luminance of a frame's
	// rays' light filtered without one, over the share of them known (R16F, -1 where none), at that frame's traced pixels
	// (GI Near Y), kept for the frame after; the last frame's where each of the frame's traced pixels' surfaces was then
	// (RG16F, GI Near: GiNearGuideLast, g 0 where it was out of view, else 1 and the frames the history held of it, by which
	// the filter reaches whether it keeps a guide or not), which GI Near X and Y weigh their taps by; and the rows of the filter without (GI
	// Near X): the luminances of what SHADER_TYPES_GI_NEAR_ROWS_TEXTURE and SHADER_TYPES_GI_NEAR_FAR_ROWS_TEXTURE hold (r
	// and b) with their a (g and a), and the far share (R16F)
	SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE,
	SHADER_TYPES_GI_NEAR_GUIDE_LAST_TEXTURE,
	SHADER_TYPES_GI_NEAR_GUIDE_ROWS_TEXTURE,
	SHADER_TYPES_GI_NEAR_GUIDE_SHARE_ROWS_TEXTURE,
	// the near field upsampled to every pixel and accumulated over frames (GI Near Temporal, ComputeGiNearTemporal): two of
	// each, the frame's written while the last frame's is read, by the frame's parity (GiData::nearFrame): the light and
	// share as SHADER_TYPES_GI_NEAR_TEXTURE's, which the main pass's opaque fragments take near other surfaces (see
	// GiNearIrradiance), and each pixel's surface (RGBA32F: its distance from the eye, -1 where there is none, its normal
	// packed as the emitters', and the frames its history holds), which the next frame's reprojection checks its own against
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE, 2u),
	// with the final gather, which accumulates its rays before it filters them (ginear.slang's GiNearAccumulated): what the
	// main pass shows, the filter's light at each pixel blended into what the last frame showed (kGiNearShownBlend), the far
	// light's history apart from the history's (as SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE's, by the frame's parity), and how
	// the frame's rays changed each at the traced pixels (their change, or with 4 more in a their light where the
	// history held none: kGiNearNoHistory)
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_FAR_HISTORY_TEXTURE, 2u),
	SHADER_TYPES_GI_NEAR_CHANGE_TEXTURE,
	SHADER_TYPES_GI_NEAR_FAR_CHANGE_TEXTURE,
	// emissive surfaces as lights (see EmitterData, emitters.slang), a texel per traced pixel of the pre-pass's depth (every
	// EmitterData::stride-th pixel each way): the irradiance over pi the emitter point a traced pixel's reservoir chose gives
	// it, shadowed by a ray through the BVHs (Emitter Sample and Emitter Shade, ComputeEmitterSample and
	// ComputeEmitterShade; a: 1, -1 where there is no surface), with each traced pixel's surface (two, the frame's written
	// while the last frame's is read, by the frame's parity; RGBA32F: its point, and its normal, see EmitterPackNormal; w -1
	// where there is none), filtered along rows, then columns (Emitter X and Y); then per pixel, upsampled and accumulated
	// over frames (Emitter Temporal: two of each by the frame's parity, the light, a the frames it holds, and each pixel's
	// surface, SHADER_TYPES_EMITTER_PIXEL_SURFACE_TEXTURE), what the main pass's opaque fragments add to their diffuse
	// (EmitterIrradiance)
	SHADER_TYPES_EMITTER_RAW_TEXTURE,
	SHADER_TYPES_EMITTER_ROWS_TEXTURE,
	SHADER_TYPES_EMITTER_FILTERED_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_HISTORY_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_SURFACE_TEXTURE, 2u),
	// the sky's view of itself (see atmosphere.h: the sky's radiance around the eye, by its angle above the horizon and
	// from the sun's azimuth), which the backdrop and mirror reflections sample (see SkyRadiance)
	SHADER_TYPES_SKY_VIEW_TEXTURE,
	// the pre-pass's motion: where each pixel's point was in the last frame, in the render target's pixels from it,
	// unjittered (see FragmentPrepass), which temporal upscaling reprojects what moves by
	SHADER_TYPES_PREPASS_MOTION_TEXTURE,
	// and FSR's other images: of the frame, at the render size, the dilated depth (the nearest of each pixel's 3x3) and
	// motion (its motion, in the render target's uv), the farthest depth (in meters, the scene's units), the reactive masks
	// dilated (the reactiveness, the disocclusion, the shading change, the accumulation) and the luma instability; at half
	// the render size and below, the shading change's pyramid (three levels: the mean luma difference since the last frame,
	// and the mean of its sign), the farthest depth's mean and the shading change; kept from frame to frame, at the render
	// size, the luma, the accumulation (and the luma's log mean and variance) and the luma history (the last 4 frames'
	// lumas, unexposed), two of each by the frame's parity; and at the output's size the new locks
	SHADER_TYPES_UPSCALE_DILATED_DEPTH_TEXTURE,
	SHADER_TYPES_UPSCALE_DILATED_MOTION_TEXTURE,
	SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_TEXTURE, 3u),
	SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_MIP_TEXTURE,
	SHADER_TYPES_UPSCALE_SHADING_CHANGE_TEXTURE,
	SHADER_TYPES_UPSCALE_REACTIVE_TEXTURE,
	SHADER_TYPES_UPSCALE_LUMA_INSTABILITY_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_LUMA_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_ACCUMULATION_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_LUMA_HISTORY_TEXTURE, 2u),
	SHADER_TYPES_UPSCALE_NEW_LOCKS_TEXTURE,
	// the emissive surfaces' per pixel surfaces (Emitter Temporal's, see SHADER_TYPES_EMITTER_RAW_TEXTURE: two by the
	// frame's parity; RG32F: its distance from the eye, -1 where there is none, and its normal, see EmitterPackNormal)
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_PIXEL_SURFACE_TEXTURE, 2u),
	// the traced glossy reflections (see traced.slang): a ray a pixel the visibility buffer's shading traces, its radiance
	// and hit distance (a -1 where none was), and the specular's weight of it and the surface's roughness (a -1 where none);
	// filtered along rows, then columns; and over frames, the history and its pixels' surfaces (distance, packed normal,
	// frames held, as the near field's), two of each by the frame's parity (see SHADER_TYPES_TRACED_FRAME_SHIFT)
	SHADER_TYPES_REFLECTION_RAW_TEXTURE,
	SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE,
	SHADER_TYPES_REFLECTION_ROWS_TEXTURE,
	SHADER_TYPES_REFLECTION_FILTERED_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_REFLECTION_HISTORY_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_REFLECTION_SURFACE_TEXTURE, 2u),
	// what the transmissive surfaces let through of the lights, in the shadow atlas's tiles at half its size (RGBA16F): rgb
	// the product of what each layer a texel of a shadow view sees lets through, and alpha the nearest layer's depth (the
	// Shadow Transmittance pass, FragmentShadowTransmittance), which the points behind it take (see ShadowTransmittance),
	// where PushConstants::shadows has SHADER_TYPES_SHADOWS_TRANSMITTANCE
	SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE,
	// the visibility buffer's reflection rays, which its shading records and the Reflection Trace pass traces (see
	// ComputeReflectionTrace): the glossy ray's direction (octahedral) and roughness; and the clearcoat's direction
	// (octahedral), its roughness and the weight of the difference its trace makes (0 where none is traced)
	SHADER_TYPES_REFLECTION_RAY_TEXTURE,
	SHADER_TYPES_REFLECTION_COAT_TEXTURE,
	// the sky's other tables (see sky.h), which the aerial perspective is made from (see ComputeAerialPerspective): the
	// transmittance to the top of the atmosphere, and the light scattered more than once
	SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE,
	SHADER_TYPES_SKY_MULTIPLE_SCATTERING_TEXTURE,
	// the sky's view of itself from each split view's eye, at its altitude (see ComputeSkyEyeView: the views' tables
	// stacked along y), which the backdrop and mirror reflections sample where the sky is the environment (see SkyRadiance)
	SHADER_TYPES_SKY_EYE_VIEW_TEXTURE,
	// what the shadows take of the backdrop along each of the aerial perspective volume's cells' rays (see
	// ComputeAerialPerspective; the views' stacked along y): rgb the air's light they take, which the composite takes off
	// the sky (its shafts), a the share they leave of the sun's light the fog scatters past its near volume (the backdrop's
	// fog's sunShade, see FogToSky)
	SHADER_TYPES_BACKDROP_SHADOWS_TEXTURE,
	// the sky's view of itself lit by the moon (see EnvironmentSkyView: as the sun's, per unit of the moon's illuminance,
	// from the ground), which the backdrop and mirrors add to the sun's (SkyRadiance)
	SHADER_TYPES_SKY_MOON_VIEW_TEXTURE,
	// the lens pass's image (see LensData): what the camera's lens makes of the frame at the output's size, which the final
	// pass takes
	SHADER_TYPES_LENSED_TEXTURE,
	// the bloom's chain (see ComputeBloomDown: the lens's image blurred at half the output's size and down,
	// SHADER_TYPES_BLOOM_LEVEL_COUNT levels, each a storage image of gBloomLevels, summed back into the first), which the
	// final pass adds a share of (LensData::glare)
	SHADER_TYPES_BLOOM_TEXTURE,
	// the flares' image (see the Flare pass: the sources' ghosts and starbursts over black, at the output's size), which the
	// final pass adds
	SHADER_TYPES_FLARE_TEXTURE,
	// the depth of field's (see dof.slang): its image of the frame at the output's size, which the Lens pass takes in place
	// of the frame; the frame and its circles of confusion at half the output's size; the gather's result at half; the
	// tiles' largest circle, and that dilated
	SHADER_TYPES_DOF_TEXTURE,
	SHADER_TYPES_DOF_HALF_TEXTURE,
	SHADER_TYPES_DOF_BLUR_TEXTURE,
	SHADER_TYPES_DOF_TILES_TEXTURE,
	SHADER_TYPES_DOF_TILES_DILATED_TEXTURE,
	// the motion blur's (see motionblur.slang): the frame through it at the output's size, which the Lens pass takes; each
	// pixel's velocity over the shutter (output pixels); the tiles' longest velocity, and that dilated
	SHADER_TYPES_MOTION_BLUR_TEXTURE,
	SHADER_TYPES_MOTION_VELOCITY_TEXTURE,
	SHADER_TYPES_MOTION_TILES_TEXTURE,
	SHADER_TYPES_MOTION_TILES_DILATED_TEXTURE,
	// the starburst's near field (see ComputeStarburst): the spikes at half the output's size, which the final pass adds;
	// each tile's brightest (white's units at the view's exposure); the lens's image at half the output's size, which the
	// gather takes
	SHADER_TYPES_STAR_TEXTURE,
	SHADER_TYPES_STAR_TILES_TEXTURE,
	SHADER_TYPES_STAR_SOURCE_TEXTURE,
	// an anamorphic lens's streaks' (see ComputeStreakScan): each row's running sum of the lens's image at half the
	// output's size (32 bit, so the difference of two far along a row with the sun in it keeps the dim light between)
	SHADER_TYPES_STREAK_SUM_TEXTURE,
	// the indirect lighting's lookups' sides at every pixel of the pre-pass's depth (GI Sides, ComputeGiSides; RG32F, each
	// a clip's mask as a float's bits, see GiSidesMask), which the main pass's opaque fragments' lookups take
	// (GiSidesHidden)
	SHADER_TYPES_GI_SIDES_TEXTURE,
	// the emissive surfaces' highlights on the visibility buffer's untraced specular over frames, at every pixel (Main
	// Visibility's, see EmitterSpecularOverFrames; RGBA16F: the light, and the frames it holds, -1 where none), the frame's
	// and the last's by EmitterData::frame's parity
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_SPECULAR_TEXTURE, 2u),
	// the emitters' caustics' light at every pixel, from the photons' cells around its point (the Emitter Caustic Light
	// pass; RGBA16F: the irradiance over pi), which the readers of the emitters' light add to it while the caustics are
	// traced (EmitterIrradiance, TracedEmitterSeen)
	SHADER_TYPES_EMITTER_CAUSTIC_TEXTURE,
	// the rough glass's light: that of the last frame, which the transmissive phase's fragments average theirs with while
	// nothing changes (the Glass History pass's copy of SHADER_TYPES_GLASS_LIGHT_TEXTURE, ComputeGlassHistory, through
	// its gRWTextures slot), and what they took of their traced refraction's rays this frame (the phase's second color
	// attachment: the light, the mean of as many frames as its alpha says, 0 where no fragment keeps any, see GlassLight)
	SHADER_TYPES_GLASS_HISTORY_TEXTURE,
	SHADER_TYPES_GLASS_LIGHT_TEXTURE,
	// the indirect lighting's lookups' sides kept from frame to frame (ComputeGiSides; RGBA32F: the two masks, the pixel's
	// surface's distance from the eye, -1 where there is none, and its normal packed as the emitters'), two, the frame's
	// written while the last frame's is read, by GiData::sidesFrame's parity: a pixel takes the masks its point had the
	// last frame, where they are of the same voxels (GiSidesKey), and traces only what it finds none for
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_SIDES_HISTORY_TEXTURE, 2u),
	// the specular's reflectance of a uniform environment, the split sum's second term: A and B of the glTF brdf (f0 * A +
	// f90 * B) by n.v (u) and roughness (v), SHADER_TYPES_ENVIRONMENT_BRDF_SIZE texels each, and in its third channel the
	// sea's, Fresnel's own of seawater's index in Schlick's place; RGBA16F, sampled filtered (see EnvironmentBrdf,
	// EnvironmentSpecular; the tables, gfx/environmentbrdf.h)
	SHADER_TYPES_ENVIRONMENT_BRDF_TEXTURE,
	// the opaque scene's pixels' surfaces, which the Transmission pass writes beside its copy (SHADER_TYPES_TRANSMISSION_
	// TEXTURE): each pixel's distance from the eye and its normal (EmitterPackNormal), -1 where nothing opaque is drawn, by
	// which a refraction's hit takes the light the main pass gave the point (see TracedScreenSeen)
	SHADER_TYPES_TRANSMISSION_SURFACE_TEXTURE,
	// the clouds' (see clouds.slang): their weather over the ground (RGBA16F: the cover's regions in r, the clouds' type in
	// g, their heaps in b, made when the clouds are first on and when their irregularity changes), their image at the
	// frame's size (RGBA16F: the light the clouds and the air in front of them add, and what they let through of what is
	// behind), the frame's and the last's by AerialPerspectiveData::historySlot, and the frame's rays through them, at a
	// SHADER_TYPES_CLOUD_DOWNSCALE-th of its size each way (the same, and in the second R32F their mean distance, km, 0
	// where they hold none)
	SHADER_TYPES_CLOUD_WEATHER_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_CLOUD_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_CLOUD_RAYS_TEXTURE, 2u),
	// the clouds' shadow over the ground (see ComputeCloudShadow, CloudShadowAt): R16F, what the layer lets through of the
	// air's light (the sun's or the moon's), by where its ray leaves the layer's base, in levels about the eye, the finest
	// first: each SHADER_TYPES_CLOUD_SHADOW_SIZE texels each way, repeating, the last over SHADER_TYPES_CLOUD_WEATHER_TILE
	// km, each before it over a SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE-th of the next's
	SHADER_TYPES_SLOTS(SHADER_TYPES_CLOUD_SHADOW_TEXTURE, SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT),
	// the clouds in the environment (see ComputeCloudEnvironment, CloudEnvironmentAt): the sky's upper half as the first
	// view's eye sees it, SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE texels each way with mips (RGBA16F: the light the clouds add
	// along a direction and what they let through of the sky behind), which the environment's lookups take; and what they
	// change of its irradiance (ComputeCloudIrradiance: 9 texels in a row, RGBA32F, as EnvironmentData::irradiance)
	SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE,
	SHADER_TYPES_CLOUD_IRRADIANCE_TEXTURE,
	// the ocean's cascades (see ocean.slang, ComputeOceanColumns), SHADER_TYPES_OCEAN_SIZE texels each way over their patch,
	// repeating, with mips: each cascade's displacement (RGBA16F: along x, up, along z, m; and its divergence squared, which
	// the mips average for the whitecaps), two by the frame's parity (OceanData::parity: a cascade's at
	// SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + parity times SHADER_TYPES_OCEAN_CASCADE_COUNT + cascade), the last frame's for
	// the motion; its slopes (RGBA16F: the height's along x and z, the horizontal displacement's along x of its x and along z
	// of its z); and their moments (RGBA16F: the slopes' squares and product, which their mips average for the slopes'
	// variance, and the horizontal displacement's along z of its x). and the whitecaps' derivatives of the cascade whose band
	// the whitecap scale cuts (see OceanWhitecapCut; RGBA16F: as a cascade's derivatives and divergence squared, of its waves
	// longer than the scale), which its whitecaps take instead of its own (see OceanPixelAt)
	SHADER_TYPES_SLOTS(SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE, 2u * SHADER_TYPES_OCEAN_CASCADE_COUNT),
	SHADER_TYPES_SLOTS(SHADER_TYPES_OCEAN_SLOPES_TEXTURE, SHADER_TYPES_OCEAN_CASCADE_COUNT),
	SHADER_TYPES_SLOTS(SHADER_TYPES_OCEAN_MOMENTS_TEXTURE, SHADER_TYPES_OCEAN_CASCADE_COUNT),
	SHADER_TYPES_OCEAN_WHITECAP_TEXTURE,
	// the whitecaps' foam of each cascade that breaks into it (see ComputeOceanFoamColumns), SHADER_TYPES_OCEAN_SIZE texels
	// each way over its patch, repeating, with mips (RGBA16F: the share of the surface its foam covers, apart by its age, see
	// OceanFoamCover: the young's, which the bubbles under it go with, the middle's, the fresh's (the young's first part, the
	// wake just behind a whitecap), and the old's; at the frame's time, which their mips average)
	SHADER_TYPES_SLOTS(SHADER_TYPES_OCEAN_FOAM_TEXTURE, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT),
	// the spray's layer (see FragmentSpray), at the frame's size: the sum of its drops' light (rgb, each by its coverage) and
	// of their coverages (a), RGBA16F; and what they let through, the product of their coverages' complements, R16F
	SHADER_TYPES_SLOTS(SHADER_TYPES_OCEAN_SPRAY_TEXTURE, 2u),
	// the Ocean Light volume's slices side by side (see OceanData::light; R16F): blurred (see OceanData::lightBlurs), which
	// LightWater reads, and as drawn (FragmentOceanLight), which the blur reads
	SHADER_TYPES_SLOTS(SHADER_TYPES_OCEAN_LIGHT_TEXTURE, 2u),
	// the slots before the models' textures (see the scene's kModelTextureFirstSlot)
	SHADER_TYPES_FIXED_TEXTURE_COUNT
};

// the gRWTextures slots: the output's images, then each the storage view of the image of the gTextures slot of its name
// without RW_ (see there), in the order they were added
SHADER_TYPES_SLOT_ENUM(ShaderTypesRwTexture) // NOLINT(readability-enum-initial-value)
{
	SHADER_TYPES_SLOTS(SHADER_TYPES_OUTPUT_RW_TEXTURE, SHADER_TYPES_OUTPUT_IMAGE_COUNT),
	SHADER_TYPES_SCATTER_LIGHT_RW_TEXTURE,
	SHADER_TYPES_SCATTER_NOISY_RW_TEXTURE,
	SHADER_TYPES_UI_BLUR_SOURCE_RW_TEXTURE,
	SHADER_TYPES_UI_BLUR_ROWS_RW_TEXTURE,
	SHADER_TYPES_SHADOW_RAW_RW_TEXTURE,
	SHADER_TYPES_SHADOW_BLOCKER_RW_TEXTURE,
	SHADER_TYPES_SHADOW_ROWS_RW_TEXTURE,
	SHADER_TYPES_SHADOW_MASK_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_RAW_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_ROWS_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_FAR_RAW_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_FAR_ROWS_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_FAR_SHARE_ROWS_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_GUIDE_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_GUIDE_LAST_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_GUIDE_ROWS_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_GUIDE_SHARE_ROWS_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_HISTORY_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_SHOWN_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE, 2u),
	SHADER_TYPES_GI_NEAR_CHANGE_RW_TEXTURE,
	SHADER_TYPES_GI_NEAR_FAR_CHANGE_RW_TEXTURE,
	// with its rays resampled (SHADER_TYPES_GI_NEAR_GATHER_RESTIR), each square of traced pixels' reservoir (see
	// ginear.slang's GiNearReservoir: three RGBA32F images, two of each by the frame's parity, a texel a square; storage
	// alone, as they are made, so not among the sampled textures)
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_NEAR_RESERVOIR_RW_TEXTURE, 6u),
	SHADER_TYPES_EMITTER_RAW_RW_TEXTURE,
	SHADER_TYPES_EMITTER_ROWS_RW_TEXTURE,
	SHADER_TYPES_EMITTER_FILTERED_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_HISTORY_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_SURFACE_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_COLOR_RW_TEXTURE, 2u),
	SHADER_TYPES_COMPOSITE_RW_TEXTURE,
	SHADER_TYPES_UPSCALE_DILATED_DEPTH_RW_TEXTURE,
	SHADER_TYPES_UPSCALE_DILATED_MOTION_RW_TEXTURE,
	SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_SHADING_CHANGE_MIP_RW_TEXTURE, 3u),
	SHADER_TYPES_UPSCALE_FARTHEST_DEPTH_MIP_RW_TEXTURE,
	SHADER_TYPES_UPSCALE_SHADING_CHANGE_RW_TEXTURE,
	SHADER_TYPES_UPSCALE_REACTIVE_RW_TEXTURE,
	SHADER_TYPES_UPSCALE_LUMA_INSTABILITY_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_LUMA_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_ACCUMULATION_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_UPSCALE_LUMA_HISTORY_RW_TEXTURE, 2u),
	SHADER_TYPES_UPSCALE_NEW_LOCKS_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_PIXEL_SURFACE_RW_TEXTURE, 2u),
	SHADER_TYPES_REFLECTION_RAW_RW_TEXTURE,
	SHADER_TYPES_REFLECTION_WEIGHT_RW_TEXTURE,
	SHADER_TYPES_REFLECTION_ROWS_RW_TEXTURE,
	SHADER_TYPES_REFLECTION_FILTERED_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_REFLECTION_HISTORY_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_REFLECTION_SURFACE_RW_TEXTURE, 2u),
	// (the opaque scene's level 0)
	SHADER_TYPES_TRANSMISSION_RW_TEXTURE,
	SHADER_TYPES_REFLECTION_RAY_RW_TEXTURE,
	SHADER_TYPES_REFLECTION_COAT_RW_TEXTURE,
	SHADER_TYPES_SKY_EYE_VIEW_RW_TEXTURE,
	SHADER_TYPES_BACKDROP_SHADOWS_RW_TEXTURE,
	SHADER_TYPES_LENSED_RW_TEXTURE,
	SHADER_TYPES_DOF_RW_TEXTURE,
	SHADER_TYPES_DOF_HALF_RW_TEXTURE,
	SHADER_TYPES_DOF_BLUR_RW_TEXTURE,
	SHADER_TYPES_DOF_TILES_RW_TEXTURE,
	SHADER_TYPES_DOF_TILES_DILATED_RW_TEXTURE,
	SHADER_TYPES_MOTION_BLUR_RW_TEXTURE,
	SHADER_TYPES_MOTION_VELOCITY_RW_TEXTURE,
	SHADER_TYPES_MOTION_TILES_RW_TEXTURE,
	SHADER_TYPES_MOTION_TILES_DILATED_RW_TEXTURE,
	SHADER_TYPES_STAR_RW_TEXTURE,
	SHADER_TYPES_STAR_TILES_RW_TEXTURE,
	SHADER_TYPES_STAR_SOURCE_RW_TEXTURE,
	SHADER_TYPES_STREAK_SUM_RW_TEXTURE,
	SHADER_TYPES_GI_SIDES_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_EMITTER_SPECULAR_RW_TEXTURE, 2u),
	SHADER_TYPES_EMITTER_CAUSTIC_RW_TEXTURE,
	SHADER_TYPES_GLASS_HISTORY_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_GI_SIDES_HISTORY_RW_TEXTURE, 2u),
	SHADER_TYPES_TRANSMISSION_SURFACE_RW_TEXTURE,
	SHADER_TYPES_CLOUD_WEATHER_RW_TEXTURE,
	SHADER_TYPES_SLOTS(SHADER_TYPES_CLOUD_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE, 2u),
	SHADER_TYPES_SLOTS(SHADER_TYPES_CLOUD_SHADOW_RW_TEXTURE, SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT),
	SHADER_TYPES_CLOUD_ENVIRONMENT_RW_TEXTURE, // (its first level)
	SHADER_TYPES_CLOUD_IRRADIANCE_RW_TEXTURE,
	SHADER_TYPES_FIXED_RW_TEXTURE_COUNT
};

#if !defined(SHADERTYPES_H_GPU_TARGET)
static_assert(SHADER_TYPES_FIXED_TEXTURE_COUNT <= SHADER_TYPES_GLOBAL_TEXTURE_COUNT, "more fixed gTextures slots than there are");
static_assert(SHADER_TYPES_FIXED_RW_TEXTURE_COUNT <= SHADER_TYPES_GLOBAL_RW_TEXTURE_COUNT, "more gRWTextures slots than there are");
#endif

// the ui's frosted panels' blur (see SHADER_TYPES_UI_BLUR_SOURCE_TEXTURE), a gaussian of this radius in pixels
#define SHADER_TYPES_UI_BLUR_RADIUS 24u
// the specular's environment table's texels each way (see SHADER_TYPES_ENVIRONMENT_BRDF_TEXTURE)
#define SHADER_TYPES_ENVIRONMENT_BRDF_SIZE 32u

// the sky's atmosphere, Earth's (Hillaire 2020, "A Scalable and Production Ready Sky and Atmosphere Rendering Technique",
// after Bruneton's: see atmosphere.h): in kilometres. the ground and the top of the atmosphere, from the planet's center,
// and the eye's height over the ground
#define SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS 6360.0
#define SHADER_TYPES_ATMOSPHERE_TOP_RADIUS 6460.0
#define SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE 0.0005
// air (Rayleigh): scattering per km at the ground, rgb, falling off by exp(-altitude / its scale height)
#define SHADER_TYPES_ATMOSPHERE_RAYLEIGH_R 5.802e-3
#define SHADER_TYPES_ATMOSPHERE_RAYLEIGH_G 13.558e-3
#define SHADER_TYPES_ATMOSPHERE_RAYLEIGH_B 33.1e-3
#define SHADER_TYPES_ATMOSPHERE_RAYLEIGH_SCALE_HEIGHT 8.0
// aerosols (Mie): scattering and extinction per km at the ground, grey, their scale height, and the phase's asymmetry
#define SHADER_TYPES_ATMOSPHERE_MIE_SCATTERING 3.996e-3
#define SHADER_TYPES_ATMOSPHERE_MIE_EXTINCTION 4.440e-3
#define SHADER_TYPES_ATMOSPHERE_MIE_SCALE_HEIGHT 1.2
#define SHADER_TYPES_ATMOSPHERE_MIE_G 0.8
// a real lux in the renderer's units: the sun's 128000 at the top of the atmosphere is SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE
#define SHADER_TYPES_ATMOSPHERE_LUX (SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE / 128000.0)
// the moon: its illuminance at the top of the atmosphere when full (0.26 lux), falling with its phase (see
// environment::MoonAt), its disk the sun's size within a hundredth of a degree; and the night sky's radiance besides it,
// airglow and starlight, uniform (a dark rural sky's, a quarter of a millicandela a square metre)
#define SHADER_TYPES_ATMOSPHERE_MOON_ILLUMINANCE (0.26 * SHADER_TYPES_ATMOSPHERE_LUX)
#define SHADER_TYPES_ATMOSPHERE_NIGHT_RADIANCE (2.5e-4 * SHADER_TYPES_ATMOSPHERE_LUX)
// the stars: the celestial sphere's octahedral grid of cells, a side, each with a star or none (see SkyStars)
#define SHADER_TYPES_SKY_STAR_CELL_COUNT 1024u
// ozone: absorption per km at its densest, rgb, in a layer 30 km thick around 25 km up, densest in its middle
#define SHADER_TYPES_ATMOSPHERE_OZONE_R 0.650e-3
#define SHADER_TYPES_ATMOSPHERE_OZONE_G 1.881e-3
#define SHADER_TYPES_ATMOSPHERE_OZONE_B 0.085e-3
#define SHADER_TYPES_ATMOSPHERE_OZONE_CENTER 25.0
#define SHADER_TYPES_ATMOSPHERE_OZONE_HALF_WIDTH 15.0
// the ground's albedo (the planet's, below the horizon: what the scene's own ground doesn't cover)
#define SHADER_TYPES_ATMOSPHERE_GROUND_ALBEDO 0.3
// the sun's illuminance at the top of the atmosphere, white, in the renderer's lux: its light at the ground at half past
// ten (59 degrees up, see gfx::environment::kSkyReferenceTimeOfDay) is the 2.2 the directional light of the sky before it
// gave (the real sun's is about 120000: the renderer's light is scaled down, the exposure with it)
#define SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE 2.6
// the sky's tables: the transmittance to the top of the atmosphere (by altitude and angle), the light scattered more than
// once (by altitude and the sun's angle), and the sky's view of itself (SHADER_TYPES_SKY_VIEW_TEXTURE)
#define SHADER_TYPES_SKY_TRANSMITTANCE_WIDTH 256u
#define SHADER_TYPES_SKY_TRANSMITTANCE_HEIGHT 64u
#define SHADER_TYPES_SKY_MULTIPLE_SCATTERING_SIDE 32u
#define SHADER_TYPES_SKY_VIEW_WIDTH 256u
#define SHADER_TYPES_SKY_VIEW_HEIGHT 128u
// the aerial perspective's volume (see AerialPerspectiveData), per view: _WIDTH by _HEIGHT cells across its viewport, and
// _SLICE_COUNT slices of distance along each cell's ray, the first at the eye, the second _NEAR meters from it and each after
// a constant factor farther, the last _FAR meters (the light shafts are near the eye, the haze kilometres off), each marched
// in _STEP_COUNT steps, their offsets turned every frame and the slices' light kept over frames (the first
// _HISTORY_SLICE_COUNT slices, to 2 km: the scene's reach, where the shadows and the probes are), as far as the planet's
// surface where the ray meets it (the backdrop takes the fog near the ground in closed form, see FogToSky)
#define SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH 160u
#define SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT 90u
#define SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT 64u
#define SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT 40u
// and the air's light alone (gAerialPerspective[2], see AerialPerspectiveAirAt), in a coarser volume: a cell for every
// _AIR_SCALE of the volume's each way and along the rays, the cell's whose index is that many times its own
#define SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE 2u
#define SHADER_TYPES_AERIAL_PERSPECTIVE_STEP_COUNT 2u
#define SHADER_TYPES_AERIAL_PERSPECTIVE_NEAR 1.0
#define SHADER_TYPES_AERIAL_PERSPECTIVE_FAR 200000.0
// the fog's near volume (see ComputeFogScattering, AerialPerspectiveData::fogReach), per view: _WIDTH by _HEIGHT cells
// across its viewport and _SLICE_COUNT slices along each cell's ray to the view's reach (fogReach, at most _FAR meters), the
// first at the eye, the others nearly evenly _KNEE meters apart near the eye and growing in proportion to the distance past
// it (as the cells across do), each cell lit at a point of it every frame and kept over frames; the aerial perspective's
// volume holds the fog past the reach. the images' size, and the most a quality takes of them
// (AerialPerspectiveData::fogVolumeSize, gfx::environment::kFogQualities)
#define SHADER_TYPES_FOG_VOLUME_WIDTH 240u
#define SHADER_TYPES_FOG_VOLUME_HEIGHT 135u
#define SHADER_TYPES_FOG_VOLUME_SLICE_COUNT 128u
#define SHADER_TYPES_FOG_VOLUME_KNEE 2.0
#define SHADER_TYPES_FOG_VOLUME_FAR 300.0
// its cells are lit in blocks of _BLOCK_SIDE across and a slice deep, which share the emitters' candidates (see
// ComputeFogScattering)
#define SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE 8u
#define SHADER_TYPES_UI_BLUR_RECT_COUNT 32u
#define SHADER_TYPES_UI_BLUR_GROUP_SIZE 64u
// the gSamplers slot of a linear sampler that clamps to the edge (for screen space lookups)
#define SHADER_TYPES_CLAMP_SAMPLER 3u
// and of the default one, linear, repeating and anisotropic (what a texture without a sampler of its own takes), for
// what tiles (the clouds' noises)
#define SHADER_TYPES_DEFAULT_SAMPLER 2u
// the clouds (docs/volumetrics-plan.md, step 7; see clouds.slang, AerialPerspectiveData::clouds): their shape's noise, a
// tile of _SHAPE_SIZE texels each way (3d: simplex-Worley and Worley at three frequencies), their detail's (_DETAIL_SIZE,
// Worley at three frequencies), and their weather over the ground (_WEATHER_SIZE, 2d), made by a kernel; their rays a frame, one
// per _DOWNSCALE by _DOWNSCALE pixels, through one of them turned every frame, which their image at the frame's size takes
// (the pixel whose turn it is) and keeps over frames; and the tiles' sizes (km): the detail's, the weather's (the shape's
// is a setting: AerialPerspectiveData::cloudDetail's y)
#define SHADER_TYPES_CLOUD_SHAPE_SIZE 128u
#define SHADER_TYPES_CLOUD_DETAIL_SIZE 64u
#define SHADER_TYPES_CLOUD_WEATHER_SIZE 1024u
#define SHADER_TYPES_CLOUD_DOWNSCALE 4u
#define SHADER_TYPES_CLOUD_DETAIL_TILE 0.8
#define SHADER_TYPES_CLOUD_WEATHER_TILE 60.0
// the clouds' shadow's map (SHADER_TYPES_CLOUD_SHADOW_TEXTURE): a level's texels each way, how many times as far across
// each level is as the one before (the finest 2.2 km of 2 m texels, the last the weather's tile of 59 m ones), and the
// texels each way of the blocks a texel of which is made a frame (all of it over _TURN squared frames: the clouds drift
// a coarse texel in seconds)
#define SHADER_TYPES_CLOUD_SHADOW_SIZE 1024u
#define SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE 3.0
#define SHADER_TYPES_CLOUD_SHADOW_TURN 8u
// the clouds in the environment (SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE): its texels each way, the texels each way of
// the blocks a texel of which is made a frame, and its level the irradiance is summed over (of _IRRADIANCE_SIZE texels
// each way)
#define SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE 512u
#define SHADER_TYPES_CLOUD_ENVIRONMENT_TURN 4u
#define SHADER_TYPES_CLOUD_IRRADIANCE_LEVEL 5u
#define SHADER_TYPES_CLOUD_IRRADIANCE_SIZE 16u
// the clouds' volume (gCloudVolume): a level's texels each way across the ground, its bands through the layer, its
// levels (stacked along z, the finest first), how many times as far across each level is as the one before, and the
// finest's texels (km: 8 km of them, the last level 128 km)
#define SHADER_TYPES_CLOUD_VOLUME_SIZE 128u
#define SHADER_TYPES_CLOUD_VOLUME_BAND_COUNT 32u
#define SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT 5u
#define SHADER_TYPES_CLOUD_VOLUME_LEVEL_SCALE 2.0
#define SHADER_TYPES_CLOUD_VOLUME_TEXEL 0.0625

// order independent transparency: the blended fragments, in a list per pixel (gOitHeads: the first node of each pixel's,
// row by row, PushConstants::framebufferWidth wide; SHADER_TYPES_OIT_NONE ends a list), of nodes in gOitNodes (taken in
// order by gOitCounter[0], up to PushConstants::oitNodeCapacity: the fragments past it are dropped), which ComputeMain
// sorts by depth and blends back to front, at most SHADER_TYPES_OIT_MAX_LAYERS of the nearest per pixel
#define SHADER_TYPES_OIT_NONE 0xffffffffu
#define SHADER_TYPES_OIT_MAX_LAYERS 16u
#define SHADER_TYPES_OIT_NODES_PER_PIXEL 4u

// auto exposure: ComputeMain counts each view's pixels by their log2 luminance (before exposure) in this many bins of
// gExposureHistogram (per frame index and view: split screen's views see different light, a sunlit roof beside a dark
// corridor, and each takes its own exposure, ViewData::exposure), from SHADER_TYPES_EXPOSURE_LOG2_MIN to
// SHADER_TYPES_EXPOSURE_LOG2_MAX (the first and last bins also take what is below and above), which the cpu reads back to
// adapt the exposures: 40 stops, from a starlit ground (2^-28, a fifth of a millicandela a square metre; the moonlit
// ground is at 2^-21, and from -12 it read as -12, so the exposure never followed the moon down) to the sun's disk
#define SHADER_TYPES_EXPOSURE_BINS 96u
#define SHADER_TYPES_EXPOSURE_LOG2_MIN -28.0
#define SHADER_TYPES_EXPOSURE_LOG2_MAX 12.0
// and, after them, the drawn pixels by how far what they show is from the eye (the main depth unprojected), in this many
// bins of log2 distance: their median is how far the view looks, toward which its indirect lighting's finer clips are
// centered (see FrameInputs::lookDistances and gi::MakeClipmap)
#define SHADER_TYPES_DISTANCE_BINS 64u
#define SHADER_TYPES_DISTANCE_LOG2_MIN -6.0
#define SHADER_TYPES_DISTANCE_LOG2_MAX 18.0
// and, after them, the same bins of the pixels under the view's center spot (within SHADER_TYPES_FOCUS_SPOT of the
// view's size each way of its center): their median is what the camera's autofocus focuses at (see
// Scene::Settings::focusAuto), as a single point autofocus reads the center
#define SHADER_TYPES_FOCUS_BINS 64u
#define SHADER_TYPES_FOCUS_SPOT 0.04
// and the same of the pixels under the view's center zone (SHADER_TYPES_FOCUS_ZONE each way), the zone autofocus's
#define SHADER_TYPES_FOCUS_ZONE 0.2
#define SHADER_TYPES_HISTOGRAM_BINS (SHADER_TYPES_EXPOSURE_BINS + SHADER_TYPES_DISTANCE_BINS + 2u * SHADER_TYPES_FOCUS_BINS)
// a frame index's, every view's
#define SHADER_TYPES_FRAME_HISTOGRAM_BINS (SHADER_TYPES_SPLIT_VIEW_COUNT * SHADER_TYPES_HISTOGRAM_BINS)

// PushConstants::tonemapper
#define SHADER_TYPES_TONEMAPPER_PBR_NEUTRAL 0u // Khronos PBR Neutral: base colors render as themselves, brighter ones roll off to white
#define SHADER_TYPES_TONEMAPPER_ACES 1u // ACES filmic (Stephen Hill's fit of the RRT and ODT)
#define SHADER_TYPES_TONEMAPPER_AGX 2u // AgX (Benjamin Wrensch's polynomial fit, the base look)
#define SHADER_TYPES_TONEMAPPER_REINHARD 3u // Reinhard on luminance: x / (1 + x)
#define SHADER_TYPES_TONEMAPPER_LINEAR 4u // none: clamped

// PushConstants::debugView (View > Debug View, SPEEDO_DEBUG_VIEW): what the main pass's fragments show instead of their
// light. the surface's values (data: shown as they are, without exposure or tonemapping, see DebugViewIsData)
#define SHADER_TYPES_DEBUG_VIEW_NONE 0u
#define SHADER_TYPES_DEBUG_VIEW_BASE_COLOR 1u // the base color (linear, texture and vertex colors applied)
#define SHADER_TYPES_DEBUG_VIEW_NORMAL 2u // the shading normal (normal mapped), world space, as 0.5 + 0.5 n
#define SHADER_TYPES_DEBUG_VIEW_GEOMETRY_NORMAL 3u // the interpolated vertex normal, facing the viewer
#define SHADER_TYPES_DEBUG_VIEW_ROUGHNESS 4u
#define SHADER_TYPES_DEBUG_VIEW_METALLIC 5u
#define SHADER_TYPES_DEBUG_VIEW_OCCLUSION 6u // the material's ambient occlusion
#define SHADER_TYPES_DEBUG_VIEW_MATERIAL 7u // a color per material
#define SHADER_TYPES_DEBUG_VIEW_TEXCOORD 8u // texcoord set 0, repeated
#define SHADER_TYPES_DEBUG_VIEW_SHADOWS 9u // the share of the lights' direct light that isn't shadowed (blue where none reaches)
#define SHADER_TYPES_DEBUG_VIEW_LIGHT_COUNT 10u // the lights the fragment loops over (its cluster's), a heat map up to 255
// light (exposed and tonemapped)
#define SHADER_TYPES_DEBUG_VIEW_EMISSIVE 11u
#define SHADER_TYPES_DEBUG_VIEW_DIRECT 12u // the direct light alone: the punctual lights' and the emissive surfaces'
#define SHADER_TYPES_DEBUG_VIEW_INDIRECT 13u // the ambient light alone: diffuse and specular (the environment's or the indirect lighting's)
#define SHADER_TYPES_DEBUG_VIEW_INDIRECT_DIFFUSE 14u // the ambient irradiance over pi, a white surface's (whatever lights it)
#define SHADER_TYPES_DEBUG_VIEW_INDIRECT_SPECULAR 15u // the ambient specular alone
// the indirect lighting's (View > Rendering Features > Global Illumination... > Indirect Lighting), up to SHADER_TYPES_DEBUG_VIEW_GI_END: GiData::debug is the view - SHADER_TYPES_DEBUG_VIEW_GI_FIRST + 1 (see
// GiData::debug)
#define SHADER_TYPES_DEBUG_VIEW_GI_FIRST 16u
#define SHADER_TYPES_DEBUG_VIEW_GI_IRRADIANCE 16u // its indirect diffuse alone, a white surface's (magenta where no clip covers it)
#define SHADER_TYPES_DEBUG_VIEW_GI_VISIBILITY 17u // the weight of the probes around a point (how much of them it sees) (data)
#define SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_BEHIND 18u // the radiance of the voxel behind the point
#define SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_FRONT 19u // and in front of it
#define SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_ALBEDO 20u // the voxel's albedo (data)
#define SHADER_TYPES_DEBUG_VIEW_GI_REFERENCE 21u // each probe's light from 512 rays straight to the environment (seconds a frame)
#define SHADER_TYPES_DEBUG_VIEW_GI_CLIP 22u // which clip lights the point (red, green, blue, yellow: finest first), blended (data)
#define SHADER_TYPES_DEBUG_VIEW_GI_GRID 23u // the indirect diffuse, with the voxels' (thin) and probes' (thick) cells of the clip drawn
// the voxels themselves, as the rays see them: each pixel's ray from the eye through the clipmap's voxels (finest
// first, see GiTraceVoxels), and the first it meets (the environment where it meets none): its radiance, its albedo, its
// normal (data), or which clip it is in (data)
#define SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD 24u
#define SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD_ALBEDO 25u
#define SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD_NORMAL 26u
// the irradiance of the 8 probes around a point, trilinear, as the probes hold it: without their visibility, the
// resolve into the voxels and the volumes (to tell what the probes see from what the lookups make of it)
#define SHADER_TYPES_DEBUG_VIEW_GI_PROBES 27u
// the irradiance at the point itself: 256 cosine weighted rays from it through the voxels (seconds a frame), what the
// probes' lookups approximate there
#define SHADER_TYPES_DEBUG_VIEW_GI_SURFACE_REFERENCE 28u
// the state of the 8 probes around a point, trilinear (data): red the share marked inside something, green the share
// whose depth map toward the point is empty (no ray near that way yet), blue the share that fail the visibility test;
// where the rays trace the triangles (no depth maps), by a ray from each probe to the point as the resolve's: green the
// share behind a surface's back, blue the share a surface's front hides
#define SHADER_TYPES_DEBUG_VIEW_GI_PROBE_STATE 29u
#define SHADER_TYPES_DEBUG_VIEW_GI_WORLD 30u // the world cache's light (docs/world-cache-plan.md), as a white surface reflects it (magenta: no cell)
#define SHADER_TYPES_DEBUG_VIEW_GI_END 31u
// the traced shadows (see ShadowTraceData) of the first traced light (data): as the main pass takes them, filtered over
// the penumbra's width; the rays' visibility as traced, a ray a pixel; and a reference, many rays a pixel over the
// light's disk, unfiltered (SHADER_TYPES_SHADOW_REFERENCE_RAY_COUNT). magenta where no light's are traced
#define SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW 31u
#define SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_RAW 32u
#define SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_REFERENCE 33u
// the emissive surfaces' light (see EmitterData) a white surface reflects: as the main pass takes it, filtered and
// accumulated over frames; and the traced pixels' rays alone (a ray every EmitterData::stride-th pixel each way,
// unfiltered); and a reference, many independent estimates a traced pixel (SHADER_TYPES_EMITTER_REFERENCE_SAMPLE_COUNT,
// accumulated while the camera is still), nothing reused or filtered. magenta where it isn't traced
#define SHADER_TYPES_DEBUG_VIEW_EMITTERS 34u
#define SHADER_TYPES_DEBUG_VIEW_EMITTERS_RAW 35u
#define SHADER_TYPES_DEBUG_VIEW_EMITTERS_REFERENCE 36u
// the radiance along a surface's reflection where it is traced (see TracedReflection), before the specular takes its
// share of it; magenta where it isn't (too rough, or nothing traced)
#define SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS 37u
// the indirect light a white surface reflects, path traced from the pixel's own surface through the triangles and
// accumulated while the view is still (see GiNearPath): what the indirect lighting should come to there, to compare
// with what SHADER_TYPES_DEBUG_VIEW_INDIRECT_DIFFUSE shows of it. magenta where it isn't traced
#define SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE 38u
// the clouds path traced through their density, a path a pixel a frame accumulated while the view is still (see
// ComputeCloudReference): what their lighting should come to, to compare with the march's (the lit image). magenta
// where a path ran out of lookups
#define SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE 39u
// the sea path traced, a path a pixel a frame (a large frame's pixels in turn) accumulated while the view and the sea are
// still (see ComputeOceanReference): off its surface as the pixel resolves it, through its waves' heights and the water
// under them by its type's spectra, to the sun and the sky; what its light should come to, to compare with the shading's
// (the lit image, which a pixel shows until its first path). the rest of the picture as it is
#define SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE 40u
#define SHADER_TYPES_DEBUG_VIEW_COUNT 41u
#define SHADER_TYPES_EMITTER_REFERENCE_SAMPLE_COUNT 64u
#define SHADER_TYPES_VIEW_INDEX_BITS 4u
#define SHADER_TYPES_VIEW_COUNT (1u << SHADER_TYPES_VIEW_INDEX_BITS)
// the main views split screen has at most (View > Layout's 2x2): each with its own exposure and look distance (see
// SHADER_TYPES_EXPOSURE_BINS)
#define SHADER_TYPES_SPLIT_VIEW_COUNT 4u
// gMaterialData's size to begin with: the installed model's materials are 1 and up (0 is the default material), and it
// grows to hold them (see Scene's GrowMaterials)
#define SHADER_TYPES_MATERIAL_COUNT 1024u

// caution: don't change the alignment unless you know what you are doing.
struct ViewData
{
	alignas(16) FLOAT4X4(viewProjection);
	alignas(16) FLOAT4(eyePosition); // xyz: the camera's position, in world space (for the specular lighting)
	alignas(16) FLOAT4X4(inverseViewProjection); // for the environment backdrop's rays (see ComputeMain)
	alignas(16) FLOAT4(viewport); // x, y, width, height: where it is drawn in the render target, in pixels
	// the last frame's view projection and eye (w: 1 if there was one, with the same viewport, 2 if the view hasn't moved
	// since: its view projection without the jitter the same), for what is accumulated over frames to reproject (see
	// ComputeGiNearTemporal)
	alignas(16) FLOAT4X4(previousViewProjection);
	alignas(16) FLOAT4(previousEyePosition);
	// how far its projection is offset, in normalized device coordinates, for temporal upscaling (see Views::Upload): xy this
	// frame's, zw the last frame's (0 without)
	alignas(16) FLOAT4(jitter);
	// the bias of its textures' mip levels: with temporal upscaling, those of the output's size, a little sharper still,
	// since the resolve averages what the jittered frames sampled (see Views::Upload)
	alignas(4) FLOAT1(textureLodBias);
	// what its image is scaled by before tonemapping: the exposure in stops (the camera popup > Compensation) and its auto exposure's (by its
	// own pixels, see SHADER_TYPES_EXPOSURE_BINS), as a factor
	alignas(4) FLOAT1(exposure);
	// how much its scene is seen by the eye's night vision (0 by a lit street's light, 1 by moonlight: see Scotopic), by
	// its luminance, whether or not its exposure follows it
	alignas(4) FLOAT1(scotopic);
	alignas(4) UINT1(flags); // SHADER_TYPES_VIEW_FLAG_*
	// how many frames in a row the view hasn't moved (previousEyePosition's w 2 in each; counted to kStillFrameCount, see
	// Views::Upload): 0 where it moved since the last frame or has none, for the near field's filter to narrow back over
	// the frames after it stops (see GiNearReach)
	alignas(4) UINT1(stillFrameCount);
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2); // to the struct's 16 byte alignment, explicit (see the top of the file)
};
// the view shows its camera's image mirrored across (a scene camera whose node is a reflection, SceneCamera::mirrored):
// the Sharpen pass, which writes the output, reads each pixel from across its view
#define SHADER_TYPES_VIEW_FLAG_MIRRORED 1u

// how many lights gLights holds: a model's, then the environment's dominant lights (ThousandsOfLights.gltf has 4000)
#define SHADER_TYPES_LIGHT_COUNT 4096u

// shadows: each shadowed light's views into the shadow atlas (one depth texture, SHADER_TYPES_SHADOW_ATLAS_TEXTURE), per
// frame: gShadowViews[frame], from the light's first, gLightShadows[frame][light] (SHADER_TYPES_NO_SHADOW for a light
// without). a directional light has SHADER_TYPES_SHADOW_CASCADE_COUNT views (cascades, nearest first), a point light 6
// (the cube's faces: +x, -x, +y, -y, +z, -z), a spot light 1
#define SHADER_TYPES_SHADOW_VIEW_COUNT 256u
#define SHADER_TYPES_SHADOW_CASCADE_COUNT 4u
#define SHADER_TYPES_NO_SHADOW 0xffffffffu
// what the transmissive surfaces let through of the lights (SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE), where
// PushConstants::shadows has it
#define SHADER_TYPES_SHADOWS_TRANSMITTANCE 2u
// caustics (where the device's ray queries trace, see ComputeCaustics): the transmittance's rgb is instead the light the
// photons refracted through the transmissive surfaces brought to each texel's nearest opaque surface, relative to what the
// light gives a surface unshadowed (alpha the nearest layer's depth as before), which the points behind a layer take in
// place of what goes straight through it (see ShadowTransmittance), where PushConstants::shadows has
// SHADER_TYPES_SHADOWS_CAUSTICS. a photon per SHADER_TYPES_CAUSTIC_PHOTONS_PER_AXIS squared of a texel of the
// transmittance, through at most SHADER_TYPES_CAUSTIC_SURFACE_COUNT surfaces, added up in gCausticPhotons (a uint per
// channel and texel of the transmittance, in 1 / SHADER_TYPES_CAUSTIC_FIXED_POINT_SCALE)
#define SHADER_TYPES_SHADOWS_CAUSTICS 4u
#define SHADER_TYPES_CAUSTIC_PHOTONS_PER_AXIS 4u
#define SHADER_TYPES_CAUSTIC_SURFACE_COUNT 8u
// and the most transmissive surfaces a path crosses where the setting asks for more than the default's
// SHADER_TYPES_CAUSTIC_SURFACE_COUNT (Scene::Settings::glassSurfaceCount, 1 to this: SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT's 4 bits),
// for glass the default's paths leave before what it shows: glass-of-water's water, ice and bubbles in its glass
#define SHADER_TYPES_GLASS_SURFACE_MOST 15u
#define SHADER_TYPES_CAUSTIC_FIXED_POINT_SCALE 4096.0
// the lights whose shadows are traced through the model's BVHs rather than looked up in the atlas, at most this many a
// frame (the directional lights first, then the point and spot lights brightest at the camera): each a channel of the
// traced shadows' images (see SHADER_TYPES_SHADOW_RAW_TEXTURE)
#define SHADER_TYPES_SHADOW_TRACE_SLOT_COUNT 4u
// the threads the Shadow Trace pass takes the listed pixels in turn with (see gShadowTraceList)
#define SHADER_TYPES_SHADOW_TRACE_THREAD_COUNT 65536u
// the rays a pixel of the traced shadows' reference (SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_REFERENCE) takes over its light's disk
#define SHADER_TYPES_SHADOW_REFERENCE_RAY_COUNT 256u
#define SHADER_TYPES_NOT_SKINNED 0xffffffffu

#define SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL 0u
#define SHADER_TYPES_LIGHT_TYPE_POINT 1u
#define SHADER_TYPES_LIGHT_TYPE_SPOT 2u

// a punctual light (gltf KHR_lights_punctual), in world space. gLights holds PushConstants::lightCount of them.
// the environment the scene is lit by (image based lighting, see gfx/environment.h): gEnvironment[0]
struct EnvironmentData
{
	// the irradiance divided by pi, as spherical harmonics (bands 0 to 2, rgb): what a white Lambertian surface reflects;
	// w: the same of the prefiltered panorama's alpha (the luminance of the sun's light on surfaces, see EnvironmentSky)
	alignas(16) FLOAT4_ARRAY(irradiance, 9);
	// the prefiltered panorama (equirectangular, +y up, +x at its center and +z three quarters across, as Blender and the
	// glTF research set have it): mip i for roughness i / (levelCount - 1)
	alignas(4) UINT1(textureId);
	alignas(4) UINT1(samplerId);
	alignas(4) FLOAT1(levelCount);
	// the same for KHR_materials_sheen's Charlie lobe, in SHADER_TYPES_ENVIRONMENT_SHEEN_TEXTURE (sampled with samplerId)
	alignas(4) FLOAT1(sheenLevelCount);
	// the sky (see atmosphere.h), which the shader evaluates where it is seen sharply (the backdrop, mirror reflections)
	// from its view of itself (SHADER_TYPES_SKY_VIEW_TEXTURE) rather than sampling the panorama's few texels, and which
	// the filter draws the panorama from. skySun: xyz towards the sun (in the panorama's space), w the cosine of its
	// radius; skySunRadiance: rgb its disk's radiance through the atmosphere, w 1 if the environment is the sky (else 0,
	// and none of these are used)
	alignas(16) FLOAT4(skySun);
	alignas(16) FLOAT4(skySunRadiance);
	// x: how much of the aerosols the sky's air has (see SkyMediumAt), times Hillaire's (a very clear day: see
	// gfx::environment::SkyAerosols, by the visibility through it)
	alignas(16) FLOAT4(skyAtmosphere);
	// the moon (see environment::MoonAt, SkyMoon): xyz toward it (in the panorama's space), w the cosine of its radius;
	// skyMoonRadiance: rgb its disk's mean radiance through the atmosphere at its phase over the share of a lit sphere's
	// light the phase shows (see SkyMoonDisk), w its illuminance at the top of the atmosphere at its phase (the renderer's
	// units: its sky is drawn by it, EnvironmentSkyView; 0 where there is no moon, a test's); skyNight: x the local
	// sidereal time and y the latitude (radians: the stars' frame, see SkyStars), z the night sky's radiance (airglow and
	// starlight, uniform), w unused
	alignas(16) FLOAT4(skyMoon);
	alignas(16) FLOAT4(skyMoonRadiance);
	alignas(16) FLOAT4(skyNight);
	// the sea under the sky, where the model stands on the ocean (docs/ocean-plan.md): below the horizon the sky's
	// environment is the sea's, the sky mirrored by the rough sea's mean reflectance there and the water's light (see
	// SkySeaRadiance): rgb the water's color (linear: ocean::WaterColor, by its type; 0 where there is no sea, the planet's
	// ground), w its slopes' variance along a direction (half the whole, see ocean::SlopeVariance)
	alignas(16) FLOAT4(skySea);
};

// the aerial perspective (see aerialperspective.slang, Hillaire 2020's): the light the sky's atmosphere scatters toward the
// eye between it and what it sees, and what it lets through of that, per view a volume over its frustum
// (gAerialPerspective: the views' stacked along z, see SHADER_TYPES_AERIAL_PERSPECTIVE_*), made each frame by
// ComputeAerialPerspective and applied by ComputeMain to everything drawn. gAerialPerspectiveData[frame][0]
struct AerialPerspectiveData
{
	// xyz: toward the sky's sun, in the world (EnvironmentData::skySun turned back by the environment's rotation); w: its
	// illuminance at the top of the atmosphere (SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE times the environment's intensity)
	alignas(16) FLOAT4(sun);
	// the scene's unit in meters (SPEEDO_METERS_PER_UNIT), and the height of the planet's surface in the scene (its lowest
	// point: an eye there is SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE up, the sky's)
	alignas(4) FLOAT1(metersPerUnit);
	alignas(4) FLOAT1(groundHeight);
	// whether ComputeMain applies it (the environment is the sky, and it is on), the light of gLights whose shadow views
	// cast its light shafts (the sky's sun, if it has views), else SHADER_TYPES_NO_SHADOW, and the main views
	alignas(4) UINT1(enabled);
	alignas(4) UINT1(shaftLight);
	alignas(4) UINT1(viewCount);
	// how much of the light around the fog it scatters toward the eye comes from behind it (see FogAround,
	// environment::FogForwardShare)
	alignas(4) FLOAT1(fogForwardShare);
	// whether the volume holds the sky's air (its Aerial Perspective, where the physical sky lights the scene) or the fog
	// alone, and whether the physical sky lights the scene: its sun's or moon's light through the atmosphere (the
	// transmittance table, sun's w), else a directional light's in its colour (airColor), unattenuated above the fog
	alignas(4) UINT1(skyAir);
	alignas(4) UINT1(skyLighting);
	// per view: as far along it as the scene goes (as the shadows' cascades reach, see shadows::Plan), past which neither
	// the light shafts' shadow views nor the indirect lighting's probes hold anything
	alignas(16) FLOAT4(sceneDepths);
	// the fog near the ground, a layer of the air denser near the planet's surface (droplets and haze: it scatters what it
	// takes by its colour, by a phase of its own: fogScattering) on top of the sky's, whose density falls exponentially with the height: x
	// its extinction at the surface (per km: 3.912 over its visibility, Koschmieder's), 0 for none; y its scale height (km);
	// z and w its banks' mean as a second such layer (fogBanks' extinction times their coverage, and their scale height; 0
	// and 1 for none). the air's light and the lights' (LightFog) go through both; the sky's tables don't (they are far
	// thinner than their rows)
	alignas(16) FLOAT4(fog);
	// and what it scatters (xyz: of what it takes, per channel, its colour; w: its phase's asymmetry, Cornette-Shanks' g),
	// apart from fog, which the indirect lighting compares to know when to light its voxels again: neither changes what the
	// lights' light comes through (LightFog)
	alignas(16) FLOAT4(fogScattering);
	// the air's light's colour times its illuminance where the physical sky doesn't light the scene (rgb; the sun's w is 1
	// then), white where it does (the sun's or the moon's light through the atmosphere); w unused
	alignas(16) FLOAT4(airColor);
	// the history over frames (gAerialPerspectiveHistory, see ComputeAerialPerspective): the frames counted (the steps'
	// offsets turn by it), whether the last frame's is valid (the pass ran then), which of the two the frame writes (it
	// reads the other), and how much of the history a slice keeps (0.9: a tenth the frame's own samples)
	alignas(4) UINT1(frame);
	alignas(4) UINT1(history);
	alignas(4) UINT1(historySlot);
	alignas(4) FLOAT1(historyBlend);
	// the sky's views from the eyes (SHADER_TYPES_SKY_EYE_VIEW_TEXTURE, see ComputeSkyEyeView): whether they are made (the
	// sky is the environment: SkyRadiance samples them), and which views' the frame makes again (a bit each: the eye's
	// altitude, the sun or the air changed)
	alignas(4) UINT1(skyEyeView);
	alignas(4) UINT1(skyEyeViewRedraw);
	// the light of gLights the air is lit by (the sky's sun's or moon's, or the strongest directional light's: what sun's
	// and airColor's light is), SHADER_TYPES_NO_SHADOW for none: the punctual lights' scattering in the fog leaves it out
	// (see ComputeAerialPerspective)
	alignas(4) UINT1(airLight);
	// the fog's near volume (gFogVolume, see ComputeFogScattering): whether it is made (the fog is on), whether the last
	// frame's cells are valid (the pass ran then: AerialPerspectiveData::historySlot says which it wrote), and how much of
	// them a cell keeps each frame
	alignas(4) UINT1(fogVolume);
	alignas(4) UINT1(fogHistory);
	alignas(4) FLOAT1(fogHistoryBlend);
	// the frames the clouds' path traced reference has accumulated in their image (SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE,
	// see ComputeCloudReference): those it has shown in a row with their settings as they are, 0 the first
	alignas(4) UINT1(cloudReferenceFrameCount);
	// whether the clouds' shadow shades the air's light in the air and the fog, their shafts (see CloudShaftAt): where they
	// shade it (cloudShadow's x) and Light Shafts are on; the scene's surfaces take it by cloudShadow's x alone
	alignas(4) UINT1(cloudShafts);
	// per view, how far along its rays it goes (meters: the scene's reach, sceneDepths', at most
	// SHADER_TYPES_FOG_VOLUME_FAR; 0 where it isn't made), the aerial perspective's volume holding the fog past it, and the
	// last frame's (its cells' history is where they were then)
	alignas(16) FLOAT4(fogReach);
	alignas(16) FLOAT4(fogPreviousReach);
	// and its size (xyz: its cells across a view and its slices, the quality's, gfx::environment::FogQuality: the first of
	// the images' SHADER_TYPES_FOG_VOLUME_WIDTH by _HEIGHT by _SLICE_COUNT each way)
	alignas(16) UINT4(fogVolumeSize);
	// the fog's banks (docs/volumetrics-plan.md, step 6), a second layer, low and dense, in banks and wisps: x its extinction
	// within a bank at the ground (per km; 0 for none), y its scale height (km), z the share of the ground they cover, w
	// their size across (m); the near volume takes them by a noise (FogBankExtinction), everything else at their mean (fog's
	// z and w); and where they are: xyz where the wind has taken them (meters, the world's), w the altitude (km) of the floor
	// they lie on (the scene's, ModelDesc::floor: their scale height is above it)
	alignas(16) FLOAT4(fogBanks);
	alignas(16) FLOAT4(fogBankPlace);
	// the clouds (docs/volumetrics-plan.md, step 7; see clouds.slang): x how much of the sky they cover (0 for none), y the
	// altitude of their base (km over the planet's surface), z their layer's thickness (km), w their extinction within a
	// cloud (per km); cloudPlace: xz where the wind has taken them (km, the world's), y how far their billows have risen
	// through them (km, see environment::kCloudRise: the noises' lookups take it with the drift, the weather's are by xz
	// alone), w whether the last frame's image is valid (1; it has the clouds' history); and their shape (see clouds.slang's
	// CloudShape): cloudShape x how far their formations are separate heaps rather than masses (0 to 1), y the heaps' size
	// (km between them), z their height (km), w their outlines' irregularity (0 to 1); cloudDetail x how deep the billows
	// cut a heap (the share of its height), y the billows' size (km: the shape's tile), z how much the finer noise erodes
	// their edges (0 to 1), w their edges' softness (the density under which they fade); and how finely they are marched
	// (cloudQuality, see gfx::environment::CloudQuality): x a step's length as a share of the distance from the eye, y the
	// shortest (km), z the steps a ray takes at most, w how many are lit together
	alignas(16) FLOAT4(clouds);
	alignas(16) FLOAT4(cloudPlace);
	alignas(16) FLOAT4(cloudShape);
	alignas(16) FLOAT4(cloudDetail);
	alignas(16) FLOAT4(cloudQuality);
	// the clouds' shadow (SHADER_TYPES_CLOUD_SHADOW_TEXTURE): x whether the lights take it (1), y whether the map is whole
	// (1: a share of it is made this frame; 0: all of it), z the texels either side of a level's seam that are made
	// besides (ComputeCloudShadowSeam; 0: none entered), w how far the wind takes the clouds a frame as the frames
	// usually go (km: a running mean, see CloudShadowFrames). its frame (cloudShadowPlace): xy where the wind has
	// taken the clouds (km along x and z, wrapped by SHADER_TYPES_CLOUD_WEATHER_TILE): the map's texels are the
	// clouds' places, the world's less this; zw how far the levels' middle went in that frame since the last (km).
	// and the levels' middle in that frame (cloudShadowMiddle's xy): the first view's eye's place in the map, where
	// the light's ray from it leaves the layer's base
	alignas(16) FLOAT4(cloudShadow);
	alignas(16) FLOAT4(cloudShadowPlace);
	alignas(16) FLOAT4(cloudShadowMiddle);
	// how far the wind took the clouds this frame (xyz, km: cloudPlace's change), and w whether what keeps them over
	// frames follows it (1: a time lapse's drift, see ComputeCloudsResolve)
	alignas(16) FLOAT4(cloudMotion);
	// the clouds in the environment (SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE): x whether the environment's lookups take
	// them (1: there are clouds, and the map was made), y the texels each way of the blocks a texel of which is made
	// this frame (SHADER_TYPES_CLOUD_ENVIRONMENT_TURN, or fewer where the clouds drift fast; 1: every texel)
	alignas(16) FLOAT4(cloudEnvironment);
	// the clouds' volume (gCloudVolume, see ComputeCloudVolume): xy its levels' middle, the first view's eye's place in the
	// clouds' frame (km, the world's less cloudShadowPlace's xy); zw unused
	alignas(16) FLOAT4(cloudVolume);
};

// the ocean (docs/ocean-plan.md; see ocean.h, ocean.slang): its waves, the sum of SHADER_TYPES_OCEAN_CASCADE_COUNT cascades of a
// spectrum (gOceanSpectrum, made by ComputeOceanSpectrum where its settings change) brought to the frame's time and back from
// wave numbers to the sea each frame (ComputeOceanRows, ComputeOceanColumns), into the cascades' images
// (SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE and after). gOceanData[frame][0]
struct OceanData
{
	// per cascade: its patch's size (m: the sea repeats by it along x and z), and the band of wave numbers it holds (rad/m: from
	// bandLow up to bandHigh): the bands join, the coarsest's from 0, the finest's up to its texels' Nyquist frequency
	alignas(16) FLOAT4(cascadeSizes);
	alignas(16) FLOAT4(bandLow);
	alignas(16) FLOAT4(bandHigh);
	// the wind's sea (JONSWAP, spread by Donelan-Banner's, see OceanSpectrum): xy toward where the wind blows (a unit vector along
	// the world's x and z), z its speed 10 m over the sea (m/s), w the fetch (m: how far it has blown over the sea); windSpectrum:
	// x its energy (JONSWAP's alpha, 0: none), y its peak's angular frequency (rad/s), z its peak's enhancement (gamma), w the
	// water's depth (m; 0: deep, bottomless), which shapes the swell's too
	alignas(16) FLOAT4(wind);
	alignas(16) FLOAT4(windSpectrum);
	// the swell (the waves of a storm far away: a JONSWAP of its own by its height and period, spread by cos^2s, see
	// OceanSwellSpread): xy toward where it travels, z its alpha (0: none), w its peak's angular frequency; swellShape: x its
	// gamma, y its spread's s at the peak (the more, the narrower); and its z the wind's sea's chop (how many times JONSWAP's
	// energy its short waves hold, see OceanChop, ocean::Waves::chop), w unused
	alignas(16) FLOAT4(swell);
	alignas(16) FLOAT4(swellShape);
	// the surface (see OceanPlaceVertex): x the sea level (world space, the scene's units: where the ground plane would be), y the
	// planet's radius (m), which the sea is curved onto about the world's origin, z the slope variance of the waves shorter than
	// the finest cascade's (both ways together, see ocean::UnresolvedSlopeVariance), w how much more of it is along the wind
	// than across it, over the whole (their spread's); per view (to
	// SHADER_TYPES_SPLIT_VIEW_COUNT), its clipmap's finest spacing (m, by its eye's height over the sea); and the water's color
	// (linear, rgb: ocean::WaterColor, by its type, the light it gives back from under the surface as its base color), a how
	// far the light reaches in it (m; ocean::SetSurface): how wide a surface the light seen at a point came in through
	alignas(16) FLOAT4(surface);
	alignas(16) FLOAT4(finestSpacings);
	alignas(16) FLOAT4(water);
	// the water's light by the sun's and the eye's angles (see OceanWaterAngles), per channel as the water's color takes the
	// wavelengths (rgb; 0 where that is none), a unused: pure water's share of its light straight down with the sun overhead
	// (the rest the particles'), and the light scattered many times that a view across the light's way sees besides, over
	// that light (ocean::WaterLightOf)
	alignas(16) FLOAT4(waterPure);
	alignas(16) FLOAT4(waterMany);
	// the time (see OceanPhase): its whole steps of SHADER_TYPES_OCEAN_PERIOD (0 to SHADER_TYPES_OCEAN_TIME_STEPS - 1) and what
	// is left of a step as a share of the period, and how far it went since the last frame (s; 0 where it stands still)
	alignas(4) UINT1(timeSteps);
	alignas(4) FLOAT1(timeRest);
	alignas(4) FLOAT1(timeStep);
	// how far the horizontal displacement goes (Tessendorf's lambda: the crests sharpen, the troughs widen)
	alignas(4) FLOAT1(choppiness);
	// which of each cascade's two displacement images the frame writes (its parity: the other holds the last frame's), and
	// whether the other holds the last frame's (the passes ran then)
	alignas(4) UINT1(parity);
	alignas(4) UINT1(history);
	// the Jacobian under which the surface of a cascade that breaks into foam is a whitecap (its own of its waves longer than
	// the whitecap scale, see OceanWhitecaps), so that their foam covers the sea's share by its wind
	// (ocean::WhitecapThreshold)
	alignas(4) FLOAT1(whitecapThreshold);
	// the foam's steps the frame takes (see ComputeOceanFoamColumns): the first (a whole step of the time, as timeSteps) and
	// how many (at most SHADER_TYPES_OCEAN_FOAM_STEP_COUNT, 0: none), and whether the texels start from none (their steps
	// as yet unknown: the time jumped, or what makes the foam changed); and how long it has been since the last of them (s:
	// the foam's cover is at the frame's time, and the spray's age)
	alignas(4) UINT1(foamFirstStep);
	alignas(4) UINT1(foamStepCount);
	alignas(4) UINT1(foamReset);
	alignas(4) FLOAT1(foamAge);
	// the whitecap scale's wave number (rad/m: 2 pi over the shortest wavelength that breaks into foam, the Ocean section's
	// Whitecap Scale, see ocean::Waves::whitecapScale; on a band's end where it is within a hair of it, ocean::SetWaves): the
	// waves shorter don't
	alignas(4) FLOAT1(whitecapWaveNumber);
	// per cascade that breaks into foam, how long its foam lasts (s: from 1 it fades by 1/e over it, to none 16 s on, see
	// OceanFoamCover): ocean::FoamLife's, ocean::kFoamPeriods of its waves' periods (2 pi over their frequencies' root mean
	// square), so that the larger whitecaps' foam lasts longer; the rest unused
	alignas(16) FLOAT4(foamLives);
	// the bubbles' (see OceanPixel::bubbles): rgb the water's color where they are densest (WaterColor's with their
	// backscattering, ocean::kBubbleBackscattering), a unused
	alignas(16) FLOAT4(bubbleWater);
	// per cascade that breaks into foam, how fast its breaking waves go (m/s: g over their frequencies' root mean square, the
	// phase speed of deep water's waves), which throws their spray (see ComputeOceanSpray); the rest unused
	alignas(16) FLOAT4(breakingSpeeds);
	// the spray (see ComputeOceanSpray): how much (the Ocean section's Spray, ocean::Waves::spray: 0 none), the finest
	// level's cells (m, by the eye's height), and the draw record it is drawn with (see SHADER_TYPES_DRAW_FLAG_SPRAY); and how
	// far the surface goes up or down from its level at most (m: ocean::kSeaHeightDeviations of its height's standard
	// deviation, the wind sea's and the swell's), which bounds where a burst's sprites go (see OceanSprayInView)
	alignas(4) FLOAT1(spray);
	alignas(4) FLOAT1(sprayCell);
	alignas(4) UINT1(sprayRecord);
	alignas(4) FLOAT1(seaHeight);
	// the variance of the horizontal displacement's divergence of the waves too short to break (shorter than the whitecap
	// scale, but the finest cascade's: the choppiness squared times their slopes', ocean::ShorterDivergence), which gather the
	// foam on their crests (see kOceanFoamCrests)
	alignas(4) FLOAT1(shorterDivergence);
	// the spray's look (the Ocean section's, ocean::Waves'): how high its bursts are thrown (a factor of kOceanSprayLift), and
	// its froth, the mounds of white water on the breakers (see kOceanSprayBillowSprites): how many (a factor of
	// kOceanSprayBillowDensity; 0 none) and how large (a factor of kOceanSprayBillowRadius); and how far from the first
	// view's eye it is drawn (m: fading out over the outer half of it, see OceanSprayVertex)
	alignas(4) FLOAT1(sprayHeight);
	alignas(4) FLOAT1(froth);
	alignas(4) FLOAT1(frothSize);
	alignas(4) FLOAT1(sprayDistance);
	// the foam the breakers leave behind, their wake's dense foam, its lace and its streaks (see OceanPixelAt, OceanLace): how
	// much of it (a factor of their shares of the surface, the wake's at most whole: 0 none, the whitecaps alone), how soft
	// the lace's and the streaks' threads are (a factor of kOceanLaceSoftness and kOceanStreakBlur: 0 distinct) and how much
	// they curl (a factor of their bends and of the streaks' meander: 0 straight)
	alignas(4) FLOAT1(foamTrails);
	alignas(4) FLOAT1(foamTrailBlur);
	alignas(4) FLOAT1(foamTrailCurl);
	// the breakers' lead (s; the Ocean section's, ocean::Waves'): the foam of each cascade that breaks, and the spray's
	// bursts, are drawn the way its breaking waves go in this time (breakingSpeeds) downwind of where its texels hold them
	// (see OceanPixelAt, OceanSprayBurstAt): on the front of the wave that broke, which has moved on since; under 0 behind
	alignas(4) FLOAT1(breakLead);
	// the least of the foam the breakers leave behind that is drawn out along the wind, whatever it blows (0 to 1; the Ocean
	// section's, ocean::Waves'): OceanFoamDrawn's floor, so that a light wind's sea has streaks where asked. 0: the wind's
	alignas(4) FLOAT1(foamTrailStreaks);
	// the frames the sea's path traced reference has accumulated in its image (SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE, see
	// ComputeOceanReference): those it has shown in a row with the sea as it is (its settings and its time), 0 the first
	alignas(4) UINT1(referenceFrameCount);
	// the whole sea's slopes' variance along a direction (half the whole: ocean::SlopeVariance, the spectrum's as the
	// cascades hold it and the shorter waves'): the sea's own shadow on its glitter, a light's share of a pixel's facets
	// by all the sea's waves and not its lobe's alone (BaseLobe)
	alignas(4) FLOAT1(slopeVariance);
	// 1 where the scene stands on the sea (else this is all none): what is under its level takes the light under the
	// surface (LightWater)
	alignas(4) UINT1(present);
	// the Ocean Light volume (see SHADER_TYPES_OCEAN_LIGHT_SIZE, LightWater): the gLights index of the directional light it
	// holds the beam of (SHADER_TYPES_NO_SHADOW: none made, the mean everywhere)
	alignas(4) UINT1(light);
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2);
	alignas(4) UINT1(padding3);
	alignas(4) UINT1(padding4);
	alignas(4) UINT1(padding5); // to the next 16 byte aligned field, explicit (see the top of the file)
	// a texel's place is sheared along the light refracted at the mean surface: a point's is where that light down to it
	// left the mean level (lightShear's xy how far across that light goes for a meter down; zw unused)
	alignas(16) FLOAT4(lightShear);
	// each level, the finest first (see SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT): its slices' corner (xy, m across the sea),
	// its texels' spacing (z, m) and its last slice's depth (w, m under the mean level); its first slice a texel under the
	// mean level, the slices between closer together near the surface, by the square of their index
	alignas(16) FLOAT4_ARRAY(lightLevels, SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT);
	// each slice's blur, by level (see ComputeOceanLightBlurX, ocean::SetLight): the beam's two parts' Gaussians' standard
	// deviations (texels; x the sharp part's, y the halo's), and the sharp part's share of the beam (z; w unused). the sharp
	// part is the light no particle scattered, spread by the light's disk alone; the halo the light the particles sent on
	// within their forward cone, which stays in the beam (OceanSeenOptics), spread by that too
	alignas(16) FLOAT4_ARRAY(lightBlurs, SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT * SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT);
	// where its beams' ways are traced through the scene's structures (see ComputeOceanLightGrid): the model's bounds
	// (xyz, world units), the rays traced at all (casterMin's w: 1, where the model has them; 0 none) and through what
	// moves too (casterMax's w: 1)
	alignas(16) FLOAT4(lightCasterMin);
	alignas(16) FLOAT4(lightCasterMax);
	// the water's optics at each of its type's wavelengths (see SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT, ocean::WaterOpticsAt),
	// for the reference's paths through it: x its attenuation (1/m: its absorption and its scattering), y its albedo (the
	// scattering's share of that), z pure water's share of the scattering (the rest the particles'), w unused; and the
	// wavelength's share of red, green and blue (rgb: a spectrum at those wavelengths made linear sRGB, a flat one white)
	alignas(16) FLOAT4_ARRAY(waterOptics, SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT);
	alignas(16) FLOAT4_ARRAY(waterRgb, SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT);
};

// a burst of the spray as ComputeOceanSpray leaves it for its draw (see OceanSprayVertex): the point of the surface it left,
// where that is now (world space), how long ago it began (s), its sprites' mean launch (m/s, along the world's axes) and its
// slot's cell (m: how densely the bursts lie), its drops' light toward the eye through the air (per its coverage), its
// coverage (a half float, the low bits) and its hash (the high: its sprites' own), and the light of the foam there, as seen
// through the air (a clump's as it falls into it, see kOceanSprayFoamLight)
struct OceanSprayBurst
{
	alignas(16) FLOAT3(position);
	alignas(4) FLOAT1(age);
	alignas(16) FLOAT3(launch);
	alignas(4) FLOAT1(cell);
	alignas(16) FLOAT3(light);
	alignas(4) UINT1(coverageHash);
	alignas(16) FLOAT3(settled);
	alignas(4) UINT1(padding0);
};

// a view's camera's lens (the camera popup > Lens, see gfx/lens.h: a prescription, from which the cpu derives this each
// frame for the aperture the camera exposes with): what the Lens pass (ComputeLens, lens.slang) makes of the view's part
// of the frame at the output's size, between the frame's reconstruction and the final pass. gLensData[frame][view], a
// view of the split screen each (SHADER_TYPES_SPLIT_VIEW_COUNT); the passes run where any view's lens wants them, and
// pass through the views whose lens doesn't (see PushConstants::lens)
#define SHADER_TYPES_LENS_VIGNETTING_COUNT 32u
// an anamorphic lens's streaks at most: its cylinders' surfaces' pairs (four surfaces, six pairs)
#define SHADER_TYPES_LENS_STREAK_COUNT 6u
struct LensData
{
	// the vignetting over the field: the light a point gets as a share of the axis's, at SHADER_TYPES_LENS_VIGNETTING_COUNT
	// field angles from the axis to fieldAngle (the view's corner's), 4 a float4
	alignas(16) FLOAT4(vignetting[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	// the cat's eye at the same field angles (see lens::Appearance::catEye: the bokeh's clipping disk's distance from
	// the pupil's, in radii, pointing to the center)
	alignas(16) FLOAT4(catEye[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	// the bokeh's radial profile at SHADER_TYPES_LENS_VIGNETTING_COUNT radii from a circle's center to its edge, for a
	// point nearer than the focus and one farther (see lens::Appearance::bokehNear: the spherical aberration's bright
	// rim or soft edge), at the reference circle's radius (bokehReference, mm; larger circles tend to uniform)
	alignas(16) FLOAT4(bokehNear[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	alignas(16) FLOAT4(bokehFar[SHADER_TYPES_LENS_VIGNETTING_COUNT / 4]);
	// an anamorphic lens's streaks (see lens::Streak, ComputeStarburst): per pair of its cylinders' surfaces, rgb the
	// reflectances' product, w the line's half length across the sensor (mm); streakCount of them
	alignas(16) FLOAT4(streaks[SHADER_TYPES_LENS_STREAK_COUNT]);
	alignas(4) FLOAT1(bokehReference);
	alignas(4) FLOAT1(fieldAngle); // radians
	alignas(4) FLOAT1(focalLength); // mm
	alignas(4) FLOAT1(halfDiagonal); // mm: the sensor's, what the view's corner is from its center
	// the lateral chromatic aberration: the red and the blue images' heights over the green's
	alignas(4) FLOAT1(redScale);
	alignas(4) FLOAT1(blueScale);
	// the distortion: the third order coefficient in the image's radius over the half diagonal (negative: barrel), and the
	// margin the frame is rendered wider by so that nothing the lens's image reads is outside it (1 - the coefficient where
	// negative, over the least of the color scales; see Views::SetLens)
	alignas(4) FLOAT1(distortion);
	alignas(4) FLOAT1(margin);
	alignas(4) FLOAT1(transmittance); // on the axis
	alignas(4) FLOAT1(squeeze); // anamorphic: the horizontal squeeze, 1 spherical
	alignas(4) UINT1(enabled); // 0: the pinhole, the Lens pass doesn't run
	alignas(4) UINT1(bladeCount); // the aperture's blades (its polygon: the ghosts' shape, the starburst's streaks)
	// the glare (see the Bloom, Flare Sources and Flare passes): the view's ghosts this frame (LensGhost: gLensGhosts[frame]
	// from the view times SHADER_TYPES_LENS_GHOST_COUNT), the share of the light the lens veils over the view (the
	// bloom's), the entrance pupil's radius at the aperture (mm), the stop's radius (mm, the blades' polygon's apothem),
	// the first surface's clear radius (mm) and the gains the
	// sources are worth drawing by (see ComputeFlareSources: the brightest ghost's irradiance over a source's, the
	// starburst's at a millimeter)
	alignas(4) UINT1(ghostCount);
	alignas(4) FLOAT1(glare);
	alignas(4) FLOAT1(pupilRadius);
	alignas(4) FLOAT1(stopRadius);
	alignas(4) FLOAT1(entranceRadius);
	alignas(4) FLOAT1(ghostGain);
	alignas(4) FLOAT1(starGain);
	alignas(4) UINT1(flares); // whether the sources' ghosts and starbursts are drawn (the camera popup > Lens Glare)
	// the depth of field (see the DOF passes, dof.slang): whether it is drawn (a real lens's), the distance focused at
	// (mm, along the view), the aperture's diameter (mm: the focal length over the f-number), and how far the red's and
	// the blue's focal lengths are from the green's (mm: the longitudinal chromatic aberration, their circles of
	// confusion that much of the aperture's diameter over the focal length apart)
	alignas(4) UINT1(dof);
	alignas(4) FLOAT1(focusDistance);
	alignas(4) FLOAT1(apertureDiameter);
	alignas(4) FLOAT1(focusShiftRed);
	alignas(4) FLOAT1(focusShiftBlue);
	// the motion blur (see motionblur.slang): whether it is drawn, and the shutter's share of the frame's time (how far
	// along a frame's motion the shutter was open); and the sensor's grain (see SharpenLens): whether it is drawn, the
	// relative noise of a white pixel at the ISO (shot noise: the square root of the photons a full well holds at ISO
	// 100 over the ISO's gain), and the frame the noise is drawn for
	alignas(4) UINT1(motionBlur);
	alignas(4) FLOAT1(shutterShare);
	alignas(4) UINT1(grain);
	alignas(4) FLOAT1(grainNoise);
	alignas(4) UINT1(grainFrame);
	// the aperture stop's radius wide open (mm): the barrel's round opening, which the blades' polygon (stopRadius its
	// apothem) is cut by. wide open the blades are retracted behind it, so the aperture is round (no straight edges: no
	// starburst, round bokeh and ghosts), and a little stopped down the polygon's corners are still cut off
	alignas(4) FLOAT1(openRadius);
	alignas(4) UINT1(streakCount);
	alignas(4) UINT1(padding2);
	alignas(4) UINT1(padding3);
	alignas(4) UINT1(padding4);
	alignas(4) UINT1(padding5);
};
// the motion blur's longest blur, in the output's pixels, and its tiles' size
#define SHADER_TYPES_MOTION_BLUR_MAX 64.0
#define SHADER_TYPES_MOTION_BLUR_TILE_SIZE 16u
// the depth of field's circle of confusion's radius at most, in the output's pixels, and its tiles' size (the gather's reach is
// the tile's and its neighbors' largest circle)
#define SHADER_TYPES_DOF_MAX_COC 48.0
#define SHADER_TYPES_DOF_TILE_SIZE 16u

// a ghost of the lens (see lens::Ghost): a pair of its surfaces reflecting a ray back and forward again, as an affine map
// of the entrance onto the sensor per channel (red, green, blue: a wavelength each), a ray entering at a height y with
// the source's angle t landing at a y + b t, and crossing the aperture stop's plane first at as y + bs t
struct LensGhost
{
	alignas(16) FLOAT4(sensor[3]); // per channel: a, b, as, bs
	alignas(16) FLOAT4(reflectance); // rgb: the two surfaces' reflectances' product per channel; w unused
};
// a lens's ghosts at most: its glass-air surfaces' pairs, n (n - 1) / 2, so 16 such surfaces (64 held 12 at most, and the
// 35 mm f/1.4's 12 make 66: an assert, the user's, 2026-11-06; assettest's lens check holds every lens to it)
#define SHADER_TYPES_LENS_GHOST_COUNT 120u

// a source of glare the frame holds (see ComputeFlareSources: a bright compact blob, the sun's disk, a lamp's bulb, a
// glint), which the Flare pass draws the ghosts and the starburst's far field of (its near field is every pixel's, see
// ComputeStarburst): where it is on the sensor (mm from its view's center, across over an anamorphic lens's squeeze),
// its light at the lens (rgb: radiance times solid angle, the renderer's units), the view's exposure and viewport (the
// output's pixels), and its strength (w: fading in over the frames it is found again, out over those it isn't, see
// ComputeFlareTrack), and the view it is in (whose lens draws it). gLensSources holds the frames' lists by parity,
// SHADER_TYPES_LENS_SOURCE_COUNT each (the sources tracked from frame to frame, the brightest of every view whose lens
// has glare), then the frame's candidates, SHADER_TYPES_LENS_CANDIDATE_COUNT, counted in gLensSourceCount's first three
// words
struct LensSource
{
	alignas(16) FLOAT4(position); // xy mm; z the exposure; w the strength, 0 to 1
	alignas(16) FLOAT4(flux); // rgb; w the radius of its disk on the sensor (mm, see ComputeFlareSize)
	alignas(16) FLOAT4(viewport);
	// the point of the world it is at (homogeneous: the depth under it, w 0 a direction where it is the sky), which
	// ComputeFlareTrack projects each frame to find it again wherever the camera has turned or moved
	alignas(16) FLOAT4(world);
	alignas(16) UINT1(view);
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2);
};
#define SHADER_TYPES_LENS_SOURCE_COUNT 16u
#define SHADER_TYPES_LENS_CANDIDATE_COUNT 64u
#define SHADER_TYPES_LENS_SOURCE_CANDIDATES 2u // the count's word, and the candidates' first at twice the source count
#define SHADER_TYPES_LENS_SOURCE_BUFFER_COUNT (2u * SHADER_TYPES_LENS_SOURCE_COUNT + SHADER_TYPES_LENS_CANDIDATE_COUNT)
// the starburst's near field (see ComputeStarburst): every pixel's spikes gathered at half the output's size as far as
// this many half texels, in tiles of this many half texels each way (their brightest, which bounds the reach); the
// sources' sprites draw the far field, crossfaded over the reach's second half
#define SHADER_TYPES_STAR_REACH 32u
#define SHADER_TYPES_STAR_TILE_SIZE 16u

// the Flare layout's push constants (flare.slang): the frame index, the most ghosts of the views' lenses (an instance per
// source and ghost, then one per source for its starburst; a source's view's lens may have fewer) and the output's size
// in pixels
struct FlareConstants
{
	alignas(4) UINT1(frame);
	alignas(4) UINT1(ghostCount);
	alignas(4) UINT1(width);
	alignas(4) UINT1(height);
};

// the bloom's chain's levels (SHADER_TYPES_BLOOM_TEXTURE), each a storage image of gBloomLevels
#define SHADER_TYPES_BLOOM_LEVEL_COUNT 6u
#define SHADER_TYPES_STREAK_SCAN_THREAD_COUNT 256u // a row's group's threads, each a run of the row

// the environment's prefiltering kernels (the Environment layout, environment.slang): the roughness of the level written,
// and the source's mip count (its pyramid, down to 8 texels wide)
struct EnvironmentFilterConstants
{
	alignas(4) FLOAT1(roughness);
	alignas(4) UINT1(sourceLevelCount);
	alignas(4) UINT1(light); // which light the sky's view is drawn for (EnvironmentSkyView): 0 the sun, 1 the moon
	alignas(4) UINT1(padding1);
};

// the ui's draws (the ImGui layout, imgui.slang, see gfx::ImGuiRenderer): imgui's coordinates to clip space (scale, then
// translate), the frame slot whose vertices are drawn, the draw's texture (its slot of gImGuiTextures) and its first vertex
// (added to the indices: the draws' vertex offset is 0, so that SV_VertexID is the index on every backend)
#define SHADER_TYPES_IMGUI_TEXTURE_COUNT 256u
// imgui's vertex (ImDrawVert) as gImGuiVertices holds it, in 32 bit words: the position (2 floats), the texture
// coordinates (2 floats) and the color (8 bits a channel, each at its shift), checked against imgui's at compile time
// (see imguirenderer.cpp), so that a change of imgui's layout (IMGUI_OVERRIDE_DRAWVERT_STRUCT_LAYOUT, or
// IMGUI_USE_BGRA_PACKED_COLOR's channels) fails the build rather than drawing garbage
#define SHADER_TYPES_IMGUI_VERTEX_WORD_COUNT 5u
#define SHADER_TYPES_IMGUI_VERTEX_POSITION_WORD 0u
#define SHADER_TYPES_IMGUI_VERTEX_UV_WORD 2u
#define SHADER_TYPES_IMGUI_VERTEX_COLOR_WORD 4u
#define SHADER_TYPES_IMGUI_COLOR_R_SHIFT 0u
#define SHADER_TYPES_IMGUI_COLOR_G_SHIFT 8u
#define SHADER_TYPES_IMGUI_COLOR_B_SHIFT 16u
#define SHADER_TYPES_IMGUI_COLOR_A_SHIFT 24u
struct ImGuiConstants
{
	alignas(8) FLOAT2(scale);
	alignas(8) FLOAT2(translate);
	alignas(4) UINT1(frame);
	alignas(4) UINT1(texture);
	alignas(4) UINT1(vertexBase);
	alignas(4) UINT1(padding0);
};

struct OitNode
{
	alignas(4) UINT1(color); // rgb times alpha, as R11G11B10 floats (r in the low bits)
	// alpha as 8 bit unorm in the high bits, below it the distance in 24 bits: the depth's float bits (reversed, 1 near and
	// 0 far) taken from the near plane's, the top 24 of their 30, 0 near and growing farther, as precise far away as near
	alignas(4) UINT1(alphaDepth);
	alignas(4) UINT1(next); // the pixel's next node, or SHADER_TYPES_OIT_NONE
};

struct LightData
{
	alignas(16) FLOAT4(positionRange); // xyz: where it is (point, spot). w: its range, 0 for none (inverse square falloff)
	alignas(16) FLOAT4(direction); // xyz: where it shines (directional, spot), unit length
	// rgb: its color times its intensity, in lux (directional) or candela (point, spot). linear
	alignas(16) FLOAT4(intensity);
	// spot: the cone's attenuation, saturate(dot(direction, -l) * x + y)^2. type: SHADER_TYPES_LIGHT_TYPE_*
	alignas(4) FLOAT1(spotScale);
	alignas(4) FLOAT1(spotOffset);
	alignas(4) UINT1(type);
	// how big it is, for its shadows' penumbrae: a directional light's angular radius (radians: the sun's 0.00465), a
	// point or spot light's radius (world units, of the sphere it emits from); 0 for a punctual one (hard shadows)
	alignas(4) FLOAT1(size);
};

// the frame's traced shadows (gShadowTrace[frame]): the light (gLights) each slot traces, SHADER_TYPES_NO_SHADOW for none;
// whether the moving BVH is traced too (gBvhMovingNodes, see gfx::bvh::Moving); and whether the shadow atlas decides
// the pixels it is sure of (see ShadowMapClassify), else every pixel is traced
struct ShadowTraceData
{
	alignas(16) UINT4(lights);
	alignas(4) UINT1(movingBvh);
	alignas(4) UINT1(mapped);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2);
	// what casts shadows: the model's bounds, not the ground plane under it (see FrameInputs::casterBounds). a point no
	// shadow view holds is lit where its way to the light misses them, no ray traced (see ShadowMapClassify)
	alignas(16) FLOAT4(casterMin);
	alignas(16) FLOAT4(casterMax);
};

// emissive surfaces as lights (see gfx/emitters.h, emitters.slang): the installed model's emissive triangles that don't
// move, in world space (gEmitters), whose points the main pass's pixels and the indirect lighting's voxels sample for the
// light they give, picked through a tree of them (gEmitterTree, see EmitterNode) by how much each part of it may give
// the point, resampled (RIS, and ReSTIR's reuse) and shadowed by rays through the BVHs; the rays of the indirect lighting
// then take only the light what they meet reflects (their emission is what the emitters light)
struct EmitterTriangle
{
	alignas(16) FLOAT4(corner); // xyz: its first corner; w: its material (gMaterialData), as uint bits
	alignas(16) FLOAT4(edge1); // xyz: its second corner less the first; w: its first index (gIndexBuffer), as uint bits
	alignas(16) FLOAT4(edge2); // xyz: its third corner less the first (cross(edge1, edge2) faces its front); w: SHADER_TYPES_EMITTER_FLAG_*
};
#define SHADER_TYPES_EMITTER_FLAG_DOUBLE_SIDED 1u // it emits from both sides
// of a mirroring instance: its edges are swapped (so that their cross product faces its front), and so are the texture
// coordinates' corners its barycentrics weigh
#define SHADER_TYPES_EMITTER_FLAG_MIRRORED 2u

// a node of the tree over the emitter triangles (a light BVH, as pbrt's BVHLightSampler: Conty Estevez and Kulla's
// light tree), depth first: its first child right after it. what it holds is bounded by a box, a cone of the directions
// its triangles face (an axis and the cosine of its half angle; both ways if any is double sided) and their power (area
// times the luminance of their emission factor), which bound how much it may light a point (see EmitterImportance)
struct EmitterNode
{
	alignas(16) FLOAT4(low); // xyz: its box's low corner; w: its power
	alignas(16) FLOAT4(high); // xyz: its box's high corner; w: the cosine of its cone's half angle
	// xyz: its cone's axis; w: SHADER_TYPES_EMITTER_NODE_* bits, and below them its second child's node or, a leaf, its triangle
	alignas(16) FLOAT4(axis);
};
#define SHADER_TYPES_EMITTER_NODE_LEAF 0x80000000u
#define SHADER_TYPES_EMITTER_NODE_DOUBLE_SIDED 0x40000000u
#define SHADER_TYPES_EMITTER_NODE_INDEX_MASK 0x3fffffffu
// the deepest a leaf is (the shaders' walk down to one stops there)
#define SHADER_TYPES_EMITTER_NODE_DEPTH_MOST 64u

// the threads of a traced pixel's group in the Emitter New pass, each a sample (see ComputeEmitterNew)
#define SHADER_TYPES_EMITTER_NEW_THREAD_COUNT 16u

// the frame's emitters (gEmitterData[frame])
struct EmitterData
{
	// the triangles in gEmitters: 0 where emissive surfaces aren't lights (none, or View > Rendering Features > Global Illumination... > Emissive Lights off), and then
	// the indirect lighting's rays take the emission of what they meet
	alignas(4) UINT1(count);
	// the candidates a traced pixel resamples each frame (SPEEDO_EMITTER_CANDIDATE_COUNT), and a voxel's for each of
	// its samples (SPEEDO_EMITTER_VOXEL_CANDIDATE_COUNT, SPEEDO_EMITTER_VOXEL_SAMPLE_COUNT)
	alignas(4) UINT1(candidateCount);
	alignas(4) UINT1(voxelCandidateCount);
	alignas(4) UINT1(voxelSampleCount);
	// the frames the passes have run: the parity of the reservoirs' and the history's halves, and the candidates' seeds
	alignas(4) UINT1(frame);
	// whether the reservoirs reuse the last frame's where its pixels saw the same surface (0 where there are none yet:
	// the first frame, a resize; and by default: SPEEDO_EMITTER_REUSE=1 for both reuses, see ComputeEmitterSample), how
	// much the last frame's count for at most (in this frame's candidates), and how many traced pixels around each
	// reuses, and how far (in traced pixels)
	alignas(4) UINT1(temporalReuse);
	alignas(4) FLOAT1(historyCap);
	alignas(4) UINT1(spatialCount);
	alignas(4) FLOAT1(spatialRadius);
	// the frame's weight in the accumulation over frames (1 where there is no history yet; 1 over
	// SPEEDO_EMITTER_HISTORY_FRAME_COUNT), and its least while the view is still, where nothing may change the emitters'
	// light (1 over SPEEDO_EMITTER_STILL_FRAME_COUNT; the blend where the model moves: see ComputeEmitterTemporal)
	alignas(4) FLOAT1(blend);
	alignas(4) FLOAT1(stillBlend);
	// whether the shadow rays trace what moves too (gBvhMovingNodes), and the debug views': 1 the rays alone, unfiltered, 2
	// the reference (see SHADER_TYPES_DEBUG_VIEW_EMITTERS_RAW)
	alignas(4) UINT1(movingBvh);
	alignas(4) UINT1(raw);
	// how far the filter reaches along rows and columns, in pixels (SPEEDO_EMITTER_FILTER_REACH, see EmitterFilter)
	alignas(4) UINT1(filterReach);
	// the traced pixels: every stride-th each way (SPEEDO_EMITTER_STRIDE)
	alignas(4) UINT1(stride);
	// the light below which a point's shadow ray is traced by chance, as the frame shows it (a white surface's irradiance
	// over pi, times the exposure; SPEEDO_EMITTER_ROULETTE, 0 for every ray: see ComputeEmitterShade)
	alignas(4) FLOAT1(roulette);
	// how many frames a point found visible stays so without another ray while the camera doesn't move
	// (SPEEDO_EMITTER_VISIBILITY_FRAME_COUNT; fewer where something moves, which may come between: see ComputeEmitterShade)
	alignas(4) UINT1(visibilityFrameCount);
	// how many samples a newly seen traced pixel's light is the mean of in its first frame
	// (SPEEDO_EMITTER_NEW_SAMPLE_COUNT; 1 for one, as every other pixel's: see ComputeEmitterNew, EmitterNew), and the
	// candidates each of them resamples (SPEEDO_EMITTER_NEW_CANDIDATE_COUNT)
	alignas(4) UINT1(newSampleCount);
	alignas(4) UINT1(newCandidateCount);
	// the emitters' caustics (see ComputeEmitterCaustics): the photons traced from them each frame toward the glass
	// (SPEEDO_EMITTER_CAUSTIC_PHOTON_COUNT; 0 where there are none: no solid glass, View > Rendering Features > Caustics
	// off), and a sphere about the glass (xyz its center, w its radius) they are aimed at. while they are
	// traced, the emitters' shadow rays stop at solid glass that gathers light (see EmitterGatheredByGlass), whose light arrives as theirs
	alignas(4) UINT1(causticPhotonCount);
	alignas(16) FLOAT4(glass); // (at 80 bytes: no padding before it, whatever the layout's rules)
	// the photons' cells (gEmitterCausticCells, see EmitterCausticCellFind): how many the table holds (a power of two, by
	// the frame's size), what a unit of their sums is (SHADER_TYPES_EMITTER_CAUSTIC_FIXED_POINT_SCALE times the first
	// view's exposure when they were emptied: the irradiance over pi as the frame showed it then), and the frames a cell's
	// light is the mean of at most (SPEEDO_EMITTER_CAUSTIC_FRAME_COUNT; the history's where the model moves)
	alignas(4) UINT1(causticCellCount);
	alignas(4) FLOAT1(causticUnit);
	alignas(4) UINT1(causticFrameCap);
	alignas(4) UINT1(padding0);
};
// the emitters' caustics' light in the world (gEmitterCausticCells, see EmitterCausticCellFind): a hash table of cells
// (EmitterData::causticCellCount), each of SHADER_TYPES_EMITTER_CAUSTIC_CELL_WORD_COUNT words, the light of the photons
// that landed in it since it was made, in units of EmitterData::causticUnit (the irradiance over pi times an exposure in
// 1 / SHADER_TYPES_EMITTER_CAUSTIC_FIXED_POINT_SCALE), which the frame's pixels (the Emitter Caustic Light pass, into
// SHADER_TYPES_EMITTER_CAUSTIC_TEXTURE) and the traced hits the screen hides (TracedEmitterHidden) take
#define SHADER_TYPES_EMITTER_CAUSTIC_FIXED_POINT_SCALE 4096.0
#define SHADER_TYPES_EMITTER_CAUSTIC_CELL_WORD_COUNT 8u
// how many of the table's cells the Emitter Caustic Cells pass looks after each frame (1 in that many: see
// ComputeEmitterCausticCells)
#define SHADER_TYPES_EMITTER_CAUSTIC_CELL_SLICE_COUNT 64u

// a view a light's shadow is drawn from: world to clip space (depth reversed, 1 at its near plane to 0 at its far), drawn
// in a tile of the atlas
struct ShadowData
{
	alignas(16) FLOAT4X4(viewProjection);
	alignas(16) FLOAT4X4(inverseViewProjection); // where the caustics' photons start (see ComputeCaustics)
	alignas(16) FLOAT4(atlasRect); // xy: the tile's corner in the atlas, zw: its size (texture coordinates)
	// x: a texel's size in world units (orthographic), or per unit of distance from the light (perspective). y: 1 for a
	// perspective view, else 0. zw: its near and far planes (what its depths 1 and 0 are, along its view)
	alignas(16) FLOAT4(params);
	// x: the first of its light's views (a directional light's cascades, a point light's faces), y: their count, zw: 0. the
	// caustics' photons pass from one of them to another (see ComputeCaustics)
	alignas(16) UINT4(lightViews);
};

// clustered lighting: each view's frustum is a grid of clusters, SHADER_TYPES_CLUSTER_TILES_X by _Y tiles of the screen
// (by normalized device coordinates) and SHADER_TYPES_CLUSTER_SLICES slices of depth (logarithmic, see ClusterView), each
// with the lights that may reach it: gClusters[frame][view * SHADER_TYPES_CLUSTER_COUNT + cluster] is its first index
// into gClusterLights[frame] and its count, planned on the cpu each frame (see gfx/clusters.h). a fragment loops over
// its cluster's lights only, or over all of gLights where its view has no clusters (ClusterView::enabled 0)
#define SHADER_TYPES_CLUSTER_TILES_X 16u
#define SHADER_TYPES_CLUSTER_TILES_Y 9u
#define SHADER_TYPES_CLUSTER_SLICES 24u
#define SHADER_TYPES_CLUSTER_COUNT (SHADER_TYPES_CLUSTER_TILES_X * SHADER_TYPES_CLUSTER_TILES_Y * SHADER_TYPES_CLUSTER_SLICES)
// the light indices gClusterLights holds per frame (past them, the views loop over all lights)
#define SHADER_TYPES_CLUSTER_LIGHT_INDEX_COUNT (1u << 18)

// a frosted panel of the ui (gUiBlurRects[frame], PushConstants::uiBlurRectCount of them): where the output's backdrop is
// blurred, a rectangle with rounded corners in pixels of the output. the UI Blur passes run a thread per pixel of each
// (ComputeUiBlurX over it and the blur's reach above and below, ComputeUiBlurY over it), from its first thread
struct UiBlurRect
{
	alignas(16) FLOAT4(rect); // xy: its top left corner, zw: its bottom right (exclusive), in pixels
	alignas(4) FLOAT1(radius); // its corners' radius, in pixels
	alignas(4) UINT1(firstThreadX); // ascending with the panels: each panel's threads follow the one's before
	alignas(4) UINT1(firstThreadY);
	alignas(4) FLOAT1(opacity); // how much of the blur shows (the ui fading, see platform::ImGuiLayer::Fade)
};

// how a view's clusters cut its frustum (gClusterViews[frame][view])
struct ClusterView
{
	// xyz: the view's forward direction (unit length), w: so that dot(xyz, p) + w is a point's distance from the near
	// plane, which is sliced as floor(log2(1 + distance * depthInverseUnit) * depthScale)
	alignas(16) FLOAT4(depthPlane);
	alignas(4) FLOAT1(depthInverseUnit);
	alignas(4) FLOAT1(depthScale);
	alignas(4) UINT1(enabled); // 0: no clusters (the view loops over all lights)
	alignas(4) UINT1(padding);
};

#define SHADER_TYPES_TEXTURE_VIEW_INDEX_BITS 12u
#define SHADER_TYPES_TEXTURE_VIEW_COUNT (1u << SHADER_TYPES_TEXTURE_VIEW_INDEX_BITS)

// a texture as a material samples it (see gfx::TextureRef): gTextures[textureId] with gSamplers[samplerId], at its
// texcoord set (texCoord01.xy or .zw) transformed: (u', v') = (dot(uTransform.xyz, (u, v, 1)), dot(vTransform.xyz, (u, v, 1)))
// a normal map whose y points up the image (a KTX2 file's, kept as it is: see gfx::image::Image::normalYUp), which the
// shader flips to the renderer's convention (y down the image, as sampled)
#define SHADER_TYPES_TEXTURE_VIEW_FLAG_NORMAL_Y_UP 1u

struct TextureView
{
	alignas(16) FLOAT4(uTransform);
	alignas(16) FLOAT4(vTransform);
	alignas(4) UINT1(textureId);
	alignas(4) UINT1(samplerId);
	alignas(4) UINT1(texCoordSet); // 0 or 1
	alignas(4) UINT1(flags); // SHADER_TYPES_TEXTURE_VIEW_FLAG_*
};

// which of a material's textures it has, each sampled through its view (an index into gTextureViews)
// layer groups a graphics pipeline can be specialized without (the shaders' specialization constant 0, kSkippedLayers):
// their code compiles away. the extended layers: clearcoat, sheen, transmission (and volume and dispersion), anisotropy,
// iridescence and diffuse transmission. the glass: what the traced reflections do where they meet a transmissive surface
// (see TracedRadiance), which the Reflection Trace pass's kernel is specialized without where the model has none (its
// code alone, never run there, took MetalRoughSpheresNoTextures' Main Visibility from 0.382 ms to 0.416 when the
// visibility buffer's kernel traced)
#define SHADER_TYPES_LAYERS_EXTENDED 1u
#define SHADER_TYPES_LAYERS_GLASS 2u
// and what a frame as it is set leaves unused, which the kernels and pipelines that carry its code are specialized
// without where the format has specialization constants (rhi::DeviceLimits::specializationConstants; Skipped): the
// code is there, never run, and costs by its size. the world cache's lookups, where it is off (GiWorldFaces: the main
// pass's shading and the indirect lighting's resolve); the debug views, where none is shown (DebugView: the main pass's
// shading); and the emissive surfaces as lights, where none lights the scene (EmittersLight: the resolve). hard wired
// in copies of the shaders, at 2560x1440 balanced: without the world cache's, Bistro's frame 21.69 to
// 21.41 ms (Main Visibility 1.37 to 1.19, GI 3.36 to 3.31) and Sponza's 7.46 to 7.25; without the debug views', 21.29
// (Main Visibility 1.21, Main Transmissive 5.82 to 5.67) and 7.29; without the emitters', Sponza's GI 2.27 to 2.16.
// not worth a group, the same way: the voxels' walk where the rays trace the triangles (the frames the same, Bistro's
// Reflection Trace 0.18 ms slower for it), what moves where nothing does (0.08 ms of Bistro's frame, none of
// Sponza's), the emitters' caustics (none)
#define SHADER_TYPES_LAYERS_WORLD 4u
#define SHADER_TYPES_LAYERS_DEBUG 8u
#define SHADER_TYPES_LAYERS_EMITTERS 16u
// and the tests a ray's hit makes to choose the voxel that stands for it (GiHitVoxel's kGiHitTest bits, in their
// order): a kernel's pipeline specialized without one has none of its code, whatever its calls ask for. which a
// kernel does without is the renderer's choice per kernel (Renderer::myGiHitSkipped and its like), none by default
#define SHADER_TYPES_LAYERS_HIT_FAR_SIDE 32u
#define SHADER_TYPES_LAYERS_HIT_APART 64u
#define SHADER_TYPES_LAYERS_HIT_BESIDE 128u
#define SHADER_TYPES_LAYERS_HIT_COARSER 256u
// and a traced path's light samples at its lobes (TracedPath: the emitters' highlights at each metal it went on off and at
// what it met, by the balance heuristic against its own hits), which the fragments' pipelines are specialized without
// where no refraction goes on off a metal (Scene::Settings::refractionMetalBounceCount 0, the default): their paths'
// last hits take a light sample of their own then (TracedHitRadiance), their bounces none. the loop's code alone, run or
// not, took glass-of-water's Main Transmissive from 11.6 to 13.3 ms at 1440p
#define SHADER_TYPES_LAYERS_PATH_SAMPLES 512u
// and the reflections a path takes at every glass surface it goes into (TracedPath, SHADER_TYPES_TRACED_GLASS_REFLECTIONS),
// which the fragments' pipelines and the Reflection Trace pass's kernel are specialized without where they are off (the
// default): a ray and what shades its hit, in the loop over the surfaces
#define SHADER_TYPES_LAYERS_GLASS_REFLECTIONS 1024u
// and the clouds' lookups (the environment's radiance, irradiance and mean through their map, the lights through their
// shadow, what follows it: EnvironmentRadiance, EnvironmentIrradiance, EnvironmentMean, LightClouds, CloudShadowFrames),
// which the main pass's shading, the Reflection Trace pass's kernel and the indirect lighting's trace and traced resolve
// are specialized without where there are no clouds (the default): never run then, their code alone, inlined at every
// lookup, took Bistro's Reflection Trace from 1.59 ms to 1.92 and its Main Transmissive from 0.64 to 0.74 at 2560x1440
// balanced (everything else off)
#define SHADER_TYPES_LAYERS_CLOUDS 2048u
// and the sea's (its surface's vertices, its pixels' normal, lobe and foam: OceanPlaceVertex, OceanPixelAt, MaterialOcean),
// which the main pass's shading is specialized without where the model doesn't stand on the ocean (most scenes): never run
// then, its code alone took Bistro's and Sponza's Main Visibility from 0.069 ms to 0.237 at 2560x1440 (the device's quality)
#define SHADER_TYPES_LAYERS_OCEAN 4096u

#define SHADER_TYPES_MATERIAL_FLAG_TEXTURE 1u // baseColorView: an srgb color (and alpha), multiplied in, and alpha tested against alphaCutoff
#define SHADER_TYPES_MATERIAL_FLAG_ALPHA_TEXTURE 2u // alphaView: a mask in r, tested against alphaCutoff
#define SHADER_TYPES_MATERIAL_FLAG_NORMAL_TEXTURE 4u // normalView: a tangent space normal map, x and y in rg
#define SHADER_TYPES_MATERIAL_FLAG_EMISSIVE_TEXTURE 8u // emissiveView: an srgb color, times emissive
#define SHADER_TYPES_MATERIAL_FLAG_OCCLUSION_TEXTURE 16u // occlusionView: ambient occlusion in r, by emissive.w
#define SHADER_TYPES_MATERIAL_FLAG_METALLIC_ROUGHNESS_TEXTURE 32u // metallicRoughnessView: roughness in r, metallic in g, times the factors
#define SHADER_TYPES_MATERIAL_FLAG_UNLIT 64u // gltf KHR_materials_unlit: drawn in its base color, without lighting
#define SHADER_TYPES_MATERIAL_FLAG_SPECULAR_TEXTURE 128u // specularView: the specular strength in r, times specular
#define SHADER_TYPES_MATERIAL_FLAG_SPECULAR_COLOR_TEXTURE 256u // specularColorView: an srgb color times specularColor (and glossiness in a)
#define SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS 512u // specular-glossiness: specularColor is f0, roughness the glossiness
#define SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT 1024u // a clearcoat layer (see clearcoat)
#define SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_TEXTURE 2048u // clearcoatView: the strength in r, times clearcoat.x
#define SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_ROUGHNESS_TEXTURE 4096u // clearcoatRoughnessView: the roughness in r, times clearcoat.y
#define SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_NORMAL_TEXTURE 8192u // clearcoatNormalView: the layer's normal map, by clearcoat.z
#define SHADER_TYPES_MATERIAL_FLAG_SHEEN 16384u // a sheen lobe (see sheen)
#define SHADER_TYPES_MATERIAL_FLAG_SHEEN_COLOR_TEXTURE 32768u // sheenColorView: an srgb color times sheen.rgb
#define SHADER_TYPES_MATERIAL_FLAG_SHEEN_ROUGHNESS_TEXTURE 65536u // sheenRoughnessView: the roughness in r, times sheen.a
#define SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION 131072u // transmission (see transmission)
#define SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION_TEXTURE 262144u // transmissionView: the factor in r, times transmission.x
#define SHADER_TYPES_MATERIAL_FLAG_THICKNESS_TEXTURE 524288u // thicknessView: the thickness in r, times transmission.y
#define SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY 1048576u // anisotropy (see anisotropy)
#define SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY_TEXTURE 2097152u // anisotropyView: the direction in rg (0 to 1), the strength in b
#define SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE 4194304u // iridescence (see iridescence)
#define SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE_TEXTURE 8388608u // iridescenceView: the factor in r, times iridescence.x
#define SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE_THICKNESS_TEXTURE 16777216u // iridescenceThicknessView: in r, from iridescence.z to .w
#define SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION 33554432u // diffuse transmission (see diffuseTransmission)
#define SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION_TEXTURE 67108864u // diffuseTransmissionView: the factor in r, times .a
#define SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION_COLOR_TEXTURE 134217728u // diffuseTransmissionColorView: srgb, times .rgb
#define SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION 268435456u // retroreflection (see retroreflection)
#define SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION_TEXTURE 536870912u // retroreflectionView: the weight in r, times retroreflection
#define SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER 1073741824u // subsurface scattering (see multiscatterColor)
#define SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER_TEXTURE 2147483648u // multiscatterColorView: an srgb color times multiscatterColor.rgb
// the layers SHADER_TYPES_LAYERS_EXTENDED's pipelines skip (see Layer): a material with any of them is drawn by the generic
// ones (and shaded by the visibility buffer's generic kernel, see ComputeMainVisibilityClassify)
#define SHADER_TYPES_MATERIAL_FLAGS_EXTENDED                                                                                                  \
	(SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT | SHADER_TYPES_MATERIAL_FLAG_SHEEN | SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION | SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY | SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE | \
	 SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION | SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION | SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER)

struct MaterialData
{
	alignas(16) FLOAT4(color);
	// rgb: linear light added after lighting (may be above 1), times the emissive texture. a: the occlusion strength
	alignas(16) FLOAT4(emissive);
	// rgb: the dielectric specular color (see gfx::mesh::Material::specularColor), or with
	// SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS the color at normal incidence itself. a: the index of refraction
	alignas(16) FLOAT4(specularColor);
	// KHR_materials_clearcoat: x the strength, y the roughness, z the normal map's scale
	alignas(16) FLOAT4(clearcoat);
	// KHR_materials_sheen: rgb the color, a the roughness
	alignas(16) FLOAT4(sheen);
	// KHR_materials_transmission, volume and dispersion: x the transmission, y the thickness, z the attenuation
	// distance (0: none), w the dispersion
	alignas(16) FLOAT4(transmission);
	alignas(16) FLOAT4(attenuationColor); // rgb
	// KHR_materials_anisotropy: x the strength, y and z the cosine and sine of the rotation
	alignas(16) FLOAT4(anisotropy);
	// KHR_materials_iridescence: x the factor, y the film's ior, z and w the thickness range (nanometers)
	alignas(16) FLOAT4(iridescence);
	// KHR_materials_diffuse_transmission: rgb the color, a the factor
	alignas(16) FLOAT4(diffuseTransmission);
	alignas(4) UINT1(flags);
	alignas(4) FLOAT1(alphaCutoff); // fragments with a lower texture alpha are discarded: 0 for opaque materials
	alignas(4) FLOAT1(normalScale); // scales the normal map's x and y (gltf normalTexture.scale)
	alignas(4) UINT1(baseColorView);
	alignas(4) UINT1(alphaView);
	alignas(4) UINT1(normalView);
	alignas(4) UINT1(emissiveView);
	alignas(4) UINT1(occlusionView);
	// the glTF metallic-roughness model: 0 to 1 each (perceptual roughness, squared for the brdf). 1 and 0 for obj
	// materials, which are matte. with SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS, roughness is the glossiness
	alignas(4) FLOAT1(metallic);
	alignas(4) FLOAT1(roughness);
	alignas(4) UINT1(metallicRoughnessView);
	alignas(4) FLOAT1(specular); // the dielectric specular's strength (see mesh::Material::specular): 1 by default
	alignas(4) UINT1(specularView);
	alignas(4) UINT1(specularColorView);
	alignas(4) UINT1(clearcoatView);
	alignas(4) UINT1(clearcoatRoughnessView);
	alignas(4) UINT1(clearcoatNormalView);
	alignas(4) UINT1(sheenColorView);
	alignas(4) UINT1(sheenRoughnessView);
	alignas(4) UINT1(transmissionView);
	alignas(4) UINT1(thicknessView);
	alignas(4) UINT1(anisotropyView);
	alignas(4) UINT1(iridescenceView);
	alignas(4) UINT1(iridescenceThicknessView);
	alignas(4) UINT1(diffuseTransmissionView);
	alignas(4) UINT1(diffuseTransmissionColorView);
	// KHR_materials_retroreflection: the blend from the specular lobe to its retroreflective one (see Shade)
	alignas(4) FLOAT1(retroreflection);
	alignas(4) UINT1(retroreflectionView);
	// KHR_materials_volume_scatter: rgb the multiple scattering albedo (with the volume's attenuation, which is the
	// extinction, see SingleScatterAlbedo)
	alignas(16) FLOAT4(multiscatterColor);
	alignas(4) UINT1(multiscatterColorView);
	// the ground plane's pattern (see gfx::model's AddGround): the base color times 1 + checker on its light parts and
	// 1 - checker on its dark ones, box filtered over the pixel (see GroundPattern). 0: none
	alignas(4) FLOAT1(checker);
	// 1: the ocean's surface (see OceanPixelAt): its normal and roughness per pixel from the cascades at its texcoords, its
	// undisplaced place (m across the sea), as its footprint there filters them
	alignas(4) UINT1(ocean);
	// which pattern checker draws (gfx::GroundPattern): 0 squares of a meter, 1 a zigzag's bands
	alignas(4) UINT1(groundPattern);
};

struct ModelInstance
{
	alignas(16) FLOAT4X4(modelTransform);
	alignas(16) FLOAT4X4(inverseTransposeModelTransform);
};

struct VertexP3fN3fTa4fT014fC4f
{
	alignas(16) FLOAT3(position);
	alignas(4) FLOAT1(padding0); // std430's after a FLOAT3, explicit (see the top of the file)
	alignas(16) FLOAT3(normal);
	alignas(4) FLOAT1(padding1);
	// xyz: along +u of the normal map's texcoords (before its transform). w: the handedness of the frame (gltf's), whose
	// bitangent cross(normal, tangent.xyz) * w points up the image, i.e. along -v. w = 0: no tangent, the fragment shader
	// derives the frame from screen space derivatives
	alignas(16) FLOAT4(tangent);
	alignas(16) FLOAT4(texCoord01);
	alignas(16) FLOAT4(color);
};

// a skinned vertex's joints and weights (gltf JOINTS_0 and WEIGHTS_0), by vertex index (gSkinVertices, parallel to
// gVertexBuffer): position = sum of weight i * gJointMatrices[frame][DrawRecord::jointBase + joint i] * position
struct SkinVertex
{
	alignas(8) UINT2(joints); // 4 x 16 bit joint indices into its skin, low half first
	alignas(8) UINT2(weights); // 4 x 16 bit unorm weights, summing to 1
};

// a vertex's deltas for one morph target, transformed like the vertex: gMorphDeltas holds a row of
// DrawRecord::morphTargetCount of them per vertex of an animated morph submesh, from morphDeltaBase for its vertices
// from morphFirstVertex, added to the vertex by the target's weight (gMorphWeights[frame][morphWeightBase + target])
struct MorphDelta
{
	alignas(16) FLOAT4(position);
	alignas(16) FLOAT4(normal);
	alignas(16) FLOAT4(tangent);
};

// how many draws a frame's gDrawRecords holds to begin with (the draw lists' items, see DrawList): it grows to hold them
#define SHADER_TYPES_DRAW_RECORD_COUNT (1u << 15)

// what a draw needs that differs from the draw before (gDrawRecords[frame][first instance]: each draw, direct or
// indirect, names its record by its first instance, SV_StartInstanceLocation, which SV_InstanceID doesn't count): its
// material, its instances, and its skin and morph targets. read by the vertex stage, which hands the material on
struct DrawRecord
{
	alignas(4) UINT1(materialId); // gMaterialData's
	alignas(4) UINT1(modelInstanceId); // the first of its instances in gModelInstances, offset by SV_InstanceID
	alignas(4) UINT1(jointBase); // where its skin's joint matrices start in gJointMatrices, or SHADER_TYPES_NOT_SKINNED
	// its morph targets (see MorphDelta), none if morphTargetCount is 0
	alignas(4) UINT1(morphTargetCount);
	alignas(4) UINT1(morphDeltaBase);
	alignas(4) UINT1(morphFirstVertex);
	alignas(4) UINT1(morphWeightBase);
	alignas(4) UINT1(flags); // SHADER_TYPES_DRAW_FLAG_*
	// its first index in gIndexBuffer: its triangle SV_PrimitiveID's indices from 3 times that on (see the visibility
	// buffer, ComputeMainVisibility)
	alignas(4) UINT1(firstIndex);
	// how many of the visibility buffer's second word's low bits are its primitive (SV_PrimitiveID): its instance
	// (SV_InstanceID) is above them (see FragmentPrepass; at most 31, so that an instance has a bit)
	alignas(4) UINT1(primitiveBits);
};
// DrawRecord::flags: it moves (skinned, morphed, or following animated nodes), so the vertex stage places it where it
// was in the last frame too, for its motion (see FragmentPrepass)
#define SHADER_TYPES_DRAW_FLAG_MOVES 1u
// its topology is a triangle list: the visibility buffer's shading reconstructs its pixels (see ComputeMainVisibility; points
// and lines are drawn as before)
#define SHADER_TYPES_DRAW_FLAG_TRIANGLES 2u
// the ocean's surface (see OceanPlaceVertex): its vertices from SV_VertexID, no index buffer, its instance a level of the
// clipmap from its record's firstIndex up (its finest level's draw, then the rings')
#define SHADER_TYPES_DRAW_FLAG_OCEAN 4u
// the ocean's spray (see OceanSprayVertex): SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES quads a burst of gOceanSpray,
// SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES an instance, its vertices from the index buffer's values (the renderer's spray
// indices: four vertices a quad), drawn by the Ocean Spray Draw pass alone
#define SHADER_TYPES_DRAW_FLAG_SPRAY 8u
// the Ocean Light volume's beams (see OceanLightVertex): a vertex a point of its grid (gOceanLightGrid), from the renderer's
// grid indices, an instance a slice, drawn by the Ocean Light Draw pass alone
#define SHADER_TYPES_DRAW_FLAG_OCEAN_LIGHT 16u
// the visibility buffer's shading's tiles, of this many pixels a side (its kernels' thread groups): one with a pixel of a
// material with an extended layer is left to the generic kernel (see gVisibilityTiles)
#define SHADER_TYPES_VISIBILITY_TILE_SIZE 8u

// an indexed indirect draw's command (VkDrawIndexedIndirectCommand's layout)
struct DrawIndexedIndirectCommand
{
	alignas(4) UINT1(indexCount);
	alignas(4) UINT1(instanceCount);
	alignas(4) UINT1(firstIndex);
	alignas(4) INT1(vertexOffset);
	alignas(4) UINT1(firstInstance);
};

// the gpu's culling (ComputeCull, see the Cull passes): each of a frame's draws (gCullCandidates[frame]: the draw lists'
// items, list after list), tested against each view that draws its list (gCullJobs[frame], a job per list and view, by
// gCullViews[frame]'s planes, and by the depth pyramid). a draw it keeps takes the next place of its run (the items from
// runFirst with the same pipeline state) in the job's commands (gCullCommands[frame] from commandBase), counted in
// gCullCounts[frame] from countBase, which the run's DrawIndexedIndirectCount reads
#define SHADER_TYPES_CULL_GROUP_SIZE 64u
// what a job keeps of its list's draws in view (CullJob::kind): all of them; those seen last frame (gCullVisibility),
// the main pass's first draws, which the depth pyramid is made of; those the pyramid doesn't hide that weren't drawn
// first (and whether each is seen, for the next frame); those the pyramid doesn't hide (the transmissive phase's)
#define SHADER_TYPES_CULL_JOB_FRUSTUM 0u
#define SHADER_TYPES_CULL_JOB_EARLY 1u
#define SHADER_TYPES_CULL_JOB_LATE 2u
#define SHADER_TYPES_CULL_JOB_PYRAMID 3u
// with the depth reprojected from the last frame (see ComputeDepthReproject) as the pyramid's: those it doesn't hide,
// drawn first (and marked so in gCullVisibility), then of the rest, those the pyramid of what was drawn doesn't hide
#define SHADER_TYPES_CULL_JOB_HYBRID_EARLY 4u
#define SHADER_TYPES_CULL_JOB_HYBRID_LATE 5u
// what the occlusion culling decided in a frame, per draw and view (gCullStatistics[frame], a group of these per
// CullJob::statistics: the main views', then the shadow views'): drawn before the pyramid (or in one phase), opaque and
// blended draws drawn after it, and the draws in view it hid; and of every culling job (frustum only too), the draws
// outside the view's frustum (counted by the job that decides last: once per draw and view) and the triangles of the
// draws kept (times their instances)
#define SHADER_TYPES_CULL_STATISTIC_EARLY 0u
#define SHADER_TYPES_CULL_STATISTIC_LATE 1u
#define SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED 2u
#define SHADER_TYPES_CULL_STATISTIC_HIDDEN 3u
#define SHADER_TYPES_CULL_STATISTIC_FRUSTUM 4u
#define SHADER_TYPES_CULL_STATISTIC_TRIANGLES 5u
#define SHADER_TYPES_CULL_STATISTIC_COUNT 6u
#define SHADER_TYPES_CULL_STATISTIC_MAIN 0u
#define SHADER_TYPES_CULL_STATISTIC_SHADOW 1u
#define SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT 2u
// the depth pyramid (ComputeDepthPyramid, see the Depth Pyramid pass): the main depth's farthest per texel, from the
// main depth at level 0 (a copy) up to 1x1, each level a storage image of gDepthPyramid, which occlusion reads
#define SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT 16u
// and the shadow atlas's (gShadowDepthPyramid: half the atlas at level 0), which the shadow views' occlusion reads. the
// atlas's tiles are power of two squares aligned to their size, so a level whose texels are no bigger than a tile reads
// that tile alone (CullView::maxLevel)
#define SHADER_TYPES_SHADOW_DEPTH_PYRAMID_LEVEL_COUNT 12u
#define SHADER_TYPES_DEPTH_PYRAMID_GROUP_SIZE 8u
// the depth reprojection: a thread per pixel, as the pyramid's
#define SHADER_TYPES_DEPTH_REPROJECT_GROUP_SIZE 8u

struct CullCandidate
{
	alignas(16) FLOAT4(boundsMin); // xyz: its bounds' corner (world space). w: 1 if it may be culled (see DrawItem)
	alignas(16) FLOAT4(boundsMax);
	alignas(4) UINT1(record); // its DrawRecord: its command's first instance
	alignas(4) UINT1(indexCount);
	alignas(4) UINT1(instanceCount);
	alignas(4) UINT1(firstIndex);
	alignas(4) UINT1(run); // its run, of its list's
	alignas(4) UINT1(runFirst); // its run's first item, in its list
	alignas(4) UINT1(late); // 1: never drawn first (blended: drawn after every opaque draw, see FragmentTransparent)
	alignas(4) UINT1(padding0);
};

struct CullJob
{
	alignas(4) UINT1(candidateBase); // its list's first item in gCullCandidates
	alignas(4) UINT1(candidateCount); // its list's
	alignas(4) UINT1(view); // in gCullViews
	alignas(4) UINT1(commandBase); // its list's commands (one place per item), in gCullCommands
	alignas(4) UINT1(countBase); // its list's runs' counts, in gCullCounts
	alignas(4) UINT1(kind); // SHADER_TYPES_CULL_JOB_*
	alignas(4) UINT1(visibilityBase); // early and late: its list's draws' visibility for the view, in gCullVisibility
	// 1: the draws kept compacted per run and counted (DrawIndexedIndirectCount). 0: every draw's command in its own place,
	// of no instances if not kept (DrawIndexedIndirect of the whole run: where the count is emulated, see
	// DeviceLimits::drawIndirectCountEmulated)
	alignas(4) UINT1(compact);
	alignas(4) UINT1(statistics); // its decisions' group in gCullStatistics (SHADER_TYPES_CULL_STATISTIC_MAIN or _SHADOW)
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2);
};

// a view's frustum (see gfx::Frustum): six planes, xyz the inward normal, w the distance (all zeros culls nothing), and,
// for occlusion, its view projection and viewport (in framebuffer pixels: x, y, width, height)
struct CullView
{
	alignas(16) FLOAT4(planes[6]);
	alignas(16) FLOAT4X4(viewProjection);
	alignas(16) FLOAT4(viewport);
	alignas(4) UINT1(occlusion); // whether the depth pyramid hides draws from it
	// whether the last frame saved its depth (gPreviousDepth) with this view, and its inverse view projection and viewport
	// then (the depth reprojection's)
	alignas(4) UINT1(previousValid);
	// the pyramid it is occluded by (0: gDepthPyramid, the main views'; 1: gShadowDepthPyramid, a shadow view's, in its
	// tile of the atlas, its viewport), and the coarsest level whose texels stay in its viewport
	alignas(4) UINT1(pyramid);
	alignas(4) UINT1(maxLevel);
	alignas(16) FLOAT4X4(previousInverseViewProjection);
	alignas(16) FLOAT4(previousViewport);
};

// indirect lighting (see gi.slang and gfx/indirectlight.h): world space irradiance probes over a voxel radiance volume.
// the volume: a grid of voxels over the scene (GiData::volume*), voxelized from what doesn't move (gGiVoxels: albedo and
// occupancy, normal, emission per voxel), lit each frame into radiance and occupancy (gGiRadiance, a mip chain of levels
// each half the one below). the probes: a lattice over the volume (GiData::probe*), each tracing GiData::rayCount rays
// a frame through the radiance (a different subset of a fixed set every frame, see GiData::rayPhase), blended into what it holds
// (GiData::hysteresis): its irradiance along the axes (gGiIrradiance, an ambient cube) and the distance to what it sees per
// direction (gGiProbeDepth: an octahedral map of the mean and the mean square, for a visibility test), which the shading
// interpolates, each probe weighed by whether it sees the point (see ComputeGiResolve)
#define SHADER_TYPES_GI_GROUP_SIZE 64u
// the kernels' threads are dispatched in rows of this many (a dispatch has at most 65535 groups a dimension)
#define SHADER_TYPES_GI_ROW 4096u
// the lights that light the voxels, binned into a grid of cells over the volume (gGiLightCells: a first index and count
// into gGiLightIndices per cell)
#define SHADER_TYPES_GI_LIGHT_GRID 16u
// the clipmap: volumes of the same voxel counts, each level of voxels twice the size of the one before, the finest around
// the camera and the last over the scene (gGi[frame][clip]); a clip's rays and shadow rays that leave it go on through the
// coarser ones, and the shading takes the finest that holds a point. each of split screen's views has its own clips
// but the last, which they share: by level (every view's finest, then every view's next, ..., then the last), so that the
// clips a point is in, finest first, are those of a lower index (see GiData::coarser). at most this many levels
#define SHADER_TYPES_GI_LEVEL_COUNT 4u
#define SHADER_TYPES_GI_CLIP_COUNT (1u + (SHADER_TYPES_GI_LEVEL_COUNT - 1u) * SHADER_TYPES_SPLIT_VIEW_COUNT)
// how far a clip that follows the eye moves at a time: this many of its probes (gi::kSnapProbes; the shading knows by it
// which of a clip's sides are clamped to the last clip's, see GiClipWeight)
#define SHADER_TYPES_GI_SNAP_PROBE_COUNT 1u
// the probes' irradiance over pi along +x, -x, +y, -y, +z and -z (an ambient cube, see GiIrradianceBasis and
// GiEvaluate) per probe and color
#define SHADER_TYPES_GI_IRRADIANCE_COUNT 6u
// the voxels' resolved probes (gGiVolumes): per color its faces +x, -x, +y and -y, then red's and green's +z and -z,
// then blue's and the weight (see GiSample)
#define SHADER_TYPES_GI_VOLUME_COUNT 5u
// a probe's depth map: an octahedral map of this many texels a side (gGiProbeDepth, DDGI's 16), each the mean distance
// to what the probe sees that way and the mean of its square (half2), in probe spacings, as far as
// SHADER_TYPES_GI_DEPTH_REACH spacings (the points it is tested for are within its cell: see ComputeGiResolve); a texel
// takes the rays near its direction by cos^SHADER_TYPES_GI_DEPTH_SHARPNESS of their angle to it (DDGI's 50: at 8x8 and
// 10 a texel toward a wall mixed the wall's distance with what is beyond it, and a sunlit probe outside the wall lit the
// points at its base inside). a probe's update handles SHADER_TYPES_GI_DEPTH_TEXELS_PER_THREAD texels a thread
#define SHADER_TYPES_GI_DEPTH_SIDE 16u
#define SHADER_TYPES_GI_DEPTH_SHARPNESS 50.0
#define SHADER_TYPES_GI_DEPTH_TEXELS_PER_THREAD 4u
#define SHADER_TYPES_GI_DEPTH_REACH 3.0f
// the flags (gGiFlags, see ComputeGiFlags): per voxel of this level of each clip (a block) SHADER_TYPES_GI_FLAG_WORD_COUNT
// words: in the first, bits 8 and up the last frame (GiData::frameStamp) anything was voxelized in it, bit 0 whether
// anything is in the 3x3x3 blocks around it, and bit 3 whether bit 0 is set within SHADER_TYPES_GI_FLAG_REACH blocks
// along each axis (bits 1 and 2 are the spread's steps along x and y), and bit 4 whether the surface cache traces and
// filters it this frame (SHADER_TYPES_GI_FLAG_CACHE_ACTIVE, see ComputeGiResolve); in the second, the last frame
// something moving was voxelized in it (see ComputeGiLight); in the third, the last frame a pixel's lookup read it
// (see GiMarkSeen)
#define SHADER_TYPES_GI_FLAG_LEVEL 2u
#define SHADER_TYPES_GI_FLAG_REACH 4
#define SHADER_TYPES_GI_FLAG_STAMP_SHIFT 8u
#define SHADER_TYPES_GI_FLAG_CACHE_ACTIVE 16u
#define SHADER_TYPES_GI_FLAG_WORD_COUNT 3u
// how the indirect lighting's rays find what they meet (GiData::trace): traversing the model's BVHs (gBvhNodes of what
// doesn't move, gBvhMovingNodes of what does, see bvh.slang; the default), reading the voxels' radiance where they hit,
// or walking the voxels (View > Rendering Features > Global Illumination... > Rays, SPEEDO_GI_TRACE=voxels; see GiMarch)
#define SHADER_TYPES_GI_TRACE_VOXELS 0u
#define SHADER_TYPES_GI_TRACE_BVH 1u
// the BVH (gBvhNodes and gBvhTriangles, see gfx/bvh.h): tinybvh's CWBVH, a node 5 float4, a triangle 4 (Baldwin and
// Weber's transform's 3 rows, then x the sign of the normal's largest component, y the flags below, z its first index in
// the model's index buffer, w its index among the triangles built)
#define SHADER_TYPES_BVH_NODE_FLOAT4_COUNT 5u
#define SHADER_TYPES_BVH_TRIANGLE_FLOAT4_COUNT 4u
// the moving BVH (gBvhMovingNodes and gBvhMovingTriangles, see gfx::bvh::Moving): tinybvh's BVH_GPU, a node 4 float4 (Aila
// and Laine's: the children's bounds), a triangle 3 (its first corner and the edges from it; w: its index, its flags,
// its first index)
#define SHADER_TYPES_BVH2_NODE_FLOAT4_COUNT 4u
#define SHADER_TYPES_BVH2_TRIANGLE_FLOAT4_COUNT 3u
// where the device's ray queries trace instead (HARDWARE_RAY_QUERY, see gfx/accelerationstructures.h), gBvhTriangles holds a
// geometry a float4 (as uint4 bits): its flags, its first index, its instance (what doesn't move: its vertices placed by
// gModelInstances') or its first corner in gBvhMovingTriangles[frame] (what moves: its corners as placed, a float4 a
// corner), and the gModelInstances one its vertices' normals are placed by (what moves rigidly's too; ~0 where skinned or
// morphed: its triangles' own), what doesn't move's geometries first, then what moves', then the glass's that doesn't
// move, then the glass's that does (its corners after what moves' in the same buffers). the top level structure's
// instances: what doesn't move, then what does, then the transmissive surfaces that don't move and those that do, which
// only the paths through the glass query (see GlassPath; whose custom index is its first geometry in the table).
// SHADER_TYPES_BVH_TRACE_MASK_*: which of them a ray may meet, and SHADER_TYPES_BVH_TRACE_INSTANCE_*: which it met (0 what doesn't move), through
// the ray queries or the BVHs alike (BvhTraceInstances in bvhtrace.slang: the BVHs hold the glass among the rest,
// flagged, see SHADER_TYPES_BVH_TRIANGLE_FLAG_GLASS)
#define SHADER_TYPES_BVH_TRACE_MASK_STATIC 1u
#define SHADER_TYPES_BVH_TRACE_MASK_MOVING 2u
#define SHADER_TYPES_BVH_TRACE_MASK_GLASS 4u
#define SHADER_TYPES_BVH_TRACE_INSTANCE_MOVING 1u
#define SHADER_TYPES_BVH_TRACE_INSTANCE_GLASS 2u
#define SHADER_TYPES_BVH_TRACE_INSTANCE_MOVING_GLASS 3u
// whether the shaders' rays query the device's structures rather than traverse gfx's BVHs (gfx::Scene compiles them with
// it where DeviceLimits::rayQuery): how a ray is traced, in bvhtrace.slang, never whether a feature is there (it was
// BVH_RAY_QUERY until 2026-11-24, when it also compiled the traced features out)
#ifndef HARDWARE_RAY_QUERY
#define HARDWARE_RAY_QUERY 0
#endif
// diagnostic (HARDWARE_RAY_QUERY_WATCH, SPEEDO_RAY_QUERY_WATCH=1, see gfx/rayquerywatch.h): what the ray queries of compute
// shaders do, in gRayQueryWatch (host visible), for a crash report to tell after the gpu hung. the queries begun and ended,
// the most candidates one took, the queries begun while their slot was taken, then a slot per query in flight: a query
// claims the slot its ticket (the count begun before it) names if that is free, and frees it once it ends, so that a slot
// still claimed after a hang is a query that never ended. written with atomics, which reach memory as they happen
#ifndef HARDWARE_RAY_QUERY_WATCH
#define HARDWARE_RAY_QUERY_WATCH 0
#endif
#define SHADER_TYPES_RAY_QUERY_WATCH_BEGUN 0u
#define SHADER_TYPES_RAY_QUERY_WATCH_ENDED 1u
#define SHADER_TYPES_RAY_QUERY_WATCH_MAX_CANDIDATES 2u
#define SHADER_TYPES_RAY_QUERY_WATCH_UNRECORDED 3u
// the replayed rays that hit something (SPEEDO_RAY_QUERY_REPLAY, see ComputeRayQueryReplay)
#define SHADER_TYPES_RAY_QUERY_WATCH_REPLAY_HITS 4u
#define SHADER_TYPES_RAY_QUERY_WATCH_HEADER_COUNT 8u
#define SHADER_TYPES_RAY_QUERY_WATCH_SLOT_COUNT 1024u
// a slot's words: its ticket + 1 (0: free); the frame index, and bits 8 and 9 any hit and moving; the candidates taken so
// far (every 16th); the origin (3) and direction (3); tmax; the dispatch's giClip and giStep (bits 8 up); and its stage
#define SHADER_TYPES_RAY_QUERY_WATCH_SLOT_WORD_COUNT 12u
#define SHADER_TYPES_RAY_QUERY_WATCH_STAGE_BEGUN 1u // before TraceRayInline
#define SHADER_TYPES_RAY_QUERY_WATCH_STAGE_TRACED 2u // after it, before Proceed first returned
#define SHADER_TYPES_RAY_QUERY_WATCH_STAGE_CANDIDATES 3u // Proceed returned a candidate
#define SHADER_TYPES_BVH_TRIANGLE_FLAG_DOUBLE_SIDED 1u
// alpha masked: a ray passes where its material's texture alpha is below its cutoff (see GiAlphaMask)
#define SHADER_TYPES_BVH_TRIANGLE_FLAG_ALPHA_MASKED 2u
// glass: of a transmissive surface, in the BVHs among the rest (gfx/bvh.h; the ray queries' is a structure of its own):
// the rays through glass alone meet it (SHADER_TYPES_BVH_TRACE_MASK_GLASS, see BvhMasked), every other ray passes (GiAlphaMask)
#define SHADER_TYPES_BVH_TRIANGLE_FLAG_GLASS 4u
// the flags' bits from here up: its material's index in gMaterialData
#define SHADER_TYPES_BVH_TRIANGLE_MATERIAL_SHIFT 8u
// the mip level a masked triangle's alpha is read at (incoherent rays: a level below the finest, for the cache)
#define SHADER_TYPES_BVH_ALPHA_LEVEL 1.0
// what the probes' update counts (gGiStatistics[frame], host visible): the probes traced this frame, which the next
// frame's rays per probe are budgeted by (see Renderer::InternalPlanGi)
#define SHADER_TYPES_GI_STATISTIC_ACTIVE_PROBES 0u
// diagnostic: rays whose walk hit its step cap (see GiMarch), and the last one's origin and direction
#define SHADER_TYPES_GI_STATISTIC_CAPPED_RAYS 1u
#define SHADER_TYPES_GI_STATISTIC_CAPPED_ORIGIN 2u
#define SHADER_TYPES_GI_STATISTIC_CAPPED_DIRECTION 5u
#define SHADER_TYPES_GI_STATISTIC_CAPPED_STATE 8u // clip, t, endHere, boxExit, voxel xyz, travelled
// the world position under the pixel dumped (GiData::dumpPixel), which ComputeMain unprojects: xyz, then 1 once written
#define SHADER_TYPES_GI_STATISTIC_DUMP_POINT 12u
// diagnostic: rays whose BVH traversal hit its step cap (see BVH_MAX_STEP_COUNT)
#define SHADER_TYPES_GI_STATISTIC_CAPPED_BVH_RAYS 16u
// the surface cache's blocks near a surface (each wants a page) and those a lookup read (each wants a record), which the
// pools grow to hold (see Renderer::InternalPlanGi)
#define SHADER_TYPES_GI_STATISTIC_CACHE_BLOCKS 17u
#define SHADER_TYPES_GI_STATISTIC_CACHE_ACTIVE_BLOCKS 18u
// and per clip (SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT words each from here: its probes traced, its blocks wanting a page, and
// the voxels its probes were resolved into, a sixteenth of them counted, see GiResolve and GiData::probes), since a
// frame updates only some of the clips (see GiData::updated): the ray budget and the cache's pool go by every clip's, as
// each last counted
#define SHADER_TYPES_GI_STATISTIC_CLIP_FIRST 20u
#define SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT 3u
// and the world cache's counters of the frame (gGiWorld's, copied by ComputeGiWorldFold: SHADER_TYPES_GI_WORLD_COUNTER_*)
#define SHADER_TYPES_GI_STATISTIC_WORLD_FIRST (SHADER_TYPES_GI_STATISTIC_CLIP_FIRST + SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT * SHADER_TYPES_GI_CLIP_COUNT)
// and its table's occupancy, a 32nd of its cells a frame in turn (SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT, by ComputeGiWorldFold):
// the cells that hold a key (the table only fills: a cell is made where none was or taken back from the stalest
// probed) and those of them added to within kGiWorldStaleReach frames, which the lookups and the filter still take
#define SHADER_TYPES_GI_STATISTIC_WORLD_HELD (SHADER_TYPES_GI_STATISTIC_WORLD_FIRST + SHADER_TYPES_GI_WORLD_COUNTER_COUNT)
#define SHADER_TYPES_GI_STATISTIC_WORLD_LIVE (SHADER_TYPES_GI_STATISTIC_WORLD_HELD + 1u)
#define SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT 32u
// and how much the clouds' shadow changes about the eye (ComputeCloudShadow's, not the indirect lighting's own, which
// follows it: see Renderer::myCloudShadowRate): the sum over the texels counted of what the shadow differs by across
// SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH either side of each along the wind, in SHADER_TYPES_CLOUD_SHADOW_CHANGE_SCALE-ths
// of the light, and how many were counted
#define SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW (SHADER_TYPES_GI_STATISTIC_WORLD_LIVE + 1u)
#define SHADER_TYPES_CLOUD_SHADOW_CHANGE_SCALE 4096.0f
// how far either side of a place along the wind the shadow's change there is taken across (km: see CloudShadowFrames)
#define SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH 0.02f
// and how many of the final gather's traced pixels wanted more than a ray, of what moves (see GiNearMovingRayCount):
// those that wanted 2 at least, 3 at least and so on to SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT, a word each, whatever the
// frame let them take (GiData::nearMovingRayCount, which the frames after set by them)
#define SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS (SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW + 2u)
// the most rays a frame such a pixel takes
#define SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT 4u
#define SHADER_TYPES_GI_STATISTIC_COUNT (SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS + SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT - 1u)
// the world cache's storage (gGiWorld, uints): its counters of the frame (from 0, cleared each frame: the slots of sums
// taken, the samples added, the cells made, the cells taken back from what wasn't added to lately, the samples a level
// found no cell for (every one probed added to this frame: a policy's, reported), that found no slot (the slots'
// capacity) and that a cell's sums couldn't hold (more than SHADER_TYPES_GI_WORLD_SLOT_SAMPLE_COUNT a frame), the last two failing
// hard), then the cells (SHADER_TYPES_GI_WORLD_CELL_WORD_COUNT each), then the slots
// (SHADER_TYPES_GI_WORLD_SLOT_WORD_COUNT each)
#define SHADER_TYPES_GI_WORLD_COUNTER_SLOTS 0u
#define SHADER_TYPES_GI_WORLD_COUNTER_SAMPLES 1u
#define SHADER_TYPES_GI_WORLD_COUNTER_CELLS_MADE 2u
#define SHADER_TYPES_GI_WORLD_COUNTER_CELLS_TAKEN 3u
#define SHADER_TYPES_GI_WORLD_COUNTER_NO_CELL 4u
#define SHADER_TYPES_GI_WORLD_COUNTER_NO_SLOT 5u
#define SHADER_TYPES_GI_WORLD_COUNTER_SLOT_FULL 6u
#define SHADER_TYPES_GI_WORLD_COUNTER_COUNT 8u
#define SHADER_TYPES_GI_WORLD_CELL_WORD_COUNT 37u
#define SHADER_TYPES_GI_WORLD_SLOT_WORD_COUNT 28u
// the most samples a slot's sums hold in a frame (each at most GI_WORLD_SAMPLE_MAX of 32 bits' fixed point)
#define SHADER_TYPES_GI_WORLD_SLOT_SAMPLE_COUNT 4096u
// a probe dumped for debugging (SPEEDO_GI_DUMP=<x,y,z>: per clip the probe nearest the point writes its state after
// gGiStatistics[frame]'s statistics, SHADER_TYPES_GI_DUMP_FLOAT_COUNT floats per clip: its position (3), offset (3), age, inside, the
// rays that met a surface's back, the rays, then its depth map's texels' means; the resolve at the point's voxel; and
// from SHADER_TYPES_GI_DUMP_CACHE_FIRST the point's voxel's surface cache entry, see GiCacheUpdate: its samples and inside rays, its
// rays' origin, the voxel's center, open side and light per face, and the frame's first 8 rays; and from
// SHADER_TYPES_GI_DUMP_AROUND_FIRST the 27 voxels around the point's, x then y then z, SHADER_TYPES_GI_DUMP_AROUND_FLOAT_COUNT floats each: what
// wrote it, its normal (3), the volumes' light along +x, -x, +y, -y, +z, -z (luminance, by its weight), the share of
// far sides and the weight, and the voxel's own radiance (luminance) and its fourth component)
#define SHADER_TYPES_GI_DUMP_FLOAT_COUNT 918u
#define SHADER_TYPES_GI_DUMP_CACHE_FIRST 451u
#define SHADER_TYPES_GI_DUMP_AROUND_FIRST 540u
#define SHADER_TYPES_GI_DUMP_AROUND_FLOAT_COUNT 14u

struct GiVoxel
{
	alignas(4) UINT1(albedo); // rgba8: the diffuse albedo, linear, and 255 in a where something is
	alignas(4) UINT1(normal); // the normal, octahedral, with where its side's surface is (see GiPackVoxelNormal)
	alignas(4) UINT1(emissionRG); // half2
	// half; bits 16 and 17 which faces of a triangle wrote it (both: a thin wall's voxel), bit 18 whether a double sided
	// one did, bits 19 to 30 which way the sides that wrote it face (see GiVoxelFacings)
	alignas(4) UINT1(emissionB);
};

// GiData::nearGather's bits: the final gather on; the main pass's composite holding the last frame's (the light the
// scene's surfaces sent the eye, linear and before exposure), which what the gather's rays meet that no voxel can light
// takes its light from (see GiNearTrace); and the light of its rays that go past the near field's reach filtered apart,
// wider (SPEEDO_GI_GATHER_FAR_APART=0 without, see GiNearFilter); and the path traced reference's samples in the
// gather's rays' place (SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE, see GiNearPath: with the first bit, without the
// other two)
#define SHADER_TYPES_GI_NEAR_GATHER_ON 1u
#define SHADER_TYPES_GI_NEAR_GATHER_SCREEN 2u
#define SHADER_TYPES_GI_NEAR_GATHER_FAR_APART 4u
#define SHADER_TYPES_GI_NEAR_GATHER_REFERENCE 8u
// and its filter guided: the taps weighed by how the last frame's light at them, filtered without, agrees with that at
// the pixel (SPEEDO_GI_GATHER_GUIDED=0 without, see GiNearFilter): the filter keeps the frame's for the next
// (SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE), and the last frame left one (GUIDE_KNOWN)
#define SHADER_TYPES_GI_NEAR_GATHER_GUIDED 16u
#define SHADER_TYPES_GI_NEAR_GATHER_GUIDE_KNOWN 32u
// and its rays resampled, ReSTIR GI's way (SPEEDO_GI_GATHER_RESTIR=0 without, see ginear.slang's GiNearRestir; the sky's
// light is then not apart from the rest), and the last frame left its reservoirs (RESTIR_KNOWN)
#define SHADER_TYPES_GI_NEAR_GATHER_RESTIR 64u
#define SHADER_TYPES_GI_NEAR_GATHER_RESTIR_KNOWN 128u

struct GiData
{
	// the volume: its corner (world space) and its voxels' size, and its voxels per axis (w unused); the stacked volumes'
	// (gGiVolumes, the clips' slabs along z, in columns along x where they would pass the device's largest 3D image)
	// texels per axis (xyz) and this clip's first texel along z (w), and along x (volumeImageX)
	alignas(16) FLOAT4(volumeOrigin);
	alignas(16) UINT4(volumeSize);
	alignas(16) UINT4(volumeImage);
	// when it is voxelized (see ComputeGiShift): how far its voxels moved since the frame before, in voxels (a voxel
	// takes the one that was at its place plus this; the others, which scrolled in, are voxelized). its size, or more,
	// to voxelize all of it. the probes move with them (by whole probes: the clips move by whole probe cells)
	alignas(16) INT4(scroll);
	// the probes: the corner their lattice is laid out from (xyz, world space: the clip's) and their spacing (w, world
	// space); their count per axis, and their spacing in voxels (w)
	alignas(16) FLOAT4(probeOrigin);
	alignas(16) UINT4(probeSize);
	// a clip that follows the eye: the box around its center (xyz, world space: ahead of the eye, toward what the camera
	// looks at, see gi::MakeClipmap) that it always holds well inside wherever it snapped to, of half its size per axis
	// (fadeExtent.xyz; rays leave the clip there, GiFadeBoxExit), its weight fading to 0 over fadeExtent.w inside that box less
	// a probe spacing, where the clip holds a point well inside wherever it snapped to (see GiClipWeight). by the center,
	// which moves smoothly, rather than by the clip's snapped edges:
	// fading over 8 voxels from them, narrower than a snap (16), points switched from one clip to the next at once as it
	// snapped, and the clips' lighting differs (a coarser clip's voxels are thicker, its lookups further off the surface:
	// Sponza's inside by 15 to 25 of 255), so whole regions lit up or darkened. the last clip: a box holding everything
	alignas(16) FLOAT4(fadeCenter);
	alignas(16) FLOAT4(fadeExtent);
	alignas(4) UINT1(enabled); // whether the shading takes its diffuse indirect light from the probes
	alignas(4) UINT1(lightCount); // of gLights, which light the voxels
	// the debug view (PushConstants::debugView from SHADER_TYPES_DEBUG_VIEW_GI_FIRST, + 1; SPEEDO_GI_DEBUG): 1 shades with the
	// indirect diffuse light alone (a white surface's), 2 with the probes' visibility (the weight of the probes around a
	// point, see ComputeGiResolve), 3 with the radiance of the voxel behind the point (4: in front of it), 5 with its
	// albedo (magenta where there is none, cyan outside the volume), 6 the probes' reference (see ComputeGiProbeUpdate),
	// 7 the clip a point is lit by, 8 the indirect diffuse with the clip's voxel and probe cells drawn, 9 to 11 the first
	// voxel each pixel's ray meets (its radiance, albedo, normal), 12 the probes' irradiance unmasked, 13 the surface
	// reference, 14 the probes' state: SHADER_TYPES_DEBUG_VIEW_GI_FIRST to SHADER_TYPES_DEBUG_VIEW_GI_END above
	alignas(4) UINT1(debug);
	// the clip's first voxel in gGiVoxels and first cell in gGiLightCells; the clipmap's clip count, and this clip's index
	// (the coarser levels follow it in gGi, see SHADER_TYPES_GI_CLIP_COUNT), its level (0 the finest) and the next coarser
	// clip of its view's (the last clip's is itself): what a probe or a cache entry new to the clip starts from
	alignas(4) UINT1(voxelFirst);
	alignas(4) UINT1(lightCellFirst);
	alignas(4) UINT1(clipCount);
	alignas(4) UINT1(clip);
	alignas(4) UINT1(level);
	alignas(4) UINT1(coarser);
	alignas(4) UINT1(volumeImageX);
	// a voxel's radiance, in three buffers of a uint2 per voxel, each at voxelFirst: gGiRadiance, the frame's (what the
	// rays see: ComputeGiLight); gGiDirect, the lights' light off the static voxels, made when the clip is voxelized or
	// the lights change (ComputeGiLightStatic), which the frame's lighting adds the bounce to (ComputeGiLight: a moving
	// voxel's is made in the frame); and gGiKept, the part of that the lights don't change: the emissive surfaces' light
	// off the static voxels, and how far each is open along its normal (see GiOpenAlong), made when the clip is voxelized
	// or the emitters start or stop lighting, so that a light that moves (the sky's sun as the time of day advances)
	// lights the voxels again alone. three buffers rather than one of three parts: one was 144 MiB at the default
	// resolution, past a storage buffer's binding range where the device's maxStorageBufferRange is 128 MiB (lavapipe)
	// the clip's first flag in gGiFlags: per voxel of level 2 (a 4x4x4 block), whether anything is voxelized near it
	// (see ComputeGiFlags)
	alignas(4) UINT1(flagFirst);
	// the probes' buffers hold two copies of every clip's probes (halves), the frame's and the last frame's, which it
	// reads (shifted by scroll) and blends its rays into: the clip's first probe in gGiIrradiance (SHADER_TYPES_GI_IRRADIANCE_COUNT
	// float4 each) in this frame's half and in the last frame's, its first texel in gGiProbeDepth in each, and its first
	// ray in gGiRays (rayCount per probe)
	alignas(4) UINT1(probeFirst);
	alignas(4) UINT1(probePreviousFirst);
	alignas(4) UINT1(depthFirst);
	alignas(4) UINT1(depthPreviousFirst);
	alignas(4) UINT1(rayFirst);
	alignas(4) UINT1(rayCount);
	// the frame's rays are a set of rayCount directions (a Fibonacci sphere) turned by the frame's phase (rayPhase, the
	// next each frame, of rayPhaseCount; see GiRayDirection), the same for every probe: over rayPhaseCount frames a probe
	// traces the same sets each time around, so that what it holds converges rather than wanders (a set turned at random
	// every frame, as DDGI's, wanders by the frame's rays' share). rayPhase runs over two laps of the phases, a probe's
	// second lap being the one it may hold what it has in (see probeFreeze)
	alignas(4) UINT1(rayPhase);
	alignas(4) UINT1(rayPhaseCount);
	// whether the scene has been still for two laps of the phases (nothing reset, the lights unchanged and not followed,
	// nothing moving, SPEEDO_GI_PROBE_FREEZE=0 for never): a probe that has settled then holds what it has every second lap
	// rather than tracing (see GiProbeFrozen)
	alignas(4) UINT1(probeFreeze);
	// how much of what a probe held it keeps a frame (the rest is this frame's rays'); a probe new to the clip takes the
	// coarser clip's light where it is, and more of its own rays until it has as many frames as that
	alignas(4) FLOAT1(hysteresis);
	// whether nothing is kept from the last frame (the scene changed, or the buffers were replaced): every probe starts
	// from its rays, and the voxels are lit by the lights alone
	alignas(4) UINT1(reset);
	// whether ComputeGiLightStatic lights the static voxels again for the lights alone (they changed, the clip wasn't
	// voxelized, and the emitters lit as before), taking the part of their light kept (gGiKept) as it is; and which
	// share of them it lights this update (every relightPhaseCount-th voxel from relightPhase: a gradual change of the
	// lights, the sun moving, is taken in over that many updates, see Renderer::GiClipClock::relightPhase; 1 is all)
	alignas(4) UINT1(lightsOnly);
	alignas(4) UINT1(relightPhase);
	alignas(4) UINT1(relightPhaseCount);
	// whether the voxels' radiance adds what their albedo reflects of the probes' light at them (the last frame's: the
	// light bounces on, a bounce a frame; SPEEDO_GI_BOUNCE=0 for the lights' light alone)
	alignas(4) UINT1(bounce);
	// the frame, counted from 1 (in 24 bits): what the blocks holding something are stamped with (see gGiFlags). like
	// rayPhase, the halves (probeFirst, visibilityFirst, cacheTableFirst) and the cache's window, the clip's own: it
	// advances only in the frames the clip is updated (updated: the finest level's clips every frame, the coarser levels'
	// in turn, see Renderer::InternalPlanGi), so that its probes take every phase and its blocks every stamp as a clip
	// updated every frame does. a clip not updated keeps everything it holds as its last update left it, which a finer
	// clip's probe or cache entry new to it starts from: its current half then, its previous half (the frame before's)
	// where it is being updated in the same frame (see GiCoarserHalf)
	alignas(4) UINT1(frameStamp);
	alignas(4) UINT1(updated);
	// whether a probe blends faster through a change of the light far beyond its noise (see ComputeGiProbeUpdate;
	// SPEEDO_GI_ADAPT=1: off by default, see Renderer)
	alignas(4) UINT1(adapt);
	// whether anything moving is voxelized this frame (a static voxel's kept light is made again where a moving block
	// lies between it and a light, see ComputeGiLight)
	alignas(4) UINT1(moving);
	// the probe of this clip dumped for debugging (its index among the clip's, or ~0: see SHADER_TYPES_GI_DUMP_FLOAT_COUNT), and the
	// point it was asked for (xyz)
	alignas(4) UINT1(dumpProbe);
	// how near an emitter a probe's ray takes its emission as from that far away, in probe spacings (see GiMarch's
	// emissionReach; 0 is no clamp)
	alignas(4) FLOAT1(emissionReach);
	alignas(16) FLOAT4(dumpPoint);
	// the pixel the point is under (SPEEDO_GI_DUMP=pixel:<x>,<y>): xy, and w 1 if so: ComputeMain writes the world
	// position under it to SHADER_TYPES_GI_STATISTIC_DUMP_POINT, which the next frame dumps at
	alignas(16) FLOAT4(dumpPixel);
	// the surface reference's rays per pixel (SPEEDO_GI_REFERENCE_RAYS, 256: fewer where a frame of it runs past Metal's
	// command queue timeout, Bistro's long walks to the sky)
	alignas(4) UINT1(referenceRayCount);
	// how the rays find what they meet (SHADER_TYPES_GI_TRACE_*): SHADER_TYPES_GI_TRACE_BVH only where the model has a BVH; and whether it has one
	// of what moves (gBvhMovingNodes[frame], see gfx::bvh::Moving)
	alignas(4) UINT1(trace);
	alignas(4) UINT1(bvhMoving);
	// where the rays trace the BVHs, the clip's first voxel in gGiVisibility in this frame's half and in the last frame's
	// (see ComputeGiResolve: which of each voxel's probes see it, traced and kept)
	alignas(4) UINT1(visibilityFirst);
	alignas(4) UINT1(visibilityPreviousFirst);
	// a probe's cycle of ray phases in gGiIrradiance (see ComputeGiProbeUpdate), as many probes past its irradiance (in
	// either half) as this: the sum of the cycle's frames so far (face 0's w counts them), and twice this past it, the last
	// whole cycle's mean (face 0's w: 1 once there is one), which what it holds is blended towards
	alignas(4) UINT1(cycleOffset);
	// the surface cache (see ComputeGiResolve): its rays a voxel a frame (0: off, the probes alone), the most samples a
	// voxel's mean is of (a newer sample weighs at least its reciprocal), and whether what it holds is dropped this frame
	// (the lights changed: a reset or a scene change drops it as the probes)
	alignas(4) UINT1(cacheRayCount);
	alignas(4) UINT1(cacheSampleCount);
	alignas(4) UINT1(cacheReset);
	// whether the cache is settled (so many updates since it started over, the light still): its voxels then trace a ray
	// every other update, and less often once their means are full enough, the same samples over more updates (see
	// GiCachePeriod). 2: every one as if its mean were (SPEEDO_GI_CACHE_SETTLED_FRAMES, to measure it)
	alignas(4) UINT1(cacheSettled);
	// whether the voxels take the cache's pooled light alone where there is some, rather than blended with their probes' by its
	// samples (SPEEDO_GI_CACHE_SHOW=1: to judge it)
	alignas(4) UINT1(cacheShow);
	// the cache's filter (see ComputeGiCacheFilter): its passes after the noise's (SPEEDO_GI_CACHE_FILTER_PASSES, 3), and
	// how many deviations of a voxel's noise a neighbour's light may differ by and still be averaged with it
	// (SPEEDO_GI_CACHE_SIGMA, 8)
	alignas(4) UINT1(cacheFilterPassCount);
	alignas(4) FLOAT1(cacheSigma);
	// whether the cache traces and filters every voxel near a surface, not only around what the lookups read
	// (SPEEDO_GI_CACHE_EVERYWHERE=1: to compare, see ComputeGiResolve)
	alignas(4) UINT1(cacheEverywhere);
	// the cache's storage (see GiCachePopPage): a page of 4x4x4 entries per block that holds entries and was read
	// lately, in gGiCache. the clip's first word in this frame's page table and in the last frame's (gGiCacheBlocks: two
	// halves, swapped each frame, two words a block: see GiCacheTableWord), and its first block in the records' table past
	// them (the filter's, this frame's active blocks);
	// the pages gGiCache holds and the records each half of gGiCacheRecords holds; the blocks of all clips; whether the
	// tables and the free list are made anew this frame; and the first page the free list takes in this frame (the pool
	// grew: 0 for none)
	alignas(4) UINT1(cacheTableFirst);
	alignas(4) UINT1(cacheTablePreviousFirst);
	alignas(4) UINT1(cacheRecordTableFirst);
	alignas(4) UINT1(cachePageCapacity);
	alignas(4) UINT1(cacheRecordCapacity);
	alignas(4) UINT1(cacheBlockCount);
	alignas(4) UINT1(cacheInit);
	alignas(4) UINT1(cacheGrowFirst);
	// how many frames a block keeps its page after a lookup last read it (SPEEDO_GI_CACHE_KEEP_FRAMES, see GiCacheKeeps)
	alignas(4) UINT1(cacheKeepFrameCount);
	// the near field (see ginear.slang): how far a pixel's ray goes, in voxels of the clips that light the point (0: off,
	// the volume's lookup alone; SPEEDO_GI_NEAR_REACH; the final gather's rays go as far as there is anything to meet,
	// the light of those that go past it filtered apart, SHADER_TYPES_GI_NEAR_GATHER_FAR_APART), how near what it meets is
	// a contact, which the voxels can't hold (SPEEDO_GI_NEAR_CONTACT, in voxels too), and the power of the share of its
	// rays that met no contact which the volume's lookup is weighed by against what the rays gathered (SPEEDO_GI_NEAR_POWER)
	alignas(4) FLOAT1(nearReach);
	alignas(4) FLOAT1(nearContact);
	alignas(4) FLOAT1(nearPower);
	// what the shading takes of it (SPEEDO_GI_NEAR_SHOW, to judge it): 0 its blend with the volume's lookup, 1 what the
	// rays gathered alone, 2 the share of them that met no contact (gray), 3 and 4 what the rays that met something
	// gathered, and those that didn't
	alignas(4) UINT1(nearShow);
	// the near field accumulated over frames (see ComputeGiNearTemporal; SPEEDO_GI_NEAR_TEMPORAL=0 without): whether it is
	// (the main pass then reads it), the frame's weight in it (1 where there is no history yet; 1 over
	// SPEEDO_GI_NEAR_HISTORY_FRAME_COUNT), its least while the view is still and nothing may change the near field's light
	// (1 over SPEEDO_GI_NEAR_STILL_FRAME_COUNT; the blend where the model moves or the lights changed lately), and the frames
	// it has run, whose parity says which of its images is the frame's and which turn its rays take
	alignas(4) UINT1(nearTemporal);
	alignas(4) FLOAT1(nearBlend);
	alignas(4) FLOAT1(nearStillBlend);
	alignas(4) UINT1(nearFrame);
	// the pixels whose rays are traced, every nearStride-th each way (SPEEDO_GI_NEAR_STRIDE, 2 or 4): the filter takes the
	// traced pixels within its reach, and each traced pixel's ray is one of 16 directions over the 4x4 of them it is in
	alignas(4) UINT1(nearStride);
	// the final gather (View > Rendering Features > Global Illumination... > Final Gather, SPEEDO_GI_GATHER=1; see
	// GiNearRay): the near field's rays go as far as there is anything to meet, and what they gather is all of the main
	// pass's opaque fragments' indirect light, in place of the volumes' lookup (see Shade), which those fragments then
	// make only where the rays know nothing; the stride is then the gather's (SPEEDO_GI_GATHER_STRIDE: 1, 2 or 4).
	// SHADER_TYPES_GI_NEAR_GATHER_ON and SHADER_TYPES_GI_NEAR_GATHER_SCREEN bits: 0 off
	alignas(4) UINT1(nearGather);
	// the most rays a frame the final gather's traced pixels of what moves take (see GiNearMovingRayCount): 1 to
	// SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT, as many as keep the rays they add within the frame's share (the renderer's
	// kGiNearMovingRayShare, by what the frames before counted: SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS;
	// SPEEDO_GI_GATHER_MOVING_RAY_COUNT for fewer)
	alignas(4) UINT1(nearMovingRayCount);
	// the finest level the lookups take, + 1 (SPEEDO_GI_LOOKUP_LEVEL, to judge how the levels agree: the same frame shaded
	// through each level's light, see GiClipWeight); 0: every level, as shaded
	alignas(4) UINT1(lookupLevel);
	// how far off the surface the rays of the surface cache's entries start, where they are the light arriving at the
	// surface itself (see GiCacheAnchored, GiCacheAnchor): world space, the same at every level
	alignas(4) FLOAT1(cacheAnchorBias);
	// the most samples the mean of a voxel no lookup reads is of (it traces a ray every kGiCacheIdleFrameCount frames):
	// cacheSampleCount, but while the cache follows lights that change, as many as span the frames cacheSampleCount does
	alignas(4) UINT1(cacheIdleSampleCount);
	// whether a voxel between the two sides of something thinner than a voxel shows no light of the cache's, the air
	// voxels on its open side showing its entry's (SPEEDO_GI_CACHE_THIN, see GiVoxelBetweenSides)
	alignas(4) UINT1(cacheThin);
	// whether the voxels' kept light (gGiKept) was carried with them when the clip moved (ComputeGiShift, into gGiRadiance),
	// for ComputeGiLightStatic to keep: a voxelizing that isn't a reset's, nor after the emitters changed
	alignas(4) UINT1(keptCarried);
	// which voxels the probes are resolved into (SPEEDO_GI_PROBES, the low 8 bits): 1, those whose light they can change
	// (not the ones whose surface cache entries are settled; the air's every so many frames, the upper bits, 1 while the
	// lights change: see GiResolve); to compare, 2, every voxel near a surface every frame, as it was, and 0, none (they
	// don't trace: the voxels hold the surface cache's light alone, the fog the sky's)
	alignas(4) UINT1(probes);
	// the frame stamp of the last update what moves was voxelized in, before this one (0: none): the blocks stamped so
	// take their static voxels back before it is voxelized again (ComputeGiRestore). the update before, while it moves
	// every frame; while its pose stays as it was (paused, FrameInputs::modelStill) it isn't voxelized again, its voxels
	// kept, and the first update it moves again restores the blocks of the last it was voxelized in
	alignas(4) UINT1(restoreStamp);
	// the updates after a lookup last read a block of the surface cache (or one around it) that the filter still runs in
	// it (ComputeGiResolve's records): about a second's (Renderer, by the frames' length; at least 2), so that what
	// something passing hid for a moment is still filtered when it shows again. its voxels trace as read for 2 updates
	// only (kGiCacheReadFrameCount)
	alignas(4) UINT1(cacheSeenFrameCount);
	// the samples of a surface cache entry's fast mean (Renderer: SPEEDO_GI_CACHE_FAST_SAMPLES, 16; 0: none), whose lead
	// over the whole mean the cache's rays bounce on (gGiAhead, see GiCacheUpdate)
	alignas(4) UINT1(cacheFastCount);
	// the world cache (docs/world-cache-plan.md; SPEEDO_GI_WORLD: 0 none, the clipmap's light alone), the same in every
	// clip: whether it is on, its table's cells (a power of two) and the frame's slots of sums (gGiWorld: its counters,
	// then the cells, then the slots, see GiWorldCellFirst), its levels, its finest cell's side (world units: each level's
	// twice the one below's), the most updates' samples a cell's mean is of (see ComputeGiWorldFold), and the frame it
	// is (the cells' stamps)
	alignas(4) UINT1(worldOn);
	alignas(4) UINT1(worldCellCount);
	alignas(4) UINT1(worldSlotCount);
	alignas(4) UINT1(worldLevelCount);
	alignas(4) FLOAT1(worldCellSide);
	alignas(4) UINT1(worldWindow);
	alignas(4) UINT1(worldFrame);
	// and every how many of a clip's updates a cell takes its samples (1: every one; by its place, see GiWorldAdd): the
	// frame's slots are a budget, a quarter of the cells, and where the frames take most of them the cells take turns
	// (Renderer, from the counters: SHADER_TYPES_GI_WORLD_COUNTER_SLOTS)
	alignas(4) UINT1(worldStride);
	// the frames the GI Sides pass has run, whose parity says which of its history's images is the frame's
	// (SHADER_TYPES_GI_SIDES_HISTORY_TEXTURE), and every how many frames a pixel's masks are made again whatever the
	// history holds, a tile of 8 by 8 pixels at a time (SPEEDO_GI_SIDES_KEEP_FRAME_COUNT, 16; 0: none kept, the last
	// frame's history holding nothing or the frames off)
	alignas(4) UINT1(sidesFrame);
	alignas(4) UINT1(sidesKeepFrameCount);
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2); // to the struct's 16 byte alignment, explicit (see the top of the file)
};

struct PushConstants
{
	// per frame: its slot of the per frame buffers (see SHADER_TYPES_FRAME_COUNT)
	alignas(4) UINT1(frameIndex);
	// per view: gViewData's
	alignas(4) UINT1(viewId);
	// per frame: how many of gLights light the scene, and the first view's exposure (each view's is ViewData::exposure)
	alignas(4) UINT1(lightCount);
	alignas(4) FLOAT1(exposure);
	// per frame: the environment's (see EnvironmentData) radiance scale, and its rotation about +y in radians (positive
	// turns it counterclockwise seen from above)
	alignas(4) FLOAT1(environmentIntensity);
	alignas(4) FLOAT1(environmentRotation);
	// per frame, for ComputeMain: how many views gViewData holds, and whether the environment is drawn where nothing
	// else is (the backdrop)
	alignas(4) UINT1(viewCount);
	alignas(4) UINT1(environmentBackdrop);
	// per frame: the order independent transparency's (see OitNode)
	alignas(4) UINT1(framebufferWidth);
	alignas(4) UINT1(oitNodeCapacity);
	// per frame, for ComputeMain: which tonemapper (SHADER_TYPES_TONEMAPPER_*)
	alignas(4) UINT1(tonemapper);
	// per draw: the shadow view (gShadowViews[frame]) a draw of the shadow pass is seen from, else SHADER_TYPES_NO_SHADOW
	// (the view of viewId). per frame: whether lights cast their shadows (bit 0), and whether transmissive surfaces tint
	// them (SHADER_TYPES_SHADOWS_TRANSMITTANCE)
	alignas(4) UINT1(shadowView);
	alignas(4) UINT1(shadows);
	// per frame: whether the scatter pass drew (SHADER_TYPES_SCATTER_TEXTURE holds this frame's scattering light)
	alignas(4) UINT1(scatter);
	// per frame: how many of gUiBlurRects[frame] the ui's frosted panels take (0: none)
	alignas(4) UINT1(uiBlurRectCount);
	// per dispatch: the first of gCullJobs[frame] a Cull pass runs, and the level the Depth Pyramid pass writes
	alignas(4) UINT1(cullJobBase);
	alignas(4) UINT1(depthPyramidLevel);
	// per dispatch: what the Depth Pyramid's level 0 reduces (0: the main depth, 1: gReprojectedDepth), and the frame's
	// height; the last frame's extent (gPreviousDepth's), and its main view count (the depth reprojection's)
	alignas(4) UINT1(depthPyramidSource);
	alignas(4) UINT1(framebufferHeight);
	alignas(4) UINT1(previousWidth);
	alignas(4) UINT1(previousHeight);
	alignas(4) UINT1(mainViewCount);
	// per dispatch: the indirect lighting's level, and its clip (see GiData)
	alignas(4) UINT1(giStep);
	alignas(4) UINT1(giClip);
	// per frame: what the main pass's fragments show (SHADER_TYPES_DEBUG_VIEW_*: their light, or a debug view of the surface or the
	// lighting), and so how ComputeMain maps it (see DebugViewIsData)
	alignas(4) UINT1(debugView);
	// per frame: the output's image the frame is drawn into (gRWTextures', see SHADER_TYPES_OUTPUT_IMAGE_COUNT): a
	// window's swapchain image, which needn't follow the frame's slot (mailbox hands back whichever is free)
	alignas(4) UINT1(outputIndex);
	// per pass: which of the images made from the pre-pass's depth its fragments take (SHADER_TYPES_PREPASS_IMAGE_*): the main pass's
	// opaque ones, at the depth the pre-pass drew
	alignas(4) UINT1(prepassImages);
	// per frame: temporal upscaling (SHADER_TYPES_UPSCALE_*, see upscale.slang)
	alignas(4) UINT1(upscale);
	// per dispatch: which tiles the visibility buffer's shading shades (SHADER_TYPES_VISIBILITY_TILES_*, see ComputeMainVisibility)
	alignas(4) UINT1(visibilityTiles);
	// per frame: what the shading traces through the device's ray queries (SHADER_TYPES_TRACED_*, see traced.slang): View > Rendering Features > Ray Traced
	// Reflections and Refractions, where the device has them
	alignas(4) UINT1(traced);
	// per frame: the scene's unit in meters (View > Units, see gfx::SceneUnit): the lights' inverse square falloff and the
	// ground plane's checker, squares of a meter, go by it, as the air does (AerialPerspectiveData::metersPerUnit)
	alignas(4) FLOAT1(metersPerUnit);
	// per frame: the views' lenses (SHADER_TYPES_LENS_*, see LensData): whether the Lens pass ran, so the final pass takes its
	// image, and whether the depth of field's and the motion blur's did, so the passes after take theirs
	alignas(4) UINT1(lens);
};
#define SHADER_TYPES_LENS_ACTIVE 1u
#define SHADER_TYPES_LENS_DOF 2u
#define SHADER_TYPES_LENS_MOTION_BLUR 4u
// PushConstants::visibilityTiles: the dispatch's, every tile; gVisibilityTiles' list of the tiles without a material with an
// extended layer (the specialized kernel's); its list of those with (the generic kernel's)
#define SHADER_TYPES_VISIBILITY_TILES_ALL 0u
#define SHADER_TYPES_VISIBILITY_TILES_SPECIALIZED 1u
#define SHADER_TYPES_VISIBILITY_TILES_GENERIC 2u
// PushConstants::traced: the reflections of the surfaces smooth enough are traced (TracedReflection; the visibility
// buffer's, glossy, filtered: TracedGlossyReflection), and the light through transmissive ones (TracedRefraction); whether
// the glossy reflections' history holds the last frame's (the Reflection passes ran, at this size); whether nothing but
// the view and what moves may change what they see (the lights neither changed nor are being followed: a still view's
// history then grows unclamped where the rays met nothing that moves, see ComputeReflectionTemporal); and above
// SHADER_TYPES_TRACED_FRAME_SHIFT the frames they have run (their rays' sampling, their history's parity)
#define SHADER_TYPES_TRACED_REFLECTIONS 1u
#define SHADER_TYPES_TRACED_REFRACTIONS 2u
#define SHADER_TYPES_TRACED_REFLECTION_HISTORY 4u
#define SHADER_TYPES_TRACED_SETTLED 8u
// transmission without KHR_materials_volume is a solid, refracting into it and out of it, not an infinitely thin wall
// (see TransmissionSolid; Scene::Settings::solidTransmission). in this word whatever the ray queries: the screen space
// lookup's direction takes it too
#define SHADER_TYPES_TRACED_SOLID_TRANSMISSION 16u
// the rough glass's history holds the last frame's light, and nothing but the view may have changed what the glass
// shows since (the model doesn't move, the lights neither changed nor are being followed): where the view is still too,
// a rough transmissive fragment's traced refraction is averaged over the frames (see GlassLight)
#define SHADER_TYPES_TRACED_GLASS_STILL 32u
// the model has a moving BVH (gBvhMovingNodes), which the glossy reflections' rays traverse too where the device has no
// ray queries (see TracedRadiance)
#define SHADER_TYPES_TRACED_MOVING_BVH 64u
// the glossy reflections' ray budget, two bits from SHADER_TYPES_TRACED_STRIDE_SHIFT: the log2 of their stride (0 to 2: a ray every
// pixel, every 2nd each way or every 4th, the traced one of each square another every frame; see ReflectionStride,
// Scene::Settings::reflectionStride)
#define SHADER_TYPES_TRACED_STRIDE_SHIFT 7u
// the fragments' sharp reflections are traced too (the blended and transmissive surfaces', every surface's without the
// visibility buffer: see SharpReflections; Scene::Settings::fragmentReflections), a ray every pixel of them
#define SHADER_TYPES_TRACED_FRAGMENT_REFLECTIONS 512u
// how many transmissive surfaces a refraction's path and a caustic's photon go through at most, four bits from
// SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT (1 to SHADER_TYPES_CAUSTIC_SURFACE_COUNT; 0, a kernel whose constants don't say, the most:
// see GlassSurfaceCount, Scene::Settings::glassSurfaceCount)
#define SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT 10u
// how many metals a reflection's path goes on off along their lobes (see TracedMirror), at
// SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT, and a refraction's, at SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT (0 to
// SHADER_TYPES_METAL_BOUNCE_MOST each; Scene::Settings::reflectionMetalBounceCount, refractionMetalBounceCount)
#define SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT 14u
#define SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT 16u
#define SHADER_TYPES_METAL_BOUNCE_MOST 3u
// a path takes the reflection of every glass surface it goes into, a ray each, where it took none past the first
// (TracedPath, GlassReflectionsOn; Scene::Settings::glassReflections)
#define SHADER_TYPES_TRACED_GLASS_REFLECTIONS 262144u
#define SHADER_TYPES_TRACED_FRAME_SHIFT 19u
// the visibility buffer's first word's top bit: the draw record's material has an extended layer (see FragmentPrepass; the record
// is the bits below)
#define SHADER_TYPES_VISIBILITY_EXTENDED 0x80000000u
// the visibility buffer's tiles with something drawn in them, as its sorting counted them (gVisibilityStatistics, see
// ComputeMainVisibilityClassify): without a material with an extended layer, and with
#define SHADER_TYPES_VISIBILITY_STATISTIC_PLAIN 0u
#define SHADER_TYPES_VISIBILITY_STATISTIC_EXTENDED 1u
#define SHADER_TYPES_VISIBILITY_STATISTIC_COUNT 2u
// PushConstants::prepassImages: the traced shadows (SHADER_TYPES_SHADOW_MASK_TEXTURE, see ShadowTraceData), the
// indirect lighting's near field (SHADER_TYPES_GI_NEAR_TEXTURE, see GiData::nearReach) and the emissive surfaces' light
// (SHADER_TYPES_EMITTER_HISTORY_TEXTURE, see EmitterData)
#define SHADER_TYPES_PREPASS_IMAGE_SHADOW_MASK 1u
#define SHADER_TYPES_PREPASS_IMAGE_GI_NEAR 2u
#define SHADER_TYPES_PREPASS_IMAGE_EMITTERS 4u
// and the indirect lighting's lookups' sides (SHADER_TYPES_GI_SIDES_TEXTURE)
#define SHADER_TYPES_PREPASS_IMAGE_GI_SIDES 8u
// PushConstants::upscale: ComputeMain composites into SHADER_TYPES_COMPOSITE_TEXTURE at the render size rather than into
// the output (the Upscale passes then reconstruct it at the output's); the last frame's history holds a frame at this size;
// which of each pair of images kept from frame to frame is the frame's (the first, or the second if set)
#define SHADER_TYPES_UPSCALE_COMPOSITE 1u
#define SHADER_TYPES_UPSCALE_HISTORY 2u
#define SHADER_TYPES_UPSCALE_PARITY 4u
// and the final pass sharpens (RCAS: the frame was reconstructed), which a frame composited for the lens alone isn't
#define SHADER_TYPES_UPSCALE_SHARPEN 8u

#ifdef __cplusplus
}
#endif

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays)
