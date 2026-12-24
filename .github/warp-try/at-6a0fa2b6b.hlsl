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
    uint ocean_0;
    uint padding0_0;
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
    float4 skySea_0;
};

StructuredBuffer<EnvironmentData_0 > gSetModelInstances_gEnvironment_0 : register(t13, space7);

struct ShadowData_0
{
    float4x4 viewProjection_0;
    float4x4 inverseViewProjection_0;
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
    uint padding0_1;
    uint padding1_0;
    uint padding2_0;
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
    uint padding1_1;
    uint padding2_1;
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
    uint padding0_2;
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

struct OceanData_0
{
    float4 cascadeSizes_0;
    float4 bandLow_0;
    float4 bandHigh_0;
    float4 wind_0;
    float4 windSpectrum_0;
    float4 swell_0;
    float4 swellShape_0;
    float4 surface_0;
    float4 finestSpacings_0;
    float4 water_0;
    float4 waterPure_0;
    float4 waterParticles_0;
    uint timeSteps_0;
    float timeRest_0;
    float timeStep_0;
    float choppiness_0;
    uint parity_0;
    uint history_1;
    float whitecapThreshold_0;
    uint foamFirstStep_0;
    uint foamStepCount_0;
    uint foamReset_0;
    float foamAge_0;
    float whitecapWaveNumber_0;
    float4 foamLives_0;
    float4 bubbleWater_0;
    float4 breakingSpeeds_0;
    float spray_0;
    float sprayCell_0;
    uint sprayRecord_0;
    float seaHeight_0;
    float shorterDivergence_0;
    uint padding0_3;
    uint padding1_2;
    uint padding2_2;
};

StructuredBuffer<OceanData_0 >  gSetModelInstances_gOceanData_0[int(4)] : register(t98, space7);

RaytracingAccelerationStructure  gSetModelInstances_gBvhScene_0[int(4)] : register(t102, space7);

SamplerState  gSetGlobalSamplers_gSamplers_0[int(64)] : register(s0, space4);

struct ViewData_0
{
    float4x4 viewProjection_1;
    float4 eyePosition_0;
    float4x4 inverseViewProjection_1;
    float4 viewport_0;
    float4x4 previousViewProjection_0;
    float4 previousEyePosition_0;
    float4 jitter_0;
    float textureLodBias_0;
    float exposure_1;
    float scotopic_0;
    uint flags_2;
    uint stillFrameCount_0;
    uint padding0_4;
    uint padding1_3;
    uint padding2_3;
};

StructuredBuffer<ViewData_0 >  gSetView_gViewData_0[int(4)] : register(t0, space5);

Texture2D<float4 >  gSetGlobalTextures_gTextures_0[int(1024)] : register(t0, space2);

Texture3D<float4 >  gSetGlobalTextures_gGiVolumes_0[int(5)] : register(t1025, space2);

Texture3D<float4 >  gSetGlobalTextures_gAerialPerspective_0[int(2)] : register(t1031, space2);

Texture3D<float4 > gSetGlobalTextures_gFogVolume_0 : register(t1035, space2);

struct VertexP3fN3fTa4fT014fC4f_0
{
    float3 position_0;
    float padding0_5;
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
    float4 position_10 = mul(view_13.inverseViewProjection_1, float4((pixel_1 + 0.5f - view_13.viewport_0.xy) / view_13.viewport_0.zw * 2.0f - 1.0f, depth_0, 1.0f));
    return position_10.xyz / position_10.w;
}

bool ShadowSurfaceAt_0(int2 pixel_2, ViewData_0 view_14, out ShadowSurface_0 surface_1)
{
    float3 _S200 = (float3)0.0f;
    surface_1.position_9 = _S200;
    surface_1.normal_12 = _S200;
    surface_1.fromBehind_0 = false;
    surface_1.metersPerPixel_1 = 0.0f;
    int3 _S201 = int3(pixel_2, int(0));
    float depth_1 = gSetGlobalTextures_gTextures_0[4U].Load(_S201).x;
    if(depth_1 <= 0.0f)
    {
        return false;
    }
    float4 normal_13 = gSetGlobalTextures_gTextures_0[18U].Load(_S201);
    float2 _S202 = float2(pixel_2);
    float3 _S203 = ShadowPosition_0(view_14, _S202, depth_1);
    surface_1.position_9 = _S203;
    surface_1.normal_12 = normalize(normal_13.xyz * 2.0f - 1.0f);
    surface_1.fromBehind_0 = (normal_13.w) > 0.5f;
    surface_1.metersPerPixel_1 = max(distance(_S203, ShadowPosition_0(view_14, _S202 + float2(1.0f, 0.0f), depth_1)), 9.99999997475242708e-07f);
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
    float4 clip_9 = mul(screen_1.view_12.viewProjection_1, float4(point_3, 1.0f));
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

struct SkyMedium_0
{
    float3 scattering_0;
    float3 extinction_3;
    float3 rayleigh_0;
    float mie_0;
};

float SkyExponentialMean_0(float altitude0_0, float altitude1_0, float scaleHeight_0)
{
    float _S227 = min(altitude0_0, altitude1_0);
    float _S228 = max(altitude0_0, altitude1_0);
    float _S229 = _S228 - _S227;
    float _S230;
    if(_S229 > (9.9999997473787516e-05f * scaleHeight_0))
    {
        _S230 = (exp(- _S227 / scaleHeight_0) - exp(- _S228 / scaleHeight_0)) * scaleHeight_0 / _S229;
    }
    else
    {
        _S230 = exp(-0.5f * (_S227 + _S228) / scaleHeight_0);
    }
    return _S230;
}

float SkyOzoneDensity_0(float altitude_2)
{
    return max(0.0f, 1.0f - abs(altitude_2 - 25.0f) / 15.0f);
}

SkyMedium_0 SkyMediumOf_0(float rayleighDensity_0, float mieDensity_0, float ozoneDensity_0)
{
    SkyMedium_0 medium_0;
    float3 _S231 = float3(0.0058019999414682388f, 0.013558000326156616f, 0.033100001513957977f) * rayleighDensity_0;
    medium_0.rayleigh_0 = _S231;
    float _S232 = 0.0039960001595318317f * mieDensity_0;
    medium_0.mie_0 = _S232;
    medium_0.scattering_0 = _S231 + _S232;
    medium_0.extinction_3 = _S231 + 0.0044399998150765896f * mieDensity_0 + float3(0.00065000000176951289f, 0.0018810000037774444f, 8.4999999671708792e-05f) * ozoneDensity_0;
    return medium_0;
}

SkyMedium_0 SkyMediumAlong_0(float altitude0_1, float altitude1_1, float aerosols_0)
{
    return SkyMediumOf_0(SkyExponentialMean_0(altitude0_1, altitude1_1, 8.0f), SkyExponentialMean_0(altitude0_1, altitude1_1, 1.2000000476837158f) * aerosols_0, SkyOzoneDensity_0(0.5f * (altitude0_1 + altitude1_1)));
}

float FogLayerExtinction_0(float extinction_4, float height_3, float altitude_3)
{
    return extinction_4 * exp(- max(altitude_3, 0.0f) / height_3);
}

float FogExtinction_0(uint _S233, int _S234, float _S235)
{
    return FogLayerExtinction_0(gSetModelInstances_gAerialPerspectiveData_0[_S233][_S234].fog_0.x, gSetModelInstances_gAerialPerspectiveData_0[_S233][_S234].fog_0.y, _S235) + FogLayerExtinction_0(gSetModelInstances_gAerialPerspectiveData_0[_S233][_S234].fog_0.z, gSetModelInstances_gAerialPerspectiveData_0[_S233][_S234].fog_0.w, _S235 - gSetModelInstances_gAerialPerspectiveData_0[_S233][_S234].fogBankPlace_0.w);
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
    float _S236 = clamp(least_0, 9.99999997475242708e-07f, 1.0f);
    float _S237 = - depth_2;
    float total_2 = min(sine_0, _S236) * exp(_S237 / _S236);
    float total_3;
    if(sine_0 > _S236)
    {
        total_3 = total_2 + (sine_0 * exp(_S237 / sine_0) - _S236 * exp(_S237 / _S236) - depth_2 * (FogExponentialIntegral_0(depth_2 / sine_0) - FogExponentialIntegral_0(depth_2 / _S236)));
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
    float _S238 = r_0 * r_0;
    float rho_0 = sqrt(max(_S238 - 4.04496e+07f, 0.0f));
    float least_1 = 6460.0f - r_0;
    return float2(SkySubUv_0(saturate((max(- r_0 * mu_0 + sqrt(max(_S238 * (mu_0 * mu_0 - 1.0f) + 4.17316e+07f, 0.0f)), 0.0f) - least_1) / max(rho_0 + h_0 - least_1, 9.99999997475242708e-07f)), 256.0f), SkySubUv_0(saturate(rho_0 / h_0), 64.0f));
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
    float _S239 = - b_1;
    float _S240 = _S239 - root_0;
    if(_S240 >= 0.0f)
    {
        return _S240;
    }
    float _S241 = _S239 + root_0;
    float _S242;
    if(_S241 >= 0.0f)
    {
        _S242 = _S241;
    }
    else
    {
        _S242 = -1.0f;
    }
    return _S242;
}

float SkySunVisible_0(float3 position_11, float3 sunDirection_0)
{
    float _S243;
    if((SkySphere_0(position_11, sunDirection_0, 6360.0f)) >= 0.0f)
    {
        _S243 = 0.0f;
    }
    else
    {
        _S243 = 1.0f;
    }
    return _S243;
}

float SkyCornetteShanksPhase_0(float cosine_0, float g_0)
{
    float _S244 = g_0 * g_0;
    return 0.11936620622873306f * (1.0f - _S244) / (2.0f + _S244) * (1.0f + cosine_0 * cosine_0) / pow(max(1.0f + _S244 - 2.0f * g_0 * cosine_0, 9.99999997475242708e-07f), 1.5f);
}

float3 EnvironmentMean_0(int _S245)
{
    float3 coefficient_0 = gSetModelInstances_gEnvironment_0[_S245].irradiance_0[int(0)].xyz;
    bool _S246;
    if(!Skipped_0(2048U))
    {
        _S246 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S246 = false;
    }
    float3 coefficient_1;
    if(_S246)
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
    float _S247 = d_0.x;
    float _S248 = d_0.z;
    return float3(c_0 * _S247 + s_0 * _S248, d_0.y, - s_0 * _S247 + c_0 * _S248);
}

float2 EnvironmentCoordinates_0(float3 d_1)
{
    return float2(0.5f + atan2(d_1.z, d_1.x) / 6.2831854820251465f, acos(clamp(d_1.y, -1.0f, 1.0f)) / 3.1415927410125732f);
}

bool SkySeaOn_0(int _S249)
{
    return any((gSetModelInstances_gEnvironment_0[_S249].skySea_0.xyz) > 0.0f);
}

static uint gShadingViewId_0;

float SkySunViewCos_0(float3 direction_10, float3 sunDirection_1)
{
    float2 across_0 = direction_10.xz;
    float2 sunAcross_0 = sunDirection_1.xz;
    float lengths_0 = length(across_0) * length(sunAcross_0);
    float _S250;
    if(lengths_0 > 9.99999997475242708e-07f)
    {
        _S250 = dot(across_0, sunAcross_0) / lengths_0;
    }
    else
    {
        _S250 = 1.0f;
    }
    return _S250;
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
    float2 _S251 = SkyViewUvFrom_0(direction_11.y, SkySunViewCos_0(direction_11, sunDirection_2), r_3);
    float2 uv_1 = _S251;
    uv_1[int(1)] = (float(slab_0) + _S251.y) / float(slabCount_0);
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

float3 SkyGlowSeen_0(int _S252, float3 _S253)
{
    uint frameIndex_2 = gPushConstants_0.frameIndex_0;
    bool _S254;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {
        _S254 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S254 = false;
    }
    float3 color_5;
    if(_S254)
    {
        color_5 = SkyViewRadianceFrom_0(gSetGlobalTextures_gTextures_0[84U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S252].samplerId_1], _S253, gSetModelInstances_gEnvironment_0[_S252].skySun_0.xyz, 6360.0f + AerialPerspectiveAltitude_0(frameIndex_2, int(0), gSetView_gViewData_0[frameIndex_2][gShadingViewId_0].eyePosition_0.y), gShadingViewId_0, 4U);
    }
    else
    {
        color_5 = SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[50U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S252].samplerId_1], _S253, gSetModelInstances_gEnvironment_0[_S252].skySun_0.xyz);
    }
    float3 color_6 = color_5 + gSetModelInstances_gEnvironment_0[_S252].skyNight_0.z;
    if((gSetModelInstances_gEnvironment_0[_S252].skyMoonRadiance_0.w) > 0.0f)
    {
        color_5 = color_6 + SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[86U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S252].samplerId_1], _S253, gSetModelInstances_gEnvironment_0[_S252].skyMoon_0.xyz);
    }
    else
    {
        color_5 = color_6;
    }
    return color_5;
}

float3 SkySunIrradiance_0(int _S255)
{
    return gSetModelInstances_gEnvironment_0[_S255].skySunRadiance_0.xyz * (6.2831854820251465f * (1.0f - gSetModelInstances_gEnvironment_0[_S255].skySun_0.w));
}

float SkySeaReflectance_0(float cosView_0, float slopeVariance_0)
{
    float sigma_0 = sqrt(max(slopeVariance_0, 0.0f));
    return 0.019999999552965164f + 0.98000001907348633f * pow(1.0f - saturate(cosView_0), 5.0f * exp(-2.690000057220459f * sigma_0)) / (1.0f + 22.700000762939453f * sigma_0 * sqrt(sigma_0));
}

float3 SkySeaRadiance_0(float4 sea_0, float3 mirrored_0, float cosView_1, float3 sunIrradiance_0, float sunHeight_0)
{
    float reflectance_1 = SkySeaReflectance_0(cosView_1, sea_0.w);
    return reflectance_1 * mirrored_0 + (1.0f - reflectance_1) * sea_0.xyz / 3.1415927410125732f * sunIrradiance_0 * saturate(sunHeight_0);
}

float3 SkyGlow_0(int _S256, float3 _S257)
{
    bool _S258;
    if(!SkySeaOn_0(_S256))
    {
        _S258 = true;
    }
    else
    {
        _S258 = (_S257.y) >= 0.0f;
    }
    if(_S258)
    {
        return SkyGlowSeen_0(_S256, _S257);
    }
    float _S259 = _S257.y;
    float _S260 = - _S259;
    uint frameIndex_3 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {
        _S258 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S258 = false;
    }
    float cosView_2;
    if(_S258)
    {
        float _S261 = AerialPerspectiveAltitude_0(frameIndex_3, int(0), gSetView_gViewData_0[frameIndex_3][gShadingViewId_0].eyePosition_0.y);
        float r_4 = 6360.0f + _S261;
        float under_1 = r_4 * _S259 * r_4 * _S259 - _S261 * (12720.0f + _S261);
        if(!(under_1 > 0.0f))
        {
            return SkyGlowSeen_0(_S256, _S257);
        }
        cosView_2 = min(sqrt(under_1) / 6360.0f, 1.0f);
    }
    else
    {
        cosView_2 = _S260;
    }
    float2 _S262 = _S257.xz;
    float across_1 = length(_S262);
    float2 level_5;
    if(across_1 > 9.99999997475242708e-07f)
    {
        level_5 = _S262 / across_1;
    }
    else
    {
        level_5 = float2(1.0f, 0.0f);
    }
    float _S263 = sqrt(1.0f - cosView_2 * cosView_2);
    return SkySeaRadiance_0(gSetModelInstances_gEnvironment_0[_S256].skySea_0, SkyGlowSeen_0(_S256, float3(level_5.x * _S263, cosView_2, level_5.y * _S263)), cosView_2, SkySunIrradiance_0(_S256), gSetModelInstances_gEnvironment_0[_S256].skySun_0.y);
}

float3 SkySunDisk_0(int _S264, float3 _S265)
{
    float radius_1 = acos(gSetModelInstances_gEnvironment_0[_S264].skySun_0.w);
    return gSetModelInstances_gEnvironment_0[_S264].skySunRadiance_0.xyz * (1.0f - smoothstep(radius_1 * 0.89999997615814209f, radius_1 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S265 - gSetModelInstances_gEnvironment_0[_S264].skySun_0.xyz), 1.0f))));
}

float3 SkyMoonDisk_0(int _S266, float3 _S267)
{
    float3 moon_0 = gSetModelInstances_gEnvironment_0[_S266].skyMoon_0.xyz;
    float radius_2 = acos(clamp(gSetModelInstances_gEnvironment_0[_S266].skyMoon_0.w, -1.0f, 1.0f));
    bool _S268;
    if(radius_2 <= 0.0f)
    {
        _S268 = true;
    }
    else
    {
        _S268 = (gSetModelInstances_gEnvironment_0[_S266].skyMoonRadiance_0.w) <= 0.0f;
    }
    if(_S268)
    {
        return (float3)0.0f;
    }
    float disk_0 = 1.0f - smoothstep(radius_2 * 0.89999997615814209f, radius_2 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S267 - moon_0), 1.0f)));
    if(disk_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 across_2 = (_S267 - moon_0 * dot(_S267, moon_0)) / max(sin(radius_2), 9.99999997475242708e-07f);
    return gSetModelInstances_gEnvironment_0[_S266].skyMoonRadiance_0.xyz * saturate(dot(normalize(across_2 - moon_0 * sqrt(saturate(1.0f - dot(across_2, across_2)))), gSetModelInstances_gEnvironment_0[_S266].skySun_0.xyz)) * disk_0;
}

float2 GiOctahedral_0(float3 n_1)
{
    float3 _S269 = n_1 / (abs(n_1.x) + abs(n_1.y) + abs(n_1.z));
    float2 _S270 = _S269.xy;
    float2 o_1;
    if((_S269.z) < 0.0f)
    {
        o_1 = (1.0f - abs(_S269.yx)) * select(_S270 >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    else
    {
        o_1 = _S270;
    }
    return o_1;
}

float3 ViewRay_0(uint _S271, uint _S272, float2 _S273)
{
    float4 nearPoint_0 = mul(gSetView_gViewData_0[_S271][_S272].inverseViewProjection_1, float4(_S273, 1.0f, 1.0f));
    float4 farPoint_0 = mul(gSetView_gViewData_0[_S271][_S272].inverseViewProjection_1, float4(_S273, 0.0f, 1.0f));
    return normalize(farPoint_0.xyz * nearPoint_0.w - nearPoint_0.xyz * farPoint_0.w);
}

uint SkyStarHash_0(uint2 cell_0)
{
    uint hash_0 = (cell_0.x * 2376512323U) ^ (cell_0.y * 3625334849U);
    uint hash_1 = (hash_0 ^ (hash_0 >> int(13))) * 2146121005U;
    return hash_1 ^ (hash_1 >> int(15));
}

float3 SkyStars_0(int _S274, float3 _S275)
{
    bool _S276;
    if((gSetModelInstances_gEnvironment_0[_S274].skySun_0.y) > 0.0f)
    {
        _S276 = true;
    }
    else
    {
        _S276 = (gSetModelInstances_gEnvironment_0[_S274].skySunRadiance_0.w) <= 0.0f;
    }
    if(_S276)
    {
        return (float3)0.0f;
    }
    float latitude_0 = gSetModelInstances_gEnvironment_0[_S274].skyNight_0.y;
    float _S277 = _S275.y;
    float _S278 = - _S275.z;
    float _S279 = sin(latitude_0);
    float _S280 = cos(latitude_0);
    float sinDeclination_0 = _S277 * _S279 + _S278 * _S280;
    float ascension_0 = gSetModelInstances_gEnvironment_0[_S274].skyNight_0.x - atan2(- _S275.x, _S277 * _S280 - _S278 * _S279);
    float cosDeclination_0 = sqrt(saturate(1.0f - sinDeclination_0 * sinDeclination_0));
    float3 equatorial_0 = float3(cosDeclination_0 * cos(ascension_0), cosDeclination_0 * sin(ascension_0), sinDeclination_0);
    int2 _S281 = int2(floor((GiOctahedral_0(equatorial_0) * 0.5f + 0.5f) * 1024.0f));
    uint _S282 = min(gShadingViewId_0, 3U);
    float _S283 = 0.69999998807907104f * max(length(ViewRay_0(gPushConstants_0.frameIndex_0, _S282, float2(0.0f, 2.0f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S282].viewport_0.w, 1.0f))) - ViewRay_0(gPushConstants_0.frameIndex_0, _S282, float2(0.0f, 0.0f))), 9.9999997473787516e-06f);
    float3 _S284 = (float3)0.0f;
    int y_0 = int(-1);
    float3 light_6 = _S284;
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
            int2 other_2 = _S281 + int2(x_1, y_0);
            int _S285 = other_2.x;
            int2 other_3;
            if(_S285 < int(0))
            {
                other_3 = int2(int(0), int(1023) - other_2.y);
            }
            else
            {
                if(_S285 >= int(1024))
                {
                    other_3 = int2(int(1023), int(1023) - other_2.y);
                }
                else
                {
                    other_3 = other_2;
                }
            }
            int _S286 = other_3.y;
            int2 other_4;
            if(_S286 < int(0))
            {
                other_4 = int2(int(1023) - other_3.x, int(0));
            }
            else
            {
                if(_S286 >= int(1024))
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
            light_7 = light_7 + 5.07812472627655609e-11f * pow(10.0f, -0.40000000596046448f * max(6.5f + 2.0f * log10((float(SkyStarHash_0(uint2(hash_2, 2654435769U))) + 0.5f) / 4.294967296e+09f), -1.5f)) / (6.2831854820251465f * _S283 * _S283) * exp(-0.5f * angle_2 * angle_2 / (_S283 * _S283));
            x_1 = x_1 + int(1);
        }
        y_0 = y_0 + int(1);
        light_6 = light_7;
    }
    return light_6;
}

float3 SkyRadiance_0(int _S287, float3 _S288)
{
    float3 color_7 = SkyGlow_0(_S287, _S288) + SkySunDisk_0(_S287, _S288);
    float3 color_8;
    if((gSetModelInstances_gEnvironment_0[_S287].skyMoonRadiance_0.w) > 0.0f)
    {
        color_8 = color_7 + SkyMoonDisk_0(_S287, _S288);
    }
    else
    {
        color_8 = color_7;
    }
    return color_8 + SkyStars_0(_S287, _S288);
}

float3 EnvironmentRadianceClear_0(int _S289, float3 _S290, float _S291)
{
    float lod_0 = _S291 * (gSetModelInstances_gEnvironment_0[_S289].levelCount_0 - 1.0f);
    float3 d_2 = EnvironmentDirection_0(_S290);
    float3 sampled_0 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S289].textureId_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S289].samplerId_1], EnvironmentCoordinates_0(d_2), lod_0).xyz;
    bool _S292;
    if((gSetModelInstances_gEnvironment_0[_S289].skySunRadiance_0.w) > 0.0f)
    {
        _S292 = lod_0 < 1.0f;
    }
    else
    {
        _S292 = false;
    }
    float3 sampled_1;
    if(_S292)
    {
        sampled_1 = lerp(SkyRadiance_0(_S289, d_2), sampled_0, (float3)lod_0);
    }
    else
    {
        sampled_1 = sampled_0;
    }
    return sampled_1 * gPushConstants_0.environmentIntensity_0;
}

float2 CloudEnvironmentUv_0(float3 d_3)
{
    float3 _S293 = d_3;
    _S293[int(1)] = max(d_3.y, 0.0f);
    float2 p_0 = _S293.xz / max(abs(_S293.x) + _S293.y + abs(_S293.z), 9.99999997475242708e-07f);
    float _S294 = p_0.x;
    float _S295 = p_0.y;
    return float2(_S294 + _S295, _S294 - _S295) * 0.5f + 0.5f;
}

float4 CloudEnvironmentAt_0(float3 direction_13, float roughness_6)
{
    uint width_0;
    uint height_4;
    uint levelCount_1;
    gSetGlobalTextures_gTextures_0[122U].GetDimensions(0U, width_0, height_4, levelCount_1);
    float level_6 = clamp(log2(max(2.5999999046325684f * roughness_6 * roughness_6 / 0.0048828125f, 1.0f)), 0.0f, float(levelCount_1 - 1U));
    bool _S296;
    if(SkySeaOn_0(int(0)))
    {
        _S296 = (direction_13.y) < 0.0f;
    }
    else
    {
        _S296 = false;
    }
    if(_S296)
    {
        float _S297 = - direction_13.y;
        float4 mirrored_1 = gSetGlobalTextures_gTextures_0[122U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(float3(direction_13.x, _S297, direction_13.z)), level_6);
        return float4(mirrored_1.xyz * SkySeaReflectance_0(_S297, gSetModelInstances_gEnvironment_0[int(0)].skySea_0.w), mirrored_1.w);
    }
    return lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), gSetGlobalTextures_gTextures_0[122U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_13), level_6), (float4)saturate(1.0f + direction_13.y / max(roughness_6, 0.05000000074505806f)));
}

float3 EnvironmentRadiance_0(int _S298, float3 _S299, float _S300, float _S301)
{
    float3 _S302 = EnvironmentRadianceClear_0(_S298, _S299, _S300);
    if(Skipped_0(2048U))
    {
        return _S302;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S302;
    }
    float4 clouds_1 = CloudEnvironmentAt_0(_S299, _S301);
    return _S302 * clouds_1.w + clouds_1.xyz;
}

float3 FogAround_0(int _S303, float3 _S304, float _S305, out float3 _S306)
{
    float3 _S307 = EnvironmentMean_0(_S303);
    float3 _S308 = EnvironmentRadiance_0(_S303, _S304, 0.20000000298023224f, 0.60000002384185791f);
    float3 _S309 = EnvironmentRadianceClear_0(_S303, float3(0.0f, -1.0f, 0.0f), 0.20000000298023224f);
    float slope_0 = _S304.y / 0.080000005662441254f;
    float _S310 = 1.0f - _S305;
    _S306 = _S305 * min((0.5f - 0.5f * slope_0 / sqrt(1.0f + slope_0 * slope_0)) * _S309, _S308) + _S310 * min(0.5f * _S309, _S307);
    return _S305 * _S308 + _S310 * _S307;
}

float3 FogAroundShaded_0(int _S311, float3 _S312, float _S313, float _S314)
{
    float3 ground_0;
    float3 _S315 = FogAround_0(_S311, _S312, _S313, ground_0);
    return _S315 - (1.0f - _S314) * ground_0;
}

void FogToSky_0(uint _S316, int _S317, float3 _S318, float _S319, float _S320, float _S321, out float3 _S322, out float3 _S323)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S324 = gSetModelInstances_gAerialPerspectiveData_0[_S316];
    float3 _S325 = (float3)0.0f;
    _S322 = _S325;
    _S323 = (float3)1.0f;
    bool _S326;
    if((_S324[_S317].enabled_2) == 0U)
    {
        _S326 = true;
    }
    else
    {
        _S326 = (_S324[_S317].fog_0.x) <= 0.0f;
    }
    if(_S326)
    {
        return;
    }
    float _S327 = AerialPerspectiveAltitude_0(_S316, _S317, _S319);
    float _S328 = min(2.0f * _S320 * _S320, 1.0f);
    float through_0;
    float depth_3;
    float3 airDepth_0;
    if(_S328 < 0.0010000000474974513f)
    {
        float _S329 = _S318.y;
        float fall_1 = - _S329;
        float _S330 = 6360.0f + _S327;
        float dip_0 = sqrt(_S327 * (12720.0f + _S327)) / _S330;
        if(fall_1 <= 0.0f)
        {
            through_0 = FogDepthToSky_0(_S316, _S317, _S327, _S329);
            depth_3 = _S327;
        }
        else
        {
            if(fall_1 <= dip_0)
            {
                float _S331 = max(_S327 - _S330 * fall_1 * fall_1 / (1.0f + sqrt(1.0f - fall_1 * fall_1)), 0.0f);
                through_0 = 2.0f * FogDepthToSky_0(_S316, _S317, _S331, 0.0f) - FogDepthToSky_0(_S316, _S317, _S327, fall_1);
                depth_3 = _S331;
            }
            else
            {
                through_0 = FogDepthToGround_0(_S316, _S317, _S327, fall_1);
                depth_3 = _S327;
            }
        }
        float _S332 = exp(- through_0);
        if(fall_1 <= dip_0)
        {
            _S326 = (_S324[_S317].skyAir_0) != 0U;
        }
        else
        {
            _S326 = false;
        }
        if(_S326)
        {
            _S326 = through_0 > 9.99999997475242708e-07f;
        }
        else
        {
            _S326 = false;
        }
        if(_S326)
        {
            airDepth_0 = SkyMediumAlong_0(depth_3, depth_3, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x).extinction_3 * (through_0 / max(FogExtinction_0(_S316, _S317, depth_3), 9.999999960041972e-13f));
        }
        else
        {
            airDepth_0 = _S325;
        }
        float _S333 = through_0;
        through_0 = _S332;
        depth_3 = _S333;
    }
    else
    {
        float _S334 = FogDepthToSky_0(_S316, _S317, _S327, 1.0f);
        float _S335 = FogDepthToGround_0(_S316, _S317, _S327, 1.0f);
        float upLeast_0 = _S334 / max(FogDepthToSky_0(_S316, _S317, _S327, 0.0f), 9.999999960041972e-13f);
        float downLeast_0 = _S335 / max(FogDepthToGround_0(_S316, _S317, _S327, 0.0f), 9.999999960041972e-13f);
        float _S336 = _S318.y;
        float _S337 = max(_S336 - _S328, -1.0f);
        float _S338 = min(_S336 + _S328, 1.0f);
        through_0 = saturate((FogThroughIntegral_0(_S334, upLeast_0, max(_S338, 0.0f)) - FogThroughIntegral_0(_S334, upLeast_0, max(_S337, 0.0f)) + FogThroughIntegral_0(_S335, downLeast_0, max(- _S337, 0.0f)) - FogThroughIntegral_0(_S335, downLeast_0, max(- _S338, 0.0f))) / max(_S338 - _S337, 9.99999997475242708e-07f));
        airDepth_0 = _S325;
        depth_3 = 0.0f;
    }
    float4 _S339 = _S324[_S317].sun_0;
    float3 sun_1 = _S324[_S317].sun_0.xyz;
    float r_5 = 6360.0f + _S327;
    float3 _S340;
    if((_S324[_S317].skyLighting_0) != 0U)
    {
        _S340 = SkyTransmittance_0(gSetGlobalTextures_gTextures_0[82U], gSetGlobalSamplers_gSamplers_0[3U], r_5, sun_1.y) * SkySunVisible_0(float3(0.0f, r_5, 0.0f), sun_1);
    }
    else
    {
        _S340 = _S324[_S317].airColor_0.xyz;
    }
    float3 _S341 = _S324[_S317].fogScattering_0.xyz * (_S340 * exp(- FogDepthToSky_0(_S316, _S317, _S327, sun_1.y)) * (SkyCornetteShanksPhase_0(dot(_S318, sun_1), _S324[_S317].fogScattering_0.w) * _S339.w * _S321) + FogAroundShaded_0(int(0), _S318, _S324[_S317].fogForwardShare_0, _S321));
    _S322 = _S341 * (1.0f - through_0);
    _S323 = (float3)through_0;
    if(any(airDepth_0 > 0.0f))
    {
        float3 both_0 = airDepth_0 + depth_3;
        float3 _S342 = exp(- both_0);
        float3 hidden_0 = 1.0f - _S342;
        _S322 = _S341 * (depth_3 / both_0) * hidden_0 + SkyGlow_0(int(0), EnvironmentDirection_0(_S318)) * gPushConstants_0.environmentIntensity_0 * (airDepth_0 / both_0 * hidden_0 + _S342 - through_0);
    }
    return;
}

float3 EnvironmentRadiance_1(int _S343, float3 _S344, float _S345)
{
    return EnvironmentRadiance_0(_S343, _S344, _S345, _S345);
}

float3 BackdropRadiance_0(int _S346, float3 _S347, out float3 _S348)
{
    _S348 = (float3)0.0f;
    if(!((gSetModelInstances_gEnvironment_0[_S346].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadianceClear_0(_S346, _S347, 0.0f);
    }
    float3 d_4 = EnvironmentDirection_0(_S347);
    _S348 = SkySunDisk_0(_S346, d_4);
    if((gSetModelInstances_gEnvironment_0[_S346].skyMoonRadiance_0.w) > 0.0f)
    {
        _S348 = _S348 + SkyMoonDisk_0(_S346, d_4);
    }
    _S348 = _S348 * gPushConstants_0.environmentIntensity_0;
    return (SkyGlow_0(_S346, d_4) + SkyStars_0(_S346, d_4)) * gPushConstants_0.environmentIntensity_0;
}

float3 EnvironmentRadianceWithoutLights_0(int _S349, float3 _S350)
{
    if(!((gSetModelInstances_gEnvironment_0[_S349].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadiance_1(_S349, _S350, 1.0f / max(gSetModelInstances_gEnvironment_0[_S349].levelCount_0 - 1.0f, 1.0f));
    }
    float3 disks_0;
    float3 _S351 = BackdropRadiance_0(_S349, _S350, disks_0);
    if(Skipped_0(2048U))
    {
        return _S351;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S351;
    }
    float4 clouds_2 = CloudEnvironmentAt_0(_S350, 0.0f);
    return _S351 * clouds_2.w + clouds_2.xyz;
}

float3 EnvironmentRadianceSeenFrom_0(int _S352, float3 _S353, float _S354)
{
    float3 fogLight_0;
    float3 fogTransmittance_0;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), _S353, _S354, 0.0f, 1.0f, fogLight_0, fogTransmittance_0);
    return EnvironmentRadianceWithoutLights_0(_S352, _S353) * fogTransmittance_0 + fogLight_0;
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
    float4 r_6;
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
    bool _S355;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0) != 0U)
    {
        _S355 = (clip_10.level_1 + 1U) < lookupLevel_1;
    }
    else
    {
        _S355 = false;
    }
    if(_S355)
    {
        return 0.0f;
    }
    float3 _S356 = clip_10.volumeOrigin_1.xyz;
    float _S357 = clip_10.volumeOrigin_1.w;
    float3 coordinate_2 = (position_12 - _S356) / _S357;
    float3 _S358 = float3(clip_10.volumeSize_1.xyz);
    float _S359 = coordinate_2.x;
    float _S360 = coordinate_2.y;
    float _S361 = coordinate_2.z;
    float _S362 = min(min(_S359, _S360), min(_S361, min(min(_S358.x - _S359, _S358.y - _S360), _S358.z - _S361)));
    if((clip_10.clip_1 + 1U) >= (clip_10.clipCount_1))
    {
        return saturate(_S362 / clip_10.probeSpacing_0);
    }
    GiClipView_0 last_5 = GiClipViewAt_0(clip_10.clipCount_1 - 1U);
    float3 lastLow_0 = (last_5.volumeOrigin_1.xyz - _S356) / _S357;
    vector<bool,3> _S363 = lastLow_0 > -0.5f;
    vector<bool,3> _S364 = (lastLow_0 + float3(last_5.volumeSize_1.xyz) * (last_5.volumeOrigin_1.w / _S357)) < (_S358 + clip_10.probeSpacing_0 - 0.5f);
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
        if(_S363[axisIt_0])
        {
            clampedEdge_1 = min(clampedEdge_0, coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_1 = clampedEdge_0;
        }
        if(_S364[axisIt_0])
        {
            clampedEdge_0 = min(clampedEdge_1, _S358[axisIt_0] - coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_0 = clampedEdge_1;
        }
        axisIt_0 = axisIt_0 + 1U;
    }
    float width_1 = clip_10.fadeExtent_1.w;
    float3 beyond_0 = abs(position_12 - clip_10.fadeCenter_1.xyz) - (clip_10.fadeExtent_1.xyz - (clip_10.probeSpacing_0 * _S357 + width_1));
    float fade_0 = 1.0f - smoothstep(0.0f, width_1, max(beyond_0.x, max(beyond_0.y, beyond_0.z)));
    if(_S362 <= (clip_10.probeSpacing_0))
    {
        return 0.0f;
    }
    return min(fade_0, saturate((clampedEdge_0 - clip_10.probeSpacing_0) * _S357 / width_1));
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
            uint _S365 = slotIt_0;
            bool _S366;
            if(((seen_1.masks_0[slotIt_0]) & 536870912U) != 0U)
            {
                _S366 = (((seen_1.masks_0[_S365]) >> 27U) & 3U) == ((clip_11.level_1) & 3U);
            }
            else
            {
                _S366 = false;
            }
            has_0 = _S366;
        }
        slotIt_0 = slotIt_0 + 1U;
    }
    return has_0;
}

GiSample_0 GiSampleClipAt_0(GiClipView_0 gi_10, float3 coordinate_3)
{
    float3 _S367 = coordinate_3;
    float3 _S368 = float3(gi_10.volumeSize_1.xyz);
    _S367[int(0)] = clamp(coordinate_3.x, 0.5f, _S368.x - 0.5f) + float(gi_10.volumeImageX_1);
    _S367[int(2)] = clamp(_S367.z, 0.5f, _S368.z - 0.5f) + float(gi_10.volumeImage_1.w);
    float3 uvw_0 = _S367 / float3(gi_10.volumeImage_1.xyz);
    GiSample_0 result_0;
    float4 _S369 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f);
    result_0.last_4 = _S369;
    float weight_1 = _S369.w;
    bool _S370 = weight_1 > 1.00000001168609742e-07f;
    result_0.valid_1 = _S370;
    float scale_0;
    if(_S370)
    {
        scale_0 = 1.0f / weight_1;
    }
    else
    {
        scale_0 = 0.0f;
    }
    result_0.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_0;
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
    float _S371 = clip_12.volumeOrigin_1.w;
    return clamp((position_13 + normal_14 * (0.5f * _S371) - clip_12.volumeOrigin_1.xyz) / _S371, (float3)0.5f, float3(clip_12.volumeSize_1.xyz) - 0.5f) - 0.5f;
}

int3 GiSidesStep_0(uint step_1)
{
    if(step_1 == 0U)
    {
        return int3(int(0), int(0), int(0));
    }
    uint _S372 = step_1 - 1U;
    uint axis_1 = _S372 >> int(1);
    int3 _S373 = int3(int(axis_1 == 0U), int(axis_1 == 1U), int(axis_1 == 2U));
    int _S374;
    if((_S372 & 1U) == 0U)
    {
        _S374 = int(1);
    }
    else
    {
        _S374 = int(-1);
    }
    return _S373 * _S374;
}

uint GiSidesHidden_0(GiClipView_0 clip_13, float3 coordinate_4, float3 position_14, float3 normal_15, GiSeen_0 seen_2, out int3 step_2)
{
    bool _S375;
    int3 _S376 = int3(int(0), int(0), int(0));
    step_2 = _S376;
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
        uint _S377 = slotIt_1;
        if(((seen_2.masks_0[slotIt_1]) & 536870912U) != 0U)
        {
            _S375 = (((seen_2.masks_0[_S377]) >> 27U) & 3U) == ((clip_13.level_1) & 3U);
        }
        else
        {
            _S375 = false;
        }
        if(_S375)
        {
            mask_2 = seen_2.masks_0[_S377];
        }
        slotIt_1 = slotIt_1 + 1U;
    }
    if(mask_2 == 0U)
    {
        _S375 = true;
    }
    else
    {
        _S375 = (mask_2 & 16384U) != 0U;
    }
    if(_S375)
    {
        return 0U;
    }
    float3 tap_0 = GiSidesTap_0(clip_13, position_14, normal_15);
    int3 first_3 = int3(floor(tap_0));
    int3 first_4 = first_3 + select((first_3 & int(1)) != int3(int((mask_2 >> 8U) & 1U), int((mask_2 >> 9U) & 1U), int((mask_2 >> 10U) & 1U)), select((tap_0 - float3(first_3)) < 0.5f, int3(int(-1), int(-1), int(-1)), int3(int(1), int(1), int(1))), _S376);
    int3 _S378 = GiSidesStep_0((mask_2 >> 11U) & 7U);
    step_2 = _S378;
    int3 first_5 = first_4 + _S378;
    float3 lookup_0 = clamp(coordinate_4 + float3(_S378), (float3)0.5f, float3(clip_13.volumeSize_1.xyz) - 0.5f) - 0.5f;
    int3 _S379 = int3(floor(lookup_0));
    float3 _S380 = lookup_0 - float3(_S379);
    uint cornerIt_1 = 0U;
    uint hidden_1 = 0U;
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
        int3 offset_1 = _S379 + corner_1 - first_5;
        if(any(offset_1 < int(0)))
        {
            _S375 = true;
        }
        else
        {
            _S375 = any(offset_1 > int(1));
        }
        uint hidden_2;
        if(_S375)
        {
            float3 share_3 = lerp(1.0f - _S380, _S380, float3(corner_1));
            if((share_3.x * share_3.y * share_3.z) < 0.03125f)
            {
                hidden_2 = hidden_1 | (1U << cornerIt_1);
            }
            else
            {
                hidden_2 = hidden_1;
            }
            cornerIt_1 = cornerIt_1 + 1U;
            hidden_1 = hidden_2;
            continue;
        }
        if((mask_2 & (1U << uint(offset_1.x + offset_1.y * int(2) + offset_1.z * int(4)))) == 0U)
        {
            hidden_2 = hidden_1 | (1U << cornerIt_1);
        }
        else
        {
            hidden_2 = hidden_1;
        }
        cornerIt_1 = cornerIt_1 + 1U;
        hidden_1 = hidden_2;
    }
    return hidden_1;
}

float3 GiFacingAxis_0(uint facing_3)
{
    float3 axis_2 = (float3)0.0f;
    uint _S381 = facing_3 >> int(1);
    float _S382;
    if((facing_3 & 1U) != 0U)
    {
        _S382 = -1.0f;
    }
    else
    {
        _S382 = 1.0f;
    }
    axis_2[_S381] = _S382;
    return axis_2;
}

bool GiVoxelBetweenSides_0(GiVoxel_0 voxel_12)
{
    return ((((voxel_12.emissionB_0) >> 19U) & ((voxel_12.emissionB_0) >> 25U)) & 63U) != 0U;
}

bool GiVoxelSided_0(GiVoxel_0 voxel_13, bool sheets_0)
{
    bool _S383;
    if(((voxel_13.normal_0) & 2147483648U) != 0U)
    {
        if(GiVoxelBetweenSides_0(voxel_13))
        {
            _S383 = true;
        }
        else
        {
            if(sheets_0)
            {
                _S383 = ((voxel_13.emissionB_0) & 262144U) != 0U;
            }
            else
            {
                _S383 = false;
            }
        }
    }
    else
    {
        _S383 = false;
    }
    return _S383;
}

uint GiFarSides_0(GiClipView_0 gi_11, float3 coordinate_5, float3 normal_16, float3 surface_2)
{
    bool _S384;
    uint3 size_4 = gi_11.volumeSize_1.xyz;
    float3 tap_1 = clamp(coordinate_5, (float3)0.5f, float3(size_4) - 0.5f) - 0.5f;
    int3 _S385 = int3(floor(tap_1));
    float3 _S386 = tap_1 - float3(_S385);
    bool _S387 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheThin_0) > 1U;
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
        float3 share_4 = lerp(1.0f - _S386, _S386, float3(corner_2));
        int3 at_3 = _S385 + corner_2;
        bool _S388;
        if((share_4.x * share_4.y * share_4.z) <= 0.0f)
        {
            _S388 = true;
        }
        else
        {
            _S388 = !GiInside_0(at_3, size_4);
        }
        if(_S388)
        {
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        GiVoxel_0 voxel_14 = gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)];
        float3 _S389 = float3(at_3) + 0.5f;
        float3 offset_2 = coordinate_5 - _S389;
        uint _S390 = ((gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)].emissionB_0) >> 19U) & 63U;
        bool behind_2 = false;
        uint facingIt_0 = 0U;
        for(;;)
        {
            bool _S391;
            if(facingIt_0 < 6U)
            {
                _S391 = _S390 != 0U;
            }
            else
            {
                _S391 = false;
            }
            if(_S391)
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
                if((_S390 & (1U << facingIt_0)) != 0U)
                {
                    _S384 = (dot(offset_2, GiFacingAxis_0(facingIt_0))) < -0.5f;
                }
                else
                {
                    _S384 = false;
                }
                behind_2 = _S384;
            }
            facingIt_0 = facingIt_0 + 1U;
        }
        if(behind_2)
        {
            if(((voxel_14.normal_0) & 2147483648U) != 0U)
            {
                _S384 = (dot(GiVoxelNormal_0(voxel_14.normal_0), normal_16)) >= 0.5f;
            }
            else
            {
                _S384 = false;
            }
            _S384 = !_S384;
        }
        else
        {
            _S384 = false;
        }
        uint far_1;
        if(_S384)
        {
            far_1 = far_0 | (1U << cornerIt_2);
        }
        else
        {
            far_1 = far_0;
        }
        if(!GiVoxelSided_0(voxel_14, _S387))
        {
            far_0 = far_1;
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        float3 voxelNormal_0 = GiVoxelNormal_0(voxel_14.normal_0);
        bool _S392;
        if((dot(offset_2, voxelNormal_0) - GiVoxelPlane_0(voxel_14.normal_0)) < -0.03125f)
        {
            _S392 = true;
        }
        else
        {
            if((dot(voxelNormal_0, normal_16)) < -0.5f)
            {
                _S392 = (dot(_S389 - surface_2, normal_16)) < 0.0f;
            }
            else
            {
                _S392 = false;
            }
        }
        uint far_2;
        if(_S392)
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
    int3 _S393 = int3(floor(tap_2));
    float3 _S394 = tap_2 - float3(_S393);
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
        float3 share_5 = lerp(1.0f - _S394, _S394, float3(corner_3));
        int3 at_4 = _S393 + corner_3;
        float weight_2 = share_5.x * share_5.y * share_5.z;
        bool _S395;
        if((without_0 & (1U << cornerIt_3)) != 0U)
        {
            _S395 = true;
        }
        else
        {
            _S395 = weight_2 <= 0.0f;
        }
        bool _S396;
        if(_S395)
        {
            _S396 = true;
        }
        else
        {
            _S396 = !GiInside_0(at_4, size_5);
        }
        if(_S396)
        {
            cornerIt_3 = cornerIt_3 + 1U;
            continue;
        }
        float kept_6 = kept_5 + weight_2;
        int4 _S397 = int4(at_4.x + int(gi_12.volumeImageX_1), at_4.y, at_4.z + int(gi_12.volumeImage_1.w), int(0));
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
            sum_0[volumeIt_0] = sum_0[volumeIt_0] + weight_2 * gSetGlobalTextures_gGiVolumes_0[volumeIt_0].Load(_S397);
            volumeIt_0 = volumeIt_0 + 1U;
        }
        kept_5 = kept_6;
        cornerIt_3 = cornerIt_3 + 1U;
    }
    float weight_3 = sum_0[int(4)].w;
    GiSample_0 result_1;
    bool _S398 = weight_3 > 1.00000001168609742e-07f;
    result_1.valid_1 = _S398;
    float scale_1;
    if(_S398)
    {
        scale_1 = 1.0f / weight_3;
    }
    else
    {
        scale_1 = 0.0f;
    }
    result_1.r_6 = sum_0[int(0)] * scale_1;
    result_1.g_1 = sum_0[int(1)] * scale_1;
    result_1.b_2 = sum_0[int(2)] * scale_1;
    result_1.z_0 = sum_0[int(3)] * scale_1;
    float3 _S399 = sum_0[int(4)].xyz * scale_1;
    if(result_1.valid_1)
    {
        kept_5 = weight_3 / kept_5;
    }
    else
    {
        kept_5 = 0.0f;
    }
    result_1.last_4 = float4(_S399, kept_5);
    result_1.inside_0 = true;
    result_1.held_0 = 1.0f;
    return result_1;
}

GiSample_0 GiSampleClip_0(GiClipView_0 gi_13, float3 position_15, float3 normal_17, float3 bias_0, bool sides_0, GiSeen_0 seen_3)
{
    float _S400 = gi_13.volumeOrigin_1.w;
    float3 _S401 = gi_13.volumeOrigin_1.xyz;
    float3 coordinate_7 = (position_15 + bias_0 * _S400 - _S401) / _S400;
    GiSample_0 result_2 = GiSampleClipAt_0(gi_13, coordinate_7);
    GiSample_0 result_3;
    if(sides_0)
    {
        int3 step_3;
        uint far_3 = GiSidesHidden_0(gi_13, coordinate_7, position_15, normal_17, seen_3, step_3);
        bool stepped_0 = any(step_3 != int(0));
        float3 coordinate_8 = coordinate_7 + float3(step_3);
        bool _S402;
        if((result_2.last_4.z) > 0.0f)
        {
            _S402 = true;
        }
        else
        {
            _S402 = stepped_0;
        }
        uint far_4;
        if(_S402)
        {
            far_4 = far_3 | (GiFarSides_0(gi_13, coordinate_8, normal_17, (position_15 - _S401) / _S400 + float3(step_3)));
        }
        else
        {
            far_4 = far_3;
        }
        if(far_4 != 0U)
        {
            _S402 = true;
        }
        else
        {
            _S402 = stepped_0;
        }
        if(_S402)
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
    float4 _S403 = (float4)0.0f;
    none_0.r_6 = _S403;
    none_0.g_1 = _S403;
    none_0.b_2 = _S403;
    none_0.z_0 = _S403;
    none_0.last_4 = _S403;
    none_0.valid_1 = false;
    none_0.inside_0 = false;
    none_0.held_0 = 0.0f;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return none_0;
    }
    uint _S404 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiSample_0 result_4 = none_0;
    bool _S405 = (((seen_4.masks_0[int(0)]) | (seen_4.masks_0[int(1)])) & 536870912U) != 0U;
    uint clipIt_3 = 0U;
    float remaining_0 = 1.0f;
    float unheld_0 = 1.0f;
    float covered_0 = 0.0f;
    for(;;)
    {
        bool _S406;
        if(clipIt_3 < _S404)
        {
            _S406 = remaining_0 > 0.0f;
        }
        else
        {
            _S406 = false;
        }
        if(_S406)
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
        bool _S407;
        if(_S405)
        {
            _S407 = covered_0 > 0.0f;
        }
        else
        {
            _S407 = false;
        }
        bool _S408;
        if(_S407)
        {
            _S408 = !GiSidesHas_0(seen_4, clip_14);
        }
        else
        {
            _S408 = false;
        }
        if(_S408)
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
        result_4.r_6 = result_4.r_6 + share_6 * sample_1.r_6;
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
    float _S409 = 1.0f - unheld_0;
    none_0.held_0 = _S409;
    if(covered_0 <= 0.0f)
    {
        return none_0;
    }
    float scale_2 = 1.0f / covered_0;
    result_4.r_6 = result_4.r_6 * scale_2;
    result_4.g_1 = result_4.g_1 * scale_2;
    result_4.b_2 = result_4.b_2 * scale_2;
    result_4.z_0 = result_4.z_0 * scale_2;
    result_4.last_4 = result_4.last_4 * scale_2;
    result_4.valid_1 = true;
    result_4.inside_0 = true;
    result_4.held_0 = _S409;
    return result_4;
}

float3 GiEvaluate_0(GiSample_0 sample_2, float3 direction_14)
{
    float3 w_0 = direction_14 * direction_14;
    float3 x_2;
    if((direction_14.x) >= 0.0f)
    {
        x_2 = float3(sample_2.r_6.x, sample_2.g_1.x, sample_2.b_2.x);
    }
    else
    {
        x_2 = float3(sample_2.r_6.y, sample_2.g_1.y, sample_2.b_2.y);
    }
    float3 y_1;
    if((direction_14.y) >= 0.0f)
    {
        y_1 = float3(sample_2.r_6.z, sample_2.g_1.z, sample_2.b_2.z);
    }
    else
    {
        y_1 = float3(sample_2.r_6.w, sample_2.g_1.w, sample_2.b_2.w);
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

float3 EnvironmentIrradiance_0(int _S410, float3 _S411)
{
    float3 _S412 = EnvironmentDirection_0(_S411);
    float _S413 = _S412.y;
    float _S414 = _S412.z;
    float _S415 = _S412.x;
    float _S416 = 1.0925480127334595f * _S415;
    float  _S417[int(9)] = { 0.28209498524665833f, 0.48860299587249756f * _S413, 0.48860299587249756f * _S414, 0.48860299587249756f * _S415, _S416 * _S413, 1.0925480127334595f * _S413 * _S414, 0.31539198756217957f * (3.0f * _S414 * _S414 - 1.0f), _S416 * _S414, 0.54627400636672974f * (_S415 * _S415 - _S413 * _S413) };
    bool _S418;
    if(!Skipped_0(2048U))
    {
        _S418 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S418 = false;
    }
    float3 _S419 = (float3)0.0f;
    uint i_0 = 0U;
    float3 result_5 = _S419;
    for(;;)
    {
        if(i_0 < 9U)
        {
        }
        else
        {
            break;
        }
        float3 coefficient_2 = gSetModelInstances_gEnvironment_0[_S410].irradiance_0[i_0].xyz;
        float3 coefficient_3;
        if(_S418)
        {
            coefficient_3 = coefficient_2 + gSetGlobalTextures_gTextures_0[123U].Load(int3(int(i_0), int(0), int(0))).xyz;
        }
        else
        {
            coefficient_3 = coefficient_2;
        }
        float3 result_6 = result_5 + coefficient_3 * _S417[i_0];
        i_0 = i_0 + 1U;
        result_5 = result_6;
    }
    return max(result_5, _S419) * gPushConstants_0.environmentIntensity_0;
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
    bool _S420 = BvhHitSomething_0(hit_10);
    float4 _S421;
    if(_S420)
    {
        _S421 = float4(origin_9 + direction_15 * hit_10.t_0, 1.0f);
    }
    else
    {
        _S421 = float4(direction_15, 0.0f);
    }
    sample_3 = _S421;
    float3 point_5;
    if(_S420)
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
    if(_S420)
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
        float _S422 = 1.5f * voxel_15;
        float _S423 = max(_S422 - dot(point_6 - position_17, normal_19), 0.0f);
        bool close_0;
        if(_S423 > 0.0f)
        {
            float3 along_1 = normal_19 - hit_10.normal_2 * dot(normal_19, hit_10.normal_2);
            float alongLength_0 = length(along_1);
            bool _S424 = alongLength_0 > 0.0010000000474974513f;
            float move_0;
            if(_S424)
            {
                move_0 = _S423 / alongLength_0;
            }
            else
            {
                move_0 = 3.0f * voxel_15 + 1.0f;
            }
            float _S425 = 3.0f * voxel_15;
            if(move_0 > _S425)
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
                move_0 = _S425;
            }
            else
            {
                gap_0 = false;
            }
            if(_S424)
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
            close_0 = (hit_10.t_0) < _S422;
        }
        else
        {
            close_0 = false;
        }
        float _S426 = float(seed_2 & 16777215U);
        float _S427 = _S426 / 1.6777216e+07f;
        bool _S428;
        if(gap_0)
        {
            _S428 = true;
        }
        else
        {
            _S428 = close_0;
        }
        float3 lit_2 = GiHitLitAt_1(gi_14, point_5, point_6, hit_10, origin_9, _S427, emission_5, false, true, !_S428);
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
            float3 _S429 = GiHitAlbedo_0(hit_10);
            float3 fromScreen_0;
            bool shown_1;
            bool _S430 = GiScreenHit_0(screen_4, hit_10, point_6, _S429, emission_5, fromScreen_0, shown_1);
            if(_S430)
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
        bool _S431 = !GiHitKnown_0(lit_3);
        if(_S431)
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
            float3 _S432 = GiHitEmission_0(hit_10);
            float3 fromScreen_1;
            bool shown_2;
            bool bounced_0 = GiScreenHit_0(screen_4, hit_10, point_6, albedo_4, _S432, fromScreen_1, shown_2);
            if(shown_2)
            {
                return float4(fromScreen_1, 1.0f);
            }
            float3 irradiance_1 = GiHitIrradiance_0(gi_14, point_6, hit_10.normal_2, _S426 / 1.6777216e+07f, max(dot(origin_9 - point_6, hit_10.normal_2), 0.0f));
            float3 _S433 = albedo_4 * irradiance_1 / 3.1415927410125732f;
            if(bounced_0)
            {
                point_5 = fromScreen_1;
            }
            else
            {
                point_5 = (float3)0.0f;
            }
            return float4(_S433 + point_5, 1.0f);
        }
        if(_S431)
        {
            if(gather_0)
            {
                _S421 = float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            else
            {
                _S421 = float4(0.0f, 0.0f, 0.0f, -1.0f);
            }
            return _S421;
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
    uint _S434 = gPushConstants_0.frameIndex_0;
    uint _S435;
    if(anyHit_4)
    {
        _S435 = 4U;
    }
    else
    {
        _S435 = 0U;
    }
    query_1.TraceRayInline(gSetModelInstances_gBvhScene_0[_S434], _S435, mask_3, ray_1);
    for(;;)
    {
        bool _S436 = query_1.Proceed();
        if(_S436)
        {
        }
        else
        {
            break;
        }
        uint _S437 = query_1.CandidateInstanceID();
        uint _S438 = query_1.CandidateGeometryIndex();
        uint4 geometry_4 = BvhRayQueryGeometry_0(_S437, _S438);
        uint _S439 = geometry_4.x;
        uint _S440 = geometry_4.y;
        uint _S441 = query_1.CandidatePrimitiveIndex();
        uint _S442 = _S440 + _S441 * 3U;
        float2 _S443 = query_1.CandidateTriangleBarycentrics();
        if(BvhOpaque_Accept_0(_S439, _S442, _S443))
        {
            query_1.CommitNonOpaqueTriangleHit();
        }
    }
    uint _S444 = query_1.CommittedStatus();
    if(_S444 != 1U)
    {
        return BvhNothing_0(tmax_5);
    }
    uint _S445 = query_1.CommittedInstanceIndex();
    instance_4 = _S445;
    uint _S446 = query_1.CommittedInstanceID();
    uint _S447 = query_1.CommittedGeometryIndex();
    uint4 geometry_5 = BvhRayQueryGeometry_0(_S446, _S447);
    uint primitive_3 = query_1.CommittedPrimitiveIndex();
    uint _S448 = query_1.CommittedInstanceIndex();
    float3  corners_2[int(3)];
    BvhRayQueryCorners_0(_S448, geometry_5, primitive_3, corners_2);
    BvhHit_0 hit_11 = BvhNothing_0(tmax_5);
    float _S449 = query_1.CommittedRayT();
    hit_11.t_0 = _S449;
    float2 _S450 = query_1.CommittedTriangleBarycentrics();
    hit_11.barycentrics_0 = _S450;
    hit_11.primitive_0 = primitive_3;
    hit_11.flags_3 = geometry_5.x;
    hit_11.firstIndex_0 = geometry_5.y + primitive_3 * 3U;
    bool _S451 = BvhRayQueryMoving_0(_S445);
    hit_11.moves_0 = _S451;
    if(!_S451)
    {
        hit_11.modelInstance_0 = geometry_5.z;
    }
    hit_11.normalInstance_0 = geometry_5.w;
    float3 normal_20 = normalize(cross(corners_2[int(1)] - corners_2[int(0)], corners_2[int(2)] - corners_2[int(0)]));
    bool _S452 = (dot(normal_20, direction_16)) < 0.0f;
    hit_11.frontFace_0 = _S452;
    float3 _S453;
    if(_S452)
    {
        _S453 = normal_20;
    }
    else
    {
        _S453 = - normal_20;
    }
    hit_11.normal_2 = _S453;
    return hit_11;
}

static const float3  kOceanWaterSky_0[int(33)] = { float3(-0.0546831414103508f, 0.0036662169732153416f, 2.2671630382537842f), float3(-0.05268460139632225f, 0.0031602969393134117f, 2.1849169731140137f), float3(-0.050759561359882355f, 0.0027251229621469975f, 2.1084918975830078f), float3(-0.04890010878443718f, 0.0023493350017815828f, 2.0372879505157471f), float3(-0.047099459916353226f, 0.0020237169228494167f, 1.9707800149917603f), float3(-0.045351710170507431f, 0.0017407339764758945f, 1.9085160493850708f), float3(-0.043651740998029709f, 0.0014941779663786292f, 1.8500969409942627f), float3(-0.041995089501142502f, 0.001278902986086905f, 1.7951769828796387f), float3(-0.040377799421548843f, 0.0010906170355156064f, 1.743446946144104f), float3(-0.038796421140432358f, 0.00092571898130699992f, 1.6946359872817993f), float3(-0.037247870117425919f, 0.00078117189696058631f, 1.6485010385513306f), float3(-0.035729419440031052f, 0.00065440108301118016f, 1.6048270463943481f), float3(-0.034238651394844055f, 0.00054321391507983208f, 1.5634210109710693f), float3(-0.032773379236459732f, 0.00044573470950126648f, 1.524109959602356f), float3(-0.031331639736890793f, 0.00036035210359841585f, 1.4867379665374756f), float3(-0.029911700636148453f, 0.00028567650588229299f, 1.4511640071868896f), float3(-0.028511939570307732f, 0.00022050499683246017f, 1.4172600507736206f), float3(-0.027130959555506706f, 0.00016379260341636837f, 1.3849120140075684f), float3(-0.025767430663108826f, 0.00011462860129540786f, 1.3540149927139282f), float3(-0.024420170113444328f, 7.2216622356791049e-05f, 1.3244709968566895f), float3(-0.023088110610842705f, 3.5858251067111269e-05f, 1.2961950302124023f), float3(-0.02177027054131031f, 4.93920515509671532e-06f, 1.2691049575805664f), float3(-0.020465729758143425f, -2.1082259991089813e-05f, 1.2431290149688721f), float3(-0.019173670560121536f, -4.26851911470294e-05f, 1.2181979417800903f), float3(-0.017893329262733459f, -6.0294230934232473e-05f, 1.1942509412765503f), float3(-0.016624020412564278f, -7.428671233355999e-05f, 1.1712310314178467f), float3(-0.015365090221166611f, -8.4998660895507783e-05f, 1.1490839719772339f), float3(-0.014115939848124981f, -9.2729998868890107e-05f, 1.1277610063552856f), float3(-0.012876019813120365f, -9.7748998086899519e-05f, 1.1072180271148682f), float3(-0.011644829995930195f, -0.00010029599798144773f, 1.0874119997024536f), float3(-0.010421889834105968f, -0.00010058699990622699f, 1.0683039426803589f), float3(-0.0092067550867795944f, -9.8816082754638046e-05f, 1.0498579740524292f), float3(-0.0079990271478891373f, -9.5158247859217227e-05f, 1.032039999961853f) };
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
    float3 _S454 = (float3)0.0f;
    float3 _S455 = max(radiance_9, _S454);
    float3 radiance_10;
    if((hit_12.t_0) < emissionReach_1)
    {
        radiance_10 = max(_S455 - emission_6 * (1.0f - hit_12.t_0 * hit_12.t_0 / (emissionReach_1 * emissionReach_1)), _S454);
    }
    else
    {
        radiance_10 = _S455;
    }
    result_7.radiance_8 = float4(radiance_10, 0.0f);
    bool _S456;
    if(!hit_12.frontFace_0)
    {
        _S456 = ((hit_12.flags_3) & 1U) == 0U;
    }
    else
    {
        _S456 = false;
    }
    result_7.backface_2 = _S456;
    return true;
}

float4 GiNearTrace_1(GiData_0 gi_15, float3 position_18, float3 normal_21, float3 direction_18, float bias_3, float voxel_16, bool gather_1, GiScreen_0 screen_5)
{
    bool far_7;
    float4 sample_4;
    float3 sampleNormal_1;
    float4 _S457 = GiNearTrace_0(gi_15, position_18, normal_21, direction_18, bias_3, voxel_16, gather_1, screen_5, far_7, sample_4, sampleNormal_1);
    return _S457;
}

BvhHit_0 BvhTraceInstances_3(float3 origin_12, float3 direction_19, float tmax_6, bool anyHit_5, uint mask_4)
{
    uint instance_5;
    BvhHit_0 _S458 = BvhTraceInstances_2(origin_12, direction_19, tmax_6, anyHit_5, mask_4, instance_5);
    return _S458;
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

float OceanFoamDrawn_0(float windSpeed_0)
{
    return saturate((windSpeed_0 - 12.0f) / 16.0f);
}

uint3 OceanPcg3d_0(uint3 v_4)
{
    uint3 _S459 = v_4 * 1664525U + 1013904223U;
    uint3 _S460 = _S459;
    _S460[int(0)] = _S460[int(0)] + _S459.y * _S459.z;
    _S460[int(1)] = _S460[int(1)] + _S460.z * _S460.x;
    _S460[int(2)] = _S460[int(2)] + _S460.x * _S460.y;
    uint3 _S461 = _S460 ^ (_S460 >> 16U);
    _S460 = _S461;
    _S460[int(0)] = _S460[int(0)] + _S461.y * _S461.z;
    _S460[int(1)] = _S460[int(1)] + _S460.z * _S460.x;
    _S460[int(2)] = _S460[int(2)] + _S460.x * _S460.y;
    return _S460;
}

float OceanPhase_0(float omega_0, uint timeSteps_1, float timeRest_1)
{
    uint n_2 = uint(omega_0 * 10430.3779296875f + 0.5f);
    return frac(float((n_2 * timeSteps_1) & 1048575U) * 9.5367431640625e-07f + float(n_2) * timeRest_1);
}

float2 OceanFoamNoise_0(float2 at_5, uint seed_3, float swirl_0, uint timeSteps_2, float timeRest_2)
{
    float2 cell_1 = floor(at_5);
    float2 local_0 = at_5 - cell_1;
    int2 _S462 = int2(cell_1);
    float2 blend_1 = local_0 * local_0 * local_0 * (local_0 * (local_0 * 6.0f - 15.0f) + 10.0f);
    float2  values_0[int(4)];
    uint cornerIt_4 = 0U;
    [unroll]
    for(;;)
    {
        if(cornerIt_4 < 4U)
        {
        }
        else
        {
            break;
        }
        int2 offset_3 = int2(int(cornerIt_4 & 1U), int(cornerIt_4 >> 1U));
        uint3 hash_3 = OceanPcg3d_0(uint3(asuint(_S462 + offset_3), seed_3));
        float2 angles_0 = float2((hash_3.xy) >> 8U) * 3.74507038714000373e-07f;
        float2 angles_1;
        if(swirl_0 > 0.0f)
        {
            float rate_0 = swirl_0 * (float((hash_3.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
            float _S463;
            if(rate_0 < 0.0f)
            {
                _S463 = -2.0f;
            }
            else
            {
                _S463 = 2.0f;
            }
            angles_1 = angles_0 + _S463 * 3.1415927410125732f * OceanPhase_0(abs(rate_0), timeSteps_2, timeRest_2);
        }
        else
        {
            angles_1 = angles_0;
        }
        float2 toward_0 = local_0 - float2(offset_3);
        float _S464 = angles_1.x;
        float _S465 = angles_1.y;
        values_0[cornerIt_4] = float2(dot(float2(cos(_S464), sin(_S464)), toward_0), dot(float2(cos(_S465), sin(_S465)), toward_0));
        cornerIt_4 = cornerIt_4 + 1U;
    }
    float2 _S466 = (float2)blend_1.x;
    return lerp(lerp(values_0[int(0)], values_0[int(1)], _S466), lerp(values_0[int(2)], values_0[int(3)], _S466), (float2)blend_1.y);
}

float2 OceanFoamNoise_1(float2 at_6, uint seed_4)
{
    return OceanFoamNoise_0(at_6, seed_4, 0.0f, 0U, 0.0f);
}

float2 OceanFoamRagged_0(float2 place_1)
{
    float _S467 = place_1.x;
    float _S468 = place_1.y;
    return place_1 + 0.40000000596046448f * (OceanFoamNoise_1(place_1, 24U) + OceanFoamNoise_1(3.0f * float2(0.80000001192092896f * _S467 - 0.60000002384185791f * _S468, 0.60000002384185791f * _S467 + 0.80000001192092896f * _S468), 25U) / 3.0f);
}

struct OceanTiles_0
{
    int2  corners_3[int(3)];
    float2  offsets_0[int(3)];
    float3 weights_0;
    float3 gradientsX_0;
    float3 gradientsZ_0;
};

OceanTiles_0 OceanTilesAt_0(float2 place_2, uint cascade_0, float size_6)
{
    float unit_1 = size_6 / 0.81649661064147949f;
    float2 at_7 = place_2 / unit_1;
    float2 skewed_0 = at_7 + (at_7.x + at_7.y) * 0.3660254180431366f;
    float2 cell_2 = floor(skewed_0);
    float2 f_0 = skewed_0 - cell_2;
    OceanTiles_0 tiles_0;
    int2 _S469 = int2(cell_2);
    tiles_0.corners_3[int(0)] = _S469;
    int2 _S470;
    if((f_0.x) >= (f_0.y))
    {
        _S470 = int2(int(1), int(0));
    }
    else
    {
        _S470 = int2(int(0), int(1));
    }
    tiles_0.corners_3[int(1)] = _S469 + _S470;
    tiles_0.corners_3[int(2)] = _S469 + int2(int(1), int(1));
    float3 weights_1;
    float3 gradientsX_1;
    float3 gradientsZ_1;
    uint corner_4 = 0U;
    [unroll]
    for(;;)
    {
        if(corner_4 < 3U)
        {
        }
        else
        {
            break;
        }
        uint _S471 = corner_4;
        float2 _S472 = float2(tiles_0.corners_3[_S471]);
        float2 d_5 = at_7 - (_S472 - (_S472.x + _S472.y) * 0.21132487058639526f);
        float _S473 = max(1.0f - dot(d_5, d_5) / 0.42666670680046082f, 0.0f);
        weights_1[corner_4] = _S473 * _S473 * _S473;
        float2 gradient_0 = -6.0f * _S473 * _S473 / (0.42666670680046082f * unit_1) * d_5;
        gradientsX_1[corner_4] = gradient_0.x;
        gradientsZ_1[corner_4] = gradient_0.y;
        tiles_0.offsets_0[corner_4] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[_S471]), cascade_0 + 2654435769U)).xy) >> 8U) * 5.9604644775390625e-08f;
        corner_4 = corner_4 + 1U;
    }
    float n_3 = sqrt(dot(weights_1, weights_1));
    float3 _S474 = weights_1 / n_3;
    tiles_0.weights_0 = _S474;
    tiles_0.gradientsX_0 = (gradientsX_1 - _S474 * (dot(weights_1, gradientsX_1) / n_3)) / n_3;
    tiles_0.gradientsZ_0 = (gradientsZ_1 - _S474 * (dot(weights_1, gradientsZ_1) / n_3)) / n_3;
    return tiles_0;
}

float2 OceanFoamRaggedTexels_0(float2 place_3, float texel_0, uint cascade_1)
{
    float cell_3 = 1.2000000476837158f * texel_0;
    if(cell_3 <= 3.0f)
    {
        return (float2)0.0f;
    }
    float _S475 = place_3.x;
    float _S476 = place_3.y;
    return texel_0 * OceanFoamNoise_1(float2(0.80000001192092896f * _S475 - 0.60000002384185791f * _S476, 0.60000002384185791f * _S475 + 0.80000001192092896f * _S476) / cell_3, 48U + cascade_1);
}

float4 OceanCatmullRom_0(Texture2D<float4 > image_0, SamplerState wrap_0, float2 uv_3)
{
    float2 position_19 = frac(uv_3) * 256.0f;
    float2 center_0 = floor(position_19 - 0.5f) + 0.5f;
    float2 f_1 = position_19 - center_0;
    float2 _S477 = 0.5f * f_1;
    float2 w0_0 = f_1 * (-0.5f + f_1 * (1.0f - _S477));
    float2 _S478 = f_1 * f_1;
    float2 _S479 = 1.5f * f_1;
    float2 w2_0 = f_1 * (0.5f + f_1 * (2.0f - _S479));
    float2 w3_0 = _S478 * (-0.5f + _S477);
    float2 w12_0 = 1.0f + _S478 * (-2.5f + _S479) + w2_0;
    float2 at0_0 = (center_0 - 1.0f) / 256.0f;
    float2 at12_0 = (center_0 + w2_0 / w12_0) / 256.0f;
    float2 at3_0 = (center_0 + 2.0f) / 256.0f;
    float _S480 = at12_0.x;
    float _S481 = w12_0.x;
    float _S482 = _S481 * w0_0.y;
    float _S483 = at12_0.y;
    float _S484 = w12_0.y;
    float _S485 = w0_0.x * _S484;
    float _S486 = _S481 * _S484;
    float _S487 = w3_0.x * _S484;
    float _S488 = _S481 * w3_0.y;
    return (image_0.SampleLevel(wrap_0, float2(_S480, at0_0.y), 0.0f) * _S482 + image_0.SampleLevel(wrap_0, float2(at0_0.x, _S483), 0.0f) * _S485 + image_0.SampleLevel(wrap_0, at12_0, 0.0f) * _S486 + image_0.SampleLevel(wrap_0, float2(at3_0.x, _S483), 0.0f) * _S487 + image_0.SampleLevel(wrap_0, float2(_S480, at3_0.y), 0.0f) * _S488) / (_S482 + _S485 + _S486 + _S487 + _S488);
}

struct OceanPixelCopy_0
{
    float4 displacement_0;
    float4 slopes_0;
    float dxz_0;
    float3 covariance_0;
    float4 across_3;
};

OceanPixelCopy_0 OceanPixelCopyAt_0(uint displacementImage_0, uint cascade_2, SamplerState wrap_1, float2 uv_4, float2 dx_0, float2 dy_0, float texels_0, float smooth_0)
{
    OceanPixelCopy_0 copy_0;
    copy_0.displacement_0 = gSetGlobalTextures_gTextures_0[displacementImage_0].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S489 = 132U + cascade_2;
    float4 slopes_1 = gSetGlobalTextures_gTextures_0[_S489].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S490 = 136U + cascade_2;
    float4 moments_0 = gSetGlobalTextures_gTextures_0[_S490].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    float _S491 = slopes_1.x;
    float _S492 = slopes_1.y;
    copy_0.covariance_0 = texels_0 * float3(max(moments_0.x - _S491 * _S491, 0.0f), max(moments_0.y - _S492 * _S492, 0.0f), moments_0.z - _S491 * _S492);
    copy_0.across_3 = (float4)0.0f;
    if(texels_0 < 1.0f)
    {
        float2 _S493 = float2(0.001953125f, 0.0f);
        float2 alongX_0 = gSetGlobalTextures_gTextures_0[_S489].SampleLevel(wrap_1, uv_4 + _S493, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S489].SampleLevel(wrap_1, uv_4 - _S493, 0.0f).xy;
        float2 _S494 = float2(0.0f, 0.001953125f);
        float2 alongZ_0 = gSetGlobalTextures_gTextures_0[_S489].SampleLevel(wrap_1, uv_4 + _S494, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S489].SampleLevel(wrap_1, uv_4 - _S494, 0.0f).xy;
        float2 sideX_0 = dx_0 * 256.0f / max(length(dx_0) * 256.0f, 1.0f);
        float2 sideY_0 = dy_0 * 256.0f / max(length(dy_0) * 256.0f, 1.0f);
        copy_0.across_3 = sqrt(1.0f - texels_0) * float4(alongX_0 * sideX_0.x + alongZ_0 * sideX_0.y, alongX_0 * sideY_0.x + alongZ_0 * sideY_0.y);
    }
    copy_0.slopes_0 = slopes_1;
    float _S495 = moments_0.w;
    copy_0.dxz_0 = _S495;
    if(smooth_0 > 0.0f)
    {
        copy_0.slopes_0 = lerp(slopes_1, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S489], wrap_1, uv_4), (float4)smooth_0);
        copy_0.dxz_0 = lerp(_S495, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S490], wrap_1, uv_4).w, smooth_0);
    }
    return copy_0;
}

float4 OceanTileSlopes_0(float3 displacement_1, float2 gradient_1, out float dxz_1)
{
    float _S496 = displacement_1.x;
    float _S497 = gradient_1.y;
    float _S498 = displacement_1.z;
    float _S499 = gradient_1.x;
    dxz_1 = 0.5f * (_S496 * _S497 + _S498 * _S499);
    return float4(displacement_1.y * gradient_1, _S496 * _S499, _S498 * _S497);
}

float OceanJacobian_0(float3 derivatives_0)
{
    float _S500 = derivatives_0.z;
    return (1.0f + derivatives_0.x) * (1.0f + derivatives_0.y) - _S500 * _S500;
}

float OceanErfcScaled_0(float z_2)
{
    float t_3 = 1.0f / (1.0f + 0.32759109139442444f * z_2);
    return t_3 * (0.25482958555221558f + t_3 * (-0.2844967246055603f + t_3 * (1.421413779258728f + t_3 * (-1.453152060508728f + t_3 * 1.0614054203033447f))));
}

float OceanNormalCdf_0(float x_3)
{
    float z_3 = abs(x_3) * 0.70710676908493042f;
    float tail_0 = 0.5f * OceanErfcScaled_0(z_3) * exp(- z_3 * z_3);
    float _S501;
    if(x_3 < 0.0f)
    {
        _S501 = tail_0;
    }
    else
    {
        _S501 = 1.0f - tail_0;
    }
    return _S501;
}

float OceanNormalPdf_0(float x_4)
{
    return 0.39894229173660278f * exp(-0.5f * x_4 * x_4);
}

float2 OceanWhitecapShares_0(float threshold_0, float variance_0)
{
    float _S502 = max(variance_0, 9.99999993922529029e-09f);
    float s_1 = sqrt(_S502);
    if(threshold_0 <= 0.0f)
    {
        float tails_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S502) * 0.57735025882720947f;
        return float2(tails_0, (threshold_0 - 0.25f * _S502) * tails_0);
    }
    float r_7 = sqrt(threshold_0);
    float a_2 = (-2.0f * r_7 - 2.0f) / s_1;
    float _S503 = 2.0f * r_7;
    float b_3 = (_S503 - 2.0f) / s_1;
    float inside_1 = OceanNormalCdf_0(b_3) - OceanNormalCdf_0(a_2);
    float _S504 = r_7 + 1.0f;
    float left_2 = 0.5f * OceanErfcScaled_0((_S503 + 0.66666668653488159f) * 1.7320507764816284f / s_1 * 0.70710676908493042f) * exp(-2.0f * _S504 * _S504 / _S502);
    float upper_0 = (_S503 - 0.66666668653488159f) * 1.7320507764816284f / s_1;
    float right_0;
    if(upper_0 >= 0.0f)
    {
        float _S505 = r_7 - 1.0f;
        right_0 = 0.5f * OceanErfcScaled_0(upper_0 * 0.70710676908493042f) * exp(-2.0f * _S505 * _S505 / _S502);
    }
    else
    {
        right_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S502) * (1.0f - 0.5f * OceanErfcScaled_0(- upper_0 * 0.70710676908493042f) * exp(-0.5f * upper_0 * upper_0));
    }
    float tails_1 = (left_2 + right_0) * 0.57735025882720947f;
    return float2(saturate(inside_1 + tails_1), inside_1 + 0.5f * s_1 * ((1.0f - r_7) * OceanNormalPdf_0(a_2) - (1.0f + r_7) * OceanNormalPdf_0(b_3)) + (threshold_0 - 0.25f * _S502) * tails_1);
}

float OceanWhitecaps_0(float threshold_1, float jacobian_0, float variance_1)
{
    if(jacobian_0 <= 0.05000000074505806f)
    {
        float _S506;
        if(jacobian_0 < threshold_1)
        {
            _S506 = 1.0f;
        }
        else
        {
            _S506 = 0.0f;
        }
        return _S506;
    }
    float2 shares_0 = OceanWhitecapShares_0(threshold_1 - jacobian_0 + 1.0f, variance_1);
    return saturate(((jacobian_0 - 1.0f) * shares_0.x + shares_0.y) / jacobian_0);
}

float3 OceanSurfaceNormal_0(float4 slopes_2, float dxz_2, float2 place_4, float radius_3)
{
    return normalize(normalize(cross(float3(dxz_2, slopes_2.y, 1.0f + slopes_2.w), float3(1.0f + slopes_2.z, slopes_2.x, dxz_2))) + float3(place_4.x, 0.0f, place_4.y) / radius_3);
}

float4 OceanLobe_0(float3 covariance_1)
{
    float _S507 = covariance_1.x;
    float _S508 = covariance_1.y;
    float mean_1 = 0.5f * (_S507 + _S508);
    float difference_0 = 0.5f * (_S507 - _S508);
    float _S509 = covariance_1.z;
    float spread_0 = sqrt(difference_0 * difference_0 + _S509 * _S509);
    float _S510 = min(sqrt(2.0f * (mean_1 + spread_0)), 1.0f);
    float _S511 = min(sqrt(2.0f * max(mean_1 - spread_0, 0.0f)), 1.0f);
    float2 along_2;
    if(difference_0 >= 0.0f)
    {
        along_2 = float2(difference_0 + spread_0, _S509);
    }
    else
    {
        along_2 = float2(_S509, spread_0 - difference_0);
    }
    if((dot(along_2, along_2)) > 9.99999968265522539e-21f)
    {
        along_2 = normalize(along_2);
    }
    else
    {
        along_2 = float2(1.0f, 0.0f);
    }
    float strength_0;
    if(_S511 < 1.0f)
    {
        strength_0 = sqrt(saturate((_S510 - _S511) / (1.0f - _S511)));
    }
    else
    {
        strength_0 = 0.0f;
    }
    return float4(sqrt(_S511), strength_0, along_2);
}

float OceanNormalQuantile_0(float p_1)
{
    return 4.9099998474121094f * (pow(p_1, 0.14000000059604645f) - pow(1.0f - p_1, 0.14000000059604645f));
}

float OceanFoamGathered_0(float share_7, float3 crests_0)
{
    bool _S512;
    if(share_7 <= 0.0010000000474974513f)
    {
        _S512 = true;
    }
    else
    {
        _S512 = share_7 >= 0.99900001287460327f;
    }
    if(_S512)
    {
        return share_7;
    }
    float thick_0 = smoothstep(0.05000000074505806f, 0.15000000596046448f, share_7);
    float _S513 = thick_0 * thick_0;
    float3 _S514 = crests_0 * float3(thick_0, _S513, _S513);
    return OceanNormalCdf_0((OceanNormalQuantile_0(share_7) * sqrt(1.0f + _S514.z) - _S514.x) / sqrt(1.0f + _S514.y));
}

float2 OceanFoamDetail_0(float2 at_8, float footprint_0)
{
    float2 cells_0 = at_8 / 0.60000002384185791f;
    uint octave_0 = 0U;
    float size_7 = 0.60000002384185791f;
    float amplitude_0 = 1.0f;
    float sum_1 = 0.0f;
    float faded_0 = 0.0f;
    [unroll]
    for(;;)
    {
        if(octave_0 < 5U)
        {
        }
        else
        {
            break;
        }
        float kept_7 = saturate(2.0f - 4.0f * footprint_0 / size_7);
        if(kept_7 > 0.0f)
        {
            sum_1 = sum_1 + kept_7 * amplitude_0 * OceanFoamNoise_1(cells_0, 32U + octave_0).x;
        }
        float faded_1 = faded_0 + (1.0f - kept_7 * kept_7) * amplitude_0 * amplitude_0;
        float _S515 = cells_0.x;
        float _S516 = cells_0.y;
        float2 _S517 = 2.130000114440918f * float2(0.80000001192092896f * _S515 - 0.60000002384185791f * _S516, 0.60000002384185791f * _S515 + 0.80000001192092896f * _S516);
        float size_8 = size_7 / 2.130000114440918f;
        float amplitude_1 = amplitude_0 * 0.80000001192092896f;
        uint _S518 = octave_0 + 1U;
        cells_0 = _S517;
        octave_0 = _S518;
        size_7 = size_8;
        amplitude_0 = amplitude_1;
        faded_0 = faded_1;
    }
    return float2(sum_1, faded_0 * 0.21570000052452087f * 0.21570000052452087f);
}

float OceanFoamDetailVariance_0()
{
    return 0.046526491641998291f * (1.0f - pow(0.64000004529953003f, 5.0f)) / 0.35999995470046997f;
}

float OceanFoamDissolve_0(float share_8, float2 detail_0)
{
    if(share_8 <= 0.0f)
    {
        return 0.0f;
    }
    float variance_2 = OceanFoamDetailVariance_0();
    float soft_0 = 0.25f * variance_2;
    return OceanNormalCdf_0((OceanNormalQuantile_0(min(share_8, 0.85000002384185791f)) * sqrt(variance_2 + soft_0) - detail_0.x) / sqrt(detail_0.y + soft_0));
}

float OceanLace_0(float2 at_9, float2 detail_1, float share_9, float footprint_1, float drawn_2, uint timeSteps_3, float timeRest_3)
{
    float2 _S519 = at_9;
    if(share_9 <= 0.0f)
    {
        return 0.0f;
    }
    float2 widths_0 = float2(0.039999999105930328f, 0.019999999552965164f) * (1.0f + drawn_2);
    float2 threads_0 = widths_0 * 1.5189200639724731f / float2(0.69999998807907104f, 0.25f);
    float all_0 = 1.0f - (1.0f - threads_0.x) * (1.0f - threads_0.y);
    float densest_0 = lerp(0.60000002384185791f, 0.89999997615814209f, drawn_2);
    uint octave_1;
    float bare_0;
    float2 patches_0;
    if(drawn_2 > 0.0f)
    {
        float2 bends_0 = float2(_S519.x / 5.0f, _S519.y) / 1.1000000238418579f;
        float _S520 = 0.80000001192092896f * drawn_2;
        _S519[int(1)] = _S519[int(1)] + _S520 * (OceanFoamNoise_1(bends_0, 26U).x + OceanFoamNoise_1(3.0f * bends_0, 27U).x / 3.0f);
        float2 _S521 = float2(_S519.x / 6.0f, _S519.y);
        _S519[int(0)] = _S519[int(0)] / (1.0f + 20.0f * drawn_2);
        octave_1 = 0U;
        bare_0 = 1.0f;
        float sum_2 = 0.0f;
        float faded_2 = 0.0f;
        [unroll]
        for(;;)
        {
            if(octave_1 < 2U)
            {
            }
            else
            {
                break;
            }
            uint _S522 = octave_1;
            float kept_8 = saturate(2.0f - 4.0f * footprint_1 / float4(1.1000000238418579f, 0.34999999403953552f, 0.80000001192092896f, 6.0f)[octave_1]);
            if(kept_8 > 0.0f)
            {
                sum_2 = sum_2 + kept_8 * bare_0 * OceanFoamNoise_0(_S521 / float4(1.1000000238418579f, 0.34999999403953552f, 0.80000001192092896f, 6.0f)[_S522], 28U + octave_1, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
            }
            float faded_3 = faded_2 + (1.0f - kept_8 * kept_8) * bare_0 * bare_0;
            float amplitude_2 = bare_0 * 0.80000001192092896f;
            octave_1 = octave_1 + 1U;
            bare_0 = amplitude_2;
            faded_2 = faded_3;
        }
        float _S523 = 1.0f - _S520;
        float _S524 = _S520 * (OceanFoamDetailVariance_0() / 0.076303452253341675f);
        patches_0 = float2(sqrt(_S523) * detail_1.x + sqrt(_S524) * sum_2, _S523 * detail_1.y + _S524 * faded_2 * 0.21570000052452087f * 0.21570000052452087f);
    }
    else
    {
        patches_0 = detail_1;
    }
    float patch_0 = OceanFoamDissolve_0(min(share_9 / all_0, densest_0), patches_0);
    if(patch_0 <= 0.0f)
    {
        return 0.0f;
    }
    float _S525 = all_0 * densest_0;
    float _S526 = clamp(share_9 / _S525, 1.0f, 2.0f);
    float _S527 = 0.5f + 3.0f * drawn_2 * (1.0f - saturate(share_9 / _S525));
    octave_1 = 0U;
    bare_0 = 1.0f;
    [unroll]
    for(;;)
    {
        if(octave_1 < 2U)
        {
        }
        else
        {
            break;
        }
        float2 cells_1 = _S519 / float2(0.69999998807907104f, 0.25f)[octave_1];
        float noise_0 = abs(OceanFoamNoise_0(cells_1 + lerp(0.80000001192092896f, 0.30000001192092896f, drawn_2) * OceanFoamNoise_0(cells_1, 16U + octave_1, 0.80000001192092896f, timeSteps_3, timeRest_3), 40U + octave_1, 0.40000000596046448f, timeSteps_3, timeRest_3).x + 0.60000002384185791f * detail_1.x);
        float gradient_2 = 0.92000001668930054f / float2(0.69999998807907104f, 0.25f)[octave_1];
        float halfWidth_0 = 0.5f * widths_0[octave_1] * gradient_2 * _S526;
        float spread_1 = sqrt(_S527 * _S527 * halfWidth_0 * halfWidth_0 + 0.25f * footprint_1 * footprint_1 * gradient_2 * gradient_2);
        float bare_1 = bare_0 * (1.0f - saturate(lerp(threads_0[octave_1] * _S526, OceanNormalCdf_0((halfWidth_0 - noise_0) / spread_1) - OceanNormalCdf_0((- halfWidth_0 - noise_0) / spread_1), saturate(2.0f - 4.0f * footprint_1 / float2(0.69999998807907104f, 0.25f)[octave_1]))));
        octave_1 = octave_1 + 1U;
        bare_0 = bare_1;
    }
    return patch_0 * (1.0f - bare_0);
}

float OceanFoam_0(float2 place_5, float2 wind_1, float scale_3, float dense_0, float lace_0, float streaks_0, float footprint_2, uint timeSteps_4, float timeRest_4)
{
    bool _S528;
    if(dense_0 <= 0.0f)
    {
        _S528 = lace_0 <= 0.0f;
    }
    else
    {
        _S528 = false;
    }
    if(_S528)
    {
        _S528 = streaks_0 <= 0.0f;
    }
    else
    {
        _S528 = false;
    }
    if(_S528)
    {
        return 0.0f;
    }
    float2 at_10 = float2(dot(place_5, wind_1) / 1.5f, wind_1.x * place_5.y - wind_1.y * place_5.x) / scale_3;
    float _S529 = footprint_2 / scale_3;
    float2 detail_2 = OceanFoamDetail_0(at_10, _S529);
    float bare_2 = (1.0f - OceanFoamDissolve_0(dense_0, detail_2)) * (1.0f - 0.69999998807907104f * OceanLace_0(at_10, detail_2, lace_0, _S529, 0.0f, timeSteps_4, timeRest_4));
    float bare_3;
    if(streaks_0 > 0.0f)
    {
        bare_3 = bare_2 * (1.0f - 0.69999998807907104f * OceanLace_0(at_10, detail_2, streaks_0, _S529, 1.0f, timeSteps_4, timeRest_4));
    }
    else
    {
        bare_3 = bare_2;
    }
    return 1.0f - bare_3;
}

struct OceanPixel_0
{
    float3 normal_22;
    float roughness_7;
    float anisotropy_1;
    float2 along_3;
    float foam_0;
    float bubbles_0;
    float3 up_0;
};

bool OceanBreaks_0(uint _S530, int _S531, uint _S532)
{
    StructuredBuffer<OceanData_0 > _S533 = gSetModelInstances_gOceanData_0[_S530];
    bool _S534;
    if(_S532 < 3U)
    {
        _S534 = (_S533[_S531].bandLow_0[_S532]) < (_S533[_S531].whitecapWaveNumber_0);
    }
    else
    {
        _S534 = false;
    }
    return _S534;
}

uint OceanWhitecapCut_0(uint _S535, int _S536)
{
    StructuredBuffer<OceanData_0 > _S537 = gSetModelInstances_gOceanData_0[_S535];
    uint cascade_3 = 0U;
    for(;;)
    {
        if(cascade_3 < 3U)
        {
        }
        else
        {
            break;
        }
        bool _S538;
        if(OceanBreaks_0(_S535, _S536, cascade_3))
        {
            _S538 = (_S537[_S536].whitecapWaveNumber_0) < (_S537[_S536].bandHigh_0[cascade_3]);
        }
        else
        {
            _S538 = false;
        }
        if(_S538)
        {
            return cascade_3;
        }
        cascade_3 = cascade_3 + 1U;
    }
    return 4U;
}

OceanPixel_0 OceanPixelAt_0(float2 place_6)
{
    uint frameIndex_4 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S539 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float4 derivatives_1 = FirstTexCoordDerivatives_0(place_6) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0)));
    float4 _S540 = (float4)0.0f;
    float2 wind_2 = _S539[int(0)].wind_0.xy;
    float4 _S541 = _S539[int(0)].surface_0;
    float _S542 = _S539[int(0)].surface_0.z;
    float _S543 = _S539[int(0)].surface_0.w;
    float _S544 = wind_2.x;
    float _S545 = wind_2.y;
    float3 _S546 = 0.5f * _S542 * (1.0f - _S543) * float3(1.0f, 1.0f, 0.0f) + _S542 * _S543 * float3(_S544 * _S544, _S545 * _S545, _S544 * _S545);
    float2 _S547 = (float2)0.0f;
    float _S548 = OceanFoamDrawn_0(_S539[int(0)].wind_0.z);
    float2 _S549 = OceanFoamRagged_0(place_6);
    uint _S550 = 124U + _S539[int(0)].parity_0 * 4U;
    uint _S551 = OceanWhitecapCut_0(gPushConstants_0.frameIndex_0, int(0));
    uint cascade_4 = 0U;
    float4 slopes_3 = _S540;
    float dxz_3 = 0.0f;
    float3 covariance_2 = _S546;
    float4 slopesAcross_0 = _S540;
    float2 shorter_0 = _S547;
    float denseBare_0 = 1.0f;
    float laceBare_0 = 1.0f;
    float streaksBare_0 = 1.0f;
    float newBare_0 = 1.0f;
    float bubblesBare_0 = 1.0f;
    [unroll]
    for(;;)
    {
        if(cascade_4 < 4U)
        {
        }
        else
        {
            break;
        }
        float4 _S552 = _S539[int(0)].cascadeSizes_0;
        uint _S553 = cascade_4;
        float2 _S554 = place_6 / _S539[int(0)].cascadeSizes_0[cascade_4];
        float2 dx_1 = derivatives_1.xy / _S539[int(0)].cascadeSizes_0[cascade_4];
        float2 dy_1 = derivatives_1.zw / _S539[int(0)].cascadeSizes_0[cascade_4];
        float wide_0 = sqrt(max(dot(dx_1, dx_1), dot(dy_1, dy_1))) * 256.0f;
        float _S555 = saturate(wide_0 - 1.0f);
        float _S556 = saturate(2.0f - 2.0f * wide_0);
        OceanTiles_0 _S557 = OceanTilesAt_0(place_6, cascade_4, _S539[int(0)].cascadeSizes_0[cascade_4]);
        bool _S558 = OceanBreaks_0(frameIndex_4, int(0), cascade_4);
        float2 alongStill_0 = wind_2 * 0.0078125f;
        float2 acrossStill_0 = float2(- _S545, _S544) / 256.0f;
        float longer_0 = 1.0f + 5.0f * _S548;
        float2 _S559 = alongStill_0 * longer_0;
        float2 _S560 = acrossStill_0 / sqrt(longer_0);
        float2 _S561 = wind_2 * (0.62831854820251465f * _S539[int(0)].breakingSpeeds_0[cascade_4] * _S539[int(0)].breakingSpeeds_0[cascade_4] / (9.8100004196166992f * _S539[int(0)].cascadeSizes_0[cascade_4]));
        float2 _S562;
        if(_S558)
        {
            _S562 = _S549 + OceanFoamRaggedTexels_0(place_6, _S552[_S553] / 256.0f, cascade_4);
        }
        else
        {
            _S562 = _S549;
        }
        float2 _S563 = dx_1 * max(1.0f, 0.00390625f / max(length(dx_1), 9.999999960041972e-13f));
        float2 _S564 = dy_1 * max(1.0f, 0.00390625f / max(length(dy_1), 9.999999960041972e-13f));
        uint corner_5 = 0U;
        float4 slopes_4 = slopes_3;
        float dxz_4 = dxz_3;
        float3 covariance_3 = covariance_2;
        float4 slopesAcross_1 = slopesAcross_0;
        float2 shorter_1 = shorter_0;
        float dense_1 = 0.0f;
        float lace_1 = 0.0f;
        float streaks_1 = 0.0f;
        float newest_0 = 0.0f;
        float bubbles_1 = 0.0f;
        [unroll]
        for(;;)
        {
            if(corner_5 < 3U)
            {
            }
            else
            {
                break;
            }
            uint _S565 = corner_5;
            if((_S557.weights_0[corner_5]) <= 0.0f)
            {
                corner_5 = corner_5 + 1U;
                continue;
            }
            uint _S566 = _S550 + cascade_4;
            uint _S567 = corner_5;
            float2 _S568 = _S554 + _S557.offsets_0[corner_5];
            OceanPixelCopy_0 copy_1 = OceanPixelCopyAt_0(_S566, cascade_4, gSetGlobalSamplers_gSamplers_0[2U], _S568, dx_1, dy_1, _S555, _S556);
            float4 _S569 = _S557.weights_0[_S565] * copy_1.slopes_0;
            float tileDxz_0;
            float4 _S570 = OceanTileSlopes_0(copy_1.displacement_0.xyz, float2(_S557.gradientsX_0[corner_5], _S557.gradientsZ_0[corner_5]), tileDxz_0);
            float4 slopes_5 = slopes_4 + (_S569 + _S570);
            float dxz_5 = dxz_4 + (_S557.weights_0[_S565] * copy_1.dxz_0 + tileDxz_0);
            float _S571 = _S557.weights_0[_S565] * _S557.weights_0[_S565];
            float3 covariance_4 = covariance_3 + _S571 * copy_1.covariance_0;
            float4 slopesAcross_2 = slopesAcross_1 + _S557.weights_0[_S565] * copy_1.across_3;
            bool _S572;
            if(!_S558)
            {
                _S572 = true;
            }
            else
            {
                _S572 = cascade_4 == _S551;
            }
            bool _S573;
            if(_S572)
            {
                _S573 = (cascade_4 + 1U) < 4U;
            }
            else
            {
                _S573 = false;
            }
            float2 shorter_2;
            if(_S573)
            {
                float2 divergence_0 = float2(copy_1.slopes_0.z + copy_1.slopes_0.w, copy_1.displacement_0.w);
                if(_S558)
                {
                    float4 longer_1 = gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S568, dx_1, dy_1);
                    float _S574 = longer_1.x + longer_1.y;
                    float2 _S575 = divergence_0 - float2(_S574, longer_1.w);
                    divergence_0 = _S575;
                    divergence_0[int(1)] = divergence_0[int(1)] - 2.0f * _S574 * _S575.x;
                }
                shorter_2 = shorter_1 + float2(_S557.weights_0[_S565] * divergence_0.x, _S571 * max(divergence_0.y - divergence_0.x * divergence_0.x, 0.0f));
            }
            else
            {
                shorter_2 = shorter_1;
            }
            float dense_2;
            float lace_2;
            float streaks_2;
            float newest_1;
            float bubbles_2;
            if(_S558)
            {
                float2 at_11 = _S562 / _S552[_S553] + _S557.offsets_0[_S567];
                bool _S576 = cascade_4 == _S551;
                float4 blurred_0;
                if(_S576)
                {
                    blurred_0 = gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S563, _S564);
                }
                else
                {
                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[132U + cascade_4].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S563, _S564).zw, gSetGlobalTextures_gTextures_0[136U + cascade_4].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S563, _S564).w, gSetGlobalTextures_gTextures_0[_S566].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S563, _S564).w);
                }
                float divergence_1 = blurred_0.x + blurred_0.y;
                float _S577 = max(blurred_0.w - divergence_1 * divergence_1, 0.0f);
                float _S578 = _S539[int(0)].whitecapThreshold_0;
                float whitecap_0 = OceanWhitecaps_0(_S539[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S577);
                float3 beyond_1;
                if(_S576)
                {
                    beyond_1 = gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11 + _S561, _S563, _S564).xyz;
                }
                else
                {
                    float2 _S579 = at_11 + _S561;
                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[132U + cascade_4].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S579, _S563, _S564).zw, gSetGlobalTextures_gTextures_0[136U + cascade_4].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S579, _S563, _S564).w);
                }
                float front_0 = whitecap_0 * (1.0f - OceanWhitecaps_0(_S578, OceanJacobian_0(beyond_1), _S577));
                uint _S580 = 141U + cascade_4;
                float4 plain_0 = gSetGlobalTextures_gTextures_0[_S580].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1, dy_1);
                float fresh_0 = plain_0.z;
                float2 spread_2 = gSetGlobalTextures_gTextures_0[_S580].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + _S559 * 2.0f, dy_1 + _S560 * 2.0f).xy;
                float old_0 = gSetGlobalTextures_gTextures_0[_S580].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + _S559 * 6.0f, dy_1 + _S560 * 6.0f).w;
                float _S581 = plain_0.x - fresh_0;
                float _S582 = 1.0f - _S548;
                float wake_0 = fresh_0 + _S581 * _S582;
                float dense_3 = dense_1 + _S571 * (1.0f - (1.0f - (front_0 + 0.69999998807907104f * (whitecap_0 - front_0))) * (1.0f - 0.69999998807907104f * wake_0));
                float _S583 = spread_2.y;
                float lace_3 = lace_1 + _S571 * saturate(0.30000001192092896f * wake_0 + _S582 * (_S583 + old_0));
                float streaks_3 = streaks_1 + _S571 * saturate(_S548 * (_S581 + _S583 + old_0));
                float newest_2 = newest_0 + _S571 * max(whitecap_0, fresh_0);
                float _S584 = spread_2.x;
                if(_S548 > 0.0f)
                {
                    dense_2 = gSetGlobalTextures_gTextures_0[_S580].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                }
                else
                {
                    dense_2 = _S584;
                }
                float bubbles_3 = bubbles_1 + _S571 * max(whitecap_0 * whitecap_0, dense_2 * dense_2);
                dense_2 = dense_3;
                lace_2 = lace_3;
                streaks_2 = streaks_3;
                newest_1 = newest_2;
                bubbles_2 = bubbles_3;
            }
            else
            {
                dense_2 = dense_1;
                lace_2 = lace_1;
                streaks_2 = streaks_1;
                newest_1 = newest_0;
                bubbles_2 = bubbles_1;
            }
            slopes_4 = slopes_5;
            dxz_4 = dxz_5;
            covariance_3 = covariance_4;
            slopesAcross_1 = slopesAcross_2;
            shorter_1 = shorter_2;
            dense_1 = dense_2;
            lace_1 = lace_2;
            streaks_1 = streaks_2;
            newest_0 = newest_1;
            bubbles_1 = bubbles_2;
            corner_5 = corner_5 + 1U;
        }
        float denseBare_1 = denseBare_0 * (1.0f - dense_1);
        float laceBare_1 = laceBare_0 * (1.0f - lace_1);
        float streaksBare_1 = streaksBare_0 * (1.0f - streaks_1);
        float newBare_1 = newBare_0 * (1.0f - newest_0);
        float bubblesBare_1 = bubblesBare_0 * (1.0f - bubbles_1);
        cascade_4 = cascade_4 + 1U;
        slopes_3 = slopes_4;
        dxz_3 = dxz_4;
        covariance_2 = covariance_3;
        slopesAcross_0 = slopesAcross_1;
        shorter_0 = shorter_1;
        denseBare_0 = denseBare_1;
        laceBare_0 = laceBare_1;
        streaksBare_0 = streaksBare_1;
        newBare_0 = newBare_1;
        bubblesBare_0 = bubblesBare_1;
    }
    float2 _S585 = slopesAcross_0.xz;
    float2 _S586 = slopesAcross_0.yw;
    float3 covariance_5 = covariance_2 + float3(dot(_S585, _S585), dot(_S586, _S586), slopesAcross_0.x * slopesAcross_0.y + slopesAcross_0.z * slopesAcross_0.w) / 12.0f;
    OceanPixel_0 pixel_5;
    float _S587 = _S541.y;
    pixel_5.normal_22 = OceanSurfaceNormal_0(slopes_3, dxz_3, place_6, _S587);
    float4 lobe_0 = OceanLobe_0(covariance_5);
    pixel_5.roughness_7 = lobe_0.x;
    pixel_5.anisotropy_1 = lobe_0.y;
    pixel_5.along_3 = lobe_0.zw;
    float3 crests_1 = float3(4.0f * shorter_0.x, 16.0f * float2(shorter_0.y, _S539[int(0)].shorterDivergence_0));
    float lace_4 = 1.0f - laceBare_0;
    float streaks_4 = (1.0f - streaksBare_0) * newBare_0;
    float _S588 = OceanFoamGathered_0(lace_4, crests_1);
    float _S589 = OceanFoamGathered_0(streaks_4, crests_1);
    pixel_5.foam_0 = OceanFoam_0(place_6, wind_2, 6.2831854820251465f / (_S539[int(0)].whitecapWaveNumber_0 * 8.8000001907348633f), 1.0f - (1.0f - OceanFoamGathered_0(1.0f - denseBare_0, crests_1)) * (1.0f - max(_S588 - lace_4, 0.0f)) * (1.0f - max(_S589 - streaks_4, 0.0f)), min(lace_4, _S588), min(streaks_4, _S589), max(length(derivatives_1.xy), length(derivatives_1.zw)), _S539[int(0)].timeSteps_0, _S539[int(0)].timeRest_0);
    pixel_5.bubbles_0 = 1.0f - bubblesBare_0;
    pixel_5.up_0 = normalize(float3(place_6.x, _S587, place_6.y));
    return pixel_5;
}

float GroundChecker_0(float2 uv_5, float contrast_0)
{
    float4 d_6 = FirstTexCoordDerivatives_0(uv_5) * gPushConstants_0.metersPerUnit_0;
    float2 _S590 = uv_5 * gPushConstants_0.metersPerUnit_0;
    float2 width_2 = max(abs(d_6.xy), abs(d_6.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) + 9.9999997473787516e-05f;
    float2 _S591 = 0.5f * width_2;
    float2 wave_0 = 2.0f * (abs(frac((_S590 - _S591) * 0.5f) - 0.5f) - abs(frac((_S590 + _S591) * 0.5f) - 0.5f)) / width_2;
    return 1.0f + contrast_0 * wave_0.x * wave_0.y;
}

float4 SampleView_0(TextureView_0 view_16, float2 uv_6)
{
    return gSetGlobalTextures_gTextures_0[view_16.textureId_0].SampleBias(gSetGlobalSamplers_gSamplers_0[view_16.samplerId_0], uv_6, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0);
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

float3x3 TangentFrame_0(float3 normal_23, float3 alongU_0, float handedness_0, TextureView_0 view_18)
{
    float3 alongV_0 = - cross(normal_23, alongU_0) * float(sign(handedness_0));
    float _S592 = view_18.uTransform_0.x;
    float _S593 = view_18.vTransform_0.y;
    float _S594 = view_18.uTransform_0.y;
    float _S595 = view_18.vTransform_0.x;
    float det_0 = _S592 * _S593 - _S594 * _S595;
    float3 _S596;
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_2 = float(sign(det_0));
        float3 v_5 = normalize((alongV_0 * _S592 - alongU_0 * _S594) * s_2);
        _S596 = normalize((alongU_0 * _S593 - alongV_0 * _S595) * s_2);
        alongV_1 = v_5;
    }
    else
    {
        _S596 = alongU_0;
        alongV_1 = alongV_0;
    }
    return float3x3(_S596, alongV_1, normal_23);
}

struct SurfaceDerivatives_0
{
    float3 dp1_0;
    float3 dp2_0;
    float2 duv1_0;
    float2 duv2_0;
};

SurfaceDerivatives_0 SurfaceDerivativesAt_0(float3 position_20, TextureView_0 view_19, float4 texCoord01_5)
{
    float2 uv_7 = ViewTexCoord_0(view_19, texCoord01_5);
    SurfaceDerivatives_0 result_8;
    result_8.dp1_0 = ddx(position_20);
    result_8.dp2_0 = ddy(position_20);
    result_8.duv1_0 = ddx(uv_7);
    result_8.duv2_0 = ddy(uv_7);
    return result_8;
}

float3x3 CotangentFrame_0(float3 normal_24, float3 position_21, TextureView_0 view_20, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_7 = SurfaceDerivativesAt_0(position_21, view_20, texCoord01_6);
    float3 dp2perp_0 = cross(d_7.dp2_0, normal_24);
    float3 dp1perp_0 = cross(normal_24, d_7.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_7.duv1_0.x + dp1perp_0 * d_7.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_7.duv1_0.y + dp1perp_0 * d_7.duv2_0.y;
    float handedness_1;
    if((dot(cross(d_7.dp1_0, d_7.dp2_0), normal_24)) < 0.0f)
    {
        handedness_1 = -1.0f;
    }
    else
    {
        handedness_1 = 1.0f;
    }
    float invmax_0 = handedness_1 * rsqrt(max(max(dot(tangent_1, tangent_1), dot(bitangent_0, bitangent_0)), 9.99999968265522539e-21f));
    return float3x3(tangent_1 * invmax_0, bitangent_0 * invmax_0, normal_24);
}

float3 NormalFromMap_0(uint viewId_2, float scale_4, float3 normal_25, float4 tangent_2, float3 position_22, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);
    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {
        xy_0[int(1)] = - xy_0.y;
    }
    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_4, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S597 = tangent_2.xyz;
    float3 alongU_1 = _S597 - normal_25 * dot(normal_25, _S597);
    float _S598 = tangent_2.w;
    bool _S599;
    if((abs(_S598)) > 0.5f)
    {
        _S599 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S597, _S597));
    }
    else
    {
        _S599 = false;
    }
    if(_S599)
    {
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_25, normalize(alongU_1), _S598, normalView_1)));
    }
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_25, position_22, normalView_1, texCoord01_7)));
}

uint DebugView_0()
{
    uint _S600;
    if(Skipped_0(8U))
    {
        _S600 = 0U;
    }
    else
    {
        _S600 = gPushConstants_0.debugView_0;
    }
    return _S600;
}

float3 DebugIndexColor_0(uint index_8)
{
    uint hash_4 = index_8 * 747796405U + 2891336453U;
    uint hash_5 = ((hash_4 >> ((hash_4 >> 28U) + 4U)) ^ hash_4) * 277803737U;
    uint hash_6 = (hash_5 >> 22U) ^ hash_5;
    float3 color_9 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_6 & 255U), float((hash_6 >> 8U) & 255U), float((hash_6 >> 16U) & 255U)) / 255.0f);
    return color_9 * color_9;
}

bool DebugSurfaceValue_0(uint debugView_1, float3 baseColor_0, float3 normal_26, float3 geometryNormal_0, float roughness_8, float metallic_3, float occlusion_0, uint materialId_0, float2 texCoord_0, out float3 value_0)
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
            value_0 = pow(normal_26 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 3U:
        {
            value_0 = pow(geometryNormal_0 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 4U:
        {
            value_0 = (float3)pow(saturate(roughness_8), 2.2000000476837158f);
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

float3x3 SurfaceFrame_0(float3 normal_27, float4 tangent_3, float3 position_23, float4 texCoord01_8, TextureView_0 view_21, float faceSign_1)
{
    float3 _S601 = tangent_3.xyz;
    float3 alongU_2 = _S601 - normal_27 * dot(normal_27, _S601);
    float _S602 = tangent_3.w;
    bool _S603;
    if((abs(_S602)) > 0.5f)
    {
        _S603 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S601, _S601));
    }
    else
    {
        _S603 = false;
    }
    if(_S603)
    {
        float3x3 frame_2 = TangentFrame_0(normal_27, normalize(alongU_2), _S602, view_21);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_27);
    }
    return CotangentFrame_0(faceSign_1 * normal_27, position_23, view_21, texCoord01_8);
}

float IorToFresnel0_0(float transmittedIor_0, float incidentIor_0)
{
    float r_8 = (transmittedIor_0 - incidentIor_0) / (transmittedIor_0 + incidentIor_0);
    return r_8 * r_8;
}

float3 Fresnel0ToIor_0(float3 fresnel0_0)
{
    float3 root_1 = sqrt(fresnel0_0);
    return (1.0f + root_1) / (1.0f - root_1);
}

float3 IorToFresnel0_1(float3 transmittedIor_1, float incidentIor_1)
{
    float3 r_9 = (transmittedIor_1 - incidentIor_1) / (transmittedIor_1 + incidentIor_1);
    return r_9 * r_9;
}

float3 IridescenceSensitivity_0(float opd_0, float3 shift_0)
{
    float phase_0 = 6.2831854820251465f * opd_0 * 9.99999971718068537e-10f;
    float3 var_0 = float3(4.327799808e+09f, 9.304599552e+09f, 6.612100096e+09f);
    float3 xyz_0 = float3(5.48560003844900113e-13f, 4.42010008238832852e-13f, 5.24810013155518895e-13f) * sqrt(6.2831854820251465f * var_0) * cos(float3(1.681e+06f, 1.7953e+06f, 2.2084e+06f) * phase_0 + shift_0) * exp(- (phase_0 * phase_0) * var_0);
    xyz_0[int(0)] = xyz_0[int(0)] + 9.74699989231449238e-14f * sqrt(2.845152256e+10f) * cos(2.2399e+06f * phase_0 + shift_0.x) * exp(-4.528200192e+09f * phase_0 * phase_0);
    float3 _S604 = xyz_0 / 1.06850002623559703e-07f;
    xyz_0 = _S604;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S604), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S604), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S604));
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
    float3 _S605 = (float3)0.0f;
    float3 _S606 = (float3)0.99989998340606689f;
    float3 baseIor_0 = Fresnel0ToIor_0(clamp(baseF0_0, _S605, _S606));
    float3 r1_0 = IorToFresnel0_1(baseIor_0, ior_0);
    float3 r23_0 = r1_0 + (1.0f - r1_0) * pow(saturate(1.0f - cosTheta2_0), 5.0f);
    float _S607 = 2.0f * ior_0 * thickness_0 * cosTheta2_0;
    float3 _S608 = 3.1415927410125732f - phi12_0 + select(baseIor_0 < ior_0, (float3)3.1415927410125732f, _S605);
    float3 r123_0 = clamp(r12_0 * r23_0, (float3)9.9999997473787516e-06f, _S606);
    float3 _S609 = sqrt(r123_0);
    float3 rs_0 = t121_0 * t121_0 * r23_0 / (1.0f - r123_0);
    float3 _S610 = r12_0 + rs_0;
    float3 _S611 = rs_0 - t121_0;
    uint m_0 = 1U;
    float3 cm_0 = _S611;
    float3 result_9 = _S610;
    for(;;)
    {
        if(m_0 <= 2U)
        {
        }
        else
        {
            break;
        }
        float3 cm_1 = cm_0 * _S609;
        float _S612 = float(m_0);
        float3 result_10 = result_9 + cm_1 * 2.0f * IridescenceSensitivity_0(_S612 * _S607, _S612 * _S608);
        m_0 = m_0 + 1U;
        cm_0 = cm_1;
        result_9 = result_10;
    }
    return max(result_9, _S605);
}

float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{
    float3 _S613;
    if(attenuationDistance_0 > 0.0f)
    {
        _S613 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));
    }
    else
    {
        _S613 = (float3)1.0f;
    }
    return _S613;
}

float3 ScatterPosition_0(uint _S614, uint _S615, float2 _S616, float _S617)
{
    float4 position_24 = mul(gSetView_gViewData_0[_S614][_S615].inverseViewProjection_1, float4((_S616 + 0.5f - gSetView_gViewData_0[_S614][_S615].viewport_0.xy) / gSetView_gViewData_0[_S614][_S615].viewport_0.zw * 2.0f - 1.0f, _S617, 1.0f));
    return position_24.xyz / position_24.w;
}

float ScatterThickness_0(float2 pixel_6, uint viewId_3, float3 position_25)
{
    float depth_4 = gSetGlobalTextures_gTextures_0[8U].Load(int3(int2(pixel_6), int(0))).x;
    if(depth_4 <= 0.0f)
    {
        return -1.0f;
    }
    return distance(position_25, ScatterPosition_0(gPushConstants_0.frameIndex_0, viewId_3, floor(pixel_6), depth_4));
}

float SheenAlbedo_0(float cosine_2, float roughness_9)
{
    float2 at_12 = saturate(float2(cosine_2, roughness_9)) * 11.0f;
    uint2 _S618 = min(uint2(at_12), uint2(10U, 10U));
    float2 t_4 = at_12 - float2(_S618);
    uint _S619 = _S618.y;
    uint _S620 = _S618.x;
    uint _S621 = _S619 * 12U + _S620;
    float _S622 = t_4.x;
    uint _S623 = (_S619 + 1U) * 12U + _S620;
    return lerp(lerp(kSheenAlbedo_0[_S621], kSheenAlbedo_0[_S621 + 1U], _S622), lerp(kSheenAlbedo_0[_S623], kSheenAlbedo_0[_S623 + 1U], _S622), t_4.y);
}

bool ClusterLights_0(float3 position_26, out uint first_6, out uint count_4)
{
    uint frameIndex_5 = gPushConstants_0.frameIndex_0;
    uint viewId_4 = gShadingViewId_0;
    ClusterView_0 cluster_0 = gSetModelInstances_gClusterViews_0[gPushConstants_0.frameIndex_0].Load(gShadingViewId_0);
    first_6 = 0U;
    count_4 = gPushConstants_0.lightCount_0;
    if((cluster_0.enabled_0) == 0U)
    {
        return false;
    }
    float4 clip_15 = mul(gSetView_gViewData_0[frameIndex_5][viewId_4].viewProjection_1, float4(position_26, 1.0f));
    float2 tiles_1 = float2(16.0f, 9.0f);
    uint2 _S624 = uint2(clamp(floor((clip_15.xy / clip_15.w * 0.5f + 0.5f) * tiles_1), (float2)0.0f, tiles_1 - 1.0f));
    uint2 range_1 = gSetModelInstances_gClusters_0[frameIndex_5].Load(viewId_4 * 3456U + (uint(clamp(floor(log2(1.0f + max(dot(cluster_0.depthPlane_0.xyz, position_26) + cluster_0.depthPlane_0.w, 0.0f) * cluster_0.depthInverseUnit_0) * cluster_0.depthScale_0), 0.0f, 23.0f)) * 9U + _S624.y) * 16U + _S624.x);
    first_6 = range_1.x;
    count_4 = range_1.y;
    return true;
}

float LightFalloff_0(LightData_0 light_8, float3 position_27, out float3 toLight_5)
{
    float attenuation_2;
    if((light_8.type_0) == 0U)
    {
        toLight_5 = - light_8.direction_0.xyz;
        attenuation_2 = 1.0f;
    }
    else
    {
        float3 offset_4 = light_8.positionRange_0.xyz - position_27;
        float _S625 = max(dot(offset_4, offset_4), 9.99999993922529029e-09f);
        toLight_5 = offset_4 * rsqrt(_S625);
        float attenuation_3 = 1.0f / max(_S625 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S626 = light_8.positionRange_0.w;
        if(_S626 > 0.0f)
        {
            float ratio_1 = sqrt(_S625) / _S626;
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
        attenuation_2 = attenuation_2 * LightFog_0(light_8, position_27, toLight_5) * LightClouds_0(light_8, position_27, toLight_5);
    }
    else
    {
        attenuation_2 = 0.0f;
    }
    return attenuation_2;
}

int TracedShadowSlot_0(uint lightIndex_0)
{
    ShadowTraceData_0 _S627 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
    int _S628;
    if((_S627.lights_0.x) == lightIndex_0)
    {
        _S628 = int(0);
    }
    else
    {
        if((_S627.lights_0.y) == lightIndex_0)
        {
            _S628 = int(1);
        }
        else
        {
            if((_S627.lights_0.z) == lightIndex_0)
            {
                _S628 = int(2);
            }
            else
            {
                if((_S627.lights_0.w) == lightIndex_0)
                {
                    _S628 = int(3);
                }
                else
                {
                    _S628 = int(-1);
                }
            }
        }
    }
    return _S628;
}

struct ShadowMapPlace_0
{
    ShadowData_0 view_22;
    float2 uv_8;
    float depth_5;
};

uint PlaceInShadowMap_0(uint lightIndex_1, LightData_0 light_9, float3 position_28, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_7)
{
    float4x4 _S629 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S630 = (float4)0.0f;
    ShadowData_0 _S631 = { _S629, _S629, _S630, _S630, (uint4)0U };
    float2 _S632 = (float2)0.0f;
    place_7.view_22 = _S631;
    place_7.uv_8 = _S632;
    place_7.depth_5 = 0.0f;
    uint frameIndex_6 = gPushConstants_0.frameIndex_0;
    uint first_7 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_1);
    if(first_7 == 4294967295U)
    {
        return 1U;
    }
    bool _S633;
    uint viewIndex_0;
    if((light_9.type_0) == 1U)
    {
        float3 d_8 = position_28 - light_9.positionRange_0.xyz;
        float3 a_3 = abs(d_8);
        float _S634 = a_3.x;
        float _S635 = a_3.y;
        if(_S634 >= _S635)
        {
            _S633 = _S634 >= (a_3.z);
        }
        else
        {
            _S633 = false;
        }
        if(_S633)
        {
            if((d_8.x) >= 0.0f)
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
            if(_S635 >= (a_3.z))
            {
                if((d_8.y) >= 0.0f)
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
                if((d_8.z) >= 0.0f)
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
    float2 _S636 = 1.0f / atlasSize_0;
    uint _S637;
    if((light_9.type_0) == 0U)
    {
        _S637 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    }
    else
    {
        _S637 = 1U;
    }
    uint cascade_5 = 0U;
    for(;;)
    {
        if(cascade_5 < _S637)
        {
        }
        else
        {
            break;
        }
        ShadowData_0 shadow_2 = gSetModelInstances_gShadowViews_0[frameIndex_6].Load(viewIndex_0 + cascade_5);
        float texelSize_0 = shadow_2.params_0.x;
        float texelSize_1;
        if((shadow_2.params_0.y) > 0.0f)
        {
            texelSize_1 = texelSize_0 * length(position_28 - light_9.positionRange_0.xyz);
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
        float _S638 = min(abs(nDotL_1), 1.0f);
        float4 clip_16 = mul(shadow_2.viewProjection_0, float4(position_28 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S638 * _S638))), 1.0f));
        float _S639 = clip_16.w;
        if(_S639 <= 0.0f)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float3 ndc_1 = clip_16.xyz / _S639;
        float2 local_1 = ndc_1.xy * 0.5f + 0.5f;
        float2 _S640 = shadow_2.atlasRect_0.zw;
        float2 margin_0 = 2.5f * _S636 / _S640;
        if(any(local_1 < margin_0))
        {
            _S633 = true;
        }
        else
        {
            _S633 = any(local_1 > (1.0f - margin_0));
        }
        bool _S641;
        if(_S633)
        {
            _S641 = true;
        }
        else
        {
            _S641 = (ndc_1.z) < 0.0f;
        }
        if(_S641)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float _S642 = ndc_1.z;
        if(_S642 > 1.0f)
        {
            return 2U;
        }
        place_7.view_22 = shadow_2;
        place_7.uv_8 = shadow_2.atlasRect_0.xy + local_1 * _S640;
        place_7.depth_5 = _S642;
        return 0U;
    }
    return 1U;
}

float3 ShadowTransmittance_0(ShadowMapPlace_0 place_8, bool receives_0)
{
    float2 size_9;
    gSetGlobalTextures_gTextures_0[79U].GetDimensions(size_9[int(0)], size_9[int(1)]);
    bool _S643 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S644 = place_8.view_22.atlasRect_0.xy;
    float2 _S645 = _S644 * size_9;
    float2 _S646 = (_S644 + place_8.view_22.atlasRect_0.zw) * size_9 - 1.0f;
    float2 st_0 = place_8.uv_8 * size_9 - 0.5f;
    float2 base_0 = floor(st_0);
    float2 f_2 = st_0 - base_0;
    float2 inverse_1 = 1.0f - f_2;
    float2 _S647 = 3.0f * f_2;
    float2 _S648 = _S647 * f_2;
    float2 _S649 = _S648 * f_2;
    float2  _S650[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_2 * f_2 + _S649) / 6.0f, (1.0f + _S647 + _S648 - _S649) / 6.0f, f_2 * f_2 * f_2 / 6.0f };
    float3 _S651 = (float3)0.0f;
    int y_2 = int(0);
    float3 through_1 = _S651;
    for(;;)
    {
        if(y_2 < int(4))
        {
        }
        else
        {
            break;
        }
        int x_5 = int(0);
        for(;;)
        {
            if(x_5 < int(4))
            {
            }
            else
            {
                break;
            }
            float4 texel_1 = gSetGlobalTextures_gTextures_0[79U].Load(int3(int2(clamp(base_0 + float2(float(x_5 - int(1)), float(y_2 - int(1))), _S645, _S646)), int(0)));
            bool behind_3 = (place_8.depth_5) < (texel_1.w);
            float3 value_1;
            if(_S643)
            {
                float _S652;
                if(behind_3)
                {
                    _S652 = 0.0f;
                }
                else
                {
                    _S652 = 1.0f;
                }
                if(receives_0)
                {
                    value_1 = texel_1.xyz;
                }
                else
                {
                    value_1 = _S651;
                }
                value_1 = _S652 + value_1;
            }
            else
            {
                if(behind_3)
                {
                    value_1 = texel_1.xyz;
                }
                else
                {
                    value_1 = (float3)1.0f;
                }
            }
            float3 through_2 = through_1 + _S650[x_5].x * _S650[y_2].y * value_1;
            x_5 = x_5 + int(1);
            through_1 = through_2;
        }
        y_2 = y_2 + int(1);
    }
    return through_1;
}

float ShadowTexelSize_0(ShadowData_0 view_23, float toLightDistance_0)
{
    float _S653 = view_23.params_0.x;
    float _S654;
    if((view_23.params_0.y) > 0.0f)
    {
        _S654 = toLightDistance_0;
    }
    else
    {
        _S654 = 1.0f;
    }
    return _S653 * _S654;
}

float ShadowViewDistance_0(ShadowData_0 view_24, float depth_6)
{
    float n_4 = view_24.params_0.z;
    float f_3 = view_24.params_0.w;
    float _S655;
    if((view_24.params_0.y) > 0.0f)
    {
        _S655 = n_4 * f_3 / max(n_4 + depth_6 * (f_3 - n_4), 9.999999960041972e-13f);
    }
    else
    {
        _S655 = f_3 - depth_6 * (f_3 - n_4);
    }
    return _S655;
}

float ShadowPenumbraHalfWidth_0(LightData_0 light_10, float d_9, float s_3)
{
    float _S656;
    if((light_10.type_0) == 0U)
    {
        _S656 = d_9 * tan(light_10.size_0);
    }
    else
    {
        _S656 = light_10.size_0 * d_9 / max(s_3 - d_9, 0.0010000000474974513f);
    }
    return _S656;
}

float ShadowMapFilter_0(float2 uv_9, float depth_7)
{
    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S657 = 1.0f / atlasSize_1;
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
        int x_6 = int(-1);
        for(;;)
        {
            if(x_6 <= int(1))
            {
            }
            else
            {
                break;
            }
            float2 st_1 = (uv_9 + float2(float(x_6), float(y_3)) * _S657) * atlasSize_1 - 0.5f;
            float2 base_1 = floor(st_1);
            float2 f_4 = st_1 - base_1;
            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_1 + 1.0f) * _S657);
            float4 visible_0 = select(stored_0 <= depth_7, (float4)1.0f, (float4)0.0f);
            float _S658 = f_4.x;
            float lit_6 = lit_5 + lerp(lerp(visible_0.w, visible_0.z, _S658), lerp(visible_0.x, visible_0.y, _S658), f_4.y);
            x_6 = x_6 + int(1);
            lit_5 = lit_6;
        }
        y_3 = y_3 + int(1);
    }
    return lit_5 / 9.0f;
}

void ShadowBasis_0(float3 n_5, out float3 t_5, out float3 b_4)
{
    float _S659 = n_5.z;
    float s_4;
    if(_S659 >= 0.0f)
    {
        s_4 = 1.0f;
    }
    else
    {
        s_4 = -1.0f;
    }
    float a_4 = -1.0f / (s_4 + _S659);
    float _S660 = n_5.x;
    float _S661 = n_5.y;
    float c_1 = _S660 * _S661 * a_4;
    t_5 = float3(1.0f + s_4 * _S660 * _S660 * a_4, s_4 * c_1, - s_4 * _S660);
    b_4 = float3(c_1, s_4 + _S661 * _S661 * a_4, - _S661);
    return;
}

float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_9, float3 position_29, float3 normal_28, float texelSize_2)
{
    float3 t_6;
    float3 b_5;
    ShadowBasis_0(normal_28, t_6, b_5);
    float3  _S662[int(3)] = { position_29, position_29 + t_6 * texelSize_2, position_29 + b_5 * texelSize_2 };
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
        float4 clip_17 = mul(place_9.view_22.viewProjection_0, float4(_S662[i_1], 1.0f));
        float3 ndc_2 = clip_17.xyz / max(clip_17.w, 9.99999997475242708e-07f);
        projected_0[i_1] = float3(place_9.view_22.atlasRect_0.xy + (ndc_2.xy * 0.5f + 0.5f) * place_9.view_22.atlasRect_0.zw, ndc_2.z);
        i_1 = i_1 + 1U;
    }
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S663 = du_0.x;
    float _S664 = dv_0.y;
    float _S665 = du_0.y;
    float _S666 = dv_0.x;
    float determinant_0 = _S663 * _S664 - _S665 * _S666;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {
        return (float2)0.0f;
    }
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S664 - dzV_0 * _S665, dzV_0 * _S663 - dzU_0 * _S666) / determinant_0;
}

float ShadowMapSoft_0(ShadowMapPlace_0 place_10, LightData_0 light_11, float3 position_30, float3 geometryNormal_2)
{
    float toLightDistance_1;
    if((light_11.type_0) == 0U)
    {
        toLightDistance_1 = 1.0e+09f;
    }
    else
    {
        toLightDistance_1 = length(light_11.positionRange_0.xyz - position_30);
    }
    float texelSize_3 = ShadowTexelSize_0(place_10.view_22, toLightDistance_1);
    float widest_0 = ShadowPenumbraHalfWidth_0(light_11, max(ShadowViewDistance_0(place_10.view_22, place_10.depth_5) - place_10.view_22.params_0.z, 0.0f), toLightDistance_1) / texelSize_3;
    bool _S667;
    if((light_11.size_0) <= 0.0f)
    {
        _S667 = true;
    }
    else
    {
        _S667 = widest_0 < 1.5f;
    }
    if(_S667)
    {
        float _S668 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_5);
        return _S668;
    }
    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_2 = 1.0f / atlasSize_2;
    float2 _S669 = place_10.view_22.atlasRect_0.xy;
    float2 _S670 = _S669 + texel_2;
    float2 _S671 = _S669 + place_10.view_22.atlasRect_0.zw - texel_2;
    float2 gradient_3 = ShadowReceiverGradient_0(place_10, position_30, geometryNormal_2, texelSize_3);
    float _S672 = abs(dot(abs(gradient_3), texel_2)) * 2.0f + 9.9999997473787516e-06f;
    float _S673 = frac(52.982917785644531f * frac(dot(float2(gFragmentPixel_0), float2(0.067110560834407806f, 0.0058371499180793762f)))) * 6.2831854820251465f;
    float _S674 = min(widest_0, 16.0f);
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
        float _S675 = float(tapIt_1);
        float angle_3 = _S675 * 2.3999631404876709f;
        float2 uv_10 = clamp(place_10.uv_8 + _S674 * sqrt((_S675 + 0.5f) / 16.0f) * float2(cos(angle_3), sin(angle_3)) * texel_2, _S670, _S671);
        float stored_1 = gSetGlobalTextures_gTextures_0[11U].Load(int3(int2(uv_10 * atlasSize_2), int(0))).x;
        float plane_0 = place_10.depth_5 + dot(gradient_3, uv_10 - place_10.uv_8);
        if(stored_1 > (plane_0 + _S672))
        {
            float blockerCount_1 = blockerCount_0 + 1.0f;
            blockerSum_0 = blockerSum_0 + max(ShadowViewDistance_0(place_10.view_22, plane_0) - ShadowViewDistance_0(place_10.view_22, stored_1), 0.0f);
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
    float _S676 = min(ShadowPenumbraHalfWidth_0(light_11, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S676 < 1.5f)
    {
        float _S677 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_5);
        return _S677;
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
        float _S678 = float(tapIt_1);
        float angle_4 = _S678 * 2.3999631404876709f + _S673;
        float2 st_2 = clamp(place_10.uv_8 + _S676 * sqrt((_S678 + 0.5f) / 16.0f) * float2(cos(angle_4), sin(angle_4)) * texel_2, _S670, _S671) * atlasSize_2 - 0.5f;
        float2 base_2 = floor(st_2);
        float2 f_5 = st_2 - base_2;
        float2 corner_6 = (base_2 + 0.5f) * texel_2 - place_10.uv_8;
        float4 plane_1 = place_10.depth_5 + float4(dot(gradient_3, corner_6 + float2(0.0f, texel_2.y)), dot(gradient_3, corner_6 + texel_2), dot(gradient_3, corner_6 + float2(texel_2.x, 0.0f)), dot(gradient_3, corner_6));
        float4 stored_2 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_2 + 1.0f) * texel_2);
        float4 visible_1 = select(stored_2 <= (plane_1 + _S672), (float4)1.0f, (float4)0.0f);
        float _S679 = f_5.x;
        float lit_8 = lit_7 + lerp(lerp(visible_1.w, visible_1.z, _S679), lerp(visible_1.x, visible_1.y, _S679), f_5.y);
        tapIt_1 = tapIt_1 + 1U;
        lit_7 = lit_8;
    }
    return lit_7 / 16.0f;
}

float3 ShadowFactor_0(uint lightIndex_2, LightData_0 light_12, float3 position_31, float3 geometryNormal_3, float3 toLight_7)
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
    bool _S680 = slot_0 >= int(0);
    bool _S681;
    if(_S680)
    {
        _S681 = !transmittance_0;
    }
    else
    {
        _S681 = false;
    }
    if(_S681)
    {
        return (float3)gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];
    }
    ShadowMapPlace_0 place_11;
    uint _S682 = PlaceInShadowMap_0(lightIndex_2, light_12, position_31, geometryNormal_3, toLight_7, place_11);
    bool placed_0 = _S682 == 0U;
    if(placed_0)
    {
        _S681 = transmittance_0;
    }
    else
    {
        _S681 = false;
    }
    float3 tint_0;
    if(_S681)
    {
        tint_0 = ShadowTransmittance_0(place_11, !gShadingTransmissive_0);
    }
    else
    {
        tint_0 = (float3)1.0f;
    }
    if(_S680)
    {
        return gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0] * tint_0;
    }
    if(!placed_0)
    {
        return (float3)1.0f;
    }
    float _S683 = ShadowMapSoft_0(place_11, light_12, position_31, geometryNormal_3);
    return _S683 * tint_0;
}

float3 LightAttenuation_0(uint lightIndex_3, LightData_0 light_13, float3 position_32, float3 geometryNormal_4, out float3 toLight_8)
{
    float attenuation_4 = LightFalloff_0(light_13, position_32, toLight_8);
    if(attenuation_4 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 _S684 = ShadowFactor_0(lightIndex_3, light_13, position_32, geometryNormal_4, toLight_8);
    return attenuation_4 * _S684;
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
    float roughness_10;
    float occlusion_1;
    float3 normal_29;
    float clearcoat_1;
    float clearcoatRoughness_0;
    float3 clearcoatNormal_0;
    float3 sheenColor_0;
    float sheenRoughness_0;
    float3 transmitted_0;
    float anisotropy_2;
    float3 anisotropyT_0;
    float3 anisotropyB_0;
    float iridescence_1;
    float3 iridescenceFresnel_0;
    float diffuseTransmission_1;
    float3 diffuseTransmissionColor_0;
    float retroreflection_1;
    float3 geometryNormal_5;
    float sea_1;
    float3 seaUp_0;
    float seaFoam_0;
};

float3 ScatterLight_0(Surface_0 surface_3, float3 view_25, float3 position_33, float3 albedo_5, float3 throughVolume_0)
{
    float _S685 = max(dot(surface_3.normal_29, view_25), 9.9999997473787516e-05f);
    float _S686 = max(surface_3.sheenColor_0.x, max(surface_3.sheenColor_0.y, surface_3.sheenColor_0.z));
    float _S687 = 1.0f - _S686 * SheenAlbedo_0(_S685, surface_3.sheenRoughness_0);
    float3 _S688 = (surface_3.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_3.normal_29) * albedo_5 + EnvironmentIrradiance_0(int(0), - surface_3.normal_29) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_3.f0_4, surface_3.f90_3, surface_3.roughness_10, _S685)) * _S687;
    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S689 = ClusterLights_0(position_33, clusterFirst_0, clusterCount_0);
    uint clusterIt_0 = 0U;
    float3 result_11 = _S688;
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
        if(_S689)
        {
            lightIt_1 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_0 + clusterIt_0);
        }
        else
        {
            lightIt_1 = clusterIt_0;
        }
        LightData_0 light_14 = gSetModelInstances_gLights_0.Load(lightIt_1);
        float3 toLight_9;
        float3 attenuation_5 = LightAttenuation_0(lightIt_1, light_14, position_33, surface_3.geometryNormal_5, toLight_9);
        if(all(attenuation_5 <= 0.0f))
        {
            clusterIt_0 = clusterIt_0 + 1U;
            continue;
        }
        float nDotL_2 = dot(surface_3.normal_29, toLight_9);
        bool _S690 = nDotL_2 >= 0.0f;
        float3 lit_9;
        if(_S690)
        {
            lit_9 = nDotL_2 * albedo_5;
        }
        else
        {
            lit_9 = - nDotL_2 * throughVolume_0;
        }
        float3 _S691;
        if(_S690)
        {
            _S691 = toLight_9;
        }
        else
        {
            _S691 = toLight_9 - 2.0f * nDotL_2 * surface_3.normal_29;
        }
        float3 lit_10 = lit_9 * (1.0f - FresnelSchlick_0(surface_3.f0_4, surface_3.f90_3, saturate(dot(view_25, normalize(_S691 + view_25)))));
        float3 lit_11;
        if(_S686 > 0.0f)
        {
            lit_11 = lit_10 * min(_S687, 1.0f - _S686 * SheenAlbedo_0(abs(nDotL_2), surface_3.sheenRoughness_0));
        }
        else
        {
            lit_11 = lit_10;
        }
        result_11 = result_11 + lit_11 / 3.1415927410125732f * light_14.intensity_0.xyz * attenuation_5;
        clusterIt_0 = clusterIt_0 + 1U;
    }
    return result_11 * surface_3.diffuseTransmission_1 * surface_3.diffuseTransmissionColor_0;
}

bool ScatteredLight_0(float2 pixel_7, uint materialId_1, out float3 light_15)
{
    light_15 = (float3)0.0f;
    if((gPushConstants_0.scatter_0) == 0U)
    {
        return false;
    }
    float4 scattered_0 = gSetGlobalTextures_gTextures_0[7U].Load(int3(int2(pixel_7), int(0)));
    if((scattered_0.w) != float(materialId_1 + 1U))
    {
        return false;
    }
    light_15 = scattered_0.xyz;
    return true;
}

float ClearcoatFresnel_0(Surface_0 surface_4, float3 view_26)
{
    return surface_4.clearcoat_1 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, max(dot(surface_4.clearcoatNormal_0, view_26), 9.9999997473787516e-05f)).x;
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
    bool _S692 = (IsHelperLane());
    return _S692;
}

float OceanSeenSlope_0(float sigma_1, float steepness_0)
{
    float c_2 = steepness_0 / sigma_1;
    float cdf_0 = OceanNormalCdf_0(c_2);
    return sigma_1 * cdf_0 / (c_2 * cdf_0 + OceanNormalPdf_0(c_2));
}

float3 ReflectionNormal_0(Surface_0 surface_5, float3 view_27)
{
    if((surface_5.anisotropy_2) <= 0.0f)
    {
        return surface_5.normal_29;
    }
    if((surface_5.sea_1) > 0.0f)
    {
        float _S693 = surface_5.roughness_10;
        float _S694 = max(_S693 * _S693, 0.0010000000474974513f);
        float alphaT_0 = lerp(_S694, 1.0f, surface_5.anisotropy_2 * surface_5.anisotropy_2);
        float sigma_2 = sqrt(0.5f * max(alphaT_0 * alphaT_0 - _S694 * _S694, 0.0f));
        float along_4 = dot(surface_5.anisotropyT_0, view_27);
        float _S695 = abs(along_4);
        if((sigma_2 * _S695) < 9.99999997475242708e-07f)
        {
            return surface_5.normal_29;
        }
        return normalize(surface_5.normal_29 + float(sign(along_4)) * OceanSeenSlope_0(sigma_2, max(dot(surface_5.normal_29, view_27), 0.0f) / _S695) * surface_5.anisotropyT_0);
    }
    float bend_0 = 1.0f - surface_5.anisotropy_2 * (1.0f - surface_5.roughness_10);
    return normalize(lerp(cross(cross(surface_5.anisotropyB_0, view_27), surface_5.anisotropyB_0), surface_5.normal_29, (float3)(bend_0 * bend_0 * bend_0 * bend_0)));
}

float3 DominantDirection_0(float3 n_6, float3 r_10, float roughness_11)
{
    float a_5 = roughness_11 * roughness_11;
    float _S696 = 1.0f - a_5;
    return normalize(lerp(n_6, r_10, (float3)(_S696 * (sqrt(_S696) + a_5))));
}

float3 ClearcoatReflected_0(Surface_0 surface_6, float3 view_28, out float strength_1)
{
    strength_1 = surface_6.occlusion_1 * surface_6.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, surface_6.clearcoatRoughness_0, max(dot(surface_6.clearcoatNormal_0, view_28), 9.9999997473787516e-05f)).y;
    return DominantDirection_0(surface_6.clearcoatNormal_0, reflect(- view_28, surface_6.clearcoatNormal_0), surface_6.clearcoatRoughness_0);
}

float3 EnvironmentSpecular_0(Surface_0 surface_7, float3 view_29)
{
    return lerp(EnvironmentBrdf_0(surface_7.f0_4, surface_7.f90_3, surface_7.roughness_10, max(dot(surface_7.normal_29, view_29), 9.9999997473787516e-05f)), surface_7.iridescenceFresnel_0, (float3)surface_7.iridescence_1);
}

float TracedShare_0(float roughness_12)
{
    return 1.0f - smoothstep(0.15000000596046448f, 0.40000000596046448f, roughness_12);
}

float TracedShare_1(float roughness_13, float strength_2)
{
    return TracedShare_0(roughness_13) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_2);
}

void SharpReflections_0(Surface_0 surface_8, float3 view_30, out float3 base_3, out float baseShare_0, out float3 coat_0, out float coatShare_0)
{
    float3 reflectionNormal_0 = ReflectionNormal_0(surface_8, view_30);
    base_3 = DominantDirection_0(reflectionNormal_0, reflect(- view_30, reflectionNormal_0), surface_8.roughness_10);
    float coatStrength_0;
    float3 _S697 = ClearcoatReflected_0(surface_8, view_30, coatStrength_0);
    coat_0 = _S697;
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
    float _S698;
    if(traced_1)
    {
        _S698 = TracedShare_1(surface_8.roughness_10, dot(EnvironmentSpecular_0(surface_8, view_30), float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f)) * surface_8.occlusion_1);
    }
    else
    {
        _S698 = 0.0f;
    }
    baseShare_0 = _S698;
    if(traced_1)
    {
        traced_1 = (surface_8.clearcoat_1) > 0.0f;
    }
    else
    {
        traced_1 = false;
    }
    if(traced_1)
    {
        _S698 = TracedShare_1(surface_8.clearcoatRoughness_0, coatStrength_0);
    }
    else
    {
        _S698 = 0.0f;
    }
    coatShare_0 = _S698;
    return;
}

float3 TransmittedRay_0(float3 normal_30, float3 view_31, float ior_1)
{
    float3 _S699 = - view_31;
    float3 ray_2 = refract(_S699, normal_30, 1.0f / max(ior_1, 9.9999997473787516e-05f));
    float3 ray_3;
    if((dot(ray_2, ray_2)) == 0.0f)
    {
        ray_3 = _S699;
    }
    else
    {
        ray_3 = ray_2;
    }
    return normalize(ray_3);
}

bool TransmissionSolid_0(float thickness_2)
{
    bool _S700;
    if(thickness_2 > 0.0f)
    {
        _S700 = true;
    }
    else
    {
        _S700 = ((gPushConstants_0.traced_0) & 16U) != 0U;
    }
    return _S700;
}

uint TracedFrame_0()
{
    return (gPushConstants_0.traced_0) >> 19U;
}

float2 TracedRandom_0(uint2 pixel_8, uint index_9)
{
    float2 _S701 = float2(pixel_8);
    return frac(float2(frac(52.982917785644531f * frac(dot(_S701, float2(0.067110560834407806f, 0.0058371499180793762f)))), frac(52.982917785644531f * frac(dot(_S701 + 17.0f, float2(0.0058371499180793762f, 0.067110560834407806f))))) + float(index_9 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}

float3 TracedVisibleNormal_0(float3 view_32, float alpha_0, float2 u_0)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_32.x, alpha_0 * view_32.y, view_32.z));
    float _S702 = stretched_0.x;
    float _S703 = stretched_0.y;
    float lengthSquared_0 = _S702 * _S702 + _S703 * _S703;
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {
        t1_0 = float3(- _S703, _S702, 0.0f) * rsqrt(lengthSquared_0);
    }
    else
    {
        t1_0 = float3(1.0f, 0.0f, 0.0f);
    }
    float r_11 = sqrt(u_0.x);
    float phi_0 = 6.2831854820251465f * u_0.y;
    float p1_0 = r_11 * cos(phi_0);
    float s_5 = 0.5f * (1.0f + stretched_0.z);
    float _S704 = 1.0f - p1_0 * p1_0;
    float p2_0 = (1.0f - s_5) * sqrt(max(_S704, 0.0f)) + s_5 * (r_11 * sin(phi_0));
    float3 normal_31 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S704 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_31.x, alpha_0 * normal_31.y, max(normal_31.z, 9.99999997475242708e-07f)));
}

float3 TransmittedLobeRay_0(float3 normal_32, float3 view_33, float roughness_14, float ior_2, bool solid_0, uint sample_5)
{
    float3 sharp_0 = TransmittedRay_0(normal_32, view_33, ior_2);
    float _S705 = max(roughness_14 * roughness_14, 0.0010000000474974513f);
    float3 into_0;
    if((abs(normal_32.z)) < 0.99900001287460327f)
    {
        into_0 = cross(float3(0.0f, 0.0f, 1.0f), normal_32);
    }
    else
    {
        into_0 = cross(float3(1.0f, 0.0f, 0.0f), normal_32);
    }
    float3 tangent_4 = normalize(into_0);
    float3 bitangent_1 = cross(normal_32, tangent_4);
    float3 local_2 = normalize(float3(dot(view_33, tangent_4), dot(view_33, bitangent_1), max(dot(view_33, normal_32), 9.9999997473787516e-05f)));
    float2 u_1 = TracedRandom_0(gFragmentPixel_0, TracedFrame_0() * 3U + sample_5);
    u_1[int(0)] = u_1[int(0)] * 0.97000002861022949f;
    float3 h_1 = TracedVisibleNormal_0(local_2, _S705, u_1);
    float3 _S706 = - view_33;
    float3 into_1 = refract(_S706, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_32), 1.0f / max(ior_2, 9.9999997473787516e-05f));
    bool _S707;
    if((dot(into_1, into_1)) == 0.0f)
    {
        _S707 = true;
    }
    else
    {
        _S707 = (dot(into_1, normal_32)) >= 0.0f;
    }
    if(_S707)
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
    float3 through_3 = refract(into_2, normal_32, ior_2);
    if((dot(through_3, through_3)) == 0.0f)
    {
        into_0 = _S706;
    }
    else
    {
        into_0 = normalize(through_3);
    }
    return into_0;
}

float TransmittedTracedShare_0(float roughness_15, float ior_3)
{
    return TracedShare_0(roughness_15 * saturate(ior_3 * 2.0f - 2.0f));
}

float TransmittedInView_0(float3 _S708, uint _S709, uint _S710, out float2 _S711)
{
    float4 clip_18 = mul(gSetView_gViewData_0[_S709][_S710].viewProjection_1, float4(_S708, 1.0f));
    float _S712 = clip_18.w;
    float2 _S713;
    if(_S712 > 0.0f)
    {
        _S713 = clip_18.xy / _S712 * 0.5f + 0.5f;
    }
    else
    {
        _S713 = (float2)-1.0f;
    }
    _S711 = _S713;
    float2 _S714 = min(_S713, 1.0f - _S713);
    return saturate(min(_S714.x, _S714.y) / 0.05000000074505806f);
}

bool TransmittedTraced_0(float3 normal_33, float3 view_34, float3 position_34, float roughness_16, float ior_4, float thickness_3, uint viewId_5, uint sample_6, out float3 direction_20)
{
    float3 ray_4 = TransmittedRay_0(normal_33, view_34, ior_4);
    direction_20 = TransmittedLobeRay_0(normal_33, view_34, roughness_16, ior_4, TransmissionSolid_0(thickness_3), sample_6);
    float2 local_3;
    bool _S715;
    if(TracedRefractionsOn_0())
    {
        _S715 = !TracedGlossyHere_0();
    }
    else
    {
        _S715 = false;
    }
    if(_S715)
    {
        if((TransmittedTracedShare_0(roughness_16, ior_4)) > 0.0f)
        {
            _S715 = true;
        }
        else
        {
            _S715 = (TransmittedInView_0(position_34 + ray_4 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_3)) < 1.0f;
        }
    }
    else
    {
        _S715 = false;
    }
    return _S715;
}

struct TracedCone_0
{
    float width_3;
    float spread_3;
};

TracedCone_0 TracedPixelCone_0(float3 position_35)
{
    StructuredBuffer<ViewData_0 > _S716 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S717 = gShadingViewId_0;
    float4 clip_19 = mul(_S716[_S717].viewProjection_1, float4(position_35, 1.0f));
    float3 ndc_3 = clip_19.xyz / clip_19.w;
    float4 beside_2 = mul(_S716[_S717].inverseViewProjection_1, float4(ndc_3.x, ndc_3.y + 2.0f / max(_S716[_S717].viewport_0.w, 1.0f), ndc_3.z, 1.0f));
    TracedCone_0 cone_2;
    float _S718 = max(distance(beside_2.xyz / beside_2.w, position_35), 9.99999997475242708e-07f);
    cone_2.width_3 = _S718;
    cone_2.spread_3 = _S718 / max(distance(_S716[_S717].eyePosition_0.xyz, position_35), 9.99999997475242708e-07f);
    return cone_2;
}

float3 TracedAboveGeometry_0(float3 direction_21, float3 geometryNormal_6)
{
    float below_0 = dot(direction_21, geometryNormal_6) - 0.019999999552965164f;
    float3 _S719;
    if(below_0 < 0.0f)
    {
        _S719 = normalize(direction_21 - geometryNormal_6 * below_0);
    }
    else
    {
        _S719 = direction_21;
    }
    return _S719;
}

float GlassRounding_0(float3 position_36, float3 origin_13)
{
    float3 _S720 = max(abs(position_36), abs(origin_13));
    return 9.9999997473787516e-06f * max(max(_S720.x, max(_S720.y, _S720.z)), 1.0f);
}

uint GlassSurfaceCount_0()
{
    uint count_5 = ((gPushConstants_0.traced_0) >> 10U) & 15U;
    uint _S721;
    if(count_5 == 0U)
    {
        _S721 = 8U;
    }
    else
    {
        _S721 = min(count_5, 15U);
    }
    return _S721;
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
    float3 position_37;
    float3 geometryNormal_7;
    float3 normal_34;
    float3 view_35;
    float alpha_1;
    float push_0;
    float3 through_4;
    float3 direction_22;
    bool drawn_3;
};

TracedLobe_0 TracedLobeNone_0()
{
    TracedLobe_0 lobe_1;
    float3 _S722 = (float3)0.0f;
    lobe_1.position_37 = _S722;
    float3 _S723 = float3(0.0f, 0.0f, 1.0f);
    lobe_1.geometryNormal_7 = _S723;
    lobe_1.normal_34 = _S723;
    lobe_1.view_35 = _S723;
    lobe_1.alpha_1 = 1.0f;
    lobe_1.push_0 = 0.0f;
    lobe_1.through_4 = _S722;
    lobe_1.direction_22 = _S723;
    lobe_1.drawn_3 = false;
    return lobe_1;
}

static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;

struct TracedIndirectRequest_0
{
    bool wanted_0;
    float3 position_38;
    float3 normal_35;
    float3 direction_23;
    float roughness_17;
    float3 nearNormal_0;
    float nearBias_0;
    float width_4;
    float3 diffuse_1;
    float3 specular_1;
};

TracedIndirectRequest_0 TracedIndirectNone_0()
{
    float3 _S724 = (float3)0.0f;
    TracedIndirectRequest_0 request_0;
    request_0.wanted_0 = false;
    request_0.position_38 = _S724;
    request_0.normal_35 = _S724;
    request_0.direction_23 = _S724;
    request_0.roughness_17 = 0.0f;
    request_0.nearNormal_0 = _S724;
    request_0.nearBias_0 = 0.0f;
    request_0.width_4 = 0.0f;
    request_0.diffuse_1 = _S724;
    request_0.specular_1 = _S724;
    request_0.wanted_0 = false;
    return request_0;
}

bool GlassReflectionsOn_0()
{
    bool _S725;
    if(!Skipped_0(1024U))
    {
        _S725 = ((gPushConstants_0.traced_0) & 262144U) != 0U;
    }
    else
    {
        _S725 = false;
    }
    return _S725;
}

float TracedConeLevel_0(TextureView_0 view_36, float4  texCoords_0[int(3)], float worldArea_0, float width_5)
{
    float2 uv0_0 = ViewTexCoord_0(view_36, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_36, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_36, texCoords_0[int(2)]);
    float _S726 = uv0_0.x;
    float _S727 = uv0_0.y;
    float uvArea_0 = abs((uv1_1.x - _S726) * (uv2_0.y - _S727) - (uv2_0.x - _S726) * (uv1_1.y - _S727)) * 0.5f;
    uint textureWidth_0;
    uint textureHeight_0;
    uint levels_0;
    gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(view_36.textureId_0)].GetDimensions(0U, textureWidth_0, textureHeight_0, levels_0);
    return log2(max(width_5 * sqrt(uvArea_0 * float(textureWidth_0) * float(textureHeight_0) / max(worldArea_0, 9.999999960041972e-13f)), 1.0f)) + gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0;
}

float4 TracedSample_0(uint viewId_6, float4  texCoords_1[int(3)], float3 weights_2, float worldArea_1, float width_6)
{
    TextureView_0 view_37 = gSetMaterial_gTextureViews_0.Load(viewId_6);
    float2 _S728 = ViewTexCoord_0(view_37, texCoords_1[int(0)] * weights_2.x + texCoords_1[int(1)] * weights_2.y + texCoords_1[int(2)] * weights_2.z);
    float _S729 = TracedConeLevel_0(view_37, texCoords_1, worldArea_1, width_6);
    float4 _S730 = SampleViewLevel_0(view_37, _S728, _S729);
    return _S730;
}

uint ShadowHash_0(uint2 v_6)
{
    uint2 _S731 = v_6 * 1664525U + 1013904223U;
    uint2 _S732 = _S731;
    _S732[int(0)] = _S732[int(0)] + _S731.y * 1664525U;
    _S732[int(1)] = _S732[int(1)] + _S732.x * 1664525U;
    uint2 _S733 = _S732 ^ (_S732 >> 16U);
    _S732 = _S733;
    _S732[int(0)] = _S732[int(0)] + _S733.y * 1664525U;
    _S732[int(1)] = _S732[int(1)] + _S732.x * 1664525U;
    uint2 _S734 = _S732 ^ (_S732 >> 16U);
    _S732 = _S734;
    return (_S734.x) ^ (_S734.y);
}

struct EmitterRandom_0
{
    uint state_0;
};

EmitterRandom_0 EmitterRandomAt_0(uint2 place_12, uint seed_5)
{
    EmitterRandom_0 random_3;
    random_3.state_0 = ShadowHash_0(place_12 ^ uint2(seed_5 * 2654435769U, seed_5 * 2246822507U));
    return random_3;
}

float EmitterRandom_Next_0(inout EmitterRandom_0 this_0)
{
    uint _S735 = this_0.state_0 * 747796405U + 2891336453U;
    this_0.state_0 = _S735;
    uint word_1 = ((_S735 >> ((_S735 >> 28U) + 4U)) ^ _S735) * 277803737U;
    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}

float3 TracedLobeReflection_0(float3 normal_36, float3 view_38, float alpha_2, float2 u_2)
{
    float3 _S736;
    if((abs(normal_36.z)) < 0.99900001287460327f)
    {
        _S736 = cross(float3(0.0f, 0.0f, 1.0f), normal_36);
    }
    else
    {
        _S736 = cross(float3(1.0f, 0.0f, 0.0f), normal_36);
    }
    float3 tangent_5 = normalize(_S736);
    float3 bitangent_2 = cross(normal_36, tangent_5);
    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_38, tangent_5), dot(view_38, bitangent_2), max(dot(view_38, normal_36), 9.9999997473787516e-05f))), alpha_2, u_2);
    float3 _S737 = - view_38;
    float3 direction_24 = reflect(_S737, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_36);
    if((dot(direction_24, normal_36)) > 0.0f)
    {
        _S736 = direction_24;
    }
    else
    {
        _S736 = reflect(_S737, normal_36);
    }
    return _S736;
}

struct GlassPath_0
{
    float3 origin_14;
    float3 direction_25;
    float3 throughput_0;
    bool inside_2;
    float3 attenuationColor_2;
    float attenuationDistance_1;
};

bool TracedMirror_0(inout GlassPath_0 path_0, BvhHit_0 hit_13, uint bounce_3, float coneWidth_0, out TracedLobe_0 lobe_2)
{
    lobe_2 = TracedLobeNone_0();
    bool _S738;
    if(!BvhHitSomething_0(hit_13))
    {
        _S738 = true;
    }
    else
    {
        _S738 = hit_13.capped_0;
    }
    if(_S738)
    {
        _S738 = true;
    }
    else
    {
        if(!hit_13.frontFace_0)
        {
            _S738 = ((hit_13.flags_3) & 1U) == 0U;
        }
        else
        {
            _S738 = false;
        }
    }
    if(_S738)
    {
        return false;
    }
    uint _S739 = (hit_13.flags_3) >> 8U;
    float _S740 = gSetMaterial_gMaterialData_0[_S739].metallic_0;
    if((gSetMaterial_gMaterialData_0[_S739].metallic_0) < 0.5f)
    {
        _S738 = true;
    }
    else
    {
        _S738 = ((gSetMaterial_gMaterialData_0[_S739].flags_0) & 512U) != 0U;
    }
    if(_S738)
    {
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S741 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S742 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S743 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 2U));
    float _S744 = hit_13.barycentrics_0.x;
    float _S745 = hit_13.barycentrics_0.y;
    float _S746 = 1.0f - _S744 - _S745;
    float3 weights_3 = float3(_S746, _S744, _S745);
    float4  texCoords_2[int(3)] = { _S741.texCoord01_0, _S742.texCoord01_0, _S743.texCoord01_0 };
    float3  positions_0[int(3)];
    positions_0[int(0)] = _S741.position_0;
    positions_0[int(1)] = _S742.position_0;
    positions_0[int(2)] = _S743.position_0;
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
    float3 normal_37;
    if((hit_13.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_6 = gSetModelInstances_gModelInstances_0[gPushConstants_0.frameIndex_0].Load(hit_13.modelInstance_0);
        uint cornerIt_5 = 0U;
        for(;;)
        {
            if(cornerIt_5 < 3U)
            {
            }
            else
            {
                break;
            }
            positions_0[cornerIt_5] = mul(instance_6.modelTransform_0, float4(positions_0[cornerIt_5], 1.0f)).xyz;
            cornerIt_5 = cornerIt_5 + 1U;
        }
        float3 interpolated_0 = _S741.normal_1 * _S746 + _S742.normal_1 * _S744 + _S743.normal_1 * _S745;
        if((dot(interpolated_0, interpolated_0)) > 9.99999993922529029e-09f)
        {
            float3 placed_1 = normalize(mul(instance_6.inverseTransposeModelTransform_0, float4(interpolated_0, 0.0f)).xyz);
            if((dot(placed_1, geometryNormal_8)) < 0.0f)
            {
                normal_37 = - placed_1;
            }
            else
            {
                normal_37 = placed_1;
            }
        }
        else
        {
            normal_37 = geometryNormal_8;
        }
    }
    else
    {
        normal_37 = geometryNormal_8;
    }
    float worldArea_2 = length(cross(positions_0[int(1)] - positions_0[int(0)], positions_0[int(2)] - positions_0[int(0)])) * 0.5f;
    float roughness_18 = gSetMaterial_gMaterialData_0[_S739].roughness_0;
    uint _S747 = gSetMaterial_gMaterialData_0[_S739].flags_0;
    float metallic_4;
    float roughness_19;
    if(((gSetMaterial_gMaterialData_0[_S739].flags_0) & 32U) != 0U)
    {
        float4 _S748 = TracedSample_0(gSetMaterial_gMaterialData_0[_S739].metallicRoughnessView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        float2 sample_7 = _S748.xy;
        float roughness_20 = roughness_18 * sample_7.x;
        metallic_4 = _S740 * sample_7.y;
        roughness_19 = roughness_20;
    }
    else
    {
        metallic_4 = _S740;
        roughness_19 = roughness_18;
    }
    if(metallic_4 < 0.5f)
    {
        _S738 = true;
    }
    else
    {
        _S738 = roughness_19 > 0.44999998807907104f;
    }
    if(_S738)
    {
        return false;
    }
    float3 color_10 = (_S741.color_1.xyz * _S746 + _S742.color_1.xyz * _S744 + _S743.color_1.xyz * _S745) * gSetMaterial_gMaterialData_0[_S739].color_0.xyz;
    float3 color_11;
    if((_S747 & 1U) != 0U)
    {
        float4 _S749 = TracedSample_0(gSetMaterial_gMaterialData_0[_S739].baseColorView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        color_11 = color_10 * _S749.xyz;
    }
    else
    {
        color_11 = color_10;
    }
    float3 position_39 = path_0.origin_14 + path_0.direction_25 * hit_13.t_0;
    float3 specular_2 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_11, (float3)metallic_4), 1.0f, roughness_19, max(dot(normal_37, view_39), 9.9999997473787516e-05f));
    float _S750 = max(roughness_19 * roughness_19, 0.0010000000474974513f);
    EmitterRandom_0 random_4 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_3 * 40503U, 42319U), TracedFrame_0());
    float _S751 = EmitterRandom_Next_0(random_4);
    float _S752 = EmitterRandom_Next_0(random_4);
    float2 u_3 = float2(_S751, _S752);
    path_0.throughput_0 = path_0.throughput_0 * specular_2;
    path_0.direction_25 = TracedAboveGeometry_0(TracedLobeReflection_0(normal_37, view_39, _S750, u_3), geometryNormal_8);
    path_0.origin_14 = position_39 + geometryNormal_8 * max(9.9999997473787516e-05f * hit_13.t_0, 9.9999997473787516e-05f);
    lobe_2.position_37 = position_39;
    lobe_2.geometryNormal_7 = geometryNormal_8;
    lobe_2.normal_34 = normal_37;
    lobe_2.view_35 = view_39;
    lobe_2.alpha_1 = _S750;
    lobe_2.through_4 = path_0.throughput_0;
    lobe_2.direction_22 = path_0.direction_25;
    lobe_2.drawn_3 = true;
    return true;
}

float3 GlassPlacedNormal_0(float3 vertexNormal_0, BvhHit_0 glass_1, uint frameIndex_7)
{
    float3 normal_38;
    if((glass_1.normalInstance_0) != 4294967295U)
    {
        float3 normal_39 = normalize(mul(gSetModelInstances_gModelInstances_0[frameIndex_7].Load(glass_1.normalInstance_0).inverseTransposeModelTransform_0, float4(vertexNormal_0, 0.0f)).xyz);
        float _S753 = dot(normal_39, glass_1.normal_2);
        if(_S753 > 0.0f)
        {
            normal_38 = normal_39;
        }
        else
        {
            if(_S753 < 0.0f)
            {
                normal_38 = - normal_39;
            }
            else
            {
                normal_38 = glass_1.normal_2;
            }
        }
    }
    else
    {
        normal_38 = glass_1.normal_2;
    }
    if(all(isfinite(normal_38)))
    {
    }
    else
    {
        normal_38 = glass_1.normal_2;
    }
    return normal_38;
}

bool GlassFlat_0(float3  normals_0[int(3)], float3  positions_1[int(3)], out float radius_4)
{
    float3 a_6 = normalize(normals_0[int(0)]);
    float3 b_6 = normalize(normals_0[int(1)]);
    float3 c_3 = normalize(normals_0[int(2)]);
    radius_4 = 1.00000001504746622e+30f;
    if(!((min(dot(a_6, b_6), min(dot(b_6, c_3), dot(a_6, c_3)))) < 0.99996191263198853f))
    {
        return true;
    }
    radius_4 = 1.0f / max(max(length(a_6 - b_6) / max(length(positions_1[int(0)] - positions_1[int(1)]), 1.00000000317107685e-30f), max(length(b_6 - c_3) / max(length(positions_1[int(1)] - positions_1[int(2)]), 1.00000000317107685e-30f), length(a_6 - c_3) / max(length(positions_1[int(0)] - positions_1[int(2)]), 1.00000000317107685e-30f))), 1.00000000317107685e-30f);
    return false;
}

float GlassPlacedScale_0(BvhHit_0 glass_2, uint frameIndex_8)
{
    if((glass_2.normalInstance_0) == 4294967295U)
    {
        return 1.0f;
    }
    ModelInstance_0 _S754 = gSetModelInstances_gModelInstances_0[frameIndex_8].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S754.modelTransform_0[int(0)].xyz, _S754.modelTransform_0[int(1)].xyz, _S754.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}

struct GlassSurface_0
{
    float3 position_40;
    float3 normal_40;
    bool flat_0;
    float radius_5;
    uint normalInstance_1;
    MaterialData_0 material_0;
    float4 texCoord01_9;
    float3 vertexColor_0;
    float ior_5;
    float f0_5;
    float eps_0;
};

GlassSurface_0 GlassSurfaceAt_0(float3 origin_15, float3 direction_26, BvhHit_0 glass_3, uint frameIndex_9)
{
    GlassSurface_0 surface_9;
    surface_9.position_40 = origin_15 + direction_26 * glass_3.t_0;
    surface_9.material_0 = gSetMaterial_gMaterialData_0.Load((glass_3.flags_3) >> 8U);
    float3 _S755 = float3(1.0f - glass_3.barycentrics_0.x - glass_3.barycentrics_0.y, glass_3.barycentrics_0);
    surface_9.texCoord01_9 = (float4)0.0f;
    float3 _S756 = (float3)0.0f;
    float3  normals_1[int(3)];
    float3  positions_2[int(3)];
    surface_9.vertexColor_0 = _S756;
    uint cornerIt_6 = 0U;
    float3 vertexNormal_1 = _S756;
    for(;;)
    {
        if(cornerIt_6 < 3U)
        {
        }
        else
        {
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_7 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_3.firstIndex_0 + cornerIt_6));
        surface_9.texCoord01_9 = surface_9.texCoord01_9 + corner_7.texCoord01_0 * _S755[cornerIt_6];
        normals_1[cornerIt_6] = corner_7.normal_1;
        positions_2[cornerIt_6] = corner_7.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_7.normal_1 * _S755[cornerIt_6];
        surface_9.vertexColor_0 = surface_9.vertexColor_0 + corner_7.color_1.xyz * _S755[cornerIt_6];
        cornerIt_6 = cornerIt_6 + 1U;
        vertexNormal_1 = vertexNormal_2;
    }
    surface_9.normal_40 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_9);
    bool _S757 = GlassFlat_0(normals_1, positions_2, surface_9.radius_5);
    bool _S758;
    if(_S757)
    {
        _S758 = true;
    }
    else
    {
        _S758 = (glass_3.normalInstance_0) == 4294967295U;
    }
    surface_9.flat_0 = _S758;
    if(_S758)
    {
        surface_9.radius_5 = 1.00000001504746622e+30f;
    }
    else
    {
        surface_9.radius_5 = surface_9.radius_5 * GlassPlacedScale_0(glass_3, frameIndex_9);
    }
    surface_9.normalInstance_1 = glass_3.normalInstance_0;
    float _S759 = max(surface_9.material_0.specularColor_0.w, 1.0f);
    surface_9.ior_5 = _S759;
    float _S760 = (_S759 - 1.0f) / (_S759 + 1.0f);
    surface_9.f0_5 = _S760 * _S760;
    surface_9.eps_0 = GlassRounding_0(surface_9.position_40, origin_15);
    return surface_9;
}

bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_10, uint frameIndex_10, bool alongPath_0)
{
    if(path_1.inside_2)
    {
        if(alongPath_0)
        {
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_14, surface_10.position_40));
        }
        float3 refracted_0 = refract(path_1.direction_25, surface_10.normal_40, surface_10.ior_5);
        if((dot(refracted_0, refracted_0)) == 0.0f)
        {
            path_1.direction_25 = reflect(path_1.direction_25, surface_10.normal_40);
            path_1.origin_14 = surface_10.position_40 + surface_10.normal_40 * surface_10.eps_0;
            return true;
        }
        float3 refracted_1 = normalize(refracted_0);
        path_1.throughput_0 = path_1.throughput_0 * (1.0f - FresnelSchlick_0((float3)surface_10.f0_5, 1.0f, saturate(dot(refracted_1, - surface_10.normal_40))).x);
        path_1.direction_25 = refracted_1;
        path_1.origin_14 = surface_10.position_40 - surface_10.normal_40 * surface_10.eps_0;
        path_1.inside_2 = false;
        return true;
    }
    float3 color_12 = surface_10.material_0.color_0.xyz * surface_10.vertexColor_0;
    float3 color_13;
    if(((surface_10.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_10.material_0.baseColorView_0);
        float4 _S761 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_10.texCoord01_9), 0.0f);
        color_13 = color_12 * _S761.xyz;
    }
    else
    {
        color_13 = color_12;
    }
    float metallic_5;
    if(((surface_10.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_10.material_0.metallicRoughnessView_0);
        float4 _S762 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_10.texCoord01_9), 0.0f);
        metallic_5 = surface_10.material_0.metallic_0 * _S762.y;
    }
    else
    {
        metallic_5 = surface_10.material_0.metallic_0;
    }
    float transmission_1;
    if(((surface_10.material_0.flags_0) & 131072U) != 0U)
    {
        transmission_1 = surface_10.material_0.transmission_0.x;
    }
    else
    {
        transmission_1 = 0.0f;
    }
    if(((surface_10.material_0.flags_0) & 262144U) != 0U)
    {
        TextureView_0 textureView_2 = gSetMaterial_gTextureViews_0.Load(surface_10.material_0.transmissionView_0);
        float4 _S763 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_10.texCoord01_9), 0.0f);
        transmission_1 = transmission_1 * _S763.x;
    }
    float _S764 = 1.0f - FresnelSchlick_0((float3)surface_10.f0_5, 1.0f, saturate(dot(- path_1.direction_25, surface_10.normal_40))).x;
    float3 _S765 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_13 * _S764);
    path_1.throughput_0 = _S765;
    if(all(_S765 <= 0.0f))
    {
        return false;
    }
    float _S766 = surface_10.material_0.transmission_0.y;
    if(!TransmissionSolid_0(_S766))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S764;
        path_1.origin_14 = surface_10.position_40 + path_1.direction_25 * surface_10.eps_0;
        return true;
    }
    float thickness_4;
    if(((surface_10.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_10.material_0.thicknessView_0);
        float4 _S767 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_10.texCoord01_9), 0.0f);
        thickness_4 = _S766 * _S767.x;
    }
    else
    {
        thickness_4 = _S766;
    }
    if((surface_10.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S768 = gSetModelInstances_gModelInstances_0[frameIndex_10].Load(surface_10.normalInstance_1);
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S768.modelTransform_0[int(0)].xyz, _S768.modelTransform_0[int(1)].xyz, _S768.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
    }
    if(alongPath_0)
    {
        path_1.attenuationColor_2 = surface_10.material_0.attenuationColor_0.xyz;
        path_1.attenuationDistance_1 = surface_10.material_0.transmission_0.z;
    }
    else
    {
        path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(surface_10.material_0.attenuationColor_0.xyz, surface_10.material_0.transmission_0.z, thickness_4);
    }
    path_1.direction_25 = normalize(refract(path_1.direction_25, surface_10.normal_40, 1.0f / surface_10.ior_5));
    path_1.origin_14 = surface_10.position_40 - surface_10.normal_40 * surface_10.eps_0;
    path_1.inside_2 = true;
    return true;
}

float3 EmitterUnpackNormal_0(float packed_0)
{
    uint value_2 = uint(packed_0);
    float2 folded_0 = float2(float(value_2 & 2047U), float(value_2 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S769 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));
    float3 normal_41 = _S769;
    if((_S769.z) < 0.0f)
    {
        normal_41.xy = (1.0f - abs(normal_41.yx)) * select((normal_41.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(normal_41);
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

void FogVolumeAt_0(uint _S770, int _S771, float2 _S772, uint _S773, float _S774, out float3 _S775, out float _S776)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S777 = gSetModelInstances_gAerialPerspectiveData_0[_S770];
    _S775 = (float3)0.0f;
    _S776 = 1.0f;
    if((_S777[_S771].fogVolume_0) == 0U)
    {
        return;
    }
    uint _S778 = min(_S773, 3U);
    float4 _S779 = _S777[_S771].fogReach_0;
    if((_S777[_S771].fogReach_0[_S778]) <= 0.0f)
    {
        return;
    }
    uint3 volume_0 = _S777[_S771].fogVolumeSize_0.xyz;
    uint _S780 = volume_0.z;
    float2 _S781 = float2(volume_0.xy);
    float4 stored_3 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S772 * _S781, (float2)0.5f, _S781 - 0.5f), float(_S773 * _S780) + FogVolumeSlice_0(min(_S774, _S779[_S778]), _S779[_S778], _S780) + 0.5f) / float3(240.0f, 135.0f, 512.0f), 0.0f);
    _S775 = stored_3.xyz;
    _S776 = stored_3.w;
    return;
}

void AerialPerspectiveAt_0(uint _S782, int _S783, float2 _S784, uint _S785, float _S786, out float3 _S787, out float3 _S788)
{
    float _S789 = _S786 * gSetModelInstances_gAerialPerspectiveData_0[_S782][_S783].metersPerUnit_1;
    float3 uvw_1 = float3(saturate(_S784), (float(_S785 * 64U) + AerialPerspectiveSlice_0(_S789) + 0.5f) / 256.0f);
    _S787 = gSetGlobalTextures_gAerialPerspective_0[int(0)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_1, 0.0f).xyz;
    _S788 = gSetGlobalTextures_gAerialPerspective_0[int(1)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_1, 0.0f).xyz;
    float3 fogLight_1;
    float fogTransmittance_1;
    FogVolumeAt_0(_S782, _S783, _S784, _S785, _S789, fogLight_1, fogTransmittance_1);
    _S787 = fogLight_1 + fogTransmittance_1 * _S787;
    _S788 = _S788 * fogTransmittance_1;
    return;
}

bool TracedScreenSeen_0(float3 position_41, float3 normal_42, float3 direction_27, uint materialIndex_0, out float3 radiance_11)
{
    float3 _S790 = (float3)0.0f;
    radiance_11 = _S790;
    StructuredBuffer<ViewData_0 > _S791 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S792 = gShadingViewId_0;
    uint _S793 = gSetMaterial_gMaterialData_0[materialIndex_0].flags_0;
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
    if((_S793 & 544U) != 0U)
    {
        alpha_3 = 0.0f;
    }
    else
    {
        alpha_3 = gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0 * gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0;
    }
    float _S794;
    if(metal_0)
    {
        _S794 = 0.035000000149011612f;
    }
    else
    {
        _S794 = 0.51999998092651367f;
    }
    float3 _S795 = _S791[_S792].eyePosition_0.xyz;
    if((dot(direction_27, normalize(position_41 - _S795))) < (cos(max(alpha_3, _S794))))
    {
        return false;
    }
    float4 clip_20 = mul(_S791[_S792].viewProjection_1, float4(position_41, 1.0f));
    float _S796 = clip_20.w;
    if(_S796 <= 0.0f)
    {
        return false;
    }
    float2 local_4 = clip_20.xy / _S796 * 0.5f + 0.5f;
    float2 _S797 = _S791[_S792].viewport_0.zw;
    float2 _S798 = _S791[_S792].viewport_0.xy;
    float2 at_13 = local_4 * _S797 + _S798;
    if(any(at_13 < _S798))
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = any(at_13 >= (_S798 + _S797));
    }
    if(metal_0)
    {
        return false;
    }
    int3 texel_3 = int3(int2(at_13), int(0));
    float2 seen_5 = gSetGlobalTextures_gTextures_0[112U].Load(texel_3).xy;
    float expected_0 = distance(_S795, position_41);
    float _S799 = seen_5.x;
    if(_S799 < 0.0f)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (abs(_S799 - expected_0)) > (0.0099999997764825821f * expected_0);
    }
    if(metal_0)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (dot(EmitterUnpackNormal_0(seen_5.y), normal_42)) < 0.89999997615814209f;
    }
    if(metal_0)
    {
        return false;
    }
    float4 copied_0 = gSetGlobalTextures_gTextures_0[13U].Load(texel_3);
    radiance_11 = TransmissionDecompress_0(copied_0.xyz, _S791[_S792].exposure_1);
    uint _S800 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        float3 airLight_1;
        float3 airTransmittance_0;
        AerialPerspectiveAt_0(_S800, int(0), local_4, gShadingViewId_0, expected_0, airLight_1, airTransmittance_0);
        radiance_11 = max(radiance_11 - copied_0.w * airLight_1, _S790) / max(airTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    return true;
}

void SurfaceUnderSpecular_0(inout Surface_0 surface_11, float3 specular_3)
{
    float3 _S801 = 1.0f - specular_3;
    surface_11.diffuseColor_0 = surface_11.diffuseColor_0 * _S801;
    surface_11.diffuseTransmissionColor_0 = surface_11.diffuseTransmissionColor_0 * _S801;
    return;
}

static float3 gTracedHitPoint_0;

uint3 GiLevelVoxels_0(uint3 size_10, uint level_7)
{
    return max((size_10 + (1U << level_7) - 1U) >> level_7, uint3((int3)int(1)));
}

uint3 GiLevelSize_0(GiData_0 gi_16, uint level_8)
{
    return GiLevelVoxels_0(gi_16.volumeSize_0.xyz, level_8);
}

uint2 TracedLightRange_0(float3 position_42, out bool cells_2)
{
    uint frameIndex_11 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_17 = GiClip_0(0U);
    bool _S802 = (gi_17.enabled_1) != 0U;
    cells_2 = _S802;
    if(!_S802)
    {
        return uint2(0U, gPushConstants_0.lightCount_0);
    }
    uint clipIt_4 = 0U;
    for(;;)
    {
        uint _S803 = clipIt_4 + 1U;
        if(_S803 < (gi_17.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_4);
        if(all((abs(position_42 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_4 = _S803;
    }
    GiData_0 gi_18 = GiClip_0(clipIt_4);
    float3 _S804 = float3(GiLevelSize_0(gi_18, 0U));
    uint3 _S805 = min(uint3(clamp((position_42 - gi_18.volumeOrigin_0.xyz) / gi_18.volumeOrigin_0.w, (float3)0.0f, _S804 - 0.0010000000474974513f) / _S804 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_11].Load(gi_18.lightCellFirst_0 + (_S805.z * 16U + _S805.y) * 16U + _S805.x);
}

float ShadowOccluder_0(float3 origin_16, float3 direction_28, float tmax_7, bool moving_4)
{
    BvhHit_0 _S806 = BvhTraceScene_0(origin_16, direction_28, tmax_7, true, moving_4);
    float _S807;
    if(BvhHitSomething_0(_S806))
    {
        _S807 = _S806.t_0;
    }
    else
    {
        _S807 = -1.0f;
    }
    return _S807;
}

float DistributionGgxAnisotropic_0(float nDotH_0, float tDotH_0, float bDotH_0, float alphaT_1, float alphaB_0)
{
    float a2_0 = alphaT_1 * alphaB_0;
    float3 f_6 = float3(alphaB_0 * tDotH_0, alphaT_1 * bDotH_0, a2_0 * nDotH_0);
    float w2_1 = a2_0 / dot(f_6, f_6);
    return a2_0 * w2_1 * w2_1 / 3.1415927410125732f;
}

float VisibilityGgxAnisotropic_0(float nDotL_3, float nDotV_2, float tDotV_0, float bDotV_0, float tDotL_0, float bDotL_0, float alphaT_2, float alphaB_1)
{
    float sum_3 = nDotL_3 * length(float3(alphaT_2 * tDotV_0, alphaB_1 * bDotV_0, nDotV_2)) + nDotV_2 * length(float3(alphaT_2 * tDotL_0, alphaB_1 * bDotL_0, nDotL_3));
    float _S808;
    if(sum_3 > 0.0f)
    {
        _S808 = 0.5f / sum_3;
    }
    else
    {
        _S808 = 0.0f;
    }
    return _S808;
}

float DistributionGgx_0(float nDotH_1, float alpha_4)
{
    float alpha2_0 = alpha_4 * alpha_4;
    float d_10 = nDotH_1 * nDotH_1 * (alpha2_0 - 1.0f) + 1.0f;
    return alpha2_0 / (3.1415927410125732f * d_10 * d_10);
}

float VisibilitySmithGgxCorrelated_0(float nDotL_4, float nDotV_3, float alpha_5)
{
    float alpha2_1 = alpha_5 * alpha_5;
    float _S809 = 1.0f - alpha2_1;
    float sum_4 = nDotL_4 * sqrt(nDotV_3 * nDotV_3 * _S809 + alpha2_1) + nDotV_3 * sqrt(nDotL_4 * nDotL_4 * _S809 + alpha2_1);
    float _S810;
    if(sum_4 > 0.0f)
    {
        _S810 = 0.5f / sum_4;
    }
    else
    {
        _S810 = 0.0f;
    }
    return _S810;
}

float3 BaseLobe_0(Surface_0 surface_12, float3 view_40, float3 toLight_10, float nDotL_5)
{
    float _S811 = surface_12.roughness_10;
    float _S812 = max(_S811 * _S811, 0.0010000000474974513f);
    float _S813 = max(dot(surface_12.normal_29, view_40), 9.9999997473787516e-05f);
    float3 halfway_0 = normalize(toLight_10 + view_40);
    float nDotH_2 = saturate(dot(surface_12.normal_29, halfway_0));
    float3 fresnel_0 = lerp(FresnelSchlick_0(surface_12.f0_4, surface_12.f90_3, saturate(dot(view_40, halfway_0))), surface_12.iridescenceFresnel_0, (float3)surface_12.iridescence_1);
    float3 diffuse_2 = (1.0f - surface_12.diffuseTransmission_1) * (1.0f - surface_12.sea_1) * surface_12.diffuseColor_0 / 3.1415927410125732f;
    float3 specular_4;
    if((surface_12.anisotropy_2) > 0.0f)
    {
        float alphaT_3 = lerp(_S812, 1.0f, surface_12.anisotropy_2 * surface_12.anisotropy_2);
        specular_4 = fresnel_0 * DistributionGgxAnisotropic_0(nDotH_2, dot(surface_12.anisotropyT_0, halfway_0), dot(surface_12.anisotropyB_0, halfway_0), alphaT_3, _S812) * VisibilityGgxAnisotropic_0(nDotL_5, _S813, dot(surface_12.anisotropyT_0, view_40), dot(surface_12.anisotropyB_0, view_40), dot(surface_12.anisotropyT_0, toLight_10), dot(surface_12.anisotropyB_0, toLight_10), alphaT_3, _S812);
    }
    else
    {
        specular_4 = fresnel_0 * DistributionGgx_0(nDotH_2, _S812) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S813, _S812);
    }
    return diffuse_2 + specular_4 * SpecularEnergyCompensation_0(surface_12.f0_4, EnvironmentBrdfTerms_0(surface_12.roughness_10, _S813));
}

bool EmitterCausticsTraced_0()
{
    return (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).causticPhotonCount_0) > 0U;
}

float3 EmitterCausticsAt_0(int2 pixel_9)
{
    if(!EmitterCausticsTraced_0())
    {
        return (float3)0.0f;
    }
    return gSetGlobalTextures_gTextures_0[106U].Load(int3(pixel_9, int(0))).xyz;
}

float3 TracedEmitterSeen_0(float3 position_43, float3 normal_43, out bool hidden_3)
{
    hidden_3 = false;
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    StructuredBuffer<ViewData_0 > _S814 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S815 = gShadingViewId_0;
    float4 clip_21 = mul(_S814[_S815].viewProjection_1, float4(position_43, 1.0f));
    float _S816 = clip_21.w;
    if(_S816 <= 0.0f)
    {
        return (float3)-1.0f;
    }
    float2 _S817 = _S814[_S815].viewport_0.zw;
    float2 _S818 = _S814[_S815].viewport_0.xy;
    float2 at_14 = (clip_21.xy / _S816 * 0.5f + 0.5f) * _S817 + _S818;
    bool _S819;
    if(any(at_14 < _S818))
    {
        _S819 = true;
    }
    else
    {
        _S819 = any(at_14 >= (_S818 + _S817));
    }
    if(_S819)
    {
        return (float3)-1.0f;
    }
    int2 _S820 = int2(at_14);
    uint current_0 = (data_0.frame_0) & 1U;
    int3 _S821 = int3(_S820, int(0));
    float2 seen_6 = gSetGlobalTextures_gTextures_0[69U + current_0].Load(_S821).xy;
    float expected_1 = distance(_S814[_S815].eyePosition_0.xyz, position_43);
    float _S822 = seen_6.x;
    if(_S822 < 0.0f)
    {
        _S819 = true;
    }
    else
    {
        _S819 = (abs(_S822 - expected_1)) > (0.0099999997764825821f * expected_1);
    }
    if(_S819)
    {
        _S819 = true;
    }
    else
    {
        _S819 = (dot(EmitterUnpackNormal_0(seen_6.y), normal_43)) < 0.89999997615814209f;
    }
    hidden_3 = _S819;
    if(_S819)
    {
        return (float3)-1.0f;
    }
    float4 light_16 = gSetGlobalTextures_gTextures_0[46U + current_0].Load(_S821);
    float3 _S823;
    if((light_16.w) >= 0.0f)
    {
        _S823 = light_16.xyz + EmitterCausticsAt_0(_S820);
    }
    else
    {
        _S823 = (float3)-1.0f;
    }
    return _S823;
}

bool GiKeptInside_0(uint2 kept_9)
{
    return ((kept_9.y) & 16777215U) == 16777215U;
}

float3 TracedEmitterKeptIn_0(GiClipView_0 clip_22, bool moves_1, float3 position_44, float3 normal_44, float3 geometryNormal_9, out float weights_4)
{
    uint3 _S824 = clip_22.volumeSize_1.xyz;
    float3 along_5 = abs(geometryNormal_9);
    float _S825 = along_5.x;
    float _S826 = along_5.y;
    bool _S827;
    if(_S825 >= _S826)
    {
        _S827 = _S825 >= (along_5.z);
    }
    else
    {
        _S827 = false;
    }
    int _S828 = int(_S827);
    if(_S826 > _S825)
    {
        _S827 = _S826 >= (along_5.z);
    }
    else
    {
        _S827 = false;
    }
    int _S829 = int(_S827);
    float _S830 = along_5.z;
    if(_S830 > _S825)
    {
        _S827 = _S830 > _S826;
    }
    else
    {
        _S827 = false;
    }
    int _S831 = int(_S827);
    int3 axis_3 = int3(_S828, _S829, _S831);
    int3 _S832 = axis_3 * sign(geometryNormal_9);
    int3 acrossA_0;
    if(_S828 != int(0))
    {
        acrossA_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossA_0 = int3(int(1), int(0), int(0));
    }
    int3 acrossB_0;
    if(_S831 != int(0))
    {
        acrossB_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossB_0 = int3(int(0), int(0), int(1));
    }
    float3 coordinate_9 = (position_44 - clip_22.volumeOrigin_1.xyz) / clip_22.volumeOrigin_1.w - geometryNormal_9 * 0.05000000074505806f;
    float3 tap_3 = coordinate_9 - 0.5f;
    float3 _S833 = floor(tap_3);
    int3 _S834 = int3(_S833) * (int(1) - axis_3) + int3(floor(coordinate_9)) * axis_3;
    float3 _S835 = tap_3 - _S833;
    float _S836 = dot(_S835, float3(acrossA_0));
    float _S837 = dot(_S835, float3(acrossB_0));
    float3 _S838 = (float3)0.0f;
    weights_4 = 0.0f;
    uint columnIt_0 = 0U;
    float3 light_17 = _S838;
    for(;;)
    {
        if(columnIt_0 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S839 = columnIt_0 & 1U;
        float _S840;
        if(_S839 != 0U)
        {
            _S840 = _S836;
        }
        else
        {
            _S840 = 1.0f - _S836;
        }
        float _S841;
        if((columnIt_0 & 2U) != 0U)
        {
            _S841 = _S837;
        }
        else
        {
            _S841 = 1.0f - _S837;
        }
        float weight_5 = _S840 * _S841;
        float3 light_18;
        if(weight_5 <= 0.0f)
        {
            light_18 = light_17;
            columnIt_0 = columnIt_0 + 1U;
            light_17 = light_18;
            continue;
        }
        int3 _S842 = _S834 + acrossA_0 * int(_S839) + acrossB_0 * int(columnIt_0 >> int(1));
        uint tryIt_0 = 0U;
        int3 at_15 = _S842;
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
            if(any(at_15 < int(0)))
            {
                _S827 = true;
            }
            else
            {
                _S827 = any(at_15 >= int3(_S824));
            }
            if(_S827)
            {
                int3 at_16 = at_15 + _S832;
                tryIt_0 = tryIt_0 + 1U;
                at_15 = at_16;
                continue;
            }
            uint index_10 = clip_22.voxelFirst_1 + GiVoxelIndex_0(uint3(at_15), _S824);
            GiVoxel_0 voxel_17 = gSetModelInstances_gGiVoxels_0[index_10];
            bool _S843;
            if(((gSetModelInstances_gGiVoxels_0[index_10].albedo_0) >> int(24)) == 0U)
            {
                _S843 = true;
            }
            else
            {
                _S843 = (dot(GiVoxelNormal_0(voxel_17.normal_0), geometryNormal_9)) < 0.5f;
            }
            if(_S843)
            {
                int3 at_16 = at_15 + _S832;
                tryIt_0 = tryIt_0 + 1U;
                at_15 = at_16;
                continue;
            }
            bool still_0;
            if(moves_1)
            {
                GiVoxel_0 kept_10 = gSetModelInstances_gGiStaticVoxels_0[index_10];
                if((gSetModelInstances_gGiStaticVoxels_0[index_10].albedo_0) == (voxel_17.albedo_0))
                {
                    still_0 = (kept_10.normal_0) == (voxel_17.normal_0);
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
            uint2 kept_11 = gSetModelInstances_gGiKept_0[index_10];
            bool _S844;
            if(still_0)
            {
                _S844 = !GiKeptInside_0(kept_11);
            }
            else
            {
                _S844 = false;
            }
            if(_S844)
            {
                float3 light_19 = light_17 + weight_5 * GiKeptIrradiance_0(kept_11, normal_44);
                weights_4 = weights_4 + weight_5;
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
    if(weights_4 > 0.0f)
    {
        light_17 = light_17 / (weights_4 * 3.1415927410125732f);
    }
    else
    {
        light_17 = _S838;
    }
    return light_17;
}

float3 TracedEmitterKept_0(float3 position_45, float3 normal_45, float3 geometryNormal_10, out bool found_3)
{
    found_3 = false;
    GiData_0 gi_19 = GiClip_0(0U);
    if((gi_19.enabled_1) == 0U)
    {
        return (float3)0.0f;
    }
    bool _S845 = (gi_19.moving_0) != 0U;
    float3 _S846 = (float3)0.0f;
    uint clipIt_5 = 0U;
    float remaining_2 = 1.0f;
    float3 light_20 = _S846;
    float covered_2 = 0.0f;
    for(;;)
    {
        bool _S847;
        if(clipIt_5 < (gi_19.clipCount_0))
        {
            _S847 = remaining_2 > 0.0f;
        }
        else
        {
            _S847 = false;
        }
        if(_S847)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_23 = GiClipViewAt_0(clipIt_5);
        float weight_6 = GiClipWeight_0(clip_23, position_45);
        if(weight_6 <= 0.0f)
        {
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float share_10 = remaining_2 * weight_6;
        float remaining_3 = remaining_2 - share_10;
        float weights_5;
        float3 kept_12 = TracedEmitterKeptIn_0(clip_23, _S845, position_45, normal_45, geometryNormal_10, weights_5);
        if(weights_5 <= 0.0f)
        {
            remaining_2 = remaining_3;
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float3 light_21 = light_20 + share_10 * kept_12;
        float covered_3 = covered_2 + share_10;
        remaining_2 = remaining_3;
        light_20 = light_21;
        covered_2 = covered_3;
        clipIt_5 = clipIt_5 + 1U;
    }
    bool _S848 = covered_2 > 0.0f;
    found_3 = _S848;
    if(_S848)
    {
        light_20 = light_20 / covered_2;
    }
    else
    {
        light_20 = _S846;
    }
    return light_20;
}

uint GiWorldBucket_0(float3 normal_46)
{
    if((dot(normal_46, normal_46)) < 0.5f)
    {
        return 6U;
    }
    float3 extent_1 = abs(normal_46);
    float _S849 = extent_1.x;
    float _S850 = extent_1.y;
    bool _S851;
    if(_S849 >= _S850)
    {
        _S851 = _S849 >= (extent_1.z);
    }
    else
    {
        _S851 = false;
    }
    uint axis_4;
    if(_S851)
    {
        axis_4 = 0U;
    }
    else
    {
        if(_S850 >= (extent_1.z))
        {
            axis_4 = 1U;
        }
        else
        {
            axis_4 = 2U;
        }
    }
    uint _S852 = axis_4 * 2U;
    if((normal_46[axis_4]) < 0.0f)
    {
        axis_4 = 1U;
    }
    else
    {
        axis_4 = 0U;
    }
    return _S852 + axis_4;
}

float3 ViewRay_1(uint _S853, int _S854, float2 _S855)
{
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S853][_S854].inverseViewProjection_1, float4(_S855, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S853][_S854].inverseViewProjection_1, float4(_S855, 0.0f, 1.0f));
    return normalize(farPoint_1.xyz * nearPoint_1.w - nearPoint_1.xyz * farPoint_1.w);
}

int EmitterCausticCellLevel_0(float3 position_46, float3 normal_47)
{
    float3 toEye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz - position_46;
    float _S856 = max(length(toEye_0), 1.00000000317107685e-30f);
    return clamp(int(round(log2(max(_S856 * length(ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(0.0f, 0.0f)) - ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(2.0f / gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].viewport_0.z, 0.0f))) * 2.0f * rsqrt(max(abs(dot(normal_47, toEye_0 / _S856)), 0.0625f)), 1.00000000317107685e-30f)))), int(-120), int(120));
}

uint GiWorldMix_0(uint h_3)
{
    uint _S857 = (h_3 ^ (h_3 >> int(16))) * 2146121005U;
    uint _S858 = (_S857 ^ (_S857 >> int(15))) * 2221713035U;
    return _S858 ^ (_S858 >> int(16));
}

uint EmitterCausticCellHash_0(int3 place_13, int level_9, uint bucket_0)
{
    return GiWorldMix_0((uint(place_13.x) * 73856093U) ^ (GiWorldMix_0((uint(place_13.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_13.z) * 83492791U) ^ (uint(level_9 + int(128)) << int(3))) ^ bucket_0)))));
}

uint EmitterCausticCellKey_0(int3 place_14, int level_10, uint bucket_1)
{
    return (GiWorldMix_0((uint(place_14.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_14.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_14.y) * 2654435761U) ^ (uint(level_10 + int(128)) << int(3))) ^ bucket_1) ^ 2769414579U)))))) | 1U;
}

uint EmitterCausticCellWord_0(uint cell_4, uint word_2)
{
    return cell_4 * 8U + word_2;
}

uint EmitterCausticCellFind_0(int3 place_15, int level_11, uint bucket_2, bool insert_0, out bool made_0)
{
    uint stalestAge_0;
    bool _S859;
    made_0 = false;
    EmitterData_0 data_1 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint _S860 = data_1.causticCellCount_0 - 1U;
    uint _S861 = EmitterCausticCellHash_0(place_15, level_11, bucket_2);
    uint key_0 = EmitterCausticCellKey_0(place_15, level_11, bucket_2);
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
        uint index_11 = (_S861 + probeIt_0) & _S860;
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
            bool _S862 = previous_0 == 0U;
            made_0 = _S862;
            if(_S862)
            {
                _S859 = true;
            }
            else
            {
                _S859 = previous_0 == key_0;
            }
            if(_S859)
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
            _S859 = age_0 > stalestAge_1;
        }
        else
        {
            _S859 = false;
        }
        bool _S863;
        if(_S859)
        {
            _S863 = age_0 > 64U;
        }
        else
        {
            _S863 = false;
        }
        uint stalest_1;
        uint stalestStamp_1;
        if(_S863)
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
        _S859 = true;
    }
    else
    {
        _S859 = stalest_0 == 4294967295U;
    }
    if(_S859)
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

float3 EmitterCausticLevelLight_0(float3 position_47, uint bucket_3, int level_12, bool touch_0, out float weights_6, out float photons_0)
{
    EmitterData_0 data_2 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    float side_0 = (exp2((float(level_12))));
    float3 at_17 = position_47 / side_0 + 0.38196602463722229f - 0.5f;
    int3 _S864 = int3(floor(at_17));
    float3 _S865 = at_17 - float3(_S864);
    float3 _S866 = (float3)0.0f;
    weights_6 = 0.0f;
    photons_0 = 0.0f;
    uint cornerIt_7 = 0U;
    float3 total_4 = _S866;
    for(;;)
    {
        if(cornerIt_7 < 8U)
        {
        }
        else
        {
            break;
        }
        int _S867 = int(cornerIt_7 & 1U);
        int _S868 = int((cornerIt_7 >> 1U) & 1U);
        int _S869 = int(cornerIt_7 >> 2U);
        bool made_1;
        uint cell_5 = EmitterCausticCellFind_0(_S864 + int3(_S867, _S868, _S869), level_12, bucket_3, false, made_1);
        if(cell_5 == 4294967295U)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        uint age_1 = data_2.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_5, 2U)];
        float area_0 = asfloat(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_5, 7U)]);
        bool _S870;
        if(age_1 == 0U)
        {
            _S870 = true;
        }
        else
        {
            _S870 = !(area_0 > 0.0f);
        }
        if(_S870)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        if(touch_0)
        {
            uint stampWord_0 = EmitterCausticCellWord_0(cell_5, 1U);
            if(gSetModelInstances_gEmitterCausticCells_0[stampWord_0] != (data_2.frame_0))
            {
                gSetModelInstances_gEmitterCausticCells_0[stampWord_0] = data_2.frame_0;
            }
        }
        float count_6 = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_5, 3U)]);
        float _S871;
        if(_S867 != int(0))
        {
            _S871 = _S865.x;
        }
        else
        {
            _S871 = 1.0f - _S865.x;
        }
        float _S872;
        if(_S868 != int(0))
        {
            _S872 = _S865.y;
        }
        else
        {
            _S872 = 1.0f - _S865.y;
        }
        float _S873 = _S871 * _S872;
        float _S874;
        if(_S869 != int(0))
        {
            _S874 = _S865.z;
        }
        else
        {
            _S874 = 1.0f - _S865.z;
        }
        float _S875 = float(age_1);
        float w_1 = _S873 * _S874 * saturate(max(_S875 / 32.0f, count_6 / 16.0f));
        float3 sums_0 = _S866;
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
            sums_0[channel_0] = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_5, 4U + channel_0)]);
            channel_0 = channel_0 + 1U;
        }
        float3 total_5 = total_4 + sums_0 * (w_1 * side_0 * side_0 / (area_0 * _S875));
        weights_6 = weights_6 + w_1;
        photons_0 = photons_0 + w_1 * count_6;
        total_4 = total_5;
        cornerIt_7 = cornerIt_7 + 1U;
    }
    if(weights_6 < 9.9999997473787516e-05f)
    {
        weights_6 = 0.0f;
        photons_0 = 0.0f;
        return _S866;
    }
    photons_0 = photons_0 / weights_6;
    return total_4 / (weights_6 * max(data_2.causticUnit_0, 1.00000000317107685e-30f));
}

float3 EmitterCausticCellLight_0(float3 position_48, float3 normal_48, bool touch_1, int finest_0)
{
    uint _S876 = GiWorldBucket_0(normal_48);
    int _S877 = EmitterCausticCellLevel_0(position_48, normal_48);
    float3 _S878 = (float3)0.0f;
    bool any_2 = false;
    float3 light_22 = _S878;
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
        float weights_7;
        float photons_1;
        float3 here_0 = EmitterCausticLevelLight_0(position_48, _S876, _S877 + levelIt_0, touch_1, weights_7, photons_1);
        if(weights_7 <= 0.0f)
        {
            int missed_1 = missed_0 + int(1);
            bool _S879;
            if(missed_1 >= int(2))
            {
                _S879 = !any_2;
            }
            else
            {
                _S879 = false;
            }
            if(_S879)
            {
                break;
            }
            missed_0 = missed_1;
            levelIt_0 = levelIt_0 - int(1);
            continue;
        }
        float3 _S880;
        if(any_2)
        {
            _S880 = lerp(light_22, here_0, (float3)saturate((photons_1 - 8.0f) / 40.0f));
        }
        else
        {
            _S880 = here_0;
        }
        any_2 = true;
        light_22 = _S880;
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
    float _S881;
    if(cosA_0 > cosB_0)
    {
        _S881 = 1.0f;
    }
    else
    {
        _S881 = cosA_0 * cosB_0 + sinA_0 * sinB_0;
    }
    return _S881;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{
    float _S882;
    if(cosA_1 > cosB_1)
    {
        _S882 = 0.0f;
    }
    else
    {
        _S882 = sinA_1 * cosB_1 - cosA_1 * sinB_1;
    }
    return _S882;
}

float EmitterImportance_0(EmitterNode_0 node_0, float3 position_49, float3 normal_49)
{
    float3 _S883 = node_0.low_0.xyz;
    float3 _S884 = node_0.high_0.xyz;
    float3 offset_5 = position_49 - (_S883 + _S884) * 0.5f;
    float distance2_0 = dot(offset_5, offset_5);
    float3 extent_2 = (_S884 - _S883) * 0.5f;
    float radius2_0 = dot(extent_2, extent_2);
    float3 toSurface_0 = offset_5 * rsqrt(max(distance2_0, 1.00000000317107685e-30f));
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
    float cosIncident_0 = - dot(normal_49, toSurface_0);
    float sinIncident_0 = sqrt(max(1.0f - cosIncident_0 * cosIncident_0, 0.0f));
    float cosReceived_0;
    if((dot(normal_49, normal_49)) > 0.5f)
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

uint EmitterPickBy_0(inout EmitterRandom_0 random_5, bool one_0, float number_0, float3 position_50, float3 normal_50, out float probability_0)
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
        uint _S885 = node_1 + 1U;
        float first_8 = EmitterImportance_0(gSetGlobalBuffers_gEmitterTree_0.Load(_S885), position_50, normal_50);
        float _S886 = first_8 + EmitterImportance_0(gSetGlobalBuffers_gEmitterTree_0.Load(second_0), position_50, normal_50);
        if(!(_S886 > 0.0f))
        {
            break;
        }
        float share_11 = first_8 / _S886;
        float u_5;
        if(!one_0)
        {
            float _S887 = EmitterRandom_Next_0(random_5);
            u_5 = _S887;
        }
        else
        {
            u_5 = u_4;
        }
        float u_6;
        if(u_5 < share_11)
        {
            probability_0 = probability_0 * share_11;
            u_6 = u_5 / share_11;
            node_1 = _S885;
        }
        else
        {
            float _S888 = 1.0f - share_11;
            probability_0 = probability_0 * _S888;
            u_6 = (u_5 - share_11) / _S888;
            node_1 = second_0;
        }
        float _S889 = min(u_6, 0.99999994039535522f);
        uint _S890 = depthIt_0 + 1U;
        u_4 = _S889;
        depthIt_0 = _S890;
    }
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_6, float3 position_51, float3 normal_51, out float probability_1)
{
    uint _S891 = EmitterPickBy_0(random_6, false, 0.0f, position_51, normal_51, probability_1);
    return _S891;
}

float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_7)
{
    float _S892 = EmitterRandom_Next_0(random_7);
    float _S893 = EmitterRandom_Next_0(random_7);
    float2 u_7 = float2(_S892, _S893);
    float2 _S894;
    if((_S892 + _S893) > 1.0f)
    {
        _S894 = 1.0f - u_7;
    }
    else
    {
        _S894 = u_7;
    }
    return _S894;
}

struct EmitterPoint_0
{
    float3 position_52;
    float3 normal_52;
    float3 emission_7;
    float area_1;
    bool doubleSided_0;
};

EmitterPoint_0 EmitterPointAt_0(uint triangle_1, float2 barycentrics_4)
{
    EmitterTriangle_0 emitter_0 = gSetGlobalBuffers_gEmitters_0.Load(triangle_1);
    EmitterPoint_0 point_7;
    float3 _S895 = emitter_0.edge1_0.xyz;
    float3 _S896 = emitter_0.edge2_0.xyz;
    point_7.position_52 = emitter_0.corner_0.xyz + _S895 * barycentrics_4.x + _S896 * barycentrics_4.y;
    float3 across_4 = cross(_S895, _S896);
    float _S897 = max(length(across_4), 1.00000000317107685e-30f);
    point_7.normal_52 = across_4 / _S897;
    point_7.area_1 = 0.5f * _S897;
    uint flags_6 = asuint(emitter_0.edge2_0.w);
    point_7.doubleSided_0 = (flags_6 & 1U) != 0U;
    uint _S898 = asuint(emitter_0.corner_0.w);
    float3 _S899 = gSetMaterial_gMaterialData_0[_S898].emissive_0.xyz;
    point_7.emission_7 = _S899;
    bool _S900;
    if(any(_S899 > 0.0f))
    {
        _S900 = ((gSetMaterial_gMaterialData_0[_S898].flags_0) & 8U) != 0U;
    }
    else
    {
        _S900 = false;
    }
    if(_S900)
    {
        uint first_9 = asuint(emitter_0.edge1_0.w);
        float2 weights_8;
        if((flags_6 & 2U) != 0U)
        {
            weights_8 = barycentrics_4.yx;
        }
        else
        {
            weights_8 = barycentrics_4;
        }
        float _S901 = weights_8.x;
        float _S902 = weights_8.y;
        TextureView_0 view_41 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S898].emissiveView_0);
        float4 _S903 = SampleViewLevel_0(view_41, ViewTexCoord_0(view_41, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_9)).texCoord01_0 * (1.0f - _S901 - _S902) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_9 + 1U)).texCoord01_0 * _S901 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_9 + 2U)).texCoord01_0 * _S902), 3.0f);
        point_7.emission_7 = point_7.emission_7 * EmissiveTexel_0(_S903.xyz);
    }
    return point_7;
}

float EmitterLuminance_0(float3 color_15)
{
    return dot(color_15, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f));
}

float EmitterGeometry_0(float3 position_53, float3 normal_53, EmitterPoint_0 point_8, float nearest2_0, out float3 toPoint_0, out float distance_7)
{
    float3 offset_6 = point_8.position_52 - position_53;
    float distance2_1 = dot(offset_6, offset_6);
    float _S904 = sqrt(distance2_1);
    distance_7 = _S904;
    toPoint_0 = offset_6 / max(_S904, 1.00000000317107685e-30f);
    float cosine_4;
    if((dot(normal_53, normal_53)) > 0.5f)
    {
        cosine_4 = dot(normal_53, toPoint_0);
    }
    else
    {
        cosine_4 = 1.0f;
    }
    float emitted_0 = - dot(point_8.normal_52, toPoint_0);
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

float EmitterTarget_0(float3 position_54, float3 normal_54, EmitterPoint_0 point_9, float nearest2_1)
{
    float3 toPoint_1;
    float distance_8;
    return EmitterLuminance_0(point_9.emission_7) * EmitterGeometry_0(position_54, normal_54, point_9, nearest2_1, toPoint_1, distance_8);
}

bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_2, float2 at_18, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_8)
{
    this_1.weight_7 = this_1.weight_7 + candidateWeight_0;
    bool _S905;
    if(candidateWeight_0 > 0.0f)
    {
        float _S906 = EmitterRandom_Next_0(random_8);
        _S905 = (_S906 * this_1.weight_7) < candidateWeight_0;
    }
    else
    {
        _S905 = false;
    }
    if(!_S905)
    {
        return false;
    }
    this_1.triangle_0 = candidate_2;
    this_1.barycentrics_3 = at_18;
    this_1.target_0 = candidateTarget_0;
    this_1.age_2 = 0U;
    return true;
}

void EmitterReservoir_Finish_0(inout EmitterReservoir_0 this_2)
{
    bool _S907;
    if((this_2.triangle_0) != 4294967295U)
    {
        _S907 = (this_2.target_0) > 0.0f;
    }
    else
    {
        _S907 = false;
    }
    if(_S907)
    {
        _S907 = (this_2.count_7) > 0.0f;
    }
    else
    {
        _S907 = false;
    }
    float _S908;
    if(_S907)
    {
        _S908 = this_2.weight_7 / (this_2.count_7 * this_2.target_0);
    }
    else
    {
        _S908 = 0.0f;
    }
    this_2.weight_7 = _S908;
    if(_S908 <= 0.0f)
    {
        this_2.triangle_0 = 4294967295U;
    }
    return;
}

EmitterReservoir_0 EmitterCandidates_0(float3 position_55, float3 normal_55, uint count_8, float nearest2_2, inout EmitterRandom_0 random_9)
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
        uint triangle_2 = EmitterPick_0(random_9, position_55, normal_55, probability_2);
        float2 barycentrics_5 = EmitterBarycentrics_0(random_9);
        if(triangle_2 == 4294967295U)
        {
            candidateIt_2 = candidateIt_2 + 1U;
            continue;
        }
        EmitterPoint_0 point_10 = EmitterPointAt_0(triangle_2, barycentrics_5);
        float target_1 = EmitterTarget_0(position_55, normal_55, point_10, nearest2_2);
        bool _S909 = EmitterReservoir_Add_0(reservoir_1, triangle_2, barycentrics_5, target_1, target_1 * point_10.area_1 / max(probability_2, 1.00000000317107685e-30f), random_9);
        candidateIt_2 = candidateIt_2 + 1U;
    }
    reservoir_1.count_7 = float(count_8);
    EmitterReservoir_Finish_0(reservoir_1);
    return reservoir_1;
}

struct EmitterGlassWalk_0
{
    bool first_10;
    bool inside_3;
    float3 farNormal_0;
    bool farFlat_0;
    float thickness_5;
};

EmitterGlassWalk_0 EmitterGlassWalkStart_0()
{
    EmitterGlassWalk_0 walk_3;
    walk_3.first_10 = true;
    walk_3.inside_3 = false;
    walk_3.farNormal_0 = (float3)0.0f;
    walk_3.farFlat_0 = false;
    walk_3.thickness_5 = 0.0f;
    return walk_3;
}

BvhHit_0 BvhTraceGlass_0(float3 origin_17, float3 direction_29, float tmax_8)
{
    BvhHit_0 _S910 = BvhTraceInstances_3(origin_17, direction_29, tmax_8, false, 4U);
    return _S910;
}

float3 GlassNormalAt_0(BvhHit_0 glass_4, uint frameIndex_12, out bool flat_1, out float radius_6)
{
    float3 _S911 = float3(1.0f - glass_4.barycentrics_0.x - glass_4.barycentrics_0.y, glass_4.barycentrics_0);
    float3 _S912 = (float3)0.0f;
    float3  normals_2[int(3)];
    float3  positions_3[int(3)];
    uint cornerIt_8 = 0U;
    float3 vertexNormal_3 = _S912;
    for(;;)
    {
        if(cornerIt_8 < 3U)
        {
        }
        else
        {
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_8 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_4.firstIndex_0 + cornerIt_8));
        normals_2[cornerIt_8] = corner_8.normal_1;
        positions_3[cornerIt_8] = corner_8.position_0;
        float3 vertexNormal_4 = vertexNormal_3 + corner_8.normal_1 * _S911[cornerIt_8];
        cornerIt_8 = cornerIt_8 + 1U;
        vertexNormal_3 = vertexNormal_4;
    }
    bool _S913 = GlassFlat_0(normals_2, positions_3, radius_6);
    bool _S914;
    if(_S913)
    {
        _S914 = true;
    }
    else
    {
        _S914 = (glass_4.normalInstance_0) == 4294967295U;
    }
    flat_1 = _S914;
    if(_S914)
    {
        radius_6 = 1.00000001504746622e+30f;
    }
    else
    {
        radius_6 = radius_6 * GlassPlacedScale_0(glass_4, frameIndex_12);
    }
    return GlassPlacedNormal_0(vertexNormal_3, glass_4, frameIndex_12);
}

bool EmitterGlassWalkStep_0(inout EmitterGlassWalk_0 walk_4, BvhHit_0 hit_14, float step_4, uint frameIndex_13)
{
    walk_4.thickness_5 = walk_4.thickness_5 + step_4;
    if(!TransmissionSolid_0(gSetMaterial_gMaterialData_0[(hit_14.flags_3) >> 8U].transmission_0.y))
    {
        return false;
    }
    bool flat_2;
    float radius_7;
    float3 normal_56 = GlassNormalAt_0(hit_14, frameIndex_13, flat_2, radius_7);
    if(hit_14.frontFace_0)
    {
        if(walk_4.inside_3)
        {
            return true;
        }
        walk_4.inside_3 = true;
        walk_4.farNormal_0 = normal_56;
        walk_4.farFlat_0 = flat_2;
        walk_4.thickness_5 = 0.0f;
    }
    else
    {
        bool slab_1;
        if(walk_4.inside_3)
        {
            if((dot(walk_4.farNormal_0, normal_56)) >= 0.99939084053039551f)
            {
                if(flat_2)
                {
                    slab_1 = true;
                }
                else
                {
                    slab_1 = (walk_4.thickness_5) <= (0.25f * radius_7);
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
            walk_4.inside_3 = false;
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
    uint _S915 = gPushConstants_0.frameIndex_0;
    EmitterGlassWalk_0 walk_5 = EmitterGlassWalkStart_0();
    uint surfaceIt_0 = 0U;
    float3 from_8 = origin_18;
    float left_3 = tmax_9;
    for(;;)
    {
        if(surfaceIt_0 < (GlassSurfaceCount_0()))
        {
        }
        else
        {
            break;
        }
        BvhHit_0 hit_15 = BvhTraceGlass_0(from_8, direction_30, left_3);
        if(!BvhHitSomething_0(hit_15))
        {
            break;
        }
        float step_5 = hit_15.t_0 + GlassRounding_0(from_8 + direction_30 * hit_15.t_0, from_8);
        bool _S916 = EmitterGlassWalkStep_0(walk_5, hit_15, step_5, _S915);
        if(_S916)
        {
            return true;
        }
        float3 from_9 = from_8 + direction_30 * step_5;
        float left_4 = left_3 - step_5;
        if(left_4 <= 0.0f)
        {
            break;
        }
        surfaceIt_0 = surfaceIt_0 + 1U;
        from_8 = from_9;
        left_3 = left_4;
    }
    return false;
}

float3 EmitterShade_0(EmitterReservoir_0 reservoir_2, float3 position_56, float3 normal_57, float bias_4, float nearest2_3, bool moving_5, bool trace_1, bool glass_5, out bool visible_2, out bool throughGlass_0)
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
    float geometry_6 = EmitterGeometry_0(position_56, normal_57, point_11, nearest2_3, toPoint_2, distance_9);
    if(geometry_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 origin_19 = position_56 + normal_57 * bias_4;
    float3 direction_31 = point_11.position_52 - origin_19;
    float span_0 = sqrt(dot(direction_31, direction_31));
    bool _S917;
    if(trace_1)
    {
        float _S918 = ShadowOccluder_0(origin_19, direction_31 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, moving_5);
        _S917 = _S918 >= 0.0f;
    }
    else
    {
        _S917 = false;
    }
    if(_S917)
    {
        return (float3)0.0f;
    }
    if(trace_1)
    {
        _S917 = glass_5;
    }
    else
    {
        _S917 = false;
    }
    if(_S917)
    {
        bool _S919 = EmitterGatheredByGlass_0(origin_19, direction_31 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f);
        _S917 = _S919;
    }
    else
    {
        _S917 = false;
    }
    throughGlass_0 = _S917;
    visible_2 = true;
    return point_11.emission_7 * geometry_6 * reservoir_2.weight_7;
}

float3 TracedEmitterHidden_0(float3 position_57, float3 normal_58, float3 geometryNormal_11, float push_1, float nearest2_4, float3 kept_13, bool found_5)
{
    float3 light_23 = EmitterCausticCellLight_0(position_57, geometryNormal_11, false, int(1));
    EmitterRandom_0 random_10 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(40503U, 31161U), gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0);
    EmitterReservoir_0 reservoir_3 = EmitterCandidates_0(position_57, normal_58, 2U, nearest2_4, random_10);
    if((reservoir_3.triangle_0) == 4294967295U)
    {
        float3 _S920;
        if(found_5)
        {
            _S920 = kept_13;
        }
        else
        {
            _S920 = (float3)0.0f;
        }
        return light_23 + _S920;
    }
    float3 origin_20 = position_57 + normal_58 * push_1;
    EmitterPoint_0 _S921 = EmitterPointAt_0(reservoir_3.triangle_0, reservoir_3.barycentrics_3);
    float3 direction_32 = _S921.position_52 - origin_20;
    float span_1 = sqrt(dot(direction_32, direction_32));
    bool _S922 = EmitterGatheredByGlass_0(origin_20, direction_32 / max(span_1, 1.00000000317107685e-30f), span_1 * 0.99900001287460327f);
    if(_S922)
    {
        return light_23;
    }
    if(found_5)
    {
        return light_23 + kept_13;
    }
    bool visible_3;
    bool throughGlass_1;
    float3 _S923 = EmitterShade_0(reservoir_3, position_57, normal_58, push_1, nearest2_4, true, true, false, visible_3, throughGlass_1);
    return light_23 + _S923 / 3.1415927410125732f;
}

bool PathSamples_0()
{
    return !Skipped_0(512U);
}

float3 TracedHitRadiance_0(float3 direction_33, BvhHit_0 hit_16, float3 position_58, float coneWidth_1, out TracedIndirectRequest_0 indirect_0)
{
    float3 through_5;
    indirect_0 = TracedIndirectNone_0();
    uint frameIndex_14 = gPushConstants_0.frameIndex_0;
    uint _S924 = (hit_16.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S925 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S926 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S927 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 2U));
    float _S928 = hit_16.barycentrics_0.x;
    float _S929 = hit_16.barycentrics_0.y;
    float _S930 = 1.0f - _S928 - _S929;
    float3 weights_9 = float3(_S930, _S928, _S929);
    float4  texCoords_3[int(3)] = { _S925.texCoord01_0, _S926.texCoord01_0, _S927.texCoord01_0 };
    float3  positions_4[int(3)];
    positions_4[int(0)] = _S925.position_0;
    positions_4[int(1)] = _S926.position_0;
    positions_4[int(2)] = _S927.position_0;
    uint lightIt_2;
    float3 normal_59;
    if((hit_16.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_7 = gSetModelInstances_gModelInstances_0[frameIndex_14].Load(hit_16.modelInstance_0);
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
        float3 interpolated_1 = _S925.normal_1 * _S930 + _S926.normal_1 * _S928 + _S927.normal_1 * _S929;
        if((dot(interpolated_1, interpolated_1)) > 9.99999993922529029e-09f)
        {
            float3 placed_2 = normalize(mul(instance_7.inverseTransposeModelTransform_0, float4(interpolated_1, 0.0f)).xyz);
            if((dot(placed_2, hit_16.normal_2)) < 0.0f)
            {
                normal_59 = - placed_2;
            }
            else
            {
                normal_59 = placed_2;
            }
        }
        else
        {
            normal_59 = hit_16.normal_2;
        }
    }
    else
    {
        normal_59 = hit_16.normal_2;
    }
    float worldArea_3 = length(cross(positions_4[int(1)] - positions_4[int(0)], positions_4[int(2)] - positions_4[int(0)])) * 0.5f;
    float4 color_16 = (_S925.color_1 * _S930 + _S926.color_1 * _S928 + _S927.color_1 * _S929) * gSetMaterial_gMaterialData_0[_S924].color_0;
    uint _S931 = gSetMaterial_gMaterialData_0[_S924].flags_0;
    float4 color_17;
    if(((gSetMaterial_gMaterialData_0[_S924].flags_0) & 1U) != 0U)
    {
        float4 _S932 = TracedSample_0(gSetMaterial_gMaterialData_0[_S924].baseColorView_0, texCoords_3, weights_9, worldArea_3, coneWidth_1);
        color_17 = color_16 * _S932;
    }
    else
    {
        color_17 = color_16;
    }
    float3 emission_8 = gSetMaterial_gMaterialData_0[_S924].emissive_0.xyz;
    bool _S933;
    if(any(emission_8 > 0.0f))
    {
        _S933 = (_S931 & 8U) != 0U;
    }
    else
    {
        _S933 = false;
    }
    float3 emission_9;
    if(_S933)
    {
        float4 _S934 = TracedSample_0(gSetMaterial_gMaterialData_0[_S924].emissiveView_0, texCoords_3, weights_9, worldArea_3, coneWidth_1);
        emission_9 = emission_8 * EmissiveTexel_0(_S934.xyz);
    }
    else
    {
        emission_9 = emission_8;
    }
    if((_S931 & 64U) != 0U)
    {
        return color_17.xyz;
    }
    Surface_0 surface_13;
    surface_13.occlusion_1 = 1.0f;
    surface_13.normal_29 = normal_59;
    surface_13.geometryNormal_5 = hit_16.normal_2;
    surface_13.clearcoat_1 = 0.0f;
    surface_13.clearcoatRoughness_0 = 0.0f;
    surface_13.clearcoatNormal_0 = normal_59;
    float3 _S935 = (float3)0.0f;
    surface_13.sheenColor_0 = _S935;
    surface_13.sheenRoughness_0 = 0.0f;
    surface_13.transmitted_0 = _S935;
    surface_13.anisotropy_2 = 0.0f;
    surface_13.anisotropyT_0 = _S935;
    surface_13.anisotropyB_0 = _S935;
    surface_13.iridescence_1 = 0.0f;
    surface_13.iridescenceFresnel_0 = _S935;
    surface_13.diffuseTransmission_1 = 0.0f;
    surface_13.diffuseTransmissionColor_0 = _S935;
    surface_13.retroreflection_1 = 0.0f;
    surface_13.sea_1 = 0.0f;
    surface_13.seaUp_0 = float3(0.0f, 1.0f, 0.0f);
    surface_13.seaFoam_0 = 0.0f;
    float4 _S936 = gSetMaterial_gMaterialData_0[_S924].specularColor_0;
    float4 specularColor_1 = float4(gSetMaterial_gMaterialData_0[_S924].specularColor_0.xyz, 1.0f);
    float side_1;
    float reach_4;
    if((_S931 & 512U) != 0U)
    {
        surface_13.f0_4 = specularColor_1.xyz;
        surface_13.f90_3 = 1.0f;
        surface_13.diffuseColor_0 = color_17.xyz;
        surface_13.roughness_10 = 1.0f - saturate(gSetMaterial_gMaterialData_0[_S924].roughness_0);
    }
    else
    {
        float metallic_6 = gSetMaterial_gMaterialData_0[_S924].metallic_0;
        float roughness_21 = gSetMaterial_gMaterialData_0[_S924].roughness_0;
        if((_S931 & 32U) != 0U)
        {
            float4 _S937 = TracedSample_0(gSetMaterial_gMaterialData_0[_S924].metallicRoughnessView_0, texCoords_3, weights_9, worldArea_3, coneWidth_1);
            float2 sample_8 = _S937.xy;
            float roughness_22 = roughness_21 * sample_8.x;
            side_1 = metallic_6 * sample_8.y;
            reach_4 = roughness_22;
        }
        else
        {
            side_1 = metallic_6;
            reach_4 = roughness_21;
        }
        float ior_6 = _S936.w;
        float reflectance_2 = (ior_6 - 1.0f) / (ior_6 + 1.0f);
        float3 _S938 = color_17.xyz;
        float3 _S939 = (float3)side_1;
        surface_13.f0_4 = lerp(min(reflectance_2 * reflectance_2 * specularColor_1.xyz, (float3)1.0f) * gSetMaterial_gMaterialData_0[_S924].specular_0, _S938, _S939);
        surface_13.f90_3 = lerp(gSetMaterial_gMaterialData_0[_S924].specular_0, 1.0f, side_1);
        surface_13.diffuseColor_0 = lerp(_S938, _S935, _S939);
        surface_13.roughness_10 = reach_4;
    }
    float3 view_42 = - direction_33;
    float3 specularShare_0 = EnvironmentBrdf_0(surface_13.f0_4, surface_13.f90_3, surface_13.roughness_10, max(dot(normal_59, view_42), 9.9999997473787516e-05f));
    SurfaceUnderSpecular_0(surface_13, specularShare_0);
    gTracedHitEmission_0 = emission_9;
    gTracedHitPoint_0 = position_58;
    if(!hit_16.moves_0)
    {
        _S933 = any(emission_9 > 0.0f);
    }
    else
    {
        _S933 = false;
    }
    if(_S933)
    {
        _S933 = EmittersLight_0();
    }
    else
    {
        _S933 = false;
    }
    gTracedHitEmitter_0 = _S933;
    bool cells_3;
    uint2 _S940 = TracedLightRange_0(position_58, cells_3);
    bool _S941 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    float _S942 = max(1.5f * coneWidth_1, 9.9999997473787516e-05f * hit_16.t_0);
    lightIt_2 = 0U;
    float3 radiance_12 = emission_9;
    for(;;)
    {
        if(lightIt_2 < (_S940.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_4;
        if(cells_3)
        {
            lightIndex_4 = gSetModelInstances_gGiLightIndices_0[frameIndex_14].Load(_S940.x + lightIt_2);
        }
        else
        {
            lightIndex_4 = lightIt_2;
        }
        LightData_0 light_24 = gSetModelInstances_gLights_0.Load(lightIndex_4);
        float3 toLight_11;
        float falloff_0 = LightFalloff_0(light_24, position_58, toLight_11);
        float nDotL_6 = dot(normal_59, toLight_11);
        if(falloff_0 <= 0.0f)
        {
            _S933 = true;
        }
        else
        {
            _S933 = nDotL_6 <= 0.0f;
        }
        if(_S933)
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
            reach_4 = distance(light_24.positionRange_0.xyz, position_58) - _S942;
        }
        float _S943 = ShadowOccluder_0(position_58 + hit_16.normal_2 * side_1 * _S942, toLight_11, reach_4, true);
        if(_S943 >= 0.0f)
        {
            lightIt_2 = lightIt_2 + 1U;
            continue;
        }
        float3 _S944 = (float3)1.0f;
        ShadowMapPlace_0 place_16;
        bool _S945;
        if(_S941)
        {
            uint _S946 = PlaceInShadowMap_0(lightIndex_4, light_24, position_58, hit_16.normal_2, toLight_11, place_16);
            _S945 = _S946 == 0U;
        }
        else
        {
            _S945 = false;
        }
        if(_S945)
        {
            through_5 = ShadowTransmittance_0(place_16, true);
        }
        else
        {
            through_5 = _S944;
        }
        radiance_12 = radiance_12 + BaseLobe_0(surface_13, view_42, toLight_11, nDotL_6) * nDotL_6 * light_24.intensity_0.xyz * falloff_0 * through_5;
        lightIt_2 = lightIt_2 + 1U;
    }
    if(EmittersLight_0())
    {
        if(any((surface_13.diffuseColor_0) > 0.0f))
        {
            bool hidden_4;
            float3 seen_7 = TracedEmitterSeen_0(position_58, normal_59, hidden_4);
            if((seen_7.x) < 0.0f)
            {
                bool kept_14;
                float3 seen_8 = TracedEmitterKept_0(position_58, normal_59, hit_16.normal_2, kept_14);
                if(hidden_4)
                {
                    _S933 = EmitterCausticsTraced_0();
                }
                else
                {
                    _S933 = false;
                }
                if(_S933)
                {
                    float _S947 = max(coneWidth_1, _S942);
                    float3 _S948 = TracedEmitterHidden_0(position_58, normal_59, hit_16.normal_2, _S942, _S947 * _S947, seen_8, kept_14);
                    through_5 = _S948;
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
            radiance_12 = radiance_12 + surface_13.diffuseColor_0 * through_5;
        }
        if(!PathSamples_0())
        {
            _S933 = (dot(specularShare_0, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f))) >= 0.10000000149011612f;
        }
        else
        {
            _S933 = false;
        }
        if(_S933)
        {
            EmitterRandom_0 random_11 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(9541U, 62609U), gSetModelInstances_gEmitterData_0[frameIndex_14].Load(int(0)).frame_0);
            float _S949 = max(coneWidth_1, _S942);
            float _S950 = _S949 * _S949;
            EmitterReservoir_0 reservoir_4 = EmitterCandidates_0(position_58, normal_59, 2U, _S950, random_11);
            bool visible_4;
            bool throughGlass_2;
            float3 irradiance_2 = EmitterShade_0(reservoir_4, position_58, normal_59, _S942, _S950, true, true, false, visible_4, throughGlass_2);
            if(visible_4)
            {
                Surface_0 specular_5 = surface_13;
                specular_5.diffuseColor_0 = _S935;
                EmitterPoint_0 _S951 = EmitterPointAt_0(reservoir_4.triangle_0, reservoir_4.barycentrics_3);
                float3 toPoint_3 = normalize(_S951.position_52 - position_58);
                radiance_12 = radiance_12 + BaseLobe_0(specular_5, view_42, toPoint_3, max(dot(normal_59, toPoint_3), 9.9999997473787516e-05f)) * irradiance_2;
            }
        }
    }
    indirect_0.wanted_0 = true;
    indirect_0.position_38 = position_58;
    indirect_0.normal_35 = normal_59;
    indirect_0.direction_23 = direction_33;
    indirect_0.roughness_17 = surface_13.roughness_10;
    indirect_0.nearNormal_0 = hit_16.normal_2;
    indirect_0.nearBias_0 = _S942;
    indirect_0.width_4 = coneWidth_1;
    indirect_0.diffuse_1 = surface_13.diffuseColor_0;
    indirect_0.specular_1 = specularShare_0;
    return radiance_12;
}

float3 TracedShade_0(BvhHit_0 hit_17, float3 origin_21, float3 direction_34, TracedCone_0 cone_3, float roughness_23, bool fromGlass_0, out float t_7, out bool valid_2, out bool moving_6, out TracedIndirectRequest_0 indirect_1)
{
    indirect_1 = TracedIndirectNone_0();
    valid_2 = true;
    moving_6 = false;
    if(hit_17.capped_0)
    {
        t_7 = 60000.0f;
        valid_2 = false;
        return (float3)0.0f;
    }
    if(!BvhHitSomething_0(hit_17))
    {
        t_7 = 60000.0f;
        float3 fogLight_2;
        float3 fogTransmittance_2;
        FogToSky_0(gPushConstants_0.frameIndex_0, int(0), direction_34, origin_21.y, roughness_23, 1.0f, fogLight_2, fogTransmittance_2);
        return EnvironmentRadiance_1(int(0), direction_34, roughness_23) * fogTransmittance_2 + fogLight_2;
    }
    t_7 = hit_17.t_0;
    moving_6 = hit_17.moves_0;
    bool _S952;
    if(!fromGlass_0)
    {
        _S952 = !hit_17.frontFace_0;
    }
    else
    {
        _S952 = false;
    }
    if(_S952)
    {
        _S952 = ((hit_17.flags_3) & 1U) == 0U;
    }
    else
    {
        _S952 = false;
    }
    if(_S952)
    {
        valid_2 = false;
        return (float3)0.0f;
    }
    float3 _S953 = TracedHitRadiance_0(direction_34, hit_17, origin_21 + direction_34 * hit_17.t_0, cone_3.width_3 + cone_3.spread_3 * hit_17.t_0, indirect_1);
    return _S953;
}

bool GiNearAccumulated_0(GiData_0 gi_20)
{
    return ((gi_20.nearGather_0) & 9U) == 1U;
}

struct GiNearSurface_0
{
    float distance_10;
    float3 normal_60;
    float frames_0;
    float mark_0;
};

GiNearSurface_0 GiNearSurfaceUnpack_0(float2 packed_1)
{
    uint bits_3 = asuint(packed_1.y);
    uint code_0 = bits_3 & 131071U;
    GiNearSurface_0 surface_14;
    surface_14.distance_10 = packed_1.x;
    surface_14.normal_60 = GiFromOctahedral_0(float2(float((bits_3 >> 17U) & 63U), float((bits_3 >> 23U) & 63U)) / 63.0f * 2.0f - 1.0f);
    float _S954;
    if(code_0 < 32768U)
    {
        _S954 = float(code_0) / 128.0f;
    }
    else
    {
        _S954 = float(code_0 - 32768U) + 256.0f;
    }
    surface_14.frames_0 = _S954;
    if((bits_3 & 2147483648U) != 0U)
    {
        _S954 = 1.0f;
    }
    else
    {
        _S954 = 0.0f;
    }
    surface_14.mark_0 = _S954;
    return surface_14;
}

GiNearSurface_0 GiNearSurfaceLoad_0(Texture2D<float4 > surfaces_0, int2 pixel_10)
{
    return GiNearSurfaceUnpack_0(surfaces_0.Load(int3(pixel_10, int(0))).xy);
}

float GiHeld_0(float3 position_59)
{
    uint _S955 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_6 = 0U;
    float unheld_2 = 1.0f;
    for(;;)
    {
        bool _S956;
        if(clipIt_6 < _S955)
        {
            _S956 = unheld_2 > 0.0f;
        }
        else
        {
            _S956 = false;
        }
        if(_S956)
        {
        }
        else
        {
            break;
        }
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_6), position_59);
        clipIt_6 = clipIt_6 + 1U;
        unheld_2 = unheld_3;
    }
    return 1.0f - unheld_2;
}

bool TracedIndirectSeen_0(float3 position_60, float3 normal_61, out float3 light_25)
{
    light_25 = (float3)0.0f;
    StructuredBuffer<ViewData_0 > _S957 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S958 = gShadingViewId_0;
    GiData_0 gi_21 = GiClip_0(0U);
    bool _S959;
    if((gi_21.enabled_1) == 0U)
    {
        _S959 = true;
    }
    else
    {
        _S959 = !GiNearAccumulated_0(gi_21);
    }
    if(_S959)
    {
        _S959 = true;
    }
    else
    {
        _S959 = (gi_21.nearShow_0) != 0U;
    }
    if(_S959)
    {
        return false;
    }
    float4 clip_24 = mul(_S957[_S958].viewProjection_1, float4(position_60, 1.0f));
    float _S960 = clip_24.w;
    if(_S960 <= 0.0f)
    {
        return false;
    }
    float2 _S961 = _S957[_S958].viewport_0.zw;
    float2 _S962 = _S957[_S958].viewport_0.xy;
    float2 at_19 = (clip_24.xy / _S960 * 0.5f + 0.5f) * _S961 + _S962;
    if(any(at_19 < _S962))
    {
        _S959 = true;
    }
    else
    {
        _S959 = any(at_19 >= (_S962 + _S961));
    }
    if(_S959)
    {
        return false;
    }
    int2 _S963 = int2(at_19);
    uint current_1 = (gi_21.nearFrame_0) & 1U;
    GiNearSurface_0 surface_15 = GiNearSurfaceLoad_0(gSetGlobalTextures_gTextures_0[35U + current_1], _S963);
    float expected_2 = distance(_S957[_S958].eyePosition_0.xyz, position_60);
    if((surface_15.distance_10) < 0.0f)
    {
        _S959 = true;
    }
    else
    {
        _S959 = (abs(surface_15.distance_10 - expected_2)) > (0.0099999997764825821f * expected_2);
    }
    if(_S959)
    {
        _S959 = true;
    }
    else
    {
        _S959 = (dot(surface_15.normal_60, normal_61)) < 0.89999997615814209f;
    }
    if(_S959)
    {
        return false;
    }
    float4 near_0 = gSetGlobalTextures_gTextures_0[37U + current_1].Load(int3(_S963, int(0)));
    float _S964 = near_0.w;
    if(!(_S964 >= 0.10000000149011612f))
    {
        return false;
    }
    light_25 = lerp(EnvironmentIrradiance_0(int(0), normal_61), near_0.xyz / _S964, (float3)GiHeld_0(position_60));
    return true;
}

float3 GiVoxelCoordinate_0(GiData_0 gi_22, float3 position_61, uint level_13)
{
    return (position_61 - gi_22.volumeOrigin_0.xyz) / (gi_22.volumeOrigin_0.w * float(1U << level_13));
}

GiSample_0 GiSampleVoxel_0(GiClipView_0 gi_23, int3 at_20)
{
    int4 texel_4 = int4(at_20.x + int(gi_23.volumeImageX_1), at_20.y, at_20.z + int(gi_23.volumeImage_1.w), int(0));
    float4 last_6 = gSetGlobalTextures_gGiVolumes_0[int(4)].Load(texel_4);
    GiSample_0 result_12;
    float _S965 = last_6.w;
    bool _S966 = _S965 > 1.00000001168609742e-07f;
    result_12.valid_1 = _S966;
    float scale_5;
    if(_S966)
    {
        scale_5 = 1.0f / _S965;
    }
    else
    {
        scale_5 = 0.0f;
    }
    result_12.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].Load(texel_4) * scale_5;
    result_12.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].Load(texel_4) * scale_5;
    result_12.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].Load(texel_4) * scale_5;
    result_12.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].Load(texel_4) * scale_5;
    float3 _S967 = last_6.xyz * scale_5;
    if(result_12.valid_1)
    {
        scale_5 = _S965;
    }
    else
    {
        scale_5 = 0.0f;
    }
    result_12.last_4 = float4(_S967, scale_5);
    result_12.inside_0 = true;
    result_12.held_0 = 1.0f;
    return result_12;
}

float GiNearVoxelSize_0(float3 position_62)
{
    uint _S968 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_7 = 0U;
    float remaining_4 = 1.0f;
    float size_11 = 0.0f;
    for(;;)
    {
        bool _S969;
        if(clipIt_7 < _S968)
        {
            _S969 = remaining_4 > 0.0f;
        }
        else
        {
            _S969 = false;
        }
        if(_S969)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_25 = GiClipViewAt_0(clipIt_7);
        float weight_8 = GiClipWeight_0(clip_25, position_62);
        if(weight_8 <= 0.0f)
        {
            clipIt_7 = clipIt_7 + 1U;
            continue;
        }
        float share_12 = remaining_4 * weight_8;
        float size_12 = size_11 + share_12 * clip_25.volumeOrigin_1.w;
        remaining_4 = remaining_4 - share_12;
        size_11 = size_12;
        clipIt_7 = clipIt_7 + 1U;
    }
    if(remaining_4 < 1.0f)
    {
        remaining_4 = size_11 / (1.0f - remaining_4);
    }
    else
    {
        remaining_4 = 0.0f;
    }
    return remaining_4;
}

bool GiHitSample_0(GiData_0 walk_6, float3 position_63, float3 normal_62, float3 from_10, out GiSample_0 sample_9)
{
    float4 _S970 = (float4)0.0f;
    sample_9.r_6 = _S970;
    sample_9.g_1 = _S970;
    sample_9.b_2 = _S970;
    sample_9.z_0 = _S970;
    sample_9.last_4 = _S970;
    sample_9.valid_1 = false;
    sample_9.inside_0 = false;
    sample_9.held_0 = 0.0f;
    uint index_12;
    float4 radiance_13;
    GiVoxel_0 voxel_18;
    uint clipIndex_4;
    bool _S971 = GiHitVoxelFrom_1(walk_6.clip_0, walk_6.clipCount_0, position_63, normal_62, from_10, index_12, radiance_13, voxel_18, clipIndex_4);
    if(!_S971)
    {
        return false;
    }
    GiVoxel_0 kept_15 = gSetModelInstances_gGiStaticVoxels_0[index_12];
    bool _S972;
    if((gSetModelInstances_gGiStaticVoxels_0[index_12].albedo_0) != (voxel_18.albedo_0))
    {
        _S972 = true;
    }
    else
    {
        _S972 = (kept_15.normal_0) != (voxel_18.normal_0);
    }
    if(_S972)
    {
        return false;
    }
    GiClipView_0 clip_26 = GiClipViewAt_0(clipIndex_4);
    uint3 size_13 = clip_26.volumeSize_1.xyz;
    uint local_5 = index_12 - clip_26.voxelFirst_1;
    uint _S973 = size_13.x;
    uint _S974 = local_5 % _S973;
    int _S975 = int(_S974);
    uint _S976 = local_5 / _S973;
    uint _S977 = size_13.y;
    uint _S978 = _S976 % _S977;
    int _S979 = int(_S978);
    uint _S980 = local_5 / (_S973 * _S977);
    sample_9 = GiSampleVoxel_0(clip_26, int3(_S975, _S979, int(_S980)));
    return sample_9.valid_1;
}

void GiSidesClips_0(float3 position_64, float3 normal_63, out uint  clips_0[int(2)])
{
    clips_0[int(0)] = 4294967295U;
    clips_0[int(1)] = 4294967295U;
    uint _S981 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_8 = 0U;
    float remaining_5 = 1.0f;
    uint found_6 = 0U;
    for(;;)
    {
        bool _S982;
        if(clipIt_8 < _S981)
        {
            _S982 = remaining_5 > 0.0f;
        }
        else
        {
            _S982 = false;
        }
        bool _S983;
        if(_S982)
        {
            _S983 = found_6 < 2U;
        }
        else
        {
            _S983 = false;
        }
        if(_S983)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_27 = GiClipViewAt_0(clipIt_8);
        float weight_9 = GiClipWeight_0(clip_27, position_64);
        if(weight_9 <= 0.0f)
        {
            clipIt_8 = clipIt_8 + 1U;
            continue;
        }
        float3 _S984 = float3(clip_27.volumeSize_1.xyz);
        float _S985 = clip_27.volumeOrigin_1.w;
        float3 _S986 = (position_64 + normal_63 * (0.5f * _S985) - clip_27.volumeOrigin_1.xyz) / _S985;
        float3 coordinate_10 = _S986;
        coordinate_10[int(0)] = clamp(_S986.x, 0.5f, _S984.x - 0.5f) + float(clip_27.volumeImageX_1);
        coordinate_10[int(2)] = clamp(coordinate_10.z, 0.5f, _S984.z - 0.5f) + float(clip_27.volumeImage_1.w);
        float4 last_7 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], coordinate_10 / float3(clip_27.volumeImage_1.xyz), 0.0f);
        float _S987 = last_7.w;
        float settled_0;
        if(_S987 > 1.00000001168609742e-07f)
        {
            settled_0 = 1.0f - GiYoung_0(last_7.z / _S987);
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
        uint _S988 = found_6 + 1U;
        clips_0[found_6] = clipIt_8;
        remaining_5 = remaining_5 - remaining_5 * weight_9 * settled_0;
        found_6 = _S988;
        clipIt_8 = clipIt_8 + 1U;
    }
    return;
}

bool GiMarkedApart_0(float4 texel_5)
{
    float _S989 = texel_5.w;
    float marks_1;
    if(_S989 > 0.0f)
    {
        marks_1 = texel_5.z / _S989;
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
    uint3 parity_1 = uint3(base_4) & 1U;
    return ((536870912U | (((clip_29.level_1) & 3U) << 27U)) | ((((parity_1.x) | ((parity_1.y) << 1U)) | ((parity_1.z) << 2U)) << 8U)) | 255U;
}

bool GiAheadPlaneKnown_0(uint word_3)
{
    return (word_3 >> int(16)) != 0U;
}

float GiAheadPlane_0(uint word_4)
{
    return float((word_4 >> int(16)) - 1U) / 65534.0f * 4.0f - 3.0f;
}

bool GiClipSees_0(GiClipView_0 gi_24, float3 position_65, float3 normal_64, int3 at_21)
{
    uint index_13 = gi_24.voxelFirst_1 + GiVoxelIndex_0(uint3(at_21), gi_24.volumeSize_1.xyz);
    GiVoxel_0 voxel_19 = gSetModelInstances_gGiVoxels_0[index_13];
    float _S990 = gi_24.volumeOrigin_1.w;
    float3 point_12 = position_65 + normal_64 * (0.10000000149011612f * _S990);
    uint ahead_2 = gSetModelInstances_gGiAhead_0[index_13];
    float3 _S991 = GiVoxelApex_0(gi_24, index_13, gSetModelInstances_gGiVoxels_0[index_13], at_21);
    bool _S992;
    if(((gSetModelInstances_gGiVoxels_0[index_13].albedo_0) >> int(24)) != 0U)
    {
        _S992 = GiAheadPlaneKnown_0(ahead_2);
    }
    else
    {
        _S992 = false;
    }
    float3 from_11;
    if(_S992)
    {
        from_11 = gi_24.volumeOrigin_1.xyz + (float3(at_21) + 0.5f) * _S990 + GiVoxelNormal_0(voxel_19.normal_0) * ((GiAheadPlane_0(ahead_2) + 0.10000000149011612f) * _S990);
    }
    else
    {
        from_11 = _S991;
    }
    bool _S993 = GiPointSees_0(gi_24, from_11, point_12);
    return _S993;
}

uint GiSidesMask_0(GiClipView_0 clip_30, float3 position_66, float3 normal_65)
{
    uint3 _S994 = clip_30.volumeSize_1.xyz;
    float _S995 = clip_30.volumeOrigin_1.w;
    int3 _S996 = int3(floor((position_66 + normal_65 * (0.10000000149011612f * _S995) - clip_30.volumeOrigin_1.xyz) / _S995));
    bool marked_0 = false;
    uint voxelIt_0 = 0U;
    for(;;)
    {
        bool _S997;
        if(voxelIt_0 < 27U)
        {
            _S997 = !marked_0;
        }
        else
        {
            _S997 = false;
        }
        if(_S997)
        {
        }
        else
        {
            break;
        }
        int3 at_22 = _S996 + int3(int(voxelIt_0 % 3U), int(voxelIt_0 / 3U % 3U), int(voxelIt_0 / 9U)) - int(1);
        if(GiInside_0(at_22, _S994))
        {
            marked_0 = GiMarkedApart_0(gSetGlobalTextures_gGiVolumes_0[int(4)].Load(int4(at_22.x + int(clip_30.volumeImageX_1), at_22.y, at_22.z + int(clip_30.volumeImage_1.w), int(0))));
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
    int3 _S998 = int3(floor(GiSidesTap_0(clip_30, position_66, normal_65)));
    uint _S999 = GiSidesHeader_0(clip_30, _S998);
    uint cornerIt_9 = 0U;
    uint mask_5 = _S999;
    for(;;)
    {
        if(cornerIt_9 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 at_23 = _S998 + int3(int(cornerIt_9 & 1U), int((cornerIt_9 >> int(1)) & 1U), int(cornerIt_9 >> int(2)));
        if(!GiInside_0(at_23, _S994))
        {
            marked_0 = true;
        }
        else
        {
            bool _S1000 = GiClipSees_0(clip_30, position_66, normal_65, at_23);
            marked_0 = _S1000;
        }
        if(marked_0)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        mask_5 = mask_5 & (~(1U << cornerIt_9));
        cornerIt_9 = cornerIt_9 + 1U;
    }
    return mask_5;
}

GiSeen_0 GiSeenAt_0(float3 position_67, float3 normal_66)
{
    uint  clips_1[int(2)];
    GiSidesClips_0(position_67, normal_66, clips_1);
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
        uint _S1001 = slotIt_2;
        uint _S1002 = slotIt_2;
        uint _S1003;
        if((clips_1[_S1002]) != 4294967295U)
        {
            uint _S1004 = GiSidesMask_0(GiClipViewAt_0(clips_1[_S1002]), position_67, normal_66);
            _S1003 = _S1004;
        }
        else
        {
            _S1003 = 0U;
        }
        seen_9.masks_0[_S1001] = _S1003;
        slotIt_2 = slotIt_2 + 1U;
    }
    return seen_9;
}

uint GiFlagIndex_0(GiData_0 gi_25, uint block_0)
{
    return gi_25.flagFirst_0 + block_0 * 3U;
}

bool GiMovingSurface_0(float3 position_68, float3 normal_67)
{
    uint _S1005 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_9 = 0U;
    for(;;)
    {
        if(clipIt_9 < _S1005)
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
        uint3 size_14 = GiLevelSize_0(gi_26, 0U);
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_26, position_68, 0U))), size_14))
        {
            clipIt_9 = clipIt_9 + 1U;
            continue;
        }
        uint3 _S1006 = GiLevelSize_0(gi_26, 2U);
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
            int3 _S1007 = int3(floor(GiVoxelCoordinate_0(gi_26, position_68 + normal_67 * (0.5f * float(stepIt_0) * gi_26.volumeOrigin_0.w), 0U)));
            bool _S1008;
            if(!GiInside_0(_S1007, size_14))
            {
                _S1008 = true;
            }
            else
            {
                _S1008 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_26, GiVoxelIndex_0(uint3(_S1007) >> 2U, _S1006)) + 1U] != (gi_26.frameStamp_0);
            }
            if(_S1008)
            {
                stepIt_0 = stepIt_0 + int(1);
                continue;
            }
            uint index_14 = gi_26.voxelFirst_0 + GiVoxelIndex_0(uint3(_S1007), size_14);
            GiVoxel_0 held_1 = gSetModelInstances_gGiVoxels_0[index_14];
            GiVoxel_0 kept_16 = gSetModelInstances_gGiStaticVoxels_0[index_14];
            bool _S1009;
            if((gSetModelInstances_gGiVoxels_0[index_14].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_14].albedo_0))
            {
                _S1009 = true;
            }
            else
            {
                _S1009 = (held_1.normal_0) != (kept_16.normal_0);
            }
            if(_S1009)
            {
                return true;
            }
            stepIt_0 = stepIt_0 + int(1);
        }
        return false;
    }
    return false;
}

float3 GiSurfaceBias_0(float3 normal_68, float3 view_43, bool moving_7)
{
    uint frameIndex_15 = gPushConstants_0.frameIndex_0;
    bool anchored_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        anchored_0 = (gSetModelInstances_gGi_0[frameIndex_15][int(0)].cacheRayCount_0) != 0U;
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
    float3 _S1010;
    if(anchored_0)
    {
        _S1010 = normal_68 * 0.5f;
    }
    else
    {
        _S1010 = normal_68 * 0.75f + view_43 * 1.5f;
    }
    return _S1010;
}

float3 GiSurfaceBias_1(float3 position_69, float3 normal_69, float3 view_44, out bool moving_8)
{
    bool _S1011 = GiMovingSurface_0(position_69, normal_69);
    moving_8 = _S1011;
    return GiSurfaceBias_0(normal_69, view_44, _S1011);
}

float GiWorldClipLevel_0(float3 position_70)
{
    uint _S1012 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint last_8 = 0U;
    uint clipIt_10 = 0U;
    float remaining_6 = 1.0f;
    float level_14 = 0.0f;
    for(;;)
    {
        bool _S1013;
        if(clipIt_10 < _S1012)
        {
            _S1013 = remaining_6 > 0.0f;
        }
        else
        {
            _S1013 = false;
        }
        if(_S1013)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_31 = GiClipViewAt_0(clipIt_10);
        float weight_10 = GiClipWeight_0(clip_31, position_70);
        if(weight_10 <= 0.0f)
        {
            uint _S1014 = clipIt_10 + 1U;
            last_8 = clip_31.level_1;
            clipIt_10 = _S1014;
            continue;
        }
        float _S1015 = remaining_6 * weight_10;
        float level_15 = level_14 + _S1015 * float(clip_31.level_1);
        remaining_6 = remaining_6 - _S1015;
        level_14 = level_15;
        uint _S1014 = clipIt_10 + 1U;
        last_8 = clip_31.level_1;
        clipIt_10 = _S1014;
    }
    return level_14 + remaining_6 * float(last_8);
}

uint GiFinestClipHolding_0(float3 position_71, uint clip_32)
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
        if(all((abs(position_71 - view_45.fadeCenter_1.xyz)) < (view_45.fadeExtent_1.xyz)))
        {
            return clipIt_11;
        }
        clipIt_11 = clipIt_11 + 1U;
    }
    return clip_32;
}

uint GiWorldHash_0(int3 place_17, uint level_16, uint bucket_4)
{
    return GiWorldMix_0((uint(place_17.x) * 73856093U) ^ (GiWorldMix_0((uint(place_17.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_17.z) * 83492791U) ^ (level_16 << int(3))) ^ bucket_4)))));
}

uint GiWorldKey_0(int3 place_18, uint level_17, uint bucket_5)
{
    return (GiWorldMix_0((uint(place_18.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_18.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_18.y) * 2654435761U) ^ (bucket_5 << int(5))) ^ level_17) ^ 2769414579U)))))) | 1U;
}

uint GiWorldCellWord_0(uint cell_6, uint word_5)
{
    return 8U + cell_6 * 37U + word_5;
}

void GiWorldSeed_0(uint cell_7, int3 place_19, uint level_18, uint bucket_6)
{
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    uint _S1016 = level_18 + 1U;
    if(_S1016 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {
        return;
    }
    int3 parentPlace_0 = place_19 >> int(1);
    uint _S1017 = GiWorldHash_0(parentPlace_0, _S1016, bucket_6);
    uint _S1018 = GiWorldKey_0(parentPlace_0, _S1016, bucket_6);
    uint _S1019 = gSetModelInstances_gGi_0[frameIndex_16][int(0)].worldCellCount_0;
    uint parent_0 = 4294967295U;
    uint probeIt_1 = 0U;
    for(;;)
    {
        bool _S1020;
        if(probeIt_1 < 16U)
        {
            _S1020 = parent_0 == 4294967295U;
        }
        else
        {
            _S1020 = false;
        }
        if(_S1020)
        {
        }
        else
        {
            break;
        }
        uint index_15 = (_S1017 + probeIt_1) & (_S1019 - 1U);
        uint found_7 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)] == 0U)
        {
            break;
        }
        if(found_7 == _S1018)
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
        uint _S1021 = 4U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, _S1021)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1021)];
        uint _S1022 = 16U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, _S1022)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1022)];
        wordIt_0 = wordIt_0 + 1U;
    }
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, 2U)] = min(count_9, 64U);
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, 15U)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 15U)];
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, 3U)] = min(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 3U)], 64U);
    return;
}

uint GiWorldFind_0(int3 place_20, uint level_19, uint bucket_7, bool insert_1)
{
    uint stalestAge_2;
    uint stalest_2;
    uint _S1023 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;
    uint _S1024 = GiWorldHash_0(place_20, level_19, bucket_7);
    uint key_1 = GiWorldKey_0(place_20, level_19, bucket_7);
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
        uint index_16 = (_S1024 + probeIt_2) & (_S1023 - 1U);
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
                uint _S1025;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S1025);
                GiWorldSeed_0(index_16, place_20, level_19, bucket_7);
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
    bool _S1026;
    if(stalest_3 != 4294967295U)
    {
        _S1026 = stalestAge_3 > 0U;
    }
    else
    {
        _S1026 = false;
    }
    if(_S1026)
    {
        uint keyWord_2 = GiWorldCellWord_0(stalest_3, 0U);
        uint old_1 = gSetModelInstances_gGiWorld_0[keyWord_2];
        uint previous_3;
        InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_2], gSetModelInstances_gGiWorld_0[keyWord_2], key_1, previous_3);
        if(previous_3 == old_1)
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
            uint _S1027;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S1027);
            GiWorldSeed_0(stalest_3, place_20, level_19, bucket_7);
            return stalest_3;
        }
        if(previous_3 == key_1)
        {
            return stalest_3;
        }
    }
    uint _S1028;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S1028);
    return 4294967295U;
}

float3 GiWorldWhereOf_0(uint cell_8)
{
    uint first_11 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 34U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 34U)] == 0U)
    {
        return (float3)-2.0f;
    }
    return float3(asfloat(first_11), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 35U)]), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 36U)])) - 1.0f;
}

float GiWorldReach_0(GiClipView_0 clip_33, float3 from_12, float3 to_1)
{
    uint3 size_15 = clip_33.volumeSize_1.xyz;
    float _S1029 = clip_33.volumeOrigin_1.w;
    float3 start_1 = (from_12 - clip_33.volumeOrigin_1.xyz) / _S1029;
    float3 delta_0 = (to_1 - from_12) / _S1029;
    float end_1 = length(delta_0);
    if(end_1 <= 9.99999997475242708e-07f)
    {
        return 1.0f;
    }
    float3 direction_35 = delta_0 / end_1;
    int3 _S1030 = int3(floor(start_1));
    int3 voxel_20 = _S1030;
    vector<bool,3> _S1031 = direction_35 >= 0.0f;
    int3 _S1032 = select(_S1031, (int3)int(1), (int3)int(-1));
    float3 inverse_2 = 1.0f / max(abs(direction_35), (float3)9.99999993922529029e-09f);
    float3 next_3 = select(_S1031, float3(_S1030 + int(1)) - start_1, start_1 - float3(_S1030)) * inverse_2;
    bool clear_1;
    if(!GiInside_0(_S1030, size_15))
    {
        clear_1 = true;
    }
    else
    {
        clear_1 = ((gSetModelInstances_gGiVoxels_0[clip_33.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_15)].albedo_0) >> int(24)) == 0U;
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
        float _S1033 = min(next_3.x, min(next_3.y, next_3.z));
        if(_S1033 >= end_1)
        {
            break;
        }
        bool _S1034;
        if((next_3.x) < (next_3.y))
        {
            _S1034 = (next_3.x) < (next_3.z);
        }
        else
        {
            _S1034 = false;
        }
        if(_S1034)
        {
            next_3[int(0)] = next_3[int(0)] + inverse_2.x;
            voxel_20[int(0)] = voxel_20[int(0)] + _S1032.x;
        }
        else
        {
            if((next_3.y) < (next_3.z))
            {
                next_3[int(1)] = next_3[int(1)] + inverse_2.y;
                voxel_20[int(1)] = voxel_20[int(1)] + _S1032.y;
            }
            else
            {
                next_3[int(2)] = next_3[int(2)] + inverse_2.z;
                voxel_20[int(2)] = voxel_20[int(2)] + _S1032.z;
            }
        }
        if(!GiInside_0(voxel_20, size_15))
        {
            return 1.0f;
        }
        GiVoxel_0 found_9 = gSetModelInstances_gGiVoxels_0[clip_33.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_15)];
        if(((gSetModelInstances_gGiVoxels_0[clip_33.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_15)].albedo_0) >> int(24)) != 0U)
        {
            bool _S1035;
            if(!clear_1)
            {
                _S1035 = (dot(GiVoxelNormal_0(found_9.normal_0), direction_35)) > -0.5f;
            }
            else
            {
                _S1035 = false;
            }
            if(_S1035)
            {
                stepIt_1 = stepIt_1 + 1U;
                continue;
            }
            return _S1033 / end_1;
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
        uint _S1036 = wordIt_1 * 2U;
        halves_0[_S1036] = pair_0.x;
        halves_0[_S1036 + 1U] = pair_0.y;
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
        uint _S1037 = faceIt_0 * 3U;
        faces_2[faceIt_0] = float3(halves_0[_S1037], halves_0[_S1037 + 1U], halves_0[_S1037 + 2U]);
        faceIt_0 = faceIt_0 + 1U;
    }
    return;
}

void GiWorldLoadFaces_0(uint cell_9, out float3  faces_3[int(6)], uint first_12)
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
        uint _S1038 = wordIt_2 / 4U;
        uint _S1039 = wordIt_2 % 4U;
        uint _S1040;
        if(wordIt_2 < 9U)
        {
            _S1040 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, first_12 + wordIt_2)];
        }
        else
        {
            _S1040 = 0U;
        }
        words_1[_S1038][_S1039] = _S1040;
        wordIt_2 = wordIt_2 + 1U;
    }
    GiCacheUnpackFaces_0(words_1, faces_3);
    return;
}

float GiWorldLevelFaces_0(float3 position_72, float3 normal_70, uint bucket_8, uint level_20, GiClipView_0 clip_34, float3 lifted_0, float lift_0, float share_13, inout float3  sum_5[int(6)])
{
    float side_2 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_20);
    float3 coordinate_11 = position_72 / side_2 - 0.5f;
    int3 _S1041 = int3(floor(coordinate_11));
    float3 _S1042 = coordinate_11 - float3(_S1041);
    uint _S1043 = min(bucket_8, 5U) / 2U;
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
    uint cornerIt_10 = 0U;
    float weightSum_0 = 0.0f;
    for(;;)
    {
        if(cornerIt_10 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_9 = int3(int(cornerIt_10 & 1U), int((cornerIt_10 >> int(1)) & 1U), int(cornerIt_10 >> int(2)));
        float3 weights_10 = lerp(1.0f - _S1042, _S1042, float3(corner_9));
        weights_10[_S1043] = 1.0f;
        float weight_11 = weights_10.x * weights_10.y * weights_10.z;
        if(weight_11 <= 0.0f)
        {
            cornerIt_10 = cornerIt_10 + 1U;
            continue;
        }
        int3 _S1044 = _S1041 + corner_9;
        uint cell_10 = GiWorldFind_0(_S1044, level_20, bucket_8, false);
        if(cell_10 == 4294967295U)
        {
            cornerIt_10 = cornerIt_10 + 1U;
            continue;
        }
        float3 where_0 = GiWorldWhereOf_0(cell_10);
        float3 where_1;
        if((where_0.x) < -1.0f)
        {
            where_1 = (float3)0.5f;
        }
        else
        {
            where_1 = where_0;
        }
        float weight_12 = weight_11 * saturate((0.75f - abs(coordinate_11[_S1043] + 0.5f - float(_S1041[_S1043] + corner_9[_S1043]) - where_1[_S1043])) / 0.5f);
        if(weight_12 <= 0.0f)
        {
            cornerIt_10 = cornerIt_10 + 1U;
            continue;
        }
        float weight_13 = weight_12 * min(float(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, 3U)]) / 16.0f, 1.0f) * saturate((192.0f - float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, 1U)])) / 128.0f);
        if(weight_13 <= 0.0f)
        {
            cornerIt_10 = cornerIt_10 + 1U;
            continue;
        }
        float3 target_2 = (float3(_S1044) + where_1) * side_2;
        float weight_14 = weight_13 * GiWorldReach_0(clip_34, lifted_0, target_2 + normal_70 * (lift_0 - dot(target_2 - position_72, normal_70)));
        if(weight_14 <= 0.0f)
        {
            cornerIt_10 = cornerIt_10 + 1U;
            continue;
        }
        float3  cellFaces_0[int(6)];
        GiWorldLoadFaces_0(cell_10, cellFaces_0, 16U);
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
        cornerIt_10 = cornerIt_10 + 1U;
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
        sum_5[faceIt_1] = sum_5[faceIt_1] + levelSum_0[faceIt_1] * (share_13 * covered_4 / weightSum_0);
        faceIt_1 = faceIt_1 + 1U;
    }
    return covered_4;
}

bool GiWorldFaces_0(float3 position_73, float3 normal_71, out float3  faces_4[int(6)], out float confidence_0)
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
    uint frameIndex_17 = gPushConstants_0.frameIndex_0;
    bool _S1045;
    if(Skipped_0(4U))
    {
        _S1045 = true;
    }
    else
    {
        _S1045 = (gSetModelInstances_gGi_0[frameIndex_17][int(0)].worldOn_0) == 0U;
    }
    if(_S1045)
    {
        return false;
    }
    uint _S1046 = gSetModelInstances_gGi_0[frameIndex_17][int(0)].worldLevelCount_0 - 1U;
    float _S1047 = min(GiWorldClipLevel_0(position_73), float(_S1046));
    uint _S1048 = GiWorldBucket_0(normal_71);
    uint lower_0 = uint(floor(_S1047));
    float _S1049 = _S1047 - float(lower_0);
    GiClipView_0 clip_35 = GiClipViewAt_0(GiFinestClipHolding_0(position_73, gSetModelInstances_gGi_0[frameIndex_17][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_35.volumeOrigin_1.w;
    float3 _S1050 = position_73 + normal_71 * lift_1;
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
        uint _S1051 = min(lower_0 + passIt_0, _S1046);
        float share_14;
        if(passIt_0 == 0U)
        {
            share_14 = 1.0f - _S1049;
        }
        else
        {
            share_14 = _S1049;
        }
        if(share_14 <= 0.0f)
        {
            passIt_0 = passIt_0 + 1U;
            continue;
        }
        float _S1052 = GiWorldLevelFaces_0(position_73, normal_71, _S1048, _S1051, clip_35, _S1050, lift_1, share_14, faces_4);
        confidence_0 = confidence_0 + share_14 * _S1052;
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

GiSample_0 GiWorldBlend_0(GiSample_0 sample_10, float3 position_74, float3 normal_72)
{
    GiSample_0 _S1053 = sample_10;
    float3  faces_5[int(6)];
    float confidence_1;
    bool _S1054 = GiWorldFaces_0(position_74, normal_72, faces_5, confidence_1);
    if(!_S1054)
    {
        return _S1053;
    }
    float keep_0;
    if(_S1053.valid_1)
    {
        keep_0 = 1.0f - confidence_1;
    }
    else
    {
        keep_0 = 0.0f;
    }
    float take_0 = 1.0f - keep_0;
    _S1053.r_6 = _S1053.r_6 * keep_0 + float4(faces_5[int(0)].x, faces_5[int(1)].x, faces_5[int(2)].x, faces_5[int(3)].x) * take_0;
    _S1053.g_1 = _S1053.g_1 * keep_0 + float4(faces_5[int(0)].y, faces_5[int(1)].y, faces_5[int(2)].y, faces_5[int(3)].y) * take_0;
    _S1053.b_2 = _S1053.b_2 * keep_0 + float4(faces_5[int(0)].z, faces_5[int(1)].z, faces_5[int(2)].z, faces_5[int(3)].z) * take_0;
    _S1053.z_0 = _S1053.z_0 * keep_0 + float4(faces_5[int(4)].x, faces_5[int(5)].x, faces_5[int(4)].y, faces_5[int(5)].y) * take_0;
    _S1053.last_4.xy = _S1053.last_4.xy * keep_0 + float2(faces_5[int(4)].z, faces_5[int(5)].z) * take_0;
    _S1053.valid_1 = true;
    return _S1053;
}

GiSample_0 GiSampleSurface_0(float3 position_75, float3 normal_73, float3 view_46, GiSeen_0 seen_10, bool retry_0, out bool moving_9, bool world_0)
{
    float3 bias_5 = GiSurfaceBias_1(position_75, normal_73, view_46, moving_9);
    GiSample_0 sample_11 = GiSampleAt_0(position_75, normal_73, bias_5, seen_10);
    bool _S1055;
    if(retry_0)
    {
        _S1055 = !sample_11.valid_1;
    }
    else
    {
        _S1055 = false;
    }
    if(_S1055)
    {
        _S1055 = sample_11.inside_0;
    }
    else
    {
        _S1055 = false;
    }
    GiSample_0 sample_12;
    if(_S1055)
    {
        sample_12 = GiSampleAt_0(position_75, normal_73, bias_5 * 2.0f, seen_10);
    }
    else
    {
        sample_12 = sample_11;
    }
    if(world_0)
    {
        _S1055 = !moving_9;
    }
    else
    {
        _S1055 = false;
    }
    if(_S1055)
    {
        GiSample_0 _S1056 = GiWorldBlend_0(sample_12, position_75, normal_73);
        sample_12 = _S1056;
    }
    return sample_12;
}

void GiMarkSeenHit_0(float3 position_76, float3 bias_6, float width_7)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) == 0U)
    {
        return;
    }
    uint _S1057 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_12 = 0U;
    float remaining_7 = 1.0f;
    for(;;)
    {
        bool _S1058;
        if(clipIt_12 < _S1057)
        {
            _S1058 = remaining_7 > 0.0f;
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
        GiClipView_0 clip_36 = GiClipViewAt_0(clipIt_12);
        float weight_15 = GiClipWeight_0(clip_36, position_76);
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
        float _S1059 = clip_36.volumeOrigin_1.w;
        bool _S1060;
        if(width_7 > _S1059)
        {
            _S1060 = true;
        }
        else
        {
            uint _S1061 = clip_36.frameStamp_1 % period_0;
            _S1060 = _S1061 != 0U;
        }
        if(_S1060)
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        int3 _S1062 = int3(floor((position_76 + bias_6 * _S1059 - clip_36.volumeOrigin_1.xyz) / _S1059 / 4.0f));
        uint3 blocks_0 = GiLevelVoxels_0(clip_36.volumeSize_1.xyz, 2U);
        if(!GiInside_0(_S1062, blocks_0))
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        uint index_17 = clip_36.flagFirst_1 + GiVoxelIndex_0(uint3(_S1062), blocks_0) * 3U + 2U;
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
    float _S1063;
    if(sample_13.valid_1)
    {
        _S1063 = saturate(sample_13.last_4.w / 0.20000000298023224f);
    }
    else
    {
        _S1063 = 0.0f;
    }
    return _S1063;
}

float2 TracedRandom_1(uint2 pixel_11)
{
    return TracedRandom_0(pixel_11, TracedFrame_0());
}

GiScreen_0 GiScreenNone_0()
{
    float4x4 _S1064 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1065 = (float4)0.0f;
    ViewData_0 _S1066 = { _S1064, _S1065, _S1064, _S1065, _S1064, _S1065, _S1065, 0.0f, 0.0f, 0.0f, 0U, 0U, 0U, 0U, 0U };
    int2 _S1067 = (int2)int(0);
    float3 _S1068 = (float3)0.0f;
    GiScreen_0 screen_6;
    screen_6.valid_0 = false;
    screen_6.view_12 = _S1066;
    screen_6.pixel_0 = _S1067;
    screen_6.position_8 = _S1068;
    screen_6.normal_11 = _S1068;
    screen_6.metersPerPixel_0 = 0.0f;
    screen_6.turn_0 = 0U;
    screen_6.around_0 = _S1068;
    screen_6.valid_0 = false;
    screen_6.around_0 = (float3)-1.0f;
    return screen_6;
}

float3 TracedNearLight_0(GiData_0 gi_27, float3 position_77, float3 normal_74, float bias_7, float voxel_21, float3 fallback_0)
{
    float2 _S1069 = TracedRandom_1(gFragmentPixel_0 + uint2(17U, 59U));
    float3 t_8;
    float3 b_7;
    ShadowBasis_0(normal_74, t_8, b_7);
    float3 _S1070 = (float3)0.0f;
    uint rayIt_0 = 0U;
    float3 light_26 = _S1070;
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
        float2 u_8 = frac(_S1069 + float(rayIt_0) * float2(0.75487768650054932f, 0.56984031200408936f));
        float _S1071 = 6.2831854820251465f * u_8.y;
        float2 disk_1 = sqrt(u_8.x) * float2(cos(_S1071), sin(_S1071));
        float4 ray_5 = GiNearTrace_1(gi_27, position_77, normal_74, normalize(disk_1.x * t_8 + disk_1.y * b_7 + sqrt(max(1.0f - dot(disk_1, disk_1), 0.0f)) * normal_74), bias_7, voxel_21, false, GiScreenNone_0());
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

void TracedIndirect_0(float3 position_78, float3 normal_75, float3 direction_36, float roughness_24, float3 nearNormal_1, float nearBias_1, float width_8, out float3 indirect_2, out float3 specularRadiance_0)
{
    float3 reflected_2 = DominantDirection_0(normal_75, reflect(direction_36, normal_75), roughness_24);
    specularRadiance_0 = EnvironmentRadiance_1(int(0), reflected_2, roughness_24);
    bool _S1072 = TracedIndirectSeen_0(position_78, normal_75, indirect_2);
    if(_S1072)
    {
        float3 luminance_0 = float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f);
        specularRadiance_0 = lerp(specularRadiance_0 * saturate(dot(indirect_2, luminance_0) / max(dot(EnvironmentIrradiance_0(int(0), normal_75), luminance_0), 9.9999997473787516e-05f)), indirect_2, (float3)smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_24));
        if(TracedGlossyHere_0())
        {
            return;
        }
        GiData_0 _S1073 = GiClip_0(0U);
        uint clipIt_13 = 0U;
        for(;;)
        {
            if(clipIt_13 < (_S1073.clipCount_0))
            {
            }
            else
            {
                break;
            }
            GiData_0 clip_37 = GiClip_0(clipIt_13);
            int3 _S1074 = int3(floor(GiVoxelCoordinate_0(clip_37, position_78 + normal_75 * (0.5f * clip_37.volumeOrigin_0.w), 0U)));
            if(!GiInside_0(_S1074, GiLevelSize_0(clip_37, 0U)))
            {
                clipIt_13 = clipIt_13 + 1U;
                continue;
            }
            GiSample_0 held_2 = GiSampleVoxel_0(GiClipViewAt_0(clipIt_13), _S1074);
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
        voxel_22 = GiNearVoxelSize_0(position_78);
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
    bool _S1075;
    if(single_0)
    {
        bool _S1076 = GiHitSample_0(gi_28, position_78, nearNormal_1, position_78 - direction_36, sample_14);
        _S1075 = _S1076;
    }
    else
    {
        _S1075 = false;
    }
    if(!_S1075)
    {
        GiSeen_0 _S1077 = GiSeenNone_0();
        GiSeen_0 seen_11;
        if(!single_0)
        {
            GiSeen_0 _S1078 = GiSeenAt_0(position_78, normal_75);
            seen_11 = _S1078;
        }
        else
        {
            seen_11 = _S1077;
        }
        GiSample_0 _S1079 = GiSampleSurface_0(position_78, normal_75, - direction_36, seen_11, voxel_22 <= 0.0f, moving_10, false);
        sample_14 = _S1079;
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
        GiMarkSeenHit_0(position_78, GiSurfaceBias_0(normal_75, - direction_36, false), width_8);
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
    float3 _S1080;
    if(sample_14.valid_1)
    {
        _S1080 = GiEvaluate_0(sample_14, normal_75);
    }
    else
    {
        float _S1081;
        if(sample_14.inside_0)
        {
            _S1081 = 0.0f;
        }
        else
        {
            _S1081 = -1.0f;
        }
        _S1080 = (float3)_S1081;
    }
    indirect_2 = _S1080;
    if((_S1080.x) >= 0.0f)
    {
        if(trust_0 < 1.0f)
        {
            float3 _S1082 = TracedNearLight_0(gi_28, position_78, nearNormal_1, nearBias_1, voxel_22, indirect_2);
            indirect_2 = lerp(_S1082, indirect_2, (float3)trust_0);
        }
        specularRadiance_0 = lerp(indirect_2, GiEvaluate_0(sample_14, reflected_2), (float3)trust_0);
    }
    else
    {
        indirect_2 = EnvironmentIrradiance_0(int(0), normal_75);
    }
    return;
}

float TracedGlossyDensity_0(float3 normal_76, float3 view_47, float alpha_6, float3 direction_37)
{
    if((dot(normal_76, direction_37)) <= 0.0f)
    {
        return 0.0f;
    }
    float _S1083 = max(dot(normal_76, view_47), 9.9999997473787516e-05f);
    float nDotH_3 = saturate(dot(normal_76, normalize(view_47 + direction_37)));
    float alpha2_2 = alpha_6 * alpha_6;
    float d_11 = nDotH_3 * nDotH_3 * (alpha2_2 - 1.0f) + 1.0f;
    return 2.0f * _S1083 / (_S1083 + sqrt(alpha2_2 + (1.0f - alpha2_2) * _S1083 * _S1083)) * alpha2_2 / (3.1415927410125732f * d_11 * d_11) / (4.0f * _S1083);
}

float3 TracedLobeLights_0(TracedLobe_0 at_24)
{
    uint frameIndex_18 = gPushConstants_0.frameIndex_0;
    bool cells_4;
    uint2 _S1084 = TracedLightRange_0(at_24.position_37, cells_4);
    float _S1085 = 0.0010000000474974513f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].exposure_1, 9.99999997475242708e-07f);
    float3 _S1086 = (float3)0.0f;
    uint lightIt_3 = 0U;
    float3 total_6 = _S1086;
    for(;;)
    {
        if(lightIt_3 < (_S1084.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_5;
        if(cells_4)
        {
            lightIndex_5 = gSetModelInstances_gGiLightIndices_0[frameIndex_18].Load(_S1084.x + lightIt_3);
        }
        else
        {
            lightIndex_5 = lightIt_3;
        }
        LightData_0 light_27 = gSetModelInstances_gLights_0.Load(lightIndex_5);
        float3 toLight_12;
        float falloff_1 = LightFalloff_0(light_27, at_24.position_37, toLight_12);
        bool _S1087;
        if(falloff_1 <= 0.0f)
        {
            _S1087 = true;
        }
        else
        {
            _S1087 = (dot(at_24.geometryNormal_7, toLight_12)) <= 0.0f;
        }
        if(_S1087)
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 gives_0 = at_24.through_4 * TracedGlossyDensity_0(at_24.normal_34, at_24.view_35, at_24.alpha_1, toLight_12) * light_27.intensity_0.xyz * falloff_1;
        if(!((dot(gives_0, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f))) >= _S1085))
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
            reach_5 = distance(light_27.positionRange_0.xyz, at_24.position_37) - at_24.push_0;
        }
        float _S1088 = ShadowOccluder_0(at_24.position_37 + at_24.geometryNormal_7 * at_24.push_0, toLight_12, reach_5, true);
        if(_S1088 >= 0.0f)
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        total_6 = total_6 + gives_0;
        lightIt_3 = lightIt_3 + 1U;
    }
    return total_6;
}

float EmitterWalk_0(float3 position_79, float3 normal_77, float3 point_13, out uint triangle_3)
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
        uint _S1089 = node_2 + 1U;
        EmitterNode_0 firstNode_0 = gSetGlobalBuffers_gEmitterTree_0.Load(_S1089);
        EmitterNode_0 secondNode_0 = gSetGlobalBuffers_gEmitterTree_0.Load(second_1);
        float first_13 = EmitterImportance_0(firstNode_0, position_79, normal_77);
        float other_5 = EmitterImportance_0(secondNode_0, position_79, normal_77);
        float _S1090 = first_13 + other_5;
        if(!(_S1090 > 0.0f))
        {
            return 0.0f;
        }
        float3 _S1091 = (float3)0.0f;
        float3 _S1092 = max(max(firstNode_0.low_0.xyz - point_13, point_13 - firstNode_0.high_0.xyz), _S1091);
        float3 _S1093 = max(max(secondNode_0.low_0.xyz - point_13, point_13 - secondNode_0.high_0.xyz), _S1091);
        bool toFirst_0 = (dot(_S1092, _S1092)) <= (dot(_S1093, _S1093));
        float _S1094;
        if(toFirst_0)
        {
            _S1094 = first_13;
        }
        else
        {
            _S1094 = other_5;
        }
        float probability_4 = probability_3 * (_S1094 / _S1090);
        if(toFirst_0)
        {
            node_2 = _S1089;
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

float EmitterDensity_0(float3 position_80, float3 normal_78, float3 point_14)
{
    uint triangle_4;
    float probability_5 = EmitterWalk_0(position_80, normal_78, point_14, triangle_4);
    if(!(probability_5 > 0.0f))
    {
        return 0.0f;
    }
    EmitterTriangle_0 emitter_1 = gSetGlobalBuffers_gEmitters_0.Load(triangle_4);
    float3 across_5 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S1095 = max(length(across_5), 1.00000000317107685e-30f);
    float3 offset_7 = point_14 - position_80;
    float distance2_2 = dot(offset_7, offset_7);
    float cosine_5 = - dot(across_5 / _S1095, offset_7 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));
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
        cosine_6 = probability_5 / (0.5f * _S1095) * distance2_2 / cosine_6;
    }
    else
    {
        cosine_6 = 0.0f;
    }
    return cosine_6;
}

float3 TracedGlossyEmitters_0(float3 position_81, float3 geometryNormal_12, float3 normal_79, float3 view_48, float alpha_7, float push_2, float nearest2_5, float3 take_1, float least_2, uint2 pixel_12, bool balanced_0)
{
    EmitterRandom_0 random_12 = EmitterRandomAt_0(pixel_12 ^ uint2(32586U, 7047U), TracedFrame_0());
    EmitterReservoir_0 reservoir_5 = EmitterEmpty_0();
    EmitterPoint_0 chosen_2;
    float3 _S1096 = (float3)0.0f;
    chosen_2.position_52 = _S1096;
    chosen_2.normal_52 = _S1096;
    chosen_2.emission_7 = _S1096;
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
        uint triangle_5 = EmitterPick_0(random_12, position_81, normal_79, probability_6);
        float2 barycentrics_6 = EmitterBarycentrics_0(random_12);
        if(triangle_5 == 4294967295U)
        {
            candidateIt_3 = candidateIt_3 + 1U;
            continue;
        }
        EmitterPoint_0 point_15 = EmitterPointAt_0(triangle_5, barycentrics_6);
        float3 offset_8 = point_15.position_52 - position_81;
        float distance2_3 = dot(offset_8, offset_8);
        float3 toPoint_4 = offset_8 * rsqrt(max(distance2_3, 1.00000000317107685e-30f));
        float emitted_2 = - dot(point_15.normal_52, toPoint_4);
        float emitted_3;
        if(point_15.doubleSided_0)
        {
            emitted_3 = abs(emitted_2);
        }
        else
        {
            emitted_3 = emitted_2;
        }
        float lobe_3;
        if((dot(geometryNormal_12, toPoint_4)) > 0.0f)
        {
            lobe_3 = TracedGlossyDensity_0(normal_79, view_48, alpha_7, toPoint_4);
        }
        else
        {
            lobe_3 = 0.0f;
        }
        float gives_1 = lobe_3 * max(emitted_3, 0.0f) / max(distance2_3, nearest2_5);
        float target_3 = EmitterLuminance_0(point_15.emission_7) * gives_1;
        bool _S1097 = EmitterReservoir_Add_0(reservoir_5, triangle_5, barycentrics_6, target_3, target_3 * point_15.area_1 / max(probability_6, 1.00000000317107685e-30f), random_12);
        float chosenGives_1;
        float chosenLobe_1;
        if(_S1097)
        {
            chosen_2 = point_15;
            chosenGives_1 = gives_1;
            chosenLobe_1 = lobe_3;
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
        return _S1096;
    }
    float3 estimate_0 = chosen_2.emission_7 * chosenGives_0 * reservoir_5.weight_7;
    float3 estimate_1;
    if(balanced_0)
    {
        float light_28 = EmitterDensity_0(position_81, normal_79, chosen_2.position_52);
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
        float _S1098 = EmitterRandom_Next_0(random_12);
        if(!(_S1098 < chance_0))
        {
            return _S1096;
        }
        estimate_1 = estimate_1 / chance_0;
    }
    float3 origin_22 = position_81 + geometryNormal_12 * push_2;
    float3 ray_6 = chosen_2.position_52 - origin_22;
    float span_2 = length(ray_6);
    float _S1099 = ShadowOccluder_0(origin_22, ray_6 / max(span_2, 1.00000000317107685e-30f), span_2 * 0.99900001287460327f, (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).movingBvh_1) != 0U);
    if(_S1099 >= 0.0f)
    {
        return _S1096;
    }
    return estimate_1;
}

float3 TracedPath_0(GlassPath_0 path_2, TracedCone_0 cone_4, float traveled_0, float roughness_25, uint queryCount_0, bool reflection_1, TracedLobe_0 lobe_4, float3 take_2, float least_3, out float t_9, out bool valid_3, out bool moving_11, out float3 highlights_0, out float3 own_0)
{
    uint lastDrawn_0;
    uint lobeIt_0;
    uint lobeCount_0;
    uint requestIt_0;
    bool reached_0;
    bool mirror_0;
    bool _S1100;
    bool _S1101;
    bool _S1102;
    bool _S1103;
    bool _S1104;
    bool fromGlass_1;
    bool _S1105;
    bool _S1106;
    bool mirroring_0;
    bool going_0;
    float3 light_29;
    float3 direction_38;
    float3 light_30;
    float share_15;
    GlassPath_0 _S1107 = path_2;
    TracedCone_0 _S1108 = cone_4;
    uint _S1109 = gPushConstants_0.frameIndex_0;
    float3 _S1110 = (float3)0.0f;
    t_9 = 60000.0f;
    valid_3 = false;
    moving_11 = false;
    bool _S1111 = !reflection_1;
    BvhHit_0 _S1112 = BvhNothing_0(1.00000001504746622e+30f);
    gTracedHitEmission_0 = _S1110;
    gTracedHitEmitter_0 = false;
    TracedLobe_0  lobes_0[int(5)];
    lobes_0[int(0)] = lobe_4;
    uint lastDrawn_1;
    if(lobe_4.drawn_3)
    {
        lastDrawn_1 = 0U;
    }
    else
    {
        lastDrawn_1 = 4294967295U;
    }
    uint _S1113 = MetalBounceCount_0(reflection_1);
    TracedCone_0 mirrorCone_0 = _S1108;
    TracedIndirectRequest_0 _S1114 = TracedIndirectNone_0();
    TracedIndirectRequest_0  requests_0[int(2)];
    requests_0[int(0)] = _S1114;
    requests_0[int(1)] = _S1114;
    bool going_1 = true;
    bool mirroring_1 = false;
    float3 mirrorOrigin_0 = _S1110;
    float3 mirrorDirection_0 = _S1110;
    BvhHit_0 hit_18 = _S1112;
    bool fromGlass_2 = _S1111;
    float3 mirrorWeight_0 = _S1110;
    uint queryIt_0 = 0U;
    uint bounceIt_0 = queryCount_0;
    uint bouncesLeft_0 = _S1113;
    uint lobeCount_1 = 1U;
    float _S1115 = traveled_0;
    float3 light_31 = _S1110;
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
        float _S1116 = _S1115;
        [loop]
        for(;;)
        {
            bool _S1117;
            if(queryIt_1 < lobeIt_0)
            {
                if(going_1)
                {
                    _S1117 = true;
                }
                else
                {
                    _S1117 = mirroring_2;
                }
            }
            else
            {
                _S1117 = false;
            }
            if(_S1117)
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
            bool _S1118 = GlassReflectionsOn_0();
            if(_S1118)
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
                light_29 = _S1107.origin_14;
            }
            if(reached_0)
            {
                direction_38 = mirrorDirection_1;
            }
            else
            {
                direction_38 = _S1107.direction_25;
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
            BvhHit_0 _S1119 = BvhTraceInstances_0(light_29, direction_38, 1.00000001504746622e+30f, false, 3U | lobeCount_0, instance_8);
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
                _S1100 = true;
            }
            else
            {
                _S1100 = !mirror_0;
            }
            if(reached_0)
            {
                uint _S1120 = queryIt_1 + 1U;
                bool _S1121 = reached_0;
                reached_0 = _S1100;
                mirror_0 = _S1121;
                hit_18 = _S1119;
                mirroring_0 = false;
                queryIt_0 = _S1120;
                break;
            }
            bool _S1122 = queryIt_1 == 0U;
            if(_S1122)
            {
                _S1101 = BvhHitSomething_0(_S1119);
            }
            else
            {
                _S1101 = false;
            }
            if(_S1101)
            {
                t_9 = _S1119.t_0;
            }
            TracedLobe_0 bounce_4;
            if(!mirror_0)
            {
                _S1102 = bouncesLeft_1 > 0U;
            }
            else
            {
                _S1102 = false;
            }
            if(_S1102)
            {
                _S1103 = (queryIt_1 + 1U) < lobeIt_0;
            }
            else
            {
                _S1103 = false;
            }
            if(_S1103)
            {
                bool _S1123 = TracedMirror_0(_S1107, _S1119, lobeCount_2 - 1U, _S1108.width_3 + _S1108.spread_3 * (_S1116 + _S1119.t_0), bounce_4);
                _S1104 = _S1123;
            }
            else
            {
                _S1104 = false;
            }
            float3 mirrorDirection_2;
            float3 mirrorWeight_2;
            if(_S1104)
            {
                uint _S1124 = bouncesLeft_1 - 1U;
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S1119.moves_0;
                }
                moving_11 = fromGlass_1;
                float _S1125 = _S1108.width_3 + _S1108.spread_3 * (_S1116 + _S1119.t_0);
                _S1108.width_3 = _S1125;
                bounce_4.push_0 = max(1.5f * _S1125, 9.9999997473787516e-05f * _S1119.t_0);
                _S1108.spread_3 = _S1108.spread_3 + bounce_4.alpha_1;
                lobes_0[lobeCount_2] = bounce_4;
                uint _S1126 = lobeCount_2 + 1U;
                going_0 = true;
                mirroring_0 = false;
                light_30 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                reached_1 = false;
                fromGlass_3 = false;
                mirrorWeight_2 = mirrorWeight_1;
                lastDrawn_0 = lobeCount_2;
                bouncesLeft_1 = _S1124;
                lobeCount_2 = _S1126;
                _S1116 = 0.0f;
                uint _S1127 = queryIt_1 + 1U;
                going_1 = going_0;
                mirroring_2 = mirroring_0;
                mirrorOrigin_1 = light_30;
                mirrorDirection_1 = mirrorDirection_2;
                mirror_1 = reached_0;
                hit_19 = _S1119;
                mirrorWeight_1 = mirrorWeight_2;
                queryIt_1 = _S1127;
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
                    fromGlass_1 = _S1119.moves_0;
                }
                moving_11 = fromGlass_1;
                GlassSurface_0 surface_16 = GlassSurfaceAt_0(_S1107.origin_14, _S1107.direction_25, _S1119, _S1109);
                if(reflection_1)
                {
                    _S1105 = _S1122;
                }
                else
                {
                    _S1105 = false;
                }
                if(_S1105)
                {
                    if(TransmissionSolid_0(surface_16.material_0.transmission_0.y))
                    {
                        _S1106 = !_S1119.frontFace_0;
                    }
                    else
                    {
                        _S1106 = false;
                    }
                    _S1107.inside_2 = _S1106;
                    if(_S1106)
                    {
                        light_30 = surface_16.material_0.attenuationColor_0.xyz;
                    }
                    else
                    {
                        light_30 = (float3)1.0f;
                    }
                    _S1107.attenuationColor_2 = light_30;
                    if(_S1107.inside_2)
                    {
                        share_15 = surface_16.material_0.transmission_0.z;
                    }
                    else
                    {
                        share_15 = 0.0f;
                    }
                    _S1107.attenuationDistance_1 = share_15;
                    if(!_S1107.inside_2)
                    {
                        mirroring_0 = !_S1118;
                    }
                    else
                    {
                        mirroring_0 = false;
                    }
                    if(mirroring_0)
                    {
                        float glassRoughness_0;
                        if(((surface_16.material_0.flags_0) & 32U) != 0U)
                        {
                            TextureView_0 textureView_4 = gSetMaterial_gTextureViews_0.Load(surface_16.material_0.metallicRoughnessView_0);
                            float4 _S1128 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_16.texCoord01_9), 0.0f);
                            glassRoughness_0 = surface_16.material_0.roughness_0 * _S1128.x;
                        }
                        else
                        {
                            glassRoughness_0 = surface_16.material_0.roughness_0;
                        }
                        float _S1129 = max(dot(surface_16.normal_40, - _S1107.direction_25), 9.9999997473787516e-05f);
                        requests_0[int(0)].wanted_0 = true;
                        requests_0[int(0)].position_38 = surface_16.position_40;
                        requests_0[int(0)].normal_35 = surface_16.normal_40;
                        requests_0[int(0)].direction_23 = _S1107.direction_25;
                        requests_0[int(0)].roughness_17 = glassRoughness_0;
                        requests_0[int(0)].nearNormal_0 = surface_16.normal_40;
                        requests_0[int(0)].nearBias_0 = 0.0f;
                        requests_0[int(0)].width_4 = -1.0f;
                        requests_0[int(0)].diffuse_1 = _S1110;
                        requests_0[int(0)].specular_1 = EnvironmentBrdf_0((float3)surface_16.f0_5, 1.0f, glassRoughness_0, _S1129);
                    }
                }
                float _S1130 = _S1116 + _S1119.t_0;
                if(_S1118)
                {
                    _S1106 = !_S1107.inside_2;
                }
                else
                {
                    _S1106 = false;
                }
                if(_S1106)
                {
                    float fresnel_1 = FresnelSchlick_0((float3)surface_16.f0_5, 1.0f, saturate(dot(- _S1107.direction_25, surface_16.normal_40))).x;
                    if(TransmissionSolid_0(surface_16.material_0.transmission_0.y))
                    {
                        share_15 = fresnel_1;
                    }
                    else
                    {
                        share_15 = 2.0f * fresnel_1 / (1.0f + fresnel_1);
                    }
                    uint _S1131 = lobeIt_0 + 1U;
                    float3 _S1132 = surface_16.position_40 + surface_16.normal_40 * surface_16.eps_0;
                    float3 _S1133 = reflect(_S1107.direction_25, surface_16.normal_40);
                    float3 _S1134 = _S1107.throughput_0 * share_15;
                    mirrorCone_0 = _S1108;
                    mirrorCone_0.width_3 = mirrorCone_0.width_3 + _S1108.spread_3 * _S1130;
                    mirroring_0 = true;
                    light_30 = _S1132;
                    mirrorDirection_2 = _S1133;
                    mirrorWeight_2 = _S1134;
                    requestIt_0 = _S1131;
                }
                else
                {
                    mirroring_0 = false;
                    light_30 = mirrorOrigin_1;
                    mirrorDirection_2 = mirrorDirection_1;
                    mirrorWeight_2 = mirrorWeight_1;
                    requestIt_0 = lobeIt_0;
                }
                bool _S1135 = GlassPathStep_0(_S1107, surface_16, _S1109, true);
                if(!_S1135)
                {
                    valid_3 = true;
                    going_0 = false;
                }
                else
                {
                    going_0 = mirror_0;
                }
                fromGlass_1 = true;
                share_15 = _S1130;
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
                share_15 = _S1116;
            }
            reached_1 = _S1100;
            fromGlass_3 = fromGlass_1;
            lobeIt_0 = requestIt_0;
            _S1116 = share_15;
            uint _S1127 = queryIt_1 + 1U;
            going_1 = going_0;
            mirroring_2 = mirroring_0;
            mirrorOrigin_1 = light_30;
            mirrorDirection_1 = mirrorDirection_2;
            mirror_1 = reached_0;
            hit_19 = _S1119;
            mirrorWeight_1 = mirrorWeight_2;
            queryIt_1 = _S1127;
        }
        requests_0[int(1)] = _S1114;
        if(reached_0)
        {
            if(mirror_0)
            {
                light_29 = mirrorOrigin_1;
            }
            else
            {
                light_29 = _S1107.origin_14;
            }
            if(mirror_0)
            {
                direction_38 = mirrorDirection_1;
            }
            else
            {
                direction_38 = _S1107.direction_25;
            }
            float3 seen_12;
            bool _S1136 = !mirror_0;
            if(_S1136)
            {
                _S1100 = _S1111;
            }
            else
            {
                _S1100 = false;
            }
            if(_S1100)
            {
                _S1101 = lobeCount_2 == 1U;
            }
            else
            {
                _S1101 = false;
            }
            if(_S1101)
            {
                _S1102 = BvhHitSomething_0(hit_18);
            }
            else
            {
                _S1102 = false;
            }
            if(_S1102)
            {
                _S1103 = !hit_18.capped_0;
            }
            else
            {
                _S1103 = false;
            }
            if(_S1103)
            {
                bool _S1137 = TracedScreenSeen_0(light_29 + direction_38 * hit_18.t_0, hit_18.normal_2, direction_38, (hit_18.flags_3) >> 8U, seen_12);
                _S1104 = _S1137;
            }
            else
            {
                _S1104 = false;
            }
            if(_S1104)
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
                light_30 = light_31 + _S1107.throughput_0 * seen_12;
                lobeCount_0 = lobeCount_2;
            }
            else
            {
                if(_S1136)
                {
                    _S1108.width_3 = _S1108.width_3 + _S1108.spread_3 * _S1116;
                }
                float shadedT_0;
                bool shadedValid_0;
                bool shadedMoving_0;
                TracedCone_0 _S1138;
                if(mirror_0)
                {
                    _S1138 = mirrorCone_0;
                }
                else
                {
                    _S1138 = _S1108;
                }
                if(mirror_0)
                {
                    share_15 = 0.0f;
                }
                else
                {
                    share_15 = roughness_25;
                }
                if(mirror_0)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = fromGlass_3;
                }
                float3 radiance_14 = TracedShade_0(hit_18, light_29, direction_38, _S1138, share_15, fromGlass_1, shadedT_0, shadedValid_0, shadedMoving_0, requests_0[int(1)]);
                if(moving_11)
                {
                    _S1105 = true;
                }
                else
                {
                    _S1105 = shadedMoving_0;
                }
                moving_11 = _S1105;
                if(mirror_0)
                {
                    if(shadedValid_0)
                    {
                        light_30 = mirrorWeight_1 * radiance_14;
                    }
                    else
                    {
                        light_30 = _S1110;
                    }
                    float3 light_32 = light_31 + light_30;
                    if(requests_0[int(1)].wanted_0)
                    {
                        _S1106 = shadedValid_0;
                    }
                    else
                    {
                        _S1106 = false;
                    }
                    requests_0[int(1)].wanted_0 = _S1106;
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * mirrorWeight_1;
                    requests_0[int(1)].specular_1 = requests_0[int(1)].specular_1 * mirrorWeight_1;
                    gTracedHitEmission_0 = _S1110;
                    gTracedHitEmitter_0 = false;
                    light_30 = light_32;
                    lobeCount_0 = lobeCount_2;
                }
                else
                {
                    valid_3 = shadedValid_0;
                    float3 light_33 = light_31 + _S1107.throughput_0 * radiance_14;
                    gTracedHitEmission_0 = gTracedHitEmission_0 * _S1107.throughput_0;
                    if(PathSamples_0())
                    {
                        _S1106 = requests_0[int(1)].wanted_0;
                    }
                    else
                    {
                        _S1106 = false;
                    }
                    if(_S1106)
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
                        last_9.position_37 = requests_0[int(1)].position_38;
                        last_9.geometryNormal_7 = requests_0[int(1)].nearNormal_0;
                        last_9.normal_34 = requests_0[int(1)].normal_35;
                        last_9.view_35 = - requests_0[int(1)].direction_23;
                        last_9.alpha_1 = max(requests_0[int(1)].roughness_17 * requests_0[int(1)].roughness_17, 0.0010000000474974513f);
                        last_9.push_0 = requests_0[int(1)].nearBias_0;
                        last_9.through_4 = requests_0[int(1)].specular_1 * _S1107.throughput_0;
                        last_9.direction_22 = requests_0[int(1)].direction_23;
                        last_9.drawn_3 = false;
                        lobes_0[lobeCount_2] = last_9;
                        lobeCount_0 = lobeCount_2 + 1U;
                    }
                    else
                    {
                        lobeCount_0 = lobeCount_2;
                    }
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * _S1107.throughput_0;
                    requests_0[int(1)].specular_1 = requests_0[int(1)].specular_1 * _S1107.throughput_0;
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
            TracedIndirect_0(request_1.position_38, request_1.normal_35, request_1.direction_23, request_1.roughness_17, request_1.nearNormal_0, request_1.nearBias_0, request_1.width_4, indirect_3, specularRadiance_1);
            light_29 = light_29 + (request_1.diffuse_1 * indirect_3 + request_1.specular_1 * specularRadiance_1);
            requestIt_0 = requestIt_0 + 1U;
        }
        requests_0[int(0)] = _S1114;
        if(!GlassReflectionsOn_0())
        {
            _S1100 = true;
        }
        else
        {
            _S1100 = !reached_0;
        }
        if(_S1100)
        {
            _S1101 = true;
        }
        else
        {
            _S1101 = !mirror_0;
        }
        if(_S1101)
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
        _S1115 = _S1116;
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
        TracedLobe_0 at_25 = lobes_0[bounceIt_0];
        if(lobes_0[bounceIt_0].drawn_3)
        {
            going_1 = any((at_25.through_4) > 0.0f);
        }
        else
        {
            going_1 = false;
        }
        if(going_1)
        {
            float3 _S1139 = TracedLobeLights_0(at_25);
            light_30 = light_30 + _S1139;
        }
        bounceIt_0 = bounceIt_0 + 1U;
    }
    highlights_0 = _S1110;
    own_0 = _S1110;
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
                float lobeDensity_0 = TracedGlossyDensity_0(lobes_0[lastDrawn_0].normal_34, lobes_0[lastDrawn_0].view_35, lobes_0[lastDrawn_0].alpha_1, lobes_0[lastDrawn_0].direction_22);
                float _S1140 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_37, lobes_0[lastDrawn_0].normal_34, gTracedHitPoint_0);
                if(_S1140 > 0.0f)
                {
                    _S1115 = lobeDensity_0 / _S1140;
                }
                else
                {
                    _S1115 = 1.0f;
                }
                share_15 = _S1115;
            }
            else
            {
                share_15 = 1.0f;
            }
            float3 light_34 = light_30 - gTracedHitEmission_0;
            highlights_0 = highlights_0 + gTracedHitEmission_0 * share_15;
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
            TracedLobe_0 at_26 = lobes_0[lobeIt_0];
            if(!any((lobes_0[lobeIt_0].through_4) > 0.0f))
            {
                lobeIt_0 = lobeIt_0 + 1U;
                continue;
            }
            float _S1141 = at_26.push_0;
            float3 _S1142 = TracedGlossyEmitters_0(at_26.position_37, at_26.geometryNormal_7, at_26.normal_34, at_26.view_35, at_26.alpha_1, at_26.push_0, _S1141 * _S1141, take_2 * at_26.through_4, least_3, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_26.drawn_3);
            float3 sampled_2 = at_26.through_4 * _S1142;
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
    float3 _S1143 = (float3)0.0f;
    light_35 = _S1143;
    transmittance_1 = (float3)1.0f;
    uint frameIndex_19 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) == 0U)
    {
        return;
    }
    float2 local_6 = (float2(gFragmentPixel_0) + 0.5f - gSetView_gViewData_0[frameIndex_19][gShadingViewId_0].viewport_0.xy) / gSetView_gViewData_0[frameIndex_19][gShadingViewId_0].viewport_0.zw;
    float3 nearLight_0;
    float3 nearTransmittance_0;
    AerialPerspectiveAt_0(frameIndex_19, int(0), local_6, gShadingViewId_0, near_1, nearLight_0, nearTransmittance_0);
    float3 farLight_0;
    float3 farTransmittance_0;
    AerialPerspectiveAt_0(frameIndex_19, int(0), local_6, gShadingViewId_0, far_8, farLight_0, farTransmittance_0);
    float3 _S1144 = (float3)9.99999997475242708e-07f;
    transmittance_1 = farTransmittance_0 / max(nearTransmittance_0, _S1144);
    light_35 = max(farLight_0 - nearLight_0, _S1143) / max(nearTransmittance_0, _S1144);
    return;
}

void TracedFragmentRays_0(float3 position_82, float3 geometryNormal_13, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_36[int(5)])
{
    TracedCone_0 _S1145 = TracedPixelCone_0(position_82);
    float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S1146 = distance(eye_0, position_82);
    float _S1147 = 9.9999997473787516e-05f * _S1146;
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
        uint _S1148 = rayIt_1;
        light_36[_S1148] = (float4)0.0f;
        if(traced_2[rayIt_1])
        {
            bool refraction_0 = rayIt_1 >= 2U;
            GlassPath_0 path_3;
            float3 _S1149;
            if(refraction_0)
            {
                _S1149 = directions_0[rayIt_1];
            }
            else
            {
                _S1149 = TracedAboveGeometry_0(directions_0[rayIt_1], geometryNormal_13);
            }
            path_3.direction_25 = _S1149;
            float _S1150;
            if(refraction_0)
            {
                _S1150 = 1.0f;
            }
            else
            {
                _S1150 = 1.5f;
            }
            float _S1151 = max(_S1150 * _S1145.width_3, _S1147);
            bool _S1152;
            if(refraction_0)
            {
                _S1152 = volume_1;
            }
            else
            {
                _S1152 = false;
            }
            float push_3;
            if(_S1152)
            {
                push_3 = GlassRounding_0(position_82, eye_0);
            }
            else
            {
                push_3 = _S1151;
            }
            float3 _S1153;
            if(refraction_0)
            {
                _S1153 = path_3.direction_25;
            }
            else
            {
                _S1153 = geometryNormal_13;
            }
            path_3.origin_14 = position_82 + _S1153 * push_3;
            float3 _S1154 = (float3)1.0f;
            path_3.throughput_0 = _S1154;
            bool _S1155;
            if(refraction_0)
            {
                _S1155 = volume_1;
            }
            else
            {
                _S1155 = false;
            }
            path_3.inside_2 = _S1155;
            float3 _S1156;
            if(_S1155)
            {
                _S1156 = attenuationColor_3;
            }
            else
            {
                _S1156 = _S1154;
            }
            path_3.attenuationColor_2 = _S1156;
            float _S1157;
            if(path_3.inside_2)
            {
                _S1157 = attenuationDistance_2;
            }
            else
            {
                _S1157 = 0.0f;
            }
            path_3.attenuationDistance_1 = _S1157;
            float t_10;
            bool valid_4;
            bool moving_12;
            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S1158 = path_3;
            float _S1159;
            if(refraction_0)
            {
                _S1159 = push_3;
            }
            else
            {
                _S1159 = 0.0f;
            }
            uint _S1160;
            if(refraction_0)
            {
                _S1160 = GlassSurfaceCount_0();
            }
            else
            {
                _S1160 = 3U;
            }
            bool _S1161 = !refraction_0;
            float3 radiance_15 = TracedPath_0(_S1158, _S1145, _S1159, 0.0f, _S1160 + MetalBounceCount_0(_S1161), _S1161, TracedLobeNone_0(), _S1154, 0.0f, t_10, valid_4, moving_12, highlights_1, own_1);
            float3 radiance_16 = radiance_15 + highlights_1;
            bool _S1162;
            if(valid_4)
            {
                _S1162 = t_10 < 60000.0f;
            }
            else
            {
                _S1162 = false;
            }
            float3 radiance_17;
            if(_S1162)
            {
                float3 airLight_2;
                float3 airTransmittance_1;
                AerialPerspectiveBetween_0(_S1146, _S1146 + t_10, airLight_2, airTransmittance_1);
                radiance_17 = radiance_16 * airTransmittance_1 + airLight_2;
            }
            else
            {
                radiance_17 = radiance_16;
            }
            float _S1163;
            if(valid_4)
            {
                _S1163 = 1.0f;
            }
            else
            {
                _S1163 = 0.0f;
            }
            light_36[_S1148] = float4(radiance_17, _S1163);
        }
        rayIt_1 = rayIt_1 + 1U;
    }
    return;
}

static float4 gFragmentGlass_0 = float4(0.0f, 0.0f, 0.0f, 0.0f);

void GlassLight_0(float roughness_26, bool dispersion_0, inout float4  traced_3[int(5)])
{
    float share_16 = smoothstep(0.019999999552965164f, 0.059999998658895493f, roughness_26);
    float4 red_0 = traced_3[2U];
    uint _S1164;
    if(dispersion_0)
    {
        _S1164 = 1U;
    }
    else
    {
        _S1164 = 0U;
    }
    float4 green_0 = traced_3[2U + _S1164];
    if(dispersion_0)
    {
        _S1164 = 2U;
    }
    else
    {
        _S1164 = 0U;
    }
    float4 blue_0 = traced_3[2U + _S1164];
    bool _S1165;
    if(share_16 <= 0.0f)
    {
        _S1165 = true;
    }
    else
    {
        _S1165 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;
    }
    if(_S1165)
    {
        return;
    }
    float3 light_37 = float3(red_0.x, green_0.y, blue_0.z);
    StructuredBuffer<ViewData_0 > _S1166 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1167 = gShadingViewId_0;
    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {
        _S1165 = (_S1166[_S1167].previousEyePosition_0.w) > 1.5f;
    }
    else
    {
        _S1165 = false;
    }
    float3 light_38;
    float count_10;
    if(_S1165)
    {
        float4 kept_17 = gSetGlobalTextures_gTextures_0[107U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1168 = kept_17.w;
        if(_S1168 >= 1.0f)
        {
            float count_11 = min(_S1168, 127.0f) + 1.0f;
            light_38 = lerp(kept_17.xyz, light_37, (float3)(1.0f / count_11));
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
        float3 _S1169 = light_38 * count_10 * 9.0f;
        float _S1170 = count_10 * 9.0f;
        int y_4 = int(-2);
        float3 sum_6 = _S1169;
        float weights_11 = _S1170;
        for(;;)
        {
            if(y_4 <= int(2))
            {
            }
            else
            {
                break;
            }
            int x_7 = int(-2);
            float3 sum_7 = sum_6;
            float weights_12 = weights_11;
            for(;;)
            {
                if(x_7 <= int(2))
                {
                }
                else
                {
                    break;
                }
                if(x_7 == int(0))
                {
                    _S1165 = y_4 == int(0);
                }
                else
                {
                    _S1165 = false;
                }
                if(_S1165)
                {
                    x_7 = x_7 + int(1);
                    continue;
                }
                float4 beside_3 = gSetGlobalTextures_gTextures_0[107U].Load(int3(int2(gFragmentPixel_0) + int2(x_7, y_4), int(0)));
                float weight_16 = beside_3.w * float((int(3) - abs(x_7)) * (int(3) - abs(y_4)));
                float weights_13 = weights_12 + weight_16;
                sum_7 = sum_7 + weight_16 * beside_3.xyz;
                weights_12 = weights_13;
                x_7 = x_7 + int(1);
            }
            y_4 = y_4 + int(1);
            sum_6 = sum_7;
            weights_11 = weights_12;
        }
        light_38 = sum_6 / weights_11;
    }
    float3 shown_3 = lerp(light_37, light_38, (float3)share_16);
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

float3 TransmittedLight_0(float3 normal_80, float3 view_49, float3 position_83, float roughness_27, float ior_7, float thickness_6, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{
    float3 ray_7 = TransmittedRay_0(normal_80, view_49, ior_7);
    StructuredBuffer<ViewData_0 > _S1171 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    float2 local_7;
    float _S1172 = TransmittedInView_0(position_83 + ray_7 * thickness_6, gPushConstants_0.frameIndex_0, viewId_7, local_7);
    uint width_9;
    uint height_5;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_9, height_5, levels_1);
    float4 behind_4 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1171[viewId_7].viewport_0.xy + saturate(local_7) * _S1171[viewId_7].viewport_0.zw) / float2(float(width_9), float(height_5)), log2(float(width_9)) * roughness_27 * saturate(ior_7 * 2.0f - 2.0f));
    uint _S1173 = gPushConstants_0.frameIndex_0;
    float3 seen_13 = TransmissionDecompress_0(behind_4.xyz, _S1171[viewId_7].exposure_1);
    bool _S1174;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        _S1174 = (behind_4.w) > 0.0f;
    }
    else
    {
        _S1174 = false;
    }
    float3 seen_14;
    if(_S1174)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;
        AerialPerspectiveAt_0(_S1173, int(0), saturate(local_7), viewId_7, distance(_S1171[viewId_7].eyePosition_0.xyz, position_83), toHereLight_0, toHereTransmittance_0);
        seen_14 = max(seen_13 - behind_4.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    else
    {
        seen_14 = seen_13;
    }
    float3 _S1175 = EnvironmentRadiance_1(int(0), ray_7, roughness_27);
    float3 fogLight_3;
    float3 fogTransmittance_3;
    FogToSky_0(_S1173, int(0), ray_7, position_83.y, roughness_27, 1.0f, fogLight_3, fogTransmittance_3);
    float3 environment_0 = _S1175 * fogTransmittance_3 + fogLight_3;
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
    float3 _S1176 = (float3)_S1172;
    float3 _S1177 = lerp(environment_0, seen_15, _S1176) * absorbed_0;
    float3 light_39;
    if((traced_4.w) > 0.0f)
    {
        float3 _S1178 = traced_4.xyz;
        light_39 = lerp(lerp(_S1178, seen_15 * absorbed_0, _S1176), _S1178, (float3)TransmittedTracedShare_0(roughness_27, ior_7));
    }
    else
    {
        light_39 = _S1177;
    }
    return light_39;
}

uint DebugViewGi_0(uint debugView_2)
{
    bool _S1179;
    if(debugView_2 >= 16U)
    {
        _S1179 = debugView_2 < 31U;
    }
    else
    {
        _S1179 = false;
    }
    uint _S1180;
    if(_S1179)
    {
        _S1180 = debugView_2 - 16U + 1U;
    }
    else
    {
        _S1180 = 0U;
    }
    return _S1180;
}

uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
}

GiVoxel_0 GiVoxelAt_0(GiData_0 gi_29, uint3 voxel_23)
{
    return gSetModelInstances_gGiVoxels_0[gi_29.voxelFirst_0 + GiVoxelIndex_0(voxel_23, GiLevelSize_0(gi_29, 0U))];
}

float3 GiReferenceOrigin_0(GiData_0 gi_30, float3 position_84, float3 normal_81, float3 view_50)
{
    float _S1181 = gi_30.volumeOrigin_0.w;
    float3 _S1182 = position_84 + normal_81 * (2.0f * _S1181);
    uint stepIt_2 = 0U;
    float3 origin_23 = _S1182;
    for(;;)
    {
        if(stepIt_2 < 3U)
        {
        }
        else
        {
            break;
        }
        int3 _S1183 = int3(floor(GiVoxelCoordinate_0(gi_30, origin_23, 0U)));
        if(!GiInside_0(_S1183, GiLevelSize_0(gi_30, 0U)))
        {
            break;
        }
        GiVoxel_0 voxel_24 = GiVoxelAt_0(gi_30, uint3(_S1183));
        if(((voxel_24.albedo_0) >> int(24)) == 0U)
        {
            break;
        }
        float3 out_0 = GiVoxelNormal_0(voxel_24.normal_0);
        float3 center_1 = gi_30.volumeOrigin_0.xyz + (float3(_S1183) + 0.5f) * _S1181;
        float3 _S1184;
        if(any(view_50 != 0.0f))
        {
            _S1184 = view_50;
        }
        else
        {
            _S1184 = position_84 - center_1;
        }
        float3 out_1;
        if((dot(out_0, _S1184)) < 0.0f)
        {
            out_1 = - out_0;
        }
        else
        {
            out_1 = out_0;
        }
        float3 origin_24 = origin_23 + out_1 * (1.5f * _S1181);
        stepIt_2 = stepIt_2 + 1U;
        origin_23 = origin_24;
    }
    return origin_23;
}

float4 GiMarch_0(GiData_0 gi_31, float3 origin_25, float3 direction_39, float end_2, bool skipEmptyBlocks_0, float emissionReach_2)
{
    bool left_5;
    float _S1185;
    if(EmittersLight_0())
    {
        _S1185 = 1.00000001504746622e+30f;
    }
    else
    {
        _S1185 = emissionReach_2;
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
        uint3 size_16 = clip_38.volumeSize_1.xyz;
        uint3 _S1186 = GiLevelVoxels_0(size_16, 2U);
        float3 _S1187 = origin_25 + direction_39 * travelled_2;
        float _S1188 = clip_38.volumeOrigin_1.w;
        float3 start_2 = (_S1187 - clip_38.volumeOrigin_1.xyz) / _S1188 + direction_39 * 0.0010000000474974513f;
        int3 _S1189 = int3(floor(start_2));
        int3 voxel_25 = _S1189;
        vector<bool,3> _S1190 = direction_39 >= 0.0f;
        int3 _S1191 = (int3)int(-1);
        int3 _S1192 = select(_S1190, (int3)int(1), _S1191);
        float3 inverse_3 = 1.0f / max(abs(direction_39), (float3)9.99999993922529029e-09f);
        float3 next_4 = select(_S1190, float3(_S1189 + int(1)) - start_2, start_2 - float3(_S1189)) * inverse_3;
        float _S1193 = (end_2 - travelled_2) / _S1188;
        float _S1194 = GiFadeBoxExit_0(clip_38.fadeCenter_1, clip_38.fadeExtent_1, _S1187, direction_39) / _S1188;
        float3 _S1195 = (float3)0.0f;
        float t_11 = 0.0f;
        int3 block_1 = _S1191;
        float passedT_1 = -1.0e+09f;
        float3 passedRadiance_0 = _S1195;
        uint steps_0 = 0U;
        for(;;)
        {
            if(t_11 < _S1193)
            {
            }
            else
            {
                left_5 = false;
                break;
            }
            if(skipEmptyBlocks_0)
            {
                uint steps_1 = steps_0 + 1U;
                left_5 = steps_1 > 4096U;
                steps_0 = steps_1;
            }
            else
            {
                left_5 = false;
            }
            if(left_5)
            {
                uint _S1196;
                InterlockedAdd(gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][1U], 1U, _S1196);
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
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][9U] = asuint(t_11);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][10U] = asuint(_S1193);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][11U] = asuint(_S1194);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][15U] = asuint(travelled_2);
                return float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            bool _S1197;
            if(!GiInside_0(voxel_25, size_16))
            {
                _S1197 = true;
            }
            else
            {
                _S1197 = t_11 > _S1194;
            }
            if(_S1197)
            {
                left_5 = true;
                break;
            }
            int3 at_27 = voxel_25 >> 2U;
            bool _S1198;
            if(skipEmptyBlocks_0)
            {
                _S1198 = any(at_27 != block_1);
            }
            else
            {
                _S1198 = false;
            }
            float t_12;
            float passedT_2;
            float t_13;
            bool skipped_0;
            if(_S1198)
            {
                if((gSetModelInstances_gGiFlags_0[clip_38.flagFirst_1 + GiVoxelIndex_0(uint3(at_27), _S1186) * 3U] >> 8U) != (clip_38.frameStamp_1))
                {
                    float3 _S1199 = float3(select(_S1190, (at_27 + int(1)) << 2U, at_27 << 2U));
                    if((direction_39.x) >= 0.0f)
                    {
                        t_12 = 1.0f;
                    }
                    else
                    {
                        t_12 = -1.0f;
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
                        t_13 = 1.0f;
                    }
                    else
                    {
                        t_13 = -1.0f;
                    }
                    float3 exits_0 = (_S1199 - start_2) * inverse_3 * float3(t_12, passedT_2, t_13);
                    float t_14 = max(min(exits_0.x, min(exits_0.y, exits_0.z)), t_11) + 0.0010000000474974513f;
                    float3 position_85 = start_2 + direction_39 * t_14;
                    int3 _S1200 = int3(floor(position_85));
                    voxel_25 = _S1200;
                    next_4 = select(_S1190, float3(_S1200 + int(1)) - position_85, position_85 - float3(_S1200)) * inverse_3 + t_14;
                    skipped_0 = true;
                    t_12 = t_14;
                }
                else
                {
                    skipped_0 = false;
                    t_12 = t_11;
                }
                block_1 = at_27;
            }
            else
            {
                skipped_0 = false;
                t_12 = t_11;
            }
            if(!skipped_0)
            {
                uint _S1201 = clip_38.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_25), size_16);
                float4 found_10 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[_S1201]);
                float3 passedRadiance_1;
                if((found_10.w) > 0.0f)
                {
                    float3 _S1202;
                    if((GiVoxelFaces_0(gSetModelInstances_gGiVoxels_0[_S1201])) == 2U)
                    {
                        _S1202 = found_10.xyz;
                    }
                    else
                    {
                        if((t_12 - passedT_1) < 2.0f)
                        {
                            return float4(passedRadiance_0, 0.0f);
                        }
                        else
                        {
                            float3 radiance_18 = found_10.xyz;
                            float hit_20 = travelled_2 + t_12 * _S1188;
                            if(hit_20 < _S1185)
                            {
                                passedRadiance_1 = max(radiance_18 - float3(GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1201].emissionRG_0), GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1201].emissionB_0).x) * (1.0f - hit_20 * hit_20 / (_S1185 * _S1185)), _S1195);
                            }
                            else
                            {
                                passedRadiance_1 = radiance_18;
                            }
                            return float4(passedRadiance_1, 0.0f);
                        }
                    }
                    passedT_2 = t_12;
                    passedRadiance_1 = _S1202;
                }
                else
                {
                    passedT_2 = passedT_1;
                    passedRadiance_1 = passedRadiance_0;
                }
                bool _S1203;
                if((next_4.x) < (next_4.y))
                {
                    _S1203 = (next_4.x) < (next_4.z);
                }
                else
                {
                    _S1203 = false;
                }
                if(_S1203)
                {
                    float _S1204 = next_4.x;
                    next_4[int(0)] = next_4[int(0)] + inverse_3.x;
                    voxel_25[int(0)] = voxel_25[int(0)] + _S1192.x;
                    t_13 = _S1204;
                }
                else
                {
                    if((next_4.y) < (next_4.z))
                    {
                        float _S1205 = next_4.y;
                        next_4[int(1)] = next_4[int(1)] + inverse_3.y;
                        voxel_25[int(1)] = voxel_25[int(1)] + _S1192.y;
                        t_13 = _S1205;
                    }
                    else
                    {
                        float _S1206 = next_4.z;
                        next_4[int(2)] = next_4[int(2)] + inverse_3.z;
                        voxel_25[int(2)] = voxel_25[int(2)] + _S1192.z;
                        t_13 = _S1206;
                    }
                }
                passedT_1 = passedT_2;
                passedRadiance_0 = passedRadiance_1;
            }
            else
            {
                t_13 = t_12;
            }
            t_11 = t_13;
        }
        if(!left_5)
        {
            break;
        }
        float travelled_3 = travelled_2 + t_11 * _S1188;
        clipIt_14 = clipIt_14 + 1U;
        travelled_2 = travelled_3;
    }
    return float4(0.0f, 0.0f, 0.0f, 1.0f);
}

float3 GiPixelReference_0(float3 position_86, float3 normal_82, float3 view_51)
{
    uint clipCount_4 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiData_0 last_10 = GiClip_0(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0 - 1U);
    float _S1207 = length(float3(last_10.volumeSize_0.xyz)) * last_10.volumeOrigin_0.w;
    float3 sum_8;
    if((abs(normal_82.y)) < 0.89999997615814209f)
    {
        sum_8 = cross(normal_82, float3(0.0f, 1.0f, 0.0f));
    }
    else
    {
        sum_8 = cross(normal_82, float3(1.0f, 0.0f, 0.0f));
    }
    float3 tangent_6 = normalize(sum_8);
    float3 _S1208 = cross(normal_82, tangent_6);
    uint kRays_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].referenceRayCount_0;
    uint hash_7 = ((asuint(position_86.x * 7919.0f) * 73856093U) ^ (asuint(position_86.y * 7919.0f) * 19349663U)) ^ (asuint(position_86.z * 7919.0f) * 83492791U);
    uint hash_8 = (hash_7 ^ (hash_7 >> int(16))) * 73244475U;
    float _S1209 = float(hash_8 & 65535U) / 6.5536e+04f * 6.2831854820251465f;
    float _S1210 = float(hash_8 >> int(16)) / 6.5536e+04f;
    float3 _S1211 = (float3)0.0f;
    uint rayFirst_1 = 0U;
    uint clipIt_15 = 0U;
    float remaining_9 = 1.0f;
    sum_8 = _S1211;
    for(;;)
    {
        bool _S1212;
        if(clipIt_15 < clipCount_4)
        {
            _S1212 = rayFirst_1 < kRays_0;
        }
        else
        {
            _S1212 = false;
        }
        if(_S1212)
        {
        }
        else
        {
            break;
        }
        uint _S1213 = clipIt_15 + 1U;
        bool _S1214 = _S1213 == clipCount_4;
        float weight_17;
        if(_S1214)
        {
            weight_17 = 1.0f;
        }
        else
        {
            weight_17 = GiClipWeight_0(GiClipViewAt_0(clipIt_15), position_86);
        }
        if(weight_17 <= 0.0f)
        {
            clipIt_15 = _S1213;
            continue;
        }
        uint rayEnd_0;
        if(_S1214)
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
            clipIt_15 = _S1213;
            continue;
        }
        GiData_0 gi_32 = GiClip_0(clipIt_15);
        float3 _S1215 = GiReferenceOrigin_0(gi_32, position_86, normal_82, view_51);
        uint rayIt_2 = rayFirst_1;
        float3 sum_9 = sum_8;
        for(;;)
        {
            if(rayIt_2 < rayEnd_0)
            {
            }
            else
            {
                break;
            }
            float _S1216 = float(rayIt_2);
            float u_9 = frac((_S1216 + _S1210) / float(kRays_0));
            float r_12 = sqrt(u_9);
            float phi_1 = _S1216 * 2.3999631404876709f + _S1209;
            float3 direction_40 = normalize(tangent_6 * (r_12 * cos(phi_1)) + _S1208 * (r_12 * sin(phi_1)) + normal_82 * sqrt(max(1.0f - u_9, 0.0f)));
            GiRayHit_0 hit_21;
            bool _S1217 = GiTraceBvh_0(gi_32, _S1215, direction_40, _S1207, 0.0f, hit_21, false, -1.0f);
            float4 traced_5;
            if(_S1217)
            {
                traced_5 = hit_21.radiance_8;
            }
            else
            {
                float4 _S1218 = GiMarch_0(gi_32, _S1215, direction_40, _S1207, false, 0.0f);
                traced_5 = _S1218;
            }
            float3 sum_10 = sum_9 + (traced_5.xyz + traced_5.w * EnvironmentRadianceSeenFrom_0(int(0), direction_40, _S1215.y));
            rayIt_2 = rayIt_2 + 1U;
            sum_9 = sum_10;
        }
        rayFirst_1 = rayEnd_0;
        remaining_9 = remaining_10;
        sum_8 = sum_9;
        clipIt_15 = _S1213;
    }
    return sum_8 / float(kRays_0);
}

float3 DebugClipColor_0(uint level_21)
{
    switch(level_21)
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

GiSample_0 GiSampleAt_1(float3 position_87, float3 normal_83, GiSeen_0 seen_16)
{
    return GiSampleAt_0(position_87, normal_83, normal_83 * 1.5f, seen_16);
}

float3 GiClipDebug_0(float3 position_88, float3 normal_84, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    uint clipCount_5 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    float3 _S1219 = (float3)0.0f;
    uint finest_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_16 = 0U;
    float remaining_11 = 1.0f;
    float3 color_18 = _S1219;
    for(;;)
    {
        bool _S1220;
        if(clipIt_16 < clipCount_5)
        {
            _S1220 = remaining_11 > 0.0f;
        }
        else
        {
            _S1220 = false;
        }
        if(_S1220)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_39 = GiClipViewAt_0(clipIt_16);
        float weight_18 = GiClipWeight_0(clip_39, position_88);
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
    GiSample_0 sample_15 = GiSampleAt_1(position_88, normal_84, GiSeenNone_0());
    float3 irradiance_3;
    if(sample_15.valid_1)
    {
        irradiance_3 = GiEvaluate_0(sample_15, normal_84);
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
    float3 coordinate_12 = (position_88 - clip_40.volumeOrigin_1.xyz) / clip_40.volumeOrigin_1.w;
    float3 across_6 = step(abs(normal_84), (float3)0.89999997615814209f);
    bool onVoxel_0 = any(select((abs(frac(coordinate_12 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_6, _S1219) > 0.0f);
    float3 _S1221 = max(irradiance_3, _S1219);
    if(any(select((abs(frac(coordinate_12 / clip_40.probeSpacing_0) - 0.5f) * clip_40.probeSpacing_0) < 0.079999998211860657f, across_6, _S1219) > 0.0f))
    {
        return (float3)1.0f;
    }
    if(onVoxel_0)
    {
        return lerp(_S1221, DebugClipColor_0(GiClipViewAt_0(finest_1).level_1), (float3)0.60000002384185791f);
    }
    return irradiance_3;
}

int3 GiProbeBase_0(GiData_0 gi_33, float3 position_89, out float3 fraction_0)
{
    float3 coordinate_13 = (position_89 - gi_33.probeOrigin_0.xyz) / gi_33.probeOrigin_0.w - 0.5f;
    int3 _S1222 = int3(floor(coordinate_13));
    fraction_0 = coordinate_13 - float3(_S1222);
    return _S1222;
}

uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}

float3 GiProbesDebug_0(float3 position_90, float3 normal_85)
{
    uint _S1223 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_17 = 0U;
    for(;;)
    {
        if(clipIt_17 < _S1223)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_34 = GiClip_0(clipIt_17);
        float3 coordinate_14 = GiVoxelCoordinate_0(gi_34, position_90, 0U);
        bool _S1224;
        if(any(coordinate_14 < 0.0f))
        {
            _S1224 = true;
        }
        else
        {
            _S1224 = any(coordinate_14 >= float3(GiLevelSize_0(gi_34, 0U)));
        }
        if(_S1224)
        {
            clipIt_17 = clipIt_17 + 1U;
            continue;
        }
        float3 fraction_1;
        int3 _S1225 = GiProbeBase_0(gi_34, position_90, fraction_1);
        float3 _S1226 = normal_85 * normal_85;
        float3 _S1227 = (float3)0.0f;
        uint cornerIt_11 = 0U;
        float3 result_13 = _S1227;
        for(;;)
        {
            if(cornerIt_11 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_9 = int3(int(cornerIt_11 & 1U), int((cornerIt_11 >> int(1)) & 1U), int(cornerIt_11 >> int(2)));
            float3 weights_14 = select(offset_9 != int(0), fraction_1, 1.0f - fraction_1);
            uint first_14 = (gi_34.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1225 + offset_9, (int3)int(0), int3(gi_34.probeSize_0.xyz) - int(1))), gi_34.probeSize_0)) * 6U;
            float _S1228 = _S1226.x;
            float3 _S1229;
            if((normal_85.x) >= 0.0f)
            {
                _S1229 = gSetModelInstances_gGiIrradiance_0[first_14].xyz;
            }
            else
            {
                _S1229 = gSetModelInstances_gGiIrradiance_0[first_14 + 1U].xyz;
            }
            float3 _S1230 = _S1228 * _S1229;
            float _S1231 = _S1226.y;
            float3 _S1232;
            if((normal_85.y) >= 0.0f)
            {
                _S1232 = gSetModelInstances_gGiIrradiance_0[first_14 + 2U].xyz;
            }
            else
            {
                _S1232 = gSetModelInstances_gGiIrradiance_0[first_14 + 3U].xyz;
            }
            float3 _S1233 = _S1230 + _S1231 * _S1232;
            float _S1234 = _S1226.z;
            float3 _S1235;
            if((normal_85.z) >= 0.0f)
            {
                _S1235 = gSetModelInstances_gGiIrradiance_0[first_14 + 4U].xyz;
            }
            else
            {
                _S1235 = gSetModelInstances_gGiIrradiance_0[first_14 + 5U].xyz;
            }
            float3 result_14 = result_13 + weights_14.x * weights_14.y * weights_14.z * max(_S1233 + _S1234 * _S1235, _S1227);
            cornerIt_11 = cornerIt_11 + 1U;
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

int2 GiDepthTexelWrap_0(int2 texel_6)
{
    int2 _S1236 = texel_6;
    bool _S1237;
    if((texel_6.x) < int(0))
    {
        _S1237 = true;
    }
    else
    {
        _S1237 = (_S1236.x) >= int(16);
    }
    int _S1238;
    if(_S1237)
    {
        if((_S1236.x) < int(0))
        {
            _S1238 = int(-1) - _S1236.x;
        }
        else
        {
            _S1238 = int(31) - _S1236.x;
        }
        _S1236[int(0)] = _S1238;
        _S1236[int(1)] = int(15) - _S1236.y;
    }
    if((_S1236.y) < int(0))
    {
        _S1237 = true;
    }
    else
    {
        _S1237 = (_S1236.y) >= int(16);
    }
    if(_S1237)
    {
        if((_S1236.y) < int(0))
        {
            _S1238 = int(-1) - _S1236.y;
        }
        else
        {
            _S1238 = int(31) - _S1236.y;
        }
        _S1236[int(1)] = _S1238;
        _S1236[int(0)] = int(15) - _S1236.x;
    }
    return _S1236;
}

struct GiDepthTaps_0
{
    uint  texel_7[int(4)];
    float  weight_19[int(4)];
};

GiDepthTaps_0 GiDepthTapsAt_0(float3 direction_41)
{
    float2 st_3 = (GiOctahedral_0(direction_41) * 0.5f + 0.5f) * 16.0f - 0.5f;
    int2 _S1239 = int2(floor(st_3));
    float2 _S1240 = st_3 - float2(_S1239);
    GiDepthTaps_0 taps_0;
    uint cornerIt_12 = 0U;
    for(;;)
    {
        if(cornerIt_12 < 4U)
        {
        }
        else
        {
            break;
        }
        int2 offset_10 = int2(int(cornerIt_12 & 1U), int(cornerIt_12 >> int(1)));
        int2 texel_8 = GiDepthTexelWrap_0(_S1239 + offset_10);
        float2 weights_15 = select(offset_10 != int(0), _S1240, 1.0f - _S1240);
        taps_0.texel_7[cornerIt_12] = uint(texel_8.y) * 16U + uint(texel_8.x);
        taps_0.weight_19[cornerIt_12] = weights_15.x * weights_15.y;
        cornerIt_12 = cornerIt_12 + 1U;
    }
    return taps_0;
}

float3 GiUnpackDepth_0(uint v_7)
{
    float mean_2 = (f16tof32((v_7 & 65535U)));
    float magnitude_0 = abs(mean_2);
    float spread_4 = float((v_7 >> int(16)) & 255U) / 255.0f * 4.0f * magnitude_0;
    float nearest_0 = float(v_7 >> int(24)) / 255.0f * magnitude_0;
    float _S1241 = spread_4 * spread_4 + mean_2 * mean_2;
    float _S1242;
    if(mean_2 < 0.0f)
    {
        _S1242 = - nearest_0;
    }
    else
    {
        _S1242 = nearest_0;
    }
    return float3(mean_2, _S1241, _S1242);
}

float3 GiProbeStateDebug_0(float3 position_91, float3 normal_86)
{
    uint _S1243 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_18 = 0U;
    for(;;)
    {
        if(clipIt_18 < _S1243)
        {
        }
        else
        {
            break;
        }
        if((GiClipWeight_0(GiClipViewAt_0(clipIt_18), position_91)) <= 0.0f)
        {
            clipIt_18 = clipIt_18 + 1U;
            continue;
        }
        GiData_0 gi_37 = GiClip_0(clipIt_18);
        float _S1244 = gi_37.probeOrigin_0.w;
        float _S1245 = gi_37.volumeOrigin_0.w;
        float3 _S1246 = position_91 + normal_86 * max(0.20000000298023224f * _S1244, _S1245);
        float3 fraction_2;
        int3 _S1247 = GiProbeBase_0(gi_37, position_91, fraction_2);
        float3 _S1248 = (float3)0.0f;
        uint cornerIt_13 = 0U;
        float3 result_15 = _S1248;
        for(;;)
        {
            if(cornerIt_13 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_11 = int3(int(cornerIt_13 & 1U), int((cornerIt_13 >> int(1)) & 1U), int(cornerIt_13 >> int(2)));
            uint3 _S1249 = uint3(clamp(_S1247 + offset_11, (int3)int(0), int3(gi_37.probeSize_0.xyz) - int(1)));
            float3 weights_16 = select(offset_11 != int(0), fraction_2, 1.0f - fraction_2);
            float weight_20 = weights_16.x * weights_16.y * weights_16.z;
            uint probeIndex_0 = gi_37.probeFirst_0 + GiProbeIndex_0(_S1249, gi_37.probeSize_0);
            float3 probePosition_0 = GiProbePosition_0(gi_37, _S1249, probeIndex_0);
            float inside_4;
            if((gSetModelInstances_gGiIrradiance_0[probeIndex_0 * 6U + 5U].w) > 0.25f)
            {
                inside_4 = 1.0f;
            }
            else
            {
                inside_4 = 0.0f;
            }
            float3 toProbe_0 = probePosition_0 - _S1246;
            uint state_1;
            float nearest_1;
            float empty_0;
            bool _S1250;
            bool _S1251;
            if(GiTracesBvh_0(gi_37))
            {
                if((dot(toProbe_0, normal_86)) < 0.0f)
                {
                    cornerIt_13 = cornerIt_13 + 1U;
                    continue;
                }
                float3 toPoint_5 = position_91 + normal_86 * (0.5f * _S1245) - probePosition_0;
                float pointDistance_0 = length(toPoint_5);
                BvhHit_0 hit_22 = GiTraceTriangles_0(gi_37, probePosition_0, toPoint_5 / max(pointDistance_0, 9.99999997475242708e-07f), max(pointDistance_0 - 0.05000000074505806f * _S1245, 0.0f), false, false, false);
                bool _S1252 = !BvhHitSomething_0(hit_22);
                if(_S1252)
                {
                    _S1250 = !hit_22.capped_0;
                }
                else
                {
                    _S1250 = false;
                }
                bool _S1253;
                if(_S1250)
                {
                    state_1 = 0U;
                }
                else
                {
                    if(_S1252)
                    {
                        _S1251 = true;
                    }
                    else
                    {
                        _S1251 = hit_22.frontFace_0;
                    }
                    if(_S1251)
                    {
                        _S1253 = true;
                    }
                    else
                    {
                        _S1253 = ((hit_22.flags_3) & 1U) != 0U;
                    }
                    if(_S1253)
                    {
                        clipIt_18 = 1U;
                    }
                    else
                    {
                        clipIt_18 = 2U;
                    }
                    state_1 = clipIt_18;
                }
                bool _S1254 = inside_4 == 0.0f;
                if(_S1254)
                {
                    _S1251 = state_1 == 2U;
                }
                else
                {
                    _S1251 = false;
                }
                if(_S1251)
                {
                    nearest_1 = 1.0f;
                }
                else
                {
                    nearest_1 = 0.0f;
                }
                if(_S1254)
                {
                    _S1253 = state_1 == 1U;
                }
                else
                {
                    _S1253 = false;
                }
                if(_S1253)
                {
                    empty_0 = 1.0f;
                }
                else
                {
                    empty_0 = 0.0f;
                }
                result_15 = result_15 + weight_20 * float3(inside_4, nearest_1, empty_0);
                cornerIt_13 = cornerIt_13 + 1U;
                continue;
            }
            float distance_11 = length(toProbe_0);
            GiDepthTaps_0 _S1255 = GiDepthTapsAt_0(- toProbe_0 / max(distance_11, 9.99999997475242708e-07f));
            float2 _S1256 = (float2)0.0f;
            nearest_1 = 1.0e+09f;
            state_1 = 0U;
            float2 moments_1 = _S1256;
            for(;;)
            {
                if(state_1 < 4U)
                {
                }
                else
                {
                    break;
                }
                float3 tap_4 = GiUnpackDepth_0(gSetModelInstances_gGiProbeDepth_0[gi_37.depthFirst_0 + (probeIndex_0 - gi_37.probeFirst_0) * 256U + _S1255.texel_7[state_1]]);
                float2 moments_2 = moments_1 + _S1255.weight_19[state_1] * float2(abs(tap_4.x), tap_4.y);
                float _S1257 = min(nearest_1, abs(tap_4.z));
                uint _S1258 = state_1 + 1U;
                nearest_1 = _S1257;
                state_1 = _S1258;
                moments_1 = moments_2;
            }
            float _S1259 = moments_1.x;
            if(_S1259 < 0.0010000000474974513f)
            {
                empty_0 = 1.0f;
            }
            else
            {
                empty_0 = 0.0f;
            }
            float d_12 = distance_11 / _S1244;
            float variance_3 = max(moments_1.y - _S1259 * _S1259, 0.0f) + 9.9999997473787516e-05f;
            float visibility_0;
            if(d_12 > _S1259)
            {
                float delta_1 = d_12 - _S1259;
                float visibility_1 = variance_3 / (variance_3 + delta_1 * delta_1);
                visibility_0 = visibility_1 * (visibility_1 * visibility_1);
            }
            else
            {
                visibility_0 = 1.0f;
            }
            float visibility_2;
            if(nearest_1 < 1.0e+08f)
            {
                visibility_2 = visibility_0 * (1.0f - smoothstep(nearest_1 * 1.5f + 0.10000000149011612f, nearest_1 * 2.0f + 0.20000000298023224f, d_12));
            }
            else
            {
                visibility_2 = visibility_0;
            }
            if(empty_0 == 0.0f)
            {
                _S1250 = inside_4 == 0.0f;
            }
            else
            {
                _S1250 = false;
            }
            if(_S1250)
            {
                _S1251 = visibility_2 < 0.5f;
            }
            else
            {
                _S1251 = false;
            }
            float failing_0;
            if(_S1251)
            {
                failing_0 = 1.0f;
            }
            else
            {
                failing_0 = 0.0f;
            }
            if((dot(toProbe_0, normal_86)) < 0.0f)
            {
                cornerIt_13 = cornerIt_13 + 1U;
                continue;
            }
            result_15 = result_15 + weight_20 * float3(inside_4, empty_0, failing_0);
            cornerIt_13 = cornerIt_13 + 1U;
        }
        return pow(result_15, (float3)2.2000000476837158f);
    }
    return (float3)-1.0f;
}

int3 GiWorldCellOf_0(float3 position_92, uint level_22)
{
    return int3(floor(position_92 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_22))));
}

float3 GiWorldIrradiance_0(float3 position_93, float3 normal_87, float distance_12)
{
    uint frameIndex_20 = gPushConstants_0.frameIndex_0;
    bool _S1260;
    if(Skipped_0(4U))
    {
        _S1260 = true;
    }
    else
    {
        _S1260 = (gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldOn_0) == 0U;
    }
    if(_S1260)
    {
        return (float3)-1.0f;
    }
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldLevelCount_0;
    uint _S1261 = GiWorldBucket_0(normal_87);
    uint levelIt_1 = uint(clamp(floor(log2(max(distance_12 / 64.0f, gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldCellSide_0) / gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldCellSide_0)), 0.0f, float(gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldLevelCount_0 - 1U)));
    for(;;)
    {
        if(levelIt_1 < levelCount_2)
        {
        }
        else
        {
            break;
        }
        uint cell_11 = GiWorldFind_0(GiWorldCellOf_0(position_93, levelIt_1), levelIt_1, _S1261, false);
        if(cell_11 == 4294967295U)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        uint count_12 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 3U)] == 0U)
        {
            _S1260 = true;
        }
        else
        {
            if(count_12 < 16U)
            {
                _S1260 = (levelIt_1 + 1U) < levelCount_2;
            }
            else
            {
                _S1260 = false;
            }
        }
        if(_S1260)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        float3  faces_6[int(6)];
        GiWorldLoadFaces_0(cell_11, faces_6, 16U);
        float3 w_2 = normal_87 * normal_87;
        float3 x_8;
        if((normal_87.x) >= 0.0f)
        {
            x_8 = faces_6[int(0)];
        }
        else
        {
            x_8 = faces_6[int(1)];
        }
        float3 y_5;
        if((normal_87.y) >= 0.0f)
        {
            y_5 = faces_6[int(2)];
        }
        else
        {
            y_5 = faces_6[int(3)];
        }
        float3 z_4;
        if((normal_87.z) >= 0.0f)
        {
            z_4 = faces_6[int(4)];
        }
        else
        {
            z_4 = faces_6[int(5)];
        }
        return max(w_2.x * x_8 + w_2.y * y_5 + w_2.z * z_4, (float3)0.0f);
    }
    return (float3)-1.0f;
}

GiSeen_0 GiSeenPixel_0(uint2 pixel_13)
{
    float4 masks_1 = gSetGlobalTextures_gTextures_0[103U].Load(int3(int2(pixel_13), int(0)));
    GiSeen_0 seen_17;
    seen_17.masks_0[int(0)] = asuint(masks_1.x);
    seen_17.masks_0[int(1)] = asuint(masks_1.y);
    return seen_17;
}

GiSeen_0 GiSeenFragment_0()
{
    GiSeen_0 _S1262;
    if(gFragmentGiSides_0)
    {
        _S1262 = GiSeenPixel_0(gFragmentPixel_0);
    }
    else
    {
        _S1262 = GiSeenNone_0();
    }
    return _S1262;
}

GiSample_0 GiSampleSurface_1(float3 position_94, float3 normal_88, float3 view_52, GiSeen_0 seen_18, bool retry_1)
{
    bool moving_13;
    GiSample_0 _S1263 = GiSampleSurface_0(position_94, normal_88, view_52, seen_18, retry_1, moving_13, true);
    return _S1263;
}

float4 GiRadianceAt_0(GiData_0 gi_38, int3 voxel_26)
{
    uint3 size_17 = GiLevelSize_0(gi_38, 0U);
    if(!GiInside_0(voxel_26, size_17))
    {
        return (float4)0.0f;
    }
    return GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[gi_38.voxelFirst_0 + GiVoxelIndex_0(uint3(voxel_26), size_17)]);
}

float3 GiVoxelDebug_0(GiData_0 gi_39, float3 position_95, float3 normal_89, uint debug_1)
{
    float _S1264;
    if(debug_1 == 4U)
    {
        _S1264 = 1.0f;
    }
    else
    {
        _S1264 = -1.0f;
    }
    float t_15 = 0.25f;
    for(;;)
    {
        if(t_15 <= 1.75f)
        {
        }
        else
        {
            break;
        }
        int3 _S1265 = int3(floor(GiVoxelCoordinate_0(gi_39, position_95 + normal_89 * (_S1264 * t_15 * gi_39.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1265, GiLevelSize_0(gi_39, 0U)))
        {
            return float3(0.0f, 1.0f, 1.0f);
        }
        GiVoxel_0 found_11 = GiVoxelAt_0(gi_39, uint3(_S1265));
        if(((found_11.albedo_0) >> int(24)) == 0U)
        {
            t_15 = t_15 + 0.5f;
            continue;
        }
        if(debug_1 == 5U)
        {
            return GiUnpackRgba8_0(found_11.albedo_0).xyz;
        }
        return GiRadianceAt_0(gi_39, _S1265).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}

GiSample_0 GiSampleClip_1(GiClipView_0 gi_40, float3 position_96, float3 normal_90, float3 bias_8)
{
    return GiSampleClip_0(gi_40, position_96, normal_90, bias_8, false, GiSeenNone_0());
}

float3 GiIrradianceResolved_0(GiData_0 gi_41, float3 position_97, float3 normal_91, bool weightOnly_0)
{
    GiSample_0 sample_16 = GiSampleClip_1(GiClipViewAt_0(gi_41.clip_0), position_97, normal_91, normal_91 * 1.5f);
    if(weightOnly_0)
    {
        return (float3)sample_16.last_4.w;
    }
    float3 _S1266;
    if(sample_16.valid_1)
    {
        _S1266 = GiEvaluate_0(sample_16, normal_91);
    }
    else
    {
        _S1266 = (float3)-1.0f;
    }
    return _S1266;
}

float3 GiIrradianceAt_0(GiData_0 gi_42, float3 position_98, float3 normal_92, uint debug_2)
{
    bool _S1267;
    if(debug_2 >= 3U)
    {
        _S1267 = debug_2 <= 5U;
    }
    else
    {
        _S1267 = false;
    }
    if(_S1267)
    {
        return GiVoxelDebug_0(gi_42, position_98, normal_92, debug_2);
    }
    return GiIrradianceResolved_0(gi_42, position_98, normal_92, debug_2 == 2U);
}

float3 GiIrradiance_0(float3 position_99, float3 normal_93, uint debug_3, float3 view_53)
{
    if(debug_3 == 13U)
    {
        float3 _S1268 = GiPixelReference_0(position_99, normal_93, view_53);
        return _S1268;
    }
    bool _S1269;
    if(debug_3 == 7U)
    {
        _S1269 = true;
    }
    else
    {
        _S1269 = debug_3 == 8U;
    }
    if(_S1269)
    {
        return GiClipDebug_0(position_99, normal_93, debug_3 == 8U);
    }
    if(debug_3 == 12U)
    {
        return GiProbesDebug_0(position_99, normal_93);
    }
    if(debug_3 == 14U)
    {
        float3 _S1270 = GiProbeStateDebug_0(position_99, normal_93);
        return _S1270;
    }
    if(debug_3 == 15U)
    {
        float3 _S1271 = GiWorldIrradiance_0(position_99, normal_93, length(position_99 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));
        return _S1271;
    }
    if(debug_3 < 2U)
    {
        _S1269 = true;
    }
    else
    {
        _S1269 = debug_3 > 5U;
    }
    float3 result_16;
    if(_S1269)
    {
        GiSample_0 sample_17;
        if(any(view_53 != 0.0f))
        {
            GiSample_0 _S1272 = GiSampleSurface_1(position_99, normal_93, view_53, GiSeenFragment_0(), true);
            sample_17 = _S1272;
        }
        else
        {
            sample_17 = GiSampleAt_1(position_99, normal_93, GiSeenNone_0());
        }
        if(sample_17.valid_1)
        {
            result_16 = GiEvaluate_0(sample_17, normal_93);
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
    float3 _S1273 = (float3)0.0f;
    uint clipIt_19 = 0U;
    float remaining_13 = 1.0f;
    result_16 = _S1273;
    float covered_5 = 0.0f;
    for(;;)
    {
        if(clipIt_19 < (gi_43.clipCount_0))
        {
            _S1269 = remaining_13 > 0.0f;
        }
        else
        {
            _S1269 = false;
        }
        if(_S1269)
        {
        }
        else
        {
            break;
        }
        float weight_21 = GiClipWeight_0(GiClipViewAt_0(clipIt_19), position_99);
        if(weight_21 <= 0.0f)
        {
            clipIt_19 = clipIt_19 + 1U;
            continue;
        }
        GiData_0 _S1274;
        if(clipIt_19 == 0U)
        {
            _S1274 = gi_43;
        }
        else
        {
            _S1274 = GiClip_0(clipIt_19);
        }
        float3 value_3 = GiIrradianceAt_0(_S1274, position_99, normal_93, debug_3);
        bool _S1275;
        if(debug_3 >= 3U)
        {
            _S1275 = debug_3 <= 5U;
        }
        else
        {
            _S1275 = false;
        }
        if(_S1275)
        {
            return value_3;
        }
        float share_17 = remaining_13 * weight_21;
        float remaining_14 = remaining_13 - share_17;
        if(any(value_3 < 0.0f))
        {
            remaining_13 = remaining_14;
            clipIt_19 = clipIt_19 + 1U;
            continue;
        }
        float3 result_17 = result_16 + share_17 * value_3;
        float covered_6 = covered_5 + share_17;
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
    float _S1276;
    if(sample_18.valid_1)
    {
        float _S1277 = sample_18.last_4.w;
        if(moving_14)
        {
            _S1276 = 0.019999999552965164f;
        }
        else
        {
            _S1276 = 0.20000000298023224f;
        }
        _S1276 = saturate(_S1277 / _S1276);
    }
    else
    {
        _S1276 = 0.0f;
    }
    return _S1276;
}

float3 GiNearIrradiance_0(float4 near_2, float3 indirect_4, float trust_1)
{
    float _S1278 = near_2.w;
    bool _S1279;
    if(_S1278 < 0.0f)
    {
        _S1279 = true;
    }
    else
    {
        _S1279 = (indirect_4.x) < 0.0f;
    }
    if(_S1279)
    {
        return indirect_4;
    }
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {
        _S1279 = true;
    }
    else
    {
        _S1279 = show_0 == 3U;
    }
    if(_S1279)
    {
        _S1279 = true;
    }
    else
    {
        _S1279 = show_0 == 4U;
    }
    if(_S1279)
    {
        return near_2.xyz;
    }
    if(show_0 == 2U)
    {
        return (float3)pow(saturate(_S1278), 2.2000000476837158f);
    }
    return lerp(near_2.xyz, indirect_4, (float3)(pow(saturate(_S1278), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_1));
}

float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {
        return (float3)-1.0f;
    }
    float4 light_40 = gSetGlobalTextures_gTextures_0[46U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    float3 _S1280;
    if((light_40.w) >= 0.0f)
    {
        _S1280 = light_40.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));
    }
    else
    {
        _S1280 = (float3)-1.0f;
    }
    return _S1280;
}

float TracedGlossyShare_0(float roughness_28, float strength_3)
{
    return (1.0f - smoothstep(0.44999998807907104f, 0.60000002384185791f, roughness_28)) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_3);
}

uint ReflectionStride_0()
{
    return 1U << (((gPushConstants_0.traced_0) >> 7U) & 3U);
}

float3 OceanSeen_0(float3 normal_94, float3 up_1, float3 view_54, out float seenUp_0)
{
    float nDotV_4 = saturate(dot(normal_94, view_54));
    float3 seen_19 = 0.746268630027771f * view_54 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - nDotV_4 * nDotV_4)) - 0.746268630027771f * nDotV_4) * normal_94;
    float _S1281 = dot(seen_19, up_1);
    seenUp_0 = _S1281;
    float3 seen_20;
    if(_S1281 < 0.0f)
    {
        float3 _S1282 = normalize(seen_19 - seenUp_0 * up_1);
        seenUp_0 = 0.0f;
        seen_20 = _S1282;
    }
    else
    {
        seen_20 = seen_19;
    }
    return seen_20;
}

float3 OceanWaterSkyAt_0(float3 pure_0, float3 particles_0, float seenUp_1)
{
    float at_28 = saturate(seenUp_1) * 32.0f;
    uint _S1283 = min(uint(at_28), 31U);
    float3 parts_0 = lerp(kOceanWaterSky_0[_S1283], kOceanWaterSky_0[_S1283 + 1U], (float3)(at_28 - float(_S1283)));
    return pure_0 * parts_0.x + particles_0 * parts_0.y + parts_0.z;
}

float3 OceanWaterSky_0(float3 pure_1, float3 particles_1, float3 normal_95, float3 up_2, float3 view_55)
{
    float seenUp_2;
    float3 _S1284 = OceanSeen_0(normal_95, up_2, view_55, seenUp_2);
    return OceanWaterSkyAt_0(pure_1, particles_1, seenUp_2);
}

uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S1285 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S1286 = (extent_3 + _S1285.stride_0 - 1U) / _S1285.stride_0;
    return _S1286;
}

float3 EmitterSpecular_0(Surface_0 surface_17, float3 view_56, float3 position_100)
{
    EmitterData_0 data_3 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S1287 = extent_4.x;
    uint _S1288 = _S1287 * extent_4.y;
    uint _S1289 = 48U + ((data_3.frame_0) & 1U);
    float _S1290 = distance(position_100, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);
    float _S1291 = max(0.0099999997764825821f * _S1290, 9.99999997475242708e-07f);
    float _S1292 = 0.0020000000949949026f * _S1290;
    Surface_0 specular_6 = surface_17;
    float3 _S1293 = (float3)0.0f;
    specular_6.diffuseColor_0 = _S1293;
    specular_6.sea_1 = 0.0f;
    float2 at_29 = float2(gFragmentPixel_0) / float(data_3.stride_0);
    int2 _S1294 = int2(floor(at_29));
    float2 _S1295 = at_29 - float2(_S1294);
    int corner_10 = int(0);
    float weights_17 = 0.0f;
    float3 total_7 = _S1293;
    for(;;)
    {
        if(corner_10 < int(4))
        {
        }
        else
        {
            break;
        }
        int _S1296 = corner_10 & int(1);
        int _S1297 = corner_10 >> int(1);
        int2 tap_5 = _S1294 + int2(_S1296, _S1297);
        bool _S1298;
        if(any(tap_5 < int(0)))
        {
            _S1298 = true;
        }
        else
        {
            _S1298 = any(tap_5 >= int2(extent_4));
        }
        if(_S1298)
        {
            corner_10 = corner_10 + int(1);
            continue;
        }
        float4 seen_21 = gSetGlobalTextures_gTextures_0[_S1289].Load(int3(tap_5, int(0)));
        float _S1299 = seen_21.w;
        if(_S1299 < 0.0f)
        {
            corner_10 = corner_10 + int(1);
            continue;
        }
        float similar_0 = exp(- abs(dot(seen_21.xyz - position_100, surface_17.geometryNormal_5)) / _S1291) * pow(saturate(dot(EmitterUnpackNormal_0(_S1299), surface_17.geometryNormal_5)), 8.0f);
        float _S1300;
        if(_S1296 != int(0))
        {
            _S1300 = _S1295.x;
        }
        else
        {
            _S1300 = 1.0f - _S1295.x;
        }
        float _S1301;
        if(_S1297 != int(0))
        {
            _S1301 = _S1295.y;
        }
        else
        {
            _S1301 = 1.0f - _S1295.y;
        }
        float w_3 = _S1300 * _S1301 * similar_0;
        float weights_18 = weights_17 + w_3;
        uint index_18 = uint(tap_5.y) * _S1287 + uint(tap_5.x);
        uint4 light_41 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1288 + index_18];
        uint _S1302 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1288 + index_18].w;
        if(_S1302 == 0U)
        {
            weights_17 = weights_18;
            corner_10 = corner_10 + int(1);
            continue;
        }
        uint _S1303 = 3U * _S1288 + index_18;
        EmitterPoint_0 point_16;
        point_16.position_52 = asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1303].xyz);
        point_16.normal_52 = EmitterUnpackNormal_0(asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1303].w));
        point_16.emission_7 = asfloat(light_41.xyz);
        point_16.area_1 = 0.0f;
        point_16.doubleSided_0 = _S1302 == 2U;
        float3 toPoint_6;
        float distance_13;
        float geometry_7 = EmitterGeometry_0(position_100, surface_17.normal_29, point_16, _S1292 * _S1292, toPoint_6, distance_13);
        if(geometry_7 <= 0.0f)
        {
            weights_17 = weights_18;
            corner_10 = corner_10 + int(1);
            continue;
        }
        float3 total_8 = total_7 + w_3 * BaseLobe_0(specular_6, view_56, toPoint_6, dot(surface_17.normal_29, toPoint_6)) * point_16.emission_7 * geometry_7;
        weights_17 = weights_18;
        total_7 = total_8;
        corner_10 = corner_10 + int(1);
    }
    if(weights_17 > 9.9999997473787516e-05f)
    {
        total_7 = total_7 / weights_17;
    }
    else
    {
        total_7 = _S1293;
    }
    return total_7;
}

float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_2)
{
    return now_0;
}

float3 DebugHeat_0(float t_16)
{
    float _S1304 = saturate(t_16);
    float3 color_20;
    if(_S1304 < 0.20000000298023224f)
    {
        color_20 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S1304 / 0.20000000298023224f));
    }
    else
    {
        if(_S1304 < 0.40000000596046448f)
        {
            color_20 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S1304 - 0.20000000298023224f) / 0.20000000298023224f));
        }
        else
        {
            if(_S1304 < 0.60000002384185791f)
            {
                color_20 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S1304 - 0.40000000596046448f) / 0.20000000298023224f));
            }
            else
            {
                if(_S1304 < 0.80000001192092896f)
                {
                    color_20 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S1304 - 0.60000002384185791f) / 0.20000000298023224f));
                }
                else
                {
                    color_20 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S1304 - 0.80000001192092896f) / 0.20000000298023224f));
                }
            }
        }
    }
    return color_20 * color_20;
}

float SheenAlpha_0(float roughness_29)
{
    float _S1305 = max(roughness_29, 0.070000000298023224f);
    return _S1305 * _S1305;
}

float DistributionCharlie_0(float nDotH_4, float roughness_30)
{
    float alpha_8 = SheenAlpha_0(roughness_30);
    return (2.0f + 1.0f / alpha_8) * pow(max(1.0f - nDotH_4 * nDotH_4, 0.0f), 0.5f / alpha_8) / 6.2831854820251465f;
}

float SheenLambda_0(float cosine_7, float alpha_9)
{
    float _S1306 = 1.0f - alpha_9;
    float t_17 = _S1306 * _S1306;
    float a_7 = lerp(25.324499130249023f, 21.547300338745117f, t_17);
    float b_8 = lerp(3.324350118637085f, 3.8298699855804443f, t_17);
    float c_4 = lerp(0.16800999641418457f, 0.19822999835014343f, t_17);
    float d_13 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_17);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_17);
    bool _S1307 = cosine_7 < 0.5f;
    float x_9;
    if(_S1307)
    {
        x_9 = cosine_7;
    }
    else
    {
        x_9 = 0.5f;
    }
    float l_0 = a_7 / (1.0f + b_8 * pow(x_9, c_4)) + d_13 * x_9 + e_0;
    if(_S1307)
    {
        return exp(l_0);
    }
    float x1_0 = 1.0f - cosine_7;
    return exp(2.0f * l_0 - (a_7 / (1.0f + b_8 * pow(x1_0, c_4)) + d_13 * x1_0 + e_0));
}

float VisibilitySheen_0(float nDotL_7, float nDotV_5, float roughness_31)
{
    float alpha_10 = SheenAlpha_0(roughness_31);
    return saturate(1.0f / ((1.0f + SheenLambda_0(nDotV_5, alpha_10) + SheenLambda_0(nDotL_7, alpha_10)) * 4.0f * nDotV_5 * nDotL_7));
}

float OceanPurePhase_0(float cosine_8)
{
    return (1.0f + 0.92492783069610596f * cosine_8 * cosine_8) / 16.440700531005859f;
}

float OceanParticlePhase_0(float cosine_9)
{
    float half2_0 = 0.5f * (1.0f - cosine_9);
    float delta_2 = 133.33332824707031f * half2_0;
    float deltaNu_0 = pow(delta_2, -0.29174995422363281f);
    float _S1308 = 1.0f - delta_2;
    float _S1309 = -0.29174995422363281f * _S1308;
    float _S1310 = 1.0f - deltaNu_0;
    float back_2 = pow(133.33332824707031f, -0.29174995422363281f);
    return (_S1309 - _S1310 + (delta_2 * _S1310 - _S1309) / half2_0) / (12.566370964050293f * _S1308 * _S1308 * deltaNu_0) + (1.0f - back_2) / (6651.798828125f * back_2) * (3.0f * cosine_9 * cosine_9 - 1.0f);
}

float OceanFresnelIn_0(float cosine_10)
{
    float sine_1 = sqrt(max(1.0f - cosine_10 * cosine_10, 0.0f)) / 1.3400000333786011f;
    float cosineOut_0 = sqrt(1.0f - sine_1 * sine_1);
    float _S1311 = 1.3400000333786011f * cosineOut_0;
    float s_6 = (cosine_10 - _S1311) / (cosine_10 + _S1311);
    float _S1312 = 1.3400000333786011f * cosine_10;
    float p_2 = (cosineOut_0 - _S1312) / (cosineOut_0 + _S1312);
    return 0.5f * (s_6 * s_6 + p_2 * p_2);
}

float3 OceanWaterAngles_0(float3 pure_2, float3 particles_2, float3 normal_96, float3 up_3, float3 view_57, float3 toLight_13)
{
    float upDotL_0 = saturate(dot(up_3, toLight_13));
    float seenUp_3;
    float3 seen_22 = OceanSeen_0(normal_96, up_3, view_57, seenUp_3);
    float underL_0 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_0 * upDotL_0));
    float cosine_11 = - dot(0.746268630027771f * toLight_13 + (underL_0 - 0.746268630027771f * upDotL_0) * up_3, seen_22);
    return (pure_2 * (OceanPurePhase_0(cosine_11) - OceanPurePhase_0(-1.0f)) + particles_2 * (OceanParticlePhase_0(cosine_11) - OceanParticlePhase_0(-1.0f)) + 2.0f) / (underL_0 + seenUp_3) * (1.0f - OceanFresnelIn_0(upDotL_0)) / 0.97888815402984619f;
}

float3 OceanWaterLight_0(Surface_0 surface_18, float3 view_58, float3 toLight_14)
{
    float upDotL_1 = dot(surface_18.seaUp_0, toLight_14);
    if(upDotL_1 <= 0.0f)
    {
        return (float3)0.0f;
    }
    return surface_18.sea_1 * surface_18.diffuseColor_0 / 3.1415927410125732f * OceanWaterAngles_0(gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterPure_0.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterParticles_0.xyz, surface_18.normal_29, surface_18.seaUp_0, view_58, toLight_14) * upDotL_1;
}

float3 OceanFoamLight_0(Surface_0 surface_19, float3 toLight_15, float nDotL_8)
{
    return surface_19.seaFoam_0 * (1.0f - surface_19.sea_1) * surface_19.diffuseColor_0 / 3.1415927410125732f * (saturate(dot(surface_19.seaUp_0, toLight_15)) - saturate(nDotL_8));
}

float3 EnvironmentSheenRadiance_0(int _S1313, float3 _S1314, float _S1315)
{
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S1313].samplerId_1], EnvironmentCoordinates_0(EnvironmentDirection_0(_S1314)), _S1315 * (gSetModelInstances_gEnvironment_0[_S1313].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}

float3 Shade_0(Surface_0 surface_20, float3 view_59, float3 position_101, float4 tracedBase_0, float4 tracedCoat_0)
{
    Surface_0 _S1316 = surface_20;
    float3 normal_97 = _S1316.normal_29;
    float roughness_32 = _S1316.roughness_10;
    float _S1317 = max(dot(_S1316.normal_29, view_59), 9.9999997473787516e-05f);
    float3 environmentSpecular_0 = EnvironmentSpecular_0(surface_20, view_59);
    SurfaceUnderSpecular_0(_S1316, environmentSpecular_0);
    float3 reflectionNormal_1 = ReflectionNormal_0(_S1316, view_59);
    float3 _S1318 = - view_59;
    float3 reflected_3 = DominantDirection_0(reflectionNormal_1, reflect(_S1318, reflectionNormal_1), roughness_32);
    float3 _S1319 = 2.0f * _S1317 * normal_97 - view_59;
    float3 _S1320 = EnvironmentRadiance_1(int(0), reflected_3, roughness_32);
    float3 environmentRadiance_0;
    if((_S1316.retroreflection_1) > 0.0f)
    {
        environmentRadiance_0 = lerp(_S1320, EnvironmentRadiance_1(int(0), DominantDirection_0(reflectionNormal_1, view_59, roughness_32), roughness_32), (float3)_S1316.retroreflection_1);
    }
    else
    {
        environmentRadiance_0 = _S1320;
    }
    float3 fogLight_4;
    float3 fogTransmittance_4;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), reflected_3, position_101.y, roughness_32, 1.0f, fogLight_4, fogTransmittance_4);
    float3 environmentRadiance_1 = environmentRadiance_0 * fogTransmittance_4 + fogLight_4;
    uint debugView_3 = DebugView_0();
    if((DebugViewGi_0(debugView_3)) != 0U)
    {
        float3 debug_4 = GiIrradiance_0(position_101, normal_97, GiDebug_0(), view_59);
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
        float _S1321 = near_3.w;
        if(_S1321 > 0.0f)
        {
            environmentRadiance_0 = near_3.xyz / _S1321;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    float _S1322 = near_3.w;
    bool _S1323 = _S1322 >= 0.0f;
    bool gather_2;
    if(_S1323)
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
        gatherShare_0 = smoothstep(0.019999999552965164f, 0.10000000149011612f, _S1322);
    }
    else
    {
        gatherShare_0 = 0.0f;
    }
    bool gathered_0 = gatherShare_0 >= 1.0f;
    bool giMoving_0 = false;
    float4 _S1324 = (float4)0.0f;
    GiSample_0 gi_44;
    gi_44.r_6 = _S1324;
    gi_44.g_1 = _S1324;
    gi_44.b_2 = _S1324;
    gi_44.z_0 = _S1324;
    gi_44.last_4 = _S1324;
    gi_44.valid_1 = false;
    gi_44.inside_0 = false;
    gi_44.held_0 = 0.0f;
    gi_44.inside_0 = true;
    gi_44.held_0 = 1.0f;
    bool highlights_2;
    if(!gathered_0)
    {
        GiSeen_0 _S1325 = GiSeenFragment_0();
        if(_S1322 < 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = gather_2;
        }
        GiSample_0 _S1326 = GiSampleSurface_0(position_101, normal_97, view_59, _S1325, highlights_2, giMoving_0, true);
        gi_44 = _S1326;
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
        if(_S1323)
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
        indirect_5 = GiEvaluate_0(gi_44, normal_97);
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
        indirect_5 = lerp(EnvironmentIrradiance_0(int(0), normal_97), indirect_5, (float3)gi_44.held_0);
    }
    float3 diffuseEnvironment_0;
    if(gather_2)
    {
        uint show_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
        float3 light_42 = near_3.xyz / max(_S1322, 0.0010000000474974513f);
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 0U)
        {
            float3 _S1327 = EnvironmentIrradiance_0(int(0), normal_97);
            if(gathered_0)
            {
                tracedShare_0 = GiHeld_0(position_101);
            }
            else
            {
                tracedShare_0 = gi_44.held_0;
            }
            diffuseEnvironment_0 = lerp(_S1327, light_42, (float3)tracedShare_0);
        }
        else
        {
            diffuseEnvironment_0 = light_42;
        }
        if(show_1 == 2U)
        {
            indirect_5 = (float3)pow(saturate(_S1322), 2.2000000476837158f);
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
            environmentRadiance_0 = EnvironmentIrradiance_0(int(0), normal_97);
        }
        return environmentRadiance_0;
    }
    bool _S1328 = (indirect_5.x) >= 0.0f;
    if(_S1328)
    {
        float3 luminance_1 = float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f);
        environmentRadiance_0 = lerp(environmentRadiance_1 * saturate(dot(indirect_5, luminance_1) / max(dot(EnvironmentIrradiance_0(int(0), normal_97), luminance_1), 9.9999997473787516e-05f)), lerp(indirect_5, GiEvaluate_0(gi_44, reflected_3), (float3)giTrust_0), (float3)smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_32));
    }
    else
    {
        environmentRadiance_0 = environmentRadiance_1;
    }
    bool _S1329 = TracedReflectionsOn_0();
    float untraced_0;
    float unshadowed_1;
    float coatGlossyShare_0;
    if(_S1329)
    {
        float strength_4 = dot(environmentSpecular_0, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f)) * _S1316.occlusion_1;
        if(TracedGlossyHere_0())
        {
            bool _S1330 = debugView_3 == 0U;
            if(_S1330)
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
                tracedShare_0 = TracedGlossyShare_0(roughness_32, strength_4);
            }
            else
            {
                tracedShare_0 = 0.0f;
            }
            float coatStrength_1 = 0.0f;
            if((_S1316.clearcoat_1) > 0.0f)
            {
                float3 _S1331 = ClearcoatReflected_0(_S1316, view_59, coatStrength_1);
            }
            if(_S1330)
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
                gather_2 = (_S1316.clearcoat_1) > 0.0f;
            }
            else
            {
                gather_2 = false;
            }
            if(gather_2)
            {
                untraced_0 = TracedGlossyShare_0(_S1316.clearcoatRoughness_0, coatStrength_1);
            }
            else
            {
                untraced_0 = 0.0f;
            }
            if((_S1316.clearcoatRoughness_0) > 0.15000000596046448f)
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
                coat_1 = (untraced_0 * coatStrength_1) > (tracedShare_0 * strength_4);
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
            float tracedShare_1 = TracedShare_1(roughness_32, strength_4);
            if((tracedBase_0.w) > 0.0f)
            {
                float3 _S1332 = lerp(environmentRadiance_0, tracedBase_0.xyz, (float3)tracedShare_1);
                tracedShare_0 = tracedShare_1;
                environmentRadiance_0 = _S1332;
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
        return _S1316.occlusion_1 * environmentSpecular_0 * environmentRadiance_0;
    }
    float3 _S1333 = _S1316.diffuseColor_0;
    if(_S1328)
    {
    }
    else
    {
        indirect_5 = EnvironmentIrradiance_0(int(0), normal_97);
    }
    float3 diffuseEnvironment_1 = _S1333 * indirect_5;
    if((_S1316.sea_1) > 0.0f)
    {
        diffuseEnvironment_0 = diffuseEnvironment_1 * (1.0f - _S1316.sea_1 + _S1316.sea_1 * OceanWaterSky_0(gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterPure_0.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterParticles_0.xyz, _S1316.normal_29, _S1316.seaUp_0, view_59));
    }
    else
    {
        diffuseEnvironment_0 = diffuseEnvironment_1;
    }
    if((_S1316.diffuseTransmission_1) > 0.0f)
    {
        float3 _S1334 = - normal_97;
        float3 behind_5 = GiIrradiance_0(position_101, _S1334, 0U, (float3)0.0f);
        float3 _S1335 = _S1316.diffuseTransmissionColor_0;
        if((behind_5.x) >= 0.0f)
        {
            indirect_5 = behind_5;
        }
        else
        {
            indirect_5 = EnvironmentIrradiance_0(int(0), _S1334);
        }
        diffuseEnvironment_0 = lerp(diffuseEnvironment_0, _S1335 * indirect_5, (float3)_S1316.diffuseTransmission_1);
    }
    float3 result_18 = _S1316.occlusion_1 * (diffuseEnvironment_0 + environmentSpecular_0 * environmentRadiance_0) + _S1316.transmitted_0 * (1.0f - environmentSpecular_0);
    float _S1336 = max(_S1316.sheenColor_0.x, max(_S1316.sheenColor_0.y, _S1316.sheenColor_0.z));
    float sheenAlbedoView_0 = SheenAlbedo_0(_S1317, _S1316.sheenRoughness_0);
    bool _S1337 = _S1336 > 0.0f;
    float3 result_19;
    if(_S1337)
    {
        result_19 = result_18 * (1.0f - _S1336 * sheenAlbedoView_0) + _S1316.occlusion_1 * _S1316.sheenColor_0 * sheenAlbedoView_0 * EnvironmentSheenRadiance_0(int(0), reflect(_S1318, normal_97), _S1316.sheenRoughness_0);
    }
    else
    {
        result_19 = result_18;
    }
    float coatFresnel_0 = ClearcoatFresnel_0(_S1316, view_59);
    float _S1338 = max(dot(_S1316.clearcoatNormal_0, view_59), 9.9999997473787516e-05f);
    float _S1339 = max(_S1316.clearcoatRoughness_0 * _S1316.clearcoatRoughness_0, 0.0010000000474974513f);
    if((_S1316.clearcoat_1) > 0.0f)
    {
        gatherShare_0 = SpecularEnergyCompensation_0((float3)0.039999999105930328f, EnvironmentBrdfTerms_0(_S1316.clearcoatRoughness_0, _S1338)).x;
    }
    else
    {
        gatherShare_0 = 1.0f;
    }
    float3 lit_12;
    if((_S1316.clearcoat_1) > 0.0f)
    {
        float coatStrength_2;
        float3 coatReflected_0 = ClearcoatReflected_0(_S1316, view_59, coatStrength_2);
        float3 _S1340 = EnvironmentRadiance_1(int(0), coatReflected_0, _S1316.clearcoatRoughness_0);
        if(_S1329)
        {
            untraced_0 = TracedShare_1(_S1316.clearcoatRoughness_0, coatStrength_2);
        }
        else
        {
            untraced_0 = 0.0f;
        }
        if(TracedGlossyHere_0())
        {
            if(coatGlossyShare_0 > 0.0f)
            {
                lit_12 = _S1340 * (1.0f - coatGlossyShare_0);
            }
            else
            {
                lit_12 = _S1340;
            }
        }
        else
        {
            if((tracedCoat_0.w) > 0.0f)
            {
                lit_12 = lerp(_S1340, tracedCoat_0.xyz, (float3)untraced_0);
            }
            else
            {
                lit_12 = _S1340;
            }
        }
        result_19 = result_19 * (1.0f - coatFresnel_0) + _S1316.occlusion_1 * _S1316.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, _S1316.clearcoatRoughness_0, _S1338) * lit_12;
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
        untraced_0 = 1.0f - TracedGlossyShare_0(roughness_32, 1.0f);
    }
    bool _S1341 = (emitted_4.x) >= 0.0f;
    if(_S1341)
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
        float3 _S1342 = EmitterSpecular_0(_S1316, view_59, position_101);
        environmentRadiance_0 = _S1342;
    }
    else
    {
        environmentRadiance_0 = (float3)0.0f;
    }
    float3 specular_7 = EmitterSpecularOverFrames_0(environmentRadiance_0, highlights_2);
    if(_S1341)
    {
        result_19 = result_19 + _S1316.diffuseColor_0 * emitted_4;
    }
    if(highlights_2)
    {
        result_19 = result_19 + untraced_0 * specular_7;
    }
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1343 = ClusterLights_0(position_101, clusterFirst_1, clusterCount_1);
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
            if(_S1343)
            {
                lightIt_4 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_1 + clusterIt_1);
            }
            else
            {
                lightIt_4 = clusterIt_1;
            }
            LightData_0 light_43 = gSetModelInstances_gLights_0.Load(lightIt_4);
            float3 toLight_16;
            float _S1344 = LightFalloff_0(light_43, position_101, toLight_16);
            float3 _S1345 = float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f);
            float weight_22 = _S1344 * saturate(dot(normal_97, toLight_16)) * dot(light_43.intensity_0.xyz, _S1345);
            if(weight_22 <= 0.0f)
            {
                clusterIt_1 = clusterIt_1 + 1U;
                continue;
            }
            float unshadowed_2 = unshadowed_1 + weight_22;
            float3 _S1346 = ShadowFactor_0(lightIt_4, light_43, position_101, _S1316.geometryNormal_5, toLight_16);
            float reaching_1 = reaching_0 + weight_22 * dot(_S1346, _S1345);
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
        if(_S1343)
        {
            lightIt_4 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_1 + clusterIt_1);
        }
        else
        {
            lightIt_4 = clusterIt_1;
        }
        LightData_0 light_44 = gSetModelInstances_gLights_0.Load(lightIt_4);
        float3 toLight_17;
        float3 attenuation_6 = LightAttenuation_0(lightIt_4, light_44, position_101, _S1316.geometryNormal_5, toLight_17);
        if(all(attenuation_6 <= 0.0f))
        {
            clusterIt_1 = clusterIt_1 + 1U;
            continue;
        }
        float3 halfway_1 = normalize(toLight_17 + view_59);
        float vDotH_0 = saturate(dot(view_59, halfway_1));
        float3 _S1347 = (float3)0.0f;
        float nDotL_9 = dot(normal_97, toLight_17);
        float3 lit_13;
        if(nDotL_9 > 0.0f)
        {
            float nDotH_5 = saturate(dot(normal_97, halfway_1));
            float3 lit_14 = BaseLobe_0(_S1316, view_59, toLight_17, nDotL_9);
            if((_S1316.retroreflection_1) > 0.0f)
            {
                lit_12 = lerp(lit_14, BaseLobe_0(_S1316, _S1319, toLight_17, nDotL_9), (float3)_S1316.retroreflection_1);
            }
            else
            {
                lit_12 = lit_14;
            }
            float3 lit_15 = lit_12 * nDotL_9;
            if(_S1337)
            {
                lit_13 = lit_15 * min(1.0f - _S1336 * sheenAlbedoView_0, 1.0f - _S1336 * SheenAlbedo_0(nDotL_9, _S1316.sheenRoughness_0)) + _S1316.sheenColor_0 * DistributionCharlie_0(nDotH_5, _S1316.sheenRoughness_0) * VisibilitySheen_0(nDotL_9, _S1317, _S1316.sheenRoughness_0) * nDotL_9;
            }
            else
            {
                lit_13 = lit_15;
            }
            lit_12 = lit_13;
        }
        else
        {
            lit_12 = _S1347;
        }
        if((_S1316.sea_1) > 0.0f)
        {
            lit_13 = lit_12 + OceanWaterLight_0(_S1316, view_59, toLight_17);
        }
        else
        {
            lit_13 = lit_12;
        }
        float3 lit_16;
        if((_S1316.seaFoam_0) > 0.0f)
        {
            lit_16 = lit_13 + OceanFoamLight_0(_S1316, toLight_17, nDotL_9);
        }
        else
        {
            lit_16 = lit_13;
        }
        if((_S1316.diffuseTransmission_1) > 0.0f)
        {
            gather_2 = nDotL_9 < 0.0f;
        }
        else
        {
            gather_2 = false;
        }
        float3 lit_17;
        if(gather_2)
        {
            lit_17 = lit_16 + _S1316.diffuseTransmission_1 * _S1316.diffuseTransmissionColor_0 / 3.1415927410125732f * - nDotL_9;
        }
        else
        {
            lit_17 = lit_16;
        }
        float coatNDotL_0 = dot(_S1316.clearcoatNormal_0, toLight_17);
        float3 lit_18;
        if((_S1316.clearcoat_1) > 0.0f)
        {
            float3 lit_19 = lit_17 * (1.0f - coatFresnel_0);
            if(coatNDotL_0 > 0.0f)
            {
                lit_18 = lit_19 + _S1316.clearcoat_1 * gatherShare_0 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, vDotH_0) * DistributionGgx_0(saturate(dot(_S1316.clearcoatNormal_0, halfway_1)), _S1339) * VisibilitySmithGgxCorrelated_0(coatNDotL_0, _S1338, _S1339) * coatNDotL_0;
            }
            else
            {
                lit_18 = lit_19;
            }
        }
        else
        {
            lit_18 = lit_17;
        }
        result_19 = result_19 + lit_18 * light_44.intensity_0.xyz * attenuation_6;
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

bool MaterialOcean_0(uint _S1348)
{
    bool _S1349;
    if(!Skipped_0(4096U))
    {
        _S1349 = (gSetMaterial_gMaterialData_0[_S1348].ocean_0) != 0U;
    }
    else
    {
        _S1349 = false;
    }
    return _S1349;
}

bool Layer_0(uint _S1350, uint _S1351)
{
    return ((gSetMaterial_gMaterialData_0[_S1350].flags_0) & _S1351) != 0U;
}

float3 MultiscatterColor_0(uint _S1352, float4 _S1353)
{
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S1352].multiscatterColor_0.xyz;
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S1352].flags_0) & 2147483648U) != 0U)
    {
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S1352].multiscatterColorView_0, _S1353).xyz;
    }
    else
    {
        multiscatter_3 = multiscatter_2;
    }
    return multiscatter_3;
}

float4 ShadeFragment_0(VertexOutput_0 input_0, bool isFrontFace_0, bool scatterPass_0)
{
    VertexP3fN3fTa4fT014fC4f_0 v_8 = input_0.vertex_0;
    uint materialId_3 = input_0.materialId_2;
    float2 _S1354 = float2(1.0f, 0.0f);
    float3 _S1355 = float3(0.0f, 1.0f, 0.0f);
    float oceanBubbles_0;
    float oceanFoam_0;
    float oceanRoughness_0;
    float oceanAnisotropy_0;
    float3 oceanUp_0;
    float2 oceanAlong_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        OceanPixel_0 pixel_14 = OceanPixelAt_0(v_8.texCoord01_0.xy);
        v_8.normal_1 = pixel_14.normal_22;
        oceanBubbles_0 = pixel_14.bubbles_0;
        oceanFoam_0 = pixel_14.foam_0;
        oceanRoughness_0 = pixel_14.roughness_7;
        oceanUp_0 = pixel_14.up_0;
        oceanAnisotropy_0 = pixel_14.anisotropy_1;
        oceanAlong_0 = pixel_14.along_3;
    }
    else
    {
        oceanBubbles_0 = 0.0f;
        oceanFoam_0 = 0.0f;
        oceanRoughness_0 = 0.0f;
        oceanUp_0 = _S1355;
        oceanAnisotropy_0 = 0.0f;
        oceanAlong_0 = _S1354;
    }
    float4 _S1356 = gSetMaterial_gMaterialData_0[materialId_3].color_0;
    float4 color_21 = v_8.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        color_21.xyz = lerp(color_21.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].bubbleWater_0.xyz * _S1356.xyz, (float3)oceanBubbles_0);
    }
    float3 kLuminance_0 = float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f);
    float3 waterColor_0 = color_21.xyz;
    color_21.xyz = lerp(color_21.xyz, (float3)0.40000000596046448f, (float3)oceanFoam_0);
    float sea_2;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        sea_2 = (1.0f - oceanFoam_0) * dot(waterColor_0, kLuminance_0) / max(dot(color_21.xyz, kLuminance_0), 9.99999993922529029e-09f);
    }
    else
    {
        sea_2 = 0.0f;
    }
    float _S1357 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {
        color_21.xyz = color_21.xyz * GroundChecker_0(v_8.texCoord01_0.xy, _S1357);
    }
    uint _S1358 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;
    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_19 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, v_8.texCoord01_0);
        if((sample_19.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {
            CutOutFragment_0();
        }
        color_21 = color_21 * sample_19;
    }
    bool unlit_0;
    if((_S1358 & 2U) != 0U)
    {
        unlit_0 = (SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].alphaView_0, v_8.texCoord01_0).x) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0);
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
    if((dot(v_8.normal_1, v_8.normal_1)) == 0.0f)
    {
        unlit_0 = true;
    }
    else
    {
        unlit_0 = (_S1358 & 64U) != 0U;
    }
    float3 normal_98;
    if(unlit_0)
    {
        normal_98 = float3(0.0f, 0.0f, 1.0f);
    }
    else
    {
        normal_98 = normalize(v_8.normal_1);
    }
    float3 geometryNormal_14 = faceSign_2 * normal_98;
    bool _S1359;
    if(!unlit_0)
    {
        _S1359 = (_S1358 & 4U) != 0U;
    }
    else
    {
        _S1359 = false;
    }
    if(_S1359)
    {
        normal_98 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_98, v_8.tangent_0, v_8.position_0, v_8.texCoord01_0, faceSign_2);
    }
    else
    {
        normal_98 = geometryNormal_14;
    }
    float4 _S1360 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;
    float3 emissive_2;
    if((_S1358 & 8U) != 0U)
    {
        emissive_2 = emissive_1 * EmissiveTexel_0(SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].emissiveView_0, v_8.texCoord01_0).xyz);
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
        if((_S1358 & 64U) != 0U)
        {
            unlitEmissive_0 = (float3)0.0f;
        }
        else
        {
            unlitEmissive_0 = emissive_2;
        }
        float3 value_4;
        bool _S1361 = DebugSurfaceValue_0(debugView_4, color_21.xyz, normal_98, geometryNormal_14, 1.0f, 0.0f, 1.0f, input_0.materialId_2, v_8.texCoord01_0.xy, value_4);
        if(_S1361)
        {
            return float4(value_4, color_21.w);
        }
        if(debugView_4 != 0U)
        {
            if(debugView_4 == 11U)
            {
                oceanUp_0 = color_21.xyz + unlitEmissive_0;
            }
            else
            {
                oceanUp_0 = (float3)0.0f;
            }
            return float4(oceanUp_0, color_21.w);
        }
        return float4(color_21.xyz + unlitEmissive_0, color_21.w);
    }
    float metallic_7 = gSetMaterial_gMaterialData_0[materialId_3].metallic_0;
    float roughness_33;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        roughness_33 = lerp(oceanRoughness_0, 1.0f, oceanFoam_0);
    }
    else
    {
        roughness_33 = gSetMaterial_gMaterialData_0[materialId_3].roughness_0;
    }
    float metallic_8;
    if((_S1358 & 32U) != 0U)
    {
        float2 sample_20 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].metallicRoughnessView_0, v_8.texCoord01_0).xy;
        float roughness_34 = roughness_33 * sample_20.x;
        metallic_8 = metallic_7 * sample_20.y;
        roughness_33 = roughness_34;
    }
    else
    {
        metallic_8 = metallic_7;
    }
    float occlusion_2;
    if((_S1358 & 16U) != 0U)
    {
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, v_8.texCoord01_0).x, _S1360.w);
    }
    else
    {
        occlusion_2 = 1.0f;
    }
    float _S1362 = 1.0f - oceanFoam_0;
    float specular_8 = gSetMaterial_gMaterialData_0[materialId_3].specular_0 * _S1362;
    float specular_9;
    if((_S1358 & 128U) != 0U)
    {
        specular_9 = specular_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, v_8.texCoord01_0).x;
    }
    else
    {
        specular_9 = specular_8;
    }
    float4 _S1363 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);
    float4 specularColor_3;
    if((_S1358 & 256U) != 0U)
    {
        specularColor_3 = specularColor_2 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularColorView_0, v_8.texCoord01_0);
    }
    else
    {
        specularColor_3 = specularColor_2;
    }
    Surface_0 surface_21;
    surface_21.occlusion_1 = occlusion_2;
    surface_21.normal_29 = normal_98;
    surface_21.geometryNormal_5 = geometryNormal_14;
    surface_21.sea_1 = sea_2;
    surface_21.seaUp_0 = oceanUp_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        oceanBubbles_0 = 0.80000001192092896f;
    }
    else
    {
        oceanBubbles_0 = 0.0f;
    }
    surface_21.seaFoam_0 = oceanBubbles_0;
    surface_21.clearcoat_1 = 0.0f;
    surface_21.clearcoatRoughness_0 = 0.0f;
    surface_21.clearcoatNormal_0 = geometryNormal_14;
    if(Layer_0(input_0.materialId_2, 1024U))
    {
        float4 _S1364 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;
        surface_21.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S1358 & 2048U) != 0U)
        {
            surface_21.clearcoat_1 = surface_21.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, v_8.texCoord01_0).x;
        }
        surface_21.clearcoatRoughness_0 = _S1364.y;
        if((_S1358 & 4096U) != 0U)
        {
            surface_21.clearcoatRoughness_0 = surface_21.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, v_8.texCoord01_0).x;
        }
        if((_S1358 & 8192U) != 0U)
        {
            surface_21.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S1364.z, normalize(v_8.normal_1), v_8.tangent_0, v_8.position_0, v_8.texCoord01_0, faceSign_2);
        }
    }
    float3 _S1365 = (float3)0.0f;
    surface_21.sheenColor_0 = _S1365;
    surface_21.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {
        float4 _S1366 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;
        surface_21.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S1358 & 32768U) != 0U)
        {
            surface_21.sheenColor_0 = surface_21.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, v_8.texCoord01_0).xyz;
        }
        surface_21.sheenRoughness_0 = _S1366.w;
        if((_S1358 & 65536U) != 0U)
        {
            surface_21.sheenRoughness_0 = surface_21.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, v_8.texCoord01_0).x;
        }
    }
    if((_S1358 & 512U) != 0U)
    {
        surface_21.f0_4 = specularColor_3.xyz;
        surface_21.f90_3 = 1.0f;
        surface_21.diffuseColor_0 = color_21.xyz;
        surface_21.roughness_10 = 1.0f - saturate(gSetMaterial_gMaterialData_0[materialId_3].roughness_0 * specularColor_3.w);
    }
    else
    {
        float ior_8 = _S1363.w;
        float reflectance_3 = (ior_8 - 1.0f) / (ior_8 + 1.0f);
        float3 _S1367 = (float3)metallic_8;
        surface_21.f0_4 = lerp(min(reflectance_3 * reflectance_3 * specularColor_3.xyz, (float3)1.0f) * specular_9, color_21.xyz, _S1367);
        surface_21.f90_3 = lerp(specular_9, 1.0f, metallic_8);
        surface_21.diffuseColor_0 = lerp(color_21.xyz, _S1365, _S1367);
        surface_21.roughness_10 = roughness_33;
    }
    uint viewId_8 = gShadingViewId_0;
    float3 view_60 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - v_8.position_0);
    surface_21.transmitted_0 = _S1365;
    gShadingTransmissive_0 = false;
    float transmissionSpread_0;
    float transmissionIor_0;
    float transmission_2;
    float transmissionThickness_0;
    if(Layer_0(input_0.materialId_2, 131072U))
    {
        float4 _S1368 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S1358 & 262144U) != 0U)
        {
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, v_8.texCoord01_0).x;
        }
        else
        {
            transmissionSpread_0 = transmission_3;
        }
        float transmissionThickness_1 = _S1368.y;
        if((_S1358 & 524288U) != 0U)
        {
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_8.texCoord01_0).x;
        }
        else
        {
            transmissionIor_0 = transmissionThickness_1;
        }
        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S1363.w;
        float _S1369 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S1368.w;
        surface_21.diffuseColor_0 = surface_21.diffuseColor_0 * (1.0f - transmissionSpread_0);
        float _S1370 = transmissionSpread_0;
        transmissionSpread_0 = _S1369;
        transmissionIor_0 = transmissionIor_1;
        transmission_2 = _S1370;
        transmissionThickness_0 = transmissionThickness_2;
    }
    else
    {
        transmissionSpread_0 = 0.0f;
        transmissionIor_0 = 1.0f;
        transmission_2 = 0.0f;
        transmissionThickness_0 = 0.0f;
    }
    surface_21.anisotropy_2 = 0.0f;
    surface_21.anisotropyT_0 = _S1365;
    surface_21.anisotropyB_0 = _S1365;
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
        float4 _S1371 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;
        float strength_5 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;
        float2 direction_42;
        if((_S1358 & 2097152U) != 0U)
        {
            TextureView_0 _S1372 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);
            frameView_0 = _S1372;
            float3 sample_21 = SampleView_0(_S1372, ViewTexCoord_0(_S1372, v_8.texCoord01_0)).xyz;
            float strength_6 = strength_5 * sample_21.z;
            direction_42 = sample_21.xy * 2.0f - 1.0f;
            thickness_7 = strength_6;
        }
        else
        {
            direction_42 = _S1354;
            thickness_7 = strength_5;
        }
        float _S1373 = _S1371.y;
        float _S1374 = direction_42.x;
        float _S1375 = _S1371.z;
        float _S1376 = direction_42.y;
        float3x3 frame_4 = SurfaceFrame_0(normalize(v_8.normal_1), v_8.tangent_0, v_8.position_0, v_8.texCoord01_0, frameView_0, faceSign_2);
        float3 t_18 = (_S1373 * _S1374 - _S1375 * _S1376) * frame_4[int(0)] - (_S1375 * _S1374 + _S1373 * _S1376) * frame_4[int(1)];
        float3 t_19 = t_18 - normal_98 * dot(normal_98, t_18);
        if((dot(t_19, t_19)) > 9.99999993922529029e-09f)
        {
            surface_21.anisotropy_2 = saturate(thickness_7);
            float3 _S1377 = normalize(t_19);
            surface_21.anisotropyT_0 = _S1377;
            surface_21.anisotropyB_0 = cross(normal_98, _S1377);
        }
    }
    if(MaterialOcean_0(input_0.materialId_2))
    {
        unlit_0 = oceanAnisotropy_0 > 0.0f;
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        float3 t_20 = float3(oceanAlong_0.x, 0.0f, oceanAlong_0.y);
        float3 t_21 = t_20 - normal_98 * dot(normal_98, t_20);
        if((dot(t_21, t_21)) > 9.99999993922529029e-09f)
        {
            surface_21.anisotropy_2 = oceanAnisotropy_0 * _S1362;
            float3 _S1378 = normalize(t_21);
            surface_21.anisotropyT_0 = _S1378;
            surface_21.anisotropyB_0 = cross(normal_98, _S1378);
        }
    }
    surface_21.iridescence_1 = 0.0f;
    surface_21.iridescenceFresnel_0 = _S1365;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {
        float4 _S1379 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;
        surface_21.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S1358 & 8388608U) != 0U)
        {
            surface_21.iridescence_1 = surface_21.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, v_8.texCoord01_0).x;
        }
        float _S1380 = _S1379.w;
        if((_S1358 & 16777216U) != 0U)
        {
            thickness_7 = lerp(_S1379.z, _S1380, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, v_8.texCoord01_0).x);
        }
        else
        {
            thickness_7 = _S1380;
        }
        surface_21.iridescenceFresnel_0 = IridescenceFresnel_0(1.0f, _S1379.y, max(dot(normal_98, view_60), 9.9999997473787516e-05f), thickness_7, surface_21.f0_4);
    }
    surface_21.diffuseTransmission_1 = 0.0f;
    surface_21.diffuseTransmissionColor_0 = _S1365;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {
        float4 _S1381 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;
        surface_21.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S1358 & 67108864U) != 0U)
        {
            surface_21.diffuseTransmission_1 = surface_21.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, v_8.texCoord01_0).x;
        }
        surface_21.diffuseTransmissionColor_0 = _S1381.xyz;
        if((_S1358 & 134217728U) != 0U)
        {
            surface_21.diffuseTransmissionColor_0 = surface_21.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, v_8.texCoord01_0).xyz;
        }
    }
    float3 _S1382 = (float3)1.0f;
    if((surface_21.diffuseTransmission_1) > 0.0f)
    {
        float4 _S1383 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float thickness_8 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S1358 & 524288U) != 0U)
        {
            thickness_7 = thickness_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_8.texCoord01_0).x;
        }
        else
        {
            thickness_7 = thickness_8;
        }
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S1383.z, thickness_7 * input_0.modelScale_0);
    }
    else
    {
        unlitEmissive_0 = _S1382;
    }
    surface_21.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_21.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S1358 & 536870912U) != 0U)
        {
            surface_21.retroreflection_1 = surface_21.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, v_8.texCoord01_0).x;
        }
    }
    float3 value_5;
    bool _S1384 = DebugSurfaceValue_0(debugView_4, color_21.xyz, normal_98, geometryNormal_14, surface_21.roughness_10, metallic_8, occlusion_2, input_0.materialId_2, v_8.texCoord01_0.xy, value_5);
    if(_S1384)
    {
        return float4(value_5, color_21.w);
    }
    float3 scattered_1 = _S1365;
    if(Layer_0(input_0.materialId_2, 1073741824U))
    {
        unlit_0 = (surface_21.diffuseTransmission_1) > 0.0f;
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        float3 _S1385 = MultiscatterColor_0(input_0.materialId_2, v_8.texCoord01_0);
        if(scatterPass_0)
        {
            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, v_8.position_0);
            if(measured_0 >= 0.0f)
            {
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);
            }
            float3 _S1386 = ScatterLight_0(surface_21, view_60, v_8.position_0, _S1385, unlitEmissive_0);
            return float4(_S1386, float(input_0.materialId_2 + 1U));
        }
        bool _S1387 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);
        if(!_S1387)
        {
            float3 _S1388 = ScatterLight_0(surface_21, view_60, v_8.position_0, _S1385, unlitEmissive_0);
            scattered_1 = _S1388;
        }
        scattered_1 = scattered_1 * ((1.0f - metallic_8) * (1.0f - surface_21.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_21, view_60)));
        unlitEmissive_0 = _S1365;
    }
    else
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
    }
    float _S1389 = 1.0f - metallic_8;
    surface_21.diffuseTransmissionColor_0 = surface_21.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S1389 * (1.0f - transmission_2));
    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_21, view_60));
    if(debugView_4 == 11U)
    {
        return float4(emissive_3, color_21.w);
    }
    bool dispersion_1 = transmissionSpread_0 > 0.0f;
    if(dispersion_1)
    {
        oceanUp_0 = transmissionIor_0 + float3(- transmissionSpread_0, 0.0f, transmissionSpread_0);
    }
    else
    {
        oceanUp_0 = (float3)transmissionIor_0;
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
        bool _S1390 = FragmentHelper_0();
        unlit_0 = !_S1390;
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
            directions_1[rayIt_3] = _S1365;
            rayIt_3 = rayIt_3 + 1U;
        }
        float  shares_1[int(2)];
        SharpReflections_0(surface_21, view_60, directions_1[0U], shares_1[int(0)], directions_1[1U], shares_1[int(1)]);
        bool  tracing_0[int(5)];
        tracing_0[0U] = (shares_1[int(0)]) > 0.0f;
        tracing_0[1U] = (shares_1[int(1)]) > 0.0f;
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
            uint _S1391 = 2U + channel_1;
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
                bool _S1392 = TransmittedTraced_0(normal_98, view_60, v_8.position_0, surface_21.roughness_10, oceanUp_0[channel_1], transmissionThickness_0, viewId_8, channel_1, directions_1[_S1391]);
                _S1359 = _S1392;
            }
            else
            {
                _S1359 = false;
            }
            tracing_0[_S1391] = _S1359;
            channel_1 = channel_1 + 1U;
        }
        TracedFragmentRays_0(v_8.position_0, geometryNormal_14, directions_1, tracing_0, TransmissionSolid_0(transmissionThickness_0), gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, traced_6);
        if(transmission_2 > 0.0f)
        {
            GlassLight_0(surface_21.roughness_10, dispersion_1, traced_6);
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
            float3 channelLight_0 = TransmittedLight_0(normal_98, view_60, v_8.position_0, surface_21.roughness_10, oceanUp_0[channel_1], transmissionThickness_0, gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, viewId_8, traced_6[2U + channel_1]);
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
        surface_21.transmitted_0 = transmission_2 * _S1389 * color_21.xyz * light_45;
    }
    float3 shaded_0 = Shade_0(surface_21, view_60, v_8.position_0, traced_6[0U], traced_6[1U]);
    if(debugView_4 != 0U)
    {
        oceanUp_0 = shaded_0;
    }
    else
    {
        oceanUp_0 = shaded_0 + scattered_1 + emissive_3;
    }
    return float4(oceanUp_0, color_21.w);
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
    float _S1393 = color_23.w;
    if(_S1393 <= 0.0f)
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
    float _S1394 = saturate(_S1393);
    result_20.color_2 = PackR11G11B10_0(color_23.xyz * _S1394);
    result_20.alphaDepth_0 = (uint(_S1394 * 255.0f + 0.5f) << int(24)) | ((1065353216U - asuint(saturate(input_1.hPos_0.z))) >> int(6));
    result_20.next_0 = next_5;
    gSetGlobalBuffers_gOitNodes_0[node_3] = result_20;
    return;
}

