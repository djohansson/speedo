#pragma once

// indirect lighting (GiData, GiVoxel), the BVHs its rays and the traced passes trace, and the ray queries' watch

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <gfx/shaders/types/view.h>

// indirect lighting (see gi.slang and gfx/indirectlight.h): world space irradiance probes over a voxel radiance volume.
// the volume: a grid of voxels over the scene (GiData::volume*), voxelized from what doesn't move (gGiVoxels: albedo and
// occupancy, normal, emission per voxel), lit each frame into radiance and occupancy (gGiRadiance, a mip chain of levels
// each half the one below). the probes: a lattice over the volume (GiData::probe*), each tracing GiData::rayCount rays
// a frame through the radiance (a different subset of a fixed set every frame, see GiData::rayPhase), blended into what it holds
// (GiData::hysteresis): its irradiance along the axes (gGiIrradiance, an ambient cube) and the distance to what it sees per
// direction (gGiProbeDepth: an octahedral map of the mean and the mean square, for a visibility test), which the shading
// interpolates, each probe weighed by whether it sees the point (see ComputeGiResolve)
SHADER_CONSTANT(SHADER_TYPES_GI_GROUP_SIZE, 64u);
// the kernels' threads are dispatched in rows of this many (a dispatch has at most 65535 groups a dimension)
SHADER_CONSTANT(SHADER_TYPES_GI_ROW, 4096u);
// the threads a triangle of what moves is voxelized by, each taking its share of its samples (see ComputeGiVoxelize): what
// moves is a few draws' triangles, few of them long (a boat's hull and cabin, a few dozen triangles across some 10 m), and a
// thread a triangle left its wave's lanes to share a long one's samples while the other waves had ended, every frame;
// more parts idle more lanes on what moves as many small triangles (a skinned figure's tens of thousands)
SHADER_CONSTANT(SHADER_TYPES_GI_VOXELIZE_MOVING_PARTS, 8u);
// the lights that light the voxels, binned into a grid of cells over the volume (gGiLightCells: a first index and count
// into gGiLightIndices per cell)
SHADER_CONSTANT(SHADER_TYPES_GI_LIGHT_GRID, 16u);
// the clipmap: volumes of the same voxel counts, each level of voxels twice the size of the one before, the finest around
// the camera and the last over the scene (gGi[frame][clip]); a clip's rays and shadow rays that leave it go on through the
// coarser ones, and the shading takes the finest that holds a point. each of split screen's views has its own clips
// but the last, which they share: by level (every view's finest, then every view's next, ..., then the last), so that the
// clips a point is in, finest first, are those of a lower index (see GiData::coarser). at most this many levels
SHADER_CONSTANT(SHADER_TYPES_GI_LEVEL_COUNT, 4u);
SHADER_CONSTANT(SHADER_TYPES_GI_CLIP_COUNT, (1u + ((SHADER_TYPES_GI_LEVEL_COUNT - 1u) * SHADER_TYPES_SPLIT_VIEW_COUNT)));
// how far a clip that follows the eye moves at a time: this many of its probes (gi::kSnapProbes; the shading knows by it
// which of a clip's sides are clamped to the last clip's, see GiClipWeight)
SHADER_CONSTANT(SHADER_TYPES_GI_SNAP_PROBE_COUNT, 1u);
// the probes' irradiance over pi along +x, -x, +y, -y, +z and -z (an ambient cube, see GiIrradianceBasis and
// GiEvaluate) per probe and color
SHADER_CONSTANT(SHADER_TYPES_GI_IRRADIANCE_COUNT, 6u);
// the voxels' resolved probes (gGiVolumes): per color its faces +x, -x, +y and -y, then red's and green's +z and -z,
// then blue's and the weight (see GiSample)
SHADER_CONSTANT(SHADER_TYPES_GI_VOLUME_COUNT, 5u);
// a probe's depth map: an octahedral map of this many texels a side (gGiProbeDepth, DDGI's 16), each the mean distance
// to what the probe sees that way and the mean of its square (half2), in probe spacings, as far as
// SHADER_TYPES_GI_DEPTH_REACH spacings (the points it is tested for are within its cell: see ComputeGiResolve); a texel
// takes the rays near its direction by cos^SHADER_TYPES_GI_DEPTH_SHARPNESS of their angle to it (DDGI's 50: at 8x8 and
// 10 a texel toward a wall mixed the wall's distance with what is beyond it, and a sunlit probe outside the wall lit the
// points at its base inside). a probe's update handles SHADER_TYPES_GI_DEPTH_TEXELS_PER_THREAD texels a thread
SHADER_CONSTANT(SHADER_TYPES_GI_DEPTH_SIDE, 16u);
SHADER_CONSTANT(SHADER_TYPES_GI_DEPTH_SHARPNESS, 50.0);
SHADER_CONSTANT(SHADER_TYPES_GI_DEPTH_TEXELS_PER_THREAD, 4u);
SHADER_CONSTANT(SHADER_TYPES_GI_DEPTH_REACH, 3.0f);
// the flags (gGiFlags, see ComputeGiFlags): per voxel of this level of each clip (a block) SHADER_TYPES_GI_FLAG_WORD_COUNT
// words: in the first, bits 8 and up the last frame (GiData::frameStamp) anything was voxelized in it, bit 0 whether
// anything is in the 3x3x3 blocks around it, and bit 3 whether bit 0 is set within SHADER_TYPES_GI_FLAG_REACH blocks
// along each axis (bits 1 and 2 are the spread's steps along x and y), and bit 4 whether the surface cache traces and
// filters it this frame (SHADER_TYPES_GI_FLAG_CACHE_ACTIVE, see ComputeGiResolve); in the second, the last frame
// something moving was voxelized in it (see ComputeGiLight); in the third, the last frame a pixel's lookup read it
// (see GiMarkSeen)
SHADER_CONSTANT(SHADER_TYPES_GI_FLAG_LEVEL, 2u);
SHADER_CONSTANT(SHADER_TYPES_GI_FLAG_REACH, 4);
SHADER_CONSTANT(SHADER_TYPES_GI_FLAG_STAMP_SHIFT, 8u);
SHADER_CONSTANT(SHADER_TYPES_GI_FLAG_CACHE_ACTIVE, 16u);
SHADER_CONSTANT(SHADER_TYPES_GI_FLAG_WORD_COUNT, 3u);
// the uint4s of a surface cache's entry (see GiCacheLoad) and of its filter's record (see GiCacheLoadTap), a buffer each
// (gGiCache, gGiCacheRecords): as one buffer each they pass the binding range GiVoxelSurface's comment gives, in split screen
SHADER_CONSTANT(SHADER_TYPES_GI_CACHE_WORD_COUNT, 4u);
SHADER_CONSTANT(SHADER_TYPES_GI_CACHE_RECORD_WORD_COUNT, 3u);
// how the indirect lighting's rays find what they meet (GiData::trace): traversing the model's BVHs (gBvhNodes of what
// doesn't move, gBvhMovingNodes of what does, see bvh.slang; the default), reading the voxels' radiance where they hit,
// or walking the voxels (View > Rendering Features > Global Illumination... > Rays, SPEEDO_GI_TRACE=voxels; see GiMarch)
SHADER_CONSTANT(SHADER_TYPES_GI_TRACE_VOXELS, 0u);
SHADER_CONSTANT(SHADER_TYPES_GI_TRACE_BVH, 1u);
// the BVH (gBvhNodes and gBvhTriangles, see gfx/bvh.h): tinybvh's CWBVH, a node 5 float4, a triangle 4 (Baldwin and
// Weber's transform's 3 rows, then x the sign of the normal's largest component, y the flags below, z its first index in
// the model's index buffer, w its index among the triangles built)
SHADER_CONSTANT(SHADER_TYPES_BVH_NODE_FLOAT4_COUNT, 5u);
SHADER_CONSTANT(SHADER_TYPES_BVH_TRIANGLE_FLOAT4_COUNT, 4u);
// the moving BVH (gBvhMovingNodes and gBvhMovingTriangles, see gfx::bvh::Moving): tinybvh's BVH_GPU, a node 4 float4 (Aila
// and Laine's: the children's bounds), a triangle 3 (its first corner and the edges from it; w: its index, its flags,
// its first index)
SHADER_CONSTANT(SHADER_TYPES_BVH2_NODE_FLOAT4_COUNT, 4u);
SHADER_CONSTANT(SHADER_TYPES_BVH2_TRIANGLE_FLOAT4_COUNT, 3u);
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
SHADER_CONSTANT(SHADER_TYPES_BVH_TRACE_MASK_STATIC, 1u);
SHADER_CONSTANT(SHADER_TYPES_BVH_TRACE_MASK_MOVING, 2u);
SHADER_CONSTANT(SHADER_TYPES_BVH_TRACE_MASK_GLASS, 4u);
SHADER_CONSTANT(SHADER_TYPES_BVH_TRACE_INSTANCE_MOVING, 1u);
SHADER_CONSTANT(SHADER_TYPES_BVH_TRACE_INSTANCE_GLASS, 2u);
SHADER_CONSTANT(SHADER_TYPES_BVH_TRACE_INSTANCE_MOVING_GLASS, 3u);
// diagnostic (HARDWARE_RAY_QUERY_WATCH, SPEEDO_RAY_QUERY_WATCH=1, see gfx/rayquerywatch.h): what the ray queries of compute
// shaders do, in gRayQueryWatch (host visible), for a crash report to tell after the gpu hung. the queries begun and ended,
// the most candidates one took, the queries begun while their slot was taken, then a slot per query in flight: a query
// claims the slot its ticket (the count begun before it) names if that is free, and frees it once it ends, so that a slot
// still claimed after a hang is a query that never ended. written with atomics, which reach memory as they happen
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_BEGUN, 0u);
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_ENDED, 1u);
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_MAX_CANDIDATES, 2u);
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_UNRECORDED, 3u);
// the replayed rays that hit something (SPEEDO_RAY_QUERY_REPLAY, see ComputeRayQueryReplay)
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_REPLAY_HITS, 4u);
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_HEADER_COUNT, 8u);
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_SLOT_COUNT, 1024u);
// a slot's words: its ticket + 1 (0: free); the frame index, and bits 8 and 9 any hit and moving; the candidates taken so
// far (every 16th); the origin (3) and direction (3); tmax; the dispatch's giClip and giStep (bits 8 up); and its stage
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_SLOT_WORD_COUNT, 12u);
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_STAGE_BEGUN, 1u); // before TraceRayInline
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_STAGE_TRACED, 2u); // after it, before Proceed first returned
SHADER_CONSTANT(SHADER_TYPES_RAY_QUERY_WATCH_STAGE_CANDIDATES, 3u); // Proceed returned a candidate
SHADER_CONSTANT(SHADER_TYPES_BVH_TRIANGLE_FLAG_DOUBLE_SIDED, 1u);
// alpha masked: a ray passes where its material's texture alpha is below its cutoff (see GiAlphaMask)
SHADER_CONSTANT(SHADER_TYPES_BVH_TRIANGLE_FLAG_ALPHA_MASKED, 2u);
// glass: of a transmissive surface, in the BVHs among the rest (gfx/bvh.h; the ray queries' is a structure of its own):
// the rays through glass alone meet it (SHADER_TYPES_BVH_TRACE_MASK_GLASS, see BvhMasked), every other ray passes (GiAlphaMask)
SHADER_CONSTANT(SHADER_TYPES_BVH_TRIANGLE_FLAG_GLASS, 4u);
// the flags' bits from here up: its material's index in gMaterialData
SHADER_CONSTANT(SHADER_TYPES_BVH_TRIANGLE_MATERIAL_SHIFT, 8u);
// the mip level a masked triangle's alpha is read at (incoherent rays: a level below the finest, for the cache)
SHADER_CONSTANT(SHADER_TYPES_BVH_ALPHA_LEVEL, 1.0);
// the world cache's storage (gGiWorld, uints): its counters of the frame (from 0, cleared each frame: the slots of sums
// taken, the samples added, the cells made, the cells taken back from what wasn't added to lately, the samples a level
// found no cell for (every one probed added to this frame: a policy's, reported), that found no slot (the slots'
// capacity) and that a cell's sums couldn't hold (more than SHADER_TYPES_GI_WORLD_SLOT_SAMPLE_COUNT a frame), the last two failing
// hard), then the cells (SHADER_TYPES_GI_WORLD_CELL_WORD_COUNT each), then the slots
// (SHADER_TYPES_GI_WORLD_SLOT_WORD_COUNT each)
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_SLOTS, 0u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_SAMPLES, 1u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_CELLS_MADE, 2u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_CELLS_TAKEN, 3u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_NO_CELL, 4u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_NO_SLOT, 5u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_SLOT_FULL, 6u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_COUNTER_COUNT, 8u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_CELL_WORD_COUNT, 37u);
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_SLOT_WORD_COUNT, 28u);
// the most samples a slot's sums hold in a frame (each at most GI_WORLD_SAMPLE_MAX of 32 bits' fixed point)
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_SLOT_SAMPLE_COUNT, 4096u);
// what the probes' update counts (gGiStatistics[frame], host visible): the probes traced this frame, which the next
// frame's rays per probe are budgeted by (see Renderer::InternalPlanGi)
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_ACTIVE_PROBES, 0u);
// diagnostic: rays whose walk hit its step cap (see GiMarch), and the last one's origin and direction
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CAPPED_RAYS, 1u);
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CAPPED_ORIGIN, 2u);
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CAPPED_DIRECTION, 5u);
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CAPPED_STATE, 8u); // clip, t, endHere, boxExit, voxel xyz, travelled
// the world position under the pixel dumped (GiData::dumpPixel), which ComputeMain unprojects: xyz, then 1 once written
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_DUMP_POINT, 12u);
// diagnostic: rays whose BVH traversal hit its step cap (see BVH_MAX_STEP_COUNT)
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CAPPED_BVH_RAYS, 16u);
// the surface cache's blocks near a surface (each wants a page) and those a lookup read (each wants a record), which the
// pools grow to hold (see Renderer::InternalPlanGi)
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CACHE_BLOCKS, 17u);
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CACHE_ACTIVE_BLOCKS, 18u);
// and per clip (SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT words each from here: its probes traced, its blocks wanting a page, and
// the voxels its probes were resolved into, a sixteenth of them counted, see GiResolve and GiData::probes), since a
// frame updates only some of the clips (see GiData::updated): the ray budget and the cache's pool go by every clip's, as
// each last counted
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CLIP_FIRST, 20u);
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT, 3u);
// and the world cache's counters of the frame (gGiWorld's, copied by ComputeGiWorldFold: SHADER_TYPES_GI_WORLD_COUNTER_*)
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_WORLD_FIRST,
	(SHADER_TYPES_GI_STATISTIC_CLIP_FIRST + (SHADER_TYPES_GI_STATISTIC_CLIP_WORD_COUNT * SHADER_TYPES_GI_CLIP_COUNT)));
// and its table's occupancy, a 32nd of its cells a frame in turn (SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT, by ComputeGiWorldFold):
// the cells that hold a key (the table only fills: a cell is made where none was or taken back from the stalest
// probed) and those of them added to within kGiWorldStaleReach frames, which the lookups and the filter still take
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_WORLD_HELD,
	(SHADER_TYPES_GI_STATISTIC_WORLD_FIRST + SHADER_TYPES_GI_WORLD_COUNTER_COUNT));
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_WORLD_LIVE, (SHADER_TYPES_GI_STATISTIC_WORLD_HELD + 1u));
SHADER_CONSTANT(SHADER_TYPES_GI_WORLD_OCCUPANCY_SWEEP_COUNT, 32u);
// and how much the clouds' shadow changes about the eye (ComputeCloudShadow's, not the indirect lighting's own, which
// follows it: see Renderer::myCloudShadowRate): the sum over the texels counted of what the shadow differs by across
// SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH either side of each along the wind, in SHADER_TYPES_CLOUD_SHADOW_CHANGE_SCALE-ths
// of the light, and how many were counted
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW, (SHADER_TYPES_GI_STATISTIC_WORLD_LIVE + 1u));
SHADER_CONSTANT(SHADER_TYPES_CLOUD_SHADOW_CHANGE_SCALE, 4096.0f);
// how far either side of a place along the wind the shadow's change there is taken across (km: see CloudShadowFrames)
SHADER_CONSTANT(SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH, 0.02f);
// and how many of the final gather's traced pixels wanted more than a ray, of what moves (see GiNearMovingRayCount):
// those that wanted 2 at least, 3 at least and so on to SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT, a word each, whatever the
// frame let them take (GiData::nearMovingRayCount, which the frames after set by them)
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS, (SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW + 2u));
// the most rays a frame such a pixel takes
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT, 4u);
SHADER_CONSTANT(SHADER_TYPES_GI_STATISTIC_COUNT,
	(SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS + SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT - 1u));
// a probe dumped for debugging (SPEEDO_GI_DUMP=<x,y,z>: per clip the probe nearest the point writes its state after
// gGiStatistics[frame]'s statistics, SHADER_TYPES_GI_DUMP_FLOAT_COUNT floats per clip: its position (3), offset (3), age, inside, the
// rays that met a surface's back, the rays, then its depth map's texels' means; the resolve at the point's voxel; and
// from SHADER_TYPES_GI_DUMP_CACHE_FIRST the point's voxel's surface cache entry, see GiCacheUpdate: its samples and inside rays, its
// rays' origin, the voxel's center, open side and light per face, and the frame's first 8 rays; and from
// SHADER_TYPES_GI_DUMP_AROUND_FIRST the 27 voxels around the point's, x then y then z, SHADER_TYPES_GI_DUMP_AROUND_FLOAT_COUNT floats each: what
// wrote it, its normal (3), the volumes' light along +x, -x, +y, -y, +z, -z (luminance, by its weight), the share of
// far sides and the weight, and the voxel's own radiance (luminance) and its fourth component)
SHADER_CONSTANT(SHADER_TYPES_GI_DUMP_FLOAT_COUNT, 918u);
SHADER_CONSTANT(SHADER_TYPES_GI_DUMP_CACHE_FIRST, 451u);
SHADER_CONSTANT(SHADER_TYPES_GI_DUMP_AROUND_FIRST, 540u);
SHADER_CONSTANT(SHADER_TYPES_GI_DUMP_AROUND_FLOAT_COUNT, 14u);

// a voxel, stored as two halves of 8 bytes, a buffer each (gGiVoxels, gGiVoxelEmission: see GiLoadVoxel): as one, split
// screen's clips (a set per view) were past a storage buffer's binding range where maxStorageBufferRange is 128 MiB, the
// least Vulkan allows (lavapipe)
SHADER_PUBLIC struct GiVoxelSurface
{
	alignas(4) UINT1(albedo); // rgba8: the diffuse albedo, linear, and 255 in a where something is
	alignas(4) UINT1(normal); // the normal, octahedral, with where its side's surface is (see GiPackVoxelNormal)
};

SHADER_PUBLIC struct GiVoxelEmission
{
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
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_ON, 1u);
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_SCREEN, 2u);
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_FAR_APART, 4u);
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_REFERENCE, 8u);
// and its filter guided: the taps weighed by how the last frame's light at them, filtered without, agrees with that at
// the pixel (SPEEDO_GI_GATHER_GUIDED=0 without, see GiNearFilter): the filter keeps the frame's for the next
// (SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE), and the last frame left one (GUIDE_KNOWN)
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_GUIDED, 16u);
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_GUIDE_KNOWN, 32u);
// and its rays resampled, ReSTIR GI's way (SPEEDO_GI_GATHER_RESTIR=0 without, see ginear.slang's GiNearRestir; the sky's
// light is then not apart from the rest), and the last frame left its reservoirs (RESTIR_KNOWN)
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_RESTIR, 64u);
SHADER_CONSTANT(SHADER_TYPES_GI_NEAR_GATHER_RESTIR_KNOWN, 128u);

SHADER_PUBLIC struct GiData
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
	alignas(4) UINT1(padding2); // to the struct's 16 byte alignment, explicit (see asset/shaders/shared.h)
};

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
