#pragma once

// the lights: punctual lights (LightData), their shadows (the atlas's views, ShadowData, and the traced ones,
// ShadowTraceData) and caustics, the emissive surfaces as lights (EmitterData) and clustered lighting (ClusterView)

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

// how many lights gLights holds: a model's, then the environment's dominant lights (ThousandsOfLights.gltf has 4000)
SHADER_CONSTANT(SHADER_TYPES_LIGHT_COUNT, 4096u);

// shadows: each shadowed light's views into the shadow atlas (one depth texture, SHADER_TYPES_SHADOW_ATLAS_TEXTURE), per
// frame: gShadowViews[frame], from the light's first, gLightShadows[frame][light] (SHADER_TYPES_NO_SHADOW for a light
// without). a directional light has SHADER_TYPES_SHADOW_CASCADE_COUNT views (cascades, nearest first), a point light 6
// (the cube's faces: +x, -x, +y, -y, +z, -z), a spot light 1
SHADER_CONSTANT(SHADER_TYPES_SHADOW_VIEW_COUNT, 256u);
SHADER_CONSTANT(SHADER_TYPES_SHADOW_CASCADE_COUNT, 4u);
SHADER_CONSTANT(SHADER_TYPES_NO_SHADOW, 0xffffffffu);
// what the transmissive surfaces let through of the lights (SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE), where
// PushConstants::shadows has it
SHADER_CONSTANT(SHADER_TYPES_SHADOWS_TRANSMITTANCE, 2u);
// caustics (where the device's ray queries trace, see ComputeCaustics): the transmittance's rgb is instead the light the
// photons refracted through the transmissive surfaces brought to each texel's nearest opaque surface, relative to what the
// light gives a surface unshadowed (alpha the nearest layer's depth as before), which the points behind a layer take in
// place of what goes straight through it (see ShadowTransmittance), where PushConstants::shadows has
// SHADER_TYPES_SHADOWS_CAUSTICS. a photon per SHADER_TYPES_CAUSTIC_PHOTONS_PER_AXIS squared of a texel of the
// transmittance, through at most SHADER_TYPES_CAUSTIC_SURFACE_COUNT surfaces, added up in gCausticPhotons (a uint per
// channel and texel of the transmittance, in 1 / SHADER_TYPES_CAUSTIC_FIXED_POINT_SCALE)
SHADER_CONSTANT(SHADER_TYPES_SHADOWS_CAUSTICS, 4u);
SHADER_CONSTANT(SHADER_TYPES_CAUSTIC_PHOTONS_PER_AXIS, 4u);
SHADER_CONSTANT(SHADER_TYPES_CAUSTIC_SURFACE_COUNT, 8u);
// and the most transmissive surfaces a path crosses where the setting asks for more than the default's
// SHADER_TYPES_CAUSTIC_SURFACE_COUNT (Scene::Settings::glassSurfaceCount, 1 to this: SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT's 4 bits),
// for glass the default's paths leave before what it shows: glass-of-water's water, ice and bubbles in its glass
SHADER_CONSTANT(SHADER_TYPES_GLASS_SURFACE_MOST, 15u);
SHADER_CONSTANT(SHADER_TYPES_CAUSTIC_FIXED_POINT_SCALE, 4096.0);
// the lights whose shadows are traced through the model's BVHs rather than looked up in the atlas, at most this many a
// frame (the directional lights first, then the point and spot lights brightest at the camera): each a channel of the
// traced shadows' images (see SHADER_TYPES_SHADOW_RAW_TEXTURE)
SHADER_CONSTANT(SHADER_TYPES_SHADOW_TRACE_SLOT_COUNT, 4u);
// the threads the Shadow Trace pass takes the listed pixels in turn with (see gShadowTraceList)
SHADER_CONSTANT(SHADER_TYPES_SHADOW_TRACE_THREAD_COUNT, 65536u);
// the rays a pixel of the traced shadows' reference (SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_REFERENCE) takes over its light's disk
SHADER_CONSTANT(SHADER_TYPES_SHADOW_REFERENCE_RAY_COUNT, 256u);

SHADER_CONSTANT(SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL, 0u);
SHADER_CONSTANT(SHADER_TYPES_LIGHT_TYPE_POINT, 1u);
SHADER_CONSTANT(SHADER_TYPES_LIGHT_TYPE_SPOT, 2u);

// a punctual light (gltf KHR_lights_punctual), in world space. gLights holds PushConstants::lightCount of them.
SHADER_PUBLIC struct LightData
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
SHADER_PUBLIC struct ShadowTraceData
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

// a view a light's shadow is drawn from: world to clip space (depth reversed, 1 at its near plane to 0 at its far), drawn
// in a tile of the atlas
SHADER_PUBLIC struct ShadowData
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

// emissive surfaces as lights (see gfx/emitters.h, emitters.slang): the installed model's emissive triangles, in world
// space as each frame has them (gEmitters[frame]: those that move where it puts them), whose points the main pass's
// pixels and the indirect lighting's voxels sample for the light they give, picked through a tree of them (gEmitterTree,
// see EmitterNode) by how much each part of it may give the point, resampled (RIS, and ReSTIR's reuse) and shadowed by
// rays through the BVHs; the rays of the indirect lighting then take only the light what they meet reflects (their
// emission is what the emitters light)
SHADER_PUBLIC struct EmitterTriangle
{
	alignas(16) FLOAT4(corner); // xyz: its first corner; w: its material (gMaterialData), as uint bits
	alignas(16) FLOAT4(edge1); // xyz: its second corner less the first; w: its first index (gIndexBuffer), as uint bits
	alignas(16) FLOAT4(edge2); // xyz: its third corner less the first (cross(edge1, edge2) faces its front); w: SHADER_TYPES_EMITTER_FLAG_*
};
SHADER_CONSTANT(SHADER_TYPES_EMITTER_FLAG_DOUBLE_SIDED, 1u); // it emits from both sides
// of a mirroring instance: its edges are swapped (so that their cross product faces its front), and so are the texture
// coordinates' corners its barycentrics weigh
SHADER_CONSTANT(SHADER_TYPES_EMITTER_FLAG_MIRRORED, 2u);

// a node of the tree over the emitter triangles (a light BVH, as pbrt's BVHLightSampler: Conty Estevez and Kulla's
// light tree), depth first: its first child right after it. what it holds is bounded by a box, a cone of the directions
// its triangles face (an axis and the cosine of its half angle; both ways if any is double sided) and their power (area
// times the luminance of their emission factor), which bound how much it may light a point (see EmitterImportance)
SHADER_PUBLIC struct EmitterNode
{
	alignas(16) FLOAT4(low); // xyz: its box's low corner; w: its power
	alignas(16) FLOAT4(high); // xyz: its box's high corner; w: the cosine of its cone's half angle
	// xyz: its cone's axis; w: SHADER_TYPES_EMITTER_NODE_* bits, and below them its second child's node or, a leaf, its triangle
	alignas(16) FLOAT4(axis);
};
SHADER_CONSTANT(SHADER_TYPES_EMITTER_NODE_LEAF, 0x80000000u);
SHADER_CONSTANT(SHADER_TYPES_EMITTER_NODE_DOUBLE_SIDED, 0x40000000u);
SHADER_CONSTANT(SHADER_TYPES_EMITTER_NODE_INDEX_MASK, 0x3fffffffu);
// the deepest a leaf is (the shaders' walk down to one stops there)
SHADER_CONSTANT(SHADER_TYPES_EMITTER_NODE_DEPTH_MOST, 64u);

// the threads of a traced pixel's group in the Emitter New pass, each a sample (see ComputeEmitterNew)
SHADER_CONSTANT(SHADER_TYPES_EMITTER_NEW_THREAD_COUNT, 16u);

// the frame's emitters (gEmitterData[frame])
SHADER_PUBLIC struct EmitterData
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
SHADER_CONSTANT(SHADER_TYPES_EMITTER_CAUSTIC_FIXED_POINT_SCALE, 4096.0);
SHADER_CONSTANT(SHADER_TYPES_EMITTER_CAUSTIC_CELL_WORD_COUNT, 8u);
// how many of the table's cells the Emitter Caustic Cells pass looks after each frame (1 in that many: see
// ComputeEmitterCausticCells)
SHADER_CONSTANT(SHADER_TYPES_EMITTER_CAUSTIC_CELL_SLICE_COUNT, 64u);

SHADER_CONSTANT(SHADER_TYPES_EMITTER_REFERENCE_SAMPLE_COUNT, 64u);

// clustered lighting: each view's frustum is a grid of clusters, SHADER_TYPES_CLUSTER_TILES_X by _Y tiles of the screen
// (by normalized device coordinates) and SHADER_TYPES_CLUSTER_SLICES slices of depth (logarithmic, see ClusterView), each
// with the lights that may reach it: gClusters[frame][view * SHADER_TYPES_CLUSTER_COUNT + cluster] is its first index
// into gClusterLights[frame] and its count, planned on the cpu each frame (see gfx/clusters.h). a fragment loops over
// its cluster's lights only, or over all of gLights where its view has no clusters (ClusterView::enabled 0)
SHADER_CONSTANT(SHADER_TYPES_CLUSTER_TILES_X, 16u);
SHADER_CONSTANT(SHADER_TYPES_CLUSTER_TILES_Y, 9u);
SHADER_CONSTANT(SHADER_TYPES_CLUSTER_SLICES, 24u);
SHADER_CONSTANT(SHADER_TYPES_CLUSTER_COUNT,
	(SHADER_TYPES_CLUSTER_TILES_X * SHADER_TYPES_CLUSTER_TILES_Y * SHADER_TYPES_CLUSTER_SLICES));
// the light indices gClusterLights holds per frame (past them, the views loop over all lights)
SHADER_CONSTANT(SHADER_TYPES_CLUSTER_LIGHT_INDEX_COUNT, (1u << 18u));

// how a view's clusters cut its frustum (gClusterViews[frame][view])
SHADER_PUBLIC struct ClusterView
{
	// xyz: the view's forward direction (unit length), w: so that dot(xyz, p) + w is a point's distance from the near
	// plane, which is sliced as floor(log2(1 + distance * depthInverseUnit) * depthScale)
	alignas(16) FLOAT4(depthPlane);
	alignas(4) FLOAT1(depthInverseUnit);
	alignas(4) FLOAT1(depthScale);
	alignas(4) UINT1(enabled); // 0: no clusters (the view loops over all lights)
	alignas(4) UINT1(padding);
};

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
