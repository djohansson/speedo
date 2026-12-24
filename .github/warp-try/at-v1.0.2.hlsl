#pragma pack_matrix(column_major)
#ifdef SLANG_HLSL_ENABLE_NVAPI
#include "nvHLSLExtns.h"
#endif

#ifndef __DXC_VERSION_MAJOR
// warning X3557: loop doesn't seem to do anything, forcing loop to unroll
#pragma warning(disable : 3557)
#endif

struct PushConstants_0
{
    uint frameIndex_0;
    uint viewId_0;
    uint lightCount_0;
    float exposure_0;
    float environmentIntensity_0;
    float environmentRotation_0;
    uint viewCount_0;
    uint environmentBackdrop_0;
    uint framebufferWidth_0;
    uint oitNodeCapacity_0;
    uint tonemapper_0;
    uint shadowView_0;
    uint shadows_0;
    uint scatter_0;
    uint uiBlurRectCount_0;
    uint cullJobBase_0;
    uint depthPyramidLevel_0;
    uint depthPyramidSource_0;
    uint framebufferHeight_0;
    uint previousWidth_0;
    uint previousHeight_0;
    uint mainViewCount_0;
    uint giStep_0;
    uint giClip_0;
    uint debugView_0;
    uint outputIndex_0;
    uint prepassImages_0;
    uint upscale_0;
    uint visibilityTiles_0;
    uint traced_0;
    float metersPerUnit_0;
    uint lens_0;
};

cbuffer gPushConstants_0 : register(b0)
{
    PushConstants_0 gPushConstants_0;
}
struct MaterialData_0
{
    float4 color_0;
    float4 emissive_0;
    float4 specularColor_0;
    float4 clearcoat_0;
    float4 sheen_0;
    float4 transmission_0;
    float4 attenuationColor_0;
    float4 anisotropy_0;
    float4 iridescence_0;
    float4 diffuseTransmission_0;
    uint flags_0;
    float alphaCutoff_0;
    float normalScale_0;
    uint baseColorView_0;
    uint alphaView_0;
    uint normalView_0;
    uint emissiveView_0;
    uint occlusionView_0;
    float metallic_0;
    float roughness_0;
    uint metallicRoughnessView_0;
    float specular_0;
    uint specularView_0;
    uint specularColorView_0;
    uint clearcoatView_0;
    uint clearcoatRoughnessView_0;
    uint clearcoatNormalView_0;
    uint sheenColorView_0;
    uint sheenRoughnessView_0;
    uint transmissionView_0;
    uint thicknessView_0;
    uint anisotropyView_0;
    uint iridescenceView_0;
    uint iridescenceThicknessView_0;
    uint diffuseTransmissionView_0;
    uint diffuseTransmissionColorView_0;
    float retroreflection_0;
    uint retroreflectionView_0;
    float4 multiscatterColor_0;
    uint multiscatterColorView_0;
    float checker_0;
    uint padding0_0;
    uint padding1_0;
};

StructuredBuffer<MaterialData_0 > gSetMaterial_gMaterialData_0 : register(t0, space6);

struct TextureView_0
{
    float4 uTransform_0;
    float4 vTransform_0;
    uint textureId_0;
    uint samplerId_0;
    uint texCoordSet_0;
    uint flags_1;
};

StructuredBuffer<TextureView_0 > gSetMaterial_gTextureViews_0 : register(t1, space6);

struct ViewData_0
{
    float4x4 viewProjection_0;
    float4 eyePosition_0;
    float4x4 inverseViewProjection_0;
    float4 viewport_0;
    float4x4 previousViewProjection_0;
    float4 previousEyePosition_0;
    float4 jitter_0;
    float textureLodBias_0;
    float exposure_1;
    float scotopic_0;
    uint flags_2;
    uint stillFrameCount_0;
    uint padding0_1;
    uint padding1_1;
    uint padding2_0;
};

StructuredBuffer<ViewData_0 >  gSetView_gViewData_0[int(4)] : register(t0, space5);

Texture2D<float4 >  gSetGlobalTextures_gTextures_0[int(1024)] : register(t0, space2);

Texture3D<float4 >  gSetGlobalTextures_gGiVolumes_0[int(5)] : register(t1025, space2);

Texture3D<float4 >  gSetGlobalTextures_gAerialPerspective_0[int(2)] : register(t1031, space2);

Texture3D<float4 > gSetGlobalTextures_gFogVolume_0 : register(t1035, space2);

SamplerState  gSetGlobalSamplers_gSamplers_0[int(64)] : register(s0, space4);

struct ModelInstance_0
{
    float4x4 modelTransform_0;
    float4x4 inverseTransposeModelTransform_0;
};

StructuredBuffer<ModelInstance_0 >  gSetModelInstances_gModelInstances_0[int(4)] : register(t0, space7);

struct LightData_0
{
    float4 positionRange_0;
    float4 direction_0;
    float4 intensity_0;
    float spotScale_0;
    float spotOffset_0;
    uint type_0;
    float size_0;
};

StructuredBuffer<LightData_0 > gSetModelInstances_gLights_0 : register(t4, space7);

struct EnvironmentData_0
{
    float4  irradiance_0[int(9)];
    uint textureId_1;
    uint samplerId_1;
    float levelCount_0;
    float sheenLevelCount_0;
    float4 skySun_0;
    float4 skySunRadiance_0;
    float4 skyAtmosphere_0;
    float4 skyMoon_0;
    float4 skyMoonRadiance_0;
    float4 skyNight_0;
};

StructuredBuffer<EnvironmentData_0 > gSetModelInstances_gEnvironment_0 : register(t13, space7);

struct ShadowData_0
{
    float4x4 viewProjection_1;
    float4x4 inverseViewProjection_1;
    float4 atlasRect_0;
    float4 params_0;
    uint4 lightViews_0;
};

StructuredBuffer<ShadowData_0 >  gSetModelInstances_gShadowViews_0[int(4)] : register(t14, space7);

StructuredBuffer<uint >  gSetModelInstances_gLightShadows_0[int(4)] : register(t18, space7);

struct ClusterView_0
{
    float4 depthPlane_0;
    float depthInverseUnit_0;
    float depthScale_0;
    uint enabled_0;
    uint padding_0;
};

StructuredBuffer<ClusterView_0 >  gSetModelInstances_gClusterViews_0[int(4)] : register(t22, space7);

StructuredBuffer<uint2 >  gSetModelInstances_gClusters_0[int(4)] : register(t26, space7);

StructuredBuffer<uint >  gSetModelInstances_gClusterLights_0[int(4)] : register(t30, space7);

struct GiData_0
{
    float4 volumeOrigin_0;
    uint4 volumeSize_0;
    uint4 volumeImage_0;
    int4 scroll_0;
    float4 probeOrigin_0;
    uint4 probeSize_0;
    float4 fadeCenter_0;
    float4 fadeExtent_0;
    uint enabled_1;
    uint lightCount_1;
    uint debug_0;
    uint voxelFirst_0;
    uint lightCellFirst_0;
    uint clipCount_0;
    uint clip_0;
    uint level_0;
    uint coarser_0;
    uint volumeImageX_0;
    uint flagFirst_0;
    uint probeFirst_0;
    uint probePreviousFirst_0;
    uint depthFirst_0;
    uint depthPreviousFirst_0;
    uint rayFirst_0;
    uint rayCount_0;
    uint rayPhase_0;
    uint rayPhaseCount_0;
    uint probeFreeze_0;
    float hysteresis_0;
    uint reset_0;
    uint lightsOnly_0;
    uint relightPhase_0;
    uint relightPhaseCount_0;
    uint bounce_0;
    uint frameStamp_0;
    uint updated_0;
    uint adapt_0;
    uint moving_0;
    uint dumpProbe_0;
    float emissionReach_0;
    float4 dumpPoint_0;
    float4 dumpPixel_0;
    uint referenceRayCount_0;
    uint trace_0;
    uint bvhMoving_0;
    uint visibilityFirst_0;
    uint visibilityPreviousFirst_0;
    uint cycleOffset_0;
    uint cacheRayCount_0;
    uint cacheSampleCount_0;
    uint cacheReset_0;
    uint cacheSettled_0;
    uint cacheShow_0;
    uint cacheFilterPassCount_0;
    float cacheSigma_0;
    uint cacheEverywhere_0;
    uint cacheTableFirst_0;
    uint cacheTablePreviousFirst_0;
    uint cacheRecordTableFirst_0;
    uint cachePageCapacity_0;
    uint cacheRecordCapacity_0;
    uint cacheBlockCount_0;
    uint cacheInit_0;
    uint cacheGrowFirst_0;
    uint cacheKeepFrameCount_0;
    float nearReach_0;
    float nearContact_0;
    float nearPower_0;
    uint nearShow_0;
    uint nearTemporal_0;
    float nearBlend_0;
    float nearStillBlend_0;
    uint nearFrame_0;
    uint nearStride_0;
    uint nearGather_0;
    uint nearMovingRayCount_0;
    uint lookupLevel_0;
    float cacheAnchorBias_0;
    uint cacheIdleSampleCount_0;
    uint cacheThin_0;
    uint keptCarried_0;
    uint probes_0;
    uint restoreStamp_0;
    uint cacheSeenFrameCount_0;
    uint cacheFastCount_0;
    uint worldOn_0;
    uint worldCellCount_0;
    uint worldSlotCount_0;
    uint worldLevelCount_0;
    float worldCellSide_0;
    uint worldWindow_0;
    uint worldFrame_0;
    uint worldStride_0;
    uint sidesFrame_0;
    uint sidesKeepFrameCount_0;
    uint padding0_2;
    uint padding1_2;
    uint padding2_1;
};

StructuredBuffer<GiData_0 >  gSetModelInstances_gGi_0[int(4)] : register(t54, space7);

struct GiVoxel_0
{
    uint albedo_0;
    uint normal_0;
    uint emissionRG_0;
    uint emissionB_0;
};

RWStructuredBuffer<GiVoxel_0 > gSetModelInstances_gGiVoxels_0 : register(u15, space7);

RWStructuredBuffer<uint2 > gSetModelInstances_gGiRadiance_0 : register(u16, space7);

RWStructuredBuffer<uint2 > gSetModelInstances_gGiDirect_0 : register(u17, space7);

RWStructuredBuffer<uint2 > gSetModelInstances_gGiKept_0 : register(u18, space7);

RWStructuredBuffer<uint > gSetModelInstances_gGiAhead_0 : register(u19, space7);

RWStructuredBuffer<uint > gSetModelInstances_gGiWorld_0 : register(u20, space7);

RWStructuredBuffer<float4 > gSetModelInstances_gGiIrradiance_0 : register(u22, space7);

StructuredBuffer<uint2 >  gSetModelInstances_gGiLightCells_0[int(4)] : register(t62, space7);

StructuredBuffer<uint >  gSetModelInstances_gGiLightIndices_0[int(4)] : register(t66, space7);

RWStructuredBuffer<uint > gSetModelInstances_gGiProbeDepth_0 : register(u23, space7);

RWStructuredBuffer<GiVoxel_0 > gSetModelInstances_gGiStaticVoxels_0 : register(u24, space7);

RWStructuredBuffer<uint > gSetModelInstances_gGiFlags_0 : register(u25, space7);

RWStructuredBuffer<uint >  gSetModelInstances_gGiStatistics_0[int(4)] : register(u26, space7);

StructuredBuffer<float4 >  gSetModelInstances_gBvhMovingTriangles_0[int(4)] : register(t74, space7);

struct ShadowTraceData_0
{
    uint4 lights_0;
    uint movingBvh_0;
    uint mapped_0;
    uint padding1_3;
    uint padding2_2;
    float4 casterMin_0;
    float4 casterMax_0;
};

StructuredBuffer<ShadowTraceData_0 >  gSetModelInstances_gShadowTrace_0[int(4)] : register(t78, space7);

struct EmitterData_0
{
    uint count_0;
    uint candidateCount_0;
    uint voxelCandidateCount_0;
    uint voxelSampleCount_0;
    uint frame_0;
    uint temporalReuse_0;
    float historyCap_0;
    uint spatialCount_0;
    float spatialRadius_0;
    float blend_0;
    float stillBlend_0;
    uint movingBvh_1;
    uint raw_0;
    uint filterReach_0;
    uint stride_0;
    float roulette_0;
    uint visibilityFrameCount_0;
    uint newSampleCount_0;
    uint newCandidateCount_0;
    uint causticPhotonCount_0;
    float4 glass_0;
    uint causticCellCount_0;
    float causticUnit_0;
    uint causticFrameCap_0;
    uint padding0_3;
};

StructuredBuffer<EmitterData_0 >  gSetModelInstances_gEmitterData_0[int(4)] : register(t82, space7);

RWStructuredBuffer<uint4 > gSetModelInstances_gEmitterReservoirs_0 : register(u37, space7);

RWStructuredBuffer<uint > gSetModelInstances_gEmitterCausticCells_0 : register(u44, space7);

struct AerialPerspectiveData_0
{
    float4 sun_0;
    float metersPerUnit_1;
    float groundHeight_0;
    uint enabled_2;
    uint shaftLight_0;
    uint viewCount_1;
    float fogForwardShare_0;
    uint skyAir_0;
    uint skyLighting_0;
    float4 sceneDepths_0;
    float4 fog_0;
    float4 fogScattering_0;
    float4 airColor_0;
    uint frame_1;
    uint history_0;
    uint historySlot_0;
    float historyBlend_0;
    uint skyEyeView_0;
    uint skyEyeViewRedraw_0;
    uint airLight_0;
    uint fogVolume_0;
    uint fogHistory_0;
    float fogHistoryBlend_0;
    uint cloudReferenceFrameCount_0;
    uint cloudShafts_0;
    float4 fogReach_0;
    float4 fogPreviousReach_0;
    uint4 fogVolumeSize_0;
    float4 fogBanks_0;
    float4 fogBankPlace_0;
    float4 clouds_0;
    float4 cloudPlace_0;
    float4 cloudShape_0;
    float4 cloudDetail_0;
    float4 cloudQuality_0;
    float4 cloudShadow_0;
    float4 cloudShadowPlace_0;
    float4 cloudShadowMiddle_0;
    float4 cloudMotion_0;
    float4 cloudEnvironment_0;
    float4 cloudVolume_0;
};

StructuredBuffer<AerialPerspectiveData_0 >  gSetModelInstances_gAerialPerspectiveData_0[int(4)] : register(t86, space7);

RaytracingAccelerationStructure  gSetModelInstances_gBvhScene_0[int(4)] : register(t98, space7);

struct VertexP3fN3fTa4fT014fC4f_0
{
    float3 position_0;
    float padding0_4;
    float3 normal_1;
    float padding1_4;
    float4 tangent_0;
    float4 texCoord01_0;
    float4 color_1;
};

StructuredBuffer<VertexP3fN3fTa4fT014fC4f_0 > gSetGlobalBuffers_gVertexBuffer_0 : register(t0, space1);

RWStructuredBuffer<uint > gSetGlobalBuffers_gOitHeads_0 : register(u0, space1);

struct OitNode_0
{
    uint color_2;
    uint alphaDepth_0;
    uint next_0;
};

RWStructuredBuffer<OitNode_0 > gSetGlobalBuffers_gOitNodes_0 : register(u1, space1);

RWStructuredBuffer<uint > gSetGlobalBuffers_gOitCounter_0 : register(u2, space1);

StructuredBuffer<uint > gSetGlobalBuffers_gIndexBuffer_0 : register(t3, space1);

StructuredBuffer<float4 > gSetGlobalBuffers_gBvhTriangles_0 : register(t5, space1);

struct EmitterTriangle_0
{
    float4 corner_0;
    float4 edge1_0;
    float4 edge2_0;
};

StructuredBuffer<EmitterTriangle_0 > gSetGlobalBuffers_gEmitters_0 : register(t6, space1);

struct EmitterNode_0
{
    float4 low_0;
    float4 high_0;
    float4 axis_0;
};

StructuredBuffer<EmitterNode_0 > gSetGlobalBuffers_gEmitterTree_0 : register(t7, space1);

struct GiClipView_0
{
    float4 volumeOrigin_1;
    uint4 volumeSize_1;
    uint4 volumeImage_1;
    uint volumeImageX_1;
    uint voxelFirst_1;
    uint flagFirst_1;
    uint frameStamp_1;
    uint clip_1;
    uint clipCount_1;
    uint level_1;
    float probeSpacing_0;
    float4 fadeCenter_1;
    float4 fadeExtent_1;
};

bool Skipped_0(uint group_0)
{
    return false;
}

bool GiInside_0(int3 voxel_0, uint3 size_1)
{
    bool _S1;
    if(all(voxel_0 >= int(0)))
    {
        _S1 = all(voxel_0 < int3(size_1));
    }
    else
    {
        _S1 = false;
    }
    return _S1;
}

uint GiVoxelIndex_0(uint3 voxel_1, uint3 size_2)
{
    return (voxel_1.z * size_2.y + voxel_1.y) * size_2.x + voxel_1.x;
}

float2 GiUnpackHalf2_0(uint v_0)
{
    return float2((f16tof32((v_0 & 65535U))), (f16tof32((v_0 >> int(16)))));
}

float4 GiUnpackRgba16_0(uint2 v_1)
{
    return float4(GiUnpackHalf2_0(v_1.x), GiUnpackHalf2_0(v_1.y));
}

float3 GiFromOctahedral_0(float2 o_0)
{
    float3 _S2 = float3(o_0, 1.0f - abs(o_0.x) - abs(o_0.y));
    float3 n_0 = _S2;
    if((_S2.z) < 0.0f)
    {
        n_0.xy = (1.0f - abs(n_0.yx)) * select((n_0.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(n_0);
}

float3 GiVoxelNormal_0(uint bits_0)
{
    return GiFromOctahedral_0(float2(float((bits_0 >> int(8)) & 2047U) / 2047.0f, float((bits_0 >> int(19)) & 1023U) / 1023.0f) * 2.0f - 1.0f);
}

bool GiRadianceApart_0(float a_0)
{
    return (uint(round(a_0 * 8.0f)) & 1U) != 0U;
}

float3 GiVoxelApex_0(GiClipView_0 gi_0, uint index_0, GiVoxel_0 voxel_2, int3 at_0)
{
    float _S3 = gi_0.volumeOrigin_1.w;
    float3 apex_0 = gi_0.volumeOrigin_1.xyz + (float3(at_0) + 0.5f) * _S3;
    float3 apex_1;
    if(((voxel_2.albedo_0) >> int(24)) != 0U)
    {
        apex_1 = apex_0 + GiVoxelNormal_0(voxel_2.normal_0) * min(0.5f * _S3, 0.5f * (GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_0]).w * _S3));
    }
    else
    {
        apex_1 = apex_0;
    }
    return apex_1;
}

GiData_0 GiClip_0(uint clip_2)
{
    return gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0].Load(clip_2);
}

struct BvhHit_0
{
    float t_0;
    float2 barycentrics_0;
    uint primitive_0;
    uint flags_3;
    uint firstIndex_0;
    float3 normal_2;
    bool frontFace_0;
    bool capped_0;
    bool moves_0;
    uint modelInstance_0;
    uint normalInstance_0;
};

uint4 BvhRayQueryGeometry_0(uint customIndex_0, uint geometry_0)
{
    return asuint(gSetGlobalBuffers_gBvhTriangles_0.Load(customIndex_0 + geometry_0));
}

float2 ViewTexCoord_0(TextureView_0 view_0, float4 texCoord01_1)
{
    float2 _S4;
    if((view_0.texCoordSet_0) == 0U)
    {
        _S4 = texCoord01_1.xy;
    }
    else
    {
        _S4 = texCoord01_1.zw;
    }
    float3 uv1_0 = float3(_S4, 1.0f);
    return float2(dot(view_0.uTransform_0.xyz, uv1_0), dot(view_0.vTransform_0.xyz, uv1_0));
}

float4 SampleViewLevel_0(TextureView_0 view_1, float2 uv_0, float level_2)
{
    uint _S5 = view_1.textureId_0;
    return gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(_S5)].SampleLevel(gSetGlobalSamplers_gSamplers_0[NonUniformResourceIndex(view_1.samplerId_0)], uv_0, level_2);
}

bool GiAlphaMask_Accept_0(uint flags_4, uint firstIndex_1, float2 barycentrics_1)
{
    if((flags_4 & 4U) != 0U)
    {
        return false;
    }
    if((flags_4 & 2U) == 0U)
    {
        return true;
    }
    uint _S6 = flags_4 >> 8U;
    float _S7 = barycentrics_1.x;
    float _S8 = barycentrics_1.y;
    float4 texCoord01_2 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(firstIndex_1)).texCoord01_0 * (1.0f - _S7 - _S8) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(firstIndex_1 + 1U)).texCoord01_0 * _S7 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(firstIndex_1 + 2U)).texCoord01_0 * _S8;
    uint _S9 = gSetMaterial_gMaterialData_0[_S6].flags_0;
    if(((gSetMaterial_gMaterialData_0[_S6].flags_0) & 1U) != 0U)
    {
        TextureView_0 view_2 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S6].baseColorView_0);
        float4 _S10 = SampleViewLevel_0(view_2, ViewTexCoord_0(view_2, texCoord01_2), 1.0f);
        if((_S10.w) < (gSetMaterial_gMaterialData_0[_S6].alphaCutoff_0))
        {
            return false;
        }
    }
    if((_S9 & 2U) != 0U)
    {
        TextureView_0 view_3 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S6].alphaView_0);
        float4 _S11 = SampleViewLevel_0(view_3, ViewTexCoord_0(view_3, texCoord01_2), 1.0f);
        if((_S11.x) < (gSetMaterial_gMaterialData_0[_S6].alphaCutoff_0))
        {
            return false;
        }
    }
    return true;
}

BvhHit_0 BvhNothing_0(float tmax_0)
{
    BvhHit_0 hit_0;
    hit_0.t_0 = tmax_0;
    hit_0.barycentrics_0 = (float2)0.0f;
    hit_0.primitive_0 = 4294967295U;
    hit_0.flags_3 = 0U;
    hit_0.firstIndex_0 = 0U;
    hit_0.normal_2 = (float3)0.0f;
    hit_0.frontFace_0 = false;
    hit_0.capped_0 = false;
    hit_0.moves_0 = false;
    hit_0.modelInstance_0 = 4294967295U;
    hit_0.normalInstance_0 = 4294967295U;
    return hit_0;
}

bool BvhRayQueryMoving_0(uint instance_0)
{
    bool _S12;
    if(instance_0 == 1U)
    {
        _S12 = true;
    }
    else
    {
        _S12 = instance_0 == 3U;
    }
    return _S12;
}

void BvhRayQueryCorners_0(uint instance_1, uint4 geometry_1, uint primitive_1, out float3  corners_0[int(3)])
{
    uint _S13 = gPushConstants_0.frameIndex_0;
    uint cornerIt_0 = 0U;
    for(;;)
    {
        if(cornerIt_0 < 3U)
        {
        }
        else
        {
            break;
        }
        if(BvhRayQueryMoving_0(instance_1))
        {
            corners_0[cornerIt_0] = gSetModelInstances_gBvhMovingTriangles_0[_S13].Load(geometry_1.z + primitive_1 * 3U + cornerIt_0).xyz;
        }
        else
        {
            corners_0[cornerIt_0] = mul(gSetModelInstances_gModelInstances_0[_S13].Load(geometry_1.z).modelTransform_0, float4(gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(geometry_1.y + primitive_1 * 3U + cornerIt_0)).position_0, 1.0f)).xyz;
        }
        cornerIt_0 = cornerIt_0 + 1U;
    }
    return;
}

BvhHit_0 BvhTraceInstances_0(float3 origin_0, float3 direction_1, float tmax_1, bool anyHit_0, uint mask_0, out uint instance_2)
{
    instance_2 = 4294967295U;
    RayDesc ray_0;
    ray_0.Origin = origin_0;
    ray_0.TMin = 0.0f;
    ray_0.Direction = direction_1;
    ray_0.TMax = tmax_1;
    RayQuery<512U > query_0;
    uint _S14 = gPushConstants_0.frameIndex_0;
    uint _S15;
    if(anyHit_0)
    {
        _S15 = 4U;
    }
    else
    {
        _S15 = 0U;
    }
    query_0.TraceRayInline(gSetModelInstances_gBvhScene_0[_S14], _S15, mask_0, ray_0);
    for(;;)
    {
        bool _S16 = query_0.Proceed();
        if(_S16)
        {
        }
        else
        {
            break;
        }
        uint _S17 = query_0.CandidateInstanceID();
        uint _S18 = query_0.CandidateGeometryIndex();
        uint4 geometry_2 = BvhRayQueryGeometry_0(_S17, _S18);
        uint _S19 = geometry_2.x;
        uint _S20 = geometry_2.y;
        uint _S21 = query_0.CandidatePrimitiveIndex();
        uint _S22 = _S20 + _S21 * 3U;
        float2 _S23 = query_0.CandidateTriangleBarycentrics();
        bool _S24 = GiAlphaMask_Accept_0(_S19, _S22, _S23);
        if(_S24)
        {
            query_0.CommitNonOpaqueTriangleHit();
        }
    }
    uint _S25 = query_0.CommittedStatus();
    if(_S25 != 1U)
    {
        return BvhNothing_0(tmax_1);
    }
    uint _S26 = query_0.CommittedInstanceIndex();
    instance_2 = _S26;
    uint _S27 = query_0.CommittedInstanceID();
    uint _S28 = query_0.CommittedGeometryIndex();
    uint4 geometry_3 = BvhRayQueryGeometry_0(_S27, _S28);
    uint primitive_2 = query_0.CommittedPrimitiveIndex();
    uint _S29 = query_0.CommittedInstanceIndex();
    float3  corners_1[int(3)];
    BvhRayQueryCorners_0(_S29, geometry_3, primitive_2, corners_1);
    BvhHit_0 hit_1 = BvhNothing_0(tmax_1);
    float _S30 = query_0.CommittedRayT();
    hit_1.t_0 = _S30;
    float2 _S31 = query_0.CommittedTriangleBarycentrics();
    hit_1.barycentrics_0 = _S31;
    hit_1.primitive_0 = primitive_2;
    hit_1.flags_3 = geometry_3.x;
    hit_1.firstIndex_0 = geometry_3.y + primitive_2 * 3U;
    bool _S32 = BvhRayQueryMoving_0(_S26);
    hit_1.moves_0 = _S32;
    if(!_S32)
    {
        hit_1.modelInstance_0 = geometry_3.z;
    }
    hit_1.normalInstance_0 = geometry_3.w;
    float3 normal_3 = normalize(cross(corners_1[int(1)] - corners_1[int(0)], corners_1[int(2)] - corners_1[int(0)]));
    bool _S33 = (dot(normal_3, direction_1)) < 0.0f;
    hit_1.frontFace_0 = _S33;
    float3 _S34;
    if(_S33)
    {
        _S34 = normal_3;
    }
    else
    {
        _S34 = - normal_3;
    }
    hit_1.normal_2 = _S34;
    return hit_1;
}

BvhHit_0 BvhTraceInstances_1(float3 origin_1, float3 direction_2, float tmax_2, bool anyHit_1, uint mask_1)
{
    uint instance_3;
    BvhHit_0 _S35 = BvhTraceInstances_0(origin_1, direction_2, tmax_2, anyHit_1, mask_1, instance_3);
    return _S35;
}

BvhHit_0 BvhTraceScene_0(float3 origin_2, float3 direction_3, float tmax_3, bool anyHit_2, bool moving_1)
{
    uint _S36;
    if(moving_1)
    {
        _S36 = 3U;
    }
    else
    {
        _S36 = 1U;
    }
    BvhHit_0 _S37 = BvhTraceInstances_1(origin_2, direction_3, tmax_3, anyHit_2, _S36);
    return _S37;
}

BvhHit_0 GiTraceTriangles_0(GiData_0 gi_1, float3 origin_3, float3 direction_4, float tmax_4, bool anyHit_3, bool moving_2, bool count_1)
{
    bool _S38;
    if(moving_2)
    {
        _S38 = (gi_1.bvhMoving_0) != 0U;
    }
    else
    {
        _S38 = false;
    }
    BvhHit_0 _S39 = BvhTraceScene_0(origin_3, direction_4, tmax_4, anyHit_3, _S38);
    return _S39;
}

bool BvhHitSomething_0(BvhHit_0 hit_2)
{
    return (hit_2.primitive_0) != 4294967295U;
}

bool GiPointSees_0(GiClipView_0 gi_2, float3 from_0, float3 point_0)
{
    float3 way_0 = point_0 - from_0;
    float distance_0 = length(way_0);
    if(distance_0 <= 9.9999997473787516e-06f)
    {
        return true;
    }
    BvhHit_0 _S40 = GiTraceTriangles_0(GiClip_0(gi_2.clip_1), from_0, way_0 / distance_0, distance_0, true, true, false);
    return !BvhHitSomething_0(_S40);
}

bool GiApexSees_0(GiClipView_0 gi_3, uint index_1, GiVoxel_0 voxel_3, int3 at_1, float3 point_1)
{
    bool _S41 = GiPointSees_0(gi_3, GiVoxelApex_0(gi_3, index_1, voxel_3, at_1), point_1);
    return _S41;
}

float GiVoxelPlane_0(uint bits_1)
{
    return float(bits_1 & 255U) / 255.0f * 2.0f - 1.5f;
}

bool GiHitVoxel_0(GiClipView_0 clip_3, float3 coordinate_0, float3 normal_4, float3 from_1, out uint index_2, out float4 radiance_0, out GiVoxel_0 voxel_4, out bool last_0)
{
    bool _S42 = !Skipped_0(64U);
    bool _S43 = !Skipped_0(128U);
    uint3 _S44 = clip_3.volumeSize_1.xyz;
    index_2 = 0U;
    radiance_0 = (float4)0.0f;
    voxel_4.albedo_0 = 0U;
    voxel_4.normal_0 = 0U;
    voxel_4.emissionRG_0 = 0U;
    voxel_4.emissionB_0 = 0U;
    last_0 = false;
    float3 point_2 = coordinate_0 + normal_4 * 0.5f;
    int3 _S45 = int3(floor(point_2));
    float3 within_0 = point_2 - float3(_S45) - 0.5f;
    float3 _S46 = abs(within_0);
    float3 nearness_0 = _S46;
    bool _S47;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        _S47 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) != 0U;
    }
    else
    {
        _S47 = false;
    }
    float3 _S48 = clip_3.volumeOrigin_1.xyz + (coordinate_0 + normal_4 * 0.10000000149011612f) * clip_3.volumeOrigin_1.w;
    bool look_0 = false;
    uint refused_0 = 4294967295U;
    uint other_0 = 4294967295U;
    uint candidateIt_0 = 0U;
    for(;;)
    {
        if(candidateIt_0 < 9U)
        {
        }
        else
        {
            break;
        }
        bool beside_0 = candidateIt_0 >= 3U;
        bool _S49;
        bool apart_0;
        uint refused_1;
        int3 at_2;
        if(!beside_0)
        {
            float  kOffsets_0[int(3)] = { 0.5f, 0.0f, 1.0f };
            at_2 = int3(floor(coordinate_0 + normal_4 * kOffsets_0[candidateIt_0]));
        }
        else
        {
            if(!look_0)
            {
                _S49 = true;
            }
            else
            {
                _S49 = !_S43;
            }
            if(_S49)
            {
                break;
            }
            if(candidateIt_0 == 6U)
            {
                nearness_0 = _S46;
            }
            if((nearness_0.x) >= (nearness_0.y))
            {
                apart_0 = (nearness_0.x) >= (nearness_0.z);
            }
            else
            {
                apart_0 = false;
            }
            if(apart_0)
            {
                refused_1 = 0U;
            }
            else
            {
                if((nearness_0.y) >= (nearness_0.z))
                {
                    refused_1 = 1U;
                }
                else
                {
                    refused_1 = 2U;
                }
            }
            int3 step_0 = int3(int(0), int(0), int(0));
            uint _S50 = refused_1;
            int _S51;
            if(((within_0[refused_1]) >= 0.0f) == (candidateIt_0 < 6U))
            {
                _S51 = int(1);
            }
            else
            {
                _S51 = int(-1);
            }
            step_0[_S50] = _S51;
            nearness_0[refused_1] = -1.0f;
            at_2 = _S45 + step_0;
        }
        if(!GiInside_0(at_2, _S44))
        {
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        uint candidate_0 = clip_3.voxelFirst_1 + GiVoxelIndex_0(uint3(at_2), _S44);
        float4 found_0 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[candidate_0]);
        float _S52 = found_0.w;
        if(_S52 <= 0.0f)
        {
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        GiVoxel_0 met_0 = gSetModelInstances_gGiVoxels_0[candidate_0];
        bool drawn_0 = ((gSetModelInstances_gGiVoxels_0[candidate_0].normal_0) & 2147483648U) != 0U;
        float3 facing_0 = GiVoxelNormal_0(gSetModelInstances_gGiVoxels_0[candidate_0].normal_0);
        bool same_0 = (dot(normal_4, facing_0)) >= 0.5f;
        if(_S42)
        {
            _S49 = _S47;
        }
        else
        {
            _S49 = false;
        }
        if(_S49)
        {
            apart_0 = GiRadianceApart_0(_S52);
        }
        else
        {
            apart_0 = false;
        }
        bool _S53;
        if(apart_0)
        {
            bool _S54 = GiApexSees_0(clip_3, candidate_0, met_0, at_2, _S48);
            _S53 = !_S54;
        }
        else
        {
            _S53 = false;
        }
        bool behind_0;
        if(_S53)
        {
            if(apart_0)
            {
                candidateIt_0 = candidateIt_0 + 1U;
                continue;
            }
            behind_0 = true;
        }
        else
        {
            behind_0 = false;
        }
        if(behind_0)
        {
            look_0 = true;
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        bool _S55;
        if(_S52 < 0.75f)
        {
            _S55 = true;
        }
        else
        {
            if(!drawn_0)
            {
                _S55 = !same_0;
            }
            else
            {
                _S55 = false;
            }
        }
        if(_S55)
        {
            if(refused_0 == 4294967295U)
            {
                refused_1 = candidate_0;
            }
            else
            {
                refused_1 = refused_0;
            }
            look_0 = true;
            refused_0 = refused_1;
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        bool _S56;
        if(beside_0)
        {
            if(drawn_0)
            {
                _S56 = same_0;
            }
            else
            {
                _S56 = false;
            }
            bool _S57;
            if(_S56)
            {
                _S57 = (abs(dot(coordinate_0 - (float3(at_2) + 0.5f), facing_0) - GiVoxelPlane_0(met_0.normal_0))) < 0.25f;
            }
            else
            {
                _S57 = false;
            }
            _S56 = !_S57;
        }
        else
        {
            _S56 = false;
        }
        if(_S56)
        {
            if(other_0 == 4294967295U)
            {
                refused_1 = candidate_0;
            }
            else
            {
                refused_1 = other_0;
            }
            other_0 = refused_1;
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        index_2 = candidate_0;
        radiance_0 = found_0;
        voxel_4 = met_0;
        return true;
    }
    if(other_0 != 4294967295U)
    {
        refused_0 = other_0;
    }
    index_2 = refused_0;
    if(refused_0 == 4294967295U)
    {
        index_2 = 0U;
        return false;
    }
    last_0 = other_0 == 4294967295U;
    radiance_0 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[index_2]);
    voxel_4 = gSetModelInstances_gGiVoxels_0[index_2];
    return true;
}

GiClipView_0 GiClipViewAt_0(uint clip_4)
{
    GiClipView_0 view_4;
    view_4.volumeOrigin_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].volumeOrigin_0;
    view_4.volumeSize_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].volumeSize_0;
    view_4.volumeImage_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].volumeImage_0;
    view_4.volumeImageX_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].volumeImageX_0;
    view_4.voxelFirst_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].voxelFirst_0;
    view_4.flagFirst_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].flagFirst_0;
    view_4.frameStamp_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].frameStamp_0;
    view_4.clip_1 = clip_4;
    view_4.clipCount_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].clipCount_0;
    view_4.level_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].level_0;
    view_4.probeSpacing_0 = float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].probeSize_0.w);
    view_4.fadeCenter_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].fadeCenter_0;
    view_4.fadeExtent_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_4].fadeExtent_0;
    return view_4;
}

bool GiHitVoxelFrom_0(uint first_0, uint clipCount_2, float3 position_1, float3 normal_5, float3 from_2, out uint index_3, out float4 radiance_1, out GiVoxel_0 voxel_5, out uint clipIndex_0)
{
    uint _S58;
    bool _S59 = !Skipped_0(256U);
    clipIndex_0 = first_0;
    index_3 = 0U;
    radiance_1 = (float4)0.0f;
    voxel_5.albedo_0 = 0U;
    voxel_5.normal_0 = 0U;
    voxel_5.emissionRG_0 = 0U;
    voxel_5.emissionB_0 = 0U;
    uint clipIt_0 = first_0;
    for(;;)
    {
        uint _S60 = clipIt_0 + 1U;
        _S58 = _S60;
        if(_S60 < clipCount_2)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 view_5 = GiClipViewAt_0(clipIt_0);
        if(all((abs(position_1 - view_5.fadeCenter_1.xyz)) < (view_5.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_0 = _S60;
    }
    uint _S61;
    if(_S59)
    {
        _S61 = clipCount_2;
    }
    else
    {
        _S61 = min(_S58, clipCount_2);
    }
    bool any_0 = false;
    for(;;)
    {
        if(clipIt_0 < _S61)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_5 = GiClipViewAt_0(clipIt_0);
        float3 _S62 = clip_5.volumeOrigin_1.xyz;
        float _S63 = clip_5.volumeOrigin_1.w;
        uint foundIndex_0;
        float4 foundRadiance_0;
        GiVoxel_0 foundVoxel_0;
        bool last_1;
        bool _S64 = GiHitVoxel_0(clip_5, (position_1 - _S62) / _S63, normal_5, (from_2 - _S62) / _S63, foundIndex_0, foundRadiance_0, foundVoxel_0, last_1);
        if(!_S64)
        {
            clipIt_0 = clipIt_0 + 1U;
            continue;
        }
        if((dot(GiVoxelNormal_0(foundVoxel_0.normal_0), normal_5)) < 0.0f)
        {
            clipIt_0 = clipIt_0 + 1U;
            continue;
        }
        bool _S65;
        if(any_0)
        {
            _S65 = last_1;
        }
        else
        {
            _S65 = false;
        }
        if(_S65)
        {
            clipIt_0 = clipIt_0 + 1U;
            continue;
        }
        index_3 = foundIndex_0;
        radiance_1 = foundRadiance_0;
        voxel_5 = foundVoxel_0;
        clipIndex_0 = clipIt_0;
        if(!last_1)
        {
            any_0 = true;
            break;
        }
        any_0 = true;
        clipIt_0 = clipIt_0 + 1U;
    }
    return any_0;
}

float4 GiUnpackRgba8_0(uint v_2)
{
    return float4(float(v_2 & 255U), float((v_2 >> int(8)) & 255U), float((v_2 >> int(16)) & 255U), float(v_2 >> int(24))) / 255.0f;
}

float3 GiKeptLight_0(uint2 kept_0)
{
    uint _S66 = kept_0.x;
    return float3(float(_S66 & 511U), float((_S66 >> int(9)) & 511U), float((_S66 >> int(18)) & 511U)) * (exp2((float(int(_S66 >> int(27)) - int(15) - int(9)))));
}

float3 GiKeptToward_0(uint2 kept_1)
{
    uint _S67 = kept_1.y;
    return float3(float(_S67 & 255U), float((_S67 >> int(8)) & 255U), float((_S67 >> int(16)) & 255U)) / 255.0f * 2.0f - 1.0f;
}

float3 GiKeptIrradiance_0(uint2 kept_2, float3 normal_6)
{
    return GiKeptLight_0(kept_2) * max(dot(normal_6, GiKeptToward_0(kept_2)), 0.0f);
}

float GiAheadLead_0(uint word_0)
{
    return (f16tof32((word_0 & 65535U)));
}

float AerialPerspectiveAltitude_0(uint _S68, int _S69, float _S70)
{
    return 0.00050000002374872565f + max(_S70 - gSetModelInstances_gAerialPerspectiveData_0[_S68][_S69].groundHeight_0, 0.0f) * gSetModelInstances_gAerialPerspectiveData_0[_S68][_S69].metersPerUnit_1 * 0.0010000000474974513f;
}

float FogLayerDepthToSky_0(float extinction_0, float height_0, float altitude_0, float rise_0)
{
    return extinction_0 * height_0 * exp(- max(altitude_0, 0.0f) / height_0) / max(rise_0, sqrt(2.0f * height_0 / 19980.529296875f));
}

float FogDepthToSky_0(uint _S71, int _S72, float _S73, float _S74)
{
    return FogLayerDepthToSky_0(gSetModelInstances_gAerialPerspectiveData_0[_S71][_S72].fog_0.x, gSetModelInstances_gAerialPerspectiveData_0[_S71][_S72].fog_0.y, _S73, _S74) + FogLayerDepthToSky_0(gSetModelInstances_gAerialPerspectiveData_0[_S71][_S72].fog_0.z, gSetModelInstances_gAerialPerspectiveData_0[_S71][_S72].fog_0.w, _S73 - gSetModelInstances_gAerialPerspectiveData_0[_S71][_S72].fogBankPlace_0.w, _S74);
}

float FogLayerDepthAlong_0(float extinction_1, float height_1, float from_3, float to_0, float length_0)
{
    float _S75 = max(from_3, 0.0f);
    float _S76 = max(to_0, 0.0f);
    float a_1 = exp(- _S75 / height_1);
    float b_0 = exp(- _S76 / height_1);
    float _S77 = _S76 - _S75;
    float mean_0;
    if((abs(_S77)) > (0.0010000000474974513f * height_1))
    {
        mean_0 = (a_1 - b_0) * height_1 / _S77;
    }
    else
    {
        mean_0 = 0.5f * (a_1 + b_0);
    }
    return extinction_1 * mean_0 * length_0;
}

float FogDepthAlong_0(uint _S78, int _S79, float _S80, float _S81, float _S82)
{
    float _S83 = gSetModelInstances_gAerialPerspectiveData_0[_S78][_S79].fogBankPlace_0.w;
    return FogLayerDepthAlong_0(gSetModelInstances_gAerialPerspectiveData_0[_S78][_S79].fog_0.x, gSetModelInstances_gAerialPerspectiveData_0[_S78][_S79].fog_0.y, _S80, _S81, _S82) + FogLayerDepthAlong_0(gSetModelInstances_gAerialPerspectiveData_0[_S78][_S79].fog_0.z, gSetModelInstances_gAerialPerspectiveData_0[_S78][_S79].fog_0.w, _S80 - _S83, _S81 - _S83, _S82);
}

float LightFog_0(LightData_0 light_0, float3 position_2, float3 toLight_0)
{
    uint _S84 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S85 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S86;
    if((_S85[int(0)].enabled_2) == 0U)
    {
        _S86 = true;
    }
    else
    {
        _S86 = (_S85[int(0)].fog_0.x) <= 0.0f;
    }
    if(_S86)
    {
        return 1.0f;
    }
    float _S87 = AerialPerspectiveAltitude_0(_S84, int(0), position_2.y);
    if((light_0.type_0) == 0U)
    {
        return exp(- FogDepthToSky_0(_S84, int(0), _S87, toLight_0.y));
    }
    return exp(- FogDepthAlong_0(_S84, int(0), _S87, AerialPerspectiveAltitude_0(_S84, int(0), light_0.positionRange_0.y), distance(light_0.positionRange_0.xyz, position_2) * _S85[int(0)].metersPerUnit_1 * 0.0010000000474974513f));
}

float3 CloudShadowDirection_0(float3 toLight_1)
{
    return normalize(float3(toLight_1.x, max(toLight_1.y, 0.079999998211860657f), toLight_1.z));
}

float CloudShadowExtent_0(uint level_3)
{
    return 60.0f / pow(3.0f, float(3U - level_3));
}

float CloudShadowAt_0(uint _S88, int _S89, float3 _S90, float3 _S91)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S92 = gSetModelInstances_gAerialPerspectiveData_0[_S88];
    if(!((_S92[_S89].cloudShadow_0.x) > 0.0f))
    {
        return 1.0f;
    }
    float under_0 = _S92[_S89].clouds_0.y - AerialPerspectiveAltitude_0(_S88, _S89, _S90.y);
    if(!(under_0 > 0.0f))
    {
        return 1.0f;
    }
    float3 along_0 = CloudShadowDirection_0(_S91);
    float2 place_0 = _S90.xz * (_S92[_S89].metersPerUnit_1 * 0.0010000000474974513f) + along_0.xz * (under_0 / along_0.y) - _S92[_S89].cloudShadowPlace_0.xy;
    float2 fromEye_0 = abs(place_0 - _S92[_S89].cloudShadowMiddle_0.xy);
    float _S93 = max(fromEye_0.x, fromEye_0.y);
    uint level_4 = 0U;
    for(;;)
    {
        if(level_4 < 3U)
        {
        }
        else
        {
            break;
        }
        float extent_0 = CloudShadowExtent_0(level_4);
        float half_0 = 0.5f * extent_0;
        float _S94 = half_0 * 0.89999997615814209f;
        if(_S93 < _S94)
        {
            uint _S95 = 118U + level_4;
            float shadow_0 = gSetGlobalTextures_gTextures_0[_S95].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / extent_0, 0.0f).x;
            float next_1 = smoothstep(half_0 * 0.69999998807907104f, _S94, _S93);
            float shadow_1;
            if(next_1 > 0.0f)
            {
                shadow_1 = lerp(shadow_0, gSetGlobalTextures_gTextures_0[_S95 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / (extent_0 * 3.0f), 0.0f).x, next_1);
            }
            else
            {
                shadow_1 = shadow_0;
            }
            return shadow_1;
        }
        level_4 = level_4 + 1U;
    }
    return gSetGlobalTextures_gTextures_0[121U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / 60.0f, 0.0f).x;
}

float LightClouds_0(LightData_0 light_1, float3 position_3, float3 toLight_2)
{
    if(Skipped_0(2048U))
    {
        return 1.0f;
    }
    uint _S96 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S97 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S98;
    if(!((_S97[int(0)].cloudShadow_0.x) > 0.0f))
    {
        _S98 = true;
    }
    else
    {
        _S98 = (light_1.type_0) != 0U;
    }
    if(_S98)
    {
        _S98 = true;
    }
    else
    {
        _S98 = (dot(toLight_2, _S97[int(0)].sun_0.xyz)) < 0.99949997663497925f;
    }
    if(_S98)
    {
        return 1.0f;
    }
    return CloudShadowAt_0(_S96, int(0), position_3, toLight_2);
}

bool GiTracesBvh_0(GiData_0 gi_4)
{
    return (gi_4.trace_0) == 1U;
}

float GiFadeBoxExit_0(float4 fadeCenter_2, float4 fadeExtent_2, float3 origin_4, float3 direction_5)
{
    float3 relative_0 = origin_4 - fadeCenter_2.xyz;
    float3 _S99 = fadeExtent_2.xyz;
    if(any((abs(relative_0)) > _S99))
    {
        return 0.0f;
    }
    float3 distances_0 = (select(direction_5 >= 0.0f, _S99, - _S99) - relative_0) / select((abs(direction_5)) > 9.99999993922529029e-09f, direction_5, (float3)9.99999993922529029e-09f);
    return max(min(distances_0.x, min(distances_0.y, distances_0.z)), 0.0f);
}

uint GiVoxelFaces_0(GiVoxel_0 voxel_6)
{
    return ((voxel_6.emissionB_0) >> int(16)) & 3U;
}

float GiOccluderHit_0(GiData_0 gi_5, float3 origin_5, float3 direction_6, float distance_1, bool box_0, out bool backface_0)
{
    bool left_0;
    backface_0 = false;
    uint clipIt_1 = gi_5.clip_0;
    float travelled_0 = 0.0f;
    for(;;)
    {
        if(clipIt_1 < (gi_5.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_6 = GiClipViewAt_0(clipIt_1);
        uint3 _S100 = clip_6.volumeSize_1.xyz;
        float3 _S101 = origin_5 + direction_6 * travelled_0;
        float _S102 = clip_6.volumeOrigin_1.w;
        float3 start_0 = (_S101 - clip_6.volumeOrigin_1.xyz) / _S102 + direction_6 * 0.0010000000474974513f;
        int3 _S103 = int3(floor(start_0));
        int3 voxel_7 = _S103;
        vector<bool,3> _S104 = direction_6 >= 0.0f;
        int3 _S105 = select(_S104, (int3)int(1), (int3)int(-1));
        float3 inverse_0 = 1.0f / max(abs(direction_6), (float3)9.99999993922529029e-09f);
        float3 next_2 = select(_S104, float3(_S103 + int(1)) - start_0, start_0 - float3(_S103)) * inverse_0;
        float _S106 = (distance_1 - travelled_0) / _S102;
        float _S107;
        if(box_0)
        {
            _S107 = GiFadeBoxExit_0(clip_6.fadeCenter_1, clip_6.fadeExtent_1, _S101, direction_6) / _S102;
        }
        else
        {
            _S107 = 1.00000001504746622e+30f;
        }
        bool _S108 = clipIt_1 > (gi_5.clip_0);
        float t_1 = 0.0f;
        bool first_1 = _S108;
        float passedT_0 = -1.0e+09f;
        uint passedNormal_0 = 0U;
        for(;;)
        {
            if(t_1 < _S106)
            {
            }
            else
            {
                left_0 = false;
                break;
            }
            if(!GiInside_0(voxel_7, _S100))
            {
                left_0 = true;
            }
            else
            {
                left_0 = t_1 > _S107;
            }
            if(left_0)
            {
                left_0 = true;
                break;
            }
            GiVoxel_0 found_1 = gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S100)];
            bool _S109;
            if(((gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S100)].albedo_0) >> int(24)) != 0U)
            {
                _S109 = !first_1;
            }
            else
            {
                _S109 = false;
            }
            if(_S109)
            {
                uint faces_0 = GiVoxelFaces_0(found_1);
                if(faces_0 == 2U)
                {
                }
                else
                {
                    uint normalBits_0;
                    if((t_1 - passedT_0) < 2.0f)
                    {
                        normalBits_0 = passedNormal_0;
                    }
                    else
                    {
                        normalBits_0 = found_1.normal_0;
                    }
                    float3 normal_7 = GiVoxelNormal_0(normalBits_0);
                    if((travelled_0 + t_1) > 0.0f)
                    {
                        first_1 = faces_0 != 3U;
                    }
                    else
                    {
                        first_1 = false;
                    }
                    if(first_1)
                    {
                        first_1 = (dot(normal_7, direction_6)) > 0.0f;
                    }
                    else
                    {
                        first_1 = false;
                    }
                    backface_0 = first_1;
                    return travelled_0 + t_1 * _S102;
                }
                passedT_0 = t_1;
                passedNormal_0 = found_1.normal_0;
            }
            bool _S110;
            if((next_2.x) < (next_2.y))
            {
                _S110 = (next_2.x) < (next_2.z);
            }
            else
            {
                _S110 = false;
            }
            if(_S110)
            {
                float _S111 = next_2.x;
                next_2[int(0)] = next_2[int(0)] + inverse_0.x;
                voxel_7[int(0)] = voxel_7[int(0)] + _S105.x;
                t_1 = _S111;
            }
            else
            {
                float t_2;
                if((next_2.y) < (next_2.z))
                {
                    float _S112 = next_2.y;
                    next_2[int(1)] = next_2[int(1)] + inverse_0.y;
                    voxel_7[int(1)] = voxel_7[int(1)] + _S105.y;
                    t_2 = _S112;
                }
                else
                {
                    float _S113 = next_2.z;
                    next_2[int(2)] = next_2[int(2)] + inverse_0.z;
                    voxel_7[int(2)] = voxel_7[int(2)] + _S105.z;
                    t_2 = _S113;
                }
                t_1 = t_2;
            }
            first_1 = false;
        }
        if(!left_0)
        {
            return distance_1;
        }
        float travelled_1 = travelled_0 + t_1 * _S102;
        clipIt_1 = clipIt_1 + 1U;
        travelled_0 = travelled_1;
    }
    return distance_1;
}

float GiOccluderDistance_0(GiData_0 gi_6, float3 origin_6, float3 direction_7, float distance_2)
{
    bool backface_1;
    return GiOccluderHit_0(gi_6, origin_6, direction_7, distance_2, true, backface_1);
}

float GiVisibility_0(GiData_0 gi_7, float3 origin_7, float3 direction_8, float distance_3, bool moving_3)
{
    float _S114;
    if(GiTracesBvh_0(gi_7))
    {
        BvhHit_0 hit_3 = GiTraceTriangles_0(gi_7, origin_7, direction_8, distance_3, true, moving_3, true);
        bool _S115;
        if(BvhHitSomething_0(hit_3))
        {
            _S115 = true;
        }
        else
        {
            _S115 = hit_3.capped_0;
        }
        if(_S115)
        {
            _S114 = 0.0f;
        }
        else
        {
            _S114 = 1.0f;
        }
        return _S114;
    }
    if((GiOccluderDistance_0(gi_7, origin_7, direction_8, distance_3)) < distance_3)
    {
        _S114 = 0.0f;
    }
    else
    {
        _S114 = 1.0f;
    }
    return _S114;
}

float3 GiHitIrradiance_0(GiData_0 gi_8, float3 position_4, float3 normal_8, float random_0, float room_0)
{
    uint frameIndex_1 = gPushConstants_0.frameIndex_0;
    uint lastClip_0 = gi_8.clipCount_0 - 1U;
    float3 _S116 = (float3)0.0f;
    uint3 _S117 = uint3(clamp((position_4 - gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.xyz) / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.w * float3(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeSize_0.xyz)) * 16.0f, _S116, (float3)15.0f));
    uint2 range_0 = gSetModelInstances_gGiLightCells_0[gPushConstants_0.frameIndex_0].Load(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].lightCellFirst_0 + (_S117.z * 16U + _S117.y) * 16U + _S117.x);
    uint _S118 = range_0.x;
    float chosenWeight_0 = 0.0f;
    float3 chosen_0 = _S116;
    float3 chosenToLight_0 = _S116;
    float chosenDistance_0 = 0.0f;
    uint lightIt_0 = _S118;
    float total_0 = 0.0f;
    float _S119 = random_0;
    for(;;)
    {
        if(lightIt_0 < (_S118 + range_0.y))
        {
        }
        else
        {
            break;
        }
        LightData_0 light_2 = gSetModelInstances_gLights_0.Load(gSetModelInstances_gGiLightIndices_0[frameIndex_1].Load(lightIt_0));
        float distance_4;
        float attenuation_0;
        float3 toLight_3;
        if((light_2.type_0) == 0U)
        {
            toLight_3 = - light_2.direction_0.xyz;
            distance_4 = 1.00000001504746622e+30f;
            attenuation_0 = 1.0f;
        }
        else
        {
            float3 offset_0 = light_2.positionRange_0.xyz - position_4;
            float _S120 = max(dot(offset_0, offset_0), 9.99999993922529029e-09f);
            float distance_5 = sqrt(_S120);
            float3 toLight_4 = offset_0 / distance_5;
            float attenuation_1 = 1.0f / _S120;
            float _S121 = light_2.positionRange_0.w;
            if(_S121 > 0.0f)
            {
                float ratio_0 = distance_5 / _S121;
                float window_0 = saturate(1.0f - ratio_0 * ratio_0 * ratio_0 * ratio_0);
                distance_4 = attenuation_1 * (window_0 * window_0);
            }
            else
            {
                distance_4 = attenuation_1;
            }
            if((light_2.type_0) == 2U)
            {
                float cone_0 = saturate(dot(light_2.direction_0.xyz, - toLight_4) * light_2.spotScale_0 + light_2.spotOffset_0);
                attenuation_0 = distance_4 * (cone_0 * cone_0);
            }
            else
            {
                attenuation_0 = distance_4;
            }
            toLight_3 = toLight_4;
            distance_4 = distance_5;
        }
        float nDotL_0 = dot(normal_8, toLight_3);
        if((attenuation_0 * nDotL_0) <= 0.0f)
        {
            lightIt_0 = lightIt_0 + 1U;
            continue;
        }
        float3 unshadowed_0 = light_2.intensity_0.xyz * attenuation_0 * LightFog_0(light_2, position_4, toLight_3) * LightClouds_0(light_2, position_4, toLight_3) * nDotL_0;
        float weight_0 = dot(unshadowed_0, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f));
        if(weight_0 <= 0.0f)
        {
            lightIt_0 = lightIt_0 + 1U;
            continue;
        }
        float total_1 = total_0 + weight_0;
        float share_0 = weight_0 / total_1;
        float chosenWeight_1;
        float chosenDistance_1;
        float _S122;
        float3 chosen_1;
        float3 chosenToLight_1;
        if(_S119 < share_0)
        {
            float _S123 = _S119 / share_0;
            chosenWeight_1 = weight_0;
            chosen_1 = unshadowed_0;
            chosenToLight_1 = toLight_3;
            chosenDistance_1 = distance_4;
            _S122 = _S123;
        }
        else
        {
            float _S124 = (_S119 - share_0) / max(1.0f - share_0, 9.99999997475242708e-07f);
            chosenWeight_1 = chosenWeight_0;
            chosen_1 = chosen_0;
            chosenToLight_1 = chosenToLight_0;
            chosenDistance_1 = chosenDistance_0;
            _S122 = _S124;
        }
        chosenWeight_0 = chosenWeight_1;
        chosen_0 = chosen_1;
        chosenToLight_0 = chosenToLight_1;
        chosenDistance_0 = chosenDistance_1;
        total_0 = total_1;
        _S119 = _S122;
        lightIt_0 = lightIt_0 + 1U;
    }
    if(chosenWeight_0 <= 0.0f)
    {
        return _S116;
    }
    float _S125 = min(gi_8.cacheAnchorBias_0, max(0.5f * room_0, gi_8.cacheAnchorBias_0 / 32.0f));
    float3 _S126 = chosen_0 * (total_0 / chosenWeight_0);
    float _S127 = GiVisibility_0(gi_8, position_4 + normal_8 * _S125, chosenToLight_0, chosenDistance_0 - _S125, true);
    return _S126 * _S127;
}

bool EmittersLight_0()
{
    bool _S128;
    if(!Skipped_0(16U))
    {
        _S128 = (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).count_0) > 0U;
    }
    else
    {
        _S128 = false;
    }
    return _S128;
}

float3 EmissiveTexel_0(float3 sample_0)
{
    return max(sample_0 - 0.0012199999764561653f, (float3)0.0f);
}

float3 GiHitEmission_0(BvhHit_0 hit_4)
{
    if(EmittersLight_0())
    {
        return (float3)0.0f;
    }
    uint _S129 = (hit_4.flags_3) >> 8U;
    float3 emission_0 = gSetMaterial_gMaterialData_0[_S129].emissive_0.xyz;
    bool _S130;
    if(any(emission_0 > 0.0f))
    {
        _S130 = ((gSetMaterial_gMaterialData_0[_S129].flags_0) & 8U) != 0U;
    }
    else
    {
        _S130 = false;
    }
    float3 emission_1;
    if(_S130)
    {
        float _S131 = hit_4.barycentrics_0.x;
        float _S132 = hit_4.barycentrics_0.y;
        TextureView_0 view_6 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S129].emissiveView_0);
        float4 _S133 = SampleViewLevel_0(view_6, ViewTexCoord_0(view_6, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0)).texCoord01_0 * (1.0f - _S131 - _S132) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 1U)).texCoord01_0 * _S131 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 2U)).texCoord01_0 * _S132), 1.0f);
        emission_1 = emission_0 * EmissiveTexel_0(_S133.xyz);
    }
    else
    {
        emission_1 = emission_0;
    }
    return emission_1;
}

float3 GiDiffuseColor_0(uint _S134, float3 _S135, float4 _S136)
{
    uint _S137 = gSetMaterial_gMaterialData_0[_S134].flags_0;
    bool _S138;
    if(((gSetMaterial_gMaterialData_0[_S134].flags_0) & 1073741824U) == 0U)
    {
        _S138 = true;
    }
    else
    {
        _S138 = (_S137 & 33554432U) == 0U;
    }
    if(_S138)
    {
        return _S135;
    }
    float share_1 = gSetMaterial_gMaterialData_0[_S134].diffuseTransmission_0.w;
    float share_2;
    if((_S137 & 67108864U) != 0U)
    {
        TextureView_0 view_7 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S134].diffuseTransmissionView_0);
        float4 _S139 = SampleViewLevel_0(view_7, ViewTexCoord_0(view_7, _S136), 6.0f);
        share_2 = share_1 * _S139.x;
    }
    else
    {
        share_2 = share_1;
    }
    float3 multiscatter_0 = gSetMaterial_gMaterialData_0[_S134].multiscatterColor_0.xyz;
    float3 multiscatter_1;
    if((_S137 & 2147483648U) != 0U)
    {
        TextureView_0 view_8 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S134].multiscatterColorView_0);
        float4 _S140 = SampleViewLevel_0(view_8, ViewTexCoord_0(view_8, _S136), 6.0f);
        multiscatter_1 = multiscatter_0 * _S140.xyz;
    }
    else
    {
        multiscatter_1 = multiscatter_0;
    }
    return lerp(_S135, multiscatter_1, (float3)saturate(share_2));
}

float2 EnvironmentBrdfTerms_0(float roughness_1, float nDotV_0)
{
    return gSetGlobalTextures_gTextures_0[111U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], saturate(float2(nDotV_0, roughness_1)) * 0.96875f + 0.015625f, 0.0f).xy;
}

float3 SpecularEnergyCompensation_0(float3 f0_0, float2 terms_0)
{
    return 1.0f + f0_0 * (1.0f / max(terms_0.x + terms_0.y, 9.9999997473787516e-05f) - 1.0f);
}

float3 EnvironmentBrdf_0(float3 f0_1, float f90_0, float roughness_2, float nDotV_1)
{
    float2 terms_1 = EnvironmentBrdfTerms_0(roughness_2, nDotV_1);
    return (f0_1 * terms_1.x + f90_0 * terms_1.y) * SpecularEnergyCompensation_0(f0_1, terms_1);
}

float3 GiReflectance_0(uint _S141, float3 _S142, float _S143, float _S144)
{
    float3 f0_2;
    float3 diffuse_0;
    float f90_1;
    float _S145;
    if(((gSetMaterial_gMaterialData_0[_S141].flags_0) & 512U) != 0U)
    {
        float _S146 = 1.0f - saturate(_S144);
        f0_2 = gSetMaterial_gMaterialData_0[_S141].specularColor_0.xyz;
        f90_1 = 1.0f;
        _S145 = _S146;
        diffuse_0 = _S142;
    }
    else
    {
        float _S147 = gSetMaterial_gMaterialData_0[_S141].specularColor_0.w;
        float reflectance_0 = (_S147 - 1.0f) / (_S147 + 1.0f);
        float _S148 = lerp(gSetMaterial_gMaterialData_0[_S141].specular_0, 1.0f, _S143);
        float3 _S149 = _S142 * (1.0f - _S143);
        f0_2 = lerp(min(reflectance_0 * reflectance_0 * gSetMaterial_gMaterialData_0[_S141].specularColor_0.xyz, (float3)1.0f) * gSetMaterial_gMaterialData_0[_S141].specular_0, _S142, (float3)_S143);
        f90_1 = _S148;
        _S145 = _S144;
        diffuse_0 = _S149;
    }
    float3 specularMean_0 = 0.36392000317573547f * EnvironmentBrdf_0(f0_2, f90_1, _S145, 0.35504999756813049f) + 0.63608002662658691f * EnvironmentBrdf_0(f0_2, f90_1, _S145, 0.84495002031326294f);
    return saturate(diffuse_0 * (1.0f - specularMean_0) + specularMean_0);
}

float3 GiHitAlbedo_0(BvhHit_0 hit_5)
{
    uint _S150 = (hit_5.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S151 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S152 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S153 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 2U));
    float _S154 = hit_5.barycentrics_0.x;
    float _S155 = hit_5.barycentrics_0.y;
    float _S156 = 1.0f - _S154 - _S155;
    float3 color_3 = (_S151.color_1.xyz * _S156 + _S152.color_1.xyz * _S154 + _S153.color_1.xyz * _S155) * gSetMaterial_gMaterialData_0[_S150].color_0.xyz;
    float metallic_1 = gSetMaterial_gMaterialData_0[_S150].metallic_0;
    float roughness_3 = gSetMaterial_gMaterialData_0[_S150].roughness_0;
    float4 texCoord01_3 = _S151.texCoord01_0 * _S156 + _S152.texCoord01_0 * _S154 + _S153.texCoord01_0 * _S155;
    uint _S157 = gSetMaterial_gMaterialData_0[_S150].flags_0;
    float3 color_4;
    float metallic_2;
    float roughness_4;
    if(((gSetMaterial_gMaterialData_0[_S150].flags_0) & 33U) != 0U)
    {
        if((_S157 & 1U) != 0U)
        {
            TextureView_0 view_9 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S150].baseColorView_0);
            float4 _S158 = SampleViewLevel_0(view_9, ViewTexCoord_0(view_9, texCoord01_3), 6.0f);
            color_4 = color_3 * _S158.xyz;
        }
        else
        {
            color_4 = color_3;
        }
        if((_S157 & 32U) != 0U)
        {
            TextureView_0 view_10 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S150].metallicRoughnessView_0);
            float4 _S159 = SampleViewLevel_0(view_10, ViewTexCoord_0(view_10, texCoord01_3), 6.0f);
            float2 metallicRoughness_0 = _S159.yx;
            float roughness_5 = roughness_3 * metallicRoughness_0.y;
            metallic_2 = metallic_1 * metallicRoughness_0.x;
            roughness_4 = roughness_5;
        }
        else
        {
            metallic_2 = metallic_1;
            roughness_4 = roughness_3;
        }
    }
    else
    {
        color_4 = color_3;
        metallic_2 = metallic_1;
        roughness_4 = roughness_3;
    }
    float3 _S160 = GiDiffuseColor_0(_S150, color_4, texCoord01_3);
    return GiReflectance_0(_S150, _S160, metallic_2, roughness_4);
}

float3 GiHitShare_0(BvhHit_0 hit_6, float3 voxelAlbedo_0)
{
    float3 _S161 = GiHitAlbedo_0(hit_6);
    return min(_S161 / max(voxelAlbedo_0, (float3)0.0039215688593685627f), (float3)1.0f);
}

float3 GiHitLitAt_0(GiData_0 walk_0, float3 position_5, float3 lightAt_0, BvhHit_0 hit_7, float3 from_4, float random_1, out float3 emission_2, bool lead_0, bool lit_0, bool bounce_1)
{
    float3 _S162 = (float3)0.0f;
    emission_2 = _S162;
    uint index_4;
    float4 radiance_2;
    GiVoxel_0 voxel_8;
    uint clipIndex_1;
    bool _S163 = GiHitVoxelFrom_0(walk_0.clip_0, walk_0.clipCount_0, position_5, hit_7.normal_2, from_4, index_4, radiance_2, voxel_8, clipIndex_1);
    if(!_S163)
    {
        return float3(-1.0f, -1.0f, -1.0f);
    }
    float3 voxelEmission_0 = float3(GiUnpackHalf2_0(voxel_8.emissionRG_0), GiUnpackHalf2_0(voxel_8.emissionB_0).x);
    float3 voxelAlbedo_1 = GiUnpackRgba8_0(voxel_8.albedo_0).xyz;
    float3 _S164 = max(radiance_2.xyz - voxelEmission_0, _S162);
    bool back_0;
    if(!hit_7.frontFace_0)
    {
        back_0 = ((hit_7.flags_3) & 1U) == 0U;
    }
    else
    {
        back_0 = false;
    }
    GiVoxel_0 kept_3 = gSetModelInstances_gGiStaticVoxels_0[index_4];
    if(lit_0)
    {
        back_0 = !back_0;
    }
    else
    {
        back_0 = false;
    }
    if(back_0)
    {
        back_0 = (kept_3.albedo_0) == (voxel_8.albedo_0);
    }
    else
    {
        back_0 = false;
    }
    if(back_0)
    {
        back_0 = (kept_3.normal_0) == (voxel_8.normal_0);
    }
    else
    {
        back_0 = false;
    }
    float3 reflected_0;
    if(back_0)
    {
        float3 albedo_1 = voxelAlbedo_1 / 3.1415927410125732f;
        uint2 keptLight_0 = gSetModelInstances_gGiKept_0[index_4];
        float3 emitters_0 = albedo_1 * GiKeptIrradiance_0(gSetModelInstances_gGiKept_0[index_4], GiVoxelNormal_0(voxel_8.normal_0));
        float3 _S165 = max(GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_4]).xyz - voxelEmission_0, _S162);
        if(lead_0)
        {
            back_0 = (walk_0.cacheFastCount_0) != 0U;
        }
        else
        {
            back_0 = false;
        }
        if(back_0)
        {
            back_0 = (walk_0.reset_0) == 0U;
        }
        else
        {
            back_0 = false;
        }
        float ahead_0;
        if(back_0)
        {
            ahead_0 = GiAheadLead_0(gSetModelInstances_gGiAhead_0[index_4]);
        }
        else
        {
            ahead_0 = 0.0f;
        }
        if(isnan(ahead_0))
        {
            back_0 = true;
        }
        else
        {
            back_0 = isinf(ahead_0);
        }
        if(back_0)
        {
            ahead_0 = 0.0f;
        }
        float _S166 = max(dot(from_4 - lightAt_0, hit_7.normal_2), 0.0f);
        float3 _S167 = GiKeptIrradiance_0(keptLight_0, hit_7.normal_2);
        if(bounce_1)
        {
            reflected_0 = max(_S164 - _S165 - emitters_0, _S162) + voxelAlbedo_1 * ahead_0;
        }
        else
        {
            reflected_0 = _S162;
        }
        float3 _S168 = GiHitIrradiance_0(walk_0, lightAt_0, hit_7.normal_2, random_1, _S166);
        reflected_0 = reflected_0 + albedo_1 * (_S168 + _S167);
    }
    else
    {
        if(!bounce_1)
        {
            reflected_0 = _S162;
        }
        else
        {
            reflected_0 = _S164;
        }
    }
    float3 _S169 = GiHitEmission_0(hit_7);
    emission_2 = _S169;
    float3 _S170 = GiHitShare_0(hit_7, voxelAlbedo_1);
    return reflected_0 * _S170 + _S169;
}

bool GiHitVoxel_1(GiClipView_0 clip_7, float3 coordinate_1, float3 normal_9, float3 from_5, out uint index_5, out float4 radiance_3, out GiVoxel_0 voxel_9, out bool last_2)
{
    bool _S171 = !Skipped_0(64U);
    uint3 _S172 = clip_7.volumeSize_1.xyz;
    index_5 = 0U;
    radiance_3 = (float4)0.0f;
    voxel_9.albedo_0 = 0U;
    voxel_9.normal_0 = 0U;
    voxel_9.emissionRG_0 = 0U;
    voxel_9.emissionB_0 = 0U;
    last_2 = false;
    bool _S173;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        _S173 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) != 0U;
    }
    else
    {
        _S173 = false;
    }
    float3 _S174 = clip_7.volumeOrigin_1.xyz + (coordinate_1 + normal_9 * 0.10000000149011612f) * clip_7.volumeOrigin_1.w;
    uint refused_2 = 4294967295U;
    uint other_1 = 4294967295U;
    uint candidateIt_1 = 0U;
    for(;;)
    {
        if(candidateIt_1 < 9U)
        {
        }
        else
        {
            break;
        }
        int3 _S175;
        bool beside_1 = candidateIt_1 >= 3U;
        if(!beside_1)
        {
            float  kOffsets_1[int(3)] = { 0.5f, 0.0f, 1.0f };
            _S175 = int3(floor(coordinate_1 + normal_9 * kOffsets_1[candidateIt_1]));
        }
        else
        {
            break;
        }
        if(!GiInside_0(_S175, _S172))
        {
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        uint candidate_1 = clip_7.voxelFirst_1 + GiVoxelIndex_0(uint3(_S175), _S172);
        float4 found_2 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[candidate_1]);
        float _S176 = found_2.w;
        if(_S176 <= 0.0f)
        {
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        GiVoxel_0 met_1 = gSetModelInstances_gGiVoxels_0[candidate_1];
        bool drawn_1 = ((gSetModelInstances_gGiVoxels_0[candidate_1].normal_0) & 2147483648U) != 0U;
        float3 facing_1 = GiVoxelNormal_0(gSetModelInstances_gGiVoxels_0[candidate_1].normal_0);
        bool same_1 = (dot(normal_9, facing_1)) >= 0.5f;
        bool _S177;
        if(_S171)
        {
            _S177 = _S173;
        }
        else
        {
            _S177 = false;
        }
        bool apart_1;
        if(_S177)
        {
            apart_1 = GiRadianceApart_0(_S176);
        }
        else
        {
            apart_1 = false;
        }
        bool _S178;
        if(apart_1)
        {
            bool _S179 = GiApexSees_0(clip_7, candidate_1, met_1, _S175, _S174);
            _S178 = !_S179;
        }
        else
        {
            _S178 = false;
        }
        bool behind_1;
        if(_S178)
        {
            if(apart_1)
            {
                candidateIt_1 = candidateIt_1 + 1U;
                continue;
            }
            behind_1 = true;
        }
        else
        {
            behind_1 = false;
        }
        if(behind_1)
        {
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        bool _S180;
        if(_S176 < 0.75f)
        {
            _S180 = true;
        }
        else
        {
            if(!drawn_1)
            {
                _S180 = !same_1;
            }
            else
            {
                _S180 = false;
            }
        }
        uint refused_3;
        if(_S180)
        {
            if(refused_2 == 4294967295U)
            {
                refused_3 = candidate_1;
            }
            else
            {
                refused_3 = refused_2;
            }
            refused_2 = refused_3;
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        bool _S181;
        if(beside_1)
        {
            if(drawn_1)
            {
                _S181 = same_1;
            }
            else
            {
                _S181 = false;
            }
            bool _S182;
            if(_S181)
            {
                _S182 = (abs(dot(coordinate_1 - (float3(_S175) + 0.5f), facing_1) - GiVoxelPlane_0(met_1.normal_0))) < 0.25f;
            }
            else
            {
                _S182 = false;
            }
            _S181 = !_S182;
        }
        else
        {
            _S181 = false;
        }
        if(_S181)
        {
            if(other_1 == 4294967295U)
            {
                refused_3 = candidate_1;
            }
            else
            {
                refused_3 = other_1;
            }
            other_1 = refused_3;
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        index_5 = candidate_1;
        radiance_3 = found_2;
        voxel_9 = met_1;
        return true;
    }
    if(other_1 != 4294967295U)
    {
        refused_2 = other_1;
    }
    index_5 = refused_2;
    if(refused_2 == 4294967295U)
    {
        index_5 = 0U;
        return false;
    }
    last_2 = other_1 == 4294967295U;
    radiance_3 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[index_5]);
    voxel_9 = gSetModelInstances_gGiVoxels_0[index_5];
    return true;
}

bool GiHitVoxelFrom_1(uint first_2, uint clipCount_3, float3 position_6, float3 normal_10, float3 from_6, out uint index_6, out float4 radiance_4, out GiVoxel_0 voxel_10, out uint clipIndex_2)
{
    uint _S183;
    clipIndex_2 = first_2;
    index_6 = 0U;
    radiance_4 = (float4)0.0f;
    voxel_10.albedo_0 = 0U;
    voxel_10.normal_0 = 0U;
    voxel_10.emissionRG_0 = 0U;
    voxel_10.emissionB_0 = 0U;
    uint clipIt_2 = first_2;
    for(;;)
    {
        uint _S184 = clipIt_2 + 1U;
        _S183 = _S184;
        if(_S184 < clipCount_3)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 view_11 = GiClipViewAt_0(clipIt_2);
        if(all((abs(position_6 - view_11.fadeCenter_1.xyz)) < (view_11.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_2 = _S184;
    }
    uint _S185 = min(_S183, clipCount_3);
    bool any_1 = false;
    for(;;)
    {
        if(clipIt_2 < _S185)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_8 = GiClipViewAt_0(clipIt_2);
        float3 _S186 = clip_8.volumeOrigin_1.xyz;
        float _S187 = clip_8.volumeOrigin_1.w;
        uint foundIndex_1;
        float4 foundRadiance_1;
        GiVoxel_0 foundVoxel_1;
        bool last_3;
        bool _S188 = GiHitVoxel_1(clip_8, (position_6 - _S186) / _S187, normal_10, (from_6 - _S186) / _S187, foundIndex_1, foundRadiance_1, foundVoxel_1, last_3);
        if(!_S188)
        {
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        if((dot(GiVoxelNormal_0(foundVoxel_1.normal_0), normal_10)) < 0.0f)
        {
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        bool _S189;
        if(any_1)
        {
            _S189 = last_3;
        }
        else
        {
            _S189 = false;
        }
        if(_S189)
        {
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        index_6 = foundIndex_1;
        radiance_4 = foundRadiance_1;
        voxel_10 = foundVoxel_1;
        clipIndex_2 = clipIt_2;
        if(!last_3)
        {
            any_1 = true;
            break;
        }
        any_1 = true;
        clipIt_2 = clipIt_2 + 1U;
    }
    return any_1;
}

float3 GiHitLitAt_1(GiData_0 walk_1, float3 position_7, float3 lightAt_1, BvhHit_0 hit_8, float3 from_7, float random_2, out float3 emission_3, bool lead_1, bool lit_1, bool bounce_2)
{
    float3 _S190 = (float3)0.0f;
    emission_3 = _S190;
    uint index_7;
    float4 radiance_5;
    GiVoxel_0 voxel_11;
    uint clipIndex_3;
    bool _S191 = GiHitVoxelFrom_1(walk_1.clip_0, walk_1.clipCount_0, position_7, hit_8.normal_2, from_7, index_7, radiance_5, voxel_11, clipIndex_3);
    if(!_S191)
    {
        return float3(-1.0f, -1.0f, -1.0f);
    }
    float3 voxelEmission_1 = float3(GiUnpackHalf2_0(voxel_11.emissionRG_0), GiUnpackHalf2_0(voxel_11.emissionB_0).x);
    float3 voxelAlbedo_2 = GiUnpackRgba8_0(voxel_11.albedo_0).xyz;
    float3 _S192 = max(radiance_5.xyz - voxelEmission_1, _S190);
    bool back_1;
    if(!hit_8.frontFace_0)
    {
        back_1 = ((hit_8.flags_3) & 1U) == 0U;
    }
    else
    {
        back_1 = false;
    }
    GiVoxel_0 kept_4 = gSetModelInstances_gGiStaticVoxels_0[index_7];
    if(lit_1)
    {
        back_1 = !back_1;
    }
    else
    {
        back_1 = false;
    }
    if(back_1)
    {
        back_1 = (kept_4.albedo_0) == (voxel_11.albedo_0);
    }
    else
    {
        back_1 = false;
    }
    if(back_1)
    {
        back_1 = (kept_4.normal_0) == (voxel_11.normal_0);
    }
    else
    {
        back_1 = false;
    }
    float3 reflected_1;
    if(back_1)
    {
        float3 albedo_2 = voxelAlbedo_2 / 3.1415927410125732f;
        uint2 keptLight_1 = gSetModelInstances_gGiKept_0[index_7];
        float3 emitters_1 = albedo_2 * GiKeptIrradiance_0(gSetModelInstances_gGiKept_0[index_7], GiVoxelNormal_0(voxel_11.normal_0));
        float3 _S193 = max(GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_7]).xyz - voxelEmission_1, _S190);
        if(lead_1)
        {
            back_1 = (walk_1.cacheFastCount_0) != 0U;
        }
        else
        {
            back_1 = false;
        }
        if(back_1)
        {
            back_1 = (walk_1.reset_0) == 0U;
        }
        else
        {
            back_1 = false;
        }
        float ahead_1;
        if(back_1)
        {
            ahead_1 = GiAheadLead_0(gSetModelInstances_gGiAhead_0[index_7]);
        }
        else
        {
            ahead_1 = 0.0f;
        }
        if(isnan(ahead_1))
        {
            back_1 = true;
        }
        else
        {
            back_1 = isinf(ahead_1);
        }
        if(back_1)
        {
            ahead_1 = 0.0f;
        }
        float _S194 = max(dot(from_7 - lightAt_1, hit_8.normal_2), 0.0f);
        float3 _S195 = GiKeptIrradiance_0(keptLight_1, hit_8.normal_2);
        if(bounce_2)
        {
            reflected_1 = max(_S192 - _S193 - emitters_1, _S190) + voxelAlbedo_2 * ahead_1;
        }
        else
        {
            reflected_1 = _S190;
        }
        float3 _S196 = GiHitIrradiance_0(walk_1, lightAt_1, hit_8.normal_2, random_2, _S194);
        reflected_1 = reflected_1 + albedo_2 * (_S196 + _S195);
    }
    else
    {
        if(!bounce_2)
        {
            reflected_1 = _S190;
        }
        else
        {
            reflected_1 = _S192;
        }
    }
    float3 _S197 = GiHitEmission_0(hit_8);
    emission_3 = _S197;
    float3 _S198 = GiHitShare_0(hit_8, voxelAlbedo_2);
    return reflected_1 * _S198 + _S197;
}

struct GiScreen_0
{
    bool valid_0;
    ViewData_0 view_12;
    int2 pixel_0;
    float3 position_8;
    float3 normal_11;
    float metersPerPixel_0;
    uint turn_0;
    float3 around_0;
};

bool GiNearFarApart_0(GiData_0 gi_9)
{
    bool _S199;
    if(((gi_9.nearGather_0) & 4U) != 0U)
    {
        _S199 = (gi_9.nearReach_0) > 0.0f;
    }
    else
    {
        _S199 = false;
    }
    return _S199;
}

bool GiHitKnown_0(float3 radiance_6)
{
    return (radiance_6.x) >= 0.0f;
}

struct ShadowSurface_0
{
    float3 position_9;
    float3 normal_12;
    bool fromBehind_0;
    float metersPerPixel_1;
};

float3 ShadowPosition_0(ViewData_0 view_13, float2 pixel_1, float depth_0)
{
    float4 position_10 = mul(view_13.inverseViewProjection_0, float4((pixel_1 + 0.5f - view_13.viewport_0.xy) / view_13.viewport_0.zw * 2.0f - 1.0f, depth_0, 1.0f));
    return position_10.xyz / position_10.w;
}

bool ShadowSurfaceAt_0(int2 pixel_2, ViewData_0 view_14, out ShadowSurface_0 surface_0)
{
    float3 _S200 = (float3)0.0f;
    surface_0.position_9 = _S200;
    surface_0.normal_12 = _S200;
    surface_0.fromBehind_0 = false;
    surface_0.metersPerPixel_1 = 0.0f;
    int3 _S201 = int3(pixel_2, int(0));
    float depth_1 = gSetGlobalTextures_gTextures_0[4U].Load(_S201).x;
    if(depth_1 <= 0.0f)
    {
        return false;
    }
    float4 normal_13 = gSetGlobalTextures_gTextures_0[18U].Load(_S201);
    float2 _S202 = float2(pixel_2);
    float3 _S203 = ShadowPosition_0(view_14, _S202, depth_1);
    surface_0.position_9 = _S203;
    surface_0.normal_12 = normalize(normal_13.xyz * 2.0f - 1.0f);
    surface_0.fromBehind_0 = (normal_13.w) > 0.5f;
    surface_0.metersPerPixel_1 = max(distance(_S203, ShadowPosition_0(view_14, _S202 + float2(1.0f, 0.0f), depth_1)), 9.99999997475242708e-07f);
    return true;
}

float3 GiScreenLast_0(GiScreen_0 screen_0, int2 pixel_3)
{
    float2 _S204 = screen_0.view_12.viewport_0.xy;
    return gSetGlobalTextures_gTextures_0[1U].Load(int3(int2(clamp(float2(pixel_3) + gSetGlobalTextures_gTextures_0[51U].Load(int3(pixel_3, int(0))).xy, _S204, _S204 + screen_0.view_12.viewport_0.zw - 1.0f)), int(0))).xyz;
}

bool GiScreenAt_0(GiScreen_0 screen_1, float3 point_3, float3 facing_2, out float3 light_3)
{
    light_3 = (float3)0.0f;
    if(!screen_1.valid_0)
    {
        return false;
    }
    float4 clip_9 = mul(screen_1.view_12.viewProjection_0, float4(point_3, 1.0f));
    float _S205 = clip_9.w;
    if(_S205 <= 0.0f)
    {
        return false;
    }
    float2 ndc_0 = clip_9.xy / _S205;
    if(any((abs(ndc_0)) >= 1.0f))
    {
        return false;
    }
    int2 _S206 = int2(screen_1.view_12.viewport_0.xy + (ndc_0 * 0.5f + 0.5f) * screen_1.view_12.viewport_0.zw);
    ShadowSurface_0 there_0;
    bool _S207 = ShadowSurfaceAt_0(_S206, screen_1.view_12, there_0);
    if(!_S207)
    {
        return false;
    }
    bool _S208;
    if((abs(dot(there_0.position_9 - point_3, facing_2))) > (3.0f * there_0.metersPerPixel_1))
    {
        _S208 = true;
    }
    else
    {
        _S208 = (dot(there_0.normal_12, facing_2)) < 0.5f;
    }
    if(_S208)
    {
        return false;
    }
    light_3 = GiScreenLast_0(screen_1, _S206);
    return true;
}

bool GiScreenAround_0(GiScreen_0 screen_2, float reach_0, out float3 light_4)
{
    light_4 = (float3)0.0f;
    if(!screen_2.valid_0)
    {
        return false;
    }
    float _S209 = clamp(1.7000000476837158f * reach_0 / screen_2.metersPerPixel_0, 1.0f, 256.0f);
    uint tapIt_0 = 0U;
    uint count_2 = 0U;
    for(;;)
    {
        if(tapIt_0 < 4U)
        {
        }
        else
        {
            break;
        }
        float _S210 = float(tapIt_0);
        float angle_0 = (_S210 + frac(float(screen_2.turn_0) * 0.6180340051651001f)) * 1.5707962512969971f;
        int2 pixel_4 = screen_2.pixel_0 + int2(round(float2(cos(angle_0), sin(angle_0)) * (_S209 * sqrt((_S210 + 0.5f) / 4.0f))));
        float2 _S211 = float2(pixel_4);
        float2 _S212 = screen_2.view_12.viewport_0.xy;
        bool _S213;
        if(any(_S211 < _S212))
        {
            _S213 = true;
        }
        else
        {
            _S213 = any(_S211 >= (_S212 + screen_2.view_12.viewport_0.zw));
        }
        if(_S213)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        ShadowSurface_0 there_1;
        bool _S214 = ShadowSurfaceAt_0(pixel_4, screen_2.view_12, there_1);
        if(!_S214)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        bool _S215;
        if((abs(dot(there_1.position_9 - screen_2.position_8, screen_2.normal_11))) > (max(0.10000000149011612f * reach_0, 3.0f * screen_2.metersPerPixel_0)))
        {
            _S215 = true;
        }
        else
        {
            _S215 = (dot(there_1.normal_12, screen_2.normal_11)) < 0.80000001192092896f;
        }
        if(_S215)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        light_4 = light_4 + GiScreenLast_0(screen_2, pixel_4);
        count_2 = count_2 + 1U;
        tapIt_0 = tapIt_0 + 1U;
    }
    if(count_2 == 0U)
    {
        return false;
    }
    light_4 = light_4 / float(count_2);
    return true;
}

bool GiScreenHit_0(GiScreen_0 screen_3, BvhHit_0 hit_9, float3 point_4, float3 albedo_3, float3 emission_4, out float3 radiance_7, out bool shown_0)
{
    float3 _S216 = (float3)0.0f;
    radiance_7 = _S216;
    shown_0 = false;
    float3 light_5;
    bool _S217 = GiScreenAt_0(screen_3, point_4, hit_9.normal_2, light_5);
    if(_S217)
    {
        radiance_7 = max(light_5 - emission_4, _S216);
        shown_0 = true;
        return true;
    }
    float faces_1 = saturate(- dot(hit_9.normal_2, screen_3.normal_11));
    float3 leaving_0;
    bool left_1;
    if(faces_1 > 0.0f)
    {
        bool _S218 = GiScreenAround_0(screen_3, hit_9.t_0, leaving_0);
        left_1 = _S218;
    }
    else
    {
        left_1 = false;
    }
    bool _S219;
    if(!left_1)
    {
        _S219 = (screen_3.around_0.x) < 0.0f;
    }
    else
    {
        _S219 = false;
    }
    if(_S219)
    {
        return false;
    }
    float3 _S220 = max(screen_3.around_0, _S216);
    float3 _S221;
    if(left_1)
    {
        _S221 = lerp(_S220, leaving_0, (float3)faces_1);
    }
    else
    {
        _S221 = _S220;
    }
    radiance_7 = albedo_3 * _S221;
    return true;
}

float FogLayerDepthToGround_0(float extinction_2, float height_2, float altitude_1, float fall_0)
{
    float _S222 = max(altitude_1, 9.99999997475242708e-07f);
    return extinction_2 * height_2 * (1.0f - exp(- _S222 / height_2)) / _S222 * (_S222 / max(fall_0, _S222 / sqrt(12720.0f * _S222)));
}

float FogDepthToGround_0(uint _S223, int _S224, float _S225, float _S226)
{
    return FogLayerDepthToGround_0(gSetModelInstances_gAerialPerspectiveData_0[_S223][_S224].fog_0.x, gSetModelInstances_gAerialPerspectiveData_0[_S223][_S224].fog_0.y, _S225, _S226) + FogLayerDepthToGround_0(gSetModelInstances_gAerialPerspectiveData_0[_S223][_S224].fog_0.z, gSetModelInstances_gAerialPerspectiveData_0[_S223][_S224].fog_0.w, _S225 - gSetModelInstances_gAerialPerspectiveData_0[_S223][_S224].fogBankPlace_0.w, _S226);
}

float FogExponentialIntegral_0(float x_0)
{
    if(x_0 < 1.0f)
    {
        return - log(max(x_0, 1.00000000317107685e-30f)) - 0.57721567153930664f + x_0 * (0.99999195337295532f + x_0 * (-0.24991054832935333f + x_0 * (0.055199678987264633f + x_0 * (-0.009760039858520031f + x_0 * 0.0010785700287669897f))));
    }
    return exp(- x_0) / x_0 * (x_0 * (x_0 + 2.3347330093383789f) + 0.25062099099159241f) / (x_0 * (x_0 + 3.3306570053100586f) + 1.6815340518951416f);
}

float FogThroughIntegral_0(float depth_2, float least_0, float sine_0)
{
    if(!(depth_2 > 0.0f))
    {
        return sine_0;
    }
    float _S227 = clamp(least_0, 9.99999997475242708e-07f, 1.0f);
    float _S228 = - depth_2;
    float total_2 = min(sine_0, _S227) * exp(_S228 / _S227);
    float total_3;
    if(sine_0 > _S227)
    {
        total_3 = total_2 + (sine_0 * exp(_S228 / sine_0) - _S227 * exp(_S228 / _S227) - depth_2 * (FogExponentialIntegral_0(depth_2 / sine_0) - FogExponentialIntegral_0(depth_2 / _S227)));
    }
    else
    {
        total_3 = total_2;
    }
    return total_3;
}

float SkySubUv_0(float unit_0, float size_3)
{
    return 0.5f / size_3 + unit_0 * (size_3 - 1.0f) / size_3;
}

float2 SkyTransmittanceUv_0(float r_0, float mu_0)
{
    float h_0 = sqrt(1.282e+06f);
    float _S229 = r_0 * r_0;
    float rho_0 = sqrt(max(_S229 - 4.04496e+07f, 0.0f));
    float least_1 = 6460.0f - r_0;
    return float2(SkySubUv_0(saturate((max(- r_0 * mu_0 + sqrt(max(_S229 * (mu_0 * mu_0 - 1.0f) + 4.17316e+07f, 0.0f)), 0.0f) - least_1) / max(rho_0 + h_0 - least_1, 9.99999997475242708e-07f)), 256.0f), SkySubUv_0(saturate(rho_0 / h_0), 64.0f));
}

float3 SkyTransmittance_0(Texture2D<float4 > table_0, SamplerState linear_0, float r_1, float mu_1)
{
    return table_0.SampleLevel(linear_0, SkyTransmittanceUv_0(r_1, mu_1), 0.0f).xyz;
}

float SkySphere_0(float3 origin_8, float3 direction_9, float radius_0)
{
    float b_1 = dot(origin_8, direction_9);
    float discriminant_0 = b_1 * b_1 - (dot(origin_8, origin_8) - radius_0 * radius_0);
    if(discriminant_0 < 0.0f)
    {
        return -1.0f;
    }
    float root_0 = sqrt(discriminant_0);
    float _S230 = - b_1;
    float _S231 = _S230 - root_0;
    if(_S231 >= 0.0f)
    {
        return _S231;
    }
    float _S232 = _S230 + root_0;
    float _S233;
    if(_S232 >= 0.0f)
    {
        _S233 = _S232;
    }
    else
    {
        _S233 = -1.0f;
    }
    return _S233;
}

float SkySunVisible_0(float3 position_11, float3 sunDirection_0)
{
    float _S234;
    if((SkySphere_0(position_11, sunDirection_0, 6360.0f)) >= 0.0f)
    {
        _S234 = 0.0f;
    }
    else
    {
        _S234 = 1.0f;
    }
    return _S234;
}

float SkyCornetteShanksPhase_0(float cosine_0, float g_0)
{
    float _S235 = g_0 * g_0;
    return 0.11936620622873306f * (1.0f - _S235) / (2.0f + _S235) * (1.0f + cosine_0 * cosine_0) / pow(max(1.0f + _S235 - 2.0f * g_0 * cosine_0, 9.99999997475242708e-07f), 1.5f);
}

float3 EnvironmentMean_0(int _S236)
{
    float3 coefficient_0 = gSetModelInstances_gEnvironment_0[_S236].irradiance_0[int(0)].xyz;
    bool _S237;
    if(!Skipped_0(2048U))
    {
        _S237 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S237 = false;
    }
    float3 coefficient_1;
    if(_S237)
    {
        coefficient_1 = coefficient_0 + gSetGlobalTextures_gTextures_0[123U].Load(int3(int(0), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_0;
    }
    return max(coefficient_1 * 0.28209498524665833f, (float3)0.0f) * gPushConstants_0.environmentIntensity_0;
}

float3 EnvironmentDirection_0(float3 d_0)
{
    float angle_1 = - gPushConstants_0.environmentRotation_0;
    float c_0 = cos(angle_1);
    float s_0 = sin(angle_1);
    float _S238 = d_0.x;
    float _S239 = d_0.z;
    return float3(c_0 * _S238 + s_0 * _S239, d_0.y, - s_0 * _S238 + c_0 * _S239);
}

float2 EnvironmentCoordinates_0(float3 d_1)
{
    return float2(0.5f + atan2(d_1.z, d_1.x) / 6.2831854820251465f, acos(clamp(d_1.y, -1.0f, 1.0f)) / 3.1415927410125732f);
}

static uint gShadingViewId_0;

float SkySunViewCos_0(float3 direction_10, float3 sunDirection_1)
{
    float2 across_0 = direction_10.xz;
    float2 sunAcross_0 = sunDirection_1.xz;
    float lengths_0 = length(across_0) * length(sunAcross_0);
    float _S240;
    if(lengths_0 > 9.99999997475242708e-07f)
    {
        _S240 = dot(across_0, sunAcross_0) / lengths_0;
    }
    else
    {
        _S240 = 1.0f;
    }
    return _S240;
}

float2 SkyViewUvFrom_0(float viewZenithCos_0, float sunViewCos_0, float r_2)
{
    float beta_0 = acos(sqrt(max(r_2 * r_2 - 4.04496e+07f, 0.0f)) / r_2);
    float zenithHorizon_0 = 3.1415927410125732f - beta_0;
    float zenithAngle_0 = acos(clamp(viewZenithCos_0, -1.0f, 1.0f));
    float v_3;
    if(zenithAngle_0 < zenithHorizon_0)
    {
        v_3 = (1.0f - sqrt(max(1.0f - zenithAngle_0 / zenithHorizon_0, 0.0f))) * 0.5f;
    }
    else
    {
        v_3 = sqrt(saturate((zenithAngle_0 - zenithHorizon_0) / beta_0)) * 0.5f + 0.5f;
    }
    return float2(SkySubUv_0(sqrt(saturate(- sunViewCos_0 * 0.5f + 0.5f)), 256.0f), SkySubUv_0(v_3, 128.0f));
}

float3 SkyViewRadianceFrom_0(Texture2D<float4 > views_0, SamplerState linear_1, float3 direction_11, float3 sunDirection_2, float r_3, uint slab_0, uint slabCount_0)
{
    float2 _S241 = SkyViewUvFrom_0(direction_11.y, SkySunViewCos_0(direction_11, sunDirection_2), r_3);
    float2 uv_1 = _S241;
    uv_1[int(1)] = (float(slab_0) + _S241.y) / float(slabCount_0);
    return views_0.SampleLevel(linear_1, uv_1, 0.0f).xyz;
}

float2 SkyViewUv_0(float viewZenithCos_1, float sunViewCos_1)
{
    return SkyViewUvFrom_0(viewZenithCos_1, sunViewCos_1, 6360.00048828125f);
}

float3 SkyViewRadiance_0(Texture2D<float4 > view_15, SamplerState linear_2, float3 direction_12, float3 sunDirection_3)
{
    return view_15.SampleLevel(linear_2, SkyViewUv_0(direction_12.y, SkySunViewCos_0(direction_12, sunDirection_3)), 0.0f).xyz;
}

float3 SkyGlow_0(int _S242, float3 _S243)
{
    uint frameIndex_2 = gPushConstants_0.frameIndex_0;
    bool _S244;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {
        _S244 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S244 = false;
    }
    float3 color_5;
    if(_S244)
    {
        color_5 = SkyViewRadianceFrom_0(gSetGlobalTextures_gTextures_0[84U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S242].samplerId_1], _S243, gSetModelInstances_gEnvironment_0[_S242].skySun_0.xyz, 6360.0f + AerialPerspectiveAltitude_0(frameIndex_2, int(0), gSetView_gViewData_0[frameIndex_2][gShadingViewId_0].eyePosition_0.y), gShadingViewId_0, 4U);
    }
    else
    {
        color_5 = SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[50U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S242].samplerId_1], _S243, gSetModelInstances_gEnvironment_0[_S242].skySun_0.xyz);
    }
    float3 color_6 = color_5 + gSetModelInstances_gEnvironment_0[_S242].skyNight_0.z;
    if((gSetModelInstances_gEnvironment_0[_S242].skyMoonRadiance_0.w) > 0.0f)
    {
        color_5 = color_6 + SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[86U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S242].samplerId_1], _S243, gSetModelInstances_gEnvironment_0[_S242].skyMoon_0.xyz);
    }
    else
    {
        color_5 = color_6;
    }
    return color_5;
}

float3 SkySunDisk_0(int _S245, float3 _S246)
{
    float radius_1 = acos(gSetModelInstances_gEnvironment_0[_S245].skySun_0.w);
    return gSetModelInstances_gEnvironment_0[_S245].skySunRadiance_0.xyz * (1.0f - smoothstep(radius_1 * 0.89999997615814209f, radius_1 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S246 - gSetModelInstances_gEnvironment_0[_S245].skySun_0.xyz), 1.0f))));
}

float3 SkyMoonDisk_0(int _S247, float3 _S248)
{
    float3 moon_0 = gSetModelInstances_gEnvironment_0[_S247].skyMoon_0.xyz;
    float radius_2 = acos(clamp(gSetModelInstances_gEnvironment_0[_S247].skyMoon_0.w, -1.0f, 1.0f));
    bool _S249;
    if(radius_2 <= 0.0f)
    {
        _S249 = true;
    }
    else
    {
        _S249 = (gSetModelInstances_gEnvironment_0[_S247].skyMoonRadiance_0.w) <= 0.0f;
    }
    if(_S249)
    {
        return (float3)0.0f;
    }
    float disk_0 = 1.0f - smoothstep(radius_2 * 0.89999997615814209f, radius_2 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S248 - moon_0), 1.0f)));
    if(disk_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 across_1 = (_S248 - moon_0 * dot(_S248, moon_0)) / max(sin(radius_2), 9.99999997475242708e-07f);
    return gSetModelInstances_gEnvironment_0[_S247].skyMoonRadiance_0.xyz * saturate(dot(normalize(across_1 - moon_0 * sqrt(saturate(1.0f - dot(across_1, across_1)))), gSetModelInstances_gEnvironment_0[_S247].skySun_0.xyz)) * disk_0;
}

float2 GiOctahedral_0(float3 n_1)
{
    float3 _S250 = n_1 / (abs(n_1.x) + abs(n_1.y) + abs(n_1.z));
    float2 _S251 = _S250.xy;
    float2 o_1;
    if((_S250.z) < 0.0f)
    {
        o_1 = (1.0f - abs(_S250.yx)) * select(_S251 >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    else
    {
        o_1 = _S251;
    }
    return o_1;
}

float3 ViewRay_0(uint _S252, uint _S253, float2 _S254)
{
    float4 nearPoint_0 = mul(gSetView_gViewData_0[_S252][_S253].inverseViewProjection_0, float4(_S254, 1.0f, 1.0f));
    float4 farPoint_0 = mul(gSetView_gViewData_0[_S252][_S253].inverseViewProjection_0, float4(_S254, 0.0f, 1.0f));
    return normalize(farPoint_0.xyz * nearPoint_0.w - nearPoint_0.xyz * farPoint_0.w);
}

uint SkyStarHash_0(uint2 cell_0)
{
    uint hash_0 = (cell_0.x * 2376512323U) ^ (cell_0.y * 3625334849U);
    uint hash_1 = (hash_0 ^ (hash_0 >> int(13))) * 2146121005U;
    return hash_1 ^ (hash_1 >> int(15));
}

float3 SkyStars_0(int _S255, float3 _S256)
{
    bool _S257;
    if((gSetModelInstances_gEnvironment_0[_S255].skySun_0.y) > 0.0f)
    {
        _S257 = true;
    }
    else
    {
        _S257 = (gSetModelInstances_gEnvironment_0[_S255].skySunRadiance_0.w) <= 0.0f;
    }
    if(_S257)
    {
        return (float3)0.0f;
    }
    float latitude_0 = gSetModelInstances_gEnvironment_0[_S255].skyNight_0.y;
    float _S258 = _S256.y;
    float _S259 = - _S256.z;
    float _S260 = sin(latitude_0);
    float _S261 = cos(latitude_0);
    float sinDeclination_0 = _S258 * _S260 + _S259 * _S261;
    float ascension_0 = gSetModelInstances_gEnvironment_0[_S255].skyNight_0.x - atan2(- _S256.x, _S258 * _S261 - _S259 * _S260);
    float cosDeclination_0 = sqrt(saturate(1.0f - sinDeclination_0 * sinDeclination_0));
    float3 equatorial_0 = float3(cosDeclination_0 * cos(ascension_0), cosDeclination_0 * sin(ascension_0), sinDeclination_0);
    int2 _S262 = int2(floor((GiOctahedral_0(equatorial_0) * 0.5f + 0.5f) * 1024.0f));
    uint _S263 = min(gShadingViewId_0, 3U);
    float _S264 = 0.69999998807907104f * max(length(ViewRay_0(gPushConstants_0.frameIndex_0, _S263, float2(0.0f, 2.0f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S263].viewport_0.w, 1.0f))) - ViewRay_0(gPushConstants_0.frameIndex_0, _S263, float2(0.0f, 0.0f))), 9.9999997473787516e-06f);
    float3 _S265 = (float3)0.0f;
    int y_0 = int(-1);
    float3 light_6 = _S265;
    for(;;)
    {
        if(y_0 <= int(1))
        {
        }
        else
        {
            break;
        }
        int x_1 = int(-1);
        float3 light_7 = light_6;
        for(;;)
        {
            if(x_1 <= int(1))
            {
            }
            else
            {
                break;
            }
            int2 other_2 = _S262 + int2(x_1, y_0);
            int _S266 = other_2.x;
            int2 other_3;
            if(_S266 < int(0))
            {
                other_3 = int2(int(0), int(1023) - other_2.y);
            }
            else
            {
                if(_S266 >= int(1024))
                {
                    other_3 = int2(int(1023), int(1023) - other_2.y);
                }
                else
                {
                    other_3 = other_2;
                }
            }
            int _S267 = other_3.y;
            int2 other_4;
            if(_S267 < int(0))
            {
                other_4 = int2(int(1023) - other_3.x, int(0));
            }
            else
            {
                if(_S267 >= int(1024))
                {
                    other_4 = int2(int(1023) - other_3.x, int(1023));
                }
                else
                {
                    other_4 = other_3;
                }
            }
            uint hash_2 = SkyStarHash_0(uint2(other_4));
            if((hash_2 & 255U) >= 3U)
            {
                x_1 = x_1 + int(1);
                continue;
            }
            float angle_2 = length(GiFromOctahedral_0((float2(other_4) + float2(float((hash_2 >> int(8)) & 255U), float((hash_2 >> int(16)) & 255U)) / 255.0f) / 1024.0f * 2.0f - 1.0f) - equatorial_0);
            light_7 = light_7 + 5.07812472627655609e-11f * pow(10.0f, -0.40000000596046448f * max(6.5f + 2.0f * log10((float(SkyStarHash_0(uint2(hash_2, 2654435769U))) + 0.5f) / 4.294967296e+09f), -1.5f)) / (6.2831854820251465f * _S264 * _S264) * exp(-0.5f * angle_2 * angle_2 / (_S264 * _S264));
            x_1 = x_1 + int(1);
        }
        y_0 = y_0 + int(1);
        light_6 = light_7;
    }
    return light_6;
}

float3 SkyRadiance_0(int _S268, float3 _S269)
{
    float3 color_7 = SkyGlow_0(_S268, _S269) + SkySunDisk_0(_S268, _S269);
    float3 color_8;
    if((gSetModelInstances_gEnvironment_0[_S268].skyMoonRadiance_0.w) > 0.0f)
    {
        color_8 = color_7 + SkyMoonDisk_0(_S268, _S269);
    }
    else
    {
        color_8 = color_7;
    }
    return color_8 + SkyStars_0(_S268, _S269);
}

float3 EnvironmentRadianceClear_0(int _S270, float3 _S271, float _S272)
{
    float lod_0 = _S272 * (gSetModelInstances_gEnvironment_0[_S270].levelCount_0 - 1.0f);
    float3 d_2 = EnvironmentDirection_0(_S271);
    float3 sampled_0 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S270].textureId_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S270].samplerId_1], EnvironmentCoordinates_0(d_2), lod_0).xyz;
    bool _S273;
    if((gSetModelInstances_gEnvironment_0[_S270].skySunRadiance_0.w) > 0.0f)
    {
        _S273 = lod_0 < 1.0f;
    }
    else
    {
        _S273 = false;
    }
    float3 sampled_1;
    if(_S273)
    {
        sampled_1 = lerp(SkyRadiance_0(_S270, d_2), sampled_0, (float3)lod_0);
    }
    else
    {
        sampled_1 = sampled_0;
    }
    return sampled_1 * gPushConstants_0.environmentIntensity_0;
}

float2 CloudEnvironmentUv_0(float3 d_3)
{
    float3 _S274 = d_3;
    _S274[int(1)] = max(d_3.y, 0.0f);
    float2 p_0 = _S274.xz / max(abs(_S274.x) + _S274.y + abs(_S274.z), 9.99999997475242708e-07f);
    float _S275 = p_0.x;
    float _S276 = p_0.y;
    return float2(_S275 + _S276, _S275 - _S276) * 0.5f + 0.5f;
}

float4 CloudEnvironmentAt_0(float3 direction_13, float roughness_6)
{
    uint width_0;
    uint height_3;
    uint levelCount_1;
    gSetGlobalTextures_gTextures_0[122U].GetDimensions(0U, width_0, height_3, levelCount_1);
    return lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), gSetGlobalTextures_gTextures_0[122U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_13), clamp(log2(max(2.5999999046325684f * roughness_6 * roughness_6 / 0.0048828125f, 1.0f)), 0.0f, float(levelCount_1 - 1U))), (float4)saturate(1.0f + direction_13.y / max(roughness_6, 0.05000000074505806f)));
}

float3 EnvironmentRadiance_0(int _S277, float3 _S278, float _S279, float _S280)
{
    float3 _S281 = EnvironmentRadianceClear_0(_S277, _S278, _S279);
    if(Skipped_0(2048U))
    {
        return _S281;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S281;
    }
    float4 clouds_1 = CloudEnvironmentAt_0(_S278, _S280);
    return _S281 * clouds_1.w + clouds_1.xyz;
}

float3 FogAround_0(int _S282, float3 _S283, float _S284, out float3 _S285)
{
    float3 _S286 = EnvironmentMean_0(_S282);
    float3 _S287 = EnvironmentRadiance_0(_S282, _S283, 0.20000000298023224f, 0.60000002384185791f);
    float3 _S288 = EnvironmentRadianceClear_0(_S282, float3(0.0f, -1.0f, 0.0f), 0.20000000298023224f);
    float slope_0 = _S283.y / 0.080000005662441254f;
    float _S289 = 1.0f - _S284;
    _S285 = _S284 * min((0.5f - 0.5f * slope_0 / sqrt(1.0f + slope_0 * slope_0)) * _S288, _S287) + _S289 * min(0.5f * _S288, _S286);
    return _S284 * _S287 + _S289 * _S286;
}

float3 FogAroundShaded_0(int _S290, float3 _S291, float _S292, float _S293)
{
    float3 ground_0;
    float3 _S294 = FogAround_0(_S290, _S291, _S292, ground_0);
    return _S294 - (1.0f - _S293) * ground_0;
}

void FogToSky_0(uint _S295, int _S296, float3 _S297, float _S298, float _S299, float _S300, out float3 _S301, out float3 _S302)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S303 = gSetModelInstances_gAerialPerspectiveData_0[_S295];
    _S301 = (float3)0.0f;
    _S302 = (float3)1.0f;
    bool _S304;
    if((_S303[_S296].enabled_2) == 0U)
    {
        _S304 = true;
    }
    else
    {
        _S304 = (_S303[_S296].fog_0.x) <= 0.0f;
    }
    if(_S304)
    {
        return;
    }
    float _S305 = AerialPerspectiveAltitude_0(_S295, _S296, _S298);
    float _S306 = min(2.0f * _S299 * _S299, 1.0f);
    float through_0;
    if(_S306 < 0.0010000000474974513f)
    {
        float _S307 = _S297.y;
        if(_S307 >= 0.0f)
        {
            through_0 = FogDepthToSky_0(_S295, _S296, _S305, _S307);
        }
        else
        {
            through_0 = FogDepthToGround_0(_S295, _S296, _S305, - _S307);
        }
        through_0 = exp(- through_0);
    }
    else
    {
        float _S308 = FogDepthToSky_0(_S295, _S296, _S305, 1.0f);
        float _S309 = FogDepthToGround_0(_S295, _S296, _S305, 1.0f);
        float upLeast_0 = _S308 / max(FogDepthToSky_0(_S295, _S296, _S305, 0.0f), 9.999999960041972e-13f);
        float downLeast_0 = _S309 / max(FogDepthToGround_0(_S295, _S296, _S305, 0.0f), 9.999999960041972e-13f);
        float _S310 = _S297.y;
        float _S311 = max(_S310 - _S306, -1.0f);
        float _S312 = min(_S310 + _S306, 1.0f);
        through_0 = saturate((FogThroughIntegral_0(_S308, upLeast_0, max(_S312, 0.0f)) - FogThroughIntegral_0(_S308, upLeast_0, max(_S311, 0.0f)) + FogThroughIntegral_0(_S309, downLeast_0, max(- _S311, 0.0f)) - FogThroughIntegral_0(_S309, downLeast_0, max(- _S312, 0.0f))) / max(_S312 - _S311, 9.99999997475242708e-07f));
    }
    float4 _S313 = _S303[_S296].sun_0;
    float3 sun_1 = _S303[_S296].sun_0.xyz;
    float r_4 = 6360.0f + _S305;
    float3 _S314;
    if((_S303[_S296].skyLighting_0) != 0U)
    {
        _S314 = SkyTransmittance_0(gSetGlobalTextures_gTextures_0[82U], gSetGlobalSamplers_gSamplers_0[3U], r_4, sun_1.y) * SkySunVisible_0(float3(0.0f, r_4, 0.0f), sun_1);
    }
    else
    {
        _S314 = _S303[_S296].airColor_0.xyz;
    }
    _S301 = _S303[_S296].fogScattering_0.xyz * (_S314 * exp(- FogDepthToSky_0(_S295, _S296, _S305, sun_1.y)) * (SkyCornetteShanksPhase_0(dot(_S297, sun_1), _S303[_S296].fogScattering_0.w) * _S313.w * _S300) + FogAroundShaded_0(int(0), _S297, _S303[_S296].fogForwardShare_0, _S300)) * (1.0f - through_0);
    _S302 = (float3)through_0;
    return;
}

float3 EnvironmentRadiance_1(int _S315, float3 _S316, float _S317)
{
    return EnvironmentRadiance_0(_S315, _S316, _S317, _S317);
}

float3 BackdropRadiance_0(int _S318, float3 _S319, out float3 _S320)
{
    _S320 = (float3)0.0f;
    if(!((gSetModelInstances_gEnvironment_0[_S318].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadianceClear_0(_S318, _S319, 0.0f);
    }
    float3 d_4 = EnvironmentDirection_0(_S319);
    _S320 = SkySunDisk_0(_S318, d_4);
    if((gSetModelInstances_gEnvironment_0[_S318].skyMoonRadiance_0.w) > 0.0f)
    {
        _S320 = _S320 + SkyMoonDisk_0(_S318, d_4);
    }
    _S320 = _S320 * gPushConstants_0.environmentIntensity_0;
    return (SkyGlow_0(_S318, d_4) + SkyStars_0(_S318, d_4)) * gPushConstants_0.environmentIntensity_0;
}

float3 EnvironmentRadianceWithoutLights_0(int _S321, float3 _S322)
{
    if(!((gSetModelInstances_gEnvironment_0[_S321].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadiance_1(_S321, _S322, 1.0f / max(gSetModelInstances_gEnvironment_0[_S321].levelCount_0 - 1.0f, 1.0f));
    }
    float3 disks_0;
    float3 _S323 = BackdropRadiance_0(_S321, _S322, disks_0);
    if(Skipped_0(2048U))
    {
        return _S323;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S323;
    }
    float4 clouds_2 = CloudEnvironmentAt_0(_S322, 0.0f);
    return _S323 * clouds_2.w + clouds_2.xyz;
}

float3 EnvironmentRadianceSeenFrom_0(int _S324, float3 _S325, float _S326)
{
    float3 fogLight_0;
    float3 fogTransmittance_0;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), _S325, _S326, 0.0f, 1.0f, fogLight_0, fogTransmittance_0);
    return EnvironmentRadianceWithoutLights_0(_S324, _S325) * fogTransmittance_0 + fogLight_0;
}

struct GiSeen_0
{
    uint  masks_0[int(2)];
};

GiSeen_0 GiSeenNone_0()
{
    GiSeen_0 seen_0;
    seen_0.masks_0[int(0)] = 0U;
    seen_0.masks_0[int(1)] = 0U;
    return seen_0;
}

struct GiSample_0
{
    float4 r_5;
    float4 g_1;
    float4 b_2;
    float4 z_0;
    float4 last_4;
    bool valid_1;
    bool inside_0;
    float held_0;
};

float GiClipWeight_0(GiClipView_0 clip_10, float3 position_12)
{
    uint lookupLevel_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0;
    bool _S327;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0) != 0U)
    {
        _S327 = (clip_10.level_1 + 1U) < lookupLevel_1;
    }
    else
    {
        _S327 = false;
    }
    if(_S327)
    {
        return 0.0f;
    }
    float3 _S328 = clip_10.volumeOrigin_1.xyz;
    float _S329 = clip_10.volumeOrigin_1.w;
    float3 coordinate_2 = (position_12 - _S328) / _S329;
    float3 _S330 = float3(clip_10.volumeSize_1.xyz);
    float _S331 = coordinate_2.x;
    float _S332 = coordinate_2.y;
    float _S333 = coordinate_2.z;
    float _S334 = min(min(_S331, _S332), min(_S333, min(min(_S330.x - _S331, _S330.y - _S332), _S330.z - _S333)));
    if((clip_10.clip_1 + 1U) >= (clip_10.clipCount_1))
    {
        return saturate(_S334 / clip_10.probeSpacing_0);
    }
    GiClipView_0 last_5 = GiClipViewAt_0(clip_10.clipCount_1 - 1U);
    float3 lastLow_0 = (last_5.volumeOrigin_1.xyz - _S328) / _S329;
    vector<bool,3> _S335 = lastLow_0 > -0.5f;
    vector<bool,3> _S336 = (lastLow_0 + float3(last_5.volumeSize_1.xyz) * (last_5.volumeOrigin_1.w / _S329)) < (_S330 + clip_10.probeSpacing_0 - 0.5f);
    float clampedEdge_0 = 1.00000001504746622e+30f;
    uint axisIt_0 = 0U;
    for(;;)
    {
        if(axisIt_0 < 3U)
        {
        }
        else
        {
            break;
        }
        float clampedEdge_1;
        if(_S335[axisIt_0])
        {
            clampedEdge_1 = min(clampedEdge_0, coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_1 = clampedEdge_0;
        }
        if(_S336[axisIt_0])
        {
            clampedEdge_0 = min(clampedEdge_1, _S330[axisIt_0] - coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_0 = clampedEdge_1;
        }
        axisIt_0 = axisIt_0 + 1U;
    }
    float width_1 = clip_10.fadeExtent_1.w;
    float3 beyond_0 = abs(position_12 - clip_10.fadeCenter_1.xyz) - (clip_10.fadeExtent_1.xyz - (clip_10.probeSpacing_0 * _S329 + width_1));
    float fade_0 = 1.0f - smoothstep(0.0f, width_1, max(beyond_0.x, max(beyond_0.y, beyond_0.z)));
    if(_S334 <= (clip_10.probeSpacing_0))
    {
        return 0.0f;
    }
    return min(fade_0, saturate((clampedEdge_0 - clip_10.probeSpacing_0) * _S329 / width_1));
}

bool GiSidesHas_0(GiSeen_0 seen_1, GiClipView_0 clip_11)
{
    bool has_0 = false;
    uint slotIt_0 = 0U;
    for(;;)
    {
        if(slotIt_0 < 2U)
        {
        }
        else
        {
            break;
        }
        if(has_0)
        {
            has_0 = true;
        }
        else
        {
            uint _S337 = slotIt_0;
            bool _S338;
            if(((seen_1.masks_0[slotIt_0]) & 536870912U) != 0U)
            {
                _S338 = (((seen_1.masks_0[_S337]) >> 27U) & 3U) == ((clip_11.level_1) & 3U);
            }
            else
            {
                _S338 = false;
            }
            has_0 = _S338;
        }
        slotIt_0 = slotIt_0 + 1U;
    }
    return has_0;
}

GiSample_0 GiSampleClipAt_0(GiClipView_0 gi_10, float3 coordinate_3)
{
    float3 _S339 = coordinate_3;
    float3 _S340 = float3(gi_10.volumeSize_1.xyz);
    _S339[int(0)] = clamp(coordinate_3.x, 0.5f, _S340.x - 0.5f) + float(gi_10.volumeImageX_1);
    _S339[int(2)] = clamp(_S339.z, 0.5f, _S340.z - 0.5f) + float(gi_10.volumeImage_1.w);
    float3 uvw_0 = _S339 / float3(gi_10.volumeImage_1.xyz);
    GiSample_0 result_0;
    float4 _S341 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f);
    result_0.last_4 = _S341;
    float weight_1 = _S341.w;
    bool _S342 = weight_1 > 1.00000001168609742e-07f;
    result_0.valid_1 = _S342;
    float scale_0;
    if(_S342)
    {
        scale_0 = 1.0f / weight_1;
    }
    else
    {
        scale_0 = 0.0f;
    }
    result_0.r_5 = gSetGlobalTextures_gGiVolumes_0[int(0)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_0;
    result_0.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_0;
    result_0.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_0;
    result_0.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_0;
    result_0.last_4 = float4(result_0.last_4.xyz * scale_0, weight_1);
    result_0.inside_0 = true;
    result_0.held_0 = 1.0f;
    return result_0;
}

float3 GiSidesTap_0(GiClipView_0 clip_12, float3 position_13, float3 normal_14)
{
    float _S343 = clip_12.volumeOrigin_1.w;
    return clamp((position_13 + normal_14 * (0.5f * _S343) - clip_12.volumeOrigin_1.xyz) / _S343, (float3)0.5f, float3(clip_12.volumeSize_1.xyz) - 0.5f) - 0.5f;
}

int3 GiSidesStep_0(uint step_1)
{
    if(step_1 == 0U)
    {
        return int3(int(0), int(0), int(0));
    }
    uint _S344 = step_1 - 1U;
    uint axis_1 = _S344 >> int(1);
    int3 _S345 = int3(int(axis_1 == 0U), int(axis_1 == 1U), int(axis_1 == 2U));
    int _S346;
    if((_S344 & 1U) == 0U)
    {
        _S346 = int(1);
    }
    else
    {
        _S346 = int(-1);
    }
    return _S345 * _S346;
}

uint GiSidesHidden_0(GiClipView_0 clip_13, float3 coordinate_4, float3 position_14, float3 normal_15, GiSeen_0 seen_2, out int3 step_2)
{
    bool _S347;
    int3 _S348 = int3(int(0), int(0), int(0));
    step_2 = _S348;
    if(((seen_2.masks_0[int(0)]) | (seen_2.masks_0[int(1)])) == 0U)
    {
        return 0U;
    }
    uint mask_2 = 0U;
    uint slotIt_1 = 0U;
    for(;;)
    {
        if(slotIt_1 < 2U)
        {
        }
        else
        {
            break;
        }
        uint _S349 = slotIt_1;
        if(((seen_2.masks_0[slotIt_1]) & 536870912U) != 0U)
        {
            _S347 = (((seen_2.masks_0[_S349]) >> 27U) & 3U) == ((clip_13.level_1) & 3U);
        }
        else
        {
            _S347 = false;
        }
        if(_S347)
        {
            mask_2 = seen_2.masks_0[_S349];
        }
        slotIt_1 = slotIt_1 + 1U;
    }
    if(mask_2 == 0U)
    {
        _S347 = true;
    }
    else
    {
        _S347 = (mask_2 & 16384U) != 0U;
    }
    if(_S347)
    {
        return 0U;
    }
    float3 tap_0 = GiSidesTap_0(clip_13, position_14, normal_15);
    int3 first_3 = int3(floor(tap_0));
    int3 first_4 = first_3 + select((first_3 & int(1)) != int3(int((mask_2 >> 8U) & 1U), int((mask_2 >> 9U) & 1U), int((mask_2 >> 10U) & 1U)), select((tap_0 - float3(first_3)) < 0.5f, int3(int(-1), int(-1), int(-1)), int3(int(1), int(1), int(1))), _S348);
    int3 _S350 = GiSidesStep_0((mask_2 >> 11U) & 7U);
    step_2 = _S350;
    int3 first_5 = first_4 + _S350;
    float3 lookup_0 = clamp(coordinate_4 + float3(_S350), (float3)0.5f, float3(clip_13.volumeSize_1.xyz) - 0.5f) - 0.5f;
    int3 _S351 = int3(floor(lookup_0));
    float3 _S352 = lookup_0 - float3(_S351);
    uint cornerIt_1 = 0U;
    uint hidden_0 = 0U;
    for(;;)
    {
        if(cornerIt_1 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_1 = int3(int(cornerIt_1 & 1U), int((cornerIt_1 >> int(1)) & 1U), int(cornerIt_1 >> int(2)));
        int3 offset_1 = _S351 + corner_1 - first_5;
        if(any(offset_1 < int(0)))
        {
            _S347 = true;
        }
        else
        {
            _S347 = any(offset_1 > int(1));
        }
        uint hidden_1;
        if(_S347)
        {
            float3 share_3 = lerp(1.0f - _S352, _S352, float3(corner_1));
            if((share_3.x * share_3.y * share_3.z) < 0.03125f)
            {
                hidden_1 = hidden_0 | (1U << cornerIt_1);
            }
            else
            {
                hidden_1 = hidden_0;
            }
            cornerIt_1 = cornerIt_1 + 1U;
            hidden_0 = hidden_1;
            continue;
        }
        if((mask_2 & (1U << uint(offset_1.x + offset_1.y * int(2) + offset_1.z * int(4)))) == 0U)
        {
            hidden_1 = hidden_0 | (1U << cornerIt_1);
        }
        else
        {
            hidden_1 = hidden_0;
        }
        cornerIt_1 = cornerIt_1 + 1U;
        hidden_0 = hidden_1;
    }
    return hidden_0;
}

float3 GiFacingAxis_0(uint facing_3)
{
    float3 axis_2 = (float3)0.0f;
    uint _S353 = facing_3 >> int(1);
    float _S354;
    if((facing_3 & 1U) != 0U)
    {
        _S354 = -1.0f;
    }
    else
    {
        _S354 = 1.0f;
    }
    axis_2[_S353] = _S354;
    return axis_2;
}

bool GiVoxelBetweenSides_0(GiVoxel_0 voxel_12)
{
    return ((((voxel_12.emissionB_0) >> 19U) & ((voxel_12.emissionB_0) >> 25U)) & 63U) != 0U;
}

bool GiVoxelSided_0(GiVoxel_0 voxel_13, bool sheets_0)
{
    bool _S355;
    if(((voxel_13.normal_0) & 2147483648U) != 0U)
    {
        if(GiVoxelBetweenSides_0(voxel_13))
        {
            _S355 = true;
        }
        else
        {
            if(sheets_0)
            {
                _S355 = ((voxel_13.emissionB_0) & 262144U) != 0U;
            }
            else
            {
                _S355 = false;
            }
        }
    }
    else
    {
        _S355 = false;
    }
    return _S355;
}

uint GiFarSides_0(GiClipView_0 gi_11, float3 coordinate_5, float3 normal_16, float3 surface_1)
{
    bool _S356;
    uint3 size_4 = gi_11.volumeSize_1.xyz;
    float3 tap_1 = clamp(coordinate_5, (float3)0.5f, float3(size_4) - 0.5f) - 0.5f;
    int3 _S357 = int3(floor(tap_1));
    float3 _S358 = tap_1 - float3(_S357);
    bool _S359 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheThin_0) > 1U;
    uint cornerIt_2 = 0U;
    uint far_0 = 0U;
    for(;;)
    {
        if(cornerIt_2 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_2 = int3(int(cornerIt_2 & 1U), int((cornerIt_2 >> int(1)) & 1U), int(cornerIt_2 >> int(2)));
        float3 share_4 = lerp(1.0f - _S358, _S358, float3(corner_2));
        int3 at_3 = _S357 + corner_2;
        bool _S360;
        if((share_4.x * share_4.y * share_4.z) <= 0.0f)
        {
            _S360 = true;
        }
        else
        {
            _S360 = !GiInside_0(at_3, size_4);
        }
        if(_S360)
        {
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        GiVoxel_0 voxel_14 = gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)];
        float3 _S361 = float3(at_3) + 0.5f;
        float3 offset_2 = coordinate_5 - _S361;
        uint _S362 = ((gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)].emissionB_0) >> 19U) & 63U;
        bool behind_2 = false;
        uint facingIt_0 = 0U;
        for(;;)
        {
            bool _S363;
            if(facingIt_0 < 6U)
            {
                _S363 = _S362 != 0U;
            }
            else
            {
                _S363 = false;
            }
            if(_S363)
            {
            }
            else
            {
                break;
            }
            if(behind_2)
            {
                behind_2 = true;
            }
            else
            {
                if((_S362 & (1U << facingIt_0)) != 0U)
                {
                    _S356 = (dot(offset_2, GiFacingAxis_0(facingIt_0))) < -0.5f;
                }
                else
                {
                    _S356 = false;
                }
                behind_2 = _S356;
            }
            facingIt_0 = facingIt_0 + 1U;
        }
        if(behind_2)
        {
            if(((voxel_14.normal_0) & 2147483648U) != 0U)
            {
                _S356 = (dot(GiVoxelNormal_0(voxel_14.normal_0), normal_16)) >= 0.5f;
            }
            else
            {
                _S356 = false;
            }
            _S356 = !_S356;
        }
        else
        {
            _S356 = false;
        }
        uint far_1;
        if(_S356)
        {
            far_1 = far_0 | (1U << cornerIt_2);
        }
        else
        {
            far_1 = far_0;
        }
        if(!GiVoxelSided_0(voxel_14, _S359))
        {
            far_0 = far_1;
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        float3 voxelNormal_0 = GiVoxelNormal_0(voxel_14.normal_0);
        bool _S364;
        if((dot(offset_2, voxelNormal_0) - GiVoxelPlane_0(voxel_14.normal_0)) < -0.03125f)
        {
            _S364 = true;
        }
        else
        {
            if((dot(voxelNormal_0, normal_16)) < -0.5f)
            {
                _S364 = (dot(_S361 - surface_1, normal_16)) < 0.0f;
            }
            else
            {
                _S364 = false;
            }
        }
        uint far_2;
        if(_S364)
        {
            far_2 = far_1 | (1U << cornerIt_2);
        }
        else
        {
            far_2 = far_1;
        }
        far_0 = far_2;
        cornerIt_2 = cornerIt_2 + 1U;
    }
    return far_0;
}

GiSample_0 GiSampleClipWithout_0(GiClipView_0 gi_12, float3 coordinate_6, uint without_0)
{
    uint3 size_5 = gi_12.volumeSize_1.xyz;
    float3 tap_2 = clamp(coordinate_6, (float3)0.5f, float3(size_5) - 0.5f) - 0.5f;
    int3 _S365 = int3(floor(tap_2));
    float3 _S366 = tap_2 - float3(_S365);
    float4  sum_0[int(5)];
    uint volumeIt_0 = 0U;
    for(;;)
    {
        if(volumeIt_0 < 5U)
        {
        }
        else
        {
            break;
        }
        sum_0[volumeIt_0] = (float4)0.0f;
        volumeIt_0 = volumeIt_0 + 1U;
    }
    uint cornerIt_3 = 0U;
    float kept_5 = 0.0f;
    for(;;)
    {
        if(cornerIt_3 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_3 = int3(int(cornerIt_3 & 1U), int((cornerIt_3 >> int(1)) & 1U), int(cornerIt_3 >> int(2)));
        float3 share_5 = lerp(1.0f - _S366, _S366, float3(corner_3));
        int3 at_4 = _S365 + corner_3;
        float weight_2 = share_5.x * share_5.y * share_5.z;
        bool _S367;
        if((without_0 & (1U << cornerIt_3)) != 0U)
        {
            _S367 = true;
        }
        else
        {
            _S367 = weight_2 <= 0.0f;
        }
        bool _S368;
        if(_S367)
        {
            _S368 = true;
        }
        else
        {
            _S368 = !GiInside_0(at_4, size_5);
        }
        if(_S368)
        {
            cornerIt_3 = cornerIt_3 + 1U;
            continue;
        }
        float kept_6 = kept_5 + weight_2;
        int4 _S369 = int4(at_4.x + int(gi_12.volumeImageX_1), at_4.y, at_4.z + int(gi_12.volumeImage_1.w), int(0));
        volumeIt_0 = 0U;
        for(;;)
        {
            if(volumeIt_0 < 5U)
            {
            }
            else
            {
                break;
            }
            sum_0[volumeIt_0] = sum_0[volumeIt_0] + weight_2 * gSetGlobalTextures_gGiVolumes_0[volumeIt_0].Load(_S369);
            volumeIt_0 = volumeIt_0 + 1U;
        }
        kept_5 = kept_6;
        cornerIt_3 = cornerIt_3 + 1U;
    }
    float weight_3 = sum_0[int(4)].w;
    GiSample_0 result_1;
    bool _S370 = weight_3 > 1.00000001168609742e-07f;
    result_1.valid_1 = _S370;
    float scale_1;
    if(_S370)
    {
        scale_1 = 1.0f / weight_3;
    }
    else
    {
        scale_1 = 0.0f;
    }
    result_1.r_5 = sum_0[int(0)] * scale_1;
    result_1.g_1 = sum_0[int(1)] * scale_1;
    result_1.b_2 = sum_0[int(2)] * scale_1;
    result_1.z_0 = sum_0[int(3)] * scale_1;
    float3 _S371 = sum_0[int(4)].xyz * scale_1;
    if(result_1.valid_1)
    {
        kept_5 = weight_3 / kept_5;
    }
    else
    {
        kept_5 = 0.0f;
    }
    result_1.last_4 = float4(_S371, kept_5);
    result_1.inside_0 = true;
    result_1.held_0 = 1.0f;
    return result_1;
}

GiSample_0 GiSampleClip_0(GiClipView_0 gi_13, float3 position_15, float3 normal_17, float3 bias_0, bool sides_0, GiSeen_0 seen_3)
{
    float _S372 = gi_13.volumeOrigin_1.w;
    float3 _S373 = gi_13.volumeOrigin_1.xyz;
    float3 coordinate_7 = (position_15 + bias_0 * _S372 - _S373) / _S372;
    GiSample_0 result_2 = GiSampleClipAt_0(gi_13, coordinate_7);
    GiSample_0 result_3;
    if(sides_0)
    {
        int3 step_3;
        uint far_3 = GiSidesHidden_0(gi_13, coordinate_7, position_15, normal_17, seen_3, step_3);
        bool stepped_0 = any(step_3 != int(0));
        float3 coordinate_8 = coordinate_7 + float3(step_3);
        bool _S374;
        if((result_2.last_4.z) > 0.0f)
        {
            _S374 = true;
        }
        else
        {
            _S374 = stepped_0;
        }
        uint far_4;
        if(_S374)
        {
            far_4 = far_3 | (GiFarSides_0(gi_13, coordinate_8, normal_17, (position_15 - _S373) / _S372 + float3(step_3)));
        }
        else
        {
            far_4 = far_3;
        }
        if(far_4 != 0U)
        {
            _S374 = true;
        }
        else
        {
            _S374 = stepped_0;
        }
        if(_S374)
        {
            result_3 = GiSampleClipWithout_0(gi_13, coordinate_8, far_4);
        }
        else
        {
            result_3 = result_2;
        }
    }
    else
    {
        result_3 = result_2;
    }
    return result_3;
}

float GiYoung_0(float marks_0)
{
    return saturate((marks_0 - 65.0f) / 4031.0f);
}

GiSample_0 GiSampleAt_0(float3 position_16, float3 normal_18, float3 bias_1, GiSeen_0 seen_4)
{
    GiSample_0 none_0;
    float4 _S375 = (float4)0.0f;
    none_0.r_5 = _S375;
    none_0.g_1 = _S375;
    none_0.b_2 = _S375;
    none_0.z_0 = _S375;
    none_0.last_4 = _S375;
    none_0.valid_1 = false;
    none_0.inside_0 = false;
    none_0.held_0 = 0.0f;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return none_0;
    }
    uint _S376 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiSample_0 result_4 = none_0;
    bool _S377 = (((seen_4.masks_0[int(0)]) | (seen_4.masks_0[int(1)])) & 536870912U) != 0U;
    uint clipIt_3 = 0U;
    float remaining_0 = 1.0f;
    float unheld_0 = 1.0f;
    float covered_0 = 0.0f;
    for(;;)
    {
        bool _S378;
        if(clipIt_3 < _S376)
        {
            _S378 = remaining_0 > 0.0f;
        }
        else
        {
            _S378 = false;
        }
        if(_S378)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_14 = GiClipViewAt_0(clipIt_3);
        float weight_4 = GiClipWeight_0(clip_14, position_16);
        if(weight_4 <= 0.0f)
        {
            clipIt_3 = clipIt_3 + 1U;
            continue;
        }
        none_0.inside_0 = true;
        float unheld_1 = unheld_0 - unheld_0 * weight_4;
        bool _S379;
        if(_S377)
        {
            _S379 = covered_0 > 0.0f;
        }
        else
        {
            _S379 = false;
        }
        bool _S380;
        if(_S379)
        {
            _S380 = !GiSidesHas_0(seen_4, clip_14);
        }
        else
        {
            _S380 = false;
        }
        if(_S380)
        {
            unheld_0 = unheld_1;
            clipIt_3 = clipIt_3 + 1U;
            continue;
        }
        GiSample_0 sample_1 = GiSampleClip_0(clip_14, position_16, normal_18, bias_1, true, seen_4);
        if(!sample_1.valid_1)
        {
            remaining_0 = remaining_0 - remaining_0 * weight_4;
            unheld_0 = unheld_1;
            clipIt_3 = clipIt_3 + 1U;
            continue;
        }
        float share_6 = remaining_0 * weight_4 * (1.0f - GiYoung_0(sample_1.last_4.z));
        float remaining_1 = remaining_0 - share_6;
        result_4.r_5 = result_4.r_5 + share_6 * sample_1.r_5;
        result_4.g_1 = result_4.g_1 + share_6 * sample_1.g_1;
        result_4.b_2 = result_4.b_2 + share_6 * sample_1.b_2;
        result_4.z_0 = result_4.z_0 + share_6 * sample_1.z_0;
        result_4.last_4 = result_4.last_4 + share_6 * sample_1.last_4;
        float covered_1 = covered_0 + share_6;
        remaining_0 = remaining_1;
        unheld_0 = unheld_1;
        covered_0 = covered_1;
        clipIt_3 = clipIt_3 + 1U;
    }
    float _S381 = 1.0f - unheld_0;
    none_0.held_0 = _S381;
    if(covered_0 <= 0.0f)
    {
        return none_0;
    }
    float scale_2 = 1.0f / covered_0;
    result_4.r_5 = result_4.r_5 * scale_2;
    result_4.g_1 = result_4.g_1 * scale_2;
    result_4.b_2 = result_4.b_2 * scale_2;
    result_4.z_0 = result_4.z_0 * scale_2;
    result_4.last_4 = result_4.last_4 * scale_2;
    result_4.valid_1 = true;
    result_4.inside_0 = true;
    result_4.held_0 = _S381;
    return result_4;
}

float3 GiEvaluate_0(GiSample_0 sample_2, float3 direction_14)
{
    float3 w_0 = direction_14 * direction_14;
    float3 x_2;
    if((direction_14.x) >= 0.0f)
    {
        x_2 = float3(sample_2.r_5.x, sample_2.g_1.x, sample_2.b_2.x);
    }
    else
    {
        x_2 = float3(sample_2.r_5.y, sample_2.g_1.y, sample_2.b_2.y);
    }
    float3 y_1;
    if((direction_14.y) >= 0.0f)
    {
        y_1 = float3(sample_2.r_5.z, sample_2.g_1.z, sample_2.b_2.z);
    }
    else
    {
        y_1 = float3(sample_2.r_5.w, sample_2.g_1.w, sample_2.b_2.w);
    }
    float3 z_1;
    if((direction_14.z) >= 0.0f)
    {
        z_1 = float3(sample_2.z_0.x, sample_2.z_0.z, sample_2.last_4.x);
    }
    else
    {
        z_1 = float3(sample_2.z_0.y, sample_2.z_0.w, sample_2.last_4.y);
    }
    return max(w_0.x * x_2 + w_0.y * y_1 + w_0.z * z_1, (float3)0.0f);
}

float3 EnvironmentIrradiance_0(int _S382, float3 _S383)
{
    float3 _S384 = EnvironmentDirection_0(_S383);
    float _S385 = _S384.y;
    float _S386 = _S384.z;
    float _S387 = _S384.x;
    float _S388 = 1.0925480127334595f * _S387;
    float  _S389[int(9)] = { 0.28209498524665833f, 0.48860299587249756f * _S385, 0.48860299587249756f * _S386, 0.48860299587249756f * _S387, _S388 * _S385, 1.0925480127334595f * _S385 * _S386, 0.31539198756217957f * (3.0f * _S386 * _S386 - 1.0f), _S388 * _S386, 0.54627400636672974f * (_S387 * _S387 - _S385 * _S385) };
    bool _S390;
    if(!Skipped_0(2048U))
    {
        _S390 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S390 = false;
    }
    float3 _S391 = (float3)0.0f;
    uint i_0 = 0U;
    float3 result_5 = _S391;
    for(;;)
    {
        if(i_0 < 9U)
        {
        }
        else
        {
            break;
        }
        float3 coefficient_2 = gSetModelInstances_gEnvironment_0[_S382].irradiance_0[i_0].xyz;
        float3 coefficient_3;
        if(_S390)
        {
            coefficient_3 = coefficient_2 + gSetGlobalTextures_gTextures_0[123U].Load(int3(int(i_0), int(0), int(0))).xyz;
        }
        else
        {
            coefficient_3 = coefficient_2;
        }
        float3 result_6 = result_5 + coefficient_3 * _S389[i_0];
        i_0 = i_0 + 1U;
        result_5 = result_6;
    }
    return max(result_5, _S391) * gPushConstants_0.environmentIntensity_0;
}

float4 GiNearTrace_0(GiData_0 gi_14, float3 position_17, float3 normal_19, float3 direction_15, float bias_2, float voxel_15, bool gather_0, GiScreen_0 screen_4, out bool far_5, out float4 sample_3, out float3 sampleNormal_0)
{
    float reach_1;
    if(gather_0)
    {
        reach_1 = 60000.0f;
    }
    else
    {
        reach_1 = gi_14.nearReach_0 * voxel_15;
    }
    float3 origin_9 = position_17 + normal_19 * bias_2;
    BvhHit_0 hit_10 = GiTraceTriangles_0(gi_14, origin_9, direction_15, reach_1, false, true, false);
    bool gap_0;
    if(gather_0)
    {
        gap_0 = GiNearFarApart_0(gi_14);
    }
    else
    {
        gap_0 = false;
    }
    if(gap_0)
    {
        if(!BvhHitSomething_0(hit_10))
        {
            gap_0 = true;
        }
        else
        {
            gap_0 = (hit_10.t_0) >= (gi_14.nearReach_0 * voxel_15);
        }
    }
    else
    {
        gap_0 = false;
    }
    far_5 = gap_0;
    bool _S392 = BvhHitSomething_0(hit_10);
    float4 _S393;
    if(_S392)
    {
        _S393 = float4(origin_9 + direction_15 * hit_10.t_0, 1.0f);
    }
    else
    {
        _S393 = float4(direction_15, 0.0f);
    }
    sample_3 = _S393;
    float3 point_5;
    if(_S392)
    {
        if((dot(hit_10.normal_2, direction_15)) < 0.0f)
        {
            point_5 = hit_10.normal_2;
        }
        else
        {
            point_5 = - hit_10.normal_2;
        }
    }
    else
    {
        point_5 = (float3)0.0f;
    }
    sampleNormal_0 = point_5;
    if(_S392)
    {
        if(gather_0)
        {
            gap_0 = true;
        }
        else
        {
            gap_0 = (hit_10.t_0) >= (gi_14.nearContact_0 * voxel_15);
        }
        float clear_0;
        if(gap_0)
        {
            clear_0 = 1.0f;
        }
        else
        {
            clear_0 = 0.0f;
        }
        if(!hit_10.frontFace_0)
        {
            gap_0 = ((hit_10.flags_3) & 1U) == 0U;
        }
        else
        {
            gap_0 = false;
        }
        if(gap_0)
        {
            if(gather_0)
            {
                reach_1 = 0.0f;
            }
            else
            {
                reach_1 = clear_0;
            }
            return float4(0.0f, 0.0f, 0.0f, reach_1);
        }
        if((gi_14.nearShow_0) == 4U)
        {
            return float4(0.0f, 0.0f, 0.0f, clear_0);
        }
        float3 point_6 = origin_9 + direction_15 * hit_10.t_0;
        float _S394 = 1.5f * voxel_15;
        float _S395 = max(_S394 - dot(point_6 - position_17, normal_19), 0.0f);
        bool close_0;
        if(_S395 > 0.0f)
        {
            float3 along_1 = normal_19 - hit_10.normal_2 * dot(normal_19, hit_10.normal_2);
            float alongLength_0 = length(along_1);
            bool _S396 = alongLength_0 > 0.0010000000474974513f;
            float move_0;
            if(_S396)
            {
                move_0 = _S395 / alongLength_0;
            }
            else
            {
                move_0 = 3.0f * voxel_15 + 1.0f;
            }
            float _S397 = 3.0f * voxel_15;
            if(move_0 > _S397)
            {
                if((dot(hit_10.normal_2, normal_19)) < 0.0f)
                {
                    if(!gather_0)
                    {
                        return float4(0.0f, 0.0f, 0.0f, clear_0);
                    }
                    gap_0 = true;
                }
                else
                {
                    gap_0 = false;
                }
                move_0 = _S397;
            }
            else
            {
                gap_0 = false;
            }
            if(_S396)
            {
                close_0 = !gap_0;
            }
            else
            {
                close_0 = false;
            }
            if(close_0)
            {
                point_5 = point_6 + along_1 * (move_0 / alongLength_0);
            }
            else
            {
                point_5 = point_6;
            }
        }
        else
        {
            gap_0 = false;
            point_5 = point_6;
        }
        uint seed_0 = ((asuint(direction_15.x) * 2654435761U) ^ (asuint(direction_15.y) * 2246822507U)) ^ (asuint(direction_15.z) * 3266489909U);
        uint seed_1 = (seed_0 ^ (seed_0 >> int(15))) * 739982445U;
        uint seed_2 = seed_1 ^ (seed_1 >> int(12));
        float3 emission_5;
        if(gather_0)
        {
            close_0 = (hit_10.t_0) < _S394;
        }
        else
        {
            close_0 = false;
        }
        float _S398 = float(seed_2 & 16777215U);
        float _S399 = _S398 / 1.6777216e+07f;
        bool _S400;
        if(gap_0)
        {
            _S400 = true;
        }
        else
        {
            _S400 = close_0;
        }
        float3 lit_2 = GiHitLitAt_1(gi_14, point_5, point_6, hit_10, origin_9, _S399, emission_5, false, true, !_S400);
        if(gap_0)
        {
            gap_0 = true;
        }
        else
        {
            gap_0 = close_0;
        }
        if(gap_0)
        {
            gap_0 = GiHitKnown_0(lit_2);
        }
        else
        {
            gap_0 = false;
        }
        if(gap_0)
        {
            gap_0 = gather_0;
        }
        else
        {
            gap_0 = false;
        }
        float3 lit_3;
        if(gap_0)
        {
            float3 _S401 = GiHitAlbedo_0(hit_10);
            float3 fromScreen_0;
            bool shown_1;
            bool _S402 = GiScreenHit_0(screen_4, hit_10, point_6, _S401, emission_5, fromScreen_0, shown_1);
            if(_S402)
            {
                if(shown_1)
                {
                    point_5 = fromScreen_0 + emission_5;
                }
                else
                {
                    point_5 = lit_2 + fromScreen_0;
                }
                lit_3 = point_5;
            }
            else
            {
                lit_3 = lit_2;
            }
        }
        else
        {
            lit_3 = lit_2;
        }
        bool _S403 = !GiHitKnown_0(lit_3);
        if(_S403)
        {
            gap_0 = gather_0;
        }
        else
        {
            gap_0 = false;
        }
        if(gap_0)
        {
            float3 albedo_4 = GiHitAlbedo_0(hit_10);
            float3 _S404 = GiHitEmission_0(hit_10);
            float3 fromScreen_1;
            bool shown_2;
            bool bounced_0 = GiScreenHit_0(screen_4, hit_10, point_6, albedo_4, _S404, fromScreen_1, shown_2);
            if(shown_2)
            {
                return float4(fromScreen_1, 1.0f);
            }
            float3 irradiance_1 = GiHitIrradiance_0(gi_14, point_6, hit_10.normal_2, _S398 / 1.6777216e+07f, max(dot(origin_9 - point_6, hit_10.normal_2), 0.0f));
            float3 _S405 = albedo_4 * irradiance_1 / 3.1415927410125732f;
            if(bounced_0)
            {
                point_5 = fromScreen_1;
            }
            else
            {
                point_5 = (float3)0.0f;
            }
            return float4(_S405 + point_5, 1.0f);
        }
        if(_S403)
        {
            if(gather_0)
            {
                _S393 = float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            else
            {
                _S393 = float4(0.0f, 0.0f, 0.0f, -1.0f);
            }
            return _S393;
        }
        return float4(max(lit_3 - emission_5, (float3)0.0f), clear_0);
    }
    if((gi_14.nearShow_0) == 3U)
    {
        return float4(0.0f, 0.0f, 0.0f, 1.0f);
    }
    if(hit_10.capped_0)
    {
        return float4(0.0f, 0.0f, 0.0f, 0.0f);
    }
    if(gather_0)
    {
        return float4(EnvironmentRadianceSeenFrom_0(int(0), direction_15, origin_9.y), 1.0f);
    }
    GiSample_0 end_0 = GiSampleAt_0(origin_9 + direction_15 * reach_1, direction_15, (float3)0.0f, GiSeenNone_0());
    if(end_0.valid_1)
    {
        return float4(GiEvaluate_0(end_0, direction_15), 1.0f);
    }
    if(end_0.inside_0)
    {
        return float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    return float4(EnvironmentIrradiance_0(int(0), direction_15), 1.0f);
}

bool BvhOpaque_Accept_0(uint flags_5, uint firstIndex_2, float2 barycentrics_2)
{
    return true;
}

BvhHit_0 BvhTraceInstances_2(float3 origin_10, float3 direction_16, float tmax_5, bool anyHit_4, uint mask_3, out uint instance_4)
{
    instance_4 = 4294967295U;
    RayDesc ray_1;
    ray_1.Origin = origin_10;
    ray_1.TMin = 0.0f;
    ray_1.Direction = direction_16;
    ray_1.TMax = tmax_5;
    RayQuery<512U > query_1;
    uint _S406 = gPushConstants_0.frameIndex_0;
    uint _S407;
    if(anyHit_4)
    {
        _S407 = 4U;
    }
    else
    {
        _S407 = 0U;
    }
    query_1.TraceRayInline(gSetModelInstances_gBvhScene_0[_S406], _S407, mask_3, ray_1);
    for(;;)
    {
        bool _S408 = query_1.Proceed();
        if(_S408)
        {
        }
        else
        {
            break;
        }
        uint _S409 = query_1.CandidateInstanceID();
        uint _S410 = query_1.CandidateGeometryIndex();
        uint4 geometry_4 = BvhRayQueryGeometry_0(_S409, _S410);
        uint _S411 = geometry_4.x;
        uint _S412 = geometry_4.y;
        uint _S413 = query_1.CandidatePrimitiveIndex();
        uint _S414 = _S412 + _S413 * 3U;
        float2 _S415 = query_1.CandidateTriangleBarycentrics();
        if(BvhOpaque_Accept_0(_S411, _S414, _S415))
        {
            query_1.CommitNonOpaqueTriangleHit();
        }
    }
    uint _S416 = query_1.CommittedStatus();
    if(_S416 != 1U)
    {
        return BvhNothing_0(tmax_5);
    }
    uint _S417 = query_1.CommittedInstanceIndex();
    instance_4 = _S417;
    uint _S418 = query_1.CommittedInstanceID();
    uint _S419 = query_1.CommittedGeometryIndex();
    uint4 geometry_5 = BvhRayQueryGeometry_0(_S418, _S419);
    uint primitive_3 = query_1.CommittedPrimitiveIndex();
    uint _S420 = query_1.CommittedInstanceIndex();
    float3  corners_2[int(3)];
    BvhRayQueryCorners_0(_S420, geometry_5, primitive_3, corners_2);
    BvhHit_0 hit_11 = BvhNothing_0(tmax_5);
    float _S421 = query_1.CommittedRayT();
    hit_11.t_0 = _S421;
    float2 _S422 = query_1.CommittedTriangleBarycentrics();
    hit_11.barycentrics_0 = _S422;
    hit_11.primitive_0 = primitive_3;
    hit_11.flags_3 = geometry_5.x;
    hit_11.firstIndex_0 = geometry_5.y + primitive_3 * 3U;
    bool _S423 = BvhRayQueryMoving_0(_S417);
    hit_11.moves_0 = _S423;
    if(!_S423)
    {
        hit_11.modelInstance_0 = geometry_5.z;
    }
    hit_11.normalInstance_0 = geometry_5.w;
    float3 normal_20 = normalize(cross(corners_2[int(1)] - corners_2[int(0)], corners_2[int(2)] - corners_2[int(0)]));
    bool _S424 = (dot(normal_20, direction_16)) < 0.0f;
    hit_11.frontFace_0 = _S424;
    float3 _S425;
    if(_S424)
    {
        _S425 = normal_20;
    }
    else
    {
        _S425 = - normal_20;
    }
    hit_11.normal_2 = _S425;
    return hit_11;
}

struct GiRayHit_0
{
    float4 radiance_8;
    float distance_6;
    bool backface_2;
    bool unknown_0;
};

bool GiTraceBvh_0(GiData_0 walk_2, float3 origin_11, float3 direction_17, float far_6, float emissionReach_1, out GiRayHit_0 result_7, bool count_3, float lit_4)
{
    result_7.radiance_8 = float4(0.0f, 0.0f, 0.0f, 1.0f);
    result_7.distance_6 = far_6;
    result_7.backface_2 = false;
    result_7.unknown_0 = false;
    if(!GiTracesBvh_0(walk_2))
    {
        return false;
    }
    BvhHit_0 hit_12 = GiTraceTriangles_0(walk_2, origin_11, direction_17, far_6, false, true, count_3);
    if(!BvhHitSomething_0(hit_12))
    {
        return true;
    }
    result_7.distance_6 = hit_12.t_0;
    float3 hitAt_0 = origin_11 + direction_17 * hit_12.t_0;
    float3 emission_6;
    float3 radiance_9 = GiHitLitAt_0(walk_2, hitAt_0, hitAt_0, hit_12, origin_11, max(lit_4, 0.0f), emission_6, true, lit_4 >= 0.0f, true);
    result_7.unknown_0 = !GiHitKnown_0(radiance_9);
    float3 _S426 = (float3)0.0f;
    float3 _S427 = max(radiance_9, _S426);
    float3 radiance_10;
    if((hit_12.t_0) < emissionReach_1)
    {
        radiance_10 = max(_S427 - emission_6 * (1.0f - hit_12.t_0 * hit_12.t_0 / (emissionReach_1 * emissionReach_1)), _S426);
    }
    else
    {
        radiance_10 = _S427;
    }
    result_7.radiance_8 = float4(radiance_10, 0.0f);
    bool _S428;
    if(!hit_12.frontFace_0)
    {
        _S428 = ((hit_12.flags_3) & 1U) == 0U;
    }
    else
    {
        _S428 = false;
    }
    result_7.backface_2 = _S428;
    return true;
}

float4 GiNearTrace_1(GiData_0 gi_15, float3 position_18, float3 normal_21, float3 direction_18, float bias_3, float voxel_16, bool gather_1, GiScreen_0 screen_5)
{
    bool far_7;
    float4 sample_4;
    float3 sampleNormal_1;
    float4 _S429 = GiNearTrace_0(gi_15, position_18, normal_21, direction_18, bias_3, voxel_16, gather_1, screen_5, far_7, sample_4, sampleNormal_1);
    return _S429;
}

BvhHit_0 BvhTraceInstances_3(float3 origin_12, float3 direction_19, float tmax_6, bool anyHit_5, uint mask_4)
{
    uint instance_5;
    BvhHit_0 _S430 = BvhTraceInstances_2(origin_12, direction_19, tmax_6, anyHit_5, mask_4, instance_5);
    return _S430;
}

static const float  kSheenAlbedo_0[int(144)] = { 1.0f, 0.62300002574920654f, 0.14679999649524689f, 0.024100000038743019f, 0.0024000001139938831f, 9.9999997473787516e-05f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.81999999284744263f, 0.28769999742507935f, 0.080399997532367706f, 0.016499999910593033f, 0.0024000001139938831f, 0.00019999999494757503f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0.64230000972747803f, 0.35490000247955322f, 0.17880000174045563f, 0.083300001919269562f, 0.035500001162290573f, 0.013500000350177288f, 0.00419999985024333f, 0.0010000000474974513f, 9.9999997473787516e-05f, 0.0f, 1.0f, 0.97850000858306885f, 0.67750000953674316f, 0.45080000162124634f, 0.28819999098777771f, 0.17900000512599945f, 0.10700000077486038f, 0.060699999332427979f, 0.031700000166893005f, 0.014399999752640724f, 0.0049000000581145287f, 0.000699999975040555f, 0.98009997606277466f, 0.83160001039505005f, 0.61779999732971191f, 0.44940000772476196f, 0.32179999351501465f, 0.22740000486373901f, 0.15729999542236328f, 0.10610000044107437f, 0.068199999630451202f, 0.040399998426437378f, 0.020500000566244125f, 0.0070000002160668373f, 0.78039997816085815f, 0.69279998540878296f, 0.53609997034072876f, 0.41150000691413879f, 0.31529998779296875f, 0.24009999632835388f, 0.18039999902248383f, 0.1339000016450882f, 0.0966000035405159f, 0.066100001335144043f, 0.041200000792741776f, 0.0210999995470047f, 0.62959998846054077f, 0.57330000400543213f, 0.45500001311302185f, 0.36250001192092896f, 0.2906000018119812f, 0.23240000009536743f, 0.18440000712871552f, 0.14560000598430634f, 0.11309999972581863f, 0.085000000894069672f, 0.060100000351667404f, 0.038100000470876694f, 0.51569998264312744f, 0.4747999906539917f, 0.38330000638961792f, 0.31400001049041748f, 0.25979998707771301f, 0.21500000357627869f, 0.17720000445842743f, 0.14630000293254852f, 0.11990000307559967f, 0.096100002527236938f, 0.074100002646446228f, 0.053399998694658279f, 0.4309999942779541f, 0.39710000157356262f, 0.32440000772476196f, 0.27140000462532043f, 0.22980000078678131f, 0.19490000605583191f, 0.16519999504089355f, 0.14100000262260437f, 0.12020000070333481f, 0.10119999945163727f, 0.083099998533725739f, 0.065200001001358032f, 0.37040001153945923f, 0.33959999680519104f, 0.28009998798370361f, 0.23790000379085541f, 0.20489999651908875f, 0.17710000276565552f, 0.15320000052452087f, 0.13410000503063202f, 0.11779999732971191f, 0.10300000011920929f, 0.088600002229213715f, 0.074100002646446228f, 0.33059999346733093f, 0.30189999938011169f, 0.25099998712539673f, 0.21559999883174896f, 0.18799999356269836f, 0.1648000031709671f, 0.14480000734329224f, 0.12909999489784241f, 0.1160999983549118f, 0.10440000146627426f, 0.093099996447563171f, 0.081699997186660767f, 0.31040000915527344f, 0.2840999960899353f, 0.23810000717639923f, 0.20640000700950623f, 0.18170000612735748f, 0.16089999675750732f, 0.14309999346733093f, 0.12939999997615814f, 0.11829999834299088f, 0.10859999805688858f, 0.099399998784065247f, 0.090199999511241913f };
static uint2 gFragmentPixel_0;

static bool gFragmentShadowMask_0;

static bool gFragmentGiNear_0;

static bool gFragmentGiSides_0 = false;

static bool gFragmentEmitters_0;

float4 FirstTexCoordDerivatives_0(float2 uv_2)
{
    return float4(ddx(uv_2), ddy(uv_2));
}

float GroundChecker_0(float2 uv_3, float contrast_0)
{
    float4 d_5 = FirstTexCoordDerivatives_0(uv_3) * gPushConstants_0.metersPerUnit_0;
    float2 _S431 = uv_3 * gPushConstants_0.metersPerUnit_0;
    float2 width_2 = max(abs(d_5.xy), abs(d_5.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) + 9.9999997473787516e-05f;
    float2 _S432 = 0.5f * width_2;
    float2 wave_0 = 2.0f * (abs(frac((_S431 - _S432) * 0.5f) - 0.5f) - abs(frac((_S431 + _S432) * 0.5f) - 0.5f)) / width_2;
    return 1.0f + contrast_0 * wave_0.x * wave_0.y;
}

float4 SampleView_0(TextureView_0 view_16, float2 uv_4)
{
    return gSetGlobalTextures_gTextures_0[view_16.textureId_0].SampleBias(gSetGlobalSamplers_gSamplers_0[view_16.samplerId_0], uv_4, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0);
}

float4 SampleView_1(uint viewId_1, float4 texCoord01_4)
{
    TextureView_0 view_17 = gSetMaterial_gTextureViews_0.Load(viewId_1);
    return SampleView_0(view_17, ViewTexCoord_0(view_17, texCoord01_4));
}

void CutOutFragment_0()
{
    discard;
    return;
}

float3x3 TangentFrame_0(float3 normal_22, float3 alongU_0, float handedness_0, TextureView_0 view_18)
{
    float3 alongV_0 = - cross(normal_22, alongU_0) * float(sign(handedness_0));
    float _S433 = view_18.uTransform_0.x;
    float _S434 = view_18.vTransform_0.y;
    float _S435 = view_18.uTransform_0.y;
    float _S436 = view_18.vTransform_0.x;
    float det_0 = _S433 * _S434 - _S435 * _S436;
    float3 _S437;
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_1 = float(sign(det_0));
        float3 v_4 = normalize((alongV_0 * _S433 - alongU_0 * _S435) * s_1);
        _S437 = normalize((alongU_0 * _S434 - alongV_0 * _S436) * s_1);
        alongV_1 = v_4;
    }
    else
    {
        _S437 = alongU_0;
        alongV_1 = alongV_0;
    }
    return float3x3(_S437, alongV_1, normal_22);
}

struct SurfaceDerivatives_0
{
    float3 dp1_0;
    float3 dp2_0;
    float2 duv1_0;
    float2 duv2_0;
};

SurfaceDerivatives_0 SurfaceDerivativesAt_0(float3 position_19, TextureView_0 view_19, float4 texCoord01_5)
{
    float2 uv_5 = ViewTexCoord_0(view_19, texCoord01_5);
    SurfaceDerivatives_0 result_8;
    result_8.dp1_0 = ddx(position_19);
    result_8.dp2_0 = ddy(position_19);
    result_8.duv1_0 = ddx(uv_5);
    result_8.duv2_0 = ddy(uv_5);
    return result_8;
}

float3x3 CotangentFrame_0(float3 normal_23, float3 position_20, TextureView_0 view_20, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_6 = SurfaceDerivativesAt_0(position_20, view_20, texCoord01_6);
    float3 dp2perp_0 = cross(d_6.dp2_0, normal_23);
    float3 dp1perp_0 = cross(normal_23, d_6.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_6.duv1_0.x + dp1perp_0 * d_6.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_6.duv1_0.y + dp1perp_0 * d_6.duv2_0.y;
    float handedness_1;
    if((dot(cross(d_6.dp1_0, d_6.dp2_0), normal_23)) < 0.0f)
    {
        handedness_1 = -1.0f;
    }
    else
    {
        handedness_1 = 1.0f;
    }
    float invmax_0 = handedness_1 * rsqrt(max(max(dot(tangent_1, tangent_1), dot(bitangent_0, bitangent_0)), 9.99999968265522539e-21f));
    return float3x3(tangent_1 * invmax_0, bitangent_0 * invmax_0, normal_23);
}

float3 NormalFromMap_0(uint viewId_2, float scale_3, float3 normal_24, float4 tangent_2, float3 position_21, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);
    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {
        xy_0[int(1)] = - xy_0.y;
    }
    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_3, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S438 = tangent_2.xyz;
    float3 alongU_1 = _S438 - normal_24 * dot(normal_24, _S438);
    float _S439 = tangent_2.w;
    bool _S440;
    if((abs(_S439)) > 0.5f)
    {
        _S440 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S438, _S438));
    }
    else
    {
        _S440 = false;
    }
    if(_S440)
    {
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_24, normalize(alongU_1), _S439, normalView_1)));
    }
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_24, position_21, normalView_1, texCoord01_7)));
}

uint DebugView_0()
{
    uint _S441;
    if(Skipped_0(8U))
    {
        _S441 = 0U;
    }
    else
    {
        _S441 = gPushConstants_0.debugView_0;
    }
    return _S441;
}

float3 DebugIndexColor_0(uint index_8)
{
    uint hash_3 = index_8 * 747796405U + 2891336453U;
    uint hash_4 = ((hash_3 >> ((hash_3 >> 28U) + 4U)) ^ hash_3) * 277803737U;
    uint hash_5 = (hash_4 >> 22U) ^ hash_4;
    float3 color_9 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_5 & 255U), float((hash_5 >> 8U) & 255U), float((hash_5 >> 16U) & 255U)) / 255.0f);
    return color_9 * color_9;
}

bool DebugSurfaceValue_0(uint debugView_1, float3 baseColor_0, float3 normal_25, float3 geometryNormal_0, float roughness_7, float metallic_3, float occlusion_0, uint materialId_0, float2 texCoord_0, out float3 value_0)
{
    value_0 = (float3)0.0f;
    switch(debugView_1)
    {
    case 1U:
        {
            value_0 = baseColor_0;
            return true;
        }
    case 2U:
        {
            value_0 = pow(normal_25 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 3U:
        {
            value_0 = pow(geometryNormal_0 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 4U:
        {
            value_0 = (float3)pow(saturate(roughness_7), 2.2000000476837158f);
            return true;
        }
    case 5U:
        {
            value_0 = (float3)pow(saturate(metallic_3), 2.2000000476837158f);
            return true;
        }
    case 6U:
        {
            value_0 = (float3)pow(saturate(occlusion_0), 2.2000000476837158f);
            return true;
        }
    case 7U:
        {
            value_0 = DebugIndexColor_0(materialId_0);
            return true;
        }
    case 8U:
        {
            value_0 = pow(float3(frac(texCoord_0), 0.0f), (float3)2.2000000476837158f);
            return true;
        }
    default:
        {
            return false;
        }
    }
}

static bool gShadingTransmissive_0 = false;

float3x3 SurfaceFrame_0(float3 normal_26, float4 tangent_3, float3 position_22, float4 texCoord01_8, TextureView_0 view_21, float faceSign_1)
{
    float3 _S442 = tangent_3.xyz;
    float3 alongU_2 = _S442 - normal_26 * dot(normal_26, _S442);
    float _S443 = tangent_3.w;
    bool _S444;
    if((abs(_S443)) > 0.5f)
    {
        _S444 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S442, _S442));
    }
    else
    {
        _S444 = false;
    }
    if(_S444)
    {
        float3x3 frame_2 = TangentFrame_0(normal_26, normalize(alongU_2), _S443, view_21);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_26);
    }
    return CotangentFrame_0(faceSign_1 * normal_26, position_22, view_21, texCoord01_8);
}

float IorToFresnel0_0(float transmittedIor_0, float incidentIor_0)
{
    float r_6 = (transmittedIor_0 - incidentIor_0) / (transmittedIor_0 + incidentIor_0);
    return r_6 * r_6;
}

float3 Fresnel0ToIor_0(float3 fresnel0_0)
{
    float3 root_1 = sqrt(fresnel0_0);
    return (1.0f + root_1) / (1.0f - root_1);
}

float3 IorToFresnel0_1(float3 transmittedIor_1, float incidentIor_1)
{
    float3 r_7 = (transmittedIor_1 - incidentIor_1) / (transmittedIor_1 + incidentIor_1);
    return r_7 * r_7;
}

float3 IridescenceSensitivity_0(float opd_0, float3 shift_0)
{
    float phase_0 = 6.2831854820251465f * opd_0 * 9.99999971718068537e-10f;
    float3 var_0 = float3(4.327799808e+09f, 9.304599552e+09f, 6.612100096e+09f);
    float3 xyz_0 = float3(5.48560003844900113e-13f, 4.42010008238832852e-13f, 5.24810013155518895e-13f) * sqrt(6.2831854820251465f * var_0) * cos(float3(1.681e+06f, 1.7953e+06f, 2.2084e+06f) * phase_0 + shift_0) * exp(- (phase_0 * phase_0) * var_0);
    xyz_0[int(0)] = xyz_0[int(0)] + 9.74699989231449238e-14f * sqrt(2.845152256e+10f) * cos(2.2399e+06f * phase_0 + shift_0.x) * exp(-4.528200192e+09f * phase_0 * phase_0);
    float3 _S445 = xyz_0 / 1.06850002623559703e-07f;
    xyz_0 = _S445;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S445), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S445), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S445));
}

float3 IridescenceFresnel_0(float outsideIor_0, float filmIor_0, float cosine_1, float thickness_0, float3 baseF0_0)
{
    float ior_0 = lerp(outsideIor_0, filmIor_0, smoothstep(0.0f, 0.029999999329447746f, thickness_0));
    float cosTheta2Sq_0 = 1.0f - outsideIor_0 / ior_0 * (outsideIor_0 / ior_0) * (1.0f - cosine_1 * cosine_1);
    if(cosTheta2Sq_0 < 0.0f)
    {
        return (float3)1.0f;
    }
    float cosTheta2_0 = sqrt(cosTheta2Sq_0);
    float r0_0 = IorToFresnel0_0(ior_0, outsideIor_0);
    float r12_0 = r0_0 + (1.0f - r0_0) * pow(saturate(1.0f - cosine_1), 5.0f);
    float t121_0 = 1.0f - r12_0;
    float phi12_0;
    if(ior_0 < outsideIor_0)
    {
        phi12_0 = 3.1415927410125732f;
    }
    else
    {
        phi12_0 = 0.0f;
    }
    float3 _S446 = (float3)0.0f;
    float3 _S447 = (float3)0.99989998340606689f;
    float3 baseIor_0 = Fresnel0ToIor_0(clamp(baseF0_0, _S446, _S447));
    float3 r1_0 = IorToFresnel0_1(baseIor_0, ior_0);
    float3 r23_0 = r1_0 + (1.0f - r1_0) * pow(saturate(1.0f - cosTheta2_0), 5.0f);
    float _S448 = 2.0f * ior_0 * thickness_0 * cosTheta2_0;
    float3 _S449 = 3.1415927410125732f - phi12_0 + select(baseIor_0 < ior_0, (float3)3.1415927410125732f, _S446);
    float3 r123_0 = clamp(r12_0 * r23_0, (float3)9.9999997473787516e-06f, _S447);
    float3 _S450 = sqrt(r123_0);
    float3 rs_0 = t121_0 * t121_0 * r23_0 / (1.0f - r123_0);
    float3 _S451 = r12_0 + rs_0;
    float3 _S452 = rs_0 - t121_0;
    uint m_0 = 1U;
    float3 cm_0 = _S452;
    float3 result_9 = _S451;
    for(;;)
    {
        if(m_0 <= 2U)
        {
        }
        else
        {
            break;
        }
        float3 cm_1 = cm_0 * _S450;
        float _S453 = float(m_0);
        float3 result_10 = result_9 + cm_1 * 2.0f * IridescenceSensitivity_0(_S453 * _S448, _S453 * _S449);
        m_0 = m_0 + 1U;
        cm_0 = cm_1;
        result_9 = result_10;
    }
    return max(result_9, _S446);
}

float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{
    float3 _S454;
    if(attenuationDistance_0 > 0.0f)
    {
        _S454 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));
    }
    else
    {
        _S454 = (float3)1.0f;
    }
    return _S454;
}

float3 ScatterPosition_0(uint _S455, uint _S456, float2 _S457, float _S458)
{
    float4 position_23 = mul(gSetView_gViewData_0[_S455][_S456].inverseViewProjection_0, float4((_S457 + 0.5f - gSetView_gViewData_0[_S455][_S456].viewport_0.xy) / gSetView_gViewData_0[_S455][_S456].viewport_0.zw * 2.0f - 1.0f, _S458, 1.0f));
    return position_23.xyz / position_23.w;
}

float ScatterThickness_0(float2 pixel_5, uint viewId_3, float3 position_24)
{
    float depth_3 = gSetGlobalTextures_gTextures_0[8U].Load(int3(int2(pixel_5), int(0))).x;
    if(depth_3 <= 0.0f)
    {
        return -1.0f;
    }
    return distance(position_24, ScatterPosition_0(gPushConstants_0.frameIndex_0, viewId_3, floor(pixel_5), depth_3));
}

float SheenAlbedo_0(float cosine_2, float roughness_8)
{
    float2 at_5 = saturate(float2(cosine_2, roughness_8)) * 11.0f;
    uint2 _S459 = min(uint2(at_5), uint2(10U, 10U));
    float2 t_3 = at_5 - float2(_S459);
    uint _S460 = _S459.y;
    uint _S461 = _S459.x;
    uint _S462 = _S460 * 12U + _S461;
    float _S463 = t_3.x;
    uint _S464 = (_S460 + 1U) * 12U + _S461;
    return lerp(lerp(kSheenAlbedo_0[_S462], kSheenAlbedo_0[_S462 + 1U], _S463), lerp(kSheenAlbedo_0[_S464], kSheenAlbedo_0[_S464 + 1U], _S463), t_3.y);
}

bool ClusterLights_0(float3 position_25, out uint first_6, out uint count_4)
{
    uint frameIndex_3 = gPushConstants_0.frameIndex_0;
    uint viewId_4 = gShadingViewId_0;
    ClusterView_0 cluster_0 = gSetModelInstances_gClusterViews_0[gPushConstants_0.frameIndex_0].Load(gShadingViewId_0);
    first_6 = 0U;
    count_4 = gPushConstants_0.lightCount_0;
    if((cluster_0.enabled_0) == 0U)
    {
        return false;
    }
    float4 clip_15 = mul(gSetView_gViewData_0[frameIndex_3][viewId_4].viewProjection_0, float4(position_25, 1.0f));
    float2 tiles_0 = float2(16.0f, 9.0f);
    uint2 _S465 = uint2(clamp(floor((clip_15.xy / clip_15.w * 0.5f + 0.5f) * tiles_0), (float2)0.0f, tiles_0 - 1.0f));
    uint2 range_1 = gSetModelInstances_gClusters_0[frameIndex_3].Load(viewId_4 * 3456U + (uint(clamp(floor(log2(1.0f + max(dot(cluster_0.depthPlane_0.xyz, position_25) + cluster_0.depthPlane_0.w, 0.0f) * cluster_0.depthInverseUnit_0) * cluster_0.depthScale_0), 0.0f, 23.0f)) * 9U + _S465.y) * 16U + _S465.x);
    first_6 = range_1.x;
    count_4 = range_1.y;
    return true;
}

float LightFalloff_0(LightData_0 light_8, float3 position_26, out float3 toLight_5)
{
    float attenuation_2;
    if((light_8.type_0) == 0U)
    {
        toLight_5 = - light_8.direction_0.xyz;
        attenuation_2 = 1.0f;
    }
    else
    {
        float3 offset_3 = light_8.positionRange_0.xyz - position_26;
        float _S466 = max(dot(offset_3, offset_3), 9.99999993922529029e-09f);
        toLight_5 = offset_3 * rsqrt(_S466);
        float attenuation_3 = 1.0f / max(_S466 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S467 = light_8.positionRange_0.w;
        if(_S467 > 0.0f)
        {
            float ratio_1 = sqrt(_S466) / _S467;
            float window_1 = saturate(1.0f - ratio_1 * ratio_1 * ratio_1 * ratio_1);
            attenuation_2 = attenuation_3 * (window_1 * window_1);
        }
        else
        {
            attenuation_2 = attenuation_3;
        }
        if((light_8.type_0) == 2U)
        {
            float cone_1 = saturate(dot(light_8.direction_0.xyz, - toLight_5) * light_8.spotScale_0 + light_8.spotOffset_0);
            attenuation_2 = attenuation_2 * (cone_1 * cone_1);
        }
    }
    if(attenuation_2 > 0.0f)
    {
        attenuation_2 = attenuation_2 * LightFog_0(light_8, position_26, toLight_5) * LightClouds_0(light_8, position_26, toLight_5);
    }
    else
    {
        attenuation_2 = 0.0f;
    }
    return attenuation_2;
}

int TracedShadowSlot_0(uint lightIndex_0)
{
    ShadowTraceData_0 _S468 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
    int _S469;
    if((_S468.lights_0.x) == lightIndex_0)
    {
        _S469 = int(0);
    }
    else
    {
        if((_S468.lights_0.y) == lightIndex_0)
        {
            _S469 = int(1);
        }
        else
        {
            if((_S468.lights_0.z) == lightIndex_0)
            {
                _S469 = int(2);
            }
            else
            {
                if((_S468.lights_0.w) == lightIndex_0)
                {
                    _S469 = int(3);
                }
                else
                {
                    _S469 = int(-1);
                }
            }
        }
    }
    return _S469;
}

struct ShadowMapPlace_0
{
    ShadowData_0 view_22;
    float2 uv_6;
    float depth_4;
};

uint PlaceInShadowMap_0(uint lightIndex_1, LightData_0 light_9, float3 position_27, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_1)
{
    float4x4 _S470 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S471 = (float4)0.0f;
    ShadowData_0 _S472 = { _S470, _S470, _S471, _S471, (uint4)0U };
    float2 _S473 = (float2)0.0f;
    place_1.view_22 = _S472;
    place_1.uv_6 = _S473;
    place_1.depth_4 = 0.0f;
    uint frameIndex_4 = gPushConstants_0.frameIndex_0;
    uint first_7 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_1);
    if(first_7 == 4294967295U)
    {
        return 1U;
    }
    bool _S474;
    uint viewIndex_0;
    if((light_9.type_0) == 1U)
    {
        float3 d_7 = position_27 - light_9.positionRange_0.xyz;
        float3 a_2 = abs(d_7);
        float _S475 = a_2.x;
        float _S476 = a_2.y;
        if(_S475 >= _S476)
        {
            _S474 = _S475 >= (a_2.z);
        }
        else
        {
            _S474 = false;
        }
        if(_S474)
        {
            if((d_7.x) >= 0.0f)
            {
                viewIndex_0 = 0U;
            }
            else
            {
                viewIndex_0 = 1U;
            }
        }
        else
        {
            if(_S476 >= (a_2.z))
            {
                if((d_7.y) >= 0.0f)
                {
                    viewIndex_0 = 2U;
                }
                else
                {
                    viewIndex_0 = 3U;
                }
            }
            else
            {
                if((d_7.z) >= 0.0f)
                {
                    viewIndex_0 = 4U;
                }
                else
                {
                    viewIndex_0 = 5U;
                }
            }
        }
        viewIndex_0 = first_7 + viewIndex_0;
    }
    else
    {
        viewIndex_0 = first_7;
    }
    float2 atlasSize_0;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_0[int(0)], atlasSize_0[int(1)]);
    float2 _S477 = 1.0f / atlasSize_0;
    uint _S478;
    if((light_9.type_0) == 0U)
    {
        _S478 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    }
    else
    {
        _S478 = 1U;
    }
    uint cascade_0 = 0U;
    for(;;)
    {
        if(cascade_0 < _S478)
        {
        }
        else
        {
            break;
        }
        ShadowData_0 shadow_2 = gSetModelInstances_gShadowViews_0[frameIndex_4].Load(viewIndex_0 + cascade_0);
        float texelSize_0 = shadow_2.params_0.x;
        float texelSize_1;
        if((shadow_2.params_0.y) > 0.0f)
        {
            texelSize_1 = texelSize_0 * length(position_27 - light_9.positionRange_0.xyz);
        }
        else
        {
            texelSize_1 = texelSize_0;
        }
        float nDotL_1 = dot(geometryNormal_1, toLight_6);
        float3 offsetNormal_0;
        if(nDotL_1 >= 0.0f)
        {
            offsetNormal_0 = geometryNormal_1;
        }
        else
        {
            offsetNormal_0 = - geometryNormal_1;
        }
        float _S479 = min(abs(nDotL_1), 1.0f);
        float4 clip_16 = mul(shadow_2.viewProjection_1, float4(position_27 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S479 * _S479))), 1.0f));
        float _S480 = clip_16.w;
        if(_S480 <= 0.0f)
        {
            cascade_0 = cascade_0 + 1U;
            continue;
        }
        float3 ndc_1 = clip_16.xyz / _S480;
        float2 local_0 = ndc_1.xy * 0.5f + 0.5f;
        float2 _S481 = shadow_2.atlasRect_0.zw;
        float2 margin_0 = 2.5f * _S477 / _S481;
        if(any(local_0 < margin_0))
        {
            _S474 = true;
        }
        else
        {
            _S474 = any(local_0 > (1.0f - margin_0));
        }
        bool _S482;
        if(_S474)
        {
            _S482 = true;
        }
        else
        {
            _S482 = (ndc_1.z) < 0.0f;
        }
        if(_S482)
        {
            cascade_0 = cascade_0 + 1U;
            continue;
        }
        float _S483 = ndc_1.z;
        if(_S483 > 1.0f)
        {
            return 2U;
        }
        place_1.view_22 = shadow_2;
        place_1.uv_6 = shadow_2.atlasRect_0.xy + local_0 * _S481;
        place_1.depth_4 = _S483;
        return 0U;
    }
    return 1U;
}

float3 ShadowTransmittance_0(ShadowMapPlace_0 place_2, bool receives_0)
{
    float2 size_6;
    gSetGlobalTextures_gTextures_0[79U].GetDimensions(size_6[int(0)], size_6[int(1)]);
    bool _S484 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S485 = place_2.view_22.atlasRect_0.xy;
    float2 _S486 = _S485 * size_6;
    float2 _S487 = (_S485 + place_2.view_22.atlasRect_0.zw) * size_6 - 1.0f;
    float2 st_0 = place_2.uv_6 * size_6 - 0.5f;
    float2 base_0 = floor(st_0);
    float2 f_0 = st_0 - base_0;
    float2 inverse_1 = 1.0f - f_0;
    float2 _S488 = 3.0f * f_0;
    float2 _S489 = _S488 * f_0;
    float2 _S490 = _S489 * f_0;
    float2  _S491[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_0 * f_0 + _S490) / 6.0f, (1.0f + _S488 + _S489 - _S490) / 6.0f, f_0 * f_0 * f_0 / 6.0f };
    float3 _S492 = (float3)0.0f;
    int y_2 = int(0);
    float3 through_1 = _S492;
    for(;;)
    {
        if(y_2 < int(4))
        {
        }
        else
        {
            break;
        }
        int x_3 = int(0);
        for(;;)
        {
            if(x_3 < int(4))
            {
            }
            else
            {
                break;
            }
            float4 texel_0 = gSetGlobalTextures_gTextures_0[79U].Load(int3(int2(clamp(base_0 + float2(float(x_3 - int(1)), float(y_2 - int(1))), _S486, _S487)), int(0)));
            bool behind_3 = (place_2.depth_4) < (texel_0.w);
            float3 value_1;
            if(_S484)
            {
                float _S493;
                if(behind_3)
                {
                    _S493 = 0.0f;
                }
                else
                {
                    _S493 = 1.0f;
                }
                if(receives_0)
                {
                    value_1 = texel_0.xyz;
                }
                else
                {
                    value_1 = _S492;
                }
                value_1 = _S493 + value_1;
            }
            else
            {
                if(behind_3)
                {
                    value_1 = texel_0.xyz;
                }
                else
                {
                    value_1 = (float3)1.0f;
                }
            }
            float3 through_2 = through_1 + _S491[x_3].x * _S491[y_2].y * value_1;
            x_3 = x_3 + int(1);
            through_1 = through_2;
        }
        y_2 = y_2 + int(1);
    }
    return through_1;
}

float ShadowTexelSize_0(ShadowData_0 view_23, float toLightDistance_0)
{
    float _S494 = view_23.params_0.x;
    float _S495;
    if((view_23.params_0.y) > 0.0f)
    {
        _S495 = toLightDistance_0;
    }
    else
    {
        _S495 = 1.0f;
    }
    return _S494 * _S495;
}

float ShadowViewDistance_0(ShadowData_0 view_24, float depth_5)
{
    float n_2 = view_24.params_0.z;
    float f_1 = view_24.params_0.w;
    float _S496;
    if((view_24.params_0.y) > 0.0f)
    {
        _S496 = n_2 * f_1 / max(n_2 + depth_5 * (f_1 - n_2), 9.999999960041972e-13f);
    }
    else
    {
        _S496 = f_1 - depth_5 * (f_1 - n_2);
    }
    return _S496;
}

float ShadowPenumbraHalfWidth_0(LightData_0 light_10, float d_8, float s_2)
{
    float _S497;
    if((light_10.type_0) == 0U)
    {
        _S497 = d_8 * tan(light_10.size_0);
    }
    else
    {
        _S497 = light_10.size_0 * d_8 / max(s_2 - d_8, 0.0010000000474974513f);
    }
    return _S497;
}

float ShadowMapFilter_0(float2 uv_7, float depth_6)
{
    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S498 = 1.0f / atlasSize_1;
    int y_3 = int(-1);
    float lit_5 = 0.0f;
    for(;;)
    {
        if(y_3 <= int(1))
        {
        }
        else
        {
            break;
        }
        int x_4 = int(-1);
        for(;;)
        {
            if(x_4 <= int(1))
            {
            }
            else
            {
                break;
            }
            float2 st_1 = (uv_7 + float2(float(x_4), float(y_3)) * _S498) * atlasSize_1 - 0.5f;
            float2 base_1 = floor(st_1);
            float2 f_2 = st_1 - base_1;
            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_1 + 1.0f) * _S498);
            float4 visible_0 = select(stored_0 <= depth_6, (float4)1.0f, (float4)0.0f);
            float _S499 = f_2.x;
            float lit_6 = lit_5 + lerp(lerp(visible_0.w, visible_0.z, _S499), lerp(visible_0.x, visible_0.y, _S499), f_2.y);
            x_4 = x_4 + int(1);
            lit_5 = lit_6;
        }
        y_3 = y_3 + int(1);
    }
    return lit_5 / 9.0f;
}

void ShadowBasis_0(float3 n_3, out float3 t_4, out float3 b_3)
{
    float _S500 = n_3.z;
    float s_3;
    if(_S500 >= 0.0f)
    {
        s_3 = 1.0f;
    }
    else
    {
        s_3 = -1.0f;
    }
    float a_3 = -1.0f / (s_3 + _S500);
    float _S501 = n_3.x;
    float _S502 = n_3.y;
    float c_1 = _S501 * _S502 * a_3;
    t_4 = float3(1.0f + s_3 * _S501 * _S501 * a_3, s_3 * c_1, - s_3 * _S501);
    b_3 = float3(c_1, s_3 + _S502 * _S502 * a_3, - _S502);
    return;
}

float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_3, float3 position_28, float3 normal_27, float texelSize_2)
{
    float3 t_5;
    float3 b_4;
    ShadowBasis_0(normal_27, t_5, b_4);
    float3  _S503[int(3)] = { position_28, position_28 + t_5 * texelSize_2, position_28 + b_4 * texelSize_2 };
    float3  projected_0[int(3)];
    uint i_1 = 0U;
    for(;;)
    {
        if(i_1 < 3U)
        {
        }
        else
        {
            break;
        }
        float4 clip_17 = mul(place_3.view_22.viewProjection_1, float4(_S503[i_1], 1.0f));
        float3 ndc_2 = clip_17.xyz / max(clip_17.w, 9.99999997475242708e-07f);
        projected_0[i_1] = float3(place_3.view_22.atlasRect_0.xy + (ndc_2.xy * 0.5f + 0.5f) * place_3.view_22.atlasRect_0.zw, ndc_2.z);
        i_1 = i_1 + 1U;
    }
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S504 = du_0.x;
    float _S505 = dv_0.y;
    float _S506 = du_0.y;
    float _S507 = dv_0.x;
    float determinant_0 = _S504 * _S505 - _S506 * _S507;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {
        return (float2)0.0f;
    }
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S505 - dzV_0 * _S506, dzV_0 * _S504 - dzU_0 * _S507) / determinant_0;
}

float ShadowMapSoft_0(ShadowMapPlace_0 place_4, LightData_0 light_11, float3 position_29, float3 geometryNormal_2)
{
    float toLightDistance_1;
    if((light_11.type_0) == 0U)
    {
        toLightDistance_1 = 1.0e+09f;
    }
    else
    {
        toLightDistance_1 = length(light_11.positionRange_0.xyz - position_29);
    }
    float texelSize_3 = ShadowTexelSize_0(place_4.view_22, toLightDistance_1);
    float widest_0 = ShadowPenumbraHalfWidth_0(light_11, max(ShadowViewDistance_0(place_4.view_22, place_4.depth_4) - place_4.view_22.params_0.z, 0.0f), toLightDistance_1) / texelSize_3;
    bool _S508;
    if((light_11.size_0) <= 0.0f)
    {
        _S508 = true;
    }
    else
    {
        _S508 = widest_0 < 1.5f;
    }
    if(_S508)
    {
        float _S509 = ShadowMapFilter_0(place_4.uv_6, place_4.depth_4);
        return _S509;
    }
    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_1 = 1.0f / atlasSize_2;
    float2 _S510 = place_4.view_22.atlasRect_0.xy;
    float2 _S511 = _S510 + texel_1;
    float2 _S512 = _S510 + place_4.view_22.atlasRect_0.zw - texel_1;
    float2 gradient_0 = ShadowReceiverGradient_0(place_4, position_29, geometryNormal_2, texelSize_3);
    float _S513 = abs(dot(abs(gradient_0), texel_1)) * 2.0f + 9.9999997473787516e-06f;
    float _S514 = frac(52.982917785644531f * frac(dot(float2(gFragmentPixel_0), float2(0.067110560834407806f, 0.0058371499180793762f)))) * 6.2831854820251465f;
    float _S515 = min(widest_0, 16.0f);
    uint tapIt_1 = 0U;
    float blockerSum_0 = 0.0f;
    float blockerCount_0 = 0.0f;
    for(;;)
    {
        if(tapIt_1 < 16U)
        {
        }
        else
        {
            break;
        }
        float _S516 = float(tapIt_1);
        float angle_3 = _S516 * 2.3999631404876709f;
        float2 uv_8 = clamp(place_4.uv_6 + _S515 * sqrt((_S516 + 0.5f) / 16.0f) * float2(cos(angle_3), sin(angle_3)) * texel_1, _S511, _S512);
        float stored_1 = gSetGlobalTextures_gTextures_0[11U].Load(int3(int2(uv_8 * atlasSize_2), int(0))).x;
        float plane_0 = place_4.depth_4 + dot(gradient_0, uv_8 - place_4.uv_6);
        if(stored_1 > (plane_0 + _S513))
        {
            float blockerCount_1 = blockerCount_0 + 1.0f;
            blockerSum_0 = blockerSum_0 + max(ShadowViewDistance_0(place_4.view_22, plane_0) - ShadowViewDistance_0(place_4.view_22, stored_1), 0.0f);
            blockerCount_0 = blockerCount_1;
        }
        tapIt_1 = tapIt_1 + 1U;
    }
    if(blockerCount_0 <= 0.0f)
    {
        return 1.0f;
    }
    if(blockerCount_0 >= 16.0f)
    {
        return 0.0f;
    }
    float _S517 = min(ShadowPenumbraHalfWidth_0(light_11, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S517 < 1.5f)
    {
        float _S518 = ShadowMapFilter_0(place_4.uv_6, place_4.depth_4);
        return _S518;
    }
    tapIt_1 = 0U;
    float lit_7 = 0.0f;
    for(;;)
    {
        if(tapIt_1 < 16U)
        {
        }
        else
        {
            break;
        }
        float _S519 = float(tapIt_1);
        float angle_4 = _S519 * 2.3999631404876709f + _S514;
        float2 st_2 = clamp(place_4.uv_6 + _S517 * sqrt((_S519 + 0.5f) / 16.0f) * float2(cos(angle_4), sin(angle_4)) * texel_1, _S511, _S512) * atlasSize_2 - 0.5f;
        float2 base_2 = floor(st_2);
        float2 f_3 = st_2 - base_2;
        float2 corner_4 = (base_2 + 0.5f) * texel_1 - place_4.uv_6;
        float4 plane_1 = place_4.depth_4 + float4(dot(gradient_0, corner_4 + float2(0.0f, texel_1.y)), dot(gradient_0, corner_4 + texel_1), dot(gradient_0, corner_4 + float2(texel_1.x, 0.0f)), dot(gradient_0, corner_4));
        float4 stored_2 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_2 + 1.0f) * texel_1);
        float4 visible_1 = select(stored_2 <= (plane_1 + _S513), (float4)1.0f, (float4)0.0f);
        float _S520 = f_3.x;
        float lit_8 = lit_7 + lerp(lerp(visible_1.w, visible_1.z, _S520), lerp(visible_1.x, visible_1.y, _S520), f_3.y);
        tapIt_1 = tapIt_1 + 1U;
        lit_7 = lit_8;
    }
    return lit_7 / 16.0f;
}

float3 ShadowFactor_0(uint lightIndex_2, LightData_0 light_12, float3 position_30, float3 geometryNormal_3, float3 toLight_7)
{
    if((gPushConstants_0.shadows_0) == 0U)
    {
        return (float3)1.0f;
    }
    bool transmittance_0 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    int slot_0;
    if(gFragmentShadowMask_0)
    {
        slot_0 = TracedShadowSlot_0(lightIndex_2);
    }
    else
    {
        slot_0 = int(-1);
    }
    bool _S521 = slot_0 >= int(0);
    bool _S522;
    if(_S521)
    {
        _S522 = !transmittance_0;
    }
    else
    {
        _S522 = false;
    }
    if(_S522)
    {
        return (float3)gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];
    }
    ShadowMapPlace_0 place_5;
    uint _S523 = PlaceInShadowMap_0(lightIndex_2, light_12, position_30, geometryNormal_3, toLight_7, place_5);
    bool placed_0 = _S523 == 0U;
    if(placed_0)
    {
        _S522 = transmittance_0;
    }
    else
    {
        _S522 = false;
    }
    float3 tint_0;
    if(_S522)
    {
        tint_0 = ShadowTransmittance_0(place_5, !gShadingTransmissive_0);
    }
    else
    {
        tint_0 = (float3)1.0f;
    }
    if(_S521)
    {
        return gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0] * tint_0;
    }
    if(!placed_0)
    {
        return (float3)1.0f;
    }
    float _S524 = ShadowMapSoft_0(place_5, light_12, position_30, geometryNormal_3);
    return _S524 * tint_0;
}

float3 LightAttenuation_0(uint lightIndex_3, LightData_0 light_13, float3 position_31, float3 geometryNormal_4, out float3 toLight_8)
{
    float attenuation_4 = LightFalloff_0(light_13, position_31, toLight_8);
    if(attenuation_4 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 _S525 = ShadowFactor_0(lightIndex_3, light_13, position_31, geometryNormal_4, toLight_8);
    return attenuation_4 * _S525;
}

float3 FresnelSchlick_0(float3 f0_3, float f90_2, float cosine_3)
{
    return f0_3 + (f90_2 - f0_3) * pow(saturate(1.0f - cosine_3), 5.0f);
}

struct Surface_0
{
    float3 diffuseColor_0;
    float3 f0_4;
    float f90_3;
    float roughness_9;
    float occlusion_1;
    float3 normal_28;
    float clearcoat_1;
    float clearcoatRoughness_0;
    float3 clearcoatNormal_0;
    float3 sheenColor_0;
    float sheenRoughness_0;
    float3 transmitted_0;
    float anisotropy_1;
    float3 anisotropyT_0;
    float3 anisotropyB_0;
    float iridescence_1;
    float3 iridescenceFresnel_0;
    float diffuseTransmission_1;
    float3 diffuseTransmissionColor_0;
    float retroreflection_1;
    float3 geometryNormal_5;
};

float3 ScatterLight_0(Surface_0 surface_2, float3 view_25, float3 position_32, float3 albedo_5, float3 throughVolume_0)
{
    float _S526 = max(dot(surface_2.normal_28, view_25), 9.9999997473787516e-05f);
    float _S527 = max(surface_2.sheenColor_0.x, max(surface_2.sheenColor_0.y, surface_2.sheenColor_0.z));
    float _S528 = 1.0f - _S527 * SheenAlbedo_0(_S526, surface_2.sheenRoughness_0);
    float3 _S529 = (surface_2.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_2.normal_28) * albedo_5 + EnvironmentIrradiance_0(int(0), - surface_2.normal_28) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_2.f0_4, surface_2.f90_3, surface_2.roughness_9, _S526)) * _S528;
    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S530 = ClusterLights_0(position_32, clusterFirst_0, clusterCount_0);
    uint clusterIt_0 = 0U;
    float3 result_11 = _S529;
    for(;;)
    {
        if(clusterIt_0 < clusterCount_0)
        {
        }
        else
        {
            break;
        }
        uint lightIt_1;
        if(_S530)
        {
            lightIt_1 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_0 + clusterIt_0);
        }
        else
        {
            lightIt_1 = clusterIt_0;
        }
        LightData_0 light_14 = gSetModelInstances_gLights_0.Load(lightIt_1);
        float3 toLight_9;
        float3 attenuation_5 = LightAttenuation_0(lightIt_1, light_14, position_32, surface_2.geometryNormal_5, toLight_9);
        if(all(attenuation_5 <= 0.0f))
        {
            clusterIt_0 = clusterIt_0 + 1U;
            continue;
        }
        float nDotL_2 = dot(surface_2.normal_28, toLight_9);
        bool _S531 = nDotL_2 >= 0.0f;
        float3 lit_9;
        if(_S531)
        {
            lit_9 = nDotL_2 * albedo_5;
        }
        else
        {
            lit_9 = - nDotL_2 * throughVolume_0;
        }
        float3 _S532;
        if(_S531)
        {
            _S532 = toLight_9;
        }
        else
        {
            _S532 = toLight_9 - 2.0f * nDotL_2 * surface_2.normal_28;
        }
        float3 lit_10 = lit_9 * (1.0f - FresnelSchlick_0(surface_2.f0_4, surface_2.f90_3, saturate(dot(view_25, normalize(_S532 + view_25)))));
        float3 lit_11;
        if(_S527 > 0.0f)
        {
            lit_11 = lit_10 * min(_S528, 1.0f - _S527 * SheenAlbedo_0(abs(nDotL_2), surface_2.sheenRoughness_0));
        }
        else
        {
            lit_11 = lit_10;
        }
        result_11 = result_11 + lit_11 / 3.1415927410125732f * light_14.intensity_0.xyz * attenuation_5;
        clusterIt_0 = clusterIt_0 + 1U;
    }
    return result_11 * surface_2.diffuseTransmission_1 * surface_2.diffuseTransmissionColor_0;
}

bool ScatteredLight_0(float2 pixel_6, uint materialId_1, out float3 light_15)
{
    light_15 = (float3)0.0f;
    if((gPushConstants_0.scatter_0) == 0U)
    {
        return false;
    }
    float4 scattered_0 = gSetGlobalTextures_gTextures_0[7U].Load(int3(int2(pixel_6), int(0)));
    if((scattered_0.w) != float(materialId_1 + 1U))
    {
        return false;
    }
    light_15 = scattered_0.xyz;
    return true;
}

float ClearcoatFresnel_0(Surface_0 surface_3, float3 view_26)
{
    return surface_3.clearcoat_1 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, max(dot(surface_3.clearcoatNormal_0, view_26), 9.9999997473787516e-05f)).x;
}

bool TracedGlossyHere_0()
{
    return false;
}

bool TracedReflectionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 1U) != 0U;
}

bool TracedRefractionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 2U) != 0U;
}

bool FragmentHelper_0()
{
    bool _S533 = (IsHelperLane());
    return _S533;
}

float3 ReflectionNormal_0(Surface_0 surface_4, float3 view_27)
{
    if((surface_4.anisotropy_1) <= 0.0f)
    {
        return surface_4.normal_28;
    }
    float bend_0 = 1.0f - surface_4.anisotropy_1 * (1.0f - surface_4.roughness_9);
    return normalize(lerp(cross(cross(surface_4.anisotropyB_0, view_27), surface_4.anisotropyB_0), surface_4.normal_28, (float3)(bend_0 * bend_0 * bend_0 * bend_0)));
}

float3 DominantDirection_0(float3 n_4, float3 r_8, float roughness_10)
{
    float a_4 = roughness_10 * roughness_10;
    float _S534 = 1.0f - a_4;
    return normalize(lerp(n_4, r_8, (float3)(_S534 * (sqrt(_S534) + a_4))));
}

float3 ClearcoatReflected_0(Surface_0 surface_5, float3 view_28, out float strength_0)
{
    strength_0 = surface_5.occlusion_1 * surface_5.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, surface_5.clearcoatRoughness_0, max(dot(surface_5.clearcoatNormal_0, view_28), 9.9999997473787516e-05f)).y;
    return DominantDirection_0(surface_5.clearcoatNormal_0, reflect(- view_28, surface_5.clearcoatNormal_0), surface_5.clearcoatRoughness_0);
}

float3 EnvironmentSpecular_0(Surface_0 surface_6, float3 view_29)
{
    return lerp(EnvironmentBrdf_0(surface_6.f0_4, surface_6.f90_3, surface_6.roughness_9, max(dot(surface_6.normal_28, view_29), 9.9999997473787516e-05f)), surface_6.iridescenceFresnel_0, (float3)surface_6.iridescence_1);
}

float TracedShare_0(float roughness_11)
{
    return 1.0f - smoothstep(0.15000000596046448f, 0.40000000596046448f, roughness_11);
}

float TracedShare_1(float roughness_12, float strength_1)
{
    return TracedShare_0(roughness_12) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_1);
}

void SharpReflections_0(Surface_0 surface_7, float3 view_30, out float3 base_3, out float baseShare_0, out float3 coat_0, out float coatShare_0)
{
    float3 reflectionNormal_0 = ReflectionNormal_0(surface_7, view_30);
    base_3 = DominantDirection_0(reflectionNormal_0, reflect(- view_30, reflectionNormal_0), surface_7.roughness_9);
    float coatStrength_0;
    float3 _S535 = ClearcoatReflected_0(surface_7, view_30, coatStrength_0);
    coat_0 = _S535;
    bool traced_1;
    if(TracedReflectionsOn_0())
    {
        traced_1 = !TracedGlossyHere_0();
    }
    else
    {
        traced_1 = false;
    }
    if(traced_1)
    {
        traced_1 = ((gPushConstants_0.traced_0) & 512U) != 0U;
    }
    else
    {
        traced_1 = false;
    }
    float _S536;
    if(traced_1)
    {
        _S536 = TracedShare_1(surface_7.roughness_9, dot(EnvironmentSpecular_0(surface_7, view_30), float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f)) * surface_7.occlusion_1);
    }
    else
    {
        _S536 = 0.0f;
    }
    baseShare_0 = _S536;
    if(traced_1)
    {
        traced_1 = (surface_7.clearcoat_1) > 0.0f;
    }
    else
    {
        traced_1 = false;
    }
    if(traced_1)
    {
        _S536 = TracedShare_1(surface_7.clearcoatRoughness_0, coatStrength_0);
    }
    else
    {
        _S536 = 0.0f;
    }
    coatShare_0 = _S536;
    return;
}

float3 TransmittedRay_0(float3 normal_29, float3 view_31, float ior_1)
{
    float3 _S537 = - view_31;
    float3 ray_2 = refract(_S537, normal_29, 1.0f / max(ior_1, 9.9999997473787516e-05f));
    float3 ray_3;
    if((dot(ray_2, ray_2)) == 0.0f)
    {
        ray_3 = _S537;
    }
    else
    {
        ray_3 = ray_2;
    }
    return normalize(ray_3);
}

bool TransmissionSolid_0(float thickness_2)
{
    bool _S538;
    if(thickness_2 > 0.0f)
    {
        _S538 = true;
    }
    else
    {
        _S538 = ((gPushConstants_0.traced_0) & 16U) != 0U;
    }
    return _S538;
}

uint TracedFrame_0()
{
    return (gPushConstants_0.traced_0) >> 19U;
}

float2 TracedRandom_0(uint2 pixel_7, uint index_9)
{
    float2 _S539 = float2(pixel_7);
    return frac(float2(frac(52.982917785644531f * frac(dot(_S539, float2(0.067110560834407806f, 0.0058371499180793762f)))), frac(52.982917785644531f * frac(dot(_S539 + 17.0f, float2(0.0058371499180793762f, 0.067110560834407806f))))) + float(index_9 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}

float3 TracedVisibleNormal_0(float3 view_32, float alpha_0, float2 u_0)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_32.x, alpha_0 * view_32.y, view_32.z));
    float _S540 = stretched_0.x;
    float _S541 = stretched_0.y;
    float lengthSquared_0 = _S540 * _S540 + _S541 * _S541;
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {
        t1_0 = float3(- _S541, _S540, 0.0f) * rsqrt(lengthSquared_0);
    }
    else
    {
        t1_0 = float3(1.0f, 0.0f, 0.0f);
    }
    float r_9 = sqrt(u_0.x);
    float phi_0 = 6.2831854820251465f * u_0.y;
    float p1_0 = r_9 * cos(phi_0);
    float s_4 = 0.5f * (1.0f + stretched_0.z);
    float _S542 = 1.0f - p1_0 * p1_0;
    float p2_0 = (1.0f - s_4) * sqrt(max(_S542, 0.0f)) + s_4 * (r_9 * sin(phi_0));
    float3 normal_30 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S542 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_30.x, alpha_0 * normal_30.y, max(normal_30.z, 9.99999997475242708e-07f)));
}

float3 TransmittedLobeRay_0(float3 normal_31, float3 view_33, float roughness_13, float ior_2, bool solid_0, uint sample_5)
{
    float3 sharp_0 = TransmittedRay_0(normal_31, view_33, ior_2);
    float _S543 = max(roughness_13 * roughness_13, 0.0010000000474974513f);
    float3 into_0;
    if((abs(normal_31.z)) < 0.99900001287460327f)
    {
        into_0 = cross(float3(0.0f, 0.0f, 1.0f), normal_31);
    }
    else
    {
        into_0 = cross(float3(1.0f, 0.0f, 0.0f), normal_31);
    }
    float3 tangent_4 = normalize(into_0);
    float3 bitangent_1 = cross(normal_31, tangent_4);
    float3 local_1 = normalize(float3(dot(view_33, tangent_4), dot(view_33, bitangent_1), max(dot(view_33, normal_31), 9.9999997473787516e-05f)));
    float2 u_1 = TracedRandom_0(gFragmentPixel_0, TracedFrame_0() * 3U + sample_5);
    u_1[int(0)] = u_1[int(0)] * 0.97000002861022949f;
    float3 h_1 = TracedVisibleNormal_0(local_1, _S543, u_1);
    float3 _S544 = - view_33;
    float3 into_1 = refract(_S544, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_31), 1.0f / max(ior_2, 9.9999997473787516e-05f));
    bool _S545;
    if((dot(into_1, into_1)) == 0.0f)
    {
        _S545 = true;
    }
    else
    {
        _S545 = (dot(into_1, normal_31)) >= 0.0f;
    }
    if(_S545)
    {
        into_0 = sharp_0;
    }
    else
    {
        into_0 = into_1;
    }
    float3 into_2 = normalize(into_0);
    if(solid_0)
    {
        return into_2;
    }
    float3 through_3 = refract(into_2, normal_31, ior_2);
    if((dot(through_3, through_3)) == 0.0f)
    {
        into_0 = _S544;
    }
    else
    {
        into_0 = normalize(through_3);
    }
    return into_0;
}

float TransmittedTracedShare_0(float roughness_14, float ior_3)
{
    return TracedShare_0(roughness_14 * saturate(ior_3 * 2.0f - 2.0f));
}

float TransmittedInView_0(float3 _S546, uint _S547, uint _S548, out float2 _S549)
{
    float4 clip_18 = mul(gSetView_gViewData_0[_S547][_S548].viewProjection_0, float4(_S546, 1.0f));
    float _S550 = clip_18.w;
    float2 _S551;
    if(_S550 > 0.0f)
    {
        _S551 = clip_18.xy / _S550 * 0.5f + 0.5f;
    }
    else
    {
        _S551 = (float2)-1.0f;
    }
    _S549 = _S551;
    float2 _S552 = min(_S551, 1.0f - _S551);
    return saturate(min(_S552.x, _S552.y) / 0.05000000074505806f);
}

bool TransmittedTraced_0(float3 normal_32, float3 view_34, float3 position_33, float roughness_15, float ior_4, float thickness_3, uint viewId_5, uint sample_6, out float3 direction_20)
{
    float3 ray_4 = TransmittedRay_0(normal_32, view_34, ior_4);
    direction_20 = TransmittedLobeRay_0(normal_32, view_34, roughness_15, ior_4, TransmissionSolid_0(thickness_3), sample_6);
    float2 local_2;
    bool _S553;
    if(TracedRefractionsOn_0())
    {
        _S553 = !TracedGlossyHere_0();
    }
    else
    {
        _S553 = false;
    }
    if(_S553)
    {
        if((TransmittedTracedShare_0(roughness_15, ior_4)) > 0.0f)
        {
            _S553 = true;
        }
        else
        {
            _S553 = (TransmittedInView_0(position_33 + ray_4 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_2)) < 1.0f;
        }
    }
    else
    {
        _S553 = false;
    }
    return _S553;
}

struct TracedCone_0
{
    float width_3;
    float spread_0;
};

TracedCone_0 TracedPixelCone_0(float3 position_34)
{
    StructuredBuffer<ViewData_0 > _S554 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S555 = gShadingViewId_0;
    float4 clip_19 = mul(_S554[_S555].viewProjection_0, float4(position_34, 1.0f));
    float3 ndc_3 = clip_19.xyz / clip_19.w;
    float4 beside_2 = mul(_S554[_S555].inverseViewProjection_0, float4(ndc_3.x, ndc_3.y + 2.0f / max(_S554[_S555].viewport_0.w, 1.0f), ndc_3.z, 1.0f));
    TracedCone_0 cone_2;
    float _S556 = max(distance(beside_2.xyz / beside_2.w, position_34), 9.99999997475242708e-07f);
    cone_2.width_3 = _S556;
    cone_2.spread_0 = _S556 / max(distance(_S554[_S555].eyePosition_0.xyz, position_34), 9.99999997475242708e-07f);
    return cone_2;
}

float3 TracedAboveGeometry_0(float3 direction_21, float3 geometryNormal_6)
{
    float below_0 = dot(direction_21, geometryNormal_6) - 0.019999999552965164f;
    float3 _S557;
    if(below_0 < 0.0f)
    {
        _S557 = normalize(direction_21 - geometryNormal_6 * below_0);
    }
    else
    {
        _S557 = direction_21;
    }
    return _S557;
}

float GlassRounding_0(float3 position_35, float3 origin_13)
{
    float3 _S558 = max(abs(position_35), abs(origin_13));
    return 9.9999997473787516e-06f * max(max(_S558.x, max(_S558.y, _S558.z)), 1.0f);
}

uint GlassSurfaceCount_0()
{
    uint count_5 = ((gPushConstants_0.traced_0) >> 10U) & 15U;
    uint _S559;
    if(count_5 == 0U)
    {
        _S559 = 8U;
    }
    else
    {
        _S559 = min(count_5, 15U);
    }
    return _S559;
}

uint MetalBounceCount_0(bool reflection_0)
{
    uint shift_1;
    if(reflection_0)
    {
        shift_1 = 14U;
    }
    else
    {
        shift_1 = 16U;
    }
    return min(((gPushConstants_0.traced_0) >> shift_1) & 3U, 3U);
}

struct TracedLobe_0
{
    float3 position_36;
    float3 geometryNormal_7;
    float3 normal_33;
    float3 view_35;
    float alpha_1;
    float push_0;
    float3 through_4;
    float3 direction_22;
    bool drawn_2;
};

TracedLobe_0 TracedLobeNone_0()
{
    TracedLobe_0 lobe_0;
    float3 _S560 = (float3)0.0f;
    lobe_0.position_36 = _S560;
    float3 _S561 = float3(0.0f, 0.0f, 1.0f);
    lobe_0.geometryNormal_7 = _S561;
    lobe_0.normal_33 = _S561;
    lobe_0.view_35 = _S561;
    lobe_0.alpha_1 = 1.0f;
    lobe_0.push_0 = 0.0f;
    lobe_0.through_4 = _S560;
    lobe_0.direction_22 = _S561;
    lobe_0.drawn_2 = false;
    return lobe_0;
}

static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;

struct TracedIndirectRequest_0
{
    bool wanted_0;
    float3 position_37;
    float3 normal_34;
    float3 direction_23;
    float roughness_16;
    float3 nearNormal_0;
    float nearBias_0;
    float width_4;
    float3 diffuse_1;
    float3 specular_1;
};

TracedIndirectRequest_0 TracedIndirectNone_0()
{
    float3 _S562 = (float3)0.0f;
    TracedIndirectRequest_0 request_0;
    request_0.wanted_0 = false;
    request_0.position_37 = _S562;
    request_0.normal_34 = _S562;
    request_0.direction_23 = _S562;
    request_0.roughness_16 = 0.0f;
    request_0.nearNormal_0 = _S562;
    request_0.nearBias_0 = 0.0f;
    request_0.width_4 = 0.0f;
    request_0.diffuse_1 = _S562;
    request_0.specular_1 = _S562;
    request_0.wanted_0 = false;
    return request_0;
}

bool GlassReflectionsOn_0()
{
    bool _S563;
    if(!Skipped_0(1024U))
    {
        _S563 = ((gPushConstants_0.traced_0) & 262144U) != 0U;
    }
    else
    {
        _S563 = false;
    }
    return _S563;
}

float TracedConeLevel_0(TextureView_0 view_36, float4  texCoords_0[int(3)], float worldArea_0, float width_5)
{
    float2 uv0_0 = ViewTexCoord_0(view_36, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_36, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_36, texCoords_0[int(2)]);
    float _S564 = uv0_0.x;
    float _S565 = uv0_0.y;
    float uvArea_0 = abs((uv1_1.x - _S564) * (uv2_0.y - _S565) - (uv2_0.x - _S564) * (uv1_1.y - _S565)) * 0.5f;
    uint textureWidth_0;
    uint textureHeight_0;
    uint levels_0;
    gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(view_36.textureId_0)].GetDimensions(0U, textureWidth_0, textureHeight_0, levels_0);
    return log2(max(width_5 * sqrt(uvArea_0 * float(textureWidth_0) * float(textureHeight_0) / max(worldArea_0, 9.999999960041972e-13f)), 1.0f)) + gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0;
}

float4 TracedSample_0(uint viewId_6, float4  texCoords_1[int(3)], float3 weights_0, float worldArea_1, float width_6)
{
    TextureView_0 view_37 = gSetMaterial_gTextureViews_0.Load(viewId_6);
    float2 _S566 = ViewTexCoord_0(view_37, texCoords_1[int(0)] * weights_0.x + texCoords_1[int(1)] * weights_0.y + texCoords_1[int(2)] * weights_0.z);
    float _S567 = TracedConeLevel_0(view_37, texCoords_1, worldArea_1, width_6);
    float4 _S568 = SampleViewLevel_0(view_37, _S566, _S567);
    return _S568;
}

uint ShadowHash_0(uint2 v_5)
{
    uint2 _S569 = v_5 * 1664525U + 1013904223U;
    uint2 _S570 = _S569;
    _S570[int(0)] = _S570[int(0)] + _S569.y * 1664525U;
    _S570[int(1)] = _S570[int(1)] + _S570.x * 1664525U;
    uint2 _S571 = _S570 ^ (_S570 >> 16U);
    _S570 = _S571;
    _S570[int(0)] = _S570[int(0)] + _S571.y * 1664525U;
    _S570[int(1)] = _S570[int(1)] + _S570.x * 1664525U;
    uint2 _S572 = _S570 ^ (_S570 >> 16U);
    _S570 = _S572;
    return (_S572.x) ^ (_S572.y);
}

struct EmitterRandom_0
{
    uint state_0;
};

EmitterRandom_0 EmitterRandomAt_0(uint2 place_6, uint seed_3)
{
    EmitterRandom_0 random_3;
    random_3.state_0 = ShadowHash_0(place_6 ^ uint2(seed_3 * 2654435769U, seed_3 * 2246822507U));
    return random_3;
}

float EmitterRandom_Next_0(inout EmitterRandom_0 this_0)
{
    uint _S573 = this_0.state_0 * 747796405U + 2891336453U;
    this_0.state_0 = _S573;
    uint word_1 = ((_S573 >> ((_S573 >> 28U) + 4U)) ^ _S573) * 277803737U;
    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}

float3 TracedLobeReflection_0(float3 normal_35, float3 view_38, float alpha_2, float2 u_2)
{
    float3 _S574;
    if((abs(normal_35.z)) < 0.99900001287460327f)
    {
        _S574 = cross(float3(0.0f, 0.0f, 1.0f), normal_35);
    }
    else
    {
        _S574 = cross(float3(1.0f, 0.0f, 0.0f), normal_35);
    }
    float3 tangent_5 = normalize(_S574);
    float3 bitangent_2 = cross(normal_35, tangent_5);
    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_38, tangent_5), dot(view_38, bitangent_2), max(dot(view_38, normal_35), 9.9999997473787516e-05f))), alpha_2, u_2);
    float3 _S575 = - view_38;
    float3 direction_24 = reflect(_S575, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_35);
    if((dot(direction_24, normal_35)) > 0.0f)
    {
        _S574 = direction_24;
    }
    else
    {
        _S574 = reflect(_S575, normal_35);
    }
    return _S574;
}

struct GlassPath_0
{
    float3 origin_14;
    float3 direction_25;
    float3 throughput_0;
    bool inside_1;
    float3 attenuationColor_2;
    float attenuationDistance_1;
};

bool TracedMirror_0(inout GlassPath_0 path_0, BvhHit_0 hit_13, uint bounce_3, float coneWidth_0, out TracedLobe_0 lobe_1)
{
    lobe_1 = TracedLobeNone_0();
    bool _S576;
    if(!BvhHitSomething_0(hit_13))
    {
        _S576 = true;
    }
    else
    {
        _S576 = hit_13.capped_0;
    }
    if(_S576)
    {
        _S576 = true;
    }
    else
    {
        if(!hit_13.frontFace_0)
        {
            _S576 = ((hit_13.flags_3) & 1U) == 0U;
        }
        else
        {
            _S576 = false;
        }
    }
    if(_S576)
    {
        return false;
    }
    uint _S577 = (hit_13.flags_3) >> 8U;
    float _S578 = gSetMaterial_gMaterialData_0[_S577].metallic_0;
    if((gSetMaterial_gMaterialData_0[_S577].metallic_0) < 0.5f)
    {
        _S576 = true;
    }
    else
    {
        _S576 = ((gSetMaterial_gMaterialData_0[_S577].flags_0) & 512U) != 0U;
    }
    if(_S576)
    {
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S579 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S580 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S581 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 2U));
    float _S582 = hit_13.barycentrics_0.x;
    float _S583 = hit_13.barycentrics_0.y;
    float _S584 = 1.0f - _S582 - _S583;
    float3 weights_1 = float3(_S584, _S582, _S583);
    float4  texCoords_2[int(3)] = { _S579.texCoord01_0, _S580.texCoord01_0, _S581.texCoord01_0 };
    float3  positions_0[int(3)];
    positions_0[int(0)] = _S579.position_0;
    positions_0[int(1)] = _S580.position_0;
    positions_0[int(2)] = _S581.position_0;
    float3 view_39 = - path_0.direction_25;
    float3 geometryNormal_8;
    if((dot(hit_13.normal_2, view_39)) >= 0.0f)
    {
        geometryNormal_8 = hit_13.normal_2;
    }
    else
    {
        geometryNormal_8 = - hit_13.normal_2;
    }
    float3 normal_36;
    if((hit_13.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_6 = gSetModelInstances_gModelInstances_0[gPushConstants_0.frameIndex_0].Load(hit_13.modelInstance_0);
        uint cornerIt_4 = 0U;
        for(;;)
        {
            if(cornerIt_4 < 3U)
            {
            }
            else
            {
                break;
            }
            positions_0[cornerIt_4] = mul(instance_6.modelTransform_0, float4(positions_0[cornerIt_4], 1.0f)).xyz;
            cornerIt_4 = cornerIt_4 + 1U;
        }
        float3 interpolated_0 = _S579.normal_1 * _S584 + _S580.normal_1 * _S582 + _S581.normal_1 * _S583;
        if((dot(interpolated_0, interpolated_0)) > 9.99999993922529029e-09f)
        {
            float3 placed_1 = normalize(mul(instance_6.inverseTransposeModelTransform_0, float4(interpolated_0, 0.0f)).xyz);
            if((dot(placed_1, geometryNormal_8)) < 0.0f)
            {
                normal_36 = - placed_1;
            }
            else
            {
                normal_36 = placed_1;
            }
        }
        else
        {
            normal_36 = geometryNormal_8;
        }
    }
    else
    {
        normal_36 = geometryNormal_8;
    }
    float worldArea_2 = length(cross(positions_0[int(1)] - positions_0[int(0)], positions_0[int(2)] - positions_0[int(0)])) * 0.5f;
    float roughness_17 = gSetMaterial_gMaterialData_0[_S577].roughness_0;
    uint _S585 = gSetMaterial_gMaterialData_0[_S577].flags_0;
    float metallic_4;
    float roughness_18;
    if(((gSetMaterial_gMaterialData_0[_S577].flags_0) & 32U) != 0U)
    {
        float4 _S586 = TracedSample_0(gSetMaterial_gMaterialData_0[_S577].metallicRoughnessView_0, texCoords_2, weights_1, worldArea_2, coneWidth_0);
        float2 sample_7 = _S586.xy;
        float roughness_19 = roughness_17 * sample_7.x;
        metallic_4 = _S578 * sample_7.y;
        roughness_18 = roughness_19;
    }
    else
    {
        metallic_4 = _S578;
        roughness_18 = roughness_17;
    }
    if(metallic_4 < 0.5f)
    {
        _S576 = true;
    }
    else
    {
        _S576 = roughness_18 > 0.44999998807907104f;
    }
    if(_S576)
    {
        return false;
    }
    float3 color_10 = (_S579.color_1.xyz * _S584 + _S580.color_1.xyz * _S582 + _S581.color_1.xyz * _S583) * gSetMaterial_gMaterialData_0[_S577].color_0.xyz;
    float3 color_11;
    if((_S585 & 1U) != 0U)
    {
        float4 _S587 = TracedSample_0(gSetMaterial_gMaterialData_0[_S577].baseColorView_0, texCoords_2, weights_1, worldArea_2, coneWidth_0);
        color_11 = color_10 * _S587.xyz;
    }
    else
    {
        color_11 = color_10;
    }
    float3 position_38 = path_0.origin_14 + path_0.direction_25 * hit_13.t_0;
    float3 specular_2 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_11, (float3)metallic_4), 1.0f, roughness_18, max(dot(normal_36, view_39), 9.9999997473787516e-05f));
    float _S588 = max(roughness_18 * roughness_18, 0.0010000000474974513f);
    EmitterRandom_0 random_4 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_3 * 40503U, 42319U), TracedFrame_0());
    float _S589 = EmitterRandom_Next_0(random_4);
    float _S590 = EmitterRandom_Next_0(random_4);
    float2 u_3 = float2(_S589, _S590);
    path_0.throughput_0 = path_0.throughput_0 * specular_2;
    path_0.direction_25 = TracedAboveGeometry_0(TracedLobeReflection_0(normal_36, view_39, _S588, u_3), geometryNormal_8);
    path_0.origin_14 = position_38 + geometryNormal_8 * max(9.9999997473787516e-05f * hit_13.t_0, 9.9999997473787516e-05f);
    lobe_1.position_36 = position_38;
    lobe_1.geometryNormal_7 = geometryNormal_8;
    lobe_1.normal_33 = normal_36;
    lobe_1.view_35 = view_39;
    lobe_1.alpha_1 = _S588;
    lobe_1.through_4 = path_0.throughput_0;
    lobe_1.direction_22 = path_0.direction_25;
    lobe_1.drawn_2 = true;
    return true;
}

float3 GlassPlacedNormal_0(float3 vertexNormal_0, BvhHit_0 glass_1, uint frameIndex_5)
{
    float3 normal_37;
    if((glass_1.normalInstance_0) != 4294967295U)
    {
        float3 normal_38 = normalize(mul(gSetModelInstances_gModelInstances_0[frameIndex_5].Load(glass_1.normalInstance_0).inverseTransposeModelTransform_0, float4(vertexNormal_0, 0.0f)).xyz);
        float _S591 = dot(normal_38, glass_1.normal_2);
        if(_S591 > 0.0f)
        {
            normal_37 = normal_38;
        }
        else
        {
            if(_S591 < 0.0f)
            {
                normal_37 = - normal_38;
            }
            else
            {
                normal_37 = glass_1.normal_2;
            }
        }
    }
    else
    {
        normal_37 = glass_1.normal_2;
    }
    if(all(isfinite(normal_37)))
    {
    }
    else
    {
        normal_37 = glass_1.normal_2;
    }
    return normal_37;
}

bool GlassFlat_0(float3  normals_0[int(3)], float3  positions_1[int(3)], out float radius_3)
{
    float3 a_5 = normalize(normals_0[int(0)]);
    float3 b_5 = normalize(normals_0[int(1)]);
    float3 c_2 = normalize(normals_0[int(2)]);
    radius_3 = 1.00000001504746622e+30f;
    if(!((min(dot(a_5, b_5), min(dot(b_5, c_2), dot(a_5, c_2)))) < 0.99996191263198853f))
    {
        return true;
    }
    radius_3 = 1.0f / max(max(length(a_5 - b_5) / max(length(positions_1[int(0)] - positions_1[int(1)]), 1.00000000317107685e-30f), max(length(b_5 - c_2) / max(length(positions_1[int(1)] - positions_1[int(2)]), 1.00000000317107685e-30f), length(a_5 - c_2) / max(length(positions_1[int(0)] - positions_1[int(2)]), 1.00000000317107685e-30f))), 1.00000000317107685e-30f);
    return false;
}

float GlassPlacedScale_0(BvhHit_0 glass_2, uint frameIndex_6)
{
    if((glass_2.normalInstance_0) == 4294967295U)
    {
        return 1.0f;
    }
    ModelInstance_0 _S592 = gSetModelInstances_gModelInstances_0[frameIndex_6].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S592.modelTransform_0[int(0)].xyz, _S592.modelTransform_0[int(1)].xyz, _S592.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}

struct GlassSurface_0
{
    float3 position_39;
    float3 normal_39;
    bool flat_0;
    float radius_4;
    uint normalInstance_1;
    MaterialData_0 material_0;
    float4 texCoord01_9;
    float3 vertexColor_0;
    float ior_5;
    float f0_5;
    float eps_0;
};

GlassSurface_0 GlassSurfaceAt_0(float3 origin_15, float3 direction_26, BvhHit_0 glass_3, uint frameIndex_7)
{
    GlassSurface_0 surface_8;
    surface_8.position_39 = origin_15 + direction_26 * glass_3.t_0;
    surface_8.material_0 = gSetMaterial_gMaterialData_0.Load((glass_3.flags_3) >> 8U);
    float3 _S593 = float3(1.0f - glass_3.barycentrics_0.x - glass_3.barycentrics_0.y, glass_3.barycentrics_0);
    surface_8.texCoord01_9 = (float4)0.0f;
    float3 _S594 = (float3)0.0f;
    float3  normals_1[int(3)];
    float3  positions_2[int(3)];
    surface_8.vertexColor_0 = _S594;
    uint cornerIt_5 = 0U;
    float3 vertexNormal_1 = _S594;
    for(;;)
    {
        if(cornerIt_5 < 3U)
        {
        }
        else
        {
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_5 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_3.firstIndex_0 + cornerIt_5));
        surface_8.texCoord01_9 = surface_8.texCoord01_9 + corner_5.texCoord01_0 * _S593[cornerIt_5];
        normals_1[cornerIt_5] = corner_5.normal_1;
        positions_2[cornerIt_5] = corner_5.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_5.normal_1 * _S593[cornerIt_5];
        surface_8.vertexColor_0 = surface_8.vertexColor_0 + corner_5.color_1.xyz * _S593[cornerIt_5];
        cornerIt_5 = cornerIt_5 + 1U;
        vertexNormal_1 = vertexNormal_2;
    }
    surface_8.normal_39 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_7);
    bool _S595 = GlassFlat_0(normals_1, positions_2, surface_8.radius_4);
    bool _S596;
    if(_S595)
    {
        _S596 = true;
    }
    else
    {
        _S596 = (glass_3.normalInstance_0) == 4294967295U;
    }
    surface_8.flat_0 = _S596;
    if(_S596)
    {
        surface_8.radius_4 = 1.00000001504746622e+30f;
    }
    else
    {
        surface_8.radius_4 = surface_8.radius_4 * GlassPlacedScale_0(glass_3, frameIndex_7);
    }
    surface_8.normalInstance_1 = glass_3.normalInstance_0;
    float _S597 = max(surface_8.material_0.specularColor_0.w, 1.0f);
    surface_8.ior_5 = _S597;
    float _S598 = (_S597 - 1.0f) / (_S597 + 1.0f);
    surface_8.f0_5 = _S598 * _S598;
    surface_8.eps_0 = GlassRounding_0(surface_8.position_39, origin_15);
    return surface_8;
}

bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_9, uint frameIndex_8, bool alongPath_0)
{
    if(path_1.inside_1)
    {
        if(alongPath_0)
        {
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_14, surface_9.position_39));
        }
        float3 refracted_0 = refract(path_1.direction_25, surface_9.normal_39, surface_9.ior_5);
        if((dot(refracted_0, refracted_0)) == 0.0f)
        {
            path_1.direction_25 = reflect(path_1.direction_25, surface_9.normal_39);
            path_1.origin_14 = surface_9.position_39 + surface_9.normal_39 * surface_9.eps_0;
            return true;
        }
        float3 refracted_1 = normalize(refracted_0);
        path_1.throughput_0 = path_1.throughput_0 * (1.0f - FresnelSchlick_0((float3)surface_9.f0_5, 1.0f, saturate(dot(refracted_1, - surface_9.normal_39))).x);
        path_1.direction_25 = refracted_1;
        path_1.origin_14 = surface_9.position_39 - surface_9.normal_39 * surface_9.eps_0;
        path_1.inside_1 = false;
        return true;
    }
    float3 color_12 = surface_9.material_0.color_0.xyz * surface_9.vertexColor_0;
    float3 color_13;
    if(((surface_9.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_9.material_0.baseColorView_0);
        float4 _S599 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_9.texCoord01_9), 0.0f);
        color_13 = color_12 * _S599.xyz;
    }
    else
    {
        color_13 = color_12;
    }
    float metallic_5;
    if(((surface_9.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_9.material_0.metallicRoughnessView_0);
        float4 _S600 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_9.texCoord01_9), 0.0f);
        metallic_5 = surface_9.material_0.metallic_0 * _S600.y;
    }
    else
    {
        metallic_5 = surface_9.material_0.metallic_0;
    }
    float transmission_1;
    if(((surface_9.material_0.flags_0) & 131072U) != 0U)
    {
        transmission_1 = surface_9.material_0.transmission_0.x;
    }
    else
    {
        transmission_1 = 0.0f;
    }
    if(((surface_9.material_0.flags_0) & 262144U) != 0U)
    {
        TextureView_0 textureView_2 = gSetMaterial_gTextureViews_0.Load(surface_9.material_0.transmissionView_0);
        float4 _S601 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_9.texCoord01_9), 0.0f);
        transmission_1 = transmission_1 * _S601.x;
    }
    float _S602 = 1.0f - FresnelSchlick_0((float3)surface_9.f0_5, 1.0f, saturate(dot(- path_1.direction_25, surface_9.normal_39))).x;
    float3 _S603 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_13 * _S602);
    path_1.throughput_0 = _S603;
    if(all(_S603 <= 0.0f))
    {
        return false;
    }
    float _S604 = surface_9.material_0.transmission_0.y;
    if(!TransmissionSolid_0(_S604))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S602;
        path_1.origin_14 = surface_9.position_39 + path_1.direction_25 * surface_9.eps_0;
        return true;
    }
    float thickness_4;
    if(((surface_9.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_9.material_0.thicknessView_0);
        float4 _S605 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_9.texCoord01_9), 0.0f);
        thickness_4 = _S604 * _S605.x;
    }
    else
    {
        thickness_4 = _S604;
    }
    if((surface_9.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S606 = gSetModelInstances_gModelInstances_0[frameIndex_8].Load(surface_9.normalInstance_1);
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S606.modelTransform_0[int(0)].xyz, _S606.modelTransform_0[int(1)].xyz, _S606.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
    }
    if(alongPath_0)
    {
        path_1.attenuationColor_2 = surface_9.material_0.attenuationColor_0.xyz;
        path_1.attenuationDistance_1 = surface_9.material_0.transmission_0.z;
    }
    else
    {
        path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(surface_9.material_0.attenuationColor_0.xyz, surface_9.material_0.transmission_0.z, thickness_4);
    }
    path_1.direction_25 = normalize(refract(path_1.direction_25, surface_9.normal_39, 1.0f / surface_9.ior_5));
    path_1.origin_14 = surface_9.position_39 - surface_9.normal_39 * surface_9.eps_0;
    path_1.inside_1 = true;
    return true;
}

float3 EmitterUnpackNormal_0(float packed_0)
{
    uint value_2 = uint(packed_0);
    float2 folded_0 = float2(float(value_2 & 2047U), float(value_2 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S607 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));
    float3 normal_40 = _S607;
    if((_S607.z) < 0.0f)
    {
        normal_40.xy = (1.0f - abs(normal_40.yx)) * select((normal_40.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(normal_40);
}

float3 TransmissionDecompress_0(float3 color_14, float exposure_2)
{
    return color_14 / max(1.0f - max(max(color_14.x, color_14.y), color_14.z) * exposure_2, 0.0010000000474974513f);
}

float AerialPerspectiveSlice_0(float meters_0)
{
    if(meters_0 <= 1.0f)
    {
        return max(meters_0, 0.0f);
    }
    return min(1.0f + log2(meters_0) / log2(2.0e+05f) * 62.0f, 63.0f);
}

float FogVolumeRate_0(float reach_2, uint sliceCount_0)
{
    return log(max(reach_2, 0.0010000000474974513f) / 2.0f + 1.0f) / float(sliceCount_0 - 1U);
}

float FogVolumeSlice_0(float meters_1, float reach_3, uint sliceCount_1)
{
    return log(max(meters_1, 0.0f) / 2.0f + 1.0f) / FogVolumeRate_0(reach_3, sliceCount_1);
}

void FogVolumeAt_0(uint _S608, int _S609, float2 _S610, uint _S611, float _S612, out float3 _S613, out float _S614)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S615 = gSetModelInstances_gAerialPerspectiveData_0[_S608];
    _S613 = (float3)0.0f;
    _S614 = 1.0f;
    if((_S615[_S609].fogVolume_0) == 0U)
    {
        return;
    }
    uint _S616 = min(_S611, 3U);
    float4 _S617 = _S615[_S609].fogReach_0;
    if((_S615[_S609].fogReach_0[_S616]) <= 0.0f)
    {
        return;
    }
    uint3 volume_0 = _S615[_S609].fogVolumeSize_0.xyz;
    uint _S618 = volume_0.z;
    float2 _S619 = float2(volume_0.xy);
    float4 stored_3 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S610 * _S619, (float2)0.5f, _S619 - 0.5f), float(_S611 * _S618) + FogVolumeSlice_0(min(_S612, _S617[_S616]), _S617[_S616], _S618) + 0.5f) / float3(240.0f, 135.0f, 512.0f), 0.0f);
    _S613 = stored_3.xyz;
    _S614 = stored_3.w;
    return;
}

void AerialPerspectiveAt_0(uint _S620, int _S621, float2 _S622, uint _S623, float _S624, out float3 _S625, out float3 _S626)
{
    float _S627 = _S624 * gSetModelInstances_gAerialPerspectiveData_0[_S620][_S621].metersPerUnit_1;
    float3 uvw_1 = float3(saturate(_S622), (float(_S623 * 64U) + AerialPerspectiveSlice_0(_S627) + 0.5f) / 256.0f);
    _S625 = gSetGlobalTextures_gAerialPerspective_0[int(0)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_1, 0.0f).xyz;
    _S626 = gSetGlobalTextures_gAerialPerspective_0[int(1)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_1, 0.0f).xyz;
    float3 fogLight_1;
    float fogTransmittance_1;
    FogVolumeAt_0(_S620, _S621, _S622, _S623, _S627, fogLight_1, fogTransmittance_1);
    _S625 = fogLight_1 + fogTransmittance_1 * _S625;
    _S626 = _S626 * fogTransmittance_1;
    return;
}

bool TracedScreenSeen_0(float3 position_40, float3 normal_41, float3 direction_27, uint materialIndex_0, out float3 radiance_11)
{
    float3 _S628 = (float3)0.0f;
    radiance_11 = _S628;
    StructuredBuffer<ViewData_0 > _S629 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S630 = gShadingViewId_0;
    uint _S631 = gSetMaterial_gMaterialData_0[materialIndex_0].flags_0;
    bool metal_0;
    if(((gSetMaterial_gMaterialData_0[materialIndex_0].flags_0) & 512U) != 0U)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (gSetMaterial_gMaterialData_0[materialIndex_0].metallic_0) >= 0.5f;
    }
    float alpha_3;
    if((_S631 & 544U) != 0U)
    {
        alpha_3 = 0.0f;
    }
    else
    {
        alpha_3 = gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0 * gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0;
    }
    float _S632;
    if(metal_0)
    {
        _S632 = 0.035000000149011612f;
    }
    else
    {
        _S632 = 0.51999998092651367f;
    }
    float3 _S633 = _S629[_S630].eyePosition_0.xyz;
    if((dot(direction_27, normalize(position_40 - _S633))) < (cos(max(alpha_3, _S632))))
    {
        return false;
    }
    float4 clip_20 = mul(_S629[_S630].viewProjection_0, float4(position_40, 1.0f));
    float _S634 = clip_20.w;
    if(_S634 <= 0.0f)
    {
        return false;
    }
    float2 local_3 = clip_20.xy / _S634 * 0.5f + 0.5f;
    float2 _S635 = _S629[_S630].viewport_0.zw;
    float2 _S636 = _S629[_S630].viewport_0.xy;
    float2 at_6 = local_3 * _S635 + _S636;
    if(any(at_6 < _S636))
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = any(at_6 >= (_S636 + _S635));
    }
    if(metal_0)
    {
        return false;
    }
    int3 texel_2 = int3(int2(at_6), int(0));
    float2 seen_5 = gSetGlobalTextures_gTextures_0[112U].Load(texel_2).xy;
    float expected_0 = distance(_S633, position_40);
    float _S637 = seen_5.x;
    if(_S637 < 0.0f)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (abs(_S637 - expected_0)) > (0.0099999997764825821f * expected_0);
    }
    if(metal_0)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (dot(EmitterUnpackNormal_0(seen_5.y), normal_41)) < 0.89999997615814209f;
    }
    if(metal_0)
    {
        return false;
    }
    float4 copied_0 = gSetGlobalTextures_gTextures_0[13U].Load(texel_2);
    radiance_11 = TransmissionDecompress_0(copied_0.xyz, _S629[_S630].exposure_1);
    uint _S638 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        float3 airLight_1;
        float3 airTransmittance_0;
        AerialPerspectiveAt_0(_S638, int(0), local_3, gShadingViewId_0, expected_0, airLight_1, airTransmittance_0);
        radiance_11 = max(radiance_11 - copied_0.w * airLight_1, _S628) / max(airTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    return true;
}

void SurfaceUnderSpecular_0(inout Surface_0 surface_10, float3 specular_3)
{
    float3 _S639 = 1.0f - specular_3;
    surface_10.diffuseColor_0 = surface_10.diffuseColor_0 * _S639;
    surface_10.diffuseTransmissionColor_0 = surface_10.diffuseTransmissionColor_0 * _S639;
    return;
}

static float3 gTracedHitPoint_0;

uint3 GiLevelVoxels_0(uint3 size_7, uint level_5)
{
    return max((size_7 + (1U << level_5) - 1U) >> level_5, uint3((int3)int(1)));
}

uint3 GiLevelSize_0(GiData_0 gi_16, uint level_6)
{
    return GiLevelVoxels_0(gi_16.volumeSize_0.xyz, level_6);
}

uint2 TracedLightRange_0(float3 position_41, out bool cells_0)
{
    uint frameIndex_9 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_17 = GiClip_0(0U);
    bool _S640 = (gi_17.enabled_1) != 0U;
    cells_0 = _S640;
    if(!_S640)
    {
        return uint2(0U, gPushConstants_0.lightCount_0);
    }
    uint clipIt_4 = 0U;
    for(;;)
    {
        uint _S641 = clipIt_4 + 1U;
        if(_S641 < (gi_17.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_4);
        if(all((abs(position_41 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_4 = _S641;
    }
    GiData_0 gi_18 = GiClip_0(clipIt_4);
    float3 _S642 = float3(GiLevelSize_0(gi_18, 0U));
    uint3 _S643 = min(uint3(clamp((position_41 - gi_18.volumeOrigin_0.xyz) / gi_18.volumeOrigin_0.w, (float3)0.0f, _S642 - 0.0010000000474974513f) / _S642 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_9].Load(gi_18.lightCellFirst_0 + (_S643.z * 16U + _S643.y) * 16U + _S643.x);
}

float ShadowOccluder_0(float3 origin_16, float3 direction_28, float tmax_7, bool moving_4)
{
    BvhHit_0 _S644 = BvhTraceScene_0(origin_16, direction_28, tmax_7, true, moving_4);
    float _S645;
    if(BvhHitSomething_0(_S644))
    {
        _S645 = _S644.t_0;
    }
    else
    {
        _S645 = -1.0f;
    }
    return _S645;
}

float DistributionGgxAnisotropic_0(float nDotH_0, float tDotH_0, float bDotH_0, float alphaT_0, float alphaB_0)
{
    float a2_0 = alphaT_0 * alphaB_0;
    float3 f_4 = float3(alphaB_0 * tDotH_0, alphaT_0 * bDotH_0, a2_0 * nDotH_0);
    float w2_0 = a2_0 / dot(f_4, f_4);
    return a2_0 * w2_0 * w2_0 / 3.1415927410125732f;
}

float VisibilityGgxAnisotropic_0(float nDotL_3, float nDotV_2, float tDotV_0, float bDotV_0, float tDotL_0, float bDotL_0, float alphaT_1, float alphaB_1)
{
    float sum_1 = nDotL_3 * length(float3(alphaT_1 * tDotV_0, alphaB_1 * bDotV_0, nDotV_2)) + nDotV_2 * length(float3(alphaT_1 * tDotL_0, alphaB_1 * bDotL_0, nDotL_3));
    float _S646;
    if(sum_1 > 0.0f)
    {
        _S646 = 0.5f / sum_1;
    }
    else
    {
        _S646 = 0.0f;
    }
    return _S646;
}

float DistributionGgx_0(float nDotH_1, float alpha_4)
{
    float alpha2_0 = alpha_4 * alpha_4;
    float d_9 = nDotH_1 * nDotH_1 * (alpha2_0 - 1.0f) + 1.0f;
    return alpha2_0 / (3.1415927410125732f * d_9 * d_9);
}

float VisibilitySmithGgxCorrelated_0(float nDotL_4, float nDotV_3, float alpha_5)
{
    float alpha2_1 = alpha_5 * alpha_5;
    float _S647 = 1.0f - alpha2_1;
    float sum_2 = nDotL_4 * sqrt(nDotV_3 * nDotV_3 * _S647 + alpha2_1) + nDotV_3 * sqrt(nDotL_4 * nDotL_4 * _S647 + alpha2_1);
    float _S648;
    if(sum_2 > 0.0f)
    {
        _S648 = 0.5f / sum_2;
    }
    else
    {
        _S648 = 0.0f;
    }
    return _S648;
}

float3 BaseLobe_0(Surface_0 surface_11, float3 view_40, float3 toLight_10, float nDotL_5)
{
    float _S649 = surface_11.roughness_9;
    float _S650 = max(_S649 * _S649, 0.0010000000474974513f);
    float _S651 = max(dot(surface_11.normal_28, view_40), 9.9999997473787516e-05f);
    float3 halfway_0 = normalize(toLight_10 + view_40);
    float nDotH_2 = saturate(dot(surface_11.normal_28, halfway_0));
    float3 fresnel_0 = lerp(FresnelSchlick_0(surface_11.f0_4, surface_11.f90_3, saturate(dot(view_40, halfway_0))), surface_11.iridescenceFresnel_0, (float3)surface_11.iridescence_1);
    float3 diffuse_2 = (1.0f - surface_11.diffuseTransmission_1) * surface_11.diffuseColor_0 / 3.1415927410125732f;
    float3 specular_4;
    if((surface_11.anisotropy_1) > 0.0f)
    {
        float alphaT_2 = lerp(_S650, 1.0f, surface_11.anisotropy_1 * surface_11.anisotropy_1);
        specular_4 = fresnel_0 * DistributionGgxAnisotropic_0(nDotH_2, dot(surface_11.anisotropyT_0, halfway_0), dot(surface_11.anisotropyB_0, halfway_0), alphaT_2, _S650) * VisibilityGgxAnisotropic_0(nDotL_5, _S651, dot(surface_11.anisotropyT_0, view_40), dot(surface_11.anisotropyB_0, view_40), dot(surface_11.anisotropyT_0, toLight_10), dot(surface_11.anisotropyB_0, toLight_10), alphaT_2, _S650);
    }
    else
    {
        specular_4 = fresnel_0 * DistributionGgx_0(nDotH_2, _S650) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S651, _S650);
    }
    return diffuse_2 + specular_4 * SpecularEnergyCompensation_0(surface_11.f0_4, EnvironmentBrdfTerms_0(surface_11.roughness_9, _S651));
}

bool EmitterCausticsTraced_0()
{
    return (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).causticPhotonCount_0) > 0U;
}

float3 EmitterCausticsAt_0(int2 pixel_8)
{
    if(!EmitterCausticsTraced_0())
    {
        return (float3)0.0f;
    }
    return gSetGlobalTextures_gTextures_0[106U].Load(int3(pixel_8, int(0))).xyz;
}

float3 TracedEmitterSeen_0(float3 position_42, float3 normal_42, out bool hidden_2)
{
    hidden_2 = false;
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    StructuredBuffer<ViewData_0 > _S652 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S653 = gShadingViewId_0;
    float4 clip_21 = mul(_S652[_S653].viewProjection_0, float4(position_42, 1.0f));
    float _S654 = clip_21.w;
    if(_S654 <= 0.0f)
    {
        return (float3)-1.0f;
    }
    float2 _S655 = _S652[_S653].viewport_0.zw;
    float2 _S656 = _S652[_S653].viewport_0.xy;
    float2 at_7 = (clip_21.xy / _S654 * 0.5f + 0.5f) * _S655 + _S656;
    bool _S657;
    if(any(at_7 < _S656))
    {
        _S657 = true;
    }
    else
    {
        _S657 = any(at_7 >= (_S656 + _S655));
    }
    if(_S657)
    {
        return (float3)-1.0f;
    }
    int2 _S658 = int2(at_7);
    uint current_0 = (data_0.frame_0) & 1U;
    int3 _S659 = int3(_S658, int(0));
    float2 seen_6 = gSetGlobalTextures_gTextures_0[69U + current_0].Load(_S659).xy;
    float expected_1 = distance(_S652[_S653].eyePosition_0.xyz, position_42);
    float _S660 = seen_6.x;
    if(_S660 < 0.0f)
    {
        _S657 = true;
    }
    else
    {
        _S657 = (abs(_S660 - expected_1)) > (0.0099999997764825821f * expected_1);
    }
    if(_S657)
    {
        _S657 = true;
    }
    else
    {
        _S657 = (dot(EmitterUnpackNormal_0(seen_6.y), normal_42)) < 0.89999997615814209f;
    }
    hidden_2 = _S657;
    if(_S657)
    {
        return (float3)-1.0f;
    }
    float4 light_16 = gSetGlobalTextures_gTextures_0[46U + current_0].Load(_S659);
    float3 _S661;
    if((light_16.w) >= 0.0f)
    {
        _S661 = light_16.xyz + EmitterCausticsAt_0(_S658);
    }
    else
    {
        _S661 = (float3)-1.0f;
    }
    return _S661;
}

bool GiKeptInside_0(uint2 kept_7)
{
    return ((kept_7.y) & 16777215U) == 16777215U;
}

float3 TracedEmitterKeptIn_0(GiClipView_0 clip_22, bool moves_1, float3 position_43, float3 normal_43, float3 geometryNormal_9, out float weights_2)
{
    uint3 _S662 = clip_22.volumeSize_1.xyz;
    float3 along_2 = abs(geometryNormal_9);
    float _S663 = along_2.x;
    float _S664 = along_2.y;
    bool _S665;
    if(_S663 >= _S664)
    {
        _S665 = _S663 >= (along_2.z);
    }
    else
    {
        _S665 = false;
    }
    int _S666 = int(_S665);
    if(_S664 > _S663)
    {
        _S665 = _S664 >= (along_2.z);
    }
    else
    {
        _S665 = false;
    }
    int _S667 = int(_S665);
    float _S668 = along_2.z;
    if(_S668 > _S663)
    {
        _S665 = _S668 > _S664;
    }
    else
    {
        _S665 = false;
    }
    int _S669 = int(_S665);
    int3 axis_3 = int3(_S666, _S667, _S669);
    int3 _S670 = axis_3 * sign(geometryNormal_9);
    int3 acrossA_0;
    if(_S666 != int(0))
    {
        acrossA_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossA_0 = int3(int(1), int(0), int(0));
    }
    int3 acrossB_0;
    if(_S669 != int(0))
    {
        acrossB_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossB_0 = int3(int(0), int(0), int(1));
    }
    float3 coordinate_9 = (position_43 - clip_22.volumeOrigin_1.xyz) / clip_22.volumeOrigin_1.w - geometryNormal_9 * 0.05000000074505806f;
    float3 tap_3 = coordinate_9 - 0.5f;
    float3 _S671 = floor(tap_3);
    int3 _S672 = int3(_S671) * (int(1) - axis_3) + int3(floor(coordinate_9)) * axis_3;
    float3 _S673 = tap_3 - _S671;
    float _S674 = dot(_S673, float3(acrossA_0));
    float _S675 = dot(_S673, float3(acrossB_0));
    float3 _S676 = (float3)0.0f;
    weights_2 = 0.0f;
    uint columnIt_0 = 0U;
    float3 light_17 = _S676;
    for(;;)
    {
        if(columnIt_0 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S677 = columnIt_0 & 1U;
        float _S678;
        if(_S677 != 0U)
        {
            _S678 = _S674;
        }
        else
        {
            _S678 = 1.0f - _S674;
        }
        float _S679;
        if((columnIt_0 & 2U) != 0U)
        {
            _S679 = _S675;
        }
        else
        {
            _S679 = 1.0f - _S675;
        }
        float weight_5 = _S678 * _S679;
        float3 light_18;
        if(weight_5 <= 0.0f)
        {
            light_18 = light_17;
            columnIt_0 = columnIt_0 + 1U;
            light_17 = light_18;
            continue;
        }
        int3 _S680 = _S672 + acrossA_0 * int(_S677) + acrossB_0 * int(columnIt_0 >> int(1));
        uint tryIt_0 = 0U;
        int3 at_8 = _S680;
        for(;;)
        {
            if(tryIt_0 < 2U)
            {
            }
            else
            {
                light_18 = light_17;
                break;
            }
            if(any(at_8 < int(0)))
            {
                _S665 = true;
            }
            else
            {
                _S665 = any(at_8 >= int3(_S662));
            }
            if(_S665)
            {
                int3 at_9 = at_8 + _S670;
                tryIt_0 = tryIt_0 + 1U;
                at_8 = at_9;
                continue;
            }
            uint index_10 = clip_22.voxelFirst_1 + GiVoxelIndex_0(uint3(at_8), _S662);
            GiVoxel_0 voxel_17 = gSetModelInstances_gGiVoxels_0[index_10];
            bool _S681;
            if(((gSetModelInstances_gGiVoxels_0[index_10].albedo_0) >> int(24)) == 0U)
            {
                _S681 = true;
            }
            else
            {
                _S681 = (dot(GiVoxelNormal_0(voxel_17.normal_0), geometryNormal_9)) < 0.5f;
            }
            if(_S681)
            {
                int3 at_9 = at_8 + _S670;
                tryIt_0 = tryIt_0 + 1U;
                at_8 = at_9;
                continue;
            }
            bool still_0;
            if(moves_1)
            {
                GiVoxel_0 kept_8 = gSetModelInstances_gGiStaticVoxels_0[index_10];
                if((gSetModelInstances_gGiStaticVoxels_0[index_10].albedo_0) == (voxel_17.albedo_0))
                {
                    still_0 = (kept_8.normal_0) == (voxel_17.normal_0);
                }
                else
                {
                    still_0 = false;
                }
            }
            else
            {
                still_0 = true;
            }
            uint2 kept_9 = gSetModelInstances_gGiKept_0[index_10];
            bool _S682;
            if(still_0)
            {
                _S682 = !GiKeptInside_0(kept_9);
            }
            else
            {
                _S682 = false;
            }
            if(_S682)
            {
                float3 light_19 = light_17 + weight_5 * GiKeptIrradiance_0(kept_9, normal_43);
                weights_2 = weights_2 + weight_5;
                light_18 = light_19;
            }
            else
            {
                light_18 = light_17;
            }
            break;
        }
        columnIt_0 = columnIt_0 + 1U;
        light_17 = light_18;
    }
    if(weights_2 > 0.0f)
    {
        light_17 = light_17 / (weights_2 * 3.1415927410125732f);
    }
    else
    {
        light_17 = _S676;
    }
    return light_17;
}

float3 TracedEmitterKept_0(float3 position_44, float3 normal_44, float3 geometryNormal_10, out bool found_3)
{
    found_3 = false;
    GiData_0 gi_19 = GiClip_0(0U);
    if((gi_19.enabled_1) == 0U)
    {
        return (float3)0.0f;
    }
    bool _S683 = (gi_19.moving_0) != 0U;
    float3 _S684 = (float3)0.0f;
    uint clipIt_5 = 0U;
    float remaining_2 = 1.0f;
    float3 light_20 = _S684;
    float covered_2 = 0.0f;
    for(;;)
    {
        bool _S685;
        if(clipIt_5 < (gi_19.clipCount_0))
        {
            _S685 = remaining_2 > 0.0f;
        }
        else
        {
            _S685 = false;
        }
        if(_S685)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_23 = GiClipViewAt_0(clipIt_5);
        float weight_6 = GiClipWeight_0(clip_23, position_44);
        if(weight_6 <= 0.0f)
        {
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float share_7 = remaining_2 * weight_6;
        float remaining_3 = remaining_2 - share_7;
        float weights_3;
        float3 kept_10 = TracedEmitterKeptIn_0(clip_23, _S683, position_44, normal_44, geometryNormal_10, weights_3);
        if(weights_3 <= 0.0f)
        {
            remaining_2 = remaining_3;
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float3 light_21 = light_20 + share_7 * kept_10;
        float covered_3 = covered_2 + share_7;
        remaining_2 = remaining_3;
        light_20 = light_21;
        covered_2 = covered_3;
        clipIt_5 = clipIt_5 + 1U;
    }
    bool _S686 = covered_2 > 0.0f;
    found_3 = _S686;
    if(_S686)
    {
        light_20 = light_20 / covered_2;
    }
    else
    {
        light_20 = _S684;
    }
    return light_20;
}

uint GiWorldBucket_0(float3 normal_45)
{
    if((dot(normal_45, normal_45)) < 0.5f)
    {
        return 6U;
    }
    float3 extent_1 = abs(normal_45);
    float _S687 = extent_1.x;
    float _S688 = extent_1.y;
    bool _S689;
    if(_S687 >= _S688)
    {
        _S689 = _S687 >= (extent_1.z);
    }
    else
    {
        _S689 = false;
    }
    uint axis_4;
    if(_S689)
    {
        axis_4 = 0U;
    }
    else
    {
        if(_S688 >= (extent_1.z))
        {
            axis_4 = 1U;
        }
        else
        {
            axis_4 = 2U;
        }
    }
    uint _S690 = axis_4 * 2U;
    if((normal_45[axis_4]) < 0.0f)
    {
        axis_4 = 1U;
    }
    else
    {
        axis_4 = 0U;
    }
    return _S690 + axis_4;
}

float3 ViewRay_1(uint _S691, int _S692, float2 _S693)
{
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S691][_S692].inverseViewProjection_0, float4(_S693, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S691][_S692].inverseViewProjection_0, float4(_S693, 0.0f, 1.0f));
    return normalize(farPoint_1.xyz * nearPoint_1.w - nearPoint_1.xyz * farPoint_1.w);
}

int EmitterCausticCellLevel_0(float3 position_45, float3 normal_46)
{
    float3 toEye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz - position_45;
    float _S694 = max(length(toEye_0), 1.00000000317107685e-30f);
    return clamp(int(round(log2(max(_S694 * length(ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(0.0f, 0.0f)) - ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(2.0f / gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].viewport_0.z, 0.0f))) * 2.0f * rsqrt(max(abs(dot(normal_46, toEye_0 / _S694)), 0.0625f)), 1.00000000317107685e-30f)))), int(-120), int(120));
}

uint GiWorldMix_0(uint h_3)
{
    uint _S695 = (h_3 ^ (h_3 >> int(16))) * 2146121005U;
    uint _S696 = (_S695 ^ (_S695 >> int(15))) * 2221713035U;
    return _S696 ^ (_S696 >> int(16));
}

uint EmitterCausticCellHash_0(int3 place_7, int level_7, uint bucket_0)
{
    return GiWorldMix_0((uint(place_7.x) * 73856093U) ^ (GiWorldMix_0((uint(place_7.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_7.z) * 83492791U) ^ (uint(level_7 + int(128)) << int(3))) ^ bucket_0)))));
}

uint EmitterCausticCellKey_0(int3 place_8, int level_8, uint bucket_1)
{
    return (GiWorldMix_0((uint(place_8.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_8.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_8.y) * 2654435761U) ^ (uint(level_8 + int(128)) << int(3))) ^ bucket_1) ^ 2769414579U)))))) | 1U;
}

uint EmitterCausticCellWord_0(uint cell_1, uint word_2)
{
    return cell_1 * 8U + word_2;
}

uint EmitterCausticCellFind_0(int3 place_9, int level_9, uint bucket_2, bool insert_0, out bool made_0)
{
    uint stalestAge_0;
    bool _S697;
    made_0 = false;
    EmitterData_0 data_1 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint _S698 = data_1.causticCellCount_0 - 1U;
    uint _S699 = EmitterCausticCellHash_0(place_9, level_9, bucket_2);
    uint key_0 = EmitterCausticCellKey_0(place_9, level_9, bucket_2);
    uint stalestAge_1 = 0U;
    uint stalest_0 = 4294967295U;
    uint stalestStamp_0 = 0U;
    uint probeIt_0 = 0U;
    for(;;)
    {
        if(probeIt_0 < 16U)
        {
        }
        else
        {
            break;
        }
        uint index_11 = (_S699 + probeIt_0) & _S698;
        uint keyWord_0 = EmitterCausticCellWord_0(index_11, 0U);
        uint found_4 = gSetModelInstances_gEmitterCausticCells_0[keyWord_0];
        if(gSetModelInstances_gEmitterCausticCells_0[keyWord_0] == key_0)
        {
            return index_11;
        }
        if(found_4 == 0U)
        {
            if(!insert_0)
            {
                return 4294967295U;
            }
            uint previous_0;
            InterlockedCompareExchange(gSetModelInstances_gEmitterCausticCells_0[keyWord_0], 0U, key_0, previous_0);
            bool _S700 = previous_0 == 0U;
            made_0 = _S700;
            if(_S700)
            {
                _S697 = true;
            }
            else
            {
                _S697 = previous_0 == key_0;
            }
            if(_S697)
            {
                return index_11;
            }
            probeIt_0 = probeIt_0 + 1U;
            continue;
        }
        uint stamp_0 = gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_11, 1U)];
        uint age_0 = data_1.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_11, 1U)];
        if(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_11, 1U)] != 0U)
        {
            _S697 = age_0 > stalestAge_1;
        }
        else
        {
            _S697 = false;
        }
        bool _S701;
        if(_S697)
        {
            _S701 = age_0 > 64U;
        }
        else
        {
            _S701 = false;
        }
        uint stalest_1;
        uint stalestStamp_1;
        if(_S701)
        {
            stalestAge_0 = age_0;
            stalest_1 = index_11;
            stalestStamp_1 = stamp_0;
        }
        else
        {
            stalestAge_0 = stalestAge_1;
            stalest_1 = stalest_0;
            stalestStamp_1 = stalestStamp_0;
        }
        stalestAge_1 = stalestAge_0;
        stalest_0 = stalest_1;
        stalestStamp_0 = stalestStamp_1;
        probeIt_0 = probeIt_0 + 1U;
    }
    if(!insert_0)
    {
        _S697 = true;
    }
    else
    {
        _S697 = stalest_0 == 4294967295U;
    }
    if(_S697)
    {
        return 4294967295U;
    }
    uint previous_1;
    InterlockedCompareExchange(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(stalest_0, 1U)], stalestStamp_0, data_1.frame_0, previous_1);
    if(previous_1 != stalestStamp_0)
    {
        return 4294967295U;
    }
    gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(stalest_0, 0U)] = key_0;
    stalestAge_0 = 2U;
    for(;;)
    {
        if(stalestAge_0 < 8U)
        {
        }
        else
        {
            break;
        }
        gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(stalest_0, stalestAge_0)] = 0U;
        stalestAge_0 = stalestAge_0 + 1U;
    }
    made_0 = true;
    return stalest_0;
}

float3 EmitterCausticLevelLight_0(float3 position_46, uint bucket_3, int level_10, bool touch_0, out float weights_4, out float photons_0)
{
    EmitterData_0 data_2 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    float side_0 = (exp2((float(level_10))));
    float3 at_10 = position_46 / side_0 + 0.38196602463722229f - 0.5f;
    int3 _S702 = int3(floor(at_10));
    float3 _S703 = at_10 - float3(_S702);
    float3 _S704 = (float3)0.0f;
    weights_4 = 0.0f;
    photons_0 = 0.0f;
    uint cornerIt_6 = 0U;
    float3 total_4 = _S704;
    for(;;)
    {
        if(cornerIt_6 < 8U)
        {
        }
        else
        {
            break;
        }
        int _S705 = int(cornerIt_6 & 1U);
        int _S706 = int((cornerIt_6 >> 1U) & 1U);
        int _S707 = int(cornerIt_6 >> 2U);
        bool made_1;
        uint cell_2 = EmitterCausticCellFind_0(_S702 + int3(_S705, _S706, _S707), level_10, bucket_3, false, made_1);
        if(cell_2 == 4294967295U)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        uint age_1 = data_2.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_2, 2U)];
        float area_0 = asfloat(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_2, 7U)]);
        bool _S708;
        if(age_1 == 0U)
        {
            _S708 = true;
        }
        else
        {
            _S708 = !(area_0 > 0.0f);
        }
        if(_S708)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        if(touch_0)
        {
            uint stampWord_0 = EmitterCausticCellWord_0(cell_2, 1U);
            if(gSetModelInstances_gEmitterCausticCells_0[stampWord_0] != (data_2.frame_0))
            {
                gSetModelInstances_gEmitterCausticCells_0[stampWord_0] = data_2.frame_0;
            }
        }
        float count_6 = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_2, 3U)]);
        float _S709;
        if(_S705 != int(0))
        {
            _S709 = _S703.x;
        }
        else
        {
            _S709 = 1.0f - _S703.x;
        }
        float _S710;
        if(_S706 != int(0))
        {
            _S710 = _S703.y;
        }
        else
        {
            _S710 = 1.0f - _S703.y;
        }
        float _S711 = _S709 * _S710;
        float _S712;
        if(_S707 != int(0))
        {
            _S712 = _S703.z;
        }
        else
        {
            _S712 = 1.0f - _S703.z;
        }
        float _S713 = float(age_1);
        float w_1 = _S711 * _S712 * saturate(max(_S713 / 32.0f, count_6 / 16.0f));
        float3 sums_0 = _S704;
        uint channel_0 = 0U;
        for(;;)
        {
            if(channel_0 < 3U)
            {
            }
            else
            {
                break;
            }
            sums_0[channel_0] = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_2, 4U + channel_0)]);
            channel_0 = channel_0 + 1U;
        }
        float3 total_5 = total_4 + sums_0 * (w_1 * side_0 * side_0 / (area_0 * _S713));
        weights_4 = weights_4 + w_1;
        photons_0 = photons_0 + w_1 * count_6;
        total_4 = total_5;
        cornerIt_6 = cornerIt_6 + 1U;
    }
    if(weights_4 < 9.9999997473787516e-05f)
    {
        weights_4 = 0.0f;
        photons_0 = 0.0f;
        return _S704;
    }
    photons_0 = photons_0 / weights_4;
    return total_4 / (weights_4 * max(data_2.causticUnit_0, 1.00000000317107685e-30f));
}

float3 EmitterCausticCellLight_0(float3 position_47, float3 normal_47, bool touch_1, int finest_0)
{
    uint _S714 = GiWorldBucket_0(normal_47);
    int _S715 = EmitterCausticCellLevel_0(position_47, normal_47);
    float3 _S716 = (float3)0.0f;
    bool any_2 = false;
    float3 light_22 = _S716;
    int levelIt_0 = int(2);
    int missed_0 = int(0);
    for(;;)
    {
        if(levelIt_0 >= finest_0)
        {
        }
        else
        {
            break;
        }
        float weights_5;
        float photons_1;
        float3 here_0 = EmitterCausticLevelLight_0(position_47, _S714, _S715 + levelIt_0, touch_1, weights_5, photons_1);
        if(weights_5 <= 0.0f)
        {
            int missed_1 = missed_0 + int(1);
            bool _S717;
            if(missed_1 >= int(2))
            {
                _S717 = !any_2;
            }
            else
            {
                _S717 = false;
            }
            if(_S717)
            {
                break;
            }
            missed_0 = missed_1;
            levelIt_0 = levelIt_0 - int(1);
            continue;
        }
        float3 _S718;
        if(any_2)
        {
            _S718 = lerp(light_22, here_0, (float3)saturate((photons_1 - 8.0f) / 40.0f));
        }
        else
        {
            _S718 = here_0;
        }
        any_2 = true;
        light_22 = _S718;
        levelIt_0 = levelIt_0 - int(1);
    }
    return light_22;
}

struct EmitterReservoir_0
{
    uint triangle_0;
    float2 barycentrics_3;
    float target_0;
    float weight_7;
    float count_7;
    uint age_2;
};

EmitterReservoir_0 EmitterEmpty_0()
{
    EmitterReservoir_0 reservoir_0;
    reservoir_0.triangle_0 = 4294967295U;
    reservoir_0.barycentrics_3 = (float2)0.0f;
    reservoir_0.target_0 = 0.0f;
    reservoir_0.weight_7 = 0.0f;
    reservoir_0.count_7 = 0.0f;
    reservoir_0.age_2 = 0U;
    return reservoir_0;
}

float EmitterCosineLess_0(float sinA_0, float cosA_0, float sinB_0, float cosB_0)
{
    float _S719;
    if(cosA_0 > cosB_0)
    {
        _S719 = 1.0f;
    }
    else
    {
        _S719 = cosA_0 * cosB_0 + sinA_0 * sinB_0;
    }
    return _S719;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{
    float _S720;
    if(cosA_1 > cosB_1)
    {
        _S720 = 0.0f;
    }
    else
    {
        _S720 = sinA_1 * cosB_1 - cosA_1 * sinB_1;
    }
    return _S720;
}

float EmitterImportance_0(EmitterNode_0 node_0, float3 position_48, float3 normal_48)
{
    float3 _S721 = node_0.low_0.xyz;
    float3 _S722 = node_0.high_0.xyz;
    float3 offset_4 = position_48 - (_S721 + _S722) * 0.5f;
    float distance2_0 = dot(offset_4, offset_4);
    float3 extent_2 = (_S722 - _S721) * 0.5f;
    float radius2_0 = dot(extent_2, extent_2);
    float3 toSurface_0 = offset_4 * rsqrt(max(distance2_0, 1.00000000317107685e-30f));
    float cosBox_0;
    if(distance2_0 > radius2_0)
    {
        cosBox_0 = sqrt(max(1.0f - radius2_0 / distance2_0, 0.0f));
    }
    else
    {
        cosBox_0 = -1.0f;
    }
    float sinBox_0 = sqrt(max(1.0f - cosBox_0 * cosBox_0, 0.0f));
    float cosCone_0 = node_0.high_0.w;
    float sinCone_0 = sqrt(max(1.0f - cosCone_0 * cosCone_0, 0.0f));
    float cosAxis_0 = dot(node_0.axis_0.xyz, toSurface_0);
    float cosAxis_1;
    if(((asuint(node_0.axis_0.w)) & 1073741824U) != 0U)
    {
        cosAxis_1 = abs(cosAxis_0);
    }
    else
    {
        cosAxis_1 = cosAxis_0;
    }
    float sinAxis_0 = sqrt(max(1.0f - cosAxis_1 * cosAxis_1, 0.0f));
    float cosEmitted_0 = EmitterCosineLess_0(EmitterSineLess_0(sinAxis_0, cosAxis_1, sinCone_0, cosCone_0), EmitterCosineLess_0(sinAxis_0, cosAxis_1, sinCone_0, cosCone_0), sinBox_0, cosBox_0);
    if(cosEmitted_0 <= 0.0f)
    {
        return 0.0f;
    }
    float cosIncident_0 = - dot(normal_48, toSurface_0);
    float sinIncident_0 = sqrt(max(1.0f - cosIncident_0 * cosIncident_0, 0.0f));
    float cosReceived_0;
    if((dot(normal_48, normal_48)) > 0.5f)
    {
        cosReceived_0 = EmitterCosineLess_0(sinIncident_0, cosIncident_0, sinBox_0, cosBox_0);
    }
    else
    {
        cosReceived_0 = 1.0f;
    }
    if(cosReceived_0 <= 0.0f)
    {
        return 0.0f;
    }
    return node_0.low_0.w * cosEmitted_0 * cosReceived_0 / max(distance2_0, radius2_0);
}

uint EmitterPickBy_0(inout EmitterRandom_0 random_5, bool one_0, float number_0, float3 position_49, float3 normal_49, out float probability_0)
{
    probability_0 = 1.0f;
    uint node_1 = 0U;
    float u_4 = number_0;
    uint depthIt_0 = 0U;
    for(;;)
    {
        if(depthIt_0 < 64U)
        {
        }
        else
        {
            break;
        }
        uint bits_2 = asuint(gSetGlobalBuffers_gEmitterTree_0.Load(node_1).axis_0.w);
        if((bits_2 & 2147483648U) != 0U)
        {
            return bits_2 & 1073741823U;
        }
        uint second_0 = bits_2 & 1073741823U;
        uint _S723 = node_1 + 1U;
        float first_8 = EmitterImportance_0(gSetGlobalBuffers_gEmitterTree_0.Load(_S723), position_49, normal_49);
        float _S724 = first_8 + EmitterImportance_0(gSetGlobalBuffers_gEmitterTree_0.Load(second_0), position_49, normal_49);
        if(!(_S724 > 0.0f))
        {
            break;
        }
        float share_8 = first_8 / _S724;
        float u_5;
        if(!one_0)
        {
            float _S725 = EmitterRandom_Next_0(random_5);
            u_5 = _S725;
        }
        else
        {
            u_5 = u_4;
        }
        float u_6;
        if(u_5 < share_8)
        {
            probability_0 = probability_0 * share_8;
            u_6 = u_5 / share_8;
            node_1 = _S723;
        }
        else
        {
            float _S726 = 1.0f - share_8;
            probability_0 = probability_0 * _S726;
            u_6 = (u_5 - share_8) / _S726;
            node_1 = second_0;
        }
        float _S727 = min(u_6, 0.99999994039535522f);
        uint _S728 = depthIt_0 + 1U;
        u_4 = _S727;
        depthIt_0 = _S728;
    }
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_6, float3 position_50, float3 normal_50, out float probability_1)
{
    uint _S729 = EmitterPickBy_0(random_6, false, 0.0f, position_50, normal_50, probability_1);
    return _S729;
}

float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_7)
{
    float _S730 = EmitterRandom_Next_0(random_7);
    float _S731 = EmitterRandom_Next_0(random_7);
    float2 u_7 = float2(_S730, _S731);
    float2 _S732;
    if((_S730 + _S731) > 1.0f)
    {
        _S732 = 1.0f - u_7;
    }
    else
    {
        _S732 = u_7;
    }
    return _S732;
}

struct EmitterPoint_0
{
    float3 position_51;
    float3 normal_51;
    float3 emission_7;
    float area_1;
    bool doubleSided_0;
};

EmitterPoint_0 EmitterPointAt_0(uint triangle_1, float2 barycentrics_4)
{
    EmitterTriangle_0 emitter_0 = gSetGlobalBuffers_gEmitters_0.Load(triangle_1);
    EmitterPoint_0 point_7;
    float3 _S733 = emitter_0.edge1_0.xyz;
    float3 _S734 = emitter_0.edge2_0.xyz;
    point_7.position_51 = emitter_0.corner_0.xyz + _S733 * barycentrics_4.x + _S734 * barycentrics_4.y;
    float3 across_2 = cross(_S733, _S734);
    float _S735 = max(length(across_2), 1.00000000317107685e-30f);
    point_7.normal_51 = across_2 / _S735;
    point_7.area_1 = 0.5f * _S735;
    uint flags_6 = asuint(emitter_0.edge2_0.w);
    point_7.doubleSided_0 = (flags_6 & 1U) != 0U;
    uint _S736 = asuint(emitter_0.corner_0.w);
    float3 _S737 = gSetMaterial_gMaterialData_0[_S736].emissive_0.xyz;
    point_7.emission_7 = _S737;
    bool _S738;
    if(any(_S737 > 0.0f))
    {
        _S738 = ((gSetMaterial_gMaterialData_0[_S736].flags_0) & 8U) != 0U;
    }
    else
    {
        _S738 = false;
    }
    if(_S738)
    {
        uint first_9 = asuint(emitter_0.edge1_0.w);
        float2 weights_6;
        if((flags_6 & 2U) != 0U)
        {
            weights_6 = barycentrics_4.yx;
        }
        else
        {
            weights_6 = barycentrics_4;
        }
        float _S739 = weights_6.x;
        float _S740 = weights_6.y;
        TextureView_0 view_41 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S736].emissiveView_0);
        float4 _S741 = SampleViewLevel_0(view_41, ViewTexCoord_0(view_41, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_9)).texCoord01_0 * (1.0f - _S739 - _S740) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_9 + 1U)).texCoord01_0 * _S739 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_9 + 2U)).texCoord01_0 * _S740), 3.0f);
        point_7.emission_7 = point_7.emission_7 * EmissiveTexel_0(_S741.xyz);
    }
    return point_7;
}

float EmitterLuminance_0(float3 color_15)
{
    return dot(color_15, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f));
}

float EmitterGeometry_0(float3 position_52, float3 normal_52, EmitterPoint_0 point_8, float nearest2_0, out float3 toPoint_0, out float distance_7)
{
    float3 offset_5 = point_8.position_51 - position_52;
    float distance2_1 = dot(offset_5, offset_5);
    float _S742 = sqrt(distance2_1);
    distance_7 = _S742;
    toPoint_0 = offset_5 / max(_S742, 1.00000000317107685e-30f);
    float cosine_4;
    if((dot(normal_52, normal_52)) > 0.5f)
    {
        cosine_4 = dot(normal_52, toPoint_0);
    }
    else
    {
        cosine_4 = 1.0f;
    }
    float emitted_0 = - dot(point_8.normal_51, toPoint_0);
    float emitted_1;
    if(point_8.doubleSided_0)
    {
        emitted_1 = abs(emitted_0);
    }
    else
    {
        emitted_1 = emitted_0;
    }
    return max(cosine_4, 0.0f) * max(emitted_1, 0.0f) / max(distance2_1, nearest2_0);
}

float EmitterTarget_0(float3 position_53, float3 normal_53, EmitterPoint_0 point_9, float nearest2_1)
{
    float3 toPoint_1;
    float distance_8;
    return EmitterLuminance_0(point_9.emission_7) * EmitterGeometry_0(position_53, normal_53, point_9, nearest2_1, toPoint_1, distance_8);
}

bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_2, float2 at_11, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_8)
{
    this_1.weight_7 = this_1.weight_7 + candidateWeight_0;
    bool _S743;
    if(candidateWeight_0 > 0.0f)
    {
        float _S744 = EmitterRandom_Next_0(random_8);
        _S743 = (_S744 * this_1.weight_7) < candidateWeight_0;
    }
    else
    {
        _S743 = false;
    }
    if(!_S743)
    {
        return false;
    }
    this_1.triangle_0 = candidate_2;
    this_1.barycentrics_3 = at_11;
    this_1.target_0 = candidateTarget_0;
    this_1.age_2 = 0U;
    return true;
}

void EmitterReservoir_Finish_0(inout EmitterReservoir_0 this_2)
{
    bool _S745;
    if((this_2.triangle_0) != 4294967295U)
    {
        _S745 = (this_2.target_0) > 0.0f;
    }
    else
    {
        _S745 = false;
    }
    if(_S745)
    {
        _S745 = (this_2.count_7) > 0.0f;
    }
    else
    {
        _S745 = false;
    }
    float _S746;
    if(_S745)
    {
        _S746 = this_2.weight_7 / (this_2.count_7 * this_2.target_0);
    }
    else
    {
        _S746 = 0.0f;
    }
    this_2.weight_7 = _S746;
    if(_S746 <= 0.0f)
    {
        this_2.triangle_0 = 4294967295U;
    }
    return;
}

EmitterReservoir_0 EmitterCandidates_0(float3 position_54, float3 normal_54, uint count_8, float nearest2_2, inout EmitterRandom_0 random_9)
{
    EmitterReservoir_0 reservoir_1 = EmitterEmpty_0();
    uint candidateIt_2 = 0U;
    for(;;)
    {
        if(candidateIt_2 < count_8)
        {
        }
        else
        {
            break;
        }
        float probability_2;
        uint triangle_2 = EmitterPick_0(random_9, position_54, normal_54, probability_2);
        float2 barycentrics_5 = EmitterBarycentrics_0(random_9);
        if(triangle_2 == 4294967295U)
        {
            candidateIt_2 = candidateIt_2 + 1U;
            continue;
        }
        EmitterPoint_0 point_10 = EmitterPointAt_0(triangle_2, barycentrics_5);
        float target_1 = EmitterTarget_0(position_54, normal_54, point_10, nearest2_2);
        bool _S747 = EmitterReservoir_Add_0(reservoir_1, triangle_2, barycentrics_5, target_1, target_1 * point_10.area_1 / max(probability_2, 1.00000000317107685e-30f), random_9);
        candidateIt_2 = candidateIt_2 + 1U;
    }
    reservoir_1.count_7 = float(count_8);
    EmitterReservoir_Finish_0(reservoir_1);
    return reservoir_1;
}

struct EmitterGlassWalk_0
{
    bool first_10;
    bool inside_2;
    float3 farNormal_0;
    bool farFlat_0;
    float thickness_5;
};

EmitterGlassWalk_0 EmitterGlassWalkStart_0()
{
    EmitterGlassWalk_0 walk_3;
    walk_3.first_10 = true;
    walk_3.inside_2 = false;
    walk_3.farNormal_0 = (float3)0.0f;
    walk_3.farFlat_0 = false;
    walk_3.thickness_5 = 0.0f;
    return walk_3;
}

BvhHit_0 BvhTraceGlass_0(float3 origin_17, float3 direction_29, float tmax_8)
{
    BvhHit_0 _S748 = BvhTraceInstances_3(origin_17, direction_29, tmax_8, false, 4U);
    return _S748;
}

float3 GlassNormalAt_0(BvhHit_0 glass_4, uint frameIndex_10, out bool flat_1, out float radius_5)
{
    float3 _S749 = float3(1.0f - glass_4.barycentrics_0.x - glass_4.barycentrics_0.y, glass_4.barycentrics_0);
    float3 _S750 = (float3)0.0f;
    float3  normals_2[int(3)];
    float3  positions_3[int(3)];
    uint cornerIt_7 = 0U;
    float3 vertexNormal_3 = _S750;
    for(;;)
    {
        if(cornerIt_7 < 3U)
        {
        }
        else
        {
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_6 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_4.firstIndex_0 + cornerIt_7));
        normals_2[cornerIt_7] = corner_6.normal_1;
        positions_3[cornerIt_7] = corner_6.position_0;
        float3 vertexNormal_4 = vertexNormal_3 + corner_6.normal_1 * _S749[cornerIt_7];
        cornerIt_7 = cornerIt_7 + 1U;
        vertexNormal_3 = vertexNormal_4;
    }
    bool _S751 = GlassFlat_0(normals_2, positions_3, radius_5);
    bool _S752;
    if(_S751)
    {
        _S752 = true;
    }
    else
    {
        _S752 = (glass_4.normalInstance_0) == 4294967295U;
    }
    flat_1 = _S752;
    if(_S752)
    {
        radius_5 = 1.00000001504746622e+30f;
    }
    else
    {
        radius_5 = radius_5 * GlassPlacedScale_0(glass_4, frameIndex_10);
    }
    return GlassPlacedNormal_0(vertexNormal_3, glass_4, frameIndex_10);
}

bool EmitterGlassWalkStep_0(inout EmitterGlassWalk_0 walk_4, BvhHit_0 hit_14, float step_4, uint frameIndex_11)
{
    walk_4.thickness_5 = walk_4.thickness_5 + step_4;
    if(!TransmissionSolid_0(gSetMaterial_gMaterialData_0[(hit_14.flags_3) >> 8U].transmission_0.y))
    {
        return false;
    }
    bool flat_2;
    float radius_6;
    float3 normal_55 = GlassNormalAt_0(hit_14, frameIndex_11, flat_2, radius_6);
    if(hit_14.frontFace_0)
    {
        if(walk_4.inside_2)
        {
            return true;
        }
        walk_4.inside_2 = true;
        walk_4.farNormal_0 = normal_55;
        walk_4.farFlat_0 = flat_2;
        walk_4.thickness_5 = 0.0f;
    }
    else
    {
        bool slab_1;
        if(walk_4.inside_2)
        {
            if((dot(walk_4.farNormal_0, normal_55)) >= 0.99939084053039551f)
            {
                if(flat_2)
                {
                    slab_1 = true;
                }
                else
                {
                    slab_1 = (walk_4.thickness_5) <= (0.25f * radius_6);
                }
            }
            else
            {
                slab_1 = false;
            }
            if(slab_1)
            {
                slab_1 = true;
            }
            else
            {
                if(flat_2)
                {
                    slab_1 = walk_4.farFlat_0;
                }
                else
                {
                    slab_1 = false;
                }
            }
            if(!slab_1)
            {
                return true;
            }
            walk_4.inside_2 = false;
        }
        else
        {
            if(walk_4.first_10)
            {
                slab_1 = !flat_2;
            }
            else
            {
                slab_1 = false;
            }
            if(slab_1)
            {
                return true;
            }
        }
    }
    walk_4.first_10 = false;
    return false;
}

bool EmitterGatheredByGlass_0(float3 origin_18, float3 direction_30, float tmax_9)
{
    if(!EmitterCausticsTraced_0())
    {
        return false;
    }
    uint _S753 = gPushConstants_0.frameIndex_0;
    EmitterGlassWalk_0 walk_5 = EmitterGlassWalkStart_0();
    uint surfaceIt_0 = 0U;
    float3 from_8 = origin_18;
    float left_2 = tmax_9;
    for(;;)
    {
        if(surfaceIt_0 < (GlassSurfaceCount_0()))
        {
        }
        else
        {
            break;
        }
        BvhHit_0 hit_15 = BvhTraceGlass_0(from_8, direction_30, left_2);
        if(!BvhHitSomething_0(hit_15))
        {
            break;
        }
        float step_5 = hit_15.t_0 + GlassRounding_0(from_8 + direction_30 * hit_15.t_0, from_8);
        bool _S754 = EmitterGlassWalkStep_0(walk_5, hit_15, step_5, _S753);
        if(_S754)
        {
            return true;
        }
        float3 from_9 = from_8 + direction_30 * step_5;
        float left_3 = left_2 - step_5;
        if(left_3 <= 0.0f)
        {
            break;
        }
        surfaceIt_0 = surfaceIt_0 + 1U;
        from_8 = from_9;
        left_2 = left_3;
    }
    return false;
}

float3 EmitterShade_0(EmitterReservoir_0 reservoir_2, float3 position_55, float3 normal_56, float bias_4, float nearest2_3, bool moving_5, bool trace_1, bool glass_5, out bool visible_2, out bool throughGlass_0)
{
    visible_2 = false;
    throughGlass_0 = false;
    if((reservoir_2.triangle_0) == 4294967295U)
    {
        return (float3)0.0f;
    }
    EmitterPoint_0 point_11 = EmitterPointAt_0(reservoir_2.triangle_0, reservoir_2.barycentrics_3);
    float3 toPoint_2;
    float distance_9;
    float geometry_6 = EmitterGeometry_0(position_55, normal_56, point_11, nearest2_3, toPoint_2, distance_9);
    if(geometry_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 origin_19 = position_55 + normal_56 * bias_4;
    float3 direction_31 = point_11.position_51 - origin_19;
    float span_0 = sqrt(dot(direction_31, direction_31));
    bool _S755;
    if(trace_1)
    {
        float _S756 = ShadowOccluder_0(origin_19, direction_31 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, moving_5);
        _S755 = _S756 >= 0.0f;
    }
    else
    {
        _S755 = false;
    }
    if(_S755)
    {
        return (float3)0.0f;
    }
    if(trace_1)
    {
        _S755 = glass_5;
    }
    else
    {
        _S755 = false;
    }
    if(_S755)
    {
        bool _S757 = EmitterGatheredByGlass_0(origin_19, direction_31 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f);
        _S755 = _S757;
    }
    else
    {
        _S755 = false;
    }
    throughGlass_0 = _S755;
    visible_2 = true;
    return point_11.emission_7 * geometry_6 * reservoir_2.weight_7;
}

float3 TracedEmitterHidden_0(float3 position_56, float3 normal_57, float3 geometryNormal_11, float push_1, float nearest2_4, float3 kept_11, bool found_5)
{
    float3 light_23 = EmitterCausticCellLight_0(position_56, geometryNormal_11, false, int(1));
    EmitterRandom_0 random_10 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(40503U, 31161U), gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0);
    EmitterReservoir_0 reservoir_3 = EmitterCandidates_0(position_56, normal_57, 2U, nearest2_4, random_10);
    if((reservoir_3.triangle_0) == 4294967295U)
    {
        float3 _S758;
        if(found_5)
        {
            _S758 = kept_11;
        }
        else
        {
            _S758 = (float3)0.0f;
        }
        return light_23 + _S758;
    }
    float3 origin_20 = position_56 + normal_57 * push_1;
    EmitterPoint_0 _S759 = EmitterPointAt_0(reservoir_3.triangle_0, reservoir_3.barycentrics_3);
    float3 direction_32 = _S759.position_51 - origin_20;
    float span_1 = sqrt(dot(direction_32, direction_32));
    bool _S760 = EmitterGatheredByGlass_0(origin_20, direction_32 / max(span_1, 1.00000000317107685e-30f), span_1 * 0.99900001287460327f);
    if(_S760)
    {
        return light_23;
    }
    if(found_5)
    {
        return light_23 + kept_11;
    }
    bool visible_3;
    bool throughGlass_1;
    float3 _S761 = EmitterShade_0(reservoir_3, position_56, normal_57, push_1, nearest2_4, true, true, false, visible_3, throughGlass_1);
    return light_23 + _S761 / 3.1415927410125732f;
}

bool PathSamples_0()
{
    return !Skipped_0(512U);
}

float3 TracedHitRadiance_0(float3 direction_33, BvhHit_0 hit_16, float3 position_57, float coneWidth_1, out TracedIndirectRequest_0 indirect_0)
{
    float3 through_5;
    indirect_0 = TracedIndirectNone_0();
    uint frameIndex_12 = gPushConstants_0.frameIndex_0;
    uint _S762 = (hit_16.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S763 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S764 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S765 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 2U));
    float _S766 = hit_16.barycentrics_0.x;
    float _S767 = hit_16.barycentrics_0.y;
    float _S768 = 1.0f - _S766 - _S767;
    float3 weights_7 = float3(_S768, _S766, _S767);
    float4  texCoords_3[int(3)] = { _S763.texCoord01_0, _S764.texCoord01_0, _S765.texCoord01_0 };
    float3  positions_4[int(3)];
    positions_4[int(0)] = _S763.position_0;
    positions_4[int(1)] = _S764.position_0;
    positions_4[int(2)] = _S765.position_0;
    uint lightIt_2;
    float3 normal_58;
    if((hit_16.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_7 = gSetModelInstances_gModelInstances_0[frameIndex_12].Load(hit_16.modelInstance_0);
        lightIt_2 = 0U;
        for(;;)
        {
            if(lightIt_2 < 3U)
            {
            }
            else
            {
                break;
            }
            positions_4[lightIt_2] = mul(instance_7.modelTransform_0, float4(positions_4[lightIt_2], 1.0f)).xyz;
            lightIt_2 = lightIt_2 + 1U;
        }
        float3 interpolated_1 = _S763.normal_1 * _S768 + _S764.normal_1 * _S766 + _S765.normal_1 * _S767;
        if((dot(interpolated_1, interpolated_1)) > 9.99999993922529029e-09f)
        {
            float3 placed_2 = normalize(mul(instance_7.inverseTransposeModelTransform_0, float4(interpolated_1, 0.0f)).xyz);
            if((dot(placed_2, hit_16.normal_2)) < 0.0f)
            {
                normal_58 = - placed_2;
            }
            else
            {
                normal_58 = placed_2;
            }
        }
        else
        {
            normal_58 = hit_16.normal_2;
        }
    }
    else
    {
        normal_58 = hit_16.normal_2;
    }
    float worldArea_3 = length(cross(positions_4[int(1)] - positions_4[int(0)], positions_4[int(2)] - positions_4[int(0)])) * 0.5f;
    float4 color_16 = (_S763.color_1 * _S768 + _S764.color_1 * _S766 + _S765.color_1 * _S767) * gSetMaterial_gMaterialData_0[_S762].color_0;
    uint _S769 = gSetMaterial_gMaterialData_0[_S762].flags_0;
    float4 color_17;
    if(((gSetMaterial_gMaterialData_0[_S762].flags_0) & 1U) != 0U)
    {
        float4 _S770 = TracedSample_0(gSetMaterial_gMaterialData_0[_S762].baseColorView_0, texCoords_3, weights_7, worldArea_3, coneWidth_1);
        color_17 = color_16 * _S770;
    }
    else
    {
        color_17 = color_16;
    }
    float3 emission_8 = gSetMaterial_gMaterialData_0[_S762].emissive_0.xyz;
    bool _S771;
    if(any(emission_8 > 0.0f))
    {
        _S771 = (_S769 & 8U) != 0U;
    }
    else
    {
        _S771 = false;
    }
    float3 emission_9;
    if(_S771)
    {
        float4 _S772 = TracedSample_0(gSetMaterial_gMaterialData_0[_S762].emissiveView_0, texCoords_3, weights_7, worldArea_3, coneWidth_1);
        emission_9 = emission_8 * EmissiveTexel_0(_S772.xyz);
    }
    else
    {
        emission_9 = emission_8;
    }
    if((_S769 & 64U) != 0U)
    {
        return color_17.xyz;
    }
    Surface_0 surface_12;
    surface_12.occlusion_1 = 1.0f;
    surface_12.normal_28 = normal_58;
    surface_12.geometryNormal_5 = hit_16.normal_2;
    surface_12.clearcoat_1 = 0.0f;
    surface_12.clearcoatRoughness_0 = 0.0f;
    surface_12.clearcoatNormal_0 = normal_58;
    float3 _S773 = (float3)0.0f;
    surface_12.sheenColor_0 = _S773;
    surface_12.sheenRoughness_0 = 0.0f;
    surface_12.transmitted_0 = _S773;
    surface_12.anisotropy_1 = 0.0f;
    surface_12.anisotropyT_0 = _S773;
    surface_12.anisotropyB_0 = _S773;
    surface_12.iridescence_1 = 0.0f;
    surface_12.iridescenceFresnel_0 = _S773;
    surface_12.diffuseTransmission_1 = 0.0f;
    surface_12.diffuseTransmissionColor_0 = _S773;
    surface_12.retroreflection_1 = 0.0f;
    float4 _S774 = gSetMaterial_gMaterialData_0[_S762].specularColor_0;
    float4 specularColor_1 = float4(gSetMaterial_gMaterialData_0[_S762].specularColor_0.xyz, 1.0f);
    float side_1;
    float reach_4;
    if((_S769 & 512U) != 0U)
    {
        surface_12.f0_4 = specularColor_1.xyz;
        surface_12.f90_3 = 1.0f;
        surface_12.diffuseColor_0 = color_17.xyz;
        surface_12.roughness_9 = 1.0f - saturate(gSetMaterial_gMaterialData_0[_S762].roughness_0);
    }
    else
    {
        float metallic_6 = gSetMaterial_gMaterialData_0[_S762].metallic_0;
        float roughness_20 = gSetMaterial_gMaterialData_0[_S762].roughness_0;
        if((_S769 & 32U) != 0U)
        {
            float4 _S775 = TracedSample_0(gSetMaterial_gMaterialData_0[_S762].metallicRoughnessView_0, texCoords_3, weights_7, worldArea_3, coneWidth_1);
            float2 sample_8 = _S775.xy;
            float roughness_21 = roughness_20 * sample_8.x;
            side_1 = metallic_6 * sample_8.y;
            reach_4 = roughness_21;
        }
        else
        {
            side_1 = metallic_6;
            reach_4 = roughness_20;
        }
        float ior_6 = _S774.w;
        float reflectance_1 = (ior_6 - 1.0f) / (ior_6 + 1.0f);
        float3 _S776 = color_17.xyz;
        float3 _S777 = (float3)side_1;
        surface_12.f0_4 = lerp(min(reflectance_1 * reflectance_1 * specularColor_1.xyz, (float3)1.0f) * gSetMaterial_gMaterialData_0[_S762].specular_0, _S776, _S777);
        surface_12.f90_3 = lerp(gSetMaterial_gMaterialData_0[_S762].specular_0, 1.0f, side_1);
        surface_12.diffuseColor_0 = lerp(_S776, _S773, _S777);
        surface_12.roughness_9 = reach_4;
    }
    float3 view_42 = - direction_33;
    float3 specularShare_0 = EnvironmentBrdf_0(surface_12.f0_4, surface_12.f90_3, surface_12.roughness_9, max(dot(normal_58, view_42), 9.9999997473787516e-05f));
    SurfaceUnderSpecular_0(surface_12, specularShare_0);
    gTracedHitEmission_0 = emission_9;
    gTracedHitPoint_0 = position_57;
    if(!hit_16.moves_0)
    {
        _S771 = any(emission_9 > 0.0f);
    }
    else
    {
        _S771 = false;
    }
    if(_S771)
    {
        _S771 = EmittersLight_0();
    }
    else
    {
        _S771 = false;
    }
    gTracedHitEmitter_0 = _S771;
    bool cells_1;
    uint2 _S778 = TracedLightRange_0(position_57, cells_1);
    bool _S779 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    float _S780 = max(1.5f * coneWidth_1, 9.9999997473787516e-05f * hit_16.t_0);
    lightIt_2 = 0U;
    float3 radiance_12 = emission_9;
    for(;;)
    {
        if(lightIt_2 < (_S778.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_4;
        if(cells_1)
        {
            lightIndex_4 = gSetModelInstances_gGiLightIndices_0[frameIndex_12].Load(_S778.x + lightIt_2);
        }
        else
        {
            lightIndex_4 = lightIt_2;
        }
        LightData_0 light_24 = gSetModelInstances_gLights_0.Load(lightIndex_4);
        float3 toLight_11;
        float falloff_0 = LightFalloff_0(light_24, position_57, toLight_11);
        float nDotL_6 = dot(normal_58, toLight_11);
        if(falloff_0 <= 0.0f)
        {
            _S771 = true;
        }
        else
        {
            _S771 = nDotL_6 <= 0.0f;
        }
        if(_S771)
        {
            lightIt_2 = lightIt_2 + 1U;
            continue;
        }
        if((dot(hit_16.normal_2, toLight_11)) >= 0.0f)
        {
            side_1 = 1.0f;
        }
        else
        {
            side_1 = -1.0f;
        }
        if((light_24.type_0) == 0U)
        {
            reach_4 = 1.00000001504746622e+30f;
        }
        else
        {
            reach_4 = distance(light_24.positionRange_0.xyz, position_57) - _S780;
        }
        float _S781 = ShadowOccluder_0(position_57 + hit_16.normal_2 * side_1 * _S780, toLight_11, reach_4, true);
        if(_S781 >= 0.0f)
        {
            lightIt_2 = lightIt_2 + 1U;
            continue;
        }
        float3 _S782 = (float3)1.0f;
        ShadowMapPlace_0 place_10;
        bool _S783;
        if(_S779)
        {
            uint _S784 = PlaceInShadowMap_0(lightIndex_4, light_24, position_57, hit_16.normal_2, toLight_11, place_10);
            _S783 = _S784 == 0U;
        }
        else
        {
            _S783 = false;
        }
        if(_S783)
        {
            through_5 = ShadowTransmittance_0(place_10, true);
        }
        else
        {
            through_5 = _S782;
        }
        radiance_12 = radiance_12 + BaseLobe_0(surface_12, view_42, toLight_11, nDotL_6) * nDotL_6 * light_24.intensity_0.xyz * falloff_0 * through_5;
        lightIt_2 = lightIt_2 + 1U;
    }
    if(EmittersLight_0())
    {
        if(any((surface_12.diffuseColor_0) > 0.0f))
        {
            bool hidden_3;
            float3 seen_7 = TracedEmitterSeen_0(position_57, normal_58, hidden_3);
            if((seen_7.x) < 0.0f)
            {
                bool kept_12;
                float3 seen_8 = TracedEmitterKept_0(position_57, normal_58, hit_16.normal_2, kept_12);
                if(hidden_3)
                {
                    _S771 = EmitterCausticsTraced_0();
                }
                else
                {
                    _S771 = false;
                }
                if(_S771)
                {
                    float _S785 = max(coneWidth_1, _S780);
                    float3 _S786 = TracedEmitterHidden_0(position_57, normal_58, hit_16.normal_2, _S780, _S785 * _S785, seen_8, kept_12);
                    through_5 = _S786;
                }
                else
                {
                    through_5 = seen_8;
                }
            }
            else
            {
                through_5 = seen_7;
            }
            radiance_12 = radiance_12 + surface_12.diffuseColor_0 * through_5;
        }
        if(!PathSamples_0())
        {
            _S771 = (dot(specularShare_0, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f))) >= 0.10000000149011612f;
        }
        else
        {
            _S771 = false;
        }
        if(_S771)
        {
            EmitterRandom_0 random_11 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(9541U, 62609U), gSetModelInstances_gEmitterData_0[frameIndex_12].Load(int(0)).frame_0);
            float _S787 = max(coneWidth_1, _S780);
            float _S788 = _S787 * _S787;
            EmitterReservoir_0 reservoir_4 = EmitterCandidates_0(position_57, normal_58, 2U, _S788, random_11);
            bool visible_4;
            bool throughGlass_2;
            float3 irradiance_2 = EmitterShade_0(reservoir_4, position_57, normal_58, _S780, _S788, true, true, false, visible_4, throughGlass_2);
            if(visible_4)
            {
                Surface_0 specular_5 = surface_12;
                specular_5.diffuseColor_0 = _S773;
                EmitterPoint_0 _S789 = EmitterPointAt_0(reservoir_4.triangle_0, reservoir_4.barycentrics_3);
                float3 toPoint_3 = normalize(_S789.position_51 - position_57);
                radiance_12 = radiance_12 + BaseLobe_0(specular_5, view_42, toPoint_3, max(dot(normal_58, toPoint_3), 9.9999997473787516e-05f)) * irradiance_2;
            }
        }
    }
    indirect_0.wanted_0 = true;
    indirect_0.position_37 = position_57;
    indirect_0.normal_34 = normal_58;
    indirect_0.direction_23 = direction_33;
    indirect_0.roughness_16 = surface_12.roughness_9;
    indirect_0.nearNormal_0 = hit_16.normal_2;
    indirect_0.nearBias_0 = _S780;
    indirect_0.width_4 = coneWidth_1;
    indirect_0.diffuse_1 = surface_12.diffuseColor_0;
    indirect_0.specular_1 = specularShare_0;
    return radiance_12;
}

float3 TracedShade_0(BvhHit_0 hit_17, float3 origin_21, float3 direction_34, TracedCone_0 cone_3, float roughness_22, bool fromGlass_0, out float t_6, out bool valid_2, out bool moving_6, out TracedIndirectRequest_0 indirect_1)
{
    indirect_1 = TracedIndirectNone_0();
    valid_2 = true;
    moving_6 = false;
    if(hit_17.capped_0)
    {
        t_6 = 60000.0f;
        valid_2 = false;
        return (float3)0.0f;
    }
    if(!BvhHitSomething_0(hit_17))
    {
        t_6 = 60000.0f;
        float3 fogLight_2;
        float3 fogTransmittance_2;
        FogToSky_0(gPushConstants_0.frameIndex_0, int(0), direction_34, origin_21.y, roughness_22, 1.0f, fogLight_2, fogTransmittance_2);
        return EnvironmentRadiance_1(int(0), direction_34, roughness_22) * fogTransmittance_2 + fogLight_2;
    }
    t_6 = hit_17.t_0;
    moving_6 = hit_17.moves_0;
    bool _S790;
    if(!fromGlass_0)
    {
        _S790 = !hit_17.frontFace_0;
    }
    else
    {
        _S790 = false;
    }
    if(_S790)
    {
        _S790 = ((hit_17.flags_3) & 1U) == 0U;
    }
    else
    {
        _S790 = false;
    }
    if(_S790)
    {
        valid_2 = false;
        return (float3)0.0f;
    }
    float3 _S791 = TracedHitRadiance_0(direction_34, hit_17, origin_21 + direction_34 * hit_17.t_0, cone_3.width_3 + cone_3.spread_0 * hit_17.t_0, indirect_1);
    return _S791;
}

bool GiNearAccumulated_0(GiData_0 gi_20)
{
    return ((gi_20.nearGather_0) & 9U) == 1U;
}

struct GiNearSurface_0
{
    float distance_10;
    float3 normal_59;
    float frames_0;
    float mark_0;
};

GiNearSurface_0 GiNearSurfaceUnpack_0(float2 packed_1)
{
    uint bits_3 = asuint(packed_1.y);
    uint code_0 = bits_3 & 131071U;
    GiNearSurface_0 surface_13;
    surface_13.distance_10 = packed_1.x;
    surface_13.normal_59 = GiFromOctahedral_0(float2(float((bits_3 >> 17U) & 63U), float((bits_3 >> 23U) & 63U)) / 63.0f * 2.0f - 1.0f);
    float _S792;
    if(code_0 < 32768U)
    {
        _S792 = float(code_0) / 128.0f;
    }
    else
    {
        _S792 = float(code_0 - 32768U) + 256.0f;
    }
    surface_13.frames_0 = _S792;
    if((bits_3 & 2147483648U) != 0U)
    {
        _S792 = 1.0f;
    }
    else
    {
        _S792 = 0.0f;
    }
    surface_13.mark_0 = _S792;
    return surface_13;
}

GiNearSurface_0 GiNearSurfaceLoad_0(Texture2D<float4 > surfaces_0, int2 pixel_9)
{
    return GiNearSurfaceUnpack_0(surfaces_0.Load(int3(pixel_9, int(0))).xy);
}

float GiHeld_0(float3 position_58)
{
    uint _S793 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_6 = 0U;
    float unheld_2 = 1.0f;
    for(;;)
    {
        bool _S794;
        if(clipIt_6 < _S793)
        {
            _S794 = unheld_2 > 0.0f;
        }
        else
        {
            _S794 = false;
        }
        if(_S794)
        {
        }
        else
        {
            break;
        }
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_6), position_58);
        clipIt_6 = clipIt_6 + 1U;
        unheld_2 = unheld_3;
    }
    return 1.0f - unheld_2;
}

bool TracedIndirectSeen_0(float3 position_59, float3 normal_60, out float3 light_25)
{
    light_25 = (float3)0.0f;
    StructuredBuffer<ViewData_0 > _S795 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S796 = gShadingViewId_0;
    GiData_0 gi_21 = GiClip_0(0U);
    bool _S797;
    if((gi_21.enabled_1) == 0U)
    {
        _S797 = true;
    }
    else
    {
        _S797 = !GiNearAccumulated_0(gi_21);
    }
    if(_S797)
    {
        _S797 = true;
    }
    else
    {
        _S797 = (gi_21.nearShow_0) != 0U;
    }
    if(_S797)
    {
        return false;
    }
    float4 clip_24 = mul(_S795[_S796].viewProjection_0, float4(position_59, 1.0f));
    float _S798 = clip_24.w;
    if(_S798 <= 0.0f)
    {
        return false;
    }
    float2 _S799 = _S795[_S796].viewport_0.zw;
    float2 _S800 = _S795[_S796].viewport_0.xy;
    float2 at_12 = (clip_24.xy / _S798 * 0.5f + 0.5f) * _S799 + _S800;
    if(any(at_12 < _S800))
    {
        _S797 = true;
    }
    else
    {
        _S797 = any(at_12 >= (_S800 + _S799));
    }
    if(_S797)
    {
        return false;
    }
    int2 _S801 = int2(at_12);
    uint current_1 = (gi_21.nearFrame_0) & 1U;
    GiNearSurface_0 surface_14 = GiNearSurfaceLoad_0(gSetGlobalTextures_gTextures_0[35U + current_1], _S801);
    float expected_2 = distance(_S795[_S796].eyePosition_0.xyz, position_59);
    if((surface_14.distance_10) < 0.0f)
    {
        _S797 = true;
    }
    else
    {
        _S797 = (abs(surface_14.distance_10 - expected_2)) > (0.0099999997764825821f * expected_2);
    }
    if(_S797)
    {
        _S797 = true;
    }
    else
    {
        _S797 = (dot(surface_14.normal_59, normal_60)) < 0.89999997615814209f;
    }
    if(_S797)
    {
        return false;
    }
    float4 near_0 = gSetGlobalTextures_gTextures_0[37U + current_1].Load(int3(_S801, int(0)));
    float _S802 = near_0.w;
    if(!(_S802 >= 0.10000000149011612f))
    {
        return false;
    }
    light_25 = lerp(EnvironmentIrradiance_0(int(0), normal_60), near_0.xyz / _S802, (float3)GiHeld_0(position_59));
    return true;
}

float3 GiVoxelCoordinate_0(GiData_0 gi_22, float3 position_60, uint level_11)
{
    return (position_60 - gi_22.volumeOrigin_0.xyz) / (gi_22.volumeOrigin_0.w * float(1U << level_11));
}

GiSample_0 GiSampleVoxel_0(GiClipView_0 gi_23, int3 at_13)
{
    int4 texel_3 = int4(at_13.x + int(gi_23.volumeImageX_1), at_13.y, at_13.z + int(gi_23.volumeImage_1.w), int(0));
    float4 last_6 = gSetGlobalTextures_gGiVolumes_0[int(4)].Load(texel_3);
    GiSample_0 result_12;
    float _S803 = last_6.w;
    bool _S804 = _S803 > 1.00000001168609742e-07f;
    result_12.valid_1 = _S804;
    float scale_4;
    if(_S804)
    {
        scale_4 = 1.0f / _S803;
    }
    else
    {
        scale_4 = 0.0f;
    }
    result_12.r_5 = gSetGlobalTextures_gGiVolumes_0[int(0)].Load(texel_3) * scale_4;
    result_12.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].Load(texel_3) * scale_4;
    result_12.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].Load(texel_3) * scale_4;
    result_12.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].Load(texel_3) * scale_4;
    float3 _S805 = last_6.xyz * scale_4;
    if(result_12.valid_1)
    {
        scale_4 = _S803;
    }
    else
    {
        scale_4 = 0.0f;
    }
    result_12.last_4 = float4(_S805, scale_4);
    result_12.inside_0 = true;
    result_12.held_0 = 1.0f;
    return result_12;
}

float GiNearVoxelSize_0(float3 position_61)
{
    uint _S806 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_7 = 0U;
    float remaining_4 = 1.0f;
    float size_8 = 0.0f;
    for(;;)
    {
        bool _S807;
        if(clipIt_7 < _S806)
        {
            _S807 = remaining_4 > 0.0f;
        }
        else
        {
            _S807 = false;
        }
        if(_S807)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_25 = GiClipViewAt_0(clipIt_7);
        float weight_8 = GiClipWeight_0(clip_25, position_61);
        if(weight_8 <= 0.0f)
        {
            clipIt_7 = clipIt_7 + 1U;
            continue;
        }
        float share_9 = remaining_4 * weight_8;
        float size_9 = size_8 + share_9 * clip_25.volumeOrigin_1.w;
        remaining_4 = remaining_4 - share_9;
        size_8 = size_9;
        clipIt_7 = clipIt_7 + 1U;
    }
    if(remaining_4 < 1.0f)
    {
        remaining_4 = size_8 / (1.0f - remaining_4);
    }
    else
    {
        remaining_4 = 0.0f;
    }
    return remaining_4;
}

bool GiHitSample_0(GiData_0 walk_6, float3 position_62, float3 normal_61, float3 from_10, out GiSample_0 sample_9)
{
    float4 _S808 = (float4)0.0f;
    sample_9.r_5 = _S808;
    sample_9.g_1 = _S808;
    sample_9.b_2 = _S808;
    sample_9.z_0 = _S808;
    sample_9.last_4 = _S808;
    sample_9.valid_1 = false;
    sample_9.inside_0 = false;
    sample_9.held_0 = 0.0f;
    uint index_12;
    float4 radiance_13;
    GiVoxel_0 voxel_18;
    uint clipIndex_4;
    bool _S809 = GiHitVoxelFrom_1(walk_6.clip_0, walk_6.clipCount_0, position_62, normal_61, from_10, index_12, radiance_13, voxel_18, clipIndex_4);
    if(!_S809)
    {
        return false;
    }
    GiVoxel_0 kept_13 = gSetModelInstances_gGiStaticVoxels_0[index_12];
    bool _S810;
    if((gSetModelInstances_gGiStaticVoxels_0[index_12].albedo_0) != (voxel_18.albedo_0))
    {
        _S810 = true;
    }
    else
    {
        _S810 = (kept_13.normal_0) != (voxel_18.normal_0);
    }
    if(_S810)
    {
        return false;
    }
    GiClipView_0 clip_26 = GiClipViewAt_0(clipIndex_4);
    uint3 size_10 = clip_26.volumeSize_1.xyz;
    uint local_4 = index_12 - clip_26.voxelFirst_1;
    uint _S811 = size_10.x;
    uint _S812 = local_4 % _S811;
    int _S813 = int(_S812);
    uint _S814 = local_4 / _S811;
    uint _S815 = size_10.y;
    uint _S816 = _S814 % _S815;
    int _S817 = int(_S816);
    uint _S818 = local_4 / (_S811 * _S815);
    sample_9 = GiSampleVoxel_0(clip_26, int3(_S813, _S817, int(_S818)));
    return sample_9.valid_1;
}

void GiSidesClips_0(float3 position_63, float3 normal_62, out uint  clips_0[int(2)])
{
    clips_0[int(0)] = 4294967295U;
    clips_0[int(1)] = 4294967295U;
    uint _S819 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_8 = 0U;
    float remaining_5 = 1.0f;
    uint found_6 = 0U;
    for(;;)
    {
        bool _S820;
        if(clipIt_8 < _S819)
        {
            _S820 = remaining_5 > 0.0f;
        }
        else
        {
            _S820 = false;
        }
        bool _S821;
        if(_S820)
        {
            _S821 = found_6 < 2U;
        }
        else
        {
            _S821 = false;
        }
        if(_S821)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_27 = GiClipViewAt_0(clipIt_8);
        float weight_9 = GiClipWeight_0(clip_27, position_63);
        if(weight_9 <= 0.0f)
        {
            clipIt_8 = clipIt_8 + 1U;
            continue;
        }
        float3 _S822 = float3(clip_27.volumeSize_1.xyz);
        float _S823 = clip_27.volumeOrigin_1.w;
        float3 _S824 = (position_63 + normal_62 * (0.5f * _S823) - clip_27.volumeOrigin_1.xyz) / _S823;
        float3 coordinate_10 = _S824;
        coordinate_10[int(0)] = clamp(_S824.x, 0.5f, _S822.x - 0.5f) + float(clip_27.volumeImageX_1);
        coordinate_10[int(2)] = clamp(coordinate_10.z, 0.5f, _S822.z - 0.5f) + float(clip_27.volumeImage_1.w);
        float4 last_7 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], coordinate_10 / float3(clip_27.volumeImage_1.xyz), 0.0f);
        float _S825 = last_7.w;
        float settled_0;
        if(_S825 > 1.00000001168609742e-07f)
        {
            settled_0 = 1.0f - GiYoung_0(last_7.z / _S825);
        }
        else
        {
            settled_0 = 1.0f;
        }
        if(settled_0 <= 0.0f)
        {
            clipIt_8 = clipIt_8 + 1U;
            continue;
        }
        uint _S826 = found_6 + 1U;
        clips_0[found_6] = clipIt_8;
        remaining_5 = remaining_5 - remaining_5 * weight_9 * settled_0;
        found_6 = _S826;
        clipIt_8 = clipIt_8 + 1U;
    }
    return;
}

bool GiMarkedApart_0(float4 texel_4)
{
    float _S827 = texel_4.w;
    float marks_1;
    if(_S827 > 0.0f)
    {
        marks_1 = texel_4.z / _S827;
    }
    else
    {
        marks_1 = 0.0f;
    }
    return (fmod(marks_1, 128.0f)) > 32.0f;
}

uint GiSidesPlain_0(GiClipView_0 clip_28)
{
    return (536870912U | (((clip_28.level_1) & 3U) << 27U)) | 16384U;
}

uint GiSidesHeader_0(GiClipView_0 clip_29, int3 base_4)
{
    uint3 parity_0 = uint3(base_4) & 1U;
    return ((536870912U | (((clip_29.level_1) & 3U) << 27U)) | ((((parity_0.x) | ((parity_0.y) << 1U)) | ((parity_0.z) << 2U)) << 8U)) | 255U;
}

bool GiAheadPlaneKnown_0(uint word_3)
{
    return (word_3 >> int(16)) != 0U;
}

float GiAheadPlane_0(uint word_4)
{
    return float((word_4 >> int(16)) - 1U) / 65534.0f * 4.0f - 3.0f;
}

bool GiClipSees_0(GiClipView_0 gi_24, float3 position_64, float3 normal_63, int3 at_14)
{
    uint index_13 = gi_24.voxelFirst_1 + GiVoxelIndex_0(uint3(at_14), gi_24.volumeSize_1.xyz);
    GiVoxel_0 voxel_19 = gSetModelInstances_gGiVoxels_0[index_13];
    float _S828 = gi_24.volumeOrigin_1.w;
    float3 point_12 = position_64 + normal_63 * (0.10000000149011612f * _S828);
    uint ahead_2 = gSetModelInstances_gGiAhead_0[index_13];
    float3 _S829 = GiVoxelApex_0(gi_24, index_13, gSetModelInstances_gGiVoxels_0[index_13], at_14);
    bool _S830;
    if(((gSetModelInstances_gGiVoxels_0[index_13].albedo_0) >> int(24)) != 0U)
    {
        _S830 = GiAheadPlaneKnown_0(ahead_2);
    }
    else
    {
        _S830 = false;
    }
    float3 from_11;
    if(_S830)
    {
        from_11 = gi_24.volumeOrigin_1.xyz + (float3(at_14) + 0.5f) * _S828 + GiVoxelNormal_0(voxel_19.normal_0) * ((GiAheadPlane_0(ahead_2) + 0.10000000149011612f) * _S828);
    }
    else
    {
        from_11 = _S829;
    }
    bool _S831 = GiPointSees_0(gi_24, from_11, point_12);
    return _S831;
}

uint GiSidesMask_0(GiClipView_0 clip_30, float3 position_65, float3 normal_64)
{
    uint3 _S832 = clip_30.volumeSize_1.xyz;
    float _S833 = clip_30.volumeOrigin_1.w;
    int3 _S834 = int3(floor((position_65 + normal_64 * (0.10000000149011612f * _S833) - clip_30.volumeOrigin_1.xyz) / _S833));
    bool marked_0 = false;
    uint voxelIt_0 = 0U;
    for(;;)
    {
        bool _S835;
        if(voxelIt_0 < 27U)
        {
            _S835 = !marked_0;
        }
        else
        {
            _S835 = false;
        }
        if(_S835)
        {
        }
        else
        {
            break;
        }
        int3 at_15 = _S834 + int3(int(voxelIt_0 % 3U), int(voxelIt_0 / 3U % 3U), int(voxelIt_0 / 9U)) - int(1);
        if(GiInside_0(at_15, _S832))
        {
            marked_0 = GiMarkedApart_0(gSetGlobalTextures_gGiVolumes_0[int(4)].Load(int4(at_15.x + int(clip_30.volumeImageX_1), at_15.y, at_15.z + int(clip_30.volumeImage_1.w), int(0))));
        }
        else
        {
            marked_0 = false;
        }
        voxelIt_0 = voxelIt_0 + 1U;
    }
    if(!marked_0)
    {
        return GiSidesPlain_0(clip_30);
    }
    int3 _S836 = int3(floor(GiSidesTap_0(clip_30, position_65, normal_64)));
    uint _S837 = GiSidesHeader_0(clip_30, _S836);
    uint cornerIt_8 = 0U;
    uint mask_5 = _S837;
    for(;;)
    {
        if(cornerIt_8 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 at_16 = _S836 + int3(int(cornerIt_8 & 1U), int((cornerIt_8 >> int(1)) & 1U), int(cornerIt_8 >> int(2)));
        if(!GiInside_0(at_16, _S832))
        {
            marked_0 = true;
        }
        else
        {
            bool _S838 = GiClipSees_0(clip_30, position_65, normal_64, at_16);
            marked_0 = _S838;
        }
        if(marked_0)
        {
            cornerIt_8 = cornerIt_8 + 1U;
            continue;
        }
        mask_5 = mask_5 & (~(1U << cornerIt_8));
        cornerIt_8 = cornerIt_8 + 1U;
    }
    return mask_5;
}

GiSeen_0 GiSeenAt_0(float3 position_66, float3 normal_65)
{
    uint  clips_1[int(2)];
    GiSidesClips_0(position_66, normal_65, clips_1);
    GiSeen_0 seen_9;
    uint slotIt_2 = 0U;
    for(;;)
    {
        if(slotIt_2 < 2U)
        {
        }
        else
        {
            break;
        }
        uint _S839 = slotIt_2;
        uint _S840 = slotIt_2;
        uint _S841;
        if((clips_1[_S840]) != 4294967295U)
        {
            uint _S842 = GiSidesMask_0(GiClipViewAt_0(clips_1[_S840]), position_66, normal_65);
            _S841 = _S842;
        }
        else
        {
            _S841 = 0U;
        }
        seen_9.masks_0[_S839] = _S841;
        slotIt_2 = slotIt_2 + 1U;
    }
    return seen_9;
}

uint GiFlagIndex_0(GiData_0 gi_25, uint block_0)
{
    return gi_25.flagFirst_0 + block_0 * 3U;
}

bool GiMovingSurface_0(float3 position_67, float3 normal_66)
{
    uint _S843 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_9 = 0U;
    for(;;)
    {
        if(clipIt_9 < _S843)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_26 = GiClip_0(clipIt_9);
        if((gi_26.moving_0) == 0U)
        {
            return false;
        }
        uint3 size_11 = GiLevelSize_0(gi_26, 0U);
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_26, position_67, 0U))), size_11))
        {
            clipIt_9 = clipIt_9 + 1U;
            continue;
        }
        uint3 _S844 = GiLevelSize_0(gi_26, 2U);
        int stepIt_0 = int(-1);
        for(;;)
        {
            if(stepIt_0 <= int(1))
            {
            }
            else
            {
                break;
            }
            int3 _S845 = int3(floor(GiVoxelCoordinate_0(gi_26, position_67 + normal_66 * (0.5f * float(stepIt_0) * gi_26.volumeOrigin_0.w), 0U)));
            bool _S846;
            if(!GiInside_0(_S845, size_11))
            {
                _S846 = true;
            }
            else
            {
                _S846 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_26, GiVoxelIndex_0(uint3(_S845) >> 2U, _S844)) + 1U] != (gi_26.frameStamp_0);
            }
            if(_S846)
            {
                stepIt_0 = stepIt_0 + int(1);
                continue;
            }
            uint index_14 = gi_26.voxelFirst_0 + GiVoxelIndex_0(uint3(_S845), size_11);
            GiVoxel_0 held_1 = gSetModelInstances_gGiVoxels_0[index_14];
            GiVoxel_0 kept_14 = gSetModelInstances_gGiStaticVoxels_0[index_14];
            bool _S847;
            if((gSetModelInstances_gGiVoxels_0[index_14].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_14].albedo_0))
            {
                _S847 = true;
            }
            else
            {
                _S847 = (held_1.normal_0) != (kept_14.normal_0);
            }
            if(_S847)
            {
                return true;
            }
            stepIt_0 = stepIt_0 + int(1);
        }
        return false;
    }
    return false;
}

float3 GiSurfaceBias_0(float3 normal_67, float3 view_43, bool moving_7)
{
    uint frameIndex_13 = gPushConstants_0.frameIndex_0;
    bool anchored_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        anchored_0 = (gSetModelInstances_gGi_0[frameIndex_13][int(0)].cacheRayCount_0) != 0U;
    }
    else
    {
        anchored_0 = false;
    }
    if(anchored_0)
    {
        anchored_0 = !moving_7;
    }
    else
    {
        anchored_0 = false;
    }
    float3 _S848;
    if(anchored_0)
    {
        _S848 = normal_67 * 0.5f;
    }
    else
    {
        _S848 = normal_67 * 0.75f + view_43 * 1.5f;
    }
    return _S848;
}

float3 GiSurfaceBias_1(float3 position_68, float3 normal_68, float3 view_44, out bool moving_8)
{
    bool _S849 = GiMovingSurface_0(position_68, normal_68);
    moving_8 = _S849;
    return GiSurfaceBias_0(normal_68, view_44, _S849);
}

float GiWorldClipLevel_0(float3 position_69)
{
    uint _S850 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint last_8 = 0U;
    uint clipIt_10 = 0U;
    float remaining_6 = 1.0f;
    float level_12 = 0.0f;
    for(;;)
    {
        bool _S851;
        if(clipIt_10 < _S850)
        {
            _S851 = remaining_6 > 0.0f;
        }
        else
        {
            _S851 = false;
        }
        if(_S851)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_31 = GiClipViewAt_0(clipIt_10);
        float weight_10 = GiClipWeight_0(clip_31, position_69);
        if(weight_10 <= 0.0f)
        {
            uint _S852 = clipIt_10 + 1U;
            last_8 = clip_31.level_1;
            clipIt_10 = _S852;
            continue;
        }
        float _S853 = remaining_6 * weight_10;
        float level_13 = level_12 + _S853 * float(clip_31.level_1);
        remaining_6 = remaining_6 - _S853;
        level_12 = level_13;
        uint _S852 = clipIt_10 + 1U;
        last_8 = clip_31.level_1;
        clipIt_10 = _S852;
    }
    return level_12 + remaining_6 * float(last_8);
}

uint GiFinestClipHolding_0(float3 position_70, uint clip_32)
{
    uint clipIt_11 = 0U;
    for(;;)
    {
        if(clipIt_11 < clip_32)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 view_45 = GiClipViewAt_0(clipIt_11);
        if(all((abs(position_70 - view_45.fadeCenter_1.xyz)) < (view_45.fadeExtent_1.xyz)))
        {
            return clipIt_11;
        }
        clipIt_11 = clipIt_11 + 1U;
    }
    return clip_32;
}

uint GiWorldHash_0(int3 place_11, uint level_14, uint bucket_4)
{
    return GiWorldMix_0((uint(place_11.x) * 73856093U) ^ (GiWorldMix_0((uint(place_11.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_11.z) * 83492791U) ^ (level_14 << int(3))) ^ bucket_4)))));
}

uint GiWorldKey_0(int3 place_12, uint level_15, uint bucket_5)
{
    return (GiWorldMix_0((uint(place_12.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_12.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_12.y) * 2654435761U) ^ (bucket_5 << int(5))) ^ level_15) ^ 2769414579U)))))) | 1U;
}

uint GiWorldCellWord_0(uint cell_3, uint word_5)
{
    return 8U + cell_3 * 37U + word_5;
}

void GiWorldSeed_0(uint cell_4, int3 place_13, uint level_16, uint bucket_6)
{
    uint frameIndex_14 = gPushConstants_0.frameIndex_0;
    uint _S854 = level_16 + 1U;
    if(_S854 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {
        return;
    }
    int3 parentPlace_0 = place_13 >> int(1);
    uint _S855 = GiWorldHash_0(parentPlace_0, _S854, bucket_6);
    uint _S856 = GiWorldKey_0(parentPlace_0, _S854, bucket_6);
    uint _S857 = gSetModelInstances_gGi_0[frameIndex_14][int(0)].worldCellCount_0;
    uint parent_0 = 4294967295U;
    uint probeIt_1 = 0U;
    for(;;)
    {
        bool _S858;
        if(probeIt_1 < 16U)
        {
            _S858 = parent_0 == 4294967295U;
        }
        else
        {
            _S858 = false;
        }
        if(_S858)
        {
        }
        else
        {
            break;
        }
        uint index_15 = (_S855 + probeIt_1) & (_S857 - 1U);
        uint found_7 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)] == 0U)
        {
            break;
        }
        if(found_7 == _S856)
        {
            parent_0 = index_15;
        }
        probeIt_1 = probeIt_1 + 1U;
    }
    if(parent_0 == 4294967295U)
    {
        return;
    }
    uint count_9 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 2U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 2U)] == 0U)
    {
        return;
    }
    uint wordIt_0 = 0U;
    for(;;)
    {
        if(wordIt_0 < 9U)
        {
        }
        else
        {
            break;
        }
        uint _S859 = 4U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_4, _S859)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S859)];
        uint _S860 = 16U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_4, _S860)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S860)];
        wordIt_0 = wordIt_0 + 1U;
    }
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_4, 2U)] = min(count_9, 64U);
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_4, 15U)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 15U)];
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_4, 3U)] = min(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 3U)], 64U);
    return;
}

uint GiWorldFind_0(int3 place_14, uint level_17, uint bucket_7, bool insert_1)
{
    uint stalestAge_2;
    uint stalest_2;
    uint _S861 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;
    uint _S862 = GiWorldHash_0(place_14, level_17, bucket_7);
    uint key_1 = GiWorldKey_0(place_14, level_17, bucket_7);
    uint stalestAge_3 = 0U;
    uint stalest_3 = 4294967295U;
    uint probeIt_2 = 0U;
    for(;;)
    {
        if(probeIt_2 < 16U)
        {
        }
        else
        {
            break;
        }
        uint index_16 = (_S862 + probeIt_2) & (_S861 - 1U);
        uint keyWord_1 = GiWorldCellWord_0(index_16, 0U);
        uint found_8 = gSetModelInstances_gGiWorld_0[keyWord_1];
        if(gSetModelInstances_gGiWorld_0[keyWord_1] == key_1)
        {
            return index_16;
        }
        if(found_8 == 0U)
        {
            if(!insert_1)
            {
                return 4294967295U;
            }
            uint previous_2;
            InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_1], 0U, key_1, previous_2);
            if(previous_2 == 0U)
            {
                uint _S863;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S863);
                GiWorldSeed_0(index_16, place_14, level_17, bucket_7);
                return index_16;
            }
            if(previous_2 == key_1)
            {
                return index_16;
            }
            probeIt_2 = probeIt_2 + 1U;
            continue;
        }
        uint age_3 = frame_3 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_16, 1U)];
        if(age_3 > stalestAge_3)
        {
            stalestAge_2 = age_3;
            stalest_2 = index_16;
        }
        else
        {
            stalestAge_2 = stalestAge_3;
            stalest_2 = stalest_3;
        }
        stalestAge_3 = stalestAge_2;
        stalest_3 = stalest_2;
        probeIt_2 = probeIt_2 + 1U;
    }
    if(!insert_1)
    {
        return 4294967295U;
    }
    bool _S864;
    if(stalest_3 != 4294967295U)
    {
        _S864 = stalestAge_3 > 0U;
    }
    else
    {
        _S864 = false;
    }
    if(_S864)
    {
        uint keyWord_2 = GiWorldCellWord_0(stalest_3, 0U);
        uint old_0 = gSetModelInstances_gGiWorld_0[keyWord_2];
        uint previous_3;
        InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_2], gSetModelInstances_gGiWorld_0[keyWord_2], key_1, previous_3);
        if(previous_3 == old_0)
        {
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 1U)] = frame_3;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 2U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 3U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 14U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 15U)] = 0U;
            stalestAge_2 = 0U;
            for(;;)
            {
                if(stalestAge_2 < 3U)
                {
                }
                else
                {
                    break;
                }
                gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 34U + stalestAge_2)] = 0U;
                stalestAge_2 = stalestAge_2 + 1U;
            }
            stalest_2 = 0U;
            for(;;)
            {
                if(stalest_2 < 9U)
                {
                }
                else
                {
                    break;
                }
                gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 4U + stalest_2)] = 0U;
                stalest_2 = stalest_2 + 1U;
            }
            uint _S865;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S865);
            GiWorldSeed_0(stalest_3, place_14, level_17, bucket_7);
            return stalest_3;
        }
        if(previous_3 == key_1)
        {
            return stalest_3;
        }
    }
    uint _S866;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S866);
    return 4294967295U;
}

float3 GiWorldWhereOf_0(uint cell_5)
{
    uint first_11 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, 34U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, 34U)] == 0U)
    {
        return (float3)-2.0f;
    }
    return float3(asfloat(first_11), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, 35U)]), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, 36U)])) - 1.0f;
}

float GiWorldReach_0(GiClipView_0 clip_33, float3 from_12, float3 to_1)
{
    uint3 size_12 = clip_33.volumeSize_1.xyz;
    float _S867 = clip_33.volumeOrigin_1.w;
    float3 start_1 = (from_12 - clip_33.volumeOrigin_1.xyz) / _S867;
    float3 delta_0 = (to_1 - from_12) / _S867;
    float end_1 = length(delta_0);
    if(end_1 <= 9.99999997475242708e-07f)
    {
        return 1.0f;
    }
    float3 direction_35 = delta_0 / end_1;
    int3 _S868 = int3(floor(start_1));
    int3 voxel_20 = _S868;
    vector<bool,3> _S869 = direction_35 >= 0.0f;
    int3 _S870 = select(_S869, (int3)int(1), (int3)int(-1));
    float3 inverse_2 = 1.0f / max(abs(direction_35), (float3)9.99999993922529029e-09f);
    float3 next_3 = select(_S869, float3(_S868 + int(1)) - start_1, start_1 - float3(_S868)) * inverse_2;
    bool clear_1;
    if(!GiInside_0(_S868, size_12))
    {
        clear_1 = true;
    }
    else
    {
        clear_1 = ((gSetModelInstances_gGiVoxels_0[clip_33.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_12)].albedo_0) >> int(24)) == 0U;
    }
    uint stepIt_1 = 0U;
    for(;;)
    {
        if(stepIt_1 < 16U)
        {
        }
        else
        {
            break;
        }
        float _S871 = min(next_3.x, min(next_3.y, next_3.z));
        if(_S871 >= end_1)
        {
            break;
        }
        bool _S872;
        if((next_3.x) < (next_3.y))
        {
            _S872 = (next_3.x) < (next_3.z);
        }
        else
        {
            _S872 = false;
        }
        if(_S872)
        {
            next_3[int(0)] = next_3[int(0)] + inverse_2.x;
            voxel_20[int(0)] = voxel_20[int(0)] + _S870.x;
        }
        else
        {
            if((next_3.y) < (next_3.z))
            {
                next_3[int(1)] = next_3[int(1)] + inverse_2.y;
                voxel_20[int(1)] = voxel_20[int(1)] + _S870.y;
            }
            else
            {
                next_3[int(2)] = next_3[int(2)] + inverse_2.z;
                voxel_20[int(2)] = voxel_20[int(2)] + _S870.z;
            }
        }
        if(!GiInside_0(voxel_20, size_12))
        {
            return 1.0f;
        }
        GiVoxel_0 found_9 = gSetModelInstances_gGiVoxels_0[clip_33.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_12)];
        if(((gSetModelInstances_gGiVoxels_0[clip_33.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_12)].albedo_0) >> int(24)) != 0U)
        {
            bool _S873;
            if(!clear_1)
            {
                _S873 = (dot(GiVoxelNormal_0(found_9.normal_0), direction_35)) > -0.5f;
            }
            else
            {
                _S873 = false;
            }
            if(_S873)
            {
                stepIt_1 = stepIt_1 + 1U;
                continue;
            }
            return _S871 / end_1;
        }
        clear_1 = true;
        stepIt_1 = stepIt_1 + 1U;
    }
    return 1.0f;
}

void GiCacheUnpackFaces_0(uint4  words_0[int(3)], out float3  faces_2[int(6)])
{
    float  halves_0[int(18)];
    uint wordIt_1 = 0U;
    for(;;)
    {
        if(wordIt_1 < 9U)
        {
        }
        else
        {
            break;
        }
        float2 pair_0 = GiUnpackHalf2_0(words_0[wordIt_1 / 4U][wordIt_1 % 4U]);
        uint _S874 = wordIt_1 * 2U;
        halves_0[_S874] = pair_0.x;
        halves_0[_S874 + 1U] = pair_0.y;
        wordIt_1 = wordIt_1 + 1U;
    }
    uint faceIt_0 = 0U;
    for(;;)
    {
        if(faceIt_0 < 6U)
        {
        }
        else
        {
            break;
        }
        uint _S875 = faceIt_0 * 3U;
        faces_2[faceIt_0] = float3(halves_0[_S875], halves_0[_S875 + 1U], halves_0[_S875 + 2U]);
        faceIt_0 = faceIt_0 + 1U;
    }
    return;
}

void GiWorldLoadFaces_0(uint cell_6, out float3  faces_3[int(6)], uint first_12)
{
    uint4  words_1[int(3)];
    uint wordIt_2 = 0U;
    for(;;)
    {
        if(wordIt_2 < 12U)
        {
        }
        else
        {
            break;
        }
        uint _S876 = wordIt_2 / 4U;
        uint _S877 = wordIt_2 % 4U;
        uint _S878;
        if(wordIt_2 < 9U)
        {
            _S878 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_6, first_12 + wordIt_2)];
        }
        else
        {
            _S878 = 0U;
        }
        words_1[_S876][_S877] = _S878;
        wordIt_2 = wordIt_2 + 1U;
    }
    GiCacheUnpackFaces_0(words_1, faces_3);
    return;
}

float GiWorldLevelFaces_0(float3 position_71, float3 normal_69, uint bucket_8, uint level_18, GiClipView_0 clip_34, float3 lifted_0, float lift_0, float share_10, inout float3  sum_3[int(6)])
{
    float side_2 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_18);
    float3 coordinate_11 = position_71 / side_2 - 0.5f;
    int3 _S879 = int3(floor(coordinate_11));
    float3 _S880 = coordinate_11 - float3(_S879);
    uint _S881 = min(bucket_8, 5U) / 2U;
    float3  levelSum_0[int(6)];
    uint faceIt_1 = 0U;
    for(;;)
    {
        if(faceIt_1 < 6U)
        {
        }
        else
        {
            break;
        }
        levelSum_0[faceIt_1] = (float3)0.0f;
        faceIt_1 = faceIt_1 + 1U;
    }
    uint cornerIt_9 = 0U;
    float weightSum_0 = 0.0f;
    for(;;)
    {
        if(cornerIt_9 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_7 = int3(int(cornerIt_9 & 1U), int((cornerIt_9 >> int(1)) & 1U), int(cornerIt_9 >> int(2)));
        float3 weights_8 = lerp(1.0f - _S880, _S880, float3(corner_7));
        weights_8[_S881] = 1.0f;
        float weight_11 = weights_8.x * weights_8.y * weights_8.z;
        if(weight_11 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        int3 _S882 = _S879 + corner_7;
        uint cell_7 = GiWorldFind_0(_S882, level_18, bucket_8, false);
        if(cell_7 == 4294967295U)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float3 where_0 = GiWorldWhereOf_0(cell_7);
        float3 where_1;
        if((where_0.x) < -1.0f)
        {
            where_1 = (float3)0.5f;
        }
        else
        {
            where_1 = where_0;
        }
        float weight_12 = weight_11 * saturate((0.75f - abs(coordinate_11[_S881] + 0.5f - float(_S879[_S881] + corner_7[_S881]) - where_1[_S881])) / 0.5f);
        if(weight_12 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float weight_13 = weight_12 * min(float(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, 3U)]) / 16.0f, 1.0f) * saturate((192.0f - float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, 1U)])) / 128.0f);
        if(weight_13 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float3 target_2 = (float3(_S882) + where_1) * side_2;
        float weight_14 = weight_13 * GiWorldReach_0(clip_34, lifted_0, target_2 + normal_69 * (lift_0 - dot(target_2 - position_71, normal_69)));
        if(weight_14 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float3  cellFaces_0[int(6)];
        GiWorldLoadFaces_0(cell_7, cellFaces_0, 16U);
        faceIt_1 = 0U;
        for(;;)
        {
            if(faceIt_1 < 6U)
            {
            }
            else
            {
                break;
            }
            levelSum_0[faceIt_1] = levelSum_0[faceIt_1] + cellFaces_0[faceIt_1] * weight_14;
            faceIt_1 = faceIt_1 + 1U;
        }
        weightSum_0 = weightSum_0 + weight_14;
        cornerIt_9 = cornerIt_9 + 1U;
    }
    if(!(weightSum_0 > 9.9999997473787516e-05f))
    {
        return 0.0f;
    }
    float covered_4 = saturate(weightSum_0);
    faceIt_1 = 0U;
    for(;;)
    {
        if(faceIt_1 < 6U)
        {
        }
        else
        {
            break;
        }
        sum_3[faceIt_1] = sum_3[faceIt_1] + levelSum_0[faceIt_1] * (share_10 * covered_4 / weightSum_0);
        faceIt_1 = faceIt_1 + 1U;
    }
    return covered_4;
}

bool GiWorldFaces_0(float3 position_72, float3 normal_70, out float3  faces_4[int(6)], out float confidence_0)
{
    uint faceIt_2 = 0U;
    for(;;)
    {
        if(faceIt_2 < 6U)
        {
        }
        else
        {
            break;
        }
        faces_4[faceIt_2] = (float3)0.0f;
        faceIt_2 = faceIt_2 + 1U;
    }
    confidence_0 = 0.0f;
    uint frameIndex_15 = gPushConstants_0.frameIndex_0;
    bool _S883;
    if(Skipped_0(4U))
    {
        _S883 = true;
    }
    else
    {
        _S883 = (gSetModelInstances_gGi_0[frameIndex_15][int(0)].worldOn_0) == 0U;
    }
    if(_S883)
    {
        return false;
    }
    uint _S884 = gSetModelInstances_gGi_0[frameIndex_15][int(0)].worldLevelCount_0 - 1U;
    float _S885 = min(GiWorldClipLevel_0(position_72), float(_S884));
    uint _S886 = GiWorldBucket_0(normal_70);
    uint lower_0 = uint(floor(_S885));
    float _S887 = _S885 - float(lower_0);
    GiClipView_0 clip_35 = GiClipViewAt_0(GiFinestClipHolding_0(position_72, gSetModelInstances_gGi_0[frameIndex_15][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_35.volumeOrigin_1.w;
    float3 _S888 = position_72 + normal_70 * lift_1;
    uint passIt_0 = 0U;
    for(;;)
    {
        if(passIt_0 < 2U)
        {
        }
        else
        {
            break;
        }
        uint _S889 = min(lower_0 + passIt_0, _S884);
        float share_11;
        if(passIt_0 == 0U)
        {
            share_11 = 1.0f - _S887;
        }
        else
        {
            share_11 = _S887;
        }
        if(share_11 <= 0.0f)
        {
            passIt_0 = passIt_0 + 1U;
            continue;
        }
        float _S890 = GiWorldLevelFaces_0(position_72, normal_70, _S886, _S889, clip_35, _S888, lift_1, share_11, faces_4);
        confidence_0 = confidence_0 + share_11 * _S890;
        passIt_0 = passIt_0 + 1U;
    }
    if(!(confidence_0 > 9.9999997473787516e-05f))
    {
        return false;
    }
    faceIt_2 = 0U;
    for(;;)
    {
        if(faceIt_2 < 6U)
        {
        }
        else
        {
            break;
        }
        faces_4[faceIt_2] = faces_4[faceIt_2] / confidence_0;
        faceIt_2 = faceIt_2 + 1U;
    }
    confidence_0 = saturate(confidence_0);
    return true;
}

GiSample_0 GiWorldBlend_0(GiSample_0 sample_10, float3 position_73, float3 normal_71)
{
    GiSample_0 _S891 = sample_10;
    float3  faces_5[int(6)];
    float confidence_1;
    bool _S892 = GiWorldFaces_0(position_73, normal_71, faces_5, confidence_1);
    if(!_S892)
    {
        return _S891;
    }
    float keep_0;
    if(_S891.valid_1)
    {
        keep_0 = 1.0f - confidence_1;
    }
    else
    {
        keep_0 = 0.0f;
    }
    float take_0 = 1.0f - keep_0;
    _S891.r_5 = _S891.r_5 * keep_0 + float4(faces_5[int(0)].x, faces_5[int(1)].x, faces_5[int(2)].x, faces_5[int(3)].x) * take_0;
    _S891.g_1 = _S891.g_1 * keep_0 + float4(faces_5[int(0)].y, faces_5[int(1)].y, faces_5[int(2)].y, faces_5[int(3)].y) * take_0;
    _S891.b_2 = _S891.b_2 * keep_0 + float4(faces_5[int(0)].z, faces_5[int(1)].z, faces_5[int(2)].z, faces_5[int(3)].z) * take_0;
    _S891.z_0 = _S891.z_0 * keep_0 + float4(faces_5[int(4)].x, faces_5[int(5)].x, faces_5[int(4)].y, faces_5[int(5)].y) * take_0;
    _S891.last_4.xy = _S891.last_4.xy * keep_0 + float2(faces_5[int(4)].z, faces_5[int(5)].z) * take_0;
    _S891.valid_1 = true;
    return _S891;
}

GiSample_0 GiSampleSurface_0(float3 position_74, float3 normal_72, float3 view_46, GiSeen_0 seen_10, bool retry_0, out bool moving_9, bool world_0)
{
    float3 bias_5 = GiSurfaceBias_1(position_74, normal_72, view_46, moving_9);
    GiSample_0 sample_11 = GiSampleAt_0(position_74, normal_72, bias_5, seen_10);
    bool _S893;
    if(retry_0)
    {
        _S893 = !sample_11.valid_1;
    }
    else
    {
        _S893 = false;
    }
    if(_S893)
    {
        _S893 = sample_11.inside_0;
    }
    else
    {
        _S893 = false;
    }
    GiSample_0 sample_12;
    if(_S893)
    {
        sample_12 = GiSampleAt_0(position_74, normal_72, bias_5 * 2.0f, seen_10);
    }
    else
    {
        sample_12 = sample_11;
    }
    if(world_0)
    {
        _S893 = !moving_9;
    }
    else
    {
        _S893 = false;
    }
    if(_S893)
    {
        GiSample_0 _S894 = GiWorldBlend_0(sample_12, position_74, normal_72);
        sample_12 = _S894;
    }
    return sample_12;
}

void GiMarkSeenHit_0(float3 position_75, float3 bias_6, float width_7)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) == 0U)
    {
        return;
    }
    uint _S895 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_12 = 0U;
    float remaining_7 = 1.0f;
    for(;;)
    {
        bool _S896;
        if(clipIt_12 < _S895)
        {
            _S896 = remaining_7 > 0.0f;
        }
        else
        {
            _S896 = false;
        }
        if(_S896)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_36 = GiClipViewAt_0(clipIt_12);
        float weight_15 = GiClipWeight_0(clip_36, position_75);
        if(weight_15 <= 0.0f)
        {
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        float remaining_8 = remaining_7 - remaining_7 * weight_15;
        uint period_0;
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clipIt_12].cacheSeenFrameCount_0) >= 8U)
        {
            period_0 = 8U;
        }
        else
        {
            period_0 = 1U;
        }
        float _S897 = clip_36.volumeOrigin_1.w;
        bool _S898;
        if(width_7 > _S897)
        {
            _S898 = true;
        }
        else
        {
            uint _S899 = clip_36.frameStamp_1 % period_0;
            _S898 = _S899 != 0U;
        }
        if(_S898)
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        int3 _S900 = int3(floor((position_75 + bias_6 * _S897 - clip_36.volumeOrigin_1.xyz) / _S897 / 4.0f));
        uint3 blocks_0 = GiLevelVoxels_0(clip_36.volumeSize_1.xyz, 2U);
        if(!GiInside_0(_S900, blocks_0))
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        uint index_17 = clip_36.flagFirst_1 + GiVoxelIndex_0(uint3(_S900), blocks_0) * 3U + 2U;
        if(gSetModelInstances_gGiFlags_0[index_17] != (clip_36.frameStamp_1))
        {
            gSetModelInstances_gGiFlags_0[index_17] = clip_36.frameStamp_1;
        }
        remaining_7 = remaining_8;
        clipIt_12 = clipIt_12 + 1U;
    }
    return;
}

float GiLookupTrust_0(GiSample_0 sample_13)
{
    float _S901;
    if(sample_13.valid_1)
    {
        _S901 = saturate(sample_13.last_4.w / 0.20000000298023224f);
    }
    else
    {
        _S901 = 0.0f;
    }
    return _S901;
}

float2 TracedRandom_1(uint2 pixel_10)
{
    return TracedRandom_0(pixel_10, TracedFrame_0());
}

GiScreen_0 GiScreenNone_0()
{
    float4x4 _S902 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S903 = (float4)0.0f;
    ViewData_0 _S904 = { _S902, _S903, _S902, _S903, _S902, _S903, _S903, 0.0f, 0.0f, 0.0f, 0U, 0U, 0U, 0U, 0U };
    int2 _S905 = (int2)int(0);
    float3 _S906 = (float3)0.0f;
    GiScreen_0 screen_6;
    screen_6.valid_0 = false;
    screen_6.view_12 = _S904;
    screen_6.pixel_0 = _S905;
    screen_6.position_8 = _S906;
    screen_6.normal_11 = _S906;
    screen_6.metersPerPixel_0 = 0.0f;
    screen_6.turn_0 = 0U;
    screen_6.around_0 = _S906;
    screen_6.valid_0 = false;
    screen_6.around_0 = (float3)-1.0f;
    return screen_6;
}

float3 TracedNearLight_0(GiData_0 gi_27, float3 position_76, float3 normal_73, float bias_7, float voxel_21, float3 fallback_0)
{
    float2 _S907 = TracedRandom_1(gFragmentPixel_0 + uint2(17U, 59U));
    float3 t_7;
    float3 b_6;
    ShadowBasis_0(normal_73, t_7, b_6);
    float3 _S908 = (float3)0.0f;
    uint rayIt_0 = 0U;
    float3 light_26 = _S908;
    float known_0 = 0.0f;
    for(;;)
    {
        if(rayIt_0 < 1U)
        {
        }
        else
        {
            break;
        }
        float2 u_8 = frac(_S907 + float(rayIt_0) * float2(0.75487768650054932f, 0.56984031200408936f));
        float _S909 = 6.2831854820251465f * u_8.y;
        float2 disk_1 = sqrt(u_8.x) * float2(cos(_S909), sin(_S909));
        float4 ray_5 = GiNearTrace_1(gi_27, position_76, normal_73, normalize(disk_1.x * t_7 + disk_1.y * b_6 + sqrt(max(1.0f - dot(disk_1, disk_1), 0.0f)) * normal_73), bias_7, voxel_21, false, GiScreenNone_0());
        if((ray_5.w) < 0.0f)
        {
            rayIt_0 = rayIt_0 + 1U;
            continue;
        }
        float known_1 = known_0 + 1.0f;
        light_26 = light_26 + ray_5.xyz;
        known_0 = known_1;
        rayIt_0 = rayIt_0 + 1U;
    }
    if(known_0 > 0.0f)
    {
        light_26 = light_26 / known_0;
    }
    else
    {
        light_26 = fallback_0;
    }
    return light_26;
}

void TracedIndirect_0(float3 position_77, float3 normal_74, float3 direction_36, float roughness_23, float3 nearNormal_1, float nearBias_1, float width_8, out float3 indirect_2, out float3 specularRadiance_0)
{
    float3 reflected_2 = DominantDirection_0(normal_74, reflect(direction_36, normal_74), roughness_23);
    specularRadiance_0 = EnvironmentRadiance_1(int(0), reflected_2, roughness_23);
    bool _S910 = TracedIndirectSeen_0(position_77, normal_74, indirect_2);
    if(_S910)
    {
        float3 luminance_0 = float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f);
        specularRadiance_0 = lerp(specularRadiance_0 * saturate(dot(indirect_2, luminance_0) / max(dot(EnvironmentIrradiance_0(int(0), normal_74), luminance_0), 9.9999997473787516e-05f)), indirect_2, (float3)smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_23));
        if(TracedGlossyHere_0())
        {
            return;
        }
        GiData_0 _S911 = GiClip_0(0U);
        uint clipIt_13 = 0U;
        for(;;)
        {
            if(clipIt_13 < (_S911.clipCount_0))
            {
            }
            else
            {
                break;
            }
            GiData_0 clip_37 = GiClip_0(clipIt_13);
            int3 _S912 = int3(floor(GiVoxelCoordinate_0(clip_37, position_77 + normal_74 * (0.5f * clip_37.volumeOrigin_0.w), 0U)));
            if(!GiInside_0(_S912, GiLevelSize_0(clip_37, 0U)))
            {
                clipIt_13 = clipIt_13 + 1U;
                continue;
            }
            GiSample_0 held_2 = GiSampleVoxel_0(GiClipViewAt_0(clipIt_13), _S912);
            if(held_2.valid_1)
            {
                specularRadiance_0 = GiEvaluate_0(held_2, reflected_2);
            }
            break;
        }
        return;
    }
    GiData_0 gi_28 = GiClip_0(0U);
    bool single_0;
    if(nearBias_1 > 0.0f)
    {
        single_0 = (gi_28.enabled_1) != 0U;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        single_0 = (gi_28.nearReach_0) > 0.0f;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        single_0 = GiTracesBvh_0(gi_28);
    }
    else
    {
        single_0 = false;
    }
    float voxel_22;
    if(single_0)
    {
        voxel_22 = GiNearVoxelSize_0(position_77);
    }
    else
    {
        voxel_22 = 0.0f;
    }
    bool moving_10 = false;
    if((gi_28.enabled_1) != 0U)
    {
        single_0 = (gi_28.trace_0) == 1U;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        single_0 = (gi_28.cacheRayCount_0) != 0U;
    }
    else
    {
        single_0 = false;
    }
    GiSample_0 sample_14;
    bool _S913;
    if(single_0)
    {
        bool _S914 = GiHitSample_0(gi_28, position_77, nearNormal_1, position_77 - direction_36, sample_14);
        _S913 = _S914;
    }
    else
    {
        _S913 = false;
    }
    if(!_S913)
    {
        GiSeen_0 _S915 = GiSeenNone_0();
        GiSeen_0 seen_11;
        if(!single_0)
        {
            GiSeen_0 _S916 = GiSeenAt_0(position_77, normal_74);
            seen_11 = _S916;
        }
        else
        {
            seen_11 = _S915;
        }
        GiSample_0 _S917 = GiSampleSurface_0(position_77, normal_74, - direction_36, seen_11, voxel_22 <= 0.0f, moving_10, false);
        sample_14 = _S917;
    }
    if(TracedGlossyHere_0())
    {
        single_0 = width_8 >= 0.0f;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        single_0 = !moving_10;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        GiMarkSeenHit_0(position_77, GiSurfaceBias_0(normal_74, - direction_36, false), width_8);
    }
    float trust_0;
    if(voxel_22 > 0.0f)
    {
        trust_0 = GiLookupTrust_0(sample_14);
    }
    else
    {
        trust_0 = 1.0f;
    }
    float3 _S918;
    if(sample_14.valid_1)
    {
        _S918 = GiEvaluate_0(sample_14, normal_74);
    }
    else
    {
        float _S919;
        if(sample_14.inside_0)
        {
            _S919 = 0.0f;
        }
        else
        {
            _S919 = -1.0f;
        }
        _S918 = (float3)_S919;
    }
    indirect_2 = _S918;
    if((_S918.x) >= 0.0f)
    {
        if(trust_0 < 1.0f)
        {
            float3 _S920 = TracedNearLight_0(gi_28, position_77, nearNormal_1, nearBias_1, voxel_22, indirect_2);
            indirect_2 = lerp(_S920, indirect_2, (float3)trust_0);
        }
        specularRadiance_0 = lerp(indirect_2, GiEvaluate_0(sample_14, reflected_2), (float3)trust_0);
    }
    else
    {
        indirect_2 = EnvironmentIrradiance_0(int(0), normal_74);
    }
    return;
}

float TracedGlossyDensity_0(float3 normal_75, float3 view_47, float alpha_6, float3 direction_37)
{
    if((dot(normal_75, direction_37)) <= 0.0f)
    {
        return 0.0f;
    }
    float _S921 = max(dot(normal_75, view_47), 9.9999997473787516e-05f);
    float nDotH_3 = saturate(dot(normal_75, normalize(view_47 + direction_37)));
    float alpha2_2 = alpha_6 * alpha_6;
    float d_10 = nDotH_3 * nDotH_3 * (alpha2_2 - 1.0f) + 1.0f;
    return 2.0f * _S921 / (_S921 + sqrt(alpha2_2 + (1.0f - alpha2_2) * _S921 * _S921)) * alpha2_2 / (3.1415927410125732f * d_10 * d_10) / (4.0f * _S921);
}

float3 TracedLobeLights_0(TracedLobe_0 at_17)
{
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    bool cells_2;
    uint2 _S922 = TracedLightRange_0(at_17.position_36, cells_2);
    float _S923 = 0.0010000000474974513f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].exposure_1, 9.99999997475242708e-07f);
    float3 _S924 = (float3)0.0f;
    uint lightIt_3 = 0U;
    float3 total_6 = _S924;
    for(;;)
    {
        if(lightIt_3 < (_S922.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_5;
        if(cells_2)
        {
            lightIndex_5 = gSetModelInstances_gGiLightIndices_0[frameIndex_16].Load(_S922.x + lightIt_3);
        }
        else
        {
            lightIndex_5 = lightIt_3;
        }
        LightData_0 light_27 = gSetModelInstances_gLights_0.Load(lightIndex_5);
        float3 toLight_12;
        float falloff_1 = LightFalloff_0(light_27, at_17.position_36, toLight_12);
        bool _S925;
        if(falloff_1 <= 0.0f)
        {
            _S925 = true;
        }
        else
        {
            _S925 = (dot(at_17.geometryNormal_7, toLight_12)) <= 0.0f;
        }
        if(_S925)
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 gives_0 = at_17.through_4 * TracedGlossyDensity_0(at_17.normal_33, at_17.view_35, at_17.alpha_1, toLight_12) * light_27.intensity_0.xyz * falloff_1;
        if(!((dot(gives_0, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f))) >= _S923))
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float reach_5;
        if((light_27.type_0) == 0U)
        {
            reach_5 = 1.00000001504746622e+30f;
        }
        else
        {
            reach_5 = distance(light_27.positionRange_0.xyz, at_17.position_36) - at_17.push_0;
        }
        float _S926 = ShadowOccluder_0(at_17.position_36 + at_17.geometryNormal_7 * at_17.push_0, toLight_12, reach_5, true);
        if(_S926 >= 0.0f)
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        total_6 = total_6 + gives_0;
        lightIt_3 = lightIt_3 + 1U;
    }
    return total_6;
}

float EmitterWalk_0(float3 position_78, float3 normal_76, float3 point_13, out uint triangle_3)
{
    triangle_3 = 4294967295U;
    uint node_2 = 0U;
    uint depthIt_1 = 0U;
    float probability_3 = 1.0f;
    for(;;)
    {
        if(depthIt_1 < 64U)
        {
        }
        else
        {
            break;
        }
        uint bits_4 = asuint(gSetGlobalBuffers_gEmitterTree_0.Load(node_2).axis_0.w);
        if((bits_4 & 2147483648U) != 0U)
        {
            triangle_3 = bits_4 & 1073741823U;
            return probability_3;
        }
        uint second_1 = bits_4 & 1073741823U;
        uint _S927 = node_2 + 1U;
        EmitterNode_0 firstNode_0 = gSetGlobalBuffers_gEmitterTree_0.Load(_S927);
        EmitterNode_0 secondNode_0 = gSetGlobalBuffers_gEmitterTree_0.Load(second_1);
        float first_13 = EmitterImportance_0(firstNode_0, position_78, normal_76);
        float other_5 = EmitterImportance_0(secondNode_0, position_78, normal_76);
        float _S928 = first_13 + other_5;
        if(!(_S928 > 0.0f))
        {
            return 0.0f;
        }
        float3 _S929 = (float3)0.0f;
        float3 _S930 = max(max(firstNode_0.low_0.xyz - point_13, point_13 - firstNode_0.high_0.xyz), _S929);
        float3 _S931 = max(max(secondNode_0.low_0.xyz - point_13, point_13 - secondNode_0.high_0.xyz), _S929);
        bool toFirst_0 = (dot(_S930, _S930)) <= (dot(_S931, _S931));
        float _S932;
        if(toFirst_0)
        {
            _S932 = first_13;
        }
        else
        {
            _S932 = other_5;
        }
        float probability_4 = probability_3 * (_S932 / _S928);
        if(toFirst_0)
        {
            node_2 = _S927;
        }
        else
        {
            node_2 = second_1;
        }
        depthIt_1 = depthIt_1 + 1U;
        probability_3 = probability_4;
    }
    return 0.0f;
}

float EmitterDensity_0(float3 position_79, float3 normal_77, float3 point_14)
{
    uint triangle_4;
    float probability_5 = EmitterWalk_0(position_79, normal_77, point_14, triangle_4);
    if(!(probability_5 > 0.0f))
    {
        return 0.0f;
    }
    EmitterTriangle_0 emitter_1 = gSetGlobalBuffers_gEmitters_0.Load(triangle_4);
    float3 across_3 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S933 = max(length(across_3), 1.00000000317107685e-30f);
    float3 offset_6 = point_14 - position_79;
    float distance2_2 = dot(offset_6, offset_6);
    float cosine_5 = - dot(across_3 / _S933, offset_6 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));
    float cosine_6;
    if(((asuint(emitter_1.edge2_0.w)) & 1U) != 0U)
    {
        cosine_6 = abs(cosine_5);
    }
    else
    {
        cosine_6 = cosine_5;
    }
    if(cosine_6 > 0.0f)
    {
        cosine_6 = probability_5 / (0.5f * _S933) * distance2_2 / cosine_6;
    }
    else
    {
        cosine_6 = 0.0f;
    }
    return cosine_6;
}

float3 TracedGlossyEmitters_0(float3 position_80, float3 geometryNormal_12, float3 normal_78, float3 view_48, float alpha_7, float push_2, float nearest2_5, float3 take_1, float least_2, uint2 pixel_11, bool balanced_0)
{
    EmitterRandom_0 random_12 = EmitterRandomAt_0(pixel_11 ^ uint2(32586U, 7047U), TracedFrame_0());
    EmitterReservoir_0 reservoir_5 = EmitterEmpty_0();
    EmitterPoint_0 chosen_2;
    float3 _S934 = (float3)0.0f;
    chosen_2.position_51 = _S934;
    chosen_2.normal_51 = _S934;
    chosen_2.emission_7 = _S934;
    chosen_2.area_1 = 0.0f;
    chosen_2.doubleSided_0 = false;
    float chosenGives_0 = 0.0f;
    float chosenLobe_0 = 0.0f;
    uint candidateIt_3 = 0U;
    for(;;)
    {
        if(candidateIt_3 < 1U)
        {
        }
        else
        {
            break;
        }
        float probability_6;
        uint triangle_5 = EmitterPick_0(random_12, position_80, normal_78, probability_6);
        float2 barycentrics_6 = EmitterBarycentrics_0(random_12);
        if(triangle_5 == 4294967295U)
        {
            candidateIt_3 = candidateIt_3 + 1U;
            continue;
        }
        EmitterPoint_0 point_15 = EmitterPointAt_0(triangle_5, barycentrics_6);
        float3 offset_7 = point_15.position_51 - position_80;
        float distance2_3 = dot(offset_7, offset_7);
        float3 toPoint_4 = offset_7 * rsqrt(max(distance2_3, 1.00000000317107685e-30f));
        float emitted_2 = - dot(point_15.normal_51, toPoint_4);
        float emitted_3;
        if(point_15.doubleSided_0)
        {
            emitted_3 = abs(emitted_2);
        }
        else
        {
            emitted_3 = emitted_2;
        }
        float lobe_2;
        if((dot(geometryNormal_12, toPoint_4)) > 0.0f)
        {
            lobe_2 = TracedGlossyDensity_0(normal_78, view_48, alpha_7, toPoint_4);
        }
        else
        {
            lobe_2 = 0.0f;
        }
        float gives_1 = lobe_2 * max(emitted_3, 0.0f) / max(distance2_3, nearest2_5);
        float target_3 = EmitterLuminance_0(point_15.emission_7) * gives_1;
        bool _S935 = EmitterReservoir_Add_0(reservoir_5, triangle_5, barycentrics_6, target_3, target_3 * point_15.area_1 / max(probability_6, 1.00000000317107685e-30f), random_12);
        float chosenGives_1;
        float chosenLobe_1;
        if(_S935)
        {
            chosen_2 = point_15;
            chosenGives_1 = gives_1;
            chosenLobe_1 = lobe_2;
        }
        else
        {
            chosenGives_1 = chosenGives_0;
            chosenLobe_1 = chosenLobe_0;
        }
        chosenGives_0 = chosenGives_1;
        chosenLobe_0 = chosenLobe_1;
        candidateIt_3 = candidateIt_3 + 1U;
    }
    reservoir_5.count_7 = 1.0f;
    EmitterReservoir_Finish_0(reservoir_5);
    if((reservoir_5.triangle_0) == 4294967295U)
    {
        return _S934;
    }
    float3 estimate_0 = chosen_2.emission_7 * chosenGives_0 * reservoir_5.weight_7;
    float3 estimate_1;
    if(balanced_0)
    {
        float light_28 = EmitterDensity_0(position_80, normal_78, chosen_2.position_51);
        estimate_1 = estimate_0 * (light_28 / (light_28 + chosenLobe_0));
    }
    else
    {
        estimate_1 = estimate_0;
    }
    float takes_0 = EmitterLuminance_0(take_1 * estimate_1);
    if(takes_0 < least_2)
    {
        float chance_0 = takes_0 / least_2;
        float _S936 = EmitterRandom_Next_0(random_12);
        if(!(_S936 < chance_0))
        {
            return _S934;
        }
        estimate_1 = estimate_1 / chance_0;
    }
    float3 origin_22 = position_80 + geometryNormal_12 * push_2;
    float3 ray_6 = chosen_2.position_51 - origin_22;
    float span_2 = length(ray_6);
    float _S937 = ShadowOccluder_0(origin_22, ray_6 / max(span_2, 1.00000000317107685e-30f), span_2 * 0.99900001287460327f, (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).movingBvh_1) != 0U);
    if(_S937 >= 0.0f)
    {
        return _S934;
    }
    return estimate_1;
}

float3 TracedPath_0(GlassPath_0 path_2, TracedCone_0 cone_4, float traveled_0, float roughness_24, uint queryCount_0, bool reflection_1, TracedLobe_0 lobe_3, float3 take_2, float least_3, out float t_8, out bool valid_3, out bool moving_11, out float3 highlights_0, out float3 own_0)
{
    uint lastDrawn_0;
    uint lobeIt_0;
    uint lobeCount_0;
    uint requestIt_0;
    bool reached_0;
    bool mirror_0;
    bool _S938;
    bool _S939;
    bool _S940;
    bool _S941;
    bool _S942;
    bool fromGlass_1;
    bool _S943;
    bool _S944;
    bool mirroring_0;
    bool going_0;
    float3 light_29;
    float3 direction_38;
    float3 light_30;
    float share_12;
    GlassPath_0 _S945 = path_2;
    TracedCone_0 _S946 = cone_4;
    uint _S947 = gPushConstants_0.frameIndex_0;
    float3 _S948 = (float3)0.0f;
    t_8 = 60000.0f;
    valid_3 = false;
    moving_11 = false;
    bool _S949 = !reflection_1;
    BvhHit_0 _S950 = BvhNothing_0(1.00000001504746622e+30f);
    gTracedHitEmission_0 = _S948;
    gTracedHitEmitter_0 = false;
    TracedLobe_0  lobes_0[int(5)];
    lobes_0[int(0)] = lobe_3;
    uint lastDrawn_1;
    if(lobe_3.drawn_2)
    {
        lastDrawn_1 = 0U;
    }
    else
    {
        lastDrawn_1 = 4294967295U;
    }
    uint _S951 = MetalBounceCount_0(reflection_1);
    TracedCone_0 mirrorCone_0 = _S946;
    TracedIndirectRequest_0 _S952 = TracedIndirectNone_0();
    TracedIndirectRequest_0  requests_0[int(2)];
    requests_0[int(0)] = _S952;
    requests_0[int(1)] = _S952;
    bool going_1 = true;
    bool mirroring_1 = false;
    float3 mirrorOrigin_0 = _S948;
    float3 mirrorDirection_0 = _S948;
    BvhHit_0 hit_18 = _S950;
    bool fromGlass_2 = _S949;
    float3 mirrorWeight_0 = _S948;
    uint queryIt_0 = 0U;
    uint bounceIt_0 = queryCount_0;
    uint bouncesLeft_0 = _S951;
    uint lobeCount_1 = 1U;
    float _S953 = traveled_0;
    float3 light_31 = _S948;
    for(;;)
    {
        bool mirroring_2 = mirroring_1;
        float3 mirrorOrigin_1 = mirrorOrigin_0;
        float3 mirrorDirection_1 = mirrorDirection_0;
        bool reached_1 = false;
        bool mirror_1 = false;
        BvhHit_0 hit_19 = hit_18;
        bool fromGlass_3 = fromGlass_2;
        float3 mirrorWeight_1 = mirrorWeight_0;
        lastDrawn_0 = lastDrawn_1;
        uint queryIt_1 = queryIt_0;
        lobeIt_0 = bounceIt_0;
        uint bouncesLeft_1 = bouncesLeft_0;
        uint lobeCount_2 = lobeCount_1;
        float _S954 = _S953;
        [loop]
        for(;;)
        {
            bool _S955;
            if(queryIt_1 < lobeIt_0)
            {
                if(going_1)
                {
                    _S955 = true;
                }
                else
                {
                    _S955 = mirroring_2;
                }
            }
            else
            {
                _S955 = false;
            }
            if(_S955)
            {
            }
            else
            {
                reached_0 = reached_1;
                mirror_0 = mirror_1;
                hit_18 = hit_19;
                mirroring_0 = mirroring_2;
                queryIt_0 = queryIt_1;
                break;
            }
            bool _S956 = GlassReflectionsOn_0();
            if(_S956)
            {
                reached_0 = mirroring_2;
            }
            else
            {
                reached_0 = false;
            }
            if(reached_0)
            {
                light_29 = mirrorOrigin_1;
            }
            else
            {
                light_29 = _S945.origin_14;
            }
            if(reached_0)
            {
                direction_38 = mirrorDirection_1;
            }
            else
            {
                direction_38 = _S945.direction_25;
            }
            if(!reached_0)
            {
                lobeCount_0 = 4U;
            }
            else
            {
                lobeCount_0 = 0U;
            }
            uint instance_8;
            BvhHit_0 _S957 = BvhTraceInstances_0(light_29, direction_38, 1.00000001504746622e+30f, false, 3U | lobeCount_0, instance_8);
            if(instance_8 == 2U)
            {
                mirror_0 = true;
            }
            else
            {
                mirror_0 = instance_8 == 3U;
            }
            if(reached_0)
            {
                _S938 = true;
            }
            else
            {
                _S938 = !mirror_0;
            }
            if(reached_0)
            {
                uint _S958 = queryIt_1 + 1U;
                bool _S959 = reached_0;
                reached_0 = _S938;
                mirror_0 = _S959;
                hit_18 = _S957;
                mirroring_0 = false;
                queryIt_0 = _S958;
                break;
            }
            bool _S960 = queryIt_1 == 0U;
            if(_S960)
            {
                _S939 = BvhHitSomething_0(_S957);
            }
            else
            {
                _S939 = false;
            }
            if(_S939)
            {
                t_8 = _S957.t_0;
            }
            TracedLobe_0 bounce_4;
            if(!mirror_0)
            {
                _S940 = bouncesLeft_1 > 0U;
            }
            else
            {
                _S940 = false;
            }
            if(_S940)
            {
                _S941 = (queryIt_1 + 1U) < lobeIt_0;
            }
            else
            {
                _S941 = false;
            }
            if(_S941)
            {
                bool _S961 = TracedMirror_0(_S945, _S957, lobeCount_2 - 1U, _S946.width_3 + _S946.spread_0 * (_S954 + _S957.t_0), bounce_4);
                _S942 = _S961;
            }
            else
            {
                _S942 = false;
            }
            float3 mirrorDirection_2;
            float3 mirrorWeight_2;
            if(_S942)
            {
                uint _S962 = bouncesLeft_1 - 1U;
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S957.moves_0;
                }
                moving_11 = fromGlass_1;
                float _S963 = _S946.width_3 + _S946.spread_0 * (_S954 + _S957.t_0);
                _S946.width_3 = _S963;
                bounce_4.push_0 = max(1.5f * _S963, 9.9999997473787516e-05f * _S957.t_0);
                _S946.spread_0 = _S946.spread_0 + bounce_4.alpha_1;
                lobes_0[lobeCount_2] = bounce_4;
                uint _S964 = lobeCount_2 + 1U;
                going_0 = true;
                mirroring_0 = false;
                light_30 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                reached_1 = false;
                fromGlass_3 = false;
                mirrorWeight_2 = mirrorWeight_1;
                lastDrawn_0 = lobeCount_2;
                bouncesLeft_1 = _S962;
                lobeCount_2 = _S964;
                _S954 = 0.0f;
                uint _S965 = queryIt_1 + 1U;
                going_1 = going_0;
                mirroring_2 = mirroring_0;
                mirrorOrigin_1 = light_30;
                mirrorDirection_1 = mirrorDirection_2;
                mirror_1 = reached_0;
                hit_19 = _S957;
                mirrorWeight_1 = mirrorWeight_2;
                queryIt_1 = _S965;
                continue;
            }
            if(mirror_0)
            {
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S957.moves_0;
                }
                moving_11 = fromGlass_1;
                GlassSurface_0 surface_15 = GlassSurfaceAt_0(_S945.origin_14, _S945.direction_25, _S957, _S947);
                if(reflection_1)
                {
                    _S943 = _S960;
                }
                else
                {
                    _S943 = false;
                }
                if(_S943)
                {
                    if(TransmissionSolid_0(surface_15.material_0.transmission_0.y))
                    {
                        _S944 = !_S957.frontFace_0;
                    }
                    else
                    {
                        _S944 = false;
                    }
                    _S945.inside_1 = _S944;
                    if(_S944)
                    {
                        light_30 = surface_15.material_0.attenuationColor_0.xyz;
                    }
                    else
                    {
                        light_30 = (float3)1.0f;
                    }
                    _S945.attenuationColor_2 = light_30;
                    if(_S945.inside_1)
                    {
                        share_12 = surface_15.material_0.transmission_0.z;
                    }
                    else
                    {
                        share_12 = 0.0f;
                    }
                    _S945.attenuationDistance_1 = share_12;
                    if(!_S945.inside_1)
                    {
                        mirroring_0 = !_S956;
                    }
                    else
                    {
                        mirroring_0 = false;
                    }
                    if(mirroring_0)
                    {
                        float glassRoughness_0;
                        if(((surface_15.material_0.flags_0) & 32U) != 0U)
                        {
                            TextureView_0 textureView_4 = gSetMaterial_gTextureViews_0.Load(surface_15.material_0.metallicRoughnessView_0);
                            float4 _S966 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_15.texCoord01_9), 0.0f);
                            glassRoughness_0 = surface_15.material_0.roughness_0 * _S966.x;
                        }
                        else
                        {
                            glassRoughness_0 = surface_15.material_0.roughness_0;
                        }
                        float _S967 = max(dot(surface_15.normal_39, - _S945.direction_25), 9.9999997473787516e-05f);
                        requests_0[int(0)].wanted_0 = true;
                        requests_0[int(0)].position_37 = surface_15.position_39;
                        requests_0[int(0)].normal_34 = surface_15.normal_39;
                        requests_0[int(0)].direction_23 = _S945.direction_25;
                        requests_0[int(0)].roughness_16 = glassRoughness_0;
                        requests_0[int(0)].nearNormal_0 = surface_15.normal_39;
                        requests_0[int(0)].nearBias_0 = 0.0f;
                        requests_0[int(0)].width_4 = -1.0f;
                        requests_0[int(0)].diffuse_1 = _S948;
                        requests_0[int(0)].specular_1 = EnvironmentBrdf_0((float3)surface_15.f0_5, 1.0f, glassRoughness_0, _S967);
                    }
                }
                float _S968 = _S954 + _S957.t_0;
                if(_S956)
                {
                    _S944 = !_S945.inside_1;
                }
                else
                {
                    _S944 = false;
                }
                if(_S944)
                {
                    float fresnel_1 = FresnelSchlick_0((float3)surface_15.f0_5, 1.0f, saturate(dot(- _S945.direction_25, surface_15.normal_39))).x;
                    if(TransmissionSolid_0(surface_15.material_0.transmission_0.y))
                    {
                        share_12 = fresnel_1;
                    }
                    else
                    {
                        share_12 = 2.0f * fresnel_1 / (1.0f + fresnel_1);
                    }
                    uint _S969 = lobeIt_0 + 1U;
                    float3 _S970 = surface_15.position_39 + surface_15.normal_39 * surface_15.eps_0;
                    float3 _S971 = reflect(_S945.direction_25, surface_15.normal_39);
                    float3 _S972 = _S945.throughput_0 * share_12;
                    mirrorCone_0 = _S946;
                    mirrorCone_0.width_3 = mirrorCone_0.width_3 + _S946.spread_0 * _S968;
                    mirroring_0 = true;
                    light_30 = _S970;
                    mirrorDirection_2 = _S971;
                    mirrorWeight_2 = _S972;
                    requestIt_0 = _S969;
                }
                else
                {
                    mirroring_0 = false;
                    light_30 = mirrorOrigin_1;
                    mirrorDirection_2 = mirrorDirection_1;
                    mirrorWeight_2 = mirrorWeight_1;
                    requestIt_0 = lobeIt_0;
                }
                bool _S973 = GlassPathStep_0(_S945, surface_15, _S947, true);
                if(!_S973)
                {
                    valid_3 = true;
                    going_0 = false;
                }
                else
                {
                    going_0 = mirror_0;
                }
                fromGlass_1 = true;
                share_12 = _S968;
            }
            else
            {
                going_0 = mirror_0;
                mirroring_0 = false;
                light_30 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                fromGlass_1 = fromGlass_3;
                mirrorWeight_2 = mirrorWeight_1;
                requestIt_0 = lobeIt_0;
                share_12 = _S954;
            }
            reached_1 = _S938;
            fromGlass_3 = fromGlass_1;
            lobeIt_0 = requestIt_0;
            _S954 = share_12;
            uint _S965 = queryIt_1 + 1U;
            going_1 = going_0;
            mirroring_2 = mirroring_0;
            mirrorOrigin_1 = light_30;
            mirrorDirection_1 = mirrorDirection_2;
            mirror_1 = reached_0;
            hit_19 = _S957;
            mirrorWeight_1 = mirrorWeight_2;
            queryIt_1 = _S965;
        }
        requests_0[int(1)] = _S952;
        if(reached_0)
        {
            if(mirror_0)
            {
                light_29 = mirrorOrigin_1;
            }
            else
            {
                light_29 = _S945.origin_14;
            }
            if(mirror_0)
            {
                direction_38 = mirrorDirection_1;
            }
            else
            {
                direction_38 = _S945.direction_25;
            }
            float3 seen_12;
            bool _S974 = !mirror_0;
            if(_S974)
            {
                _S938 = _S949;
            }
            else
            {
                _S938 = false;
            }
            if(_S938)
            {
                _S939 = lobeCount_2 == 1U;
            }
            else
            {
                _S939 = false;
            }
            if(_S939)
            {
                _S940 = BvhHitSomething_0(hit_18);
            }
            else
            {
                _S940 = false;
            }
            if(_S940)
            {
                _S941 = !hit_18.capped_0;
            }
            else
            {
                _S941 = false;
            }
            if(_S941)
            {
                bool _S975 = TracedScreenSeen_0(light_29 + direction_38 * hit_18.t_0, hit_18.normal_2, direction_38, (hit_18.flags_3) >> 8U, seen_12);
                _S942 = _S975;
            }
            else
            {
                _S942 = false;
            }
            if(_S942)
            {
                valid_3 = true;
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = hit_18.moves_0;
                }
                moving_11 = fromGlass_1;
                light_30 = light_31 + _S945.throughput_0 * seen_12;
                lobeCount_0 = lobeCount_2;
            }
            else
            {
                if(_S974)
                {
                    _S946.width_3 = _S946.width_3 + _S946.spread_0 * _S954;
                }
                float shadedT_0;
                bool shadedValid_0;
                bool shadedMoving_0;
                TracedCone_0 _S976;
                if(mirror_0)
                {
                    _S976 = mirrorCone_0;
                }
                else
                {
                    _S976 = _S946;
                }
                if(mirror_0)
                {
                    share_12 = 0.0f;
                }
                else
                {
                    share_12 = roughness_24;
                }
                if(mirror_0)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = fromGlass_3;
                }
                float3 radiance_14 = TracedShade_0(hit_18, light_29, direction_38, _S976, share_12, fromGlass_1, shadedT_0, shadedValid_0, shadedMoving_0, requests_0[int(1)]);
                if(moving_11)
                {
                    _S943 = true;
                }
                else
                {
                    _S943 = shadedMoving_0;
                }
                moving_11 = _S943;
                if(mirror_0)
                {
                    if(shadedValid_0)
                    {
                        light_30 = mirrorWeight_1 * radiance_14;
                    }
                    else
                    {
                        light_30 = _S948;
                    }
                    float3 light_32 = light_31 + light_30;
                    if(requests_0[int(1)].wanted_0)
                    {
                        _S944 = shadedValid_0;
                    }
                    else
                    {
                        _S944 = false;
                    }
                    requests_0[int(1)].wanted_0 = _S944;
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * mirrorWeight_1;
                    requests_0[int(1)].specular_1 = requests_0[int(1)].specular_1 * mirrorWeight_1;
                    gTracedHitEmission_0 = _S948;
                    gTracedHitEmitter_0 = false;
                    light_30 = light_32;
                    lobeCount_0 = lobeCount_2;
                }
                else
                {
                    valid_3 = shadedValid_0;
                    float3 light_33 = light_31 + _S945.throughput_0 * radiance_14;
                    gTracedHitEmission_0 = gTracedHitEmission_0 * _S945.throughput_0;
                    if(PathSamples_0())
                    {
                        _S944 = requests_0[int(1)].wanted_0;
                    }
                    else
                    {
                        _S944 = false;
                    }
                    if(_S944)
                    {
                        going_0 = (dot(requests_0[int(1)].specular_1, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f))) >= 0.10000000149011612f;
                    }
                    else
                    {
                        going_0 = false;
                    }
                    if(going_0)
                    {
                        TracedLobe_0 last_9;
                        last_9.position_36 = requests_0[int(1)].position_37;
                        last_9.geometryNormal_7 = requests_0[int(1)].nearNormal_0;
                        last_9.normal_33 = requests_0[int(1)].normal_34;
                        last_9.view_35 = - requests_0[int(1)].direction_23;
                        last_9.alpha_1 = max(requests_0[int(1)].roughness_16 * requests_0[int(1)].roughness_16, 0.0010000000474974513f);
                        last_9.push_0 = requests_0[int(1)].nearBias_0;
                        last_9.through_4 = requests_0[int(1)].specular_1 * _S945.throughput_0;
                        last_9.direction_22 = requests_0[int(1)].direction_23;
                        last_9.drawn_2 = false;
                        lobes_0[lobeCount_2] = last_9;
                        lobeCount_0 = lobeCount_2 + 1U;
                    }
                    else
                    {
                        lobeCount_0 = lobeCount_2;
                    }
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * _S945.throughput_0;
                    requests_0[int(1)].specular_1 = requests_0[int(1)].specular_1 * _S945.throughput_0;
                    light_30 = light_33;
                }
            }
        }
        else
        {
            light_30 = light_31;
            lobeCount_0 = lobeCount_2;
        }
        requestIt_0 = 0U;
        light_29 = light_30;
        [loop]
        for(;;)
        {
            if(requestIt_0 < 2U)
            {
            }
            else
            {
                break;
            }
            TracedIndirectRequest_0 request_1 = requests_0[requestIt_0];
            if(!requests_0[requestIt_0].wanted_0)
            {
                requestIt_0 = requestIt_0 + 1U;
                continue;
            }
            float3 indirect_3;
            float3 specularRadiance_1;
            TracedIndirect_0(request_1.position_37, request_1.normal_34, request_1.direction_23, request_1.roughness_16, request_1.nearNormal_0, request_1.nearBias_0, request_1.width_4, indirect_3, specularRadiance_1);
            light_29 = light_29 + (request_1.diffuse_1 * indirect_3 + request_1.specular_1 * specularRadiance_1);
            requestIt_0 = requestIt_0 + 1U;
        }
        requests_0[int(0)] = _S952;
        if(!GlassReflectionsOn_0())
        {
            _S938 = true;
        }
        else
        {
            _S938 = !reached_0;
        }
        if(_S938)
        {
            _S939 = true;
        }
        else
        {
            _S939 = !mirror_0;
        }
        if(_S939)
        {
            break;
        }
        mirroring_1 = mirroring_0;
        mirrorOrigin_0 = mirrorOrigin_1;
        mirrorDirection_0 = mirrorDirection_1;
        fromGlass_2 = fromGlass_3;
        mirrorWeight_0 = mirrorWeight_1;
        lastDrawn_1 = lastDrawn_0;
        bounceIt_0 = lobeIt_0;
        bouncesLeft_0 = bouncesLeft_1;
        lobeCount_1 = lobeCount_0;
        _S953 = _S954;
        light_31 = light_29;
    }
    bounceIt_0 = 1U;
    light_30 = light_29;
    [loop]
    for(;;)
    {
        if(bounceIt_0 < lobeCount_0)
        {
        }
        else
        {
            break;
        }
        TracedLobe_0 at_18 = lobes_0[bounceIt_0];
        if(lobes_0[bounceIt_0].drawn_2)
        {
            going_1 = any((at_18.through_4) > 0.0f);
        }
        else
        {
            going_1 = false;
        }
        if(going_1)
        {
            float3 _S977 = TracedLobeLights_0(at_18);
            light_30 = light_30 + _S977;
        }
        bounceIt_0 = bounceIt_0 + 1U;
    }
    highlights_0 = _S948;
    own_0 = _S948;
    if(PathSamples_0())
    {
        going_1 = EmittersLight_0();
    }
    else
    {
        going_1 = false;
    }
    if(going_1)
    {
        if(gTracedHitEmitter_0)
        {
            if(lastDrawn_0 != 4294967295U)
            {
                float lobeDensity_0 = TracedGlossyDensity_0(lobes_0[lastDrawn_0].normal_33, lobes_0[lastDrawn_0].view_35, lobes_0[lastDrawn_0].alpha_1, lobes_0[lastDrawn_0].direction_22);
                float _S978 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_36, lobes_0[lastDrawn_0].normal_33, gTracedHitPoint_0);
                if(_S978 > 0.0f)
                {
                    _S953 = lobeDensity_0 / _S978;
                }
                else
                {
                    _S953 = 1.0f;
                }
                share_12 = _S953;
            }
            else
            {
                share_12 = 1.0f;
            }
            float3 light_34 = light_30 - gTracedHitEmission_0;
            highlights_0 = highlights_0 + gTracedHitEmission_0 * share_12;
            light_30 = light_34;
        }
        lobeIt_0 = 0U;
        [loop]
        for(;;)
        {
            if(lobeIt_0 < lobeCount_0)
            {
            }
            else
            {
                break;
            }
            TracedLobe_0 at_19 = lobes_0[lobeIt_0];
            if(!any((lobes_0[lobeIt_0].through_4) > 0.0f))
            {
                lobeIt_0 = lobeIt_0 + 1U;
                continue;
            }
            float _S979 = at_19.push_0;
            float3 _S980 = TracedGlossyEmitters_0(at_19.position_36, at_19.geometryNormal_7, at_19.normal_33, at_19.view_35, at_19.alpha_1, at_19.push_0, _S979 * _S979, take_2 * at_19.through_4, least_3, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_19.drawn_2);
            float3 sampled_2 = at_19.through_4 * _S980;
            if(lobeIt_0 == 0U)
            {
                own_0 = own_0 + sampled_2;
            }
            else
            {
                highlights_0 = highlights_0 + sampled_2;
            }
            lobeIt_0 = lobeIt_0 + 1U;
        }
    }
    return light_30;
}

void AerialPerspectiveBetween_0(float near_1, float far_8, out float3 light_35, out float3 transmittance_1)
{
    float3 _S981 = (float3)0.0f;
    light_35 = _S981;
    transmittance_1 = (float3)1.0f;
    uint frameIndex_17 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) == 0U)
    {
        return;
    }
    float2 local_5 = (float2(gFragmentPixel_0) + 0.5f - gSetView_gViewData_0[frameIndex_17][gShadingViewId_0].viewport_0.xy) / gSetView_gViewData_0[frameIndex_17][gShadingViewId_0].viewport_0.zw;
    float3 nearLight_0;
    float3 nearTransmittance_0;
    AerialPerspectiveAt_0(frameIndex_17, int(0), local_5, gShadingViewId_0, near_1, nearLight_0, nearTransmittance_0);
    float3 farLight_0;
    float3 farTransmittance_0;
    AerialPerspectiveAt_0(frameIndex_17, int(0), local_5, gShadingViewId_0, far_8, farLight_0, farTransmittance_0);
    float3 _S982 = (float3)9.99999997475242708e-07f;
    transmittance_1 = farTransmittance_0 / max(nearTransmittance_0, _S982);
    light_35 = max(farLight_0 - nearLight_0, _S981) / max(nearTransmittance_0, _S982);
    return;
}

void TracedFragmentRays_0(float3 position_81, float3 geometryNormal_13, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_36[int(5)])
{
    TracedCone_0 _S983 = TracedPixelCone_0(position_81);
    float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S984 = distance(eye_0, position_81);
    float _S985 = 9.9999997473787516e-05f * _S984;
    uint rayIt_1 = 0U;
    [loop]
    for(;;)
    {
        if(rayIt_1 < 5U)
        {
        }
        else
        {
            break;
        }
        uint _S986 = rayIt_1;
        light_36[_S986] = (float4)0.0f;
        if(traced_2[rayIt_1])
        {
            bool refraction_0 = rayIt_1 >= 2U;
            GlassPath_0 path_3;
            float3 _S987;
            if(refraction_0)
            {
                _S987 = directions_0[rayIt_1];
            }
            else
            {
                _S987 = TracedAboveGeometry_0(directions_0[rayIt_1], geometryNormal_13);
            }
            path_3.direction_25 = _S987;
            float _S988;
            if(refraction_0)
            {
                _S988 = 1.0f;
            }
            else
            {
                _S988 = 1.5f;
            }
            float _S989 = max(_S988 * _S983.width_3, _S985);
            bool _S990;
            if(refraction_0)
            {
                _S990 = volume_1;
            }
            else
            {
                _S990 = false;
            }
            float push_3;
            if(_S990)
            {
                push_3 = GlassRounding_0(position_81, eye_0);
            }
            else
            {
                push_3 = _S989;
            }
            float3 _S991;
            if(refraction_0)
            {
                _S991 = path_3.direction_25;
            }
            else
            {
                _S991 = geometryNormal_13;
            }
            path_3.origin_14 = position_81 + _S991 * push_3;
            float3 _S992 = (float3)1.0f;
            path_3.throughput_0 = _S992;
            bool _S993;
            if(refraction_0)
            {
                _S993 = volume_1;
            }
            else
            {
                _S993 = false;
            }
            path_3.inside_1 = _S993;
            float3 _S994;
            if(_S993)
            {
                _S994 = attenuationColor_3;
            }
            else
            {
                _S994 = _S992;
            }
            path_3.attenuationColor_2 = _S994;
            float _S995;
            if(path_3.inside_1)
            {
                _S995 = attenuationDistance_2;
            }
            else
            {
                _S995 = 0.0f;
            }
            path_3.attenuationDistance_1 = _S995;
            float t_9;
            bool valid_4;
            bool moving_12;
            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S996 = path_3;
            float _S997;
            if(refraction_0)
            {
                _S997 = push_3;
            }
            else
            {
                _S997 = 0.0f;
            }
            uint _S998;
            if(refraction_0)
            {
                _S998 = GlassSurfaceCount_0();
            }
            else
            {
                _S998 = 3U;
            }
            bool _S999 = !refraction_0;
            float3 radiance_15 = TracedPath_0(_S996, _S983, _S997, 0.0f, _S998 + MetalBounceCount_0(_S999), _S999, TracedLobeNone_0(), _S992, 0.0f, t_9, valid_4, moving_12, highlights_1, own_1);
            float3 radiance_16 = radiance_15 + highlights_1;
            bool _S1000;
            if(valid_4)
            {
                _S1000 = t_9 < 60000.0f;
            }
            else
            {
                _S1000 = false;
            }
            float3 radiance_17;
            if(_S1000)
            {
                float3 airLight_2;
                float3 airTransmittance_1;
                AerialPerspectiveBetween_0(_S984, _S984 + t_9, airLight_2, airTransmittance_1);
                radiance_17 = radiance_16 * airTransmittance_1 + airLight_2;
            }
            else
            {
                radiance_17 = radiance_16;
            }
            float _S1001;
            if(valid_4)
            {
                _S1001 = 1.0f;
            }
            else
            {
                _S1001 = 0.0f;
            }
            light_36[_S986] = float4(radiance_17, _S1001);
        }
        rayIt_1 = rayIt_1 + 1U;
    }
    return;
}

static float4 gFragmentGlass_0 = float4(0.0f, 0.0f, 0.0f, 0.0f);

void GlassLight_0(float roughness_25, bool dispersion_0, inout float4  traced_3[int(5)])
{
    float share_13 = smoothstep(0.019999999552965164f, 0.059999998658895493f, roughness_25);
    float4 red_0 = traced_3[2U];
    uint _S1002;
    if(dispersion_0)
    {
        _S1002 = 1U;
    }
    else
    {
        _S1002 = 0U;
    }
    float4 green_0 = traced_3[2U + _S1002];
    if(dispersion_0)
    {
        _S1002 = 2U;
    }
    else
    {
        _S1002 = 0U;
    }
    float4 blue_0 = traced_3[2U + _S1002];
    bool _S1003;
    if(share_13 <= 0.0f)
    {
        _S1003 = true;
    }
    else
    {
        _S1003 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;
    }
    if(_S1003)
    {
        return;
    }
    float3 light_37 = float3(red_0.x, green_0.y, blue_0.z);
    StructuredBuffer<ViewData_0 > _S1004 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1005 = gShadingViewId_0;
    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {
        _S1003 = (_S1004[_S1005].previousEyePosition_0.w) > 1.5f;
    }
    else
    {
        _S1003 = false;
    }
    float3 light_38;
    float count_10;
    if(_S1003)
    {
        float4 kept_15 = gSetGlobalTextures_gTextures_0[107U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1006 = kept_15.w;
        if(_S1006 >= 1.0f)
        {
            float count_11 = min(_S1006, 127.0f) + 1.0f;
            light_38 = lerp(kept_15.xyz, light_37, (float3)(1.0f / count_11));
            count_10 = count_11;
        }
        else
        {
            light_38 = light_37;
            count_10 = 1.0f;
        }
    }
    else
    {
        light_38 = light_37;
        count_10 = 1.0f;
    }
    gFragmentGlass_0 = float4(light_38, count_10);
    if(count_10 > 1.0f)
    {
        float3 _S1007 = light_38 * count_10 * 9.0f;
        float _S1008 = count_10 * 9.0f;
        int y_4 = int(-2);
        float3 sum_4 = _S1007;
        float weights_9 = _S1008;
        for(;;)
        {
            if(y_4 <= int(2))
            {
            }
            else
            {
                break;
            }
            int x_5 = int(-2);
            float3 sum_5 = sum_4;
            float weights_10 = weights_9;
            for(;;)
            {
                if(x_5 <= int(2))
                {
                }
                else
                {
                    break;
                }
                if(x_5 == int(0))
                {
                    _S1003 = y_4 == int(0);
                }
                else
                {
                    _S1003 = false;
                }
                if(_S1003)
                {
                    x_5 = x_5 + int(1);
                    continue;
                }
                float4 beside_3 = gSetGlobalTextures_gTextures_0[107U].Load(int3(int2(gFragmentPixel_0) + int2(x_5, y_4), int(0)));
                float weight_16 = beside_3.w * float((int(3) - abs(x_5)) * (int(3) - abs(y_4)));
                float weights_11 = weights_10 + weight_16;
                sum_5 = sum_5 + weight_16 * beside_3.xyz;
                weights_10 = weights_11;
                x_5 = x_5 + int(1);
            }
            y_4 = y_4 + int(1);
            sum_4 = sum_5;
            weights_9 = weights_10;
        }
        light_38 = sum_4 / weights_9;
    }
    float3 shown_3 = lerp(light_37, light_38, (float3)share_13);
    if(dispersion_0)
    {
        traced_3[2U][int(0)] = shown_3.x;
        traced_3[3U][int(1)] = shown_3.y;
        traced_3[4U][int(2)] = shown_3.z;
    }
    else
    {
        traced_3[2U].xyz = shown_3;
    }
    return;
}

float3 TransmittedLight_0(float3 normal_79, float3 view_49, float3 position_82, float roughness_26, float ior_7, float thickness_6, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{
    float3 ray_7 = TransmittedRay_0(normal_79, view_49, ior_7);
    StructuredBuffer<ViewData_0 > _S1009 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    float2 local_6;
    float _S1010 = TransmittedInView_0(position_82 + ray_7 * thickness_6, gPushConstants_0.frameIndex_0, viewId_7, local_6);
    uint width_9;
    uint height_4;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_9, height_4, levels_1);
    float4 behind_4 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1009[viewId_7].viewport_0.xy + saturate(local_6) * _S1009[viewId_7].viewport_0.zw) / float2(float(width_9), float(height_4)), log2(float(width_9)) * roughness_26 * saturate(ior_7 * 2.0f - 2.0f));
    uint _S1011 = gPushConstants_0.frameIndex_0;
    float3 seen_13 = TransmissionDecompress_0(behind_4.xyz, _S1009[viewId_7].exposure_1);
    bool _S1012;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        _S1012 = (behind_4.w) > 0.0f;
    }
    else
    {
        _S1012 = false;
    }
    float3 seen_14;
    if(_S1012)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;
        AerialPerspectiveAt_0(_S1011, int(0), saturate(local_6), viewId_7, distance(_S1009[viewId_7].eyePosition_0.xyz, position_82), toHereLight_0, toHereTransmittance_0);
        seen_14 = max(seen_13 - behind_4.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    else
    {
        seen_14 = seen_13;
    }
    float3 _S1013 = EnvironmentRadiance_1(int(0), ray_7, roughness_26);
    float3 fogLight_3;
    float3 fogTransmittance_3;
    FogToSky_0(_S1011, int(0), ray_7, position_82.y, roughness_26, 1.0f, fogLight_3, fogTransmittance_3);
    float3 environment_0 = _S1013 * fogTransmittance_3 + fogLight_3;
    float3 seen_15 = seen_14 + (1.0f - behind_4.w) * environment_0;
    float3 absorbed_0;
    if(attenuationDistance_3 > 0.0f)
    {
        absorbed_0 = pow(max(attenuationColor_4, (float3)9.99999997475242708e-07f), (float3)(thickness_6 / attenuationDistance_3));
    }
    else
    {
        absorbed_0 = (float3)1.0f;
    }
    float3 _S1014 = (float3)_S1010;
    float3 _S1015 = lerp(environment_0, seen_15, _S1014) * absorbed_0;
    float3 light_39;
    if((traced_4.w) > 0.0f)
    {
        float3 _S1016 = traced_4.xyz;
        light_39 = lerp(lerp(_S1016, seen_15 * absorbed_0, _S1014), _S1016, (float3)TransmittedTracedShare_0(roughness_26, ior_7));
    }
    else
    {
        light_39 = _S1015;
    }
    return light_39;
}

uint DebugViewGi_0(uint debugView_2)
{
    bool _S1017;
    if(debugView_2 >= 16U)
    {
        _S1017 = debugView_2 < 31U;
    }
    else
    {
        _S1017 = false;
    }
    uint _S1018;
    if(_S1017)
    {
        _S1018 = debugView_2 - 16U + 1U;
    }
    else
    {
        _S1018 = 0U;
    }
    return _S1018;
}

uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
}

GiVoxel_0 GiVoxelAt_0(GiData_0 gi_29, uint3 voxel_23)
{
    return gSetModelInstances_gGiVoxels_0[gi_29.voxelFirst_0 + GiVoxelIndex_0(voxel_23, GiLevelSize_0(gi_29, 0U))];
}

float3 GiReferenceOrigin_0(GiData_0 gi_30, float3 position_83, float3 normal_80, float3 view_50)
{
    float _S1019 = gi_30.volumeOrigin_0.w;
    float3 _S1020 = position_83 + normal_80 * (2.0f * _S1019);
    uint stepIt_2 = 0U;
    float3 origin_23 = _S1020;
    for(;;)
    {
        if(stepIt_2 < 3U)
        {
        }
        else
        {
            break;
        }
        int3 _S1021 = int3(floor(GiVoxelCoordinate_0(gi_30, origin_23, 0U)));
        if(!GiInside_0(_S1021, GiLevelSize_0(gi_30, 0U)))
        {
            break;
        }
        GiVoxel_0 voxel_24 = GiVoxelAt_0(gi_30, uint3(_S1021));
        if(((voxel_24.albedo_0) >> int(24)) == 0U)
        {
            break;
        }
        float3 out_0 = GiVoxelNormal_0(voxel_24.normal_0);
        float3 center_0 = gi_30.volumeOrigin_0.xyz + (float3(_S1021) + 0.5f) * _S1019;
        float3 _S1022;
        if(any(view_50 != 0.0f))
        {
            _S1022 = view_50;
        }
        else
        {
            _S1022 = position_83 - center_0;
        }
        float3 out_1;
        if((dot(out_0, _S1022)) < 0.0f)
        {
            out_1 = - out_0;
        }
        else
        {
            out_1 = out_0;
        }
        float3 origin_24 = origin_23 + out_1 * (1.5f * _S1019);
        stepIt_2 = stepIt_2 + 1U;
        origin_23 = origin_24;
    }
    return origin_23;
}

float4 GiMarch_0(GiData_0 gi_31, float3 origin_25, float3 direction_39, float end_2, bool skipEmptyBlocks_0, float emissionReach_2)
{
    bool left_4;
    float _S1023;
    if(EmittersLight_0())
    {
        _S1023 = 1.00000001504746622e+30f;
    }
    else
    {
        _S1023 = emissionReach_2;
    }
    uint clipIt_14 = gi_31.clip_0;
    float travelled_2 = 0.0f;
    for(;;)
    {
        if(clipIt_14 < (gi_31.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_38 = GiClipViewAt_0(clipIt_14);
        uint3 size_13 = clip_38.volumeSize_1.xyz;
        uint3 _S1024 = GiLevelVoxels_0(size_13, 2U);
        float3 _S1025 = origin_25 + direction_39 * travelled_2;
        float _S1026 = clip_38.volumeOrigin_1.w;
        float3 start_2 = (_S1025 - clip_38.volumeOrigin_1.xyz) / _S1026 + direction_39 * 0.0010000000474974513f;
        int3 _S1027 = int3(floor(start_2));
        int3 voxel_25 = _S1027;
        vector<bool,3> _S1028 = direction_39 >= 0.0f;
        int3 _S1029 = (int3)int(-1);
        int3 _S1030 = select(_S1028, (int3)int(1), _S1029);
        float3 inverse_3 = 1.0f / max(abs(direction_39), (float3)9.99999993922529029e-09f);
        float3 next_4 = select(_S1028, float3(_S1027 + int(1)) - start_2, start_2 - float3(_S1027)) * inverse_3;
        float _S1031 = (end_2 - travelled_2) / _S1026;
        float _S1032 = GiFadeBoxExit_0(clip_38.fadeCenter_1, clip_38.fadeExtent_1, _S1025, direction_39) / _S1026;
        float3 _S1033 = (float3)0.0f;
        float t_10 = 0.0f;
        int3 block_1 = _S1029;
        float passedT_1 = -1.0e+09f;
        float3 passedRadiance_0 = _S1033;
        uint steps_0 = 0U;
        for(;;)
        {
            if(t_10 < _S1031)
            {
            }
            else
            {
                left_4 = false;
                break;
            }
            if(skipEmptyBlocks_0)
            {
                uint steps_1 = steps_0 + 1U;
                left_4 = steps_1 > 4096U;
                steps_0 = steps_1;
            }
            else
            {
                left_4 = false;
            }
            if(left_4)
            {
                uint _S1034;
                InterlockedAdd(gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][1U], 1U, _S1034);
                uint axisIt_1 = 0U;
                for(;;)
                {
                    if(axisIt_1 < 3U)
                    {
                    }
                    else
                    {
                        break;
                    }
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][2U + axisIt_1] = asuint(origin_25[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][5U + axisIt_1] = asuint(direction_39[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][12U + axisIt_1] = asuint(float(voxel_25[axisIt_1]));
                    axisIt_1 = axisIt_1 + 1U;
                }
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][8U] = asuint(float(clipIt_14));
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][9U] = asuint(t_10);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][10U] = asuint(_S1031);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][11U] = asuint(_S1032);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][15U] = asuint(travelled_2);
                return float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            bool _S1035;
            if(!GiInside_0(voxel_25, size_13))
            {
                _S1035 = true;
            }
            else
            {
                _S1035 = t_10 > _S1032;
            }
            if(_S1035)
            {
                left_4 = true;
                break;
            }
            int3 at_20 = voxel_25 >> 2U;
            bool _S1036;
            if(skipEmptyBlocks_0)
            {
                _S1036 = any(at_20 != block_1);
            }
            else
            {
                _S1036 = false;
            }
            float t_11;
            float passedT_2;
            float t_12;
            bool skipped_0;
            if(_S1036)
            {
                if((gSetModelInstances_gGiFlags_0[clip_38.flagFirst_1 + GiVoxelIndex_0(uint3(at_20), _S1024) * 3U] >> 8U) != (clip_38.frameStamp_1))
                {
                    float3 _S1037 = float3(select(_S1028, (at_20 + int(1)) << 2U, at_20 << 2U));
                    if((direction_39.x) >= 0.0f)
                    {
                        t_11 = 1.0f;
                    }
                    else
                    {
                        t_11 = -1.0f;
                    }
                    if((direction_39.y) >= 0.0f)
                    {
                        passedT_2 = 1.0f;
                    }
                    else
                    {
                        passedT_2 = -1.0f;
                    }
                    if((direction_39.z) >= 0.0f)
                    {
                        t_12 = 1.0f;
                    }
                    else
                    {
                        t_12 = -1.0f;
                    }
                    float3 exits_0 = (_S1037 - start_2) * inverse_3 * float3(t_11, passedT_2, t_12);
                    float t_13 = max(min(exits_0.x, min(exits_0.y, exits_0.z)), t_10) + 0.0010000000474974513f;
                    float3 position_84 = start_2 + direction_39 * t_13;
                    int3 _S1038 = int3(floor(position_84));
                    voxel_25 = _S1038;
                    next_4 = select(_S1028, float3(_S1038 + int(1)) - position_84, position_84 - float3(_S1038)) * inverse_3 + t_13;
                    skipped_0 = true;
                    t_11 = t_13;
                }
                else
                {
                    skipped_0 = false;
                    t_11 = t_10;
                }
                block_1 = at_20;
            }
            else
            {
                skipped_0 = false;
                t_11 = t_10;
            }
            if(!skipped_0)
            {
                uint _S1039 = clip_38.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_25), size_13);
                float4 found_10 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[_S1039]);
                float3 passedRadiance_1;
                if((found_10.w) > 0.0f)
                {
                    float3 _S1040;
                    if((GiVoxelFaces_0(gSetModelInstances_gGiVoxels_0[_S1039])) == 2U)
                    {
                        _S1040 = found_10.xyz;
                    }
                    else
                    {
                        if((t_11 - passedT_1) < 2.0f)
                        {
                            return float4(passedRadiance_0, 0.0f);
                        }
                        else
                        {
                            float3 radiance_18 = found_10.xyz;
                            float hit_20 = travelled_2 + t_11 * _S1026;
                            if(hit_20 < _S1023)
                            {
                                passedRadiance_1 = max(radiance_18 - float3(GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1039].emissionRG_0), GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1039].emissionB_0).x) * (1.0f - hit_20 * hit_20 / (_S1023 * _S1023)), _S1033);
                            }
                            else
                            {
                                passedRadiance_1 = radiance_18;
                            }
                            return float4(passedRadiance_1, 0.0f);
                        }
                    }
                    passedT_2 = t_11;
                    passedRadiance_1 = _S1040;
                }
                else
                {
                    passedT_2 = passedT_1;
                    passedRadiance_1 = passedRadiance_0;
                }
                bool _S1041;
                if((next_4.x) < (next_4.y))
                {
                    _S1041 = (next_4.x) < (next_4.z);
                }
                else
                {
                    _S1041 = false;
                }
                if(_S1041)
                {
                    float _S1042 = next_4.x;
                    next_4[int(0)] = next_4[int(0)] + inverse_3.x;
                    voxel_25[int(0)] = voxel_25[int(0)] + _S1030.x;
                    t_12 = _S1042;
                }
                else
                {
                    if((next_4.y) < (next_4.z))
                    {
                        float _S1043 = next_4.y;
                        next_4[int(1)] = next_4[int(1)] + inverse_3.y;
                        voxel_25[int(1)] = voxel_25[int(1)] + _S1030.y;
                        t_12 = _S1043;
                    }
                    else
                    {
                        float _S1044 = next_4.z;
                        next_4[int(2)] = next_4[int(2)] + inverse_3.z;
                        voxel_25[int(2)] = voxel_25[int(2)] + _S1030.z;
                        t_12 = _S1044;
                    }
                }
                passedT_1 = passedT_2;
                passedRadiance_0 = passedRadiance_1;
            }
            else
            {
                t_12 = t_11;
            }
            t_10 = t_12;
        }
        if(!left_4)
        {
            break;
        }
        float travelled_3 = travelled_2 + t_10 * _S1026;
        clipIt_14 = clipIt_14 + 1U;
        travelled_2 = travelled_3;
    }
    return float4(0.0f, 0.0f, 0.0f, 1.0f);
}

float3 GiPixelReference_0(float3 position_85, float3 normal_81, float3 view_51)
{
    uint clipCount_4 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiData_0 last_10 = GiClip_0(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0 - 1U);
    float _S1045 = length(float3(last_10.volumeSize_0.xyz)) * last_10.volumeOrigin_0.w;
    float3 sum_6;
    if((abs(normal_81.y)) < 0.89999997615814209f)
    {
        sum_6 = cross(normal_81, float3(0.0f, 1.0f, 0.0f));
    }
    else
    {
        sum_6 = cross(normal_81, float3(1.0f, 0.0f, 0.0f));
    }
    float3 tangent_6 = normalize(sum_6);
    float3 _S1046 = cross(normal_81, tangent_6);
    uint kRays_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].referenceRayCount_0;
    uint hash_6 = ((asuint(position_85.x * 7919.0f) * 73856093U) ^ (asuint(position_85.y * 7919.0f) * 19349663U)) ^ (asuint(position_85.z * 7919.0f) * 83492791U);
    uint hash_7 = (hash_6 ^ (hash_6 >> int(16))) * 73244475U;
    float _S1047 = float(hash_7 & 65535U) / 6.5536e+04f * 6.2831854820251465f;
    float _S1048 = float(hash_7 >> int(16)) / 6.5536e+04f;
    float3 _S1049 = (float3)0.0f;
    uint rayFirst_1 = 0U;
    uint clipIt_15 = 0U;
    float remaining_9 = 1.0f;
    sum_6 = _S1049;
    for(;;)
    {
        bool _S1050;
        if(clipIt_15 < clipCount_4)
        {
            _S1050 = rayFirst_1 < kRays_0;
        }
        else
        {
            _S1050 = false;
        }
        if(_S1050)
        {
        }
        else
        {
            break;
        }
        uint _S1051 = clipIt_15 + 1U;
        bool _S1052 = _S1051 == clipCount_4;
        float weight_17;
        if(_S1052)
        {
            weight_17 = 1.0f;
        }
        else
        {
            weight_17 = GiClipWeight_0(GiClipViewAt_0(clipIt_15), position_85);
        }
        if(weight_17 <= 0.0f)
        {
            clipIt_15 = _S1051;
            continue;
        }
        uint rayEnd_0;
        if(_S1052)
        {
            rayEnd_0 = kRays_0;
        }
        else
        {
            rayEnd_0 = min(rayFirst_1 + uint(round(remaining_9 * weight_17 * float(kRays_0))), kRays_0);
        }
        float remaining_10 = remaining_9 * (1.0f - weight_17);
        if(rayEnd_0 <= rayFirst_1)
        {
            remaining_9 = remaining_10;
            clipIt_15 = _S1051;
            continue;
        }
        GiData_0 gi_32 = GiClip_0(clipIt_15);
        float3 _S1053 = GiReferenceOrigin_0(gi_32, position_85, normal_81, view_51);
        uint rayIt_2 = rayFirst_1;
        float3 sum_7 = sum_6;
        for(;;)
        {
            if(rayIt_2 < rayEnd_0)
            {
            }
            else
            {
                break;
            }
            float _S1054 = float(rayIt_2);
            float u_9 = frac((_S1054 + _S1048) / float(kRays_0));
            float r_10 = sqrt(u_9);
            float phi_1 = _S1054 * 2.3999631404876709f + _S1047;
            float3 direction_40 = normalize(tangent_6 * (r_10 * cos(phi_1)) + _S1046 * (r_10 * sin(phi_1)) + normal_81 * sqrt(max(1.0f - u_9, 0.0f)));
            GiRayHit_0 hit_21;
            bool _S1055 = GiTraceBvh_0(gi_32, _S1053, direction_40, _S1045, 0.0f, hit_21, false, -1.0f);
            float4 traced_5;
            if(_S1055)
            {
                traced_5 = hit_21.radiance_8;
            }
            else
            {
                float4 _S1056 = GiMarch_0(gi_32, _S1053, direction_40, _S1045, false, 0.0f);
                traced_5 = _S1056;
            }
            float3 sum_8 = sum_7 + (traced_5.xyz + traced_5.w * EnvironmentRadianceSeenFrom_0(int(0), direction_40, _S1053.y));
            rayIt_2 = rayIt_2 + 1U;
            sum_7 = sum_8;
        }
        rayFirst_1 = rayEnd_0;
        remaining_9 = remaining_10;
        sum_6 = sum_7;
        clipIt_15 = _S1051;
    }
    return sum_6 / float(kRays_0);
}

float3 DebugClipColor_0(uint level_19)
{
    switch(level_19)
    {
    case 0U:
        {
            return float3(1.0f, 0.10000000149011612f, 0.10000000149011612f);
        }
    case 1U:
        {
            return float3(0.10000000149011612f, 1.0f, 0.10000000149011612f);
        }
    case 2U:
        {
            return float3(0.10000000149011612f, 0.20000000298023224f, 1.0f);
        }
    default:
        {
            return float3(1.0f, 1.0f, 0.10000000149011612f);
        }
    }
}

GiSample_0 GiSampleAt_1(float3 position_86, float3 normal_82, GiSeen_0 seen_16)
{
    return GiSampleAt_0(position_86, normal_82, normal_82 * 1.5f, seen_16);
}

float3 GiClipDebug_0(float3 position_87, float3 normal_83, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    uint clipCount_5 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    float3 _S1057 = (float3)0.0f;
    uint finest_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_16 = 0U;
    float remaining_11 = 1.0f;
    float3 color_18 = _S1057;
    for(;;)
    {
        bool _S1058;
        if(clipIt_16 < clipCount_5)
        {
            _S1058 = remaining_11 > 0.0f;
        }
        else
        {
            _S1058 = false;
        }
        if(_S1058)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_39 = GiClipViewAt_0(clipIt_16);
        float weight_18 = GiClipWeight_0(clip_39, position_87);
        if(weight_18 <= 0.0f)
        {
            clipIt_16 = clipIt_16 + 1U;
            continue;
        }
        uint finest_2;
        if(finest_1 == clipCount_5)
        {
            finest_2 = clipIt_16;
        }
        else
        {
            finest_2 = finest_1;
        }
        float3 color_19 = color_18 + remaining_11 * weight_18 * DebugClipColor_0(clip_39.level_1);
        float remaining_12 = remaining_11 * (1.0f - weight_18);
        finest_1 = finest_2;
        remaining_11 = remaining_12;
        color_18 = color_19;
        clipIt_16 = clipIt_16 + 1U;
    }
    if(!grid_0)
    {
        if(finest_1 == clipCount_5)
        {
            color_18 = (float3)0.019999999552965164f;
        }
        return color_18;
    }
    GiSample_0 sample_15 = GiSampleAt_1(position_87, normal_83, GiSeenNone_0());
    float3 irradiance_3;
    if(sample_15.valid_1)
    {
        irradiance_3 = GiEvaluate_0(sample_15, normal_83);
    }
    else
    {
        irradiance_3 = (float3)-1.0f;
    }
    if(finest_1 == clipCount_5)
    {
        return irradiance_3;
    }
    GiClipView_0 clip_40 = GiClipViewAt_0(finest_1);
    float3 coordinate_12 = (position_87 - clip_40.volumeOrigin_1.xyz) / clip_40.volumeOrigin_1.w;
    float3 across_4 = step(abs(normal_83), (float3)0.89999997615814209f);
    bool onVoxel_0 = any(select((abs(frac(coordinate_12 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_4, _S1057) > 0.0f);
    float3 _S1059 = max(irradiance_3, _S1057);
    if(any(select((abs(frac(coordinate_12 / clip_40.probeSpacing_0) - 0.5f) * clip_40.probeSpacing_0) < 0.079999998211860657f, across_4, _S1057) > 0.0f))
    {
        return (float3)1.0f;
    }
    if(onVoxel_0)
    {
        return lerp(_S1059, DebugClipColor_0(GiClipViewAt_0(finest_1).level_1), (float3)0.60000002384185791f);
    }
    return irradiance_3;
}

int3 GiProbeBase_0(GiData_0 gi_33, float3 position_88, out float3 fraction_0)
{
    float3 coordinate_13 = (position_88 - gi_33.probeOrigin_0.xyz) / gi_33.probeOrigin_0.w - 0.5f;
    int3 _S1060 = int3(floor(coordinate_13));
    fraction_0 = coordinate_13 - float3(_S1060);
    return _S1060;
}

uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}

float3 GiProbesDebug_0(float3 position_89, float3 normal_84)
{
    uint _S1061 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_17 = 0U;
    for(;;)
    {
        if(clipIt_17 < _S1061)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_34 = GiClip_0(clipIt_17);
        float3 coordinate_14 = GiVoxelCoordinate_0(gi_34, position_89, 0U);
        bool _S1062;
        if(any(coordinate_14 < 0.0f))
        {
            _S1062 = true;
        }
        else
        {
            _S1062 = any(coordinate_14 >= float3(GiLevelSize_0(gi_34, 0U)));
        }
        if(_S1062)
        {
            clipIt_17 = clipIt_17 + 1U;
            continue;
        }
        float3 fraction_1;
        int3 _S1063 = GiProbeBase_0(gi_34, position_89, fraction_1);
        float3 _S1064 = normal_84 * normal_84;
        float3 _S1065 = (float3)0.0f;
        uint cornerIt_10 = 0U;
        float3 result_13 = _S1065;
        for(;;)
        {
            if(cornerIt_10 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_8 = int3(int(cornerIt_10 & 1U), int((cornerIt_10 >> int(1)) & 1U), int(cornerIt_10 >> int(2)));
            float3 weights_12 = select(offset_8 != int(0), fraction_1, 1.0f - fraction_1);
            uint first_14 = (gi_34.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1063 + offset_8, (int3)int(0), int3(gi_34.probeSize_0.xyz) - int(1))), gi_34.probeSize_0)) * 6U;
            float _S1066 = _S1064.x;
            float3 _S1067;
            if((normal_84.x) >= 0.0f)
            {
                _S1067 = gSetModelInstances_gGiIrradiance_0[first_14].xyz;
            }
            else
            {
                _S1067 = gSetModelInstances_gGiIrradiance_0[first_14 + 1U].xyz;
            }
            float3 _S1068 = _S1066 * _S1067;
            float _S1069 = _S1064.y;
            float3 _S1070;
            if((normal_84.y) >= 0.0f)
            {
                _S1070 = gSetModelInstances_gGiIrradiance_0[first_14 + 2U].xyz;
            }
            else
            {
                _S1070 = gSetModelInstances_gGiIrradiance_0[first_14 + 3U].xyz;
            }
            float3 _S1071 = _S1068 + _S1069 * _S1070;
            float _S1072 = _S1064.z;
            float3 _S1073;
            if((normal_84.z) >= 0.0f)
            {
                _S1073 = gSetModelInstances_gGiIrradiance_0[first_14 + 4U].xyz;
            }
            else
            {
                _S1073 = gSetModelInstances_gGiIrradiance_0[first_14 + 5U].xyz;
            }
            float3 result_14 = result_13 + weights_12.x * weights_12.y * weights_12.z * max(_S1071 + _S1072 * _S1073, _S1065);
            cornerIt_10 = cornerIt_10 + 1U;
            result_13 = result_14;
        }
        return result_13;
    }
    return (float3)-1.0f;
}

float3 GiProbeLatticePosition_0(GiData_0 gi_35, uint3 probe_1)
{
    return gi_35.probeOrigin_0.xyz + (float3(probe_1) + 0.5f) * gi_35.probeOrigin_0.w;
}

float3 GiProbeOffset_0(uint offsetIndex_0)
{
    if(offsetIndex_0 == 4294967295U)
    {
        return (float3)0.0f;
    }
    uint first_15 = offsetIndex_0 * 6U;
    return float3(gSetModelInstances_gGiIrradiance_0[first_15 + 2U].w, gSetModelInstances_gGiIrradiance_0[first_15 + 3U].w, gSetModelInstances_gGiIrradiance_0[first_15 + 4U].w);
}

float3 GiProbePosition_0(GiData_0 gi_36, uint3 probe_2, uint offsetIndex_1)
{
    return GiProbeLatticePosition_0(gi_36, probe_2) + GiProbeOffset_0(offsetIndex_1);
}

int2 GiDepthTexelWrap_0(int2 texel_5)
{
    int2 _S1074 = texel_5;
    bool _S1075;
    if((texel_5.x) < int(0))
    {
        _S1075 = true;
    }
    else
    {
        _S1075 = (_S1074.x) >= int(16);
    }
    int _S1076;
    if(_S1075)
    {
        if((_S1074.x) < int(0))
        {
            _S1076 = int(-1) - _S1074.x;
        }
        else
        {
            _S1076 = int(31) - _S1074.x;
        }
        _S1074[int(0)] = _S1076;
        _S1074[int(1)] = int(15) - _S1074.y;
    }
    if((_S1074.y) < int(0))
    {
        _S1075 = true;
    }
    else
    {
        _S1075 = (_S1074.y) >= int(16);
    }
    if(_S1075)
    {
        if((_S1074.y) < int(0))
        {
            _S1076 = int(-1) - _S1074.y;
        }
        else
        {
            _S1076 = int(31) - _S1074.y;
        }
        _S1074[int(1)] = _S1076;
        _S1074[int(0)] = int(15) - _S1074.x;
    }
    return _S1074;
}

struct GiDepthTaps_0
{
    uint  texel_6[int(4)];
    float  weight_19[int(4)];
};

GiDepthTaps_0 GiDepthTapsAt_0(float3 direction_41)
{
    float2 st_3 = (GiOctahedral_0(direction_41) * 0.5f + 0.5f) * 16.0f - 0.5f;
    int2 _S1077 = int2(floor(st_3));
    float2 _S1078 = st_3 - float2(_S1077);
    GiDepthTaps_0 taps_0;
    uint cornerIt_11 = 0U;
    for(;;)
    {
        if(cornerIt_11 < 4U)
        {
        }
        else
        {
            break;
        }
        int2 offset_9 = int2(int(cornerIt_11 & 1U), int(cornerIt_11 >> int(1)));
        int2 texel_7 = GiDepthTexelWrap_0(_S1077 + offset_9);
        float2 weights_13 = select(offset_9 != int(0), _S1078, 1.0f - _S1078);
        taps_0.texel_6[cornerIt_11] = uint(texel_7.y) * 16U + uint(texel_7.x);
        taps_0.weight_19[cornerIt_11] = weights_13.x * weights_13.y;
        cornerIt_11 = cornerIt_11 + 1U;
    }
    return taps_0;
}

float3 GiUnpackDepth_0(uint v_6)
{
    float mean_1 = (f16tof32((v_6 & 65535U)));
    float magnitude_0 = abs(mean_1);
    float spread_1 = float((v_6 >> int(16)) & 255U) / 255.0f * 4.0f * magnitude_0;
    float nearest_0 = float(v_6 >> int(24)) / 255.0f * magnitude_0;
    float _S1079 = spread_1 * spread_1 + mean_1 * mean_1;
    float _S1080;
    if(mean_1 < 0.0f)
    {
        _S1080 = - nearest_0;
    }
    else
    {
        _S1080 = nearest_0;
    }
    return float3(mean_1, _S1079, _S1080);
}

float3 GiProbeStateDebug_0(float3 position_90, float3 normal_85)
{
    uint _S1081 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_18 = 0U;
    for(;;)
    {
        if(clipIt_18 < _S1081)
        {
        }
        else
        {
            break;
        }
        if((GiClipWeight_0(GiClipViewAt_0(clipIt_18), position_90)) <= 0.0f)
        {
            clipIt_18 = clipIt_18 + 1U;
            continue;
        }
        GiData_0 gi_37 = GiClip_0(clipIt_18);
        float _S1082 = gi_37.probeOrigin_0.w;
        float _S1083 = gi_37.volumeOrigin_0.w;
        float3 _S1084 = position_90 + normal_85 * max(0.20000000298023224f * _S1082, _S1083);
        float3 fraction_2;
        int3 _S1085 = GiProbeBase_0(gi_37, position_90, fraction_2);
        float3 _S1086 = (float3)0.0f;
        uint cornerIt_12 = 0U;
        float3 result_15 = _S1086;
        for(;;)
        {
            if(cornerIt_12 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_10 = int3(int(cornerIt_12 & 1U), int((cornerIt_12 >> int(1)) & 1U), int(cornerIt_12 >> int(2)));
            uint3 _S1087 = uint3(clamp(_S1085 + offset_10, (int3)int(0), int3(gi_37.probeSize_0.xyz) - int(1)));
            float3 weights_14 = select(offset_10 != int(0), fraction_2, 1.0f - fraction_2);
            float weight_20 = weights_14.x * weights_14.y * weights_14.z;
            uint probeIndex_0 = gi_37.probeFirst_0 + GiProbeIndex_0(_S1087, gi_37.probeSize_0);
            float3 probePosition_0 = GiProbePosition_0(gi_37, _S1087, probeIndex_0);
            float inside_3;
            if((gSetModelInstances_gGiIrradiance_0[probeIndex_0 * 6U + 5U].w) > 0.25f)
            {
                inside_3 = 1.0f;
            }
            else
            {
                inside_3 = 0.0f;
            }
            float3 toProbe_0 = probePosition_0 - _S1084;
            uint state_1;
            float nearest_1;
            float empty_0;
            bool _S1088;
            bool _S1089;
            if(GiTracesBvh_0(gi_37))
            {
                if((dot(toProbe_0, normal_85)) < 0.0f)
                {
                    cornerIt_12 = cornerIt_12 + 1U;
                    continue;
                }
                float3 toPoint_5 = position_90 + normal_85 * (0.5f * _S1083) - probePosition_0;
                float pointDistance_0 = length(toPoint_5);
                BvhHit_0 hit_22 = GiTraceTriangles_0(gi_37, probePosition_0, toPoint_5 / max(pointDistance_0, 9.99999997475242708e-07f), max(pointDistance_0 - 0.05000000074505806f * _S1083, 0.0f), false, false, false);
                bool _S1090 = !BvhHitSomething_0(hit_22);
                if(_S1090)
                {
                    _S1088 = !hit_22.capped_0;
                }
                else
                {
                    _S1088 = false;
                }
                bool _S1091;
                if(_S1088)
                {
                    state_1 = 0U;
                }
                else
                {
                    if(_S1090)
                    {
                        _S1089 = true;
                    }
                    else
                    {
                        _S1089 = hit_22.frontFace_0;
                    }
                    if(_S1089)
                    {
                        _S1091 = true;
                    }
                    else
                    {
                        _S1091 = ((hit_22.flags_3) & 1U) != 0U;
                    }
                    if(_S1091)
                    {
                        clipIt_18 = 1U;
                    }
                    else
                    {
                        clipIt_18 = 2U;
                    }
                    state_1 = clipIt_18;
                }
                bool _S1092 = inside_3 == 0.0f;
                if(_S1092)
                {
                    _S1089 = state_1 == 2U;
                }
                else
                {
                    _S1089 = false;
                }
                if(_S1089)
                {
                    nearest_1 = 1.0f;
                }
                else
                {
                    nearest_1 = 0.0f;
                }
                if(_S1092)
                {
                    _S1091 = state_1 == 1U;
                }
                else
                {
                    _S1091 = false;
                }
                if(_S1091)
                {
                    empty_0 = 1.0f;
                }
                else
                {
                    empty_0 = 0.0f;
                }
                result_15 = result_15 + weight_20 * float3(inside_3, nearest_1, empty_0);
                cornerIt_12 = cornerIt_12 + 1U;
                continue;
            }
            float distance_11 = length(toProbe_0);
            GiDepthTaps_0 _S1093 = GiDepthTapsAt_0(- toProbe_0 / max(distance_11, 9.99999997475242708e-07f));
            float2 _S1094 = (float2)0.0f;
            nearest_1 = 1.0e+09f;
            state_1 = 0U;
            float2 moments_0 = _S1094;
            for(;;)
            {
                if(state_1 < 4U)
                {
                }
                else
                {
                    break;
                }
                float3 tap_4 = GiUnpackDepth_0(gSetModelInstances_gGiProbeDepth_0[gi_37.depthFirst_0 + (probeIndex_0 - gi_37.probeFirst_0) * 256U + _S1093.texel_6[state_1]]);
                float2 moments_1 = moments_0 + _S1093.weight_19[state_1] * float2(abs(tap_4.x), tap_4.y);
                float _S1095 = min(nearest_1, abs(tap_4.z));
                uint _S1096 = state_1 + 1U;
                nearest_1 = _S1095;
                state_1 = _S1096;
                moments_0 = moments_1;
            }
            float _S1097 = moments_0.x;
            if(_S1097 < 0.0010000000474974513f)
            {
                empty_0 = 1.0f;
            }
            else
            {
                empty_0 = 0.0f;
            }
            float d_11 = distance_11 / _S1082;
            float variance_0 = max(moments_0.y - _S1097 * _S1097, 0.0f) + 9.9999997473787516e-05f;
            float visibility_0;
            if(d_11 > _S1097)
            {
                float delta_1 = d_11 - _S1097;
                float visibility_1 = variance_0 / (variance_0 + delta_1 * delta_1);
                visibility_0 = visibility_1 * (visibility_1 * visibility_1);
            }
            else
            {
                visibility_0 = 1.0f;
            }
            float visibility_2;
            if(nearest_1 < 1.0e+08f)
            {
                visibility_2 = visibility_0 * (1.0f - smoothstep(nearest_1 * 1.5f + 0.10000000149011612f, nearest_1 * 2.0f + 0.20000000298023224f, d_11));
            }
            else
            {
                visibility_2 = visibility_0;
            }
            if(empty_0 == 0.0f)
            {
                _S1088 = inside_3 == 0.0f;
            }
            else
            {
                _S1088 = false;
            }
            if(_S1088)
            {
                _S1089 = visibility_2 < 0.5f;
            }
            else
            {
                _S1089 = false;
            }
            float failing_0;
            if(_S1089)
            {
                failing_0 = 1.0f;
            }
            else
            {
                failing_0 = 0.0f;
            }
            if((dot(toProbe_0, normal_85)) < 0.0f)
            {
                cornerIt_12 = cornerIt_12 + 1U;
                continue;
            }
            result_15 = result_15 + weight_20 * float3(inside_3, empty_0, failing_0);
            cornerIt_12 = cornerIt_12 + 1U;
        }
        return pow(result_15, (float3)2.2000000476837158f);
    }
    return (float3)-1.0f;
}

int3 GiWorldCellOf_0(float3 position_91, uint level_20)
{
    return int3(floor(position_91 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_20))));
}

float3 GiWorldIrradiance_0(float3 position_92, float3 normal_86, float distance_12)
{
    uint frameIndex_18 = gPushConstants_0.frameIndex_0;
    bool _S1098;
    if(Skipped_0(4U))
    {
        _S1098 = true;
    }
    else
    {
        _S1098 = (gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldOn_0) == 0U;
    }
    if(_S1098)
    {
        return (float3)-1.0f;
    }
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldLevelCount_0;
    uint _S1099 = GiWorldBucket_0(normal_86);
    uint levelIt_1 = uint(clamp(floor(log2(max(distance_12 / 64.0f, gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldCellSide_0) / gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldCellSide_0)), 0.0f, float(gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldLevelCount_0 - 1U)));
    for(;;)
    {
        if(levelIt_1 < levelCount_2)
        {
        }
        else
        {
            break;
        }
        uint cell_8 = GiWorldFind_0(GiWorldCellOf_0(position_92, levelIt_1), levelIt_1, _S1099, false);
        if(cell_8 == 4294967295U)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        uint count_12 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 3U)] == 0U)
        {
            _S1098 = true;
        }
        else
        {
            if(count_12 < 16U)
            {
                _S1098 = (levelIt_1 + 1U) < levelCount_2;
            }
            else
            {
                _S1098 = false;
            }
        }
        if(_S1098)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        float3  faces_6[int(6)];
        GiWorldLoadFaces_0(cell_8, faces_6, 16U);
        float3 w_2 = normal_86 * normal_86;
        float3 x_6;
        if((normal_86.x) >= 0.0f)
        {
            x_6 = faces_6[int(0)];
        }
        else
        {
            x_6 = faces_6[int(1)];
        }
        float3 y_5;
        if((normal_86.y) >= 0.0f)
        {
            y_5 = faces_6[int(2)];
        }
        else
        {
            y_5 = faces_6[int(3)];
        }
        float3 z_2;
        if((normal_86.z) >= 0.0f)
        {
            z_2 = faces_6[int(4)];
        }
        else
        {
            z_2 = faces_6[int(5)];
        }
        return max(w_2.x * x_6 + w_2.y * y_5 + w_2.z * z_2, (float3)0.0f);
    }
    return (float3)-1.0f;
}

GiSeen_0 GiSeenPixel_0(uint2 pixel_12)
{
    float4 masks_1 = gSetGlobalTextures_gTextures_0[103U].Load(int3(int2(pixel_12), int(0)));
    GiSeen_0 seen_17;
    seen_17.masks_0[int(0)] = asuint(masks_1.x);
    seen_17.masks_0[int(1)] = asuint(masks_1.y);
    return seen_17;
}

GiSeen_0 GiSeenFragment_0()
{
    GiSeen_0 _S1100;
    if(gFragmentGiSides_0)
    {
        _S1100 = GiSeenPixel_0(gFragmentPixel_0);
    }
    else
    {
        _S1100 = GiSeenNone_0();
    }
    return _S1100;
}

GiSample_0 GiSampleSurface_1(float3 position_93, float3 normal_87, float3 view_52, GiSeen_0 seen_18, bool retry_1)
{
    bool moving_13;
    GiSample_0 _S1101 = GiSampleSurface_0(position_93, normal_87, view_52, seen_18, retry_1, moving_13, true);
    return _S1101;
}

float4 GiRadianceAt_0(GiData_0 gi_38, int3 voxel_26)
{
    uint3 size_14 = GiLevelSize_0(gi_38, 0U);
    if(!GiInside_0(voxel_26, size_14))
    {
        return (float4)0.0f;
    }
    return GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[gi_38.voxelFirst_0 + GiVoxelIndex_0(uint3(voxel_26), size_14)]);
}

float3 GiVoxelDebug_0(GiData_0 gi_39, float3 position_94, float3 normal_88, uint debug_1)
{
    float _S1102;
    if(debug_1 == 4U)
    {
        _S1102 = 1.0f;
    }
    else
    {
        _S1102 = -1.0f;
    }
    float t_14 = 0.25f;
    for(;;)
    {
        if(t_14 <= 1.75f)
        {
        }
        else
        {
            break;
        }
        int3 _S1103 = int3(floor(GiVoxelCoordinate_0(gi_39, position_94 + normal_88 * (_S1102 * t_14 * gi_39.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1103, GiLevelSize_0(gi_39, 0U)))
        {
            return float3(0.0f, 1.0f, 1.0f);
        }
        GiVoxel_0 found_11 = GiVoxelAt_0(gi_39, uint3(_S1103));
        if(((found_11.albedo_0) >> int(24)) == 0U)
        {
            t_14 = t_14 + 0.5f;
            continue;
        }
        if(debug_1 == 5U)
        {
            return GiUnpackRgba8_0(found_11.albedo_0).xyz;
        }
        return GiRadianceAt_0(gi_39, _S1103).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}

GiSample_0 GiSampleClip_1(GiClipView_0 gi_40, float3 position_95, float3 normal_89, float3 bias_8)
{
    return GiSampleClip_0(gi_40, position_95, normal_89, bias_8, false, GiSeenNone_0());
}

float3 GiIrradianceResolved_0(GiData_0 gi_41, float3 position_96, float3 normal_90, bool weightOnly_0)
{
    GiSample_0 sample_16 = GiSampleClip_1(GiClipViewAt_0(gi_41.clip_0), position_96, normal_90, normal_90 * 1.5f);
    if(weightOnly_0)
    {
        return (float3)sample_16.last_4.w;
    }
    float3 _S1104;
    if(sample_16.valid_1)
    {
        _S1104 = GiEvaluate_0(sample_16, normal_90);
    }
    else
    {
        _S1104 = (float3)-1.0f;
    }
    return _S1104;
}

float3 GiIrradianceAt_0(GiData_0 gi_42, float3 position_97, float3 normal_91, uint debug_2)
{
    bool _S1105;
    if(debug_2 >= 3U)
    {
        _S1105 = debug_2 <= 5U;
    }
    else
    {
        _S1105 = false;
    }
    if(_S1105)
    {
        return GiVoxelDebug_0(gi_42, position_97, normal_91, debug_2);
    }
    return GiIrradianceResolved_0(gi_42, position_97, normal_91, debug_2 == 2U);
}

float3 GiIrradiance_0(float3 position_98, float3 normal_92, uint debug_3, float3 view_53)
{
    if(debug_3 == 13U)
    {
        float3 _S1106 = GiPixelReference_0(position_98, normal_92, view_53);
        return _S1106;
    }
    bool _S1107;
    if(debug_3 == 7U)
    {
        _S1107 = true;
    }
    else
    {
        _S1107 = debug_3 == 8U;
    }
    if(_S1107)
    {
        return GiClipDebug_0(position_98, normal_92, debug_3 == 8U);
    }
    if(debug_3 == 12U)
    {
        return GiProbesDebug_0(position_98, normal_92);
    }
    if(debug_3 == 14U)
    {
        float3 _S1108 = GiProbeStateDebug_0(position_98, normal_92);
        return _S1108;
    }
    if(debug_3 == 15U)
    {
        float3 _S1109 = GiWorldIrradiance_0(position_98, normal_92, length(position_98 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));
        return _S1109;
    }
    if(debug_3 < 2U)
    {
        _S1107 = true;
    }
    else
    {
        _S1107 = debug_3 > 5U;
    }
    float3 result_16;
    if(_S1107)
    {
        GiSample_0 sample_17;
        if(any(view_53 != 0.0f))
        {
            GiSample_0 _S1110 = GiSampleSurface_1(position_98, normal_92, view_53, GiSeenFragment_0(), true);
            sample_17 = _S1110;
        }
        else
        {
            sample_17 = GiSampleAt_1(position_98, normal_92, GiSeenNone_0());
        }
        if(sample_17.valid_1)
        {
            result_16 = GiEvaluate_0(sample_17, normal_92);
        }
        else
        {
            result_16 = (float3)-1.0f;
        }
        return result_16;
    }
    GiData_0 gi_43 = GiClip_0(0U);
    if((gi_43.enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    float3 _S1111 = (float3)0.0f;
    uint clipIt_19 = 0U;
    float remaining_13 = 1.0f;
    result_16 = _S1111;
    float covered_5 = 0.0f;
    for(;;)
    {
        if(clipIt_19 < (gi_43.clipCount_0))
        {
            _S1107 = remaining_13 > 0.0f;
        }
        else
        {
            _S1107 = false;
        }
        if(_S1107)
        {
        }
        else
        {
            break;
        }
        float weight_21 = GiClipWeight_0(GiClipViewAt_0(clipIt_19), position_98);
        if(weight_21 <= 0.0f)
        {
            clipIt_19 = clipIt_19 + 1U;
            continue;
        }
        GiData_0 _S1112;
        if(clipIt_19 == 0U)
        {
            _S1112 = gi_43;
        }
        else
        {
            _S1112 = GiClip_0(clipIt_19);
        }
        float3 value_3 = GiIrradianceAt_0(_S1112, position_98, normal_92, debug_3);
        bool _S1113;
        if(debug_3 >= 3U)
        {
            _S1113 = debug_3 <= 5U;
        }
        else
        {
            _S1113 = false;
        }
        if(_S1113)
        {
            return value_3;
        }
        float share_14 = remaining_13 * weight_21;
        float remaining_14 = remaining_13 - share_14;
        if(any(value_3 < 0.0f))
        {
            remaining_13 = remaining_14;
            clipIt_19 = clipIt_19 + 1U;
            continue;
        }
        float3 result_17 = result_16 + share_14 * value_3;
        float covered_6 = covered_5 + share_14;
        remaining_13 = remaining_14;
        result_16 = result_17;
        covered_5 = covered_6;
        clipIt_19 = clipIt_19 + 1U;
    }
    if(covered_5 > 0.0f)
    {
        result_16 = result_16 / covered_5;
    }
    else
    {
        result_16 = (float3)-1.0f;
    }
    return result_16;
}

float4 GiNearAtFragment_0()
{
    if(!gFragmentGiNear_0)
    {
        return float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    if(GiNearAccumulated_0(GiClip_0(0U)))
    {
        return gSetGlobalTextures_gTextures_0[37U + ((GiClip_0(0U).nearFrame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    }
    return gSetGlobalTextures_gTextures_0[33U + ((GiClip_0(0U).nearFrame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
}

float GiLookupTrust_1(GiSample_0 sample_18, bool moving_14)
{
    float _S1114;
    if(sample_18.valid_1)
    {
        float _S1115 = sample_18.last_4.w;
        if(moving_14)
        {
            _S1114 = 0.019999999552965164f;
        }
        else
        {
            _S1114 = 0.20000000298023224f;
        }
        _S1114 = saturate(_S1115 / _S1114);
    }
    else
    {
        _S1114 = 0.0f;
    }
    return _S1114;
}

float3 GiNearIrradiance_0(float4 near_2, float3 indirect_4, float trust_1)
{
    float _S1116 = near_2.w;
    bool _S1117;
    if(_S1116 < 0.0f)
    {
        _S1117 = true;
    }
    else
    {
        _S1117 = (indirect_4.x) < 0.0f;
    }
    if(_S1117)
    {
        return indirect_4;
    }
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {
        _S1117 = true;
    }
    else
    {
        _S1117 = show_0 == 3U;
    }
    if(_S1117)
    {
        _S1117 = true;
    }
    else
    {
        _S1117 = show_0 == 4U;
    }
    if(_S1117)
    {
        return near_2.xyz;
    }
    if(show_0 == 2U)
    {
        return (float3)pow(saturate(_S1116), 2.2000000476837158f);
    }
    return lerp(near_2.xyz, indirect_4, (float3)(pow(saturate(_S1116), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_1));
}

float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {
        return (float3)-1.0f;
    }
    float4 light_40 = gSetGlobalTextures_gTextures_0[46U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    float3 _S1118;
    if((light_40.w) >= 0.0f)
    {
        _S1118 = light_40.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));
    }
    else
    {
        _S1118 = (float3)-1.0f;
    }
    return _S1118;
}

float TracedGlossyShare_0(float roughness_27, float strength_2)
{
    return (1.0f - smoothstep(0.44999998807907104f, 0.60000002384185791f, roughness_27)) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_2);
}

uint ReflectionStride_0()
{
    return 1U << (((gPushConstants_0.traced_0) >> 7U) & 3U);
}

uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S1119 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S1120 = (extent_3 + _S1119.stride_0 - 1U) / _S1119.stride_0;
    return _S1120;
}

float3 EmitterSpecular_0(Surface_0 surface_16, float3 view_54, float3 position_99)
{
    EmitterData_0 data_3 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S1121 = extent_4.x;
    uint _S1122 = _S1121 * extent_4.y;
    uint _S1123 = 48U + ((data_3.frame_0) & 1U);
    float _S1124 = distance(position_99, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);
    float _S1125 = max(0.0099999997764825821f * _S1124, 9.99999997475242708e-07f);
    float _S1126 = 0.0020000000949949026f * _S1124;
    Surface_0 specular_6 = surface_16;
    float3 _S1127 = (float3)0.0f;
    specular_6.diffuseColor_0 = _S1127;
    float2 at_21 = float2(gFragmentPixel_0) / float(data_3.stride_0);
    int2 _S1128 = int2(floor(at_21));
    float2 _S1129 = at_21 - float2(_S1128);
    int corner_8 = int(0);
    float weights_15 = 0.0f;
    float3 total_7 = _S1127;
    for(;;)
    {
        if(corner_8 < int(4))
        {
        }
        else
        {
            break;
        }
        int _S1130 = corner_8 & int(1);
        int _S1131 = corner_8 >> int(1);
        int2 tap_5 = _S1128 + int2(_S1130, _S1131);
        bool _S1132;
        if(any(tap_5 < int(0)))
        {
            _S1132 = true;
        }
        else
        {
            _S1132 = any(tap_5 >= int2(extent_4));
        }
        if(_S1132)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float4 seen_19 = gSetGlobalTextures_gTextures_0[_S1123].Load(int3(tap_5, int(0)));
        float _S1133 = seen_19.w;
        if(_S1133 < 0.0f)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float similar_0 = exp(- abs(dot(seen_19.xyz - position_99, surface_16.geometryNormal_5)) / _S1125) * pow(saturate(dot(EmitterUnpackNormal_0(_S1133), surface_16.geometryNormal_5)), 8.0f);
        float _S1134;
        if(_S1130 != int(0))
        {
            _S1134 = _S1129.x;
        }
        else
        {
            _S1134 = 1.0f - _S1129.x;
        }
        float _S1135;
        if(_S1131 != int(0))
        {
            _S1135 = _S1129.y;
        }
        else
        {
            _S1135 = 1.0f - _S1129.y;
        }
        float w_3 = _S1134 * _S1135 * similar_0;
        float weights_16 = weights_15 + w_3;
        uint index_18 = uint(tap_5.y) * _S1121 + uint(tap_5.x);
        uint4 light_41 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1122 + index_18];
        uint _S1136 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1122 + index_18].w;
        if(_S1136 == 0U)
        {
            weights_15 = weights_16;
            corner_8 = corner_8 + int(1);
            continue;
        }
        uint _S1137 = 3U * _S1122 + index_18;
        EmitterPoint_0 point_16;
        point_16.position_51 = asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1137].xyz);
        point_16.normal_51 = EmitterUnpackNormal_0(asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1137].w));
        point_16.emission_7 = asfloat(light_41.xyz);
        point_16.area_1 = 0.0f;
        point_16.doubleSided_0 = _S1136 == 2U;
        float3 toPoint_6;
        float distance_13;
        float geometry_7 = EmitterGeometry_0(position_99, surface_16.normal_28, point_16, _S1126 * _S1126, toPoint_6, distance_13);
        if(geometry_7 <= 0.0f)
        {
            weights_15 = weights_16;
            corner_8 = corner_8 + int(1);
            continue;
        }
        float3 total_8 = total_7 + w_3 * BaseLobe_0(specular_6, view_54, toPoint_6, dot(surface_16.normal_28, toPoint_6)) * point_16.emission_7 * geometry_7;
        weights_15 = weights_16;
        total_7 = total_8;
        corner_8 = corner_8 + int(1);
    }
    if(weights_15 > 9.9999997473787516e-05f)
    {
        total_7 = total_7 / weights_15;
    }
    else
    {
        total_7 = _S1127;
    }
    return total_7;
}

float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_2)
{
    return now_0;
}

float3 DebugHeat_0(float t_15)
{
    float _S1138 = saturate(t_15);
    float3 color_20;
    if(_S1138 < 0.20000000298023224f)
    {
        color_20 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S1138 / 0.20000000298023224f));
    }
    else
    {
        if(_S1138 < 0.40000000596046448f)
        {
            color_20 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S1138 - 0.20000000298023224f) / 0.20000000298023224f));
        }
        else
        {
            if(_S1138 < 0.60000002384185791f)
            {
                color_20 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S1138 - 0.40000000596046448f) / 0.20000000298023224f));
            }
            else
            {
                if(_S1138 < 0.80000001192092896f)
                {
                    color_20 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S1138 - 0.60000002384185791f) / 0.20000000298023224f));
                }
                else
                {
                    color_20 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S1138 - 0.80000001192092896f) / 0.20000000298023224f));
                }
            }
        }
    }
    return color_20 * color_20;
}

float SheenAlpha_0(float roughness_28)
{
    float _S1139 = max(roughness_28, 0.070000000298023224f);
    return _S1139 * _S1139;
}

float DistributionCharlie_0(float nDotH_4, float roughness_29)
{
    float alpha_8 = SheenAlpha_0(roughness_29);
    return (2.0f + 1.0f / alpha_8) * pow(max(1.0f - nDotH_4 * nDotH_4, 0.0f), 0.5f / alpha_8) / 6.2831854820251465f;
}

float SheenLambda_0(float cosine_7, float alpha_9)
{
    float _S1140 = 1.0f - alpha_9;
    float t_16 = _S1140 * _S1140;
    float a_6 = lerp(25.324499130249023f, 21.547300338745117f, t_16);
    float b_7 = lerp(3.324350118637085f, 3.8298699855804443f, t_16);
    float c_3 = lerp(0.16800999641418457f, 0.19822999835014343f, t_16);
    float d_12 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_16);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_16);
    bool _S1141 = cosine_7 < 0.5f;
    float x_7;
    if(_S1141)
    {
        x_7 = cosine_7;
    }
    else
    {
        x_7 = 0.5f;
    }
    float l_0 = a_6 / (1.0f + b_7 * pow(x_7, c_3)) + d_12 * x_7 + e_0;
    if(_S1141)
    {
        return exp(l_0);
    }
    float x1_0 = 1.0f - cosine_7;
    return exp(2.0f * l_0 - (a_6 / (1.0f + b_7 * pow(x1_0, c_3)) + d_12 * x1_0 + e_0));
}

float VisibilitySheen_0(float nDotL_7, float nDotV_4, float roughness_30)
{
    float alpha_10 = SheenAlpha_0(roughness_30);
    return saturate(1.0f / ((1.0f + SheenLambda_0(nDotV_4, alpha_10) + SheenLambda_0(nDotL_7, alpha_10)) * 4.0f * nDotV_4 * nDotL_7));
}

float3 EnvironmentSheenRadiance_0(int _S1142, float3 _S1143, float _S1144)
{
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S1142].samplerId_1], EnvironmentCoordinates_0(EnvironmentDirection_0(_S1143)), _S1144 * (gSetModelInstances_gEnvironment_0[_S1142].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}

float3 Shade_0(Surface_0 surface_17, float3 view_55, float3 position_100, float4 tracedBase_0, float4 tracedCoat_0)
{
    Surface_0 _S1145 = surface_17;
    float3 normal_93 = _S1145.normal_28;
    float roughness_31 = _S1145.roughness_9;
    float _S1146 = max(dot(_S1145.normal_28, view_55), 9.9999997473787516e-05f);
    float3 environmentSpecular_0 = EnvironmentSpecular_0(surface_17, view_55);
    SurfaceUnderSpecular_0(_S1145, environmentSpecular_0);
    float3 reflectionNormal_1 = ReflectionNormal_0(_S1145, view_55);
    float3 _S1147 = - view_55;
    float3 reflected_3 = DominantDirection_0(reflectionNormal_1, reflect(_S1147, reflectionNormal_1), roughness_31);
    float3 _S1148 = 2.0f * _S1146 * normal_93 - view_55;
    float3 _S1149 = EnvironmentRadiance_1(int(0), reflected_3, roughness_31);
    float3 environmentRadiance_0;
    if((_S1145.retroreflection_1) > 0.0f)
    {
        environmentRadiance_0 = lerp(_S1149, EnvironmentRadiance_1(int(0), DominantDirection_0(reflectionNormal_1, view_55, roughness_31), roughness_31), (float3)_S1145.retroreflection_1);
    }
    else
    {
        environmentRadiance_0 = _S1149;
    }
    float3 fogLight_4;
    float3 fogTransmittance_4;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), reflected_3, position_100.y, roughness_31, 1.0f, fogLight_4, fogTransmittance_4);
    float3 environmentRadiance_1 = environmentRadiance_0 * fogTransmittance_4 + fogLight_4;
    uint debugView_3 = DebugView_0();
    if((DebugViewGi_0(debugView_3)) != 0U)
    {
        float3 debug_4 = GiIrradiance_0(position_100, normal_93, GiDebug_0(), view_55);
        if((debug_4.x) >= 0.0f)
        {
            environmentRadiance_0 = debug_4;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    float4 near_3 = GiNearAtFragment_0();
    if(debugView_3 == 38U)
    {
        float _S1150 = near_3.w;
        if(_S1150 > 0.0f)
        {
            environmentRadiance_0 = near_3.xyz / _S1150;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    float _S1151 = near_3.w;
    bool _S1152 = _S1151 >= 0.0f;
    bool gather_2;
    if(_S1152)
    {
        gather_2 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearGather_0) != 0U;
    }
    else
    {
        gather_2 = false;
    }
    float gatherShare_0;
    if(gather_2)
    {
        gatherShare_0 = smoothstep(0.019999999552965164f, 0.10000000149011612f, _S1151);
    }
    else
    {
        gatherShare_0 = 0.0f;
    }
    bool gathered_0 = gatherShare_0 >= 1.0f;
    bool giMoving_0 = false;
    float4 _S1153 = (float4)0.0f;
    GiSample_0 gi_44;
    gi_44.r_5 = _S1153;
    gi_44.g_1 = _S1153;
    gi_44.b_2 = _S1153;
    gi_44.z_0 = _S1153;
    gi_44.last_4 = _S1153;
    gi_44.valid_1 = false;
    gi_44.inside_0 = false;
    gi_44.held_0 = 0.0f;
    gi_44.inside_0 = true;
    gi_44.held_0 = 1.0f;
    bool highlights_2;
    if(!gathered_0)
    {
        GiSeen_0 _S1154 = GiSeenFragment_0();
        if(_S1151 < 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = gather_2;
        }
        GiSample_0 _S1155 = GiSampleSurface_0(position_100, normal_93, view_55, _S1154, highlights_2, giMoving_0, true);
        gi_44 = _S1155;
    }
    float giTrust_0;
    if(gather_2)
    {
        if(gi_44.valid_1)
        {
            giTrust_0 = 1.0f - gatherShare_0;
        }
        else
        {
            giTrust_0 = 0.0f;
        }
    }
    else
    {
        if(_S1152)
        {
            giTrust_0 = GiLookupTrust_1(gi_44, giMoving_0);
        }
        else
        {
            giTrust_0 = 1.0f;
        }
    }
    float3 indirect_5;
    float tracedShare_0;
    if(gi_44.valid_1)
    {
        indirect_5 = GiEvaluate_0(gi_44, normal_93);
    }
    else
    {
        if(gi_44.inside_0)
        {
            tracedShare_0 = 0.0f;
        }
        else
        {
            tracedShare_0 = -1.0f;
        }
        indirect_5 = (float3)tracedShare_0;
    }
    if(gi_44.inside_0)
    {
        highlights_2 = (gi_44.held_0) < 1.0f;
    }
    else
    {
        highlights_2 = false;
    }
    if(highlights_2)
    {
        indirect_5 = lerp(EnvironmentIrradiance_0(int(0), normal_93), indirect_5, (float3)gi_44.held_0);
    }
    float3 diffuseEnvironment_0;
    if(gather_2)
    {
        uint show_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
        float3 light_42 = near_3.xyz / max(_S1151, 0.0010000000474974513f);
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 0U)
        {
            float3 _S1156 = EnvironmentIrradiance_0(int(0), normal_93);
            if(gathered_0)
            {
                tracedShare_0 = GiHeld_0(position_100);
            }
            else
            {
                tracedShare_0 = gi_44.held_0;
            }
            diffuseEnvironment_0 = lerp(_S1156, light_42, (float3)tracedShare_0);
        }
        else
        {
            diffuseEnvironment_0 = light_42;
        }
        if(show_1 == 2U)
        {
            indirect_5 = (float3)pow(saturate(_S1151), 2.2000000476837158f);
        }
        else
        {
            if(show_1 == 1U)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = !gi_44.valid_1;
            }
            if(gather_2)
            {
                environmentRadiance_0 = diffuseEnvironment_0;
            }
            else
            {
                environmentRadiance_0 = lerp(indirect_5, diffuseEnvironment_0, (float3)gatherShare_0);
            }
            indirect_5 = environmentRadiance_0;
        }
    }
    else
    {
        indirect_5 = GiNearIrradiance_0(near_3, indirect_5, giTrust_0);
    }
    float3 emitted_4 = EmitterIrradiance_0();
    if(debugView_3 == 34U)
    {
        gather_2 = true;
    }
    else
    {
        gather_2 = debugView_3 == 35U;
    }
    if(gather_2)
    {
        gather_2 = true;
    }
    else
    {
        gather_2 = debugView_3 == 36U;
    }
    if(gather_2)
    {
        if((emitted_4.x) >= 0.0f)
        {
            environmentRadiance_0 = emitted_4;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    if(debugView_3 == 14U)
    {
        if((indirect_5.x) >= 0.0f)
        {
            environmentRadiance_0 = indirect_5;
        }
        else
        {
            environmentRadiance_0 = EnvironmentIrradiance_0(int(0), normal_93);
        }
        return environmentRadiance_0;
    }
    bool _S1157 = (indirect_5.x) >= 0.0f;
    if(_S1157)
    {
        float3 luminance_1 = float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f);
        environmentRadiance_0 = lerp(environmentRadiance_1 * saturate(dot(indirect_5, luminance_1) / max(dot(EnvironmentIrradiance_0(int(0), normal_93), luminance_1), 9.9999997473787516e-05f)), lerp(indirect_5, GiEvaluate_0(gi_44, reflected_3), (float3)giTrust_0), (float3)smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_31));
    }
    else
    {
        environmentRadiance_0 = environmentRadiance_1;
    }
    bool _S1158 = TracedReflectionsOn_0();
    float untraced_0;
    float unshadowed_1;
    float coatGlossyShare_0;
    if(_S1158)
    {
        float strength_3 = dot(environmentSpecular_0, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f)) * _S1145.occlusion_1;
        if(TracedGlossyHere_0())
        {
            bool _S1159 = debugView_3 == 0U;
            if(_S1159)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = debugView_3 == 13U;
            }
            if(gather_2)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = debugView_3 == 15U;
            }
            if(gather_2)
            {
                highlights_2 = true;
            }
            else
            {
                highlights_2 = debugView_3 == 37U;
            }
            if(highlights_2)
            {
                tracedShare_0 = TracedGlossyShare_0(roughness_31, strength_3);
            }
            else
            {
                tracedShare_0 = 0.0f;
            }
            float coatStrength_1 = 0.0f;
            if((_S1145.clearcoat_1) > 0.0f)
            {
                float3 _S1160 = ClearcoatReflected_0(_S1145, view_55, coatStrength_1);
            }
            if(_S1159)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = debugView_3 == 13U;
            }
            bool coatShown_0;
            if(gather_2)
            {
                coatShown_0 = true;
            }
            else
            {
                coatShown_0 = debugView_3 == 37U;
            }
            if(coatShown_0)
            {
                gather_2 = (_S1145.clearcoat_1) > 0.0f;
            }
            else
            {
                gather_2 = false;
            }
            if(gather_2)
            {
                untraced_0 = TracedGlossyShare_0(_S1145.clearcoatRoughness_0, coatStrength_1);
            }
            else
            {
                untraced_0 = 0.0f;
            }
            if((_S1145.clearcoatRoughness_0) > 0.15000000596046448f)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = (ReflectionStride_0()) > 1U;
            }
            bool coat_1;
            if(gather_2)
            {
                coat_1 = (untraced_0 * coatStrength_1) > (tracedShare_0 * strength_3);
            }
            else
            {
                coat_1 = false;
            }
            if(coat_1)
            {
                unshadowed_1 = untraced_0;
            }
            else
            {
                unshadowed_1 = tracedShare_0;
            }
            if(unshadowed_1 > 0.0f)
            {
                if(coat_1)
                {
                    tracedShare_0 = 0.0f;
                    coatGlossyShare_0 = untraced_0;
                }
                else
                {
                    float3 environmentRadiance_2 = environmentRadiance_0 * (1.0f - tracedShare_0);
                    coatGlossyShare_0 = 0.0f;
                    environmentRadiance_0 = environmentRadiance_2;
                }
            }
            else
            {
                coatGlossyShare_0 = 0.0f;
            }
        }
        else
        {
            float tracedShare_1 = TracedShare_1(roughness_31, strength_3);
            if((tracedBase_0.w) > 0.0f)
            {
                float3 _S1161 = lerp(environmentRadiance_0, tracedBase_0.xyz, (float3)tracedShare_1);
                tracedShare_0 = tracedShare_1;
                environmentRadiance_0 = _S1161;
            }
            else
            {
                tracedShare_0 = 0.0f;
            }
            coatGlossyShare_0 = 0.0f;
        }
    }
    else
    {
        tracedShare_0 = 0.0f;
        coatGlossyShare_0 = 0.0f;
    }
    if(debugView_3 == 37U)
    {
        if(tracedShare_0 > 0.0f)
        {
            gather_2 = true;
        }
        else
        {
            gather_2 = coatGlossyShare_0 > 0.0f;
        }
        if(gather_2)
        {
            if(TracedGlossyHere_0())
            {
                environmentRadiance_0 = (float3)0.0f;
            }
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    if(debugView_3 == 15U)
    {
        return _S1145.occlusion_1 * environmentSpecular_0 * environmentRadiance_0;
    }
    float3 _S1162 = _S1145.diffuseColor_0;
    if(_S1157)
    {
    }
    else
    {
        indirect_5 = EnvironmentIrradiance_0(int(0), normal_93);
    }
    float3 diffuseEnvironment_1 = _S1162 * indirect_5;
    if((_S1145.diffuseTransmission_1) > 0.0f)
    {
        float3 _S1163 = - normal_93;
        float3 behind_5 = GiIrradiance_0(position_100, _S1163, 0U, (float3)0.0f);
        float3 _S1164 = _S1145.diffuseTransmissionColor_0;
        if((behind_5.x) >= 0.0f)
        {
            indirect_5 = behind_5;
        }
        else
        {
            indirect_5 = EnvironmentIrradiance_0(int(0), _S1163);
        }
        diffuseEnvironment_0 = lerp(diffuseEnvironment_1, _S1164 * indirect_5, (float3)_S1145.diffuseTransmission_1);
    }
    else
    {
        diffuseEnvironment_0 = diffuseEnvironment_1;
    }
    float3 result_18 = _S1145.occlusion_1 * (diffuseEnvironment_0 + environmentSpecular_0 * environmentRadiance_0) + _S1145.transmitted_0 * (1.0f - environmentSpecular_0);
    float _S1165 = max(_S1145.sheenColor_0.x, max(_S1145.sheenColor_0.y, _S1145.sheenColor_0.z));
    float sheenAlbedoView_0 = SheenAlbedo_0(_S1146, _S1145.sheenRoughness_0);
    bool _S1166 = _S1165 > 0.0f;
    float3 result_19;
    if(_S1166)
    {
        result_19 = result_18 * (1.0f - _S1165 * sheenAlbedoView_0) + _S1145.occlusion_1 * _S1145.sheenColor_0 * sheenAlbedoView_0 * EnvironmentSheenRadiance_0(int(0), reflect(_S1147, normal_93), _S1145.sheenRoughness_0);
    }
    else
    {
        result_19 = result_18;
    }
    float coatFresnel_0 = ClearcoatFresnel_0(_S1145, view_55);
    float _S1167 = max(dot(_S1145.clearcoatNormal_0, view_55), 9.9999997473787516e-05f);
    float _S1168 = max(_S1145.clearcoatRoughness_0 * _S1145.clearcoatRoughness_0, 0.0010000000474974513f);
    if((_S1145.clearcoat_1) > 0.0f)
    {
        gatherShare_0 = SpecularEnergyCompensation_0((float3)0.039999999105930328f, EnvironmentBrdfTerms_0(_S1145.clearcoatRoughness_0, _S1167)).x;
    }
    else
    {
        gatherShare_0 = 1.0f;
    }
    float3 lit_12;
    if((_S1145.clearcoat_1) > 0.0f)
    {
        float coatStrength_2;
        float3 coatReflected_0 = ClearcoatReflected_0(_S1145, view_55, coatStrength_2);
        float3 _S1169 = EnvironmentRadiance_1(int(0), coatReflected_0, _S1145.clearcoatRoughness_0);
        if(_S1158)
        {
            untraced_0 = TracedShare_1(_S1145.clearcoatRoughness_0, coatStrength_2);
        }
        else
        {
            untraced_0 = 0.0f;
        }
        if(TracedGlossyHere_0())
        {
            if(coatGlossyShare_0 > 0.0f)
            {
                lit_12 = _S1169 * (1.0f - coatGlossyShare_0);
            }
            else
            {
                lit_12 = _S1169;
            }
        }
        else
        {
            if((tracedCoat_0.w) > 0.0f)
            {
                lit_12 = lerp(_S1169, tracedCoat_0.xyz, (float3)untraced_0);
            }
            else
            {
                lit_12 = _S1169;
            }
        }
        result_19 = result_19 * (1.0f - coatFresnel_0) + _S1145.occlusion_1 * _S1145.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, _S1145.clearcoatRoughness_0, _S1167) * lit_12;
    }
    if(debugView_3 == 13U)
    {
        return result_19;
    }
    if(debugView_3 == 12U)
    {
        result_19 = (float3)0.0f;
    }
    if(TracedGlossyHere_0())
    {
        untraced_0 = 1.0f - tracedShare_0;
    }
    else
    {
        untraced_0 = 1.0f - TracedGlossyShare_0(roughness_31, 1.0f);
    }
    bool _S1170 = (emitted_4.x) >= 0.0f;
    if(_S1170)
    {
        gather_2 = untraced_0 > 0.0f;
    }
    else
    {
        gather_2 = false;
    }
    if(gather_2)
    {
        highlights_2 = coatGlossyShare_0 <= 0.0f;
    }
    else
    {
        highlights_2 = false;
    }
    if(highlights_2)
    {
        float3 _S1171 = EmitterSpecular_0(_S1145, view_55, position_100);
        environmentRadiance_0 = _S1171;
    }
    else
    {
        environmentRadiance_0 = (float3)0.0f;
    }
    float3 specular_7 = EmitterSpecularOverFrames_0(environmentRadiance_0, highlights_2);
    if(_S1170)
    {
        result_19 = result_19 + _S1145.diffuseColor_0 * emitted_4;
    }
    if(highlights_2)
    {
        result_19 = result_19 + untraced_0 * specular_7;
    }
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1172 = ClusterLights_0(position_100, clusterFirst_1, clusterCount_1);
    if(debugView_3 == 10U)
    {
        if(clusterCount_1 == 0U)
        {
            environmentRadiance_0 = (float3)0.0f;
        }
        else
        {
            environmentRadiance_0 = DebugHeat_0(log2(1.0f + float(clusterCount_1)) / 8.0f);
        }
        return environmentRadiance_0;
    }
    uint clusterIt_1;
    uint lightIt_4;
    if(debugView_3 == 9U)
    {
        clusterIt_1 = 0U;
        unshadowed_1 = 0.0f;
        float reaching_0 = 0.0f;
        for(;;)
        {
            if(clusterIt_1 < clusterCount_1)
            {
            }
            else
            {
                break;
            }
            if(_S1172)
            {
                lightIt_4 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_1 + clusterIt_1);
            }
            else
            {
                lightIt_4 = clusterIt_1;
            }
            LightData_0 light_43 = gSetModelInstances_gLights_0.Load(lightIt_4);
            float3 toLight_13;
            float _S1173 = LightFalloff_0(light_43, position_100, toLight_13);
            float3 _S1174 = float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f);
            float weight_22 = _S1173 * saturate(dot(normal_93, toLight_13)) * dot(light_43.intensity_0.xyz, _S1174);
            if(weight_22 <= 0.0f)
            {
                clusterIt_1 = clusterIt_1 + 1U;
                continue;
            }
            float unshadowed_2 = unshadowed_1 + weight_22;
            float3 _S1175 = ShadowFactor_0(lightIt_4, light_43, position_100, _S1145.geometryNormal_5, toLight_13);
            float reaching_1 = reaching_0 + weight_22 * dot(_S1175, _S1174);
            unshadowed_1 = unshadowed_2;
            reaching_0 = reaching_1;
            clusterIt_1 = clusterIt_1 + 1U;
        }
        if(unshadowed_1 > 0.0f)
        {
            environmentRadiance_0 = (float3)pow(reaching_0 / unshadowed_1, 2.2000000476837158f);
        }
        else
        {
            environmentRadiance_0 = float3(0.0f, 0.0f, 0.05000000074505806f);
        }
        return environmentRadiance_0;
    }
    clusterIt_1 = 0U;
    for(;;)
    {
        if(clusterIt_1 < clusterCount_1)
        {
        }
        else
        {
            break;
        }
        if(_S1172)
        {
            lightIt_4 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_1 + clusterIt_1);
        }
        else
        {
            lightIt_4 = clusterIt_1;
        }
        LightData_0 light_44 = gSetModelInstances_gLights_0.Load(lightIt_4);
        float3 toLight_14;
        float3 attenuation_6 = LightAttenuation_0(lightIt_4, light_44, position_100, _S1145.geometryNormal_5, toLight_14);
        if(all(attenuation_6 <= 0.0f))
        {
            clusterIt_1 = clusterIt_1 + 1U;
            continue;
        }
        float3 halfway_1 = normalize(toLight_14 + view_55);
        float vDotH_0 = saturate(dot(view_55, halfway_1));
        float3 _S1176 = (float3)0.0f;
        float nDotL_8 = dot(normal_93, toLight_14);
        float3 lit_13;
        if(nDotL_8 > 0.0f)
        {
            float nDotH_5 = saturate(dot(normal_93, halfway_1));
            float3 lit_14 = BaseLobe_0(_S1145, view_55, toLight_14, nDotL_8);
            if((_S1145.retroreflection_1) > 0.0f)
            {
                lit_12 = lerp(lit_14, BaseLobe_0(_S1145, _S1148, toLight_14, nDotL_8), (float3)_S1145.retroreflection_1);
            }
            else
            {
                lit_12 = lit_14;
            }
            float3 lit_15 = lit_12 * nDotL_8;
            if(_S1166)
            {
                lit_13 = lit_15 * min(1.0f - _S1165 * sheenAlbedoView_0, 1.0f - _S1165 * SheenAlbedo_0(nDotL_8, _S1145.sheenRoughness_0)) + _S1145.sheenColor_0 * DistributionCharlie_0(nDotH_5, _S1145.sheenRoughness_0) * VisibilitySheen_0(nDotL_8, _S1146, _S1145.sheenRoughness_0) * nDotL_8;
            }
            else
            {
                lit_13 = lit_15;
            }
            lit_12 = lit_13;
        }
        else
        {
            lit_12 = _S1176;
        }
        if((_S1145.diffuseTransmission_1) > 0.0f)
        {
            gather_2 = nDotL_8 < 0.0f;
        }
        else
        {
            gather_2 = false;
        }
        if(gather_2)
        {
            lit_13 = lit_12 + _S1145.diffuseTransmission_1 * _S1145.diffuseTransmissionColor_0 / 3.1415927410125732f * - nDotL_8;
        }
        else
        {
            lit_13 = lit_12;
        }
        float coatNDotL_0 = dot(_S1145.clearcoatNormal_0, toLight_14);
        float3 lit_16;
        if((_S1145.clearcoat_1) > 0.0f)
        {
            float3 lit_17 = lit_13 * (1.0f - coatFresnel_0);
            if(coatNDotL_0 > 0.0f)
            {
                lit_16 = lit_17 + _S1145.clearcoat_1 * gatherShare_0 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, vDotH_0) * DistributionGgx_0(saturate(dot(_S1145.clearcoatNormal_0, halfway_1)), _S1168) * VisibilitySmithGgxCorrelated_0(coatNDotL_0, _S1167, _S1168) * coatNDotL_0;
            }
            else
            {
                lit_16 = lit_17;
            }
        }
        else
        {
            lit_16 = lit_13;
        }
        result_19 = result_19 + lit_16 * light_44.intensity_0.xyz * attenuation_6;
        clusterIt_1 = clusterIt_1 + 1U;
    }
    return result_19;
}

struct VertexOutput_0
{
    VertexP3fN3fTa4fT014fC4f_0 vertex_0 : VERTEX;
    float4 hPos_0 : SV_Position;
    float modelScale_0 : MODEL_SCALE;
    nointerpolation uint materialId_2 : MATERIAL_ID;
    float3 previousPosition_0 : PREVIOUS_POSITION;
    nointerpolation uint drawRecord_0 : DRAW_RECORD;
    nointerpolation uint visibilityInstance_0 : VISIBILITY_INSTANCE;
};

bool Layer_0(uint _S1177, uint _S1178)
{
    return ((gSetMaterial_gMaterialData_0[_S1177].flags_0) & _S1178) != 0U;
}

float3 MultiscatterColor_0(uint _S1179, float4 _S1180)
{
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S1179].multiscatterColor_0.xyz;
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S1179].flags_0) & 2147483648U) != 0U)
    {
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S1179].multiscatterColorView_0, _S1180).xyz;
    }
    else
    {
        multiscatter_3 = multiscatter_2;
    }
    return multiscatter_3;
}

float4 ShadeFragment_0(VertexOutput_0 input_0, bool isFrontFace_0, bool scatterPass_0)
{
    uint materialId_3 = input_0.materialId_2;
    float4 color_21 = input_0.vertex_0.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;
    float _S1181 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {
        color_21.xyz = color_21.xyz * GroundChecker_0(input_0.vertex_0.texCoord01_0.xy, _S1181);
    }
    uint _S1182 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;
    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_19 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, input_0.vertex_0.texCoord01_0);
        if((sample_19.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {
            CutOutFragment_0();
        }
        color_21 = color_21 * sample_19;
    }
    bool unlit_0;
    if((_S1182 & 2U) != 0U)
    {
        unlit_0 = (SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].alphaView_0, input_0.vertex_0.texCoord01_0).x) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0);
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        CutOutFragment_0();
    }
    float faceSign_2;
    if(isFrontFace_0)
    {
        faceSign_2 = 1.0f;
    }
    else
    {
        faceSign_2 = -1.0f;
    }
    float3 _S1183 = input_0.vertex_0.normal_1;
    if((dot(_S1183, _S1183)) == 0.0f)
    {
        unlit_0 = true;
    }
    else
    {
        unlit_0 = (_S1182 & 64U) != 0U;
    }
    float3 normal_94;
    if(unlit_0)
    {
        normal_94 = float3(0.0f, 0.0f, 1.0f);
    }
    else
    {
        normal_94 = normalize(input_0.vertex_0.normal_1);
    }
    float3 geometryNormal_14 = faceSign_2 * normal_94;
    bool _S1184;
    if(!unlit_0)
    {
        _S1184 = (_S1182 & 4U) != 0U;
    }
    else
    {
        _S1184 = false;
    }
    if(_S1184)
    {
        normal_94 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_94, input_0.vertex_0.tangent_0, input_0.vertex_0.position_0, input_0.vertex_0.texCoord01_0, faceSign_2);
    }
    else
    {
        normal_94 = geometryNormal_14;
    }
    float4 _S1185 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;
    float3 emissive_2;
    if((_S1182 & 8U) != 0U)
    {
        emissive_2 = emissive_1 * EmissiveTexel_0(SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].emissiveView_0, input_0.vertex_0.texCoord01_0).xyz);
    }
    else
    {
        emissive_2 = emissive_1;
    }
    uint debugView_4;
    if(scatterPass_0)
    {
        debugView_4 = 0U;
    }
    else
    {
        debugView_4 = DebugView_0();
    }
    float3 unlitEmissive_0;
    if(unlit_0)
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
        if((_S1182 & 64U) != 0U)
        {
            unlitEmissive_0 = (float3)0.0f;
        }
        else
        {
            unlitEmissive_0 = emissive_2;
        }
        float3 value_4;
        bool _S1186 = DebugSurfaceValue_0(debugView_4, color_21.xyz, normal_94, geometryNormal_14, 1.0f, 0.0f, 1.0f, input_0.materialId_2, input_0.vertex_0.texCoord01_0.xy, value_4);
        if(_S1186)
        {
            return float4(value_4, color_21.w);
        }
        if(debugView_4 != 0U)
        {
            if(debugView_4 == 11U)
            {
                normal_94 = color_21.xyz + unlitEmissive_0;
            }
            else
            {
                normal_94 = (float3)0.0f;
            }
            return float4(normal_94, color_21.w);
        }
        return float4(color_21.xyz + unlitEmissive_0, color_21.w);
    }
    float metallic_7 = gSetMaterial_gMaterialData_0[materialId_3].metallic_0;
    float roughness_32 = gSetMaterial_gMaterialData_0[materialId_3].roughness_0;
    float metallic_8;
    float roughness_33;
    if((_S1182 & 32U) != 0U)
    {
        float2 sample_20 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].metallicRoughnessView_0, input_0.vertex_0.texCoord01_0).xy;
        float roughness_34 = roughness_32 * sample_20.x;
        metallic_8 = metallic_7 * sample_20.y;
        roughness_33 = roughness_34;
    }
    else
    {
        metallic_8 = metallic_7;
        roughness_33 = roughness_32;
    }
    float occlusion_2;
    if((_S1182 & 16U) != 0U)
    {
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, input_0.vertex_0.texCoord01_0).x, _S1185.w);
    }
    else
    {
        occlusion_2 = 1.0f;
    }
    float specular_8 = gSetMaterial_gMaterialData_0[materialId_3].specular_0;
    float specular_9;
    if((_S1182 & 128U) != 0U)
    {
        specular_9 = specular_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, input_0.vertex_0.texCoord01_0).x;
    }
    else
    {
        specular_9 = specular_8;
    }
    float4 _S1187 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);
    float4 specularColor_3;
    if((_S1182 & 256U) != 0U)
    {
        specularColor_3 = specularColor_2 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularColorView_0, input_0.vertex_0.texCoord01_0);
    }
    else
    {
        specularColor_3 = specularColor_2;
    }
    Surface_0 surface_18;
    surface_18.occlusion_1 = occlusion_2;
    surface_18.normal_28 = normal_94;
    surface_18.geometryNormal_5 = geometryNormal_14;
    surface_18.clearcoat_1 = 0.0f;
    surface_18.clearcoatRoughness_0 = 0.0f;
    surface_18.clearcoatNormal_0 = geometryNormal_14;
    if(Layer_0(input_0.materialId_2, 1024U))
    {
        float4 _S1188 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;
        surface_18.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S1182 & 2048U) != 0U)
        {
            surface_18.clearcoat_1 = surface_18.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, input_0.vertex_0.texCoord01_0).x;
        }
        surface_18.clearcoatRoughness_0 = _S1188.y;
        if((_S1182 & 4096U) != 0U)
        {
            surface_18.clearcoatRoughness_0 = surface_18.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, input_0.vertex_0.texCoord01_0).x;
        }
        if((_S1182 & 8192U) != 0U)
        {
            surface_18.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S1188.z, normalize(input_0.vertex_0.normal_1), input_0.vertex_0.tangent_0, input_0.vertex_0.position_0, input_0.vertex_0.texCoord01_0, faceSign_2);
        }
    }
    float3 _S1189 = (float3)0.0f;
    surface_18.sheenColor_0 = _S1189;
    surface_18.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {
        float4 _S1190 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;
        surface_18.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S1182 & 32768U) != 0U)
        {
            surface_18.sheenColor_0 = surface_18.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, input_0.vertex_0.texCoord01_0).xyz;
        }
        surface_18.sheenRoughness_0 = _S1190.w;
        if((_S1182 & 65536U) != 0U)
        {
            surface_18.sheenRoughness_0 = surface_18.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, input_0.vertex_0.texCoord01_0).x;
        }
    }
    if((_S1182 & 512U) != 0U)
    {
        surface_18.f0_4 = specularColor_3.xyz;
        surface_18.f90_3 = 1.0f;
        surface_18.diffuseColor_0 = color_21.xyz;
        surface_18.roughness_9 = 1.0f - saturate(roughness_32 * specularColor_3.w);
    }
    else
    {
        float ior_8 = _S1187.w;
        float reflectance_2 = (ior_8 - 1.0f) / (ior_8 + 1.0f);
        float3 _S1191 = (float3)metallic_8;
        surface_18.f0_4 = lerp(min(reflectance_2 * reflectance_2 * specularColor_3.xyz, (float3)1.0f) * specular_9, color_21.xyz, _S1191);
        surface_18.f90_3 = lerp(specular_9, 1.0f, metallic_8);
        surface_18.diffuseColor_0 = lerp(color_21.xyz, _S1189, _S1191);
        surface_18.roughness_9 = roughness_33;
    }
    uint viewId_8 = gShadingViewId_0;
    float3 view_56 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - input_0.vertex_0.position_0);
    surface_18.transmitted_0 = _S1189;
    gShadingTransmissive_0 = false;
    float transmissionSpread_0;
    float transmissionIor_0;
    float transmission_2;
    float transmissionThickness_0;
    if(Layer_0(input_0.materialId_2, 131072U))
    {
        float4 _S1192 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S1182 & 262144U) != 0U)
        {
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, input_0.vertex_0.texCoord01_0).x;
        }
        else
        {
            transmissionSpread_0 = transmission_3;
        }
        float transmissionThickness_1 = _S1192.y;
        if((_S1182 & 524288U) != 0U)
        {
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, input_0.vertex_0.texCoord01_0).x;
        }
        else
        {
            transmissionIor_0 = transmissionThickness_1;
        }
        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S1187.w;
        float _S1193 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S1192.w;
        surface_18.diffuseColor_0 = surface_18.diffuseColor_0 * (1.0f - transmissionSpread_0);
        float _S1194 = transmissionSpread_0;
        transmissionSpread_0 = _S1193;
        transmissionIor_0 = transmissionIor_1;
        transmission_2 = _S1194;
        transmissionThickness_0 = transmissionThickness_2;
    }
    else
    {
        transmissionSpread_0 = 0.0f;
        transmissionIor_0 = 1.0f;
        transmission_2 = 0.0f;
        transmissionThickness_0 = 0.0f;
    }
    surface_18.anisotropy_1 = 0.0f;
    surface_18.anisotropyT_0 = _S1189;
    surface_18.anisotropyB_0 = _S1189;
    float thickness_7;
    if(Layer_0(input_0.materialId_2, 1048576U))
    {
        TextureView_0 frameView_0;
        frameView_0.uTransform_0 = float4(1.0f, 0.0f, 0.0f, 0.0f);
        frameView_0.vTransform_0 = float4(0.0f, 1.0f, 0.0f, 0.0f);
        frameView_0.textureId_0 = 0U;
        frameView_0.samplerId_0 = 0U;
        frameView_0.texCoordSet_0 = 0U;
        frameView_0.flags_1 = 0U;
        float2 _S1195 = float2(1.0f, 0.0f);
        float4 _S1196 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;
        float strength_4 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;
        float2 direction_42;
        if((_S1182 & 2097152U) != 0U)
        {
            TextureView_0 _S1197 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);
            frameView_0 = _S1197;
            float3 sample_21 = SampleView_0(_S1197, ViewTexCoord_0(_S1197, input_0.vertex_0.texCoord01_0)).xyz;
            float strength_5 = strength_4 * sample_21.z;
            direction_42 = sample_21.xy * 2.0f - 1.0f;
            thickness_7 = strength_5;
        }
        else
        {
            direction_42 = _S1195;
            thickness_7 = strength_4;
        }
        float _S1198 = _S1196.y;
        float _S1199 = direction_42.x;
        float _S1200 = _S1196.z;
        float _S1201 = direction_42.y;
        float3x3 frame_4 = SurfaceFrame_0(normalize(input_0.vertex_0.normal_1), input_0.vertex_0.tangent_0, input_0.vertex_0.position_0, input_0.vertex_0.texCoord01_0, frameView_0, faceSign_2);
        float3 t_17 = (_S1198 * _S1199 - _S1200 * _S1201) * frame_4[int(0)] - (_S1200 * _S1199 + _S1198 * _S1201) * frame_4[int(1)];
        float3 t_18 = t_17 - normal_94 * dot(normal_94, t_17);
        if((dot(t_18, t_18)) > 9.99999993922529029e-09f)
        {
            surface_18.anisotropy_1 = saturate(thickness_7);
            float3 _S1202 = normalize(t_18);
            surface_18.anisotropyT_0 = _S1202;
            surface_18.anisotropyB_0 = cross(normal_94, _S1202);
        }
    }
    surface_18.iridescence_1 = 0.0f;
    surface_18.iridescenceFresnel_0 = _S1189;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {
        float4 _S1203 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;
        surface_18.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S1182 & 8388608U) != 0U)
        {
            surface_18.iridescence_1 = surface_18.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, input_0.vertex_0.texCoord01_0).x;
        }
        float _S1204 = _S1203.w;
        if((_S1182 & 16777216U) != 0U)
        {
            thickness_7 = lerp(_S1203.z, _S1204, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, input_0.vertex_0.texCoord01_0).x);
        }
        else
        {
            thickness_7 = _S1204;
        }
        surface_18.iridescenceFresnel_0 = IridescenceFresnel_0(1.0f, _S1203.y, max(dot(normal_94, view_56), 9.9999997473787516e-05f), thickness_7, surface_18.f0_4);
    }
    surface_18.diffuseTransmission_1 = 0.0f;
    surface_18.diffuseTransmissionColor_0 = _S1189;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {
        float4 _S1205 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;
        surface_18.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S1182 & 67108864U) != 0U)
        {
            surface_18.diffuseTransmission_1 = surface_18.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, input_0.vertex_0.texCoord01_0).x;
        }
        surface_18.diffuseTransmissionColor_0 = _S1205.xyz;
        if((_S1182 & 134217728U) != 0U)
        {
            surface_18.diffuseTransmissionColor_0 = surface_18.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, input_0.vertex_0.texCoord01_0).xyz;
        }
    }
    float3 _S1206 = (float3)1.0f;
    if((surface_18.diffuseTransmission_1) > 0.0f)
    {
        float4 _S1207 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float thickness_8 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S1182 & 524288U) != 0U)
        {
            thickness_7 = thickness_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, input_0.vertex_0.texCoord01_0).x;
        }
        else
        {
            thickness_7 = thickness_8;
        }
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S1207.z, thickness_7 * input_0.modelScale_0);
    }
    else
    {
        unlitEmissive_0 = _S1206;
    }
    surface_18.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_18.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S1182 & 536870912U) != 0U)
        {
            surface_18.retroreflection_1 = surface_18.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, input_0.vertex_0.texCoord01_0).x;
        }
    }
    float3 value_5;
    bool _S1208 = DebugSurfaceValue_0(debugView_4, color_21.xyz, normal_94, geometryNormal_14, surface_18.roughness_9, metallic_8, occlusion_2, input_0.materialId_2, input_0.vertex_0.texCoord01_0.xy, value_5);
    if(_S1208)
    {
        return float4(value_5, color_21.w);
    }
    float3 scattered_1 = _S1189;
    if(Layer_0(input_0.materialId_2, 1073741824U))
    {
        unlit_0 = (surface_18.diffuseTransmission_1) > 0.0f;
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        float3 _S1209 = MultiscatterColor_0(input_0.materialId_2, input_0.vertex_0.texCoord01_0);
        if(scatterPass_0)
        {
            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, input_0.vertex_0.position_0);
            if(measured_0 >= 0.0f)
            {
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);
            }
            float3 _S1210 = ScatterLight_0(surface_18, view_56, input_0.vertex_0.position_0, _S1209, unlitEmissive_0);
            return float4(_S1210, float(input_0.materialId_2 + 1U));
        }
        bool _S1211 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);
        if(!_S1211)
        {
            float3 _S1212 = ScatterLight_0(surface_18, view_56, input_0.vertex_0.position_0, _S1209, unlitEmissive_0);
            scattered_1 = _S1212;
        }
        scattered_1 = scattered_1 * ((1.0f - metallic_8) * (1.0f - surface_18.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_18, view_56)));
        unlitEmissive_0 = _S1189;
    }
    else
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
    }
    float _S1213 = 1.0f - metallic_8;
    surface_18.diffuseTransmissionColor_0 = surface_18.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S1213 * (1.0f - transmission_2));
    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_18, view_56));
    if(debugView_4 == 11U)
    {
        return float4(emissive_3, color_21.w);
    }
    bool dispersion_1 = transmissionSpread_0 > 0.0f;
    if(dispersion_1)
    {
        emissive_2 = transmissionIor_0 + float3(- transmissionSpread_0, 0.0f, transmissionSpread_0);
    }
    else
    {
        emissive_2 = (float3)transmissionIor_0;
    }
    float4  traced_6[int(5)];
    uint rayIt_3 = 0U;
    for(;;)
    {
        if(rayIt_3 < 5U)
        {
        }
        else
        {
            break;
        }
        traced_6[rayIt_3] = (float4)0.0f;
        rayIt_3 = rayIt_3 + 1U;
    }
    if(!TracedGlossyHere_0())
    {
        if(TracedReflectionsOn_0())
        {
            unlit_0 = true;
        }
        else
        {
            unlit_0 = TracedRefractionsOn_0();
        }
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        bool _S1214 = FragmentHelper_0();
        unlit_0 = !_S1214;
    }
    else
    {
        unlit_0 = false;
    }
    uint channel_1;
    if(unlit_0)
    {
        float3  directions_1[int(5)];
        rayIt_3 = 0U;
        for(;;)
        {
            if(rayIt_3 < 5U)
            {
            }
            else
            {
                break;
            }
            directions_1[rayIt_3] = _S1189;
            rayIt_3 = rayIt_3 + 1U;
        }
        float  shares_0[int(2)];
        SharpReflections_0(surface_18, view_56, directions_1[0U], shares_0[int(0)], directions_1[1U], shares_0[int(1)]);
        bool  tracing_0[int(5)];
        tracing_0[0U] = (shares_0[int(0)]) > 0.0f;
        tracing_0[1U] = (shares_0[int(1)]) > 0.0f;
        channel_1 = 0U;
        for(;;)
        {
            if(channel_1 < 3U)
            {
            }
            else
            {
                break;
            }
            uint _S1215 = 2U + channel_1;
            if(transmission_2 > 0.0f)
            {
                if(dispersion_1)
                {
                    unlit_0 = true;
                }
                else
                {
                    unlit_0 = channel_1 == 0U;
                }
            }
            else
            {
                unlit_0 = false;
            }
            if(unlit_0)
            {
                bool _S1216 = TransmittedTraced_0(normal_94, view_56, input_0.vertex_0.position_0, surface_18.roughness_9, emissive_2[channel_1], transmissionThickness_0, viewId_8, channel_1, directions_1[_S1215]);
                _S1184 = _S1216;
            }
            else
            {
                _S1184 = false;
            }
            tracing_0[_S1215] = _S1184;
            channel_1 = channel_1 + 1U;
        }
        TracedFragmentRays_0(input_0.vertex_0.position_0, geometryNormal_14, directions_1, tracing_0, TransmissionSolid_0(transmissionThickness_0), gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, traced_6);
        if(transmission_2 > 0.0f)
        {
            GlassLight_0(surface_18.roughness_9, dispersion_1, traced_6);
        }
    }
    if(transmission_2 > 0.0f)
    {
        float3 light_45;
        channel_1 = 0U;
        for(;;)
        {
            if(dispersion_1)
            {
                rayIt_3 = 3U;
            }
            else
            {
                rayIt_3 = 1U;
            }
            if(channel_1 < rayIt_3)
            {
            }
            else
            {
                break;
            }
            float3 channelLight_0 = TransmittedLight_0(normal_94, view_56, input_0.vertex_0.position_0, surface_18.roughness_9, emissive_2[channel_1], transmissionThickness_0, gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, viewId_8, traced_6[2U + channel_1]);
            if(dispersion_1)
            {
                light_45[channel_1] = channelLight_0[channel_1];
            }
            else
            {
                light_45 = channelLight_0;
            }
            channel_1 = channel_1 + 1U;
        }
        surface_18.transmitted_0 = transmission_2 * _S1213 * color_21.xyz * light_45;
    }
    float3 shaded_0 = Shade_0(surface_18, view_56, input_0.vertex_0.position_0, traced_6[0U], traced_6[1U]);
    if(debugView_4 != 0U)
    {
        normal_94 = shaded_0;
    }
    else
    {
        normal_94 = shaded_0 + scattered_1 + emissive_3;
    }
    return float4(normal_94, color_21.w);
}

uint PackR11G11B10_0(float3 color_22)
{
    uint3 bits_5 = f32tof16(clamp(color_22, (float3)0.0f, (float3)65000.0f));
    return ((((bits_5.x) >> int(4)) & 2047U) | ((((bits_5.y) >> int(4)) & 2047U) << int(11))) | ((((bits_5.z) >> int(5)) & 1023U) << int(22));
}

[shader("pixel")][earlydepthstencil]
void FragmentTransparent(VertexOutput_0 input_1, bool isFrontFace_1 : SV_IsFrontFace)
{
    gShadingViewId_0 = gPushConstants_0.viewId_0;
    gFragmentPixel_0 = uint2(input_1.hPos_0.xy);
    gFragmentShadowMask_0 = false;
    gFragmentGiNear_0 = false;
    gFragmentGiSides_0 = false;
    gFragmentEmitters_0 = false;
    float4 color_23 = ShadeFragment_0(input_1, isFrontFace_1, false);
    float _S1217 = color_23.w;
    if(_S1217 <= 0.0f)
    {
        return;
    }
    uint node_3;
    InterlockedAdd(gSetGlobalBuffers_gOitCounter_0[int(0)], 1U, node_3);
    if(node_3 >= (gPushConstants_0.oitNodeCapacity_0))
    {
        return;
    }
    uint next_5;
    InterlockedExchange(gSetGlobalBuffers_gOitHeads_0[uint(input_1.hPos_0.y) * gPushConstants_0.framebufferWidth_0 + uint(input_1.hPos_0.x)], node_3, next_5);
    OitNode_0 result_20;
    float _S1218 = saturate(_S1217);
    result_20.color_2 = PackR11G11B10_0(color_23.xyz * _S1218);
    result_20.alphaDepth_0 = (uint(_S1218 * 255.0f + 0.5f) << int(24)) | ((1065353216U - asuint(saturate(input_1.hPos_0.z))) >> int(6));
    result_20.next_0 = next_5;
    gSetGlobalBuffers_gOitNodes_0[node_3] = result_20;
    return;
}

