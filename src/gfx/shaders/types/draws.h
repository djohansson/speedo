#pragma once

// the draws: what each needs (DrawRecord), their indirect commands, the gpu's culling and the depth pyramids

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

// (the vertices, VertexP3fN3fTa4fT014fC4f, SkinVertex and MorphDelta, are asset's: asset/shaders/vertex.h)

SHADER_CONSTANT(SHADER_TYPES_NOT_SKINNED, 0xffffffffu);

// how many draws a frame's gDrawRecords holds to begin with (the draw lists' items, see DrawList): it grows to hold them
SHADER_CONSTANT(SHADER_TYPES_DRAW_RECORD_COUNT, (1u << 15u));

// what a draw needs that differs from the draw before (gDrawRecords[frame][first instance]: each draw, direct or
// indirect, names its record by its first instance, SV_StartInstanceLocation, which SV_InstanceID doesn't count): its
// material, its instances, and its skin and morph targets. read by the vertex stage, which hands the material on
SHADER_PUBLIC struct DrawRecord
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
SHADER_CONSTANT(SHADER_TYPES_DRAW_FLAG_MOVES, 1u);
// its topology is a triangle list: the visibility buffer's shading reconstructs its pixels (see ComputeMainVisibility; points
// and lines are drawn as before)
SHADER_CONSTANT(SHADER_TYPES_DRAW_FLAG_TRIANGLES, 2u);
// the ocean's surface (see OceanPlaceVertex): its vertices from SV_VertexID, no index buffer, its instance a level of the
// clipmap from its record's firstIndex up (its finest level's draw, then the rings')
SHADER_CONSTANT(SHADER_TYPES_DRAW_FLAG_OCEAN, 4u);
// the ocean's spray (see OceanSprayVertex): SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES quads a burst of gOceanSpray,
// SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES an instance, its vertices from the index buffer's values (the renderer's spray
// indices: four vertices a quad), drawn by the Ocean Spray Draw pass alone
SHADER_CONSTANT(SHADER_TYPES_DRAW_FLAG_SPRAY, 8u);
// the Ocean Light volume's beams (see OceanLightVertex): a vertex a point of its grid (gOceanLightGrid), from the renderer's
// grid indices, an instance a slice, drawn by the Ocean Light Draw pass alone
SHADER_CONSTANT(SHADER_TYPES_DRAW_FLAG_OCEAN_LIGHT, 16u);
// the seabed (see SeabedPlaceVertex): the ocean's surface's clipmap laid flat at its depth, its draws as the surface's
SHADER_CONSTANT(SHADER_TYPES_DRAW_FLAG_SEABED, 32u);
// the visibility buffer's shading's tiles, of this many pixels a side (its kernels' thread groups): one with a pixel of a
// material with an extended layer is left to the generic kernel (see gVisibilityTiles)
SHADER_CONSTANT(SHADER_TYPES_VISIBILITY_TILE_SIZE, 8u);

// an indexed indirect draw's command (VkDrawIndexedIndirectCommand's layout)
SHADER_PUBLIC struct DrawIndexedIndirectCommand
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
SHADER_CONSTANT(SHADER_TYPES_CULL_GROUP_SIZE, 64u);
// what a job keeps of its list's draws in view (CullJob::kind): all of them; those seen last frame (gCullVisibility),
// the main pass's first draws, which the depth pyramid is made of; those the pyramid doesn't hide that weren't drawn
// first (and whether each is seen, for the next frame); those the pyramid doesn't hide (the transmissive phase's)
SHADER_CONSTANT(SHADER_TYPES_CULL_JOB_FRUSTUM, 0u);
SHADER_CONSTANT(SHADER_TYPES_CULL_JOB_EARLY, 1u);
SHADER_CONSTANT(SHADER_TYPES_CULL_JOB_LATE, 2u);
SHADER_CONSTANT(SHADER_TYPES_CULL_JOB_PYRAMID, 3u);
// with the depth reprojected from the last frame (see ComputeDepthReproject) as the pyramid's: those it doesn't hide,
// drawn first (and marked so in gCullVisibility), then of the rest, those the pyramid of what was drawn doesn't hide
SHADER_CONSTANT(SHADER_TYPES_CULL_JOB_HYBRID_EARLY, 4u);
SHADER_CONSTANT(SHADER_TYPES_CULL_JOB_HYBRID_LATE, 5u);
// what the occlusion culling decided in a frame, per draw and view (gCullStatistics[frame], a group of these per
// CullJob::statistics: the main views', then the shadow views'): drawn before the pyramid (or in one phase), opaque and
// blended draws drawn after it, and the draws in view it hid; and of every culling job (frustum only too), the draws
// outside the view's frustum (counted by the job that decides last: once per draw and view) and the triangles of the
// draws kept (times their instances)
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_EARLY, 0u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_LATE, 1u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED, 2u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_HIDDEN, 3u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_FRUSTUM, 4u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_TRIANGLES, 5u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_COUNT, 6u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_MAIN, 0u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_SHADOW, 1u);
SHADER_CONSTANT(SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT, 2u);
// the depth pyramid (ComputeDepthPyramid, see the Depth Pyramid pass): the main depth's farthest per texel, from the
// main depth at level 0 (a copy) up to 1x1, each level a storage image of gDepthPyramid, which occlusion reads
SHADER_CONSTANT(SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT, 16u);
// and the shadow atlas's (gShadowDepthPyramid: half the atlas at level 0), which the shadow views' occlusion reads. the
// atlas's tiles are power of two squares aligned to their size, so a level whose texels are no bigger than a tile reads
// that tile alone (CullView::maxLevel)
SHADER_CONSTANT(SHADER_TYPES_SHADOW_DEPTH_PYRAMID_LEVEL_COUNT, 12u);
SHADER_CONSTANT(SHADER_TYPES_DEPTH_PYRAMID_GROUP_SIZE, 8u);
// the depth reprojection: a thread per pixel, as the pyramid's
SHADER_CONSTANT(SHADER_TYPES_DEPTH_REPROJECT_GROUP_SIZE, 8u);

SHADER_PUBLIC struct CullCandidate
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

SHADER_PUBLIC struct CullJob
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
SHADER_PUBLIC struct CullView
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

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
