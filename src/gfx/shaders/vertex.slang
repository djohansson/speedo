// the vertex stage: morph targets, skinning, the vertex interfaces, and VertexZPrepass and VertexMain. a part of shaders.slang

implementing speedo;

#include "bindings.h"

// a vertex moved by its submesh's morph targets: each target's deltas (see MorphDelta) times the target's weight
void Morph(DrawRecord draw, uint vertexId, uint frameIndex, inout float3 position, inout float3 normal, inout float3 tangent)
{
	uint count = draw.morphTargetCount;
	uint row = draw.morphDeltaBase + (vertexId - draw.morphFirstVertex) * count;
	for (uint t = 0; t < count; t++)
	{
		float weight = gMorphWeights[frameIndex][draw.morphWeightBase + t];
		if (weight == 0.0)
			continue;
		MorphDelta delta = gMorphDeltas[row + t];
		position += weight * delta.position.xyz;
		normal += weight * delta.normal.xyz;
		tangent += weight * delta.tangent.xyz;
	}
}

// a skinned vertex's matrix: its joints' matrices by its weights (see SkinVertex), from mesh to world space
float4x4 SkinMatrix(uint vertexId, uint frameIndex, uint jointBase)
{
	SkinVertex skin = gSkinVertices[vertexId];
	float4x4 result = 0;
	for (uint i = 0; i < 4; i++)
	{
		uint shift = (i % 2) * 16;
		uint joint = (skin.joints[i / 2] >> shift) & 0xffffu;
		float weight = float((skin.weights[i / 2] >> shift) & 0xffffu) / 65535.0;
		if (weight > 0.0)
			result += weight * gJointMatrices[frameIndex][jointBase + joint];
	}
	return result;
}

// a vertex's world position in a draw, at one of its instances: morphed, skinned, then by the instance's transform (as
// VertexMain places it; the indirect lighting's voxelizer places what moves the same way)
float3 WorldPosition(DrawRecord draw, uint vertexId, uint instance, uint frameIndex)
{
	VertexP3fN3fTa4fT014fC4f v = gVertexBuffer[vertexId];
	float3 position = v.position;
	if (draw.morphTargetCount > 0)
	{
		float3 normal = v.normal;
		float3 tangent = v.tangent.xyz;
		Morph(draw, vertexId, frameIndex, position, normal, tangent);
	}
	if (draw.jointBase != SHADER_TYPES_NOT_SKINNED)
		position = mul(SkinMatrix(vertexId, frameIndex, draw.jointBase), float4(position, 1.0)).xyz;
	return mul(gModelInstances[frameIndex][draw.modelInstanceId + instance].modelTransform, float4(position, 1.0)).xyz;
}

struct InputStream : IInputStream
{
	uint vertexId : SV_VertexID;
	uint instanceId : SV_InstanceID;
	uint drawRecord : SV_StartInstanceLocation; // the draw's first instance: its DrawRecord (see gDrawRecords)
};

struct VertexZPrepassOutput : IInterpolants
{
	float4 hPos : SV_Position;
};

// each field with a semantic: Metal links the stages by their names, and VertexMain's output nests this struct, which
// slang names otherwise by where a field is (and its Metal target crashes on unnamed nested fields, slang 2026.22, see
// docs/backends-plan.md). SPIR-V's locations don't change with them
struct VertexOutput : IInterpolants
{
	VertexP3fN3fTa4fT014fC4f vertex : VERTEX;
	float4 hPos : SV_Position;
	// the instance transform's scale (the cube root of its volume scale), for KHR_materials_volume's thickness
	float modelScale : MODEL_SCALE;
	// the draw's material (see DrawRecord), for the fragment stage
	nointerpolation uint materialId : MATERIAL_ID;
	// where the point was in the last frame, in world space (where it moves, see SHADER_TYPES_DRAW_FLAG_MOVES; else where it is)
	float3 previousPosition : PREVIOUS_POSITION;
	// the draw's record (gDrawRecords') and its instance above the record's primitive bits, which the pre-pass writes to
	// the visibility buffer with the triangle (see FragmentPrepass)
	nointerpolation uint drawRecord : DRAW_RECORD;
	nointerpolation uint visibilityInstance : VISIBILITY_INSTANCE;
};

// VertexOutput, and what only the vertex stage writes (a system value the fragment stage can't take as input)
struct VertexMainOutput
{
	VertexOutput varyings;
	// points are a pixel (vulkan needs the size written for point lists; D3D has none, its points a pixel always)
#if !defined(SHADER_TARGET_NO_POINT_SIZE)
	float pointSize : SV_PointSize;
#endif
};

[shader("vertex")]
VertexZPrepassOutput VertexZPrepass(InputStream input)
{
	VertexZPrepassOutput output;

	uint frameIndex = gPushConstants.frameIndex;
	DrawRecord draw = gDrawRecords[frameIndex][input.drawRecord];

	ViewData view = gViewData[frameIndex][gPushConstants.viewId];

	float3 worldPosition = WorldPosition(draw, input.vertexId, input.instanceId, frameIndex);

	output.hPos = ClipSpace(mul(view.viewProjection, float4(worldPosition, 1.0)));
	
	return output;
}

// a vertex of a draw at one of its instances as the fragment stage takes it, in world space (all but hPos and
// previousPosition, which VertexMain adds): VertexMain's, and the visibility buffer's shading places its pixel's
// triangle's corners so (see ComputeMainVisibility)
VertexOutput PlaceVertex(DrawRecord draw, uint drawRecord, uint vertexId, uint instance, ModelInstance i, uint frameIndex)
{
	VertexOutput output;

	VertexP3fN3fTa4fT014fC4f v = gVertexBuffer[vertexId];

	// morph targets move the vertices first (in the space they are stored in), then skinned vertices move with their joints (in world space), before the instance's transform (the identity for them).
	// the normals and tangents go by the same matrix, which is exact for joints without non-uniform scale.
	float3 position = v.position;
	float3 normal = v.normal;
	float3 tangent = v.tangent.xyz;
	if (draw.morphTargetCount > 0)
		Morph(draw, vertexId, frameIndex, position, normal, tangent);
	if (draw.jointBase != SHADER_TYPES_NOT_SKINNED)
	{
		float4x4 skin = SkinMatrix(vertexId, frameIndex, draw.jointBase);
		position = mul(skin, float4(position, 1.0)).xyz;
		normal = mul(skin, float4(normal, 0.0)).xyz;
		tangent = mul(skin, float4(tangent, 0.0)).xyz;
	}

	output.vertex.position = mul(i.modelTransform, float4(position, 1.0)).xyz;
	output.vertex.normal = mul(i.inverseTransposeModelTransform, float4(normal, 0.0)).xyz;
	// a mirroring transform flips the handedness of the tangent frame
	float3x3 linear = float3x3(i.modelTransform[0].xyz, i.modelTransform[1].xyz, i.modelTransform[2].xyz);
	output.vertex.tangent = float4(mul(linear, tangent), determinant(linear) < 0.0 ? -v.tangent.w : v.tangent.w);
	output.vertex.texCoord01 = v.texCoord01;
	output.vertex.color = v.color;
	output.modelScale = pow(abs(determinant(linear)), 1.0 / 3.0);
	output.materialId = draw.materialId;
	output.drawRecord = drawRecord;
	output.visibilityInstance = instance << draw.primitiveBits;
	return output;
}

// (its instance read here)
VertexOutput PlaceVertex(DrawRecord draw, uint drawRecord, uint vertexId, uint instance, uint frameIndex)
{
	return PlaceVertex(draw, drawRecord, vertexId, instance, gModelInstances[frameIndex][draw.modelInstanceId + instance], frameIndex);
}

[shader("vertex")]
VertexMainOutput VertexMain(InputStream input)
{
	uint frameIndex = gPushConstants.frameIndex;
	DrawRecord draw = gDrawRecords[frameIndex][input.drawRecord];

	ViewData view = gViewData[frameIndex][gPushConstants.viewId];

	// the sea's spray: its drops' sprites (the Ocean Spray Draw pass's alone)
	if (!Skipped(SHADER_TYPES_LAYERS_OCEAN) && (draw.flags & SHADER_TYPES_DRAW_FLAG_SPRAY) != 0u)
	{
		VertexOutput spray = OceanSprayVertex(draw, input.drawRecord, input.vertexId, input.instanceId, gPushConstants.viewId, frameIndex);
		spray.hPos = ClipSpace(mul(view.viewProjection, float4(spray.vertex.position, 1.0)));
#if defined(SHADER_TARGET_NO_POINT_SIZE)
		return { spray };
#else
		return { spray, 1.0 };
#endif
	}

	// the Ocean Light volume's beams: into its slices' tiles, not a view (the Ocean Light Draw pass's alone)
	if (!Skipped(SHADER_TYPES_LAYERS_OCEAN) && (draw.flags & SHADER_TYPES_DRAW_FLAG_OCEAN_LIGHT) != 0u)
	{
		VertexOutput beam = OceanLightVertex(draw, input.drawRecord, input.vertexId, input.instanceId, frameIndex);
#if defined(SHADER_TARGET_NO_POINT_SIZE)
		return { beam };
#else
		return { beam, 1.0 };
#endif
	}

	// the sea's surface and the seabed: their vertices their own (the pre-pass's alone, and the main pass's without the
	// visibility buffer)
	if (!Skipped(SHADER_TYPES_LAYERS_OCEAN) && (draw.flags & (SHADER_TYPES_DRAW_FLAG_OCEAN | SHADER_TYPES_DRAW_FLAG_SEABED)) != 0u)
	{
		VertexOutput ocean = OceanPlaceVertex(draw, input.drawRecord, input.vertexId, input.instanceId, gPushConstants.viewId, frameIndex, true);
		ocean.hPos = ClipSpace(mul(view.viewProjection, float4(ocean.vertex.position, 1.0)));
#if defined(SHADER_TARGET_NO_POINT_SIZE)
		return { ocean };
#else
		return { ocean, 1.0 };
#endif
	}

	VertexOutput output = PlaceVertex(draw, input.drawRecord, input.vertexId, input.instanceId, frameIndex);
	float3 worldPosition = output.vertex.position;

	// the shadow pass draws from its shadow views instead
	float4x4 viewProjection = gPushConstants.shadowView != SHADER_TYPES_NO_SHADOW
		? gShadowViews[frameIndex][gPushConstants.shadowView].viewProjection
		: view.viewProjection;
	output.hPos = ClipSpace(mul(viewProjection, float4(worldPosition, 1.0)));
	// the last frame's buffers are its slot's, the one before (what moves writes its instances, joints and weights per
	// frame slot; what doesn't binds one buffer in every slot)
	output.previousPosition = worldPosition;
	if ((draw.flags & SHADER_TYPES_DRAW_FLAG_MOVES) != 0u)
		output.previousPosition = WorldPosition(draw, input.vertexId, input.instanceId, (frameIndex + SHADER_TYPES_FRAME_COUNT - 1u) % SHADER_TYPES_FRAME_COUNT);

#if defined(SHADER_TARGET_NO_POINT_SIZE)
	return { output };
#else
	return { output, 1.0 };
#endif
}
