#pragma once

//NOLINTBEGIN(modernize-avoid-c-arrays)

// the vertices the importers make (asset's meshes) as the gpu reads them, which gfx's main layout (shaders.slang) includes
#include <asset/shaders/shared.h>

#ifdef __cplusplus
extern "C"
{
#endif

SHADER_PUBLIC struct VertexP3fN3fTa4fT014fC4f
{
	alignas(16) FLOAT3(position);
	alignas(4) FLOAT1(padding0); // std430's after a FLOAT3, explicit (see shared.h)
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
SHADER_PUBLIC struct SkinVertex
{
	alignas(8) UINT2(joints); // 4 x 16 bit joint indices into its skin, low half first
	alignas(8) UINT2(weights); // 4 x 16 bit unorm weights, summing to 1
};

// a vertex's deltas for one morph target, transformed like the vertex: gMorphDeltas holds a row of
// DrawRecord::morphTargetCount of them per vertex of an animated morph submesh, from morphDeltaBase for its vertices
// from morphFirstVertex, added to the vertex by the target's weight (gMorphWeights[frame][morphWeightBase + target])
SHADER_PUBLIC struct MorphDelta
{
	alignas(16) FLOAT4(position);
	alignas(16) FLOAT4(normal);
	alignas(16) FLOAT4(tangent);
};

#ifdef __cplusplus
}
#endif

//NOLINTEND(modernize-avoid-c-arrays)
