#pragma once

// what C++ and the shaders share of the main layout's bindings (see bindings.slang): its descriptor sets, the frames'
// slots, and the slots of gTextures, gRWTextures and gSamplers that the renderer's images and samplers take. the other
// headers of this folder hold the rest of what the two share, by topic

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <gfx/shaders/types/ocean.h>
#include <gfx/shaders/types/sky.h>

SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL, 0);
SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS, 1);
SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES, 2);
SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES, 3);
SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS, 4);
SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW, 5);
SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL, 6);
SHADER_CONSTANT(SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES, 7);

SHADER_CONSTANT(SHADER_TYPES_GLOBAL_TEXTURE_INDEX_BITS, 10u);
SHADER_CONSTANT(SHADER_TYPES_GLOBAL_TEXTURE_COUNT, (1u << SHADER_TYPES_GLOBAL_TEXTURE_INDEX_BITS));
SHADER_CONSTANT(SHADER_TYPES_GLOBAL_RW_TEXTURE_INDEX_BITS, 7u);
SHADER_CONSTANT(SHADER_TYPES_GLOBAL_RW_TEXTURE_COUNT, (1u << SHADER_TYPES_GLOBAL_RW_TEXTURE_INDEX_BITS));
SHADER_CONSTANT(SHADER_TYPES_GLOBAL_SAMPLER_INDEX_BITS, 6u);
SHADER_CONSTANT(SHADER_TYPES_GLOBAL_SAMPLER_COUNT, (1u << SHADER_TYPES_GLOBAL_SAMPLER_INDEX_BITS));
// the frames' slots: every per frame buffer and descriptor slot is kept by a frame's slot (PushConstants::frameIndex),
// which the frames take in turn. a frame reads its own and the one before it (where what moves was a frame ago), so one
// fewer frames are in flight (see WindowedApplication::Draw)
SHADER_CONSTANT(SHADER_TYPES_FRAME_INDEX_BITS, 2u);
SHADER_CONSTANT(SHADER_TYPES_FRAME_COUNT, (1u << SHADER_TYPES_FRAME_INDEX_BITS));
// gRWTextures slots 0 to this - 1: the output's images (a window's swapchain images), by PushConstants::outputIndex. a
// window's swapchain is asked for at most this many (RHIInitializationData::maxSwapchainImageCount)
SHADER_CONSTANT(SHADER_TYPES_OUTPUT_IMAGE_COUNT, 8u);

// the gTextures and gRWTextures slots: each list's constants an enum's, each the slot after the one before it, the counter
// both languages keep, so that no two constants are one slot and the models' textures, from SHADER_TYPES_FIXED_TEXTURE_
// COUNT, come after them all (as #defines, a slot's number was its writer's to keep apart from the others'). a constant
// that takes more slots than one (a pair kept from frame to frame, by the frame's parity, or a chain of levels) is
// SHADER_TYPES_SLOTS(name, count), its count of them from name up. Slang's enums are scoped unless told otherwise
// ([UnscopedEnum]): a constant is a name of its own, as a #define's was. a new slot is a constant added before the count
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	define SHADER_TYPES_SLOT_ENUM(name) enum name : uint32_t // NOLINT(performance-enum-size)
#else
#	define SHADER_TYPES_SLOT_ENUM(name) [UnscopedEnum] public enum name : uint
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
	// rays that met nothing near (a), each written as a storage image in gRWTextures. the rays' and the rows' (and the far
	// light's and the changes' below beside them) packed into the images' corners, each traced pixel at its place among
	// them (ginear.slang's GiNearPacked); the columns' at the traced pixels themselves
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
	// what the filter's passes read of each traced pixel's surface at their taps, packed (ginear.slang's GiNearPacked: at a
	// stride of 2 or 4; at 1 the pre-pass's images and SHADER_TYPES_GI_NEAR_GUIDE_LAST_TEXTURE are it): its depth, its
	// normal's bytes (the pre-pass's, r + 256 g + 65536 b) and the last frame's guide there (GI Near, RGBA32F, half size)
	SHADER_TYPES_GI_NEAR_SURFACE_TEXTURE,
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
	// and the reconstruction with the caustics put back, which the passes after take (see OceanBeamApart)
	SHADER_TYPES_UPSCALE_CAUSTICS_TEXTURE,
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
	// change of its irradiance, and the fog's levels after them (ComputeCloudIrradiance, ComputeFogIrradiance: rows of 9
	// texels, RGBA32F, as EnvironmentData::irradiance)
	SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE,
	SHADER_TYPES_IRRADIANCE_CHANGES_TEXTURE,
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
	// the diffuse light under the sea's tables, every water type's (ocean::kDiffuseScattered and kDiffuseSeen, see
	// OceanDiffuseSeen; RGBA32F, loaded, a unused): SHADER_TYPES_OCEAN_DIFFUSE_DIRECTION_COUNT texels a row, the eye's ways;
	// a row each depth (SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT) of each source (SHADER_TYPES_OCEAN_DIFFUSE_SOURCE_COUNT: the
	// sun's, the sky's) of each table (what a point scatters, the light along the way) of each type (from
	// OceanData::diffuseRow)
	SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE,
	// the water's environment at each of those tables' depths (see ComputeOceanEnvironment, OceanEnvironmentAt; RGBA16F,
	// sampled filtered: SHADER_TYPES_OCEAN_ENVIRONMENT_WIDTH by SHADER_TYPES_OCEAN_ENVIRONMENT_HEIGHT texels a slice, the
	// slices stacked along y), made each frame the scene stands on the sea; in the first row's alpha each view's eye's depth
	// under the waves (OceanEyeDepth)
	SHADER_TYPES_OCEAN_ENVIRONMENT_TEXTURE,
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
	SHADER_TYPES_GI_NEAR_SURFACE_RW_TEXTURE,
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
	SHADER_TYPES_UPSCALE_CAUSTICS_RW_TEXTURE,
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
	SHADER_TYPES_IRRADIANCE_CHANGES_RW_TEXTURE,
	SHADER_TYPES_OCEAN_ENVIRONMENT_RW_TEXTURE,
	SHADER_TYPES_FIXED_RW_TEXTURE_COUNT
};

#if !defined(SHADERTYPES_H_GPU_TARGET)
static_assert(SHADER_TYPES_FIXED_TEXTURE_COUNT <= SHADER_TYPES_GLOBAL_TEXTURE_COUNT, "more fixed gTextures slots than there are");
static_assert(SHADER_TYPES_FIXED_RW_TEXTURE_COUNT <= SHADER_TYPES_GLOBAL_RW_TEXTURE_COUNT, "more gRWTextures slots than there are");
#endif

// the gSamplers slot of a linear sampler that clamps to the edge (for screen space lookups)
SHADER_CONSTANT(SHADER_TYPES_CLAMP_SAMPLER, 3u);
// and of the default one, linear, repeating and anisotropic (what a texture without a sampler of its own takes), for
// what tiles (the clouds' noises)
SHADER_CONSTANT(SHADER_TYPES_DEFAULT_SAMPLER, 2u);

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
