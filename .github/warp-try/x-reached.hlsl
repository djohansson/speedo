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
    uint groundPattern_0;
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
    uint padding0_0;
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

struct EmitterTriangle_0
{
    float4 corner_0;
    float4 edge1_0;
    float4 edge2_0;
};

StructuredBuffer<EmitterTriangle_0 >  gSetModelInstances_gEmitters_0[int(4)] : register(t78, space7);

struct EmitterNode_0
{
    float4 low_0;
    float4 high_0;
    float4 axis_0;
};

StructuredBuffer<EmitterNode_0 >  gSetModelInstances_gEmitterTree_0[int(4)] : register(t82, space7);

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

StructuredBuffer<ShadowTraceData_0 >  gSetModelInstances_gShadowTrace_0[int(4)] : register(t86, space7);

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
    uint padding0_1;
};

StructuredBuffer<EmitterData_0 >  gSetModelInstances_gEmitterData_0[int(4)] : register(t90, space7);

RWStructuredBuffer<uint4 > gSetModelInstances_gEmitterReservoirs_0 : register(u41, space7);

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
    uint fogIrradiance_0;
    uint padding0_2;
    uint padding1_2;
    uint padding2_2;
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
    uint4 cloudShadowTurns_0;
    float4 cloudMotion_0;
    float4 cloudEnvironment_0;
    float4 cloudVolume_0;
};

StructuredBuffer<AerialPerspectiveData_0 >  gSetModelInstances_gAerialPerspectiveData_0[int(4)] : register(t94, space7);

struct OceanWaves_0
{
    float4 cascadeSizes_0;
    float4 bandLow_0;
    float4 bandHigh_0;
    float4 wind_0;
    float4 windSpectrum_0;
    float4 swell_0;
    float4 swellShape_0;
    uint timeSteps_0;
    float timeRest_0;
    float choppiness_0;
    uint padding0_3;
};

struct OceanData_0
{
    OceanWaves_0 waves_0;
    float4 surface_0;
    float4 finestSpacings_0;
    float4 water_0;
    float4 waterPure_0;
    float4 waterMany_0;
    float timeStep_0;
    uint parity_0;
    uint history_1;
    float whitecapThreshold_0;
    uint foamFirstStep_0;
    uint foamStepCount_0;
    uint foamReset_0;
    float foamAge_0;
    float whitecapWaveNumber_0;
    float slopeVariance_0;
    uint present_0;
    uint light_0;
    float4 foamLives_0;
    float4 bubbleWater_0;
    float4 breakingSpeeds_0;
    float spray_0;
    float sprayCell_0;
    uint sprayRecord_0;
    float seaHeight_0;
    float shorterDivergence_0;
    float sprayHeight_0;
    float froth_0;
    float frothSize_0;
    float sprayDistance_0;
    float foamTrails_0;
    float foamTrailBlur_0;
    float foamTrailCurl_0;
    float breakLead_0;
    float foamTrailStreaks_0;
    uint referenceFrameCount_0;
    uint lightSideCount_0;
    uint lightLevelCount_0;
    uint lightSize_0;
    uint lightSliceCount_0;
    uint diffuseRow_0;
    float4 lightShear_0;
    float4  lightLevels_0[int(4)];
    float4  lightLevelsBefore_0[int(4)];
    float4  lightBlurs_0[int(64)];
    float4 lightCasterMin_0;
    float4 lightCasterMax_0;
    float4 lightReach_0;
    float4  waterOptics_0[int(13)];
    float4  waterRgb_0[int(13)];
};

StructuredBuffer<OceanData_0 >  gSetModelInstances_gOceanData_0[int(4)] : register(t106, space7);

RaytracingAccelerationStructure  gSetModelInstances_gBvhScene_0[int(4)] : register(t110, space7);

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

Texture3D<float4 >  gSetGlobalTextures_gAerialPerspective_0[int(3)] : register(t1031, space2);

Texture3D<float4 > gSetGlobalTextures_gFogVolume_0 : register(t1036, space2);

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

struct FogMedium_0
{
    float4 fog_1;
    float4 fogBanks_1;
    float4 fogBankPlace_1;
};

FogMedium_0 FogMediumOf_0(uint _S71, int _S72)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S73 = gSetModelInstances_gAerialPerspectiveData_0[_S71];
    FogMedium_0 medium_0;
    medium_0.fog_1 = _S73[_S72].fog_0;
    medium_0.fogBanks_1 = _S73[_S72].fogBanks_0;
    medium_0.fogBankPlace_1 = _S73[_S72].fogBankPlace_0;
    return medium_0;
}

float FogLayerDepthToSky_0(float extinction_0, float height_0, float altitude_0, float rise_0)
{
    return extinction_0 * height_0 * exp(- max(altitude_0, 0.0f) / height_0) / max(rise_0, sqrt(2.0f * height_0 / 19980.529296875f));
}

float FogDepthToSky_0(FogMedium_0 medium_1, float altitude_1, float rise_1)
{
    return FogLayerDepthToSky_0(medium_1.fog_1.x, medium_1.fog_1.y, altitude_1, rise_1) + FogLayerDepthToSky_0(medium_1.fog_1.z, medium_1.fog_1.w, altitude_1 - medium_1.fogBankPlace_1.w, rise_1);
}

float FogDepthToSky_1(uint _S74, int _S75, float _S76, float _S77)
{
    return FogDepthToSky_0(FogMediumOf_0(_S74, _S75), _S76, _S77);
}

float FogLayerDepthAlong_0(float extinction_1, float height_1, float from_3, float to_0, float length_0)
{
    float _S78 = max(from_3, 0.0f);
    float _S79 = max(to_0, 0.0f);
    float a_1 = exp(- _S78 / height_1);
    float b_0 = exp(- _S79 / height_1);
    float _S80 = _S79 - _S78;
    float mean_0;
    if((abs(_S80)) > (0.0010000000474974513f * height_1))
    {
        mean_0 = (a_1 - b_0) * height_1 / _S80;
    }
    else
    {
        mean_0 = 0.5f * (a_1 + b_0);
    }
    return extinction_1 * mean_0 * length_0;
}

float FogDepthAlong_0(FogMedium_0 medium_2, float from_4, float to_1, float length_1)
{
    float _S81 = medium_2.fogBankPlace_1.w;
    return FogLayerDepthAlong_0(medium_2.fog_1.x, medium_2.fog_1.y, from_4, to_1, length_1) + FogLayerDepthAlong_0(medium_2.fog_1.z, medium_2.fog_1.w, from_4 - _S81, to_1 - _S81, length_1);
}

float FogDepthAlong_1(uint _S82, int _S83, float _S84, float _S85, float _S86)
{
    return FogDepthAlong_0(FogMediumOf_0(_S82, _S83), _S84, _S85, _S86);
}

float LightFog_0(LightData_0 light_1, float3 position_2, float3 toLight_0)
{
    uint _S87 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S88 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S89;
    if((_S88[int(0)].enabled_2) == 0U)
    {
        _S89 = true;
    }
    else
    {
        _S89 = (_S88[int(0)].fog_0.x) <= 0.0f;
    }
    if(_S89)
    {
        return 1.0f;
    }
    float _S90 = AerialPerspectiveAltitude_0(_S87, int(0), position_2.y);
    if((light_1.type_0) == 0U)
    {
        return exp(- FogDepthToSky_1(_S87, int(0), _S90, toLight_0.y));
    }
    return exp(- FogDepthAlong_1(_S87, int(0), _S90, AerialPerspectiveAltitude_0(_S87, int(0), light_1.positionRange_0.y), distance(light_1.positionRange_0.xyz, position_2) * _S88[int(0)].metersPerUnit_1 * 0.0010000000474974513f));
}

float3 CloudShadowDirection_0(float3 toLight_1)
{
    return normalize(float3(toLight_1.x, max(toLight_1.y, 0.079999998211860657f), toLight_1.z));
}

float CloudShadowExtent_0(uint level_3)
{
    return 60.0f / pow(3.0f, float(3U - level_3));
}

float CloudShadowAt_0(uint _S91, int _S92, float3 _S93, float3 _S94)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S95 = gSetModelInstances_gAerialPerspectiveData_0[_S91];
    if(!((_S95[_S92].cloudShadow_0.x) > 0.0f))
    {
        return 1.0f;
    }
    float under_0 = _S95[_S92].clouds_0.y - AerialPerspectiveAltitude_0(_S91, _S92, _S93.y);
    if(!(under_0 > 0.0f))
    {
        return 1.0f;
    }
    float3 along_0 = CloudShadowDirection_0(_S94);
    float2 place_0 = _S93.xz * (_S95[_S92].metersPerUnit_1 * 0.0010000000474974513f) + along_0.xz * (under_0 / along_0.y) - _S95[_S92].cloudShadowPlace_0.xy;
    float2 fromEye_0 = abs(place_0 - _S95[_S92].cloudShadowMiddle_0.xy);
    float _S96 = max(fromEye_0.x, fromEye_0.y);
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
        float _S97 = half_0 * 0.89999997615814209f;
        if(_S96 < _S97)
        {
            uint _S98 = 120U + level_4;
            float shadow_0 = gSetGlobalTextures_gTextures_0[_S98].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / extent_0, 0.0f).x;
            float next_1 = smoothstep(half_0 * 0.69999998807907104f, _S97, _S96);
            float shadow_1;
            if(next_1 > 0.0f)
            {
                shadow_1 = lerp(shadow_0, gSetGlobalTextures_gTextures_0[_S98 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / (extent_0 * 3.0f), 0.0f).x, next_1);
            }
            else
            {
                shadow_1 = shadow_0;
            }
            return shadow_1;
        }
        level_4 = level_4 + 1U;
    }
    return gSetGlobalTextures_gTextures_0[123U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / 60.0f, 0.0f).x;
}

float LightClouds_0(LightData_0 light_2, float3 position_3, float3 toLight_2)
{
    if(Skipped_0(2048U))
    {
        return 1.0f;
    }
    uint _S99 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S100 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S101;
    if(!((_S100[int(0)].cloudShadow_0.x) > 0.0f))
    {
        _S101 = true;
    }
    else
    {
        _S101 = (light_2.type_0) != 0U;
    }
    if(_S101)
    {
        _S101 = true;
    }
    else
    {
        _S101 = (dot(toLight_2, _S100[int(0)].sun_0.xyz)) < 0.99949997663497925f;
    }
    if(_S101)
    {
        return 1.0f;
    }
    return CloudShadowAt_0(_S99, int(0), position_3, toLight_2);
}

float Luminance_0(float3 color_3)
{
    return dot(color_3, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f));
}

bool GiTracesBvh_0(GiData_0 gi_4)
{
    return (gi_4.trace_0) == 1U;
}

float GiFadeBoxExit_0(float4 fadeCenter_2, float4 fadeExtent_2, float3 origin_4, float3 direction_5)
{
    float3 relative_0 = origin_4 - fadeCenter_2.xyz;
    float3 _S102 = fadeExtent_2.xyz;
    if(any((abs(relative_0)) > _S102))
    {
        return 0.0f;
    }
    float3 distances_0 = (select(direction_5 >= 0.0f, _S102, - _S102) - relative_0) / select((abs(direction_5)) > 9.99999993922529029e-09f, direction_5, (float3)9.99999993922529029e-09f);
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
        uint3 _S103 = clip_6.volumeSize_1.xyz;
        float3 _S104 = origin_5 + direction_6 * travelled_0;
        float _S105 = clip_6.volumeOrigin_1.w;
        float3 start_0 = (_S104 - clip_6.volumeOrigin_1.xyz) / _S105 + direction_6 * 0.0010000000474974513f;
        int3 _S106 = int3(floor(start_0));
        int3 voxel_7 = _S106;
        vector<bool,3> _S107 = direction_6 >= 0.0f;
        int3 _S108 = select(_S107, (int3)int(1), (int3)int(-1));
        float3 inverse_0 = 1.0f / max(abs(direction_6), (float3)9.99999993922529029e-09f);
        float3 next_2 = select(_S107, float3(_S106 + int(1)) - start_0, start_0 - float3(_S106)) * inverse_0;
        float _S109 = (distance_1 - travelled_0) / _S105;
        float _S110;
        if(box_0)
        {
            _S110 = GiFadeBoxExit_0(clip_6.fadeCenter_1, clip_6.fadeExtent_1, _S104, direction_6) / _S105;
        }
        else
        {
            _S110 = 1.00000001504746622e+30f;
        }
        bool _S111 = clipIt_1 > (gi_5.clip_0);
        float t_1 = 0.0f;
        bool first_1 = _S111;
        float passedT_0 = -1.0e+09f;
        uint passedNormal_0 = 0U;
        for(;;)
        {
            if(t_1 < _S109)
            {
            }
            else
            {
                left_0 = false;
                break;
            }
            if(!GiInside_0(voxel_7, _S103))
            {
                left_0 = true;
            }
            else
            {
                left_0 = t_1 > _S110;
            }
            if(left_0)
            {
                left_0 = true;
                break;
            }
            GiVoxel_0 found_1 = gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S103)];
            bool _S112;
            if(((gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S103)].albedo_0) >> int(24)) != 0U)
            {
                _S112 = !first_1;
            }
            else
            {
                _S112 = false;
            }
            if(_S112)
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
                    return travelled_0 + t_1 * _S105;
                }
                passedT_0 = t_1;
                passedNormal_0 = found_1.normal_0;
            }
            bool _S113;
            if((next_2.x) < (next_2.y))
            {
                _S113 = (next_2.x) < (next_2.z);
            }
            else
            {
                _S113 = false;
            }
            if(_S113)
            {
                float _S114 = next_2.x;
                next_2[int(0)] = next_2[int(0)] + inverse_0.x;
                voxel_7[int(0)] = voxel_7[int(0)] + _S108.x;
                t_1 = _S114;
            }
            else
            {
                float t_2;
                if((next_2.y) < (next_2.z))
                {
                    float _S115 = next_2.y;
                    next_2[int(1)] = next_2[int(1)] + inverse_0.y;
                    voxel_7[int(1)] = voxel_7[int(1)] + _S108.y;
                    t_2 = _S115;
                }
                else
                {
                    float _S116 = next_2.z;
                    next_2[int(2)] = next_2[int(2)] + inverse_0.z;
                    voxel_7[int(2)] = voxel_7[int(2)] + _S108.z;
                    t_2 = _S116;
                }
                t_1 = t_2;
            }
            first_1 = false;
        }
        if(!left_0)
        {
            return distance_1;
        }
        float travelled_1 = travelled_0 + t_1 * _S105;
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
    float _S117;
    if(GiTracesBvh_0(gi_7))
    {
        BvhHit_0 hit_3 = GiTraceTriangles_0(gi_7, origin_7, direction_8, distance_3, true, moving_3, true);
        bool _S118;
        if(BvhHitSomething_0(hit_3))
        {
            _S118 = true;
        }
        else
        {
            _S118 = hit_3.capped_0;
        }
        if(_S118)
        {
            _S117 = 0.0f;
        }
        else
        {
            _S117 = 1.0f;
        }
        return _S117;
    }
    if((GiOccluderDistance_0(gi_7, origin_7, direction_8, distance_3)) < distance_3)
    {
        _S117 = 0.0f;
    }
    else
    {
        _S117 = 1.0f;
    }
    return _S117;
}

float3 GiHitIrradiance_0(GiData_0 gi_8, float3 position_4, float3 normal_8, float random_0, float room_0)
{
    uint frameIndex_1 = gPushConstants_0.frameIndex_0;
    uint lastClip_0 = gi_8.clipCount_0 - 1U;
    float3 _S119 = (float3)0.0f;
    uint3 _S120 = uint3(clamp((position_4 - gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.xyz) / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.w * float3(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeSize_0.xyz)) * 16.0f, _S119, (float3)15.0f));
    uint2 range_0 = gSetModelInstances_gGiLightCells_0[gPushConstants_0.frameIndex_0].Load(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].lightCellFirst_0 + (_S120.z * 16U + _S120.y) * 16U + _S120.x);
    uint _S121 = range_0.x;
    float chosenWeight_0 = 0.0f;
    float3 chosen_0 = _S119;
    float3 chosenToLight_0 = _S119;
    float chosenDistance_0 = 0.0f;
    uint lightIt_0 = _S121;
    float total_0 = 0.0f;
    float _S122 = random_0;
    for(;;)
    {
        if(lightIt_0 < (_S121 + range_0.y))
        {
        }
        else
        {
            break;
        }
        LightData_0 light_3 = gSetModelInstances_gLights_0.Load(gSetModelInstances_gGiLightIndices_0[frameIndex_1].Load(lightIt_0));
        float distance_4;
        float attenuation_0;
        float3 toLight_3;
        if((light_3.type_0) == 0U)
        {
            toLight_3 = - light_3.direction_0.xyz;
            distance_4 = 1.00000001504746622e+30f;
            attenuation_0 = 1.0f;
        }
        else
        {
            float3 offset_0 = light_3.positionRange_0.xyz - position_4;
            float _S123 = max(dot(offset_0, offset_0), 9.99999993922529029e-09f);
            float distance_5 = sqrt(_S123);
            float3 toLight_4 = offset_0 / distance_5;
            float attenuation_1 = 1.0f / _S123;
            float _S124 = light_3.positionRange_0.w;
            if(_S124 > 0.0f)
            {
                float ratio_0 = distance_5 / _S124;
                float window_0 = saturate(1.0f - ratio_0 * ratio_0 * ratio_0 * ratio_0);
                distance_4 = attenuation_1 * (window_0 * window_0);
            }
            else
            {
                distance_4 = attenuation_1;
            }
            if((light_3.type_0) == 2U)
            {
                float cone_0 = saturate(dot(light_3.direction_0.xyz, - toLight_4) * light_3.spotScale_0 + light_3.spotOffset_0);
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
        float3 unshadowed_0 = light_3.intensity_0.xyz * attenuation_0 * LightFog_0(light_3, position_4, toLight_3) * LightClouds_0(light_3, position_4, toLight_3) * nDotL_0;
        float weight_0 = Luminance_0(unshadowed_0);
        if(weight_0 <= 0.0f)
        {
            lightIt_0 = lightIt_0 + 1U;
            continue;
        }
        float total_1 = total_0 + weight_0;
        float share_0 = weight_0 / total_1;
        float chosenWeight_1;
        float chosenDistance_1;
        float _S125;
        float3 chosen_1;
        float3 chosenToLight_1;
        if(_S122 < share_0)
        {
            float _S126 = _S122 / share_0;
            chosenWeight_1 = weight_0;
            chosen_1 = unshadowed_0;
            chosenToLight_1 = toLight_3;
            chosenDistance_1 = distance_4;
            _S125 = _S126;
        }
        else
        {
            float _S127 = (_S122 - share_0) / max(1.0f - share_0, 9.99999997475242708e-07f);
            chosenWeight_1 = chosenWeight_0;
            chosen_1 = chosen_0;
            chosenToLight_1 = chosenToLight_0;
            chosenDistance_1 = chosenDistance_0;
            _S125 = _S127;
        }
        chosenWeight_0 = chosenWeight_1;
        chosen_0 = chosen_1;
        chosenToLight_0 = chosenToLight_1;
        chosenDistance_0 = chosenDistance_1;
        total_0 = total_1;
        _S122 = _S125;
        lightIt_0 = lightIt_0 + 1U;
    }
    if(chosenWeight_0 <= 0.0f)
    {
        return _S119;
    }
    float _S128 = min(gi_8.cacheAnchorBias_0, max(0.5f * room_0, gi_8.cacheAnchorBias_0 / 32.0f));
    float3 _S129 = chosen_0 * (total_0 / chosenWeight_0);
    float _S130 = GiVisibility_0(gi_8, position_4 + normal_8 * _S128, chosenToLight_0, chosenDistance_0 - _S128, true);
    return _S129 * _S130;
}

bool EmittersLight_0()
{
    bool _S131;
    if(!Skipped_0(16U))
    {
        _S131 = (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).count_0) > 0U;
    }
    else
    {
        _S131 = false;
    }
    return _S131;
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
    uint _S132 = (hit_4.flags_3) >> 8U;
    float3 emission_0 = gSetMaterial_gMaterialData_0[_S132].emissive_0.xyz;
    bool _S133;
    if(any(emission_0 > 0.0f))
    {
        _S133 = ((gSetMaterial_gMaterialData_0[_S132].flags_0) & 8U) != 0U;
    }
    else
    {
        _S133 = false;
    }
    float3 emission_1;
    if(_S133)
    {
        float _S134 = hit_4.barycentrics_0.x;
        float _S135 = hit_4.barycentrics_0.y;
        TextureView_0 view_6 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S132].emissiveView_0);
        float4 _S136 = SampleViewLevel_0(view_6, ViewTexCoord_0(view_6, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0)).texCoord01_0 * (1.0f - _S134 - _S135) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 1U)).texCoord01_0 * _S134 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 2U)).texCoord01_0 * _S135), 1.0f);
        emission_1 = emission_0 * EmissiveTexel_0(_S136.xyz);
    }
    else
    {
        emission_1 = emission_0;
    }
    return emission_1;
}

float3 GiDiffuseColor_0(uint _S137, float3 _S138, float4 _S139)
{
    uint _S140 = gSetMaterial_gMaterialData_0[_S137].flags_0;
    bool _S141;
    if(((gSetMaterial_gMaterialData_0[_S137].flags_0) & 1073741824U) == 0U)
    {
        _S141 = true;
    }
    else
    {
        _S141 = (_S140 & 33554432U) == 0U;
    }
    if(_S141)
    {
        return _S138;
    }
    float share_1 = gSetMaterial_gMaterialData_0[_S137].diffuseTransmission_0.w;
    float share_2;
    if((_S140 & 67108864U) != 0U)
    {
        TextureView_0 view_7 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S137].diffuseTransmissionView_0);
        float4 _S142 = SampleViewLevel_0(view_7, ViewTexCoord_0(view_7, _S139), 6.0f);
        share_2 = share_1 * _S142.x;
    }
    else
    {
        share_2 = share_1;
    }
    float3 multiscatter_0 = gSetMaterial_gMaterialData_0[_S137].multiscatterColor_0.xyz;
    float3 multiscatter_1;
    if((_S140 & 2147483648U) != 0U)
    {
        TextureView_0 view_8 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S137].multiscatterColorView_0);
        float4 _S143 = SampleViewLevel_0(view_8, ViewTexCoord_0(view_8, _S139), 6.0f);
        multiscatter_1 = multiscatter_0 * _S143.xyz;
    }
    else
    {
        multiscatter_1 = multiscatter_0;
    }
    return lerp(_S138, multiscatter_1, (float3)saturate(share_2));
}

float4 EnvironmentBrdfTexel_0(float roughness_1, float nDotV_0)
{
    return gSetGlobalTextures_gTextures_0[113U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], saturate(float2(nDotV_0, roughness_1)) * 0.96875f + 0.015625f, 0.0f);
}

float2 EnvironmentBrdfTerms_0(float roughness_2, float nDotV_1)
{
    return EnvironmentBrdfTexel_0(roughness_2, nDotV_1).xy;
}

float3 SpecularEnergyCompensation_0(float3 f0_0, float2 terms_0)
{
    return 1.0f + f0_0 * (1.0f / max(terms_0.x + terms_0.y, 9.9999997473787516e-05f) - 1.0f);
}

float3 EnvironmentBrdf_0(float3 f0_1, float f90_0, float roughness_3, float nDotV_2)
{
    float2 terms_1 = EnvironmentBrdfTerms_0(roughness_3, nDotV_2);
    return (f0_1 * terms_1.x + f90_0 * terms_1.y) * SpecularEnergyCompensation_0(f0_1, terms_1);
}

float3 GiReflectance_0(uint _S144, float3 _S145, float _S146, float _S147)
{
    float3 f0_2;
    float3 diffuse_0;
    float f90_1;
    float _S148;
    if(((gSetMaterial_gMaterialData_0[_S144].flags_0) & 512U) != 0U)
    {
        float _S149 = 1.0f - saturate(_S147);
        f0_2 = gSetMaterial_gMaterialData_0[_S144].specularColor_0.xyz;
        f90_1 = 1.0f;
        _S148 = _S149;
        diffuse_0 = _S145;
    }
    else
    {
        float _S150 = gSetMaterial_gMaterialData_0[_S144].specularColor_0.w;
        float reflectance_0 = (_S150 - 1.0f) / (_S150 + 1.0f);
        float _S151 = lerp(gSetMaterial_gMaterialData_0[_S144].specular_0, 1.0f, _S146);
        float3 _S152 = _S145 * (1.0f - _S146);
        f0_2 = lerp(min(reflectance_0 * reflectance_0 * gSetMaterial_gMaterialData_0[_S144].specularColor_0.xyz, (float3)1.0f) * gSetMaterial_gMaterialData_0[_S144].specular_0, _S145, (float3)_S146);
        f90_1 = _S151;
        _S148 = _S147;
        diffuse_0 = _S152;
    }
    float3 specularMean_0 = 0.36392000317573547f * EnvironmentBrdf_0(f0_2, f90_1, _S148, 0.35504999756813049f) + 0.63608002662658691f * EnvironmentBrdf_0(f0_2, f90_1, _S148, 0.84495002031326294f);
    return saturate(diffuse_0 * (1.0f - specularMean_0) + specularMean_0);
}

float3 GiHitAlbedo_0(BvhHit_0 hit_5)
{
    uint _S153 = (hit_5.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S154 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S155 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S156 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 2U));
    float _S157 = hit_5.barycentrics_0.x;
    float _S158 = hit_5.barycentrics_0.y;
    float _S159 = 1.0f - _S157 - _S158;
    float3 color_4 = (_S154.color_1.xyz * _S159 + _S155.color_1.xyz * _S157 + _S156.color_1.xyz * _S158) * gSetMaterial_gMaterialData_0[_S153].color_0.xyz;
    float metallic_1 = gSetMaterial_gMaterialData_0[_S153].metallic_0;
    float roughness_4 = gSetMaterial_gMaterialData_0[_S153].roughness_0;
    float4 texCoord01_3 = _S154.texCoord01_0 * _S159 + _S155.texCoord01_0 * _S157 + _S156.texCoord01_0 * _S158;
    uint _S160 = gSetMaterial_gMaterialData_0[_S153].flags_0;
    float3 color_5;
    float metallic_2;
    float roughness_5;
    if(((gSetMaterial_gMaterialData_0[_S153].flags_0) & 33U) != 0U)
    {
        if((_S160 & 1U) != 0U)
        {
            TextureView_0 view_9 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S153].baseColorView_0);
            float4 _S161 = SampleViewLevel_0(view_9, ViewTexCoord_0(view_9, texCoord01_3), 6.0f);
            color_5 = color_4 * _S161.xyz;
        }
        else
        {
            color_5 = color_4;
        }
        if((_S160 & 32U) != 0U)
        {
            TextureView_0 view_10 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S153].metallicRoughnessView_0);
            float4 _S162 = SampleViewLevel_0(view_10, ViewTexCoord_0(view_10, texCoord01_3), 6.0f);
            float2 metallicRoughness_0 = _S162.yx;
            float roughness_6 = roughness_4 * metallicRoughness_0.y;
            metallic_2 = metallic_1 * metallicRoughness_0.x;
            roughness_5 = roughness_6;
        }
        else
        {
            metallic_2 = metallic_1;
            roughness_5 = roughness_4;
        }
    }
    else
    {
        color_5 = color_4;
        metallic_2 = metallic_1;
        roughness_5 = roughness_4;
    }
    float3 _S163 = GiDiffuseColor_0(_S153, color_5, texCoord01_3);
    return GiReflectance_0(_S153, _S163, metallic_2, roughness_5);
}

float3 GiHitShare_0(BvhHit_0 hit_6, float3 voxelAlbedo_0)
{
    float3 _S164 = GiHitAlbedo_0(hit_6);
    return min(_S164 / max(voxelAlbedo_0, (float3)0.0039215688593685627f), (float3)1.0f);
}

float3 GiHitLitAt_0(GiData_0 walk_0, float3 position_5, float3 lightAt_0, BvhHit_0 hit_7, float3 from_5, float random_1, out float3 emission_2, bool lead_0, bool lit_0, bool bounce_1)
{
    float3 _S165 = (float3)0.0f;
    emission_2 = _S165;
    uint index_4;
    float4 radiance_2;
    GiVoxel_0 voxel_8;
    uint clipIndex_1;
    bool _S166 = GiHitVoxelFrom_0(walk_0.clip_0, walk_0.clipCount_0, position_5, hit_7.normal_2, from_5, index_4, radiance_2, voxel_8, clipIndex_1);
    if(!_S166)
    {
        return float3(-1.0f, -1.0f, -1.0f);
    }
    float3 voxelEmission_0 = float3(GiUnpackHalf2_0(voxel_8.emissionRG_0), GiUnpackHalf2_0(voxel_8.emissionB_0).x);
    float3 voxelAlbedo_1 = GiUnpackRgba8_0(voxel_8.albedo_0).xyz;
    float3 _S167 = max(radiance_2.xyz - voxelEmission_0, _S165);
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
        float3 _S168 = max(GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_4]).xyz - voxelEmission_0, _S165);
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
        float _S169 = max(dot(from_5 - lightAt_0, hit_7.normal_2), 0.0f);
        float3 _S170 = GiKeptIrradiance_0(keptLight_0, hit_7.normal_2);
        if(bounce_1)
        {
            reflected_0 = max(_S167 - _S168 - emitters_0, _S165) + voxelAlbedo_1 * ahead_0;
        }
        else
        {
            reflected_0 = _S165;
        }
        float3 _S171 = GiHitIrradiance_0(walk_0, lightAt_0, hit_7.normal_2, random_1, _S169);
        reflected_0 = reflected_0 + albedo_1 * (_S171 + _S170);
    }
    else
    {
        if(!bounce_1)
        {
            reflected_0 = _S165;
        }
        else
        {
            reflected_0 = _S167;
        }
    }
    float3 _S172 = GiHitEmission_0(hit_7);
    emission_2 = _S172;
    float3 _S173 = GiHitShare_0(hit_7, voxelAlbedo_1);
    return reflected_0 * _S173 + _S172;
}

bool GiHitVoxel_1(GiClipView_0 clip_7, float3 coordinate_1, float3 normal_9, float3 from_6, out uint index_5, out float4 radiance_3, out GiVoxel_0 voxel_9, out bool last_2)
{
    bool _S174 = !Skipped_0(64U);
    uint3 _S175 = clip_7.volumeSize_1.xyz;
    index_5 = 0U;
    radiance_3 = (float4)0.0f;
    voxel_9.albedo_0 = 0U;
    voxel_9.normal_0 = 0U;
    voxel_9.emissionRG_0 = 0U;
    voxel_9.emissionB_0 = 0U;
    last_2 = false;
    bool _S176;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        _S176 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) != 0U;
    }
    else
    {
        _S176 = false;
    }
    float3 _S177 = clip_7.volumeOrigin_1.xyz + (coordinate_1 + normal_9 * 0.10000000149011612f) * clip_7.volumeOrigin_1.w;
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
        int3 _S178;
        bool beside_1 = candidateIt_1 >= 3U;
        if(!beside_1)
        {
            float  kOffsets_1[int(3)] = { 0.5f, 0.0f, 1.0f };
            _S178 = int3(floor(coordinate_1 + normal_9 * kOffsets_1[candidateIt_1]));
        }
        else
        {
            break;
        }
        if(!GiInside_0(_S178, _S175))
        {
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        uint candidate_1 = clip_7.voxelFirst_1 + GiVoxelIndex_0(uint3(_S178), _S175);
        float4 found_2 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[candidate_1]);
        float _S179 = found_2.w;
        if(_S179 <= 0.0f)
        {
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        GiVoxel_0 met_1 = gSetModelInstances_gGiVoxels_0[candidate_1];
        bool drawn_1 = ((gSetModelInstances_gGiVoxels_0[candidate_1].normal_0) & 2147483648U) != 0U;
        float3 facing_1 = GiVoxelNormal_0(gSetModelInstances_gGiVoxels_0[candidate_1].normal_0);
        bool same_1 = (dot(normal_9, facing_1)) >= 0.5f;
        bool _S180;
        if(_S174)
        {
            _S180 = _S176;
        }
        else
        {
            _S180 = false;
        }
        bool apart_1;
        if(_S180)
        {
            apart_1 = GiRadianceApart_0(_S179);
        }
        else
        {
            apart_1 = false;
        }
        bool _S181;
        if(apart_1)
        {
            bool _S182 = GiApexSees_0(clip_7, candidate_1, met_1, _S178, _S177);
            _S181 = !_S182;
        }
        else
        {
            _S181 = false;
        }
        bool behind_1;
        if(_S181)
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
        bool _S183;
        if(_S179 < 0.75f)
        {
            _S183 = true;
        }
        else
        {
            if(!drawn_1)
            {
                _S183 = !same_1;
            }
            else
            {
                _S183 = false;
            }
        }
        uint refused_3;
        if(_S183)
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
        bool _S184;
        if(beside_1)
        {
            if(drawn_1)
            {
                _S184 = same_1;
            }
            else
            {
                _S184 = false;
            }
            bool _S185;
            if(_S184)
            {
                _S185 = (abs(dot(coordinate_1 - (float3(_S178) + 0.5f), facing_1) - GiVoxelPlane_0(met_1.normal_0))) < 0.25f;
            }
            else
            {
                _S185 = false;
            }
            _S184 = !_S185;
        }
        else
        {
            _S184 = false;
        }
        if(_S184)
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

bool GiHitVoxelFrom_1(uint first_2, uint clipCount_3, float3 position_6, float3 normal_10, float3 from_7, out uint index_6, out float4 radiance_4, out GiVoxel_0 voxel_10, out uint clipIndex_2)
{
    uint _S186;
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
        uint _S187 = clipIt_2 + 1U;
        _S186 = _S187;
        if(_S187 < clipCount_3)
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
        clipIt_2 = _S187;
    }
    uint _S188 = min(_S186, clipCount_3);
    bool any_1 = false;
    for(;;)
    {
        if(clipIt_2 < _S188)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_8 = GiClipViewAt_0(clipIt_2);
        float3 _S189 = clip_8.volumeOrigin_1.xyz;
        float _S190 = clip_8.volumeOrigin_1.w;
        uint foundIndex_1;
        float4 foundRadiance_1;
        GiVoxel_0 foundVoxel_1;
        bool last_3;
        bool _S191 = GiHitVoxel_1(clip_8, (position_6 - _S189) / _S190, normal_10, (from_7 - _S189) / _S190, foundIndex_1, foundRadiance_1, foundVoxel_1, last_3);
        if(!_S191)
        {
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        if((dot(GiVoxelNormal_0(foundVoxel_1.normal_0), normal_10)) < 0.0f)
        {
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        bool _S192;
        if(any_1)
        {
            _S192 = last_3;
        }
        else
        {
            _S192 = false;
        }
        if(_S192)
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

float3 GiHitLitAt_1(GiData_0 walk_1, float3 position_7, float3 lightAt_1, BvhHit_0 hit_8, float3 from_8, float random_2, out float3 emission_3, bool lead_1, bool lit_1, bool bounce_2)
{
    float3 _S193 = (float3)0.0f;
    emission_3 = _S193;
    uint index_7;
    float4 radiance_5;
    GiVoxel_0 voxel_11;
    uint clipIndex_3;
    bool _S194 = GiHitVoxelFrom_1(walk_1.clip_0, walk_1.clipCount_0, position_7, hit_8.normal_2, from_8, index_7, radiance_5, voxel_11, clipIndex_3);
    if(!_S194)
    {
        return float3(-1.0f, -1.0f, -1.0f);
    }
    float3 voxelEmission_1 = float3(GiUnpackHalf2_0(voxel_11.emissionRG_0), GiUnpackHalf2_0(voxel_11.emissionB_0).x);
    float3 voxelAlbedo_2 = GiUnpackRgba8_0(voxel_11.albedo_0).xyz;
    float3 _S195 = max(radiance_5.xyz - voxelEmission_1, _S193);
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
        float3 _S196 = max(GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_7]).xyz - voxelEmission_1, _S193);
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
        float _S197 = max(dot(from_8 - lightAt_1, hit_8.normal_2), 0.0f);
        float3 _S198 = GiKeptIrradiance_0(keptLight_1, hit_8.normal_2);
        if(bounce_2)
        {
            reflected_1 = max(_S195 - _S196 - emitters_1, _S193) + voxelAlbedo_2 * ahead_1;
        }
        else
        {
            reflected_1 = _S193;
        }
        float3 _S199 = GiHitIrradiance_0(walk_1, lightAt_1, hit_8.normal_2, random_2, _S197);
        reflected_1 = reflected_1 + albedo_2 * (_S199 + _S198);
    }
    else
    {
        if(!bounce_2)
        {
            reflected_1 = _S193;
        }
        else
        {
            reflected_1 = _S195;
        }
    }
    float3 _S200 = GiHitEmission_0(hit_8);
    emission_3 = _S200;
    float3 _S201 = GiHitShare_0(hit_8, voxelAlbedo_2);
    return reflected_1 * _S201 + _S200;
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
    bool _S202;
    if(((gi_9.nearGather_0) & 4U) != 0U)
    {
        _S202 = (gi_9.nearReach_0) > 0.0f;
    }
    else
    {
        _S202 = false;
    }
    return _S202;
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
    float3 _S203 = (float3)0.0f;
    surface_1.position_9 = _S203;
    surface_1.normal_12 = _S203;
    surface_1.fromBehind_0 = false;
    surface_1.metersPerPixel_1 = 0.0f;
    int3 _S204 = int3(pixel_2, int(0));
    float depth_1 = gSetGlobalTextures_gTextures_0[4U].Load(_S204).x;
    if(depth_1 <= 0.0f)
    {
        return false;
    }
    float4 normal_13 = gSetGlobalTextures_gTextures_0[18U].Load(_S204);
    float2 _S205 = float2(pixel_2);
    float3 _S206 = ShadowPosition_0(view_14, _S205, depth_1);
    surface_1.position_9 = _S206;
    surface_1.normal_12 = normalize(normal_13.xyz * 2.0f - 1.0f);
    surface_1.fromBehind_0 = (normal_13.w) > 0.5f;
    surface_1.metersPerPixel_1 = max(distance(_S206, ShadowPosition_0(view_14, _S205 + float2(1.0f, 0.0f), depth_1)), 9.99999997475242708e-07f);
    return true;
}

float3 GiScreenLast_0(GiScreen_0 screen_0, int2 pixel_3)
{
    float2 _S207 = screen_0.view_12.viewport_0.xy;
    return gSetGlobalTextures_gTextures_0[1U].Load(int3(int2(clamp(float2(pixel_3) + gSetGlobalTextures_gTextures_0[52U].Load(int3(pixel_3, int(0))).xy, _S207, _S207 + screen_0.view_12.viewport_0.zw - 1.0f)), int(0))).xyz;
}

bool GiScreenAt_0(GiScreen_0 screen_1, float3 point_3, float3 facing_2, out float3 light_4)
{
    light_4 = (float3)0.0f;
    if(!screen_1.valid_0)
    {
        return false;
    }
    float4 clip_9 = mul(screen_1.view_12.viewProjection_1, float4(point_3, 1.0f));
    float _S208 = clip_9.w;
    if(_S208 <= 0.0f)
    {
        return false;
    }
    float2 ndc_0 = clip_9.xy / _S208;
    if(any((abs(ndc_0)) >= 1.0f))
    {
        return false;
    }
    int2 _S209 = int2(screen_1.view_12.viewport_0.xy + (ndc_0 * 0.5f + 0.5f) * screen_1.view_12.viewport_0.zw);
    ShadowSurface_0 there_0;
    bool _S210 = ShadowSurfaceAt_0(_S209, screen_1.view_12, there_0);
    if(!_S210)
    {
        return false;
    }
    bool _S211;
    if((abs(dot(there_0.position_9 - point_3, facing_2))) > (3.0f * there_0.metersPerPixel_1))
    {
        _S211 = true;
    }
    else
    {
        _S211 = (dot(there_0.normal_12, facing_2)) < 0.5f;
    }
    if(_S211)
    {
        return false;
    }
    light_4 = GiScreenLast_0(screen_1, _S209);
    return true;
}

bool GiScreenAround_0(GiScreen_0 screen_2, float reach_0, out float3 light_5)
{
    light_5 = (float3)0.0f;
    if(!screen_2.valid_0)
    {
        return false;
    }
    float _S212 = clamp(1.7000000476837158f * reach_0 / screen_2.metersPerPixel_0, 1.0f, 256.0f);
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
        float _S213 = float(tapIt_0);
        float angle_0 = (_S213 + frac(float(screen_2.turn_0) * 0.6180340051651001f)) * 1.5707963705062866f;
        int2 pixel_4 = screen_2.pixel_0 + int2(round(float2(cos(angle_0), sin(angle_0)) * (_S212 * sqrt((_S213 + 0.5f) / 4.0f))));
        float2 _S214 = float2(pixel_4);
        float2 _S215 = screen_2.view_12.viewport_0.xy;
        bool _S216;
        if(any(_S214 < _S215))
        {
            _S216 = true;
        }
        else
        {
            _S216 = any(_S214 >= (_S215 + screen_2.view_12.viewport_0.zw));
        }
        if(_S216)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        ShadowSurface_0 there_1;
        bool _S217 = ShadowSurfaceAt_0(pixel_4, screen_2.view_12, there_1);
        if(!_S217)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        bool _S218;
        if((abs(dot(there_1.position_9 - screen_2.position_8, screen_2.normal_11))) > (max(0.10000000149011612f * reach_0, 3.0f * screen_2.metersPerPixel_0)))
        {
            _S218 = true;
        }
        else
        {
            _S218 = (dot(there_1.normal_12, screen_2.normal_11)) < 0.80000001192092896f;
        }
        if(_S218)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        light_5 = light_5 + GiScreenLast_0(screen_2, pixel_4);
        count_2 = count_2 + 1U;
        tapIt_0 = tapIt_0 + 1U;
    }
    if(count_2 == 0U)
    {
        return false;
    }
    light_5 = light_5 / float(count_2);
    return true;
}

bool GiScreenHit_0(GiScreen_0 screen_3, BvhHit_0 hit_9, float3 point_4, float3 albedo_3, float3 emission_4, out float3 radiance_7, out bool shown_0)
{
    float3 _S219 = (float3)0.0f;
    radiance_7 = _S219;
    shown_0 = false;
    float3 light_6;
    bool _S220 = GiScreenAt_0(screen_3, point_4, hit_9.normal_2, light_6);
    if(_S220)
    {
        radiance_7 = max(light_6 - emission_4, _S219);
        shown_0 = true;
        return true;
    }
    float faces_1 = saturate(- dot(hit_9.normal_2, screen_3.normal_11));
    float3 leaving_0;
    bool left_1;
    if(faces_1 > 0.0f)
    {
        bool _S221 = GiScreenAround_0(screen_3, hit_9.t_0, leaving_0);
        left_1 = _S221;
    }
    else
    {
        left_1 = false;
    }
    bool _S222;
    if(!left_1)
    {
        _S222 = (screen_3.around_0.x) < 0.0f;
    }
    else
    {
        _S222 = false;
    }
    if(_S222)
    {
        return false;
    }
    float3 _S223 = max(screen_3.around_0, _S219);
    float3 _S224;
    if(left_1)
    {
        _S224 = lerp(_S223, leaving_0, (float3)faces_1);
    }
    else
    {
        _S224 = _S223;
    }
    radiance_7 = albedo_3 * _S224;
    return true;
}

float3 OceanEnvironmentAt_0(uint _S225, int _S226, float _S227, float3 _S228)
{
    float scale_0 = gSetModelInstances_gOceanData_0[_S225][_S226].waterPure_0.w;
    float share_3 = saturate(max(_S227, 0.0f) / scale_0);
    uint _S229 = min(uint(23.0f * pow(share_3, 0.3333333432674408f)), 22U);
    float _S230 = float(_S229);
    float nearDepth_0 = scale_0 * pow(_S230 / 23.0f, 3.0f);
    float _S231 = float(_S229 + 1U);
    float u_0 = frac(atan2(_S228.z, _S228.x) / 6.2831854820251465f);
    float v_3 = clamp(acos(clamp(_S228.y, -1.0f, 1.0f)) / 3.1415927410125732f * 64.0f, 0.5f, 63.5f);
    float3 _S232 = (float3)9.99999968265522539e-21f;
    return exp(lerp(log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_0, (_S230 * 64.0f + v_3) / 1536.0f), 0.0f).xyz, _S232)), log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_0, (_S231 * 64.0f + v_3) / 1536.0f), 0.0f).xyz, _S232)), (float3)saturate((share_3 * scale_0 - nearDepth_0) / (scale_0 * pow(_S231 / 23.0f, 3.0f) - nearDepth_0))));
}

float FogLayerDepthToGround_0(float extinction_2, float height_2, float altitude_2, float fall_0)
{
    float _S233 = max(altitude_2, 9.99999997475242708e-07f);
    return extinction_2 * height_2 * (1.0f - exp(- _S233 / height_2)) / _S233 * (_S233 / max(fall_0, _S233 / sqrt(12720.0f * _S233)));
}

float FogDepthToGround_0(FogMedium_0 medium_3, float altitude_3, float fall_1)
{
    return FogLayerDepthToGround_0(medium_3.fog_1.x, medium_3.fog_1.y, altitude_3, fall_1) + FogLayerDepthToGround_0(medium_3.fog_1.z, medium_3.fog_1.w, altitude_3 - medium_3.fogBankPlace_1.w, fall_1);
}

float FogDepthToGround_1(uint _S234, int _S235, float _S236, float _S237)
{
    return FogDepthToGround_0(FogMediumOf_0(_S234, _S235), _S236, _S237);
}

float FogDepthAlongDirection_0(uint _S238, int _S239, float3 _S240, float _S241, out float _S242, out bool _S243)
{
    float _S244 = _S240.y;
    float fall_2 = - _S244;
    float _S245 = 6360.0f + _S241;
    float dip_0 = sqrt(_S241 * (12720.0f + _S241)) / _S245;
    _S242 = _S241;
    bool _S246 = fall_2 <= dip_0;
    _S243 = _S246;
    if(fall_2 <= 0.0f)
    {
        return FogDepthToSky_1(_S238, _S239, _S241, _S244);
    }
    if(_S246)
    {
        float _S247 = max(_S241 - _S245 * fall_2 * fall_2 / (1.0f + sqrt(1.0f - fall_2 * fall_2)), 0.0f);
        _S242 = _S247;
        return 2.0f * FogDepthToSky_1(_S238, _S239, _S247, 0.0f) - FogDepthToSky_1(_S238, _S239, _S241, fall_2);
    }
    return FogDepthToGround_1(_S238, _S239, _S241, fall_2);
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
    float _S248 = min(altitude0_0, altitude1_0);
    float _S249 = max(altitude0_0, altitude1_0);
    float _S250 = _S249 - _S248;
    float _S251;
    if(_S250 > (9.9999997473787516e-05f * scaleHeight_0))
    {
        _S251 = (exp(- _S248 / scaleHeight_0) - exp(- _S249 / scaleHeight_0)) * scaleHeight_0 / _S250;
    }
    else
    {
        _S251 = exp(-0.5f * (_S248 + _S249) / scaleHeight_0);
    }
    return _S251;
}

float SkyOzoneDensity_0(float altitude_4)
{
    return max(0.0f, 1.0f - abs(altitude_4 - 25.0f) / 15.0f);
}

SkyMedium_0 SkyMediumOf_0(float rayleighDensity_0, float mieDensity_0, float ozoneDensity_0)
{
    SkyMedium_0 medium_4;
    float3 _S252 = float3(0.0058019999414682388f, 0.013558000326156616f, 0.033100001513957977f) * rayleighDensity_0;
    medium_4.rayleigh_0 = _S252;
    float _S253 = 0.0039960001595318317f * mieDensity_0;
    medium_4.mie_0 = _S253;
    medium_4.scattering_0 = _S252 + _S253;
    medium_4.extinction_3 = _S252 + 0.0044399998150765896f * mieDensity_0 + float3(0.00065000000176951289f, 0.0018810000037774444f, 8.4999999671708792e-05f) * ozoneDensity_0;
    return medium_4;
}

SkyMedium_0 SkyMediumAlong_0(float altitude0_1, float altitude1_1, float aerosols_0)
{
    return SkyMediumOf_0(SkyExponentialMean_0(altitude0_1, altitude1_1, 8.0f), SkyExponentialMean_0(altitude0_1, altitude1_1, 1.2000000476837158f) * aerosols_0, SkyOzoneDensity_0(0.5f * (altitude0_1 + altitude1_1)));
}

float FogLayerExtinction_0(float extinction_4, float height_3, float altitude_5)
{
    return extinction_4 * exp(- max(altitude_5, 0.0f) / height_3);
}

float FogExtinction_0(FogMedium_0 medium_5, float altitude_6)
{
    return FogLayerExtinction_0(medium_5.fog_1.x, medium_5.fog_1.y, altitude_6) + FogLayerExtinction_0(medium_5.fog_1.z, medium_5.fog_1.w, altitude_6 - medium_5.fogBankPlace_1.w);
}

float FogExtinction_1(uint _S254, int _S255, float _S256)
{
    return FogExtinction_0(FogMediumOf_0(_S254, _S255), _S256);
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
    float _S257 = clamp(least_0, 9.99999997475242708e-07f, 1.0f);
    float _S258 = - depth_2;
    float total_2 = min(sine_0, _S257) * exp(_S258 / _S257);
    float total_3;
    if(sine_0 > _S257)
    {
        total_3 = total_2 + (sine_0 * exp(_S258 / sine_0) - _S257 * exp(_S258 / _S257) - depth_2 * (FogExponentialIntegral_0(depth_2 / sine_0) - FogExponentialIntegral_0(depth_2 / _S257)));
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
    float _S259 = r_0 * r_0;
    float rho_0 = sqrt(max(_S259 - 4.04496e+07f, 0.0f));
    float least_1 = 6460.0f - r_0;
    return float2(SkySubUv_0(saturate((max(- r_0 * mu_0 + sqrt(max(_S259 * (mu_0 * mu_0 - 1.0f) + 4.17316e+07f, 0.0f)), 0.0f) - least_1) / max(rho_0 + h_0 - least_1, 9.99999997475242708e-07f)), 256.0f), SkySubUv_0(saturate(rho_0 / h_0), 64.0f));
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
    float _S260 = - b_1;
    float _S261 = _S260 - root_0;
    if(_S261 >= 0.0f)
    {
        return _S261;
    }
    float _S262 = _S260 + root_0;
    float _S263;
    if(_S262 >= 0.0f)
    {
        _S263 = _S262;
    }
    else
    {
        _S263 = -1.0f;
    }
    return _S263;
}

float SkySunVisible_0(float3 position_11, float3 sunDirection_0)
{
    float _S264;
    if((SkySphere_0(position_11, sunDirection_0, 6360.0f)) >= 0.0f)
    {
        _S264 = 0.0f;
    }
    else
    {
        _S264 = 1.0f;
    }
    return _S264;
}

float SkyCornetteShanksPhase_0(float cosine_0, float g_0)
{
    float _S265 = g_0 * g_0;
    return 0.11936620622873306f * (1.0f - _S265) / (2.0f + _S265) * (1.0f + cosine_0 * cosine_0) / pow(max(1.0f + _S265 - 2.0f * g_0 * cosine_0, 9.99999997475242708e-07f), 1.5f);
}

float3 FogSunToward_0(uint _S266, int _S267, float3 _S268, float _S269, float _S270)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S271 = gSetModelInstances_gAerialPerspectiveData_0[_S266];
    float4 _S272 = _S271[_S267].sun_0;
    float3 sun_1 = _S271[_S267].sun_0.xyz;
    float r_2 = 6360.0f + _S269;
    float3 _S273;
    if((_S271[_S267].skyLighting_0) != 0U)
    {
        _S273 = SkyTransmittance_0(gSetGlobalTextures_gTextures_0[84U], gSetGlobalSamplers_gSamplers_0[3U], r_2, sun_1.y) * SkySunVisible_0(float3(0.0f, r_2, 0.0f), sun_1);
    }
    else
    {
        _S273 = _S271[_S267].airColor_0.xyz;
    }
    return _S273 * exp(- FogDepthToSky_1(_S266, _S267, _S269, sun_1.y)) * (SkyCornetteShanksPhase_0(dot(_S268, sun_1), _S271[_S267].fogScattering_0.w) * _S272.w * _S270);
}

float3 EnvironmentMean_0(int _S274)
{
    float3 coefficient_0 = gSetModelInstances_gEnvironment_0[_S274].irradiance_0[int(0)].xyz;
    bool _S275;
    if(!Skipped_0(2048U))
    {
        _S275 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S275 = false;
    }
    float3 coefficient_1;
    if(_S275)
    {
        coefficient_1 = coefficient_0 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;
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
    float _S276 = d_0.x;
    float _S277 = d_0.z;
    return float3(c_0 * _S276 + s_0 * _S277, d_0.y, - s_0 * _S276 + c_0 * _S277);
}

float2 EnvironmentCoordinates_0(float3 d_1)
{
    return float2(0.5f + atan2(d_1.z, d_1.x) / 6.2831854820251465f, acos(clamp(d_1.y, -1.0f, 1.0f)) / 3.1415927410125732f);
}

bool SkySeaOn_0(int _S278)
{
    return any((gSetModelInstances_gEnvironment_0[_S278].skySea_0.xyz) > 0.0f);
}

static uint gShadingViewId_0;

float SkySunViewCos_0(float3 direction_10, float3 sunDirection_1)
{
    float2 across_0 = direction_10.xz;
    float2 sunAcross_0 = sunDirection_1.xz;
    float lengths_0 = length(across_0) * length(sunAcross_0);
    float _S279;
    if(lengths_0 > 9.99999997475242708e-07f)
    {
        _S279 = dot(across_0, sunAcross_0) / lengths_0;
    }
    else
    {
        _S279 = 1.0f;
    }
    return _S279;
}

float2 SkyViewUvFrom_0(float viewZenithCos_0, float sunViewCos_0, float r_3)
{
    float beta_0 = acos(sqrt(max(r_3 * r_3 - 4.04496e+07f, 0.0f)) / r_3);
    float zenithHorizon_0 = 3.1415927410125732f - beta_0;
    float zenithAngle_0 = acos(clamp(viewZenithCos_0, -1.0f, 1.0f));
    float v_4;
    if(zenithAngle_0 < zenithHorizon_0)
    {
        v_4 = (1.0f - sqrt(max(1.0f - zenithAngle_0 / zenithHorizon_0, 0.0f))) * 0.5f;
    }
    else
    {
        v_4 = sqrt(saturate((zenithAngle_0 - zenithHorizon_0) / beta_0)) * 0.5f + 0.5f;
    }
    return float2(SkySubUv_0(sqrt(saturate(- sunViewCos_0 * 0.5f + 0.5f)), 256.0f), SkySubUv_0(v_4, 128.0f));
}

float3 SkyViewRadianceFrom_0(Texture2D<float4 > views_0, SamplerState linear_1, float3 direction_11, float3 sunDirection_2, float r_4, uint slab_0, uint slabCount_0)
{
    float2 _S280 = SkyViewUvFrom_0(direction_11.y, SkySunViewCos_0(direction_11, sunDirection_2), r_4);
    float2 uv_1 = _S280;
    uv_1[int(1)] = (float(slab_0) + _S280.y) / float(slabCount_0);
    return views_0.SampleLevel(linear_1, uv_1, 0.0f).xyz;
}

float2 SkyViewUv_0(float viewZenithCos_1, float sunViewCos_1)
{
    return SkyViewUvFrom_0(viewZenithCos_1, sunViewCos_1, 6360.00048828125f);
}

float4 SkyViewSunLit_0(Texture2D<float4 > view_15, SamplerState linear_2, float3 direction_12, float3 sunDirection_3)
{
    return view_15.SampleLevel(linear_2, SkyViewUv_0(direction_12.y, SkySunViewCos_0(direction_12, sunDirection_3)), 0.0f);
}

float3 SkyViewRadiance_0(Texture2D<float4 > view_16, SamplerState linear_3, float3 direction_13, float3 sunDirection_4)
{
    return SkyViewSunLit_0(view_16, linear_3, direction_13, sunDirection_4).xyz;
}

float3 SkyGlowSeen_0(int _S281, float3 _S282)
{
    uint frameIndex_2 = gPushConstants_0.frameIndex_0;
    bool _S283;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {
        _S283 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S283 = false;
    }
    float3 color_6;
    if(_S283)
    {
        color_6 = SkyViewRadianceFrom_0(gSetGlobalTextures_gTextures_0[86U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S281].samplerId_1], _S282, gSetModelInstances_gEnvironment_0[_S281].skySun_0.xyz, 6360.0f + AerialPerspectiveAltitude_0(frameIndex_2, int(0), gSetView_gViewData_0[frameIndex_2][gShadingViewId_0].eyePosition_0.y), gShadingViewId_0, 4U);
    }
    else
    {
        color_6 = SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[51U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S281].samplerId_1], _S282, gSetModelInstances_gEnvironment_0[_S281].skySun_0.xyz);
    }
    float3 color_7 = color_6 + gSetModelInstances_gEnvironment_0[_S281].skyNight_0.z;
    if((gSetModelInstances_gEnvironment_0[_S281].skyMoonRadiance_0.w) > 0.0f)
    {
        color_6 = color_7 + SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[88U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S281].samplerId_1], _S282, gSetModelInstances_gEnvironment_0[_S281].skyMoon_0.xyz);
    }
    else
    {
        color_6 = color_7;
    }
    return color_6;
}

float3 SkySunIrradiance_0(int _S284)
{
    return gSetModelInstances_gEnvironment_0[_S284].skySunRadiance_0.xyz * (6.2831854820251465f * (1.0f - gSetModelInstances_gEnvironment_0[_S284].skySun_0.w));
}

float SkySeaReflectance_0(float cosView_0, float slopeVariance_1)
{
    float sigma_0 = sqrt(max(slopeVariance_1, 0.0f));
    return 0.019999999552965164f + 0.98000001907348633f * pow(1.0f - saturate(cosView_0), 5.0f * exp(-2.690000057220459f * sigma_0)) / (1.0f + 22.700000762939453f * sigma_0 * sqrt(sigma_0));
}

float3 SkySeaWaterLight_0(float4 sea_0, float cosView_1, float3 sunIrradiance_0, float sunHeight_0)
{
    return (1.0f - SkySeaReflectance_0(cosView_1, sea_0.w)) * sea_0.xyz / 3.1415927410125732f * sunIrradiance_0 * saturate(sunHeight_0);
}

float3 SkySeaRadiance_0(float4 sea_1, float3 mirrored_0, float cosView_2, float3 sunIrradiance_1, float sunHeight_1)
{
    return SkySeaReflectance_0(cosView_2, sea_1.w) * mirrored_0 + SkySeaWaterLight_0(sea_1, cosView_2, sunIrradiance_1, sunHeight_1);
}

float3 SkyGlow_0(int _S285, float3 _S286)
{
    float cosView_3;
    if(SkySeaOn_0(_S285))
    {
        cosView_3 = - _S286.y;
    }
    else
    {
        cosView_3 = 0.0f;
    }
    uint frameIndex_3 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S287 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S288;
    if(cosView_3 > 0.0f)
    {
        _S288 = (_S287[int(0)].skyEyeView_0) != 0U;
    }
    else
    {
        _S288 = false;
    }
    if(_S288)
    {
        _S288 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S288 = false;
    }
    if(_S288)
    {
        float _S289 = AerialPerspectiveAltitude_0(frameIndex_3, int(0), gSetView_gViewData_0[frameIndex_3][gShadingViewId_0].eyePosition_0.y);
        float r_5 = 6360.0f + _S289;
        float _S290 = _S286.y;
        float under_1 = r_5 * _S290 * r_5 * _S290 - _S289 * (12720.0f + _S289);
        if(under_1 > 0.0f)
        {
            cosView_3 = min(sqrt(under_1) / 6360.0f, 1.0f);
        }
        else
        {
            cosView_3 = 0.0f;
        }
    }
    bool sea_2 = cosView_3 > 0.0f;
    float3 seen_0;
    if(sea_2)
    {
        float2 _S291 = _S286.xz;
        float across_1 = length(_S291);
        float2 level_5;
        if(across_1 > 9.99999997475242708e-07f)
        {
            level_5 = _S291 / across_1;
        }
        else
        {
            level_5 = float2(1.0f, 0.0f);
        }
        float _S292 = sqrt(1.0f - cosView_3 * cosView_3);
        seen_0 = float3(level_5.x * _S292, cosView_3, level_5.y * _S292);
    }
    else
    {
        seen_0 = _S286;
    }
    float3 _S293 = SkyGlowSeen_0(_S285, seen_0);
    float3 glow_0;
    if(sea_2)
    {
        glow_0 = SkySeaRadiance_0(gSetModelInstances_gEnvironment_0[_S285].skySea_0, _S293, cosView_3, SkySunIrradiance_0(_S285), gSetModelInstances_gEnvironment_0[_S285].skySun_0.y);
    }
    else
    {
        glow_0 = _S293;
    }
    return glow_0;
}

float3 SkySunDisk_0(int _S294, float3 _S295)
{
    float radius_1 = acos(gSetModelInstances_gEnvironment_0[_S294].skySun_0.w);
    return gSetModelInstances_gEnvironment_0[_S294].skySunRadiance_0.xyz * (1.0f - smoothstep(radius_1 * 0.89999997615814209f, radius_1 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S295 - gSetModelInstances_gEnvironment_0[_S294].skySun_0.xyz), 1.0f))));
}

float3 SkyMoonDisk_0(int _S296, float3 _S297)
{
    float3 moon_0 = gSetModelInstances_gEnvironment_0[_S296].skyMoon_0.xyz;
    float radius_2 = acos(clamp(gSetModelInstances_gEnvironment_0[_S296].skyMoon_0.w, -1.0f, 1.0f));
    bool _S298;
    if(radius_2 <= 0.0f)
    {
        _S298 = true;
    }
    else
    {
        _S298 = (gSetModelInstances_gEnvironment_0[_S296].skyMoonRadiance_0.w) <= 0.0f;
    }
    if(_S298)
    {
        return (float3)0.0f;
    }
    float disk_0 = 1.0f - smoothstep(radius_2 * 0.89999997615814209f, radius_2 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S297 - moon_0), 1.0f)));
    if(disk_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 across_2 = (_S297 - moon_0 * dot(_S297, moon_0)) / max(sin(radius_2), 9.99999997475242708e-07f);
    return gSetModelInstances_gEnvironment_0[_S296].skyMoonRadiance_0.xyz * saturate(dot(normalize(across_2 - moon_0 * sqrt(saturate(1.0f - dot(across_2, across_2)))), gSetModelInstances_gEnvironment_0[_S296].skySun_0.xyz)) * disk_0;
}

float2 GiOctahedral_0(float3 n_1)
{
    float3 _S299 = n_1 / (abs(n_1.x) + abs(n_1.y) + abs(n_1.z));
    float2 _S300 = _S299.xy;
    float2 o_1;
    if((_S299.z) < 0.0f)
    {
        o_1 = (1.0f - abs(_S299.yx)) * select(_S300 >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    else
    {
        o_1 = _S300;
    }
    return o_1;
}

float3 ViewRay_0(uint _S301, uint _S302, float2 _S303)
{
    float4 nearPoint_0 = mul(gSetView_gViewData_0[_S301][_S302].inverseViewProjection_1, float4(_S303, 1.0f, 1.0f));
    float4 farPoint_0 = mul(gSetView_gViewData_0[_S301][_S302].inverseViewProjection_1, float4(_S303, 0.0f, 1.0f));
    return normalize(farPoint_0.xyz * nearPoint_0.w - nearPoint_0.xyz * farPoint_0.w);
}

uint SkyStarHash_0(uint2 cell_0)
{
    uint hash_0 = (cell_0.x * 2376512323U) ^ (cell_0.y * 3625334849U);
    uint hash_1 = (hash_0 ^ (hash_0 >> int(13))) * 2146121005U;
    return hash_1 ^ (hash_1 >> int(15));
}

float3 SkyStars_0(int _S304, float3 _S305)
{
    bool _S306;
    if((gSetModelInstances_gEnvironment_0[_S304].skySun_0.y) > 0.0f)
    {
        _S306 = true;
    }
    else
    {
        _S306 = (gSetModelInstances_gEnvironment_0[_S304].skySunRadiance_0.w) <= 0.0f;
    }
    if(_S306)
    {
        return (float3)0.0f;
    }
    float latitude_0 = gSetModelInstances_gEnvironment_0[_S304].skyNight_0.y;
    float _S307 = _S305.y;
    float _S308 = - _S305.z;
    float _S309 = sin(latitude_0);
    float _S310 = cos(latitude_0);
    float sinDeclination_0 = _S307 * _S309 + _S308 * _S310;
    float ascension_0 = gSetModelInstances_gEnvironment_0[_S304].skyNight_0.x - atan2(- _S305.x, _S307 * _S310 - _S308 * _S309);
    float cosDeclination_0 = sqrt(saturate(1.0f - sinDeclination_0 * sinDeclination_0));
    float3 equatorial_0 = float3(cosDeclination_0 * cos(ascension_0), cosDeclination_0 * sin(ascension_0), sinDeclination_0);
    int2 _S311 = int2(floor((GiOctahedral_0(equatorial_0) * 0.5f + 0.5f) * 1024.0f));
    uint _S312 = min(gShadingViewId_0, 3U);
    float _S313 = 0.69999998807907104f * max(length(ViewRay_0(gPushConstants_0.frameIndex_0, _S312, float2(0.0f, 2.0f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S312].viewport_0.w, 1.0f))) - ViewRay_0(gPushConstants_0.frameIndex_0, _S312, float2(0.0f, 0.0f))), 9.9999997473787516e-06f);
    float3 _S314 = (float3)0.0f;
    int y_0 = int(-1);
    float3 light_7 = _S314;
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
        float3 light_8 = light_7;
        for(;;)
        {
            if(x_1 <= int(1))
            {
            }
            else
            {
                break;
            }
            int2 other_2 = _S311 + int2(x_1, y_0);
            int _S315 = other_2.x;
            int2 other_3;
            if(_S315 < int(0))
            {
                other_3 = int2(int(0), int(1023) - other_2.y);
            }
            else
            {
                if(_S315 >= int(1024))
                {
                    other_3 = int2(int(1023), int(1023) - other_2.y);
                }
                else
                {
                    other_3 = other_2;
                }
            }
            int _S316 = other_3.y;
            int2 other_4;
            if(_S316 < int(0))
            {
                other_4 = int2(int(1023) - other_3.x, int(0));
            }
            else
            {
                if(_S316 >= int(1024))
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
            light_8 = light_8 + 5.07812472627655609e-11f * pow(10.0f, -0.40000000596046448f * max(6.5f + 2.0f * log10((float(SkyStarHash_0(uint2(hash_2, 2654435769U))) + 0.5f) / 4.294967296e+09f), -1.5f)) / (6.2831854820251465f * _S313 * _S313) * exp(-0.5f * angle_2 * angle_2 / (_S313 * _S313));
            x_1 = x_1 + int(1);
        }
        y_0 = y_0 + int(1);
        light_7 = light_8;
    }
    return light_7;
}

float3 SkyRadiance_0(int _S317, float3 _S318)
{
    float3 color_8 = SkyGlow_0(_S317, _S318) + SkySunDisk_0(_S317, _S318);
    float3 color_9;
    if((gSetModelInstances_gEnvironment_0[_S317].skyMoonRadiance_0.w) > 0.0f)
    {
        color_9 = color_8 + SkyMoonDisk_0(_S317, _S318);
    }
    else
    {
        color_9 = color_8;
    }
    return color_9 + SkyStars_0(_S317, _S318);
}

float4 EnvironmentRadianceClearSunLit_0(int _S319, float3 _S320, float _S321)
{
    float lod_0 = _S321 * (gSetModelInstances_gEnvironment_0[_S319].levelCount_0 - 1.0f);
    float3 d_2 = EnvironmentDirection_0(_S320);
    float4 sampled_0 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S319].textureId_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S319].samplerId_1], EnvironmentCoordinates_0(d_2), lod_0);
    bool _S322;
    if((gSetModelInstances_gEnvironment_0[_S319].skySunRadiance_0.w) > 0.0f)
    {
        _S322 = lod_0 < 1.0f;
    }
    else
    {
        _S322 = false;
    }
    if(_S322)
    {
        sampled_0.xyz = lerp(SkyRadiance_0(_S319, d_2), sampled_0.xyz, (float3)lod_0);
    }
    return sampled_0 * gPushConstants_0.environmentIntensity_0;
}

float2 CloudEnvironmentUv_0(float3 d_3)
{
    float3 _S323 = d_3;
    _S323[int(1)] = max(d_3.y, 0.0f);
    float2 p_0 = _S323.xz / max(abs(_S323.x) + _S323.y + abs(_S323.z), 9.99999997475242708e-07f);
    float _S324 = p_0.x;
    float _S325 = p_0.y;
    return float2(_S324 + _S325, _S324 - _S325) * 0.5f + 0.5f;
}

float4 CloudEnvironmentAt_0(float3 direction_14, float roughness_7)
{
    uint width_0;
    uint height_4;
    uint levelCount_1;
    gSetGlobalTextures_gTextures_0[124U].GetDimensions(0U, width_0, height_4, levelCount_1);
    float level_6 = clamp(log2(max(2.5999999046325684f * roughness_7 * roughness_7 / 0.0048828125f, 1.0f)), 0.0f, float(levelCount_1 - 1U));
    if(SkySeaOn_0(int(0)))
    {
        float reach_1 = sin(min(1.2999999523162842f * roughness_7 * roughness_7, 1.5707963705062866f));
        float under_2;
        if(reach_1 > 9.99999997475242708e-07f)
        {
            under_2 = saturate(0.5f - 0.5f * direction_14.y / reach_1);
        }
        else
        {
            if((direction_14.y) < 0.0f)
            {
                under_2 = 1.0f;
            }
            else
            {
                under_2 = 0.0f;
            }
        }
        float4 seen_1 = (float4)0.0f;
        float4 seen_2;
        if(under_2 < 1.0f)
        {
            seen_2 = (1.0f - under_2) * gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_14), level_6);
        }
        else
        {
            seen_2 = seen_1;
        }
        if(under_2 > 0.0f)
        {
            float _S326 = max(- direction_14.y, 0.0f);
            float4 mirrored_1 = gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(float3(direction_14.x, _S326, direction_14.z)), level_6);
            seen_2 = seen_2 + under_2 * float4(mirrored_1.xyz * SkySeaReflectance_0(_S326, gSetModelInstances_gEnvironment_0[int(0)].skySea_0.w), mirrored_1.w);
        }
        return seen_2;
    }
    return lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_14), level_6), (float4)saturate(1.0f + direction_14.y / max(roughness_7, 0.05000000074505806f)));
}

float4 EnvironmentRadianceSunLit_0(int _S327, float3 _S328, float _S329, float _S330)
{
    float4 _S331 = EnvironmentRadianceClearSunLit_0(_S327, _S328, _S329);
    if(Skipped_0(2048U))
    {
        return _S331;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S331;
    }
    float4 clouds_1 = CloudEnvironmentAt_0(_S328, _S330);
    float _S332 = clouds_1.w;
    return float4(_S331.xyz * _S332 + clouds_1.xyz, _S331.w * _S332);
}

float FogSunLitShare_0(float3 radiance_8, float sunLit_0)
{
    return saturate(sunLit_0 / max(Luminance_0(radiance_8), 9.999999960041972e-13f));
}

float EnvironmentMeanSunLit_0(int _S333)
{
    return max(gSetModelInstances_gEnvironment_0[_S333].irradiance_0[int(0)].w * 0.28209498524665833f, 0.0f) * gPushConstants_0.environmentIntensity_0;
}

float3 FogAround_0(int _S334, float3 _S335, float _S336, out float3 _S337)
{
    float3 _S338 = EnvironmentMean_0(_S334);
    float4 _S339 = EnvironmentRadianceSunLit_0(_S334, _S335, 0.20000000298023224f, 0.60000002384185791f);
    float3 _S340 = _S339.xyz;
    float3 _S341 = _S336 * _S340;
    float3 _S342 = (1.0f - _S336) * _S338;
    _S337 = _S341 * FogSunLitShare_0(_S340, _S339.w) + _S342 * FogSunLitShare_0(_S338, EnvironmentMeanSunLit_0(_S334));
    return _S341 + _S342;
}

float3 FogAroundShaded_0(int _S343, float3 _S344, float _S345, float _S346)
{
    float3 ground_0;
    float3 _S347 = FogAround_0(_S343, _S344, _S345, ground_0);
    return _S347 - (1.0f - _S346) * ground_0;
}

float3 FogSourceToward_0(uint _S348, int _S349, float3 _S350, float _S351, float _S352)
{
    return FogSunToward_0(_S348, _S349, _S350, _S351, _S352) + FogAroundShaded_0(int(0), _S350, gSetModelInstances_gAerialPerspectiveData_0[_S348][_S349].fogForwardShare_0, _S352);
}

void FogToSky_0(uint _S353, int _S354, float3 _S355, float _S356, float _S357, float _S358, out float3 _S359, out float3 _S360)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S361 = gSetModelInstances_gAerialPerspectiveData_0[_S353];
    float3 _S362 = (float3)0.0f;
    _S359 = _S362;
    _S360 = (float3)1.0f;
    bool _S363;
    if((_S361[_S354].enabled_2) == 0U)
    {
        _S363 = true;
    }
    else
    {
        _S363 = (_S361[_S354].fog_0.x) <= 0.0f;
    }
    if(_S363)
    {
        return;
    }
    float _S364 = AerialPerspectiveAltitude_0(_S353, _S354, _S356);
    float _S365 = min(2.0f * _S357 * _S357, 1.0f);
    float3 airDepth_0;
    float through_0;
    float depth_3;
    if(_S365 < 0.0010000000474974513f)
    {
        float lowest_0;
        bool sky_0;
        float _S366 = FogDepthAlongDirection_0(_S353, _S354, _S355, _S364, lowest_0, sky_0);
        float _S367 = exp(- _S366);
        if(sky_0)
        {
            _S363 = (_S361[_S354].skyAir_0) != 0U;
        }
        else
        {
            _S363 = false;
        }
        if(_S363)
        {
            _S363 = _S366 > 9.99999997475242708e-07f;
        }
        else
        {
            _S363 = false;
        }
        if(_S363)
        {
            airDepth_0 = SkyMediumAlong_0(lowest_0, lowest_0, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x).extinction_3 * (_S366 / max(FogExtinction_1(_S353, _S354, lowest_0), 9.999999960041972e-13f));
        }
        else
        {
            airDepth_0 = _S362;
        }
        through_0 = _S367;
        depth_3 = _S366;
    }
    else
    {
        float _S368 = FogDepthToSky_1(_S353, _S354, _S364, 1.0f);
        float _S369 = FogDepthToGround_1(_S353, _S354, _S364, 1.0f);
        float upLeast_0 = _S368 / max(FogDepthToSky_1(_S353, _S354, _S364, 0.0f), 9.999999960041972e-13f);
        float downLeast_0 = _S369 / max(FogDepthToGround_1(_S353, _S354, _S364, 0.0f), 9.999999960041972e-13f);
        float _S370 = _S355.y;
        float _S371 = max(_S370 - _S365, -1.0f);
        float _S372 = min(_S370 + _S365, 1.0f);
        through_0 = saturate((FogThroughIntegral_0(_S368, upLeast_0, max(_S372, 0.0f)) - FogThroughIntegral_0(_S368, upLeast_0, max(_S371, 0.0f)) + FogThroughIntegral_0(_S369, downLeast_0, max(- _S371, 0.0f)) - FogThroughIntegral_0(_S369, downLeast_0, max(- _S372, 0.0f))) / max(_S372 - _S371, 9.99999997475242708e-07f));
        airDepth_0 = _S362;
        depth_3 = 0.0f;
    }
    float3 _S373 = _S361[_S354].fogScattering_0.xyz * FogSourceToward_0(_S353, _S354, _S355, _S364, _S358);
    _S359 = _S373 * (1.0f - through_0);
    _S360 = (float3)through_0;
    if(any(airDepth_0 > 0.0f))
    {
        float3 both_0 = airDepth_0 + depth_3;
        float3 _S374 = exp(- both_0);
        float3 hidden_0 = 1.0f - _S374;
        _S359 = _S373 * (depth_3 / both_0) * hidden_0 + SkyGlow_0(int(0), EnvironmentDirection_0(_S355)) * gPushConstants_0.environmentIntensity_0 * (airDepth_0 / both_0 * hidden_0 + _S374 - through_0);
    }
    return;
}

float3 EnvironmentRadiance_0(int _S375, float3 _S376, float _S377, float _S378)
{
    return EnvironmentRadianceSunLit_0(_S375, _S376, _S377, _S378).xyz;
}

float3 EnvironmentRadiance_1(int _S379, float3 _S380, float _S381)
{
    return EnvironmentRadiance_0(_S379, _S380, _S381, _S381);
}

float3 EnvironmentRadianceClear_0(int _S382, float3 _S383, float _S384)
{
    return EnvironmentRadianceClearSunLit_0(_S382, _S383, _S384).xyz;
}

float3 BackdropRadiance_0(int _S385, float3 _S386, out float3 _S387)
{
    _S387 = (float3)0.0f;
    if(!((gSetModelInstances_gEnvironment_0[_S385].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadianceClear_0(_S385, _S386, 0.0f);
    }
    float3 d_4 = EnvironmentDirection_0(_S386);
    _S387 = SkySunDisk_0(_S385, d_4);
    if((gSetModelInstances_gEnvironment_0[_S385].skyMoonRadiance_0.w) > 0.0f)
    {
        _S387 = _S387 + SkyMoonDisk_0(_S385, d_4);
    }
    _S387 = _S387 * gPushConstants_0.environmentIntensity_0;
    return (SkyGlow_0(_S385, d_4) + SkyStars_0(_S385, d_4)) * gPushConstants_0.environmentIntensity_0;
}

float3 EnvironmentRadianceWithoutLights_0(int _S388, float3 _S389)
{
    if(!((gSetModelInstances_gEnvironment_0[_S388].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadiance_1(_S388, _S389, 1.0f / max(gSetModelInstances_gEnvironment_0[_S388].levelCount_0 - 1.0f, 1.0f));
    }
    float3 disks_0;
    float3 _S390 = BackdropRadiance_0(_S388, _S389, disks_0);
    if(Skipped_0(2048U))
    {
        return _S390;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S390;
    }
    float4 clouds_2 = CloudEnvironmentAt_0(_S389, 0.0f);
    return _S390 * clouds_2.w + clouds_2.xyz;
}

float3 EnvironmentRadianceSeenFrom_0(int _S391, float3 _S392, float _S393)
{
    float3 fogLight_0;
    float3 fogTransmittance_0;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), _S392, _S393, 0.0f, 1.0f, fogLight_0, fogTransmittance_0);
    return EnvironmentRadianceWithoutLights_0(_S391, _S392) * fogTransmittance_0 + fogLight_0;
}

float3 EnvironmentRadianceSeenAt_0(int _S394, float3 _S395, float3 _S396)
{
    if(!Skipped_0(4096U))
    {
        uint _S397 = gPushConstants_0.frameIndex_0;
        float depth_4 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].surface_0.x - _S396.y) * gPushConstants_0.metersPerUnit_0;
        bool _S398;
        if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
        {
            _S398 = depth_4 > 0.0f;
        }
        else
        {
            _S398 = false;
        }
        if(_S398)
        {
            return OceanEnvironmentAt_0(_S397, int(0), depth_4, _S395);
        }
    }
    return EnvironmentRadianceSeenFrom_0(_S394, _S395, _S396.y);
}

struct GiSeen_0
{
    uint  masks_0[int(2)];
};

GiSeen_0 GiSeenNone_0()
{
    GiSeen_0 seen_3;
    seen_3.masks_0[int(0)] = 0U;
    seen_3.masks_0[int(1)] = 0U;
    return seen_3;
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
    bool _S399;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0) != 0U)
    {
        _S399 = (clip_10.level_1 + 1U) < lookupLevel_1;
    }
    else
    {
        _S399 = false;
    }
    if(_S399)
    {
        return 0.0f;
    }
    float3 _S400 = clip_10.volumeOrigin_1.xyz;
    float _S401 = clip_10.volumeOrigin_1.w;
    float3 coordinate_2 = (position_12 - _S400) / _S401;
    float3 _S402 = float3(clip_10.volumeSize_1.xyz);
    float _S403 = coordinate_2.x;
    float _S404 = coordinate_2.y;
    float _S405 = coordinate_2.z;
    float _S406 = min(min(_S403, _S404), min(_S405, min(min(_S402.x - _S403, _S402.y - _S404), _S402.z - _S405)));
    if((clip_10.clip_1 + 1U) >= (clip_10.clipCount_1))
    {
        return saturate(_S406 / clip_10.probeSpacing_0);
    }
    GiClipView_0 last_5 = GiClipViewAt_0(clip_10.clipCount_1 - 1U);
    float3 lastLow_0 = (last_5.volumeOrigin_1.xyz - _S400) / _S401;
    vector<bool,3> _S407 = lastLow_0 > -0.5f;
    vector<bool,3> _S408 = (lastLow_0 + float3(last_5.volumeSize_1.xyz) * (last_5.volumeOrigin_1.w / _S401)) < (_S402 + clip_10.probeSpacing_0 - 0.5f);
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
        if(_S407[axisIt_0])
        {
            clampedEdge_1 = min(clampedEdge_0, coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_1 = clampedEdge_0;
        }
        if(_S408[axisIt_0])
        {
            clampedEdge_0 = min(clampedEdge_1, _S402[axisIt_0] - coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_0 = clampedEdge_1;
        }
        axisIt_0 = axisIt_0 + 1U;
    }
    float width_1 = clip_10.fadeExtent_1.w;
    float3 beyond_0 = abs(position_12 - clip_10.fadeCenter_1.xyz) - (clip_10.fadeExtent_1.xyz - (clip_10.probeSpacing_0 * _S401 + width_1));
    float fade_0 = 1.0f - smoothstep(0.0f, width_1, max(beyond_0.x, max(beyond_0.y, beyond_0.z)));
    if(_S406 <= (clip_10.probeSpacing_0))
    {
        return 0.0f;
    }
    return min(fade_0, saturate((clampedEdge_0 - clip_10.probeSpacing_0) * _S401 / width_1));
}

bool GiSidesHas_0(GiSeen_0 seen_4, GiClipView_0 clip_11)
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
            uint _S409 = slotIt_0;
            bool _S410;
            if(((seen_4.masks_0[slotIt_0]) & 536870912U) != 0U)
            {
                _S410 = (((seen_4.masks_0[_S409]) >> 27U) & 3U) == ((clip_11.level_1) & 3U);
            }
            else
            {
                _S410 = false;
            }
            has_0 = _S410;
        }
        slotIt_0 = slotIt_0 + 1U;
    }
    return has_0;
}

GiSample_0 GiSampleClipAt_0(GiClipView_0 gi_10, float3 coordinate_3)
{
    float3 _S411 = coordinate_3;
    float3 _S412 = float3(gi_10.volumeSize_1.xyz);
    _S411[int(0)] = clamp(coordinate_3.x, 0.5f, _S412.x - 0.5f) + float(gi_10.volumeImageX_1);
    _S411[int(2)] = clamp(_S411.z, 0.5f, _S412.z - 0.5f) + float(gi_10.volumeImage_1.w);
    float3 uvw_0 = _S411 / float3(gi_10.volumeImage_1.xyz);
    GiSample_0 result_0;
    float4 _S413 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f);
    result_0.last_4 = _S413;
    float weight_1 = _S413.w;
    bool _S414 = weight_1 > 1.00000001168609742e-07f;
    result_0.valid_1 = _S414;
    float scale_1;
    if(_S414)
    {
        scale_1 = 1.0f / weight_1;
    }
    else
    {
        scale_1 = 0.0f;
    }
    result_0.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_1;
    result_0.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_1;
    result_0.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_1;
    result_0.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f) * scale_1;
    result_0.last_4 = float4(result_0.last_4.xyz * scale_1, weight_1);
    result_0.inside_0 = true;
    result_0.held_0 = 1.0f;
    return result_0;
}

float3 GiSidesTap_0(GiClipView_0 clip_12, float3 position_13, float3 normal_14)
{
    float _S415 = clip_12.volumeOrigin_1.w;
    return clamp((position_13 + normal_14 * (0.5f * _S415) - clip_12.volumeOrigin_1.xyz) / _S415, (float3)0.5f, float3(clip_12.volumeSize_1.xyz) - 0.5f) - 0.5f;
}

int3 GiSidesStep_0(uint step_1)
{
    if(step_1 == 0U)
    {
        return int3(int(0), int(0), int(0));
    }
    uint _S416 = step_1 - 1U;
    uint axis_1 = _S416 >> int(1);
    int3 _S417 = int3(int(axis_1 == 0U), int(axis_1 == 1U), int(axis_1 == 2U));
    int _S418;
    if((_S416 & 1U) == 0U)
    {
        _S418 = int(1);
    }
    else
    {
        _S418 = int(-1);
    }
    return _S417 * _S418;
}

uint GiSidesHidden_0(GiClipView_0 clip_13, float3 coordinate_4, float3 position_14, float3 normal_15, GiSeen_0 seen_5, out int3 step_2)
{
    bool _S419;
    int3 _S420 = int3(int(0), int(0), int(0));
    step_2 = _S420;
    if(((seen_5.masks_0[int(0)]) | (seen_5.masks_0[int(1)])) == 0U)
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
        uint _S421 = slotIt_1;
        if(((seen_5.masks_0[slotIt_1]) & 536870912U) != 0U)
        {
            _S419 = (((seen_5.masks_0[_S421]) >> 27U) & 3U) == ((clip_13.level_1) & 3U);
        }
        else
        {
            _S419 = false;
        }
        if(_S419)
        {
            mask_2 = seen_5.masks_0[_S421];
        }
        slotIt_1 = slotIt_1 + 1U;
    }
    if(mask_2 == 0U)
    {
        _S419 = true;
    }
    else
    {
        _S419 = (mask_2 & 16384U) != 0U;
    }
    if(_S419)
    {
        return 0U;
    }
    float3 tap_0 = GiSidesTap_0(clip_13, position_14, normal_15);
    int3 first_3 = int3(floor(tap_0));
    int3 first_4 = first_3 + select((first_3 & int(1)) != int3(int((mask_2 >> 8U) & 1U), int((mask_2 >> 9U) & 1U), int((mask_2 >> 10U) & 1U)), select((tap_0 - float3(first_3)) < 0.5f, int3(int(-1), int(-1), int(-1)), int3(int(1), int(1), int(1))), _S420);
    int3 _S422 = GiSidesStep_0((mask_2 >> 11U) & 7U);
    step_2 = _S422;
    int3 first_5 = first_4 + _S422;
    float3 lookup_0 = clamp(coordinate_4 + float3(_S422), (float3)0.5f, float3(clip_13.volumeSize_1.xyz) - 0.5f) - 0.5f;
    int3 _S423 = int3(floor(lookup_0));
    float3 _S424 = lookup_0 - float3(_S423);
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
        int3 offset_1 = _S423 + corner_1 - first_5;
        if(any(offset_1 < int(0)))
        {
            _S419 = true;
        }
        else
        {
            _S419 = any(offset_1 > int(1));
        }
        uint hidden_2;
        if(_S419)
        {
            float3 share_4 = lerp(1.0f - _S424, _S424, float3(corner_1));
            if((share_4.x * share_4.y * share_4.z) < 0.03125f)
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
    uint _S425 = facing_3 >> int(1);
    float _S426;
    if((facing_3 & 1U) != 0U)
    {
        _S426 = -1.0f;
    }
    else
    {
        _S426 = 1.0f;
    }
    axis_2[_S425] = _S426;
    return axis_2;
}

bool GiVoxelBetweenSides_0(GiVoxel_0 voxel_12)
{
    return ((((voxel_12.emissionB_0) >> 19U) & ((voxel_12.emissionB_0) >> 25U)) & 63U) != 0U;
}

bool GiVoxelSided_0(GiVoxel_0 voxel_13, bool sheets_0)
{
    bool _S427;
    if(((voxel_13.normal_0) & 2147483648U) != 0U)
    {
        if(GiVoxelBetweenSides_0(voxel_13))
        {
            _S427 = true;
        }
        else
        {
            if(sheets_0)
            {
                _S427 = ((voxel_13.emissionB_0) & 262144U) != 0U;
            }
            else
            {
                _S427 = false;
            }
        }
    }
    else
    {
        _S427 = false;
    }
    return _S427;
}

uint GiFarSides_0(GiClipView_0 gi_11, float3 coordinate_5, float3 normal_16, float3 surface_2)
{
    bool _S428;
    uint3 size_4 = gi_11.volumeSize_1.xyz;
    float3 tap_1 = clamp(coordinate_5, (float3)0.5f, float3(size_4) - 0.5f) - 0.5f;
    int3 _S429 = int3(floor(tap_1));
    float3 _S430 = tap_1 - float3(_S429);
    bool _S431 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheThin_0) > 1U;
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
        float3 share_5 = lerp(1.0f - _S430, _S430, float3(corner_2));
        int3 at_3 = _S429 + corner_2;
        bool _S432;
        if((share_5.x * share_5.y * share_5.z) <= 0.0f)
        {
            _S432 = true;
        }
        else
        {
            _S432 = !GiInside_0(at_3, size_4);
        }
        if(_S432)
        {
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        GiVoxel_0 voxel_14 = gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)];
        float3 _S433 = float3(at_3) + 0.5f;
        float3 offset_2 = coordinate_5 - _S433;
        uint _S434 = ((gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)].emissionB_0) >> 19U) & 63U;
        bool behind_2 = false;
        uint facingIt_0 = 0U;
        for(;;)
        {
            bool _S435;
            if(facingIt_0 < 6U)
            {
                _S435 = _S434 != 0U;
            }
            else
            {
                _S435 = false;
            }
            if(_S435)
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
                if((_S434 & (1U << facingIt_0)) != 0U)
                {
                    _S428 = (dot(offset_2, GiFacingAxis_0(facingIt_0))) < -0.5f;
                }
                else
                {
                    _S428 = false;
                }
                behind_2 = _S428;
            }
            facingIt_0 = facingIt_0 + 1U;
        }
        if(behind_2)
        {
            if(((voxel_14.normal_0) & 2147483648U) != 0U)
            {
                _S428 = (dot(GiVoxelNormal_0(voxel_14.normal_0), normal_16)) >= 0.5f;
            }
            else
            {
                _S428 = false;
            }
            _S428 = !_S428;
        }
        else
        {
            _S428 = false;
        }
        uint far_1;
        if(_S428)
        {
            far_1 = far_0 | (1U << cornerIt_2);
        }
        else
        {
            far_1 = far_0;
        }
        if(!GiVoxelSided_0(voxel_14, _S431))
        {
            far_0 = far_1;
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        float3 voxelNormal_0 = GiVoxelNormal_0(voxel_14.normal_0);
        bool _S436;
        if((dot(offset_2, voxelNormal_0) - GiVoxelPlane_0(voxel_14.normal_0)) < -0.03125f)
        {
            _S436 = true;
        }
        else
        {
            if((dot(voxelNormal_0, normal_16)) < -0.5f)
            {
                _S436 = (dot(_S433 - surface_2, normal_16)) < 0.0f;
            }
            else
            {
                _S436 = false;
            }
        }
        uint far_2;
        if(_S436)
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
    int3 _S437 = int3(floor(tap_2));
    float3 _S438 = tap_2 - float3(_S437);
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
        float3 share_6 = lerp(1.0f - _S438, _S438, float3(corner_3));
        int3 at_4 = _S437 + corner_3;
        float weight_2 = share_6.x * share_6.y * share_6.z;
        bool _S439;
        if((without_0 & (1U << cornerIt_3)) != 0U)
        {
            _S439 = true;
        }
        else
        {
            _S439 = weight_2 <= 0.0f;
        }
        bool _S440;
        if(_S439)
        {
            _S440 = true;
        }
        else
        {
            _S440 = !GiInside_0(at_4, size_5);
        }
        if(_S440)
        {
            cornerIt_3 = cornerIt_3 + 1U;
            continue;
        }
        float kept_6 = kept_5 + weight_2;
        int4 _S441 = int4(at_4.x + int(gi_12.volumeImageX_1), at_4.y, at_4.z + int(gi_12.volumeImage_1.w), int(0));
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
            sum_0[volumeIt_0] = sum_0[volumeIt_0] + weight_2 * gSetGlobalTextures_gGiVolumes_0[volumeIt_0].Load(_S441);
            volumeIt_0 = volumeIt_0 + 1U;
        }
        kept_5 = kept_6;
        cornerIt_3 = cornerIt_3 + 1U;
    }
    float weight_3 = sum_0[int(4)].w;
    GiSample_0 result_1;
    bool _S442 = weight_3 > 1.00000001168609742e-07f;
    result_1.valid_1 = _S442;
    float scale_2;
    if(_S442)
    {
        scale_2 = 1.0f / weight_3;
    }
    else
    {
        scale_2 = 0.0f;
    }
    result_1.r_6 = sum_0[int(0)] * scale_2;
    result_1.g_1 = sum_0[int(1)] * scale_2;
    result_1.b_2 = sum_0[int(2)] * scale_2;
    result_1.z_0 = sum_0[int(3)] * scale_2;
    float3 _S443 = sum_0[int(4)].xyz * scale_2;
    if(result_1.valid_1)
    {
        kept_5 = weight_3 / kept_5;
    }
    else
    {
        kept_5 = 0.0f;
    }
    result_1.last_4 = float4(_S443, kept_5);
    result_1.inside_0 = true;
    result_1.held_0 = 1.0f;
    return result_1;
}

GiSample_0 GiSampleClip_0(GiClipView_0 gi_13, float3 position_15, float3 normal_17, float3 bias_0, bool sides_0, GiSeen_0 seen_6)
{
    float _S444 = gi_13.volumeOrigin_1.w;
    float3 _S445 = gi_13.volumeOrigin_1.xyz;
    float3 coordinate_7 = (position_15 + bias_0 * _S444 - _S445) / _S444;
    GiSample_0 result_2 = GiSampleClipAt_0(gi_13, coordinate_7);
    GiSample_0 result_3;
    if(sides_0)
    {
        int3 step_3;
        uint far_3 = GiSidesHidden_0(gi_13, coordinate_7, position_15, normal_17, seen_6, step_3);
        bool stepped_0 = any(step_3 != int(0));
        float3 coordinate_8 = coordinate_7 + float3(step_3);
        bool _S446;
        if((result_2.last_4.z) > 0.0f)
        {
            _S446 = true;
        }
        else
        {
            _S446 = stepped_0;
        }
        uint far_4;
        if(_S446)
        {
            far_4 = far_3 | (GiFarSides_0(gi_13, coordinate_8, normal_17, (position_15 - _S445) / _S444 + float3(step_3)));
        }
        else
        {
            far_4 = far_3;
        }
        if(far_4 != 0U)
        {
            _S446 = true;
        }
        else
        {
            _S446 = stepped_0;
        }
        if(_S446)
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

GiSample_0 GiSampleAt_0(float3 position_16, float3 normal_18, float3 bias_1, GiSeen_0 seen_7)
{
    GiSample_0 none_0;
    float4 _S447 = (float4)0.0f;
    none_0.r_6 = _S447;
    none_0.g_1 = _S447;
    none_0.b_2 = _S447;
    none_0.z_0 = _S447;
    none_0.last_4 = _S447;
    none_0.valid_1 = false;
    none_0.inside_0 = false;
    none_0.held_0 = 0.0f;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return none_0;
    }
    uint _S448 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiSample_0 result_4 = none_0;
    bool _S449 = (((seen_7.masks_0[int(0)]) | (seen_7.masks_0[int(1)])) & 536870912U) != 0U;
    uint clipIt_3 = 0U;
    float remaining_0 = 1.0f;
    float unheld_0 = 1.0f;
    float covered_0 = 0.0f;
    for(;;)
    {
        bool _S450;
        if(clipIt_3 < _S448)
        {
            _S450 = remaining_0 > 0.0f;
        }
        else
        {
            _S450 = false;
        }
        if(_S450)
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
        bool _S451;
        if(_S449)
        {
            _S451 = covered_0 > 0.0f;
        }
        else
        {
            _S451 = false;
        }
        bool _S452;
        if(_S451)
        {
            _S452 = !GiSidesHas_0(seen_7, clip_14);
        }
        else
        {
            _S452 = false;
        }
        if(_S452)
        {
            unheld_0 = unheld_1;
            clipIt_3 = clipIt_3 + 1U;
            continue;
        }
        GiSample_0 sample_1 = GiSampleClip_0(clip_14, position_16, normal_18, bias_1, true, seen_7);
        if(!sample_1.valid_1)
        {
            remaining_0 = remaining_0 - remaining_0 * weight_4;
            unheld_0 = unheld_1;
            clipIt_3 = clipIt_3 + 1U;
            continue;
        }
        float share_7 = remaining_0 * weight_4 * (1.0f - GiYoung_0(sample_1.last_4.z));
        float remaining_1 = remaining_0 - share_7;
        result_4.r_6 = result_4.r_6 + share_7 * sample_1.r_6;
        result_4.g_1 = result_4.g_1 + share_7 * sample_1.g_1;
        result_4.b_2 = result_4.b_2 + share_7 * sample_1.b_2;
        result_4.z_0 = result_4.z_0 + share_7 * sample_1.z_0;
        result_4.last_4 = result_4.last_4 + share_7 * sample_1.last_4;
        float covered_1 = covered_0 + share_7;
        remaining_0 = remaining_1;
        unheld_0 = unheld_1;
        covered_0 = covered_1;
        clipIt_3 = clipIt_3 + 1U;
    }
    float _S453 = 1.0f - unheld_0;
    none_0.held_0 = _S453;
    if(covered_0 <= 0.0f)
    {
        return none_0;
    }
    float scale_3 = 1.0f / covered_0;
    result_4.r_6 = result_4.r_6 * scale_3;
    result_4.g_1 = result_4.g_1 * scale_3;
    result_4.b_2 = result_4.b_2 * scale_3;
    result_4.z_0 = result_4.z_0 * scale_3;
    result_4.last_4 = result_4.last_4 * scale_3;
    result_4.valid_1 = true;
    result_4.inside_0 = true;
    result_4.held_0 = _S453;
    return result_4;
}

float3 GiEvaluate_0(GiSample_0 sample_2, float3 direction_15)
{
    float3 w_0 = direction_15 * direction_15;
    float3 x_2;
    if((direction_15.x) >= 0.0f)
    {
        x_2 = float3(sample_2.r_6.x, sample_2.g_1.x, sample_2.b_2.x);
    }
    else
    {
        x_2 = float3(sample_2.r_6.y, sample_2.g_1.y, sample_2.b_2.y);
    }
    float3 y_1;
    if((direction_15.y) >= 0.0f)
    {
        y_1 = float3(sample_2.r_6.z, sample_2.g_1.z, sample_2.b_2.z);
    }
    else
    {
        y_1 = float3(sample_2.r_6.w, sample_2.g_1.w, sample_2.b_2.w);
    }
    float3 z_1;
    if((direction_15.z) >= 0.0f)
    {
        z_1 = float3(sample_2.z_0.x, sample_2.z_0.z, sample_2.last_4.x);
    }
    else
    {
        z_1 = float3(sample_2.z_0.y, sample_2.z_0.w, sample_2.last_4.y);
    }
    return max(w_0.x * x_2 + w_0.y * y_1 + w_0.z * z_1, (float3)0.0f);
}

void ShBasis_0(float3 d_5, out float  _S454[int(9)])
{
    float _S455 = d_5.y;
    float _S456 = 0.48860299587249756f * _S455;
    float _S457 = d_5.z;
    float _S458 = 0.48860299587249756f * _S457;
    float _S459 = d_5.x;
    float _S460 = 0.48860299587249756f * _S459;
    float _S461 = 1.0925480127334595f * _S459;
    float _S462 = _S461 * _S455;
    float _S463 = 1.0925480127334595f * _S455 * _S457;
    float _S464 = 0.31539198756217957f * (3.0f * _S457 * _S457 - 1.0f);
    float _S465 = _S461 * _S457;
    float _S466 = 0.54627400636672974f * (_S459 * _S459 - _S455 * _S455);
    _S454[int(0)] = 0.28209498524665833f;
    _S454[int(1)] = _S456;
    _S454[int(2)] = _S458;
    _S454[int(3)] = _S460;
    _S454[int(4)] = _S462;
    _S454[int(5)] = _S463;
    _S454[int(6)] = _S464;
    _S454[int(7)] = _S465;
    _S454[int(8)] = _S466;
    return;
}

bool FogIrradianceAt_0(uint _S467, int _S468, float _S469, out uint _S470, out float _S471)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S472 = gSetModelInstances_gAerialPerspectiveData_0[_S467];
    _S470 = 0U;
    _S471 = 0.0f;
    bool _S473;
    if((_S472[_S468].enabled_2) == 0U)
    {
        _S473 = true;
    }
    else
    {
        _S473 = (_S472[_S468].fog_0.x) <= 0.0f;
    }
    if(_S473)
    {
        _S473 = true;
    }
    else
    {
        _S473 = (_S472[_S468].fogIrradiance_0) == 0U;
    }
    if(_S473)
    {
        return false;
    }
    float _S474 = FogDepthToSky_1(_S467, _S468, AerialPerspectiveAltitude_0(_S467, _S468, _S472[_S468].groundHeight_0), 1.0f);
    if(!(_S474 > 0.0f))
    {
        return false;
    }
    float at_5 = (1.0f - saturate(FogDepthToSky_1(_S467, _S468, AerialPerspectiveAltitude_0(_S467, _S468, _S469), 1.0f) / _S474)) * 7.0f;
    uint _S475 = min(uint(at_5), 6U);
    _S470 = _S475;
    _S471 = saturate(at_5 - float(_S475));
    return true;
}

float3 EnvironmentIrradiance_0(int _S476, float3 _S477, float _S478)
{
    float  _S479[int(9)];
    ShBasis_0(EnvironmentDirection_0(_S477), _S479);
    float  _S480[int(9)] = _S479;
    uint _S481 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S482 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S483;
    if(!Skipped_0(2048U))
    {
        _S483 = (_S482[int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S483 = false;
    }
    uint level_7;
    float along_1;
    bool _S484 = FogIrradianceAt_0(_S481, int(0), _S478, level_7, along_1);
    float3 coefficient_2 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[0U].xyz;
    float3 coefficient_3;
    if(_S483)
    {
        coefficient_3 = coefficient_2 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_2;
    }
    float3 next_3;
    if(_S484)
    {
        float3 below_0 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_0, next_3, (float3)along_1);
    }
    float3 _S485 = coefficient_3 * _S480[0U];
    float3 coefficient_4 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[1U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_4 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_4;
    }
    if(_S484)
    {
        float3 below_1 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_1, next_3, (float3)along_1);
    }
    float3 result_5 = _S485 + coefficient_3 * _S480[1U];
    float3 coefficient_5 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[2U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_5 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_5;
    }
    if(_S484)
    {
        float3 below_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_2, next_3, (float3)along_1);
    }
    float3 result_6 = result_5 + coefficient_3 * _S480[2U];
    float3 coefficient_6 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[3U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_6 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_6;
    }
    if(_S484)
    {
        float3 below_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_3, next_3, (float3)along_1);
    }
    float3 result_7 = result_6 + coefficient_3 * _S480[3U];
    float3 coefficient_7 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[4U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_7 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_7;
    }
    if(_S484)
    {
        float3 below_4 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_4, next_3, (float3)along_1);
    }
    float3 result_8 = result_7 + coefficient_3 * _S480[4U];
    float3 coefficient_8 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[5U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_8 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_8;
    }
    if(_S484)
    {
        float3 below_5 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_5, next_3, (float3)along_1);
    }
    float3 result_9 = result_8 + coefficient_3 * _S480[5U];
    float3 coefficient_9 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[6U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_9 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_9;
    }
    if(_S484)
    {
        float3 below_6 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_6, next_3, (float3)along_1);
    }
    float3 result_10 = result_9 + coefficient_3 * _S480[6U];
    float3 coefficient_10 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[7U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_10 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_10;
    }
    if(_S484)
    {
        float3 below_7 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_7, next_3, (float3)along_1);
    }
    float3 result_11 = result_10 + coefficient_3 * _S480[7U];
    float3 coefficient_11 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[8U].xyz;
    if(_S483)
    {
        coefficient_3 = coefficient_11 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_11;
    }
    if(_S484)
    {
        float3 below_8 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_8, next_3, (float3)along_1);
    }
    float3 result_12 = result_11 + coefficient_3 * _S480[8U];
    return max(result_12, (float3)0.0f) * gPushConstants_0.environmentIntensity_0;
}

float4 GiNearTrace_0(GiData_0 gi_14, float3 position_17, float3 normal_19, float3 direction_16, float bias_2, float voxel_15, bool gather_0, GiScreen_0 screen_4, out bool far_5, out float4 sample_3, out float3 sampleNormal_0)
{
    float reach_2;
    if(gather_0)
    {
        reach_2 = 60000.0f;
    }
    else
    {
        reach_2 = gi_14.nearReach_0 * voxel_15;
    }
    float3 origin_9 = position_17 + normal_19 * bias_2;
    BvhHit_0 hit_10 = GiTraceTriangles_0(gi_14, origin_9, direction_16, reach_2, false, true, false);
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
    bool _S486 = BvhHitSomething_0(hit_10);
    float4 _S487;
    if(_S486)
    {
        _S487 = float4(origin_9 + direction_16 * hit_10.t_0, 1.0f);
    }
    else
    {
        _S487 = float4(direction_16, 0.0f);
    }
    sample_3 = _S487;
    float3 point_5;
    if(_S486)
    {
        if((dot(hit_10.normal_2, direction_16)) < 0.0f)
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
    if(_S486)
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
                reach_2 = 0.0f;
            }
            else
            {
                reach_2 = clear_0;
            }
            return float4(0.0f, 0.0f, 0.0f, reach_2);
        }
        if((gi_14.nearShow_0) == 4U)
        {
            return float4(0.0f, 0.0f, 0.0f, clear_0);
        }
        float3 point_6 = origin_9 + direction_16 * hit_10.t_0;
        float _S488 = 1.5f * voxel_15;
        float _S489 = max(_S488 - dot(point_6 - position_17, normal_19), 0.0f);
        bool close_0;
        if(_S489 > 0.0f)
        {
            float3 along_2 = normal_19 - hit_10.normal_2 * dot(normal_19, hit_10.normal_2);
            float alongLength_0 = length(along_2);
            bool _S490 = alongLength_0 > 0.0010000000474974513f;
            float move_0;
            if(_S490)
            {
                move_0 = _S489 / alongLength_0;
            }
            else
            {
                move_0 = 3.0f * voxel_15 + 1.0f;
            }
            float _S491 = 3.0f * voxel_15;
            if(move_0 > _S491)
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
                move_0 = _S491;
            }
            else
            {
                gap_0 = false;
            }
            if(_S490)
            {
                close_0 = !gap_0;
            }
            else
            {
                close_0 = false;
            }
            if(close_0)
            {
                point_5 = point_6 + along_2 * (move_0 / alongLength_0);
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
        uint seed_0 = ((asuint(direction_16.x) * 2654435761U) ^ (asuint(direction_16.y) * 2246822507U)) ^ (asuint(direction_16.z) * 3266489909U);
        uint seed_1 = (seed_0 ^ (seed_0 >> int(15))) * 739982445U;
        uint seed_2 = seed_1 ^ (seed_1 >> int(12));
        float3 emission_5;
        if(gather_0)
        {
            close_0 = (hit_10.t_0) < _S488;
        }
        else
        {
            close_0 = false;
        }
        float _S492 = float(seed_2 & 16777215U);
        float _S493 = _S492 / 1.6777216e+07f;
        bool _S494;
        if(gap_0)
        {
            _S494 = true;
        }
        else
        {
            _S494 = close_0;
        }
        float3 lit_2 = GiHitLitAt_1(gi_14, point_5, point_6, hit_10, origin_9, _S493, emission_5, false, true, !_S494);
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
            float3 _S495 = GiHitAlbedo_0(hit_10);
            float3 fromScreen_0;
            bool shown_1;
            bool _S496 = GiScreenHit_0(screen_4, hit_10, point_6, _S495, emission_5, fromScreen_0, shown_1);
            if(_S496)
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
        bool _S497 = !GiHitKnown_0(lit_3);
        if(_S497)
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
            float3 _S498 = GiHitEmission_0(hit_10);
            float3 fromScreen_1;
            bool shown_2;
            bool bounced_0 = GiScreenHit_0(screen_4, hit_10, point_6, albedo_4, _S498, fromScreen_1, shown_2);
            if(shown_2)
            {
                return float4(fromScreen_1, 1.0f);
            }
            float3 irradiance_1 = GiHitIrradiance_0(gi_14, point_6, hit_10.normal_2, _S492 / 1.6777216e+07f, max(dot(origin_9 - point_6, hit_10.normal_2), 0.0f));
            float3 _S499 = albedo_4 * irradiance_1 / 3.1415927410125732f;
            if(bounced_0)
            {
                point_5 = fromScreen_1;
            }
            else
            {
                point_5 = (float3)0.0f;
            }
            return float4(_S499 + point_5, 1.0f);
        }
        if(_S497)
        {
            if(gather_0)
            {
                _S487 = float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            else
            {
                _S487 = float4(0.0f, 0.0f, 0.0f, -1.0f);
            }
            return _S487;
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
        return float4(EnvironmentRadianceSeenAt_0(int(0), direction_16, origin_9), 1.0f);
    }
    GiSample_0 end_0 = GiSampleAt_0(origin_9 + direction_16 * reach_2, direction_16, (float3)0.0f, GiSeenNone_0());
    if(end_0.valid_1)
    {
        return float4(GiEvaluate_0(end_0, direction_16), 1.0f);
    }
    if(end_0.inside_0)
    {
        return float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    return float4(EnvironmentIrradiance_0(int(0), direction_16, origin_9.y + direction_16.y * reach_2), 1.0f);
}

static const float3  kOceanWaterSky_0[int(33)] = { float3(1.3330719470977783f, 4.8329548835754395f, 1.9439959526062012f), float3(1.2849639654159546f, 4.3966422080993652f, 1.8729480504989624f), float3(1.2414239645004272f, 4.0156621932983398f, 1.8045120239257812f), float3(1.2019809484481812f, 3.6814630031585693f, 1.7384079694747925f), float3(1.1662319898605347f, 3.3870730400085449f, 1.674394965171814f), float3(1.133823037147522f, 3.1267640590667725f, 1.6122620105743408f), float3(1.1044429540634155f, 2.8957939147949219f, 1.5518280267715454f), float3(1.0778219699859619f, 2.6902139186859131f, 1.4929330348968506f), float3(1.0537179708480835f, 2.5067129135131836f, 1.4354389905929565f), float3(1.0319199562072754f, 2.3424980640411377f, 1.3792200088500977f), float3(1.0122369527816772f, 2.195202112197876f, 1.3241690397262573f), float3(0.99450081586837769f, 2.0628080368041992f, 1.2701879739761353f), float3(0.97855997085571289f, 1.9435880184173584f, 1.2171909809112549f), float3(0.96427851915359497f, 1.8360559940338135f, 1.1650999784469604f), float3(0.95153367519378662f, 1.7389290332794189f, 1.1138459444046021f), float3(0.94021499156951904f, 1.6510930061340332f, 1.0633670091629028f), float3(0.93022221326828003f, 1.5715800523757935f, 1.013604998588562f), float3(0.92146408557891846f, 1.4995419979095459f, 0.96451109647750854f), float3(0.91385787725448608f, 1.434237003326416f, 0.91603738069534302f), float3(0.90732812881469727f, 1.3750120401382446f, 0.86814230680465698f), float3(0.901805579662323f, 1.3212900161743164f, 0.82078737020492554f), float3(0.89722722768783569f, 1.2725609540939331f, 0.77393770217895508f), float3(0.89353471994400024f, 1.2283740043640137f, 0.72756117582321167f), float3(0.890674889087677f, 1.188325047492981f, 0.68162840604782104f), float3(0.88859850168228149f, 1.1520539522171021f, 0.6361122727394104f), float3(0.8872603178024292f, 1.1192409992218018f, 0.59098809957504272f), float3(0.88661819696426392f, 1.0895969867706299f, 0.54623281955718994f), float3(0.88663357496261597f, 1.0628639459609985f, 0.50182527303695679f), float3(0.88727051019668579f, 1.0388079881668091f, 0.45774608850479126f), float3(0.88849562406539917f, 1.0172200202941895f, 0.41397708654403687f), float3(0.89027780294418335f, 0.99790799617767334f, 0.370501309633255f), float3(0.89258819818496704f, 0.9807010293006897f, 0.3273032009601593f), float3(0.89539998769760132f, 0.9654424786567688f, 0.28436830639839172f) };
struct GiRayHit_0
{
    float4 radiance_9;
    float distance_6;
    bool backface_2;
    bool unknown_0;
};

bool GiTraceBvh_0(GiData_0 walk_2, float3 origin_10, float3 direction_17, float far_6, float emissionReach_1, out GiRayHit_0 result_13, bool count_3, float lit_4)
{
    result_13.radiance_9 = float4(0.0f, 0.0f, 0.0f, 1.0f);
    result_13.distance_6 = far_6;
    result_13.backface_2 = false;
    result_13.unknown_0 = false;
    if(!GiTracesBvh_0(walk_2))
    {
        return false;
    }
    BvhHit_0 hit_11 = GiTraceTriangles_0(walk_2, origin_10, direction_17, far_6, false, true, count_3);
    if(!BvhHitSomething_0(hit_11))
    {
        return true;
    }
    result_13.distance_6 = hit_11.t_0;
    float3 hitAt_0 = origin_10 + direction_17 * hit_11.t_0;
    float3 emission_6;
    float3 radiance_10 = GiHitLitAt_0(walk_2, hitAt_0, hitAt_0, hit_11, origin_10, max(lit_4, 0.0f), emission_6, true, lit_4 >= 0.0f, true);
    result_13.unknown_0 = !GiHitKnown_0(radiance_10);
    float3 _S500 = (float3)0.0f;
    float3 _S501 = max(radiance_10, _S500);
    float3 radiance_11;
    if((hit_11.t_0) < emissionReach_1)
    {
        radiance_11 = max(_S501 - emission_6 * (1.0f - hit_11.t_0 * hit_11.t_0 / (emissionReach_1 * emissionReach_1)), _S500);
    }
    else
    {
        radiance_11 = _S501;
    }
    result_13.radiance_9 = float4(radiance_11, 0.0f);
    bool _S502;
    if(!hit_11.frontFace_0)
    {
        _S502 = ((hit_11.flags_3) & 1U) == 0U;
    }
    else
    {
        _S502 = false;
    }
    result_13.backface_2 = _S502;
    return true;
}

float4 GiNearTrace_1(GiData_0 gi_15, float3 position_18, float3 normal_20, float3 direction_18, float bias_3, float voxel_16, bool gather_1, GiScreen_0 screen_5)
{
    bool far_7;
    float4 sample_4;
    float3 sampleNormal_1;
    float4 _S503 = GiNearTrace_0(gi_15, position_18, normal_20, direction_18, bias_3, voxel_16, gather_1, screen_5, far_7, sample_4, sampleNormal_1);
    return _S503;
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

uint3 OceanPcg3d_0(uint3 v_5)
{
    uint3 _S504 = v_5 * 1664525U + 1013904223U;
    uint3 _S505 = _S504;
    _S505[int(0)] = _S505[int(0)] + _S504.y * _S504.z;
    _S505[int(1)] = _S505[int(1)] + _S505.z * _S505.x;
    _S505[int(2)] = _S505[int(2)] + _S505.x * _S505.y;
    uint3 _S506 = _S505 ^ (_S505 >> 16U);
    _S505 = _S506;
    _S505[int(0)] = _S505[int(0)] + _S506.y * _S506.z;
    _S505[int(1)] = _S505[int(1)] + _S505.z * _S505.x;
    _S505[int(2)] = _S505[int(2)] + _S505.x * _S505.y;
    return _S505;
}

float OceanPhase_0(float omega_0, uint timeSteps_1, float timeRest_1)
{
    uint n_2 = uint(omega_0 * 10430.3779296875f + 0.5f);
    return frac(float((n_2 * timeSteps_1) & 1048575U) * 9.5367431640625e-07f + float(n_2) * timeRest_1);
}

float2 OceanFoamNoise_0(float2 at_6, uint seed_3, float swirl_0, uint timeSteps_2, float timeRest_2)
{
    float2 cell_1 = floor(at_6);
    float2 local_0 = at_6 - cell_1;
    int2 _S507 = int2(cell_1);
    float2 blend_1 = local_0 * local_0 * local_0 * (local_0 * (local_0 * 6.0f - 15.0f) + 10.0f);
    float2  values_0[int(4)];
    uint3 hash_3 = OceanPcg3d_0(uint3(asuint(_S507), seed_3));
    float2 angles_0 = float2((hash_3.xy) >> 8U) * 3.74507038714000373e-07f;
    bool _S508 = swirl_0 > 0.0f;
    float _S509;
    float2 angles_1;
    if(_S508)
    {
        float rate_0 = swirl_0 * (float((hash_3.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_0 < 0.0f)
        {
            _S509 = -2.0f;
        }
        else
        {
            _S509 = 2.0f;
        }
        angles_1 = angles_0 + _S509 * 3.1415927410125732f * OceanPhase_0(abs(rate_0), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_0;
    }
    float _S510 = angles_1.x;
    float _S511 = angles_1.y;
    values_0[0U] = float2(dot(float2(cos(_S510), sin(_S510)), local_0), dot(float2(cos(_S511), sin(_S511)), local_0));
    int2 offset_3 = int2(int(1), int(0));
    uint3 hash_4 = OceanPcg3d_0(uint3(asuint(_S507 + offset_3), seed_3));
    float2 angles_2 = float2((hash_4.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S508)
    {
        float rate_1 = swirl_0 * (float((hash_4.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_1 < 0.0f)
        {
            _S509 = -2.0f;
        }
        else
        {
            _S509 = 2.0f;
        }
        angles_1 = angles_2 + _S509 * 3.1415927410125732f * OceanPhase_0(abs(rate_1), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_2;
    }
    float2 toward_0 = local_0 - float2(offset_3);
    float _S512 = angles_1.x;
    float _S513 = angles_1.y;
    values_0[1U] = float2(dot(float2(cos(_S512), sin(_S512)), toward_0), dot(float2(cos(_S513), sin(_S513)), toward_0));
    int2 offset_4 = int2(int(0), int(1));
    uint3 hash_5 = OceanPcg3d_0(uint3(asuint(_S507 + offset_4), seed_3));
    float2 angles_3 = float2((hash_5.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S508)
    {
        float rate_2 = swirl_0 * (float((hash_5.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_2 < 0.0f)
        {
            _S509 = -2.0f;
        }
        else
        {
            _S509 = 2.0f;
        }
        angles_1 = angles_3 + _S509 * 3.1415927410125732f * OceanPhase_0(abs(rate_2), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_3;
    }
    float2 toward_1 = local_0 - float2(offset_4);
    float _S514 = angles_1.x;
    float _S515 = angles_1.y;
    values_0[2U] = float2(dot(float2(cos(_S514), sin(_S514)), toward_1), dot(float2(cos(_S515), sin(_S515)), toward_1));
    int2 offset_5 = int2(int(1), int(1));
    uint3 hash_6 = OceanPcg3d_0(uint3(asuint(_S507 + offset_5), seed_3));
    float2 angles_4 = float2((hash_6.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S508)
    {
        float rate_3 = swirl_0 * (float((hash_6.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_3 < 0.0f)
        {
            _S509 = -2.0f;
        }
        else
        {
            _S509 = 2.0f;
        }
        angles_1 = angles_4 + _S509 * 3.1415927410125732f * OceanPhase_0(abs(rate_3), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_4;
    }
    float2 toward_2 = local_0 - float2(offset_5);
    float _S516 = angles_1.x;
    float _S517 = angles_1.y;
    values_0[3U] = float2(dot(float2(cos(_S516), sin(_S516)), toward_2), dot(float2(cos(_S517), sin(_S517)), toward_2));
    float2 _S518 = (float2)blend_1.x;
    return lerp(lerp(values_0[int(0)], values_0[int(1)], _S518), lerp(values_0[int(2)], values_0[int(3)], _S518), (float2)blend_1.y);
}

float2 OceanFoamNoise_1(float2 at_7, uint seed_4)
{
    return OceanFoamNoise_0(at_7, seed_4, 0.0f, 0U, 0.0f);
}

float2 OceanFoamRagged_0(float2 place_1)
{
    float _S519 = place_1.x;
    float _S520 = place_1.y;
    return place_1 + 0.40000000596046448f * (OceanFoamNoise_1(place_1, 24U) + OceanFoamNoise_1(3.0f * float2(0.80000001192092896f * _S519 - 0.60000002384185791f * _S520, 0.60000002384185791f * _S519 + 0.80000001192092896f * _S520), 25U) / 3.0f);
}

struct OceanTiles_0
{
    int2  corners_2[int(3)];
    float2  offsets_0[int(3)];
    float3 weights_0;
    float3 gradientsX_0;
    float3 gradientsZ_0;
};

OceanTiles_0 OceanTilesAt_0(float2 place_2, uint cascade_0, float size_6)
{
    float unit_1 = size_6 / 0.81649661064147949f;
    float2 at_8 = place_2 / unit_1;
    float2 skewed_0 = at_8 + (at_8.x + at_8.y) * 0.3660254180431366f;
    float2 cell_2 = floor(skewed_0);
    float2 f_0 = skewed_0 - cell_2;
    OceanTiles_0 tiles_0;
    int2 _S521 = int2(cell_2);
    tiles_0.corners_2[int(0)] = _S521;
    int2 _S522;
    if((f_0.x) >= (f_0.y))
    {
        _S522 = int2(int(1), int(0));
    }
    else
    {
        _S522 = int2(int(0), int(1));
    }
    tiles_0.corners_2[int(1)] = _S521 + _S522;
    tiles_0.corners_2[int(2)] = _S521 + int2(int(1), int(1));
    float3 weights_1;
    float3 gradientsX_1;
    float3 gradientsZ_1;
    float2 _S523 = float2(tiles_0.corners_2[0U]);
    float2 d_6 = at_8 - (_S523 - (_S523.x + _S523.y) * 0.21132487058639526f);
    float _S524 = max(1.0f - dot(d_6, d_6) / 0.42666670680046082f, 0.0f);
    weights_1[0U] = _S524 * _S524 * _S524;
    float _S525 = 0.42666670680046082f * unit_1;
    float2 gradient_0 = -6.0f * _S524 * _S524 / _S525 * d_6;
    gradientsX_1[0U] = gradient_0.x;
    gradientsZ_1[0U] = gradient_0.y;
    uint _S526 = cascade_0 + 2654435769U;
    tiles_0.offsets_0[0U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_2[0U]), _S526)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S527 = float2(tiles_0.corners_2[1U]);
    float2 d_7 = at_8 - (_S527 - (_S527.x + _S527.y) * 0.21132487058639526f);
    float _S528 = max(1.0f - dot(d_7, d_7) / 0.42666670680046082f, 0.0f);
    weights_1[1U] = _S528 * _S528 * _S528;
    float2 gradient_1 = -6.0f * _S528 * _S528 / _S525 * d_7;
    gradientsX_1[1U] = gradient_1.x;
    gradientsZ_1[1U] = gradient_1.y;
    tiles_0.offsets_0[1U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_2[1U]), _S526)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S529 = float2(tiles_0.corners_2[2U]);
    float2 d_8 = at_8 - (_S529 - (_S529.x + _S529.y) * 0.21132487058639526f);
    float _S530 = max(1.0f - dot(d_8, d_8) / 0.42666670680046082f, 0.0f);
    weights_1[2U] = _S530 * _S530 * _S530;
    float2 gradient_2 = -6.0f * _S530 * _S530 / _S525 * d_8;
    gradientsX_1[2U] = gradient_2.x;
    gradientsZ_1[2U] = gradient_2.y;
    tiles_0.offsets_0[2U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_2[2U]), _S526)).xy) >> 8U) * 5.9604644775390625e-08f;
    float n_3 = sqrt(dot(weights_1, weights_1));
    float3 _S531 = weights_1 / n_3;
    tiles_0.weights_0 = _S531;
    tiles_0.gradientsX_0 = (gradientsX_1 - _S531 * (dot(weights_1, gradientsX_1) / n_3)) / n_3;
    tiles_0.gradientsZ_0 = (gradientsZ_1 - _S531 * (dot(weights_1, gradientsZ_1) / n_3)) / n_3;
    return tiles_0;
}

float2 OceanFoamRaggedTexels_0(float2 place_3, float texel_0, uint cascade_1)
{
    float cell_3 = 1.2000000476837158f * texel_0;
    if(cell_3 <= 3.0f)
    {
        return (float2)0.0f;
    }
    float _S532 = place_3.x;
    float _S533 = place_3.y;
    return texel_0 * OceanFoamNoise_1(float2(0.80000001192092896f * _S532 - 0.60000002384185791f * _S533, 0.60000002384185791f * _S532 + 0.80000001192092896f * _S533) / cell_3, 48U + cascade_1);
}

float4 OceanCatmullRom_0(Texture2D<float4 > image_0, SamplerState wrap_0, float2 uv_3)
{
    float2 position_19 = frac(uv_3) * 256.0f;
    float2 center_0 = floor(position_19 - 0.5f) + 0.5f;
    float2 f_1 = position_19 - center_0;
    float2 _S534 = 0.5f * f_1;
    float2 w0_0 = f_1 * (-0.5f + f_1 * (1.0f - _S534));
    float2 _S535 = f_1 * f_1;
    float2 _S536 = 1.5f * f_1;
    float2 w2_0 = f_1 * (0.5f + f_1 * (2.0f - _S536));
    float2 w3_0 = _S535 * (-0.5f + _S534);
    float2 w12_0 = 1.0f + _S535 * (-2.5f + _S536) + w2_0;
    float2 at0_0 = (center_0 - 1.0f) / 256.0f;
    float2 at12_0 = (center_0 + w2_0 / w12_0) / 256.0f;
    float2 at3_0 = (center_0 + 2.0f) / 256.0f;
    float _S537 = at12_0.x;
    float _S538 = w12_0.x;
    float _S539 = _S538 * w0_0.y;
    float _S540 = at12_0.y;
    float _S541 = w12_0.y;
    float _S542 = w0_0.x * _S541;
    float _S543 = _S538 * _S541;
    float _S544 = w3_0.x * _S541;
    float _S545 = _S538 * w3_0.y;
    return (image_0.SampleLevel(wrap_0, float2(_S537, at0_0.y), 0.0f) * _S539 + image_0.SampleLevel(wrap_0, float2(at0_0.x, _S540), 0.0f) * _S542 + image_0.SampleLevel(wrap_0, at12_0, 0.0f) * _S543 + image_0.SampleLevel(wrap_0, float2(at3_0.x, _S540), 0.0f) * _S544 + image_0.SampleLevel(wrap_0, float2(_S537, at3_0.y), 0.0f) * _S545) / (_S539 + _S542 + _S543 + _S544 + _S545);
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
    uint _S546 = 134U + cascade_2;
    float4 slopes_1 = gSetGlobalTextures_gTextures_0[_S546].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S547 = 138U + cascade_2;
    float4 moments_0 = gSetGlobalTextures_gTextures_0[_S547].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    float _S548 = slopes_1.x;
    float _S549 = slopes_1.y;
    copy_0.covariance_0 = texels_0 * float3(max(moments_0.x - _S548 * _S548, 0.0f), max(moments_0.y - _S549 * _S549, 0.0f), moments_0.z - _S548 * _S549);
    copy_0.across_3 = (float4)0.0f;
    if(texels_0 < 1.0f)
    {
        float2 _S550 = float2(0.001953125f, 0.0f);
        float2 alongX_0 = gSetGlobalTextures_gTextures_0[_S546].SampleLevel(wrap_1, uv_4 + _S550, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S546].SampleLevel(wrap_1, uv_4 - _S550, 0.0f).xy;
        float2 _S551 = float2(0.0f, 0.001953125f);
        float2 alongZ_0 = gSetGlobalTextures_gTextures_0[_S546].SampleLevel(wrap_1, uv_4 + _S551, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S546].SampleLevel(wrap_1, uv_4 - _S551, 0.0f).xy;
        float2 sideX_0 = dx_0 * 256.0f / max(length(dx_0) * 256.0f, 1.0f);
        float2 sideY_0 = dy_0 * 256.0f / max(length(dy_0) * 256.0f, 1.0f);
        copy_0.across_3 = sqrt(1.0f - texels_0) * float4(alongX_0 * sideX_0.x + alongZ_0 * sideX_0.y, alongX_0 * sideY_0.x + alongZ_0 * sideY_0.y);
    }
    copy_0.slopes_0 = slopes_1;
    float _S552 = moments_0.w;
    copy_0.dxz_0 = _S552;
    if(smooth_0 > 0.0f)
    {
        copy_0.slopes_0 = lerp(slopes_1, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S546], wrap_1, uv_4), (float4)smooth_0);
        copy_0.dxz_0 = lerp(_S552, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S547], wrap_1, uv_4).w, smooth_0);
    }
    return copy_0;
}

float4 OceanTileSlopes_0(float3 displacement_1, float2 gradient_3, out float dxz_1)
{
    float _S553 = displacement_1.x;
    float _S554 = gradient_3.y;
    float _S555 = displacement_1.z;
    float _S556 = gradient_3.x;
    dxz_1 = 0.5f * (_S553 * _S554 + _S555 * _S556);
    return float4(displacement_1.y * gradient_3, _S553 * _S556, _S555 * _S554);
}

float OceanJacobian_0(float3 derivatives_0)
{
    float _S557 = derivatives_0.z;
    return (1.0f + derivatives_0.x) * (1.0f + derivatives_0.y) - _S557 * _S557;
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
    float _S558;
    if(x_3 < 0.0f)
    {
        _S558 = tail_0;
    }
    else
    {
        _S558 = 1.0f - tail_0;
    }
    return _S558;
}

float OceanNormalPdf_0(float x_4)
{
    return 0.39894229173660278f * exp(-0.5f * x_4 * x_4);
}

float2 OceanWhitecapShares_0(float threshold_0, float variance_0)
{
    float _S559 = max(variance_0, 9.99999993922529029e-09f);
    float s_1 = sqrt(_S559);
    if(threshold_0 <= 0.0f)
    {
        float tails_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S559) * 0.57735025882720947f;
        return float2(tails_0, (threshold_0 - 0.25f * _S559) * tails_0);
    }
    float r_7 = sqrt(threshold_0);
    float a_2 = (-2.0f * r_7 - 2.0f) / s_1;
    float _S560 = 2.0f * r_7;
    float b_3 = (_S560 - 2.0f) / s_1;
    float inside_1 = OceanNormalCdf_0(b_3) - OceanNormalCdf_0(a_2);
    float _S561 = r_7 + 1.0f;
    float left_2 = 0.5f * OceanErfcScaled_0((_S560 + 0.66666668653488159f) * 1.7320507764816284f / s_1 * 0.70710676908493042f) * exp(-2.0f * _S561 * _S561 / _S559);
    float upper_0 = (_S560 - 0.66666668653488159f) * 1.7320507764816284f / s_1;
    float right_0;
    if(upper_0 >= 0.0f)
    {
        float _S562 = r_7 - 1.0f;
        right_0 = 0.5f * OceanErfcScaled_0(upper_0 * 0.70710676908493042f) * exp(-2.0f * _S562 * _S562 / _S559);
    }
    else
    {
        right_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S559) * (1.0f - 0.5f * OceanErfcScaled_0(- upper_0 * 0.70710676908493042f) * exp(-0.5f * upper_0 * upper_0));
    }
    float tails_1 = (left_2 + right_0) * 0.57735025882720947f;
    return float2(saturate(inside_1 + tails_1), inside_1 + 0.5f * s_1 * ((1.0f - r_7) * OceanNormalPdf_0(a_2) - (1.0f + r_7) * OceanNormalPdf_0(b_3)) + (threshold_0 - 0.25f * _S559) * tails_1);
}

float OceanWhitecaps_0(float threshold_1, float jacobian_0, float variance_1)
{
    if(jacobian_0 <= 0.05000000074505806f)
    {
        float _S563;
        if(jacobian_0 < threshold_1)
        {
            _S563 = 1.0f;
        }
        else
        {
            _S563 = 0.0f;
        }
        return _S563;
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
    float _S564 = covariance_1.x;
    float _S565 = covariance_1.y;
    float mean_1 = 0.5f * (_S564 + _S565);
    float difference_0 = 0.5f * (_S564 - _S565);
    float _S566 = covariance_1.z;
    float spread_0 = sqrt(difference_0 * difference_0 + _S566 * _S566);
    float _S567 = min(sqrt(2.0f * (mean_1 + spread_0)), 1.0f);
    float _S568 = min(sqrt(2.0f * max(mean_1 - spread_0, 0.0f)), 1.0f);
    float2 along_3;
    if(difference_0 >= 0.0f)
    {
        along_3 = float2(difference_0 + spread_0, _S566);
    }
    else
    {
        along_3 = float2(_S566, spread_0 - difference_0);
    }
    if((dot(along_3, along_3)) > 9.99999968265522539e-21f)
    {
        along_3 = normalize(along_3);
    }
    else
    {
        along_3 = float2(1.0f, 0.0f);
    }
    float strength_0;
    if(_S568 < 1.0f)
    {
        strength_0 = sqrt(saturate((_S567 - _S568) / (1.0f - _S568)));
    }
    else
    {
        strength_0 = 0.0f;
    }
    return float4(sqrt(_S568), strength_0, along_3);
}

float OceanNormalQuantile_0(float p_1)
{
    return 4.9099998474121094f * (pow(p_1, 0.14000000059604645f) - pow(1.0f - p_1, 0.14000000059604645f));
}

float OceanFoamGathered_0(float share_8, float3 crests_0)
{
    bool _S569;
    if(share_8 <= 0.0010000000474974513f)
    {
        _S569 = true;
    }
    else
    {
        _S569 = share_8 >= 0.99900001287460327f;
    }
    if(_S569)
    {
        return share_8;
    }
    float thick_0 = smoothstep(0.05000000074505806f, 0.15000000596046448f, share_8);
    float _S570 = thick_0 * thick_0;
    float3 _S571 = crests_0 * float3(thick_0, _S570, _S570);
    return OceanNormalCdf_0((OceanNormalQuantile_0(share_8) * sqrt(1.0f + _S571.z) - _S571.x) / sqrt(1.0f + _S571.y));
}

float2 OceanFoamDetail_0(float2 at_9, float footprint_0)
{
    float2 _S572 = at_9 / 0.60000002384185791f;
    float _S573 = 4.0f * footprint_0;
    float kept_7 = saturate(2.0f - _S573 / 0.60000002384185791f);
    float sum_1;
    if(kept_7 > 0.0f)
    {
        sum_1 = kept_7 * OceanFoamNoise_1(_S572, 32U).x;
    }
    else
    {
        sum_1 = 0.0f;
    }
    float _S574 = 1.0f - kept_7 * kept_7;
    float _S575 = _S572.x;
    float _S576 = _S572.y;
    float2 _S577 = 2.130000114440918f * float2(0.80000001192092896f * _S575 - 0.60000002384185791f * _S576, 0.60000002384185791f * _S575 + 0.80000001192092896f * _S576);
    float kept_8 = saturate(2.0f - _S573 / 0.28169015049934387f);
    if(kept_8 > 0.0f)
    {
        sum_1 = sum_1 + kept_8 * 0.80000001192092896f * OceanFoamNoise_1(_S577, 33U).x;
    }
    float faded_0 = _S574 + (1.0f - kept_8 * kept_8) * 0.80000001192092896f * 0.80000001192092896f;
    float _S578 = _S577.x;
    float _S579 = _S577.y;
    float2 _S580 = 2.130000114440918f * float2(0.80000001192092896f * _S578 - 0.60000002384185791f * _S579, 0.60000002384185791f * _S578 + 0.80000001192092896f * _S579);
    float kept_9 = saturate(2.0f - _S573 / 0.1322488933801651f);
    if(kept_9 > 0.0f)
    {
        sum_1 = sum_1 + kept_9 * 0.64000004529953003f * OceanFoamNoise_1(_S580, 34U).x;
    }
    float faded_1 = faded_0 + (1.0f - kept_9 * kept_9) * 0.64000004529953003f * 0.64000004529953003f;
    float _S581 = _S580.x;
    float _S582 = _S580.y;
    float2 _S583 = 2.130000114440918f * float2(0.80000001192092896f * _S581 - 0.60000002384185791f * _S582, 0.60000002384185791f * _S581 + 0.80000001192092896f * _S582);
    float kept_10 = saturate(2.0f - _S573 / 0.062088679522275925f);
    if(kept_10 > 0.0f)
    {
        sum_1 = sum_1 + kept_10 * 0.51200002431869507f * OceanFoamNoise_1(_S583, 35U).x;
    }
    float faded_2 = faded_1 + (1.0f - kept_10 * kept_10) * 0.51200002431869507f * 0.51200002431869507f;
    float _S584 = _S583.x;
    float _S585 = _S583.y;
    float2 _S586 = 2.130000114440918f * float2(0.80000001192092896f * _S584 - 0.60000002384185791f * _S585, 0.60000002384185791f * _S584 + 0.80000001192092896f * _S585);
    float kept_11 = saturate(2.0f - _S573 / 0.029149612411856651f);
    if(kept_11 > 0.0f)
    {
        sum_1 = sum_1 + kept_11 * 0.40960001945495605f * OceanFoamNoise_1(_S586, 36U).x;
    }
    float faded_3 = faded_2 + (1.0f - kept_11 * kept_11) * 0.40960001945495605f * 0.40960001945495605f;
    return float2(sum_1, faded_3 * 0.21570000052452087f * 0.21570000052452087f);
}

float OceanFoamDetailVariance_0()
{
    return 0.046526491641998291f * (1.0f - pow(0.64000004529953003f, 5.0f)) / 0.35999995470046997f;
}

float OceanFoamDissolve_0(float share_9, float2 detail_0)
{
    if(share_9 <= 0.0f)
    {
        return 0.0f;
    }
    float variance_2 = OceanFoamDetailVariance_0();
    float soft_0 = 0.25f * variance_2;
    return OceanNormalCdf_0((OceanNormalQuantile_0(min(share_9, 0.85000002384185791f)) * sqrt(variance_2 + soft_0) - detail_0.x) / sqrt(detail_0.y + soft_0));
}

float OceanLace_0(float2 at_10, float2 detail_1, float share_10, float2 look_1, float footprint_1, float drawn_2, uint timeSteps_3, float timeRest_3)
{
    float2 _S587 = at_10;
    if(share_10 <= 0.0f)
    {
        return 0.0f;
    }
    float2 widths_0 = float2(0.039999999105930328f, 0.019999999552965164f) * (1.0f + drawn_2);
    float2 threads_0 = widths_0 * 1.5189200639724731f / float2(0.69999998807907104f, 0.25f);
    float all_0 = 1.0f - (1.0f - threads_0.x) * (1.0f - threads_0.y);
    float densest_0 = lerp(0.60000002384185791f, 0.89999997615814209f, drawn_2);
    float2 patches_0;
    if(drawn_2 > 0.0f)
    {
        float2 bends_0 = float2(_S587.x / 5.0f, _S587.y) / 1.1000000238418579f;
        _S587[int(1)] = _S587[int(1)] + 0.80000001192092896f * look_1.y * drawn_2 * (OceanFoamNoise_1(bends_0, 26U).x + OceanFoamNoise_1(3.0f * bends_0, 27U).x / 3.0f);
        float2 _S588 = float2(_S587.x / 6.0f, _S587.y);
        _S587[int(0)] = _S587[int(0)] / (1.0f + 20.0f * drawn_2);
        float _S589 = 4.0f * footprint_1;
        float kept_12 = saturate(2.0f - _S589 / 1.1000000238418579f);
        float sum_2;
        if(kept_12 > 0.0f)
        {
            sum_2 = kept_12 * OceanFoamNoise_0(_S588 / 1.1000000238418579f, 28U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        else
        {
            sum_2 = 0.0f;
        }
        float _S590 = 1.0f - kept_12 * kept_12;
        float kept_13 = saturate(2.0f - _S589 / 0.34999999403953552f);
        if(kept_13 > 0.0f)
        {
            sum_2 = sum_2 + kept_13 * 0.80000001192092896f * OceanFoamNoise_0(_S588 / 0.34999999403953552f, 29U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        float faded_4 = _S590 + (1.0f - kept_13 * kept_13) * 0.80000001192092896f * 0.80000001192092896f;
        float gathered_0 = 0.80000001192092896f * drawn_2;
        float _S591 = 1.0f - gathered_0;
        float _S592 = gathered_0 * (OceanFoamDetailVariance_0() / 0.076303452253341675f);
        patches_0 = float2(sqrt(_S591) * detail_1.x + sqrt(_S592) * sum_2, _S591 * detail_1.y + _S592 * faded_4 * 0.21570000052452087f * 0.21570000052452087f);
    }
    else
    {
        patches_0 = detail_1;
    }
    float patch_0 = OceanFoamDissolve_0(min(share_10 / all_0, densest_0), patches_0);
    if(patch_0 <= 0.0f)
    {
        return 0.0f;
    }
    float _S593 = all_0 * densest_0;
    float _S594 = clamp(share_10 / _S593, 1.0f, 2.0f);
    float _S595 = look_1.x * (0.5f + 3.0f * drawn_2 * (1.0f - saturate(share_10 / _S593)));
    float2 cells_0 = _S587 / 0.69999998807907104f;
    float _S596 = look_1.y * lerp(0.80000001192092896f, 0.30000001192092896f, drawn_2);
    float _S597 = 0.60000002384185791f * detail_1.x;
    float noise_0 = abs(OceanFoamNoise_0(cells_0 + _S596 * OceanFoamNoise_0(cells_0, 16U, 0.80000001192092896f, timeSteps_3, timeRest_3), 40U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S597);
    float halfWidth_0 = 0.5f * widths_0[0U] * 1.3142857551574707f * _S594;
    float _S598 = _S595 * _S595;
    float _S599 = 0.25f * footprint_1 * footprint_1;
    float _S600 = max(sqrt(_S598 * halfWidth_0 * halfWidth_0 + _S599 * 1.3142857551574707f * 1.3142857551574707f), 9.99999997475242708e-07f);
    float _S601 = 4.0f * footprint_1;
    float2 cells_1 = _S587 / 0.25f;
    float noise_1 = abs(OceanFoamNoise_0(cells_1 + _S596 * OceanFoamNoise_0(cells_1, 17U, 0.80000001192092896f, timeSteps_3, timeRest_3), 41U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S597);
    float halfWidth_1 = 0.5f * widths_0[1U] * 3.6800000667572021f * _S594;
    float _S602 = max(sqrt(_S598 * halfWidth_1 * halfWidth_1 + _S599 * 3.6800000667572021f * 3.6800000667572021f), 9.99999997475242708e-07f);
    return patch_0 * (1.0f - (1.0f - saturate(lerp(threads_0[0U] * _S594, OceanNormalCdf_0((halfWidth_0 - noise_0) / _S600) - OceanNormalCdf_0((- halfWidth_0 - noise_0) / _S600), saturate(2.0f - _S601 / 0.69999998807907104f)))) * (1.0f - saturate(lerp(threads_0[1U] * _S594, OceanNormalCdf_0((halfWidth_1 - noise_1) / _S602) - OceanNormalCdf_0((- halfWidth_1 - noise_1) / _S602), saturate(2.0f - _S601 / 0.25f)))));
}

float OceanFoam_0(float2 place_5, float2 wind_1, float scale_4, float dense_0, float lace_0, float streaks_0, float2 look_2, float footprint_2, uint timeSteps_4, float timeRest_4)
{
    bool _S603;
    if(dense_0 <= 0.0f)
    {
        _S603 = lace_0 <= 0.0f;
    }
    else
    {
        _S603 = false;
    }
    if(_S603)
    {
        _S603 = streaks_0 <= 0.0f;
    }
    else
    {
        _S603 = false;
    }
    if(_S603)
    {
        return 0.0f;
    }
    float2 at_11 = float2(dot(place_5, wind_1) / 1.5f, wind_1.x * place_5.y - wind_1.y * place_5.x) / scale_4;
    float _S604 = footprint_2 / scale_4;
    float2 detail_2 = OceanFoamDetail_0(at_11, _S604);
    float bare_0 = (1.0f - OceanFoamDissolve_0(dense_0, detail_2)) * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, lace_0, look_2, _S604, 0.0f, timeSteps_4, timeRest_4));
    float bare_1;
    if(streaks_0 > 0.0f)
    {
        bare_1 = bare_0 * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, streaks_0, look_2, _S604, 1.0f, timeSteps_4, timeRest_4));
    }
    else
    {
        bare_1 = bare_0;
    }
    return 1.0f - bare_1;
}

struct OceanPixel_0
{
    float3 normal_21;
    float roughness_8;
    float anisotropy_1;
    float2 along_4;
    float foam_0;
    float bubbles_0;
    float3 up_0;
    float wide_0;
};

bool OceanBreaks_0(uint _S605, int _S606, uint _S607)
{
    StructuredBuffer<OceanData_0 > _S608 = gSetModelInstances_gOceanData_0[_S605];
    bool _S609;
    if(_S607 < 3U)
    {
        _S609 = (_S608[_S606].waves_0.bandLow_0[_S607]) < (_S608[_S606].whitecapWaveNumber_0);
    }
    else
    {
        _S609 = false;
    }
    return _S609;
}

uint OceanWhitecapCut_0(uint _S610, int _S611)
{
    StructuredBuffer<OceanData_0 > _S612 = gSetModelInstances_gOceanData_0[_S610];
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
        bool _S613;
        if(OceanBreaks_0(_S610, _S611, cascade_3))
        {
            _S613 = (_S612[_S611].whitecapWaveNumber_0) < (_S612[_S611].waves_0.bandHigh_0[cascade_3]);
        }
        else
        {
            _S613 = false;
        }
        if(_S613)
        {
            return cascade_3;
        }
        cascade_3 = cascade_3 + 1U;
    }
    return 4U;
}

OceanPixel_0 OceanPixelAt_0(float2 place_6)
{
    float4 _S614;
    float2 _S615;
    float2 _S616;
    float2 _S617;
    float2 _S618;
    float2 _S619;
    float _S620;
    float4 _S621;
    float2 raggedTexels_0;
    float3 _S622;
    float2 shorter_0;
    bool _S623;
    float4 slopes_3;
    float4 slopesAcross_0;
    float3 covariance_2;
    float dxz_3;
    float dense_1;
    float lace_1;
    float streaks_1;
    float newest_0;
    float bubbles_1;
    float4 blurred_0;
    float3 beyond_1;
    float under_3;
    float _S624;
    float _S625;
    float _S626;
    float _S627;
    float _S628;
    float3 _S629;
    float _S630;
    float _S631;
    float _S632;
    float _S633;
    float _S634;
    float3 _S635;
    float _S636;
    float _S637;
    float _S638;
    float _S639;
    float _S640;
    float3 _S641;
    float _S642;
    float _S643;
    float _S644;
    float _S645;
    float _S646;
    uint frameIndex_4 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S647 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float4 derivatives_1 = FirstTexCoordDerivatives_0(place_6) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0)));
    float4 _S648 = (float4)0.0f;
    OceanWaves_0 _S649 = _S647[int(0)].waves_0;
    float2 wind_2 = _S647[int(0)].waves_0.wind_0.xy;
    float4 _S650 = _S647[int(0)].surface_0;
    float _S651 = _S647[int(0)].surface_0.z;
    float _S652 = _S647[int(0)].surface_0.w;
    float _S653 = wind_2.x;
    float _S654 = wind_2.y;
    float3 _S655 = 0.5f * _S651 * (1.0f - _S652) * float3(1.0f, 1.0f, 0.0f) + _S651 * _S652 * float3(_S653 * _S653, _S654 * _S654, _S653 * _S654);
    float2 _S656 = (float2)0.0f;
    float _S657 = max(OceanFoamDrawn_0(_S647[int(0)].waves_0.wind_0.z), _S647[int(0)].foamTrailStreaks_0);
    float2 raggedTexels_1 = OceanFoamRagged_0(place_6);
    uint _S658 = 126U + _S647[int(0)].parity_0 * 4U;
    uint _S659 = OceanWhitecapCut_0(gPushConstants_0.frameIndex_0, int(0));
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S614 = _S649.cascadeSizes_0;
                float2 _S660 = place_6 / _S649.cascadeSizes_0[0U];
                float2 _S661 = derivatives_1.xy;
                _S615 = _S661;
                float2 dx_1 = _S661 / _S649.cascadeSizes_0[0U];
                float2 _S662 = derivatives_1.zw;
                _S616 = _S662;
                float2 dy_1 = _S662 / _S649.cascadeSizes_0[0U];
                float wide_1 = sqrt(max(dot(dx_1, dx_1), dot(dy_1, dy_1))) * 256.0f;
                float _S663 = saturate(wide_1 - 1.0f);
                float _S664 = saturate(2.0f - 2.0f * wide_1);
                OceanTiles_0 _S665 = OceanTilesAt_0(place_6, 0U, _S649.cascadeSizes_0[0U]);
                bool _S666 = OceanBreaks_0(frameIndex_4, int(0), 0U);
                float2 alongStill_0 = wind_2 * 0.0078125f;
                _S617 = alongStill_0;
                float2 _S667 = float2(- _S654, _S653);
                _S618 = _S667;
                float2 acrossStill_0 = _S667 / 256.0f;
                float longer_0 = 1.0f + 5.0f * _S657;
                float2 _S668 = alongStill_0 * longer_0;
                _S619 = _S668;
                float _S669 = sqrt(longer_0);
                _S620 = _S669;
                float2 _S670 = acrossStill_0 / _S669;
                float4 _S671 = _S647[int(0)].breakingSpeeds_0;
                _S621 = _S647[int(0)].breakingSpeeds_0;
                float2 _S672 = wind_2 * (0.62831854820251465f * _S647[int(0)].breakingSpeeds_0[0U] * _S647[int(0)].breakingSpeeds_0[0U] / (9.8100004196166992f * _S649.cascadeSizes_0[0U]));
                if(_S666)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S649.cascadeSizes_0[0U] / 256.0f, 0U) - wind_2 * (_S647[int(0)].breakLead_0 * _S671[0U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S673 = dx_1 * max(1.0f, 0.00390625f / max(length(dx_1), 9.999999960041972e-13f));
                float2 _S674 = dy_1 * max(1.0f, 0.00390625f / max(length(dy_1), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S622 = _S665.weights_0;
                            if((_S665.weights_0[0U]) <= 0.0f)
                            {
                                slopes_3 = _S648;
                                dxz_3 = 0.0f;
                                covariance_2 = _S655;
                                slopesAcross_0 = _S648;
                                shorter_0 = _S656;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            float2 _S675 = _S660 + _S665.offsets_0[0U];
                            OceanPixelCopy_0 copy_1 = OceanPixelCopyAt_0(_S658, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S675, dx_1, dy_1, _S663, _S664);
                            float4 _S676 = _S665.weights_0[0U] * copy_1.slopes_0;
                            float tileDxz_0;
                            float4 _S677 = OceanTileSlopes_0(copy_1.displacement_0.xyz, float2(_S665.gradientsX_0[0U], _S665.gradientsZ_0[0U]), tileDxz_0);
                            float4 _S678 = _S676 + _S677;
                            float _S679 = _S665.weights_0[0U] * copy_1.dxz_0 + tileDxz_0;
                            float _S680 = _S665.weights_0[0U] * _S665.weights_0[0U];
                            float3 covariance_3 = _S655 + _S680 * copy_1.covariance_0;
                            float4 _S681 = _S665.weights_0[0U] * copy_1.across_3;
                            if(!_S666)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 0U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_0 = float2(copy_1.slopes_0.z + copy_1.slopes_0.w, copy_1.displacement_0.w);
                                if(_S666)
                                {
                                    float4 longer_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S675, dx_1, dy_1);
                                    float _S682 = longer_1.x + longer_1.y;
                                    float2 _S683 = divergence_0 - float2(_S682, longer_1.w);
                                    divergence_0 = _S683;
                                    divergence_0[int(1)] = divergence_0[int(1)] - 2.0f * _S682 * _S683.x;
                                }
                                shorter_0 = float2(_S665.weights_0[0U] * divergence_0.x, _S680 * max(divergence_0.y - divergence_0.x * divergence_0.x, 0.0f));
                            }
                            else
                            {
                                shorter_0 = _S656;
                            }
                            if(_S666)
                            {
                                float2 at_12 = raggedTexels_0 / _S649.cascadeSizes_0[0U] + _S665.offsets_0[0U];
                                bool _S684 = 0U == _S659;
                                if(_S684)
                                {
                                    slopes_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S673, _S674);
                                }
                                else
                                {
                                    slopes_3 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S673, _S674).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S673, _S674).w, gSetGlobalTextures_gTextures_0[_S658].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S673, _S674).w);
                                }
                                float divergence_1 = slopes_3.x + slopes_3.y;
                                float _S685 = max(slopes_3.w - divergence_1 * divergence_1, 0.0f);
                                float _S686 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_0 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(slopes_3.xyz), _S685);
                                if(_S684)
                                {
                                    covariance_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12 + _S672, _S673, _S674).xyz;
                                }
                                else
                                {
                                    float2 _S687 = at_12 + _S672;
                                    covariance_2 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S687, _S673, _S674).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S687, _S673, _S674).w);
                                }
                                float front_0 = whitecap_0 * (1.0f - OceanWhitecaps_0(_S686, OceanJacobian_0(covariance_2), _S685));
                                float4 plain_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1, dy_1);
                                float fresh_0 = plain_0.z;
                                float2 spread_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S668 * 2.0f, dy_1 + _S670 * 2.0f).xy;
                                float old_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S668 * 6.0f, dy_1 + _S670 * 6.0f).w;
                                float _S688 = plain_0.x - fresh_0;
                                float _S689 = 1.0f - _S657;
                                float wake_0 = fresh_0 + _S688 * _S689;
                                float _S690 = _S680 * (1.0f - (1.0f - (front_0 + 0.69999998807907104f * (whitecap_0 - front_0))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_0));
                                float _S691 = spread_1.y;
                                float _S692 = _S680 * saturate(0.30000001192092896f * wake_0 + _S689 * (_S691 + old_0));
                                float _S693 = _S680 * saturate(_S657 * (_S688 + _S691 + old_0));
                                float _S694 = _S680 * max(whitecap_0, fresh_0);
                                float _S695 = spread_1.x;
                                if(_S657 > 0.0f)
                                {
                                    dxz_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    dxz_3 = _S695;
                                }
                                float _S696 = _S680 * max(whitecap_0 * whitecap_0, dxz_3 * dxz_3);
                                dxz_3 = _S690;
                                dense_1 = _S692;
                                lace_1 = _S693;
                                streaks_1 = _S694;
                                newest_0 = _S696;
                            }
                            else
                            {
                                dxz_3 = 0.0f;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                            }
                            float _S697 = dxz_3;
                            float _S698 = dense_1;
                            float _S699 = lace_1;
                            float _S700 = streaks_1;
                            float _S701 = newest_0;
                            slopes_3 = _S678;
                            dxz_3 = _S679;
                            covariance_2 = covariance_3;
                            slopesAcross_0 = _S681;
                            dense_1 = _S697;
                            lace_1 = _S698;
                            streaks_1 = _S699;
                            newest_0 = _S700;
                            bubbles_1 = _S701;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S702 = _S622;
                            if((_S622[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S703 = _S660 + _S665.offsets_0[1U];
                            OceanPixelCopy_0 copy_2 = OceanPixelCopyAt_0(_S658, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S703, dx_1, dy_1, _S663, _S664);
                            float4 _S704 = _S702[1U] * copy_2.slopes_0;
                            float tileDxz_1;
                            float4 _S705 = OceanTileSlopes_0(copy_2.displacement_0.xyz, float2(_S665.gradientsX_0[1U], _S665.gradientsZ_0[1U]), tileDxz_1);
                            float4 slopes_4 = slopes_3 + (_S704 + _S705);
                            float dxz_4 = dxz_3 + (_S702[1U] * copy_2.dxz_0 + tileDxz_1);
                            float _S706 = _S702[1U] * _S702[1U];
                            float3 covariance_4 = covariance_2 + _S706 * copy_2.covariance_0;
                            float4 slopesAcross_1 = slopesAcross_0 + _S702[1U] * copy_2.across_3;
                            if(!_S666)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 0U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_2 = float2(copy_2.slopes_0.z + copy_2.slopes_0.w, copy_2.displacement_0.w);
                                if(_S666)
                                {
                                    float4 longer_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S703, dx_1, dy_1);
                                    float _S707 = longer_2.x + longer_2.y;
                                    float2 _S708 = divergence_2 - float2(_S707, longer_2.w);
                                    divergence_2 = _S708;
                                    divergence_2[int(1)] = divergence_2[int(1)] - 2.0f * _S707 * _S708.x;
                                }
                                shorter_0 = shorter_0 + float2(_S702[1U] * divergence_2.x, _S706 * max(divergence_2.y - divergence_2.x * divergence_2.x, 0.0f));
                            }
                            if(_S666)
                            {
                                float2 at_13 = raggedTexels_0 / _S649.cascadeSizes_0[0U] + _S665.offsets_0[1U];
                                bool _S709 = 0U == _S659;
                                if(_S709)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S673, _S674);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S673, _S674).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S673, _S674).w, gSetGlobalTextures_gTextures_0[_S658].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S673, _S674).w);
                                }
                                float divergence_3 = blurred_0.x + blurred_0.y;
                                float _S710 = max(blurred_0.w - divergence_3 * divergence_3, 0.0f);
                                float _S711 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_1 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S710);
                                if(_S709)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13 + _S672, _S673, _S674).xyz;
                                }
                                else
                                {
                                    float2 _S712 = at_13 + _S672;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S712, _S673, _S674).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S712, _S673, _S674).w);
                                }
                                float front_1 = whitecap_1 * (1.0f - OceanWhitecaps_0(_S711, OceanJacobian_0(beyond_1), _S710));
                                float4 plain_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1, dy_1);
                                float fresh_1 = plain_1.z;
                                float2 spread_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S668 * 2.0f, dy_1 + _S670 * 2.0f).xy;
                                float old_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S668 * 6.0f, dy_1 + _S670 * 6.0f).w;
                                float _S713 = plain_1.x - fresh_1;
                                float _S714 = 1.0f - _S657;
                                float wake_1 = fresh_1 + _S713 * _S714;
                                float dense_2 = dense_1 + _S706 * (1.0f - (1.0f - (front_1 + 0.69999998807907104f * (whitecap_1 - front_1))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_1));
                                float _S715 = spread_2.y;
                                float lace_2 = lace_1 + _S706 * saturate(0.30000001192092896f * wake_1 + _S714 * (_S715 + old_1));
                                float streaks_2 = streaks_1 + _S706 * saturate(_S657 * (_S713 + _S715 + old_1));
                                float newest_1 = newest_0 + _S706 * max(whitecap_1, fresh_1);
                                float _S716 = spread_2.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S716;
                                }
                                float bubbles_2 = bubbles_1 + _S706 * max(whitecap_1 * whitecap_1, under_3 * under_3);
                                dense_1 = dense_2;
                                lace_1 = lace_2;
                                streaks_1 = streaks_2;
                                newest_0 = newest_1;
                                bubbles_1 = bubbles_2;
                            }
                            slopes_3 = slopes_4;
                            dxz_3 = dxz_4;
                            covariance_2 = covariance_4;
                            slopesAcross_0 = slopesAcross_1;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S717 = _S622;
                            if((_S622[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S718 = _S660 + _S665.offsets_0[2U];
                            OceanPixelCopy_0 copy_3 = OceanPixelCopyAt_0(_S658, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S718, dx_1, dy_1, _S663, _S664);
                            float4 _S719 = _S717[2U] * copy_3.slopes_0;
                            float tileDxz_2;
                            float4 _S720 = OceanTileSlopes_0(copy_3.displacement_0.xyz, float2(_S665.gradientsX_0[2U], _S665.gradientsZ_0[2U]), tileDxz_2);
                            float4 slopes_5 = slopes_3 + (_S719 + _S720);
                            float dxz_5 = dxz_3 + (_S717[2U] * copy_3.dxz_0 + tileDxz_2);
                            float _S721 = _S717[2U] * _S717[2U];
                            float3 covariance_5 = covariance_2 + _S721 * copy_3.covariance_0;
                            float4 slopesAcross_2 = slopesAcross_0 + _S717[2U] * copy_3.across_3;
                            if(!_S666)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 0U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_4 = float2(copy_3.slopes_0.z + copy_3.slopes_0.w, copy_3.displacement_0.w);
                                if(_S666)
                                {
                                    float4 longer_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S718, dx_1, dy_1);
                                    float _S722 = longer_3.x + longer_3.y;
                                    float2 _S723 = divergence_4 - float2(_S722, longer_3.w);
                                    divergence_4 = _S723;
                                    divergence_4[int(1)] = divergence_4[int(1)] - 2.0f * _S722 * _S723.x;
                                }
                                shorter_0 = shorter_0 + float2(_S717[2U] * divergence_4.x, _S721 * max(divergence_4.y - divergence_4.x * divergence_4.x, 0.0f));
                            }
                            if(_S666)
                            {
                                float2 at_14 = raggedTexels_0 / _S649.cascadeSizes_0[0U] + _S665.offsets_0[2U];
                                bool _S724 = 0U == _S659;
                                if(_S724)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S673, _S674);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S673, _S674).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S673, _S674).w, gSetGlobalTextures_gTextures_0[_S658].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S673, _S674).w);
                                }
                                float divergence_5 = blurred_0.x + blurred_0.y;
                                float _S725 = max(blurred_0.w - divergence_5 * divergence_5, 0.0f);
                                float _S726 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_2 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S725);
                                if(_S724)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14 + _S672, _S673, _S674).xyz;
                                }
                                else
                                {
                                    float2 _S727 = at_14 + _S672;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S727, _S673, _S674).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S727, _S673, _S674).w);
                                }
                                float front_2 = whitecap_2 * (1.0f - OceanWhitecaps_0(_S726, OceanJacobian_0(beyond_1), _S725));
                                float4 plain_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1, dy_1);
                                float fresh_2 = plain_2.z;
                                float2 spread_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S668 * 2.0f, dy_1 + _S670 * 2.0f).xy;
                                float old_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S668 * 6.0f, dy_1 + _S670 * 6.0f).w;
                                float _S728 = plain_2.x - fresh_2;
                                float _S729 = 1.0f - _S657;
                                float wake_2 = fresh_2 + _S728 * _S729;
                                float dense_3 = dense_1 + _S721 * (1.0f - (1.0f - (front_2 + 0.69999998807907104f * (whitecap_2 - front_2))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_2));
                                float _S730 = spread_3.y;
                                float lace_3 = lace_1 + _S721 * saturate(0.30000001192092896f * wake_2 + _S729 * (_S730 + old_2));
                                float streaks_3 = streaks_1 + _S721 * saturate(_S657 * (_S728 + _S730 + old_2));
                                float newest_2 = newest_0 + _S721 * max(whitecap_2, fresh_2);
                                float _S731 = spread_3.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S731;
                                }
                                float bubbles_3 = bubbles_1 + _S721 * max(whitecap_2 * whitecap_2, under_3 * under_3);
                                dense_1 = dense_3;
                                lace_1 = lace_3;
                                streaks_1 = streaks_3;
                                newest_0 = newest_2;
                                bubbles_1 = bubbles_3;
                            }
                            slopes_3 = slopes_5;
                            dxz_3 = dxz_5;
                            covariance_2 = covariance_5;
                            slopesAcross_0 = slopesAcross_2;
                            break;
                        }
                        break;
                    }
                    break;
                }
                _S624 = 1.0f - dense_1;
                _S625 = 1.0f - lace_1;
                _S626 = 1.0f - streaks_1;
                _S627 = 1.0f - newest_0;
                _S628 = 1.0f - bubbles_1;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S732 = _S614;
                float2 _S733 = place_6 / _S614[1U];
                float2 dx_2 = _S615 / _S614[1U];
                float2 dy_2 = _S616 / _S614[1U];
                float wide_2 = sqrt(max(dot(dx_2, dx_2), dot(dy_2, dy_2))) * 256.0f;
                float _S734 = saturate(wide_2 - 1.0f);
                float _S735 = saturate(2.0f - 2.0f * wide_2);
                OceanTiles_0 _S736 = OceanTilesAt_0(place_6, 1U, _S614[1U]);
                bool _S737 = OceanBreaks_0(frameIndex_4, int(0), 1U);
                float2 acrossStill_1 = _S618 / 256.0f;
                float2 _S738 = acrossStill_1 / _S620;
                float4 _S739 = _S621;
                float2 _S740 = wind_2 * (0.62831854820251465f * _S621[1U] * _S621[1U] / (9.8100004196166992f * _S614[1U]));
                if(_S737)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S732[1U] / 256.0f, 1U) - wind_2 * (_S647[int(0)].breakLead_0 * _S739[1U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S741 = dx_2 * max(1.0f, 0.00390625f / max(length(dx_2), 9.999999960041972e-13f));
                float2 _S742 = dy_2 * max(1.0f, 0.00390625f / max(length(dy_2), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S629 = _S736.weights_0;
                            if((_S736.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S743 = _S658 + 1U;
                            float2 _S744 = _S733 + _S736.offsets_0[0U];
                            OceanPixelCopy_0 copy_4 = OceanPixelCopyAt_0(_S743, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S744, dx_2, dy_2, _S734, _S735);
                            float4 _S745 = _S736.weights_0[0U] * copy_4.slopes_0;
                            float tileDxz_3;
                            float4 _S746 = OceanTileSlopes_0(copy_4.displacement_0.xyz, float2(_S736.gradientsX_0[0U], _S736.gradientsZ_0[0U]), tileDxz_3);
                            float4 slopes_6 = slopes_3 + (_S745 + _S746);
                            float dxz_6 = dxz_3 + (_S736.weights_0[0U] * copy_4.dxz_0 + tileDxz_3);
                            float _S747 = _S736.weights_0[0U] * _S736.weights_0[0U];
                            float3 covariance_6 = covariance_2 + _S747 * copy_4.covariance_0;
                            float4 slopesAcross_3 = slopesAcross_0 + _S736.weights_0[0U] * copy_4.across_3;
                            if(!_S737)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 1U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_6 = float2(copy_4.slopes_0.z + copy_4.slopes_0.w, copy_4.displacement_0.w);
                                if(_S737)
                                {
                                    float4 longer_4 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S744, dx_2, dy_2);
                                    float _S748 = longer_4.x + longer_4.y;
                                    float2 _S749 = divergence_6 - float2(_S748, longer_4.w);
                                    divergence_6 = _S749;
                                    divergence_6[int(1)] = divergence_6[int(1)] - 2.0f * _S748 * _S749.x;
                                }
                                shorter_0 = shorter_0 + float2(_S736.weights_0[0U] * divergence_6.x, _S747 * max(divergence_6.y - divergence_6.x * divergence_6.x, 0.0f));
                            }
                            if(_S737)
                            {
                                float2 at_15 = raggedTexels_0 / _S732[1U] + _S736.offsets_0[0U];
                                bool _S750 = 1U == _S659;
                                if(_S750)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S741, _S742);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S741, _S742).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S741, _S742).w, gSetGlobalTextures_gTextures_0[_S743].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S741, _S742).w);
                                }
                                float divergence_7 = blurred_0.x + blurred_0.y;
                                float _S751 = max(blurred_0.w - divergence_7 * divergence_7, 0.0f);
                                float _S752 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_3 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S751);
                                if(_S750)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15 + _S740, _S741, _S742).xyz;
                                }
                                else
                                {
                                    float2 _S753 = at_15 + _S740;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S753, _S741, _S742).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S753, _S741, _S742).w);
                                }
                                float front_3 = whitecap_3 * (1.0f - OceanWhitecaps_0(_S752, OceanJacobian_0(beyond_1), _S751));
                                float4 plain_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2, dy_2);
                                float fresh_3 = plain_3.z;
                                float2 spread_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S619 * 2.0f, dy_2 + _S738 * 2.0f).xy;
                                float old_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S619 * 6.0f, dy_2 + _S738 * 6.0f).w;
                                float _S754 = plain_3.x - fresh_3;
                                float _S755 = 1.0f - _S657;
                                float wake_3 = fresh_3 + _S754 * _S755;
                                float _S756 = _S747 * (1.0f - (1.0f - (front_3 + 0.69999998807907104f * (whitecap_3 - front_3))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_3));
                                float _S757 = spread_4.y;
                                float _S758 = _S747 * saturate(0.30000001192092896f * wake_3 + _S755 * (_S757 + old_3));
                                float _S759 = _S747 * saturate(_S657 * (_S754 + _S757 + old_3));
                                float _S760 = _S747 * max(whitecap_3, fresh_3);
                                float _S761 = spread_4.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S617 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S761;
                                }
                                float _S762 = _S747 * max(whitecap_3 * whitecap_3, under_3 * under_3);
                                dense_1 = _S756;
                                lace_1 = _S758;
                                streaks_1 = _S759;
                                newest_0 = _S760;
                                bubbles_1 = _S762;
                            }
                            else
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                            }
                            slopes_3 = slopes_6;
                            dxz_3 = dxz_6;
                            covariance_2 = covariance_6;
                            slopesAcross_0 = slopesAcross_3;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S763 = _S629;
                            if((_S629[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S764 = _S658 + 1U;
                            float2 _S765 = _S733 + _S736.offsets_0[1U];
                            OceanPixelCopy_0 copy_5 = OceanPixelCopyAt_0(_S764, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S765, dx_2, dy_2, _S734, _S735);
                            float4 _S766 = _S763[1U] * copy_5.slopes_0;
                            float tileDxz_4;
                            float4 _S767 = OceanTileSlopes_0(copy_5.displacement_0.xyz, float2(_S736.gradientsX_0[1U], _S736.gradientsZ_0[1U]), tileDxz_4);
                            float4 slopes_7 = slopes_3 + (_S766 + _S767);
                            float dxz_7 = dxz_3 + (_S763[1U] * copy_5.dxz_0 + tileDxz_4);
                            float _S768 = _S763[1U] * _S763[1U];
                            float3 covariance_7 = covariance_2 + _S768 * copy_5.covariance_0;
                            float4 slopesAcross_4 = slopesAcross_0 + _S763[1U] * copy_5.across_3;
                            if(!_S737)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 1U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_8 = float2(copy_5.slopes_0.z + copy_5.slopes_0.w, copy_5.displacement_0.w);
                                if(_S737)
                                {
                                    float4 longer_5 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S765, dx_2, dy_2);
                                    float _S769 = longer_5.x + longer_5.y;
                                    float2 _S770 = divergence_8 - float2(_S769, longer_5.w);
                                    divergence_8 = _S770;
                                    divergence_8[int(1)] = divergence_8[int(1)] - 2.0f * _S769 * _S770.x;
                                }
                                shorter_0 = shorter_0 + float2(_S763[1U] * divergence_8.x, _S768 * max(divergence_8.y - divergence_8.x * divergence_8.x, 0.0f));
                            }
                            if(_S737)
                            {
                                float2 at_16 = raggedTexels_0 / _S732[1U] + _S736.offsets_0[1U];
                                bool _S771 = 1U == _S659;
                                if(_S771)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S741, _S742);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S741, _S742).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S741, _S742).w, gSetGlobalTextures_gTextures_0[_S764].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S741, _S742).w);
                                }
                                float divergence_9 = blurred_0.x + blurred_0.y;
                                float _S772 = max(blurred_0.w - divergence_9 * divergence_9, 0.0f);
                                float _S773 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_4 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S772);
                                if(_S771)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16 + _S740, _S741, _S742).xyz;
                                }
                                else
                                {
                                    float2 _S774 = at_16 + _S740;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S774, _S741, _S742).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S774, _S741, _S742).w);
                                }
                                float front_4 = whitecap_4 * (1.0f - OceanWhitecaps_0(_S773, OceanJacobian_0(beyond_1), _S772));
                                float4 plain_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2, dy_2);
                                float fresh_4 = plain_4.z;
                                float2 spread_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S619 * 2.0f, dy_2 + _S738 * 2.0f).xy;
                                float old_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S619 * 6.0f, dy_2 + _S738 * 6.0f).w;
                                float _S775 = plain_4.x - fresh_4;
                                float _S776 = 1.0f - _S657;
                                float wake_4 = fresh_4 + _S775 * _S776;
                                float dense_4 = dense_1 + _S768 * (1.0f - (1.0f - (front_4 + 0.69999998807907104f * (whitecap_4 - front_4))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_4));
                                float _S777 = spread_5.y;
                                float lace_4 = lace_1 + _S768 * saturate(0.30000001192092896f * wake_4 + _S776 * (_S777 + old_4));
                                float streaks_4 = streaks_1 + _S768 * saturate(_S657 * (_S775 + _S777 + old_4));
                                float newest_3 = newest_0 + _S768 * max(whitecap_4, fresh_4);
                                float _S778 = spread_5.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S617 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S778;
                                }
                                float bubbles_4 = bubbles_1 + _S768 * max(whitecap_4 * whitecap_4, under_3 * under_3);
                                dense_1 = dense_4;
                                lace_1 = lace_4;
                                streaks_1 = streaks_4;
                                newest_0 = newest_3;
                                bubbles_1 = bubbles_4;
                            }
                            slopes_3 = slopes_7;
                            dxz_3 = dxz_7;
                            covariance_2 = covariance_7;
                            slopesAcross_0 = slopesAcross_4;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S779 = _S629;
                            if((_S629[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S780 = _S658 + 1U;
                            float2 _S781 = _S733 + _S736.offsets_0[2U];
                            OceanPixelCopy_0 copy_6 = OceanPixelCopyAt_0(_S780, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S781, dx_2, dy_2, _S734, _S735);
                            float4 _S782 = _S779[2U] * copy_6.slopes_0;
                            float tileDxz_5;
                            float4 _S783 = OceanTileSlopes_0(copy_6.displacement_0.xyz, float2(_S736.gradientsX_0[2U], _S736.gradientsZ_0[2U]), tileDxz_5);
                            float4 slopes_8 = slopes_3 + (_S782 + _S783);
                            float dxz_8 = dxz_3 + (_S779[2U] * copy_6.dxz_0 + tileDxz_5);
                            float _S784 = _S779[2U] * _S779[2U];
                            float3 covariance_8 = covariance_2 + _S784 * copy_6.covariance_0;
                            float4 slopesAcross_5 = slopesAcross_0 + _S779[2U] * copy_6.across_3;
                            if(!_S737)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 1U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_10 = float2(copy_6.slopes_0.z + copy_6.slopes_0.w, copy_6.displacement_0.w);
                                if(_S737)
                                {
                                    float4 longer_6 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S781, dx_2, dy_2);
                                    float _S785 = longer_6.x + longer_6.y;
                                    float2 _S786 = divergence_10 - float2(_S785, longer_6.w);
                                    divergence_10 = _S786;
                                    divergence_10[int(1)] = divergence_10[int(1)] - 2.0f * _S785 * _S786.x;
                                }
                                shorter_0 = shorter_0 + float2(_S779[2U] * divergence_10.x, _S784 * max(divergence_10.y - divergence_10.x * divergence_10.x, 0.0f));
                            }
                            if(_S737)
                            {
                                float2 at_17 = raggedTexels_0 / _S732[1U] + _S736.offsets_0[2U];
                                bool _S787 = 1U == _S659;
                                if(_S787)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S741, _S742);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S741, _S742).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S741, _S742).w, gSetGlobalTextures_gTextures_0[_S780].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S741, _S742).w);
                                }
                                float divergence_11 = blurred_0.x + blurred_0.y;
                                float _S788 = max(blurred_0.w - divergence_11 * divergence_11, 0.0f);
                                float _S789 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_5 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S788);
                                if(_S787)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17 + _S740, _S741, _S742).xyz;
                                }
                                else
                                {
                                    float2 _S790 = at_17 + _S740;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S790, _S741, _S742).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S790, _S741, _S742).w);
                                }
                                float front_5 = whitecap_5 * (1.0f - OceanWhitecaps_0(_S789, OceanJacobian_0(beyond_1), _S788));
                                float4 plain_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2, dy_2);
                                float fresh_5 = plain_5.z;
                                float2 spread_6 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S619 * 2.0f, dy_2 + _S738 * 2.0f).xy;
                                float old_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S619 * 6.0f, dy_2 + _S738 * 6.0f).w;
                                float _S791 = plain_5.x - fresh_5;
                                float _S792 = 1.0f - _S657;
                                float wake_5 = fresh_5 + _S791 * _S792;
                                float dense_5 = dense_1 + _S784 * (1.0f - (1.0f - (front_5 + 0.69999998807907104f * (whitecap_5 - front_5))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_5));
                                float _S793 = spread_6.y;
                                float lace_5 = lace_1 + _S784 * saturate(0.30000001192092896f * wake_5 + _S792 * (_S793 + old_5));
                                float streaks_5 = streaks_1 + _S784 * saturate(_S657 * (_S791 + _S793 + old_5));
                                float newest_4 = newest_0 + _S784 * max(whitecap_5, fresh_5);
                                float _S794 = spread_6.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S617 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S794;
                                }
                                float bubbles_5 = bubbles_1 + _S784 * max(whitecap_5 * whitecap_5, under_3 * under_3);
                                dense_1 = dense_5;
                                lace_1 = lace_5;
                                streaks_1 = streaks_5;
                                newest_0 = newest_4;
                                bubbles_1 = bubbles_5;
                            }
                            slopes_3 = slopes_8;
                            dxz_3 = dxz_8;
                            covariance_2 = covariance_8;
                            slopesAcross_0 = slopesAcross_5;
                            break;
                        }
                        break;
                    }
                    break;
                }
                _S630 = _S624 * (1.0f - dense_1);
                _S631 = _S625 * (1.0f - lace_1);
                _S632 = _S626 * (1.0f - streaks_1);
                _S633 = _S627 * (1.0f - newest_0);
                _S634 = _S628 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S795 = _S614;
                float2 _S796 = place_6 / _S614[2U];
                float2 dx_3 = _S615 / _S614[2U];
                float2 dy_3 = _S616 / _S614[2U];
                float wide_3 = sqrt(max(dot(dx_3, dx_3), dot(dy_3, dy_3))) * 256.0f;
                float _S797 = saturate(wide_3 - 1.0f);
                float _S798 = saturate(2.0f - 2.0f * wide_3);
                OceanTiles_0 _S799 = OceanTilesAt_0(place_6, 2U, _S614[2U]);
                bool _S800 = OceanBreaks_0(frameIndex_4, int(0), 2U);
                float2 acrossStill_2 = _S618 / 256.0f;
                float2 _S801 = acrossStill_2 / _S620;
                float4 _S802 = _S621;
                float2 _S803 = wind_2 * (0.62831854820251465f * _S621[2U] * _S621[2U] / (9.8100004196166992f * _S614[2U]));
                if(_S800)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S795[2U] / 256.0f, 2U) - wind_2 * (_S647[int(0)].breakLead_0 * _S802[2U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S804 = dx_3 * max(1.0f, 0.00390625f / max(length(dx_3), 9.999999960041972e-13f));
                float2 _S805 = dy_3 * max(1.0f, 0.00390625f / max(length(dy_3), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S635 = _S799.weights_0;
                            if((_S799.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S806 = _S658 + 2U;
                            float2 _S807 = _S796 + _S799.offsets_0[0U];
                            OceanPixelCopy_0 copy_7 = OceanPixelCopyAt_0(_S806, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S807, dx_3, dy_3, _S797, _S798);
                            float4 _S808 = _S799.weights_0[0U] * copy_7.slopes_0;
                            float tileDxz_6;
                            float4 _S809 = OceanTileSlopes_0(copy_7.displacement_0.xyz, float2(_S799.gradientsX_0[0U], _S799.gradientsZ_0[0U]), tileDxz_6);
                            float4 slopes_9 = slopes_3 + (_S808 + _S809);
                            float dxz_9 = dxz_3 + (_S799.weights_0[0U] * copy_7.dxz_0 + tileDxz_6);
                            float _S810 = _S799.weights_0[0U] * _S799.weights_0[0U];
                            float3 covariance_9 = covariance_2 + _S810 * copy_7.covariance_0;
                            float4 slopesAcross_6 = slopesAcross_0 + _S799.weights_0[0U] * copy_7.across_3;
                            if(!_S800)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 2U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_12 = float2(copy_7.slopes_0.z + copy_7.slopes_0.w, copy_7.displacement_0.w);
                                if(_S800)
                                {
                                    float4 longer_7 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S807, dx_3, dy_3);
                                    float _S811 = longer_7.x + longer_7.y;
                                    float2 _S812 = divergence_12 - float2(_S811, longer_7.w);
                                    divergence_12 = _S812;
                                    divergence_12[int(1)] = divergence_12[int(1)] - 2.0f * _S811 * _S812.x;
                                }
                                shorter_0 = shorter_0 + float2(_S799.weights_0[0U] * divergence_12.x, _S810 * max(divergence_12.y - divergence_12.x * divergence_12.x, 0.0f));
                            }
                            if(_S800)
                            {
                                float2 at_18 = raggedTexels_0 / _S795[2U] + _S799.offsets_0[0U];
                                bool _S813 = 2U == _S659;
                                if(_S813)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S804, _S805);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S804, _S805).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S804, _S805).w, gSetGlobalTextures_gTextures_0[_S806].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S804, _S805).w);
                                }
                                float divergence_13 = blurred_0.x + blurred_0.y;
                                float _S814 = max(blurred_0.w - divergence_13 * divergence_13, 0.0f);
                                float _S815 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_6 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S814);
                                if(_S813)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18 + _S803, _S804, _S805).xyz;
                                }
                                else
                                {
                                    float2 _S816 = at_18 + _S803;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S816, _S804, _S805).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S816, _S804, _S805).w);
                                }
                                float front_6 = whitecap_6 * (1.0f - OceanWhitecaps_0(_S815, OceanJacobian_0(beyond_1), _S814));
                                float4 plain_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3, dy_3);
                                float fresh_6 = plain_6.z;
                                float2 spread_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S619 * 2.0f, dy_3 + _S801 * 2.0f).xy;
                                float old_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S619 * 6.0f, dy_3 + _S801 * 6.0f).w;
                                float _S817 = plain_6.x - fresh_6;
                                float _S818 = 1.0f - _S657;
                                float wake_6 = fresh_6 + _S817 * _S818;
                                float _S819 = _S810 * (1.0f - (1.0f - (front_6 + 0.69999998807907104f * (whitecap_6 - front_6))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_6));
                                float _S820 = spread_7.y;
                                float _S821 = _S810 * saturate(0.30000001192092896f * wake_6 + _S818 * (_S820 + old_6));
                                float _S822 = _S810 * saturate(_S657 * (_S817 + _S820 + old_6));
                                float _S823 = _S810 * max(whitecap_6, fresh_6);
                                float _S824 = spread_7.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S617 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S824;
                                }
                                float _S825 = _S810 * max(whitecap_6 * whitecap_6, under_3 * under_3);
                                dense_1 = _S819;
                                lace_1 = _S821;
                                streaks_1 = _S822;
                                newest_0 = _S823;
                                bubbles_1 = _S825;
                            }
                            else
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                            }
                            slopes_3 = slopes_9;
                            dxz_3 = dxz_9;
                            covariance_2 = covariance_9;
                            slopesAcross_0 = slopesAcross_6;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S826 = _S635;
                            if((_S635[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S827 = _S658 + 2U;
                            float2 _S828 = _S796 + _S799.offsets_0[1U];
                            OceanPixelCopy_0 copy_8 = OceanPixelCopyAt_0(_S827, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S828, dx_3, dy_3, _S797, _S798);
                            float4 _S829 = _S826[1U] * copy_8.slopes_0;
                            float tileDxz_7;
                            float4 _S830 = OceanTileSlopes_0(copy_8.displacement_0.xyz, float2(_S799.gradientsX_0[1U], _S799.gradientsZ_0[1U]), tileDxz_7);
                            float4 slopes_10 = slopes_3 + (_S829 + _S830);
                            float dxz_10 = dxz_3 + (_S826[1U] * copy_8.dxz_0 + tileDxz_7);
                            float _S831 = _S826[1U] * _S826[1U];
                            float3 covariance_10 = covariance_2 + _S831 * copy_8.covariance_0;
                            float4 slopesAcross_7 = slopesAcross_0 + _S826[1U] * copy_8.across_3;
                            if(!_S800)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 2U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_14 = float2(copy_8.slopes_0.z + copy_8.slopes_0.w, copy_8.displacement_0.w);
                                if(_S800)
                                {
                                    float4 longer_8 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S828, dx_3, dy_3);
                                    float _S832 = longer_8.x + longer_8.y;
                                    float2 _S833 = divergence_14 - float2(_S832, longer_8.w);
                                    divergence_14 = _S833;
                                    divergence_14[int(1)] = divergence_14[int(1)] - 2.0f * _S832 * _S833.x;
                                }
                                shorter_0 = shorter_0 + float2(_S826[1U] * divergence_14.x, _S831 * max(divergence_14.y - divergence_14.x * divergence_14.x, 0.0f));
                            }
                            if(_S800)
                            {
                                float2 at_19 = raggedTexels_0 / _S795[2U] + _S799.offsets_0[1U];
                                bool _S834 = 2U == _S659;
                                if(_S834)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S804, _S805);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S804, _S805).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S804, _S805).w, gSetGlobalTextures_gTextures_0[_S827].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S804, _S805).w);
                                }
                                float divergence_15 = blurred_0.x + blurred_0.y;
                                float _S835 = max(blurred_0.w - divergence_15 * divergence_15, 0.0f);
                                float _S836 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_7 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S835);
                                if(_S834)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19 + _S803, _S804, _S805).xyz;
                                }
                                else
                                {
                                    float2 _S837 = at_19 + _S803;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S837, _S804, _S805).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S837, _S804, _S805).w);
                                }
                                float front_7 = whitecap_7 * (1.0f - OceanWhitecaps_0(_S836, OceanJacobian_0(beyond_1), _S835));
                                float4 plain_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3, dy_3);
                                float fresh_7 = plain_7.z;
                                float2 spread_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S619 * 2.0f, dy_3 + _S801 * 2.0f).xy;
                                float old_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S619 * 6.0f, dy_3 + _S801 * 6.0f).w;
                                float _S838 = plain_7.x - fresh_7;
                                float _S839 = 1.0f - _S657;
                                float wake_7 = fresh_7 + _S838 * _S839;
                                float dense_6 = dense_1 + _S831 * (1.0f - (1.0f - (front_7 + 0.69999998807907104f * (whitecap_7 - front_7))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_7));
                                float _S840 = spread_8.y;
                                float lace_6 = lace_1 + _S831 * saturate(0.30000001192092896f * wake_7 + _S839 * (_S840 + old_7));
                                float streaks_6 = streaks_1 + _S831 * saturate(_S657 * (_S838 + _S840 + old_7));
                                float newest_5 = newest_0 + _S831 * max(whitecap_7, fresh_7);
                                float _S841 = spread_8.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S617 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S841;
                                }
                                float bubbles_6 = bubbles_1 + _S831 * max(whitecap_7 * whitecap_7, under_3 * under_3);
                                dense_1 = dense_6;
                                lace_1 = lace_6;
                                streaks_1 = streaks_6;
                                newest_0 = newest_5;
                                bubbles_1 = bubbles_6;
                            }
                            slopes_3 = slopes_10;
                            dxz_3 = dxz_10;
                            covariance_2 = covariance_10;
                            slopesAcross_0 = slopesAcross_7;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S842 = _S635;
                            if((_S635[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S843 = _S658 + 2U;
                            float2 _S844 = _S796 + _S799.offsets_0[2U];
                            OceanPixelCopy_0 copy_9 = OceanPixelCopyAt_0(_S843, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S844, dx_3, dy_3, _S797, _S798);
                            float4 _S845 = _S842[2U] * copy_9.slopes_0;
                            float tileDxz_8;
                            float4 _S846 = OceanTileSlopes_0(copy_9.displacement_0.xyz, float2(_S799.gradientsX_0[2U], _S799.gradientsZ_0[2U]), tileDxz_8);
                            float4 slopes_11 = slopes_3 + (_S845 + _S846);
                            float dxz_11 = dxz_3 + (_S842[2U] * copy_9.dxz_0 + tileDxz_8);
                            float _S847 = _S842[2U] * _S842[2U];
                            float3 covariance_11 = covariance_2 + _S847 * copy_9.covariance_0;
                            float4 slopesAcross_8 = slopesAcross_0 + _S842[2U] * copy_9.across_3;
                            if(!_S800)
                            {
                                _S623 = true;
                            }
                            else
                            {
                                _S623 = 2U == _S659;
                            }
                            if(_S623)
                            {
                                float2 divergence_16 = float2(copy_9.slopes_0.z + copy_9.slopes_0.w, copy_9.displacement_0.w);
                                if(_S800)
                                {
                                    float4 longer_9 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S844, dx_3, dy_3);
                                    float _S848 = longer_9.x + longer_9.y;
                                    float2 _S849 = divergence_16 - float2(_S848, longer_9.w);
                                    divergence_16 = _S849;
                                    divergence_16[int(1)] = divergence_16[int(1)] - 2.0f * _S848 * _S849.x;
                                }
                                shorter_0 = shorter_0 + float2(_S842[2U] * divergence_16.x, _S847 * max(divergence_16.y - divergence_16.x * divergence_16.x, 0.0f));
                            }
                            if(_S800)
                            {
                                float2 at_20 = raggedTexels_0 / _S795[2U] + _S799.offsets_0[2U];
                                bool _S850 = 2U == _S659;
                                if(_S850)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S804, _S805);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S804, _S805).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S804, _S805).w, gSetGlobalTextures_gTextures_0[_S843].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S804, _S805).w);
                                }
                                float divergence_17 = blurred_0.x + blurred_0.y;
                                float _S851 = max(blurred_0.w - divergence_17 * divergence_17, 0.0f);
                                float _S852 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_8 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S851);
                                if(_S850)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20 + _S803, _S804, _S805).xyz;
                                }
                                else
                                {
                                    float2 _S853 = at_20 + _S803;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S853, _S804, _S805).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S853, _S804, _S805).w);
                                }
                                float front_8 = whitecap_8 * (1.0f - OceanWhitecaps_0(_S852, OceanJacobian_0(beyond_1), _S851));
                                float4 plain_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3, dy_3);
                                float fresh_8 = plain_8.z;
                                float2 spread_9 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S619 * 2.0f, dy_3 + _S801 * 2.0f).xy;
                                float old_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S619 * 6.0f, dy_3 + _S801 * 6.0f).w;
                                float _S854 = plain_8.x - fresh_8;
                                float _S855 = 1.0f - _S657;
                                float wake_8 = fresh_8 + _S854 * _S855;
                                float dense_7 = dense_1 + _S847 * (1.0f - (1.0f - (front_8 + 0.69999998807907104f * (whitecap_8 - front_8))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_8));
                                float _S856 = spread_9.y;
                                float lace_7 = lace_1 + _S847 * saturate(0.30000001192092896f * wake_8 + _S855 * (_S856 + old_8));
                                float streaks_7 = streaks_1 + _S847 * saturate(_S657 * (_S854 + _S856 + old_8));
                                float newest_6 = newest_0 + _S847 * max(whitecap_8, fresh_8);
                                float _S857 = spread_9.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S617 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S857;
                                }
                                float bubbles_7 = bubbles_1 + _S847 * max(whitecap_8 * whitecap_8, under_3 * under_3);
                                dense_1 = dense_7;
                                lace_1 = lace_7;
                                streaks_1 = streaks_7;
                                newest_0 = newest_6;
                                bubbles_1 = bubbles_7;
                            }
                            slopes_3 = slopes_11;
                            dxz_3 = dxz_11;
                            covariance_2 = covariance_11;
                            slopesAcross_0 = slopesAcross_8;
                            break;
                        }
                        break;
                    }
                    break;
                }
                _S636 = _S630 * (1.0f - dense_1);
                _S637 = _S631 * (1.0f - lace_1);
                _S638 = _S632 * (1.0f - streaks_1);
                _S639 = _S633 * (1.0f - newest_0);
                _S640 = _S634 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S858 = _S614;
                float2 _S859 = place_6 / _S614[3U];
                float2 dx_4 = _S615 / _S614[3U];
                float2 dy_4 = _S616 / _S614[3U];
                float wide_4 = sqrt(max(dot(dx_4, dx_4), dot(dy_4, dy_4))) * 256.0f;
                float _S860 = saturate(wide_4 - 1.0f);
                float _S861 = saturate(2.0f - 2.0f * wide_4);
                OceanTiles_0 _S862 = OceanTilesAt_0(place_6, 3U, _S614[3U]);
                bool _S863 = OceanBreaks_0(frameIndex_4, int(0), 3U);
                float2 acrossStill_3 = _S618 / 256.0f;
                float2 _S864 = acrossStill_3 / _S620;
                float4 _S865 = _S621;
                float2 _S866 = wind_2 * (0.62831854820251465f * _S621[3U] * _S621[3U] / (9.8100004196166992f * _S614[3U]));
                if(_S863)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S858[3U] / 256.0f, 3U) - wind_2 * (_S647[int(0)].breakLead_0 * _S865[3U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S867 = dx_4 * max(1.0f, 0.00390625f / max(length(dx_4), 9.999999960041972e-13f));
                float2 _S868 = dy_4 * max(1.0f, 0.00390625f / max(length(dy_4), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S641 = _S862.weights_0;
                            if((_S862.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S869 = _S658 + 3U;
                            OceanPixelCopy_0 copy_10 = OceanPixelCopyAt_0(_S869, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S859 + _S862.offsets_0[0U], dx_4, dy_4, _S860, _S861);
                            float4 _S870 = _S862.weights_0[0U] * copy_10.slopes_0;
                            float tileDxz_9;
                            float4 _S871 = OceanTileSlopes_0(copy_10.displacement_0.xyz, float2(_S862.gradientsX_0[0U], _S862.gradientsZ_0[0U]), tileDxz_9);
                            float4 slopes_12 = slopes_3 + (_S870 + _S871);
                            float dxz_12 = dxz_3 + (_S862.weights_0[0U] * copy_10.dxz_0 + tileDxz_9);
                            float _S872 = _S862.weights_0[0U] * _S862.weights_0[0U];
                            float3 covariance_12 = covariance_2 + _S872 * copy_10.covariance_0;
                            float4 slopesAcross_9 = slopesAcross_0 + _S862.weights_0[0U] * copy_10.across_3;
                            if(_S863)
                            {
                                float2 at_21 = raggedTexels_0 / _S858[3U] + _S862.offsets_0[0U];
                                bool _S873 = 3U == _S659;
                                if(_S873)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S867, _S868);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S867, _S868).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S867, _S868).w, gSetGlobalTextures_gTextures_0[_S869].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S867, _S868).w);
                                }
                                float divergence_18 = blurred_0.x + blurred_0.y;
                                float _S874 = max(blurred_0.w - divergence_18 * divergence_18, 0.0f);
                                float _S875 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_9 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S874);
                                if(_S873)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21 + _S866, _S867, _S868).xyz;
                                }
                                else
                                {
                                    float2 _S876 = at_21 + _S866;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S876, _S867, _S868).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S876, _S867, _S868).w);
                                }
                                float front_9 = whitecap_9 * (1.0f - OceanWhitecaps_0(_S875, OceanJacobian_0(beyond_1), _S874));
                                float4 plain_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4, dy_4);
                                float fresh_9 = plain_9.z;
                                float2 spread_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S619 * 2.0f, dy_4 + _S864 * 2.0f).xy;
                                float old_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S619 * 6.0f, dy_4 + _S864 * 6.0f).w;
                                float _S877 = plain_9.x - fresh_9;
                                float _S878 = 1.0f - _S657;
                                float wake_9 = fresh_9 + _S877 * _S878;
                                float _S879 = _S872 * (1.0f - (1.0f - (front_9 + 0.69999998807907104f * (whitecap_9 - front_9))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_9));
                                float _S880 = spread_10.y;
                                float _S881 = _S872 * saturate(0.30000001192092896f * wake_9 + _S878 * (_S880 + old_9));
                                float _S882 = _S872 * saturate(_S657 * (_S877 + _S880 + old_9));
                                float _S883 = _S872 * max(whitecap_9, fresh_9);
                                float _S884 = spread_10.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S617 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S884;
                                }
                                float _S885 = _S872 * max(whitecap_9 * whitecap_9, under_3 * under_3);
                                dense_1 = _S879;
                                lace_1 = _S881;
                                streaks_1 = _S882;
                                newest_0 = _S883;
                                bubbles_1 = _S885;
                            }
                            else
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                            }
                            slopes_3 = slopes_12;
                            dxz_3 = dxz_12;
                            covariance_2 = covariance_12;
                            slopesAcross_0 = slopesAcross_9;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S886 = _S641;
                            if((_S641[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S887 = _S658 + 3U;
                            OceanPixelCopy_0 copy_11 = OceanPixelCopyAt_0(_S887, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S859 + _S862.offsets_0[1U], dx_4, dy_4, _S860, _S861);
                            float4 _S888 = _S886[1U] * copy_11.slopes_0;
                            float tileDxz_10;
                            float4 _S889 = OceanTileSlopes_0(copy_11.displacement_0.xyz, float2(_S862.gradientsX_0[1U], _S862.gradientsZ_0[1U]), tileDxz_10);
                            float4 slopes_13 = slopes_3 + (_S888 + _S889);
                            float dxz_13 = dxz_3 + (_S886[1U] * copy_11.dxz_0 + tileDxz_10);
                            float _S890 = _S886[1U] * _S886[1U];
                            float3 covariance_13 = covariance_2 + _S890 * copy_11.covariance_0;
                            float4 slopesAcross_10 = slopesAcross_0 + _S886[1U] * copy_11.across_3;
                            if(_S863)
                            {
                                float2 at_22 = raggedTexels_0 / _S858[3U] + _S862.offsets_0[1U];
                                bool _S891 = 3U == _S659;
                                if(_S891)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S867, _S868);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S867, _S868).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S867, _S868).w, gSetGlobalTextures_gTextures_0[_S887].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S867, _S868).w);
                                }
                                float divergence_19 = blurred_0.x + blurred_0.y;
                                float _S892 = max(blurred_0.w - divergence_19 * divergence_19, 0.0f);
                                float _S893 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_10 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S892);
                                if(_S891)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22 + _S866, _S867, _S868).xyz;
                                }
                                else
                                {
                                    float2 _S894 = at_22 + _S866;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S894, _S867, _S868).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S894, _S867, _S868).w);
                                }
                                float front_10 = whitecap_10 * (1.0f - OceanWhitecaps_0(_S893, OceanJacobian_0(beyond_1), _S892));
                                float4 plain_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4, dy_4);
                                float fresh_10 = plain_10.z;
                                float2 spread_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S619 * 2.0f, dy_4 + _S864 * 2.0f).xy;
                                float old_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S619 * 6.0f, dy_4 + _S864 * 6.0f).w;
                                float _S895 = plain_10.x - fresh_10;
                                float _S896 = 1.0f - _S657;
                                float wake_10 = fresh_10 + _S895 * _S896;
                                float dense_8 = dense_1 + _S890 * (1.0f - (1.0f - (front_10 + 0.69999998807907104f * (whitecap_10 - front_10))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_10));
                                float _S897 = spread_11.y;
                                float lace_8 = lace_1 + _S890 * saturate(0.30000001192092896f * wake_10 + _S896 * (_S897 + old_10));
                                float streaks_8 = streaks_1 + _S890 * saturate(_S657 * (_S895 + _S897 + old_10));
                                float newest_7 = newest_0 + _S890 * max(whitecap_10, fresh_10);
                                float _S898 = spread_11.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S617 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S898;
                                }
                                float bubbles_8 = bubbles_1 + _S890 * max(whitecap_10 * whitecap_10, under_3 * under_3);
                                dense_1 = dense_8;
                                lace_1 = lace_8;
                                streaks_1 = streaks_8;
                                newest_0 = newest_7;
                                bubbles_1 = bubbles_8;
                            }
                            slopes_3 = slopes_13;
                            dxz_3 = dxz_13;
                            covariance_2 = covariance_13;
                            slopesAcross_0 = slopesAcross_10;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S899 = _S641;
                            if((_S641[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S900 = _S658 + 3U;
                            OceanPixelCopy_0 copy_12 = OceanPixelCopyAt_0(_S900, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S859 + _S862.offsets_0[2U], dx_4, dy_4, _S860, _S861);
                            float4 _S901 = _S899[2U] * copy_12.slopes_0;
                            float tileDxz_11;
                            float4 _S902 = OceanTileSlopes_0(copy_12.displacement_0.xyz, float2(_S862.gradientsX_0[2U], _S862.gradientsZ_0[2U]), tileDxz_11);
                            float4 slopes_14 = slopes_3 + (_S901 + _S902);
                            float dxz_14 = dxz_3 + (_S899[2U] * copy_12.dxz_0 + tileDxz_11);
                            float _S903 = _S899[2U] * _S899[2U];
                            float3 covariance_14 = covariance_2 + _S903 * copy_12.covariance_0;
                            float4 slopesAcross_11 = slopesAcross_0 + _S899[2U] * copy_12.across_3;
                            if(_S863)
                            {
                                float2 at_23 = raggedTexels_0 / _S858[3U] + _S862.offsets_0[2U];
                                bool _S904 = 3U == _S659;
                                if(_S904)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S867, _S868);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S867, _S868).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S867, _S868).w, gSetGlobalTextures_gTextures_0[_S900].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S867, _S868).w);
                                }
                                float divergence_20 = blurred_0.x + blurred_0.y;
                                float _S905 = max(blurred_0.w - divergence_20 * divergence_20, 0.0f);
                                float _S906 = _S647[int(0)].whitecapThreshold_0;
                                float whitecap_11 = OceanWhitecaps_0(_S647[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S905);
                                if(_S904)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23 + _S866, _S867, _S868).xyz;
                                }
                                else
                                {
                                    float2 _S907 = at_23 + _S866;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S907, _S867, _S868).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S907, _S867, _S868).w);
                                }
                                float front_11 = whitecap_11 * (1.0f - OceanWhitecaps_0(_S906, OceanJacobian_0(beyond_1), _S905));
                                float4 plain_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4, dy_4);
                                float fresh_11 = plain_11.z;
                                float2 spread_12 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S619 * 2.0f, dy_4 + _S864 * 2.0f).xy;
                                float old_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S619 * 6.0f, dy_4 + _S864 * 6.0f).w;
                                float _S908 = plain_11.x - fresh_11;
                                float _S909 = 1.0f - _S657;
                                float wake_11 = fresh_11 + _S908 * _S909;
                                float dense_9 = dense_1 + _S903 * (1.0f - (1.0f - (front_11 + 0.69999998807907104f * (whitecap_11 - front_11))) * (1.0f - 0.69999998807907104f * saturate(_S647[int(0)].foamTrails_0) * wake_11));
                                float _S910 = spread_12.y;
                                float lace_9 = lace_1 + _S903 * saturate(0.30000001192092896f * wake_11 + _S909 * (_S910 + old_11));
                                float streaks_9 = streaks_1 + _S903 * saturate(_S657 * (_S908 + _S910 + old_11));
                                float newest_8 = newest_0 + _S903 * max(whitecap_11, fresh_11);
                                float _S911 = spread_12.x;
                                if(_S657 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S617 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S911;
                                }
                                float bubbles_9 = bubbles_1 + _S903 * max(whitecap_11 * whitecap_11, under_3 * under_3);
                                dense_1 = dense_9;
                                lace_1 = lace_9;
                                streaks_1 = streaks_9;
                                newest_0 = newest_8;
                                bubbles_1 = bubbles_9;
                            }
                            slopesAcross_0 = slopesAcross_11;
                            covariance_2 = covariance_14;
                            slopes_3 = slopes_14;
                            dxz_3 = dxz_14;
                            break;
                        }
                        break;
                    }
                    break;
                }
                _S642 = _S636 * (1.0f - dense_1);
                _S643 = _S637 * (1.0f - lace_1);
                _S644 = _S638 * (1.0f - streaks_1);
                _S645 = _S639 * (1.0f - newest_0);
                _S646 = _S640 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        break;
    }
    float2 _S912 = slopesAcross_0.xz;
    float2 _S913 = slopesAcross_0.yw;
    float3 covariance_15 = covariance_2 + float3(dot(_S912, _S912), dot(_S913, _S913), slopesAcross_0.x * slopesAcross_0.y + slopesAcross_0.z * slopesAcross_0.w) / 12.0f;
    OceanPixel_0 pixel_5;
    float _S914 = _S650.y;
    pixel_5.normal_21 = OceanSurfaceNormal_0(slopes_3, dxz_3, place_6, _S914);
    float4 lobe_0 = OceanLobe_0(covariance_15);
    pixel_5.roughness_8 = lobe_0.x;
    pixel_5.anisotropy_1 = lobe_0.y;
    pixel_5.along_4 = lobe_0.zw;
    pixel_5.foam_0 = OceanFoam_0(place_6, wind_2, 6.2831854820251465f / (_S647[int(0)].whitecapWaveNumber_0 * 8.8000001907348633f), OceanFoamGathered_0(1.0f - _S642, float3(4.0f * shorter_0.x, 16.0f * float2(shorter_0.y, _S647[int(0)].shorterDivergence_0))), saturate((1.0f - _S643) * _S647[int(0)].foamTrails_0), saturate((1.0f - _S644) * _S645 * _S647[int(0)].foamTrails_0), float2(_S647[int(0)].foamTrailBlur_0, _S647[int(0)].foamTrailCurl_0), max(length(_S615), length(_S616)), _S649.timeSteps_0, _S649.timeRest_0);
    pixel_5.bubbles_0 = 1.0f - _S646;
    pixel_5.up_0 = normalize(float3(place_6.x, _S914, place_6.y));
    pixel_5.wide_0 = sqrt(max(dot(_S615, _S615), dot(_S616, _S616)));
    return pixel_5;
}

float3 NoiseHash_0(int3 p_2)
{
    uint3 _S915 = uint3(p_2) * 1664525U + 1013904223U;
    uint3 v_6 = _S915;
    v_6[int(0)] = v_6[int(0)] + _S915.y * _S915.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    uint3 _S916 = v_6 ^ (v_6 >> 16U);
    v_6 = _S916;
    v_6[int(0)] = v_6[int(0)] + _S916.y * _S916.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    return float3(v_6 >> 8U) * 5.9604644775390625e-08f;
}

float SeabedValueNoise_0(float2 p_3, out float2 gradient_4)
{
    int2 _S917 = int2(floor(p_3));
    float2 f_2 = p_3 - float2(_S917);
    float2 u_1 = f_2 * f_2 * f_2 * (f_2 * (f_2 * 6.0f - 15.0f) + 10.0f);
    float a_3 = NoiseHash_0(int3(_S917, int(0))).x;
    float b_4 = NoiseHash_0(int3(_S917 + int2(int(1), int(0)), int(0))).x;
    float c_1 = NoiseHash_0(int3(_S917 + int2(int(0), int(1)), int(0))).x;
    float _S918 = b_4 - a_3;
    float _S919 = u_1.x;
    float _S920 = c_1 - a_3;
    float _S921 = u_1.y;
    float _S922 = a_3 - b_4 - c_1 + NoiseHash_0(int3(_S917 + int2(int(1), int(1)), int(0))).x;
    float _S923 = _S922 * _S919;
    float value_0 = a_3 + _S918 * _S919 + _S920 * _S921 + _S923 * _S921;
    gradient_4 = 2.0f * (30.0f * f_2 * f_2 * (f_2 * (f_2 - 2.0f) + 1.0f)) * float2(_S918 + _S922 * _S921, _S920 + _S923);
    return 2.0f * value_0 - 1.0f;
}

float3 SeabedNormal_0(float2 place_7)
{
    StructuredBuffer<OceanData_0 > _S924 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    OceanWaves_0 _S925 = _S924[int(0)].waves_0;
    float2 across_4;
    if((_S924[int(0)].waves_0.swell_0.z) > 0.0f)
    {
        across_4 = _S925.swell_0.xy;
    }
    else
    {
        across_4 = _S925.wind_0.xy;
    }
    float4 d_9 = FirstTexCoordDerivatives_0(place_7);
    float fade_1 = saturate(1.0f - max(length(d_9.xy), length(d_9.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) * 20.0f);
    float2 _S926 = (float2)0.0f;
    float2 slopes_15;
    if(fade_1 > 0.0f)
    {
        float2 bendGradient_0;
        float _S927 = SeabedValueNoise_0(place_7 / 0.30000001192092896f, bendGradient_0);
        slopes_15 = 0.0060000000521540642f * cos(62.831855773925781f * dot(place_7, across_4) + 2.0f * _S927) * fade_1 * (62.831855773925781f * across_4 + 6.6666665077209473f * bendGradient_0);
    }
    else
    {
        slopes_15 = _S926;
    }
    return OceanSurfaceNormal_0(float4(slopes_15, 0.0f, 0.0f), 0.0f, place_7, _S924[int(0)].surface_0.y);
}

float GroundPattern_0(float2 uv_5, float contrast_0, uint pattern_0)
{
    float4 d_10 = FirstTexCoordDerivatives_0(uv_5) * gPushConstants_0.metersPerUnit_0;
    float2 _S928 = uv_5 * gPushConstants_0.metersPerUnit_0;
    float2 width_2 = max(abs(d_10.xy), abs(d_10.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) + 9.9999997473787516e-05f;
    if(pattern_0 == 1U)
    {
        float along_5 = (_S928.y - 2.0f * abs(frac(_S928.x / 2.0f) - 0.5f)) * 0.75f;
        float across_5 = (width_2.x + width_2.y) * 0.75f;
        float _S929 = 0.5f * across_5;
        return 1.0f + contrast_0 * (abs(frac(along_5 - _S929) - 0.5f) - abs(frac(along_5 + _S929) - 0.5f)) / across_5;
    }
    float2 _S930 = 0.5f * width_2;
    float2 wave_0 = 2.0f * (abs(frac((_S928 - _S930) * 0.5f) - 0.5f) - abs(frac((_S928 + _S930) * 0.5f) - 0.5f)) / width_2;
    return 1.0f + contrast_0 * wave_0.x * wave_0.y;
}

float4 SampleView_0(TextureView_0 view_17, float2 uv_6)
{
    return gSetGlobalTextures_gTextures_0[view_17.textureId_0].SampleBias(gSetGlobalSamplers_gSamplers_0[view_17.samplerId_0], uv_6, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0);
}

float4 SampleView_1(uint viewId_1, float4 texCoord01_4)
{
    TextureView_0 view_18 = gSetMaterial_gTextureViews_0.Load(viewId_1);
    return SampleView_0(view_18, ViewTexCoord_0(view_18, texCoord01_4));
}

void CutOutFragment_0()
{
    discard;
    return;
}

float3x3 TangentFrame_0(float3 normal_22, float3 alongU_0, float handedness_0, TextureView_0 view_19)
{
    float3 alongV_0 = - cross(normal_22, alongU_0) * float(sign(handedness_0));
    float _S931 = view_19.uTransform_0.x;
    float _S932 = view_19.vTransform_0.y;
    float _S933 = view_19.uTransform_0.y;
    float _S934 = view_19.vTransform_0.x;
    float det_0 = _S931 * _S932 - _S933 * _S934;
    float3 _S935;
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_2 = float(sign(det_0));
        float3 v_7 = normalize((alongV_0 * _S931 - alongU_0 * _S933) * s_2);
        _S935 = normalize((alongU_0 * _S932 - alongV_0 * _S934) * s_2);
        alongV_1 = v_7;
    }
    else
    {
        _S935 = alongU_0;
        alongV_1 = alongV_0;
    }
    return float3x3(_S935, alongV_1, normal_22);
}

struct SurfaceDerivatives_0
{
    float3 dp1_0;
    float3 dp2_0;
    float2 duv1_0;
    float2 duv2_0;
};

SurfaceDerivatives_0 SurfaceDerivativesAt_0(float3 position_20, TextureView_0 view_20, float4 texCoord01_5)
{
    float2 uv_7 = ViewTexCoord_0(view_20, texCoord01_5);
    SurfaceDerivatives_0 result_14;
    result_14.dp1_0 = ddx(position_20);
    result_14.dp2_0 = ddy(position_20);
    result_14.duv1_0 = ddx(uv_7);
    result_14.duv2_0 = ddy(uv_7);
    return result_14;
}

float3x3 CotangentFrame_0(float3 normal_23, float3 position_21, TextureView_0 view_21, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_11 = SurfaceDerivativesAt_0(position_21, view_21, texCoord01_6);
    float3 dp2perp_0 = cross(d_11.dp2_0, normal_23);
    float3 dp1perp_0 = cross(normal_23, d_11.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_11.duv1_0.x + dp1perp_0 * d_11.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_11.duv1_0.y + dp1perp_0 * d_11.duv2_0.y;
    float handedness_1;
    if((dot(cross(d_11.dp1_0, d_11.dp2_0), normal_23)) < 0.0f)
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

float3 NormalFromMap_0(uint viewId_2, float scale_5, float3 normal_24, float4 tangent_2, float3 position_22, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);
    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {
        xy_0[int(1)] = - xy_0.y;
    }
    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_5, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S936 = tangent_2.xyz;
    float3 alongU_1 = _S936 - normal_24 * dot(normal_24, _S936);
    float _S937 = tangent_2.w;
    bool _S938;
    if((abs(_S937)) > 0.5f)
    {
        _S938 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S936, _S936));
    }
    else
    {
        _S938 = false;
    }
    if(_S938)
    {
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_24, normalize(alongU_1), _S937, normalView_1)));
    }
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_24, position_22, normalView_1, texCoord01_7)));
}

uint DebugView_0()
{
    uint _S939;
    if(Skipped_0(8U))
    {
        _S939 = 0U;
    }
    else
    {
        _S939 = gPushConstants_0.debugView_0;
    }
    return _S939;
}

float3 DebugIndexColor_0(uint index_8)
{
    uint hash_7 = index_8 * 747796405U + 2891336453U;
    uint hash_8 = ((hash_7 >> ((hash_7 >> 28U) + 4U)) ^ hash_7) * 277803737U;
    uint hash_9 = (hash_8 >> 22U) ^ hash_8;
    float3 color_10 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_9 & 255U), float((hash_9 >> 8U) & 255U), float((hash_9 >> 16U) & 255U)) / 255.0f);
    return color_10 * color_10;
}

bool DebugSurfaceValue_0(uint debugView_1, float3 baseColor_0, float3 normal_25, float3 geometryNormal_0, float roughness_9, float metallic_3, float occlusion_0, uint materialId_0, float2 texCoord_0, out float3 value_1)
{
    value_1 = (float3)0.0f;
    switch(debugView_1)
    {
    case 1U:
        {
            value_1 = baseColor_0;
            return true;
        }
    case 2U:
        {
            value_1 = pow(normal_25 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 3U:
        {
            value_1 = pow(geometryNormal_0 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 4U:
        {
            value_1 = (float3)pow(saturate(roughness_9), 2.2000000476837158f);
            return true;
        }
    case 5U:
        {
            value_1 = (float3)pow(saturate(metallic_3), 2.2000000476837158f);
            return true;
        }
    case 6U:
        {
            value_1 = (float3)pow(saturate(occlusion_0), 2.2000000476837158f);
            return true;
        }
    case 7U:
        {
            value_1 = DebugIndexColor_0(materialId_0);
            return true;
        }
    case 8U:
        {
            value_1 = pow(float3(frac(texCoord_0), 0.0f), (float3)2.2000000476837158f);
            return true;
        }
    default:
        {
            return false;
        }
    }
}

static bool gLightWaterKnown_0 = false;

static float3 gLightWaterAt_0 = (float3)0.0f;

static float gLightWaterDepth_0 = 0.0f;

float3 OceanSprayDisplacement_0(uint _S940, int _S941, float2 _S942, float _S943, uint _S944)
{
    float3 displacement_2;
    int _S945;
    float4 _S946;
    float _S947;
    float3 displacement_3;
    StructuredBuffer<OceanData_0 > _S948 = gSetModelInstances_gOceanData_0[_S940];
    uint _S949 = 126U + _S948[_S941].parity_0 * 4U;
    float3 _S950 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                if(0U >= _S944)
                {
                    _S945 = int(0);
                    break;
                }
                OceanWaves_0 _S951 = _S948[_S941].waves_0;
                float _S952 = _S943 * 256.0f;
                float _S953 = max(log2(_S952 / _S948[_S941].waves_0.cascadeSizes_0[0U]), 0.0f);
                OceanTiles_0 _S954 = OceanTilesAt_0(_S942, 0U, _S948[_S941].waves_0.cascadeSizes_0[0U]);
                if((_S954.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = _S954.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S949].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S951.cascadeSizes_0[0U] + _S954.offsets_0[0U], _S953).xyz;
                }
                else
                {
                    displacement_2 = _S950;
                }
                if((_S954.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S954.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S949].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S951.cascadeSizes_0[0U] + _S954.offsets_0[1U], _S953).xyz;
                }
                if((_S954.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S954.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S949].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S951.cascadeSizes_0[0U] + _S954.offsets_0[2U], _S953).xyz;
                }
                _S945 = int(2);
                _S946 = _S951.cascadeSizes_0;
                _S947 = _S952;
                break;
            }
            if(_S945 != int(2))
            {
                break;
            }
            _S945 = int(1);
            break;
        }
        if(_S945 != int(1))
        {
            displacement_2 = _S950;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(1U >= _S944)
                {
                    _S945 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S955 = _S946;
                float _S956 = max(log2(_S947 / _S946[1U]), 0.0f);
                OceanTiles_0 _S957 = OceanTilesAt_0(_S942, 1U, _S946[1U]);
                if((_S957.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S957.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S949 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S955[1U] + _S957.offsets_0[0U], _S956).xyz;
                }
                if((_S957.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S957.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S949 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S955[1U] + _S957.offsets_0[1U], _S956).xyz;
                }
                if((_S957.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S957.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S949 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S955[1U] + _S957.offsets_0[2U], _S956).xyz;
                }
                _S945 = int(2);
                displacement_3 = _S950;
                break;
            }
            if(_S945 != int(2))
            {
                break;
            }
            _S945 = int(1);
            break;
        }
        if(_S945 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(2U >= _S944)
                {
                    _S945 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S958 = _S946;
                float _S959 = max(log2(_S947 / _S946[2U]), 0.0f);
                OceanTiles_0 _S960 = OceanTilesAt_0(_S942, 2U, _S946[2U]);
                if((_S960.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S960.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S949 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S958[2U] + _S960.offsets_0[0U], _S959).xyz;
                }
                if((_S960.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S960.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S949 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S958[2U] + _S960.offsets_0[1U], _S959).xyz;
                }
                if((_S960.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S960.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S949 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S958[2U] + _S960.offsets_0[2U], _S959).xyz;
                }
                _S945 = int(2);
                break;
            }
            if(_S945 != int(2))
            {
                break;
            }
            _S945 = int(1);
            break;
        }
        if(_S945 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(3U >= _S944)
                {
                    _S945 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S961 = _S946;
                float _S962 = max(log2(_S947 / _S946[3U]), 0.0f);
                OceanTiles_0 _S963 = OceanTilesAt_0(_S942, 3U, _S946[3U]);
                if((_S963.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S963.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S949 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S961[3U] + _S963.offsets_0[0U], _S962).xyz;
                }
                if((_S963.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S963.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S949 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S961[3U] + _S963.offsets_0[1U], _S962).xyz;
                }
                if((_S963.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S963.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S949 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S942 / _S961[3U] + _S963.offsets_0[2U], _S962).xyz;
                }
                _S945 = int(2);
                break;
            }
            if(_S945 != int(2))
            {
                break;
            }
            _S945 = int(1);
            break;
        }
        if(_S945 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        break;
    }
    return displacement_2;
}

float OceanDepthAt_0(uint _S964, int _S965, float3 _S966, bool _S967)
{
    StructuredBuffer<OceanData_0 > _S968 = gSetModelInstances_gOceanData_0[_S964];
    float metersPerUnit_2 = gPushConstants_0.metersPerUnit_0;
    float depth_5 = (_S968[_S965].surface_0.x - _S966.y) * gPushConstants_0.metersPerUnit_0;
    bool _S969;
    if(_S967)
    {
        _S969 = (abs(depth_5)) < (_S968[_S965].seaHeight_0);
    }
    else
    {
        _S969 = false;
    }
    float depth_6;
    if(_S969)
    {
        float2 over_0 = _S966.xz * metersPerUnit_2;
        depth_6 = depth_5 + OceanSprayDisplacement_0(_S964, _S965, over_0 - OceanSprayDisplacement_0(_S964, _S965, over_0 - OceanSprayDisplacement_0(_S964, _S965, over_0, 0.0f, 2U).xz, 0.0f, 2U).xz, 0.0f, 4U).y * saturate(2.0f - 2.0f * abs(depth_5) / _S968[_S965].seaHeight_0);
    }
    else
    {
        depth_6 = depth_5;
    }
    return depth_6;
}

float LightWaterDepth_0(uint _S970, int _S971, float3 _S972)
{
    bool _S973;
    if(gLightWaterKnown_0)
    {
        _S973 = all(_S972 == gLightWaterAt_0);
    }
    else
    {
        _S973 = false;
    }
    if(_S973)
    {
        return gLightWaterDepth_0;
    }
    return OceanDepthAt_0(_S970, _S971, _S972, false);
}

float SurroundingIor_0(float3 position_23)
{
    if(Skipped_0(4096U))
    {
        return 1.0f;
    }
    uint _S974 = gPushConstants_0.frameIndex_0;
    bool _S975;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
    {
        _S975 = (LightWaterDepth_0(_S974, int(0), position_23)) > 0.0f;
    }
    else
    {
        _S975 = false;
    }
    float _S976;
    if(_S975)
    {
        _S976 = 1.3400000333786011f;
    }
    else
    {
        _S976 = 1.0f;
    }
    return _S976;
}

float IorToFresnel0_0(float transmittedIor_0, float incidentIor_0)
{
    float r_8 = (transmittedIor_0 - incidentIor_0) / (transmittedIor_0 + incidentIor_0);
    return r_8 * r_8;
}

float3 DielectricFresnel0_0(float ior_0, float outsideIor_0, float3 specularColor_1, float specular_1)
{
    return min(IorToFresnel0_0(ior_0, outsideIor_0) * specularColor_1, (float3)1.0f) * specular_1;
}

static bool gShadingTransmissive_0 = false;

bool TracedGlossyHere_0()
{
    return false;
}

float3x3 SurfaceFrame_0(float3 normal_26, float4 tangent_3, float3 position_24, float4 texCoord01_8, TextureView_0 view_22, float faceSign_1)
{
    float3 _S977 = tangent_3.xyz;
    float3 alongU_2 = _S977 - normal_26 * dot(normal_26, _S977);
    float _S978 = tangent_3.w;
    bool _S979;
    if((abs(_S978)) > 0.5f)
    {
        _S979 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S977, _S977));
    }
    else
    {
        _S979 = false;
    }
    if(_S979)
    {
        float3x3 frame_2 = TangentFrame_0(normal_26, normalize(alongU_2), _S978, view_22);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_26);
    }
    return CotangentFrame_0(faceSign_1 * normal_26, position_24, view_22, texCoord01_8);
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
    float3 _S980 = xyz_0 / 1.06850002623559703e-07f;
    xyz_0 = _S980;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S980), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S980), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S980));
}

float3 IridescenceFresnel_0(float outsideIor_1, float filmIor_0, float cosine_1, float thickness_0, float3 baseF0_0)
{
    float ior_1 = lerp(outsideIor_1, filmIor_0, smoothstep(0.0f, 0.029999999329447746f, thickness_0));
    float cosTheta2Sq_0 = 1.0f - outsideIor_1 / ior_1 * (outsideIor_1 / ior_1) * (1.0f - cosine_1 * cosine_1);
    if(cosTheta2Sq_0 < 0.0f)
    {
        return (float3)1.0f;
    }
    float cosTheta2_0 = sqrt(cosTheta2Sq_0);
    float r0_0 = IorToFresnel0_0(ior_1, outsideIor_1);
    float r12_0 = r0_0 + (1.0f - r0_0) * pow(saturate(1.0f - cosine_1), 5.0f);
    float t121_0 = 1.0f - r12_0;
    float phi12_0;
    if(ior_1 < outsideIor_1)
    {
        phi12_0 = 3.1415927410125732f;
    }
    else
    {
        phi12_0 = 0.0f;
    }
    float3 _S981 = (float3)0.0f;
    float3 _S982 = (float3)0.99989998340606689f;
    float3 baseIor_0 = Fresnel0ToIor_0(clamp(baseF0_0, _S981, _S982));
    float3 r1_0 = IorToFresnel0_1(baseIor_0, ior_1);
    float3 r23_0 = r1_0 + (1.0f - r1_0) * pow(saturate(1.0f - cosTheta2_0), 5.0f);
    float _S983 = 2.0f * ior_1 * thickness_0 * cosTheta2_0;
    float3 _S984 = 3.1415927410125732f - phi12_0 + select(baseIor_0 < ior_1, (float3)3.1415927410125732f, _S981);
    float3 r123_0 = clamp(r12_0 * r23_0, (float3)9.9999997473787516e-06f, _S982);
    float3 _S985 = sqrt(r123_0);
    float3 rs_0 = t121_0 * t121_0 * r23_0 / (1.0f - r123_0);
    float3 _S986 = r12_0 + rs_0;
    float3 _S987 = rs_0 - t121_0;
    uint m_0 = 1U;
    float3 cm_0 = _S987;
    float3 result_15 = _S986;
    for(;;)
    {
        if(m_0 <= 2U)
        {
        }
        else
        {
            break;
        }
        float3 cm_1 = cm_0 * _S985;
        float _S988 = float(m_0);
        float3 result_16 = result_15 + cm_1 * 2.0f * IridescenceSensitivity_0(_S988 * _S983, _S988 * _S984);
        m_0 = m_0 + 1U;
        cm_0 = cm_1;
        result_15 = result_16;
    }
    return max(result_15, _S981);
}

float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{
    float3 _S989;
    if(attenuationDistance_0 > 0.0f)
    {
        _S989 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));
    }
    else
    {
        _S989 = (float3)1.0f;
    }
    return _S989;
}

float3 ScatterPosition_0(uint _S990, uint _S991, float2 _S992, float _S993)
{
    float4 position_25 = mul(gSetView_gViewData_0[_S990][_S991].inverseViewProjection_1, float4((_S992 + 0.5f - gSetView_gViewData_0[_S990][_S991].viewport_0.xy) / gSetView_gViewData_0[_S990][_S991].viewport_0.zw * 2.0f - 1.0f, _S993, 1.0f));
    return position_25.xyz / position_25.w;
}

float ScatterThickness_0(float2 pixel_6, uint viewId_3, float3 position_26)
{
    float depth_7 = gSetGlobalTextures_gTextures_0[8U].Load(int3(int2(pixel_6), int(0))).x;
    if(depth_7 <= 0.0f)
    {
        return -1.0f;
    }
    return distance(position_26, ScatterPosition_0(gPushConstants_0.frameIndex_0, viewId_3, floor(pixel_6), depth_7));
}

float SheenAlbedo_0(float cosine_2, float roughness_10)
{
    float2 at_24 = saturate(float2(cosine_2, roughness_10)) * 11.0f;
    uint2 _S994 = min(uint2(at_24), uint2(10U, 10U));
    float2 t_4 = at_24 - float2(_S994);
    uint _S995 = _S994.y;
    uint _S996 = _S994.x;
    uint _S997 = _S995 * 12U + _S996;
    float _S998 = t_4.x;
    uint _S999 = (_S995 + 1U) * 12U + _S996;
    return lerp(lerp(kSheenAlbedo_0[_S997], kSheenAlbedo_0[_S997 + 1U], _S998), lerp(kSheenAlbedo_0[_S999], kSheenAlbedo_0[_S999 + 1U], _S998), t_4.y);
}

bool ClusterLights_0(float3 position_27, out uint first_6, out uint count_4)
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
    float4 clip_15 = mul(gSetView_gViewData_0[frameIndex_5][viewId_4].viewProjection_1, float4(position_27, 1.0f));
    float2 tiles_1 = float2(16.0f, 9.0f);
    uint2 _S1000 = uint2(clamp(floor((clip_15.xy / clip_15.w * 0.5f + 0.5f) * tiles_1), (float2)0.0f, tiles_1 - 1.0f));
    uint2 range_1 = gSetModelInstances_gClusters_0[frameIndex_5].Load(viewId_4 * 3456U + (uint(clamp(floor(log2(1.0f + max(dot(cluster_0.depthPlane_0.xyz, position_27) + cluster_0.depthPlane_0.w, 0.0f) * cluster_0.depthInverseUnit_0) * cluster_0.depthScale_0), 0.0f, 23.0f)) * 9U + _S1000.y) * 16U + _S1000.x);
    first_6 = range_1.x;
    count_4 = range_1.y;
    return true;
}

float LightFalloff_0(LightData_0 light_9, float3 position_28, out float3 toLight_5)
{
    float attenuation_2;
    if((light_9.type_0) == 0U)
    {
        toLight_5 = - light_9.direction_0.xyz;
        attenuation_2 = 1.0f;
    }
    else
    {
        float3 offset_6 = light_9.positionRange_0.xyz - position_28;
        float _S1001 = max(dot(offset_6, offset_6), 9.99999993922529029e-09f);
        toLight_5 = offset_6 * rsqrt(_S1001);
        float attenuation_3 = 1.0f / max(_S1001 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S1002 = light_9.positionRange_0.w;
        if(_S1002 > 0.0f)
        {
            float ratio_1 = sqrt(_S1001) / _S1002;
            float window_1 = saturate(1.0f - ratio_1 * ratio_1 * ratio_1 * ratio_1);
            attenuation_2 = attenuation_3 * (window_1 * window_1);
        }
        else
        {
            attenuation_2 = attenuation_3;
        }
        if((light_9.type_0) == 2U)
        {
            float cone_1 = saturate(dot(light_9.direction_0.xyz, - toLight_5) * light_9.spotScale_0 + light_9.spotOffset_0);
            attenuation_2 = attenuation_2 * (cone_1 * cone_1);
        }
    }
    if(attenuation_2 > 0.0f)
    {
        attenuation_2 = attenuation_2 * LightFog_0(light_9, position_28, toLight_5) * LightClouds_0(light_9, position_28, toLight_5);
    }
    else
    {
        attenuation_2 = 0.0f;
    }
    return attenuation_2;
}

float OceanLightDepth_0(float4 shape_0, float slice_0, uint sliceCount_0)
{
    float share_11 = slice_0 / float(sliceCount_0 - 1U);
    return lerp(shape_0.z, shape_0.w, share_11 * share_11);
}

float OceanLightLevelHeld_0(uint _S1003, int _S1004, uint _S1005, uint _S1006, float2 _S1007, float _S1008, out float2 _S1009)
{
    StructuredBuffer<OceanData_0 > _S1010 = gSetModelInstances_gOceanData_0[_S1003];
    float size_7 = float(_S1010[_S1004].lightSize_0);
    uint entry_0 = _S1005 * 2U + _S1006;
    float4 shape_1 = _S1010[_S1004].lightLevels_0[entry_0];
    float2 shear_0;
    if(_S1005 == 0U)
    {
        shear_0 = _S1010[_S1004].lightShear_0.xy;
    }
    else
    {
        shear_0 = _S1010[_S1004].lightShear_0.zw;
    }
    _S1009 = (_S1007 + shear_0 * _S1008 - shape_1.xy) / shape_1.z;
    float _S1011 = shape_1.w;
    if(!(_S1008 < _S1011))
    {
        return 0.0f;
    }
    float held_1 = saturate(min(min(_S1009.x, _S1009.y), size_7 - max(_S1009.x, _S1009.y)) / 8.0f);
    bool _S1012;
    if((_S1006 + 1U) < (_S1010[_S1004].lightLevelCount_0))
    {
        _S1012 = _S1011 < (_S1010[_S1004].lightLevels_0[entry_0 + 1U].w);
    }
    else
    {
        _S1012 = false;
    }
    float held_2;
    if(_S1012)
    {
        held_2 = held_1 * saturate((_S1011 - _S1008) / (_S1011 - OceanLightDepth_0(shape_1, float(_S1010[_S1004].lightSliceCount_0 - 2U), _S1010[_S1004].lightSliceCount_0)));
    }
    else
    {
        held_2 = held_1;
    }
    return held_2;
}

float OceanLightHeld_0(uint _S1013, int _S1014, uint _S1015, uint _S1016, float2 _S1017, float _S1018)
{
    StructuredBuffer<OceanData_0 > _S1019 = gSetModelInstances_gOceanData_0[_S1013];
    if(_S1015 != (_S1019[_S1014].light_0))
    {
        return 0.0f;
    }
    float2 at_25;
    uint _S1020 = _S1019[_S1014].lightLevelCount_0;
    float held_3;
    if(0U < (_S1019[_S1014].lightLevelCount_0))
    {
        held_3 = max(0.0f, OceanLightLevelHeld_0(_S1013, _S1014, _S1016, 0U, _S1017, _S1018, at_25));
    }
    else
    {
        held_3 = 0.0f;
    }
    float2 at_26;
    if(1U < _S1020)
    {
        held_3 = max(held_3, OceanLightLevelHeld_0(_S1013, _S1014, _S1016, 1U, _S1017, _S1018, at_26));
    }
    return held_3;
}

float LightWaterHeld_0(uint lightIndex_0, LightData_0 light_10, float3 position_29)
{
    bool _S1021;
    if(Skipped_0(4096U))
    {
        _S1021 = true;
    }
    else
    {
        _S1021 = (light_10.type_0) != 0U;
    }
    if(_S1021)
    {
        return 0.0f;
    }
    uint _S1022 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {
        return 0.0f;
    }
    float _S1023 = LightWaterDepth_0(_S1022, int(0), position_29);
    float _S1024;
    if(_S1023 > 0.0f)
    {
        _S1024 = OceanLightHeld_0(_S1022, int(0), lightIndex_0, 0U, position_29.xz * gPushConstants_0.metersPerUnit_0, _S1023);
    }
    else
    {
        _S1024 = 0.0f;
    }
    return _S1024;
}

int TracedShadowSlot_0(uint lightIndex_1)
{
    ShadowTraceData_0 _S1025 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
    int _S1026;
    if((_S1025.lights_0.x) == lightIndex_1)
    {
        _S1026 = int(0);
    }
    else
    {
        if((_S1025.lights_0.y) == lightIndex_1)
        {
            _S1026 = int(1);
        }
        else
        {
            if((_S1025.lights_0.z) == lightIndex_1)
            {
                _S1026 = int(2);
            }
            else
            {
                if((_S1025.lights_0.w) == lightIndex_1)
                {
                    _S1026 = int(3);
                }
                else
                {
                    _S1026 = int(-1);
                }
            }
        }
    }
    return _S1026;
}

struct ShadowMapPlace_0
{
    ShadowData_0 view_23;
    float2 uv_8;
    float depth_8;
};

uint PlaceInShadowMap_0(uint lightIndex_2, LightData_0 light_11, float3 position_30, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_8)
{
    float4x4 _S1027 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1028 = (float4)0.0f;
    ShadowData_0 _S1029 = { _S1027, _S1027, _S1028, _S1028, (uint4)0U };
    float2 _S1030 = (float2)0.0f;
    place_8.view_23 = _S1029;
    place_8.uv_8 = _S1030;
    place_8.depth_8 = 0.0f;
    uint frameIndex_6 = gPushConstants_0.frameIndex_0;
    uint first_7 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_2);
    if(first_7 == 4294967295U)
    {
        return 1U;
    }
    bool _S1031;
    uint viewIndex_0;
    if((light_11.type_0) == 1U)
    {
        float3 d_12 = position_30 - light_11.positionRange_0.xyz;
        float3 a_4 = abs(d_12);
        float _S1032 = a_4.x;
        float _S1033 = a_4.y;
        if(_S1032 >= _S1033)
        {
            _S1031 = _S1032 >= (a_4.z);
        }
        else
        {
            _S1031 = false;
        }
        if(_S1031)
        {
            if((d_12.x) >= 0.0f)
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
            if(_S1033 >= (a_4.z))
            {
                if((d_12.y) >= 0.0f)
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
                if((d_12.z) >= 0.0f)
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
    float2 _S1034 = 1.0f / atlasSize_0;
    uint _S1035;
    if((light_11.type_0) == 0U)
    {
        _S1035 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    }
    else
    {
        _S1035 = 1U;
    }
    uint cascade_4 = 0U;
    for(;;)
    {
        if(cascade_4 < _S1035)
        {
        }
        else
        {
            break;
        }
        ShadowData_0 shadow_2 = gSetModelInstances_gShadowViews_0[frameIndex_6].Load(viewIndex_0 + cascade_4);
        float texelSize_0 = shadow_2.params_0.x;
        float texelSize_1;
        if((shadow_2.params_0.y) > 0.0f)
        {
            texelSize_1 = texelSize_0 * length(position_30 - light_11.positionRange_0.xyz);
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
        float _S1036 = min(abs(nDotL_1), 1.0f);
        float4 clip_16 = mul(shadow_2.viewProjection_0, float4(position_30 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S1036 * _S1036))), 1.0f));
        float _S1037 = clip_16.w;
        if(_S1037 <= 0.0f)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float3 ndc_1 = clip_16.xyz / _S1037;
        float2 local_1 = ndc_1.xy * 0.5f + 0.5f;
        float2 _S1038 = shadow_2.atlasRect_0.zw;
        float2 margin_0 = 2.5f * _S1034 / _S1038;
        if(any(local_1 < margin_0))
        {
            _S1031 = true;
        }
        else
        {
            _S1031 = any(local_1 > (1.0f - margin_0));
        }
        bool _S1039;
        if(_S1031)
        {
            _S1039 = true;
        }
        else
        {
            _S1039 = (ndc_1.z) < 0.0f;
        }
        if(_S1039)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float _S1040 = ndc_1.z;
        if(_S1040 > 1.0f)
        {
            return 2U;
        }
        place_8.view_23 = shadow_2;
        place_8.uv_8 = shadow_2.atlasRect_0.xy + local_1 * _S1038;
        place_8.depth_8 = _S1040;
        return 0U;
    }
    return 1U;
}

float ShadowTexelSize_0(ShadowData_0 view_24, float toLightDistance_0)
{
    float _S1041 = view_24.params_0.x;
    float _S1042;
    if((view_24.params_0.y) > 0.0f)
    {
        _S1042 = toLightDistance_0;
    }
    else
    {
        _S1042 = 1.0f;
    }
    return _S1041 * _S1042;
}

float ShadowViewDistance_0(ShadowData_0 view_25, float depth_9)
{
    float n_4 = view_25.params_0.z;
    float f_3 = view_25.params_0.w;
    float _S1043;
    if((view_25.params_0.y) > 0.0f)
    {
        _S1043 = n_4 * f_3 / max(n_4 + depth_9 * (f_3 - n_4), 9.999999960041972e-13f);
    }
    else
    {
        _S1043 = f_3 - depth_9 * (f_3 - n_4);
    }
    return _S1043;
}

float ShadowPenumbraHalfWidth_0(LightData_0 light_12, float d_13, float s_3)
{
    float _S1044;
    if((light_12.type_0) == 0U)
    {
        _S1044 = d_13 * tan(light_12.size_0);
    }
    else
    {
        _S1044 = light_12.size_0 * d_13 / max(s_3 - d_13, 0.0010000000474974513f);
    }
    return _S1044;
}

float ShadowMapFilter_0(float2 uv_9, float depth_10)
{
    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S1045 = 1.0f / atlasSize_1;
    int y_2 = int(-1);
    float lit_5 = 0.0f;
    for(;;)
    {
        if(y_2 <= int(1))
        {
        }
        else
        {
            break;
        }
        int x_5 = int(-1);
        for(;;)
        {
            if(x_5 <= int(1))
            {
            }
            else
            {
                break;
            }
            float2 st_0 = (uv_9 + float2(float(x_5), float(y_2)) * _S1045) * atlasSize_1 - 0.5f;
            float2 base_0 = floor(st_0);
            float2 f_4 = st_0 - base_0;
            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_0 + 1.0f) * _S1045);
            float4 visible_0 = select(stored_0 <= depth_10, (float4)1.0f, (float4)0.0f);
            float _S1046 = f_4.x;
            float lit_6 = lit_5 + lerp(lerp(visible_0.w, visible_0.z, _S1046), lerp(visible_0.x, visible_0.y, _S1046), f_4.y);
            x_5 = x_5 + int(1);
            lit_5 = lit_6;
        }
        y_2 = y_2 + int(1);
    }
    return lit_5 / 9.0f;
}

void ShadowBasis_0(float3 n_5, out float3 t_5, out float3 b_5)
{
    float _S1047 = n_5.z;
    float s_4;
    if(_S1047 >= 0.0f)
    {
        s_4 = 1.0f;
    }
    else
    {
        s_4 = -1.0f;
    }
    float a_5 = -1.0f / (s_4 + _S1047);
    float _S1048 = n_5.x;
    float _S1049 = n_5.y;
    float c_2 = _S1048 * _S1049 * a_5;
    t_5 = float3(1.0f + s_4 * _S1048 * _S1048 * a_5, s_4 * c_2, - s_4 * _S1048);
    b_5 = float3(c_2, s_4 + _S1049 * _S1049 * a_5, - _S1049);
    return;
}

float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_9, float3 position_31, float3 normal_27, float texelSize_2)
{
    float3 t_6;
    float3 b_6;
    ShadowBasis_0(normal_27, t_6, b_6);
    float3  _S1050[int(3)] = { position_31, position_31 + t_6 * texelSize_2, position_31 + b_6 * texelSize_2 };
    float3  projected_0[int(3)];
    uint i_0 = 0U;
    for(;;)
    {
        if(i_0 < 3U)
        {
        }
        else
        {
            break;
        }
        float4 clip_17 = mul(place_9.view_23.viewProjection_0, float4(_S1050[i_0], 1.0f));
        float3 ndc_2 = clip_17.xyz / max(clip_17.w, 9.99999997475242708e-07f);
        projected_0[i_0] = float3(place_9.view_23.atlasRect_0.xy + (ndc_2.xy * 0.5f + 0.5f) * place_9.view_23.atlasRect_0.zw, ndc_2.z);
        i_0 = i_0 + 1U;
    }
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S1051 = du_0.x;
    float _S1052 = dv_0.y;
    float _S1053 = du_0.y;
    float _S1054 = dv_0.x;
    float determinant_0 = _S1051 * _S1052 - _S1053 * _S1054;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {
        return (float2)0.0f;
    }
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S1052 - dzV_0 * _S1053, dzV_0 * _S1051 - dzU_0 * _S1054) / determinant_0;
}

float InterleavedGradientNoise_0(float2 pixel_7)
{
    return frac(52.982917785644531f * frac(dot(pixel_7, float2(0.067110560834407806f, 0.0058371499180793762f))));
}

float ShadowMapSoft_0(ShadowMapPlace_0 place_10, LightData_0 light_13, float3 position_32, float3 geometryNormal_2)
{
    float toLightDistance_1;
    if((light_13.type_0) == 0U)
    {
        toLightDistance_1 = 1.0e+09f;
    }
    else
    {
        toLightDistance_1 = length(light_13.positionRange_0.xyz - position_32);
    }
    float texelSize_3 = ShadowTexelSize_0(place_10.view_23, toLightDistance_1);
    float widest_0 = ShadowPenumbraHalfWidth_0(light_13, max(ShadowViewDistance_0(place_10.view_23, place_10.depth_8) - place_10.view_23.params_0.z, 0.0f), toLightDistance_1) / texelSize_3;
    bool _S1055;
    if((light_13.size_0) <= 0.0f)
    {
        _S1055 = true;
    }
    else
    {
        _S1055 = widest_0 < 1.5f;
    }
    if(_S1055)
    {
        float _S1056 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1056;
    }
    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_1 = 1.0f / atlasSize_2;
    float2 _S1057 = place_10.view_23.atlasRect_0.xy;
    float2 _S1058 = _S1057 + texel_1;
    float2 _S1059 = _S1057 + place_10.view_23.atlasRect_0.zw - texel_1;
    float2 gradient_5 = ShadowReceiverGradient_0(place_10, position_32, geometryNormal_2, texelSize_3);
    float _S1060 = abs(dot(abs(gradient_5), texel_1)) * 2.0f + 9.9999997473787516e-06f;
    float _S1061 = InterleavedGradientNoise_0(float2(gFragmentPixel_0)) * 6.2831854820251465f;
    float _S1062 = min(widest_0, 16.0f);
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
        float _S1063 = float(tapIt_1);
        float angle_3 = _S1063 * 2.3999631404876709f;
        float2 uv_10 = clamp(place_10.uv_8 + _S1062 * sqrt((_S1063 + 0.5f) / 16.0f) * float2(cos(angle_3), sin(angle_3)) * texel_1, _S1058, _S1059);
        float stored_1 = gSetGlobalTextures_gTextures_0[11U].Load(int3(int2(uv_10 * atlasSize_2), int(0))).x;
        float plane_0 = place_10.depth_8 + dot(gradient_5, uv_10 - place_10.uv_8);
        if(stored_1 > (plane_0 + _S1060))
        {
            float blockerCount_1 = blockerCount_0 + 1.0f;
            blockerSum_0 = blockerSum_0 + max(ShadowViewDistance_0(place_10.view_23, plane_0) - ShadowViewDistance_0(place_10.view_23, stored_1), 0.0f);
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
    float _S1064 = min(ShadowPenumbraHalfWidth_0(light_13, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S1064 < 1.5f)
    {
        float _S1065 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1065;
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
        float _S1066 = float(tapIt_1);
        float angle_4 = _S1066 * 2.3999631404876709f + _S1061;
        float2 st_1 = clamp(place_10.uv_8 + _S1064 * sqrt((_S1066 + 0.5f) / 16.0f) * float2(cos(angle_4), sin(angle_4)) * texel_1, _S1058, _S1059) * atlasSize_2 - 0.5f;
        float2 base_1 = floor(st_1);
        float2 f_5 = st_1 - base_1;
        float2 corner_4 = (base_1 + 0.5f) * texel_1 - place_10.uv_8;
        float4 plane_1 = place_10.depth_8 + float4(dot(gradient_5, corner_4 + float2(0.0f, texel_1.y)), dot(gradient_5, corner_4 + texel_1), dot(gradient_5, corner_4 + float2(texel_1.x, 0.0f)), dot(gradient_5, corner_4));
        float4 stored_2 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_1 + 1.0f) * texel_1);
        float4 visible_1 = select(stored_2 <= (plane_1 + _S1060), (float4)1.0f, (float4)0.0f);
        float _S1067 = f_5.x;
        float lit_8 = lit_7 + lerp(lerp(visible_1.w, visible_1.z, _S1067), lerp(visible_1.x, visible_1.y, _S1067), f_5.y);
        tapIt_1 = tapIt_1 + 1U;
        lit_7 = lit_8;
    }
    return lit_7 / 16.0f;
}

float3 ShadowTransmittance_0(ShadowMapPlace_0 place_11, bool receives_0)
{
    float2 size_8;
    gSetGlobalTextures_gTextures_0[81U].GetDimensions(size_8[int(0)], size_8[int(1)]);
    bool _S1068 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S1069 = place_11.view_23.atlasRect_0.xy;
    float2 _S1070 = _S1069 * size_8;
    float2 _S1071 = (_S1069 + place_11.view_23.atlasRect_0.zw) * size_8 - 1.0f;
    float2 st_2 = place_11.uv_8 * size_8 - 0.5f;
    float2 base_2 = floor(st_2);
    float2 f_6 = st_2 - base_2;
    float2 inverse_1 = 1.0f - f_6;
    float2 _S1072 = 3.0f * f_6;
    float2 _S1073 = _S1072 * f_6;
    float2 _S1074 = _S1073 * f_6;
    float2  _S1075[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_6 * f_6 + _S1074) / 6.0f, (1.0f + _S1072 + _S1073 - _S1074) / 6.0f, f_6 * f_6 * f_6 / 6.0f };
    float3 _S1076 = (float3)0.0f;
    int y_3 = int(0);
    float3 through_1 = _S1076;
    for(;;)
    {
        if(y_3 < int(4))
        {
        }
        else
        {
            break;
        }
        int x_6 = int(0);
        for(;;)
        {
            if(x_6 < int(4))
            {
            }
            else
            {
                break;
            }
            float4 texel_2 = gSetGlobalTextures_gTextures_0[81U].Load(int3(int2(clamp(base_2 + float2(float(x_6 - int(1)), float(y_3 - int(1))), _S1070, _S1071)), int(0)));
            bool behind_3 = (place_11.depth_8) < (texel_2.w);
            float3 value_2;
            if(_S1068)
            {
                float _S1077;
                if(behind_3)
                {
                    _S1077 = 0.0f;
                }
                else
                {
                    _S1077 = 1.0f;
                }
                if(receives_0)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = _S1076;
                }
                value_2 = _S1077 + value_2;
            }
            else
            {
                if(behind_3)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = (float3)1.0f;
                }
            }
            float3 through_2 = through_1 + _S1075[x_6].x * _S1075[y_3].y * value_2;
            x_6 = x_6 + int(1);
            through_1 = through_2;
        }
        y_3 = y_3 + int(1);
    }
    return through_1;
}

float3 ShadowFactor_0(uint lightIndex_3, LightData_0 light_14, float3 position_33, float3 geometryNormal_3, float3 toLight_7)
{
    if((gPushConstants_0.shadows_0) == 0U)
    {
        return (float3)1.0f;
    }
    bool transmittance_0 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    int slot_0;
    if(gFragmentShadowMask_0)
    {
        slot_0 = TracedShadowSlot_0(lightIndex_3);
    }
    else
    {
        slot_0 = int(-1);
    }
    bool _S1078 = slot_0 >= int(0);
    float shadow_3;
    if(_S1078)
    {
        shadow_3 = gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];
    }
    else
    {
        shadow_3 = 1.0f;
    }
    bool _S1079;
    if(_S1078)
    {
        if(!transmittance_0)
        {
            _S1079 = true;
        }
        else
        {
            _S1079 = shadow_3 <= 0.0f;
        }
    }
    else
    {
        _S1079 = false;
    }
    if(_S1079)
    {
        return (float3)shadow_3;
    }
    ShadowMapPlace_0 place_12;
    uint _S1080 = PlaceInShadowMap_0(lightIndex_3, light_14, position_33, geometryNormal_3, toLight_7, place_12);
    if(_S1080 != 0U)
    {
        return (float3)shadow_3;
    }
    if(slot_0 < int(0))
    {
        float _S1081 = ShadowMapSoft_0(place_12, light_14, position_33, geometryNormal_3);
        shadow_3 = _S1081;
    }
    if(transmittance_0)
    {
        _S1079 = shadow_3 > 0.0f;
    }
    else
    {
        _S1079 = false;
    }
    float3 _S1082;
    if(_S1079)
    {
        _S1082 = shadow_3 * ShadowTransmittance_0(place_12, !gShadingTransmissive_0);
    }
    else
    {
        _S1082 = (float3)shadow_3;
    }
    return _S1082;
}

float OceanFresnelIn_0(float cosine_3)
{
    float sine_1 = sqrt(max(1.0f - cosine_3 * cosine_3, 0.0f)) / 1.3400000333786011f;
    float cosineOut_0 = sqrt(1.0f - sine_1 * sine_1);
    float _S1083 = 1.3400000333786011f * cosineOut_0;
    float s_5 = (cosine_3 - _S1083) / (cosine_3 + _S1083);
    float _S1084 = 1.3400000333786011f * cosine_3;
    float p_4 = (cosineOut_0 - _S1084) / (cosineOut_0 + _S1084);
    return 0.5f * (s_5 * s_5 + p_4 * p_4);
}

float OceanLightMean_0(float cosine_4)
{
    return cosine_4 * (1.0f - OceanFresnelIn_0(cosine_4));
}

float3 OceanSeenOptics_0(float3 optics_0)
{
    float _S1085 = optics_0.x;
    float scattering_1 = _S1085 * optics_0.y;
    float _S1086 = optics_0.z;
    float cone_2 = 0.54553759098052979f * scattering_1 * (1.0f - _S1086);
    float _S1087 = _S1085 - cone_2;
    float _S1088 = scattering_1 - cone_2;
    return float3(_S1087, _S1088 / _S1087, scattering_1 * _S1086 / max(_S1088, 9.999999960041972e-13f));
}

float3 OceanWaterLeft_0(uint _S1089, int _S1090, float _S1091)
{
    StructuredBuffer<OceanData_0 > _S1092 = gSetModelInstances_gOceanData_0[_S1089];
    float3 _S1093 = (float3)0.0f;
    uint it_0 = 0U;
    float3 left_3 = _S1093;
    [unroll]
    for(;;)
    {
        if(it_0 < 13U)
        {
        }
        else
        {
            break;
        }
        float3 left_4 = left_3 + _S1092[_S1090].waterRgb_0[it_0].xyz * exp(- OceanSeenOptics_0(_S1092[_S1090].waterOptics_0[it_0].xyz).x * _S1091);
        it_0 = it_0 + 1U;
        left_3 = left_4;
    }
    return max(left_3, _S1093);
}

uint OceanLightImageWidth_0(uint _S1094, int _S1095)
{
    return gSetModelInstances_gOceanData_0[_S1094][_S1095].lightSize_0 * 4U;
}

uint OceanLightImageHeight_0(uint _S1096, int _S1097)
{
    return gSetModelInstances_gOceanData_0[_S1096][_S1097].lightSize_0 * (gSetModelInstances_gOceanData_0[_S1096][_S1097].lightSliceCount_0 / 4U) * gSetModelInstances_gOceanData_0[_S1096][_S1097].lightLevelCount_0 * gSetModelInstances_gOceanData_0[_S1096][_S1097].lightSideCount_0;
}

float2 OceanLightLevelAt_0(uint _S1098, int _S1099, uint _S1100, uint _S1101, float2 _S1102, float _S1103)
{
    float size_9 = float(gSetModelInstances_gOceanData_0[_S1098][_S1099].lightSize_0);
    float _S1104 = gSetModelInstances_gOceanData_0[_S1098][_S1099].lightLevels_0[_S1100 * 2U + _S1101].z;
    float slice_1 = float(gSetModelInstances_gOceanData_0[_S1098][_S1099].lightSliceCount_0 - 1U) * sqrt(saturate((_S1103 - _S1104) / (gSetModelInstances_gOceanData_0[_S1098][_S1099].lightLevels_0[_S1100 * 2U + _S1101].w - _S1104)));
    uint _S1105 = min(uint(slice_1), gSetModelInstances_gOceanData_0[_S1098][_S1099].lightSliceCount_0 - 2U);
    float2 _S1106 = clamp(_S1102, (float2)0.5f, (float2)(size_9 - 0.5f));
    float2 _S1107 = float2(float(OceanLightImageWidth_0(_S1098, _S1099)), float(OceanLightImageHeight_0(_S1098, _S1099)));
    uint _S1108 = (_S1100 * gSetModelInstances_gOceanData_0[_S1098][_S1099].lightLevelCount_0 + _S1101) * gSetModelInstances_gOceanData_0[_S1098][_S1099].lightSliceCount_0 + _S1105;
    float2  focusings_0[int(2)];
    focusings_0[0U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(_S1108 % 4U, _S1108 / 4U)) * size_9 + _S1106) / _S1107, 0.0f).xy;
    uint instance_4 = _S1108 + 1U;
    focusings_0[1U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(instance_4 % 4U, instance_4 / 4U)) * size_9 + _S1106) / _S1107, 0.0f).xy;
    float2 focusing_0 = lerp(focusings_0[int(0)], focusings_0[int(1)], (float2)saturate(slice_1 - float(_S1105)));
    float _S1109 = focusing_0.y;
    return float2(lerp(_S1109, focusing_0.x, saturate(_S1103 / _S1104)), _S1109);
}

float OceanLightFocusing_0(uint _S1110, int _S1111, uint _S1112, uint _S1113, float2 _S1114, float _S1115, float2 _S1116, out float _S1117, out float _S1118)
{
    StructuredBuffer<OceanData_0 > _S1119 = gSetModelInstances_gOceanData_0[_S1110];
    _S1117 = 1.0f;
    _S1118 = 0.0f;
    if(_S1112 != (_S1119[_S1111].light_0))
    {
        return 1.0f;
    }
    float  helds_0[int(2)];
    float2  ats_0[int(2)];
    helds_0[0U] = 0.0f;
    float2 _S1120 = (float2)0.0f;
    ats_0[0U] = _S1120;
    uint _S1121 = _S1119[_S1111].lightLevelCount_0;
    if(0U < (_S1119[_S1111].lightLevelCount_0))
    {
        float _S1122 = OceanLightLevelHeld_0(_S1110, _S1111, _S1113, 0U, _S1114, _S1115, ats_0[0U]);
        helds_0[0U] = _S1122;
        ats_0[0U] = ats_0[0U] + _S1116 * 1.5f;
    }
    helds_0[1U] = 0.0f;
    ats_0[1U] = _S1120;
    if(1U < _S1121)
    {
        float _S1123 = OceanLightLevelHeld_0(_S1110, _S1111, _S1113, 1U, _S1114, _S1115, ats_0[1U]);
        helds_0[1U] = _S1123;
        ats_0[1U] = ats_0[1U] + _S1116 * 1.5f;
    }
    float2 _S1124 = (float2)1.0f;
    bool _S1125;
    if((helds_0[1U]) > 0.0f)
    {
        _S1125 = !((helds_0[0U]) >= 1.0f);
    }
    else
    {
        _S1125 = false;
    }
    float2 light_15;
    if(_S1125)
    {
        float2 _S1126 = lerp(_S1124, OceanLightLevelAt_0(_S1110, _S1111, _S1113, 1U, ats_0[1U], _S1115), (float2)helds_0[1U]);
        _S1117 = _S1117 * (1.0f - helds_0[1U]);
        light_15 = _S1126;
    }
    else
    {
        light_15 = _S1124;
    }
    if((helds_0[0U]) > 0.0f)
    {
        float2 _S1127 = lerp(light_15, OceanLightLevelAt_0(_S1110, _S1111, _S1113, 0U, ats_0[0U], _S1115), (float2)helds_0[0U]);
        _S1117 = _S1117 * (1.0f - helds_0[0U]);
        light_15 = _S1127;
    }
    float _S1128 = light_15.x;
    _S1118 = _S1128 - light_15.y;
    return _S1128;
}

float3 LightWater_0(uint lightIndex_4, LightData_0 light_16, float3 position_34, float3 geometryNormal_4, inout float3 toLight_8, float3 shadow_4, out float3 unfocused_0, out float swing_0)
{
    unfocused_0 = (float3)0.0f;
    swing_0 = 0.0f;
    if(Skipped_0(4096U))
    {
        return shadow_4;
    }
    uint _S1129 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1130 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1130[int(0)].present_0) == 0U)
    {
        return shadow_4;
    }
    float metersPerUnit_3 = gPushConstants_0.metersPerUnit_0;
    float _S1131 = LightWaterDepth_0(_S1129, int(0), position_34);
    if((light_16.type_0) == 0U)
    {
        if(!(_S1131 > 0.0f))
        {
            return shadow_4;
        }
        float cosine_5 = saturate(toLight_8.y);
        float2 across_6 = toLight_8.xz / 1.3400000333786011f;
        float bent_0 = sqrt(max(1.0f - dot(across_6, across_6), 9.99999997475242708e-07f));
        toLight_8 = float3(across_6.x, bent_0, across_6.y);
        float3 through_3 = OceanLightMean_0(cosine_5) / bent_0 * OceanWaterLeft_0(_S1129, int(0), _S1131 / bent_0);
        if(lightIndex_4 != (_S1130[int(0)].light_0))
        {
            return through_3 * shadow_4;
        }
        float rest_0;
        float _S1132 = OceanLightFocusing_0(_S1129, int(0), lightIndex_4, 0U, position_34.xz * metersPerUnit_3, _S1131, geometryNormal_4.xz, rest_0, swing_0);
        unfocused_0 = through_3;
        return through_3 * (_S1132 + (shadow_4 - 1.0f) * rest_0);
    }
    float lightDepth_0 = (_S1130[int(0)].surface_0.x - light_16.positionRange_0.y) * metersPerUnit_3;
    bool _S1133 = _S1131 > 0.0f;
    bool _S1134;
    if(!_S1133)
    {
        _S1134 = !(lightDepth_0 > 0.0f);
    }
    else
    {
        _S1134 = false;
    }
    if(_S1134)
    {
        return shadow_4;
    }
    float meters_0 = distance(light_16.positionRange_0.xyz, position_34) * metersPerUnit_3;
    if(_S1133)
    {
        _S1134 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1134 = false;
    }
    float under_4;
    if(_S1134)
    {
        under_4 = 1.0f;
    }
    else
    {
        under_4 = max(_S1131, lightDepth_0) / max(abs(_S1131 - lightDepth_0), 9.99999997475242708e-07f);
    }
    float3 _S1135 = OceanWaterLeft_0(_S1129, int(0), meters_0 * under_4);
    if(_S1133)
    {
        _S1134 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1134 = false;
    }
    float3 _S1136;
    if(_S1134)
    {
        _S1136 = _S1135;
    }
    else
    {
        _S1136 = (1.0f - OceanFresnelIn_0(abs(toLight_8.y))) * _S1135;
    }
    return _S1136 * shadow_4;
}

float3 LightAttenuationWater_0(uint lightIndex_5, LightData_0 light_17, float3 position_35, float3 geometryNormal_5, out float3 toLight_9, out float3 unfocused_1, out float swing_1)
{
    float3 _S1137 = (float3)0.0f;
    unfocused_1 = _S1137;
    swing_1 = 0.0f;
    float falloff_0 = LightFalloff_0(light_17, position_35, toLight_9);
    if(falloff_0 <= 0.0f)
    {
        return _S1137;
    }
    float3 shadow_5;
    if((LightWaterHeld_0(lightIndex_5, light_17, position_35)) < 1.0f)
    {
        float3 _S1138 = ShadowFactor_0(lightIndex_5, light_17, position_35, geometryNormal_5, toLight_9);
        shadow_5 = _S1138;
    }
    else
    {
        shadow_5 = (float3)1.0f;
    }
    float3 attenuation_4 = LightWater_0(lightIndex_5, light_17, position_35, geometryNormal_5, toLight_9, shadow_5, unfocused_1, swing_1);
    unfocused_1 = unfocused_1 * falloff_0;
    return falloff_0 * attenuation_4;
}

float3 LightAttenuationWater_1(uint lightIndex_6, LightData_0 light_18, float3 position_36, float3 geometryNormal_6, out float3 toLight_10)
{
    float3 unfocused_2;
    float swing_2;
    float3 _S1139 = LightAttenuationWater_0(lightIndex_6, light_18, position_36, geometryNormal_6, toLight_10, unfocused_2, swing_2);
    return _S1139;
}

float3 FresnelSchlick_0(float3 f0_3, float f90_2, float cosine_6)
{
    return f0_3 + (f90_2 - f0_3) * pow(saturate(1.0f - cosine_6), 5.0f);
}

struct Surface_0
{
    float3 diffuseColor_0;
    float3 f0_4;
    float f90_3;
    float roughness_11;
    float occlusion_1;
    float3 normal_28;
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
    float3 geometryNormal_7;
    float sea_3;
    float3 seaUp_0;
    float2 seaPlace_0;
    float seaWide_0;
    float seaFoam_0;
};

float3 ScatterLight_0(Surface_0 surface_3, float3 view_26, float3 position_37, float3 albedo_5, float3 throughVolume_0)
{
    float _S1140 = max(dot(surface_3.normal_28, view_26), 9.9999997473787516e-05f);
    float _S1141 = max(surface_3.sheenColor_0.x, max(surface_3.sheenColor_0.y, surface_3.sheenColor_0.z));
    float _S1142 = position_37.y;
    float _S1143 = 1.0f - _S1141 * SheenAlbedo_0(_S1140, surface_3.sheenRoughness_0);
    float3 _S1144 = (surface_3.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_3.normal_28, _S1142) * albedo_5 + EnvironmentIrradiance_0(int(0), - surface_3.normal_28, _S1142) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_3.f0_4, surface_3.f90_3, surface_3.roughness_11, _S1140)) * _S1143;
    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S1145 = ClusterLights_0(position_37, clusterFirst_0, clusterCount_0);
    uint clusterIt_0 = 0U;
    float3 result_17 = _S1144;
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
        if(_S1145)
        {
            lightIt_1 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_0 + clusterIt_0);
        }
        else
        {
            lightIt_1 = clusterIt_0;
        }
        LightData_0 light_19 = gSetModelInstances_gLights_0.Load(lightIt_1);
        float3 toLight_11;
        float3 attenuation_5 = LightAttenuationWater_1(lightIt_1, light_19, position_37, surface_3.geometryNormal_7, toLight_11);
        if(all(attenuation_5 <= 0.0f))
        {
            clusterIt_0 = clusterIt_0 + 1U;
            continue;
        }
        float nDotL_2 = dot(surface_3.normal_28, toLight_11);
        bool _S1146 = nDotL_2 >= 0.0f;
        float3 lit_9;
        if(_S1146)
        {
            lit_9 = nDotL_2 * albedo_5;
        }
        else
        {
            lit_9 = - nDotL_2 * throughVolume_0;
        }
        float3 _S1147;
        if(_S1146)
        {
            _S1147 = toLight_11;
        }
        else
        {
            _S1147 = toLight_11 - 2.0f * nDotL_2 * surface_3.normal_28;
        }
        float3 lit_10 = lit_9 * (1.0f - FresnelSchlick_0(surface_3.f0_4, surface_3.f90_3, saturate(dot(view_26, normalize(_S1147 + view_26)))));
        float3 lit_11;
        if(_S1141 > 0.0f)
        {
            lit_11 = lit_10 * min(_S1143, 1.0f - _S1141 * SheenAlbedo_0(abs(nDotL_2), surface_3.sheenRoughness_0));
        }
        else
        {
            lit_11 = lit_10;
        }
        result_17 = result_17 + lit_11 / 3.1415927410125732f * light_19.intensity_0.xyz * attenuation_5;
        clusterIt_0 = clusterIt_0 + 1U;
    }
    return result_17 * surface_3.diffuseTransmission_1 * surface_3.diffuseTransmissionColor_0;
}

bool ScatteredLight_0(float2 pixel_8, uint materialId_1, out float3 light_20)
{
    light_20 = (float3)0.0f;
    if((gPushConstants_0.scatter_0) == 0U)
    {
        return false;
    }
    float4 scattered_0 = gSetGlobalTextures_gTextures_0[7U].Load(int3(int2(pixel_8), int(0)));
    if((scattered_0.w) != float(materialId_1 + 1U))
    {
        return false;
    }
    light_20 = scattered_0.xyz;
    return true;
}

float ClearcoatFresnel_0(Surface_0 surface_4, float3 view_27)
{
    return surface_4.clearcoat_1 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, max(dot(surface_4.clearcoatNormal_0, view_27), 9.9999997473787516e-05f)).x;
}

static float2 gShadingAway_0 = (float2)0.0f;

float3 DominantDirection_0(float3 n_6, float3 r_10, float roughness_12)
{
    float a_6 = roughness_12 * roughness_12;
    float _S1148 = 1.0f - a_6;
    return normalize(lerp(n_6, r_10, (float3)(_S1148 * (sqrt(_S1148) + a_6))));
}

bool TracedReflectionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 1U) != 0U;
}

float TracedGlossyShare_0(float roughness_13, float strength_1)
{
    return (1.0f - smoothstep(0.44999998807907104f, 0.60000002384185791f, roughness_13)) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_1);
}

uint TracedFrame_0()
{
    return (gPushConstants_0.traced_0) >> 19U;
}

float2 TracedRandom_0(uint2 pixel_9, uint index_9)
{
    float2 _S1149 = float2(pixel_9);
    return frac(float2(InterleavedGradientNoise_0(_S1149), InterleavedGradientNoise_0((_S1149 + 17.0f).yx)) + float(index_9 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}

float2 TracedRandom_1(uint2 pixel_10)
{
    return TracedRandom_0(pixel_10, TracedFrame_0());
}

float3 TracedVisibleNormal_0(float3 view_28, float alpha_0, float2 u_2)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_28.x, alpha_0 * view_28.y, view_28.z));
    float _S1150 = stretched_0.x;
    float _S1151 = stretched_0.y;
    float lengthSquared_0 = _S1150 * _S1150 + _S1151 * _S1151;
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {
        t1_0 = float3(- _S1151, _S1150, 0.0f) * rsqrt(lengthSquared_0);
    }
    else
    {
        t1_0 = float3(1.0f, 0.0f, 0.0f);
    }
    float r_11 = sqrt(u_2.x);
    float phi_0 = 6.2831854820251465f * u_2.y;
    float p1_0 = r_11 * cos(phi_0);
    float s_6 = 0.5f * (1.0f + stretched_0.z);
    float _S1152 = 1.0f - p1_0 * p1_0;
    float p2_0 = (1.0f - s_6) * sqrt(max(_S1152, 0.0f)) + s_6 * (r_11 * sin(phi_0));
    float3 normal_29 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S1152 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_29.x, alpha_0 * normal_29.y, max(normal_29.z, 9.99999997475242708e-07f)));
}

float3 LightAttenuation_0(uint lightIndex_7, LightData_0 light_21, float3 position_38, float3 geometryNormal_8, out float3 toLight_12)
{
    float attenuation_6 = LightFalloff_0(light_21, position_38, toLight_12);
    if(attenuation_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 _S1153 = ShadowFactor_0(lightIndex_7, light_21, position_38, geometryNormal_8, toLight_12);
    return attenuation_6 * _S1153;
}

float3 SeaBelowLocal_0(Surface_0 surface_5, float3 z_4, float3 direction_19)
{
    float along_6 = dot(z_4, direction_19);
    if((surface_5.anisotropy_2) > 0.0f)
    {
        return float3(dot(surface_5.anisotropyT_0, direction_19), dot(surface_5.anisotropyB_0, direction_19), along_6);
    }
    return float3(sqrt(max(1.0f - along_6 * along_6, 0.0f)), 0.0f, along_6);
}

float OceanLobeSeen_0(float2 alphas_0, float3 direction_20)
{
    float z_5 = abs(direction_20.z);
    if(z_5 <= 0.0f)
    {
        return 0.0f;
    }
    float _S1154 = alphas_0.x;
    float _S1155 = direction_20.x;
    float _S1156 = alphas_0.y;
    float _S1157 = direction_20.y;
    float across_7 = sqrt(_S1154 * _S1154 * _S1155 * _S1155 + _S1156 * _S1156 * _S1157 * _S1157);
    if(across_7 <= (9.99999971718068537e-10f * z_5))
    {
        return 1.0f;
    }
    float a_7 = z_5 / across_7;
    return 1.0f / (1.0f + max(OceanNormalCdf_0(a_7 * sqrt(2.0f)) - 1.0f + exp(- a_7 * a_7) / (2.0f * a_7 * sqrt(3.1415927410125732f)), 0.0f));
}

float OceanLobeDistribution_0(float2 alphas_1, float3 m_1)
{
    float _S1158 = m_1.z;
    if(_S1158 <= 0.0f)
    {
        return 0.0f;
    }
    float z2_0 = _S1158 * _S1158;
    float _S1159 = m_1.x;
    float _S1160 = alphas_1.x;
    float _S1161 = m_1.y;
    float _S1162 = alphas_1.y;
    return exp(- ((_S1159 * _S1159 / (_S1160 * _S1160) + _S1161 * _S1161 / (_S1162 * _S1162)) / z2_0)) / (3.1415927410125732f * _S1160 * _S1162 * z2_0 * z2_0);
}

float OceanFresnelOut_0(float cosine_7)
{
    float sine_2 = sqrt(max(1.0f - cosine_7 * cosine_7, 0.0f)) * 1.3400000333786011f;
    if(sine_2 >= 1.0f)
    {
        return 1.0f;
    }
    float cosineOut_1 = sqrt(1.0f - sine_2 * sine_2);
    float _S1163 = 1.3400000333786011f * cosine_7;
    float s_7 = (_S1163 - cosineOut_1) / (_S1163 + cosineOut_1);
    float _S1164 = 1.3400000333786011f * cosineOut_1;
    float p_5 = (_S1164 - cosine_7) / (_S1164 + cosine_7);
    return 0.5f * (s_7 * s_7 + p_5 * p_5);
}

float CloudShaftAt_0(uint _S1165, int _S1166, float3 _S1167, float3 _S1168)
{
    float _S1169;
    if((gSetModelInstances_gAerialPerspectiveData_0[_S1165][_S1166].cloudShafts_0) != 0U)
    {
        _S1169 = CloudShadowAt_0(_S1165, _S1166, _S1167, _S1168);
    }
    else
    {
        _S1169 = 1.0f;
    }
    return _S1169;
}

void FogToSkyFrom_0(uint _S1170, int _S1171, float3 _S1172, float3 _S1173, float _S1174, out float3 _S1175, out float3 _S1176)
{
    FogToSky_0(_S1170, _S1171, _S1172, _S1173.y, _S1174, CloudShaftAt_0(_S1170, _S1171, _S1173, gSetModelInstances_gAerialPerspectiveData_0[_S1170][_S1171].sun_0.xyz), _S1175, _S1176);
    return;
}

bool EnvironmentUnderWater_0(int _S1177, float3 _S1178, float3 _S1179, out float3 _S1180)
{
    _S1180 = (float3)0.0f;
    if(Skipped_0(4096U))
    {
        return false;
    }
    uint _S1181 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1182 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1182[int(0)].present_0) == 0U)
    {
        return false;
    }
    float _S1183 = LightWaterDepth_0(_S1181, int(0), _S1178);
    bool _S1184;
    if(gLightWaterKnown_0)
    {
        _S1184 = all(_S1178 == gLightWaterAt_0);
    }
    else
    {
        _S1184 = false;
    }
    if(!_S1184)
    {
        _S1184 = (_S1179.y) >= 0.0f;
    }
    else
    {
        _S1184 = false;
    }
    if(_S1184)
    {
        _S1184 = _S1183 <= (_S1182[int(0)].seaHeight_0);
    }
    else
    {
        _S1184 = false;
    }
    if(_S1184)
    {
        return false;
    }
    if(!(_S1183 > 0.0f))
    {
        return false;
    }
    _S1180 = OceanEnvironmentAt_0(_S1181, int(0), _S1183, _S1179);
    return true;
}

float3 ReflectionPredictedEnvironment_0(int _S1185, uint _S1186, int _S1187, float3 _S1188, float3 _S1189, float _S1190, bool _S1191)
{
    float3 _S1192 = EnvironmentRadiance_1(_S1185, _S1189, _S1190);
    float3 fogLight_1;
    float3 fogTransmittance_1;
    FogToSkyFrom_0(_S1186, _S1187, _S1189, _S1188, _S1190, fogLight_1, fogTransmittance_1);
    float3 _S1193 = _S1192 * fogTransmittance_1 + fogLight_1;
    float3 under_5;
    bool _S1194;
    if(_S1191)
    {
        bool _S1195 = EnvironmentUnderWater_0(_S1185, _S1188, _S1189, under_5);
        _S1194 = _S1195;
    }
    else
    {
        _S1194 = false;
    }
    float3 predicted_0;
    if(_S1194)
    {
        predicted_0 = under_5;
    }
    else
    {
        predicted_0 = _S1193;
    }
    return predicted_0;
}

float3 SeaBelowSky_0(int _S1196, uint _S1197, int _S1198, float3 _S1199, float3 _S1200, float _S1201)
{
    return ReflectionPredictedEnvironment_0(_S1196, _S1197, _S1198, _S1199, _S1200, _S1201, false);
}

float3 ShadeSeaBelow_0(Surface_0 surface_6, float3 view_29, float3 position_39, float foam_1)
{
    uint frameIndex_7 = gPushConstants_0.frameIndex_0;
    float3 up_1 = - surface_6.geometryNormal_7;
    float roughness_14 = surface_6.roughness_11;
    float _S1202 = max(roughness_14 * roughness_14, 0.0010000000474974513f);
    float _S1203 = max(dot(surface_6.normal_28, view_29), 9.9999997473787516e-05f);
    StructuredBuffer<OceanData_0 > _S1204 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    uint debugView_2 = DebugView_0();
    gShadingAway_0 = surface_6.geometryNormal_7.xz;
    float reflectedShare_0 = EnvironmentBrdfTexel_0(surface_6.roughness_11, _S1203).w;
    float3 _S1205 = - view_29;
    float3 _S1206 = OceanEnvironmentAt_0(gPushConstants_0.frameIndex_0, int(0), 0.0f, DominantDirection_0(surface_6.normal_28, reflect(_S1205, surface_6.normal_28), surface_6.roughness_11));
    float throughShare_0 = 1.0f - reflectedShare_0;
    float3 through_4 = refract(_S1205, surface_6.normal_28, 1.3400000333786011f);
    float _S1207 = dot(through_4, surface_6.normal_28);
    float3 through_5;
    float throughRoughness_0;
    if(_S1207 < 0.0f)
    {
        float _S1208 = sqrt(min(_S1202 * 0.5f * (1.3400000333786011f * _S1203 / max(- _S1207, 9.9999997473787516e-05f) - 1.0f), 1.0f));
        through_5 = through_4;
        throughRoughness_0 = _S1208;
    }
    else
    {
        through_5 = normalize(surface_6.normal_28 * _S1203 - view_29);
        throughRoughness_0 = 1.0f;
    }
    float3 _S1209 = SeaBelowSky_0(int(0), frameIndex_7, int(0), position_39, through_5, throughRoughness_0);
    bool shown_3;
    if(TracedReflectionsOn_0())
    {
        shown_3 = TracedGlossyHere_0();
    }
    else
    {
        shown_3 = false;
    }
    float3 sky_1;
    float tracedShare_0;
    if(shown_3)
    {
        if(debugView_2 == 0U)
        {
            shown_3 = true;
        }
        else
        {
            shown_3 = debugView_2 == 13U;
        }
        if(shown_3)
        {
            shown_3 = true;
        }
        else
        {
            shown_3 = debugView_2 == 15U;
        }
        if(shown_3)
        {
            shown_3 = true;
        }
        else
        {
            shown_3 = debugView_2 == 37U;
        }
        float strength_2 = (1.0f - foam_1) * surface_6.occlusion_1 * throughShare_0;
        if(shown_3)
        {
            tracedShare_0 = TracedGlossyShare_0(throughRoughness_0, strength_2);
        }
        else
        {
            tracedShare_0 = 0.0f;
        }
        if(tracedShare_0 > 0.0f)
        {
            sky_1 = _S1209 * (1.0f - tracedShare_0);
        }
        else
        {
            sky_1 = _S1209;
        }
    }
    else
    {
        tracedShare_0 = 0.0f;
        sky_1 = _S1209;
    }
    if(debugView_2 == 37U)
    {
        if(tracedShare_0 > 0.0f)
        {
            through_5 = (float3)0.0f;
        }
        else
        {
            through_5 = float3(1.0f, 0.0f, 1.0f);
        }
        return through_5;
    }
    float _S1210 = 1.0f - foam_1;
    float3 water_1 = _S1210 * surface_6.occlusion_1 * (reflectedShare_0 * _S1206 + throughShare_0 * 1.7956000566482544f * sky_1);
    if(debugView_2 == 15U)
    {
        return water_1;
    }
    float3 result_18 = water_1 + foam_1 * surface_6.occlusion_1 * (0.40000000596046448f * OceanEnvironmentAt_0(frameIndex_7, int(0), 0.0f, - up_1) + 0.60000002384185791f * EnvironmentIrradiance_0(int(0), up_1, position_39.y));
    if(debugView_2 == 13U)
    {
        return result_18;
    }
    float3 result_19;
    if(debugView_2 == 12U)
    {
        result_19 = (float3)0.0f;
    }
    else
    {
        result_19 = result_18;
    }
    float2 alphas_2 = (float2)_S1202;
    if((surface_6.anisotropy_2) > 0.0f)
    {
        alphas_2[int(0)] = lerp(_S1202, 1.0f, surface_6.anisotropy_2 * surface_6.anisotropy_2);
    }
    float2 _S1211 = max(alphas_2, (float2)sqrt(2.0f * _S1204[int(0)].slopeVariance_0));
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1212 = ClusterLights_0(position_39, clusterFirst_1, clusterCount_1);
    uint clusterIt_1 = 0U;
    for(;;)
    {
        if(clusterIt_1 < clusterCount_1)
        {
        }
        else
        {
            break;
        }
        uint lightIt_2;
        if(_S1212)
        {
            lightIt_2 = gSetModelInstances_gClusterLights_0[frameIndex_7].Load(clusterFirst_1 + clusterIt_1);
        }
        else
        {
            lightIt_2 = clusterIt_1;
        }
        LightData_0 light_22 = gSetModelInstances_gLights_0.Load(lightIt_2);
        float3 toLight_13;
        float _S1213 = LightFalloff_0(light_22, position_39, toLight_13);
        if(_S1213 <= 0.0f)
        {
            clusterIt_1 = clusterIt_1 + 1U;
            continue;
        }
        float3 _S1214 = (float3)0.0f;
        float3 attenuation_7;
        float3 lit_12;
        float both_1;
        if((dot(toLight_13, up_1)) > 0.0f)
        {
            float3 _S1215 = LightAttenuation_0(lightIt_2, light_22, position_39, up_1, toLight_13);
            float3 facet_0 = - (toLight_13 + 1.3400000333786011f * view_29);
            if((dot(facet_0, up_1)) < 0.0f)
            {
                through_5 = - facet_0;
            }
            else
            {
                through_5 = facet_0;
            }
            float3 facet_1 = normalize(through_5);
            float iDotH_0 = dot(toLight_13, facet_1);
            float oDotH_0 = dot(view_29, facet_1);
            if(iDotH_0 > 0.0f)
            {
                shown_3 = oDotH_0 < 0.0f;
            }
            else
            {
                shown_3 = false;
            }
            if(shown_3)
            {
                float _S1216 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, view_29));
                float _S1217 = OceanLobeSeen_0(_S1211, SeaBelowLocal_0(surface_6, up_1, toLight_13));
                bool _S1218;
                if(_S1216 > 0.0f)
                {
                    _S1218 = _S1217 > 0.0f;
                }
                else
                {
                    _S1218 = false;
                }
                if(_S1218)
                {
                    both_1 = 1.0f / (1.0f / _S1216 + 1.0f / _S1217 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                float denominator_0 = iDotH_0 + 1.3400000333786011f * oDotH_0;
                attenuation_7 = (float3)(_S1210 * iDotH_0 * - oDotH_0 / _S1203 * 1.7956000566482544f * (1.0f - OceanFresnelIn_0(iDotH_0)) * both_1 * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, facet_1)) / max(denominator_0 * denominator_0, 9.99999993922529029e-09f));
            }
            else
            {
                attenuation_7 = _S1214;
            }
            float3 lit_13 = attenuation_7 + foam_1 * 0.60000002384185791f / 3.1415927410125732f * dot(toLight_13, up_1);
            attenuation_7 = _S1215;
            lit_12 = lit_13;
        }
        else
        {
            float3 _S1219 = LightAttenuationWater_1(lightIt_2, light_22, position_39, surface_6.geometryNormal_7, toLight_13);
            if((dot(surface_6.normal_28, toLight_13)) > 0.0f)
            {
                float3 halfway_0 = normalize(toLight_13 + view_29);
                float _S1220 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_28, view_29));
                float _S1221 = OceanLobeSeen_0(_S1211, SeaBelowLocal_0(surface_6, surface_6.normal_28, toLight_13));
                if(_S1220 > 0.0f)
                {
                    shown_3 = _S1221 > 0.0f;
                }
                else
                {
                    shown_3 = false;
                }
                if(shown_3)
                {
                    both_1 = 1.0f / (1.0f / _S1220 + 1.0f / _S1221 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                attenuation_7 = (float3)(_S1210 * OceanFresnelOut_0(saturate(dot(view_29, halfway_0))) * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_28, halfway_0)) * both_1 / (4.0f * _S1203));
            }
            else
            {
                attenuation_7 = _S1214;
            }
            float3 lit_14 = attenuation_7 + foam_1 * 0.40000000596046448f / 3.1415927410125732f * saturate(- dot(toLight_13, up_1));
            attenuation_7 = _S1219;
            lit_12 = lit_14;
        }
        result_19 = result_19 + lit_12 * light_22.intensity_0.xyz * attenuation_7;
        clusterIt_1 = clusterIt_1 + 1U;
    }
    return result_19;
}

bool TracedRefractionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 2U) != 0U;
}

bool FragmentHelper_0()
{
    bool _S1222 = (IsHelperLane());
    return _S1222;
}

float OceanSeenSlope_0(float sigma_1, float steepness_0)
{
    float c_3 = steepness_0 / sigma_1;
    float cdf_0 = OceanNormalCdf_0(c_3);
    return sigma_1 * cdf_0 / (c_3 * cdf_0 + OceanNormalPdf_0(c_3));
}

float3 ReflectionNormal_0(Surface_0 surface_7, float3 view_30)
{
    if((surface_7.anisotropy_2) <= 0.0f)
    {
        return surface_7.normal_28;
    }
    if((surface_7.sea_3) > 0.0f)
    {
        float _S1223 = surface_7.roughness_11;
        float _S1224 = max(_S1223 * _S1223, 0.0010000000474974513f);
        float alphaT_0 = lerp(_S1224, 1.0f, surface_7.anisotropy_2 * surface_7.anisotropy_2);
        float sigma_2 = sqrt(0.5f * max(alphaT_0 * alphaT_0 - _S1224 * _S1224, 0.0f));
        float along_7 = dot(surface_7.anisotropyT_0, view_30);
        float _S1225 = abs(along_7);
        if((sigma_2 * _S1225) < 9.99999997475242708e-07f)
        {
            return surface_7.normal_28;
        }
        return normalize(surface_7.normal_28 + float(sign(along_7)) * OceanSeenSlope_0(sigma_2, max(dot(surface_7.normal_28, view_30), 0.0f) / _S1225) * surface_7.anisotropyT_0);
    }
    float bend_0 = 1.0f - surface_7.anisotropy_2 * (1.0f - surface_7.roughness_11);
    return normalize(lerp(cross(cross(surface_7.anisotropyB_0, view_30), surface_7.anisotropyB_0), surface_7.normal_28, (float3)(bend_0 * bend_0 * bend_0 * bend_0)));
}

float3 ClearcoatReflected_0(Surface_0 surface_8, float3 view_31, out float strength_3)
{
    strength_3 = surface_8.occlusion_1 * surface_8.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, surface_8.clearcoatRoughness_0, max(dot(surface_8.clearcoatNormal_0, view_31), 9.9999997473787516e-05f)).y;
    return DominantDirection_0(surface_8.clearcoatNormal_0, reflect(- view_31, surface_8.clearcoatNormal_0), surface_8.clearcoatRoughness_0);
}

float3 EnvironmentSpecular_0(Surface_0 surface_9, float3 view_32)
{
    float _S1226 = max(dot(surface_9.normal_28, view_32), 9.9999997473787516e-05f);
    if((surface_9.seaFoam_0) > 0.0f)
    {
        float3 texel_3 = EnvironmentBrdfTexel_0(surface_9.roughness_11, _S1226).xyz;
        return surface_9.f90_3 * texel_3.z * SpecularEnergyCompensation_0(surface_9.f0_4, texel_3.xy);
    }
    return lerp(EnvironmentBrdf_0(surface_9.f0_4, surface_9.f90_3, surface_9.roughness_11, _S1226), surface_9.iridescenceFresnel_0, (float3)surface_9.iridescence_1);
}

float TracedShare_0(float roughness_15)
{
    return 1.0f - smoothstep(0.15000000596046448f, 0.40000000596046448f, roughness_15);
}

float TracedShare_1(float roughness_16, float strength_4)
{
    return TracedShare_0(roughness_16) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_4);
}

void SharpReflections_0(Surface_0 surface_10, float3 view_33, out float3 base_3, out float baseShare_0, out float3 coat_0, out float coatShare_0)
{
    float3 reflectionNormal_0 = ReflectionNormal_0(surface_10, view_33);
    base_3 = DominantDirection_0(reflectionNormal_0, reflect(- view_33, reflectionNormal_0), surface_10.roughness_11);
    float coatStrength_0;
    float3 _S1227 = ClearcoatReflected_0(surface_10, view_33, coatStrength_0);
    coat_0 = _S1227;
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
    float _S1228;
    if(traced_1)
    {
        _S1228 = TracedShare_1(surface_10.roughness_11, Luminance_0(EnvironmentSpecular_0(surface_10, view_33)) * surface_10.occlusion_1);
    }
    else
    {
        _S1228 = 0.0f;
    }
    baseShare_0 = _S1228;
    if(traced_1)
    {
        traced_1 = (surface_10.clearcoat_1) > 0.0f;
    }
    else
    {
        traced_1 = false;
    }
    if(traced_1)
    {
        _S1228 = TracedShare_1(surface_10.clearcoatRoughness_0, coatStrength_0);
    }
    else
    {
        _S1228 = 0.0f;
    }
    coatShare_0 = _S1228;
    return;
}

float3 TransmittedRay_0(float3 normal_30, float3 view_34, float ior_2)
{
    float3 _S1229 = - view_34;
    float3 ray_1 = refract(_S1229, normal_30, 1.0f / max(ior_2, 9.9999997473787516e-05f));
    float3 ray_2;
    if((dot(ray_1, ray_1)) == 0.0f)
    {
        ray_2 = _S1229;
    }
    else
    {
        ray_2 = ray_1;
    }
    return normalize(ray_2);
}

bool TransmissionSolid_0(float thickness_2)
{
    bool _S1230;
    if(thickness_2 > 0.0f)
    {
        _S1230 = true;
    }
    else
    {
        _S1230 = ((gPushConstants_0.traced_0) & 16U) != 0U;
    }
    return _S1230;
}

float3 TransmittedLobeRay_0(float3 normal_31, float3 view_35, float roughness_17, float ior_3, bool solid_0, uint sample_5)
{
    float3 sharp_0 = TransmittedRay_0(normal_31, view_35, ior_3);
    float _S1231 = max(roughness_17 * roughness_17, 0.0010000000474974513f);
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
    float3 local_2 = normalize(float3(dot(view_35, tangent_4), dot(view_35, bitangent_1), max(dot(view_35, normal_31), 9.9999997473787516e-05f)));
    float2 u_3 = TracedRandom_0(gFragmentPixel_0, TracedFrame_0() * 3U + sample_5);
    u_3[int(0)] = u_3[int(0)] * 0.97000002861022949f;
    float3 h_1 = TracedVisibleNormal_0(local_2, _S1231, u_3);
    float3 _S1232 = - view_35;
    float3 into_1 = refract(_S1232, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_31), 1.0f / max(ior_3, 9.9999997473787516e-05f));
    bool _S1233;
    if((dot(into_1, into_1)) == 0.0f)
    {
        _S1233 = true;
    }
    else
    {
        _S1233 = (dot(into_1, normal_31)) >= 0.0f;
    }
    if(_S1233)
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
    float3 through_6 = refract(into_2, normal_31, ior_3);
    if((dot(through_6, through_6)) == 0.0f)
    {
        into_0 = _S1232;
    }
    else
    {
        into_0 = normalize(through_6);
    }
    return into_0;
}

float TransmittedTracedShare_0(float roughness_18, float ior_4)
{
    return TracedShare_0(roughness_18 * saturate(ior_4 * 2.0f - 2.0f));
}

float TransmittedInView_0(float3 _S1234, uint _S1235, uint _S1236, out float2 _S1237)
{
    float4 clip_18 = mul(gSetView_gViewData_0[_S1235][_S1236].viewProjection_1, float4(_S1234, 1.0f));
    float _S1238 = clip_18.w;
    float2 _S1239;
    if(_S1238 > 0.0f)
    {
        _S1239 = clip_18.xy / _S1238 * 0.5f + 0.5f;
    }
    else
    {
        _S1239 = (float2)-1.0f;
    }
    _S1237 = _S1239;
    float2 _S1240 = min(_S1239, 1.0f - _S1239);
    return saturate(min(_S1240.x, _S1240.y) / 0.05000000074505806f);
}

bool TransmittedTraced_0(float3 normal_32, float3 view_36, float3 position_40, float roughness_19, float ior_5, float thickness_3, uint viewId_5, uint sample_6, out float3 direction_21)
{
    float3 ray_3 = TransmittedRay_0(normal_32, view_36, ior_5);
    direction_21 = TransmittedLobeRay_0(normal_32, view_36, roughness_19, ior_5, TransmissionSolid_0(thickness_3), sample_6);
    float2 local_3;
    bool _S1241;
    if(TracedRefractionsOn_0())
    {
        _S1241 = !TracedGlossyHere_0();
    }
    else
    {
        _S1241 = false;
    }
    if(_S1241)
    {
        if((TransmittedTracedShare_0(roughness_19, ior_5)) > 0.0f)
        {
            _S1241 = true;
        }
        else
        {
            _S1241 = (TransmittedInView_0(position_40 + ray_3 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_3)) < 1.0f;
        }
    }
    else
    {
        _S1241 = false;
    }
    return _S1241;
}

struct TracedCone_0
{
    float width_3;
    float spread_13;
};

TracedCone_0 TracedPixelCone_0(float3 position_41)
{
    StructuredBuffer<ViewData_0 > _S1242 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1243 = gShadingViewId_0;
    float4 clip_19 = mul(_S1242[_S1243].viewProjection_1, float4(position_41, 1.0f));
    float3 ndc_3 = clip_19.xyz / clip_19.w;
    float4 beside_2 = mul(_S1242[_S1243].inverseViewProjection_1, float4(ndc_3.x, ndc_3.y + 2.0f / max(_S1242[_S1243].viewport_0.w, 1.0f), ndc_3.z, 1.0f));
    TracedCone_0 cone_3;
    float _S1244 = max(distance(beside_2.xyz / beside_2.w, position_41), 9.99999997475242708e-07f);
    cone_3.width_3 = _S1244;
    cone_3.spread_13 = _S1244 / max(distance(_S1242[_S1243].eyePosition_0.xyz, position_41), 9.99999997475242708e-07f);
    return cone_3;
}

float3 TracedAboveGeometry_0(float3 direction_22, float3 geometryNormal_9)
{
    float below_9 = dot(direction_22, geometryNormal_9) - 0.019999999552965164f;
    float3 _S1245;
    if(below_9 < 0.0f)
    {
        _S1245 = normalize(direction_22 - geometryNormal_9 * below_9);
    }
    else
    {
        _S1245 = direction_22;
    }
    return _S1245;
}

float GlassRounding_0(float3 position_42, float3 origin_11)
{
    float3 _S1246 = max(abs(position_42), abs(origin_11));
    return 9.9999997473787516e-06f * max(max(_S1246.x, max(_S1246.y, _S1246.z)), 1.0f);
}

uint GlassSurfaceCount_0()
{
    uint count_5 = ((gPushConstants_0.traced_0) >> 10U) & 15U;
    uint _S1247;
    if(count_5 == 0U)
    {
        _S1247 = 8U;
    }
    else
    {
        _S1247 = min(count_5, 15U);
    }
    return _S1247;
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
    float3 position_43;
    float3 geometryNormal_10;
    float3 normal_33;
    float3 view_37;
    float alpha_1;
    float push_0;
    float3 through_7;
    float3 direction_23;
    bool drawn_3;
};

TracedLobe_0 TracedLobeNone_0()
{
    TracedLobe_0 lobe_1;
    float3 _S1248 = (float3)0.0f;
    lobe_1.position_43 = _S1248;
    float3 _S1249 = float3(0.0f, 0.0f, 1.0f);
    lobe_1.geometryNormal_10 = _S1249;
    lobe_1.normal_33 = _S1249;
    lobe_1.view_37 = _S1249;
    lobe_1.alpha_1 = 1.0f;
    lobe_1.push_0 = 0.0f;
    lobe_1.through_7 = _S1248;
    lobe_1.direction_23 = _S1249;
    lobe_1.drawn_3 = false;
    return lobe_1;
}

static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;

struct TracedIndirectRequest_0
{
    bool wanted_0;
    float3 position_44;
    float3 normal_34;
    float3 direction_24;
    float roughness_20;
    float3 nearNormal_0;
    float nearBias_0;
    float width_4;
    float3 diffuse_1;
    float3 specular_2;
};

TracedIndirectRequest_0 TracedIndirectNone_0()
{
    float3 _S1250 = (float3)0.0f;
    TracedIndirectRequest_0 request_0;
    request_0.wanted_0 = false;
    request_0.position_44 = _S1250;
    request_0.normal_34 = _S1250;
    request_0.direction_24 = _S1250;
    request_0.roughness_20 = 0.0f;
    request_0.nearNormal_0 = _S1250;
    request_0.nearBias_0 = 0.0f;
    request_0.width_4 = 0.0f;
    request_0.diffuse_1 = _S1250;
    request_0.specular_2 = _S1250;
    request_0.wanted_0 = false;
    return request_0;
}

bool GlassReflectionsOn_0()
{
    bool _S1251;
    if(!Skipped_0(1024U))
    {
        _S1251 = ((gPushConstants_0.traced_0) & 262144U) != 0U;
    }
    else
    {
        _S1251 = false;
    }
    return _S1251;
}

float TracedConeLevel_0(TextureView_0 view_38, float4  texCoords_0[int(3)], float worldArea_0, float width_5)
{
    float2 uv0_0 = ViewTexCoord_0(view_38, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_38, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_38, texCoords_0[int(2)]);
    float _S1252 = uv0_0.x;
    float _S1253 = uv0_0.y;
    float uvArea_0 = abs((uv1_1.x - _S1252) * (uv2_0.y - _S1253) - (uv2_0.x - _S1252) * (uv1_1.y - _S1253)) * 0.5f;
    uint textureWidth_0;
    uint textureHeight_0;
    uint levels_0;
    gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(view_38.textureId_0)].GetDimensions(0U, textureWidth_0, textureHeight_0, levels_0);
    return log2(max(width_5 * sqrt(uvArea_0 * float(textureWidth_0) * float(textureHeight_0) / max(worldArea_0, 9.999999960041972e-13f)), 1.0f)) + gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0;
}

float4 TracedSample_0(uint viewId_6, float4  texCoords_1[int(3)], float3 weights_2, float worldArea_1, float width_6)
{
    TextureView_0 view_39 = gSetMaterial_gTextureViews_0.Load(viewId_6);
    float2 _S1254 = ViewTexCoord_0(view_39, texCoords_1[int(0)] * weights_2.x + texCoords_1[int(1)] * weights_2.y + texCoords_1[int(2)] * weights_2.z);
    float _S1255 = TracedConeLevel_0(view_39, texCoords_1, worldArea_1, width_6);
    float4 _S1256 = SampleViewLevel_0(view_39, _S1254, _S1255);
    return _S1256;
}

uint ShadowHash_0(uint2 v_8)
{
    uint2 _S1257 = v_8 * 1664525U + 1013904223U;
    uint2 _S1258 = _S1257;
    _S1258[int(0)] = _S1258[int(0)] + _S1257.y * 1664525U;
    _S1258[int(1)] = _S1258[int(1)] + _S1258.x * 1664525U;
    uint2 _S1259 = _S1258 ^ (_S1258 >> 16U);
    _S1258 = _S1259;
    _S1258[int(0)] = _S1258[int(0)] + _S1259.y * 1664525U;
    _S1258[int(1)] = _S1258[int(1)] + _S1258.x * 1664525U;
    uint2 _S1260 = _S1258 ^ (_S1258 >> 16U);
    _S1258 = _S1260;
    return (_S1260.x) ^ (_S1260.y);
}

struct EmitterRandom_0
{
    uint state_0;
};

EmitterRandom_0 EmitterRandomAt_0(uint2 place_13, uint seed_5)
{
    EmitterRandom_0 random_3;
    random_3.state_0 = ShadowHash_0(place_13 ^ uint2(seed_5 * 2654435769U, seed_5 * 2246822507U));
    return random_3;
}

float EmitterRandom_Next_0(inout EmitterRandom_0 this_0)
{
    uint _S1261 = this_0.state_0 * 747796405U + 2891336453U;
    this_0.state_0 = _S1261;
    uint word_1 = ((_S1261 >> ((_S1261 >> 28U) + 4U)) ^ _S1261) * 277803737U;
    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}

float3 TracedLobeReflection_0(float3 normal_35, float3 view_40, float alpha_2, float2 u_4)
{
    float3 _S1262;
    if((abs(normal_35.z)) < 0.99900001287460327f)
    {
        _S1262 = cross(float3(0.0f, 0.0f, 1.0f), normal_35);
    }
    else
    {
        _S1262 = cross(float3(1.0f, 0.0f, 0.0f), normal_35);
    }
    float3 tangent_5 = normalize(_S1262);
    float3 bitangent_2 = cross(normal_35, tangent_5);
    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_40, tangent_5), dot(view_40, bitangent_2), max(dot(view_40, normal_35), 9.9999997473787516e-05f))), alpha_2, u_4);
    float3 _S1263 = - view_40;
    float3 direction_25 = reflect(_S1263, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_35);
    if((dot(direction_25, normal_35)) > 0.0f)
    {
        _S1262 = direction_25;
    }
    else
    {
        _S1262 = reflect(_S1263, normal_35);
    }
    return _S1262;
}

struct GlassPath_0
{
    float3 origin_12;
    float3 direction_26;
    float3 throughput_0;
    bool inside_2;
    float3 attenuationColor_2;
    float attenuationDistance_1;
};

bool TracedMirror_0(inout GlassPath_0 path_0, BvhHit_0 hit_12, uint bounce_3, float coneWidth_0, out TracedLobe_0 lobe_2)
{
    lobe_2 = TracedLobeNone_0();
    bool _S1264;
    if(!BvhHitSomething_0(hit_12))
    {
        _S1264 = true;
    }
    else
    {
        _S1264 = hit_12.capped_0;
    }
    if(_S1264)
    {
        _S1264 = true;
    }
    else
    {
        if(!hit_12.frontFace_0)
        {
            _S1264 = ((hit_12.flags_3) & 1U) == 0U;
        }
        else
        {
            _S1264 = false;
        }
    }
    if(_S1264)
    {
        return false;
    }
    uint _S1265 = (hit_12.flags_3) >> 8U;
    float _S1266 = gSetMaterial_gMaterialData_0[_S1265].metallic_0;
    if((gSetMaterial_gMaterialData_0[_S1265].metallic_0) < 0.5f)
    {
        _S1264 = true;
    }
    else
    {
        _S1264 = ((gSetMaterial_gMaterialData_0[_S1265].flags_0) & 512U) != 0U;
    }
    if(_S1264)
    {
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S1267 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_12.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1268 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_12.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1269 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_12.firstIndex_0 + 2U));
    float _S1270 = hit_12.barycentrics_0.x;
    float _S1271 = hit_12.barycentrics_0.y;
    float _S1272 = 1.0f - _S1270 - _S1271;
    float3 weights_3 = float3(_S1272, _S1270, _S1271);
    float4  texCoords_2[int(3)] = { _S1267.texCoord01_0, _S1268.texCoord01_0, _S1269.texCoord01_0 };
    float3  positions_0[int(3)];
    positions_0[int(0)] = _S1267.position_0;
    positions_0[int(1)] = _S1268.position_0;
    positions_0[int(2)] = _S1269.position_0;
    float3 view_41 = - path_0.direction_26;
    float3 geometryNormal_11;
    if((dot(hit_12.normal_2, view_41)) >= 0.0f)
    {
        geometryNormal_11 = hit_12.normal_2;
    }
    else
    {
        geometryNormal_11 = - hit_12.normal_2;
    }
    float3 normal_36;
    if((hit_12.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_5 = gSetModelInstances_gModelInstances_0[gPushConstants_0.frameIndex_0].Load(hit_12.modelInstance_0);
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
            positions_0[cornerIt_4] = mul(instance_5.modelTransform_0, float4(positions_0[cornerIt_4], 1.0f)).xyz;
            cornerIt_4 = cornerIt_4 + 1U;
        }
        float3 interpolated_0 = _S1267.normal_1 * _S1272 + _S1268.normal_1 * _S1270 + _S1269.normal_1 * _S1271;
        if((dot(interpolated_0, interpolated_0)) > 9.99999993922529029e-09f)
        {
            float3 placed_0 = normalize(mul(instance_5.inverseTransposeModelTransform_0, float4(interpolated_0, 0.0f)).xyz);
            if((dot(placed_0, geometryNormal_11)) < 0.0f)
            {
                normal_36 = - placed_0;
            }
            else
            {
                normal_36 = placed_0;
            }
        }
        else
        {
            normal_36 = geometryNormal_11;
        }
    }
    else
    {
        normal_36 = geometryNormal_11;
    }
    float worldArea_2 = length(cross(positions_0[int(1)] - positions_0[int(0)], positions_0[int(2)] - positions_0[int(0)])) * 0.5f;
    float roughness_21 = gSetMaterial_gMaterialData_0[_S1265].roughness_0;
    uint _S1273 = gSetMaterial_gMaterialData_0[_S1265].flags_0;
    float metallic_4;
    float roughness_22;
    if(((gSetMaterial_gMaterialData_0[_S1265].flags_0) & 32U) != 0U)
    {
        float4 _S1274 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1265].metallicRoughnessView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        float2 sample_7 = _S1274.xy;
        float roughness_23 = roughness_21 * sample_7.x;
        metallic_4 = _S1266 * sample_7.y;
        roughness_22 = roughness_23;
    }
    else
    {
        metallic_4 = _S1266;
        roughness_22 = roughness_21;
    }
    if(metallic_4 < 0.5f)
    {
        _S1264 = true;
    }
    else
    {
        _S1264 = roughness_22 > 0.44999998807907104f;
    }
    if(_S1264)
    {
        return false;
    }
    float3 color_11 = (_S1267.color_1.xyz * _S1272 + _S1268.color_1.xyz * _S1270 + _S1269.color_1.xyz * _S1271) * gSetMaterial_gMaterialData_0[_S1265].color_0.xyz;
    float3 color_12;
    if((_S1273 & 1U) != 0U)
    {
        float4 _S1275 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1265].baseColorView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        color_12 = color_11 * _S1275.xyz;
    }
    else
    {
        color_12 = color_11;
    }
    float3 position_45 = path_0.origin_12 + path_0.direction_26 * hit_12.t_0;
    float3 specular_3 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_12, (float3)metallic_4), 1.0f, roughness_22, max(dot(normal_36, view_41), 9.9999997473787516e-05f));
    float _S1276 = max(roughness_22 * roughness_22, 0.0010000000474974513f);
    EmitterRandom_0 random_4 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_3 * 40503U, 42319U), TracedFrame_0());
    float _S1277 = EmitterRandom_Next_0(random_4);
    float _S1278 = EmitterRandom_Next_0(random_4);
    float2 u_5 = float2(_S1277, _S1278);
    path_0.throughput_0 = path_0.throughput_0 * specular_3;
    path_0.direction_26 = TracedAboveGeometry_0(TracedLobeReflection_0(normal_36, view_41, _S1276, u_5), geometryNormal_11);
    path_0.origin_12 = position_45 + geometryNormal_11 * max(9.9999997473787516e-05f * hit_12.t_0, 9.9999997473787516e-05f);
    lobe_2.position_43 = position_45;
    lobe_2.geometryNormal_10 = geometryNormal_11;
    lobe_2.normal_33 = normal_36;
    lobe_2.view_37 = view_41;
    lobe_2.alpha_1 = _S1276;
    lobe_2.through_7 = path_0.throughput_0;
    lobe_2.direction_23 = path_0.direction_26;
    lobe_2.drawn_3 = true;
    return true;
}

float3 GlassPlacedNormal_0(float3 vertexNormal_0, BvhHit_0 glass_1, uint frameIndex_8)
{
    float3 normal_37;
    if((glass_1.normalInstance_0) != 4294967295U)
    {
        float3 normal_38 = normalize(mul(gSetModelInstances_gModelInstances_0[frameIndex_8].Load(glass_1.normalInstance_0).inverseTransposeModelTransform_0, float4(vertexNormal_0, 0.0f)).xyz);
        float _S1279 = dot(normal_38, glass_1.normal_2);
        if(_S1279 > 0.0f)
        {
            normal_37 = normal_38;
        }
        else
        {
            if(_S1279 < 0.0f)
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

bool GlassFlat_0(float3  normals_0[int(3)], float3  positions_1[int(3)], out float radius_4)
{
    float3 a_8 = normalize(normals_0[int(0)]);
    float3 b_7 = normalize(normals_0[int(1)]);
    float3 c_4 = normalize(normals_0[int(2)]);
    radius_4 = 1.00000001504746622e+30f;
    if(!((min(dot(a_8, b_7), min(dot(b_7, c_4), dot(a_8, c_4)))) < 0.99996191263198853f))
    {
        return true;
    }
    radius_4 = 1.0f / max(max(length(a_8 - b_7) / max(length(positions_1[int(0)] - positions_1[int(1)]), 1.00000000317107685e-30f), max(length(b_7 - c_4) / max(length(positions_1[int(1)] - positions_1[int(2)]), 1.00000000317107685e-30f), length(a_8 - c_4) / max(length(positions_1[int(0)] - positions_1[int(2)]), 1.00000000317107685e-30f))), 1.00000000317107685e-30f);
    return false;
}

float GlassPlacedScale_0(BvhHit_0 glass_2, uint frameIndex_9)
{
    if((glass_2.normalInstance_0) == 4294967295U)
    {
        return 1.0f;
    }
    ModelInstance_0 _S1280 = gSetModelInstances_gModelInstances_0[frameIndex_9].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S1280.modelTransform_0[int(0)].xyz, _S1280.modelTransform_0[int(1)].xyz, _S1280.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}

struct GlassSurface_0
{
    float3 position_46;
    float3 normal_39;
    bool flat_0;
    float radius_5;
    uint normalInstance_1;
    MaterialData_0 material_0;
    float4 texCoord01_9;
    float3 vertexColor_0;
    float ior_6;
    float f0_5;
    float eps_0;
};

GlassSurface_0 GlassSurfaceAt_0(float3 origin_13, float3 direction_27, BvhHit_0 glass_3, uint frameIndex_10)
{
    GlassSurface_0 surface_11;
    surface_11.position_46 = origin_13 + direction_27 * glass_3.t_0;
    surface_11.material_0 = gSetMaterial_gMaterialData_0.Load((glass_3.flags_3) >> 8U);
    float3 _S1281 = float3(1.0f - glass_3.barycentrics_0.x - glass_3.barycentrics_0.y, glass_3.barycentrics_0);
    surface_11.texCoord01_9 = (float4)0.0f;
    float3 _S1282 = (float3)0.0f;
    float3  normals_1[int(3)];
    float3  positions_2[int(3)];
    surface_11.vertexColor_0 = _S1282;
    uint cornerIt_5 = 0U;
    float3 vertexNormal_1 = _S1282;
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
        surface_11.texCoord01_9 = surface_11.texCoord01_9 + corner_5.texCoord01_0 * _S1281[cornerIt_5];
        normals_1[cornerIt_5] = corner_5.normal_1;
        positions_2[cornerIt_5] = corner_5.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_5.normal_1 * _S1281[cornerIt_5];
        surface_11.vertexColor_0 = surface_11.vertexColor_0 + corner_5.color_1.xyz * _S1281[cornerIt_5];
        cornerIt_5 = cornerIt_5 + 1U;
        vertexNormal_1 = vertexNormal_2;
    }
    surface_11.normal_39 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_10);
    bool _S1283 = GlassFlat_0(normals_1, positions_2, surface_11.radius_5);
    bool _S1284;
    if(_S1283)
    {
        _S1284 = true;
    }
    else
    {
        _S1284 = (glass_3.normalInstance_0) == 4294967295U;
    }
    surface_11.flat_0 = _S1284;
    if(_S1284)
    {
        surface_11.radius_5 = 1.00000001504746622e+30f;
    }
    else
    {
        surface_11.radius_5 = surface_11.radius_5 * GlassPlacedScale_0(glass_3, frameIndex_10);
    }
    surface_11.normalInstance_1 = glass_3.normalInstance_0;
    float _S1285 = max(surface_11.material_0.specularColor_0.w, 1.0f);
    surface_11.ior_6 = _S1285;
    float _S1286 = (_S1285 - 1.0f) / (_S1285 + 1.0f);
    surface_11.f0_5 = _S1286 * _S1286;
    surface_11.eps_0 = GlassRounding_0(surface_11.position_46, origin_13);
    return surface_11;
}

bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_12, uint frameIndex_11, bool alongPath_0)
{
    if(path_1.inside_2)
    {
        if(alongPath_0)
        {
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_12, surface_12.position_46));
        }
        float3 refracted_0 = refract(path_1.direction_26, surface_12.normal_39, surface_12.ior_6);
        if((dot(refracted_0, refracted_0)) == 0.0f)
        {
            path_1.direction_26 = reflect(path_1.direction_26, surface_12.normal_39);
            path_1.origin_12 = surface_12.position_46 + surface_12.normal_39 * surface_12.eps_0;
            return true;
        }
        float3 refracted_1 = normalize(refracted_0);
        path_1.throughput_0 = path_1.throughput_0 * (1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(refracted_1, - surface_12.normal_39))).x);
        path_1.direction_26 = refracted_1;
        path_1.origin_12 = surface_12.position_46 - surface_12.normal_39 * surface_12.eps_0;
        path_1.inside_2 = false;
        return true;
    }
    float3 color_13 = surface_12.material_0.color_0.xyz * surface_12.vertexColor_0;
    float3 color_14;
    if(((surface_12.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.baseColorView_0);
        float4 _S1287 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_12.texCoord01_9), 0.0f);
        color_14 = color_13 * _S1287.xyz;
    }
    else
    {
        color_14 = color_13;
    }
    float metallic_5;
    if(((surface_12.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.metallicRoughnessView_0);
        float4 _S1288 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_12.texCoord01_9), 0.0f);
        metallic_5 = surface_12.material_0.metallic_0 * _S1288.y;
    }
    else
    {
        metallic_5 = surface_12.material_0.metallic_0;
    }
    float transmission_1;
    if(((surface_12.material_0.flags_0) & 131072U) != 0U)
    {
        transmission_1 = surface_12.material_0.transmission_0.x;
    }
    else
    {
        transmission_1 = 0.0f;
    }
    if(((surface_12.material_0.flags_0) & 262144U) != 0U)
    {
        TextureView_0 textureView_2 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.transmissionView_0);
        float4 _S1289 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_12.texCoord01_9), 0.0f);
        transmission_1 = transmission_1 * _S1289.x;
    }
    float _S1290 = 1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(- path_1.direction_26, surface_12.normal_39))).x;
    float3 _S1291 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_14 * _S1290);
    path_1.throughput_0 = _S1291;
    if(all(_S1291 <= 0.0f))
    {
        return false;
    }
    float _S1292 = surface_12.material_0.transmission_0.y;
    if(!TransmissionSolid_0(_S1292))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S1290;
        path_1.origin_12 = surface_12.position_46 + path_1.direction_26 * surface_12.eps_0;
        return true;
    }
    float thickness_4;
    if(((surface_12.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.thicknessView_0);
        float4 _S1293 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_12.texCoord01_9), 0.0f);
        thickness_4 = _S1292 * _S1293.x;
    }
    else
    {
        thickness_4 = _S1292;
    }
    if((surface_12.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S1294 = gSetModelInstances_gModelInstances_0[frameIndex_11].Load(surface_12.normalInstance_1);
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S1294.modelTransform_0[int(0)].xyz, _S1294.modelTransform_0[int(1)].xyz, _S1294.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
    }
    if(alongPath_0)
    {
        path_1.attenuationColor_2 = surface_12.material_0.attenuationColor_0.xyz;
        path_1.attenuationDistance_1 = surface_12.material_0.transmission_0.z;
    }
    else
    {
        path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(surface_12.material_0.attenuationColor_0.xyz, surface_12.material_0.transmission_0.z, thickness_4);
    }
    path_1.direction_26 = normalize(refract(path_1.direction_26, surface_12.normal_39, 1.0f / surface_12.ior_6));
    path_1.origin_12 = surface_12.position_46 - surface_12.normal_39 * surface_12.eps_0;
    path_1.inside_2 = true;
    return true;
}

bool GiNearAccumulated_0(GiData_0 gi_16)
{
    return ((gi_16.nearGather_0) & 9U) == 1U;
}

struct GiNearSurface_0
{
    float distance_7;
    float3 normal_40;
    float frames_0;
    float mark_0;
};

GiNearSurface_0 GiNearSurfaceUnpack_0(float2 packed_0)
{
    uint bits_2 = asuint(packed_0.y);
    uint code_0 = bits_2 & 131071U;
    GiNearSurface_0 surface_13;
    surface_13.distance_7 = packed_0.x;
    surface_13.normal_40 = GiFromOctahedral_0(float2(float((bits_2 >> 17U) & 63U), float((bits_2 >> 23U) & 63U)) / 63.0f * 2.0f - 1.0f);
    float _S1295;
    if(code_0 < 32768U)
    {
        _S1295 = float(code_0) / 128.0f;
    }
    else
    {
        _S1295 = float(code_0 - 32768U) + 256.0f;
    }
    surface_13.frames_0 = _S1295;
    if((bits_2 & 2147483648U) != 0U)
    {
        _S1295 = 1.0f;
    }
    else
    {
        _S1295 = 0.0f;
    }
    surface_13.mark_0 = _S1295;
    return surface_13;
}

GiNearSurface_0 GiNearSurfaceLoad_0(Texture2D<float4 > surfaces_0, int2 pixel_11)
{
    return GiNearSurfaceUnpack_0(surfaces_0.Load(int3(pixel_11, int(0))).xy);
}

float GiHeld_0(float3 position_47)
{
    uint _S1296 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_4 = 0U;
    float unheld_2 = 1.0f;
    for(;;)
    {
        bool _S1297;
        if(clipIt_4 < _S1296)
        {
            _S1297 = unheld_2 > 0.0f;
        }
        else
        {
            _S1297 = false;
        }
        if(_S1297)
        {
        }
        else
        {
            break;
        }
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_4), position_47);
        clipIt_4 = clipIt_4 + 1U;
        unheld_2 = unheld_3;
    }
    return 1.0f - unheld_2;
}

bool TracedIndirectSeen_0(float3 position_48, float3 normal_41, out float3 light_23)
{
    light_23 = (float3)0.0f;
    StructuredBuffer<ViewData_0 > _S1298 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1299 = gShadingViewId_0;
    GiData_0 gi_17 = GiClip_0(0U);
    bool _S1300;
    if((gi_17.enabled_1) == 0U)
    {
        _S1300 = true;
    }
    else
    {
        _S1300 = !GiNearAccumulated_0(gi_17);
    }
    if(_S1300)
    {
        _S1300 = true;
    }
    else
    {
        _S1300 = (gi_17.nearShow_0) != 0U;
    }
    if(_S1300)
    {
        return false;
    }
    float4 clip_20 = mul(_S1298[_S1299].viewProjection_1, float4(position_48, 1.0f));
    float _S1301 = clip_20.w;
    if(_S1301 <= 0.0f)
    {
        return false;
    }
    float2 _S1302 = _S1298[_S1299].viewport_0.zw;
    float2 _S1303 = _S1298[_S1299].viewport_0.xy;
    float2 at_27 = (clip_20.xy / _S1301 * 0.5f + 0.5f) * _S1302 + _S1303;
    if(any(at_27 < _S1303))
    {
        _S1300 = true;
    }
    else
    {
        _S1300 = any(at_27 >= (_S1303 + _S1302));
    }
    if(_S1300)
    {
        return false;
    }
    int2 _S1304 = int2(at_27);
    uint current_0 = (gi_17.nearFrame_0) & 1U;
    GiNearSurface_0 surface_14 = GiNearSurfaceLoad_0(gSetGlobalTextures_gTextures_0[36U + current_0], _S1304);
    float expected_0 = distance(_S1298[_S1299].eyePosition_0.xyz, position_48);
    if((surface_14.distance_7) < 0.0f)
    {
        _S1300 = true;
    }
    else
    {
        _S1300 = (abs(surface_14.distance_7 - expected_0)) > (0.0099999997764825821f * expected_0);
    }
    if(_S1300)
    {
        _S1300 = true;
    }
    else
    {
        _S1300 = (dot(surface_14.normal_40, normal_41)) < 0.89999997615814209f;
    }
    if(_S1300)
    {
        return false;
    }
    float4 near_0 = gSetGlobalTextures_gTextures_0[38U + current_0].Load(int3(_S1304, int(0)));
    float _S1305 = near_0.w;
    if(!(_S1305 >= 0.10000000149011612f))
    {
        return false;
    }
    light_23 = lerp(EnvironmentIrradiance_0(int(0), normal_41, position_48.y), near_0.xyz / _S1305, (float3)GiHeld_0(position_48));
    return true;
}

float EnvironmentSeenWhole_0(float3 indirect_0, float3 irradiance_2)
{
    float3 _S1306 = (float3)9.99999997475242708e-07f;
    float3 stops_0 = abs(log2(max(indirect_0, _S1306) / max(irradiance_2, _S1306)));
    return 1.0f - smoothstep(0.0f, 0.5f, max(stops_0.x, max(stops_0.y, stops_0.z)));
}

float ReflectionIndirectShare_0(float roughness_24, float whole_0)
{
    return smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_24) * (1.0f - whole_0);
}

float3 GiVoxelCoordinate_0(GiData_0 gi_18, float3 position_49, uint level_8)
{
    return (position_49 - gi_18.volumeOrigin_0.xyz) / (gi_18.volumeOrigin_0.w * float(1U << level_8));
}

uint3 GiLevelVoxels_0(uint3 size_10, uint level_9)
{
    return max((size_10 + (1U << level_9) - 1U) >> level_9, uint3((int3)int(1)));
}

uint3 GiLevelSize_0(GiData_0 gi_19, uint level_10)
{
    return GiLevelVoxels_0(gi_19.volumeSize_0.xyz, level_10);
}

GiSample_0 GiSampleVoxel_0(GiClipView_0 gi_20, int3 at_28)
{
    int4 texel_4 = int4(at_28.x + int(gi_20.volumeImageX_1), at_28.y, at_28.z + int(gi_20.volumeImage_1.w), int(0));
    float4 last_6 = gSetGlobalTextures_gGiVolumes_0[int(4)].Load(texel_4);
    GiSample_0 result_20;
    float _S1307 = last_6.w;
    bool _S1308 = _S1307 > 1.00000001168609742e-07f;
    result_20.valid_1 = _S1308;
    float scale_6;
    if(_S1308)
    {
        scale_6 = 1.0f / _S1307;
    }
    else
    {
        scale_6 = 0.0f;
    }
    result_20.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].Load(texel_4) * scale_6;
    result_20.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].Load(texel_4) * scale_6;
    result_20.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].Load(texel_4) * scale_6;
    result_20.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].Load(texel_4) * scale_6;
    float3 _S1309 = last_6.xyz * scale_6;
    if(result_20.valid_1)
    {
        scale_6 = _S1307;
    }
    else
    {
        scale_6 = 0.0f;
    }
    result_20.last_4 = float4(_S1309, scale_6);
    result_20.inside_0 = true;
    result_20.held_0 = 1.0f;
    return result_20;
}

float GiNearVoxelSize_0(float3 position_50)
{
    uint _S1310 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_5 = 0U;
    float remaining_2 = 1.0f;
    float size_11 = 0.0f;
    for(;;)
    {
        bool _S1311;
        if(clipIt_5 < _S1310)
        {
            _S1311 = remaining_2 > 0.0f;
        }
        else
        {
            _S1311 = false;
        }
        if(_S1311)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_21 = GiClipViewAt_0(clipIt_5);
        float weight_5 = GiClipWeight_0(clip_21, position_50);
        if(weight_5 <= 0.0f)
        {
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float share_12 = remaining_2 * weight_5;
        float size_12 = size_11 + share_12 * clip_21.volumeOrigin_1.w;
        remaining_2 = remaining_2 - share_12;
        size_11 = size_12;
        clipIt_5 = clipIt_5 + 1U;
    }
    if(remaining_2 < 1.0f)
    {
        remaining_2 = size_11 / (1.0f - remaining_2);
    }
    else
    {
        remaining_2 = 0.0f;
    }
    return remaining_2;
}

bool GiHitSample_0(GiData_0 walk_3, float3 position_51, float3 normal_42, float3 from_9, out GiSample_0 sample_8)
{
    float4 _S1312 = (float4)0.0f;
    sample_8.r_6 = _S1312;
    sample_8.g_1 = _S1312;
    sample_8.b_2 = _S1312;
    sample_8.z_0 = _S1312;
    sample_8.last_4 = _S1312;
    sample_8.valid_1 = false;
    sample_8.inside_0 = false;
    sample_8.held_0 = 0.0f;
    uint index_10;
    float4 radiance_12;
    GiVoxel_0 voxel_17;
    uint clipIndex_4;
    bool _S1313 = GiHitVoxelFrom_1(walk_3.clip_0, walk_3.clipCount_0, position_51, normal_42, from_9, index_10, radiance_12, voxel_17, clipIndex_4);
    if(!_S1313)
    {
        return false;
    }
    GiVoxel_0 kept_14 = gSetModelInstances_gGiStaticVoxels_0[index_10];
    bool _S1314;
    if((gSetModelInstances_gGiStaticVoxels_0[index_10].albedo_0) != (voxel_17.albedo_0))
    {
        _S1314 = true;
    }
    else
    {
        _S1314 = (kept_14.normal_0) != (voxel_17.normal_0);
    }
    if(_S1314)
    {
        return false;
    }
    GiClipView_0 clip_22 = GiClipViewAt_0(clipIndex_4);
    uint3 size_13 = clip_22.volumeSize_1.xyz;
    uint local_4 = index_10 - clip_22.voxelFirst_1;
    uint _S1315 = size_13.x;
    uint _S1316 = local_4 % _S1315;
    int _S1317 = int(_S1316);
    uint _S1318 = local_4 / _S1315;
    uint _S1319 = size_13.y;
    uint _S1320 = _S1318 % _S1319;
    int _S1321 = int(_S1320);
    uint _S1322 = local_4 / (_S1315 * _S1319);
    sample_8 = GiSampleVoxel_0(clip_22, int3(_S1317, _S1321, int(_S1322)));
    return sample_8.valid_1;
}

void GiSidesClips_0(float3 position_52, float3 normal_43, out uint  clips_0[int(2)])
{
    clips_0[int(0)] = 4294967295U;
    clips_0[int(1)] = 4294967295U;
    uint _S1323 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_6 = 0U;
    float remaining_3 = 1.0f;
    uint found_3 = 0U;
    for(;;)
    {
        bool _S1324;
        if(clipIt_6 < _S1323)
        {
            _S1324 = remaining_3 > 0.0f;
        }
        else
        {
            _S1324 = false;
        }
        bool _S1325;
        if(_S1324)
        {
            _S1325 = found_3 < 2U;
        }
        else
        {
            _S1325 = false;
        }
        if(_S1325)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_23 = GiClipViewAt_0(clipIt_6);
        float weight_6 = GiClipWeight_0(clip_23, position_52);
        if(weight_6 <= 0.0f)
        {
            clipIt_6 = clipIt_6 + 1U;
            continue;
        }
        float3 _S1326 = float3(clip_23.volumeSize_1.xyz);
        float _S1327 = clip_23.volumeOrigin_1.w;
        float3 _S1328 = (position_52 + normal_43 * (0.5f * _S1327) - clip_23.volumeOrigin_1.xyz) / _S1327;
        float3 coordinate_9 = _S1328;
        coordinate_9[int(0)] = clamp(_S1328.x, 0.5f, _S1326.x - 0.5f) + float(clip_23.volumeImageX_1);
        coordinate_9[int(2)] = clamp(coordinate_9.z, 0.5f, _S1326.z - 0.5f) + float(clip_23.volumeImage_1.w);
        float4 last_7 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], coordinate_9 / float3(clip_23.volumeImage_1.xyz), 0.0f);
        float _S1329 = last_7.w;
        float settled_0;
        if(_S1329 > 1.00000001168609742e-07f)
        {
            settled_0 = 1.0f - GiYoung_0(last_7.z / _S1329);
        }
        else
        {
            settled_0 = 1.0f;
        }
        if(settled_0 <= 0.0f)
        {
            clipIt_6 = clipIt_6 + 1U;
            continue;
        }
        uint _S1330 = found_3 + 1U;
        clips_0[found_3] = clipIt_6;
        remaining_3 = remaining_3 - remaining_3 * weight_6 * settled_0;
        found_3 = _S1330;
        clipIt_6 = clipIt_6 + 1U;
    }
    return;
}

bool GiMarkedApart_0(float4 texel_5)
{
    float _S1331 = texel_5.w;
    float marks_1;
    if(_S1331 > 0.0f)
    {
        marks_1 = texel_5.z / _S1331;
    }
    else
    {
        marks_1 = 0.0f;
    }
    return (fmod(marks_1, 128.0f)) > 32.0f;
}

uint GiSidesPlain_0(GiClipView_0 clip_24)
{
    return (536870912U | (((clip_24.level_1) & 3U) << 27U)) | 16384U;
}

uint GiSidesHeader_0(GiClipView_0 clip_25, int3 base_4)
{
    uint3 parity_1 = uint3(base_4) & 1U;
    return ((536870912U | (((clip_25.level_1) & 3U) << 27U)) | ((((parity_1.x) | ((parity_1.y) << 1U)) | ((parity_1.z) << 2U)) << 8U)) | 255U;
}

bool GiAheadPlaneKnown_0(uint word_2)
{
    return (word_2 >> int(16)) != 0U;
}

float GiAheadPlane_0(uint word_3)
{
    return float((word_3 >> int(16)) - 1U) / 65534.0f * 4.0f - 3.0f;
}

bool GiClipSees_0(GiClipView_0 gi_21, float3 position_53, float3 normal_44, int3 at_29)
{
    uint index_11 = gi_21.voxelFirst_1 + GiVoxelIndex_0(uint3(at_29), gi_21.volumeSize_1.xyz);
    GiVoxel_0 voxel_18 = gSetModelInstances_gGiVoxels_0[index_11];
    float _S1332 = gi_21.volumeOrigin_1.w;
    float3 point_7 = position_53 + normal_44 * (0.10000000149011612f * _S1332);
    uint ahead_2 = gSetModelInstances_gGiAhead_0[index_11];
    float3 _S1333 = GiVoxelApex_0(gi_21, index_11, gSetModelInstances_gGiVoxels_0[index_11], at_29);
    bool _S1334;
    if(((gSetModelInstances_gGiVoxels_0[index_11].albedo_0) >> int(24)) != 0U)
    {
        _S1334 = GiAheadPlaneKnown_0(ahead_2);
    }
    else
    {
        _S1334 = false;
    }
    float3 from_10;
    if(_S1334)
    {
        from_10 = gi_21.volumeOrigin_1.xyz + (float3(at_29) + 0.5f) * _S1332 + GiVoxelNormal_0(voxel_18.normal_0) * ((GiAheadPlane_0(ahead_2) + 0.10000000149011612f) * _S1332);
    }
    else
    {
        from_10 = _S1333;
    }
    bool _S1335 = GiPointSees_0(gi_21, from_10, point_7);
    return _S1335;
}

uint GiSidesMask_0(GiClipView_0 clip_26, float3 position_54, float3 normal_45)
{
    uint3 _S1336 = clip_26.volumeSize_1.xyz;
    float _S1337 = clip_26.volumeOrigin_1.w;
    int3 _S1338 = int3(floor((position_54 + normal_45 * (0.10000000149011612f * _S1337) - clip_26.volumeOrigin_1.xyz) / _S1337));
    bool marked_0 = false;
    uint voxelIt_0 = 0U;
    for(;;)
    {
        bool _S1339;
        if(voxelIt_0 < 27U)
        {
            _S1339 = !marked_0;
        }
        else
        {
            _S1339 = false;
        }
        if(_S1339)
        {
        }
        else
        {
            break;
        }
        int3 at_30 = _S1338 + int3(int(voxelIt_0 % 3U), int(voxelIt_0 / 3U % 3U), int(voxelIt_0 / 9U)) - int(1);
        if(GiInside_0(at_30, _S1336))
        {
            marked_0 = GiMarkedApart_0(gSetGlobalTextures_gGiVolumes_0[int(4)].Load(int4(at_30.x + int(clip_26.volumeImageX_1), at_30.y, at_30.z + int(clip_26.volumeImage_1.w), int(0))));
        }
        else
        {
            marked_0 = false;
        }
        voxelIt_0 = voxelIt_0 + 1U;
    }
    if(!marked_0)
    {
        return GiSidesPlain_0(clip_26);
    }
    int3 _S1340 = int3(floor(GiSidesTap_0(clip_26, position_54, normal_45)));
    uint _S1341 = GiSidesHeader_0(clip_26, _S1340);
    uint cornerIt_6 = 0U;
    uint mask_3 = _S1341;
    for(;;)
    {
        if(cornerIt_6 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 at_31 = _S1340 + int3(int(cornerIt_6 & 1U), int((cornerIt_6 >> int(1)) & 1U), int(cornerIt_6 >> int(2)));
        if(!GiInside_0(at_31, _S1336))
        {
            marked_0 = true;
        }
        else
        {
            bool _S1342 = GiClipSees_0(clip_26, position_54, normal_45, at_31);
            marked_0 = _S1342;
        }
        if(marked_0)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        mask_3 = mask_3 & (~(1U << cornerIt_6));
        cornerIt_6 = cornerIt_6 + 1U;
    }
    return mask_3;
}

GiSeen_0 GiSeenAt_0(float3 position_55, float3 normal_46)
{
    uint  clips_1[int(2)];
    GiSidesClips_0(position_55, normal_46, clips_1);
    GiSeen_0 seen_8;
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
        uint _S1343 = slotIt_2;
        uint _S1344 = slotIt_2;
        uint _S1345;
        if((clips_1[_S1344]) != 4294967295U)
        {
            uint _S1346 = GiSidesMask_0(GiClipViewAt_0(clips_1[_S1344]), position_55, normal_46);
            _S1345 = _S1346;
        }
        else
        {
            _S1345 = 0U;
        }
        seen_8.masks_0[_S1343] = _S1345;
        slotIt_2 = slotIt_2 + 1U;
    }
    return seen_8;
}

uint GiFlagIndex_0(GiData_0 gi_22, uint block_0)
{
    return gi_22.flagFirst_0 + block_0 * 3U;
}

bool GiMovingSurface_0(float3 position_56, float3 normal_47)
{
    uint _S1347 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_7 = 0U;
    for(;;)
    {
        if(clipIt_7 < _S1347)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_23 = GiClip_0(clipIt_7);
        if((gi_23.moving_0) == 0U)
        {
            return false;
        }
        uint3 size_14 = GiLevelSize_0(gi_23, 0U);
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_23, position_56, 0U))), size_14))
        {
            clipIt_7 = clipIt_7 + 1U;
            continue;
        }
        uint3 _S1348 = GiLevelSize_0(gi_23, 2U);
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
            int3 _S1349 = int3(floor(GiVoxelCoordinate_0(gi_23, position_56 + normal_47 * (0.5f * float(stepIt_0) * gi_23.volumeOrigin_0.w), 0U)));
            bool _S1350;
            if(!GiInside_0(_S1349, size_14))
            {
                _S1350 = true;
            }
            else
            {
                _S1350 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_23, GiVoxelIndex_0(uint3(_S1349) >> 2U, _S1348)) + 1U] != (gi_23.frameStamp_0);
            }
            if(_S1350)
            {
                stepIt_0 = stepIt_0 + int(1);
                continue;
            }
            uint index_12 = gi_23.voxelFirst_0 + GiVoxelIndex_0(uint3(_S1349), size_14);
            GiVoxel_0 held_4 = gSetModelInstances_gGiVoxels_0[index_12];
            GiVoxel_0 kept_15 = gSetModelInstances_gGiStaticVoxels_0[index_12];
            bool _S1351;
            if((gSetModelInstances_gGiVoxels_0[index_12].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_12].albedo_0))
            {
                _S1351 = true;
            }
            else
            {
                _S1351 = (held_4.normal_0) != (kept_15.normal_0);
            }
            if(_S1351)
            {
                return true;
            }
            stepIt_0 = stepIt_0 + int(1);
        }
        return false;
    }
    return false;
}

float3 GiSurfaceBias_0(float3 normal_48, float3 view_42, bool moving_4)
{
    uint frameIndex_12 = gPushConstants_0.frameIndex_0;
    bool anchored_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        anchored_0 = (gSetModelInstances_gGi_0[frameIndex_12][int(0)].cacheRayCount_0) != 0U;
    }
    else
    {
        anchored_0 = false;
    }
    if(anchored_0)
    {
        anchored_0 = !moving_4;
    }
    else
    {
        anchored_0 = false;
    }
    float3 _S1352;
    if(anchored_0)
    {
        _S1352 = normal_48 * 0.5f;
    }
    else
    {
        _S1352 = normal_48 * 0.75f + view_42 * 1.5f;
    }
    return _S1352;
}

float3 GiSurfaceBias_1(float3 position_57, float3 normal_49, float3 view_43, out bool moving_5)
{
    bool _S1353 = GiMovingSurface_0(position_57, normal_49);
    moving_5 = _S1353;
    return GiSurfaceBias_0(normal_49, view_43, _S1353);
}

float GiWorldClipLevel_0(float3 position_58)
{
    uint _S1354 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint last_8 = 0U;
    uint clipIt_8 = 0U;
    float remaining_4 = 1.0f;
    float level_11 = 0.0f;
    for(;;)
    {
        bool _S1355;
        if(clipIt_8 < _S1354)
        {
            _S1355 = remaining_4 > 0.0f;
        }
        else
        {
            _S1355 = false;
        }
        if(_S1355)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_27 = GiClipViewAt_0(clipIt_8);
        float weight_7 = GiClipWeight_0(clip_27, position_58);
        if(weight_7 <= 0.0f)
        {
            uint _S1356 = clipIt_8 + 1U;
            last_8 = clip_27.level_1;
            clipIt_8 = _S1356;
            continue;
        }
        float _S1357 = remaining_4 * weight_7;
        float level_12 = level_11 + _S1357 * float(clip_27.level_1);
        remaining_4 = remaining_4 - _S1357;
        level_11 = level_12;
        uint _S1356 = clipIt_8 + 1U;
        last_8 = clip_27.level_1;
        clipIt_8 = _S1356;
    }
    return level_11 + remaining_4 * float(last_8);
}

uint GiWorldBucket_0(float3 normal_50)
{
    if((dot(normal_50, normal_50)) < 0.5f)
    {
        return 6U;
    }
    float3 extent_1 = abs(normal_50);
    float _S1358 = extent_1.x;
    float _S1359 = extent_1.y;
    bool _S1360;
    if(_S1358 >= _S1359)
    {
        _S1360 = _S1358 >= (extent_1.z);
    }
    else
    {
        _S1360 = false;
    }
    uint axis_3;
    if(_S1360)
    {
        axis_3 = 0U;
    }
    else
    {
        if(_S1359 >= (extent_1.z))
        {
            axis_3 = 1U;
        }
        else
        {
            axis_3 = 2U;
        }
    }
    uint _S1361 = axis_3 * 2U;
    if((normal_50[axis_3]) < 0.0f)
    {
        axis_3 = 1U;
    }
    else
    {
        axis_3 = 0U;
    }
    return _S1361 + axis_3;
}

uint GiFinestClipHolding_0(float3 position_59, uint clip_28)
{
    uint clipIt_9 = 0U;
    for(;;)
    {
        if(clipIt_9 < clip_28)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 view_44 = GiClipViewAt_0(clipIt_9);
        if(all((abs(position_59 - view_44.fadeCenter_1.xyz)) < (view_44.fadeExtent_1.xyz)))
        {
            return clipIt_9;
        }
        clipIt_9 = clipIt_9 + 1U;
    }
    return clip_28;
}

uint GiWorldMix_0(uint h_3)
{
    uint _S1362 = (h_3 ^ (h_3 >> int(16))) * 2146121005U;
    uint _S1363 = (_S1362 ^ (_S1362 >> int(15))) * 2221713035U;
    return _S1363 ^ (_S1363 >> int(16));
}

uint GiWorldHash_0(int3 place_14, uint level_13, uint bucket_0)
{
    return GiWorldMix_0((uint(place_14.x) * 73856093U) ^ (GiWorldMix_0((uint(place_14.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_14.z) * 83492791U) ^ (level_13 << int(3))) ^ bucket_0)))));
}

uint GiWorldKey_0(int3 place_15, uint level_14, uint bucket_1)
{
    return (GiWorldMix_0((uint(place_15.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_15.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_15.y) * 2654435761U) ^ (bucket_1 << int(5))) ^ level_14) ^ 2769414579U)))))) | 1U;
}

uint GiWorldCellWord_0(uint cell_4, uint word_4)
{
    return 8U + cell_4 * 37U + word_4;
}

void GiWorldSeed_0(uint cell_5, int3 place_16, uint level_15, uint bucket_2)
{
    uint frameIndex_13 = gPushConstants_0.frameIndex_0;
    uint _S1364 = level_15 + 1U;
    if(_S1364 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {
        return;
    }
    int3 parentPlace_0 = place_16 >> int(1);
    uint _S1365 = GiWorldHash_0(parentPlace_0, _S1364, bucket_2);
    uint _S1366 = GiWorldKey_0(parentPlace_0, _S1364, bucket_2);
    uint _S1367 = gSetModelInstances_gGi_0[frameIndex_13][int(0)].worldCellCount_0;
    uint parent_0 = 4294967295U;
    uint probeIt_0 = 0U;
    for(;;)
    {
        bool _S1368;
        if(probeIt_0 < 16U)
        {
            _S1368 = parent_0 == 4294967295U;
        }
        else
        {
            _S1368 = false;
        }
        if(_S1368)
        {
        }
        else
        {
            break;
        }
        uint index_13 = (_S1365 + probeIt_0) & (_S1367 - 1U);
        uint found_4 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_13, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_13, 0U)] == 0U)
        {
            break;
        }
        if(found_4 == _S1366)
        {
            parent_0 = index_13;
        }
        probeIt_0 = probeIt_0 + 1U;
    }
    if(parent_0 == 4294967295U)
    {
        return;
    }
    uint count_6 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 2U)];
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
        uint _S1369 = 4U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, _S1369)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1369)];
        uint _S1370 = 16U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, _S1370)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1370)];
        wordIt_0 = wordIt_0 + 1U;
    }
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, 2U)] = min(count_6, 64U);
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, 15U)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 15U)];
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_5, 3U)] = min(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 3U)], 64U);
    return;
}

uint GiWorldFind_0(int3 place_17, uint level_16, uint bucket_3, bool insert_0)
{
    uint stalestAge_0;
    uint stalest_0;
    uint _S1371 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;
    uint _S1372 = GiWorldHash_0(place_17, level_16, bucket_3);
    uint key_0 = GiWorldKey_0(place_17, level_16, bucket_3);
    uint stalestAge_1 = 0U;
    uint stalest_1 = 4294967295U;
    uint probeIt_1 = 0U;
    for(;;)
    {
        if(probeIt_1 < 16U)
        {
        }
        else
        {
            break;
        }
        uint index_14 = (_S1372 + probeIt_1) & (_S1371 - 1U);
        uint keyWord_0 = GiWorldCellWord_0(index_14, 0U);
        uint found_5 = gSetModelInstances_gGiWorld_0[keyWord_0];
        if(gSetModelInstances_gGiWorld_0[keyWord_0] == key_0)
        {
            return index_14;
        }
        if(found_5 == 0U)
        {
            if(!insert_0)
            {
                return 4294967295U;
            }
            uint previous_0;
            InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_0], 0U, key_0, previous_0);
            if(previous_0 == 0U)
            {
                uint _S1373;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S1373);
                GiWorldSeed_0(index_14, place_17, level_16, bucket_3);
                return index_14;
            }
            if(previous_0 == key_0)
            {
                return index_14;
            }
            probeIt_1 = probeIt_1 + 1U;
            continue;
        }
        uint age_0 = frame_3 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_14, 1U)];
        if(age_0 > stalestAge_1)
        {
            stalestAge_0 = age_0;
            stalest_0 = index_14;
        }
        else
        {
            stalestAge_0 = stalestAge_1;
            stalest_0 = stalest_1;
        }
        stalestAge_1 = stalestAge_0;
        stalest_1 = stalest_0;
        probeIt_1 = probeIt_1 + 1U;
    }
    if(!insert_0)
    {
        return 4294967295U;
    }
    bool _S1374;
    if(stalest_1 != 4294967295U)
    {
        _S1374 = stalestAge_1 > 0U;
    }
    else
    {
        _S1374 = false;
    }
    if(_S1374)
    {
        uint keyWord_1 = GiWorldCellWord_0(stalest_1, 0U);
        uint old_12 = gSetModelInstances_gGiWorld_0[keyWord_1];
        uint previous_1;
        InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_1], gSetModelInstances_gGiWorld_0[keyWord_1], key_0, previous_1);
        if(previous_1 == old_12)
        {
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_1, 1U)] = frame_3;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_1, 2U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_1, 3U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_1, 14U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_1, 15U)] = 0U;
            stalestAge_0 = 0U;
            for(;;)
            {
                if(stalestAge_0 < 3U)
                {
                }
                else
                {
                    break;
                }
                gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_1, 34U + stalestAge_0)] = 0U;
                stalestAge_0 = stalestAge_0 + 1U;
            }
            stalest_0 = 0U;
            for(;;)
            {
                if(stalest_0 < 9U)
                {
                }
                else
                {
                    break;
                }
                gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_1, 4U + stalest_0)] = 0U;
                stalest_0 = stalest_0 + 1U;
            }
            uint _S1375;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S1375);
            GiWorldSeed_0(stalest_1, place_17, level_16, bucket_3);
            return stalest_1;
        }
        if(previous_1 == key_0)
        {
            return stalest_1;
        }
    }
    uint _S1376;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S1376);
    return 4294967295U;
}

float3 GiWorldWhereOf_0(uint cell_6)
{
    uint first_8 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_6, 34U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_6, 34U)] == 0U)
    {
        return (float3)-2.0f;
    }
    return float3(asfloat(first_8), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_6, 35U)]), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_6, 36U)])) - 1.0f;
}

float GiWorldReach_0(GiClipView_0 clip_29, float3 from_11, float3 to_2)
{
    uint3 size_15 = clip_29.volumeSize_1.xyz;
    float _S1377 = clip_29.volumeOrigin_1.w;
    float3 start_1 = (from_11 - clip_29.volumeOrigin_1.xyz) / _S1377;
    float3 delta_0 = (to_2 - from_11) / _S1377;
    float end_1 = length(delta_0);
    if(end_1 <= 9.99999997475242708e-07f)
    {
        return 1.0f;
    }
    float3 direction_28 = delta_0 / end_1;
    int3 _S1378 = int3(floor(start_1));
    int3 voxel_19 = _S1378;
    vector<bool,3> _S1379 = direction_28 >= 0.0f;
    int3 _S1380 = select(_S1379, (int3)int(1), (int3)int(-1));
    float3 inverse_2 = 1.0f / max(abs(direction_28), (float3)9.99999993922529029e-09f);
    float3 next_4 = select(_S1379, float3(_S1378 + int(1)) - start_1, start_1 - float3(_S1378)) * inverse_2;
    bool clear_1;
    if(!GiInside_0(_S1378, size_15))
    {
        clear_1 = true;
    }
    else
    {
        clear_1 = ((gSetModelInstances_gGiVoxels_0[clip_29.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_19), size_15)].albedo_0) >> int(24)) == 0U;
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
        float _S1381 = min(next_4.x, min(next_4.y, next_4.z));
        if(_S1381 >= end_1)
        {
            break;
        }
        bool _S1382;
        if((next_4.x) < (next_4.y))
        {
            _S1382 = (next_4.x) < (next_4.z);
        }
        else
        {
            _S1382 = false;
        }
        if(_S1382)
        {
            next_4[int(0)] = next_4[int(0)] + inverse_2.x;
            voxel_19[int(0)] = voxel_19[int(0)] + _S1380.x;
        }
        else
        {
            if((next_4.y) < (next_4.z))
            {
                next_4[int(1)] = next_4[int(1)] + inverse_2.y;
                voxel_19[int(1)] = voxel_19[int(1)] + _S1380.y;
            }
            else
            {
                next_4[int(2)] = next_4[int(2)] + inverse_2.z;
                voxel_19[int(2)] = voxel_19[int(2)] + _S1380.z;
            }
        }
        if(!GiInside_0(voxel_19, size_15))
        {
            return 1.0f;
        }
        GiVoxel_0 found_6 = gSetModelInstances_gGiVoxels_0[clip_29.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_19), size_15)];
        if(((gSetModelInstances_gGiVoxels_0[clip_29.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_19), size_15)].albedo_0) >> int(24)) != 0U)
        {
            bool _S1383;
            if(!clear_1)
            {
                _S1383 = (dot(GiVoxelNormal_0(found_6.normal_0), direction_28)) > -0.5f;
            }
            else
            {
                _S1383 = false;
            }
            if(_S1383)
            {
                stepIt_1 = stepIt_1 + 1U;
                continue;
            }
            return _S1381 / end_1;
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
        uint _S1384 = wordIt_1 * 2U;
        halves_0[_S1384] = pair_0.x;
        halves_0[_S1384 + 1U] = pair_0.y;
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
        uint _S1385 = faceIt_0 * 3U;
        faces_2[faceIt_0] = float3(halves_0[_S1385], halves_0[_S1385 + 1U], halves_0[_S1385 + 2U]);
        faceIt_0 = faceIt_0 + 1U;
    }
    return;
}

void GiWorldLoadFaces_0(uint cell_7, out float3  faces_3[int(6)], uint first_9)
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
        uint _S1386 = wordIt_2 / 4U;
        uint _S1387 = wordIt_2 % 4U;
        uint _S1388;
        if(wordIt_2 < 9U)
        {
            _S1388 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_7, first_9 + wordIt_2)];
        }
        else
        {
            _S1388 = 0U;
        }
        words_1[_S1386][_S1387] = _S1388;
        wordIt_2 = wordIt_2 + 1U;
    }
    GiCacheUnpackFaces_0(words_1, faces_3);
    return;
}

float GiWorldLevelFaces_0(float3 position_60, float3 normal_51, uint bucket_4, uint level_17, GiClipView_0 clip_30, float3 lifted_0, float lift_0, float share_13, inout float3  sum_3[int(6)])
{
    float side_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_17);
    float3 coordinate_10 = position_60 / side_0 - 0.5f;
    int3 _S1389 = int3(floor(coordinate_10));
    float3 _S1390 = coordinate_10 - float3(_S1389);
    uint _S1391 = min(bucket_4, 5U) / 2U;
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
    uint cornerIt_7 = 0U;
    float weightSum_0 = 0.0f;
    for(;;)
    {
        if(cornerIt_7 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_6 = int3(int(cornerIt_7 & 1U), int((cornerIt_7 >> int(1)) & 1U), int(cornerIt_7 >> int(2)));
        float3 weights_4 = lerp(1.0f - _S1390, _S1390, float3(corner_6));
        weights_4[_S1391] = 1.0f;
        float weight_8 = weights_4.x * weights_4.y * weights_4.z;
        if(weight_8 <= 0.0f)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        int3 _S1392 = _S1389 + corner_6;
        uint cell_8 = GiWorldFind_0(_S1392, level_17, bucket_4, false);
        if(cell_8 == 4294967295U)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        float3 where_0 = GiWorldWhereOf_0(cell_8);
        float3 where_1;
        if((where_0.x) < -1.0f)
        {
            where_1 = (float3)0.5f;
        }
        else
        {
            where_1 = where_0;
        }
        float weight_9 = weight_8 * saturate((0.75f - abs(coordinate_10[_S1391] + 0.5f - float(_S1389[_S1391] + corner_6[_S1391]) - where_1[_S1391])) / 0.5f);
        if(weight_9 <= 0.0f)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        float weight_10 = weight_9 * min(float(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 3U)]) / 16.0f, 1.0f) * saturate((192.0f - float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 1U)])) / 128.0f);
        if(weight_10 <= 0.0f)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        float3 target_0 = (float3(_S1392) + where_1) * side_0;
        float weight_11 = weight_10 * GiWorldReach_0(clip_30, lifted_0, target_0 + normal_51 * (lift_0 - dot(target_0 - position_60, normal_51)));
        if(weight_11 <= 0.0f)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        float3  cellFaces_0[int(6)];
        GiWorldLoadFaces_0(cell_8, cellFaces_0, 16U);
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
            levelSum_0[faceIt_1] = levelSum_0[faceIt_1] + cellFaces_0[faceIt_1] * weight_11;
            faceIt_1 = faceIt_1 + 1U;
        }
        weightSum_0 = weightSum_0 + weight_11;
        cornerIt_7 = cornerIt_7 + 1U;
    }
    if(!(weightSum_0 > 9.9999997473787516e-05f))
    {
        return 0.0f;
    }
    float covered_2 = saturate(weightSum_0);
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
        sum_3[faceIt_1] = sum_3[faceIt_1] + levelSum_0[faceIt_1] * (share_13 * covered_2 / weightSum_0);
        faceIt_1 = faceIt_1 + 1U;
    }
    return covered_2;
}

bool GiWorldFaces_0(float3 position_61, float3 normal_52, out float3  faces_4[int(6)], out float confidence_0)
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
    uint frameIndex_14 = gPushConstants_0.frameIndex_0;
    bool _S1393;
    if(Skipped_0(4U))
    {
        _S1393 = true;
    }
    else
    {
        _S1393 = (gSetModelInstances_gGi_0[frameIndex_14][int(0)].worldOn_0) == 0U;
    }
    if(_S1393)
    {
        return false;
    }
    uint _S1394 = gSetModelInstances_gGi_0[frameIndex_14][int(0)].worldLevelCount_0 - 1U;
    float _S1395 = min(GiWorldClipLevel_0(position_61), float(_S1394));
    uint _S1396 = GiWorldBucket_0(normal_52);
    uint lower_0 = uint(floor(_S1395));
    float _S1397 = _S1395 - float(lower_0);
    GiClipView_0 clip_31 = GiClipViewAt_0(GiFinestClipHolding_0(position_61, gSetModelInstances_gGi_0[frameIndex_14][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_31.volumeOrigin_1.w;
    float3 _S1398 = position_61 + normal_52 * lift_1;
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
        uint _S1399 = min(lower_0 + passIt_0, _S1394);
        float share_14;
        if(passIt_0 == 0U)
        {
            share_14 = 1.0f - _S1397;
        }
        else
        {
            share_14 = _S1397;
        }
        if(share_14 <= 0.0f)
        {
            passIt_0 = passIt_0 + 1U;
            continue;
        }
        float _S1400 = GiWorldLevelFaces_0(position_61, normal_52, _S1396, _S1399, clip_31, _S1398, lift_1, share_14, faces_4);
        confidence_0 = confidence_0 + share_14 * _S1400;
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

GiSample_0 GiWorldBlend_0(GiSample_0 sample_9, float3 position_62, float3 normal_53)
{
    GiSample_0 _S1401 = sample_9;
    float3  faces_5[int(6)];
    float confidence_1;
    bool _S1402 = GiWorldFaces_0(position_62, normal_53, faces_5, confidence_1);
    if(!_S1402)
    {
        return _S1401;
    }
    float keep_0;
    if(_S1401.valid_1)
    {
        keep_0 = 1.0f - confidence_1;
    }
    else
    {
        keep_0 = 0.0f;
    }
    float take_0 = 1.0f - keep_0;
    _S1401.r_6 = _S1401.r_6 * keep_0 + float4(faces_5[int(0)].x, faces_5[int(1)].x, faces_5[int(2)].x, faces_5[int(3)].x) * take_0;
    _S1401.g_1 = _S1401.g_1 * keep_0 + float4(faces_5[int(0)].y, faces_5[int(1)].y, faces_5[int(2)].y, faces_5[int(3)].y) * take_0;
    _S1401.b_2 = _S1401.b_2 * keep_0 + float4(faces_5[int(0)].z, faces_5[int(1)].z, faces_5[int(2)].z, faces_5[int(3)].z) * take_0;
    _S1401.z_0 = _S1401.z_0 * keep_0 + float4(faces_5[int(4)].x, faces_5[int(5)].x, faces_5[int(4)].y, faces_5[int(5)].y) * take_0;
    _S1401.last_4.xy = _S1401.last_4.xy * keep_0 + float2(faces_5[int(4)].z, faces_5[int(5)].z) * take_0;
    _S1401.valid_1 = true;
    return _S1401;
}

GiSample_0 GiSampleSurface_0(float3 position_63, float3 normal_54, float3 view_45, GiSeen_0 seen_9, bool retry_0, out bool moving_6, bool world_0)
{
    float3 bias_4 = GiSurfaceBias_1(position_63, normal_54, view_45, moving_6);
    GiSample_0 sample_10 = GiSampleAt_0(position_63, normal_54, bias_4, seen_9);
    bool _S1403;
    if(retry_0)
    {
        _S1403 = !sample_10.valid_1;
    }
    else
    {
        _S1403 = false;
    }
    if(_S1403)
    {
        _S1403 = sample_10.inside_0;
    }
    else
    {
        _S1403 = false;
    }
    GiSample_0 sample_11;
    if(_S1403)
    {
        sample_11 = GiSampleAt_0(position_63, normal_54, bias_4 * 2.0f, seen_9);
    }
    else
    {
        sample_11 = sample_10;
    }
    if(world_0)
    {
        _S1403 = !moving_6;
    }
    else
    {
        _S1403 = false;
    }
    if(_S1403)
    {
        GiSample_0 _S1404 = GiWorldBlend_0(sample_11, position_63, normal_54);
        sample_11 = _S1404;
    }
    return sample_11;
}

void GiMarkSeenHit_0(float3 position_64, float3 bias_5, float width_7)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) == 0U)
    {
        return;
    }
    uint _S1405 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_10 = 0U;
    float remaining_5 = 1.0f;
    for(;;)
    {
        bool _S1406;
        if(clipIt_10 < _S1405)
        {
            _S1406 = remaining_5 > 0.0f;
        }
        else
        {
            _S1406 = false;
        }
        if(_S1406)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_32 = GiClipViewAt_0(clipIt_10);
        float weight_12 = GiClipWeight_0(clip_32, position_64);
        if(weight_12 <= 0.0f)
        {
            clipIt_10 = clipIt_10 + 1U;
            continue;
        }
        float remaining_6 = remaining_5 - remaining_5 * weight_12;
        uint period_0;
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clipIt_10].cacheSeenFrameCount_0) >= 8U)
        {
            period_0 = 8U;
        }
        else
        {
            period_0 = 1U;
        }
        float _S1407 = clip_32.volumeOrigin_1.w;
        bool _S1408;
        if(width_7 > _S1407)
        {
            _S1408 = true;
        }
        else
        {
            uint _S1409 = clip_32.frameStamp_1 % period_0;
            _S1408 = _S1409 != 0U;
        }
        if(_S1408)
        {
            remaining_5 = remaining_6;
            clipIt_10 = clipIt_10 + 1U;
            continue;
        }
        int3 _S1410 = int3(floor((position_64 + bias_5 * _S1407 - clip_32.volumeOrigin_1.xyz) / _S1407 / 4.0f));
        uint3 blocks_0 = GiLevelVoxels_0(clip_32.volumeSize_1.xyz, 2U);
        if(!GiInside_0(_S1410, blocks_0))
        {
            remaining_5 = remaining_6;
            clipIt_10 = clipIt_10 + 1U;
            continue;
        }
        uint index_15 = clip_32.flagFirst_1 + GiVoxelIndex_0(uint3(_S1410), blocks_0) * 3U + 2U;
        if(gSetModelInstances_gGiFlags_0[index_15] != (clip_32.frameStamp_1))
        {
            gSetModelInstances_gGiFlags_0[index_15] = clip_32.frameStamp_1;
        }
        remaining_5 = remaining_6;
        clipIt_10 = clipIt_10 + 1U;
    }
    return;
}

float GiLookupTrust_0(GiSample_0 sample_12)
{
    float _S1411;
    if(sample_12.valid_1)
    {
        _S1411 = saturate(sample_12.last_4.w / 0.20000000298023224f);
    }
    else
    {
        _S1411 = 0.0f;
    }
    return _S1411;
}

GiScreen_0 GiScreenNone_0()
{
    float4x4 _S1412 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1413 = (float4)0.0f;
    ViewData_0 _S1414 = { _S1412, _S1413, _S1412, _S1413, _S1412, _S1413, _S1413, 0.0f, 0.0f, 0.0f, 0U, 0U, 0U, 0U, 0U };
    int2 _S1415 = (int2)int(0);
    float3 _S1416 = (float3)0.0f;
    GiScreen_0 screen_6;
    screen_6.valid_0 = false;
    screen_6.view_12 = _S1414;
    screen_6.pixel_0 = _S1415;
    screen_6.position_8 = _S1416;
    screen_6.normal_11 = _S1416;
    screen_6.metersPerPixel_0 = 0.0f;
    screen_6.turn_0 = 0U;
    screen_6.around_0 = _S1416;
    screen_6.valid_0 = false;
    screen_6.around_0 = (float3)-1.0f;
    return screen_6;
}

struct EmitterReservoir_0
{
    uint triangle_0;
    float2 barycentrics_2;
    float target_1;
    float weight_13;
    float count_7;
    uint age_1;
};

EmitterReservoir_0 EmitterEmpty_0()
{
    EmitterReservoir_0 reservoir_0;
    reservoir_0.triangle_0 = 4294967295U;
    reservoir_0.barycentrics_2 = (float2)0.0f;
    reservoir_0.target_1 = 0.0f;
    reservoir_0.weight_13 = 0.0f;
    reservoir_0.count_7 = 0.0f;
    reservoir_0.age_1 = 0U;
    return reservoir_0;
}

float EmitterCosineLess_0(float sinA_0, float cosA_0, float sinB_0, float cosB_0)
{
    float _S1417;
    if(cosA_0 > cosB_0)
    {
        _S1417 = 1.0f;
    }
    else
    {
        _S1417 = cosA_0 * cosB_0 + sinA_0 * sinB_0;
    }
    return _S1417;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{
    float _S1418;
    if(cosA_1 > cosB_1)
    {
        _S1418 = 0.0f;
    }
    else
    {
        _S1418 = sinA_1 * cosB_1 - cosA_1 * sinB_1;
    }
    return _S1418;
}

float EmitterImportance_0(EmitterNode_0 node_0, float3 position_65, float3 normal_55)
{
    float3 _S1419 = node_0.low_0.xyz;
    float3 _S1420 = node_0.high_0.xyz;
    float3 offset_7 = position_65 - (_S1419 + _S1420) * 0.5f;
    float distance2_0 = dot(offset_7, offset_7);
    float3 extent_2 = (_S1420 - _S1419) * 0.5f;
    float radius2_0 = dot(extent_2, extent_2);
    float3 toSurface_0 = offset_7 * rsqrt(max(distance2_0, 1.00000000317107685e-30f));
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
    float cosIncident_0 = - dot(normal_55, toSurface_0);
    float sinIncident_0 = sqrt(max(1.0f - cosIncident_0 * cosIncident_0, 0.0f));
    float cosReceived_0;
    if((dot(normal_55, normal_55)) > 0.5f)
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

uint EmitterPickBy_0(inout EmitterRandom_0 random_5, bool one_0, float number_0, float3 position_66, float3 normal_56, out float probability_0)
{
    probability_0 = 1.0f;
    uint node_1 = 0U;
    float u_6 = number_0;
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
        uint bits_3 = asuint(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(node_1).axis_0.w);
        if((bits_3 & 2147483648U) != 0U)
        {
            return bits_3 & 1073741823U;
        }
        uint second_0 = bits_3 & 1073741823U;
        uint _S1421 = node_1 + 1U;
        float first_10 = EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1421), position_66, normal_56);
        float _S1422 = first_10 + EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_0), position_66, normal_56);
        if(!(_S1422 > 0.0f))
        {
            break;
        }
        float share_15 = first_10 / _S1422;
        float u_7;
        if(!one_0)
        {
            float _S1423 = EmitterRandom_Next_0(random_5);
            u_7 = _S1423;
        }
        else
        {
            u_7 = u_6;
        }
        float u_8;
        if(u_7 < share_15)
        {
            probability_0 = probability_0 * share_15;
            u_8 = u_7 / share_15;
            node_1 = _S1421;
        }
        else
        {
            float _S1424 = 1.0f - share_15;
            probability_0 = probability_0 * _S1424;
            u_8 = (u_7 - share_15) / _S1424;
            node_1 = second_0;
        }
        float _S1425 = min(u_8, 0.99999994039535522f);
        uint _S1426 = depthIt_0 + 1U;
        u_6 = _S1425;
        depthIt_0 = _S1426;
    }
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_6, float3 position_67, float3 normal_57, out float probability_1)
{
    uint _S1427 = EmitterPickBy_0(random_6, false, 0.0f, position_67, normal_57, probability_1);
    return _S1427;
}

float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_7)
{
    float _S1428 = EmitterRandom_Next_0(random_7);
    float _S1429 = EmitterRandom_Next_0(random_7);
    float2 u_9 = float2(_S1428, _S1429);
    float2 _S1430;
    if((_S1428 + _S1429) > 1.0f)
    {
        _S1430 = 1.0f - u_9;
    }
    else
    {
        _S1430 = u_9;
    }
    return _S1430;
}

struct EmitterPoint_0
{
    float3 position_68;
    float3 normal_58;
    float3 emission_7;
    float area_0;
    bool doubleSided_0;
};

EmitterPoint_0 EmitterPointAt_0(uint triangle_1, float2 barycentrics_3)
{
    EmitterTriangle_0 emitter_0 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_1);
    EmitterPoint_0 point_8;
    float3 _S1431 = emitter_0.edge1_0.xyz;
    float3 _S1432 = emitter_0.edge2_0.xyz;
    point_8.position_68 = emitter_0.corner_0.xyz + _S1431 * barycentrics_3.x + _S1432 * barycentrics_3.y;
    float3 across_8 = cross(_S1431, _S1432);
    float _S1433 = max(length(across_8), 1.00000000317107685e-30f);
    point_8.normal_58 = across_8 / _S1433;
    point_8.area_0 = 0.5f * _S1433;
    uint flags_5 = asuint(emitter_0.edge2_0.w);
    point_8.doubleSided_0 = (flags_5 & 1U) != 0U;
    uint _S1434 = asuint(emitter_0.corner_0.w);
    float3 _S1435 = gSetMaterial_gMaterialData_0[_S1434].emissive_0.xyz;
    point_8.emission_7 = _S1435;
    bool _S1436;
    if(any(_S1435 > 0.0f))
    {
        _S1436 = ((gSetMaterial_gMaterialData_0[_S1434].flags_0) & 8U) != 0U;
    }
    else
    {
        _S1436 = false;
    }
    if(_S1436)
    {
        uint first_11 = asuint(emitter_0.edge1_0.w);
        float2 weights_5;
        if((flags_5 & 2U) != 0U)
        {
            weights_5 = barycentrics_3.yx;
        }
        else
        {
            weights_5 = barycentrics_3;
        }
        float _S1437 = weights_5.x;
        float _S1438 = weights_5.y;
        TextureView_0 view_46 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S1434].emissiveView_0);
        float4 _S1439 = SampleViewLevel_0(view_46, ViewTexCoord_0(view_46, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11)).texCoord01_0 * (1.0f - _S1437 - _S1438) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 1U)).texCoord01_0 * _S1437 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 2U)).texCoord01_0 * _S1438), 3.0f);
        point_8.emission_7 = point_8.emission_7 * EmissiveTexel_0(_S1439.xyz);
    }
    return point_8;
}

float EmitterGeometry_0(float3 position_69, float3 normal_59, EmitterPoint_0 point_9, float nearest2_0, out float3 toPoint_0, out float distance_8)
{
    float3 offset_8 = point_9.position_68 - position_69;
    float distance2_1 = dot(offset_8, offset_8);
    float _S1440 = sqrt(distance2_1);
    distance_8 = _S1440;
    toPoint_0 = offset_8 / max(_S1440, 1.00000000317107685e-30f);
    float cosine_8;
    if((dot(normal_59, normal_59)) > 0.5f)
    {
        cosine_8 = dot(normal_59, toPoint_0);
    }
    else
    {
        cosine_8 = 1.0f;
    }
    float emitted_0 = - dot(point_9.normal_58, toPoint_0);
    float emitted_1;
    if(point_9.doubleSided_0)
    {
        emitted_1 = abs(emitted_0);
    }
    else
    {
        emitted_1 = emitted_0;
    }
    return max(cosine_8, 0.0f) * max(emitted_1, 0.0f) / max(distance2_1, nearest2_0);
}

bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_2, float2 at_32, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_8)
{
    this_1.weight_13 = this_1.weight_13 + candidateWeight_0;
    bool _S1441;
    if(candidateWeight_0 > 0.0f)
    {
        float _S1442 = EmitterRandom_Next_0(random_8);
        _S1441 = (_S1442 * this_1.weight_13) < candidateWeight_0;
    }
    else
    {
        _S1441 = false;
    }
    if(!_S1441)
    {
        return false;
    }
    this_1.triangle_0 = candidate_2;
    this_1.barycentrics_2 = at_32;
    this_1.target_1 = candidateTarget_0;
    this_1.age_1 = 0U;
    return true;
}

void EmitterReservoir_Finish_0(inout EmitterReservoir_0 this_2)
{
    bool _S1443;
    if((this_2.triangle_0) != 4294967295U)
    {
        _S1443 = (this_2.target_1) > 0.0f;
    }
    else
    {
        _S1443 = false;
    }
    if(_S1443)
    {
        _S1443 = (this_2.count_7) > 0.0f;
    }
    else
    {
        _S1443 = false;
    }
    float _S1444;
    if(_S1443)
    {
        _S1444 = this_2.weight_13 / (this_2.count_7 * this_2.target_1);
    }
    else
    {
        _S1444 = 0.0f;
    }
    this_2.weight_13 = _S1444;
    if(_S1444 <= 0.0f)
    {
        this_2.triangle_0 = 4294967295U;
    }
    return;
}

float3 TracedNearLight_0(GiData_0 gi_24, float3 position_70, float3 normal_60, float bias_6, float voxel_20, float3 fallback_0)
{
    float2 _S1445 = TracedRandom_1(gFragmentPixel_0 + uint2(17U, 59U));
    float3 t_7;
    float3 b_8;
    ShadowBasis_0(normal_60, t_7, b_8);
    float3 _S1446 = (float3)0.0f;
    uint rayIt_0 = 0U;
    float3 light_24 = _S1446;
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
        float2 u_10 = frac(_S1445 + float(rayIt_0) * float2(0.75487768650054932f, 0.56984031200408936f));
        float _S1447 = 6.2831854820251465f * u_10.y;
        float2 disk_1 = sqrt(u_10.x) * float2(cos(_S1447), sin(_S1447));
        float4 ray_4 = GiNearTrace_1(gi_24, position_70, normal_60, normalize(disk_1.x * t_7 + disk_1.y * b_8 + sqrt(max(1.0f - dot(disk_1, disk_1), 0.0f)) * normal_60), bias_6, voxel_20, false, GiScreenNone_0());
        if((ray_4.w) < 0.0f)
        {
            rayIt_0 = rayIt_0 + 1U;
            continue;
        }
        float known_1 = known_0 + 1.0f;
        light_24 = light_24 + ray_4.xyz;
        known_0 = known_1;
        rayIt_0 = rayIt_0 + 1U;
    }
    if(known_0 > 0.0f)
    {
        light_24 = light_24 / known_0;
    }
    else
    {
        light_24 = fallback_0;
    }
    return light_24;
}

void TracedIndirect_0(float3 position_71, float3 normal_61, float3 direction_29, float roughness_25, float3 nearNormal_1, float nearBias_1, float width_8, out float3 indirect_1, out float3 specularRadiance_0)
{
    float3 reflected_2 = DominantDirection_0(normal_61, reflect(direction_29, normal_61), roughness_25);
    specularRadiance_0 = EnvironmentRadiance_1(int(0), reflected_2, roughness_25);
    bool _S1448 = TracedIndirectSeen_0(position_71, normal_61, indirect_1);
    if(_S1448)
    {
        float3 _S1449 = EnvironmentIrradiance_0(int(0), normal_61, position_71.y);
        specularRadiance_0 = lerp(specularRadiance_0 * saturate(Luminance_0(indirect_1) / max(Luminance_0(_S1449), 9.9999997473787516e-05f)), indirect_1, (float3)ReflectionIndirectShare_0(roughness_25, EnvironmentSeenWhole_0(indirect_1, _S1449)));
        if(TracedGlossyHere_0())
        {
            return;
        }
        GiData_0 _S1450 = GiClip_0(0U);
        uint clipIt_11 = 0U;
        for(;;)
        {
            if(clipIt_11 < (_S1450.clipCount_0))
            {
            }
            else
            {
                break;
            }
            GiData_0 clip_33 = GiClip_0(clipIt_11);
            int3 _S1451 = int3(floor(GiVoxelCoordinate_0(clip_33, position_71 + normal_61 * (0.5f * clip_33.volumeOrigin_0.w), 0U)));
            if(!GiInside_0(_S1451, GiLevelSize_0(clip_33, 0U)))
            {
                clipIt_11 = clipIt_11 + 1U;
                continue;
            }
            GiSample_0 held_5 = GiSampleVoxel_0(GiClipViewAt_0(clipIt_11), _S1451);
            if(held_5.valid_1)
            {
                specularRadiance_0 = GiEvaluate_0(held_5, reflected_2);
            }
            break;
        }
        return;
    }
    GiData_0 gi_25 = GiClip_0(0U);
    bool single_0;
    if(nearBias_1 > 0.0f)
    {
        single_0 = (gi_25.enabled_1) != 0U;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        single_0 = (gi_25.nearReach_0) > 0.0f;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        single_0 = GiTracesBvh_0(gi_25);
    }
    else
    {
        single_0 = false;
    }
    float voxel_21;
    if(single_0)
    {
        voxel_21 = GiNearVoxelSize_0(position_71);
    }
    else
    {
        voxel_21 = 0.0f;
    }
    bool moving_7 = false;
    if((gi_25.enabled_1) != 0U)
    {
        single_0 = (gi_25.trace_0) == 1U;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        single_0 = (gi_25.cacheRayCount_0) != 0U;
    }
    else
    {
        single_0 = false;
    }
    GiSample_0 sample_13;
    bool _S1452;
    if(single_0)
    {
        bool _S1453 = GiHitSample_0(gi_25, position_71, nearNormal_1, position_71 - direction_29, sample_13);
        _S1452 = _S1453;
    }
    else
    {
        _S1452 = false;
    }
    if(!_S1452)
    {
        GiSeen_0 _S1454 = GiSeenNone_0();
        GiSeen_0 seen_10;
        if(!single_0)
        {
            GiSeen_0 _S1455 = GiSeenAt_0(position_71, normal_61);
            seen_10 = _S1455;
        }
        else
        {
            seen_10 = _S1454;
        }
        GiSample_0 _S1456 = GiSampleSurface_0(position_71, normal_61, - direction_29, seen_10, voxel_21 <= 0.0f, moving_7, false);
        sample_13 = _S1456;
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
        single_0 = !moving_7;
    }
    else
    {
        single_0 = false;
    }
    if(single_0)
    {
        GiMarkSeenHit_0(position_71, GiSurfaceBias_0(normal_61, - direction_29, false), width_8);
    }
    float trust_0;
    if(voxel_21 > 0.0f)
    {
        trust_0 = GiLookupTrust_0(sample_13);
    }
    else
    {
        trust_0 = 1.0f;
    }
    float3 _S1457;
    if(sample_13.valid_1)
    {
        _S1457 = GiEvaluate_0(sample_13, normal_61);
    }
    else
    {
        float _S1458;
        if(sample_13.inside_0)
        {
            _S1458 = 0.0f;
        }
        else
        {
            _S1458 = -1.0f;
        }
        _S1457 = (float3)_S1458;
    }
    indirect_1 = _S1457;
    if((_S1457.x) >= 0.0f)
    {
        if(trust_0 < 1.0f)
        {
            float3 _S1459 = TracedNearLight_0(gi_25, position_71, nearNormal_1, nearBias_1, voxel_21, indirect_1);
            indirect_1 = lerp(_S1459, indirect_1, (float3)trust_0);
        }
        specularRadiance_0 = lerp(indirect_1, GiEvaluate_0(sample_13, reflected_2), (float3)trust_0);
    }
    else
    {
        indirect_1 = EnvironmentIrradiance_0(int(0), normal_61, position_71.y);
    }
    return;
}

uint2 TracedLightRange_0(float3 position_72, out bool cells_2)
{
    uint frameIndex_15 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_26 = GiClip_0(0U);
    bool _S1460 = (gi_26.enabled_1) != 0U;
    cells_2 = _S1460;
    if(!_S1460)
    {
        return uint2(0U, gPushConstants_0.lightCount_0);
    }
    uint clipIt_12 = 0U;
    for(;;)
    {
        uint _S1461 = clipIt_12 + 1U;
        if(_S1461 < (gi_26.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_12);
        if(all((abs(position_72 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_12 = _S1461;
    }
    GiData_0 gi_27 = GiClip_0(clipIt_12);
    float3 _S1462 = float3(GiLevelSize_0(gi_27, 0U));
    uint3 _S1463 = min(uint3(clamp((position_72 - gi_27.volumeOrigin_0.xyz) / gi_27.volumeOrigin_0.w, (float3)0.0f, _S1462 - 0.0010000000474974513f) / _S1462 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_15].Load(gi_27.lightCellFirst_0 + (_S1463.z * 16U + _S1463.y) * 16U + _S1463.x);
}

float TracedGlossyDensity_0(float3 normal_62, float3 view_47, float alpha_3, float3 direction_30)
{
    if((dot(normal_62, direction_30)) <= 0.0f)
    {
        return 0.0f;
    }
    float _S1464 = max(dot(normal_62, view_47), 9.9999997473787516e-05f);
    float nDotH_0 = saturate(dot(normal_62, normalize(view_47 + direction_30)));
    float alpha2_0 = alpha_3 * alpha_3;
    float d_14 = nDotH_0 * nDotH_0 * (alpha2_0 - 1.0f) + 1.0f;
    return 2.0f * _S1464 / (_S1464 + sqrt(alpha2_0 + (1.0f - alpha2_0) * _S1464 * _S1464)) * alpha2_0 / (3.1415927410125732f * d_14 * d_14) / (4.0f * _S1464);
}

float ShadowOccluder_0(float3 origin_14, float3 direction_31, float tmax_5, bool moving_8)
{
    BvhHit_0 _S1465 = BvhTraceScene_0(origin_14, direction_31, tmax_5, true, moving_8);
    float _S1466;
    if(BvhHitSomething_0(_S1465))
    {
        _S1466 = _S1465.t_0;
    }
    else
    {
        _S1466 = -1.0f;
    }
    return _S1466;
}

float3 LightWater_1(uint lightIndex_8, LightData_0 light_25, float3 position_73, float3 geometryNormal_12, inout float3 toLight_14, float3 shadow_6)
{
    float3 unfocused_3;
    float swing_3;
    float3 _S1467 = LightWater_0(lightIndex_8, light_25, position_73, geometryNormal_12, toLight_14, shadow_6, unfocused_3, swing_3);
    return _S1467;
}

float3 TracedLobeLights_0(TracedLobe_0 at_33)
{
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    bool cells_3;
    uint2 _S1468 = TracedLightRange_0(at_33.position_43, cells_3);
    float _S1469 = 0.0010000000474974513f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].exposure_1, 9.99999997475242708e-07f);
    float3 _S1470 = (float3)0.0f;
    uint lightIt_3 = 0U;
    float3 total_4 = _S1470;
    for(;;)
    {
        if(lightIt_3 < (_S1468.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_9;
        if(cells_3)
        {
            lightIndex_9 = gSetModelInstances_gGiLightIndices_0[frameIndex_16].Load(_S1468.x + lightIt_3);
        }
        else
        {
            lightIndex_9 = lightIt_3;
        }
        LightData_0 light_26 = gSetModelInstances_gLights_0.Load(lightIndex_9);
        float3 toLight_15;
        float falloff_1 = LightFalloff_0(light_26, at_33.position_43, toLight_15);
        bool _S1471;
        if(falloff_1 <= 0.0f)
        {
            _S1471 = true;
        }
        else
        {
            _S1471 = (dot(at_33.geometryNormal_10, toLight_15)) <= 0.0f;
        }
        if(_S1471)
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 _S1472 = light_26.intensity_0.xyz;
        float3 gives_0 = at_33.through_7 * TracedGlossyDensity_0(at_33.normal_33, at_33.view_37, at_33.alpha_1, toLight_15) * _S1472 * falloff_1;
        if(!((Luminance_0(gives_0)) >= _S1469))
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float shadow_7;
        if((LightWaterHeld_0(lightIndex_9, light_26, at_33.position_43)) < 1.0f)
        {
            float reach_3;
            if((light_26.type_0) == 0U)
            {
                reach_3 = 1.00000001504746622e+30f;
            }
            else
            {
                reach_3 = distance(light_26.positionRange_0.xyz, at_33.position_43) - at_33.push_0;
            }
            float _S1473 = ShadowOccluder_0(at_33.position_43 + at_33.geometryNormal_10 * at_33.push_0, toLight_15, reach_3, true);
            if(_S1473 >= 0.0f)
            {
                shadow_7 = 0.0f;
            }
            else
            {
                shadow_7 = 1.0f;
            }
        }
        else
        {
            shadow_7 = 1.0f;
        }
        float3 water_2 = LightWater_1(lightIndex_9, light_26, at_33.position_43, at_33.geometryNormal_10, toLight_15, (float3)shadow_7);
        if(all(water_2 <= 0.0f))
        {
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 _S1474;
        if(any(water_2 != 1.0f))
        {
            _S1474 = at_33.through_7 * TracedGlossyDensity_0(at_33.normal_33, at_33.view_37, at_33.alpha_1, toLight_15) * _S1472 * falloff_1 * water_2;
        }
        else
        {
            _S1474 = gives_0;
        }
        total_4 = total_4 + _S1474;
        lightIt_3 = lightIt_3 + 1U;
    }
    return total_4;
}

bool PathSamples_0()
{
    return !Skipped_0(512U);
}

static float3 gTracedHitPoint_0;

float EmitterWalk_0(float3 position_74, float3 normal_63, float3 point_10, out uint triangle_2)
{
    triangle_2 = 4294967295U;
    uint node_2 = 0U;
    uint depthIt_1 = 0U;
    float probability_2 = 1.0f;
    for(;;)
    {
        if(depthIt_1 < 64U)
        {
        }
        else
        {
            break;
        }
        uint bits_4 = asuint(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(node_2).axis_0.w);
        if((bits_4 & 2147483648U) != 0U)
        {
            triangle_2 = bits_4 & 1073741823U;
            return probability_2;
        }
        uint second_1 = bits_4 & 1073741823U;
        uint _S1475 = node_2 + 1U;
        EmitterNode_0 firstNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1475);
        EmitterNode_0 secondNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_1);
        float first_12 = EmitterImportance_0(firstNode_0, position_74, normal_63);
        float other_5 = EmitterImportance_0(secondNode_0, position_74, normal_63);
        float _S1476 = first_12 + other_5;
        if(!(_S1476 > 0.0f))
        {
            return 0.0f;
        }
        float3 _S1477 = (float3)0.0f;
        float3 _S1478 = max(max(firstNode_0.low_0.xyz - point_10, point_10 - firstNode_0.high_0.xyz), _S1477);
        float3 _S1479 = max(max(secondNode_0.low_0.xyz - point_10, point_10 - secondNode_0.high_0.xyz), _S1477);
        bool toFirst_0 = (dot(_S1478, _S1478)) <= (dot(_S1479, _S1479));
        float _S1480;
        if(toFirst_0)
        {
            _S1480 = first_12;
        }
        else
        {
            _S1480 = other_5;
        }
        float probability_3 = probability_2 * (_S1480 / _S1476);
        if(toFirst_0)
        {
            node_2 = _S1475;
        }
        else
        {
            node_2 = second_1;
        }
        depthIt_1 = depthIt_1 + 1U;
        probability_2 = probability_3;
    }
    return 0.0f;
}

float EmitterDensity_0(float3 position_75, float3 normal_64, float3 point_11)
{
    uint triangle_3;
    float probability_4 = EmitterWalk_0(position_75, normal_64, point_11, triangle_3);
    if(!(probability_4 > 0.0f))
    {
        return 0.0f;
    }
    EmitterTriangle_0 emitter_1 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_3);
    float3 across_9 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S1481 = max(length(across_9), 1.00000000317107685e-30f);
    float3 offset_9 = point_11 - position_75;
    float distance2_2 = dot(offset_9, offset_9);
    float cosine_9 = - dot(across_9 / _S1481, offset_9 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));
    float cosine_10;
    if(((asuint(emitter_1.edge2_0.w)) & 1U) != 0U)
    {
        cosine_10 = abs(cosine_9);
    }
    else
    {
        cosine_10 = cosine_9;
    }
    if(cosine_10 > 0.0f)
    {
        cosine_10 = probability_4 / (0.5f * _S1481) * distance2_2 / cosine_10;
    }
    else
    {
        cosine_10 = 0.0f;
    }
    return cosine_10;
}

float3 TracedGlossyEmitters_0(float3 position_76, float3 geometryNormal_13, float3 normal_65, float3 view_48, float alpha_4, float push_1, float nearest2_1, float3 take_1, float least_2, uint2 pixel_12, bool balanced_0)
{
    EmitterRandom_0 random_9 = EmitterRandomAt_0(pixel_12 ^ uint2(32586U, 7047U), TracedFrame_0());
    EmitterReservoir_0 reservoir_1 = EmitterEmpty_0();
    EmitterPoint_0 chosen_2;
    float3 _S1482 = (float3)0.0f;
    chosen_2.position_68 = _S1482;
    chosen_2.normal_58 = _S1482;
    chosen_2.emission_7 = _S1482;
    chosen_2.area_0 = 0.0f;
    chosen_2.doubleSided_0 = false;
    float chosenGives_0 = 0.0f;
    float chosenLobe_0 = 0.0f;
    uint candidateIt_2 = 0U;
    for(;;)
    {
        if(candidateIt_2 < 1U)
        {
        }
        else
        {
            break;
        }
        float probability_5;
        uint triangle_4 = EmitterPick_0(random_9, position_76, normal_65, probability_5);
        float2 barycentrics_4 = EmitterBarycentrics_0(random_9);
        if(triangle_4 == 4294967295U)
        {
            candidateIt_2 = candidateIt_2 + 1U;
            continue;
        }
        EmitterPoint_0 point_12 = EmitterPointAt_0(triangle_4, barycentrics_4);
        float3 offset_10 = point_12.position_68 - position_76;
        float distance2_3 = dot(offset_10, offset_10);
        float3 toPoint_1 = offset_10 * rsqrt(max(distance2_3, 1.00000000317107685e-30f));
        float emitted_2 = - dot(point_12.normal_58, toPoint_1);
        float emitted_3;
        if(point_12.doubleSided_0)
        {
            emitted_3 = abs(emitted_2);
        }
        else
        {
            emitted_3 = emitted_2;
        }
        float lobe_3;
        if((dot(geometryNormal_13, toPoint_1)) > 0.0f)
        {
            lobe_3 = TracedGlossyDensity_0(normal_65, view_48, alpha_4, toPoint_1);
        }
        else
        {
            lobe_3 = 0.0f;
        }
        float gives_1 = lobe_3 * max(emitted_3, 0.0f) / max(distance2_3, nearest2_1);
        float target_2 = Luminance_0(point_12.emission_7) * gives_1;
        bool _S1483 = EmitterReservoir_Add_0(reservoir_1, triangle_4, barycentrics_4, target_2, target_2 * point_12.area_0 / max(probability_5, 1.00000000317107685e-30f), random_9);
        float chosenGives_1;
        float chosenLobe_1;
        if(_S1483)
        {
            chosen_2 = point_12;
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
        candidateIt_2 = candidateIt_2 + 1U;
    }
    reservoir_1.count_7 = 1.0f;
    EmitterReservoir_Finish_0(reservoir_1);
    if((reservoir_1.triangle_0) == 4294967295U)
    {
        return _S1482;
    }
    float3 estimate_0 = chosen_2.emission_7 * chosenGives_0 * reservoir_1.weight_13;
    float3 estimate_1;
    if(balanced_0)
    {
        float light_27 = EmitterDensity_0(position_76, normal_65, chosen_2.position_68);
        estimate_1 = estimate_0 * (light_27 / (light_27 + chosenLobe_0));
    }
    else
    {
        estimate_1 = estimate_0;
    }
    float takes_0 = Luminance_0(take_1 * estimate_1);
    if(takes_0 < least_2)
    {
        float chance_0 = takes_0 / least_2;
        float _S1484 = EmitterRandom_Next_0(random_9);
        if(!(_S1484 < chance_0))
        {
            return _S1482;
        }
        estimate_1 = estimate_1 / chance_0;
    }
    float3 origin_15 = position_76 + geometryNormal_13 * push_1;
    float3 ray_5 = chosen_2.position_68 - origin_15;
    float span_0 = length(ray_5);
    float _S1485 = ShadowOccluder_0(origin_15, ray_5 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).movingBvh_1) != 0U);
    if(_S1485 >= 0.0f)
    {
        return _S1482;
    }
    return estimate_1;
}

float3 TracedPath_0(GlassPath_0 path_2, TracedCone_0 cone_4, float traveled_0, float roughness_26, uint queryCount_0, bool reflection_1, TracedLobe_0 lobe_4, float3 take_2, float least_3, out float t_8, out bool valid_2, out bool moving_9, out float3 highlights_0, out float3 own_0)
{
    uint lastDrawn_0;
    uint lobeIt_0;
    uint lobeCount_0;
    uint requestIt_0;
    bool reached_0;
    bool mirror_0;
    bool _S1486;
    bool _S1487;
    bool mirroring_0;
    float3 light_28;
    float share_16;
    GlassPath_0 _S1488 = path_2;
    TracedCone_0 _S1489 = cone_4;
    uint _S1490 = gPushConstants_0.frameIndex_0;
    float3 _S1491 = (float3)0.0f;
    t_8 = 60000.0f;
    valid_2 = false;
    moving_9 = false;
    bool _S1492 = !reflection_1;
    BvhHit_0 _S1493 = BvhNothing_0(1.00000001504746622e+30f);
    gTracedHitEmission_0 = _S1491;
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
    uint _S1494 = MetalBounceCount_0(reflection_1);
    TracedCone_0 mirrorCone_0 = _S1489;
    TracedIndirectRequest_0 _S1495 = TracedIndirectNone_0();
    TracedIndirectRequest_0  requests_0[int(2)];
    requests_0[int(0)] = _S1495;
    requests_0[int(1)] = _S1495;
    bool going_0 = true;
    bool mirroring_1 = false;
    float3 mirrorOrigin_0 = _S1491;
    float3 mirrorDirection_0 = _S1491;
    BvhHit_0 hit_13 = _S1493;
    bool fromGlass_0 = _S1492;
    float3 mirrorWeight_0 = _S1491;
    uint queryIt_0 = 0U;
    uint bounceIt_0 = queryCount_0;
    uint bouncesLeft_0 = _S1494;
    uint lobeCount_1 = 1U;
    float _S1496 = traveled_0;
    float3 light_29 = _S1491;
    for(;;)
    {
        bool mirroring_2 = mirroring_1;
        float3 mirrorOrigin_1 = mirrorOrigin_0;
        float3 mirrorDirection_1 = mirrorDirection_0;
        bool reached_1 = false;
        bool mirror_1 = false;
        BvhHit_0 hit_14 = hit_13;
        bool fromGlass_1 = fromGlass_0;
        float3 mirrorWeight_1 = mirrorWeight_0;
        lastDrawn_0 = lastDrawn_1;
        uint queryIt_1 = queryIt_0;
        lobeIt_0 = bounceIt_0;
        uint bouncesLeft_1 = bouncesLeft_0;
        lobeCount_0 = lobeCount_1;
        float _S1497 = _S1496;
        [loop]
        for(;;)
        {
            bool _S1498;
            if(queryIt_1 < lobeIt_0)
            {
                if(going_0)
                {
                    _S1498 = true;
                }
                else
                {
                    _S1498 = mirroring_2;
                }
            }
            else
            {
                _S1498 = false;
            }
            if(_S1498)
            {
            }
            else
            {
                reached_0 = reached_1;
                mirror_0 = mirror_1;
                hit_13 = hit_14;
                mirroring_0 = mirroring_2;
                queryIt_0 = queryIt_1;
                break;
            }
            bool _S1499 = GlassReflectionsOn_0();
            if(_S1499)
            {
                reached_0 = mirroring_2;
            }
            else
            {
                reached_0 = false;
            }
            if(reached_0)
            {
                light_28 = mirrorOrigin_1;
            }
            else
            {
                light_28 = _S1488.origin_12;
            }
            float3 direction_32;
            if(reached_0)
            {
                direction_32 = mirrorDirection_1;
            }
            else
            {
                direction_32 = _S1488.direction_26;
            }
            if(!reached_0)
            {
                requestIt_0 = 4U;
            }
            else
            {
                requestIt_0 = 0U;
            }
            uint instance_6;
            BvhHit_0 _S1500 = BvhTraceInstances_0(light_28, direction_32, 1.00000001504746622e+30f, false, 3U | requestIt_0, instance_6);
            if(instance_6 == 2U)
            {
                mirror_0 = true;
            }
            else
            {
                mirror_0 = instance_6 == 3U;
            }
            if(reached_0)
            {
                _S1486 = true;
            }
            else
            {
                _S1486 = !mirror_0;
            }
            if(reached_0)
            {
                uint _S1501 = queryIt_1 + 1U;
                bool _S1502 = reached_0;
                reached_0 = _S1486;
                mirror_0 = _S1502;
                hit_13 = _S1500;
                mirroring_0 = false;
                queryIt_0 = _S1501;
                break;
            }
            bool _S1503 = queryIt_1 == 0U;
            if(_S1503)
            {
                _S1487 = BvhHitSomething_0(_S1500);
            }
            else
            {
                _S1487 = false;
            }
            if(_S1487)
            {
                t_8 = _S1500.t_0;
            }
            TracedLobe_0 bounce_4;
            bool _S1504;
            if(!mirror_0)
            {
                _S1504 = bouncesLeft_1 > 0U;
            }
            else
            {
                _S1504 = false;
            }
            bool _S1505;
            if(_S1504)
            {
                _S1505 = (queryIt_1 + 1U) < lobeIt_0;
            }
            else
            {
                _S1505 = false;
            }
            bool _S1506;
            if(_S1505)
            {
                bool _S1507 = TracedMirror_0(_S1488, _S1500, lobeCount_0 - 1U, _S1489.width_3 + _S1489.spread_13 * (_S1497 + _S1500.t_0), bounce_4);
                _S1506 = _S1507;
            }
            else
            {
                _S1506 = false;
            }
            bool fromGlass_2;
            bool going_1;
            float3 mirrorOrigin_2;
            float3 mirrorDirection_2;
            float3 mirrorWeight_2;
            if(_S1506)
            {
                uint _S1508 = bouncesLeft_1 - 1U;
                if(moving_9)
                {
                    fromGlass_2 = true;
                }
                else
                {
                    fromGlass_2 = _S1500.moves_0;
                }
                moving_9 = fromGlass_2;
                float _S1509 = _S1489.width_3 + _S1489.spread_13 * (_S1497 + _S1500.t_0);
                _S1489.width_3 = _S1509;
                bounce_4.push_0 = max(1.5f * _S1509, 9.9999997473787516e-05f * _S1500.t_0);
                _S1489.spread_13 = _S1489.spread_13 + bounce_4.alpha_1;
                lobes_0[lobeCount_0] = bounce_4;
                uint _S1510 = lobeCount_0 + 1U;
                going_1 = true;
                mirroring_0 = false;
                mirrorOrigin_2 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                reached_1 = false;
                fromGlass_1 = false;
                mirrorWeight_2 = mirrorWeight_1;
                lastDrawn_0 = lobeCount_0;
                bouncesLeft_1 = _S1508;
                lobeCount_0 = _S1510;
                _S1497 = 0.0f;
                uint _S1511 = queryIt_1 + 1U;
                going_0 = going_1;
                mirroring_2 = mirroring_0;
                mirrorOrigin_1 = mirrorOrigin_2;
                mirrorDirection_1 = mirrorDirection_2;
                mirror_1 = reached_0;
                hit_14 = _S1500;
                mirrorWeight_1 = mirrorWeight_2;
                queryIt_1 = _S1511;
                continue;
            }
            uint _S1512;
            if(mirror_0)
            {
                if(moving_9)
                {
                    fromGlass_2 = true;
                }
                else
                {
                    fromGlass_2 = _S1500.moves_0;
                }
                moving_9 = fromGlass_2;
                GlassSurface_0 surface_15 = GlassSurfaceAt_0(_S1488.origin_12, _S1488.direction_26, _S1500, _S1490);
                bool _S1513;
                if(reflection_1)
                {
                    _S1513 = _S1503;
                }
                else
                {
                    _S1513 = false;
                }
                bool _S1514;
                if(_S1513)
                {
                    if(TransmissionSolid_0(surface_15.material_0.transmission_0.y))
                    {
                        _S1514 = !_S1500.frontFace_0;
                    }
                    else
                    {
                        _S1514 = false;
                    }
                    _S1488.inside_2 = _S1514;
                    if(_S1514)
                    {
                        mirrorOrigin_2 = surface_15.material_0.attenuationColor_0.xyz;
                    }
                    else
                    {
                        mirrorOrigin_2 = (float3)1.0f;
                    }
                    _S1488.attenuationColor_2 = mirrorOrigin_2;
                    if(_S1488.inside_2)
                    {
                        share_16 = surface_15.material_0.transmission_0.z;
                    }
                    else
                    {
                        share_16 = 0.0f;
                    }
                    _S1488.attenuationDistance_1 = share_16;
                    if(!_S1488.inside_2)
                    {
                        mirroring_0 = !_S1499;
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
                            float4 _S1515 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_15.texCoord01_9), 0.0f);
                            glassRoughness_0 = surface_15.material_0.roughness_0 * _S1515.x;
                        }
                        else
                        {
                            glassRoughness_0 = surface_15.material_0.roughness_0;
                        }
                        float _S1516 = max(dot(surface_15.normal_39, - _S1488.direction_26), 9.9999997473787516e-05f);
                        requests_0[int(0)].wanted_0 = true;
                        requests_0[int(0)].position_44 = surface_15.position_46;
                        requests_0[int(0)].normal_34 = surface_15.normal_39;
                        requests_0[int(0)].direction_24 = _S1488.direction_26;
                        requests_0[int(0)].roughness_20 = glassRoughness_0;
                        requests_0[int(0)].nearNormal_0 = surface_15.normal_39;
                        requests_0[int(0)].nearBias_0 = 0.0f;
                        requests_0[int(0)].width_4 = -1.0f;
                        requests_0[int(0)].diffuse_1 = _S1491;
                        requests_0[int(0)].specular_2 = EnvironmentBrdf_0((float3)surface_15.f0_5, 1.0f, glassRoughness_0, _S1516);
                    }
                }
                float _S1517 = _S1497 + _S1500.t_0;
                if(_S1499)
                {
                    _S1514 = !_S1488.inside_2;
                }
                else
                {
                    _S1514 = false;
                }
                if(_S1514)
                {
                    float fresnel_0 = FresnelSchlick_0((float3)surface_15.f0_5, 1.0f, saturate(dot(- _S1488.direction_26, surface_15.normal_39))).x;
                    if(TransmissionSolid_0(surface_15.material_0.transmission_0.y))
                    {
                        share_16 = fresnel_0;
                    }
                    else
                    {
                        share_16 = 2.0f * fresnel_0 / (1.0f + fresnel_0);
                    }
                    uint _S1518 = lobeIt_0 + 1U;
                    float3 _S1519 = surface_15.position_46 + surface_15.normal_39 * surface_15.eps_0;
                    float3 _S1520 = reflect(_S1488.direction_26, surface_15.normal_39);
                    float3 _S1521 = _S1488.throughput_0 * share_16;
                    mirrorCone_0 = _S1489;
                    mirrorCone_0.width_3 = mirrorCone_0.width_3 + _S1489.spread_13 * _S1517;
                    mirroring_0 = true;
                    mirrorOrigin_2 = _S1519;
                    mirrorDirection_2 = _S1520;
                    mirrorWeight_2 = _S1521;
                    _S1512 = _S1518;
                }
                else
                {
                    mirroring_0 = false;
                    mirrorOrigin_2 = mirrorOrigin_1;
                    mirrorDirection_2 = mirrorDirection_1;
                    mirrorWeight_2 = mirrorWeight_1;
                    _S1512 = lobeIt_0;
                }
                bool _S1522 = GlassPathStep_0(_S1488, surface_15, _S1490, true);
                if(!_S1522)
                {
                    valid_2 = true;
                    going_1 = false;
                }
                else
                {
                    going_1 = mirror_0;
                }
                fromGlass_2 = true;
                share_16 = _S1517;
            }
            else
            {
                going_1 = mirror_0;
                mirroring_0 = false;
                mirrorOrigin_2 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                fromGlass_2 = fromGlass_1;
                mirrorWeight_2 = mirrorWeight_1;
                _S1512 = lobeIt_0;
                share_16 = _S1497;
            }
            reached_1 = _S1486;
            fromGlass_1 = fromGlass_2;
            lobeIt_0 = _S1512;
            _S1497 = share_16;
            uint _S1511 = queryIt_1 + 1U;
            going_0 = going_1;
            mirroring_2 = mirroring_0;
            mirrorOrigin_1 = mirrorOrigin_2;
            mirrorDirection_1 = mirrorDirection_2;
            mirror_1 = reached_0;
            hit_14 = _S1500;
            mirrorWeight_1 = mirrorWeight_2;
            queryIt_1 = _S1511;
        }
        requests_0[int(1)] = _S1495;
        requestIt_0 = 0U;
        light_28 = light_29;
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
            float3 indirect_2;
            float3 specularRadiance_1;
            TracedIndirect_0(request_1.position_44, request_1.normal_34, request_1.direction_24, request_1.roughness_20, request_1.nearNormal_0, request_1.nearBias_0, request_1.width_4, indirect_2, specularRadiance_1);
            light_28 = light_28 + (request_1.diffuse_1 * indirect_2 + request_1.specular_2 * specularRadiance_1);
            requestIt_0 = requestIt_0 + 1U;
        }
        requests_0[int(0)] = _S1495;
        if(!GlassReflectionsOn_0())
        {
            _S1486 = true;
        }
        else
        {
            _S1486 = !reached_0;
        }
        if(_S1486)
        {
            _S1487 = true;
        }
        else
        {
            _S1487 = !mirror_0;
        }
        if(_S1487)
        {
            break;
        }
        mirroring_1 = mirroring_0;
        mirrorOrigin_0 = mirrorOrigin_1;
        mirrorDirection_0 = mirrorDirection_1;
        fromGlass_0 = fromGlass_1;
        mirrorWeight_0 = mirrorWeight_1;
        lastDrawn_1 = lastDrawn_0;
        bounceIt_0 = lobeIt_0;
        bouncesLeft_0 = bouncesLeft_1;
        lobeCount_1 = lobeCount_0;
        _S1496 = _S1497;
        light_29 = light_28;
    }
    bounceIt_0 = 1U;
    light_29 = light_28;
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
        TracedLobe_0 at_34 = lobes_0[bounceIt_0];
        if(lobes_0[bounceIt_0].drawn_3)
        {
            going_0 = any((at_34.through_7) > 0.0f);
        }
        else
        {
            going_0 = false;
        }
        if(going_0)
        {
            float3 _S1523 = TracedLobeLights_0(at_34);
            light_29 = light_29 + _S1523;
        }
        bounceIt_0 = bounceIt_0 + 1U;
    }
    highlights_0 = _S1491;
    own_0 = _S1491;
    if(PathSamples_0())
    {
        going_0 = EmittersLight_0();
    }
    else
    {
        going_0 = false;
    }
    if(going_0)
    {
        if(gTracedHitEmitter_0)
        {
            if(lastDrawn_0 != 4294967295U)
            {
                float lobeDensity_0 = TracedGlossyDensity_0(lobes_0[lastDrawn_0].normal_33, lobes_0[lastDrawn_0].view_37, lobes_0[lastDrawn_0].alpha_1, lobes_0[lastDrawn_0].direction_23);
                float _S1524 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_43, lobes_0[lastDrawn_0].normal_33, gTracedHitPoint_0);
                if(_S1524 > 0.0f)
                {
                    _S1496 = lobeDensity_0 / _S1524;
                }
                else
                {
                    _S1496 = 1.0f;
                }
                share_16 = _S1496;
            }
            else
            {
                share_16 = 1.0f;
            }
            float3 light_30 = light_29 - gTracedHitEmission_0;
            highlights_0 = highlights_0 + gTracedHitEmission_0 * share_16;
            light_29 = light_30;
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
            TracedLobe_0 at_35 = lobes_0[lobeIt_0];
            if(!any((lobes_0[lobeIt_0].through_7) > 0.0f))
            {
                lobeIt_0 = lobeIt_0 + 1U;
                continue;
            }
            float _S1525 = at_35.push_0;
            float3 _S1526 = TracedGlossyEmitters_0(at_35.position_43, at_35.geometryNormal_10, at_35.normal_33, at_35.view_37, at_35.alpha_1, at_35.push_0, _S1525 * _S1525, take_2 * at_35.through_7, least_3, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_35.drawn_3);
            float3 sampled_1 = at_35.through_7 * _S1526;
            if(lobeIt_0 == 0U)
            {
                own_0 = own_0 + sampled_1;
            }
            else
            {
                highlights_0 = highlights_0 + sampled_1;
            }
            lobeIt_0 = lobeIt_0 + 1U;
        }
    }
    return light_29;
}

float OceanEyeDepth_0(uint view_49)
{
    return gSetGlobalTextures_gTextures_0[151U].Load(int3(int(view_49), int(0), int(0))).w;
}

float FogVolumeRate_0(float reach_4, uint sliceCount_1)
{
    return log(max(reach_4, 0.0010000000474974513f) / 2.0f + 1.0f) / float(sliceCount_1 - 1U);
}

float FogVolumeSlice_0(float meters_1, float reach_5, uint sliceCount_2)
{
    return log(max(meters_1, 0.0f) / 2.0f + 1.0f) / FogVolumeRate_0(reach_5, sliceCount_2);
}

bool OceanAirLight_0(out LightData_0 light_31, out float3 toLight_16)
{
    toLight_16 = float3(0.0f, 1.0f, 0.0f);
    float4 _S1527 = (float4)0.0f;
    light_31.positionRange_0 = _S1527;
    light_31.direction_0 = _S1527;
    light_31.intensity_0 = _S1527;
    light_31.spotScale_0 = 0.0f;
    light_31.spotOffset_0 = 0.0f;
    light_31.type_0 = 0U;
    light_31.size_0 = 0.0f;
    uint airLight_1 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0) == 4294967295U)
    {
        return false;
    }
    light_31 = gSetModelInstances_gLights_0.Load(airLight_1);
    toLight_16 = - light_31.direction_0.xyz;
    bool _S1528;
    if((light_31.type_0) == 0U)
    {
        _S1528 = (toLight_16.y) > 0.0f;
    }
    else
    {
        _S1528 = false;
    }
    return _S1528;
}

float OceanPurePhase_0(float cosine_11)
{
    return (1.0f + 0.92492783069610596f * cosine_11 * cosine_11) / 16.440700531005859f;
}

float OceanParticlePhaseSeen_0(float cosine_12)
{
    if(cosine_12 > (cos(0.082199998199939728f)))
    {
        return 0.0f;
    }
    float half2_0 = 0.5f * (1.0f - cosine_12);
    float delta_1 = 133.33332824707031f * half2_0;
    float deltaNu_0 = pow(delta_1, -0.29174995422363281f);
    float off_0 = 1.0f - delta_1;
    float first_13;
    if((abs(off_0)) < 0.019999999552965164f)
    {
        first_13 = (0.18843398988246918f - -0.86368715763092041f * off_0 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_0 / 6.0f) / half2_0) / (12.566370964050293f * deltaNu_0);
    }
    else
    {
        float _S1529 = -0.29174995422363281f * off_0;
        float _S1530 = 1.0f - deltaNu_0;
        first_13 = (_S1529 - _S1530 + (delta_1 * _S1530 - _S1529) / half2_0) / (12.566370964050293f * off_0 * off_0 * deltaNu_0);
    }
    float back_2 = pow(133.33332824707031f, -0.29174995422363281f);
    return (first_13 + (1.0f - back_2) / (6651.798828125f * back_2) * (3.0f * cosine_12 * cosine_12 - 1.0f)) / 0.45446240901947021f;
}

float AerialPerspectiveSlice_0(float meters_2)
{
    if(meters_2 <= 1.0f)
    {
        return max(meters_2, 0.0f);
    }
    return min(1.0f + log2(meters_2) / log2(2.0e+05f) * 62.0f, 63.0f);
}

struct AerialPerspectiveTaps_0
{
    float3  uvw_1[int(4)];
    float4 weights_6;
    uint count_8;
};

float3 AerialPerspectiveRead_0(uint image_1, AerialPerspectiveTaps_0 taps_0)
{
    float3 _S1531 = (float3)0.0f;
    uint tapIt_2 = 0U;
    float3 value_3 = _S1531;
    for(;;)
    {
        if(tapIt_2 < (taps_0.count_8))
        {
        }
        else
        {
            break;
        }
        uint _S1532 = tapIt_2;
        if((taps_0.weights_6[tapIt_2]) > 0.0f)
        {
            value_3 = value_3 + taps_0.weights_6[_S1532] * gSetGlobalTextures_gAerialPerspective_0[image_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], taps_0.uvw_1[tapIt_2], 0.0f).xyz;
        }
        tapIt_2 = tapIt_2 + 1U;
    }
    return value_3;
}

float SkyAltitudeAlong_0(float r_12, float mu_2, float distance_9)
{
    float _S1533 = 2.0f * r_12;
    return max((distance_9 * (distance_9 + _S1533 * mu_2) + (r_12 - 6360.0f) * (r_12 + 6360.0f)) / (sqrt(max(r_12 * r_12 + distance_9 * distance_9 + _S1533 * distance_9 * mu_2, 0.0f)) + 6360.0f), 0.0f);
}

float3 SkyTransmittanceAlong_0(float r_13, float mu_3, float distance_10, float aerosols_1)
{
    float _S1534 = clamp(- r_13 * mu_3, 0.0f, distance_10);
    float3 _S1535 = (float3)0.0f;
    uint sideIt_0 = 0U;
    float3 depth_11 = _S1535;
    for(;;)
    {
        if(sideIt_0 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S1536 = sideIt_0 == 0U;
        float start_2;
        if(_S1536)
        {
            start_2 = 0.0f;
        }
        else
        {
            start_2 = _S1534;
        }
        float end_2;
        if(_S1536)
        {
            end_2 = _S1534;
        }
        else
        {
            end_2 = distance_10;
        }
        if(!(end_2 > start_2))
        {
            sideIt_0 = sideIt_0 + 1U;
            continue;
        }
        float _S1537 = (end_2 - start_2) / 4.0f;
        float from_12 = SkyAltitudeAlong_0(r_13, mu_3, start_2);
        uint pieceIt_0 = 1U;
        float3 depth_12 = depth_11;
        for(;;)
        {
            if(pieceIt_0 <= 4U)
            {
            }
            else
            {
                break;
            }
            float to_3 = SkyAltitudeAlong_0(r_13, mu_3, start_2 + float(pieceIt_0) * _S1537);
            float3 depth_13 = depth_12 + SkyMediumAlong_0(from_12, to_3, aerosols_1).extinction_3 * _S1537;
            uint _S1538 = pieceIt_0 + 1U;
            from_12 = to_3;
            pieceIt_0 = _S1538;
            depth_12 = depth_13;
        }
        depth_11 = depth_12;
        sideIt_0 = sideIt_0 + 1U;
    }
    return exp(- depth_11);
}

float AerialPerspectiveShadow_0(uint lightIndex_10, float3 position_77)
{
    uint frameIndex_17 = gPushConstants_0.frameIndex_0;
    uint first_14 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_10);
    if(first_14 == 4294967295U)
    {
        return 1.0f;
    }
    float2 atlasSize_3;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_3[int(0)], atlasSize_3[int(1)]);
    uint _S1539 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    uint cascade_5 = 0U;
    for(;;)
    {
        if(cascade_5 < _S1539)
        {
        }
        else
        {
            break;
        }
        uint _S1540 = first_14 + cascade_5;
        StructuredBuffer<ShadowData_0 > _S1541 = gSetModelInstances_gShadowViews_0[frameIndex_17];
        float4 clip_34 = mul(_S1541[_S1540].viewProjection_0, float4(position_77, 1.0f));
        float _S1542 = clip_34.w;
        if(_S1542 <= 0.0f)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float3 ndc_4 = clip_34.xyz / _S1542;
        float2 local_5 = ndc_4.xy * 0.5f + 0.5f;
        float4 _S1543 = _S1541[_S1540].atlasRect_0;
        float2 _S1544 = _S1541[_S1540].atlasRect_0.zw;
        float2 margin_1 = 1.0f / (atlasSize_3 * _S1544);
        bool _S1545;
        if(any(local_5 < margin_1))
        {
            _S1545 = true;
        }
        else
        {
            _S1545 = any(local_5 > (1.0f - margin_1));
        }
        bool _S1546;
        if(_S1545)
        {
            _S1546 = true;
        }
        else
        {
            _S1546 = (ndc_4.z) < 0.0f;
        }
        if(_S1546)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float _S1547 = ndc_4.z;
        if(_S1547 > 1.0f)
        {
            return 1.0f;
        }
        float2 st_3 = (_S1543.xy + local_5 * _S1544) * atlasSize_3 - 0.5f;
        float2 base_5 = floor(st_3);
        float2 f_7 = st_3 - base_5;
        float4 stored_3 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_5 + 1.0f) / atlasSize_3);
        float4 visible_2 = select(stored_3 <= _S1547, (float4)1.0f, (float4)0.0f);
        float _S1548 = f_7.x;
        return lerp(lerp(visible_2.w, visible_2.z, _S1548), lerp(visible_2.x, visible_2.y, _S1548), f_7.y);
    }
    return 1.0f;
}

float4 BackdropShadowsAt_0(float2 local_6, uint viewIndex_1)
{
    float2 size_16 = float2(160.0f, 90.0f);
    return gSetGlobalTextures_gTextures_0[87U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (clamp(local_6 * size_16, (float2)0.5f, size_16 - 0.5f) + float2(0.0f, float(viewIndex_1) * 90.0f)) / float2(160.0f, 360.0f), 0.0f);
}

float3 FogSourceShare_0(float3 x_7)
{
    return select(x_7 < 9.9999997473787516e-05f, 1.0f + 0.5f * x_7, x_7 / (1.0f - exp(- x_7)));
}

void FogWithAir_0(float3 fogLight_2, float fogDepth_0, float share_17, float3 airLight_2, float3 airTransmittance_0, out float3 light_32, out float3 transmittance_1)
{
    float3 airDepth_1 = - log(max(airTransmittance_0, (float3)9.99999997475242708e-07f));
    float _S1549 = 1.0f - share_17;
    float3 frontDepth_0 = airDepth_1 * _S1549;
    float3 frontTransmittance_0 = exp(- frontDepth_0);
    float3 mixedDepth_0 = fogDepth_0 + airDepth_1 * share_17;
    float3 _S1550 = FogSourceShare_0(airDepth_1);
    light_32 = airLight_2 * _S1549 * _S1550 / FogSourceShare_0(frontDepth_0) + frontTransmittance_0 * ((fogLight_2 * FogSourceShare_0((float3)fogDepth_0) + airLight_2 * share_17 * _S1550) / FogSourceShare_0(mixedDepth_0));
    transmittance_1 = frontTransmittance_0 * exp(- mixedDepth_0);
    return;
}

bool OceanWaterInVolume_0(uint _S1551, int _S1552, uint _S1553)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1554 = gSetModelInstances_gAerialPerspectiveData_0[_S1551];
    bool _S1555;
    if((_S1554[_S1552].fogVolume_0) == 0U)
    {
        _S1555 = true;
    }
    else
    {
        _S1555 = Skipped_0(4096U);
    }
    if(_S1555)
    {
        _S1555 = true;
    }
    else
    {
        _S1555 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U;
    }
    if(_S1555)
    {
        return false;
    }
    if((_S1554[_S1552].fogReach_0[min(_S1553, 3U)]) > 0.0f)
    {
        _S1555 = (OceanEyeDepth_0(_S1553)) > 0.0f;
    }
    else
    {
        _S1555 = false;
    }
    return _S1555;
}

void FogVolumeAt_0(uint _S1556, int _S1557, float2 _S1558, uint _S1559, float _S1560, out float3 _S1561, out float _S1562)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1563 = gSetModelInstances_gAerialPerspectiveData_0[_S1556];
    _S1561 = (float3)0.0f;
    _S1562 = 1.0f;
    if((_S1563[_S1557].fogVolume_0) == 0U)
    {
        return;
    }
    uint _S1564 = min(_S1559, 3U);
    float4 _S1565 = _S1563[_S1557].fogReach_0;
    if((_S1563[_S1557].fogReach_0[_S1564]) <= 0.0f)
    {
        return;
    }
    uint3 volume_0 = _S1563[_S1557].fogVolumeSize_0.xyz;
    uint _S1566 = volume_0.z;
    float2 _S1567 = float2(volume_0.xy);
    float4 stored_4 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S1558 * _S1567, (float2)0.5f, _S1567 - 0.5f), float(_S1559 * _S1566) + FogVolumeSlice_0(min(_S1560, _S1565[_S1564]), _S1565[_S1564], _S1566) + 0.5f) / float3(240.0f, 135.0f, float(128U * max(_S1563[_S1557].viewCount_1, 1U))), 0.0f);
    _S1561 = stored_4.xyz;
    _S1562 = stored_4.w;
    return;
}

float3 OceanDiffuseSeen_0(uint _S1568, int _S1569, uint _S1570, uint _S1571, float _S1572, float _S1573)
{
    float scale_7 = gSetModelInstances_gOceanData_0[_S1568][_S1569].waterPure_0.w;
    float share_18 = saturate(max(_S1572, 0.0f) / scale_7);
    uint _S1574 = min(uint(23.0f * pow(share_18, 0.3333333432674408f)), 22U);
    float nearDepth_1 = scale_7 * pow(float(_S1574) / 23.0f, 3.0f);
    float way_1 = acos(clamp(_S1573, -1.0f, 1.0f)) / 3.1415927410125732f * 12.0f;
    uint _S1575 = min(uint(way_1), 11U);
    uint row_0 = gSetModelInstances_gOceanData_0[_S1568][_S1569].diffuseRow_0 + (_S1570 * 2U + _S1571) * 24U + _S1574;
    int _S1576 = int(_S1575);
    int _S1577 = int(row_0);
    int _S1578 = int(_S1575 + 1U);
    float3 _S1579 = (float3)saturate(way_1 - float(_S1575));
    int _S1580 = int(row_0 + 1U);
    float3 _S1581 = (float3)1.00000000317107685e-30f;
    return exp(lerp(log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1576, _S1577, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1578, _S1577, int(0))).xyz, _S1579), _S1581)), log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1576, _S1580, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1578, _S1580, int(0))).xyz, _S1579), _S1581)), (float3)saturate((share_18 * scale_7 - nearDepth_1) / (scale_7 * pow(float(_S1574 + 1U) / 23.0f, 3.0f) - nearDepth_1))));
}

float3 OceanDiffuseLight_0(uint _S1582, int _S1583, int _S1584, uint _S1585, float _S1586, float3 _S1587)
{
    float _S1588 = _S1587.y;
    float3 light_33 = OceanDiffuseSeen_0(_S1582, _S1583, _S1585, 1U, _S1586, _S1588) * (3.1415927410125732f * EnvironmentIrradiance_0(_S1584, float3(0.0f, 1.0f, 0.0f), gSetModelInstances_gOceanData_0[_S1582][_S1583].surface_0.x));
    LightData_0 sun_2;
    float3 toLight_17;
    bool _S1589 = OceanAirLight_0(sun_2, toLight_17);
    if(!_S1589)
    {
        return light_33;
    }
    float cosine_13 = toLight_17.y;
    return light_33 + OceanDiffuseSeen_0(_S1582, _S1583, _S1585, 0U, _S1586, _S1588) * (sun_2.intensity_0.xyz * cosine_13 * (1.0f - OceanFresnelIn_0(cosine_13)) / (1.0f - OceanFresnelIn_0(1.0f)));
}

float3 OceanBeamSeen_0(uint _S1590, int _S1591, float3 _S1592, float _S1593, float _S1594, float3 _S1595)
{
    StructuredBuffer<OceanData_0 > _S1596 = gSetModelInstances_gOceanData_0[_S1590];
    float cosine_14 = dot(_S1592, _S1595);
    float _S1597 = OceanPurePhase_0(cosine_14);
    float _S1598 = OceanParticlePhaseSeen_0(cosine_14);
    float _S1599 = _S1592.y;
    float up_2 = _S1595.y;
    bool _S1600 = up_2 > 0.0f;
    float _S1601;
    if(_S1600)
    {
        _S1601 = _S1594 / up_2;
    }
    else
    {
        _S1601 = 0.0f;
    }
    float3 _S1602 = (float3)0.0f;
    uint it_1 = 0U;
    float3 light_34 = _S1602;
    [unroll]
    for(;;)
    {
        if(it_1 < 13U)
        {
        }
        else
        {
            break;
        }
        float3 optics_1 = OceanSeenOptics_0(_S1596[_S1591].waterOptics_0[it_1].xyz);
        float _S1603 = optics_1.x;
        float _S1604 = optics_1.z;
        float scattering_2 = _S1603 * optics_1.y * (_S1604 * _S1597 + (1.0f - _S1604) * _S1598);
        float down_0 = _S1603 * _S1594 / _S1599;
        float rate_4 = _S1603 * (1.0f - up_2 / _S1599);
        float sum_4;
        if(_S1600)
        {
            float gap_1 = rate_4 * _S1601;
            if((abs(gap_1)) < 0.0010000000474974513f)
            {
                sum_4 = exp(- down_0) * _S1601 * (1.0f - 0.5f * gap_1);
            }
            else
            {
                sum_4 = (exp(- down_0) - exp(- _S1603 * _S1601)) / rate_4;
            }
        }
        else
        {
            sum_4 = exp(- down_0) / rate_4;
        }
        float3 light_35 = light_34 + _S1596[_S1591].waterRgb_0[it_1].xyz * (scattering_2 * sum_4);
        it_1 = it_1 + 1U;
        light_34 = light_35;
    }
    return max(light_34 * _S1593, _S1602);
}

float3 OceanWaterLight_0(uint _S1605, int _S1606, int _S1607, float _S1608, float3 _S1609)
{
    float3 _S1610 = OceanDiffuseLight_0(_S1605, _S1606, _S1607, 1U, _S1608, _S1609);
    LightData_0 sun_3;
    float3 toLight_18;
    bool _S1611 = OceanAirLight_0(sun_3, toLight_18);
    if(!_S1611)
    {
        return _S1610;
    }
    float2 across_10 = toLight_18.xz / 1.3400000333786011f;
    float bent_1 = sqrt(max(1.0f - dot(across_10, across_10), 9.99999997475242708e-07f));
    return _S1610 + sun_3.intensity_0.xyz * OceanBeamSeen_0(_S1605, _S1606, float3(across_10.x, bent_1, across_10.y), OceanLightMean_0(toLight_18.y) / bent_1, _S1608, _S1609);
}

void OceanWaterAlong_0(uint _S1612, int _S1613, float2 _S1614, uint _S1615, float _S1616, out float3 _S1617, out float3 _S1618)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1619 = gSetModelInstances_gAerialPerspectiveData_0[_S1612];
    uint _S1620 = gPushConstants_0.frameIndex_0;
    float nearTransmittance_0;
    FogVolumeAt_0(_S1612, _S1613, _S1614, _S1615, _S1616, _S1617, nearTransmittance_0);
    _S1618 = OceanWaterLeft_0(_S1620, int(0), _S1616);
    uint _S1621 = min(_S1615, 3U);
    float4 _S1622 = _S1619[_S1613].fogReach_0;
    if(_S1616 <= (_S1619[_S1613].fogReach_0[_S1621]))
    {
        return;
    }
    float3 _S1623 = OceanWaterLeft_0(_S1620, int(0), _S1622[_S1621]);
    if(!any(_S1623 > 9.9999997473787516e-05f))
    {
        return;
    }
    float3 _S1624 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1615, _S1614 * 2.0f - 1.0f);
    _S1617 = _S1617 + _S1623 * OceanWaterLight_0(_S1620, int(0), int(0), max(OceanDepthAt_0(_S1620, int(0), gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1615].eyePosition_0.xyz + _S1624 * (_S1622[_S1621] / _S1619[_S1613].metersPerUnit_1), false), 0.0f), _S1624) * (1.0f - OceanWaterLeft_0(_S1620, int(0), _S1616 - _S1622[_S1621]));
    return;
}

float AerialPerspectiveRise_0(uint _S1625, uint _S1626, float2 _S1627)
{
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S1625][_S1626].inverseViewProjection_1, float4(_S1627, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S1625][_S1626].inverseViewProjection_1, float4(_S1627, 0.0f, 1.0f));
    return farPoint_1.y * nearPoint_1.w - nearPoint_1.y * farPoint_1.w;
}

AerialPerspectiveTaps_0 AerialPerspectiveTapsAt_0(uint _S1628, int _S1629, float2 _S1630, uint _S1631, float _S1632, uint _S1633)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1634 = gSetModelInstances_gAerialPerspectiveData_0[_S1628];
    float2 cells_4 = float2(160.0f, 90.0f);
    float _S1635 = float(_S1633);
    float2 size_17 = cells_4 / _S1635;
    uint sliceCount_3 = 64U / _S1633;
    float w_1 = (float(_S1631 * sliceCount_3) + min(_S1632 / _S1635, float(sliceCount_3 - 1U)) + 0.5f) / float(sliceCount_3 * max(_S1634[_S1629].viewCount_1, 1U));
    float2 cell_9 = clamp((_S1630 * cells_4 - 0.5f) / _S1635, (float2)0.0f, size_17 - 1.0f);
    AerialPerspectiveTaps_0 taps_1;
    taps_1.uvw_1[int(0)] = float3((cell_9 + 0.5f) / size_17, w_1);
    taps_1.weights_6 = float4(1.0f, 0.0f, 0.0f, 0.0f);
    taps_1.count_8 = 1U;
    uint _S1636 = gPushConstants_0.frameIndex_0;
    bool _S1637 = (AerialPerspectiveRise_0(gPushConstants_0.frameIndex_0, _S1631, _S1630 * 2.0f - 1.0f)) >= 0.0f;
    float2 _S1638 = min(floor(cell_9), size_17 - 2.0f);
    float2 f_8 = cell_9 - _S1638;
    float _S1639 = f_8.x;
    float _S1640 = 1.0f - _S1639;
    float _S1641 = f_8.y;
    float _S1642 = 1.0f - _S1641;
    float4 weights_7 = float4(_S1640 * _S1642, _S1639 * _S1642, _S1640 * _S1641, _S1639 * _S1641);
    float3  uvw_2[int(4)];
    bool across_11 = false;
    uint tapIt_3 = 0U;
    for(;;)
    {
        if(tapIt_3 < 4U)
        {
        }
        else
        {
            break;
        }
        float2 at_36 = _S1638 + float2(float(tapIt_3 & 1U), float(tapIt_3 >> 1U));
        uvw_2[tapIt_3] = float3((at_36 + 0.5f) / size_17, w_1);
        if(((AerialPerspectiveRise_0(_S1636, _S1631, (at_36 * _S1635 + 0.5f) / cells_4 * 2.0f - 1.0f)) >= 0.0f) != _S1637)
        {
            weights_7[tapIt_3] = 0.0f;
            across_11 = true;
        }
        tapIt_3 = tapIt_3 + 1U;
    }
    float total_5 = weights_7.x + weights_7.y + weights_7.z + weights_7.w;
    if(!across_11)
    {
        across_11 = true;
    }
    else
    {
        across_11 = !(total_5 > 0.0f);
    }
    if(across_11)
    {
        return taps_1;
    }
    taps_1.uvw_1 = uvw_2;
    taps_1.weights_6 = weights_7 / total_5;
    taps_1.count_8 = 4U;
    return taps_1;
}

void AerialPerspectiveAirAt_0(uint _S1643, int _S1644, float2 _S1645, uint _S1646, float3 _S1647, float3 _S1648, float _S1649, out float3 _S1650, out float3 _S1651)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1652 = gSetModelInstances_gAerialPerspectiveData_0[_S1643];
    _S1650 = (float3)0.0f;
    _S1651 = (float3)1.0f;
    if((_S1652[_S1644].skyAir_0) == 0U)
    {
        return;
    }
    float _S1653 = _S1649 * _S1652[_S1644].metersPerUnit_1;
    AerialPerspectiveTaps_0 _S1654 = AerialPerspectiveTapsAt_0(_S1643, _S1644, _S1645, _S1646, AerialPerspectiveSlice_0(_S1653), 2U);
    _S1650 = AerialPerspectiveRead_0(2U, _S1654);
    _S1651 = SkyTransmittanceAlong_0(6360.0f + AerialPerspectiveAltitude_0(_S1643, _S1644, _S1647.y), _S1648.y, _S1653 * 0.0010000000474974513f, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x);
    return;
}

float FogWayBetween_0(uint _S1655, int _S1656, float3 _S1657, float _S1658, float _S1659, out float _S1660, out float _S1661)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1662 = gSetModelInstances_gAerialPerspectiveData_0[_S1655];
    _S1660 = 0.0f;
    _S1661 = 0.0f;
    bool _S1663;
    if((_S1662[_S1656].enabled_2) == 0U)
    {
        _S1663 = true;
    }
    else
    {
        _S1663 = (_S1662[_S1656].fog_0.x) <= 0.0f;
    }
    if(_S1663)
    {
        _S1663 = true;
    }
    else
    {
        _S1663 = !(_S1659 > 0.0f);
    }
    if(_S1663)
    {
        return 0.0f;
    }
    float _S1664 = AerialPerspectiveAltitude_0(_S1655, _S1656, _S1658);
    float _S1665 = 6360.0f + _S1664;
    float farAltitude_0 = length(float3(0.0f, _S1665, 0.0f) + _S1657 * (_S1659 * 0.0010000000474974513f)) - 6360.0f;
    float lowest_1;
    bool sky_2;
    float _S1666 = FogDepthAlongDirection_0(_S1655, _S1656, _S1657, _S1664, lowest_1, sky_2);
    float farLowest_0;
    float _S1667 = FogDepthAlongDirection_0(_S1655, _S1656, _S1657, farAltitude_0, farLowest_0, sky_2);
    float _S1668 = max(_S1666 - _S1667, 0.0f);
    float fall_3 = - _S1657.y;
    float over_1;
    if(fall_3 > 0.0f)
    {
        over_1 = _S1665 * fall_3 * 1000.0f;
    }
    else
    {
        over_1 = 0.0f;
    }
    if(over_1 > 0.0f)
    {
        _S1663 = _S1659 > over_1;
    }
    else
    {
        _S1663 = false;
    }
    float least_4;
    float at_37;
    if(_S1663)
    {
        least_4 = lowest_1;
        at_37 = over_1;
    }
    else
    {
        if(farAltitude_0 < _S1664)
        {
            least_4 = farAltitude_0;
            at_37 = _S1659;
        }
        else
        {
            least_4 = _S1664;
            at_37 = 0.0f;
        }
    }
    float _S1669 = _S1668 / max(FogExtinction_1(_S1655, _S1656, least_4), 9.999999960041972e-13f) * 1000.0f;
    _S1660 = _S1669;
    float half_1 = 0.5f * min(_S1669, _S1659);
    _S1661 = clamp(at_37, half_1, _S1659 - half_1);
    return _S1668;
}

void FogLightAlong_0(uint _S1670, int _S1671, float3 _S1672, float _S1673, float _S1674, float _S1675, out float3 _S1676, out float3 _S1677)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1678 = gSetModelInstances_gAerialPerspectiveData_0[_S1670];
    _S1676 = (float3)0.0f;
    _S1677 = (float3)1.0f;
    if(!(_S1674 > 0.0f))
    {
        return;
    }
    float _S1679 = AerialPerspectiveAltitude_0(_S1670, _S1671, _S1673);
    float _S1680 = - _S1674;
    float through_8 = exp(_S1680);
    float fall_4 = - _S1672.y;
    float muSun_0 = _S1678[_S1671].sun_0.y;
    bool _S1681;
    if(fall_4 > 0.0f)
    {
        _S1681 = muSun_0 > 0.0f;
    }
    else
    {
        _S1681 = false;
    }
    if(_S1681)
    {
        _S1681 = _S1674 > 9.9999997473787516e-05f;
    }
    else
    {
        _S1681 = false;
    }
    float sunShare_0;
    if(_S1681)
    {
        float deeper_0 = 1.0f + fall_4 / muSun_0;
        sunShare_0 = (1.0f - exp(_S1680 * deeper_0)) / (deeper_0 * (1.0f - through_8));
    }
    else
    {
        sunShare_0 = 1.0f;
    }
    _S1676 = _S1678[_S1671].fogScattering_0.xyz * (FogSunToward_0(_S1670, _S1671, _S1672, _S1679, _S1675) * sunShare_0 + FogAroundShaded_0(int(0), _S1672, _S1678[_S1671].fogForwardShare_0, _S1675)) * (1.0f - through_8);
    _S1677 = (float3)through_8;
    return;
}

void AerialPerspectiveAt_0(uint _S1682, int _S1683, float2 _S1684, uint _S1685, float _S1686, out float3 _S1687, out float3 _S1688)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1689 = gSetModelInstances_gAerialPerspectiveData_0[_S1682];
    float _S1690 = _S1689[_S1683].metersPerUnit_1;
    float meters_3 = _S1686 * _S1689[_S1683].metersPerUnit_1;
    if(OceanWaterInVolume_0(_S1682, _S1683, _S1685))
    {
        OceanWaterAlong_0(_S1682, _S1683, _S1684, _S1685, meters_3, _S1687, _S1688);
        return;
    }
    float3 fogLight_3;
    float fogTransmittance_2;
    FogVolumeAt_0(_S1682, _S1683, _S1684, _S1685, meters_3, fogLight_3, fogTransmittance_2);
    float reach_6;
    if((_S1689[_S1683].fogVolume_0) != 0U)
    {
        reach_6 = _S1689[_S1683].fogReach_0[min(_S1685, 3U)];
    }
    else
    {
        reach_6 = 0.0f;
    }
    if(reach_6 > 0.0f)
    {
        float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1685].eyePosition_0.xyz;
        float3 _S1691 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1685, _S1684 * 2.0f - 1.0f);
        AerialPerspectiveAirAt_0(_S1682, _S1683, _S1684, _S1685, eye_0, _S1691, min(meters_3, reach_6) / _S1690, _S1687, _S1688);
        if(meters_3 > reach_6)
        {
            float3 farAirLight_0;
            float3 farAirTransmittance_0;
            AerialPerspectiveAirAt_0(_S1682, _S1683, _S1684, _S1685, eye_0, _S1691, _S1686, farAirLight_0, farAirTransmittance_0);
            float y_4 = eye_0.y + _S1691.y * (reach_6 / _S1690);
            float _S1692 = meters_3 - reach_6;
            float way_2;
            float middle_0;
            float _S1693 = FogWayBetween_0(_S1682, _S1683, _S1691, y_4, _S1692, way_2, middle_0);
            float wayShare_0 = saturate(way_2 / 1000.0f);
            float3 point_13 = eye_0 + _S1691 * ((reach_6 + middle_0) / _S1690);
            float _S1694 = CloudShaftAt_0(_S1682, _S1683, point_13, _S1689[_S1683].sun_0.xyz);
            uint _S1695 = _S1689[_S1683].shaftLight_0;
            float sunShade_0;
            if((_S1689[_S1683].shaftLight_0) != 4294967295U)
            {
                float _S1696 = AerialPerspectiveShadow_0(_S1695, point_13);
                sunShade_0 = _S1694 * _S1696;
            }
            else
            {
                sunShade_0 = _S1694;
            }
            if(wayShare_0 > 0.0f)
            {
                sunShade_0 = lerp(sunShade_0, BackdropShadowsAt_0(_S1684, _S1685).w, wayShare_0);
            }
            float3 pastFogLight_0;
            float3 pastFogTransmittance_0;
            FogLightAlong_0(_S1682, _S1683, _S1691, y_4, _S1693, sunShade_0, pastFogLight_0, pastFogTransmittance_0);
            float3 _S1697 = (float3)9.99999997475242708e-07f;
            float3 pastLight_0;
            float3 pastTransmittance_0;
            FogWithAir_0(pastFogLight_0, _S1693, saturate(way_2 / _S1692), max(farAirLight_0 - _S1687, (float3)0.0f) / max(_S1688, _S1697), saturate(farAirTransmittance_0 / max(_S1688, _S1697)), pastLight_0, pastTransmittance_0);
            _S1687 = _S1687 + _S1688 * pastLight_0;
            _S1688 = _S1688 * pastTransmittance_0;
        }
    }
    else
    {
        AerialPerspectiveTaps_0 _S1698 = AerialPerspectiveTapsAt_0(_S1682, _S1683, _S1684, _S1685, AerialPerspectiveSlice_0(meters_3), 1U);
        _S1687 = AerialPerspectiveRead_0(0U, _S1698);
        _S1688 = AerialPerspectiveRead_0(1U, _S1698);
    }
    _S1687 = fogLight_3 + fogTransmittance_2 * _S1687;
    _S1688 = _S1688 * fogTransmittance_2;
    return;
}

void AerialPerspectiveBetween_0(float near_1, float far_8, out float3 light_36, out float3 transmittance_2)
{
    float3 _S1699 = (float3)0.0f;
    light_36 = _S1699;
    transmittance_2 = (float3)1.0f;
    uint frameIndex_18 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) == 0U)
    {
        return;
    }
    float2 local_7 = (float2(gFragmentPixel_0) + 0.5f - gSetView_gViewData_0[frameIndex_18][gShadingViewId_0].viewport_0.xy) / gSetView_gViewData_0[frameIndex_18][gShadingViewId_0].viewport_0.zw;
    float3 nearLight_0;
    float3 nearTransmittance_1;
    AerialPerspectiveAt_0(frameIndex_18, int(0), local_7, gShadingViewId_0, near_1, nearLight_0, nearTransmittance_1);
    float3 farLight_0;
    float3 farTransmittance_0;
    AerialPerspectiveAt_0(frameIndex_18, int(0), local_7, gShadingViewId_0, far_8, farLight_0, farTransmittance_0);
    float3 _S1700 = (float3)9.99999997475242708e-07f;
    transmittance_2 = farTransmittance_0 / max(nearTransmittance_1, _S1700);
    light_36 = max(farLight_0 - nearLight_0, _S1699) / max(nearTransmittance_1, _S1700);
    return;
}

void TracedFragmentRays_0(float3 position_78, float3 geometryNormal_14, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_37[int(5)])
{
    TracedCone_0 _S1701 = TracedPixelCone_0(position_78);
    float3 eye_1 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S1702 = distance(eye_1, position_78);
    float _S1703 = 9.9999997473787516e-05f * _S1702;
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
        uint _S1704 = rayIt_1;
        light_37[_S1704] = (float4)0.0f;
        if(traced_2[rayIt_1])
        {
            bool refraction_0 = rayIt_1 >= 2U;
            GlassPath_0 path_3;
            float3 _S1705;
            if(refraction_0)
            {
                _S1705 = directions_0[rayIt_1];
            }
            else
            {
                _S1705 = TracedAboveGeometry_0(directions_0[rayIt_1], geometryNormal_14);
            }
            path_3.direction_26 = _S1705;
            float _S1706;
            if(refraction_0)
            {
                _S1706 = 1.0f;
            }
            else
            {
                _S1706 = 1.5f;
            }
            float _S1707 = max(_S1706 * _S1701.width_3, _S1703);
            bool _S1708;
            if(refraction_0)
            {
                _S1708 = volume_1;
            }
            else
            {
                _S1708 = false;
            }
            float push_2;
            if(_S1708)
            {
                push_2 = GlassRounding_0(position_78, eye_1);
            }
            else
            {
                push_2 = _S1707;
            }
            float3 _S1709;
            if(refraction_0)
            {
                _S1709 = path_3.direction_26;
            }
            else
            {
                _S1709 = geometryNormal_14;
            }
            path_3.origin_12 = position_78 + _S1709 * push_2;
            float3 _S1710 = (float3)1.0f;
            path_3.throughput_0 = _S1710;
            bool _S1711;
            if(refraction_0)
            {
                _S1711 = volume_1;
            }
            else
            {
                _S1711 = false;
            }
            path_3.inside_2 = _S1711;
            float3 _S1712;
            if(_S1711)
            {
                _S1712 = attenuationColor_3;
            }
            else
            {
                _S1712 = _S1710;
            }
            path_3.attenuationColor_2 = _S1712;
            float _S1713;
            if(path_3.inside_2)
            {
                _S1713 = attenuationDistance_2;
            }
            else
            {
                _S1713 = 0.0f;
            }
            path_3.attenuationDistance_1 = _S1713;
            float t_9;
            bool valid_3;
            bool moving_10;
            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S1714 = path_3;
            float _S1715;
            if(refraction_0)
            {
                _S1715 = push_2;
            }
            else
            {
                _S1715 = 0.0f;
            }
            uint _S1716;
            if(refraction_0)
            {
                _S1716 = GlassSurfaceCount_0();
            }
            else
            {
                _S1716 = 3U;
            }
            bool _S1717 = !refraction_0;
            float3 radiance_13 = TracedPath_0(_S1714, _S1701, _S1715, 0.0f, _S1716 + MetalBounceCount_0(_S1717), _S1717, TracedLobeNone_0(), _S1710, 0.0f, t_9, valid_3, moving_10, highlights_1, own_1);
            float3 radiance_14 = radiance_13 + highlights_1;
            bool _S1718;
            if(valid_3)
            {
                _S1718 = t_9 < 60000.0f;
            }
            else
            {
                _S1718 = false;
            }
            float3 radiance_15;
            if(_S1718)
            {
                float3 airLight_3;
                float3 airTransmittance_1;
                AerialPerspectiveBetween_0(_S1702, _S1702 + t_9, airLight_3, airTransmittance_1);
                radiance_15 = radiance_14 * airTransmittance_1 + airLight_3;
            }
            else
            {
                radiance_15 = radiance_14;
            }
            float _S1719;
            if(valid_3)
            {
                _S1719 = 1.0f;
            }
            else
            {
                _S1719 = 0.0f;
            }
            light_37[_S1704] = float4(radiance_15, _S1719);
        }
        rayIt_1 = rayIt_1 + 1U;
    }
    return;
}

static float4 gFragmentGlass_0 = float4(0.0f, 0.0f, 0.0f, 0.0f);

void GlassLight_0(float roughness_27, bool dispersion_0, inout float4  traced_3[int(5)])
{
    float share_19 = smoothstep(0.019999999552965164f, 0.059999998658895493f, roughness_27);
    float4 red_0 = traced_3[2U];
    uint _S1720;
    if(dispersion_0)
    {
        _S1720 = 1U;
    }
    else
    {
        _S1720 = 0U;
    }
    float4 green_0 = traced_3[2U + _S1720];
    if(dispersion_0)
    {
        _S1720 = 2U;
    }
    else
    {
        _S1720 = 0U;
    }
    float4 blue_0 = traced_3[2U + _S1720];
    bool _S1721;
    if(share_19 <= 0.0f)
    {
        _S1721 = true;
    }
    else
    {
        _S1721 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;
    }
    if(_S1721)
    {
        return;
    }
    float3 light_38 = float3(red_0.x, green_0.y, blue_0.z);
    StructuredBuffer<ViewData_0 > _S1722 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1723 = gShadingViewId_0;
    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {
        _S1721 = (_S1722[_S1723].previousEyePosition_0.w) > 1.5f;
    }
    else
    {
        _S1721 = false;
    }
    float3 light_39;
    float count_9;
    if(_S1721)
    {
        float4 kept_16 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1724 = kept_16.w;
        if(_S1724 >= 1.0f)
        {
            float count_10 = min(_S1724, 127.0f) + 1.0f;
            light_39 = lerp(kept_16.xyz, light_38, (float3)(1.0f / count_10));
            count_9 = count_10;
        }
        else
        {
            light_39 = light_38;
            count_9 = 1.0f;
        }
    }
    else
    {
        light_39 = light_38;
        count_9 = 1.0f;
    }
    gFragmentGlass_0 = float4(light_39, count_9);
    if(count_9 > 1.0f)
    {
        float3 _S1725 = light_39 * count_9 * 9.0f;
        float _S1726 = count_9 * 9.0f;
        int y_5 = int(-2);
        float3 sum_5 = _S1725;
        float weights_8 = _S1726;
        for(;;)
        {
            if(y_5 <= int(2))
            {
            }
            else
            {
                break;
            }
            int x_8 = int(-2);
            float3 sum_6 = sum_5;
            float weights_9 = weights_8;
            for(;;)
            {
                if(x_8 <= int(2))
                {
                }
                else
                {
                    break;
                }
                if(x_8 == int(0))
                {
                    _S1721 = y_5 == int(0);
                }
                else
                {
                    _S1721 = false;
                }
                if(_S1721)
                {
                    x_8 = x_8 + int(1);
                    continue;
                }
                float4 beside_3 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0) + int2(x_8, y_5), int(0)));
                float weight_14 = beside_3.w * float((int(3) - abs(x_8)) * (int(3) - abs(y_5)));
                float weights_10 = weights_9 + weight_14;
                sum_6 = sum_6 + weight_14 * beside_3.xyz;
                weights_9 = weights_10;
                x_8 = x_8 + int(1);
            }
            y_5 = y_5 + int(1);
            sum_5 = sum_6;
            weights_8 = weights_9;
        }
        light_39 = sum_5 / weights_8;
    }
    float3 shown_4 = lerp(light_38, light_39, (float3)share_19);
    if(dispersion_0)
    {
        traced_3[2U][int(0)] = shown_4.x;
        traced_3[3U][int(1)] = shown_4.y;
        traced_3[4U][int(2)] = shown_4.z;
    }
    else
    {
        traced_3[2U].xyz = shown_4;
    }
    return;
}

float3 TransmissionDecompress_0(float3 color_15, float exposure_2)
{
    return color_15 / max(1.0f - max(max(color_15.x, color_15.y), color_15.z) * exposure_2, 0.0010000000474974513f);
}

float3 TransmittedLight_0(float3 normal_66, float3 view_50, float3 position_79, float roughness_28, float ior_7, float thickness_5, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{
    float3 ray_6 = TransmittedRay_0(normal_66, view_50, ior_7);
    StructuredBuffer<ViewData_0 > _S1727 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    float2 local_8;
    float _S1728 = TransmittedInView_0(position_79 + ray_6 * thickness_5, gPushConstants_0.frameIndex_0, viewId_7, local_8);
    uint width_9;
    uint height_5;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_9, height_5, levels_1);
    float4 behind_4 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1727[viewId_7].viewport_0.xy + saturate(local_8) * _S1727[viewId_7].viewport_0.zw) / float2(float(width_9), float(height_5)), log2(float(width_9)) * roughness_28 * saturate(ior_7 * 2.0f - 2.0f));
    uint _S1729 = gPushConstants_0.frameIndex_0;
    float3 seen_11 = TransmissionDecompress_0(behind_4.xyz, _S1727[viewId_7].exposure_1);
    bool _S1730;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        _S1730 = (behind_4.w) > 0.0f;
    }
    else
    {
        _S1730 = false;
    }
    float3 seen_12;
    if(_S1730)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;
        AerialPerspectiveAt_0(_S1729, int(0), saturate(local_8), viewId_7, distance(_S1727[viewId_7].eyePosition_0.xyz, position_79), toHereLight_0, toHereTransmittance_0);
        seen_12 = max(seen_11 - behind_4.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    else
    {
        seen_12 = seen_11;
    }
    float3 _S1731 = EnvironmentRadiance_1(int(0), ray_6, roughness_28);
    float3 fogLight_4;
    float3 fogTransmittance_3;
    FogToSkyFrom_0(_S1729, int(0), ray_6, position_79, roughness_28, fogLight_4, fogTransmittance_3);
    float3 _S1732 = _S1731 * fogTransmittance_3 + fogLight_4;
    float3 water_3;
    bool _S1733 = EnvironmentUnderWater_0(int(0), position_79, ray_6, water_3);
    float3 environment_0;
    if(_S1733)
    {
        environment_0 = water_3;
    }
    else
    {
        environment_0 = _S1732;
    }
    float3 seen_13 = seen_12 + (1.0f - behind_4.w) * environment_0;
    float3 absorbed_0;
    if(attenuationDistance_3 > 0.0f)
    {
        absorbed_0 = pow(max(attenuationColor_4, (float3)9.99999997475242708e-07f), (float3)(thickness_5 / attenuationDistance_3));
    }
    else
    {
        absorbed_0 = (float3)1.0f;
    }
    float3 _S1734 = (float3)_S1728;
    float3 _S1735 = lerp(environment_0, seen_13, _S1734) * absorbed_0;
    float3 light_40;
    if((traced_4.w) > 0.0f)
    {
        float3 _S1736 = traced_4.xyz;
        light_40 = lerp(lerp(_S1736, seen_13 * absorbed_0, _S1734), _S1736, (float3)TransmittedTracedShare_0(roughness_28, ior_7));
    }
    else
    {
        light_40 = _S1735;
    }
    return light_40;
}

void SurfaceUnderSpecular_0(inout Surface_0 surface_16, float3 specular_4)
{
    float3 _S1737 = 1.0f - specular_4;
    surface_16.diffuseColor_0 = surface_16.diffuseColor_0 * _S1737;
    surface_16.diffuseTransmissionColor_0 = surface_16.diffuseTransmissionColor_0 * _S1737;
    return;
}

uint DebugViewGi_0(uint debugView_3)
{
    bool _S1738;
    if(debugView_3 >= 16U)
    {
        _S1738 = debugView_3 < 31U;
    }
    else
    {
        _S1738 = false;
    }
    uint _S1739;
    if(_S1738)
    {
        _S1739 = debugView_3 - 16U + 1U;
    }
    else
    {
        _S1739 = 0U;
    }
    return _S1739;
}

uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
}

GiVoxel_0 GiVoxelAt_0(GiData_0 gi_28, uint3 voxel_22)
{
    return gSetModelInstances_gGiVoxels_0[gi_28.voxelFirst_0 + GiVoxelIndex_0(voxel_22, GiLevelSize_0(gi_28, 0U))];
}

float3 GiReferenceOrigin_0(GiData_0 gi_29, float3 position_80, float3 normal_67, float3 view_51)
{
    float _S1740 = gi_29.volumeOrigin_0.w;
    float3 _S1741 = position_80 + normal_67 * (2.0f * _S1740);
    uint stepIt_2 = 0U;
    float3 origin_16 = _S1741;
    for(;;)
    {
        if(stepIt_2 < 3U)
        {
        }
        else
        {
            break;
        }
        int3 _S1742 = int3(floor(GiVoxelCoordinate_0(gi_29, origin_16, 0U)));
        if(!GiInside_0(_S1742, GiLevelSize_0(gi_29, 0U)))
        {
            break;
        }
        GiVoxel_0 voxel_23 = GiVoxelAt_0(gi_29, uint3(_S1742));
        if(((voxel_23.albedo_0) >> int(24)) == 0U)
        {
            break;
        }
        float3 out_0 = GiVoxelNormal_0(voxel_23.normal_0);
        float3 center_1 = gi_29.volumeOrigin_0.xyz + (float3(_S1742) + 0.5f) * _S1740;
        float3 _S1743;
        if(any(view_51 != 0.0f))
        {
            _S1743 = view_51;
        }
        else
        {
            _S1743 = position_80 - center_1;
        }
        float3 out_1;
        if((dot(out_0, _S1743)) < 0.0f)
        {
            out_1 = - out_0;
        }
        else
        {
            out_1 = out_0;
        }
        float3 origin_17 = origin_16 + out_1 * (1.5f * _S1740);
        stepIt_2 = stepIt_2 + 1U;
        origin_16 = origin_17;
    }
    return origin_16;
}

float4 GiMarch_0(GiData_0 gi_30, float3 origin_18, float3 direction_33, float end_3, bool skipEmptyBlocks_0, float emissionReach_2)
{
    bool left_5;
    float _S1744;
    if(EmittersLight_0())
    {
        _S1744 = 1.00000001504746622e+30f;
    }
    else
    {
        _S1744 = emissionReach_2;
    }
    uint clipIt_13 = gi_30.clip_0;
    float travelled_2 = 0.0f;
    for(;;)
    {
        if(clipIt_13 < (gi_30.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_35 = GiClipViewAt_0(clipIt_13);
        uint3 size_18 = clip_35.volumeSize_1.xyz;
        uint3 _S1745 = GiLevelVoxels_0(size_18, 2U);
        float3 _S1746 = origin_18 + direction_33 * travelled_2;
        float _S1747 = clip_35.volumeOrigin_1.w;
        float3 start_3 = (_S1746 - clip_35.volumeOrigin_1.xyz) / _S1747 + direction_33 * 0.0010000000474974513f;
        int3 _S1748 = int3(floor(start_3));
        int3 voxel_24 = _S1748;
        vector<bool,3> _S1749 = direction_33 >= 0.0f;
        int3 _S1750 = (int3)int(-1);
        int3 _S1751 = select(_S1749, (int3)int(1), _S1750);
        float3 inverse_3 = 1.0f / max(abs(direction_33), (float3)9.99999993922529029e-09f);
        float3 next_5 = select(_S1749, float3(_S1748 + int(1)) - start_3, start_3 - float3(_S1748)) * inverse_3;
        float _S1752 = (end_3 - travelled_2) / _S1747;
        float _S1753 = GiFadeBoxExit_0(clip_35.fadeCenter_1, clip_35.fadeExtent_1, _S1746, direction_33) / _S1747;
        float3 _S1754 = (float3)0.0f;
        float t_10 = 0.0f;
        int3 block_1 = _S1750;
        float passedT_1 = -1.0e+09f;
        float3 passedRadiance_0 = _S1754;
        uint steps_0 = 0U;
        for(;;)
        {
            if(t_10 < _S1752)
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
                uint _S1755;
                InterlockedAdd(gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][1U], 1U, _S1755);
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
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][2U + axisIt_1] = asuint(origin_18[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][5U + axisIt_1] = asuint(direction_33[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][12U + axisIt_1] = asuint(float(voxel_24[axisIt_1]));
                    axisIt_1 = axisIt_1 + 1U;
                }
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][8U] = asuint(float(clipIt_13));
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][9U] = asuint(t_10);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][10U] = asuint(_S1752);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][11U] = asuint(_S1753);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][15U] = asuint(travelled_2);
                return float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            bool _S1756;
            if(!GiInside_0(voxel_24, size_18))
            {
                _S1756 = true;
            }
            else
            {
                _S1756 = t_10 > _S1753;
            }
            if(_S1756)
            {
                left_5 = true;
                break;
            }
            int3 at_38 = voxel_24 >> 2U;
            bool _S1757;
            if(skipEmptyBlocks_0)
            {
                _S1757 = any(at_38 != block_1);
            }
            else
            {
                _S1757 = false;
            }
            float t_11;
            float passedT_2;
            float t_12;
            bool skipped_0;
            if(_S1757)
            {
                if((gSetModelInstances_gGiFlags_0[clip_35.flagFirst_1 + GiVoxelIndex_0(uint3(at_38), _S1745) * 3U] >> 8U) != (clip_35.frameStamp_1))
                {
                    float3 _S1758 = float3(select(_S1749, (at_38 + int(1)) << 2U, at_38 << 2U));
                    if((direction_33.x) >= 0.0f)
                    {
                        t_11 = 1.0f;
                    }
                    else
                    {
                        t_11 = -1.0f;
                    }
                    if((direction_33.y) >= 0.0f)
                    {
                        passedT_2 = 1.0f;
                    }
                    else
                    {
                        passedT_2 = -1.0f;
                    }
                    if((direction_33.z) >= 0.0f)
                    {
                        t_12 = 1.0f;
                    }
                    else
                    {
                        t_12 = -1.0f;
                    }
                    float3 exits_0 = (_S1758 - start_3) * inverse_3 * float3(t_11, passedT_2, t_12);
                    float t_13 = max(min(exits_0.x, min(exits_0.y, exits_0.z)), t_10) + 0.0010000000474974513f;
                    float3 position_81 = start_3 + direction_33 * t_13;
                    int3 _S1759 = int3(floor(position_81));
                    voxel_24 = _S1759;
                    next_5 = select(_S1749, float3(_S1759 + int(1)) - position_81, position_81 - float3(_S1759)) * inverse_3 + t_13;
                    skipped_0 = true;
                    t_11 = t_13;
                }
                else
                {
                    skipped_0 = false;
                    t_11 = t_10;
                }
                block_1 = at_38;
            }
            else
            {
                skipped_0 = false;
                t_11 = t_10;
            }
            if(!skipped_0)
            {
                uint _S1760 = clip_35.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_24), size_18);
                float4 found_7 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[_S1760]);
                float3 passedRadiance_1;
                if((found_7.w) > 0.0f)
                {
                    float3 _S1761;
                    if((GiVoxelFaces_0(gSetModelInstances_gGiVoxels_0[_S1760])) == 2U)
                    {
                        _S1761 = found_7.xyz;
                    }
                    else
                    {
                        if((t_11 - passedT_1) < 2.0f)
                        {
                            return float4(passedRadiance_0, 0.0f);
                        }
                        else
                        {
                            float3 radiance_16 = found_7.xyz;
                            float hit_15 = travelled_2 + t_11 * _S1747;
                            if(hit_15 < _S1744)
                            {
                                passedRadiance_1 = max(radiance_16 - float3(GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1760].emissionRG_0), GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1760].emissionB_0).x) * (1.0f - hit_15 * hit_15 / (_S1744 * _S1744)), _S1754);
                            }
                            else
                            {
                                passedRadiance_1 = radiance_16;
                            }
                            return float4(passedRadiance_1, 0.0f);
                        }
                    }
                    passedT_2 = t_11;
                    passedRadiance_1 = _S1761;
                }
                else
                {
                    passedT_2 = passedT_1;
                    passedRadiance_1 = passedRadiance_0;
                }
                bool _S1762;
                if((next_5.x) < (next_5.y))
                {
                    _S1762 = (next_5.x) < (next_5.z);
                }
                else
                {
                    _S1762 = false;
                }
                if(_S1762)
                {
                    float _S1763 = next_5.x;
                    next_5[int(0)] = next_5[int(0)] + inverse_3.x;
                    voxel_24[int(0)] = voxel_24[int(0)] + _S1751.x;
                    t_12 = _S1763;
                }
                else
                {
                    if((next_5.y) < (next_5.z))
                    {
                        float _S1764 = next_5.y;
                        next_5[int(1)] = next_5[int(1)] + inverse_3.y;
                        voxel_24[int(1)] = voxel_24[int(1)] + _S1751.y;
                        t_12 = _S1764;
                    }
                    else
                    {
                        float _S1765 = next_5.z;
                        next_5[int(2)] = next_5[int(2)] + inverse_3.z;
                        voxel_24[int(2)] = voxel_24[int(2)] + _S1751.z;
                        t_12 = _S1765;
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
        if(!left_5)
        {
            break;
        }
        float travelled_3 = travelled_2 + t_10 * _S1747;
        clipIt_13 = clipIt_13 + 1U;
        travelled_2 = travelled_3;
    }
    return float4(0.0f, 0.0f, 0.0f, 1.0f);
}

float3 GiPixelReference_0(float3 position_82, float3 normal_68, float3 view_52)
{
    uint clipCount_4 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiData_0 last_9 = GiClip_0(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0 - 1U);
    float _S1766 = length(float3(last_9.volumeSize_0.xyz)) * last_9.volumeOrigin_0.w;
    float3 sum_7;
    if((abs(normal_68.y)) < 0.89999997615814209f)
    {
        sum_7 = cross(normal_68, float3(0.0f, 1.0f, 0.0f));
    }
    else
    {
        sum_7 = cross(normal_68, float3(1.0f, 0.0f, 0.0f));
    }
    float3 tangent_6 = normalize(sum_7);
    float3 _S1767 = cross(normal_68, tangent_6);
    uint kRays_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].referenceRayCount_0;
    uint hash_10 = ((asuint(position_82.x * 7919.0f) * 73856093U) ^ (asuint(position_82.y * 7919.0f) * 19349663U)) ^ (asuint(position_82.z * 7919.0f) * 83492791U);
    uint hash_11 = (hash_10 ^ (hash_10 >> int(16))) * 73244475U;
    float _S1768 = float(hash_11 & 65535U) / 6.5536e+04f * 6.2831854820251465f;
    float _S1769 = float(hash_11 >> int(16)) / 6.5536e+04f;
    float3 _S1770 = (float3)0.0f;
    uint rayFirst_1 = 0U;
    uint clipIt_14 = 0U;
    float remaining_7 = 1.0f;
    sum_7 = _S1770;
    for(;;)
    {
        bool _S1771;
        if(clipIt_14 < clipCount_4)
        {
            _S1771 = rayFirst_1 < kRays_0;
        }
        else
        {
            _S1771 = false;
        }
        if(_S1771)
        {
        }
        else
        {
            break;
        }
        uint _S1772 = clipIt_14 + 1U;
        bool _S1773 = _S1772 == clipCount_4;
        float weight_15;
        if(_S1773)
        {
            weight_15 = 1.0f;
        }
        else
        {
            weight_15 = GiClipWeight_0(GiClipViewAt_0(clipIt_14), position_82);
        }
        if(weight_15 <= 0.0f)
        {
            clipIt_14 = _S1772;
            continue;
        }
        uint rayEnd_0;
        if(_S1773)
        {
            rayEnd_0 = kRays_0;
        }
        else
        {
            rayEnd_0 = min(rayFirst_1 + uint(round(remaining_7 * weight_15 * float(kRays_0))), kRays_0);
        }
        float remaining_8 = remaining_7 * (1.0f - weight_15);
        if(rayEnd_0 <= rayFirst_1)
        {
            remaining_7 = remaining_8;
            clipIt_14 = _S1772;
            continue;
        }
        GiData_0 gi_31 = GiClip_0(clipIt_14);
        float3 _S1774 = GiReferenceOrigin_0(gi_31, position_82, normal_68, view_52);
        uint rayIt_2 = rayFirst_1;
        float3 sum_8 = sum_7;
        for(;;)
        {
            if(rayIt_2 < rayEnd_0)
            {
            }
            else
            {
                break;
            }
            float _S1775 = float(rayIt_2);
            float u_11 = frac((_S1775 + _S1769) / float(kRays_0));
            float r_14 = sqrt(u_11);
            float phi_1 = _S1775 * 2.3999631404876709f + _S1768;
            float3 direction_34 = normalize(tangent_6 * (r_14 * cos(phi_1)) + _S1767 * (r_14 * sin(phi_1)) + normal_68 * sqrt(max(1.0f - u_11, 0.0f)));
            GiRayHit_0 hit_16;
            bool _S1776 = GiTraceBvh_0(gi_31, _S1774, direction_34, _S1766, 0.0f, hit_16, false, -1.0f);
            float4 traced_5;
            if(_S1776)
            {
                traced_5 = hit_16.radiance_9;
            }
            else
            {
                float4 _S1777 = GiMarch_0(gi_31, _S1774, direction_34, _S1766, false, 0.0f);
                traced_5 = _S1777;
            }
            float3 sum_9 = sum_8 + (traced_5.xyz + traced_5.w * EnvironmentRadianceSeenAt_0(int(0), direction_34, _S1774));
            rayIt_2 = rayIt_2 + 1U;
            sum_8 = sum_9;
        }
        rayFirst_1 = rayEnd_0;
        remaining_7 = remaining_8;
        sum_7 = sum_8;
        clipIt_14 = _S1772;
    }
    return sum_7 / float(kRays_0);
}

float3 DebugClipColor_0(uint level_18)
{
    switch(level_18)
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

GiSample_0 GiSampleAt_1(float3 position_83, float3 normal_69, GiSeen_0 seen_14)
{
    return GiSampleAt_0(position_83, normal_69, normal_69 * 1.5f, seen_14);
}

float3 GiClipDebug_0(float3 position_84, float3 normal_70, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    uint clipCount_5 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    float3 _S1778 = (float3)0.0f;
    uint finest_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_15 = 0U;
    float remaining_9 = 1.0f;
    float3 color_16 = _S1778;
    for(;;)
    {
        bool _S1779;
        if(clipIt_15 < clipCount_5)
        {
            _S1779 = remaining_9 > 0.0f;
        }
        else
        {
            _S1779 = false;
        }
        if(_S1779)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_36 = GiClipViewAt_0(clipIt_15);
        float weight_16 = GiClipWeight_0(clip_36, position_84);
        if(weight_16 <= 0.0f)
        {
            clipIt_15 = clipIt_15 + 1U;
            continue;
        }
        uint finest_1;
        if(finest_0 == clipCount_5)
        {
            finest_1 = clipIt_15;
        }
        else
        {
            finest_1 = finest_0;
        }
        float3 color_17 = color_16 + remaining_9 * weight_16 * DebugClipColor_0(clip_36.level_1);
        float remaining_10 = remaining_9 * (1.0f - weight_16);
        finest_0 = finest_1;
        remaining_9 = remaining_10;
        color_16 = color_17;
        clipIt_15 = clipIt_15 + 1U;
    }
    if(!grid_0)
    {
        if(finest_0 == clipCount_5)
        {
            color_16 = (float3)0.019999999552965164f;
        }
        return color_16;
    }
    GiSample_0 sample_14 = GiSampleAt_1(position_84, normal_70, GiSeenNone_0());
    float3 irradiance_3;
    if(sample_14.valid_1)
    {
        irradiance_3 = GiEvaluate_0(sample_14, normal_70);
    }
    else
    {
        irradiance_3 = (float3)-1.0f;
    }
    if(finest_0 == clipCount_5)
    {
        return irradiance_3;
    }
    GiClipView_0 clip_37 = GiClipViewAt_0(finest_0);
    float3 coordinate_11 = (position_84 - clip_37.volumeOrigin_1.xyz) / clip_37.volumeOrigin_1.w;
    float3 across_12 = step(abs(normal_70), (float3)0.89999997615814209f);
    bool onVoxel_0 = any(select((abs(frac(coordinate_11 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_12, _S1778) > 0.0f);
    float3 _S1780 = max(irradiance_3, _S1778);
    if(any(select((abs(frac(coordinate_11 / clip_37.probeSpacing_0) - 0.5f) * clip_37.probeSpacing_0) < 0.079999998211860657f, across_12, _S1778) > 0.0f))
    {
        return (float3)1.0f;
    }
    if(onVoxel_0)
    {
        return lerp(_S1780, DebugClipColor_0(GiClipViewAt_0(finest_0).level_1), (float3)0.60000002384185791f);
    }
    return irradiance_3;
}

int3 GiProbeBase_0(GiData_0 gi_32, float3 position_85, out float3 fraction_0)
{
    float3 coordinate_12 = (position_85 - gi_32.probeOrigin_0.xyz) / gi_32.probeOrigin_0.w - 0.5f;
    int3 _S1781 = int3(floor(coordinate_12));
    fraction_0 = coordinate_12 - float3(_S1781);
    return _S1781;
}

uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}

float3 GiProbesDebug_0(float3 position_86, float3 normal_71)
{
    uint _S1782 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_16 = 0U;
    for(;;)
    {
        if(clipIt_16 < _S1782)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_33 = GiClip_0(clipIt_16);
        float3 coordinate_13 = GiVoxelCoordinate_0(gi_33, position_86, 0U);
        bool _S1783;
        if(any(coordinate_13 < 0.0f))
        {
            _S1783 = true;
        }
        else
        {
            _S1783 = any(coordinate_13 >= float3(GiLevelSize_0(gi_33, 0U)));
        }
        if(_S1783)
        {
            clipIt_16 = clipIt_16 + 1U;
            continue;
        }
        float3 fraction_1;
        int3 _S1784 = GiProbeBase_0(gi_33, position_86, fraction_1);
        float3 _S1785 = normal_71 * normal_71;
        float3 _S1786 = (float3)0.0f;
        uint cornerIt_8 = 0U;
        float3 result_21 = _S1786;
        for(;;)
        {
            if(cornerIt_8 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_11 = int3(int(cornerIt_8 & 1U), int((cornerIt_8 >> int(1)) & 1U), int(cornerIt_8 >> int(2)));
            float3 weights_11 = select(offset_11 != int(0), fraction_1, 1.0f - fraction_1);
            uint first_15 = (gi_33.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1784 + offset_11, (int3)int(0), int3(gi_33.probeSize_0.xyz) - int(1))), gi_33.probeSize_0)) * 6U;
            float _S1787 = _S1785.x;
            float3 _S1788;
            if((normal_71.x) >= 0.0f)
            {
                _S1788 = gSetModelInstances_gGiIrradiance_0[first_15].xyz;
            }
            else
            {
                _S1788 = gSetModelInstances_gGiIrradiance_0[first_15 + 1U].xyz;
            }
            float3 _S1789 = _S1787 * _S1788;
            float _S1790 = _S1785.y;
            float3 _S1791;
            if((normal_71.y) >= 0.0f)
            {
                _S1791 = gSetModelInstances_gGiIrradiance_0[first_15 + 2U].xyz;
            }
            else
            {
                _S1791 = gSetModelInstances_gGiIrradiance_0[first_15 + 3U].xyz;
            }
            float3 _S1792 = _S1789 + _S1790 * _S1791;
            float _S1793 = _S1785.z;
            float3 _S1794;
            if((normal_71.z) >= 0.0f)
            {
                _S1794 = gSetModelInstances_gGiIrradiance_0[first_15 + 4U].xyz;
            }
            else
            {
                _S1794 = gSetModelInstances_gGiIrradiance_0[first_15 + 5U].xyz;
            }
            float3 result_22 = result_21 + weights_11.x * weights_11.y * weights_11.z * max(_S1792 + _S1793 * _S1794, _S1786);
            cornerIt_8 = cornerIt_8 + 1U;
            result_21 = result_22;
        }
        return result_21;
    }
    return (float3)-1.0f;
}

float3 GiProbeLatticePosition_0(GiData_0 gi_34, uint3 probe_1)
{
    return gi_34.probeOrigin_0.xyz + (float3(probe_1) + 0.5f) * gi_34.probeOrigin_0.w;
}

float3 GiProbeOffset_0(uint offsetIndex_0)
{
    if(offsetIndex_0 == 4294967295U)
    {
        return (float3)0.0f;
    }
    uint first_16 = offsetIndex_0 * 6U;
    return float3(gSetModelInstances_gGiIrradiance_0[first_16 + 2U].w, gSetModelInstances_gGiIrradiance_0[first_16 + 3U].w, gSetModelInstances_gGiIrradiance_0[first_16 + 4U].w);
}

float3 GiProbePosition_0(GiData_0 gi_35, uint3 probe_2, uint offsetIndex_1)
{
    return GiProbeLatticePosition_0(gi_35, probe_2) + GiProbeOffset_0(offsetIndex_1);
}

int2 GiDepthTexelWrap_0(int2 texel_6)
{
    int2 _S1795 = texel_6;
    bool _S1796;
    if((texel_6.x) < int(0))
    {
        _S1796 = true;
    }
    else
    {
        _S1796 = (_S1795.x) >= int(16);
    }
    int _S1797;
    if(_S1796)
    {
        if((_S1795.x) < int(0))
        {
            _S1797 = int(-1) - _S1795.x;
        }
        else
        {
            _S1797 = int(31) - _S1795.x;
        }
        _S1795[int(0)] = _S1797;
        _S1795[int(1)] = int(15) - _S1795.y;
    }
    if((_S1795.y) < int(0))
    {
        _S1796 = true;
    }
    else
    {
        _S1796 = (_S1795.y) >= int(16);
    }
    if(_S1796)
    {
        if((_S1795.y) < int(0))
        {
            _S1797 = int(-1) - _S1795.y;
        }
        else
        {
            _S1797 = int(31) - _S1795.y;
        }
        _S1795[int(1)] = _S1797;
        _S1795[int(0)] = int(15) - _S1795.x;
    }
    return _S1795;
}

struct GiDepthTaps_0
{
    uint  texel_7[int(4)];
    float  weight_17[int(4)];
};

GiDepthTaps_0 GiDepthTapsAt_0(float3 direction_35)
{
    float2 st_4 = (GiOctahedral_0(direction_35) * 0.5f + 0.5f) * 16.0f - 0.5f;
    int2 _S1798 = int2(floor(st_4));
    float2 _S1799 = st_4 - float2(_S1798);
    GiDepthTaps_0 taps_2;
    uint cornerIt_9 = 0U;
    for(;;)
    {
        if(cornerIt_9 < 4U)
        {
        }
        else
        {
            break;
        }
        int2 offset_12 = int2(int(cornerIt_9 & 1U), int(cornerIt_9 >> int(1)));
        int2 texel_8 = GiDepthTexelWrap_0(_S1798 + offset_12);
        float2 weights_12 = select(offset_12 != int(0), _S1799, 1.0f - _S1799);
        taps_2.texel_7[cornerIt_9] = uint(texel_8.y) * 16U + uint(texel_8.x);
        taps_2.weight_17[cornerIt_9] = weights_12.x * weights_12.y;
        cornerIt_9 = cornerIt_9 + 1U;
    }
    return taps_2;
}

float3 GiUnpackDepth_0(uint v_9)
{
    float mean_2 = (f16tof32((v_9 & 65535U)));
    float magnitude_0 = abs(mean_2);
    float spread_14 = float((v_9 >> int(16)) & 255U) / 255.0f * 4.0f * magnitude_0;
    float nearest_0 = float(v_9 >> int(24)) / 255.0f * magnitude_0;
    float _S1800 = spread_14 * spread_14 + mean_2 * mean_2;
    float _S1801;
    if(mean_2 < 0.0f)
    {
        _S1801 = - nearest_0;
    }
    else
    {
        _S1801 = nearest_0;
    }
    return float3(mean_2, _S1800, _S1801);
}

float3 GiProbeStateDebug_0(float3 position_87, float3 normal_72)
{
    uint _S1802 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_17 = 0U;
    for(;;)
    {
        if(clipIt_17 < _S1802)
        {
        }
        else
        {
            break;
        }
        if((GiClipWeight_0(GiClipViewAt_0(clipIt_17), position_87)) <= 0.0f)
        {
            clipIt_17 = clipIt_17 + 1U;
            continue;
        }
        GiData_0 gi_36 = GiClip_0(clipIt_17);
        float _S1803 = gi_36.probeOrigin_0.w;
        float _S1804 = gi_36.volumeOrigin_0.w;
        float3 _S1805 = position_87 + normal_72 * max(0.20000000298023224f * _S1803, _S1804);
        float3 fraction_2;
        int3 _S1806 = GiProbeBase_0(gi_36, position_87, fraction_2);
        float3 _S1807 = (float3)0.0f;
        uint cornerIt_10 = 0U;
        float3 result_23 = _S1807;
        for(;;)
        {
            if(cornerIt_10 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_13 = int3(int(cornerIt_10 & 1U), int((cornerIt_10 >> int(1)) & 1U), int(cornerIt_10 >> int(2)));
            uint3 _S1808 = uint3(clamp(_S1806 + offset_13, (int3)int(0), int3(gi_36.probeSize_0.xyz) - int(1)));
            float3 weights_13 = select(offset_13 != int(0), fraction_2, 1.0f - fraction_2);
            float weight_18 = weights_13.x * weights_13.y * weights_13.z;
            uint probeIndex_0 = gi_36.probeFirst_0 + GiProbeIndex_0(_S1808, gi_36.probeSize_0);
            float3 probePosition_0 = GiProbePosition_0(gi_36, _S1808, probeIndex_0);
            float inside_3;
            if((gSetModelInstances_gGiIrradiance_0[probeIndex_0 * 6U + 5U].w) > 0.25f)
            {
                inside_3 = 1.0f;
            }
            else
            {
                inside_3 = 0.0f;
            }
            float3 toProbe_0 = probePosition_0 - _S1805;
            uint state_1;
            float nearest_1;
            float empty_0;
            bool _S1809;
            bool _S1810;
            if(GiTracesBvh_0(gi_36))
            {
                if((dot(toProbe_0, normal_72)) < 0.0f)
                {
                    cornerIt_10 = cornerIt_10 + 1U;
                    continue;
                }
                float3 toPoint_2 = position_87 + normal_72 * (0.5f * _S1804) - probePosition_0;
                float pointDistance_0 = length(toPoint_2);
                BvhHit_0 hit_17 = GiTraceTriangles_0(gi_36, probePosition_0, toPoint_2 / max(pointDistance_0, 9.99999997475242708e-07f), max(pointDistance_0 - 0.05000000074505806f * _S1804, 0.0f), false, false, false);
                bool _S1811 = !BvhHitSomething_0(hit_17);
                if(_S1811)
                {
                    _S1809 = !hit_17.capped_0;
                }
                else
                {
                    _S1809 = false;
                }
                bool _S1812;
                if(_S1809)
                {
                    state_1 = 0U;
                }
                else
                {
                    if(_S1811)
                    {
                        _S1810 = true;
                    }
                    else
                    {
                        _S1810 = hit_17.frontFace_0;
                    }
                    if(_S1810)
                    {
                        _S1812 = true;
                    }
                    else
                    {
                        _S1812 = ((hit_17.flags_3) & 1U) != 0U;
                    }
                    if(_S1812)
                    {
                        clipIt_17 = 1U;
                    }
                    else
                    {
                        clipIt_17 = 2U;
                    }
                    state_1 = clipIt_17;
                }
                bool _S1813 = inside_3 == 0.0f;
                if(_S1813)
                {
                    _S1810 = state_1 == 2U;
                }
                else
                {
                    _S1810 = false;
                }
                if(_S1810)
                {
                    nearest_1 = 1.0f;
                }
                else
                {
                    nearest_1 = 0.0f;
                }
                if(_S1813)
                {
                    _S1812 = state_1 == 1U;
                }
                else
                {
                    _S1812 = false;
                }
                if(_S1812)
                {
                    empty_0 = 1.0f;
                }
                else
                {
                    empty_0 = 0.0f;
                }
                result_23 = result_23 + weight_18 * float3(inside_3, nearest_1, empty_0);
                cornerIt_10 = cornerIt_10 + 1U;
                continue;
            }
            float distance_11 = length(toProbe_0);
            GiDepthTaps_0 _S1814 = GiDepthTapsAt_0(- toProbe_0 / max(distance_11, 9.99999997475242708e-07f));
            float2 _S1815 = (float2)0.0f;
            nearest_1 = 1.0e+09f;
            state_1 = 0U;
            float2 moments_1 = _S1815;
            for(;;)
            {
                if(state_1 < 4U)
                {
                }
                else
                {
                    break;
                }
                float3 tap_3 = GiUnpackDepth_0(gSetModelInstances_gGiProbeDepth_0[gi_36.depthFirst_0 + (probeIndex_0 - gi_36.probeFirst_0) * 256U + _S1814.texel_7[state_1]]);
                float2 moments_2 = moments_1 + _S1814.weight_17[state_1] * float2(abs(tap_3.x), tap_3.y);
                float _S1816 = min(nearest_1, abs(tap_3.z));
                uint _S1817 = state_1 + 1U;
                nearest_1 = _S1816;
                state_1 = _S1817;
                moments_1 = moments_2;
            }
            float _S1818 = moments_1.x;
            if(_S1818 < 0.0010000000474974513f)
            {
                empty_0 = 1.0f;
            }
            else
            {
                empty_0 = 0.0f;
            }
            float d_15 = distance_11 / _S1803;
            float variance_3 = max(moments_1.y - _S1818 * _S1818, 0.0f) + 9.9999997473787516e-05f;
            float visibility_0;
            if(d_15 > _S1818)
            {
                float delta_2 = d_15 - _S1818;
                float visibility_1 = variance_3 / (variance_3 + delta_2 * delta_2);
                visibility_0 = visibility_1 * (visibility_1 * visibility_1);
            }
            else
            {
                visibility_0 = 1.0f;
            }
            float visibility_2;
            if(nearest_1 < 1.0e+08f)
            {
                visibility_2 = visibility_0 * (1.0f - smoothstep(nearest_1 * 1.5f + 0.10000000149011612f, nearest_1 * 2.0f + 0.20000000298023224f, d_15));
            }
            else
            {
                visibility_2 = visibility_0;
            }
            if(empty_0 == 0.0f)
            {
                _S1809 = inside_3 == 0.0f;
            }
            else
            {
                _S1809 = false;
            }
            if(_S1809)
            {
                _S1810 = visibility_2 < 0.5f;
            }
            else
            {
                _S1810 = false;
            }
            float failing_0;
            if(_S1810)
            {
                failing_0 = 1.0f;
            }
            else
            {
                failing_0 = 0.0f;
            }
            if((dot(toProbe_0, normal_72)) < 0.0f)
            {
                cornerIt_10 = cornerIt_10 + 1U;
                continue;
            }
            result_23 = result_23 + weight_18 * float3(inside_3, empty_0, failing_0);
            cornerIt_10 = cornerIt_10 + 1U;
        }
        return pow(result_23, (float3)2.2000000476837158f);
    }
    return (float3)-1.0f;
}

int3 GiWorldCellOf_0(float3 position_88, uint level_19)
{
    return int3(floor(position_88 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_19))));
}

float3 GiWorldIrradiance_0(float3 position_89, float3 normal_73, float distance_12)
{
    uint frameIndex_19 = gPushConstants_0.frameIndex_0;
    bool _S1819;
    if(Skipped_0(4U))
    {
        _S1819 = true;
    }
    else
    {
        _S1819 = (gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldOn_0) == 0U;
    }
    if(_S1819)
    {
        return (float3)-1.0f;
    }
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldLevelCount_0;
    uint _S1820 = GiWorldBucket_0(normal_73);
    uint levelIt_0 = uint(clamp(floor(log2(max(distance_12 / 64.0f, gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldCellSide_0) / gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldCellSide_0)), 0.0f, float(gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldLevelCount_0 - 1U)));
    for(;;)
    {
        if(levelIt_0 < levelCount_2)
        {
        }
        else
        {
            break;
        }
        uint cell_10 = GiWorldFind_0(GiWorldCellOf_0(position_89, levelIt_0), levelIt_0, _S1820, false);
        if(cell_10 == 4294967295U)
        {
            levelIt_0 = levelIt_0 + 1U;
            continue;
        }
        uint count_11 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, 3U)] == 0U)
        {
            _S1819 = true;
        }
        else
        {
            if(count_11 < 16U)
            {
                _S1819 = (levelIt_0 + 1U) < levelCount_2;
            }
            else
            {
                _S1819 = false;
            }
        }
        if(_S1819)
        {
            levelIt_0 = levelIt_0 + 1U;
            continue;
        }
        float3  faces_6[int(6)];
        GiWorldLoadFaces_0(cell_10, faces_6, 16U);
        float3 w_2 = normal_73 * normal_73;
        float3 x_9;
        if((normal_73.x) >= 0.0f)
        {
            x_9 = faces_6[int(0)];
        }
        else
        {
            x_9 = faces_6[int(1)];
        }
        float3 y_6;
        if((normal_73.y) >= 0.0f)
        {
            y_6 = faces_6[int(2)];
        }
        else
        {
            y_6 = faces_6[int(3)];
        }
        float3 z_6;
        if((normal_73.z) >= 0.0f)
        {
            z_6 = faces_6[int(4)];
        }
        else
        {
            z_6 = faces_6[int(5)];
        }
        return max(w_2.x * x_9 + w_2.y * y_6 + w_2.z * z_6, (float3)0.0f);
    }
    return (float3)-1.0f;
}

GiSeen_0 GiSeenPixel_0(uint2 pixel_13)
{
    float4 masks_1 = gSetGlobalTextures_gTextures_0[105U].Load(int3(int2(pixel_13), int(0)));
    GiSeen_0 seen_15;
    seen_15.masks_0[int(0)] = asuint(masks_1.x);
    seen_15.masks_0[int(1)] = asuint(masks_1.y);
    return seen_15;
}

GiSeen_0 GiSeenFragment_0()
{
    GiSeen_0 _S1821;
    if(gFragmentGiSides_0)
    {
        _S1821 = GiSeenPixel_0(gFragmentPixel_0);
    }
    else
    {
        _S1821 = GiSeenNone_0();
    }
    return _S1821;
}

GiSample_0 GiSampleSurface_1(float3 position_90, float3 normal_74, float3 view_53, GiSeen_0 seen_16, bool retry_1)
{
    bool moving_11;
    GiSample_0 _S1822 = GiSampleSurface_0(position_90, normal_74, view_53, seen_16, retry_1, moving_11, true);
    return _S1822;
}

float4 GiRadianceAt_0(GiData_0 gi_37, int3 voxel_25)
{
    uint3 size_19 = GiLevelSize_0(gi_37, 0U);
    if(!GiInside_0(voxel_25, size_19))
    {
        return (float4)0.0f;
    }
    return GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[gi_37.voxelFirst_0 + GiVoxelIndex_0(uint3(voxel_25), size_19)]);
}

float3 GiVoxelDebug_0(GiData_0 gi_38, float3 position_91, float3 normal_75, uint debug_1)
{
    float _S1823;
    if(debug_1 == 4U)
    {
        _S1823 = 1.0f;
    }
    else
    {
        _S1823 = -1.0f;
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
        int3 _S1824 = int3(floor(GiVoxelCoordinate_0(gi_38, position_91 + normal_75 * (_S1823 * t_14 * gi_38.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1824, GiLevelSize_0(gi_38, 0U)))
        {
            return float3(0.0f, 1.0f, 1.0f);
        }
        GiVoxel_0 found_8 = GiVoxelAt_0(gi_38, uint3(_S1824));
        if(((found_8.albedo_0) >> int(24)) == 0U)
        {
            t_14 = t_14 + 0.5f;
            continue;
        }
        if(debug_1 == 5U)
        {
            return GiUnpackRgba8_0(found_8.albedo_0).xyz;
        }
        return GiRadianceAt_0(gi_38, _S1824).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}

GiSample_0 GiSampleClip_1(GiClipView_0 gi_39, float3 position_92, float3 normal_76, float3 bias_7)
{
    return GiSampleClip_0(gi_39, position_92, normal_76, bias_7, false, GiSeenNone_0());
}

float3 GiIrradianceResolved_0(GiData_0 gi_40, float3 position_93, float3 normal_77, bool weightOnly_0)
{
    GiSample_0 sample_15 = GiSampleClip_1(GiClipViewAt_0(gi_40.clip_0), position_93, normal_77, normal_77 * 1.5f);
    if(weightOnly_0)
    {
        return (float3)sample_15.last_4.w;
    }
    float3 _S1825;
    if(sample_15.valid_1)
    {
        _S1825 = GiEvaluate_0(sample_15, normal_77);
    }
    else
    {
        _S1825 = (float3)-1.0f;
    }
    return _S1825;
}

float3 GiIrradianceAt_0(GiData_0 gi_41, float3 position_94, float3 normal_78, uint debug_2)
{
    bool _S1826;
    if(debug_2 >= 3U)
    {
        _S1826 = debug_2 <= 5U;
    }
    else
    {
        _S1826 = false;
    }
    if(_S1826)
    {
        return GiVoxelDebug_0(gi_41, position_94, normal_78, debug_2);
    }
    return GiIrradianceResolved_0(gi_41, position_94, normal_78, debug_2 == 2U);
}

float3 GiIrradiance_0(float3 position_95, float3 normal_79, uint debug_3, float3 view_54)
{
    if(debug_3 == 13U)
    {
        float3 _S1827 = GiPixelReference_0(position_95, normal_79, view_54);
        return _S1827;
    }
    bool _S1828;
    if(debug_3 == 7U)
    {
        _S1828 = true;
    }
    else
    {
        _S1828 = debug_3 == 8U;
    }
    if(_S1828)
    {
        return GiClipDebug_0(position_95, normal_79, debug_3 == 8U);
    }
    if(debug_3 == 12U)
    {
        return GiProbesDebug_0(position_95, normal_79);
    }
    if(debug_3 == 14U)
    {
        float3 _S1829 = GiProbeStateDebug_0(position_95, normal_79);
        return _S1829;
    }
    if(debug_3 == 15U)
    {
        float3 _S1830 = GiWorldIrradiance_0(position_95, normal_79, length(position_95 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));
        return _S1830;
    }
    if(debug_3 < 2U)
    {
        _S1828 = true;
    }
    else
    {
        _S1828 = debug_3 > 5U;
    }
    float3 result_24;
    if(_S1828)
    {
        GiSample_0 sample_16;
        if(any(view_54 != 0.0f))
        {
            GiSample_0 _S1831 = GiSampleSurface_1(position_95, normal_79, view_54, GiSeenFragment_0(), true);
            sample_16 = _S1831;
        }
        else
        {
            sample_16 = GiSampleAt_1(position_95, normal_79, GiSeenNone_0());
        }
        if(sample_16.valid_1)
        {
            result_24 = GiEvaluate_0(sample_16, normal_79);
        }
        else
        {
            result_24 = (float3)-1.0f;
        }
        return result_24;
    }
    GiData_0 gi_42 = GiClip_0(0U);
    if((gi_42.enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    float3 _S1832 = (float3)0.0f;
    uint clipIt_18 = 0U;
    float remaining_11 = 1.0f;
    result_24 = _S1832;
    float covered_3 = 0.0f;
    for(;;)
    {
        if(clipIt_18 < (gi_42.clipCount_0))
        {
            _S1828 = remaining_11 > 0.0f;
        }
        else
        {
            _S1828 = false;
        }
        if(_S1828)
        {
        }
        else
        {
            break;
        }
        float weight_19 = GiClipWeight_0(GiClipViewAt_0(clipIt_18), position_95);
        if(weight_19 <= 0.0f)
        {
            clipIt_18 = clipIt_18 + 1U;
            continue;
        }
        GiData_0 _S1833;
        if(clipIt_18 == 0U)
        {
            _S1833 = gi_42;
        }
        else
        {
            _S1833 = GiClip_0(clipIt_18);
        }
        float3 value_4 = GiIrradianceAt_0(_S1833, position_95, normal_79, debug_3);
        bool _S1834;
        if(debug_3 >= 3U)
        {
            _S1834 = debug_3 <= 5U;
        }
        else
        {
            _S1834 = false;
        }
        if(_S1834)
        {
            return value_4;
        }
        float share_20 = remaining_11 * weight_19;
        float remaining_12 = remaining_11 - share_20;
        if(any(value_4 < 0.0f))
        {
            remaining_11 = remaining_12;
            clipIt_18 = clipIt_18 + 1U;
            continue;
        }
        float3 result_25 = result_24 + share_20 * value_4;
        float covered_4 = covered_3 + share_20;
        remaining_11 = remaining_12;
        result_24 = result_25;
        covered_3 = covered_4;
        clipIt_18 = clipIt_18 + 1U;
    }
    if(covered_3 > 0.0f)
    {
        result_24 = result_24 / covered_3;
    }
    else
    {
        result_24 = (float3)-1.0f;
    }
    return result_24;
}

float4 GiNearAtFragment_0()
{
    if(!gFragmentGiNear_0)
    {
        return float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    if(GiNearAccumulated_0(GiClip_0(0U)))
    {
        return gSetGlobalTextures_gTextures_0[38U + ((GiClip_0(0U).nearFrame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    }
    return gSetGlobalTextures_gTextures_0[34U + ((GiClip_0(0U).nearFrame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
}

float GiLookupTrust_1(GiSample_0 sample_17, bool moving_12)
{
    float _S1835;
    if(sample_17.valid_1)
    {
        float _S1836 = sample_17.last_4.w;
        if(moving_12)
        {
            _S1835 = 0.019999999552965164f;
        }
        else
        {
            _S1835 = 0.20000000298023224f;
        }
        _S1835 = saturate(_S1836 / _S1835);
    }
    else
    {
        _S1835 = 0.0f;
    }
    return _S1835;
}

float3 GiNearIrradiance_0(float4 near_2, float3 indirect_3, float trust_1)
{
    float _S1837 = near_2.w;
    bool _S1838;
    if(_S1837 < 0.0f)
    {
        _S1838 = true;
    }
    else
    {
        _S1838 = (indirect_3.x) < 0.0f;
    }
    if(_S1838)
    {
        return indirect_3;
    }
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {
        _S1838 = true;
    }
    else
    {
        _S1838 = show_0 == 3U;
    }
    if(_S1838)
    {
        _S1838 = true;
    }
    else
    {
        _S1838 = show_0 == 4U;
    }
    if(_S1838)
    {
        return near_2.xyz;
    }
    if(show_0 == 2U)
    {
        return (float3)pow(saturate(_S1837), 2.2000000476837158f);
    }
    return lerp(near_2.xyz, indirect_3, (float3)(pow(saturate(_S1837), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_1));
}

bool EmitterCausticsTraced_0()
{
    return (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).causticPhotonCount_0) > 0U;
}

float3 EmitterCausticsAt_0(int2 pixel_14)
{
    if(!EmitterCausticsTraced_0())
    {
        return (float3)0.0f;
    }
    return gSetGlobalTextures_gTextures_0[108U].Load(int3(pixel_14, int(0))).xyz;
}

float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {
        return (float3)-1.0f;
    }
    float4 light_41 = gSetGlobalTextures_gTextures_0[47U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    float3 _S1839;
    if((light_41.w) >= 0.0f)
    {
        _S1839 = light_41.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));
    }
    else
    {
        _S1839 = (float3)-1.0f;
    }
    return _S1839;
}

float4 ReflectionPredictedIndirect_0(GiSample_0 gi_43, float3 indirect_4, float seen_17, float giTrust_0, float share_21, float3 direction_36)
{
    float4 _S1840;
    if((indirect_4.x) >= 0.0f)
    {
        _S1840 = float4(lerp(indirect_4, GiEvaluate_0(gi_43, direction_36), (float3)giTrust_0) * share_21, seen_17 * (1.0f - share_21));
    }
    else
    {
        _S1840 = float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    return _S1840;
}

float3 ReflectionPredictedFrom_0(float3 environmentPart_0, float4 indirectPart_0)
{
    float _S1841 = indirectPart_0.w;
    float3 _S1842;
    if(_S1841 >= 0.0f)
    {
        _S1842 = environmentPart_0 * _S1841 + indirectPart_0.xyz;
    }
    else
    {
        _S1842 = environmentPart_0;
    }
    return _S1842;
}

uint ReflectionStride_0()
{
    return 1U << (((gPushConstants_0.traced_0) >> 7U) & 3U);
}

float3 OceanSeenNormal_0(Surface_0 surface_17, float3 view_55)
{
    float nDotV_3 = dot(surface_17.normal_28, view_55);
    float3 flat_1 = view_55 - nDotV_3 * surface_17.normal_28;
    float flatLength_0 = length(flat_1);
    if(flatLength_0 < 9.9999997473787516e-05f)
    {
        return surface_17.normal_28;
    }
    float3 toward_3 = flat_1 / flatLength_0;
    float _S1843 = surface_17.roughness_11;
    float _S1844 = max(_S1843 * _S1843, 0.0010000000474974513f);
    float _S1845 = surface_17.anisotropy_2;
    float alphaT_1 = lerp(_S1844, 1.0f, _S1845 * _S1845);
    float cosine_15 = dot(toward_3, surface_17.anisotropyT_0);
    return normalize(surface_17.normal_28 + OceanSeenSlope_0(sqrt(0.5f * lerp(_S1844 * _S1844, alphaT_1 * alphaT_1, cosine_15 * cosine_15)), max(nDotV_3, 0.0f) / flatLength_0) * toward_3);
}

float3 OceanSeen_0(float3 normal_80, float3 up_3, float3 view_56, out float seenUp_0)
{
    float nDotV_4 = saturate(dot(normal_80, view_56));
    float3 seen_18 = 0.746268630027771f * view_56 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - nDotV_4 * nDotV_4)) - 0.746268630027771f * nDotV_4) * normal_80;
    float _S1846 = dot(seen_18, up_3);
    seenUp_0 = _S1846;
    float3 seen_19;
    if(_S1846 < 0.0f)
    {
        float3 _S1847 = normalize(seen_18 - seenUp_0 * up_3);
        seenUp_0 = 0.0f;
        seen_19 = _S1847;
    }
    else
    {
        seen_19 = seen_18;
    }
    return seen_19;
}

float3 OceanWaterSkyAt_0(float3 pure_0, float3 many_0, float seenUp_1)
{
    float at_39 = saturate(seenUp_1) * 32.0f;
    uint _S1848 = min(uint(at_39), 31U);
    float3 parts_0 = lerp(kOceanWaterSky_0[_S1848], kOceanWaterSky_0[_S1848 + 1U], (float3)(at_39 - float(_S1848)));
    float _S1849 = parts_0.y;
    return _S1849 + pure_0 * (parts_0.x - _S1849) + many_0 * parts_0.z;
}

float3 OceanWaterSky_0(float3 pure_1, float3 many_1, float3 normal_81, float3 up_4, float3 view_57)
{
    float seenUp_2;
    float3 _S1850 = OceanSeen_0(normal_81, up_4, view_57, seenUp_2);
    return OceanWaterSkyAt_0(pure_1, many_1, seenUp_2);
}

uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S1851 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S1852 = (extent_3 + _S1851.stride_0 - 1U) / _S1851.stride_0;
    return _S1852;
}

float3 EmitterUnpackNormal_0(float packed_1)
{
    uint value_5 = uint(packed_1);
    float2 folded_0 = float2(float(value_5 & 2047U), float(value_5 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S1853 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));
    float3 normal_82 = _S1853;
    if((_S1853.z) < 0.0f)
    {
        normal_82.xy = (1.0f - abs(normal_82.yx)) * select((normal_82.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(normal_82);
}

float3 SpecularFresnel_0(Surface_0 surface_18, float cosine_16)
{
    if((surface_18.seaFoam_0) > 0.0f)
    {
        return (float3)(surface_18.f90_3 * OceanFresnelIn_0(cosine_16));
    }
    return FresnelSchlick_0(surface_18.f0_4, surface_18.f90_3, cosine_16);
}

float DistributionGgxAnisotropic_0(float nDotH_1, float tDotH_0, float bDotH_0, float alphaT_2, float alphaB_0)
{
    float a2_0 = alphaT_2 * alphaB_0;
    float3 f_9 = float3(alphaB_0 * tDotH_0, alphaT_2 * bDotH_0, a2_0 * nDotH_1);
    float w2_1 = a2_0 / dot(f_9, f_9);
    return a2_0 * w2_1 * w2_1 / 3.1415927410125732f;
}

float VisibilityGgxAnisotropic_0(float nDotL_3, float nDotV_5, float tDotV_0, float bDotV_0, float tDotL_0, float bDotL_0, float alphaT_3, float alphaB_1)
{
    float sum_10 = nDotL_3 * length(float3(alphaT_3 * tDotV_0, alphaB_1 * bDotV_0, nDotV_5)) + nDotV_5 * length(float3(alphaT_3 * tDotL_0, alphaB_1 * bDotL_0, nDotL_3));
    float _S1854;
    if(sum_10 > 0.0f)
    {
        _S1854 = 0.5f / sum_10;
    }
    else
    {
        _S1854 = 0.0f;
    }
    return _S1854;
}

float DistributionGgx_0(float nDotH_2, float alpha_5)
{
    float alpha2_1 = alpha_5 * alpha_5;
    float d_16 = nDotH_2 * nDotH_2 * (alpha2_1 - 1.0f) + 1.0f;
    return alpha2_1 / (3.1415927410125732f * d_16 * d_16);
}

float VisibilitySmithGgxCorrelated_0(float nDotL_4, float nDotV_6, float alpha_6)
{
    float alpha2_2 = alpha_6 * alpha_6;
    float _S1855 = 1.0f - alpha2_2;
    float sum_11 = nDotL_4 * sqrt(nDotV_6 * nDotV_6 * _S1855 + alpha2_2) + nDotV_6 * sqrt(nDotL_4 * nDotL_4 * _S1855 + alpha2_2);
    float _S1856;
    if(sum_11 > 0.0f)
    {
        _S1856 = 0.5f / sum_11;
    }
    else
    {
        _S1856 = 0.0f;
    }
    return _S1856;
}

float3 BaseLobe_0(Surface_0 surface_19, float3 view_58, float3 toLight_19, float nDotL_5)
{
    float _S1857 = surface_19.roughness_11;
    float _S1858 = max(_S1857 * _S1857, 0.0010000000474974513f);
    float _S1859 = max(dot(surface_19.normal_28, view_58), 9.9999997473787516e-05f);
    float3 halfway_1 = normalize(toLight_19 + view_58);
    float nDotH_3 = saturate(dot(surface_19.normal_28, halfway_1));
    float3 fresnel_1 = lerp(SpecularFresnel_0(surface_19, saturate(dot(view_58, halfway_1))), surface_19.iridescenceFresnel_0, (float3)surface_19.iridescence_1);
    float3 diffuse_2 = (1.0f - surface_19.diffuseTransmission_1) * (1.0f - surface_19.sea_3) * surface_19.diffuseColor_0 / 3.1415927410125732f;
    float3 specular_5;
    if((surface_19.seaFoam_0) > 0.0f)
    {
        float2 alphas_3 = (float2)_S1858;
        float3 _S1860 = float3(sqrt(max(1.0f - nDotH_3 * nDotH_3, 0.0f)), 0.0f, nDotH_3);
        float3 _S1861 = float3(sqrt(max(1.0f - _S1859 * _S1859, 0.0f)), 0.0f, _S1859);
        float3 _S1862 = float3(sqrt(max(1.0f - nDotL_5 * nDotL_5, 0.0f)), 0.0f, nDotL_5);
        float3 l_0;
        float3 h_4;
        if((surface_19.anisotropy_2) > 0.0f)
        {
            alphas_3[int(0)] = lerp(_S1858, 1.0f, surface_19.anisotropy_2 * surface_19.anisotropy_2);
            float3 _S1863 = float3(dot(surface_19.anisotropyT_0, halfway_1), dot(surface_19.anisotropyB_0, halfway_1), nDotH_3);
            float3 _S1864 = float3(dot(surface_19.anisotropyT_0, toLight_19), dot(surface_19.anisotropyB_0, toLight_19), nDotL_5);
            specular_5 = float3(dot(surface_19.anisotropyT_0, view_58), dot(surface_19.anisotropyB_0, view_58), _S1859);
            l_0 = _S1864;
            h_4 = _S1863;
        }
        else
        {
            specular_5 = _S1861;
            l_0 = _S1862;
            h_4 = _S1860;
        }
        float _S1865 = OceanLobeSeen_0(alphas_3, specular_5);
        float _S1866 = OceanLobeSeen_0(max(alphas_3, (float2)sqrt(2.0f * gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].slopeVariance_0)), l_0);
        bool _S1867;
        if(_S1865 > 0.0f)
        {
            _S1867 = _S1866 > 0.0f;
        }
        else
        {
            _S1867 = false;
        }
        float both_2;
        if(_S1867)
        {
            both_2 = 1.0f / (1.0f / _S1865 + 1.0f / _S1866 - 1.0f);
        }
        else
        {
            both_2 = 0.0f;
        }
        specular_5 = fresnel_1 * OceanLobeDistribution_0(alphas_3, h_4) * both_2 / (4.0f * max(nDotL_5, 9.9999997473787516e-05f) * _S1859);
    }
    else
    {
        if((surface_19.anisotropy_2) > 0.0f)
        {
            float alphaT_4 = lerp(_S1858, 1.0f, surface_19.anisotropy_2 * surface_19.anisotropy_2);
            specular_5 = fresnel_1 * DistributionGgxAnisotropic_0(nDotH_3, dot(surface_19.anisotropyT_0, halfway_1), dot(surface_19.anisotropyB_0, halfway_1), alphaT_4, _S1858) * VisibilityGgxAnisotropic_0(nDotL_5, _S1859, dot(surface_19.anisotropyT_0, view_58), dot(surface_19.anisotropyB_0, view_58), dot(surface_19.anisotropyT_0, toLight_19), dot(surface_19.anisotropyB_0, toLight_19), alphaT_4, _S1858);
        }
        else
        {
            specular_5 = fresnel_1 * DistributionGgx_0(nDotH_3, _S1858) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S1859, _S1858);
        }
    }
    return diffuse_2 + specular_5 * SpecularEnergyCompensation_0(surface_19.f0_4, EnvironmentBrdfTerms_0(surface_19.roughness_11, _S1859));
}

float3 EmitterSpecular_0(Surface_0 surface_20, float3 view_59, float3 position_96)
{
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S1868 = extent_4.x;
    uint _S1869 = _S1868 * extent_4.y;
    uint _S1870 = 49U + ((data_0.frame_0) & 1U);
    float _S1871 = distance(position_96, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);
    float _S1872 = max(0.0099999997764825821f * _S1871, 9.99999997475242708e-07f);
    float _S1873 = 0.0020000000949949026f * _S1871;
    Surface_0 specular_6 = surface_20;
    float3 _S1874 = (float3)0.0f;
    specular_6.diffuseColor_0 = _S1874;
    specular_6.sea_3 = 0.0f;
    float2 at_40 = float2(gFragmentPixel_0) / float(data_0.stride_0);
    int2 _S1875 = int2(floor(at_40));
    float2 _S1876 = at_40 - float2(_S1875);
    int corner_7 = int(0);
    float weights_14 = 0.0f;
    float3 total_6 = _S1874;
    for(;;)
    {
        if(corner_7 < int(4))
        {
        }
        else
        {
            break;
        }
        int _S1877 = corner_7 & int(1);
        int _S1878 = corner_7 >> int(1);
        int2 tap_4 = _S1875 + int2(_S1877, _S1878);
        bool _S1879;
        if(any(tap_4 < int(0)))
        {
            _S1879 = true;
        }
        else
        {
            _S1879 = any(tap_4 >= int2(extent_4));
        }
        if(_S1879)
        {
            corner_7 = corner_7 + int(1);
            continue;
        }
        float4 seen_20 = gSetGlobalTextures_gTextures_0[_S1870].Load(int3(tap_4, int(0)));
        float _S1880 = seen_20.w;
        if(_S1880 < 0.0f)
        {
            corner_7 = corner_7 + int(1);
            continue;
        }
        float similar_0 = exp(- abs(dot(seen_20.xyz - position_96, surface_20.geometryNormal_7)) / _S1872) * pow(saturate(dot(EmitterUnpackNormal_0(_S1880), surface_20.geometryNormal_7)), 8.0f);
        float _S1881;
        if(_S1877 != int(0))
        {
            _S1881 = _S1876.x;
        }
        else
        {
            _S1881 = 1.0f - _S1876.x;
        }
        float _S1882;
        if(_S1878 != int(0))
        {
            _S1882 = _S1876.y;
        }
        else
        {
            _S1882 = 1.0f - _S1876.y;
        }
        float w_3 = _S1881 * _S1882 * similar_0;
        float weights_15 = weights_14 + w_3;
        uint index_16 = uint(tap_4.y) * _S1868 + uint(tap_4.x);
        uint4 light_42 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1869 + index_16];
        uint _S1883 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1869 + index_16].w;
        if(_S1883 == 0U)
        {
            weights_14 = weights_15;
            corner_7 = corner_7 + int(1);
            continue;
        }
        uint _S1884 = 3U * _S1869 + index_16;
        EmitterPoint_0 point_14;
        point_14.position_68 = asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1884].xyz);
        point_14.normal_58 = EmitterUnpackNormal_0(asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1884].w));
        point_14.emission_7 = asfloat(light_42.xyz);
        point_14.area_0 = 0.0f;
        point_14.doubleSided_0 = _S1883 == 2U;
        float3 toPoint_3;
        float distance_13;
        float geometry_4 = EmitterGeometry_0(position_96, surface_20.normal_28, point_14, _S1873 * _S1873, toPoint_3, distance_13);
        if(geometry_4 <= 0.0f)
        {
            weights_14 = weights_15;
            corner_7 = corner_7 + int(1);
            continue;
        }
        float3 total_7 = total_6 + w_3 * BaseLobe_0(specular_6, view_59, toPoint_3, dot(surface_20.normal_28, toPoint_3)) * point_14.emission_7 * geometry_4;
        weights_14 = weights_15;
        total_6 = total_7;
        corner_7 = corner_7 + int(1);
    }
    if(weights_14 > 9.9999997473787516e-05f)
    {
        total_6 = total_6 / weights_14;
    }
    else
    {
        total_6 = _S1874;
    }
    return total_6;
}

float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_2)
{
    return now_0;
}

float3 DebugHeat_0(float t_15)
{
    float _S1885 = saturate(t_15);
    float3 color_18;
    if(_S1885 < 0.20000000298023224f)
    {
        color_18 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S1885 / 0.20000000298023224f));
    }
    else
    {
        if(_S1885 < 0.40000000596046448f)
        {
            color_18 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S1885 - 0.20000000298023224f) / 0.20000000298023224f));
        }
        else
        {
            if(_S1885 < 0.60000002384185791f)
            {
                color_18 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S1885 - 0.40000000596046448f) / 0.20000000298023224f));
            }
            else
            {
                if(_S1885 < 0.80000001192092896f)
                {
                    color_18 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S1885 - 0.60000002384185791f) / 0.20000000298023224f));
                }
                else
                {
                    color_18 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S1885 - 0.80000001192092896f) / 0.20000000298023224f));
                }
            }
        }
    }
    return color_18 * color_18;
}

bool LightOutOfRange_0(uint lightIndex_11, float3 position_97)
{
    LightData_0 _S1886 = gSetModelInstances_gLights_0.Load(lightIndex_11);
    float3 offset_14 = _S1886.positionRange_0.xyz - position_97;
    float _S1887 = _S1886.positionRange_0.w;
    bool _S1888;
    if(_S1887 > 0.0f)
    {
        _S1888 = (dot(offset_14, offset_14)) >= (_S1887 * _S1887);
    }
    else
    {
        _S1888 = false;
    }
    return _S1888;
}

float3 LightMirror_0(uint lightIndex_12, LightData_0 light_43, float3 position_98, float3 geometryNormal_15, out float3 toMirror_0, out float3 unfocused_4, out float swing_4)
{
    toMirror_0 = float3(0.0f, -1.0f, 0.0f);
    float3 _S1889 = (float3)0.0f;
    unfocused_4 = _S1889;
    swing_4 = 0.0f;
    if(Skipped_0(12288U))
    {
        return _S1889;
    }
    uint _S1890 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1891 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    bool _S1892;
    if((_S1891[int(0)].present_0) == 0U)
    {
        _S1892 = true;
    }
    else
    {
        _S1892 = (_S1891[int(0)].lightSideCount_0) < 2U;
    }
    if(_S1892)
    {
        _S1892 = true;
    }
    else
    {
        _S1892 = lightIndex_12 != (_S1891[int(0)].light_0);
    }
    if(_S1892)
    {
        return _S1889;
    }
    float over_2 = - LightWaterDepth_0(_S1890, int(0), position_98);
    if(!(over_2 > 0.0f))
    {
        return _S1889;
    }
    float metersPerUnit_4 = gPushConstants_0.metersPerUnit_0;
    float3 toLight_20;
    float falloff_2 = LightFalloff_0(light_43, position_98, toLight_20);
    toMirror_0 = float3(toLight_20.x, - toLight_20.y, toLight_20.z);
    if(falloff_2 <= 0.0f)
    {
        _S1892 = true;
    }
    else
    {
        _S1892 = (dot(geometryNormal_15, toMirror_0)) <= 0.0f;
    }
    if(_S1892)
    {
        return _S1889;
    }
    float2 place_18 = position_98.xz * metersPerUnit_4;
    float outside_0;
    if((OceanLightHeld_0(_S1890, int(0), lightIndex_12, 1U, place_18, over_2)) < 1.0f)
    {
        float3 sea_4 = position_98 + toMirror_0 * (over_2 / (toLight_20.y * metersPerUnit_4));
        ShadowMapPlace_0 mapPlace_0;
        if((gPushConstants_0.shadows_0) != 0U)
        {
            uint _S1893 = PlaceInShadowMap_0(lightIndex_12, light_43, sea_4, float3(0.0f, 1.0f, 0.0f), toLight_20, mapPlace_0);
            _S1892 = _S1893 == 0U;
        }
        else
        {
            _S1892 = false;
        }
        if(_S1892)
        {
            float _S1894 = ShadowMapFilter_0(mapPlace_0.uv_8, mapPlace_0.depth_8);
            outside_0 = _S1894;
        }
        else
        {
            outside_0 = 1.0f;
        }
    }
    else
    {
        outside_0 = 1.0f;
    }
    float rest_1;
    float _S1895 = OceanLightFocusing_0(_S1890, int(0), lightIndex_12, 1U, place_18, over_2, geometryNormal_15.xz, rest_1, swing_4);
    float3 _S1896 = (float3)(falloff_2 * OceanFresnelIn_0(toLight_20.y));
    unfocused_4 = _S1896;
    return _S1896 * (_S1895 + (outside_0 - 1.0f) * rest_1);
}

float SheenAlpha_0(float roughness_29)
{
    float _S1897 = max(roughness_29, 0.070000000298023224f);
    return _S1897 * _S1897;
}

float DistributionCharlie_0(float nDotH_4, float roughness_30)
{
    float alpha_7 = SheenAlpha_0(roughness_30);
    return (2.0f + 1.0f / alpha_7) * pow(max(1.0f - nDotH_4 * nDotH_4, 0.0f), 0.5f / alpha_7) / 6.2831854820251465f;
}

float SheenLambda_0(float cosine_17, float alpha_8)
{
    float _S1898 = 1.0f - alpha_8;
    float t_16 = _S1898 * _S1898;
    float a_9 = lerp(25.324499130249023f, 21.547300338745117f, t_16);
    float b_9 = lerp(3.324350118637085f, 3.8298699855804443f, t_16);
    float c_5 = lerp(0.16800999641418457f, 0.19822999835014343f, t_16);
    float d_17 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_16);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_16);
    bool _S1899 = cosine_17 < 0.5f;
    float x_10;
    if(_S1899)
    {
        x_10 = cosine_17;
    }
    else
    {
        x_10 = 0.5f;
    }
    float l_1 = a_9 / (1.0f + b_9 * pow(x_10, c_5)) + d_17 * x_10 + e_0;
    if(_S1899)
    {
        return exp(l_1);
    }
    float x1_0 = 1.0f - cosine_17;
    return exp(2.0f * l_1 - (a_9 / (1.0f + b_9 * pow(x1_0, c_5)) + d_17 * x1_0 + e_0));
}

float VisibilitySheen_0(float nDotL_6, float nDotV_7, float roughness_31)
{
    float alpha_9 = SheenAlpha_0(roughness_31);
    return saturate(1.0f / ((1.0f + SheenLambda_0(nDotV_7, alpha_9) + SheenLambda_0(nDotL_6, alpha_9)) * 4.0f * nDotV_7 * nDotL_6));
}

float OceanParticlePhase_0(float cosine_18)
{
    float half2_1 = 0.5f * (1.0f - cosine_18);
    float delta_3 = 133.33332824707031f * half2_1;
    float deltaNu_1 = pow(delta_3, -0.29174995422363281f);
    float _S1900 = 1.0f - delta_3;
    float _S1901 = -0.29174995422363281f * _S1900;
    float _S1902 = 1.0f - deltaNu_1;
    float back_3 = pow(133.33332824707031f, -0.29174995422363281f);
    return (_S1901 - _S1902 + (delta_3 * _S1902 - _S1901) / half2_1) / (12.566370964050293f * _S1900 * _S1900 * deltaNu_1) + (1.0f - back_3) / (6651.798828125f * back_3) * (3.0f * cosine_18 * cosine_18 - 1.0f);
}

float3 OceanWaterAngles_0(float3 pure_2, float3 many_2, float3 normal_83, float3 up_5, float3 view_60, float3 toLight_21)
{
    float upDotL_0 = saturate(dot(up_5, toLight_21));
    float seenUp_3;
    float3 seen_21 = OceanSeen_0(normal_83, up_5, view_60, seenUp_3);
    float underL_0 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_0 * upDotL_0));
    float cosine_19 = - dot(0.746268630027771f * toLight_21 + (underL_0 - 0.746268630027771f * upDotL_0) * up_5, seen_21);
    float particles_0 = OceanParticlePhase_0(cosine_19) / OceanParticlePhase_0(-1.0f);
    return 2.0f * (particles_0 + pure_2 * (OceanPurePhase_0(cosine_19) / OceanPurePhase_0(-1.0f) - particles_0) + many_2 * (1.0f - cosine_19 * cosine_19)) / (underL_0 + seenUp_3) * (1.0f - OceanFresnelIn_0(upDotL_0)) / 0.97888815402984619f;
}

float OceanParticlePhaseAt_0(float cosine_20)
{
    float _S1903 = min(cosine_20, cos(0.082199998199939728f));
    float half2_2 = 0.5f * (1.0f - _S1903);
    float delta_4 = 133.33332824707031f * half2_2;
    float deltaNu_2 = pow(delta_4, -0.29174995422363281f);
    float off_1 = 1.0f - delta_4;
    float first_17;
    if((abs(off_1)) < 0.019999999552965164f)
    {
        first_17 = (0.18843398988246918f - -0.86368715763092041f * off_1 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_1 / 6.0f) / half2_2) / (12.566370964050293f * deltaNu_2);
    }
    else
    {
        float _S1904 = -0.29174995422363281f * off_1;
        float _S1905 = 1.0f - deltaNu_2;
        first_17 = (_S1904 - _S1905 + (delta_4 * _S1905 - _S1904) / half2_2) / (12.566370964050293f * off_1 * off_1 * deltaNu_2);
    }
    float back_4 = pow(133.33332824707031f, -0.29174995422363281f);
    return first_17 + (1.0f - back_4) / (6651.798828125f * back_4) * (3.0f * _S1903 * _S1903 - 1.0f);
}

float3 OceanWaterLit_0(float3 pure_3, float3 many_3, float3 normal_84, float3 into_3, float3 view_61, float3 toLight_22, float deviation_0)
{
    float shares_1;
    float3 sum_12;
    float intoDotL_0 = dot(into_3, toLight_22);
    if(intoDotL_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 flat_2 = toLight_22 - intoDotL_0 * into_3;
    float flatLength_1 = length(flat_2);
    bool _S1906;
    if(deviation_0 < 9.9999997473787516e-05f)
    {
        _S1906 = true;
    }
    else
    {
        _S1906 = flatLength_1 < 9.9999997473787516e-05f;
    }
    if(_S1906)
    {
        return OceanWaterAngles_0(pure_3, many_3, normal_84, into_3, view_61, toLight_22) * intoDotL_0;
    }
    float3 _S1907 = flat_2 / flatLength_1;
    float seenUp_4;
    float3 _S1908 = OceanSeen_0(normal_84, into_3, view_61, seenUp_4);
    float3 _S1909 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                float3 facet_2 = normalize(into_3 - -2.8569700717926025f * deviation_0 * _S1907);
                float facetDotL_0 = dot(facet_2, toLight_22);
                if(facetDotL_0 <= 0.0f)
                {
                    shares_1 = 0.0f;
                    sum_12 = _S1909;
                    break;
                }
                float share_22 = 0.011257399804890156f * facetDotL_0 / dot(facet_2, into_3);
                float3 back_5 = 0.746268630027771f * toLight_22 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_0 * facetDotL_0)) - 0.746268630027771f * facetDotL_0) * facet_2;
                float backUp_0 = dot(back_5, into_3);
                if(backUp_0 <= 0.0f)
                {
                    shares_1 = share_22;
                    sum_12 = _S1909;
                    break;
                }
                float cosine_21 = - dot(back_5, _S1908);
                float particles_1 = OceanParticlePhaseAt_0(cosine_21) / OceanParticlePhase_0(-1.0f);
                float3 _S1910 = share_22 * (2.0f * (particles_1 + pure_3 * (OceanPurePhase_0(cosine_21) / OceanPurePhase_0(-1.0f) - particles_1) + many_3 * (1.0f - cosine_21 * cosine_21))) / (backUp_0 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_0));
                shares_1 = share_22;
                sum_12 = _S1910;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_3 = normalize(into_3 - -1.3556262254714966f * deviation_0 * _S1907);
                float facetDotL_1 = dot(facet_3, toLight_22);
                if(facetDotL_1 <= 0.0f)
                {
                    break;
                }
                float share_23 = 0.22207589447498322f * facetDotL_1 / dot(facet_3, into_3);
                float shares_2 = shares_1 + share_23;
                float3 back_6 = 0.746268630027771f * toLight_22 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_1 * facetDotL_1)) - 0.746268630027771f * facetDotL_1) * facet_3;
                float backUp_1 = dot(back_6, into_3);
                if(backUp_1 <= 0.0f)
                {
                    shares_1 = shares_2;
                    break;
                }
                float cosine_22 = - dot(back_6, _S1908);
                float particles_2 = OceanParticlePhaseAt_0(cosine_22) / OceanParticlePhase_0(-1.0f);
                float3 sum_13 = sum_12 + share_23 * (2.0f * (particles_2 + pure_3 * (OceanPurePhase_0(cosine_22) / OceanPurePhase_0(-1.0f) - particles_2) + many_3 * (1.0f - cosine_22 * cosine_22))) / (backUp_1 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_1));
                shares_1 = shares_2;
                sum_12 = sum_13;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_4 = normalize(into_3 - 0.0f * deviation_0 * _S1907);
                float facetDotL_2 = dot(facet_4, toLight_22);
                if(facetDotL_2 <= 0.0f)
                {
                    break;
                }
                float share_24 = 0.53333330154418945f * facetDotL_2 / dot(facet_4, into_3);
                float shares_3 = shares_1 + share_24;
                float3 back_7 = 0.746268630027771f * toLight_22 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_2 * facetDotL_2)) - 0.746268630027771f * facetDotL_2) * facet_4;
                float backUp_2 = dot(back_7, into_3);
                if(backUp_2 <= 0.0f)
                {
                    shares_1 = shares_3;
                    break;
                }
                float cosine_23 = - dot(back_7, _S1908);
                float particles_3 = OceanParticlePhaseAt_0(cosine_23) / OceanParticlePhase_0(-1.0f);
                float3 sum_14 = sum_12 + share_24 * (2.0f * (particles_3 + pure_3 * (OceanPurePhase_0(cosine_23) / OceanPurePhase_0(-1.0f) - particles_3) + many_3 * (1.0f - cosine_23 * cosine_23))) / (backUp_2 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_2));
                shares_1 = shares_3;
                sum_12 = sum_14;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_5 = normalize(into_3 - 1.3556262254714966f * deviation_0 * _S1907);
                float facetDotL_3 = dot(facet_5, toLight_22);
                if(facetDotL_3 <= 0.0f)
                {
                    break;
                }
                float share_25 = 0.22207589447498322f * facetDotL_3 / dot(facet_5, into_3);
                float shares_4 = shares_1 + share_25;
                float3 back_8 = 0.746268630027771f * toLight_22 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_3 * facetDotL_3)) - 0.746268630027771f * facetDotL_3) * facet_5;
                float backUp_3 = dot(back_8, into_3);
                if(backUp_3 <= 0.0f)
                {
                    shares_1 = shares_4;
                    break;
                }
                float cosine_24 = - dot(back_8, _S1908);
                float particles_4 = OceanParticlePhaseAt_0(cosine_24) / OceanParticlePhase_0(-1.0f);
                float3 sum_15 = sum_12 + share_25 * (2.0f * (particles_4 + pure_3 * (OceanPurePhase_0(cosine_24) / OceanPurePhase_0(-1.0f) - particles_4) + many_3 * (1.0f - cosine_24 * cosine_24))) / (backUp_3 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_3));
                shares_1 = shares_4;
                sum_12 = sum_15;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_6 = normalize(into_3 - 2.8569700717926025f * deviation_0 * _S1907);
                float facetDotL_4 = dot(facet_6, toLight_22);
                if(facetDotL_4 <= 0.0f)
                {
                    break;
                }
                float share_26 = 0.011257399804890156f * facetDotL_4 / dot(facet_6, into_3);
                float shares_5 = shares_1 + share_26;
                float3 back_9 = 0.746268630027771f * toLight_22 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_4 * facetDotL_4)) - 0.746268630027771f * facetDotL_4) * facet_6;
                float backUp_4 = dot(back_9, into_3);
                if(backUp_4 <= 0.0f)
                {
                    shares_1 = shares_5;
                    break;
                }
                float cosine_25 = - dot(back_9, _S1908);
                float particles_5 = OceanParticlePhaseAt_0(cosine_25) / OceanParticlePhase_0(-1.0f);
                float3 sum_16 = sum_12 + share_26 * (2.0f * (particles_5 + pure_3 * (OceanPurePhase_0(cosine_25) / OceanPurePhase_0(-1.0f) - particles_5) + many_3 * (1.0f - cosine_25 * cosine_25))) / (backUp_4 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_4));
                shares_1 = shares_5;
                sum_12 = sum_16;
                break;
            }
            break;
        }
        break;
    }
    return sum_12 * (intoDotL_0 / (shares_1 * 0.97888815402984619f));
}

struct OceanSmooth_0
{
    float3 normal_85;
    float3 covariance_16;
};

OceanSmooth_0 OceanSmoothAt_0(uint _S1911, int _S1912, float2 _S1913, float _S1914)
{
    float4 _S1915;
    float4 slopes_16;
    float dxz_15;
    float3 _S1916;
    float3 _S1917;
    float3 _S1918;
    float3 _S1919;
    float4 _S1920 = (float4)0.0f;
    OceanWaves_0 _S1921 = gSetModelInstances_gOceanData_0[_S1911][_S1912].waves_0;
    float2 wind_3 = gSetModelInstances_gOceanData_0[_S1911][_S1912].waves_0.wind_0.xy;
    OceanSmooth_0 smooth_1;
    float4 _S1922 = gSetModelInstances_gOceanData_0[_S1911][_S1912].surface_0;
    float _S1923 = gSetModelInstances_gOceanData_0[_S1911][_S1912].surface_0.z;
    float _S1924 = gSetModelInstances_gOceanData_0[_S1911][_S1912].surface_0.w;
    float _S1925 = wind_3.x;
    float _S1926 = wind_3.y;
    smooth_1.covariance_16 = 0.5f * _S1923 * (1.0f - _S1924) * float3(1.0f, 1.0f, 0.0f) + _S1923 * _S1924 * float3(_S1925 * _S1925, _S1926 * _S1926, _S1925 * _S1926);
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S1915 = _S1921.cascadeSizes_0;
                if(_S1914 >= (_S1921.cascadeSizes_0[0U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    slopes_16 = _S1920;
                    dxz_15 = 0.0f;
                    break;
                }
                float texelsWide_0 = _S1914 * 256.0f / _S1921.cascadeSizes_0[0U];
                float _S1927 = max(log2(texelsWide_0), 0.0f);
                float _S1928 = saturate(texelsWide_0 - 1.0f);
                OceanTiles_0 _S1929 = OceanTilesAt_0(_S1913, 0U, _S1921.cascadeSizes_0[0U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1916 = _S1929.weights_0;
                            if((_S1929.weights_0[0U]) <= 0.0f)
                            {
                                slopes_16 = _S1920;
                                dxz_15 = 0.0f;
                                break;
                            }
                            float2 uv_11 = _S1913 / _S1921.cascadeSizes_0[0U] + _S1929.offsets_0[0U];
                            float4 copySlopes_0 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S1927);
                            float4 moments_3 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S1927);
                            float4 _S1930 = _S1929.weights_0[0U] * copySlopes_0;
                            float _S1931 = _S1929.weights_0[0U] * moments_3.w;
                            float _S1932 = copySlopes_0.x;
                            float _S1933 = copySlopes_0.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1929.weights_0[0U] * _S1929.weights_0[0U] * _S1928 * float3(max(moments_3.x - _S1932 * _S1932, 0.0f), max(moments_3.y - _S1933 * _S1933, 0.0f), moments_3.z - _S1932 * _S1933);
                            slopes_16 = _S1930;
                            dxz_15 = _S1931;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1934 = _S1916;
                            if((_S1916[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_12 = _S1913 / _S1921.cascadeSizes_0[0U] + _S1929.offsets_0[1U];
                            float4 copySlopes_1 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S1927);
                            float4 moments_4 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S1927);
                            float4 slopes_17 = slopes_16 + _S1934[1U] * copySlopes_1;
                            float dxz_16 = dxz_15 + _S1934[1U] * moments_4.w;
                            float _S1935 = copySlopes_1.x;
                            float _S1936 = copySlopes_1.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1934[1U] * _S1934[1U] * _S1928 * float3(max(moments_4.x - _S1935 * _S1935, 0.0f), max(moments_4.y - _S1936 * _S1936, 0.0f), moments_4.z - _S1935 * _S1936);
                            slopes_16 = slopes_17;
                            dxz_15 = dxz_16;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1937 = _S1916;
                            if((_S1916[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_13 = _S1913 / _S1921.cascadeSizes_0[0U] + _S1929.offsets_0[2U];
                            float4 copySlopes_2 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S1927);
                            float4 moments_5 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S1927);
                            float4 slopes_18 = slopes_16 + _S1937[2U] * copySlopes_2;
                            float dxz_17 = dxz_15 + _S1937[2U] * moments_5.w;
                            float _S1938 = copySlopes_2.x;
                            float _S1939 = copySlopes_2.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1937[2U] * _S1937[2U] * _S1928 * float3(max(moments_5.x - _S1938 * _S1938, 0.0f), max(moments_5.y - _S1939 * _S1939, 0.0f), moments_5.z - _S1938 * _S1939);
                            slopes_16 = slopes_18;
                            dxz_15 = dxz_17;
                            break;
                        }
                        break;
                    }
                    break;
                }
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S1940 = _S1915;
                if(_S1914 >= (_S1915[1U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_1 = _S1914 * 256.0f / _S1940[1U];
                float _S1941 = max(log2(texelsWide_1), 0.0f);
                float _S1942 = saturate(texelsWide_1 - 1.0f);
                OceanTiles_0 _S1943 = OceanTilesAt_0(_S1913, 1U, _S1940[1U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1917 = _S1943.weights_0;
                            if((_S1943.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_14 = _S1913 / _S1940[1U] + _S1943.offsets_0[0U];
                            float4 copySlopes_3 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S1941);
                            float4 moments_6 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S1941);
                            float4 slopes_19 = slopes_16 + _S1943.weights_0[0U] * copySlopes_3;
                            float dxz_18 = dxz_15 + _S1943.weights_0[0U] * moments_6.w;
                            float _S1944 = copySlopes_3.x;
                            float _S1945 = copySlopes_3.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1943.weights_0[0U] * _S1943.weights_0[0U] * _S1942 * float3(max(moments_6.x - _S1944 * _S1944, 0.0f), max(moments_6.y - _S1945 * _S1945, 0.0f), moments_6.z - _S1944 * _S1945);
                            slopes_16 = slopes_19;
                            dxz_15 = dxz_18;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1946 = _S1917;
                            if((_S1917[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_15 = _S1913 / _S1940[1U] + _S1943.offsets_0[1U];
                            float4 copySlopes_4 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S1941);
                            float4 moments_7 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S1941);
                            float4 slopes_20 = slopes_16 + _S1946[1U] * copySlopes_4;
                            float dxz_19 = dxz_15 + _S1946[1U] * moments_7.w;
                            float _S1947 = copySlopes_4.x;
                            float _S1948 = copySlopes_4.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1946[1U] * _S1946[1U] * _S1942 * float3(max(moments_7.x - _S1947 * _S1947, 0.0f), max(moments_7.y - _S1948 * _S1948, 0.0f), moments_7.z - _S1947 * _S1948);
                            slopes_16 = slopes_20;
                            dxz_15 = dxz_19;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1949 = _S1917;
                            if((_S1917[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_16 = _S1913 / _S1940[1U] + _S1943.offsets_0[2U];
                            float4 copySlopes_5 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S1941);
                            float4 moments_8 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S1941);
                            float4 slopes_21 = slopes_16 + _S1949[2U] * copySlopes_5;
                            float dxz_20 = dxz_15 + _S1949[2U] * moments_8.w;
                            float _S1950 = copySlopes_5.x;
                            float _S1951 = copySlopes_5.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1949[2U] * _S1949[2U] * _S1942 * float3(max(moments_8.x - _S1950 * _S1950, 0.0f), max(moments_8.y - _S1951 * _S1951, 0.0f), moments_8.z - _S1950 * _S1951);
                            slopes_16 = slopes_21;
                            dxz_15 = dxz_20;
                            break;
                        }
                        break;
                    }
                    break;
                }
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S1952 = _S1915;
                if(_S1914 >= (_S1915[2U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_2 = _S1914 * 256.0f / _S1952[2U];
                float _S1953 = max(log2(texelsWide_2), 0.0f);
                float _S1954 = saturate(texelsWide_2 - 1.0f);
                OceanTiles_0 _S1955 = OceanTilesAt_0(_S1913, 2U, _S1952[2U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1918 = _S1955.weights_0;
                            if((_S1955.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_17 = _S1913 / _S1952[2U] + _S1955.offsets_0[0U];
                            float4 copySlopes_6 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S1953);
                            float4 moments_9 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S1953);
                            float4 slopes_22 = slopes_16 + _S1955.weights_0[0U] * copySlopes_6;
                            float dxz_21 = dxz_15 + _S1955.weights_0[0U] * moments_9.w;
                            float _S1956 = copySlopes_6.x;
                            float _S1957 = copySlopes_6.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1955.weights_0[0U] * _S1955.weights_0[0U] * _S1954 * float3(max(moments_9.x - _S1956 * _S1956, 0.0f), max(moments_9.y - _S1957 * _S1957, 0.0f), moments_9.z - _S1956 * _S1957);
                            slopes_16 = slopes_22;
                            dxz_15 = dxz_21;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1958 = _S1918;
                            if((_S1918[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_18 = _S1913 / _S1952[2U] + _S1955.offsets_0[1U];
                            float4 copySlopes_7 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S1953);
                            float4 moments_10 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S1953);
                            float4 slopes_23 = slopes_16 + _S1958[1U] * copySlopes_7;
                            float dxz_22 = dxz_15 + _S1958[1U] * moments_10.w;
                            float _S1959 = copySlopes_7.x;
                            float _S1960 = copySlopes_7.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1958[1U] * _S1958[1U] * _S1954 * float3(max(moments_10.x - _S1959 * _S1959, 0.0f), max(moments_10.y - _S1960 * _S1960, 0.0f), moments_10.z - _S1959 * _S1960);
                            slopes_16 = slopes_23;
                            dxz_15 = dxz_22;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1961 = _S1918;
                            if((_S1918[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_19 = _S1913 / _S1952[2U] + _S1955.offsets_0[2U];
                            float4 copySlopes_8 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S1953);
                            float4 moments_11 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S1953);
                            float4 slopes_24 = slopes_16 + _S1961[2U] * copySlopes_8;
                            float dxz_23 = dxz_15 + _S1961[2U] * moments_11.w;
                            float _S1962 = copySlopes_8.x;
                            float _S1963 = copySlopes_8.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1961[2U] * _S1961[2U] * _S1954 * float3(max(moments_11.x - _S1962 * _S1962, 0.0f), max(moments_11.y - _S1963 * _S1963, 0.0f), moments_11.z - _S1962 * _S1963);
                            slopes_16 = slopes_24;
                            dxz_15 = dxz_23;
                            break;
                        }
                        break;
                    }
                    break;
                }
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S1964 = _S1915;
                if(_S1914 >= (_S1915[3U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_3 = _S1914 * 256.0f / _S1964[3U];
                float _S1965 = max(log2(texelsWide_3), 0.0f);
                float _S1966 = saturate(texelsWide_3 - 1.0f);
                OceanTiles_0 _S1967 = OceanTilesAt_0(_S1913, 3U, _S1964[3U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1919 = _S1967.weights_0;
                            if((_S1967.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_20 = _S1913 / _S1964[3U] + _S1967.offsets_0[0U];
                            float4 copySlopes_9 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S1965);
                            float4 moments_12 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S1965);
                            float4 slopes_25 = slopes_16 + _S1967.weights_0[0U] * copySlopes_9;
                            float dxz_24 = dxz_15 + _S1967.weights_0[0U] * moments_12.w;
                            float _S1968 = copySlopes_9.x;
                            float _S1969 = copySlopes_9.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1967.weights_0[0U] * _S1967.weights_0[0U] * _S1966 * float3(max(moments_12.x - _S1968 * _S1968, 0.0f), max(moments_12.y - _S1969 * _S1969, 0.0f), moments_12.z - _S1968 * _S1969);
                            slopes_16 = slopes_25;
                            dxz_15 = dxz_24;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1970 = _S1919;
                            if((_S1919[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_21 = _S1913 / _S1964[3U] + _S1967.offsets_0[1U];
                            float4 copySlopes_10 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S1965);
                            float4 moments_13 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S1965);
                            float4 slopes_26 = slopes_16 + _S1970[1U] * copySlopes_10;
                            float dxz_25 = dxz_15 + _S1970[1U] * moments_13.w;
                            float _S1971 = copySlopes_10.x;
                            float _S1972 = copySlopes_10.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1970[1U] * _S1970[1U] * _S1966 * float3(max(moments_13.x - _S1971 * _S1971, 0.0f), max(moments_13.y - _S1972 * _S1972, 0.0f), moments_13.z - _S1971 * _S1972);
                            slopes_16 = slopes_26;
                            dxz_15 = dxz_25;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1973 = _S1919;
                            if((_S1919[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_22 = _S1913 / _S1964[3U] + _S1967.offsets_0[2U];
                            float4 copySlopes_11 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S1965);
                            float4 moments_14 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S1965);
                            float4 slopes_27 = slopes_16 + _S1973[2U] * copySlopes_11;
                            float dxz_26 = dxz_15 + _S1973[2U] * moments_14.w;
                            float _S1974 = copySlopes_11.x;
                            float _S1975 = copySlopes_11.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1973[2U] * _S1973[2U] * _S1966 * float3(max(moments_14.x - _S1974 * _S1974, 0.0f), max(moments_14.y - _S1975 * _S1975, 0.0f), moments_14.z - _S1974 * _S1975);
                            slopes_16 = slopes_27;
                            dxz_15 = dxz_26;
                            break;
                        }
                        break;
                    }
                    break;
                }
                break;
            }
            break;
        }
        break;
    }
    smooth_1.normal_85 = OceanSurfaceNormal_0(slopes_16, dxz_15, _S1913, _S1922.y);
    return smooth_1;
}

float3 OceanWaterLight_1(Surface_0 surface_21, float3 view_62, float3 toLight_23, bool distant_0)
{
    float upDotL_1 = dot(surface_21.seaUp_0, toLight_23);
    uint _S1976 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1977 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float3 seenNormal_0 = OceanSeenNormal_0(surface_21, view_62);
    bool _S1978;
    if(distant_0)
    {
        _S1978 = upDotL_1 > 0.0f;
    }
    else
    {
        _S1978 = false;
    }
    float3 into_4;
    float deviation_1;
    if(_S1978)
    {
        float seenUp_5;
        float3 seen_22 = OceanSeen_0(seenNormal_0, surface_21.seaUp_0, view_62, seenUp_5);
        float underL_1 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_1 * upDotL_1));
        float _S1979 = _S1977[int(0)].water_0.w;
        float3 along_8 = _S1979 / (underL_1 + seenUp_5) * (seenUp_5 * (0.746268630027771f * toLight_23 + (underL_1 - 0.746268630027771f * upDotL_1) * surface_21.seaUp_0) - underL_1 * seen_22);
        float3 along_9 = along_8 - dot(along_8, surface_21.seaUp_0) * surface_21.seaUp_0;
        OceanSmooth_0 _S1980 = OceanSmoothAt_0(_S1976, int(0), surface_21.seaPlace_0 + along_9.xz, max(max(2.0f * length(along_9), 0.5f * _S1979), surface_21.seaWide_0));
        float2 _S1981 = (toLight_23 - dot(_S1980.normal_85, toLight_23) * _S1980.normal_85).xz;
        float2 azimuth_0 = _S1981 / max(length(_S1981), 9.99999997475242708e-07f);
        float _S1982 = azimuth_0.x;
        float _S1983 = azimuth_0.y;
        float _S1984 = sqrt(max(_S1980.covariance_16.x * _S1982 * _S1982 + _S1980.covariance_16.y * _S1983 * _S1983 + 2.0f * _S1980.covariance_16.z * _S1982 * _S1983, 0.0f));
        into_4 = _S1980.normal_85;
        deviation_1 = _S1984;
    }
    else
    {
        into_4 = surface_21.seaUp_0;
        deviation_1 = 0.0f;
    }
    return surface_21.sea_3 * surface_21.diffuseColor_0 / 3.1415927410125732f * OceanWaterLit_0(_S1977[int(0)].waterPure_0.xyz, _S1977[int(0)].waterMany_0.xyz, seenNormal_0, into_4, view_62, toLight_23, deviation_1);
}

float3 OceanFoamLight_0(Surface_0 surface_22, float3 toLight_24, float nDotL_7)
{
    return surface_22.seaFoam_0 * (1.0f - surface_22.sea_3) * surface_22.diffuseColor_0 / 3.1415927410125732f * (saturate(dot(surface_22.seaUp_0, toLight_24)) - saturate(nDotL_7));
}

static float3 gShadingBeam_0 = (float3)0.0f;

static float3 gShadingFocused_0 = (float3)0.0f;

float3 EnvironmentSheenRadiance_0(int _S1985, float3 _S1986, float _S1987)
{
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S1985].samplerId_1], EnvironmentCoordinates_0(EnvironmentDirection_0(_S1986)), _S1987 * (gSetModelInstances_gEnvironment_0[_S1985].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}

float3 Shade_0(Surface_0 surface_23, float3 view_63, float3 position_99, float4 tracedBase_0, float4 tracedCoat_0)
{
    Surface_0 _S1988 = surface_23;
    float3 normal_86 = _S1988.normal_28;
    float roughness_32 = _S1988.roughness_11;
    float _S1989 = max(dot(_S1988.normal_28, view_63), 9.9999997473787516e-05f);
    float3 environmentSpecular_0 = EnvironmentSpecular_0(surface_23, view_63);
    SurfaceUnderSpecular_0(_S1988, environmentSpecular_0);
    float3 reflectionNormal_1 = ReflectionNormal_0(_S1988, view_63);
    float3 _S1990 = - view_63;
    float3 reflected_3 = DominantDirection_0(reflectionNormal_1, reflect(_S1990, reflectionNormal_1), roughness_32);
    float3 _S1991 = 2.0f * _S1989 * normal_86 - view_63;
    float3 _S1992 = EnvironmentRadiance_1(int(0), reflected_3, roughness_32);
    float3 environmentRadiance_0;
    if((_S1988.retroreflection_1) > 0.0f)
    {
        environmentRadiance_0 = lerp(_S1992, EnvironmentRadiance_1(int(0), DominantDirection_0(reflectionNormal_1, view_63, roughness_32), roughness_32), (float3)_S1988.retroreflection_1);
    }
    else
    {
        environmentRadiance_0 = _S1992;
    }
    float3 fogLight_5;
    float3 fogTransmittance_4;
    FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), reflected_3, position_99, roughness_32, fogLight_5, fogTransmittance_4);
    float3 _S1993 = environmentRadiance_0 * fogTransmittance_4 + fogLight_5;
    float3 water_4;
    bool _S1994 = EnvironmentUnderWater_0(int(0), position_99, reflected_3, water_4);
    if(_S1994)
    {
        environmentRadiance_0 = water_4;
    }
    else
    {
        environmentRadiance_0 = _S1993;
    }
    uint debugView_4 = DebugView_0();
    if((DebugViewGi_0(debugView_4)) != 0U)
    {
        float3 debug_4 = GiIrradiance_0(position_99, normal_86, GiDebug_0(), view_63);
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
    if(debugView_4 == 38U)
    {
        float _S1995 = near_3.w;
        if(_S1995 > 0.0f)
        {
            environmentRadiance_0 = near_3.xyz / _S1995;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    float _S1996 = near_3.w;
    bool _S1997 = _S1996 >= 0.0f;
    bool gather_2;
    if(_S1997)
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
        gatherShare_0 = smoothstep(0.019999999552965164f, 0.10000000149011612f, _S1996);
    }
    else
    {
        gatherShare_0 = 0.0f;
    }
    bool gathered_1 = gatherShare_0 >= 1.0f;
    bool giMoving_0 = false;
    float4 _S1998 = (float4)0.0f;
    GiSample_0 gi_44;
    gi_44.r_6 = _S1998;
    gi_44.g_1 = _S1998;
    gi_44.b_2 = _S1998;
    gi_44.z_0 = _S1998;
    gi_44.last_4 = _S1998;
    gi_44.valid_1 = false;
    gi_44.inside_0 = false;
    gi_44.held_0 = 0.0f;
    gi_44.inside_0 = true;
    gi_44.held_0 = 1.0f;
    bool highlights_2;
    if(!gathered_1)
    {
        GiSeen_0 _S1999 = GiSeenFragment_0();
        if(_S1996 < 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = gather_2;
        }
        GiSample_0 _S2000 = GiSampleSurface_0(position_99, normal_86, view_63, _S1999, highlights_2, giMoving_0, true);
        gi_44 = _S2000;
    }
    float giTrust_1;
    if(gather_2)
    {
        if(gi_44.valid_1)
        {
            giTrust_1 = 1.0f - gatherShare_0;
        }
        else
        {
            giTrust_1 = 0.0f;
        }
    }
    else
    {
        if(_S1997)
        {
            giTrust_1 = GiLookupTrust_1(gi_44, giMoving_0);
        }
        else
        {
            giTrust_1 = 1.0f;
        }
    }
    float3 indirect_5;
    float tracedShare_1;
    if(gi_44.valid_1)
    {
        indirect_5 = GiEvaluate_0(gi_44, normal_86);
    }
    else
    {
        if(gi_44.inside_0)
        {
            tracedShare_1 = 0.0f;
        }
        else
        {
            tracedShare_1 = -1.0f;
        }
        indirect_5 = (float3)tracedShare_1;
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
        indirect_5 = lerp(EnvironmentIrradiance_0(int(0), normal_86, position_99.y), indirect_5, (float3)gi_44.held_0);
    }
    float3 diffuseEnvironment_0;
    if(gather_2)
    {
        uint show_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
        float3 light_44 = near_3.xyz / max(_S1996, 0.0010000000474974513f);
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 0U)
        {
            float3 _S2001 = EnvironmentIrradiance_0(int(0), normal_86, position_99.y);
            if(gathered_1)
            {
                tracedShare_1 = GiHeld_0(position_99);
            }
            else
            {
                tracedShare_1 = gi_44.held_0;
            }
            diffuseEnvironment_0 = lerp(_S2001, light_44, (float3)tracedShare_1);
        }
        else
        {
            diffuseEnvironment_0 = light_44;
        }
        if(show_1 == 2U)
        {
            indirect_5 = (float3)pow(saturate(_S1996), 2.2000000476837158f);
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
                indirect_5 = diffuseEnvironment_0;
            }
            else
            {
                indirect_5 = lerp(indirect_5, diffuseEnvironment_0, (float3)gatherShare_0);
            }
        }
    }
    else
    {
        indirect_5 = GiNearIrradiance_0(near_3, indirect_5, giTrust_1);
    }
    float3 emitted_4 = EmitterIrradiance_0();
    if(debugView_4 == 34U)
    {
        gather_2 = true;
    }
    else
    {
        gather_2 = debugView_4 == 35U;
    }
    if(gather_2)
    {
        gather_2 = true;
    }
    else
    {
        gather_2 = debugView_4 == 36U;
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
    if(debugView_4 == 14U)
    {
        if((indirect_5.x) >= 0.0f)
        {
            environmentRadiance_0 = indirect_5;
        }
        else
        {
            environmentRadiance_0 = EnvironmentIrradiance_0(int(0), normal_86, position_99.y);
        }
        return environmentRadiance_0;
    }
    bool _S2002 = (indirect_5.x) >= 0.0f;
    if(_S2002)
    {
        float3 _S2003 = EnvironmentIrradiance_0(int(0), normal_86, position_99.y);
        environmentRadiance_0 = ReflectionPredictedFrom_0(environmentRadiance_0, ReflectionPredictedIndirect_0(gi_44, indirect_5, saturate(Luminance_0(indirect_5) / max(Luminance_0(_S2003), 9.9999997473787516e-05f)), giTrust_1, ReflectionIndirectShare_0(roughness_32, EnvironmentSeenWhole_0(indirect_5, _S2003)), reflected_3));
    }
    bool _S2004 = TracedReflectionsOn_0();
    bool coatShown_0;
    float untraced_0;
    float unshadowed_1;
    float coatGlossyShare_0;
    if(_S2004)
    {
        float strength_5 = Luminance_0(environmentSpecular_0) * _S1988.occlusion_1;
        if(TracedGlossyHere_0())
        {
            bool _S2005 = debugView_4 == 0U;
            if(_S2005)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = debugView_4 == 13U;
            }
            if(gather_2)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = debugView_4 == 15U;
            }
            if(gather_2)
            {
                highlights_2 = true;
            }
            else
            {
                highlights_2 = debugView_4 == 37U;
            }
            if(highlights_2)
            {
                tracedShare_1 = TracedGlossyShare_0(roughness_32, strength_5);
            }
            else
            {
                tracedShare_1 = 0.0f;
            }
            float coatStrength_1 = 0.0f;
            if((_S1988.clearcoat_1) > 0.0f)
            {
                float3 _S2006 = ClearcoatReflected_0(_S1988, view_63, coatStrength_1);
            }
            if(_S2005)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = debugView_4 == 13U;
            }
            if(gather_2)
            {
                coatShown_0 = true;
            }
            else
            {
                coatShown_0 = debugView_4 == 37U;
            }
            if(coatShown_0)
            {
                gather_2 = (_S1988.clearcoat_1) > 0.0f;
            }
            else
            {
                gather_2 = false;
            }
            if(gather_2)
            {
                untraced_0 = TracedGlossyShare_0(_S1988.clearcoatRoughness_0, coatStrength_1);
            }
            else
            {
                untraced_0 = 0.0f;
            }
            if((_S1988.clearcoatRoughness_0) > 0.15000000596046448f)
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
                coat_1 = (untraced_0 * coatStrength_1) > (tracedShare_1 * strength_5);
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
                unshadowed_1 = tracedShare_1;
            }
            if(unshadowed_1 > 0.0f)
            {
                if(coat_1)
                {
                    tracedShare_1 = 0.0f;
                    coatGlossyShare_0 = untraced_0;
                }
                else
                {
                    float3 environmentRadiance_1 = environmentRadiance_0 * (1.0f - tracedShare_1);
                    coatGlossyShare_0 = 0.0f;
                    environmentRadiance_0 = environmentRadiance_1;
                }
            }
            else
            {
                coatGlossyShare_0 = 0.0f;
            }
        }
        else
        {
            float tracedShare_2 = TracedShare_1(roughness_32, strength_5);
            if((tracedBase_0.w) > 0.0f)
            {
                float3 _S2007 = lerp(environmentRadiance_0, tracedBase_0.xyz, (float3)tracedShare_2);
                tracedShare_1 = tracedShare_2;
                environmentRadiance_0 = _S2007;
            }
            else
            {
                tracedShare_1 = 0.0f;
            }
            coatGlossyShare_0 = 0.0f;
        }
    }
    else
    {
        tracedShare_1 = 0.0f;
        coatGlossyShare_0 = 0.0f;
    }
    if(debugView_4 == 37U)
    {
        if(tracedShare_1 > 0.0f)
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
    if(debugView_4 == 15U)
    {
        return _S1988.occlusion_1 * environmentSpecular_0 * environmentRadiance_0;
    }
    float3 _S2008 = _S1988.diffuseColor_0;
    if(_S2002)
    {
    }
    else
    {
        indirect_5 = EnvironmentIrradiance_0(int(0), normal_86, position_99.y);
    }
    float3 diffuseEnvironment_1 = _S2008 * indirect_5;
    if((_S1988.sea_3) > 0.0f)
    {
        diffuseEnvironment_0 = diffuseEnvironment_1 * (1.0f - _S1988.sea_3 + _S1988.sea_3 * OceanWaterSky_0(gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterPure_0.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterMany_0.xyz, OceanSeenNormal_0(_S1988, view_63), _S1988.seaUp_0, view_63));
    }
    else
    {
        diffuseEnvironment_0 = diffuseEnvironment_1;
    }
    if((_S1988.diffuseTransmission_1) > 0.0f)
    {
        float3 _S2009 = - normal_86;
        float3 behind_5 = GiIrradiance_0(position_99, _S2009, 0U, (float3)0.0f);
        float3 _S2010 = _S1988.diffuseTransmissionColor_0;
        if((behind_5.x) >= 0.0f)
        {
            indirect_5 = behind_5;
        }
        else
        {
            indirect_5 = EnvironmentIrradiance_0(int(0), _S2009, position_99.y);
        }
        diffuseEnvironment_0 = lerp(diffuseEnvironment_0, _S2010 * indirect_5, (float3)_S1988.diffuseTransmission_1);
    }
    float3 result_26 = _S1988.occlusion_1 * (diffuseEnvironment_0 + environmentSpecular_0 * environmentRadiance_0) + _S1988.transmitted_0 * (1.0f - environmentSpecular_0);
    float _S2011 = max(_S1988.sheenColor_0.x, max(_S1988.sheenColor_0.y, _S1988.sheenColor_0.z));
    float sheenAlbedoView_0 = SheenAlbedo_0(_S1989, _S1988.sheenRoughness_0);
    bool _S2012 = _S2011 > 0.0f;
    float3 result_27;
    if(_S2012)
    {
        result_27 = result_26 * (1.0f - _S2011 * sheenAlbedoView_0) + _S1988.occlusion_1 * _S1988.sheenColor_0 * sheenAlbedoView_0 * EnvironmentSheenRadiance_0(int(0), reflect(_S1990, normal_86), _S1988.sheenRoughness_0);
    }
    else
    {
        result_27 = result_26;
    }
    float coatFresnel_0 = ClearcoatFresnel_0(_S1988, view_63);
    float _S2013 = max(dot(_S1988.clearcoatNormal_0, view_63), 9.9999997473787516e-05f);
    float _S2014 = max(_S1988.clearcoatRoughness_0 * _S1988.clearcoatRoughness_0, 0.0010000000474974513f);
    if((_S1988.clearcoat_1) > 0.0f)
    {
        gatherShare_0 = SpecularEnergyCompensation_0((float3)0.039999999105930328f, EnvironmentBrdfTerms_0(_S1988.clearcoatRoughness_0, _S2013)).x;
    }
    else
    {
        gatherShare_0 = 1.0f;
    }
    float3 attenuation_8;
    if((_S1988.clearcoat_1) > 0.0f)
    {
        float coatStrength_2;
        float3 coatReflected_0 = ClearcoatReflected_0(_S1988, view_63, coatStrength_2);
        float3 _S2015 = EnvironmentRadiance_1(int(0), coatReflected_0, _S1988.clearcoatRoughness_0);
        if(_S2004)
        {
            untraced_0 = TracedShare_1(_S1988.clearcoatRoughness_0, coatStrength_2);
        }
        else
        {
            untraced_0 = 0.0f;
        }
        if(TracedGlossyHere_0())
        {
            if(coatGlossyShare_0 > 0.0f)
            {
                attenuation_8 = _S2015 * (1.0f - coatGlossyShare_0);
            }
            else
            {
                attenuation_8 = _S2015;
            }
        }
        else
        {
            if((tracedCoat_0.w) > 0.0f)
            {
                attenuation_8 = lerp(_S2015, tracedCoat_0.xyz, (float3)untraced_0);
            }
            else
            {
                attenuation_8 = _S2015;
            }
        }
        result_27 = result_27 * (1.0f - coatFresnel_0) + _S1988.occlusion_1 * _S1988.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, _S1988.clearcoatRoughness_0, _S2013) * attenuation_8;
    }
    if(debugView_4 == 13U)
    {
        return result_27;
    }
    if(debugView_4 == 12U)
    {
        result_27 = (float3)0.0f;
    }
    if(TracedGlossyHere_0())
    {
        untraced_0 = 1.0f - tracedShare_1;
    }
    else
    {
        untraced_0 = 1.0f - TracedGlossyShare_0(roughness_32, 1.0f);
    }
    bool _S2016 = (emitted_4.x) >= 0.0f;
    if(_S2016)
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
        float3 _S2017 = EmitterSpecular_0(_S1988, view_63, position_99);
        environmentRadiance_0 = _S2017;
    }
    else
    {
        environmentRadiance_0 = (float3)0.0f;
    }
    float3 specular_7 = EmitterSpecularOverFrames_0(environmentRadiance_0, highlights_2);
    if(_S2016)
    {
        result_27 = result_27 + _S1988.diffuseColor_0 * emitted_4;
    }
    if(highlights_2)
    {
        result_27 = result_27 + untraced_0 * specular_7;
    }
    uint clusterFirst_2;
    uint clusterCount_2;
    bool _S2018 = ClusterLights_0(position_99, clusterFirst_2, clusterCount_2);
    if(debugView_4 == 10U)
    {
        if(clusterCount_2 == 0U)
        {
            environmentRadiance_0 = (float3)0.0f;
        }
        else
        {
            environmentRadiance_0 = DebugHeat_0(log2(1.0f + float(clusterCount_2)) / 8.0f);
        }
        return environmentRadiance_0;
    }
    uint clusterIt_2;
    uint lightIt_4;
    if(debugView_4 == 9U)
    {
        clusterIt_2 = 0U;
        unshadowed_1 = 0.0f;
        float reaching_0 = 0.0f;
        for(;;)
        {
            if(clusterIt_2 < clusterCount_2)
            {
            }
            else
            {
                break;
            }
            if(_S2018)
            {
                lightIt_4 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
            }
            else
            {
                lightIt_4 = clusterIt_2;
            }
            LightData_0 light_45 = gSetModelInstances_gLights_0.Load(lightIt_4);
            float3 toLight_25;
            float _S2019 = LightFalloff_0(light_45, position_99, toLight_25);
            float weight_20 = _S2019 * saturate(dot(normal_86, toLight_25)) * Luminance_0(light_45.intensity_0.xyz);
            if(weight_20 <= 0.0f)
            {
                clusterIt_2 = clusterIt_2 + 1U;
                continue;
            }
            float unshadowed_2 = unshadowed_1 + weight_20;
            float3 _S2020 = ShadowFactor_0(lightIt_4, light_45, position_99, _S1988.geometryNormal_7, toLight_25);
            float reaching_1 = reaching_0 + weight_20 * Luminance_0(_S2020);
            unshadowed_1 = unshadowed_2;
            reaching_0 = reaching_1;
            clusterIt_2 = clusterIt_2 + 1U;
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
    gShadingAway_0 = _S1988.geometryNormal_7.xz;
    clusterIt_2 = 0U;
    for(;;)
    {
        if(clusterIt_2 < clusterCount_2)
        {
        }
        else
        {
            break;
        }
        if(_S2018)
        {
            lightIt_4 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
        }
        else
        {
            lightIt_4 = clusterIt_2;
        }
        if(LightOutOfRange_0(lightIt_4, position_99))
        {
            clusterIt_2 = clusterIt_2 + 1U;
            continue;
        }
        LightData_0 light_46 = gSetModelInstances_gLights_0.Load(lightIt_4);
        float3 toLight_26;
        float3 _S2021 = (float3)0.0f;
        float3 unfocused_5 = _S2021;
        float swing_5 = 0.0f;
        if((_S1988.sea_3) > 0.0f)
        {
            gather_2 = true;
        }
        else
        {
            gather_2 = (_S1988.seaFoam_0) > 0.0f;
        }
        if(gather_2)
        {
            float3 _S2022 = LightAttenuation_0(lightIt_4, light_46, position_99, _S1988.geometryNormal_7, toLight_26);
            environmentRadiance_0 = _S2022;
        }
        else
        {
            float3 _S2023 = LightAttenuationWater_0(lightIt_4, light_46, position_99, _S1988.geometryNormal_7, toLight_26, unfocused_5, swing_5);
            environmentRadiance_0 = _S2023;
        }
        float3 toMirror_1 = _S2021;
        float3 mirroredUnfocused_0 = _S2021;
        float mirroredSwing_0 = 0.0f;
        if((_S1988.sea_3) > 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = (_S1988.seaFoam_0) > 0.0f;
        }
        if(highlights_2)
        {
            indirect_5 = _S2021;
        }
        else
        {
            float3 _S2024 = LightMirror_0(lightIt_4, light_46, position_99, _S1988.geometryNormal_7, toMirror_1, mirroredUnfocused_0, mirroredSwing_0);
            indirect_5 = _S2024;
        }
        uint _S2025;
        if(Skipped_0(12288U))
        {
            _S2025 = 1U;
        }
        else
        {
            _S2025 = 2U;
        }
        attenuation_8 = environmentRadiance_0;
        uint wayIt_0 = 0U;
        float3 result_28 = result_27;
        for(;;)
        {
            if(wayIt_0 < _S2025)
            {
            }
            else
            {
                break;
            }
            if(wayIt_0 == 1U)
            {
                toLight_26 = toMirror_1;
                unfocused_5 = mirroredUnfocused_0;
                swing_5 = mirroredSwing_0;
                attenuation_8 = indirect_5;
            }
            if(all(attenuation_8 <= 0.0f))
            {
                wayIt_0 = wayIt_0 + 1U;
                continue;
            }
            float3 halfway_2 = normalize(toLight_26 + view_63);
            float vDotH_0 = saturate(dot(view_63, halfway_2));
            float nDotL_8 = dot(normal_86, toLight_26);
            float3 lit_15;
            float3 lit_16;
            if(nDotL_8 > 0.0f)
            {
                float nDotH_5 = saturate(dot(normal_86, halfway_2));
                float3 lit_17 = BaseLobe_0(_S1988, view_63, toLight_26, nDotL_8);
                if((_S1988.retroreflection_1) > 0.0f)
                {
                    lit_15 = lerp(lit_17, BaseLobe_0(_S1988, _S1991, toLight_26, nDotL_8), (float3)_S1988.retroreflection_1);
                }
                else
                {
                    lit_15 = lit_17;
                }
                float3 lit_18 = lit_15 * nDotL_8;
                if(_S2012)
                {
                    lit_16 = lit_18 * min(1.0f - _S2011 * sheenAlbedoView_0, 1.0f - _S2011 * SheenAlbedo_0(nDotL_8, _S1988.sheenRoughness_0)) + _S1988.sheenColor_0 * DistributionCharlie_0(nDotH_5, _S1988.sheenRoughness_0) * VisibilitySheen_0(nDotL_8, _S1989, _S1988.sheenRoughness_0) * nDotL_8;
                }
                else
                {
                    lit_16 = lit_18;
                }
                lit_15 = lit_16;
            }
            else
            {
                lit_15 = _S2021;
            }
            if((_S1988.sea_3) > 0.0f)
            {
                lit_16 = lit_15 + OceanWaterLight_1(_S1988, view_63, toLight_26, (light_46.type_0) == 0U);
            }
            else
            {
                lit_16 = lit_15;
            }
            float3 lit_19;
            if((_S1988.seaFoam_0) > 0.0f)
            {
                lit_19 = lit_16 + OceanFoamLight_0(_S1988, toLight_26, nDotL_8);
            }
            else
            {
                lit_19 = lit_16;
            }
            if((_S1988.diffuseTransmission_1) > 0.0f)
            {
                coatShown_0 = nDotL_8 < 0.0f;
            }
            else
            {
                coatShown_0 = false;
            }
            float3 lit_20;
            if(coatShown_0)
            {
                lit_20 = lit_19 + _S1988.diffuseTransmission_1 * _S1988.diffuseTransmissionColor_0 / 3.1415927410125732f * - nDotL_8;
            }
            else
            {
                lit_20 = lit_19;
            }
            float coatNDotL_0 = dot(_S1988.clearcoatNormal_0, toLight_26);
            float3 lit_21;
            if((_S1988.clearcoat_1) > 0.0f)
            {
                float3 lit_22 = lit_20 * (1.0f - coatFresnel_0);
                if(coatNDotL_0 > 0.0f)
                {
                    lit_21 = lit_22 + _S1988.clearcoat_1 * gatherShare_0 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, vDotH_0) * DistributionGgx_0(saturate(dot(_S1988.clearcoatNormal_0, halfway_2)), _S2014) * VisibilitySmithGgxCorrelated_0(coatNDotL_0, _S2013, _S2014) * coatNDotL_0;
                }
                else
                {
                    lit_21 = lit_22;
                }
            }
            else
            {
                lit_21 = lit_20;
            }
            float3 _S2026 = lit_21 * light_46.intensity_0.xyz;
            float3 result_29 = result_28 + _S2026 * attenuation_8;
            float3 beam_0 = _S2026 * unfocused_5;
            gShadingBeam_0 = gShadingBeam_0 + beam_0;
            gShadingFocused_0 = gShadingFocused_0 + beam_0 * swing_5;
            result_28 = result_29;
            wayIt_0 = wayIt_0 + 1U;
        }
        result_27 = result_28;
        clusterIt_2 = clusterIt_2 + 1U;
    }
    return result_27;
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

bool MaterialOcean_0(uint _S2027)
{
    bool _S2028;
    if(!Skipped_0(4096U))
    {
        _S2028 = (gSetMaterial_gMaterialData_0[_S2027].ocean_0) == 1U;
    }
    else
    {
        _S2028 = false;
    }
    return _S2028;
}

bool MaterialSeabed_0(uint _S2029)
{
    bool _S2030;
    if(!Skipped_0(4096U))
    {
        _S2030 = (gSetMaterial_gMaterialData_0[_S2029].ocean_0) == 2U;
    }
    else
    {
        _S2030 = false;
    }
    return _S2030;
}

bool Layer_0(uint _S2031, uint _S2032)
{
    return ((gSetMaterial_gMaterialData_0[_S2031].flags_0) & _S2032) != 0U;
}

float3 MultiscatterColor_0(uint _S2033, float4 _S2034)
{
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S2033].multiscatterColor_0.xyz;
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S2033].flags_0) & 2147483648U) != 0U)
    {
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S2033].multiscatterColorView_0, _S2034).xyz;
    }
    else
    {
        multiscatter_3 = multiscatter_2;
    }
    return multiscatter_3;
}

float4 ShadeFragment_0(VertexOutput_0 input_0, bool isFrontFace_0, bool scatterPass_0)
{
    VertexP3fN3fTa4fT014fC4f_0 v_10 = input_0.vertex_0;
    uint materialId_3 = input_0.materialId_2;
    float2 _S2035 = float2(1.0f, 0.0f);
    float3 _S2036 = float3(0.0f, 1.0f, 0.0f);
    float oceanBubbles_0;
    float oceanFoam_0;
    float oceanRoughness_0;
    float oceanWide_0;
    float oceanAnisotropy_0;
    float3 oceanUp_0;
    float2 oceanAlong_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        OceanPixel_0 pixel_15 = OceanPixelAt_0(v_10.texCoord01_0.xy);
        v_10.normal_1 = pixel_15.normal_21;
        oceanBubbles_0 = pixel_15.bubbles_0;
        oceanFoam_0 = pixel_15.foam_0;
        oceanRoughness_0 = pixel_15.roughness_8;
        oceanUp_0 = pixel_15.up_0;
        oceanWide_0 = pixel_15.wide_0;
        oceanAnisotropy_0 = pixel_15.anisotropy_1;
        oceanAlong_0 = pixel_15.along_4;
    }
    else
    {
        oceanBubbles_0 = 0.0f;
        oceanFoam_0 = 0.0f;
        oceanRoughness_0 = 0.0f;
        oceanUp_0 = _S2036;
        oceanWide_0 = 0.0f;
        oceanAnisotropy_0 = 0.0f;
        oceanAlong_0 = _S2035;
    }
    if(MaterialSeabed_0(input_0.materialId_2))
    {
        v_10.normal_1 = SeabedNormal_0(v_10.texCoord01_0.xy);
    }
    float4 _S2037 = gSetMaterial_gMaterialData_0[materialId_3].color_0;
    float4 color_19 = v_10.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        color_19.xyz = lerp(color_19.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].bubbleWater_0.xyz * _S2037.xyz, (float3)oceanBubbles_0);
    }
    float3 waterColor_0 = color_19.xyz;
    color_19.xyz = lerp(color_19.xyz, (float3)0.40000000596046448f, (float3)oceanFoam_0);
    float sea_5;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        sea_5 = (1.0f - oceanFoam_0) * Luminance_0(waterColor_0) / max(Luminance_0(color_19.xyz), 9.99999993922529029e-09f);
    }
    else
    {
        sea_5 = 0.0f;
    }
    float _S2038 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {
        color_19.xyz = color_19.xyz * GroundPattern_0(v_10.texCoord01_0.xy, _S2038, gSetMaterial_gMaterialData_0[materialId_3].groundPattern_0);
    }
    uint _S2039 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;
    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_18 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, v_10.texCoord01_0);
        if((sample_18.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {
            CutOutFragment_0();
        }
        color_19 = color_19 * sample_18;
    }
    bool unlit_0;
    if((_S2039 & 2U) != 0U)
    {
        unlit_0 = (SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].alphaView_0, v_10.texCoord01_0).x) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0);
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
    if((dot(v_10.normal_1, v_10.normal_1)) == 0.0f)
    {
        unlit_0 = true;
    }
    else
    {
        unlit_0 = (_S2039 & 64U) != 0U;
    }
    float3 normal_87;
    if(unlit_0)
    {
        normal_87 = float3(0.0f, 0.0f, 1.0f);
    }
    else
    {
        normal_87 = normalize(v_10.normal_1);
    }
    float3 geometryNormal_16 = faceSign_2 * normal_87;
    bool _S2040;
    if(!unlit_0)
    {
        _S2040 = (_S2039 & 4U) != 0U;
    }
    else
    {
        _S2040 = false;
    }
    if(_S2040)
    {
        normal_87 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_87, v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
    }
    else
    {
        normal_87 = geometryNormal_16;
    }
    float4 _S2041 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;
    float3 emissive_2;
    if((_S2039 & 8U) != 0U)
    {
        emissive_2 = emissive_1 * EmissiveTexel_0(SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].emissiveView_0, v_10.texCoord01_0).xyz);
    }
    else
    {
        emissive_2 = emissive_1;
    }
    uint debugView_5;
    if(scatterPass_0)
    {
        debugView_5 = 0U;
    }
    else
    {
        debugView_5 = DebugView_0();
    }
    float3 unlitEmissive_0;
    if(unlit_0)
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
        if((_S2039 & 64U) != 0U)
        {
            unlitEmissive_0 = (float3)0.0f;
        }
        else
        {
            unlitEmissive_0 = emissive_2;
        }
        float3 value_6;
        bool _S2042 = DebugSurfaceValue_0(debugView_5, color_19.xyz, normal_87, geometryNormal_16, 1.0f, 0.0f, 1.0f, input_0.materialId_2, v_10.texCoord01_0.xy, value_6);
        if(_S2042)
        {
            return float4(value_6, color_19.w);
        }
        if(debugView_5 != 0U)
        {
            if(debugView_5 == 11U)
            {
                oceanUp_0 = color_19.xyz + unlitEmissive_0;
            }
            else
            {
                oceanUp_0 = (float3)0.0f;
            }
            return float4(oceanUp_0, color_19.w);
        }
        return float4(color_19.xyz + unlitEmissive_0, color_19.w);
    }
    float metallic_6 = gSetMaterial_gMaterialData_0[materialId_3].metallic_0;
    float roughness_33;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        roughness_33 = lerp(oceanRoughness_0, 1.0f, oceanFoam_0);
    }
    else
    {
        roughness_33 = gSetMaterial_gMaterialData_0[materialId_3].roughness_0;
    }
    float metallic_7;
    if((_S2039 & 32U) != 0U)
    {
        float2 sample_19 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].metallicRoughnessView_0, v_10.texCoord01_0).xy;
        float roughness_34 = roughness_33 * sample_19.x;
        metallic_7 = metallic_6 * sample_19.y;
        roughness_33 = roughness_34;
    }
    else
    {
        metallic_7 = metallic_6;
    }
    float occlusion_2;
    if((_S2039 & 16U) != 0U)
    {
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, v_10.texCoord01_0).x, _S2041.w);
    }
    else
    {
        occlusion_2 = 1.0f;
    }
    float _S2043 = 1.0f - oceanFoam_0;
    float specular_8 = gSetMaterial_gMaterialData_0[materialId_3].specular_0 * _S2043;
    float specular_9;
    if((_S2039 & 128U) != 0U)
    {
        specular_9 = specular_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, v_10.texCoord01_0).x;
    }
    else
    {
        specular_9 = specular_8;
    }
    float4 _S2044 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);
    float4 specularColor_3;
    if((_S2039 & 256U) != 0U)
    {
        specularColor_3 = specularColor_2 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularColorView_0, v_10.texCoord01_0);
    }
    else
    {
        specularColor_3 = specularColor_2;
    }
    Surface_0 surface_24;
    surface_24.occlusion_1 = occlusion_2;
    surface_24.normal_28 = normal_87;
    surface_24.geometryNormal_7 = geometryNormal_16;
    surface_24.sea_3 = sea_5;
    surface_24.seaUp_0 = oceanUp_0;
    surface_24.seaPlace_0 = v_10.texCoord01_0.xy;
    surface_24.seaWide_0 = oceanWide_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        oceanBubbles_0 = 0.80000001192092896f;
    }
    else
    {
        oceanBubbles_0 = 0.0f;
    }
    surface_24.seaFoam_0 = oceanBubbles_0;
    surface_24.clearcoat_1 = 0.0f;
    surface_24.clearcoatRoughness_0 = 0.0f;
    surface_24.clearcoatNormal_0 = geometryNormal_16;
    if(Layer_0(input_0.materialId_2, 1024U))
    {
        float4 _S2045 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;
        surface_24.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S2039 & 2048U) != 0U)
        {
            surface_24.clearcoat_1 = surface_24.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, v_10.texCoord01_0).x;
        }
        surface_24.clearcoatRoughness_0 = _S2045.y;
        if((_S2039 & 4096U) != 0U)
        {
            surface_24.clearcoatRoughness_0 = surface_24.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, v_10.texCoord01_0).x;
        }
        if((_S2039 & 8192U) != 0U)
        {
            surface_24.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S2045.z, normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
        }
    }
    float3 _S2046 = (float3)0.0f;
    surface_24.sheenColor_0 = _S2046;
    surface_24.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {
        float4 _S2047 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;
        surface_24.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S2039 & 32768U) != 0U)
        {
            surface_24.sheenColor_0 = surface_24.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, v_10.texCoord01_0).xyz;
        }
        surface_24.sheenRoughness_0 = _S2047.w;
        if((_S2039 & 65536U) != 0U)
        {
            surface_24.sheenRoughness_0 = surface_24.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, v_10.texCoord01_0).x;
        }
    }
    float outsideIor_2 = SurroundingIor_0(v_10.position_0);
    if((_S2039 & 512U) != 0U)
    {
        surface_24.f0_4 = specularColor_3.xyz;
        surface_24.f90_3 = 1.0f;
        surface_24.diffuseColor_0 = color_19.xyz;
        surface_24.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[materialId_3].roughness_0 * specularColor_3.w);
    }
    else
    {
        float3 _S2048 = (float3)metallic_7;
        surface_24.f0_4 = lerp(DielectricFresnel0_0(_S2044.w, outsideIor_2, specularColor_3.xyz, specular_9), color_19.xyz, _S2048);
        surface_24.f90_3 = lerp(specular_9, 1.0f, metallic_7);
        surface_24.diffuseColor_0 = lerp(color_19.xyz, _S2046, _S2048);
        surface_24.roughness_11 = roughness_33;
    }
    uint viewId_8 = gShadingViewId_0;
    float3 view_64 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - v_10.position_0);
    surface_24.transmitted_0 = _S2046;
    gShadingTransmissive_0 = false;
    if(Layer_0(input_0.materialId_2, 131072U))
    {
        unlit_0 = !TracedGlossyHere_0();
    }
    else
    {
        unlit_0 = false;
    }
    float transmissionSpread_0;
    float transmissionIor_0;
    float transmission_2;
    float transmissionThickness_0;
    if(unlit_0)
    {
        float4 _S2049 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S2039 & 262144U) != 0U)
        {
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionSpread_0 = transmission_3;
        }
        float transmissionThickness_1 = _S2049.y;
        if((_S2039 & 524288U) != 0U)
        {
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionIor_0 = transmissionThickness_1;
        }
        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S2044.w;
        float _S2050 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S2049.w;
        surface_24.diffuseColor_0 = surface_24.diffuseColor_0 * (1.0f - transmissionSpread_0);
        float _S2051 = transmissionSpread_0;
        transmissionSpread_0 = _S2050;
        transmissionIor_0 = transmissionIor_1;
        transmission_2 = _S2051;
        transmissionThickness_0 = transmissionThickness_2;
    }
    else
    {
        transmissionSpread_0 = 0.0f;
        transmissionIor_0 = 1.0f;
        transmission_2 = 0.0f;
        transmissionThickness_0 = 0.0f;
    }
    surface_24.anisotropy_2 = 0.0f;
    surface_24.anisotropyT_0 = _S2046;
    surface_24.anisotropyB_0 = _S2046;
    float thickness_6;
    if(Layer_0(input_0.materialId_2, 1048576U))
    {
        TextureView_0 frameView_0;
        frameView_0.uTransform_0 = float4(1.0f, 0.0f, 0.0f, 0.0f);
        frameView_0.vTransform_0 = float4(0.0f, 1.0f, 0.0f, 0.0f);
        frameView_0.textureId_0 = 0U;
        frameView_0.samplerId_0 = 0U;
        frameView_0.texCoordSet_0 = 0U;
        frameView_0.flags_1 = 0U;
        float4 _S2052 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;
        float strength_6 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;
        float2 direction_37;
        if((_S2039 & 2097152U) != 0U)
        {
            TextureView_0 _S2053 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);
            frameView_0 = _S2053;
            float3 sample_20 = SampleView_0(_S2053, ViewTexCoord_0(_S2053, v_10.texCoord01_0)).xyz;
            float strength_7 = strength_6 * sample_20.z;
            direction_37 = sample_20.xy * 2.0f - 1.0f;
            thickness_6 = strength_7;
        }
        else
        {
            direction_37 = _S2035;
            thickness_6 = strength_6;
        }
        float _S2054 = _S2052.y;
        float _S2055 = direction_37.x;
        float _S2056 = _S2052.z;
        float _S2057 = direction_37.y;
        float3x3 frame_4 = SurfaceFrame_0(normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, frameView_0, faceSign_2);
        float3 t_17 = (_S2054 * _S2055 - _S2056 * _S2057) * frame_4[int(0)] - (_S2056 * _S2055 + _S2054 * _S2057) * frame_4[int(1)];
        float3 t_18 = t_17 - normal_87 * dot(normal_87, t_17);
        if((dot(t_18, t_18)) > 9.99999993922529029e-09f)
        {
            surface_24.anisotropy_2 = saturate(thickness_6);
            float3 _S2058 = normalize(t_18);
            surface_24.anisotropyT_0 = _S2058;
            surface_24.anisotropyB_0 = cross(normal_87, _S2058);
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
        float3 t_19 = float3(oceanAlong_0.x, 0.0f, oceanAlong_0.y);
        float3 t_20 = t_19 - normal_87 * dot(normal_87, t_19);
        if((dot(t_20, t_20)) > 9.99999993922529029e-09f)
        {
            surface_24.anisotropy_2 = oceanAnisotropy_0 * _S2043;
            float3 _S2059 = normalize(t_20);
            surface_24.anisotropyT_0 = _S2059;
            surface_24.anisotropyB_0 = cross(normal_87, _S2059);
        }
    }
    surface_24.iridescence_1 = 0.0f;
    surface_24.iridescenceFresnel_0 = _S2046;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {
        float4 _S2060 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;
        surface_24.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S2039 & 8388608U) != 0U)
        {
            surface_24.iridescence_1 = surface_24.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, v_10.texCoord01_0).x;
        }
        float _S2061 = _S2060.w;
        if((_S2039 & 16777216U) != 0U)
        {
            thickness_6 = lerp(_S2060.z, _S2061, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, v_10.texCoord01_0).x);
        }
        else
        {
            thickness_6 = _S2061;
        }
        surface_24.iridescenceFresnel_0 = IridescenceFresnel_0(outsideIor_2, _S2060.y, max(dot(normal_87, view_64), 9.9999997473787516e-05f), thickness_6, surface_24.f0_4);
    }
    surface_24.diffuseTransmission_1 = 0.0f;
    surface_24.diffuseTransmissionColor_0 = _S2046;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {
        float4 _S2062 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;
        surface_24.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S2039 & 67108864U) != 0U)
        {
            surface_24.diffuseTransmission_1 = surface_24.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, v_10.texCoord01_0).x;
        }
        surface_24.diffuseTransmissionColor_0 = _S2062.xyz;
        if((_S2039 & 134217728U) != 0U)
        {
            surface_24.diffuseTransmissionColor_0 = surface_24.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, v_10.texCoord01_0).xyz;
        }
    }
    float3 _S2063 = (float3)1.0f;
    if((surface_24.diffuseTransmission_1) > 0.0f)
    {
        float4 _S2064 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float thickness_7 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S2039 & 524288U) != 0U)
        {
            thickness_6 = thickness_7 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            thickness_6 = thickness_7;
        }
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S2064.z, thickness_6 * input_0.modelScale_0);
    }
    else
    {
        unlitEmissive_0 = _S2063;
    }
    surface_24.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_24.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S2039 & 536870912U) != 0U)
        {
            surface_24.retroreflection_1 = surface_24.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, v_10.texCoord01_0).x;
        }
    }
    float3 value_7;
    bool _S2065 = DebugSurfaceValue_0(debugView_5, color_19.xyz, normal_87, geometryNormal_16, surface_24.roughness_11, metallic_7, occlusion_2, input_0.materialId_2, v_10.texCoord01_0.xy, value_7);
    if(_S2065)
    {
        return float4(value_7, color_19.w);
    }
    float3 scattered_1 = _S2046;
    if(Layer_0(input_0.materialId_2, 1073741824U))
    {
        unlit_0 = (surface_24.diffuseTransmission_1) > 0.0f;
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        float3 _S2066 = MultiscatterColor_0(input_0.materialId_2, v_10.texCoord01_0);
        if(scatterPass_0)
        {
            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, v_10.position_0);
            if(measured_0 >= 0.0f)
            {
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);
            }
            float3 _S2067 = ScatterLight_0(surface_24, view_64, v_10.position_0, _S2066, unlitEmissive_0);
            return float4(_S2067, float(input_0.materialId_2 + 1U));
        }
        bool _S2068 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);
        if(!_S2068)
        {
            float3 _S2069 = ScatterLight_0(surface_24, view_64, v_10.position_0, _S2066, unlitEmissive_0);
            scattered_1 = _S2069;
        }
        scattered_1 = scattered_1 * ((1.0f - metallic_7) * (1.0f - surface_24.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_24, view_64)));
        unlitEmissive_0 = _S2046;
    }
    else
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
    }
    float _S2070 = 1.0f - metallic_7;
    surface_24.diffuseTransmissionColor_0 = surface_24.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S2070 * (1.0f - transmission_2));
    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_24, view_64));
    if(debugView_5 == 11U)
    {
        return float4(emissive_3, color_19.w);
    }
    if(MaterialOcean_0(input_0.materialId_2))
    {
        unlit_0 = !isFrontFace_0;
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        surface_24.roughness_11 = oceanRoughness_0;
        if((surface_24.anisotropy_2) > 0.0f)
        {
            surface_24.anisotropy_2 = oceanAnisotropy_0;
        }
        float3 below_10 = ShadeSeaBelow_0(surface_24, view_64, v_10.position_0, oceanFoam_0);
        if(debugView_5 != 0U)
        {
            oceanUp_0 = below_10;
        }
        else
        {
            oceanUp_0 = below_10 + emissive_3;
        }
        return float4(oceanUp_0, color_19.w);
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
        bool _S2071 = FragmentHelper_0();
        unlit_0 = !_S2071;
    }
    else
    {
        unlit_0 = false;
    }
    uint channel_0;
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
            directions_1[rayIt_3] = _S2046;
            rayIt_3 = rayIt_3 + 1U;
        }
        float  shares_6[int(2)];
        SharpReflections_0(surface_24, view_64, directions_1[0U], shares_6[int(0)], directions_1[1U], shares_6[int(1)]);
        bool  tracing_0[int(5)];
        tracing_0[0U] = (shares_6[int(0)]) > 0.0f;
        tracing_0[1U] = (shares_6[int(1)]) > 0.0f;
        channel_0 = 0U;
        for(;;)
        {
            if(channel_0 < 3U)
            {
            }
            else
            {
                break;
            }
            uint _S2072 = 2U + channel_0;
            if(transmission_2 > 0.0f)
            {
                if(dispersion_1)
                {
                    unlit_0 = true;
                }
                else
                {
                    unlit_0 = channel_0 == 0U;
                }
            }
            else
            {
                unlit_0 = false;
            }
            if(unlit_0)
            {
                bool _S2073 = TransmittedTraced_0(normal_87, view_64, v_10.position_0, surface_24.roughness_11, oceanUp_0[channel_0], transmissionThickness_0, viewId_8, channel_0, directions_1[_S2072]);
                _S2040 = _S2073;
            }
            else
            {
                _S2040 = false;
            }
            tracing_0[_S2072] = _S2040;
            channel_0 = channel_0 + 1U;
        }
        TracedFragmentRays_0(v_10.position_0, geometryNormal_16, directions_1, tracing_0, TransmissionSolid_0(transmissionThickness_0), gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, traced_6);
        if(transmission_2 > 0.0f)
        {
            GlassLight_0(surface_24.roughness_11, dispersion_1, traced_6);
        }
    }
    if(transmission_2 > 0.0f)
    {
        float3 light_47;
        channel_0 = 0U;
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
            if(channel_0 < rayIt_3)
            {
            }
            else
            {
                break;
            }
            float3 channelLight_0 = TransmittedLight_0(normal_87, view_64, v_10.position_0, surface_24.roughness_11, oceanUp_0[channel_0], transmissionThickness_0, gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, viewId_8, traced_6[2U + channel_0]);
            if(dispersion_1)
            {
                light_47[channel_0] = channelLight_0[channel_0];
            }
            else
            {
                light_47 = channelLight_0;
            }
            channel_0 = channel_0 + 1U;
        }
        surface_24.transmitted_0 = transmission_2 * _S2070 * color_19.xyz * light_47;
    }
    float3 shaded_0 = Shade_0(surface_24, view_64, v_10.position_0, traced_6[0U], traced_6[1U]);
    if(debugView_5 != 0U)
    {
        oceanUp_0 = shaded_0;
    }
    else
    {
        oceanUp_0 = shaded_0 + scattered_1 + emissive_3;
    }
    return float4(oceanUp_0, color_19.w);
}

uint PackR11G11B10_0(float3 color_20)
{
    uint3 bits_5 = f32tof16(clamp(color_20, (float3)0.0f, (float3)65000.0f));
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
    float4 color_21 = ShadeFragment_0(input_1, isFrontFace_1, false);
    float _S2074 = color_21.w;
    if(_S2074 <= 0.0f)
    {
        return;
    }
    uint node_3;
    InterlockedAdd(gSetGlobalBuffers_gOitCounter_0[int(0)], 1U, node_3);
    if(node_3 >= (gPushConstants_0.oitNodeCapacity_0))
    {
        return;
    }
    uint next_6;
    InterlockedExchange(gSetGlobalBuffers_gOitHeads_0[uint(input_1.hPos_0.y) * gPushConstants_0.framebufferWidth_0 + uint(input_1.hPos_0.x)], node_3, next_6);
    OitNode_0 result_30;
    float _S2075 = saturate(_S2074);
    result_30.color_2 = PackR11G11B10_0(color_21.xyz * _S2075);
    result_30.alphaDepth_0 = (uint(_S2075 * 255.0f + 0.5f) << int(24)) | ((1065353216U - asuint(saturate(input_1.hPos_0.z))) >> int(6));
    result_30.next_0 = next_6;
    gSetGlobalBuffers_gOitNodes_0[node_3] = result_30;
    return;
}

