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

bool BvhOpaque_Accept_0(uint flags_5, uint firstIndex_2, float2 barycentrics_2)
{
    return true;
}

BvhHit_0 BvhTraceInstances_2(float3 origin_8, float3 direction_9, float tmax_5, bool anyHit_4, uint mask_2, out uint instance_4)
{
    instance_4 = 4294967295U;
    RayDesc ray_1;
    ray_1.Origin = origin_8;
    ray_1.TMin = 0.0f;
    ray_1.Direction = direction_9;
    ray_1.TMax = tmax_5;
    RayQuery<512U > query_1;
    uint _S174 = gPushConstants_0.frameIndex_0;
    uint _S175;
    if(anyHit_4)
    {
        _S175 = 4U;
    }
    else
    {
        _S175 = 0U;
    }
    query_1.TraceRayInline(gSetModelInstances_gBvhScene_0[_S174], _S175, mask_2, ray_1);
    for(;;)
    {
        bool _S176 = query_1.Proceed();
        if(_S176)
        {
        }
        else
        {
            break;
        }
        uint _S177 = query_1.CandidateInstanceID();
        uint _S178 = query_1.CandidateGeometryIndex();
        uint4 geometry_4 = BvhRayQueryGeometry_0(_S177, _S178);
        uint _S179 = geometry_4.x;
        uint _S180 = geometry_4.y;
        uint _S181 = query_1.CandidatePrimitiveIndex();
        uint _S182 = _S180 + _S181 * 3U;
        float2 _S183 = query_1.CandidateTriangleBarycentrics();
        if(BvhOpaque_Accept_0(_S179, _S182, _S183))
        {
            query_1.CommitNonOpaqueTriangleHit();
        }
    }
    uint _S184 = query_1.CommittedStatus();
    if(_S184 != 1U)
    {
        return BvhNothing_0(tmax_5);
    }
    uint _S185 = query_1.CommittedInstanceIndex();
    instance_4 = _S185;
    uint _S186 = query_1.CommittedInstanceID();
    uint _S187 = query_1.CommittedGeometryIndex();
    uint4 geometry_5 = BvhRayQueryGeometry_0(_S186, _S187);
    uint primitive_3 = query_1.CommittedPrimitiveIndex();
    uint _S188 = query_1.CommittedInstanceIndex();
    float3  corners_2[int(3)];
    BvhRayQueryCorners_0(_S188, geometry_5, primitive_3, corners_2);
    BvhHit_0 hit_8 = BvhNothing_0(tmax_5);
    float _S189 = query_1.CommittedRayT();
    hit_8.t_0 = _S189;
    float2 _S190 = query_1.CommittedTriangleBarycentrics();
    hit_8.barycentrics_0 = _S190;
    hit_8.primitive_0 = primitive_3;
    hit_8.flags_3 = geometry_5.x;
    hit_8.firstIndex_0 = geometry_5.y + primitive_3 * 3U;
    bool _S191 = BvhRayQueryMoving_0(_S185);
    hit_8.moves_0 = _S191;
    if(!_S191)
    {
        hit_8.modelInstance_0 = geometry_5.z;
    }
    hit_8.normalInstance_0 = geometry_5.w;
    float3 normal_9 = normalize(cross(corners_2[int(1)] - corners_2[int(0)], corners_2[int(2)] - corners_2[int(0)]));
    bool _S192 = (dot(normal_9, direction_9)) < 0.0f;
    hit_8.frontFace_0 = _S192;
    float3 _S193;
    if(_S192)
    {
        _S193 = normal_9;
    }
    else
    {
        _S193 = - normal_9;
    }
    hit_8.normal_2 = _S193;
    return hit_8;
}

static const float3  kOceanWaterSky_0[int(33)] = { float3(1.3330719470977783f, 4.8329548835754395f, 1.9439959526062012f), float3(1.2849639654159546f, 4.3966422080993652f, 1.8729480504989624f), float3(1.2414239645004272f, 4.0156621932983398f, 1.8045120239257812f), float3(1.2019809484481812f, 3.6814630031585693f, 1.7384079694747925f), float3(1.1662319898605347f, 3.3870730400085449f, 1.674394965171814f), float3(1.133823037147522f, 3.1267640590667725f, 1.6122620105743408f), float3(1.1044429540634155f, 2.8957939147949219f, 1.5518280267715454f), float3(1.0778219699859619f, 2.6902139186859131f, 1.4929330348968506f), float3(1.0537179708480835f, 2.5067129135131836f, 1.4354389905929565f), float3(1.0319199562072754f, 2.3424980640411377f, 1.3792200088500977f), float3(1.0122369527816772f, 2.195202112197876f, 1.3241690397262573f), float3(0.99450081586837769f, 2.0628080368041992f, 1.2701879739761353f), float3(0.97855997085571289f, 1.9435880184173584f, 1.2171909809112549f), float3(0.96427851915359497f, 1.8360559940338135f, 1.1650999784469604f), float3(0.95153367519378662f, 1.7389290332794189f, 1.1138459444046021f), float3(0.94021499156951904f, 1.6510930061340332f, 1.0633670091629028f), float3(0.93022221326828003f, 1.5715800523757935f, 1.013604998588562f), float3(0.92146408557891846f, 1.4995419979095459f, 0.96451109647750854f), float3(0.91385787725448608f, 1.434237003326416f, 0.91603738069534302f), float3(0.90732812881469727f, 1.3750120401382446f, 0.86814230680465698f), float3(0.901805579662323f, 1.3212900161743164f, 0.82078737020492554f), float3(0.89722722768783569f, 1.2725609540939331f, 0.77393770217895508f), float3(0.89353471994400024f, 1.2283740043640137f, 0.72756117582321167f), float3(0.890674889087677f, 1.188325047492981f, 0.68162840604782104f), float3(0.88859850168228149f, 1.1520539522171021f, 0.6361122727394104f), float3(0.8872603178024292f, 1.1192409992218018f, 0.59098809957504272f), float3(0.88661819696426392f, 1.0895969867706299f, 0.54623281955718994f), float3(0.88663357496261597f, 1.0628639459609985f, 0.50182527303695679f), float3(0.88727051019668579f, 1.0388079881668091f, 0.45774608850479126f), float3(0.88849562406539917f, 1.0172200202941895f, 0.41397708654403687f), float3(0.89027780294418335f, 0.99790799617767334f, 0.370501309633255f), float3(0.89258819818496704f, 0.9807010293006897f, 0.3273032009601593f), float3(0.89539998769760132f, 0.9654424786567688f, 0.28436830639839172f) };
struct GiRayHit_0
{
    float4 radiance_3;
    float distance_6;
    bool backface_2;
    bool unknown_0;
};

bool GiHitKnown_0(float3 radiance_4)
{
    return (radiance_4.x) >= 0.0f;
}

bool GiTraceBvh_0(GiData_0 walk_1, float3 origin_9, float3 direction_10, float far_0, float emissionReach_1, out GiRayHit_0 result_0, bool count_2, float lit_1)
{
    result_0.radiance_3 = float4(0.0f, 0.0f, 0.0f, 1.0f);
    result_0.distance_6 = far_0;
    result_0.backface_2 = false;
    result_0.unknown_0 = false;
    if(!GiTracesBvh_0(walk_1))
    {
        return false;
    }
    BvhHit_0 hit_9 = GiTraceTriangles_0(walk_1, origin_9, direction_10, far_0, false, true, count_2);
    if(!BvhHitSomething_0(hit_9))
    {
        return true;
    }
    result_0.distance_6 = hit_9.t_0;
    float3 hitAt_0 = origin_9 + direction_10 * hit_9.t_0;
    float3 emission_3;
    float3 radiance_5 = GiHitLitAt_0(walk_1, hitAt_0, hitAt_0, hit_9, origin_9, max(lit_1, 0.0f), emission_3, true, lit_1 >= 0.0f, true);
    result_0.unknown_0 = !GiHitKnown_0(radiance_5);
    float3 _S194 = (float3)0.0f;
    float3 _S195 = max(radiance_5, _S194);
    float3 radiance_6;
    if((hit_9.t_0) < emissionReach_1)
    {
        radiance_6 = max(_S195 - emission_3 * (1.0f - hit_9.t_0 * hit_9.t_0 / (emissionReach_1 * emissionReach_1)), _S194);
    }
    else
    {
        radiance_6 = _S195;
    }
    result_0.radiance_3 = float4(radiance_6, 0.0f);
    bool _S196;
    if(!hit_9.frontFace_0)
    {
        _S196 = ((hit_9.flags_3) & 1U) == 0U;
    }
    else
    {
        _S196 = false;
    }
    result_0.backface_2 = _S196;
    return true;
}

BvhHit_0 BvhTraceInstances_3(float3 origin_10, float3 direction_11, float tmax_6, bool anyHit_5, uint mask_3)
{
    uint instance_5;
    BvhHit_0 _S197 = BvhTraceInstances_2(origin_10, direction_11, tmax_6, anyHit_5, mask_3, instance_5);
    return _S197;
}

static const float  kSheenAlbedo_0[int(144)] = { 1.0f, 0.62300002574920654f, 0.14679999649524689f, 0.024100000038743019f, 0.0024000001139938831f, 9.9999997473787516e-05f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.81999999284744263f, 0.28769999742507935f, 0.080399997532367706f, 0.016499999910593033f, 0.0024000001139938831f, 0.00019999999494757503f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0.64230000972747803f, 0.35490000247955322f, 0.17880000174045563f, 0.083300001919269562f, 0.035500001162290573f, 0.013500000350177288f, 0.00419999985024333f, 0.0010000000474974513f, 9.9999997473787516e-05f, 0.0f, 1.0f, 0.97850000858306885f, 0.67750000953674316f, 0.45080000162124634f, 0.28819999098777771f, 0.17900000512599945f, 0.10700000077486038f, 0.060699999332427979f, 0.031700000166893005f, 0.014399999752640724f, 0.0049000000581145287f, 0.000699999975040555f, 0.98009997606277466f, 0.83160001039505005f, 0.61779999732971191f, 0.44940000772476196f, 0.32179999351501465f, 0.22740000486373901f, 0.15729999542236328f, 0.10610000044107437f, 0.068199999630451202f, 0.040399998426437378f, 0.020500000566244125f, 0.0070000002160668373f, 0.78039997816085815f, 0.69279998540878296f, 0.53609997034072876f, 0.41150000691413879f, 0.31529998779296875f, 0.24009999632835388f, 0.18039999902248383f, 0.1339000016450882f, 0.0966000035405159f, 0.066100001335144043f, 0.041200000792741776f, 0.0210999995470047f, 0.62959998846054077f, 0.57330000400543213f, 0.45500001311302185f, 0.36250001192092896f, 0.2906000018119812f, 0.23240000009536743f, 0.18440000712871552f, 0.14560000598430634f, 0.11309999972581863f, 0.085000000894069672f, 0.060100000351667404f, 0.038100000470876694f, 0.51569998264312744f, 0.4747999906539917f, 0.38330000638961792f, 0.31400001049041748f, 0.25979998707771301f, 0.21500000357627869f, 0.17720000445842743f, 0.14630000293254852f, 0.11990000307559967f, 0.096100002527236938f, 0.074100002646446228f, 0.053399998694658279f, 0.4309999942779541f, 0.39710000157356262f, 0.32440000772476196f, 0.27140000462532043f, 0.22980000078678131f, 0.19490000605583191f, 0.16519999504089355f, 0.14100000262260437f, 0.12020000070333481f, 0.10119999945163727f, 0.083099998533725739f, 0.065200001001358032f, 0.37040001153945923f, 0.33959999680519104f, 0.28009998798370361f, 0.23790000379085541f, 0.20489999651908875f, 0.17710000276565552f, 0.15320000052452087f, 0.13410000503063202f, 0.11779999732971191f, 0.10300000011920929f, 0.088600002229213715f, 0.074100002646446228f, 0.33059999346733093f, 0.30189999938011169f, 0.25099998712539673f, 0.21559999883174896f, 0.18799999356269836f, 0.1648000031709671f, 0.14480000734329224f, 0.12909999489784241f, 0.1160999983549118f, 0.10440000146627426f, 0.093099996447563171f, 0.081699997186660767f, 0.31040000915527344f, 0.2840999960899353f, 0.23810000717639923f, 0.20640000700950623f, 0.18170000612735748f, 0.16089999675750732f, 0.14309999346733093f, 0.12939999997615814f, 0.11829999834299088f, 0.10859999805688858f, 0.099399998784065247f, 0.090199999511241913f };
static uint gShadingViewId_0;

static uint2 gFragmentPixel_0;

static bool gFragmentShadowMask_0;

static bool gFragmentGiNear_0;

static bool gFragmentGiSides_0 = false;

static bool gFragmentEmitters_0;

float4 FirstTexCoordDerivatives_0(float2 uv_1)
{
    return float4(ddx(uv_1), ddy(uv_1));
}

float OceanFoamDrawn_0(float windSpeed_0)
{
    return saturate((windSpeed_0 - 12.0f) / 16.0f);
}

uint3 OceanPcg3d_0(uint3 v_3)
{
    uint3 _S198 = v_3 * 1664525U + 1013904223U;
    uint3 _S199 = _S198;
    _S199[int(0)] = _S199[int(0)] + _S198.y * _S198.z;
    _S199[int(1)] = _S199[int(1)] + _S199.z * _S199.x;
    _S199[int(2)] = _S199[int(2)] + _S199.x * _S199.y;
    uint3 _S200 = _S199 ^ (_S199 >> 16U);
    _S199 = _S200;
    _S199[int(0)] = _S199[int(0)] + _S200.y * _S200.z;
    _S199[int(1)] = _S199[int(1)] + _S199.z * _S199.x;
    _S199[int(2)] = _S199[int(2)] + _S199.x * _S199.y;
    return _S199;
}

float OceanPhase_0(float omega_0, uint timeSteps_1, float timeRest_1)
{
    uint n_1 = uint(omega_0 * 10430.3779296875f + 0.5f);
    return frac(float((n_1 * timeSteps_1) & 1048575U) * 9.5367431640625e-07f + float(n_1) * timeRest_1);
}

float2 OceanFoamNoise_0(float2 at_3, uint seed_0, float swirl_0, uint timeSteps_2, float timeRest_2)
{
    float2 cell_0 = floor(at_3);
    float2 local_0 = at_3 - cell_0;
    int2 _S201 = int2(cell_0);
    float2 blend_1 = local_0 * local_0 * local_0 * (local_0 * (local_0 * 6.0f - 15.0f) + 10.0f);
    float2  values_0[int(4)];
    uint3 hash_0 = OceanPcg3d_0(uint3(asuint(_S201), seed_0));
    float2 angles_0 = float2((hash_0.xy) >> 8U) * 3.74507038714000373e-07f;
    bool _S202 = swirl_0 > 0.0f;
    float _S203;
    float2 angles_1;
    if(_S202)
    {
        float rate_0 = swirl_0 * (float((hash_0.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_0 < 0.0f)
        {
            _S203 = -2.0f;
        }
        else
        {
            _S203 = 2.0f;
        }
        angles_1 = angles_0 + _S203 * 3.1415927410125732f * OceanPhase_0(abs(rate_0), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_0;
    }
    float _S204 = angles_1.x;
    float _S205 = angles_1.y;
    values_0[0U] = float2(dot(float2(cos(_S204), sin(_S204)), local_0), dot(float2(cos(_S205), sin(_S205)), local_0));
    int2 offset_1 = int2(int(1), int(0));
    uint3 hash_1 = OceanPcg3d_0(uint3(asuint(_S201 + offset_1), seed_0));
    float2 angles_2 = float2((hash_1.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S202)
    {
        float rate_1 = swirl_0 * (float((hash_1.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_1 < 0.0f)
        {
            _S203 = -2.0f;
        }
        else
        {
            _S203 = 2.0f;
        }
        angles_1 = angles_2 + _S203 * 3.1415927410125732f * OceanPhase_0(abs(rate_1), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_2;
    }
    float2 toward_0 = local_0 - float2(offset_1);
    float _S206 = angles_1.x;
    float _S207 = angles_1.y;
    values_0[1U] = float2(dot(float2(cos(_S206), sin(_S206)), toward_0), dot(float2(cos(_S207), sin(_S207)), toward_0));
    int2 offset_2 = int2(int(0), int(1));
    uint3 hash_2 = OceanPcg3d_0(uint3(asuint(_S201 + offset_2), seed_0));
    float2 angles_3 = float2((hash_2.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S202)
    {
        float rate_2 = swirl_0 * (float((hash_2.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_2 < 0.0f)
        {
            _S203 = -2.0f;
        }
        else
        {
            _S203 = 2.0f;
        }
        angles_1 = angles_3 + _S203 * 3.1415927410125732f * OceanPhase_0(abs(rate_2), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_3;
    }
    float2 toward_1 = local_0 - float2(offset_2);
    float _S208 = angles_1.x;
    float _S209 = angles_1.y;
    values_0[2U] = float2(dot(float2(cos(_S208), sin(_S208)), toward_1), dot(float2(cos(_S209), sin(_S209)), toward_1));
    int2 offset_3 = int2(int(1), int(1));
    uint3 hash_3 = OceanPcg3d_0(uint3(asuint(_S201 + offset_3), seed_0));
    float2 angles_4 = float2((hash_3.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S202)
    {
        float rate_3 = swirl_0 * (float((hash_3.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_3 < 0.0f)
        {
            _S203 = -2.0f;
        }
        else
        {
            _S203 = 2.0f;
        }
        angles_1 = angles_4 + _S203 * 3.1415927410125732f * OceanPhase_0(abs(rate_3), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_4;
    }
    float2 toward_2 = local_0 - float2(offset_3);
    float _S210 = angles_1.x;
    float _S211 = angles_1.y;
    values_0[3U] = float2(dot(float2(cos(_S210), sin(_S210)), toward_2), dot(float2(cos(_S211), sin(_S211)), toward_2));
    float2 _S212 = (float2)blend_1.x;
    return lerp(lerp(values_0[int(0)], values_0[int(1)], _S212), lerp(values_0[int(2)], values_0[int(3)], _S212), (float2)blend_1.y);
}

float2 OceanFoamNoise_1(float2 at_4, uint seed_1)
{
    return OceanFoamNoise_0(at_4, seed_1, 0.0f, 0U, 0.0f);
}

float2 OceanFoamRagged_0(float2 place_1)
{
    float _S213 = place_1.x;
    float _S214 = place_1.y;
    return place_1 + 0.40000000596046448f * (OceanFoamNoise_1(place_1, 24U) + OceanFoamNoise_1(3.0f * float2(0.80000001192092896f * _S213 - 0.60000002384185791f * _S214, 0.60000002384185791f * _S213 + 0.80000001192092896f * _S214), 25U) / 3.0f);
}

struct OceanTiles_0
{
    int2  corners_3[int(3)];
    float2  offsets_0[int(3)];
    float3 weights_0;
    float3 gradientsX_0;
    float3 gradientsZ_0;
};

OceanTiles_0 OceanTilesAt_0(float2 place_2, uint cascade_0, float size_3)
{
    float unit_0 = size_3 / 0.81649661064147949f;
    float2 at_5 = place_2 / unit_0;
    float2 skewed_0 = at_5 + (at_5.x + at_5.y) * 0.3660254180431366f;
    float2 cell_1 = floor(skewed_0);
    float2 f_0 = skewed_0 - cell_1;
    OceanTiles_0 tiles_0;
    int2 _S215 = int2(cell_1);
    tiles_0.corners_3[int(0)] = _S215;
    int2 _S216;
    if((f_0.x) >= (f_0.y))
    {
        _S216 = int2(int(1), int(0));
    }
    else
    {
        _S216 = int2(int(0), int(1));
    }
    tiles_0.corners_3[int(1)] = _S215 + _S216;
    tiles_0.corners_3[int(2)] = _S215 + int2(int(1), int(1));
    float3 weights_1;
    float3 gradientsX_1;
    float3 gradientsZ_1;
    float2 _S217 = float2(tiles_0.corners_3[0U]);
    float2 d_0 = at_5 - (_S217 - (_S217.x + _S217.y) * 0.21132487058639526f);
    float _S218 = max(1.0f - dot(d_0, d_0) / 0.42666670680046082f, 0.0f);
    weights_1[0U] = _S218 * _S218 * _S218;
    float _S219 = 0.42666670680046082f * unit_0;
    float2 gradient_0 = -6.0f * _S218 * _S218 / _S219 * d_0;
    gradientsX_1[0U] = gradient_0.x;
    gradientsZ_1[0U] = gradient_0.y;
    uint _S220 = cascade_0 + 2654435769U;
    tiles_0.offsets_0[0U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[0U]), _S220)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S221 = float2(tiles_0.corners_3[1U]);
    float2 d_1 = at_5 - (_S221 - (_S221.x + _S221.y) * 0.21132487058639526f);
    float _S222 = max(1.0f - dot(d_1, d_1) / 0.42666670680046082f, 0.0f);
    weights_1[1U] = _S222 * _S222 * _S222;
    float2 gradient_1 = -6.0f * _S222 * _S222 / _S219 * d_1;
    gradientsX_1[1U] = gradient_1.x;
    gradientsZ_1[1U] = gradient_1.y;
    tiles_0.offsets_0[1U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[1U]), _S220)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S223 = float2(tiles_0.corners_3[2U]);
    float2 d_2 = at_5 - (_S223 - (_S223.x + _S223.y) * 0.21132487058639526f);
    float _S224 = max(1.0f - dot(d_2, d_2) / 0.42666670680046082f, 0.0f);
    weights_1[2U] = _S224 * _S224 * _S224;
    float2 gradient_2 = -6.0f * _S224 * _S224 / _S219 * d_2;
    gradientsX_1[2U] = gradient_2.x;
    gradientsZ_1[2U] = gradient_2.y;
    tiles_0.offsets_0[2U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[2U]), _S220)).xy) >> 8U) * 5.9604644775390625e-08f;
    float n_2 = sqrt(dot(weights_1, weights_1));
    float3 _S225 = weights_1 / n_2;
    tiles_0.weights_0 = _S225;
    tiles_0.gradientsX_0 = (gradientsX_1 - _S225 * (dot(weights_1, gradientsX_1) / n_2)) / n_2;
    tiles_0.gradientsZ_0 = (gradientsZ_1 - _S225 * (dot(weights_1, gradientsZ_1) / n_2)) / n_2;
    return tiles_0;
}

float2 OceanFoamRaggedTexels_0(float2 place_3, float texel_0, uint cascade_1)
{
    float cell_2 = 1.2000000476837158f * texel_0;
    if(cell_2 <= 3.0f)
    {
        return (float2)0.0f;
    }
    float _S226 = place_3.x;
    float _S227 = place_3.y;
    return texel_0 * OceanFoamNoise_1(float2(0.80000001192092896f * _S226 - 0.60000002384185791f * _S227, 0.60000002384185791f * _S226 + 0.80000001192092896f * _S227) / cell_2, 48U + cascade_1);
}

float4 OceanCatmullRom_0(Texture2D<float4 > image_0, SamplerState wrap_0, float2 uv_2)
{
    float2 position_6 = frac(uv_2) * 256.0f;
    float2 center_0 = floor(position_6 - 0.5f) + 0.5f;
    float2 f_1 = position_6 - center_0;
    float2 _S228 = 0.5f * f_1;
    float2 w0_0 = f_1 * (-0.5f + f_1 * (1.0f - _S228));
    float2 _S229 = f_1 * f_1;
    float2 _S230 = 1.5f * f_1;
    float2 w2_0 = f_1 * (0.5f + f_1 * (2.0f - _S230));
    float2 w3_0 = _S229 * (-0.5f + _S228);
    float2 w12_0 = 1.0f + _S229 * (-2.5f + _S230) + w2_0;
    float2 at0_0 = (center_0 - 1.0f) / 256.0f;
    float2 at12_0 = (center_0 + w2_0 / w12_0) / 256.0f;
    float2 at3_0 = (center_0 + 2.0f) / 256.0f;
    float _S231 = at12_0.x;
    float _S232 = w12_0.x;
    float _S233 = _S232 * w0_0.y;
    float _S234 = at12_0.y;
    float _S235 = w12_0.y;
    float _S236 = w0_0.x * _S235;
    float _S237 = _S232 * _S235;
    float _S238 = w3_0.x * _S235;
    float _S239 = _S232 * w3_0.y;
    return (image_0.SampleLevel(wrap_0, float2(_S231, at0_0.y), 0.0f) * _S233 + image_0.SampleLevel(wrap_0, float2(at0_0.x, _S234), 0.0f) * _S236 + image_0.SampleLevel(wrap_0, at12_0, 0.0f) * _S237 + image_0.SampleLevel(wrap_0, float2(at3_0.x, _S234), 0.0f) * _S238 + image_0.SampleLevel(wrap_0, float2(_S231, at3_0.y), 0.0f) * _S239) / (_S233 + _S236 + _S237 + _S238 + _S239);
}

struct OceanPixelCopy_0
{
    float4 displacement_0;
    float4 slopes_0;
    float dxz_0;
    float3 covariance_0;
    float4 across_0;
};

OceanPixelCopy_0 OceanPixelCopyAt_0(uint displacementImage_0, uint cascade_2, SamplerState wrap_1, float2 uv_3, float2 dx_0, float2 dy_0, float texels_0, float smooth_0)
{
    OceanPixelCopy_0 copy_0;
    copy_0.displacement_0 = gSetGlobalTextures_gTextures_0[displacementImage_0].SampleGrad(wrap_1, uv_3, dx_0, dy_0);
    uint _S240 = 134U + cascade_2;
    float4 slopes_1 = gSetGlobalTextures_gTextures_0[_S240].SampleGrad(wrap_1, uv_3, dx_0, dy_0);
    uint _S241 = 138U + cascade_2;
    float4 moments_0 = gSetGlobalTextures_gTextures_0[_S241].SampleGrad(wrap_1, uv_3, dx_0, dy_0);
    float _S242 = slopes_1.x;
    float _S243 = slopes_1.y;
    copy_0.covariance_0 = texels_0 * float3(max(moments_0.x - _S242 * _S242, 0.0f), max(moments_0.y - _S243 * _S243, 0.0f), moments_0.z - _S242 * _S243);
    copy_0.across_0 = (float4)0.0f;
    if(texels_0 < 1.0f)
    {
        float2 _S244 = float2(0.001953125f, 0.0f);
        float2 alongX_0 = gSetGlobalTextures_gTextures_0[_S240].SampleLevel(wrap_1, uv_3 + _S244, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S240].SampleLevel(wrap_1, uv_3 - _S244, 0.0f).xy;
        float2 _S245 = float2(0.0f, 0.001953125f);
        float2 alongZ_0 = gSetGlobalTextures_gTextures_0[_S240].SampleLevel(wrap_1, uv_3 + _S245, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S240].SampleLevel(wrap_1, uv_3 - _S245, 0.0f).xy;
        float2 sideX_0 = dx_0 * 256.0f / max(length(dx_0) * 256.0f, 1.0f);
        float2 sideY_0 = dy_0 * 256.0f / max(length(dy_0) * 256.0f, 1.0f);
        copy_0.across_0 = sqrt(1.0f - texels_0) * float4(alongX_0 * sideX_0.x + alongZ_0 * sideX_0.y, alongX_0 * sideY_0.x + alongZ_0 * sideY_0.y);
    }
    copy_0.slopes_0 = slopes_1;
    float _S246 = moments_0.w;
    copy_0.dxz_0 = _S246;
    if(smooth_0 > 0.0f)
    {
        copy_0.slopes_0 = lerp(slopes_1, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S240], wrap_1, uv_3), (float4)smooth_0);
        copy_0.dxz_0 = lerp(_S246, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S241], wrap_1, uv_3).w, smooth_0);
    }
    return copy_0;
}

float4 OceanTileSlopes_0(float3 displacement_1, float2 gradient_3, out float dxz_1)
{
    float _S247 = displacement_1.x;
    float _S248 = gradient_3.y;
    float _S249 = displacement_1.z;
    float _S250 = gradient_3.x;
    dxz_1 = 0.5f * (_S247 * _S248 + _S249 * _S250);
    return float4(displacement_1.y * gradient_3, _S247 * _S250, _S249 * _S248);
}

float OceanJacobian_0(float3 derivatives_0)
{
    float _S251 = derivatives_0.z;
    return (1.0f + derivatives_0.x) * (1.0f + derivatives_0.y) - _S251 * _S251;
}

float OceanErfcScaled_0(float z_0)
{
    float t_3 = 1.0f / (1.0f + 0.32759109139442444f * z_0);
    return t_3 * (0.25482958555221558f + t_3 * (-0.2844967246055603f + t_3 * (1.421413779258728f + t_3 * (-1.453152060508728f + t_3 * 1.0614054203033447f))));
}

float OceanNormalCdf_0(float x_0)
{
    float z_1 = abs(x_0) * 0.70710676908493042f;
    float tail_0 = 0.5f * OceanErfcScaled_0(z_1) * exp(- z_1 * z_1);
    float _S252;
    if(x_0 < 0.0f)
    {
        _S252 = tail_0;
    }
    else
    {
        _S252 = 1.0f - tail_0;
    }
    return _S252;
}

float OceanNormalPdf_0(float x_1)
{
    return 0.39894229173660278f * exp(-0.5f * x_1 * x_1);
}

float2 OceanWhitecapShares_0(float threshold_0, float variance_0)
{
    float _S253 = max(variance_0, 9.99999993922529029e-09f);
    float s_0 = sqrt(_S253);
    if(threshold_0 <= 0.0f)
    {
        float tails_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S253) * 0.57735025882720947f;
        return float2(tails_0, (threshold_0 - 0.25f * _S253) * tails_0);
    }
    float r_0 = sqrt(threshold_0);
    float a_2 = (-2.0f * r_0 - 2.0f) / s_0;
    float _S254 = 2.0f * r_0;
    float b_1 = (_S254 - 2.0f) / s_0;
    float inside_0 = OceanNormalCdf_0(b_1) - OceanNormalCdf_0(a_2);
    float _S255 = r_0 + 1.0f;
    float left_1 = 0.5f * OceanErfcScaled_0((_S254 + 0.66666668653488159f) * 1.7320507764816284f / s_0 * 0.70710676908493042f) * exp(-2.0f * _S255 * _S255 / _S253);
    float upper_0 = (_S254 - 0.66666668653488159f) * 1.7320507764816284f / s_0;
    float right_0;
    if(upper_0 >= 0.0f)
    {
        float _S256 = r_0 - 1.0f;
        right_0 = 0.5f * OceanErfcScaled_0(upper_0 * 0.70710676908493042f) * exp(-2.0f * _S256 * _S256 / _S253);
    }
    else
    {
        right_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S253) * (1.0f - 0.5f * OceanErfcScaled_0(- upper_0 * 0.70710676908493042f) * exp(-0.5f * upper_0 * upper_0));
    }
    float tails_1 = (left_1 + right_0) * 0.57735025882720947f;
    return float2(saturate(inside_0 + tails_1), inside_0 + 0.5f * s_0 * ((1.0f - r_0) * OceanNormalPdf_0(a_2) - (1.0f + r_0) * OceanNormalPdf_0(b_1)) + (threshold_0 - 0.25f * _S253) * tails_1);
}

float OceanWhitecaps_0(float threshold_1, float jacobian_0, float variance_1)
{
    if(jacobian_0 <= 0.05000000074505806f)
    {
        float _S257;
        if(jacobian_0 < threshold_1)
        {
            _S257 = 1.0f;
        }
        else
        {
            _S257 = 0.0f;
        }
        return _S257;
    }
    float2 shares_0 = OceanWhitecapShares_0(threshold_1 - jacobian_0 + 1.0f, variance_1);
    return saturate(((jacobian_0 - 1.0f) * shares_0.x + shares_0.y) / jacobian_0);
}

float3 OceanSurfaceNormal_0(float4 slopes_2, float dxz_2, float2 place_4, float radius_0)
{
    return normalize(normalize(cross(float3(dxz_2, slopes_2.y, 1.0f + slopes_2.w), float3(1.0f + slopes_2.z, slopes_2.x, dxz_2))) + float3(place_4.x, 0.0f, place_4.y) / radius_0);
}

float4 OceanLobe_0(float3 covariance_1)
{
    float _S258 = covariance_1.x;
    float _S259 = covariance_1.y;
    float mean_1 = 0.5f * (_S258 + _S259);
    float difference_0 = 0.5f * (_S258 - _S259);
    float _S260 = covariance_1.z;
    float spread_0 = sqrt(difference_0 * difference_0 + _S260 * _S260);
    float _S261 = min(sqrt(2.0f * (mean_1 + spread_0)), 1.0f);
    float _S262 = min(sqrt(2.0f * max(mean_1 - spread_0, 0.0f)), 1.0f);
    float2 along_1;
    if(difference_0 >= 0.0f)
    {
        along_1 = float2(difference_0 + spread_0, _S260);
    }
    else
    {
        along_1 = float2(_S260, spread_0 - difference_0);
    }
    if((dot(along_1, along_1)) > 9.99999968265522539e-21f)
    {
        along_1 = normalize(along_1);
    }
    else
    {
        along_1 = float2(1.0f, 0.0f);
    }
    float strength_0;
    if(_S262 < 1.0f)
    {
        strength_0 = sqrt(saturate((_S261 - _S262) / (1.0f - _S262)));
    }
    else
    {
        strength_0 = 0.0f;
    }
    return float4(sqrt(_S262), strength_0, along_1);
}

float OceanNormalQuantile_0(float p_0)
{
    return 4.9099998474121094f * (pow(p_0, 0.14000000059604645f) - pow(1.0f - p_0, 0.14000000059604645f));
}

float OceanFoamGathered_0(float share_3, float3 crests_0)
{
    bool _S263;
    if(share_3 <= 0.0010000000474974513f)
    {
        _S263 = true;
    }
    else
    {
        _S263 = share_3 >= 0.99900001287460327f;
    }
    if(_S263)
    {
        return share_3;
    }
    float thick_0 = smoothstep(0.05000000074505806f, 0.15000000596046448f, share_3);
    float _S264 = thick_0 * thick_0;
    float3 _S265 = crests_0 * float3(thick_0, _S264, _S264);
    return OceanNormalCdf_0((OceanNormalQuantile_0(share_3) * sqrt(1.0f + _S265.z) - _S265.x) / sqrt(1.0f + _S265.y));
}

float2 OceanFoamDetail_0(float2 at_6, float footprint_0)
{
    float2 _S266 = at_6 / 0.60000002384185791f;
    float _S267 = 4.0f * footprint_0;
    float kept_4 = saturate(2.0f - _S267 / 0.60000002384185791f);
    float sum_0;
    if(kept_4 > 0.0f)
    {
        sum_0 = kept_4 * OceanFoamNoise_1(_S266, 32U).x;
    }
    else
    {
        sum_0 = 0.0f;
    }
    float _S268 = 1.0f - kept_4 * kept_4;
    float _S269 = _S266.x;
    float _S270 = _S266.y;
    float2 _S271 = 2.130000114440918f * float2(0.80000001192092896f * _S269 - 0.60000002384185791f * _S270, 0.60000002384185791f * _S269 + 0.80000001192092896f * _S270);
    float kept_5 = saturate(2.0f - _S267 / 0.28169015049934387f);
    if(kept_5 > 0.0f)
    {
        sum_0 = sum_0 + kept_5 * 0.80000001192092896f * OceanFoamNoise_1(_S271, 33U).x;
    }
    float faded_0 = _S268 + (1.0f - kept_5 * kept_5) * 0.80000001192092896f * 0.80000001192092896f;
    float _S272 = _S271.x;
    float _S273 = _S271.y;
    float2 _S274 = 2.130000114440918f * float2(0.80000001192092896f * _S272 - 0.60000002384185791f * _S273, 0.60000002384185791f * _S272 + 0.80000001192092896f * _S273);
    float kept_6 = saturate(2.0f - _S267 / 0.1322488933801651f);
    if(kept_6 > 0.0f)
    {
        sum_0 = sum_0 + kept_6 * 0.64000004529953003f * OceanFoamNoise_1(_S274, 34U).x;
    }
    float faded_1 = faded_0 + (1.0f - kept_6 * kept_6) * 0.64000004529953003f * 0.64000004529953003f;
    float _S275 = _S274.x;
    float _S276 = _S274.y;
    float2 _S277 = 2.130000114440918f * float2(0.80000001192092896f * _S275 - 0.60000002384185791f * _S276, 0.60000002384185791f * _S275 + 0.80000001192092896f * _S276);
    float kept_7 = saturate(2.0f - _S267 / 0.062088679522275925f);
    if(kept_7 > 0.0f)
    {
        sum_0 = sum_0 + kept_7 * 0.51200002431869507f * OceanFoamNoise_1(_S277, 35U).x;
    }
    float faded_2 = faded_1 + (1.0f - kept_7 * kept_7) * 0.51200002431869507f * 0.51200002431869507f;
    float _S278 = _S277.x;
    float _S279 = _S277.y;
    float2 _S280 = 2.130000114440918f * float2(0.80000001192092896f * _S278 - 0.60000002384185791f * _S279, 0.60000002384185791f * _S278 + 0.80000001192092896f * _S279);
    float kept_8 = saturate(2.0f - _S267 / 0.029149612411856651f);
    if(kept_8 > 0.0f)
    {
        sum_0 = sum_0 + kept_8 * 0.40960001945495605f * OceanFoamNoise_1(_S280, 36U).x;
    }
    float faded_3 = faded_2 + (1.0f - kept_8 * kept_8) * 0.40960001945495605f * 0.40960001945495605f;
    return float2(sum_0, faded_3 * 0.21570000052452087f * 0.21570000052452087f);
}

float OceanFoamDetailVariance_0()
{
    return 0.046526491641998291f * (1.0f - pow(0.64000004529953003f, 5.0f)) / 0.35999995470046997f;
}

float OceanFoamDissolve_0(float share_4, float2 detail_0)
{
    if(share_4 <= 0.0f)
    {
        return 0.0f;
    }
    float variance_2 = OceanFoamDetailVariance_0();
    float soft_0 = 0.25f * variance_2;
    return OceanNormalCdf_0((OceanNormalQuantile_0(min(share_4, 0.85000002384185791f)) * sqrt(variance_2 + soft_0) - detail_0.x) / sqrt(detail_0.y + soft_0));
}

float OceanLace_0(float2 at_7, float2 detail_1, float share_5, float2 look_1, float footprint_1, float drawn_1, uint timeSteps_3, float timeRest_3)
{
    float2 _S281 = at_7;
    if(share_5 <= 0.0f)
    {
        return 0.0f;
    }
    float2 widths_0 = float2(0.039999999105930328f, 0.019999999552965164f) * (1.0f + drawn_1);
    float2 threads_0 = widths_0 * 1.5189200639724731f / float2(0.69999998807907104f, 0.25f);
    float all_0 = 1.0f - (1.0f - threads_0.x) * (1.0f - threads_0.y);
    float densest_0 = lerp(0.60000002384185791f, 0.89999997615814209f, drawn_1);
    float2 patches_0;
    if(drawn_1 > 0.0f)
    {
        float2 bends_0 = float2(_S281.x / 5.0f, _S281.y) / 1.1000000238418579f;
        _S281[int(1)] = _S281[int(1)] + 0.80000001192092896f * look_1.y * drawn_1 * (OceanFoamNoise_1(bends_0, 26U).x + OceanFoamNoise_1(3.0f * bends_0, 27U).x / 3.0f);
        float2 _S282 = float2(_S281.x / 6.0f, _S281.y);
        _S281[int(0)] = _S281[int(0)] / (1.0f + 20.0f * drawn_1);
        float _S283 = 4.0f * footprint_1;
        float kept_9 = saturate(2.0f - _S283 / 1.1000000238418579f);
        float sum_1;
        if(kept_9 > 0.0f)
        {
            sum_1 = kept_9 * OceanFoamNoise_0(_S282 / 1.1000000238418579f, 28U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        else
        {
            sum_1 = 0.0f;
        }
        float _S284 = 1.0f - kept_9 * kept_9;
        float kept_10 = saturate(2.0f - _S283 / 0.34999999403953552f);
        if(kept_10 > 0.0f)
        {
            sum_1 = sum_1 + kept_10 * 0.80000001192092896f * OceanFoamNoise_0(_S282 / 0.34999999403953552f, 29U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        float faded_4 = _S284 + (1.0f - kept_10 * kept_10) * 0.80000001192092896f * 0.80000001192092896f;
        float gathered_0 = 0.80000001192092896f * drawn_1;
        float _S285 = 1.0f - gathered_0;
        float _S286 = gathered_0 * (OceanFoamDetailVariance_0() / 0.076303452253341675f);
        patches_0 = float2(sqrt(_S285) * detail_1.x + sqrt(_S286) * sum_1, _S285 * detail_1.y + _S286 * faded_4 * 0.21570000052452087f * 0.21570000052452087f);
    }
    else
    {
        patches_0 = detail_1;
    }
    float patch_0 = OceanFoamDissolve_0(min(share_5 / all_0, densest_0), patches_0);
    if(patch_0 <= 0.0f)
    {
        return 0.0f;
    }
    float _S287 = all_0 * densest_0;
    float _S288 = clamp(share_5 / _S287, 1.0f, 2.0f);
    float _S289 = look_1.x * (0.5f + 3.0f * drawn_1 * (1.0f - saturate(share_5 / _S287)));
    float2 cells_0 = _S281 / 0.69999998807907104f;
    float _S290 = look_1.y * lerp(0.80000001192092896f, 0.30000001192092896f, drawn_1);
    float _S291 = 0.60000002384185791f * detail_1.x;
    float noise_0 = abs(OceanFoamNoise_0(cells_0 + _S290 * OceanFoamNoise_0(cells_0, 16U, 0.80000001192092896f, timeSteps_3, timeRest_3), 40U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S291);
    float halfWidth_0 = 0.5f * widths_0[0U] * 1.3142857551574707f * _S288;
    float _S292 = _S289 * _S289;
    float _S293 = 0.25f * footprint_1 * footprint_1;
    float _S294 = max(sqrt(_S292 * halfWidth_0 * halfWidth_0 + _S293 * 1.3142857551574707f * 1.3142857551574707f), 9.99999997475242708e-07f);
    float _S295 = 4.0f * footprint_1;
    float2 cells_1 = _S281 / 0.25f;
    float noise_1 = abs(OceanFoamNoise_0(cells_1 + _S290 * OceanFoamNoise_0(cells_1, 17U, 0.80000001192092896f, timeSteps_3, timeRest_3), 41U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S291);
    float halfWidth_1 = 0.5f * widths_0[1U] * 3.6800000667572021f * _S288;
    float _S296 = max(sqrt(_S292 * halfWidth_1 * halfWidth_1 + _S293 * 3.6800000667572021f * 3.6800000667572021f), 9.99999997475242708e-07f);
    return patch_0 * (1.0f - (1.0f - saturate(lerp(threads_0[0U] * _S288, OceanNormalCdf_0((halfWidth_0 - noise_0) / _S294) - OceanNormalCdf_0((- halfWidth_0 - noise_0) / _S294), saturate(2.0f - _S295 / 0.69999998807907104f)))) * (1.0f - saturate(lerp(threads_0[1U] * _S288, OceanNormalCdf_0((halfWidth_1 - noise_1) / _S296) - OceanNormalCdf_0((- halfWidth_1 - noise_1) / _S296), saturate(2.0f - _S295 / 0.25f)))));
}

float OceanFoam_0(float2 place_5, float2 wind_1, float scale_0, float dense_0, float lace_0, float streaks_0, float2 look_2, float footprint_2, uint timeSteps_4, float timeRest_4)
{
    bool _S297;
    if(dense_0 <= 0.0f)
    {
        _S297 = lace_0 <= 0.0f;
    }
    else
    {
        _S297 = false;
    }
    if(_S297)
    {
        _S297 = streaks_0 <= 0.0f;
    }
    else
    {
        _S297 = false;
    }
    if(_S297)
    {
        return 0.0f;
    }
    float2 at_8 = float2(dot(place_5, wind_1) / 1.5f, wind_1.x * place_5.y - wind_1.y * place_5.x) / scale_0;
    float _S298 = footprint_2 / scale_0;
    float2 detail_2 = OceanFoamDetail_0(at_8, _S298);
    float bare_0 = (1.0f - OceanFoamDissolve_0(dense_0, detail_2)) * (1.0f - 0.69999998807907104f * OceanLace_0(at_8, detail_2, lace_0, look_2, _S298, 0.0f, timeSteps_4, timeRest_4));
    float bare_1;
    if(streaks_0 > 0.0f)
    {
        bare_1 = bare_0 * (1.0f - 0.69999998807907104f * OceanLace_0(at_8, detail_2, streaks_0, look_2, _S298, 1.0f, timeSteps_4, timeRest_4));
    }
    else
    {
        bare_1 = bare_0;
    }
    return 1.0f - bare_1;
}

struct OceanPixel_0
{
    float3 normal_10;
    float roughness_7;
    float anisotropy_1;
    float2 along_2;
    float foam_0;
    float bubbles_0;
    float3 up_0;
    float wide_0;
};

bool OceanBreaks_0(uint _S299, int _S300, uint _S301)
{
    StructuredBuffer<OceanData_0 > _S302 = gSetModelInstances_gOceanData_0[_S299];
    bool _S303;
    if(_S301 < 3U)
    {
        _S303 = (_S302[_S300].waves_0.bandLow_0[_S301]) < (_S302[_S300].whitecapWaveNumber_0);
    }
    else
    {
        _S303 = false;
    }
    return _S303;
}

uint OceanWhitecapCut_0(uint _S304, int _S305)
{
    StructuredBuffer<OceanData_0 > _S306 = gSetModelInstances_gOceanData_0[_S304];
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
        bool _S307;
        if(OceanBreaks_0(_S304, _S305, cascade_3))
        {
            _S307 = (_S306[_S305].whitecapWaveNumber_0) < (_S306[_S305].waves_0.bandHigh_0[cascade_3]);
        }
        else
        {
            _S307 = false;
        }
        if(_S307)
        {
            return cascade_3;
        }
        cascade_3 = cascade_3 + 1U;
    }
    return 4U;
}

OceanPixel_0 OceanPixelAt_0(float2 place_6)
{
    float4 _S308;
    float2 _S309;
    float2 _S310;
    float2 _S311;
    float2 _S312;
    float2 _S313;
    float _S314;
    float4 _S315;
    float2 raggedTexels_0;
    float3 _S316;
    float2 shorter_0;
    bool _S317;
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
    float3 beyond_0;
    float under_1;
    float _S318;
    float _S319;
    float _S320;
    float _S321;
    float _S322;
    float3 _S323;
    float _S324;
    float _S325;
    float _S326;
    float _S327;
    float _S328;
    float3 _S329;
    float _S330;
    float _S331;
    float _S332;
    float _S333;
    float _S334;
    float3 _S335;
    float _S336;
    float _S337;
    float _S338;
    float _S339;
    float _S340;
    uint frameIndex_2 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S341 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float4 derivatives_1 = FirstTexCoordDerivatives_0(place_6) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0)));
    float4 _S342 = (float4)0.0f;
    OceanWaves_0 _S343 = _S341[int(0)].waves_0;
    float2 wind_2 = _S341[int(0)].waves_0.wind_0.xy;
    float4 _S344 = _S341[int(0)].surface_0;
    float _S345 = _S341[int(0)].surface_0.z;
    float _S346 = _S341[int(0)].surface_0.w;
    float _S347 = wind_2.x;
    float _S348 = wind_2.y;
    float3 _S349 = 0.5f * _S345 * (1.0f - _S346) * float3(1.0f, 1.0f, 0.0f) + _S345 * _S346 * float3(_S347 * _S347, _S348 * _S348, _S347 * _S348);
    float2 _S350 = (float2)0.0f;
    float _S351 = max(OceanFoamDrawn_0(_S341[int(0)].waves_0.wind_0.z), _S341[int(0)].foamTrailStreaks_0);
    float2 raggedTexels_1 = OceanFoamRagged_0(place_6);
    uint _S352 = 126U + _S341[int(0)].parity_0 * 4U;
    uint _S353 = OceanWhitecapCut_0(gPushConstants_0.frameIndex_0, int(0));
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S308 = _S343.cascadeSizes_0;
                float2 _S354 = place_6 / _S343.cascadeSizes_0[0U];
                float2 _S355 = derivatives_1.xy;
                _S309 = _S355;
                float2 dx_1 = _S355 / _S343.cascadeSizes_0[0U];
                float2 _S356 = derivatives_1.zw;
                _S310 = _S356;
                float2 dy_1 = _S356 / _S343.cascadeSizes_0[0U];
                float wide_1 = sqrt(max(dot(dx_1, dx_1), dot(dy_1, dy_1))) * 256.0f;
                float _S357 = saturate(wide_1 - 1.0f);
                float _S358 = saturate(2.0f - 2.0f * wide_1);
                OceanTiles_0 _S359 = OceanTilesAt_0(place_6, 0U, _S343.cascadeSizes_0[0U]);
                bool _S360 = OceanBreaks_0(frameIndex_2, int(0), 0U);
                float2 alongStill_0 = wind_2 * 0.0078125f;
                _S311 = alongStill_0;
                float2 _S361 = float2(- _S348, _S347);
                _S312 = _S361;
                float2 acrossStill_0 = _S361 / 256.0f;
                float longer_0 = 1.0f + 5.0f * _S351;
                float2 _S362 = alongStill_0 * longer_0;
                _S313 = _S362;
                float _S363 = sqrt(longer_0);
                _S314 = _S363;
                float2 _S364 = acrossStill_0 / _S363;
                float4 _S365 = _S341[int(0)].breakingSpeeds_0;
                _S315 = _S341[int(0)].breakingSpeeds_0;
                float2 _S366 = wind_2 * (0.62831854820251465f * _S341[int(0)].breakingSpeeds_0[0U] * _S341[int(0)].breakingSpeeds_0[0U] / (9.8100004196166992f * _S343.cascadeSizes_0[0U]));
                if(_S360)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S343.cascadeSizes_0[0U] / 256.0f, 0U) - wind_2 * (_S341[int(0)].breakLead_0 * _S365[0U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S367 = dx_1 * max(1.0f, 0.00390625f / max(length(dx_1), 9.999999960041972e-13f));
                float2 _S368 = dy_1 * max(1.0f, 0.00390625f / max(length(dy_1), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S316 = _S359.weights_0;
                            if((_S359.weights_0[0U]) <= 0.0f)
                            {
                                slopes_3 = _S342;
                                dxz_3 = 0.0f;
                                covariance_2 = _S349;
                                slopesAcross_0 = _S342;
                                shorter_0 = _S350;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            float2 _S369 = _S354 + _S359.offsets_0[0U];
                            OceanPixelCopy_0 copy_1 = OceanPixelCopyAt_0(_S352, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S369, dx_1, dy_1, _S357, _S358);
                            float4 _S370 = _S359.weights_0[0U] * copy_1.slopes_0;
                            float tileDxz_0;
                            float4 _S371 = OceanTileSlopes_0(copy_1.displacement_0.xyz, float2(_S359.gradientsX_0[0U], _S359.gradientsZ_0[0U]), tileDxz_0);
                            float4 _S372 = _S370 + _S371;
                            float _S373 = _S359.weights_0[0U] * copy_1.dxz_0 + tileDxz_0;
                            float _S374 = _S359.weights_0[0U] * _S359.weights_0[0U];
                            float3 covariance_3 = _S349 + _S374 * copy_1.covariance_0;
                            float4 _S375 = _S359.weights_0[0U] * copy_1.across_0;
                            if(!_S360)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 0U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_0 = float2(copy_1.slopes_0.z + copy_1.slopes_0.w, copy_1.displacement_0.w);
                                if(_S360)
                                {
                                    float4 longer_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S369, dx_1, dy_1);
                                    float _S376 = longer_1.x + longer_1.y;
                                    float2 _S377 = divergence_0 - float2(_S376, longer_1.w);
                                    divergence_0 = _S377;
                                    divergence_0[int(1)] = divergence_0[int(1)] - 2.0f * _S376 * _S377.x;
                                }
                                shorter_0 = float2(_S359.weights_0[0U] * divergence_0.x, _S374 * max(divergence_0.y - divergence_0.x * divergence_0.x, 0.0f));
                            }
                            else
                            {
                                shorter_0 = _S350;
                            }
                            if(_S360)
                            {
                                float2 at_9 = raggedTexels_0 / _S343.cascadeSizes_0[0U] + _S359.offsets_0[0U];
                                bool _S378 = 0U == _S353;
                                if(_S378)
                                {
                                    slopes_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, _S367, _S368);
                                }
                                else
                                {
                                    slopes_3 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, _S367, _S368).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, _S367, _S368).w, gSetGlobalTextures_gTextures_0[_S352].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, _S367, _S368).w);
                                }
                                float divergence_1 = slopes_3.x + slopes_3.y;
                                float _S379 = max(slopes_3.w - divergence_1 * divergence_1, 0.0f);
                                float _S380 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_0 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(slopes_3.xyz), _S379);
                                if(_S378)
                                {
                                    covariance_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9 + _S366, _S367, _S368).xyz;
                                }
                                else
                                {
                                    float2 _S381 = at_9 + _S366;
                                    covariance_2 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S381, _S367, _S368).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S381, _S367, _S368).w);
                                }
                                float front_0 = whitecap_0 * (1.0f - OceanWhitecaps_0(_S380, OceanJacobian_0(covariance_2), _S379));
                                float4 plain_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, dx_1, dy_1);
                                float fresh_0 = plain_0.z;
                                float2 spread_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, dx_1 + _S362 * 2.0f, dy_1 + _S364 * 2.0f).xy;
                                float old_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, dx_1 + _S362 * 6.0f, dy_1 + _S364 * 6.0f).w;
                                float _S382 = plain_0.x - fresh_0;
                                float _S383 = 1.0f - _S351;
                                float wake_0 = fresh_0 + _S382 * _S383;
                                float _S384 = _S374 * (1.0f - (1.0f - (front_0 + 0.69999998807907104f * (whitecap_0 - front_0))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_0));
                                float _S385 = spread_1.y;
                                float _S386 = _S374 * saturate(0.30000001192092896f * wake_0 + _S383 * (_S385 + old_0));
                                float _S387 = _S374 * saturate(_S351 * (_S382 + _S385 + old_0));
                                float _S388 = _S374 * max(whitecap_0, fresh_0);
                                float _S389 = spread_1.x;
                                if(_S351 > 0.0f)
                                {
                                    dxz_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_9, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    dxz_3 = _S389;
                                }
                                float _S390 = _S374 * max(whitecap_0 * whitecap_0, dxz_3 * dxz_3);
                                dxz_3 = _S384;
                                dense_1 = _S386;
                                lace_1 = _S387;
                                streaks_1 = _S388;
                                newest_0 = _S390;
                            }
                            else
                            {
                                dxz_3 = 0.0f;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                            }
                            float _S391 = dxz_3;
                            float _S392 = dense_1;
                            float _S393 = lace_1;
                            float _S394 = streaks_1;
                            float _S395 = newest_0;
                            slopes_3 = _S372;
                            dxz_3 = _S373;
                            covariance_2 = covariance_3;
                            slopesAcross_0 = _S375;
                            dense_1 = _S391;
                            lace_1 = _S392;
                            streaks_1 = _S393;
                            newest_0 = _S394;
                            bubbles_1 = _S395;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S396 = _S316;
                            if((_S316[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S397 = _S354 + _S359.offsets_0[1U];
                            OceanPixelCopy_0 copy_2 = OceanPixelCopyAt_0(_S352, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S397, dx_1, dy_1, _S357, _S358);
                            float4 _S398 = _S396[1U] * copy_2.slopes_0;
                            float tileDxz_1;
                            float4 _S399 = OceanTileSlopes_0(copy_2.displacement_0.xyz, float2(_S359.gradientsX_0[1U], _S359.gradientsZ_0[1U]), tileDxz_1);
                            float4 slopes_4 = slopes_3 + (_S398 + _S399);
                            float dxz_4 = dxz_3 + (_S396[1U] * copy_2.dxz_0 + tileDxz_1);
                            float _S400 = _S396[1U] * _S396[1U];
                            float3 covariance_4 = covariance_2 + _S400 * copy_2.covariance_0;
                            float4 slopesAcross_1 = slopesAcross_0 + _S396[1U] * copy_2.across_0;
                            if(!_S360)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 0U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_2 = float2(copy_2.slopes_0.z + copy_2.slopes_0.w, copy_2.displacement_0.w);
                                if(_S360)
                                {
                                    float4 longer_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S397, dx_1, dy_1);
                                    float _S401 = longer_2.x + longer_2.y;
                                    float2 _S402 = divergence_2 - float2(_S401, longer_2.w);
                                    divergence_2 = _S402;
                                    divergence_2[int(1)] = divergence_2[int(1)] - 2.0f * _S401 * _S402.x;
                                }
                                shorter_0 = shorter_0 + float2(_S396[1U] * divergence_2.x, _S400 * max(divergence_2.y - divergence_2.x * divergence_2.x, 0.0f));
                            }
                            if(_S360)
                            {
                                float2 at_10 = raggedTexels_0 / _S343.cascadeSizes_0[0U] + _S359.offsets_0[1U];
                                bool _S403 = 0U == _S353;
                                if(_S403)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, _S367, _S368);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, _S367, _S368).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, _S367, _S368).w, gSetGlobalTextures_gTextures_0[_S352].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, _S367, _S368).w);
                                }
                                float divergence_3 = blurred_0.x + blurred_0.y;
                                float _S404 = max(blurred_0.w - divergence_3 * divergence_3, 0.0f);
                                float _S405 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_1 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S404);
                                if(_S403)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10 + _S366, _S367, _S368).xyz;
                                }
                                else
                                {
                                    float2 _S406 = at_10 + _S366;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S406, _S367, _S368).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S406, _S367, _S368).w);
                                }
                                float front_1 = whitecap_1 * (1.0f - OceanWhitecaps_0(_S405, OceanJacobian_0(beyond_0), _S404));
                                float4 plain_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, dx_1, dy_1);
                                float fresh_1 = plain_1.z;
                                float2 spread_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, dx_1 + _S362 * 2.0f, dy_1 + _S364 * 2.0f).xy;
                                float old_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, dx_1 + _S362 * 6.0f, dy_1 + _S364 * 6.0f).w;
                                float _S407 = plain_1.x - fresh_1;
                                float _S408 = 1.0f - _S351;
                                float wake_1 = fresh_1 + _S407 * _S408;
                                float dense_2 = dense_1 + _S400 * (1.0f - (1.0f - (front_1 + 0.69999998807907104f * (whitecap_1 - front_1))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_1));
                                float _S409 = spread_2.y;
                                float lace_2 = lace_1 + _S400 * saturate(0.30000001192092896f * wake_1 + _S408 * (_S409 + old_1));
                                float streaks_2 = streaks_1 + _S400 * saturate(_S351 * (_S407 + _S409 + old_1));
                                float newest_1 = newest_0 + _S400 * max(whitecap_1, fresh_1);
                                float _S410 = spread_2.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_10, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S410;
                                }
                                float bubbles_2 = bubbles_1 + _S400 * max(whitecap_1 * whitecap_1, under_1 * under_1);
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
                            float3 _S411 = _S316;
                            if((_S316[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S412 = _S354 + _S359.offsets_0[2U];
                            OceanPixelCopy_0 copy_3 = OceanPixelCopyAt_0(_S352, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S412, dx_1, dy_1, _S357, _S358);
                            float4 _S413 = _S411[2U] * copy_3.slopes_0;
                            float tileDxz_2;
                            float4 _S414 = OceanTileSlopes_0(copy_3.displacement_0.xyz, float2(_S359.gradientsX_0[2U], _S359.gradientsZ_0[2U]), tileDxz_2);
                            float4 slopes_5 = slopes_3 + (_S413 + _S414);
                            float dxz_5 = dxz_3 + (_S411[2U] * copy_3.dxz_0 + tileDxz_2);
                            float _S415 = _S411[2U] * _S411[2U];
                            float3 covariance_5 = covariance_2 + _S415 * copy_3.covariance_0;
                            float4 slopesAcross_2 = slopesAcross_0 + _S411[2U] * copy_3.across_0;
                            if(!_S360)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 0U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_4 = float2(copy_3.slopes_0.z + copy_3.slopes_0.w, copy_3.displacement_0.w);
                                if(_S360)
                                {
                                    float4 longer_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S412, dx_1, dy_1);
                                    float _S416 = longer_3.x + longer_3.y;
                                    float2 _S417 = divergence_4 - float2(_S416, longer_3.w);
                                    divergence_4 = _S417;
                                    divergence_4[int(1)] = divergence_4[int(1)] - 2.0f * _S416 * _S417.x;
                                }
                                shorter_0 = shorter_0 + float2(_S411[2U] * divergence_4.x, _S415 * max(divergence_4.y - divergence_4.x * divergence_4.x, 0.0f));
                            }
                            if(_S360)
                            {
                                float2 at_11 = raggedTexels_0 / _S343.cascadeSizes_0[0U] + _S359.offsets_0[2U];
                                bool _S418 = 0U == _S353;
                                if(_S418)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S367, _S368);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S367, _S368).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S367, _S368).w, gSetGlobalTextures_gTextures_0[_S352].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S367, _S368).w);
                                }
                                float divergence_5 = blurred_0.x + blurred_0.y;
                                float _S419 = max(blurred_0.w - divergence_5 * divergence_5, 0.0f);
                                float _S420 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_2 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S419);
                                if(_S418)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11 + _S366, _S367, _S368).xyz;
                                }
                                else
                                {
                                    float2 _S421 = at_11 + _S366;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S421, _S367, _S368).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S421, _S367, _S368).w);
                                }
                                float front_2 = whitecap_2 * (1.0f - OceanWhitecaps_0(_S420, OceanJacobian_0(beyond_0), _S419));
                                float4 plain_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1, dy_1);
                                float fresh_2 = plain_2.z;
                                float2 spread_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + _S362 * 2.0f, dy_1 + _S364 * 2.0f).xy;
                                float old_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + _S362 * 6.0f, dy_1 + _S364 * 6.0f).w;
                                float _S422 = plain_2.x - fresh_2;
                                float _S423 = 1.0f - _S351;
                                float wake_2 = fresh_2 + _S422 * _S423;
                                float dense_3 = dense_1 + _S415 * (1.0f - (1.0f - (front_2 + 0.69999998807907104f * (whitecap_2 - front_2))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_2));
                                float _S424 = spread_3.y;
                                float lace_3 = lace_1 + _S415 * saturate(0.30000001192092896f * wake_2 + _S423 * (_S424 + old_2));
                                float streaks_3 = streaks_1 + _S415 * saturate(_S351 * (_S422 + _S424 + old_2));
                                float newest_2 = newest_0 + _S415 * max(whitecap_2, fresh_2);
                                float _S425 = spread_3.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S425;
                                }
                                float bubbles_3 = bubbles_1 + _S415 * max(whitecap_2 * whitecap_2, under_1 * under_1);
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
                _S318 = 1.0f - dense_1;
                _S319 = 1.0f - lace_1;
                _S320 = 1.0f - streaks_1;
                _S321 = 1.0f - newest_0;
                _S322 = 1.0f - bubbles_1;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S426 = _S308;
                float2 _S427 = place_6 / _S308[1U];
                float2 dx_2 = _S309 / _S308[1U];
                float2 dy_2 = _S310 / _S308[1U];
                float wide_2 = sqrt(max(dot(dx_2, dx_2), dot(dy_2, dy_2))) * 256.0f;
                float _S428 = saturate(wide_2 - 1.0f);
                float _S429 = saturate(2.0f - 2.0f * wide_2);
                OceanTiles_0 _S430 = OceanTilesAt_0(place_6, 1U, _S308[1U]);
                bool _S431 = OceanBreaks_0(frameIndex_2, int(0), 1U);
                float2 acrossStill_1 = _S312 / 256.0f;
                float2 _S432 = acrossStill_1 / _S314;
                float4 _S433 = _S315;
                float2 _S434 = wind_2 * (0.62831854820251465f * _S315[1U] * _S315[1U] / (9.8100004196166992f * _S308[1U]));
                if(_S431)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S426[1U] / 256.0f, 1U) - wind_2 * (_S341[int(0)].breakLead_0 * _S433[1U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S435 = dx_2 * max(1.0f, 0.00390625f / max(length(dx_2), 9.999999960041972e-13f));
                float2 _S436 = dy_2 * max(1.0f, 0.00390625f / max(length(dy_2), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S323 = _S430.weights_0;
                            if((_S430.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S437 = _S352 + 1U;
                            float2 _S438 = _S427 + _S430.offsets_0[0U];
                            OceanPixelCopy_0 copy_4 = OceanPixelCopyAt_0(_S437, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S438, dx_2, dy_2, _S428, _S429);
                            float4 _S439 = _S430.weights_0[0U] * copy_4.slopes_0;
                            float tileDxz_3;
                            float4 _S440 = OceanTileSlopes_0(copy_4.displacement_0.xyz, float2(_S430.gradientsX_0[0U], _S430.gradientsZ_0[0U]), tileDxz_3);
                            float4 slopes_6 = slopes_3 + (_S439 + _S440);
                            float dxz_6 = dxz_3 + (_S430.weights_0[0U] * copy_4.dxz_0 + tileDxz_3);
                            float _S441 = _S430.weights_0[0U] * _S430.weights_0[0U];
                            float3 covariance_6 = covariance_2 + _S441 * copy_4.covariance_0;
                            float4 slopesAcross_3 = slopesAcross_0 + _S430.weights_0[0U] * copy_4.across_0;
                            if(!_S431)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 1U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_6 = float2(copy_4.slopes_0.z + copy_4.slopes_0.w, copy_4.displacement_0.w);
                                if(_S431)
                                {
                                    float4 longer_4 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S438, dx_2, dy_2);
                                    float _S442 = longer_4.x + longer_4.y;
                                    float2 _S443 = divergence_6 - float2(_S442, longer_4.w);
                                    divergence_6 = _S443;
                                    divergence_6[int(1)] = divergence_6[int(1)] - 2.0f * _S442 * _S443.x;
                                }
                                shorter_0 = shorter_0 + float2(_S430.weights_0[0U] * divergence_6.x, _S441 * max(divergence_6.y - divergence_6.x * divergence_6.x, 0.0f));
                            }
                            if(_S431)
                            {
                                float2 at_12 = raggedTexels_0 / _S426[1U] + _S430.offsets_0[0U];
                                bool _S444 = 1U == _S353;
                                if(_S444)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S435, _S436);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S435, _S436).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S435, _S436).w, gSetGlobalTextures_gTextures_0[_S437].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S435, _S436).w);
                                }
                                float divergence_7 = blurred_0.x + blurred_0.y;
                                float _S445 = max(blurred_0.w - divergence_7 * divergence_7, 0.0f);
                                float _S446 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_3 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S445);
                                if(_S444)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12 + _S434, _S435, _S436).xyz;
                                }
                                else
                                {
                                    float2 _S447 = at_12 + _S434;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S447, _S435, _S436).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S447, _S435, _S436).w);
                                }
                                float front_3 = whitecap_3 * (1.0f - OceanWhitecaps_0(_S446, OceanJacobian_0(beyond_0), _S445));
                                float4 plain_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_2, dy_2);
                                float fresh_3 = plain_3.z;
                                float2 spread_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_2 + _S313 * 2.0f, dy_2 + _S432 * 2.0f).xy;
                                float old_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_2 + _S313 * 6.0f, dy_2 + _S432 * 6.0f).w;
                                float _S448 = plain_3.x - fresh_3;
                                float _S449 = 1.0f - _S351;
                                float wake_3 = fresh_3 + _S448 * _S449;
                                float _S450 = _S441 * (1.0f - (1.0f - (front_3 + 0.69999998807907104f * (whitecap_3 - front_3))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_3));
                                float _S451 = spread_4.y;
                                float _S452 = _S441 * saturate(0.30000001192092896f * wake_3 + _S449 * (_S451 + old_3));
                                float _S453 = _S441 * saturate(_S351 * (_S448 + _S451 + old_3));
                                float _S454 = _S441 * max(whitecap_3, fresh_3);
                                float _S455 = spread_4.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_2 + _S311 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S455;
                                }
                                float _S456 = _S441 * max(whitecap_3 * whitecap_3, under_1 * under_1);
                                dense_1 = _S450;
                                lace_1 = _S452;
                                streaks_1 = _S453;
                                newest_0 = _S454;
                                bubbles_1 = _S456;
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
                            float3 _S457 = _S323;
                            if((_S323[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S458 = _S352 + 1U;
                            float2 _S459 = _S427 + _S430.offsets_0[1U];
                            OceanPixelCopy_0 copy_5 = OceanPixelCopyAt_0(_S458, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S459, dx_2, dy_2, _S428, _S429);
                            float4 _S460 = _S457[1U] * copy_5.slopes_0;
                            float tileDxz_4;
                            float4 _S461 = OceanTileSlopes_0(copy_5.displacement_0.xyz, float2(_S430.gradientsX_0[1U], _S430.gradientsZ_0[1U]), tileDxz_4);
                            float4 slopes_7 = slopes_3 + (_S460 + _S461);
                            float dxz_7 = dxz_3 + (_S457[1U] * copy_5.dxz_0 + tileDxz_4);
                            float _S462 = _S457[1U] * _S457[1U];
                            float3 covariance_7 = covariance_2 + _S462 * copy_5.covariance_0;
                            float4 slopesAcross_4 = slopesAcross_0 + _S457[1U] * copy_5.across_0;
                            if(!_S431)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 1U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_8 = float2(copy_5.slopes_0.z + copy_5.slopes_0.w, copy_5.displacement_0.w);
                                if(_S431)
                                {
                                    float4 longer_5 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S459, dx_2, dy_2);
                                    float _S463 = longer_5.x + longer_5.y;
                                    float2 _S464 = divergence_8 - float2(_S463, longer_5.w);
                                    divergence_8 = _S464;
                                    divergence_8[int(1)] = divergence_8[int(1)] - 2.0f * _S463 * _S464.x;
                                }
                                shorter_0 = shorter_0 + float2(_S457[1U] * divergence_8.x, _S462 * max(divergence_8.y - divergence_8.x * divergence_8.x, 0.0f));
                            }
                            if(_S431)
                            {
                                float2 at_13 = raggedTexels_0 / _S426[1U] + _S430.offsets_0[1U];
                                bool _S465 = 1U == _S353;
                                if(_S465)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S435, _S436);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S435, _S436).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S435, _S436).w, gSetGlobalTextures_gTextures_0[_S458].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S435, _S436).w);
                                }
                                float divergence_9 = blurred_0.x + blurred_0.y;
                                float _S466 = max(blurred_0.w - divergence_9 * divergence_9, 0.0f);
                                float _S467 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_4 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S466);
                                if(_S465)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13 + _S434, _S435, _S436).xyz;
                                }
                                else
                                {
                                    float2 _S468 = at_13 + _S434;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S468, _S435, _S436).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S468, _S435, _S436).w);
                                }
                                float front_4 = whitecap_4 * (1.0f - OceanWhitecaps_0(_S467, OceanJacobian_0(beyond_0), _S466));
                                float4 plain_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_2, dy_2);
                                float fresh_4 = plain_4.z;
                                float2 spread_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_2 + _S313 * 2.0f, dy_2 + _S432 * 2.0f).xy;
                                float old_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_2 + _S313 * 6.0f, dy_2 + _S432 * 6.0f).w;
                                float _S469 = plain_4.x - fresh_4;
                                float _S470 = 1.0f - _S351;
                                float wake_4 = fresh_4 + _S469 * _S470;
                                float dense_4 = dense_1 + _S462 * (1.0f - (1.0f - (front_4 + 0.69999998807907104f * (whitecap_4 - front_4))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_4));
                                float _S471 = spread_5.y;
                                float lace_4 = lace_1 + _S462 * saturate(0.30000001192092896f * wake_4 + _S470 * (_S471 + old_4));
                                float streaks_4 = streaks_1 + _S462 * saturate(_S351 * (_S469 + _S471 + old_4));
                                float newest_3 = newest_0 + _S462 * max(whitecap_4, fresh_4);
                                float _S472 = spread_5.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_2 + _S311 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S472;
                                }
                                float bubbles_4 = bubbles_1 + _S462 * max(whitecap_4 * whitecap_4, under_1 * under_1);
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
                            float3 _S473 = _S323;
                            if((_S323[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S474 = _S352 + 1U;
                            float2 _S475 = _S427 + _S430.offsets_0[2U];
                            OceanPixelCopy_0 copy_6 = OceanPixelCopyAt_0(_S474, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S475, dx_2, dy_2, _S428, _S429);
                            float4 _S476 = _S473[2U] * copy_6.slopes_0;
                            float tileDxz_5;
                            float4 _S477 = OceanTileSlopes_0(copy_6.displacement_0.xyz, float2(_S430.gradientsX_0[2U], _S430.gradientsZ_0[2U]), tileDxz_5);
                            float4 slopes_8 = slopes_3 + (_S476 + _S477);
                            float dxz_8 = dxz_3 + (_S473[2U] * copy_6.dxz_0 + tileDxz_5);
                            float _S478 = _S473[2U] * _S473[2U];
                            float3 covariance_8 = covariance_2 + _S478 * copy_6.covariance_0;
                            float4 slopesAcross_5 = slopesAcross_0 + _S473[2U] * copy_6.across_0;
                            if(!_S431)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 1U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_10 = float2(copy_6.slopes_0.z + copy_6.slopes_0.w, copy_6.displacement_0.w);
                                if(_S431)
                                {
                                    float4 longer_6 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S475, dx_2, dy_2);
                                    float _S479 = longer_6.x + longer_6.y;
                                    float2 _S480 = divergence_10 - float2(_S479, longer_6.w);
                                    divergence_10 = _S480;
                                    divergence_10[int(1)] = divergence_10[int(1)] - 2.0f * _S479 * _S480.x;
                                }
                                shorter_0 = shorter_0 + float2(_S473[2U] * divergence_10.x, _S478 * max(divergence_10.y - divergence_10.x * divergence_10.x, 0.0f));
                            }
                            if(_S431)
                            {
                                float2 at_14 = raggedTexels_0 / _S426[1U] + _S430.offsets_0[2U];
                                bool _S481 = 1U == _S353;
                                if(_S481)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S435, _S436);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S435, _S436).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S435, _S436).w, gSetGlobalTextures_gTextures_0[_S474].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S435, _S436).w);
                                }
                                float divergence_11 = blurred_0.x + blurred_0.y;
                                float _S482 = max(blurred_0.w - divergence_11 * divergence_11, 0.0f);
                                float _S483 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_5 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S482);
                                if(_S481)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14 + _S434, _S435, _S436).xyz;
                                }
                                else
                                {
                                    float2 _S484 = at_14 + _S434;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S484, _S435, _S436).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S484, _S435, _S436).w);
                                }
                                float front_5 = whitecap_5 * (1.0f - OceanWhitecaps_0(_S483, OceanJacobian_0(beyond_0), _S482));
                                float4 plain_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2, dy_2);
                                float fresh_5 = plain_5.z;
                                float2 spread_6 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2 + _S313 * 2.0f, dy_2 + _S432 * 2.0f).xy;
                                float old_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2 + _S313 * 6.0f, dy_2 + _S432 * 6.0f).w;
                                float _S485 = plain_5.x - fresh_5;
                                float _S486 = 1.0f - _S351;
                                float wake_5 = fresh_5 + _S485 * _S486;
                                float dense_5 = dense_1 + _S478 * (1.0f - (1.0f - (front_5 + 0.69999998807907104f * (whitecap_5 - front_5))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_5));
                                float _S487 = spread_6.y;
                                float lace_5 = lace_1 + _S478 * saturate(0.30000001192092896f * wake_5 + _S486 * (_S487 + old_5));
                                float streaks_5 = streaks_1 + _S478 * saturate(_S351 * (_S485 + _S487 + old_5));
                                float newest_4 = newest_0 + _S478 * max(whitecap_5, fresh_5);
                                float _S488 = spread_6.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2 + _S311 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S488;
                                }
                                float bubbles_5 = bubbles_1 + _S478 * max(whitecap_5 * whitecap_5, under_1 * under_1);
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
                _S324 = _S318 * (1.0f - dense_1);
                _S325 = _S319 * (1.0f - lace_1);
                _S326 = _S320 * (1.0f - streaks_1);
                _S327 = _S321 * (1.0f - newest_0);
                _S328 = _S322 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S489 = _S308;
                float2 _S490 = place_6 / _S308[2U];
                float2 dx_3 = _S309 / _S308[2U];
                float2 dy_3 = _S310 / _S308[2U];
                float wide_3 = sqrt(max(dot(dx_3, dx_3), dot(dy_3, dy_3))) * 256.0f;
                float _S491 = saturate(wide_3 - 1.0f);
                float _S492 = saturate(2.0f - 2.0f * wide_3);
                OceanTiles_0 _S493 = OceanTilesAt_0(place_6, 2U, _S308[2U]);
                bool _S494 = OceanBreaks_0(frameIndex_2, int(0), 2U);
                float2 acrossStill_2 = _S312 / 256.0f;
                float2 _S495 = acrossStill_2 / _S314;
                float4 _S496 = _S315;
                float2 _S497 = wind_2 * (0.62831854820251465f * _S315[2U] * _S315[2U] / (9.8100004196166992f * _S308[2U]));
                if(_S494)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S489[2U] / 256.0f, 2U) - wind_2 * (_S341[int(0)].breakLead_0 * _S496[2U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S498 = dx_3 * max(1.0f, 0.00390625f / max(length(dx_3), 9.999999960041972e-13f));
                float2 _S499 = dy_3 * max(1.0f, 0.00390625f / max(length(dy_3), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S329 = _S493.weights_0;
                            if((_S493.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S500 = _S352 + 2U;
                            float2 _S501 = _S490 + _S493.offsets_0[0U];
                            OceanPixelCopy_0 copy_7 = OceanPixelCopyAt_0(_S500, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S501, dx_3, dy_3, _S491, _S492);
                            float4 _S502 = _S493.weights_0[0U] * copy_7.slopes_0;
                            float tileDxz_6;
                            float4 _S503 = OceanTileSlopes_0(copy_7.displacement_0.xyz, float2(_S493.gradientsX_0[0U], _S493.gradientsZ_0[0U]), tileDxz_6);
                            float4 slopes_9 = slopes_3 + (_S502 + _S503);
                            float dxz_9 = dxz_3 + (_S493.weights_0[0U] * copy_7.dxz_0 + tileDxz_6);
                            float _S504 = _S493.weights_0[0U] * _S493.weights_0[0U];
                            float3 covariance_9 = covariance_2 + _S504 * copy_7.covariance_0;
                            float4 slopesAcross_6 = slopesAcross_0 + _S493.weights_0[0U] * copy_7.across_0;
                            if(!_S494)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 2U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_12 = float2(copy_7.slopes_0.z + copy_7.slopes_0.w, copy_7.displacement_0.w);
                                if(_S494)
                                {
                                    float4 longer_7 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S501, dx_3, dy_3);
                                    float _S505 = longer_7.x + longer_7.y;
                                    float2 _S506 = divergence_12 - float2(_S505, longer_7.w);
                                    divergence_12 = _S506;
                                    divergence_12[int(1)] = divergence_12[int(1)] - 2.0f * _S505 * _S506.x;
                                }
                                shorter_0 = shorter_0 + float2(_S493.weights_0[0U] * divergence_12.x, _S504 * max(divergence_12.y - divergence_12.x * divergence_12.x, 0.0f));
                            }
                            if(_S494)
                            {
                                float2 at_15 = raggedTexels_0 / _S489[2U] + _S493.offsets_0[0U];
                                bool _S507 = 2U == _S353;
                                if(_S507)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S498, _S499);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S498, _S499).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S498, _S499).w, gSetGlobalTextures_gTextures_0[_S500].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S498, _S499).w);
                                }
                                float divergence_13 = blurred_0.x + blurred_0.y;
                                float _S508 = max(blurred_0.w - divergence_13 * divergence_13, 0.0f);
                                float _S509 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_6 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S508);
                                if(_S507)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15 + _S497, _S498, _S499).xyz;
                                }
                                else
                                {
                                    float2 _S510 = at_15 + _S497;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S510, _S498, _S499).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S510, _S498, _S499).w);
                                }
                                float front_6 = whitecap_6 * (1.0f - OceanWhitecaps_0(_S509, OceanJacobian_0(beyond_0), _S508));
                                float4 plain_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_3, dy_3);
                                float fresh_6 = plain_6.z;
                                float2 spread_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_3 + _S313 * 2.0f, dy_3 + _S495 * 2.0f).xy;
                                float old_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_3 + _S313 * 6.0f, dy_3 + _S495 * 6.0f).w;
                                float _S511 = plain_6.x - fresh_6;
                                float _S512 = 1.0f - _S351;
                                float wake_6 = fresh_6 + _S511 * _S512;
                                float _S513 = _S504 * (1.0f - (1.0f - (front_6 + 0.69999998807907104f * (whitecap_6 - front_6))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_6));
                                float _S514 = spread_7.y;
                                float _S515 = _S504 * saturate(0.30000001192092896f * wake_6 + _S512 * (_S514 + old_6));
                                float _S516 = _S504 * saturate(_S351 * (_S511 + _S514 + old_6));
                                float _S517 = _S504 * max(whitecap_6, fresh_6);
                                float _S518 = spread_7.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_3 + _S311 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S518;
                                }
                                float _S519 = _S504 * max(whitecap_6 * whitecap_6, under_1 * under_1);
                                dense_1 = _S513;
                                lace_1 = _S515;
                                streaks_1 = _S516;
                                newest_0 = _S517;
                                bubbles_1 = _S519;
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
                            float3 _S520 = _S329;
                            if((_S329[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S521 = _S352 + 2U;
                            float2 _S522 = _S490 + _S493.offsets_0[1U];
                            OceanPixelCopy_0 copy_8 = OceanPixelCopyAt_0(_S521, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S522, dx_3, dy_3, _S491, _S492);
                            float4 _S523 = _S520[1U] * copy_8.slopes_0;
                            float tileDxz_7;
                            float4 _S524 = OceanTileSlopes_0(copy_8.displacement_0.xyz, float2(_S493.gradientsX_0[1U], _S493.gradientsZ_0[1U]), tileDxz_7);
                            float4 slopes_10 = slopes_3 + (_S523 + _S524);
                            float dxz_10 = dxz_3 + (_S520[1U] * copy_8.dxz_0 + tileDxz_7);
                            float _S525 = _S520[1U] * _S520[1U];
                            float3 covariance_10 = covariance_2 + _S525 * copy_8.covariance_0;
                            float4 slopesAcross_7 = slopesAcross_0 + _S520[1U] * copy_8.across_0;
                            if(!_S494)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 2U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_14 = float2(copy_8.slopes_0.z + copy_8.slopes_0.w, copy_8.displacement_0.w);
                                if(_S494)
                                {
                                    float4 longer_8 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S522, dx_3, dy_3);
                                    float _S526 = longer_8.x + longer_8.y;
                                    float2 _S527 = divergence_14 - float2(_S526, longer_8.w);
                                    divergence_14 = _S527;
                                    divergence_14[int(1)] = divergence_14[int(1)] - 2.0f * _S526 * _S527.x;
                                }
                                shorter_0 = shorter_0 + float2(_S520[1U] * divergence_14.x, _S525 * max(divergence_14.y - divergence_14.x * divergence_14.x, 0.0f));
                            }
                            if(_S494)
                            {
                                float2 at_16 = raggedTexels_0 / _S489[2U] + _S493.offsets_0[1U];
                                bool _S528 = 2U == _S353;
                                if(_S528)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S498, _S499);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S498, _S499).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S498, _S499).w, gSetGlobalTextures_gTextures_0[_S521].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S498, _S499).w);
                                }
                                float divergence_15 = blurred_0.x + blurred_0.y;
                                float _S529 = max(blurred_0.w - divergence_15 * divergence_15, 0.0f);
                                float _S530 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_7 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S529);
                                if(_S528)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16 + _S497, _S498, _S499).xyz;
                                }
                                else
                                {
                                    float2 _S531 = at_16 + _S497;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S531, _S498, _S499).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S531, _S498, _S499).w);
                                }
                                float front_7 = whitecap_7 * (1.0f - OceanWhitecaps_0(_S530, OceanJacobian_0(beyond_0), _S529));
                                float4 plain_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_3, dy_3);
                                float fresh_7 = plain_7.z;
                                float2 spread_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_3 + _S313 * 2.0f, dy_3 + _S495 * 2.0f).xy;
                                float old_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_3 + _S313 * 6.0f, dy_3 + _S495 * 6.0f).w;
                                float _S532 = plain_7.x - fresh_7;
                                float _S533 = 1.0f - _S351;
                                float wake_7 = fresh_7 + _S532 * _S533;
                                float dense_6 = dense_1 + _S525 * (1.0f - (1.0f - (front_7 + 0.69999998807907104f * (whitecap_7 - front_7))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_7));
                                float _S534 = spread_8.y;
                                float lace_6 = lace_1 + _S525 * saturate(0.30000001192092896f * wake_7 + _S533 * (_S534 + old_7));
                                float streaks_6 = streaks_1 + _S525 * saturate(_S351 * (_S532 + _S534 + old_7));
                                float newest_5 = newest_0 + _S525 * max(whitecap_7, fresh_7);
                                float _S535 = spread_8.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_3 + _S311 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S535;
                                }
                                float bubbles_6 = bubbles_1 + _S525 * max(whitecap_7 * whitecap_7, under_1 * under_1);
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
                            float3 _S536 = _S329;
                            if((_S329[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S537 = _S352 + 2U;
                            float2 _S538 = _S490 + _S493.offsets_0[2U];
                            OceanPixelCopy_0 copy_9 = OceanPixelCopyAt_0(_S537, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S538, dx_3, dy_3, _S491, _S492);
                            float4 _S539 = _S536[2U] * copy_9.slopes_0;
                            float tileDxz_8;
                            float4 _S540 = OceanTileSlopes_0(copy_9.displacement_0.xyz, float2(_S493.gradientsX_0[2U], _S493.gradientsZ_0[2U]), tileDxz_8);
                            float4 slopes_11 = slopes_3 + (_S539 + _S540);
                            float dxz_11 = dxz_3 + (_S536[2U] * copy_9.dxz_0 + tileDxz_8);
                            float _S541 = _S536[2U] * _S536[2U];
                            float3 covariance_11 = covariance_2 + _S541 * copy_9.covariance_0;
                            float4 slopesAcross_8 = slopesAcross_0 + _S536[2U] * copy_9.across_0;
                            if(!_S494)
                            {
                                _S317 = true;
                            }
                            else
                            {
                                _S317 = 2U == _S353;
                            }
                            if(_S317)
                            {
                                float2 divergence_16 = float2(copy_9.slopes_0.z + copy_9.slopes_0.w, copy_9.displacement_0.w);
                                if(_S494)
                                {
                                    float4 longer_9 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S538, dx_3, dy_3);
                                    float _S542 = longer_9.x + longer_9.y;
                                    float2 _S543 = divergence_16 - float2(_S542, longer_9.w);
                                    divergence_16 = _S543;
                                    divergence_16[int(1)] = divergence_16[int(1)] - 2.0f * _S542 * _S543.x;
                                }
                                shorter_0 = shorter_0 + float2(_S536[2U] * divergence_16.x, _S541 * max(divergence_16.y - divergence_16.x * divergence_16.x, 0.0f));
                            }
                            if(_S494)
                            {
                                float2 at_17 = raggedTexels_0 / _S489[2U] + _S493.offsets_0[2U];
                                bool _S544 = 2U == _S353;
                                if(_S544)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S498, _S499);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S498, _S499).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S498, _S499).w, gSetGlobalTextures_gTextures_0[_S537].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S498, _S499).w);
                                }
                                float divergence_17 = blurred_0.x + blurred_0.y;
                                float _S545 = max(blurred_0.w - divergence_17 * divergence_17, 0.0f);
                                float _S546 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_8 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S545);
                                if(_S544)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17 + _S497, _S498, _S499).xyz;
                                }
                                else
                                {
                                    float2 _S547 = at_17 + _S497;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S547, _S498, _S499).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S547, _S498, _S499).w);
                                }
                                float front_8 = whitecap_8 * (1.0f - OceanWhitecaps_0(_S546, OceanJacobian_0(beyond_0), _S545));
                                float4 plain_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3, dy_3);
                                float fresh_8 = plain_8.z;
                                float2 spread_9 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3 + _S313 * 2.0f, dy_3 + _S495 * 2.0f).xy;
                                float old_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3 + _S313 * 6.0f, dy_3 + _S495 * 6.0f).w;
                                float _S548 = plain_8.x - fresh_8;
                                float _S549 = 1.0f - _S351;
                                float wake_8 = fresh_8 + _S548 * _S549;
                                float dense_7 = dense_1 + _S541 * (1.0f - (1.0f - (front_8 + 0.69999998807907104f * (whitecap_8 - front_8))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_8));
                                float _S550 = spread_9.y;
                                float lace_7 = lace_1 + _S541 * saturate(0.30000001192092896f * wake_8 + _S549 * (_S550 + old_8));
                                float streaks_7 = streaks_1 + _S541 * saturate(_S351 * (_S548 + _S550 + old_8));
                                float newest_6 = newest_0 + _S541 * max(whitecap_8, fresh_8);
                                float _S551 = spread_9.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3 + _S311 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S551;
                                }
                                float bubbles_7 = bubbles_1 + _S541 * max(whitecap_8 * whitecap_8, under_1 * under_1);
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
                _S330 = _S324 * (1.0f - dense_1);
                _S331 = _S325 * (1.0f - lace_1);
                _S332 = _S326 * (1.0f - streaks_1);
                _S333 = _S327 * (1.0f - newest_0);
                _S334 = _S328 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S552 = _S308;
                float2 _S553 = place_6 / _S308[3U];
                float2 dx_4 = _S309 / _S308[3U];
                float2 dy_4 = _S310 / _S308[3U];
                float wide_4 = sqrt(max(dot(dx_4, dx_4), dot(dy_4, dy_4))) * 256.0f;
                float _S554 = saturate(wide_4 - 1.0f);
                float _S555 = saturate(2.0f - 2.0f * wide_4);
                OceanTiles_0 _S556 = OceanTilesAt_0(place_6, 3U, _S308[3U]);
                bool _S557 = OceanBreaks_0(frameIndex_2, int(0), 3U);
                float2 acrossStill_3 = _S312 / 256.0f;
                float2 _S558 = acrossStill_3 / _S314;
                float4 _S559 = _S315;
                float2 _S560 = wind_2 * (0.62831854820251465f * _S315[3U] * _S315[3U] / (9.8100004196166992f * _S308[3U]));
                if(_S557)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S552[3U] / 256.0f, 3U) - wind_2 * (_S341[int(0)].breakLead_0 * _S559[3U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S561 = dx_4 * max(1.0f, 0.00390625f / max(length(dx_4), 9.999999960041972e-13f));
                float2 _S562 = dy_4 * max(1.0f, 0.00390625f / max(length(dy_4), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S335 = _S556.weights_0;
                            if((_S556.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S563 = _S352 + 3U;
                            OceanPixelCopy_0 copy_10 = OceanPixelCopyAt_0(_S563, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S553 + _S556.offsets_0[0U], dx_4, dy_4, _S554, _S555);
                            float4 _S564 = _S556.weights_0[0U] * copy_10.slopes_0;
                            float tileDxz_9;
                            float4 _S565 = OceanTileSlopes_0(copy_10.displacement_0.xyz, float2(_S556.gradientsX_0[0U], _S556.gradientsZ_0[0U]), tileDxz_9);
                            float4 slopes_12 = slopes_3 + (_S564 + _S565);
                            float dxz_12 = dxz_3 + (_S556.weights_0[0U] * copy_10.dxz_0 + tileDxz_9);
                            float _S566 = _S556.weights_0[0U] * _S556.weights_0[0U];
                            float3 covariance_12 = covariance_2 + _S566 * copy_10.covariance_0;
                            float4 slopesAcross_9 = slopesAcross_0 + _S556.weights_0[0U] * copy_10.across_0;
                            if(_S557)
                            {
                                float2 at_18 = raggedTexels_0 / _S552[3U] + _S556.offsets_0[0U];
                                bool _S567 = 3U == _S353;
                                if(_S567)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S561, _S562);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S561, _S562).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S561, _S562).w, gSetGlobalTextures_gTextures_0[_S563].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S561, _S562).w);
                                }
                                float divergence_18 = blurred_0.x + blurred_0.y;
                                float _S568 = max(blurred_0.w - divergence_18 * divergence_18, 0.0f);
                                float _S569 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_9 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S568);
                                if(_S567)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18 + _S560, _S561, _S562).xyz;
                                }
                                else
                                {
                                    float2 _S570 = at_18 + _S560;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S570, _S561, _S562).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S570, _S561, _S562).w);
                                }
                                float front_9 = whitecap_9 * (1.0f - OceanWhitecaps_0(_S569, OceanJacobian_0(beyond_0), _S568));
                                float4 plain_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_4, dy_4);
                                float fresh_9 = plain_9.z;
                                float2 spread_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_4 + _S313 * 2.0f, dy_4 + _S558 * 2.0f).xy;
                                float old_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_4 + _S313 * 6.0f, dy_4 + _S558 * 6.0f).w;
                                float _S571 = plain_9.x - fresh_9;
                                float _S572 = 1.0f - _S351;
                                float wake_9 = fresh_9 + _S571 * _S572;
                                float _S573 = _S566 * (1.0f - (1.0f - (front_9 + 0.69999998807907104f * (whitecap_9 - front_9))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_9));
                                float _S574 = spread_10.y;
                                float _S575 = _S566 * saturate(0.30000001192092896f * wake_9 + _S572 * (_S574 + old_9));
                                float _S576 = _S566 * saturate(_S351 * (_S571 + _S574 + old_9));
                                float _S577 = _S566 * max(whitecap_9, fresh_9);
                                float _S578 = spread_10.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_4 + _S311 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S578;
                                }
                                float _S579 = _S566 * max(whitecap_9 * whitecap_9, under_1 * under_1);
                                dense_1 = _S573;
                                lace_1 = _S575;
                                streaks_1 = _S576;
                                newest_0 = _S577;
                                bubbles_1 = _S579;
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
                            float3 _S580 = _S335;
                            if((_S335[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S581 = _S352 + 3U;
                            OceanPixelCopy_0 copy_11 = OceanPixelCopyAt_0(_S581, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S553 + _S556.offsets_0[1U], dx_4, dy_4, _S554, _S555);
                            float4 _S582 = _S580[1U] * copy_11.slopes_0;
                            float tileDxz_10;
                            float4 _S583 = OceanTileSlopes_0(copy_11.displacement_0.xyz, float2(_S556.gradientsX_0[1U], _S556.gradientsZ_0[1U]), tileDxz_10);
                            float4 slopes_13 = slopes_3 + (_S582 + _S583);
                            float dxz_13 = dxz_3 + (_S580[1U] * copy_11.dxz_0 + tileDxz_10);
                            float _S584 = _S580[1U] * _S580[1U];
                            float3 covariance_13 = covariance_2 + _S584 * copy_11.covariance_0;
                            float4 slopesAcross_10 = slopesAcross_0 + _S580[1U] * copy_11.across_0;
                            if(_S557)
                            {
                                float2 at_19 = raggedTexels_0 / _S552[3U] + _S556.offsets_0[1U];
                                bool _S585 = 3U == _S353;
                                if(_S585)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S561, _S562);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S561, _S562).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S561, _S562).w, gSetGlobalTextures_gTextures_0[_S581].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S561, _S562).w);
                                }
                                float divergence_19 = blurred_0.x + blurred_0.y;
                                float _S586 = max(blurred_0.w - divergence_19 * divergence_19, 0.0f);
                                float _S587 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_10 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S586);
                                if(_S585)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19 + _S560, _S561, _S562).xyz;
                                }
                                else
                                {
                                    float2 _S588 = at_19 + _S560;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S588, _S561, _S562).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S588, _S561, _S562).w);
                                }
                                float front_10 = whitecap_10 * (1.0f - OceanWhitecaps_0(_S587, OceanJacobian_0(beyond_0), _S586));
                                float4 plain_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_4, dy_4);
                                float fresh_10 = plain_10.z;
                                float2 spread_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_4 + _S313 * 2.0f, dy_4 + _S558 * 2.0f).xy;
                                float old_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_4 + _S313 * 6.0f, dy_4 + _S558 * 6.0f).w;
                                float _S589 = plain_10.x - fresh_10;
                                float _S590 = 1.0f - _S351;
                                float wake_10 = fresh_10 + _S589 * _S590;
                                float dense_8 = dense_1 + _S584 * (1.0f - (1.0f - (front_10 + 0.69999998807907104f * (whitecap_10 - front_10))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_10));
                                float _S591 = spread_11.y;
                                float lace_8 = lace_1 + _S584 * saturate(0.30000001192092896f * wake_10 + _S590 * (_S591 + old_10));
                                float streaks_8 = streaks_1 + _S584 * saturate(_S351 * (_S589 + _S591 + old_10));
                                float newest_7 = newest_0 + _S584 * max(whitecap_10, fresh_10);
                                float _S592 = spread_11.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_4 + _S311 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S592;
                                }
                                float bubbles_8 = bubbles_1 + _S584 * max(whitecap_10 * whitecap_10, under_1 * under_1);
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
                            float3 _S593 = _S335;
                            if((_S335[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S594 = _S352 + 3U;
                            OceanPixelCopy_0 copy_12 = OceanPixelCopyAt_0(_S594, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S553 + _S556.offsets_0[2U], dx_4, dy_4, _S554, _S555);
                            float4 _S595 = _S593[2U] * copy_12.slopes_0;
                            float tileDxz_11;
                            float4 _S596 = OceanTileSlopes_0(copy_12.displacement_0.xyz, float2(_S556.gradientsX_0[2U], _S556.gradientsZ_0[2U]), tileDxz_11);
                            float4 slopes_14 = slopes_3 + (_S595 + _S596);
                            float dxz_14 = dxz_3 + (_S593[2U] * copy_12.dxz_0 + tileDxz_11);
                            float _S597 = _S593[2U] * _S593[2U];
                            float3 covariance_14 = covariance_2 + _S597 * copy_12.covariance_0;
                            float4 slopesAcross_11 = slopesAcross_0 + _S593[2U] * copy_12.across_0;
                            if(_S557)
                            {
                                float2 at_20 = raggedTexels_0 / _S552[3U] + _S556.offsets_0[2U];
                                bool _S598 = 3U == _S353;
                                if(_S598)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S561, _S562);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S561, _S562).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S561, _S562).w, gSetGlobalTextures_gTextures_0[_S594].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S561, _S562).w);
                                }
                                float divergence_20 = blurred_0.x + blurred_0.y;
                                float _S599 = max(blurred_0.w - divergence_20 * divergence_20, 0.0f);
                                float _S600 = _S341[int(0)].whitecapThreshold_0;
                                float whitecap_11 = OceanWhitecaps_0(_S341[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S599);
                                if(_S598)
                                {
                                    beyond_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20 + _S560, _S561, _S562).xyz;
                                }
                                else
                                {
                                    float2 _S601 = at_20 + _S560;
                                    beyond_0 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S601, _S561, _S562).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S601, _S561, _S562).w);
                                }
                                float front_11 = whitecap_11 * (1.0f - OceanWhitecaps_0(_S600, OceanJacobian_0(beyond_0), _S599));
                                float4 plain_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4, dy_4);
                                float fresh_11 = plain_11.z;
                                float2 spread_12 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4 + _S313 * 2.0f, dy_4 + _S558 * 2.0f).xy;
                                float old_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4 + _S313 * 6.0f, dy_4 + _S558 * 6.0f).w;
                                float _S602 = plain_11.x - fresh_11;
                                float _S603 = 1.0f - _S351;
                                float wake_11 = fresh_11 + _S602 * _S603;
                                float dense_9 = dense_1 + _S597 * (1.0f - (1.0f - (front_11 + 0.69999998807907104f * (whitecap_11 - front_11))) * (1.0f - 0.69999998807907104f * saturate(_S341[int(0)].foamTrails_0) * wake_11));
                                float _S604 = spread_12.y;
                                float lace_9 = lace_1 + _S597 * saturate(0.30000001192092896f * wake_11 + _S603 * (_S604 + old_11));
                                float streaks_9 = streaks_1 + _S597 * saturate(_S351 * (_S602 + _S604 + old_11));
                                float newest_8 = newest_0 + _S597 * max(whitecap_11, fresh_11);
                                float _S605 = spread_12.x;
                                if(_S351 > 0.0f)
                                {
                                    under_1 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4 + _S311 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_1 = _S605;
                                }
                                float bubbles_9 = bubbles_1 + _S597 * max(whitecap_11 * whitecap_11, under_1 * under_1);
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
                _S336 = _S330 * (1.0f - dense_1);
                _S337 = _S331 * (1.0f - lace_1);
                _S338 = _S332 * (1.0f - streaks_1);
                _S339 = _S333 * (1.0f - newest_0);
                _S340 = _S334 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        break;
    }
    float2 _S606 = slopesAcross_0.xz;
    float2 _S607 = slopesAcross_0.yw;
    float3 covariance_15 = covariance_2 + float3(dot(_S606, _S606), dot(_S607, _S607), slopesAcross_0.x * slopesAcross_0.y + slopesAcross_0.z * slopesAcross_0.w) / 12.0f;
    OceanPixel_0 pixel_0;
    float _S608 = _S344.y;
    pixel_0.normal_10 = OceanSurfaceNormal_0(slopes_3, dxz_3, place_6, _S608);
    float4 lobe_0 = OceanLobe_0(covariance_15);
    pixel_0.roughness_7 = lobe_0.x;
    pixel_0.anisotropy_1 = lobe_0.y;
    pixel_0.along_2 = lobe_0.zw;
    pixel_0.foam_0 = OceanFoam_0(place_6, wind_2, 6.2831854820251465f / (_S341[int(0)].whitecapWaveNumber_0 * 8.8000001907348633f), OceanFoamGathered_0(1.0f - _S336, float3(4.0f * shorter_0.x, 16.0f * float2(shorter_0.y, _S341[int(0)].shorterDivergence_0))), saturate((1.0f - _S337) * _S341[int(0)].foamTrails_0), saturate((1.0f - _S338) * _S339 * _S341[int(0)].foamTrails_0), float2(_S341[int(0)].foamTrailBlur_0, _S341[int(0)].foamTrailCurl_0), max(length(_S309), length(_S310)), _S343.timeSteps_0, _S343.timeRest_0);
    pixel_0.bubbles_0 = 1.0f - _S340;
    pixel_0.up_0 = normalize(float3(place_6.x, _S608, place_6.y));
    pixel_0.wide_0 = sqrt(max(dot(_S309, _S309), dot(_S310, _S310)));
    return pixel_0;
}

float3 NoiseHash_0(int3 p_1)
{
    uint3 _S609 = uint3(p_1) * 1664525U + 1013904223U;
    uint3 v_4 = _S609;
    v_4[int(0)] = v_4[int(0)] + _S609.y * _S609.z;
    v_4[int(1)] = v_4[int(1)] + v_4.z * v_4.x;
    v_4[int(2)] = v_4[int(2)] + v_4.x * v_4.y;
    uint3 _S610 = v_4 ^ (v_4 >> 16U);
    v_4 = _S610;
    v_4[int(0)] = v_4[int(0)] + _S610.y * _S610.z;
    v_4[int(1)] = v_4[int(1)] + v_4.z * v_4.x;
    v_4[int(2)] = v_4[int(2)] + v_4.x * v_4.y;
    return float3(v_4 >> 8U) * 5.9604644775390625e-08f;
}

float SeabedValueNoise_0(float2 p_2, out float2 gradient_4)
{
    int2 _S611 = int2(floor(p_2));
    float2 f_2 = p_2 - float2(_S611);
    float2 u_0 = f_2 * f_2 * f_2 * (f_2 * (f_2 * 6.0f - 15.0f) + 10.0f);
    float a_3 = NoiseHash_0(int3(_S611, int(0))).x;
    float b_2 = NoiseHash_0(int3(_S611 + int2(int(1), int(0)), int(0))).x;
    float c_0 = NoiseHash_0(int3(_S611 + int2(int(0), int(1)), int(0))).x;
    float _S612 = b_2 - a_3;
    float _S613 = u_0.x;
    float _S614 = c_0 - a_3;
    float _S615 = u_0.y;
    float _S616 = a_3 - b_2 - c_0 + NoiseHash_0(int3(_S611 + int2(int(1), int(1)), int(0))).x;
    float _S617 = _S616 * _S613;
    float value_0 = a_3 + _S612 * _S613 + _S614 * _S615 + _S617 * _S615;
    gradient_4 = 2.0f * (30.0f * f_2 * f_2 * (f_2 * (f_2 - 2.0f) + 1.0f)) * float2(_S612 + _S616 * _S615, _S614 + _S617);
    return 2.0f * value_0 - 1.0f;
}

float3 SeabedNormal_0(float2 place_7)
{
    StructuredBuffer<OceanData_0 > _S618 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    OceanWaves_0 _S619 = _S618[int(0)].waves_0;
    float2 across_1;
    if((_S618[int(0)].waves_0.swell_0.z) > 0.0f)
    {
        across_1 = _S619.swell_0.xy;
    }
    else
    {
        across_1 = _S619.wind_0.xy;
    }
    float4 d_3 = FirstTexCoordDerivatives_0(place_7);
    float fade_0 = saturate(1.0f - max(length(d_3.xy), length(d_3.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) * 20.0f);
    float2 _S620 = (float2)0.0f;
    float2 slopes_15;
    if(fade_0 > 0.0f)
    {
        float2 bendGradient_0;
        float _S621 = SeabedValueNoise_0(place_7 / 0.30000001192092896f, bendGradient_0);
        slopes_15 = 0.0060000000521540642f * cos(62.831855773925781f * dot(place_7, across_1) + 2.0f * _S621) * fade_0 * (62.831855773925781f * across_1 + 6.6666665077209473f * bendGradient_0);
    }
    else
    {
        slopes_15 = _S620;
    }
    return OceanSurfaceNormal_0(float4(slopes_15, 0.0f, 0.0f), 0.0f, place_7, _S618[int(0)].surface_0.y);
}

float GroundPattern_0(float2 uv_4, float contrast_0, uint pattern_0)
{
    float4 d_4 = FirstTexCoordDerivatives_0(uv_4) * gPushConstants_0.metersPerUnit_0;
    float2 _S622 = uv_4 * gPushConstants_0.metersPerUnit_0;
    float2 width_0 = max(abs(d_4.xy), abs(d_4.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) + 9.9999997473787516e-05f;
    if(pattern_0 == 1U)
    {
        float along_3 = (_S622.y - 2.0f * abs(frac(_S622.x / 2.0f) - 0.5f)) * 0.75f;
        float across_2 = (width_0.x + width_0.y) * 0.75f;
        float _S623 = 0.5f * across_2;
        return 1.0f + contrast_0 * (abs(frac(along_3 - _S623) - 0.5f) - abs(frac(along_3 + _S623) - 0.5f)) / across_2;
    }
    float2 _S624 = 0.5f * width_0;
    float2 wave_0 = 2.0f * (abs(frac((_S622 - _S624) * 0.5f) - 0.5f) - abs(frac((_S622 + _S624) * 0.5f) - 0.5f)) / width_0;
    return 1.0f + contrast_0 * wave_0.x * wave_0.y;
}

float4 SampleView_0(TextureView_0 view_11, float2 uv_5)
{
    return gSetGlobalTextures_gTextures_0[view_11.textureId_0].SampleBias(gSetGlobalSamplers_gSamplers_0[view_11.samplerId_0], uv_5, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0);
}

float4 SampleView_1(uint viewId_1, float4 texCoord01_4)
{
    TextureView_0 view_12 = gSetMaterial_gTextureViews_0.Load(viewId_1);
    return SampleView_0(view_12, ViewTexCoord_0(view_12, texCoord01_4));
}

void CutOutFragment_0()
{
    discard;
    return;
}

float3x3 TangentFrame_0(float3 normal_11, float3 alongU_0, float handedness_0, TextureView_0 view_13)
{
    float3 alongV_0 = - cross(normal_11, alongU_0) * float(sign(handedness_0));
    float _S625 = view_13.uTransform_0.x;
    float _S626 = view_13.vTransform_0.y;
    float _S627 = view_13.uTransform_0.y;
    float _S628 = view_13.vTransform_0.x;
    float det_0 = _S625 * _S626 - _S627 * _S628;
    float3 _S629;
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_1 = float(sign(det_0));
        float3 v_5 = normalize((alongV_0 * _S625 - alongU_0 * _S627) * s_1);
        _S629 = normalize((alongU_0 * _S626 - alongV_0 * _S628) * s_1);
        alongV_1 = v_5;
    }
    else
    {
        _S629 = alongU_0;
        alongV_1 = alongV_0;
    }
    return float3x3(_S629, alongV_1, normal_11);
}

struct SurfaceDerivatives_0
{
    float3 dp1_0;
    float3 dp2_0;
    float2 duv1_0;
    float2 duv2_0;
};

SurfaceDerivatives_0 SurfaceDerivativesAt_0(float3 position_7, TextureView_0 view_14, float4 texCoord01_5)
{
    float2 uv_6 = ViewTexCoord_0(view_14, texCoord01_5);
    SurfaceDerivatives_0 result_1;
    result_1.dp1_0 = ddx(position_7);
    result_1.dp2_0 = ddy(position_7);
    result_1.duv1_0 = ddx(uv_6);
    result_1.duv2_0 = ddy(uv_6);
    return result_1;
}

float3x3 CotangentFrame_0(float3 normal_12, float3 position_8, TextureView_0 view_15, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_5 = SurfaceDerivativesAt_0(position_8, view_15, texCoord01_6);
    float3 dp2perp_0 = cross(d_5.dp2_0, normal_12);
    float3 dp1perp_0 = cross(normal_12, d_5.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_5.duv1_0.x + dp1perp_0 * d_5.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_5.duv1_0.y + dp1perp_0 * d_5.duv2_0.y;
    float handedness_1;
    if((dot(cross(d_5.dp1_0, d_5.dp2_0), normal_12)) < 0.0f)
    {
        handedness_1 = -1.0f;
    }
    else
    {
        handedness_1 = 1.0f;
    }
    float invmax_0 = handedness_1 * rsqrt(max(max(dot(tangent_1, tangent_1), dot(bitangent_0, bitangent_0)), 9.99999968265522539e-21f));
    return float3x3(tangent_1 * invmax_0, bitangent_0 * invmax_0, normal_12);
}

float3 NormalFromMap_0(uint viewId_2, float scale_1, float3 normal_13, float4 tangent_2, float3 position_9, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);
    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {
        xy_0[int(1)] = - xy_0.y;
    }
    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_1, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S630 = tangent_2.xyz;
    float3 alongU_1 = _S630 - normal_13 * dot(normal_13, _S630);
    float _S631 = tangent_2.w;
    bool _S632;
    if((abs(_S631)) > 0.5f)
    {
        _S632 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S630, _S630));
    }
    else
    {
        _S632 = false;
    }
    if(_S632)
    {
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_13, normalize(alongU_1), _S631, normalView_1)));
    }
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_13, position_9, normalView_1, texCoord01_7)));
}

uint DebugView_0()
{
    uint _S633;
    if(Skipped_0(8U))
    {
        _S633 = 0U;
    }
    else
    {
        _S633 = gPushConstants_0.debugView_0;
    }
    return _S633;
}

float3 DebugIndexColor_0(uint index_5)
{
    uint hash_4 = index_5 * 747796405U + 2891336453U;
    uint hash_5 = ((hash_4 >> ((hash_4 >> 28U) + 4U)) ^ hash_4) * 277803737U;
    uint hash_6 = (hash_5 >> 22U) ^ hash_5;
    float3 color_6 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_6 & 255U), float((hash_6 >> 8U) & 255U), float((hash_6 >> 16U) & 255U)) / 255.0f);
    return color_6 * color_6;
}

bool DebugSurfaceValue_0(uint debugView_1, float3 baseColor_0, float3 normal_14, float3 geometryNormal_0, float roughness_8, float metallic_3, float occlusion_0, uint materialId_0, float2 texCoord_0, out float3 value_1)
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
            value_1 = pow(normal_14 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 3U:
        {
            value_1 = pow(geometryNormal_0 * 0.5f + 0.5f, (float3)2.2000000476837158f);
            return true;
        }
    case 4U:
        {
            value_1 = (float3)pow(saturate(roughness_8), 2.2000000476837158f);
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

float3 OceanSprayDisplacement_0(uint _S634, int _S635, float2 _S636, float _S637, uint _S638)
{
    float3 displacement_2;
    int _S639;
    float4 _S640;
    float _S641;
    float3 displacement_3;
    StructuredBuffer<OceanData_0 > _S642 = gSetModelInstances_gOceanData_0[_S634];
    uint _S643 = 126U + _S642[_S635].parity_0 * 4U;
    float3 _S644 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                if(0U >= _S638)
                {
                    _S639 = int(0);
                    break;
                }
                OceanWaves_0 _S645 = _S642[_S635].waves_0;
                float _S646 = _S637 * 256.0f;
                float _S647 = max(log2(_S646 / _S642[_S635].waves_0.cascadeSizes_0[0U]), 0.0f);
                OceanTiles_0 _S648 = OceanTilesAt_0(_S636, 0U, _S642[_S635].waves_0.cascadeSizes_0[0U]);
                if((_S648.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = _S648.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S643].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S645.cascadeSizes_0[0U] + _S648.offsets_0[0U], _S647).xyz;
                }
                else
                {
                    displacement_2 = _S644;
                }
                if((_S648.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S648.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S643].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S645.cascadeSizes_0[0U] + _S648.offsets_0[1U], _S647).xyz;
                }
                if((_S648.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S648.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S643].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S645.cascadeSizes_0[0U] + _S648.offsets_0[2U], _S647).xyz;
                }
                _S639 = int(2);
                _S640 = _S645.cascadeSizes_0;
                _S641 = _S646;
                break;
            }
            if(_S639 != int(2))
            {
                break;
            }
            _S639 = int(1);
            break;
        }
        if(_S639 != int(1))
        {
            displacement_2 = _S644;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(1U >= _S638)
                {
                    _S639 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S649 = _S640;
                float _S650 = max(log2(_S641 / _S640[1U]), 0.0f);
                OceanTiles_0 _S651 = OceanTilesAt_0(_S636, 1U, _S640[1U]);
                if((_S651.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S651.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S643 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S649[1U] + _S651.offsets_0[0U], _S650).xyz;
                }
                if((_S651.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S651.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S643 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S649[1U] + _S651.offsets_0[1U], _S650).xyz;
                }
                if((_S651.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S651.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S643 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S649[1U] + _S651.offsets_0[2U], _S650).xyz;
                }
                _S639 = int(2);
                displacement_3 = _S644;
                break;
            }
            if(_S639 != int(2))
            {
                break;
            }
            _S639 = int(1);
            break;
        }
        if(_S639 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(2U >= _S638)
                {
                    _S639 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S652 = _S640;
                float _S653 = max(log2(_S641 / _S640[2U]), 0.0f);
                OceanTiles_0 _S654 = OceanTilesAt_0(_S636, 2U, _S640[2U]);
                if((_S654.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S654.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S643 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S652[2U] + _S654.offsets_0[0U], _S653).xyz;
                }
                if((_S654.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S654.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S643 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S652[2U] + _S654.offsets_0[1U], _S653).xyz;
                }
                if((_S654.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S654.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S643 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S652[2U] + _S654.offsets_0[2U], _S653).xyz;
                }
                _S639 = int(2);
                break;
            }
            if(_S639 != int(2))
            {
                break;
            }
            _S639 = int(1);
            break;
        }
        if(_S639 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(3U >= _S638)
                {
                    _S639 = int(0);
                    displacement_3 = displacement_2;
                    break;
                }
                float4 _S655 = _S640;
                float _S656 = max(log2(_S641 / _S640[3U]), 0.0f);
                OceanTiles_0 _S657 = OceanTilesAt_0(_S636, 3U, _S640[3U]);
                if((_S657.weights_0[0U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S657.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S643 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S655[3U] + _S657.offsets_0[0U], _S656).xyz;
                }
                if((_S657.weights_0[1U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S657.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S643 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S655[3U] + _S657.offsets_0[1U], _S656).xyz;
                }
                if((_S657.weights_0[2U]) > 0.0f)
                {
                    displacement_2 = displacement_2 + _S657.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S643 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S636 / _S655[3U] + _S657.offsets_0[2U], _S656).xyz;
                }
                _S639 = int(2);
                break;
            }
            if(_S639 != int(2))
            {
                break;
            }
            _S639 = int(1);
            break;
        }
        if(_S639 != int(1))
        {
            displacement_2 = displacement_3;
            break;
        }
        break;
    }
    return displacement_2;
}

float OceanDepthAt_0(uint _S658, int _S659, float3 _S660, bool _S661)
{
    StructuredBuffer<OceanData_0 > _S662 = gSetModelInstances_gOceanData_0[_S658];
    float metersPerUnit_2 = gPushConstants_0.metersPerUnit_0;
    float depth_0 = (_S662[_S659].surface_0.x - _S660.y) * gPushConstants_0.metersPerUnit_0;
    bool _S663;
    if(_S661)
    {
        _S663 = (abs(depth_0)) < (_S662[_S659].seaHeight_0);
    }
    else
    {
        _S663 = false;
    }
    float depth_1;
    if(_S663)
    {
        float2 over_0 = _S660.xz * metersPerUnit_2;
        depth_1 = depth_0 + OceanSprayDisplacement_0(_S658, _S659, over_0 - OceanSprayDisplacement_0(_S658, _S659, over_0 - OceanSprayDisplacement_0(_S658, _S659, over_0, 0.0f, 2U).xz, 0.0f, 2U).xz, 0.0f, 4U).y * saturate(2.0f - 2.0f * abs(depth_0) / _S662[_S659].seaHeight_0);
    }
    else
    {
        depth_1 = depth_0;
    }
    return depth_1;
}

float LightWaterDepth_0(uint _S664, int _S665, float3 _S666)
{
    bool _S667;
    if(gLightWaterKnown_0)
    {
        _S667 = all(_S666 == gLightWaterAt_0);
    }
    else
    {
        _S667 = false;
    }
    if(_S667)
    {
        return gLightWaterDepth_0;
    }
    return OceanDepthAt_0(_S664, _S665, _S666, false);
}

float SurroundingIor_0(float3 position_10)
{
    if(Skipped_0(4096U))
    {
        return 1.0f;
    }
    uint _S668 = gPushConstants_0.frameIndex_0;
    bool _S669;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
    {
        _S669 = (LightWaterDepth_0(_S668, int(0), position_10)) > 0.0f;
    }
    else
    {
        _S669 = false;
    }
    float _S670;
    if(_S669)
    {
        _S670 = 1.3400000333786011f;
    }
    else
    {
        _S670 = 1.0f;
    }
    return _S670;
}

float IorToFresnel0_0(float transmittedIor_0, float incidentIor_0)
{
    float r_1 = (transmittedIor_0 - incidentIor_0) / (transmittedIor_0 + incidentIor_0);
    return r_1 * r_1;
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

float3x3 SurfaceFrame_0(float3 normal_15, float4 tangent_3, float3 position_11, float4 texCoord01_8, TextureView_0 view_16, float faceSign_1)
{
    float3 _S671 = tangent_3.xyz;
    float3 alongU_2 = _S671 - normal_15 * dot(normal_15, _S671);
    float _S672 = tangent_3.w;
    bool _S673;
    if((abs(_S672)) > 0.5f)
    {
        _S673 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S671, _S671));
    }
    else
    {
        _S673 = false;
    }
    if(_S673)
    {
        float3x3 frame_2 = TangentFrame_0(normal_15, normalize(alongU_2), _S672, view_16);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_15);
    }
    return CotangentFrame_0(faceSign_1 * normal_15, position_11, view_16, texCoord01_8);
}

float3 Fresnel0ToIor_0(float3 fresnel0_0)
{
    float3 root_0 = sqrt(fresnel0_0);
    return (1.0f + root_0) / (1.0f - root_0);
}

float3 IorToFresnel0_1(float3 transmittedIor_1, float incidentIor_1)
{
    float3 r_2 = (transmittedIor_1 - incidentIor_1) / (transmittedIor_1 + incidentIor_1);
    return r_2 * r_2;
}

float3 IridescenceSensitivity_0(float opd_0, float3 shift_0)
{
    float phase_0 = 6.2831854820251465f * opd_0 * 9.99999971718068537e-10f;
    float3 var_0 = float3(4.327799808e+09f, 9.304599552e+09f, 6.612100096e+09f);
    float3 xyz_0 = float3(5.48560003844900113e-13f, 4.42010008238832852e-13f, 5.24810013155518895e-13f) * sqrt(6.2831854820251465f * var_0) * cos(float3(1.681e+06f, 1.7953e+06f, 2.2084e+06f) * phase_0 + shift_0) * exp(- (phase_0 * phase_0) * var_0);
    xyz_0[int(0)] = xyz_0[int(0)] + 9.74699989231449238e-14f * sqrt(2.845152256e+10f) * cos(2.2399e+06f * phase_0 + shift_0.x) * exp(-4.528200192e+09f * phase_0 * phase_0);
    float3 _S674 = xyz_0 / 1.06850002623559703e-07f;
    xyz_0 = _S674;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S674), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S674), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S674));
}

float3 IridescenceFresnel_0(float outsideIor_1, float filmIor_0, float cosine_0, float thickness_0, float3 baseF0_0)
{
    float ior_1 = lerp(outsideIor_1, filmIor_0, smoothstep(0.0f, 0.029999999329447746f, thickness_0));
    float cosTheta2Sq_0 = 1.0f - outsideIor_1 / ior_1 * (outsideIor_1 / ior_1) * (1.0f - cosine_0 * cosine_0);
    if(cosTheta2Sq_0 < 0.0f)
    {
        return (float3)1.0f;
    }
    float cosTheta2_0 = sqrt(cosTheta2Sq_0);
    float r0_0 = IorToFresnel0_0(ior_1, outsideIor_1);
    float r12_0 = r0_0 + (1.0f - r0_0) * pow(saturate(1.0f - cosine_0), 5.0f);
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
    float3 _S675 = (float3)0.0f;
    float3 _S676 = (float3)0.99989998340606689f;
    float3 baseIor_0 = Fresnel0ToIor_0(clamp(baseF0_0, _S675, _S676));
    float3 r1_0 = IorToFresnel0_1(baseIor_0, ior_1);
    float3 r23_0 = r1_0 + (1.0f - r1_0) * pow(saturate(1.0f - cosTheta2_0), 5.0f);
    float _S677 = 2.0f * ior_1 * thickness_0 * cosTheta2_0;
    float3 _S678 = 3.1415927410125732f - phi12_0 + select(baseIor_0 < ior_1, (float3)3.1415927410125732f, _S675);
    float3 r123_0 = clamp(r12_0 * r23_0, (float3)9.9999997473787516e-06f, _S676);
    float3 _S679 = sqrt(r123_0);
    float3 rs_0 = t121_0 * t121_0 * r23_0 / (1.0f - r123_0);
    float3 _S680 = r12_0 + rs_0;
    float3 _S681 = rs_0 - t121_0;
    uint m_0 = 1U;
    float3 cm_0 = _S681;
    float3 result_2 = _S680;
    for(;;)
    {
        if(m_0 <= 2U)
        {
        }
        else
        {
            break;
        }
        float3 cm_1 = cm_0 * _S679;
        float _S682 = float(m_0);
        float3 result_3 = result_2 + cm_1 * 2.0f * IridescenceSensitivity_0(_S682 * _S677, _S682 * _S678);
        m_0 = m_0 + 1U;
        cm_0 = cm_1;
        result_2 = result_3;
    }
    return max(result_2, _S675);
}

float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{
    float3 _S683;
    if(attenuationDistance_0 > 0.0f)
    {
        _S683 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));
    }
    else
    {
        _S683 = (float3)1.0f;
    }
    return _S683;
}

float3 ScatterPosition_0(uint _S684, uint _S685, float2 _S686, float _S687)
{
    float4 position_12 = mul(gSetView_gViewData_0[_S684][_S685].inverseViewProjection_1, float4((_S686 + 0.5f - gSetView_gViewData_0[_S684][_S685].viewport_0.xy) / gSetView_gViewData_0[_S684][_S685].viewport_0.zw * 2.0f - 1.0f, _S687, 1.0f));
    return position_12.xyz / position_12.w;
}

float ScatterThickness_0(float2 pixel_1, uint viewId_3, float3 position_13)
{
    float depth_2 = gSetGlobalTextures_gTextures_0[8U].Load(int3(int2(pixel_1), int(0))).x;
    if(depth_2 <= 0.0f)
    {
        return -1.0f;
    }
    return distance(position_13, ScatterPosition_0(gPushConstants_0.frameIndex_0, viewId_3, floor(pixel_1), depth_2));
}

float SheenAlbedo_0(float cosine_1, float roughness_9)
{
    float2 at_21 = saturate(float2(cosine_1, roughness_9)) * 11.0f;
    uint2 _S688 = min(uint2(at_21), uint2(10U, 10U));
    float2 t_4 = at_21 - float2(_S688);
    uint _S689 = _S688.y;
    uint _S690 = _S688.x;
    uint _S691 = _S689 * 12U + _S690;
    float _S692 = t_4.x;
    uint _S693 = (_S689 + 1U) * 12U + _S690;
    return lerp(lerp(kSheenAlbedo_0[_S691], kSheenAlbedo_0[_S691 + 1U], _S692), lerp(kSheenAlbedo_0[_S693], kSheenAlbedo_0[_S693 + 1U], _S692), t_4.y);
}

float3 EnvironmentDirection_0(float3 d_6)
{
    float angle_0 = - gPushConstants_0.environmentRotation_0;
    float c_1 = cos(angle_0);
    float s_2 = sin(angle_0);
    float _S694 = d_6.x;
    float _S695 = d_6.z;
    return float3(c_1 * _S694 + s_2 * _S695, d_6.y, - s_2 * _S694 + c_1 * _S695);
}

void ShBasis_0(float3 d_7, out float  _S696[int(9)])
{
    float _S697 = d_7.y;
    float _S698 = 0.48860299587249756f * _S697;
    float _S699 = d_7.z;
    float _S700 = 0.48860299587249756f * _S699;
    float _S701 = d_7.x;
    float _S702 = 0.48860299587249756f * _S701;
    float _S703 = 1.0925480127334595f * _S701;
    float _S704 = _S703 * _S697;
    float _S705 = 1.0925480127334595f * _S697 * _S699;
    float _S706 = 0.31539198756217957f * (3.0f * _S699 * _S699 - 1.0f);
    float _S707 = _S703 * _S699;
    float _S708 = 0.54627400636672974f * (_S701 * _S701 - _S697 * _S697);
    _S696[int(0)] = 0.28209498524665833f;
    _S696[int(1)] = _S698;
    _S696[int(2)] = _S700;
    _S696[int(3)] = _S702;
    _S696[int(4)] = _S704;
    _S696[int(5)] = _S705;
    _S696[int(6)] = _S706;
    _S696[int(7)] = _S707;
    _S696[int(8)] = _S708;
    return;
}

bool ClusterLights_0(float3 position_14, out uint first_2, out uint count_3)
{
    uint frameIndex_3 = gPushConstants_0.frameIndex_0;
    uint viewId_4 = gShadingViewId_0;
    ClusterView_0 cluster_0 = gSetModelInstances_gClusterViews_0[gPushConstants_0.frameIndex_0].Load(gShadingViewId_0);
    first_2 = 0U;
    count_3 = gPushConstants_0.lightCount_0;
    if((cluster_0.enabled_0) == 0U)
    {
        return false;
    }
    float4 clip_7 = mul(gSetView_gViewData_0[frameIndex_3][viewId_4].viewProjection_1, float4(position_14, 1.0f));
    float2 tiles_1 = float2(16.0f, 9.0f);
    uint2 _S709 = uint2(clamp(floor((clip_7.xy / clip_7.w * 0.5f + 0.5f) * tiles_1), (float2)0.0f, tiles_1 - 1.0f));
    uint2 range_1 = gSetModelInstances_gClusters_0[frameIndex_3].Load(viewId_4 * 3456U + (uint(clamp(floor(log2(1.0f + max(dot(cluster_0.depthPlane_0.xyz, position_14) + cluster_0.depthPlane_0.w, 0.0f) * cluster_0.depthInverseUnit_0) * cluster_0.depthScale_0), 0.0f, 23.0f)) * 9U + _S709.y) * 16U + _S709.x);
    first_2 = range_1.x;
    count_3 = range_1.y;
    return true;
}

float LightFalloff_0(LightData_0 light_4, float3 position_15, out float3 toLight_5)
{
    float attenuation_2;
    if((light_4.type_0) == 0U)
    {
        toLight_5 = - light_4.direction_0.xyz;
        attenuation_2 = 1.0f;
    }
    else
    {
        float3 offset_4 = light_4.positionRange_0.xyz - position_15;
        float _S710 = max(dot(offset_4, offset_4), 9.99999993922529029e-09f);
        toLight_5 = offset_4 * rsqrt(_S710);
        float attenuation_3 = 1.0f / max(_S710 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S711 = light_4.positionRange_0.w;
        if(_S711 > 0.0f)
        {
            float ratio_1 = sqrt(_S710) / _S711;
            float window_1 = saturate(1.0f - ratio_1 * ratio_1 * ratio_1 * ratio_1);
            attenuation_2 = attenuation_3 * (window_1 * window_1);
        }
        else
        {
            attenuation_2 = attenuation_3;
        }
        if((light_4.type_0) == 2U)
        {
            float cone_1 = saturate(dot(light_4.direction_0.xyz, - toLight_5) * light_4.spotScale_0 + light_4.spotOffset_0);
            attenuation_2 = attenuation_2 * (cone_1 * cone_1);
        }
    }
    if(attenuation_2 > 0.0f)
    {
        attenuation_2 = attenuation_2 * LightFog_0(light_4, position_15, toLight_5) * LightClouds_0(light_4, position_15, toLight_5);
    }
    else
    {
        attenuation_2 = 0.0f;
    }
    return attenuation_2;
}

float OceanLightDepth_0(float4 shape_0, float slice_0, uint sliceCount_0)
{
    float share_6 = slice_0 / float(sliceCount_0 - 1U);
    return lerp(shape_0.z, shape_0.w, share_6 * share_6);
}

float OceanLightLevelHeld_0(uint _S712, int _S713, uint _S714, uint _S715, float2 _S716, float _S717, out float2 _S718)
{
    StructuredBuffer<OceanData_0 > _S719 = gSetModelInstances_gOceanData_0[_S712];
    float size_4 = float(_S719[_S713].lightSize_0);
    uint entry_0 = _S714 * 2U + _S715;
    float4 shape_1 = _S719[_S713].lightLevels_0[entry_0];
    float2 shear_0;
    if(_S714 == 0U)
    {
        shear_0 = _S719[_S713].lightShear_0.xy;
    }
    else
    {
        shear_0 = _S719[_S713].lightShear_0.zw;
    }
    _S718 = (_S716 + shear_0 * _S717 - shape_1.xy) / shape_1.z;
    float _S720 = shape_1.w;
    if(!(_S717 < _S720))
    {
        return 0.0f;
    }
    float held_0 = saturate(min(min(_S718.x, _S718.y), size_4 - max(_S718.x, _S718.y)) / 8.0f);
    bool _S721;
    if((_S715 + 1U) < (_S719[_S713].lightLevelCount_0))
    {
        _S721 = _S720 < (_S719[_S713].lightLevels_0[entry_0 + 1U].w);
    }
    else
    {
        _S721 = false;
    }
    float held_1;
    if(_S721)
    {
        held_1 = held_0 * saturate((_S720 - _S717) / (_S720 - OceanLightDepth_0(shape_1, float(_S719[_S713].lightSliceCount_0 - 2U), _S719[_S713].lightSliceCount_0)));
    }
    else
    {
        held_1 = held_0;
    }
    return held_1;
}

float OceanLightHeld_0(uint _S722, int _S723, uint _S724, uint _S725, float2 _S726, float _S727)
{
    StructuredBuffer<OceanData_0 > _S728 = gSetModelInstances_gOceanData_0[_S722];
    if(_S724 != (_S728[_S723].light_0))
    {
        return 0.0f;
    }
    float2 at_22;
    uint _S729 = _S728[_S723].lightLevelCount_0;
    float held_2;
    if(0U < (_S728[_S723].lightLevelCount_0))
    {
        held_2 = max(0.0f, OceanLightLevelHeld_0(_S722, _S723, _S725, 0U, _S726, _S727, at_22));
    }
    else
    {
        held_2 = 0.0f;
    }
    float2 at_23;
    if(1U < _S729)
    {
        held_2 = max(held_2, OceanLightLevelHeld_0(_S722, _S723, _S725, 1U, _S726, _S727, at_23));
    }
    return held_2;
}

float LightWaterHeld_0(uint lightIndex_0, LightData_0 light_5, float3 position_16)
{
    bool _S730;
    if(Skipped_0(4096U))
    {
        _S730 = true;
    }
    else
    {
        _S730 = (light_5.type_0) != 0U;
    }
    if(_S730)
    {
        return 0.0f;
    }
    uint _S731 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {
        return 0.0f;
    }
    float _S732 = LightWaterDepth_0(_S731, int(0), position_16);
    float _S733;
    if(_S732 > 0.0f)
    {
        _S733 = OceanLightHeld_0(_S731, int(0), lightIndex_0, 0U, position_16.xz * gPushConstants_0.metersPerUnit_0, _S732);
    }
    else
    {
        _S733 = 0.0f;
    }
    return _S733;
}

int TracedShadowSlot_0(uint lightIndex_1)
{
    ShadowTraceData_0 _S734 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
    int _S735;
    if((_S734.lights_0.x) == lightIndex_1)
    {
        _S735 = int(0);
    }
    else
    {
        if((_S734.lights_0.y) == lightIndex_1)
        {
            _S735 = int(1);
        }
        else
        {
            if((_S734.lights_0.z) == lightIndex_1)
            {
                _S735 = int(2);
            }
            else
            {
                if((_S734.lights_0.w) == lightIndex_1)
                {
                    _S735 = int(3);
                }
                else
                {
                    _S735 = int(-1);
                }
            }
        }
    }
    return _S735;
}

struct ShadowMapPlace_0
{
    ShadowData_0 view_17;
    float2 uv_7;
    float depth_3;
};

uint PlaceInShadowMap_0(uint lightIndex_2, LightData_0 light_6, float3 position_17, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_8)
{
    float4x4 _S736 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S737 = (float4)0.0f;
    ShadowData_0 _S738 = { _S736, _S736, _S737, _S737, (uint4)0U };
    float2 _S739 = (float2)0.0f;
    place_8.view_17 = _S738;
    place_8.uv_7 = _S739;
    place_8.depth_3 = 0.0f;
    uint frameIndex_4 = gPushConstants_0.frameIndex_0;
    uint first_3 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_2);
    if(first_3 == 4294967295U)
    {
        return 1U;
    }
    bool _S740;
    uint viewIndex_0;
    if((light_6.type_0) == 1U)
    {
        float3 d_8 = position_17 - light_6.positionRange_0.xyz;
        float3 a_4 = abs(d_8);
        float _S741 = a_4.x;
        float _S742 = a_4.y;
        if(_S741 >= _S742)
        {
            _S740 = _S741 >= (a_4.z);
        }
        else
        {
            _S740 = false;
        }
        if(_S740)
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
            if(_S742 >= (a_4.z))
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
        viewIndex_0 = first_3 + viewIndex_0;
    }
    else
    {
        viewIndex_0 = first_3;
    }
    float2 atlasSize_0;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_0[int(0)], atlasSize_0[int(1)]);
    float2 _S743 = 1.0f / atlasSize_0;
    uint _S744;
    if((light_6.type_0) == 0U)
    {
        _S744 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    }
    else
    {
        _S744 = 1U;
    }
    uint cascade_4 = 0U;
    for(;;)
    {
        if(cascade_4 < _S744)
        {
        }
        else
        {
            break;
        }
        ShadowData_0 shadow_2 = gSetModelInstances_gShadowViews_0[frameIndex_4].Load(viewIndex_0 + cascade_4);
        float texelSize_0 = shadow_2.params_0.x;
        float texelSize_1;
        if((shadow_2.params_0.y) > 0.0f)
        {
            texelSize_1 = texelSize_0 * length(position_17 - light_6.positionRange_0.xyz);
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
        float _S745 = min(abs(nDotL_1), 1.0f);
        float4 clip_8 = mul(shadow_2.viewProjection_0, float4(position_17 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S745 * _S745))), 1.0f));
        float _S746 = clip_8.w;
        if(_S746 <= 0.0f)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float3 ndc_0 = clip_8.xyz / _S746;
        float2 local_1 = ndc_0.xy * 0.5f + 0.5f;
        float2 _S747 = shadow_2.atlasRect_0.zw;
        float2 margin_0 = 2.5f * _S743 / _S747;
        if(any(local_1 < margin_0))
        {
            _S740 = true;
        }
        else
        {
            _S740 = any(local_1 > (1.0f - margin_0));
        }
        bool _S748;
        if(_S740)
        {
            _S748 = true;
        }
        else
        {
            _S748 = (ndc_0.z) < 0.0f;
        }
        if(_S748)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float _S749 = ndc_0.z;
        if(_S749 > 1.0f)
        {
            return 2U;
        }
        place_8.view_17 = shadow_2;
        place_8.uv_7 = shadow_2.atlasRect_0.xy + local_1 * _S747;
        place_8.depth_3 = _S749;
        return 0U;
    }
    return 1U;
}

float ShadowTexelSize_0(ShadowData_0 view_18, float toLightDistance_0)
{
    float _S750 = view_18.params_0.x;
    float _S751;
    if((view_18.params_0.y) > 0.0f)
    {
        _S751 = toLightDistance_0;
    }
    else
    {
        _S751 = 1.0f;
    }
    return _S750 * _S751;
}

float ShadowViewDistance_0(ShadowData_0 view_19, float depth_4)
{
    float n_3 = view_19.params_0.z;
    float f_3 = view_19.params_0.w;
    float _S752;
    if((view_19.params_0.y) > 0.0f)
    {
        _S752 = n_3 * f_3 / max(n_3 + depth_4 * (f_3 - n_3), 9.999999960041972e-13f);
    }
    else
    {
        _S752 = f_3 - depth_4 * (f_3 - n_3);
    }
    return _S752;
}

float ShadowPenumbraHalfWidth_0(LightData_0 light_7, float d_9, float s_3)
{
    float _S753;
    if((light_7.type_0) == 0U)
    {
        _S753 = d_9 * tan(light_7.size_0);
    }
    else
    {
        _S753 = light_7.size_0 * d_9 / max(s_3 - d_9, 0.0010000000474974513f);
    }
    return _S753;
}

float ShadowMapFilter_0(float2 uv_8, float depth_5)
{
    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S754 = 1.0f / atlasSize_1;
    int y_0 = int(-1);
    float lit_2 = 0.0f;
    for(;;)
    {
        if(y_0 <= int(1))
        {
        }
        else
        {
            break;
        }
        int x_2 = int(-1);
        for(;;)
        {
            if(x_2 <= int(1))
            {
            }
            else
            {
                break;
            }
            float2 st_0 = (uv_8 + float2(float(x_2), float(y_0)) * _S754) * atlasSize_1 - 0.5f;
            float2 base_0 = floor(st_0);
            float2 f_4 = st_0 - base_0;
            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_0 + 1.0f) * _S754);
            float4 visible_0 = select(stored_0 <= depth_5, (float4)1.0f, (float4)0.0f);
            float _S755 = f_4.x;
            float lit_3 = lit_2 + lerp(lerp(visible_0.w, visible_0.z, _S755), lerp(visible_0.x, visible_0.y, _S755), f_4.y);
            x_2 = x_2 + int(1);
            lit_2 = lit_3;
        }
        y_0 = y_0 + int(1);
    }
    return lit_2 / 9.0f;
}

void ShadowBasis_0(float3 n_4, out float3 t_5, out float3 b_3)
{
    float _S756 = n_4.z;
    float s_4;
    if(_S756 >= 0.0f)
    {
        s_4 = 1.0f;
    }
    else
    {
        s_4 = -1.0f;
    }
    float a_5 = -1.0f / (s_4 + _S756);
    float _S757 = n_4.x;
    float _S758 = n_4.y;
    float c_2 = _S757 * _S758 * a_5;
    t_5 = float3(1.0f + s_4 * _S757 * _S757 * a_5, s_4 * c_2, - s_4 * _S757);
    b_3 = float3(c_2, s_4 + _S758 * _S758 * a_5, - _S758);
    return;
}

float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_9, float3 position_18, float3 normal_16, float texelSize_2)
{
    float3 t_6;
    float3 b_4;
    ShadowBasis_0(normal_16, t_6, b_4);
    float3  _S759[int(3)] = { position_18, position_18 + t_6 * texelSize_2, position_18 + b_4 * texelSize_2 };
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
        float4 clip_9 = mul(place_9.view_17.viewProjection_0, float4(_S759[i_0], 1.0f));
        float3 ndc_1 = clip_9.xyz / max(clip_9.w, 9.99999997475242708e-07f);
        projected_0[i_0] = float3(place_9.view_17.atlasRect_0.xy + (ndc_1.xy * 0.5f + 0.5f) * place_9.view_17.atlasRect_0.zw, ndc_1.z);
        i_0 = i_0 + 1U;
    }
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S760 = du_0.x;
    float _S761 = dv_0.y;
    float _S762 = du_0.y;
    float _S763 = dv_0.x;
    float determinant_0 = _S760 * _S761 - _S762 * _S763;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {
        return (float2)0.0f;
    }
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S761 - dzV_0 * _S762, dzV_0 * _S760 - dzU_0 * _S763) / determinant_0;
}

float InterleavedGradientNoise_0(float2 pixel_2)
{
    return frac(52.982917785644531f * frac(dot(pixel_2, float2(0.067110560834407806f, 0.0058371499180793762f))));
}

float ShadowMapSoft_0(ShadowMapPlace_0 place_10, LightData_0 light_8, float3 position_19, float3 geometryNormal_2)
{
    float toLightDistance_1;
    if((light_8.type_0) == 0U)
    {
        toLightDistance_1 = 1.0e+09f;
    }
    else
    {
        toLightDistance_1 = length(light_8.positionRange_0.xyz - position_19);
    }
    float texelSize_3 = ShadowTexelSize_0(place_10.view_17, toLightDistance_1);
    float widest_0 = ShadowPenumbraHalfWidth_0(light_8, max(ShadowViewDistance_0(place_10.view_17, place_10.depth_3) - place_10.view_17.params_0.z, 0.0f), toLightDistance_1) / texelSize_3;
    bool _S764;
    if((light_8.size_0) <= 0.0f)
    {
        _S764 = true;
    }
    else
    {
        _S764 = widest_0 < 1.5f;
    }
    if(_S764)
    {
        float _S765 = ShadowMapFilter_0(place_10.uv_7, place_10.depth_3);
        return _S765;
    }
    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_1 = 1.0f / atlasSize_2;
    float2 _S766 = place_10.view_17.atlasRect_0.xy;
    float2 _S767 = _S766 + texel_1;
    float2 _S768 = _S766 + place_10.view_17.atlasRect_0.zw - texel_1;
    float2 gradient_5 = ShadowReceiverGradient_0(place_10, position_19, geometryNormal_2, texelSize_3);
    float _S769 = abs(dot(abs(gradient_5), texel_1)) * 2.0f + 9.9999997473787516e-06f;
    float _S770 = InterleavedGradientNoise_0(float2(gFragmentPixel_0)) * 6.2831854820251465f;
    float _S771 = min(widest_0, 16.0f);
    uint tapIt_0 = 0U;
    float blockerSum_0 = 0.0f;
    float blockerCount_0 = 0.0f;
    for(;;)
    {
        if(tapIt_0 < 16U)
        {
        }
        else
        {
            break;
        }
        float _S772 = float(tapIt_0);
        float angle_1 = _S772 * 2.3999631404876709f;
        float2 uv_9 = clamp(place_10.uv_7 + _S771 * sqrt((_S772 + 0.5f) / 16.0f) * float2(cos(angle_1), sin(angle_1)) * texel_1, _S767, _S768);
        float stored_1 = gSetGlobalTextures_gTextures_0[11U].Load(int3(int2(uv_9 * atlasSize_2), int(0))).x;
        float plane_0 = place_10.depth_3 + dot(gradient_5, uv_9 - place_10.uv_7);
        if(stored_1 > (plane_0 + _S769))
        {
            float blockerCount_1 = blockerCount_0 + 1.0f;
            blockerSum_0 = blockerSum_0 + max(ShadowViewDistance_0(place_10.view_17, plane_0) - ShadowViewDistance_0(place_10.view_17, stored_1), 0.0f);
            blockerCount_0 = blockerCount_1;
        }
        tapIt_0 = tapIt_0 + 1U;
    }
    if(blockerCount_0 <= 0.0f)
    {
        return 1.0f;
    }
    if(blockerCount_0 >= 16.0f)
    {
        return 0.0f;
    }
    float _S773 = min(ShadowPenumbraHalfWidth_0(light_8, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S773 < 1.5f)
    {
        float _S774 = ShadowMapFilter_0(place_10.uv_7, place_10.depth_3);
        return _S774;
    }
    tapIt_0 = 0U;
    float lit_4 = 0.0f;
    for(;;)
    {
        if(tapIt_0 < 16U)
        {
        }
        else
        {
            break;
        }
        float _S775 = float(tapIt_0);
        float angle_2 = _S775 * 2.3999631404876709f + _S770;
        float2 st_1 = clamp(place_10.uv_7 + _S773 * sqrt((_S775 + 0.5f) / 16.0f) * float2(cos(angle_2), sin(angle_2)) * texel_1, _S767, _S768) * atlasSize_2 - 0.5f;
        float2 base_1 = floor(st_1);
        float2 f_5 = st_1 - base_1;
        float2 corner_1 = (base_1 + 0.5f) * texel_1 - place_10.uv_7;
        float4 plane_1 = place_10.depth_3 + float4(dot(gradient_5, corner_1 + float2(0.0f, texel_1.y)), dot(gradient_5, corner_1 + texel_1), dot(gradient_5, corner_1 + float2(texel_1.x, 0.0f)), dot(gradient_5, corner_1));
        float4 stored_2 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_1 + 1.0f) * texel_1);
        float4 visible_1 = select(stored_2 <= (plane_1 + _S769), (float4)1.0f, (float4)0.0f);
        float _S776 = f_5.x;
        float lit_5 = lit_4 + lerp(lerp(visible_1.w, visible_1.z, _S776), lerp(visible_1.x, visible_1.y, _S776), f_5.y);
        tapIt_0 = tapIt_0 + 1U;
        lit_4 = lit_5;
    }
    return lit_4 / 16.0f;
}

float3 ShadowTransmittance_0(ShadowMapPlace_0 place_11, bool receives_0)
{
    float2 size_5;
    gSetGlobalTextures_gTextures_0[81U].GetDimensions(size_5[int(0)], size_5[int(1)]);
    bool _S777 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S778 = place_11.view_17.atlasRect_0.xy;
    float2 _S779 = _S778 * size_5;
    float2 _S780 = (_S778 + place_11.view_17.atlasRect_0.zw) * size_5 - 1.0f;
    float2 st_2 = place_11.uv_7 * size_5 - 0.5f;
    float2 base_2 = floor(st_2);
    float2 f_6 = st_2 - base_2;
    float2 inverse_1 = 1.0f - f_6;
    float2 _S781 = 3.0f * f_6;
    float2 _S782 = _S781 * f_6;
    float2 _S783 = _S782 * f_6;
    float2  _S784[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_6 * f_6 + _S783) / 6.0f, (1.0f + _S781 + _S782 - _S783) / 6.0f, f_6 * f_6 * f_6 / 6.0f };
    float3 _S785 = (float3)0.0f;
    int y_1 = int(0);
    float3 through_0 = _S785;
    for(;;)
    {
        if(y_1 < int(4))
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
            float4 texel_2 = gSetGlobalTextures_gTextures_0[81U].Load(int3(int2(clamp(base_2 + float2(float(x_3 - int(1)), float(y_1 - int(1))), _S779, _S780)), int(0)));
            bool behind_1 = (place_11.depth_3) < (texel_2.w);
            float3 value_2;
            if(_S777)
            {
                float _S786;
                if(behind_1)
                {
                    _S786 = 0.0f;
                }
                else
                {
                    _S786 = 1.0f;
                }
                if(receives_0)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = _S785;
                }
                value_2 = _S786 + value_2;
            }
            else
            {
                if(behind_1)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = (float3)1.0f;
                }
            }
            float3 through_1 = through_0 + _S784[x_3].x * _S784[y_1].y * value_2;
            x_3 = x_3 + int(1);
            through_0 = through_1;
        }
        y_1 = y_1 + int(1);
    }
    return through_0;
}

float3 ShadowFactor_0(uint lightIndex_3, LightData_0 light_9, float3 position_20, float3 geometryNormal_3, float3 toLight_7)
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
    bool _S787 = slot_0 >= int(0);
    float shadow_3;
    if(_S787)
    {
        shadow_3 = gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];
    }
    else
    {
        shadow_3 = 1.0f;
    }
    bool _S788;
    if(_S787)
    {
        if(!transmittance_0)
        {
            _S788 = true;
        }
        else
        {
            _S788 = shadow_3 <= 0.0f;
        }
    }
    else
    {
        _S788 = false;
    }
    if(_S788)
    {
        return (float3)shadow_3;
    }
    ShadowMapPlace_0 place_12;
    uint _S789 = PlaceInShadowMap_0(lightIndex_3, light_9, position_20, geometryNormal_3, toLight_7, place_12);
    if(_S789 != 0U)
    {
        return (float3)shadow_3;
    }
    if(slot_0 < int(0))
    {
        float _S790 = ShadowMapSoft_0(place_12, light_9, position_20, geometryNormal_3);
        shadow_3 = _S790;
    }
    if(transmittance_0)
    {
        _S788 = shadow_3 > 0.0f;
    }
    else
    {
        _S788 = false;
    }
    float3 _S791;
    if(_S788)
    {
        _S791 = shadow_3 * ShadowTransmittance_0(place_12, !gShadingTransmissive_0);
    }
    else
    {
        _S791 = (float3)shadow_3;
    }
    return _S791;
}

float OceanFresnelIn_0(float cosine_2)
{
    float sine_0 = sqrt(max(1.0f - cosine_2 * cosine_2, 0.0f)) / 1.3400000333786011f;
    float cosineOut_0 = sqrt(1.0f - sine_0 * sine_0);
    float _S792 = 1.3400000333786011f * cosineOut_0;
    float s_5 = (cosine_2 - _S792) / (cosine_2 + _S792);
    float _S793 = 1.3400000333786011f * cosine_2;
    float p_3 = (cosineOut_0 - _S793) / (cosineOut_0 + _S793);
    return 0.5f * (s_5 * s_5 + p_3 * p_3);
}

float OceanLightMean_0(float cosine_3)
{
    return cosine_3 * (1.0f - OceanFresnelIn_0(cosine_3));
}

float3 OceanSeenOptics_0(float3 optics_0)
{
    float _S794 = optics_0.x;
    float scattering_0 = _S794 * optics_0.y;
    float _S795 = optics_0.z;
    float cone_2 = 0.54553759098052979f * scattering_0 * (1.0f - _S795);
    float _S796 = _S794 - cone_2;
    float _S797 = scattering_0 - cone_2;
    return float3(_S796, _S797 / _S796, scattering_0 * _S795 / max(_S797, 9.999999960041972e-13f));
}

float3 OceanWaterLeft_0(uint _S798, int _S799, float _S800)
{
    StructuredBuffer<OceanData_0 > _S801 = gSetModelInstances_gOceanData_0[_S798];
    float3 _S802 = (float3)0.0f;
    uint it_0 = 0U;
    float3 left_2 = _S802;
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
        float3 left_3 = left_2 + _S801[_S799].waterRgb_0[it_0].xyz * exp(- OceanSeenOptics_0(_S801[_S799].waterOptics_0[it_0].xyz).x * _S800);
        it_0 = it_0 + 1U;
        left_2 = left_3;
    }
    return max(left_2, _S802);
}

uint OceanLightImageWidth_0(uint _S803, int _S804)
{
    return gSetModelInstances_gOceanData_0[_S803][_S804].lightSize_0 * 4U;
}

uint OceanLightImageHeight_0(uint _S805, int _S806)
{
    return gSetModelInstances_gOceanData_0[_S805][_S806].lightSize_0 * (gSetModelInstances_gOceanData_0[_S805][_S806].lightSliceCount_0 / 4U) * gSetModelInstances_gOceanData_0[_S805][_S806].lightLevelCount_0 * gSetModelInstances_gOceanData_0[_S805][_S806].lightSideCount_0;
}

float2 OceanLightLevelAt_0(uint _S807, int _S808, uint _S809, uint _S810, float2 _S811, float _S812)
{
    float size_6 = float(gSetModelInstances_gOceanData_0[_S807][_S808].lightSize_0);
    float _S813 = gSetModelInstances_gOceanData_0[_S807][_S808].lightLevels_0[_S809 * 2U + _S810].z;
    float slice_1 = float(gSetModelInstances_gOceanData_0[_S807][_S808].lightSliceCount_0 - 1U) * sqrt(saturate((_S812 - _S813) / (gSetModelInstances_gOceanData_0[_S807][_S808].lightLevels_0[_S809 * 2U + _S810].w - _S813)));
    uint _S814 = min(uint(slice_1), gSetModelInstances_gOceanData_0[_S807][_S808].lightSliceCount_0 - 2U);
    float2 _S815 = clamp(_S811, (float2)0.5f, (float2)(size_6 - 0.5f));
    float2 _S816 = float2(float(OceanLightImageWidth_0(_S807, _S808)), float(OceanLightImageHeight_0(_S807, _S808)));
    uint _S817 = (_S809 * gSetModelInstances_gOceanData_0[_S807][_S808].lightLevelCount_0 + _S810) * gSetModelInstances_gOceanData_0[_S807][_S808].lightSliceCount_0 + _S814;
    float2  focusings_0[int(2)];
    focusings_0[0U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(_S817 % 4U, _S817 / 4U)) * size_6 + _S815) / _S816, 0.0f).xy;
    uint instance_6 = _S817 + 1U;
    focusings_0[1U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(instance_6 % 4U, instance_6 / 4U)) * size_6 + _S815) / _S816, 0.0f).xy;
    float2 focusing_0 = lerp(focusings_0[int(0)], focusings_0[int(1)], (float2)saturate(slice_1 - float(_S814)));
    float _S818 = focusing_0.y;
    return float2(lerp(_S818, focusing_0.x, saturate(_S812 / _S813)), _S818);
}

float OceanLightFocusing_0(uint _S819, int _S820, uint _S821, uint _S822, float2 _S823, float _S824, float2 _S825, out float _S826, out float _S827)
{
    StructuredBuffer<OceanData_0 > _S828 = gSetModelInstances_gOceanData_0[_S819];
    _S826 = 1.0f;
    _S827 = 0.0f;
    if(_S821 != (_S828[_S820].light_0))
    {
        return 1.0f;
    }
    float  helds_0[int(2)];
    float2  ats_0[int(2)];
    helds_0[0U] = 0.0f;
    float2 _S829 = (float2)0.0f;
    ats_0[0U] = _S829;
    uint _S830 = _S828[_S820].lightLevelCount_0;
    if(0U < (_S828[_S820].lightLevelCount_0))
    {
        float _S831 = OceanLightLevelHeld_0(_S819, _S820, _S822, 0U, _S823, _S824, ats_0[0U]);
        helds_0[0U] = _S831;
        ats_0[0U] = ats_0[0U] + _S825 * 1.5f;
    }
    helds_0[1U] = 0.0f;
    ats_0[1U] = _S829;
    if(1U < _S830)
    {
        float _S832 = OceanLightLevelHeld_0(_S819, _S820, _S822, 1U, _S823, _S824, ats_0[1U]);
        helds_0[1U] = _S832;
        ats_0[1U] = ats_0[1U] + _S825 * 1.5f;
    }
    float2 _S833 = (float2)1.0f;
    bool _S834;
    if((helds_0[1U]) > 0.0f)
    {
        _S834 = !((helds_0[0U]) >= 1.0f);
    }
    else
    {
        _S834 = false;
    }
    float2 light_10;
    if(_S834)
    {
        float2 _S835 = lerp(_S833, OceanLightLevelAt_0(_S819, _S820, _S822, 1U, ats_0[1U], _S824), (float2)helds_0[1U]);
        _S826 = _S826 * (1.0f - helds_0[1U]);
        light_10 = _S835;
    }
    else
    {
        light_10 = _S833;
    }
    if((helds_0[0U]) > 0.0f)
    {
        float2 _S836 = lerp(light_10, OceanLightLevelAt_0(_S819, _S820, _S822, 0U, ats_0[0U], _S824), (float2)helds_0[0U]);
        _S826 = _S826 * (1.0f - helds_0[0U]);
        light_10 = _S836;
    }
    float _S837 = light_10.x;
    _S827 = _S837 - light_10.y;
    return _S837;
}

float3 LightWater_0(uint lightIndex_4, LightData_0 light_11, float3 position_21, float3 geometryNormal_4, inout float3 toLight_8, float3 shadow_4, out float3 unfocused_0, out float swing_0)
{
    unfocused_0 = (float3)0.0f;
    swing_0 = 0.0f;
    if(Skipped_0(4096U))
    {
        return shadow_4;
    }
    uint _S838 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S839 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S839[int(0)].present_0) == 0U)
    {
        return shadow_4;
    }
    float metersPerUnit_3 = gPushConstants_0.metersPerUnit_0;
    float _S840 = LightWaterDepth_0(_S838, int(0), position_21);
    if((light_11.type_0) == 0U)
    {
        if(!(_S840 > 0.0f))
        {
            return shadow_4;
        }
        float cosine_4 = saturate(toLight_8.y);
        float2 across_3 = toLight_8.xz / 1.3400000333786011f;
        float bent_0 = sqrt(max(1.0f - dot(across_3, across_3), 9.99999997475242708e-07f));
        toLight_8 = float3(across_3.x, bent_0, across_3.y);
        float3 through_2 = OceanLightMean_0(cosine_4) / bent_0 * OceanWaterLeft_0(_S838, int(0), _S840 / bent_0);
        if(lightIndex_4 != (_S839[int(0)].light_0))
        {
            return through_2 * shadow_4;
        }
        float rest_0;
        float _S841 = OceanLightFocusing_0(_S838, int(0), lightIndex_4, 0U, position_21.xz * metersPerUnit_3, _S840, geometryNormal_4.xz, rest_0, swing_0);
        unfocused_0 = through_2;
        return through_2 * (_S841 + (shadow_4 - 1.0f) * rest_0);
    }
    float lightDepth_0 = (_S839[int(0)].surface_0.x - light_11.positionRange_0.y) * metersPerUnit_3;
    bool _S842 = _S840 > 0.0f;
    bool _S843;
    if(!_S842)
    {
        _S843 = !(lightDepth_0 > 0.0f);
    }
    else
    {
        _S843 = false;
    }
    if(_S843)
    {
        return shadow_4;
    }
    float meters_0 = distance(light_11.positionRange_0.xyz, position_21) * metersPerUnit_3;
    if(_S842)
    {
        _S843 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S843 = false;
    }
    float under_2;
    if(_S843)
    {
        under_2 = 1.0f;
    }
    else
    {
        under_2 = max(_S840, lightDepth_0) / max(abs(_S840 - lightDepth_0), 9.99999997475242708e-07f);
    }
    float3 _S844 = OceanWaterLeft_0(_S838, int(0), meters_0 * under_2);
    if(_S842)
    {
        _S843 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S843 = false;
    }
    float3 _S845;
    if(_S843)
    {
        _S845 = _S844;
    }
    else
    {
        _S845 = (1.0f - OceanFresnelIn_0(abs(toLight_8.y))) * _S844;
    }
    return _S845 * shadow_4;
}

float3 LightAttenuationWater_0(uint lightIndex_5, LightData_0 light_12, float3 position_22, float3 geometryNormal_5, out float3 toLight_9, out float3 unfocused_1, out float swing_1)
{
    float3 _S846 = (float3)0.0f;
    unfocused_1 = _S846;
    swing_1 = 0.0f;
    float falloff_0 = LightFalloff_0(light_12, position_22, toLight_9);
    if(falloff_0 <= 0.0f)
    {
        return _S846;
    }
    float3 shadow_5;
    if((LightWaterHeld_0(lightIndex_5, light_12, position_22)) < 1.0f)
    {
        float3 _S847 = ShadowFactor_0(lightIndex_5, light_12, position_22, geometryNormal_5, toLight_9);
        shadow_5 = _S847;
    }
    else
    {
        shadow_5 = (float3)1.0f;
    }
    float3 attenuation_4 = LightWater_0(lightIndex_5, light_12, position_22, geometryNormal_5, toLight_9, shadow_5, unfocused_1, swing_1);
    unfocused_1 = unfocused_1 * falloff_0;
    return falloff_0 * attenuation_4;
}

float3 LightAttenuationWater_1(uint lightIndex_6, LightData_0 light_13, float3 position_23, float3 geometryNormal_6, out float3 toLight_10)
{
    float3 unfocused_2;
    float swing_2;
    float3 _S848 = LightAttenuationWater_0(lightIndex_6, light_13, position_23, geometryNormal_6, toLight_10, unfocused_2, swing_2);
    return _S848;
}

float3 FresnelSchlick_0(float3 f0_3, float f90_2, float cosine_5)
{
    return f0_3 + (f90_2 - f0_3) * pow(saturate(1.0f - cosine_5), 5.0f);
}

struct Surface_0
{
    float3 diffuseColor_0;
    float3 f0_4;
    float f90_3;
    float roughness_10;
    float occlusion_1;
    float3 normal_17;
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
    float sea_0;
    float3 seaUp_0;
    float2 seaPlace_0;
    float seaWide_0;
    float seaFoam_0;
};

bool FogIrradianceAt_0(uint _S849, int _S850, float _S851, out uint _S852, out float _S853)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S854 = gSetModelInstances_gAerialPerspectiveData_0[_S849];
    _S852 = 0U;
    _S853 = 0.0f;
    bool _S855;
    if((_S854[_S850].enabled_2) == 0U)
    {
        _S855 = true;
    }
    else
    {
        _S855 = (_S854[_S850].fog_0.x) <= 0.0f;
    }
    if(_S855)
    {
        _S855 = true;
    }
    else
    {
        _S855 = (_S854[_S850].fogIrradiance_0) == 0U;
    }
    if(_S855)
    {
        return false;
    }
    float _S856 = FogDepthToSky_1(_S849, _S850, AerialPerspectiveAltitude_0(_S849, _S850, _S854[_S850].groundHeight_0), 1.0f);
    if(!(_S856 > 0.0f))
    {
        return false;
    }
    float at_24 = (1.0f - saturate(FogDepthToSky_1(_S849, _S850, AerialPerspectiveAltitude_0(_S849, _S850, _S851), 1.0f) / _S856)) * 7.0f;
    uint _S857 = min(uint(at_24), 6U);
    _S852 = _S857;
    _S853 = saturate(at_24 - float(_S857));
    return true;
}

float3 EnvironmentIrradiance_0(int _S858, float3 _S859, float _S860)
{
    float  _S861[int(9)];
    ShBasis_0(EnvironmentDirection_0(_S859), _S861);
    float  _S862[int(9)] = _S861;
    uint _S863 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S864 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S865;
    if(!Skipped_0(2048U))
    {
        _S865 = (_S864[int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S865 = false;
    }
    uint level_5;
    float along_4;
    bool _S866 = FogIrradianceAt_0(_S863, int(0), _S860, level_5, along_4);
    float3 coefficient_0 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[0U].xyz;
    float3 coefficient_1;
    if(_S865)
    {
        coefficient_1 = coefficient_0 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_0;
    }
    float3 next_3;
    if(_S866)
    {
        float3 below_0 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_0, next_3, (float3)along_4);
    }
    float3 _S867 = coefficient_1 * _S862[0U];
    float3 coefficient_2 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[1U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_2 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_2;
    }
    if(_S866)
    {
        float3 below_1 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_1, next_3, (float3)along_4);
    }
    float3 result_4 = _S867 + coefficient_1 * _S862[1U];
    float3 coefficient_3 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[2U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_3 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_3;
    }
    if(_S866)
    {
        float3 below_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_2, next_3, (float3)along_4);
    }
    float3 result_5 = result_4 + coefficient_1 * _S862[2U];
    float3 coefficient_4 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[3U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_4 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_4;
    }
    if(_S866)
    {
        float3 below_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_3, next_3, (float3)along_4);
    }
    float3 result_6 = result_5 + coefficient_1 * _S862[3U];
    float3 coefficient_5 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[4U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_5 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_5;
    }
    if(_S866)
    {
        float3 below_4 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_4, next_3, (float3)along_4);
    }
    float3 result_7 = result_6 + coefficient_1 * _S862[4U];
    float3 coefficient_6 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[5U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_6 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_6;
    }
    if(_S866)
    {
        float3 below_5 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_5, next_3, (float3)along_4);
    }
    float3 result_8 = result_7 + coefficient_1 * _S862[5U];
    float3 coefficient_7 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[6U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_7 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_7;
    }
    if(_S866)
    {
        float3 below_6 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_6, next_3, (float3)along_4);
    }
    float3 result_9 = result_8 + coefficient_1 * _S862[6U];
    float3 coefficient_8 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[7U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_8 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_8;
    }
    if(_S866)
    {
        float3 below_7 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_7, next_3, (float3)along_4);
    }
    float3 result_10 = result_9 + coefficient_1 * _S862[7U];
    float3 coefficient_9 = gSetModelInstances_gEnvironment_0[_S858].irradiance_0[8U].xyz;
    if(_S865)
    {
        coefficient_1 = coefficient_9 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_1 = coefficient_9;
    }
    if(_S866)
    {
        float3 below_8 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(1U + level_5), int(0))).xyz;
        if((level_5 + 2U) < 8U)
        {
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(2U + level_5), int(0))).xyz;
        }
        else
        {
            next_3 = (float3)0.0f;
        }
        coefficient_1 = coefficient_1 + lerp(below_8, next_3, (float3)along_4);
    }
    float3 result_11 = result_10 + coefficient_1 * _S862[8U];
    return max(result_11, (float3)0.0f) * gPushConstants_0.environmentIntensity_0;
}

float3 ScatterLight_0(Surface_0 surface_1, float3 view_20, float3 position_24, float3 albedo_2, float3 throughVolume_0)
{
    float _S868 = max(dot(surface_1.normal_17, view_20), 9.9999997473787516e-05f);
    float _S869 = max(surface_1.sheenColor_0.x, max(surface_1.sheenColor_0.y, surface_1.sheenColor_0.z));
    float _S870 = position_24.y;
    float _S871 = 1.0f - _S869 * SheenAlbedo_0(_S868, surface_1.sheenRoughness_0);
    float3 _S872 = (surface_1.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_1.normal_17, _S870) * albedo_2 + EnvironmentIrradiance_0(int(0), - surface_1.normal_17, _S870) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_1.f0_4, surface_1.f90_3, surface_1.roughness_10, _S868)) * _S871;
    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S873 = ClusterLights_0(position_24, clusterFirst_0, clusterCount_0);
    uint clusterIt_0 = 0U;
    float3 result_12 = _S872;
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
        if(_S873)
        {
            lightIt_1 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_0 + clusterIt_0);
        }
        else
        {
            lightIt_1 = clusterIt_0;
        }
        LightData_0 light_14 = gSetModelInstances_gLights_0.Load(lightIt_1);
        float3 toLight_11;
        float3 attenuation_5 = LightAttenuationWater_1(lightIt_1, light_14, position_24, surface_1.geometryNormal_7, toLight_11);
        if(all(attenuation_5 <= 0.0f))
        {
            clusterIt_0 = clusterIt_0 + 1U;
            continue;
        }
        float nDotL_2 = dot(surface_1.normal_17, toLight_11);
        bool _S874 = nDotL_2 >= 0.0f;
        float3 lit_6;
        if(_S874)
        {
            lit_6 = nDotL_2 * albedo_2;
        }
        else
        {
            lit_6 = - nDotL_2 * throughVolume_0;
        }
        float3 _S875;
        if(_S874)
        {
            _S875 = toLight_11;
        }
        else
        {
            _S875 = toLight_11 - 2.0f * nDotL_2 * surface_1.normal_17;
        }
        float3 lit_7 = lit_6 * (1.0f - FresnelSchlick_0(surface_1.f0_4, surface_1.f90_3, saturate(dot(view_20, normalize(_S875 + view_20)))));
        float3 lit_8;
        if(_S869 > 0.0f)
        {
            lit_8 = lit_7 * min(_S871, 1.0f - _S869 * SheenAlbedo_0(abs(nDotL_2), surface_1.sheenRoughness_0));
        }
        else
        {
            lit_8 = lit_7;
        }
        result_12 = result_12 + lit_8 / 3.1415927410125732f * light_14.intensity_0.xyz * attenuation_5;
        clusterIt_0 = clusterIt_0 + 1U;
    }
    return result_12 * surface_1.diffuseTransmission_1 * surface_1.diffuseTransmissionColor_0;
}

bool ScatteredLight_0(float2 pixel_3, uint materialId_1, out float3 light_15)
{
    light_15 = (float3)0.0f;
    if((gPushConstants_0.scatter_0) == 0U)
    {
        return false;
    }
    float4 scattered_0 = gSetGlobalTextures_gTextures_0[7U].Load(int3(int2(pixel_3), int(0)));
    if((scattered_0.w) != float(materialId_1 + 1U))
    {
        return false;
    }
    light_15 = scattered_0.xyz;
    return true;
}

float ClearcoatFresnel_0(Surface_0 surface_2, float3 view_21)
{
    return surface_2.clearcoat_1 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, max(dot(surface_2.clearcoatNormal_0, view_21), 9.9999997473787516e-05f)).x;
}

static float2 gShadingAway_0 = (float2)0.0f;

float3 DominantDirection_0(float3 n_5, float3 r_3, float roughness_11)
{
    float a_6 = roughness_11 * roughness_11;
    float _S876 = 1.0f - a_6;
    return normalize(lerp(n_5, r_3, (float3)(_S876 * (sqrt(_S876) + a_6))));
}

float2 EnvironmentCoordinates_0(float3 d_10)
{
    return float2(0.5f + atan2(d_10.z, d_10.x) / 6.2831854820251465f, acos(clamp(d_10.y, -1.0f, 1.0f)) / 3.1415927410125732f);
}

float SkySunViewCos_0(float3 direction_12, float3 sunDirection_0)
{
    float2 across_4 = direction_12.xz;
    float2 sunAcross_0 = sunDirection_0.xz;
    float lengths_0 = length(across_4) * length(sunAcross_0);
    float _S877;
    if(lengths_0 > 9.99999997475242708e-07f)
    {
        _S877 = dot(across_4, sunAcross_0) / lengths_0;
    }
    else
    {
        _S877 = 1.0f;
    }
    return _S877;
}

float SkySubUv_0(float unit_1, float size_7)
{
    return 0.5f / size_7 + unit_1 * (size_7 - 1.0f) / size_7;
}

float2 SkyViewUvFrom_0(float viewZenithCos_0, float sunViewCos_0, float r_4)
{
    float beta_0 = acos(sqrt(max(r_4 * r_4 - 4.04496e+07f, 0.0f)) / r_4);
    float zenithHorizon_0 = 3.1415927410125732f - beta_0;
    float zenithAngle_0 = acos(clamp(viewZenithCos_0, -1.0f, 1.0f));
    float v_6;
    if(zenithAngle_0 < zenithHorizon_0)
    {
        v_6 = (1.0f - sqrt(max(1.0f - zenithAngle_0 / zenithHorizon_0, 0.0f))) * 0.5f;
    }
    else
    {
        v_6 = sqrt(saturate((zenithAngle_0 - zenithHorizon_0) / beta_0)) * 0.5f + 0.5f;
    }
    return float2(SkySubUv_0(sqrt(saturate(- sunViewCos_0 * 0.5f + 0.5f)), 256.0f), SkySubUv_0(v_6, 128.0f));
}

float3 SkyViewRadianceFrom_0(Texture2D<float4 > views_0, SamplerState linear_0, float3 direction_13, float3 sunDirection_1, float r_5, uint slab_0, uint slabCount_0)
{
    float2 _S878 = SkyViewUvFrom_0(direction_13.y, SkySunViewCos_0(direction_13, sunDirection_1), r_5);
    float2 uv_10 = _S878;
    uv_10[int(1)] = (float(slab_0) + _S878.y) / float(slabCount_0);
    return views_0.SampleLevel(linear_0, uv_10, 0.0f).xyz;
}

float2 SkyViewUv_0(float viewZenithCos_1, float sunViewCos_1)
{
    return SkyViewUvFrom_0(viewZenithCos_1, sunViewCos_1, 6360.00048828125f);
}

float4 SkyViewSunLit_0(Texture2D<float4 > view_22, SamplerState linear_1, float3 direction_14, float3 sunDirection_2)
{
    return view_22.SampleLevel(linear_1, SkyViewUv_0(direction_14.y, SkySunViewCos_0(direction_14, sunDirection_2)), 0.0f);
}

float3 SkyViewRadiance_0(Texture2D<float4 > view_23, SamplerState linear_2, float3 direction_15, float3 sunDirection_3)
{
    return SkyViewSunLit_0(view_23, linear_2, direction_15, sunDirection_3).xyz;
}

float SkySeaReflectance_0(float cosView_0, float slopeVariance_1)
{
    float sigma_0 = sqrt(max(slopeVariance_1, 0.0f));
    return 0.019999999552965164f + 0.98000001907348633f * pow(1.0f - saturate(cosView_0), 5.0f * exp(-2.690000057220459f * sigma_0)) / (1.0f + 22.700000762939453f * sigma_0 * sqrt(sigma_0));
}

float3 SkySeaWaterLight_0(float4 sea_1, float cosView_1, float3 sunIrradiance_0, float sunHeight_0)
{
    return (1.0f - SkySeaReflectance_0(cosView_1, sea_1.w)) * sea_1.xyz / 3.1415927410125732f * sunIrradiance_0 * saturate(sunHeight_0);
}

float3 SkySeaRadiance_0(float4 sea_2, float3 mirrored_0, float cosView_2, float3 sunIrradiance_1, float sunHeight_1)
{
    return SkySeaReflectance_0(cosView_2, sea_2.w) * mirrored_0 + SkySeaWaterLight_0(sea_2, cosView_2, sunIrradiance_1, sunHeight_1);
}

float2 GiOctahedral_0(float3 n_6)
{
    float3 _S879 = n_6 / (abs(n_6.x) + abs(n_6.y) + abs(n_6.z));
    float2 _S880 = _S879.xy;
    float2 o_1;
    if((_S879.z) < 0.0f)
    {
        o_1 = (1.0f - abs(_S879.yx)) * select(_S880 >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    else
    {
        o_1 = _S880;
    }
    return o_1;
}

uint SkyStarHash_0(uint2 cell_3)
{
    uint hash_7 = (cell_3.x * 2376512323U) ^ (cell_3.y * 3625334849U);
    uint hash_8 = (hash_7 ^ (hash_7 >> int(13))) * 2146121005U;
    return hash_8 ^ (hash_8 >> int(15));
}

float2 CloudEnvironmentUv_0(float3 d_11)
{
    float3 _S881 = d_11;
    _S881[int(1)] = max(d_11.y, 0.0f);
    float2 p_4 = _S881.xz / max(abs(_S881.x) + _S881.y + abs(_S881.z), 9.99999997475242708e-07f);
    float _S882 = p_4.x;
    float _S883 = p_4.y;
    return float2(_S882 + _S883, _S882 - _S883) * 0.5f + 0.5f;
}

bool SkySeaOn_0(int _S884)
{
    return any((gSetModelInstances_gEnvironment_0[_S884].skySea_0.xyz) > 0.0f);
}

float4 CloudEnvironmentAt_0(float3 direction_16, float roughness_12)
{
    uint width_1;
    uint height_2;
    uint levelCount_1;
    gSetGlobalTextures_gTextures_0[124U].GetDimensions(0U, width_1, height_2, levelCount_1);
    float level_6 = clamp(log2(max(2.5999999046325684f * roughness_12 * roughness_12 / 0.0048828125f, 1.0f)), 0.0f, float(levelCount_1 - 1U));
    if(SkySeaOn_0(int(0)))
    {
        float reach_0 = sin(min(1.2999999523162842f * roughness_12 * roughness_12, 1.5707963705062866f));
        float under_3;
        if(reach_0 > 9.99999997475242708e-07f)
        {
            under_3 = saturate(0.5f - 0.5f * direction_16.y / reach_0);
        }
        else
        {
            if((direction_16.y) < 0.0f)
            {
                under_3 = 1.0f;
            }
            else
            {
                under_3 = 0.0f;
            }
        }
        float4 seen_0 = (float4)0.0f;
        float4 seen_1;
        if(under_3 < 1.0f)
        {
            seen_1 = (1.0f - under_3) * gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_16), level_6);
        }
        else
        {
            seen_1 = seen_0;
        }
        if(under_3 > 0.0f)
        {
            float _S885 = max(- direction_16.y, 0.0f);
            float4 mirrored_1 = gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(float3(direction_16.x, _S885, direction_16.z)), level_6);
            seen_1 = seen_1 + under_3 * float4(mirrored_1.xyz * SkySeaReflectance_0(_S885, gSetModelInstances_gEnvironment_0[int(0)].skySea_0.w), mirrored_1.w);
        }
        return seen_1;
    }
    return lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_16), level_6), (float4)saturate(1.0f + direction_16.y / max(roughness_12, 0.05000000074505806f)));
}

float FogLayerDepthToGround_0(float extinction_2, float height_3, float altitude_2, float fall_0)
{
    float _S886 = max(altitude_2, 9.99999997475242708e-07f);
    return extinction_2 * height_3 * (1.0f - exp(- _S886 / height_3)) / _S886 * (_S886 / max(fall_0, _S886 / sqrt(12720.0f * _S886)));
}

float FogDepthToGround_0(FogMedium_0 medium_3, float altitude_3, float fall_1)
{
    return FogLayerDepthToGround_0(medium_3.fog_1.x, medium_3.fog_1.y, altitude_3, fall_1) + FogLayerDepthToGround_0(medium_3.fog_1.z, medium_3.fog_1.w, altitude_3 - medium_3.fogBankPlace_1.w, fall_1);
}

float SkyExponentialMean_0(float altitude0_0, float altitude1_0, float scaleHeight_0)
{
    float _S887 = min(altitude0_0, altitude1_0);
    float _S888 = max(altitude0_0, altitude1_0);
    float _S889 = _S888 - _S887;
    float _S890;
    if(_S889 > (9.9999997473787516e-05f * scaleHeight_0))
    {
        _S890 = (exp(- _S887 / scaleHeight_0) - exp(- _S888 / scaleHeight_0)) * scaleHeight_0 / _S889;
    }
    else
    {
        _S890 = exp(-0.5f * (_S887 + _S888) / scaleHeight_0);
    }
    return _S890;
}

float SkyOzoneDensity_0(float altitude_4)
{
    return max(0.0f, 1.0f - abs(altitude_4 - 25.0f) / 15.0f);
}

struct SkyMedium_0
{
    float3 scattering_1;
    float3 extinction_3;
    float3 rayleigh_0;
    float mie_0;
};

SkyMedium_0 SkyMediumOf_0(float rayleighDensity_0, float mieDensity_0, float ozoneDensity_0)
{
    SkyMedium_0 medium_4;
    float3 _S891 = float3(0.0058019999414682388f, 0.013558000326156616f, 0.033100001513957977f) * rayleighDensity_0;
    medium_4.rayleigh_0 = _S891;
    float _S892 = 0.0039960001595318317f * mieDensity_0;
    medium_4.mie_0 = _S892;
    medium_4.scattering_1 = _S891 + _S892;
    medium_4.extinction_3 = _S891 + 0.0044399998150765896f * mieDensity_0 + float3(0.00065000000176951289f, 0.0018810000037774444f, 8.4999999671708792e-05f) * ozoneDensity_0;
    return medium_4;
}

SkyMedium_0 SkyMediumAlong_0(float altitude0_1, float altitude1_1, float aerosols_0)
{
    return SkyMediumOf_0(SkyExponentialMean_0(altitude0_1, altitude1_1, 8.0f), SkyExponentialMean_0(altitude0_1, altitude1_1, 1.2000000476837158f) * aerosols_0, SkyOzoneDensity_0(0.5f * (altitude0_1 + altitude1_1)));
}

float FogLayerExtinction_0(float extinction_4, float height_4, float altitude_5)
{
    return extinction_4 * exp(- max(altitude_5, 0.0f) / height_4);
}

float FogExtinction_0(FogMedium_0 medium_5, float altitude_6)
{
    return FogLayerExtinction_0(medium_5.fog_1.x, medium_5.fog_1.y, altitude_6) + FogLayerExtinction_0(medium_5.fog_1.z, medium_5.fog_1.w, altitude_6 - medium_5.fogBankPlace_1.w);
}

float FogExponentialIntegral_0(float x_4)
{
    if(x_4 < 1.0f)
    {
        return - log(max(x_4, 1.00000000317107685e-30f)) - 0.57721567153930664f + x_4 * (0.99999195337295532f + x_4 * (-0.24991054832935333f + x_4 * (0.055199678987264633f + x_4 * (-0.009760039858520031f + x_4 * 0.0010785700287669897f))));
    }
    return exp(- x_4) / x_4 * (x_4 * (x_4 + 2.3347330093383789f) + 0.25062099099159241f) / (x_4 * (x_4 + 3.3306570053100586f) + 1.6815340518951416f);
}

float FogThroughIntegral_0(float depth_6, float least_0, float sine_1)
{
    if(!(depth_6 > 0.0f))
    {
        return sine_1;
    }
    float _S893 = clamp(least_0, 9.99999997475242708e-07f, 1.0f);
    float _S894 = - depth_6;
    float total_2 = min(sine_1, _S893) * exp(_S894 / _S893);
    float total_3;
    if(sine_1 > _S893)
    {
        total_3 = total_2 + (sine_1 * exp(_S894 / sine_1) - _S893 * exp(_S894 / _S893) - depth_6 * (FogExponentialIntegral_0(depth_6 / sine_1) - FogExponentialIntegral_0(depth_6 / _S893)));
    }
    else
    {
        total_3 = total_2;
    }
    return total_3;
}

float2 SkyTransmittanceUv_0(float r_6, float mu_0)
{
    float h_0 = sqrt(1.282e+06f);
    float _S895 = r_6 * r_6;
    float rho_0 = sqrt(max(_S895 - 4.04496e+07f, 0.0f));
    float least_1 = 6460.0f - r_6;
    return float2(SkySubUv_0(saturate((max(- r_6 * mu_0 + sqrt(max(_S895 * (mu_0 * mu_0 - 1.0f) + 4.17316e+07f, 0.0f)), 0.0f) - least_1) / max(rho_0 + h_0 - least_1, 9.99999997475242708e-07f)), 256.0f), SkySubUv_0(saturate(rho_0 / h_0), 64.0f));
}

float3 SkyTransmittance_0(Texture2D<float4 > table_0, SamplerState linear_3, float r_7, float mu_1)
{
    return table_0.SampleLevel(linear_3, SkyTransmittanceUv_0(r_7, mu_1), 0.0f).xyz;
}

float SkySphere_0(float3 origin_11, float3 direction_17, float radius_1)
{
    float b_5 = dot(origin_11, direction_17);
    float discriminant_0 = b_5 * b_5 - (dot(origin_11, origin_11) - radius_1 * radius_1);
    if(discriminant_0 < 0.0f)
    {
        return -1.0f;
    }
    float root_1 = sqrt(discriminant_0);
    float _S896 = - b_5;
    float _S897 = _S896 - root_1;
    if(_S897 >= 0.0f)
    {
        return _S897;
    }
    float _S898 = _S896 + root_1;
    float _S899;
    if(_S898 >= 0.0f)
    {
        _S899 = _S898;
    }
    else
    {
        _S899 = -1.0f;
    }
    return _S899;
}

float SkySunVisible_0(float3 position_25, float3 sunDirection_4)
{
    float _S900;
    if((SkySphere_0(position_25, sunDirection_4, 6360.0f)) >= 0.0f)
    {
        _S900 = 0.0f;
    }
    else
    {
        _S900 = 1.0f;
    }
    return _S900;
}

float SkyCornetteShanksPhase_0(float cosine_6, float g_0)
{
    float _S901 = g_0 * g_0;
    return 0.11936620622873306f * (1.0f - _S901) / (2.0f + _S901) * (1.0f + cosine_6 * cosine_6) / pow(max(1.0f + _S901 - 2.0f * g_0 * cosine_6, 9.99999997475242708e-07f), 1.5f);
}

float FogSunLitShare_0(float3 radiance_7, float sunLit_0)
{
    return saturate(sunLit_0 / max(Luminance_0(radiance_7), 9.999999960041972e-13f));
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

float2 TracedRandom_0(uint2 pixel_4, uint index_6)
{
    float2 _S902 = float2(pixel_4);
    return frac(float2(InterleavedGradientNoise_0(_S902), InterleavedGradientNoise_0((_S902 + 17.0f).yx)) + float(index_6 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}

float3 TracedVisibleNormal_0(float3 view_24, float alpha_0, float2 u_1)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_24.x, alpha_0 * view_24.y, view_24.z));
    float _S903 = stretched_0.x;
    float _S904 = stretched_0.y;
    float lengthSquared_0 = _S903 * _S903 + _S904 * _S904;
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {
        t1_0 = float3(- _S904, _S903, 0.0f) * rsqrt(lengthSquared_0);
    }
    else
    {
        t1_0 = float3(1.0f, 0.0f, 0.0f);
    }
    float r_8 = sqrt(u_1.x);
    float phi_0 = 6.2831854820251465f * u_1.y;
    float p1_0 = r_8 * cos(phi_0);
    float s_6 = 0.5f * (1.0f + stretched_0.z);
    float _S905 = 1.0f - p1_0 * p1_0;
    float p2_0 = (1.0f - s_6) * sqrt(max(_S905, 0.0f)) + s_6 * (r_8 * sin(phi_0));
    float3 normal_18 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S905 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_18.x, alpha_0 * normal_18.y, max(normal_18.z, 9.99999997475242708e-07f)));
}

float3 LightAttenuation_0(uint lightIndex_7, LightData_0 light_16, float3 position_26, float3 geometryNormal_8, out float3 toLight_12)
{
    float attenuation_6 = LightFalloff_0(light_16, position_26, toLight_12);
    if(attenuation_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 _S906 = ShadowFactor_0(lightIndex_7, light_16, position_26, geometryNormal_8, toLight_12);
    return attenuation_6 * _S906;
}

float3 SeaBelowLocal_0(Surface_0 surface_3, float3 z_2, float3 direction_18)
{
    float along_5 = dot(z_2, direction_18);
    if((surface_3.anisotropy_2) > 0.0f)
    {
        return float3(dot(surface_3.anisotropyT_0, direction_18), dot(surface_3.anisotropyB_0, direction_18), along_5);
    }
    return float3(sqrt(max(1.0f - along_5 * along_5, 0.0f)), 0.0f, along_5);
}

float OceanLobeSeen_0(float2 alphas_0, float3 direction_19)
{
    float z_3 = abs(direction_19.z);
    if(z_3 <= 0.0f)
    {
        return 0.0f;
    }
    float _S907 = alphas_0.x;
    float _S908 = direction_19.x;
    float _S909 = alphas_0.y;
    float _S910 = direction_19.y;
    float across_5 = sqrt(_S907 * _S907 * _S908 * _S908 + _S909 * _S909 * _S910 * _S910);
    if(across_5 <= (9.99999971718068537e-10f * z_3))
    {
        return 1.0f;
    }
    float a_7 = z_3 / across_5;
    return 1.0f / (1.0f + max(OceanNormalCdf_0(a_7 * sqrt(2.0f)) - 1.0f + exp(- a_7 * a_7) / (2.0f * a_7 * sqrt(3.1415927410125732f)), 0.0f));
}

float OceanLobeDistribution_0(float2 alphas_1, float3 m_1)
{
    float _S911 = m_1.z;
    if(_S911 <= 0.0f)
    {
        return 0.0f;
    }
    float z2_0 = _S911 * _S911;
    float _S912 = m_1.x;
    float _S913 = alphas_1.x;
    float _S914 = m_1.y;
    float _S915 = alphas_1.y;
    return exp(- ((_S912 * _S912 / (_S913 * _S913) + _S914 * _S914 / (_S915 * _S915)) / z2_0)) / (3.1415927410125732f * _S913 * _S915 * z2_0 * z2_0);
}

float OceanFresnelOut_0(float cosine_7)
{
    float sine_2 = sqrt(max(1.0f - cosine_7 * cosine_7, 0.0f)) * 1.3400000333786011f;
    if(sine_2 >= 1.0f)
    {
        return 1.0f;
    }
    float cosineOut_1 = sqrt(1.0f - sine_2 * sine_2);
    float _S916 = 1.3400000333786011f * cosine_7;
    float s_7 = (_S916 - cosineOut_1) / (_S916 + cosineOut_1);
    float _S917 = 1.3400000333786011f * cosineOut_1;
    float p_5 = (_S917 - cosine_7) / (_S917 + cosine_7);
    return 0.5f * (s_7 * s_7 + p_5 * p_5);
}

float3 OceanEnvironmentAt_0(uint _S918, int _S919, float _S920, float3 _S921)
{
    float scale_2 = gSetModelInstances_gOceanData_0[_S918][_S919].waterPure_0.w;
    float share_7 = saturate(max(_S920, 0.0f) / scale_2);
    uint _S922 = min(uint(23.0f * pow(share_7, 0.3333333432674408f)), 22U);
    float _S923 = float(_S922);
    float nearDepth_0 = scale_2 * pow(_S923 / 23.0f, 3.0f);
    float _S924 = float(_S922 + 1U);
    float u_2 = frac(atan2(_S921.z, _S921.x) / 6.2831854820251465f);
    float v_7 = clamp(acos(clamp(_S921.y, -1.0f, 1.0f)) / 3.1415927410125732f * 64.0f, 0.5f, 63.5f);
    float3 _S925 = (float3)9.99999968265522539e-21f;
    return exp(lerp(log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_2, (_S923 * 64.0f + v_7) / 1536.0f), 0.0f).xyz, _S925)), log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_2, (_S924 * 64.0f + v_7) / 1536.0f), 0.0f).xyz, _S925)), (float3)saturate((share_7 * scale_2 - nearDepth_0) / (scale_2 * pow(_S924 / 23.0f, 3.0f) - nearDepth_0))));
}

float3 SkyGlowSeen_0(int _S926, float3 _S927)
{
    uint frameIndex_5 = gPushConstants_0.frameIndex_0;
    bool _S928;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {
        _S928 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S928 = false;
    }
    float3 color_7;
    if(_S928)
    {
        color_7 = SkyViewRadianceFrom_0(gSetGlobalTextures_gTextures_0[86U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S926].samplerId_1], _S927, gSetModelInstances_gEnvironment_0[_S926].skySun_0.xyz, 6360.0f + AerialPerspectiveAltitude_0(frameIndex_5, int(0), gSetView_gViewData_0[frameIndex_5][gShadingViewId_0].eyePosition_0.y), gShadingViewId_0, 4U);
    }
    else
    {
        color_7 = SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[51U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S926].samplerId_1], _S927, gSetModelInstances_gEnvironment_0[_S926].skySun_0.xyz);
    }
    float3 color_8 = color_7 + gSetModelInstances_gEnvironment_0[_S926].skyNight_0.z;
    if((gSetModelInstances_gEnvironment_0[_S926].skyMoonRadiance_0.w) > 0.0f)
    {
        color_7 = color_8 + SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[88U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S926].samplerId_1], _S927, gSetModelInstances_gEnvironment_0[_S926].skyMoon_0.xyz);
    }
    else
    {
        color_7 = color_8;
    }
    return color_7;
}

float3 SkySunIrradiance_0(int _S929)
{
    return gSetModelInstances_gEnvironment_0[_S929].skySunRadiance_0.xyz * (6.2831854820251465f * (1.0f - gSetModelInstances_gEnvironment_0[_S929].skySun_0.w));
}

float3 SkyGlow_0(int _S930, float3 _S931)
{
    float cosView_3;
    if(SkySeaOn_0(_S930))
    {
        cosView_3 = - _S931.y;
    }
    else
    {
        cosView_3 = 0.0f;
    }
    uint frameIndex_6 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S932 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S933;
    if(cosView_3 > 0.0f)
    {
        _S933 = (_S932[int(0)].skyEyeView_0) != 0U;
    }
    else
    {
        _S933 = false;
    }
    if(_S933)
    {
        _S933 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S933 = false;
    }
    if(_S933)
    {
        float _S934 = AerialPerspectiveAltitude_0(frameIndex_6, int(0), gSetView_gViewData_0[frameIndex_6][gShadingViewId_0].eyePosition_0.y);
        float r_9 = 6360.0f + _S934;
        float _S935 = _S931.y;
        float under_4 = r_9 * _S935 * r_9 * _S935 - _S934 * (12720.0f + _S934);
        if(under_4 > 0.0f)
        {
            cosView_3 = min(sqrt(under_4) / 6360.0f, 1.0f);
        }
        else
        {
            cosView_3 = 0.0f;
        }
    }
    bool sea_3 = cosView_3 > 0.0f;
    float3 seen_2;
    if(sea_3)
    {
        float2 _S936 = _S931.xz;
        float across_6 = length(_S936);
        float2 level_7;
        if(across_6 > 9.99999997475242708e-07f)
        {
            level_7 = _S936 / across_6;
        }
        else
        {
            level_7 = float2(1.0f, 0.0f);
        }
        float _S937 = sqrt(1.0f - cosView_3 * cosView_3);
        seen_2 = float3(level_7.x * _S937, cosView_3, level_7.y * _S937);
    }
    else
    {
        seen_2 = _S931;
    }
    float3 _S938 = SkyGlowSeen_0(_S930, seen_2);
    float3 glow_0;
    if(sea_3)
    {
        glow_0 = SkySeaRadiance_0(gSetModelInstances_gEnvironment_0[_S930].skySea_0, _S938, cosView_3, SkySunIrradiance_0(_S930), gSetModelInstances_gEnvironment_0[_S930].skySun_0.y);
    }
    else
    {
        glow_0 = _S938;
    }
    return glow_0;
}

float3 SkySunDisk_0(int _S939, float3 _S940)
{
    float radius_2 = acos(gSetModelInstances_gEnvironment_0[_S939].skySun_0.w);
    return gSetModelInstances_gEnvironment_0[_S939].skySunRadiance_0.xyz * (1.0f - smoothstep(radius_2 * 0.89999997615814209f, radius_2 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S940 - gSetModelInstances_gEnvironment_0[_S939].skySun_0.xyz), 1.0f))));
}

float3 SkyMoonDisk_0(int _S941, float3 _S942)
{
    float3 moon_0 = gSetModelInstances_gEnvironment_0[_S941].skyMoon_0.xyz;
    float radius_3 = acos(clamp(gSetModelInstances_gEnvironment_0[_S941].skyMoon_0.w, -1.0f, 1.0f));
    bool _S943;
    if(radius_3 <= 0.0f)
    {
        _S943 = true;
    }
    else
    {
        _S943 = (gSetModelInstances_gEnvironment_0[_S941].skyMoonRadiance_0.w) <= 0.0f;
    }
    if(_S943)
    {
        return (float3)0.0f;
    }
    float disk_0 = 1.0f - smoothstep(radius_3 * 0.89999997615814209f, radius_3 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S942 - moon_0), 1.0f)));
    if(disk_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 across_7 = (_S942 - moon_0 * dot(_S942, moon_0)) / max(sin(radius_3), 9.99999997475242708e-07f);
    return gSetModelInstances_gEnvironment_0[_S941].skyMoonRadiance_0.xyz * saturate(dot(normalize(across_7 - moon_0 * sqrt(saturate(1.0f - dot(across_7, across_7)))), gSetModelInstances_gEnvironment_0[_S941].skySun_0.xyz)) * disk_0;
}

float3 ViewRay_0(uint _S944, uint _S945, float2 _S946)
{
    float4 nearPoint_0 = mul(gSetView_gViewData_0[_S944][_S945].inverseViewProjection_1, float4(_S946, 1.0f, 1.0f));
    float4 farPoint_0 = mul(gSetView_gViewData_0[_S944][_S945].inverseViewProjection_1, float4(_S946, 0.0f, 1.0f));
    return normalize(farPoint_0.xyz * nearPoint_0.w - nearPoint_0.xyz * farPoint_0.w);
}

float3 SkyStars_0(int _S947, float3 _S948)
{
    bool _S949;
    if((gSetModelInstances_gEnvironment_0[_S947].skySun_0.y) > 0.0f)
    {
        _S949 = true;
    }
    else
    {
        _S949 = (gSetModelInstances_gEnvironment_0[_S947].skySunRadiance_0.w) <= 0.0f;
    }
    if(_S949)
    {
        return (float3)0.0f;
    }
    float latitude_0 = gSetModelInstances_gEnvironment_0[_S947].skyNight_0.y;
    float _S950 = _S948.y;
    float _S951 = - _S948.z;
    float _S952 = sin(latitude_0);
    float _S953 = cos(latitude_0);
    float sinDeclination_0 = _S950 * _S952 + _S951 * _S953;
    float ascension_0 = gSetModelInstances_gEnvironment_0[_S947].skyNight_0.x - atan2(- _S948.x, _S950 * _S953 - _S951 * _S952);
    float cosDeclination_0 = sqrt(saturate(1.0f - sinDeclination_0 * sinDeclination_0));
    float3 equatorial_0 = float3(cosDeclination_0 * cos(ascension_0), cosDeclination_0 * sin(ascension_0), sinDeclination_0);
    int2 _S954 = int2(floor((GiOctahedral_0(equatorial_0) * 0.5f + 0.5f) * 1024.0f));
    uint _S955 = min(gShadingViewId_0, 3U);
    float _S956 = 0.69999998807907104f * max(length(ViewRay_0(gPushConstants_0.frameIndex_0, _S955, float2(0.0f, 2.0f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S955].viewport_0.w, 1.0f))) - ViewRay_0(gPushConstants_0.frameIndex_0, _S955, float2(0.0f, 0.0f))), 9.9999997473787516e-06f);
    float3 _S957 = (float3)0.0f;
    int y_2 = int(-1);
    float3 light_17 = _S957;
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
        float3 light_18 = light_17;
        for(;;)
        {
            if(x_5 <= int(1))
            {
            }
            else
            {
                break;
            }
            int2 other_1 = _S954 + int2(x_5, y_2);
            int _S958 = other_1.x;
            int2 other_2;
            if(_S958 < int(0))
            {
                other_2 = int2(int(0), int(1023) - other_1.y);
            }
            else
            {
                if(_S958 >= int(1024))
                {
                    other_2 = int2(int(1023), int(1023) - other_1.y);
                }
                else
                {
                    other_2 = other_1;
                }
            }
            int _S959 = other_2.y;
            int2 other_3;
            if(_S959 < int(0))
            {
                other_3 = int2(int(1023) - other_2.x, int(0));
            }
            else
            {
                if(_S959 >= int(1024))
                {
                    other_3 = int2(int(1023) - other_2.x, int(1023));
                }
                else
                {
                    other_3 = other_2;
                }
            }
            uint hash_9 = SkyStarHash_0(uint2(other_3));
            if((hash_9 & 255U) >= 3U)
            {
                x_5 = x_5 + int(1);
                continue;
            }
            float angle_3 = length(GiFromOctahedral_0((float2(other_3) + float2(float((hash_9 >> int(8)) & 255U), float((hash_9 >> int(16)) & 255U)) / 255.0f) / 1024.0f * 2.0f - 1.0f) - equatorial_0);
            light_18 = light_18 + 5.07812472627655609e-11f * pow(10.0f, -0.40000000596046448f * max(6.5f + 2.0f * log10((float(SkyStarHash_0(uint2(hash_9, 2654435769U))) + 0.5f) / 4.294967296e+09f), -1.5f)) / (6.2831854820251465f * _S956 * _S956) * exp(-0.5f * angle_3 * angle_3 / (_S956 * _S956));
            x_5 = x_5 + int(1);
        }
        y_2 = y_2 + int(1);
        light_17 = light_18;
    }
    return light_17;
}

float3 SkyRadiance_0(int _S960, float3 _S961)
{
    float3 color_9 = SkyGlow_0(_S960, _S961) + SkySunDisk_0(_S960, _S961);
    float3 color_10;
    if((gSetModelInstances_gEnvironment_0[_S960].skyMoonRadiance_0.w) > 0.0f)
    {
        color_10 = color_9 + SkyMoonDisk_0(_S960, _S961);
    }
    else
    {
        color_10 = color_9;
    }
    return color_10 + SkyStars_0(_S960, _S961);
}

float4 EnvironmentRadianceClearSunLit_0(int _S962, float3 _S963, float _S964)
{
    float lod_0 = _S964 * (gSetModelInstances_gEnvironment_0[_S962].levelCount_0 - 1.0f);
    float3 d_12 = EnvironmentDirection_0(_S963);
    float4 sampled_0 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S962].textureId_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S962].samplerId_1], EnvironmentCoordinates_0(d_12), lod_0);
    bool _S965;
    if((gSetModelInstances_gEnvironment_0[_S962].skySunRadiance_0.w) > 0.0f)
    {
        _S965 = lod_0 < 1.0f;
    }
    else
    {
        _S965 = false;
    }
    if(_S965)
    {
        sampled_0.xyz = lerp(SkyRadiance_0(_S962, d_12), sampled_0.xyz, (float3)lod_0);
    }
    return sampled_0 * gPushConstants_0.environmentIntensity_0;
}

float4 EnvironmentRadianceSunLit_0(int _S966, float3 _S967, float _S968, float _S969)
{
    float4 _S970 = EnvironmentRadianceClearSunLit_0(_S966, _S967, _S968);
    if(Skipped_0(2048U))
    {
        return _S970;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S970;
    }
    float4 clouds_1 = CloudEnvironmentAt_0(_S967, _S969);
    float _S971 = clouds_1.w;
    return float4(_S970.xyz * _S971 + clouds_1.xyz, _S970.w * _S971);
}

float3 EnvironmentRadiance_0(int _S972, float3 _S973, float _S974, float _S975)
{
    return EnvironmentRadianceSunLit_0(_S972, _S973, _S974, _S975).xyz;
}

float3 EnvironmentRadiance_1(int _S976, float3 _S977, float _S978)
{
    return EnvironmentRadiance_0(_S976, _S977, _S978, _S978);
}

float CloudShaftAt_0(uint _S979, int _S980, float3 _S981, float3 _S982)
{
    float _S983;
    if((gSetModelInstances_gAerialPerspectiveData_0[_S979][_S980].cloudShafts_0) != 0U)
    {
        _S983 = CloudShadowAt_0(_S979, _S980, _S981, _S982);
    }
    else
    {
        _S983 = 1.0f;
    }
    return _S983;
}

float FogDepthToGround_1(uint _S984, int _S985, float _S986, float _S987)
{
    return FogDepthToGround_0(FogMediumOf_0(_S984, _S985), _S986, _S987);
}

float FogDepthAlongDirection_0(uint _S988, int _S989, float3 _S990, float _S991, out float _S992, out bool _S993)
{
    float _S994 = _S990.y;
    float fall_2 = - _S994;
    float _S995 = 6360.0f + _S991;
    float dip_0 = sqrt(_S991 * (12720.0f + _S991)) / _S995;
    _S992 = _S991;
    bool _S996 = fall_2 <= dip_0;
    _S993 = _S996;
    if(fall_2 <= 0.0f)
    {
        return FogDepthToSky_1(_S988, _S989, _S991, _S994);
    }
    if(_S996)
    {
        float _S997 = max(_S991 - _S995 * fall_2 * fall_2 / (1.0f + sqrt(1.0f - fall_2 * fall_2)), 0.0f);
        _S992 = _S997;
        return 2.0f * FogDepthToSky_1(_S988, _S989, _S997, 0.0f) - FogDepthToSky_1(_S988, _S989, _S991, fall_2);
    }
    return FogDepthToGround_1(_S988, _S989, _S991, fall_2);
}

float FogExtinction_1(uint _S998, int _S999, float _S1000)
{
    return FogExtinction_0(FogMediumOf_0(_S998, _S999), _S1000);
}

float3 FogSunToward_0(uint _S1001, int _S1002, float3 _S1003, float _S1004, float _S1005)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1006 = gSetModelInstances_gAerialPerspectiveData_0[_S1001];
    float4 _S1007 = _S1006[_S1002].sun_0;
    float3 sun_1 = _S1006[_S1002].sun_0.xyz;
    float r_10 = 6360.0f + _S1004;
    float3 _S1008;
    if((_S1006[_S1002].skyLighting_0) != 0U)
    {
        _S1008 = SkyTransmittance_0(gSetGlobalTextures_gTextures_0[84U], gSetGlobalSamplers_gSamplers_0[3U], r_10, sun_1.y) * SkySunVisible_0(float3(0.0f, r_10, 0.0f), sun_1);
    }
    else
    {
        _S1008 = _S1006[_S1002].airColor_0.xyz;
    }
    return _S1008 * exp(- FogDepthToSky_1(_S1001, _S1002, _S1004, sun_1.y)) * (SkyCornetteShanksPhase_0(dot(_S1003, sun_1), _S1006[_S1002].fogScattering_0.w) * _S1007.w * _S1005);
}

float3 EnvironmentMean_0(int _S1009)
{
    float3 coefficient_10 = gSetModelInstances_gEnvironment_0[_S1009].irradiance_0[int(0)].xyz;
    bool _S1010;
    if(!Skipped_0(2048U))
    {
        _S1010 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S1010 = false;
    }
    float3 coefficient_11;
    if(_S1010)
    {
        coefficient_11 = coefficient_10 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_11 = coefficient_10;
    }
    return max(coefficient_11 * 0.28209498524665833f, (float3)0.0f) * gPushConstants_0.environmentIntensity_0;
}

float EnvironmentMeanSunLit_0(int _S1011)
{
    return max(gSetModelInstances_gEnvironment_0[_S1011].irradiance_0[int(0)].w * 0.28209498524665833f, 0.0f) * gPushConstants_0.environmentIntensity_0;
}

float3 FogAround_0(int _S1012, float3 _S1013, float _S1014, out float3 _S1015)
{
    float3 _S1016 = EnvironmentMean_0(_S1012);
    float4 _S1017 = EnvironmentRadianceSunLit_0(_S1012, _S1013, 0.20000000298023224f, 0.60000002384185791f);
    float3 _S1018 = _S1017.xyz;
    float3 _S1019 = _S1014 * _S1018;
    float3 _S1020 = (1.0f - _S1014) * _S1016;
    _S1015 = _S1019 * FogSunLitShare_0(_S1018, _S1017.w) + _S1020 * FogSunLitShare_0(_S1016, EnvironmentMeanSunLit_0(_S1012));
    return _S1019 + _S1020;
}

float3 FogAroundShaded_0(int _S1021, float3 _S1022, float _S1023, float _S1024)
{
    float3 ground_0;
    float3 _S1025 = FogAround_0(_S1021, _S1022, _S1023, ground_0);
    return _S1025 - (1.0f - _S1024) * ground_0;
}

float3 FogSourceToward_0(uint _S1026, int _S1027, float3 _S1028, float _S1029, float _S1030)
{
    return FogSunToward_0(_S1026, _S1027, _S1028, _S1029, _S1030) + FogAroundShaded_0(int(0), _S1028, gSetModelInstances_gAerialPerspectiveData_0[_S1026][_S1027].fogForwardShare_0, _S1030);
}

void FogToSky_0(uint _S1031, int _S1032, float3 _S1033, float _S1034, float _S1035, float _S1036, out float3 _S1037, out float3 _S1038)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1039 = gSetModelInstances_gAerialPerspectiveData_0[_S1031];
    float3 _S1040 = (float3)0.0f;
    _S1037 = _S1040;
    _S1038 = (float3)1.0f;
    bool _S1041;
    if((_S1039[_S1032].enabled_2) == 0U)
    {
        _S1041 = true;
    }
    else
    {
        _S1041 = (_S1039[_S1032].fog_0.x) <= 0.0f;
    }
    if(_S1041)
    {
        return;
    }
    float _S1042 = AerialPerspectiveAltitude_0(_S1031, _S1032, _S1034);
    float _S1043 = min(2.0f * _S1035 * _S1035, 1.0f);
    float3 airDepth_0;
    float through_3;
    float depth_7;
    if(_S1043 < 0.0010000000474974513f)
    {
        float lowest_0;
        bool sky_0;
        float _S1044 = FogDepthAlongDirection_0(_S1031, _S1032, _S1033, _S1042, lowest_0, sky_0);
        float _S1045 = exp(- _S1044);
        if(sky_0)
        {
            _S1041 = (_S1039[_S1032].skyAir_0) != 0U;
        }
        else
        {
            _S1041 = false;
        }
        if(_S1041)
        {
            _S1041 = _S1044 > 9.99999997475242708e-07f;
        }
        else
        {
            _S1041 = false;
        }
        if(_S1041)
        {
            airDepth_0 = SkyMediumAlong_0(lowest_0, lowest_0, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x).extinction_3 * (_S1044 / max(FogExtinction_1(_S1031, _S1032, lowest_0), 9.999999960041972e-13f));
        }
        else
        {
            airDepth_0 = _S1040;
        }
        through_3 = _S1045;
        depth_7 = _S1044;
    }
    else
    {
        float _S1046 = FogDepthToSky_1(_S1031, _S1032, _S1042, 1.0f);
        float _S1047 = FogDepthToGround_1(_S1031, _S1032, _S1042, 1.0f);
        float upLeast_0 = _S1046 / max(FogDepthToSky_1(_S1031, _S1032, _S1042, 0.0f), 9.999999960041972e-13f);
        float downLeast_0 = _S1047 / max(FogDepthToGround_1(_S1031, _S1032, _S1042, 0.0f), 9.999999960041972e-13f);
        float _S1048 = _S1033.y;
        float _S1049 = max(_S1048 - _S1043, -1.0f);
        float _S1050 = min(_S1048 + _S1043, 1.0f);
        through_3 = saturate((FogThroughIntegral_0(_S1046, upLeast_0, max(_S1050, 0.0f)) - FogThroughIntegral_0(_S1046, upLeast_0, max(_S1049, 0.0f)) + FogThroughIntegral_0(_S1047, downLeast_0, max(- _S1049, 0.0f)) - FogThroughIntegral_0(_S1047, downLeast_0, max(- _S1050, 0.0f))) / max(_S1050 - _S1049, 9.99999997475242708e-07f));
        airDepth_0 = _S1040;
        depth_7 = 0.0f;
    }
    float3 _S1051 = _S1039[_S1032].fogScattering_0.xyz * FogSourceToward_0(_S1031, _S1032, _S1033, _S1042, _S1036);
    _S1037 = _S1051 * (1.0f - through_3);
    _S1038 = (float3)through_3;
    if(any(airDepth_0 > 0.0f))
    {
        float3 both_0 = airDepth_0 + depth_7;
        float3 _S1052 = exp(- both_0);
        float3 hidden_0 = 1.0f - _S1052;
        _S1037 = _S1051 * (depth_7 / both_0) * hidden_0 + SkyGlow_0(int(0), EnvironmentDirection_0(_S1033)) * gPushConstants_0.environmentIntensity_0 * (airDepth_0 / both_0 * hidden_0 + _S1052 - through_3);
    }
    return;
}

void FogToSkyFrom_0(uint _S1053, int _S1054, float3 _S1055, float3 _S1056, float _S1057, out float3 _S1058, out float3 _S1059)
{
    FogToSky_0(_S1053, _S1054, _S1055, _S1056.y, _S1057, CloudShaftAt_0(_S1053, _S1054, _S1056, gSetModelInstances_gAerialPerspectiveData_0[_S1053][_S1054].sun_0.xyz), _S1058, _S1059);
    return;
}

bool EnvironmentUnderWater_0(int _S1060, float3 _S1061, float3 _S1062, out float3 _S1063)
{
    _S1063 = (float3)0.0f;
    if(Skipped_0(4096U))
    {
        return false;
    }
    uint _S1064 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1065 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1065[int(0)].present_0) == 0U)
    {
        return false;
    }
    float _S1066 = LightWaterDepth_0(_S1064, int(0), _S1061);
    bool _S1067;
    if(gLightWaterKnown_0)
    {
        _S1067 = all(_S1061 == gLightWaterAt_0);
    }
    else
    {
        _S1067 = false;
    }
    if(!_S1067)
    {
        _S1067 = (_S1062.y) >= 0.0f;
    }
    else
    {
        _S1067 = false;
    }
    if(_S1067)
    {
        _S1067 = _S1066 <= (_S1065[int(0)].seaHeight_0);
    }
    else
    {
        _S1067 = false;
    }
    if(_S1067)
    {
        return false;
    }
    if(!(_S1066 > 0.0f))
    {
        return false;
    }
    _S1063 = OceanEnvironmentAt_0(_S1064, int(0), _S1066, _S1062);
    return true;
}

float3 ReflectionPredictedEnvironment_0(int _S1068, uint _S1069, int _S1070, float3 _S1071, float3 _S1072, float _S1073, bool _S1074)
{
    float3 _S1075 = EnvironmentRadiance_1(_S1068, _S1072, _S1073);
    float3 fogLight_0;
    float3 fogTransmittance_0;
    FogToSkyFrom_0(_S1069, _S1070, _S1072, _S1071, _S1073, fogLight_0, fogTransmittance_0);
    float3 _S1076 = _S1075 * fogTransmittance_0 + fogLight_0;
    float3 under_5;
    bool _S1077;
    if(_S1074)
    {
        bool _S1078 = EnvironmentUnderWater_0(_S1068, _S1071, _S1072, under_5);
        _S1077 = _S1078;
    }
    else
    {
        _S1077 = false;
    }
    float3 predicted_0;
    if(_S1077)
    {
        predicted_0 = under_5;
    }
    else
    {
        predicted_0 = _S1076;
    }
    return predicted_0;
}

float3 SeaBelowSky_0(int _S1079, uint _S1080, int _S1081, float3 _S1082, float3 _S1083, float _S1084)
{
    return ReflectionPredictedEnvironment_0(_S1079, _S1080, _S1081, _S1082, _S1083, _S1084, false);
}

float3 ShadeSeaBelow_0(Surface_0 surface_4, float3 view_25, float3 position_27, float foam_1)
{
    uint frameIndex_7 = gPushConstants_0.frameIndex_0;
    float3 up_1 = - surface_4.geometryNormal_7;
    float roughness_14 = surface_4.roughness_10;
    float _S1085 = max(roughness_14 * roughness_14, 0.0010000000474974513f);
    float _S1086 = max(dot(surface_4.normal_17, view_25), 9.9999997473787516e-05f);
    StructuredBuffer<OceanData_0 > _S1087 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    uint debugView_2 = DebugView_0();
    gShadingAway_0 = surface_4.geometryNormal_7.xz;
    float reflectedShare_0 = EnvironmentBrdfTexel_0(surface_4.roughness_10, _S1086).w;
    float3 _S1088 = - view_25;
    float3 _S1089 = OceanEnvironmentAt_0(gPushConstants_0.frameIndex_0, int(0), 0.0f, DominantDirection_0(surface_4.normal_17, reflect(_S1088, surface_4.normal_17), surface_4.roughness_10));
    float throughShare_0 = 1.0f - reflectedShare_0;
    float3 through_4 = refract(_S1088, surface_4.normal_17, 1.3400000333786011f);
    float _S1090 = dot(through_4, surface_4.normal_17);
    float3 through_5;
    float throughRoughness_0;
    if(_S1090 < 0.0f)
    {
        float _S1091 = sqrt(min(_S1085 * 0.5f * (1.3400000333786011f * _S1086 / max(- _S1090, 9.9999997473787516e-05f) - 1.0f), 1.0f));
        through_5 = through_4;
        throughRoughness_0 = _S1091;
    }
    else
    {
        through_5 = normalize(surface_4.normal_17 * _S1086 - view_25);
        throughRoughness_0 = 1.0f;
    }
    float3 _S1092 = SeaBelowSky_0(int(0), frameIndex_7, int(0), position_27, through_5, throughRoughness_0);
    bool shown_0;
    if(TracedReflectionsOn_0())
    {
        shown_0 = TracedGlossyHere_0();
    }
    else
    {
        shown_0 = false;
    }
    float3 sky_1;
    float tracedShare_0;
    if(shown_0)
    {
        if(debugView_2 == 0U)
        {
            shown_0 = true;
        }
        else
        {
            shown_0 = debugView_2 == 13U;
        }
        if(shown_0)
        {
            shown_0 = true;
        }
        else
        {
            shown_0 = debugView_2 == 15U;
        }
        if(shown_0)
        {
            shown_0 = true;
        }
        else
        {
            shown_0 = debugView_2 == 37U;
        }
        float strength_2 = (1.0f - foam_1) * surface_4.occlusion_1 * throughShare_0;
        if(shown_0)
        {
            tracedShare_0 = TracedGlossyShare_0(throughRoughness_0, strength_2);
        }
        else
        {
            tracedShare_0 = 0.0f;
        }
        if(tracedShare_0 > 0.0f)
        {
            sky_1 = _S1092 * (1.0f - tracedShare_0);
        }
        else
        {
            sky_1 = _S1092;
        }
    }
    else
    {
        tracedShare_0 = 0.0f;
        sky_1 = _S1092;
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
    float _S1093 = 1.0f - foam_1;
    float3 water_1 = _S1093 * surface_4.occlusion_1 * (reflectedShare_0 * _S1089 + throughShare_0 * 1.7956000566482544f * sky_1);
    if(debugView_2 == 15U)
    {
        return water_1;
    }
    float3 result_13 = water_1 + foam_1 * surface_4.occlusion_1 * (0.40000000596046448f * OceanEnvironmentAt_0(frameIndex_7, int(0), 0.0f, - up_1) + 0.60000002384185791f * EnvironmentIrradiance_0(int(0), up_1, position_27.y));
    if(debugView_2 == 13U)
    {
        return result_13;
    }
    float3 result_14;
    if(debugView_2 == 12U)
    {
        result_14 = (float3)0.0f;
    }
    else
    {
        result_14 = result_13;
    }
    float2 alphas_2 = (float2)_S1085;
    if((surface_4.anisotropy_2) > 0.0f)
    {
        alphas_2[int(0)] = lerp(_S1085, 1.0f, surface_4.anisotropy_2 * surface_4.anisotropy_2);
    }
    float2 _S1094 = max(alphas_2, (float2)sqrt(2.0f * _S1087[int(0)].slopeVariance_0));
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1095 = ClusterLights_0(position_27, clusterFirst_1, clusterCount_1);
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
        if(_S1095)
        {
            lightIt_2 = gSetModelInstances_gClusterLights_0[frameIndex_7].Load(clusterFirst_1 + clusterIt_1);
        }
        else
        {
            lightIt_2 = clusterIt_1;
        }
        LightData_0 light_19 = gSetModelInstances_gLights_0.Load(lightIt_2);
        float3 toLight_13;
        float _S1096 = LightFalloff_0(light_19, position_27, toLight_13);
        if(_S1096 <= 0.0f)
        {
            clusterIt_1 = clusterIt_1 + 1U;
            continue;
        }
        float3 _S1097 = (float3)0.0f;
        float3 attenuation_7;
        float3 lit_9;
        float both_1;
        if((dot(toLight_13, up_1)) > 0.0f)
        {
            float3 _S1098 = LightAttenuation_0(lightIt_2, light_19, position_27, up_1, toLight_13);
            float3 facet_0 = - (toLight_13 + 1.3400000333786011f * view_25);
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
            float oDotH_0 = dot(view_25, facet_1);
            if(iDotH_0 > 0.0f)
            {
                shown_0 = oDotH_0 < 0.0f;
            }
            else
            {
                shown_0 = false;
            }
            if(shown_0)
            {
                float _S1099 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_4, up_1, view_25));
                float _S1100 = OceanLobeSeen_0(_S1094, SeaBelowLocal_0(surface_4, up_1, toLight_13));
                bool _S1101;
                if(_S1099 > 0.0f)
                {
                    _S1101 = _S1100 > 0.0f;
                }
                else
                {
                    _S1101 = false;
                }
                if(_S1101)
                {
                    both_1 = 1.0f / (1.0f / _S1099 + 1.0f / _S1100 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                float denominator_0 = iDotH_0 + 1.3400000333786011f * oDotH_0;
                attenuation_7 = (float3)(_S1093 * iDotH_0 * - oDotH_0 / _S1086 * 1.7956000566482544f * (1.0f - OceanFresnelIn_0(iDotH_0)) * both_1 * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_4, up_1, facet_1)) / max(denominator_0 * denominator_0, 9.99999993922529029e-09f));
            }
            else
            {
                attenuation_7 = _S1097;
            }
            float3 lit_10 = attenuation_7 + foam_1 * 0.60000002384185791f / 3.1415927410125732f * dot(toLight_13, up_1);
            attenuation_7 = _S1098;
            lit_9 = lit_10;
        }
        else
        {
            float3 _S1102 = LightAttenuationWater_1(lightIt_2, light_19, position_27, surface_4.geometryNormal_7, toLight_13);
            if((dot(surface_4.normal_17, toLight_13)) > 0.0f)
            {
                float3 halfway_0 = normalize(toLight_13 + view_25);
                float _S1103 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_4, surface_4.normal_17, view_25));
                float _S1104 = OceanLobeSeen_0(_S1094, SeaBelowLocal_0(surface_4, surface_4.normal_17, toLight_13));
                if(_S1103 > 0.0f)
                {
                    shown_0 = _S1104 > 0.0f;
                }
                else
                {
                    shown_0 = false;
                }
                if(shown_0)
                {
                    both_1 = 1.0f / (1.0f / _S1103 + 1.0f / _S1104 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                attenuation_7 = (float3)(_S1093 * OceanFresnelOut_0(saturate(dot(view_25, halfway_0))) * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_4, surface_4.normal_17, halfway_0)) * both_1 / (4.0f * _S1086));
            }
            else
            {
                attenuation_7 = _S1097;
            }
            float3 lit_11 = attenuation_7 + foam_1 * 0.40000000596046448f / 3.1415927410125732f * saturate(- dot(toLight_13, up_1));
            attenuation_7 = _S1102;
            lit_9 = lit_11;
        }
        result_14 = result_14 + lit_9 * light_19.intensity_0.xyz * attenuation_7;
        clusterIt_1 = clusterIt_1 + 1U;
    }
    return result_14;
}

bool TracedRefractionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 2U) != 0U;
}

bool FragmentHelper_0()
{
    bool _S1105 = (IsHelperLane());
    return _S1105;
}

float OceanSeenSlope_0(float sigma_1, float steepness_0)
{
    float c_3 = steepness_0 / sigma_1;
    float cdf_0 = OceanNormalCdf_0(c_3);
    return sigma_1 * cdf_0 / (c_3 * cdf_0 + OceanNormalPdf_0(c_3));
}

float3 ReflectionNormal_0(Surface_0 surface_5, float3 view_26)
{
    if((surface_5.anisotropy_2) <= 0.0f)
    {
        return surface_5.normal_17;
    }
    if((surface_5.sea_0) > 0.0f)
    {
        float _S1106 = surface_5.roughness_10;
        float _S1107 = max(_S1106 * _S1106, 0.0010000000474974513f);
        float alphaT_0 = lerp(_S1107, 1.0f, surface_5.anisotropy_2 * surface_5.anisotropy_2);
        float sigma_2 = sqrt(0.5f * max(alphaT_0 * alphaT_0 - _S1107 * _S1107, 0.0f));
        float along_6 = dot(surface_5.anisotropyT_0, view_26);
        float _S1108 = abs(along_6);
        if((sigma_2 * _S1108) < 9.99999997475242708e-07f)
        {
            return surface_5.normal_17;
        }
        return normalize(surface_5.normal_17 + float(sign(along_6)) * OceanSeenSlope_0(sigma_2, max(dot(surface_5.normal_17, view_26), 0.0f) / _S1108) * surface_5.anisotropyT_0);
    }
    float bend_0 = 1.0f - surface_5.anisotropy_2 * (1.0f - surface_5.roughness_10);
    return normalize(lerp(cross(cross(surface_5.anisotropyB_0, view_26), surface_5.anisotropyB_0), surface_5.normal_17, (float3)(bend_0 * bend_0 * bend_0 * bend_0)));
}

float3 ClearcoatReflected_0(Surface_0 surface_6, float3 view_27, out float strength_3)
{
    strength_3 = surface_6.occlusion_1 * surface_6.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, surface_6.clearcoatRoughness_0, max(dot(surface_6.clearcoatNormal_0, view_27), 9.9999997473787516e-05f)).y;
    return DominantDirection_0(surface_6.clearcoatNormal_0, reflect(- view_27, surface_6.clearcoatNormal_0), surface_6.clearcoatRoughness_0);
}

float3 EnvironmentSpecular_0(Surface_0 surface_7, float3 view_28)
{
    float _S1109 = max(dot(surface_7.normal_17, view_28), 9.9999997473787516e-05f);
    if((surface_7.seaFoam_0) > 0.0f)
    {
        float3 texel_3 = EnvironmentBrdfTexel_0(surface_7.roughness_10, _S1109).xyz;
        return surface_7.f90_3 * texel_3.z * SpecularEnergyCompensation_0(surface_7.f0_4, texel_3.xy);
    }
    return lerp(EnvironmentBrdf_0(surface_7.f0_4, surface_7.f90_3, surface_7.roughness_10, _S1109), surface_7.iridescenceFresnel_0, (float3)surface_7.iridescence_1);
}

float TracedShare_0(float roughness_15)
{
    return 1.0f - smoothstep(0.15000000596046448f, 0.40000000596046448f, roughness_15);
}

float TracedShare_1(float roughness_16, float strength_4)
{
    return TracedShare_0(roughness_16) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_4);
}

void SharpReflections_0(Surface_0 surface_8, float3 view_29, out float3 base_3, out float baseShare_0, out float3 coat_0, out float coatShare_0)
{
    float3 reflectionNormal_0 = ReflectionNormal_0(surface_8, view_29);
    base_3 = DominantDirection_0(reflectionNormal_0, reflect(- view_29, reflectionNormal_0), surface_8.roughness_10);
    float coatStrength_0;
    float3 _S1110 = ClearcoatReflected_0(surface_8, view_29, coatStrength_0);
    coat_0 = _S1110;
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
    float _S1111;
    if(traced_1)
    {
        _S1111 = TracedShare_1(surface_8.roughness_10, Luminance_0(EnvironmentSpecular_0(surface_8, view_29)) * surface_8.occlusion_1);
    }
    else
    {
        _S1111 = 0.0f;
    }
    baseShare_0 = _S1111;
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
        _S1111 = TracedShare_1(surface_8.clearcoatRoughness_0, coatStrength_0);
    }
    else
    {
        _S1111 = 0.0f;
    }
    coatShare_0 = _S1111;
    return;
}

float3 TransmittedRay_0(float3 normal_19, float3 view_30, float ior_2)
{
    float3 _S1112 = - view_30;
    float3 ray_2 = refract(_S1112, normal_19, 1.0f / max(ior_2, 9.9999997473787516e-05f));
    float3 ray_3;
    if((dot(ray_2, ray_2)) == 0.0f)
    {
        ray_3 = _S1112;
    }
    else
    {
        ray_3 = ray_2;
    }
    return normalize(ray_3);
}

bool TransmissionSolid_0(float thickness_2)
{
    bool _S1113;
    if(thickness_2 > 0.0f)
    {
        _S1113 = true;
    }
    else
    {
        _S1113 = ((gPushConstants_0.traced_0) & 16U) != 0U;
    }
    return _S1113;
}

float3 TransmittedLobeRay_0(float3 normal_20, float3 view_31, float roughness_17, float ior_3, bool solid_0, uint sample_1)
{
    float3 sharp_0 = TransmittedRay_0(normal_20, view_31, ior_3);
    float _S1114 = max(roughness_17 * roughness_17, 0.0010000000474974513f);
    float3 into_0;
    if((abs(normal_20.z)) < 0.99900001287460327f)
    {
        into_0 = cross(float3(0.0f, 0.0f, 1.0f), normal_20);
    }
    else
    {
        into_0 = cross(float3(1.0f, 0.0f, 0.0f), normal_20);
    }
    float3 tangent_4 = normalize(into_0);
    float3 bitangent_1 = cross(normal_20, tangent_4);
    float3 local_2 = normalize(float3(dot(view_31, tangent_4), dot(view_31, bitangent_1), max(dot(view_31, normal_20), 9.9999997473787516e-05f)));
    float2 u_3 = TracedRandom_0(gFragmentPixel_0, TracedFrame_0() * 3U + sample_1);
    u_3[int(0)] = u_3[int(0)] * 0.97000002861022949f;
    float3 h_1 = TracedVisibleNormal_0(local_2, _S1114, u_3);
    float3 _S1115 = - view_31;
    float3 into_1 = refract(_S1115, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_20), 1.0f / max(ior_3, 9.9999997473787516e-05f));
    bool _S1116;
    if((dot(into_1, into_1)) == 0.0f)
    {
        _S1116 = true;
    }
    else
    {
        _S1116 = (dot(into_1, normal_20)) >= 0.0f;
    }
    if(_S1116)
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
    float3 through_6 = refract(into_2, normal_20, ior_3);
    if((dot(through_6, through_6)) == 0.0f)
    {
        into_0 = _S1115;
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

float TransmittedInView_0(float3 _S1117, uint _S1118, uint _S1119, out float2 _S1120)
{
    float4 clip_10 = mul(gSetView_gViewData_0[_S1118][_S1119].viewProjection_1, float4(_S1117, 1.0f));
    float _S1121 = clip_10.w;
    float2 _S1122;
    if(_S1121 > 0.0f)
    {
        _S1122 = clip_10.xy / _S1121 * 0.5f + 0.5f;
    }
    else
    {
        _S1122 = (float2)-1.0f;
    }
    _S1120 = _S1122;
    float2 _S1123 = min(_S1122, 1.0f - _S1122);
    return saturate(min(_S1123.x, _S1123.y) / 0.05000000074505806f);
}

bool TransmittedTraced_0(float3 normal_21, float3 view_32, float3 position_28, float roughness_19, float ior_5, float thickness_3, uint viewId_5, uint sample_2, out float3 direction_20)
{
    float3 ray_4 = TransmittedRay_0(normal_21, view_32, ior_5);
    direction_20 = TransmittedLobeRay_0(normal_21, view_32, roughness_19, ior_5, TransmissionSolid_0(thickness_3), sample_2);
    float2 local_3;
    bool _S1124;
    if(TracedRefractionsOn_0())
    {
        _S1124 = !TracedGlossyHere_0();
    }
    else
    {
        _S1124 = false;
    }
    if(_S1124)
    {
        if((TransmittedTracedShare_0(roughness_19, ior_5)) > 0.0f)
        {
            _S1124 = true;
        }
        else
        {
            _S1124 = (TransmittedInView_0(position_28 + ray_4 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_3)) < 1.0f;
        }
    }
    else
    {
        _S1124 = false;
    }
    return _S1124;
}

struct TracedCone_0
{
    float width_2;
    float spread_13;
};

TracedCone_0 TracedPixelCone_0(float3 position_29)
{
    StructuredBuffer<ViewData_0 > _S1125 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1126 = gShadingViewId_0;
    float4 clip_11 = mul(_S1125[_S1126].viewProjection_1, float4(position_29, 1.0f));
    float3 ndc_2 = clip_11.xyz / clip_11.w;
    float4 beside_1 = mul(_S1125[_S1126].inverseViewProjection_1, float4(ndc_2.x, ndc_2.y + 2.0f / max(_S1125[_S1126].viewport_0.w, 1.0f), ndc_2.z, 1.0f));
    TracedCone_0 cone_3;
    float _S1127 = max(distance(beside_1.xyz / beside_1.w, position_29), 9.99999997475242708e-07f);
    cone_3.width_2 = _S1127;
    cone_3.spread_13 = _S1127 / max(distance(_S1125[_S1126].eyePosition_0.xyz, position_29), 9.99999997475242708e-07f);
    return cone_3;
}

float3 TracedAboveGeometry_0(float3 direction_21, float3 geometryNormal_9)
{
    float below_9 = dot(direction_21, geometryNormal_9) - 0.019999999552965164f;
    float3 _S1128;
    if(below_9 < 0.0f)
    {
        _S1128 = normalize(direction_21 - geometryNormal_9 * below_9);
    }
    else
    {
        _S1128 = direction_21;
    }
    return _S1128;
}

float GlassRounding_0(float3 position_30, float3 origin_12)
{
    float3 _S1129 = max(abs(position_30), abs(origin_12));
    return 9.9999997473787516e-06f * max(max(_S1129.x, max(_S1129.y, _S1129.z)), 1.0f);
}

uint GlassSurfaceCount_0()
{
    uint count_4 = ((gPushConstants_0.traced_0) >> 10U) & 15U;
    uint _S1130;
    if(count_4 == 0U)
    {
        _S1130 = 8U;
    }
    else
    {
        _S1130 = min(count_4, 15U);
    }
    return _S1130;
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
    float3 position_31;
    float3 geometryNormal_10;
    float3 normal_22;
    float3 view_33;
    float alpha_1;
    float push_0;
    float3 through_7;
    float3 direction_22;
    bool drawn_2;
};

TracedLobe_0 TracedLobeNone_0()
{
    TracedLobe_0 lobe_1;
    float3 _S1131 = (float3)0.0f;
    lobe_1.position_31 = _S1131;
    float3 _S1132 = float3(0.0f, 0.0f, 1.0f);
    lobe_1.geometryNormal_10 = _S1132;
    lobe_1.normal_22 = _S1132;
    lobe_1.view_33 = _S1132;
    lobe_1.alpha_1 = 1.0f;
    lobe_1.push_0 = 0.0f;
    lobe_1.through_7 = _S1131;
    lobe_1.direction_22 = _S1132;
    lobe_1.drawn_2 = false;
    return lobe_1;
}

static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;

struct TracedIndirectRequest_0
{
    bool wanted_0;
    float3 position_32;
    float3 normal_23;
    float3 direction_23;
    float roughness_20;
    float3 nearNormal_0;
    float nearBias_0;
    float width_3;
    float3 diffuse_1;
    float3 specular_2;
};

TracedIndirectRequest_0 TracedIndirectNone_0()
{
    float3 _S1133 = (float3)0.0f;
    TracedIndirectRequest_0 request_0;
    request_0.wanted_0 = false;
    request_0.position_32 = _S1133;
    request_0.normal_23 = _S1133;
    request_0.direction_23 = _S1133;
    request_0.roughness_20 = 0.0f;
    request_0.nearNormal_0 = _S1133;
    request_0.nearBias_0 = 0.0f;
    request_0.width_3 = 0.0f;
    request_0.diffuse_1 = _S1133;
    request_0.specular_2 = _S1133;
    request_0.wanted_0 = false;
    return request_0;
}

bool GlassReflectionsOn_0()
{
    bool _S1134;
    if(!Skipped_0(1024U))
    {
        _S1134 = ((gPushConstants_0.traced_0) & 262144U) != 0U;
    }
    else
    {
        _S1134 = false;
    }
    return _S1134;
}

float TracedConeLevel_0(TextureView_0 view_34, float4  texCoords_0[int(3)], float worldArea_0, float width_4)
{
    float2 uv0_0 = ViewTexCoord_0(view_34, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_34, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_34, texCoords_0[int(2)]);
    float _S1135 = uv0_0.x;
    float _S1136 = uv0_0.y;
    float uvArea_0 = abs((uv1_1.x - _S1135) * (uv2_0.y - _S1136) - (uv2_0.x - _S1135) * (uv1_1.y - _S1136)) * 0.5f;
    uint textureWidth_0;
    uint textureHeight_0;
    uint levels_0;
    gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(view_34.textureId_0)].GetDimensions(0U, textureWidth_0, textureHeight_0, levels_0);
    return log2(max(width_4 * sqrt(uvArea_0 * float(textureWidth_0) * float(textureHeight_0) / max(worldArea_0, 9.999999960041972e-13f)), 1.0f)) + gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0;
}

float4 TracedSample_0(uint viewId_6, float4  texCoords_1[int(3)], float3 weights_2, float worldArea_1, float width_5)
{
    TextureView_0 view_35 = gSetMaterial_gTextureViews_0.Load(viewId_6);
    float2 _S1137 = ViewTexCoord_0(view_35, texCoords_1[int(0)] * weights_2.x + texCoords_1[int(1)] * weights_2.y + texCoords_1[int(2)] * weights_2.z);
    float _S1138 = TracedConeLevel_0(view_35, texCoords_1, worldArea_1, width_5);
    float4 _S1139 = SampleViewLevel_0(view_35, _S1137, _S1138);
    return _S1139;
}

uint ShadowHash_0(uint2 v_8)
{
    uint2 _S1140 = v_8 * 1664525U + 1013904223U;
    uint2 _S1141 = _S1140;
    _S1141[int(0)] = _S1141[int(0)] + _S1140.y * 1664525U;
    _S1141[int(1)] = _S1141[int(1)] + _S1141.x * 1664525U;
    uint2 _S1142 = _S1141 ^ (_S1141 >> 16U);
    _S1141 = _S1142;
    _S1141[int(0)] = _S1141[int(0)] + _S1142.y * 1664525U;
    _S1141[int(1)] = _S1141[int(1)] + _S1141.x * 1664525U;
    uint2 _S1143 = _S1141 ^ (_S1141 >> 16U);
    _S1141 = _S1143;
    return (_S1143.x) ^ (_S1143.y);
}

struct EmitterRandom_0
{
    uint state_0;
};

EmitterRandom_0 EmitterRandomAt_0(uint2 place_13, uint seed_2)
{
    EmitterRandom_0 random_2;
    random_2.state_0 = ShadowHash_0(place_13 ^ uint2(seed_2 * 2654435769U, seed_2 * 2246822507U));
    return random_2;
}

float EmitterRandom_Next_0(inout EmitterRandom_0 this_0)
{
    uint _S1144 = this_0.state_0 * 747796405U + 2891336453U;
    this_0.state_0 = _S1144;
    uint word_1 = ((_S1144 >> ((_S1144 >> 28U) + 4U)) ^ _S1144) * 277803737U;
    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}

float3 TracedLobeReflection_0(float3 normal_24, float3 view_36, float alpha_2, float2 u_4)
{
    float3 _S1145;
    if((abs(normal_24.z)) < 0.99900001287460327f)
    {
        _S1145 = cross(float3(0.0f, 0.0f, 1.0f), normal_24);
    }
    else
    {
        _S1145 = cross(float3(1.0f, 0.0f, 0.0f), normal_24);
    }
    float3 tangent_5 = normalize(_S1145);
    float3 bitangent_2 = cross(normal_24, tangent_5);
    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_36, tangent_5), dot(view_36, bitangent_2), max(dot(view_36, normal_24), 9.9999997473787516e-05f))), alpha_2, u_4);
    float3 _S1146 = - view_36;
    float3 direction_24 = reflect(_S1146, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_24);
    if((dot(direction_24, normal_24)) > 0.0f)
    {
        _S1145 = direction_24;
    }
    else
    {
        _S1145 = reflect(_S1146, normal_24);
    }
    return _S1145;
}

struct GlassPath_0
{
    float3 origin_13;
    float3 direction_25;
    float3 throughput_0;
    bool inside_1;
    float3 attenuationColor_2;
    float attenuationDistance_1;
};

bool TracedMirror_0(inout GlassPath_0 path_0, BvhHit_0 hit_10, uint bounce_2, float coneWidth_0, out TracedLobe_0 lobe_2)
{
    lobe_2 = TracedLobeNone_0();
    bool _S1147;
    if(!BvhHitSomething_0(hit_10))
    {
        _S1147 = true;
    }
    else
    {
        _S1147 = hit_10.capped_0;
    }
    if(_S1147)
    {
        _S1147 = true;
    }
    else
    {
        if(!hit_10.frontFace_0)
        {
            _S1147 = ((hit_10.flags_3) & 1U) == 0U;
        }
        else
        {
            _S1147 = false;
        }
    }
    if(_S1147)
    {
        return false;
    }
    uint _S1148 = (hit_10.flags_3) >> 8U;
    float _S1149 = gSetMaterial_gMaterialData_0[_S1148].metallic_0;
    if((gSetMaterial_gMaterialData_0[_S1148].metallic_0) < 0.5f)
    {
        _S1147 = true;
    }
    else
    {
        _S1147 = ((gSetMaterial_gMaterialData_0[_S1148].flags_0) & 512U) != 0U;
    }
    if(_S1147)
    {
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S1150 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_10.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1151 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_10.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1152 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_10.firstIndex_0 + 2U));
    float _S1153 = hit_10.barycentrics_0.x;
    float _S1154 = hit_10.barycentrics_0.y;
    float _S1155 = 1.0f - _S1153 - _S1154;
    float3 weights_3 = float3(_S1155, _S1153, _S1154);
    float4  texCoords_2[int(3)] = { _S1150.texCoord01_0, _S1151.texCoord01_0, _S1152.texCoord01_0 };
    float3  positions_0[int(3)];
    positions_0[int(0)] = _S1150.position_0;
    positions_0[int(1)] = _S1151.position_0;
    positions_0[int(2)] = _S1152.position_0;
    float3 view_37 = - path_0.direction_25;
    float3 geometryNormal_11;
    if((dot(hit_10.normal_2, view_37)) >= 0.0f)
    {
        geometryNormal_11 = hit_10.normal_2;
    }
    else
    {
        geometryNormal_11 = - hit_10.normal_2;
    }
    float3 normal_25;
    if((hit_10.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_7 = gSetModelInstances_gModelInstances_0[gPushConstants_0.frameIndex_0].Load(hit_10.modelInstance_0);
        uint cornerIt_1 = 0U;
        for(;;)
        {
            if(cornerIt_1 < 3U)
            {
            }
            else
            {
                break;
            }
            positions_0[cornerIt_1] = mul(instance_7.modelTransform_0, float4(positions_0[cornerIt_1], 1.0f)).xyz;
            cornerIt_1 = cornerIt_1 + 1U;
        }
        float3 interpolated_0 = _S1150.normal_1 * _S1155 + _S1151.normal_1 * _S1153 + _S1152.normal_1 * _S1154;
        if((dot(interpolated_0, interpolated_0)) > 9.99999993922529029e-09f)
        {
            float3 placed_0 = normalize(mul(instance_7.inverseTransposeModelTransform_0, float4(interpolated_0, 0.0f)).xyz);
            if((dot(placed_0, geometryNormal_11)) < 0.0f)
            {
                normal_25 = - placed_0;
            }
            else
            {
                normal_25 = placed_0;
            }
        }
        else
        {
            normal_25 = geometryNormal_11;
        }
    }
    else
    {
        normal_25 = geometryNormal_11;
    }
    float worldArea_2 = length(cross(positions_0[int(1)] - positions_0[int(0)], positions_0[int(2)] - positions_0[int(0)])) * 0.5f;
    float roughness_21 = gSetMaterial_gMaterialData_0[_S1148].roughness_0;
    uint _S1156 = gSetMaterial_gMaterialData_0[_S1148].flags_0;
    float metallic_4;
    float roughness_22;
    if(((gSetMaterial_gMaterialData_0[_S1148].flags_0) & 32U) != 0U)
    {
        float4 _S1157 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1148].metallicRoughnessView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        float2 sample_3 = _S1157.xy;
        float roughness_23 = roughness_21 * sample_3.x;
        metallic_4 = _S1149 * sample_3.y;
        roughness_22 = roughness_23;
    }
    else
    {
        metallic_4 = _S1149;
        roughness_22 = roughness_21;
    }
    if(metallic_4 < 0.5f)
    {
        _S1147 = true;
    }
    else
    {
        _S1147 = roughness_22 > 0.44999998807907104f;
    }
    if(_S1147)
    {
        return false;
    }
    float3 color_11 = (_S1150.color_1.xyz * _S1155 + _S1151.color_1.xyz * _S1153 + _S1152.color_1.xyz * _S1154) * gSetMaterial_gMaterialData_0[_S1148].color_0.xyz;
    float3 color_12;
    if((_S1156 & 1U) != 0U)
    {
        float4 _S1158 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1148].baseColorView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        color_12 = color_11 * _S1158.xyz;
    }
    else
    {
        color_12 = color_11;
    }
    float3 position_33 = path_0.origin_13 + path_0.direction_25 * hit_10.t_0;
    float3 specular_3 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_12, (float3)metallic_4), 1.0f, roughness_22, max(dot(normal_25, view_37), 9.9999997473787516e-05f));
    float _S1159 = max(roughness_22 * roughness_22, 0.0010000000474974513f);
    EmitterRandom_0 random_3 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_2 * 40503U, 42319U), TracedFrame_0());
    float _S1160 = EmitterRandom_Next_0(random_3);
    float _S1161 = EmitterRandom_Next_0(random_3);
    float2 u_5 = float2(_S1160, _S1161);
    path_0.throughput_0 = path_0.throughput_0 * specular_3;
    path_0.direction_25 = TracedAboveGeometry_0(TracedLobeReflection_0(normal_25, view_37, _S1159, u_5), geometryNormal_11);
    path_0.origin_13 = position_33 + geometryNormal_11 * max(9.9999997473787516e-05f * hit_10.t_0, 9.9999997473787516e-05f);
    lobe_2.position_31 = position_33;
    lobe_2.geometryNormal_10 = geometryNormal_11;
    lobe_2.normal_22 = normal_25;
    lobe_2.view_33 = view_37;
    lobe_2.alpha_1 = _S1159;
    lobe_2.through_7 = path_0.throughput_0;
    lobe_2.direction_22 = path_0.direction_25;
    lobe_2.drawn_2 = true;
    return true;
}

float3 GlassPlacedNormal_0(float3 vertexNormal_0, BvhHit_0 glass_1, uint frameIndex_8)
{
    float3 normal_26;
    if((glass_1.normalInstance_0) != 4294967295U)
    {
        float3 normal_27 = normalize(mul(gSetModelInstances_gModelInstances_0[frameIndex_8].Load(glass_1.normalInstance_0).inverseTransposeModelTransform_0, float4(vertexNormal_0, 0.0f)).xyz);
        float _S1162 = dot(normal_27, glass_1.normal_2);
        if(_S1162 > 0.0f)
        {
            normal_26 = normal_27;
        }
        else
        {
            if(_S1162 < 0.0f)
            {
                normal_26 = - normal_27;
            }
            else
            {
                normal_26 = glass_1.normal_2;
            }
        }
    }
    else
    {
        normal_26 = glass_1.normal_2;
    }
    if(all(isfinite(normal_26)))
    {
    }
    else
    {
        normal_26 = glass_1.normal_2;
    }
    return normal_26;
}

bool GlassFlat_0(float3  normals_0[int(3)], float3  positions_1[int(3)], out float radius_4)
{
    float3 a_8 = normalize(normals_0[int(0)]);
    float3 b_6 = normalize(normals_0[int(1)]);
    float3 c_4 = normalize(normals_0[int(2)]);
    radius_4 = 1.00000001504746622e+30f;
    if(!((min(dot(a_8, b_6), min(dot(b_6, c_4), dot(a_8, c_4)))) < 0.99996191263198853f))
    {
        return true;
    }
    radius_4 = 1.0f / max(max(length(a_8 - b_6) / max(length(positions_1[int(0)] - positions_1[int(1)]), 1.00000000317107685e-30f), max(length(b_6 - c_4) / max(length(positions_1[int(1)] - positions_1[int(2)]), 1.00000000317107685e-30f), length(a_8 - c_4) / max(length(positions_1[int(0)] - positions_1[int(2)]), 1.00000000317107685e-30f))), 1.00000000317107685e-30f);
    return false;
}

float GlassPlacedScale_0(BvhHit_0 glass_2, uint frameIndex_9)
{
    if((glass_2.normalInstance_0) == 4294967295U)
    {
        return 1.0f;
    }
    ModelInstance_0 _S1163 = gSetModelInstances_gModelInstances_0[frameIndex_9].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S1163.modelTransform_0[int(0)].xyz, _S1163.modelTransform_0[int(1)].xyz, _S1163.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}

struct GlassSurface_0
{
    float3 position_34;
    float3 normal_28;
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

GlassSurface_0 GlassSurfaceAt_0(float3 origin_14, float3 direction_26, BvhHit_0 glass_3, uint frameIndex_10)
{
    GlassSurface_0 surface_9;
    surface_9.position_34 = origin_14 + direction_26 * glass_3.t_0;
    surface_9.material_0 = gSetMaterial_gMaterialData_0.Load((glass_3.flags_3) >> 8U);
    float3 _S1164 = float3(1.0f - glass_3.barycentrics_0.x - glass_3.barycentrics_0.y, glass_3.barycentrics_0);
    surface_9.texCoord01_9 = (float4)0.0f;
    float3 _S1165 = (float3)0.0f;
    float3  normals_1[int(3)];
    float3  positions_2[int(3)];
    surface_9.vertexColor_0 = _S1165;
    uint cornerIt_2 = 0U;
    float3 vertexNormal_1 = _S1165;
    for(;;)
    {
        if(cornerIt_2 < 3U)
        {
        }
        else
        {
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_2 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_3.firstIndex_0 + cornerIt_2));
        surface_9.texCoord01_9 = surface_9.texCoord01_9 + corner_2.texCoord01_0 * _S1164[cornerIt_2];
        normals_1[cornerIt_2] = corner_2.normal_1;
        positions_2[cornerIt_2] = corner_2.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_2.normal_1 * _S1164[cornerIt_2];
        surface_9.vertexColor_0 = surface_9.vertexColor_0 + corner_2.color_1.xyz * _S1164[cornerIt_2];
        cornerIt_2 = cornerIt_2 + 1U;
        vertexNormal_1 = vertexNormal_2;
    }
    surface_9.normal_28 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_10);
    bool _S1166 = GlassFlat_0(normals_1, positions_2, surface_9.radius_5);
    bool _S1167;
    if(_S1166)
    {
        _S1167 = true;
    }
    else
    {
        _S1167 = (glass_3.normalInstance_0) == 4294967295U;
    }
    surface_9.flat_0 = _S1167;
    if(_S1167)
    {
        surface_9.radius_5 = 1.00000001504746622e+30f;
    }
    else
    {
        surface_9.radius_5 = surface_9.radius_5 * GlassPlacedScale_0(glass_3, frameIndex_10);
    }
    surface_9.normalInstance_1 = glass_3.normalInstance_0;
    float _S1168 = max(surface_9.material_0.specularColor_0.w, 1.0f);
    surface_9.ior_6 = _S1168;
    float _S1169 = (_S1168 - 1.0f) / (_S1168 + 1.0f);
    surface_9.f0_5 = _S1169 * _S1169;
    surface_9.eps_0 = GlassRounding_0(surface_9.position_34, origin_14);
    return surface_9;
}

bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_10, uint frameIndex_11, bool alongPath_0)
{
    if(path_1.inside_1)
    {
        if(alongPath_0)
        {
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_13, surface_10.position_34));
        }
        float3 refracted_0 = refract(path_1.direction_25, surface_10.normal_28, surface_10.ior_6);
        if((dot(refracted_0, refracted_0)) == 0.0f)
        {
            path_1.direction_25 = reflect(path_1.direction_25, surface_10.normal_28);
            path_1.origin_13 = surface_10.position_34 + surface_10.normal_28 * surface_10.eps_0;
            return true;
        }
        float3 refracted_1 = normalize(refracted_0);
        path_1.throughput_0 = path_1.throughput_0 * (1.0f - FresnelSchlick_0((float3)surface_10.f0_5, 1.0f, saturate(dot(refracted_1, - surface_10.normal_28))).x);
        path_1.direction_25 = refracted_1;
        path_1.origin_13 = surface_10.position_34 - surface_10.normal_28 * surface_10.eps_0;
        path_1.inside_1 = false;
        return true;
    }
    float3 color_13 = surface_10.material_0.color_0.xyz * surface_10.vertexColor_0;
    float3 color_14;
    if(((surface_10.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_10.material_0.baseColorView_0);
        float4 _S1170 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_10.texCoord01_9), 0.0f);
        color_14 = color_13 * _S1170.xyz;
    }
    else
    {
        color_14 = color_13;
    }
    float metallic_5;
    if(((surface_10.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_10.material_0.metallicRoughnessView_0);
        float4 _S1171 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_10.texCoord01_9), 0.0f);
        metallic_5 = surface_10.material_0.metallic_0 * _S1171.y;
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
        float4 _S1172 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_10.texCoord01_9), 0.0f);
        transmission_1 = transmission_1 * _S1172.x;
    }
    float _S1173 = 1.0f - FresnelSchlick_0((float3)surface_10.f0_5, 1.0f, saturate(dot(- path_1.direction_25, surface_10.normal_28))).x;
    float3 _S1174 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_14 * _S1173);
    path_1.throughput_0 = _S1174;
    if(all(_S1174 <= 0.0f))
    {
        return false;
    }
    float _S1175 = surface_10.material_0.transmission_0.y;
    if(!TransmissionSolid_0(_S1175))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S1173;
        path_1.origin_13 = surface_10.position_34 + path_1.direction_25 * surface_10.eps_0;
        return true;
    }
    float thickness_4;
    if(((surface_10.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_10.material_0.thicknessView_0);
        float4 _S1176 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_10.texCoord01_9), 0.0f);
        thickness_4 = _S1175 * _S1176.x;
    }
    else
    {
        thickness_4 = _S1175;
    }
    if((surface_10.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S1177 = gSetModelInstances_gModelInstances_0[frameIndex_11].Load(surface_10.normalInstance_1);
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S1177.modelTransform_0[int(0)].xyz, _S1177.modelTransform_0[int(1)].xyz, _S1177.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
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
    path_1.direction_25 = normalize(refract(path_1.direction_25, surface_10.normal_28, 1.0f / surface_10.ior_6));
    path_1.origin_13 = surface_10.position_34 - surface_10.normal_28 * surface_10.eps_0;
    path_1.inside_1 = true;
    return true;
}

float3 EmitterUnpackNormal_0(float packed_0)
{
    uint value_3 = uint(packed_0);
    float2 folded_0 = float2(float(value_3 & 2047U), float(value_3 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S1178 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));
    float3 normal_29 = _S1178;
    if((_S1178.z) < 0.0f)
    {
        normal_29.xy = (1.0f - abs(normal_29.yx)) * select((normal_29.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(normal_29);
}

float3 TransmissionDecompress_0(float3 color_15, float exposure_2)
{
    return color_15 / max(1.0f - max(max(color_15.x, color_15.y), color_15.z) * exposure_2, 0.0010000000474974513f);
}

float OceanEyeDepth_0(uint view_38)
{
    return gSetGlobalTextures_gTextures_0[151U].Load(int3(int(view_38), int(0), int(0))).w;
}

float FogVolumeRate_0(float reach_1, uint sliceCount_1)
{
    return log(max(reach_1, 0.0010000000474974513f) / 2.0f + 1.0f) / float(sliceCount_1 - 1U);
}

float FogVolumeSlice_0(float meters_1, float reach_2, uint sliceCount_2)
{
    return log(max(meters_1, 0.0f) / 2.0f + 1.0f) / FogVolumeRate_0(reach_2, sliceCount_2);
}

bool OceanAirLight_0(out LightData_0 light_20, out float3 toLight_14)
{
    toLight_14 = float3(0.0f, 1.0f, 0.0f);
    float4 _S1179 = (float4)0.0f;
    light_20.positionRange_0 = _S1179;
    light_20.direction_0 = _S1179;
    light_20.intensity_0 = _S1179;
    light_20.spotScale_0 = 0.0f;
    light_20.spotOffset_0 = 0.0f;
    light_20.type_0 = 0U;
    light_20.size_0 = 0.0f;
    uint airLight_1 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0) == 4294967295U)
    {
        return false;
    }
    light_20 = gSetModelInstances_gLights_0.Load(airLight_1);
    toLight_14 = - light_20.direction_0.xyz;
    bool _S1180;
    if((light_20.type_0) == 0U)
    {
        _S1180 = (toLight_14.y) > 0.0f;
    }
    else
    {
        _S1180 = false;
    }
    return _S1180;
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
    float first_4;
    if((abs(off_0)) < 0.019999999552965164f)
    {
        first_4 = (0.18843398988246918f - -0.86368715763092041f * off_0 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_0 / 6.0f) / half2_0) / (12.566370964050293f * deltaNu_0);
    }
    else
    {
        float _S1181 = -0.29174995422363281f * off_0;
        float _S1182 = 1.0f - deltaNu_0;
        first_4 = (_S1181 - _S1182 + (delta_0 * _S1182 - _S1181) / half2_0) / (12.566370964050293f * off_0 * off_0 * deltaNu_0);
    }
    float back_1 = pow(133.33332824707031f, -0.29174995422363281f);
    return (first_4 + (1.0f - back_1) / (6651.798828125f * back_1) * (3.0f * cosine_9 * cosine_9 - 1.0f)) / 0.45446240901947021f;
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
    float3  uvw_0[int(4)];
    float4 weights_4;
    uint count_5;
};

float3 AerialPerspectiveRead_0(uint image_1, AerialPerspectiveTaps_0 taps_0)
{
    float3 _S1183 = (float3)0.0f;
    uint tapIt_1 = 0U;
    float3 value_4 = _S1183;
    for(;;)
    {
        if(tapIt_1 < (taps_0.count_5))
        {
        }
        else
        {
            break;
        }
        uint _S1184 = tapIt_1;
        if((taps_0.weights_4[tapIt_1]) > 0.0f)
        {
            value_4 = value_4 + taps_0.weights_4[_S1184] * gSetGlobalTextures_gAerialPerspective_0[image_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], taps_0.uvw_0[tapIt_1], 0.0f).xyz;
        }
        tapIt_1 = tapIt_1 + 1U;
    }
    return value_4;
}

float SkyAltitudeAlong_0(float r_11, float mu_2, float distance_7)
{
    float _S1185 = 2.0f * r_11;
    return max((distance_7 * (distance_7 + _S1185 * mu_2) + (r_11 - 6360.0f) * (r_11 + 6360.0f)) / (sqrt(max(r_11 * r_11 + distance_7 * distance_7 + _S1185 * distance_7 * mu_2, 0.0f)) + 6360.0f), 0.0f);
}

float3 SkyTransmittanceAlong_0(float r_12, float mu_3, float distance_8, float aerosols_1)
{
    float _S1186 = clamp(- r_12 * mu_3, 0.0f, distance_8);
    float3 _S1187 = (float3)0.0f;
    uint sideIt_0 = 0U;
    float3 depth_8 = _S1187;
    for(;;)
    {
        if(sideIt_0 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S1188 = sideIt_0 == 0U;
        float start_1;
        if(_S1188)
        {
            start_1 = 0.0f;
        }
        else
        {
            start_1 = _S1186;
        }
        float end_0;
        if(_S1188)
        {
            end_0 = _S1186;
        }
        else
        {
            end_0 = distance_8;
        }
        if(!(end_0 > start_1))
        {
            sideIt_0 = sideIt_0 + 1U;
            continue;
        }
        float _S1189 = (end_0 - start_1) / 4.0f;
        float from_6 = SkyAltitudeAlong_0(r_12, mu_3, start_1);
        uint pieceIt_0 = 1U;
        float3 depth_9 = depth_8;
        for(;;)
        {
            if(pieceIt_0 <= 4U)
            {
            }
            else
            {
                break;
            }
            float to_2 = SkyAltitudeAlong_0(r_12, mu_3, start_1 + float(pieceIt_0) * _S1189);
            float3 depth_10 = depth_9 + SkyMediumAlong_0(from_6, to_2, aerosols_1).extinction_3 * _S1189;
            uint _S1190 = pieceIt_0 + 1U;
            from_6 = to_2;
            pieceIt_0 = _S1190;
            depth_9 = depth_10;
        }
        depth_8 = depth_9;
        sideIt_0 = sideIt_0 + 1U;
    }
    return exp(- depth_8);
}

float AerialPerspectiveShadow_0(uint lightIndex_8, float3 position_35)
{
    uint frameIndex_12 = gPushConstants_0.frameIndex_0;
    uint first_5 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_8);
    if(first_5 == 4294967295U)
    {
        return 1.0f;
    }
    float2 atlasSize_3;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_3[int(0)], atlasSize_3[int(1)]);
    uint _S1191 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    uint cascade_5 = 0U;
    for(;;)
    {
        if(cascade_5 < _S1191)
        {
        }
        else
        {
            break;
        }
        uint _S1192 = first_5 + cascade_5;
        StructuredBuffer<ShadowData_0 > _S1193 = gSetModelInstances_gShadowViews_0[frameIndex_12];
        float4 clip_12 = mul(_S1193[_S1192].viewProjection_0, float4(position_35, 1.0f));
        float _S1194 = clip_12.w;
        if(_S1194 <= 0.0f)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float3 ndc_3 = clip_12.xyz / _S1194;
        float2 local_4 = ndc_3.xy * 0.5f + 0.5f;
        float4 _S1195 = _S1193[_S1192].atlasRect_0;
        float2 _S1196 = _S1193[_S1192].atlasRect_0.zw;
        float2 margin_1 = 1.0f / (atlasSize_3 * _S1196);
        bool _S1197;
        if(any(local_4 < margin_1))
        {
            _S1197 = true;
        }
        else
        {
            _S1197 = any(local_4 > (1.0f - margin_1));
        }
        bool _S1198;
        if(_S1197)
        {
            _S1198 = true;
        }
        else
        {
            _S1198 = (ndc_3.z) < 0.0f;
        }
        if(_S1198)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float _S1199 = ndc_3.z;
        if(_S1199 > 1.0f)
        {
            return 1.0f;
        }
        float2 st_3 = (_S1195.xy + local_4 * _S1196) * atlasSize_3 - 0.5f;
        float2 base_4 = floor(st_3);
        float2 f_7 = st_3 - base_4;
        float4 stored_3 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_4 + 1.0f) / atlasSize_3);
        float4 visible_2 = select(stored_3 <= _S1199, (float4)1.0f, (float4)0.0f);
        float _S1200 = f_7.x;
        return lerp(lerp(visible_2.w, visible_2.z, _S1200), lerp(visible_2.x, visible_2.y, _S1200), f_7.y);
    }
    return 1.0f;
}

float4 BackdropShadowsAt_0(float2 local_5, uint viewIndex_1)
{
    float2 size_8 = float2(160.0f, 90.0f);
    return gSetGlobalTextures_gTextures_0[87U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (clamp(local_5 * size_8, (float2)0.5f, size_8 - 0.5f) + float2(0.0f, float(viewIndex_1) * 90.0f)) / float2(160.0f, 360.0f), 0.0f);
}

float3 FogSourceShare_0(float3 x_6)
{
    return select(x_6 < 9.9999997473787516e-05f, 1.0f + 0.5f * x_6, x_6 / (1.0f - exp(- x_6)));
}

void FogWithAir_0(float3 fogLight_1, float fogDepth_0, float share_8, float3 airLight_2, float3 airTransmittance_0, out float3 light_21, out float3 transmittance_1)
{
    float3 airDepth_1 = - log(max(airTransmittance_0, (float3)9.99999997475242708e-07f));
    float _S1201 = 1.0f - share_8;
    float3 frontDepth_0 = airDepth_1 * _S1201;
    float3 frontTransmittance_0 = exp(- frontDepth_0);
    float3 mixedDepth_0 = fogDepth_0 + airDepth_1 * share_8;
    float3 _S1202 = FogSourceShare_0(airDepth_1);
    light_21 = airLight_2 * _S1201 * _S1202 / FogSourceShare_0(frontDepth_0) + frontTransmittance_0 * ((fogLight_1 * FogSourceShare_0((float3)fogDepth_0) + airLight_2 * share_8 * _S1202) / FogSourceShare_0(mixedDepth_0));
    transmittance_1 = frontTransmittance_0 * exp(- mixedDepth_0);
    return;
}

bool OceanWaterInVolume_0(uint _S1203, int _S1204, uint _S1205)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1206 = gSetModelInstances_gAerialPerspectiveData_0[_S1203];
    bool _S1207;
    if((_S1206[_S1204].fogVolume_0) == 0U)
    {
        _S1207 = true;
    }
    else
    {
        _S1207 = Skipped_0(4096U);
    }
    if(_S1207)
    {
        _S1207 = true;
    }
    else
    {
        _S1207 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U;
    }
    if(_S1207)
    {
        return false;
    }
    if((_S1206[_S1204].fogReach_0[min(_S1205, 3U)]) > 0.0f)
    {
        _S1207 = (OceanEyeDepth_0(_S1205)) > 0.0f;
    }
    else
    {
        _S1207 = false;
    }
    return _S1207;
}

void FogVolumeAt_0(uint _S1208, int _S1209, float2 _S1210, uint _S1211, float _S1212, out float3 _S1213, out float _S1214)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1215 = gSetModelInstances_gAerialPerspectiveData_0[_S1208];
    _S1213 = (float3)0.0f;
    _S1214 = 1.0f;
    if((_S1215[_S1209].fogVolume_0) == 0U)
    {
        return;
    }
    uint _S1216 = min(_S1211, 3U);
    float4 _S1217 = _S1215[_S1209].fogReach_0;
    if((_S1215[_S1209].fogReach_0[_S1216]) <= 0.0f)
    {
        return;
    }
    uint3 volume_0 = _S1215[_S1209].fogVolumeSize_0.xyz;
    uint _S1218 = volume_0.z;
    float2 _S1219 = float2(volume_0.xy);
    float4 stored_4 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S1210 * _S1219, (float2)0.5f, _S1219 - 0.5f), float(_S1211 * _S1218) + FogVolumeSlice_0(min(_S1212, _S1217[_S1216]), _S1217[_S1216], _S1218) + 0.5f) / float3(240.0f, 135.0f, float(128U * max(_S1215[_S1209].viewCount_1, 1U))), 0.0f);
    _S1213 = stored_4.xyz;
    _S1214 = stored_4.w;
    return;
}

float3 OceanDiffuseSeen_0(uint _S1220, int _S1221, uint _S1222, uint _S1223, float _S1224, float _S1225)
{
    float scale_3 = gSetModelInstances_gOceanData_0[_S1220][_S1221].waterPure_0.w;
    float share_9 = saturate(max(_S1224, 0.0f) / scale_3);
    uint _S1226 = min(uint(23.0f * pow(share_9, 0.3333333432674408f)), 22U);
    float nearDepth_1 = scale_3 * pow(float(_S1226) / 23.0f, 3.0f);
    float way_1 = acos(clamp(_S1225, -1.0f, 1.0f)) / 3.1415927410125732f * 12.0f;
    uint _S1227 = min(uint(way_1), 11U);
    uint row_0 = gSetModelInstances_gOceanData_0[_S1220][_S1221].diffuseRow_0 + (_S1222 * 2U + _S1223) * 24U + _S1226;
    int _S1228 = int(_S1227);
    int _S1229 = int(row_0);
    int _S1230 = int(_S1227 + 1U);
    float3 _S1231 = (float3)saturate(way_1 - float(_S1227));
    int _S1232 = int(row_0 + 1U);
    float3 _S1233 = (float3)1.00000000317107685e-30f;
    return exp(lerp(log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1228, _S1229, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1230, _S1229, int(0))).xyz, _S1231), _S1233)), log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1228, _S1232, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1230, _S1232, int(0))).xyz, _S1231), _S1233)), (float3)saturate((share_9 * scale_3 - nearDepth_1) / (scale_3 * pow(float(_S1226 + 1U) / 23.0f, 3.0f) - nearDepth_1))));
}

float3 OceanDiffuseLight_0(uint _S1234, int _S1235, int _S1236, uint _S1237, float _S1238, float3 _S1239)
{
    float _S1240 = _S1239.y;
    float3 light_22 = OceanDiffuseSeen_0(_S1234, _S1235, _S1237, 1U, _S1238, _S1240) * (3.1415927410125732f * EnvironmentIrradiance_0(_S1236, float3(0.0f, 1.0f, 0.0f), gSetModelInstances_gOceanData_0[_S1234][_S1235].surface_0.x));
    LightData_0 sun_2;
    float3 toLight_15;
    bool _S1241 = OceanAirLight_0(sun_2, toLight_15);
    if(!_S1241)
    {
        return light_22;
    }
    float cosine_10 = toLight_15.y;
    return light_22 + OceanDiffuseSeen_0(_S1234, _S1235, _S1237, 0U, _S1238, _S1240) * (sun_2.intensity_0.xyz * cosine_10 * (1.0f - OceanFresnelIn_0(cosine_10)) / (1.0f - OceanFresnelIn_0(1.0f)));
}

float3 OceanBeamSeen_0(uint _S1242, int _S1243, float3 _S1244, float _S1245, float _S1246, float3 _S1247)
{
    StructuredBuffer<OceanData_0 > _S1248 = gSetModelInstances_gOceanData_0[_S1242];
    float cosine_11 = dot(_S1244, _S1247);
    float _S1249 = OceanPurePhase_0(cosine_11);
    float _S1250 = OceanParticlePhaseSeen_0(cosine_11);
    float _S1251 = _S1244.y;
    float up_2 = _S1247.y;
    bool _S1252 = up_2 > 0.0f;
    float _S1253;
    if(_S1252)
    {
        _S1253 = _S1246 / up_2;
    }
    else
    {
        _S1253 = 0.0f;
    }
    float3 _S1254 = (float3)0.0f;
    uint it_1 = 0U;
    float3 light_23 = _S1254;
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
        float3 optics_1 = OceanSeenOptics_0(_S1248[_S1243].waterOptics_0[it_1].xyz);
        float _S1255 = optics_1.x;
        float _S1256 = optics_1.z;
        float scattering_2 = _S1255 * optics_1.y * (_S1256 * _S1249 + (1.0f - _S1256) * _S1250);
        float down_0 = _S1255 * _S1246 / _S1251;
        float rate_4 = _S1255 * (1.0f - up_2 / _S1251);
        float sum_2;
        if(_S1252)
        {
            float gap_0 = rate_4 * _S1253;
            if((abs(gap_0)) < 0.0010000000474974513f)
            {
                sum_2 = exp(- down_0) * _S1253 * (1.0f - 0.5f * gap_0);
            }
            else
            {
                sum_2 = (exp(- down_0) - exp(- _S1255 * _S1253)) / rate_4;
            }
        }
        else
        {
            sum_2 = exp(- down_0) / rate_4;
        }
        float3 light_24 = light_23 + _S1248[_S1243].waterRgb_0[it_1].xyz * (scattering_2 * sum_2);
        it_1 = it_1 + 1U;
        light_23 = light_24;
    }
    return max(light_23 * _S1245, _S1254);
}

float3 OceanWaterLight_0(uint _S1257, int _S1258, int _S1259, float _S1260, float3 _S1261)
{
    float3 _S1262 = OceanDiffuseLight_0(_S1257, _S1258, _S1259, 1U, _S1260, _S1261);
    LightData_0 sun_3;
    float3 toLight_16;
    bool _S1263 = OceanAirLight_0(sun_3, toLight_16);
    if(!_S1263)
    {
        return _S1262;
    }
    float2 across_8 = toLight_16.xz / 1.3400000333786011f;
    float bent_1 = sqrt(max(1.0f - dot(across_8, across_8), 9.99999997475242708e-07f));
    return _S1262 + sun_3.intensity_0.xyz * OceanBeamSeen_0(_S1257, _S1258, float3(across_8.x, bent_1, across_8.y), OceanLightMean_0(toLight_16.y) / bent_1, _S1260, _S1261);
}

void OceanWaterAlong_0(uint _S1264, int _S1265, float2 _S1266, uint _S1267, float _S1268, out float3 _S1269, out float3 _S1270)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1271 = gSetModelInstances_gAerialPerspectiveData_0[_S1264];
    uint _S1272 = gPushConstants_0.frameIndex_0;
    float nearTransmittance_0;
    FogVolumeAt_0(_S1264, _S1265, _S1266, _S1267, _S1268, _S1269, nearTransmittance_0);
    _S1270 = OceanWaterLeft_0(_S1272, int(0), _S1268);
    uint _S1273 = min(_S1267, 3U);
    float4 _S1274 = _S1271[_S1265].fogReach_0;
    if(_S1268 <= (_S1271[_S1265].fogReach_0[_S1273]))
    {
        return;
    }
    float3 _S1275 = OceanWaterLeft_0(_S1272, int(0), _S1274[_S1273]);
    if(!any(_S1275 > 9.9999997473787516e-05f))
    {
        return;
    }
    float3 _S1276 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1267, _S1266 * 2.0f - 1.0f);
    _S1269 = _S1269 + _S1275 * OceanWaterLight_0(_S1272, int(0), int(0), max(OceanDepthAt_0(_S1272, int(0), gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1267].eyePosition_0.xyz + _S1276 * (_S1274[_S1273] / _S1271[_S1265].metersPerUnit_1), false), 0.0f), _S1276) * (1.0f - OceanWaterLeft_0(_S1272, int(0), _S1268 - _S1274[_S1273]));
    return;
}

float AerialPerspectiveRise_0(uint _S1277, uint _S1278, float2 _S1279)
{
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S1277][_S1278].inverseViewProjection_1, float4(_S1279, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S1277][_S1278].inverseViewProjection_1, float4(_S1279, 0.0f, 1.0f));
    return farPoint_1.y * nearPoint_1.w - nearPoint_1.y * farPoint_1.w;
}

AerialPerspectiveTaps_0 AerialPerspectiveTapsAt_0(uint _S1280, int _S1281, float2 _S1282, uint _S1283, float _S1284, uint _S1285)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1286 = gSetModelInstances_gAerialPerspectiveData_0[_S1280];
    float2 cells_2 = float2(160.0f, 90.0f);
    float _S1287 = float(_S1285);
    float2 size_9 = cells_2 / _S1287;
    uint sliceCount_3 = 64U / _S1285;
    float w_0 = (float(_S1283 * sliceCount_3) + min(_S1284 / _S1287, float(sliceCount_3 - 1U)) + 0.5f) / float(sliceCount_3 * max(_S1286[_S1281].viewCount_1, 1U));
    float2 cell_4 = clamp((_S1282 * cells_2 - 0.5f) / _S1287, (float2)0.0f, size_9 - 1.0f);
    AerialPerspectiveTaps_0 taps_1;
    taps_1.uvw_0[int(0)] = float3((cell_4 + 0.5f) / size_9, w_0);
    taps_1.weights_4 = float4(1.0f, 0.0f, 0.0f, 0.0f);
    taps_1.count_5 = 1U;
    uint _S1288 = gPushConstants_0.frameIndex_0;
    bool _S1289 = (AerialPerspectiveRise_0(gPushConstants_0.frameIndex_0, _S1283, _S1282 * 2.0f - 1.0f)) >= 0.0f;
    float2 _S1290 = min(floor(cell_4), size_9 - 2.0f);
    float2 f_8 = cell_4 - _S1290;
    float _S1291 = f_8.x;
    float _S1292 = 1.0f - _S1291;
    float _S1293 = f_8.y;
    float _S1294 = 1.0f - _S1293;
    float4 weights_5 = float4(_S1292 * _S1294, _S1291 * _S1294, _S1292 * _S1293, _S1291 * _S1293);
    float3  uvw_1[int(4)];
    bool across_9 = false;
    uint tapIt_2 = 0U;
    for(;;)
    {
        if(tapIt_2 < 4U)
        {
        }
        else
        {
            break;
        }
        float2 at_25 = _S1290 + float2(float(tapIt_2 & 1U), float(tapIt_2 >> 1U));
        uvw_1[tapIt_2] = float3((at_25 + 0.5f) / size_9, w_0);
        if(((AerialPerspectiveRise_0(_S1288, _S1283, (at_25 * _S1287 + 0.5f) / cells_2 * 2.0f - 1.0f)) >= 0.0f) != _S1289)
        {
            weights_5[tapIt_2] = 0.0f;
            across_9 = true;
        }
        tapIt_2 = tapIt_2 + 1U;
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
    taps_1.uvw_0 = uvw_1;
    taps_1.weights_4 = weights_5 / total_4;
    taps_1.count_5 = 4U;
    return taps_1;
}

void AerialPerspectiveAirAt_0(uint _S1295, int _S1296, float2 _S1297, uint _S1298, float3 _S1299, float3 _S1300, float _S1301, out float3 _S1302, out float3 _S1303)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1304 = gSetModelInstances_gAerialPerspectiveData_0[_S1295];
    _S1302 = (float3)0.0f;
    _S1303 = (float3)1.0f;
    if((_S1304[_S1296].skyAir_0) == 0U)
    {
        return;
    }
    float _S1305 = _S1301 * _S1304[_S1296].metersPerUnit_1;
    AerialPerspectiveTaps_0 _S1306 = AerialPerspectiveTapsAt_0(_S1295, _S1296, _S1297, _S1298, AerialPerspectiveSlice_0(_S1305), 2U);
    _S1302 = AerialPerspectiveRead_0(2U, _S1306);
    _S1303 = SkyTransmittanceAlong_0(6360.0f + AerialPerspectiveAltitude_0(_S1295, _S1296, _S1299.y), _S1300.y, _S1305 * 0.0010000000474974513f, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x);
    return;
}

float FogWayBetween_0(uint _S1307, int _S1308, float3 _S1309, float _S1310, float _S1311, out float _S1312, out float _S1313)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1314 = gSetModelInstances_gAerialPerspectiveData_0[_S1307];
    _S1312 = 0.0f;
    _S1313 = 0.0f;
    bool _S1315;
    if((_S1314[_S1308].enabled_2) == 0U)
    {
        _S1315 = true;
    }
    else
    {
        _S1315 = (_S1314[_S1308].fog_0.x) <= 0.0f;
    }
    if(_S1315)
    {
        _S1315 = true;
    }
    else
    {
        _S1315 = !(_S1311 > 0.0f);
    }
    if(_S1315)
    {
        return 0.0f;
    }
    float _S1316 = AerialPerspectiveAltitude_0(_S1307, _S1308, _S1310);
    float _S1317 = 6360.0f + _S1316;
    float farAltitude_0 = length(float3(0.0f, _S1317, 0.0f) + _S1309 * (_S1311 * 0.0010000000474974513f)) - 6360.0f;
    float lowest_1;
    bool sky_2;
    float _S1318 = FogDepthAlongDirection_0(_S1307, _S1308, _S1309, _S1316, lowest_1, sky_2);
    float farLowest_0;
    float _S1319 = FogDepthAlongDirection_0(_S1307, _S1308, _S1309, farAltitude_0, farLowest_0, sky_2);
    float _S1320 = max(_S1318 - _S1319, 0.0f);
    float fall_3 = - _S1309.y;
    float over_1;
    if(fall_3 > 0.0f)
    {
        over_1 = _S1317 * fall_3 * 1000.0f;
    }
    else
    {
        over_1 = 0.0f;
    }
    if(over_1 > 0.0f)
    {
        _S1315 = _S1311 > over_1;
    }
    else
    {
        _S1315 = false;
    }
    float least_2;
    float at_26;
    if(_S1315)
    {
        least_2 = lowest_1;
        at_26 = over_1;
    }
    else
    {
        if(farAltitude_0 < _S1316)
        {
            least_2 = farAltitude_0;
            at_26 = _S1311;
        }
        else
        {
            least_2 = _S1316;
            at_26 = 0.0f;
        }
    }
    float _S1321 = _S1320 / max(FogExtinction_1(_S1307, _S1308, least_2), 9.999999960041972e-13f) * 1000.0f;
    _S1312 = _S1321;
    float half_1 = 0.5f * min(_S1321, _S1311);
    _S1313 = clamp(at_26, half_1, _S1311 - half_1);
    return _S1320;
}

void FogLightAlong_0(uint _S1322, int _S1323, float3 _S1324, float _S1325, float _S1326, float _S1327, out float3 _S1328, out float3 _S1329)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1330 = gSetModelInstances_gAerialPerspectiveData_0[_S1322];
    _S1328 = (float3)0.0f;
    _S1329 = (float3)1.0f;
    if(!(_S1326 > 0.0f))
    {
        return;
    }
    float _S1331 = AerialPerspectiveAltitude_0(_S1322, _S1323, _S1325);
    float _S1332 = - _S1326;
    float through_8 = exp(_S1332);
    float fall_4 = - _S1324.y;
    float muSun_0 = _S1330[_S1323].sun_0.y;
    bool _S1333;
    if(fall_4 > 0.0f)
    {
        _S1333 = muSun_0 > 0.0f;
    }
    else
    {
        _S1333 = false;
    }
    if(_S1333)
    {
        _S1333 = _S1326 > 9.9999997473787516e-05f;
    }
    else
    {
        _S1333 = false;
    }
    float sunShare_0;
    if(_S1333)
    {
        float deeper_0 = 1.0f + fall_4 / muSun_0;
        sunShare_0 = (1.0f - exp(_S1332 * deeper_0)) / (deeper_0 * (1.0f - through_8));
    }
    else
    {
        sunShare_0 = 1.0f;
    }
    _S1328 = _S1330[_S1323].fogScattering_0.xyz * (FogSunToward_0(_S1322, _S1323, _S1324, _S1331, _S1327) * sunShare_0 + FogAroundShaded_0(int(0), _S1324, _S1330[_S1323].fogForwardShare_0, _S1327)) * (1.0f - through_8);
    _S1329 = (float3)through_8;
    return;
}

void AerialPerspectiveAt_0(uint _S1334, int _S1335, float2 _S1336, uint _S1337, float _S1338, out float3 _S1339, out float3 _S1340)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1341 = gSetModelInstances_gAerialPerspectiveData_0[_S1334];
    float _S1342 = _S1341[_S1335].metersPerUnit_1;
    float meters_3 = _S1338 * _S1341[_S1335].metersPerUnit_1;
    if(OceanWaterInVolume_0(_S1334, _S1335, _S1337))
    {
        OceanWaterAlong_0(_S1334, _S1335, _S1336, _S1337, meters_3, _S1339, _S1340);
        return;
    }
    float3 fogLight_2;
    float fogTransmittance_1;
    FogVolumeAt_0(_S1334, _S1335, _S1336, _S1337, meters_3, fogLight_2, fogTransmittance_1);
    float reach_3;
    if((_S1341[_S1335].fogVolume_0) != 0U)
    {
        reach_3 = _S1341[_S1335].fogReach_0[min(_S1337, 3U)];
    }
    else
    {
        reach_3 = 0.0f;
    }
    if(reach_3 > 0.0f)
    {
        float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1337].eyePosition_0.xyz;
        float3 _S1343 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1337, _S1336 * 2.0f - 1.0f);
        AerialPerspectiveAirAt_0(_S1334, _S1335, _S1336, _S1337, eye_0, _S1343, min(meters_3, reach_3) / _S1342, _S1339, _S1340);
        if(meters_3 > reach_3)
        {
            float3 farAirLight_0;
            float3 farAirTransmittance_0;
            AerialPerspectiveAirAt_0(_S1334, _S1335, _S1336, _S1337, eye_0, _S1343, _S1338, farAirLight_0, farAirTransmittance_0);
            float y_3 = eye_0.y + _S1343.y * (reach_3 / _S1342);
            float _S1344 = meters_3 - reach_3;
            float way_2;
            float middle_0;
            float _S1345 = FogWayBetween_0(_S1334, _S1335, _S1343, y_3, _S1344, way_2, middle_0);
            float wayShare_0 = saturate(way_2 / 1000.0f);
            float3 point_3 = eye_0 + _S1343 * ((reach_3 + middle_0) / _S1342);
            float _S1346 = CloudShaftAt_0(_S1334, _S1335, point_3, _S1341[_S1335].sun_0.xyz);
            uint _S1347 = _S1341[_S1335].shaftLight_0;
            float sunShade_0;
            if((_S1341[_S1335].shaftLight_0) != 4294967295U)
            {
                float _S1348 = AerialPerspectiveShadow_0(_S1347, point_3);
                sunShade_0 = _S1346 * _S1348;
            }
            else
            {
                sunShade_0 = _S1346;
            }
            if(wayShare_0 > 0.0f)
            {
                sunShade_0 = lerp(sunShade_0, BackdropShadowsAt_0(_S1336, _S1337).w, wayShare_0);
            }
            float3 pastFogLight_0;
            float3 pastFogTransmittance_0;
            FogLightAlong_0(_S1334, _S1335, _S1343, y_3, _S1345, sunShade_0, pastFogLight_0, pastFogTransmittance_0);
            float3 _S1349 = (float3)9.99999997475242708e-07f;
            float3 pastLight_0;
            float3 pastTransmittance_0;
            FogWithAir_0(pastFogLight_0, _S1345, saturate(way_2 / _S1344), max(farAirLight_0 - _S1339, (float3)0.0f) / max(_S1340, _S1349), saturate(farAirTransmittance_0 / max(_S1340, _S1349)), pastLight_0, pastTransmittance_0);
            _S1339 = _S1339 + _S1340 * pastLight_0;
            _S1340 = _S1340 * pastTransmittance_0;
        }
    }
    else
    {
        AerialPerspectiveTaps_0 _S1350 = AerialPerspectiveTapsAt_0(_S1334, _S1335, _S1336, _S1337, AerialPerspectiveSlice_0(meters_3), 1U);
        _S1339 = AerialPerspectiveRead_0(0U, _S1350);
        _S1340 = AerialPerspectiveRead_0(1U, _S1350);
    }
    _S1339 = fogLight_2 + fogTransmittance_1 * _S1339;
    _S1340 = _S1340 * fogTransmittance_1;
    return;
}

bool TracedScreenSeen_0(float3 position_36, float3 normal_30, float3 direction_27, uint materialIndex_0, out float3 radiance_8)
{
    float3 _S1351 = (float3)0.0f;
    radiance_8 = _S1351;
    StructuredBuffer<ViewData_0 > _S1352 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1353 = gShadingViewId_0;
    uint _S1354 = gSetMaterial_gMaterialData_0[materialIndex_0].flags_0;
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
    if((_S1354 & 544U) != 0U)
    {
        alpha_3 = 0.0f;
    }
    else
    {
        alpha_3 = gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0 * gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0;
    }
    float _S1355;
    if(metal_0)
    {
        _S1355 = 0.035000000149011612f;
    }
    else
    {
        _S1355 = 0.51999998092651367f;
    }
    float3 _S1356 = _S1352[_S1353].eyePosition_0.xyz;
    if((dot(direction_27, normalize(position_36 - _S1356))) < (cos(max(alpha_3, _S1355))))
    {
        return false;
    }
    float4 clip_13 = mul(_S1352[_S1353].viewProjection_1, float4(position_36, 1.0f));
    float _S1357 = clip_13.w;
    if(_S1357 <= 0.0f)
    {
        return false;
    }
    float2 local_6 = clip_13.xy / _S1357 * 0.5f + 0.5f;
    float2 _S1358 = _S1352[_S1353].viewport_0.zw;
    float2 _S1359 = _S1352[_S1353].viewport_0.xy;
    float2 at_27 = local_6 * _S1358 + _S1359;
    if(any(at_27 < _S1359))
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = any(at_27 >= (_S1359 + _S1358));
    }
    if(metal_0)
    {
        return false;
    }
    int3 texel_4 = int3(int2(at_27), int(0));
    float2 seen_3 = gSetGlobalTextures_gTextures_0[114U].Load(texel_4).xy;
    float expected_0 = distance(_S1356, position_36);
    float _S1360 = seen_3.x;
    if(_S1360 < 0.0f)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (abs(_S1360 - expected_0)) > (0.0099999997764825821f * expected_0);
    }
    if(metal_0)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (dot(EmitterUnpackNormal_0(seen_3.y), normal_30)) < 0.89999997615814209f;
    }
    if(metal_0)
    {
        return false;
    }
    float4 copied_0 = gSetGlobalTextures_gTextures_0[13U].Load(texel_4);
    radiance_8 = TransmissionDecompress_0(copied_0.xyz, _S1352[_S1353].exposure_1);
    uint _S1361 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        float3 airLight_3;
        float3 airTransmittance_1;
        AerialPerspectiveAt_0(_S1361, int(0), local_6, gShadingViewId_0, expected_0, airLight_3, airTransmittance_1);
        radiance_8 = max(radiance_8 - copied_0.w * airLight_3, _S1351) / max(airTransmittance_1, (float3)9.99999997475242708e-07f);
    }
    return true;
}

void SurfaceUnderSpecular_0(inout Surface_0 surface_11, float3 specular_4)
{
    float3 _S1362 = 1.0f - specular_4;
    surface_11.diffuseColor_0 = surface_11.diffuseColor_0 * _S1362;
    surface_11.diffuseTransmissionColor_0 = surface_11.diffuseTransmissionColor_0 * _S1362;
    return;
}

static float3 gTracedHitPoint_0;

uint3 GiLevelVoxels_0(uint3 size_10, uint level_8)
{
    return max((size_10 + (1U << level_8) - 1U) >> level_8, uint3((int3)int(1)));
}

uint3 GiLevelSize_0(GiData_0 gi_9, uint level_9)
{
    return GiLevelVoxels_0(gi_9.volumeSize_0.xyz, level_9);
}

uint2 TracedLightRange_0(float3 position_37, out bool cells_3)
{
    uint frameIndex_13 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_10 = GiClip_0(0U);
    bool _S1363 = (gi_10.enabled_1) != 0U;
    cells_3 = _S1363;
    if(!_S1363)
    {
        return uint2(0U, gPushConstants_0.lightCount_0);
    }
    uint clipIt_2 = 0U;
    for(;;)
    {
        uint _S1364 = clipIt_2 + 1U;
        if(_S1364 < (gi_10.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_2);
        if(all((abs(position_37 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_2 = _S1364;
    }
    GiData_0 gi_11 = GiClip_0(clipIt_2);
    float3 _S1365 = float3(GiLevelSize_0(gi_11, 0U));
    uint3 _S1366 = min(uint3(clamp((position_37 - gi_11.volumeOrigin_0.xyz) / gi_11.volumeOrigin_0.w, (float3)0.0f, _S1365 - 0.0010000000474974513f) / _S1365 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_13].Load(gi_11.lightCellFirst_0 + (_S1366.z * 16U + _S1366.y) * 16U + _S1366.x);
}

float3 LightMirror_0(uint lightIndex_9, LightData_0 light_25, float3 position_38, float3 geometryNormal_12, out float3 toMirror_0, out float3 unfocused_3, out float swing_3)
{
    toMirror_0 = float3(0.0f, -1.0f, 0.0f);
    float3 _S1367 = (float3)0.0f;
    unfocused_3 = _S1367;
    swing_3 = 0.0f;
    if(Skipped_0(12288U))
    {
        return _S1367;
    }
    uint _S1368 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1369 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    bool _S1370;
    if((_S1369[int(0)].present_0) == 0U)
    {
        _S1370 = true;
    }
    else
    {
        _S1370 = (_S1369[int(0)].lightSideCount_0) < 2U;
    }
    if(_S1370)
    {
        _S1370 = true;
    }
    else
    {
        _S1370 = lightIndex_9 != (_S1369[int(0)].light_0);
    }
    if(_S1370)
    {
        return _S1367;
    }
    float over_2 = - LightWaterDepth_0(_S1368, int(0), position_38);
    if(!(over_2 > 0.0f))
    {
        return _S1367;
    }
    float metersPerUnit_4 = gPushConstants_0.metersPerUnit_0;
    float3 toLight_17;
    float falloff_1 = LightFalloff_0(light_25, position_38, toLight_17);
    toMirror_0 = float3(toLight_17.x, - toLight_17.y, toLight_17.z);
    if(falloff_1 <= 0.0f)
    {
        _S1370 = true;
    }
    else
    {
        _S1370 = (dot(geometryNormal_12, toMirror_0)) <= 0.0f;
    }
    if(_S1370)
    {
        return _S1367;
    }
    float2 place_14 = position_38.xz * metersPerUnit_4;
    float outside_0;
    if((OceanLightHeld_0(_S1368, int(0), lightIndex_9, 1U, place_14, over_2)) < 1.0f)
    {
        float3 sea_4 = position_38 + toMirror_0 * (over_2 / (toLight_17.y * metersPerUnit_4));
        ShadowMapPlace_0 mapPlace_0;
        if((gPushConstants_0.shadows_0) != 0U)
        {
            uint _S1371 = PlaceInShadowMap_0(lightIndex_9, light_25, sea_4, float3(0.0f, 1.0f, 0.0f), toLight_17, mapPlace_0);
            _S1370 = _S1371 == 0U;
        }
        else
        {
            _S1370 = false;
        }
        if(_S1370)
        {
            float _S1372 = ShadowMapFilter_0(mapPlace_0.uv_7, mapPlace_0.depth_3);
            outside_0 = _S1372;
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
    float _S1373 = OceanLightFocusing_0(_S1368, int(0), lightIndex_9, 1U, place_14, over_2, geometryNormal_12.xz, rest_1, swing_3);
    float3 _S1374 = (float3)(falloff_1 * OceanFresnelIn_0(toLight_17.y));
    unfocused_3 = _S1374;
    return _S1374 * (_S1373 + (outside_0 - 1.0f) * rest_1);
}

float3 LightMirror_1(uint lightIndex_10, LightData_0 light_26, float3 position_39, float3 geometryNormal_13, out float3 toMirror_1)
{
    float3 unfocused_4;
    float swing_4;
    float3 _S1375 = LightMirror_0(lightIndex_10, light_26, position_39, geometryNormal_13, toMirror_1, unfocused_4, swing_4);
    return _S1375;
}

float3 SpecularFresnel_0(Surface_0 surface_12, float cosine_12)
{
    if((surface_12.seaFoam_0) > 0.0f)
    {
        return (float3)(surface_12.f90_3 * OceanFresnelIn_0(cosine_12));
    }
    return FresnelSchlick_0(surface_12.f0_4, surface_12.f90_3, cosine_12);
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
    float sum_3 = nDotL_3 * length(float3(alphaT_2 * tDotV_0, alphaB_1 * bDotV_0, nDotV_3)) + nDotV_3 * length(float3(alphaT_2 * tDotL_0, alphaB_1 * bDotL_0, nDotL_3));
    float _S1376;
    if(sum_3 > 0.0f)
    {
        _S1376 = 0.5f / sum_3;
    }
    else
    {
        _S1376 = 0.0f;
    }
    return _S1376;
}

float DistributionGgx_0(float nDotH_1, float alpha_4)
{
    float alpha2_0 = alpha_4 * alpha_4;
    float d_13 = nDotH_1 * nDotH_1 * (alpha2_0 - 1.0f) + 1.0f;
    return alpha2_0 / (3.1415927410125732f * d_13 * d_13);
}

float VisibilitySmithGgxCorrelated_0(float nDotL_4, float nDotV_4, float alpha_5)
{
    float alpha2_1 = alpha_5 * alpha_5;
    float _S1377 = 1.0f - alpha2_1;
    float sum_4 = nDotL_4 * sqrt(nDotV_4 * nDotV_4 * _S1377 + alpha2_1) + nDotV_4 * sqrt(nDotL_4 * nDotL_4 * _S1377 + alpha2_1);
    float _S1378;
    if(sum_4 > 0.0f)
    {
        _S1378 = 0.5f / sum_4;
    }
    else
    {
        _S1378 = 0.0f;
    }
    return _S1378;
}

float3 BaseLobe_0(Surface_0 surface_13, float3 view_39, float3 toLight_18, float nDotL_5)
{
    float _S1379 = surface_13.roughness_10;
    float _S1380 = max(_S1379 * _S1379, 0.0010000000474974513f);
    float _S1381 = max(dot(surface_13.normal_17, view_39), 9.9999997473787516e-05f);
    float3 halfway_1 = normalize(toLight_18 + view_39);
    float nDotH_2 = saturate(dot(surface_13.normal_17, halfway_1));
    float3 fresnel_0 = lerp(SpecularFresnel_0(surface_13, saturate(dot(view_39, halfway_1))), surface_13.iridescenceFresnel_0, (float3)surface_13.iridescence_1);
    float3 diffuse_2 = (1.0f - surface_13.diffuseTransmission_1) * (1.0f - surface_13.sea_0) * surface_13.diffuseColor_0 / 3.1415927410125732f;
    float3 specular_5;
    if((surface_13.seaFoam_0) > 0.0f)
    {
        float2 alphas_3 = (float2)_S1380;
        float3 _S1382 = float3(sqrt(max(1.0f - nDotH_2 * nDotH_2, 0.0f)), 0.0f, nDotH_2);
        float3 _S1383 = float3(sqrt(max(1.0f - _S1381 * _S1381, 0.0f)), 0.0f, _S1381);
        float3 _S1384 = float3(sqrt(max(1.0f - nDotL_5 * nDotL_5, 0.0f)), 0.0f, nDotL_5);
        float3 l_0;
        float3 h_3;
        if((surface_13.anisotropy_2) > 0.0f)
        {
            alphas_3[int(0)] = lerp(_S1380, 1.0f, surface_13.anisotropy_2 * surface_13.anisotropy_2);
            float3 _S1385 = float3(dot(surface_13.anisotropyT_0, halfway_1), dot(surface_13.anisotropyB_0, halfway_1), nDotH_2);
            float3 _S1386 = float3(dot(surface_13.anisotropyT_0, toLight_18), dot(surface_13.anisotropyB_0, toLight_18), nDotL_5);
            specular_5 = float3(dot(surface_13.anisotropyT_0, view_39), dot(surface_13.anisotropyB_0, view_39), _S1381);
            l_0 = _S1386;
            h_3 = _S1385;
        }
        else
        {
            specular_5 = _S1383;
            l_0 = _S1384;
            h_3 = _S1382;
        }
        float _S1387 = OceanLobeSeen_0(alphas_3, specular_5);
        float _S1388 = OceanLobeSeen_0(max(alphas_3, (float2)sqrt(2.0f * gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].slopeVariance_0)), l_0);
        bool _S1389;
        if(_S1387 > 0.0f)
        {
            _S1389 = _S1388 > 0.0f;
        }
        else
        {
            _S1389 = false;
        }
        float both_2;
        if(_S1389)
        {
            both_2 = 1.0f / (1.0f / _S1387 + 1.0f / _S1388 - 1.0f);
        }
        else
        {
            both_2 = 0.0f;
        }
        specular_5 = fresnel_0 * OceanLobeDistribution_0(alphas_3, h_3) * both_2 / (4.0f * max(nDotL_5, 9.9999997473787516e-05f) * _S1381);
    }
    else
    {
        if((surface_13.anisotropy_2) > 0.0f)
        {
            float alphaT_3 = lerp(_S1380, 1.0f, surface_13.anisotropy_2 * surface_13.anisotropy_2);
            specular_5 = fresnel_0 * DistributionGgxAnisotropic_0(nDotH_2, dot(surface_13.anisotropyT_0, halfway_1), dot(surface_13.anisotropyB_0, halfway_1), alphaT_3, _S1380) * VisibilityGgxAnisotropic_0(nDotL_5, _S1381, dot(surface_13.anisotropyT_0, view_39), dot(surface_13.anisotropyB_0, view_39), dot(surface_13.anisotropyT_0, toLight_18), dot(surface_13.anisotropyB_0, toLight_18), alphaT_3, _S1380);
        }
        else
        {
            specular_5 = fresnel_0 * DistributionGgx_0(nDotH_2, _S1380) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S1381, _S1380);
        }
    }
    return diffuse_2 + specular_5 * SpecularEnergyCompensation_0(surface_13.f0_4, EnvironmentBrdfTerms_0(surface_13.roughness_10, _S1381));
}

float ShadowOccluder_0(float3 origin_15, float3 direction_28, float tmax_7, bool moving_4)
{
    BvhHit_0 _S1390 = BvhTraceScene_0(origin_15, direction_28, tmax_7, true, moving_4);
    float _S1391;
    if(BvhHitSomething_0(_S1390))
    {
        _S1391 = _S1390.t_0;
    }
    else
    {
        _S1391 = -1.0f;
    }
    return _S1391;
}

float3 LightWater_1(uint lightIndex_11, LightData_0 light_27, float3 position_40, float3 geometryNormal_14, inout float3 toLight_19, float3 shadow_6)
{
    float3 unfocused_5;
    float swing_5;
    float3 _S1392 = LightWater_0(lightIndex_11, light_27, position_40, geometryNormal_14, toLight_19, shadow_6, unfocused_5, swing_5);
    return _S1392;
}

bool EmitterCausticsTraced_0()
{
    return (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).causticPhotonCount_0) > 0U;
}

float3 EmitterCausticsAt_0(int2 pixel_5)
{
    if(!EmitterCausticsTraced_0())
    {
        return (float3)0.0f;
    }
    return gSetGlobalTextures_gTextures_0[108U].Load(int3(pixel_5, int(0))).xyz;
}

float3 TracedEmitterSeen_0(float3 position_41, float3 normal_31, out bool hidden_1)
{
    hidden_1 = false;
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    StructuredBuffer<ViewData_0 > _S1393 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1394 = gShadingViewId_0;
    float4 clip_14 = mul(_S1393[_S1394].viewProjection_1, float4(position_41, 1.0f));
    float _S1395 = clip_14.w;
    if(_S1395 <= 0.0f)
    {
        return (float3)-1.0f;
    }
    float2 _S1396 = _S1393[_S1394].viewport_0.zw;
    float2 _S1397 = _S1393[_S1394].viewport_0.xy;
    float2 at_28 = (clip_14.xy / _S1395 * 0.5f + 0.5f) * _S1396 + _S1397;
    bool _S1398;
    if(any(at_28 < _S1397))
    {
        _S1398 = true;
    }
    else
    {
        _S1398 = any(at_28 >= (_S1397 + _S1396));
    }
    if(_S1398)
    {
        return (float3)-1.0f;
    }
    int2 _S1399 = int2(at_28);
    uint current_0 = (data_0.frame_0) & 1U;
    int3 _S1400 = int3(_S1399, int(0));
    float2 seen_4 = gSetGlobalTextures_gTextures_0[71U + current_0].Load(_S1400).xy;
    float expected_1 = distance(_S1393[_S1394].eyePosition_0.xyz, position_41);
    float _S1401 = seen_4.x;
    if(_S1401 < 0.0f)
    {
        _S1398 = true;
    }
    else
    {
        _S1398 = (abs(_S1401 - expected_1)) > (0.0099999997764825821f * expected_1);
    }
    if(_S1398)
    {
        _S1398 = true;
    }
    else
    {
        _S1398 = (dot(EmitterUnpackNormal_0(seen_4.y), normal_31)) < 0.89999997615814209f;
    }
    hidden_1 = _S1398;
    if(_S1398)
    {
        return (float3)-1.0f;
    }
    float4 light_28 = gSetGlobalTextures_gTextures_0[47U + current_0].Load(_S1400);
    float3 _S1402;
    if((light_28.w) >= 0.0f)
    {
        _S1402 = light_28.xyz + EmitterCausticsAt_0(_S1399);
    }
    else
    {
        _S1402 = (float3)-1.0f;
    }
    return _S1402;
}

float GiClipWeight_0(GiClipView_0 clip_15, float3 position_42)
{
    uint lookupLevel_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0;
    bool _S1403;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0) != 0U)
    {
        _S1403 = (clip_15.level_1 + 1U) < lookupLevel_1;
    }
    else
    {
        _S1403 = false;
    }
    if(_S1403)
    {
        return 0.0f;
    }
    float3 _S1404 = clip_15.volumeOrigin_1.xyz;
    float _S1405 = clip_15.volumeOrigin_1.w;
    float3 coordinate_1 = (position_42 - _S1404) / _S1405;
    float3 _S1406 = float3(clip_15.volumeSize_1.xyz);
    float _S1407 = coordinate_1.x;
    float _S1408 = coordinate_1.y;
    float _S1409 = coordinate_1.z;
    float _S1410 = min(min(_S1407, _S1408), min(_S1409, min(min(_S1406.x - _S1407, _S1406.y - _S1408), _S1406.z - _S1409)));
    if((clip_15.clip_1 + 1U) >= (clip_15.clipCount_1))
    {
        return saturate(_S1410 / clip_15.probeSpacing_0);
    }
    GiClipView_0 last_2 = GiClipViewAt_0(clip_15.clipCount_1 - 1U);
    float3 lastLow_0 = (last_2.volumeOrigin_1.xyz - _S1404) / _S1405;
    vector<bool,3> _S1411 = lastLow_0 > -0.5f;
    vector<bool,3> _S1412 = (lastLow_0 + float3(last_2.volumeSize_1.xyz) * (last_2.volumeOrigin_1.w / _S1405)) < (_S1406 + clip_15.probeSpacing_0 - 0.5f);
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
        if(_S1411[axisIt_0])
        {
            clampedEdge_1 = min(clampedEdge_0, coordinate_1[axisIt_0]);
        }
        else
        {
            clampedEdge_1 = clampedEdge_0;
        }
        if(_S1412[axisIt_0])
        {
            clampedEdge_0 = min(clampedEdge_1, _S1406[axisIt_0] - coordinate_1[axisIt_0]);
        }
        else
        {
            clampedEdge_0 = clampedEdge_1;
        }
        axisIt_0 = axisIt_0 + 1U;
    }
    float width_6 = clip_15.fadeExtent_1.w;
    float3 beyond_1 = abs(position_42 - clip_15.fadeCenter_1.xyz) - (clip_15.fadeExtent_1.xyz - (clip_15.probeSpacing_0 * _S1405 + width_6));
    float fade_1 = 1.0f - smoothstep(0.0f, width_6, max(beyond_1.x, max(beyond_1.y, beyond_1.z)));
    if(_S1410 <= (clip_15.probeSpacing_0))
    {
        return 0.0f;
    }
    return min(fade_1, saturate((clampedEdge_0 - clip_15.probeSpacing_0) * _S1405 / width_6));
}

bool GiKeptInside_0(uint2 kept_11)
{
    return ((kept_11.y) & 16777215U) == 16777215U;
}

float3 TracedEmitterKeptIn_0(GiClipView_0 clip_16, bool moves_1, float3 position_43, float3 normal_32, float3 geometryNormal_15, out float weights_6)
{
    uint3 _S1413 = clip_16.volumeSize_1.xyz;
    float3 along_7 = abs(geometryNormal_15);
    float _S1414 = along_7.x;
    float _S1415 = along_7.y;
    bool _S1416;
    if(_S1414 >= _S1415)
    {
        _S1416 = _S1414 >= (along_7.z);
    }
    else
    {
        _S1416 = false;
    }
    int _S1417 = int(_S1416);
    if(_S1415 > _S1414)
    {
        _S1416 = _S1415 >= (along_7.z);
    }
    else
    {
        _S1416 = false;
    }
    int _S1418 = int(_S1416);
    float _S1419 = along_7.z;
    if(_S1419 > _S1414)
    {
        _S1416 = _S1419 > _S1415;
    }
    else
    {
        _S1416 = false;
    }
    int _S1420 = int(_S1416);
    int3 axis_1 = int3(_S1417, _S1418, _S1420);
    int3 _S1421 = axis_1 * sign(geometryNormal_15);
    int3 acrossA_0;
    if(_S1417 != int(0))
    {
        acrossA_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossA_0 = int3(int(1), int(0), int(0));
    }
    int3 acrossB_0;
    if(_S1420 != int(0))
    {
        acrossB_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossB_0 = int3(int(0), int(0), int(1));
    }
    float3 coordinate_2 = (position_43 - clip_16.volumeOrigin_1.xyz) / clip_16.volumeOrigin_1.w - geometryNormal_15 * 0.05000000074505806f;
    float3 tap_0 = coordinate_2 - 0.5f;
    float3 _S1422 = floor(tap_0);
    int3 _S1423 = int3(_S1422) * (int(1) - axis_1) + int3(floor(coordinate_2)) * axis_1;
    float3 _S1424 = tap_0 - _S1422;
    float _S1425 = dot(_S1424, float3(acrossA_0));
    float _S1426 = dot(_S1424, float3(acrossB_0));
    float3 _S1427 = (float3)0.0f;
    weights_6 = 0.0f;
    uint columnIt_0 = 0U;
    float3 light_29 = _S1427;
    for(;;)
    {
        if(columnIt_0 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S1428 = columnIt_0 & 1U;
        float _S1429;
        if(_S1428 != 0U)
        {
            _S1429 = _S1425;
        }
        else
        {
            _S1429 = 1.0f - _S1425;
        }
        float _S1430;
        if((columnIt_0 & 2U) != 0U)
        {
            _S1430 = _S1426;
        }
        else
        {
            _S1430 = 1.0f - _S1426;
        }
        float weight_1 = _S1429 * _S1430;
        float3 light_30;
        if(weight_1 <= 0.0f)
        {
            light_30 = light_29;
            columnIt_0 = columnIt_0 + 1U;
            light_29 = light_30;
            continue;
        }
        int3 _S1431 = _S1423 + acrossA_0 * int(_S1428) + acrossB_0 * int(columnIt_0 >> int(1));
        uint tryIt_0 = 0U;
        int3 at_29 = _S1431;
        for(;;)
        {
            if(tryIt_0 < 2U)
            {
            }
            else
            {
                light_30 = light_29;
                break;
            }
            if(any(at_29 < int(0)))
            {
                _S1416 = true;
            }
            else
            {
                _S1416 = any(at_29 >= int3(_S1413));
            }
            if(_S1416)
            {
                int3 at_30 = at_29 + _S1421;
                tryIt_0 = tryIt_0 + 1U;
                at_29 = at_30;
                continue;
            }
            uint index_7 = clip_16.voxelFirst_1 + GiVoxelIndex_0(uint3(at_29), _S1413);
            GiVoxel_0 voxel_9 = gSetModelInstances_gGiVoxels_0[index_7];
            bool _S1432;
            if(((gSetModelInstances_gGiVoxels_0[index_7].albedo_0) >> int(24)) == 0U)
            {
                _S1432 = true;
            }
            else
            {
                _S1432 = (dot(GiVoxelNormal_0(voxel_9.normal_0), geometryNormal_15)) < 0.5f;
            }
            if(_S1432)
            {
                int3 at_30 = at_29 + _S1421;
                tryIt_0 = tryIt_0 + 1U;
                at_29 = at_30;
                continue;
            }
            bool still_0;
            if(moves_1)
            {
                GiVoxel_0 kept_12 = gSetModelInstances_gGiStaticVoxels_0[index_7];
                if((gSetModelInstances_gGiStaticVoxels_0[index_7].albedo_0) == (voxel_9.albedo_0))
                {
                    still_0 = (kept_12.normal_0) == (voxel_9.normal_0);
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
            uint2 kept_13 = gSetModelInstances_gGiKept_0[index_7];
            bool _S1433;
            if(still_0)
            {
                _S1433 = !GiKeptInside_0(kept_13);
            }
            else
            {
                _S1433 = false;
            }
            if(_S1433)
            {
                float3 light_31 = light_29 + weight_1 * GiKeptIrradiance_0(kept_13, normal_32);
                weights_6 = weights_6 + weight_1;
                light_30 = light_31;
            }
            else
            {
                light_30 = light_29;
            }
            break;
        }
        columnIt_0 = columnIt_0 + 1U;
        light_29 = light_30;
    }
    if(weights_6 > 0.0f)
    {
        light_29 = light_29 / (weights_6 * 3.1415927410125732f);
    }
    else
    {
        light_29 = _S1427;
    }
    return light_29;
}

float3 TracedEmitterKept_0(float3 position_44, float3 normal_33, float3 geometryNormal_16, out bool found_2)
{
    found_2 = false;
    GiData_0 gi_12 = GiClip_0(0U);
    if((gi_12.enabled_1) == 0U)
    {
        return (float3)0.0f;
    }
    bool _S1434 = (gi_12.moving_0) != 0U;
    float3 _S1435 = (float3)0.0f;
    uint clipIt_3 = 0U;
    float remaining_0 = 1.0f;
    float3 light_32 = _S1435;
    float covered_0 = 0.0f;
    for(;;)
    {
        bool _S1436;
        if(clipIt_3 < (gi_12.clipCount_0))
        {
            _S1436 = remaining_0 > 0.0f;
        }
        else
        {
            _S1436 = false;
        }
        if(_S1436)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_17 = GiClipViewAt_0(clipIt_3);
        float weight_2 = GiClipWeight_0(clip_17, position_44);
        if(weight_2 <= 0.0f)
        {
            clipIt_3 = clipIt_3 + 1U;
            continue;
        }
        float share_10 = remaining_0 * weight_2;
        float remaining_1 = remaining_0 - share_10;
        float weights_7;
        float3 kept_14 = TracedEmitterKeptIn_0(clip_17, _S1434, position_44, normal_33, geometryNormal_16, weights_7);
        if(weights_7 <= 0.0f)
        {
            remaining_0 = remaining_1;
            clipIt_3 = clipIt_3 + 1U;
            continue;
        }
        float3 light_33 = light_32 + share_10 * kept_14;
        float covered_1 = covered_0 + share_10;
        remaining_0 = remaining_1;
        light_32 = light_33;
        covered_0 = covered_1;
        clipIt_3 = clipIt_3 + 1U;
    }
    bool _S1437 = covered_0 > 0.0f;
    found_2 = _S1437;
    if(_S1437)
    {
        light_32 = light_32 / covered_0;
    }
    else
    {
        light_32 = _S1435;
    }
    return light_32;
}

uint GiWorldBucket_0(float3 normal_34)
{
    if((dot(normal_34, normal_34)) < 0.5f)
    {
        return 6U;
    }
    float3 extent_1 = abs(normal_34);
    float _S1438 = extent_1.x;
    float _S1439 = extent_1.y;
    bool _S1440;
    if(_S1438 >= _S1439)
    {
        _S1440 = _S1438 >= (extent_1.z);
    }
    else
    {
        _S1440 = false;
    }
    uint axis_2;
    if(_S1440)
    {
        axis_2 = 0U;
    }
    else
    {
        if(_S1439 >= (extent_1.z))
        {
            axis_2 = 1U;
        }
        else
        {
            axis_2 = 2U;
        }
    }
    uint _S1441 = axis_2 * 2U;
    if((normal_34[axis_2]) < 0.0f)
    {
        axis_2 = 1U;
    }
    else
    {
        axis_2 = 0U;
    }
    return _S1441 + axis_2;
}

float3 ViewRay_1(uint _S1442, int _S1443, float2 _S1444)
{
    float4 nearPoint_2 = mul(gSetView_gViewData_0[_S1442][_S1443].inverseViewProjection_1, float4(_S1444, 1.0f, 1.0f));
    float4 farPoint_2 = mul(gSetView_gViewData_0[_S1442][_S1443].inverseViewProjection_1, float4(_S1444, 0.0f, 1.0f));
    return normalize(farPoint_2.xyz * nearPoint_2.w - nearPoint_2.xyz * farPoint_2.w);
}

int EmitterCausticCellLevel_0(float3 position_45, float3 normal_35)
{
    float3 toEye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz - position_45;
    float _S1445 = max(length(toEye_0), 1.00000000317107685e-30f);
    return clamp(int(round(log2(max(_S1445 * length(ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(0.0f, 0.0f)) - ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(2.0f / gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].viewport_0.z, 0.0f))) * 2.0f * rsqrt(max(abs(dot(normal_35, toEye_0 / _S1445)), 0.0625f)), 1.00000000317107685e-30f)))), int(-120), int(120));
}

uint GiWorldMix_0(uint h_4)
{
    uint _S1446 = (h_4 ^ (h_4 >> int(16))) * 2146121005U;
    uint _S1447 = (_S1446 ^ (_S1446 >> int(15))) * 2221713035U;
    return _S1447 ^ (_S1447 >> int(16));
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
    bool _S1448;
    made_0 = false;
    EmitterData_0 data_1 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint _S1449 = data_1.causticCellCount_0 - 1U;
    uint _S1450 = EmitterCausticCellHash_0(place_17, level_12, bucket_2);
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
        uint index_8 = (_S1450 + probeIt_0) & _S1449;
        uint keyWord_0 = EmitterCausticCellWord_0(index_8, 0U);
        uint found_3 = gSetModelInstances_gEmitterCausticCells_0[keyWord_0];
        if(gSetModelInstances_gEmitterCausticCells_0[keyWord_0] == key_0)
        {
            return index_8;
        }
        if(found_3 == 0U)
        {
            if(!insert_0)
            {
                return 4294967295U;
            }
            uint previous_0;
            InterlockedCompareExchange(gSetModelInstances_gEmitterCausticCells_0[keyWord_0], 0U, key_0, previous_0);
            bool _S1451 = previous_0 == 0U;
            made_0 = _S1451;
            if(_S1451)
            {
                _S1448 = true;
            }
            else
            {
                _S1448 = previous_0 == key_0;
            }
            if(_S1448)
            {
                return index_8;
            }
            probeIt_0 = probeIt_0 + 1U;
            continue;
        }
        uint stamp_0 = gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_8, 1U)];
        uint age_0 = data_1.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_8, 1U)];
        if(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_8, 1U)] != 0U)
        {
            _S1448 = age_0 > stalestAge_1;
        }
        else
        {
            _S1448 = false;
        }
        bool _S1452;
        if(_S1448)
        {
            _S1452 = age_0 > 64U;
        }
        else
        {
            _S1452 = false;
        }
        uint stalest_1;
        uint stalestStamp_1;
        if(_S1452)
        {
            stalestAge_0 = age_0;
            stalest_1 = index_8;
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
        _S1448 = true;
    }
    else
    {
        _S1448 = stalest_0 == 4294967295U;
    }
    if(_S1448)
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

float3 EmitterCausticLevelLight_0(float3 position_46, uint bucket_3, int level_13, bool touch_0, out float weights_8, out float photons_0)
{
    EmitterData_0 data_2 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    float side_0 = (exp2((float(level_13))));
    float3 at_31 = position_46 / side_0 + 0.38196602463722229f - 0.5f;
    int3 _S1453 = int3(floor(at_31));
    float3 _S1454 = at_31 - float3(_S1453);
    float3 _S1455 = (float3)0.0f;
    weights_8 = 0.0f;
    photons_0 = 0.0f;
    uint cornerIt_3 = 0U;
    float3 total_5 = _S1455;
    for(;;)
    {
        if(cornerIt_3 < 8U)
        {
        }
        else
        {
            break;
        }
        int _S1456 = int(cornerIt_3 & 1U);
        int _S1457 = int((cornerIt_3 >> 1U) & 1U);
        int _S1458 = int(cornerIt_3 >> 2U);
        bool made_1;
        uint cell_6 = EmitterCausticCellFind_0(_S1453 + int3(_S1456, _S1457, _S1458), level_13, bucket_3, false, made_1);
        if(cell_6 == 4294967295U)
        {
            cornerIt_3 = cornerIt_3 + 1U;
            continue;
        }
        uint age_1 = data_2.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 2U)];
        float area_0 = asfloat(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 7U)]);
        bool _S1459;
        if(age_1 == 0U)
        {
            _S1459 = true;
        }
        else
        {
            _S1459 = !(area_0 > 0.0f);
        }
        if(_S1459)
        {
            cornerIt_3 = cornerIt_3 + 1U;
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
        float count_6 = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 3U)]);
        float _S1460;
        if(_S1456 != int(0))
        {
            _S1460 = _S1454.x;
        }
        else
        {
            _S1460 = 1.0f - _S1454.x;
        }
        float _S1461;
        if(_S1457 != int(0))
        {
            _S1461 = _S1454.y;
        }
        else
        {
            _S1461 = 1.0f - _S1454.y;
        }
        float _S1462 = _S1460 * _S1461;
        float _S1463;
        if(_S1458 != int(0))
        {
            _S1463 = _S1454.z;
        }
        else
        {
            _S1463 = 1.0f - _S1454.z;
        }
        float _S1464 = float(age_1);
        float w_1 = _S1462 * _S1463 * saturate(max(_S1464 / 32.0f, count_6 / 16.0f));
        float3 sums_0 = _S1455;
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
        float3 total_6 = total_5 + sums_0 * (w_1 * side_0 * side_0 / (area_0 * _S1464));
        weights_8 = weights_8 + w_1;
        photons_0 = photons_0 + w_1 * count_6;
        total_5 = total_6;
        cornerIt_3 = cornerIt_3 + 1U;
    }
    if(weights_8 < 9.9999997473787516e-05f)
    {
        weights_8 = 0.0f;
        photons_0 = 0.0f;
        return _S1455;
    }
    photons_0 = photons_0 / weights_8;
    return total_5 / (weights_8 * max(data_2.causticUnit_0, 1.00000000317107685e-30f));
}

float3 EmitterCausticCellLight_0(float3 position_47, float3 normal_36, bool touch_1, int finest_0)
{
    uint _S1465 = GiWorldBucket_0(normal_36);
    int _S1466 = EmitterCausticCellLevel_0(position_47, normal_36);
    float3 _S1467 = (float3)0.0f;
    bool any_1 = false;
    float3 light_34 = _S1467;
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
        float3 here_0 = EmitterCausticLevelLight_0(position_47, _S1465, _S1466 + levelIt_0, touch_1, weights_9, photons_1);
        if(weights_9 <= 0.0f)
        {
            int missed_1 = missed_0 + int(1);
            bool _S1468;
            if(missed_1 >= int(2))
            {
                _S1468 = !any_1;
            }
            else
            {
                _S1468 = false;
            }
            if(_S1468)
            {
                break;
            }
            missed_0 = missed_1;
            levelIt_0 = levelIt_0 - int(1);
            continue;
        }
        float3 _S1469;
        if(any_1)
        {
            _S1469 = lerp(light_34, here_0, (float3)saturate((photons_1 - 8.0f) / 40.0f));
        }
        else
        {
            _S1469 = here_0;
        }
        any_1 = true;
        light_34 = _S1469;
        levelIt_0 = levelIt_0 - int(1);
    }
    return light_34;
}

struct EmitterReservoir_0
{
    uint triangle_0;
    float2 barycentrics_3;
    float target_0;
    float weight_3;
    float count_7;
    uint age_2;
};

EmitterReservoir_0 EmitterEmpty_0()
{
    EmitterReservoir_0 reservoir_0;
    reservoir_0.triangle_0 = 4294967295U;
    reservoir_0.barycentrics_3 = (float2)0.0f;
    reservoir_0.target_0 = 0.0f;
    reservoir_0.weight_3 = 0.0f;
    reservoir_0.count_7 = 0.0f;
    reservoir_0.age_2 = 0U;
    return reservoir_0;
}

float EmitterCosineLess_0(float sinA_0, float cosA_0, float sinB_0, float cosB_0)
{
    float _S1470;
    if(cosA_0 > cosB_0)
    {
        _S1470 = 1.0f;
    }
    else
    {
        _S1470 = cosA_0 * cosB_0 + sinA_0 * sinB_0;
    }
    return _S1470;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{
    float _S1471;
    if(cosA_1 > cosB_1)
    {
        _S1471 = 0.0f;
    }
    else
    {
        _S1471 = sinA_1 * cosB_1 - cosA_1 * sinB_1;
    }
    return _S1471;
}

float EmitterImportance_0(EmitterNode_0 node_0, float3 position_48, float3 normal_37)
{
    float3 _S1472 = node_0.low_0.xyz;
    float3 _S1473 = node_0.high_0.xyz;
    float3 offset_5 = position_48 - (_S1472 + _S1473) * 0.5f;
    float distance2_0 = dot(offset_5, offset_5);
    float3 extent_2 = (_S1473 - _S1472) * 0.5f;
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
    float cosIncident_0 = - dot(normal_37, toSurface_0);
    float sinIncident_0 = sqrt(max(1.0f - cosIncident_0 * cosIncident_0, 0.0f));
    float cosReceived_0;
    if((dot(normal_37, normal_37)) > 0.5f)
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

uint EmitterPickBy_0(inout EmitterRandom_0 random_4, bool one_0, float number_0, float3 position_49, float3 normal_38, out float probability_0)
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
        uint _S1474 = node_1 + 1U;
        float first_6 = EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1474), position_49, normal_38);
        float _S1475 = first_6 + EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_0), position_49, normal_38);
        if(!(_S1475 > 0.0f))
        {
            break;
        }
        float share_11 = first_6 / _S1475;
        float u_7;
        if(!one_0)
        {
            float _S1476 = EmitterRandom_Next_0(random_4);
            u_7 = _S1476;
        }
        else
        {
            u_7 = u_6;
        }
        float u_8;
        if(u_7 < share_11)
        {
            probability_0 = probability_0 * share_11;
            u_8 = u_7 / share_11;
            node_1 = _S1474;
        }
        else
        {
            float _S1477 = 1.0f - share_11;
            probability_0 = probability_0 * _S1477;
            u_8 = (u_7 - share_11) / _S1477;
            node_1 = second_0;
        }
        float _S1478 = min(u_8, 0.99999994039535522f);
        uint _S1479 = depthIt_0 + 1U;
        u_6 = _S1478;
        depthIt_0 = _S1479;
    }
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_5, float3 position_50, float3 normal_39, out float probability_1)
{
    uint _S1480 = EmitterPickBy_0(random_5, false, 0.0f, position_50, normal_39, probability_1);
    return _S1480;
}

float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_6)
{
    float _S1481 = EmitterRandom_Next_0(random_6);
    float _S1482 = EmitterRandom_Next_0(random_6);
    float2 u_9 = float2(_S1481, _S1482);
    float2 _S1483;
    if((_S1481 + _S1482) > 1.0f)
    {
        _S1483 = 1.0f - u_9;
    }
    else
    {
        _S1483 = u_9;
    }
    return _S1483;
}

struct EmitterPoint_0
{
    float3 position_51;
    float3 normal_40;
    float3 emission_4;
    float area_1;
    bool doubleSided_0;
};

EmitterPoint_0 EmitterPointAt_0(uint triangle_1, float2 barycentrics_4)
{
    EmitterTriangle_0 emitter_0 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_1);
    EmitterPoint_0 point_4;
    float3 _S1484 = emitter_0.edge1_0.xyz;
    float3 _S1485 = emitter_0.edge2_0.xyz;
    point_4.position_51 = emitter_0.corner_0.xyz + _S1484 * barycentrics_4.x + _S1485 * barycentrics_4.y;
    float3 across_10 = cross(_S1484, _S1485);
    float _S1486 = max(length(across_10), 1.00000000317107685e-30f);
    point_4.normal_40 = across_10 / _S1486;
    point_4.area_1 = 0.5f * _S1486;
    uint flags_6 = asuint(emitter_0.edge2_0.w);
    point_4.doubleSided_0 = (flags_6 & 1U) != 0U;
    uint _S1487 = asuint(emitter_0.corner_0.w);
    float3 _S1488 = gSetMaterial_gMaterialData_0[_S1487].emissive_0.xyz;
    point_4.emission_4 = _S1488;
    bool _S1489;
    if(any(_S1488 > 0.0f))
    {
        _S1489 = ((gSetMaterial_gMaterialData_0[_S1487].flags_0) & 8U) != 0U;
    }
    else
    {
        _S1489 = false;
    }
    if(_S1489)
    {
        uint first_7 = asuint(emitter_0.edge1_0.w);
        float2 weights_10;
        if((flags_6 & 2U) != 0U)
        {
            weights_10 = barycentrics_4.yx;
        }
        else
        {
            weights_10 = barycentrics_4;
        }
        float _S1490 = weights_10.x;
        float _S1491 = weights_10.y;
        TextureView_0 view_40 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S1487].emissiveView_0);
        float4 _S1492 = SampleViewLevel_0(view_40, ViewTexCoord_0(view_40, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_7)).texCoord01_0 * (1.0f - _S1490 - _S1491) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_7 + 1U)).texCoord01_0 * _S1490 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_7 + 2U)).texCoord01_0 * _S1491), 3.0f);
        point_4.emission_4 = point_4.emission_4 * EmissiveTexel_0(_S1492.xyz);
    }
    return point_4;
}

float EmitterGeometry_0(float3 position_52, float3 normal_41, EmitterPoint_0 point_5, float nearest2_0, out float3 toPoint_0, out float distance_9)
{
    float3 offset_6 = point_5.position_51 - position_52;
    float distance2_1 = dot(offset_6, offset_6);
    float _S1493 = sqrt(distance2_1);
    distance_9 = _S1493;
    toPoint_0 = offset_6 / max(_S1493, 1.00000000317107685e-30f);
    float cosine_13;
    if((dot(normal_41, normal_41)) > 0.5f)
    {
        cosine_13 = dot(normal_41, toPoint_0);
    }
    else
    {
        cosine_13 = 1.0f;
    }
    float emitted_0 = - dot(point_5.normal_40, toPoint_0);
    float emitted_1;
    if(point_5.doubleSided_0)
    {
        emitted_1 = abs(emitted_0);
    }
    else
    {
        emitted_1 = emitted_0;
    }
    return max(cosine_13, 0.0f) * max(emitted_1, 0.0f) / max(distance2_1, nearest2_0);
}

float EmitterTarget_0(float3 position_53, float3 normal_42, EmitterPoint_0 point_6, float nearest2_1)
{
    float3 toPoint_1;
    float distance_10;
    return Luminance_0(point_6.emission_4) * EmitterGeometry_0(position_53, normal_42, point_6, nearest2_1, toPoint_1, distance_10);
}

bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_1, float2 at_32, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_7)
{
    this_1.weight_3 = this_1.weight_3 + candidateWeight_0;
    bool _S1494;
    if(candidateWeight_0 > 0.0f)
    {
        float _S1495 = EmitterRandom_Next_0(random_7);
        _S1494 = (_S1495 * this_1.weight_3) < candidateWeight_0;
    }
    else
    {
        _S1494 = false;
    }
    if(!_S1494)
    {
        return false;
    }
    this_1.triangle_0 = candidate_1;
    this_1.barycentrics_3 = at_32;
    this_1.target_0 = candidateTarget_0;
    this_1.age_2 = 0U;
    return true;
}

void EmitterReservoir_Finish_0(inout EmitterReservoir_0 this_2)
{
    bool _S1496;
    if((this_2.triangle_0) != 4294967295U)
    {
        _S1496 = (this_2.target_0) > 0.0f;
    }
    else
    {
        _S1496 = false;
    }
    if(_S1496)
    {
        _S1496 = (this_2.count_7) > 0.0f;
    }
    else
    {
        _S1496 = false;
    }
    float _S1497;
    if(_S1496)
    {
        _S1497 = this_2.weight_3 / (this_2.count_7 * this_2.target_0);
    }
    else
    {
        _S1497 = 0.0f;
    }
    this_2.weight_3 = _S1497;
    if(_S1497 <= 0.0f)
    {
        this_2.triangle_0 = 4294967295U;
    }
    return;
}

EmitterReservoir_0 EmitterCandidates_0(float3 position_54, float3 normal_43, uint count_8, float nearest2_2, inout EmitterRandom_0 random_8)
{
    EmitterReservoir_0 reservoir_1 = EmitterEmpty_0();
    uint candidateIt_1 = 0U;
    for(;;)
    {
        if(candidateIt_1 < count_8)
        {
        }
        else
        {
            break;
        }
        float probability_2;
        uint triangle_2 = EmitterPick_0(random_8, position_54, normal_43, probability_2);
        float2 barycentrics_5 = EmitterBarycentrics_0(random_8);
        if(triangle_2 == 4294967295U)
        {
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        EmitterPoint_0 point_7 = EmitterPointAt_0(triangle_2, barycentrics_5);
        float target_1 = EmitterTarget_0(position_54, normal_43, point_7, nearest2_2);
        bool _S1498 = EmitterReservoir_Add_0(reservoir_1, triangle_2, barycentrics_5, target_1, target_1 * point_7.area_1 / max(probability_2, 1.00000000317107685e-30f), random_8);
        candidateIt_1 = candidateIt_1 + 1U;
    }
    reservoir_1.count_7 = float(count_8);
    EmitterReservoir_Finish_0(reservoir_1);
    return reservoir_1;
}

struct EmitterGlassWalk_0
{
    bool first_8;
    bool inside_2;
    float3 farNormal_0;
    bool farFlat_0;
    float thickness_5;
};

EmitterGlassWalk_0 EmitterGlassWalkStart_0()
{
    EmitterGlassWalk_0 walk_2;
    walk_2.first_8 = true;
    walk_2.inside_2 = false;
    walk_2.farNormal_0 = (float3)0.0f;
    walk_2.farFlat_0 = false;
    walk_2.thickness_5 = 0.0f;
    return walk_2;
}

BvhHit_0 BvhTraceGlass_0(float3 origin_16, float3 direction_29, float tmax_8)
{
    BvhHit_0 _S1499 = BvhTraceInstances_3(origin_16, direction_29, tmax_8, false, 4U);
    return _S1499;
}

float3 GlassNormalAt_0(BvhHit_0 glass_4, uint frameIndex_14, out bool flat_1, out float radius_6)
{
    float3 _S1500 = float3(1.0f - glass_4.barycentrics_0.x - glass_4.barycentrics_0.y, glass_4.barycentrics_0);
    float3 _S1501 = (float3)0.0f;
    float3  normals_2[int(3)];
    float3  positions_3[int(3)];
    uint cornerIt_4 = 0U;
    float3 vertexNormal_3 = _S1501;
    for(;;)
    {
        if(cornerIt_4 < 3U)
        {
        }
        else
        {
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_3 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_4.firstIndex_0 + cornerIt_4));
        normals_2[cornerIt_4] = corner_3.normal_1;
        positions_3[cornerIt_4] = corner_3.position_0;
        float3 vertexNormal_4 = vertexNormal_3 + corner_3.normal_1 * _S1500[cornerIt_4];
        cornerIt_4 = cornerIt_4 + 1U;
        vertexNormal_3 = vertexNormal_4;
    }
    bool _S1502 = GlassFlat_0(normals_2, positions_3, radius_6);
    bool _S1503;
    if(_S1502)
    {
        _S1503 = true;
    }
    else
    {
        _S1503 = (glass_4.normalInstance_0) == 4294967295U;
    }
    flat_1 = _S1503;
    if(_S1503)
    {
        radius_6 = 1.00000001504746622e+30f;
    }
    else
    {
        radius_6 = radius_6 * GlassPlacedScale_0(glass_4, frameIndex_14);
    }
    return GlassPlacedNormal_0(vertexNormal_3, glass_4, frameIndex_14);
}

bool EmitterGlassWalkStep_0(inout EmitterGlassWalk_0 walk_3, BvhHit_0 hit_11, float step_1, uint frameIndex_15)
{
    walk_3.thickness_5 = walk_3.thickness_5 + step_1;
    if(!TransmissionSolid_0(gSetMaterial_gMaterialData_0[(hit_11.flags_3) >> 8U].transmission_0.y))
    {
        return false;
    }
    bool flat_2;
    float radius_7;
    float3 normal_44 = GlassNormalAt_0(hit_11, frameIndex_15, flat_2, radius_7);
    if(hit_11.frontFace_0)
    {
        if(walk_3.inside_2)
        {
            return true;
        }
        walk_3.inside_2 = true;
        walk_3.farNormal_0 = normal_44;
        walk_3.farFlat_0 = flat_2;
        walk_3.thickness_5 = 0.0f;
    }
    else
    {
        bool slab_1;
        if(walk_3.inside_2)
        {
            if((dot(walk_3.farNormal_0, normal_44)) >= 0.99939084053039551f)
            {
                if(flat_2)
                {
                    slab_1 = true;
                }
                else
                {
                    slab_1 = (walk_3.thickness_5) <= (0.25f * radius_7);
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
                    slab_1 = walk_3.farFlat_0;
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
            walk_3.inside_2 = false;
        }
        else
        {
            if(walk_3.first_8)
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
    walk_3.first_8 = false;
    return false;
}

bool EmitterGatheredByGlass_0(float3 origin_17, float3 direction_30, float tmax_9)
{
    if(!EmitterCausticsTraced_0())
    {
        return false;
    }
    uint _S1504 = gPushConstants_0.frameIndex_0;
    EmitterGlassWalk_0 walk_4 = EmitterGlassWalkStart_0();
    uint surfaceIt_0 = 0U;
    float3 from_7 = origin_17;
    float left_4 = tmax_9;
    for(;;)
    {
        if(surfaceIt_0 < (GlassSurfaceCount_0()))
        {
        }
        else
        {
            break;
        }
        BvhHit_0 hit_12 = BvhTraceGlass_0(from_7, direction_30, left_4);
        if(!BvhHitSomething_0(hit_12))
        {
            break;
        }
        float step_2 = hit_12.t_0 + GlassRounding_0(from_7 + direction_30 * hit_12.t_0, from_7);
        bool _S1505 = EmitterGlassWalkStep_0(walk_4, hit_12, step_2, _S1504);
        if(_S1505)
        {
            return true;
        }
        float3 from_8 = from_7 + direction_30 * step_2;
        float left_5 = left_4 - step_2;
        if(left_5 <= 0.0f)
        {
            break;
        }
        surfaceIt_0 = surfaceIt_0 + 1U;
        from_7 = from_8;
        left_4 = left_5;
    }
    return false;
}

float3 EmitterShade_0(EmitterReservoir_0 reservoir_2, float3 position_55, float3 normal_45, float bias_0, float nearest2_3, bool moving_5, bool trace_1, bool glass_5, out bool visible_3, out bool throughGlass_0)
{
    visible_3 = false;
    throughGlass_0 = false;
    if((reservoir_2.triangle_0) == 4294967295U)
    {
        return (float3)0.0f;
    }
    EmitterPoint_0 point_8 = EmitterPointAt_0(reservoir_2.triangle_0, reservoir_2.barycentrics_3);
    float3 toPoint_2;
    float distance_11;
    float geometry_6 = EmitterGeometry_0(position_55, normal_45, point_8, nearest2_3, toPoint_2, distance_11);
    if(geometry_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 origin_18 = position_55 + normal_45 * bias_0;
    float3 direction_31 = point_8.position_51 - origin_18;
    float span_0 = sqrt(dot(direction_31, direction_31));
    bool _S1506;
    if(trace_1)
    {
        float _S1507 = ShadowOccluder_0(origin_18, direction_31 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, moving_5);
        _S1506 = _S1507 >= 0.0f;
    }
    else
    {
        _S1506 = false;
    }
    if(_S1506)
    {
        return (float3)0.0f;
    }
    if(trace_1)
    {
        _S1506 = glass_5;
    }
    else
    {
        _S1506 = false;
    }
    if(_S1506)
    {
        bool _S1508 = EmitterGatheredByGlass_0(origin_18, direction_31 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f);
        _S1506 = _S1508;
    }
    else
    {
        _S1506 = false;
    }
    throughGlass_0 = _S1506;
    visible_3 = true;
    return point_8.emission_4 * geometry_6 * reservoir_2.weight_3;
}

float3 TracedEmitterHidden_0(float3 position_56, float3 normal_46, float3 geometryNormal_17, float push_1, float nearest2_4, float3 kept_15, bool found_4)
{
    float3 light_35 = EmitterCausticCellLight_0(position_56, geometryNormal_17, false, int(1));
    EmitterRandom_0 random_9 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(40503U, 31161U), gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0);
    EmitterReservoir_0 reservoir_3 = EmitterCandidates_0(position_56, normal_46, 2U, nearest2_4, random_9);
    if((reservoir_3.triangle_0) == 4294967295U)
    {
        float3 _S1509;
        if(found_4)
        {
            _S1509 = kept_15;
        }
        else
        {
            _S1509 = (float3)0.0f;
        }
        return light_35 + _S1509;
    }
    float3 origin_19 = position_56 + normal_46 * push_1;
    EmitterPoint_0 _S1510 = EmitterPointAt_0(reservoir_3.triangle_0, reservoir_3.barycentrics_3);
    float3 direction_32 = _S1510.position_51 - origin_19;
    float span_1 = sqrt(dot(direction_32, direction_32));
    bool _S1511 = EmitterGatheredByGlass_0(origin_19, direction_32 / max(span_1, 1.00000000317107685e-30f), span_1 * 0.99900001287460327f);
    if(_S1511)
    {
        return light_35;
    }
    if(found_4)
    {
        return light_35 + kept_15;
    }
    bool visible_4;
    bool throughGlass_1;
    float3 _S1512 = EmitterShade_0(reservoir_3, position_56, normal_46, push_1, nearest2_4, true, true, false, visible_4, throughGlass_1);
    return light_35 + _S1512 / 3.1415927410125732f;
}

bool PathSamples_0()
{
    return !Skipped_0(512U);
}

float3 TracedHitRadiance_0(float3 direction_33, BvhHit_0 hit_13, float3 position_57, float coneWidth_1, out TracedIndirectRequest_0 indirect_0)
{
    float3 radiance_9;
    indirect_0 = TracedIndirectNone_0();
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    uint _S1513 = (hit_13.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S1514 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1515 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1516 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 2U));
    float _S1517 = hit_13.barycentrics_0.x;
    float _S1518 = hit_13.barycentrics_0.y;
    float _S1519 = 1.0f - _S1517 - _S1518;
    float3 weights_11 = float3(_S1519, _S1517, _S1518);
    float4  texCoords_3[int(3)] = { _S1514.texCoord01_0, _S1515.texCoord01_0, _S1516.texCoord01_0 };
    float3  positions_4[int(3)];
    positions_4[int(0)] = _S1514.position_0;
    positions_4[int(1)] = _S1515.position_0;
    positions_4[int(2)] = _S1516.position_0;
    uint lightIt_3;
    float3 normal_47;
    if((hit_13.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_8 = gSetModelInstances_gModelInstances_0[frameIndex_16].Load(hit_13.modelInstance_0);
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
        float3 interpolated_1 = _S1514.normal_1 * _S1519 + _S1515.normal_1 * _S1517 + _S1516.normal_1 * _S1518;
        if((dot(interpolated_1, interpolated_1)) > 9.99999993922529029e-09f)
        {
            float3 placed_1 = normalize(mul(instance_8.inverseTransposeModelTransform_0, float4(interpolated_1, 0.0f)).xyz);
            if((dot(placed_1, hit_13.normal_2)) < 0.0f)
            {
                normal_47 = - placed_1;
            }
            else
            {
                normal_47 = placed_1;
            }
        }
        else
        {
            normal_47 = hit_13.normal_2;
        }
    }
    else
    {
        normal_47 = hit_13.normal_2;
    }
    float worldArea_3 = length(cross(positions_4[int(1)] - positions_4[int(0)], positions_4[int(2)] - positions_4[int(0)])) * 0.5f;
    float4 color_16 = (_S1514.color_1 * _S1519 + _S1515.color_1 * _S1517 + _S1516.color_1 * _S1518) * gSetMaterial_gMaterialData_0[_S1513].color_0;
    uint _S1520 = gSetMaterial_gMaterialData_0[_S1513].flags_0;
    float4 color_17;
    if(((gSetMaterial_gMaterialData_0[_S1513].flags_0) & 1U) != 0U)
    {
        float4 _S1521 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1513].baseColorView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        color_17 = color_16 * _S1521;
    }
    else
    {
        color_17 = color_16;
    }
    float3 emission_5 = gSetMaterial_gMaterialData_0[_S1513].emissive_0.xyz;
    bool _S1522;
    if(any(emission_5 > 0.0f))
    {
        _S1522 = (_S1520 & 8U) != 0U;
    }
    else
    {
        _S1522 = false;
    }
    float3 emission_6;
    if(_S1522)
    {
        float4 _S1523 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1513].emissiveView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        emission_6 = emission_5 * EmissiveTexel_0(_S1523.xyz);
    }
    else
    {
        emission_6 = emission_5;
    }
    if((_S1520 & 64U) != 0U)
    {
        return color_17.xyz;
    }
    Surface_0 surface_14;
    surface_14.occlusion_1 = 1.0f;
    surface_14.normal_17 = normal_47;
    surface_14.geometryNormal_7 = hit_13.normal_2;
    surface_14.clearcoat_1 = 0.0f;
    surface_14.clearcoatRoughness_0 = 0.0f;
    surface_14.clearcoatNormal_0 = normal_47;
    float3 _S1524 = (float3)0.0f;
    surface_14.sheenColor_0 = _S1524;
    surface_14.sheenRoughness_0 = 0.0f;
    surface_14.transmitted_0 = _S1524;
    surface_14.anisotropy_2 = 0.0f;
    surface_14.anisotropyT_0 = _S1524;
    surface_14.anisotropyB_0 = _S1524;
    surface_14.iridescence_1 = 0.0f;
    surface_14.iridescenceFresnel_0 = _S1524;
    surface_14.diffuseTransmission_1 = 0.0f;
    surface_14.diffuseTransmissionColor_0 = _S1524;
    surface_14.retroreflection_1 = 0.0f;
    surface_14.sea_0 = 0.0f;
    surface_14.seaUp_0 = float3(0.0f, 1.0f, 0.0f);
    surface_14.seaPlace_0 = (float2)0.0f;
    surface_14.seaWide_0 = 0.0f;
    surface_14.seaFoam_0 = 0.0f;
    float4 _S1525 = gSetMaterial_gMaterialData_0[_S1513].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[_S1513].specularColor_0.xyz, 1.0f);
    float side_1;
    float reach_4;
    if((_S1520 & 512U) != 0U)
    {
        surface_14.f0_4 = specularColor_2.xyz;
        surface_14.f90_3 = 1.0f;
        surface_14.diffuseColor_0 = color_17.xyz;
        surface_14.roughness_10 = 1.0f - saturate(gSetMaterial_gMaterialData_0[_S1513].roughness_0);
    }
    else
    {
        float metallic_6 = gSetMaterial_gMaterialData_0[_S1513].metallic_0;
        float roughness_24 = gSetMaterial_gMaterialData_0[_S1513].roughness_0;
        if((_S1520 & 32U) != 0U)
        {
            float4 _S1526 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1513].metallicRoughnessView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
            float2 sample_4 = _S1526.xy;
            float roughness_25 = roughness_24 * sample_4.x;
            side_1 = metallic_6 * sample_4.y;
            reach_4 = roughness_25;
        }
        else
        {
            side_1 = metallic_6;
            reach_4 = roughness_24;
        }
        float3 _S1527 = color_17.xyz;
        float3 _S1528 = (float3)side_1;
        surface_14.f0_4 = lerp(DielectricFresnel0_0(_S1525.w, SurroundingIor_0(position_57), specularColor_2.xyz, gSetMaterial_gMaterialData_0[_S1513].specular_0), _S1527, _S1528);
        surface_14.f90_3 = lerp(gSetMaterial_gMaterialData_0[_S1513].specular_0, 1.0f, side_1);
        surface_14.diffuseColor_0 = lerp(_S1527, _S1524, _S1528);
        surface_14.roughness_10 = reach_4;
    }
    float3 view_41 = - direction_33;
    float3 specularShare_0 = EnvironmentBrdf_0(surface_14.f0_4, surface_14.f90_3, surface_14.roughness_10, max(dot(normal_47, view_41), 9.9999997473787516e-05f));
    SurfaceUnderSpecular_0(surface_14, specularShare_0);
    gTracedHitEmission_0 = emission_6;
    gTracedHitPoint_0 = position_57;
    if(any(emission_6 > 0.0f))
    {
        _S1522 = EmittersLight_0();
    }
    else
    {
        _S1522 = false;
    }
    gTracedHitEmitter_0 = _S1522;
    bool cells_4;
    uint2 _S1529 = TracedLightRange_0(position_57, cells_4);
    bool _S1530 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    float _S1531 = max(1.5f * coneWidth_1, 9.9999997473787516e-05f * hit_13.t_0);
    lightIt_3 = 0U;
    float3 radiance_10 = emission_6;
    for(;;)
    {
        if(lightIt_3 < (_S1529.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_12;
        if(cells_4)
        {
            lightIndex_12 = gSetModelInstances_gGiLightIndices_0[frameIndex_16].Load(_S1529.x + lightIt_3);
        }
        else
        {
            lightIndex_12 = lightIt_3;
        }
        LightData_0 light_36 = gSetModelInstances_gLights_0.Load(lightIndex_12);
        float3 toMirror_2;
        float3 mirrored_2 = LightMirror_1(lightIndex_12, light_36, position_57, hit_13.normal_2, toMirror_2);
        float mirrorNDotL_0 = dot(normal_47, toMirror_2);
        if(any(mirrored_2 > 0.0f))
        {
            _S1522 = mirrorNDotL_0 > 0.0f;
        }
        else
        {
            _S1522 = false;
        }
        if(_S1522)
        {
            radiance_9 = radiance_10 + BaseLobe_0(surface_14, view_41, toMirror_2, mirrorNDotL_0) * mirrorNDotL_0 * light_36.intensity_0.xyz * mirrored_2;
        }
        else
        {
            radiance_9 = radiance_10;
        }
        float3 toLight_20;
        float falloff_2 = LightFalloff_0(light_36, position_57, toLight_20);
        float nDotL_6 = dot(normal_47, toLight_20);
        bool _S1532;
        if(falloff_2 <= 0.0f)
        {
            _S1532 = true;
        }
        else
        {
            _S1532 = nDotL_6 <= 0.0f;
        }
        if(_S1532)
        {
            radiance_10 = radiance_9;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 _S1533 = (float3)1.0f;
        float3 through_9;
        if((LightWaterHeld_0(lightIndex_12, light_36, position_57)) < 1.0f)
        {
            if((dot(hit_13.normal_2, toLight_20)) >= 0.0f)
            {
                side_1 = 1.0f;
            }
            else
            {
                side_1 = -1.0f;
            }
            if((light_36.type_0) == 0U)
            {
                reach_4 = 1.00000001504746622e+30f;
            }
            else
            {
                reach_4 = distance(light_36.positionRange_0.xyz, position_57) - _S1531;
            }
            float _S1534 = ShadowOccluder_0(position_57 + hit_13.normal_2 * side_1 * _S1531, toLight_20, reach_4, true);
            if(_S1534 >= 0.0f)
            {
                through_9 = _S1524;
            }
            else
            {
                through_9 = _S1533;
            }
            ShadowMapPlace_0 place_18;
            bool _S1535;
            if(any(through_9 > 0.0f))
            {
                _S1535 = _S1530;
            }
            else
            {
                _S1535 = false;
            }
            bool _S1536;
            if(_S1535)
            {
                uint _S1537 = PlaceInShadowMap_0(lightIndex_12, light_36, position_57, hit_13.normal_2, toLight_20, place_18);
                _S1536 = _S1537 == 0U;
            }
            else
            {
                _S1536 = false;
            }
            float3 through_10;
            if(_S1536)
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
            through_9 = _S1533;
        }
        float3 through_11 = LightWater_1(lightIndex_12, light_36, position_57, hit_13.normal_2, toLight_20, through_9);
        if(all(through_11 <= 0.0f))
        {
            radiance_10 = radiance_9;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float nDotL_7 = dot(normal_47, toLight_20);
        if(nDotL_7 <= 0.0f)
        {
            radiance_10 = radiance_9;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        radiance_10 = radiance_9 + BaseLobe_0(surface_14, view_41, toLight_20, nDotL_7) * nDotL_7 * light_36.intensity_0.xyz * falloff_2 * through_11;
        lightIt_3 = lightIt_3 + 1U;
    }
    if(EmittersLight_0())
    {
        if(any((surface_14.diffuseColor_0) > 0.0f))
        {
            bool hidden_2;
            float3 seen_5 = TracedEmitterSeen_0(position_57, normal_47, hidden_2);
            if((seen_5.x) < 0.0f)
            {
                bool kept_16;
                float3 seen_6 = TracedEmitterKept_0(position_57, normal_47, hit_13.normal_2, kept_16);
                if(hidden_2)
                {
                    _S1522 = EmitterCausticsTraced_0();
                }
                else
                {
                    _S1522 = false;
                }
                if(_S1522)
                {
                    float _S1538 = max(coneWidth_1, _S1531);
                    float3 _S1539 = TracedEmitterHidden_0(position_57, normal_47, hit_13.normal_2, _S1531, _S1538 * _S1538, seen_6, kept_16);
                    radiance_9 = _S1539;
                }
                else
                {
                    radiance_9 = seen_6;
                }
            }
            else
            {
                radiance_9 = seen_5;
            }
            radiance_10 = radiance_10 + surface_14.diffuseColor_0 * radiance_9;
        }
        if(!PathSamples_0())
        {
            _S1522 = (Luminance_0(specularShare_0)) >= 0.10000000149011612f;
        }
        else
        {
            _S1522 = false;
        }
        if(_S1522)
        {
            EmitterRandom_0 random_10 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(9541U, 62609U), gSetModelInstances_gEmitterData_0[frameIndex_16].Load(int(0)).frame_0);
            float _S1540 = max(coneWidth_1, _S1531);
            float _S1541 = _S1540 * _S1540;
            EmitterReservoir_0 reservoir_4 = EmitterCandidates_0(position_57, normal_47, 2U, _S1541, random_10);
            bool visible_5;
            bool throughGlass_2;
            float3 irradiance_1 = EmitterShade_0(reservoir_4, position_57, normal_47, _S1531, _S1541, true, true, false, visible_5, throughGlass_2);
            if(visible_5)
            {
                Surface_0 specular_6 = surface_14;
                specular_6.diffuseColor_0 = _S1524;
                EmitterPoint_0 _S1542 = EmitterPointAt_0(reservoir_4.triangle_0, reservoir_4.barycentrics_3);
                float3 toPoint_3 = normalize(_S1542.position_51 - position_57);
                radiance_10 = radiance_10 + BaseLobe_0(specular_6, view_41, toPoint_3, max(dot(normal_47, toPoint_3), 9.9999997473787516e-05f)) * irradiance_1;
            }
        }
    }
    indirect_0.wanted_0 = true;
    indirect_0.position_32 = position_57;
    indirect_0.normal_23 = normal_47;
    indirect_0.direction_23 = direction_33;
    indirect_0.roughness_20 = surface_14.roughness_10;
    indirect_0.nearNormal_0 = hit_13.normal_2;
    indirect_0.nearBias_0 = _S1531;
    indirect_0.width_3 = coneWidth_1;
    indirect_0.diffuse_1 = surface_14.diffuseColor_0;
    indirect_0.specular_2 = specularShare_0;
    return radiance_10;
}

float3 TracedShade_0(BvhHit_0 hit_14, float3 origin_20, float3 direction_34, TracedCone_0 cone_4, float roughness_26, bool fromGlass_0, out float t_7, out bool valid_0, out bool moving_6, out TracedIndirectRequest_0 indirect_1)
{
    indirect_1 = TracedIndirectNone_0();
    valid_0 = true;
    moving_6 = false;
    if(hit_14.capped_0)
    {
        t_7 = 60000.0f;
        valid_0 = false;
        return (float3)0.0f;
    }
    if(!BvhHitSomething_0(hit_14))
    {
        t_7 = 60000.0f;
        float3 water_2;
        bool _S1543 = EnvironmentUnderWater_0(int(0), origin_20, direction_34, water_2);
        if(_S1543)
        {
            return water_2;
        }
        float3 fogLight_3;
        float3 fogTransmittance_2;
        FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), direction_34, origin_20, roughness_26, fogLight_3, fogTransmittance_2);
        return EnvironmentRadiance_1(int(0), direction_34, roughness_26) * fogTransmittance_2 + fogLight_3;
    }
    t_7 = hit_14.t_0;
    moving_6 = hit_14.moves_0;
    bool _S1544;
    if(!fromGlass_0)
    {
        _S1544 = !hit_14.frontFace_0;
    }
    else
    {
        _S1544 = false;
    }
    if(_S1544)
    {
        _S1544 = ((hit_14.flags_3) & 1U) == 0U;
    }
    else
    {
        _S1544 = false;
    }
    if(_S1544)
    {
        valid_0 = false;
        return (float3)0.0f;
    }
    float3 _S1545 = TracedHitRadiance_0(direction_34, hit_14, origin_20 + direction_34 * hit_14.t_0, cone_4.width_2 + cone_4.spread_13 * hit_14.t_0, indirect_1);
    return _S1545;
}

float TracedGlossyDensity_0(float3 normal_48, float3 view_42, float alpha_6, float3 direction_35)
{
    if((dot(normal_48, direction_35)) <= 0.0f)
    {
        return 0.0f;
    }
    float _S1546 = max(dot(normal_48, view_42), 9.9999997473787516e-05f);
    float nDotH_3 = saturate(dot(normal_48, normalize(view_42 + direction_35)));
    float alpha2_2 = alpha_6 * alpha_6;
    float d_14 = nDotH_3 * nDotH_3 * (alpha2_2 - 1.0f) + 1.0f;
    return 2.0f * _S1546 / (_S1546 + sqrt(alpha2_2 + (1.0f - alpha2_2) * _S1546 * _S1546)) * alpha2_2 / (3.1415927410125732f * d_14 * d_14) / (4.0f * _S1546);
}

float3 TracedLobeLights_0(TracedLobe_0 at_33)
{
    uint frameIndex_17 = gPushConstants_0.frameIndex_0;
    bool cells_5;
    uint2 _S1547 = TracedLightRange_0(at_33.position_31, cells_5);
    float _S1548 = 0.0010000000474974513f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].exposure_1, 9.99999997475242708e-07f);
    float3 _S1549 = (float3)0.0f;
    uint lightIt_4 = 0U;
    float3 total_7 = _S1549;
    for(;;)
    {
        if(lightIt_4 < (_S1547.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_13;
        if(cells_5)
        {
            lightIndex_13 = gSetModelInstances_gGiLightIndices_0[frameIndex_17].Load(_S1547.x + lightIt_4);
        }
        else
        {
            lightIndex_13 = lightIt_4;
        }
        LightData_0 light_37 = gSetModelInstances_gLights_0.Load(lightIndex_13);
        float3 toLight_21;
        float falloff_3 = LightFalloff_0(light_37, at_33.position_31, toLight_21);
        bool _S1550;
        if(falloff_3 <= 0.0f)
        {
            _S1550 = true;
        }
        else
        {
            _S1550 = (dot(at_33.geometryNormal_10, toLight_21)) <= 0.0f;
        }
        if(_S1550)
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float3 _S1551 = light_37.intensity_0.xyz;
        float3 gives_0 = at_33.through_7 * TracedGlossyDensity_0(at_33.normal_22, at_33.view_33, at_33.alpha_1, toLight_21) * _S1551 * falloff_3;
        if(!((Luminance_0(gives_0)) >= _S1548))
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float shadow_7;
        if((LightWaterHeld_0(lightIndex_13, light_37, at_33.position_31)) < 1.0f)
        {
            float reach_5;
            if((light_37.type_0) == 0U)
            {
                reach_5 = 1.00000001504746622e+30f;
            }
            else
            {
                reach_5 = distance(light_37.positionRange_0.xyz, at_33.position_31) - at_33.push_0;
            }
            float _S1552 = ShadowOccluder_0(at_33.position_31 + at_33.geometryNormal_10 * at_33.push_0, toLight_21, reach_5, true);
            if(_S1552 >= 0.0f)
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
        float3 water_3 = LightWater_1(lightIndex_13, light_37, at_33.position_31, at_33.geometryNormal_10, toLight_21, (float3)shadow_7);
        if(all(water_3 <= 0.0f))
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float3 _S1553;
        if(any(water_3 != 1.0f))
        {
            _S1553 = at_33.through_7 * TracedGlossyDensity_0(at_33.normal_22, at_33.view_33, at_33.alpha_1, toLight_21) * _S1551 * falloff_3 * water_3;
        }
        else
        {
            _S1553 = gives_0;
        }
        total_7 = total_7 + _S1553;
        lightIt_4 = lightIt_4 + 1U;
    }
    return total_7;
}

float EmitterWalk_0(float3 position_58, float3 normal_49, float3 point_9, out uint triangle_3)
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
        uint bits_3 = asuint(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(node_2).axis_0.w);
        if((bits_3 & 2147483648U) != 0U)
        {
            triangle_3 = bits_3 & 1073741823U;
            return probability_3;
        }
        uint second_1 = bits_3 & 1073741823U;
        uint _S1554 = node_2 + 1U;
        EmitterNode_0 firstNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1554);
        EmitterNode_0 secondNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_1);
        float first_9 = EmitterImportance_0(firstNode_0, position_58, normal_49);
        float other_4 = EmitterImportance_0(secondNode_0, position_58, normal_49);
        float _S1555 = first_9 + other_4;
        if(!(_S1555 > 0.0f))
        {
            return 0.0f;
        }
        float3 _S1556 = (float3)0.0f;
        float3 _S1557 = max(max(firstNode_0.low_0.xyz - point_9, point_9 - firstNode_0.high_0.xyz), _S1556);
        float3 _S1558 = max(max(secondNode_0.low_0.xyz - point_9, point_9 - secondNode_0.high_0.xyz), _S1556);
        bool toFirst_0 = (dot(_S1557, _S1557)) <= (dot(_S1558, _S1558));
        float _S1559;
        if(toFirst_0)
        {
            _S1559 = first_9;
        }
        else
        {
            _S1559 = other_4;
        }
        float probability_4 = probability_3 * (_S1559 / _S1555);
        if(toFirst_0)
        {
            node_2 = _S1554;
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

float EmitterDensity_0(float3 position_59, float3 normal_50, float3 point_10)
{
    uint triangle_4;
    float probability_5 = EmitterWalk_0(position_59, normal_50, point_10, triangle_4);
    if(!(probability_5 > 0.0f))
    {
        return 0.0f;
    }
    EmitterTriangle_0 emitter_1 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_4);
    float3 across_11 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S1560 = max(length(across_11), 1.00000000317107685e-30f);
    float3 offset_7 = point_10 - position_59;
    float distance2_2 = dot(offset_7, offset_7);
    float cosine_14 = - dot(across_11 / _S1560, offset_7 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));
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
        cosine_15 = probability_5 / (0.5f * _S1560) * distance2_2 / cosine_15;
    }
    else
    {
        cosine_15 = 0.0f;
    }
    return cosine_15;
}

float3 TracedGlossyEmitters_0(float3 position_60, float3 geometryNormal_18, float3 normal_51, float3 view_43, float alpha_7, float push_2, float nearest2_5, float3 take_0, float least_3, uint2 pixel_6, bool balanced_0)
{
    EmitterRandom_0 random_11 = EmitterRandomAt_0(pixel_6 ^ uint2(32586U, 7047U), TracedFrame_0());
    EmitterReservoir_0 reservoir_5 = EmitterEmpty_0();
    EmitterPoint_0 chosen_2;
    float3 _S1561 = (float3)0.0f;
    chosen_2.position_51 = _S1561;
    chosen_2.normal_40 = _S1561;
    chosen_2.emission_4 = _S1561;
    chosen_2.area_1 = 0.0f;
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
        float probability_6;
        uint triangle_5 = EmitterPick_0(random_11, position_60, normal_51, probability_6);
        float2 barycentrics_6 = EmitterBarycentrics_0(random_11);
        if(triangle_5 == 4294967295U)
        {
            candidateIt_2 = candidateIt_2 + 1U;
            continue;
        }
        EmitterPoint_0 point_11 = EmitterPointAt_0(triangle_5, barycentrics_6);
        float3 offset_8 = point_11.position_51 - position_60;
        float distance2_3 = dot(offset_8, offset_8);
        float3 toPoint_4 = offset_8 * rsqrt(max(distance2_3, 1.00000000317107685e-30f));
        float emitted_2 = - dot(point_11.normal_40, toPoint_4);
        float emitted_3;
        if(point_11.doubleSided_0)
        {
            emitted_3 = abs(emitted_2);
        }
        else
        {
            emitted_3 = emitted_2;
        }
        float lobe_3;
        if((dot(geometryNormal_18, toPoint_4)) > 0.0f)
        {
            lobe_3 = TracedGlossyDensity_0(normal_51, view_43, alpha_7, toPoint_4);
        }
        else
        {
            lobe_3 = 0.0f;
        }
        float gives_1 = lobe_3 * max(emitted_3, 0.0f) / max(distance2_3, nearest2_5);
        float target_2 = Luminance_0(point_11.emission_4) * gives_1;
        bool _S1562 = EmitterReservoir_Add_0(reservoir_5, triangle_5, barycentrics_6, target_2, target_2 * point_11.area_1 / max(probability_6, 1.00000000317107685e-30f), random_11);
        float chosenGives_1;
        float chosenLobe_1;
        if(_S1562)
        {
            chosen_2 = point_11;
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
    reservoir_5.count_7 = 1.0f;
    EmitterReservoir_Finish_0(reservoir_5);
    if((reservoir_5.triangle_0) == 4294967295U)
    {
        return _S1561;
    }
    float3 estimate_0 = chosen_2.emission_4 * chosenGives_0 * reservoir_5.weight_3;
    float3 estimate_1;
    if(balanced_0)
    {
        float light_38 = EmitterDensity_0(position_60, normal_51, chosen_2.position_51);
        estimate_1 = estimate_0 * (light_38 / (light_38 + chosenLobe_0));
    }
    else
    {
        estimate_1 = estimate_0;
    }
    float takes_0 = Luminance_0(take_0 * estimate_1);
    if(takes_0 < least_3)
    {
        float chance_0 = takes_0 / least_3;
        float _S1563 = EmitterRandom_Next_0(random_11);
        if(!(_S1563 < chance_0))
        {
            return _S1561;
        }
        estimate_1 = estimate_1 / chance_0;
    }
    float3 origin_21 = position_60 + geometryNormal_18 * push_2;
    float3 ray_5 = chosen_2.position_51 - origin_21;
    float span_2 = length(ray_5);
    float _S1564 = ShadowOccluder_0(origin_21, ray_5 / max(span_2, 1.00000000317107685e-30f), span_2 * 0.99900001287460327f, (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).movingBvh_1) != 0U);
    if(_S1564 >= 0.0f)
    {
        return _S1561;
    }
    return estimate_1;
}

float3 TracedPath_0(GlassPath_0 path_2, TracedCone_0 cone_5, float traveled_0, float roughness_27, uint queryCount_0, bool reflection_1, TracedLobe_0 lobe_4, float3 take_1, float least_4, out float t_8, out bool valid_1, out bool moving_7, out float3 highlights_0, out float3 own_0)
{
    uint lastDrawn_0;
    uint lobeIt_0;
    uint lobeCount_0;
    bool reached_0;
    bool mirror_0;
    bool _S1565;
    bool _S1566;
    bool _S1567;
    bool _S1568;
    bool _S1569;
    bool fromGlass_1;
    bool _S1570;
    bool _S1571;
    bool mirroring_0;
    bool going_0;
    float3 origin_22;
    float3 direction_36;
    float3 light_39;
    float share_12;
    GlassPath_0 _S1572 = path_2;
    TracedCone_0 _S1573 = cone_5;
    uint _S1574 = gPushConstants_0.frameIndex_0;
    float3 _S1575 = (float3)0.0f;
    t_8 = 60000.0f;
    valid_1 = false;
    moving_7 = false;
    bool _S1576 = !reflection_1;
    BvhHit_0 _S1577 = BvhNothing_0(1.00000001504746622e+30f);
    gTracedHitEmission_0 = _S1575;
    gTracedHitEmitter_0 = false;
    TracedLobe_0  lobes_0[int(5)];
    lobes_0[int(0)] = lobe_4;
    uint lastDrawn_1;
    if(lobe_4.drawn_2)
    {
        lastDrawn_1 = 0U;
    }
    else
    {
        lastDrawn_1 = 4294967295U;
    }
    uint _S1578 = MetalBounceCount_0(reflection_1);
    TracedCone_0 mirrorCone_0 = _S1573;
    TracedIndirectRequest_0 _S1579 = TracedIndirectNone_0();
    TracedIndirectRequest_0  requests_0[int(2)];
    requests_0[int(0)] = _S1579;
    requests_0[int(1)] = _S1579;
    bool going_1 = true;
    bool mirroring_1 = false;
    float3 mirrorOrigin_0 = _S1575;
    float3 mirrorDirection_0 = _S1575;
    BvhHit_0 hit_15 = _S1577;
    bool fromGlass_2 = _S1576;
    float3 mirrorWeight_0 = _S1575;
    uint queryIt_0 = 0U;
    uint bounceIt_0 = queryCount_0;
    uint bouncesLeft_0 = _S1578;
    uint lobeCount_1 = 1U;
    float _S1580 = traveled_0;
    float3 light_40 = _S1575;
    for(;;)
    {
        bool mirroring_2 = mirroring_1;
        float3 mirrorOrigin_1 = mirrorOrigin_0;
        float3 mirrorDirection_1 = mirrorDirection_0;
        bool reached_1 = false;
        bool mirror_1 = false;
        BvhHit_0 hit_16 = hit_15;
        bool fromGlass_3 = fromGlass_2;
        float3 mirrorWeight_1 = mirrorWeight_0;
        lastDrawn_0 = lastDrawn_1;
        uint queryIt_1 = queryIt_0;
        lobeIt_0 = bounceIt_0;
        uint bouncesLeft_1 = bouncesLeft_0;
        uint lobeCount_2 = lobeCount_1;
        float _S1581 = _S1580;
        [loop]
        for(;;)
        {
            bool _S1582;
            if(queryIt_1 < lobeIt_0)
            {
                if(going_1)
                {
                    _S1582 = true;
                }
                else
                {
                    _S1582 = mirroring_2;
                }
            }
            else
            {
                _S1582 = false;
            }
            if(_S1582)
            {
            }
            else
            {
                reached_0 = reached_1;
                mirror_0 = mirror_1;
                hit_15 = hit_16;
                mirroring_0 = mirroring_2;
                queryIt_0 = queryIt_1;
                break;
            }
            bool _S1583 = GlassReflectionsOn_0();
            if(_S1583)
            {
                reached_0 = mirroring_2;
            }
            else
            {
                reached_0 = false;
            }
            if(reached_0)
            {
                origin_22 = mirrorOrigin_1;
            }
            else
            {
                origin_22 = _S1572.origin_13;
            }
            if(reached_0)
            {
                direction_36 = mirrorDirection_1;
            }
            else
            {
                direction_36 = _S1572.direction_25;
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
            BvhHit_0 _S1584 = BvhTraceInstances_0(origin_22, direction_36, 1.00000001504746622e+30f, false, 3U | lobeCount_0, instance_9);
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
                _S1565 = true;
            }
            else
            {
                _S1565 = !mirror_0;
            }
            if(reached_0)
            {
                uint _S1585 = queryIt_1 + 1U;
                bool _S1586 = reached_0;
                reached_0 = _S1565;
                mirror_0 = _S1586;
                hit_15 = _S1584;
                mirroring_0 = false;
                queryIt_0 = _S1585;
                break;
            }
            bool _S1587 = queryIt_1 == 0U;
            if(_S1587)
            {
                _S1566 = BvhHitSomething_0(_S1584);
            }
            else
            {
                _S1566 = false;
            }
            if(_S1566)
            {
                t_8 = _S1584.t_0;
            }
            TracedLobe_0 bounce_3;
            if(!mirror_0)
            {
                _S1567 = bouncesLeft_1 > 0U;
            }
            else
            {
                _S1567 = false;
            }
            if(_S1567)
            {
                _S1568 = (queryIt_1 + 1U) < lobeIt_0;
            }
            else
            {
                _S1568 = false;
            }
            if(_S1568)
            {
                bool _S1588 = TracedMirror_0(_S1572, _S1584, lobeCount_2 - 1U, _S1573.width_2 + _S1573.spread_13 * (_S1581 + _S1584.t_0), bounce_3);
                _S1569 = _S1588;
            }
            else
            {
                _S1569 = false;
            }
            float3 mirrorDirection_2;
            float3 mirrorWeight_2;
            if(_S1569)
            {
                uint _S1589 = bouncesLeft_1 - 1U;
                if(moving_7)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S1584.moves_0;
                }
                moving_7 = fromGlass_1;
                float _S1590 = _S1573.width_2 + _S1573.spread_13 * (_S1581 + _S1584.t_0);
                _S1573.width_2 = _S1590;
                bounce_3.push_0 = max(1.5f * _S1590, 9.9999997473787516e-05f * _S1584.t_0);
                _S1573.spread_13 = _S1573.spread_13 + bounce_3.alpha_1;
                lobes_0[lobeCount_2] = bounce_3;
                uint _S1591 = lobeCount_2 + 1U;
                going_0 = true;
                mirroring_0 = false;
                light_39 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                reached_1 = false;
                fromGlass_3 = false;
                mirrorWeight_2 = mirrorWeight_1;
                lastDrawn_0 = lobeCount_2;
                bouncesLeft_1 = _S1589;
                lobeCount_2 = _S1591;
                _S1581 = 0.0f;
                uint _S1592 = queryIt_1 + 1U;
                going_1 = going_0;
                mirroring_2 = mirroring_0;
                mirrorOrigin_1 = light_39;
                mirrorDirection_1 = mirrorDirection_2;
                mirror_1 = reached_0;
                hit_16 = _S1584;
                mirrorWeight_1 = mirrorWeight_2;
                queryIt_1 = _S1592;
                continue;
            }
            uint _S1593;
            if(mirror_0)
            {
                if(moving_7)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S1584.moves_0;
                }
                moving_7 = fromGlass_1;
                GlassSurface_0 surface_15 = GlassSurfaceAt_0(_S1572.origin_13, _S1572.direction_25, _S1584, _S1574);
                if(reflection_1)
                {
                    _S1570 = _S1587;
                }
                else
                {
                    _S1570 = false;
                }
                if(_S1570)
                {
                    if(TransmissionSolid_0(surface_15.material_0.transmission_0.y))
                    {
                        _S1571 = !_S1584.frontFace_0;
                    }
                    else
                    {
                        _S1571 = false;
                    }
                    _S1572.inside_1 = _S1571;
                    if(_S1571)
                    {
                        light_39 = surface_15.material_0.attenuationColor_0.xyz;
                    }
                    else
                    {
                        light_39 = (float3)1.0f;
                    }
                    _S1572.attenuationColor_2 = light_39;
                    if(_S1572.inside_1)
                    {
                        share_12 = surface_15.material_0.transmission_0.z;
                    }
                    else
                    {
                        share_12 = 0.0f;
                    }
                    _S1572.attenuationDistance_1 = share_12;
                    if(!_S1572.inside_1)
                    {
                        mirroring_0 = !_S1583;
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
                            float4 _S1594 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_15.texCoord01_9), 0.0f);
                            glassRoughness_0 = surface_15.material_0.roughness_0 * _S1594.x;
                        }
                        else
                        {
                            glassRoughness_0 = surface_15.material_0.roughness_0;
                        }
                        float _S1595 = max(dot(surface_15.normal_28, - _S1572.direction_25), 9.9999997473787516e-05f);
                        requests_0[int(0)].wanted_0 = true;
                        requests_0[int(0)].position_32 = surface_15.position_34;
                        requests_0[int(0)].normal_23 = surface_15.normal_28;
                        requests_0[int(0)].direction_23 = _S1572.direction_25;
                        requests_0[int(0)].roughness_20 = glassRoughness_0;
                        requests_0[int(0)].nearNormal_0 = surface_15.normal_28;
                        requests_0[int(0)].nearBias_0 = 0.0f;
                        requests_0[int(0)].width_3 = -1.0f;
                        requests_0[int(0)].diffuse_1 = _S1575;
                        requests_0[int(0)].specular_2 = EnvironmentBrdf_0((float3)surface_15.f0_5, 1.0f, glassRoughness_0, _S1595);
                    }
                }
                float _S1596 = _S1581 + _S1584.t_0;
                if(_S1583)
                {
                    _S1571 = !_S1572.inside_1;
                }
                else
                {
                    _S1571 = false;
                }
                if(_S1571)
                {
                    float fresnel_1 = FresnelSchlick_0((float3)surface_15.f0_5, 1.0f, saturate(dot(- _S1572.direction_25, surface_15.normal_28))).x;
                    if(TransmissionSolid_0(surface_15.material_0.transmission_0.y))
                    {
                        share_12 = fresnel_1;
                    }
                    else
                    {
                        share_12 = 2.0f * fresnel_1 / (1.0f + fresnel_1);
                    }
                    uint _S1597 = lobeIt_0 + 1U;
                    float3 _S1598 = surface_15.position_34 + surface_15.normal_28 * surface_15.eps_0;
                    float3 _S1599 = reflect(_S1572.direction_25, surface_15.normal_28);
                    float3 _S1600 = _S1572.throughput_0 * share_12;
                    mirrorCone_0 = _S1573;
                    mirrorCone_0.width_2 = mirrorCone_0.width_2 + _S1573.spread_13 * _S1596;
                    mirroring_0 = true;
                    light_39 = _S1598;
                    mirrorDirection_2 = _S1599;
                    mirrorWeight_2 = _S1600;
                    _S1593 = _S1597;
                }
                else
                {
                    mirroring_0 = false;
                    light_39 = mirrorOrigin_1;
                    mirrorDirection_2 = mirrorDirection_1;
                    mirrorWeight_2 = mirrorWeight_1;
                    _S1593 = lobeIt_0;
                }
                bool _S1601 = GlassPathStep_0(_S1572, surface_15, _S1574, true);
                if(!_S1601)
                {
                    valid_1 = true;
                    going_0 = false;
                }
                else
                {
                    going_0 = mirror_0;
                }
                fromGlass_1 = true;
                share_12 = _S1596;
            }
            else
            {
                going_0 = mirror_0;
                mirroring_0 = false;
                light_39 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                fromGlass_1 = fromGlass_3;
                mirrorWeight_2 = mirrorWeight_1;
                _S1593 = lobeIt_0;
                share_12 = _S1581;
            }
            reached_1 = _S1565;
            fromGlass_3 = fromGlass_1;
            lobeIt_0 = _S1593;
            _S1581 = share_12;
            uint _S1592 = queryIt_1 + 1U;
            going_1 = going_0;
            mirroring_2 = mirroring_0;
            mirrorOrigin_1 = light_39;
            mirrorDirection_1 = mirrorDirection_2;
            mirror_1 = reached_0;
            hit_16 = _S1584;
            mirrorWeight_1 = mirrorWeight_2;
            queryIt_1 = _S1592;
        }
        requests_0[int(1)] = _S1579;
        if(reached_0)
        {
            if(mirror_0)
            {
                origin_22 = mirrorOrigin_1;
            }
            else
            {
                origin_22 = _S1572.origin_13;
            }
            if(mirror_0)
            {
                direction_36 = mirrorDirection_1;
            }
            else
            {
                direction_36 = _S1572.direction_25;
            }
            float3 seen_7;
            bool _S1602 = !mirror_0;
            if(_S1602)
            {
                _S1565 = _S1576;
            }
            else
            {
                _S1565 = false;
            }
            if(_S1565)
            {
                _S1566 = lobeCount_2 == 1U;
            }
            else
            {
                _S1566 = false;
            }
            if(_S1566)
            {
                _S1567 = BvhHitSomething_0(hit_15);
            }
            else
            {
                _S1567 = false;
            }
            if(_S1567)
            {
                _S1568 = !hit_15.capped_0;
            }
            else
            {
                _S1568 = false;
            }
            if(_S1568)
            {
                bool _S1603 = TracedScreenSeen_0(origin_22 + direction_36 * hit_15.t_0, hit_15.normal_2, direction_36, (hit_15.flags_3) >> 8U, seen_7);
                _S1569 = _S1603;
            }
            else
            {
                _S1569 = false;
            }
            if(_S1569)
            {
                valid_1 = true;
                if(moving_7)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = hit_15.moves_0;
                }
                moving_7 = fromGlass_1;
                light_39 = light_40 + _S1572.throughput_0 * seen_7;
                lobeCount_0 = lobeCount_2;
            }
            else
            {
                if(_S1602)
                {
                    _S1573.width_2 = _S1573.width_2 + _S1573.spread_13 * _S1581;
                }
                float shadedT_0;
                bool shadedValid_0;
                bool shadedMoving_0;
                TracedCone_0 _S1604;
                if(mirror_0)
                {
                    _S1604 = mirrorCone_0;
                }
                else
                {
                    _S1604 = _S1573;
                }
                if(mirror_0)
                {
                    share_12 = 0.0f;
                }
                else
                {
                    share_12 = roughness_27;
                }
                if(mirror_0)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = fromGlass_3;
                }
                float3 radiance_11 = TracedShade_0(hit_15, origin_22, direction_36, _S1604, share_12, fromGlass_1, shadedT_0, shadedValid_0, shadedMoving_0, requests_0[int(1)]);
                if(moving_7)
                {
                    _S1570 = true;
                }
                else
                {
                    _S1570 = shadedMoving_0;
                }
                moving_7 = _S1570;
                if(mirror_0)
                {
                    if(shadedValid_0)
                    {
                        light_39 = mirrorWeight_1 * radiance_11;
                    }
                    else
                    {
                        light_39 = _S1575;
                    }
                    float3 light_41 = light_40 + light_39;
                    if(requests_0[int(1)].wanted_0)
                    {
                        _S1571 = shadedValid_0;
                    }
                    else
                    {
                        _S1571 = false;
                    }
                    requests_0[int(1)].wanted_0 = _S1571;
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * mirrorWeight_1;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * mirrorWeight_1;
                    gTracedHitEmission_0 = _S1575;
                    gTracedHitEmitter_0 = false;
                    light_39 = light_41;
                    lobeCount_0 = lobeCount_2;
                }
                else
                {
                    valid_1 = shadedValid_0;
                    float3 light_42 = light_40 + _S1572.throughput_0 * radiance_11;
                    gTracedHitEmission_0 = gTracedHitEmission_0 * _S1572.throughput_0;
                    if(PathSamples_0())
                    {
                        _S1571 = requests_0[int(1)].wanted_0;
                    }
                    else
                    {
                        _S1571 = false;
                    }
                    if(_S1571)
                    {
                        going_0 = (Luminance_0(requests_0[int(1)].specular_2)) >= 0.10000000149011612f;
                    }
                    else
                    {
                        going_0 = false;
                    }
                    if(going_0)
                    {
                        TracedLobe_0 last_3;
                        last_3.position_31 = requests_0[int(1)].position_32;
                        last_3.geometryNormal_10 = requests_0[int(1)].nearNormal_0;
                        last_3.normal_22 = requests_0[int(1)].normal_23;
                        last_3.view_33 = - requests_0[int(1)].direction_23;
                        last_3.alpha_1 = max(requests_0[int(1)].roughness_20 * requests_0[int(1)].roughness_20, 0.0010000000474974513f);
                        last_3.push_0 = requests_0[int(1)].nearBias_0;
                        last_3.through_7 = requests_0[int(1)].specular_2 * _S1572.throughput_0;
                        last_3.direction_22 = requests_0[int(1)].direction_23;
                        last_3.drawn_2 = false;
                        lobes_0[lobeCount_2] = last_3;
                        lobeCount_0 = lobeCount_2 + 1U;
                    }
                    else
                    {
                        lobeCount_0 = lobeCount_2;
                    }
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * _S1572.throughput_0;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * _S1572.throughput_0;
                    light_39 = light_42;
                }
            }
        }
        else
        {
            light_39 = light_40;
            lobeCount_0 = lobeCount_2;
        }
        requests_0[int(0)] = _S1579;
        if(!GlassReflectionsOn_0())
        {
            _S1565 = true;
        }
        else
        {
            _S1565 = !reached_0;
        }
        if(_S1565)
        {
            _S1566 = true;
        }
        else
        {
            _S1566 = !mirror_0;
        }
        if(_S1566)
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
        _S1580 = _S1581;
        light_40 = light_39;
    }
    bounceIt_0 = 1U;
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
        if(lobes_0[bounceIt_0].drawn_2)
        {
            going_1 = any((at_34.through_7) > 0.0f);
        }
        else
        {
            going_1 = false;
        }
        if(going_1)
        {
            float3 _S1605 = TracedLobeLights_0(at_34);
            light_39 = light_39 + _S1605;
        }
        bounceIt_0 = bounceIt_0 + 1U;
    }
    highlights_0 = _S1575;
    own_0 = _S1575;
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
                float lobeDensity_0 = TracedGlossyDensity_0(lobes_0[lastDrawn_0].normal_22, lobes_0[lastDrawn_0].view_33, lobes_0[lastDrawn_0].alpha_1, lobes_0[lastDrawn_0].direction_22);
                float _S1606 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_31, lobes_0[lastDrawn_0].normal_22, gTracedHitPoint_0);
                if(_S1606 > 0.0f)
                {
                    _S1580 = lobeDensity_0 / _S1606;
                }
                else
                {
                    _S1580 = 1.0f;
                }
                share_12 = _S1580;
            }
            else
            {
                share_12 = 1.0f;
            }
            float3 light_43 = light_39 - gTracedHitEmission_0;
            highlights_0 = highlights_0 + gTracedHitEmission_0 * share_12;
            light_39 = light_43;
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
            float _S1607 = at_35.push_0;
            float3 _S1608 = TracedGlossyEmitters_0(at_35.position_31, at_35.geometryNormal_10, at_35.normal_22, at_35.view_33, at_35.alpha_1, at_35.push_0, _S1607 * _S1607, take_1 * at_35.through_7, least_4, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_35.drawn_2);
            float3 sampled_1 = at_35.through_7 * _S1608;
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
    return light_39;
}

void AerialPerspectiveBetween_0(float near_0, float far_1, out float3 light_44, out float3 transmittance_2)
{
    float3 _S1609 = (float3)0.0f;
    light_44 = _S1609;
    transmittance_2 = (float3)1.0f;
    uint frameIndex_18 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) == 0U)
    {
        return;
    }
    float2 local_7 = (float2(gFragmentPixel_0) + 0.5f - gSetView_gViewData_0[frameIndex_18][gShadingViewId_0].viewport_0.xy) / gSetView_gViewData_0[frameIndex_18][gShadingViewId_0].viewport_0.zw;
    float3 nearLight_0;
    float3 nearTransmittance_1;
    AerialPerspectiveAt_0(frameIndex_18, int(0), local_7, gShadingViewId_0, near_0, nearLight_0, nearTransmittance_1);
    float3 farLight_0;
    float3 farTransmittance_0;
    AerialPerspectiveAt_0(frameIndex_18, int(0), local_7, gShadingViewId_0, far_1, farLight_0, farTransmittance_0);
    float3 _S1610 = (float3)9.99999997475242708e-07f;
    transmittance_2 = farTransmittance_0 / max(nearTransmittance_1, _S1610);
    light_44 = max(farLight_0 - nearLight_0, _S1609) / max(nearTransmittance_1, _S1610);
    return;
}

void TracedFragmentRays_0(float3 position_61, float3 geometryNormal_19, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_45[int(5)])
{
    TracedCone_0 _S1611 = TracedPixelCone_0(position_61);
    float3 eye_1 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S1612 = distance(eye_1, position_61);
    float _S1613 = 9.9999997473787516e-05f * _S1612;
    uint rayIt_0 = 0U;
    [loop]
    for(;;)
    {
        if(rayIt_0 < 5U)
        {
        }
        else
        {
            break;
        }
        uint _S1614 = rayIt_0;
        light_45[_S1614] = (float4)0.0f;
        if(traced_2[rayIt_0])
        {
            bool refraction_0 = rayIt_0 >= 2U;
            GlassPath_0 path_3;
            float3 _S1615;
            if(refraction_0)
            {
                _S1615 = directions_0[rayIt_0];
            }
            else
            {
                _S1615 = TracedAboveGeometry_0(directions_0[rayIt_0], geometryNormal_19);
            }
            path_3.direction_25 = _S1615;
            float _S1616;
            if(refraction_0)
            {
                _S1616 = 1.0f;
            }
            else
            {
                _S1616 = 1.5f;
            }
            float _S1617 = max(_S1616 * _S1611.width_2, _S1613);
            bool _S1618;
            if(refraction_0)
            {
                _S1618 = volume_1;
            }
            else
            {
                _S1618 = false;
            }
            float push_3;
            if(_S1618)
            {
                push_3 = GlassRounding_0(position_61, eye_1);
            }
            else
            {
                push_3 = _S1617;
            }
            float3 _S1619;
            if(refraction_0)
            {
                _S1619 = path_3.direction_25;
            }
            else
            {
                _S1619 = geometryNormal_19;
            }
            path_3.origin_13 = position_61 + _S1619 * push_3;
            float3 _S1620 = (float3)1.0f;
            path_3.throughput_0 = _S1620;
            bool _S1621;
            if(refraction_0)
            {
                _S1621 = volume_1;
            }
            else
            {
                _S1621 = false;
            }
            path_3.inside_1 = _S1621;
            float3 _S1622;
            if(_S1621)
            {
                _S1622 = attenuationColor_3;
            }
            else
            {
                _S1622 = _S1620;
            }
            path_3.attenuationColor_2 = _S1622;
            float _S1623;
            if(path_3.inside_1)
            {
                _S1623 = attenuationDistance_2;
            }
            else
            {
                _S1623 = 0.0f;
            }
            path_3.attenuationDistance_1 = _S1623;
            float t_9;
            bool valid_2;
            bool moving_8;
            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S1624 = path_3;
            float _S1625;
            if(refraction_0)
            {
                _S1625 = push_3;
            }
            else
            {
                _S1625 = 0.0f;
            }
            uint _S1626;
            if(refraction_0)
            {
                _S1626 = GlassSurfaceCount_0();
            }
            else
            {
                _S1626 = 3U;
            }
            bool _S1627 = !refraction_0;
            float3 radiance_12 = TracedPath_0(_S1624, _S1611, _S1625, 0.0f, _S1626 + MetalBounceCount_0(_S1627), _S1627, TracedLobeNone_0(), _S1620, 0.0f, t_9, valid_2, moving_8, highlights_1, own_1);
            float3 radiance_13 = radiance_12 + highlights_1;
            bool _S1628;
            if(valid_2)
            {
                _S1628 = t_9 < 60000.0f;
            }
            else
            {
                _S1628 = false;
            }
            float3 radiance_14;
            if(_S1628)
            {
                float3 airLight_4;
                float3 airTransmittance_2;
                AerialPerspectiveBetween_0(_S1612, _S1612 + t_9, airLight_4, airTransmittance_2);
                radiance_14 = radiance_13 * airTransmittance_2 + airLight_4;
            }
            else
            {
                radiance_14 = radiance_13;
            }
            float _S1629;
            if(valid_2)
            {
                _S1629 = 1.0f;
            }
            else
            {
                _S1629 = 0.0f;
            }
            light_45[_S1614] = float4(radiance_14, _S1629);
        }
        rayIt_0 = rayIt_0 + 1U;
    }
    return;
}

static float4 gFragmentGlass_0 = float4(0.0f, 0.0f, 0.0f, 0.0f);

void GlassLight_0(float roughness_28, bool dispersion_0, inout float4  traced_3[int(5)])
{
    float share_13 = smoothstep(0.019999999552965164f, 0.059999998658895493f, roughness_28);
    float4 red_0 = traced_3[2U];
    uint _S1630;
    if(dispersion_0)
    {
        _S1630 = 1U;
    }
    else
    {
        _S1630 = 0U;
    }
    float4 green_0 = traced_3[2U + _S1630];
    if(dispersion_0)
    {
        _S1630 = 2U;
    }
    else
    {
        _S1630 = 0U;
    }
    float4 blue_0 = traced_3[2U + _S1630];
    bool _S1631;
    if(share_13 <= 0.0f)
    {
        _S1631 = true;
    }
    else
    {
        _S1631 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;
    }
    if(_S1631)
    {
        return;
    }
    float3 light_46 = float3(red_0.x, green_0.y, blue_0.z);
    StructuredBuffer<ViewData_0 > _S1632 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1633 = gShadingViewId_0;
    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {
        _S1631 = (_S1632[_S1633].previousEyePosition_0.w) > 1.5f;
    }
    else
    {
        _S1631 = false;
    }
    float3 light_47;
    float count_9;
    if(_S1631)
    {
        float4 kept_17 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1634 = kept_17.w;
        if(_S1634 >= 1.0f)
        {
            float count_10 = min(_S1634, 127.0f) + 1.0f;
            light_47 = lerp(kept_17.xyz, light_46, (float3)(1.0f / count_10));
            count_9 = count_10;
        }
        else
        {
            light_47 = light_46;
            count_9 = 1.0f;
        }
    }
    else
    {
        light_47 = light_46;
        count_9 = 1.0f;
    }
    gFragmentGlass_0 = float4(light_47, count_9);
    if(count_9 > 1.0f)
    {
        float3 _S1635 = light_47 * count_9 * 9.0f;
        float _S1636 = count_9 * 9.0f;
        int y_4 = int(-2);
        float3 sum_5 = _S1635;
        float weights_12 = _S1636;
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
            float3 sum_6 = sum_5;
            float weights_13 = weights_12;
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
                    _S1631 = y_4 == int(0);
                }
                else
                {
                    _S1631 = false;
                }
                if(_S1631)
                {
                    x_7 = x_7 + int(1);
                    continue;
                }
                float4 beside_2 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0) + int2(x_7, y_4), int(0)));
                float weight_4 = beside_2.w * float((int(3) - abs(x_7)) * (int(3) - abs(y_4)));
                float weights_14 = weights_13 + weight_4;
                sum_6 = sum_6 + weight_4 * beside_2.xyz;
                weights_13 = weights_14;
                x_7 = x_7 + int(1);
            }
            y_4 = y_4 + int(1);
            sum_5 = sum_6;
            weights_12 = weights_13;
        }
        light_47 = sum_5 / weights_12;
    }
    float3 shown_1 = lerp(light_46, light_47, (float3)share_13);
    if(dispersion_0)
    {
        traced_3[2U][int(0)] = shown_1.x;
        traced_3[3U][int(1)] = shown_1.y;
        traced_3[4U][int(2)] = shown_1.z;
    }
    else
    {
        traced_3[2U].xyz = shown_1;
    }
    return;
}

float3 TransmittedLight_0(float3 normal_52, float3 view_44, float3 position_62, float roughness_29, float ior_7, float thickness_6, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{
    float3 ray_6 = TransmittedRay_0(normal_52, view_44, ior_7);
    StructuredBuffer<ViewData_0 > _S1637 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    float2 local_8;
    float _S1638 = TransmittedInView_0(position_62 + ray_6 * thickness_6, gPushConstants_0.frameIndex_0, viewId_7, local_8);
    uint width_7;
    uint height_5;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_7, height_5, levels_1);
    float4 behind_2 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1637[viewId_7].viewport_0.xy + saturate(local_8) * _S1637[viewId_7].viewport_0.zw) / float2(float(width_7), float(height_5)), log2(float(width_7)) * roughness_29 * saturate(ior_7 * 2.0f - 2.0f));
    uint _S1639 = gPushConstants_0.frameIndex_0;
    float3 seen_8 = TransmissionDecompress_0(behind_2.xyz, _S1637[viewId_7].exposure_1);
    bool _S1640;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        _S1640 = (behind_2.w) > 0.0f;
    }
    else
    {
        _S1640 = false;
    }
    float3 seen_9;
    if(_S1640)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;
        AerialPerspectiveAt_0(_S1639, int(0), saturate(local_8), viewId_7, distance(_S1637[viewId_7].eyePosition_0.xyz, position_62), toHereLight_0, toHereTransmittance_0);
        seen_9 = max(seen_8 - behind_2.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    else
    {
        seen_9 = seen_8;
    }
    float3 _S1641 = EnvironmentRadiance_1(int(0), ray_6, roughness_29);
    float3 fogLight_4;
    float3 fogTransmittance_3;
    FogToSkyFrom_0(_S1639, int(0), ray_6, position_62, roughness_29, fogLight_4, fogTransmittance_3);
    float3 _S1642 = _S1641 * fogTransmittance_3 + fogLight_4;
    float3 water_4;
    bool _S1643 = EnvironmentUnderWater_0(int(0), position_62, ray_6, water_4);
    float3 environment_0;
    if(_S1643)
    {
        environment_0 = water_4;
    }
    else
    {
        environment_0 = _S1642;
    }
    float3 seen_10 = seen_9 + (1.0f - behind_2.w) * environment_0;
    float3 absorbed_0;
    if(attenuationDistance_3 > 0.0f)
    {
        absorbed_0 = pow(max(attenuationColor_4, (float3)9.99999997475242708e-07f), (float3)(thickness_6 / attenuationDistance_3));
    }
    else
    {
        absorbed_0 = (float3)1.0f;
    }
    float3 _S1644 = (float3)_S1638;
    float3 _S1645 = lerp(environment_0, seen_10, _S1644) * absorbed_0;
    float3 light_48;
    if((traced_4.w) > 0.0f)
    {
        float3 _S1646 = traced_4.xyz;
        light_48 = lerp(lerp(_S1646, seen_10 * absorbed_0, _S1644), _S1646, (float3)TransmittedTracedShare_0(roughness_29, ior_7));
    }
    else
    {
        light_48 = _S1645;
    }
    return light_48;
}

uint DebugViewGi_0(uint debugView_3)
{
    bool _S1647;
    if(debugView_3 >= 16U)
    {
        _S1647 = debugView_3 < 31U;
    }
    else
    {
        _S1647 = false;
    }
    uint _S1648;
    if(_S1647)
    {
        _S1648 = debugView_3 - 16U + 1U;
    }
    else
    {
        _S1648 = 0U;
    }
    return _S1648;
}

uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
}

float3 GiVoxelCoordinate_0(GiData_0 gi_13, float3 position_63, uint level_14)
{
    return (position_63 - gi_13.volumeOrigin_0.xyz) / (gi_13.volumeOrigin_0.w * float(1U << level_14));
}

GiVoxel_0 GiVoxelAt_0(GiData_0 gi_14, uint3 voxel_10)
{
    return gSetModelInstances_gGiVoxels_0[gi_14.voxelFirst_0 + GiVoxelIndex_0(voxel_10, GiLevelSize_0(gi_14, 0U))];
}

float3 GiReferenceOrigin_0(GiData_0 gi_15, float3 position_64, float3 normal_53, float3 view_45)
{
    float _S1649 = gi_15.volumeOrigin_0.w;
    float3 _S1650 = position_64 + normal_53 * (2.0f * _S1649);
    uint stepIt_0 = 0U;
    float3 origin_23 = _S1650;
    for(;;)
    {
        if(stepIt_0 < 3U)
        {
        }
        else
        {
            break;
        }
        int3 _S1651 = int3(floor(GiVoxelCoordinate_0(gi_15, origin_23, 0U)));
        if(!GiInside_0(_S1651, GiLevelSize_0(gi_15, 0U)))
        {
            break;
        }
        GiVoxel_0 voxel_11 = GiVoxelAt_0(gi_15, uint3(_S1651));
        if(((voxel_11.albedo_0) >> int(24)) == 0U)
        {
            break;
        }
        float3 out_0 = GiVoxelNormal_0(voxel_11.normal_0);
        float3 center_1 = gi_15.volumeOrigin_0.xyz + (float3(_S1651) + 0.5f) * _S1649;
        float3 _S1652;
        if(any(view_45 != 0.0f))
        {
            _S1652 = view_45;
        }
        else
        {
            _S1652 = position_64 - center_1;
        }
        float3 out_1;
        if((dot(out_0, _S1652)) < 0.0f)
        {
            out_1 = - out_0;
        }
        else
        {
            out_1 = out_0;
        }
        float3 origin_24 = origin_23 + out_1 * (1.5f * _S1649);
        stepIt_0 = stepIt_0 + 1U;
        origin_23 = origin_24;
    }
    return origin_23;
}

float4 GiMarch_0(GiData_0 gi_16, float3 origin_25, float3 direction_37, float end_1, bool skipEmptyBlocks_0, float emissionReach_2)
{
    bool left_6;
    float _S1653;
    if(EmittersLight_0())
    {
        _S1653 = 1.00000001504746622e+30f;
    }
    else
    {
        _S1653 = emissionReach_2;
    }
    uint clipIt_4 = gi_16.clip_0;
    float travelled_2 = 0.0f;
    for(;;)
    {
        if(clipIt_4 < (gi_16.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_18 = GiClipViewAt_0(clipIt_4);
        uint3 size_11 = clip_18.volumeSize_1.xyz;
        uint3 _S1654 = GiLevelVoxels_0(size_11, 2U);
        float3 _S1655 = origin_25 + direction_37 * travelled_2;
        float _S1656 = clip_18.volumeOrigin_1.w;
        float3 start_2 = (_S1655 - clip_18.volumeOrigin_1.xyz) / _S1656 + direction_37 * 0.0010000000474974513f;
        int3 _S1657 = int3(floor(start_2));
        int3 voxel_12 = _S1657;
        vector<bool,3> _S1658 = direction_37 >= 0.0f;
        int3 _S1659 = (int3)int(-1);
        int3 _S1660 = select(_S1658, (int3)int(1), _S1659);
        float3 inverse_2 = 1.0f / max(abs(direction_37), (float3)9.99999993922529029e-09f);
        float3 next_4 = select(_S1658, float3(_S1657 + int(1)) - start_2, start_2 - float3(_S1657)) * inverse_2;
        float _S1661 = (end_1 - travelled_2) / _S1656;
        float _S1662 = GiFadeBoxExit_0(clip_18.fadeCenter_1, clip_18.fadeExtent_1, _S1655, direction_37) / _S1656;
        float3 _S1663 = (float3)0.0f;
        float t_10 = 0.0f;
        int3 block_0 = _S1659;
        float passedT_1 = -1.0e+09f;
        float3 passedRadiance_0 = _S1663;
        uint steps_0 = 0U;
        for(;;)
        {
            if(t_10 < _S1661)
            {
            }
            else
            {
                left_6 = false;
                break;
            }
            if(skipEmptyBlocks_0)
            {
                uint steps_1 = steps_0 + 1U;
                left_6 = steps_1 > 4096U;
                steps_0 = steps_1;
            }
            else
            {
                left_6 = false;
            }
            if(left_6)
            {
                uint _S1664;
                InterlockedAdd(gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][1U], 1U, _S1664);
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
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][5U + axisIt_1] = asuint(direction_37[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][12U + axisIt_1] = asuint(float(voxel_12[axisIt_1]));
                    axisIt_1 = axisIt_1 + 1U;
                }
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][8U] = asuint(float(clipIt_4));
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][9U] = asuint(t_10);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][10U] = asuint(_S1661);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][11U] = asuint(_S1662);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][15U] = asuint(travelled_2);
                return float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            bool _S1665;
            if(!GiInside_0(voxel_12, size_11))
            {
                _S1665 = true;
            }
            else
            {
                _S1665 = t_10 > _S1662;
            }
            if(_S1665)
            {
                left_6 = true;
                break;
            }
            int3 at_36 = voxel_12 >> 2U;
            bool _S1666;
            if(skipEmptyBlocks_0)
            {
                _S1666 = any(at_36 != block_0);
            }
            else
            {
                _S1666 = false;
            }
            float t_11;
            float passedT_2;
            float t_12;
            bool skipped_0;
            if(_S1666)
            {
                if((gSetModelInstances_gGiFlags_0[clip_18.flagFirst_1 + GiVoxelIndex_0(uint3(at_36), _S1654) * 3U] >> 8U) != (clip_18.frameStamp_1))
                {
                    float3 _S1667 = float3(select(_S1658, (at_36 + int(1)) << 2U, at_36 << 2U));
                    if((direction_37.x) >= 0.0f)
                    {
                        t_11 = 1.0f;
                    }
                    else
                    {
                        t_11 = -1.0f;
                    }
                    if((direction_37.y) >= 0.0f)
                    {
                        passedT_2 = 1.0f;
                    }
                    else
                    {
                        passedT_2 = -1.0f;
                    }
                    if((direction_37.z) >= 0.0f)
                    {
                        t_12 = 1.0f;
                    }
                    else
                    {
                        t_12 = -1.0f;
                    }
                    float3 exits_0 = (_S1667 - start_2) * inverse_2 * float3(t_11, passedT_2, t_12);
                    float t_13 = max(min(exits_0.x, min(exits_0.y, exits_0.z)), t_10) + 0.0010000000474974513f;
                    float3 position_65 = start_2 + direction_37 * t_13;
                    int3 _S1668 = int3(floor(position_65));
                    voxel_12 = _S1668;
                    next_4 = select(_S1658, float3(_S1668 + int(1)) - position_65, position_65 - float3(_S1668)) * inverse_2 + t_13;
                    skipped_0 = true;
                    t_11 = t_13;
                }
                else
                {
                    skipped_0 = false;
                    t_11 = t_10;
                }
                block_0 = at_36;
            }
            else
            {
                skipped_0 = false;
                t_11 = t_10;
            }
            if(!skipped_0)
            {
                uint _S1669 = clip_18.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_12), size_11);
                float4 found_5 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[_S1669]);
                float3 passedRadiance_1;
                if((found_5.w) > 0.0f)
                {
                    float3 _S1670;
                    if((GiVoxelFaces_0(gSetModelInstances_gGiVoxels_0[_S1669])) == 2U)
                    {
                        _S1670 = found_5.xyz;
                    }
                    else
                    {
                        if((t_11 - passedT_1) < 2.0f)
                        {
                            return float4(passedRadiance_0, 0.0f);
                        }
                        else
                        {
                            float3 radiance_15 = found_5.xyz;
                            float hit_17 = travelled_2 + t_11 * _S1656;
                            if(hit_17 < _S1653)
                            {
                                passedRadiance_1 = max(radiance_15 - float3(GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1669].emissionRG_0), GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1669].emissionB_0).x) * (1.0f - hit_17 * hit_17 / (_S1653 * _S1653)), _S1663);
                            }
                            else
                            {
                                passedRadiance_1 = radiance_15;
                            }
                            return float4(passedRadiance_1, 0.0f);
                        }
                    }
                    passedT_2 = t_11;
                    passedRadiance_1 = _S1670;
                }
                else
                {
                    passedT_2 = passedT_1;
                    passedRadiance_1 = passedRadiance_0;
                }
                bool _S1671;
                if((next_4.x) < (next_4.y))
                {
                    _S1671 = (next_4.x) < (next_4.z);
                }
                else
                {
                    _S1671 = false;
                }
                if(_S1671)
                {
                    float _S1672 = next_4.x;
                    next_4[int(0)] = next_4[int(0)] + inverse_2.x;
                    voxel_12[int(0)] = voxel_12[int(0)] + _S1660.x;
                    t_12 = _S1672;
                }
                else
                {
                    if((next_4.y) < (next_4.z))
                    {
                        float _S1673 = next_4.y;
                        next_4[int(1)] = next_4[int(1)] + inverse_2.y;
                        voxel_12[int(1)] = voxel_12[int(1)] + _S1660.y;
                        t_12 = _S1673;
                    }
                    else
                    {
                        float _S1674 = next_4.z;
                        next_4[int(2)] = next_4[int(2)] + inverse_2.z;
                        voxel_12[int(2)] = voxel_12[int(2)] + _S1660.z;
                        t_12 = _S1674;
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
        if(!left_6)
        {
            break;
        }
        float travelled_3 = travelled_2 + t_10 * _S1656;
        clipIt_4 = clipIt_4 + 1U;
        travelled_2 = travelled_3;
    }
    return float4(0.0f, 0.0f, 0.0f, 1.0f);
}

float3 EnvironmentRadianceClear_0(int _S1675, float3 _S1676, float _S1677)
{
    return EnvironmentRadianceClearSunLit_0(_S1675, _S1676, _S1677).xyz;
}

float3 BackdropRadiance_0(int _S1678, float3 _S1679, out float3 _S1680)
{
    _S1680 = (float3)0.0f;
    if(!((gSetModelInstances_gEnvironment_0[_S1678].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadianceClear_0(_S1678, _S1679, 0.0f);
    }
    float3 d_15 = EnvironmentDirection_0(_S1679);
    _S1680 = SkySunDisk_0(_S1678, d_15);
    if((gSetModelInstances_gEnvironment_0[_S1678].skyMoonRadiance_0.w) > 0.0f)
    {
        _S1680 = _S1680 + SkyMoonDisk_0(_S1678, d_15);
    }
    _S1680 = _S1680 * gPushConstants_0.environmentIntensity_0;
    return (SkyGlow_0(_S1678, d_15) + SkyStars_0(_S1678, d_15)) * gPushConstants_0.environmentIntensity_0;
}

float3 EnvironmentRadianceWithoutLights_0(int _S1681, float3 _S1682)
{
    if(!((gSetModelInstances_gEnvironment_0[_S1681].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadiance_1(_S1681, _S1682, 1.0f / max(gSetModelInstances_gEnvironment_0[_S1681].levelCount_0 - 1.0f, 1.0f));
    }
    float3 disks_0;
    float3 _S1683 = BackdropRadiance_0(_S1681, _S1682, disks_0);
    if(Skipped_0(2048U))
    {
        return _S1683;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S1683;
    }
    float4 clouds_2 = CloudEnvironmentAt_0(_S1682, 0.0f);
    return _S1683 * clouds_2.w + clouds_2.xyz;
}

float3 EnvironmentRadianceSeenFrom_0(int _S1684, float3 _S1685, float _S1686)
{
    float3 fogLight_5;
    float3 fogTransmittance_4;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), _S1685, _S1686, 0.0f, 1.0f, fogLight_5, fogTransmittance_4);
    return EnvironmentRadianceWithoutLights_0(_S1684, _S1685) * fogTransmittance_4 + fogLight_5;
}

float3 EnvironmentRadianceSeenAt_0(int _S1687, float3 _S1688, float3 _S1689)
{
    if(!Skipped_0(4096U))
    {
        uint _S1690 = gPushConstants_0.frameIndex_0;
        float depth_11 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].surface_0.x - _S1689.y) * gPushConstants_0.metersPerUnit_0;
        bool _S1691;
        if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
        {
            _S1691 = depth_11 > 0.0f;
        }
        else
        {
            _S1691 = false;
        }
        if(_S1691)
        {
            return OceanEnvironmentAt_0(_S1690, int(0), depth_11, _S1688);
        }
    }
    return EnvironmentRadianceSeenFrom_0(_S1687, _S1688, _S1689.y);
}

float3 GiPixelReference_0(float3 position_66, float3 normal_54, float3 view_46)
{
    uint clipCount_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiData_0 last_4 = GiClip_0(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0 - 1U);
    float _S1692 = length(float3(last_4.volumeSize_0.xyz)) * last_4.volumeOrigin_0.w;
    float3 sum_7;
    if((abs(normal_54.y)) < 0.89999997615814209f)
    {
        sum_7 = cross(normal_54, float3(0.0f, 1.0f, 0.0f));
    }
    else
    {
        sum_7 = cross(normal_54, float3(1.0f, 0.0f, 0.0f));
    }
    float3 tangent_6 = normalize(sum_7);
    float3 _S1693 = cross(normal_54, tangent_6);
    uint kRays_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].referenceRayCount_0;
    uint hash_10 = ((asuint(position_66.x * 7919.0f) * 73856093U) ^ (asuint(position_66.y * 7919.0f) * 19349663U)) ^ (asuint(position_66.z * 7919.0f) * 83492791U);
    uint hash_11 = (hash_10 ^ (hash_10 >> int(16))) * 73244475U;
    float _S1694 = float(hash_11 & 65535U) / 6.5536e+04f * 6.2831854820251465f;
    float _S1695 = float(hash_11 >> int(16)) / 6.5536e+04f;
    float3 _S1696 = (float3)0.0f;
    uint rayFirst_1 = 0U;
    uint clipIt_5 = 0U;
    float remaining_2 = 1.0f;
    sum_7 = _S1696;
    for(;;)
    {
        bool _S1697;
        if(clipIt_5 < clipCount_3)
        {
            _S1697 = rayFirst_1 < kRays_0;
        }
        else
        {
            _S1697 = false;
        }
        if(_S1697)
        {
        }
        else
        {
            break;
        }
        uint _S1698 = clipIt_5 + 1U;
        bool _S1699 = _S1698 == clipCount_3;
        float weight_5;
        if(_S1699)
        {
            weight_5 = 1.0f;
        }
        else
        {
            weight_5 = GiClipWeight_0(GiClipViewAt_0(clipIt_5), position_66);
        }
        if(weight_5 <= 0.0f)
        {
            clipIt_5 = _S1698;
            continue;
        }
        uint rayEnd_0;
        if(_S1699)
        {
            rayEnd_0 = kRays_0;
        }
        else
        {
            rayEnd_0 = min(rayFirst_1 + uint(round(remaining_2 * weight_5 * float(kRays_0))), kRays_0);
        }
        float remaining_3 = remaining_2 * (1.0f - weight_5);
        if(rayEnd_0 <= rayFirst_1)
        {
            remaining_2 = remaining_3;
            clipIt_5 = _S1698;
            continue;
        }
        GiData_0 gi_17 = GiClip_0(clipIt_5);
        float3 _S1700 = GiReferenceOrigin_0(gi_17, position_66, normal_54, view_46);
        uint rayIt_1 = rayFirst_1;
        float3 sum_8 = sum_7;
        for(;;)
        {
            if(rayIt_1 < rayEnd_0)
            {
            }
            else
            {
                break;
            }
            float _S1701 = float(rayIt_1);
            float u_10 = frac((_S1701 + _S1695) / float(kRays_0));
            float r_13 = sqrt(u_10);
            float phi_1 = _S1701 * 2.3999631404876709f + _S1694;
            float3 direction_38 = normalize(tangent_6 * (r_13 * cos(phi_1)) + _S1693 * (r_13 * sin(phi_1)) + normal_54 * sqrt(max(1.0f - u_10, 0.0f)));
            GiRayHit_0 hit_18;
            bool _S1702 = GiTraceBvh_0(gi_17, _S1700, direction_38, _S1692, 0.0f, hit_18, false, -1.0f);
            float4 traced_5;
            if(_S1702)
            {
                traced_5 = hit_18.radiance_3;
            }
            else
            {
                float4 _S1703 = GiMarch_0(gi_17, _S1700, direction_38, _S1692, false, 0.0f);
                traced_5 = _S1703;
            }
            float3 sum_9 = sum_8 + (traced_5.xyz + traced_5.w * EnvironmentRadianceSeenAt_0(int(0), direction_38, _S1700));
            rayIt_1 = rayIt_1 + 1U;
            sum_8 = sum_9;
        }
        rayFirst_1 = rayEnd_0;
        remaining_2 = remaining_3;
        sum_7 = sum_8;
        clipIt_5 = _S1698;
    }
    return sum_7 / float(kRays_0);
}

float3 DebugClipColor_0(uint level_15)
{
    switch(level_15)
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

struct GiSeen_0
{
    uint  masks_0[int(2)];
};

GiSeen_0 GiSeenNone_0()
{
    GiSeen_0 seen_11;
    seen_11.masks_0[int(0)] = 0U;
    seen_11.masks_0[int(1)] = 0U;
    return seen_11;
}

bool GiSidesHas_0(GiSeen_0 seen_12, GiClipView_0 clip_19)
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
            uint _S1704 = slotIt_0;
            bool _S1705;
            if(((seen_12.masks_0[slotIt_0]) & 536870912U) != 0U)
            {
                _S1705 = (((seen_12.masks_0[_S1704]) >> 27U) & 3U) == ((clip_19.level_1) & 3U);
            }
            else
            {
                _S1705 = false;
            }
            has_0 = _S1705;
        }
        slotIt_0 = slotIt_0 + 1U;
    }
    return has_0;
}

struct GiSample_0
{
    float4 r_14;
    float4 g_1;
    float4 b_7;
    float4 z_4;
    float4 last_5;
    bool valid_3;
    bool inside_3;
    float held_3;
};

GiSample_0 GiSampleClipAt_0(GiClipView_0 gi_18, float3 coordinate_3)
{
    float3 _S1706 = coordinate_3;
    float3 _S1707 = float3(gi_18.volumeSize_1.xyz);
    _S1706[int(0)] = clamp(coordinate_3.x, 0.5f, _S1707.x - 0.5f) + float(gi_18.volumeImageX_1);
    _S1706[int(2)] = clamp(_S1706.z, 0.5f, _S1707.z - 0.5f) + float(gi_18.volumeImage_1.w);
    float3 uvw_2 = _S1706 / float3(gi_18.volumeImage_1.xyz);
    GiSample_0 result_15;
    float4 _S1708 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_2, 0.0f);
    result_15.last_5 = _S1708;
    float weight_6 = _S1708.w;
    bool _S1709 = weight_6 > 1.00000001168609742e-07f;
    result_15.valid_3 = _S1709;
    float scale_4;
    if(_S1709)
    {
        scale_4 = 1.0f / weight_6;
    }
    else
    {
        scale_4 = 0.0f;
    }
    result_15.r_14 = gSetGlobalTextures_gGiVolumes_0[int(0)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_2, 0.0f) * scale_4;
    result_15.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_2, 0.0f) * scale_4;
    result_15.b_7 = gSetGlobalTextures_gGiVolumes_0[int(2)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_2, 0.0f) * scale_4;
    result_15.z_4 = gSetGlobalTextures_gGiVolumes_0[int(3)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_2, 0.0f) * scale_4;
    result_15.last_5 = float4(result_15.last_5.xyz * scale_4, weight_6);
    result_15.inside_3 = true;
    result_15.held_3 = 1.0f;
    return result_15;
}

float3 GiSidesTap_0(GiClipView_0 clip_20, float3 position_67, float3 normal_55)
{
    float _S1710 = clip_20.volumeOrigin_1.w;
    return clamp((position_67 + normal_55 * (0.5f * _S1710) - clip_20.volumeOrigin_1.xyz) / _S1710, (float3)0.5f, float3(clip_20.volumeSize_1.xyz) - 0.5f) - 0.5f;
}

int3 GiSidesStep_0(uint step_3)
{
    if(step_3 == 0U)
    {
        return int3(int(0), int(0), int(0));
    }
    uint _S1711 = step_3 - 1U;
    uint axis_3 = _S1711 >> int(1);
    int3 _S1712 = int3(int(axis_3 == 0U), int(axis_3 == 1U), int(axis_3 == 2U));
    int _S1713;
    if((_S1711 & 1U) == 0U)
    {
        _S1713 = int(1);
    }
    else
    {
        _S1713 = int(-1);
    }
    return _S1712 * _S1713;
}

uint GiSidesHidden_0(GiClipView_0 clip_21, float3 coordinate_4, float3 position_68, float3 normal_56, GiSeen_0 seen_13, out int3 step_4)
{
    bool _S1714;
    int3 _S1715 = int3(int(0), int(0), int(0));
    step_4 = _S1715;
    if(((seen_13.masks_0[int(0)]) | (seen_13.masks_0[int(1)])) == 0U)
    {
        return 0U;
    }
    uint mask_4 = 0U;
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
        uint _S1716 = slotIt_1;
        if(((seen_13.masks_0[slotIt_1]) & 536870912U) != 0U)
        {
            _S1714 = (((seen_13.masks_0[_S1716]) >> 27U) & 3U) == ((clip_21.level_1) & 3U);
        }
        else
        {
            _S1714 = false;
        }
        if(_S1714)
        {
            mask_4 = seen_13.masks_0[_S1716];
        }
        slotIt_1 = slotIt_1 + 1U;
    }
    if(mask_4 == 0U)
    {
        _S1714 = true;
    }
    else
    {
        _S1714 = (mask_4 & 16384U) != 0U;
    }
    if(_S1714)
    {
        return 0U;
    }
    float3 tap_1 = GiSidesTap_0(clip_21, position_68, normal_56);
    int3 first_10 = int3(floor(tap_1));
    int3 first_11 = first_10 + select((first_10 & int(1)) != int3(int((mask_4 >> 8U) & 1U), int((mask_4 >> 9U) & 1U), int((mask_4 >> 10U) & 1U)), select((tap_1 - float3(first_10)) < 0.5f, int3(int(-1), int(-1), int(-1)), int3(int(1), int(1), int(1))), _S1715);
    int3 _S1717 = GiSidesStep_0((mask_4 >> 11U) & 7U);
    step_4 = _S1717;
    int3 first_12 = first_11 + _S1717;
    float3 lookup_0 = clamp(coordinate_4 + float3(_S1717), (float3)0.5f, float3(clip_21.volumeSize_1.xyz) - 0.5f) - 0.5f;
    int3 _S1718 = int3(floor(lookup_0));
    float3 _S1719 = lookup_0 - float3(_S1718);
    uint cornerIt_5 = 0U;
    uint hidden_3 = 0U;
    for(;;)
    {
        if(cornerIt_5 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_4 = int3(int(cornerIt_5 & 1U), int((cornerIt_5 >> int(1)) & 1U), int(cornerIt_5 >> int(2)));
        int3 offset_9 = _S1718 + corner_4 - first_12;
        if(any(offset_9 < int(0)))
        {
            _S1714 = true;
        }
        else
        {
            _S1714 = any(offset_9 > int(1));
        }
        uint hidden_4;
        if(_S1714)
        {
            float3 share_14 = lerp(1.0f - _S1719, _S1719, float3(corner_4));
            if((share_14.x * share_14.y * share_14.z) < 0.03125f)
            {
                hidden_4 = hidden_3 | (1U << cornerIt_5);
            }
            else
            {
                hidden_4 = hidden_3;
            }
            cornerIt_5 = cornerIt_5 + 1U;
            hidden_3 = hidden_4;
            continue;
        }
        if((mask_4 & (1U << uint(offset_9.x + offset_9.y * int(2) + offset_9.z * int(4)))) == 0U)
        {
            hidden_4 = hidden_3 | (1U << cornerIt_5);
        }
        else
        {
            hidden_4 = hidden_3;
        }
        cornerIt_5 = cornerIt_5 + 1U;
        hidden_3 = hidden_4;
    }
    return hidden_3;
}

float3 GiFacingAxis_0(uint facing_1)
{
    float3 axis_4 = (float3)0.0f;
    uint _S1720 = facing_1 >> int(1);
    float _S1721;
    if((facing_1 & 1U) != 0U)
    {
        _S1721 = -1.0f;
    }
    else
    {
        _S1721 = 1.0f;
    }
    axis_4[_S1720] = _S1721;
    return axis_4;
}

bool GiVoxelBetweenSides_0(GiVoxel_0 voxel_13)
{
    return ((((voxel_13.emissionB_0) >> 19U) & ((voxel_13.emissionB_0) >> 25U)) & 63U) != 0U;
}

bool GiVoxelSided_0(GiVoxel_0 voxel_14, bool sheets_0)
{
    bool _S1722;
    if(((voxel_14.normal_0) & 2147483648U) != 0U)
    {
        if(GiVoxelBetweenSides_0(voxel_14))
        {
            _S1722 = true;
        }
        else
        {
            if(sheets_0)
            {
                _S1722 = ((voxel_14.emissionB_0) & 262144U) != 0U;
            }
            else
            {
                _S1722 = false;
            }
        }
    }
    else
    {
        _S1722 = false;
    }
    return _S1722;
}

uint GiFarSides_0(GiClipView_0 gi_19, float3 coordinate_5, float3 normal_57, float3 surface_16)
{
    bool _S1723;
    uint3 size_12 = gi_19.volumeSize_1.xyz;
    float3 tap_2 = clamp(coordinate_5, (float3)0.5f, float3(size_12) - 0.5f) - 0.5f;
    int3 _S1724 = int3(floor(tap_2));
    float3 _S1725 = tap_2 - float3(_S1724);
    bool _S1726 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheThin_0) > 1U;
    uint cornerIt_6 = 0U;
    uint far_2 = 0U;
    for(;;)
    {
        if(cornerIt_6 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_5 = int3(int(cornerIt_6 & 1U), int((cornerIt_6 >> int(1)) & 1U), int(cornerIt_6 >> int(2)));
        float3 share_15 = lerp(1.0f - _S1725, _S1725, float3(corner_5));
        int3 at_37 = _S1724 + corner_5;
        bool _S1727;
        if((share_15.x * share_15.y * share_15.z) <= 0.0f)
        {
            _S1727 = true;
        }
        else
        {
            _S1727 = !GiInside_0(at_37, size_12);
        }
        if(_S1727)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        GiVoxel_0 voxel_15 = gSetModelInstances_gGiVoxels_0[gi_19.voxelFirst_1 + GiVoxelIndex_0(uint3(at_37), size_12)];
        float3 _S1728 = float3(at_37) + 0.5f;
        float3 offset_10 = coordinate_5 - _S1728;
        uint _S1729 = ((gSetModelInstances_gGiVoxels_0[gi_19.voxelFirst_1 + GiVoxelIndex_0(uint3(at_37), size_12)].emissionB_0) >> 19U) & 63U;
        bool behind_3 = false;
        uint facingIt_0 = 0U;
        for(;;)
        {
            bool _S1730;
            if(facingIt_0 < 6U)
            {
                _S1730 = _S1729 != 0U;
            }
            else
            {
                _S1730 = false;
            }
            if(_S1730)
            {
            }
            else
            {
                break;
            }
            if(behind_3)
            {
                behind_3 = true;
            }
            else
            {
                if((_S1729 & (1U << facingIt_0)) != 0U)
                {
                    _S1723 = (dot(offset_10, GiFacingAxis_0(facingIt_0))) < -0.5f;
                }
                else
                {
                    _S1723 = false;
                }
                behind_3 = _S1723;
            }
            facingIt_0 = facingIt_0 + 1U;
        }
        if(behind_3)
        {
            if(((voxel_15.normal_0) & 2147483648U) != 0U)
            {
                _S1723 = (dot(GiVoxelNormal_0(voxel_15.normal_0), normal_57)) >= 0.5f;
            }
            else
            {
                _S1723 = false;
            }
            _S1723 = !_S1723;
        }
        else
        {
            _S1723 = false;
        }
        uint far_3;
        if(_S1723)
        {
            far_3 = far_2 | (1U << cornerIt_6);
        }
        else
        {
            far_3 = far_2;
        }
        if(!GiVoxelSided_0(voxel_15, _S1726))
        {
            far_2 = far_3;
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        float3 voxelNormal_0 = GiVoxelNormal_0(voxel_15.normal_0);
        bool _S1731;
        if((dot(offset_10, voxelNormal_0) - GiVoxelPlane_0(voxel_15.normal_0)) < -0.03125f)
        {
            _S1731 = true;
        }
        else
        {
            if((dot(voxelNormal_0, normal_57)) < -0.5f)
            {
                _S1731 = (dot(_S1728 - surface_16, normal_57)) < 0.0f;
            }
            else
            {
                _S1731 = false;
            }
        }
        uint far_4;
        if(_S1731)
        {
            far_4 = far_3 | (1U << cornerIt_6);
        }
        else
        {
            far_4 = far_3;
        }
        far_2 = far_4;
        cornerIt_6 = cornerIt_6 + 1U;
    }
    return far_2;
}

GiSample_0 GiSampleClipWithout_0(GiClipView_0 gi_20, float3 coordinate_6, uint without_0)
{
    uint3 size_13 = gi_20.volumeSize_1.xyz;
    float3 tap_3 = clamp(coordinate_6, (float3)0.5f, float3(size_13) - 0.5f) - 0.5f;
    int3 _S1732 = int3(floor(tap_3));
    float3 _S1733 = tap_3 - float3(_S1732);
    float4  sum_10[int(5)];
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
        sum_10[volumeIt_0] = (float4)0.0f;
        volumeIt_0 = volumeIt_0 + 1U;
    }
    uint cornerIt_7 = 0U;
    float kept_18 = 0.0f;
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
        float3 share_16 = lerp(1.0f - _S1733, _S1733, float3(corner_6));
        int3 at_38 = _S1732 + corner_6;
        float weight_7 = share_16.x * share_16.y * share_16.z;
        bool _S1734;
        if((without_0 & (1U << cornerIt_7)) != 0U)
        {
            _S1734 = true;
        }
        else
        {
            _S1734 = weight_7 <= 0.0f;
        }
        bool _S1735;
        if(_S1734)
        {
            _S1735 = true;
        }
        else
        {
            _S1735 = !GiInside_0(at_38, size_13);
        }
        if(_S1735)
        {
            cornerIt_7 = cornerIt_7 + 1U;
            continue;
        }
        float kept_19 = kept_18 + weight_7;
        int4 _S1736 = int4(at_38.x + int(gi_20.volumeImageX_1), at_38.y, at_38.z + int(gi_20.volumeImage_1.w), int(0));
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
            sum_10[volumeIt_0] = sum_10[volumeIt_0] + weight_7 * gSetGlobalTextures_gGiVolumes_0[volumeIt_0].Load(_S1736);
            volumeIt_0 = volumeIt_0 + 1U;
        }
        kept_18 = kept_19;
        cornerIt_7 = cornerIt_7 + 1U;
    }
    float weight_8 = sum_10[int(4)].w;
    GiSample_0 result_16;
    bool _S1737 = weight_8 > 1.00000001168609742e-07f;
    result_16.valid_3 = _S1737;
    float scale_5;
    if(_S1737)
    {
        scale_5 = 1.0f / weight_8;
    }
    else
    {
        scale_5 = 0.0f;
    }
    result_16.r_14 = sum_10[int(0)] * scale_5;
    result_16.g_1 = sum_10[int(1)] * scale_5;
    result_16.b_7 = sum_10[int(2)] * scale_5;
    result_16.z_4 = sum_10[int(3)] * scale_5;
    float3 _S1738 = sum_10[int(4)].xyz * scale_5;
    if(result_16.valid_3)
    {
        kept_18 = weight_8 / kept_18;
    }
    else
    {
        kept_18 = 0.0f;
    }
    result_16.last_5 = float4(_S1738, kept_18);
    result_16.inside_3 = true;
    result_16.held_3 = 1.0f;
    return result_16;
}

GiSample_0 GiSampleClip_0(GiClipView_0 gi_21, float3 position_69, float3 normal_58, float3 bias_1, bool sides_0, GiSeen_0 seen_14)
{
    float _S1739 = gi_21.volumeOrigin_1.w;
    float3 _S1740 = gi_21.volumeOrigin_1.xyz;
    float3 coordinate_7 = (position_69 + bias_1 * _S1739 - _S1740) / _S1739;
    GiSample_0 result_17 = GiSampleClipAt_0(gi_21, coordinate_7);
    GiSample_0 result_18;
    if(sides_0)
    {
        int3 step_5;
        uint far_5 = GiSidesHidden_0(gi_21, coordinate_7, position_69, normal_58, seen_14, step_5);
        bool stepped_0 = any(step_5 != int(0));
        float3 coordinate_8 = coordinate_7 + float3(step_5);
        bool _S1741;
        if((result_17.last_5.z) > 0.0f)
        {
            _S1741 = true;
        }
        else
        {
            _S1741 = stepped_0;
        }
        uint far_6;
        if(_S1741)
        {
            far_6 = far_5 | (GiFarSides_0(gi_21, coordinate_8, normal_58, (position_69 - _S1740) / _S1739 + float3(step_5)));
        }
        else
        {
            far_6 = far_5;
        }
        if(far_6 != 0U)
        {
            _S1741 = true;
        }
        else
        {
            _S1741 = stepped_0;
        }
        if(_S1741)
        {
            result_18 = GiSampleClipWithout_0(gi_21, coordinate_8, far_6);
        }
        else
        {
            result_18 = result_17;
        }
    }
    else
    {
        result_18 = result_17;
    }
    return result_18;
}

float GiYoung_0(float marks_0)
{
    return saturate((marks_0 - 65.0f) / 4031.0f);
}

GiSample_0 GiSampleAt_0(float3 position_70, float3 normal_59, float3 bias_2, GiSeen_0 seen_15)
{
    GiSample_0 none_0;
    float4 _S1742 = (float4)0.0f;
    none_0.r_14 = _S1742;
    none_0.g_1 = _S1742;
    none_0.b_7 = _S1742;
    none_0.z_4 = _S1742;
    none_0.last_5 = _S1742;
    none_0.valid_3 = false;
    none_0.inside_3 = false;
    none_0.held_3 = 0.0f;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return none_0;
    }
    uint _S1743 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiSample_0 result_19 = none_0;
    bool _S1744 = (((seen_15.masks_0[int(0)]) | (seen_15.masks_0[int(1)])) & 536870912U) != 0U;
    uint clipIt_6 = 0U;
    float remaining_4 = 1.0f;
    float unheld_0 = 1.0f;
    float covered_2 = 0.0f;
    for(;;)
    {
        bool _S1745;
        if(clipIt_6 < _S1743)
        {
            _S1745 = remaining_4 > 0.0f;
        }
        else
        {
            _S1745 = false;
        }
        if(_S1745)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_22 = GiClipViewAt_0(clipIt_6);
        float weight_9 = GiClipWeight_0(clip_22, position_70);
        if(weight_9 <= 0.0f)
        {
            clipIt_6 = clipIt_6 + 1U;
            continue;
        }
        none_0.inside_3 = true;
        float unheld_1 = unheld_0 - unheld_0 * weight_9;
        bool _S1746;
        if(_S1744)
        {
            _S1746 = covered_2 > 0.0f;
        }
        else
        {
            _S1746 = false;
        }
        bool _S1747;
        if(_S1746)
        {
            _S1747 = !GiSidesHas_0(seen_15, clip_22);
        }
        else
        {
            _S1747 = false;
        }
        if(_S1747)
        {
            unheld_0 = unheld_1;
            clipIt_6 = clipIt_6 + 1U;
            continue;
        }
        GiSample_0 sample_5 = GiSampleClip_0(clip_22, position_70, normal_59, bias_2, true, seen_15);
        if(!sample_5.valid_3)
        {
            remaining_4 = remaining_4 - remaining_4 * weight_9;
            unheld_0 = unheld_1;
            clipIt_6 = clipIt_6 + 1U;
            continue;
        }
        float share_17 = remaining_4 * weight_9 * (1.0f - GiYoung_0(sample_5.last_5.z));
        float remaining_5 = remaining_4 - share_17;
        result_19.r_14 = result_19.r_14 + share_17 * sample_5.r_14;
        result_19.g_1 = result_19.g_1 + share_17 * sample_5.g_1;
        result_19.b_7 = result_19.b_7 + share_17 * sample_5.b_7;
        result_19.z_4 = result_19.z_4 + share_17 * sample_5.z_4;
        result_19.last_5 = result_19.last_5 + share_17 * sample_5.last_5;
        float covered_3 = covered_2 + share_17;
        remaining_4 = remaining_5;
        unheld_0 = unheld_1;
        covered_2 = covered_3;
        clipIt_6 = clipIt_6 + 1U;
    }
    float _S1748 = 1.0f - unheld_0;
    none_0.held_3 = _S1748;
    if(covered_2 <= 0.0f)
    {
        return none_0;
    }
    float scale_6 = 1.0f / covered_2;
    result_19.r_14 = result_19.r_14 * scale_6;
    result_19.g_1 = result_19.g_1 * scale_6;
    result_19.b_7 = result_19.b_7 * scale_6;
    result_19.z_4 = result_19.z_4 * scale_6;
    result_19.last_5 = result_19.last_5 * scale_6;
    result_19.valid_3 = true;
    result_19.inside_3 = true;
    result_19.held_3 = _S1748;
    return result_19;
}

GiSample_0 GiSampleAt_1(float3 position_71, float3 normal_60, GiSeen_0 seen_16)
{
    return GiSampleAt_0(position_71, normal_60, normal_60 * 1.5f, seen_16);
}

float3 GiEvaluate_0(GiSample_0 sample_6, float3 direction_39)
{
    float3 w_2 = direction_39 * direction_39;
    float3 x_8;
    if((direction_39.x) >= 0.0f)
    {
        x_8 = float3(sample_6.r_14.x, sample_6.g_1.x, sample_6.b_7.x);
    }
    else
    {
        x_8 = float3(sample_6.r_14.y, sample_6.g_1.y, sample_6.b_7.y);
    }
    float3 y_5;
    if((direction_39.y) >= 0.0f)
    {
        y_5 = float3(sample_6.r_14.z, sample_6.g_1.z, sample_6.b_7.z);
    }
    else
    {
        y_5 = float3(sample_6.r_14.w, sample_6.g_1.w, sample_6.b_7.w);
    }
    float3 z_5;
    if((direction_39.z) >= 0.0f)
    {
        z_5 = float3(sample_6.z_4.x, sample_6.z_4.z, sample_6.last_5.x);
    }
    else
    {
        z_5 = float3(sample_6.z_4.y, sample_6.z_4.w, sample_6.last_5.y);
    }
    return max(w_2.x * x_8 + w_2.y * y_5 + w_2.z * z_5, (float3)0.0f);
}

float3 GiClipDebug_0(float3 position_72, float3 normal_61, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    uint clipCount_4 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    float3 _S1749 = (float3)0.0f;
    uint finest_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_7 = 0U;
    float remaining_6 = 1.0f;
    float3 color_18 = _S1749;
    for(;;)
    {
        bool _S1750;
        if(clipIt_7 < clipCount_4)
        {
            _S1750 = remaining_6 > 0.0f;
        }
        else
        {
            _S1750 = false;
        }
        if(_S1750)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_23 = GiClipViewAt_0(clipIt_7);
        float weight_10 = GiClipWeight_0(clip_23, position_72);
        if(weight_10 <= 0.0f)
        {
            clipIt_7 = clipIt_7 + 1U;
            continue;
        }
        uint finest_2;
        if(finest_1 == clipCount_4)
        {
            finest_2 = clipIt_7;
        }
        else
        {
            finest_2 = finest_1;
        }
        float3 color_19 = color_18 + remaining_6 * weight_10 * DebugClipColor_0(clip_23.level_1);
        float remaining_7 = remaining_6 * (1.0f - weight_10);
        finest_1 = finest_2;
        remaining_6 = remaining_7;
        color_18 = color_19;
        clipIt_7 = clipIt_7 + 1U;
    }
    if(!grid_0)
    {
        if(finest_1 == clipCount_4)
        {
            color_18 = (float3)0.019999999552965164f;
        }
        return color_18;
    }
    GiSample_0 sample_7 = GiSampleAt_1(position_72, normal_61, GiSeenNone_0());
    float3 irradiance_2;
    if(sample_7.valid_3)
    {
        irradiance_2 = GiEvaluate_0(sample_7, normal_61);
    }
    else
    {
        irradiance_2 = (float3)-1.0f;
    }
    if(finest_1 == clipCount_4)
    {
        return irradiance_2;
    }
    GiClipView_0 clip_24 = GiClipViewAt_0(finest_1);
    float3 coordinate_9 = (position_72 - clip_24.volumeOrigin_1.xyz) / clip_24.volumeOrigin_1.w;
    float3 across_12 = step(abs(normal_61), (float3)0.89999997615814209f);
    bool onVoxel_0 = any(select((abs(frac(coordinate_9 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_12, _S1749) > 0.0f);
    float3 _S1751 = max(irradiance_2, _S1749);
    if(any(select((abs(frac(coordinate_9 / clip_24.probeSpacing_0) - 0.5f) * clip_24.probeSpacing_0) < 0.079999998211860657f, across_12, _S1749) > 0.0f))
    {
        return (float3)1.0f;
    }
    if(onVoxel_0)
    {
        return lerp(_S1751, DebugClipColor_0(GiClipViewAt_0(finest_1).level_1), (float3)0.60000002384185791f);
    }
    return irradiance_2;
}

int3 GiProbeBase_0(GiData_0 gi_22, float3 position_73, out float3 fraction_0)
{
    float3 coordinate_10 = (position_73 - gi_22.probeOrigin_0.xyz) / gi_22.probeOrigin_0.w - 0.5f;
    int3 _S1752 = int3(floor(coordinate_10));
    fraction_0 = coordinate_10 - float3(_S1752);
    return _S1752;
}

uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}

float3 GiProbesDebug_0(float3 position_74, float3 normal_62)
{
    uint _S1753 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_8 = 0U;
    for(;;)
    {
        if(clipIt_8 < _S1753)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_23 = GiClip_0(clipIt_8);
        float3 coordinate_11 = GiVoxelCoordinate_0(gi_23, position_74, 0U);
        bool _S1754;
        if(any(coordinate_11 < 0.0f))
        {
            _S1754 = true;
        }
        else
        {
            _S1754 = any(coordinate_11 >= float3(GiLevelSize_0(gi_23, 0U)));
        }
        if(_S1754)
        {
            clipIt_8 = clipIt_8 + 1U;
            continue;
        }
        float3 fraction_1;
        int3 _S1755 = GiProbeBase_0(gi_23, position_74, fraction_1);
        float3 _S1756 = normal_62 * normal_62;
        float3 _S1757 = (float3)0.0f;
        uint cornerIt_8 = 0U;
        float3 result_20 = _S1757;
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
            float3 weights_15 = select(offset_11 != int(0), fraction_1, 1.0f - fraction_1);
            uint first_13 = (gi_23.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1755 + offset_11, (int3)int(0), int3(gi_23.probeSize_0.xyz) - int(1))), gi_23.probeSize_0)) * 6U;
            float _S1758 = _S1756.x;
            float3 _S1759;
            if((normal_62.x) >= 0.0f)
            {
                _S1759 = gSetModelInstances_gGiIrradiance_0[first_13].xyz;
            }
            else
            {
                _S1759 = gSetModelInstances_gGiIrradiance_0[first_13 + 1U].xyz;
            }
            float3 _S1760 = _S1758 * _S1759;
            float _S1761 = _S1756.y;
            float3 _S1762;
            if((normal_62.y) >= 0.0f)
            {
                _S1762 = gSetModelInstances_gGiIrradiance_0[first_13 + 2U].xyz;
            }
            else
            {
                _S1762 = gSetModelInstances_gGiIrradiance_0[first_13 + 3U].xyz;
            }
            float3 _S1763 = _S1760 + _S1761 * _S1762;
            float _S1764 = _S1756.z;
            float3 _S1765;
            if((normal_62.z) >= 0.0f)
            {
                _S1765 = gSetModelInstances_gGiIrradiance_0[first_13 + 4U].xyz;
            }
            else
            {
                _S1765 = gSetModelInstances_gGiIrradiance_0[first_13 + 5U].xyz;
            }
            float3 result_21 = result_20 + weights_15.x * weights_15.y * weights_15.z * max(_S1763 + _S1764 * _S1765, _S1757);
            cornerIt_8 = cornerIt_8 + 1U;
            result_20 = result_21;
        }
        return result_20;
    }
    return (float3)-1.0f;
}

float3 GiProbeLatticePosition_0(GiData_0 gi_24, uint3 probe_1)
{
    return gi_24.probeOrigin_0.xyz + (float3(probe_1) + 0.5f) * gi_24.probeOrigin_0.w;
}

float3 GiProbeOffset_0(uint offsetIndex_0)
{
    if(offsetIndex_0 == 4294967295U)
    {
        return (float3)0.0f;
    }
    uint first_14 = offsetIndex_0 * 6U;
    return float3(gSetModelInstances_gGiIrradiance_0[first_14 + 2U].w, gSetModelInstances_gGiIrradiance_0[first_14 + 3U].w, gSetModelInstances_gGiIrradiance_0[first_14 + 4U].w);
}

float3 GiProbePosition_0(GiData_0 gi_25, uint3 probe_2, uint offsetIndex_1)
{
    return GiProbeLatticePosition_0(gi_25, probe_2) + GiProbeOffset_0(offsetIndex_1);
}

int2 GiDepthTexelWrap_0(int2 texel_5)
{
    int2 _S1766 = texel_5;
    bool _S1767;
    if((texel_5.x) < int(0))
    {
        _S1767 = true;
    }
    else
    {
        _S1767 = (_S1766.x) >= int(16);
    }
    int _S1768;
    if(_S1767)
    {
        if((_S1766.x) < int(0))
        {
            _S1768 = int(-1) - _S1766.x;
        }
        else
        {
            _S1768 = int(31) - _S1766.x;
        }
        _S1766[int(0)] = _S1768;
        _S1766[int(1)] = int(15) - _S1766.y;
    }
    if((_S1766.y) < int(0))
    {
        _S1767 = true;
    }
    else
    {
        _S1767 = (_S1766.y) >= int(16);
    }
    if(_S1767)
    {
        if((_S1766.y) < int(0))
        {
            _S1768 = int(-1) - _S1766.y;
        }
        else
        {
            _S1768 = int(31) - _S1766.y;
        }
        _S1766[int(1)] = _S1768;
        _S1766[int(0)] = int(15) - _S1766.x;
    }
    return _S1766;
}

struct GiDepthTaps_0
{
    uint  texel_6[int(4)];
    float  weight_11[int(4)];
};

GiDepthTaps_0 GiDepthTapsAt_0(float3 direction_40)
{
    float2 st_4 = (GiOctahedral_0(direction_40) * 0.5f + 0.5f) * 16.0f - 0.5f;
    int2 _S1769 = int2(floor(st_4));
    float2 _S1770 = st_4 - float2(_S1769);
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
        int2 texel_7 = GiDepthTexelWrap_0(_S1769 + offset_12);
        float2 weights_16 = select(offset_12 != int(0), _S1770, 1.0f - _S1770);
        taps_2.texel_6[cornerIt_9] = uint(texel_7.y) * 16U + uint(texel_7.x);
        taps_2.weight_11[cornerIt_9] = weights_16.x * weights_16.y;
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
    float _S1771 = spread_14 * spread_14 + mean_2 * mean_2;
    float _S1772;
    if(mean_2 < 0.0f)
    {
        _S1772 = - nearest_0;
    }
    else
    {
        _S1772 = nearest_0;
    }
    return float3(mean_2, _S1771, _S1772);
}

float3 GiProbeStateDebug_0(float3 position_75, float3 normal_63)
{
    uint _S1773 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_9 = 0U;
    for(;;)
    {
        if(clipIt_9 < _S1773)
        {
        }
        else
        {
            break;
        }
        if((GiClipWeight_0(GiClipViewAt_0(clipIt_9), position_75)) <= 0.0f)
        {
            clipIt_9 = clipIt_9 + 1U;
            continue;
        }
        GiData_0 gi_26 = GiClip_0(clipIt_9);
        float _S1774 = gi_26.probeOrigin_0.w;
        float _S1775 = gi_26.volumeOrigin_0.w;
        float3 _S1776 = position_75 + normal_63 * max(0.20000000298023224f * _S1774, _S1775);
        float3 fraction_2;
        int3 _S1777 = GiProbeBase_0(gi_26, position_75, fraction_2);
        float3 _S1778 = (float3)0.0f;
        uint cornerIt_10 = 0U;
        float3 result_22 = _S1778;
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
            uint3 _S1779 = uint3(clamp(_S1777 + offset_13, (int3)int(0), int3(gi_26.probeSize_0.xyz) - int(1)));
            float3 weights_17 = select(offset_13 != int(0), fraction_2, 1.0f - fraction_2);
            float weight_12 = weights_17.x * weights_17.y * weights_17.z;
            uint probeIndex_0 = gi_26.probeFirst_0 + GiProbeIndex_0(_S1779, gi_26.probeSize_0);
            float3 probePosition_0 = GiProbePosition_0(gi_26, _S1779, probeIndex_0);
            float inside_4;
            if((gSetModelInstances_gGiIrradiance_0[probeIndex_0 * 6U + 5U].w) > 0.25f)
            {
                inside_4 = 1.0f;
            }
            else
            {
                inside_4 = 0.0f;
            }
            float3 toProbe_0 = probePosition_0 - _S1776;
            uint state_1;
            float nearest_1;
            float empty_0;
            bool _S1780;
            bool _S1781;
            if(GiTracesBvh_0(gi_26))
            {
                if((dot(toProbe_0, normal_63)) < 0.0f)
                {
                    cornerIt_10 = cornerIt_10 + 1U;
                    continue;
                }
                float3 toPoint_5 = position_75 + normal_63 * (0.5f * _S1775) - probePosition_0;
                float pointDistance_0 = length(toPoint_5);
                BvhHit_0 hit_19 = GiTraceTriangles_0(gi_26, probePosition_0, toPoint_5 / max(pointDistance_0, 9.99999997475242708e-07f), max(pointDistance_0 - 0.05000000074505806f * _S1775, 0.0f), false, false, false);
                bool _S1782 = !BvhHitSomething_0(hit_19);
                if(_S1782)
                {
                    _S1780 = !hit_19.capped_0;
                }
                else
                {
                    _S1780 = false;
                }
                bool _S1783;
                if(_S1780)
                {
                    state_1 = 0U;
                }
                else
                {
                    if(_S1782)
                    {
                        _S1781 = true;
                    }
                    else
                    {
                        _S1781 = hit_19.frontFace_0;
                    }
                    if(_S1781)
                    {
                        _S1783 = true;
                    }
                    else
                    {
                        _S1783 = ((hit_19.flags_3) & 1U) != 0U;
                    }
                    if(_S1783)
                    {
                        clipIt_9 = 1U;
                    }
                    else
                    {
                        clipIt_9 = 2U;
                    }
                    state_1 = clipIt_9;
                }
                bool _S1784 = inside_4 == 0.0f;
                if(_S1784)
                {
                    _S1781 = state_1 == 2U;
                }
                else
                {
                    _S1781 = false;
                }
                if(_S1781)
                {
                    nearest_1 = 1.0f;
                }
                else
                {
                    nearest_1 = 0.0f;
                }
                if(_S1784)
                {
                    _S1783 = state_1 == 1U;
                }
                else
                {
                    _S1783 = false;
                }
                if(_S1783)
                {
                    empty_0 = 1.0f;
                }
                else
                {
                    empty_0 = 0.0f;
                }
                result_22 = result_22 + weight_12 * float3(inside_4, nearest_1, empty_0);
                cornerIt_10 = cornerIt_10 + 1U;
                continue;
            }
            float distance_12 = length(toProbe_0);
            GiDepthTaps_0 _S1785 = GiDepthTapsAt_0(- toProbe_0 / max(distance_12, 9.99999997475242708e-07f));
            float2 _S1786 = (float2)0.0f;
            nearest_1 = 1.0e+09f;
            state_1 = 0U;
            float2 moments_1 = _S1786;
            for(;;)
            {
                if(state_1 < 4U)
                {
                }
                else
                {
                    break;
                }
                float3 tap_4 = GiUnpackDepth_0(gSetModelInstances_gGiProbeDepth_0[gi_26.depthFirst_0 + (probeIndex_0 - gi_26.probeFirst_0) * 256U + _S1785.texel_6[state_1]]);
                float2 moments_2 = moments_1 + _S1785.weight_11[state_1] * float2(abs(tap_4.x), tap_4.y);
                float _S1787 = min(nearest_1, abs(tap_4.z));
                uint _S1788 = state_1 + 1U;
                nearest_1 = _S1787;
                state_1 = _S1788;
                moments_1 = moments_2;
            }
            float _S1789 = moments_1.x;
            if(_S1789 < 0.0010000000474974513f)
            {
                empty_0 = 1.0f;
            }
            else
            {
                empty_0 = 0.0f;
            }
            float d_16 = distance_12 / _S1774;
            float variance_3 = max(moments_1.y - _S1789 * _S1789, 0.0f) + 9.9999997473787516e-05f;
            float visibility_0;
            if(d_16 > _S1789)
            {
                float delta_1 = d_16 - _S1789;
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
                visibility_2 = visibility_0 * (1.0f - smoothstep(nearest_1 * 1.5f + 0.10000000149011612f, nearest_1 * 2.0f + 0.20000000298023224f, d_16));
            }
            else
            {
                visibility_2 = visibility_0;
            }
            if(empty_0 == 0.0f)
            {
                _S1780 = inside_4 == 0.0f;
            }
            else
            {
                _S1780 = false;
            }
            if(_S1780)
            {
                _S1781 = visibility_2 < 0.5f;
            }
            else
            {
                _S1781 = false;
            }
            float failing_0;
            if(_S1781)
            {
                failing_0 = 1.0f;
            }
            else
            {
                failing_0 = 0.0f;
            }
            if((dot(toProbe_0, normal_63)) < 0.0f)
            {
                cornerIt_10 = cornerIt_10 + 1U;
                continue;
            }
            result_22 = result_22 + weight_12 * float3(inside_4, empty_0, failing_0);
            cornerIt_10 = cornerIt_10 + 1U;
        }
        return pow(result_22, (float3)2.2000000476837158f);
    }
    return (float3)-1.0f;
}

int3 GiWorldCellOf_0(float3 position_76, uint level_16)
{
    return int3(floor(position_76 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_16))));
}

uint GiWorldHash_0(int3 place_19, uint level_17, uint bucket_4)
{
    return GiWorldMix_0((uint(place_19.x) * 73856093U) ^ (GiWorldMix_0((uint(place_19.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_19.z) * 83492791U) ^ (level_17 << int(3))) ^ bucket_4)))));
}

uint GiWorldKey_0(int3 place_20, uint level_18, uint bucket_5)
{
    return (GiWorldMix_0((uint(place_20.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_20.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_20.y) * 2654435761U) ^ (bucket_5 << int(5))) ^ level_18) ^ 2769414579U)))))) | 1U;
}

uint GiWorldCellWord_0(uint cell_7, uint word_3)
{
    return 8U + cell_7 * 37U + word_3;
}

void GiWorldSeed_0(uint cell_8, int3 place_21, uint level_19, uint bucket_6)
{
    uint frameIndex_19 = gPushConstants_0.frameIndex_0;
    uint _S1790 = level_19 + 1U;
    if(_S1790 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {
        return;
    }
    int3 parentPlace_0 = place_21 >> int(1);
    uint _S1791 = GiWorldHash_0(parentPlace_0, _S1790, bucket_6);
    uint _S1792 = GiWorldKey_0(parentPlace_0, _S1790, bucket_6);
    uint _S1793 = gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldCellCount_0;
    uint parent_0 = 4294967295U;
    uint probeIt_1 = 0U;
    for(;;)
    {
        bool _S1794;
        if(probeIt_1 < 16U)
        {
            _S1794 = parent_0 == 4294967295U;
        }
        else
        {
            _S1794 = false;
        }
        if(_S1794)
        {
        }
        else
        {
            break;
        }
        uint index_9 = (_S1791 + probeIt_1) & (_S1793 - 1U);
        uint found_6 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_9, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_9, 0U)] == 0U)
        {
            break;
        }
        if(found_6 == _S1792)
        {
            parent_0 = index_9;
        }
        probeIt_1 = probeIt_1 + 1U;
    }
    if(parent_0 == 4294967295U)
    {
        return;
    }
    uint count_11 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 2U)];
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
        uint _S1795 = 4U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1795)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1795)];
        uint _S1796 = 16U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1796)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1796)];
        wordIt_0 = wordIt_0 + 1U;
    }
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 2U)] = min(count_11, 64U);
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 15U)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 15U)];
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 3U)] = min(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 3U)], 64U);
    return;
}

uint GiWorldFind_0(int3 place_22, uint level_20, uint bucket_7, bool insert_1)
{
    uint stalestAge_2;
    uint stalest_2;
    uint _S1797 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;
    uint _S1798 = GiWorldHash_0(place_22, level_20, bucket_7);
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
        uint index_10 = (_S1798 + probeIt_2) & (_S1797 - 1U);
        uint keyWord_1 = GiWorldCellWord_0(index_10, 0U);
        uint found_7 = gSetModelInstances_gGiWorld_0[keyWord_1];
        if(gSetModelInstances_gGiWorld_0[keyWord_1] == key_1)
        {
            return index_10;
        }
        if(found_7 == 0U)
        {
            if(!insert_1)
            {
                return 4294967295U;
            }
            uint previous_2;
            InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_1], 0U, key_1, previous_2);
            if(previous_2 == 0U)
            {
                uint _S1799;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S1799);
                GiWorldSeed_0(index_10, place_22, level_20, bucket_7);
                return index_10;
            }
            if(previous_2 == key_1)
            {
                return index_10;
            }
            probeIt_2 = probeIt_2 + 1U;
            continue;
        }
        uint age_3 = frame_3 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_10, 1U)];
        if(age_3 > stalestAge_3)
        {
            stalestAge_2 = age_3;
            stalest_2 = index_10;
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
    bool _S1800;
    if(stalest_3 != 4294967295U)
    {
        _S1800 = stalestAge_3 > 0U;
    }
    else
    {
        _S1800 = false;
    }
    if(_S1800)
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
            uint _S1801;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S1801);
            GiWorldSeed_0(stalest_3, place_22, level_20, bucket_7);
            return stalest_3;
        }
        if(previous_3 == key_1)
        {
            return stalest_3;
        }
    }
    uint _S1802;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S1802);
    return 4294967295U;
}

void GiCacheUnpackFaces_0(uint4  words_0[int(3)], out float3  faces_1[int(6)])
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
        uint _S1803 = wordIt_1 * 2U;
        halves_0[_S1803] = pair_0.x;
        halves_0[_S1803 + 1U] = pair_0.y;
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
        uint _S1804 = faceIt_0 * 3U;
        faces_1[faceIt_0] = float3(halves_0[_S1804], halves_0[_S1804 + 1U], halves_0[_S1804 + 2U]);
        faceIt_0 = faceIt_0 + 1U;
    }
    return;
}

void GiWorldLoadFaces_0(uint cell_9, out float3  faces_2[int(6)], uint first_15)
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
        uint _S1805 = wordIt_2 / 4U;
        uint _S1806 = wordIt_2 % 4U;
        uint _S1807;
        if(wordIt_2 < 9U)
        {
            _S1807 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, first_15 + wordIt_2)];
        }
        else
        {
            _S1807 = 0U;
        }
        words_1[_S1805][_S1806] = _S1807;
        wordIt_2 = wordIt_2 + 1U;
    }
    GiCacheUnpackFaces_0(words_1, faces_2);
    return;
}

float3 GiWorldIrradiance_0(float3 position_77, float3 normal_64, float distance_13)
{
    uint frameIndex_20 = gPushConstants_0.frameIndex_0;
    bool _S1808;
    if(Skipped_0(4U))
    {
        _S1808 = true;
    }
    else
    {
        _S1808 = (gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldOn_0) == 0U;
    }
    if(_S1808)
    {
        return (float3)-1.0f;
    }
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldLevelCount_0;
    uint _S1809 = GiWorldBucket_0(normal_64);
    uint levelIt_1 = uint(clamp(floor(log2(max(distance_13 / 64.0f, gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldCellSide_0) / gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldCellSide_0)), 0.0f, float(gSetModelInstances_gGi_0[frameIndex_20][int(0)].worldLevelCount_0 - 1U)));
    for(;;)
    {
        if(levelIt_1 < levelCount_2)
        {
        }
        else
        {
            break;
        }
        uint cell_10 = GiWorldFind_0(GiWorldCellOf_0(position_77, levelIt_1), levelIt_1, _S1809, false);
        if(cell_10 == 4294967295U)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        uint count_12 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, 3U)] == 0U)
        {
            _S1808 = true;
        }
        else
        {
            if(count_12 < 16U)
            {
                _S1808 = (levelIt_1 + 1U) < levelCount_2;
            }
            else
            {
                _S1808 = false;
            }
        }
        if(_S1808)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        float3  faces_3[int(6)];
        GiWorldLoadFaces_0(cell_10, faces_3, 16U);
        float3 w_3 = normal_64 * normal_64;
        float3 x_9;
        if((normal_64.x) >= 0.0f)
        {
            x_9 = faces_3[int(0)];
        }
        else
        {
            x_9 = faces_3[int(1)];
        }
        float3 y_6;
        if((normal_64.y) >= 0.0f)
        {
            y_6 = faces_3[int(2)];
        }
        else
        {
            y_6 = faces_3[int(3)];
        }
        float3 z_6;
        if((normal_64.z) >= 0.0f)
        {
            z_6 = faces_3[int(4)];
        }
        else
        {
            z_6 = faces_3[int(5)];
        }
        return max(w_3.x * x_9 + w_3.y * y_6 + w_3.z * z_6, (float3)0.0f);
    }
    return (float3)-1.0f;
}

GiSeen_0 GiSeenPixel_0(uint2 pixel_7)
{
    float4 masks_1 = gSetGlobalTextures_gTextures_0[105U].Load(int3(int2(pixel_7), int(0)));
    GiSeen_0 seen_17;
    seen_17.masks_0[int(0)] = asuint(masks_1.x);
    seen_17.masks_0[int(1)] = asuint(masks_1.y);
    return seen_17;
}

GiSeen_0 GiSeenFragment_0()
{
    GiSeen_0 _S1810;
    if(gFragmentGiSides_0)
    {
        _S1810 = GiSeenPixel_0(gFragmentPixel_0);
    }
    else
    {
        _S1810 = GiSeenNone_0();
    }
    return _S1810;
}

uint GiFlagIndex_0(GiData_0 gi_27, uint block_1)
{
    return gi_27.flagFirst_0 + block_1 * 3U;
}

bool GiMovingSurface_0(float3 position_78, float3 normal_65)
{
    uint _S1811 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_10 = 0U;
    for(;;)
    {
        if(clipIt_10 < _S1811)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_28 = GiClip_0(clipIt_10);
        if((gi_28.moving_0) == 0U)
        {
            return false;
        }
        uint3 size_14 = GiLevelSize_0(gi_28, 0U);
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_28, position_78, 0U))), size_14))
        {
            clipIt_10 = clipIt_10 + 1U;
            continue;
        }
        uint3 _S1812 = GiLevelSize_0(gi_28, 2U);
        int stepIt_1 = int(-1);
        for(;;)
        {
            if(stepIt_1 <= int(1))
            {
            }
            else
            {
                break;
            }
            int3 _S1813 = int3(floor(GiVoxelCoordinate_0(gi_28, position_78 + normal_65 * (0.5f * float(stepIt_1) * gi_28.volumeOrigin_0.w), 0U)));
            bool _S1814;
            if(!GiInside_0(_S1813, size_14))
            {
                _S1814 = true;
            }
            else
            {
                _S1814 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_28, GiVoxelIndex_0(uint3(_S1813) >> 2U, _S1812)) + 1U] != (gi_28.frameStamp_0);
            }
            if(_S1814)
            {
                stepIt_1 = stepIt_1 + int(1);
                continue;
            }
            uint index_11 = gi_28.voxelFirst_0 + GiVoxelIndex_0(uint3(_S1813), size_14);
            GiVoxel_0 held_4 = gSetModelInstances_gGiVoxels_0[index_11];
            GiVoxel_0 kept_20 = gSetModelInstances_gGiStaticVoxels_0[index_11];
            bool _S1815;
            if((gSetModelInstances_gGiVoxels_0[index_11].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_11].albedo_0))
            {
                _S1815 = true;
            }
            else
            {
                _S1815 = (held_4.normal_0) != (kept_20.normal_0);
            }
            if(_S1815)
            {
                return true;
            }
            stepIt_1 = stepIt_1 + int(1);
        }
        return false;
    }
    return false;
}

float3 GiSurfaceBias_0(float3 normal_66, float3 view_47, bool moving_9)
{
    uint frameIndex_21 = gPushConstants_0.frameIndex_0;
    bool anchored_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        anchored_0 = (gSetModelInstances_gGi_0[frameIndex_21][int(0)].cacheRayCount_0) != 0U;
    }
    else
    {
        anchored_0 = false;
    }
    if(anchored_0)
    {
        anchored_0 = !moving_9;
    }
    else
    {
        anchored_0 = false;
    }
    float3 _S1816;
    if(anchored_0)
    {
        _S1816 = normal_66 * 0.5f;
    }
    else
    {
        _S1816 = normal_66 * 0.75f + view_47 * 1.5f;
    }
    return _S1816;
}

float3 GiSurfaceBias_1(float3 position_79, float3 normal_67, float3 view_48, out bool moving_10)
{
    bool _S1817 = GiMovingSurface_0(position_79, normal_67);
    moving_10 = _S1817;
    return GiSurfaceBias_0(normal_67, view_48, _S1817);
}

float GiWorldClipLevel_0(float3 position_80)
{
    uint _S1818 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint last_6 = 0U;
    uint clipIt_11 = 0U;
    float remaining_8 = 1.0f;
    float level_21 = 0.0f;
    for(;;)
    {
        bool _S1819;
        if(clipIt_11 < _S1818)
        {
            _S1819 = remaining_8 > 0.0f;
        }
        else
        {
            _S1819 = false;
        }
        if(_S1819)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_25 = GiClipViewAt_0(clipIt_11);
        float weight_13 = GiClipWeight_0(clip_25, position_80);
        if(weight_13 <= 0.0f)
        {
            uint _S1820 = clipIt_11 + 1U;
            last_6 = clip_25.level_1;
            clipIt_11 = _S1820;
            continue;
        }
        float _S1821 = remaining_8 * weight_13;
        float level_22 = level_21 + _S1821 * float(clip_25.level_1);
        remaining_8 = remaining_8 - _S1821;
        level_21 = level_22;
        uint _S1820 = clipIt_11 + 1U;
        last_6 = clip_25.level_1;
        clipIt_11 = _S1820;
    }
    return level_21 + remaining_8 * float(last_6);
}

uint GiFinestClipHolding_0(float3 position_81, uint clip_26)
{
    uint clipIt_12 = 0U;
    for(;;)
    {
        if(clipIt_12 < clip_26)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 view_49 = GiClipViewAt_0(clipIt_12);
        if(all((abs(position_81 - view_49.fadeCenter_1.xyz)) < (view_49.fadeExtent_1.xyz)))
        {
            return clipIt_12;
        }
        clipIt_12 = clipIt_12 + 1U;
    }
    return clip_26;
}

float3 GiWorldWhereOf_0(uint cell_11)
{
    uint first_16 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 34U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 34U)] == 0U)
    {
        return (float3)-2.0f;
    }
    return float3(asfloat(first_16), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 35U)]), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 36U)])) - 1.0f;
}

float GiWorldReach_0(GiClipView_0 clip_27, float3 from_9, float3 to_3)
{
    uint3 size_15 = clip_27.volumeSize_1.xyz;
    float _S1822 = clip_27.volumeOrigin_1.w;
    float3 start_3 = (from_9 - clip_27.volumeOrigin_1.xyz) / _S1822;
    float3 delta_2 = (to_3 - from_9) / _S1822;
    float end_2 = length(delta_2);
    if(end_2 <= 9.99999997475242708e-07f)
    {
        return 1.0f;
    }
    float3 direction_41 = delta_2 / end_2;
    int3 _S1823 = int3(floor(start_3));
    int3 voxel_16 = _S1823;
    vector<bool,3> _S1824 = direction_41 >= 0.0f;
    int3 _S1825 = select(_S1824, (int3)int(1), (int3)int(-1));
    float3 inverse_3 = 1.0f / max(abs(direction_41), (float3)9.99999993922529029e-09f);
    float3 next_5 = select(_S1824, float3(_S1823 + int(1)) - start_3, start_3 - float3(_S1823)) * inverse_3;
    bool clear_0;
    if(!GiInside_0(_S1823, size_15))
    {
        clear_0 = true;
    }
    else
    {
        clear_0 = ((gSetModelInstances_gGiVoxels_0[clip_27.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_16), size_15)].albedo_0) >> int(24)) == 0U;
    }
    uint stepIt_2 = 0U;
    for(;;)
    {
        if(stepIt_2 < 16U)
        {
        }
        else
        {
            break;
        }
        float _S1826 = min(next_5.x, min(next_5.y, next_5.z));
        if(_S1826 >= end_2)
        {
            break;
        }
        bool _S1827;
        if((next_5.x) < (next_5.y))
        {
            _S1827 = (next_5.x) < (next_5.z);
        }
        else
        {
            _S1827 = false;
        }
        if(_S1827)
        {
            next_5[int(0)] = next_5[int(0)] + inverse_3.x;
            voxel_16[int(0)] = voxel_16[int(0)] + _S1825.x;
        }
        else
        {
            if((next_5.y) < (next_5.z))
            {
                next_5[int(1)] = next_5[int(1)] + inverse_3.y;
                voxel_16[int(1)] = voxel_16[int(1)] + _S1825.y;
            }
            else
            {
                next_5[int(2)] = next_5[int(2)] + inverse_3.z;
                voxel_16[int(2)] = voxel_16[int(2)] + _S1825.z;
            }
        }
        if(!GiInside_0(voxel_16, size_15))
        {
            return 1.0f;
        }
        GiVoxel_0 found_8 = gSetModelInstances_gGiVoxels_0[clip_27.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_16), size_15)];
        if(((gSetModelInstances_gGiVoxels_0[clip_27.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_16), size_15)].albedo_0) >> int(24)) != 0U)
        {
            bool _S1828;
            if(!clear_0)
            {
                _S1828 = (dot(GiVoxelNormal_0(found_8.normal_0), direction_41)) > -0.5f;
            }
            else
            {
                _S1828 = false;
            }
            if(_S1828)
            {
                stepIt_2 = stepIt_2 + 1U;
                continue;
            }
            return _S1826 / end_2;
        }
        clear_0 = true;
        stepIt_2 = stepIt_2 + 1U;
    }
    return 1.0f;
}

float GiWorldLevelFaces_0(float3 position_82, float3 normal_68, uint bucket_8, uint level_23, GiClipView_0 clip_28, float3 lifted_0, float lift_0, float share_18, inout float3  sum_11[int(6)])
{
    float side_2 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_23);
    float3 coordinate_12 = position_82 / side_2 - 0.5f;
    int3 _S1829 = int3(floor(coordinate_12));
    float3 _S1830 = coordinate_12 - float3(_S1829);
    uint _S1831 = min(bucket_8, 5U) / 2U;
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
    uint cornerIt_11 = 0U;
    float weightSum_0 = 0.0f;
    for(;;)
    {
        if(cornerIt_11 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 corner_7 = int3(int(cornerIt_11 & 1U), int((cornerIt_11 >> int(1)) & 1U), int(cornerIt_11 >> int(2)));
        float3 weights_18 = lerp(1.0f - _S1830, _S1830, float3(corner_7));
        weights_18[_S1831] = 1.0f;
        float weight_14 = weights_18.x * weights_18.y * weights_18.z;
        if(weight_14 <= 0.0f)
        {
            cornerIt_11 = cornerIt_11 + 1U;
            continue;
        }
        int3 _S1832 = _S1829 + corner_7;
        uint cell_12 = GiWorldFind_0(_S1832, level_23, bucket_8, false);
        if(cell_12 == 4294967295U)
        {
            cornerIt_11 = cornerIt_11 + 1U;
            continue;
        }
        float3 where_0 = GiWorldWhereOf_0(cell_12);
        float3 where_1;
        if((where_0.x) < -1.0f)
        {
            where_1 = (float3)0.5f;
        }
        else
        {
            where_1 = where_0;
        }
        float weight_15 = weight_14 * saturate((0.75f - abs(coordinate_12[_S1831] + 0.5f - float(_S1829[_S1831] + corner_7[_S1831]) - where_1[_S1831])) / 0.5f);
        if(weight_15 <= 0.0f)
        {
            cornerIt_11 = cornerIt_11 + 1U;
            continue;
        }
        float weight_16 = weight_15 * min(float(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)]) / 16.0f, 1.0f) * saturate((192.0f - float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 1U)])) / 128.0f);
        if(weight_16 <= 0.0f)
        {
            cornerIt_11 = cornerIt_11 + 1U;
            continue;
        }
        float3 target_3 = (float3(_S1832) + where_1) * side_2;
        float weight_17 = weight_16 * GiWorldReach_0(clip_28, lifted_0, target_3 + normal_68 * (lift_0 - dot(target_3 - position_82, normal_68)));
        if(weight_17 <= 0.0f)
        {
            cornerIt_11 = cornerIt_11 + 1U;
            continue;
        }
        float3  cellFaces_0[int(6)];
        GiWorldLoadFaces_0(cell_12, cellFaces_0, 16U);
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
            levelSum_0[faceIt_1] = levelSum_0[faceIt_1] + cellFaces_0[faceIt_1] * weight_17;
            faceIt_1 = faceIt_1 + 1U;
        }
        weightSum_0 = weightSum_0 + weight_17;
        cornerIt_11 = cornerIt_11 + 1U;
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
        sum_11[faceIt_1] = sum_11[faceIt_1] + levelSum_0[faceIt_1] * (share_18 * covered_4 / weightSum_0);
        faceIt_1 = faceIt_1 + 1U;
    }
    return covered_4;
}

bool GiWorldFaces_0(float3 position_83, float3 normal_69, out float3  faces_4[int(6)], out float confidence_0)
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
    uint frameIndex_22 = gPushConstants_0.frameIndex_0;
    bool _S1833;
    if(Skipped_0(4U))
    {
        _S1833 = true;
    }
    else
    {
        _S1833 = (gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldOn_0) == 0U;
    }
    if(_S1833)
    {
        return false;
    }
    uint _S1834 = gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0 - 1U;
    float _S1835 = min(GiWorldClipLevel_0(position_83), float(_S1834));
    uint _S1836 = GiWorldBucket_0(normal_69);
    uint lower_0 = uint(floor(_S1835));
    float _S1837 = _S1835 - float(lower_0);
    GiClipView_0 clip_29 = GiClipViewAt_0(GiFinestClipHolding_0(position_83, gSetModelInstances_gGi_0[frameIndex_22][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_29.volumeOrigin_1.w;
    float3 _S1838 = position_83 + normal_69 * lift_1;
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
        uint _S1839 = min(lower_0 + passIt_0, _S1834);
        float share_19;
        if(passIt_0 == 0U)
        {
            share_19 = 1.0f - _S1837;
        }
        else
        {
            share_19 = _S1837;
        }
        if(share_19 <= 0.0f)
        {
            passIt_0 = passIt_0 + 1U;
            continue;
        }
        float _S1840 = GiWorldLevelFaces_0(position_83, normal_69, _S1836, _S1839, clip_29, _S1838, lift_1, share_19, faces_4);
        confidence_0 = confidence_0 + share_19 * _S1840;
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

GiSample_0 GiWorldBlend_0(GiSample_0 sample_8, float3 position_84, float3 normal_70)
{
    GiSample_0 _S1841 = sample_8;
    float3  faces_5[int(6)];
    float confidence_1;
    bool _S1842 = GiWorldFaces_0(position_84, normal_70, faces_5, confidence_1);
    if(!_S1842)
    {
        return _S1841;
    }
    float keep_0;
    if(_S1841.valid_3)
    {
        keep_0 = 1.0f - confidence_1;
    }
    else
    {
        keep_0 = 0.0f;
    }
    float take_2 = 1.0f - keep_0;
    _S1841.r_14 = _S1841.r_14 * keep_0 + float4(faces_5[int(0)].x, faces_5[int(1)].x, faces_5[int(2)].x, faces_5[int(3)].x) * take_2;
    _S1841.g_1 = _S1841.g_1 * keep_0 + float4(faces_5[int(0)].y, faces_5[int(1)].y, faces_5[int(2)].y, faces_5[int(3)].y) * take_2;
    _S1841.b_7 = _S1841.b_7 * keep_0 + float4(faces_5[int(0)].z, faces_5[int(1)].z, faces_5[int(2)].z, faces_5[int(3)].z) * take_2;
    _S1841.z_4 = _S1841.z_4 * keep_0 + float4(faces_5[int(4)].x, faces_5[int(5)].x, faces_5[int(4)].y, faces_5[int(5)].y) * take_2;
    _S1841.last_5.xy = _S1841.last_5.xy * keep_0 + float2(faces_5[int(4)].z, faces_5[int(5)].z) * take_2;
    _S1841.valid_3 = true;
    return _S1841;
}

GiSample_0 GiSampleSurface_0(float3 position_85, float3 normal_71, float3 view_50, GiSeen_0 seen_18, bool retry_0, out bool moving_11, bool world_0)
{
    float3 bias_3 = GiSurfaceBias_1(position_85, normal_71, view_50, moving_11);
    GiSample_0 sample_9 = GiSampleAt_0(position_85, normal_71, bias_3, seen_18);
    bool _S1843;
    if(retry_0)
    {
        _S1843 = !sample_9.valid_3;
    }
    else
    {
        _S1843 = false;
    }
    if(_S1843)
    {
        _S1843 = sample_9.inside_3;
    }
    else
    {
        _S1843 = false;
    }
    GiSample_0 sample_10;
    if(_S1843)
    {
        sample_10 = GiSampleAt_0(position_85, normal_71, bias_3 * 2.0f, seen_18);
    }
    else
    {
        sample_10 = sample_9;
    }
    if(world_0)
    {
        _S1843 = !moving_11;
    }
    else
    {
        _S1843 = false;
    }
    if(_S1843)
    {
        GiSample_0 _S1844 = GiWorldBlend_0(sample_10, position_85, normal_71);
        sample_10 = _S1844;
    }
    return sample_10;
}

GiSample_0 GiSampleSurface_1(float3 position_86, float3 normal_72, float3 view_51, GiSeen_0 seen_19, bool retry_1)
{
    bool moving_12;
    GiSample_0 _S1845 = GiSampleSurface_0(position_86, normal_72, view_51, seen_19, retry_1, moving_12, true);
    return _S1845;
}

float4 GiRadianceAt_0(GiData_0 gi_29, int3 voxel_17)
{
    uint3 size_16 = GiLevelSize_0(gi_29, 0U);
    if(!GiInside_0(voxel_17, size_16))
    {
        return (float4)0.0f;
    }
    return GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[gi_29.voxelFirst_0 + GiVoxelIndex_0(uint3(voxel_17), size_16)]);
}

float3 GiVoxelDebug_0(GiData_0 gi_30, float3 position_87, float3 normal_73, uint debug_1)
{
    float _S1846;
    if(debug_1 == 4U)
    {
        _S1846 = 1.0f;
    }
    else
    {
        _S1846 = -1.0f;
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
        int3 _S1847 = int3(floor(GiVoxelCoordinate_0(gi_30, position_87 + normal_73 * (_S1846 * t_14 * gi_30.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1847, GiLevelSize_0(gi_30, 0U)))
        {
            return float3(0.0f, 1.0f, 1.0f);
        }
        GiVoxel_0 found_9 = GiVoxelAt_0(gi_30, uint3(_S1847));
        if(((found_9.albedo_0) >> int(24)) == 0U)
        {
            t_14 = t_14 + 0.5f;
            continue;
        }
        if(debug_1 == 5U)
        {
            return GiUnpackRgba8_0(found_9.albedo_0).xyz;
        }
        return GiRadianceAt_0(gi_30, _S1847).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}

GiSample_0 GiSampleClip_1(GiClipView_0 gi_31, float3 position_88, float3 normal_74, float3 bias_4)
{
    return GiSampleClip_0(gi_31, position_88, normal_74, bias_4, false, GiSeenNone_0());
}

float3 GiIrradianceResolved_0(GiData_0 gi_32, float3 position_89, float3 normal_75, bool weightOnly_0)
{
    GiSample_0 sample_11 = GiSampleClip_1(GiClipViewAt_0(gi_32.clip_0), position_89, normal_75, normal_75 * 1.5f);
    if(weightOnly_0)
    {
        return (float3)sample_11.last_5.w;
    }
    float3 _S1848;
    if(sample_11.valid_3)
    {
        _S1848 = GiEvaluate_0(sample_11, normal_75);
    }
    else
    {
        _S1848 = (float3)-1.0f;
    }
    return _S1848;
}

float3 GiIrradianceAt_0(GiData_0 gi_33, float3 position_90, float3 normal_76, uint debug_2)
{
    bool _S1849;
    if(debug_2 >= 3U)
    {
        _S1849 = debug_2 <= 5U;
    }
    else
    {
        _S1849 = false;
    }
    if(_S1849)
    {
        return GiVoxelDebug_0(gi_33, position_90, normal_76, debug_2);
    }
    return GiIrradianceResolved_0(gi_33, position_90, normal_76, debug_2 == 2U);
}

float3 GiIrradiance_0(float3 position_91, float3 normal_77, uint debug_3, float3 view_52)
{
    if(debug_3 == 13U)
    {
        float3 _S1850 = GiPixelReference_0(position_91, normal_77, view_52);
        return _S1850;
    }
    bool _S1851;
    if(debug_3 == 7U)
    {
        _S1851 = true;
    }
    else
    {
        _S1851 = debug_3 == 8U;
    }
    if(_S1851)
    {
        return GiClipDebug_0(position_91, normal_77, debug_3 == 8U);
    }
    if(debug_3 == 12U)
    {
        return GiProbesDebug_0(position_91, normal_77);
    }
    if(debug_3 == 14U)
    {
        float3 _S1852 = GiProbeStateDebug_0(position_91, normal_77);
        return _S1852;
    }
    if(debug_3 == 15U)
    {
        float3 _S1853 = GiWorldIrradiance_0(position_91, normal_77, length(position_91 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));
        return _S1853;
    }
    if(debug_3 < 2U)
    {
        _S1851 = true;
    }
    else
    {
        _S1851 = debug_3 > 5U;
    }
    float3 result_23;
    if(_S1851)
    {
        GiSample_0 sample_12;
        if(any(view_52 != 0.0f))
        {
            GiSample_0 _S1854 = GiSampleSurface_1(position_91, normal_77, view_52, GiSeenFragment_0(), true);
            sample_12 = _S1854;
        }
        else
        {
            sample_12 = GiSampleAt_1(position_91, normal_77, GiSeenNone_0());
        }
        if(sample_12.valid_3)
        {
            result_23 = GiEvaluate_0(sample_12, normal_77);
        }
        else
        {
            result_23 = (float3)-1.0f;
        }
        return result_23;
    }
    GiData_0 gi_34 = GiClip_0(0U);
    if((gi_34.enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    float3 _S1855 = (float3)0.0f;
    uint clipIt_13 = 0U;
    float remaining_9 = 1.0f;
    result_23 = _S1855;
    float covered_5 = 0.0f;
    for(;;)
    {
        if(clipIt_13 < (gi_34.clipCount_0))
        {
            _S1851 = remaining_9 > 0.0f;
        }
        else
        {
            _S1851 = false;
        }
        if(_S1851)
        {
        }
        else
        {
            break;
        }
        float weight_18 = GiClipWeight_0(GiClipViewAt_0(clipIt_13), position_91);
        if(weight_18 <= 0.0f)
        {
            clipIt_13 = clipIt_13 + 1U;
            continue;
        }
        GiData_0 _S1856;
        if(clipIt_13 == 0U)
        {
            _S1856 = gi_34;
        }
        else
        {
            _S1856 = GiClip_0(clipIt_13);
        }
        float3 value_5 = GiIrradianceAt_0(_S1856, position_91, normal_77, debug_3);
        bool _S1857;
        if(debug_3 >= 3U)
        {
            _S1857 = debug_3 <= 5U;
        }
        else
        {
            _S1857 = false;
        }
        if(_S1857)
        {
            return value_5;
        }
        float share_20 = remaining_9 * weight_18;
        float remaining_10 = remaining_9 - share_20;
        if(any(value_5 < 0.0f))
        {
            remaining_9 = remaining_10;
            clipIt_13 = clipIt_13 + 1U;
            continue;
        }
        float3 result_24 = result_23 + share_20 * value_5;
        float covered_6 = covered_5 + share_20;
        remaining_9 = remaining_10;
        result_23 = result_24;
        covered_5 = covered_6;
        clipIt_13 = clipIt_13 + 1U;
    }
    if(covered_5 > 0.0f)
    {
        result_23 = result_23 / covered_5;
    }
    else
    {
        result_23 = (float3)-1.0f;
    }
    return result_23;
}

bool GiNearAccumulated_0(GiData_0 gi_35)
{
    return ((gi_35.nearGather_0) & 9U) == 1U;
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

float GiLookupTrust_0(GiSample_0 sample_13, bool moving_13)
{
    float _S1858;
    if(sample_13.valid_3)
    {
        float _S1859 = sample_13.last_5.w;
        if(moving_13)
        {
            _S1858 = 0.019999999552965164f;
        }
        else
        {
            _S1858 = 0.20000000298023224f;
        }
        _S1858 = saturate(_S1859 / _S1858);
    }
    else
    {
        _S1858 = 0.0f;
    }
    return _S1858;
}

float GiHeld_0(float3 position_92)
{
    uint _S1860 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_14 = 0U;
    float unheld_2 = 1.0f;
    for(;;)
    {
        bool _S1861;
        if(clipIt_14 < _S1860)
        {
            _S1861 = unheld_2 > 0.0f;
        }
        else
        {
            _S1861 = false;
        }
        if(_S1861)
        {
        }
        else
        {
            break;
        }
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_14), position_92);
        clipIt_14 = clipIt_14 + 1U;
        unheld_2 = unheld_3;
    }
    return 1.0f - unheld_2;
}

float3 GiNearIrradiance_0(float4 near_1, float3 indirect_2, float trust_0)
{
    float _S1862 = near_1.w;
    bool _S1863;
    if(_S1862 < 0.0f)
    {
        _S1863 = true;
    }
    else
    {
        _S1863 = (indirect_2.x) < 0.0f;
    }
    if(_S1863)
    {
        return indirect_2;
    }
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {
        _S1863 = true;
    }
    else
    {
        _S1863 = show_0 == 3U;
    }
    if(_S1863)
    {
        _S1863 = true;
    }
    else
    {
        _S1863 = show_0 == 4U;
    }
    if(_S1863)
    {
        return near_1.xyz;
    }
    if(show_0 == 2U)
    {
        return (float3)pow(saturate(_S1862), 2.2000000476837158f);
    }
    return lerp(near_1.xyz, indirect_2, (float3)(pow(saturate(_S1862), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_0));
}

float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {
        return (float3)-1.0f;
    }
    float4 light_49 = gSetGlobalTextures_gTextures_0[47U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    float3 _S1864;
    if((light_49.w) >= 0.0f)
    {
        _S1864 = light_49.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));
    }
    else
    {
        _S1864 = (float3)-1.0f;
    }
    return _S1864;
}

float EnvironmentSeenWhole_0(float3 indirect_3, float3 irradiance_3)
{
    float3 _S1865 = (float3)9.99999997475242708e-07f;
    float3 stops_0 = abs(log2(max(indirect_3, _S1865) / max(irradiance_3, _S1865)));
    return 1.0f - smoothstep(0.0f, 0.5f, max(stops_0.x, max(stops_0.y, stops_0.z)));
}

float ReflectionIndirectShare_0(float roughness_30, float whole_0)
{
    return smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_30) * (1.0f - whole_0);
}

float4 ReflectionPredictedIndirect_0(GiSample_0 gi_36, float3 indirect_4, float seen_20, float giTrust_0, float share_21, float3 direction_42)
{
    float4 _S1866;
    if((indirect_4.x) >= 0.0f)
    {
        _S1866 = float4(lerp(indirect_4, GiEvaluate_0(gi_36, direction_42), (float3)giTrust_0) * share_21, seen_20 * (1.0f - share_21));
    }
    else
    {
        _S1866 = float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    return _S1866;
}

float3 ReflectionPredictedFrom_0(float3 environmentPart_0, float4 indirectPart_0)
{
    float _S1867 = indirectPart_0.w;
    float3 _S1868;
    if(_S1867 >= 0.0f)
    {
        _S1868 = environmentPart_0 * _S1867 + indirectPart_0.xyz;
    }
    else
    {
        _S1868 = environmentPart_0;
    }
    return _S1868;
}

uint ReflectionStride_0()
{
    return 1U << (((gPushConstants_0.traced_0) >> 7U) & 3U);
}

float3 OceanSeenNormal_0(Surface_0 surface_17, float3 view_53)
{
    float nDotV_5 = dot(surface_17.normal_17, view_53);
    float3 flat_3 = view_53 - nDotV_5 * surface_17.normal_17;
    float flatLength_0 = length(flat_3);
    if(flatLength_0 < 9.9999997473787516e-05f)
    {
        return surface_17.normal_17;
    }
    float3 toward_3 = flat_3 / flatLength_0;
    float _S1869 = surface_17.roughness_10;
    float _S1870 = max(_S1869 * _S1869, 0.0010000000474974513f);
    float _S1871 = surface_17.anisotropy_2;
    float alphaT_4 = lerp(_S1870, 1.0f, _S1871 * _S1871);
    float cosine_16 = dot(toward_3, surface_17.anisotropyT_0);
    return normalize(surface_17.normal_17 + OceanSeenSlope_0(sqrt(0.5f * lerp(_S1870 * _S1870, alphaT_4 * alphaT_4, cosine_16 * cosine_16)), max(nDotV_5, 0.0f) / flatLength_0) * toward_3);
}

float3 OceanSeen_0(float3 normal_78, float3 up_3, float3 view_54, out float seenUp_0)
{
    float nDotV_6 = saturate(dot(normal_78, view_54));
    float3 seen_21 = 0.746268630027771f * view_54 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - nDotV_6 * nDotV_6)) - 0.746268630027771f * nDotV_6) * normal_78;
    float _S1872 = dot(seen_21, up_3);
    seenUp_0 = _S1872;
    float3 seen_22;
    if(_S1872 < 0.0f)
    {
        float3 _S1873 = normalize(seen_21 - seenUp_0 * up_3);
        seenUp_0 = 0.0f;
        seen_22 = _S1873;
    }
    else
    {
        seen_22 = seen_21;
    }
    return seen_22;
}

float3 OceanWaterSkyAt_0(float3 pure_0, float3 many_0, float seenUp_1)
{
    float at_39 = saturate(seenUp_1) * 32.0f;
    uint _S1874 = min(uint(at_39), 31U);
    float3 parts_0 = lerp(kOceanWaterSky_0[_S1874], kOceanWaterSky_0[_S1874 + 1U], (float3)(at_39 - float(_S1874)));
    float _S1875 = parts_0.y;
    return _S1875 + pure_0 * (parts_0.x - _S1875) + many_0 * parts_0.z;
}

float3 OceanWaterSky_0(float3 pure_1, float3 many_1, float3 normal_79, float3 up_4, float3 view_55)
{
    float seenUp_2;
    float3 _S1876 = OceanSeen_0(normal_79, up_4, view_55, seenUp_2);
    return OceanWaterSkyAt_0(pure_1, many_1, seenUp_2);
}

uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S1877 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S1878 = (extent_3 + _S1877.stride_0 - 1U) / _S1877.stride_0;
    return _S1878;
}

float3 EmitterSpecular_0(Surface_0 surface_18, float3 view_56, float3 position_93)
{
    EmitterData_0 data_3 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S1879 = extent_4.x;
    uint _S1880 = _S1879 * extent_4.y;
    uint _S1881 = 49U + ((data_3.frame_0) & 1U);
    float _S1882 = distance(position_93, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);
    float _S1883 = max(0.0099999997764825821f * _S1882, 9.99999997475242708e-07f);
    float _S1884 = 0.0020000000949949026f * _S1882;
    Surface_0 specular_7 = surface_18;
    float3 _S1885 = (float3)0.0f;
    specular_7.diffuseColor_0 = _S1885;
    specular_7.sea_0 = 0.0f;
    float2 at_40 = float2(gFragmentPixel_0) / float(data_3.stride_0);
    int2 _S1886 = int2(floor(at_40));
    float2 _S1887 = at_40 - float2(_S1886);
    int corner_8 = int(0);
    float weights_19 = 0.0f;
    float3 total_8 = _S1885;
    for(;;)
    {
        if(corner_8 < int(4))
        {
        }
        else
        {
            break;
        }
        int _S1888 = corner_8 & int(1);
        int _S1889 = corner_8 >> int(1);
        int2 tap_5 = _S1886 + int2(_S1888, _S1889);
        bool _S1890;
        if(any(tap_5 < int(0)))
        {
            _S1890 = true;
        }
        else
        {
            _S1890 = any(tap_5 >= int2(extent_4));
        }
        if(_S1890)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float4 seen_23 = gSetGlobalTextures_gTextures_0[_S1881].Load(int3(tap_5, int(0)));
        float _S1891 = seen_23.w;
        if(_S1891 < 0.0f)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float similar_0 = exp(- abs(dot(seen_23.xyz - position_93, surface_18.geometryNormal_7)) / _S1883) * pow(saturate(dot(EmitterUnpackNormal_0(_S1891), surface_18.geometryNormal_7)), 8.0f);
        float _S1892;
        if(_S1888 != int(0))
        {
            _S1892 = _S1887.x;
        }
        else
        {
            _S1892 = 1.0f - _S1887.x;
        }
        float _S1893;
        if(_S1889 != int(0))
        {
            _S1893 = _S1887.y;
        }
        else
        {
            _S1893 = 1.0f - _S1887.y;
        }
        float w_4 = _S1892 * _S1893 * similar_0;
        float weights_20 = weights_19 + w_4;
        uint index_12 = uint(tap_5.y) * _S1879 + uint(tap_5.x);
        uint4 light_50 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1880 + index_12];
        uint _S1894 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1880 + index_12].w;
        if(_S1894 == 0U)
        {
            weights_19 = weights_20;
            corner_8 = corner_8 + int(1);
            continue;
        }
        uint _S1895 = 3U * _S1880 + index_12;
        EmitterPoint_0 point_12;
        point_12.position_51 = asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1895].xyz);
        point_12.normal_40 = EmitterUnpackNormal_0(asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1895].w));
        point_12.emission_4 = asfloat(light_50.xyz);
        point_12.area_1 = 0.0f;
        point_12.doubleSided_0 = _S1894 == 2U;
        float3 toPoint_6;
        float distance_14;
        float geometry_7 = EmitterGeometry_0(position_93, surface_18.normal_17, point_12, _S1884 * _S1884, toPoint_6, distance_14);
        if(geometry_7 <= 0.0f)
        {
            weights_19 = weights_20;
            corner_8 = corner_8 + int(1);
            continue;
        }
        float3 total_9 = total_8 + w_4 * BaseLobe_0(specular_7, view_56, toPoint_6, dot(surface_18.normal_17, toPoint_6)) * point_12.emission_4 * geometry_7;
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
        total_8 = _S1885;
    }
    return total_8;
}

float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_0)
{
    return now_0;
}

float3 DebugHeat_0(float t_15)
{
    float _S1896 = saturate(t_15);
    float3 color_20;
    if(_S1896 < 0.20000000298023224f)
    {
        color_20 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S1896 / 0.20000000298023224f));
    }
    else
    {
        if(_S1896 < 0.40000000596046448f)
        {
            color_20 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S1896 - 0.20000000298023224f) / 0.20000000298023224f));
        }
        else
        {
            if(_S1896 < 0.60000002384185791f)
            {
                color_20 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S1896 - 0.40000000596046448f) / 0.20000000298023224f));
            }
            else
            {
                if(_S1896 < 0.80000001192092896f)
                {
                    color_20 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S1896 - 0.60000002384185791f) / 0.20000000298023224f));
                }
                else
                {
                    color_20 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S1896 - 0.80000001192092896f) / 0.20000000298023224f));
                }
            }
        }
    }
    return color_20 * color_20;
}

bool LightOutOfRange_0(uint lightIndex_14, float3 position_94)
{
    LightData_0 _S1897 = gSetModelInstances_gLights_0.Load(lightIndex_14);
    float3 offset_14 = _S1897.positionRange_0.xyz - position_94;
    float _S1898 = _S1897.positionRange_0.w;
    bool _S1899;
    if(_S1898 > 0.0f)
    {
        _S1899 = (dot(offset_14, offset_14)) >= (_S1898 * _S1898);
    }
    else
    {
        _S1899 = false;
    }
    return _S1899;
}

float SheenAlpha_0(float roughness_31)
{
    float _S1900 = max(roughness_31, 0.070000000298023224f);
    return _S1900 * _S1900;
}

float DistributionCharlie_0(float nDotH_4, float roughness_32)
{
    float alpha_8 = SheenAlpha_0(roughness_32);
    return (2.0f + 1.0f / alpha_8) * pow(max(1.0f - nDotH_4 * nDotH_4, 0.0f), 0.5f / alpha_8) / 6.2831854820251465f;
}

float SheenLambda_0(float cosine_17, float alpha_9)
{
    float _S1901 = 1.0f - alpha_9;
    float t_16 = _S1901 * _S1901;
    float a_9 = lerp(25.324499130249023f, 21.547300338745117f, t_16);
    float b_8 = lerp(3.324350118637085f, 3.8298699855804443f, t_16);
    float c_5 = lerp(0.16800999641418457f, 0.19822999835014343f, t_16);
    float d_17 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_16);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_16);
    bool _S1902 = cosine_17 < 0.5f;
    float x_10;
    if(_S1902)
    {
        x_10 = cosine_17;
    }
    else
    {
        x_10 = 0.5f;
    }
    float l_1 = a_9 / (1.0f + b_8 * pow(x_10, c_5)) + d_17 * x_10 + e_0;
    if(_S1902)
    {
        return exp(l_1);
    }
    float x1_0 = 1.0f - cosine_17;
    return exp(2.0f * l_1 - (a_9 / (1.0f + b_8 * pow(x1_0, c_5)) + d_17 * x1_0 + e_0));
}

float VisibilitySheen_0(float nDotL_8, float nDotV_7, float roughness_33)
{
    float alpha_10 = SheenAlpha_0(roughness_33);
    return saturate(1.0f / ((1.0f + SheenLambda_0(nDotV_7, alpha_10) + SheenLambda_0(nDotL_8, alpha_10)) * 4.0f * nDotV_7 * nDotL_8));
}

float OceanParticlePhase_0(float cosine_18)
{
    float half2_1 = 0.5f * (1.0f - cosine_18);
    float delta_3 = 133.33332824707031f * half2_1;
    float deltaNu_1 = pow(delta_3, -0.29174995422363281f);
    float _S1903 = 1.0f - delta_3;
    float _S1904 = -0.29174995422363281f * _S1903;
    float _S1905 = 1.0f - deltaNu_1;
    float back_2 = pow(133.33332824707031f, -0.29174995422363281f);
    return (_S1904 - _S1905 + (delta_3 * _S1905 - _S1904) / half2_1) / (12.566370964050293f * _S1903 * _S1903 * deltaNu_1) + (1.0f - back_2) / (6651.798828125f * back_2) * (3.0f * cosine_18 * cosine_18 - 1.0f);
}

float3 OceanWaterAngles_0(float3 pure_2, float3 many_2, float3 normal_80, float3 up_5, float3 view_57, float3 toLight_22)
{
    float upDotL_0 = saturate(dot(up_5, toLight_22));
    float seenUp_3;
    float3 seen_24 = OceanSeen_0(normal_80, up_5, view_57, seenUp_3);
    float underL_0 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_0 * upDotL_0));
    float cosine_19 = - dot(0.746268630027771f * toLight_22 + (underL_0 - 0.746268630027771f * upDotL_0) * up_5, seen_24);
    float particles_0 = OceanParticlePhase_0(cosine_19) / OceanParticlePhase_0(-1.0f);
    return 2.0f * (particles_0 + pure_2 * (OceanPurePhase_0(cosine_19) / OceanPurePhase_0(-1.0f) - particles_0) + many_2 * (1.0f - cosine_19 * cosine_19)) / (underL_0 + seenUp_3) * (1.0f - OceanFresnelIn_0(upDotL_0)) / 0.97888815402984619f;
}

float OceanParticlePhaseAt_0(float cosine_20)
{
    float _S1906 = min(cosine_20, cos(0.082199998199939728f));
    float half2_2 = 0.5f * (1.0f - _S1906);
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
        float _S1907 = -0.29174995422363281f * off_1;
        float _S1908 = 1.0f - deltaNu_2;
        first_17 = (_S1907 - _S1908 + (delta_4 * _S1908 - _S1907) / half2_2) / (12.566370964050293f * off_1 * off_1 * deltaNu_2);
    }
    float back_3 = pow(133.33332824707031f, -0.29174995422363281f);
    return first_17 + (1.0f - back_3) / (6651.798828125f * back_3) * (3.0f * _S1906 * _S1906 - 1.0f);
}

float3 OceanWaterLit_0(float3 pure_3, float3 many_3, float3 normal_81, float3 into_3, float3 view_58, float3 toLight_23, float deviation_0)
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
    bool _S1909;
    if(deviation_0 < 9.9999997473787516e-05f)
    {
        _S1909 = true;
    }
    else
    {
        _S1909 = flatLength_1 < 9.9999997473787516e-05f;
    }
    if(_S1909)
    {
        return OceanWaterAngles_0(pure_3, many_3, normal_81, into_3, view_58, toLight_23) * intoDotL_0;
    }
    float3 _S1910 = flat_4 / flatLength_1;
    float seenUp_4;
    float3 _S1911 = OceanSeen_0(normal_81, into_3, view_58, seenUp_4);
    float3 _S1912 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                float3 facet_2 = normalize(into_3 - -2.8569700717926025f * deviation_0 * _S1910);
                float facetDotL_0 = dot(facet_2, toLight_23);
                if(facetDotL_0 <= 0.0f)
                {
                    shares_1 = 0.0f;
                    sum_12 = _S1912;
                    break;
                }
                float share_22 = 0.011257399804890156f * facetDotL_0 / dot(facet_2, into_3);
                float3 back_4 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_0 * facetDotL_0)) - 0.746268630027771f * facetDotL_0) * facet_2;
                float backUp_0 = dot(back_4, into_3);
                if(backUp_0 <= 0.0f)
                {
                    shares_1 = share_22;
                    sum_12 = _S1912;
                    break;
                }
                float cosine_21 = - dot(back_4, _S1911);
                float particles_1 = OceanParticlePhaseAt_0(cosine_21) / OceanParticlePhase_0(-1.0f);
                float3 _S1913 = share_22 * (2.0f * (particles_1 + pure_3 * (OceanPurePhase_0(cosine_21) / OceanPurePhase_0(-1.0f) - particles_1) + many_3 * (1.0f - cosine_21 * cosine_21))) / (backUp_0 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_0));
                shares_1 = share_22;
                sum_12 = _S1913;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_3 = normalize(into_3 - -1.3556262254714966f * deviation_0 * _S1910);
                float facetDotL_1 = dot(facet_3, toLight_23);
                if(facetDotL_1 <= 0.0f)
                {
                    break;
                }
                float share_23 = 0.22207589447498322f * facetDotL_1 / dot(facet_3, into_3);
                float shares_2 = shares_1 + share_23;
                float3 back_5 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_1 * facetDotL_1)) - 0.746268630027771f * facetDotL_1) * facet_3;
                float backUp_1 = dot(back_5, into_3);
                if(backUp_1 <= 0.0f)
                {
                    shares_1 = shares_2;
                    break;
                }
                float cosine_22 = - dot(back_5, _S1911);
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
                float3 facet_4 = normalize(into_3 - 0.0f * deviation_0 * _S1910);
                float facetDotL_2 = dot(facet_4, toLight_23);
                if(facetDotL_2 <= 0.0f)
                {
                    break;
                }
                float share_24 = 0.53333330154418945f * facetDotL_2 / dot(facet_4, into_3);
                float shares_3 = shares_1 + share_24;
                float3 back_6 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_2 * facetDotL_2)) - 0.746268630027771f * facetDotL_2) * facet_4;
                float backUp_2 = dot(back_6, into_3);
                if(backUp_2 <= 0.0f)
                {
                    shares_1 = shares_3;
                    break;
                }
                float cosine_23 = - dot(back_6, _S1911);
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
                float3 facet_5 = normalize(into_3 - 1.3556262254714966f * deviation_0 * _S1910);
                float facetDotL_3 = dot(facet_5, toLight_23);
                if(facetDotL_3 <= 0.0f)
                {
                    break;
                }
                float share_25 = 0.22207589447498322f * facetDotL_3 / dot(facet_5, into_3);
                float shares_4 = shares_1 + share_25;
                float3 back_7 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_3 * facetDotL_3)) - 0.746268630027771f * facetDotL_3) * facet_5;
                float backUp_3 = dot(back_7, into_3);
                if(backUp_3 <= 0.0f)
                {
                    shares_1 = shares_4;
                    break;
                }
                float cosine_24 = - dot(back_7, _S1911);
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
                float3 facet_6 = normalize(into_3 - 2.8569700717926025f * deviation_0 * _S1910);
                float facetDotL_4 = dot(facet_6, toLight_23);
                if(facetDotL_4 <= 0.0f)
                {
                    break;
                }
                float share_26 = 0.011257399804890156f * facetDotL_4 / dot(facet_6, into_3);
                float shares_5 = shares_1 + share_26;
                float3 back_8 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_4 * facetDotL_4)) - 0.746268630027771f * facetDotL_4) * facet_6;
                float backUp_4 = dot(back_8, into_3);
                if(backUp_4 <= 0.0f)
                {
                    shares_1 = shares_5;
                    break;
                }
                float cosine_25 = - dot(back_8, _S1911);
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
    float3 normal_82;
    float3 covariance_16;
};

OceanSmooth_0 OceanSmoothAt_0(uint _S1914, int _S1915, float2 _S1916, float _S1917)
{
    float4 _S1918;
    float4 slopes_16;
    float dxz_15;
    float3 _S1919;
    float3 _S1920;
    float3 _S1921;
    float3 _S1922;
    float4 _S1923 = (float4)0.0f;
    OceanWaves_0 _S1924 = gSetModelInstances_gOceanData_0[_S1914][_S1915].waves_0;
    float2 wind_3 = gSetModelInstances_gOceanData_0[_S1914][_S1915].waves_0.wind_0.xy;
    OceanSmooth_0 smooth_1;
    float4 _S1925 = gSetModelInstances_gOceanData_0[_S1914][_S1915].surface_0;
    float _S1926 = gSetModelInstances_gOceanData_0[_S1914][_S1915].surface_0.z;
    float _S1927 = gSetModelInstances_gOceanData_0[_S1914][_S1915].surface_0.w;
    float _S1928 = wind_3.x;
    float _S1929 = wind_3.y;
    smooth_1.covariance_16 = 0.5f * _S1926 * (1.0f - _S1927) * float3(1.0f, 1.0f, 0.0f) + _S1926 * _S1927 * float3(_S1928 * _S1928, _S1929 * _S1929, _S1928 * _S1929);
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S1918 = _S1924.cascadeSizes_0;
                if(_S1917 >= (_S1924.cascadeSizes_0[0U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    slopes_16 = _S1923;
                    dxz_15 = 0.0f;
                    break;
                }
                float texelsWide_0 = _S1917 * 256.0f / _S1924.cascadeSizes_0[0U];
                float _S1930 = max(log2(texelsWide_0), 0.0f);
                float _S1931 = saturate(texelsWide_0 - 1.0f);
                OceanTiles_0 _S1932 = OceanTilesAt_0(_S1916, 0U, _S1924.cascadeSizes_0[0U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1919 = _S1932.weights_0;
                            if((_S1932.weights_0[0U]) <= 0.0f)
                            {
                                slopes_16 = _S1923;
                                dxz_15 = 0.0f;
                                break;
                            }
                            float2 uv_11 = _S1916 / _S1924.cascadeSizes_0[0U] + _S1932.offsets_0[0U];
                            float4 copySlopes_0 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S1930);
                            float4 moments_3 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S1930);
                            float4 _S1933 = _S1932.weights_0[0U] * copySlopes_0;
                            float _S1934 = _S1932.weights_0[0U] * moments_3.w;
                            float _S1935 = copySlopes_0.x;
                            float _S1936 = copySlopes_0.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1932.weights_0[0U] * _S1932.weights_0[0U] * _S1931 * float3(max(moments_3.x - _S1935 * _S1935, 0.0f), max(moments_3.y - _S1936 * _S1936, 0.0f), moments_3.z - _S1935 * _S1936);
                            slopes_16 = _S1933;
                            dxz_15 = _S1934;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1937 = _S1919;
                            if((_S1919[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_12 = _S1916 / _S1924.cascadeSizes_0[0U] + _S1932.offsets_0[1U];
                            float4 copySlopes_1 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S1930);
                            float4 moments_4 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S1930);
                            float4 slopes_17 = slopes_16 + _S1937[1U] * copySlopes_1;
                            float dxz_16 = dxz_15 + _S1937[1U] * moments_4.w;
                            float _S1938 = copySlopes_1.x;
                            float _S1939 = copySlopes_1.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1937[1U] * _S1937[1U] * _S1931 * float3(max(moments_4.x - _S1938 * _S1938, 0.0f), max(moments_4.y - _S1939 * _S1939, 0.0f), moments_4.z - _S1938 * _S1939);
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
                            float3 _S1940 = _S1919;
                            if((_S1919[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_13 = _S1916 / _S1924.cascadeSizes_0[0U] + _S1932.offsets_0[2U];
                            float4 copySlopes_2 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S1930);
                            float4 moments_5 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S1930);
                            float4 slopes_18 = slopes_16 + _S1940[2U] * copySlopes_2;
                            float dxz_17 = dxz_15 + _S1940[2U] * moments_5.w;
                            float _S1941 = copySlopes_2.x;
                            float _S1942 = copySlopes_2.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1940[2U] * _S1940[2U] * _S1931 * float3(max(moments_5.x - _S1941 * _S1941, 0.0f), max(moments_5.y - _S1942 * _S1942, 0.0f), moments_5.z - _S1941 * _S1942);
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
                float4 _S1943 = _S1918;
                if(_S1917 >= (_S1918[1U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_1 = _S1917 * 256.0f / _S1943[1U];
                float _S1944 = max(log2(texelsWide_1), 0.0f);
                float _S1945 = saturate(texelsWide_1 - 1.0f);
                OceanTiles_0 _S1946 = OceanTilesAt_0(_S1916, 1U, _S1943[1U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1920 = _S1946.weights_0;
                            if((_S1946.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_14 = _S1916 / _S1943[1U] + _S1946.offsets_0[0U];
                            float4 copySlopes_3 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S1944);
                            float4 moments_6 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S1944);
                            float4 slopes_19 = slopes_16 + _S1946.weights_0[0U] * copySlopes_3;
                            float dxz_18 = dxz_15 + _S1946.weights_0[0U] * moments_6.w;
                            float _S1947 = copySlopes_3.x;
                            float _S1948 = copySlopes_3.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1946.weights_0[0U] * _S1946.weights_0[0U] * _S1945 * float3(max(moments_6.x - _S1947 * _S1947, 0.0f), max(moments_6.y - _S1948 * _S1948, 0.0f), moments_6.z - _S1947 * _S1948);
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
                            float3 _S1949 = _S1920;
                            if((_S1920[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_15 = _S1916 / _S1943[1U] + _S1946.offsets_0[1U];
                            float4 copySlopes_4 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S1944);
                            float4 moments_7 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S1944);
                            float4 slopes_20 = slopes_16 + _S1949[1U] * copySlopes_4;
                            float dxz_19 = dxz_15 + _S1949[1U] * moments_7.w;
                            float _S1950 = copySlopes_4.x;
                            float _S1951 = copySlopes_4.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1949[1U] * _S1949[1U] * _S1945 * float3(max(moments_7.x - _S1950 * _S1950, 0.0f), max(moments_7.y - _S1951 * _S1951, 0.0f), moments_7.z - _S1950 * _S1951);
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
                            float3 _S1952 = _S1920;
                            if((_S1920[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_16 = _S1916 / _S1943[1U] + _S1946.offsets_0[2U];
                            float4 copySlopes_5 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S1944);
                            float4 moments_8 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S1944);
                            float4 slopes_21 = slopes_16 + _S1952[2U] * copySlopes_5;
                            float dxz_20 = dxz_15 + _S1952[2U] * moments_8.w;
                            float _S1953 = copySlopes_5.x;
                            float _S1954 = copySlopes_5.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1952[2U] * _S1952[2U] * _S1945 * float3(max(moments_8.x - _S1953 * _S1953, 0.0f), max(moments_8.y - _S1954 * _S1954, 0.0f), moments_8.z - _S1953 * _S1954);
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
                float4 _S1955 = _S1918;
                if(_S1917 >= (_S1918[2U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_2 = _S1917 * 256.0f / _S1955[2U];
                float _S1956 = max(log2(texelsWide_2), 0.0f);
                float _S1957 = saturate(texelsWide_2 - 1.0f);
                OceanTiles_0 _S1958 = OceanTilesAt_0(_S1916, 2U, _S1955[2U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1921 = _S1958.weights_0;
                            if((_S1958.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_17 = _S1916 / _S1955[2U] + _S1958.offsets_0[0U];
                            float4 copySlopes_6 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S1956);
                            float4 moments_9 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S1956);
                            float4 slopes_22 = slopes_16 + _S1958.weights_0[0U] * copySlopes_6;
                            float dxz_21 = dxz_15 + _S1958.weights_0[0U] * moments_9.w;
                            float _S1959 = copySlopes_6.x;
                            float _S1960 = copySlopes_6.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1958.weights_0[0U] * _S1958.weights_0[0U] * _S1957 * float3(max(moments_9.x - _S1959 * _S1959, 0.0f), max(moments_9.y - _S1960 * _S1960, 0.0f), moments_9.z - _S1959 * _S1960);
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
                            float3 _S1961 = _S1921;
                            if((_S1921[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_18 = _S1916 / _S1955[2U] + _S1958.offsets_0[1U];
                            float4 copySlopes_7 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S1956);
                            float4 moments_10 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S1956);
                            float4 slopes_23 = slopes_16 + _S1961[1U] * copySlopes_7;
                            float dxz_22 = dxz_15 + _S1961[1U] * moments_10.w;
                            float _S1962 = copySlopes_7.x;
                            float _S1963 = copySlopes_7.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1961[1U] * _S1961[1U] * _S1957 * float3(max(moments_10.x - _S1962 * _S1962, 0.0f), max(moments_10.y - _S1963 * _S1963, 0.0f), moments_10.z - _S1962 * _S1963);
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
                            float3 _S1964 = _S1921;
                            if((_S1921[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_19 = _S1916 / _S1955[2U] + _S1958.offsets_0[2U];
                            float4 copySlopes_8 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S1956);
                            float4 moments_11 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S1956);
                            float4 slopes_24 = slopes_16 + _S1964[2U] * copySlopes_8;
                            float dxz_23 = dxz_15 + _S1964[2U] * moments_11.w;
                            float _S1965 = copySlopes_8.x;
                            float _S1966 = copySlopes_8.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1964[2U] * _S1964[2U] * _S1957 * float3(max(moments_11.x - _S1965 * _S1965, 0.0f), max(moments_11.y - _S1966 * _S1966, 0.0f), moments_11.z - _S1965 * _S1966);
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
                float4 _S1967 = _S1918;
                if(_S1917 >= (_S1918[3U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_3 = _S1917 * 256.0f / _S1967[3U];
                float _S1968 = max(log2(texelsWide_3), 0.0f);
                float _S1969 = saturate(texelsWide_3 - 1.0f);
                OceanTiles_0 _S1970 = OceanTilesAt_0(_S1916, 3U, _S1967[3U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1922 = _S1970.weights_0;
                            if((_S1970.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_20 = _S1916 / _S1967[3U] + _S1970.offsets_0[0U];
                            float4 copySlopes_9 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S1968);
                            float4 moments_12 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S1968);
                            float4 slopes_25 = slopes_16 + _S1970.weights_0[0U] * copySlopes_9;
                            float dxz_24 = dxz_15 + _S1970.weights_0[0U] * moments_12.w;
                            float _S1971 = copySlopes_9.x;
                            float _S1972 = copySlopes_9.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1970.weights_0[0U] * _S1970.weights_0[0U] * _S1969 * float3(max(moments_12.x - _S1971 * _S1971, 0.0f), max(moments_12.y - _S1972 * _S1972, 0.0f), moments_12.z - _S1971 * _S1972);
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
                            float3 _S1973 = _S1922;
                            if((_S1922[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_21 = _S1916 / _S1967[3U] + _S1970.offsets_0[1U];
                            float4 copySlopes_10 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S1968);
                            float4 moments_13 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S1968);
                            float4 slopes_26 = slopes_16 + _S1973[1U] * copySlopes_10;
                            float dxz_25 = dxz_15 + _S1973[1U] * moments_13.w;
                            float _S1974 = copySlopes_10.x;
                            float _S1975 = copySlopes_10.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1973[1U] * _S1973[1U] * _S1969 * float3(max(moments_13.x - _S1974 * _S1974, 0.0f), max(moments_13.y - _S1975 * _S1975, 0.0f), moments_13.z - _S1974 * _S1975);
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
                            float3 _S1976 = _S1922;
                            if((_S1922[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_22 = _S1916 / _S1967[3U] + _S1970.offsets_0[2U];
                            float4 copySlopes_11 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S1968);
                            float4 moments_14 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S1968);
                            float4 slopes_27 = slopes_16 + _S1976[2U] * copySlopes_11;
                            float dxz_26 = dxz_15 + _S1976[2U] * moments_14.w;
                            float _S1977 = copySlopes_11.x;
                            float _S1978 = copySlopes_11.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1976[2U] * _S1976[2U] * _S1969 * float3(max(moments_14.x - _S1977 * _S1977, 0.0f), max(moments_14.y - _S1978 * _S1978, 0.0f), moments_14.z - _S1977 * _S1978);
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
    smooth_1.normal_82 = OceanSurfaceNormal_0(slopes_16, dxz_15, _S1916, _S1925.y);
    return smooth_1;
}

float3 OceanWaterLight_1(Surface_0 surface_19, float3 view_59, float3 toLight_24, bool distant_0)
{
    float upDotL_1 = dot(surface_19.seaUp_0, toLight_24);
    uint _S1979 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1980 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float3 seenNormal_0 = OceanSeenNormal_0(surface_19, view_59);
    bool _S1981;
    if(distant_0)
    {
        _S1981 = upDotL_1 > 0.0f;
    }
    else
    {
        _S1981 = false;
    }
    float3 into_4;
    float deviation_1;
    if(_S1981)
    {
        float seenUp_5;
        float3 seen_25 = OceanSeen_0(seenNormal_0, surface_19.seaUp_0, view_59, seenUp_5);
        float underL_1 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_1 * upDotL_1));
        float _S1982 = _S1980[int(0)].water_0.w;
        float3 along_8 = _S1982 / (underL_1 + seenUp_5) * (seenUp_5 * (0.746268630027771f * toLight_24 + (underL_1 - 0.746268630027771f * upDotL_1) * surface_19.seaUp_0) - underL_1 * seen_25);
        float3 along_9 = along_8 - dot(along_8, surface_19.seaUp_0) * surface_19.seaUp_0;
        OceanSmooth_0 _S1983 = OceanSmoothAt_0(_S1979, int(0), surface_19.seaPlace_0 + along_9.xz, max(max(2.0f * length(along_9), 0.5f * _S1982), surface_19.seaWide_0));
        float2 _S1984 = (toLight_24 - dot(_S1983.normal_82, toLight_24) * _S1983.normal_82).xz;
        float2 azimuth_0 = _S1984 / max(length(_S1984), 9.99999997475242708e-07f);
        float _S1985 = azimuth_0.x;
        float _S1986 = azimuth_0.y;
        float _S1987 = sqrt(max(_S1983.covariance_16.x * _S1985 * _S1985 + _S1983.covariance_16.y * _S1986 * _S1986 + 2.0f * _S1983.covariance_16.z * _S1985 * _S1986, 0.0f));
        into_4 = _S1983.normal_82;
        deviation_1 = _S1987;
    }
    else
    {
        into_4 = surface_19.seaUp_0;
        deviation_1 = 0.0f;
    }
    return surface_19.sea_0 * surface_19.diffuseColor_0 / 3.1415927410125732f * OceanWaterLit_0(_S1980[int(0)].waterPure_0.xyz, _S1980[int(0)].waterMany_0.xyz, seenNormal_0, into_4, view_59, toLight_24, deviation_1);
}

float3 OceanFoamLight_0(Surface_0 surface_20, float3 toLight_25, float nDotL_9)
{
    return surface_20.seaFoam_0 * (1.0f - surface_20.sea_0) * surface_20.diffuseColor_0 / 3.1415927410125732f * (saturate(dot(surface_20.seaUp_0, toLight_25)) - saturate(nDotL_9));
}

static float3 gShadingBeam_0 = (float3)0.0f;

static float3 gShadingFocused_0 = (float3)0.0f;

float3 EnvironmentSheenRadiance_0(int _S1988, float3 _S1989, float _S1990)
{
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S1988].samplerId_1], EnvironmentCoordinates_0(EnvironmentDirection_0(_S1989)), _S1990 * (gSetModelInstances_gEnvironment_0[_S1988].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}

float3 Shade_0(Surface_0 surface_21, float3 view_60, float3 position_95, float4 tracedBase_0, float4 tracedCoat_0)
{
    Surface_0 _S1991 = surface_21;
    float3 normal_83 = _S1991.normal_17;
    float roughness_34 = _S1991.roughness_10;
    float _S1992 = max(dot(_S1991.normal_17, view_60), 9.9999997473787516e-05f);
    float3 environmentSpecular_0 = EnvironmentSpecular_0(surface_21, view_60);
    SurfaceUnderSpecular_0(_S1991, environmentSpecular_0);
    float3 reflectionNormal_1 = ReflectionNormal_0(_S1991, view_60);
    float3 _S1993 = - view_60;
    float3 reflected_1 = DominantDirection_0(reflectionNormal_1, reflect(_S1993, reflectionNormal_1), roughness_34);
    float3 _S1994 = 2.0f * _S1992 * normal_83 - view_60;
    float3 _S1995 = EnvironmentRadiance_1(int(0), reflected_1, roughness_34);
    float3 environmentRadiance_0;
    if((_S1991.retroreflection_1) > 0.0f)
    {
        environmentRadiance_0 = lerp(_S1995, EnvironmentRadiance_1(int(0), DominantDirection_0(reflectionNormal_1, view_60, roughness_34), roughness_34), (float3)_S1991.retroreflection_1);
    }
    else
    {
        environmentRadiance_0 = _S1995;
    }
    float3 fogLight_6;
    float3 fogTransmittance_5;
    FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), reflected_1, position_95, roughness_34, fogLight_6, fogTransmittance_5);
    float3 _S1996 = environmentRadiance_0 * fogTransmittance_5 + fogLight_6;
    float3 water_5;
    bool _S1997 = EnvironmentUnderWater_0(int(0), position_95, reflected_1, water_5);
    if(_S1997)
    {
        environmentRadiance_0 = water_5;
    }
    else
    {
        environmentRadiance_0 = _S1996;
    }
    uint debugView_4 = DebugView_0();
    if((DebugViewGi_0(debugView_4)) != 0U)
    {
        float3 debug_4 = GiIrradiance_0(position_95, normal_83, GiDebug_0(), view_60);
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
    float4 near_2 = GiNearAtFragment_0();
    if(debugView_4 == 38U)
    {
        float _S1998 = near_2.w;
        if(_S1998 > 0.0f)
        {
            environmentRadiance_0 = near_2.xyz / _S1998;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    float _S1999 = near_2.w;
    bool _S2000 = _S1999 >= 0.0f;
    bool gather_0;
    if(_S2000)
    {
        gather_0 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearGather_0) != 0U;
    }
    else
    {
        gather_0 = false;
    }
    float gatherShare_0;
    if(gather_0)
    {
        gatherShare_0 = smoothstep(0.019999999552965164f, 0.10000000149011612f, _S1999);
    }
    else
    {
        gatherShare_0 = 0.0f;
    }
    bool gathered_1 = gatherShare_0 >= 1.0f;
    bool giMoving_0 = false;
    float4 _S2001 = (float4)0.0f;
    GiSample_0 gi_37;
    gi_37.r_14 = _S2001;
    gi_37.g_1 = _S2001;
    gi_37.b_7 = _S2001;
    gi_37.z_4 = _S2001;
    gi_37.last_5 = _S2001;
    gi_37.valid_3 = false;
    gi_37.inside_3 = false;
    gi_37.held_3 = 0.0f;
    gi_37.inside_3 = true;
    gi_37.held_3 = 1.0f;
    bool highlights_2;
    if(!gathered_1)
    {
        GiSeen_0 _S2002 = GiSeenFragment_0();
        if(_S1999 < 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = gather_0;
        }
        GiSample_0 _S2003 = GiSampleSurface_0(position_95, normal_83, view_60, _S2002, highlights_2, giMoving_0, true);
        gi_37 = _S2003;
    }
    float giTrust_1;
    if(gather_0)
    {
        if(gi_37.valid_3)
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
        if(_S2000)
        {
            giTrust_1 = GiLookupTrust_0(gi_37, giMoving_0);
        }
        else
        {
            giTrust_1 = 1.0f;
        }
    }
    float3 indirect_5;
    float tracedShare_1;
    if(gi_37.valid_3)
    {
        indirect_5 = GiEvaluate_0(gi_37, normal_83);
    }
    else
    {
        if(gi_37.inside_3)
        {
            tracedShare_1 = 0.0f;
        }
        else
        {
            tracedShare_1 = -1.0f;
        }
        indirect_5 = (float3)tracedShare_1;
    }
    if(gi_37.inside_3)
    {
        highlights_2 = (gi_37.held_3) < 1.0f;
    }
    else
    {
        highlights_2 = false;
    }
    if(highlights_2)
    {
        indirect_5 = lerp(EnvironmentIrradiance_0(int(0), normal_83, position_95.y), indirect_5, (float3)gi_37.held_3);
    }
    float3 diffuseEnvironment_0;
    if(gather_0)
    {
        uint show_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
        float3 light_51 = near_2.xyz / max(_S1999, 0.0010000000474974513f);
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 0U)
        {
            float3 _S2004 = EnvironmentIrradiance_0(int(0), normal_83, position_95.y);
            if(gathered_1)
            {
                tracedShare_1 = GiHeld_0(position_95);
            }
            else
            {
                tracedShare_1 = gi_37.held_3;
            }
            diffuseEnvironment_0 = lerp(_S2004, light_51, (float3)tracedShare_1);
        }
        else
        {
            diffuseEnvironment_0 = light_51;
        }
        if(show_1 == 2U)
        {
            indirect_5 = (float3)pow(saturate(_S1999), 2.2000000476837158f);
        }
        else
        {
            if(show_1 == 1U)
            {
                gather_0 = true;
            }
            else
            {
                gather_0 = !gi_37.valid_3;
            }
            if(gather_0)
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
        indirect_5 = GiNearIrradiance_0(near_2, indirect_5, giTrust_1);
    }
    float3 emitted_4 = EmitterIrradiance_0();
    if(debugView_4 == 34U)
    {
        gather_0 = true;
    }
    else
    {
        gather_0 = debugView_4 == 35U;
    }
    if(gather_0)
    {
        gather_0 = true;
    }
    else
    {
        gather_0 = debugView_4 == 36U;
    }
    if(gather_0)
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
            environmentRadiance_0 = EnvironmentIrradiance_0(int(0), normal_83, position_95.y);
        }
        return environmentRadiance_0;
    }
    bool _S2005 = (indirect_5.x) >= 0.0f;
    if(_S2005)
    {
        float3 _S2006 = EnvironmentIrradiance_0(int(0), normal_83, position_95.y);
        environmentRadiance_0 = ReflectionPredictedFrom_0(environmentRadiance_0, ReflectionPredictedIndirect_0(gi_37, indirect_5, saturate(Luminance_0(indirect_5) / max(Luminance_0(_S2006), 9.9999997473787516e-05f)), giTrust_1, ReflectionIndirectShare_0(roughness_34, EnvironmentSeenWhole_0(indirect_5, _S2006)), reflected_1));
    }
    bool _S2007 = TracedReflectionsOn_0();
    bool coatShown_0;
    float untraced_0;
    float unshadowed_1;
    float coatGlossyShare_0;
    if(_S2007)
    {
        float strength_5 = Luminance_0(environmentSpecular_0) * _S1991.occlusion_1;
        if(TracedGlossyHere_0())
        {
            bool _S2008 = debugView_4 == 0U;
            if(_S2008)
            {
                gather_0 = true;
            }
            else
            {
                gather_0 = debugView_4 == 13U;
            }
            if(gather_0)
            {
                gather_0 = true;
            }
            else
            {
                gather_0 = debugView_4 == 15U;
            }
            if(gather_0)
            {
                highlights_2 = true;
            }
            else
            {
                highlights_2 = debugView_4 == 37U;
            }
            if(highlights_2)
            {
                tracedShare_1 = TracedGlossyShare_0(roughness_34, strength_5);
            }
            else
            {
                tracedShare_1 = 0.0f;
            }
            float coatStrength_1 = 0.0f;
            if((_S1991.clearcoat_1) > 0.0f)
            {
                float3 _S2009 = ClearcoatReflected_0(_S1991, view_60, coatStrength_1);
            }
            if(_S2008)
            {
                gather_0 = true;
            }
            else
            {
                gather_0 = debugView_4 == 13U;
            }
            if(gather_0)
            {
                coatShown_0 = true;
            }
            else
            {
                coatShown_0 = debugView_4 == 37U;
            }
            if(coatShown_0)
            {
                gather_0 = (_S1991.clearcoat_1) > 0.0f;
            }
            else
            {
                gather_0 = false;
            }
            if(gather_0)
            {
                untraced_0 = TracedGlossyShare_0(_S1991.clearcoatRoughness_0, coatStrength_1);
            }
            else
            {
                untraced_0 = 0.0f;
            }
            if((_S1991.clearcoatRoughness_0) > 0.15000000596046448f)
            {
                gather_0 = true;
            }
            else
            {
                gather_0 = (ReflectionStride_0()) > 1U;
            }
            bool coat_1;
            if(gather_0)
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
            float tracedShare_2 = TracedShare_1(roughness_34, strength_5);
            if((tracedBase_0.w) > 0.0f)
            {
                float3 _S2010 = lerp(environmentRadiance_0, tracedBase_0.xyz, (float3)tracedShare_2);
                tracedShare_1 = tracedShare_2;
                environmentRadiance_0 = _S2010;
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
            gather_0 = true;
        }
        else
        {
            gather_0 = coatGlossyShare_0 > 0.0f;
        }
        if(gather_0)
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
        return _S1991.occlusion_1 * environmentSpecular_0 * environmentRadiance_0;
    }
    float3 _S2011 = _S1991.diffuseColor_0;
    if(_S2005)
    {
    }
    else
    {
        indirect_5 = EnvironmentIrradiance_0(int(0), normal_83, position_95.y);
    }
    float3 diffuseEnvironment_1 = _S2011 * indirect_5;
    if((_S1991.sea_0) > 0.0f)
    {
        diffuseEnvironment_0 = diffuseEnvironment_1 * (1.0f - _S1991.sea_0 + _S1991.sea_0 * OceanWaterSky_0(gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterPure_0.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterMany_0.xyz, OceanSeenNormal_0(_S1991, view_60), _S1991.seaUp_0, view_60));
    }
    else
    {
        diffuseEnvironment_0 = diffuseEnvironment_1;
    }
    if((_S1991.diffuseTransmission_1) > 0.0f)
    {
        float3 _S2012 = - normal_83;
        float3 behind_4 = GiIrradiance_0(position_95, _S2012, 0U, (float3)0.0f);
        float3 _S2013 = _S1991.diffuseTransmissionColor_0;
        if((behind_4.x) >= 0.0f)
        {
            indirect_5 = behind_4;
        }
        else
        {
            indirect_5 = EnvironmentIrradiance_0(int(0), _S2012, position_95.y);
        }
        diffuseEnvironment_0 = lerp(diffuseEnvironment_0, _S2013 * indirect_5, (float3)_S1991.diffuseTransmission_1);
    }
    float3 result_25 = _S1991.occlusion_1 * (diffuseEnvironment_0 + environmentSpecular_0 * environmentRadiance_0) + _S1991.transmitted_0 * (1.0f - environmentSpecular_0);
    float _S2014 = max(_S1991.sheenColor_0.x, max(_S1991.sheenColor_0.y, _S1991.sheenColor_0.z));
    float sheenAlbedoView_0 = SheenAlbedo_0(_S1992, _S1991.sheenRoughness_0);
    bool _S2015 = _S2014 > 0.0f;
    float3 result_26;
    if(_S2015)
    {
        result_26 = result_25 * (1.0f - _S2014 * sheenAlbedoView_0) + _S1991.occlusion_1 * _S1991.sheenColor_0 * sheenAlbedoView_0 * EnvironmentSheenRadiance_0(int(0), reflect(_S1993, normal_83), _S1991.sheenRoughness_0);
    }
    else
    {
        result_26 = result_25;
    }
    float coatFresnel_0 = ClearcoatFresnel_0(_S1991, view_60);
    float _S2016 = max(dot(_S1991.clearcoatNormal_0, view_60), 9.9999997473787516e-05f);
    float _S2017 = max(_S1991.clearcoatRoughness_0 * _S1991.clearcoatRoughness_0, 0.0010000000474974513f);
    if((_S1991.clearcoat_1) > 0.0f)
    {
        gatherShare_0 = SpecularEnergyCompensation_0((float3)0.039999999105930328f, EnvironmentBrdfTerms_0(_S1991.clearcoatRoughness_0, _S2016)).x;
    }
    else
    {
        gatherShare_0 = 1.0f;
    }
    float3 attenuation_8;
    if((_S1991.clearcoat_1) > 0.0f)
    {
        float coatStrength_2;
        float3 coatReflected_0 = ClearcoatReflected_0(_S1991, view_60, coatStrength_2);
        float3 _S2018 = EnvironmentRadiance_1(int(0), coatReflected_0, _S1991.clearcoatRoughness_0);
        if(_S2007)
        {
            untraced_0 = TracedShare_1(_S1991.clearcoatRoughness_0, coatStrength_2);
        }
        else
        {
            untraced_0 = 0.0f;
        }
        if(TracedGlossyHere_0())
        {
            if(coatGlossyShare_0 > 0.0f)
            {
                attenuation_8 = _S2018 * (1.0f - coatGlossyShare_0);
            }
            else
            {
                attenuation_8 = _S2018;
            }
        }
        else
        {
            if((tracedCoat_0.w) > 0.0f)
            {
                attenuation_8 = lerp(_S2018, tracedCoat_0.xyz, (float3)untraced_0);
            }
            else
            {
                attenuation_8 = _S2018;
            }
        }
        result_26 = result_26 * (1.0f - coatFresnel_0) + _S1991.occlusion_1 * _S1991.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, _S1991.clearcoatRoughness_0, _S2016) * attenuation_8;
    }
    if(debugView_4 == 13U)
    {
        return result_26;
    }
    if(debugView_4 == 12U)
    {
        result_26 = (float3)0.0f;
    }
    if(TracedGlossyHere_0())
    {
        untraced_0 = 1.0f - tracedShare_1;
    }
    else
    {
        untraced_0 = 1.0f - TracedGlossyShare_0(roughness_34, 1.0f);
    }
    bool _S2019 = (emitted_4.x) >= 0.0f;
    if(_S2019)
    {
        gather_0 = untraced_0 > 0.0f;
    }
    else
    {
        gather_0 = false;
    }
    if(gather_0)
    {
        highlights_2 = coatGlossyShare_0 <= 0.0f;
    }
    else
    {
        highlights_2 = false;
    }
    if(highlights_2)
    {
        float3 _S2020 = EmitterSpecular_0(_S1991, view_60, position_95);
        environmentRadiance_0 = _S2020;
    }
    else
    {
        environmentRadiance_0 = (float3)0.0f;
    }
    float3 specular_8 = EmitterSpecularOverFrames_0(environmentRadiance_0, highlights_2);
    if(_S2019)
    {
        result_26 = result_26 + _S1991.diffuseColor_0 * emitted_4;
    }
    if(highlights_2)
    {
        result_26 = result_26 + untraced_0 * specular_8;
    }
    uint clusterFirst_2;
    uint clusterCount_2;
    bool _S2021 = ClusterLights_0(position_95, clusterFirst_2, clusterCount_2);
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
    uint lightIt_5;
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
            if(_S2021)
            {
                lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
            }
            else
            {
                lightIt_5 = clusterIt_2;
            }
            LightData_0 light_52 = gSetModelInstances_gLights_0.Load(lightIt_5);
            float3 toLight_26;
            float _S2022 = LightFalloff_0(light_52, position_95, toLight_26);
            float weight_19 = _S2022 * saturate(dot(normal_83, toLight_26)) * Luminance_0(light_52.intensity_0.xyz);
            if(weight_19 <= 0.0f)
            {
                clusterIt_2 = clusterIt_2 + 1U;
                continue;
            }
            float unshadowed_2 = unshadowed_1 + weight_19;
            float3 _S2023 = ShadowFactor_0(lightIt_5, light_52, position_95, _S1991.geometryNormal_7, toLight_26);
            float reaching_1 = reaching_0 + weight_19 * Luminance_0(_S2023);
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
    gShadingAway_0 = _S1991.geometryNormal_7.xz;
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
        if(_S2021)
        {
            lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
        }
        else
        {
            lightIt_5 = clusterIt_2;
        }
        if(LightOutOfRange_0(lightIt_5, position_95))
        {
            clusterIt_2 = clusterIt_2 + 1U;
            continue;
        }
        LightData_0 light_53 = gSetModelInstances_gLights_0.Load(lightIt_5);
        float3 toLight_27;
        float3 _S2024 = (float3)0.0f;
        float3 unfocused_6 = _S2024;
        float swing_6 = 0.0f;
        if((_S1991.sea_0) > 0.0f)
        {
            gather_0 = true;
        }
        else
        {
            gather_0 = (_S1991.seaFoam_0) > 0.0f;
        }
        if(gather_0)
        {
            float3 _S2025 = LightAttenuation_0(lightIt_5, light_53, position_95, _S1991.geometryNormal_7, toLight_27);
            environmentRadiance_0 = _S2025;
        }
        else
        {
            float3 _S2026 = LightAttenuationWater_0(lightIt_5, light_53, position_95, _S1991.geometryNormal_7, toLight_27, unfocused_6, swing_6);
            environmentRadiance_0 = _S2026;
        }
        float3 toMirror_3 = _S2024;
        float3 mirroredUnfocused_0 = _S2024;
        float mirroredSwing_0 = 0.0f;
        if((_S1991.sea_0) > 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = (_S1991.seaFoam_0) > 0.0f;
        }
        if(highlights_2)
        {
            indirect_5 = _S2024;
        }
        else
        {
            float3 _S2027 = LightMirror_0(lightIt_5, light_53, position_95, _S1991.geometryNormal_7, toMirror_3, mirroredUnfocused_0, mirroredSwing_0);
            indirect_5 = _S2027;
        }
        uint _S2028;
        if(Skipped_0(12288U))
        {
            _S2028 = 1U;
        }
        else
        {
            _S2028 = 2U;
        }
        attenuation_8 = environmentRadiance_0;
        uint wayIt_0 = 0U;
        float3 result_27 = result_26;
        for(;;)
        {
            if(wayIt_0 < _S2028)
            {
            }
            else
            {
                break;
            }
            if(wayIt_0 == 1U)
            {
                toLight_27 = toMirror_3;
                unfocused_6 = mirroredUnfocused_0;
                swing_6 = mirroredSwing_0;
                attenuation_8 = indirect_5;
            }
            if(all(attenuation_8 <= 0.0f))
            {
                wayIt_0 = wayIt_0 + 1U;
                continue;
            }
            float3 halfway_2 = normalize(toLight_27 + view_60);
            float vDotH_0 = saturate(dot(view_60, halfway_2));
            float nDotL_10 = dot(normal_83, toLight_27);
            float3 lit_12;
            float3 lit_13;
            if(nDotL_10 > 0.0f)
            {
                float nDotH_5 = saturate(dot(normal_83, halfway_2));
                float3 lit_14 = BaseLobe_0(_S1991, view_60, toLight_27, nDotL_10);
                if((_S1991.retroreflection_1) > 0.0f)
                {
                    lit_12 = lerp(lit_14, BaseLobe_0(_S1991, _S1994, toLight_27, nDotL_10), (float3)_S1991.retroreflection_1);
                }
                else
                {
                    lit_12 = lit_14;
                }
                float3 lit_15 = lit_12 * nDotL_10;
                if(_S2015)
                {
                    lit_13 = lit_15 * min(1.0f - _S2014 * sheenAlbedoView_0, 1.0f - _S2014 * SheenAlbedo_0(nDotL_10, _S1991.sheenRoughness_0)) + _S1991.sheenColor_0 * DistributionCharlie_0(nDotH_5, _S1991.sheenRoughness_0) * VisibilitySheen_0(nDotL_10, _S1992, _S1991.sheenRoughness_0) * nDotL_10;
                }
                else
                {
                    lit_13 = lit_15;
                }
                lit_12 = lit_13;
            }
            else
            {
                lit_12 = _S2024;
            }
            if((_S1991.sea_0) > 0.0f)
            {
                lit_13 = lit_12 + OceanWaterLight_1(_S1991, view_60, toLight_27, (light_53.type_0) == 0U);
            }
            else
            {
                lit_13 = lit_12;
            }
            float3 lit_16;
            if((_S1991.seaFoam_0) > 0.0f)
            {
                lit_16 = lit_13 + OceanFoamLight_0(_S1991, toLight_27, nDotL_10);
            }
            else
            {
                lit_16 = lit_13;
            }
            if((_S1991.diffuseTransmission_1) > 0.0f)
            {
                coatShown_0 = nDotL_10 < 0.0f;
            }
            else
            {
                coatShown_0 = false;
            }
            float3 lit_17;
            if(coatShown_0)
            {
                lit_17 = lit_16 + _S1991.diffuseTransmission_1 * _S1991.diffuseTransmissionColor_0 / 3.1415927410125732f * - nDotL_10;
            }
            else
            {
                lit_17 = lit_16;
            }
            float coatNDotL_0 = dot(_S1991.clearcoatNormal_0, toLight_27);
            float3 lit_18;
            if((_S1991.clearcoat_1) > 0.0f)
            {
                float3 lit_19 = lit_17 * (1.0f - coatFresnel_0);
                if(coatNDotL_0 > 0.0f)
                {
                    lit_18 = lit_19 + _S1991.clearcoat_1 * gatherShare_0 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, vDotH_0) * DistributionGgx_0(saturate(dot(_S1991.clearcoatNormal_0, halfway_2)), _S2017) * VisibilitySmithGgxCorrelated_0(coatNDotL_0, _S2016, _S2017) * coatNDotL_0;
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
            float3 _S2029 = lit_18 * light_53.intensity_0.xyz;
            float3 result_28 = result_27 + _S2029 * attenuation_8;
            float3 beam_0 = _S2029 * unfocused_6;
            gShadingBeam_0 = gShadingBeam_0 + beam_0;
            gShadingFocused_0 = gShadingFocused_0 + beam_0 * swing_6;
            result_27 = result_28;
            wayIt_0 = wayIt_0 + 1U;
        }
        result_26 = result_27;
        clusterIt_2 = clusterIt_2 + 1U;
    }
    return result_26;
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

bool MaterialOcean_0(uint _S2030)
{
    bool _S2031;
    if(!Skipped_0(4096U))
    {
        _S2031 = (gSetMaterial_gMaterialData_0[_S2030].ocean_0) == 1U;
    }
    else
    {
        _S2031 = false;
    }
    return _S2031;
}

bool MaterialSeabed_0(uint _S2032)
{
    bool _S2033;
    if(!Skipped_0(4096U))
    {
        _S2033 = (gSetMaterial_gMaterialData_0[_S2032].ocean_0) == 2U;
    }
    else
    {
        _S2033 = false;
    }
    return _S2033;
}

bool Layer_0(uint _S2034, uint _S2035)
{
    return ((gSetMaterial_gMaterialData_0[_S2034].flags_0) & _S2035) != 0U;
}

float3 MultiscatterColor_0(uint _S2036, float4 _S2037)
{
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S2036].multiscatterColor_0.xyz;
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S2036].flags_0) & 2147483648U) != 0U)
    {
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S2036].multiscatterColorView_0, _S2037).xyz;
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
    float2 _S2038 = float2(1.0f, 0.0f);
    float3 _S2039 = float3(0.0f, 1.0f, 0.0f);
    float oceanBubbles_0;
    float oceanFoam_0;
    float oceanRoughness_0;
    float oceanWide_0;
    float oceanAnisotropy_0;
    float3 oceanUp_0;
    float2 oceanAlong_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        OceanPixel_0 pixel_8 = OceanPixelAt_0(v_10.texCoord01_0.xy);
        v_10.normal_1 = pixel_8.normal_10;
        oceanBubbles_0 = pixel_8.bubbles_0;
        oceanFoam_0 = pixel_8.foam_0;
        oceanRoughness_0 = pixel_8.roughness_7;
        oceanUp_0 = pixel_8.up_0;
        oceanWide_0 = pixel_8.wide_0;
        oceanAnisotropy_0 = pixel_8.anisotropy_1;
        oceanAlong_0 = pixel_8.along_2;
    }
    else
    {
        oceanBubbles_0 = 0.0f;
        oceanFoam_0 = 0.0f;
        oceanRoughness_0 = 0.0f;
        oceanUp_0 = _S2039;
        oceanWide_0 = 0.0f;
        oceanAnisotropy_0 = 0.0f;
        oceanAlong_0 = _S2038;
    }
    if(MaterialSeabed_0(input_0.materialId_2))
    {
        v_10.normal_1 = SeabedNormal_0(v_10.texCoord01_0.xy);
    }
    float4 _S2040 = gSetMaterial_gMaterialData_0[materialId_3].color_0;
    float4 color_21 = v_10.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        color_21.xyz = lerp(color_21.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].bubbleWater_0.xyz * _S2040.xyz, (float3)oceanBubbles_0);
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
    float _S2041 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {
        color_21.xyz = color_21.xyz * GroundPattern_0(v_10.texCoord01_0.xy, _S2041, gSetMaterial_gMaterialData_0[materialId_3].groundPattern_0);
    }
    uint _S2042 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;
    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_14 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, v_10.texCoord01_0);
        if((sample_14.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {
            CutOutFragment_0();
        }
        color_21 = color_21 * sample_14;
    }
    bool unlit_0;
    if((_S2042 & 2U) != 0U)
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
        unlit_0 = (_S2042 & 64U) != 0U;
    }
    float3 normal_84;
    if(unlit_0)
    {
        normal_84 = float3(0.0f, 0.0f, 1.0f);
    }
    else
    {
        normal_84 = normalize(v_10.normal_1);
    }
    float3 geometryNormal_20 = faceSign_2 * normal_84;
    bool _S2043;
    if(!unlit_0)
    {
        _S2043 = (_S2042 & 4U) != 0U;
    }
    else
    {
        _S2043 = false;
    }
    if(_S2043)
    {
        normal_84 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_84, v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
    }
    else
    {
        normal_84 = geometryNormal_20;
    }
    float4 _S2044 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;
    float3 emissive_2;
    if((_S2042 & 8U) != 0U)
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
        if((_S2042 & 64U) != 0U)
        {
            unlitEmissive_0 = (float3)0.0f;
        }
        else
        {
            unlitEmissive_0 = emissive_2;
        }
        float3 value_6;
        bool _S2045 = DebugSurfaceValue_0(debugView_5, color_21.xyz, normal_84, geometryNormal_20, 1.0f, 0.0f, 1.0f, input_0.materialId_2, v_10.texCoord01_0.xy, value_6);
        if(_S2045)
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
    float roughness_35;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        roughness_35 = lerp(oceanRoughness_0, 1.0f, oceanFoam_0);
    }
    else
    {
        roughness_35 = gSetMaterial_gMaterialData_0[materialId_3].roughness_0;
    }
    float metallic_8;
    if((_S2042 & 32U) != 0U)
    {
        float2 sample_15 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].metallicRoughnessView_0, v_10.texCoord01_0).xy;
        float roughness_36 = roughness_35 * sample_15.x;
        metallic_8 = metallic_7 * sample_15.y;
        roughness_35 = roughness_36;
    }
    else
    {
        metallic_8 = metallic_7;
    }
    float occlusion_2;
    if((_S2042 & 16U) != 0U)
    {
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, v_10.texCoord01_0).x, _S2044.w);
    }
    else
    {
        occlusion_2 = 1.0f;
    }
    float _S2046 = 1.0f - oceanFoam_0;
    float specular_9 = gSetMaterial_gMaterialData_0[materialId_3].specular_0 * _S2046;
    float specular_10;
    if((_S2042 & 128U) != 0U)
    {
        specular_10 = specular_9 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, v_10.texCoord01_0).x;
    }
    else
    {
        specular_10 = specular_9;
    }
    float4 _S2047 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;
    float4 specularColor_3 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);
    float4 specularColor_4;
    if((_S2042 & 256U) != 0U)
    {
        specularColor_4 = specularColor_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularColorView_0, v_10.texCoord01_0);
    }
    else
    {
        specularColor_4 = specularColor_3;
    }
    Surface_0 surface_22;
    surface_22.occlusion_1 = occlusion_2;
    surface_22.normal_17 = normal_84;
    surface_22.geometryNormal_7 = geometryNormal_20;
    surface_22.sea_0 = sea_5;
    surface_22.seaUp_0 = oceanUp_0;
    surface_22.seaPlace_0 = v_10.texCoord01_0.xy;
    surface_22.seaWide_0 = oceanWide_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        oceanBubbles_0 = 0.80000001192092896f;
    }
    else
    {
        oceanBubbles_0 = 0.0f;
    }
    surface_22.seaFoam_0 = oceanBubbles_0;
    surface_22.clearcoat_1 = 0.0f;
    surface_22.clearcoatRoughness_0 = 0.0f;
    surface_22.clearcoatNormal_0 = geometryNormal_20;
    if(Layer_0(input_0.materialId_2, 1024U))
    {
        float4 _S2048 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;
        surface_22.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S2042 & 2048U) != 0U)
        {
            surface_22.clearcoat_1 = surface_22.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, v_10.texCoord01_0).x;
        }
        surface_22.clearcoatRoughness_0 = _S2048.y;
        if((_S2042 & 4096U) != 0U)
        {
            surface_22.clearcoatRoughness_0 = surface_22.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, v_10.texCoord01_0).x;
        }
        if((_S2042 & 8192U) != 0U)
        {
            surface_22.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S2048.z, normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
        }
    }
    float3 _S2049 = (float3)0.0f;
    surface_22.sheenColor_0 = _S2049;
    surface_22.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {
        float4 _S2050 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;
        surface_22.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S2042 & 32768U) != 0U)
        {
            surface_22.sheenColor_0 = surface_22.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, v_10.texCoord01_0).xyz;
        }
        surface_22.sheenRoughness_0 = _S2050.w;
        if((_S2042 & 65536U) != 0U)
        {
            surface_22.sheenRoughness_0 = surface_22.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, v_10.texCoord01_0).x;
        }
    }
    float outsideIor_2 = SurroundingIor_0(v_10.position_0);
    if((_S2042 & 512U) != 0U)
    {
        surface_22.f0_4 = specularColor_4.xyz;
        surface_22.f90_3 = 1.0f;
        surface_22.diffuseColor_0 = color_21.xyz;
        surface_22.roughness_10 = 1.0f - saturate(gSetMaterial_gMaterialData_0[materialId_3].roughness_0 * specularColor_4.w);
    }
    else
    {
        float3 _S2051 = (float3)metallic_8;
        surface_22.f0_4 = lerp(DielectricFresnel0_0(_S2047.w, outsideIor_2, specularColor_4.xyz, specular_10), color_21.xyz, _S2051);
        surface_22.f90_3 = lerp(specular_10, 1.0f, metallic_8);
        surface_22.diffuseColor_0 = lerp(color_21.xyz, _S2049, _S2051);
        surface_22.roughness_10 = roughness_35;
    }
    uint viewId_8 = gShadingViewId_0;
    float3 view_61 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - v_10.position_0);
    surface_22.transmitted_0 = _S2049;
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
        float4 _S2052 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S2042 & 262144U) != 0U)
        {
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionSpread_0 = transmission_3;
        }
        float transmissionThickness_1 = _S2052.y;
        if((_S2042 & 524288U) != 0U)
        {
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionIor_0 = transmissionThickness_1;
        }
        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S2047.w;
        float _S2053 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S2052.w;
        surface_22.diffuseColor_0 = surface_22.diffuseColor_0 * (1.0f - transmissionSpread_0);
        float _S2054 = transmissionSpread_0;
        transmissionSpread_0 = _S2053;
        transmissionIor_0 = transmissionIor_1;
        transmission_2 = _S2054;
        transmissionThickness_0 = transmissionThickness_2;
    }
    else
    {
        transmissionSpread_0 = 0.0f;
        transmissionIor_0 = 1.0f;
        transmission_2 = 0.0f;
        transmissionThickness_0 = 0.0f;
    }
    surface_22.anisotropy_2 = 0.0f;
    surface_22.anisotropyT_0 = _S2049;
    surface_22.anisotropyB_0 = _S2049;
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
        float4 _S2055 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;
        float strength_6 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;
        float2 direction_43;
        if((_S2042 & 2097152U) != 0U)
        {
            TextureView_0 _S2056 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);
            frameView_0 = _S2056;
            float3 sample_16 = SampleView_0(_S2056, ViewTexCoord_0(_S2056, v_10.texCoord01_0)).xyz;
            float strength_7 = strength_6 * sample_16.z;
            direction_43 = sample_16.xy * 2.0f - 1.0f;
            thickness_7 = strength_7;
        }
        else
        {
            direction_43 = _S2038;
            thickness_7 = strength_6;
        }
        float _S2057 = _S2055.y;
        float _S2058 = direction_43.x;
        float _S2059 = _S2055.z;
        float _S2060 = direction_43.y;
        float3x3 frame_4 = SurfaceFrame_0(normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, frameView_0, faceSign_2);
        float3 t_17 = (_S2057 * _S2058 - _S2059 * _S2060) * frame_4[int(0)] - (_S2059 * _S2058 + _S2057 * _S2060) * frame_4[int(1)];
        float3 t_18 = t_17 - normal_84 * dot(normal_84, t_17);
        if((dot(t_18, t_18)) > 9.99999993922529029e-09f)
        {
            surface_22.anisotropy_2 = saturate(thickness_7);
            float3 _S2061 = normalize(t_18);
            surface_22.anisotropyT_0 = _S2061;
            surface_22.anisotropyB_0 = cross(normal_84, _S2061);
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
        float3 t_20 = t_19 - normal_84 * dot(normal_84, t_19);
        if((dot(t_20, t_20)) > 9.99999993922529029e-09f)
        {
            surface_22.anisotropy_2 = oceanAnisotropy_0 * _S2046;
            float3 _S2062 = normalize(t_20);
            surface_22.anisotropyT_0 = _S2062;
            surface_22.anisotropyB_0 = cross(normal_84, _S2062);
        }
    }
    surface_22.iridescence_1 = 0.0f;
    surface_22.iridescenceFresnel_0 = _S2049;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {
        float4 _S2063 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;
        surface_22.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S2042 & 8388608U) != 0U)
        {
            surface_22.iridescence_1 = surface_22.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, v_10.texCoord01_0).x;
        }
        float _S2064 = _S2063.w;
        if((_S2042 & 16777216U) != 0U)
        {
            thickness_7 = lerp(_S2063.z, _S2064, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, v_10.texCoord01_0).x);
        }
        else
        {
            thickness_7 = _S2064;
        }
        surface_22.iridescenceFresnel_0 = IridescenceFresnel_0(outsideIor_2, _S2063.y, max(dot(normal_84, view_61), 9.9999997473787516e-05f), thickness_7, surface_22.f0_4);
    }
    surface_22.diffuseTransmission_1 = 0.0f;
    surface_22.diffuseTransmissionColor_0 = _S2049;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {
        float4 _S2065 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;
        surface_22.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S2042 & 67108864U) != 0U)
        {
            surface_22.diffuseTransmission_1 = surface_22.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, v_10.texCoord01_0).x;
        }
        surface_22.diffuseTransmissionColor_0 = _S2065.xyz;
        if((_S2042 & 134217728U) != 0U)
        {
            surface_22.diffuseTransmissionColor_0 = surface_22.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, v_10.texCoord01_0).xyz;
        }
    }
    float3 _S2066 = (float3)1.0f;
    if((surface_22.diffuseTransmission_1) > 0.0f)
    {
        float4 _S2067 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float thickness_8 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S2042 & 524288U) != 0U)
        {
            thickness_7 = thickness_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            thickness_7 = thickness_8;
        }
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S2067.z, thickness_7 * input_0.modelScale_0);
    }
    else
    {
        unlitEmissive_0 = _S2066;
    }
    surface_22.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_22.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S2042 & 536870912U) != 0U)
        {
            surface_22.retroreflection_1 = surface_22.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, v_10.texCoord01_0).x;
        }
    }
    float3 value_7;
    bool _S2068 = DebugSurfaceValue_0(debugView_5, color_21.xyz, normal_84, geometryNormal_20, surface_22.roughness_10, metallic_8, occlusion_2, input_0.materialId_2, v_10.texCoord01_0.xy, value_7);
    if(_S2068)
    {
        return float4(value_7, color_21.w);
    }
    float3 scattered_1 = _S2049;
    if(Layer_0(input_0.materialId_2, 1073741824U))
    {
        unlit_0 = (surface_22.diffuseTransmission_1) > 0.0f;
    }
    else
    {
        unlit_0 = false;
    }
    if(unlit_0)
    {
        float3 _S2069 = MultiscatterColor_0(input_0.materialId_2, v_10.texCoord01_0);
        if(scatterPass_0)
        {
            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, v_10.position_0);
            if(measured_0 >= 0.0f)
            {
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);
            }
            float3 _S2070 = ScatterLight_0(surface_22, view_61, v_10.position_0, _S2069, unlitEmissive_0);
            return float4(_S2070, float(input_0.materialId_2 + 1U));
        }
        bool _S2071 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);
        if(!_S2071)
        {
            float3 _S2072 = ScatterLight_0(surface_22, view_61, v_10.position_0, _S2069, unlitEmissive_0);
            scattered_1 = _S2072;
        }
        scattered_1 = scattered_1 * ((1.0f - metallic_8) * (1.0f - surface_22.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_22, view_61)));
        unlitEmissive_0 = _S2049;
    }
    else
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
    }
    float _S2073 = 1.0f - metallic_8;
    surface_22.diffuseTransmissionColor_0 = surface_22.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S2073 * (1.0f - transmission_2));
    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_22, view_61));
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
        surface_22.roughness_10 = oceanRoughness_0;
        if((surface_22.anisotropy_2) > 0.0f)
        {
            surface_22.anisotropy_2 = oceanAnisotropy_0;
        }
        float3 below_10 = ShadeSeaBelow_0(surface_22, view_61, v_10.position_0, oceanFoam_0);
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
    uint rayIt_2 = 0U;
    for(;;)
    {
        if(rayIt_2 < 5U)
        {
        }
        else
        {
            break;
        }
        traced_6[rayIt_2] = (float4)0.0f;
        rayIt_2 = rayIt_2 + 1U;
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
        bool _S2074 = FragmentHelper_0();
        unlit_0 = !_S2074;
    }
    else
    {
        unlit_0 = false;
    }
    uint channel_1;
    if(unlit_0)
    {
        float3  directions_1[int(5)];
        rayIt_2 = 0U;
        for(;;)
        {
            if(rayIt_2 < 5U)
            {
            }
            else
            {
                break;
            }
            directions_1[rayIt_2] = _S2049;
            rayIt_2 = rayIt_2 + 1U;
        }
        float  shares_6[int(2)];
        SharpReflections_0(surface_22, view_61, directions_1[0U], shares_6[int(0)], directions_1[1U], shares_6[int(1)]);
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
            uint _S2075 = 2U + channel_1;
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
                bool _S2076 = TransmittedTraced_0(normal_84, view_61, v_10.position_0, surface_22.roughness_10, oceanUp_0[channel_1], transmissionThickness_0, viewId_8, channel_1, directions_1[_S2075]);
                _S2043 = _S2076;
            }
            else
            {
                _S2043 = false;
            }
            tracing_0[_S2075] = _S2043;
            channel_1 = channel_1 + 1U;
        }
        TracedFragmentRays_0(v_10.position_0, geometryNormal_20, directions_1, tracing_0, TransmissionSolid_0(transmissionThickness_0), gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, traced_6);
        if(transmission_2 > 0.0f)
        {
            GlassLight_0(surface_22.roughness_10, dispersion_1, traced_6);
        }
    }
    if(transmission_2 > 0.0f)
    {
        float3 light_54;
        channel_1 = 0U;
        for(;;)
        {
            if(dispersion_1)
            {
                rayIt_2 = 3U;
            }
            else
            {
                rayIt_2 = 1U;
            }
            if(channel_1 < rayIt_2)
            {
            }
            else
            {
                break;
            }
            float3 channelLight_0 = TransmittedLight_0(normal_84, view_61, v_10.position_0, surface_22.roughness_10, oceanUp_0[channel_1], transmissionThickness_0, gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, viewId_8, traced_6[2U + channel_1]);
            if(dispersion_1)
            {
                light_54[channel_1] = channelLight_0[channel_1];
            }
            else
            {
                light_54 = channelLight_0;
            }
            channel_1 = channel_1 + 1U;
        }
        surface_22.transmitted_0 = transmission_2 * _S2073 * color_21.xyz * light_54;
    }
    float3 shaded_0 = Shade_0(surface_22, view_61, v_10.position_0, traced_6[0U], traced_6[1U]);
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
    uint3 bits_4 = f32tof16(clamp(color_22, (float3)0.0f, (float3)65000.0f));
    return ((((bits_4.x) >> int(4)) & 2047U) | ((((bits_4.y) >> int(4)) & 2047U) << int(11))) | ((((bits_4.z) >> int(5)) & 1023U) << int(22));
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
    float _S2077 = color_23.w;
    if(_S2077 <= 0.0f)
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
    OitNode_0 result_29;
    float _S2078 = saturate(_S2077);
    result_29.color_2 = PackR11G11B10_0(color_23.xyz * _S2078);
    result_29.alphaDepth_0 = (uint(_S2078 * 255.0f + 0.5f) << int(24)) | ((1065353216U - asuint(saturate(input_1.hPos_0.z))) >> int(6));
    result_29.next_0 = next_6;
    gSetGlobalBuffers_gOitNodes_0[node_3] = result_29;
    return;
}

