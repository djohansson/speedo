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

RWStructuredBuffer<uint > gSetModelInstances_gEmitterCausticCells_0 : register(u48, space7);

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

bool BvhOpaque_Accept_0(uint flags_5, uint firstIndex_2, float2 barycentrics_2)
{
    return true;
}

BvhHit_0 BvhTraceInstances_2(float3 origin_10, float3 direction_17, float tmax_5, bool anyHit_4, uint mask_3, out uint instance_4)
{
    instance_4 = 4294967295U;
    RayDesc ray_1;
    ray_1.Origin = origin_10;
    ray_1.TMin = 0.0f;
    ray_1.Direction = direction_17;
    ray_1.TMax = tmax_5;
    RayQuery<512U > query_1;
    uint _S500 = gPushConstants_0.frameIndex_0;
    uint _S501;
    if(anyHit_4)
    {
        _S501 = 4U;
    }
    else
    {
        _S501 = 0U;
    }
    query_1.TraceRayInline(gSetModelInstances_gBvhScene_0[_S500], _S501, mask_3, ray_1);
    for(;;)
    {
        bool _S502 = query_1.Proceed();
        if(_S502)
        {
        }
        else
        {
            break;
        }
        uint _S503 = query_1.CandidateInstanceID();
        uint _S504 = query_1.CandidateGeometryIndex();
        uint4 geometry_4 = BvhRayQueryGeometry_0(_S503, _S504);
        uint _S505 = geometry_4.x;
        uint _S506 = geometry_4.y;
        uint _S507 = query_1.CandidatePrimitiveIndex();
        uint _S508 = _S506 + _S507 * 3U;
        float2 _S509 = query_1.CandidateTriangleBarycentrics();
        if(BvhOpaque_Accept_0(_S505, _S508, _S509))
        {
            query_1.CommitNonOpaqueTriangleHit();
        }
    }
    uint _S510 = query_1.CommittedStatus();
    if(_S510 != 1U)
    {
        return BvhNothing_0(tmax_5);
    }
    uint _S511 = query_1.CommittedInstanceIndex();
    instance_4 = _S511;
    uint _S512 = query_1.CommittedInstanceID();
    uint _S513 = query_1.CommittedGeometryIndex();
    uint4 geometry_5 = BvhRayQueryGeometry_0(_S512, _S513);
    uint primitive_3 = query_1.CommittedPrimitiveIndex();
    uint _S514 = query_1.CommittedInstanceIndex();
    float3  corners_2[int(3)];
    BvhRayQueryCorners_0(_S514, geometry_5, primitive_3, corners_2);
    BvhHit_0 hit_11 = BvhNothing_0(tmax_5);
    float _S515 = query_1.CommittedRayT();
    hit_11.t_0 = _S515;
    float2 _S516 = query_1.CommittedTriangleBarycentrics();
    hit_11.barycentrics_0 = _S516;
    hit_11.primitive_0 = primitive_3;
    hit_11.flags_3 = geometry_5.x;
    hit_11.firstIndex_0 = geometry_5.y + primitive_3 * 3U;
    bool _S517 = BvhRayQueryMoving_0(_S511);
    hit_11.moves_0 = _S517;
    if(!_S517)
    {
        hit_11.modelInstance_0 = geometry_5.z;
    }
    hit_11.normalInstance_0 = geometry_5.w;
    float3 normal_20 = normalize(cross(corners_2[int(1)] - corners_2[int(0)], corners_2[int(2)] - corners_2[int(0)]));
    bool _S518 = (dot(normal_20, direction_17)) < 0.0f;
    hit_11.frontFace_0 = _S518;
    float3 _S519;
    if(_S518)
    {
        _S519 = normal_20;
    }
    else
    {
        _S519 = - normal_20;
    }
    hit_11.normal_2 = _S519;
    return hit_11;
}

static const float3  kOceanWaterSky_0[int(33)] = { float3(1.3330719470977783f, 4.8329548835754395f, 1.9439959526062012f), float3(1.2849639654159546f, 4.3966422080993652f, 1.8729480504989624f), float3(1.2414239645004272f, 4.0156621932983398f, 1.8045120239257812f), float3(1.2019809484481812f, 3.6814630031585693f, 1.7384079694747925f), float3(1.1662319898605347f, 3.3870730400085449f, 1.674394965171814f), float3(1.133823037147522f, 3.1267640590667725f, 1.6122620105743408f), float3(1.1044429540634155f, 2.8957939147949219f, 1.5518280267715454f), float3(1.0778219699859619f, 2.6902139186859131f, 1.4929330348968506f), float3(1.0537179708480835f, 2.5067129135131836f, 1.4354389905929565f), float3(1.0319199562072754f, 2.3424980640411377f, 1.3792200088500977f), float3(1.0122369527816772f, 2.195202112197876f, 1.3241690397262573f), float3(0.99450081586837769f, 2.0628080368041992f, 1.2701879739761353f), float3(0.97855997085571289f, 1.9435880184173584f, 1.2171909809112549f), float3(0.96427851915359497f, 1.8360559940338135f, 1.1650999784469604f), float3(0.95153367519378662f, 1.7389290332794189f, 1.1138459444046021f), float3(0.94021499156951904f, 1.6510930061340332f, 1.0633670091629028f), float3(0.93022221326828003f, 1.5715800523757935f, 1.013604998588562f), float3(0.92146408557891846f, 1.4995419979095459f, 0.96451109647750854f), float3(0.91385787725448608f, 1.434237003326416f, 0.91603738069534302f), float3(0.90732812881469727f, 1.3750120401382446f, 0.86814230680465698f), float3(0.901805579662323f, 1.3212900161743164f, 0.82078737020492554f), float3(0.89722722768783569f, 1.2725609540939331f, 0.77393770217895508f), float3(0.89353471994400024f, 1.2283740043640137f, 0.72756117582321167f), float3(0.890674889087677f, 1.188325047492981f, 0.68162840604782104f), float3(0.88859850168228149f, 1.1520539522171021f, 0.6361122727394104f), float3(0.8872603178024292f, 1.1192409992218018f, 0.59098809957504272f), float3(0.88661819696426392f, 1.0895969867706299f, 0.54623281955718994f), float3(0.88663357496261597f, 1.0628639459609985f, 0.50182527303695679f), float3(0.88727051019668579f, 1.0388079881668091f, 0.45774608850479126f), float3(0.88849562406539917f, 1.0172200202941895f, 0.41397708654403687f), float3(0.89027780294418335f, 0.99790799617767334f, 0.370501309633255f), float3(0.89258819818496704f, 0.9807010293006897f, 0.3273032009601593f), float3(0.89539998769760132f, 0.9654424786567688f, 0.28436830639839172f) };
struct GiRayHit_0
{
    float4 radiance_9;
    float distance_6;
    bool backface_2;
    bool unknown_0;
};

bool GiTraceBvh_0(GiData_0 walk_2, float3 origin_11, float3 direction_18, float far_6, float emissionReach_1, out GiRayHit_0 result_13, bool count_3, float lit_4)
{
    result_13.radiance_9 = float4(0.0f, 0.0f, 0.0f, 1.0f);
    result_13.distance_6 = far_6;
    result_13.backface_2 = false;
    result_13.unknown_0 = false;
    if(!GiTracesBvh_0(walk_2))
    {
        return false;
    }
    BvhHit_0 hit_12 = GiTraceTriangles_0(walk_2, origin_11, direction_18, far_6, false, true, count_3);
    if(!BvhHitSomething_0(hit_12))
    {
        return true;
    }
    result_13.distance_6 = hit_12.t_0;
    float3 hitAt_0 = origin_11 + direction_18 * hit_12.t_0;
    float3 emission_6;
    float3 radiance_10 = GiHitLitAt_0(walk_2, hitAt_0, hitAt_0, hit_12, origin_11, max(lit_4, 0.0f), emission_6, true, lit_4 >= 0.0f, true);
    result_13.unknown_0 = !GiHitKnown_0(radiance_10);
    float3 _S520 = (float3)0.0f;
    float3 _S521 = max(radiance_10, _S520);
    float3 radiance_11;
    if((hit_12.t_0) < emissionReach_1)
    {
        radiance_11 = max(_S521 - emission_6 * (1.0f - hit_12.t_0 * hit_12.t_0 / (emissionReach_1 * emissionReach_1)), _S520);
    }
    else
    {
        radiance_11 = _S521;
    }
    result_13.radiance_9 = float4(radiance_11, 0.0f);
    bool _S522;
    if(!hit_12.frontFace_0)
    {
        _S522 = ((hit_12.flags_3) & 1U) == 0U;
    }
    else
    {
        _S522 = false;
    }
    result_13.backface_2 = _S522;
    return true;
}

float4 GiNearTrace_1(GiData_0 gi_15, float3 position_18, float3 normal_21, float3 direction_19, float bias_3, float voxel_16, bool gather_1, GiScreen_0 screen_5)
{
    bool far_7;
    float4 sample_4;
    float3 sampleNormal_1;
    float4 _S523 = GiNearTrace_0(gi_15, position_18, normal_21, direction_19, bias_3, voxel_16, gather_1, screen_5, far_7, sample_4, sampleNormal_1);
    return _S523;
}

BvhHit_0 BvhTraceInstances_3(float3 origin_12, float3 direction_20, float tmax_6, bool anyHit_5, uint mask_4)
{
    uint instance_5;
    BvhHit_0 _S524 = BvhTraceInstances_2(origin_12, direction_20, tmax_6, anyHit_5, mask_4, instance_5);
    return _S524;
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
    uint3 _S525 = v_5 * 1664525U + 1013904223U;
    uint3 _S526 = _S525;
    _S526[int(0)] = _S526[int(0)] + _S525.y * _S525.z;
    _S526[int(1)] = _S526[int(1)] + _S526.z * _S526.x;
    _S526[int(2)] = _S526[int(2)] + _S526.x * _S526.y;
    uint3 _S527 = _S526 ^ (_S526 >> 16U);
    _S526 = _S527;
    _S526[int(0)] = _S526[int(0)] + _S527.y * _S527.z;
    _S526[int(1)] = _S526[int(1)] + _S526.z * _S526.x;
    _S526[int(2)] = _S526[int(2)] + _S526.x * _S526.y;
    return _S526;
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
    int2 _S528 = int2(cell_1);
    float2 blend_1 = local_0 * local_0 * local_0 * (local_0 * (local_0 * 6.0f - 15.0f) + 10.0f);
    float2  values_0[int(4)];
    uint3 hash_3 = OceanPcg3d_0(uint3(asuint(_S528), seed_3));
    float2 angles_0 = float2((hash_3.xy) >> 8U) * 3.74507038714000373e-07f;
    bool _S529 = swirl_0 > 0.0f;
    float _S530;
    float2 angles_1;
    if(_S529)
    {
        float rate_0 = swirl_0 * (float((hash_3.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_0 < 0.0f)
        {
            _S530 = -2.0f;
        }
        else
        {
            _S530 = 2.0f;
        }
        angles_1 = angles_0 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_0), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_0;
    }
    float _S531 = angles_1.x;
    float _S532 = angles_1.y;
    values_0[0U] = float2(dot(float2(cos(_S531), sin(_S531)), local_0), dot(float2(cos(_S532), sin(_S532)), local_0));
    int2 offset_3 = int2(int(1), int(0));
    uint3 hash_4 = OceanPcg3d_0(uint3(asuint(_S528 + offset_3), seed_3));
    float2 angles_2 = float2((hash_4.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S529)
    {
        float rate_1 = swirl_0 * (float((hash_4.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_1 < 0.0f)
        {
            _S530 = -2.0f;
        }
        else
        {
            _S530 = 2.0f;
        }
        angles_1 = angles_2 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_1), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_2;
    }
    float2 toward_0 = local_0 - float2(offset_3);
    float _S533 = angles_1.x;
    float _S534 = angles_1.y;
    values_0[1U] = float2(dot(float2(cos(_S533), sin(_S533)), toward_0), dot(float2(cos(_S534), sin(_S534)), toward_0));
    int2 offset_4 = int2(int(0), int(1));
    uint3 hash_5 = OceanPcg3d_0(uint3(asuint(_S528 + offset_4), seed_3));
    float2 angles_3 = float2((hash_5.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S529)
    {
        float rate_2 = swirl_0 * (float((hash_5.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_2 < 0.0f)
        {
            _S530 = -2.0f;
        }
        else
        {
            _S530 = 2.0f;
        }
        angles_1 = angles_3 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_2), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_3;
    }
    float2 toward_1 = local_0 - float2(offset_4);
    float _S535 = angles_1.x;
    float _S536 = angles_1.y;
    values_0[2U] = float2(dot(float2(cos(_S535), sin(_S535)), toward_1), dot(float2(cos(_S536), sin(_S536)), toward_1));
    int2 offset_5 = int2(int(1), int(1));
    uint3 hash_6 = OceanPcg3d_0(uint3(asuint(_S528 + offset_5), seed_3));
    float2 angles_4 = float2((hash_6.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S529)
    {
        float rate_3 = swirl_0 * (float((hash_6.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_3 < 0.0f)
        {
            _S530 = -2.0f;
        }
        else
        {
            _S530 = 2.0f;
        }
        angles_1 = angles_4 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_3), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_4;
    }
    float2 toward_2 = local_0 - float2(offset_5);
    float _S537 = angles_1.x;
    float _S538 = angles_1.y;
    values_0[3U] = float2(dot(float2(cos(_S537), sin(_S537)), toward_2), dot(float2(cos(_S538), sin(_S538)), toward_2));
    float2 _S539 = (float2)blend_1.x;
    return lerp(lerp(values_0[int(0)], values_0[int(1)], _S539), lerp(values_0[int(2)], values_0[int(3)], _S539), (float2)blend_1.y);
}

float2 OceanFoamNoise_1(float2 at_7, uint seed_4)
{
    return OceanFoamNoise_0(at_7, seed_4, 0.0f, 0U, 0.0f);
}

float2 OceanFoamRagged_0(float2 place_1)
{
    float _S540 = place_1.x;
    float _S541 = place_1.y;
    return place_1 + 0.40000000596046448f * (OceanFoamNoise_1(place_1, 24U) + OceanFoamNoise_1(3.0f * float2(0.80000001192092896f * _S540 - 0.60000002384185791f * _S541, 0.60000002384185791f * _S540 + 0.80000001192092896f * _S541), 25U) / 3.0f);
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
    float2 at_8 = place_2 / unit_1;
    float2 skewed_0 = at_8 + (at_8.x + at_8.y) * 0.3660254180431366f;
    float2 cell_2 = floor(skewed_0);
    float2 f_0 = skewed_0 - cell_2;
    OceanTiles_0 tiles_0;
    int2 _S542 = int2(cell_2);
    tiles_0.corners_3[int(0)] = _S542;
    int2 _S543;
    if((f_0.x) >= (f_0.y))
    {
        _S543 = int2(int(1), int(0));
    }
    else
    {
        _S543 = int2(int(0), int(1));
    }
    tiles_0.corners_3[int(1)] = _S542 + _S543;
    tiles_0.corners_3[int(2)] = _S542 + int2(int(1), int(1));
    float3 weights_1;
    float3 gradientsX_1;
    float3 gradientsZ_1;
    float2 _S544 = float2(tiles_0.corners_3[0U]);
    float2 d_6 = at_8 - (_S544 - (_S544.x + _S544.y) * 0.21132487058639526f);
    float _S545 = max(1.0f - dot(d_6, d_6) / 0.42666670680046082f, 0.0f);
    weights_1[0U] = _S545 * _S545 * _S545;
    float _S546 = 0.42666670680046082f * unit_1;
    float2 gradient_0 = -6.0f * _S545 * _S545 / _S546 * d_6;
    gradientsX_1[0U] = gradient_0.x;
    gradientsZ_1[0U] = gradient_0.y;
    uint _S547 = cascade_0 + 2654435769U;
    tiles_0.offsets_0[0U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[0U]), _S547)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S548 = float2(tiles_0.corners_3[1U]);
    float2 d_7 = at_8 - (_S548 - (_S548.x + _S548.y) * 0.21132487058639526f);
    float _S549 = max(1.0f - dot(d_7, d_7) / 0.42666670680046082f, 0.0f);
    weights_1[1U] = _S549 * _S549 * _S549;
    float2 gradient_1 = -6.0f * _S549 * _S549 / _S546 * d_7;
    gradientsX_1[1U] = gradient_1.x;
    gradientsZ_1[1U] = gradient_1.y;
    tiles_0.offsets_0[1U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[1U]), _S547)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S550 = float2(tiles_0.corners_3[2U]);
    float2 d_8 = at_8 - (_S550 - (_S550.x + _S550.y) * 0.21132487058639526f);
    float _S551 = max(1.0f - dot(d_8, d_8) / 0.42666670680046082f, 0.0f);
    weights_1[2U] = _S551 * _S551 * _S551;
    float2 gradient_2 = -6.0f * _S551 * _S551 / _S546 * d_8;
    gradientsX_1[2U] = gradient_2.x;
    gradientsZ_1[2U] = gradient_2.y;
    tiles_0.offsets_0[2U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[2U]), _S547)).xy) >> 8U) * 5.9604644775390625e-08f;
    float n_3 = sqrt(dot(weights_1, weights_1));
    float3 _S552 = weights_1 / n_3;
    tiles_0.weights_0 = _S552;
    tiles_0.gradientsX_0 = (gradientsX_1 - _S552 * (dot(weights_1, gradientsX_1) / n_3)) / n_3;
    tiles_0.gradientsZ_0 = (gradientsZ_1 - _S552 * (dot(weights_1, gradientsZ_1) / n_3)) / n_3;
    return tiles_0;
}

float2 OceanFoamRaggedTexels_0(float2 place_3, float texel_0, uint cascade_1)
{
    float cell_3 = 1.2000000476837158f * texel_0;
    if(cell_3 <= 3.0f)
    {
        return (float2)0.0f;
    }
    float _S553 = place_3.x;
    float _S554 = place_3.y;
    return texel_0 * OceanFoamNoise_1(float2(0.80000001192092896f * _S553 - 0.60000002384185791f * _S554, 0.60000002384185791f * _S553 + 0.80000001192092896f * _S554) / cell_3, 48U + cascade_1);
}

float4 OceanCatmullRom_0(Texture2D<float4 > image_0, SamplerState wrap_0, float2 uv_3)
{
    float2 position_19 = frac(uv_3) * 256.0f;
    float2 center_0 = floor(position_19 - 0.5f) + 0.5f;
    float2 f_1 = position_19 - center_0;
    float2 _S555 = 0.5f * f_1;
    float2 w0_0 = f_1 * (-0.5f + f_1 * (1.0f - _S555));
    float2 _S556 = f_1 * f_1;
    float2 _S557 = 1.5f * f_1;
    float2 w2_0 = f_1 * (0.5f + f_1 * (2.0f - _S557));
    float2 w3_0 = _S556 * (-0.5f + _S555);
    float2 w12_0 = 1.0f + _S556 * (-2.5f + _S557) + w2_0;
    float2 at0_0 = (center_0 - 1.0f) / 256.0f;
    float2 at12_0 = (center_0 + w2_0 / w12_0) / 256.0f;
    float2 at3_0 = (center_0 + 2.0f) / 256.0f;
    float _S558 = at12_0.x;
    float _S559 = w12_0.x;
    float _S560 = _S559 * w0_0.y;
    float _S561 = at12_0.y;
    float _S562 = w12_0.y;
    float _S563 = w0_0.x * _S562;
    float _S564 = _S559 * _S562;
    float _S565 = w3_0.x * _S562;
    float _S566 = _S559 * w3_0.y;
    return (image_0.SampleLevel(wrap_0, float2(_S558, at0_0.y), 0.0f) * _S560 + image_0.SampleLevel(wrap_0, float2(at0_0.x, _S561), 0.0f) * _S563 + image_0.SampleLevel(wrap_0, at12_0, 0.0f) * _S564 + image_0.SampleLevel(wrap_0, float2(at3_0.x, _S561), 0.0f) * _S565 + image_0.SampleLevel(wrap_0, float2(_S558, at3_0.y), 0.0f) * _S566) / (_S560 + _S563 + _S564 + _S565 + _S566);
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
    uint _S567 = 134U + cascade_2;
    float4 slopes_1 = gSetGlobalTextures_gTextures_0[_S567].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S568 = 138U + cascade_2;
    float4 moments_0 = gSetGlobalTextures_gTextures_0[_S568].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    float _S569 = slopes_1.x;
    float _S570 = slopes_1.y;
    copy_0.covariance_0 = texels_0 * float3(max(moments_0.x - _S569 * _S569, 0.0f), max(moments_0.y - _S570 * _S570, 0.0f), moments_0.z - _S569 * _S570);
    copy_0.across_3 = (float4)0.0f;
    if(texels_0 < 1.0f)
    {
        float2 _S571 = float2(0.001953125f, 0.0f);
        float2 alongX_0 = gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 + _S571, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 - _S571, 0.0f).xy;
        float2 _S572 = float2(0.0f, 0.001953125f);
        float2 alongZ_0 = gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 + _S572, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 - _S572, 0.0f).xy;
        float2 sideX_0 = dx_0 * 256.0f / max(length(dx_0) * 256.0f, 1.0f);
        float2 sideY_0 = dy_0 * 256.0f / max(length(dy_0) * 256.0f, 1.0f);
        copy_0.across_3 = sqrt(1.0f - texels_0) * float4(alongX_0 * sideX_0.x + alongZ_0 * sideX_0.y, alongX_0 * sideY_0.x + alongZ_0 * sideY_0.y);
    }
    copy_0.slopes_0 = slopes_1;
    float _S573 = moments_0.w;
    copy_0.dxz_0 = _S573;
    if(smooth_0 > 0.0f)
    {
        copy_0.slopes_0 = lerp(slopes_1, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S567], wrap_1, uv_4), (float4)smooth_0);
        copy_0.dxz_0 = lerp(_S573, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S568], wrap_1, uv_4).w, smooth_0);
    }
    return copy_0;
}

float4 OceanTileSlopes_0(float3 displacement_1, float2 gradient_3, out float dxz_1)
{
    float _S574 = displacement_1.x;
    float _S575 = gradient_3.y;
    float _S576 = displacement_1.z;
    float _S577 = gradient_3.x;
    dxz_1 = 0.5f * (_S574 * _S575 + _S576 * _S577);
    return float4(displacement_1.y * gradient_3, _S574 * _S577, _S576 * _S575);
}

float OceanJacobian_0(float3 derivatives_0)
{
    float _S578 = derivatives_0.z;
    return (1.0f + derivatives_0.x) * (1.0f + derivatives_0.y) - _S578 * _S578;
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
    float _S579;
    if(x_3 < 0.0f)
    {
        _S579 = tail_0;
    }
    else
    {
        _S579 = 1.0f - tail_0;
    }
    return _S579;
}

float OceanNormalPdf_0(float x_4)
{
    return 0.39894229173660278f * exp(-0.5f * x_4 * x_4);
}

float2 OceanWhitecapShares_0(float threshold_0, float variance_0)
{
    float _S580 = max(variance_0, 9.99999993922529029e-09f);
    float s_1 = sqrt(_S580);
    if(threshold_0 <= 0.0f)
    {
        float tails_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S580) * 0.57735025882720947f;
        return float2(tails_0, (threshold_0 - 0.25f * _S580) * tails_0);
    }
    float r_7 = sqrt(threshold_0);
    float a_2 = (-2.0f * r_7 - 2.0f) / s_1;
    float _S581 = 2.0f * r_7;
    float b_3 = (_S581 - 2.0f) / s_1;
    float inside_1 = OceanNormalCdf_0(b_3) - OceanNormalCdf_0(a_2);
    float _S582 = r_7 + 1.0f;
    float left_2 = 0.5f * OceanErfcScaled_0((_S581 + 0.66666668653488159f) * 1.7320507764816284f / s_1 * 0.70710676908493042f) * exp(-2.0f * _S582 * _S582 / _S580);
    float upper_0 = (_S581 - 0.66666668653488159f) * 1.7320507764816284f / s_1;
    float right_0;
    if(upper_0 >= 0.0f)
    {
        float _S583 = r_7 - 1.0f;
        right_0 = 0.5f * OceanErfcScaled_0(upper_0 * 0.70710676908493042f) * exp(-2.0f * _S583 * _S583 / _S580);
    }
    else
    {
        right_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S580) * (1.0f - 0.5f * OceanErfcScaled_0(- upper_0 * 0.70710676908493042f) * exp(-0.5f * upper_0 * upper_0));
    }
    float tails_1 = (left_2 + right_0) * 0.57735025882720947f;
    return float2(saturate(inside_1 + tails_1), inside_1 + 0.5f * s_1 * ((1.0f - r_7) * OceanNormalPdf_0(a_2) - (1.0f + r_7) * OceanNormalPdf_0(b_3)) + (threshold_0 - 0.25f * _S580) * tails_1);
}

float OceanWhitecaps_0(float threshold_1, float jacobian_0, float variance_1)
{
    if(jacobian_0 <= 0.05000000074505806f)
    {
        float _S584;
        if(jacobian_0 < threshold_1)
        {
            _S584 = 1.0f;
        }
        else
        {
            _S584 = 0.0f;
        }
        return _S584;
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
    float _S585 = covariance_1.x;
    float _S586 = covariance_1.y;
    float mean_1 = 0.5f * (_S585 + _S586);
    float difference_0 = 0.5f * (_S585 - _S586);
    float _S587 = covariance_1.z;
    float spread_0 = sqrt(difference_0 * difference_0 + _S587 * _S587);
    float _S588 = min(sqrt(2.0f * (mean_1 + spread_0)), 1.0f);
    float _S589 = min(sqrt(2.0f * max(mean_1 - spread_0, 0.0f)), 1.0f);
    float2 along_3;
    if(difference_0 >= 0.0f)
    {
        along_3 = float2(difference_0 + spread_0, _S587);
    }
    else
    {
        along_3 = float2(_S587, spread_0 - difference_0);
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
    if(_S589 < 1.0f)
    {
        strength_0 = sqrt(saturate((_S588 - _S589) / (1.0f - _S589)));
    }
    else
    {
        strength_0 = 0.0f;
    }
    return float4(sqrt(_S589), strength_0, along_3);
}

float OceanNormalQuantile_0(float p_1)
{
    return 4.9099998474121094f * (pow(p_1, 0.14000000059604645f) - pow(1.0f - p_1, 0.14000000059604645f));
}

float OceanFoamGathered_0(float share_8, float3 crests_0)
{
    bool _S590;
    if(share_8 <= 0.0010000000474974513f)
    {
        _S590 = true;
    }
    else
    {
        _S590 = share_8 >= 0.99900001287460327f;
    }
    if(_S590)
    {
        return share_8;
    }
    float thick_0 = smoothstep(0.05000000074505806f, 0.15000000596046448f, share_8);
    float _S591 = thick_0 * thick_0;
    float3 _S592 = crests_0 * float3(thick_0, _S591, _S591);
    return OceanNormalCdf_0((OceanNormalQuantile_0(share_8) * sqrt(1.0f + _S592.z) - _S592.x) / sqrt(1.0f + _S592.y));
}

float2 OceanFoamDetail_0(float2 at_9, float footprint_0)
{
    float2 _S593 = at_9 / 0.60000002384185791f;
    float _S594 = 4.0f * footprint_0;
    float kept_7 = saturate(2.0f - _S594 / 0.60000002384185791f);
    float sum_1;
    if(kept_7 > 0.0f)
    {
        sum_1 = kept_7 * OceanFoamNoise_1(_S593, 32U).x;
    }
    else
    {
        sum_1 = 0.0f;
    }
    float _S595 = 1.0f - kept_7 * kept_7;
    float _S596 = _S593.x;
    float _S597 = _S593.y;
    float2 _S598 = 2.130000114440918f * float2(0.80000001192092896f * _S596 - 0.60000002384185791f * _S597, 0.60000002384185791f * _S596 + 0.80000001192092896f * _S597);
    float kept_8 = saturate(2.0f - _S594 / 0.28169015049934387f);
    if(kept_8 > 0.0f)
    {
        sum_1 = sum_1 + kept_8 * 0.80000001192092896f * OceanFoamNoise_1(_S598, 33U).x;
    }
    float faded_0 = _S595 + (1.0f - kept_8 * kept_8) * 0.80000001192092896f * 0.80000001192092896f;
    float _S599 = _S598.x;
    float _S600 = _S598.y;
    float2 _S601 = 2.130000114440918f * float2(0.80000001192092896f * _S599 - 0.60000002384185791f * _S600, 0.60000002384185791f * _S599 + 0.80000001192092896f * _S600);
    float kept_9 = saturate(2.0f - _S594 / 0.1322488933801651f);
    if(kept_9 > 0.0f)
    {
        sum_1 = sum_1 + kept_9 * 0.64000004529953003f * OceanFoamNoise_1(_S601, 34U).x;
    }
    float faded_1 = faded_0 + (1.0f - kept_9 * kept_9) * 0.64000004529953003f * 0.64000004529953003f;
    float _S602 = _S601.x;
    float _S603 = _S601.y;
    float2 _S604 = 2.130000114440918f * float2(0.80000001192092896f * _S602 - 0.60000002384185791f * _S603, 0.60000002384185791f * _S602 + 0.80000001192092896f * _S603);
    float kept_10 = saturate(2.0f - _S594 / 0.062088679522275925f);
    if(kept_10 > 0.0f)
    {
        sum_1 = sum_1 + kept_10 * 0.51200002431869507f * OceanFoamNoise_1(_S604, 35U).x;
    }
    float faded_2 = faded_1 + (1.0f - kept_10 * kept_10) * 0.51200002431869507f * 0.51200002431869507f;
    float _S605 = _S604.x;
    float _S606 = _S604.y;
    float2 _S607 = 2.130000114440918f * float2(0.80000001192092896f * _S605 - 0.60000002384185791f * _S606, 0.60000002384185791f * _S605 + 0.80000001192092896f * _S606);
    float kept_11 = saturate(2.0f - _S594 / 0.029149612411856651f);
    if(kept_11 > 0.0f)
    {
        sum_1 = sum_1 + kept_11 * 0.40960001945495605f * OceanFoamNoise_1(_S607, 36U).x;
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
    float2 _S608 = at_10;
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
        float2 bends_0 = float2(_S608.x / 5.0f, _S608.y) / 1.1000000238418579f;
        _S608[int(1)] = _S608[int(1)] + 0.80000001192092896f * look_1.y * drawn_2 * (OceanFoamNoise_1(bends_0, 26U).x + OceanFoamNoise_1(3.0f * bends_0, 27U).x / 3.0f);
        float2 _S609 = float2(_S608.x / 6.0f, _S608.y);
        _S608[int(0)] = _S608[int(0)] / (1.0f + 20.0f * drawn_2);
        float _S610 = 4.0f * footprint_1;
        float kept_12 = saturate(2.0f - _S610 / 1.1000000238418579f);
        float sum_2;
        if(kept_12 > 0.0f)
        {
            sum_2 = kept_12 * OceanFoamNoise_0(_S609 / 1.1000000238418579f, 28U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        else
        {
            sum_2 = 0.0f;
        }
        float _S611 = 1.0f - kept_12 * kept_12;
        float kept_13 = saturate(2.0f - _S610 / 0.34999999403953552f);
        if(kept_13 > 0.0f)
        {
            sum_2 = sum_2 + kept_13 * 0.80000001192092896f * OceanFoamNoise_0(_S609 / 0.34999999403953552f, 29U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        float faded_4 = _S611 + (1.0f - kept_13 * kept_13) * 0.80000001192092896f * 0.80000001192092896f;
        float gathered_0 = 0.80000001192092896f * drawn_2;
        float _S612 = 1.0f - gathered_0;
        float _S613 = gathered_0 * (OceanFoamDetailVariance_0() / 0.076303452253341675f);
        patches_0 = float2(sqrt(_S612) * detail_1.x + sqrt(_S613) * sum_2, _S612 * detail_1.y + _S613 * faded_4 * 0.21570000052452087f * 0.21570000052452087f);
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
    float _S614 = all_0 * densest_0;
    float _S615 = clamp(share_10 / _S614, 1.0f, 2.0f);
    float _S616 = look_1.x * (0.5f + 3.0f * drawn_2 * (1.0f - saturate(share_10 / _S614)));
    float2 cells_0 = _S608 / 0.69999998807907104f;
    float _S617 = look_1.y * lerp(0.80000001192092896f, 0.30000001192092896f, drawn_2);
    float _S618 = 0.60000002384185791f * detail_1.x;
    float noise_0 = abs(OceanFoamNoise_0(cells_0 + _S617 * OceanFoamNoise_0(cells_0, 16U, 0.80000001192092896f, timeSteps_3, timeRest_3), 40U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S618);
    float halfWidth_0 = 0.5f * widths_0[0U] * 1.3142857551574707f * _S615;
    float _S619 = _S616 * _S616;
    float _S620 = 0.25f * footprint_1 * footprint_1;
    float _S621 = max(sqrt(_S619 * halfWidth_0 * halfWidth_0 + _S620 * 1.3142857551574707f * 1.3142857551574707f), 9.99999997475242708e-07f);
    float _S622 = 4.0f * footprint_1;
    float2 cells_1 = _S608 / 0.25f;
    float noise_1 = abs(OceanFoamNoise_0(cells_1 + _S617 * OceanFoamNoise_0(cells_1, 17U, 0.80000001192092896f, timeSteps_3, timeRest_3), 41U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S618);
    float halfWidth_1 = 0.5f * widths_0[1U] * 3.6800000667572021f * _S615;
    float _S623 = max(sqrt(_S619 * halfWidth_1 * halfWidth_1 + _S620 * 3.6800000667572021f * 3.6800000667572021f), 9.99999997475242708e-07f);
    return patch_0 * (1.0f - (1.0f - saturate(lerp(threads_0[0U] * _S615, OceanNormalCdf_0((halfWidth_0 - noise_0) / _S621) - OceanNormalCdf_0((- halfWidth_0 - noise_0) / _S621), saturate(2.0f - _S622 / 0.69999998807907104f)))) * (1.0f - saturate(lerp(threads_0[1U] * _S615, OceanNormalCdf_0((halfWidth_1 - noise_1) / _S623) - OceanNormalCdf_0((- halfWidth_1 - noise_1) / _S623), saturate(2.0f - _S622 / 0.25f)))));
}

float OceanFoam_0(float2 place_5, float2 wind_1, float scale_4, float dense_0, float lace_0, float streaks_0, float2 look_2, float footprint_2, uint timeSteps_4, float timeRest_4)
{
    bool _S624;
    if(dense_0 <= 0.0f)
    {
        _S624 = lace_0 <= 0.0f;
    }
    else
    {
        _S624 = false;
    }
    if(_S624)
    {
        _S624 = streaks_0 <= 0.0f;
    }
    else
    {
        _S624 = false;
    }
    if(_S624)
    {
        return 0.0f;
    }
    float2 at_11 = float2(dot(place_5, wind_1) / 1.5f, wind_1.x * place_5.y - wind_1.y * place_5.x) / scale_4;
    float _S625 = footprint_2 / scale_4;
    float2 detail_2 = OceanFoamDetail_0(at_11, _S625);
    float bare_0 = (1.0f - OceanFoamDissolve_0(dense_0, detail_2)) * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, lace_0, look_2, _S625, 0.0f, timeSteps_4, timeRest_4));
    float bare_1;
    if(streaks_0 > 0.0f)
    {
        bare_1 = bare_0 * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, streaks_0, look_2, _S625, 1.0f, timeSteps_4, timeRest_4));
    }
    else
    {
        bare_1 = bare_0;
    }
    return 1.0f - bare_1;
}

struct OceanPixel_0
{
    float3 normal_22;
    float roughness_8;
    float anisotropy_1;
    float2 along_4;
    float foam_0;
    float bubbles_0;
    float3 up_0;
    float wide_0;
};

bool OceanBreaks_0(uint _S626, int _S627, uint _S628)
{
    StructuredBuffer<OceanData_0 > _S629 = gSetModelInstances_gOceanData_0[_S626];
    bool _S630;
    if(_S628 < 3U)
    {
        _S630 = (_S629[_S627].waves_0.bandLow_0[_S628]) < (_S629[_S627].whitecapWaveNumber_0);
    }
    else
    {
        _S630 = false;
    }
    return _S630;
}

uint OceanWhitecapCut_0(uint _S631, int _S632)
{
    StructuredBuffer<OceanData_0 > _S633 = gSetModelInstances_gOceanData_0[_S631];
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
        bool _S634;
        if(OceanBreaks_0(_S631, _S632, cascade_3))
        {
            _S634 = (_S633[_S632].whitecapWaveNumber_0) < (_S633[_S632].waves_0.bandHigh_0[cascade_3]);
        }
        else
        {
            _S634 = false;
        }
        if(_S634)
        {
            return cascade_3;
        }
        cascade_3 = cascade_3 + 1U;
    }
    return 4U;
}

OceanPixel_0 OceanPixelAt_0(float2 place_6)
{
    float4 _S635;
    float2 _S636;
    float2 _S637;
    float2 _S638;
    float2 _S639;
    float2 _S640;
    float _S641;
    float4 _S642;
    float2 raggedTexels_0;
    float3 _S643;
    float2 shorter_0;
    bool _S644;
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
    float _S645;
    float _S646;
    float _S647;
    float _S648;
    float _S649;
    float3 _S650;
    float _S651;
    float _S652;
    float _S653;
    float _S654;
    float _S655;
    float3 _S656;
    float _S657;
    float _S658;
    float _S659;
    float _S660;
    float _S661;
    float3 _S662;
    float _S663;
    float _S664;
    float _S665;
    float _S666;
    float _S667;
    uint frameIndex_4 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S668 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float4 derivatives_1 = FirstTexCoordDerivatives_0(place_6) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0)));
    float4 _S669 = (float4)0.0f;
    OceanWaves_0 _S670 = _S668[int(0)].waves_0;
    float2 wind_2 = _S668[int(0)].waves_0.wind_0.xy;
    float4 _S671 = _S668[int(0)].surface_0;
    float _S672 = _S668[int(0)].surface_0.z;
    float _S673 = _S668[int(0)].surface_0.w;
    float _S674 = wind_2.x;
    float _S675 = wind_2.y;
    float3 _S676 = 0.5f * _S672 * (1.0f - _S673) * float3(1.0f, 1.0f, 0.0f) + _S672 * _S673 * float3(_S674 * _S674, _S675 * _S675, _S674 * _S675);
    float2 _S677 = (float2)0.0f;
    float _S678 = max(OceanFoamDrawn_0(_S668[int(0)].waves_0.wind_0.z), _S668[int(0)].foamTrailStreaks_0);
    float2 raggedTexels_1 = OceanFoamRagged_0(place_6);
    uint _S679 = 126U + _S668[int(0)].parity_0 * 4U;
    uint _S680 = OceanWhitecapCut_0(gPushConstants_0.frameIndex_0, int(0));
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S635 = _S670.cascadeSizes_0;
                float2 _S681 = place_6 / _S670.cascadeSizes_0[0U];
                float2 _S682 = derivatives_1.xy;
                _S636 = _S682;
                float2 dx_1 = _S682 / _S670.cascadeSizes_0[0U];
                float2 _S683 = derivatives_1.zw;
                _S637 = _S683;
                float2 dy_1 = _S683 / _S670.cascadeSizes_0[0U];
                float wide_1 = sqrt(max(dot(dx_1, dx_1), dot(dy_1, dy_1))) * 256.0f;
                float _S684 = saturate(wide_1 - 1.0f);
                float _S685 = saturate(2.0f - 2.0f * wide_1);
                OceanTiles_0 _S686 = OceanTilesAt_0(place_6, 0U, _S670.cascadeSizes_0[0U]);
                bool _S687 = OceanBreaks_0(frameIndex_4, int(0), 0U);
                float2 alongStill_0 = wind_2 * 0.0078125f;
                _S638 = alongStill_0;
                float2 _S688 = float2(- _S675, _S674);
                _S639 = _S688;
                float2 acrossStill_0 = _S688 / 256.0f;
                float longer_0 = 1.0f + 5.0f * _S678;
                float2 _S689 = alongStill_0 * longer_0;
                _S640 = _S689;
                float _S690 = sqrt(longer_0);
                _S641 = _S690;
                float2 _S691 = acrossStill_0 / _S690;
                float4 _S692 = _S668[int(0)].breakingSpeeds_0;
                _S642 = _S668[int(0)].breakingSpeeds_0;
                float2 _S693 = wind_2 * (0.62831854820251465f * _S668[int(0)].breakingSpeeds_0[0U] * _S668[int(0)].breakingSpeeds_0[0U] / (9.8100004196166992f * _S670.cascadeSizes_0[0U]));
                if(_S687)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S670.cascadeSizes_0[0U] / 256.0f, 0U) - wind_2 * (_S668[int(0)].breakLead_0 * _S692[0U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S694 = dx_1 * max(1.0f, 0.00390625f / max(length(dx_1), 9.999999960041972e-13f));
                float2 _S695 = dy_1 * max(1.0f, 0.00390625f / max(length(dy_1), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S643 = _S686.weights_0;
                            if((_S686.weights_0[0U]) <= 0.0f)
                            {
                                slopes_3 = _S669;
                                dxz_3 = 0.0f;
                                covariance_2 = _S676;
                                slopesAcross_0 = _S669;
                                shorter_0 = _S677;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            float2 _S696 = _S681 + _S686.offsets_0[0U];
                            OceanPixelCopy_0 copy_1 = OceanPixelCopyAt_0(_S679, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S696, dx_1, dy_1, _S684, _S685);
                            float4 _S697 = _S686.weights_0[0U] * copy_1.slopes_0;
                            float tileDxz_0;
                            float4 _S698 = OceanTileSlopes_0(copy_1.displacement_0.xyz, float2(_S686.gradientsX_0[0U], _S686.gradientsZ_0[0U]), tileDxz_0);
                            float4 _S699 = _S697 + _S698;
                            float _S700 = _S686.weights_0[0U] * copy_1.dxz_0 + tileDxz_0;
                            float _S701 = _S686.weights_0[0U] * _S686.weights_0[0U];
                            float3 covariance_3 = _S676 + _S701 * copy_1.covariance_0;
                            float4 _S702 = _S686.weights_0[0U] * copy_1.across_3;
                            if(!_S687)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 0U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_0 = float2(copy_1.slopes_0.z + copy_1.slopes_0.w, copy_1.displacement_0.w);
                                if(_S687)
                                {
                                    float4 longer_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S696, dx_1, dy_1);
                                    float _S703 = longer_1.x + longer_1.y;
                                    float2 _S704 = divergence_0 - float2(_S703, longer_1.w);
                                    divergence_0 = _S704;
                                    divergence_0[int(1)] = divergence_0[int(1)] - 2.0f * _S703 * _S704.x;
                                }
                                shorter_0 = float2(_S686.weights_0[0U] * divergence_0.x, _S701 * max(divergence_0.y - divergence_0.x * divergence_0.x, 0.0f));
                            }
                            else
                            {
                                shorter_0 = _S677;
                            }
                            if(_S687)
                            {
                                float2 at_12 = raggedTexels_0 / _S670.cascadeSizes_0[0U] + _S686.offsets_0[0U];
                                bool _S705 = 0U == _S680;
                                if(_S705)
                                {
                                    slopes_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695);
                                }
                                else
                                {
                                    slopes_3 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695).w, gSetGlobalTextures_gTextures_0[_S679].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695).w);
                                }
                                float divergence_1 = slopes_3.x + slopes_3.y;
                                float _S706 = max(slopes_3.w - divergence_1 * divergence_1, 0.0f);
                                float _S707 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_0 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(slopes_3.xyz), _S706);
                                if(_S705)
                                {
                                    covariance_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12 + _S693, _S694, _S695).xyz;
                                }
                                else
                                {
                                    float2 _S708 = at_12 + _S693;
                                    covariance_2 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S708, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S708, _S694, _S695).w);
                                }
                                float front_0 = whitecap_0 * (1.0f - OceanWhitecaps_0(_S707, OceanJacobian_0(covariance_2), _S706));
                                float4 plain_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1, dy_1);
                                float fresh_0 = plain_0.z;
                                float2 spread_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S689 * 2.0f, dy_1 + _S691 * 2.0f).xy;
                                float old_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S689 * 6.0f, dy_1 + _S691 * 6.0f).w;
                                float _S709 = plain_0.x - fresh_0;
                                float _S710 = 1.0f - _S678;
                                float wake_0 = fresh_0 + _S709 * _S710;
                                float _S711 = _S701 * (1.0f - (1.0f - (front_0 + 0.69999998807907104f * (whitecap_0 - front_0))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_0));
                                float _S712 = spread_1.y;
                                float _S713 = _S701 * saturate(0.30000001192092896f * wake_0 + _S710 * (_S712 + old_0));
                                float _S714 = _S701 * saturate(_S678 * (_S709 + _S712 + old_0));
                                float _S715 = _S701 * max(whitecap_0, fresh_0);
                                float _S716 = spread_1.x;
                                if(_S678 > 0.0f)
                                {
                                    dxz_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    dxz_3 = _S716;
                                }
                                float _S717 = _S701 * max(whitecap_0 * whitecap_0, dxz_3 * dxz_3);
                                dxz_3 = _S711;
                                dense_1 = _S713;
                                lace_1 = _S714;
                                streaks_1 = _S715;
                                newest_0 = _S717;
                            }
                            else
                            {
                                dxz_3 = 0.0f;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                            }
                            float _S718 = dxz_3;
                            float _S719 = dense_1;
                            float _S720 = lace_1;
                            float _S721 = streaks_1;
                            float _S722 = newest_0;
                            slopes_3 = _S699;
                            dxz_3 = _S700;
                            covariance_2 = covariance_3;
                            slopesAcross_0 = _S702;
                            dense_1 = _S718;
                            lace_1 = _S719;
                            streaks_1 = _S720;
                            newest_0 = _S721;
                            bubbles_1 = _S722;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S723 = _S643;
                            if((_S643[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S724 = _S681 + _S686.offsets_0[1U];
                            OceanPixelCopy_0 copy_2 = OceanPixelCopyAt_0(_S679, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S724, dx_1, dy_1, _S684, _S685);
                            float4 _S725 = _S723[1U] * copy_2.slopes_0;
                            float tileDxz_1;
                            float4 _S726 = OceanTileSlopes_0(copy_2.displacement_0.xyz, float2(_S686.gradientsX_0[1U], _S686.gradientsZ_0[1U]), tileDxz_1);
                            float4 slopes_4 = slopes_3 + (_S725 + _S726);
                            float dxz_4 = dxz_3 + (_S723[1U] * copy_2.dxz_0 + tileDxz_1);
                            float _S727 = _S723[1U] * _S723[1U];
                            float3 covariance_4 = covariance_2 + _S727 * copy_2.covariance_0;
                            float4 slopesAcross_1 = slopesAcross_0 + _S723[1U] * copy_2.across_3;
                            if(!_S687)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 0U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_2 = float2(copy_2.slopes_0.z + copy_2.slopes_0.w, copy_2.displacement_0.w);
                                if(_S687)
                                {
                                    float4 longer_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S724, dx_1, dy_1);
                                    float _S728 = longer_2.x + longer_2.y;
                                    float2 _S729 = divergence_2 - float2(_S728, longer_2.w);
                                    divergence_2 = _S729;
                                    divergence_2[int(1)] = divergence_2[int(1)] - 2.0f * _S728 * _S729.x;
                                }
                                shorter_0 = shorter_0 + float2(_S723[1U] * divergence_2.x, _S727 * max(divergence_2.y - divergence_2.x * divergence_2.x, 0.0f));
                            }
                            if(_S687)
                            {
                                float2 at_13 = raggedTexels_0 / _S670.cascadeSizes_0[0U] + _S686.offsets_0[1U];
                                bool _S730 = 0U == _S680;
                                if(_S730)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695).w, gSetGlobalTextures_gTextures_0[_S679].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695).w);
                                }
                                float divergence_3 = blurred_0.x + blurred_0.y;
                                float _S731 = max(blurred_0.w - divergence_3 * divergence_3, 0.0f);
                                float _S732 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_1 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S731);
                                if(_S730)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13 + _S693, _S694, _S695).xyz;
                                }
                                else
                                {
                                    float2 _S733 = at_13 + _S693;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S733, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S733, _S694, _S695).w);
                                }
                                float front_1 = whitecap_1 * (1.0f - OceanWhitecaps_0(_S732, OceanJacobian_0(beyond_1), _S731));
                                float4 plain_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1, dy_1);
                                float fresh_1 = plain_1.z;
                                float2 spread_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S689 * 2.0f, dy_1 + _S691 * 2.0f).xy;
                                float old_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S689 * 6.0f, dy_1 + _S691 * 6.0f).w;
                                float _S734 = plain_1.x - fresh_1;
                                float _S735 = 1.0f - _S678;
                                float wake_1 = fresh_1 + _S734 * _S735;
                                float dense_2 = dense_1 + _S727 * (1.0f - (1.0f - (front_1 + 0.69999998807907104f * (whitecap_1 - front_1))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_1));
                                float _S736 = spread_2.y;
                                float lace_2 = lace_1 + _S727 * saturate(0.30000001192092896f * wake_1 + _S735 * (_S736 + old_1));
                                float streaks_2 = streaks_1 + _S727 * saturate(_S678 * (_S734 + _S736 + old_1));
                                float newest_1 = newest_0 + _S727 * max(whitecap_1, fresh_1);
                                float _S737 = spread_2.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S737;
                                }
                                float bubbles_2 = bubbles_1 + _S727 * max(whitecap_1 * whitecap_1, under_3 * under_3);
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
                            float3 _S738 = _S643;
                            if((_S643[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S739 = _S681 + _S686.offsets_0[2U];
                            OceanPixelCopy_0 copy_3 = OceanPixelCopyAt_0(_S679, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S739, dx_1, dy_1, _S684, _S685);
                            float4 _S740 = _S738[2U] * copy_3.slopes_0;
                            float tileDxz_2;
                            float4 _S741 = OceanTileSlopes_0(copy_3.displacement_0.xyz, float2(_S686.gradientsX_0[2U], _S686.gradientsZ_0[2U]), tileDxz_2);
                            float4 slopes_5 = slopes_3 + (_S740 + _S741);
                            float dxz_5 = dxz_3 + (_S738[2U] * copy_3.dxz_0 + tileDxz_2);
                            float _S742 = _S738[2U] * _S738[2U];
                            float3 covariance_5 = covariance_2 + _S742 * copy_3.covariance_0;
                            float4 slopesAcross_2 = slopesAcross_0 + _S738[2U] * copy_3.across_3;
                            if(!_S687)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 0U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_4 = float2(copy_3.slopes_0.z + copy_3.slopes_0.w, copy_3.displacement_0.w);
                                if(_S687)
                                {
                                    float4 longer_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S739, dx_1, dy_1);
                                    float _S743 = longer_3.x + longer_3.y;
                                    float2 _S744 = divergence_4 - float2(_S743, longer_3.w);
                                    divergence_4 = _S744;
                                    divergence_4[int(1)] = divergence_4[int(1)] - 2.0f * _S743 * _S744.x;
                                }
                                shorter_0 = shorter_0 + float2(_S738[2U] * divergence_4.x, _S742 * max(divergence_4.y - divergence_4.x * divergence_4.x, 0.0f));
                            }
                            if(_S687)
                            {
                                float2 at_14 = raggedTexels_0 / _S670.cascadeSizes_0[0U] + _S686.offsets_0[2U];
                                bool _S745 = 0U == _S680;
                                if(_S745)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695).w, gSetGlobalTextures_gTextures_0[_S679].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695).w);
                                }
                                float divergence_5 = blurred_0.x + blurred_0.y;
                                float _S746 = max(blurred_0.w - divergence_5 * divergence_5, 0.0f);
                                float _S747 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_2 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S746);
                                if(_S745)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14 + _S693, _S694, _S695).xyz;
                                }
                                else
                                {
                                    float2 _S748 = at_14 + _S693;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S748, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S748, _S694, _S695).w);
                                }
                                float front_2 = whitecap_2 * (1.0f - OceanWhitecaps_0(_S747, OceanJacobian_0(beyond_1), _S746));
                                float4 plain_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1, dy_1);
                                float fresh_2 = plain_2.z;
                                float2 spread_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S689 * 2.0f, dy_1 + _S691 * 2.0f).xy;
                                float old_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S689 * 6.0f, dy_1 + _S691 * 6.0f).w;
                                float _S749 = plain_2.x - fresh_2;
                                float _S750 = 1.0f - _S678;
                                float wake_2 = fresh_2 + _S749 * _S750;
                                float dense_3 = dense_1 + _S742 * (1.0f - (1.0f - (front_2 + 0.69999998807907104f * (whitecap_2 - front_2))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_2));
                                float _S751 = spread_3.y;
                                float lace_3 = lace_1 + _S742 * saturate(0.30000001192092896f * wake_2 + _S750 * (_S751 + old_2));
                                float streaks_3 = streaks_1 + _S742 * saturate(_S678 * (_S749 + _S751 + old_2));
                                float newest_2 = newest_0 + _S742 * max(whitecap_2, fresh_2);
                                float _S752 = spread_3.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S752;
                                }
                                float bubbles_3 = bubbles_1 + _S742 * max(whitecap_2 * whitecap_2, under_3 * under_3);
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
                _S645 = 1.0f - dense_1;
                _S646 = 1.0f - lace_1;
                _S647 = 1.0f - streaks_1;
                _S648 = 1.0f - newest_0;
                _S649 = 1.0f - bubbles_1;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S753 = _S635;
                float2 _S754 = place_6 / _S635[1U];
                float2 dx_2 = _S636 / _S635[1U];
                float2 dy_2 = _S637 / _S635[1U];
                float wide_2 = sqrt(max(dot(dx_2, dx_2), dot(dy_2, dy_2))) * 256.0f;
                float _S755 = saturate(wide_2 - 1.0f);
                float _S756 = saturate(2.0f - 2.0f * wide_2);
                OceanTiles_0 _S757 = OceanTilesAt_0(place_6, 1U, _S635[1U]);
                bool _S758 = OceanBreaks_0(frameIndex_4, int(0), 1U);
                float2 acrossStill_1 = _S639 / 256.0f;
                float2 _S759 = acrossStill_1 / _S641;
                float4 _S760 = _S642;
                float2 _S761 = wind_2 * (0.62831854820251465f * _S642[1U] * _S642[1U] / (9.8100004196166992f * _S635[1U]));
                if(_S758)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S753[1U] / 256.0f, 1U) - wind_2 * (_S668[int(0)].breakLead_0 * _S760[1U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S762 = dx_2 * max(1.0f, 0.00390625f / max(length(dx_2), 9.999999960041972e-13f));
                float2 _S763 = dy_2 * max(1.0f, 0.00390625f / max(length(dy_2), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S650 = _S757.weights_0;
                            if((_S757.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S764 = _S679 + 1U;
                            float2 _S765 = _S754 + _S757.offsets_0[0U];
                            OceanPixelCopy_0 copy_4 = OceanPixelCopyAt_0(_S764, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S765, dx_2, dy_2, _S755, _S756);
                            float4 _S766 = _S757.weights_0[0U] * copy_4.slopes_0;
                            float tileDxz_3;
                            float4 _S767 = OceanTileSlopes_0(copy_4.displacement_0.xyz, float2(_S757.gradientsX_0[0U], _S757.gradientsZ_0[0U]), tileDxz_3);
                            float4 slopes_6 = slopes_3 + (_S766 + _S767);
                            float dxz_6 = dxz_3 + (_S757.weights_0[0U] * copy_4.dxz_0 + tileDxz_3);
                            float _S768 = _S757.weights_0[0U] * _S757.weights_0[0U];
                            float3 covariance_6 = covariance_2 + _S768 * copy_4.covariance_0;
                            float4 slopesAcross_3 = slopesAcross_0 + _S757.weights_0[0U] * copy_4.across_3;
                            if(!_S758)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 1U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_6 = float2(copy_4.slopes_0.z + copy_4.slopes_0.w, copy_4.displacement_0.w);
                                if(_S758)
                                {
                                    float4 longer_4 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S765, dx_2, dy_2);
                                    float _S769 = longer_4.x + longer_4.y;
                                    float2 _S770 = divergence_6 - float2(_S769, longer_4.w);
                                    divergence_6 = _S770;
                                    divergence_6[int(1)] = divergence_6[int(1)] - 2.0f * _S769 * _S770.x;
                                }
                                shorter_0 = shorter_0 + float2(_S757.weights_0[0U] * divergence_6.x, _S768 * max(divergence_6.y - divergence_6.x * divergence_6.x, 0.0f));
                            }
                            if(_S758)
                            {
                                float2 at_15 = raggedTexels_0 / _S753[1U] + _S757.offsets_0[0U];
                                bool _S771 = 1U == _S680;
                                if(_S771)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763).w, gSetGlobalTextures_gTextures_0[_S764].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763).w);
                                }
                                float divergence_7 = blurred_0.x + blurred_0.y;
                                float _S772 = max(blurred_0.w - divergence_7 * divergence_7, 0.0f);
                                float _S773 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_3 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S772);
                                if(_S771)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15 + _S761, _S762, _S763).xyz;
                                }
                                else
                                {
                                    float2 _S774 = at_15 + _S761;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S774, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S774, _S762, _S763).w);
                                }
                                float front_3 = whitecap_3 * (1.0f - OceanWhitecaps_0(_S773, OceanJacobian_0(beyond_1), _S772));
                                float4 plain_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2, dy_2);
                                float fresh_3 = plain_3.z;
                                float2 spread_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S640 * 2.0f, dy_2 + _S759 * 2.0f).xy;
                                float old_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S640 * 6.0f, dy_2 + _S759 * 6.0f).w;
                                float _S775 = plain_3.x - fresh_3;
                                float _S776 = 1.0f - _S678;
                                float wake_3 = fresh_3 + _S775 * _S776;
                                float _S777 = _S768 * (1.0f - (1.0f - (front_3 + 0.69999998807907104f * (whitecap_3 - front_3))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_3));
                                float _S778 = spread_4.y;
                                float _S779 = _S768 * saturate(0.30000001192092896f * wake_3 + _S776 * (_S778 + old_3));
                                float _S780 = _S768 * saturate(_S678 * (_S775 + _S778 + old_3));
                                float _S781 = _S768 * max(whitecap_3, fresh_3);
                                float _S782 = spread_4.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S638 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S782;
                                }
                                float _S783 = _S768 * max(whitecap_3 * whitecap_3, under_3 * under_3);
                                dense_1 = _S777;
                                lace_1 = _S779;
                                streaks_1 = _S780;
                                newest_0 = _S781;
                                bubbles_1 = _S783;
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
                            float3 _S784 = _S650;
                            if((_S650[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S785 = _S679 + 1U;
                            float2 _S786 = _S754 + _S757.offsets_0[1U];
                            OceanPixelCopy_0 copy_5 = OceanPixelCopyAt_0(_S785, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S786, dx_2, dy_2, _S755, _S756);
                            float4 _S787 = _S784[1U] * copy_5.slopes_0;
                            float tileDxz_4;
                            float4 _S788 = OceanTileSlopes_0(copy_5.displacement_0.xyz, float2(_S757.gradientsX_0[1U], _S757.gradientsZ_0[1U]), tileDxz_4);
                            float4 slopes_7 = slopes_3 + (_S787 + _S788);
                            float dxz_7 = dxz_3 + (_S784[1U] * copy_5.dxz_0 + tileDxz_4);
                            float _S789 = _S784[1U] * _S784[1U];
                            float3 covariance_7 = covariance_2 + _S789 * copy_5.covariance_0;
                            float4 slopesAcross_4 = slopesAcross_0 + _S784[1U] * copy_5.across_3;
                            if(!_S758)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 1U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_8 = float2(copy_5.slopes_0.z + copy_5.slopes_0.w, copy_5.displacement_0.w);
                                if(_S758)
                                {
                                    float4 longer_5 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S786, dx_2, dy_2);
                                    float _S790 = longer_5.x + longer_5.y;
                                    float2 _S791 = divergence_8 - float2(_S790, longer_5.w);
                                    divergence_8 = _S791;
                                    divergence_8[int(1)] = divergence_8[int(1)] - 2.0f * _S790 * _S791.x;
                                }
                                shorter_0 = shorter_0 + float2(_S784[1U] * divergence_8.x, _S789 * max(divergence_8.y - divergence_8.x * divergence_8.x, 0.0f));
                            }
                            if(_S758)
                            {
                                float2 at_16 = raggedTexels_0 / _S753[1U] + _S757.offsets_0[1U];
                                bool _S792 = 1U == _S680;
                                if(_S792)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763).w, gSetGlobalTextures_gTextures_0[_S785].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763).w);
                                }
                                float divergence_9 = blurred_0.x + blurred_0.y;
                                float _S793 = max(blurred_0.w - divergence_9 * divergence_9, 0.0f);
                                float _S794 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_4 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S793);
                                if(_S792)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16 + _S761, _S762, _S763).xyz;
                                }
                                else
                                {
                                    float2 _S795 = at_16 + _S761;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S795, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S795, _S762, _S763).w);
                                }
                                float front_4 = whitecap_4 * (1.0f - OceanWhitecaps_0(_S794, OceanJacobian_0(beyond_1), _S793));
                                float4 plain_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2, dy_2);
                                float fresh_4 = plain_4.z;
                                float2 spread_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S640 * 2.0f, dy_2 + _S759 * 2.0f).xy;
                                float old_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S640 * 6.0f, dy_2 + _S759 * 6.0f).w;
                                float _S796 = plain_4.x - fresh_4;
                                float _S797 = 1.0f - _S678;
                                float wake_4 = fresh_4 + _S796 * _S797;
                                float dense_4 = dense_1 + _S789 * (1.0f - (1.0f - (front_4 + 0.69999998807907104f * (whitecap_4 - front_4))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_4));
                                float _S798 = spread_5.y;
                                float lace_4 = lace_1 + _S789 * saturate(0.30000001192092896f * wake_4 + _S797 * (_S798 + old_4));
                                float streaks_4 = streaks_1 + _S789 * saturate(_S678 * (_S796 + _S798 + old_4));
                                float newest_3 = newest_0 + _S789 * max(whitecap_4, fresh_4);
                                float _S799 = spread_5.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S638 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S799;
                                }
                                float bubbles_4 = bubbles_1 + _S789 * max(whitecap_4 * whitecap_4, under_3 * under_3);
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
                            float3 _S800 = _S650;
                            if((_S650[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S801 = _S679 + 1U;
                            float2 _S802 = _S754 + _S757.offsets_0[2U];
                            OceanPixelCopy_0 copy_6 = OceanPixelCopyAt_0(_S801, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S802, dx_2, dy_2, _S755, _S756);
                            float4 _S803 = _S800[2U] * copy_6.slopes_0;
                            float tileDxz_5;
                            float4 _S804 = OceanTileSlopes_0(copy_6.displacement_0.xyz, float2(_S757.gradientsX_0[2U], _S757.gradientsZ_0[2U]), tileDxz_5);
                            float4 slopes_8 = slopes_3 + (_S803 + _S804);
                            float dxz_8 = dxz_3 + (_S800[2U] * copy_6.dxz_0 + tileDxz_5);
                            float _S805 = _S800[2U] * _S800[2U];
                            float3 covariance_8 = covariance_2 + _S805 * copy_6.covariance_0;
                            float4 slopesAcross_5 = slopesAcross_0 + _S800[2U] * copy_6.across_3;
                            if(!_S758)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 1U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_10 = float2(copy_6.slopes_0.z + copy_6.slopes_0.w, copy_6.displacement_0.w);
                                if(_S758)
                                {
                                    float4 longer_6 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S802, dx_2, dy_2);
                                    float _S806 = longer_6.x + longer_6.y;
                                    float2 _S807 = divergence_10 - float2(_S806, longer_6.w);
                                    divergence_10 = _S807;
                                    divergence_10[int(1)] = divergence_10[int(1)] - 2.0f * _S806 * _S807.x;
                                }
                                shorter_0 = shorter_0 + float2(_S800[2U] * divergence_10.x, _S805 * max(divergence_10.y - divergence_10.x * divergence_10.x, 0.0f));
                            }
                            if(_S758)
                            {
                                float2 at_17 = raggedTexels_0 / _S753[1U] + _S757.offsets_0[2U];
                                bool _S808 = 1U == _S680;
                                if(_S808)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763).w, gSetGlobalTextures_gTextures_0[_S801].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763).w);
                                }
                                float divergence_11 = blurred_0.x + blurred_0.y;
                                float _S809 = max(blurred_0.w - divergence_11 * divergence_11, 0.0f);
                                float _S810 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_5 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S809);
                                if(_S808)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17 + _S761, _S762, _S763).xyz;
                                }
                                else
                                {
                                    float2 _S811 = at_17 + _S761;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S811, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S811, _S762, _S763).w);
                                }
                                float front_5 = whitecap_5 * (1.0f - OceanWhitecaps_0(_S810, OceanJacobian_0(beyond_1), _S809));
                                float4 plain_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2, dy_2);
                                float fresh_5 = plain_5.z;
                                float2 spread_6 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S640 * 2.0f, dy_2 + _S759 * 2.0f).xy;
                                float old_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S640 * 6.0f, dy_2 + _S759 * 6.0f).w;
                                float _S812 = plain_5.x - fresh_5;
                                float _S813 = 1.0f - _S678;
                                float wake_5 = fresh_5 + _S812 * _S813;
                                float dense_5 = dense_1 + _S805 * (1.0f - (1.0f - (front_5 + 0.69999998807907104f * (whitecap_5 - front_5))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_5));
                                float _S814 = spread_6.y;
                                float lace_5 = lace_1 + _S805 * saturate(0.30000001192092896f * wake_5 + _S813 * (_S814 + old_5));
                                float streaks_5 = streaks_1 + _S805 * saturate(_S678 * (_S812 + _S814 + old_5));
                                float newest_4 = newest_0 + _S805 * max(whitecap_5, fresh_5);
                                float _S815 = spread_6.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S638 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S815;
                                }
                                float bubbles_5 = bubbles_1 + _S805 * max(whitecap_5 * whitecap_5, under_3 * under_3);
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
                _S651 = _S645 * (1.0f - dense_1);
                _S652 = _S646 * (1.0f - lace_1);
                _S653 = _S647 * (1.0f - streaks_1);
                _S654 = _S648 * (1.0f - newest_0);
                _S655 = _S649 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S816 = _S635;
                float2 _S817 = place_6 / _S635[2U];
                float2 dx_3 = _S636 / _S635[2U];
                float2 dy_3 = _S637 / _S635[2U];
                float wide_3 = sqrt(max(dot(dx_3, dx_3), dot(dy_3, dy_3))) * 256.0f;
                float _S818 = saturate(wide_3 - 1.0f);
                float _S819 = saturate(2.0f - 2.0f * wide_3);
                OceanTiles_0 _S820 = OceanTilesAt_0(place_6, 2U, _S635[2U]);
                bool _S821 = OceanBreaks_0(frameIndex_4, int(0), 2U);
                float2 acrossStill_2 = _S639 / 256.0f;
                float2 _S822 = acrossStill_2 / _S641;
                float4 _S823 = _S642;
                float2 _S824 = wind_2 * (0.62831854820251465f * _S642[2U] * _S642[2U] / (9.8100004196166992f * _S635[2U]));
                if(_S821)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S816[2U] / 256.0f, 2U) - wind_2 * (_S668[int(0)].breakLead_0 * _S823[2U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S825 = dx_3 * max(1.0f, 0.00390625f / max(length(dx_3), 9.999999960041972e-13f));
                float2 _S826 = dy_3 * max(1.0f, 0.00390625f / max(length(dy_3), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S656 = _S820.weights_0;
                            if((_S820.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S827 = _S679 + 2U;
                            float2 _S828 = _S817 + _S820.offsets_0[0U];
                            OceanPixelCopy_0 copy_7 = OceanPixelCopyAt_0(_S827, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S828, dx_3, dy_3, _S818, _S819);
                            float4 _S829 = _S820.weights_0[0U] * copy_7.slopes_0;
                            float tileDxz_6;
                            float4 _S830 = OceanTileSlopes_0(copy_7.displacement_0.xyz, float2(_S820.gradientsX_0[0U], _S820.gradientsZ_0[0U]), tileDxz_6);
                            float4 slopes_9 = slopes_3 + (_S829 + _S830);
                            float dxz_9 = dxz_3 + (_S820.weights_0[0U] * copy_7.dxz_0 + tileDxz_6);
                            float _S831 = _S820.weights_0[0U] * _S820.weights_0[0U];
                            float3 covariance_9 = covariance_2 + _S831 * copy_7.covariance_0;
                            float4 slopesAcross_6 = slopesAcross_0 + _S820.weights_0[0U] * copy_7.across_3;
                            if(!_S821)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 2U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_12 = float2(copy_7.slopes_0.z + copy_7.slopes_0.w, copy_7.displacement_0.w);
                                if(_S821)
                                {
                                    float4 longer_7 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S828, dx_3, dy_3);
                                    float _S832 = longer_7.x + longer_7.y;
                                    float2 _S833 = divergence_12 - float2(_S832, longer_7.w);
                                    divergence_12 = _S833;
                                    divergence_12[int(1)] = divergence_12[int(1)] - 2.0f * _S832 * _S833.x;
                                }
                                shorter_0 = shorter_0 + float2(_S820.weights_0[0U] * divergence_12.x, _S831 * max(divergence_12.y - divergence_12.x * divergence_12.x, 0.0f));
                            }
                            if(_S821)
                            {
                                float2 at_18 = raggedTexels_0 / _S816[2U] + _S820.offsets_0[0U];
                                bool _S834 = 2U == _S680;
                                if(_S834)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826).w, gSetGlobalTextures_gTextures_0[_S827].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826).w);
                                }
                                float divergence_13 = blurred_0.x + blurred_0.y;
                                float _S835 = max(blurred_0.w - divergence_13 * divergence_13, 0.0f);
                                float _S836 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_6 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S835);
                                if(_S834)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18 + _S824, _S825, _S826).xyz;
                                }
                                else
                                {
                                    float2 _S837 = at_18 + _S824;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S837, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S837, _S825, _S826).w);
                                }
                                float front_6 = whitecap_6 * (1.0f - OceanWhitecaps_0(_S836, OceanJacobian_0(beyond_1), _S835));
                                float4 plain_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3, dy_3);
                                float fresh_6 = plain_6.z;
                                float2 spread_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S640 * 2.0f, dy_3 + _S822 * 2.0f).xy;
                                float old_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S640 * 6.0f, dy_3 + _S822 * 6.0f).w;
                                float _S838 = plain_6.x - fresh_6;
                                float _S839 = 1.0f - _S678;
                                float wake_6 = fresh_6 + _S838 * _S839;
                                float _S840 = _S831 * (1.0f - (1.0f - (front_6 + 0.69999998807907104f * (whitecap_6 - front_6))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_6));
                                float _S841 = spread_7.y;
                                float _S842 = _S831 * saturate(0.30000001192092896f * wake_6 + _S839 * (_S841 + old_6));
                                float _S843 = _S831 * saturate(_S678 * (_S838 + _S841 + old_6));
                                float _S844 = _S831 * max(whitecap_6, fresh_6);
                                float _S845 = spread_7.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S638 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S845;
                                }
                                float _S846 = _S831 * max(whitecap_6 * whitecap_6, under_3 * under_3);
                                dense_1 = _S840;
                                lace_1 = _S842;
                                streaks_1 = _S843;
                                newest_0 = _S844;
                                bubbles_1 = _S846;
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
                            float3 _S847 = _S656;
                            if((_S656[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S848 = _S679 + 2U;
                            float2 _S849 = _S817 + _S820.offsets_0[1U];
                            OceanPixelCopy_0 copy_8 = OceanPixelCopyAt_0(_S848, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S849, dx_3, dy_3, _S818, _S819);
                            float4 _S850 = _S847[1U] * copy_8.slopes_0;
                            float tileDxz_7;
                            float4 _S851 = OceanTileSlopes_0(copy_8.displacement_0.xyz, float2(_S820.gradientsX_0[1U], _S820.gradientsZ_0[1U]), tileDxz_7);
                            float4 slopes_10 = slopes_3 + (_S850 + _S851);
                            float dxz_10 = dxz_3 + (_S847[1U] * copy_8.dxz_0 + tileDxz_7);
                            float _S852 = _S847[1U] * _S847[1U];
                            float3 covariance_10 = covariance_2 + _S852 * copy_8.covariance_0;
                            float4 slopesAcross_7 = slopesAcross_0 + _S847[1U] * copy_8.across_3;
                            if(!_S821)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 2U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_14 = float2(copy_8.slopes_0.z + copy_8.slopes_0.w, copy_8.displacement_0.w);
                                if(_S821)
                                {
                                    float4 longer_8 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S849, dx_3, dy_3);
                                    float _S853 = longer_8.x + longer_8.y;
                                    float2 _S854 = divergence_14 - float2(_S853, longer_8.w);
                                    divergence_14 = _S854;
                                    divergence_14[int(1)] = divergence_14[int(1)] - 2.0f * _S853 * _S854.x;
                                }
                                shorter_0 = shorter_0 + float2(_S847[1U] * divergence_14.x, _S852 * max(divergence_14.y - divergence_14.x * divergence_14.x, 0.0f));
                            }
                            if(_S821)
                            {
                                float2 at_19 = raggedTexels_0 / _S816[2U] + _S820.offsets_0[1U];
                                bool _S855 = 2U == _S680;
                                if(_S855)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826).w, gSetGlobalTextures_gTextures_0[_S848].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826).w);
                                }
                                float divergence_15 = blurred_0.x + blurred_0.y;
                                float _S856 = max(blurred_0.w - divergence_15 * divergence_15, 0.0f);
                                float _S857 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_7 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S856);
                                if(_S855)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19 + _S824, _S825, _S826).xyz;
                                }
                                else
                                {
                                    float2 _S858 = at_19 + _S824;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S858, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S858, _S825, _S826).w);
                                }
                                float front_7 = whitecap_7 * (1.0f - OceanWhitecaps_0(_S857, OceanJacobian_0(beyond_1), _S856));
                                float4 plain_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3, dy_3);
                                float fresh_7 = plain_7.z;
                                float2 spread_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S640 * 2.0f, dy_3 + _S822 * 2.0f).xy;
                                float old_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S640 * 6.0f, dy_3 + _S822 * 6.0f).w;
                                float _S859 = plain_7.x - fresh_7;
                                float _S860 = 1.0f - _S678;
                                float wake_7 = fresh_7 + _S859 * _S860;
                                float dense_6 = dense_1 + _S852 * (1.0f - (1.0f - (front_7 + 0.69999998807907104f * (whitecap_7 - front_7))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_7));
                                float _S861 = spread_8.y;
                                float lace_6 = lace_1 + _S852 * saturate(0.30000001192092896f * wake_7 + _S860 * (_S861 + old_7));
                                float streaks_6 = streaks_1 + _S852 * saturate(_S678 * (_S859 + _S861 + old_7));
                                float newest_5 = newest_0 + _S852 * max(whitecap_7, fresh_7);
                                float _S862 = spread_8.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S638 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S862;
                                }
                                float bubbles_6 = bubbles_1 + _S852 * max(whitecap_7 * whitecap_7, under_3 * under_3);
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
                            float3 _S863 = _S656;
                            if((_S656[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S864 = _S679 + 2U;
                            float2 _S865 = _S817 + _S820.offsets_0[2U];
                            OceanPixelCopy_0 copy_9 = OceanPixelCopyAt_0(_S864, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S865, dx_3, dy_3, _S818, _S819);
                            float4 _S866 = _S863[2U] * copy_9.slopes_0;
                            float tileDxz_8;
                            float4 _S867 = OceanTileSlopes_0(copy_9.displacement_0.xyz, float2(_S820.gradientsX_0[2U], _S820.gradientsZ_0[2U]), tileDxz_8);
                            float4 slopes_11 = slopes_3 + (_S866 + _S867);
                            float dxz_11 = dxz_3 + (_S863[2U] * copy_9.dxz_0 + tileDxz_8);
                            float _S868 = _S863[2U] * _S863[2U];
                            float3 covariance_11 = covariance_2 + _S868 * copy_9.covariance_0;
                            float4 slopesAcross_8 = slopesAcross_0 + _S863[2U] * copy_9.across_3;
                            if(!_S821)
                            {
                                _S644 = true;
                            }
                            else
                            {
                                _S644 = 2U == _S680;
                            }
                            if(_S644)
                            {
                                float2 divergence_16 = float2(copy_9.slopes_0.z + copy_9.slopes_0.w, copy_9.displacement_0.w);
                                if(_S821)
                                {
                                    float4 longer_9 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S865, dx_3, dy_3);
                                    float _S869 = longer_9.x + longer_9.y;
                                    float2 _S870 = divergence_16 - float2(_S869, longer_9.w);
                                    divergence_16 = _S870;
                                    divergence_16[int(1)] = divergence_16[int(1)] - 2.0f * _S869 * _S870.x;
                                }
                                shorter_0 = shorter_0 + float2(_S863[2U] * divergence_16.x, _S868 * max(divergence_16.y - divergence_16.x * divergence_16.x, 0.0f));
                            }
                            if(_S821)
                            {
                                float2 at_20 = raggedTexels_0 / _S816[2U] + _S820.offsets_0[2U];
                                bool _S871 = 2U == _S680;
                                if(_S871)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826).w, gSetGlobalTextures_gTextures_0[_S864].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826).w);
                                }
                                float divergence_17 = blurred_0.x + blurred_0.y;
                                float _S872 = max(blurred_0.w - divergence_17 * divergence_17, 0.0f);
                                float _S873 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_8 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S872);
                                if(_S871)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20 + _S824, _S825, _S826).xyz;
                                }
                                else
                                {
                                    float2 _S874 = at_20 + _S824;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S874, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S874, _S825, _S826).w);
                                }
                                float front_8 = whitecap_8 * (1.0f - OceanWhitecaps_0(_S873, OceanJacobian_0(beyond_1), _S872));
                                float4 plain_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3, dy_3);
                                float fresh_8 = plain_8.z;
                                float2 spread_9 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S640 * 2.0f, dy_3 + _S822 * 2.0f).xy;
                                float old_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S640 * 6.0f, dy_3 + _S822 * 6.0f).w;
                                float _S875 = plain_8.x - fresh_8;
                                float _S876 = 1.0f - _S678;
                                float wake_8 = fresh_8 + _S875 * _S876;
                                float dense_7 = dense_1 + _S868 * (1.0f - (1.0f - (front_8 + 0.69999998807907104f * (whitecap_8 - front_8))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_8));
                                float _S877 = spread_9.y;
                                float lace_7 = lace_1 + _S868 * saturate(0.30000001192092896f * wake_8 + _S876 * (_S877 + old_8));
                                float streaks_7 = streaks_1 + _S868 * saturate(_S678 * (_S875 + _S877 + old_8));
                                float newest_6 = newest_0 + _S868 * max(whitecap_8, fresh_8);
                                float _S878 = spread_9.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S638 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S878;
                                }
                                float bubbles_7 = bubbles_1 + _S868 * max(whitecap_8 * whitecap_8, under_3 * under_3);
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
                _S657 = _S651 * (1.0f - dense_1);
                _S658 = _S652 * (1.0f - lace_1);
                _S659 = _S653 * (1.0f - streaks_1);
                _S660 = _S654 * (1.0f - newest_0);
                _S661 = _S655 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S879 = _S635;
                float2 _S880 = place_6 / _S635[3U];
                float2 dx_4 = _S636 / _S635[3U];
                float2 dy_4 = _S637 / _S635[3U];
                float wide_4 = sqrt(max(dot(dx_4, dx_4), dot(dy_4, dy_4))) * 256.0f;
                float _S881 = saturate(wide_4 - 1.0f);
                float _S882 = saturate(2.0f - 2.0f * wide_4);
                OceanTiles_0 _S883 = OceanTilesAt_0(place_6, 3U, _S635[3U]);
                bool _S884 = OceanBreaks_0(frameIndex_4, int(0), 3U);
                float2 acrossStill_3 = _S639 / 256.0f;
                float2 _S885 = acrossStill_3 / _S641;
                float4 _S886 = _S642;
                float2 _S887 = wind_2 * (0.62831854820251465f * _S642[3U] * _S642[3U] / (9.8100004196166992f * _S635[3U]));
                if(_S884)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S879[3U] / 256.0f, 3U) - wind_2 * (_S668[int(0)].breakLead_0 * _S886[3U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S888 = dx_4 * max(1.0f, 0.00390625f / max(length(dx_4), 9.999999960041972e-13f));
                float2 _S889 = dy_4 * max(1.0f, 0.00390625f / max(length(dy_4), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S662 = _S883.weights_0;
                            if((_S883.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S890 = _S679 + 3U;
                            OceanPixelCopy_0 copy_10 = OceanPixelCopyAt_0(_S890, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S880 + _S883.offsets_0[0U], dx_4, dy_4, _S881, _S882);
                            float4 _S891 = _S883.weights_0[0U] * copy_10.slopes_0;
                            float tileDxz_9;
                            float4 _S892 = OceanTileSlopes_0(copy_10.displacement_0.xyz, float2(_S883.gradientsX_0[0U], _S883.gradientsZ_0[0U]), tileDxz_9);
                            float4 slopes_12 = slopes_3 + (_S891 + _S892);
                            float dxz_12 = dxz_3 + (_S883.weights_0[0U] * copy_10.dxz_0 + tileDxz_9);
                            float _S893 = _S883.weights_0[0U] * _S883.weights_0[0U];
                            float3 covariance_12 = covariance_2 + _S893 * copy_10.covariance_0;
                            float4 slopesAcross_9 = slopesAcross_0 + _S883.weights_0[0U] * copy_10.across_3;
                            if(_S884)
                            {
                                float2 at_21 = raggedTexels_0 / _S879[3U] + _S883.offsets_0[0U];
                                bool _S894 = 3U == _S680;
                                if(_S894)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889).w, gSetGlobalTextures_gTextures_0[_S890].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889).w);
                                }
                                float divergence_18 = blurred_0.x + blurred_0.y;
                                float _S895 = max(blurred_0.w - divergence_18 * divergence_18, 0.0f);
                                float _S896 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_9 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S895);
                                if(_S894)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21 + _S887, _S888, _S889).xyz;
                                }
                                else
                                {
                                    float2 _S897 = at_21 + _S887;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S897, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S897, _S888, _S889).w);
                                }
                                float front_9 = whitecap_9 * (1.0f - OceanWhitecaps_0(_S896, OceanJacobian_0(beyond_1), _S895));
                                float4 plain_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4, dy_4);
                                float fresh_9 = plain_9.z;
                                float2 spread_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S640 * 2.0f, dy_4 + _S885 * 2.0f).xy;
                                float old_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S640 * 6.0f, dy_4 + _S885 * 6.0f).w;
                                float _S898 = plain_9.x - fresh_9;
                                float _S899 = 1.0f - _S678;
                                float wake_9 = fresh_9 + _S898 * _S899;
                                float _S900 = _S893 * (1.0f - (1.0f - (front_9 + 0.69999998807907104f * (whitecap_9 - front_9))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_9));
                                float _S901 = spread_10.y;
                                float _S902 = _S893 * saturate(0.30000001192092896f * wake_9 + _S899 * (_S901 + old_9));
                                float _S903 = _S893 * saturate(_S678 * (_S898 + _S901 + old_9));
                                float _S904 = _S893 * max(whitecap_9, fresh_9);
                                float _S905 = spread_10.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S638 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S905;
                                }
                                float _S906 = _S893 * max(whitecap_9 * whitecap_9, under_3 * under_3);
                                dense_1 = _S900;
                                lace_1 = _S902;
                                streaks_1 = _S903;
                                newest_0 = _S904;
                                bubbles_1 = _S906;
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
                            float3 _S907 = _S662;
                            if((_S662[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S908 = _S679 + 3U;
                            OceanPixelCopy_0 copy_11 = OceanPixelCopyAt_0(_S908, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S880 + _S883.offsets_0[1U], dx_4, dy_4, _S881, _S882);
                            float4 _S909 = _S907[1U] * copy_11.slopes_0;
                            float tileDxz_10;
                            float4 _S910 = OceanTileSlopes_0(copy_11.displacement_0.xyz, float2(_S883.gradientsX_0[1U], _S883.gradientsZ_0[1U]), tileDxz_10);
                            float4 slopes_13 = slopes_3 + (_S909 + _S910);
                            float dxz_13 = dxz_3 + (_S907[1U] * copy_11.dxz_0 + tileDxz_10);
                            float _S911 = _S907[1U] * _S907[1U];
                            float3 covariance_13 = covariance_2 + _S911 * copy_11.covariance_0;
                            float4 slopesAcross_10 = slopesAcross_0 + _S907[1U] * copy_11.across_3;
                            if(_S884)
                            {
                                float2 at_22 = raggedTexels_0 / _S879[3U] + _S883.offsets_0[1U];
                                bool _S912 = 3U == _S680;
                                if(_S912)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889).w, gSetGlobalTextures_gTextures_0[_S908].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889).w);
                                }
                                float divergence_19 = blurred_0.x + blurred_0.y;
                                float _S913 = max(blurred_0.w - divergence_19 * divergence_19, 0.0f);
                                float _S914 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_10 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S913);
                                if(_S912)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22 + _S887, _S888, _S889).xyz;
                                }
                                else
                                {
                                    float2 _S915 = at_22 + _S887;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S915, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S915, _S888, _S889).w);
                                }
                                float front_10 = whitecap_10 * (1.0f - OceanWhitecaps_0(_S914, OceanJacobian_0(beyond_1), _S913));
                                float4 plain_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4, dy_4);
                                float fresh_10 = plain_10.z;
                                float2 spread_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S640 * 2.0f, dy_4 + _S885 * 2.0f).xy;
                                float old_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S640 * 6.0f, dy_4 + _S885 * 6.0f).w;
                                float _S916 = plain_10.x - fresh_10;
                                float _S917 = 1.0f - _S678;
                                float wake_10 = fresh_10 + _S916 * _S917;
                                float dense_8 = dense_1 + _S911 * (1.0f - (1.0f - (front_10 + 0.69999998807907104f * (whitecap_10 - front_10))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_10));
                                float _S918 = spread_11.y;
                                float lace_8 = lace_1 + _S911 * saturate(0.30000001192092896f * wake_10 + _S917 * (_S918 + old_10));
                                float streaks_8 = streaks_1 + _S911 * saturate(_S678 * (_S916 + _S918 + old_10));
                                float newest_7 = newest_0 + _S911 * max(whitecap_10, fresh_10);
                                float _S919 = spread_11.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S638 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S919;
                                }
                                float bubbles_8 = bubbles_1 + _S911 * max(whitecap_10 * whitecap_10, under_3 * under_3);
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
                            float3 _S920 = _S662;
                            if((_S662[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S921 = _S679 + 3U;
                            OceanPixelCopy_0 copy_12 = OceanPixelCopyAt_0(_S921, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S880 + _S883.offsets_0[2U], dx_4, dy_4, _S881, _S882);
                            float4 _S922 = _S920[2U] * copy_12.slopes_0;
                            float tileDxz_11;
                            float4 _S923 = OceanTileSlopes_0(copy_12.displacement_0.xyz, float2(_S883.gradientsX_0[2U], _S883.gradientsZ_0[2U]), tileDxz_11);
                            float4 slopes_14 = slopes_3 + (_S922 + _S923);
                            float dxz_14 = dxz_3 + (_S920[2U] * copy_12.dxz_0 + tileDxz_11);
                            float _S924 = _S920[2U] * _S920[2U];
                            float3 covariance_14 = covariance_2 + _S924 * copy_12.covariance_0;
                            float4 slopesAcross_11 = slopesAcross_0 + _S920[2U] * copy_12.across_3;
                            if(_S884)
                            {
                                float2 at_23 = raggedTexels_0 / _S879[3U] + _S883.offsets_0[2U];
                                bool _S925 = 3U == _S680;
                                if(_S925)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889).w, gSetGlobalTextures_gTextures_0[_S921].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889).w);
                                }
                                float divergence_20 = blurred_0.x + blurred_0.y;
                                float _S926 = max(blurred_0.w - divergence_20 * divergence_20, 0.0f);
                                float _S927 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_11 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S926);
                                if(_S925)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23 + _S887, _S888, _S889).xyz;
                                }
                                else
                                {
                                    float2 _S928 = at_23 + _S887;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S928, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S928, _S888, _S889).w);
                                }
                                float front_11 = whitecap_11 * (1.0f - OceanWhitecaps_0(_S927, OceanJacobian_0(beyond_1), _S926));
                                float4 plain_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4, dy_4);
                                float fresh_11 = plain_11.z;
                                float2 spread_12 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S640 * 2.0f, dy_4 + _S885 * 2.0f).xy;
                                float old_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S640 * 6.0f, dy_4 + _S885 * 6.0f).w;
                                float _S929 = plain_11.x - fresh_11;
                                float _S930 = 1.0f - _S678;
                                float wake_11 = fresh_11 + _S929 * _S930;
                                float dense_9 = dense_1 + _S924 * (1.0f - (1.0f - (front_11 + 0.69999998807907104f * (whitecap_11 - front_11))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_11));
                                float _S931 = spread_12.y;
                                float lace_9 = lace_1 + _S924 * saturate(0.30000001192092896f * wake_11 + _S930 * (_S931 + old_11));
                                float streaks_9 = streaks_1 + _S924 * saturate(_S678 * (_S929 + _S931 + old_11));
                                float newest_8 = newest_0 + _S924 * max(whitecap_11, fresh_11);
                                float _S932 = spread_12.x;
                                if(_S678 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S638 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S932;
                                }
                                float bubbles_9 = bubbles_1 + _S924 * max(whitecap_11 * whitecap_11, under_3 * under_3);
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
                _S663 = _S657 * (1.0f - dense_1);
                _S664 = _S658 * (1.0f - lace_1);
                _S665 = _S659 * (1.0f - streaks_1);
                _S666 = _S660 * (1.0f - newest_0);
                _S667 = _S661 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        break;
    }
    float2 _S933 = slopesAcross_0.xz;
    float2 _S934 = slopesAcross_0.yw;
    float3 covariance_15 = covariance_2 + float3(dot(_S933, _S933), dot(_S934, _S934), slopesAcross_0.x * slopesAcross_0.y + slopesAcross_0.z * slopesAcross_0.w) / 12.0f;
    OceanPixel_0 pixel_5;
    float _S935 = _S671.y;
    pixel_5.normal_22 = OceanSurfaceNormal_0(slopes_3, dxz_3, place_6, _S935);
    float4 lobe_0 = OceanLobe_0(covariance_15);
    pixel_5.roughness_8 = lobe_0.x;
    pixel_5.anisotropy_1 = lobe_0.y;
    pixel_5.along_4 = lobe_0.zw;
    pixel_5.foam_0 = OceanFoam_0(place_6, wind_2, 6.2831854820251465f / (_S668[int(0)].whitecapWaveNumber_0 * 8.8000001907348633f), OceanFoamGathered_0(1.0f - _S663, float3(4.0f * shorter_0.x, 16.0f * float2(shorter_0.y, _S668[int(0)].shorterDivergence_0))), saturate((1.0f - _S664) * _S668[int(0)].foamTrails_0), saturate((1.0f - _S665) * _S666 * _S668[int(0)].foamTrails_0), float2(_S668[int(0)].foamTrailBlur_0, _S668[int(0)].foamTrailCurl_0), max(length(_S636), length(_S637)), _S670.timeSteps_0, _S670.timeRest_0);
    pixel_5.bubbles_0 = 1.0f - _S667;
    pixel_5.up_0 = normalize(float3(place_6.x, _S935, place_6.y));
    pixel_5.wide_0 = sqrt(max(dot(_S636, _S636), dot(_S637, _S637)));
    return pixel_5;
}

float3 NoiseHash_0(int3 p_2)
{
    uint3 _S936 = uint3(p_2) * 1664525U + 1013904223U;
    uint3 v_6 = _S936;
    v_6[int(0)] = v_6[int(0)] + _S936.y * _S936.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    uint3 _S937 = v_6 ^ (v_6 >> 16U);
    v_6 = _S937;
    v_6[int(0)] = v_6[int(0)] + _S937.y * _S937.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    return float3(v_6 >> 8U) * 5.9604644775390625e-08f;
}

float SeabedValueNoise_0(float2 p_3, out float2 gradient_4)
{
    int2 _S938 = int2(floor(p_3));
    float2 f_2 = p_3 - float2(_S938);
    float2 u_1 = f_2 * f_2 * f_2 * (f_2 * (f_2 * 6.0f - 15.0f) + 10.0f);
    float a_3 = NoiseHash_0(int3(_S938, int(0))).x;
    float b_4 = NoiseHash_0(int3(_S938 + int2(int(1), int(0)), int(0))).x;
    float c_1 = NoiseHash_0(int3(_S938 + int2(int(0), int(1)), int(0))).x;
    float _S939 = b_4 - a_3;
    float _S940 = u_1.x;
    float _S941 = c_1 - a_3;
    float _S942 = u_1.y;
    float _S943 = a_3 - b_4 - c_1 + NoiseHash_0(int3(_S938 + int2(int(1), int(1)), int(0))).x;
    float _S944 = _S943 * _S940;
    float value_0 = a_3 + _S939 * _S940 + _S941 * _S942 + _S944 * _S942;
    gradient_4 = 2.0f * (30.0f * f_2 * f_2 * (f_2 * (f_2 - 2.0f) + 1.0f)) * float2(_S939 + _S943 * _S942, _S941 + _S944);
    return 2.0f * value_0 - 1.0f;
}

float3 SeabedNormal_0(float2 place_7)
{
    StructuredBuffer<OceanData_0 > _S945 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    OceanWaves_0 _S946 = _S945[int(0)].waves_0;
    float2 across_4;
    if((_S945[int(0)].waves_0.swell_0.z) > 0.0f)
    {
        across_4 = _S946.swell_0.xy;
    }
    else
    {
        across_4 = _S946.wind_0.xy;
    }
    float4 d_9 = FirstTexCoordDerivatives_0(place_7);
    float fade_1 = saturate(1.0f - max(length(d_9.xy), length(d_9.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) * 20.0f);
    float2 _S947 = (float2)0.0f;
    float2 slopes_15;
    if(fade_1 > 0.0f)
    {
        float2 bendGradient_0;
        float _S948 = SeabedValueNoise_0(place_7 / 0.30000001192092896f, bendGradient_0);
        slopes_15 = 0.0060000000521540642f * cos(62.831855773925781f * dot(place_7, across_4) + 2.0f * _S948) * fade_1 * (62.831855773925781f * across_4 + 6.6666665077209473f * bendGradient_0);
    }
    else
    {
        slopes_15 = _S947;
    }
    return OceanSurfaceNormal_0(float4(slopes_15, 0.0f, 0.0f), 0.0f, place_7, _S945[int(0)].surface_0.y);
}

float GroundPattern_0(float2 uv_5, float contrast_0, uint pattern_0)
{
    float4 d_10 = FirstTexCoordDerivatives_0(uv_5) * gPushConstants_0.metersPerUnit_0;
    float2 _S949 = uv_5 * gPushConstants_0.metersPerUnit_0;
    float2 width_2 = max(abs(d_10.xy), abs(d_10.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) + 9.9999997473787516e-05f;
    if(pattern_0 == 1U)
    {
        float along_5 = (_S949.y - 2.0f * abs(frac(_S949.x / 2.0f) - 0.5f)) * 0.75f;
        float across_5 = (width_2.x + width_2.y) * 0.75f;
        float _S950 = 0.5f * across_5;
        return 1.0f + contrast_0 * (abs(frac(along_5 - _S950) - 0.5f) - abs(frac(along_5 + _S950) - 0.5f)) / across_5;
    }
    float2 _S951 = 0.5f * width_2;
    float2 wave_0 = 2.0f * (abs(frac((_S949 - _S951) * 0.5f) - 0.5f) - abs(frac((_S949 + _S951) * 0.5f) - 0.5f)) / width_2;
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

float3x3 TangentFrame_0(float3 normal_23, float3 alongU_0, float handedness_0, TextureView_0 view_19)
{
    float3 alongV_0 = - cross(normal_23, alongU_0) * float(sign(handedness_0));
    float _S952 = view_19.uTransform_0.x;
    float _S953 = view_19.vTransform_0.y;
    float _S954 = view_19.uTransform_0.y;
    float _S955 = view_19.vTransform_0.x;
    float det_0 = _S952 * _S953 - _S954 * _S955;
    float3 _S956;
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_2 = float(sign(det_0));
        float3 v_7 = normalize((alongV_0 * _S952 - alongU_0 * _S954) * s_2);
        _S956 = normalize((alongU_0 * _S953 - alongV_0 * _S955) * s_2);
        alongV_1 = v_7;
    }
    else
    {
        _S956 = alongU_0;
        alongV_1 = alongV_0;
    }
    return float3x3(_S956, alongV_1, normal_23);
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

float3x3 CotangentFrame_0(float3 normal_24, float3 position_21, TextureView_0 view_21, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_11 = SurfaceDerivativesAt_0(position_21, view_21, texCoord01_6);
    float3 dp2perp_0 = cross(d_11.dp2_0, normal_24);
    float3 dp1perp_0 = cross(normal_24, d_11.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_11.duv1_0.x + dp1perp_0 * d_11.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_11.duv1_0.y + dp1perp_0 * d_11.duv2_0.y;
    float handedness_1;
    if((dot(cross(d_11.dp1_0, d_11.dp2_0), normal_24)) < 0.0f)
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

float3 NormalFromMap_0(uint viewId_2, float scale_5, float3 normal_25, float4 tangent_2, float3 position_22, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);
    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {
        xy_0[int(1)] = - xy_0.y;
    }
    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_5, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S957 = tangent_2.xyz;
    float3 alongU_1 = _S957 - normal_25 * dot(normal_25, _S957);
    float _S958 = tangent_2.w;
    bool _S959;
    if((abs(_S958)) > 0.5f)
    {
        _S959 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S957, _S957));
    }
    else
    {
        _S959 = false;
    }
    if(_S959)
    {
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_25, normalize(alongU_1), _S958, normalView_1)));
    }
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_25, position_22, normalView_1, texCoord01_7)));
}

uint DebugView_0()
{
    uint _S960;
    if(Skipped_0(8U))
    {
        _S960 = 0U;
    }
    else
    {
        _S960 = gPushConstants_0.debugView_0;
    }
    return _S960;
}

float3 DebugIndexColor_0(uint index_8)
{
    uint hash_7 = index_8 * 747796405U + 2891336453U;
    uint hash_8 = ((hash_7 >> ((hash_7 >> 28U) + 4U)) ^ hash_7) * 277803737U;
    uint hash_9 = (hash_8 >> 22U) ^ hash_8;
    float3 color_10 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_9 & 255U), float((hash_9 >> 8U) & 255U), float((hash_9 >> 16U) & 255U)) / 255.0f);
    return color_10 * color_10;
}

bool DebugSurfaceValue_0(uint debugView_1, float3 baseColor_0, float3 normal_26, float3 geometryNormal_0, float roughness_9, float metallic_3, float occlusion_0, uint materialId_0, float2 texCoord_0, out float3 value_1)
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
            value_1 = pow(normal_26 * 0.5f + 0.5f, (float3)2.2000000476837158f);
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

float3 OceanSprayDisplacement_0(uint _S961, int _S962, float2 _S963, float _S964, uint _S965)
{
    float3 displacement_2;
    int _S966;
    float4 _S967;
    float _S968;
    float3 displacement_3;
    StructuredBuffer<OceanData_0 > _S969 = gSetModelInstances_gOceanData_0[_S961];
    uint _S970 = 126U + _S969[_S962].parity_0 * 4U;
    float3 _S971 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                if(0U >= _S965)
                {
                    _S966 = int(0);
                    break;
                }
                OceanWaves_0 _S972 = _S969[_S962].waves_0;
                float _S973 = _S964 * 256.0f;
                float _S974 = max(log2(_S973 / _S969[_S962].waves_0.cascadeSizes_0[0U]), 0.0f);
                OceanTiles_0 _S975 = OceanTilesAt_0(_S963, 0U, _S969[_S962].waves_0.cascadeSizes_0[0U]);
                if((_S975.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = _S975.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S972.cascadeSizes_0[0U] + _S975.offsets_0[0U], _S974).xyz;
                }
                else
                {
                    displacement_2 = _S971;
                }
                if((_S975.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S975.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S972.cascadeSizes_0[0U] + _S975.offsets_0[1U], _S974).xyz;
                }
                if((_S975.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S975.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S972.cascadeSizes_0[0U] + _S975.offsets_0[2U], _S974).xyz;
                }
                _S966 = int(2);
                _S967 = _S972.cascadeSizes_0;
                _S968 = _S973;
                break;
            }
            if(_S966 != int(2))
            {
                break;
            }
            _S966 = int(1);
            break;
        }
        if(_S966 != int(1))
        {
            displacement_2 = _S971;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(1U >= _S965)
                {
                    _S966 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S976 = _S967;
                float _S977 = max(log2(_S968 / _S967[1U]), 0.0f);
                OceanTiles_0 _S978 = OceanTilesAt_0(_S963, 1U, _S967[1U]);
                if((_S978.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S978.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S976[1U] + _S978.offsets_0[0U], _S977).xyz;
                }
                if((_S978.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S978.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S976[1U] + _S978.offsets_0[1U], _S977).xyz;
                }
                if((_S978.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S978.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S976[1U] + _S978.offsets_0[2U], _S977).xyz;
                }
                _S966 = int(2);
                displacement_3 = _S971;
                break;
            }
            if(_S966 != int(2))
            {
                break;
            }
            _S966 = int(1);
            break;
        }
        if(_S966 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(2U >= _S965)
                {
                    _S966 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S979 = _S967;
                float _S980 = max(log2(_S968 / _S967[2U]), 0.0f);
                OceanTiles_0 _S981 = OceanTilesAt_0(_S963, 2U, _S967[2U]);
                if((_S981.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S981.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S979[2U] + _S981.offsets_0[0U], _S980).xyz;
                }
                if((_S981.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S981.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S979[2U] + _S981.offsets_0[1U], _S980).xyz;
                }
                if((_S981.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S981.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S979[2U] + _S981.offsets_0[2U], _S980).xyz;
                }
                _S966 = int(2);
                break;
            }
            if(_S966 != int(2))
            {
                break;
            }
            _S966 = int(1);
            break;
        }
        if(_S966 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(3U >= _S965)
                {
                    _S966 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S982 = _S967;
                float _S983 = max(log2(_S968 / _S967[3U]), 0.0f);
                OceanTiles_0 _S984 = OceanTilesAt_0(_S963, 3U, _S967[3U]);
                if((_S984.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S984.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S982[3U] + _S984.offsets_0[0U], _S983).xyz;
                }
                if((_S984.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S984.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S982[3U] + _S984.offsets_0[1U], _S983).xyz;
                }
                if((_S984.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S984.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S982[3U] + _S984.offsets_0[2U], _S983).xyz;
                }
                _S966 = int(2);
                break;
            }
            if(_S966 != int(2))
            {
                break;
            }
            _S966 = int(1);
            break;
        }
        if(_S966 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        break;
    }
    return displacement_2;
}

float OceanDepthAt_0(uint _S985, int _S986, float3 _S987, bool _S988)
{
    StructuredBuffer<OceanData_0 > _S989 = gSetModelInstances_gOceanData_0[_S985];
    float metersPerUnit_2 = gPushConstants_0.metersPerUnit_0;
    float depth_5 = (_S989[_S986].surface_0.x - _S987.y) * gPushConstants_0.metersPerUnit_0;
    bool _S990;
    if(_S988)
    {
        _S990 = (abs(depth_5)) < (_S989[_S986].seaHeight_0);
    }
    else
    {
        _S990 = false;
    }
    float depth_6;
    if(_S990)
    {
        float2 over_0 = _S987.xz * metersPerUnit_2;
        depth_6 = depth_5 + OceanSprayDisplacement_0(_S985, _S986, over_0 - OceanSprayDisplacement_0(_S985, _S986, over_0 - OceanSprayDisplacement_0(_S985, _S986, over_0, 0.0f, 2U).xz, 0.0f, 2U).xz, 0.0f, 4U).y * saturate(2.0f - 2.0f * abs(depth_5) / _S989[_S986].seaHeight_0);
    }
    else
    {
        depth_6 = depth_5;
    }
    return depth_6;
}

float LightWaterDepth_0(uint _S991, int _S992, float3 _S993)
{
    bool _S994;
    if(gLightWaterKnown_0)
    {
        _S994 = all(_S993 == gLightWaterAt_0);
    }
    else
    {
        _S994 = false;
    }
    if(_S994)
    {
        return gLightWaterDepth_0;
    }
    return OceanDepthAt_0(_S991, _S992, _S993, false);
}

float SurroundingIor_0(float3 position_23)
{
    if(Skipped_0(4096U))
    {
        return 1.0f;
    }
    uint _S995 = gPushConstants_0.frameIndex_0;
    bool _S996;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
    {
        _S996 = (LightWaterDepth_0(_S995, int(0), position_23)) > 0.0f;
    }
    else
    {
        _S996 = false;
    }
    float _S997;
    if(_S996)
    {
        _S997 = 1.3400000333786011f;
    }
    else
    {
        _S997 = 1.0f;
    }
    return _S997;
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

float3x3 SurfaceFrame_0(float3 normal_27, float4 tangent_3, float3 position_24, float4 texCoord01_8, TextureView_0 view_22, float faceSign_1)
{
    float3 _S998 = tangent_3.xyz;
    float3 alongU_2 = _S998 - normal_27 * dot(normal_27, _S998);
    float _S999 = tangent_3.w;
    bool _S1000;
    if((abs(_S999)) > 0.5f)
    {
        _S1000 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S998, _S998));
    }
    else
    {
        _S1000 = false;
    }
    if(_S1000)
    {
        float3x3 frame_2 = TangentFrame_0(normal_27, normalize(alongU_2), _S999, view_22);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_27);
    }
    return CotangentFrame_0(faceSign_1 * normal_27, position_24, view_22, texCoord01_8);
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
    float3 _S1001 = xyz_0 / 1.06850002623559703e-07f;
    xyz_0 = _S1001;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S1001), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S1001), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S1001));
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
    float3 _S1002 = (float3)0.0f;
    float3 _S1003 = (float3)0.99989998340606689f;
    float3 baseIor_0 = Fresnel0ToIor_0(clamp(baseF0_0, _S1002, _S1003));
    float3 r1_0 = IorToFresnel0_1(baseIor_0, ior_1);
    float3 r23_0 = r1_0 + (1.0f - r1_0) * pow(saturate(1.0f - cosTheta2_0), 5.0f);
    float _S1004 = 2.0f * ior_1 * thickness_0 * cosTheta2_0;
    float3 _S1005 = 3.1415927410125732f - phi12_0 + select(baseIor_0 < ior_1, (float3)3.1415927410125732f, _S1002);
    float3 r123_0 = clamp(r12_0 * r23_0, (float3)9.9999997473787516e-06f, _S1003);
    float3 _S1006 = sqrt(r123_0);
    float3 rs_0 = t121_0 * t121_0 * r23_0 / (1.0f - r123_0);
    float3 _S1007 = r12_0 + rs_0;
    float3 _S1008 = rs_0 - t121_0;
    uint m_0 = 1U;
    float3 cm_0 = _S1008;
    float3 result_15 = _S1007;
    for(;;)
    {
        if(m_0 <= 2U)
        {
        }
        else
        {
            break;
        }
        float3 cm_1 = cm_0 * _S1006;
        float _S1009 = float(m_0);
        float3 result_16 = result_15 + cm_1 * 2.0f * IridescenceSensitivity_0(_S1009 * _S1004, _S1009 * _S1005);
        m_0 = m_0 + 1U;
        cm_0 = cm_1;
        result_15 = result_16;
    }
    return max(result_15, _S1002);
}

float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{
    float3 _S1010;
    if(attenuationDistance_0 > 0.0f)
    {
        _S1010 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));
    }
    else
    {
        _S1010 = (float3)1.0f;
    }
    return _S1010;
}

float3 ScatterPosition_0(uint _S1011, uint _S1012, float2 _S1013, float _S1014)
{
    float4 position_25 = mul(gSetView_gViewData_0[_S1011][_S1012].inverseViewProjection_1, float4((_S1013 + 0.5f - gSetView_gViewData_0[_S1011][_S1012].viewport_0.xy) / gSetView_gViewData_0[_S1011][_S1012].viewport_0.zw * 2.0f - 1.0f, _S1014, 1.0f));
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
    uint2 _S1015 = min(uint2(at_24), uint2(10U, 10U));
    float2 t_4 = at_24 - float2(_S1015);
    uint _S1016 = _S1015.y;
    uint _S1017 = _S1015.x;
    uint _S1018 = _S1016 * 12U + _S1017;
    float _S1019 = t_4.x;
    uint _S1020 = (_S1016 + 1U) * 12U + _S1017;
    return lerp(lerp(kSheenAlbedo_0[_S1018], kSheenAlbedo_0[_S1018 + 1U], _S1019), lerp(kSheenAlbedo_0[_S1020], kSheenAlbedo_0[_S1020 + 1U], _S1019), t_4.y);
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
    uint2 _S1021 = uint2(clamp(floor((clip_15.xy / clip_15.w * 0.5f + 0.5f) * tiles_1), (float2)0.0f, tiles_1 - 1.0f));
    uint2 range_1 = gSetModelInstances_gClusters_0[frameIndex_5].Load(viewId_4 * 3456U + (uint(clamp(floor(log2(1.0f + max(dot(cluster_0.depthPlane_0.xyz, position_27) + cluster_0.depthPlane_0.w, 0.0f) * cluster_0.depthInverseUnit_0) * cluster_0.depthScale_0), 0.0f, 23.0f)) * 9U + _S1021.y) * 16U + _S1021.x);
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
        float _S1022 = max(dot(offset_6, offset_6), 9.99999993922529029e-09f);
        toLight_5 = offset_6 * rsqrt(_S1022);
        float attenuation_3 = 1.0f / max(_S1022 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S1023 = light_9.positionRange_0.w;
        if(_S1023 > 0.0f)
        {
            float ratio_1 = sqrt(_S1022) / _S1023;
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

float OceanLightLevelHeld_0(uint _S1024, int _S1025, uint _S1026, uint _S1027, float2 _S1028, float _S1029, out float2 _S1030)
{
    StructuredBuffer<OceanData_0 > _S1031 = gSetModelInstances_gOceanData_0[_S1024];
    float size_7 = float(_S1031[_S1025].lightSize_0);
    uint entry_0 = _S1026 * 2U + _S1027;
    float4 shape_1 = _S1031[_S1025].lightLevels_0[entry_0];
    float2 shear_0;
    if(_S1026 == 0U)
    {
        shear_0 = _S1031[_S1025].lightShear_0.xy;
    }
    else
    {
        shear_0 = _S1031[_S1025].lightShear_0.zw;
    }
    _S1030 = (_S1028 + shear_0 * _S1029 - shape_1.xy) / shape_1.z;
    float _S1032 = shape_1.w;
    if(!(_S1029 < _S1032))
    {
        return 0.0f;
    }
    float held_1 = saturate(min(min(_S1030.x, _S1030.y), size_7 - max(_S1030.x, _S1030.y)) / 8.0f);
    bool _S1033;
    if((_S1027 + 1U) < (_S1031[_S1025].lightLevelCount_0))
    {
        _S1033 = _S1032 < (_S1031[_S1025].lightLevels_0[entry_0 + 1U].w);
    }
    else
    {
        _S1033 = false;
    }
    float held_2;
    if(_S1033)
    {
        held_2 = held_1 * saturate((_S1032 - _S1029) / (_S1032 - OceanLightDepth_0(shape_1, float(_S1031[_S1025].lightSliceCount_0 - 2U), _S1031[_S1025].lightSliceCount_0)));
    }
    else
    {
        held_2 = held_1;
    }
    return held_2;
}

float OceanLightHeld_0(uint _S1034, int _S1035, uint _S1036, uint _S1037, float2 _S1038, float _S1039)
{
    StructuredBuffer<OceanData_0 > _S1040 = gSetModelInstances_gOceanData_0[_S1034];
    if(_S1036 != (_S1040[_S1035].light_0))
    {
        return 0.0f;
    }
    float2 at_25;
    uint _S1041 = _S1040[_S1035].lightLevelCount_0;
    float held_3;
    if(0U < (_S1040[_S1035].lightLevelCount_0))
    {
        held_3 = max(0.0f, OceanLightLevelHeld_0(_S1034, _S1035, _S1037, 0U, _S1038, _S1039, at_25));
    }
    else
    {
        held_3 = 0.0f;
    }
    float2 at_26;
    if(1U < _S1041)
    {
        held_3 = max(held_3, OceanLightLevelHeld_0(_S1034, _S1035, _S1037, 1U, _S1038, _S1039, at_26));
    }
    return held_3;
}

float LightWaterHeld_0(uint lightIndex_0, LightData_0 light_10, float3 position_29)
{
    bool _S1042;
    if(Skipped_0(4096U))
    {
        _S1042 = true;
    }
    else
    {
        _S1042 = (light_10.type_0) != 0U;
    }
    if(_S1042)
    {
        return 0.0f;
    }
    uint _S1043 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {
        return 0.0f;
    }
    float _S1044 = LightWaterDepth_0(_S1043, int(0), position_29);
    float _S1045;
    if(_S1044 > 0.0f)
    {
        _S1045 = OceanLightHeld_0(_S1043, int(0), lightIndex_0, 0U, position_29.xz * gPushConstants_0.metersPerUnit_0, _S1044);
    }
    else
    {
        _S1045 = 0.0f;
    }
    return _S1045;
}

int TracedShadowSlot_0(uint lightIndex_1)
{
    ShadowTraceData_0 _S1046 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
    int _S1047;
    if((_S1046.lights_0.x) == lightIndex_1)
    {
        _S1047 = int(0);
    }
    else
    {
        if((_S1046.lights_0.y) == lightIndex_1)
        {
            _S1047 = int(1);
        }
        else
        {
            if((_S1046.lights_0.z) == lightIndex_1)
            {
                _S1047 = int(2);
            }
            else
            {
                if((_S1046.lights_0.w) == lightIndex_1)
                {
                    _S1047 = int(3);
                }
                else
                {
                    _S1047 = int(-1);
                }
            }
        }
    }
    return _S1047;
}

struct ShadowMapPlace_0
{
    ShadowData_0 view_23;
    float2 uv_8;
    float depth_8;
};

uint PlaceInShadowMap_0(uint lightIndex_2, LightData_0 light_11, float3 position_30, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_8)
{
    float4x4 _S1048 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1049 = (float4)0.0f;
    ShadowData_0 _S1050 = { _S1048, _S1048, _S1049, _S1049, (uint4)0U };
    float2 _S1051 = (float2)0.0f;
    place_8.view_23 = _S1050;
    place_8.uv_8 = _S1051;
    place_8.depth_8 = 0.0f;
    uint frameIndex_6 = gPushConstants_0.frameIndex_0;
    uint first_7 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_2);
    if(first_7 == 4294967295U)
    {
        return 1U;
    }
    bool _S1052;
    uint viewIndex_0;
    if((light_11.type_0) == 1U)
    {
        float3 d_12 = position_30 - light_11.positionRange_0.xyz;
        float3 a_4 = abs(d_12);
        float _S1053 = a_4.x;
        float _S1054 = a_4.y;
        if(_S1053 >= _S1054)
        {
            _S1052 = _S1053 >= (a_4.z);
        }
        else
        {
            _S1052 = false;
        }
        if(_S1052)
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
            if(_S1054 >= (a_4.z))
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
    float2 _S1055 = 1.0f / atlasSize_0;
    uint _S1056;
    if((light_11.type_0) == 0U)
    {
        _S1056 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    }
    else
    {
        _S1056 = 1U;
    }
    uint cascade_4 = 0U;
    for(;;)
    {
        if(cascade_4 < _S1056)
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
        float _S1057 = min(abs(nDotL_1), 1.0f);
        float4 clip_16 = mul(shadow_2.viewProjection_0, float4(position_30 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S1057 * _S1057))), 1.0f));
        float _S1058 = clip_16.w;
        if(_S1058 <= 0.0f)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float3 ndc_1 = clip_16.xyz / _S1058;
        float2 local_1 = ndc_1.xy * 0.5f + 0.5f;
        float2 _S1059 = shadow_2.atlasRect_0.zw;
        float2 margin_0 = 2.5f * _S1055 / _S1059;
        if(any(local_1 < margin_0))
        {
            _S1052 = true;
        }
        else
        {
            _S1052 = any(local_1 > (1.0f - margin_0));
        }
        bool _S1060;
        if(_S1052)
        {
            _S1060 = true;
        }
        else
        {
            _S1060 = (ndc_1.z) < 0.0f;
        }
        if(_S1060)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float _S1061 = ndc_1.z;
        if(_S1061 > 1.0f)
        {
            return 2U;
        }
        place_8.view_23 = shadow_2;
        place_8.uv_8 = shadow_2.atlasRect_0.xy + local_1 * _S1059;
        place_8.depth_8 = _S1061;
        return 0U;
    }
    return 1U;
}

float ShadowTexelSize_0(ShadowData_0 view_24, float toLightDistance_0)
{
    float _S1062 = view_24.params_0.x;
    float _S1063;
    if((view_24.params_0.y) > 0.0f)
    {
        _S1063 = toLightDistance_0;
    }
    else
    {
        _S1063 = 1.0f;
    }
    return _S1062 * _S1063;
}

float ShadowViewDistance_0(ShadowData_0 view_25, float depth_9)
{
    float n_4 = view_25.params_0.z;
    float f_3 = view_25.params_0.w;
    float _S1064;
    if((view_25.params_0.y) > 0.0f)
    {
        _S1064 = n_4 * f_3 / max(n_4 + depth_9 * (f_3 - n_4), 9.999999960041972e-13f);
    }
    else
    {
        _S1064 = f_3 - depth_9 * (f_3 - n_4);
    }
    return _S1064;
}

float ShadowPenumbraHalfWidth_0(LightData_0 light_12, float d_13, float s_3)
{
    float _S1065;
    if((light_12.type_0) == 0U)
    {
        _S1065 = d_13 * tan(light_12.size_0);
    }
    else
    {
        _S1065 = light_12.size_0 * d_13 / max(s_3 - d_13, 0.0010000000474974513f);
    }
    return _S1065;
}

float ShadowMapFilter_0(float2 uv_9, float depth_10)
{
    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S1066 = 1.0f / atlasSize_1;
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
            float2 st_0 = (uv_9 + float2(float(x_5), float(y_2)) * _S1066) * atlasSize_1 - 0.5f;
            float2 base_0 = floor(st_0);
            float2 f_4 = st_0 - base_0;
            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_0 + 1.0f) * _S1066);
            float4 visible_0 = select(stored_0 <= depth_10, (float4)1.0f, (float4)0.0f);
            float _S1067 = f_4.x;
            float lit_6 = lit_5 + lerp(lerp(visible_0.w, visible_0.z, _S1067), lerp(visible_0.x, visible_0.y, _S1067), f_4.y);
            x_5 = x_5 + int(1);
            lit_5 = lit_6;
        }
        y_2 = y_2 + int(1);
    }
    return lit_5 / 9.0f;
}

void ShadowBasis_0(float3 n_5, out float3 t_5, out float3 b_5)
{
    float _S1068 = n_5.z;
    float s_4;
    if(_S1068 >= 0.0f)
    {
        s_4 = 1.0f;
    }
    else
    {
        s_4 = -1.0f;
    }
    float a_5 = -1.0f / (s_4 + _S1068);
    float _S1069 = n_5.x;
    float _S1070 = n_5.y;
    float c_2 = _S1069 * _S1070 * a_5;
    t_5 = float3(1.0f + s_4 * _S1069 * _S1069 * a_5, s_4 * c_2, - s_4 * _S1069);
    b_5 = float3(c_2, s_4 + _S1070 * _S1070 * a_5, - _S1070);
    return;
}

float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_9, float3 position_31, float3 normal_28, float texelSize_2)
{
    float3 t_6;
    float3 b_6;
    ShadowBasis_0(normal_28, t_6, b_6);
    float3  _S1071[int(3)] = { position_31, position_31 + t_6 * texelSize_2, position_31 + b_6 * texelSize_2 };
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
        float4 clip_17 = mul(place_9.view_23.viewProjection_0, float4(_S1071[i_0], 1.0f));
        float3 ndc_2 = clip_17.xyz / max(clip_17.w, 9.99999997475242708e-07f);
        projected_0[i_0] = float3(place_9.view_23.atlasRect_0.xy + (ndc_2.xy * 0.5f + 0.5f) * place_9.view_23.atlasRect_0.zw, ndc_2.z);
        i_0 = i_0 + 1U;
    }
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S1072 = du_0.x;
    float _S1073 = dv_0.y;
    float _S1074 = du_0.y;
    float _S1075 = dv_0.x;
    float determinant_0 = _S1072 * _S1073 - _S1074 * _S1075;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {
        return (float2)0.0f;
    }
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S1073 - dzV_0 * _S1074, dzV_0 * _S1072 - dzU_0 * _S1075) / determinant_0;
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
    bool _S1076;
    if((light_13.size_0) <= 0.0f)
    {
        _S1076 = true;
    }
    else
    {
        _S1076 = widest_0 < 1.5f;
    }
    if(_S1076)
    {
        float _S1077 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1077;
    }
    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_1 = 1.0f / atlasSize_2;
    float2 _S1078 = place_10.view_23.atlasRect_0.xy;
    float2 _S1079 = _S1078 + texel_1;
    float2 _S1080 = _S1078 + place_10.view_23.atlasRect_0.zw - texel_1;
    float2 gradient_5 = ShadowReceiverGradient_0(place_10, position_32, geometryNormal_2, texelSize_3);
    float _S1081 = abs(dot(abs(gradient_5), texel_1)) * 2.0f + 9.9999997473787516e-06f;
    float _S1082 = InterleavedGradientNoise_0(float2(gFragmentPixel_0)) * 6.2831854820251465f;
    float _S1083 = min(widest_0, 16.0f);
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
        float _S1084 = float(tapIt_1);
        float angle_3 = _S1084 * 2.3999631404876709f;
        float2 uv_10 = clamp(place_10.uv_8 + _S1083 * sqrt((_S1084 + 0.5f) / 16.0f) * float2(cos(angle_3), sin(angle_3)) * texel_1, _S1079, _S1080);
        float stored_1 = gSetGlobalTextures_gTextures_0[11U].Load(int3(int2(uv_10 * atlasSize_2), int(0))).x;
        float plane_0 = place_10.depth_8 + dot(gradient_5, uv_10 - place_10.uv_8);
        if(stored_1 > (plane_0 + _S1081))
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
    float _S1085 = min(ShadowPenumbraHalfWidth_0(light_13, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S1085 < 1.5f)
    {
        float _S1086 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1086;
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
        float _S1087 = float(tapIt_1);
        float angle_4 = _S1087 * 2.3999631404876709f + _S1082;
        float2 st_1 = clamp(place_10.uv_8 + _S1085 * sqrt((_S1087 + 0.5f) / 16.0f) * float2(cos(angle_4), sin(angle_4)) * texel_1, _S1079, _S1080) * atlasSize_2 - 0.5f;
        float2 base_1 = floor(st_1);
        float2 f_5 = st_1 - base_1;
        float2 corner_4 = (base_1 + 0.5f) * texel_1 - place_10.uv_8;
        float4 plane_1 = place_10.depth_8 + float4(dot(gradient_5, corner_4 + float2(0.0f, texel_1.y)), dot(gradient_5, corner_4 + texel_1), dot(gradient_5, corner_4 + float2(texel_1.x, 0.0f)), dot(gradient_5, corner_4));
        float4 stored_2 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_1 + 1.0f) * texel_1);
        float4 visible_1 = select(stored_2 <= (plane_1 + _S1081), (float4)1.0f, (float4)0.0f);
        float _S1088 = f_5.x;
        float lit_8 = lit_7 + lerp(lerp(visible_1.w, visible_1.z, _S1088), lerp(visible_1.x, visible_1.y, _S1088), f_5.y);
        tapIt_1 = tapIt_1 + 1U;
        lit_7 = lit_8;
    }
    return lit_7 / 16.0f;
}

float3 ShadowTransmittance_0(ShadowMapPlace_0 place_11, bool receives_0)
{
    float2 size_8;
    gSetGlobalTextures_gTextures_0[81U].GetDimensions(size_8[int(0)], size_8[int(1)]);
    bool _S1089 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S1090 = place_11.view_23.atlasRect_0.xy;
    float2 _S1091 = _S1090 * size_8;
    float2 _S1092 = (_S1090 + place_11.view_23.atlasRect_0.zw) * size_8 - 1.0f;
    float2 st_2 = place_11.uv_8 * size_8 - 0.5f;
    float2 base_2 = floor(st_2);
    float2 f_6 = st_2 - base_2;
    float2 inverse_1 = 1.0f - f_6;
    float2 _S1093 = 3.0f * f_6;
    float2 _S1094 = _S1093 * f_6;
    float2 _S1095 = _S1094 * f_6;
    float2  _S1096[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_6 * f_6 + _S1095) / 6.0f, (1.0f + _S1093 + _S1094 - _S1095) / 6.0f, f_6 * f_6 * f_6 / 6.0f };
    float3 _S1097 = (float3)0.0f;
    int y_3 = int(0);
    float3 through_1 = _S1097;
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
            float4 texel_2 = gSetGlobalTextures_gTextures_0[81U].Load(int3(int2(clamp(base_2 + float2(float(x_6 - int(1)), float(y_3 - int(1))), _S1091, _S1092)), int(0)));
            bool behind_3 = (place_11.depth_8) < (texel_2.w);
            float3 value_2;
            if(_S1089)
            {
                float _S1098;
                if(behind_3)
                {
                    _S1098 = 0.0f;
                }
                else
                {
                    _S1098 = 1.0f;
                }
                if(receives_0)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = _S1097;
                }
                value_2 = _S1098 + value_2;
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
            float3 through_2 = through_1 + _S1096[x_6].x * _S1096[y_3].y * value_2;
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
    bool _S1099 = slot_0 >= int(0);
    float shadow_3;
    if(_S1099)
    {
        shadow_3 = gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];
    }
    else
    {
        shadow_3 = 1.0f;
    }
    bool _S1100;
    if(_S1099)
    {
        if(!transmittance_0)
        {
            _S1100 = true;
        }
        else
        {
            _S1100 = shadow_3 <= 0.0f;
        }
    }
    else
    {
        _S1100 = false;
    }
    if(_S1100)
    {
        return (float3)shadow_3;
    }
    ShadowMapPlace_0 place_12;
    uint _S1101 = PlaceInShadowMap_0(lightIndex_3, light_14, position_33, geometryNormal_3, toLight_7, place_12);
    if(_S1101 != 0U)
    {
        return (float3)shadow_3;
    }
    if(slot_0 < int(0))
    {
        float _S1102 = ShadowMapSoft_0(place_12, light_14, position_33, geometryNormal_3);
        shadow_3 = _S1102;
    }
    if(transmittance_0)
    {
        _S1100 = shadow_3 > 0.0f;
    }
    else
    {
        _S1100 = false;
    }
    float3 _S1103;
    if(_S1100)
    {
        _S1103 = shadow_3 * ShadowTransmittance_0(place_12, !gShadingTransmissive_0);
    }
    else
    {
        _S1103 = (float3)shadow_3;
    }
    return _S1103;
}

float OceanFresnelIn_0(float cosine_3)
{
    float sine_1 = sqrt(max(1.0f - cosine_3 * cosine_3, 0.0f)) / 1.3400000333786011f;
    float cosineOut_0 = sqrt(1.0f - sine_1 * sine_1);
    float _S1104 = 1.3400000333786011f * cosineOut_0;
    float s_5 = (cosine_3 - _S1104) / (cosine_3 + _S1104);
    float _S1105 = 1.3400000333786011f * cosine_3;
    float p_4 = (cosineOut_0 - _S1105) / (cosineOut_0 + _S1105);
    return 0.5f * (s_5 * s_5 + p_4 * p_4);
}

float OceanLightMean_0(float cosine_4)
{
    return cosine_4 * (1.0f - OceanFresnelIn_0(cosine_4));
}

float3 OceanSeenOptics_0(float3 optics_0)
{
    float _S1106 = optics_0.x;
    float scattering_1 = _S1106 * optics_0.y;
    float _S1107 = optics_0.z;
    float cone_2 = 0.54553759098052979f * scattering_1 * (1.0f - _S1107);
    float _S1108 = _S1106 - cone_2;
    float _S1109 = scattering_1 - cone_2;
    return float3(_S1108, _S1109 / _S1108, scattering_1 * _S1107 / max(_S1109, 9.999999960041972e-13f));
}

float3 OceanWaterLeft_0(uint _S1110, int _S1111, float _S1112)
{
    StructuredBuffer<OceanData_0 > _S1113 = gSetModelInstances_gOceanData_0[_S1110];
    float3 _S1114 = (float3)0.0f;
    uint it_0 = 0U;
    float3 left_3 = _S1114;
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
        float3 left_4 = left_3 + _S1113[_S1111].waterRgb_0[it_0].xyz * exp(- OceanSeenOptics_0(_S1113[_S1111].waterOptics_0[it_0].xyz).x * _S1112);
        it_0 = it_0 + 1U;
        left_3 = left_4;
    }
    return max(left_3, _S1114);
}

uint OceanLightImageWidth_0(uint _S1115, int _S1116)
{
    return gSetModelInstances_gOceanData_0[_S1115][_S1116].lightSize_0 * 4U;
}

uint OceanLightImageHeight_0(uint _S1117, int _S1118)
{
    return gSetModelInstances_gOceanData_0[_S1117][_S1118].lightSize_0 * (gSetModelInstances_gOceanData_0[_S1117][_S1118].lightSliceCount_0 / 4U) * gSetModelInstances_gOceanData_0[_S1117][_S1118].lightLevelCount_0 * gSetModelInstances_gOceanData_0[_S1117][_S1118].lightSideCount_0;
}

float2 OceanLightLevelAt_0(uint _S1119, int _S1120, uint _S1121, uint _S1122, float2 _S1123, float _S1124)
{
    float size_9 = float(gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSize_0);
    float _S1125 = gSetModelInstances_gOceanData_0[_S1119][_S1120].lightLevels_0[_S1121 * 2U + _S1122].z;
    float slice_1 = float(gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSliceCount_0 - 1U) * sqrt(saturate((_S1124 - _S1125) / (gSetModelInstances_gOceanData_0[_S1119][_S1120].lightLevels_0[_S1121 * 2U + _S1122].w - _S1125)));
    uint _S1126 = min(uint(slice_1), gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSliceCount_0 - 2U);
    float2 _S1127 = clamp(_S1123, (float2)0.5f, (float2)(size_9 - 0.5f));
    float2 _S1128 = float2(float(OceanLightImageWidth_0(_S1119, _S1120)), float(OceanLightImageHeight_0(_S1119, _S1120)));
    uint _S1129 = (_S1121 * gSetModelInstances_gOceanData_0[_S1119][_S1120].lightLevelCount_0 + _S1122) * gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSliceCount_0 + _S1126;
    float2  focusings_0[int(2)];
    focusings_0[0U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(_S1129 % 4U, _S1129 / 4U)) * size_9 + _S1127) / _S1128, 0.0f).xy;
    uint instance_6 = _S1129 + 1U;
    focusings_0[1U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(instance_6 % 4U, instance_6 / 4U)) * size_9 + _S1127) / _S1128, 0.0f).xy;
    float2 focusing_0 = lerp(focusings_0[int(0)], focusings_0[int(1)], (float2)saturate(slice_1 - float(_S1126)));
    float _S1130 = focusing_0.y;
    return float2(lerp(_S1130, focusing_0.x, saturate(_S1124 / _S1125)), _S1130);
}

float OceanLightFocusing_0(uint _S1131, int _S1132, uint _S1133, uint _S1134, float2 _S1135, float _S1136, float2 _S1137, out float _S1138, out float _S1139)
{
    StructuredBuffer<OceanData_0 > _S1140 = gSetModelInstances_gOceanData_0[_S1131];
    _S1138 = 1.0f;
    _S1139 = 0.0f;
    if(_S1133 != (_S1140[_S1132].light_0))
    {
        return 1.0f;
    }
    float  helds_0[int(2)];
    float2  ats_0[int(2)];
    helds_0[0U] = 0.0f;
    float2 _S1141 = (float2)0.0f;
    ats_0[0U] = _S1141;
    uint _S1142 = _S1140[_S1132].lightLevelCount_0;
    if(0U < (_S1140[_S1132].lightLevelCount_0))
    {
        float _S1143 = OceanLightLevelHeld_0(_S1131, _S1132, _S1134, 0U, _S1135, _S1136, ats_0[0U]);
        helds_0[0U] = _S1143;
        ats_0[0U] = ats_0[0U] + _S1137 * 1.5f;
    }
    helds_0[1U] = 0.0f;
    ats_0[1U] = _S1141;
    if(1U < _S1142)
    {
        float _S1144 = OceanLightLevelHeld_0(_S1131, _S1132, _S1134, 1U, _S1135, _S1136, ats_0[1U]);
        helds_0[1U] = _S1144;
        ats_0[1U] = ats_0[1U] + _S1137 * 1.5f;
    }
    float2 _S1145 = (float2)1.0f;
    bool _S1146;
    if((helds_0[1U]) > 0.0f)
    {
        _S1146 = !((helds_0[0U]) >= 1.0f);
    }
    else
    {
        _S1146 = false;
    }
    float2 light_15;
    if(_S1146)
    {
        float2 _S1147 = lerp(_S1145, OceanLightLevelAt_0(_S1131, _S1132, _S1134, 1U, ats_0[1U], _S1136), (float2)helds_0[1U]);
        _S1138 = _S1138 * (1.0f - helds_0[1U]);
        light_15 = _S1147;
    }
    else
    {
        light_15 = _S1145;
    }
    if((helds_0[0U]) > 0.0f)
    {
        float2 _S1148 = lerp(light_15, OceanLightLevelAt_0(_S1131, _S1132, _S1134, 0U, ats_0[0U], _S1136), (float2)helds_0[0U]);
        _S1138 = _S1138 * (1.0f - helds_0[0U]);
        light_15 = _S1148;
    }
    float _S1149 = light_15.x;
    _S1139 = _S1149 - light_15.y;
    return _S1149;
}

float3 LightWater_0(uint lightIndex_4, LightData_0 light_16, float3 position_34, float3 geometryNormal_4, inout float3 toLight_8, float3 shadow_4, out float3 unfocused_0, out float swing_0)
{
    unfocused_0 = (float3)0.0f;
    swing_0 = 0.0f;
    if(Skipped_0(4096U))
    {
        return shadow_4;
    }
    uint _S1150 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1151 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1151[int(0)].present_0) == 0U)
    {
        return shadow_4;
    }
    float metersPerUnit_3 = gPushConstants_0.metersPerUnit_0;
    float _S1152 = LightWaterDepth_0(_S1150, int(0), position_34);
    if((light_16.type_0) == 0U)
    {
        if(!(_S1152 > 0.0f))
        {
            return shadow_4;
        }
        float cosine_5 = saturate(toLight_8.y);
        float2 across_6 = toLight_8.xz / 1.3400000333786011f;
        float bent_0 = sqrt(max(1.0f - dot(across_6, across_6), 9.99999997475242708e-07f));
        toLight_8 = float3(across_6.x, bent_0, across_6.y);
        float3 through_3 = OceanLightMean_0(cosine_5) / bent_0 * OceanWaterLeft_0(_S1150, int(0), _S1152 / bent_0);
        if(lightIndex_4 != (_S1151[int(0)].light_0))
        {
            return through_3 * shadow_4;
        }
        float rest_0;
        float _S1153 = OceanLightFocusing_0(_S1150, int(0), lightIndex_4, 0U, position_34.xz * metersPerUnit_3, _S1152, geometryNormal_4.xz, rest_0, swing_0);
        unfocused_0 = through_3;
        return through_3 * (_S1153 + (shadow_4 - 1.0f) * rest_0);
    }
    float lightDepth_0 = (_S1151[int(0)].surface_0.x - light_16.positionRange_0.y) * metersPerUnit_3;
    bool _S1154 = _S1152 > 0.0f;
    bool _S1155;
    if(!_S1154)
    {
        _S1155 = !(lightDepth_0 > 0.0f);
    }
    else
    {
        _S1155 = false;
    }
    if(_S1155)
    {
        return shadow_4;
    }
    float meters_0 = distance(light_16.positionRange_0.xyz, position_34) * metersPerUnit_3;
    if(_S1154)
    {
        _S1155 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1155 = false;
    }
    float under_4;
    if(_S1155)
    {
        under_4 = 1.0f;
    }
    else
    {
        under_4 = max(_S1152, lightDepth_0) / max(abs(_S1152 - lightDepth_0), 9.99999997475242708e-07f);
    }
    float3 _S1156 = OceanWaterLeft_0(_S1150, int(0), meters_0 * under_4);
    if(_S1154)
    {
        _S1155 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1155 = false;
    }
    float3 _S1157;
    if(_S1155)
    {
        _S1157 = _S1156;
    }
    else
    {
        _S1157 = (1.0f - OceanFresnelIn_0(abs(toLight_8.y))) * _S1156;
    }
    return _S1157 * shadow_4;
}

float3 LightAttenuationWater_0(uint lightIndex_5, LightData_0 light_17, float3 position_35, float3 geometryNormal_5, out float3 toLight_9, out float3 unfocused_1, out float swing_1)
{
    float3 _S1158 = (float3)0.0f;
    unfocused_1 = _S1158;
    swing_1 = 0.0f;
    float falloff_0 = LightFalloff_0(light_17, position_35, toLight_9);
    if(falloff_0 <= 0.0f)
    {
        return _S1158;
    }
    float3 shadow_5;
    if((LightWaterHeld_0(lightIndex_5, light_17, position_35)) < 1.0f)
    {
        float3 _S1159 = ShadowFactor_0(lightIndex_5, light_17, position_35, geometryNormal_5, toLight_9);
        shadow_5 = _S1159;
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
    float3 _S1160 = LightAttenuationWater_0(lightIndex_6, light_18, position_36, geometryNormal_6, toLight_10, unfocused_2, swing_2);
    return _S1160;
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
    float3 geometryNormal_7;
    float sea_3;
    float3 seaUp_0;
    float2 seaPlace_0;
    float seaWide_0;
    float seaFoam_0;
};

float3 ScatterLight_0(Surface_0 surface_3, float3 view_26, float3 position_37, float3 albedo_5, float3 throughVolume_0)
{
    float _S1161 = max(dot(surface_3.normal_29, view_26), 9.9999997473787516e-05f);
    float _S1162 = max(surface_3.sheenColor_0.x, max(surface_3.sheenColor_0.y, surface_3.sheenColor_0.z));
    float _S1163 = position_37.y;
    float _S1164 = 1.0f - _S1162 * SheenAlbedo_0(_S1161, surface_3.sheenRoughness_0);
    float3 _S1165 = (surface_3.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_3.normal_29, _S1163) * albedo_5 + EnvironmentIrradiance_0(int(0), - surface_3.normal_29, _S1163) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_3.f0_4, surface_3.f90_3, surface_3.roughness_11, _S1161)) * _S1164;
    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S1166 = ClusterLights_0(position_37, clusterFirst_0, clusterCount_0);
    uint clusterIt_0 = 0U;
    float3 result_17 = _S1165;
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
        if(_S1166)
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
        float nDotL_2 = dot(surface_3.normal_29, toLight_11);
        bool _S1167 = nDotL_2 >= 0.0f;
        float3 lit_9;
        if(_S1167)
        {
            lit_9 = nDotL_2 * albedo_5;
        }
        else
        {
            lit_9 = - nDotL_2 * throughVolume_0;
        }
        float3 _S1168;
        if(_S1167)
        {
            _S1168 = toLight_11;
        }
        else
        {
            _S1168 = toLight_11 - 2.0f * nDotL_2 * surface_3.normal_29;
        }
        float3 lit_10 = lit_9 * (1.0f - FresnelSchlick_0(surface_3.f0_4, surface_3.f90_3, saturate(dot(view_26, normalize(_S1168 + view_26)))));
        float3 lit_11;
        if(_S1162 > 0.0f)
        {
            lit_11 = lit_10 * min(_S1164, 1.0f - _S1162 * SheenAlbedo_0(abs(nDotL_2), surface_3.sheenRoughness_0));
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
    float _S1169 = 1.0f - a_6;
    return normalize(lerp(n_6, r_10, (float3)(_S1169 * (sqrt(_S1169) + a_6))));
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
    float2 _S1170 = float2(pixel_9);
    return frac(float2(InterleavedGradientNoise_0(_S1170), InterleavedGradientNoise_0((_S1170 + 17.0f).yx)) + float(index_9 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}

float2 TracedRandom_1(uint2 pixel_10)
{
    return TracedRandom_0(pixel_10, TracedFrame_0());
}

float3 TracedVisibleNormal_0(float3 view_28, float alpha_0, float2 u_2)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_28.x, alpha_0 * view_28.y, view_28.z));
    float _S1171 = stretched_0.x;
    float _S1172 = stretched_0.y;
    float lengthSquared_0 = _S1171 * _S1171 + _S1172 * _S1172;
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {
        t1_0 = float3(- _S1172, _S1171, 0.0f) * rsqrt(lengthSquared_0);
    }
    else
    {
        t1_0 = float3(1.0f, 0.0f, 0.0f);
    }
    float r_11 = sqrt(u_2.x);
    float phi_0 = 6.2831854820251465f * u_2.y;
    float p1_0 = r_11 * cos(phi_0);
    float s_6 = 0.5f * (1.0f + stretched_0.z);
    float _S1173 = 1.0f - p1_0 * p1_0;
    float p2_0 = (1.0f - s_6) * sqrt(max(_S1173, 0.0f)) + s_6 * (r_11 * sin(phi_0));
    float3 normal_30 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S1173 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_30.x, alpha_0 * normal_30.y, max(normal_30.z, 9.99999997475242708e-07f)));
}

float3 LightAttenuation_0(uint lightIndex_7, LightData_0 light_21, float3 position_38, float3 geometryNormal_8, out float3 toLight_12)
{
    float attenuation_6 = LightFalloff_0(light_21, position_38, toLight_12);
    if(attenuation_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 _S1174 = ShadowFactor_0(lightIndex_7, light_21, position_38, geometryNormal_8, toLight_12);
    return attenuation_6 * _S1174;
}

float3 SeaBelowLocal_0(Surface_0 surface_5, float3 z_4, float3 direction_21)
{
    float along_6 = dot(z_4, direction_21);
    if((surface_5.anisotropy_2) > 0.0f)
    {
        return float3(dot(surface_5.anisotropyT_0, direction_21), dot(surface_5.anisotropyB_0, direction_21), along_6);
    }
    return float3(sqrt(max(1.0f - along_6 * along_6, 0.0f)), 0.0f, along_6);
}

float OceanLobeSeen_0(float2 alphas_0, float3 direction_22)
{
    float z_5 = abs(direction_22.z);
    if(z_5 <= 0.0f)
    {
        return 0.0f;
    }
    float _S1175 = alphas_0.x;
    float _S1176 = direction_22.x;
    float _S1177 = alphas_0.y;
    float _S1178 = direction_22.y;
    float across_7 = sqrt(_S1175 * _S1175 * _S1176 * _S1176 + _S1177 * _S1177 * _S1178 * _S1178);
    if(across_7 <= (9.99999971718068537e-10f * z_5))
    {
        return 1.0f;
    }
    float a_7 = z_5 / across_7;
    return 1.0f / (1.0f + max(OceanNormalCdf_0(a_7 * sqrt(2.0f)) - 1.0f + exp(- a_7 * a_7) / (2.0f * a_7 * sqrt(3.1415927410125732f)), 0.0f));
}

float OceanLobeDistribution_0(float2 alphas_1, float3 m_1)
{
    float _S1179 = m_1.z;
    if(_S1179 <= 0.0f)
    {
        return 0.0f;
    }
    float z2_0 = _S1179 * _S1179;
    float _S1180 = m_1.x;
    float _S1181 = alphas_1.x;
    float _S1182 = m_1.y;
    float _S1183 = alphas_1.y;
    return exp(- ((_S1180 * _S1180 / (_S1181 * _S1181) + _S1182 * _S1182 / (_S1183 * _S1183)) / z2_0)) / (3.1415927410125732f * _S1181 * _S1183 * z2_0 * z2_0);
}

float OceanFresnelOut_0(float cosine_7)
{
    float sine_2 = sqrt(max(1.0f - cosine_7 * cosine_7, 0.0f)) * 1.3400000333786011f;
    if(sine_2 >= 1.0f)
    {
        return 1.0f;
    }
    float cosineOut_1 = sqrt(1.0f - sine_2 * sine_2);
    float _S1184 = 1.3400000333786011f * cosine_7;
    float s_7 = (_S1184 - cosineOut_1) / (_S1184 + cosineOut_1);
    float _S1185 = 1.3400000333786011f * cosineOut_1;
    float p_5 = (_S1185 - cosine_7) / (_S1185 + cosine_7);
    return 0.5f * (s_7 * s_7 + p_5 * p_5);
}

float CloudShaftAt_0(uint _S1186, int _S1187, float3 _S1188, float3 _S1189)
{
    float _S1190;
    if((gSetModelInstances_gAerialPerspectiveData_0[_S1186][_S1187].cloudShafts_0) != 0U)
    {
        _S1190 = CloudShadowAt_0(_S1186, _S1187, _S1188, _S1189);
    }
    else
    {
        _S1190 = 1.0f;
    }
    return _S1190;
}

void FogToSkyFrom_0(uint _S1191, int _S1192, float3 _S1193, float3 _S1194, float _S1195, out float3 _S1196, out float3 _S1197)
{
    FogToSky_0(_S1191, _S1192, _S1193, _S1194.y, _S1195, CloudShaftAt_0(_S1191, _S1192, _S1194, gSetModelInstances_gAerialPerspectiveData_0[_S1191][_S1192].sun_0.xyz), _S1196, _S1197);
    return;
}

bool EnvironmentUnderWater_0(int _S1198, float3 _S1199, float3 _S1200, out float3 _S1201)
{
    _S1201 = (float3)0.0f;
    if(Skipped_0(4096U))
    {
        return false;
    }
    uint _S1202 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1203 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1203[int(0)].present_0) == 0U)
    {
        return false;
    }
    float _S1204 = LightWaterDepth_0(_S1202, int(0), _S1199);
    bool _S1205;
    if(gLightWaterKnown_0)
    {
        _S1205 = all(_S1199 == gLightWaterAt_0);
    }
    else
    {
        _S1205 = false;
    }
    if(!_S1205)
    {
        _S1205 = (_S1200.y) >= 0.0f;
    }
    else
    {
        _S1205 = false;
    }
    if(_S1205)
    {
        _S1205 = _S1204 <= (_S1203[int(0)].seaHeight_0);
    }
    else
    {
        _S1205 = false;
    }
    if(_S1205)
    {
        return false;
    }
    if(!(_S1204 > 0.0f))
    {
        return false;
    }
    _S1201 = OceanEnvironmentAt_0(_S1202, int(0), _S1204, _S1200);
    return true;
}

float3 ReflectionPredictedEnvironment_0(int _S1206, uint _S1207, int _S1208, float3 _S1209, float3 _S1210, float _S1211, bool _S1212)
{
    float3 _S1213 = EnvironmentRadiance_1(_S1206, _S1210, _S1211);
    float3 fogLight_1;
    float3 fogTransmittance_1;
    FogToSkyFrom_0(_S1207, _S1208, _S1210, _S1209, _S1211, fogLight_1, fogTransmittance_1);
    float3 _S1214 = _S1213 * fogTransmittance_1 + fogLight_1;
    float3 under_5;
    bool _S1215;
    if(_S1212)
    {
        bool _S1216 = EnvironmentUnderWater_0(_S1206, _S1209, _S1210, under_5);
        _S1215 = _S1216;
    }
    else
    {
        _S1215 = false;
    }
    float3 predicted_0;
    if(_S1215)
    {
        predicted_0 = under_5;
    }
    else
    {
        predicted_0 = _S1214;
    }
    return predicted_0;
}

float3 SeaBelowSky_0(int _S1217, uint _S1218, int _S1219, float3 _S1220, float3 _S1221, float _S1222)
{
    return ReflectionPredictedEnvironment_0(_S1217, _S1218, _S1219, _S1220, _S1221, _S1222, false);
}

float3 ShadeSeaBelow_0(Surface_0 surface_6, float3 view_29, float3 position_39, float foam_1)
{
    uint frameIndex_7 = gPushConstants_0.frameIndex_0;
    float3 up_1 = - surface_6.geometryNormal_7;
    float roughness_14 = surface_6.roughness_11;
    float _S1223 = max(roughness_14 * roughness_14, 0.0010000000474974513f);
    float _S1224 = max(dot(surface_6.normal_29, view_29), 9.9999997473787516e-05f);
    StructuredBuffer<OceanData_0 > _S1225 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    uint debugView_2 = DebugView_0();
    gShadingAway_0 = surface_6.geometryNormal_7.xz;
    float reflectedShare_0 = EnvironmentBrdfTexel_0(surface_6.roughness_11, _S1224).w;
    float3 _S1226 = - view_29;
    float3 _S1227 = OceanEnvironmentAt_0(gPushConstants_0.frameIndex_0, int(0), 0.0f, DominantDirection_0(surface_6.normal_29, reflect(_S1226, surface_6.normal_29), surface_6.roughness_11));
    float throughShare_0 = 1.0f - reflectedShare_0;
    float3 through_4 = refract(_S1226, surface_6.normal_29, 1.3400000333786011f);
    float _S1228 = dot(through_4, surface_6.normal_29);
    float3 through_5;
    float throughRoughness_0;
    if(_S1228 < 0.0f)
    {
        float _S1229 = sqrt(min(_S1223 * 0.5f * (1.3400000333786011f * _S1224 / max(- _S1228, 9.9999997473787516e-05f) - 1.0f), 1.0f));
        through_5 = through_4;
        throughRoughness_0 = _S1229;
    }
    else
    {
        through_5 = normalize(surface_6.normal_29 * _S1224 - view_29);
        throughRoughness_0 = 1.0f;
    }
    float3 _S1230 = SeaBelowSky_0(int(0), frameIndex_7, int(0), position_39, through_5, throughRoughness_0);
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
            sky_1 = _S1230 * (1.0f - tracedShare_0);
        }
        else
        {
            sky_1 = _S1230;
        }
    }
    else
    {
        tracedShare_0 = 0.0f;
        sky_1 = _S1230;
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
    float _S1231 = 1.0f - foam_1;
    float3 water_1 = _S1231 * surface_6.occlusion_1 * (reflectedShare_0 * _S1227 + throughShare_0 * 1.7956000566482544f * sky_1);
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
    float2 alphas_2 = (float2)_S1223;
    if((surface_6.anisotropy_2) > 0.0f)
    {
        alphas_2[int(0)] = lerp(_S1223, 1.0f, surface_6.anisotropy_2 * surface_6.anisotropy_2);
    }
    float2 _S1232 = max(alphas_2, (float2)sqrt(2.0f * _S1225[int(0)].slopeVariance_0));
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1233 = ClusterLights_0(position_39, clusterFirst_1, clusterCount_1);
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
        if(_S1233)
        {
            lightIt_2 = gSetModelInstances_gClusterLights_0[frameIndex_7].Load(clusterFirst_1 + clusterIt_1);
        }
        else
        {
            lightIt_2 = clusterIt_1;
        }
        LightData_0 light_22 = gSetModelInstances_gLights_0.Load(lightIt_2);
        float3 toLight_13;
        float _S1234 = LightFalloff_0(light_22, position_39, toLight_13);
        if(_S1234 <= 0.0f)
        {
            clusterIt_1 = clusterIt_1 + 1U;
            continue;
        }
        float3 _S1235 = (float3)0.0f;
        float3 attenuation_7;
        float3 lit_12;
        float both_1;
        if((dot(toLight_13, up_1)) > 0.0f)
        {
            float3 _S1236 = LightAttenuation_0(lightIt_2, light_22, position_39, up_1, toLight_13);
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
                float _S1237 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, view_29));
                float _S1238 = OceanLobeSeen_0(_S1232, SeaBelowLocal_0(surface_6, up_1, toLight_13));
                bool _S1239;
                if(_S1237 > 0.0f)
                {
                    _S1239 = _S1238 > 0.0f;
                }
                else
                {
                    _S1239 = false;
                }
                if(_S1239)
                {
                    both_1 = 1.0f / (1.0f / _S1237 + 1.0f / _S1238 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                float denominator_0 = iDotH_0 + 1.3400000333786011f * oDotH_0;
                attenuation_7 = (float3)(_S1231 * iDotH_0 * - oDotH_0 / _S1224 * 1.7956000566482544f * (1.0f - OceanFresnelIn_0(iDotH_0)) * both_1 * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, facet_1)) / max(denominator_0 * denominator_0, 9.99999993922529029e-09f));
            }
            else
            {
                attenuation_7 = _S1235;
            }
            float3 lit_13 = attenuation_7 + foam_1 * 0.60000002384185791f / 3.1415927410125732f * dot(toLight_13, up_1);
            attenuation_7 = _S1236;
            lit_12 = lit_13;
        }
        else
        {
            float3 _S1240 = LightAttenuationWater_1(lightIt_2, light_22, position_39, surface_6.geometryNormal_7, toLight_13);
            if((dot(surface_6.normal_29, toLight_13)) > 0.0f)
            {
                float3 halfway_0 = normalize(toLight_13 + view_29);
                float _S1241 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_29, view_29));
                float _S1242 = OceanLobeSeen_0(_S1232, SeaBelowLocal_0(surface_6, surface_6.normal_29, toLight_13));
                if(_S1241 > 0.0f)
                {
                    shown_3 = _S1242 > 0.0f;
                }
                else
                {
                    shown_3 = false;
                }
                if(shown_3)
                {
                    both_1 = 1.0f / (1.0f / _S1241 + 1.0f / _S1242 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                attenuation_7 = (float3)(_S1231 * OceanFresnelOut_0(saturate(dot(view_29, halfway_0))) * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_29, halfway_0)) * both_1 / (4.0f * _S1224));
            }
            else
            {
                attenuation_7 = _S1235;
            }
            float3 lit_14 = attenuation_7 + foam_1 * 0.40000000596046448f / 3.1415927410125732f * saturate(- dot(toLight_13, up_1));
            attenuation_7 = _S1240;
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
    bool _S1243 = (IsHelperLane());
    return _S1243;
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
        return surface_7.normal_29;
    }
    if((surface_7.sea_3) > 0.0f)
    {
        float _S1244 = surface_7.roughness_11;
        float _S1245 = max(_S1244 * _S1244, 0.0010000000474974513f);
        float alphaT_0 = lerp(_S1245, 1.0f, surface_7.anisotropy_2 * surface_7.anisotropy_2);
        float sigma_2 = sqrt(0.5f * max(alphaT_0 * alphaT_0 - _S1245 * _S1245, 0.0f));
        float along_7 = dot(surface_7.anisotropyT_0, view_30);
        float _S1246 = abs(along_7);
        if((sigma_2 * _S1246) < 9.99999997475242708e-07f)
        {
            return surface_7.normal_29;
        }
        return normalize(surface_7.normal_29 + float(sign(along_7)) * OceanSeenSlope_0(sigma_2, max(dot(surface_7.normal_29, view_30), 0.0f) / _S1246) * surface_7.anisotropyT_0);
    }
    float bend_0 = 1.0f - surface_7.anisotropy_2 * (1.0f - surface_7.roughness_11);
    return normalize(lerp(cross(cross(surface_7.anisotropyB_0, view_30), surface_7.anisotropyB_0), surface_7.normal_29, (float3)(bend_0 * bend_0 * bend_0 * bend_0)));
}

float3 ClearcoatReflected_0(Surface_0 surface_8, float3 view_31, out float strength_3)
{
    strength_3 = surface_8.occlusion_1 * surface_8.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, surface_8.clearcoatRoughness_0, max(dot(surface_8.clearcoatNormal_0, view_31), 9.9999997473787516e-05f)).y;
    return DominantDirection_0(surface_8.clearcoatNormal_0, reflect(- view_31, surface_8.clearcoatNormal_0), surface_8.clearcoatRoughness_0);
}

float3 EnvironmentSpecular_0(Surface_0 surface_9, float3 view_32)
{
    float _S1247 = max(dot(surface_9.normal_29, view_32), 9.9999997473787516e-05f);
    if((surface_9.seaFoam_0) > 0.0f)
    {
        float3 texel_3 = EnvironmentBrdfTexel_0(surface_9.roughness_11, _S1247).xyz;
        return surface_9.f90_3 * texel_3.z * SpecularEnergyCompensation_0(surface_9.f0_4, texel_3.xy);
    }
    return lerp(EnvironmentBrdf_0(surface_9.f0_4, surface_9.f90_3, surface_9.roughness_11, _S1247), surface_9.iridescenceFresnel_0, (float3)surface_9.iridescence_1);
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
    float3 _S1248 = ClearcoatReflected_0(surface_10, view_33, coatStrength_0);
    coat_0 = _S1248;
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
    float _S1249;
    if(traced_1)
    {
        _S1249 = TracedShare_1(surface_10.roughness_11, Luminance_0(EnvironmentSpecular_0(surface_10, view_33)) * surface_10.occlusion_1);
    }
    else
    {
        _S1249 = 0.0f;
    }
    baseShare_0 = _S1249;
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
        _S1249 = TracedShare_1(surface_10.clearcoatRoughness_0, coatStrength_0);
    }
    else
    {
        _S1249 = 0.0f;
    }
    coatShare_0 = _S1249;
    return;
}

float3 TransmittedRay_0(float3 normal_31, float3 view_34, float ior_2)
{
    float3 _S1250 = - view_34;
    float3 ray_2 = refract(_S1250, normal_31, 1.0f / max(ior_2, 9.9999997473787516e-05f));
    float3 ray_3;
    if((dot(ray_2, ray_2)) == 0.0f)
    {
        ray_3 = _S1250;
    }
    else
    {
        ray_3 = ray_2;
    }
    return normalize(ray_3);
}

bool TransmissionSolid_0(float thickness_2)
{
    bool _S1251;
    if(thickness_2 > 0.0f)
    {
        _S1251 = true;
    }
    else
    {
        _S1251 = ((gPushConstants_0.traced_0) & 16U) != 0U;
    }
    return _S1251;
}

float3 TransmittedLobeRay_0(float3 normal_32, float3 view_35, float roughness_17, float ior_3, bool solid_0, uint sample_5)
{
    float3 sharp_0 = TransmittedRay_0(normal_32, view_35, ior_3);
    float _S1252 = max(roughness_17 * roughness_17, 0.0010000000474974513f);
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
    float3 local_2 = normalize(float3(dot(view_35, tangent_4), dot(view_35, bitangent_1), max(dot(view_35, normal_32), 9.9999997473787516e-05f)));
    float2 u_3 = TracedRandom_0(gFragmentPixel_0, TracedFrame_0() * 3U + sample_5);
    u_3[int(0)] = u_3[int(0)] * 0.97000002861022949f;
    float3 h_1 = TracedVisibleNormal_0(local_2, _S1252, u_3);
    float3 _S1253 = - view_35;
    float3 into_1 = refract(_S1253, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_32), 1.0f / max(ior_3, 9.9999997473787516e-05f));
    bool _S1254;
    if((dot(into_1, into_1)) == 0.0f)
    {
        _S1254 = true;
    }
    else
    {
        _S1254 = (dot(into_1, normal_32)) >= 0.0f;
    }
    if(_S1254)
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
    float3 through_6 = refract(into_2, normal_32, ior_3);
    if((dot(through_6, through_6)) == 0.0f)
    {
        into_0 = _S1253;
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

float TransmittedInView_0(float3 _S1255, uint _S1256, uint _S1257, out float2 _S1258)
{
    float4 clip_18 = mul(gSetView_gViewData_0[_S1256][_S1257].viewProjection_1, float4(_S1255, 1.0f));
    float _S1259 = clip_18.w;
    float2 _S1260;
    if(_S1259 > 0.0f)
    {
        _S1260 = clip_18.xy / _S1259 * 0.5f + 0.5f;
    }
    else
    {
        _S1260 = (float2)-1.0f;
    }
    _S1258 = _S1260;
    float2 _S1261 = min(_S1260, 1.0f - _S1260);
    return saturate(min(_S1261.x, _S1261.y) / 0.05000000074505806f);
}

bool TransmittedTraced_0(float3 normal_33, float3 view_36, float3 position_40, float roughness_19, float ior_5, float thickness_3, uint viewId_5, uint sample_6, out float3 direction_23)
{
    float3 ray_4 = TransmittedRay_0(normal_33, view_36, ior_5);
    direction_23 = TransmittedLobeRay_0(normal_33, view_36, roughness_19, ior_5, TransmissionSolid_0(thickness_3), sample_6);
    float2 local_3;
    bool _S1262;
    if(TracedRefractionsOn_0())
    {
        _S1262 = !TracedGlossyHere_0();
    }
    else
    {
        _S1262 = false;
    }
    if(_S1262)
    {
        if((TransmittedTracedShare_0(roughness_19, ior_5)) > 0.0f)
        {
            _S1262 = true;
        }
        else
        {
            _S1262 = (TransmittedInView_0(position_40 + ray_4 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_3)) < 1.0f;
        }
    }
    else
    {
        _S1262 = false;
    }
    return _S1262;
}

struct TracedCone_0
{
    float width_3;
    float spread_13;
};

TracedCone_0 TracedPixelCone_0(float3 position_41)
{
    StructuredBuffer<ViewData_0 > _S1263 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1264 = gShadingViewId_0;
    float4 clip_19 = mul(_S1263[_S1264].viewProjection_1, float4(position_41, 1.0f));
    float3 ndc_3 = clip_19.xyz / clip_19.w;
    float4 beside_2 = mul(_S1263[_S1264].inverseViewProjection_1, float4(ndc_3.x, ndc_3.y + 2.0f / max(_S1263[_S1264].viewport_0.w, 1.0f), ndc_3.z, 1.0f));
    TracedCone_0 cone_3;
    float _S1265 = max(distance(beside_2.xyz / beside_2.w, position_41), 9.99999997475242708e-07f);
    cone_3.width_3 = _S1265;
    cone_3.spread_13 = _S1265 / max(distance(_S1263[_S1264].eyePosition_0.xyz, position_41), 9.99999997475242708e-07f);
    return cone_3;
}

float3 TracedAboveGeometry_0(float3 direction_24, float3 geometryNormal_9)
{
    float below_9 = dot(direction_24, geometryNormal_9) - 0.019999999552965164f;
    float3 _S1266;
    if(below_9 < 0.0f)
    {
        _S1266 = normalize(direction_24 - geometryNormal_9 * below_9);
    }
    else
    {
        _S1266 = direction_24;
    }
    return _S1266;
}

float GlassRounding_0(float3 position_42, float3 origin_13)
{
    float3 _S1267 = max(abs(position_42), abs(origin_13));
    return 9.9999997473787516e-06f * max(max(_S1267.x, max(_S1267.y, _S1267.z)), 1.0f);
}

uint GlassSurfaceCount_0()
{
    uint count_5 = ((gPushConstants_0.traced_0) >> 10U) & 15U;
    uint _S1268;
    if(count_5 == 0U)
    {
        _S1268 = 8U;
    }
    else
    {
        _S1268 = min(count_5, 15U);
    }
    return _S1268;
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
    float3 normal_34;
    float3 view_37;
    float alpha_1;
    float push_0;
    float3 through_7;
    float3 direction_25;
    bool drawn_3;
};

TracedLobe_0 TracedLobeNone_0()
{
    TracedLobe_0 lobe_1;
    float3 _S1269 = (float3)0.0f;
    lobe_1.position_43 = _S1269;
    float3 _S1270 = float3(0.0f, 0.0f, 1.0f);
    lobe_1.geometryNormal_10 = _S1270;
    lobe_1.normal_34 = _S1270;
    lobe_1.view_37 = _S1270;
    lobe_1.alpha_1 = 1.0f;
    lobe_1.push_0 = 0.0f;
    lobe_1.through_7 = _S1269;
    lobe_1.direction_25 = _S1270;
    lobe_1.drawn_3 = false;
    return lobe_1;
}

static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;

struct TracedIndirectRequest_0
{
    bool wanted_0;
    float3 position_44;
    float3 normal_35;
    float3 direction_26;
    float roughness_20;
    float3 nearNormal_0;
    float nearBias_0;
    float width_4;
    float3 diffuse_1;
    float3 specular_2;
};

TracedIndirectRequest_0 TracedIndirectNone_0()
{
    float3 _S1271 = (float3)0.0f;
    TracedIndirectRequest_0 request_0;
    request_0.wanted_0 = false;
    request_0.position_44 = _S1271;
    request_0.normal_35 = _S1271;
    request_0.direction_26 = _S1271;
    request_0.roughness_20 = 0.0f;
    request_0.nearNormal_0 = _S1271;
    request_0.nearBias_0 = 0.0f;
    request_0.width_4 = 0.0f;
    request_0.diffuse_1 = _S1271;
    request_0.specular_2 = _S1271;
    request_0.wanted_0 = false;
    return request_0;
}

bool GlassReflectionsOn_0()
{
    bool _S1272;
    if(!Skipped_0(1024U))
    {
        _S1272 = ((gPushConstants_0.traced_0) & 262144U) != 0U;
    }
    else
    {
        _S1272 = false;
    }
    return _S1272;
}

float TracedConeLevel_0(TextureView_0 view_38, float4  texCoords_0[int(3)], float worldArea_0, float width_5)
{
    float2 uv0_0 = ViewTexCoord_0(view_38, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_38, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_38, texCoords_0[int(2)]);
    float _S1273 = uv0_0.x;
    float _S1274 = uv0_0.y;
    float uvArea_0 = abs((uv1_1.x - _S1273) * (uv2_0.y - _S1274) - (uv2_0.x - _S1273) * (uv1_1.y - _S1274)) * 0.5f;
    uint textureWidth_0;
    uint textureHeight_0;
    uint levels_0;
    gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(view_38.textureId_0)].GetDimensions(0U, textureWidth_0, textureHeight_0, levels_0);
    return log2(max(width_5 * sqrt(uvArea_0 * float(textureWidth_0) * float(textureHeight_0) / max(worldArea_0, 9.999999960041972e-13f)), 1.0f)) + gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0;
}

float4 TracedSample_0(uint viewId_6, float4  texCoords_1[int(3)], float3 weights_2, float worldArea_1, float width_6)
{
    TextureView_0 view_39 = gSetMaterial_gTextureViews_0.Load(viewId_6);
    float2 _S1275 = ViewTexCoord_0(view_39, texCoords_1[int(0)] * weights_2.x + texCoords_1[int(1)] * weights_2.y + texCoords_1[int(2)] * weights_2.z);
    float _S1276 = TracedConeLevel_0(view_39, texCoords_1, worldArea_1, width_6);
    float4 _S1277 = SampleViewLevel_0(view_39, _S1275, _S1276);
    return _S1277;
}

uint ShadowHash_0(uint2 v_8)
{
    uint2 _S1278 = v_8 * 1664525U + 1013904223U;
    uint2 _S1279 = _S1278;
    _S1279[int(0)] = _S1279[int(0)] + _S1278.y * 1664525U;
    _S1279[int(1)] = _S1279[int(1)] + _S1279.x * 1664525U;
    uint2 _S1280 = _S1279 ^ (_S1279 >> 16U);
    _S1279 = _S1280;
    _S1279[int(0)] = _S1279[int(0)] + _S1280.y * 1664525U;
    _S1279[int(1)] = _S1279[int(1)] + _S1279.x * 1664525U;
    uint2 _S1281 = _S1279 ^ (_S1279 >> 16U);
    _S1279 = _S1281;
    return (_S1281.x) ^ (_S1281.y);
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
    uint _S1282 = this_0.state_0 * 747796405U + 2891336453U;
    this_0.state_0 = _S1282;
    uint word_1 = ((_S1282 >> ((_S1282 >> 28U) + 4U)) ^ _S1282) * 277803737U;
    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}

float3 TracedLobeReflection_0(float3 normal_36, float3 view_40, float alpha_2, float2 u_4)
{
    float3 _S1283;
    if((abs(normal_36.z)) < 0.99900001287460327f)
    {
        _S1283 = cross(float3(0.0f, 0.0f, 1.0f), normal_36);
    }
    else
    {
        _S1283 = cross(float3(1.0f, 0.0f, 0.0f), normal_36);
    }
    float3 tangent_5 = normalize(_S1283);
    float3 bitangent_2 = cross(normal_36, tangent_5);
    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_40, tangent_5), dot(view_40, bitangent_2), max(dot(view_40, normal_36), 9.9999997473787516e-05f))), alpha_2, u_4);
    float3 _S1284 = - view_40;
    float3 direction_27 = reflect(_S1284, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_36);
    if((dot(direction_27, normal_36)) > 0.0f)
    {
        _S1283 = direction_27;
    }
    else
    {
        _S1283 = reflect(_S1284, normal_36);
    }
    return _S1283;
}

struct GlassPath_0
{
    float3 origin_14;
    float3 direction_28;
    float3 throughput_0;
    bool inside_2;
    float3 attenuationColor_2;
    float attenuationDistance_1;
};

bool TracedMirror_0(inout GlassPath_0 path_0, BvhHit_0 hit_13, uint bounce_3, float coneWidth_0, out TracedLobe_0 lobe_2)
{
    lobe_2 = TracedLobeNone_0();
    bool _S1285;
    if(!BvhHitSomething_0(hit_13))
    {
        _S1285 = true;
    }
    else
    {
        _S1285 = hit_13.capped_0;
    }
    if(_S1285)
    {
        _S1285 = true;
    }
    else
    {
        if(!hit_13.frontFace_0)
        {
            _S1285 = ((hit_13.flags_3) & 1U) == 0U;
        }
        else
        {
            _S1285 = false;
        }
    }
    if(_S1285)
    {
        return false;
    }
    uint _S1286 = (hit_13.flags_3) >> 8U;
    float _S1287 = gSetMaterial_gMaterialData_0[_S1286].metallic_0;
    if((gSetMaterial_gMaterialData_0[_S1286].metallic_0) < 0.5f)
    {
        _S1285 = true;
    }
    else
    {
        _S1285 = ((gSetMaterial_gMaterialData_0[_S1286].flags_0) & 512U) != 0U;
    }
    if(_S1285)
    {
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S1288 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1289 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1290 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 2U));
    float _S1291 = hit_13.barycentrics_0.x;
    float _S1292 = hit_13.barycentrics_0.y;
    float _S1293 = 1.0f - _S1291 - _S1292;
    float3 weights_3 = float3(_S1293, _S1291, _S1292);
    float4  texCoords_2[int(3)] = { _S1288.texCoord01_0, _S1289.texCoord01_0, _S1290.texCoord01_0 };
    float3  positions_0[int(3)];
    positions_0[int(0)] = _S1288.position_0;
    positions_0[int(1)] = _S1289.position_0;
    positions_0[int(2)] = _S1290.position_0;
    float3 view_41 = - path_0.direction_28;
    float3 geometryNormal_11;
    if((dot(hit_13.normal_2, view_41)) >= 0.0f)
    {
        geometryNormal_11 = hit_13.normal_2;
    }
    else
    {
        geometryNormal_11 = - hit_13.normal_2;
    }
    float3 normal_37;
    if((hit_13.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_7 = gSetModelInstances_gModelInstances_0[gPushConstants_0.frameIndex_0].Load(hit_13.modelInstance_0);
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
            positions_0[cornerIt_4] = mul(instance_7.modelTransform_0, float4(positions_0[cornerIt_4], 1.0f)).xyz;
            cornerIt_4 = cornerIt_4 + 1U;
        }
        float3 interpolated_0 = _S1288.normal_1 * _S1293 + _S1289.normal_1 * _S1291 + _S1290.normal_1 * _S1292;
        if((dot(interpolated_0, interpolated_0)) > 9.99999993922529029e-09f)
        {
            float3 placed_0 = normalize(mul(instance_7.inverseTransposeModelTransform_0, float4(interpolated_0, 0.0f)).xyz);
            if((dot(placed_0, geometryNormal_11)) < 0.0f)
            {
                normal_37 = - placed_0;
            }
            else
            {
                normal_37 = placed_0;
            }
        }
        else
        {
            normal_37 = geometryNormal_11;
        }
    }
    else
    {
        normal_37 = geometryNormal_11;
    }
    float worldArea_2 = length(cross(positions_0[int(1)] - positions_0[int(0)], positions_0[int(2)] - positions_0[int(0)])) * 0.5f;
    float roughness_21 = gSetMaterial_gMaterialData_0[_S1286].roughness_0;
    uint _S1294 = gSetMaterial_gMaterialData_0[_S1286].flags_0;
    float metallic_4;
    float roughness_22;
    if(((gSetMaterial_gMaterialData_0[_S1286].flags_0) & 32U) != 0U)
    {
        float4 _S1295 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1286].metallicRoughnessView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        float2 sample_7 = _S1295.xy;
        float roughness_23 = roughness_21 * sample_7.x;
        metallic_4 = _S1287 * sample_7.y;
        roughness_22 = roughness_23;
    }
    else
    {
        metallic_4 = _S1287;
        roughness_22 = roughness_21;
    }
    if(metallic_4 < 0.5f)
    {
        _S1285 = true;
    }
    else
    {
        _S1285 = roughness_22 > 0.44999998807907104f;
    }
    if(_S1285)
    {
        return false;
    }
    float3 color_11 = (_S1288.color_1.xyz * _S1293 + _S1289.color_1.xyz * _S1291 + _S1290.color_1.xyz * _S1292) * gSetMaterial_gMaterialData_0[_S1286].color_0.xyz;
    float3 color_12;
    if((_S1294 & 1U) != 0U)
    {
        float4 _S1296 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1286].baseColorView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        color_12 = color_11 * _S1296.xyz;
    }
    else
    {
        color_12 = color_11;
    }
    float3 position_45 = path_0.origin_14 + path_0.direction_28 * hit_13.t_0;
    float3 specular_3 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_12, (float3)metallic_4), 1.0f, roughness_22, max(dot(normal_37, view_41), 9.9999997473787516e-05f));
    float _S1297 = max(roughness_22 * roughness_22, 0.0010000000474974513f);
    EmitterRandom_0 random_4 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_3 * 40503U, 42319U), TracedFrame_0());
    float _S1298 = EmitterRandom_Next_0(random_4);
    float _S1299 = EmitterRandom_Next_0(random_4);
    float2 u_5 = float2(_S1298, _S1299);
    path_0.throughput_0 = path_0.throughput_0 * specular_3;
    path_0.direction_28 = TracedAboveGeometry_0(TracedLobeReflection_0(normal_37, view_41, _S1297, u_5), geometryNormal_11);
    path_0.origin_14 = position_45 + geometryNormal_11 * max(9.9999997473787516e-05f * hit_13.t_0, 9.9999997473787516e-05f);
    lobe_2.position_43 = position_45;
    lobe_2.geometryNormal_10 = geometryNormal_11;
    lobe_2.normal_34 = normal_37;
    lobe_2.view_37 = view_41;
    lobe_2.alpha_1 = _S1297;
    lobe_2.through_7 = path_0.throughput_0;
    lobe_2.direction_25 = path_0.direction_28;
    lobe_2.drawn_3 = true;
    return true;
}

float3 GlassPlacedNormal_0(float3 vertexNormal_0, BvhHit_0 glass_1, uint frameIndex_8)
{
    float3 normal_38;
    if((glass_1.normalInstance_0) != 4294967295U)
    {
        float3 normal_39 = normalize(mul(gSetModelInstances_gModelInstances_0[frameIndex_8].Load(glass_1.normalInstance_0).inverseTransposeModelTransform_0, float4(vertexNormal_0, 0.0f)).xyz);
        float _S1300 = dot(normal_39, glass_1.normal_2);
        if(_S1300 > 0.0f)
        {
            normal_38 = normal_39;
        }
        else
        {
            if(_S1300 < 0.0f)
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
    ModelInstance_0 _S1301 = gSetModelInstances_gModelInstances_0[frameIndex_9].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S1301.modelTransform_0[int(0)].xyz, _S1301.modelTransform_0[int(1)].xyz, _S1301.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}

struct GlassSurface_0
{
    float3 position_46;
    float3 normal_40;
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

GlassSurface_0 GlassSurfaceAt_0(float3 origin_15, float3 direction_29, BvhHit_0 glass_3, uint frameIndex_10)
{
    GlassSurface_0 surface_11;
    surface_11.position_46 = origin_15 + direction_29 * glass_3.t_0;
    surface_11.material_0 = gSetMaterial_gMaterialData_0.Load((glass_3.flags_3) >> 8U);
    float3 _S1302 = float3(1.0f - glass_3.barycentrics_0.x - glass_3.barycentrics_0.y, glass_3.barycentrics_0);
    surface_11.texCoord01_9 = (float4)0.0f;
    float3 _S1303 = (float3)0.0f;
    float3  normals_1[int(3)];
    float3  positions_2[int(3)];
    surface_11.vertexColor_0 = _S1303;
    uint cornerIt_5 = 0U;
    float3 vertexNormal_1 = _S1303;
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
        surface_11.texCoord01_9 = surface_11.texCoord01_9 + corner_5.texCoord01_0 * _S1302[cornerIt_5];
        normals_1[cornerIt_5] = corner_5.normal_1;
        positions_2[cornerIt_5] = corner_5.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_5.normal_1 * _S1302[cornerIt_5];
        surface_11.vertexColor_0 = surface_11.vertexColor_0 + corner_5.color_1.xyz * _S1302[cornerIt_5];
        cornerIt_5 = cornerIt_5 + 1U;
        vertexNormal_1 = vertexNormal_2;
    }
    surface_11.normal_40 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_10);
    bool _S1304 = GlassFlat_0(normals_1, positions_2, surface_11.radius_5);
    bool _S1305;
    if(_S1304)
    {
        _S1305 = true;
    }
    else
    {
        _S1305 = (glass_3.normalInstance_0) == 4294967295U;
    }
    surface_11.flat_0 = _S1305;
    if(_S1305)
    {
        surface_11.radius_5 = 1.00000001504746622e+30f;
    }
    else
    {
        surface_11.radius_5 = surface_11.radius_5 * GlassPlacedScale_0(glass_3, frameIndex_10);
    }
    surface_11.normalInstance_1 = glass_3.normalInstance_0;
    float _S1306 = max(surface_11.material_0.specularColor_0.w, 1.0f);
    surface_11.ior_6 = _S1306;
    float _S1307 = (_S1306 - 1.0f) / (_S1306 + 1.0f);
    surface_11.f0_5 = _S1307 * _S1307;
    surface_11.eps_0 = GlassRounding_0(surface_11.position_46, origin_15);
    return surface_11;
}

bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_12, uint frameIndex_11, bool alongPath_0)
{
    if(path_1.inside_2)
    {
        if(alongPath_0)
        {
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_14, surface_12.position_46));
        }
        float3 refracted_0 = refract(path_1.direction_28, surface_12.normal_40, surface_12.ior_6);
        if((dot(refracted_0, refracted_0)) == 0.0f)
        {
            path_1.direction_28 = reflect(path_1.direction_28, surface_12.normal_40);
            path_1.origin_14 = surface_12.position_46 + surface_12.normal_40 * surface_12.eps_0;
            return true;
        }
        float3 refracted_1 = normalize(refracted_0);
        path_1.throughput_0 = path_1.throughput_0 * (1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(refracted_1, - surface_12.normal_40))).x);
        path_1.direction_28 = refracted_1;
        path_1.origin_14 = surface_12.position_46 - surface_12.normal_40 * surface_12.eps_0;
        path_1.inside_2 = false;
        return true;
    }
    float3 color_13 = surface_12.material_0.color_0.xyz * surface_12.vertexColor_0;
    float3 color_14;
    if(((surface_12.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.baseColorView_0);
        float4 _S1308 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_12.texCoord01_9), 0.0f);
        color_14 = color_13 * _S1308.xyz;
    }
    else
    {
        color_14 = color_13;
    }
    float metallic_5;
    if(((surface_12.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.metallicRoughnessView_0);
        float4 _S1309 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_12.texCoord01_9), 0.0f);
        metallic_5 = surface_12.material_0.metallic_0 * _S1309.y;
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
        float4 _S1310 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_12.texCoord01_9), 0.0f);
        transmission_1 = transmission_1 * _S1310.x;
    }
    float _S1311 = 1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(- path_1.direction_28, surface_12.normal_40))).x;
    float3 _S1312 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_14 * _S1311);
    path_1.throughput_0 = _S1312;
    if(all(_S1312 <= 0.0f))
    {
        return false;
    }
    float _S1313 = surface_12.material_0.transmission_0.y;
    if(!TransmissionSolid_0(_S1313))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S1311;
        path_1.origin_14 = surface_12.position_46 + path_1.direction_28 * surface_12.eps_0;
        return true;
    }
    float thickness_4;
    if(((surface_12.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.thicknessView_0);
        float4 _S1314 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_12.texCoord01_9), 0.0f);
        thickness_4 = _S1313 * _S1314.x;
    }
    else
    {
        thickness_4 = _S1313;
    }
    if((surface_12.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S1315 = gSetModelInstances_gModelInstances_0[frameIndex_11].Load(surface_12.normalInstance_1);
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S1315.modelTransform_0[int(0)].xyz, _S1315.modelTransform_0[int(1)].xyz, _S1315.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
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
    path_1.direction_28 = normalize(refract(path_1.direction_28, surface_12.normal_40, 1.0f / surface_12.ior_6));
    path_1.origin_14 = surface_12.position_46 - surface_12.normal_40 * surface_12.eps_0;
    path_1.inside_2 = true;
    return true;
}

float3 EmitterUnpackNormal_0(float packed_0)
{
    uint value_3 = uint(packed_0);
    float2 folded_0 = float2(float(value_3 & 2047U), float(value_3 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S1316 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));
    float3 normal_41 = _S1316;
    if((_S1316.z) < 0.0f)
    {
        normal_41.xy = (1.0f - abs(normal_41.yx)) * select((normal_41.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(normal_41);
}

float3 TransmissionDecompress_0(float3 color_15, float exposure_2)
{
    return color_15 / max(1.0f - max(max(color_15.x, color_15.y), color_15.z) * exposure_2, 0.0010000000474974513f);
}

float OceanEyeDepth_0(uint view_42)
{
    return gSetGlobalTextures_gTextures_0[151U].Load(int3(int(view_42), int(0), int(0))).w;
}

float FogVolumeRate_0(float reach_3, uint sliceCount_1)
{
    return log(max(reach_3, 0.0010000000474974513f) / 2.0f + 1.0f) / float(sliceCount_1 - 1U);
}

float FogVolumeSlice_0(float meters_1, float reach_4, uint sliceCount_2)
{
    return log(max(meters_1, 0.0f) / 2.0f + 1.0f) / FogVolumeRate_0(reach_4, sliceCount_2);
}

bool OceanAirLight_0(out LightData_0 light_23, out float3 toLight_14)
{
    toLight_14 = float3(0.0f, 1.0f, 0.0f);
    float4 _S1317 = (float4)0.0f;
    light_23.positionRange_0 = _S1317;
    light_23.direction_0 = _S1317;
    light_23.intensity_0 = _S1317;
    light_23.spotScale_0 = 0.0f;
    light_23.spotOffset_0 = 0.0f;
    light_23.type_0 = 0U;
    light_23.size_0 = 0.0f;
    uint airLight_1 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0) == 4294967295U)
    {
        return false;
    }
    light_23 = gSetModelInstances_gLights_0.Load(airLight_1);
    toLight_14 = - light_23.direction_0.xyz;
    bool _S1318;
    if((light_23.type_0) == 0U)
    {
        _S1318 = (toLight_14.y) > 0.0f;
    }
    else
    {
        _S1318 = false;
    }
    return _S1318;
}

float OceanPurePhase_0(float cosine_8)
{
    return (1.0f + 0.92492783069610596f * cosine_8 * cosine_8) / 16.440700531005859f;
}

float OceanParticlePhaseSeen_0(float cosine_9)
{
    if(cosine_9 > (cos(0.082199998199939728f)))
    {
        return 0.0f;
    }
    float half2_0 = 0.5f * (1.0f - cosine_9);
    float delta_0 = 133.33332824707031f * half2_0;
    float deltaNu_0 = pow(delta_0, -0.29174995422363281f);
    float off_0 = 1.0f - delta_0;
    float first_8;
    if((abs(off_0)) < 0.019999999552965164f)
    {
        first_8 = (0.18843398988246918f - -0.86368715763092041f * off_0 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_0 / 6.0f) / half2_0) / (12.566370964050293f * deltaNu_0);
    }
    else
    {
        float _S1319 = -0.29174995422363281f * off_0;
        float _S1320 = 1.0f - deltaNu_0;
        first_8 = (_S1319 - _S1320 + (delta_0 * _S1320 - _S1319) / half2_0) / (12.566370964050293f * off_0 * off_0 * deltaNu_0);
    }
    float back_2 = pow(133.33332824707031f, -0.29174995422363281f);
    return (first_8 + (1.0f - back_2) / (6651.798828125f * back_2) * (3.0f * cosine_9 * cosine_9 - 1.0f)) / 0.45446240901947021f;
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
    float4 weights_4;
    uint count_6;
};

float3 AerialPerspectiveRead_0(uint image_1, AerialPerspectiveTaps_0 taps_0)
{
    float3 _S1321 = (float3)0.0f;
    uint tapIt_2 = 0U;
    float3 value_4 = _S1321;
    for(;;)
    {
        if(tapIt_2 < (taps_0.count_6))
        {
        }
        else
        {
            break;
        }
        uint _S1322 = tapIt_2;
        if((taps_0.weights_4[tapIt_2]) > 0.0f)
        {
            value_4 = value_4 + taps_0.weights_4[_S1322] * gSetGlobalTextures_gAerialPerspective_0[image_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], taps_0.uvw_1[tapIt_2], 0.0f).xyz;
        }
        tapIt_2 = tapIt_2 + 1U;
    }
    return value_4;
}

float SkyAltitudeAlong_0(float r_12, float mu_2, float distance_7)
{
    float _S1323 = 2.0f * r_12;
    return max((distance_7 * (distance_7 + _S1323 * mu_2) + (r_12 - 6360.0f) * (r_12 + 6360.0f)) / (sqrt(max(r_12 * r_12 + distance_7 * distance_7 + _S1323 * distance_7 * mu_2, 0.0f)) + 6360.0f), 0.0f);
}

float3 SkyTransmittanceAlong_0(float r_13, float mu_3, float distance_8, float aerosols_1)
{
    float _S1324 = clamp(- r_13 * mu_3, 0.0f, distance_8);
    float3 _S1325 = (float3)0.0f;
    uint sideIt_0 = 0U;
    float3 depth_11 = _S1325;
    for(;;)
    {
        if(sideIt_0 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S1326 = sideIt_0 == 0U;
        float start_1;
        if(_S1326)
        {
            start_1 = 0.0f;
        }
        else
        {
            start_1 = _S1324;
        }
        float end_1;
        if(_S1326)
        {
            end_1 = _S1324;
        }
        else
        {
            end_1 = distance_8;
        }
        if(!(end_1 > start_1))
        {
            sideIt_0 = sideIt_0 + 1U;
            continue;
        }
        float _S1327 = (end_1 - start_1) / 4.0f;
        float from_9 = SkyAltitudeAlong_0(r_13, mu_3, start_1);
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
            float to_2 = SkyAltitudeAlong_0(r_13, mu_3, start_1 + float(pieceIt_0) * _S1327);
            float3 depth_13 = depth_12 + SkyMediumAlong_0(from_9, to_2, aerosols_1).extinction_3 * _S1327;
            uint _S1328 = pieceIt_0 + 1U;
            from_9 = to_2;
            pieceIt_0 = _S1328;
            depth_12 = depth_13;
        }
        depth_11 = depth_12;
        sideIt_0 = sideIt_0 + 1U;
    }
    return exp(- depth_11);
}

float AerialPerspectiveShadow_0(uint lightIndex_8, float3 position_47)
{
    uint frameIndex_12 = gPushConstants_0.frameIndex_0;
    uint first_9 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_8);
    if(first_9 == 4294967295U)
    {
        return 1.0f;
    }
    float2 atlasSize_3;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_3[int(0)], atlasSize_3[int(1)]);
    uint _S1329 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    uint cascade_5 = 0U;
    for(;;)
    {
        if(cascade_5 < _S1329)
        {
        }
        else
        {
            break;
        }
        uint _S1330 = first_9 + cascade_5;
        StructuredBuffer<ShadowData_0 > _S1331 = gSetModelInstances_gShadowViews_0[frameIndex_12];
        float4 clip_20 = mul(_S1331[_S1330].viewProjection_0, float4(position_47, 1.0f));
        float _S1332 = clip_20.w;
        if(_S1332 <= 0.0f)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float3 ndc_4 = clip_20.xyz / _S1332;
        float2 local_4 = ndc_4.xy * 0.5f + 0.5f;
        float4 _S1333 = _S1331[_S1330].atlasRect_0;
        float2 _S1334 = _S1331[_S1330].atlasRect_0.zw;
        float2 margin_1 = 1.0f / (atlasSize_3 * _S1334);
        bool _S1335;
        if(any(local_4 < margin_1))
        {
            _S1335 = true;
        }
        else
        {
            _S1335 = any(local_4 > (1.0f - margin_1));
        }
        bool _S1336;
        if(_S1335)
        {
            _S1336 = true;
        }
        else
        {
            _S1336 = (ndc_4.z) < 0.0f;
        }
        if(_S1336)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float _S1337 = ndc_4.z;
        if(_S1337 > 1.0f)
        {
            return 1.0f;
        }
        float2 st_3 = (_S1333.xy + local_4 * _S1334) * atlasSize_3 - 0.5f;
        float2 base_4 = floor(st_3);
        float2 f_7 = st_3 - base_4;
        float4 stored_3 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_4 + 1.0f) / atlasSize_3);
        float4 visible_2 = select(stored_3 <= _S1337, (float4)1.0f, (float4)0.0f);
        float _S1338 = f_7.x;
        return lerp(lerp(visible_2.w, visible_2.z, _S1338), lerp(visible_2.x, visible_2.y, _S1338), f_7.y);
    }
    return 1.0f;
}

float4 BackdropShadowsAt_0(float2 local_5, uint viewIndex_1)
{
    float2 size_10 = float2(160.0f, 90.0f);
    return gSetGlobalTextures_gTextures_0[87U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (clamp(local_5 * size_10, (float2)0.5f, size_10 - 0.5f) + float2(0.0f, float(viewIndex_1) * 90.0f)) / float2(160.0f, 360.0f), 0.0f);
}

float3 FogSourceShare_0(float3 x_7)
{
    return select(x_7 < 9.9999997473787516e-05f, 1.0f + 0.5f * x_7, x_7 / (1.0f - exp(- x_7)));
}

void FogWithAir_0(float3 fogLight_2, float fogDepth_0, float share_12, float3 airLight_2, float3 airTransmittance_0, out float3 light_24, out float3 transmittance_1)
{
    float3 airDepth_1 = - log(max(airTransmittance_0, (float3)9.99999997475242708e-07f));
    float _S1339 = 1.0f - share_12;
    float3 frontDepth_0 = airDepth_1 * _S1339;
    float3 frontTransmittance_0 = exp(- frontDepth_0);
    float3 mixedDepth_0 = fogDepth_0 + airDepth_1 * share_12;
    float3 _S1340 = FogSourceShare_0(airDepth_1);
    light_24 = airLight_2 * _S1339 * _S1340 / FogSourceShare_0(frontDepth_0) + frontTransmittance_0 * ((fogLight_2 * FogSourceShare_0((float3)fogDepth_0) + airLight_2 * share_12 * _S1340) / FogSourceShare_0(mixedDepth_0));
    transmittance_1 = frontTransmittance_0 * exp(- mixedDepth_0);
    return;
}

bool OceanWaterInVolume_0(uint _S1341, int _S1342, uint _S1343)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1344 = gSetModelInstances_gAerialPerspectiveData_0[_S1341];
    bool _S1345;
    if((_S1344[_S1342].fogVolume_0) == 0U)
    {
        _S1345 = true;
    }
    else
    {
        _S1345 = Skipped_0(4096U);
    }
    if(_S1345)
    {
        _S1345 = true;
    }
    else
    {
        _S1345 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U;
    }
    if(_S1345)
    {
        return false;
    }
    if((_S1344[_S1342].fogReach_0[min(_S1343, 3U)]) > 0.0f)
    {
        _S1345 = (OceanEyeDepth_0(_S1343)) > 0.0f;
    }
    else
    {
        _S1345 = false;
    }
    return _S1345;
}

void FogVolumeAt_0(uint _S1346, int _S1347, float2 _S1348, uint _S1349, float _S1350, out float3 _S1351, out float _S1352)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1353 = gSetModelInstances_gAerialPerspectiveData_0[_S1346];
    _S1351 = (float3)0.0f;
    _S1352 = 1.0f;
    if((_S1353[_S1347].fogVolume_0) == 0U)
    {
        return;
    }
    uint _S1354 = min(_S1349, 3U);
    float4 _S1355 = _S1353[_S1347].fogReach_0;
    if((_S1353[_S1347].fogReach_0[_S1354]) <= 0.0f)
    {
        return;
    }
    uint3 volume_0 = _S1353[_S1347].fogVolumeSize_0.xyz;
    uint _S1356 = volume_0.z;
    float2 _S1357 = float2(volume_0.xy);
    float4 stored_4 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S1348 * _S1357, (float2)0.5f, _S1357 - 0.5f), float(_S1349 * _S1356) + FogVolumeSlice_0(min(_S1350, _S1355[_S1354]), _S1355[_S1354], _S1356) + 0.5f) / float3(240.0f, 135.0f, float(128U * max(_S1353[_S1347].viewCount_1, 1U))), 0.0f);
    _S1351 = stored_4.xyz;
    _S1352 = stored_4.w;
    return;
}

float3 OceanDiffuseSeen_0(uint _S1358, int _S1359, uint _S1360, uint _S1361, float _S1362, float _S1363)
{
    float scale_6 = gSetModelInstances_gOceanData_0[_S1358][_S1359].waterPure_0.w;
    float share_13 = saturate(max(_S1362, 0.0f) / scale_6);
    uint _S1364 = min(uint(23.0f * pow(share_13, 0.3333333432674408f)), 22U);
    float nearDepth_1 = scale_6 * pow(float(_S1364) / 23.0f, 3.0f);
    float way_1 = acos(clamp(_S1363, -1.0f, 1.0f)) / 3.1415927410125732f * 12.0f;
    uint _S1365 = min(uint(way_1), 11U);
    uint row_0 = gSetModelInstances_gOceanData_0[_S1358][_S1359].diffuseRow_0 + (_S1360 * 2U + _S1361) * 24U + _S1364;
    int _S1366 = int(_S1365);
    int _S1367 = int(row_0);
    int _S1368 = int(_S1365 + 1U);
    float3 _S1369 = (float3)saturate(way_1 - float(_S1365));
    int _S1370 = int(row_0 + 1U);
    float3 _S1371 = (float3)1.00000000317107685e-30f;
    return exp(lerp(log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1366, _S1367, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1368, _S1367, int(0))).xyz, _S1369), _S1371)), log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1366, _S1370, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1368, _S1370, int(0))).xyz, _S1369), _S1371)), (float3)saturate((share_13 * scale_6 - nearDepth_1) / (scale_6 * pow(float(_S1364 + 1U) / 23.0f, 3.0f) - nearDepth_1))));
}

float3 OceanDiffuseLight_0(uint _S1372, int _S1373, int _S1374, uint _S1375, float _S1376, float3 _S1377)
{
    float _S1378 = _S1377.y;
    float3 light_25 = OceanDiffuseSeen_0(_S1372, _S1373, _S1375, 1U, _S1376, _S1378) * (3.1415927410125732f * EnvironmentIrradiance_0(_S1374, float3(0.0f, 1.0f, 0.0f), gSetModelInstances_gOceanData_0[_S1372][_S1373].surface_0.x));
    LightData_0 sun_2;
    float3 toLight_15;
    bool _S1379 = OceanAirLight_0(sun_2, toLight_15);
    if(!_S1379)
    {
        return light_25;
    }
    float cosine_10 = toLight_15.y;
    return light_25 + OceanDiffuseSeen_0(_S1372, _S1373, _S1375, 0U, _S1376, _S1378) * (sun_2.intensity_0.xyz * cosine_10 * (1.0f - OceanFresnelIn_0(cosine_10)) / (1.0f - OceanFresnelIn_0(1.0f)));
}

float3 OceanBeamSeen_0(uint _S1380, int _S1381, float3 _S1382, float _S1383, float _S1384, float3 _S1385)
{
    StructuredBuffer<OceanData_0 > _S1386 = gSetModelInstances_gOceanData_0[_S1380];
    float cosine_11 = dot(_S1382, _S1385);
    float _S1387 = OceanPurePhase_0(cosine_11);
    float _S1388 = OceanParticlePhaseSeen_0(cosine_11);
    float _S1389 = _S1382.y;
    float up_2 = _S1385.y;
    bool _S1390 = up_2 > 0.0f;
    float _S1391;
    if(_S1390)
    {
        _S1391 = _S1384 / up_2;
    }
    else
    {
        _S1391 = 0.0f;
    }
    float3 _S1392 = (float3)0.0f;
    uint it_1 = 0U;
    float3 light_26 = _S1392;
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
        float3 optics_1 = OceanSeenOptics_0(_S1386[_S1381].waterOptics_0[it_1].xyz);
        float _S1393 = optics_1.x;
        float _S1394 = optics_1.z;
        float scattering_2 = _S1393 * optics_1.y * (_S1394 * _S1387 + (1.0f - _S1394) * _S1388);
        float down_0 = _S1393 * _S1384 / _S1389;
        float rate_4 = _S1393 * (1.0f - up_2 / _S1389);
        float sum_3;
        if(_S1390)
        {
            float gap_1 = rate_4 * _S1391;
            if((abs(gap_1)) < 0.0010000000474974513f)
            {
                sum_3 = exp(- down_0) * _S1391 * (1.0f - 0.5f * gap_1);
            }
            else
            {
                sum_3 = (exp(- down_0) - exp(- _S1393 * _S1391)) / rate_4;
            }
        }
        else
        {
            sum_3 = exp(- down_0) / rate_4;
        }
        float3 light_27 = light_26 + _S1386[_S1381].waterRgb_0[it_1].xyz * (scattering_2 * sum_3);
        it_1 = it_1 + 1U;
        light_26 = light_27;
    }
    return max(light_26 * _S1383, _S1392);
}

float3 OceanWaterLight_0(uint _S1395, int _S1396, int _S1397, float _S1398, float3 _S1399)
{
    float3 _S1400 = OceanDiffuseLight_0(_S1395, _S1396, _S1397, 1U, _S1398, _S1399);
    LightData_0 sun_3;
    float3 toLight_16;
    bool _S1401 = OceanAirLight_0(sun_3, toLight_16);
    if(!_S1401)
    {
        return _S1400;
    }
    float2 across_8 = toLight_16.xz / 1.3400000333786011f;
    float bent_1 = sqrt(max(1.0f - dot(across_8, across_8), 9.99999997475242708e-07f));
    return _S1400 + sun_3.intensity_0.xyz * OceanBeamSeen_0(_S1395, _S1396, float3(across_8.x, bent_1, across_8.y), OceanLightMean_0(toLight_16.y) / bent_1, _S1398, _S1399);
}

void OceanWaterAlong_0(uint _S1402, int _S1403, float2 _S1404, uint _S1405, float _S1406, out float3 _S1407, out float3 _S1408)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1409 = gSetModelInstances_gAerialPerspectiveData_0[_S1402];
    uint _S1410 = gPushConstants_0.frameIndex_0;
    float nearTransmittance_0;
    FogVolumeAt_0(_S1402, _S1403, _S1404, _S1405, _S1406, _S1407, nearTransmittance_0);
    _S1408 = OceanWaterLeft_0(_S1410, int(0), _S1406);
    uint _S1411 = min(_S1405, 3U);
    float4 _S1412 = _S1409[_S1403].fogReach_0;
    if(_S1406 <= (_S1409[_S1403].fogReach_0[_S1411]))
    {
        return;
    }
    float3 _S1413 = OceanWaterLeft_0(_S1410, int(0), _S1412[_S1411]);
    if(!any(_S1413 > 9.9999997473787516e-05f))
    {
        return;
    }
    float3 _S1414 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1405, _S1404 * 2.0f - 1.0f);
    _S1407 = _S1407 + _S1413 * OceanWaterLight_0(_S1410, int(0), int(0), max(OceanDepthAt_0(_S1410, int(0), gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1405].eyePosition_0.xyz + _S1414 * (_S1412[_S1411] / _S1409[_S1403].metersPerUnit_1), false), 0.0f), _S1414) * (1.0f - OceanWaterLeft_0(_S1410, int(0), _S1406 - _S1412[_S1411]));
    return;
}

float AerialPerspectiveRise_0(uint _S1415, uint _S1416, float2 _S1417)
{
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S1415][_S1416].inverseViewProjection_1, float4(_S1417, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S1415][_S1416].inverseViewProjection_1, float4(_S1417, 0.0f, 1.0f));
    return farPoint_1.y * nearPoint_1.w - nearPoint_1.y * farPoint_1.w;
}

AerialPerspectiveTaps_0 AerialPerspectiveTapsAt_0(uint _S1418, int _S1419, float2 _S1420, uint _S1421, float _S1422, uint _S1423)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1424 = gSetModelInstances_gAerialPerspectiveData_0[_S1418];
    float2 cells_2 = float2(160.0f, 90.0f);
    float _S1425 = float(_S1423);
    float2 size_11 = cells_2 / _S1425;
    uint sliceCount_3 = 64U / _S1423;
    float w_1 = (float(_S1421 * sliceCount_3) + min(_S1422 / _S1425, float(sliceCount_3 - 1U)) + 0.5f) / float(sliceCount_3 * max(_S1424[_S1419].viewCount_1, 1U));
    float2 cell_4 = clamp((_S1420 * cells_2 - 0.5f) / _S1425, (float2)0.0f, size_11 - 1.0f);
    AerialPerspectiveTaps_0 taps_1;
    taps_1.uvw_1[int(0)] = float3((cell_4 + 0.5f) / size_11, w_1);
    taps_1.weights_4 = float4(1.0f, 0.0f, 0.0f, 0.0f);
    taps_1.count_6 = 1U;
    uint _S1426 = gPushConstants_0.frameIndex_0;
    bool _S1427 = (AerialPerspectiveRise_0(gPushConstants_0.frameIndex_0, _S1421, _S1420 * 2.0f - 1.0f)) >= 0.0f;
    float2 _S1428 = min(floor(cell_4), size_11 - 2.0f);
    float2 f_8 = cell_4 - _S1428;
    float _S1429 = f_8.x;
    float _S1430 = 1.0f - _S1429;
    float _S1431 = f_8.y;
    float _S1432 = 1.0f - _S1431;
    float4 weights_5 = float4(_S1430 * _S1432, _S1429 * _S1432, _S1430 * _S1431, _S1429 * _S1431);
    float3  uvw_2[int(4)];
    bool across_9 = false;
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
        float2 at_27 = _S1428 + float2(float(tapIt_3 & 1U), float(tapIt_3 >> 1U));
        uvw_2[tapIt_3] = float3((at_27 + 0.5f) / size_11, w_1);
        if(((AerialPerspectiveRise_0(_S1426, _S1421, (at_27 * _S1425 + 0.5f) / cells_2 * 2.0f - 1.0f)) >= 0.0f) != _S1427)
        {
            weights_5[tapIt_3] = 0.0f;
            across_9 = true;
        }
        tapIt_3 = tapIt_3 + 1U;
    }
    float total_4 = weights_5.x + weights_5.y + weights_5.z + weights_5.w;
    if(!across_9)
    {
        across_9 = true;
    }
    else
    {
        across_9 = !(total_4 > 0.0f);
    }
    if(across_9)
    {
        return taps_1;
    }
    taps_1.uvw_1 = uvw_2;
    taps_1.weights_4 = weights_5 / total_4;
    taps_1.count_6 = 4U;
    return taps_1;
}

void AerialPerspectiveAirAt_0(uint _S1433, int _S1434, float2 _S1435, uint _S1436, float3 _S1437, float3 _S1438, float _S1439, out float3 _S1440, out float3 _S1441)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1442 = gSetModelInstances_gAerialPerspectiveData_0[_S1433];
    _S1440 = (float3)0.0f;
    _S1441 = (float3)1.0f;
    if((_S1442[_S1434].skyAir_0) == 0U)
    {
        return;
    }
    float _S1443 = _S1439 * _S1442[_S1434].metersPerUnit_1;
    AerialPerspectiveTaps_0 _S1444 = AerialPerspectiveTapsAt_0(_S1433, _S1434, _S1435, _S1436, AerialPerspectiveSlice_0(_S1443), 2U);
    _S1440 = AerialPerspectiveRead_0(2U, _S1444);
    _S1441 = SkyTransmittanceAlong_0(6360.0f + AerialPerspectiveAltitude_0(_S1433, _S1434, _S1437.y), _S1438.y, _S1443 * 0.0010000000474974513f, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x);
    return;
}

float FogWayBetween_0(uint _S1445, int _S1446, float3 _S1447, float _S1448, float _S1449, out float _S1450, out float _S1451)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1452 = gSetModelInstances_gAerialPerspectiveData_0[_S1445];
    _S1450 = 0.0f;
    _S1451 = 0.0f;
    bool _S1453;
    if((_S1452[_S1446].enabled_2) == 0U)
    {
        _S1453 = true;
    }
    else
    {
        _S1453 = (_S1452[_S1446].fog_0.x) <= 0.0f;
    }
    if(_S1453)
    {
        _S1453 = true;
    }
    else
    {
        _S1453 = !(_S1449 > 0.0f);
    }
    if(_S1453)
    {
        return 0.0f;
    }
    float _S1454 = AerialPerspectiveAltitude_0(_S1445, _S1446, _S1448);
    float _S1455 = 6360.0f + _S1454;
    float farAltitude_0 = length(float3(0.0f, _S1455, 0.0f) + _S1447 * (_S1449 * 0.0010000000474974513f)) - 6360.0f;
    float lowest_1;
    bool sky_2;
    float _S1456 = FogDepthAlongDirection_0(_S1445, _S1446, _S1447, _S1454, lowest_1, sky_2);
    float farLowest_0;
    float _S1457 = FogDepthAlongDirection_0(_S1445, _S1446, _S1447, farAltitude_0, farLowest_0, sky_2);
    float _S1458 = max(_S1456 - _S1457, 0.0f);
    float fall_3 = - _S1447.y;
    float over_1;
    if(fall_3 > 0.0f)
    {
        over_1 = _S1455 * fall_3 * 1000.0f;
    }
    else
    {
        over_1 = 0.0f;
    }
    if(over_1 > 0.0f)
    {
        _S1453 = _S1449 > over_1;
    }
    else
    {
        _S1453 = false;
    }
    float least_2;
    float at_28;
    if(_S1453)
    {
        least_2 = lowest_1;
        at_28 = over_1;
    }
    else
    {
        if(farAltitude_0 < _S1454)
        {
            least_2 = farAltitude_0;
            at_28 = _S1449;
        }
        else
        {
            least_2 = _S1454;
            at_28 = 0.0f;
        }
    }
    float _S1459 = _S1458 / max(FogExtinction_1(_S1445, _S1446, least_2), 9.999999960041972e-13f) * 1000.0f;
    _S1450 = _S1459;
    float half_1 = 0.5f * min(_S1459, _S1449);
    _S1451 = clamp(at_28, half_1, _S1449 - half_1);
    return _S1458;
}

void FogLightAlong_0(uint _S1460, int _S1461, float3 _S1462, float _S1463, float _S1464, float _S1465, out float3 _S1466, out float3 _S1467)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1468 = gSetModelInstances_gAerialPerspectiveData_0[_S1460];
    _S1466 = (float3)0.0f;
    _S1467 = (float3)1.0f;
    if(!(_S1464 > 0.0f))
    {
        return;
    }
    float _S1469 = AerialPerspectiveAltitude_0(_S1460, _S1461, _S1463);
    float _S1470 = - _S1464;
    float through_8 = exp(_S1470);
    float fall_4 = - _S1462.y;
    float muSun_0 = _S1468[_S1461].sun_0.y;
    bool _S1471;
    if(fall_4 > 0.0f)
    {
        _S1471 = muSun_0 > 0.0f;
    }
    else
    {
        _S1471 = false;
    }
    if(_S1471)
    {
        _S1471 = _S1464 > 9.9999997473787516e-05f;
    }
    else
    {
        _S1471 = false;
    }
    float sunShare_0;
    if(_S1471)
    {
        float deeper_0 = 1.0f + fall_4 / muSun_0;
        sunShare_0 = (1.0f - exp(_S1470 * deeper_0)) / (deeper_0 * (1.0f - through_8));
    }
    else
    {
        sunShare_0 = 1.0f;
    }
    _S1466 = _S1468[_S1461].fogScattering_0.xyz * (FogSunToward_0(_S1460, _S1461, _S1462, _S1469, _S1465) * sunShare_0 + FogAroundShaded_0(int(0), _S1462, _S1468[_S1461].fogForwardShare_0, _S1465)) * (1.0f - through_8);
    _S1467 = (float3)through_8;
    return;
}

void AerialPerspectiveAt_0(uint _S1472, int _S1473, float2 _S1474, uint _S1475, float _S1476, out float3 _S1477, out float3 _S1478)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1479 = gSetModelInstances_gAerialPerspectiveData_0[_S1472];
    float _S1480 = _S1479[_S1473].metersPerUnit_1;
    float meters_3 = _S1476 * _S1479[_S1473].metersPerUnit_1;
    if(OceanWaterInVolume_0(_S1472, _S1473, _S1475))
    {
        OceanWaterAlong_0(_S1472, _S1473, _S1474, _S1475, meters_3, _S1477, _S1478);
        return;
    }
    float3 fogLight_3;
    float fogTransmittance_2;
    FogVolumeAt_0(_S1472, _S1473, _S1474, _S1475, meters_3, fogLight_3, fogTransmittance_2);
    float reach_5;
    if((_S1479[_S1473].fogVolume_0) != 0U)
    {
        reach_5 = _S1479[_S1473].fogReach_0[min(_S1475, 3U)];
    }
    else
    {
        reach_5 = 0.0f;
    }
    if(reach_5 > 0.0f)
    {
        float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1475].eyePosition_0.xyz;
        float3 _S1481 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1475, _S1474 * 2.0f - 1.0f);
        AerialPerspectiveAirAt_0(_S1472, _S1473, _S1474, _S1475, eye_0, _S1481, min(meters_3, reach_5) / _S1480, _S1477, _S1478);
        if(meters_3 > reach_5)
        {
            float3 farAirLight_0;
            float3 farAirTransmittance_0;
            AerialPerspectiveAirAt_0(_S1472, _S1473, _S1474, _S1475, eye_0, _S1481, _S1476, farAirLight_0, farAirTransmittance_0);
            float y_4 = eye_0.y + _S1481.y * (reach_5 / _S1480);
            float _S1482 = meters_3 - reach_5;
            float way_2;
            float middle_0;
            float _S1483 = FogWayBetween_0(_S1472, _S1473, _S1481, y_4, _S1482, way_2, middle_0);
            float wayShare_0 = saturate(way_2 / 1000.0f);
            float3 point_7 = eye_0 + _S1481 * ((reach_5 + middle_0) / _S1480);
            float _S1484 = CloudShaftAt_0(_S1472, _S1473, point_7, _S1479[_S1473].sun_0.xyz);
            uint _S1485 = _S1479[_S1473].shaftLight_0;
            float sunShade_0;
            if((_S1479[_S1473].shaftLight_0) != 4294967295U)
            {
                float _S1486 = AerialPerspectiveShadow_0(_S1485, point_7);
                sunShade_0 = _S1484 * _S1486;
            }
            else
            {
                sunShade_0 = _S1484;
            }
            if(wayShare_0 > 0.0f)
            {
                sunShade_0 = lerp(sunShade_0, BackdropShadowsAt_0(_S1474, _S1475).w, wayShare_0);
            }
            float3 pastFogLight_0;
            float3 pastFogTransmittance_0;
            FogLightAlong_0(_S1472, _S1473, _S1481, y_4, _S1483, sunShade_0, pastFogLight_0, pastFogTransmittance_0);
            float3 _S1487 = (float3)9.99999997475242708e-07f;
            float3 pastLight_0;
            float3 pastTransmittance_0;
            FogWithAir_0(pastFogLight_0, _S1483, saturate(way_2 / _S1482), max(farAirLight_0 - _S1477, (float3)0.0f) / max(_S1478, _S1487), saturate(farAirTransmittance_0 / max(_S1478, _S1487)), pastLight_0, pastTransmittance_0);
            _S1477 = _S1477 + _S1478 * pastLight_0;
            _S1478 = _S1478 * pastTransmittance_0;
        }
    }
    else
    {
        AerialPerspectiveTaps_0 _S1488 = AerialPerspectiveTapsAt_0(_S1472, _S1473, _S1474, _S1475, AerialPerspectiveSlice_0(meters_3), 1U);
        _S1477 = AerialPerspectiveRead_0(0U, _S1488);
        _S1478 = AerialPerspectiveRead_0(1U, _S1488);
    }
    _S1477 = fogLight_3 + fogTransmittance_2 * _S1477;
    _S1478 = _S1478 * fogTransmittance_2;
    return;
}

bool TracedScreenSeen_0(float3 position_48, float3 normal_42, float3 direction_30, uint materialIndex_0, out float3 radiance_12)
{
    radiance_12 = (float3)0;
    return (bool)0;
}

void SurfaceUnderSpecular_0(inout Surface_0 surface_13, float3 specular_4)
{
    float3 _S1500 = 1.0f - specular_4;
    surface_13.diffuseColor_0 = surface_13.diffuseColor_0 * _S1500;
    surface_13.diffuseTransmissionColor_0 = surface_13.diffuseTransmissionColor_0 * _S1500;
    return;
}

static float3 gTracedHitPoint_0;

uint3 GiLevelVoxels_0(uint3 size_12, uint level_8)
{
    return max((size_12 + (1U << level_8) - 1U) >> level_8, uint3((int3)int(1)));
}

uint3 GiLevelSize_0(GiData_0 gi_16, uint level_9)
{
    return GiLevelVoxels_0(gi_16.volumeSize_0.xyz, level_9);
}

uint2 TracedLightRange_0(float3 position_49, out bool cells_3)
{
    uint frameIndex_13 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_17 = GiClip_0(0U);
    bool _S1501 = (gi_17.enabled_1) != 0U;
    cells_3 = _S1501;
    if(!_S1501)
    {
        return uint2(0U, gPushConstants_0.lightCount_0);
    }
    uint clipIt_4 = 0U;
    for(;;)
    {
        uint _S1502 = clipIt_4 + 1U;
        if(_S1502 < (gi_17.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_4);
        if(all((abs(position_49 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_4 = _S1502;
    }
    GiData_0 gi_18 = GiClip_0(clipIt_4);
    float3 _S1503 = float3(GiLevelSize_0(gi_18, 0U));
    uint3 _S1504 = min(uint3(clamp((position_49 - gi_18.volumeOrigin_0.xyz) / gi_18.volumeOrigin_0.w, (float3)0.0f, _S1503 - 0.0010000000474974513f) / _S1503 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_13].Load(gi_18.lightCellFirst_0 + (_S1504.z * 16U + _S1504.y) * 16U + _S1504.x);
}

float3 LightMirror_0(uint lightIndex_9, LightData_0 light_28, float3 position_50, float3 geometryNormal_12, out float3 toMirror_0, out float3 unfocused_3, out float swing_3)
{
    toMirror_0 = float3(0.0f, -1.0f, 0.0f);
    float3 _S1505 = (float3)0.0f;
    unfocused_3 = _S1505;
    swing_3 = 0.0f;
    if(Skipped_0(12288U))
    {
        return _S1505;
    }
    uint _S1506 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1507 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    bool _S1508;
    if((_S1507[int(0)].present_0) == 0U)
    {
        _S1508 = true;
    }
    else
    {
        _S1508 = (_S1507[int(0)].lightSideCount_0) < 2U;
    }
    if(_S1508)
    {
        _S1508 = true;
    }
    else
    {
        _S1508 = lightIndex_9 != (_S1507[int(0)].light_0);
    }
    if(_S1508)
    {
        return _S1505;
    }
    float over_2 = - LightWaterDepth_0(_S1506, int(0), position_50);
    if(!(over_2 > 0.0f))
    {
        return _S1505;
    }
    float metersPerUnit_4 = gPushConstants_0.metersPerUnit_0;
    float3 toLight_17;
    float falloff_1 = LightFalloff_0(light_28, position_50, toLight_17);
    toMirror_0 = float3(toLight_17.x, - toLight_17.y, toLight_17.z);
    if(falloff_1 <= 0.0f)
    {
        _S1508 = true;
    }
    else
    {
        _S1508 = (dot(geometryNormal_12, toMirror_0)) <= 0.0f;
    }
    if(_S1508)
    {
        return _S1505;
    }
    float2 place_14 = position_50.xz * metersPerUnit_4;
    float outside_0;
    if((OceanLightHeld_0(_S1506, int(0), lightIndex_9, 1U, place_14, over_2)) < 1.0f)
    {
        float3 sea_4 = position_50 + toMirror_0 * (over_2 / (toLight_17.y * metersPerUnit_4));
        ShadowMapPlace_0 mapPlace_0;
        if((gPushConstants_0.shadows_0) != 0U)
        {
            uint _S1509 = PlaceInShadowMap_0(lightIndex_9, light_28, sea_4, float3(0.0f, 1.0f, 0.0f), toLight_17, mapPlace_0);
            _S1508 = _S1509 == 0U;
        }
        else
        {
            _S1508 = false;
        }
        if(_S1508)
        {
            float _S1510 = ShadowMapFilter_0(mapPlace_0.uv_8, mapPlace_0.depth_8);
            outside_0 = _S1510;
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
    float _S1511 = OceanLightFocusing_0(_S1506, int(0), lightIndex_9, 1U, place_14, over_2, geometryNormal_12.xz, rest_1, swing_3);
    float3 _S1512 = (float3)(falloff_1 * OceanFresnelIn_0(toLight_17.y));
    unfocused_3 = _S1512;
    return _S1512 * (_S1511 + (outside_0 - 1.0f) * rest_1);
}

float3 LightMirror_1(uint lightIndex_10, LightData_0 light_29, float3 position_51, float3 geometryNormal_13, out float3 toMirror_1)
{
    float3 unfocused_4;
    float swing_4;
    float3 _S1513 = LightMirror_0(lightIndex_10, light_29, position_51, geometryNormal_13, toMirror_1, unfocused_4, swing_4);
    return _S1513;
}

float3 SpecularFresnel_0(Surface_0 surface_14, float cosine_12)
{
    if((surface_14.seaFoam_0) > 0.0f)
    {
        return (float3)(surface_14.f90_3 * OceanFresnelIn_0(cosine_12));
    }
    return FresnelSchlick_0(surface_14.f0_4, surface_14.f90_3, cosine_12);
}

float DistributionGgxAnisotropic_0(float nDotH_0, float tDotH_0, float bDotH_0, float alphaT_1, float alphaB_0)
{
    float a2_0 = alphaT_1 * alphaB_0;
    float3 f_9 = float3(alphaB_0 * tDotH_0, alphaT_1 * bDotH_0, a2_0 * nDotH_0);
    float w2_1 = a2_0 / dot(f_9, f_9);
    return a2_0 * w2_1 * w2_1 / 3.1415927410125732f;
}

float VisibilityGgxAnisotropic_0(float nDotL_3, float nDotV_3, float tDotV_0, float bDotV_0, float tDotL_0, float bDotL_0, float alphaT_2, float alphaB_1)
{
    float sum_4 = nDotL_3 * length(float3(alphaT_2 * tDotV_0, alphaB_1 * bDotV_0, nDotV_3)) + nDotV_3 * length(float3(alphaT_2 * tDotL_0, alphaB_1 * bDotL_0, nDotL_3));
    float _S1514;
    if(sum_4 > 0.0f)
    {
        _S1514 = 0.5f / sum_4;
    }
    else
    {
        _S1514 = 0.0f;
    }
    return _S1514;
}

float DistributionGgx_0(float nDotH_1, float alpha_4)
{
    float alpha2_0 = alpha_4 * alpha_4;
    float d_14 = nDotH_1 * nDotH_1 * (alpha2_0 - 1.0f) + 1.0f;
    return alpha2_0 / (3.1415927410125732f * d_14 * d_14);
}

float VisibilitySmithGgxCorrelated_0(float nDotL_4, float nDotV_4, float alpha_5)
{
    float alpha2_1 = alpha_5 * alpha_5;
    float _S1515 = 1.0f - alpha2_1;
    float sum_5 = nDotL_4 * sqrt(nDotV_4 * nDotV_4 * _S1515 + alpha2_1) + nDotV_4 * sqrt(nDotL_4 * nDotL_4 * _S1515 + alpha2_1);
    float _S1516;
    if(sum_5 > 0.0f)
    {
        _S1516 = 0.5f / sum_5;
    }
    else
    {
        _S1516 = 0.0f;
    }
    return _S1516;
}

float3 BaseLobe_0(Surface_0 surface_15, float3 view_43, float3 toLight_18, float nDotL_5)
{
    float _S1517 = surface_15.roughness_11;
    float _S1518 = max(_S1517 * _S1517, 0.0010000000474974513f);
    float _S1519 = max(dot(surface_15.normal_29, view_43), 9.9999997473787516e-05f);
    float3 halfway_1 = normalize(toLight_18 + view_43);
    float nDotH_2 = saturate(dot(surface_15.normal_29, halfway_1));
    float3 fresnel_0 = lerp(SpecularFresnel_0(surface_15, saturate(dot(view_43, halfway_1))), surface_15.iridescenceFresnel_0, (float3)surface_15.iridescence_1);
    float3 diffuse_2 = (1.0f - surface_15.diffuseTransmission_1) * (1.0f - surface_15.sea_3) * surface_15.diffuseColor_0 / 3.1415927410125732f;
    float3 specular_5;
    if((surface_15.seaFoam_0) > 0.0f)
    {
        float2 alphas_3 = (float2)_S1518;
        float3 _S1520 = float3(sqrt(max(1.0f - nDotH_2 * nDotH_2, 0.0f)), 0.0f, nDotH_2);
        float3 _S1521 = float3(sqrt(max(1.0f - _S1519 * _S1519, 0.0f)), 0.0f, _S1519);
        float3 _S1522 = float3(sqrt(max(1.0f - nDotL_5 * nDotL_5, 0.0f)), 0.0f, nDotL_5);
        float3 l_0;
        float3 h_3;
        if((surface_15.anisotropy_2) > 0.0f)
        {
            alphas_3[int(0)] = lerp(_S1518, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);
            float3 _S1523 = float3(dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), nDotH_2);
            float3 _S1524 = float3(dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), nDotL_5);
            specular_5 = float3(dot(surface_15.anisotropyT_0, view_43), dot(surface_15.anisotropyB_0, view_43), _S1519);
            l_0 = _S1524;
            h_3 = _S1523;
        }
        else
        {
            specular_5 = _S1521;
            l_0 = _S1522;
            h_3 = _S1520;
        }
        float _S1525 = OceanLobeSeen_0(alphas_3, specular_5);
        float _S1526 = OceanLobeSeen_0(max(alphas_3, (float2)sqrt(2.0f * gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].slopeVariance_0)), l_0);
        bool _S1527;
        if(_S1525 > 0.0f)
        {
            _S1527 = _S1526 > 0.0f;
        }
        else
        {
            _S1527 = false;
        }
        float both_2;
        if(_S1527)
        {
            both_2 = 1.0f / (1.0f / _S1525 + 1.0f / _S1526 - 1.0f);
        }
        else
        {
            both_2 = 0.0f;
        }
        specular_5 = fresnel_0 * OceanLobeDistribution_0(alphas_3, h_3) * both_2 / (4.0f * max(nDotL_5, 9.9999997473787516e-05f) * _S1519);
    }
    else
    {
        if((surface_15.anisotropy_2) > 0.0f)
        {
            float alphaT_3 = lerp(_S1518, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);
            specular_5 = fresnel_0 * DistributionGgxAnisotropic_0(nDotH_2, dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), alphaT_3, _S1518) * VisibilityGgxAnisotropic_0(nDotL_5, _S1519, dot(surface_15.anisotropyT_0, view_43), dot(surface_15.anisotropyB_0, view_43), dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), alphaT_3, _S1518);
        }
        else
        {
            specular_5 = fresnel_0 * DistributionGgx_0(nDotH_2, _S1518) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S1519, _S1518);
        }
    }
    return diffuse_2 + specular_5 * SpecularEnergyCompensation_0(surface_15.f0_4, EnvironmentBrdfTerms_0(surface_15.roughness_11, _S1519));
}

float ShadowOccluder_0(float3 origin_16, float3 direction_31, float tmax_7, bool moving_4)
{
    BvhHit_0 _S1528 = BvhTraceScene_0(origin_16, direction_31, tmax_7, true, moving_4);
    float _S1529;
    if(BvhHitSomething_0(_S1528))
    {
        _S1529 = _S1528.t_0;
    }
    else
    {
        _S1529 = -1.0f;
    }
    return _S1529;
}

float3 LightWater_1(uint lightIndex_11, LightData_0 light_30, float3 position_52, float3 geometryNormal_14, inout float3 toLight_19, float3 shadow_6)
{
    float3 unfocused_5;
    float swing_5;
    float3 _S1530 = LightWater_0(lightIndex_11, light_30, position_52, geometryNormal_14, toLight_19, shadow_6, unfocused_5, swing_5);
    return _S1530;
}

bool EmitterCausticsTraced_0()
{
    return (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).causticPhotonCount_0) > 0U;
}

float3 EmitterCausticsAt_0(int2 pixel_11)
{
    if(!EmitterCausticsTraced_0())
    {
        return (float3)0.0f;
    }
    return gSetGlobalTextures_gTextures_0[108U].Load(int3(pixel_11, int(0))).xyz;
}

float3 TracedEmitterSeen_0(float3 position_53, float3 normal_43, out bool hidden_3)
{
    hidden_3 = false;
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    StructuredBuffer<ViewData_0 > _S1531 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1532 = gShadingViewId_0;
    float4 clip_22 = mul(_S1531[_S1532].viewProjection_1, float4(position_53, 1.0f));
    float _S1533 = clip_22.w;
    if(_S1533 <= 0.0f)
    {
        return (float3)-1.0f;
    }
    float2 _S1534 = _S1531[_S1532].viewport_0.zw;
    float2 _S1535 = _S1531[_S1532].viewport_0.xy;
    float2 at_30 = (clip_22.xy / _S1533 * 0.5f + 0.5f) * _S1534 + _S1535;
    bool _S1536;
    if(any(at_30 < _S1535))
    {
        _S1536 = true;
    }
    else
    {
        _S1536 = any(at_30 >= (_S1535 + _S1534));
    }
    if(_S1536)
    {
        return (float3)-1.0f;
    }
    int2 _S1537 = int2(at_30);
    uint current_0 = (data_0.frame_0) & 1U;
    int3 _S1538 = int3(_S1537, int(0));
    float2 seen_9 = gSetGlobalTextures_gTextures_0[71U + current_0].Load(_S1538).xy;
    float expected_1 = distance(_S1531[_S1532].eyePosition_0.xyz, position_53);
    float _S1539 = seen_9.x;
    if(_S1539 < 0.0f)
    {
        _S1536 = true;
    }
    else
    {
        _S1536 = (abs(_S1539 - expected_1)) > (0.0099999997764825821f * expected_1);
    }
    if(_S1536)
    {
        _S1536 = true;
    }
    else
    {
        _S1536 = (dot(EmitterUnpackNormal_0(seen_9.y), normal_43)) < 0.89999997615814209f;
    }
    hidden_3 = _S1536;
    if(_S1536)
    {
        return (float3)-1.0f;
    }
    float4 light_31 = gSetGlobalTextures_gTextures_0[47U + current_0].Load(_S1538);
    float3 _S1540;
    if((light_31.w) >= 0.0f)
    {
        _S1540 = light_31.xyz + EmitterCausticsAt_0(_S1537);
    }
    else
    {
        _S1540 = (float3)-1.0f;
    }
    return _S1540;
}

bool GiKeptInside_0(uint2 kept_14)
{
    return ((kept_14.y) & 16777215U) == 16777215U;
}

float3 TracedEmitterKeptIn_0(GiClipView_0 clip_23, bool moves_1, float3 position_54, float3 normal_44, float3 geometryNormal_15, out float weights_6)
{
    uint3 _S1541 = clip_23.volumeSize_1.xyz;
    float3 along_8 = abs(geometryNormal_15);
    float _S1542 = along_8.x;
    float _S1543 = along_8.y;
    bool _S1544;
    if(_S1542 >= _S1543)
    {
        _S1544 = _S1542 >= (along_8.z);
    }
    else
    {
        _S1544 = false;
    }
    int _S1545 = int(_S1544);
    if(_S1543 > _S1542)
    {
        _S1544 = _S1543 >= (along_8.z);
    }
    else
    {
        _S1544 = false;
    }
    int _S1546 = int(_S1544);
    float _S1547 = along_8.z;
    if(_S1547 > _S1542)
    {
        _S1544 = _S1547 > _S1543;
    }
    else
    {
        _S1544 = false;
    }
    int _S1548 = int(_S1544);
    int3 axis_3 = int3(_S1545, _S1546, _S1548);
    int3 _S1549 = axis_3 * sign(geometryNormal_15);
    int3 acrossA_0;
    if(_S1545 != int(0))
    {
        acrossA_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossA_0 = int3(int(1), int(0), int(0));
    }
    int3 acrossB_0;
    if(_S1548 != int(0))
    {
        acrossB_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossB_0 = int3(int(0), int(0), int(1));
    }
    float3 coordinate_9 = (position_54 - clip_23.volumeOrigin_1.xyz) / clip_23.volumeOrigin_1.w - geometryNormal_15 * 0.05000000074505806f;
    float3 tap_3 = coordinate_9 - 0.5f;
    float3 _S1550 = floor(tap_3);
    int3 _S1551 = int3(_S1550) * (int(1) - axis_3) + int3(floor(coordinate_9)) * axis_3;
    float3 _S1552 = tap_3 - _S1550;
    float _S1553 = dot(_S1552, float3(acrossA_0));
    float _S1554 = dot(_S1552, float3(acrossB_0));
    float3 _S1555 = (float3)0.0f;
    weights_6 = 0.0f;
    uint columnIt_0 = 0U;
    float3 light_32 = _S1555;
    for(;;)
    {
        if(columnIt_0 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S1556 = columnIt_0 & 1U;
        float _S1557;
        if(_S1556 != 0U)
        {
            _S1557 = _S1553;
        }
        else
        {
            _S1557 = 1.0f - _S1553;
        }
        float _S1558;
        if((columnIt_0 & 2U) != 0U)
        {
            _S1558 = _S1554;
        }
        else
        {
            _S1558 = 1.0f - _S1554;
        }
        float weight_5 = _S1557 * _S1558;
        float3 light_33;
        if(weight_5 <= 0.0f)
        {
            light_33 = light_32;
            columnIt_0 = columnIt_0 + 1U;
            light_32 = light_33;
            continue;
        }
        int3 _S1559 = _S1551 + acrossA_0 * int(_S1556) + acrossB_0 * int(columnIt_0 >> int(1));
        uint tryIt_0 = 0U;
        int3 at_31 = _S1559;
        for(;;)
        {
            if(tryIt_0 < 2U)
            {
            }
            else
            {
                light_33 = light_32;
                break;
            }
            if(any(at_31 < int(0)))
            {
                _S1544 = true;
            }
            else
            {
                _S1544 = any(at_31 >= int3(_S1541));
            }
            if(_S1544)
            {
                int3 at_32 = at_31 + _S1549;
                tryIt_0 = tryIt_0 + 1U;
                at_31 = at_32;
                continue;
            }
            uint index_10 = clip_23.voxelFirst_1 + GiVoxelIndex_0(uint3(at_31), _S1541);
            GiVoxel_0 voxel_17 = gSetModelInstances_gGiVoxels_0[index_10];
            bool _S1560;
            if(((gSetModelInstances_gGiVoxels_0[index_10].albedo_0) >> int(24)) == 0U)
            {
                _S1560 = true;
            }
            else
            {
                _S1560 = (dot(GiVoxelNormal_0(voxel_17.normal_0), geometryNormal_15)) < 0.5f;
            }
            if(_S1560)
            {
                int3 at_32 = at_31 + _S1549;
                tryIt_0 = tryIt_0 + 1U;
                at_31 = at_32;
                continue;
            }
            bool still_0;
            if(moves_1)
            {
                GiVoxel_0 kept_15 = gSetModelInstances_gGiStaticVoxels_0[index_10];
                if((gSetModelInstances_gGiStaticVoxels_0[index_10].albedo_0) == (voxel_17.albedo_0))
                {
                    still_0 = (kept_15.normal_0) == (voxel_17.normal_0);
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
            uint2 kept_16 = gSetModelInstances_gGiKept_0[index_10];
            bool _S1561;
            if(still_0)
            {
                _S1561 = !GiKeptInside_0(kept_16);
            }
            else
            {
                _S1561 = false;
            }
            if(_S1561)
            {
                float3 light_34 = light_32 + weight_5 * GiKeptIrradiance_0(kept_16, normal_44);
                weights_6 = weights_6 + weight_5;
                light_33 = light_34;
            }
            else
            {
                light_33 = light_32;
            }
            break;
        }
        columnIt_0 = columnIt_0 + 1U;
        light_32 = light_33;
    }
    if(weights_6 > 0.0f)
    {
        light_32 = light_32 / (weights_6 * 3.1415927410125732f);
    }
    else
    {
        light_32 = _S1555;
    }
    return light_32;
}

float3 TracedEmitterKept_0(float3 position_55, float3 normal_45, float3 geometryNormal_16, out bool found_3)
{
    found_3 = false;
    GiData_0 gi_19 = GiClip_0(0U);
    if((gi_19.enabled_1) == 0U)
    {
        return (float3)0.0f;
    }
    bool _S1562 = (gi_19.moving_0) != 0U;
    float3 _S1563 = (float3)0.0f;
    uint clipIt_5 = 0U;
    float remaining_2 = 1.0f;
    float3 light_35 = _S1563;
    float covered_2 = 0.0f;
    for(;;)
    {
        bool _S1564;
        if(clipIt_5 < (gi_19.clipCount_0))
        {
            _S1564 = remaining_2 > 0.0f;
        }
        else
        {
            _S1564 = false;
        }
        if(_S1564)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_24 = GiClipViewAt_0(clipIt_5);
        float weight_6 = GiClipWeight_0(clip_24, position_55);
        if(weight_6 <= 0.0f)
        {
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float share_14 = remaining_2 * weight_6;
        float remaining_3 = remaining_2 - share_14;
        float weights_7;
        float3 kept_17 = TracedEmitterKeptIn_0(clip_24, _S1562, position_55, normal_45, geometryNormal_16, weights_7);
        if(weights_7 <= 0.0f)
        {
            remaining_2 = remaining_3;
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float3 light_36 = light_35 + share_14 * kept_17;
        float covered_3 = covered_2 + share_14;
        remaining_2 = remaining_3;
        light_35 = light_36;
        covered_2 = covered_3;
        clipIt_5 = clipIt_5 + 1U;
    }
    bool _S1565 = covered_2 > 0.0f;
    found_3 = _S1565;
    if(_S1565)
    {
        light_35 = light_35 / covered_2;
    }
    else
    {
        light_35 = _S1563;
    }
    return light_35;
}

uint GiWorldBucket_0(float3 normal_46)
{
    if((dot(normal_46, normal_46)) < 0.5f)
    {
        return 6U;
    }
    float3 extent_1 = abs(normal_46);
    float _S1566 = extent_1.x;
    float _S1567 = extent_1.y;
    bool _S1568;
    if(_S1566 >= _S1567)
    {
        _S1568 = _S1566 >= (extent_1.z);
    }
    else
    {
        _S1568 = false;
    }
    uint axis_4;
    if(_S1568)
    {
        axis_4 = 0U;
    }
    else
    {
        if(_S1567 >= (extent_1.z))
        {
            axis_4 = 1U;
        }
        else
        {
            axis_4 = 2U;
        }
    }
    uint _S1569 = axis_4 * 2U;
    if((normal_46[axis_4]) < 0.0f)
    {
        axis_4 = 1U;
    }
    else
    {
        axis_4 = 0U;
    }
    return _S1569 + axis_4;
}

float3 ViewRay_1(uint _S1570, int _S1571, float2 _S1572)
{
    float4 nearPoint_2 = mul(gSetView_gViewData_0[_S1570][_S1571].inverseViewProjection_1, float4(_S1572, 1.0f, 1.0f));
    float4 farPoint_2 = mul(gSetView_gViewData_0[_S1570][_S1571].inverseViewProjection_1, float4(_S1572, 0.0f, 1.0f));
    return normalize(farPoint_2.xyz * nearPoint_2.w - nearPoint_2.xyz * farPoint_2.w);
}

int EmitterCausticCellLevel_0(float3 position_56, float3 normal_47)
{
    float3 toEye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz - position_56;
    float _S1573 = max(length(toEye_0), 1.00000000317107685e-30f);
    return clamp(int(round(log2(max(_S1573 * length(ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(0.0f, 0.0f)) - ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(2.0f / gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].viewport_0.z, 0.0f))) * 2.0f * rsqrt(max(abs(dot(normal_47, toEye_0 / _S1573)), 0.0625f)), 1.00000000317107685e-30f)))), int(-120), int(120));
}

uint GiWorldMix_0(uint h_4)
{
    uint _S1574 = (h_4 ^ (h_4 >> int(16))) * 2146121005U;
    uint _S1575 = (_S1574 ^ (_S1574 >> int(15))) * 2221713035U;
    return _S1575 ^ (_S1575 >> int(16));
}

uint EmitterCausticCellHash_0(int3 place_15, int level_10, uint bucket_0)
{
    return GiWorldMix_0((uint(place_15.x) * 73856093U) ^ (GiWorldMix_0((uint(place_15.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_15.z) * 83492791U) ^ (uint(level_10 + int(128)) << int(3))) ^ bucket_0)))));
}

uint EmitterCausticCellKey_0(int3 place_16, int level_11, uint bucket_1)
{
    return (GiWorldMix_0((uint(place_16.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_16.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_16.y) * 2654435761U) ^ (uint(level_11 + int(128)) << int(3))) ^ bucket_1) ^ 2769414579U)))))) | 1U;
}

uint EmitterCausticCellWord_0(uint cell_5, uint word_2)
{
    return cell_5 * 8U + word_2;
}

uint EmitterCausticCellFind_0(int3 place_17, int level_12, uint bucket_2, bool insert_0, out bool made_0)
{
    uint stalestAge_0;
    bool _S1576;
    made_0 = false;
    EmitterData_0 data_1 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint _S1577 = data_1.causticCellCount_0 - 1U;
    uint _S1578 = EmitterCausticCellHash_0(place_17, level_12, bucket_2);
    uint key_0 = EmitterCausticCellKey_0(place_17, level_12, bucket_2);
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
        uint index_11 = (_S1578 + probeIt_0) & _S1577;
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
            bool _S1579 = previous_0 == 0U;
            made_0 = _S1579;
            if(_S1579)
            {
                _S1576 = true;
            }
            else
            {
                _S1576 = previous_0 == key_0;
            }
            if(_S1576)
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
            _S1576 = age_0 > stalestAge_1;
        }
        else
        {
            _S1576 = false;
        }
        bool _S1580;
        if(_S1576)
        {
            _S1580 = age_0 > 64U;
        }
        else
        {
            _S1580 = false;
        }
        uint stalest_1;
        uint stalestStamp_1;
        if(_S1580)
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
        _S1576 = true;
    }
    else
    {
        _S1576 = stalest_0 == 4294967295U;
    }
    if(_S1576)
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

float3 EmitterCausticLevelLight_0(float3 position_57, uint bucket_3, int level_13, bool touch_0, out float weights_8, out float photons_0)
{
    EmitterData_0 data_2 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    float side_0 = (exp2((float(level_13))));
    float3 at_33 = position_57 / side_0 + 0.38196602463722229f - 0.5f;
    int3 _S1581 = int3(floor(at_33));
    float3 _S1582 = at_33 - float3(_S1581);
    float3 _S1583 = (float3)0.0f;
    weights_8 = 0.0f;
    photons_0 = 0.0f;
    uint cornerIt_6 = 0U;
    float3 total_5 = _S1583;
    for(;;)
    {
        if(cornerIt_6 < 8U)
        {
        }
        else
        {
            break;
        }
        int _S1584 = int(cornerIt_6 & 1U);
        int _S1585 = int((cornerIt_6 >> 1U) & 1U);
        int _S1586 = int(cornerIt_6 >> 2U);
        bool made_1;
        uint cell_6 = EmitterCausticCellFind_0(_S1581 + int3(_S1584, _S1585, _S1586), level_13, bucket_3, false, made_1);
        if(cell_6 == 4294967295U)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        uint age_1 = data_2.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 2U)];
        float area_0 = asfloat(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 7U)]);
        bool _S1587;
        if(age_1 == 0U)
        {
            _S1587 = true;
        }
        else
        {
            _S1587 = !(area_0 > 0.0f);
        }
        if(_S1587)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        if(touch_0)
        {
            uint stampWord_0 = EmitterCausticCellWord_0(cell_6, 1U);
            if(gSetModelInstances_gEmitterCausticCells_0[stampWord_0] != (data_2.frame_0))
            {
                gSetModelInstances_gEmitterCausticCells_0[stampWord_0] = data_2.frame_0;
            }
        }
        float count_7 = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 3U)]);
        float _S1588;
        if(_S1584 != int(0))
        {
            _S1588 = _S1582.x;
        }
        else
        {
            _S1588 = 1.0f - _S1582.x;
        }
        float _S1589;
        if(_S1585 != int(0))
        {
            _S1589 = _S1582.y;
        }
        else
        {
            _S1589 = 1.0f - _S1582.y;
        }
        float _S1590 = _S1588 * _S1589;
        float _S1591;
        if(_S1586 != int(0))
        {
            _S1591 = _S1582.z;
        }
        else
        {
            _S1591 = 1.0f - _S1582.z;
        }
        float _S1592 = float(age_1);
        float w_2 = _S1590 * _S1591 * saturate(max(_S1592 / 32.0f, count_7 / 16.0f));
        float3 sums_0 = _S1583;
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
            sums_0[channel_0] = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 4U + channel_0)]);
            channel_0 = channel_0 + 1U;
        }
        float3 total_6 = total_5 + sums_0 * (w_2 * side_0 * side_0 / (area_0 * _S1592));
        weights_8 = weights_8 + w_2;
        photons_0 = photons_0 + w_2 * count_7;
        total_5 = total_6;
        cornerIt_6 = cornerIt_6 + 1U;
    }
    if(weights_8 < 9.9999997473787516e-05f)
    {
        weights_8 = 0.0f;
        photons_0 = 0.0f;
        return _S1583;
    }
    photons_0 = photons_0 / weights_8;
    return total_5 / (weights_8 * max(data_2.causticUnit_0, 1.00000000317107685e-30f));
}

float3 EmitterCausticCellLight_0(float3 position_58, float3 normal_48, bool touch_1, int finest_0)
{
    uint _S1593 = GiWorldBucket_0(normal_48);
    int _S1594 = EmitterCausticCellLevel_0(position_58, normal_48);
    float3 _S1595 = (float3)0.0f;
    bool any_2 = false;
    float3 light_37 = _S1595;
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
        float weights_9;
        float photons_1;
        float3 here_0 = EmitterCausticLevelLight_0(position_58, _S1593, _S1594 + levelIt_0, touch_1, weights_9, photons_1);
        if(weights_9 <= 0.0f)
        {
            int missed_1 = missed_0 + int(1);
            bool _S1596;
            if(missed_1 >= int(2))
            {
                _S1596 = !any_2;
            }
            else
            {
                _S1596 = false;
            }
            if(_S1596)
            {
                break;
            }
            missed_0 = missed_1;
            levelIt_0 = levelIt_0 - int(1);
            continue;
        }
        float3 _S1597;
        if(any_2)
        {
            _S1597 = lerp(light_37, here_0, (float3)saturate((photons_1 - 8.0f) / 40.0f));
        }
        else
        {
            _S1597 = here_0;
        }
        any_2 = true;
        light_37 = _S1597;
        levelIt_0 = levelIt_0 - int(1);
    }
    return light_37;
}

struct EmitterReservoir_0
{
    uint triangle_0;
    float2 barycentrics_3;
    float target_0;
    float weight_7;
    float count_8;
    uint age_2;
};

EmitterReservoir_0 EmitterEmpty_0()
{
    EmitterReservoir_0 reservoir_0;
    reservoir_0.triangle_0 = 4294967295U;
    reservoir_0.barycentrics_3 = (float2)0.0f;
    reservoir_0.target_0 = 0.0f;
    reservoir_0.weight_7 = 0.0f;
    reservoir_0.count_8 = 0.0f;
    reservoir_0.age_2 = 0U;
    return reservoir_0;
}

float EmitterCosineLess_0(float sinA_0, float cosA_0, float sinB_0, float cosB_0)
{
    float _S1598;
    if(cosA_0 > cosB_0)
    {
        _S1598 = 1.0f;
    }
    else
    {
        _S1598 = cosA_0 * cosB_0 + sinA_0 * sinB_0;
    }
    return _S1598;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{
    float _S1599;
    if(cosA_1 > cosB_1)
    {
        _S1599 = 0.0f;
    }
    else
    {
        _S1599 = sinA_1 * cosB_1 - cosA_1 * sinB_1;
    }
    return _S1599;
}

float EmitterImportance_0(EmitterNode_0 node_0, float3 position_59, float3 normal_49)
{
    float3 _S1600 = node_0.low_0.xyz;
    float3 _S1601 = node_0.high_0.xyz;
    float3 offset_7 = position_59 - (_S1600 + _S1601) * 0.5f;
    float distance2_0 = dot(offset_7, offset_7);
    float3 extent_2 = (_S1601 - _S1600) * 0.5f;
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

uint EmitterPickBy_0(inout EmitterRandom_0 random_5, bool one_0, float number_0, float3 position_60, float3 normal_50, out float probability_0)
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
        uint bits_2 = asuint(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(node_1).axis_0.w);
        if((bits_2 & 2147483648U) != 0U)
        {
            return bits_2 & 1073741823U;
        }
        uint second_0 = bits_2 & 1073741823U;
        uint _S1602 = node_1 + 1U;
        float first_10 = EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1602), position_60, normal_50);
        float _S1603 = first_10 + EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_0), position_60, normal_50);
        if(!(_S1603 > 0.0f))
        {
            break;
        }
        float share_15 = first_10 / _S1603;
        float u_7;
        if(!one_0)
        {
            float _S1604 = EmitterRandom_Next_0(random_5);
            u_7 = _S1604;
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
            node_1 = _S1602;
        }
        else
        {
            float _S1605 = 1.0f - share_15;
            probability_0 = probability_0 * _S1605;
            u_8 = (u_7 - share_15) / _S1605;
            node_1 = second_0;
        }
        float _S1606 = min(u_8, 0.99999994039535522f);
        uint _S1607 = depthIt_0 + 1U;
        u_6 = _S1606;
        depthIt_0 = _S1607;
    }
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_6, float3 position_61, float3 normal_51, out float probability_1)
{
    uint _S1608 = EmitterPickBy_0(random_6, false, 0.0f, position_61, normal_51, probability_1);
    return _S1608;
}

float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_7)
{
    float _S1609 = EmitterRandom_Next_0(random_7);
    float _S1610 = EmitterRandom_Next_0(random_7);
    float2 u_9 = float2(_S1609, _S1610);
    float2 _S1611;
    if((_S1609 + _S1610) > 1.0f)
    {
        _S1611 = 1.0f - u_9;
    }
    else
    {
        _S1611 = u_9;
    }
    return _S1611;
}

struct EmitterPoint_0
{
    float3 position_62;
    float3 normal_52;
    float3 emission_7;
    float area_1;
    bool doubleSided_0;
};

EmitterPoint_0 EmitterPointAt_0(uint triangle_1, float2 barycentrics_4)
{
    EmitterTriangle_0 emitter_0 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_1);
    EmitterPoint_0 point_8;
    float3 _S1612 = emitter_0.edge1_0.xyz;
    float3 _S1613 = emitter_0.edge2_0.xyz;
    point_8.position_62 = emitter_0.corner_0.xyz + _S1612 * barycentrics_4.x + _S1613 * barycentrics_4.y;
    float3 across_10 = cross(_S1612, _S1613);
    float _S1614 = max(length(across_10), 1.00000000317107685e-30f);
    point_8.normal_52 = across_10 / _S1614;
    point_8.area_1 = 0.5f * _S1614;
    uint flags_6 = asuint(emitter_0.edge2_0.w);
    point_8.doubleSided_0 = (flags_6 & 1U) != 0U;
    uint _S1615 = asuint(emitter_0.corner_0.w);
    float3 _S1616 = gSetMaterial_gMaterialData_0[_S1615].emissive_0.xyz;
    point_8.emission_7 = _S1616;
    bool _S1617;
    if(any(_S1616 > 0.0f))
    {
        _S1617 = ((gSetMaterial_gMaterialData_0[_S1615].flags_0) & 8U) != 0U;
    }
    else
    {
        _S1617 = false;
    }
    if(_S1617)
    {
        uint first_11 = asuint(emitter_0.edge1_0.w);
        float2 weights_10;
        if((flags_6 & 2U) != 0U)
        {
            weights_10 = barycentrics_4.yx;
        }
        else
        {
            weights_10 = barycentrics_4;
        }
        float _S1618 = weights_10.x;
        float _S1619 = weights_10.y;
        TextureView_0 view_44 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S1615].emissiveView_0);
        float4 _S1620 = SampleViewLevel_0(view_44, ViewTexCoord_0(view_44, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11)).texCoord01_0 * (1.0f - _S1618 - _S1619) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 1U)).texCoord01_0 * _S1618 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 2U)).texCoord01_0 * _S1619), 3.0f);
        point_8.emission_7 = point_8.emission_7 * EmissiveTexel_0(_S1620.xyz);
    }
    return point_8;
}

float EmitterGeometry_0(float3 position_63, float3 normal_53, EmitterPoint_0 point_9, float nearest2_0, out float3 toPoint_0, out float distance_9)
{
    float3 offset_8 = point_9.position_62 - position_63;
    float distance2_1 = dot(offset_8, offset_8);
    float _S1621 = sqrt(distance2_1);
    distance_9 = _S1621;
    toPoint_0 = offset_8 / max(_S1621, 1.00000000317107685e-30f);
    float cosine_13;
    if((dot(normal_53, normal_53)) > 0.5f)
    {
        cosine_13 = dot(normal_53, toPoint_0);
    }
    else
    {
        cosine_13 = 1.0f;
    }
    float emitted_0 = - dot(point_9.normal_52, toPoint_0);
    float emitted_1;
    if(point_9.doubleSided_0)
    {
        emitted_1 = abs(emitted_0);
    }
    else
    {
        emitted_1 = emitted_0;
    }
    return max(cosine_13, 0.0f) * max(emitted_1, 0.0f) / max(distance2_1, nearest2_0);
}

float EmitterTarget_0(float3 position_64, float3 normal_54, EmitterPoint_0 point_10, float nearest2_1)
{
    float3 toPoint_1;
    float distance_10;
    return Luminance_0(point_10.emission_7) * EmitterGeometry_0(position_64, normal_54, point_10, nearest2_1, toPoint_1, distance_10);
}

bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_2, float2 at_34, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_8)
{
    this_1.weight_7 = this_1.weight_7 + candidateWeight_0;
    bool _S1622;
    if(candidateWeight_0 > 0.0f)
    {
        float _S1623 = EmitterRandom_Next_0(random_8);
        _S1622 = (_S1623 * this_1.weight_7) < candidateWeight_0;
    }
    else
    {
        _S1622 = false;
    }
    if(!_S1622)
    {
        return false;
    }
    this_1.triangle_0 = candidate_2;
    this_1.barycentrics_3 = at_34;
    this_1.target_0 = candidateTarget_0;
    this_1.age_2 = 0U;
    return true;
}

void EmitterReservoir_Finish_0(inout EmitterReservoir_0 this_2)
{
    bool _S1624;
    if((this_2.triangle_0) != 4294967295U)
    {
        _S1624 = (this_2.target_0) > 0.0f;
    }
    else
    {
        _S1624 = false;
    }
    if(_S1624)
    {
        _S1624 = (this_2.count_8) > 0.0f;
    }
    else
    {
        _S1624 = false;
    }
    float _S1625;
    if(_S1624)
    {
        _S1625 = this_2.weight_7 / (this_2.count_8 * this_2.target_0);
    }
    else
    {
        _S1625 = 0.0f;
    }
    this_2.weight_7 = _S1625;
    if(_S1625 <= 0.0f)
    {
        this_2.triangle_0 = 4294967295U;
    }
    return;
}

EmitterReservoir_0 EmitterCandidates_0(float3 position_65, float3 normal_55, uint count_9, float nearest2_2, inout EmitterRandom_0 random_9)
{
    EmitterReservoir_0 reservoir_1 = EmitterEmpty_0();
    uint candidateIt_2 = 0U;
    for(;;)
    {
        if(candidateIt_2 < count_9)
        {
        }
        else
        {
            break;
        }
        float probability_2;
        uint triangle_2 = EmitterPick_0(random_9, position_65, normal_55, probability_2);
        float2 barycentrics_5 = EmitterBarycentrics_0(random_9);
        if(triangle_2 == 4294967295U)
        {
            candidateIt_2 = candidateIt_2 + 1U;
            continue;
        }
        EmitterPoint_0 point_11 = EmitterPointAt_0(triangle_2, barycentrics_5);
        float target_1 = EmitterTarget_0(position_65, normal_55, point_11, nearest2_2);
        bool _S1626 = EmitterReservoir_Add_0(reservoir_1, triangle_2, barycentrics_5, target_1, target_1 * point_11.area_1 / max(probability_2, 1.00000000317107685e-30f), random_9);
        candidateIt_2 = candidateIt_2 + 1U;
    }
    reservoir_1.count_8 = float(count_9);
    EmitterReservoir_Finish_0(reservoir_1);
    return reservoir_1;
}

struct EmitterGlassWalk_0
{
    bool first_12;
    bool inside_3;
    float3 farNormal_0;
    bool farFlat_0;
    float thickness_5;
};

EmitterGlassWalk_0 EmitterGlassWalkStart_0()
{
    EmitterGlassWalk_0 walk_3;
    walk_3.first_12 = true;
    walk_3.inside_3 = false;
    walk_3.farNormal_0 = (float3)0.0f;
    walk_3.farFlat_0 = false;
    walk_3.thickness_5 = 0.0f;
    return walk_3;
}

BvhHit_0 BvhTraceGlass_0(float3 origin_17, float3 direction_32, float tmax_8)
{
    BvhHit_0 _S1627 = BvhTraceInstances_3(origin_17, direction_32, tmax_8, false, 4U);
    return _S1627;
}

float3 GlassNormalAt_0(BvhHit_0 glass_4, uint frameIndex_14, out bool flat_1, out float radius_6)
{
    float3 _S1628 = float3(1.0f - glass_4.barycentrics_0.x - glass_4.barycentrics_0.y, glass_4.barycentrics_0);
    float3 _S1629 = (float3)0.0f;
    float3  normals_2[int(3)];
    float3  positions_3[int(3)];
    uint cornerIt_7 = 0U;
    float3 vertexNormal_3 = _S1629;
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
        float3 vertexNormal_4 = vertexNormal_3 + corner_6.normal_1 * _S1628[cornerIt_7];
        cornerIt_7 = cornerIt_7 + 1U;
        vertexNormal_3 = vertexNormal_4;
    }
    bool _S1630 = GlassFlat_0(normals_2, positions_3, radius_6);
    bool _S1631;
    if(_S1630)
    {
        _S1631 = true;
    }
    else
    {
        _S1631 = (glass_4.normalInstance_0) == 4294967295U;
    }
    flat_1 = _S1631;
    if(_S1631)
    {
        radius_6 = 1.00000001504746622e+30f;
    }
    else
    {
        radius_6 = radius_6 * GlassPlacedScale_0(glass_4, frameIndex_14);
    }
    return GlassPlacedNormal_0(vertexNormal_3, glass_4, frameIndex_14);
}

bool EmitterGlassWalkStep_0(inout EmitterGlassWalk_0 walk_4, BvhHit_0 hit_14, float step_4, uint frameIndex_15)
{
    walk_4.thickness_5 = walk_4.thickness_5 + step_4;
    if(!TransmissionSolid_0(gSetMaterial_gMaterialData_0[(hit_14.flags_3) >> 8U].transmission_0.y))
    {
        return false;
    }
    bool flat_2;
    float radius_7;
    float3 normal_56 = GlassNormalAt_0(hit_14, frameIndex_15, flat_2, radius_7);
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
            if(walk_4.first_12)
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
    walk_4.first_12 = false;
    return false;
}

bool EmitterGatheredByGlass_0(float3 origin_18, float3 direction_33, float tmax_9)
{
    if(!EmitterCausticsTraced_0())
    {
        return false;
    }
    uint _S1632 = gPushConstants_0.frameIndex_0;
    EmitterGlassWalk_0 walk_5 = EmitterGlassWalkStart_0();
    uint surfaceIt_0 = 0U;
    float3 from_10 = origin_18;
    float left_5 = tmax_9;
    for(;;)
    {
        if(surfaceIt_0 < (GlassSurfaceCount_0()))
        {
        }
        else
        {
            break;
        }
        BvhHit_0 hit_15 = BvhTraceGlass_0(from_10, direction_33, left_5);
        if(!BvhHitSomething_0(hit_15))
        {
            break;
        }
        float step_5 = hit_15.t_0 + GlassRounding_0(from_10 + direction_33 * hit_15.t_0, from_10);
        bool _S1633 = EmitterGlassWalkStep_0(walk_5, hit_15, step_5, _S1632);
        if(_S1633)
        {
            return true;
        }
        float3 from_11 = from_10 + direction_33 * step_5;
        float left_6 = left_5 - step_5;
        if(left_6 <= 0.0f)
        {
            break;
        }
        surfaceIt_0 = surfaceIt_0 + 1U;
        from_10 = from_11;
        left_5 = left_6;
    }
    return false;
}

float3 EmitterShade_0(EmitterReservoir_0 reservoir_2, float3 position_66, float3 normal_57, float bias_4, float nearest2_3, bool moving_5, bool trace_1, bool glass_5, out bool visible_3, out bool throughGlass_0)
{
    visible_3 = false;
    throughGlass_0 = false;
    if((reservoir_2.triangle_0) == 4294967295U)
    {
        return (float3)0.0f;
    }
    EmitterPoint_0 point_12 = EmitterPointAt_0(reservoir_2.triangle_0, reservoir_2.barycentrics_3);
    float3 toPoint_2;
    float distance_11;
    float geometry_6 = EmitterGeometry_0(position_66, normal_57, point_12, nearest2_3, toPoint_2, distance_11);
    if(geometry_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 origin_19 = position_66 + normal_57 * bias_4;
    float3 direction_34 = point_12.position_62 - origin_19;
    float span_0 = sqrt(dot(direction_34, direction_34));
    bool _S1634;
    if(trace_1)
    {
        float _S1635 = ShadowOccluder_0(origin_19, direction_34 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, moving_5);
        _S1634 = _S1635 >= 0.0f;
    }
    else
    {
        _S1634 = false;
    }
    if(_S1634)
    {
        return (float3)0.0f;
    }
    if(trace_1)
    {
        _S1634 = glass_5;
    }
    else
    {
        _S1634 = false;
    }
    if(_S1634)
    {
        bool _S1636 = EmitterGatheredByGlass_0(origin_19, direction_34 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f);
        _S1634 = _S1636;
    }
    else
    {
        _S1634 = false;
    }
    throughGlass_0 = _S1634;
    visible_3 = true;
    return point_12.emission_7 * geometry_6 * reservoir_2.weight_7;
}

float3 TracedEmitterHidden_0(float3 position_67, float3 normal_58, float3 geometryNormal_17, float push_1, float nearest2_4, float3 kept_18, bool found_5)
{
    float3 light_38 = EmitterCausticCellLight_0(position_67, geometryNormal_17, false, int(1));
    EmitterRandom_0 random_10 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(40503U, 31161U), gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0);
    EmitterReservoir_0 reservoir_3 = EmitterCandidates_0(position_67, normal_58, 2U, nearest2_4, random_10);
    if((reservoir_3.triangle_0) == 4294967295U)
    {
        float3 _S1637;
        if(found_5)
        {
            _S1637 = kept_18;
        }
        else
        {
            _S1637 = (float3)0.0f;
        }
        return light_38 + _S1637;
    }
    float3 origin_20 = position_67 + normal_58 * push_1;
    EmitterPoint_0 _S1638 = EmitterPointAt_0(reservoir_3.triangle_0, reservoir_3.barycentrics_3);
    float3 direction_35 = _S1638.position_62 - origin_20;
    float span_1 = sqrt(dot(direction_35, direction_35));
    bool _S1639 = EmitterGatheredByGlass_0(origin_20, direction_35 / max(span_1, 1.00000000317107685e-30f), span_1 * 0.99900001287460327f);
    if(_S1639)
    {
        return light_38;
    }
    if(found_5)
    {
        return light_38 + kept_18;
    }
    bool visible_4;
    bool throughGlass_1;
    float3 _S1640 = EmitterShade_0(reservoir_3, position_67, normal_58, push_1, nearest2_4, true, true, false, visible_4, throughGlass_1);
    return light_38 + _S1640 / 3.1415927410125732f;
}

bool PathSamples_0()
{
    return !Skipped_0(512U);
}

float3 TracedHitRadiance_0(float3 direction_36, BvhHit_0 hit_16, float3 position_68, float coneWidth_1, out TracedIndirectRequest_0 indirect_0)
{
    float3 radiance_13;
    indirect_0 = TracedIndirectNone_0();
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    uint _S1641 = (hit_16.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S1642 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1643 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1644 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 2U));
    float _S1645 = hit_16.barycentrics_0.x;
    float _S1646 = hit_16.barycentrics_0.y;
    float _S1647 = 1.0f - _S1645 - _S1646;
    float3 weights_11 = float3(_S1647, _S1645, _S1646);
    float4  texCoords_3[int(3)] = { _S1642.texCoord01_0, _S1643.texCoord01_0, _S1644.texCoord01_0 };
    float3  positions_4[int(3)];
    positions_4[int(0)] = _S1642.position_0;
    positions_4[int(1)] = _S1643.position_0;
    positions_4[int(2)] = _S1644.position_0;
    uint lightIt_3;
    float3 normal_59;
    if((hit_16.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_8 = gSetModelInstances_gModelInstances_0[frameIndex_16].Load(hit_16.modelInstance_0);
        lightIt_3 = 0U;
        for(;;)
        {
            if(lightIt_3 < 3U)
            {
            }
            else
            {
                break;
            }
            positions_4[lightIt_3] = mul(instance_8.modelTransform_0, float4(positions_4[lightIt_3], 1.0f)).xyz;
            lightIt_3 = lightIt_3 + 1U;
        }
        float3 interpolated_1 = _S1642.normal_1 * _S1647 + _S1643.normal_1 * _S1645 + _S1644.normal_1 * _S1646;
        if((dot(interpolated_1, interpolated_1)) > 9.99999993922529029e-09f)
        {
            float3 placed_1 = normalize(mul(instance_8.inverseTransposeModelTransform_0, float4(interpolated_1, 0.0f)).xyz);
            if((dot(placed_1, hit_16.normal_2)) < 0.0f)
            {
                normal_59 = - placed_1;
            }
            else
            {
                normal_59 = placed_1;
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
    float4 color_16 = (_S1642.color_1 * _S1647 + _S1643.color_1 * _S1645 + _S1644.color_1 * _S1646) * gSetMaterial_gMaterialData_0[_S1641].color_0;
    uint _S1648 = gSetMaterial_gMaterialData_0[_S1641].flags_0;
    float4 color_17;
    if(((gSetMaterial_gMaterialData_0[_S1641].flags_0) & 1U) != 0U)
    {
        float4 _S1649 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1641].baseColorView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        color_17 = color_16 * _S1649;
    }
    else
    {
        color_17 = color_16;
    }
    float3 emission_8 = gSetMaterial_gMaterialData_0[_S1641].emissive_0.xyz;
    bool _S1650;
    if(any(emission_8 > 0.0f))
    {
        _S1650 = (_S1648 & 8U) != 0U;
    }
    else
    {
        _S1650 = false;
    }
    float3 emission_9;
    if(_S1650)
    {
        float4 _S1651 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1641].emissiveView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        emission_9 = emission_8 * EmissiveTexel_0(_S1651.xyz);
    }
    else
    {
        emission_9 = emission_8;
    }
    if((_S1648 & 64U) != 0U)
    {
        return color_17.xyz;
    }
    Surface_0 surface_16;
    surface_16.occlusion_1 = 1.0f;
    surface_16.normal_29 = normal_59;
    surface_16.geometryNormal_7 = hit_16.normal_2;
    surface_16.clearcoat_1 = 0.0f;
    surface_16.clearcoatRoughness_0 = 0.0f;
    surface_16.clearcoatNormal_0 = normal_59;
    float3 _S1652 = (float3)0.0f;
    surface_16.sheenColor_0 = _S1652;
    surface_16.sheenRoughness_0 = 0.0f;
    surface_16.transmitted_0 = _S1652;
    surface_16.anisotropy_2 = 0.0f;
    surface_16.anisotropyT_0 = _S1652;
    surface_16.anisotropyB_0 = _S1652;
    surface_16.iridescence_1 = 0.0f;
    surface_16.iridescenceFresnel_0 = _S1652;
    surface_16.diffuseTransmission_1 = 0.0f;
    surface_16.diffuseTransmissionColor_0 = _S1652;
    surface_16.retroreflection_1 = 0.0f;
    surface_16.sea_3 = 0.0f;
    surface_16.seaUp_0 = float3(0.0f, 1.0f, 0.0f);
    surface_16.seaPlace_0 = (float2)0.0f;
    surface_16.seaWide_0 = 0.0f;
    surface_16.seaFoam_0 = 0.0f;
    float4 _S1653 = gSetMaterial_gMaterialData_0[_S1641].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[_S1641].specularColor_0.xyz, 1.0f);
    float side_1;
    float reach_6;
    if((_S1648 & 512U) != 0U)
    {
        surface_16.f0_4 = specularColor_2.xyz;
        surface_16.f90_3 = 1.0f;
        surface_16.diffuseColor_0 = color_17.xyz;
        surface_16.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[_S1641].roughness_0);
    }
    else
    {
        float metallic_6 = gSetMaterial_gMaterialData_0[_S1641].metallic_0;
        float roughness_24 = gSetMaterial_gMaterialData_0[_S1641].roughness_0;
        if((_S1648 & 32U) != 0U)
        {
            float4 _S1654 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1641].metallicRoughnessView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
            float2 sample_8 = _S1654.xy;
            float roughness_25 = roughness_24 * sample_8.x;
            side_1 = metallic_6 * sample_8.y;
            reach_6 = roughness_25;
        }
        else
        {
            side_1 = metallic_6;
            reach_6 = roughness_24;
        }
        float3 _S1655 = color_17.xyz;
        float3 _S1656 = (float3)side_1;
        surface_16.f0_4 = lerp(DielectricFresnel0_0(_S1653.w, SurroundingIor_0(position_68), specularColor_2.xyz, gSetMaterial_gMaterialData_0[_S1641].specular_0), _S1655, _S1656);
        surface_16.f90_3 = lerp(gSetMaterial_gMaterialData_0[_S1641].specular_0, 1.0f, side_1);
        surface_16.diffuseColor_0 = lerp(_S1655, _S1652, _S1656);
        surface_16.roughness_11 = reach_6;
    }
    float3 view_45 = - direction_36;
    float3 specularShare_0 = EnvironmentBrdf_0(surface_16.f0_4, surface_16.f90_3, surface_16.roughness_11, max(dot(normal_59, view_45), 9.9999997473787516e-05f));
    SurfaceUnderSpecular_0(surface_16, specularShare_0);
    gTracedHitEmission_0 = emission_9;
    gTracedHitPoint_0 = position_68;
    if(any(emission_9 > 0.0f))
    {
        _S1650 = EmittersLight_0();
    }
    else
    {
        _S1650 = false;
    }
    gTracedHitEmitter_0 = _S1650;
    bool cells_4;
    uint2 _S1657 = TracedLightRange_0(position_68, cells_4);
    bool _S1658 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    float _S1659 = max(1.5f * coneWidth_1, 9.9999997473787516e-05f * hit_16.t_0);
    lightIt_3 = 0U;
    float3 radiance_14 = emission_9;
    for(;;)
    {
        if(lightIt_3 < (_S1657.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_12;
        if(cells_4)
        {
            lightIndex_12 = gSetModelInstances_gGiLightIndices_0[frameIndex_16].Load(_S1657.x + lightIt_3);
        }
        else
        {
            lightIndex_12 = lightIt_3;
        }
        LightData_0 light_39 = gSetModelInstances_gLights_0.Load(lightIndex_12);
        float3 toMirror_2;
        float3 mirrored_2 = LightMirror_1(lightIndex_12, light_39, position_68, hit_16.normal_2, toMirror_2);
        float mirrorNDotL_0 = dot(normal_59, toMirror_2);
        if(any(mirrored_2 > 0.0f))
        {
            _S1650 = mirrorNDotL_0 > 0.0f;
        }
        else
        {
            _S1650 = false;
        }
        if(_S1650)
        {
            radiance_13 = radiance_14 + BaseLobe_0(surface_16, view_45, toMirror_2, mirrorNDotL_0) * mirrorNDotL_0 * light_39.intensity_0.xyz * mirrored_2;
        }
        else
        {
            radiance_13 = radiance_14;
        }
        float3 toLight_20;
        float falloff_2 = LightFalloff_0(light_39, position_68, toLight_20);
        float nDotL_6 = dot(normal_59, toLight_20);
        bool _S1660;
        if(falloff_2 <= 0.0f)
        {
            _S1660 = true;
        }
        else
        {
            _S1660 = nDotL_6 <= 0.0f;
        }
        if(_S1660)
        {
            radiance_14 = radiance_13;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 _S1661 = (float3)1.0f;
        float3 through_9;
        if((LightWaterHeld_0(lightIndex_12, light_39, position_68)) < 1.0f)
        {
            if((dot(hit_16.normal_2, toLight_20)) >= 0.0f)
            {
                side_1 = 1.0f;
            }
            else
            {
                side_1 = -1.0f;
            }
            if((light_39.type_0) == 0U)
            {
                reach_6 = 1.00000001504746622e+30f;
            }
            else
            {
                reach_6 = distance(light_39.positionRange_0.xyz, position_68) - _S1659;
            }
            float _S1662 = ShadowOccluder_0(position_68 + hit_16.normal_2 * side_1 * _S1659, toLight_20, reach_6, true);
            if(_S1662 >= 0.0f)
            {
                through_9 = _S1652;
            }
            else
            {
                through_9 = _S1661;
            }
            ShadowMapPlace_0 place_18;
            bool _S1663;
            if(any(through_9 > 0.0f))
            {
                _S1663 = _S1658;
            }
            else
            {
                _S1663 = false;
            }
            bool _S1664;
            if(_S1663)
            {
                uint _S1665 = PlaceInShadowMap_0(lightIndex_12, light_39, position_68, hit_16.normal_2, toLight_20, place_18);
                _S1664 = _S1665 == 0U;
            }
            else
            {
                _S1664 = false;
            }
            float3 through_10;
            if(_S1664)
            {
                through_10 = ShadowTransmittance_0(place_18, true);
            }
            else
            {
                through_10 = through_9;
            }
            through_9 = through_10;
        }
        else
        {
            through_9 = _S1661;
        }
        float3 through_11 = LightWater_1(lightIndex_12, light_39, position_68, hit_16.normal_2, toLight_20, through_9);
        if(all(through_11 <= 0.0f))
        {
            radiance_14 = radiance_13;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float nDotL_7 = dot(normal_59, toLight_20);
        if(nDotL_7 <= 0.0f)
        {
            radiance_14 = radiance_13;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        radiance_14 = radiance_13 + BaseLobe_0(surface_16, view_45, toLight_20, nDotL_7) * nDotL_7 * light_39.intensity_0.xyz * falloff_2 * through_11;
        lightIt_3 = lightIt_3 + 1U;
    }
    if(EmittersLight_0())
    {
        if(any((surface_16.diffuseColor_0) > 0.0f))
        {
            bool hidden_4;
            float3 seen_10 = TracedEmitterSeen_0(position_68, normal_59, hidden_4);
            if((seen_10.x) < 0.0f)
            {
                bool kept_19;
                float3 seen_11 = TracedEmitterKept_0(position_68, normal_59, hit_16.normal_2, kept_19);
                if(hidden_4)
                {
                    _S1650 = EmitterCausticsTraced_0();
                }
                else
                {
                    _S1650 = false;
                }
                if(_S1650)
                {
                    float _S1666 = max(coneWidth_1, _S1659);
                    float3 _S1667 = TracedEmitterHidden_0(position_68, normal_59, hit_16.normal_2, _S1659, _S1666 * _S1666, seen_11, kept_19);
                    radiance_13 = _S1667;
                }
                else
                {
                    radiance_13 = seen_11;
                }
            }
            else
            {
                radiance_13 = seen_10;
            }
            radiance_14 = radiance_14 + surface_16.diffuseColor_0 * radiance_13;
        }
        if(!PathSamples_0())
        {
            _S1650 = (Luminance_0(specularShare_0)) >= 0.10000000149011612f;
        }
        else
        {
            _S1650 = false;
        }
        if(_S1650)
        {
            EmitterRandom_0 random_11 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(9541U, 62609U), gSetModelInstances_gEmitterData_0[frameIndex_16].Load(int(0)).frame_0);
            float _S1668 = max(coneWidth_1, _S1659);
            float _S1669 = _S1668 * _S1668;
            EmitterReservoir_0 reservoir_4 = EmitterCandidates_0(position_68, normal_59, 2U, _S1669, random_11);
            bool visible_5;
            bool throughGlass_2;
            float3 irradiance_2 = EmitterShade_0(reservoir_4, position_68, normal_59, _S1659, _S1669, true, true, false, visible_5, throughGlass_2);
            if(visible_5)
            {
                Surface_0 specular_6 = surface_16;
                specular_6.diffuseColor_0 = _S1652;
                EmitterPoint_0 _S1670 = EmitterPointAt_0(reservoir_4.triangle_0, reservoir_4.barycentrics_3);
                float3 toPoint_3 = normalize(_S1670.position_62 - position_68);
                radiance_14 = radiance_14 + BaseLobe_0(specular_6, view_45, toPoint_3, max(dot(normal_59, toPoint_3), 9.9999997473787516e-05f)) * irradiance_2;
            }
        }
    }
    indirect_0.wanted_0 = true;
    indirect_0.position_44 = position_68;
    indirect_0.normal_35 = normal_59;
    indirect_0.direction_26 = direction_36;
    indirect_0.roughness_20 = surface_16.roughness_11;
    indirect_0.nearNormal_0 = hit_16.normal_2;
    indirect_0.nearBias_0 = _S1659;
    indirect_0.width_4 = coneWidth_1;
    indirect_0.diffuse_1 = surface_16.diffuseColor_0;
    indirect_0.specular_2 = specularShare_0;
    return radiance_14;
}

float3 TracedShade_0(BvhHit_0 hit_17, float3 origin_21, float3 direction_37, TracedCone_0 cone_4, float roughness_26, bool fromGlass_0, out float t_7, out bool valid_2, out bool moving_6, out TracedIndirectRequest_0 indirect_1)
{
    t_7 = (float)0;
    valid_2 = (bool)0;
    moving_6 = (bool)0;
    indirect_1 = (TracedIndirectRequest_0)0;
    return (float3)0;
}

bool GiNearAccumulated_0(GiData_0 gi_20)
{
    return ((gi_20.nearGather_0) & 9U) == 1U;
}

struct GiNearSurface_0
{
    float distance_12;
    float3 normal_60;
    float frames_0;
    float mark_0;
};

GiNearSurface_0 GiNearSurfaceUnpack_0(float2 packed_1)
{
    uint bits_3 = asuint(packed_1.y);
    uint code_0 = bits_3 & 131071U;
    GiNearSurface_0 surface_17;
    surface_17.distance_12 = packed_1.x;
    surface_17.normal_60 = GiFromOctahedral_0(float2(float((bits_3 >> 17U) & 63U), float((bits_3 >> 23U) & 63U)) / 63.0f * 2.0f - 1.0f);
    float _S1674;
    if(code_0 < 32768U)
    {
        _S1674 = float(code_0) / 128.0f;
    }
    else
    {
        _S1674 = float(code_0 - 32768U) + 256.0f;
    }
    surface_17.frames_0 = _S1674;
    if((bits_3 & 2147483648U) != 0U)
    {
        _S1674 = 1.0f;
    }
    else
    {
        _S1674 = 0.0f;
    }
    surface_17.mark_0 = _S1674;
    return surface_17;
}

GiNearSurface_0 GiNearSurfaceLoad_0(Texture2D<float4 > surfaces_0, int2 pixel_12)
{
    return GiNearSurfaceUnpack_0(surfaces_0.Load(int3(pixel_12, int(0))).xy);
}

float GiHeld_0(float3 position_69)
{
    uint _S1675 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_6 = 0U;
    float unheld_2 = 1.0f;
    for(;;)
    {
        bool _S1676;
        if(clipIt_6 < _S1675)
        {
            _S1676 = unheld_2 > 0.0f;
        }
        else
        {
            _S1676 = false;
        }
        if(_S1676)
        {
        }
        else
        {
            break;
        }
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_6), position_69);
        clipIt_6 = clipIt_6 + 1U;
        unheld_2 = unheld_3;
    }
    return 1.0f - unheld_2;
}

bool TracedIndirectSeen_0(float3 position_70, float3 normal_61, out float3 light_40)
{
    light_40 = (float3)0.0f;
    StructuredBuffer<ViewData_0 > _S1677 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1678 = gShadingViewId_0;
    GiData_0 gi_21 = GiClip_0(0U);
    bool _S1679;
    if((gi_21.enabled_1) == 0U)
    {
        _S1679 = true;
    }
    else
    {
        _S1679 = !GiNearAccumulated_0(gi_21);
    }
    if(_S1679)
    {
        _S1679 = true;
    }
    else
    {
        _S1679 = (gi_21.nearShow_0) != 0U;
    }
    if(_S1679)
    {
        return false;
    }
    float4 clip_25 = mul(_S1677[_S1678].viewProjection_1, float4(position_70, 1.0f));
    float _S1680 = clip_25.w;
    if(_S1680 <= 0.0f)
    {
        return false;
    }
    float2 _S1681 = _S1677[_S1678].viewport_0.zw;
    float2 _S1682 = _S1677[_S1678].viewport_0.xy;
    float2 at_35 = (clip_25.xy / _S1680 * 0.5f + 0.5f) * _S1681 + _S1682;
    if(any(at_35 < _S1682))
    {
        _S1679 = true;
    }
    else
    {
        _S1679 = any(at_35 >= (_S1682 + _S1681));
    }
    if(_S1679)
    {
        return false;
    }
    int2 _S1683 = int2(at_35);
    uint current_1 = (gi_21.nearFrame_0) & 1U;
    GiNearSurface_0 surface_18 = GiNearSurfaceLoad_0(gSetGlobalTextures_gTextures_0[36U + current_1], _S1683);
    float expected_2 = distance(_S1677[_S1678].eyePosition_0.xyz, position_70);
    if((surface_18.distance_12) < 0.0f)
    {
        _S1679 = true;
    }
    else
    {
        _S1679 = (abs(surface_18.distance_12 - expected_2)) > (0.0099999997764825821f * expected_2);
    }
    if(_S1679)
    {
        _S1679 = true;
    }
    else
    {
        _S1679 = (dot(surface_18.normal_60, normal_61)) < 0.89999997615814209f;
    }
    if(_S1679)
    {
        return false;
    }
    float4 near_0 = gSetGlobalTextures_gTextures_0[38U + current_1].Load(int3(_S1683, int(0)));
    float _S1684 = near_0.w;
    if(!(_S1684 >= 0.10000000149011612f))
    {
        return false;
    }
    light_40 = lerp(EnvironmentIrradiance_0(int(0), normal_61, position_70.y), near_0.xyz / _S1684, (float3)GiHeld_0(position_70));
    return true;
}

float EnvironmentSeenWhole_0(float3 indirect_2, float3 irradiance_3)
{
    float3 _S1685 = (float3)9.99999997475242708e-07f;
    float3 stops_0 = abs(log2(max(indirect_2, _S1685) / max(irradiance_3, _S1685)));
    return 1.0f - smoothstep(0.0f, 0.5f, max(stops_0.x, max(stops_0.y, stops_0.z)));
}

float ReflectionIndirectShare_0(float roughness_27, float whole_0)
{
    return smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_27) * (1.0f - whole_0);
}

float3 GiVoxelCoordinate_0(GiData_0 gi_22, float3 position_71, uint level_14)
{
    return (position_71 - gi_22.volumeOrigin_0.xyz) / (gi_22.volumeOrigin_0.w * float(1U << level_14));
}

GiSample_0 GiSampleVoxel_0(GiClipView_0 gi_23, int3 at_36)
{
    int4 texel_5 = int4(at_36.x + int(gi_23.volumeImageX_1), at_36.y, at_36.z + int(gi_23.volumeImage_1.w), int(0));
    float4 last_6 = gSetGlobalTextures_gGiVolumes_0[int(4)].Load(texel_5);
    GiSample_0 result_20;
    float _S1686 = last_6.w;
    bool _S1687 = _S1686 > 1.00000001168609742e-07f;
    result_20.valid_1 = _S1687;
    float scale_7;
    if(_S1687)
    {
        scale_7 = 1.0f / _S1686;
    }
    else
    {
        scale_7 = 0.0f;
    }
    result_20.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].Load(texel_5) * scale_7;
    result_20.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].Load(texel_5) * scale_7;
    result_20.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].Load(texel_5) * scale_7;
    result_20.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].Load(texel_5) * scale_7;
    float3 _S1688 = last_6.xyz * scale_7;
    if(result_20.valid_1)
    {
        scale_7 = _S1686;
    }
    else
    {
        scale_7 = 0.0f;
    }
    result_20.last_4 = float4(_S1688, scale_7);
    result_20.inside_0 = true;
    result_20.held_0 = 1.0f;
    return result_20;
}

float GiNearVoxelSize_0(float3 position_72)
{
    uint _S1689 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_7 = 0U;
    float remaining_4 = 1.0f;
    float size_13 = 0.0f;
    for(;;)
    {
        bool _S1690;
        if(clipIt_7 < _S1689)
        {
            _S1690 = remaining_4 > 0.0f;
        }
        else
        {
            _S1690 = false;
        }
        if(_S1690)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_26 = GiClipViewAt_0(clipIt_7);
        float weight_8 = GiClipWeight_0(clip_26, position_72);
        if(weight_8 <= 0.0f)
        {
            clipIt_7 = clipIt_7 + 1U;
            continue;
        }
        float share_16 = remaining_4 * weight_8;
        float size_14 = size_13 + share_16 * clip_26.volumeOrigin_1.w;
        remaining_4 = remaining_4 - share_16;
        size_13 = size_14;
        clipIt_7 = clipIt_7 + 1U;
    }
    if(remaining_4 < 1.0f)
    {
        remaining_4 = size_13 / (1.0f - remaining_4);
    }
    else
    {
        remaining_4 = 0.0f;
    }
    return remaining_4;
}

bool GiHitSample_0(GiData_0 walk_6, float3 position_73, float3 normal_62, float3 from_12, out GiSample_0 sample_9)
{
    float4 _S1691 = (float4)0.0f;
    sample_9.r_6 = _S1691;
    sample_9.g_1 = _S1691;
    sample_9.b_2 = _S1691;
    sample_9.z_0 = _S1691;
    sample_9.last_4 = _S1691;
    sample_9.valid_1 = false;
    sample_9.inside_0 = false;
    sample_9.held_0 = 0.0f;
    uint index_12;
    float4 radiance_15;
    GiVoxel_0 voxel_18;
    uint clipIndex_4;
    bool _S1692 = GiHitVoxelFrom_1(walk_6.clip_0, walk_6.clipCount_0, position_73, normal_62, from_12, index_12, radiance_15, voxel_18, clipIndex_4);
    if(!_S1692)
    {
        return false;
    }
    GiVoxel_0 kept_20 = gSetModelInstances_gGiStaticVoxels_0[index_12];
    bool _S1693;
    if((gSetModelInstances_gGiStaticVoxels_0[index_12].albedo_0) != (voxel_18.albedo_0))
    {
        _S1693 = true;
    }
    else
    {
        _S1693 = (kept_20.normal_0) != (voxel_18.normal_0);
    }
    if(_S1693)
    {
        return false;
    }
    GiClipView_0 clip_27 = GiClipViewAt_0(clipIndex_4);
    uint3 size_15 = clip_27.volumeSize_1.xyz;
    uint local_7 = index_12 - clip_27.voxelFirst_1;
    uint _S1694 = size_15.x;
    uint _S1695 = local_7 % _S1694;
    int _S1696 = int(_S1695);
    uint _S1697 = local_7 / _S1694;
    uint _S1698 = size_15.y;
    uint _S1699 = _S1697 % _S1698;
    int _S1700 = int(_S1699);
    uint _S1701 = local_7 / (_S1694 * _S1698);
    sample_9 = GiSampleVoxel_0(clip_27, int3(_S1696, _S1700, int(_S1701)));
    return sample_9.valid_1;
}

void GiSidesClips_0(float3 position_74, float3 normal_63, out uint  clips_0[int(2)])
{
    clips_0[int(0)] = 4294967295U;
    clips_0[int(1)] = 4294967295U;
    uint _S1702 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_8 = 0U;
    float remaining_5 = 1.0f;
    uint found_6 = 0U;
    for(;;)
    {
        bool _S1703;
        if(clipIt_8 < _S1702)
        {
            _S1703 = remaining_5 > 0.0f;
        }
        else
        {
            _S1703 = false;
        }
        bool _S1704;
        if(_S1703)
        {
            _S1704 = found_6 < 2U;
        }
        else
        {
            _S1704 = false;
        }
        if(_S1704)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_28 = GiClipViewAt_0(clipIt_8);
        float weight_9 = GiClipWeight_0(clip_28, position_74);
        if(weight_9 <= 0.0f)
        {
            clipIt_8 = clipIt_8 + 1U;
            continue;
        }
        float3 _S1705 = float3(clip_28.volumeSize_1.xyz);
        float _S1706 = clip_28.volumeOrigin_1.w;
        float3 _S1707 = (position_74 + normal_63 * (0.5f * _S1706) - clip_28.volumeOrigin_1.xyz) / _S1706;
        float3 coordinate_10 = _S1707;
        coordinate_10[int(0)] = clamp(_S1707.x, 0.5f, _S1705.x - 0.5f) + float(clip_28.volumeImageX_1);
        coordinate_10[int(2)] = clamp(coordinate_10.z, 0.5f, _S1705.z - 0.5f) + float(clip_28.volumeImage_1.w);
        float4 last_7 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], coordinate_10 / float3(clip_28.volumeImage_1.xyz), 0.0f);
        float _S1708 = last_7.w;
        float settled_0;
        if(_S1708 > 1.00000001168609742e-07f)
        {
            settled_0 = 1.0f - GiYoung_0(last_7.z / _S1708);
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
        uint _S1709 = found_6 + 1U;
        clips_0[found_6] = clipIt_8;
        remaining_5 = remaining_5 - remaining_5 * weight_9 * settled_0;
        found_6 = _S1709;
        clipIt_8 = clipIt_8 + 1U;
    }
    return;
}

bool GiMarkedApart_0(float4 texel_6)
{
    float _S1710 = texel_6.w;
    float marks_1;
    if(_S1710 > 0.0f)
    {
        marks_1 = texel_6.z / _S1710;
    }
    else
    {
        marks_1 = 0.0f;
    }
    return (fmod(marks_1, 128.0f)) > 32.0f;
}

uint GiSidesPlain_0(GiClipView_0 clip_29)
{
    return (536870912U | (((clip_29.level_1) & 3U) << 27U)) | 16384U;
}

uint GiSidesHeader_0(GiClipView_0 clip_30, int3 base_5)
{
    uint3 parity_1 = uint3(base_5) & 1U;
    return ((536870912U | (((clip_30.level_1) & 3U) << 27U)) | ((((parity_1.x) | ((parity_1.y) << 1U)) | ((parity_1.z) << 2U)) << 8U)) | 255U;
}

bool GiAheadPlaneKnown_0(uint word_3)
{
    return (word_3 >> int(16)) != 0U;
}

float GiAheadPlane_0(uint word_4)
{
    return float((word_4 >> int(16)) - 1U) / 65534.0f * 4.0f - 3.0f;
}

bool GiClipSees_0(GiClipView_0 gi_24, float3 position_75, float3 normal_64, int3 at_37)
{
    uint index_13 = gi_24.voxelFirst_1 + GiVoxelIndex_0(uint3(at_37), gi_24.volumeSize_1.xyz);
    GiVoxel_0 voxel_19 = gSetModelInstances_gGiVoxels_0[index_13];
    float _S1711 = gi_24.volumeOrigin_1.w;
    float3 point_13 = position_75 + normal_64 * (0.10000000149011612f * _S1711);
    uint ahead_2 = gSetModelInstances_gGiAhead_0[index_13];
    float3 _S1712 = GiVoxelApex_0(gi_24, index_13, gSetModelInstances_gGiVoxels_0[index_13], at_37);
    bool _S1713;
    if(((gSetModelInstances_gGiVoxels_0[index_13].albedo_0) >> int(24)) != 0U)
    {
        _S1713 = GiAheadPlaneKnown_0(ahead_2);
    }
    else
    {
        _S1713 = false;
    }
    float3 from_13;
    if(_S1713)
    {
        from_13 = gi_24.volumeOrigin_1.xyz + (float3(at_37) + 0.5f) * _S1711 + GiVoxelNormal_0(voxel_19.normal_0) * ((GiAheadPlane_0(ahead_2) + 0.10000000149011612f) * _S1711);
    }
    else
    {
        from_13 = _S1712;
    }
    bool _S1714 = GiPointSees_0(gi_24, from_13, point_13);
    return _S1714;
}

uint GiSidesMask_0(GiClipView_0 clip_31, float3 position_76, float3 normal_65)
{
    uint3 _S1715 = clip_31.volumeSize_1.xyz;
    float _S1716 = clip_31.volumeOrigin_1.w;
    int3 _S1717 = int3(floor((position_76 + normal_65 * (0.10000000149011612f * _S1716) - clip_31.volumeOrigin_1.xyz) / _S1716));
    bool marked_0 = false;
    uint voxelIt_0 = 0U;
    for(;;)
    {
        bool _S1718;
        if(voxelIt_0 < 27U)
        {
            _S1718 = !marked_0;
        }
        else
        {
            _S1718 = false;
        }
        if(_S1718)
        {
        }
        else
        {
            break;
        }
        int3 at_38 = _S1717 + int3(int(voxelIt_0 % 3U), int(voxelIt_0 / 3U % 3U), int(voxelIt_0 / 9U)) - int(1);
        if(GiInside_0(at_38, _S1715))
        {
            marked_0 = GiMarkedApart_0(gSetGlobalTextures_gGiVolumes_0[int(4)].Load(int4(at_38.x + int(clip_31.volumeImageX_1), at_38.y, at_38.z + int(clip_31.volumeImage_1.w), int(0))));
        }
        else
        {
            marked_0 = false;
        }
        voxelIt_0 = voxelIt_0 + 1U;
    }
    if(!marked_0)
    {
        return GiSidesPlain_0(clip_31);
    }
    int3 _S1719 = int3(floor(GiSidesTap_0(clip_31, position_76, normal_65)));
    uint _S1720 = GiSidesHeader_0(clip_31, _S1719);
    uint cornerIt_8 = 0U;
    uint mask_5 = _S1720;
    for(;;)
    {
        if(cornerIt_8 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 at_39 = _S1719 + int3(int(cornerIt_8 & 1U), int((cornerIt_8 >> int(1)) & 1U), int(cornerIt_8 >> int(2)));
        if(!GiInside_0(at_39, _S1715))
        {
            marked_0 = true;
        }
        else
        {
            bool _S1721 = GiClipSees_0(clip_31, position_76, normal_65, at_39);
            marked_0 = _S1721;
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

GiSeen_0 GiSeenAt_0(float3 position_77, float3 normal_66)
{
    uint  clips_1[int(2)];
    GiSidesClips_0(position_77, normal_66, clips_1);
    GiSeen_0 seen_12;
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
        uint _S1722 = slotIt_2;
        uint _S1723 = slotIt_2;
        uint _S1724;
        if((clips_1[_S1723]) != 4294967295U)
        {
            uint _S1725 = GiSidesMask_0(GiClipViewAt_0(clips_1[_S1723]), position_77, normal_66);
            _S1724 = _S1725;
        }
        else
        {
            _S1724 = 0U;
        }
        seen_12.masks_0[_S1722] = _S1724;
        slotIt_2 = slotIt_2 + 1U;
    }
    return seen_12;
}

uint GiFlagIndex_0(GiData_0 gi_25, uint block_0)
{
    return gi_25.flagFirst_0 + block_0 * 3U;
}

bool GiMovingSurface_0(float3 position_78, float3 normal_67)
{
    uint _S1726 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_9 = 0U;
    for(;;)
    {
        if(clipIt_9 < _S1726)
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
        uint3 size_16 = GiLevelSize_0(gi_26, 0U);
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_26, position_78, 0U))), size_16))
        {
            clipIt_9 = clipIt_9 + 1U;
            continue;
        }
        uint3 _S1727 = GiLevelSize_0(gi_26, 2U);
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
            int3 _S1728 = int3(floor(GiVoxelCoordinate_0(gi_26, position_78 + normal_67 * (0.5f * float(stepIt_0) * gi_26.volumeOrigin_0.w), 0U)));
            bool _S1729;
            if(!GiInside_0(_S1728, size_16))
            {
                _S1729 = true;
            }
            else
            {
                _S1729 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_26, GiVoxelIndex_0(uint3(_S1728) >> 2U, _S1727)) + 1U] != (gi_26.frameStamp_0);
            }
            if(_S1729)
            {
                stepIt_0 = stepIt_0 + int(1);
                continue;
            }
            uint index_14 = gi_26.voxelFirst_0 + GiVoxelIndex_0(uint3(_S1728), size_16);
            GiVoxel_0 held_4 = gSetModelInstances_gGiVoxels_0[index_14];
            GiVoxel_0 kept_21 = gSetModelInstances_gGiStaticVoxels_0[index_14];
            bool _S1730;
            if((gSetModelInstances_gGiVoxels_0[index_14].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_14].albedo_0))
            {
                _S1730 = true;
            }
            else
            {
                _S1730 = (held_4.normal_0) != (kept_21.normal_0);
            }
            if(_S1730)
            {
                return true;
            }
            stepIt_0 = stepIt_0 + int(1);
        }
        return false;
    }
    return false;
}

float3 GiSurfaceBias_0(float3 normal_68, float3 view_46, bool moving_7)
{
    uint frameIndex_17 = gPushConstants_0.frameIndex_0;
    bool anchored_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        anchored_0 = (gSetModelInstances_gGi_0[frameIndex_17][int(0)].cacheRayCount_0) != 0U;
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
    float3 _S1731;
    if(anchored_0)
    {
        _S1731 = normal_68 * 0.5f;
    }
    else
    {
        _S1731 = normal_68 * 0.75f + view_46 * 1.5f;
    }
    return _S1731;
}

float3 GiSurfaceBias_1(float3 position_79, float3 normal_69, float3 view_47, out bool moving_8)
{
    bool _S1732 = GiMovingSurface_0(position_79, normal_69);
    moving_8 = _S1732;
    return GiSurfaceBias_0(normal_69, view_47, _S1732);
}

float GiWorldClipLevel_0(float3 position_80)
{
    uint _S1733 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint last_8 = 0U;
    uint clipIt_10 = 0U;
    float remaining_6 = 1.0f;
    float level_15 = 0.0f;
    for(;;)
    {
        bool _S1734;
        if(clipIt_10 < _S1733)
        {
            _S1734 = remaining_6 > 0.0f;
        }
        else
        {
            _S1734 = false;
        }
        if(_S1734)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_32 = GiClipViewAt_0(clipIt_10);
        float weight_10 = GiClipWeight_0(clip_32, position_80);
        if(weight_10 <= 0.0f)
        {
            uint _S1735 = clipIt_10 + 1U;
            last_8 = clip_32.level_1;
            clipIt_10 = _S1735;
            continue;
        }
        float _S1736 = remaining_6 * weight_10;
        float level_16 = level_15 + _S1736 * float(clip_32.level_1);
        remaining_6 = remaining_6 - _S1736;
        level_15 = level_16;
        uint _S1735 = clipIt_10 + 1U;
        last_8 = clip_32.level_1;
        clipIt_10 = _S1735;
    }
    return level_15 + remaining_6 * float(last_8);
}

uint GiFinestClipHolding_0(float3 position_81, uint clip_33)
{
    uint clipIt_11 = 0U;
    for(;;)
    {
        if(clipIt_11 < clip_33)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 view_48 = GiClipViewAt_0(clipIt_11);
        if(all((abs(position_81 - view_48.fadeCenter_1.xyz)) < (view_48.fadeExtent_1.xyz)))
        {
            return clipIt_11;
        }
        clipIt_11 = clipIt_11 + 1U;
    }
    return clip_33;
}

uint GiWorldHash_0(int3 place_19, uint level_17, uint bucket_4)
{
    return GiWorldMix_0((uint(place_19.x) * 73856093U) ^ (GiWorldMix_0((uint(place_19.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_19.z) * 83492791U) ^ (level_17 << int(3))) ^ bucket_4)))));
}

uint GiWorldKey_0(int3 place_20, uint level_18, uint bucket_5)
{
    return (GiWorldMix_0((uint(place_20.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_20.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_20.y) * 2654435761U) ^ (bucket_5 << int(5))) ^ level_18) ^ 2769414579U)))))) | 1U;
}

uint GiWorldCellWord_0(uint cell_7, uint word_5)
{
    return 8U + cell_7 * 37U + word_5;
}

void GiWorldSeed_0(uint cell_8, int3 place_21, uint level_19, uint bucket_6)
{
    uint frameIndex_18 = gPushConstants_0.frameIndex_0;
    uint _S1737 = level_19 + 1U;
    if(_S1737 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {
        return;
    }
    int3 parentPlace_0 = place_21 >> int(1);
    uint _S1738 = GiWorldHash_0(parentPlace_0, _S1737, bucket_6);
    uint _S1739 = GiWorldKey_0(parentPlace_0, _S1737, bucket_6);
    uint _S1740 = gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldCellCount_0;
    uint parent_0 = 4294967295U;
    uint probeIt_1 = 0U;
    for(;;)
    {
        bool _S1741;
        if(probeIt_1 < 16U)
        {
            _S1741 = parent_0 == 4294967295U;
        }
        else
        {
            _S1741 = false;
        }
        if(_S1741)
        {
        }
        else
        {
            break;
        }
        uint index_15 = (_S1738 + probeIt_1) & (_S1740 - 1U);
        uint found_7 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)] == 0U)
        {
            break;
        }
        if(found_7 == _S1739)
        {
            parent_0 = index_15;
        }
        probeIt_1 = probeIt_1 + 1U;
    }
    if(parent_0 == 4294967295U)
    {
        return;
    }
    uint count_10 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 2U)];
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
        uint _S1742 = 4U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1742)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1742)];
        uint _S1743 = 16U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1743)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1743)];
        wordIt_0 = wordIt_0 + 1U;
    }
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 2U)] = min(count_10, 64U);
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 15U)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 15U)];
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 3U)] = min(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 3U)], 64U);
    return;
}

uint GiWorldFind_0(int3 place_22, uint level_20, uint bucket_7, bool insert_1)
{
    uint stalestAge_2;
    uint stalest_2;
    uint _S1744 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;
    uint _S1745 = GiWorldHash_0(place_22, level_20, bucket_7);
    uint key_1 = GiWorldKey_0(place_22, level_20, bucket_7);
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
        uint index_16 = (_S1745 + probeIt_2) & (_S1744 - 1U);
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
                uint _S1746;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S1746);
                GiWorldSeed_0(index_16, place_22, level_20, bucket_7);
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
    bool _S1747;
    if(stalest_3 != 4294967295U)
    {
        _S1747 = stalestAge_3 > 0U;
    }
    else
    {
        _S1747 = false;
    }
    if(_S1747)
    {
        uint keyWord_2 = GiWorldCellWord_0(stalest_3, 0U);
        uint old_12 = gSetModelInstances_gGiWorld_0[keyWord_2];
        uint previous_3;
        InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_2], gSetModelInstances_gGiWorld_0[keyWord_2], key_1, previous_3);
        if(previous_3 == old_12)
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
            uint _S1748;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S1748);
            GiWorldSeed_0(stalest_3, place_22, level_20, bucket_7);
            return stalest_3;
        }
        if(previous_3 == key_1)
        {
            return stalest_3;
        }
    }
    uint _S1749;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S1749);
    return 4294967295U;
}

float3 GiWorldWhereOf_0(uint cell_9)
{
    uint first_13 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 34U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 34U)] == 0U)
    {
        return (float3)-2.0f;
    }
    return float3(asfloat(first_13), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 35U)]), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 36U)])) - 1.0f;
}

float GiWorldReach_0(GiClipView_0 clip_34, float3 from_14, float3 to_3)
{
    uint3 size_17 = clip_34.volumeSize_1.xyz;
    float _S1750 = clip_34.volumeOrigin_1.w;
    float3 start_2 = (from_14 - clip_34.volumeOrigin_1.xyz) / _S1750;
    float3 delta_1 = (to_3 - from_14) / _S1750;
    float end_2 = length(delta_1);
    if(end_2 <= 9.99999997475242708e-07f)
    {
        return 1.0f;
    }
    float3 direction_38 = delta_1 / end_2;
    int3 _S1751 = int3(floor(start_2));
    int3 voxel_20 = _S1751;
    vector<bool,3> _S1752 = direction_38 >= 0.0f;
    int3 _S1753 = select(_S1752, (int3)int(1), (int3)int(-1));
    float3 inverse_2 = 1.0f / max(abs(direction_38), (float3)9.99999993922529029e-09f);
    float3 next_4 = select(_S1752, float3(_S1751 + int(1)) - start_2, start_2 - float3(_S1751)) * inverse_2;
    bool clear_1;
    if(!GiInside_0(_S1751, size_17))
    {
        clear_1 = true;
    }
    else
    {
        clear_1 = ((gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)].albedo_0) >> int(24)) == 0U;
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
        float _S1754 = min(next_4.x, min(next_4.y, next_4.z));
        if(_S1754 >= end_2)
        {
            break;
        }
        bool _S1755;
        if((next_4.x) < (next_4.y))
        {
            _S1755 = (next_4.x) < (next_4.z);
        }
        else
        {
            _S1755 = false;
        }
        if(_S1755)
        {
            next_4[int(0)] = next_4[int(0)] + inverse_2.x;
            voxel_20[int(0)] = voxel_20[int(0)] + _S1753.x;
        }
        else
        {
            if((next_4.y) < (next_4.z))
            {
                next_4[int(1)] = next_4[int(1)] + inverse_2.y;
                voxel_20[int(1)] = voxel_20[int(1)] + _S1753.y;
            }
            else
            {
                next_4[int(2)] = next_4[int(2)] + inverse_2.z;
                voxel_20[int(2)] = voxel_20[int(2)] + _S1753.z;
            }
        }
        if(!GiInside_0(voxel_20, size_17))
        {
            return 1.0f;
        }
        GiVoxel_0 found_9 = gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)];
        if(((gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)].albedo_0) >> int(24)) != 0U)
        {
            bool _S1756;
            if(!clear_1)
            {
                _S1756 = (dot(GiVoxelNormal_0(found_9.normal_0), direction_38)) > -0.5f;
            }
            else
            {
                _S1756 = false;
            }
            if(_S1756)
            {
                stepIt_1 = stepIt_1 + 1U;
                continue;
            }
            return _S1754 / end_2;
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
        uint _S1757 = wordIt_1 * 2U;
        halves_0[_S1757] = pair_0.x;
        halves_0[_S1757 + 1U] = pair_0.y;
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
        uint _S1758 = faceIt_0 * 3U;
        faces_2[faceIt_0] = float3(halves_0[_S1758], halves_0[_S1758 + 1U], halves_0[_S1758 + 2U]);
        faceIt_0 = faceIt_0 + 1U;
    }
    return;
}

void GiWorldLoadFaces_0(uint cell_10, out float3  faces_3[int(6)], uint first_14)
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
        uint _S1759 = wordIt_2 / 4U;
        uint _S1760 = wordIt_2 % 4U;
        uint _S1761;
        if(wordIt_2 < 9U)
        {
            _S1761 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, first_14 + wordIt_2)];
        }
        else
        {
            _S1761 = 0U;
        }
        words_1[_S1759][_S1760] = _S1761;
        wordIt_2 = wordIt_2 + 1U;
    }
    GiCacheUnpackFaces_0(words_1, faces_3);
    return;
}

float GiWorldLevelFaces_0(float3 position_82, float3 normal_70, uint bucket_8, uint level_21, GiClipView_0 clip_35, float3 lifted_0, float lift_0, float share_17, inout float3  sum_6[int(6)])
{
    float side_2 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_21);
    float3 coordinate_11 = position_82 / side_2 - 0.5f;
    int3 _S1762 = int3(floor(coordinate_11));
    float3 _S1763 = coordinate_11 - float3(_S1762);
    uint _S1764 = min(bucket_8, 5U) / 2U;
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
        float3 weights_12 = lerp(1.0f - _S1763, _S1763, float3(corner_7));
        weights_12[_S1764] = 1.0f;
        float weight_11 = weights_12.x * weights_12.y * weights_12.z;
        if(weight_11 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        int3 _S1765 = _S1762 + corner_7;
        uint cell_11 = GiWorldFind_0(_S1765, level_21, bucket_8, false);
        if(cell_11 == 4294967295U)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float3 where_0 = GiWorldWhereOf_0(cell_11);
        float3 where_1;
        if((where_0.x) < -1.0f)
        {
            where_1 = (float3)0.5f;
        }
        else
        {
            where_1 = where_0;
        }
        float weight_12 = weight_11 * saturate((0.75f - abs(coordinate_11[_S1764] + 0.5f - float(_S1762[_S1764] + corner_7[_S1764]) - where_1[_S1764])) / 0.5f);
        if(weight_12 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float weight_13 = weight_12 * min(float(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 3U)]) / 16.0f, 1.0f) * saturate((192.0f - float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 1U)])) / 128.0f);
        if(weight_13 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float3 target_2 = (float3(_S1765) + where_1) * side_2;
        float weight_14 = weight_13 * GiWorldReach_0(clip_35, lifted_0, target_2 + normal_70 * (lift_0 - dot(target_2 - position_82, normal_70)));
        if(weight_14 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        float3  cellFaces_0[int(6)];
        GiWorldLoadFaces_0(cell_11, cellFaces_0, 16U);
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
        sum_6[faceIt_1] = sum_6[faceIt_1] + levelSum_0[faceIt_1] * (share_17 * covered_4 / weightSum_0);
        faceIt_1 = faceIt_1 + 1U;
    }
    return covered_4;
}

bool GiWorldFaces_0(float3 position_83, float3 normal_71, out float3  faces_4[int(6)], out float confidence_0)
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
    uint frameIndex_19 = gPushConstants_0.frameIndex_0;
    bool _S1766;
    if(Skipped_0(4U))
    {
        _S1766 = true;
    }
    else
    {
        _S1766 = (gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldOn_0) == 0U;
    }
    if(_S1766)
    {
        return false;
    }
    uint _S1767 = gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldLevelCount_0 - 1U;
    float _S1768 = min(GiWorldClipLevel_0(position_83), float(_S1767));
    uint _S1769 = GiWorldBucket_0(normal_71);
    uint lower_0 = uint(floor(_S1768));
    float _S1770 = _S1768 - float(lower_0);
    GiClipView_0 clip_36 = GiClipViewAt_0(GiFinestClipHolding_0(position_83, gSetModelInstances_gGi_0[frameIndex_19][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_36.volumeOrigin_1.w;
    float3 _S1771 = position_83 + normal_71 * lift_1;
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
        uint _S1772 = min(lower_0 + passIt_0, _S1767);
        float share_18;
        if(passIt_0 == 0U)
        {
            share_18 = 1.0f - _S1770;
        }
        else
        {
            share_18 = _S1770;
        }
        if(share_18 <= 0.0f)
        {
            passIt_0 = passIt_0 + 1U;
            continue;
        }
        float _S1773 = GiWorldLevelFaces_0(position_83, normal_71, _S1769, _S1772, clip_36, _S1771, lift_1, share_18, faces_4);
        confidence_0 = confidence_0 + share_18 * _S1773;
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

GiSample_0 GiWorldBlend_0(GiSample_0 sample_10, float3 position_84, float3 normal_72)
{
    GiSample_0 _S1774 = sample_10;
    float3  faces_5[int(6)];
    float confidence_1;
    bool _S1775 = GiWorldFaces_0(position_84, normal_72, faces_5, confidence_1);
    if(!_S1775)
    {
        return _S1774;
    }
    float keep_0;
    if(_S1774.valid_1)
    {
        keep_0 = 1.0f - confidence_1;
    }
    else
    {
        keep_0 = 0.0f;
    }
    float take_0 = 1.0f - keep_0;
    _S1774.r_6 = _S1774.r_6 * keep_0 + float4(faces_5[int(0)].x, faces_5[int(1)].x, faces_5[int(2)].x, faces_5[int(3)].x) * take_0;
    _S1774.g_1 = _S1774.g_1 * keep_0 + float4(faces_5[int(0)].y, faces_5[int(1)].y, faces_5[int(2)].y, faces_5[int(3)].y) * take_0;
    _S1774.b_2 = _S1774.b_2 * keep_0 + float4(faces_5[int(0)].z, faces_5[int(1)].z, faces_5[int(2)].z, faces_5[int(3)].z) * take_0;
    _S1774.z_0 = _S1774.z_0 * keep_0 + float4(faces_5[int(4)].x, faces_5[int(5)].x, faces_5[int(4)].y, faces_5[int(5)].y) * take_0;
    _S1774.last_4.xy = _S1774.last_4.xy * keep_0 + float2(faces_5[int(4)].z, faces_5[int(5)].z) * take_0;
    _S1774.valid_1 = true;
    return _S1774;
}

GiSample_0 GiSampleSurface_0(float3 position_85, float3 normal_73, float3 view_49, GiSeen_0 seen_13, bool retry_0, out bool moving_9, bool world_0)
{
    float3 bias_5 = GiSurfaceBias_1(position_85, normal_73, view_49, moving_9);
    GiSample_0 sample_11 = GiSampleAt_0(position_85, normal_73, bias_5, seen_13);
    bool _S1776;
    if(retry_0)
    {
        _S1776 = !sample_11.valid_1;
    }
    else
    {
        _S1776 = false;
    }
    if(_S1776)
    {
        _S1776 = sample_11.inside_0;
    }
    else
    {
        _S1776 = false;
    }
    GiSample_0 sample_12;
    if(_S1776)
    {
        sample_12 = GiSampleAt_0(position_85, normal_73, bias_5 * 2.0f, seen_13);
    }
    else
    {
        sample_12 = sample_11;
    }
    if(world_0)
    {
        _S1776 = !moving_9;
    }
    else
    {
        _S1776 = false;
    }
    if(_S1776)
    {
        GiSample_0 _S1777 = GiWorldBlend_0(sample_12, position_85, normal_73);
        sample_12 = _S1777;
    }
    return sample_12;
}

void GiMarkSeenHit_0(float3 position_86, float3 bias_6, float width_7)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) == 0U)
    {
        return;
    }
    uint _S1778 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_12 = 0U;
    float remaining_7 = 1.0f;
    for(;;)
    {
        bool _S1779;
        if(clipIt_12 < _S1778)
        {
            _S1779 = remaining_7 > 0.0f;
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
        GiClipView_0 clip_37 = GiClipViewAt_0(clipIt_12);
        float weight_15 = GiClipWeight_0(clip_37, position_86);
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
        float _S1780 = clip_37.volumeOrigin_1.w;
        bool _S1781;
        if(width_7 > _S1780)
        {
            _S1781 = true;
        }
        else
        {
            uint _S1782 = clip_37.frameStamp_1 % period_0;
            _S1781 = _S1782 != 0U;
        }
        if(_S1781)
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        int3 _S1783 = int3(floor((position_86 + bias_6 * _S1780 - clip_37.volumeOrigin_1.xyz) / _S1780 / 4.0f));
        uint3 blocks_0 = GiLevelVoxels_0(clip_37.volumeSize_1.xyz, 2U);
        if(!GiInside_0(_S1783, blocks_0))
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        uint index_17 = clip_37.flagFirst_1 + GiVoxelIndex_0(uint3(_S1783), blocks_0) * 3U + 2U;
        if(gSetModelInstances_gGiFlags_0[index_17] != (clip_37.frameStamp_1))
        {
            gSetModelInstances_gGiFlags_0[index_17] = clip_37.frameStamp_1;
        }
        remaining_7 = remaining_8;
        clipIt_12 = clipIt_12 + 1U;
    }
    return;
}

float GiLookupTrust_0(GiSample_0 sample_13)
{
    float _S1784;
    if(sample_13.valid_1)
    {
        _S1784 = saturate(sample_13.last_4.w / 0.20000000298023224f);
    }
    else
    {
        _S1784 = 0.0f;
    }
    return _S1784;
}

GiScreen_0 GiScreenNone_0()
{
    float4x4 _S1785 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1786 = (float4)0.0f;
    ViewData_0 _S1787 = { _S1785, _S1786, _S1785, _S1786, _S1785, _S1786, _S1786, 0.0f, 0.0f, 0.0f, 0U, 0U, 0U, 0U, 0U };
    int2 _S1788 = (int2)int(0);
    float3 _S1789 = (float3)0.0f;
    GiScreen_0 screen_6;
    screen_6.valid_0 = false;
    screen_6.view_12 = _S1787;
    screen_6.pixel_0 = _S1788;
    screen_6.position_8 = _S1789;
    screen_6.normal_11 = _S1789;
    screen_6.metersPerPixel_0 = 0.0f;
    screen_6.turn_0 = 0U;
    screen_6.around_0 = _S1789;
    screen_6.valid_0 = false;
    screen_6.around_0 = (float3)-1.0f;
    return screen_6;
}

float3 TracedNearLight_0(GiData_0 gi_27, float3 position_87, float3 normal_74, float bias_7, float voxel_21, float3 fallback_0)
{
    float2 _S1790 = TracedRandom_1(gFragmentPixel_0 + uint2(17U, 59U));
    float3 t_8;
    float3 b_8;
    ShadowBasis_0(normal_74, t_8, b_8);
    float3 _S1791 = (float3)0.0f;
    uint rayIt_0 = 0U;
    float3 light_41 = _S1791;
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
        float2 u_10 = frac(_S1790 + float(rayIt_0) * float2(0.75487768650054932f, 0.56984031200408936f));
        float _S1792 = 6.2831854820251465f * u_10.y;
        float2 disk_1 = sqrt(u_10.x) * float2(cos(_S1792), sin(_S1792));
        float4 ray_5 = GiNearTrace_1(gi_27, position_87, normal_74, normalize(disk_1.x * t_8 + disk_1.y * b_8 + sqrt(max(1.0f - dot(disk_1, disk_1), 0.0f)) * normal_74), bias_7, voxel_21, false, GiScreenNone_0());
        if((ray_5.w) < 0.0f)
        {
            rayIt_0 = rayIt_0 + 1U;
            continue;
        }
        float known_1 = known_0 + 1.0f;
        light_41 = light_41 + ray_5.xyz;
        known_0 = known_1;
        rayIt_0 = rayIt_0 + 1U;
    }
    if(known_0 > 0.0f)
    {
        light_41 = light_41 / known_0;
    }
    else
    {
        light_41 = fallback_0;
    }
    return light_41;
}

void TracedIndirect_0(float3 position_88, float3 normal_75, float3 direction_39, float roughness_28, float3 nearNormal_1, float nearBias_1, float width_8, out float3 indirect_3, out float3 specularRadiance_0)
{
    indirect_3 = (float3)0;
    specularRadiance_0 = (float3)0;
}

float TracedGlossyDensity_0(float3 normal_76, float3 view_50, float alpha_6, float3 direction_40)
{
    if((dot(normal_76, direction_40)) <= 0.0f)
    {
        return 0.0f;
    }
    float _S1805 = max(dot(normal_76, view_50), 9.9999997473787516e-05f);
    float nDotH_3 = saturate(dot(normal_76, normalize(view_50 + direction_40)));
    float alpha2_2 = alpha_6 * alpha_6;
    float d_15 = nDotH_3 * nDotH_3 * (alpha2_2 - 1.0f) + 1.0f;
    return 2.0f * _S1805 / (_S1805 + sqrt(alpha2_2 + (1.0f - alpha2_2) * _S1805 * _S1805)) * alpha2_2 / (3.1415927410125732f * d_15 * d_15) / (4.0f * _S1805);
}

float3 TracedLobeLights_0(TracedLobe_0 at_40)
{
    return (float3)0;
}

float EmitterWalk_0(float3 position_89, float3 normal_77, float3 point_14, out uint triangle_3)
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
        uint bits_4 = asuint(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(node_2).axis_0.w);
        if((bits_4 & 2147483648U) != 0U)
        {
            triangle_3 = bits_4 & 1073741823U;
            return probability_3;
        }
        uint second_1 = bits_4 & 1073741823U;
        uint _S1813 = node_2 + 1U;
        EmitterNode_0 firstNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1813);
        EmitterNode_0 secondNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_1);
        float first_15 = EmitterImportance_0(firstNode_0, position_89, normal_77);
        float other_5 = EmitterImportance_0(secondNode_0, position_89, normal_77);
        float _S1814 = first_15 + other_5;
        if(!(_S1814 > 0.0f))
        {
            return 0.0f;
        }
        float3 _S1815 = (float3)0.0f;
        float3 _S1816 = max(max(firstNode_0.low_0.xyz - point_14, point_14 - firstNode_0.high_0.xyz), _S1815);
        float3 _S1817 = max(max(secondNode_0.low_0.xyz - point_14, point_14 - secondNode_0.high_0.xyz), _S1815);
        bool toFirst_0 = (dot(_S1816, _S1816)) <= (dot(_S1817, _S1817));
        float _S1818;
        if(toFirst_0)
        {
            _S1818 = first_15;
        }
        else
        {
            _S1818 = other_5;
        }
        float probability_4 = probability_3 * (_S1818 / _S1814);
        if(toFirst_0)
        {
            node_2 = _S1813;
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

float EmitterDensity_0(float3 position_90, float3 normal_78, float3 point_15)
{
    uint triangle_4;
    float probability_5 = EmitterWalk_0(position_90, normal_78, point_15, triangle_4);
    if(!(probability_5 > 0.0f))
    {
        return 0.0f;
    }
    EmitterTriangle_0 emitter_1 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_4);
    float3 across_11 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S1819 = max(length(across_11), 1.00000000317107685e-30f);
    float3 offset_9 = point_15 - position_90;
    float distance2_2 = dot(offset_9, offset_9);
    float cosine_14 = - dot(across_11 / _S1819, offset_9 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));
    float cosine_15;
    if(((asuint(emitter_1.edge2_0.w)) & 1U) != 0U)
    {
        cosine_15 = abs(cosine_14);
    }
    else
    {
        cosine_15 = cosine_14;
    }
    if(cosine_15 > 0.0f)
    {
        cosine_15 = probability_5 / (0.5f * _S1819) * distance2_2 / cosine_15;
    }
    else
    {
        cosine_15 = 0.0f;
    }
    return cosine_15;
}

float3 TracedGlossyEmitters_0(float3 position_91, float3 geometryNormal_18, float3 normal_79, float3 view_51, float alpha_7, float push_2, float nearest2_5, float3 take_1, float least_3, uint2 pixel_13, bool balanced_0)
{
    return (float3)0;
}

float3 TracedPath_0(GlassPath_0 path_2, TracedCone_0 cone_5, float traveled_0, float roughness_29, uint queryCount_0, bool reflection_1, TracedLobe_0 lobe_4, float3 take_2, float least_4, out float t_9, out bool valid_3, out bool moving_11, out float3 highlights_0, out float3 own_0)
{
    uint lastDrawn_0;
    uint lobeIt_0;
    uint lobeCount_0;
    uint requestIt_0;
    bool reached_0;
    bool mirror_0;
    bool _S1824;
    bool _S1825;
    bool _S1826;
    bool _S1827;
    bool _S1828;
    bool fromGlass_1;
    bool _S1829;
    bool _S1830;
    bool mirroring_0;
    bool going_0;
    float3 light_44;
    float3 direction_41;
    float3 light_45;
    float share_19;
    GlassPath_0 _S1831 = path_2;
    TracedCone_0 _S1832 = cone_5;
    uint _S1833 = gPushConstants_0.frameIndex_0;
    float3 _S1834 = (float3)0.0f;
    t_9 = 60000.0f;
    valid_3 = false;
    moving_11 = false;
    bool _S1835 = !reflection_1;
    BvhHit_0 _S1836 = BvhNothing_0(1.00000001504746622e+30f);
    gTracedHitEmission_0 = _S1834;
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
    uint _S1837 = MetalBounceCount_0(reflection_1);
    TracedCone_0 mirrorCone_0 = _S1832;
    TracedIndirectRequest_0 _S1838 = TracedIndirectNone_0();
    TracedIndirectRequest_0  requests_0[int(2)];
    requests_0[int(0)] = _S1838;
    requests_0[int(1)] = _S1838;
    bool going_1 = true;
    bool mirroring_1 = false;
    float3 mirrorOrigin_0 = _S1834;
    float3 mirrorDirection_0 = _S1834;
    BvhHit_0 hit_18 = _S1836;
    bool fromGlass_2 = _S1835;
    float3 mirrorWeight_0 = _S1834;
    uint queryIt_0 = 0U;
    uint bounceIt_0 = queryCount_0;
    uint bouncesLeft_0 = _S1837;
    uint lobeCount_1 = 1U;
    float _S1839 = traveled_0;
    float3 light_46 = _S1834;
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
        float _S1840 = _S1839;
        [loop]
        for(;;)
        {
            bool _S1841;
            if(queryIt_1 < lobeIt_0)
            {
                if(going_1)
                {
                    _S1841 = true;
                }
                else
                {
                    _S1841 = mirroring_2;
                }
            }
            else
            {
                _S1841 = false;
            }
            if(_S1841)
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
            bool _S1842 = GlassReflectionsOn_0();
            if(_S1842)
            {
                reached_0 = mirroring_2;
            }
            else
            {
                reached_0 = false;
            }
            if(reached_0)
            {
                light_44 = mirrorOrigin_1;
            }
            else
            {
                light_44 = _S1831.origin_14;
            }
            if(reached_0)
            {
                direction_41 = mirrorDirection_1;
            }
            else
            {
                direction_41 = _S1831.direction_28;
            }
            if(!reached_0)
            {
                lobeCount_0 = 4U;
            }
            else
            {
                lobeCount_0 = 0U;
            }
            uint instance_9;
            BvhHit_0 _S1843 = BvhTraceInstances_0(light_44, direction_41, 1.00000001504746622e+30f, false, 3U | lobeCount_0, instance_9);
            if(instance_9 == 2U)
            {
                mirror_0 = true;
            }
            else
            {
                mirror_0 = instance_9 == 3U;
            }
            if(reached_0)
            {
                _S1824 = true;
            }
            else
            {
                _S1824 = !mirror_0;
            }
            if(reached_0)
            {
                uint _S1844 = queryIt_1 + 1U;
                bool _S1845 = reached_0;
                reached_0 = _S1824;
                mirror_0 = _S1845;
                hit_18 = _S1843;
                mirroring_0 = false;
                queryIt_0 = _S1844;
                break;
            }
            bool _S1846 = queryIt_1 == 0U;
            if(_S1846)
            {
                _S1825 = BvhHitSomething_0(_S1843);
            }
            else
            {
                _S1825 = false;
            }
            if(_S1825)
            {
                t_9 = _S1843.t_0;
            }
            TracedLobe_0 bounce_4;
            if(!mirror_0)
            {
                _S1826 = bouncesLeft_1 > 0U;
            }
            else
            {
                _S1826 = false;
            }
            if(_S1826)
            {
                _S1827 = (queryIt_1 + 1U) < lobeIt_0;
            }
            else
            {
                _S1827 = false;
            }
            if(_S1827)
            {
                bool _S1847 = TracedMirror_0(_S1831, _S1843, lobeCount_2 - 1U, _S1832.width_3 + _S1832.spread_13 * (_S1840 + _S1843.t_0), bounce_4);
                _S1828 = _S1847;
            }
            else
            {
                _S1828 = false;
            }
            float3 mirrorDirection_2;
            float3 mirrorWeight_2;
            if(_S1828)
            {
                uint _S1848 = bouncesLeft_1 - 1U;
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S1843.moves_0;
                }
                moving_11 = fromGlass_1;
                float _S1849 = _S1832.width_3 + _S1832.spread_13 * (_S1840 + _S1843.t_0);
                _S1832.width_3 = _S1849;
                bounce_4.push_0 = max(1.5f * _S1849, 9.9999997473787516e-05f * _S1843.t_0);
                _S1832.spread_13 = _S1832.spread_13 + bounce_4.alpha_1;
                lobes_0[lobeCount_2] = bounce_4;
                uint _S1850 = lobeCount_2 + 1U;
                going_0 = true;
                mirroring_0 = false;
                light_45 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                reached_1 = false;
                fromGlass_3 = false;
                mirrorWeight_2 = mirrorWeight_1;
                lastDrawn_0 = lobeCount_2;
                bouncesLeft_1 = _S1848;
                lobeCount_2 = _S1850;
                _S1840 = 0.0f;
                uint _S1851 = queryIt_1 + 1U;
                going_1 = going_0;
                mirroring_2 = mirroring_0;
                mirrorOrigin_1 = light_45;
                mirrorDirection_1 = mirrorDirection_2;
                mirror_1 = reached_0;
                hit_19 = _S1843;
                mirrorWeight_1 = mirrorWeight_2;
                queryIt_1 = _S1851;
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
                    fromGlass_1 = _S1843.moves_0;
                }
                moving_11 = fromGlass_1;
                GlassSurface_0 surface_19 = GlassSurfaceAt_0(_S1831.origin_14, _S1831.direction_28, _S1843, _S1833);
                if(reflection_1)
                {
                    _S1829 = _S1846;
                }
                else
                {
                    _S1829 = false;
                }
                if(_S1829)
                {
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {
                        _S1830 = !_S1843.frontFace_0;
                    }
                    else
                    {
                        _S1830 = false;
                    }
                    _S1831.inside_2 = _S1830;
                    if(_S1830)
                    {
                        light_45 = surface_19.material_0.attenuationColor_0.xyz;
                    }
                    else
                    {
                        light_45 = (float3)1.0f;
                    }
                    _S1831.attenuationColor_2 = light_45;
                    if(_S1831.inside_2)
                    {
                        share_19 = surface_19.material_0.transmission_0.z;
                    }
                    else
                    {
                        share_19 = 0.0f;
                    }
                    _S1831.attenuationDistance_1 = share_19;
                    if(!_S1831.inside_2)
                    {
                        mirroring_0 = !_S1842;
                    }
                    else
                    {
                        mirroring_0 = false;
                    }
                    if(mirroring_0)
                    {
                        float glassRoughness_0;
                        if(((surface_19.material_0.flags_0) & 32U) != 0U)
                        {
                            TextureView_0 textureView_4 = gSetMaterial_gTextureViews_0.Load(surface_19.material_0.metallicRoughnessView_0);
                            float4 _S1852 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_19.texCoord01_9), 0.0f);
                            glassRoughness_0 = surface_19.material_0.roughness_0 * _S1852.x;
                        }
                        else
                        {
                            glassRoughness_0 = surface_19.material_0.roughness_0;
                        }
                        float _S1853 = max(dot(surface_19.normal_40, - _S1831.direction_28), 9.9999997473787516e-05f);
                        requests_0[int(0)].wanted_0 = true;
                        requests_0[int(0)].position_44 = surface_19.position_46;
                        requests_0[int(0)].normal_35 = surface_19.normal_40;
                        requests_0[int(0)].direction_26 = _S1831.direction_28;
                        requests_0[int(0)].roughness_20 = glassRoughness_0;
                        requests_0[int(0)].nearNormal_0 = surface_19.normal_40;
                        requests_0[int(0)].nearBias_0 = 0.0f;
                        requests_0[int(0)].width_4 = -1.0f;
                        requests_0[int(0)].diffuse_1 = _S1834;
                        requests_0[int(0)].specular_2 = EnvironmentBrdf_0((float3)surface_19.f0_5, 1.0f, glassRoughness_0, _S1853);
                    }
                }
                float _S1854 = _S1840 + _S1843.t_0;
                if(_S1842)
                {
                    _S1830 = !_S1831.inside_2;
                }
                else
                {
                    _S1830 = false;
                }
                if(_S1830)
                {
                    float fresnel_1 = FresnelSchlick_0((float3)surface_19.f0_5, 1.0f, saturate(dot(- _S1831.direction_28, surface_19.normal_40))).x;
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {
                        share_19 = fresnel_1;
                    }
                    else
                    {
                        share_19 = 2.0f * fresnel_1 / (1.0f + fresnel_1);
                    }
                    uint _S1855 = lobeIt_0 + 1U;
                    float3 _S1856 = surface_19.position_46 + surface_19.normal_40 * surface_19.eps_0;
                    float3 _S1857 = reflect(_S1831.direction_28, surface_19.normal_40);
                    float3 _S1858 = _S1831.throughput_0 * share_19;
                    mirrorCone_0 = _S1832;
                    mirrorCone_0.width_3 = mirrorCone_0.width_3 + _S1832.spread_13 * _S1854;
                    mirroring_0 = true;
                    light_45 = _S1856;
                    mirrorDirection_2 = _S1857;
                    mirrorWeight_2 = _S1858;
                    requestIt_0 = _S1855;
                }
                else
                {
                    mirroring_0 = false;
                    light_45 = mirrorOrigin_1;
                    mirrorDirection_2 = mirrorDirection_1;
                    mirrorWeight_2 = mirrorWeight_1;
                    requestIt_0 = lobeIt_0;
                }
                bool _S1859 = GlassPathStep_0(_S1831, surface_19, _S1833, true);
                if(!_S1859)
                {
                    valid_3 = true;
                    going_0 = false;
                }
                else
                {
                    going_0 = mirror_0;
                }
                fromGlass_1 = true;
                share_19 = _S1854;
            }
            else
            {
                going_0 = mirror_0;
                mirroring_0 = false;
                light_45 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                fromGlass_1 = fromGlass_3;
                mirrorWeight_2 = mirrorWeight_1;
                requestIt_0 = lobeIt_0;
                share_19 = _S1840;
            }
            reached_1 = _S1824;
            fromGlass_3 = fromGlass_1;
            lobeIt_0 = requestIt_0;
            _S1840 = share_19;
            uint _S1851 = queryIt_1 + 1U;
            going_1 = going_0;
            mirroring_2 = mirroring_0;
            mirrorOrigin_1 = light_45;
            mirrorDirection_1 = mirrorDirection_2;
            mirror_1 = reached_0;
            hit_19 = _S1843;
            mirrorWeight_1 = mirrorWeight_2;
            queryIt_1 = _S1851;
        }
        requests_0[int(1)] = _S1838;
        if(reached_0)
        {
            if(mirror_0)
            {
                light_44 = mirrorOrigin_1;
            }
            else
            {
                light_44 = _S1831.origin_14;
            }
            if(mirror_0)
            {
                direction_41 = mirrorDirection_1;
            }
            else
            {
                direction_41 = _S1831.direction_28;
            }
            float3 seen_15;
            bool _S1860 = !mirror_0;
            if(_S1860)
            {
                _S1824 = _S1835;
            }
            else
            {
                _S1824 = false;
            }
            if(_S1824)
            {
                _S1825 = lobeCount_2 == 1U;
            }
            else
            {
                _S1825 = false;
            }
            if(_S1825)
            {
                _S1826 = BvhHitSomething_0(hit_18);
            }
            else
            {
                _S1826 = false;
            }
            if(_S1826)
            {
                _S1827 = !hit_18.capped_0;
            }
            else
            {
                _S1827 = false;
            }
            if(_S1827)
            {
                bool _S1861 = TracedScreenSeen_0(light_44 + direction_41 * hit_18.t_0, hit_18.normal_2, direction_41, (hit_18.flags_3) >> 8U, seen_15);
                _S1828 = _S1861;
            }
            else
            {
                _S1828 = false;
            }
            if(_S1828)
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
                light_45 = light_46 + _S1831.throughput_0 * seen_15;
                lobeCount_0 = lobeCount_2;
            }
            else
            {
                if(_S1860)
                {
                    _S1832.width_3 = _S1832.width_3 + _S1832.spread_13 * _S1840;
                }
                float shadedT_0;
                bool shadedValid_0;
                bool shadedMoving_0;
                TracedCone_0 _S1862;
                if(mirror_0)
                {
                    _S1862 = mirrorCone_0;
                }
                else
                {
                    _S1862 = _S1832;
                }
                if(mirror_0)
                {
                    share_19 = 0.0f;
                }
                else
                {
                    share_19 = roughness_29;
                }
                if(mirror_0)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = fromGlass_3;
                }
                float3 radiance_16 = TracedShade_0(hit_18, light_44, direction_41, _S1862, share_19, fromGlass_1, shadedT_0, shadedValid_0, shadedMoving_0, requests_0[int(1)]);
                if(moving_11)
                {
                    _S1829 = true;
                }
                else
                {
                    _S1829 = shadedMoving_0;
                }
                moving_11 = _S1829;
                if(mirror_0)
                {
                    if(shadedValid_0)
                    {
                        light_45 = mirrorWeight_1 * radiance_16;
                    }
                    else
                    {
                        light_45 = _S1834;
                    }
                    float3 light_47 = light_46 + light_45;
                    if(requests_0[int(1)].wanted_0)
                    {
                        _S1830 = shadedValid_0;
                    }
                    else
                    {
                        _S1830 = false;
                    }
                    requests_0[int(1)].wanted_0 = _S1830;
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * mirrorWeight_1;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * mirrorWeight_1;
                    gTracedHitEmission_0 = _S1834;
                    gTracedHitEmitter_0 = false;
                    light_45 = light_47;
                    lobeCount_0 = lobeCount_2;
                }
                else
                {
                    valid_3 = shadedValid_0;
                    float3 light_48 = light_46 + _S1831.throughput_0 * radiance_16;
                    gTracedHitEmission_0 = gTracedHitEmission_0 * _S1831.throughput_0;
                    if(PathSamples_0())
                    {
                        _S1830 = requests_0[int(1)].wanted_0;
                    }
                    else
                    {
                        _S1830 = false;
                    }
                    if(_S1830)
                    {
                        going_0 = (Luminance_0(requests_0[int(1)].specular_2)) >= 0.10000000149011612f;
                    }
                    else
                    {
                        going_0 = false;
                    }
                    if(going_0)
                    {
                        TracedLobe_0 last_9;
                        last_9.position_43 = requests_0[int(1)].position_44;
                        last_9.geometryNormal_10 = requests_0[int(1)].nearNormal_0;
                        last_9.normal_34 = requests_0[int(1)].normal_35;
                        last_9.view_37 = - requests_0[int(1)].direction_26;
                        last_9.alpha_1 = max(requests_0[int(1)].roughness_20 * requests_0[int(1)].roughness_20, 0.0010000000474974513f);
                        last_9.push_0 = requests_0[int(1)].nearBias_0;
                        last_9.through_7 = requests_0[int(1)].specular_2 * _S1831.throughput_0;
                        last_9.direction_25 = requests_0[int(1)].direction_26;
                        last_9.drawn_3 = false;
                        lobes_0[lobeCount_2] = last_9;
                        lobeCount_0 = lobeCount_2 + 1U;
                    }
                    else
                    {
                        lobeCount_0 = lobeCount_2;
                    }
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * _S1831.throughput_0;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * _S1831.throughput_0;
                    light_45 = light_48;
                }
            }
        }
        else
        {
            light_45 = light_46;
            lobeCount_0 = lobeCount_2;
        }
        requestIt_0 = 0U;
        light_44 = light_45;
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
            float3 indirect_4;
            float3 specularRadiance_1;
            TracedIndirect_0(request_1.position_44, request_1.normal_35, request_1.direction_26, request_1.roughness_20, request_1.nearNormal_0, request_1.nearBias_0, request_1.width_4, indirect_4, specularRadiance_1);
            light_44 = light_44 + (request_1.diffuse_1 * indirect_4 + request_1.specular_2 * specularRadiance_1);
            requestIt_0 = requestIt_0 + 1U;
        }
        requests_0[int(0)] = _S1838;
        if(!GlassReflectionsOn_0())
        {
            _S1824 = true;
        }
        else
        {
            _S1824 = !reached_0;
        }
        if(_S1824)
        {
            _S1825 = true;
        }
        else
        {
            _S1825 = !mirror_0;
        }
        if(_S1825)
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
        _S1839 = _S1840;
        light_46 = light_44;
    }
    bounceIt_0 = 1U;
    light_45 = light_44;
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
        TracedLobe_0 at_41 = lobes_0[bounceIt_0];
        if(lobes_0[bounceIt_0].drawn_3)
        {
            going_1 = any((at_41.through_7) > 0.0f);
        }
        else
        {
            going_1 = false;
        }
        if(going_1)
        {
            float3 _S1863 = TracedLobeLights_0(at_41);
            light_45 = light_45 + _S1863;
        }
        bounceIt_0 = bounceIt_0 + 1U;
    }
    highlights_0 = _S1834;
    own_0 = _S1834;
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
                float lobeDensity_0 = TracedGlossyDensity_0(lobes_0[lastDrawn_0].normal_34, lobes_0[lastDrawn_0].view_37, lobes_0[lastDrawn_0].alpha_1, lobes_0[lastDrawn_0].direction_25);
                float _S1864 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_43, lobes_0[lastDrawn_0].normal_34, gTracedHitPoint_0);
                if(_S1864 > 0.0f)
                {
                    _S1839 = lobeDensity_0 / _S1864;
                }
                else
                {
                    _S1839 = 1.0f;
                }
                share_19 = _S1839;
            }
            else
            {
                share_19 = 1.0f;
            }
            float3 light_49 = light_45 - gTracedHitEmission_0;
            highlights_0 = highlights_0 + gTracedHitEmission_0 * share_19;
            light_45 = light_49;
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
            TracedLobe_0 at_42 = lobes_0[lobeIt_0];
            if(!any((lobes_0[lobeIt_0].through_7) > 0.0f))
            {
                lobeIt_0 = lobeIt_0 + 1U;
                continue;
            }
            float _S1865 = at_42.push_0;
            float3 _S1866 = TracedGlossyEmitters_0(at_42.position_43, at_42.geometryNormal_10, at_42.normal_34, at_42.view_37, at_42.alpha_1, at_42.push_0, _S1865 * _S1865, take_2 * at_42.through_7, least_4, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_42.drawn_3);
            float3 sampled_1 = at_42.through_7 * _S1866;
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
    return light_45;
}

void AerialPerspectiveBetween_0(float near_1, float far_8, out float3 light_50, out float3 transmittance_2)
{
    float3 _S1867 = (float3)0.0f;
    light_50 = _S1867;
    transmittance_2 = (float3)1.0f;
    uint frameIndex_21 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) == 0U)
    {
        return;
    }
    float2 local_8 = (float2(gFragmentPixel_0) + 0.5f - gSetView_gViewData_0[frameIndex_21][gShadingViewId_0].viewport_0.xy) / gSetView_gViewData_0[frameIndex_21][gShadingViewId_0].viewport_0.zw;
    float3 nearLight_0;
    float3 nearTransmittance_1;
    AerialPerspectiveAt_0(frameIndex_21, int(0), local_8, gShadingViewId_0, near_1, nearLight_0, nearTransmittance_1);
    float3 farLight_0;
    float3 farTransmittance_0;
    AerialPerspectiveAt_0(frameIndex_21, int(0), local_8, gShadingViewId_0, far_8, farLight_0, farTransmittance_0);
    float3 _S1868 = (float3)9.99999997475242708e-07f;
    transmittance_2 = farTransmittance_0 / max(nearTransmittance_1, _S1868);
    light_50 = max(farLight_0 - nearLight_0, _S1867) / max(nearTransmittance_1, _S1868);
    return;
}

void TracedFragmentRays_0(float3 position_92, float3 geometryNormal_19, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_51[int(5)])
{
    TracedCone_0 _S1869 = TracedPixelCone_0(position_92);
    float3 eye_1 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S1870 = distance(eye_1, position_92);
    float _S1871 = 9.9999997473787516e-05f * _S1870;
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
        uint _S1872 = rayIt_1;
        light_51[_S1872] = (float4)0.0f;
        if(traced_2[rayIt_1])
        {
            bool refraction_0 = rayIt_1 >= 2U;
            GlassPath_0 path_3;
            float3 _S1873;
            if(refraction_0)
            {
                _S1873 = directions_0[rayIt_1];
            }
            else
            {
                _S1873 = TracedAboveGeometry_0(directions_0[rayIt_1], geometryNormal_19);
            }
            path_3.direction_28 = _S1873;
            float _S1874;
            if(refraction_0)
            {
                _S1874 = 1.0f;
            }
            else
            {
                _S1874 = 1.5f;
            }
            float _S1875 = max(_S1874 * _S1869.width_3, _S1871);
            bool _S1876;
            if(refraction_0)
            {
                _S1876 = volume_1;
            }
            else
            {
                _S1876 = false;
            }
            float push_3;
            if(_S1876)
            {
                push_3 = GlassRounding_0(position_92, eye_1);
            }
            else
            {
                push_3 = _S1875;
            }
            float3 _S1877;
            if(refraction_0)
            {
                _S1877 = path_3.direction_28;
            }
            else
            {
                _S1877 = geometryNormal_19;
            }
            path_3.origin_14 = position_92 + _S1877 * push_3;
            float3 _S1878 = (float3)1.0f;
            path_3.throughput_0 = _S1878;
            bool _S1879;
            if(refraction_0)
            {
                _S1879 = volume_1;
            }
            else
            {
                _S1879 = false;
            }
            path_3.inside_2 = _S1879;
            float3 _S1880;
            if(_S1879)
            {
                _S1880 = attenuationColor_3;
            }
            else
            {
                _S1880 = _S1878;
            }
            path_3.attenuationColor_2 = _S1880;
            float _S1881;
            if(path_3.inside_2)
            {
                _S1881 = attenuationDistance_2;
            }
            else
            {
                _S1881 = 0.0f;
            }
            path_3.attenuationDistance_1 = _S1881;
            float t_10;
            bool valid_4;
            bool moving_12;
            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S1882 = path_3;
            float _S1883;
            if(refraction_0)
            {
                _S1883 = push_3;
            }
            else
            {
                _S1883 = 0.0f;
            }
            uint _S1884;
            if(refraction_0)
            {
                _S1884 = GlassSurfaceCount_0();
            }
            else
            {
                _S1884 = 3U;
            }
            bool _S1885 = !refraction_0;
            float3 radiance_17 = TracedPath_0(_S1882, _S1869, _S1883, 0.0f, _S1884 + MetalBounceCount_0(_S1885), _S1885, TracedLobeNone_0(), _S1878, 0.0f, t_10, valid_4, moving_12, highlights_1, own_1);
            float3 radiance_18 = radiance_17 + highlights_1;
            bool _S1886;
            if(valid_4)
            {
                _S1886 = t_10 < 60000.0f;
            }
            else
            {
                _S1886 = false;
            }
            float3 radiance_19;
            if(_S1886)
            {
                float3 airLight_4;
                float3 airTransmittance_2;
                AerialPerspectiveBetween_0(_S1870, _S1870 + t_10, airLight_4, airTransmittance_2);
                radiance_19 = radiance_18 * airTransmittance_2 + airLight_4;
            }
            else
            {
                radiance_19 = radiance_18;
            }
            float _S1887;
            if(valid_4)
            {
                _S1887 = 1.0f;
            }
            else
            {
                _S1887 = 0.0f;
            }
            light_51[_S1872] = float4(radiance_19, _S1887);
        }
        rayIt_1 = rayIt_1 + 1U;
    }
    return;
}

static float4 gFragmentGlass_0 = float4(0.0f, 0.0f, 0.0f, 0.0f);

void GlassLight_0(float roughness_30, bool dispersion_0, inout float4  traced_3[int(5)])
{
    float share_20 = smoothstep(0.019999999552965164f, 0.059999998658895493f, roughness_30);
    float4 red_0 = traced_3[2U];
    uint _S1888;
    if(dispersion_0)
    {
        _S1888 = 1U;
    }
    else
    {
        _S1888 = 0U;
    }
    float4 green_0 = traced_3[2U + _S1888];
    if(dispersion_0)
    {
        _S1888 = 2U;
    }
    else
    {
        _S1888 = 0U;
    }
    float4 blue_0 = traced_3[2U + _S1888];
    bool _S1889;
    if(share_20 <= 0.0f)
    {
        _S1889 = true;
    }
    else
    {
        _S1889 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;
    }
    if(_S1889)
    {
        return;
    }
    float3 light_52 = float3(red_0.x, green_0.y, blue_0.z);
    StructuredBuffer<ViewData_0 > _S1890 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1891 = gShadingViewId_0;
    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {
        _S1889 = (_S1890[_S1891].previousEyePosition_0.w) > 1.5f;
    }
    else
    {
        _S1889 = false;
    }
    float3 light_53;
    float count_11;
    if(_S1889)
    {
        float4 kept_22 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1892 = kept_22.w;
        if(_S1892 >= 1.0f)
        {
            float count_12 = min(_S1892, 127.0f) + 1.0f;
            light_53 = lerp(kept_22.xyz, light_52, (float3)(1.0f / count_12));
            count_11 = count_12;
        }
        else
        {
            light_53 = light_52;
            count_11 = 1.0f;
        }
    }
    else
    {
        light_53 = light_52;
        count_11 = 1.0f;
    }
    gFragmentGlass_0 = float4(light_53, count_11);
    if(count_11 > 1.0f)
    {
        float3 _S1893 = light_53 * count_11 * 9.0f;
        float _S1894 = count_11 * 9.0f;
        int y_5 = int(-2);
        float3 sum_7 = _S1893;
        float weights_13 = _S1894;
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
            float3 sum_8 = sum_7;
            float weights_14 = weights_13;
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
                    _S1889 = y_5 == int(0);
                }
                else
                {
                    _S1889 = false;
                }
                if(_S1889)
                {
                    x_8 = x_8 + int(1);
                    continue;
                }
                float4 beside_3 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0) + int2(x_8, y_5), int(0)));
                float weight_16 = beside_3.w * float((int(3) - abs(x_8)) * (int(3) - abs(y_5)));
                float weights_15 = weights_14 + weight_16;
                sum_8 = sum_8 + weight_16 * beside_3.xyz;
                weights_14 = weights_15;
                x_8 = x_8 + int(1);
            }
            y_5 = y_5 + int(1);
            sum_7 = sum_8;
            weights_13 = weights_14;
        }
        light_53 = sum_7 / weights_13;
    }
    float3 shown_4 = lerp(light_52, light_53, (float3)share_20);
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

float3 TransmittedLight_0(float3 normal_80, float3 view_52, float3 position_93, float roughness_31, float ior_7, float thickness_6, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{
    float3 ray_7 = TransmittedRay_0(normal_80, view_52, ior_7);
    StructuredBuffer<ViewData_0 > _S1895 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    float2 local_9;
    float _S1896 = TransmittedInView_0(position_93 + ray_7 * thickness_6, gPushConstants_0.frameIndex_0, viewId_7, local_9);
    uint width_9;
    uint height_5;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_9, height_5, levels_1);
    float4 behind_4 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1895[viewId_7].viewport_0.xy + saturate(local_9) * _S1895[viewId_7].viewport_0.zw) / float2(float(width_9), float(height_5)), log2(float(width_9)) * roughness_31 * saturate(ior_7 * 2.0f - 2.0f));
    uint _S1897 = gPushConstants_0.frameIndex_0;
    float3 seen_16 = TransmissionDecompress_0(behind_4.xyz, _S1895[viewId_7].exposure_1);
    bool _S1898;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        _S1898 = (behind_4.w) > 0.0f;
    }
    else
    {
        _S1898 = false;
    }
    float3 seen_17;
    if(_S1898)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;
        AerialPerspectiveAt_0(_S1897, int(0), saturate(local_9), viewId_7, distance(_S1895[viewId_7].eyePosition_0.xyz, position_93), toHereLight_0, toHereTransmittance_0);
        seen_17 = max(seen_16 - behind_4.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    else
    {
        seen_17 = seen_16;
    }
    float3 _S1899 = EnvironmentRadiance_1(int(0), ray_7, roughness_31);
    float3 fogLight_5;
    float3 fogTransmittance_4;
    FogToSkyFrom_0(_S1897, int(0), ray_7, position_93, roughness_31, fogLight_5, fogTransmittance_4);
    float3 _S1900 = _S1899 * fogTransmittance_4 + fogLight_5;
    float3 water_4;
    bool _S1901 = EnvironmentUnderWater_0(int(0), position_93, ray_7, water_4);
    float3 environment_0;
    if(_S1901)
    {
        environment_0 = water_4;
    }
    else
    {
        environment_0 = _S1900;
    }
    float3 seen_18 = seen_17 + (1.0f - behind_4.w) * environment_0;
    float3 absorbed_0;
    if(attenuationDistance_3 > 0.0f)
    {
        absorbed_0 = pow(max(attenuationColor_4, (float3)9.99999997475242708e-07f), (float3)(thickness_6 / attenuationDistance_3));
    }
    else
    {
        absorbed_0 = (float3)1.0f;
    }
    float3 _S1902 = (float3)_S1896;
    float3 _S1903 = lerp(environment_0, seen_18, _S1902) * absorbed_0;
    float3 light_54;
    if((traced_4.w) > 0.0f)
    {
        float3 _S1904 = traced_4.xyz;
        light_54 = lerp(lerp(_S1904, seen_18 * absorbed_0, _S1902), _S1904, (float3)TransmittedTracedShare_0(roughness_31, ior_7));
    }
    else
    {
        light_54 = _S1903;
    }
    return light_54;
}

uint DebugViewGi_0(uint debugView_3)
{
    bool _S1905;
    if(debugView_3 >= 16U)
    {
        _S1905 = debugView_3 < 31U;
    }
    else
    {
        _S1905 = false;
    }
    uint _S1906;
    if(_S1905)
    {
        _S1906 = debugView_3 - 16U + 1U;
    }
    else
    {
        _S1906 = 0U;
    }
    return _S1906;
}

uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
}

GiVoxel_0 GiVoxelAt_0(GiData_0 gi_29, uint3 voxel_23)
{
    return gSetModelInstances_gGiVoxels_0[gi_29.voxelFirst_0 + GiVoxelIndex_0(voxel_23, GiLevelSize_0(gi_29, 0U))];
}

float3 GiReferenceOrigin_0(GiData_0 gi_30, float3 position_94, float3 normal_81, float3 view_53)
{
    float _S1907 = gi_30.volumeOrigin_0.w;
    float3 _S1908 = position_94 + normal_81 * (2.0f * _S1907);
    uint stepIt_2 = 0U;
    float3 origin_23 = _S1908;
    for(;;)
    {
        if(stepIt_2 < 3U)
        {
        }
        else
        {
            break;
        }
        int3 _S1909 = int3(floor(GiVoxelCoordinate_0(gi_30, origin_23, 0U)));
        if(!GiInside_0(_S1909, GiLevelSize_0(gi_30, 0U)))
        {
            break;
        }
        GiVoxel_0 voxel_24 = GiVoxelAt_0(gi_30, uint3(_S1909));
        if(((voxel_24.albedo_0) >> int(24)) == 0U)
        {
            break;
        }
        float3 out_0 = GiVoxelNormal_0(voxel_24.normal_0);
        float3 center_1 = gi_30.volumeOrigin_0.xyz + (float3(_S1909) + 0.5f) * _S1907;
        float3 _S1910;
        if(any(view_53 != 0.0f))
        {
            _S1910 = view_53;
        }
        else
        {
            _S1910 = position_94 - center_1;
        }
        float3 out_1;
        if((dot(out_0, _S1910)) < 0.0f)
        {
            out_1 = - out_0;
        }
        else
        {
            out_1 = out_0;
        }
        float3 origin_24 = origin_23 + out_1 * (1.5f * _S1907);
        stepIt_2 = stepIt_2 + 1U;
        origin_23 = origin_24;
    }
    return origin_23;
}

float4 GiMarch_0(GiData_0 gi_31, float3 origin_25, float3 direction_42, float end_3, bool skipEmptyBlocks_0, float emissionReach_2)
{
    bool left_7;
    float _S1911;
    if(EmittersLight_0())
    {
        _S1911 = 1.00000001504746622e+30f;
    }
    else
    {
        _S1911 = emissionReach_2;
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
        GiClipView_0 clip_39 = GiClipViewAt_0(clipIt_14);
        uint3 size_18 = clip_39.volumeSize_1.xyz;
        uint3 _S1912 = GiLevelVoxels_0(size_18, 2U);
        float3 _S1913 = origin_25 + direction_42 * travelled_2;
        float _S1914 = clip_39.volumeOrigin_1.w;
        float3 start_3 = (_S1913 - clip_39.volumeOrigin_1.xyz) / _S1914 + direction_42 * 0.0010000000474974513f;
        int3 _S1915 = int3(floor(start_3));
        int3 voxel_25 = _S1915;
        vector<bool,3> _S1916 = direction_42 >= 0.0f;
        int3 _S1917 = (int3)int(-1);
        int3 _S1918 = select(_S1916, (int3)int(1), _S1917);
        float3 inverse_3 = 1.0f / max(abs(direction_42), (float3)9.99999993922529029e-09f);
        float3 next_5 = select(_S1916, float3(_S1915 + int(1)) - start_3, start_3 - float3(_S1915)) * inverse_3;
        float _S1919 = (end_3 - travelled_2) / _S1914;
        float _S1920 = GiFadeBoxExit_0(clip_39.fadeCenter_1, clip_39.fadeExtent_1, _S1913, direction_42) / _S1914;
        float3 _S1921 = (float3)0.0f;
        float t_11 = 0.0f;
        int3 block_1 = _S1917;
        float passedT_1 = -1.0e+09f;
        float3 passedRadiance_0 = _S1921;
        uint steps_0 = 0U;
        for(;;)
        {
            if(t_11 < _S1919)
            {
            }
            else
            {
                left_7 = false;
                break;
            }
            if(skipEmptyBlocks_0)
            {
                uint steps_1 = steps_0 + 1U;
                left_7 = steps_1 > 4096U;
                steps_0 = steps_1;
            }
            else
            {
                left_7 = false;
            }
            if(left_7)
            {
                uint _S1922;
                InterlockedAdd(gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][1U], 1U, _S1922);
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
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][5U + axisIt_1] = asuint(direction_42[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][12U + axisIt_1] = asuint(float(voxel_25[axisIt_1]));
                    axisIt_1 = axisIt_1 + 1U;
                }
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][8U] = asuint(float(clipIt_14));
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][9U] = asuint(t_11);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][10U] = asuint(_S1919);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][11U] = asuint(_S1920);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][15U] = asuint(travelled_2);
                return float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            bool _S1923;
            if(!GiInside_0(voxel_25, size_18))
            {
                _S1923 = true;
            }
            else
            {
                _S1923 = t_11 > _S1920;
            }
            if(_S1923)
            {
                left_7 = true;
                break;
            }
            int3 at_43 = voxel_25 >> 2U;
            bool _S1924;
            if(skipEmptyBlocks_0)
            {
                _S1924 = any(at_43 != block_1);
            }
            else
            {
                _S1924 = false;
            }
            float t_12;
            float passedT_2;
            float t_13;
            bool skipped_0;
            if(_S1924)
            {
                if((gSetModelInstances_gGiFlags_0[clip_39.flagFirst_1 + GiVoxelIndex_0(uint3(at_43), _S1912) * 3U] >> 8U) != (clip_39.frameStamp_1))
                {
                    float3 _S1925 = float3(select(_S1916, (at_43 + int(1)) << 2U, at_43 << 2U));
                    if((direction_42.x) >= 0.0f)
                    {
                        t_12 = 1.0f;
                    }
                    else
                    {
                        t_12 = -1.0f;
                    }
                    if((direction_42.y) >= 0.0f)
                    {
                        passedT_2 = 1.0f;
                    }
                    else
                    {
                        passedT_2 = -1.0f;
                    }
                    if((direction_42.z) >= 0.0f)
                    {
                        t_13 = 1.0f;
                    }
                    else
                    {
                        t_13 = -1.0f;
                    }
                    float3 exits_0 = (_S1925 - start_3) * inverse_3 * float3(t_12, passedT_2, t_13);
                    float t_14 = max(min(exits_0.x, min(exits_0.y, exits_0.z)), t_11) + 0.0010000000474974513f;
                    float3 position_95 = start_3 + direction_42 * t_14;
                    int3 _S1926 = int3(floor(position_95));
                    voxel_25 = _S1926;
                    next_5 = select(_S1916, float3(_S1926 + int(1)) - position_95, position_95 - float3(_S1926)) * inverse_3 + t_14;
                    skipped_0 = true;
                    t_12 = t_14;
                }
                else
                {
                    skipped_0 = false;
                    t_12 = t_11;
                }
                block_1 = at_43;
            }
            else
            {
                skipped_0 = false;
                t_12 = t_11;
            }
            if(!skipped_0)
            {
                uint _S1927 = clip_39.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_25), size_18);
                float4 found_10 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[_S1927]);
                float3 passedRadiance_1;
                if((found_10.w) > 0.0f)
                {
                    float3 _S1928;
                    if((GiVoxelFaces_0(gSetModelInstances_gGiVoxels_0[_S1927])) == 2U)
                    {
                        _S1928 = found_10.xyz;
                    }
                    else
                    {
                        if((t_12 - passedT_1) < 2.0f)
                        {
                            return float4(passedRadiance_0, 0.0f);
                        }
                        else
                        {
                            float3 radiance_20 = found_10.xyz;
                            float hit_20 = travelled_2 + t_12 * _S1914;
                            if(hit_20 < _S1911)
                            {
                                passedRadiance_1 = max(radiance_20 - float3(GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1927].emissionRG_0), GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1927].emissionB_0).x) * (1.0f - hit_20 * hit_20 / (_S1911 * _S1911)), _S1921);
                            }
                            else
                            {
                                passedRadiance_1 = radiance_20;
                            }
                            return float4(passedRadiance_1, 0.0f);
                        }
                    }
                    passedT_2 = t_12;
                    passedRadiance_1 = _S1928;
                }
                else
                {
                    passedT_2 = passedT_1;
                    passedRadiance_1 = passedRadiance_0;
                }
                bool _S1929;
                if((next_5.x) < (next_5.y))
                {
                    _S1929 = (next_5.x) < (next_5.z);
                }
                else
                {
                    _S1929 = false;
                }
                if(_S1929)
                {
                    float _S1930 = next_5.x;
                    next_5[int(0)] = next_5[int(0)] + inverse_3.x;
                    voxel_25[int(0)] = voxel_25[int(0)] + _S1918.x;
                    t_13 = _S1930;
                }
                else
                {
                    if((next_5.y) < (next_5.z))
                    {
                        float _S1931 = next_5.y;
                        next_5[int(1)] = next_5[int(1)] + inverse_3.y;
                        voxel_25[int(1)] = voxel_25[int(1)] + _S1918.y;
                        t_13 = _S1931;
                    }
                    else
                    {
                        float _S1932 = next_5.z;
                        next_5[int(2)] = next_5[int(2)] + inverse_3.z;
                        voxel_25[int(2)] = voxel_25[int(2)] + _S1918.z;
                        t_13 = _S1932;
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
        if(!left_7)
        {
            break;
        }
        float travelled_3 = travelled_2 + t_11 * _S1914;
        clipIt_14 = clipIt_14 + 1U;
        travelled_2 = travelled_3;
    }
    return float4(0.0f, 0.0f, 0.0f, 1.0f);
}

float3 GiPixelReference_0(float3 position_96, float3 normal_82, float3 view_54)
{
    uint clipCount_4 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiData_0 last_10 = GiClip_0(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0 - 1U);
    float _S1933 = length(float3(last_10.volumeSize_0.xyz)) * last_10.volumeOrigin_0.w;
    float3 sum_9;
    if((abs(normal_82.y)) < 0.89999997615814209f)
    {
        sum_9 = cross(normal_82, float3(0.0f, 1.0f, 0.0f));
    }
    else
    {
        sum_9 = cross(normal_82, float3(1.0f, 0.0f, 0.0f));
    }
    float3 tangent_6 = normalize(sum_9);
    float3 _S1934 = cross(normal_82, tangent_6);
    uint kRays_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].referenceRayCount_0;
    uint hash_10 = ((asuint(position_96.x * 7919.0f) * 73856093U) ^ (asuint(position_96.y * 7919.0f) * 19349663U)) ^ (asuint(position_96.z * 7919.0f) * 83492791U);
    uint hash_11 = (hash_10 ^ (hash_10 >> int(16))) * 73244475U;
    float _S1935 = float(hash_11 & 65535U) / 6.5536e+04f * 6.2831854820251465f;
    float _S1936 = float(hash_11 >> int(16)) / 6.5536e+04f;
    float3 _S1937 = (float3)0.0f;
    uint rayFirst_1 = 0U;
    uint clipIt_15 = 0U;
    float remaining_9 = 1.0f;
    sum_9 = _S1937;
    for(;;)
    {
        bool _S1938;
        if(clipIt_15 < clipCount_4)
        {
            _S1938 = rayFirst_1 < kRays_0;
        }
        else
        {
            _S1938 = false;
        }
        if(_S1938)
        {
        }
        else
        {
            break;
        }
        uint _S1939 = clipIt_15 + 1U;
        bool _S1940 = _S1939 == clipCount_4;
        float weight_17;
        if(_S1940)
        {
            weight_17 = 1.0f;
        }
        else
        {
            weight_17 = GiClipWeight_0(GiClipViewAt_0(clipIt_15), position_96);
        }
        if(weight_17 <= 0.0f)
        {
            clipIt_15 = _S1939;
            continue;
        }
        uint rayEnd_0;
        if(_S1940)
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
            clipIt_15 = _S1939;
            continue;
        }
        GiData_0 gi_32 = GiClip_0(clipIt_15);
        float3 _S1941 = GiReferenceOrigin_0(gi_32, position_96, normal_82, view_54);
        uint rayIt_2 = rayFirst_1;
        float3 sum_10 = sum_9;
        for(;;)
        {
            if(rayIt_2 < rayEnd_0)
            {
            }
            else
            {
                break;
            }
            float _S1942 = float(rayIt_2);
            float u_11 = frac((_S1942 + _S1936) / float(kRays_0));
            float r_14 = sqrt(u_11);
            float phi_1 = _S1942 * 2.3999631404876709f + _S1935;
            float3 direction_43 = normalize(tangent_6 * (r_14 * cos(phi_1)) + _S1934 * (r_14 * sin(phi_1)) + normal_82 * sqrt(max(1.0f - u_11, 0.0f)));
            GiRayHit_0 hit_21;
            bool _S1943 = GiTraceBvh_0(gi_32, _S1941, direction_43, _S1933, 0.0f, hit_21, false, -1.0f);
            float4 traced_5;
            if(_S1943)
            {
                traced_5 = hit_21.radiance_9;
            }
            else
            {
                float4 _S1944 = GiMarch_0(gi_32, _S1941, direction_43, _S1933, false, 0.0f);
                traced_5 = _S1944;
            }
            float3 sum_11 = sum_10 + (traced_5.xyz + traced_5.w * EnvironmentRadianceSeenAt_0(int(0), direction_43, _S1941));
            rayIt_2 = rayIt_2 + 1U;
            sum_10 = sum_11;
        }
        rayFirst_1 = rayEnd_0;
        remaining_9 = remaining_10;
        sum_9 = sum_10;
        clipIt_15 = _S1939;
    }
    return sum_9 / float(kRays_0);
}

float3 DebugClipColor_0(uint level_22)
{
    switch(level_22)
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

GiSample_0 GiSampleAt_1(float3 position_97, float3 normal_83, GiSeen_0 seen_19)
{
    return GiSampleAt_0(position_97, normal_83, normal_83 * 1.5f, seen_19);
}

float3 GiClipDebug_0(float3 position_98, float3 normal_84, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    uint clipCount_5 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    float3 _S1945 = (float3)0.0f;
    uint finest_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_16 = 0U;
    float remaining_11 = 1.0f;
    float3 color_18 = _S1945;
    for(;;)
    {
        bool _S1946;
        if(clipIt_16 < clipCount_5)
        {
            _S1946 = remaining_11 > 0.0f;
        }
        else
        {
            _S1946 = false;
        }
        if(_S1946)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_40 = GiClipViewAt_0(clipIt_16);
        float weight_18 = GiClipWeight_0(clip_40, position_98);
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
        float3 color_19 = color_18 + remaining_11 * weight_18 * DebugClipColor_0(clip_40.level_1);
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
    GiSample_0 sample_15 = GiSampleAt_1(position_98, normal_84, GiSeenNone_0());
    float3 irradiance_4;
    if(sample_15.valid_1)
    {
        irradiance_4 = GiEvaluate_0(sample_15, normal_84);
    }
    else
    {
        irradiance_4 = (float3)-1.0f;
    }
    if(finest_1 == clipCount_5)
    {
        return irradiance_4;
    }
    GiClipView_0 clip_41 = GiClipViewAt_0(finest_1);
    float3 coordinate_12 = (position_98 - clip_41.volumeOrigin_1.xyz) / clip_41.volumeOrigin_1.w;
    float3 across_12 = step(abs(normal_84), (float3)0.89999997615814209f);
    bool onVoxel_0 = any(select((abs(frac(coordinate_12 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_12, _S1945) > 0.0f);
    float3 _S1947 = max(irradiance_4, _S1945);
    if(any(select((abs(frac(coordinate_12 / clip_41.probeSpacing_0) - 0.5f) * clip_41.probeSpacing_0) < 0.079999998211860657f, across_12, _S1945) > 0.0f))
    {
        return (float3)1.0f;
    }
    if(onVoxel_0)
    {
        return lerp(_S1947, DebugClipColor_0(GiClipViewAt_0(finest_1).level_1), (float3)0.60000002384185791f);
    }
    return irradiance_4;
}

int3 GiProbeBase_0(GiData_0 gi_33, float3 position_99, out float3 fraction_0)
{
    float3 coordinate_13 = (position_99 - gi_33.probeOrigin_0.xyz) / gi_33.probeOrigin_0.w - 0.5f;
    int3 _S1948 = int3(floor(coordinate_13));
    fraction_0 = coordinate_13 - float3(_S1948);
    return _S1948;
}

uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}

float3 GiProbesDebug_0(float3 position_100, float3 normal_85)
{
    uint _S1949 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_17 = 0U;
    for(;;)
    {
        if(clipIt_17 < _S1949)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_34 = GiClip_0(clipIt_17);
        float3 coordinate_14 = GiVoxelCoordinate_0(gi_34, position_100, 0U);
        bool _S1950;
        if(any(coordinate_14 < 0.0f))
        {
            _S1950 = true;
        }
        else
        {
            _S1950 = any(coordinate_14 >= float3(GiLevelSize_0(gi_34, 0U)));
        }
        if(_S1950)
        {
            clipIt_17 = clipIt_17 + 1U;
            continue;
        }
        float3 fraction_1;
        int3 _S1951 = GiProbeBase_0(gi_34, position_100, fraction_1);
        float3 _S1952 = normal_85 * normal_85;
        float3 _S1953 = (float3)0.0f;
        uint cornerIt_10 = 0U;
        float3 result_21 = _S1953;
        for(;;)
        {
            if(cornerIt_10 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_11 = int3(int(cornerIt_10 & 1U), int((cornerIt_10 >> int(1)) & 1U), int(cornerIt_10 >> int(2)));
            float3 weights_16 = select(offset_11 != int(0), fraction_1, 1.0f - fraction_1);
            uint first_16 = (gi_34.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1951 + offset_11, (int3)int(0), int3(gi_34.probeSize_0.xyz) - int(1))), gi_34.probeSize_0)) * 6U;
            float _S1954 = _S1952.x;
            float3 _S1955;
            if((normal_85.x) >= 0.0f)
            {
                _S1955 = gSetModelInstances_gGiIrradiance_0[first_16].xyz;
            }
            else
            {
                _S1955 = gSetModelInstances_gGiIrradiance_0[first_16 + 1U].xyz;
            }
            float3 _S1956 = _S1954 * _S1955;
            float _S1957 = _S1952.y;
            float3 _S1958;
            if((normal_85.y) >= 0.0f)
            {
                _S1958 = gSetModelInstances_gGiIrradiance_0[first_16 + 2U].xyz;
            }
            else
            {
                _S1958 = gSetModelInstances_gGiIrradiance_0[first_16 + 3U].xyz;
            }
            float3 _S1959 = _S1956 + _S1957 * _S1958;
            float _S1960 = _S1952.z;
            float3 _S1961;
            if((normal_85.z) >= 0.0f)
            {
                _S1961 = gSetModelInstances_gGiIrradiance_0[first_16 + 4U].xyz;
            }
            else
            {
                _S1961 = gSetModelInstances_gGiIrradiance_0[first_16 + 5U].xyz;
            }
            float3 result_22 = result_21 + weights_16.x * weights_16.y * weights_16.z * max(_S1959 + _S1960 * _S1961, _S1953);
            cornerIt_10 = cornerIt_10 + 1U;
            result_21 = result_22;
        }
        return result_21;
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
    uint first_17 = offsetIndex_0 * 6U;
    return float3(gSetModelInstances_gGiIrradiance_0[first_17 + 2U].w, gSetModelInstances_gGiIrradiance_0[first_17 + 3U].w, gSetModelInstances_gGiIrradiance_0[first_17 + 4U].w);
}

float3 GiProbePosition_0(GiData_0 gi_36, uint3 probe_2, uint offsetIndex_1)
{
    return GiProbeLatticePosition_0(gi_36, probe_2) + GiProbeOffset_0(offsetIndex_1);
}

int2 GiDepthTexelWrap_0(int2 texel_7)
{
    int2 _S1962 = texel_7;
    bool _S1963;
    if((texel_7.x) < int(0))
    {
        _S1963 = true;
    }
    else
    {
        _S1963 = (_S1962.x) >= int(16);
    }
    int _S1964;
    if(_S1963)
    {
        if((_S1962.x) < int(0))
        {
            _S1964 = int(-1) - _S1962.x;
        }
        else
        {
            _S1964 = int(31) - _S1962.x;
        }
        _S1962[int(0)] = _S1964;
        _S1962[int(1)] = int(15) - _S1962.y;
    }
    if((_S1962.y) < int(0))
    {
        _S1963 = true;
    }
    else
    {
        _S1963 = (_S1962.y) >= int(16);
    }
    if(_S1963)
    {
        if((_S1962.y) < int(0))
        {
            _S1964 = int(-1) - _S1962.y;
        }
        else
        {
            _S1964 = int(31) - _S1962.y;
        }
        _S1962[int(1)] = _S1964;
        _S1962[int(0)] = int(15) - _S1962.x;
    }
    return _S1962;
}

struct GiDepthTaps_0
{
    uint  texel_8[int(4)];
    float  weight_19[int(4)];
};

GiDepthTaps_0 GiDepthTapsAt_0(float3 direction_44)
{
    float2 st_4 = (GiOctahedral_0(direction_44) * 0.5f + 0.5f) * 16.0f - 0.5f;
    int2 _S1965 = int2(floor(st_4));
    float2 _S1966 = st_4 - float2(_S1965);
    GiDepthTaps_0 taps_2;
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
        int2 offset_12 = int2(int(cornerIt_11 & 1U), int(cornerIt_11 >> int(1)));
        int2 texel_9 = GiDepthTexelWrap_0(_S1965 + offset_12);
        float2 weights_17 = select(offset_12 != int(0), _S1966, 1.0f - _S1966);
        taps_2.texel_8[cornerIt_11] = uint(texel_9.y) * 16U + uint(texel_9.x);
        taps_2.weight_19[cornerIt_11] = weights_17.x * weights_17.y;
        cornerIt_11 = cornerIt_11 + 1U;
    }
    return taps_2;
}

float3 GiUnpackDepth_0(uint v_9)
{
    float mean_2 = (f16tof32((v_9 & 65535U)));
    float magnitude_0 = abs(mean_2);
    float spread_14 = float((v_9 >> int(16)) & 255U) / 255.0f * 4.0f * magnitude_0;
    float nearest_0 = float(v_9 >> int(24)) / 255.0f * magnitude_0;
    float _S1967 = spread_14 * spread_14 + mean_2 * mean_2;
    float _S1968;
    if(mean_2 < 0.0f)
    {
        _S1968 = - nearest_0;
    }
    else
    {
        _S1968 = nearest_0;
    }
    return float3(mean_2, _S1967, _S1968);
}

float3 GiProbeStateDebug_0(float3 position_101, float3 normal_86)
{
    uint _S1969 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_18 = 0U;
    for(;;)
    {
        if(clipIt_18 < _S1969)
        {
        }
        else
        {
            break;
        }
        if((GiClipWeight_0(GiClipViewAt_0(clipIt_18), position_101)) <= 0.0f)
        {
            clipIt_18 = clipIt_18 + 1U;
            continue;
        }
        GiData_0 gi_37 = GiClip_0(clipIt_18);
        float _S1970 = gi_37.probeOrigin_0.w;
        float _S1971 = gi_37.volumeOrigin_0.w;
        float3 _S1972 = position_101 + normal_86 * max(0.20000000298023224f * _S1970, _S1971);
        float3 fraction_2;
        int3 _S1973 = GiProbeBase_0(gi_37, position_101, fraction_2);
        float3 _S1974 = (float3)0.0f;
        uint cornerIt_12 = 0U;
        float3 result_23 = _S1974;
        for(;;)
        {
            if(cornerIt_12 < 8U)
            {
            }
            else
            {
                break;
            }
            int3 offset_13 = int3(int(cornerIt_12 & 1U), int((cornerIt_12 >> int(1)) & 1U), int(cornerIt_12 >> int(2)));
            uint3 _S1975 = uint3(clamp(_S1973 + offset_13, (int3)int(0), int3(gi_37.probeSize_0.xyz) - int(1)));
            float3 weights_18 = select(offset_13 != int(0), fraction_2, 1.0f - fraction_2);
            float weight_20 = weights_18.x * weights_18.y * weights_18.z;
            uint probeIndex_0 = gi_37.probeFirst_0 + GiProbeIndex_0(_S1975, gi_37.probeSize_0);
            float3 probePosition_0 = GiProbePosition_0(gi_37, _S1975, probeIndex_0);
            float inside_4;
            if((gSetModelInstances_gGiIrradiance_0[probeIndex_0 * 6U + 5U].w) > 0.25f)
            {
                inside_4 = 1.0f;
            }
            else
            {
                inside_4 = 0.0f;
            }
            float3 toProbe_0 = probePosition_0 - _S1972;
            uint state_1;
            float nearest_1;
            float empty_0;
            bool _S1976;
            bool _S1977;
            if(GiTracesBvh_0(gi_37))
            {
                if((dot(toProbe_0, normal_86)) < 0.0f)
                {
                    cornerIt_12 = cornerIt_12 + 1U;
                    continue;
                }
                float3 toPoint_5 = position_101 + normal_86 * (0.5f * _S1971) - probePosition_0;
                float pointDistance_0 = length(toPoint_5);
                BvhHit_0 hit_22 = GiTraceTriangles_0(gi_37, probePosition_0, toPoint_5 / max(pointDistance_0, 9.99999997475242708e-07f), max(pointDistance_0 - 0.05000000074505806f * _S1971, 0.0f), false, false, false);
                bool _S1978 = !BvhHitSomething_0(hit_22);
                if(_S1978)
                {
                    _S1976 = !hit_22.capped_0;
                }
                else
                {
                    _S1976 = false;
                }
                bool _S1979;
                if(_S1976)
                {
                    state_1 = 0U;
                }
                else
                {
                    if(_S1978)
                    {
                        _S1977 = true;
                    }
                    else
                    {
                        _S1977 = hit_22.frontFace_0;
                    }
                    if(_S1977)
                    {
                        _S1979 = true;
                    }
                    else
                    {
                        _S1979 = ((hit_22.flags_3) & 1U) != 0U;
                    }
                    if(_S1979)
                    {
                        clipIt_18 = 1U;
                    }
                    else
                    {
                        clipIt_18 = 2U;
                    }
                    state_1 = clipIt_18;
                }
                bool _S1980 = inside_4 == 0.0f;
                if(_S1980)
                {
                    _S1977 = state_1 == 2U;
                }
                else
                {
                    _S1977 = false;
                }
                if(_S1977)
                {
                    nearest_1 = 1.0f;
                }
                else
                {
                    nearest_1 = 0.0f;
                }
                if(_S1980)
                {
                    _S1979 = state_1 == 1U;
                }
                else
                {
                    _S1979 = false;
                }
                if(_S1979)
                {
                    empty_0 = 1.0f;
                }
                else
                {
                    empty_0 = 0.0f;
                }
                result_23 = result_23 + weight_20 * float3(inside_4, nearest_1, empty_0);
                cornerIt_12 = cornerIt_12 + 1U;
                continue;
            }
            float distance_13 = length(toProbe_0);
            GiDepthTaps_0 _S1981 = GiDepthTapsAt_0(- toProbe_0 / max(distance_13, 9.99999997475242708e-07f));
            float2 _S1982 = (float2)0.0f;
            nearest_1 = 1.0e+09f;
            state_1 = 0U;
            float2 moments_1 = _S1982;
            for(;;)
            {
                if(state_1 < 4U)
                {
                }
                else
                {
                    break;
                }
                float3 tap_4 = GiUnpackDepth_0(gSetModelInstances_gGiProbeDepth_0[gi_37.depthFirst_0 + (probeIndex_0 - gi_37.probeFirst_0) * 256U + _S1981.texel_8[state_1]]);
                float2 moments_2 = moments_1 + _S1981.weight_19[state_1] * float2(abs(tap_4.x), tap_4.y);
                float _S1983 = min(nearest_1, abs(tap_4.z));
                uint _S1984 = state_1 + 1U;
                nearest_1 = _S1983;
                state_1 = _S1984;
                moments_1 = moments_2;
            }
            float _S1985 = moments_1.x;
            if(_S1985 < 0.0010000000474974513f)
            {
                empty_0 = 1.0f;
            }
            else
            {
                empty_0 = 0.0f;
            }
            float d_16 = distance_13 / _S1970;
            float variance_3 = max(moments_1.y - _S1985 * _S1985, 0.0f) + 9.9999997473787516e-05f;
            float visibility_0;
            if(d_16 > _S1985)
            {
                float delta_2 = d_16 - _S1985;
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
                visibility_2 = visibility_0 * (1.0f - smoothstep(nearest_1 * 1.5f + 0.10000000149011612f, nearest_1 * 2.0f + 0.20000000298023224f, d_16));
            }
            else
            {
                visibility_2 = visibility_0;
            }
            if(empty_0 == 0.0f)
            {
                _S1976 = inside_4 == 0.0f;
            }
            else
            {
                _S1976 = false;
            }
            if(_S1976)
            {
                _S1977 = visibility_2 < 0.5f;
            }
            else
            {
                _S1977 = false;
            }
            float failing_0;
            if(_S1977)
            {
                failing_0 = 1.0f;
            }
            else
            {
                failing_0 = 0.0f;
            }
            if((dot(toProbe_0, normal_86)) < 0.0f)
            {
                cornerIt_12 = cornerIt_12 + 1U;
                continue;
            }
            result_23 = result_23 + weight_20 * float3(inside_4, empty_0, failing_0);
            cornerIt_12 = cornerIt_12 + 1U;
        }
        return pow(result_23, (float3)2.2000000476837158f);
    }
    return (float3)-1.0f;
}

int3 GiWorldCellOf_0(float3 position_102, uint level_23)
{
    return int3(floor(position_102 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_23))));
}

float3 GiWorldIrradiance_0(float3 position_103, float3 normal_87, float distance_14)
{
    uint frameIndex_22 = gPushConstants_0.frameIndex_0;
    bool _S1986;
    if(Skipped_0(4U))
    {
        _S1986 = true;
    }
    else
    {
        _S1986 = (gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldOn_0) == 0U;
    }
    if(_S1986)
    {
        return (float3)-1.0f;
    }
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0;
    uint _S1987 = GiWorldBucket_0(normal_87);
    uint levelIt_1 = uint(clamp(floor(log2(max(distance_14 / 64.0f, gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldCellSide_0) / gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldCellSide_0)), 0.0f, float(gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0 - 1U)));
    for(;;)
    {
        if(levelIt_1 < levelCount_2)
        {
        }
        else
        {
            break;
        }
        uint cell_12 = GiWorldFind_0(GiWorldCellOf_0(position_103, levelIt_1), levelIt_1, _S1987, false);
        if(cell_12 == 4294967295U)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        uint count_13 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)] == 0U)
        {
            _S1986 = true;
        }
        else
        {
            if(count_13 < 16U)
            {
                _S1986 = (levelIt_1 + 1U) < levelCount_2;
            }
            else
            {
                _S1986 = false;
            }
        }
        if(_S1986)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        float3  faces_6[int(6)];
        GiWorldLoadFaces_0(cell_12, faces_6, 16U);
        float3 w_3 = normal_87 * normal_87;
        float3 x_9;
        if((normal_87.x) >= 0.0f)
        {
            x_9 = faces_6[int(0)];
        }
        else
        {
            x_9 = faces_6[int(1)];
        }
        float3 y_6;
        if((normal_87.y) >= 0.0f)
        {
            y_6 = faces_6[int(2)];
        }
        else
        {
            y_6 = faces_6[int(3)];
        }
        float3 z_6;
        if((normal_87.z) >= 0.0f)
        {
            z_6 = faces_6[int(4)];
        }
        else
        {
            z_6 = faces_6[int(5)];
        }
        return max(w_3.x * x_9 + w_3.y * y_6 + w_3.z * z_6, (float3)0.0f);
    }
    return (float3)-1.0f;
}

GiSeen_0 GiSeenPixel_0(uint2 pixel_14)
{
    float4 masks_1 = gSetGlobalTextures_gTextures_0[105U].Load(int3(int2(pixel_14), int(0)));
    GiSeen_0 seen_20;
    seen_20.masks_0[int(0)] = asuint(masks_1.x);
    seen_20.masks_0[int(1)] = asuint(masks_1.y);
    return seen_20;
}

GiSeen_0 GiSeenFragment_0()
{
    GiSeen_0 _S1988;
    if(gFragmentGiSides_0)
    {
        _S1988 = GiSeenPixel_0(gFragmentPixel_0);
    }
    else
    {
        _S1988 = GiSeenNone_0();
    }
    return _S1988;
}

GiSample_0 GiSampleSurface_1(float3 position_104, float3 normal_88, float3 view_55, GiSeen_0 seen_21, bool retry_1)
{
    bool moving_13;
    GiSample_0 _S1989 = GiSampleSurface_0(position_104, normal_88, view_55, seen_21, retry_1, moving_13, true);
    return _S1989;
}

float4 GiRadianceAt_0(GiData_0 gi_38, int3 voxel_26)
{
    uint3 size_19 = GiLevelSize_0(gi_38, 0U);
    if(!GiInside_0(voxel_26, size_19))
    {
        return (float4)0.0f;
    }
    return GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[gi_38.voxelFirst_0 + GiVoxelIndex_0(uint3(voxel_26), size_19)]);
}

float3 GiVoxelDebug_0(GiData_0 gi_39, float3 position_105, float3 normal_89, uint debug_1)
{
    float _S1990;
    if(debug_1 == 4U)
    {
        _S1990 = 1.0f;
    }
    else
    {
        _S1990 = -1.0f;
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
        int3 _S1991 = int3(floor(GiVoxelCoordinate_0(gi_39, position_105 + normal_89 * (_S1990 * t_15 * gi_39.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1991, GiLevelSize_0(gi_39, 0U)))
        {
            return float3(0.0f, 1.0f, 1.0f);
        }
        GiVoxel_0 found_11 = GiVoxelAt_0(gi_39, uint3(_S1991));
        if(((found_11.albedo_0) >> int(24)) == 0U)
        {
            t_15 = t_15 + 0.5f;
            continue;
        }
        if(debug_1 == 5U)
        {
            return GiUnpackRgba8_0(found_11.albedo_0).xyz;
        }
        return GiRadianceAt_0(gi_39, _S1991).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}

GiSample_0 GiSampleClip_1(GiClipView_0 gi_40, float3 position_106, float3 normal_90, float3 bias_8)
{
    return GiSampleClip_0(gi_40, position_106, normal_90, bias_8, false, GiSeenNone_0());
}

float3 GiIrradianceResolved_0(GiData_0 gi_41, float3 position_107, float3 normal_91, bool weightOnly_0)
{
    GiSample_0 sample_16 = GiSampleClip_1(GiClipViewAt_0(gi_41.clip_0), position_107, normal_91, normal_91 * 1.5f);
    if(weightOnly_0)
    {
        return (float3)sample_16.last_4.w;
    }
    float3 _S1992;
    if(sample_16.valid_1)
    {
        _S1992 = GiEvaluate_0(sample_16, normal_91);
    }
    else
    {
        _S1992 = (float3)-1.0f;
    }
    return _S1992;
}

float3 GiIrradianceAt_0(GiData_0 gi_42, float3 position_108, float3 normal_92, uint debug_2)
{
    bool _S1993;
    if(debug_2 >= 3U)
    {
        _S1993 = debug_2 <= 5U;
    }
    else
    {
        _S1993 = false;
    }
    if(_S1993)
    {
        return GiVoxelDebug_0(gi_42, position_108, normal_92, debug_2);
    }
    return GiIrradianceResolved_0(gi_42, position_108, normal_92, debug_2 == 2U);
}

float3 GiIrradiance_0(float3 position_109, float3 normal_93, uint debug_3, float3 view_56)
{
    if(debug_3 == 13U)
    {
        float3 _S1994 = GiPixelReference_0(position_109, normal_93, view_56);
        return _S1994;
    }
    bool _S1995;
    if(debug_3 == 7U)
    {
        _S1995 = true;
    }
    else
    {
        _S1995 = debug_3 == 8U;
    }
    if(_S1995)
    {
        return GiClipDebug_0(position_109, normal_93, debug_3 == 8U);
    }
    if(debug_3 == 12U)
    {
        return GiProbesDebug_0(position_109, normal_93);
    }
    if(debug_3 == 14U)
    {
        float3 _S1996 = GiProbeStateDebug_0(position_109, normal_93);
        return _S1996;
    }
    if(debug_3 == 15U)
    {
        float3 _S1997 = GiWorldIrradiance_0(position_109, normal_93, length(position_109 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));
        return _S1997;
    }
    if(debug_3 < 2U)
    {
        _S1995 = true;
    }
    else
    {
        _S1995 = debug_3 > 5U;
    }
    float3 result_24;
    if(_S1995)
    {
        GiSample_0 sample_17;
        if(any(view_56 != 0.0f))
        {
            GiSample_0 _S1998 = GiSampleSurface_1(position_109, normal_93, view_56, GiSeenFragment_0(), true);
            sample_17 = _S1998;
        }
        else
        {
            sample_17 = GiSampleAt_1(position_109, normal_93, GiSeenNone_0());
        }
        if(sample_17.valid_1)
        {
            result_24 = GiEvaluate_0(sample_17, normal_93);
        }
        else
        {
            result_24 = (float3)-1.0f;
        }
        return result_24;
    }
    GiData_0 gi_43 = GiClip_0(0U);
    if((gi_43.enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    float3 _S1999 = (float3)0.0f;
    uint clipIt_19 = 0U;
    float remaining_13 = 1.0f;
    result_24 = _S1999;
    float covered_5 = 0.0f;
    for(;;)
    {
        if(clipIt_19 < (gi_43.clipCount_0))
        {
            _S1995 = remaining_13 > 0.0f;
        }
        else
        {
            _S1995 = false;
        }
        if(_S1995)
        {
        }
        else
        {
            break;
        }
        float weight_21 = GiClipWeight_0(GiClipViewAt_0(clipIt_19), position_109);
        if(weight_21 <= 0.0f)
        {
            clipIt_19 = clipIt_19 + 1U;
            continue;
        }
        GiData_0 _S2000;
        if(clipIt_19 == 0U)
        {
            _S2000 = gi_43;
        }
        else
        {
            _S2000 = GiClip_0(clipIt_19);
        }
        float3 value_5 = GiIrradianceAt_0(_S2000, position_109, normal_93, debug_3);
        bool _S2001;
        if(debug_3 >= 3U)
        {
            _S2001 = debug_3 <= 5U;
        }
        else
        {
            _S2001 = false;
        }
        if(_S2001)
        {
            return value_5;
        }
        float share_21 = remaining_13 * weight_21;
        float remaining_14 = remaining_13 - share_21;
        if(any(value_5 < 0.0f))
        {
            remaining_13 = remaining_14;
            clipIt_19 = clipIt_19 + 1U;
            continue;
        }
        float3 result_25 = result_24 + share_21 * value_5;
        float covered_6 = covered_5 + share_21;
        remaining_13 = remaining_14;
        result_24 = result_25;
        covered_5 = covered_6;
        clipIt_19 = clipIt_19 + 1U;
    }
    if(covered_5 > 0.0f)
    {
        result_24 = result_24 / covered_5;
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

float GiLookupTrust_1(GiSample_0 sample_18, bool moving_14)
{
    float _S2002;
    if(sample_18.valid_1)
    {
        float _S2003 = sample_18.last_4.w;
        if(moving_14)
        {
            _S2002 = 0.019999999552965164f;
        }
        else
        {
            _S2002 = 0.20000000298023224f;
        }
        _S2002 = saturate(_S2003 / _S2002);
    }
    else
    {
        _S2002 = 0.0f;
    }
    return _S2002;
}

float3 GiNearIrradiance_0(float4 near_2, float3 indirect_5, float trust_1)
{
    float _S2004 = near_2.w;
    bool _S2005;
    if(_S2004 < 0.0f)
    {
        _S2005 = true;
    }
    else
    {
        _S2005 = (indirect_5.x) < 0.0f;
    }
    if(_S2005)
    {
        return indirect_5;
    }
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {
        _S2005 = true;
    }
    else
    {
        _S2005 = show_0 == 3U;
    }
    if(_S2005)
    {
        _S2005 = true;
    }
    else
    {
        _S2005 = show_0 == 4U;
    }
    if(_S2005)
    {
        return near_2.xyz;
    }
    if(show_0 == 2U)
    {
        return (float3)pow(saturate(_S2004), 2.2000000476837158f);
    }
    return lerp(near_2.xyz, indirect_5, (float3)(pow(saturate(_S2004), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_1));
}

float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {
        return (float3)-1.0f;
    }
    float4 light_55 = gSetGlobalTextures_gTextures_0[47U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    float3 _S2006;
    if((light_55.w) >= 0.0f)
    {
        _S2006 = light_55.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));
    }
    else
    {
        _S2006 = (float3)-1.0f;
    }
    return _S2006;
}

float4 ReflectionPredictedIndirect_0(GiSample_0 gi_44, float3 indirect_6, float seen_22, float giTrust_0, float share_22, float3 direction_45)
{
    float4 _S2007;
    if((indirect_6.x) >= 0.0f)
    {
        _S2007 = float4(lerp(indirect_6, GiEvaluate_0(gi_44, direction_45), (float3)giTrust_0) * share_22, seen_22 * (1.0f - share_22));
    }
    else
    {
        _S2007 = float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    return _S2007;
}

float3 ReflectionPredictedFrom_0(float3 environmentPart_0, float4 indirectPart_0)
{
    float _S2008 = indirectPart_0.w;
    float3 _S2009;
    if(_S2008 >= 0.0f)
    {
        _S2009 = environmentPart_0 * _S2008 + indirectPart_0.xyz;
    }
    else
    {
        _S2009 = environmentPart_0;
    }
    return _S2009;
}

uint ReflectionStride_0()
{
    return 1U << (((gPushConstants_0.traced_0) >> 7U) & 3U);
}

float3 OceanSeenNormal_0(Surface_0 surface_20, float3 view_57)
{
    float nDotV_5 = dot(surface_20.normal_29, view_57);
    float3 flat_3 = view_57 - nDotV_5 * surface_20.normal_29;
    float flatLength_0 = length(flat_3);
    if(flatLength_0 < 9.9999997473787516e-05f)
    {
        return surface_20.normal_29;
    }
    float3 toward_3 = flat_3 / flatLength_0;
    float _S2010 = surface_20.roughness_11;
    float _S2011 = max(_S2010 * _S2010, 0.0010000000474974513f);
    float _S2012 = surface_20.anisotropy_2;
    float alphaT_4 = lerp(_S2011, 1.0f, _S2012 * _S2012);
    float cosine_16 = dot(toward_3, surface_20.anisotropyT_0);
    return normalize(surface_20.normal_29 + OceanSeenSlope_0(sqrt(0.5f * lerp(_S2011 * _S2011, alphaT_4 * alphaT_4, cosine_16 * cosine_16)), max(nDotV_5, 0.0f) / flatLength_0) * toward_3);
}

float3 OceanSeen_0(float3 normal_94, float3 up_3, float3 view_58, out float seenUp_0)
{
    float nDotV_6 = saturate(dot(normal_94, view_58));
    float3 seen_23 = 0.746268630027771f * view_58 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - nDotV_6 * nDotV_6)) - 0.746268630027771f * nDotV_6) * normal_94;
    float _S2013 = dot(seen_23, up_3);
    seenUp_0 = _S2013;
    float3 seen_24;
    if(_S2013 < 0.0f)
    {
        float3 _S2014 = normalize(seen_23 - seenUp_0 * up_3);
        seenUp_0 = 0.0f;
        seen_24 = _S2014;
    }
    else
    {
        seen_24 = seen_23;
    }
    return seen_24;
}

float3 OceanWaterSkyAt_0(float3 pure_0, float3 many_0, float seenUp_1)
{
    float at_44 = saturate(seenUp_1) * 32.0f;
    uint _S2015 = min(uint(at_44), 31U);
    float3 parts_0 = lerp(kOceanWaterSky_0[_S2015], kOceanWaterSky_0[_S2015 + 1U], (float3)(at_44 - float(_S2015)));
    float _S2016 = parts_0.y;
    return _S2016 + pure_0 * (parts_0.x - _S2016) + many_0 * parts_0.z;
}

float3 OceanWaterSky_0(float3 pure_1, float3 many_1, float3 normal_95, float3 up_4, float3 view_59)
{
    float seenUp_2;
    float3 _S2017 = OceanSeen_0(normal_95, up_4, view_59, seenUp_2);
    return OceanWaterSkyAt_0(pure_1, many_1, seenUp_2);
}

uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S2018 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S2019 = (extent_3 + _S2018.stride_0 - 1U) / _S2018.stride_0;
    return _S2019;
}

float3 EmitterSpecular_0(Surface_0 surface_21, float3 view_60, float3 position_110)
{
    EmitterData_0 data_3 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S2020 = extent_4.x;
    uint _S2021 = _S2020 * extent_4.y;
    uint _S2022 = 49U + ((data_3.frame_0) & 1U);
    float _S2023 = distance(position_110, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);
    float _S2024 = max(0.0099999997764825821f * _S2023, 9.99999997475242708e-07f);
    float _S2025 = 0.0020000000949949026f * _S2023;
    Surface_0 specular_7 = surface_21;
    float3 _S2026 = (float3)0.0f;
    specular_7.diffuseColor_0 = _S2026;
    specular_7.sea_3 = 0.0f;
    float2 at_45 = float2(gFragmentPixel_0) / float(data_3.stride_0);
    int2 _S2027 = int2(floor(at_45));
    float2 _S2028 = at_45 - float2(_S2027);
    int corner_8 = int(0);
    float weights_19 = 0.0f;
    float3 total_8 = _S2026;
    for(;;)
    {
        if(corner_8 < int(4))
        {
        }
        else
        {
            break;
        }
        int _S2029 = corner_8 & int(1);
        int _S2030 = corner_8 >> int(1);
        int2 tap_5 = _S2027 + int2(_S2029, _S2030);
        bool _S2031;
        if(any(tap_5 < int(0)))
        {
            _S2031 = true;
        }
        else
        {
            _S2031 = any(tap_5 >= int2(extent_4));
        }
        if(_S2031)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float4 seen_25 = gSetGlobalTextures_gTextures_0[_S2022].Load(int3(tap_5, int(0)));
        float _S2032 = seen_25.w;
        if(_S2032 < 0.0f)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float similar_0 = exp(- abs(dot(seen_25.xyz - position_110, surface_21.geometryNormal_7)) / _S2024) * pow(saturate(dot(EmitterUnpackNormal_0(_S2032), surface_21.geometryNormal_7)), 8.0f);
        float _S2033;
        if(_S2029 != int(0))
        {
            _S2033 = _S2028.x;
        }
        else
        {
            _S2033 = 1.0f - _S2028.x;
        }
        float _S2034;
        if(_S2030 != int(0))
        {
            _S2034 = _S2028.y;
        }
        else
        {
            _S2034 = 1.0f - _S2028.y;
        }
        float w_4 = _S2033 * _S2034 * similar_0;
        float weights_20 = weights_19 + w_4;
        uint index_18 = uint(tap_5.y) * _S2020 + uint(tap_5.x);
        uint4 light_56 = gSetModelInstances_gEmitterReservoirs_0[4U * _S2021 + index_18];
        uint _S2035 = gSetModelInstances_gEmitterReservoirs_0[4U * _S2021 + index_18].w;
        if(_S2035 == 0U)
        {
            weights_19 = weights_20;
            corner_8 = corner_8 + int(1);
            continue;
        }
        uint _S2036 = 3U * _S2021 + index_18;
        EmitterPoint_0 point_17;
        point_17.position_62 = asfloat(gSetModelInstances_gEmitterReservoirs_0[_S2036].xyz);
        point_17.normal_52 = EmitterUnpackNormal_0(asfloat(gSetModelInstances_gEmitterReservoirs_0[_S2036].w));
        point_17.emission_7 = asfloat(light_56.xyz);
        point_17.area_1 = 0.0f;
        point_17.doubleSided_0 = _S2035 == 2U;
        float3 toPoint_6;
        float distance_15;
        float geometry_7 = EmitterGeometry_0(position_110, surface_21.normal_29, point_17, _S2025 * _S2025, toPoint_6, distance_15);
        if(geometry_7 <= 0.0f)
        {
            weights_19 = weights_20;
            corner_8 = corner_8 + int(1);
            continue;
        }
        float3 total_9 = total_8 + w_4 * BaseLobe_0(specular_7, view_60, toPoint_6, dot(surface_21.normal_29, toPoint_6)) * point_17.emission_7 * geometry_7;
        weights_19 = weights_20;
        total_8 = total_9;
        corner_8 = corner_8 + int(1);
    }
    if(weights_19 > 9.9999997473787516e-05f)
    {
        total_8 = total_8 / weights_19;
    }
    else
    {
        total_8 = _S2026;
    }
    return total_8;
}

float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_2)
{
    return now_0;
}

float3 DebugHeat_0(float t_16)
{
    float _S2037 = saturate(t_16);
    float3 color_20;
    if(_S2037 < 0.20000000298023224f)
    {
        color_20 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S2037 / 0.20000000298023224f));
    }
    else
    {
        if(_S2037 < 0.40000000596046448f)
        {
            color_20 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S2037 - 0.20000000298023224f) / 0.20000000298023224f));
        }
        else
        {
            if(_S2037 < 0.60000002384185791f)
            {
                color_20 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S2037 - 0.40000000596046448f) / 0.20000000298023224f));
            }
            else
            {
                if(_S2037 < 0.80000001192092896f)
                {
                    color_20 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S2037 - 0.60000002384185791f) / 0.20000000298023224f));
                }
                else
                {
                    color_20 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S2037 - 0.80000001192092896f) / 0.20000000298023224f));
                }
            }
        }
    }
    return color_20 * color_20;
}

bool LightOutOfRange_0(uint lightIndex_14, float3 position_111)
{
    LightData_0 _S2038 = gSetModelInstances_gLights_0.Load(lightIndex_14);
    float3 offset_14 = _S2038.positionRange_0.xyz - position_111;
    float _S2039 = _S2038.positionRange_0.w;
    bool _S2040;
    if(_S2039 > 0.0f)
    {
        _S2040 = (dot(offset_14, offset_14)) >= (_S2039 * _S2039);
    }
    else
    {
        _S2040 = false;
    }
    return _S2040;
}

float SheenAlpha_0(float roughness_32)
{
    float _S2041 = max(roughness_32, 0.070000000298023224f);
    return _S2041 * _S2041;
}

float DistributionCharlie_0(float nDotH_4, float roughness_33)
{
    float alpha_8 = SheenAlpha_0(roughness_33);
    return (2.0f + 1.0f / alpha_8) * pow(max(1.0f - nDotH_4 * nDotH_4, 0.0f), 0.5f / alpha_8) / 6.2831854820251465f;
}

float SheenLambda_0(float cosine_17, float alpha_9)
{
    float _S2042 = 1.0f - alpha_9;
    float t_17 = _S2042 * _S2042;
    float a_9 = lerp(25.324499130249023f, 21.547300338745117f, t_17);
    float b_9 = lerp(3.324350118637085f, 3.8298699855804443f, t_17);
    float c_5 = lerp(0.16800999641418457f, 0.19822999835014343f, t_17);
    float d_17 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_17);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_17);
    bool _S2043 = cosine_17 < 0.5f;
    float x_10;
    if(_S2043)
    {
        x_10 = cosine_17;
    }
    else
    {
        x_10 = 0.5f;
    }
    float l_1 = a_9 / (1.0f + b_9 * pow(x_10, c_5)) + d_17 * x_10 + e_0;
    if(_S2043)
    {
        return exp(l_1);
    }
    float x1_0 = 1.0f - cosine_17;
    return exp(2.0f * l_1 - (a_9 / (1.0f + b_9 * pow(x1_0, c_5)) + d_17 * x1_0 + e_0));
}

float VisibilitySheen_0(float nDotL_8, float nDotV_7, float roughness_34)
{
    float alpha_10 = SheenAlpha_0(roughness_34);
    return saturate(1.0f / ((1.0f + SheenLambda_0(nDotV_7, alpha_10) + SheenLambda_0(nDotL_8, alpha_10)) * 4.0f * nDotV_7 * nDotL_8));
}

float OceanParticlePhase_0(float cosine_18)
{
    float half2_1 = 0.5f * (1.0f - cosine_18);
    float delta_3 = 133.33332824707031f * half2_1;
    float deltaNu_1 = pow(delta_3, -0.29174995422363281f);
    float _S2044 = 1.0f - delta_3;
    float _S2045 = -0.29174995422363281f * _S2044;
    float _S2046 = 1.0f - deltaNu_1;
    float back_3 = pow(133.33332824707031f, -0.29174995422363281f);
    return (_S2045 - _S2046 + (delta_3 * _S2046 - _S2045) / half2_1) / (12.566370964050293f * _S2044 * _S2044 * deltaNu_1) + (1.0f - back_3) / (6651.798828125f * back_3) * (3.0f * cosine_18 * cosine_18 - 1.0f);
}

float3 OceanWaterAngles_0(float3 pure_2, float3 many_2, float3 normal_96, float3 up_5, float3 view_61, float3 toLight_22)
{
    float upDotL_0 = saturate(dot(up_5, toLight_22));
    float seenUp_3;
    float3 seen_26 = OceanSeen_0(normal_96, up_5, view_61, seenUp_3);
    float underL_0 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_0 * upDotL_0));
    float cosine_19 = - dot(0.746268630027771f * toLight_22 + (underL_0 - 0.746268630027771f * upDotL_0) * up_5, seen_26);
    float particles_0 = OceanParticlePhase_0(cosine_19) / OceanParticlePhase_0(-1.0f);
    return 2.0f * (particles_0 + pure_2 * (OceanPurePhase_0(cosine_19) / OceanPurePhase_0(-1.0f) - particles_0) + many_2 * (1.0f - cosine_19 * cosine_19)) / (underL_0 + seenUp_3) * (1.0f - OceanFresnelIn_0(upDotL_0)) / 0.97888815402984619f;
}

float OceanParticlePhaseAt_0(float cosine_20)
{
    float _S2047 = min(cosine_20, cos(0.082199998199939728f));
    float half2_2 = 0.5f * (1.0f - _S2047);
    float delta_4 = 133.33332824707031f * half2_2;
    float deltaNu_2 = pow(delta_4, -0.29174995422363281f);
    float off_1 = 1.0f - delta_4;
    float first_18;
    if((abs(off_1)) < 0.019999999552965164f)
    {
        first_18 = (0.18843398988246918f - -0.86368715763092041f * off_1 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_1 / 6.0f) / half2_2) / (12.566370964050293f * deltaNu_2);
    }
    else
    {
        float _S2048 = -0.29174995422363281f * off_1;
        float _S2049 = 1.0f - deltaNu_2;
        first_18 = (_S2048 - _S2049 + (delta_4 * _S2049 - _S2048) / half2_2) / (12.566370964050293f * off_1 * off_1 * deltaNu_2);
    }
    float back_4 = pow(133.33332824707031f, -0.29174995422363281f);
    return first_18 + (1.0f - back_4) / (6651.798828125f * back_4) * (3.0f * _S2047 * _S2047 - 1.0f);
}

float3 OceanWaterLit_0(float3 pure_3, float3 many_3, float3 normal_97, float3 into_3, float3 view_62, float3 toLight_23, float deviation_0)
{
    float shares_1;
    float3 sum_12;
    float intoDotL_0 = dot(into_3, toLight_23);
    if(intoDotL_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 flat_4 = toLight_23 - intoDotL_0 * into_3;
    float flatLength_1 = length(flat_4);
    bool _S2050;
    if(deviation_0 < 9.9999997473787516e-05f)
    {
        _S2050 = true;
    }
    else
    {
        _S2050 = flatLength_1 < 9.9999997473787516e-05f;
    }
    if(_S2050)
    {
        return OceanWaterAngles_0(pure_3, many_3, normal_97, into_3, view_62, toLight_23) * intoDotL_0;
    }
    float3 _S2051 = flat_4 / flatLength_1;
    float seenUp_4;
    float3 _S2052 = OceanSeen_0(normal_97, into_3, view_62, seenUp_4);
    float3 _S2053 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                float3 facet_2 = normalize(into_3 - -2.8569700717926025f * deviation_0 * _S2051);
                float facetDotL_0 = dot(facet_2, toLight_23);
                if(facetDotL_0 <= 0.0f)
                {
                    shares_1 = 0.0f;
                    sum_12 = _S2053;
                    break;
                }
                float share_23 = 0.011257399804890156f * facetDotL_0 / dot(facet_2, into_3);
                float3 back_5 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_0 * facetDotL_0)) - 0.746268630027771f * facetDotL_0) * facet_2;
                float backUp_0 = dot(back_5, into_3);
                if(backUp_0 <= 0.0f)
                {
                    shares_1 = share_23;
                    sum_12 = _S2053;
                    break;
                }
                float cosine_21 = - dot(back_5, _S2052);
                float particles_1 = OceanParticlePhaseAt_0(cosine_21) / OceanParticlePhase_0(-1.0f);
                float3 _S2054 = share_23 * (2.0f * (particles_1 + pure_3 * (OceanPurePhase_0(cosine_21) / OceanPurePhase_0(-1.0f) - particles_1) + many_3 * (1.0f - cosine_21 * cosine_21))) / (backUp_0 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_0));
                shares_1 = share_23;
                sum_12 = _S2054;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_3 = normalize(into_3 - -1.3556262254714966f * deviation_0 * _S2051);
                float facetDotL_1 = dot(facet_3, toLight_23);
                if(facetDotL_1 <= 0.0f)
                {
                    break;
                }
                float share_24 = 0.22207589447498322f * facetDotL_1 / dot(facet_3, into_3);
                float shares_2 = shares_1 + share_24;
                float3 back_6 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_1 * facetDotL_1)) - 0.746268630027771f * facetDotL_1) * facet_3;
                float backUp_1 = dot(back_6, into_3);
                if(backUp_1 <= 0.0f)
                {
                    shares_1 = shares_2;
                    break;
                }
                float cosine_22 = - dot(back_6, _S2052);
                float particles_2 = OceanParticlePhaseAt_0(cosine_22) / OceanParticlePhase_0(-1.0f);
                float3 sum_13 = sum_12 + share_24 * (2.0f * (particles_2 + pure_3 * (OceanPurePhase_0(cosine_22) / OceanPurePhase_0(-1.0f) - particles_2) + many_3 * (1.0f - cosine_22 * cosine_22))) / (backUp_1 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_1));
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
                float3 facet_4 = normalize(into_3 - 0.0f * deviation_0 * _S2051);
                float facetDotL_2 = dot(facet_4, toLight_23);
                if(facetDotL_2 <= 0.0f)
                {
                    break;
                }
                float share_25 = 0.53333330154418945f * facetDotL_2 / dot(facet_4, into_3);
                float shares_3 = shares_1 + share_25;
                float3 back_7 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_2 * facetDotL_2)) - 0.746268630027771f * facetDotL_2) * facet_4;
                float backUp_2 = dot(back_7, into_3);
                if(backUp_2 <= 0.0f)
                {
                    shares_1 = shares_3;
                    break;
                }
                float cosine_23 = - dot(back_7, _S2052);
                float particles_3 = OceanParticlePhaseAt_0(cosine_23) / OceanParticlePhase_0(-1.0f);
                float3 sum_14 = sum_12 + share_25 * (2.0f * (particles_3 + pure_3 * (OceanPurePhase_0(cosine_23) / OceanPurePhase_0(-1.0f) - particles_3) + many_3 * (1.0f - cosine_23 * cosine_23))) / (backUp_2 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_2));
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
                float3 facet_5 = normalize(into_3 - 1.3556262254714966f * deviation_0 * _S2051);
                float facetDotL_3 = dot(facet_5, toLight_23);
                if(facetDotL_3 <= 0.0f)
                {
                    break;
                }
                float share_26 = 0.22207589447498322f * facetDotL_3 / dot(facet_5, into_3);
                float shares_4 = shares_1 + share_26;
                float3 back_8 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_3 * facetDotL_3)) - 0.746268630027771f * facetDotL_3) * facet_5;
                float backUp_3 = dot(back_8, into_3);
                if(backUp_3 <= 0.0f)
                {
                    shares_1 = shares_4;
                    break;
                }
                float cosine_24 = - dot(back_8, _S2052);
                float particles_4 = OceanParticlePhaseAt_0(cosine_24) / OceanParticlePhase_0(-1.0f);
                float3 sum_15 = sum_12 + share_26 * (2.0f * (particles_4 + pure_3 * (OceanPurePhase_0(cosine_24) / OceanPurePhase_0(-1.0f) - particles_4) + many_3 * (1.0f - cosine_24 * cosine_24))) / (backUp_3 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_3));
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
                float3 facet_6 = normalize(into_3 - 2.8569700717926025f * deviation_0 * _S2051);
                float facetDotL_4 = dot(facet_6, toLight_23);
                if(facetDotL_4 <= 0.0f)
                {
                    break;
                }
                float share_27 = 0.011257399804890156f * facetDotL_4 / dot(facet_6, into_3);
                float shares_5 = shares_1 + share_27;
                float3 back_9 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_4 * facetDotL_4)) - 0.746268630027771f * facetDotL_4) * facet_6;
                float backUp_4 = dot(back_9, into_3);
                if(backUp_4 <= 0.0f)
                {
                    shares_1 = shares_5;
                    break;
                }
                float cosine_25 = - dot(back_9, _S2052);
                float particles_5 = OceanParticlePhaseAt_0(cosine_25) / OceanParticlePhase_0(-1.0f);
                float3 sum_16 = sum_12 + share_27 * (2.0f * (particles_5 + pure_3 * (OceanPurePhase_0(cosine_25) / OceanPurePhase_0(-1.0f) - particles_5) + many_3 * (1.0f - cosine_25 * cosine_25))) / (backUp_4 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_4));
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
    float3 normal_98;
    float3 covariance_16;
};

OceanSmooth_0 OceanSmoothAt_0(uint _S2055, int _S2056, float2 _S2057, float _S2058)
{
    float4 _S2059;
    float4 slopes_16;
    float dxz_15;
    float3 _S2060;
    float3 _S2061;
    float3 _S2062;
    float3 _S2063;
    float4 _S2064 = (float4)0.0f;
    OceanWaves_0 _S2065 = gSetModelInstances_gOceanData_0[_S2055][_S2056].waves_0;
    float2 wind_3 = gSetModelInstances_gOceanData_0[_S2055][_S2056].waves_0.wind_0.xy;
    OceanSmooth_0 smooth_1;
    float4 _S2066 = gSetModelInstances_gOceanData_0[_S2055][_S2056].surface_0;
    float _S2067 = gSetModelInstances_gOceanData_0[_S2055][_S2056].surface_0.z;
    float _S2068 = gSetModelInstances_gOceanData_0[_S2055][_S2056].surface_0.w;
    float _S2069 = wind_3.x;
    float _S2070 = wind_3.y;
    smooth_1.covariance_16 = 0.5f * _S2067 * (1.0f - _S2068) * float3(1.0f, 1.0f, 0.0f) + _S2067 * _S2068 * float3(_S2069 * _S2069, _S2070 * _S2070, _S2069 * _S2070);
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S2059 = _S2065.cascadeSizes_0;
                if(_S2058 >= (_S2065.cascadeSizes_0[0U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    slopes_16 = _S2064;
                    dxz_15 = 0.0f;
                    break;
                }
                float texelsWide_0 = _S2058 * 256.0f / _S2065.cascadeSizes_0[0U];
                float _S2071 = max(log2(texelsWide_0), 0.0f);
                float _S2072 = saturate(texelsWide_0 - 1.0f);
                OceanTiles_0 _S2073 = OceanTilesAt_0(_S2057, 0U, _S2065.cascadeSizes_0[0U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2060 = _S2073.weights_0;
                            if((_S2073.weights_0[0U]) <= 0.0f)
                            {
                                slopes_16 = _S2064;
                                dxz_15 = 0.0f;
                                break;
                            }
                            float2 uv_11 = _S2057 / _S2065.cascadeSizes_0[0U] + _S2073.offsets_0[0U];
                            float4 copySlopes_0 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S2071);
                            float4 moments_3 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S2071);
                            float4 _S2074 = _S2073.weights_0[0U] * copySlopes_0;
                            float _S2075 = _S2073.weights_0[0U] * moments_3.w;
                            float _S2076 = copySlopes_0.x;
                            float _S2077 = copySlopes_0.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2073.weights_0[0U] * _S2073.weights_0[0U] * _S2072 * float3(max(moments_3.x - _S2076 * _S2076, 0.0f), max(moments_3.y - _S2077 * _S2077, 0.0f), moments_3.z - _S2076 * _S2077);
                            slopes_16 = _S2074;
                            dxz_15 = _S2075;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S2078 = _S2060;
                            if((_S2060[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_12 = _S2057 / _S2065.cascadeSizes_0[0U] + _S2073.offsets_0[1U];
                            float4 copySlopes_1 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S2071);
                            float4 moments_4 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S2071);
                            float4 slopes_17 = slopes_16 + _S2078[1U] * copySlopes_1;
                            float dxz_16 = dxz_15 + _S2078[1U] * moments_4.w;
                            float _S2079 = copySlopes_1.x;
                            float _S2080 = copySlopes_1.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2078[1U] * _S2078[1U] * _S2072 * float3(max(moments_4.x - _S2079 * _S2079, 0.0f), max(moments_4.y - _S2080 * _S2080, 0.0f), moments_4.z - _S2079 * _S2080);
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
                            float3 _S2081 = _S2060;
                            if((_S2060[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_13 = _S2057 / _S2065.cascadeSizes_0[0U] + _S2073.offsets_0[2U];
                            float4 copySlopes_2 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S2071);
                            float4 moments_5 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S2071);
                            float4 slopes_18 = slopes_16 + _S2081[2U] * copySlopes_2;
                            float dxz_17 = dxz_15 + _S2081[2U] * moments_5.w;
                            float _S2082 = copySlopes_2.x;
                            float _S2083 = copySlopes_2.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2081[2U] * _S2081[2U] * _S2072 * float3(max(moments_5.x - _S2082 * _S2082, 0.0f), max(moments_5.y - _S2083 * _S2083, 0.0f), moments_5.z - _S2082 * _S2083);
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
                float4 _S2084 = _S2059;
                if(_S2058 >= (_S2059[1U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_1 = _S2058 * 256.0f / _S2084[1U];
                float _S2085 = max(log2(texelsWide_1), 0.0f);
                float _S2086 = saturate(texelsWide_1 - 1.0f);
                OceanTiles_0 _S2087 = OceanTilesAt_0(_S2057, 1U, _S2084[1U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2061 = _S2087.weights_0;
                            if((_S2087.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_14 = _S2057 / _S2084[1U] + _S2087.offsets_0[0U];
                            float4 copySlopes_3 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S2085);
                            float4 moments_6 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S2085);
                            float4 slopes_19 = slopes_16 + _S2087.weights_0[0U] * copySlopes_3;
                            float dxz_18 = dxz_15 + _S2087.weights_0[0U] * moments_6.w;
                            float _S2088 = copySlopes_3.x;
                            float _S2089 = copySlopes_3.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2087.weights_0[0U] * _S2087.weights_0[0U] * _S2086 * float3(max(moments_6.x - _S2088 * _S2088, 0.0f), max(moments_6.y - _S2089 * _S2089, 0.0f), moments_6.z - _S2088 * _S2089);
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
                            float3 _S2090 = _S2061;
                            if((_S2061[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_15 = _S2057 / _S2084[1U] + _S2087.offsets_0[1U];
                            float4 copySlopes_4 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S2085);
                            float4 moments_7 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S2085);
                            float4 slopes_20 = slopes_16 + _S2090[1U] * copySlopes_4;
                            float dxz_19 = dxz_15 + _S2090[1U] * moments_7.w;
                            float _S2091 = copySlopes_4.x;
                            float _S2092 = copySlopes_4.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2090[1U] * _S2090[1U] * _S2086 * float3(max(moments_7.x - _S2091 * _S2091, 0.0f), max(moments_7.y - _S2092 * _S2092, 0.0f), moments_7.z - _S2091 * _S2092);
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
                            float3 _S2093 = _S2061;
                            if((_S2061[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_16 = _S2057 / _S2084[1U] + _S2087.offsets_0[2U];
                            float4 copySlopes_5 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S2085);
                            float4 moments_8 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S2085);
                            float4 slopes_21 = slopes_16 + _S2093[2U] * copySlopes_5;
                            float dxz_20 = dxz_15 + _S2093[2U] * moments_8.w;
                            float _S2094 = copySlopes_5.x;
                            float _S2095 = copySlopes_5.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2093[2U] * _S2093[2U] * _S2086 * float3(max(moments_8.x - _S2094 * _S2094, 0.0f), max(moments_8.y - _S2095 * _S2095, 0.0f), moments_8.z - _S2094 * _S2095);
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
                float4 _S2096 = _S2059;
                if(_S2058 >= (_S2059[2U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_2 = _S2058 * 256.0f / _S2096[2U];
                float _S2097 = max(log2(texelsWide_2), 0.0f);
                float _S2098 = saturate(texelsWide_2 - 1.0f);
                OceanTiles_0 _S2099 = OceanTilesAt_0(_S2057, 2U, _S2096[2U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2062 = _S2099.weights_0;
                            if((_S2099.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_17 = _S2057 / _S2096[2U] + _S2099.offsets_0[0U];
                            float4 copySlopes_6 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S2097);
                            float4 moments_9 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S2097);
                            float4 slopes_22 = slopes_16 + _S2099.weights_0[0U] * copySlopes_6;
                            float dxz_21 = dxz_15 + _S2099.weights_0[0U] * moments_9.w;
                            float _S2100 = copySlopes_6.x;
                            float _S2101 = copySlopes_6.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2099.weights_0[0U] * _S2099.weights_0[0U] * _S2098 * float3(max(moments_9.x - _S2100 * _S2100, 0.0f), max(moments_9.y - _S2101 * _S2101, 0.0f), moments_9.z - _S2100 * _S2101);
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
                            float3 _S2102 = _S2062;
                            if((_S2062[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_18 = _S2057 / _S2096[2U] + _S2099.offsets_0[1U];
                            float4 copySlopes_7 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S2097);
                            float4 moments_10 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S2097);
                            float4 slopes_23 = slopes_16 + _S2102[1U] * copySlopes_7;
                            float dxz_22 = dxz_15 + _S2102[1U] * moments_10.w;
                            float _S2103 = copySlopes_7.x;
                            float _S2104 = copySlopes_7.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2102[1U] * _S2102[1U] * _S2098 * float3(max(moments_10.x - _S2103 * _S2103, 0.0f), max(moments_10.y - _S2104 * _S2104, 0.0f), moments_10.z - _S2103 * _S2104);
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
                            float3 _S2105 = _S2062;
                            if((_S2062[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_19 = _S2057 / _S2096[2U] + _S2099.offsets_0[2U];
                            float4 copySlopes_8 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S2097);
                            float4 moments_11 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S2097);
                            float4 slopes_24 = slopes_16 + _S2105[2U] * copySlopes_8;
                            float dxz_23 = dxz_15 + _S2105[2U] * moments_11.w;
                            float _S2106 = copySlopes_8.x;
                            float _S2107 = copySlopes_8.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2105[2U] * _S2105[2U] * _S2098 * float3(max(moments_11.x - _S2106 * _S2106, 0.0f), max(moments_11.y - _S2107 * _S2107, 0.0f), moments_11.z - _S2106 * _S2107);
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
                float4 _S2108 = _S2059;
                if(_S2058 >= (_S2059[3U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_3 = _S2058 * 256.0f / _S2108[3U];
                float _S2109 = max(log2(texelsWide_3), 0.0f);
                float _S2110 = saturate(texelsWide_3 - 1.0f);
                OceanTiles_0 _S2111 = OceanTilesAt_0(_S2057, 3U, _S2108[3U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2063 = _S2111.weights_0;
                            if((_S2111.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_20 = _S2057 / _S2108[3U] + _S2111.offsets_0[0U];
                            float4 copySlopes_9 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2109);
                            float4 moments_12 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2109);
                            float4 slopes_25 = slopes_16 + _S2111.weights_0[0U] * copySlopes_9;
                            float dxz_24 = dxz_15 + _S2111.weights_0[0U] * moments_12.w;
                            float _S2112 = copySlopes_9.x;
                            float _S2113 = copySlopes_9.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2111.weights_0[0U] * _S2111.weights_0[0U] * _S2110 * float3(max(moments_12.x - _S2112 * _S2112, 0.0f), max(moments_12.y - _S2113 * _S2113, 0.0f), moments_12.z - _S2112 * _S2113);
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
                            float3 _S2114 = _S2063;
                            if((_S2063[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_21 = _S2057 / _S2108[3U] + _S2111.offsets_0[1U];
                            float4 copySlopes_10 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2109);
                            float4 moments_13 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2109);
                            float4 slopes_26 = slopes_16 + _S2114[1U] * copySlopes_10;
                            float dxz_25 = dxz_15 + _S2114[1U] * moments_13.w;
                            float _S2115 = copySlopes_10.x;
                            float _S2116 = copySlopes_10.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2114[1U] * _S2114[1U] * _S2110 * float3(max(moments_13.x - _S2115 * _S2115, 0.0f), max(moments_13.y - _S2116 * _S2116, 0.0f), moments_13.z - _S2115 * _S2116);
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
                            float3 _S2117 = _S2063;
                            if((_S2063[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_22 = _S2057 / _S2108[3U] + _S2111.offsets_0[2U];
                            float4 copySlopes_11 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2109);
                            float4 moments_14 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2109);
                            float4 slopes_27 = slopes_16 + _S2117[2U] * copySlopes_11;
                            float dxz_26 = dxz_15 + _S2117[2U] * moments_14.w;
                            float _S2118 = copySlopes_11.x;
                            float _S2119 = copySlopes_11.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2117[2U] * _S2117[2U] * _S2110 * float3(max(moments_14.x - _S2118 * _S2118, 0.0f), max(moments_14.y - _S2119 * _S2119, 0.0f), moments_14.z - _S2118 * _S2119);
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
    smooth_1.normal_98 = OceanSurfaceNormal_0(slopes_16, dxz_15, _S2057, _S2066.y);
    return smooth_1;
}

float3 OceanWaterLight_1(Surface_0 surface_22, float3 view_63, float3 toLight_24, bool distant_0)
{
    float upDotL_1 = dot(surface_22.seaUp_0, toLight_24);
    uint _S2120 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S2121 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float3 seenNormal_0 = OceanSeenNormal_0(surface_22, view_63);
    bool _S2122;
    if(distant_0)
    {
        _S2122 = upDotL_1 > 0.0f;
    }
    else
    {
        _S2122 = false;
    }
    float3 into_4;
    float deviation_1;
    if(_S2122)
    {
        float seenUp_5;
        float3 seen_27 = OceanSeen_0(seenNormal_0, surface_22.seaUp_0, view_63, seenUp_5);
        float underL_1 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_1 * upDotL_1));
        float _S2123 = _S2121[int(0)].water_0.w;
        float3 along_9 = _S2123 / (underL_1 + seenUp_5) * (seenUp_5 * (0.746268630027771f * toLight_24 + (underL_1 - 0.746268630027771f * upDotL_1) * surface_22.seaUp_0) - underL_1 * seen_27);
        float3 along_10 = along_9 - dot(along_9, surface_22.seaUp_0) * surface_22.seaUp_0;
        OceanSmooth_0 _S2124 = OceanSmoothAt_0(_S2120, int(0), surface_22.seaPlace_0 + along_10.xz, max(max(2.0f * length(along_10), 0.5f * _S2123), surface_22.seaWide_0));
        float2 _S2125 = (toLight_24 - dot(_S2124.normal_98, toLight_24) * _S2124.normal_98).xz;
        float2 azimuth_0 = _S2125 / max(length(_S2125), 9.99999997475242708e-07f);
        float _S2126 = azimuth_0.x;
        float _S2127 = azimuth_0.y;
        float _S2128 = sqrt(max(_S2124.covariance_16.x * _S2126 * _S2126 + _S2124.covariance_16.y * _S2127 * _S2127 + 2.0f * _S2124.covariance_16.z * _S2126 * _S2127, 0.0f));
        into_4 = _S2124.normal_98;
        deviation_1 = _S2128;
    }
    else
    {
        into_4 = surface_22.seaUp_0;
        deviation_1 = 0.0f;
    }
    return surface_22.sea_3 * surface_22.diffuseColor_0 / 3.1415927410125732f * OceanWaterLit_0(_S2121[int(0)].waterPure_0.xyz, _S2121[int(0)].waterMany_0.xyz, seenNormal_0, into_4, view_63, toLight_24, deviation_1);
}

float3 OceanFoamLight_0(Surface_0 surface_23, float3 toLight_25, float nDotL_9)
{
    return surface_23.seaFoam_0 * (1.0f - surface_23.sea_3) * surface_23.diffuseColor_0 / 3.1415927410125732f * (saturate(dot(surface_23.seaUp_0, toLight_25)) - saturate(nDotL_9));
}

static float3 gShadingBeam_0 = (float3)0.0f;

static float3 gShadingFocused_0 = (float3)0.0f;

float3 EnvironmentSheenRadiance_0(int _S2129, float3 _S2130, float _S2131)
{
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S2129].samplerId_1], EnvironmentCoordinates_0(EnvironmentDirection_0(_S2130)), _S2131 * (gSetModelInstances_gEnvironment_0[_S2129].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}

float3 Shade_0(Surface_0 surface_24, float3 view_64, float3 position_112, float4 tracedBase_0, float4 tracedCoat_0)
{
    return (float3)0;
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

bool MaterialOcean_0(uint _S2171)
{
    bool _S2172;
    if(!Skipped_0(4096U))
    {
        _S2172 = (gSetMaterial_gMaterialData_0[_S2171].ocean_0) == 1U;
    }
    else
    {
        _S2172 = false;
    }
    return _S2172;
}

bool MaterialSeabed_0(uint _S2173)
{
    bool _S2174;
    if(!Skipped_0(4096U))
    {
        _S2174 = (gSetMaterial_gMaterialData_0[_S2173].ocean_0) == 2U;
    }
    else
    {
        _S2174 = false;
    }
    return _S2174;
}

bool Layer_0(uint _S2175, uint _S2176)
{
    return ((gSetMaterial_gMaterialData_0[_S2175].flags_0) & _S2176) != 0U;
}

float3 MultiscatterColor_0(uint _S2177, float4 _S2178)
{
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S2177].multiscatterColor_0.xyz;
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S2177].flags_0) & 2147483648U) != 0U)
    {
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S2177].multiscatterColorView_0, _S2178).xyz;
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
    float2 _S2179 = float2(1.0f, 0.0f);
    float3 _S2180 = float3(0.0f, 1.0f, 0.0f);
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
        v_10.normal_1 = pixel_15.normal_22;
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
        oceanUp_0 = _S2180;
        oceanWide_0 = 0.0f;
        oceanAnisotropy_0 = 0.0f;
        oceanAlong_0 = _S2179;
    }
    if(MaterialSeabed_0(input_0.materialId_2))
    {
        v_10.normal_1 = SeabedNormal_0(v_10.texCoord01_0.xy);
    }
    float4 _S2181 = gSetMaterial_gMaterialData_0[materialId_3].color_0;
    float4 color_21 = v_10.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        color_21.xyz = lerp(color_21.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].bubbleWater_0.xyz * _S2181.xyz, (float3)oceanBubbles_0);
    }
    float3 waterColor_0 = color_21.xyz;
    color_21.xyz = lerp(color_21.xyz, (float3)0.40000000596046448f, (float3)oceanFoam_0);
    float sea_5;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        sea_5 = (1.0f - oceanFoam_0) * Luminance_0(waterColor_0) / max(Luminance_0(color_21.xyz), 9.99999993922529029e-09f);
    }
    else
    {
        sea_5 = 0.0f;
    }
    float _S2182 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {
        color_21.xyz = color_21.xyz * GroundPattern_0(v_10.texCoord01_0.xy, _S2182, gSetMaterial_gMaterialData_0[materialId_3].groundPattern_0);
    }
    uint _S2183 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;
    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_19 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, v_10.texCoord01_0);
        if((sample_19.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {
            CutOutFragment_0();
        }
        color_21 = color_21 * sample_19;
    }
    bool unlit_0;
    if((_S2183 & 2U) != 0U)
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
        unlit_0 = (_S2183 & 64U) != 0U;
    }
    float3 normal_100;
    if(unlit_0)
    {
        normal_100 = float3(0.0f, 0.0f, 1.0f);
    }
    else
    {
        normal_100 = normalize(v_10.normal_1);
    }
    float3 geometryNormal_20 = faceSign_2 * normal_100;
    bool _S2184;
    if(!unlit_0)
    {
        _S2184 = (_S2183 & 4U) != 0U;
    }
    else
    {
        _S2184 = false;
    }
    if(_S2184)
    {
        normal_100 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_100, v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
    }
    else
    {
        normal_100 = geometryNormal_20;
    }
    float4 _S2185 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;
    float3 emissive_2;
    if((_S2183 & 8U) != 0U)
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
        if((_S2183 & 64U) != 0U)
        {
            unlitEmissive_0 = (float3)0.0f;
        }
        else
        {
            unlitEmissive_0 = emissive_2;
        }
        float3 value_6;
        bool _S2186 = DebugSurfaceValue_0(debugView_5, color_21.xyz, normal_100, geometryNormal_20, 1.0f, 0.0f, 1.0f, input_0.materialId_2, v_10.texCoord01_0.xy, value_6);
        if(_S2186)
        {
            return float4(value_6, color_21.w);
        }
        if(debugView_5 != 0U)
        {
            if(debugView_5 == 11U)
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
    float roughness_36;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        roughness_36 = lerp(oceanRoughness_0, 1.0f, oceanFoam_0);
    }
    else
    {
        roughness_36 = gSetMaterial_gMaterialData_0[materialId_3].roughness_0;
    }
    float metallic_8;
    if((_S2183 & 32U) != 0U)
    {
        float2 sample_20 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].metallicRoughnessView_0, v_10.texCoord01_0).xy;
        float roughness_37 = roughness_36 * sample_20.x;
        metallic_8 = metallic_7 * sample_20.y;
        roughness_36 = roughness_37;
    }
    else
    {
        metallic_8 = metallic_7;
    }
    float occlusion_2;
    if((_S2183 & 16U) != 0U)
    {
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, v_10.texCoord01_0).x, _S2185.w);
    }
    else
    {
        occlusion_2 = 1.0f;
    }
    float _S2187 = 1.0f - oceanFoam_0;
    float specular_9 = gSetMaterial_gMaterialData_0[materialId_3].specular_0 * _S2187;
    float specular_10;
    if((_S2183 & 128U) != 0U)
    {
        specular_10 = specular_9 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, v_10.texCoord01_0).x;
    }
    else
    {
        specular_10 = specular_9;
    }
    float4 _S2188 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;
    float4 specularColor_3 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);
    float4 specularColor_4;
    if((_S2183 & 256U) != 0U)
    {
        specularColor_4 = specularColor_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularColorView_0, v_10.texCoord01_0);
    }
    else
    {
        specularColor_4 = specularColor_3;
    }
    Surface_0 surface_25;
    surface_25.occlusion_1 = occlusion_2;
    surface_25.normal_29 = normal_100;
    surface_25.geometryNormal_7 = geometryNormal_20;
    surface_25.sea_3 = sea_5;
    surface_25.seaUp_0 = oceanUp_0;
    surface_25.seaPlace_0 = v_10.texCoord01_0.xy;
    surface_25.seaWide_0 = oceanWide_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        oceanBubbles_0 = 0.80000001192092896f;
    }
    else
    {
        oceanBubbles_0 = 0.0f;
    }
    surface_25.seaFoam_0 = oceanBubbles_0;
    surface_25.clearcoat_1 = 0.0f;
    surface_25.clearcoatRoughness_0 = 0.0f;
    surface_25.clearcoatNormal_0 = geometryNormal_20;
    if(Layer_0(input_0.materialId_2, 1024U))
    {
        float4 _S2189 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;
        surface_25.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S2183 & 2048U) != 0U)
        {
            surface_25.clearcoat_1 = surface_25.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, v_10.texCoord01_0).x;
        }
        surface_25.clearcoatRoughness_0 = _S2189.y;
        if((_S2183 & 4096U) != 0U)
        {
            surface_25.clearcoatRoughness_0 = surface_25.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, v_10.texCoord01_0).x;
        }
        if((_S2183 & 8192U) != 0U)
        {
            surface_25.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S2189.z, normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
        }
    }
    float3 _S2190 = (float3)0.0f;
    surface_25.sheenColor_0 = _S2190;
    surface_25.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {
        float4 _S2191 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;
        surface_25.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S2183 & 32768U) != 0U)
        {
            surface_25.sheenColor_0 = surface_25.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, v_10.texCoord01_0).xyz;
        }
        surface_25.sheenRoughness_0 = _S2191.w;
        if((_S2183 & 65536U) != 0U)
        {
            surface_25.sheenRoughness_0 = surface_25.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, v_10.texCoord01_0).x;
        }
    }
    float outsideIor_2 = SurroundingIor_0(v_10.position_0);
    if((_S2183 & 512U) != 0U)
    {
        surface_25.f0_4 = specularColor_4.xyz;
        surface_25.f90_3 = 1.0f;
        surface_25.diffuseColor_0 = color_21.xyz;
        surface_25.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[materialId_3].roughness_0 * specularColor_4.w);
    }
    else
    {
        float3 _S2192 = (float3)metallic_8;
        surface_25.f0_4 = lerp(DielectricFresnel0_0(_S2188.w, outsideIor_2, specularColor_4.xyz, specular_10), color_21.xyz, _S2192);
        surface_25.f90_3 = lerp(specular_10, 1.0f, metallic_8);
        surface_25.diffuseColor_0 = lerp(color_21.xyz, _S2190, _S2192);
        surface_25.roughness_11 = roughness_36;
    }
    uint viewId_8 = gShadingViewId_0;
    float3 view_65 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - v_10.position_0);
    surface_25.transmitted_0 = _S2190;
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
        float4 _S2193 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S2183 & 262144U) != 0U)
        {
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionSpread_0 = transmission_3;
        }
        float transmissionThickness_1 = _S2193.y;
        if((_S2183 & 524288U) != 0U)
        {
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionIor_0 = transmissionThickness_1;
        }
        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S2188.w;
        float _S2194 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S2193.w;
        surface_25.diffuseColor_0 = surface_25.diffuseColor_0 * (1.0f - transmissionSpread_0);
        float _S2195 = transmissionSpread_0;
        transmissionSpread_0 = _S2194;
        transmissionIor_0 = transmissionIor_1;
        transmission_2 = _S2195;
        transmissionThickness_0 = transmissionThickness_2;
    }
    else
    {
        transmissionSpread_0 = 0.0f;
        transmissionIor_0 = 1.0f;
        transmission_2 = 0.0f;
        transmissionThickness_0 = 0.0f;
    }
    surface_25.anisotropy_2 = 0.0f;
    surface_25.anisotropyT_0 = _S2190;
    surface_25.anisotropyB_0 = _S2190;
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
        float4 _S2196 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;
        float strength_6 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;
        float2 direction_46;
        if((_S2183 & 2097152U) != 0U)
        {
            TextureView_0 _S2197 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);
            frameView_0 = _S2197;
            float3 sample_21 = SampleView_0(_S2197, ViewTexCoord_0(_S2197, v_10.texCoord01_0)).xyz;
            float strength_7 = strength_6 * sample_21.z;
            direction_46 = sample_21.xy * 2.0f - 1.0f;
            thickness_7 = strength_7;
        }
        else
        {
            direction_46 = _S2179;
            thickness_7 = strength_6;
        }
        float _S2198 = _S2196.y;
        float _S2199 = direction_46.x;
        float _S2200 = _S2196.z;
        float _S2201 = direction_46.y;
        float3x3 frame_4 = SurfaceFrame_0(normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, frameView_0, faceSign_2);
        float3 t_18 = (_S2198 * _S2199 - _S2200 * _S2201) * frame_4[int(0)] - (_S2200 * _S2199 + _S2198 * _S2201) * frame_4[int(1)];
        float3 t_19 = t_18 - normal_100 * dot(normal_100, t_18);
        if((dot(t_19, t_19)) > 9.99999993922529029e-09f)
        {
            surface_25.anisotropy_2 = saturate(thickness_7);
            float3 _S2202 = normalize(t_19);
            surface_25.anisotropyT_0 = _S2202;
            surface_25.anisotropyB_0 = cross(normal_100, _S2202);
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
        float3 t_21 = t_20 - normal_100 * dot(normal_100, t_20);
        if((dot(t_21, t_21)) > 9.99999993922529029e-09f)
        {
            surface_25.anisotropy_2 = oceanAnisotropy_0 * _S2187;
            float3 _S2203 = normalize(t_21);
            surface_25.anisotropyT_0 = _S2203;
            surface_25.anisotropyB_0 = cross(normal_100, _S2203);
        }
    }
    surface_25.iridescence_1 = 0.0f;
    surface_25.iridescenceFresnel_0 = _S2190;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {
        float4 _S2204 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;
        surface_25.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S2183 & 8388608U) != 0U)
        {
            surface_25.iridescence_1 = surface_25.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, v_10.texCoord01_0).x;
        }
        float _S2205 = _S2204.w;
        if((_S2183 & 16777216U) != 0U)
        {
            thickness_7 = lerp(_S2204.z, _S2205, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, v_10.texCoord01_0).x);
        }
        else
        {
            thickness_7 = _S2205;
        }
        surface_25.iridescenceFresnel_0 = IridescenceFresnel_0(outsideIor_2, _S2204.y, max(dot(normal_100, view_65), 9.9999997473787516e-05f), thickness_7, surface_25.f0_4);
    }
    surface_25.diffuseTransmission_1 = 0.0f;
    surface_25.diffuseTransmissionColor_0 = _S2190;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {
        float4 _S2206 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;
        surface_25.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S2183 & 67108864U) != 0U)
        {
            surface_25.diffuseTransmission_1 = surface_25.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, v_10.texCoord01_0).x;
        }
        surface_25.diffuseTransmissionColor_0 = _S2206.xyz;
        if((_S2183 & 134217728U) != 0U)
        {
            surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, v_10.texCoord01_0).xyz;
        }
    }
    float3 _S2207 = (float3)1.0f;
    if((surface_25.diffuseTransmission_1) > 0.0f)
    {
        float4 _S2208 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float thickness_8 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S2183 & 524288U) != 0U)
        {
            thickness_7 = thickness_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            thickness_7 = thickness_8;
        }
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S2208.z, thickness_7 * input_0.modelScale_0);
    }
    else
    {
        unlitEmissive_0 = _S2207;
    }
    surface_25.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_25.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S2183 & 536870912U) != 0U)
        {
            surface_25.retroreflection_1 = surface_25.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, v_10.texCoord01_0).x;
        }
    }
    float3 value_7;
    bool _S2209 = DebugSurfaceValue_0(debugView_5, color_21.xyz, normal_100, geometryNormal_20, surface_25.roughness_11, metallic_8, occlusion_2, input_0.materialId_2, v_10.texCoord01_0.xy, value_7);
    if(_S2209)
    {
        return float4(value_7, color_21.w);
    }
    float3 scattered_1 = _S2190;
    if(Layer_0(input_0.materialId_2, 1073741824U))
    {
        unlit_0 = (surface_25.diffuseTransmission_1) > 0.0f;
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        float3 _S2210 = MultiscatterColor_0(input_0.materialId_2, v_10.texCoord01_0);
        if(scatterPass_0)
        {
            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, v_10.position_0);
            if(measured_0 >= 0.0f)
            {
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);
            }
            float3 _S2211 = ScatterLight_0(surface_25, view_65, v_10.position_0, _S2210, unlitEmissive_0);
            return float4(_S2211, float(input_0.materialId_2 + 1U));
        }
        bool _S2212 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);
        if(!_S2212)
        {
            float3 _S2213 = ScatterLight_0(surface_25, view_65, v_10.position_0, _S2210, unlitEmissive_0);
            scattered_1 = _S2213;
        }
        scattered_1 = scattered_1 * ((1.0f - metallic_8) * (1.0f - surface_25.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_25, view_65)));
        unlitEmissive_0 = _S2190;
    }
    else
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
    }
    float _S2214 = 1.0f - metallic_8;
    surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S2214 * (1.0f - transmission_2));
    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_25, view_65));
    if(debugView_5 == 11U)
    {
        return float4(emissive_3, color_21.w);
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
        surface_25.roughness_11 = oceanRoughness_0;
        if((surface_25.anisotropy_2) > 0.0f)
        {
            surface_25.anisotropy_2 = oceanAnisotropy_0;
        }
        float3 below_10 = ShadeSeaBelow_0(surface_25, view_65, v_10.position_0, oceanFoam_0);
        if(debugView_5 != 0U)
        {
            oceanUp_0 = below_10;
        }
        else
        {
            oceanUp_0 = below_10 + emissive_3;
        }
        return float4(oceanUp_0, color_21.w);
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
        bool _S2215 = FragmentHelper_0();
        unlit_0 = !_S2215;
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
            directions_1[rayIt_3] = _S2190;
            rayIt_3 = rayIt_3 + 1U;
        }
        float  shares_6[int(2)];
        SharpReflections_0(surface_25, view_65, directions_1[0U], shares_6[int(0)], directions_1[1U], shares_6[int(1)]);
        bool  tracing_0[int(5)];
        tracing_0[0U] = (shares_6[int(0)]) > 0.0f;
        tracing_0[1U] = (shares_6[int(1)]) > 0.0f;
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
            uint _S2216 = 2U + channel_1;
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
                bool _S2217 = TransmittedTraced_0(normal_100, view_65, v_10.position_0, surface_25.roughness_11, oceanUp_0[channel_1], transmissionThickness_0, viewId_8, channel_1, directions_1[_S2216]);
                _S2184 = _S2217;
            }
            else
            {
                _S2184 = false;
            }
            tracing_0[_S2216] = _S2184;
            channel_1 = channel_1 + 1U;
        }
        TracedFragmentRays_0(v_10.position_0, geometryNormal_20, directions_1, tracing_0, TransmissionSolid_0(transmissionThickness_0), gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, traced_6);
        if(transmission_2 > 0.0f)
        {
            GlassLight_0(surface_25.roughness_11, dispersion_1, traced_6);
        }
    }
    if(transmission_2 > 0.0f)
    {
        float3 light_60;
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
            float3 channelLight_0 = TransmittedLight_0(normal_100, view_65, v_10.position_0, surface_25.roughness_11, oceanUp_0[channel_1], transmissionThickness_0, gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, viewId_8, traced_6[2U + channel_1]);
            if(dispersion_1)
            {
                light_60[channel_1] = channelLight_0[channel_1];
            }
            else
            {
                light_60 = channelLight_0;
            }
            channel_1 = channel_1 + 1U;
        }
        surface_25.transmitted_0 = transmission_2 * _S2214 * color_21.xyz * light_60;
    }
    float3 shaded_0 = Shade_0(surface_25, view_65, v_10.position_0, traced_6[0U], traced_6[1U]);
    if(debugView_5 != 0U)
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

uint Pad(uint x)
{
    x ^= x << 1; x ^= x >> 3; x += 1u;
    x ^= x << 2; x ^= x >> 4; x += 7920u;
    x ^= x << 3; x ^= x >> 5; x += 15839u;
    x ^= x << 4; x ^= x >> 6; x += 23758u;
    x ^= x << 5; x ^= x >> 7; x += 31677u;
    x ^= x << 6; x ^= x >> 8; x += 39596u;
    x ^= x << 7; x ^= x >> 9; x += 47515u;
    x ^= x << 8; x ^= x >> 10; x += 55434u;
    x ^= x << 9; x ^= x >> 11; x += 63353u;
    x ^= x << 10; x ^= x >> 12; x += 71272u;
    x ^= x << 11; x ^= x >> 13; x += 79191u;
    x ^= x << 12; x ^= x >> 14; x += 87110u;
    x ^= x << 13; x ^= x >> 15; x += 95029u;
    x ^= x << 1; x ^= x >> 16; x += 102948u;
    x ^= x << 2; x ^= x >> 17; x += 110867u;
    x ^= x << 3; x ^= x >> 18; x += 118786u;
    x ^= x << 4; x ^= x >> 19; x += 126705u;
    x ^= x << 5; x ^= x >> 3; x += 134624u;
    x ^= x << 6; x ^= x >> 4; x += 142543u;
    x ^= x << 7; x ^= x >> 5; x += 150462u;
    x ^= x << 8; x ^= x >> 6; x += 158381u;
    x ^= x << 9; x ^= x >> 7; x += 166300u;
    x ^= x << 10; x ^= x >> 8; x += 174219u;
    x ^= x << 11; x ^= x >> 9; x += 182138u;
    x ^= x << 12; x ^= x >> 10; x += 190057u;
    x ^= x << 13; x ^= x >> 11; x += 197976u;
    x ^= x << 1; x ^= x >> 12; x += 205895u;
    x ^= x << 2; x ^= x >> 13; x += 213814u;
    x ^= x << 3; x ^= x >> 14; x += 221733u;
    x ^= x << 4; x ^= x >> 15; x += 229652u;
    x ^= x << 5; x ^= x >> 16; x += 237571u;
    x ^= x << 6; x ^= x >> 17; x += 245490u;
    x ^= x << 7; x ^= x >> 18; x += 253409u;
    x ^= x << 8; x ^= x >> 19; x += 261328u;
    x ^= x << 9; x ^= x >> 3; x += 269247u;
    x ^= x << 10; x ^= x >> 4; x += 277166u;
    x ^= x << 11; x ^= x >> 5; x += 285085u;
    x ^= x << 12; x ^= x >> 6; x += 293004u;
    x ^= x << 13; x ^= x >> 7; x += 300923u;
    x ^= x << 1; x ^= x >> 8; x += 308842u;
    x ^= x << 2; x ^= x >> 9; x += 316761u;
    x ^= x << 3; x ^= x >> 10; x += 324680u;
    x ^= x << 4; x ^= x >> 11; x += 332599u;
    x ^= x << 5; x ^= x >> 12; x += 340518u;
    x ^= x << 6; x ^= x >> 13; x += 348437u;
    x ^= x << 7; x ^= x >> 14; x += 356356u;
    x ^= x << 8; x ^= x >> 15; x += 364275u;
    x ^= x << 9; x ^= x >> 16; x += 372194u;
    x ^= x << 10; x ^= x >> 17; x += 380113u;
    x ^= x << 11; x ^= x >> 18; x += 388032u;
    x ^= x << 12; x ^= x >> 19; x += 395951u;
    x ^= x << 13; x ^= x >> 3; x += 403870u;
    x ^= x << 1; x ^= x >> 4; x += 411789u;
    x ^= x << 2; x ^= x >> 5; x += 419708u;
    x ^= x << 3; x ^= x >> 6; x += 427627u;
    x ^= x << 4; x ^= x >> 7; x += 435546u;
    x ^= x << 5; x ^= x >> 8; x += 443465u;
    x ^= x << 6; x ^= x >> 9; x += 451384u;
    x ^= x << 7; x ^= x >> 10; x += 459303u;
    x ^= x << 8; x ^= x >> 11; x += 467222u;
    x ^= x << 9; x ^= x >> 12; x += 475141u;
    x ^= x << 10; x ^= x >> 13; x += 483060u;
    x ^= x << 11; x ^= x >> 14; x += 490979u;
    x ^= x << 12; x ^= x >> 15; x += 498898u;
    x ^= x << 13; x ^= x >> 16; x += 506817u;
    x ^= x << 1; x ^= x >> 17; x += 514736u;
    x ^= x << 2; x ^= x >> 18; x += 522655u;
    x ^= x << 3; x ^= x >> 19; x += 530574u;
    x ^= x << 4; x ^= x >> 3; x += 538493u;
    x ^= x << 5; x ^= x >> 4; x += 546412u;
    x ^= x << 6; x ^= x >> 5; x += 554331u;
    x ^= x << 7; x ^= x >> 6; x += 562250u;
    x ^= x << 8; x ^= x >> 7; x += 570169u;
    x ^= x << 9; x ^= x >> 8; x += 578088u;
    x ^= x << 10; x ^= x >> 9; x += 586007u;
    x ^= x << 11; x ^= x >> 10; x += 593926u;
    x ^= x << 12; x ^= x >> 11; x += 601845u;
    x ^= x << 13; x ^= x >> 12; x += 609764u;
    x ^= x << 1; x ^= x >> 13; x += 617683u;
    x ^= x << 2; x ^= x >> 14; x += 625602u;
    x ^= x << 3; x ^= x >> 15; x += 633521u;
    x ^= x << 4; x ^= x >> 16; x += 641440u;
    x ^= x << 5; x ^= x >> 17; x += 649359u;
    x ^= x << 6; x ^= x >> 18; x += 657278u;
    x ^= x << 7; x ^= x >> 19; x += 665197u;
    x ^= x << 8; x ^= x >> 3; x += 673116u;
    x ^= x << 9; x ^= x >> 4; x += 681035u;
    x ^= x << 10; x ^= x >> 5; x += 688954u;
    x ^= x << 11; x ^= x >> 6; x += 696873u;
    x ^= x << 12; x ^= x >> 7; x += 704792u;
    x ^= x << 13; x ^= x >> 8; x += 712711u;
    x ^= x << 1; x ^= x >> 9; x += 720630u;
    x ^= x << 2; x ^= x >> 10; x += 728549u;
    x ^= x << 3; x ^= x >> 11; x += 736468u;
    x ^= x << 4; x ^= x >> 12; x += 744387u;
    x ^= x << 5; x ^= x >> 13; x += 752306u;
    x ^= x << 6; x ^= x >> 14; x += 760225u;
    x ^= x << 7; x ^= x >> 15; x += 768144u;
    x ^= x << 8; x ^= x >> 16; x += 776063u;
    x ^= x << 9; x ^= x >> 17; x += 783982u;
    x ^= x << 10; x ^= x >> 18; x += 791901u;
    x ^= x << 11; x ^= x >> 19; x += 799820u;
    x ^= x << 12; x ^= x >> 3; x += 807739u;
    x ^= x << 13; x ^= x >> 4; x += 815658u;
    x ^= x << 1; x ^= x >> 5; x += 823577u;
    x ^= x << 2; x ^= x >> 6; x += 831496u;
    x ^= x << 3; x ^= x >> 7; x += 839415u;
    x ^= x << 4; x ^= x >> 8; x += 847334u;
    x ^= x << 5; x ^= x >> 9; x += 855253u;
    x ^= x << 6; x ^= x >> 10; x += 863172u;
    x ^= x << 7; x ^= x >> 11; x += 871091u;
    x ^= x << 8; x ^= x >> 12; x += 879010u;
    x ^= x << 9; x ^= x >> 13; x += 886929u;
    x ^= x << 10; x ^= x >> 14; x += 894848u;
    x ^= x << 11; x ^= x >> 15; x += 902767u;
    x ^= x << 12; x ^= x >> 16; x += 910686u;
    x ^= x << 13; x ^= x >> 17; x += 918605u;
    x ^= x << 1; x ^= x >> 18; x += 926524u;
    x ^= x << 2; x ^= x >> 19; x += 934443u;
    x ^= x << 3; x ^= x >> 3; x += 942362u;
    x ^= x << 4; x ^= x >> 4; x += 950281u;
    x ^= x << 5; x ^= x >> 5; x += 958200u;
    x ^= x << 6; x ^= x >> 6; x += 966119u;
    x ^= x << 7; x ^= x >> 7; x += 974038u;
    x ^= x << 8; x ^= x >> 8; x += 981957u;
    x ^= x << 9; x ^= x >> 9; x += 989876u;
    x ^= x << 10; x ^= x >> 10; x += 997795u;
    x ^= x << 11; x ^= x >> 11; x += 1005714u;
    x ^= x << 12; x ^= x >> 12; x += 1013633u;
    x ^= x << 13; x ^= x >> 13; x += 1021552u;
    x ^= x << 1; x ^= x >> 14; x += 1029471u;
    x ^= x << 2; x ^= x >> 15; x += 1037390u;
    x ^= x << 3; x ^= x >> 16; x += 1045309u;
    x ^= x << 4; x ^= x >> 17; x += 1053228u;
    x ^= x << 5; x ^= x >> 18; x += 1061147u;
    x ^= x << 6; x ^= x >> 19; x += 1069066u;
    x ^= x << 7; x ^= x >> 3; x += 1076985u;
    x ^= x << 8; x ^= x >> 4; x += 1084904u;
    x ^= x << 9; x ^= x >> 5; x += 1092823u;
    x ^= x << 10; x ^= x >> 6; x += 1100742u;
    x ^= x << 11; x ^= x >> 7; x += 1108661u;
    x ^= x << 12; x ^= x >> 8; x += 1116580u;
    x ^= x << 13; x ^= x >> 9; x += 1124499u;
    x ^= x << 1; x ^= x >> 10; x += 1132418u;
    x ^= x << 2; x ^= x >> 11; x += 1140337u;
    x ^= x << 3; x ^= x >> 12; x += 1148256u;
    x ^= x << 4; x ^= x >> 13; x += 1156175u;
    x ^= x << 5; x ^= x >> 14; x += 1164094u;
    x ^= x << 6; x ^= x >> 15; x += 1172013u;
    x ^= x << 7; x ^= x >> 16; x += 1179932u;
    x ^= x << 8; x ^= x >> 17; x += 1187851u;
    x ^= x << 9; x ^= x >> 18; x += 1195770u;
    x ^= x << 10; x ^= x >> 19; x += 1203689u;
    x ^= x << 11; x ^= x >> 3; x += 1211608u;
    x ^= x << 12; x ^= x >> 4; x += 1219527u;
    x ^= x << 13; x ^= x >> 5; x += 1227446u;
    x ^= x << 1; x ^= x >> 6; x += 1235365u;
    x ^= x << 2; x ^= x >> 7; x += 1243284u;
    x ^= x << 3; x ^= x >> 8; x += 1251203u;
    x ^= x << 4; x ^= x >> 9; x += 1259122u;
    x ^= x << 5; x ^= x >> 10; x += 1267041u;
    x ^= x << 6; x ^= x >> 11; x += 1274960u;
    x ^= x << 7; x ^= x >> 12; x += 1282879u;
    x ^= x << 8; x ^= x >> 13; x += 1290798u;
    x ^= x << 9; x ^= x >> 14; x += 1298717u;
    x ^= x << 10; x ^= x >> 15; x += 1306636u;
    x ^= x << 11; x ^= x >> 16; x += 1314555u;
    x ^= x << 12; x ^= x >> 17; x += 1322474u;
    x ^= x << 13; x ^= x >> 18; x += 1330393u;
    x ^= x << 1; x ^= x >> 19; x += 1338312u;
    x ^= x << 2; x ^= x >> 3; x += 1346231u;
    x ^= x << 3; x ^= x >> 4; x += 1354150u;
    x ^= x << 4; x ^= x >> 5; x += 1362069u;
    x ^= x << 5; x ^= x >> 6; x += 1369988u;
    x ^= x << 6; x ^= x >> 7; x += 1377907u;
    x ^= x << 7; x ^= x >> 8; x += 1385826u;
    x ^= x << 8; x ^= x >> 9; x += 1393745u;
    x ^= x << 9; x ^= x >> 10; x += 1401664u;
    x ^= x << 10; x ^= x >> 11; x += 1409583u;
    x ^= x << 11; x ^= x >> 12; x += 1417502u;
    x ^= x << 12; x ^= x >> 13; x += 1425421u;
    x ^= x << 13; x ^= x >> 14; x += 1433340u;
    x ^= x << 1; x ^= x >> 15; x += 1441259u;
    x ^= x << 2; x ^= x >> 16; x += 1449178u;
    x ^= x << 3; x ^= x >> 17; x += 1457097u;
    x ^= x << 4; x ^= x >> 18; x += 1465016u;
    x ^= x << 5; x ^= x >> 19; x += 1472935u;
    x ^= x << 6; x ^= x >> 3; x += 1480854u;
    x ^= x << 7; x ^= x >> 4; x += 1488773u;
    x ^= x << 8; x ^= x >> 5; x += 1496692u;
    x ^= x << 9; x ^= x >> 6; x += 1504611u;
    x ^= x << 10; x ^= x >> 7; x += 1512530u;
    x ^= x << 11; x ^= x >> 8; x += 1520449u;
    x ^= x << 12; x ^= x >> 9; x += 1528368u;
    x ^= x << 13; x ^= x >> 10; x += 1536287u;
    x ^= x << 1; x ^= x >> 11; x += 1544206u;
    x ^= x << 2; x ^= x >> 12; x += 1552125u;
    x ^= x << 3; x ^= x >> 13; x += 1560044u;
    x ^= x << 4; x ^= x >> 14; x += 1567963u;
    x ^= x << 5; x ^= x >> 15; x += 1575882u;
    x ^= x << 6; x ^= x >> 16; x += 1583801u;
    x ^= x << 7; x ^= x >> 17; x += 1591720u;
    x ^= x << 8; x ^= x >> 18; x += 1599639u;
    x ^= x << 9; x ^= x >> 19; x += 1607558u;
    x ^= x << 10; x ^= x >> 3; x += 1615477u;
    x ^= x << 11; x ^= x >> 4; x += 1623396u;
    x ^= x << 12; x ^= x >> 5; x += 1631315u;
    x ^= x << 13; x ^= x >> 6; x += 1639234u;
    x ^= x << 1; x ^= x >> 7; x += 1647153u;
    x ^= x << 2; x ^= x >> 8; x += 1655072u;
    x ^= x << 3; x ^= x >> 9; x += 1662991u;
    x ^= x << 4; x ^= x >> 10; x += 1670910u;
    x ^= x << 5; x ^= x >> 11; x += 1678829u;
    x ^= x << 6; x ^= x >> 12; x += 1686748u;
    x ^= x << 7; x ^= x >> 13; x += 1694667u;
    x ^= x << 8; x ^= x >> 14; x += 1702586u;
    x ^= x << 9; x ^= x >> 15; x += 1710505u;
    x ^= x << 10; x ^= x >> 16; x += 1718424u;
    x ^= x << 11; x ^= x >> 17; x += 1726343u;
    x ^= x << 12; x ^= x >> 18; x += 1734262u;
    x ^= x << 13; x ^= x >> 19; x += 1742181u;
    x ^= x << 1; x ^= x >> 3; x += 1750100u;
    x ^= x << 2; x ^= x >> 4; x += 1758019u;
    x ^= x << 3; x ^= x >> 5; x += 1765938u;
    x ^= x << 4; x ^= x >> 6; x += 1773857u;
    x ^= x << 5; x ^= x >> 7; x += 1781776u;
    x ^= x << 6; x ^= x >> 8; x += 1789695u;
    x ^= x << 7; x ^= x >> 9; x += 1797614u;
    x ^= x << 8; x ^= x >> 10; x += 1805533u;
    x ^= x << 9; x ^= x >> 11; x += 1813452u;
    x ^= x << 10; x ^= x >> 12; x += 1821371u;
    x ^= x << 11; x ^= x >> 13; x += 1829290u;
    x ^= x << 12; x ^= x >> 14; x += 1837209u;
    x ^= x << 13; x ^= x >> 15; x += 1845128u;
    x ^= x << 1; x ^= x >> 16; x += 1853047u;
    x ^= x << 2; x ^= x >> 17; x += 1860966u;
    x ^= x << 3; x ^= x >> 18; x += 1868885u;
    x ^= x << 4; x ^= x >> 19; x += 1876804u;
    x ^= x << 5; x ^= x >> 3; x += 1884723u;
    x ^= x << 6; x ^= x >> 4; x += 1892642u;
    x ^= x << 7; x ^= x >> 5; x += 1900561u;
    x ^= x << 8; x ^= x >> 6; x += 1908480u;
    x ^= x << 9; x ^= x >> 7; x += 1916399u;
    x ^= x << 10; x ^= x >> 8; x += 1924318u;
    x ^= x << 11; x ^= x >> 9; x += 1932237u;
    x ^= x << 12; x ^= x >> 10; x += 1940156u;
    x ^= x << 13; x ^= x >> 11; x += 1948075u;
    x ^= x << 1; x ^= x >> 12; x += 1955994u;
    x ^= x << 2; x ^= x >> 13; x += 1963913u;
    x ^= x << 3; x ^= x >> 14; x += 1971832u;
    x ^= x << 4; x ^= x >> 15; x += 1979751u;
    x ^= x << 5; x ^= x >> 16; x += 1987670u;
    x ^= x << 6; x ^= x >> 17; x += 1995589u;
    x ^= x << 7; x ^= x >> 18; x += 2003508u;
    x ^= x << 8; x ^= x >> 19; x += 2011427u;
    x ^= x << 9; x ^= x >> 3; x += 2019346u;
    x ^= x << 10; x ^= x >> 4; x += 2027265u;
    x ^= x << 11; x ^= x >> 5; x += 2035184u;
    x ^= x << 12; x ^= x >> 6; x += 2043103u;
    x ^= x << 13; x ^= x >> 7; x += 2051022u;
    x ^= x << 1; x ^= x >> 8; x += 2058941u;
    x ^= x << 2; x ^= x >> 9; x += 2066860u;
    x ^= x << 3; x ^= x >> 10; x += 2074779u;
    x ^= x << 4; x ^= x >> 11; x += 2082698u;
    x ^= x << 5; x ^= x >> 12; x += 2090617u;
    x ^= x << 6; x ^= x >> 13; x += 2098536u;
    x ^= x << 7; x ^= x >> 14; x += 2106455u;
    x ^= x << 8; x ^= x >> 15; x += 2114374u;
    x ^= x << 9; x ^= x >> 16; x += 2122293u;
    x ^= x << 10; x ^= x >> 17; x += 2130212u;
    x ^= x << 11; x ^= x >> 18; x += 2138131u;
    x ^= x << 12; x ^= x >> 19; x += 2146050u;
    x ^= x << 13; x ^= x >> 3; x += 2153969u;
    x ^= x << 1; x ^= x >> 4; x += 2161888u;
    x ^= x << 2; x ^= x >> 5; x += 2169807u;
    x ^= x << 3; x ^= x >> 6; x += 2177726u;
    x ^= x << 4; x ^= x >> 7; x += 2185645u;
    x ^= x << 5; x ^= x >> 8; x += 2193564u;
    x ^= x << 6; x ^= x >> 9; x += 2201483u;
    x ^= x << 7; x ^= x >> 10; x += 2209402u;
    x ^= x << 8; x ^= x >> 11; x += 2217321u;
    x ^= x << 9; x ^= x >> 12; x += 2225240u;
    x ^= x << 10; x ^= x >> 13; x += 2233159u;
    x ^= x << 11; x ^= x >> 14; x += 2241078u;
    x ^= x << 12; x ^= x >> 15; x += 2248997u;
    x ^= x << 13; x ^= x >> 16; x += 2256916u;
    x ^= x << 1; x ^= x >> 17; x += 2264835u;
    x ^= x << 2; x ^= x >> 18; x += 2272754u;
    x ^= x << 3; x ^= x >> 19; x += 2280673u;
    x ^= x << 4; x ^= x >> 3; x += 2288592u;
    x ^= x << 5; x ^= x >> 4; x += 2296511u;
    x ^= x << 6; x ^= x >> 5; x += 2304430u;
    x ^= x << 7; x ^= x >> 6; x += 2312349u;
    x ^= x << 8; x ^= x >> 7; x += 2320268u;
    x ^= x << 9; x ^= x >> 8; x += 2328187u;
    x ^= x << 10; x ^= x >> 9; x += 2336106u;
    x ^= x << 11; x ^= x >> 10; x += 2344025u;
    x ^= x << 12; x ^= x >> 11; x += 2351944u;
    x ^= x << 13; x ^= x >> 12; x += 2359863u;
    x ^= x << 1; x ^= x >> 13; x += 2367782u;
    x ^= x << 2; x ^= x >> 14; x += 2375701u;
    x ^= x << 3; x ^= x >> 15; x += 2383620u;
    x ^= x << 4; x ^= x >> 16; x += 2391539u;
    x ^= x << 5; x ^= x >> 17; x += 2399458u;
    x ^= x << 6; x ^= x >> 18; x += 2407377u;
    x ^= x << 7; x ^= x >> 19; x += 2415296u;
    x ^= x << 8; x ^= x >> 3; x += 2423215u;
    x ^= x << 9; x ^= x >> 4; x += 2431134u;
    x ^= x << 10; x ^= x >> 5; x += 2439053u;
    x ^= x << 11; x ^= x >> 6; x += 2446972u;
    x ^= x << 12; x ^= x >> 7; x += 2454891u;
    x ^= x << 13; x ^= x >> 8; x += 2462810u;
    x ^= x << 1; x ^= x >> 9; x += 2470729u;
    x ^= x << 2; x ^= x >> 10; x += 2478648u;
    x ^= x << 3; x ^= x >> 11; x += 2486567u;
    x ^= x << 4; x ^= x >> 12; x += 2494486u;
    x ^= x << 5; x ^= x >> 13; x += 2502405u;
    x ^= x << 6; x ^= x >> 14; x += 2510324u;
    x ^= x << 7; x ^= x >> 15; x += 2518243u;
    x ^= x << 8; x ^= x >> 16; x += 2526162u;
    x ^= x << 9; x ^= x >> 17; x += 2534081u;
    x ^= x << 10; x ^= x >> 18; x += 2542000u;
    x ^= x << 11; x ^= x >> 19; x += 2549919u;
    x ^= x << 12; x ^= x >> 3; x += 2557838u;
    x ^= x << 13; x ^= x >> 4; x += 2565757u;
    x ^= x << 1; x ^= x >> 5; x += 2573676u;
    x ^= x << 2; x ^= x >> 6; x += 2581595u;
    x ^= x << 3; x ^= x >> 7; x += 2589514u;
    x ^= x << 4; x ^= x >> 8; x += 2597433u;
    x ^= x << 5; x ^= x >> 9; x += 2605352u;
    x ^= x << 6; x ^= x >> 10; x += 2613271u;
    x ^= x << 7; x ^= x >> 11; x += 2621190u;
    x ^= x << 8; x ^= x >> 12; x += 2629109u;
    x ^= x << 9; x ^= x >> 13; x += 2637028u;
    x ^= x << 10; x ^= x >> 14; x += 2644947u;
    x ^= x << 11; x ^= x >> 15; x += 2652866u;
    x ^= x << 12; x ^= x >> 16; x += 2660785u;
    x ^= x << 13; x ^= x >> 17; x += 2668704u;
    x ^= x << 1; x ^= x >> 18; x += 2676623u;
    x ^= x << 2; x ^= x >> 19; x += 2684542u;
    x ^= x << 3; x ^= x >> 3; x += 2692461u;
    x ^= x << 4; x ^= x >> 4; x += 2700380u;
    x ^= x << 5; x ^= x >> 5; x += 2708299u;
    x ^= x << 6; x ^= x >> 6; x += 2716218u;
    x ^= x << 7; x ^= x >> 7; x += 2724137u;
    x ^= x << 8; x ^= x >> 8; x += 2732056u;
    x ^= x << 9; x ^= x >> 9; x += 2739975u;
    x ^= x << 10; x ^= x >> 10; x += 2747894u;
    x ^= x << 11; x ^= x >> 11; x += 2755813u;
    x ^= x << 12; x ^= x >> 12; x += 2763732u;
    x ^= x << 13; x ^= x >> 13; x += 2771651u;
    x ^= x << 1; x ^= x >> 14; x += 2779570u;
    x ^= x << 2; x ^= x >> 15; x += 2787489u;
    x ^= x << 3; x ^= x >> 16; x += 2795408u;
    x ^= x << 4; x ^= x >> 17; x += 2803327u;
    x ^= x << 5; x ^= x >> 18; x += 2811246u;
    x ^= x << 6; x ^= x >> 19; x += 2819165u;
    x ^= x << 7; x ^= x >> 3; x += 2827084u;
    x ^= x << 8; x ^= x >> 4; x += 2835003u;
    x ^= x << 9; x ^= x >> 5; x += 2842922u;
    x ^= x << 10; x ^= x >> 6; x += 2850841u;
    x ^= x << 11; x ^= x >> 7; x += 2858760u;
    x ^= x << 12; x ^= x >> 8; x += 2866679u;
    x ^= x << 13; x ^= x >> 9; x += 2874598u;
    x ^= x << 1; x ^= x >> 10; x += 2882517u;
    x ^= x << 2; x ^= x >> 11; x += 2890436u;
    x ^= x << 3; x ^= x >> 12; x += 2898355u;
    x ^= x << 4; x ^= x >> 13; x += 2906274u;
    x ^= x << 5; x ^= x >> 14; x += 2914193u;
    x ^= x << 6; x ^= x >> 15; x += 2922112u;
    x ^= x << 7; x ^= x >> 16; x += 2930031u;
    x ^= x << 8; x ^= x >> 17; x += 2937950u;
    x ^= x << 9; x ^= x >> 18; x += 2945869u;
    x ^= x << 10; x ^= x >> 19; x += 2953788u;
    x ^= x << 11; x ^= x >> 3; x += 2961707u;
    x ^= x << 12; x ^= x >> 4; x += 2969626u;
    x ^= x << 13; x ^= x >> 5; x += 2977545u;
    x ^= x << 1; x ^= x >> 6; x += 2985464u;
    x ^= x << 2; x ^= x >> 7; x += 2993383u;
    x ^= x << 3; x ^= x >> 8; x += 3001302u;
    x ^= x << 4; x ^= x >> 9; x += 3009221u;
    x ^= x << 5; x ^= x >> 10; x += 3017140u;
    x ^= x << 6; x ^= x >> 11; x += 3025059u;
    x ^= x << 7; x ^= x >> 12; x += 3032978u;
    x ^= x << 8; x ^= x >> 13; x += 3040897u;
    x ^= x << 9; x ^= x >> 14; x += 3048816u;
    x ^= x << 10; x ^= x >> 15; x += 3056735u;
    x ^= x << 11; x ^= x >> 16; x += 3064654u;
    x ^= x << 12; x ^= x >> 17; x += 3072573u;
    x ^= x << 13; x ^= x >> 18; x += 3080492u;
    x ^= x << 1; x ^= x >> 19; x += 3088411u;
    x ^= x << 2; x ^= x >> 3; x += 3096330u;
    x ^= x << 3; x ^= x >> 4; x += 3104249u;
    x ^= x << 4; x ^= x >> 5; x += 3112168u;
    x ^= x << 5; x ^= x >> 6; x += 3120087u;
    x ^= x << 6; x ^= x >> 7; x += 3128006u;
    x ^= x << 7; x ^= x >> 8; x += 3135925u;
    x ^= x << 8; x ^= x >> 9; x += 3143844u;
    x ^= x << 9; x ^= x >> 10; x += 3151763u;
    x ^= x << 10; x ^= x >> 11; x += 3159682u;
    x ^= x << 11; x ^= x >> 12; x += 3167601u;
    x ^= x << 12; x ^= x >> 13; x += 3175520u;
    x ^= x << 13; x ^= x >> 14; x += 3183439u;
    x ^= x << 1; x ^= x >> 15; x += 3191358u;
    x ^= x << 2; x ^= x >> 16; x += 3199277u;
    x ^= x << 3; x ^= x >> 17; x += 3207196u;
    x ^= x << 4; x ^= x >> 18; x += 3215115u;
    x ^= x << 5; x ^= x >> 19; x += 3223034u;
    x ^= x << 6; x ^= x >> 3; x += 3230953u;
    x ^= x << 7; x ^= x >> 4; x += 3238872u;
    x ^= x << 8; x ^= x >> 5; x += 3246791u;
    x ^= x << 9; x ^= x >> 6; x += 3254710u;
    x ^= x << 10; x ^= x >> 7; x += 3262629u;
    x ^= x << 11; x ^= x >> 8; x += 3270548u;
    x ^= x << 12; x ^= x >> 9; x += 3278467u;
    x ^= x << 13; x ^= x >> 10; x += 3286386u;
    x ^= x << 1; x ^= x >> 11; x += 3294305u;
    x ^= x << 2; x ^= x >> 12; x += 3302224u;
    x ^= x << 3; x ^= x >> 13; x += 3310143u;
    x ^= x << 4; x ^= x >> 14; x += 3318062u;
    x ^= x << 5; x ^= x >> 15; x += 3325981u;
    x ^= x << 6; x ^= x >> 16; x += 3333900u;
    x ^= x << 7; x ^= x >> 17; x += 3341819u;
    x ^= x << 8; x ^= x >> 18; x += 3349738u;
    x ^= x << 9; x ^= x >> 19; x += 3357657u;
    x ^= x << 10; x ^= x >> 3; x += 3365576u;
    x ^= x << 11; x ^= x >> 4; x += 3373495u;
    x ^= x << 12; x ^= x >> 5; x += 3381414u;
    x ^= x << 13; x ^= x >> 6; x += 3389333u;
    x ^= x << 1; x ^= x >> 7; x += 3397252u;
    x ^= x << 2; x ^= x >> 8; x += 3405171u;
    x ^= x << 3; x ^= x >> 9; x += 3413090u;
    x ^= x << 4; x ^= x >> 10; x += 3421009u;
    x ^= x << 5; x ^= x >> 11; x += 3428928u;
    x ^= x << 6; x ^= x >> 12; x += 3436847u;
    x ^= x << 7; x ^= x >> 13; x += 3444766u;
    x ^= x << 8; x ^= x >> 14; x += 3452685u;
    x ^= x << 9; x ^= x >> 15; x += 3460604u;
    x ^= x << 10; x ^= x >> 16; x += 3468523u;
    x ^= x << 11; x ^= x >> 17; x += 3476442u;
    x ^= x << 12; x ^= x >> 18; x += 3484361u;
    x ^= x << 13; x ^= x >> 19; x += 3492280u;
    x ^= x << 1; x ^= x >> 3; x += 3500199u;
    x ^= x << 2; x ^= x >> 4; x += 3508118u;
    x ^= x << 3; x ^= x >> 5; x += 3516037u;
    x ^= x << 4; x ^= x >> 6; x += 3523956u;
    x ^= x << 5; x ^= x >> 7; x += 3531875u;
    x ^= x << 6; x ^= x >> 8; x += 3539794u;
    x ^= x << 7; x ^= x >> 9; x += 3547713u;
    x ^= x << 8; x ^= x >> 10; x += 3555632u;
    x ^= x << 9; x ^= x >> 11; x += 3563551u;
    x ^= x << 10; x ^= x >> 12; x += 3571470u;
    x ^= x << 11; x ^= x >> 13; x += 3579389u;
    x ^= x << 12; x ^= x >> 14; x += 3587308u;
    x ^= x << 13; x ^= x >> 15; x += 3595227u;
    x ^= x << 1; x ^= x >> 16; x += 3603146u;
    x ^= x << 2; x ^= x >> 17; x += 3611065u;
    x ^= x << 3; x ^= x >> 18; x += 3618984u;
    x ^= x << 4; x ^= x >> 19; x += 3626903u;
    x ^= x << 5; x ^= x >> 3; x += 3634822u;
    x ^= x << 6; x ^= x >> 4; x += 3642741u;
    x ^= x << 7; x ^= x >> 5; x += 3650660u;
    x ^= x << 8; x ^= x >> 6; x += 3658579u;
    x ^= x << 9; x ^= x >> 7; x += 3666498u;
    x ^= x << 10; x ^= x >> 8; x += 3674417u;
    x ^= x << 11; x ^= x >> 9; x += 3682336u;
    x ^= x << 12; x ^= x >> 10; x += 3690255u;
    x ^= x << 13; x ^= x >> 11; x += 3698174u;
    x ^= x << 1; x ^= x >> 12; x += 3706093u;
    x ^= x << 2; x ^= x >> 13; x += 3714012u;
    x ^= x << 3; x ^= x >> 14; x += 3721931u;
    x ^= x << 4; x ^= x >> 15; x += 3729850u;
    x ^= x << 5; x ^= x >> 16; x += 3737769u;
    x ^= x << 6; x ^= x >> 17; x += 3745688u;
    x ^= x << 7; x ^= x >> 18; x += 3753607u;
    x ^= x << 8; x ^= x >> 19; x += 3761526u;
    x ^= x << 9; x ^= x >> 3; x += 3769445u;
    x ^= x << 10; x ^= x >> 4; x += 3777364u;
    x ^= x << 11; x ^= x >> 5; x += 3785283u;
    x ^= x << 12; x ^= x >> 6; x += 3793202u;
    x ^= x << 13; x ^= x >> 7; x += 3801121u;
    x ^= x << 1; x ^= x >> 8; x += 3809040u;
    x ^= x << 2; x ^= x >> 9; x += 3816959u;
    x ^= x << 3; x ^= x >> 10; x += 3824878u;
    x ^= x << 4; x ^= x >> 11; x += 3832797u;
    x ^= x << 5; x ^= x >> 12; x += 3840716u;
    x ^= x << 6; x ^= x >> 13; x += 3848635u;
    x ^= x << 7; x ^= x >> 14; x += 3856554u;
    x ^= x << 8; x ^= x >> 15; x += 3864473u;
    x ^= x << 9; x ^= x >> 16; x += 3872392u;
    x ^= x << 10; x ^= x >> 17; x += 3880311u;
    x ^= x << 11; x ^= x >> 18; x += 3888230u;
    x ^= x << 12; x ^= x >> 19; x += 3896149u;
    x ^= x << 13; x ^= x >> 3; x += 3904068u;
    x ^= x << 1; x ^= x >> 4; x += 3911987u;
    x ^= x << 2; x ^= x >> 5; x += 3919906u;
    x ^= x << 3; x ^= x >> 6; x += 3927825u;
    x ^= x << 4; x ^= x >> 7; x += 3935744u;
    x ^= x << 5; x ^= x >> 8; x += 3943663u;
    x ^= x << 6; x ^= x >> 9; x += 3951582u;
    x ^= x << 7; x ^= x >> 10; x += 3959501u;
    x ^= x << 8; x ^= x >> 11; x += 3967420u;
    x ^= x << 9; x ^= x >> 12; x += 3975339u;
    x ^= x << 10; x ^= x >> 13; x += 3983258u;
    x ^= x << 11; x ^= x >> 14; x += 3991177u;
    x ^= x << 12; x ^= x >> 15; x += 3999096u;
    x ^= x << 13; x ^= x >> 16; x += 4007015u;
    x ^= x << 1; x ^= x >> 17; x += 4014934u;
    x ^= x << 2; x ^= x >> 18; x += 4022853u;
    x ^= x << 3; x ^= x >> 19; x += 4030772u;
    x ^= x << 4; x ^= x >> 3; x += 4038691u;
    x ^= x << 5; x ^= x >> 4; x += 4046610u;
    x ^= x << 6; x ^= x >> 5; x += 4054529u;
    x ^= x << 7; x ^= x >> 6; x += 4062448u;
    x ^= x << 8; x ^= x >> 7; x += 4070367u;
    x ^= x << 9; x ^= x >> 8; x += 4078286u;
    x ^= x << 10; x ^= x >> 9; x += 4086205u;
    x ^= x << 11; x ^= x >> 10; x += 4094124u;
    x ^= x << 12; x ^= x >> 11; x += 4102043u;
    x ^= x << 13; x ^= x >> 12; x += 4109962u;
    x ^= x << 1; x ^= x >> 13; x += 4117881u;
    x ^= x << 2; x ^= x >> 14; x += 4125800u;
    x ^= x << 3; x ^= x >> 15; x += 4133719u;
    x ^= x << 4; x ^= x >> 16; x += 4141638u;
    x ^= x << 5; x ^= x >> 17; x += 4149557u;
    x ^= x << 6; x ^= x >> 18; x += 4157476u;
    x ^= x << 7; x ^= x >> 19; x += 4165395u;
    x ^= x << 8; x ^= x >> 3; x += 4173314u;
    x ^= x << 9; x ^= x >> 4; x += 4181233u;
    x ^= x << 10; x ^= x >> 5; x += 4189152u;
    x ^= x << 11; x ^= x >> 6; x += 4197071u;
    x ^= x << 12; x ^= x >> 7; x += 4204990u;
    x ^= x << 13; x ^= x >> 8; x += 4212909u;
    x ^= x << 1; x ^= x >> 9; x += 4220828u;
    x ^= x << 2; x ^= x >> 10; x += 4228747u;
    x ^= x << 3; x ^= x >> 11; x += 4236666u;
    x ^= x << 4; x ^= x >> 12; x += 4244585u;
    x ^= x << 5; x ^= x >> 13; x += 4252504u;
    x ^= x << 6; x ^= x >> 14; x += 4260423u;
    x ^= x << 7; x ^= x >> 15; x += 4268342u;
    x ^= x << 8; x ^= x >> 16; x += 4276261u;
    x ^= x << 9; x ^= x >> 17; x += 4284180u;
    x ^= x << 10; x ^= x >> 18; x += 4292099u;
    x ^= x << 11; x ^= x >> 19; x += 4300018u;
    x ^= x << 12; x ^= x >> 3; x += 4307937u;
    x ^= x << 13; x ^= x >> 4; x += 4315856u;
    x ^= x << 1; x ^= x >> 5; x += 4323775u;
    x ^= x << 2; x ^= x >> 6; x += 4331694u;
    x ^= x << 3; x ^= x >> 7; x += 4339613u;
    x ^= x << 4; x ^= x >> 8; x += 4347532u;
    x ^= x << 5; x ^= x >> 9; x += 4355451u;
    x ^= x << 6; x ^= x >> 10; x += 4363370u;
    x ^= x << 7; x ^= x >> 11; x += 4371289u;
    x ^= x << 8; x ^= x >> 12; x += 4379208u;
    x ^= x << 9; x ^= x >> 13; x += 4387127u;
    x ^= x << 10; x ^= x >> 14; x += 4395046u;
    x ^= x << 11; x ^= x >> 15; x += 4402965u;
    x ^= x << 12; x ^= x >> 16; x += 4410884u;
    x ^= x << 13; x ^= x >> 17; x += 4418803u;
    x ^= x << 1; x ^= x >> 18; x += 4426722u;
    x ^= x << 2; x ^= x >> 19; x += 4434641u;
    x ^= x << 3; x ^= x >> 3; x += 4442560u;
    x ^= x << 4; x ^= x >> 4; x += 4450479u;
    x ^= x << 5; x ^= x >> 5; x += 4458398u;
    x ^= x << 6; x ^= x >> 6; x += 4466317u;
    x ^= x << 7; x ^= x >> 7; x += 4474236u;
    x ^= x << 8; x ^= x >> 8; x += 4482155u;
    x ^= x << 9; x ^= x >> 9; x += 4490074u;
    x ^= x << 10; x ^= x >> 10; x += 4497993u;
    x ^= x << 11; x ^= x >> 11; x += 4505912u;
    x ^= x << 12; x ^= x >> 12; x += 4513831u;
    x ^= x << 13; x ^= x >> 13; x += 4521750u;
    x ^= x << 1; x ^= x >> 14; x += 4529669u;
    x ^= x << 2; x ^= x >> 15; x += 4537588u;
    x ^= x << 3; x ^= x >> 16; x += 4545507u;
    x ^= x << 4; x ^= x >> 17; x += 4553426u;
    x ^= x << 5; x ^= x >> 18; x += 4561345u;
    x ^= x << 6; x ^= x >> 19; x += 4569264u;
    x ^= x << 7; x ^= x >> 3; x += 4577183u;
    x ^= x << 8; x ^= x >> 4; x += 4585102u;
    x ^= x << 9; x ^= x >> 5; x += 4593021u;
    x ^= x << 10; x ^= x >> 6; x += 4600940u;
    x ^= x << 11; x ^= x >> 7; x += 4608859u;
    x ^= x << 12; x ^= x >> 8; x += 4616778u;
    x ^= x << 13; x ^= x >> 9; x += 4624697u;
    x ^= x << 1; x ^= x >> 10; x += 4632616u;
    x ^= x << 2; x ^= x >> 11; x += 4640535u;
    x ^= x << 3; x ^= x >> 12; x += 4648454u;
    x ^= x << 4; x ^= x >> 13; x += 4656373u;
    x ^= x << 5; x ^= x >> 14; x += 4664292u;
    x ^= x << 6; x ^= x >> 15; x += 4672211u;
    x ^= x << 7; x ^= x >> 16; x += 4680130u;
    x ^= x << 8; x ^= x >> 17; x += 4688049u;
    x ^= x << 9; x ^= x >> 18; x += 4695968u;
    x ^= x << 10; x ^= x >> 19; x += 4703887u;
    x ^= x << 11; x ^= x >> 3; x += 4711806u;
    x ^= x << 12; x ^= x >> 4; x += 4719725u;
    x ^= x << 13; x ^= x >> 5; x += 4727644u;
    x ^= x << 1; x ^= x >> 6; x += 4735563u;
    x ^= x << 2; x ^= x >> 7; x += 4743482u;
    x ^= x << 3; x ^= x >> 8; x += 4751401u;
    x ^= x << 4; x ^= x >> 9; x += 4759320u;
    x ^= x << 5; x ^= x >> 10; x += 4767239u;
    x ^= x << 6; x ^= x >> 11; x += 4775158u;
    x ^= x << 7; x ^= x >> 12; x += 4783077u;
    x ^= x << 8; x ^= x >> 13; x += 4790996u;
    x ^= x << 9; x ^= x >> 14; x += 4798915u;
    x ^= x << 10; x ^= x >> 15; x += 4806834u;
    x ^= x << 11; x ^= x >> 16; x += 4814753u;
    x ^= x << 12; x ^= x >> 17; x += 4822672u;
    x ^= x << 13; x ^= x >> 18; x += 4830591u;
    x ^= x << 1; x ^= x >> 19; x += 4838510u;
    x ^= x << 2; x ^= x >> 3; x += 4846429u;
    x ^= x << 3; x ^= x >> 4; x += 4854348u;
    x ^= x << 4; x ^= x >> 5; x += 4862267u;
    x ^= x << 5; x ^= x >> 6; x += 4870186u;
    x ^= x << 6; x ^= x >> 7; x += 4878105u;
    x ^= x << 7; x ^= x >> 8; x += 4886024u;
    x ^= x << 8; x ^= x >> 9; x += 4893943u;
    x ^= x << 9; x ^= x >> 10; x += 4901862u;
    x ^= x << 10; x ^= x >> 11; x += 4909781u;
    x ^= x << 11; x ^= x >> 12; x += 4917700u;
    x ^= x << 12; x ^= x >> 13; x += 4925619u;
    x ^= x << 13; x ^= x >> 14; x += 4933538u;
    x ^= x << 1; x ^= x >> 15; x += 4941457u;
    x ^= x << 2; x ^= x >> 16; x += 4949376u;
    x ^= x << 3; x ^= x >> 17; x += 4957295u;
    x ^= x << 4; x ^= x >> 18; x += 4965214u;
    x ^= x << 5; x ^= x >> 19; x += 4973133u;
    x ^= x << 6; x ^= x >> 3; x += 4981052u;
    x ^= x << 7; x ^= x >> 4; x += 4988971u;
    x ^= x << 8; x ^= x >> 5; x += 4996890u;
    x ^= x << 9; x ^= x >> 6; x += 5004809u;
    x ^= x << 10; x ^= x >> 7; x += 5012728u;
    x ^= x << 11; x ^= x >> 8; x += 5020647u;
    x ^= x << 12; x ^= x >> 9; x += 5028566u;
    x ^= x << 13; x ^= x >> 10; x += 5036485u;
    x ^= x << 1; x ^= x >> 11; x += 5044404u;
    x ^= x << 2; x ^= x >> 12; x += 5052323u;
    x ^= x << 3; x ^= x >> 13; x += 5060242u;
    x ^= x << 4; x ^= x >> 14; x += 5068161u;
    x ^= x << 5; x ^= x >> 15; x += 5076080u;
    x ^= x << 6; x ^= x >> 16; x += 5083999u;
    x ^= x << 7; x ^= x >> 17; x += 5091918u;
    x ^= x << 8; x ^= x >> 18; x += 5099837u;
    x ^= x << 9; x ^= x >> 19; x += 5107756u;
    x ^= x << 10; x ^= x >> 3; x += 5115675u;
    x ^= x << 11; x ^= x >> 4; x += 5123594u;
    x ^= x << 12; x ^= x >> 5; x += 5131513u;
    x ^= x << 13; x ^= x >> 6; x += 5139432u;
    x ^= x << 1; x ^= x >> 7; x += 5147351u;
    x ^= x << 2; x ^= x >> 8; x += 5155270u;
    x ^= x << 3; x ^= x >> 9; x += 5163189u;
    x ^= x << 4; x ^= x >> 10; x += 5171108u;
    x ^= x << 5; x ^= x >> 11; x += 5179027u;
    x ^= x << 6; x ^= x >> 12; x += 5186946u;
    x ^= x << 7; x ^= x >> 13; x += 5194865u;
    x ^= x << 8; x ^= x >> 14; x += 5202784u;
    x ^= x << 9; x ^= x >> 15; x += 5210703u;
    x ^= x << 10; x ^= x >> 16; x += 5218622u;
    x ^= x << 11; x ^= x >> 17; x += 5226541u;
    x ^= x << 12; x ^= x >> 18; x += 5234460u;
    x ^= x << 13; x ^= x >> 19; x += 5242379u;
    x ^= x << 1; x ^= x >> 3; x += 5250298u;
    x ^= x << 2; x ^= x >> 4; x += 5258217u;
    x ^= x << 3; x ^= x >> 5; x += 5266136u;
    x ^= x << 4; x ^= x >> 6; x += 5274055u;
    x ^= x << 5; x ^= x >> 7; x += 5281974u;
    x ^= x << 6; x ^= x >> 8; x += 5289893u;
    x ^= x << 7; x ^= x >> 9; x += 5297812u;
    x ^= x << 8; x ^= x >> 10; x += 5305731u;
    x ^= x << 9; x ^= x >> 11; x += 5313650u;
    x ^= x << 10; x ^= x >> 12; x += 5321569u;
    x ^= x << 11; x ^= x >> 13; x += 5329488u;
    x ^= x << 12; x ^= x >> 14; x += 5337407u;
    x ^= x << 13; x ^= x >> 15; x += 5345326u;
    x ^= x << 1; x ^= x >> 16; x += 5353245u;
    x ^= x << 2; x ^= x >> 17; x += 5361164u;
    x ^= x << 3; x ^= x >> 18; x += 5369083u;
    x ^= x << 4; x ^= x >> 19; x += 5377002u;
    x ^= x << 5; x ^= x >> 3; x += 5384921u;
    x ^= x << 6; x ^= x >> 4; x += 5392840u;
    x ^= x << 7; x ^= x >> 5; x += 5400759u;
    x ^= x << 8; x ^= x >> 6; x += 5408678u;
    x ^= x << 9; x ^= x >> 7; x += 5416597u;
    x ^= x << 10; x ^= x >> 8; x += 5424516u;
    x ^= x << 11; x ^= x >> 9; x += 5432435u;
    x ^= x << 12; x ^= x >> 10; x += 5440354u;
    x ^= x << 13; x ^= x >> 11; x += 5448273u;
    x ^= x << 1; x ^= x >> 12; x += 5456192u;
    x ^= x << 2; x ^= x >> 13; x += 5464111u;
    x ^= x << 3; x ^= x >> 14; x += 5472030u;
    x ^= x << 4; x ^= x >> 15; x += 5479949u;
    x ^= x << 5; x ^= x >> 16; x += 5487868u;
    x ^= x << 6; x ^= x >> 17; x += 5495787u;
    x ^= x << 7; x ^= x >> 18; x += 5503706u;
    x ^= x << 8; x ^= x >> 19; x += 5511625u;
    x ^= x << 9; x ^= x >> 3; x += 5519544u;
    x ^= x << 10; x ^= x >> 4; x += 5527463u;
    x ^= x << 11; x ^= x >> 5; x += 5535382u;
    x ^= x << 12; x ^= x >> 6; x += 5543301u;
    x ^= x << 13; x ^= x >> 7; x += 5551220u;
    x ^= x << 1; x ^= x >> 8; x += 5559139u;
    x ^= x << 2; x ^= x >> 9; x += 5567058u;
    x ^= x << 3; x ^= x >> 10; x += 5574977u;
    x ^= x << 4; x ^= x >> 11; x += 5582896u;
    x ^= x << 5; x ^= x >> 12; x += 5590815u;
    x ^= x << 6; x ^= x >> 13; x += 5598734u;
    x ^= x << 7; x ^= x >> 14; x += 5606653u;
    x ^= x << 8; x ^= x >> 15; x += 5614572u;
    x ^= x << 9; x ^= x >> 16; x += 5622491u;
    x ^= x << 10; x ^= x >> 17; x += 5630410u;
    x ^= x << 11; x ^= x >> 18; x += 5638329u;
    x ^= x << 12; x ^= x >> 19; x += 5646248u;
    x ^= x << 13; x ^= x >> 3; x += 5654167u;
    x ^= x << 1; x ^= x >> 4; x += 5662086u;
    x ^= x << 2; x ^= x >> 5; x += 5670005u;
    x ^= x << 3; x ^= x >> 6; x += 5677924u;
    x ^= x << 4; x ^= x >> 7; x += 5685843u;
    x ^= x << 5; x ^= x >> 8; x += 5693762u;
    x ^= x << 6; x ^= x >> 9; x += 5701681u;
    x ^= x << 7; x ^= x >> 10; x += 5709600u;
    x ^= x << 8; x ^= x >> 11; x += 5717519u;
    x ^= x << 9; x ^= x >> 12; x += 5725438u;
    x ^= x << 10; x ^= x >> 13; x += 5733357u;
    x ^= x << 11; x ^= x >> 14; x += 5741276u;
    x ^= x << 12; x ^= x >> 15; x += 5749195u;
    x ^= x << 13; x ^= x >> 16; x += 5757114u;
    x ^= x << 1; x ^= x >> 17; x += 5765033u;
    x ^= x << 2; x ^= x >> 18; x += 5772952u;
    x ^= x << 3; x ^= x >> 19; x += 5780871u;
    x ^= x << 4; x ^= x >> 3; x += 5788790u;
    x ^= x << 5; x ^= x >> 4; x += 5796709u;
    x ^= x << 6; x ^= x >> 5; x += 5804628u;
    x ^= x << 7; x ^= x >> 6; x += 5812547u;
    x ^= x << 8; x ^= x >> 7; x += 5820466u;
    x ^= x << 9; x ^= x >> 8; x += 5828385u;
    x ^= x << 10; x ^= x >> 9; x += 5836304u;
    x ^= x << 11; x ^= x >> 10; x += 5844223u;
    x ^= x << 12; x ^= x >> 11; x += 5852142u;
    x ^= x << 13; x ^= x >> 12; x += 5860061u;
    x ^= x << 1; x ^= x >> 13; x += 5867980u;
    x ^= x << 2; x ^= x >> 14; x += 5875899u;
    x ^= x << 3; x ^= x >> 15; x += 5883818u;
    x ^= x << 4; x ^= x >> 16; x += 5891737u;
    x ^= x << 5; x ^= x >> 17; x += 5899656u;
    x ^= x << 6; x ^= x >> 18; x += 5907575u;
    x ^= x << 7; x ^= x >> 19; x += 5915494u;
    x ^= x << 8; x ^= x >> 3; x += 5923413u;
    x ^= x << 9; x ^= x >> 4; x += 5931332u;
    x ^= x << 10; x ^= x >> 5; x += 5939251u;
    x ^= x << 11; x ^= x >> 6; x += 5947170u;
    x ^= x << 12; x ^= x >> 7; x += 5955089u;
    x ^= x << 13; x ^= x >> 8; x += 5963008u;
    x ^= x << 1; x ^= x >> 9; x += 5970927u;
    x ^= x << 2; x ^= x >> 10; x += 5978846u;
    x ^= x << 3; x ^= x >> 11; x += 5986765u;
    x ^= x << 4; x ^= x >> 12; x += 5994684u;
    x ^= x << 5; x ^= x >> 13; x += 6002603u;
    x ^= x << 6; x ^= x >> 14; x += 6010522u;
    x ^= x << 7; x ^= x >> 15; x += 6018441u;
    x ^= x << 8; x ^= x >> 16; x += 6026360u;
    x ^= x << 9; x ^= x >> 17; x += 6034279u;
    x ^= x << 10; x ^= x >> 18; x += 6042198u;
    x ^= x << 11; x ^= x >> 19; x += 6050117u;
    x ^= x << 12; x ^= x >> 3; x += 6058036u;
    x ^= x << 13; x ^= x >> 4; x += 6065955u;
    x ^= x << 1; x ^= x >> 5; x += 6073874u;
    x ^= x << 2; x ^= x >> 6; x += 6081793u;
    x ^= x << 3; x ^= x >> 7; x += 6089712u;
    x ^= x << 4; x ^= x >> 8; x += 6097631u;
    x ^= x << 5; x ^= x >> 9; x += 6105550u;
    x ^= x << 6; x ^= x >> 10; x += 6113469u;
    x ^= x << 7; x ^= x >> 11; x += 6121388u;
    x ^= x << 8; x ^= x >> 12; x += 6129307u;
    x ^= x << 9; x ^= x >> 13; x += 6137226u;
    x ^= x << 10; x ^= x >> 14; x += 6145145u;
    x ^= x << 11; x ^= x >> 15; x += 6153064u;
    x ^= x << 12; x ^= x >> 16; x += 6160983u;
    x ^= x << 13; x ^= x >> 17; x += 6168902u;
    x ^= x << 1; x ^= x >> 18; x += 6176821u;
    x ^= x << 2; x ^= x >> 19; x += 6184740u;
    x ^= x << 3; x ^= x >> 3; x += 6192659u;
    x ^= x << 4; x ^= x >> 4; x += 6200578u;
    x ^= x << 5; x ^= x >> 5; x += 6208497u;
    x ^= x << 6; x ^= x >> 6; x += 6216416u;
    x ^= x << 7; x ^= x >> 7; x += 6224335u;
    x ^= x << 8; x ^= x >> 8; x += 6232254u;
    x ^= x << 9; x ^= x >> 9; x += 6240173u;
    x ^= x << 10; x ^= x >> 10; x += 6248092u;
    x ^= x << 11; x ^= x >> 11; x += 6256011u;
    x ^= x << 12; x ^= x >> 12; x += 6263930u;
    x ^= x << 13; x ^= x >> 13; x += 6271849u;
    x ^= x << 1; x ^= x >> 14; x += 6279768u;
    x ^= x << 2; x ^= x >> 15; x += 6287687u;
    x ^= x << 3; x ^= x >> 16; x += 6295606u;
    x ^= x << 4; x ^= x >> 17; x += 6303525u;
    x ^= x << 5; x ^= x >> 18; x += 6311444u;
    x ^= x << 6; x ^= x >> 19; x += 6319363u;
    x ^= x << 7; x ^= x >> 3; x += 6327282u;
    x ^= x << 8; x ^= x >> 4; x += 6335201u;
    x ^= x << 9; x ^= x >> 5; x += 6343120u;
    x ^= x << 10; x ^= x >> 6; x += 6351039u;
    x ^= x << 11; x ^= x >> 7; x += 6358958u;
    x ^= x << 12; x ^= x >> 8; x += 6366877u;
    x ^= x << 13; x ^= x >> 9; x += 6374796u;
    x ^= x << 1; x ^= x >> 10; x += 6382715u;
    x ^= x << 2; x ^= x >> 11; x += 6390634u;
    x ^= x << 3; x ^= x >> 12; x += 6398553u;
    x ^= x << 4; x ^= x >> 13; x += 6406472u;
    x ^= x << 5; x ^= x >> 14; x += 6414391u;
    x ^= x << 6; x ^= x >> 15; x += 6422310u;
    x ^= x << 7; x ^= x >> 16; x += 6430229u;
    x ^= x << 8; x ^= x >> 17; x += 6438148u;
    x ^= x << 9; x ^= x >> 18; x += 6446067u;
    x ^= x << 10; x ^= x >> 19; x += 6453986u;
    x ^= x << 11; x ^= x >> 3; x += 6461905u;
    x ^= x << 12; x ^= x >> 4; x += 6469824u;
    x ^= x << 13; x ^= x >> 5; x += 6477743u;
    x ^= x << 1; x ^= x >> 6; x += 6485662u;
    x ^= x << 2; x ^= x >> 7; x += 6493581u;
    x ^= x << 3; x ^= x >> 8; x += 6501500u;
    x ^= x << 4; x ^= x >> 9; x += 6509419u;
    x ^= x << 5; x ^= x >> 10; x += 6517338u;
    x ^= x << 6; x ^= x >> 11; x += 6525257u;
    x ^= x << 7; x ^= x >> 12; x += 6533176u;
    x ^= x << 8; x ^= x >> 13; x += 6541095u;
    x ^= x << 9; x ^= x >> 14; x += 6549014u;
    x ^= x << 10; x ^= x >> 15; x += 6556933u;
    x ^= x << 11; x ^= x >> 16; x += 6564852u;
    x ^= x << 12; x ^= x >> 17; x += 6572771u;
    x ^= x << 13; x ^= x >> 18; x += 6580690u;
    x ^= x << 1; x ^= x >> 19; x += 6588609u;
    x ^= x << 2; x ^= x >> 3; x += 6596528u;
    x ^= x << 3; x ^= x >> 4; x += 6604447u;
    x ^= x << 4; x ^= x >> 5; x += 6612366u;
    x ^= x << 5; x ^= x >> 6; x += 6620285u;
    x ^= x << 6; x ^= x >> 7; x += 6628204u;
    x ^= x << 7; x ^= x >> 8; x += 6636123u;
    x ^= x << 8; x ^= x >> 9; x += 6644042u;
    x ^= x << 9; x ^= x >> 10; x += 6651961u;
    x ^= x << 10; x ^= x >> 11; x += 6659880u;
    x ^= x << 11; x ^= x >> 12; x += 6667799u;
    x ^= x << 12; x ^= x >> 13; x += 6675718u;
    x ^= x << 13; x ^= x >> 14; x += 6683637u;
    x ^= x << 1; x ^= x >> 15; x += 6691556u;
    x ^= x << 2; x ^= x >> 16; x += 6699475u;
    x ^= x << 3; x ^= x >> 17; x += 6707394u;
    x ^= x << 4; x ^= x >> 18; x += 6715313u;
    x ^= x << 5; x ^= x >> 19; x += 6723232u;
    x ^= x << 6; x ^= x >> 3; x += 6731151u;
    x ^= x << 7; x ^= x >> 4; x += 6739070u;
    x ^= x << 8; x ^= x >> 5; x += 6746989u;
    x ^= x << 9; x ^= x >> 6; x += 6754908u;
    x ^= x << 10; x ^= x >> 7; x += 6762827u;
    x ^= x << 11; x ^= x >> 8; x += 6770746u;
    x ^= x << 12; x ^= x >> 9; x += 6778665u;
    x ^= x << 13; x ^= x >> 10; x += 6786584u;
    x ^= x << 1; x ^= x >> 11; x += 6794503u;
    x ^= x << 2; x ^= x >> 12; x += 6802422u;
    x ^= x << 3; x ^= x >> 13; x += 6810341u;
    x ^= x << 4; x ^= x >> 14; x += 6818260u;
    x ^= x << 5; x ^= x >> 15; x += 6826179u;
    x ^= x << 6; x ^= x >> 16; x += 6834098u;
    x ^= x << 7; x ^= x >> 17; x += 6842017u;
    x ^= x << 8; x ^= x >> 18; x += 6849936u;
    x ^= x << 9; x ^= x >> 19; x += 6857855u;
    x ^= x << 10; x ^= x >> 3; x += 6865774u;
    x ^= x << 11; x ^= x >> 4; x += 6873693u;
    x ^= x << 12; x ^= x >> 5; x += 6881612u;
    x ^= x << 13; x ^= x >> 6; x += 6889531u;
    x ^= x << 1; x ^= x >> 7; x += 6897450u;
    x ^= x << 2; x ^= x >> 8; x += 6905369u;
    x ^= x << 3; x ^= x >> 9; x += 6913288u;
    x ^= x << 4; x ^= x >> 10; x += 6921207u;
    x ^= x << 5; x ^= x >> 11; x += 6929126u;
    x ^= x << 6; x ^= x >> 12; x += 6937045u;
    x ^= x << 7; x ^= x >> 13; x += 6944964u;
    x ^= x << 8; x ^= x >> 14; x += 6952883u;
    x ^= x << 9; x ^= x >> 15; x += 6960802u;
    x ^= x << 10; x ^= x >> 16; x += 6968721u;
    x ^= x << 11; x ^= x >> 17; x += 6976640u;
    x ^= x << 12; x ^= x >> 18; x += 6984559u;
    x ^= x << 13; x ^= x >> 19; x += 6992478u;
    x ^= x << 1; x ^= x >> 3; x += 7000397u;
    x ^= x << 2; x ^= x >> 4; x += 7008316u;
    x ^= x << 3; x ^= x >> 5; x += 7016235u;
    x ^= x << 4; x ^= x >> 6; x += 7024154u;
    x ^= x << 5; x ^= x >> 7; x += 7032073u;
    x ^= x << 6; x ^= x >> 8; x += 7039992u;
    x ^= x << 7; x ^= x >> 9; x += 7047911u;
    x ^= x << 8; x ^= x >> 10; x += 7055830u;
    x ^= x << 9; x ^= x >> 11; x += 7063749u;
    x ^= x << 10; x ^= x >> 12; x += 7071668u;
    x ^= x << 11; x ^= x >> 13; x += 7079587u;
    x ^= x << 12; x ^= x >> 14; x += 7087506u;
    x ^= x << 13; x ^= x >> 15; x += 7095425u;
    x ^= x << 1; x ^= x >> 16; x += 7103344u;
    x ^= x << 2; x ^= x >> 17; x += 7111263u;
    x ^= x << 3; x ^= x >> 18; x += 7119182u;
    x ^= x << 4; x ^= x >> 19; x += 7127101u;
    x ^= x << 5; x ^= x >> 3; x += 7135020u;
    x ^= x << 6; x ^= x >> 4; x += 7142939u;
    x ^= x << 7; x ^= x >> 5; x += 7150858u;
    x ^= x << 8; x ^= x >> 6; x += 7158777u;
    x ^= x << 9; x ^= x >> 7; x += 7166696u;
    x ^= x << 10; x ^= x >> 8; x += 7174615u;
    x ^= x << 11; x ^= x >> 9; x += 7182534u;
    x ^= x << 12; x ^= x >> 10; x += 7190453u;
    x ^= x << 13; x ^= x >> 11; x += 7198372u;
    x ^= x << 1; x ^= x >> 12; x += 7206291u;
    x ^= x << 2; x ^= x >> 13; x += 7214210u;
    x ^= x << 3; x ^= x >> 14; x += 7222129u;
    x ^= x << 4; x ^= x >> 15; x += 7230048u;
    x ^= x << 5; x ^= x >> 16; x += 7237967u;
    x ^= x << 6; x ^= x >> 17; x += 7245886u;
    x ^= x << 7; x ^= x >> 18; x += 7253805u;
    x ^= x << 8; x ^= x >> 19; x += 7261724u;
    x ^= x << 9; x ^= x >> 3; x += 7269643u;
    x ^= x << 10; x ^= x >> 4; x += 7277562u;
    x ^= x << 11; x ^= x >> 5; x += 7285481u;
    x ^= x << 12; x ^= x >> 6; x += 7293400u;
    x ^= x << 13; x ^= x >> 7; x += 7301319u;
    x ^= x << 1; x ^= x >> 8; x += 7309238u;
    x ^= x << 2; x ^= x >> 9; x += 7317157u;
    x ^= x << 3; x ^= x >> 10; x += 7325076u;
    x ^= x << 4; x ^= x >> 11; x += 7332995u;
    x ^= x << 5; x ^= x >> 12; x += 7340914u;
    x ^= x << 6; x ^= x >> 13; x += 7348833u;
    x ^= x << 7; x ^= x >> 14; x += 7356752u;
    x ^= x << 8; x ^= x >> 15; x += 7364671u;
    x ^= x << 9; x ^= x >> 16; x += 7372590u;
    x ^= x << 10; x ^= x >> 17; x += 7380509u;
    x ^= x << 11; x ^= x >> 18; x += 7388428u;
    x ^= x << 12; x ^= x >> 19; x += 7396347u;
    x ^= x << 13; x ^= x >> 3; x += 7404266u;
    x ^= x << 1; x ^= x >> 4; x += 7412185u;
    x ^= x << 2; x ^= x >> 5; x += 7420104u;
    x ^= x << 3; x ^= x >> 6; x += 7428023u;
    x ^= x << 4; x ^= x >> 7; x += 7435942u;
    x ^= x << 5; x ^= x >> 8; x += 7443861u;
    x ^= x << 6; x ^= x >> 9; x += 7451780u;
    x ^= x << 7; x ^= x >> 10; x += 7459699u;
    x ^= x << 8; x ^= x >> 11; x += 7467618u;
    x ^= x << 9; x ^= x >> 12; x += 7475537u;
    x ^= x << 10; x ^= x >> 13; x += 7483456u;
    x ^= x << 11; x ^= x >> 14; x += 7491375u;
    x ^= x << 12; x ^= x >> 15; x += 7499294u;
    x ^= x << 13; x ^= x >> 16; x += 7507213u;
    x ^= x << 1; x ^= x >> 17; x += 7515132u;
    x ^= x << 2; x ^= x >> 18; x += 7523051u;
    x ^= x << 3; x ^= x >> 19; x += 7530970u;
    x ^= x << 4; x ^= x >> 3; x += 7538889u;
    x ^= x << 5; x ^= x >> 4; x += 7546808u;
    x ^= x << 6; x ^= x >> 5; x += 7554727u;
    x ^= x << 7; x ^= x >> 6; x += 7562646u;
    x ^= x << 8; x ^= x >> 7; x += 7570565u;
    x ^= x << 9; x ^= x >> 8; x += 7578484u;
    x ^= x << 10; x ^= x >> 9; x += 7586403u;
    x ^= x << 11; x ^= x >> 10; x += 7594322u;
    x ^= x << 12; x ^= x >> 11; x += 7602241u;
    x ^= x << 13; x ^= x >> 12; x += 7610160u;
    x ^= x << 1; x ^= x >> 13; x += 7618079u;
    x ^= x << 2; x ^= x >> 14; x += 7625998u;
    x ^= x << 3; x ^= x >> 15; x += 7633917u;
    x ^= x << 4; x ^= x >> 16; x += 7641836u;
    x ^= x << 5; x ^= x >> 17; x += 7649755u;
    x ^= x << 6; x ^= x >> 18; x += 7657674u;
    x ^= x << 7; x ^= x >> 19; x += 7665593u;
    x ^= x << 8; x ^= x >> 3; x += 7673512u;
    x ^= x << 9; x ^= x >> 4; x += 7681431u;
    x ^= x << 10; x ^= x >> 5; x += 7689350u;
    x ^= x << 11; x ^= x >> 6; x += 7697269u;
    x ^= x << 12; x ^= x >> 7; x += 7705188u;
    x ^= x << 13; x ^= x >> 8; x += 7713107u;
    x ^= x << 1; x ^= x >> 9; x += 7721026u;
    x ^= x << 2; x ^= x >> 10; x += 7728945u;
    x ^= x << 3; x ^= x >> 11; x += 7736864u;
    x ^= x << 4; x ^= x >> 12; x += 7744783u;
    x ^= x << 5; x ^= x >> 13; x += 7752702u;
    x ^= x << 6; x ^= x >> 14; x += 7760621u;
    x ^= x << 7; x ^= x >> 15; x += 7768540u;
    x ^= x << 8; x ^= x >> 16; x += 7776459u;
    x ^= x << 9; x ^= x >> 17; x += 7784378u;
    x ^= x << 10; x ^= x >> 18; x += 7792297u;
    x ^= x << 11; x ^= x >> 19; x += 7800216u;
    x ^= x << 12; x ^= x >> 3; x += 7808135u;
    x ^= x << 13; x ^= x >> 4; x += 7816054u;
    x ^= x << 1; x ^= x >> 5; x += 7823973u;
    x ^= x << 2; x ^= x >> 6; x += 7831892u;
    x ^= x << 3; x ^= x >> 7; x += 7839811u;
    x ^= x << 4; x ^= x >> 8; x += 7847730u;
    x ^= x << 5; x ^= x >> 9; x += 7855649u;
    x ^= x << 6; x ^= x >> 10; x += 7863568u;
    x ^= x << 7; x ^= x >> 11; x += 7871487u;
    x ^= x << 8; x ^= x >> 12; x += 7879406u;
    x ^= x << 9; x ^= x >> 13; x += 7887325u;
    x ^= x << 10; x ^= x >> 14; x += 7895244u;
    x ^= x << 11; x ^= x >> 15; x += 7903163u;
    x ^= x << 12; x ^= x >> 16; x += 7911082u;
    x ^= x << 13; x ^= x >> 17; x += 7919001u;
    x ^= x << 1; x ^= x >> 18; x += 7926920u;
    x ^= x << 2; x ^= x >> 19; x += 7934839u;
    x ^= x << 3; x ^= x >> 3; x += 7942758u;
    x ^= x << 4; x ^= x >> 4; x += 7950677u;
    x ^= x << 5; x ^= x >> 5; x += 7958596u;
    x ^= x << 6; x ^= x >> 6; x += 7966515u;
    x ^= x << 7; x ^= x >> 7; x += 7974434u;
    x ^= x << 8; x ^= x >> 8; x += 7982353u;
    x ^= x << 9; x ^= x >> 9; x += 7990272u;
    x ^= x << 10; x ^= x >> 10; x += 7998191u;
    x ^= x << 11; x ^= x >> 11; x += 8006110u;
    x ^= x << 12; x ^= x >> 12; x += 8014029u;
    x ^= x << 13; x ^= x >> 13; x += 8021948u;
    x ^= x << 1; x ^= x >> 14; x += 8029867u;
    x ^= x << 2; x ^= x >> 15; x += 8037786u;
    x ^= x << 3; x ^= x >> 16; x += 8045705u;
    x ^= x << 4; x ^= x >> 17; x += 8053624u;
    x ^= x << 5; x ^= x >> 18; x += 8061543u;
    x ^= x << 6; x ^= x >> 19; x += 8069462u;
    x ^= x << 7; x ^= x >> 3; x += 8077381u;
    x ^= x << 8; x ^= x >> 4; x += 8085300u;
    x ^= x << 9; x ^= x >> 5; x += 8093219u;
    x ^= x << 10; x ^= x >> 6; x += 8101138u;
    x ^= x << 11; x ^= x >> 7; x += 8109057u;
    x ^= x << 12; x ^= x >> 8; x += 8116976u;
    x ^= x << 13; x ^= x >> 9; x += 8124895u;
    x ^= x << 1; x ^= x >> 10; x += 8132814u;
    x ^= x << 2; x ^= x >> 11; x += 8140733u;
    x ^= x << 3; x ^= x >> 12; x += 8148652u;
    x ^= x << 4; x ^= x >> 13; x += 8156571u;
    x ^= x << 5; x ^= x >> 14; x += 8164490u;
    x ^= x << 6; x ^= x >> 15; x += 8172409u;
    x ^= x << 7; x ^= x >> 16; x += 8180328u;
    x ^= x << 8; x ^= x >> 17; x += 8188247u;
    x ^= x << 9; x ^= x >> 18; x += 8196166u;
    x ^= x << 10; x ^= x >> 19; x += 8204085u;
    x ^= x << 11; x ^= x >> 3; x += 8212004u;
    x ^= x << 12; x ^= x >> 4; x += 8219923u;
    x ^= x << 13; x ^= x >> 5; x += 8227842u;
    x ^= x << 1; x ^= x >> 6; x += 8235761u;
    x ^= x << 2; x ^= x >> 7; x += 8243680u;
    x ^= x << 3; x ^= x >> 8; x += 8251599u;
    x ^= x << 4; x ^= x >> 9; x += 8259518u;
    x ^= x << 5; x ^= x >> 10; x += 8267437u;
    x ^= x << 6; x ^= x >> 11; x += 8275356u;
    x ^= x << 7; x ^= x >> 12; x += 8283275u;
    x ^= x << 8; x ^= x >> 13; x += 8291194u;
    x ^= x << 9; x ^= x >> 14; x += 8299113u;
    x ^= x << 10; x ^= x >> 15; x += 8307032u;
    x ^= x << 11; x ^= x >> 16; x += 8314951u;
    x ^= x << 12; x ^= x >> 17; x += 8322870u;
    x ^= x << 13; x ^= x >> 18; x += 8330789u;
    x ^= x << 1; x ^= x >> 19; x += 8338708u;
    x ^= x << 2; x ^= x >> 3; x += 8346627u;
    x ^= x << 3; x ^= x >> 4; x += 8354546u;
    x ^= x << 4; x ^= x >> 5; x += 8362465u;
    x ^= x << 5; x ^= x >> 6; x += 8370384u;
    x ^= x << 6; x ^= x >> 7; x += 8378303u;
    x ^= x << 7; x ^= x >> 8; x += 8386222u;
    x ^= x << 8; x ^= x >> 9; x += 8394141u;
    x ^= x << 9; x ^= x >> 10; x += 8402060u;
    x ^= x << 10; x ^= x >> 11; x += 8409979u;
    x ^= x << 11; x ^= x >> 12; x += 8417898u;
    x ^= x << 12; x ^= x >> 13; x += 8425817u;
    x ^= x << 13; x ^= x >> 14; x += 8433736u;
    x ^= x << 1; x ^= x >> 15; x += 8441655u;
    x ^= x << 2; x ^= x >> 16; x += 8449574u;
    x ^= x << 3; x ^= x >> 17; x += 8457493u;
    x ^= x << 4; x ^= x >> 18; x += 8465412u;
    x ^= x << 5; x ^= x >> 19; x += 8473331u;
    x ^= x << 6; x ^= x >> 3; x += 8481250u;
    x ^= x << 7; x ^= x >> 4; x += 8489169u;
    x ^= x << 8; x ^= x >> 5; x += 8497088u;
    x ^= x << 9; x ^= x >> 6; x += 8505007u;
    x ^= x << 10; x ^= x >> 7; x += 8512926u;
    x ^= x << 11; x ^= x >> 8; x += 8520845u;
    x ^= x << 12; x ^= x >> 9; x += 8528764u;
    x ^= x << 13; x ^= x >> 10; x += 8536683u;
    x ^= x << 1; x ^= x >> 11; x += 8544602u;
    x ^= x << 2; x ^= x >> 12; x += 8552521u;
    x ^= x << 3; x ^= x >> 13; x += 8560440u;
    x ^= x << 4; x ^= x >> 14; x += 8568359u;
    x ^= x << 5; x ^= x >> 15; x += 8576278u;
    x ^= x << 6; x ^= x >> 16; x += 8584197u;
    x ^= x << 7; x ^= x >> 17; x += 8592116u;
    x ^= x << 8; x ^= x >> 18; x += 8600035u;
    x ^= x << 9; x ^= x >> 19; x += 8607954u;
    x ^= x << 10; x ^= x >> 3; x += 8615873u;
    x ^= x << 11; x ^= x >> 4; x += 8623792u;
    x ^= x << 12; x ^= x >> 5; x += 8631711u;
    x ^= x << 13; x ^= x >> 6; x += 8639630u;
    x ^= x << 1; x ^= x >> 7; x += 8647549u;
    x ^= x << 2; x ^= x >> 8; x += 8655468u;
    x ^= x << 3; x ^= x >> 9; x += 8663387u;
    x ^= x << 4; x ^= x >> 10; x += 8671306u;
    x ^= x << 5; x ^= x >> 11; x += 8679225u;
    x ^= x << 6; x ^= x >> 12; x += 8687144u;
    x ^= x << 7; x ^= x >> 13; x += 8695063u;
    x ^= x << 8; x ^= x >> 14; x += 8702982u;
    x ^= x << 9; x ^= x >> 15; x += 8710901u;
    x ^= x << 10; x ^= x >> 16; x += 8718820u;
    x ^= x << 11; x ^= x >> 17; x += 8726739u;
    x ^= x << 12; x ^= x >> 18; x += 8734658u;
    x ^= x << 13; x ^= x >> 19; x += 8742577u;
    x ^= x << 1; x ^= x >> 3; x += 8750496u;
    x ^= x << 2; x ^= x >> 4; x += 8758415u;
    x ^= x << 3; x ^= x >> 5; x += 8766334u;
    x ^= x << 4; x ^= x >> 6; x += 8774253u;
    x ^= x << 5; x ^= x >> 7; x += 8782172u;
    x ^= x << 6; x ^= x >> 8; x += 8790091u;
    x ^= x << 7; x ^= x >> 9; x += 8798010u;
    x ^= x << 8; x ^= x >> 10; x += 8805929u;
    x ^= x << 9; x ^= x >> 11; x += 8813848u;
    x ^= x << 10; x ^= x >> 12; x += 8821767u;
    x ^= x << 11; x ^= x >> 13; x += 8829686u;
    x ^= x << 12; x ^= x >> 14; x += 8837605u;
    x ^= x << 13; x ^= x >> 15; x += 8845524u;
    x ^= x << 1; x ^= x >> 16; x += 8853443u;
    x ^= x << 2; x ^= x >> 17; x += 8861362u;
    x ^= x << 3; x ^= x >> 18; x += 8869281u;
    x ^= x << 4; x ^= x >> 19; x += 8877200u;
    x ^= x << 5; x ^= x >> 3; x += 8885119u;
    x ^= x << 6; x ^= x >> 4; x += 8893038u;
    x ^= x << 7; x ^= x >> 5; x += 8900957u;
    x ^= x << 8; x ^= x >> 6; x += 8908876u;
    x ^= x << 9; x ^= x >> 7; x += 8916795u;
    x ^= x << 10; x ^= x >> 8; x += 8924714u;
    x ^= x << 11; x ^= x >> 9; x += 8932633u;
    x ^= x << 12; x ^= x >> 10; x += 8940552u;
    x ^= x << 13; x ^= x >> 11; x += 8948471u;
    x ^= x << 1; x ^= x >> 12; x += 8956390u;
    x ^= x << 2; x ^= x >> 13; x += 8964309u;
    x ^= x << 3; x ^= x >> 14; x += 8972228u;
    x ^= x << 4; x ^= x >> 15; x += 8980147u;
    x ^= x << 5; x ^= x >> 16; x += 8988066u;
    x ^= x << 6; x ^= x >> 17; x += 8995985u;
    x ^= x << 7; x ^= x >> 18; x += 9003904u;
    x ^= x << 8; x ^= x >> 19; x += 9011823u;
    x ^= x << 9; x ^= x >> 3; x += 9019742u;
    x ^= x << 10; x ^= x >> 4; x += 9027661u;
    x ^= x << 11; x ^= x >> 5; x += 9035580u;
    x ^= x << 12; x ^= x >> 6; x += 9043499u;
    x ^= x << 13; x ^= x >> 7; x += 9051418u;
    x ^= x << 1; x ^= x >> 8; x += 9059337u;
    x ^= x << 2; x ^= x >> 9; x += 9067256u;
    x ^= x << 3; x ^= x >> 10; x += 9075175u;
    x ^= x << 4; x ^= x >> 11; x += 9083094u;
    x ^= x << 5; x ^= x >> 12; x += 9091013u;
    x ^= x << 6; x ^= x >> 13; x += 9098932u;
    x ^= x << 7; x ^= x >> 14; x += 9106851u;
    x ^= x << 8; x ^= x >> 15; x += 9114770u;
    x ^= x << 9; x ^= x >> 16; x += 9122689u;
    x ^= x << 10; x ^= x >> 17; x += 9130608u;
    x ^= x << 11; x ^= x >> 18; x += 9138527u;
    x ^= x << 12; x ^= x >> 19; x += 9146446u;
    x ^= x << 13; x ^= x >> 3; x += 9154365u;
    x ^= x << 1; x ^= x >> 4; x += 9162284u;
    x ^= x << 2; x ^= x >> 5; x += 9170203u;
    x ^= x << 3; x ^= x >> 6; x += 9178122u;
    x ^= x << 4; x ^= x >> 7; x += 9186041u;
    x ^= x << 5; x ^= x >> 8; x += 9193960u;
    x ^= x << 6; x ^= x >> 9; x += 9201879u;
    x ^= x << 7; x ^= x >> 10; x += 9209798u;
    x ^= x << 8; x ^= x >> 11; x += 9217717u;
    x ^= x << 9; x ^= x >> 12; x += 9225636u;
    x ^= x << 10; x ^= x >> 13; x += 9233555u;
    x ^= x << 11; x ^= x >> 14; x += 9241474u;
    x ^= x << 12; x ^= x >> 15; x += 9249393u;
    x ^= x << 13; x ^= x >> 16; x += 9257312u;
    x ^= x << 1; x ^= x >> 17; x += 9265231u;
    x ^= x << 2; x ^= x >> 18; x += 9273150u;
    x ^= x << 3; x ^= x >> 19; x += 9281069u;
    x ^= x << 4; x ^= x >> 3; x += 9288988u;
    x ^= x << 5; x ^= x >> 4; x += 9296907u;
    x ^= x << 6; x ^= x >> 5; x += 9304826u;
    x ^= x << 7; x ^= x >> 6; x += 9312745u;
    x ^= x << 8; x ^= x >> 7; x += 9320664u;
    x ^= x << 9; x ^= x >> 8; x += 9328583u;
    x ^= x << 10; x ^= x >> 9; x += 9336502u;
    x ^= x << 11; x ^= x >> 10; x += 9344421u;
    x ^= x << 12; x ^= x >> 11; x += 9352340u;
    x ^= x << 13; x ^= x >> 12; x += 9360259u;
    x ^= x << 1; x ^= x >> 13; x += 9368178u;
    x ^= x << 2; x ^= x >> 14; x += 9376097u;
    x ^= x << 3; x ^= x >> 15; x += 9384016u;
    x ^= x << 4; x ^= x >> 16; x += 9391935u;
    x ^= x << 5; x ^= x >> 17; x += 9399854u;
    x ^= x << 6; x ^= x >> 18; x += 9407773u;
    x ^= x << 7; x ^= x >> 19; x += 9415692u;
    x ^= x << 8; x ^= x >> 3; x += 9423611u;
    x ^= x << 9; x ^= x >> 4; x += 9431530u;
    x ^= x << 10; x ^= x >> 5; x += 9439449u;
    x ^= x << 11; x ^= x >> 6; x += 9447368u;
    x ^= x << 12; x ^= x >> 7; x += 9455287u;
    x ^= x << 13; x ^= x >> 8; x += 9463206u;
    x ^= x << 1; x ^= x >> 9; x += 9471125u;
    x ^= x << 2; x ^= x >> 10; x += 9479044u;
    x ^= x << 3; x ^= x >> 11; x += 9486963u;
    x ^= x << 4; x ^= x >> 12; x += 9494882u;
    x ^= x << 5; x ^= x >> 13; x += 9502801u;
    x ^= x << 6; x ^= x >> 14; x += 9510720u;
    x ^= x << 7; x ^= x >> 15; x += 9518639u;
    x ^= x << 8; x ^= x >> 16; x += 9526558u;
    x ^= x << 9; x ^= x >> 17; x += 9534477u;
    x ^= x << 10; x ^= x >> 18; x += 9542396u;
    x ^= x << 11; x ^= x >> 19; x += 9550315u;
    x ^= x << 12; x ^= x >> 3; x += 9558234u;
    x ^= x << 13; x ^= x >> 4; x += 9566153u;
    x ^= x << 1; x ^= x >> 5; x += 9574072u;
    x ^= x << 2; x ^= x >> 6; x += 9581991u;
    x ^= x << 3; x ^= x >> 7; x += 9589910u;
    x ^= x << 4; x ^= x >> 8; x += 9597829u;
    x ^= x << 5; x ^= x >> 9; x += 9605748u;
    x ^= x << 6; x ^= x >> 10; x += 9613667u;
    x ^= x << 7; x ^= x >> 11; x += 9621586u;
    x ^= x << 8; x ^= x >> 12; x += 9629505u;
    x ^= x << 9; x ^= x >> 13; x += 9637424u;
    x ^= x << 10; x ^= x >> 14; x += 9645343u;
    x ^= x << 11; x ^= x >> 15; x += 9653262u;
    x ^= x << 12; x ^= x >> 16; x += 9661181u;
    x ^= x << 13; x ^= x >> 17; x += 9669100u;
    x ^= x << 1; x ^= x >> 18; x += 9677019u;
    x ^= x << 2; x ^= x >> 19; x += 9684938u;
    x ^= x << 3; x ^= x >> 3; x += 9692857u;
    x ^= x << 4; x ^= x >> 4; x += 9700776u;
    x ^= x << 5; x ^= x >> 5; x += 9708695u;
    x ^= x << 6; x ^= x >> 6; x += 9716614u;
    x ^= x << 7; x ^= x >> 7; x += 9724533u;
    x ^= x << 8; x ^= x >> 8; x += 9732452u;
    x ^= x << 9; x ^= x >> 9; x += 9740371u;
    x ^= x << 10; x ^= x >> 10; x += 9748290u;
    x ^= x << 11; x ^= x >> 11; x += 9756209u;
    x ^= x << 12; x ^= x >> 12; x += 9764128u;
    x ^= x << 13; x ^= x >> 13; x += 9772047u;
    x ^= x << 1; x ^= x >> 14; x += 9779966u;
    x ^= x << 2; x ^= x >> 15; x += 9787885u;
    x ^= x << 3; x ^= x >> 16; x += 9795804u;
    x ^= x << 4; x ^= x >> 17; x += 9803723u;
    x ^= x << 5; x ^= x >> 18; x += 9811642u;
    x ^= x << 6; x ^= x >> 19; x += 9819561u;
    x ^= x << 7; x ^= x >> 3; x += 9827480u;
    x ^= x << 8; x ^= x >> 4; x += 9835399u;
    x ^= x << 9; x ^= x >> 5; x += 9843318u;
    x ^= x << 10; x ^= x >> 6; x += 9851237u;
    x ^= x << 11; x ^= x >> 7; x += 9859156u;
    x ^= x << 12; x ^= x >> 8; x += 9867075u;
    x ^= x << 13; x ^= x >> 9; x += 9874994u;
    x ^= x << 1; x ^= x >> 10; x += 9882913u;
    x ^= x << 2; x ^= x >> 11; x += 9890832u;
    x ^= x << 3; x ^= x >> 12; x += 9898751u;
    x ^= x << 4; x ^= x >> 13; x += 9906670u;
    x ^= x << 5; x ^= x >> 14; x += 9914589u;
    x ^= x << 6; x ^= x >> 15; x += 9922508u;
    x ^= x << 7; x ^= x >> 16; x += 9930427u;
    x ^= x << 8; x ^= x >> 17; x += 9938346u;
    x ^= x << 9; x ^= x >> 18; x += 9946265u;
    x ^= x << 10; x ^= x >> 19; x += 9954184u;
    x ^= x << 11; x ^= x >> 3; x += 9962103u;
    x ^= x << 12; x ^= x >> 4; x += 9970022u;
    x ^= x << 13; x ^= x >> 5; x += 9977941u;
    x ^= x << 1; x ^= x >> 6; x += 9985860u;
    x ^= x << 2; x ^= x >> 7; x += 9993779u;
    x ^= x << 3; x ^= x >> 8; x += 10001698u;
    x ^= x << 4; x ^= x >> 9; x += 10009617u;
    x ^= x << 5; x ^= x >> 10; x += 10017536u;
    x ^= x << 6; x ^= x >> 11; x += 10025455u;
    x ^= x << 7; x ^= x >> 12; x += 10033374u;
    x ^= x << 8; x ^= x >> 13; x += 10041293u;
    x ^= x << 9; x ^= x >> 14; x += 10049212u;
    x ^= x << 10; x ^= x >> 15; x += 10057131u;
    x ^= x << 11; x ^= x >> 16; x += 10065050u;
    x ^= x << 12; x ^= x >> 17; x += 10072969u;
    x ^= x << 13; x ^= x >> 18; x += 10080888u;
    x ^= x << 1; x ^= x >> 19; x += 10088807u;
    x ^= x << 2; x ^= x >> 3; x += 10096726u;
    x ^= x << 3; x ^= x >> 4; x += 10104645u;
    x ^= x << 4; x ^= x >> 5; x += 10112564u;
    x ^= x << 5; x ^= x >> 6; x += 10120483u;
    x ^= x << 6; x ^= x >> 7; x += 10128402u;
    x ^= x << 7; x ^= x >> 8; x += 10136321u;
    x ^= x << 8; x ^= x >> 9; x += 10144240u;
    x ^= x << 9; x ^= x >> 10; x += 10152159u;
    x ^= x << 10; x ^= x >> 11; x += 10160078u;
    x ^= x << 11; x ^= x >> 12; x += 10167997u;
    x ^= x << 12; x ^= x >> 13; x += 10175916u;
    x ^= x << 13; x ^= x >> 14; x += 10183835u;
    x ^= x << 1; x ^= x >> 15; x += 10191754u;
    x ^= x << 2; x ^= x >> 16; x += 10199673u;
    x ^= x << 3; x ^= x >> 17; x += 10207592u;
    x ^= x << 4; x ^= x >> 18; x += 10215511u;
    x ^= x << 5; x ^= x >> 19; x += 10223430u;
    x ^= x << 6; x ^= x >> 3; x += 10231349u;
    x ^= x << 7; x ^= x >> 4; x += 10239268u;
    x ^= x << 8; x ^= x >> 5; x += 10247187u;
    x ^= x << 9; x ^= x >> 6; x += 10255106u;
    x ^= x << 10; x ^= x >> 7; x += 10263025u;
    x ^= x << 11; x ^= x >> 8; x += 10270944u;
    x ^= x << 12; x ^= x >> 9; x += 10278863u;
    x ^= x << 13; x ^= x >> 10; x += 10286782u;
    x ^= x << 1; x ^= x >> 11; x += 10294701u;
    x ^= x << 2; x ^= x >> 12; x += 10302620u;
    x ^= x << 3; x ^= x >> 13; x += 10310539u;
    x ^= x << 4; x ^= x >> 14; x += 10318458u;
    x ^= x << 5; x ^= x >> 15; x += 10326377u;
    x ^= x << 6; x ^= x >> 16; x += 10334296u;
    x ^= x << 7; x ^= x >> 17; x += 10342215u;
    x ^= x << 8; x ^= x >> 18; x += 10350134u;
    x ^= x << 9; x ^= x >> 19; x += 10358053u;
    x ^= x << 10; x ^= x >> 3; x += 10365972u;
    x ^= x << 11; x ^= x >> 4; x += 10373891u;
    x ^= x << 12; x ^= x >> 5; x += 10381810u;
    x ^= x << 13; x ^= x >> 6; x += 10389729u;
    x ^= x << 1; x ^= x >> 7; x += 10397648u;
    x ^= x << 2; x ^= x >> 8; x += 10405567u;
    x ^= x << 3; x ^= x >> 9; x += 10413486u;
    x ^= x << 4; x ^= x >> 10; x += 10421405u;
    x ^= x << 5; x ^= x >> 11; x += 10429324u;
    x ^= x << 6; x ^= x >> 12; x += 10437243u;
    x ^= x << 7; x ^= x >> 13; x += 10445162u;
    x ^= x << 8; x ^= x >> 14; x += 10453081u;
    x ^= x << 9; x ^= x >> 15; x += 10461000u;
    x ^= x << 10; x ^= x >> 16; x += 10468919u;
    x ^= x << 11; x ^= x >> 17; x += 10476838u;
    x ^= x << 12; x ^= x >> 18; x += 10484757u;
    x ^= x << 13; x ^= x >> 19; x += 10492676u;
    x ^= x << 1; x ^= x >> 3; x += 10500595u;
    x ^= x << 2; x ^= x >> 4; x += 10508514u;
    x ^= x << 3; x ^= x >> 5; x += 10516433u;
    x ^= x << 4; x ^= x >> 6; x += 10524352u;
    x ^= x << 5; x ^= x >> 7; x += 10532271u;
    x ^= x << 6; x ^= x >> 8; x += 10540190u;
    x ^= x << 7; x ^= x >> 9; x += 10548109u;
    x ^= x << 8; x ^= x >> 10; x += 10556028u;
    x ^= x << 9; x ^= x >> 11; x += 10563947u;
    x ^= x << 10; x ^= x >> 12; x += 10571866u;
    x ^= x << 11; x ^= x >> 13; x += 10579785u;
    x ^= x << 12; x ^= x >> 14; x += 10587704u;
    x ^= x << 13; x ^= x >> 15; x += 10595623u;
    x ^= x << 1; x ^= x >> 16; x += 10603542u;
    x ^= x << 2; x ^= x >> 17; x += 10611461u;
    x ^= x << 3; x ^= x >> 18; x += 10619380u;
    x ^= x << 4; x ^= x >> 19; x += 10627299u;
    x ^= x << 5; x ^= x >> 3; x += 10635218u;
    x ^= x << 6; x ^= x >> 4; x += 10643137u;
    x ^= x << 7; x ^= x >> 5; x += 10651056u;
    x ^= x << 8; x ^= x >> 6; x += 10658975u;
    x ^= x << 9; x ^= x >> 7; x += 10666894u;
    x ^= x << 10; x ^= x >> 8; x += 10674813u;
    x ^= x << 11; x ^= x >> 9; x += 10682732u;
    x ^= x << 12; x ^= x >> 10; x += 10690651u;
    x ^= x << 13; x ^= x >> 11; x += 10698570u;
    x ^= x << 1; x ^= x >> 12; x += 10706489u;
    x ^= x << 2; x ^= x >> 13; x += 10714408u;
    x ^= x << 3; x ^= x >> 14; x += 10722327u;
    x ^= x << 4; x ^= x >> 15; x += 10730246u;
    x ^= x << 5; x ^= x >> 16; x += 10738165u;
    x ^= x << 6; x ^= x >> 17; x += 10746084u;
    x ^= x << 7; x ^= x >> 18; x += 10754003u;
    x ^= x << 8; x ^= x >> 19; x += 10761922u;
    x ^= x << 9; x ^= x >> 3; x += 10769841u;
    x ^= x << 10; x ^= x >> 4; x += 10777760u;
    x ^= x << 11; x ^= x >> 5; x += 10785679u;
    x ^= x << 12; x ^= x >> 6; x += 10793598u;
    x ^= x << 13; x ^= x >> 7; x += 10801517u;
    x ^= x << 1; x ^= x >> 8; x += 10809436u;
    x ^= x << 2; x ^= x >> 9; x += 10817355u;
    x ^= x << 3; x ^= x >> 10; x += 10825274u;
    x ^= x << 4; x ^= x >> 11; x += 10833193u;
    x ^= x << 5; x ^= x >> 12; x += 10841112u;
    x ^= x << 6; x ^= x >> 13; x += 10849031u;
    x ^= x << 7; x ^= x >> 14; x += 10856950u;
    x ^= x << 8; x ^= x >> 15; x += 10864869u;
    x ^= x << 9; x ^= x >> 16; x += 10872788u;
    x ^= x << 10; x ^= x >> 17; x += 10880707u;
    x ^= x << 11; x ^= x >> 18; x += 10888626u;
    x ^= x << 12; x ^= x >> 19; x += 10896545u;
    x ^= x << 13; x ^= x >> 3; x += 10904464u;
    x ^= x << 1; x ^= x >> 4; x += 10912383u;
    x ^= x << 2; x ^= x >> 5; x += 10920302u;
    x ^= x << 3; x ^= x >> 6; x += 10928221u;
    x ^= x << 4; x ^= x >> 7; x += 10936140u;
    x ^= x << 5; x ^= x >> 8; x += 10944059u;
    x ^= x << 6; x ^= x >> 9; x += 10951978u;
    x ^= x << 7; x ^= x >> 10; x += 10959897u;
    x ^= x << 8; x ^= x >> 11; x += 10967816u;
    x ^= x << 9; x ^= x >> 12; x += 10975735u;
    x ^= x << 10; x ^= x >> 13; x += 10983654u;
    x ^= x << 11; x ^= x >> 14; x += 10991573u;
    x ^= x << 12; x ^= x >> 15; x += 10999492u;
    x ^= x << 13; x ^= x >> 16; x += 11007411u;
    x ^= x << 1; x ^= x >> 17; x += 11015330u;
    x ^= x << 2; x ^= x >> 18; x += 11023249u;
    x ^= x << 3; x ^= x >> 19; x += 11031168u;
    x ^= x << 4; x ^= x >> 3; x += 11039087u;
    x ^= x << 5; x ^= x >> 4; x += 11047006u;
    x ^= x << 6; x ^= x >> 5; x += 11054925u;
    x ^= x << 7; x ^= x >> 6; x += 11062844u;
    x ^= x << 8; x ^= x >> 7; x += 11070763u;
    x ^= x << 9; x ^= x >> 8; x += 11078682u;
    x ^= x << 10; x ^= x >> 9; x += 11086601u;
    x ^= x << 11; x ^= x >> 10; x += 11094520u;
    x ^= x << 12; x ^= x >> 11; x += 11102439u;
    x ^= x << 13; x ^= x >> 12; x += 11110358u;
    x ^= x << 1; x ^= x >> 13; x += 11118277u;
    x ^= x << 2; x ^= x >> 14; x += 11126196u;
    x ^= x << 3; x ^= x >> 15; x += 11134115u;
    x ^= x << 4; x ^= x >> 16; x += 11142034u;
    x ^= x << 5; x ^= x >> 17; x += 11149953u;
    x ^= x << 6; x ^= x >> 18; x += 11157872u;
    x ^= x << 7; x ^= x >> 19; x += 11165791u;
    x ^= x << 8; x ^= x >> 3; x += 11173710u;
    x ^= x << 9; x ^= x >> 4; x += 11181629u;
    x ^= x << 10; x ^= x >> 5; x += 11189548u;
    x ^= x << 11; x ^= x >> 6; x += 11197467u;
    x ^= x << 12; x ^= x >> 7; x += 11205386u;
    x ^= x << 13; x ^= x >> 8; x += 11213305u;
    x ^= x << 1; x ^= x >> 9; x += 11221224u;
    x ^= x << 2; x ^= x >> 10; x += 11229143u;
    x ^= x << 3; x ^= x >> 11; x += 11237062u;
    x ^= x << 4; x ^= x >> 12; x += 11244981u;
    x ^= x << 5; x ^= x >> 13; x += 11252900u;
    x ^= x << 6; x ^= x >> 14; x += 11260819u;
    x ^= x << 7; x ^= x >> 15; x += 11268738u;
    x ^= x << 8; x ^= x >> 16; x += 11276657u;
    x ^= x << 9; x ^= x >> 17; x += 11284576u;
    x ^= x << 10; x ^= x >> 18; x += 11292495u;
    x ^= x << 11; x ^= x >> 19; x += 11300414u;
    x ^= x << 12; x ^= x >> 3; x += 11308333u;
    x ^= x << 13; x ^= x >> 4; x += 11316252u;
    x ^= x << 1; x ^= x >> 5; x += 11324171u;
    x ^= x << 2; x ^= x >> 6; x += 11332090u;
    x ^= x << 3; x ^= x >> 7; x += 11340009u;
    x ^= x << 4; x ^= x >> 8; x += 11347928u;
    x ^= x << 5; x ^= x >> 9; x += 11355847u;
    x ^= x << 6; x ^= x >> 10; x += 11363766u;
    x ^= x << 7; x ^= x >> 11; x += 11371685u;
    x ^= x << 8; x ^= x >> 12; x += 11379604u;
    x ^= x << 9; x ^= x >> 13; x += 11387523u;
    x ^= x << 10; x ^= x >> 14; x += 11395442u;
    x ^= x << 11; x ^= x >> 15; x += 11403361u;
    x ^= x << 12; x ^= x >> 16; x += 11411280u;
    x ^= x << 13; x ^= x >> 17; x += 11419199u;
    x ^= x << 1; x ^= x >> 18; x += 11427118u;
    x ^= x << 2; x ^= x >> 19; x += 11435037u;
    x ^= x << 3; x ^= x >> 3; x += 11442956u;
    x ^= x << 4; x ^= x >> 4; x += 11450875u;
    x ^= x << 5; x ^= x >> 5; x += 11458794u;
    x ^= x << 6; x ^= x >> 6; x += 11466713u;
    x ^= x << 7; x ^= x >> 7; x += 11474632u;
    x ^= x << 8; x ^= x >> 8; x += 11482551u;
    x ^= x << 9; x ^= x >> 9; x += 11490470u;
    x ^= x << 10; x ^= x >> 10; x += 11498389u;
    x ^= x << 11; x ^= x >> 11; x += 11506308u;
    x ^= x << 12; x ^= x >> 12; x += 11514227u;
    x ^= x << 13; x ^= x >> 13; x += 11522146u;
    x ^= x << 1; x ^= x >> 14; x += 11530065u;
    x ^= x << 2; x ^= x >> 15; x += 11537984u;
    x ^= x << 3; x ^= x >> 16; x += 11545903u;
    x ^= x << 4; x ^= x >> 17; x += 11553822u;
    x ^= x << 5; x ^= x >> 18; x += 11561741u;
    x ^= x << 6; x ^= x >> 19; x += 11569660u;
    x ^= x << 7; x ^= x >> 3; x += 11577579u;
    x ^= x << 8; x ^= x >> 4; x += 11585498u;
    x ^= x << 9; x ^= x >> 5; x += 11593417u;
    x ^= x << 10; x ^= x >> 6; x += 11601336u;
    x ^= x << 11; x ^= x >> 7; x += 11609255u;
    x ^= x << 12; x ^= x >> 8; x += 11617174u;
    x ^= x << 13; x ^= x >> 9; x += 11625093u;
    x ^= x << 1; x ^= x >> 10; x += 11633012u;
    x ^= x << 2; x ^= x >> 11; x += 11640931u;
    x ^= x << 3; x ^= x >> 12; x += 11648850u;
    x ^= x << 4; x ^= x >> 13; x += 11656769u;
    x ^= x << 5; x ^= x >> 14; x += 11664688u;
    x ^= x << 6; x ^= x >> 15; x += 11672607u;
    x ^= x << 7; x ^= x >> 16; x += 11680526u;
    x ^= x << 8; x ^= x >> 17; x += 11688445u;
    x ^= x << 9; x ^= x >> 18; x += 11696364u;
    x ^= x << 10; x ^= x >> 19; x += 11704283u;
    x ^= x << 11; x ^= x >> 3; x += 11712202u;
    x ^= x << 12; x ^= x >> 4; x += 11720121u;
    x ^= x << 13; x ^= x >> 5; x += 11728040u;
    x ^= x << 1; x ^= x >> 6; x += 11735959u;
    x ^= x << 2; x ^= x >> 7; x += 11743878u;
    x ^= x << 3; x ^= x >> 8; x += 11751797u;
    x ^= x << 4; x ^= x >> 9; x += 11759716u;
    x ^= x << 5; x ^= x >> 10; x += 11767635u;
    x ^= x << 6; x ^= x >> 11; x += 11775554u;
    x ^= x << 7; x ^= x >> 12; x += 11783473u;
    x ^= x << 8; x ^= x >> 13; x += 11791392u;
    x ^= x << 9; x ^= x >> 14; x += 11799311u;
    x ^= x << 10; x ^= x >> 15; x += 11807230u;
    x ^= x << 11; x ^= x >> 16; x += 11815149u;
    x ^= x << 12; x ^= x >> 17; x += 11823068u;
    x ^= x << 13; x ^= x >> 18; x += 11830987u;
    x ^= x << 1; x ^= x >> 19; x += 11838906u;
    x ^= x << 2; x ^= x >> 3; x += 11846825u;
    x ^= x << 3; x ^= x >> 4; x += 11854744u;
    x ^= x << 4; x ^= x >> 5; x += 11862663u;
    x ^= x << 5; x ^= x >> 6; x += 11870582u;
    x ^= x << 6; x ^= x >> 7; x += 11878501u;
    x ^= x << 7; x ^= x >> 8; x += 11886420u;
    x ^= x << 8; x ^= x >> 9; x += 11894339u;
    x ^= x << 9; x ^= x >> 10; x += 11902258u;
    x ^= x << 10; x ^= x >> 11; x += 11910177u;
    x ^= x << 11; x ^= x >> 12; x += 11918096u;
    x ^= x << 12; x ^= x >> 13; x += 11926015u;
    x ^= x << 13; x ^= x >> 14; x += 11933934u;
    x ^= x << 1; x ^= x >> 15; x += 11941853u;
    x ^= x << 2; x ^= x >> 16; x += 11949772u;
    x ^= x << 3; x ^= x >> 17; x += 11957691u;
    x ^= x << 4; x ^= x >> 18; x += 11965610u;
    x ^= x << 5; x ^= x >> 19; x += 11973529u;
    x ^= x << 6; x ^= x >> 3; x += 11981448u;
    x ^= x << 7; x ^= x >> 4; x += 11989367u;
    x ^= x << 8; x ^= x >> 5; x += 11997286u;
    x ^= x << 9; x ^= x >> 6; x += 12005205u;
    x ^= x << 10; x ^= x >> 7; x += 12013124u;
    x ^= x << 11; x ^= x >> 8; x += 12021043u;
    x ^= x << 12; x ^= x >> 9; x += 12028962u;
    x ^= x << 13; x ^= x >> 10; x += 12036881u;
    x ^= x << 1; x ^= x >> 11; x += 12044800u;
    x ^= x << 2; x ^= x >> 12; x += 12052719u;
    x ^= x << 3; x ^= x >> 13; x += 12060638u;
    x ^= x << 4; x ^= x >> 14; x += 12068557u;
    x ^= x << 5; x ^= x >> 15; x += 12076476u;
    x ^= x << 6; x ^= x >> 16; x += 12084395u;
    x ^= x << 7; x ^= x >> 17; x += 12092314u;
    x ^= x << 8; x ^= x >> 18; x += 12100233u;
    x ^= x << 9; x ^= x >> 19; x += 12108152u;
    x ^= x << 10; x ^= x >> 3; x += 12116071u;
    x ^= x << 11; x ^= x >> 4; x += 12123990u;
    x ^= x << 12; x ^= x >> 5; x += 12131909u;
    x ^= x << 13; x ^= x >> 6; x += 12139828u;
    x ^= x << 1; x ^= x >> 7; x += 12147747u;
    x ^= x << 2; x ^= x >> 8; x += 12155666u;
    x ^= x << 3; x ^= x >> 9; x += 12163585u;
    x ^= x << 4; x ^= x >> 10; x += 12171504u;
    x ^= x << 5; x ^= x >> 11; x += 12179423u;
    x ^= x << 6; x ^= x >> 12; x += 12187342u;
    x ^= x << 7; x ^= x >> 13; x += 12195261u;
    x ^= x << 8; x ^= x >> 14; x += 12203180u;
    x ^= x << 9; x ^= x >> 15; x += 12211099u;
    x ^= x << 10; x ^= x >> 16; x += 12219018u;
    x ^= x << 11; x ^= x >> 17; x += 12226937u;
    x ^= x << 12; x ^= x >> 18; x += 12234856u;
    x ^= x << 13; x ^= x >> 19; x += 12242775u;
    x ^= x << 1; x ^= x >> 3; x += 12250694u;
    x ^= x << 2; x ^= x >> 4; x += 12258613u;
    x ^= x << 3; x ^= x >> 5; x += 12266532u;
    x ^= x << 4; x ^= x >> 6; x += 12274451u;
    x ^= x << 5; x ^= x >> 7; x += 12282370u;
    x ^= x << 6; x ^= x >> 8; x += 12290289u;
    x ^= x << 7; x ^= x >> 9; x += 12298208u;
    x ^= x << 8; x ^= x >> 10; x += 12306127u;
    x ^= x << 9; x ^= x >> 11; x += 12314046u;
    x ^= x << 10; x ^= x >> 12; x += 12321965u;
    x ^= x << 11; x ^= x >> 13; x += 12329884u;
    x ^= x << 12; x ^= x >> 14; x += 12337803u;
    x ^= x << 13; x ^= x >> 15; x += 12345722u;
    x ^= x << 1; x ^= x >> 16; x += 12353641u;
    x ^= x << 2; x ^= x >> 17; x += 12361560u;
    x ^= x << 3; x ^= x >> 18; x += 12369479u;
    x ^= x << 4; x ^= x >> 19; x += 12377398u;
    x ^= x << 5; x ^= x >> 3; x += 12385317u;
    x ^= x << 6; x ^= x >> 4; x += 12393236u;
    x ^= x << 7; x ^= x >> 5; x += 12401155u;
    x ^= x << 8; x ^= x >> 6; x += 12409074u;
    x ^= x << 9; x ^= x >> 7; x += 12416993u;
    x ^= x << 10; x ^= x >> 8; x += 12424912u;
    x ^= x << 11; x ^= x >> 9; x += 12432831u;
    x ^= x << 12; x ^= x >> 10; x += 12440750u;
    x ^= x << 13; x ^= x >> 11; x += 12448669u;
    x ^= x << 1; x ^= x >> 12; x += 12456588u;
    x ^= x << 2; x ^= x >> 13; x += 12464507u;
    x ^= x << 3; x ^= x >> 14; x += 12472426u;
    x ^= x << 4; x ^= x >> 15; x += 12480345u;
    x ^= x << 5; x ^= x >> 16; x += 12488264u;
    x ^= x << 6; x ^= x >> 17; x += 12496183u;
    x ^= x << 7; x ^= x >> 18; x += 12504102u;
    x ^= x << 8; x ^= x >> 19; x += 12512021u;
    x ^= x << 9; x ^= x >> 3; x += 12519940u;
    x ^= x << 10; x ^= x >> 4; x += 12527859u;
    x ^= x << 11; x ^= x >> 5; x += 12535778u;
    x ^= x << 12; x ^= x >> 6; x += 12543697u;
    x ^= x << 13; x ^= x >> 7; x += 12551616u;
    x ^= x << 1; x ^= x >> 8; x += 12559535u;
    x ^= x << 2; x ^= x >> 9; x += 12567454u;
    x ^= x << 3; x ^= x >> 10; x += 12575373u;
    x ^= x << 4; x ^= x >> 11; x += 12583292u;
    x ^= x << 5; x ^= x >> 12; x += 12591211u;
    x ^= x << 6; x ^= x >> 13; x += 12599130u;
    x ^= x << 7; x ^= x >> 14; x += 12607049u;
    x ^= x << 8; x ^= x >> 15; x += 12614968u;
    x ^= x << 9; x ^= x >> 16; x += 12622887u;
    x ^= x << 10; x ^= x >> 17; x += 12630806u;
    x ^= x << 11; x ^= x >> 18; x += 12638725u;
    x ^= x << 12; x ^= x >> 19; x += 12646644u;
    x ^= x << 13; x ^= x >> 3; x += 12654563u;
    x ^= x << 1; x ^= x >> 4; x += 12662482u;
    x ^= x << 2; x ^= x >> 5; x += 12670401u;
    x ^= x << 3; x ^= x >> 6; x += 12678320u;
    x ^= x << 4; x ^= x >> 7; x += 12686239u;
    x ^= x << 5; x ^= x >> 8; x += 12694158u;
    x ^= x << 6; x ^= x >> 9; x += 12702077u;
    x ^= x << 7; x ^= x >> 10; x += 12709996u;
    x ^= x << 8; x ^= x >> 11; x += 12717915u;
    x ^= x << 9; x ^= x >> 12; x += 12725834u;
    x ^= x << 10; x ^= x >> 13; x += 12733753u;
    x ^= x << 11; x ^= x >> 14; x += 12741672u;
    x ^= x << 12; x ^= x >> 15; x += 12749591u;
    x ^= x << 13; x ^= x >> 16; x += 12757510u;
    x ^= x << 1; x ^= x >> 17; x += 12765429u;
    x ^= x << 2; x ^= x >> 18; x += 12773348u;
    x ^= x << 3; x ^= x >> 19; x += 12781267u;
    x ^= x << 4; x ^= x >> 3; x += 12789186u;
    x ^= x << 5; x ^= x >> 4; x += 12797105u;
    x ^= x << 6; x ^= x >> 5; x += 12805024u;
    x ^= x << 7; x ^= x >> 6; x += 12812943u;
    x ^= x << 8; x ^= x >> 7; x += 12820862u;
    x ^= x << 9; x ^= x >> 8; x += 12828781u;
    x ^= x << 10; x ^= x >> 9; x += 12836700u;
    x ^= x << 11; x ^= x >> 10; x += 12844619u;
    x ^= x << 12; x ^= x >> 11; x += 12852538u;
    x ^= x << 13; x ^= x >> 12; x += 12860457u;
    x ^= x << 1; x ^= x >> 13; x += 12868376u;
    x ^= x << 2; x ^= x >> 14; x += 12876295u;
    x ^= x << 3; x ^= x >> 15; x += 12884214u;
    x ^= x << 4; x ^= x >> 16; x += 12892133u;
    x ^= x << 5; x ^= x >> 17; x += 12900052u;
    x ^= x << 6; x ^= x >> 18; x += 12907971u;
    x ^= x << 7; x ^= x >> 19; x += 12915890u;
    x ^= x << 8; x ^= x >> 3; x += 12923809u;
    x ^= x << 9; x ^= x >> 4; x += 12931728u;
    x ^= x << 10; x ^= x >> 5; x += 12939647u;
    x ^= x << 11; x ^= x >> 6; x += 12947566u;
    x ^= x << 12; x ^= x >> 7; x += 12955485u;
    x ^= x << 13; x ^= x >> 8; x += 12963404u;
    x ^= x << 1; x ^= x >> 9; x += 12971323u;
    x ^= x << 2; x ^= x >> 10; x += 12979242u;
    x ^= x << 3; x ^= x >> 11; x += 12987161u;
    x ^= x << 4; x ^= x >> 12; x += 12995080u;
    x ^= x << 5; x ^= x >> 13; x += 13002999u;
    x ^= x << 6; x ^= x >> 14; x += 13010918u;
    x ^= x << 7; x ^= x >> 15; x += 13018837u;
    x ^= x << 8; x ^= x >> 16; x += 13026756u;
    x ^= x << 9; x ^= x >> 17; x += 13034675u;
    x ^= x << 10; x ^= x >> 18; x += 13042594u;
    x ^= x << 11; x ^= x >> 19; x += 13050513u;
    x ^= x << 12; x ^= x >> 3; x += 13058432u;
    x ^= x << 13; x ^= x >> 4; x += 13066351u;
    x ^= x << 1; x ^= x >> 5; x += 13074270u;
    x ^= x << 2; x ^= x >> 6; x += 13082189u;
    x ^= x << 3; x ^= x >> 7; x += 13090108u;
    x ^= x << 4; x ^= x >> 8; x += 13098027u;
    x ^= x << 5; x ^= x >> 9; x += 13105946u;
    x ^= x << 6; x ^= x >> 10; x += 13113865u;
    x ^= x << 7; x ^= x >> 11; x += 13121784u;
    x ^= x << 8; x ^= x >> 12; x += 13129703u;
    x ^= x << 9; x ^= x >> 13; x += 13137622u;
    x ^= x << 10; x ^= x >> 14; x += 13145541u;
    x ^= x << 11; x ^= x >> 15; x += 13153460u;
    x ^= x << 12; x ^= x >> 16; x += 13161379u;
    x ^= x << 13; x ^= x >> 17; x += 13169298u;
    x ^= x << 1; x ^= x >> 18; x += 13177217u;
    x ^= x << 2; x ^= x >> 19; x += 13185136u;
    x ^= x << 3; x ^= x >> 3; x += 13193055u;
    x ^= x << 4; x ^= x >> 4; x += 13200974u;
    x ^= x << 5; x ^= x >> 5; x += 13208893u;
    x ^= x << 6; x ^= x >> 6; x += 13216812u;
    x ^= x << 7; x ^= x >> 7; x += 13224731u;
    x ^= x << 8; x ^= x >> 8; x += 13232650u;
    x ^= x << 9; x ^= x >> 9; x += 13240569u;
    x ^= x << 10; x ^= x >> 10; x += 13248488u;
    x ^= x << 11; x ^= x >> 11; x += 13256407u;
    x ^= x << 12; x ^= x >> 12; x += 13264326u;
    x ^= x << 13; x ^= x >> 13; x += 13272245u;
    x ^= x << 1; x ^= x >> 14; x += 13280164u;
    x ^= x << 2; x ^= x >> 15; x += 13288083u;
    x ^= x << 3; x ^= x >> 16; x += 13296002u;
    x ^= x << 4; x ^= x >> 17; x += 13303921u;
    x ^= x << 5; x ^= x >> 18; x += 13311840u;
    x ^= x << 6; x ^= x >> 19; x += 13319759u;
    x ^= x << 7; x ^= x >> 3; x += 13327678u;
    x ^= x << 8; x ^= x >> 4; x += 13335597u;
    x ^= x << 9; x ^= x >> 5; x += 13343516u;
    x ^= x << 10; x ^= x >> 6; x += 13351435u;
    x ^= x << 11; x ^= x >> 7; x += 13359354u;
    x ^= x << 12; x ^= x >> 8; x += 13367273u;
    x ^= x << 13; x ^= x >> 9; x += 13375192u;
    x ^= x << 1; x ^= x >> 10; x += 13383111u;
    x ^= x << 2; x ^= x >> 11; x += 13391030u;
    x ^= x << 3; x ^= x >> 12; x += 13398949u;
    x ^= x << 4; x ^= x >> 13; x += 13406868u;
    x ^= x << 5; x ^= x >> 14; x += 13414787u;
    x ^= x << 6; x ^= x >> 15; x += 13422706u;
    x ^= x << 7; x ^= x >> 16; x += 13430625u;
    x ^= x << 8; x ^= x >> 17; x += 13438544u;
    x ^= x << 9; x ^= x >> 18; x += 13446463u;
    x ^= x << 10; x ^= x >> 19; x += 13454382u;
    x ^= x << 11; x ^= x >> 3; x += 13462301u;
    x ^= x << 12; x ^= x >> 4; x += 13470220u;
    x ^= x << 13; x ^= x >> 5; x += 13478139u;
    x ^= x << 1; x ^= x >> 6; x += 13486058u;
    x ^= x << 2; x ^= x >> 7; x += 13493977u;
    x ^= x << 3; x ^= x >> 8; x += 13501896u;
    x ^= x << 4; x ^= x >> 9; x += 13509815u;
    x ^= x << 5; x ^= x >> 10; x += 13517734u;
    x ^= x << 6; x ^= x >> 11; x += 13525653u;
    x ^= x << 7; x ^= x >> 12; x += 13533572u;
    x ^= x << 8; x ^= x >> 13; x += 13541491u;
    x ^= x << 9; x ^= x >> 14; x += 13549410u;
    x ^= x << 10; x ^= x >> 15; x += 13557329u;
    x ^= x << 11; x ^= x >> 16; x += 13565248u;
    x ^= x << 12; x ^= x >> 17; x += 13573167u;
    x ^= x << 13; x ^= x >> 18; x += 13581086u;
    x ^= x << 1; x ^= x >> 19; x += 13589005u;
    x ^= x << 2; x ^= x >> 3; x += 13596924u;
    x ^= x << 3; x ^= x >> 4; x += 13604843u;
    x ^= x << 4; x ^= x >> 5; x += 13612762u;
    x ^= x << 5; x ^= x >> 6; x += 13620681u;
    x ^= x << 6; x ^= x >> 7; x += 13628600u;
    x ^= x << 7; x ^= x >> 8; x += 13636519u;
    x ^= x << 8; x ^= x >> 9; x += 13644438u;
    x ^= x << 9; x ^= x >> 10; x += 13652357u;
    x ^= x << 10; x ^= x >> 11; x += 13660276u;
    x ^= x << 11; x ^= x >> 12; x += 13668195u;
    x ^= x << 12; x ^= x >> 13; x += 13676114u;
    x ^= x << 13; x ^= x >> 14; x += 13684033u;
    x ^= x << 1; x ^= x >> 15; x += 13691952u;
    x ^= x << 2; x ^= x >> 16; x += 13699871u;
    x ^= x << 3; x ^= x >> 17; x += 13707790u;
    x ^= x << 4; x ^= x >> 18; x += 13715709u;
    x ^= x << 5; x ^= x >> 19; x += 13723628u;
    x ^= x << 6; x ^= x >> 3; x += 13731547u;
    x ^= x << 7; x ^= x >> 4; x += 13739466u;
    x ^= x << 8; x ^= x >> 5; x += 13747385u;
    x ^= x << 9; x ^= x >> 6; x += 13755304u;
    x ^= x << 10; x ^= x >> 7; x += 13763223u;
    x ^= x << 11; x ^= x >> 8; x += 13771142u;
    x ^= x << 12; x ^= x >> 9; x += 13779061u;
    x ^= x << 13; x ^= x >> 10; x += 13786980u;
    x ^= x << 1; x ^= x >> 11; x += 13794899u;
    x ^= x << 2; x ^= x >> 12; x += 13802818u;
    x ^= x << 3; x ^= x >> 13; x += 13810737u;
    x ^= x << 4; x ^= x >> 14; x += 13818656u;
    x ^= x << 5; x ^= x >> 15; x += 13826575u;
    x ^= x << 6; x ^= x >> 16; x += 13834494u;
    x ^= x << 7; x ^= x >> 17; x += 13842413u;
    x ^= x << 8; x ^= x >> 18; x += 13850332u;
    x ^= x << 9; x ^= x >> 19; x += 13858251u;
    x ^= x << 10; x ^= x >> 3; x += 13866170u;
    x ^= x << 11; x ^= x >> 4; x += 13874089u;
    x ^= x << 12; x ^= x >> 5; x += 13882008u;
    x ^= x << 13; x ^= x >> 6; x += 13889927u;
    x ^= x << 1; x ^= x >> 7; x += 13897846u;
    x ^= x << 2; x ^= x >> 8; x += 13905765u;
    x ^= x << 3; x ^= x >> 9; x += 13913684u;
    x ^= x << 4; x ^= x >> 10; x += 13921603u;
    x ^= x << 5; x ^= x >> 11; x += 13929522u;
    x ^= x << 6; x ^= x >> 12; x += 13937441u;
    x ^= x << 7; x ^= x >> 13; x += 13945360u;
    x ^= x << 8; x ^= x >> 14; x += 13953279u;
    x ^= x << 9; x ^= x >> 15; x += 13961198u;
    x ^= x << 10; x ^= x >> 16; x += 13969117u;
    x ^= x << 11; x ^= x >> 17; x += 13977036u;
    x ^= x << 12; x ^= x >> 18; x += 13984955u;
    x ^= x << 13; x ^= x >> 19; x += 13992874u;
    x ^= x << 1; x ^= x >> 3; x += 14000793u;
    x ^= x << 2; x ^= x >> 4; x += 14008712u;
    x ^= x << 3; x ^= x >> 5; x += 14016631u;
    x ^= x << 4; x ^= x >> 6; x += 14024550u;
    x ^= x << 5; x ^= x >> 7; x += 14032469u;
    x ^= x << 6; x ^= x >> 8; x += 14040388u;
    x ^= x << 7; x ^= x >> 9; x += 14048307u;
    x ^= x << 8; x ^= x >> 10; x += 14056226u;
    x ^= x << 9; x ^= x >> 11; x += 14064145u;
    x ^= x << 10; x ^= x >> 12; x += 14072064u;
    x ^= x << 11; x ^= x >> 13; x += 14079983u;
    x ^= x << 12; x ^= x >> 14; x += 14087902u;
    x ^= x << 13; x ^= x >> 15; x += 14095821u;
    x ^= x << 1; x ^= x >> 16; x += 14103740u;
    x ^= x << 2; x ^= x >> 17; x += 14111659u;
    x ^= x << 3; x ^= x >> 18; x += 14119578u;
    x ^= x << 4; x ^= x >> 19; x += 14127497u;
    x ^= x << 5; x ^= x >> 3; x += 14135416u;
    x ^= x << 6; x ^= x >> 4; x += 14143335u;
    x ^= x << 7; x ^= x >> 5; x += 14151254u;
    x ^= x << 8; x ^= x >> 6; x += 14159173u;
    x ^= x << 9; x ^= x >> 7; x += 14167092u;
    x ^= x << 10; x ^= x >> 8; x += 14175011u;
    x ^= x << 11; x ^= x >> 9; x += 14182930u;
    x ^= x << 12; x ^= x >> 10; x += 14190849u;
    x ^= x << 13; x ^= x >> 11; x += 14198768u;
    x ^= x << 1; x ^= x >> 12; x += 14206687u;
    x ^= x << 2; x ^= x >> 13; x += 14214606u;
    x ^= x << 3; x ^= x >> 14; x += 14222525u;
    x ^= x << 4; x ^= x >> 15; x += 14230444u;
    x ^= x << 5; x ^= x >> 16; x += 14238363u;
    x ^= x << 6; x ^= x >> 17; x += 14246282u;
    x ^= x << 7; x ^= x >> 18; x += 14254201u;
    x ^= x << 8; x ^= x >> 19; x += 14262120u;
    x ^= x << 9; x ^= x >> 3; x += 14270039u;
    x ^= x << 10; x ^= x >> 4; x += 14277958u;
    x ^= x << 11; x ^= x >> 5; x += 14285877u;
    x ^= x << 12; x ^= x >> 6; x += 14293796u;
    x ^= x << 13; x ^= x >> 7; x += 14301715u;
    x ^= x << 1; x ^= x >> 8; x += 14309634u;
    x ^= x << 2; x ^= x >> 9; x += 14317553u;
    x ^= x << 3; x ^= x >> 10; x += 14325472u;
    x ^= x << 4; x ^= x >> 11; x += 14333391u;
    x ^= x << 5; x ^= x >> 12; x += 14341310u;
    x ^= x << 6; x ^= x >> 13; x += 14349229u;
    x ^= x << 7; x ^= x >> 14; x += 14357148u;
    x ^= x << 8; x ^= x >> 15; x += 14365067u;
    x ^= x << 9; x ^= x >> 16; x += 14372986u;
    x ^= x << 10; x ^= x >> 17; x += 14380905u;
    x ^= x << 11; x ^= x >> 18; x += 14388824u;
    x ^= x << 12; x ^= x >> 19; x += 14396743u;
    x ^= x << 13; x ^= x >> 3; x += 14404662u;
    x ^= x << 1; x ^= x >> 4; x += 14412581u;
    x ^= x << 2; x ^= x >> 5; x += 14420500u;
    x ^= x << 3; x ^= x >> 6; x += 14428419u;
    x ^= x << 4; x ^= x >> 7; x += 14436338u;
    x ^= x << 5; x ^= x >> 8; x += 14444257u;
    x ^= x << 6; x ^= x >> 9; x += 14452176u;
    x ^= x << 7; x ^= x >> 10; x += 14460095u;
    x ^= x << 8; x ^= x >> 11; x += 14468014u;
    x ^= x << 9; x ^= x >> 12; x += 14475933u;
    x ^= x << 10; x ^= x >> 13; x += 14483852u;
    x ^= x << 11; x ^= x >> 14; x += 14491771u;
    x ^= x << 12; x ^= x >> 15; x += 14499690u;
    x ^= x << 13; x ^= x >> 16; x += 14507609u;
    x ^= x << 1; x ^= x >> 17; x += 14515528u;
    x ^= x << 2; x ^= x >> 18; x += 14523447u;
    x ^= x << 3; x ^= x >> 19; x += 14531366u;
    x ^= x << 4; x ^= x >> 3; x += 14539285u;
    x ^= x << 5; x ^= x >> 4; x += 14547204u;
    x ^= x << 6; x ^= x >> 5; x += 14555123u;
    x ^= x << 7; x ^= x >> 6; x += 14563042u;
    x ^= x << 8; x ^= x >> 7; x += 14570961u;
    x ^= x << 9; x ^= x >> 8; x += 14578880u;
    x ^= x << 10; x ^= x >> 9; x += 14586799u;
    x ^= x << 11; x ^= x >> 10; x += 14594718u;
    x ^= x << 12; x ^= x >> 11; x += 14602637u;
    x ^= x << 13; x ^= x >> 12; x += 14610556u;
    x ^= x << 1; x ^= x >> 13; x += 14618475u;
    x ^= x << 2; x ^= x >> 14; x += 14626394u;
    x ^= x << 3; x ^= x >> 15; x += 14634313u;
    x ^= x << 4; x ^= x >> 16; x += 14642232u;
    x ^= x << 5; x ^= x >> 17; x += 14650151u;
    x ^= x << 6; x ^= x >> 18; x += 14658070u;
    x ^= x << 7; x ^= x >> 19; x += 14665989u;
    x ^= x << 8; x ^= x >> 3; x += 14673908u;
    x ^= x << 9; x ^= x >> 4; x += 14681827u;
    x ^= x << 10; x ^= x >> 5; x += 14689746u;
    x ^= x << 11; x ^= x >> 6; x += 14697665u;
    x ^= x << 12; x ^= x >> 7; x += 14705584u;
    x ^= x << 13; x ^= x >> 8; x += 14713503u;
    x ^= x << 1; x ^= x >> 9; x += 14721422u;
    x ^= x << 2; x ^= x >> 10; x += 14729341u;
    x ^= x << 3; x ^= x >> 11; x += 14737260u;
    x ^= x << 4; x ^= x >> 12; x += 14745179u;
    x ^= x << 5; x ^= x >> 13; x += 14753098u;
    x ^= x << 6; x ^= x >> 14; x += 14761017u;
    x ^= x << 7; x ^= x >> 15; x += 14768936u;
    x ^= x << 8; x ^= x >> 16; x += 14776855u;
    x ^= x << 9; x ^= x >> 17; x += 14784774u;
    x ^= x << 10; x ^= x >> 18; x += 14792693u;
    x ^= x << 11; x ^= x >> 19; x += 14800612u;
    x ^= x << 12; x ^= x >> 3; x += 14808531u;
    x ^= x << 13; x ^= x >> 4; x += 14816450u;
    x ^= x << 1; x ^= x >> 5; x += 14824369u;
    x ^= x << 2; x ^= x >> 6; x += 14832288u;
    x ^= x << 3; x ^= x >> 7; x += 14840207u;
    x ^= x << 4; x ^= x >> 8; x += 14848126u;
    x ^= x << 5; x ^= x >> 9; x += 14856045u;
    x ^= x << 6; x ^= x >> 10; x += 14863964u;
    x ^= x << 7; x ^= x >> 11; x += 14871883u;
    x ^= x << 8; x ^= x >> 12; x += 14879802u;
    x ^= x << 9; x ^= x >> 13; x += 14887721u;
    x ^= x << 10; x ^= x >> 14; x += 14895640u;
    x ^= x << 11; x ^= x >> 15; x += 14903559u;
    x ^= x << 12; x ^= x >> 16; x += 14911478u;
    x ^= x << 13; x ^= x >> 17; x += 14919397u;
    x ^= x << 1; x ^= x >> 18; x += 14927316u;
    x ^= x << 2; x ^= x >> 19; x += 14935235u;
    x ^= x << 3; x ^= x >> 3; x += 14943154u;
    x ^= x << 4; x ^= x >> 4; x += 14951073u;
    x ^= x << 5; x ^= x >> 5; x += 14958992u;
    x ^= x << 6; x ^= x >> 6; x += 14966911u;
    x ^= x << 7; x ^= x >> 7; x += 14974830u;
    x ^= x << 8; x ^= x >> 8; x += 14982749u;
    x ^= x << 9; x ^= x >> 9; x += 14990668u;
    x ^= x << 10; x ^= x >> 10; x += 14998587u;
    x ^= x << 11; x ^= x >> 11; x += 15006506u;
    x ^= x << 12; x ^= x >> 12; x += 15014425u;
    x ^= x << 13; x ^= x >> 13; x += 15022344u;
    x ^= x << 1; x ^= x >> 14; x += 15030263u;
    x ^= x << 2; x ^= x >> 15; x += 15038182u;
    x ^= x << 3; x ^= x >> 16; x += 15046101u;
    x ^= x << 4; x ^= x >> 17; x += 15054020u;
    x ^= x << 5; x ^= x >> 18; x += 15061939u;
    x ^= x << 6; x ^= x >> 19; x += 15069858u;
    x ^= x << 7; x ^= x >> 3; x += 15077777u;
    x ^= x << 8; x ^= x >> 4; x += 15085696u;
    x ^= x << 9; x ^= x >> 5; x += 15093615u;
    x ^= x << 10; x ^= x >> 6; x += 15101534u;
    x ^= x << 11; x ^= x >> 7; x += 15109453u;
    x ^= x << 12; x ^= x >> 8; x += 15117372u;
    x ^= x << 13; x ^= x >> 9; x += 15125291u;
    x ^= x << 1; x ^= x >> 10; x += 15133210u;
    x ^= x << 2; x ^= x >> 11; x += 15141129u;
    x ^= x << 3; x ^= x >> 12; x += 15149048u;
    x ^= x << 4; x ^= x >> 13; x += 15156967u;
    x ^= x << 5; x ^= x >> 14; x += 15164886u;
    x ^= x << 6; x ^= x >> 15; x += 15172805u;
    x ^= x << 7; x ^= x >> 16; x += 15180724u;
    x ^= x << 8; x ^= x >> 17; x += 15188643u;
    x ^= x << 9; x ^= x >> 18; x += 15196562u;
    x ^= x << 10; x ^= x >> 19; x += 15204481u;
    x ^= x << 11; x ^= x >> 3; x += 15212400u;
    x ^= x << 12; x ^= x >> 4; x += 15220319u;
    x ^= x << 13; x ^= x >> 5; x += 15228238u;
    x ^= x << 1; x ^= x >> 6; x += 15236157u;
    x ^= x << 2; x ^= x >> 7; x += 15244076u;
    x ^= x << 3; x ^= x >> 8; x += 15251995u;
    x ^= x << 4; x ^= x >> 9; x += 15259914u;
    x ^= x << 5; x ^= x >> 10; x += 15267833u;
    x ^= x << 6; x ^= x >> 11; x += 15275752u;
    x ^= x << 7; x ^= x >> 12; x += 15283671u;
    x ^= x << 8; x ^= x >> 13; x += 15291590u;
    x ^= x << 9; x ^= x >> 14; x += 15299509u;
    x ^= x << 10; x ^= x >> 15; x += 15307428u;
    x ^= x << 11; x ^= x >> 16; x += 15315347u;
    x ^= x << 12; x ^= x >> 17; x += 15323266u;
    x ^= x << 13; x ^= x >> 18; x += 15331185u;
    x ^= x << 1; x ^= x >> 19; x += 15339104u;
    x ^= x << 2; x ^= x >> 3; x += 15347023u;
    x ^= x << 3; x ^= x >> 4; x += 15354942u;
    x ^= x << 4; x ^= x >> 5; x += 15362861u;
    x ^= x << 5; x ^= x >> 6; x += 15370780u;
    x ^= x << 6; x ^= x >> 7; x += 15378699u;
    x ^= x << 7; x ^= x >> 8; x += 15386618u;
    x ^= x << 8; x ^= x >> 9; x += 15394537u;
    x ^= x << 9; x ^= x >> 10; x += 15402456u;
    x ^= x << 10; x ^= x >> 11; x += 15410375u;
    x ^= x << 11; x ^= x >> 12; x += 15418294u;
    x ^= x << 12; x ^= x >> 13; x += 15426213u;
    x ^= x << 13; x ^= x >> 14; x += 15434132u;
    x ^= x << 1; x ^= x >> 15; x += 15442051u;
    x ^= x << 2; x ^= x >> 16; x += 15449970u;
    x ^= x << 3; x ^= x >> 17; x += 15457889u;
    x ^= x << 4; x ^= x >> 18; x += 15465808u;
    x ^= x << 5; x ^= x >> 19; x += 15473727u;
    x ^= x << 6; x ^= x >> 3; x += 15481646u;
    x ^= x << 7; x ^= x >> 4; x += 15489565u;
    x ^= x << 8; x ^= x >> 5; x += 15497484u;
    x ^= x << 9; x ^= x >> 6; x += 15505403u;
    x ^= x << 10; x ^= x >> 7; x += 15513322u;
    x ^= x << 11; x ^= x >> 8; x += 15521241u;
    x ^= x << 12; x ^= x >> 9; x += 15529160u;
    x ^= x << 13; x ^= x >> 10; x += 15537079u;
    x ^= x << 1; x ^= x >> 11; x += 15544998u;
    x ^= x << 2; x ^= x >> 12; x += 15552917u;
    x ^= x << 3; x ^= x >> 13; x += 15560836u;
    x ^= x << 4; x ^= x >> 14; x += 15568755u;
    x ^= x << 5; x ^= x >> 15; x += 15576674u;
    x ^= x << 6; x ^= x >> 16; x += 15584593u;
    x ^= x << 7; x ^= x >> 17; x += 15592512u;
    x ^= x << 8; x ^= x >> 18; x += 15600431u;
    x ^= x << 9; x ^= x >> 19; x += 15608350u;
    x ^= x << 10; x ^= x >> 3; x += 15616269u;
    x ^= x << 11; x ^= x >> 4; x += 15624188u;
    x ^= x << 12; x ^= x >> 5; x += 15632107u;
    x ^= x << 13; x ^= x >> 6; x += 15640026u;
    x ^= x << 1; x ^= x >> 7; x += 15647945u;
    x ^= x << 2; x ^= x >> 8; x += 15655864u;
    x ^= x << 3; x ^= x >> 9; x += 15663783u;
    x ^= x << 4; x ^= x >> 10; x += 15671702u;
    x ^= x << 5; x ^= x >> 11; x += 15679621u;
    x ^= x << 6; x ^= x >> 12; x += 15687540u;
    x ^= x << 7; x ^= x >> 13; x += 15695459u;
    x ^= x << 8; x ^= x >> 14; x += 15703378u;
    x ^= x << 9; x ^= x >> 15; x += 15711297u;
    x ^= x << 10; x ^= x >> 16; x += 15719216u;
    x ^= x << 11; x ^= x >> 17; x += 15727135u;
    x ^= x << 12; x ^= x >> 18; x += 15735054u;
    x ^= x << 13; x ^= x >> 19; x += 15742973u;
    x ^= x << 1; x ^= x >> 3; x += 15750892u;
    x ^= x << 2; x ^= x >> 4; x += 15758811u;
    x ^= x << 3; x ^= x >> 5; x += 15766730u;
    x ^= x << 4; x ^= x >> 6; x += 15774649u;
    x ^= x << 5; x ^= x >> 7; x += 15782568u;
    x ^= x << 6; x ^= x >> 8; x += 15790487u;
    x ^= x << 7; x ^= x >> 9; x += 15798406u;
    x ^= x << 8; x ^= x >> 10; x += 15806325u;
    x ^= x << 9; x ^= x >> 11; x += 15814244u;
    x ^= x << 10; x ^= x >> 12; x += 15822163u;
    x ^= x << 11; x ^= x >> 13; x += 15830082u;
    x ^= x << 12; x ^= x >> 14; x += 15838001u;
    x ^= x << 13; x ^= x >> 15; x += 15845920u;
    x ^= x << 1; x ^= x >> 16; x += 15853839u;
    x ^= x << 2; x ^= x >> 17; x += 15861758u;
    x ^= x << 3; x ^= x >> 18; x += 15869677u;
    x ^= x << 4; x ^= x >> 19; x += 15877596u;
    x ^= x << 5; x ^= x >> 3; x += 15885515u;
    x ^= x << 6; x ^= x >> 4; x += 15893434u;
    x ^= x << 7; x ^= x >> 5; x += 15901353u;
    x ^= x << 8; x ^= x >> 6; x += 15909272u;
    x ^= x << 9; x ^= x >> 7; x += 15917191u;
    x ^= x << 10; x ^= x >> 8; x += 15925110u;
    x ^= x << 11; x ^= x >> 9; x += 15933029u;
    x ^= x << 12; x ^= x >> 10; x += 15940948u;
    x ^= x << 13; x ^= x >> 11; x += 15948867u;
    x ^= x << 1; x ^= x >> 12; x += 15956786u;
    x ^= x << 2; x ^= x >> 13; x += 15964705u;
    x ^= x << 3; x ^= x >> 14; x += 15972624u;
    x ^= x << 4; x ^= x >> 15; x += 15980543u;
    x ^= x << 5; x ^= x >> 16; x += 15988462u;
    x ^= x << 6; x ^= x >> 17; x += 15996381u;
    x ^= x << 7; x ^= x >> 18; x += 16004300u;
    x ^= x << 8; x ^= x >> 19; x += 16012219u;
    x ^= x << 9; x ^= x >> 3; x += 16020138u;
    x ^= x << 10; x ^= x >> 4; x += 16028057u;
    x ^= x << 11; x ^= x >> 5; x += 16035976u;
    x ^= x << 12; x ^= x >> 6; x += 16043895u;
    x ^= x << 13; x ^= x >> 7; x += 16051814u;
    x ^= x << 1; x ^= x >> 8; x += 16059733u;
    x ^= x << 2; x ^= x >> 9; x += 16067652u;
    x ^= x << 3; x ^= x >> 10; x += 16075571u;
    x ^= x << 4; x ^= x >> 11; x += 16083490u;
    x ^= x << 5; x ^= x >> 12; x += 16091409u;
    x ^= x << 6; x ^= x >> 13; x += 16099328u;
    x ^= x << 7; x ^= x >> 14; x += 16107247u;
    x ^= x << 8; x ^= x >> 15; x += 16115166u;
    x ^= x << 9; x ^= x >> 16; x += 16123085u;
    x ^= x << 10; x ^= x >> 17; x += 16131004u;
    x ^= x << 11; x ^= x >> 18; x += 16138923u;
    x ^= x << 12; x ^= x >> 19; x += 16146842u;
    x ^= x << 13; x ^= x >> 3; x += 16154761u;
    x ^= x << 1; x ^= x >> 4; x += 16162680u;
    x ^= x << 2; x ^= x >> 5; x += 16170599u;
    x ^= x << 3; x ^= x >> 6; x += 16178518u;
    x ^= x << 4; x ^= x >> 7; x += 16186437u;
    x ^= x << 5; x ^= x >> 8; x += 16194356u;
    x ^= x << 6; x ^= x >> 9; x += 16202275u;
    x ^= x << 7; x ^= x >> 10; x += 16210194u;
    x ^= x << 8; x ^= x >> 11; x += 16218113u;
    x ^= x << 9; x ^= x >> 12; x += 16226032u;
    x ^= x << 10; x ^= x >> 13; x += 16233951u;
    x ^= x << 11; x ^= x >> 14; x += 16241870u;
    x ^= x << 12; x ^= x >> 15; x += 16249789u;
    x ^= x << 13; x ^= x >> 16; x += 16257708u;
    x ^= x << 1; x ^= x >> 17; x += 16265627u;
    x ^= x << 2; x ^= x >> 18; x += 16273546u;
    x ^= x << 3; x ^= x >> 19; x += 16281465u;
    x ^= x << 4; x ^= x >> 3; x += 16289384u;
    x ^= x << 5; x ^= x >> 4; x += 16297303u;
    x ^= x << 6; x ^= x >> 5; x += 16305222u;
    x ^= x << 7; x ^= x >> 6; x += 16313141u;
    x ^= x << 8; x ^= x >> 7; x += 16321060u;
    x ^= x << 9; x ^= x >> 8; x += 16328979u;
    x ^= x << 10; x ^= x >> 9; x += 16336898u;
    x ^= x << 11; x ^= x >> 10; x += 16344817u;
    x ^= x << 12; x ^= x >> 11; x += 16352736u;
    x ^= x << 13; x ^= x >> 12; x += 16360655u;
    x ^= x << 1; x ^= x >> 13; x += 16368574u;
    x ^= x << 2; x ^= x >> 14; x += 16376493u;
    x ^= x << 3; x ^= x >> 15; x += 16384412u;
    x ^= x << 4; x ^= x >> 16; x += 16392331u;
    x ^= x << 5; x ^= x >> 17; x += 16400250u;
    x ^= x << 6; x ^= x >> 18; x += 16408169u;
    x ^= x << 7; x ^= x >> 19; x += 16416088u;
    x ^= x << 8; x ^= x >> 3; x += 16424007u;
    x ^= x << 9; x ^= x >> 4; x += 16431926u;
    x ^= x << 10; x ^= x >> 5; x += 16439845u;
    x ^= x << 11; x ^= x >> 6; x += 16447764u;
    x ^= x << 12; x ^= x >> 7; x += 16455683u;
    x ^= x << 13; x ^= x >> 8; x += 16463602u;
    x ^= x << 1; x ^= x >> 9; x += 16471521u;
    x ^= x << 2; x ^= x >> 10; x += 16479440u;
    x ^= x << 3; x ^= x >> 11; x += 16487359u;
    x ^= x << 4; x ^= x >> 12; x += 16495278u;
    x ^= x << 5; x ^= x >> 13; x += 16503197u;
    x ^= x << 6; x ^= x >> 14; x += 16511116u;
    x ^= x << 7; x ^= x >> 15; x += 16519035u;
    x ^= x << 8; x ^= x >> 16; x += 16526954u;
    x ^= x << 9; x ^= x >> 17; x += 16534873u;
    x ^= x << 10; x ^= x >> 18; x += 16542792u;
    x ^= x << 11; x ^= x >> 19; x += 16550711u;
    x ^= x << 12; x ^= x >> 3; x += 16558630u;
    x ^= x << 13; x ^= x >> 4; x += 16566549u;
    x ^= x << 1; x ^= x >> 5; x += 16574468u;
    x ^= x << 2; x ^= x >> 6; x += 16582387u;
    x ^= x << 3; x ^= x >> 7; x += 16590306u;
    x ^= x << 4; x ^= x >> 8; x += 16598225u;
    x ^= x << 5; x ^= x >> 9; x += 16606144u;
    x ^= x << 6; x ^= x >> 10; x += 16614063u;
    x ^= x << 7; x ^= x >> 11; x += 16621982u;
    x ^= x << 8; x ^= x >> 12; x += 16629901u;
    x ^= x << 9; x ^= x >> 13; x += 16637820u;
    x ^= x << 10; x ^= x >> 14; x += 16645739u;
    x ^= x << 11; x ^= x >> 15; x += 16653658u;
    x ^= x << 12; x ^= x >> 16; x += 16661577u;
    x ^= x << 13; x ^= x >> 17; x += 16669496u;
    x ^= x << 1; x ^= x >> 18; x += 16677415u;
    x ^= x << 2; x ^= x >> 19; x += 16685334u;
    x ^= x << 3; x ^= x >> 3; x += 16693253u;
    x ^= x << 4; x ^= x >> 4; x += 16701172u;
    x ^= x << 5; x ^= x >> 5; x += 16709091u;
    x ^= x << 6; x ^= x >> 6; x += 16717010u;
    x ^= x << 7; x ^= x >> 7; x += 16724929u;
    x ^= x << 8; x ^= x >> 8; x += 16732848u;
    x ^= x << 9; x ^= x >> 9; x += 16740767u;
    x ^= x << 10; x ^= x >> 10; x += 16748686u;
    x ^= x << 11; x ^= x >> 11; x += 16756605u;
    x ^= x << 12; x ^= x >> 12; x += 16764524u;
    x ^= x << 13; x ^= x >> 13; x += 16772443u;
    x ^= x << 1; x ^= x >> 14; x += 16780362u;
    x ^= x << 2; x ^= x >> 15; x += 16788281u;
    x ^= x << 3; x ^= x >> 16; x += 16796200u;
    x ^= x << 4; x ^= x >> 17; x += 16804119u;
    x ^= x << 5; x ^= x >> 18; x += 16812038u;
    x ^= x << 6; x ^= x >> 19; x += 16819957u;
    x ^= x << 7; x ^= x >> 3; x += 16827876u;
    x ^= x << 8; x ^= x >> 4; x += 16835795u;
    x ^= x << 9; x ^= x >> 5; x += 16843714u;
    x ^= x << 10; x ^= x >> 6; x += 16851633u;
    x ^= x << 11; x ^= x >> 7; x += 16859552u;
    x ^= x << 12; x ^= x >> 8; x += 16867471u;
    x ^= x << 13; x ^= x >> 9; x += 16875390u;
    x ^= x << 1; x ^= x >> 10; x += 16883309u;
    x ^= x << 2; x ^= x >> 11; x += 16891228u;
    x ^= x << 3; x ^= x >> 12; x += 16899147u;
    x ^= x << 4; x ^= x >> 13; x += 16907066u;
    x ^= x << 5; x ^= x >> 14; x += 16914985u;
    x ^= x << 6; x ^= x >> 15; x += 16922904u;
    x ^= x << 7; x ^= x >> 16; x += 16930823u;
    x ^= x << 8; x ^= x >> 17; x += 16938742u;
    x ^= x << 9; x ^= x >> 18; x += 16946661u;
    x ^= x << 10; x ^= x >> 19; x += 16954580u;
    x ^= x << 11; x ^= x >> 3; x += 16962499u;
    x ^= x << 12; x ^= x >> 4; x += 16970418u;
    x ^= x << 13; x ^= x >> 5; x += 16978337u;
    x ^= x << 1; x ^= x >> 6; x += 16986256u;
    x ^= x << 2; x ^= x >> 7; x += 16994175u;
    x ^= x << 3; x ^= x >> 8; x += 17002094u;
    x ^= x << 4; x ^= x >> 9; x += 17010013u;
    x ^= x << 5; x ^= x >> 10; x += 17017932u;
    x ^= x << 6; x ^= x >> 11; x += 17025851u;
    x ^= x << 7; x ^= x >> 12; x += 17033770u;
    x ^= x << 8; x ^= x >> 13; x += 17041689u;
    x ^= x << 9; x ^= x >> 14; x += 17049608u;
    x ^= x << 10; x ^= x >> 15; x += 17057527u;
    x ^= x << 11; x ^= x >> 16; x += 17065446u;
    x ^= x << 12; x ^= x >> 17; x += 17073365u;
    x ^= x << 13; x ^= x >> 18; x += 17081284u;
    x ^= x << 1; x ^= x >> 19; x += 17089203u;
    x ^= x << 2; x ^= x >> 3; x += 17097122u;
    x ^= x << 3; x ^= x >> 4; x += 17105041u;
    x ^= x << 4; x ^= x >> 5; x += 17112960u;
    x ^= x << 5; x ^= x >> 6; x += 17120879u;
    x ^= x << 6; x ^= x >> 7; x += 17128798u;
    x ^= x << 7; x ^= x >> 8; x += 17136717u;
    x ^= x << 8; x ^= x >> 9; x += 17144636u;
    x ^= x << 9; x ^= x >> 10; x += 17152555u;
    x ^= x << 10; x ^= x >> 11; x += 17160474u;
    x ^= x << 11; x ^= x >> 12; x += 17168393u;
    x ^= x << 12; x ^= x >> 13; x += 17176312u;
    x ^= x << 13; x ^= x >> 14; x += 17184231u;
    x ^= x << 1; x ^= x >> 15; x += 17192150u;
    x ^= x << 2; x ^= x >> 16; x += 17200069u;
    x ^= x << 3; x ^= x >> 17; x += 17207988u;
    x ^= x << 4; x ^= x >> 18; x += 17215907u;
    x ^= x << 5; x ^= x >> 19; x += 17223826u;
    x ^= x << 6; x ^= x >> 3; x += 17231745u;
    x ^= x << 7; x ^= x >> 4; x += 17239664u;
    x ^= x << 8; x ^= x >> 5; x += 17247583u;
    x ^= x << 9; x ^= x >> 6; x += 17255502u;
    x ^= x << 10; x ^= x >> 7; x += 17263421u;
    x ^= x << 11; x ^= x >> 8; x += 17271340u;
    x ^= x << 12; x ^= x >> 9; x += 17279259u;
    x ^= x << 13; x ^= x >> 10; x += 17287178u;
    x ^= x << 1; x ^= x >> 11; x += 17295097u;
    x ^= x << 2; x ^= x >> 12; x += 17303016u;
    x ^= x << 3; x ^= x >> 13; x += 17310935u;
    x ^= x << 4; x ^= x >> 14; x += 17318854u;
    x ^= x << 5; x ^= x >> 15; x += 17326773u;
    x ^= x << 6; x ^= x >> 16; x += 17334692u;
    x ^= x << 7; x ^= x >> 17; x += 17342611u;
    x ^= x << 8; x ^= x >> 18; x += 17350530u;
    x ^= x << 9; x ^= x >> 19; x += 17358449u;
    x ^= x << 10; x ^= x >> 3; x += 17366368u;
    x ^= x << 11; x ^= x >> 4; x += 17374287u;
    x ^= x << 12; x ^= x >> 5; x += 17382206u;
    x ^= x << 13; x ^= x >> 6; x += 17390125u;
    x ^= x << 1; x ^= x >> 7; x += 17398044u;
    x ^= x << 2; x ^= x >> 8; x += 17405963u;
    x ^= x << 3; x ^= x >> 9; x += 17413882u;
    x ^= x << 4; x ^= x >> 10; x += 17421801u;
    x ^= x << 5; x ^= x >> 11; x += 17429720u;
    x ^= x << 6; x ^= x >> 12; x += 17437639u;
    x ^= x << 7; x ^= x >> 13; x += 17445558u;
    x ^= x << 8; x ^= x >> 14; x += 17453477u;
    x ^= x << 9; x ^= x >> 15; x += 17461396u;
    x ^= x << 10; x ^= x >> 16; x += 17469315u;
    x ^= x << 11; x ^= x >> 17; x += 17477234u;
    x ^= x << 12; x ^= x >> 18; x += 17485153u;
    x ^= x << 13; x ^= x >> 19; x += 17493072u;
    x ^= x << 1; x ^= x >> 3; x += 17500991u;
    x ^= x << 2; x ^= x >> 4; x += 17508910u;
    x ^= x << 3; x ^= x >> 5; x += 17516829u;
    x ^= x << 4; x ^= x >> 6; x += 17524748u;
    x ^= x << 5; x ^= x >> 7; x += 17532667u;
    x ^= x << 6; x ^= x >> 8; x += 17540586u;
    x ^= x << 7; x ^= x >> 9; x += 17548505u;
    x ^= x << 8; x ^= x >> 10; x += 17556424u;
    x ^= x << 9; x ^= x >> 11; x += 17564343u;
    x ^= x << 10; x ^= x >> 12; x += 17572262u;
    x ^= x << 11; x ^= x >> 13; x += 17580181u;
    x ^= x << 12; x ^= x >> 14; x += 17588100u;
    x ^= x << 13; x ^= x >> 15; x += 17596019u;
    x ^= x << 1; x ^= x >> 16; x += 17603938u;
    x ^= x << 2; x ^= x >> 17; x += 17611857u;
    x ^= x << 3; x ^= x >> 18; x += 17619776u;
    x ^= x << 4; x ^= x >> 19; x += 17627695u;
    x ^= x << 5; x ^= x >> 3; x += 17635614u;
    x ^= x << 6; x ^= x >> 4; x += 17643533u;
    x ^= x << 7; x ^= x >> 5; x += 17651452u;
    x ^= x << 8; x ^= x >> 6; x += 17659371u;
    x ^= x << 9; x ^= x >> 7; x += 17667290u;
    x ^= x << 10; x ^= x >> 8; x += 17675209u;
    x ^= x << 11; x ^= x >> 9; x += 17683128u;
    x ^= x << 12; x ^= x >> 10; x += 17691047u;
    x ^= x << 13; x ^= x >> 11; x += 17698966u;
    x ^= x << 1; x ^= x >> 12; x += 17706885u;
    x ^= x << 2; x ^= x >> 13; x += 17714804u;
    x ^= x << 3; x ^= x >> 14; x += 17722723u;
    x ^= x << 4; x ^= x >> 15; x += 17730642u;
    x ^= x << 5; x ^= x >> 16; x += 17738561u;
    x ^= x << 6; x ^= x >> 17; x += 17746480u;
    x ^= x << 7; x ^= x >> 18; x += 17754399u;
    x ^= x << 8; x ^= x >> 19; x += 17762318u;
    x ^= x << 9; x ^= x >> 3; x += 17770237u;
    x ^= x << 10; x ^= x >> 4; x += 17778156u;
    x ^= x << 11; x ^= x >> 5; x += 17786075u;
    x ^= x << 12; x ^= x >> 6; x += 17793994u;
    x ^= x << 13; x ^= x >> 7; x += 17801913u;
    x ^= x << 1; x ^= x >> 8; x += 17809832u;
    x ^= x << 2; x ^= x >> 9; x += 17817751u;
    x ^= x << 3; x ^= x >> 10; x += 17825670u;
    x ^= x << 4; x ^= x >> 11; x += 17833589u;
    x ^= x << 5; x ^= x >> 12; x += 17841508u;
    x ^= x << 6; x ^= x >> 13; x += 17849427u;
    x ^= x << 7; x ^= x >> 14; x += 17857346u;
    x ^= x << 8; x ^= x >> 15; x += 17865265u;
    x ^= x << 9; x ^= x >> 16; x += 17873184u;
    x ^= x << 10; x ^= x >> 17; x += 17881103u;
    x ^= x << 11; x ^= x >> 18; x += 17889022u;
    x ^= x << 12; x ^= x >> 19; x += 17896941u;
    x ^= x << 13; x ^= x >> 3; x += 17904860u;
    x ^= x << 1; x ^= x >> 4; x += 17912779u;
    x ^= x << 2; x ^= x >> 5; x += 17920698u;
    x ^= x << 3; x ^= x >> 6; x += 17928617u;
    x ^= x << 4; x ^= x >> 7; x += 17936536u;
    x ^= x << 5; x ^= x >> 8; x += 17944455u;
    x ^= x << 6; x ^= x >> 9; x += 17952374u;
    x ^= x << 7; x ^= x >> 10; x += 17960293u;
    x ^= x << 8; x ^= x >> 11; x += 17968212u;
    x ^= x << 9; x ^= x >> 12; x += 17976131u;
    x ^= x << 10; x ^= x >> 13; x += 17984050u;
    x ^= x << 11; x ^= x >> 14; x += 17991969u;
    x ^= x << 12; x ^= x >> 15; x += 17999888u;
    x ^= x << 13; x ^= x >> 16; x += 18007807u;
    x ^= x << 1; x ^= x >> 17; x += 18015726u;
    x ^= x << 2; x ^= x >> 18; x += 18023645u;
    x ^= x << 3; x ^= x >> 19; x += 18031564u;
    x ^= x << 4; x ^= x >> 3; x += 18039483u;
    x ^= x << 5; x ^= x >> 4; x += 18047402u;
    x ^= x << 6; x ^= x >> 5; x += 18055321u;
    x ^= x << 7; x ^= x >> 6; x += 18063240u;
    x ^= x << 8; x ^= x >> 7; x += 18071159u;
    x ^= x << 9; x ^= x >> 8; x += 18079078u;
    x ^= x << 10; x ^= x >> 9; x += 18086997u;
    x ^= x << 11; x ^= x >> 10; x += 18094916u;
    x ^= x << 12; x ^= x >> 11; x += 18102835u;
    x ^= x << 13; x ^= x >> 12; x += 18110754u;
    x ^= x << 1; x ^= x >> 13; x += 18118673u;
    x ^= x << 2; x ^= x >> 14; x += 18126592u;
    x ^= x << 3; x ^= x >> 15; x += 18134511u;
    x ^= x << 4; x ^= x >> 16; x += 18142430u;
    x ^= x << 5; x ^= x >> 17; x += 18150349u;
    x ^= x << 6; x ^= x >> 18; x += 18158268u;
    x ^= x << 7; x ^= x >> 19; x += 18166187u;
    x ^= x << 8; x ^= x >> 3; x += 18174106u;
    x ^= x << 9; x ^= x >> 4; x += 18182025u;
    x ^= x << 10; x ^= x >> 5; x += 18189944u;
    x ^= x << 11; x ^= x >> 6; x += 18197863u;
    x ^= x << 12; x ^= x >> 7; x += 18205782u;
    x ^= x << 13; x ^= x >> 8; x += 18213701u;
    x ^= x << 1; x ^= x >> 9; x += 18221620u;
    x ^= x << 2; x ^= x >> 10; x += 18229539u;
    x ^= x << 3; x ^= x >> 11; x += 18237458u;
    x ^= x << 4; x ^= x >> 12; x += 18245377u;
    x ^= x << 5; x ^= x >> 13; x += 18253296u;
    x ^= x << 6; x ^= x >> 14; x += 18261215u;
    x ^= x << 7; x ^= x >> 15; x += 18269134u;
    x ^= x << 8; x ^= x >> 16; x += 18277053u;
    x ^= x << 9; x ^= x >> 17; x += 18284972u;
    x ^= x << 10; x ^= x >> 18; x += 18292891u;
    x ^= x << 11; x ^= x >> 19; x += 18300810u;
    x ^= x << 12; x ^= x >> 3; x += 18308729u;
    x ^= x << 13; x ^= x >> 4; x += 18316648u;
    x ^= x << 1; x ^= x >> 5; x += 18324567u;
    x ^= x << 2; x ^= x >> 6; x += 18332486u;
    x ^= x << 3; x ^= x >> 7; x += 18340405u;
    x ^= x << 4; x ^= x >> 8; x += 18348324u;
    x ^= x << 5; x ^= x >> 9; x += 18356243u;
    x ^= x << 6; x ^= x >> 10; x += 18364162u;
    x ^= x << 7; x ^= x >> 11; x += 18372081u;
    x ^= x << 8; x ^= x >> 12; x += 18380000u;
    x ^= x << 9; x ^= x >> 13; x += 18387919u;
    x ^= x << 10; x ^= x >> 14; x += 18395838u;
    x ^= x << 11; x ^= x >> 15; x += 18403757u;
    x ^= x << 12; x ^= x >> 16; x += 18411676u;
    x ^= x << 13; x ^= x >> 17; x += 18419595u;
    x ^= x << 1; x ^= x >> 18; x += 18427514u;
    x ^= x << 2; x ^= x >> 19; x += 18435433u;
    x ^= x << 3; x ^= x >> 3; x += 18443352u;
    x ^= x << 4; x ^= x >> 4; x += 18451271u;
    x ^= x << 5; x ^= x >> 5; x += 18459190u;
    x ^= x << 6; x ^= x >> 6; x += 18467109u;
    x ^= x << 7; x ^= x >> 7; x += 18475028u;
    x ^= x << 8; x ^= x >> 8; x += 18482947u;
    x ^= x << 9; x ^= x >> 9; x += 18490866u;
    x ^= x << 10; x ^= x >> 10; x += 18498785u;
    x ^= x << 11; x ^= x >> 11; x += 18506704u;
    x ^= x << 12; x ^= x >> 12; x += 18514623u;
    x ^= x << 13; x ^= x >> 13; x += 18522542u;
    x ^= x << 1; x ^= x >> 14; x += 18530461u;
    x ^= x << 2; x ^= x >> 15; x += 18538380u;
    x ^= x << 3; x ^= x >> 16; x += 18546299u;
    x ^= x << 4; x ^= x >> 17; x += 18554218u;
    x ^= x << 5; x ^= x >> 18; x += 18562137u;
    x ^= x << 6; x ^= x >> 19; x += 18570056u;
    x ^= x << 7; x ^= x >> 3; x += 18577975u;
    x ^= x << 8; x ^= x >> 4; x += 18585894u;
    x ^= x << 9; x ^= x >> 5; x += 18593813u;
    x ^= x << 10; x ^= x >> 6; x += 18601732u;
    x ^= x << 11; x ^= x >> 7; x += 18609651u;
    x ^= x << 12; x ^= x >> 8; x += 18617570u;
    x ^= x << 13; x ^= x >> 9; x += 18625489u;
    x ^= x << 1; x ^= x >> 10; x += 18633408u;
    x ^= x << 2; x ^= x >> 11; x += 18641327u;
    x ^= x << 3; x ^= x >> 12; x += 18649246u;
    x ^= x << 4; x ^= x >> 13; x += 18657165u;
    x ^= x << 5; x ^= x >> 14; x += 18665084u;
    x ^= x << 6; x ^= x >> 15; x += 18673003u;
    x ^= x << 7; x ^= x >> 16; x += 18680922u;
    x ^= x << 8; x ^= x >> 17; x += 18688841u;
    x ^= x << 9; x ^= x >> 18; x += 18696760u;
    x ^= x << 10; x ^= x >> 19; x += 18704679u;
    x ^= x << 11; x ^= x >> 3; x += 18712598u;
    x ^= x << 12; x ^= x >> 4; x += 18720517u;
    x ^= x << 13; x ^= x >> 5; x += 18728436u;
    x ^= x << 1; x ^= x >> 6; x += 18736355u;
    x ^= x << 2; x ^= x >> 7; x += 18744274u;
    x ^= x << 3; x ^= x >> 8; x += 18752193u;
    x ^= x << 4; x ^= x >> 9; x += 18760112u;
    x ^= x << 5; x ^= x >> 10; x += 18768031u;
    x ^= x << 6; x ^= x >> 11; x += 18775950u;
    x ^= x << 7; x ^= x >> 12; x += 18783869u;
    x ^= x << 8; x ^= x >> 13; x += 18791788u;
    x ^= x << 9; x ^= x >> 14; x += 18799707u;
    x ^= x << 10; x ^= x >> 15; x += 18807626u;
    x ^= x << 11; x ^= x >> 16; x += 18815545u;
    x ^= x << 12; x ^= x >> 17; x += 18823464u;
    x ^= x << 13; x ^= x >> 18; x += 18831383u;
    x ^= x << 1; x ^= x >> 19; x += 18839302u;
    x ^= x << 2; x ^= x >> 3; x += 18847221u;
    x ^= x << 3; x ^= x >> 4; x += 18855140u;
    x ^= x << 4; x ^= x >> 5; x += 18863059u;
    x ^= x << 5; x ^= x >> 6; x += 18870978u;
    x ^= x << 6; x ^= x >> 7; x += 18878897u;
    x ^= x << 7; x ^= x >> 8; x += 18886816u;
    x ^= x << 8; x ^= x >> 9; x += 18894735u;
    x ^= x << 9; x ^= x >> 10; x += 18902654u;
    x ^= x << 10; x ^= x >> 11; x += 18910573u;
    x ^= x << 11; x ^= x >> 12; x += 18918492u;
    x ^= x << 12; x ^= x >> 13; x += 18926411u;
    x ^= x << 13; x ^= x >> 14; x += 18934330u;
    x ^= x << 1; x ^= x >> 15; x += 18942249u;
    x ^= x << 2; x ^= x >> 16; x += 18950168u;
    x ^= x << 3; x ^= x >> 17; x += 18958087u;
    x ^= x << 4; x ^= x >> 18; x += 18966006u;
    x ^= x << 5; x ^= x >> 19; x += 18973925u;
    x ^= x << 6; x ^= x >> 3; x += 18981844u;
    x ^= x << 7; x ^= x >> 4; x += 18989763u;
    x ^= x << 8; x ^= x >> 5; x += 18997682u;
    x ^= x << 9; x ^= x >> 6; x += 19005601u;
    x ^= x << 10; x ^= x >> 7; x += 19013520u;
    x ^= x << 11; x ^= x >> 8; x += 19021439u;
    x ^= x << 12; x ^= x >> 9; x += 19029358u;
    x ^= x << 13; x ^= x >> 10; x += 19037277u;
    x ^= x << 1; x ^= x >> 11; x += 19045196u;
    x ^= x << 2; x ^= x >> 12; x += 19053115u;
    x ^= x << 3; x ^= x >> 13; x += 19061034u;
    x ^= x << 4; x ^= x >> 14; x += 19068953u;
    x ^= x << 5; x ^= x >> 15; x += 19076872u;
    x ^= x << 6; x ^= x >> 16; x += 19084791u;
    x ^= x << 7; x ^= x >> 17; x += 19092710u;
    x ^= x << 8; x ^= x >> 18; x += 19100629u;
    x ^= x << 9; x ^= x >> 19; x += 19108548u;
    x ^= x << 10; x ^= x >> 3; x += 19116467u;
    x ^= x << 11; x ^= x >> 4; x += 19124386u;
    x ^= x << 12; x ^= x >> 5; x += 19132305u;
    x ^= x << 13; x ^= x >> 6; x += 19140224u;
    x ^= x << 1; x ^= x >> 7; x += 19148143u;
    x ^= x << 2; x ^= x >> 8; x += 19156062u;
    x ^= x << 3; x ^= x >> 9; x += 19163981u;
    x ^= x << 4; x ^= x >> 10; x += 19171900u;
    x ^= x << 5; x ^= x >> 11; x += 19179819u;
    x ^= x << 6; x ^= x >> 12; x += 19187738u;
    x ^= x << 7; x ^= x >> 13; x += 19195657u;
    x ^= x << 8; x ^= x >> 14; x += 19203576u;
    x ^= x << 9; x ^= x >> 15; x += 19211495u;
    x ^= x << 10; x ^= x >> 16; x += 19219414u;
    x ^= x << 11; x ^= x >> 17; x += 19227333u;
    x ^= x << 12; x ^= x >> 18; x += 19235252u;
    x ^= x << 13; x ^= x >> 19; x += 19243171u;
    x ^= x << 1; x ^= x >> 3; x += 19251090u;
    x ^= x << 2; x ^= x >> 4; x += 19259009u;
    x ^= x << 3; x ^= x >> 5; x += 19266928u;
    x ^= x << 4; x ^= x >> 6; x += 19274847u;
    x ^= x << 5; x ^= x >> 7; x += 19282766u;
    x ^= x << 6; x ^= x >> 8; x += 19290685u;
    x ^= x << 7; x ^= x >> 9; x += 19298604u;
    x ^= x << 8; x ^= x >> 10; x += 19306523u;
    x ^= x << 9; x ^= x >> 11; x += 19314442u;
    x ^= x << 10; x ^= x >> 12; x += 19322361u;
    x ^= x << 11; x ^= x >> 13; x += 19330280u;
    x ^= x << 12; x ^= x >> 14; x += 19338199u;
    x ^= x << 13; x ^= x >> 15; x += 19346118u;
    x ^= x << 1; x ^= x >> 16; x += 19354037u;
    x ^= x << 2; x ^= x >> 17; x += 19361956u;
    x ^= x << 3; x ^= x >> 18; x += 19369875u;
    x ^= x << 4; x ^= x >> 19; x += 19377794u;
    x ^= x << 5; x ^= x >> 3; x += 19385713u;
    x ^= x << 6; x ^= x >> 4; x += 19393632u;
    x ^= x << 7; x ^= x >> 5; x += 19401551u;
    x ^= x << 8; x ^= x >> 6; x += 19409470u;
    x ^= x << 9; x ^= x >> 7; x += 19417389u;
    x ^= x << 10; x ^= x >> 8; x += 19425308u;
    x ^= x << 11; x ^= x >> 9; x += 19433227u;
    x ^= x << 12; x ^= x >> 10; x += 19441146u;
    x ^= x << 13; x ^= x >> 11; x += 19449065u;
    x ^= x << 1; x ^= x >> 12; x += 19456984u;
    x ^= x << 2; x ^= x >> 13; x += 19464903u;
    x ^= x << 3; x ^= x >> 14; x += 19472822u;
    x ^= x << 4; x ^= x >> 15; x += 19480741u;
    x ^= x << 5; x ^= x >> 16; x += 19488660u;
    x ^= x << 6; x ^= x >> 17; x += 19496579u;
    x ^= x << 7; x ^= x >> 18; x += 19504498u;
    x ^= x << 8; x ^= x >> 19; x += 19512417u;
    x ^= x << 9; x ^= x >> 3; x += 19520336u;
    x ^= x << 10; x ^= x >> 4; x += 19528255u;
    x ^= x << 11; x ^= x >> 5; x += 19536174u;
    x ^= x << 12; x ^= x >> 6; x += 19544093u;
    x ^= x << 13; x ^= x >> 7; x += 19552012u;
    x ^= x << 1; x ^= x >> 8; x += 19559931u;
    x ^= x << 2; x ^= x >> 9; x += 19567850u;
    x ^= x << 3; x ^= x >> 10; x += 19575769u;
    x ^= x << 4; x ^= x >> 11; x += 19583688u;
    x ^= x << 5; x ^= x >> 12; x += 19591607u;
    x ^= x << 6; x ^= x >> 13; x += 19599526u;
    x ^= x << 7; x ^= x >> 14; x += 19607445u;
    x ^= x << 8; x ^= x >> 15; x += 19615364u;
    x ^= x << 9; x ^= x >> 16; x += 19623283u;
    x ^= x << 10; x ^= x >> 17; x += 19631202u;
    x ^= x << 11; x ^= x >> 18; x += 19639121u;
    x ^= x << 12; x ^= x >> 19; x += 19647040u;
    x ^= x << 13; x ^= x >> 3; x += 19654959u;
    x ^= x << 1; x ^= x >> 4; x += 19662878u;
    x ^= x << 2; x ^= x >> 5; x += 19670797u;
    x ^= x << 3; x ^= x >> 6; x += 19678716u;
    x ^= x << 4; x ^= x >> 7; x += 19686635u;
    x ^= x << 5; x ^= x >> 8; x += 19694554u;
    x ^= x << 6; x ^= x >> 9; x += 19702473u;
    x ^= x << 7; x ^= x >> 10; x += 19710392u;
    x ^= x << 8; x ^= x >> 11; x += 19718311u;
    x ^= x << 9; x ^= x >> 12; x += 19726230u;
    x ^= x << 10; x ^= x >> 13; x += 19734149u;
    x ^= x << 11; x ^= x >> 14; x += 19742068u;
    x ^= x << 12; x ^= x >> 15; x += 19749987u;
    x ^= x << 13; x ^= x >> 16; x += 19757906u;
    x ^= x << 1; x ^= x >> 17; x += 19765825u;
    x ^= x << 2; x ^= x >> 18; x += 19773744u;
    x ^= x << 3; x ^= x >> 19; x += 19781663u;
    x ^= x << 4; x ^= x >> 3; x += 19789582u;
    x ^= x << 5; x ^= x >> 4; x += 19797501u;
    x ^= x << 6; x ^= x >> 5; x += 19805420u;
    x ^= x << 7; x ^= x >> 6; x += 19813339u;
    x ^= x << 8; x ^= x >> 7; x += 19821258u;
    x ^= x << 9; x ^= x >> 8; x += 19829177u;
    x ^= x << 10; x ^= x >> 9; x += 19837096u;
    x ^= x << 11; x ^= x >> 10; x += 19845015u;
    x ^= x << 12; x ^= x >> 11; x += 19852934u;
    x ^= x << 13; x ^= x >> 12; x += 19860853u;
    x ^= x << 1; x ^= x >> 13; x += 19868772u;
    x ^= x << 2; x ^= x >> 14; x += 19876691u;
    x ^= x << 3; x ^= x >> 15; x += 19884610u;
    x ^= x << 4; x ^= x >> 16; x += 19892529u;
    x ^= x << 5; x ^= x >> 17; x += 19900448u;
    x ^= x << 6; x ^= x >> 18; x += 19908367u;
    x ^= x << 7; x ^= x >> 19; x += 19916286u;
    x ^= x << 8; x ^= x >> 3; x += 19924205u;
    x ^= x << 9; x ^= x >> 4; x += 19932124u;
    x ^= x << 10; x ^= x >> 5; x += 19940043u;
    x ^= x << 11; x ^= x >> 6; x += 19947962u;
    x ^= x << 12; x ^= x >> 7; x += 19955881u;
    x ^= x << 13; x ^= x >> 8; x += 19963800u;
    x ^= x << 1; x ^= x >> 9; x += 19971719u;
    x ^= x << 2; x ^= x >> 10; x += 19979638u;
    x ^= x << 3; x ^= x >> 11; x += 19987557u;
    x ^= x << 4; x ^= x >> 12; x += 19995476u;
    x ^= x << 5; x ^= x >> 13; x += 20003395u;
    x ^= x << 6; x ^= x >> 14; x += 20011314u;
    x ^= x << 7; x ^= x >> 15; x += 20019233u;
    x ^= x << 8; x ^= x >> 16; x += 20027152u;
    x ^= x << 9; x ^= x >> 17; x += 20035071u;
    x ^= x << 10; x ^= x >> 18; x += 20042990u;
    x ^= x << 11; x ^= x >> 19; x += 20050909u;
    x ^= x << 12; x ^= x >> 3; x += 20058828u;
    x ^= x << 13; x ^= x >> 4; x += 20066747u;
    x ^= x << 1; x ^= x >> 5; x += 20074666u;
    x ^= x << 2; x ^= x >> 6; x += 20082585u;
    x ^= x << 3; x ^= x >> 7; x += 20090504u;
    x ^= x << 4; x ^= x >> 8; x += 20098423u;
    x ^= x << 5; x ^= x >> 9; x += 20106342u;
    x ^= x << 6; x ^= x >> 10; x += 20114261u;
    x ^= x << 7; x ^= x >> 11; x += 20122180u;
    x ^= x << 8; x ^= x >> 12; x += 20130099u;
    x ^= x << 9; x ^= x >> 13; x += 20138018u;
    x ^= x << 10; x ^= x >> 14; x += 20145937u;
    x ^= x << 11; x ^= x >> 15; x += 20153856u;
    x ^= x << 12; x ^= x >> 16; x += 20161775u;
    x ^= x << 13; x ^= x >> 17; x += 20169694u;
    x ^= x << 1; x ^= x >> 18; x += 20177613u;
    x ^= x << 2; x ^= x >> 19; x += 20185532u;
    x ^= x << 3; x ^= x >> 3; x += 20193451u;
    x ^= x << 4; x ^= x >> 4; x += 20201370u;
    x ^= x << 5; x ^= x >> 5; x += 20209289u;
    x ^= x << 6; x ^= x >> 6; x += 20217208u;
    x ^= x << 7; x ^= x >> 7; x += 20225127u;
    x ^= x << 8; x ^= x >> 8; x += 20233046u;
    x ^= x << 9; x ^= x >> 9; x += 20240965u;
    x ^= x << 10; x ^= x >> 10; x += 20248884u;
    x ^= x << 11; x ^= x >> 11; x += 20256803u;
    x ^= x << 12; x ^= x >> 12; x += 20264722u;
    x ^= x << 13; x ^= x >> 13; x += 20272641u;
    x ^= x << 1; x ^= x >> 14; x += 20280560u;
    x ^= x << 2; x ^= x >> 15; x += 20288479u;
    x ^= x << 3; x ^= x >> 16; x += 20296398u;
    x ^= x << 4; x ^= x >> 17; x += 20304317u;
    x ^= x << 5; x ^= x >> 18; x += 20312236u;
    x ^= x << 6; x ^= x >> 19; x += 20320155u;
    x ^= x << 7; x ^= x >> 3; x += 20328074u;
    x ^= x << 8; x ^= x >> 4; x += 20335993u;
    x ^= x << 9; x ^= x >> 5; x += 20343912u;
    x ^= x << 10; x ^= x >> 6; x += 20351831u;
    x ^= x << 11; x ^= x >> 7; x += 20359750u;
    x ^= x << 12; x ^= x >> 8; x += 20367669u;
    x ^= x << 13; x ^= x >> 9; x += 20375588u;
    x ^= x << 1; x ^= x >> 10; x += 20383507u;
    x ^= x << 2; x ^= x >> 11; x += 20391426u;
    x ^= x << 3; x ^= x >> 12; x += 20399345u;
    x ^= x << 4; x ^= x >> 13; x += 20407264u;
    x ^= x << 5; x ^= x >> 14; x += 20415183u;
    x ^= x << 6; x ^= x >> 15; x += 20423102u;
    x ^= x << 7; x ^= x >> 16; x += 20431021u;
    x ^= x << 8; x ^= x >> 17; x += 20438940u;
    x ^= x << 9; x ^= x >> 18; x += 20446859u;
    x ^= x << 10; x ^= x >> 19; x += 20454778u;
    x ^= x << 11; x ^= x >> 3; x += 20462697u;
    x ^= x << 12; x ^= x >> 4; x += 20470616u;
    x ^= x << 13; x ^= x >> 5; x += 20478535u;
    x ^= x << 1; x ^= x >> 6; x += 20486454u;
    x ^= x << 2; x ^= x >> 7; x += 20494373u;
    x ^= x << 3; x ^= x >> 8; x += 20502292u;
    x ^= x << 4; x ^= x >> 9; x += 20510211u;
    x ^= x << 5; x ^= x >> 10; x += 20518130u;
    x ^= x << 6; x ^= x >> 11; x += 20526049u;
    x ^= x << 7; x ^= x >> 12; x += 20533968u;
    x ^= x << 8; x ^= x >> 13; x += 20541887u;
    x ^= x << 9; x ^= x >> 14; x += 20549806u;
    x ^= x << 10; x ^= x >> 15; x += 20557725u;
    x ^= x << 11; x ^= x >> 16; x += 20565644u;
    x ^= x << 12; x ^= x >> 17; x += 20573563u;
    x ^= x << 13; x ^= x >> 18; x += 20581482u;
    x ^= x << 1; x ^= x >> 19; x += 20589401u;
    x ^= x << 2; x ^= x >> 3; x += 20597320u;
    x ^= x << 3; x ^= x >> 4; x += 20605239u;
    x ^= x << 4; x ^= x >> 5; x += 20613158u;
    x ^= x << 5; x ^= x >> 6; x += 20621077u;
    x ^= x << 6; x ^= x >> 7; x += 20628996u;
    x ^= x << 7; x ^= x >> 8; x += 20636915u;
    x ^= x << 8; x ^= x >> 9; x += 20644834u;
    x ^= x << 9; x ^= x >> 10; x += 20652753u;
    x ^= x << 10; x ^= x >> 11; x += 20660672u;
    x ^= x << 11; x ^= x >> 12; x += 20668591u;
    x ^= x << 12; x ^= x >> 13; x += 20676510u;
    x ^= x << 13; x ^= x >> 14; x += 20684429u;
    x ^= x << 1; x ^= x >> 15; x += 20692348u;
    x ^= x << 2; x ^= x >> 16; x += 20700267u;
    x ^= x << 3; x ^= x >> 17; x += 20708186u;
    x ^= x << 4; x ^= x >> 18; x += 20716105u;
    x ^= x << 5; x ^= x >> 19; x += 20724024u;
    x ^= x << 6; x ^= x >> 3; x += 20731943u;
    x ^= x << 7; x ^= x >> 4; x += 20739862u;
    x ^= x << 8; x ^= x >> 5; x += 20747781u;
    x ^= x << 9; x ^= x >> 6; x += 20755700u;
    x ^= x << 10; x ^= x >> 7; x += 20763619u;
    x ^= x << 11; x ^= x >> 8; x += 20771538u;
    x ^= x << 12; x ^= x >> 9; x += 20779457u;
    x ^= x << 13; x ^= x >> 10; x += 20787376u;
    x ^= x << 1; x ^= x >> 11; x += 20795295u;
    x ^= x << 2; x ^= x >> 12; x += 20803214u;
    x ^= x << 3; x ^= x >> 13; x += 20811133u;
    x ^= x << 4; x ^= x >> 14; x += 20819052u;
    x ^= x << 5; x ^= x >> 15; x += 20826971u;
    x ^= x << 6; x ^= x >> 16; x += 20834890u;
    x ^= x << 7; x ^= x >> 17; x += 20842809u;
    x ^= x << 8; x ^= x >> 18; x += 20850728u;
    x ^= x << 9; x ^= x >> 19; x += 20858647u;
    x ^= x << 10; x ^= x >> 3; x += 20866566u;
    x ^= x << 11; x ^= x >> 4; x += 20874485u;
    x ^= x << 12; x ^= x >> 5; x += 20882404u;
    x ^= x << 13; x ^= x >> 6; x += 20890323u;
    x ^= x << 1; x ^= x >> 7; x += 20898242u;
    x ^= x << 2; x ^= x >> 8; x += 20906161u;
    x ^= x << 3; x ^= x >> 9; x += 20914080u;
    x ^= x << 4; x ^= x >> 10; x += 20921999u;
    x ^= x << 5; x ^= x >> 11; x += 20929918u;
    x ^= x << 6; x ^= x >> 12; x += 20937837u;
    x ^= x << 7; x ^= x >> 13; x += 20945756u;
    x ^= x << 8; x ^= x >> 14; x += 20953675u;
    x ^= x << 9; x ^= x >> 15; x += 20961594u;
    x ^= x << 10; x ^= x >> 16; x += 20969513u;
    x ^= x << 11; x ^= x >> 17; x += 20977432u;
    x ^= x << 12; x ^= x >> 18; x += 20985351u;
    x ^= x << 13; x ^= x >> 19; x += 20993270u;
    x ^= x << 1; x ^= x >> 3; x += 21001189u;
    x ^= x << 2; x ^= x >> 4; x += 21009108u;
    x ^= x << 3; x ^= x >> 5; x += 21017027u;
    x ^= x << 4; x ^= x >> 6; x += 21024946u;
    x ^= x << 5; x ^= x >> 7; x += 21032865u;
    x ^= x << 6; x ^= x >> 8; x += 21040784u;
    x ^= x << 7; x ^= x >> 9; x += 21048703u;
    x ^= x << 8; x ^= x >> 10; x += 21056622u;
    x ^= x << 9; x ^= x >> 11; x += 21064541u;
    x ^= x << 10; x ^= x >> 12; x += 21072460u;
    x ^= x << 11; x ^= x >> 13; x += 21080379u;
    x ^= x << 12; x ^= x >> 14; x += 21088298u;
    x ^= x << 13; x ^= x >> 15; x += 21096217u;
    x ^= x << 1; x ^= x >> 16; x += 21104136u;
    x ^= x << 2; x ^= x >> 17; x += 21112055u;
    x ^= x << 3; x ^= x >> 18; x += 21119974u;
    x ^= x << 4; x ^= x >> 19; x += 21127893u;
    x ^= x << 5; x ^= x >> 3; x += 21135812u;
    x ^= x << 6; x ^= x >> 4; x += 21143731u;
    x ^= x << 7; x ^= x >> 5; x += 21151650u;
    x ^= x << 8; x ^= x >> 6; x += 21159569u;
    x ^= x << 9; x ^= x >> 7; x += 21167488u;
    x ^= x << 10; x ^= x >> 8; x += 21175407u;
    x ^= x << 11; x ^= x >> 9; x += 21183326u;
    x ^= x << 12; x ^= x >> 10; x += 21191245u;
    x ^= x << 13; x ^= x >> 11; x += 21199164u;
    x ^= x << 1; x ^= x >> 12; x += 21207083u;
    x ^= x << 2; x ^= x >> 13; x += 21215002u;
    x ^= x << 3; x ^= x >> 14; x += 21222921u;
    x ^= x << 4; x ^= x >> 15; x += 21230840u;
    x ^= x << 5; x ^= x >> 16; x += 21238759u;
    x ^= x << 6; x ^= x >> 17; x += 21246678u;
    x ^= x << 7; x ^= x >> 18; x += 21254597u;
    x ^= x << 8; x ^= x >> 19; x += 21262516u;
    x ^= x << 9; x ^= x >> 3; x += 21270435u;
    x ^= x << 10; x ^= x >> 4; x += 21278354u;
    x ^= x << 11; x ^= x >> 5; x += 21286273u;
    x ^= x << 12; x ^= x >> 6; x += 21294192u;
    x ^= x << 13; x ^= x >> 7; x += 21302111u;
    x ^= x << 1; x ^= x >> 8; x += 21310030u;
    x ^= x << 2; x ^= x >> 9; x += 21317949u;
    x ^= x << 3; x ^= x >> 10; x += 21325868u;
    x ^= x << 4; x ^= x >> 11; x += 21333787u;
    x ^= x << 5; x ^= x >> 12; x += 21341706u;
    x ^= x << 6; x ^= x >> 13; x += 21349625u;
    x ^= x << 7; x ^= x >> 14; x += 21357544u;
    x ^= x << 8; x ^= x >> 15; x += 21365463u;
    x ^= x << 9; x ^= x >> 16; x += 21373382u;
    x ^= x << 10; x ^= x >> 17; x += 21381301u;
    x ^= x << 11; x ^= x >> 18; x += 21389220u;
    x ^= x << 12; x ^= x >> 19; x += 21397139u;
    x ^= x << 13; x ^= x >> 3; x += 21405058u;
    x ^= x << 1; x ^= x >> 4; x += 21412977u;
    x ^= x << 2; x ^= x >> 5; x += 21420896u;
    x ^= x << 3; x ^= x >> 6; x += 21428815u;
    x ^= x << 4; x ^= x >> 7; x += 21436734u;
    x ^= x << 5; x ^= x >> 8; x += 21444653u;
    x ^= x << 6; x ^= x >> 9; x += 21452572u;
    x ^= x << 7; x ^= x >> 10; x += 21460491u;
    x ^= x << 8; x ^= x >> 11; x += 21468410u;
    x ^= x << 9; x ^= x >> 12; x += 21476329u;
    x ^= x << 10; x ^= x >> 13; x += 21484248u;
    x ^= x << 11; x ^= x >> 14; x += 21492167u;
    x ^= x << 12; x ^= x >> 15; x += 21500086u;
    x ^= x << 13; x ^= x >> 16; x += 21508005u;
    x ^= x << 1; x ^= x >> 17; x += 21515924u;
    x ^= x << 2; x ^= x >> 18; x += 21523843u;
    x ^= x << 3; x ^= x >> 19; x += 21531762u;
    x ^= x << 4; x ^= x >> 3; x += 21539681u;
    x ^= x << 5; x ^= x >> 4; x += 21547600u;
    x ^= x << 6; x ^= x >> 5; x += 21555519u;
    x ^= x << 7; x ^= x >> 6; x += 21563438u;
    x ^= x << 8; x ^= x >> 7; x += 21571357u;
    x ^= x << 9; x ^= x >> 8; x += 21579276u;
    x ^= x << 10; x ^= x >> 9; x += 21587195u;
    x ^= x << 11; x ^= x >> 10; x += 21595114u;
    x ^= x << 12; x ^= x >> 11; x += 21603033u;
    x ^= x << 13; x ^= x >> 12; x += 21610952u;
    x ^= x << 1; x ^= x >> 13; x += 21618871u;
    x ^= x << 2; x ^= x >> 14; x += 21626790u;
    x ^= x << 3; x ^= x >> 15; x += 21634709u;
    x ^= x << 4; x ^= x >> 16; x += 21642628u;
    x ^= x << 5; x ^= x >> 17; x += 21650547u;
    x ^= x << 6; x ^= x >> 18; x += 21658466u;
    x ^= x << 7; x ^= x >> 19; x += 21666385u;
    x ^= x << 8; x ^= x >> 3; x += 21674304u;
    x ^= x << 9; x ^= x >> 4; x += 21682223u;
    x ^= x << 10; x ^= x >> 5; x += 21690142u;
    x ^= x << 11; x ^= x >> 6; x += 21698061u;
    x ^= x << 12; x ^= x >> 7; x += 21705980u;
    x ^= x << 13; x ^= x >> 8; x += 21713899u;
    x ^= x << 1; x ^= x >> 9; x += 21721818u;
    x ^= x << 2; x ^= x >> 10; x += 21729737u;
    x ^= x << 3; x ^= x >> 11; x += 21737656u;
    x ^= x << 4; x ^= x >> 12; x += 21745575u;
    x ^= x << 5; x ^= x >> 13; x += 21753494u;
    x ^= x << 6; x ^= x >> 14; x += 21761413u;
    x ^= x << 7; x ^= x >> 15; x += 21769332u;
    x ^= x << 8; x ^= x >> 16; x += 21777251u;
    x ^= x << 9; x ^= x >> 17; x += 21785170u;
    x ^= x << 10; x ^= x >> 18; x += 21793089u;
    x ^= x << 11; x ^= x >> 19; x += 21801008u;
    x ^= x << 12; x ^= x >> 3; x += 21808927u;
    x ^= x << 13; x ^= x >> 4; x += 21816846u;
    x ^= x << 1; x ^= x >> 5; x += 21824765u;
    x ^= x << 2; x ^= x >> 6; x += 21832684u;
    x ^= x << 3; x ^= x >> 7; x += 21840603u;
    x ^= x << 4; x ^= x >> 8; x += 21848522u;
    x ^= x << 5; x ^= x >> 9; x += 21856441u;
    x ^= x << 6; x ^= x >> 10; x += 21864360u;
    x ^= x << 7; x ^= x >> 11; x += 21872279u;
    x ^= x << 8; x ^= x >> 12; x += 21880198u;
    x ^= x << 9; x ^= x >> 13; x += 21888117u;
    x ^= x << 10; x ^= x >> 14; x += 21896036u;
    x ^= x << 11; x ^= x >> 15; x += 21903955u;
    x ^= x << 12; x ^= x >> 16; x += 21911874u;
    x ^= x << 13; x ^= x >> 17; x += 21919793u;
    x ^= x << 1; x ^= x >> 18; x += 21927712u;
    x ^= x << 2; x ^= x >> 19; x += 21935631u;
    x ^= x << 3; x ^= x >> 3; x += 21943550u;
    x ^= x << 4; x ^= x >> 4; x += 21951469u;
    x ^= x << 5; x ^= x >> 5; x += 21959388u;
    x ^= x << 6; x ^= x >> 6; x += 21967307u;
    x ^= x << 7; x ^= x >> 7; x += 21975226u;
    x ^= x << 8; x ^= x >> 8; x += 21983145u;
    x ^= x << 9; x ^= x >> 9; x += 21991064u;
    x ^= x << 10; x ^= x >> 10; x += 21998983u;
    x ^= x << 11; x ^= x >> 11; x += 22006902u;
    x ^= x << 12; x ^= x >> 12; x += 22014821u;
    x ^= x << 13; x ^= x >> 13; x += 22022740u;
    x ^= x << 1; x ^= x >> 14; x += 22030659u;
    x ^= x << 2; x ^= x >> 15; x += 22038578u;
    x ^= x << 3; x ^= x >> 16; x += 22046497u;
    x ^= x << 4; x ^= x >> 17; x += 22054416u;
    x ^= x << 5; x ^= x >> 18; x += 22062335u;
    x ^= x << 6; x ^= x >> 19; x += 22070254u;
    x ^= x << 7; x ^= x >> 3; x += 22078173u;
    x ^= x << 8; x ^= x >> 4; x += 22086092u;
    x ^= x << 9; x ^= x >> 5; x += 22094011u;
    x ^= x << 10; x ^= x >> 6; x += 22101930u;
    x ^= x << 11; x ^= x >> 7; x += 22109849u;
    x ^= x << 12; x ^= x >> 8; x += 22117768u;
    x ^= x << 13; x ^= x >> 9; x += 22125687u;
    x ^= x << 1; x ^= x >> 10; x += 22133606u;
    x ^= x << 2; x ^= x >> 11; x += 22141525u;
    x ^= x << 3; x ^= x >> 12; x += 22149444u;
    x ^= x << 4; x ^= x >> 13; x += 22157363u;
    x ^= x << 5; x ^= x >> 14; x += 22165282u;
    x ^= x << 6; x ^= x >> 15; x += 22173201u;
    x ^= x << 7; x ^= x >> 16; x += 22181120u;
    x ^= x << 8; x ^= x >> 17; x += 22189039u;
    x ^= x << 9; x ^= x >> 18; x += 22196958u;
    x ^= x << 10; x ^= x >> 19; x += 22204877u;
    x ^= x << 11; x ^= x >> 3; x += 22212796u;
    x ^= x << 12; x ^= x >> 4; x += 22220715u;
    x ^= x << 13; x ^= x >> 5; x += 22228634u;
    x ^= x << 1; x ^= x >> 6; x += 22236553u;
    x ^= x << 2; x ^= x >> 7; x += 22244472u;
    x ^= x << 3; x ^= x >> 8; x += 22252391u;
    x ^= x << 4; x ^= x >> 9; x += 22260310u;
    x ^= x << 5; x ^= x >> 10; x += 22268229u;
    x ^= x << 6; x ^= x >> 11; x += 22276148u;
    x ^= x << 7; x ^= x >> 12; x += 22284067u;
    x ^= x << 8; x ^= x >> 13; x += 22291986u;
    x ^= x << 9; x ^= x >> 14; x += 22299905u;
    x ^= x << 10; x ^= x >> 15; x += 22307824u;
    x ^= x << 11; x ^= x >> 16; x += 22315743u;
    x ^= x << 12; x ^= x >> 17; x += 22323662u;
    x ^= x << 13; x ^= x >> 18; x += 22331581u;
    x ^= x << 1; x ^= x >> 19; x += 22339500u;
    x ^= x << 2; x ^= x >> 3; x += 22347419u;
    x ^= x << 3; x ^= x >> 4; x += 22355338u;
    x ^= x << 4; x ^= x >> 5; x += 22363257u;
    x ^= x << 5; x ^= x >> 6; x += 22371176u;
    x ^= x << 6; x ^= x >> 7; x += 22379095u;
    x ^= x << 7; x ^= x >> 8; x += 22387014u;
    x ^= x << 8; x ^= x >> 9; x += 22394933u;
    x ^= x << 9; x ^= x >> 10; x += 22402852u;
    x ^= x << 10; x ^= x >> 11; x += 22410771u;
    x ^= x << 11; x ^= x >> 12; x += 22418690u;
    x ^= x << 12; x ^= x >> 13; x += 22426609u;
    x ^= x << 13; x ^= x >> 14; x += 22434528u;
    x ^= x << 1; x ^= x >> 15; x += 22442447u;
    x ^= x << 2; x ^= x >> 16; x += 22450366u;
    x ^= x << 3; x ^= x >> 17; x += 22458285u;
    x ^= x << 4; x ^= x >> 18; x += 22466204u;
    x ^= x << 5; x ^= x >> 19; x += 22474123u;
    x ^= x << 6; x ^= x >> 3; x += 22482042u;
    x ^= x << 7; x ^= x >> 4; x += 22489961u;
    x ^= x << 8; x ^= x >> 5; x += 22497880u;
    x ^= x << 9; x ^= x >> 6; x += 22505799u;
    x ^= x << 10; x ^= x >> 7; x += 22513718u;
    x ^= x << 11; x ^= x >> 8; x += 22521637u;
    x ^= x << 12; x ^= x >> 9; x += 22529556u;
    x ^= x << 13; x ^= x >> 10; x += 22537475u;
    x ^= x << 1; x ^= x >> 11; x += 22545394u;
    x ^= x << 2; x ^= x >> 12; x += 22553313u;
    x ^= x << 3; x ^= x >> 13; x += 22561232u;
    x ^= x << 4; x ^= x >> 14; x += 22569151u;
    x ^= x << 5; x ^= x >> 15; x += 22577070u;
    x ^= x << 6; x ^= x >> 16; x += 22584989u;
    x ^= x << 7; x ^= x >> 17; x += 22592908u;
    x ^= x << 8; x ^= x >> 18; x += 22600827u;
    x ^= x << 9; x ^= x >> 19; x += 22608746u;
    x ^= x << 10; x ^= x >> 3; x += 22616665u;
    x ^= x << 11; x ^= x >> 4; x += 22624584u;
    x ^= x << 12; x ^= x >> 5; x += 22632503u;
    x ^= x << 13; x ^= x >> 6; x += 22640422u;
    x ^= x << 1; x ^= x >> 7; x += 22648341u;
    x ^= x << 2; x ^= x >> 8; x += 22656260u;
    x ^= x << 3; x ^= x >> 9; x += 22664179u;
    x ^= x << 4; x ^= x >> 10; x += 22672098u;
    x ^= x << 5; x ^= x >> 11; x += 22680017u;
    x ^= x << 6; x ^= x >> 12; x += 22687936u;
    x ^= x << 7; x ^= x >> 13; x += 22695855u;
    x ^= x << 8; x ^= x >> 14; x += 22703774u;
    x ^= x << 9; x ^= x >> 15; x += 22711693u;
    x ^= x << 10; x ^= x >> 16; x += 22719612u;
    x ^= x << 11; x ^= x >> 17; x += 22727531u;
    x ^= x << 12; x ^= x >> 18; x += 22735450u;
    x ^= x << 13; x ^= x >> 19; x += 22743369u;
    x ^= x << 1; x ^= x >> 3; x += 22751288u;
    x ^= x << 2; x ^= x >> 4; x += 22759207u;
    x ^= x << 3; x ^= x >> 5; x += 22767126u;
    x ^= x << 4; x ^= x >> 6; x += 22775045u;
    x ^= x << 5; x ^= x >> 7; x += 22782964u;
    x ^= x << 6; x ^= x >> 8; x += 22790883u;
    x ^= x << 7; x ^= x >> 9; x += 22798802u;
    x ^= x << 8; x ^= x >> 10; x += 22806721u;
    x ^= x << 9; x ^= x >> 11; x += 22814640u;
    x ^= x << 10; x ^= x >> 12; x += 22822559u;
    x ^= x << 11; x ^= x >> 13; x += 22830478u;
    x ^= x << 12; x ^= x >> 14; x += 22838397u;
    x ^= x << 13; x ^= x >> 15; x += 22846316u;
    x ^= x << 1; x ^= x >> 16; x += 22854235u;
    x ^= x << 2; x ^= x >> 17; x += 22862154u;
    x ^= x << 3; x ^= x >> 18; x += 22870073u;
    x ^= x << 4; x ^= x >> 19; x += 22877992u;
    x ^= x << 5; x ^= x >> 3; x += 22885911u;
    x ^= x << 6; x ^= x >> 4; x += 22893830u;
    x ^= x << 7; x ^= x >> 5; x += 22901749u;
    x ^= x << 8; x ^= x >> 6; x += 22909668u;
    x ^= x << 9; x ^= x >> 7; x += 22917587u;
    x ^= x << 10; x ^= x >> 8; x += 22925506u;
    x ^= x << 11; x ^= x >> 9; x += 22933425u;
    x ^= x << 12; x ^= x >> 10; x += 22941344u;
    x ^= x << 13; x ^= x >> 11; x += 22949263u;
    x ^= x << 1; x ^= x >> 12; x += 22957182u;
    x ^= x << 2; x ^= x >> 13; x += 22965101u;
    x ^= x << 3; x ^= x >> 14; x += 22973020u;
    x ^= x << 4; x ^= x >> 15; x += 22980939u;
    x ^= x << 5; x ^= x >> 16; x += 22988858u;
    x ^= x << 6; x ^= x >> 17; x += 22996777u;
    x ^= x << 7; x ^= x >> 18; x += 23004696u;
    x ^= x << 8; x ^= x >> 19; x += 23012615u;
    x ^= x << 9; x ^= x >> 3; x += 23020534u;
    x ^= x << 10; x ^= x >> 4; x += 23028453u;
    x ^= x << 11; x ^= x >> 5; x += 23036372u;
    x ^= x << 12; x ^= x >> 6; x += 23044291u;
    x ^= x << 13; x ^= x >> 7; x += 23052210u;
    x ^= x << 1; x ^= x >> 8; x += 23060129u;
    x ^= x << 2; x ^= x >> 9; x += 23068048u;
    x ^= x << 3; x ^= x >> 10; x += 23075967u;
    x ^= x << 4; x ^= x >> 11; x += 23083886u;
    x ^= x << 5; x ^= x >> 12; x += 23091805u;
    x ^= x << 6; x ^= x >> 13; x += 23099724u;
    x ^= x << 7; x ^= x >> 14; x += 23107643u;
    x ^= x << 8; x ^= x >> 15; x += 23115562u;
    x ^= x << 9; x ^= x >> 16; x += 23123481u;
    x ^= x << 10; x ^= x >> 17; x += 23131400u;
    x ^= x << 11; x ^= x >> 18; x += 23139319u;
    x ^= x << 12; x ^= x >> 19; x += 23147238u;
    x ^= x << 13; x ^= x >> 3; x += 23155157u;
    x ^= x << 1; x ^= x >> 4; x += 23163076u;
    x ^= x << 2; x ^= x >> 5; x += 23170995u;
    x ^= x << 3; x ^= x >> 6; x += 23178914u;
    x ^= x << 4; x ^= x >> 7; x += 23186833u;
    x ^= x << 5; x ^= x >> 8; x += 23194752u;
    x ^= x << 6; x ^= x >> 9; x += 23202671u;
    x ^= x << 7; x ^= x >> 10; x += 23210590u;
    x ^= x << 8; x ^= x >> 11; x += 23218509u;
    x ^= x << 9; x ^= x >> 12; x += 23226428u;
    x ^= x << 10; x ^= x >> 13; x += 23234347u;
    x ^= x << 11; x ^= x >> 14; x += 23242266u;
    x ^= x << 12; x ^= x >> 15; x += 23250185u;
    x ^= x << 13; x ^= x >> 16; x += 23258104u;
    x ^= x << 1; x ^= x >> 17; x += 23266023u;
    x ^= x << 2; x ^= x >> 18; x += 23273942u;
    x ^= x << 3; x ^= x >> 19; x += 23281861u;
    x ^= x << 4; x ^= x >> 3; x += 23289780u;
    x ^= x << 5; x ^= x >> 4; x += 23297699u;
    x ^= x << 6; x ^= x >> 5; x += 23305618u;
    x ^= x << 7; x ^= x >> 6; x += 23313537u;
    x ^= x << 8; x ^= x >> 7; x += 23321456u;
    x ^= x << 9; x ^= x >> 8; x += 23329375u;
    x ^= x << 10; x ^= x >> 9; x += 23337294u;
    x ^= x << 11; x ^= x >> 10; x += 23345213u;
    x ^= x << 12; x ^= x >> 11; x += 23353132u;
    x ^= x << 13; x ^= x >> 12; x += 23361051u;
    x ^= x << 1; x ^= x >> 13; x += 23368970u;
    x ^= x << 2; x ^= x >> 14; x += 23376889u;
    x ^= x << 3; x ^= x >> 15; x += 23384808u;
    x ^= x << 4; x ^= x >> 16; x += 23392727u;
    x ^= x << 5; x ^= x >> 17; x += 23400646u;
    x ^= x << 6; x ^= x >> 18; x += 23408565u;
    x ^= x << 7; x ^= x >> 19; x += 23416484u;
    x ^= x << 8; x ^= x >> 3; x += 23424403u;
    x ^= x << 9; x ^= x >> 4; x += 23432322u;
    x ^= x << 10; x ^= x >> 5; x += 23440241u;
    x ^= x << 11; x ^= x >> 6; x += 23448160u;
    x ^= x << 12; x ^= x >> 7; x += 23456079u;
    x ^= x << 13; x ^= x >> 8; x += 23463998u;
    x ^= x << 1; x ^= x >> 9; x += 23471917u;
    x ^= x << 2; x ^= x >> 10; x += 23479836u;
    x ^= x << 3; x ^= x >> 11; x += 23487755u;
    x ^= x << 4; x ^= x >> 12; x += 23495674u;
    x ^= x << 5; x ^= x >> 13; x += 23503593u;
    x ^= x << 6; x ^= x >> 14; x += 23511512u;
    x ^= x << 7; x ^= x >> 15; x += 23519431u;
    x ^= x << 8; x ^= x >> 16; x += 23527350u;
    x ^= x << 9; x ^= x >> 17; x += 23535269u;
    x ^= x << 10; x ^= x >> 18; x += 23543188u;
    x ^= x << 11; x ^= x >> 19; x += 23551107u;
    x ^= x << 12; x ^= x >> 3; x += 23559026u;
    x ^= x << 13; x ^= x >> 4; x += 23566945u;
    x ^= x << 1; x ^= x >> 5; x += 23574864u;
    x ^= x << 2; x ^= x >> 6; x += 23582783u;
    x ^= x << 3; x ^= x >> 7; x += 23590702u;
    x ^= x << 4; x ^= x >> 8; x += 23598621u;
    x ^= x << 5; x ^= x >> 9; x += 23606540u;
    x ^= x << 6; x ^= x >> 10; x += 23614459u;
    x ^= x << 7; x ^= x >> 11; x += 23622378u;
    x ^= x << 8; x ^= x >> 12; x += 23630297u;
    x ^= x << 9; x ^= x >> 13; x += 23638216u;
    x ^= x << 10; x ^= x >> 14; x += 23646135u;
    x ^= x << 11; x ^= x >> 15; x += 23654054u;
    x ^= x << 12; x ^= x >> 16; x += 23661973u;
    x ^= x << 13; x ^= x >> 17; x += 23669892u;
    x ^= x << 1; x ^= x >> 18; x += 23677811u;
    x ^= x << 2; x ^= x >> 19; x += 23685730u;
    x ^= x << 3; x ^= x >> 3; x += 23693649u;
    x ^= x << 4; x ^= x >> 4; x += 23701568u;
    x ^= x << 5; x ^= x >> 5; x += 23709487u;
    x ^= x << 6; x ^= x >> 6; x += 23717406u;
    x ^= x << 7; x ^= x >> 7; x += 23725325u;
    x ^= x << 8; x ^= x >> 8; x += 23733244u;
    x ^= x << 9; x ^= x >> 9; x += 23741163u;
    x ^= x << 10; x ^= x >> 10; x += 23749082u;
    x ^= x << 11; x ^= x >> 11; x += 23757001u;
    x ^= x << 12; x ^= x >> 12; x += 23764920u;
    x ^= x << 13; x ^= x >> 13; x += 23772839u;
    x ^= x << 1; x ^= x >> 14; x += 23780758u;
    x ^= x << 2; x ^= x >> 15; x += 23788677u;
    x ^= x << 3; x ^= x >> 16; x += 23796596u;
    x ^= x << 4; x ^= x >> 17; x += 23804515u;
    x ^= x << 5; x ^= x >> 18; x += 23812434u;
    x ^= x << 6; x ^= x >> 19; x += 23820353u;
    x ^= x << 7; x ^= x >> 3; x += 23828272u;
    x ^= x << 8; x ^= x >> 4; x += 23836191u;
    x ^= x << 9; x ^= x >> 5; x += 23844110u;
    x ^= x << 10; x ^= x >> 6; x += 23852029u;
    x ^= x << 11; x ^= x >> 7; x += 23859948u;
    x ^= x << 12; x ^= x >> 8; x += 23867867u;
    x ^= x << 13; x ^= x >> 9; x += 23875786u;
    x ^= x << 1; x ^= x >> 10; x += 23883705u;
    x ^= x << 2; x ^= x >> 11; x += 23891624u;
    x ^= x << 3; x ^= x >> 12; x += 23899543u;
    x ^= x << 4; x ^= x >> 13; x += 23907462u;
    x ^= x << 5; x ^= x >> 14; x += 23915381u;
    x ^= x << 6; x ^= x >> 15; x += 23923300u;
    x ^= x << 7; x ^= x >> 16; x += 23931219u;
    x ^= x << 8; x ^= x >> 17; x += 23939138u;
    x ^= x << 9; x ^= x >> 18; x += 23947057u;
    x ^= x << 10; x ^= x >> 19; x += 23954976u;
    x ^= x << 11; x ^= x >> 3; x += 23962895u;
    x ^= x << 12; x ^= x >> 4; x += 23970814u;
    x ^= x << 13; x ^= x >> 5; x += 23978733u;
    x ^= x << 1; x ^= x >> 6; x += 23986652u;
    x ^= x << 2; x ^= x >> 7; x += 23994571u;
    x ^= x << 3; x ^= x >> 8; x += 24002490u;
    x ^= x << 4; x ^= x >> 9; x += 24010409u;
    x ^= x << 5; x ^= x >> 10; x += 24018328u;
    x ^= x << 6; x ^= x >> 11; x += 24026247u;
    x ^= x << 7; x ^= x >> 12; x += 24034166u;
    x ^= x << 8; x ^= x >> 13; x += 24042085u;
    x ^= x << 9; x ^= x >> 14; x += 24050004u;
    x ^= x << 10; x ^= x >> 15; x += 24057923u;
    x ^= x << 11; x ^= x >> 16; x += 24065842u;
    x ^= x << 12; x ^= x >> 17; x += 24073761u;
    x ^= x << 13; x ^= x >> 18; x += 24081680u;
    x ^= x << 1; x ^= x >> 19; x += 24089599u;
    x ^= x << 2; x ^= x >> 3; x += 24097518u;
    x ^= x << 3; x ^= x >> 4; x += 24105437u;
    x ^= x << 4; x ^= x >> 5; x += 24113356u;
    x ^= x << 5; x ^= x >> 6; x += 24121275u;
    x ^= x << 6; x ^= x >> 7; x += 24129194u;
    x ^= x << 7; x ^= x >> 8; x += 24137113u;
    x ^= x << 8; x ^= x >> 9; x += 24145032u;
    x ^= x << 9; x ^= x >> 10; x += 24152951u;
    x ^= x << 10; x ^= x >> 11; x += 24160870u;
    x ^= x << 11; x ^= x >> 12; x += 24168789u;
    x ^= x << 12; x ^= x >> 13; x += 24176708u;
    x ^= x << 13; x ^= x >> 14; x += 24184627u;
    x ^= x << 1; x ^= x >> 15; x += 24192546u;
    x ^= x << 2; x ^= x >> 16; x += 24200465u;
    x ^= x << 3; x ^= x >> 17; x += 24208384u;
    x ^= x << 4; x ^= x >> 18; x += 24216303u;
    x ^= x << 5; x ^= x >> 19; x += 24224222u;
    x ^= x << 6; x ^= x >> 3; x += 24232141u;
    x ^= x << 7; x ^= x >> 4; x += 24240060u;
    x ^= x << 8; x ^= x >> 5; x += 24247979u;
    x ^= x << 9; x ^= x >> 6; x += 24255898u;
    x ^= x << 10; x ^= x >> 7; x += 24263817u;
    x ^= x << 11; x ^= x >> 8; x += 24271736u;
    x ^= x << 12; x ^= x >> 9; x += 24279655u;
    x ^= x << 13; x ^= x >> 10; x += 24287574u;
    x ^= x << 1; x ^= x >> 11; x += 24295493u;
    x ^= x << 2; x ^= x >> 12; x += 24303412u;
    x ^= x << 3; x ^= x >> 13; x += 24311331u;
    x ^= x << 4; x ^= x >> 14; x += 24319250u;
    x ^= x << 5; x ^= x >> 15; x += 24327169u;
    x ^= x << 6; x ^= x >> 16; x += 24335088u;
    x ^= x << 7; x ^= x >> 17; x += 24343007u;
    x ^= x << 8; x ^= x >> 18; x += 24350926u;
    x ^= x << 9; x ^= x >> 19; x += 24358845u;
    x ^= x << 10; x ^= x >> 3; x += 24366764u;
    x ^= x << 11; x ^= x >> 4; x += 24374683u;
    x ^= x << 12; x ^= x >> 5; x += 24382602u;
    x ^= x << 13; x ^= x >> 6; x += 24390521u;
    x ^= x << 1; x ^= x >> 7; x += 24398440u;
    x ^= x << 2; x ^= x >> 8; x += 24406359u;
    x ^= x << 3; x ^= x >> 9; x += 24414278u;
    x ^= x << 4; x ^= x >> 10; x += 24422197u;
    x ^= x << 5; x ^= x >> 11; x += 24430116u;
    x ^= x << 6; x ^= x >> 12; x += 24438035u;
    x ^= x << 7; x ^= x >> 13; x += 24445954u;
    x ^= x << 8; x ^= x >> 14; x += 24453873u;
    x ^= x << 9; x ^= x >> 15; x += 24461792u;
    x ^= x << 10; x ^= x >> 16; x += 24469711u;
    x ^= x << 11; x ^= x >> 17; x += 24477630u;
    x ^= x << 12; x ^= x >> 18; x += 24485549u;
    x ^= x << 13; x ^= x >> 19; x += 24493468u;
    x ^= x << 1; x ^= x >> 3; x += 24501387u;
    x ^= x << 2; x ^= x >> 4; x += 24509306u;
    x ^= x << 3; x ^= x >> 5; x += 24517225u;
    x ^= x << 4; x ^= x >> 6; x += 24525144u;
    x ^= x << 5; x ^= x >> 7; x += 24533063u;
    x ^= x << 6; x ^= x >> 8; x += 24540982u;
    x ^= x << 7; x ^= x >> 9; x += 24548901u;
    x ^= x << 8; x ^= x >> 10; x += 24556820u;
    x ^= x << 9; x ^= x >> 11; x += 24564739u;
    x ^= x << 10; x ^= x >> 12; x += 24572658u;
    x ^= x << 11; x ^= x >> 13; x += 24580577u;
    x ^= x << 12; x ^= x >> 14; x += 24588496u;
    x ^= x << 13; x ^= x >> 15; x += 24596415u;
    x ^= x << 1; x ^= x >> 16; x += 24604334u;
    x ^= x << 2; x ^= x >> 17; x += 24612253u;
    x ^= x << 3; x ^= x >> 18; x += 24620172u;
    x ^= x << 4; x ^= x >> 19; x += 24628091u;
    x ^= x << 5; x ^= x >> 3; x += 24636010u;
    x ^= x << 6; x ^= x >> 4; x += 24643929u;
    x ^= x << 7; x ^= x >> 5; x += 24651848u;
    x ^= x << 8; x ^= x >> 6; x += 24659767u;
    x ^= x << 9; x ^= x >> 7; x += 24667686u;
    x ^= x << 10; x ^= x >> 8; x += 24675605u;
    x ^= x << 11; x ^= x >> 9; x += 24683524u;
    x ^= x << 12; x ^= x >> 10; x += 24691443u;
    x ^= x << 13; x ^= x >> 11; x += 24699362u;
    x ^= x << 1; x ^= x >> 12; x += 24707281u;
    x ^= x << 2; x ^= x >> 13; x += 24715200u;
    x ^= x << 3; x ^= x >> 14; x += 24723119u;
    x ^= x << 4; x ^= x >> 15; x += 24731038u;
    x ^= x << 5; x ^= x >> 16; x += 24738957u;
    x ^= x << 6; x ^= x >> 17; x += 24746876u;
    x ^= x << 7; x ^= x >> 18; x += 24754795u;
    x ^= x << 8; x ^= x >> 19; x += 24762714u;
    x ^= x << 9; x ^= x >> 3; x += 24770633u;
    x ^= x << 10; x ^= x >> 4; x += 24778552u;
    x ^= x << 11; x ^= x >> 5; x += 24786471u;
    x ^= x << 12; x ^= x >> 6; x += 24794390u;
    x ^= x << 13; x ^= x >> 7; x += 24802309u;
    x ^= x << 1; x ^= x >> 8; x += 24810228u;
    x ^= x << 2; x ^= x >> 9; x += 24818147u;
    x ^= x << 3; x ^= x >> 10; x += 24826066u;
    x ^= x << 4; x ^= x >> 11; x += 24833985u;
    x ^= x << 5; x ^= x >> 12; x += 24841904u;
    x ^= x << 6; x ^= x >> 13; x += 24849823u;
    x ^= x << 7; x ^= x >> 14; x += 24857742u;
    x ^= x << 8; x ^= x >> 15; x += 24865661u;
    x ^= x << 9; x ^= x >> 16; x += 24873580u;
    x ^= x << 10; x ^= x >> 17; x += 24881499u;
    x ^= x << 11; x ^= x >> 18; x += 24889418u;
    x ^= x << 12; x ^= x >> 19; x += 24897337u;
    x ^= x << 13; x ^= x >> 3; x += 24905256u;
    x ^= x << 1; x ^= x >> 4; x += 24913175u;
    x ^= x << 2; x ^= x >> 5; x += 24921094u;
    x ^= x << 3; x ^= x >> 6; x += 24929013u;
    x ^= x << 4; x ^= x >> 7; x += 24936932u;
    x ^= x << 5; x ^= x >> 8; x += 24944851u;
    x ^= x << 6; x ^= x >> 9; x += 24952770u;
    x ^= x << 7; x ^= x >> 10; x += 24960689u;
    x ^= x << 8; x ^= x >> 11; x += 24968608u;
    x ^= x << 9; x ^= x >> 12; x += 24976527u;
    x ^= x << 10; x ^= x >> 13; x += 24984446u;
    x ^= x << 11; x ^= x >> 14; x += 24992365u;
    x ^= x << 12; x ^= x >> 15; x += 25000284u;
    x ^= x << 13; x ^= x >> 16; x += 25008203u;
    x ^= x << 1; x ^= x >> 17; x += 25016122u;
    x ^= x << 2; x ^= x >> 18; x += 25024041u;
    x ^= x << 3; x ^= x >> 19; x += 25031960u;
    x ^= x << 4; x ^= x >> 3; x += 25039879u;
    x ^= x << 5; x ^= x >> 4; x += 25047798u;
    x ^= x << 6; x ^= x >> 5; x += 25055717u;
    x ^= x << 7; x ^= x >> 6; x += 25063636u;
    x ^= x << 8; x ^= x >> 7; x += 25071555u;
    x ^= x << 9; x ^= x >> 8; x += 25079474u;
    x ^= x << 10; x ^= x >> 9; x += 25087393u;
    x ^= x << 11; x ^= x >> 10; x += 25095312u;
    x ^= x << 12; x ^= x >> 11; x += 25103231u;
    x ^= x << 13; x ^= x >> 12; x += 25111150u;
    x ^= x << 1; x ^= x >> 13; x += 25119069u;
    x ^= x << 2; x ^= x >> 14; x += 25126988u;
    x ^= x << 3; x ^= x >> 15; x += 25134907u;
    x ^= x << 4; x ^= x >> 16; x += 25142826u;
    x ^= x << 5; x ^= x >> 17; x += 25150745u;
    x ^= x << 6; x ^= x >> 18; x += 25158664u;
    x ^= x << 7; x ^= x >> 19; x += 25166583u;
    x ^= x << 8; x ^= x >> 3; x += 25174502u;
    x ^= x << 9; x ^= x >> 4; x += 25182421u;
    x ^= x << 10; x ^= x >> 5; x += 25190340u;
    x ^= x << 11; x ^= x >> 6; x += 25198259u;
    x ^= x << 12; x ^= x >> 7; x += 25206178u;
    x ^= x << 13; x ^= x >> 8; x += 25214097u;
    x ^= x << 1; x ^= x >> 9; x += 25222016u;
    x ^= x << 2; x ^= x >> 10; x += 25229935u;
    x ^= x << 3; x ^= x >> 11; x += 25237854u;
    x ^= x << 4; x ^= x >> 12; x += 25245773u;
    x ^= x << 5; x ^= x >> 13; x += 25253692u;
    x ^= x << 6; x ^= x >> 14; x += 25261611u;
    x ^= x << 7; x ^= x >> 15; x += 25269530u;
    x ^= x << 8; x ^= x >> 16; x += 25277449u;
    x ^= x << 9; x ^= x >> 17; x += 25285368u;
    x ^= x << 10; x ^= x >> 18; x += 25293287u;
    x ^= x << 11; x ^= x >> 19; x += 25301206u;
    x ^= x << 12; x ^= x >> 3; x += 25309125u;
    x ^= x << 13; x ^= x >> 4; x += 25317044u;
    x ^= x << 1; x ^= x >> 5; x += 25324963u;
    x ^= x << 2; x ^= x >> 6; x += 25332882u;
    x ^= x << 3; x ^= x >> 7; x += 25340801u;
    x ^= x << 4; x ^= x >> 8; x += 25348720u;
    x ^= x << 5; x ^= x >> 9; x += 25356639u;
    x ^= x << 6; x ^= x >> 10; x += 25364558u;
    x ^= x << 7; x ^= x >> 11; x += 25372477u;
    x ^= x << 8; x ^= x >> 12; x += 25380396u;
    x ^= x << 9; x ^= x >> 13; x += 25388315u;
    x ^= x << 10; x ^= x >> 14; x += 25396234u;
    x ^= x << 11; x ^= x >> 15; x += 25404153u;
    x ^= x << 12; x ^= x >> 16; x += 25412072u;
    x ^= x << 13; x ^= x >> 17; x += 25419991u;
    x ^= x << 1; x ^= x >> 18; x += 25427910u;
    x ^= x << 2; x ^= x >> 19; x += 25435829u;
    x ^= x << 3; x ^= x >> 3; x += 25443748u;
    x ^= x << 4; x ^= x >> 4; x += 25451667u;
    x ^= x << 5; x ^= x >> 5; x += 25459586u;
    x ^= x << 6; x ^= x >> 6; x += 25467505u;
    x ^= x << 7; x ^= x >> 7; x += 25475424u;
    x ^= x << 8; x ^= x >> 8; x += 25483343u;
    x ^= x << 9; x ^= x >> 9; x += 25491262u;
    x ^= x << 10; x ^= x >> 10; x += 25499181u;
    x ^= x << 11; x ^= x >> 11; x += 25507100u;
    x ^= x << 12; x ^= x >> 12; x += 25515019u;
    x ^= x << 13; x ^= x >> 13; x += 25522938u;
    x ^= x << 1; x ^= x >> 14; x += 25530857u;
    x ^= x << 2; x ^= x >> 15; x += 25538776u;
    x ^= x << 3; x ^= x >> 16; x += 25546695u;
    x ^= x << 4; x ^= x >> 17; x += 25554614u;
    x ^= x << 5; x ^= x >> 18; x += 25562533u;
    x ^= x << 6; x ^= x >> 19; x += 25570452u;
    x ^= x << 7; x ^= x >> 3; x += 25578371u;
    x ^= x << 8; x ^= x >> 4; x += 25586290u;
    x ^= x << 9; x ^= x >> 5; x += 25594209u;
    x ^= x << 10; x ^= x >> 6; x += 25602128u;
    x ^= x << 11; x ^= x >> 7; x += 25610047u;
    x ^= x << 12; x ^= x >> 8; x += 25617966u;
    x ^= x << 13; x ^= x >> 9; x += 25625885u;
    x ^= x << 1; x ^= x >> 10; x += 25633804u;
    x ^= x << 2; x ^= x >> 11; x += 25641723u;
    x ^= x << 3; x ^= x >> 12; x += 25649642u;
    x ^= x << 4; x ^= x >> 13; x += 25657561u;
    x ^= x << 5; x ^= x >> 14; x += 25665480u;
    x ^= x << 6; x ^= x >> 15; x += 25673399u;
    x ^= x << 7; x ^= x >> 16; x += 25681318u;
    x ^= x << 8; x ^= x >> 17; x += 25689237u;
    x ^= x << 9; x ^= x >> 18; x += 25697156u;
    x ^= x << 10; x ^= x >> 19; x += 25705075u;
    x ^= x << 11; x ^= x >> 3; x += 25712994u;
    x ^= x << 12; x ^= x >> 4; x += 25720913u;
    x ^= x << 13; x ^= x >> 5; x += 25728832u;
    x ^= x << 1; x ^= x >> 6; x += 25736751u;
    x ^= x << 2; x ^= x >> 7; x += 25744670u;
    x ^= x << 3; x ^= x >> 8; x += 25752589u;
    x ^= x << 4; x ^= x >> 9; x += 25760508u;
    x ^= x << 5; x ^= x >> 10; x += 25768427u;
    x ^= x << 6; x ^= x >> 11; x += 25776346u;
    x ^= x << 7; x ^= x >> 12; x += 25784265u;
    x ^= x << 8; x ^= x >> 13; x += 25792184u;
    x ^= x << 9; x ^= x >> 14; x += 25800103u;
    x ^= x << 10; x ^= x >> 15; x += 25808022u;
    x ^= x << 11; x ^= x >> 16; x += 25815941u;
    x ^= x << 12; x ^= x >> 17; x += 25823860u;
    x ^= x << 13; x ^= x >> 18; x += 25831779u;
    x ^= x << 1; x ^= x >> 19; x += 25839698u;
    x ^= x << 2; x ^= x >> 3; x += 25847617u;
    x ^= x << 3; x ^= x >> 4; x += 25855536u;
    x ^= x << 4; x ^= x >> 5; x += 25863455u;
    x ^= x << 5; x ^= x >> 6; x += 25871374u;
    x ^= x << 6; x ^= x >> 7; x += 25879293u;
    x ^= x << 7; x ^= x >> 8; x += 25887212u;
    x ^= x << 8; x ^= x >> 9; x += 25895131u;
    x ^= x << 9; x ^= x >> 10; x += 25903050u;
    x ^= x << 10; x ^= x >> 11; x += 25910969u;
    x ^= x << 11; x ^= x >> 12; x += 25918888u;
    x ^= x << 12; x ^= x >> 13; x += 25926807u;
    x ^= x << 13; x ^= x >> 14; x += 25934726u;
    x ^= x << 1; x ^= x >> 15; x += 25942645u;
    x ^= x << 2; x ^= x >> 16; x += 25950564u;
    x ^= x << 3; x ^= x >> 17; x += 25958483u;
    x ^= x << 4; x ^= x >> 18; x += 25966402u;
    x ^= x << 5; x ^= x >> 19; x += 25974321u;
    x ^= x << 6; x ^= x >> 3; x += 25982240u;
    x ^= x << 7; x ^= x >> 4; x += 25990159u;
    x ^= x << 8; x ^= x >> 5; x += 25998078u;
    x ^= x << 9; x ^= x >> 6; x += 26005997u;
    x ^= x << 10; x ^= x >> 7; x += 26013916u;
    x ^= x << 11; x ^= x >> 8; x += 26021835u;
    x ^= x << 12; x ^= x >> 9; x += 26029754u;
    x ^= x << 13; x ^= x >> 10; x += 26037673u;
    x ^= x << 1; x ^= x >> 11; x += 26045592u;
    x ^= x << 2; x ^= x >> 12; x += 26053511u;
    x ^= x << 3; x ^= x >> 13; x += 26061430u;
    x ^= x << 4; x ^= x >> 14; x += 26069349u;
    x ^= x << 5; x ^= x >> 15; x += 26077268u;
    x ^= x << 6; x ^= x >> 16; x += 26085187u;
    x ^= x << 7; x ^= x >> 17; x += 26093106u;
    x ^= x << 8; x ^= x >> 18; x += 26101025u;
    x ^= x << 9; x ^= x >> 19; x += 26108944u;
    x ^= x << 10; x ^= x >> 3; x += 26116863u;
    x ^= x << 11; x ^= x >> 4; x += 26124782u;
    x ^= x << 12; x ^= x >> 5; x += 26132701u;
    x ^= x << 13; x ^= x >> 6; x += 26140620u;
    x ^= x << 1; x ^= x >> 7; x += 26148539u;
    x ^= x << 2; x ^= x >> 8; x += 26156458u;
    x ^= x << 3; x ^= x >> 9; x += 26164377u;
    x ^= x << 4; x ^= x >> 10; x += 26172296u;
    x ^= x << 5; x ^= x >> 11; x += 26180215u;
    x ^= x << 6; x ^= x >> 12; x += 26188134u;
    x ^= x << 7; x ^= x >> 13; x += 26196053u;
    x ^= x << 8; x ^= x >> 14; x += 26203972u;
    x ^= x << 9; x ^= x >> 15; x += 26211891u;
    x ^= x << 10; x ^= x >> 16; x += 26219810u;
    x ^= x << 11; x ^= x >> 17; x += 26227729u;
    x ^= x << 12; x ^= x >> 18; x += 26235648u;
    x ^= x << 13; x ^= x >> 19; x += 26243567u;
    x ^= x << 1; x ^= x >> 3; x += 26251486u;
    x ^= x << 2; x ^= x >> 4; x += 26259405u;
    x ^= x << 3; x ^= x >> 5; x += 26267324u;
    x ^= x << 4; x ^= x >> 6; x += 26275243u;
    x ^= x << 5; x ^= x >> 7; x += 26283162u;
    x ^= x << 6; x ^= x >> 8; x += 26291081u;
    x ^= x << 7; x ^= x >> 9; x += 26299000u;
    x ^= x << 8; x ^= x >> 10; x += 26306919u;
    x ^= x << 9; x ^= x >> 11; x += 26314838u;
    x ^= x << 10; x ^= x >> 12; x += 26322757u;
    x ^= x << 11; x ^= x >> 13; x += 26330676u;
    x ^= x << 12; x ^= x >> 14; x += 26338595u;
    x ^= x << 13; x ^= x >> 15; x += 26346514u;
    x ^= x << 1; x ^= x >> 16; x += 26354433u;
    x ^= x << 2; x ^= x >> 17; x += 26362352u;
    x ^= x << 3; x ^= x >> 18; x += 26370271u;
    x ^= x << 4; x ^= x >> 19; x += 26378190u;
    x ^= x << 5; x ^= x >> 3; x += 26386109u;
    x ^= x << 6; x ^= x >> 4; x += 26394028u;
    x ^= x << 7; x ^= x >> 5; x += 26401947u;
    x ^= x << 8; x ^= x >> 6; x += 26409866u;
    x ^= x << 9; x ^= x >> 7; x += 26417785u;
    x ^= x << 10; x ^= x >> 8; x += 26425704u;
    x ^= x << 11; x ^= x >> 9; x += 26433623u;
    x ^= x << 12; x ^= x >> 10; x += 26441542u;
    x ^= x << 13; x ^= x >> 11; x += 26449461u;
    x ^= x << 1; x ^= x >> 12; x += 26457380u;
    x ^= x << 2; x ^= x >> 13; x += 26465299u;
    x ^= x << 3; x ^= x >> 14; x += 26473218u;
    x ^= x << 4; x ^= x >> 15; x += 26481137u;
    x ^= x << 5; x ^= x >> 16; x += 26489056u;
    x ^= x << 6; x ^= x >> 17; x += 26496975u;
    x ^= x << 7; x ^= x >> 18; x += 26504894u;
    x ^= x << 8; x ^= x >> 19; x += 26512813u;
    x ^= x << 9; x ^= x >> 3; x += 26520732u;
    x ^= x << 10; x ^= x >> 4; x += 26528651u;
    x ^= x << 11; x ^= x >> 5; x += 26536570u;
    x ^= x << 12; x ^= x >> 6; x += 26544489u;
    x ^= x << 13; x ^= x >> 7; x += 26552408u;
    x ^= x << 1; x ^= x >> 8; x += 26560327u;
    x ^= x << 2; x ^= x >> 9; x += 26568246u;
    x ^= x << 3; x ^= x >> 10; x += 26576165u;
    x ^= x << 4; x ^= x >> 11; x += 26584084u;
    x ^= x << 5; x ^= x >> 12; x += 26592003u;
    x ^= x << 6; x ^= x >> 13; x += 26599922u;
    x ^= x << 7; x ^= x >> 14; x += 26607841u;
    x ^= x << 8; x ^= x >> 15; x += 26615760u;
    x ^= x << 9; x ^= x >> 16; x += 26623679u;
    x ^= x << 10; x ^= x >> 17; x += 26631598u;
    x ^= x << 11; x ^= x >> 18; x += 26639517u;
    x ^= x << 12; x ^= x >> 19; x += 26647436u;
    x ^= x << 13; x ^= x >> 3; x += 26655355u;
    x ^= x << 1; x ^= x >> 4; x += 26663274u;
    x ^= x << 2; x ^= x >> 5; x += 26671193u;
    x ^= x << 3; x ^= x >> 6; x += 26679112u;
    x ^= x << 4; x ^= x >> 7; x += 26687031u;
    x ^= x << 5; x ^= x >> 8; x += 26694950u;
    x ^= x << 6; x ^= x >> 9; x += 26702869u;
    x ^= x << 7; x ^= x >> 10; x += 26710788u;
    x ^= x << 8; x ^= x >> 11; x += 26718707u;
    x ^= x << 9; x ^= x >> 12; x += 26726626u;
    x ^= x << 10; x ^= x >> 13; x += 26734545u;
    x ^= x << 11; x ^= x >> 14; x += 26742464u;
    x ^= x << 12; x ^= x >> 15; x += 26750383u;
    x ^= x << 13; x ^= x >> 16; x += 26758302u;
    x ^= x << 1; x ^= x >> 17; x += 26766221u;
    x ^= x << 2; x ^= x >> 18; x += 26774140u;
    x ^= x << 3; x ^= x >> 19; x += 26782059u;
    x ^= x << 4; x ^= x >> 3; x += 26789978u;
    x ^= x << 5; x ^= x >> 4; x += 26797897u;
    x ^= x << 6; x ^= x >> 5; x += 26805816u;
    x ^= x << 7; x ^= x >> 6; x += 26813735u;
    x ^= x << 8; x ^= x >> 7; x += 26821654u;
    x ^= x << 9; x ^= x >> 8; x += 26829573u;
    x ^= x << 10; x ^= x >> 9; x += 26837492u;
    x ^= x << 11; x ^= x >> 10; x += 26845411u;
    x ^= x << 12; x ^= x >> 11; x += 26853330u;
    x ^= x << 13; x ^= x >> 12; x += 26861249u;
    x ^= x << 1; x ^= x >> 13; x += 26869168u;
    x ^= x << 2; x ^= x >> 14; x += 26877087u;
    x ^= x << 3; x ^= x >> 15; x += 26885006u;
    x ^= x << 4; x ^= x >> 16; x += 26892925u;
    x ^= x << 5; x ^= x >> 17; x += 26900844u;
    x ^= x << 6; x ^= x >> 18; x += 26908763u;
    x ^= x << 7; x ^= x >> 19; x += 26916682u;
    x ^= x << 8; x ^= x >> 3; x += 26924601u;
    x ^= x << 9; x ^= x >> 4; x += 26932520u;
    x ^= x << 10; x ^= x >> 5; x += 26940439u;
    x ^= x << 11; x ^= x >> 6; x += 26948358u;
    x ^= x << 12; x ^= x >> 7; x += 26956277u;
    x ^= x << 13; x ^= x >> 8; x += 26964196u;
    x ^= x << 1; x ^= x >> 9; x += 26972115u;
    x ^= x << 2; x ^= x >> 10; x += 26980034u;
    x ^= x << 3; x ^= x >> 11; x += 26987953u;
    x ^= x << 4; x ^= x >> 12; x += 26995872u;
    x ^= x << 5; x ^= x >> 13; x += 27003791u;
    x ^= x << 6; x ^= x >> 14; x += 27011710u;
    x ^= x << 7; x ^= x >> 15; x += 27019629u;
    x ^= x << 8; x ^= x >> 16; x += 27027548u;
    x ^= x << 9; x ^= x >> 17; x += 27035467u;
    x ^= x << 10; x ^= x >> 18; x += 27043386u;
    x ^= x << 11; x ^= x >> 19; x += 27051305u;
    x ^= x << 12; x ^= x >> 3; x += 27059224u;
    x ^= x << 13; x ^= x >> 4; x += 27067143u;
    x ^= x << 1; x ^= x >> 5; x += 27075062u;
    x ^= x << 2; x ^= x >> 6; x += 27082981u;
    x ^= x << 3; x ^= x >> 7; x += 27090900u;
    x ^= x << 4; x ^= x >> 8; x += 27098819u;
    x ^= x << 5; x ^= x >> 9; x += 27106738u;
    x ^= x << 6; x ^= x >> 10; x += 27114657u;
    x ^= x << 7; x ^= x >> 11; x += 27122576u;
    x ^= x << 8; x ^= x >> 12; x += 27130495u;
    x ^= x << 9; x ^= x >> 13; x += 27138414u;
    x ^= x << 10; x ^= x >> 14; x += 27146333u;
    x ^= x << 11; x ^= x >> 15; x += 27154252u;
    x ^= x << 12; x ^= x >> 16; x += 27162171u;
    x ^= x << 13; x ^= x >> 17; x += 27170090u;
    x ^= x << 1; x ^= x >> 18; x += 27178009u;
    x ^= x << 2; x ^= x >> 19; x += 27185928u;
    x ^= x << 3; x ^= x >> 3; x += 27193847u;
    x ^= x << 4; x ^= x >> 4; x += 27201766u;
    x ^= x << 5; x ^= x >> 5; x += 27209685u;
    x ^= x << 6; x ^= x >> 6; x += 27217604u;
    x ^= x << 7; x ^= x >> 7; x += 27225523u;
    x ^= x << 8; x ^= x >> 8; x += 27233442u;
    x ^= x << 9; x ^= x >> 9; x += 27241361u;
    x ^= x << 10; x ^= x >> 10; x += 27249280u;
    x ^= x << 11; x ^= x >> 11; x += 27257199u;
    x ^= x << 12; x ^= x >> 12; x += 27265118u;
    x ^= x << 13; x ^= x >> 13; x += 27273037u;
    x ^= x << 1; x ^= x >> 14; x += 27280956u;
    x ^= x << 2; x ^= x >> 15; x += 27288875u;
    x ^= x << 3; x ^= x >> 16; x += 27296794u;
    x ^= x << 4; x ^= x >> 17; x += 27304713u;
    x ^= x << 5; x ^= x >> 18; x += 27312632u;
    x ^= x << 6; x ^= x >> 19; x += 27320551u;
    x ^= x << 7; x ^= x >> 3; x += 27328470u;
    x ^= x << 8; x ^= x >> 4; x += 27336389u;
    x ^= x << 9; x ^= x >> 5; x += 27344308u;
    x ^= x << 10; x ^= x >> 6; x += 27352227u;
    x ^= x << 11; x ^= x >> 7; x += 27360146u;
    x ^= x << 12; x ^= x >> 8; x += 27368065u;
    x ^= x << 13; x ^= x >> 9; x += 27375984u;
    x ^= x << 1; x ^= x >> 10; x += 27383903u;
    x ^= x << 2; x ^= x >> 11; x += 27391822u;
    x ^= x << 3; x ^= x >> 12; x += 27399741u;
    x ^= x << 4; x ^= x >> 13; x += 27407660u;
    x ^= x << 5; x ^= x >> 14; x += 27415579u;
    x ^= x << 6; x ^= x >> 15; x += 27423498u;
    x ^= x << 7; x ^= x >> 16; x += 27431417u;
    x ^= x << 8; x ^= x >> 17; x += 27439336u;
    x ^= x << 9; x ^= x >> 18; x += 27447255u;
    x ^= x << 10; x ^= x >> 19; x += 27455174u;
    x ^= x << 11; x ^= x >> 3; x += 27463093u;
    x ^= x << 12; x ^= x >> 4; x += 27471012u;
    x ^= x << 13; x ^= x >> 5; x += 27478931u;
    x ^= x << 1; x ^= x >> 6; x += 27486850u;
    x ^= x << 2; x ^= x >> 7; x += 27494769u;
    x ^= x << 3; x ^= x >> 8; x += 27502688u;
    x ^= x << 4; x ^= x >> 9; x += 27510607u;
    x ^= x << 5; x ^= x >> 10; x += 27518526u;
    x ^= x << 6; x ^= x >> 11; x += 27526445u;
    x ^= x << 7; x ^= x >> 12; x += 27534364u;
    x ^= x << 8; x ^= x >> 13; x += 27542283u;
    x ^= x << 9; x ^= x >> 14; x += 27550202u;
    x ^= x << 10; x ^= x >> 15; x += 27558121u;
    x ^= x << 11; x ^= x >> 16; x += 27566040u;
    x ^= x << 12; x ^= x >> 17; x += 27573959u;
    x ^= x << 13; x ^= x >> 18; x += 27581878u;
    x ^= x << 1; x ^= x >> 19; x += 27589797u;
    x ^= x << 2; x ^= x >> 3; x += 27597716u;
    x ^= x << 3; x ^= x >> 4; x += 27605635u;
    x ^= x << 4; x ^= x >> 5; x += 27613554u;
    x ^= x << 5; x ^= x >> 6; x += 27621473u;
    x ^= x << 6; x ^= x >> 7; x += 27629392u;
    x ^= x << 7; x ^= x >> 8; x += 27637311u;
    x ^= x << 8; x ^= x >> 9; x += 27645230u;
    x ^= x << 9; x ^= x >> 10; x += 27653149u;
    x ^= x << 10; x ^= x >> 11; x += 27661068u;
    x ^= x << 11; x ^= x >> 12; x += 27668987u;
    x ^= x << 12; x ^= x >> 13; x += 27676906u;
    x ^= x << 13; x ^= x >> 14; x += 27684825u;
    x ^= x << 1; x ^= x >> 15; x += 27692744u;
    x ^= x << 2; x ^= x >> 16; x += 27700663u;
    x ^= x << 3; x ^= x >> 17; x += 27708582u;
    x ^= x << 4; x ^= x >> 18; x += 27716501u;
    x ^= x << 5; x ^= x >> 19; x += 27724420u;
    x ^= x << 6; x ^= x >> 3; x += 27732339u;
    x ^= x << 7; x ^= x >> 4; x += 27740258u;
    x ^= x << 8; x ^= x >> 5; x += 27748177u;
    x ^= x << 9; x ^= x >> 6; x += 27756096u;
    x ^= x << 10; x ^= x >> 7; x += 27764015u;
    x ^= x << 11; x ^= x >> 8; x += 27771934u;
    x ^= x << 12; x ^= x >> 9; x += 27779853u;
    x ^= x << 13; x ^= x >> 10; x += 27787772u;
    x ^= x << 1; x ^= x >> 11; x += 27795691u;
    x ^= x << 2; x ^= x >> 12; x += 27803610u;
    x ^= x << 3; x ^= x >> 13; x += 27811529u;
    x ^= x << 4; x ^= x >> 14; x += 27819448u;
    x ^= x << 5; x ^= x >> 15; x += 27827367u;
    x ^= x << 6; x ^= x >> 16; x += 27835286u;
    x ^= x << 7; x ^= x >> 17; x += 27843205u;
    x ^= x << 8; x ^= x >> 18; x += 27851124u;
    x ^= x << 9; x ^= x >> 19; x += 27859043u;
    x ^= x << 10; x ^= x >> 3; x += 27866962u;
    x ^= x << 11; x ^= x >> 4; x += 27874881u;
    x ^= x << 12; x ^= x >> 5; x += 27882800u;
    x ^= x << 13; x ^= x >> 6; x += 27890719u;
    x ^= x << 1; x ^= x >> 7; x += 27898638u;
    x ^= x << 2; x ^= x >> 8; x += 27906557u;
    x ^= x << 3; x ^= x >> 9; x += 27914476u;
    x ^= x << 4; x ^= x >> 10; x += 27922395u;
    x ^= x << 5; x ^= x >> 11; x += 27930314u;
    x ^= x << 6; x ^= x >> 12; x += 27938233u;
    x ^= x << 7; x ^= x >> 13; x += 27946152u;
    x ^= x << 8; x ^= x >> 14; x += 27954071u;
    x ^= x << 9; x ^= x >> 15; x += 27961990u;
    x ^= x << 10; x ^= x >> 16; x += 27969909u;
    x ^= x << 11; x ^= x >> 17; x += 27977828u;
    x ^= x << 12; x ^= x >> 18; x += 27985747u;
    x ^= x << 13; x ^= x >> 19; x += 27993666u;
    x ^= x << 1; x ^= x >> 3; x += 28001585u;
    x ^= x << 2; x ^= x >> 4; x += 28009504u;
    x ^= x << 3; x ^= x >> 5; x += 28017423u;
    x ^= x << 4; x ^= x >> 6; x += 28025342u;
    x ^= x << 5; x ^= x >> 7; x += 28033261u;
    x ^= x << 6; x ^= x >> 8; x += 28041180u;
    x ^= x << 7; x ^= x >> 9; x += 28049099u;
    x ^= x << 8; x ^= x >> 10; x += 28057018u;
    x ^= x << 9; x ^= x >> 11; x += 28064937u;
    x ^= x << 10; x ^= x >> 12; x += 28072856u;
    x ^= x << 11; x ^= x >> 13; x += 28080775u;
    x ^= x << 12; x ^= x >> 14; x += 28088694u;
    x ^= x << 13; x ^= x >> 15; x += 28096613u;
    x ^= x << 1; x ^= x >> 16; x += 28104532u;
    x ^= x << 2; x ^= x >> 17; x += 28112451u;
    x ^= x << 3; x ^= x >> 18; x += 28120370u;
    x ^= x << 4; x ^= x >> 19; x += 28128289u;
    x ^= x << 5; x ^= x >> 3; x += 28136208u;
    x ^= x << 6; x ^= x >> 4; x += 28144127u;
    x ^= x << 7; x ^= x >> 5; x += 28152046u;
    x ^= x << 8; x ^= x >> 6; x += 28159965u;
    x ^= x << 9; x ^= x >> 7; x += 28167884u;
    x ^= x << 10; x ^= x >> 8; x += 28175803u;
    x ^= x << 11; x ^= x >> 9; x += 28183722u;
    x ^= x << 12; x ^= x >> 10; x += 28191641u;
    x ^= x << 13; x ^= x >> 11; x += 28199560u;
    x ^= x << 1; x ^= x >> 12; x += 28207479u;
    x ^= x << 2; x ^= x >> 13; x += 28215398u;
    x ^= x << 3; x ^= x >> 14; x += 28223317u;
    x ^= x << 4; x ^= x >> 15; x += 28231236u;
    x ^= x << 5; x ^= x >> 16; x += 28239155u;
    x ^= x << 6; x ^= x >> 17; x += 28247074u;
    x ^= x << 7; x ^= x >> 18; x += 28254993u;
    x ^= x << 8; x ^= x >> 19; x += 28262912u;
    x ^= x << 9; x ^= x >> 3; x += 28270831u;
    x ^= x << 10; x ^= x >> 4; x += 28278750u;
    x ^= x << 11; x ^= x >> 5; x += 28286669u;
    x ^= x << 12; x ^= x >> 6; x += 28294588u;
    x ^= x << 13; x ^= x >> 7; x += 28302507u;
    x ^= x << 1; x ^= x >> 8; x += 28310426u;
    x ^= x << 2; x ^= x >> 9; x += 28318345u;
    x ^= x << 3; x ^= x >> 10; x += 28326264u;
    x ^= x << 4; x ^= x >> 11; x += 28334183u;
    x ^= x << 5; x ^= x >> 12; x += 28342102u;
    x ^= x << 6; x ^= x >> 13; x += 28350021u;
    x ^= x << 7; x ^= x >> 14; x += 28357940u;
    x ^= x << 8; x ^= x >> 15; x += 28365859u;
    x ^= x << 9; x ^= x >> 16; x += 28373778u;
    x ^= x << 10; x ^= x >> 17; x += 28381697u;
    x ^= x << 11; x ^= x >> 18; x += 28389616u;
    x ^= x << 12; x ^= x >> 19; x += 28397535u;
    x ^= x << 13; x ^= x >> 3; x += 28405454u;
    x ^= x << 1; x ^= x >> 4; x += 28413373u;
    x ^= x << 2; x ^= x >> 5; x += 28421292u;
    x ^= x << 3; x ^= x >> 6; x += 28429211u;
    x ^= x << 4; x ^= x >> 7; x += 28437130u;
    x ^= x << 5; x ^= x >> 8; x += 28445049u;
    x ^= x << 6; x ^= x >> 9; x += 28452968u;
    x ^= x << 7; x ^= x >> 10; x += 28460887u;
    x ^= x << 8; x ^= x >> 11; x += 28468806u;
    x ^= x << 9; x ^= x >> 12; x += 28476725u;
    x ^= x << 10; x ^= x >> 13; x += 28484644u;
    x ^= x << 11; x ^= x >> 14; x += 28492563u;
    x ^= x << 12; x ^= x >> 15; x += 28500482u;
    x ^= x << 13; x ^= x >> 16; x += 28508401u;
    x ^= x << 1; x ^= x >> 17; x += 28516320u;
    x ^= x << 2; x ^= x >> 18; x += 28524239u;
    x ^= x << 3; x ^= x >> 19; x += 28532158u;
    x ^= x << 4; x ^= x >> 3; x += 28540077u;
    x ^= x << 5; x ^= x >> 4; x += 28547996u;
    x ^= x << 6; x ^= x >> 5; x += 28555915u;
    x ^= x << 7; x ^= x >> 6; x += 28563834u;
    x ^= x << 8; x ^= x >> 7; x += 28571753u;
    x ^= x << 9; x ^= x >> 8; x += 28579672u;
    x ^= x << 10; x ^= x >> 9; x += 28587591u;
    x ^= x << 11; x ^= x >> 10; x += 28595510u;
    x ^= x << 12; x ^= x >> 11; x += 28603429u;
    x ^= x << 13; x ^= x >> 12; x += 28611348u;
    x ^= x << 1; x ^= x >> 13; x += 28619267u;
    x ^= x << 2; x ^= x >> 14; x += 28627186u;
    x ^= x << 3; x ^= x >> 15; x += 28635105u;
    x ^= x << 4; x ^= x >> 16; x += 28643024u;
    x ^= x << 5; x ^= x >> 17; x += 28650943u;
    x ^= x << 6; x ^= x >> 18; x += 28658862u;
    x ^= x << 7; x ^= x >> 19; x += 28666781u;
    x ^= x << 8; x ^= x >> 3; x += 28674700u;
    x ^= x << 9; x ^= x >> 4; x += 28682619u;
    x ^= x << 10; x ^= x >> 5; x += 28690538u;
    x ^= x << 11; x ^= x >> 6; x += 28698457u;
    x ^= x << 12; x ^= x >> 7; x += 28706376u;
    x ^= x << 13; x ^= x >> 8; x += 28714295u;
    x ^= x << 1; x ^= x >> 9; x += 28722214u;
    x ^= x << 2; x ^= x >> 10; x += 28730133u;
    x ^= x << 3; x ^= x >> 11; x += 28738052u;
    x ^= x << 4; x ^= x >> 12; x += 28745971u;
    x ^= x << 5; x ^= x >> 13; x += 28753890u;
    x ^= x << 6; x ^= x >> 14; x += 28761809u;
    x ^= x << 7; x ^= x >> 15; x += 28769728u;
    x ^= x << 8; x ^= x >> 16; x += 28777647u;
    x ^= x << 9; x ^= x >> 17; x += 28785566u;
    x ^= x << 10; x ^= x >> 18; x += 28793485u;
    x ^= x << 11; x ^= x >> 19; x += 28801404u;
    x ^= x << 12; x ^= x >> 3; x += 28809323u;
    x ^= x << 13; x ^= x >> 4; x += 28817242u;
    x ^= x << 1; x ^= x >> 5; x += 28825161u;
    x ^= x << 2; x ^= x >> 6; x += 28833080u;
    x ^= x << 3; x ^= x >> 7; x += 28840999u;
    x ^= x << 4; x ^= x >> 8; x += 28848918u;
    x ^= x << 5; x ^= x >> 9; x += 28856837u;
    x ^= x << 6; x ^= x >> 10; x += 28864756u;
    x ^= x << 7; x ^= x >> 11; x += 28872675u;
    x ^= x << 8; x ^= x >> 12; x += 28880594u;
    x ^= x << 9; x ^= x >> 13; x += 28888513u;
    x ^= x << 10; x ^= x >> 14; x += 28896432u;
    x ^= x << 11; x ^= x >> 15; x += 28904351u;
    x ^= x << 12; x ^= x >> 16; x += 28912270u;
    x ^= x << 13; x ^= x >> 17; x += 28920189u;
    x ^= x << 1; x ^= x >> 18; x += 28928108u;
    x ^= x << 2; x ^= x >> 19; x += 28936027u;
    x ^= x << 3; x ^= x >> 3; x += 28943946u;
    x ^= x << 4; x ^= x >> 4; x += 28951865u;
    x ^= x << 5; x ^= x >> 5; x += 28959784u;
    x ^= x << 6; x ^= x >> 6; x += 28967703u;
    x ^= x << 7; x ^= x >> 7; x += 28975622u;
    x ^= x << 8; x ^= x >> 8; x += 28983541u;
    x ^= x << 9; x ^= x >> 9; x += 28991460u;
    x ^= x << 10; x ^= x >> 10; x += 28999379u;
    x ^= x << 11; x ^= x >> 11; x += 29007298u;
    x ^= x << 12; x ^= x >> 12; x += 29015217u;
    x ^= x << 13; x ^= x >> 13; x += 29023136u;
    x ^= x << 1; x ^= x >> 14; x += 29031055u;
    x ^= x << 2; x ^= x >> 15; x += 29038974u;
    x ^= x << 3; x ^= x >> 16; x += 29046893u;
    x ^= x << 4; x ^= x >> 17; x += 29054812u;
    x ^= x << 5; x ^= x >> 18; x += 29062731u;
    x ^= x << 6; x ^= x >> 19; x += 29070650u;
    x ^= x << 7; x ^= x >> 3; x += 29078569u;
    x ^= x << 8; x ^= x >> 4; x += 29086488u;
    x ^= x << 9; x ^= x >> 5; x += 29094407u;
    x ^= x << 10; x ^= x >> 6; x += 29102326u;
    x ^= x << 11; x ^= x >> 7; x += 29110245u;
    x ^= x << 12; x ^= x >> 8; x += 29118164u;
    x ^= x << 13; x ^= x >> 9; x += 29126083u;
    x ^= x << 1; x ^= x >> 10; x += 29134002u;
    x ^= x << 2; x ^= x >> 11; x += 29141921u;
    x ^= x << 3; x ^= x >> 12; x += 29149840u;
    x ^= x << 4; x ^= x >> 13; x += 29157759u;
    x ^= x << 5; x ^= x >> 14; x += 29165678u;
    x ^= x << 6; x ^= x >> 15; x += 29173597u;
    x ^= x << 7; x ^= x >> 16; x += 29181516u;
    x ^= x << 8; x ^= x >> 17; x += 29189435u;
    x ^= x << 9; x ^= x >> 18; x += 29197354u;
    x ^= x << 10; x ^= x >> 19; x += 29205273u;
    x ^= x << 11; x ^= x >> 3; x += 29213192u;
    x ^= x << 12; x ^= x >> 4; x += 29221111u;
    x ^= x << 13; x ^= x >> 5; x += 29229030u;
    x ^= x << 1; x ^= x >> 6; x += 29236949u;
    x ^= x << 2; x ^= x >> 7; x += 29244868u;
    x ^= x << 3; x ^= x >> 8; x += 29252787u;
    x ^= x << 4; x ^= x >> 9; x += 29260706u;
    x ^= x << 5; x ^= x >> 10; x += 29268625u;
    x ^= x << 6; x ^= x >> 11; x += 29276544u;
    x ^= x << 7; x ^= x >> 12; x += 29284463u;
    x ^= x << 8; x ^= x >> 13; x += 29292382u;
    x ^= x << 9; x ^= x >> 14; x += 29300301u;
    x ^= x << 10; x ^= x >> 15; x += 29308220u;
    x ^= x << 11; x ^= x >> 16; x += 29316139u;
    x ^= x << 12; x ^= x >> 17; x += 29324058u;
    x ^= x << 13; x ^= x >> 18; x += 29331977u;
    x ^= x << 1; x ^= x >> 19; x += 29339896u;
    x ^= x << 2; x ^= x >> 3; x += 29347815u;
    x ^= x << 3; x ^= x >> 4; x += 29355734u;
    x ^= x << 4; x ^= x >> 5; x += 29363653u;
    x ^= x << 5; x ^= x >> 6; x += 29371572u;
    x ^= x << 6; x ^= x >> 7; x += 29379491u;
    x ^= x << 7; x ^= x >> 8; x += 29387410u;
    x ^= x << 8; x ^= x >> 9; x += 29395329u;
    x ^= x << 9; x ^= x >> 10; x += 29403248u;
    x ^= x << 10; x ^= x >> 11; x += 29411167u;
    x ^= x << 11; x ^= x >> 12; x += 29419086u;
    x ^= x << 12; x ^= x >> 13; x += 29427005u;
    x ^= x << 13; x ^= x >> 14; x += 29434924u;
    x ^= x << 1; x ^= x >> 15; x += 29442843u;
    x ^= x << 2; x ^= x >> 16; x += 29450762u;
    x ^= x << 3; x ^= x >> 17; x += 29458681u;
    x ^= x << 4; x ^= x >> 18; x += 29466600u;
    x ^= x << 5; x ^= x >> 19; x += 29474519u;
    x ^= x << 6; x ^= x >> 3; x += 29482438u;
    x ^= x << 7; x ^= x >> 4; x += 29490357u;
    x ^= x << 8; x ^= x >> 5; x += 29498276u;
    x ^= x << 9; x ^= x >> 6; x += 29506195u;
    x ^= x << 10; x ^= x >> 7; x += 29514114u;
    x ^= x << 11; x ^= x >> 8; x += 29522033u;
    x ^= x << 12; x ^= x >> 9; x += 29529952u;
    x ^= x << 13; x ^= x >> 10; x += 29537871u;
    x ^= x << 1; x ^= x >> 11; x += 29545790u;
    x ^= x << 2; x ^= x >> 12; x += 29553709u;
    x ^= x << 3; x ^= x >> 13; x += 29561628u;
    x ^= x << 4; x ^= x >> 14; x += 29569547u;
    x ^= x << 5; x ^= x >> 15; x += 29577466u;
    x ^= x << 6; x ^= x >> 16; x += 29585385u;
    x ^= x << 7; x ^= x >> 17; x += 29593304u;
    x ^= x << 8; x ^= x >> 18; x += 29601223u;
    x ^= x << 9; x ^= x >> 19; x += 29609142u;
    x ^= x << 10; x ^= x >> 3; x += 29617061u;
    x ^= x << 11; x ^= x >> 4; x += 29624980u;
    x ^= x << 12; x ^= x >> 5; x += 29632899u;
    x ^= x << 13; x ^= x >> 6; x += 29640818u;
    x ^= x << 1; x ^= x >> 7; x += 29648737u;
    x ^= x << 2; x ^= x >> 8; x += 29656656u;
    x ^= x << 3; x ^= x >> 9; x += 29664575u;
    x ^= x << 4; x ^= x >> 10; x += 29672494u;
    x ^= x << 5; x ^= x >> 11; x += 29680413u;
    x ^= x << 6; x ^= x >> 12; x += 29688332u;
    x ^= x << 7; x ^= x >> 13; x += 29696251u;
    x ^= x << 8; x ^= x >> 14; x += 29704170u;
    x ^= x << 9; x ^= x >> 15; x += 29712089u;
    x ^= x << 10; x ^= x >> 16; x += 29720008u;
    x ^= x << 11; x ^= x >> 17; x += 29727927u;
    x ^= x << 12; x ^= x >> 18; x += 29735846u;
    x ^= x << 13; x ^= x >> 19; x += 29743765u;
    x ^= x << 1; x ^= x >> 3; x += 29751684u;
    x ^= x << 2; x ^= x >> 4; x += 29759603u;
    x ^= x << 3; x ^= x >> 5; x += 29767522u;
    x ^= x << 4; x ^= x >> 6; x += 29775441u;
    x ^= x << 5; x ^= x >> 7; x += 29783360u;
    x ^= x << 6; x ^= x >> 8; x += 29791279u;
    x ^= x << 7; x ^= x >> 9; x += 29799198u;
    x ^= x << 8; x ^= x >> 10; x += 29807117u;
    x ^= x << 9; x ^= x >> 11; x += 29815036u;
    x ^= x << 10; x ^= x >> 12; x += 29822955u;
    x ^= x << 11; x ^= x >> 13; x += 29830874u;
    x ^= x << 12; x ^= x >> 14; x += 29838793u;
    x ^= x << 13; x ^= x >> 15; x += 29846712u;
    x ^= x << 1; x ^= x >> 16; x += 29854631u;
    x ^= x << 2; x ^= x >> 17; x += 29862550u;
    x ^= x << 3; x ^= x >> 18; x += 29870469u;
    x ^= x << 4; x ^= x >> 19; x += 29878388u;
    x ^= x << 5; x ^= x >> 3; x += 29886307u;
    x ^= x << 6; x ^= x >> 4; x += 29894226u;
    x ^= x << 7; x ^= x >> 5; x += 29902145u;
    x ^= x << 8; x ^= x >> 6; x += 29910064u;
    x ^= x << 9; x ^= x >> 7; x += 29917983u;
    x ^= x << 10; x ^= x >> 8; x += 29925902u;
    x ^= x << 11; x ^= x >> 9; x += 29933821u;
    x ^= x << 12; x ^= x >> 10; x += 29941740u;
    x ^= x << 13; x ^= x >> 11; x += 29949659u;
    x ^= x << 1; x ^= x >> 12; x += 29957578u;
    x ^= x << 2; x ^= x >> 13; x += 29965497u;
    x ^= x << 3; x ^= x >> 14; x += 29973416u;
    x ^= x << 4; x ^= x >> 15; x += 29981335u;
    x ^= x << 5; x ^= x >> 16; x += 29989254u;
    x ^= x << 6; x ^= x >> 17; x += 29997173u;
    x ^= x << 7; x ^= x >> 18; x += 30005092u;
    x ^= x << 8; x ^= x >> 19; x += 30013011u;
    x ^= x << 9; x ^= x >> 3; x += 30020930u;
    x ^= x << 10; x ^= x >> 4; x += 30028849u;
    x ^= x << 11; x ^= x >> 5; x += 30036768u;
    x ^= x << 12; x ^= x >> 6; x += 30044687u;
    x ^= x << 13; x ^= x >> 7; x += 30052606u;
    x ^= x << 1; x ^= x >> 8; x += 30060525u;
    x ^= x << 2; x ^= x >> 9; x += 30068444u;
    x ^= x << 3; x ^= x >> 10; x += 30076363u;
    x ^= x << 4; x ^= x >> 11; x += 30084282u;
    x ^= x << 5; x ^= x >> 12; x += 30092201u;
    x ^= x << 6; x ^= x >> 13; x += 30100120u;
    x ^= x << 7; x ^= x >> 14; x += 30108039u;
    x ^= x << 8; x ^= x >> 15; x += 30115958u;
    x ^= x << 9; x ^= x >> 16; x += 30123877u;
    x ^= x << 10; x ^= x >> 17; x += 30131796u;
    x ^= x << 11; x ^= x >> 18; x += 30139715u;
    x ^= x << 12; x ^= x >> 19; x += 30147634u;
    x ^= x << 13; x ^= x >> 3; x += 30155553u;
    x ^= x << 1; x ^= x >> 4; x += 30163472u;
    x ^= x << 2; x ^= x >> 5; x += 30171391u;
    x ^= x << 3; x ^= x >> 6; x += 30179310u;
    x ^= x << 4; x ^= x >> 7; x += 30187229u;
    x ^= x << 5; x ^= x >> 8; x += 30195148u;
    x ^= x << 6; x ^= x >> 9; x += 30203067u;
    x ^= x << 7; x ^= x >> 10; x += 30210986u;
    x ^= x << 8; x ^= x >> 11; x += 30218905u;
    x ^= x << 9; x ^= x >> 12; x += 30226824u;
    x ^= x << 10; x ^= x >> 13; x += 30234743u;
    x ^= x << 11; x ^= x >> 14; x += 30242662u;
    x ^= x << 12; x ^= x >> 15; x += 30250581u;
    x ^= x << 13; x ^= x >> 16; x += 30258500u;
    x ^= x << 1; x ^= x >> 17; x += 30266419u;
    x ^= x << 2; x ^= x >> 18; x += 30274338u;
    x ^= x << 3; x ^= x >> 19; x += 30282257u;
    x ^= x << 4; x ^= x >> 3; x += 30290176u;
    x ^= x << 5; x ^= x >> 4; x += 30298095u;
    x ^= x << 6; x ^= x >> 5; x += 30306014u;
    x ^= x << 7; x ^= x >> 6; x += 30313933u;
    x ^= x << 8; x ^= x >> 7; x += 30321852u;
    x ^= x << 9; x ^= x >> 8; x += 30329771u;
    x ^= x << 10; x ^= x >> 9; x += 30337690u;
    x ^= x << 11; x ^= x >> 10; x += 30345609u;
    x ^= x << 12; x ^= x >> 11; x += 30353528u;
    x ^= x << 13; x ^= x >> 12; x += 30361447u;
    x ^= x << 1; x ^= x >> 13; x += 30369366u;
    x ^= x << 2; x ^= x >> 14; x += 30377285u;
    x ^= x << 3; x ^= x >> 15; x += 30385204u;
    x ^= x << 4; x ^= x >> 16; x += 30393123u;
    x ^= x << 5; x ^= x >> 17; x += 30401042u;
    x ^= x << 6; x ^= x >> 18; x += 30408961u;
    x ^= x << 7; x ^= x >> 19; x += 30416880u;
    x ^= x << 8; x ^= x >> 3; x += 30424799u;
    x ^= x << 9; x ^= x >> 4; x += 30432718u;
    x ^= x << 10; x ^= x >> 5; x += 30440637u;
    x ^= x << 11; x ^= x >> 6; x += 30448556u;
    x ^= x << 12; x ^= x >> 7; x += 30456475u;
    x ^= x << 13; x ^= x >> 8; x += 30464394u;
    x ^= x << 1; x ^= x >> 9; x += 30472313u;
    x ^= x << 2; x ^= x >> 10; x += 30480232u;
    x ^= x << 3; x ^= x >> 11; x += 30488151u;
    x ^= x << 4; x ^= x >> 12; x += 30496070u;
    x ^= x << 5; x ^= x >> 13; x += 30503989u;
    x ^= x << 6; x ^= x >> 14; x += 30511908u;
    x ^= x << 7; x ^= x >> 15; x += 30519827u;
    x ^= x << 8; x ^= x >> 16; x += 30527746u;
    x ^= x << 9; x ^= x >> 17; x += 30535665u;
    x ^= x << 10; x ^= x >> 18; x += 30543584u;
    x ^= x << 11; x ^= x >> 19; x += 30551503u;
    x ^= x << 12; x ^= x >> 3; x += 30559422u;
    x ^= x << 13; x ^= x >> 4; x += 30567341u;
    x ^= x << 1; x ^= x >> 5; x += 30575260u;
    x ^= x << 2; x ^= x >> 6; x += 30583179u;
    x ^= x << 3; x ^= x >> 7; x += 30591098u;
    x ^= x << 4; x ^= x >> 8; x += 30599017u;
    x ^= x << 5; x ^= x >> 9; x += 30606936u;
    x ^= x << 6; x ^= x >> 10; x += 30614855u;
    x ^= x << 7; x ^= x >> 11; x += 30622774u;
    x ^= x << 8; x ^= x >> 12; x += 30630693u;
    x ^= x << 9; x ^= x >> 13; x += 30638612u;
    x ^= x << 10; x ^= x >> 14; x += 30646531u;
    x ^= x << 11; x ^= x >> 15; x += 30654450u;
    x ^= x << 12; x ^= x >> 16; x += 30662369u;
    x ^= x << 13; x ^= x >> 17; x += 30670288u;
    x ^= x << 1; x ^= x >> 18; x += 30678207u;
    x ^= x << 2; x ^= x >> 19; x += 30686126u;
    x ^= x << 3; x ^= x >> 3; x += 30694045u;
    x ^= x << 4; x ^= x >> 4; x += 30701964u;
    x ^= x << 5; x ^= x >> 5; x += 30709883u;
    x ^= x << 6; x ^= x >> 6; x += 30717802u;
    x ^= x << 7; x ^= x >> 7; x += 30725721u;
    x ^= x << 8; x ^= x >> 8; x += 30733640u;
    x ^= x << 9; x ^= x >> 9; x += 30741559u;
    x ^= x << 10; x ^= x >> 10; x += 30749478u;
    x ^= x << 11; x ^= x >> 11; x += 30757397u;
    x ^= x << 12; x ^= x >> 12; x += 30765316u;
    x ^= x << 13; x ^= x >> 13; x += 30773235u;
    x ^= x << 1; x ^= x >> 14; x += 30781154u;
    x ^= x << 2; x ^= x >> 15; x += 30789073u;
    x ^= x << 3; x ^= x >> 16; x += 30796992u;
    x ^= x << 4; x ^= x >> 17; x += 30804911u;
    x ^= x << 5; x ^= x >> 18; x += 30812830u;
    x ^= x << 6; x ^= x >> 19; x += 30820749u;
    x ^= x << 7; x ^= x >> 3; x += 30828668u;
    x ^= x << 8; x ^= x >> 4; x += 30836587u;
    x ^= x << 9; x ^= x >> 5; x += 30844506u;
    x ^= x << 10; x ^= x >> 6; x += 30852425u;
    x ^= x << 11; x ^= x >> 7; x += 30860344u;
    x ^= x << 12; x ^= x >> 8; x += 30868263u;
    x ^= x << 13; x ^= x >> 9; x += 30876182u;
    x ^= x << 1; x ^= x >> 10; x += 30884101u;
    x ^= x << 2; x ^= x >> 11; x += 30892020u;
    x ^= x << 3; x ^= x >> 12; x += 30899939u;
    x ^= x << 4; x ^= x >> 13; x += 30907858u;
    x ^= x << 5; x ^= x >> 14; x += 30915777u;
    x ^= x << 6; x ^= x >> 15; x += 30923696u;
    x ^= x << 7; x ^= x >> 16; x += 30931615u;
    x ^= x << 8; x ^= x >> 17; x += 30939534u;
    x ^= x << 9; x ^= x >> 18; x += 30947453u;
    x ^= x << 10; x ^= x >> 19; x += 30955372u;
    x ^= x << 11; x ^= x >> 3; x += 30963291u;
    x ^= x << 12; x ^= x >> 4; x += 30971210u;
    x ^= x << 13; x ^= x >> 5; x += 30979129u;
    x ^= x << 1; x ^= x >> 6; x += 30987048u;
    x ^= x << 2; x ^= x >> 7; x += 30994967u;
    x ^= x << 3; x ^= x >> 8; x += 31002886u;
    x ^= x << 4; x ^= x >> 9; x += 31010805u;
    x ^= x << 5; x ^= x >> 10; x += 31018724u;
    x ^= x << 6; x ^= x >> 11; x += 31026643u;
    x ^= x << 7; x ^= x >> 12; x += 31034562u;
    x ^= x << 8; x ^= x >> 13; x += 31042481u;
    x ^= x << 9; x ^= x >> 14; x += 31050400u;
    x ^= x << 10; x ^= x >> 15; x += 31058319u;
    x ^= x << 11; x ^= x >> 16; x += 31066238u;
    x ^= x << 12; x ^= x >> 17; x += 31074157u;
    x ^= x << 13; x ^= x >> 18; x += 31082076u;
    x ^= x << 1; x ^= x >> 19; x += 31089995u;
    x ^= x << 2; x ^= x >> 3; x += 31097914u;
    x ^= x << 3; x ^= x >> 4; x += 31105833u;
    x ^= x << 4; x ^= x >> 5; x += 31113752u;
    x ^= x << 5; x ^= x >> 6; x += 31121671u;
    x ^= x << 6; x ^= x >> 7; x += 31129590u;
    x ^= x << 7; x ^= x >> 8; x += 31137509u;
    x ^= x << 8; x ^= x >> 9; x += 31145428u;
    x ^= x << 9; x ^= x >> 10; x += 31153347u;
    x ^= x << 10; x ^= x >> 11; x += 31161266u;
    x ^= x << 11; x ^= x >> 12; x += 31169185u;
    x ^= x << 12; x ^= x >> 13; x += 31177104u;
    x ^= x << 13; x ^= x >> 14; x += 31185023u;
    x ^= x << 1; x ^= x >> 15; x += 31192942u;
    x ^= x << 2; x ^= x >> 16; x += 31200861u;
    x ^= x << 3; x ^= x >> 17; x += 31208780u;
    x ^= x << 4; x ^= x >> 18; x += 31216699u;
    x ^= x << 5; x ^= x >> 19; x += 31224618u;
    x ^= x << 6; x ^= x >> 3; x += 31232537u;
    x ^= x << 7; x ^= x >> 4; x += 31240456u;
    x ^= x << 8; x ^= x >> 5; x += 31248375u;
    x ^= x << 9; x ^= x >> 6; x += 31256294u;
    x ^= x << 10; x ^= x >> 7; x += 31264213u;
    x ^= x << 11; x ^= x >> 8; x += 31272132u;
    x ^= x << 12; x ^= x >> 9; x += 31280051u;
    x ^= x << 13; x ^= x >> 10; x += 31287970u;
    x ^= x << 1; x ^= x >> 11; x += 31295889u;
    x ^= x << 2; x ^= x >> 12; x += 31303808u;
    x ^= x << 3; x ^= x >> 13; x += 31311727u;
    x ^= x << 4; x ^= x >> 14; x += 31319646u;
    x ^= x << 5; x ^= x >> 15; x += 31327565u;
    x ^= x << 6; x ^= x >> 16; x += 31335484u;
    x ^= x << 7; x ^= x >> 17; x += 31343403u;
    x ^= x << 8; x ^= x >> 18; x += 31351322u;
    x ^= x << 9; x ^= x >> 19; x += 31359241u;
    x ^= x << 10; x ^= x >> 3; x += 31367160u;
    x ^= x << 11; x ^= x >> 4; x += 31375079u;
    x ^= x << 12; x ^= x >> 5; x += 31382998u;
    x ^= x << 13; x ^= x >> 6; x += 31390917u;
    x ^= x << 1; x ^= x >> 7; x += 31398836u;
    x ^= x << 2; x ^= x >> 8; x += 31406755u;
    x ^= x << 3; x ^= x >> 9; x += 31414674u;
    x ^= x << 4; x ^= x >> 10; x += 31422593u;
    x ^= x << 5; x ^= x >> 11; x += 31430512u;
    x ^= x << 6; x ^= x >> 12; x += 31438431u;
    x ^= x << 7; x ^= x >> 13; x += 31446350u;
    x ^= x << 8; x ^= x >> 14; x += 31454269u;
    x ^= x << 9; x ^= x >> 15; x += 31462188u;
    x ^= x << 10; x ^= x >> 16; x += 31470107u;
    x ^= x << 11; x ^= x >> 17; x += 31478026u;
    x ^= x << 12; x ^= x >> 18; x += 31485945u;
    x ^= x << 13; x ^= x >> 19; x += 31493864u;
    x ^= x << 1; x ^= x >> 3; x += 31501783u;
    x ^= x << 2; x ^= x >> 4; x += 31509702u;
    x ^= x << 3; x ^= x >> 5; x += 31517621u;
    x ^= x << 4; x ^= x >> 6; x += 31525540u;
    x ^= x << 5; x ^= x >> 7; x += 31533459u;
    x ^= x << 6; x ^= x >> 8; x += 31541378u;
    x ^= x << 7; x ^= x >> 9; x += 31549297u;
    x ^= x << 8; x ^= x >> 10; x += 31557216u;
    x ^= x << 9; x ^= x >> 11; x += 31565135u;
    x ^= x << 10; x ^= x >> 12; x += 31573054u;
    x ^= x << 11; x ^= x >> 13; x += 31580973u;
    x ^= x << 12; x ^= x >> 14; x += 31588892u;
    x ^= x << 13; x ^= x >> 15; x += 31596811u;
    x ^= x << 1; x ^= x >> 16; x += 31604730u;
    x ^= x << 2; x ^= x >> 17; x += 31612649u;
    x ^= x << 3; x ^= x >> 18; x += 31620568u;
    x ^= x << 4; x ^= x >> 19; x += 31628487u;
    x ^= x << 5; x ^= x >> 3; x += 31636406u;
    x ^= x << 6; x ^= x >> 4; x += 31644325u;
    x ^= x << 7; x ^= x >> 5; x += 31652244u;
    x ^= x << 8; x ^= x >> 6; x += 31660163u;
    x ^= x << 9; x ^= x >> 7; x += 31668082u;
    x ^= x << 10; x ^= x >> 8; x += 31676001u;
    x ^= x << 11; x ^= x >> 9; x += 31683920u;
    x ^= x << 12; x ^= x >> 10; x += 31691839u;
    x ^= x << 13; x ^= x >> 11; x += 31699758u;
    x ^= x << 1; x ^= x >> 12; x += 31707677u;
    x ^= x << 2; x ^= x >> 13; x += 31715596u;
    x ^= x << 3; x ^= x >> 14; x += 31723515u;
    x ^= x << 4; x ^= x >> 15; x += 31731434u;
    x ^= x << 5; x ^= x >> 16; x += 31739353u;
    x ^= x << 6; x ^= x >> 17; x += 31747272u;
    x ^= x << 7; x ^= x >> 18; x += 31755191u;
    x ^= x << 8; x ^= x >> 19; x += 31763110u;
    x ^= x << 9; x ^= x >> 3; x += 31771029u;
    x ^= x << 10; x ^= x >> 4; x += 31778948u;
    x ^= x << 11; x ^= x >> 5; x += 31786867u;
    x ^= x << 12; x ^= x >> 6; x += 31794786u;
    x ^= x << 13; x ^= x >> 7; x += 31802705u;
    x ^= x << 1; x ^= x >> 8; x += 31810624u;
    x ^= x << 2; x ^= x >> 9; x += 31818543u;
    x ^= x << 3; x ^= x >> 10; x += 31826462u;
    x ^= x << 4; x ^= x >> 11; x += 31834381u;
    x ^= x << 5; x ^= x >> 12; x += 31842300u;
    x ^= x << 6; x ^= x >> 13; x += 31850219u;
    x ^= x << 7; x ^= x >> 14; x += 31858138u;
    x ^= x << 8; x ^= x >> 15; x += 31866057u;
    x ^= x << 9; x ^= x >> 16; x += 31873976u;
    x ^= x << 10; x ^= x >> 17; x += 31881895u;
    x ^= x << 11; x ^= x >> 18; x += 31889814u;
    x ^= x << 12; x ^= x >> 19; x += 31897733u;
    x ^= x << 13; x ^= x >> 3; x += 31905652u;
    x ^= x << 1; x ^= x >> 4; x += 31913571u;
    x ^= x << 2; x ^= x >> 5; x += 31921490u;
    x ^= x << 3; x ^= x >> 6; x += 31929409u;
    x ^= x << 4; x ^= x >> 7; x += 31937328u;
    x ^= x << 5; x ^= x >> 8; x += 31945247u;
    x ^= x << 6; x ^= x >> 9; x += 31953166u;
    x ^= x << 7; x ^= x >> 10; x += 31961085u;
    x ^= x << 8; x ^= x >> 11; x += 31969004u;
    x ^= x << 9; x ^= x >> 12; x += 31976923u;
    x ^= x << 10; x ^= x >> 13; x += 31984842u;
    x ^= x << 11; x ^= x >> 14; x += 31992761u;
    x ^= x << 12; x ^= x >> 15; x += 32000680u;
    x ^= x << 13; x ^= x >> 16; x += 32008599u;
    x ^= x << 1; x ^= x >> 17; x += 32016518u;
    x ^= x << 2; x ^= x >> 18; x += 32024437u;
    x ^= x << 3; x ^= x >> 19; x += 32032356u;
    x ^= x << 4; x ^= x >> 3; x += 32040275u;
    x ^= x << 5; x ^= x >> 4; x += 32048194u;
    x ^= x << 6; x ^= x >> 5; x += 32056113u;
    x ^= x << 7; x ^= x >> 6; x += 32064032u;
    x ^= x << 8; x ^= x >> 7; x += 32071951u;
    x ^= x << 9; x ^= x >> 8; x += 32079870u;
    x ^= x << 10; x ^= x >> 9; x += 32087789u;
    x ^= x << 11; x ^= x >> 10; x += 32095708u;
    x ^= x << 12; x ^= x >> 11; x += 32103627u;
    x ^= x << 13; x ^= x >> 12; x += 32111546u;
    x ^= x << 1; x ^= x >> 13; x += 32119465u;
    x ^= x << 2; x ^= x >> 14; x += 32127384u;
    x ^= x << 3; x ^= x >> 15; x += 32135303u;
    x ^= x << 4; x ^= x >> 16; x += 32143222u;
    x ^= x << 5; x ^= x >> 17; x += 32151141u;
    x ^= x << 6; x ^= x >> 18; x += 32159060u;
    x ^= x << 7; x ^= x >> 19; x += 32166979u;
    x ^= x << 8; x ^= x >> 3; x += 32174898u;
    x ^= x << 9; x ^= x >> 4; x += 32182817u;
    x ^= x << 10; x ^= x >> 5; x += 32190736u;
    x ^= x << 11; x ^= x >> 6; x += 32198655u;
    x ^= x << 12; x ^= x >> 7; x += 32206574u;
    x ^= x << 13; x ^= x >> 8; x += 32214493u;
    x ^= x << 1; x ^= x >> 9; x += 32222412u;
    x ^= x << 2; x ^= x >> 10; x += 32230331u;
    x ^= x << 3; x ^= x >> 11; x += 32238250u;
    x ^= x << 4; x ^= x >> 12; x += 32246169u;
    x ^= x << 5; x ^= x >> 13; x += 32254088u;
    x ^= x << 6; x ^= x >> 14; x += 32262007u;
    x ^= x << 7; x ^= x >> 15; x += 32269926u;
    x ^= x << 8; x ^= x >> 16; x += 32277845u;
    x ^= x << 9; x ^= x >> 17; x += 32285764u;
    x ^= x << 10; x ^= x >> 18; x += 32293683u;
    x ^= x << 11; x ^= x >> 19; x += 32301602u;
    x ^= x << 12; x ^= x >> 3; x += 32309521u;
    x ^= x << 13; x ^= x >> 4; x += 32317440u;
    x ^= x << 1; x ^= x >> 5; x += 32325359u;
    x ^= x << 2; x ^= x >> 6; x += 32333278u;
    x ^= x << 3; x ^= x >> 7; x += 32341197u;
    x ^= x << 4; x ^= x >> 8; x += 32349116u;
    x ^= x << 5; x ^= x >> 9; x += 32357035u;
    x ^= x << 6; x ^= x >> 10; x += 32364954u;
    x ^= x << 7; x ^= x >> 11; x += 32372873u;
    x ^= x << 8; x ^= x >> 12; x += 32380792u;
    x ^= x << 9; x ^= x >> 13; x += 32388711u;
    x ^= x << 10; x ^= x >> 14; x += 32396630u;
    x ^= x << 11; x ^= x >> 15; x += 32404549u;
    x ^= x << 12; x ^= x >> 16; x += 32412468u;
    x ^= x << 13; x ^= x >> 17; x += 32420387u;
    x ^= x << 1; x ^= x >> 18; x += 32428306u;
    x ^= x << 2; x ^= x >> 19; x += 32436225u;
    x ^= x << 3; x ^= x >> 3; x += 32444144u;
    x ^= x << 4; x ^= x >> 4; x += 32452063u;
    x ^= x << 5; x ^= x >> 5; x += 32459982u;
    x ^= x << 6; x ^= x >> 6; x += 32467901u;
    x ^= x << 7; x ^= x >> 7; x += 32475820u;
    x ^= x << 8; x ^= x >> 8; x += 32483739u;
    x ^= x << 9; x ^= x >> 9; x += 32491658u;
    x ^= x << 10; x ^= x >> 10; x += 32499577u;
    x ^= x << 11; x ^= x >> 11; x += 32507496u;
    x ^= x << 12; x ^= x >> 12; x += 32515415u;
    x ^= x << 13; x ^= x >> 13; x += 32523334u;
    x ^= x << 1; x ^= x >> 14; x += 32531253u;
    x ^= x << 2; x ^= x >> 15; x += 32539172u;
    x ^= x << 3; x ^= x >> 16; x += 32547091u;
    x ^= x << 4; x ^= x >> 17; x += 32555010u;
    x ^= x << 5; x ^= x >> 18; x += 32562929u;
    x ^= x << 6; x ^= x >> 19; x += 32570848u;
    x ^= x << 7; x ^= x >> 3; x += 32578767u;
    x ^= x << 8; x ^= x >> 4; x += 32586686u;
    x ^= x << 9; x ^= x >> 5; x += 32594605u;
    x ^= x << 10; x ^= x >> 6; x += 32602524u;
    x ^= x << 11; x ^= x >> 7; x += 32610443u;
    x ^= x << 12; x ^= x >> 8; x += 32618362u;
    x ^= x << 13; x ^= x >> 9; x += 32626281u;
    x ^= x << 1; x ^= x >> 10; x += 32634200u;
    x ^= x << 2; x ^= x >> 11; x += 32642119u;
    x ^= x << 3; x ^= x >> 12; x += 32650038u;
    x ^= x << 4; x ^= x >> 13; x += 32657957u;
    x ^= x << 5; x ^= x >> 14; x += 32665876u;
    x ^= x << 6; x ^= x >> 15; x += 32673795u;
    x ^= x << 7; x ^= x >> 16; x += 32681714u;
    x ^= x << 8; x ^= x >> 17; x += 32689633u;
    x ^= x << 9; x ^= x >> 18; x += 32697552u;
    x ^= x << 10; x ^= x >> 19; x += 32705471u;
    x ^= x << 11; x ^= x >> 3; x += 32713390u;
    x ^= x << 12; x ^= x >> 4; x += 32721309u;
    x ^= x << 13; x ^= x >> 5; x += 32729228u;
    x ^= x << 1; x ^= x >> 6; x += 32737147u;
    x ^= x << 2; x ^= x >> 7; x += 32745066u;
    x ^= x << 3; x ^= x >> 8; x += 32752985u;
    x ^= x << 4; x ^= x >> 9; x += 32760904u;
    x ^= x << 5; x ^= x >> 10; x += 32768823u;
    x ^= x << 6; x ^= x >> 11; x += 32776742u;
    x ^= x << 7; x ^= x >> 12; x += 32784661u;
    x ^= x << 8; x ^= x >> 13; x += 32792580u;
    x ^= x << 9; x ^= x >> 14; x += 32800499u;
    x ^= x << 10; x ^= x >> 15; x += 32808418u;
    x ^= x << 11; x ^= x >> 16; x += 32816337u;
    x ^= x << 12; x ^= x >> 17; x += 32824256u;
    x ^= x << 13; x ^= x >> 18; x += 32832175u;
    x ^= x << 1; x ^= x >> 19; x += 32840094u;
    x ^= x << 2; x ^= x >> 3; x += 32848013u;
    x ^= x << 3; x ^= x >> 4; x += 32855932u;
    x ^= x << 4; x ^= x >> 5; x += 32863851u;
    x ^= x << 5; x ^= x >> 6; x += 32871770u;
    x ^= x << 6; x ^= x >> 7; x += 32879689u;
    x ^= x << 7; x ^= x >> 8; x += 32887608u;
    x ^= x << 8; x ^= x >> 9; x += 32895527u;
    x ^= x << 9; x ^= x >> 10; x += 32903446u;
    x ^= x << 10; x ^= x >> 11; x += 32911365u;
    x ^= x << 11; x ^= x >> 12; x += 32919284u;
    x ^= x << 12; x ^= x >> 13; x += 32927203u;
    x ^= x << 13; x ^= x >> 14; x += 32935122u;
    x ^= x << 1; x ^= x >> 15; x += 32943041u;
    x ^= x << 2; x ^= x >> 16; x += 32950960u;
    x ^= x << 3; x ^= x >> 17; x += 32958879u;
    x ^= x << 4; x ^= x >> 18; x += 32966798u;
    x ^= x << 5; x ^= x >> 19; x += 32974717u;
    x ^= x << 6; x ^= x >> 3; x += 32982636u;
    x ^= x << 7; x ^= x >> 4; x += 32990555u;
    x ^= x << 8; x ^= x >> 5; x += 32998474u;
    x ^= x << 9; x ^= x >> 6; x += 33006393u;
    x ^= x << 10; x ^= x >> 7; x += 33014312u;
    x ^= x << 11; x ^= x >> 8; x += 33022231u;
    x ^= x << 12; x ^= x >> 9; x += 33030150u;
    x ^= x << 13; x ^= x >> 10; x += 33038069u;
    x ^= x << 1; x ^= x >> 11; x += 33045988u;
    x ^= x << 2; x ^= x >> 12; x += 33053907u;
    x ^= x << 3; x ^= x >> 13; x += 33061826u;
    x ^= x << 4; x ^= x >> 14; x += 33069745u;
    x ^= x << 5; x ^= x >> 15; x += 33077664u;
    x ^= x << 6; x ^= x >> 16; x += 33085583u;
    x ^= x << 7; x ^= x >> 17; x += 33093502u;
    x ^= x << 8; x ^= x >> 18; x += 33101421u;
    x ^= x << 9; x ^= x >> 19; x += 33109340u;
    x ^= x << 10; x ^= x >> 3; x += 33117259u;
    x ^= x << 11; x ^= x >> 4; x += 33125178u;
    x ^= x << 12; x ^= x >> 5; x += 33133097u;
    x ^= x << 13; x ^= x >> 6; x += 33141016u;
    x ^= x << 1; x ^= x >> 7; x += 33148935u;
    x ^= x << 2; x ^= x >> 8; x += 33156854u;
    x ^= x << 3; x ^= x >> 9; x += 33164773u;
    x ^= x << 4; x ^= x >> 10; x += 33172692u;
    x ^= x << 5; x ^= x >> 11; x += 33180611u;
    x ^= x << 6; x ^= x >> 12; x += 33188530u;
    x ^= x << 7; x ^= x >> 13; x += 33196449u;
    x ^= x << 8; x ^= x >> 14; x += 33204368u;
    x ^= x << 9; x ^= x >> 15; x += 33212287u;
    x ^= x << 10; x ^= x >> 16; x += 33220206u;
    x ^= x << 11; x ^= x >> 17; x += 33228125u;
    x ^= x << 12; x ^= x >> 18; x += 33236044u;
    x ^= x << 13; x ^= x >> 19; x += 33243963u;
    x ^= x << 1; x ^= x >> 3; x += 33251882u;
    x ^= x << 2; x ^= x >> 4; x += 33259801u;
    x ^= x << 3; x ^= x >> 5; x += 33267720u;
    x ^= x << 4; x ^= x >> 6; x += 33275639u;
    x ^= x << 5; x ^= x >> 7; x += 33283558u;
    x ^= x << 6; x ^= x >> 8; x += 33291477u;
    x ^= x << 7; x ^= x >> 9; x += 33299396u;
    x ^= x << 8; x ^= x >> 10; x += 33307315u;
    x ^= x << 9; x ^= x >> 11; x += 33315234u;
    x ^= x << 10; x ^= x >> 12; x += 33323153u;
    x ^= x << 11; x ^= x >> 13; x += 33331072u;
    x ^= x << 12; x ^= x >> 14; x += 33338991u;
    x ^= x << 13; x ^= x >> 15; x += 33346910u;
    x ^= x << 1; x ^= x >> 16; x += 33354829u;
    x ^= x << 2; x ^= x >> 17; x += 33362748u;
    x ^= x << 3; x ^= x >> 18; x += 33370667u;
    x ^= x << 4; x ^= x >> 19; x += 33378586u;
    x ^= x << 5; x ^= x >> 3; x += 33386505u;
    x ^= x << 6; x ^= x >> 4; x += 33394424u;
    x ^= x << 7; x ^= x >> 5; x += 33402343u;
    x ^= x << 8; x ^= x >> 6; x += 33410262u;
    x ^= x << 9; x ^= x >> 7; x += 33418181u;
    x ^= x << 10; x ^= x >> 8; x += 33426100u;
    x ^= x << 11; x ^= x >> 9; x += 33434019u;
    x ^= x << 12; x ^= x >> 10; x += 33441938u;
    x ^= x << 13; x ^= x >> 11; x += 33449857u;
    x ^= x << 1; x ^= x >> 12; x += 33457776u;
    x ^= x << 2; x ^= x >> 13; x += 33465695u;
    x ^= x << 3; x ^= x >> 14; x += 33473614u;
    x ^= x << 4; x ^= x >> 15; x += 33481533u;
    x ^= x << 5; x ^= x >> 16; x += 33489452u;
    x ^= x << 6; x ^= x >> 17; x += 33497371u;
    x ^= x << 7; x ^= x >> 18; x += 33505290u;
    x ^= x << 8; x ^= x >> 19; x += 33513209u;
    x ^= x << 9; x ^= x >> 3; x += 33521128u;
    x ^= x << 10; x ^= x >> 4; x += 33529047u;
    x ^= x << 11; x ^= x >> 5; x += 33536966u;
    x ^= x << 12; x ^= x >> 6; x += 33544885u;
    x ^= x << 13; x ^= x >> 7; x += 33552804u;
    x ^= x << 1; x ^= x >> 8; x += 33560723u;
    x ^= x << 2; x ^= x >> 9; x += 33568642u;
    x ^= x << 3; x ^= x >> 10; x += 33576561u;
    x ^= x << 4; x ^= x >> 11; x += 33584480u;
    x ^= x << 5; x ^= x >> 12; x += 33592399u;
    x ^= x << 6; x ^= x >> 13; x += 33600318u;
    x ^= x << 7; x ^= x >> 14; x += 33608237u;
    x ^= x << 8; x ^= x >> 15; x += 33616156u;
    x ^= x << 9; x ^= x >> 16; x += 33624075u;
    x ^= x << 10; x ^= x >> 17; x += 33631994u;
    x ^= x << 11; x ^= x >> 18; x += 33639913u;
    x ^= x << 12; x ^= x >> 19; x += 33647832u;
    x ^= x << 13; x ^= x >> 3; x += 33655751u;
    x ^= x << 1; x ^= x >> 4; x += 33663670u;
    x ^= x << 2; x ^= x >> 5; x += 33671589u;
    x ^= x << 3; x ^= x >> 6; x += 33679508u;
    x ^= x << 4; x ^= x >> 7; x += 33687427u;
    x ^= x << 5; x ^= x >> 8; x += 33695346u;
    x ^= x << 6; x ^= x >> 9; x += 33703265u;
    x ^= x << 7; x ^= x >> 10; x += 33711184u;
    x ^= x << 8; x ^= x >> 11; x += 33719103u;
    x ^= x << 9; x ^= x >> 12; x += 33727022u;
    x ^= x << 10; x ^= x >> 13; x += 33734941u;
    x ^= x << 11; x ^= x >> 14; x += 33742860u;
    x ^= x << 12; x ^= x >> 15; x += 33750779u;
    x ^= x << 13; x ^= x >> 16; x += 33758698u;
    x ^= x << 1; x ^= x >> 17; x += 33766617u;
    x ^= x << 2; x ^= x >> 18; x += 33774536u;
    x ^= x << 3; x ^= x >> 19; x += 33782455u;
    x ^= x << 4; x ^= x >> 3; x += 33790374u;
    x ^= x << 5; x ^= x >> 4; x += 33798293u;
    x ^= x << 6; x ^= x >> 5; x += 33806212u;
    x ^= x << 7; x ^= x >> 6; x += 33814131u;
    x ^= x << 8; x ^= x >> 7; x += 33822050u;
    x ^= x << 9; x ^= x >> 8; x += 33829969u;
    x ^= x << 10; x ^= x >> 9; x += 33837888u;
    x ^= x << 11; x ^= x >> 10; x += 33845807u;
    x ^= x << 12; x ^= x >> 11; x += 33853726u;
    x ^= x << 13; x ^= x >> 12; x += 33861645u;
    x ^= x << 1; x ^= x >> 13; x += 33869564u;
    x ^= x << 2; x ^= x >> 14; x += 33877483u;
    x ^= x << 3; x ^= x >> 15; x += 33885402u;
    x ^= x << 4; x ^= x >> 16; x += 33893321u;
    x ^= x << 5; x ^= x >> 17; x += 33901240u;
    x ^= x << 6; x ^= x >> 18; x += 33909159u;
    x ^= x << 7; x ^= x >> 19; x += 33917078u;
    x ^= x << 8; x ^= x >> 3; x += 33924997u;
    x ^= x << 9; x ^= x >> 4; x += 33932916u;
    x ^= x << 10; x ^= x >> 5; x += 33940835u;
    x ^= x << 11; x ^= x >> 6; x += 33948754u;
    x ^= x << 12; x ^= x >> 7; x += 33956673u;
    x ^= x << 13; x ^= x >> 8; x += 33964592u;
    x ^= x << 1; x ^= x >> 9; x += 33972511u;
    x ^= x << 2; x ^= x >> 10; x += 33980430u;
    x ^= x << 3; x ^= x >> 11; x += 33988349u;
    x ^= x << 4; x ^= x >> 12; x += 33996268u;
    x ^= x << 5; x ^= x >> 13; x += 34004187u;
    x ^= x << 6; x ^= x >> 14; x += 34012106u;
    x ^= x << 7; x ^= x >> 15; x += 34020025u;
    x ^= x << 8; x ^= x >> 16; x += 34027944u;
    x ^= x << 9; x ^= x >> 17; x += 34035863u;
    x ^= x << 10; x ^= x >> 18; x += 34043782u;
    x ^= x << 11; x ^= x >> 19; x += 34051701u;
    x ^= x << 12; x ^= x >> 3; x += 34059620u;
    x ^= x << 13; x ^= x >> 4; x += 34067539u;
    x ^= x << 1; x ^= x >> 5; x += 34075458u;
    x ^= x << 2; x ^= x >> 6; x += 34083377u;
    x ^= x << 3; x ^= x >> 7; x += 34091296u;
    x ^= x << 4; x ^= x >> 8; x += 34099215u;
    x ^= x << 5; x ^= x >> 9; x += 34107134u;
    x ^= x << 6; x ^= x >> 10; x += 34115053u;
    x ^= x << 7; x ^= x >> 11; x += 34122972u;
    x ^= x << 8; x ^= x >> 12; x += 34130891u;
    x ^= x << 9; x ^= x >> 13; x += 34138810u;
    x ^= x << 10; x ^= x >> 14; x += 34146729u;
    x ^= x << 11; x ^= x >> 15; x += 34154648u;
    x ^= x << 12; x ^= x >> 16; x += 34162567u;
    x ^= x << 13; x ^= x >> 17; x += 34170486u;
    x ^= x << 1; x ^= x >> 18; x += 34178405u;
    x ^= x << 2; x ^= x >> 19; x += 34186324u;
    x ^= x << 3; x ^= x >> 3; x += 34194243u;
    x ^= x << 4; x ^= x >> 4; x += 34202162u;
    x ^= x << 5; x ^= x >> 5; x += 34210081u;
    x ^= x << 6; x ^= x >> 6; x += 34218000u;
    x ^= x << 7; x ^= x >> 7; x += 34225919u;
    x ^= x << 8; x ^= x >> 8; x += 34233838u;
    x ^= x << 9; x ^= x >> 9; x += 34241757u;
    x ^= x << 10; x ^= x >> 10; x += 34249676u;
    x ^= x << 11; x ^= x >> 11; x += 34257595u;
    x ^= x << 12; x ^= x >> 12; x += 34265514u;
    x ^= x << 13; x ^= x >> 13; x += 34273433u;
    x ^= x << 1; x ^= x >> 14; x += 34281352u;
    x ^= x << 2; x ^= x >> 15; x += 34289271u;
    x ^= x << 3; x ^= x >> 16; x += 34297190u;
    x ^= x << 4; x ^= x >> 17; x += 34305109u;
    x ^= x << 5; x ^= x >> 18; x += 34313028u;
    x ^= x << 6; x ^= x >> 19; x += 34320947u;
    x ^= x << 7; x ^= x >> 3; x += 34328866u;
    x ^= x << 8; x ^= x >> 4; x += 34336785u;
    x ^= x << 9; x ^= x >> 5; x += 34344704u;
    x ^= x << 10; x ^= x >> 6; x += 34352623u;
    x ^= x << 11; x ^= x >> 7; x += 34360542u;
    x ^= x << 12; x ^= x >> 8; x += 34368461u;
    x ^= x << 13; x ^= x >> 9; x += 34376380u;
    x ^= x << 1; x ^= x >> 10; x += 34384299u;
    x ^= x << 2; x ^= x >> 11; x += 34392218u;
    x ^= x << 3; x ^= x >> 12; x += 34400137u;
    x ^= x << 4; x ^= x >> 13; x += 34408056u;
    x ^= x << 5; x ^= x >> 14; x += 34415975u;
    x ^= x << 6; x ^= x >> 15; x += 34423894u;
    x ^= x << 7; x ^= x >> 16; x += 34431813u;
    x ^= x << 8; x ^= x >> 17; x += 34439732u;
    x ^= x << 9; x ^= x >> 18; x += 34447651u;
    x ^= x << 10; x ^= x >> 19; x += 34455570u;
    x ^= x << 11; x ^= x >> 3; x += 34463489u;
    x ^= x << 12; x ^= x >> 4; x += 34471408u;
    x ^= x << 13; x ^= x >> 5; x += 34479327u;
    x ^= x << 1; x ^= x >> 6; x += 34487246u;
    x ^= x << 2; x ^= x >> 7; x += 34495165u;
    x ^= x << 3; x ^= x >> 8; x += 34503084u;
    x ^= x << 4; x ^= x >> 9; x += 34511003u;
    x ^= x << 5; x ^= x >> 10; x += 34518922u;
    x ^= x << 6; x ^= x >> 11; x += 34526841u;
    x ^= x << 7; x ^= x >> 12; x += 34534760u;
    x ^= x << 8; x ^= x >> 13; x += 34542679u;
    x ^= x << 9; x ^= x >> 14; x += 34550598u;
    x ^= x << 10; x ^= x >> 15; x += 34558517u;
    x ^= x << 11; x ^= x >> 16; x += 34566436u;
    x ^= x << 12; x ^= x >> 17; x += 34574355u;
    x ^= x << 13; x ^= x >> 18; x += 34582274u;
    x ^= x << 1; x ^= x >> 19; x += 34590193u;
    x ^= x << 2; x ^= x >> 3; x += 34598112u;
    x ^= x << 3; x ^= x >> 4; x += 34606031u;
    x ^= x << 4; x ^= x >> 5; x += 34613950u;
    x ^= x << 5; x ^= x >> 6; x += 34621869u;
    x ^= x << 6; x ^= x >> 7; x += 34629788u;
    x ^= x << 7; x ^= x >> 8; x += 34637707u;
    x ^= x << 8; x ^= x >> 9; x += 34645626u;
    x ^= x << 9; x ^= x >> 10; x += 34653545u;
    x ^= x << 10; x ^= x >> 11; x += 34661464u;
    x ^= x << 11; x ^= x >> 12; x += 34669383u;
    x ^= x << 12; x ^= x >> 13; x += 34677302u;
    x ^= x << 13; x ^= x >> 14; x += 34685221u;
    x ^= x << 1; x ^= x >> 15; x += 34693140u;
    x ^= x << 2; x ^= x >> 16; x += 34701059u;
    x ^= x << 3; x ^= x >> 17; x += 34708978u;
    x ^= x << 4; x ^= x >> 18; x += 34716897u;
    x ^= x << 5; x ^= x >> 19; x += 34724816u;
    x ^= x << 6; x ^= x >> 3; x += 34732735u;
    x ^= x << 7; x ^= x >> 4; x += 34740654u;
    x ^= x << 8; x ^= x >> 5; x += 34748573u;
    x ^= x << 9; x ^= x >> 6; x += 34756492u;
    x ^= x << 10; x ^= x >> 7; x += 34764411u;
    x ^= x << 11; x ^= x >> 8; x += 34772330u;
    x ^= x << 12; x ^= x >> 9; x += 34780249u;
    x ^= x << 13; x ^= x >> 10; x += 34788168u;
    x ^= x << 1; x ^= x >> 11; x += 34796087u;
    x ^= x << 2; x ^= x >> 12; x += 34804006u;
    x ^= x << 3; x ^= x >> 13; x += 34811925u;
    x ^= x << 4; x ^= x >> 14; x += 34819844u;
    x ^= x << 5; x ^= x >> 15; x += 34827763u;
    x ^= x << 6; x ^= x >> 16; x += 34835682u;
    x ^= x << 7; x ^= x >> 17; x += 34843601u;
    x ^= x << 8; x ^= x >> 18; x += 34851520u;
    x ^= x << 9; x ^= x >> 19; x += 34859439u;
    x ^= x << 10; x ^= x >> 3; x += 34867358u;
    x ^= x << 11; x ^= x >> 4; x += 34875277u;
    x ^= x << 12; x ^= x >> 5; x += 34883196u;
    x ^= x << 13; x ^= x >> 6; x += 34891115u;
    x ^= x << 1; x ^= x >> 7; x += 34899034u;
    x ^= x << 2; x ^= x >> 8; x += 34906953u;
    x ^= x << 3; x ^= x >> 9; x += 34914872u;
    x ^= x << 4; x ^= x >> 10; x += 34922791u;
    x ^= x << 5; x ^= x >> 11; x += 34930710u;
    x ^= x << 6; x ^= x >> 12; x += 34938629u;
    x ^= x << 7; x ^= x >> 13; x += 34946548u;
    x ^= x << 8; x ^= x >> 14; x += 34954467u;
    x ^= x << 9; x ^= x >> 15; x += 34962386u;
    x ^= x << 10; x ^= x >> 16; x += 34970305u;
    x ^= x << 11; x ^= x >> 17; x += 34978224u;
    x ^= x << 12; x ^= x >> 18; x += 34986143u;
    x ^= x << 13; x ^= x >> 19; x += 34994062u;
    x ^= x << 1; x ^= x >> 3; x += 35001981u;
    x ^= x << 2; x ^= x >> 4; x += 35009900u;
    x ^= x << 3; x ^= x >> 5; x += 35017819u;
    x ^= x << 4; x ^= x >> 6; x += 35025738u;
    x ^= x << 5; x ^= x >> 7; x += 35033657u;
    x ^= x << 6; x ^= x >> 8; x += 35041576u;
    x ^= x << 7; x ^= x >> 9; x += 35049495u;
    x ^= x << 8; x ^= x >> 10; x += 35057414u;
    x ^= x << 9; x ^= x >> 11; x += 35065333u;
    x ^= x << 10; x ^= x >> 12; x += 35073252u;
    x ^= x << 11; x ^= x >> 13; x += 35081171u;
    x ^= x << 12; x ^= x >> 14; x += 35089090u;
    x ^= x << 13; x ^= x >> 15; x += 35097009u;
    x ^= x << 1; x ^= x >> 16; x += 35104928u;
    x ^= x << 2; x ^= x >> 17; x += 35112847u;
    x ^= x << 3; x ^= x >> 18; x += 35120766u;
    x ^= x << 4; x ^= x >> 19; x += 35128685u;
    x ^= x << 5; x ^= x >> 3; x += 35136604u;
    x ^= x << 6; x ^= x >> 4; x += 35144523u;
    x ^= x << 7; x ^= x >> 5; x += 35152442u;
    x ^= x << 8; x ^= x >> 6; x += 35160361u;
    x ^= x << 9; x ^= x >> 7; x += 35168280u;
    x ^= x << 10; x ^= x >> 8; x += 35176199u;
    x ^= x << 11; x ^= x >> 9; x += 35184118u;
    x ^= x << 12; x ^= x >> 10; x += 35192037u;
    x ^= x << 13; x ^= x >> 11; x += 35199956u;
    x ^= x << 1; x ^= x >> 12; x += 35207875u;
    x ^= x << 2; x ^= x >> 13; x += 35215794u;
    x ^= x << 3; x ^= x >> 14; x += 35223713u;
    x ^= x << 4; x ^= x >> 15; x += 35231632u;
    x ^= x << 5; x ^= x >> 16; x += 35239551u;
    x ^= x << 6; x ^= x >> 17; x += 35247470u;
    x ^= x << 7; x ^= x >> 18; x += 35255389u;
    x ^= x << 8; x ^= x >> 19; x += 35263308u;
    x ^= x << 9; x ^= x >> 3; x += 35271227u;
    x ^= x << 10; x ^= x >> 4; x += 35279146u;
    x ^= x << 11; x ^= x >> 5; x += 35287065u;
    x ^= x << 12; x ^= x >> 6; x += 35294984u;
    x ^= x << 13; x ^= x >> 7; x += 35302903u;
    x ^= x << 1; x ^= x >> 8; x += 35310822u;
    x ^= x << 2; x ^= x >> 9; x += 35318741u;
    x ^= x << 3; x ^= x >> 10; x += 35326660u;
    x ^= x << 4; x ^= x >> 11; x += 35334579u;
    x ^= x << 5; x ^= x >> 12; x += 35342498u;
    x ^= x << 6; x ^= x >> 13; x += 35350417u;
    x ^= x << 7; x ^= x >> 14; x += 35358336u;
    x ^= x << 8; x ^= x >> 15; x += 35366255u;
    x ^= x << 9; x ^= x >> 16; x += 35374174u;
    x ^= x << 10; x ^= x >> 17; x += 35382093u;
    x ^= x << 11; x ^= x >> 18; x += 35390012u;
    x ^= x << 12; x ^= x >> 19; x += 35397931u;
    x ^= x << 13; x ^= x >> 3; x += 35405850u;
    x ^= x << 1; x ^= x >> 4; x += 35413769u;
    x ^= x << 2; x ^= x >> 5; x += 35421688u;
    x ^= x << 3; x ^= x >> 6; x += 35429607u;
    x ^= x << 4; x ^= x >> 7; x += 35437526u;
    x ^= x << 5; x ^= x >> 8; x += 35445445u;
    x ^= x << 6; x ^= x >> 9; x += 35453364u;
    x ^= x << 7; x ^= x >> 10; x += 35461283u;
    x ^= x << 8; x ^= x >> 11; x += 35469202u;
    x ^= x << 9; x ^= x >> 12; x += 35477121u;
    x ^= x << 10; x ^= x >> 13; x += 35485040u;
    x ^= x << 11; x ^= x >> 14; x += 35492959u;
    x ^= x << 12; x ^= x >> 15; x += 35500878u;
    x ^= x << 13; x ^= x >> 16; x += 35508797u;
    x ^= x << 1; x ^= x >> 17; x += 35516716u;
    x ^= x << 2; x ^= x >> 18; x += 35524635u;
    x ^= x << 3; x ^= x >> 19; x += 35532554u;
    x ^= x << 4; x ^= x >> 3; x += 35540473u;
    x ^= x << 5; x ^= x >> 4; x += 35548392u;
    x ^= x << 6; x ^= x >> 5; x += 35556311u;
    x ^= x << 7; x ^= x >> 6; x += 35564230u;
    x ^= x << 8; x ^= x >> 7; x += 35572149u;
    x ^= x << 9; x ^= x >> 8; x += 35580068u;
    x ^= x << 10; x ^= x >> 9; x += 35587987u;
    x ^= x << 11; x ^= x >> 10; x += 35595906u;
    x ^= x << 12; x ^= x >> 11; x += 35603825u;
    x ^= x << 13; x ^= x >> 12; x += 35611744u;
    x ^= x << 1; x ^= x >> 13; x += 35619663u;
    x ^= x << 2; x ^= x >> 14; x += 35627582u;
    x ^= x << 3; x ^= x >> 15; x += 35635501u;
    x ^= x << 4; x ^= x >> 16; x += 35643420u;
    x ^= x << 5; x ^= x >> 17; x += 35651339u;
    x ^= x << 6; x ^= x >> 18; x += 35659258u;
    x ^= x << 7; x ^= x >> 19; x += 35667177u;
    x ^= x << 8; x ^= x >> 3; x += 35675096u;
    x ^= x << 9; x ^= x >> 4; x += 35683015u;
    x ^= x << 10; x ^= x >> 5; x += 35690934u;
    x ^= x << 11; x ^= x >> 6; x += 35698853u;
    x ^= x << 12; x ^= x >> 7; x += 35706772u;
    x ^= x << 13; x ^= x >> 8; x += 35714691u;
    x ^= x << 1; x ^= x >> 9; x += 35722610u;
    x ^= x << 2; x ^= x >> 10; x += 35730529u;
    x ^= x << 3; x ^= x >> 11; x += 35738448u;
    x ^= x << 4; x ^= x >> 12; x += 35746367u;
    x ^= x << 5; x ^= x >> 13; x += 35754286u;
    x ^= x << 6; x ^= x >> 14; x += 35762205u;
    x ^= x << 7; x ^= x >> 15; x += 35770124u;
    x ^= x << 8; x ^= x >> 16; x += 35778043u;
    x ^= x << 9; x ^= x >> 17; x += 35785962u;
    x ^= x << 10; x ^= x >> 18; x += 35793881u;
    x ^= x << 11; x ^= x >> 19; x += 35801800u;
    x ^= x << 12; x ^= x >> 3; x += 35809719u;
    x ^= x << 13; x ^= x >> 4; x += 35817638u;
    x ^= x << 1; x ^= x >> 5; x += 35825557u;
    x ^= x << 2; x ^= x >> 6; x += 35833476u;
    x ^= x << 3; x ^= x >> 7; x += 35841395u;
    x ^= x << 4; x ^= x >> 8; x += 35849314u;
    x ^= x << 5; x ^= x >> 9; x += 35857233u;
    x ^= x << 6; x ^= x >> 10; x += 35865152u;
    x ^= x << 7; x ^= x >> 11; x += 35873071u;
    x ^= x << 8; x ^= x >> 12; x += 35880990u;
    x ^= x << 9; x ^= x >> 13; x += 35888909u;
    x ^= x << 10; x ^= x >> 14; x += 35896828u;
    x ^= x << 11; x ^= x >> 15; x += 35904747u;
    x ^= x << 12; x ^= x >> 16; x += 35912666u;
    x ^= x << 13; x ^= x >> 17; x += 35920585u;
    x ^= x << 1; x ^= x >> 18; x += 35928504u;
    x ^= x << 2; x ^= x >> 19; x += 35936423u;
    x ^= x << 3; x ^= x >> 3; x += 35944342u;
    x ^= x << 4; x ^= x >> 4; x += 35952261u;
    x ^= x << 5; x ^= x >> 5; x += 35960180u;
    x ^= x << 6; x ^= x >> 6; x += 35968099u;
    x ^= x << 7; x ^= x >> 7; x += 35976018u;
    x ^= x << 8; x ^= x >> 8; x += 35983937u;
    x ^= x << 9; x ^= x >> 9; x += 35991856u;
    x ^= x << 10; x ^= x >> 10; x += 35999775u;
    x ^= x << 11; x ^= x >> 11; x += 36007694u;
    x ^= x << 12; x ^= x >> 12; x += 36015613u;
    x ^= x << 13; x ^= x >> 13; x += 36023532u;
    x ^= x << 1; x ^= x >> 14; x += 36031451u;
    x ^= x << 2; x ^= x >> 15; x += 36039370u;
    x ^= x << 3; x ^= x >> 16; x += 36047289u;
    x ^= x << 4; x ^= x >> 17; x += 36055208u;
    x ^= x << 5; x ^= x >> 18; x += 36063127u;
    x ^= x << 6; x ^= x >> 19; x += 36071046u;
    x ^= x << 7; x ^= x >> 3; x += 36078965u;
    x ^= x << 8; x ^= x >> 4; x += 36086884u;
    x ^= x << 9; x ^= x >> 5; x += 36094803u;
    x ^= x << 10; x ^= x >> 6; x += 36102722u;
    x ^= x << 11; x ^= x >> 7; x += 36110641u;
    x ^= x << 12; x ^= x >> 8; x += 36118560u;
    x ^= x << 13; x ^= x >> 9; x += 36126479u;
    x ^= x << 1; x ^= x >> 10; x += 36134398u;
    x ^= x << 2; x ^= x >> 11; x += 36142317u;
    x ^= x << 3; x ^= x >> 12; x += 36150236u;
    x ^= x << 4; x ^= x >> 13; x += 36158155u;
    x ^= x << 5; x ^= x >> 14; x += 36166074u;
    x ^= x << 6; x ^= x >> 15; x += 36173993u;
    x ^= x << 7; x ^= x >> 16; x += 36181912u;
    x ^= x << 8; x ^= x >> 17; x += 36189831u;
    x ^= x << 9; x ^= x >> 18; x += 36197750u;
    x ^= x << 10; x ^= x >> 19; x += 36205669u;
    x ^= x << 11; x ^= x >> 3; x += 36213588u;
    x ^= x << 12; x ^= x >> 4; x += 36221507u;
    x ^= x << 13; x ^= x >> 5; x += 36229426u;
    x ^= x << 1; x ^= x >> 6; x += 36237345u;
    x ^= x << 2; x ^= x >> 7; x += 36245264u;
    x ^= x << 3; x ^= x >> 8; x += 36253183u;
    x ^= x << 4; x ^= x >> 9; x += 36261102u;
    x ^= x << 5; x ^= x >> 10; x += 36269021u;
    x ^= x << 6; x ^= x >> 11; x += 36276940u;
    x ^= x << 7; x ^= x >> 12; x += 36284859u;
    x ^= x << 8; x ^= x >> 13; x += 36292778u;
    x ^= x << 9; x ^= x >> 14; x += 36300697u;
    x ^= x << 10; x ^= x >> 15; x += 36308616u;
    x ^= x << 11; x ^= x >> 16; x += 36316535u;
    x ^= x << 12; x ^= x >> 17; x += 36324454u;
    x ^= x << 13; x ^= x >> 18; x += 36332373u;
    x ^= x << 1; x ^= x >> 19; x += 36340292u;
    x ^= x << 2; x ^= x >> 3; x += 36348211u;
    x ^= x << 3; x ^= x >> 4; x += 36356130u;
    x ^= x << 4; x ^= x >> 5; x += 36364049u;
    x ^= x << 5; x ^= x >> 6; x += 36371968u;
    x ^= x << 6; x ^= x >> 7; x += 36379887u;
    x ^= x << 7; x ^= x >> 8; x += 36387806u;
    x ^= x << 8; x ^= x >> 9; x += 36395725u;
    x ^= x << 9; x ^= x >> 10; x += 36403644u;
    x ^= x << 10; x ^= x >> 11; x += 36411563u;
    x ^= x << 11; x ^= x >> 12; x += 36419482u;
    x ^= x << 12; x ^= x >> 13; x += 36427401u;
    x ^= x << 13; x ^= x >> 14; x += 36435320u;
    x ^= x << 1; x ^= x >> 15; x += 36443239u;
    x ^= x << 2; x ^= x >> 16; x += 36451158u;
    x ^= x << 3; x ^= x >> 17; x += 36459077u;
    x ^= x << 4; x ^= x >> 18; x += 36466996u;
    x ^= x << 5; x ^= x >> 19; x += 36474915u;
    x ^= x << 6; x ^= x >> 3; x += 36482834u;
    x ^= x << 7; x ^= x >> 4; x += 36490753u;
    x ^= x << 8; x ^= x >> 5; x += 36498672u;
    x ^= x << 9; x ^= x >> 6; x += 36506591u;
    x ^= x << 10; x ^= x >> 7; x += 36514510u;
    x ^= x << 11; x ^= x >> 8; x += 36522429u;
    x ^= x << 12; x ^= x >> 9; x += 36530348u;
    x ^= x << 13; x ^= x >> 10; x += 36538267u;
    x ^= x << 1; x ^= x >> 11; x += 36546186u;
    x ^= x << 2; x ^= x >> 12; x += 36554105u;
    x ^= x << 3; x ^= x >> 13; x += 36562024u;
    x ^= x << 4; x ^= x >> 14; x += 36569943u;
    x ^= x << 5; x ^= x >> 15; x += 36577862u;
    x ^= x << 6; x ^= x >> 16; x += 36585781u;
    x ^= x << 7; x ^= x >> 17; x += 36593700u;
    x ^= x << 8; x ^= x >> 18; x += 36601619u;
    x ^= x << 9; x ^= x >> 19; x += 36609538u;
    x ^= x << 10; x ^= x >> 3; x += 36617457u;
    x ^= x << 11; x ^= x >> 4; x += 36625376u;
    x ^= x << 12; x ^= x >> 5; x += 36633295u;
    x ^= x << 13; x ^= x >> 6; x += 36641214u;
    x ^= x << 1; x ^= x >> 7; x += 36649133u;
    x ^= x << 2; x ^= x >> 8; x += 36657052u;
    x ^= x << 3; x ^= x >> 9; x += 36664971u;
    x ^= x << 4; x ^= x >> 10; x += 36672890u;
    x ^= x << 5; x ^= x >> 11; x += 36680809u;
    x ^= x << 6; x ^= x >> 12; x += 36688728u;
    x ^= x << 7; x ^= x >> 13; x += 36696647u;
    x ^= x << 8; x ^= x >> 14; x += 36704566u;
    x ^= x << 9; x ^= x >> 15; x += 36712485u;
    x ^= x << 10; x ^= x >> 16; x += 36720404u;
    x ^= x << 11; x ^= x >> 17; x += 36728323u;
    x ^= x << 12; x ^= x >> 18; x += 36736242u;
    x ^= x << 13; x ^= x >> 19; x += 36744161u;
    x ^= x << 1; x ^= x >> 3; x += 36752080u;
    x ^= x << 2; x ^= x >> 4; x += 36759999u;
    x ^= x << 3; x ^= x >> 5; x += 36767918u;
    x ^= x << 4; x ^= x >> 6; x += 36775837u;
    x ^= x << 5; x ^= x >> 7; x += 36783756u;
    x ^= x << 6; x ^= x >> 8; x += 36791675u;
    x ^= x << 7; x ^= x >> 9; x += 36799594u;
    x ^= x << 8; x ^= x >> 10; x += 36807513u;
    x ^= x << 9; x ^= x >> 11; x += 36815432u;
    x ^= x << 10; x ^= x >> 12; x += 36823351u;
    x ^= x << 11; x ^= x >> 13; x += 36831270u;
    x ^= x << 12; x ^= x >> 14; x += 36839189u;
    x ^= x << 13; x ^= x >> 15; x += 36847108u;
    x ^= x << 1; x ^= x >> 16; x += 36855027u;
    x ^= x << 2; x ^= x >> 17; x += 36862946u;
    x ^= x << 3; x ^= x >> 18; x += 36870865u;
    x ^= x << 4; x ^= x >> 19; x += 36878784u;
    x ^= x << 5; x ^= x >> 3; x += 36886703u;
    x ^= x << 6; x ^= x >> 4; x += 36894622u;
    x ^= x << 7; x ^= x >> 5; x += 36902541u;
    x ^= x << 8; x ^= x >> 6; x += 36910460u;
    x ^= x << 9; x ^= x >> 7; x += 36918379u;
    x ^= x << 10; x ^= x >> 8; x += 36926298u;
    x ^= x << 11; x ^= x >> 9; x += 36934217u;
    x ^= x << 12; x ^= x >> 10; x += 36942136u;
    x ^= x << 13; x ^= x >> 11; x += 36950055u;
    x ^= x << 1; x ^= x >> 12; x += 36957974u;
    x ^= x << 2; x ^= x >> 13; x += 36965893u;
    x ^= x << 3; x ^= x >> 14; x += 36973812u;
    x ^= x << 4; x ^= x >> 15; x += 36981731u;
    x ^= x << 5; x ^= x >> 16; x += 36989650u;
    x ^= x << 6; x ^= x >> 17; x += 36997569u;
    x ^= x << 7; x ^= x >> 18; x += 37005488u;
    x ^= x << 8; x ^= x >> 19; x += 37013407u;
    x ^= x << 9; x ^= x >> 3; x += 37021326u;
    x ^= x << 10; x ^= x >> 4; x += 37029245u;
    x ^= x << 11; x ^= x >> 5; x += 37037164u;
    x ^= x << 12; x ^= x >> 6; x += 37045083u;
    x ^= x << 13; x ^= x >> 7; x += 37053002u;
    x ^= x << 1; x ^= x >> 8; x += 37060921u;
    x ^= x << 2; x ^= x >> 9; x += 37068840u;
    x ^= x << 3; x ^= x >> 10; x += 37076759u;
    x ^= x << 4; x ^= x >> 11; x += 37084678u;
    x ^= x << 5; x ^= x >> 12; x += 37092597u;
    x ^= x << 6; x ^= x >> 13; x += 37100516u;
    x ^= x << 7; x ^= x >> 14; x += 37108435u;
    x ^= x << 8; x ^= x >> 15; x += 37116354u;
    x ^= x << 9; x ^= x >> 16; x += 37124273u;
    x ^= x << 10; x ^= x >> 17; x += 37132192u;
    x ^= x << 11; x ^= x >> 18; x += 37140111u;
    x ^= x << 12; x ^= x >> 19; x += 37148030u;
    x ^= x << 13; x ^= x >> 3; x += 37155949u;
    x ^= x << 1; x ^= x >> 4; x += 37163868u;
    x ^= x << 2; x ^= x >> 5; x += 37171787u;
    x ^= x << 3; x ^= x >> 6; x += 37179706u;
    x ^= x << 4; x ^= x >> 7; x += 37187625u;
    x ^= x << 5; x ^= x >> 8; x += 37195544u;
    x ^= x << 6; x ^= x >> 9; x += 37203463u;
    x ^= x << 7; x ^= x >> 10; x += 37211382u;
    x ^= x << 8; x ^= x >> 11; x += 37219301u;
    x ^= x << 9; x ^= x >> 12; x += 37227220u;
    x ^= x << 10; x ^= x >> 13; x += 37235139u;
    x ^= x << 11; x ^= x >> 14; x += 37243058u;
    x ^= x << 12; x ^= x >> 15; x += 37250977u;
    x ^= x << 13; x ^= x >> 16; x += 37258896u;
    x ^= x << 1; x ^= x >> 17; x += 37266815u;
    x ^= x << 2; x ^= x >> 18; x += 37274734u;
    x ^= x << 3; x ^= x >> 19; x += 37282653u;
    x ^= x << 4; x ^= x >> 3; x += 37290572u;
    x ^= x << 5; x ^= x >> 4; x += 37298491u;
    x ^= x << 6; x ^= x >> 5; x += 37306410u;
    x ^= x << 7; x ^= x >> 6; x += 37314329u;
    x ^= x << 8; x ^= x >> 7; x += 37322248u;
    x ^= x << 9; x ^= x >> 8; x += 37330167u;
    x ^= x << 10; x ^= x >> 9; x += 37338086u;
    x ^= x << 11; x ^= x >> 10; x += 37346005u;
    x ^= x << 12; x ^= x >> 11; x += 37353924u;
    x ^= x << 13; x ^= x >> 12; x += 37361843u;
    x ^= x << 1; x ^= x >> 13; x += 37369762u;
    x ^= x << 2; x ^= x >> 14; x += 37377681u;
    x ^= x << 3; x ^= x >> 15; x += 37385600u;
    x ^= x << 4; x ^= x >> 16; x += 37393519u;
    x ^= x << 5; x ^= x >> 17; x += 37401438u;
    x ^= x << 6; x ^= x >> 18; x += 37409357u;
    x ^= x << 7; x ^= x >> 19; x += 37417276u;
    x ^= x << 8; x ^= x >> 3; x += 37425195u;
    x ^= x << 9; x ^= x >> 4; x += 37433114u;
    x ^= x << 10; x ^= x >> 5; x += 37441033u;
    x ^= x << 11; x ^= x >> 6; x += 37448952u;
    x ^= x << 12; x ^= x >> 7; x += 37456871u;
    x ^= x << 13; x ^= x >> 8; x += 37464790u;
    x ^= x << 1; x ^= x >> 9; x += 37472709u;
    x ^= x << 2; x ^= x >> 10; x += 37480628u;
    x ^= x << 3; x ^= x >> 11; x += 37488547u;
    x ^= x << 4; x ^= x >> 12; x += 37496466u;
    x ^= x << 5; x ^= x >> 13; x += 37504385u;
    x ^= x << 6; x ^= x >> 14; x += 37512304u;
    x ^= x << 7; x ^= x >> 15; x += 37520223u;
    x ^= x << 8; x ^= x >> 16; x += 37528142u;
    x ^= x << 9; x ^= x >> 17; x += 37536061u;
    x ^= x << 10; x ^= x >> 18; x += 37543980u;
    x ^= x << 11; x ^= x >> 19; x += 37551899u;
    x ^= x << 12; x ^= x >> 3; x += 37559818u;
    x ^= x << 13; x ^= x >> 4; x += 37567737u;
    x ^= x << 1; x ^= x >> 5; x += 37575656u;
    x ^= x << 2; x ^= x >> 6; x += 37583575u;
    x ^= x << 3; x ^= x >> 7; x += 37591494u;
    x ^= x << 4; x ^= x >> 8; x += 37599413u;
    x ^= x << 5; x ^= x >> 9; x += 37607332u;
    x ^= x << 6; x ^= x >> 10; x += 37615251u;
    x ^= x << 7; x ^= x >> 11; x += 37623170u;
    x ^= x << 8; x ^= x >> 12; x += 37631089u;
    x ^= x << 9; x ^= x >> 13; x += 37639008u;
    x ^= x << 10; x ^= x >> 14; x += 37646927u;
    x ^= x << 11; x ^= x >> 15; x += 37654846u;
    x ^= x << 12; x ^= x >> 16; x += 37662765u;
    x ^= x << 13; x ^= x >> 17; x += 37670684u;
    x ^= x << 1; x ^= x >> 18; x += 37678603u;
    x ^= x << 2; x ^= x >> 19; x += 37686522u;
    x ^= x << 3; x ^= x >> 3; x += 37694441u;
    x ^= x << 4; x ^= x >> 4; x += 37702360u;
    x ^= x << 5; x ^= x >> 5; x += 37710279u;
    x ^= x << 6; x ^= x >> 6; x += 37718198u;
    x ^= x << 7; x ^= x >> 7; x += 37726117u;
    x ^= x << 8; x ^= x >> 8; x += 37734036u;
    x ^= x << 9; x ^= x >> 9; x += 37741955u;
    x ^= x << 10; x ^= x >> 10; x += 37749874u;
    x ^= x << 11; x ^= x >> 11; x += 37757793u;
    x ^= x << 12; x ^= x >> 12; x += 37765712u;
    x ^= x << 13; x ^= x >> 13; x += 37773631u;
    x ^= x << 1; x ^= x >> 14; x += 37781550u;
    x ^= x << 2; x ^= x >> 15; x += 37789469u;
    x ^= x << 3; x ^= x >> 16; x += 37797388u;
    x ^= x << 4; x ^= x >> 17; x += 37805307u;
    x ^= x << 5; x ^= x >> 18; x += 37813226u;
    x ^= x << 6; x ^= x >> 19; x += 37821145u;
    x ^= x << 7; x ^= x >> 3; x += 37829064u;
    x ^= x << 8; x ^= x >> 4; x += 37836983u;
    x ^= x << 9; x ^= x >> 5; x += 37844902u;
    x ^= x << 10; x ^= x >> 6; x += 37852821u;
    x ^= x << 11; x ^= x >> 7; x += 37860740u;
    x ^= x << 12; x ^= x >> 8; x += 37868659u;
    x ^= x << 13; x ^= x >> 9; x += 37876578u;
    x ^= x << 1; x ^= x >> 10; x += 37884497u;
    x ^= x << 2; x ^= x >> 11; x += 37892416u;
    x ^= x << 3; x ^= x >> 12; x += 37900335u;
    x ^= x << 4; x ^= x >> 13; x += 37908254u;
    x ^= x << 5; x ^= x >> 14; x += 37916173u;
    x ^= x << 6; x ^= x >> 15; x += 37924092u;
    x ^= x << 7; x ^= x >> 16; x += 37932011u;
    x ^= x << 8; x ^= x >> 17; x += 37939930u;
    x ^= x << 9; x ^= x >> 18; x += 37947849u;
    x ^= x << 10; x ^= x >> 19; x += 37955768u;
    x ^= x << 11; x ^= x >> 3; x += 37963687u;
    x ^= x << 12; x ^= x >> 4; x += 37971606u;
    x ^= x << 13; x ^= x >> 5; x += 37979525u;
    x ^= x << 1; x ^= x >> 6; x += 37987444u;
    x ^= x << 2; x ^= x >> 7; x += 37995363u;
    x ^= x << 3; x ^= x >> 8; x += 38003282u;
    x ^= x << 4; x ^= x >> 9; x += 38011201u;
    x ^= x << 5; x ^= x >> 10; x += 38019120u;
    x ^= x << 6; x ^= x >> 11; x += 38027039u;
    x ^= x << 7; x ^= x >> 12; x += 38034958u;
    x ^= x << 8; x ^= x >> 13; x += 38042877u;
    x ^= x << 9; x ^= x >> 14; x += 38050796u;
    x ^= x << 10; x ^= x >> 15; x += 38058715u;
    x ^= x << 11; x ^= x >> 16; x += 38066634u;
    x ^= x << 12; x ^= x >> 17; x += 38074553u;
    x ^= x << 13; x ^= x >> 18; x += 38082472u;
    x ^= x << 1; x ^= x >> 19; x += 38090391u;
    x ^= x << 2; x ^= x >> 3; x += 38098310u;
    x ^= x << 3; x ^= x >> 4; x += 38106229u;
    x ^= x << 4; x ^= x >> 5; x += 38114148u;
    x ^= x << 5; x ^= x >> 6; x += 38122067u;
    x ^= x << 6; x ^= x >> 7; x += 38129986u;
    x ^= x << 7; x ^= x >> 8; x += 38137905u;
    x ^= x << 8; x ^= x >> 9; x += 38145824u;
    x ^= x << 9; x ^= x >> 10; x += 38153743u;
    x ^= x << 10; x ^= x >> 11; x += 38161662u;
    x ^= x << 11; x ^= x >> 12; x += 38169581u;
    x ^= x << 12; x ^= x >> 13; x += 38177500u;
    x ^= x << 13; x ^= x >> 14; x += 38185419u;
    x ^= x << 1; x ^= x >> 15; x += 38193338u;
    x ^= x << 2; x ^= x >> 16; x += 38201257u;
    x ^= x << 3; x ^= x >> 17; x += 38209176u;
    x ^= x << 4; x ^= x >> 18; x += 38217095u;
    x ^= x << 5; x ^= x >> 19; x += 38225014u;
    x ^= x << 6; x ^= x >> 3; x += 38232933u;
    x ^= x << 7; x ^= x >> 4; x += 38240852u;
    x ^= x << 8; x ^= x >> 5; x += 38248771u;
    x ^= x << 9; x ^= x >> 6; x += 38256690u;
    x ^= x << 10; x ^= x >> 7; x += 38264609u;
    x ^= x << 11; x ^= x >> 8; x += 38272528u;
    x ^= x << 12; x ^= x >> 9; x += 38280447u;
    x ^= x << 13; x ^= x >> 10; x += 38288366u;
    x ^= x << 1; x ^= x >> 11; x += 38296285u;
    x ^= x << 2; x ^= x >> 12; x += 38304204u;
    x ^= x << 3; x ^= x >> 13; x += 38312123u;
    x ^= x << 4; x ^= x >> 14; x += 38320042u;
    x ^= x << 5; x ^= x >> 15; x += 38327961u;
    x ^= x << 6; x ^= x >> 16; x += 38335880u;
    x ^= x << 7; x ^= x >> 17; x += 38343799u;
    x ^= x << 8; x ^= x >> 18; x += 38351718u;
    x ^= x << 9; x ^= x >> 19; x += 38359637u;
    x ^= x << 10; x ^= x >> 3; x += 38367556u;
    x ^= x << 11; x ^= x >> 4; x += 38375475u;
    x ^= x << 12; x ^= x >> 5; x += 38383394u;
    x ^= x << 13; x ^= x >> 6; x += 38391313u;
    x ^= x << 1; x ^= x >> 7; x += 38399232u;
    x ^= x << 2; x ^= x >> 8; x += 38407151u;
    x ^= x << 3; x ^= x >> 9; x += 38415070u;
    x ^= x << 4; x ^= x >> 10; x += 38422989u;
    x ^= x << 5; x ^= x >> 11; x += 38430908u;
    x ^= x << 6; x ^= x >> 12; x += 38438827u;
    x ^= x << 7; x ^= x >> 13; x += 38446746u;
    x ^= x << 8; x ^= x >> 14; x += 38454665u;
    x ^= x << 9; x ^= x >> 15; x += 38462584u;
    x ^= x << 10; x ^= x >> 16; x += 38470503u;
    x ^= x << 11; x ^= x >> 17; x += 38478422u;
    x ^= x << 12; x ^= x >> 18; x += 38486341u;
    x ^= x << 13; x ^= x >> 19; x += 38494260u;
    x ^= x << 1; x ^= x >> 3; x += 38502179u;
    x ^= x << 2; x ^= x >> 4; x += 38510098u;
    x ^= x << 3; x ^= x >> 5; x += 38518017u;
    x ^= x << 4; x ^= x >> 6; x += 38525936u;
    x ^= x << 5; x ^= x >> 7; x += 38533855u;
    x ^= x << 6; x ^= x >> 8; x += 38541774u;
    x ^= x << 7; x ^= x >> 9; x += 38549693u;
    x ^= x << 8; x ^= x >> 10; x += 38557612u;
    x ^= x << 9; x ^= x >> 11; x += 38565531u;
    x ^= x << 10; x ^= x >> 12; x += 38573450u;
    x ^= x << 11; x ^= x >> 13; x += 38581369u;
    x ^= x << 12; x ^= x >> 14; x += 38589288u;
    x ^= x << 13; x ^= x >> 15; x += 38597207u;
    x ^= x << 1; x ^= x >> 16; x += 38605126u;
    x ^= x << 2; x ^= x >> 17; x += 38613045u;
    x ^= x << 3; x ^= x >> 18; x += 38620964u;
    x ^= x << 4; x ^= x >> 19; x += 38628883u;
    x ^= x << 5; x ^= x >> 3; x += 38636802u;
    x ^= x << 6; x ^= x >> 4; x += 38644721u;
    x ^= x << 7; x ^= x >> 5; x += 38652640u;
    x ^= x << 8; x ^= x >> 6; x += 38660559u;
    x ^= x << 9; x ^= x >> 7; x += 38668478u;
    x ^= x << 10; x ^= x >> 8; x += 38676397u;
    x ^= x << 11; x ^= x >> 9; x += 38684316u;
    x ^= x << 12; x ^= x >> 10; x += 38692235u;
    x ^= x << 13; x ^= x >> 11; x += 38700154u;
    x ^= x << 1; x ^= x >> 12; x += 38708073u;
    x ^= x << 2; x ^= x >> 13; x += 38715992u;
    x ^= x << 3; x ^= x >> 14; x += 38723911u;
    x ^= x << 4; x ^= x >> 15; x += 38731830u;
    x ^= x << 5; x ^= x >> 16; x += 38739749u;
    x ^= x << 6; x ^= x >> 17; x += 38747668u;
    x ^= x << 7; x ^= x >> 18; x += 38755587u;
    x ^= x << 8; x ^= x >> 19; x += 38763506u;
    x ^= x << 9; x ^= x >> 3; x += 38771425u;
    x ^= x << 10; x ^= x >> 4; x += 38779344u;
    x ^= x << 11; x ^= x >> 5; x += 38787263u;
    x ^= x << 12; x ^= x >> 6; x += 38795182u;
    x ^= x << 13; x ^= x >> 7; x += 38803101u;
    x ^= x << 1; x ^= x >> 8; x += 38811020u;
    x ^= x << 2; x ^= x >> 9; x += 38818939u;
    x ^= x << 3; x ^= x >> 10; x += 38826858u;
    x ^= x << 4; x ^= x >> 11; x += 38834777u;
    x ^= x << 5; x ^= x >> 12; x += 38842696u;
    x ^= x << 6; x ^= x >> 13; x += 38850615u;
    x ^= x << 7; x ^= x >> 14; x += 38858534u;
    x ^= x << 8; x ^= x >> 15; x += 38866453u;
    x ^= x << 9; x ^= x >> 16; x += 38874372u;
    x ^= x << 10; x ^= x >> 17; x += 38882291u;
    x ^= x << 11; x ^= x >> 18; x += 38890210u;
    x ^= x << 12; x ^= x >> 19; x += 38898129u;
    x ^= x << 13; x ^= x >> 3; x += 38906048u;
    x ^= x << 1; x ^= x >> 4; x += 38913967u;
    x ^= x << 2; x ^= x >> 5; x += 38921886u;
    x ^= x << 3; x ^= x >> 6; x += 38929805u;
    x ^= x << 4; x ^= x >> 7; x += 38937724u;
    x ^= x << 5; x ^= x >> 8; x += 38945643u;
    x ^= x << 6; x ^= x >> 9; x += 38953562u;
    x ^= x << 7; x ^= x >> 10; x += 38961481u;
    x ^= x << 8; x ^= x >> 11; x += 38969400u;
    x ^= x << 9; x ^= x >> 12; x += 38977319u;
    x ^= x << 10; x ^= x >> 13; x += 38985238u;
    x ^= x << 11; x ^= x >> 14; x += 38993157u;
    x ^= x << 12; x ^= x >> 15; x += 39001076u;
    x ^= x << 13; x ^= x >> 16; x += 39008995u;
    x ^= x << 1; x ^= x >> 17; x += 39016914u;
    x ^= x << 2; x ^= x >> 18; x += 39024833u;
    x ^= x << 3; x ^= x >> 19; x += 39032752u;
    x ^= x << 4; x ^= x >> 3; x += 39040671u;
    x ^= x << 5; x ^= x >> 4; x += 39048590u;
    x ^= x << 6; x ^= x >> 5; x += 39056509u;
    x ^= x << 7; x ^= x >> 6; x += 39064428u;
    x ^= x << 8; x ^= x >> 7; x += 39072347u;
    x ^= x << 9; x ^= x >> 8; x += 39080266u;
    x ^= x << 10; x ^= x >> 9; x += 39088185u;
    x ^= x << 11; x ^= x >> 10; x += 39096104u;
    x ^= x << 12; x ^= x >> 11; x += 39104023u;
    x ^= x << 13; x ^= x >> 12; x += 39111942u;
    x ^= x << 1; x ^= x >> 13; x += 39119861u;
    x ^= x << 2; x ^= x >> 14; x += 39127780u;
    x ^= x << 3; x ^= x >> 15; x += 39135699u;
    x ^= x << 4; x ^= x >> 16; x += 39143618u;
    x ^= x << 5; x ^= x >> 17; x += 39151537u;
    x ^= x << 6; x ^= x >> 18; x += 39159456u;
    x ^= x << 7; x ^= x >> 19; x += 39167375u;
    x ^= x << 8; x ^= x >> 3; x += 39175294u;
    x ^= x << 9; x ^= x >> 4; x += 39183213u;
    x ^= x << 10; x ^= x >> 5; x += 39191132u;
    x ^= x << 11; x ^= x >> 6; x += 39199051u;
    x ^= x << 12; x ^= x >> 7; x += 39206970u;
    x ^= x << 13; x ^= x >> 8; x += 39214889u;
    x ^= x << 1; x ^= x >> 9; x += 39222808u;
    x ^= x << 2; x ^= x >> 10; x += 39230727u;
    x ^= x << 3; x ^= x >> 11; x += 39238646u;
    x ^= x << 4; x ^= x >> 12; x += 39246565u;
    x ^= x << 5; x ^= x >> 13; x += 39254484u;
    x ^= x << 6; x ^= x >> 14; x += 39262403u;
    x ^= x << 7; x ^= x >> 15; x += 39270322u;
    x ^= x << 8; x ^= x >> 16; x += 39278241u;
    x ^= x << 9; x ^= x >> 17; x += 39286160u;
    x ^= x << 10; x ^= x >> 18; x += 39294079u;
    x ^= x << 11; x ^= x >> 19; x += 39301998u;
    x ^= x << 12; x ^= x >> 3; x += 39309917u;
    x ^= x << 13; x ^= x >> 4; x += 39317836u;
    x ^= x << 1; x ^= x >> 5; x += 39325755u;
    x ^= x << 2; x ^= x >> 6; x += 39333674u;
    x ^= x << 3; x ^= x >> 7; x += 39341593u;
    x ^= x << 4; x ^= x >> 8; x += 39349512u;
    x ^= x << 5; x ^= x >> 9; x += 39357431u;
    x ^= x << 6; x ^= x >> 10; x += 39365350u;
    x ^= x << 7; x ^= x >> 11; x += 39373269u;
    x ^= x << 8; x ^= x >> 12; x += 39381188u;
    x ^= x << 9; x ^= x >> 13; x += 39389107u;
    x ^= x << 10; x ^= x >> 14; x += 39397026u;
    x ^= x << 11; x ^= x >> 15; x += 39404945u;
    x ^= x << 12; x ^= x >> 16; x += 39412864u;
    x ^= x << 13; x ^= x >> 17; x += 39420783u;
    x ^= x << 1; x ^= x >> 18; x += 39428702u;
    x ^= x << 2; x ^= x >> 19; x += 39436621u;
    x ^= x << 3; x ^= x >> 3; x += 39444540u;
    x ^= x << 4; x ^= x >> 4; x += 39452459u;
    x ^= x << 5; x ^= x >> 5; x += 39460378u;
    x ^= x << 6; x ^= x >> 6; x += 39468297u;
    x ^= x << 7; x ^= x >> 7; x += 39476216u;
    x ^= x << 8; x ^= x >> 8; x += 39484135u;
    x ^= x << 9; x ^= x >> 9; x += 39492054u;
    x ^= x << 10; x ^= x >> 10; x += 39499973u;
    x ^= x << 11; x ^= x >> 11; x += 39507892u;
    x ^= x << 12; x ^= x >> 12; x += 39515811u;
    x ^= x << 13; x ^= x >> 13; x += 39523730u;
    x ^= x << 1; x ^= x >> 14; x += 39531649u;
    x ^= x << 2; x ^= x >> 15; x += 39539568u;
    x ^= x << 3; x ^= x >> 16; x += 39547487u;
    x ^= x << 4; x ^= x >> 17; x += 39555406u;
    x ^= x << 5; x ^= x >> 18; x += 39563325u;
    x ^= x << 6; x ^= x >> 19; x += 39571244u;
    x ^= x << 7; x ^= x >> 3; x += 39579163u;
    x ^= x << 8; x ^= x >> 4; x += 39587082u;
    return x;
}
[shader("pixel")][earlydepthstencil]
void FragmentTransparent(VertexOutput_0 input_1, bool isFrontFace_1 : SV_IsFrontFace)
{
    gSetGlobalBuffers_gOitCounter_0[7] = Pad(uint(input_1.hPos_0.x) + gPushConstants_0.frameIndex_0);
    gShadingViewId_0 = gPushConstants_0.viewId_0;
    gFragmentPixel_0 = uint2(input_1.hPos_0.xy);
    gFragmentShadowMask_0 = false;
    gFragmentGiNear_0 = false;
    gFragmentGiSides_0 = false;
    gFragmentEmitters_0 = false;
    float4 color_23 = ShadeFragment_0(input_1, isFrontFace_1, false);
    float _S2218 = color_23.w;
    if(_S2218 <= 0.0f)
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
    float _S2219 = saturate(_S2218);
    result_30.color_2 = PackR11G11B10_0(color_23.xyz * _S2219);
    result_30.alphaDepth_0 = (uint(_S2219 * 255.0f + 0.5f) << int(24)) | ((1065353216U - asuint(saturate(input_1.hPos_0.z))) >> int(6));
    result_30.next_0 = next_6;
    gSetGlobalBuffers_gOitNodes_0[node_3] = result_30;
    return;
}

