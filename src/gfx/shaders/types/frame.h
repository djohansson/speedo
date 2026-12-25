#pragma once

// a frame's push constants (PushConstants) and their flags, the layer groups the pipelines are specialized without,
// order independent transparency, the exposure's, distances' and focus's histograms, the tonemappers and the debug views

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <gfx/shaders/types/view.h>

// order independent transparency: the blended fragments, in a list per pixel (gOitHeads: the first node of each pixel's,
// row by row, PushConstants::framebufferWidth wide; SHADER_TYPES_OIT_NONE ends a list), of nodes in gOitNodes (taken in
// order by gOitCounter[0], up to PushConstants::oitNodeCapacity: the fragments past it are dropped), which ComputeMain
// sorts by depth and blends back to front, at most SHADER_TYPES_OIT_MAX_LAYERS of the nearest per pixel
SHADER_CONSTANT(SHADER_TYPES_OIT_NONE, 0xffffffffu);
SHADER_CONSTANT(SHADER_TYPES_OIT_MAX_LAYERS, 16u);
SHADER_CONSTANT(SHADER_TYPES_OIT_NODES_PER_PIXEL, 4u);

// auto exposure: ComputeMain counts each view's pixels by their log2 luminance (before exposure) in this many bins of
// gExposureHistogram (per frame index and view: split screen's views see different light, a sunlit roof beside a dark
// corridor, and each takes its own exposure, ViewData::exposure), from SHADER_TYPES_EXPOSURE_LOG2_MIN to
// SHADER_TYPES_EXPOSURE_LOG2_MAX (the first and last bins also take what is below and above), which the cpu reads back to
// adapt the exposures: 40 stops, from a starlit ground (2^-28, a fifth of a millicandela a square metre; the moonlit
// ground is at 2^-21, and from -12 it read as -12, so the exposure never followed the moon down) to the sun's disk
SHADER_CONSTANT(SHADER_TYPES_EXPOSURE_BINS, 96u);
SHADER_CONSTANT(SHADER_TYPES_EXPOSURE_LOG2_MIN, -28.0);
SHADER_CONSTANT(SHADER_TYPES_EXPOSURE_LOG2_MAX, 12.0);
// and, after them, the drawn pixels by how far what they show is from the eye (the main depth unprojected), in this many
// bins of log2 distance: their median is how far the view looks, toward which its indirect lighting's finer clips are
// centered (see FrameInputs::lookDistances and gi::MakeClipmap)
SHADER_CONSTANT(SHADER_TYPES_DISTANCE_BINS, 64u);
SHADER_CONSTANT(SHADER_TYPES_DISTANCE_LOG2_MIN, -6.0);
SHADER_CONSTANT(SHADER_TYPES_DISTANCE_LOG2_MAX, 18.0);
// and, after them, the same bins of the pixels under the view's center spot (within SHADER_TYPES_FOCUS_SPOT of the
// view's size each way of its center): their median is what the camera's autofocus focuses at (see
// Scene::Settings::focusAuto), as a single point autofocus reads the center
SHADER_CONSTANT(SHADER_TYPES_FOCUS_BINS, 64u);
SHADER_CONSTANT(SHADER_TYPES_FOCUS_SPOT, 0.04);
// and the same of the pixels under the view's center zone (SHADER_TYPES_FOCUS_ZONE each way), the zone autofocus's
SHADER_CONSTANT(SHADER_TYPES_FOCUS_ZONE, 0.2);
SHADER_CONSTANT(SHADER_TYPES_HISTOGRAM_BINS,
	(SHADER_TYPES_EXPOSURE_BINS + SHADER_TYPES_DISTANCE_BINS + (2u * SHADER_TYPES_FOCUS_BINS)));
// a frame index's, every view's
SHADER_CONSTANT(SHADER_TYPES_FRAME_HISTOGRAM_BINS, (SHADER_TYPES_SPLIT_VIEW_COUNT * SHADER_TYPES_HISTOGRAM_BINS));

// PushConstants::tonemapper
SHADER_CONSTANT(SHADER_TYPES_TONEMAPPER_PBR_NEUTRAL, 0u); // Khronos PBR Neutral: base colors render as themselves, brighter ones roll off to white
SHADER_CONSTANT(SHADER_TYPES_TONEMAPPER_ACES, 1u); // ACES filmic (Stephen Hill's fit of the RRT and ODT)
SHADER_CONSTANT(SHADER_TYPES_TONEMAPPER_AGX, 2u); // AgX (Benjamin Wrensch's polynomial fit, the base look)
SHADER_CONSTANT(SHADER_TYPES_TONEMAPPER_REINHARD, 3u); // Reinhard on luminance: x / (1 + x)
SHADER_CONSTANT(SHADER_TYPES_TONEMAPPER_LINEAR, 4u); // none: clamped

// PushConstants::debugView (View > Debug View, SPEEDO_DEBUG_VIEW): what the main pass's fragments show instead of their
// light. the surface's values (data: shown as they are, without exposure or tonemapping, see DebugViewIsData)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_NONE, 0u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_BASE_COLOR, 1u); // the base color (linear, texture and vertex colors applied)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_NORMAL, 2u); // the shading normal (normal mapped), world space, as 0.5 + 0.5 n
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GEOMETRY_NORMAL, 3u); // the interpolated vertex normal, facing the viewer
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_ROUGHNESS, 4u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_METALLIC, 5u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_OCCLUSION, 6u); // the material's ambient occlusion
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_MATERIAL, 7u); // a color per material
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_TEXCOORD, 8u); // texcoord set 0, repeated
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_SHADOWS, 9u); // the share of the lights' direct light that isn't shadowed (blue where none reaches)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_LIGHT_COUNT, 10u); // the lights the fragment loops over (its cluster's), a heat map up to 255
// light (exposed and tonemapped)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_EMISSIVE, 11u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_DIRECT, 12u); // the direct light alone: the punctual lights' and the emissive surfaces'
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_INDIRECT, 13u); // the ambient light alone: diffuse and specular (the environment's or the indirect lighting's)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_INDIRECT_DIFFUSE, 14u); // the ambient irradiance over pi, a white surface's (whatever lights it)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_INDIRECT_SPECULAR, 15u); // the ambient specular alone
// the indirect lighting's (View > Rendering Features > Global Illumination... > Indirect Lighting), up to SHADER_TYPES_DEBUG_VIEW_GI_END: GiData::debug is the view - SHADER_TYPES_DEBUG_VIEW_GI_FIRST + 1 (see
// GiData::debug)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_FIRST, 16u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_IRRADIANCE, 16u); // its indirect diffuse alone, a white surface's (magenta where no clip covers it)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_VISIBILITY, 17u); // the weight of the probes around a point (how much of them it sees) (data)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_BEHIND, 18u); // the radiance of the voxel behind the point
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_FRONT, 19u); // and in front of it
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_ALBEDO, 20u); // the voxel's albedo (data)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_REFERENCE, 21u); // each probe's light from 512 rays straight to the environment (seconds a frame)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_CLIP, 22u); // which clip lights the point (red, green, blue, yellow: finest first), blended (data)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_GRID, 23u); // the indirect diffuse, with the voxels' (thin) and probes' (thick) cells of the clip drawn
// the voxels themselves, as the rays see them: each pixel's ray from the eye through the clipmap's voxels (finest
// first, see GiTraceVoxels), and the first it meets (the environment where it meets none): its radiance, its albedo, its
// normal (data), or which clip it is in (data)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD, 24u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD_ALBEDO, 25u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD_NORMAL, 26u);
// the irradiance of the 8 probes around a point, trilinear, as the probes hold it: without their visibility, the
// resolve into the voxels and the volumes (to tell what the probes see from what the lookups make of it)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_PROBES, 27u);
// the irradiance at the point itself: 256 cosine weighted rays from it through the voxels (seconds a frame), what the
// probes' lookups approximate there
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_SURFACE_REFERENCE, 28u);
// the state of the 8 probes around a point, trilinear (data): red the share marked inside something, green the share
// whose depth map toward the point is empty (no ray near that way yet), blue the share that fail the visibility test;
// where the rays trace the triangles (no depth maps), by a ray from each probe to the point as the resolve's: green the
// share behind a surface's back, blue the share a surface's front hides
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_PROBE_STATE, 29u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_WORLD, 30u); // the world cache's light (docs/world-cache-plan.md), as a white surface reflects it (magenta: no cell)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_END, 31u);
// the traced shadows (see ShadowTraceData) of the first traced light (data): as the main pass takes them, filtered over
// the penumbra's width; the rays' visibility as traced, a ray a pixel; and a reference, many rays a pixel over the
// light's disk, unfiltered (SHADER_TYPES_SHADOW_REFERENCE_RAY_COUNT). magenta where no light's are traced
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW, 31u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_RAW, 32u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_REFERENCE, 33u);
// the emissive surfaces' light (see EmitterData) a white surface reflects: as the main pass takes it, filtered and
// accumulated over frames; and the traced pixels' rays alone (a ray every EmitterData::stride-th pixel each way,
// unfiltered); and a reference, many independent estimates a traced pixel (SHADER_TYPES_EMITTER_REFERENCE_SAMPLE_COUNT,
// accumulated while the camera is still), nothing reused or filtered. magenta where it isn't traced
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_EMITTERS, 34u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_EMITTERS_RAW, 35u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_EMITTERS_REFERENCE, 36u);
// the radiance along a surface's reflection where it is traced (see TracedReflection), before the specular takes its
// share of it; magenta where it isn't (too rough, or nothing traced)
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS, 37u);
// the indirect light a white surface reflects, path traced from the pixel's own surface through the triangles and
// accumulated while the view is still (see GiNearPath): what the indirect lighting should come to there, to compare
// with what SHADER_TYPES_DEBUG_VIEW_INDIRECT_DIFFUSE shows of it. magenta where it isn't traced
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE, 38u);
// the clouds path traced through their density, a path a pixel a frame accumulated while the view is still (see
// ComputeCloudReference): what their lighting should come to, to compare with the march's (the lit image). magenta
// where a path ran out of lookups
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE, 39u);
// the sea path traced, a path a pixel a frame (a large frame's pixels in turn) accumulated while the view and the sea are
// still (see ComputeOceanReference): off its surface as the pixel resolves it, through its waves' heights and the water
// under them by its type's spectra, to the sun and the sky; what its light should come to, to compare with the shading's
// (the lit image, which a pixel shows until its first path). the rest of the picture as it is
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE, 40u);
SHADER_CONSTANT(SHADER_TYPES_DEBUG_VIEW_COUNT, 41u);

SHADER_PUBLIC struct OitNode
{
	alignas(4) UINT1(color); // rgb times alpha, as R11G11B10 floats (r in the low bits)
	// alpha as 8 bit unorm in the high bits, below it the distance in 24 bits: the depth's float bits (reversed, 1 near and
	// 0 far) taken from the near plane's, the top 24 of their 30, 0 near and growing farther, as precise far away as near
	alignas(4) UINT1(alphaDepth);
	alignas(4) UINT1(next); // the pixel's next node, or SHADER_TYPES_OIT_NONE
};

// layer groups a graphics pipeline can be specialized without (the shaders' specialization constant 0, kSkippedLayers):
// their code compiles away. the extended layers: clearcoat, sheen, transmission (and volume and dispersion), anisotropy,
// iridescence and diffuse transmission. the glass: what the traced reflections do where they meet a transmissive surface
// (see TracedRadiance), which the Reflection Trace pass's kernel is specialized without where the model has none (its
// code alone, never run there, took MetalRoughSpheresNoTextures' Main Visibility from 0.382 ms to 0.416 when the
// visibility buffer's kernel traced)
SHADER_CONSTANT(SHADER_TYPES_LAYERS_EXTENDED, 1u);
SHADER_CONSTANT(SHADER_TYPES_LAYERS_GLASS, 2u);
// and what a frame as it is set leaves unused, which the kernels and pipelines that carry its code are specialized
// without (Skipped; for a format without specialization constants, those gfx/entrypoints.h has them compiled without): the
// code is there, never run, and costs by its size. the world cache's lookups, where it is off (GiWorldFaces: the main
// pass's shading and the indirect lighting's resolve); the debug views, where none is shown (DebugView: the main pass's
// shading); and the emissive surfaces as lights, where none lights the scene (EmittersLight: the resolve). hard wired
// in copies of the shaders, at 2560x1440 balanced: without the world cache's, Bistro's frame 21.69 to
// 21.41 ms (Main Visibility 1.37 to 1.19, GI 3.36 to 3.31) and Sponza's 7.46 to 7.25; without the debug views', 21.29
// (Main Visibility 1.21, Main Transmissive 5.82 to 5.67) and 7.29; without the emitters', Sponza's GI 2.27 to 2.16.
// not worth a group, the same way: the voxels' walk where the rays trace the triangles (the frames the same, Bistro's
// Reflection Trace 0.18 ms slower for it), what moves where nothing does (0.08 ms of Bistro's frame, none of
// Sponza's), the emitters' caustics (none)
SHADER_CONSTANT(SHADER_TYPES_LAYERS_WORLD, 4u);
SHADER_CONSTANT(SHADER_TYPES_LAYERS_DEBUG, 8u);
SHADER_CONSTANT(SHADER_TYPES_LAYERS_EMITTERS, 16u);
// and the tests a ray's hit makes to choose the voxel that stands for it (GiHitVoxel's kGiHitTest bits, in their
// order): a kernel's pipeline specialized without one has none of its code, whatever its calls ask for. which a
// kernel does without is the renderer's choice per kernel (Renderer::myGiHitSkipped and its like), none by default
SHADER_CONSTANT(SHADER_TYPES_LAYERS_HIT_FAR_SIDE, 32u);
SHADER_CONSTANT(SHADER_TYPES_LAYERS_HIT_APART, 64u);
SHADER_CONSTANT(SHADER_TYPES_LAYERS_HIT_BESIDE, 128u);
SHADER_CONSTANT(SHADER_TYPES_LAYERS_HIT_COARSER, 256u);
// and a traced path's light samples at its lobes (TracedPath: the emitters' highlights at each metal it went on off and at
// what it met, by the balance heuristic against its own hits), which the fragments' pipelines are specialized without
// where no refraction goes on off a metal (Scene::Settings::refractionMetalBounceCount 0, the default): their paths'
// last hits take a light sample of their own then (TracedHitRadiance), their bounces none. the loop's code alone, run or
// not, took glass-of-water's Main Transmissive from 11.6 to 13.3 ms at 1440p
SHADER_CONSTANT(SHADER_TYPES_LAYERS_PATH_SAMPLES, 512u);
// and the reflections a path takes at every glass surface it goes into (TracedPath, SHADER_TYPES_TRACED_GLASS_REFLECTIONS),
// which the fragments' pipelines and the Reflection Trace pass's kernel are specialized without where they are off (the
// default): a ray and what shades its hit, in the loop over the surfaces
SHADER_CONSTANT(SHADER_TYPES_LAYERS_GLASS_REFLECTIONS, 1024u);
// and the clouds' lookups (the environment's radiance, irradiance and mean through their map, the lights through their
// shadow, what follows it: EnvironmentRadiance, EnvironmentIrradiance, EnvironmentMean, LightClouds, CloudShadowFrames),
// which the main pass's shading, the Reflection Trace pass's kernel and the indirect lighting's trace and traced resolve
// are specialized without where there are no clouds (the default): never run then, their code alone, inlined at every
// lookup, took Bistro's Reflection Trace from 1.59 ms to 1.92 and its Main Transmissive from 0.64 to 0.74 at 2560x1440
// balanced (everything else off)
SHADER_CONSTANT(SHADER_TYPES_LAYERS_CLOUDS, 2048u);
// and the sea's (its surface's vertices, its pixels' normal, lobe and foam: OceanPlaceVertex, OceanPixelAt, MaterialOcean),
// which the main pass's shading is specialized without where the model doesn't stand on the ocean (most scenes): never run
// then, its code alone took Bistro's and Sponza's Main Visibility from 0.069 ms to 0.237 at 2560x1440 (the device's quality)
SHADER_CONSTANT(SHADER_TYPES_LAYERS_OCEAN, 4096u);
// and the sea's mirror's light (LightMirror: the caustics above, Scene::Settings::oceanCausticsAbove), which the main pass's
// shading is specialized without where it is off (the default): its lookup and its second way into each light's lobes
SHADER_CONSTANT(SHADER_TYPES_LAYERS_OCEAN_MIRROR, 8192u);
// and the debug views that trace rays from each pixel they shade (SHADER_TYPES_DEBUG_VIEW_GI_SURFACE_REFERENCE and
// _GI_PROBE_STATE), which the fragments' pipelines are specialized without while another is shown: with all of the debug
// views' code but theirs WARP compiles the forward fragments, with theirs it doesn't (docs/backends-plan.md)
SHADER_CONSTANT(SHADER_TYPES_LAYERS_DEBUG_RAYS, 16384u);

SHADER_PUBLIC struct PushConstants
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
SHADER_CONSTANT(SHADER_TYPES_LENS_ACTIVE, 1u);
SHADER_CONSTANT(SHADER_TYPES_LENS_DOF, 2u);
SHADER_CONSTANT(SHADER_TYPES_LENS_MOTION_BLUR, 4u);
// PushConstants::visibilityTiles: the dispatch's, every tile; gVisibilityTiles' list of the tiles without a material with an
// extended layer (the specialized kernel's); its list of those with (the generic kernel's)
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_TILES_ALL, 0u);
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_TILES_SPECIALIZED, 1u);
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_TILES_GENERIC, 2u);
// gReflectionList (see ComputeReflectionList): the Reflection Trace pass's indirect dispatch (its thread group counts) in
// words 0 to 2, the pixels listed in this word, then the pixels from this one; and the trace's threads a group
SHADER_CONSTANT(SHADER_TYPES_REFLECTION_LIST_PIXEL_COUNT_WORD, 3u);
SHADER_CONSTANT(SHADER_TYPES_REFLECTION_LIST_FIRST_PIXEL_WORD, 4u);
SHADER_CONSTANT(SHADER_TYPES_REFLECTION_TRACE_GROUP_THREAD_COUNT, 64u);
// PushConstants::traced: the reflections of the surfaces smooth enough are traced (TracedReflection; the visibility
// buffer's, glossy, filtered: TracedGlossyReflection), and the light through transmissive ones (TracedRefraction); whether
// the glossy reflections' history holds the last frame's (the Reflection passes ran, at this size); whether nothing but
// the view and what moves may change what they see (the lights neither changed nor are being followed: a still view's
// history then grows unclamped where the rays met nothing that moves, see ComputeReflectionTemporal); and above
// SHADER_TYPES_TRACED_FRAME_SHIFT the frames they have run (their rays' sampling, their history's parity)
SHADER_CONSTANT(SHADER_TYPES_TRACED_REFLECTIONS, 1u);
SHADER_CONSTANT(SHADER_TYPES_TRACED_REFRACTIONS, 2u);
SHADER_CONSTANT(SHADER_TYPES_TRACED_REFLECTION_HISTORY, 4u);
SHADER_CONSTANT(SHADER_TYPES_TRACED_SETTLED, 8u);
// transmission without KHR_materials_volume is a solid, refracting into it and out of it, not an infinitely thin wall
// (see TransmissionSolid; Scene::Settings::solidTransmission). in this word whatever the ray queries: the screen space
// lookup's direction takes it too
SHADER_CONSTANT(SHADER_TYPES_TRACED_SOLID_TRANSMISSION, 16u);
// the rough glass's history holds the last frame's light, and nothing but the view may have changed what the glass
// shows since (the model doesn't move, the lights neither changed nor are being followed): where the view is still too,
// a rough transmissive fragment's traced refraction is averaged over the frames (see GlassLight)
SHADER_CONSTANT(SHADER_TYPES_TRACED_GLASS_STILL, 32u);
// the model has a moving BVH (gBvhMovingNodes), which the glossy reflections' rays traverse too where the device has no
// ray queries (see TracedRadiance)
SHADER_CONSTANT(SHADER_TYPES_TRACED_MOVING_BVH, 64u);
// the glossy reflections' ray budget, two bits from SHADER_TYPES_TRACED_STRIDE_SHIFT: the log2 of their stride (0 to 2: a ray every
// pixel, every 2nd each way or every 4th, the traced one of each square another every frame; see ReflectionStride,
// Scene::Settings::reflectionStride)
SHADER_CONSTANT(SHADER_TYPES_TRACED_STRIDE_SHIFT, 7u);
// the fragments' sharp reflections are traced too (the blended and transmissive surfaces', every surface's without the
// visibility buffer: see SharpReflections; Scene::Settings::fragmentReflections), a ray every pixel of them
SHADER_CONSTANT(SHADER_TYPES_TRACED_FRAGMENT_REFLECTIONS, 512u);
// how many transmissive surfaces a refraction's path and a caustic's photon go through at most, four bits from
// SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT (1 to SHADER_TYPES_CAUSTIC_SURFACE_COUNT; 0, a kernel whose constants don't say, the most:
// see GlassSurfaceCount, Scene::Settings::glassSurfaceCount)
SHADER_CONSTANT(SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT, 10u);
// how many metals a reflection's path goes on off along their lobes (see TracedMirror), at
// SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT, and a refraction's, at SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT (0 to
// SHADER_TYPES_METAL_BOUNCE_MOST each; Scene::Settings::reflectionMetalBounceCount, refractionMetalBounceCount)
SHADER_CONSTANT(SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT, 14u);
SHADER_CONSTANT(SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT, 16u);
SHADER_CONSTANT(SHADER_TYPES_METAL_BOUNCE_MOST, 3u);
// a path takes the reflection of every glass surface it goes into, a ray each, where it took none past the first
// (TracedPath, GlassReflectionsOn; Scene::Settings::glassReflections)
SHADER_CONSTANT(SHADER_TYPES_TRACED_GLASS_REFLECTIONS, 262144u);
SHADER_CONSTANT(SHADER_TYPES_TRACED_FRAME_SHIFT, 19u);
// the visibility buffer's first word's top bit: the draw record's material has an extended layer (see FragmentPrepass; the record
// is the bits below)
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_EXTENDED, 0x80000000u);
// the visibility buffer's tiles with something drawn in them, as its sorting counted them (gVisibilityStatistics, see
// ComputeMainVisibilityClassify): without a material with an extended layer, and with
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_STATISTIC_PLAIN, 0u);
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_STATISTIC_EXTENDED, 1u);
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_STATISTIC_COUNT, 2u);
// PushConstants::prepassImages: the traced shadows (SHADER_TYPES_SHADOW_MASK_TEXTURE, see ShadowTraceData), the
// indirect lighting's near field (SHADER_TYPES_GI_NEAR_TEXTURE, see GiData::nearReach) and the emissive surfaces' light
// (SHADER_TYPES_EMITTER_HISTORY_TEXTURE, see EmitterData)
SHADER_CONSTANT(SHADER_TYPES_PREPASS_IMAGE_SHADOW_MASK, 1u);
SHADER_CONSTANT(SHADER_TYPES_PREPASS_IMAGE_GI_NEAR, 2u);
SHADER_CONSTANT(SHADER_TYPES_PREPASS_IMAGE_EMITTERS, 4u);
// and the indirect lighting's lookups' sides (SHADER_TYPES_GI_SIDES_TEXTURE)
SHADER_CONSTANT(SHADER_TYPES_PREPASS_IMAGE_GI_SIDES, 8u);
// PushConstants::upscale: ComputeMain composites into SHADER_TYPES_COMPOSITE_TEXTURE at the render size rather than into
// the output (the Upscale passes then reconstruct it at the output's); the last frame's history holds a frame at this size;
// which of each pair of images kept from frame to frame is the frame's (the first, or the second if set)
SHADER_CONSTANT(SHADER_TYPES_UPSCALE_COMPOSITE, 1u);
SHADER_CONSTANT(SHADER_TYPES_UPSCALE_HISTORY, 2u);
SHADER_CONSTANT(SHADER_TYPES_UPSCALE_PARITY, 4u);
// and the final pass sharpens (RCAS: the frame was reconstructed), which a frame composited for the lens alone isn't
SHADER_CONSTANT(SHADER_TYPES_UPSCALE_SHARPEN, 8u);
// and what the waves' focusing adds to the light is apart from its history: the main pass takes it out, the Upscale
// Caustics pass puts it back into the reconstruction (see OceanBeamApart)
SHADER_CONSTANT(SHADER_TYPES_UPSCALE_CAUSTICS, 16u);

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
