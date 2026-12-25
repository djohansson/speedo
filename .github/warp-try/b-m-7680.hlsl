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
    uint textureId_0;
    uint samplerId_0;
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

Texture2D<float4 >  gSetGlobalTextures_gTextures_0[int(1024)] : register(t0, space2);

Texture3D<float4 >  gSetGlobalTextures_gGiVolumes_0[int(5)] : register(t1025, space2);

Texture3D<float4 >  gSetGlobalTextures_gAerialPerspective_0[int(3)] : register(t1031, space2);

Texture3D<float4 > gSetGlobalTextures_gFogVolume_0 : register(t1036, space2);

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
    uint textureId_1;
    uint samplerId_1;
    uint texCoordSet_0;
    uint flags_1;
};

StructuredBuffer<TextureView_0 > gSetMaterial_gTextureViews_0 : register(t1, space6);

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

StructuredBuffer<uint > gSetGlobalBuffers_gIndexBuffer_0 : register(t3, space1);

StructuredBuffer<float4 > gSetGlobalBuffers_gBvhTriangles_0 : register(t5, space1);

RWStructuredBuffer<uint2 > gSetGlobalBuffers_gOceanBeam_0 : register(u8, space1);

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
    return (7680U & group_0) != 0U;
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
    uint _S5 = view_1.textureId_1;
    return gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(_S5)].SampleLevel(gSetGlobalSamplers_gSamplers_0[NonUniformResourceIndex(view_1.samplerId_1)], uv_0, level_2);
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
            float next_0 = smoothstep(half_0 * 0.69999998807907104f, _S97, _S96);
            float shadow_1;
            if(next_0 > 0.0f)
            {
                shadow_1 = lerp(shadow_0, gSetGlobalTextures_gTextures_0[_S98 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / (extent_0 * 3.0f), 0.0f).x, next_0);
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

float Luminance_0(float3 color_2)
{
    return dot(color_2, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f));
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
        float3 next_1 = select(_S107, float3(_S106 + int(1)) - start_0, start_0 - float3(_S106)) * inverse_0;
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
            if((next_1.x) < (next_1.y))
            {
                _S113 = (next_1.x) < (next_1.z);
            }
            else
            {
                _S113 = false;
            }
            if(_S113)
            {
                float _S114 = next_1.x;
                next_1[int(0)] = next_1[int(0)] + inverse_0.x;
                voxel_7[int(0)] = voxel_7[int(0)] + _S108.x;
                t_1 = _S114;
            }
            else
            {
                float t_2;
                if((next_1.y) < (next_1.z))
                {
                    float _S115 = next_1.y;
                    next_1[int(1)] = next_1[int(1)] + inverse_0.y;
                    voxel_7[int(1)] = voxel_7[int(1)] + _S108.y;
                    t_2 = _S115;
                }
                else
                {
                    float _S116 = next_1.z;
                    next_1[int(2)] = next_1[int(2)] + inverse_0.z;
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
    float3 color_3 = (_S154.color_1.xyz * _S159 + _S155.color_1.xyz * _S157 + _S156.color_1.xyz * _S158) * gSetMaterial_gMaterialData_0[_S153].color_0.xyz;
    float metallic_1 = gSetMaterial_gMaterialData_0[_S153].metallic_0;
    float roughness_4 = gSetMaterial_gMaterialData_0[_S153].roughness_0;
    float4 texCoord01_3 = _S154.texCoord01_0 * _S159 + _S155.texCoord01_0 * _S157 + _S156.texCoord01_0 * _S158;
    uint _S160 = gSetMaterial_gMaterialData_0[_S153].flags_0;
    float3 color_4;
    float metallic_2;
    float roughness_5;
    if(((gSetMaterial_gMaterialData_0[_S153].flags_0) & 33U) != 0U)
    {
        if((_S160 & 1U) != 0U)
        {
            TextureView_0 view_9 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S153].baseColorView_0);
            float4 _S161 = SampleViewLevel_0(view_9, ViewTexCoord_0(view_9, texCoord01_3), 6.0f);
            color_4 = color_3 * _S161.xyz;
        }
        else
        {
            color_4 = color_3;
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
        color_4 = color_3;
        metallic_2 = metallic_1;
        roughness_5 = roughness_4;
    }
    float3 _S163 = GiDiffuseColor_0(_S153, color_4, texCoord01_3);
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

float2 CloudEnvironmentUv_0(float3 d_2)
{
    float3 _S279 = d_2;
    _S279[int(1)] = max(d_2.y, 0.0f);
    float2 p_0 = _S279.xz / max(abs(_S279.x) + _S279.y + abs(_S279.z), 9.99999997475242708e-07f);
    float _S280 = p_0.x;
    float _S281 = p_0.y;
    return float2(_S280 + _S281, _S280 - _S281) * 0.5f + 0.5f;
}

float SkySeaReflectance_0(float cosView_0, float slopeVariance_1)
{
    float sigma_0 = sqrt(max(slopeVariance_1, 0.0f));
    return 0.019999999552965164f + 0.98000001907348633f * pow(1.0f - saturate(cosView_0), 5.0f * exp(-2.690000057220459f * sigma_0)) / (1.0f + 22.700000762939453f * sigma_0 * sqrt(sigma_0));
}

float4 CloudEnvironmentAt_0(float3 direction_10, float roughness_7)
{
    uint width_0;
    uint height_4;
    uint levelCount_1;
    gSetGlobalTextures_gTextures_0[124U].GetDimensions(0U, width_0, height_4, levelCount_1);
    float level_5 = clamp(log2(max(2.5999999046325684f * roughness_7 * roughness_7 / 0.0048828125f, 1.0f)), 0.0f, float(levelCount_1 - 1U));
    if(SkySeaOn_0(int(0)))
    {
        float reach_1 = sin(min(1.2999999523162842f * roughness_7 * roughness_7, 1.5707963705062866f));
        float under_1;
        if(reach_1 > 9.99999997475242708e-07f)
        {
            under_1 = saturate(0.5f - 0.5f * direction_10.y / reach_1);
        }
        else
        {
            if((direction_10.y) < 0.0f)
            {
                under_1 = 1.0f;
            }
            else
            {
                under_1 = 0.0f;
            }
        }
        float4 seen_0 = (float4)0.0f;
        float4 seen_1;
        if(under_1 < 1.0f)
        {
            seen_1 = (1.0f - under_1) * gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_10), level_5);
        }
        else
        {
            seen_1 = seen_0;
        }
        if(under_1 > 0.0f)
        {
            float _S282 = max(- direction_10.y, 0.0f);
            float4 mirrored_0 = gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(float3(direction_10.x, _S282, direction_10.z)), level_5);
            seen_1 = seen_1 + under_1 * float4(mirrored_0.xyz * SkySeaReflectance_0(_S282, gSetModelInstances_gEnvironment_0[int(0)].skySea_0.w), mirrored_0.w);
        }
        return seen_1;
    }
    return lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_10), level_5), (float4)saturate(1.0f + direction_10.y / max(roughness_7, 0.05000000074505806f)));
}

float FogSunLitShare_0(float3 radiance_8, float sunLit_0)
{
    return saturate(sunLit_0 / max(Luminance_0(radiance_8), 9.999999960041972e-13f));
}

float EnvironmentMeanSunLit_0(int _S283)
{
    return max(gSetModelInstances_gEnvironment_0[_S283].irradiance_0[int(0)].w * 0.28209498524665833f, 0.0f) * gPushConstants_0.environmentIntensity_0;
}

float3 FogAround_0(int _S284, float3 _S285, float _S286, out float3 _S287)
{
    float4 _S288;
    float3 _S289 = EnvironmentMean_0(_S284);
    for(;;)
    {
        float4 _S290 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S284].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S284].samplerId_0], EnvironmentCoordinates_0(EnvironmentDirection_0(_S285)), 0.20000000298023224f * (gSetModelInstances_gEnvironment_0[_S284].levelCount_0 - 1.0f)) * gPushConstants_0.environmentIntensity_0;
        if(Skipped_0(2048U))
        {
            _S288 = _S290;
            break;
        }
        if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
        {
            _S288 = _S290;
            break;
        }
        float4 clouds_1 = CloudEnvironmentAt_0(_S285, 0.60000002384185791f);
        float _S291 = clouds_1.w;
        _S288 = float4(_S290.xyz * _S291 + clouds_1.xyz, _S290.w * _S291);
        break;
    }
    float3 _S292 = _S288.xyz;
    float3 _S293 = _S286 * _S292;
    float3 _S294 = (1.0f - _S286) * _S289;
    _S287 = _S293 * FogSunLitShare_0(_S292, _S288.w) + _S294 * FogSunLitShare_0(_S289, EnvironmentMeanSunLit_0(_S284));
    return _S293 + _S294;
}

float3 FogAroundShaded_0(int _S295, float3 _S296, float _S297, float _S298)
{
    float3 ground_0;
    float3 _S299 = FogAround_0(_S295, _S296, _S297, ground_0);
    return _S299 - (1.0f - _S298) * ground_0;
}

float3 FogSourceToward_0(uint _S300, int _S301, float3 _S302, float _S303, float _S304)
{
    return FogSunToward_0(_S300, _S301, _S302, _S303, _S304) + FogAroundShaded_0(int(0), _S302, gSetModelInstances_gAerialPerspectiveData_0[_S300][_S301].fogForwardShare_0, _S304);
}

static uint gShadingViewId_0;

float SkySunViewCos_0(float3 direction_11, float3 sunDirection_1)
{
    float2 across_0 = direction_11.xz;
    float2 sunAcross_0 = sunDirection_1.xz;
    float lengths_0 = length(across_0) * length(sunAcross_0);
    float _S305;
    if(lengths_0 > 9.99999997475242708e-07f)
    {
        _S305 = dot(across_0, sunAcross_0) / lengths_0;
    }
    else
    {
        _S305 = 1.0f;
    }
    return _S305;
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

float3 SkyViewRadianceFrom_0(Texture2D<float4 > views_0, SamplerState linear_1, float3 direction_12, float3 sunDirection_2, float r_4, uint slab_0, uint slabCount_0)
{
    float2 _S306 = SkyViewUvFrom_0(direction_12.y, SkySunViewCos_0(direction_12, sunDirection_2), r_4);
    float2 uv_1 = _S306;
    uv_1[int(1)] = (float(slab_0) + _S306.y) / float(slabCount_0);
    return views_0.SampleLevel(linear_1, uv_1, 0.0f).xyz;
}

float2 SkyViewUv_0(float viewZenithCos_1, float sunViewCos_1)
{
    return SkyViewUvFrom_0(viewZenithCos_1, sunViewCos_1, 6360.00048828125f);
}

float4 SkyViewSunLit_0(Texture2D<float4 > view_15, SamplerState linear_2, float3 direction_13, float3 sunDirection_3)
{
    return view_15.SampleLevel(linear_2, SkyViewUv_0(direction_13.y, SkySunViewCos_0(direction_13, sunDirection_3)), 0.0f);
}

float3 SkyViewRadiance_0(Texture2D<float4 > view_16, SamplerState linear_3, float3 direction_14, float3 sunDirection_4)
{
    return SkyViewSunLit_0(view_16, linear_3, direction_14, sunDirection_4).xyz;
}

float3 SkyGlowSeen_0(int _S307, float3 _S308)
{
    uint frameIndex_2 = gPushConstants_0.frameIndex_0;
    bool _S309;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {
        _S309 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S309 = false;
    }
    float3 color_5;
    if(_S309)
    {
        color_5 = SkyViewRadianceFrom_0(gSetGlobalTextures_gTextures_0[86U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S307].samplerId_0], _S308, gSetModelInstances_gEnvironment_0[_S307].skySun_0.xyz, 6360.0f + AerialPerspectiveAltitude_0(frameIndex_2, int(0), gSetView_gViewData_0[frameIndex_2][gShadingViewId_0].eyePosition_0.y), gShadingViewId_0, 4U);
    }
    else
    {
        color_5 = SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[51U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S307].samplerId_0], _S308, gSetModelInstances_gEnvironment_0[_S307].skySun_0.xyz);
    }
    float3 color_6 = color_5 + gSetModelInstances_gEnvironment_0[_S307].skyNight_0.z;
    if((gSetModelInstances_gEnvironment_0[_S307].skyMoonRadiance_0.w) > 0.0f)
    {
        color_5 = color_6 + SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[88U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S307].samplerId_0], _S308, gSetModelInstances_gEnvironment_0[_S307].skyMoon_0.xyz);
    }
    else
    {
        color_5 = color_6;
    }
    return color_5;
}

float3 SkySunIrradiance_0(int _S310)
{
    return gSetModelInstances_gEnvironment_0[_S310].skySunRadiance_0.xyz * (6.2831854820251465f * (1.0f - gSetModelInstances_gEnvironment_0[_S310].skySun_0.w));
}

float3 SkySeaWaterLight_0(float4 sea_0, float cosView_1, float3 sunIrradiance_0, float sunHeight_0)
{
    return (1.0f - SkySeaReflectance_0(cosView_1, sea_0.w)) * sea_0.xyz / 3.1415927410125732f * sunIrradiance_0 * saturate(sunHeight_0);
}

float3 SkySeaRadiance_0(float4 sea_1, float3 mirrored_1, float cosView_2, float3 sunIrradiance_1, float sunHeight_1)
{
    return SkySeaReflectance_0(cosView_2, sea_1.w) * mirrored_1 + SkySeaWaterLight_0(sea_1, cosView_2, sunIrradiance_1, sunHeight_1);
}

float3 SkyGlow_0(int _S311, float3 _S312)
{
    float cosView_3;
    if(SkySeaOn_0(_S311))
    {
        cosView_3 = - _S312.y;
    }
    else
    {
        cosView_3 = 0.0f;
    }
    uint frameIndex_3 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S313 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S314;
    if(cosView_3 > 0.0f)
    {
        _S314 = (_S313[int(0)].skyEyeView_0) != 0U;
    }
    else
    {
        _S314 = false;
    }
    if(_S314)
    {
        _S314 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S314 = false;
    }
    if(_S314)
    {
        float _S315 = AerialPerspectiveAltitude_0(frameIndex_3, int(0), gSetView_gViewData_0[frameIndex_3][gShadingViewId_0].eyePosition_0.y);
        float r_5 = 6360.0f + _S315;
        float _S316 = _S312.y;
        float under_2 = r_5 * _S316 * r_5 * _S316 - _S315 * (12720.0f + _S315);
        if(under_2 > 0.0f)
        {
            cosView_3 = min(sqrt(under_2) / 6360.0f, 1.0f);
        }
        else
        {
            cosView_3 = 0.0f;
        }
    }
    bool sea_2 = cosView_3 > 0.0f;
    float3 seen_2;
    if(sea_2)
    {
        float2 _S317 = _S312.xz;
        float across_1 = length(_S317);
        float2 level_6;
        if(across_1 > 9.99999997475242708e-07f)
        {
            level_6 = _S317 / across_1;
        }
        else
        {
            level_6 = float2(1.0f, 0.0f);
        }
        float _S318 = sqrt(1.0f - cosView_3 * cosView_3);
        seen_2 = float3(level_6.x * _S318, cosView_3, level_6.y * _S318);
    }
    else
    {
        seen_2 = _S312;
    }
    float3 _S319 = SkyGlowSeen_0(_S311, seen_2);
    float3 glow_0;
    if(sea_2)
    {
        glow_0 = SkySeaRadiance_0(gSetModelInstances_gEnvironment_0[_S311].skySea_0, _S319, cosView_3, SkySunIrradiance_0(_S311), gSetModelInstances_gEnvironment_0[_S311].skySun_0.y);
    }
    else
    {
        glow_0 = _S319;
    }
    return glow_0;
}

void FogToSky_0(uint _S320, int _S321, float3 _S322, float _S323, float _S324, float _S325, out float3 _S326, out float3 _S327)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S328 = gSetModelInstances_gAerialPerspectiveData_0[_S320];
    float3 _S329 = (float3)0.0f;
    _S326 = _S329;
    _S327 = (float3)1.0f;
    bool _S330;
    if((_S328[_S321].enabled_2) == 0U)
    {
        _S330 = true;
    }
    else
    {
        _S330 = (_S328[_S321].fog_0.x) <= 0.0f;
    }
    if(_S330)
    {
        return;
    }
    float _S331 = AerialPerspectiveAltitude_0(_S320, _S321, _S323);
    float _S332 = min(2.0f * _S324 * _S324, 1.0f);
    float3 airDepth_0;
    float through_0;
    float depth_3;
    if(_S332 < 0.0010000000474974513f)
    {
        float lowest_0;
        bool sky_0;
        float _S333 = FogDepthAlongDirection_0(_S320, _S321, _S322, _S331, lowest_0, sky_0);
        float _S334 = exp(- _S333);
        if(sky_0)
        {
            _S330 = (_S328[_S321].skyAir_0) != 0U;
        }
        else
        {
            _S330 = false;
        }
        if(_S330)
        {
            _S330 = _S333 > 9.99999997475242708e-07f;
        }
        else
        {
            _S330 = false;
        }
        if(_S330)
        {
            airDepth_0 = SkyMediumAlong_0(lowest_0, lowest_0, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x).extinction_3 * (_S333 / max(FogExtinction_1(_S320, _S321, lowest_0), 9.999999960041972e-13f));
        }
        else
        {
            airDepth_0 = _S329;
        }
        through_0 = _S334;
        depth_3 = _S333;
    }
    else
    {
        float _S335 = FogDepthToSky_1(_S320, _S321, _S331, 1.0f);
        float _S336 = FogDepthToGround_1(_S320, _S321, _S331, 1.0f);
        float upLeast_0 = _S335 / max(FogDepthToSky_1(_S320, _S321, _S331, 0.0f), 9.999999960041972e-13f);
        float downLeast_0 = _S336 / max(FogDepthToGround_1(_S320, _S321, _S331, 0.0f), 9.999999960041972e-13f);
        float _S337 = _S322.y;
        float _S338 = max(_S337 - _S332, -1.0f);
        float _S339 = min(_S337 + _S332, 1.0f);
        through_0 = saturate((FogThroughIntegral_0(_S335, upLeast_0, max(_S339, 0.0f)) - FogThroughIntegral_0(_S335, upLeast_0, max(_S338, 0.0f)) + FogThroughIntegral_0(_S336, downLeast_0, max(- _S338, 0.0f)) - FogThroughIntegral_0(_S336, downLeast_0, max(- _S339, 0.0f))) / max(_S339 - _S338, 9.99999997475242708e-07f));
        airDepth_0 = _S329;
        depth_3 = 0.0f;
    }
    float3 _S340 = _S328[_S321].fogScattering_0.xyz * FogSourceToward_0(_S320, _S321, _S322, _S331, _S325);
    _S326 = _S340 * (1.0f - through_0);
    _S327 = (float3)through_0;
    if(any(airDepth_0 > 0.0f))
    {
        float3 both_0 = airDepth_0 + depth_3;
        float3 _S341 = exp(- both_0);
        float3 hidden_0 = 1.0f - _S341;
        _S326 = _S340 * (depth_3 / both_0) * hidden_0 + SkyGlow_0(int(0), EnvironmentDirection_0(_S322)) * gPushConstants_0.environmentIntensity_0 * (airDepth_0 / both_0 * hidden_0 + _S341 - through_0);
    }
    return;
}

float3 SkySunDisk_0(int _S342, float3 _S343)
{
    float radius_1 = acos(gSetModelInstances_gEnvironment_0[_S342].skySun_0.w);
    return gSetModelInstances_gEnvironment_0[_S342].skySunRadiance_0.xyz * (1.0f - smoothstep(radius_1 * 0.89999997615814209f, radius_1 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S343 - gSetModelInstances_gEnvironment_0[_S342].skySun_0.xyz), 1.0f))));
}

float3 SkyMoonDisk_0(int _S344, float3 _S345)
{
    float3 moon_0 = gSetModelInstances_gEnvironment_0[_S344].skyMoon_0.xyz;
    float radius_2 = acos(clamp(gSetModelInstances_gEnvironment_0[_S344].skyMoon_0.w, -1.0f, 1.0f));
    bool _S346;
    if(radius_2 <= 0.0f)
    {
        _S346 = true;
    }
    else
    {
        _S346 = (gSetModelInstances_gEnvironment_0[_S344].skyMoonRadiance_0.w) <= 0.0f;
    }
    if(_S346)
    {
        return (float3)0.0f;
    }
    float disk_0 = 1.0f - smoothstep(radius_2 * 0.89999997615814209f, radius_2 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S345 - moon_0), 1.0f)));
    if(disk_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 across_2 = (_S345 - moon_0 * dot(_S345, moon_0)) / max(sin(radius_2), 9.99999997475242708e-07f);
    return gSetModelInstances_gEnvironment_0[_S344].skyMoonRadiance_0.xyz * saturate(dot(normalize(across_2 - moon_0 * sqrt(saturate(1.0f - dot(across_2, across_2)))), gSetModelInstances_gEnvironment_0[_S344].skySun_0.xyz)) * disk_0;
}

float2 GiOctahedral_0(float3 n_1)
{
    float3 _S347 = n_1 / (abs(n_1.x) + abs(n_1.y) + abs(n_1.z));
    float2 _S348 = _S347.xy;
    float2 o_1;
    if((_S347.z) < 0.0f)
    {
        o_1 = (1.0f - abs(_S347.yx)) * select(_S348 >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    else
    {
        o_1 = _S348;
    }
    return o_1;
}

float3 ViewRay_0(uint _S349, uint _S350, float2 _S351)
{
    float4 nearPoint_0 = mul(gSetView_gViewData_0[_S349][_S350].inverseViewProjection_1, float4(_S351, 1.0f, 1.0f));
    float4 farPoint_0 = mul(gSetView_gViewData_0[_S349][_S350].inverseViewProjection_1, float4(_S351, 0.0f, 1.0f));
    return normalize(farPoint_0.xyz * nearPoint_0.w - nearPoint_0.xyz * farPoint_0.w);
}

uint SkyStarHash_0(uint2 cell_0)
{
    uint hash_0 = (cell_0.x * 2376512323U) ^ (cell_0.y * 3625334849U);
    uint hash_1 = (hash_0 ^ (hash_0 >> int(13))) * 2146121005U;
    return hash_1 ^ (hash_1 >> int(15));
}

float3 SkyStars_0(int _S352, float3 _S353)
{
    bool _S354;
    if((gSetModelInstances_gEnvironment_0[_S352].skySun_0.y) > 0.0f)
    {
        _S354 = true;
    }
    else
    {
        _S354 = (gSetModelInstances_gEnvironment_0[_S352].skySunRadiance_0.w) <= 0.0f;
    }
    if(_S354)
    {
        return (float3)0.0f;
    }
    float latitude_0 = gSetModelInstances_gEnvironment_0[_S352].skyNight_0.y;
    float _S355 = _S353.y;
    float _S356 = - _S353.z;
    float _S357 = sin(latitude_0);
    float _S358 = cos(latitude_0);
    float sinDeclination_0 = _S355 * _S357 + _S356 * _S358;
    float ascension_0 = gSetModelInstances_gEnvironment_0[_S352].skyNight_0.x - atan2(- _S353.x, _S355 * _S358 - _S356 * _S357);
    float cosDeclination_0 = sqrt(saturate(1.0f - sinDeclination_0 * sinDeclination_0));
    float3 equatorial_0 = float3(cosDeclination_0 * cos(ascension_0), cosDeclination_0 * sin(ascension_0), sinDeclination_0);
    int2 _S359 = int2(floor((GiOctahedral_0(equatorial_0) * 0.5f + 0.5f) * 1024.0f));
    uint _S360 = min(gShadingViewId_0, 3U);
    float _S361 = 0.69999998807907104f * max(length(ViewRay_0(gPushConstants_0.frameIndex_0, _S360, float2(0.0f, 2.0f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S360].viewport_0.w, 1.0f))) - ViewRay_0(gPushConstants_0.frameIndex_0, _S360, float2(0.0f, 0.0f))), 9.9999997473787516e-06f);
    float3 _S362 = (float3)0.0f;
    int y_0 = int(-1);
    float3 light_7 = _S362;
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
            int2 other_2 = _S359 + int2(x_1, y_0);
            int _S363 = other_2.x;
            int2 other_3;
            if(_S363 < int(0))
            {
                other_3 = int2(int(0), int(1023) - other_2.y);
            }
            else
            {
                if(_S363 >= int(1024))
                {
                    other_3 = int2(int(1023), int(1023) - other_2.y);
                }
                else
                {
                    other_3 = other_2;
                }
            }
            int _S364 = other_3.y;
            int2 other_4;
            if(_S364 < int(0))
            {
                other_4 = int2(int(1023) - other_3.x, int(0));
            }
            else
            {
                if(_S364 >= int(1024))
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
            light_8 = light_8 + 5.07812472627655609e-11f * pow(10.0f, -0.40000000596046448f * max(6.5f + 2.0f * log10((float(SkyStarHash_0(uint2(hash_2, 2654435769U))) + 0.5f) / 4.294967296e+09f), -1.5f)) / (6.2831854820251465f * _S361 * _S361) * exp(-0.5f * angle_2 * angle_2 / (_S361 * _S361));
            x_1 = x_1 + int(1);
        }
        y_0 = y_0 + int(1);
        light_7 = light_8;
    }
    return light_7;
}

float3 SkyRadiance_0(int _S365, float3 _S366)
{
    float3 color_7 = SkyGlow_0(_S365, _S366) + SkySunDisk_0(_S365, _S366);
    float3 color_8;
    if((gSetModelInstances_gEnvironment_0[_S365].skyMoonRadiance_0.w) > 0.0f)
    {
        color_8 = color_7 + SkyMoonDisk_0(_S365, _S366);
    }
    else
    {
        color_8 = color_7;
    }
    return color_8 + SkyStars_0(_S365, _S366);
}

float3 EnvironmentRadiance_0(int _S367, float3 _S368, float _S369, float _S370)
{
    float4 _S371;
    for(;;)
    {
        float lod_0 = _S369 * (gSetModelInstances_gEnvironment_0[_S367].levelCount_0 - 1.0f);
        float3 d_3 = EnvironmentDirection_0(_S368);
        float4 sampled_0 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S367].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S367].samplerId_0], EnvironmentCoordinates_0(d_3), lod_0);
        bool _S372;
        if((gSetModelInstances_gEnvironment_0[_S367].skySunRadiance_0.w) > 0.0f)
        {
            _S372 = lod_0 < 1.0f;
        }
        else
        {
            _S372 = false;
        }
        if(_S372)
        {
            sampled_0.xyz = lerp(SkyRadiance_0(_S367, d_3), sampled_0.xyz, (float3)lod_0);
        }
        float4 _S373 = sampled_0 * gPushConstants_0.environmentIntensity_0;
        if(Skipped_0(2048U))
        {
            _S371 = _S373;
            break;
        }
        if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
        {
            _S371 = _S373;
            break;
        }
        float4 clouds_2 = CloudEnvironmentAt_0(_S368, _S370);
        float _S374 = clouds_2.w;
        _S371 = float4(_S373.xyz * _S374 + clouds_2.xyz, _S373.w * _S374);
        break;
    }
    return _S371.xyz;
}

float3 EnvironmentRadiance_1(int _S375, float3 _S376, float _S377)
{
    return EnvironmentRadiance_0(_S375, _S376, _S377, _S377);
}

float3 EnvironmentRadianceClear_0(int _S378, float3 _S379, float _S380)
{
    float lod_1 = _S380 * (gSetModelInstances_gEnvironment_0[_S378].levelCount_0 - 1.0f);
    float3 d_4 = EnvironmentDirection_0(_S379);
    float4 sampled_1 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S378].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S378].samplerId_0], EnvironmentCoordinates_0(d_4), lod_1);
    bool _S381;
    if((gSetModelInstances_gEnvironment_0[_S378].skySunRadiance_0.w) > 0.0f)
    {
        _S381 = lod_1 < 1.0f;
    }
    else
    {
        _S381 = false;
    }
    if(_S381)
    {
        sampled_1.xyz = lerp(SkyRadiance_0(_S378, d_4), sampled_1.xyz, (float3)lod_1);
    }
    float4 _S382 = sampled_1 * gPushConstants_0.environmentIntensity_0;
    return _S382.xyz;
}

float3 BackdropRadiance_0(int _S383, float3 _S384, out float3 _S385)
{
    _S385 = (float3)0.0f;
    if(!((gSetModelInstances_gEnvironment_0[_S383].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadianceClear_0(_S383, _S384, 0.0f);
    }
    float3 d_5 = EnvironmentDirection_0(_S384);
    _S385 = SkySunDisk_0(_S383, d_5);
    if((gSetModelInstances_gEnvironment_0[_S383].skyMoonRadiance_0.w) > 0.0f)
    {
        _S385 = _S385 + SkyMoonDisk_0(_S383, d_5);
    }
    _S385 = _S385 * gPushConstants_0.environmentIntensity_0;
    return (SkyGlow_0(_S383, d_5) + SkyStars_0(_S383, d_5)) * gPushConstants_0.environmentIntensity_0;
}

float3 EnvironmentRadianceWithoutLights_0(int _S386, float3 _S387)
{
    if(!((gSetModelInstances_gEnvironment_0[_S386].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadiance_1(_S386, _S387, 1.0f / max(gSetModelInstances_gEnvironment_0[_S386].levelCount_0 - 1.0f, 1.0f));
    }
    float3 disks_0;
    float3 _S388 = BackdropRadiance_0(_S386, _S387, disks_0);
    if(Skipped_0(2048U))
    {
        return _S388;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S388;
    }
    float4 clouds_3 = CloudEnvironmentAt_0(_S387, 0.0f);
    return _S388 * clouds_3.w + clouds_3.xyz;
}

float3 EnvironmentRadianceSeenFrom_0(int _S389, float3 _S390, float _S391)
{
    float3 fogLight_0;
    float3 fogTransmittance_0;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), _S390, _S391, 0.0f, 1.0f, fogLight_0, fogTransmittance_0);
    return EnvironmentRadianceWithoutLights_0(_S389, _S390) * fogTransmittance_0 + fogLight_0;
}

float3 EnvironmentRadianceSeenAt_0(int _S392, float3 _S393, float3 _S394)
{
    if(!Skipped_0(4096U))
    {
        uint _S395 = gPushConstants_0.frameIndex_0;
        float depth_4 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].surface_0.x - _S394.y) * gPushConstants_0.metersPerUnit_0;
        bool _S396;
        if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
        {
            _S396 = depth_4 > 0.0f;
        }
        else
        {
            _S396 = false;
        }
        if(_S396)
        {
            return OceanEnvironmentAt_0(_S395, int(0), depth_4, _S393);
        }
    }
    return EnvironmentRadianceSeenFrom_0(_S392, _S393, _S394.y);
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
    bool _S397;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0) != 0U)
    {
        _S397 = (clip_10.level_1 + 1U) < lookupLevel_1;
    }
    else
    {
        _S397 = false;
    }
    if(_S397)
    {
        return 0.0f;
    }
    float3 _S398 = clip_10.volumeOrigin_1.xyz;
    float _S399 = clip_10.volumeOrigin_1.w;
    float3 coordinate_2 = (position_12 - _S398) / _S399;
    float3 _S400 = float3(clip_10.volumeSize_1.xyz);
    float _S401 = coordinate_2.x;
    float _S402 = coordinate_2.y;
    float _S403 = coordinate_2.z;
    float _S404 = min(min(_S401, _S402), min(_S403, min(min(_S400.x - _S401, _S400.y - _S402), _S400.z - _S403)));
    if((clip_10.clip_1 + 1U) >= (clip_10.clipCount_1))
    {
        return saturate(_S404 / clip_10.probeSpacing_0);
    }
    GiClipView_0 last_5 = GiClipViewAt_0(clip_10.clipCount_1 - 1U);
    float3 lastLow_0 = (last_5.volumeOrigin_1.xyz - _S398) / _S399;
    vector<bool,3> _S405 = lastLow_0 > -0.5f;
    vector<bool,3> _S406 = (lastLow_0 + float3(last_5.volumeSize_1.xyz) * (last_5.volumeOrigin_1.w / _S399)) < (_S400 + clip_10.probeSpacing_0 - 0.5f);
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
        if(_S405[axisIt_0])
        {
            clampedEdge_1 = min(clampedEdge_0, coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_1 = clampedEdge_0;
        }
        if(_S406[axisIt_0])
        {
            clampedEdge_0 = min(clampedEdge_1, _S400[axisIt_0] - coordinate_2[axisIt_0]);
        }
        else
        {
            clampedEdge_0 = clampedEdge_1;
        }
        axisIt_0 = axisIt_0 + 1U;
    }
    float width_1 = clip_10.fadeExtent_1.w;
    float3 beyond_0 = abs(position_12 - clip_10.fadeCenter_1.xyz) - (clip_10.fadeExtent_1.xyz - (clip_10.probeSpacing_0 * _S399 + width_1));
    float fade_0 = 1.0f - smoothstep(0.0f, width_1, max(beyond_0.x, max(beyond_0.y, beyond_0.z)));
    if(_S404 <= (clip_10.probeSpacing_0))
    {
        return 0.0f;
    }
    return min(fade_0, saturate((clampedEdge_0 - clip_10.probeSpacing_0) * _S399 / width_1));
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
            uint _S407 = slotIt_0;
            bool _S408;
            if(((seen_4.masks_0[slotIt_0]) & 536870912U) != 0U)
            {
                _S408 = (((seen_4.masks_0[_S407]) >> 27U) & 3U) == ((clip_11.level_1) & 3U);
            }
            else
            {
                _S408 = false;
            }
            has_0 = _S408;
        }
        slotIt_0 = slotIt_0 + 1U;
    }
    return has_0;
}

GiSample_0 GiSampleClipAt_0(GiClipView_0 gi_10, float3 coordinate_3)
{
    float3 _S409 = coordinate_3;
    float3 _S410 = float3(gi_10.volumeSize_1.xyz);
    _S409[int(0)] = clamp(coordinate_3.x, 0.5f, _S410.x - 0.5f) + float(gi_10.volumeImageX_1);
    _S409[int(2)] = clamp(_S409.z, 0.5f, _S410.z - 0.5f) + float(gi_10.volumeImage_1.w);
    float3 uvw_0 = _S409 / float3(gi_10.volumeImage_1.xyz);
    GiSample_0 result_0;
    float4 _S411 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f);
    result_0.last_4 = _S411;
    float weight_1 = _S411.w;
    bool _S412 = weight_1 > 1.00000001168609742e-07f;
    result_0.valid_1 = _S412;
    float scale_1;
    if(_S412)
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
    float _S413 = clip_12.volumeOrigin_1.w;
    return clamp((position_13 + normal_14 * (0.5f * _S413) - clip_12.volumeOrigin_1.xyz) / _S413, (float3)0.5f, float3(clip_12.volumeSize_1.xyz) - 0.5f) - 0.5f;
}

int3 GiSidesStep_0(uint step_1)
{
    if(step_1 == 0U)
    {
        return int3(int(0), int(0), int(0));
    }
    uint _S414 = step_1 - 1U;
    uint axis_1 = _S414 >> int(1);
    int3 _S415 = int3(int(axis_1 == 0U), int(axis_1 == 1U), int(axis_1 == 2U));
    int _S416;
    if((_S414 & 1U) == 0U)
    {
        _S416 = int(1);
    }
    else
    {
        _S416 = int(-1);
    }
    return _S415 * _S416;
}

uint GiSidesHidden_0(GiClipView_0 clip_13, float3 coordinate_4, float3 position_14, float3 normal_15, GiSeen_0 seen_5, out int3 step_2)
{
    bool _S417;
    int3 _S418 = int3(int(0), int(0), int(0));
    step_2 = _S418;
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
        uint _S419 = slotIt_1;
        if(((seen_5.masks_0[slotIt_1]) & 536870912U) != 0U)
        {
            _S417 = (((seen_5.masks_0[_S419]) >> 27U) & 3U) == ((clip_13.level_1) & 3U);
        }
        else
        {
            _S417 = false;
        }
        if(_S417)
        {
            mask_2 = seen_5.masks_0[_S419];
        }
        slotIt_1 = slotIt_1 + 1U;
    }
    if(mask_2 == 0U)
    {
        _S417 = true;
    }
    else
    {
        _S417 = (mask_2 & 16384U) != 0U;
    }
    if(_S417)
    {
        return 0U;
    }
    float3 tap_0 = GiSidesTap_0(clip_13, position_14, normal_15);
    int3 first_3 = int3(floor(tap_0));
    int3 first_4 = first_3 + select((first_3 & int(1)) != int3(int((mask_2 >> 8U) & 1U), int((mask_2 >> 9U) & 1U), int((mask_2 >> 10U) & 1U)), select((tap_0 - float3(first_3)) < 0.5f, int3(int(-1), int(-1), int(-1)), int3(int(1), int(1), int(1))), _S418);
    int3 _S420 = GiSidesStep_0((mask_2 >> 11U) & 7U);
    step_2 = _S420;
    int3 first_5 = first_4 + _S420;
    float3 lookup_0 = clamp(coordinate_4 + float3(_S420), (float3)0.5f, float3(clip_13.volumeSize_1.xyz) - 0.5f) - 0.5f;
    int3 _S421 = int3(floor(lookup_0));
    float3 _S422 = lookup_0 - float3(_S421);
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
        int3 offset_1 = _S421 + corner_1 - first_5;
        if(any(offset_1 < int(0)))
        {
            _S417 = true;
        }
        else
        {
            _S417 = any(offset_1 > int(1));
        }
        uint hidden_2;
        if(_S417)
        {
            float3 share_4 = lerp(1.0f - _S422, _S422, float3(corner_1));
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
    uint _S423 = facing_3 >> int(1);
    float _S424;
    if((facing_3 & 1U) != 0U)
    {
        _S424 = -1.0f;
    }
    else
    {
        _S424 = 1.0f;
    }
    axis_2[_S423] = _S424;
    return axis_2;
}

bool GiVoxelBetweenSides_0(GiVoxel_0 voxel_12)
{
    return ((((voxel_12.emissionB_0) >> 19U) & ((voxel_12.emissionB_0) >> 25U)) & 63U) != 0U;
}

bool GiVoxelSided_0(GiVoxel_0 voxel_13, bool sheets_0)
{
    bool _S425;
    if(((voxel_13.normal_0) & 2147483648U) != 0U)
    {
        if(GiVoxelBetweenSides_0(voxel_13))
        {
            _S425 = true;
        }
        else
        {
            if(sheets_0)
            {
                _S425 = ((voxel_13.emissionB_0) & 262144U) != 0U;
            }
            else
            {
                _S425 = false;
            }
        }
    }
    else
    {
        _S425 = false;
    }
    return _S425;
}

uint GiFarSides_0(GiClipView_0 gi_11, float3 coordinate_5, float3 normal_16, float3 surface_2)
{
    bool _S426;
    uint3 size_4 = gi_11.volumeSize_1.xyz;
    float3 tap_1 = clamp(coordinate_5, (float3)0.5f, float3(size_4) - 0.5f) - 0.5f;
    int3 _S427 = int3(floor(tap_1));
    float3 _S428 = tap_1 - float3(_S427);
    bool _S429 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheThin_0) > 1U;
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
        float3 share_5 = lerp(1.0f - _S428, _S428, float3(corner_2));
        int3 at_3 = _S427 + corner_2;
        bool _S430;
        if((share_5.x * share_5.y * share_5.z) <= 0.0f)
        {
            _S430 = true;
        }
        else
        {
            _S430 = !GiInside_0(at_3, size_4);
        }
        if(_S430)
        {
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        GiVoxel_0 voxel_14 = gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)];
        float3 _S431 = float3(at_3) + 0.5f;
        float3 offset_2 = coordinate_5 - _S431;
        uint _S432 = ((gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)].emissionB_0) >> 19U) & 63U;
        bool behind_2 = false;
        uint facingIt_0 = 0U;
        for(;;)
        {
            bool _S433;
            if(facingIt_0 < 6U)
            {
                _S433 = _S432 != 0U;
            }
            else
            {
                _S433 = false;
            }
            if(_S433)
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
                if((_S432 & (1U << facingIt_0)) != 0U)
                {
                    _S426 = (dot(offset_2, GiFacingAxis_0(facingIt_0))) < -0.5f;
                }
                else
                {
                    _S426 = false;
                }
                behind_2 = _S426;
            }
            facingIt_0 = facingIt_0 + 1U;
        }
        if(behind_2)
        {
            if(((voxel_14.normal_0) & 2147483648U) != 0U)
            {
                _S426 = (dot(GiVoxelNormal_0(voxel_14.normal_0), normal_16)) >= 0.5f;
            }
            else
            {
                _S426 = false;
            }
            _S426 = !_S426;
        }
        else
        {
            _S426 = false;
        }
        uint far_1;
        if(_S426)
        {
            far_1 = far_0 | (1U << cornerIt_2);
        }
        else
        {
            far_1 = far_0;
        }
        if(!GiVoxelSided_0(voxel_14, _S429))
        {
            far_0 = far_1;
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        float3 voxelNormal_0 = GiVoxelNormal_0(voxel_14.normal_0);
        bool _S434;
        if((dot(offset_2, voxelNormal_0) - GiVoxelPlane_0(voxel_14.normal_0)) < -0.03125f)
        {
            _S434 = true;
        }
        else
        {
            if((dot(voxelNormal_0, normal_16)) < -0.5f)
            {
                _S434 = (dot(_S431 - surface_2, normal_16)) < 0.0f;
            }
            else
            {
                _S434 = false;
            }
        }
        uint far_2;
        if(_S434)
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
    int3 _S435 = int3(floor(tap_2));
    float3 _S436 = tap_2 - float3(_S435);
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
        float3 share_6 = lerp(1.0f - _S436, _S436, float3(corner_3));
        int3 at_4 = _S435 + corner_3;
        float weight_2 = share_6.x * share_6.y * share_6.z;
        bool _S437;
        if((without_0 & (1U << cornerIt_3)) != 0U)
        {
            _S437 = true;
        }
        else
        {
            _S437 = weight_2 <= 0.0f;
        }
        bool _S438;
        if(_S437)
        {
            _S438 = true;
        }
        else
        {
            _S438 = !GiInside_0(at_4, size_5);
        }
        if(_S438)
        {
            cornerIt_3 = cornerIt_3 + 1U;
            continue;
        }
        float kept_6 = kept_5 + weight_2;
        int4 _S439 = int4(at_4.x + int(gi_12.volumeImageX_1), at_4.y, at_4.z + int(gi_12.volumeImage_1.w), int(0));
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
            sum_0[volumeIt_0] = sum_0[volumeIt_0] + weight_2 * gSetGlobalTextures_gGiVolumes_0[volumeIt_0].Load(_S439);
            volumeIt_0 = volumeIt_0 + 1U;
        }
        kept_5 = kept_6;
        cornerIt_3 = cornerIt_3 + 1U;
    }
    float weight_3 = sum_0[int(4)].w;
    GiSample_0 result_1;
    bool _S440 = weight_3 > 1.00000001168609742e-07f;
    result_1.valid_1 = _S440;
    float scale_2;
    if(_S440)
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
    float3 _S441 = sum_0[int(4)].xyz * scale_2;
    if(result_1.valid_1)
    {
        kept_5 = weight_3 / kept_5;
    }
    else
    {
        kept_5 = 0.0f;
    }
    result_1.last_4 = float4(_S441, kept_5);
    result_1.inside_0 = true;
    result_1.held_0 = 1.0f;
    return result_1;
}

GiSample_0 GiSampleClip_0(GiClipView_0 gi_13, float3 position_15, float3 normal_17, float3 bias_0, bool sides_0, GiSeen_0 seen_6)
{
    float _S442 = gi_13.volumeOrigin_1.w;
    float3 _S443 = gi_13.volumeOrigin_1.xyz;
    float3 coordinate_7 = (position_15 + bias_0 * _S442 - _S443) / _S442;
    GiSample_0 result_2 = GiSampleClipAt_0(gi_13, coordinate_7);
    GiSample_0 result_3;
    if(sides_0)
    {
        int3 step_3;
        uint far_3 = GiSidesHidden_0(gi_13, coordinate_7, position_15, normal_17, seen_6, step_3);
        bool stepped_0 = any(step_3 != int(0));
        float3 coordinate_8 = coordinate_7 + float3(step_3);
        bool _S444;
        if((result_2.last_4.z) > 0.0f)
        {
            _S444 = true;
        }
        else
        {
            _S444 = stepped_0;
        }
        uint far_4;
        if(_S444)
        {
            far_4 = far_3 | (GiFarSides_0(gi_13, coordinate_8, normal_17, (position_15 - _S443) / _S442 + float3(step_3)));
        }
        else
        {
            far_4 = far_3;
        }
        if(far_4 != 0U)
        {
            _S444 = true;
        }
        else
        {
            _S444 = stepped_0;
        }
        if(_S444)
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
    float4 _S445 = (float4)0.0f;
    none_0.r_6 = _S445;
    none_0.g_1 = _S445;
    none_0.b_2 = _S445;
    none_0.z_0 = _S445;
    none_0.last_4 = _S445;
    none_0.valid_1 = false;
    none_0.inside_0 = false;
    none_0.held_0 = 0.0f;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return none_0;
    }
    uint _S446 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiSample_0 result_4 = none_0;
    bool _S447 = (((seen_7.masks_0[int(0)]) | (seen_7.masks_0[int(1)])) & 536870912U) != 0U;
    uint clipIt_3 = 0U;
    float remaining_0 = 1.0f;
    float unheld_0 = 1.0f;
    float covered_0 = 0.0f;
    for(;;)
    {
        bool _S448;
        if(clipIt_3 < _S446)
        {
            _S448 = remaining_0 > 0.0f;
        }
        else
        {
            _S448 = false;
        }
        if(_S448)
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
        bool _S449;
        if(_S447)
        {
            _S449 = covered_0 > 0.0f;
        }
        else
        {
            _S449 = false;
        }
        bool _S450;
        if(_S449)
        {
            _S450 = !GiSidesHas_0(seen_7, clip_14);
        }
        else
        {
            _S450 = false;
        }
        if(_S450)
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
    float _S451 = 1.0f - unheld_0;
    none_0.held_0 = _S451;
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
    result_4.held_0 = _S451;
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

void ShBasis_0(float3 d_6, out float  _S452[int(9)])
{
    float _S453 = d_6.y;
    float _S454 = 0.48860299587249756f * _S453;
    float _S455 = d_6.z;
    float _S456 = 0.48860299587249756f * _S455;
    float _S457 = d_6.x;
    float _S458 = 0.48860299587249756f * _S457;
    float _S459 = 1.0925480127334595f * _S457;
    float _S460 = _S459 * _S453;
    float _S461 = 1.0925480127334595f * _S453 * _S455;
    float _S462 = 0.31539198756217957f * (3.0f * _S455 * _S455 - 1.0f);
    float _S463 = _S459 * _S455;
    float _S464 = 0.54627400636672974f * (_S457 * _S457 - _S453 * _S453);
    _S452[int(0)] = 0.28209498524665833f;
    _S452[int(1)] = _S454;
    _S452[int(2)] = _S456;
    _S452[int(3)] = _S458;
    _S452[int(4)] = _S460;
    _S452[int(5)] = _S461;
    _S452[int(6)] = _S462;
    _S452[int(7)] = _S463;
    _S452[int(8)] = _S464;
    return;
}

bool FogIrradianceAt_0(uint _S465, int _S466, float _S467, out uint _S468, out float _S469)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S470 = gSetModelInstances_gAerialPerspectiveData_0[_S465];
    _S468 = 0U;
    _S469 = 0.0f;
    bool _S471;
    if((_S470[_S466].enabled_2) == 0U)
    {
        _S471 = true;
    }
    else
    {
        _S471 = (_S470[_S466].fog_0.x) <= 0.0f;
    }
    if(_S471)
    {
        _S471 = true;
    }
    else
    {
        _S471 = (_S470[_S466].fogIrradiance_0) == 0U;
    }
    if(_S471)
    {
        return false;
    }
    float _S472 = FogDepthToSky_1(_S465, _S466, AerialPerspectiveAltitude_0(_S465, _S466, _S470[_S466].groundHeight_0), 1.0f);
    if(!(_S472 > 0.0f))
    {
        return false;
    }
    float at_5 = (1.0f - saturate(FogDepthToSky_1(_S465, _S466, AerialPerspectiveAltitude_0(_S465, _S466, _S467), 1.0f) / _S472)) * 7.0f;
    uint _S473 = min(uint(at_5), 6U);
    _S468 = _S473;
    _S469 = saturate(at_5 - float(_S473));
    return true;
}

float3 EnvironmentIrradiance_0(int _S474, float3 _S475, float _S476)
{
    float  _S477[int(9)];
    ShBasis_0(EnvironmentDirection_0(_S475), _S477);
    float  _S478[int(9)] = _S477;
    uint _S479 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S480 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S481;
    if(!Skipped_0(2048U))
    {
        _S481 = (_S480[int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S481 = false;
    }
    uint level_7;
    float along_1;
    bool _S482 = FogIrradianceAt_0(_S479, int(0), _S476, level_7, along_1);
    float3 coefficient_2 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[0U].xyz;
    float3 coefficient_3;
    if(_S481)
    {
        coefficient_3 = coefficient_2 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_2;
    }
    float3 next_2;
    if(_S482)
    {
        float3 below_0 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_0, next_2, (float3)along_1);
    }
    float3 _S483 = coefficient_3 * _S478[0U];
    float3 coefficient_4 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[1U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_4 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_4;
    }
    if(_S482)
    {
        float3 below_1 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_1, next_2, (float3)along_1);
    }
    float3 result_5 = _S483 + coefficient_3 * _S478[1U];
    float3 coefficient_5 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[2U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_5 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_5;
    }
    if(_S482)
    {
        float3 below_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_2, next_2, (float3)along_1);
    }
    float3 result_6 = result_5 + coefficient_3 * _S478[2U];
    float3 coefficient_6 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[3U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_6 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_6;
    }
    if(_S482)
    {
        float3 below_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_3, next_2, (float3)along_1);
    }
    float3 result_7 = result_6 + coefficient_3 * _S478[3U];
    float3 coefficient_7 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[4U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_7 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_7;
    }
    if(_S482)
    {
        float3 below_4 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_4, next_2, (float3)along_1);
    }
    float3 result_8 = result_7 + coefficient_3 * _S478[4U];
    float3 coefficient_8 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[5U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_8 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_8;
    }
    if(_S482)
    {
        float3 below_5 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_5, next_2, (float3)along_1);
    }
    float3 result_9 = result_8 + coefficient_3 * _S478[5U];
    float3 coefficient_9 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[6U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_9 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_9;
    }
    if(_S482)
    {
        float3 below_6 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_6, next_2, (float3)along_1);
    }
    float3 result_10 = result_9 + coefficient_3 * _S478[6U];
    float3 coefficient_10 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[7U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_10 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_10;
    }
    if(_S482)
    {
        float3 below_7 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_7, next_2, (float3)along_1);
    }
    float3 result_11 = result_10 + coefficient_3 * _S478[7U];
    float3 coefficient_11 = gSetModelInstances_gEnvironment_0[_S474].irradiance_0[8U].xyz;
    if(_S481)
    {
        coefficient_3 = coefficient_11 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_11;
    }
    if(_S482)
    {
        float3 below_8 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {
            next_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(2U + level_7), int(0))).xyz;
        }
        else
        {
            next_2 = (float3)0.0f;
        }
        coefficient_3 = coefficient_3 + lerp(below_8, next_2, (float3)along_1);
    }
    float3 result_12 = result_11 + coefficient_3 * _S478[8U];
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
    bool _S484 = BvhHitSomething_0(hit_10);
    float4 _S485;
    if(_S484)
    {
        _S485 = float4(origin_9 + direction_16 * hit_10.t_0, 1.0f);
    }
    else
    {
        _S485 = float4(direction_16, 0.0f);
    }
    sample_3 = _S485;
    float3 point_5;
    if(_S484)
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
    if(_S484)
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
        float _S486 = 1.5f * voxel_15;
        float _S487 = max(_S486 - dot(point_6 - position_17, normal_19), 0.0f);
        bool close_0;
        if(_S487 > 0.0f)
        {
            float3 along_2 = normal_19 - hit_10.normal_2 * dot(normal_19, hit_10.normal_2);
            float alongLength_0 = length(along_2);
            bool _S488 = alongLength_0 > 0.0010000000474974513f;
            float move_0;
            if(_S488)
            {
                move_0 = _S487 / alongLength_0;
            }
            else
            {
                move_0 = 3.0f * voxel_15 + 1.0f;
            }
            float _S489 = 3.0f * voxel_15;
            if(move_0 > _S489)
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
                move_0 = _S489;
            }
            else
            {
                gap_0 = false;
            }
            if(_S488)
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
            close_0 = (hit_10.t_0) < _S486;
        }
        else
        {
            close_0 = false;
        }
        float _S490 = float(seed_2 & 16777215U);
        float _S491 = _S490 / 1.6777216e+07f;
        bool _S492;
        if(gap_0)
        {
            _S492 = true;
        }
        else
        {
            _S492 = close_0;
        }
        float3 lit_2 = GiHitLitAt_1(gi_14, point_5, point_6, hit_10, origin_9, _S491, emission_5, false, true, !_S492);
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
            float3 _S493 = GiHitAlbedo_0(hit_10);
            float3 fromScreen_0;
            bool shown_1;
            bool _S494 = GiScreenHit_0(screen_4, hit_10, point_6, _S493, emission_5, fromScreen_0, shown_1);
            if(_S494)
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
        bool _S495 = !GiHitKnown_0(lit_3);
        if(_S495)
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
            float3 _S496 = GiHitEmission_0(hit_10);
            float3 fromScreen_1;
            bool shown_2;
            bool bounced_0 = GiScreenHit_0(screen_4, hit_10, point_6, albedo_4, _S496, fromScreen_1, shown_2);
            if(shown_2)
            {
                return float4(fromScreen_1, 1.0f);
            }
            float3 irradiance_1 = GiHitIrradiance_0(gi_14, point_6, hit_10.normal_2, _S490 / 1.6777216e+07f, max(dot(origin_9 - point_6, hit_10.normal_2), 0.0f));
            float3 _S497 = albedo_4 * irradiance_1 / 3.1415927410125732f;
            if(bounced_0)
            {
                point_5 = fromScreen_1;
            }
            else
            {
                point_5 = (float3)0.0f;
            }
            return float4(_S497 + point_5, 1.0f);
        }
        if(_S495)
        {
            if(gather_0)
            {
                _S485 = float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            else
            {
                _S485 = float4(0.0f, 0.0f, 0.0f, -1.0f);
            }
            return _S485;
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
    uint _S498 = gPushConstants_0.frameIndex_0;
    uint _S499;
    if(anyHit_4)
    {
        _S499 = 4U;
    }
    else
    {
        _S499 = 0U;
    }
    query_1.TraceRayInline(gSetModelInstances_gBvhScene_0[_S498], _S499, mask_3, ray_1);
    for(;;)
    {
        bool _S500 = query_1.Proceed();
        if(_S500)
        {
        }
        else
        {
            break;
        }
        uint _S501 = query_1.CandidateInstanceID();
        uint _S502 = query_1.CandidateGeometryIndex();
        uint4 geometry_4 = BvhRayQueryGeometry_0(_S501, _S502);
        uint _S503 = geometry_4.x;
        uint _S504 = geometry_4.y;
        uint _S505 = query_1.CandidatePrimitiveIndex();
        uint _S506 = _S504 + _S505 * 3U;
        float2 _S507 = query_1.CandidateTriangleBarycentrics();
        if(BvhOpaque_Accept_0(_S503, _S506, _S507))
        {
            query_1.CommitNonOpaqueTriangleHit();
        }
    }
    uint _S508 = query_1.CommittedStatus();
    if(_S508 != 1U)
    {
        return BvhNothing_0(tmax_5);
    }
    uint _S509 = query_1.CommittedInstanceIndex();
    instance_4 = _S509;
    uint _S510 = query_1.CommittedInstanceID();
    uint _S511 = query_1.CommittedGeometryIndex();
    uint4 geometry_5 = BvhRayQueryGeometry_0(_S510, _S511);
    uint primitive_3 = query_1.CommittedPrimitiveIndex();
    uint _S512 = query_1.CommittedInstanceIndex();
    float3  corners_2[int(3)];
    BvhRayQueryCorners_0(_S512, geometry_5, primitive_3, corners_2);
    BvhHit_0 hit_11 = BvhNothing_0(tmax_5);
    float _S513 = query_1.CommittedRayT();
    hit_11.t_0 = _S513;
    float2 _S514 = query_1.CommittedTriangleBarycentrics();
    hit_11.barycentrics_0 = _S514;
    hit_11.primitive_0 = primitive_3;
    hit_11.flags_3 = geometry_5.x;
    hit_11.firstIndex_0 = geometry_5.y + primitive_3 * 3U;
    bool _S515 = BvhRayQueryMoving_0(_S509);
    hit_11.moves_0 = _S515;
    if(!_S515)
    {
        hit_11.modelInstance_0 = geometry_5.z;
    }
    hit_11.normalInstance_0 = geometry_5.w;
    float3 normal_20 = normalize(cross(corners_2[int(1)] - corners_2[int(0)], corners_2[int(2)] - corners_2[int(0)]));
    bool _S516 = (dot(normal_20, direction_17)) < 0.0f;
    hit_11.frontFace_0 = _S516;
    float3 _S517;
    if(_S516)
    {
        _S517 = normal_20;
    }
    else
    {
        _S517 = - normal_20;
    }
    hit_11.normal_2 = _S517;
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
    float3 _S518 = (float3)0.0f;
    float3 _S519 = max(radiance_10, _S518);
    float3 radiance_11;
    if((hit_12.t_0) < emissionReach_1)
    {
        radiance_11 = max(_S519 - emission_6 * (1.0f - hit_12.t_0 * hit_12.t_0 / (emissionReach_1 * emissionReach_1)), _S518);
    }
    else
    {
        radiance_11 = _S519;
    }
    result_13.radiance_9 = float4(radiance_11, 0.0f);
    bool _S520;
    if(!hit_12.frontFace_0)
    {
        _S520 = ((hit_12.flags_3) & 1U) == 0U;
    }
    else
    {
        _S520 = false;
    }
    result_13.backface_2 = _S520;
    return true;
}

float4 GiNearTrace_1(GiData_0 gi_15, float3 position_18, float3 normal_21, float3 direction_19, float bias_3, float voxel_16, bool gather_1, GiScreen_0 screen_5)
{
    bool far_7;
    float4 sample_4;
    float3 sampleNormal_1;
    float4 _S521 = GiNearTrace_0(gi_15, position_18, normal_21, direction_19, bias_3, voxel_16, gather_1, screen_5, far_7, sample_4, sampleNormal_1);
    return _S521;
}

BvhHit_0 BvhTraceInstances_3(float3 origin_12, float3 direction_20, float tmax_6, bool anyHit_5, uint mask_4)
{
    uint instance_5;
    BvhHit_0 _S522 = BvhTraceInstances_2(origin_12, direction_20, tmax_6, anyHit_5, mask_4, instance_5);
    return _S522;
}

static const float  kSheenAlbedo_0[int(144)] = { 1.0f, 0.62300002574920654f, 0.14679999649524689f, 0.024100000038743019f, 0.0024000001139938831f, 9.9999997473787516e-05f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.81999999284744263f, 0.28769999742507935f, 0.080399997532367706f, 0.016499999910593033f, 0.0024000001139938831f, 0.00019999999494757503f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0.64230000972747803f, 0.35490000247955322f, 0.17880000174045563f, 0.083300001919269562f, 0.035500001162290573f, 0.013500000350177288f, 0.00419999985024333f, 0.0010000000474974513f, 9.9999997473787516e-05f, 0.0f, 1.0f, 0.97850000858306885f, 0.67750000953674316f, 0.45080000162124634f, 0.28819999098777771f, 0.17900000512599945f, 0.10700000077486038f, 0.060699999332427979f, 0.031700000166893005f, 0.014399999752640724f, 0.0049000000581145287f, 0.000699999975040555f, 0.98009997606277466f, 0.83160001039505005f, 0.61779999732971191f, 0.44940000772476196f, 0.32179999351501465f, 0.22740000486373901f, 0.15729999542236328f, 0.10610000044107437f, 0.068199999630451202f, 0.040399998426437378f, 0.020500000566244125f, 0.0070000002160668373f, 0.78039997816085815f, 0.69279998540878296f, 0.53609997034072876f, 0.41150000691413879f, 0.31529998779296875f, 0.24009999632835388f, 0.18039999902248383f, 0.1339000016450882f, 0.0966000035405159f, 0.066100001335144043f, 0.041200000792741776f, 0.0210999995470047f, 0.62959998846054077f, 0.57330000400543213f, 0.45500001311302185f, 0.36250001192092896f, 0.2906000018119812f, 0.23240000009536743f, 0.18440000712871552f, 0.14560000598430634f, 0.11309999972581863f, 0.085000000894069672f, 0.060100000351667404f, 0.038100000470876694f, 0.51569998264312744f, 0.4747999906539917f, 0.38330000638961792f, 0.31400001049041748f, 0.25979998707771301f, 0.21500000357627869f, 0.17720000445842743f, 0.14630000293254852f, 0.11990000307559967f, 0.096100002527236938f, 0.074100002646446228f, 0.053399998694658279f, 0.4309999942779541f, 0.39710000157356262f, 0.32440000772476196f, 0.27140000462532043f, 0.22980000078678131f, 0.19490000605583191f, 0.16519999504089355f, 0.14100000262260437f, 0.12020000070333481f, 0.10119999945163727f, 0.083099998533725739f, 0.065200001001358032f, 0.37040001153945923f, 0.33959999680519104f, 0.28009998798370361f, 0.23790000379085541f, 0.20489999651908875f, 0.17710000276565552f, 0.15320000052452087f, 0.13410000503063202f, 0.11779999732971191f, 0.10300000011920929f, 0.088600002229213715f, 0.074100002646446228f, 0.33059999346733093f, 0.30189999938011169f, 0.25099998712539673f, 0.21559999883174896f, 0.18799999356269836f, 0.1648000031709671f, 0.14480000734329224f, 0.12909999489784241f, 0.1160999983549118f, 0.10440000146627426f, 0.093099996447563171f, 0.081699997186660767f, 0.31040000915527344f, 0.2840999960899353f, 0.23810000717639923f, 0.20640000700950623f, 0.18170000612735748f, 0.16089999675750732f, 0.14309999346733093f, 0.12939999997615814f, 0.11829999834299088f, 0.10859999805688858f, 0.099399998784065247f, 0.090199999511241913f };
static uint2 gFragmentPixel_0;

static bool gFragmentShadowMask_0;

static bool gFragmentGiNear_0;

static bool gFragmentGiSides_0 = false;

static bool gFragmentEmitters_0;

uint DebugView_0()
{
    uint _S523;
    if(Skipped_0(8U))
    {
        _S523 = 0U;
    }
    else
    {
        _S523 = gPushConstants_0.debugView_0;
    }
    return _S523;
}

static bool gLightWaterKnown_0 = false;

static float3 gLightWaterAt_0 = (float3)0.0f;

uint3 OceanPcg3d_0(uint3 v_5)
{
    uint3 _S524 = v_5 * 1664525U + 1013904223U;
    uint3 _S525 = _S524;
    _S525[int(0)] = _S525[int(0)] + _S524.y * _S524.z;
    _S525[int(1)] = _S525[int(1)] + _S525.z * _S525.x;
    _S525[int(2)] = _S525[int(2)] + _S525.x * _S525.y;
    uint3 _S526 = _S525 ^ (_S525 >> 16U);
    _S525 = _S526;
    _S525[int(0)] = _S525[int(0)] + _S526.y * _S526.z;
    _S525[int(1)] = _S525[int(1)] + _S525.z * _S525.x;
    _S525[int(2)] = _S525[int(2)] + _S525.x * _S525.y;
    return _S525;
}

struct OceanTiles_0
{
    int2  corners_3[int(3)];
    float2  offsets_0[int(3)];
    float3 weights_0;
    float3 gradientsX_0;
    float3 gradientsZ_0;
};

OceanTiles_0 OceanTilesAt_0(float2 place_1, uint cascade_0, float size_6)
{
    float unit_1 = size_6 / 0.81649661064147949f;
    float2 at_6 = place_1 / unit_1;
    float2 skewed_0 = at_6 + (at_6.x + at_6.y) * 0.3660254180431366f;
    float2 cell_1 = floor(skewed_0);
    float2 f_0 = skewed_0 - cell_1;
    OceanTiles_0 tiles_0;
    int2 _S527 = int2(cell_1);
    tiles_0.corners_3[int(0)] = _S527;
    int2 _S528;
    if((f_0.x) >= (f_0.y))
    {
        _S528 = int2(int(1), int(0));
    }
    else
    {
        _S528 = int2(int(0), int(1));
    }
    tiles_0.corners_3[int(1)] = _S527 + _S528;
    tiles_0.corners_3[int(2)] = _S527 + int2(int(1), int(1));
    float3 weights_1;
    float3 gradientsX_1;
    float3 gradientsZ_1;
    float2 _S529 = float2(tiles_0.corners_3[0U]);
    float2 d_7 = at_6 - (_S529 - (_S529.x + _S529.y) * 0.21132487058639526f);
    float _S530 = max(1.0f - dot(d_7, d_7) / 0.42666670680046082f, 0.0f);
    weights_1[0U] = _S530 * _S530 * _S530;
    float _S531 = 0.42666670680046082f * unit_1;
    float2 gradient_0 = -6.0f * _S530 * _S530 / _S531 * d_7;
    gradientsX_1[0U] = gradient_0.x;
    gradientsZ_1[0U] = gradient_0.y;
    uint _S532 = cascade_0 + 2654435769U;
    tiles_0.offsets_0[0U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[0U]), _S532)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S533 = float2(tiles_0.corners_3[1U]);
    float2 d_8 = at_6 - (_S533 - (_S533.x + _S533.y) * 0.21132487058639526f);
    float _S534 = max(1.0f - dot(d_8, d_8) / 0.42666670680046082f, 0.0f);
    weights_1[1U] = _S534 * _S534 * _S534;
    float2 gradient_1 = -6.0f * _S534 * _S534 / _S531 * d_8;
    gradientsX_1[1U] = gradient_1.x;
    gradientsZ_1[1U] = gradient_1.y;
    tiles_0.offsets_0[1U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[1U]), _S532)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S535 = float2(tiles_0.corners_3[2U]);
    float2 d_9 = at_6 - (_S535 - (_S535.x + _S535.y) * 0.21132487058639526f);
    float _S536 = max(1.0f - dot(d_9, d_9) / 0.42666670680046082f, 0.0f);
    weights_1[2U] = _S536 * _S536 * _S536;
    float2 gradient_2 = -6.0f * _S536 * _S536 / _S531 * d_9;
    gradientsX_1[2U] = gradient_2.x;
    gradientsZ_1[2U] = gradient_2.y;
    tiles_0.offsets_0[2U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[2U]), _S532)).xy) >> 8U) * 5.9604644775390625e-08f;
    float n_2 = sqrt(dot(weights_1, weights_1));
    float3 _S537 = weights_1 / n_2;
    tiles_0.weights_0 = _S537;
    tiles_0.gradientsX_0 = (gradientsX_1 - _S537 * (dot(weights_1, gradientsX_1) / n_2)) / n_2;
    tiles_0.gradientsZ_0 = (gradientsZ_1 - _S537 * (dot(weights_1, gradientsZ_1) / n_2)) / n_2;
    return tiles_0;
}

static float gLightWaterDepth_0 = 0.0f;

float3 OceanSprayDisplacement_0(uint _S538, int _S539, float2 _S540, float _S541, uint _S542)
{
    float3 displacement_0;
    int _S543;
    float4 _S544;
    float _S545;
    float3 displacement_1;
    StructuredBuffer<OceanData_0 > _S546 = gSetModelInstances_gOceanData_0[_S538];
    uint _S547 = 126U + _S546[_S539].parity_0 * 4U;
    float3 _S548 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                if(0U >= _S542)
                {
                    _S543 = int(0);
                    break;
                }
                OceanWaves_0 _S549 = _S546[_S539].waves_0;
                float _S550 = _S541 * 256.0f;
                float _S551 = max(log2(_S550 / _S546[_S539].waves_0.cascadeSizes_0[0U]), 0.0f);
                OceanTiles_0 _S552 = OceanTilesAt_0(_S540, 0U, _S546[_S539].waves_0.cascadeSizes_0[0U]);
                if((_S552.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = _S552.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S547].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S549.cascadeSizes_0[0U] + _S552.offsets_0[0U], _S551).xyz;
                }
                else
                {
                    displacement_0 = _S548;
                }
                if((_S552.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S552.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S547].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S549.cascadeSizes_0[0U] + _S552.offsets_0[1U], _S551).xyz;
                }
                if((_S552.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S552.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S547].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S549.cascadeSizes_0[0U] + _S552.offsets_0[2U], _S551).xyz;
                }
                _S543 = int(2);
                _S544 = _S549.cascadeSizes_0;
                _S545 = _S550;
                break;
            }
            if(_S543 != int(2))
            {
                break;
            }
            _S543 = int(1);
            break;
        }
        if(_S543 != int(1))
        {
            displacement_0 = _S548;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(1U >= _S542)
                {
                    _S543 = int(0);
                    displacement_1 = displacement_0;
                    break;
                }
                float4 _S553 = _S544;
                float _S554 = max(log2(_S545 / _S544[1U]), 0.0f);
                OceanTiles_0 _S555 = OceanTilesAt_0(_S540, 1U, _S544[1U]);
                if((_S555.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S555.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S547 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S553[1U] + _S555.offsets_0[0U], _S554).xyz;
                }
                if((_S555.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S555.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S547 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S553[1U] + _S555.offsets_0[1U], _S554).xyz;
                }
                if((_S555.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S555.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S547 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S553[1U] + _S555.offsets_0[2U], _S554).xyz;
                }
                _S543 = int(2);
                displacement_1 = _S548;
                break;
            }
            if(_S543 != int(2))
            {
                break;
            }
            _S543 = int(1);
            break;
        }
        if(_S543 != int(1))
        {
            displacement_0 = displacement_1;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(2U >= _S542)
                {
                    _S543 = int(0);
                    displacement_1 = displacement_0;
                    break;
                }
                float4 _S556 = _S544;
                float _S557 = max(log2(_S545 / _S544[2U]), 0.0f);
                OceanTiles_0 _S558 = OceanTilesAt_0(_S540, 2U, _S544[2U]);
                if((_S558.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S558.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S547 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S556[2U] + _S558.offsets_0[0U], _S557).xyz;
                }
                if((_S558.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S558.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S547 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S556[2U] + _S558.offsets_0[1U], _S557).xyz;
                }
                if((_S558.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S558.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S547 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S556[2U] + _S558.offsets_0[2U], _S557).xyz;
                }
                _S543 = int(2);
                break;
            }
            if(_S543 != int(2))
            {
                break;
            }
            _S543 = int(1);
            break;
        }
        if(_S543 != int(1))
        {
            displacement_0 = displacement_1;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(3U >= _S542)
                {
                    _S543 = int(0);
                    displacement_1 = displacement_0;
                    break;
                }
                float4 _S559 = _S544;
                float _S560 = max(log2(_S545 / _S544[3U]), 0.0f);
                OceanTiles_0 _S561 = OceanTilesAt_0(_S540, 3U, _S544[3U]);
                if((_S561.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S561.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S547 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S559[3U] + _S561.offsets_0[0U], _S560).xyz;
                }
                if((_S561.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S561.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S547 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S559[3U] + _S561.offsets_0[1U], _S560).xyz;
                }
                if((_S561.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S561.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S547 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S540 / _S559[3U] + _S561.offsets_0[2U], _S560).xyz;
                }
                _S543 = int(2);
                break;
            }
            if(_S543 != int(2))
            {
                break;
            }
            _S543 = int(1);
            break;
        }
        if(_S543 != int(1))
        {
            displacement_0 = displacement_1;
            break;
        }
        break;
    }
    return displacement_0;
}

float OceanDepthAt_0(uint _S562, int _S563, float3 _S564, bool _S565)
{
    StructuredBuffer<OceanData_0 > _S566 = gSetModelInstances_gOceanData_0[_S562];
    float metersPerUnit_2 = gPushConstants_0.metersPerUnit_0;
    float depth_5 = (_S566[_S563].surface_0.x - _S564.y) * gPushConstants_0.metersPerUnit_0;
    bool _S567;
    if(_S565)
    {
        _S567 = (abs(depth_5)) < (_S566[_S563].seaHeight_0);
    }
    else
    {
        _S567 = false;
    }
    float depth_6;
    if(_S567)
    {
        float2 over_0 = _S564.xz * metersPerUnit_2;
        depth_6 = depth_5 + OceanSprayDisplacement_0(_S562, _S563, over_0 - OceanSprayDisplacement_0(_S562, _S563, over_0 - OceanSprayDisplacement_0(_S562, _S563, over_0, 0.0f, 2U).xz, 0.0f, 2U).xz, 0.0f, 4U).y * saturate(2.0f - 2.0f * abs(depth_5) / _S566[_S563].seaHeight_0);
    }
    else
    {
        depth_6 = depth_5;
    }
    return depth_6;
}

void LightWaterAt_0(float3 position_19)
{
    if(Skipped_0(4096U))
    {
        return;
    }
    uint _S568 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {
        return;
    }
    gLightWaterKnown_0 = true;
    gLightWaterAt_0 = position_19;
    gLightWaterDepth_0 = OceanDepthAt_0(_S568, int(0), position_19, true);
    return;
}

float4 FirstTexCoordDerivatives_0(float2 uv_2)
{
    return float4(ddx(uv_2), ddy(uv_2));
}

float OceanFoamDrawn_0(float windSpeed_0)
{
    return saturate((windSpeed_0 - 12.0f) / 16.0f);
}

float OceanPhase_0(float omega_0, uint timeSteps_1, float timeRest_1)
{
    uint n_3 = uint(omega_0 * 10430.3779296875f + 0.5f);
    return frac(float((n_3 * timeSteps_1) & 1048575U) * 9.5367431640625e-07f + float(n_3) * timeRest_1);
}

float2 OceanFoamNoise_0(float2 at_7, uint seed_3, float swirl_0, uint timeSteps_2, float timeRest_2)
{
    float2 cell_2 = floor(at_7);
    float2 local_0 = at_7 - cell_2;
    int2 _S569 = int2(cell_2);
    float2 blend_1 = local_0 * local_0 * local_0 * (local_0 * (local_0 * 6.0f - 15.0f) + 10.0f);
    float2  values_0[int(4)];
    uint3 hash_3 = OceanPcg3d_0(uint3(asuint(_S569), seed_3));
    float2 angles_0 = float2((hash_3.xy) >> 8U) * 3.74507038714000373e-07f;
    bool _S570 = swirl_0 > 0.0f;
    float _S571;
    float2 angles_1;
    if(_S570)
    {
        float rate_0 = swirl_0 * (float((hash_3.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_0 < 0.0f)
        {
            _S571 = -2.0f;
        }
        else
        {
            _S571 = 2.0f;
        }
        angles_1 = angles_0 + _S571 * 3.1415927410125732f * OceanPhase_0(abs(rate_0), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_0;
    }
    float _S572 = angles_1.x;
    float _S573 = angles_1.y;
    values_0[0U] = float2(dot(float2(cos(_S572), sin(_S572)), local_0), dot(float2(cos(_S573), sin(_S573)), local_0));
    int2 offset_3 = int2(int(1), int(0));
    uint3 hash_4 = OceanPcg3d_0(uint3(asuint(_S569 + offset_3), seed_3));
    float2 angles_2 = float2((hash_4.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S570)
    {
        float rate_1 = swirl_0 * (float((hash_4.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_1 < 0.0f)
        {
            _S571 = -2.0f;
        }
        else
        {
            _S571 = 2.0f;
        }
        angles_1 = angles_2 + _S571 * 3.1415927410125732f * OceanPhase_0(abs(rate_1), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_2;
    }
    float2 toward_0 = local_0 - float2(offset_3);
    float _S574 = angles_1.x;
    float _S575 = angles_1.y;
    values_0[1U] = float2(dot(float2(cos(_S574), sin(_S574)), toward_0), dot(float2(cos(_S575), sin(_S575)), toward_0));
    int2 offset_4 = int2(int(0), int(1));
    uint3 hash_5 = OceanPcg3d_0(uint3(asuint(_S569 + offset_4), seed_3));
    float2 angles_3 = float2((hash_5.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S570)
    {
        float rate_2 = swirl_0 * (float((hash_5.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_2 < 0.0f)
        {
            _S571 = -2.0f;
        }
        else
        {
            _S571 = 2.0f;
        }
        angles_1 = angles_3 + _S571 * 3.1415927410125732f * OceanPhase_0(abs(rate_2), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_3;
    }
    float2 toward_1 = local_0 - float2(offset_4);
    float _S576 = angles_1.x;
    float _S577 = angles_1.y;
    values_0[2U] = float2(dot(float2(cos(_S576), sin(_S576)), toward_1), dot(float2(cos(_S577), sin(_S577)), toward_1));
    int2 offset_5 = int2(int(1), int(1));
    uint3 hash_6 = OceanPcg3d_0(uint3(asuint(_S569 + offset_5), seed_3));
    float2 angles_4 = float2((hash_6.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S570)
    {
        float rate_3 = swirl_0 * (float((hash_6.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_3 < 0.0f)
        {
            _S571 = -2.0f;
        }
        else
        {
            _S571 = 2.0f;
        }
        angles_1 = angles_4 + _S571 * 3.1415927410125732f * OceanPhase_0(abs(rate_3), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_4;
    }
    float2 toward_2 = local_0 - float2(offset_5);
    float _S578 = angles_1.x;
    float _S579 = angles_1.y;
    values_0[3U] = float2(dot(float2(cos(_S578), sin(_S578)), toward_2), dot(float2(cos(_S579), sin(_S579)), toward_2));
    float2 _S580 = (float2)blend_1.x;
    return lerp(lerp(values_0[int(0)], values_0[int(1)], _S580), lerp(values_0[int(2)], values_0[int(3)], _S580), (float2)blend_1.y);
}

float2 OceanFoamNoise_1(float2 at_8, uint seed_4)
{
    return OceanFoamNoise_0(at_8, seed_4, 0.0f, 0U, 0.0f);
}

float2 OceanFoamRagged_0(float2 place_2)
{
    float _S581 = place_2.x;
    float _S582 = place_2.y;
    return place_2 + 0.40000000596046448f * (OceanFoamNoise_1(place_2, 24U) + OceanFoamNoise_1(3.0f * float2(0.80000001192092896f * _S581 - 0.60000002384185791f * _S582, 0.60000002384185791f * _S581 + 0.80000001192092896f * _S582), 25U) / 3.0f);
}

float2 OceanFoamRaggedTexels_0(float2 place_3, float texel_0, uint cascade_1)
{
    float cell_3 = 1.2000000476837158f * texel_0;
    if(cell_3 <= 3.0f)
    {
        return (float2)0.0f;
    }
    float _S583 = place_3.x;
    float _S584 = place_3.y;
    return texel_0 * OceanFoamNoise_1(float2(0.80000001192092896f * _S583 - 0.60000002384185791f * _S584, 0.60000002384185791f * _S583 + 0.80000001192092896f * _S584) / cell_3, 48U + cascade_1);
}

float4 OceanCatmullRom_0(Texture2D<float4 > image_0, SamplerState wrap_0, float2 uv_3)
{
    float2 position_20 = frac(uv_3) * 256.0f;
    float2 center_0 = floor(position_20 - 0.5f) + 0.5f;
    float2 f_1 = position_20 - center_0;
    float2 _S585 = 0.5f * f_1;
    float2 w0_0 = f_1 * (-0.5f + f_1 * (1.0f - _S585));
    float2 _S586 = f_1 * f_1;
    float2 _S587 = 1.5f * f_1;
    float2 w2_0 = f_1 * (0.5f + f_1 * (2.0f - _S587));
    float2 w3_0 = _S586 * (-0.5f + _S585);
    float2 w12_0 = 1.0f + _S586 * (-2.5f + _S587) + w2_0;
    float2 at0_0 = (center_0 - 1.0f) / 256.0f;
    float2 at12_0 = (center_0 + w2_0 / w12_0) / 256.0f;
    float2 at3_0 = (center_0 + 2.0f) / 256.0f;
    float _S588 = at12_0.x;
    float _S589 = w12_0.x;
    float _S590 = _S589 * w0_0.y;
    float _S591 = at12_0.y;
    float _S592 = w12_0.y;
    float _S593 = w0_0.x * _S592;
    float _S594 = _S589 * _S592;
    float _S595 = w3_0.x * _S592;
    float _S596 = _S589 * w3_0.y;
    return (image_0.SampleLevel(wrap_0, float2(_S588, at0_0.y), 0.0f) * _S590 + image_0.SampleLevel(wrap_0, float2(at0_0.x, _S591), 0.0f) * _S593 + image_0.SampleLevel(wrap_0, at12_0, 0.0f) * _S594 + image_0.SampleLevel(wrap_0, float2(at3_0.x, _S591), 0.0f) * _S595 + image_0.SampleLevel(wrap_0, float2(_S588, at3_0.y), 0.0f) * _S596) / (_S590 + _S593 + _S594 + _S595 + _S596);
}

struct OceanPixelCopy_0
{
    float4 displacement_2;
    float4 slopes_0;
    float dxz_0;
    float3 covariance_0;
    float4 across_3;
};

OceanPixelCopy_0 OceanPixelCopyAt_0(uint displacementImage_0, uint cascade_2, SamplerState wrap_1, float2 uv_4, float2 dx_0, float2 dy_0, float texels_0, float smooth_0)
{
    OceanPixelCopy_0 copy_0;
    copy_0.displacement_2 = gSetGlobalTextures_gTextures_0[displacementImage_0].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S597 = 134U + cascade_2;
    float4 slopes_1 = gSetGlobalTextures_gTextures_0[_S597].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S598 = 138U + cascade_2;
    float4 moments_0 = gSetGlobalTextures_gTextures_0[_S598].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    float _S599 = slopes_1.x;
    float _S600 = slopes_1.y;
    copy_0.covariance_0 = texels_0 * float3(max(moments_0.x - _S599 * _S599, 0.0f), max(moments_0.y - _S600 * _S600, 0.0f), moments_0.z - _S599 * _S600);
    copy_0.across_3 = (float4)0.0f;
    if(texels_0 < 1.0f)
    {
        float2 _S601 = float2(0.001953125f, 0.0f);
        float2 alongX_0 = gSetGlobalTextures_gTextures_0[_S597].SampleLevel(wrap_1, uv_4 + _S601, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S597].SampleLevel(wrap_1, uv_4 - _S601, 0.0f).xy;
        float2 _S602 = float2(0.0f, 0.001953125f);
        float2 alongZ_0 = gSetGlobalTextures_gTextures_0[_S597].SampleLevel(wrap_1, uv_4 + _S602, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S597].SampleLevel(wrap_1, uv_4 - _S602, 0.0f).xy;
        float2 sideX_0 = dx_0 * 256.0f / max(length(dx_0) * 256.0f, 1.0f);
        float2 sideY_0 = dy_0 * 256.0f / max(length(dy_0) * 256.0f, 1.0f);
        copy_0.across_3 = sqrt(1.0f - texels_0) * float4(alongX_0 * sideX_0.x + alongZ_0 * sideX_0.y, alongX_0 * sideY_0.x + alongZ_0 * sideY_0.y);
    }
    copy_0.slopes_0 = slopes_1;
    float _S603 = moments_0.w;
    copy_0.dxz_0 = _S603;
    if(smooth_0 > 0.0f)
    {
        copy_0.slopes_0 = lerp(slopes_1, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S597], wrap_1, uv_4), (float4)smooth_0);
        copy_0.dxz_0 = lerp(_S603, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S598], wrap_1, uv_4).w, smooth_0);
    }
    return copy_0;
}

float4 OceanTileSlopes_0(float3 displacement_3, float2 gradient_3, out float dxz_1)
{
    float _S604 = displacement_3.x;
    float _S605 = gradient_3.y;
    float _S606 = displacement_3.z;
    float _S607 = gradient_3.x;
    dxz_1 = 0.5f * (_S604 * _S605 + _S606 * _S607);
    return float4(displacement_3.y * gradient_3, _S604 * _S607, _S606 * _S605);
}

float OceanJacobian_0(float3 derivatives_0)
{
    float _S608 = derivatives_0.z;
    return (1.0f + derivatives_0.x) * (1.0f + derivatives_0.y) - _S608 * _S608;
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
    float _S609;
    if(x_3 < 0.0f)
    {
        _S609 = tail_0;
    }
    else
    {
        _S609 = 1.0f - tail_0;
    }
    return _S609;
}

float OceanNormalPdf_0(float x_4)
{
    return 0.39894229173660278f * exp(-0.5f * x_4 * x_4);
}

float2 OceanWhitecapShares_0(float threshold_0, float variance_0)
{
    float _S610 = max(variance_0, 9.99999993922529029e-09f);
    float s_1 = sqrt(_S610);
    if(threshold_0 <= 0.0f)
    {
        float tails_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S610) * 0.57735025882720947f;
        return float2(tails_0, (threshold_0 - 0.25f * _S610) * tails_0);
    }
    float r_7 = sqrt(threshold_0);
    float a_2 = (-2.0f * r_7 - 2.0f) / s_1;
    float _S611 = 2.0f * r_7;
    float b_3 = (_S611 - 2.0f) / s_1;
    float inside_1 = OceanNormalCdf_0(b_3) - OceanNormalCdf_0(a_2);
    float _S612 = r_7 + 1.0f;
    float left_2 = 0.5f * OceanErfcScaled_0((_S611 + 0.66666668653488159f) * 1.7320507764816284f / s_1 * 0.70710676908493042f) * exp(-2.0f * _S612 * _S612 / _S610);
    float upper_0 = (_S611 - 0.66666668653488159f) * 1.7320507764816284f / s_1;
    float right_0;
    if(upper_0 >= 0.0f)
    {
        float _S613 = r_7 - 1.0f;
        right_0 = 0.5f * OceanErfcScaled_0(upper_0 * 0.70710676908493042f) * exp(-2.0f * _S613 * _S613 / _S610);
    }
    else
    {
        right_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S610) * (1.0f - 0.5f * OceanErfcScaled_0(- upper_0 * 0.70710676908493042f) * exp(-0.5f * upper_0 * upper_0));
    }
    float tails_1 = (left_2 + right_0) * 0.57735025882720947f;
    return float2(saturate(inside_1 + tails_1), inside_1 + 0.5f * s_1 * ((1.0f - r_7) * OceanNormalPdf_0(a_2) - (1.0f + r_7) * OceanNormalPdf_0(b_3)) + (threshold_0 - 0.25f * _S610) * tails_1);
}

float OceanWhitecaps_0(float threshold_1, float jacobian_0, float variance_1)
{
    if(jacobian_0 <= 0.05000000074505806f)
    {
        float _S614;
        if(jacobian_0 < threshold_1)
        {
            _S614 = 1.0f;
        }
        else
        {
            _S614 = 0.0f;
        }
        return _S614;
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
    float _S615 = covariance_1.x;
    float _S616 = covariance_1.y;
    float mean_1 = 0.5f * (_S615 + _S616);
    float difference_0 = 0.5f * (_S615 - _S616);
    float _S617 = covariance_1.z;
    float spread_0 = sqrt(difference_0 * difference_0 + _S617 * _S617);
    float _S618 = min(sqrt(2.0f * (mean_1 + spread_0)), 1.0f);
    float _S619 = min(sqrt(2.0f * max(mean_1 - spread_0, 0.0f)), 1.0f);
    float2 along_3;
    if(difference_0 >= 0.0f)
    {
        along_3 = float2(difference_0 + spread_0, _S617);
    }
    else
    {
        along_3 = float2(_S617, spread_0 - difference_0);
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
    if(_S619 < 1.0f)
    {
        strength_0 = sqrt(saturate((_S618 - _S619) / (1.0f - _S619)));
    }
    else
    {
        strength_0 = 0.0f;
    }
    return float4(sqrt(_S619), strength_0, along_3);
}

float OceanNormalQuantile_0(float p_1)
{
    return 4.9099998474121094f * (pow(p_1, 0.14000000059604645f) - pow(1.0f - p_1, 0.14000000059604645f));
}

float OceanFoamGathered_0(float share_8, float3 crests_0)
{
    bool _S620;
    if(share_8 <= 0.0010000000474974513f)
    {
        _S620 = true;
    }
    else
    {
        _S620 = share_8 >= 0.99900001287460327f;
    }
    if(_S620)
    {
        return share_8;
    }
    float thick_0 = smoothstep(0.05000000074505806f, 0.15000000596046448f, share_8);
    float _S621 = thick_0 * thick_0;
    float3 _S622 = crests_0 * float3(thick_0, _S621, _S621);
    return OceanNormalCdf_0((OceanNormalQuantile_0(share_8) * sqrt(1.0f + _S622.z) - _S622.x) / sqrt(1.0f + _S622.y));
}

float2 OceanFoamDetail_0(float2 at_9, float footprint_0)
{
    float2 _S623 = at_9 / 0.60000002384185791f;
    float _S624 = 4.0f * footprint_0;
    float kept_7 = saturate(2.0f - _S624 / 0.60000002384185791f);
    float sum_1;
    if(kept_7 > 0.0f)
    {
        sum_1 = kept_7 * OceanFoamNoise_1(_S623, 32U).x;
    }
    else
    {
        sum_1 = 0.0f;
    }
    float _S625 = 1.0f - kept_7 * kept_7;
    float _S626 = _S623.x;
    float _S627 = _S623.y;
    float2 _S628 = 2.130000114440918f * float2(0.80000001192092896f * _S626 - 0.60000002384185791f * _S627, 0.60000002384185791f * _S626 + 0.80000001192092896f * _S627);
    float kept_8 = saturate(2.0f - _S624 / 0.28169015049934387f);
    if(kept_8 > 0.0f)
    {
        sum_1 = sum_1 + kept_8 * 0.80000001192092896f * OceanFoamNoise_1(_S628, 33U).x;
    }
    float faded_0 = _S625 + (1.0f - kept_8 * kept_8) * 0.80000001192092896f * 0.80000001192092896f;
    float _S629 = _S628.x;
    float _S630 = _S628.y;
    float2 _S631 = 2.130000114440918f * float2(0.80000001192092896f * _S629 - 0.60000002384185791f * _S630, 0.60000002384185791f * _S629 + 0.80000001192092896f * _S630);
    float kept_9 = saturate(2.0f - _S624 / 0.1322488933801651f);
    if(kept_9 > 0.0f)
    {
        sum_1 = sum_1 + kept_9 * 0.64000004529953003f * OceanFoamNoise_1(_S631, 34U).x;
    }
    float faded_1 = faded_0 + (1.0f - kept_9 * kept_9) * 0.64000004529953003f * 0.64000004529953003f;
    float _S632 = _S631.x;
    float _S633 = _S631.y;
    float2 _S634 = 2.130000114440918f * float2(0.80000001192092896f * _S632 - 0.60000002384185791f * _S633, 0.60000002384185791f * _S632 + 0.80000001192092896f * _S633);
    float kept_10 = saturate(2.0f - _S624 / 0.062088679522275925f);
    if(kept_10 > 0.0f)
    {
        sum_1 = sum_1 + kept_10 * 0.51200002431869507f * OceanFoamNoise_1(_S634, 35U).x;
    }
    float faded_2 = faded_1 + (1.0f - kept_10 * kept_10) * 0.51200002431869507f * 0.51200002431869507f;
    float _S635 = _S634.x;
    float _S636 = _S634.y;
    float2 _S637 = 2.130000114440918f * float2(0.80000001192092896f * _S635 - 0.60000002384185791f * _S636, 0.60000002384185791f * _S635 + 0.80000001192092896f * _S636);
    float kept_11 = saturate(2.0f - _S624 / 0.029149612411856651f);
    if(kept_11 > 0.0f)
    {
        sum_1 = sum_1 + kept_11 * 0.40960001945495605f * OceanFoamNoise_1(_S637, 36U).x;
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
    float2 _S638 = at_10;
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
        float2 bends_0 = float2(_S638.x / 5.0f, _S638.y) / 1.1000000238418579f;
        _S638[int(1)] = _S638[int(1)] + 0.80000001192092896f * look_1.y * drawn_2 * (OceanFoamNoise_1(bends_0, 26U).x + OceanFoamNoise_1(3.0f * bends_0, 27U).x / 3.0f);
        float2 _S639 = float2(_S638.x / 6.0f, _S638.y);
        _S638[int(0)] = _S638[int(0)] / (1.0f + 20.0f * drawn_2);
        float _S640 = 4.0f * footprint_1;
        float kept_12 = saturate(2.0f - _S640 / 1.1000000238418579f);
        float sum_2;
        if(kept_12 > 0.0f)
        {
            sum_2 = kept_12 * OceanFoamNoise_0(_S639 / 1.1000000238418579f, 28U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        else
        {
            sum_2 = 0.0f;
        }
        float _S641 = 1.0f - kept_12 * kept_12;
        float kept_13 = saturate(2.0f - _S640 / 0.34999999403953552f);
        if(kept_13 > 0.0f)
        {
            sum_2 = sum_2 + kept_13 * 0.80000001192092896f * OceanFoamNoise_0(_S639 / 0.34999999403953552f, 29U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        float faded_4 = _S641 + (1.0f - kept_13 * kept_13) * 0.80000001192092896f * 0.80000001192092896f;
        float gathered_0 = 0.80000001192092896f * drawn_2;
        float _S642 = 1.0f - gathered_0;
        float _S643 = gathered_0 * (OceanFoamDetailVariance_0() / 0.076303452253341675f);
        patches_0 = float2(sqrt(_S642) * detail_1.x + sqrt(_S643) * sum_2, _S642 * detail_1.y + _S643 * faded_4 * 0.21570000052452087f * 0.21570000052452087f);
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
    float _S644 = all_0 * densest_0;
    float _S645 = clamp(share_10 / _S644, 1.0f, 2.0f);
    float _S646 = look_1.x * (0.5f + 3.0f * drawn_2 * (1.0f - saturate(share_10 / _S644)));
    float2 cells_0 = _S638 / 0.69999998807907104f;
    float _S647 = look_1.y * lerp(0.80000001192092896f, 0.30000001192092896f, drawn_2);
    float _S648 = 0.60000002384185791f * detail_1.x;
    float noise_0 = abs(OceanFoamNoise_0(cells_0 + _S647 * OceanFoamNoise_0(cells_0, 16U, 0.80000001192092896f, timeSteps_3, timeRest_3), 40U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S648);
    float halfWidth_0 = 0.5f * widths_0[0U] * 1.3142857551574707f * _S645;
    float _S649 = _S646 * _S646;
    float _S650 = 0.25f * footprint_1 * footprint_1;
    float _S651 = max(sqrt(_S649 * halfWidth_0 * halfWidth_0 + _S650 * 1.3142857551574707f * 1.3142857551574707f), 9.99999997475242708e-07f);
    float _S652 = 4.0f * footprint_1;
    float2 cells_1 = _S638 / 0.25f;
    float noise_1 = abs(OceanFoamNoise_0(cells_1 + _S647 * OceanFoamNoise_0(cells_1, 17U, 0.80000001192092896f, timeSteps_3, timeRest_3), 41U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S648);
    float halfWidth_1 = 0.5f * widths_0[1U] * 3.6800000667572021f * _S645;
    float _S653 = max(sqrt(_S649 * halfWidth_1 * halfWidth_1 + _S650 * 3.6800000667572021f * 3.6800000667572021f), 9.99999997475242708e-07f);
    return patch_0 * (1.0f - (1.0f - saturate(lerp(threads_0[0U] * _S645, OceanNormalCdf_0((halfWidth_0 - noise_0) / _S651) - OceanNormalCdf_0((- halfWidth_0 - noise_0) / _S651), saturate(2.0f - _S652 / 0.69999998807907104f)))) * (1.0f - saturate(lerp(threads_0[1U] * _S645, OceanNormalCdf_0((halfWidth_1 - noise_1) / _S653) - OceanNormalCdf_0((- halfWidth_1 - noise_1) / _S653), saturate(2.0f - _S652 / 0.25f)))));
}

float OceanFoam_0(float2 place_5, float2 wind_1, float scale_4, float dense_0, float lace_0, float streaks_0, float2 look_2, float footprint_2, uint timeSteps_4, float timeRest_4)
{
    bool _S654;
    if(dense_0 <= 0.0f)
    {
        _S654 = lace_0 <= 0.0f;
    }
    else
    {
        _S654 = false;
    }
    if(_S654)
    {
        _S654 = streaks_0 <= 0.0f;
    }
    else
    {
        _S654 = false;
    }
    if(_S654)
    {
        return 0.0f;
    }
    float2 at_11 = float2(dot(place_5, wind_1) / 1.5f, wind_1.x * place_5.y - wind_1.y * place_5.x) / scale_4;
    float _S655 = footprint_2 / scale_4;
    float2 detail_2 = OceanFoamDetail_0(at_11, _S655);
    float bare_0 = (1.0f - OceanFoamDissolve_0(dense_0, detail_2)) * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, lace_0, look_2, _S655, 0.0f, timeSteps_4, timeRest_4));
    float bare_1;
    if(streaks_0 > 0.0f)
    {
        bare_1 = bare_0 * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, streaks_0, look_2, _S655, 1.0f, timeSteps_4, timeRest_4));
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

bool OceanBreaks_0(uint _S656, int _S657, uint _S658)
{
    StructuredBuffer<OceanData_0 > _S659 = gSetModelInstances_gOceanData_0[_S656];
    bool _S660;
    if(_S658 < 3U)
    {
        _S660 = (_S659[_S657].waves_0.bandLow_0[_S658]) < (_S659[_S657].whitecapWaveNumber_0);
    }
    else
    {
        _S660 = false;
    }
    return _S660;
}

uint OceanWhitecapCut_0(uint _S661, int _S662)
{
    StructuredBuffer<OceanData_0 > _S663 = gSetModelInstances_gOceanData_0[_S661];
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
        bool _S664;
        if(OceanBreaks_0(_S661, _S662, cascade_3))
        {
            _S664 = (_S663[_S662].whitecapWaveNumber_0) < (_S663[_S662].waves_0.bandHigh_0[cascade_3]);
        }
        else
        {
            _S664 = false;
        }
        if(_S664)
        {
            return cascade_3;
        }
        cascade_3 = cascade_3 + 1U;
    }
    return 4U;
}

OceanPixel_0 OceanPixelAt_0(float2 place_6)
{
    float4 _S665;
    float2 _S666;
    float2 _S667;
    float2 _S668;
    float2 _S669;
    float2 _S670;
    float _S671;
    float4 _S672;
    float2 raggedTexels_0;
    float3 _S673;
    float2 shorter_0;
    bool _S674;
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
    float _S675;
    float _S676;
    float _S677;
    float _S678;
    float _S679;
    float3 _S680;
    float _S681;
    float _S682;
    float _S683;
    float _S684;
    float _S685;
    float3 _S686;
    float _S687;
    float _S688;
    float _S689;
    float _S690;
    float _S691;
    float3 _S692;
    float _S693;
    float _S694;
    float _S695;
    float _S696;
    float _S697;
    uint frameIndex_4 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S698 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float4 derivatives_1 = FirstTexCoordDerivatives_0(place_6) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0)));
    float4 _S699 = (float4)0.0f;
    OceanWaves_0 _S700 = _S698[int(0)].waves_0;
    float2 wind_2 = _S698[int(0)].waves_0.wind_0.xy;
    float4 _S701 = _S698[int(0)].surface_0;
    float _S702 = _S698[int(0)].surface_0.z;
    float _S703 = _S698[int(0)].surface_0.w;
    float _S704 = wind_2.x;
    float _S705 = wind_2.y;
    float3 _S706 = 0.5f * _S702 * (1.0f - _S703) * float3(1.0f, 1.0f, 0.0f) + _S702 * _S703 * float3(_S704 * _S704, _S705 * _S705, _S704 * _S705);
    float2 _S707 = (float2)0.0f;
    float _S708 = max(OceanFoamDrawn_0(_S698[int(0)].waves_0.wind_0.z), _S698[int(0)].foamTrailStreaks_0);
    float2 raggedTexels_1 = OceanFoamRagged_0(place_6);
    uint _S709 = 126U + _S698[int(0)].parity_0 * 4U;
    uint _S710 = OceanWhitecapCut_0(gPushConstants_0.frameIndex_0, int(0));
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S665 = _S700.cascadeSizes_0;
                float2 _S711 = place_6 / _S700.cascadeSizes_0[0U];
                float2 _S712 = derivatives_1.xy;
                _S666 = _S712;
                float2 dx_1 = _S712 / _S700.cascadeSizes_0[0U];
                float2 _S713 = derivatives_1.zw;
                _S667 = _S713;
                float2 dy_1 = _S713 / _S700.cascadeSizes_0[0U];
                float wide_1 = sqrt(max(dot(dx_1, dx_1), dot(dy_1, dy_1))) * 256.0f;
                float _S714 = saturate(wide_1 - 1.0f);
                float _S715 = saturate(2.0f - 2.0f * wide_1);
                OceanTiles_0 _S716 = OceanTilesAt_0(place_6, 0U, _S700.cascadeSizes_0[0U]);
                bool _S717 = OceanBreaks_0(frameIndex_4, int(0), 0U);
                float2 alongStill_0 = wind_2 * 0.0078125f;
                _S668 = alongStill_0;
                float2 _S718 = float2(- _S705, _S704);
                _S669 = _S718;
                float2 acrossStill_0 = _S718 / 256.0f;
                float longer_0 = 1.0f + 5.0f * _S708;
                float2 _S719 = alongStill_0 * longer_0;
                _S670 = _S719;
                float _S720 = sqrt(longer_0);
                _S671 = _S720;
                float2 _S721 = acrossStill_0 / _S720;
                float4 _S722 = _S698[int(0)].breakingSpeeds_0;
                _S672 = _S698[int(0)].breakingSpeeds_0;
                float2 _S723 = wind_2 * (0.62831854820251465f * _S698[int(0)].breakingSpeeds_0[0U] * _S698[int(0)].breakingSpeeds_0[0U] / (9.8100004196166992f * _S700.cascadeSizes_0[0U]));
                if(_S717)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S700.cascadeSizes_0[0U] / 256.0f, 0U) - wind_2 * (_S698[int(0)].breakLead_0 * _S722[0U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S724 = dx_1 * max(1.0f, 0.00390625f / max(length(dx_1), 9.999999960041972e-13f));
                float2 _S725 = dy_1 * max(1.0f, 0.00390625f / max(length(dy_1), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S673 = _S716.weights_0;
                            if((_S716.weights_0[0U]) <= 0.0f)
                            {
                                slopes_3 = _S699;
                                dxz_3 = 0.0f;
                                covariance_2 = _S706;
                                slopesAcross_0 = _S699;
                                shorter_0 = _S707;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            float2 _S726 = _S711 + _S716.offsets_0[0U];
                            OceanPixelCopy_0 copy_1 = OceanPixelCopyAt_0(_S709, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S726, dx_1, dy_1, _S714, _S715);
                            float4 _S727 = _S716.weights_0[0U] * copy_1.slopes_0;
                            float tileDxz_0;
                            float4 _S728 = OceanTileSlopes_0(copy_1.displacement_2.xyz, float2(_S716.gradientsX_0[0U], _S716.gradientsZ_0[0U]), tileDxz_0);
                            float4 _S729 = _S727 + _S728;
                            float _S730 = _S716.weights_0[0U] * copy_1.dxz_0 + tileDxz_0;
                            float _S731 = _S716.weights_0[0U] * _S716.weights_0[0U];
                            float3 covariance_3 = _S706 + _S731 * copy_1.covariance_0;
                            float4 _S732 = _S716.weights_0[0U] * copy_1.across_3;
                            if(!_S717)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 0U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_0 = float2(copy_1.slopes_0.z + copy_1.slopes_0.w, copy_1.displacement_2.w);
                                if(_S717)
                                {
                                    float4 longer_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S726, dx_1, dy_1);
                                    float _S733 = longer_1.x + longer_1.y;
                                    float2 _S734 = divergence_0 - float2(_S733, longer_1.w);
                                    divergence_0 = _S734;
                                    divergence_0[int(1)] = divergence_0[int(1)] - 2.0f * _S733 * _S734.x;
                                }
                                shorter_0 = float2(_S716.weights_0[0U] * divergence_0.x, _S731 * max(divergence_0.y - divergence_0.x * divergence_0.x, 0.0f));
                            }
                            else
                            {
                                shorter_0 = _S707;
                            }
                            if(_S717)
                            {
                                float2 at_12 = raggedTexels_0 / _S700.cascadeSizes_0[0U] + _S716.offsets_0[0U];
                                bool _S735 = 0U == _S710;
                                if(_S735)
                                {
                                    slopes_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S724, _S725);
                                }
                                else
                                {
                                    slopes_3 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S724, _S725).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S724, _S725).w, gSetGlobalTextures_gTextures_0[_S709].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S724, _S725).w);
                                }
                                float divergence_1 = slopes_3.x + slopes_3.y;
                                float _S736 = max(slopes_3.w - divergence_1 * divergence_1, 0.0f);
                                float _S737 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_0 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(slopes_3.xyz), _S736);
                                if(_S735)
                                {
                                    covariance_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12 + _S723, _S724, _S725).xyz;
                                }
                                else
                                {
                                    float2 _S738 = at_12 + _S723;
                                    covariance_2 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S738, _S724, _S725).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S738, _S724, _S725).w);
                                }
                                float front_0 = whitecap_0 * (1.0f - OceanWhitecaps_0(_S737, OceanJacobian_0(covariance_2), _S736));
                                float4 plain_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1, dy_1);
                                float fresh_0 = plain_0.z;
                                float2 spread_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S719 * 2.0f, dy_1 + _S721 * 2.0f).xy;
                                float old_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S719 * 6.0f, dy_1 + _S721 * 6.0f).w;
                                float _S739 = plain_0.x - fresh_0;
                                float _S740 = 1.0f - _S708;
                                float wake_0 = fresh_0 + _S739 * _S740;
                                float _S741 = _S731 * (1.0f - (1.0f - (front_0 + 0.69999998807907104f * (whitecap_0 - front_0))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_0));
                                float _S742 = spread_1.y;
                                float _S743 = _S731 * saturate(0.30000001192092896f * wake_0 + _S740 * (_S742 + old_0));
                                float _S744 = _S731 * saturate(_S708 * (_S739 + _S742 + old_0));
                                float _S745 = _S731 * max(whitecap_0, fresh_0);
                                float _S746 = spread_1.x;
                                if(_S708 > 0.0f)
                                {
                                    dxz_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    dxz_3 = _S746;
                                }
                                float _S747 = _S731 * max(whitecap_0 * whitecap_0, dxz_3 * dxz_3);
                                dxz_3 = _S741;
                                dense_1 = _S743;
                                lace_1 = _S744;
                                streaks_1 = _S745;
                                newest_0 = _S747;
                            }
                            else
                            {
                                dxz_3 = 0.0f;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                            }
                            float _S748 = dxz_3;
                            float _S749 = dense_1;
                            float _S750 = lace_1;
                            float _S751 = streaks_1;
                            float _S752 = newest_0;
                            slopes_3 = _S729;
                            dxz_3 = _S730;
                            covariance_2 = covariance_3;
                            slopesAcross_0 = _S732;
                            dense_1 = _S748;
                            lace_1 = _S749;
                            streaks_1 = _S750;
                            newest_0 = _S751;
                            bubbles_1 = _S752;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S753 = _S673;
                            if((_S673[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S754 = _S711 + _S716.offsets_0[1U];
                            OceanPixelCopy_0 copy_2 = OceanPixelCopyAt_0(_S709, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S754, dx_1, dy_1, _S714, _S715);
                            float4 _S755 = _S753[1U] * copy_2.slopes_0;
                            float tileDxz_1;
                            float4 _S756 = OceanTileSlopes_0(copy_2.displacement_2.xyz, float2(_S716.gradientsX_0[1U], _S716.gradientsZ_0[1U]), tileDxz_1);
                            float4 slopes_4 = slopes_3 + (_S755 + _S756);
                            float dxz_4 = dxz_3 + (_S753[1U] * copy_2.dxz_0 + tileDxz_1);
                            float _S757 = _S753[1U] * _S753[1U];
                            float3 covariance_4 = covariance_2 + _S757 * copy_2.covariance_0;
                            float4 slopesAcross_1 = slopesAcross_0 + _S753[1U] * copy_2.across_3;
                            if(!_S717)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 0U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_2 = float2(copy_2.slopes_0.z + copy_2.slopes_0.w, copy_2.displacement_2.w);
                                if(_S717)
                                {
                                    float4 longer_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S754, dx_1, dy_1);
                                    float _S758 = longer_2.x + longer_2.y;
                                    float2 _S759 = divergence_2 - float2(_S758, longer_2.w);
                                    divergence_2 = _S759;
                                    divergence_2[int(1)] = divergence_2[int(1)] - 2.0f * _S758 * _S759.x;
                                }
                                shorter_0 = shorter_0 + float2(_S753[1U] * divergence_2.x, _S757 * max(divergence_2.y - divergence_2.x * divergence_2.x, 0.0f));
                            }
                            if(_S717)
                            {
                                float2 at_13 = raggedTexels_0 / _S700.cascadeSizes_0[0U] + _S716.offsets_0[1U];
                                bool _S760 = 0U == _S710;
                                if(_S760)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S724, _S725);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S724, _S725).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S724, _S725).w, gSetGlobalTextures_gTextures_0[_S709].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S724, _S725).w);
                                }
                                float divergence_3 = blurred_0.x + blurred_0.y;
                                float _S761 = max(blurred_0.w - divergence_3 * divergence_3, 0.0f);
                                float _S762 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_1 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S761);
                                if(_S760)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13 + _S723, _S724, _S725).xyz;
                                }
                                else
                                {
                                    float2 _S763 = at_13 + _S723;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S763, _S724, _S725).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S763, _S724, _S725).w);
                                }
                                float front_1 = whitecap_1 * (1.0f - OceanWhitecaps_0(_S762, OceanJacobian_0(beyond_1), _S761));
                                float4 plain_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1, dy_1);
                                float fresh_1 = plain_1.z;
                                float2 spread_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S719 * 2.0f, dy_1 + _S721 * 2.0f).xy;
                                float old_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S719 * 6.0f, dy_1 + _S721 * 6.0f).w;
                                float _S764 = plain_1.x - fresh_1;
                                float _S765 = 1.0f - _S708;
                                float wake_1 = fresh_1 + _S764 * _S765;
                                float dense_2 = dense_1 + _S757 * (1.0f - (1.0f - (front_1 + 0.69999998807907104f * (whitecap_1 - front_1))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_1));
                                float _S766 = spread_2.y;
                                float lace_2 = lace_1 + _S757 * saturate(0.30000001192092896f * wake_1 + _S765 * (_S766 + old_1));
                                float streaks_2 = streaks_1 + _S757 * saturate(_S708 * (_S764 + _S766 + old_1));
                                float newest_1 = newest_0 + _S757 * max(whitecap_1, fresh_1);
                                float _S767 = spread_2.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S767;
                                }
                                float bubbles_2 = bubbles_1 + _S757 * max(whitecap_1 * whitecap_1, under_3 * under_3);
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
                            float3 _S768 = _S673;
                            if((_S673[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S769 = _S711 + _S716.offsets_0[2U];
                            OceanPixelCopy_0 copy_3 = OceanPixelCopyAt_0(_S709, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S769, dx_1, dy_1, _S714, _S715);
                            float4 _S770 = _S768[2U] * copy_3.slopes_0;
                            float tileDxz_2;
                            float4 _S771 = OceanTileSlopes_0(copy_3.displacement_2.xyz, float2(_S716.gradientsX_0[2U], _S716.gradientsZ_0[2U]), tileDxz_2);
                            float4 slopes_5 = slopes_3 + (_S770 + _S771);
                            float dxz_5 = dxz_3 + (_S768[2U] * copy_3.dxz_0 + tileDxz_2);
                            float _S772 = _S768[2U] * _S768[2U];
                            float3 covariance_5 = covariance_2 + _S772 * copy_3.covariance_0;
                            float4 slopesAcross_2 = slopesAcross_0 + _S768[2U] * copy_3.across_3;
                            if(!_S717)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 0U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_4 = float2(copy_3.slopes_0.z + copy_3.slopes_0.w, copy_3.displacement_2.w);
                                if(_S717)
                                {
                                    float4 longer_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S769, dx_1, dy_1);
                                    float _S773 = longer_3.x + longer_3.y;
                                    float2 _S774 = divergence_4 - float2(_S773, longer_3.w);
                                    divergence_4 = _S774;
                                    divergence_4[int(1)] = divergence_4[int(1)] - 2.0f * _S773 * _S774.x;
                                }
                                shorter_0 = shorter_0 + float2(_S768[2U] * divergence_4.x, _S772 * max(divergence_4.y - divergence_4.x * divergence_4.x, 0.0f));
                            }
                            if(_S717)
                            {
                                float2 at_14 = raggedTexels_0 / _S700.cascadeSizes_0[0U] + _S716.offsets_0[2U];
                                bool _S775 = 0U == _S710;
                                if(_S775)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S724, _S725);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S724, _S725).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S724, _S725).w, gSetGlobalTextures_gTextures_0[_S709].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S724, _S725).w);
                                }
                                float divergence_5 = blurred_0.x + blurred_0.y;
                                float _S776 = max(blurred_0.w - divergence_5 * divergence_5, 0.0f);
                                float _S777 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_2 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S776);
                                if(_S775)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14 + _S723, _S724, _S725).xyz;
                                }
                                else
                                {
                                    float2 _S778 = at_14 + _S723;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S778, _S724, _S725).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S778, _S724, _S725).w);
                                }
                                float front_2 = whitecap_2 * (1.0f - OceanWhitecaps_0(_S777, OceanJacobian_0(beyond_1), _S776));
                                float4 plain_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1, dy_1);
                                float fresh_2 = plain_2.z;
                                float2 spread_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S719 * 2.0f, dy_1 + _S721 * 2.0f).xy;
                                float old_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S719 * 6.0f, dy_1 + _S721 * 6.0f).w;
                                float _S779 = plain_2.x - fresh_2;
                                float _S780 = 1.0f - _S708;
                                float wake_2 = fresh_2 + _S779 * _S780;
                                float dense_3 = dense_1 + _S772 * (1.0f - (1.0f - (front_2 + 0.69999998807907104f * (whitecap_2 - front_2))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_2));
                                float _S781 = spread_3.y;
                                float lace_3 = lace_1 + _S772 * saturate(0.30000001192092896f * wake_2 + _S780 * (_S781 + old_2));
                                float streaks_3 = streaks_1 + _S772 * saturate(_S708 * (_S779 + _S781 + old_2));
                                float newest_2 = newest_0 + _S772 * max(whitecap_2, fresh_2);
                                float _S782 = spread_3.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S782;
                                }
                                float bubbles_3 = bubbles_1 + _S772 * max(whitecap_2 * whitecap_2, under_3 * under_3);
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
                _S675 = 1.0f - dense_1;
                _S676 = 1.0f - lace_1;
                _S677 = 1.0f - streaks_1;
                _S678 = 1.0f - newest_0;
                _S679 = 1.0f - bubbles_1;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S783 = _S665;
                float2 _S784 = place_6 / _S665[1U];
                float2 dx_2 = _S666 / _S665[1U];
                float2 dy_2 = _S667 / _S665[1U];
                float wide_2 = sqrt(max(dot(dx_2, dx_2), dot(dy_2, dy_2))) * 256.0f;
                float _S785 = saturate(wide_2 - 1.0f);
                float _S786 = saturate(2.0f - 2.0f * wide_2);
                OceanTiles_0 _S787 = OceanTilesAt_0(place_6, 1U, _S665[1U]);
                bool _S788 = OceanBreaks_0(frameIndex_4, int(0), 1U);
                float2 acrossStill_1 = _S669 / 256.0f;
                float2 _S789 = acrossStill_1 / _S671;
                float4 _S790 = _S672;
                float2 _S791 = wind_2 * (0.62831854820251465f * _S672[1U] * _S672[1U] / (9.8100004196166992f * _S665[1U]));
                if(_S788)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S783[1U] / 256.0f, 1U) - wind_2 * (_S698[int(0)].breakLead_0 * _S790[1U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S792 = dx_2 * max(1.0f, 0.00390625f / max(length(dx_2), 9.999999960041972e-13f));
                float2 _S793 = dy_2 * max(1.0f, 0.00390625f / max(length(dy_2), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S680 = _S787.weights_0;
                            if((_S787.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S794 = _S709 + 1U;
                            float2 _S795 = _S784 + _S787.offsets_0[0U];
                            OceanPixelCopy_0 copy_4 = OceanPixelCopyAt_0(_S794, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S795, dx_2, dy_2, _S785, _S786);
                            float4 _S796 = _S787.weights_0[0U] * copy_4.slopes_0;
                            float tileDxz_3;
                            float4 _S797 = OceanTileSlopes_0(copy_4.displacement_2.xyz, float2(_S787.gradientsX_0[0U], _S787.gradientsZ_0[0U]), tileDxz_3);
                            float4 slopes_6 = slopes_3 + (_S796 + _S797);
                            float dxz_6 = dxz_3 + (_S787.weights_0[0U] * copy_4.dxz_0 + tileDxz_3);
                            float _S798 = _S787.weights_0[0U] * _S787.weights_0[0U];
                            float3 covariance_6 = covariance_2 + _S798 * copy_4.covariance_0;
                            float4 slopesAcross_3 = slopesAcross_0 + _S787.weights_0[0U] * copy_4.across_3;
                            if(!_S788)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 1U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_6 = float2(copy_4.slopes_0.z + copy_4.slopes_0.w, copy_4.displacement_2.w);
                                if(_S788)
                                {
                                    float4 longer_4 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S795, dx_2, dy_2);
                                    float _S799 = longer_4.x + longer_4.y;
                                    float2 _S800 = divergence_6 - float2(_S799, longer_4.w);
                                    divergence_6 = _S800;
                                    divergence_6[int(1)] = divergence_6[int(1)] - 2.0f * _S799 * _S800.x;
                                }
                                shorter_0 = shorter_0 + float2(_S787.weights_0[0U] * divergence_6.x, _S798 * max(divergence_6.y - divergence_6.x * divergence_6.x, 0.0f));
                            }
                            if(_S788)
                            {
                                float2 at_15 = raggedTexels_0 / _S783[1U] + _S787.offsets_0[0U];
                                bool _S801 = 1U == _S710;
                                if(_S801)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S792, _S793);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S792, _S793).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S792, _S793).w, gSetGlobalTextures_gTextures_0[_S794].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S792, _S793).w);
                                }
                                float divergence_7 = blurred_0.x + blurred_0.y;
                                float _S802 = max(blurred_0.w - divergence_7 * divergence_7, 0.0f);
                                float _S803 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_3 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S802);
                                if(_S801)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15 + _S791, _S792, _S793).xyz;
                                }
                                else
                                {
                                    float2 _S804 = at_15 + _S791;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S804, _S792, _S793).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S804, _S792, _S793).w);
                                }
                                float front_3 = whitecap_3 * (1.0f - OceanWhitecaps_0(_S803, OceanJacobian_0(beyond_1), _S802));
                                float4 plain_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2, dy_2);
                                float fresh_3 = plain_3.z;
                                float2 spread_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S670 * 2.0f, dy_2 + _S789 * 2.0f).xy;
                                float old_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S670 * 6.0f, dy_2 + _S789 * 6.0f).w;
                                float _S805 = plain_3.x - fresh_3;
                                float _S806 = 1.0f - _S708;
                                float wake_3 = fresh_3 + _S805 * _S806;
                                float _S807 = _S798 * (1.0f - (1.0f - (front_3 + 0.69999998807907104f * (whitecap_3 - front_3))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_3));
                                float _S808 = spread_4.y;
                                float _S809 = _S798 * saturate(0.30000001192092896f * wake_3 + _S806 * (_S808 + old_3));
                                float _S810 = _S798 * saturate(_S708 * (_S805 + _S808 + old_3));
                                float _S811 = _S798 * max(whitecap_3, fresh_3);
                                float _S812 = spread_4.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S668 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S812;
                                }
                                float _S813 = _S798 * max(whitecap_3 * whitecap_3, under_3 * under_3);
                                dense_1 = _S807;
                                lace_1 = _S809;
                                streaks_1 = _S810;
                                newest_0 = _S811;
                                bubbles_1 = _S813;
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
                            float3 _S814 = _S680;
                            if((_S680[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S815 = _S709 + 1U;
                            float2 _S816 = _S784 + _S787.offsets_0[1U];
                            OceanPixelCopy_0 copy_5 = OceanPixelCopyAt_0(_S815, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S816, dx_2, dy_2, _S785, _S786);
                            float4 _S817 = _S814[1U] * copy_5.slopes_0;
                            float tileDxz_4;
                            float4 _S818 = OceanTileSlopes_0(copy_5.displacement_2.xyz, float2(_S787.gradientsX_0[1U], _S787.gradientsZ_0[1U]), tileDxz_4);
                            float4 slopes_7 = slopes_3 + (_S817 + _S818);
                            float dxz_7 = dxz_3 + (_S814[1U] * copy_5.dxz_0 + tileDxz_4);
                            float _S819 = _S814[1U] * _S814[1U];
                            float3 covariance_7 = covariance_2 + _S819 * copy_5.covariance_0;
                            float4 slopesAcross_4 = slopesAcross_0 + _S814[1U] * copy_5.across_3;
                            if(!_S788)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 1U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_8 = float2(copy_5.slopes_0.z + copy_5.slopes_0.w, copy_5.displacement_2.w);
                                if(_S788)
                                {
                                    float4 longer_5 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S816, dx_2, dy_2);
                                    float _S820 = longer_5.x + longer_5.y;
                                    float2 _S821 = divergence_8 - float2(_S820, longer_5.w);
                                    divergence_8 = _S821;
                                    divergence_8[int(1)] = divergence_8[int(1)] - 2.0f * _S820 * _S821.x;
                                }
                                shorter_0 = shorter_0 + float2(_S814[1U] * divergence_8.x, _S819 * max(divergence_8.y - divergence_8.x * divergence_8.x, 0.0f));
                            }
                            if(_S788)
                            {
                                float2 at_16 = raggedTexels_0 / _S783[1U] + _S787.offsets_0[1U];
                                bool _S822 = 1U == _S710;
                                if(_S822)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S792, _S793);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S792, _S793).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S792, _S793).w, gSetGlobalTextures_gTextures_0[_S815].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S792, _S793).w);
                                }
                                float divergence_9 = blurred_0.x + blurred_0.y;
                                float _S823 = max(blurred_0.w - divergence_9 * divergence_9, 0.0f);
                                float _S824 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_4 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S823);
                                if(_S822)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16 + _S791, _S792, _S793).xyz;
                                }
                                else
                                {
                                    float2 _S825 = at_16 + _S791;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S825, _S792, _S793).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S825, _S792, _S793).w);
                                }
                                float front_4 = whitecap_4 * (1.0f - OceanWhitecaps_0(_S824, OceanJacobian_0(beyond_1), _S823));
                                float4 plain_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2, dy_2);
                                float fresh_4 = plain_4.z;
                                float2 spread_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S670 * 2.0f, dy_2 + _S789 * 2.0f).xy;
                                float old_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S670 * 6.0f, dy_2 + _S789 * 6.0f).w;
                                float _S826 = plain_4.x - fresh_4;
                                float _S827 = 1.0f - _S708;
                                float wake_4 = fresh_4 + _S826 * _S827;
                                float dense_4 = dense_1 + _S819 * (1.0f - (1.0f - (front_4 + 0.69999998807907104f * (whitecap_4 - front_4))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_4));
                                float _S828 = spread_5.y;
                                float lace_4 = lace_1 + _S819 * saturate(0.30000001192092896f * wake_4 + _S827 * (_S828 + old_4));
                                float streaks_4 = streaks_1 + _S819 * saturate(_S708 * (_S826 + _S828 + old_4));
                                float newest_3 = newest_0 + _S819 * max(whitecap_4, fresh_4);
                                float _S829 = spread_5.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S668 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S829;
                                }
                                float bubbles_4 = bubbles_1 + _S819 * max(whitecap_4 * whitecap_4, under_3 * under_3);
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
                            float3 _S830 = _S680;
                            if((_S680[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S831 = _S709 + 1U;
                            float2 _S832 = _S784 + _S787.offsets_0[2U];
                            OceanPixelCopy_0 copy_6 = OceanPixelCopyAt_0(_S831, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S832, dx_2, dy_2, _S785, _S786);
                            float4 _S833 = _S830[2U] * copy_6.slopes_0;
                            float tileDxz_5;
                            float4 _S834 = OceanTileSlopes_0(copy_6.displacement_2.xyz, float2(_S787.gradientsX_0[2U], _S787.gradientsZ_0[2U]), tileDxz_5);
                            float4 slopes_8 = slopes_3 + (_S833 + _S834);
                            float dxz_8 = dxz_3 + (_S830[2U] * copy_6.dxz_0 + tileDxz_5);
                            float _S835 = _S830[2U] * _S830[2U];
                            float3 covariance_8 = covariance_2 + _S835 * copy_6.covariance_0;
                            float4 slopesAcross_5 = slopesAcross_0 + _S830[2U] * copy_6.across_3;
                            if(!_S788)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 1U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_10 = float2(copy_6.slopes_0.z + copy_6.slopes_0.w, copy_6.displacement_2.w);
                                if(_S788)
                                {
                                    float4 longer_6 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S832, dx_2, dy_2);
                                    float _S836 = longer_6.x + longer_6.y;
                                    float2 _S837 = divergence_10 - float2(_S836, longer_6.w);
                                    divergence_10 = _S837;
                                    divergence_10[int(1)] = divergence_10[int(1)] - 2.0f * _S836 * _S837.x;
                                }
                                shorter_0 = shorter_0 + float2(_S830[2U] * divergence_10.x, _S835 * max(divergence_10.y - divergence_10.x * divergence_10.x, 0.0f));
                            }
                            if(_S788)
                            {
                                float2 at_17 = raggedTexels_0 / _S783[1U] + _S787.offsets_0[2U];
                                bool _S838 = 1U == _S710;
                                if(_S838)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S792, _S793);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S792, _S793).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S792, _S793).w, gSetGlobalTextures_gTextures_0[_S831].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S792, _S793).w);
                                }
                                float divergence_11 = blurred_0.x + blurred_0.y;
                                float _S839 = max(blurred_0.w - divergence_11 * divergence_11, 0.0f);
                                float _S840 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_5 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S839);
                                if(_S838)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17 + _S791, _S792, _S793).xyz;
                                }
                                else
                                {
                                    float2 _S841 = at_17 + _S791;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S841, _S792, _S793).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S841, _S792, _S793).w);
                                }
                                float front_5 = whitecap_5 * (1.0f - OceanWhitecaps_0(_S840, OceanJacobian_0(beyond_1), _S839));
                                float4 plain_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2, dy_2);
                                float fresh_5 = plain_5.z;
                                float2 spread_6 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S670 * 2.0f, dy_2 + _S789 * 2.0f).xy;
                                float old_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S670 * 6.0f, dy_2 + _S789 * 6.0f).w;
                                float _S842 = plain_5.x - fresh_5;
                                float _S843 = 1.0f - _S708;
                                float wake_5 = fresh_5 + _S842 * _S843;
                                float dense_5 = dense_1 + _S835 * (1.0f - (1.0f - (front_5 + 0.69999998807907104f * (whitecap_5 - front_5))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_5));
                                float _S844 = spread_6.y;
                                float lace_5 = lace_1 + _S835 * saturate(0.30000001192092896f * wake_5 + _S843 * (_S844 + old_5));
                                float streaks_5 = streaks_1 + _S835 * saturate(_S708 * (_S842 + _S844 + old_5));
                                float newest_4 = newest_0 + _S835 * max(whitecap_5, fresh_5);
                                float _S845 = spread_6.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S668 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S845;
                                }
                                float bubbles_5 = bubbles_1 + _S835 * max(whitecap_5 * whitecap_5, under_3 * under_3);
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
                _S681 = _S675 * (1.0f - dense_1);
                _S682 = _S676 * (1.0f - lace_1);
                _S683 = _S677 * (1.0f - streaks_1);
                _S684 = _S678 * (1.0f - newest_0);
                _S685 = _S679 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S846 = _S665;
                float2 _S847 = place_6 / _S665[2U];
                float2 dx_3 = _S666 / _S665[2U];
                float2 dy_3 = _S667 / _S665[2U];
                float wide_3 = sqrt(max(dot(dx_3, dx_3), dot(dy_3, dy_3))) * 256.0f;
                float _S848 = saturate(wide_3 - 1.0f);
                float _S849 = saturate(2.0f - 2.0f * wide_3);
                OceanTiles_0 _S850 = OceanTilesAt_0(place_6, 2U, _S665[2U]);
                bool _S851 = OceanBreaks_0(frameIndex_4, int(0), 2U);
                float2 acrossStill_2 = _S669 / 256.0f;
                float2 _S852 = acrossStill_2 / _S671;
                float4 _S853 = _S672;
                float2 _S854 = wind_2 * (0.62831854820251465f * _S672[2U] * _S672[2U] / (9.8100004196166992f * _S665[2U]));
                if(_S851)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S846[2U] / 256.0f, 2U) - wind_2 * (_S698[int(0)].breakLead_0 * _S853[2U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S855 = dx_3 * max(1.0f, 0.00390625f / max(length(dx_3), 9.999999960041972e-13f));
                float2 _S856 = dy_3 * max(1.0f, 0.00390625f / max(length(dy_3), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S686 = _S850.weights_0;
                            if((_S850.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S857 = _S709 + 2U;
                            float2 _S858 = _S847 + _S850.offsets_0[0U];
                            OceanPixelCopy_0 copy_7 = OceanPixelCopyAt_0(_S857, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S858, dx_3, dy_3, _S848, _S849);
                            float4 _S859 = _S850.weights_0[0U] * copy_7.slopes_0;
                            float tileDxz_6;
                            float4 _S860 = OceanTileSlopes_0(copy_7.displacement_2.xyz, float2(_S850.gradientsX_0[0U], _S850.gradientsZ_0[0U]), tileDxz_6);
                            float4 slopes_9 = slopes_3 + (_S859 + _S860);
                            float dxz_9 = dxz_3 + (_S850.weights_0[0U] * copy_7.dxz_0 + tileDxz_6);
                            float _S861 = _S850.weights_0[0U] * _S850.weights_0[0U];
                            float3 covariance_9 = covariance_2 + _S861 * copy_7.covariance_0;
                            float4 slopesAcross_6 = slopesAcross_0 + _S850.weights_0[0U] * copy_7.across_3;
                            if(!_S851)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 2U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_12 = float2(copy_7.slopes_0.z + copy_7.slopes_0.w, copy_7.displacement_2.w);
                                if(_S851)
                                {
                                    float4 longer_7 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S858, dx_3, dy_3);
                                    float _S862 = longer_7.x + longer_7.y;
                                    float2 _S863 = divergence_12 - float2(_S862, longer_7.w);
                                    divergence_12 = _S863;
                                    divergence_12[int(1)] = divergence_12[int(1)] - 2.0f * _S862 * _S863.x;
                                }
                                shorter_0 = shorter_0 + float2(_S850.weights_0[0U] * divergence_12.x, _S861 * max(divergence_12.y - divergence_12.x * divergence_12.x, 0.0f));
                            }
                            if(_S851)
                            {
                                float2 at_18 = raggedTexels_0 / _S846[2U] + _S850.offsets_0[0U];
                                bool _S864 = 2U == _S710;
                                if(_S864)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S855, _S856);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S855, _S856).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S855, _S856).w, gSetGlobalTextures_gTextures_0[_S857].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S855, _S856).w);
                                }
                                float divergence_13 = blurred_0.x + blurred_0.y;
                                float _S865 = max(blurred_0.w - divergence_13 * divergence_13, 0.0f);
                                float _S866 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_6 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S865);
                                if(_S864)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18 + _S854, _S855, _S856).xyz;
                                }
                                else
                                {
                                    float2 _S867 = at_18 + _S854;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S867, _S855, _S856).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S867, _S855, _S856).w);
                                }
                                float front_6 = whitecap_6 * (1.0f - OceanWhitecaps_0(_S866, OceanJacobian_0(beyond_1), _S865));
                                float4 plain_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3, dy_3);
                                float fresh_6 = plain_6.z;
                                float2 spread_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S670 * 2.0f, dy_3 + _S852 * 2.0f).xy;
                                float old_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S670 * 6.0f, dy_3 + _S852 * 6.0f).w;
                                float _S868 = plain_6.x - fresh_6;
                                float _S869 = 1.0f - _S708;
                                float wake_6 = fresh_6 + _S868 * _S869;
                                float _S870 = _S861 * (1.0f - (1.0f - (front_6 + 0.69999998807907104f * (whitecap_6 - front_6))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_6));
                                float _S871 = spread_7.y;
                                float _S872 = _S861 * saturate(0.30000001192092896f * wake_6 + _S869 * (_S871 + old_6));
                                float _S873 = _S861 * saturate(_S708 * (_S868 + _S871 + old_6));
                                float _S874 = _S861 * max(whitecap_6, fresh_6);
                                float _S875 = spread_7.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S668 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S875;
                                }
                                float _S876 = _S861 * max(whitecap_6 * whitecap_6, under_3 * under_3);
                                dense_1 = _S870;
                                lace_1 = _S872;
                                streaks_1 = _S873;
                                newest_0 = _S874;
                                bubbles_1 = _S876;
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
                            float3 _S877 = _S686;
                            if((_S686[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S878 = _S709 + 2U;
                            float2 _S879 = _S847 + _S850.offsets_0[1U];
                            OceanPixelCopy_0 copy_8 = OceanPixelCopyAt_0(_S878, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S879, dx_3, dy_3, _S848, _S849);
                            float4 _S880 = _S877[1U] * copy_8.slopes_0;
                            float tileDxz_7;
                            float4 _S881 = OceanTileSlopes_0(copy_8.displacement_2.xyz, float2(_S850.gradientsX_0[1U], _S850.gradientsZ_0[1U]), tileDxz_7);
                            float4 slopes_10 = slopes_3 + (_S880 + _S881);
                            float dxz_10 = dxz_3 + (_S877[1U] * copy_8.dxz_0 + tileDxz_7);
                            float _S882 = _S877[1U] * _S877[1U];
                            float3 covariance_10 = covariance_2 + _S882 * copy_8.covariance_0;
                            float4 slopesAcross_7 = slopesAcross_0 + _S877[1U] * copy_8.across_3;
                            if(!_S851)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 2U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_14 = float2(copy_8.slopes_0.z + copy_8.slopes_0.w, copy_8.displacement_2.w);
                                if(_S851)
                                {
                                    float4 longer_8 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S879, dx_3, dy_3);
                                    float _S883 = longer_8.x + longer_8.y;
                                    float2 _S884 = divergence_14 - float2(_S883, longer_8.w);
                                    divergence_14 = _S884;
                                    divergence_14[int(1)] = divergence_14[int(1)] - 2.0f * _S883 * _S884.x;
                                }
                                shorter_0 = shorter_0 + float2(_S877[1U] * divergence_14.x, _S882 * max(divergence_14.y - divergence_14.x * divergence_14.x, 0.0f));
                            }
                            if(_S851)
                            {
                                float2 at_19 = raggedTexels_0 / _S846[2U] + _S850.offsets_0[1U];
                                bool _S885 = 2U == _S710;
                                if(_S885)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S855, _S856);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S855, _S856).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S855, _S856).w, gSetGlobalTextures_gTextures_0[_S878].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S855, _S856).w);
                                }
                                float divergence_15 = blurred_0.x + blurred_0.y;
                                float _S886 = max(blurred_0.w - divergence_15 * divergence_15, 0.0f);
                                float _S887 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_7 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S886);
                                if(_S885)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19 + _S854, _S855, _S856).xyz;
                                }
                                else
                                {
                                    float2 _S888 = at_19 + _S854;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S888, _S855, _S856).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S888, _S855, _S856).w);
                                }
                                float front_7 = whitecap_7 * (1.0f - OceanWhitecaps_0(_S887, OceanJacobian_0(beyond_1), _S886));
                                float4 plain_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3, dy_3);
                                float fresh_7 = plain_7.z;
                                float2 spread_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S670 * 2.0f, dy_3 + _S852 * 2.0f).xy;
                                float old_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S670 * 6.0f, dy_3 + _S852 * 6.0f).w;
                                float _S889 = plain_7.x - fresh_7;
                                float _S890 = 1.0f - _S708;
                                float wake_7 = fresh_7 + _S889 * _S890;
                                float dense_6 = dense_1 + _S882 * (1.0f - (1.0f - (front_7 + 0.69999998807907104f * (whitecap_7 - front_7))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_7));
                                float _S891 = spread_8.y;
                                float lace_6 = lace_1 + _S882 * saturate(0.30000001192092896f * wake_7 + _S890 * (_S891 + old_7));
                                float streaks_6 = streaks_1 + _S882 * saturate(_S708 * (_S889 + _S891 + old_7));
                                float newest_5 = newest_0 + _S882 * max(whitecap_7, fresh_7);
                                float _S892 = spread_8.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S668 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S892;
                                }
                                float bubbles_6 = bubbles_1 + _S882 * max(whitecap_7 * whitecap_7, under_3 * under_3);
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
                            float3 _S893 = _S686;
                            if((_S686[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S894 = _S709 + 2U;
                            float2 _S895 = _S847 + _S850.offsets_0[2U];
                            OceanPixelCopy_0 copy_9 = OceanPixelCopyAt_0(_S894, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S895, dx_3, dy_3, _S848, _S849);
                            float4 _S896 = _S893[2U] * copy_9.slopes_0;
                            float tileDxz_8;
                            float4 _S897 = OceanTileSlopes_0(copy_9.displacement_2.xyz, float2(_S850.gradientsX_0[2U], _S850.gradientsZ_0[2U]), tileDxz_8);
                            float4 slopes_11 = slopes_3 + (_S896 + _S897);
                            float dxz_11 = dxz_3 + (_S893[2U] * copy_9.dxz_0 + tileDxz_8);
                            float _S898 = _S893[2U] * _S893[2U];
                            float3 covariance_11 = covariance_2 + _S898 * copy_9.covariance_0;
                            float4 slopesAcross_8 = slopesAcross_0 + _S893[2U] * copy_9.across_3;
                            if(!_S851)
                            {
                                _S674 = true;
                            }
                            else
                            {
                                _S674 = 2U == _S710;
                            }
                            if(_S674)
                            {
                                float2 divergence_16 = float2(copy_9.slopes_0.z + copy_9.slopes_0.w, copy_9.displacement_2.w);
                                if(_S851)
                                {
                                    float4 longer_9 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S895, dx_3, dy_3);
                                    float _S899 = longer_9.x + longer_9.y;
                                    float2 _S900 = divergence_16 - float2(_S899, longer_9.w);
                                    divergence_16 = _S900;
                                    divergence_16[int(1)] = divergence_16[int(1)] - 2.0f * _S899 * _S900.x;
                                }
                                shorter_0 = shorter_0 + float2(_S893[2U] * divergence_16.x, _S898 * max(divergence_16.y - divergence_16.x * divergence_16.x, 0.0f));
                            }
                            if(_S851)
                            {
                                float2 at_20 = raggedTexels_0 / _S846[2U] + _S850.offsets_0[2U];
                                bool _S901 = 2U == _S710;
                                if(_S901)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S855, _S856);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S855, _S856).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S855, _S856).w, gSetGlobalTextures_gTextures_0[_S894].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S855, _S856).w);
                                }
                                float divergence_17 = blurred_0.x + blurred_0.y;
                                float _S902 = max(blurred_0.w - divergence_17 * divergence_17, 0.0f);
                                float _S903 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_8 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S902);
                                if(_S901)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20 + _S854, _S855, _S856).xyz;
                                }
                                else
                                {
                                    float2 _S904 = at_20 + _S854;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S904, _S855, _S856).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S904, _S855, _S856).w);
                                }
                                float front_8 = whitecap_8 * (1.0f - OceanWhitecaps_0(_S903, OceanJacobian_0(beyond_1), _S902));
                                float4 plain_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3, dy_3);
                                float fresh_8 = plain_8.z;
                                float2 spread_9 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S670 * 2.0f, dy_3 + _S852 * 2.0f).xy;
                                float old_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S670 * 6.0f, dy_3 + _S852 * 6.0f).w;
                                float _S905 = plain_8.x - fresh_8;
                                float _S906 = 1.0f - _S708;
                                float wake_8 = fresh_8 + _S905 * _S906;
                                float dense_7 = dense_1 + _S898 * (1.0f - (1.0f - (front_8 + 0.69999998807907104f * (whitecap_8 - front_8))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_8));
                                float _S907 = spread_9.y;
                                float lace_7 = lace_1 + _S898 * saturate(0.30000001192092896f * wake_8 + _S906 * (_S907 + old_8));
                                float streaks_7 = streaks_1 + _S898 * saturate(_S708 * (_S905 + _S907 + old_8));
                                float newest_6 = newest_0 + _S898 * max(whitecap_8, fresh_8);
                                float _S908 = spread_9.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S668 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S908;
                                }
                                float bubbles_7 = bubbles_1 + _S898 * max(whitecap_8 * whitecap_8, under_3 * under_3);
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
                _S687 = _S681 * (1.0f - dense_1);
                _S688 = _S682 * (1.0f - lace_1);
                _S689 = _S683 * (1.0f - streaks_1);
                _S690 = _S684 * (1.0f - newest_0);
                _S691 = _S685 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S909 = _S665;
                float2 _S910 = place_6 / _S665[3U];
                float2 dx_4 = _S666 / _S665[3U];
                float2 dy_4 = _S667 / _S665[3U];
                float wide_4 = sqrt(max(dot(dx_4, dx_4), dot(dy_4, dy_4))) * 256.0f;
                float _S911 = saturate(wide_4 - 1.0f);
                float _S912 = saturate(2.0f - 2.0f * wide_4);
                OceanTiles_0 _S913 = OceanTilesAt_0(place_6, 3U, _S665[3U]);
                bool _S914 = OceanBreaks_0(frameIndex_4, int(0), 3U);
                float2 acrossStill_3 = _S669 / 256.0f;
                float2 _S915 = acrossStill_3 / _S671;
                float4 _S916 = _S672;
                float2 _S917 = wind_2 * (0.62831854820251465f * _S672[3U] * _S672[3U] / (9.8100004196166992f * _S665[3U]));
                if(_S914)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S909[3U] / 256.0f, 3U) - wind_2 * (_S698[int(0)].breakLead_0 * _S916[3U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S918 = dx_4 * max(1.0f, 0.00390625f / max(length(dx_4), 9.999999960041972e-13f));
                float2 _S919 = dy_4 * max(1.0f, 0.00390625f / max(length(dy_4), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S692 = _S913.weights_0;
                            if((_S913.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S920 = _S709 + 3U;
                            OceanPixelCopy_0 copy_10 = OceanPixelCopyAt_0(_S920, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S910 + _S913.offsets_0[0U], dx_4, dy_4, _S911, _S912);
                            float4 _S921 = _S913.weights_0[0U] * copy_10.slopes_0;
                            float tileDxz_9;
                            float4 _S922 = OceanTileSlopes_0(copy_10.displacement_2.xyz, float2(_S913.gradientsX_0[0U], _S913.gradientsZ_0[0U]), tileDxz_9);
                            float4 slopes_12 = slopes_3 + (_S921 + _S922);
                            float dxz_12 = dxz_3 + (_S913.weights_0[0U] * copy_10.dxz_0 + tileDxz_9);
                            float _S923 = _S913.weights_0[0U] * _S913.weights_0[0U];
                            float3 covariance_12 = covariance_2 + _S923 * copy_10.covariance_0;
                            float4 slopesAcross_9 = slopesAcross_0 + _S913.weights_0[0U] * copy_10.across_3;
                            if(_S914)
                            {
                                float2 at_21 = raggedTexels_0 / _S909[3U] + _S913.offsets_0[0U];
                                bool _S924 = 3U == _S710;
                                if(_S924)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S918, _S919);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S918, _S919).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S918, _S919).w, gSetGlobalTextures_gTextures_0[_S920].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S918, _S919).w);
                                }
                                float divergence_18 = blurred_0.x + blurred_0.y;
                                float _S925 = max(blurred_0.w - divergence_18 * divergence_18, 0.0f);
                                float _S926 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_9 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S925);
                                if(_S924)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21 + _S917, _S918, _S919).xyz;
                                }
                                else
                                {
                                    float2 _S927 = at_21 + _S917;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S927, _S918, _S919).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S927, _S918, _S919).w);
                                }
                                float front_9 = whitecap_9 * (1.0f - OceanWhitecaps_0(_S926, OceanJacobian_0(beyond_1), _S925));
                                float4 plain_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4, dy_4);
                                float fresh_9 = plain_9.z;
                                float2 spread_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S670 * 2.0f, dy_4 + _S915 * 2.0f).xy;
                                float old_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S670 * 6.0f, dy_4 + _S915 * 6.0f).w;
                                float _S928 = plain_9.x - fresh_9;
                                float _S929 = 1.0f - _S708;
                                float wake_9 = fresh_9 + _S928 * _S929;
                                float _S930 = _S923 * (1.0f - (1.0f - (front_9 + 0.69999998807907104f * (whitecap_9 - front_9))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_9));
                                float _S931 = spread_10.y;
                                float _S932 = _S923 * saturate(0.30000001192092896f * wake_9 + _S929 * (_S931 + old_9));
                                float _S933 = _S923 * saturate(_S708 * (_S928 + _S931 + old_9));
                                float _S934 = _S923 * max(whitecap_9, fresh_9);
                                float _S935 = spread_10.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S668 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S935;
                                }
                                float _S936 = _S923 * max(whitecap_9 * whitecap_9, under_3 * under_3);
                                dense_1 = _S930;
                                lace_1 = _S932;
                                streaks_1 = _S933;
                                newest_0 = _S934;
                                bubbles_1 = _S936;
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
                            float3 _S937 = _S692;
                            if((_S692[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S938 = _S709 + 3U;
                            OceanPixelCopy_0 copy_11 = OceanPixelCopyAt_0(_S938, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S910 + _S913.offsets_0[1U], dx_4, dy_4, _S911, _S912);
                            float4 _S939 = _S937[1U] * copy_11.slopes_0;
                            float tileDxz_10;
                            float4 _S940 = OceanTileSlopes_0(copy_11.displacement_2.xyz, float2(_S913.gradientsX_0[1U], _S913.gradientsZ_0[1U]), tileDxz_10);
                            float4 slopes_13 = slopes_3 + (_S939 + _S940);
                            float dxz_13 = dxz_3 + (_S937[1U] * copy_11.dxz_0 + tileDxz_10);
                            float _S941 = _S937[1U] * _S937[1U];
                            float3 covariance_13 = covariance_2 + _S941 * copy_11.covariance_0;
                            float4 slopesAcross_10 = slopesAcross_0 + _S937[1U] * copy_11.across_3;
                            if(_S914)
                            {
                                float2 at_22 = raggedTexels_0 / _S909[3U] + _S913.offsets_0[1U];
                                bool _S942 = 3U == _S710;
                                if(_S942)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S918, _S919);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S918, _S919).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S918, _S919).w, gSetGlobalTextures_gTextures_0[_S938].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S918, _S919).w);
                                }
                                float divergence_19 = blurred_0.x + blurred_0.y;
                                float _S943 = max(blurred_0.w - divergence_19 * divergence_19, 0.0f);
                                float _S944 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_10 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S943);
                                if(_S942)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22 + _S917, _S918, _S919).xyz;
                                }
                                else
                                {
                                    float2 _S945 = at_22 + _S917;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S945, _S918, _S919).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S945, _S918, _S919).w);
                                }
                                float front_10 = whitecap_10 * (1.0f - OceanWhitecaps_0(_S944, OceanJacobian_0(beyond_1), _S943));
                                float4 plain_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4, dy_4);
                                float fresh_10 = plain_10.z;
                                float2 spread_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S670 * 2.0f, dy_4 + _S915 * 2.0f).xy;
                                float old_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S670 * 6.0f, dy_4 + _S915 * 6.0f).w;
                                float _S946 = plain_10.x - fresh_10;
                                float _S947 = 1.0f - _S708;
                                float wake_10 = fresh_10 + _S946 * _S947;
                                float dense_8 = dense_1 + _S941 * (1.0f - (1.0f - (front_10 + 0.69999998807907104f * (whitecap_10 - front_10))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_10));
                                float _S948 = spread_11.y;
                                float lace_8 = lace_1 + _S941 * saturate(0.30000001192092896f * wake_10 + _S947 * (_S948 + old_10));
                                float streaks_8 = streaks_1 + _S941 * saturate(_S708 * (_S946 + _S948 + old_10));
                                float newest_7 = newest_0 + _S941 * max(whitecap_10, fresh_10);
                                float _S949 = spread_11.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S668 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S949;
                                }
                                float bubbles_8 = bubbles_1 + _S941 * max(whitecap_10 * whitecap_10, under_3 * under_3);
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
                            float3 _S950 = _S692;
                            if((_S692[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S951 = _S709 + 3U;
                            OceanPixelCopy_0 copy_12 = OceanPixelCopyAt_0(_S951, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S910 + _S913.offsets_0[2U], dx_4, dy_4, _S911, _S912);
                            float4 _S952 = _S950[2U] * copy_12.slopes_0;
                            float tileDxz_11;
                            float4 _S953 = OceanTileSlopes_0(copy_12.displacement_2.xyz, float2(_S913.gradientsX_0[2U], _S913.gradientsZ_0[2U]), tileDxz_11);
                            float4 slopes_14 = slopes_3 + (_S952 + _S953);
                            float dxz_14 = dxz_3 + (_S950[2U] * copy_12.dxz_0 + tileDxz_11);
                            float _S954 = _S950[2U] * _S950[2U];
                            float3 covariance_14 = covariance_2 + _S954 * copy_12.covariance_0;
                            float4 slopesAcross_11 = slopesAcross_0 + _S950[2U] * copy_12.across_3;
                            if(_S914)
                            {
                                float2 at_23 = raggedTexels_0 / _S909[3U] + _S913.offsets_0[2U];
                                bool _S955 = 3U == _S710;
                                if(_S955)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S918, _S919);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S918, _S919).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S918, _S919).w, gSetGlobalTextures_gTextures_0[_S951].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S918, _S919).w);
                                }
                                float divergence_20 = blurred_0.x + blurred_0.y;
                                float _S956 = max(blurred_0.w - divergence_20 * divergence_20, 0.0f);
                                float _S957 = _S698[int(0)].whitecapThreshold_0;
                                float whitecap_11 = OceanWhitecaps_0(_S698[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S956);
                                if(_S955)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23 + _S917, _S918, _S919).xyz;
                                }
                                else
                                {
                                    float2 _S958 = at_23 + _S917;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S958, _S918, _S919).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S958, _S918, _S919).w);
                                }
                                float front_11 = whitecap_11 * (1.0f - OceanWhitecaps_0(_S957, OceanJacobian_0(beyond_1), _S956));
                                float4 plain_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4, dy_4);
                                float fresh_11 = plain_11.z;
                                float2 spread_12 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S670 * 2.0f, dy_4 + _S915 * 2.0f).xy;
                                float old_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S670 * 6.0f, dy_4 + _S915 * 6.0f).w;
                                float _S959 = plain_11.x - fresh_11;
                                float _S960 = 1.0f - _S708;
                                float wake_11 = fresh_11 + _S959 * _S960;
                                float dense_9 = dense_1 + _S954 * (1.0f - (1.0f - (front_11 + 0.69999998807907104f * (whitecap_11 - front_11))) * (1.0f - 0.69999998807907104f * saturate(_S698[int(0)].foamTrails_0) * wake_11));
                                float _S961 = spread_12.y;
                                float lace_9 = lace_1 + _S954 * saturate(0.30000001192092896f * wake_11 + _S960 * (_S961 + old_11));
                                float streaks_9 = streaks_1 + _S954 * saturate(_S708 * (_S959 + _S961 + old_11));
                                float newest_8 = newest_0 + _S954 * max(whitecap_11, fresh_11);
                                float _S962 = spread_12.x;
                                if(_S708 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S668 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S962;
                                }
                                float bubbles_9 = bubbles_1 + _S954 * max(whitecap_11 * whitecap_11, under_3 * under_3);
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
                _S693 = _S687 * (1.0f - dense_1);
                _S694 = _S688 * (1.0f - lace_1);
                _S695 = _S689 * (1.0f - streaks_1);
                _S696 = _S690 * (1.0f - newest_0);
                _S697 = _S691 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        break;
    }
    float2 _S963 = slopesAcross_0.xz;
    float2 _S964 = slopesAcross_0.yw;
    float3 covariance_15 = covariance_2 + float3(dot(_S963, _S963), dot(_S964, _S964), slopesAcross_0.x * slopesAcross_0.y + slopesAcross_0.z * slopesAcross_0.w) / 12.0f;
    OceanPixel_0 pixel_5;
    float _S965 = _S701.y;
    pixel_5.normal_22 = OceanSurfaceNormal_0(slopes_3, dxz_3, place_6, _S965);
    float4 lobe_0 = OceanLobe_0(covariance_15);
    pixel_5.roughness_8 = lobe_0.x;
    pixel_5.anisotropy_1 = lobe_0.y;
    pixel_5.along_4 = lobe_0.zw;
    pixel_5.foam_0 = OceanFoam_0(place_6, wind_2, 6.2831854820251465f / (_S698[int(0)].whitecapWaveNumber_0 * 8.8000001907348633f), OceanFoamGathered_0(1.0f - _S693, float3(4.0f * shorter_0.x, 16.0f * float2(shorter_0.y, _S698[int(0)].shorterDivergence_0))), saturate((1.0f - _S694) * _S698[int(0)].foamTrails_0), saturate((1.0f - _S695) * _S696 * _S698[int(0)].foamTrails_0), float2(_S698[int(0)].foamTrailBlur_0, _S698[int(0)].foamTrailCurl_0), max(length(_S666), length(_S667)), _S700.timeSteps_0, _S700.timeRest_0);
    pixel_5.bubbles_0 = 1.0f - _S697;
    pixel_5.up_0 = normalize(float3(place_6.x, _S965, place_6.y));
    pixel_5.wide_0 = sqrt(max(dot(_S666, _S666), dot(_S667, _S667)));
    return pixel_5;
}

float3 NoiseHash_0(int3 p_2)
{
    uint3 _S966 = uint3(p_2) * 1664525U + 1013904223U;
    uint3 v_6 = _S966;
    v_6[int(0)] = v_6[int(0)] + _S966.y * _S966.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    uint3 _S967 = v_6 ^ (v_6 >> 16U);
    v_6 = _S967;
    v_6[int(0)] = v_6[int(0)] + _S967.y * _S967.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    return float3(v_6 >> 8U) * 5.9604644775390625e-08f;
}

float SeabedValueNoise_0(float2 p_3, out float2 gradient_4)
{
    int2 _S968 = int2(floor(p_3));
    float2 f_2 = p_3 - float2(_S968);
    float2 u_1 = f_2 * f_2 * f_2 * (f_2 * (f_2 * 6.0f - 15.0f) + 10.0f);
    float a_3 = NoiseHash_0(int3(_S968, int(0))).x;
    float b_4 = NoiseHash_0(int3(_S968 + int2(int(1), int(0)), int(0))).x;
    float c_1 = NoiseHash_0(int3(_S968 + int2(int(0), int(1)), int(0))).x;
    float _S969 = b_4 - a_3;
    float _S970 = u_1.x;
    float _S971 = c_1 - a_3;
    float _S972 = u_1.y;
    float _S973 = a_3 - b_4 - c_1 + NoiseHash_0(int3(_S968 + int2(int(1), int(1)), int(0))).x;
    float _S974 = _S973 * _S970;
    float value_0 = a_3 + _S969 * _S970 + _S971 * _S972 + _S974 * _S972;
    gradient_4 = 2.0f * (30.0f * f_2 * f_2 * (f_2 * (f_2 - 2.0f) + 1.0f)) * float2(_S969 + _S973 * _S972, _S971 + _S974);
    return 2.0f * value_0 - 1.0f;
}

float3 SeabedNormal_0(float2 place_7)
{
    StructuredBuffer<OceanData_0 > _S975 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    OceanWaves_0 _S976 = _S975[int(0)].waves_0;
    float2 across_4;
    if((_S975[int(0)].waves_0.swell_0.z) > 0.0f)
    {
        across_4 = _S976.swell_0.xy;
    }
    else
    {
        across_4 = _S976.wind_0.xy;
    }
    float4 d_10 = FirstTexCoordDerivatives_0(place_7);
    float fade_1 = saturate(1.0f - max(length(d_10.xy), length(d_10.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) * 20.0f);
    float2 _S977 = (float2)0.0f;
    float2 slopes_15;
    if(fade_1 > 0.0f)
    {
        float2 bendGradient_0;
        float _S978 = SeabedValueNoise_0(place_7 / 0.30000001192092896f, bendGradient_0);
        slopes_15 = 0.0060000000521540642f * cos(62.831855773925781f * dot(place_7, across_4) + 2.0f * _S978) * fade_1 * (62.831855773925781f * across_4 + 6.6666665077209473f * bendGradient_0);
    }
    else
    {
        slopes_15 = _S977;
    }
    return OceanSurfaceNormal_0(float4(slopes_15, 0.0f, 0.0f), 0.0f, place_7, _S975[int(0)].surface_0.y);
}

float GroundPattern_0(float2 uv_5, float contrast_0, uint pattern_0)
{
    float4 d_11 = FirstTexCoordDerivatives_0(uv_5) * gPushConstants_0.metersPerUnit_0;
    float2 _S979 = uv_5 * gPushConstants_0.metersPerUnit_0;
    float2 width_2 = max(abs(d_11.xy), abs(d_11.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) + 9.9999997473787516e-05f;
    if(pattern_0 == 1U)
    {
        float along_5 = (_S979.y - 2.0f * abs(frac(_S979.x / 2.0f) - 0.5f)) * 0.75f;
        float across_5 = (width_2.x + width_2.y) * 0.75f;
        float _S980 = 0.5f * across_5;
        return 1.0f + contrast_0 * (abs(frac(along_5 - _S980) - 0.5f) - abs(frac(along_5 + _S980) - 0.5f)) / across_5;
    }
    float2 _S981 = 0.5f * width_2;
    float2 wave_0 = 2.0f * (abs(frac((_S979 - _S981) * 0.5f) - 0.5f) - abs(frac((_S979 + _S981) * 0.5f) - 0.5f)) / width_2;
    return 1.0f + contrast_0 * wave_0.x * wave_0.y;
}

float4 SampleView_0(TextureView_0 view_17, float2 uv_6)
{
    return gSetGlobalTextures_gTextures_0[view_17.textureId_1].SampleBias(gSetGlobalSamplers_gSamplers_0[view_17.samplerId_1], uv_6, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0);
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
    float _S982 = view_19.uTransform_0.x;
    float _S983 = view_19.vTransform_0.y;
    float _S984 = view_19.uTransform_0.y;
    float _S985 = view_19.vTransform_0.x;
    float det_0 = _S982 * _S983 - _S984 * _S985;
    float3 _S986;
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_2 = float(sign(det_0));
        float3 v_7 = normalize((alongV_0 * _S982 - alongU_0 * _S984) * s_2);
        _S986 = normalize((alongU_0 * _S983 - alongV_0 * _S985) * s_2);
        alongV_1 = v_7;
    }
    else
    {
        _S986 = alongU_0;
        alongV_1 = alongV_0;
    }
    return float3x3(_S986, alongV_1, normal_23);
}

struct SurfaceDerivatives_0
{
    float3 dp1_0;
    float3 dp2_0;
    float2 duv1_0;
    float2 duv2_0;
};

SurfaceDerivatives_0 SurfaceDerivativesAt_0(float3 position_21, TextureView_0 view_20, float4 texCoord01_5)
{
    float2 uv_7 = ViewTexCoord_0(view_20, texCoord01_5);
    SurfaceDerivatives_0 result_14;
    result_14.dp1_0 = ddx(position_21);
    result_14.dp2_0 = ddy(position_21);
    result_14.duv1_0 = ddx(uv_7);
    result_14.duv2_0 = ddy(uv_7);
    return result_14;
}

float3x3 CotangentFrame_0(float3 normal_24, float3 position_22, TextureView_0 view_21, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_12 = SurfaceDerivativesAt_0(position_22, view_21, texCoord01_6);
    float3 dp2perp_0 = cross(d_12.dp2_0, normal_24);
    float3 dp1perp_0 = cross(normal_24, d_12.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_12.duv1_0.x + dp1perp_0 * d_12.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_12.duv1_0.y + dp1perp_0 * d_12.duv2_0.y;
    float handedness_1;
    if((dot(cross(d_12.dp1_0, d_12.dp2_0), normal_24)) < 0.0f)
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

float3 NormalFromMap_0(uint viewId_2, float scale_5, float3 normal_25, float4 tangent_2, float3 position_23, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);
    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {
        xy_0[int(1)] = - xy_0.y;
    }
    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_5, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S987 = tangent_2.xyz;
    float3 alongU_1 = _S987 - normal_25 * dot(normal_25, _S987);
    float _S988 = tangent_2.w;
    bool _S989;
    if((abs(_S988)) > 0.5f)
    {
        _S989 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S987, _S987));
    }
    else
    {
        _S989 = false;
    }
    if(_S989)
    {
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_25, normalize(alongU_1), _S988, normalView_1)));
    }
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_25, position_23, normalView_1, texCoord01_7)));
}

float3 DebugIndexColor_0(uint index_8)
{
    uint hash_7 = index_8 * 747796405U + 2891336453U;
    uint hash_8 = ((hash_7 >> ((hash_7 >> 28U) + 4U)) ^ hash_7) * 277803737U;
    uint hash_9 = (hash_8 >> 22U) ^ hash_8;
    float3 color_9 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_9 & 255U), float((hash_9 >> 8U) & 255U), float((hash_9 >> 16U) & 255U)) / 255.0f);
    return color_9 * color_9;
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

float LightWaterDepth_0(uint _S990, int _S991, float3 _S992)
{
    bool _S993;
    if(gLightWaterKnown_0)
    {
        _S993 = all(_S992 == gLightWaterAt_0);
    }
    else
    {
        _S993 = false;
    }
    if(_S993)
    {
        return gLightWaterDepth_0;
    }
    return OceanDepthAt_0(_S990, _S991, _S992, false);
}

float SurroundingIor_0(float3 position_24)
{
    if(Skipped_0(4096U))
    {
        return 1.0f;
    }
    uint _S994 = gPushConstants_0.frameIndex_0;
    bool _S995;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
    {
        _S995 = (LightWaterDepth_0(_S994, int(0), position_24)) > 0.0f;
    }
    else
    {
        _S995 = false;
    }
    float _S996;
    if(_S995)
    {
        _S996 = 1.3400000333786011f;
    }
    else
    {
        _S996 = 1.0f;
    }
    return _S996;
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

float3x3 SurfaceFrame_0(float3 normal_27, float4 tangent_3, float3 position_25, float4 texCoord01_8, TextureView_0 view_22, float faceSign_1)
{
    float3 _S997 = tangent_3.xyz;
    float3 alongU_2 = _S997 - normal_27 * dot(normal_27, _S997);
    float _S998 = tangent_3.w;
    bool _S999;
    if((abs(_S998)) > 0.5f)
    {
        _S999 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S997, _S997));
    }
    else
    {
        _S999 = false;
    }
    if(_S999)
    {
        float3x3 frame_2 = TangentFrame_0(normal_27, normalize(alongU_2), _S998, view_22);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_27);
    }
    return CotangentFrame_0(faceSign_1 * normal_27, position_25, view_22, texCoord01_8);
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
    float3 _S1000 = xyz_0 / 1.06850002623559703e-07f;
    xyz_0 = _S1000;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S1000), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S1000), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S1000));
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
    float3 _S1001 = (float3)0.0f;
    float3 _S1002 = (float3)0.99989998340606689f;
    float3 baseIor_0 = Fresnel0ToIor_0(clamp(baseF0_0, _S1001, _S1002));
    float3 r1_0 = IorToFresnel0_1(baseIor_0, ior_1);
    float3 r23_0 = r1_0 + (1.0f - r1_0) * pow(saturate(1.0f - cosTheta2_0), 5.0f);
    float _S1003 = 2.0f * ior_1 * thickness_0 * cosTheta2_0;
    float3 _S1004 = 3.1415927410125732f - phi12_0 + select(baseIor_0 < ior_1, (float3)3.1415927410125732f, _S1001);
    float3 r123_0 = clamp(r12_0 * r23_0, (float3)9.9999997473787516e-06f, _S1002);
    float3 _S1005 = sqrt(r123_0);
    float3 rs_0 = t121_0 * t121_0 * r23_0 / (1.0f - r123_0);
    float3 _S1006 = r12_0 + rs_0;
    float3 _S1007 = rs_0 - t121_0;
    uint m_0 = 1U;
    float3 cm_0 = _S1007;
    float3 result_15 = _S1006;
    for(;;)
    {
        if(m_0 <= 2U)
        {
        }
        else
        {
            break;
        }
        float3 cm_1 = cm_0 * _S1005;
        float _S1008 = float(m_0);
        float3 result_16 = result_15 + cm_1 * 2.0f * IridescenceSensitivity_0(_S1008 * _S1003, _S1008 * _S1004);
        m_0 = m_0 + 1U;
        cm_0 = cm_1;
        result_15 = result_16;
    }
    return max(result_15, _S1001);
}

float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{
    float3 _S1009;
    if(attenuationDistance_0 > 0.0f)
    {
        _S1009 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));
    }
    else
    {
        _S1009 = (float3)1.0f;
    }
    return _S1009;
}

float3 ScatterPosition_0(uint _S1010, uint _S1011, float2 _S1012, float _S1013)
{
    float4 position_26 = mul(gSetView_gViewData_0[_S1010][_S1011].inverseViewProjection_1, float4((_S1012 + 0.5f - gSetView_gViewData_0[_S1010][_S1011].viewport_0.xy) / gSetView_gViewData_0[_S1010][_S1011].viewport_0.zw * 2.0f - 1.0f, _S1013, 1.0f));
    return position_26.xyz / position_26.w;
}

float ScatterThickness_0(float2 pixel_6, uint viewId_3, float3 position_27)
{
    float depth_7 = gSetGlobalTextures_gTextures_0[8U].Load(int3(int2(pixel_6), int(0))).x;
    if(depth_7 <= 0.0f)
    {
        return -1.0f;
    }
    return distance(position_27, ScatterPosition_0(gPushConstants_0.frameIndex_0, viewId_3, floor(pixel_6), depth_7));
}

float SheenAlbedo_0(float cosine_2, float roughness_10)
{
    float2 at_24 = saturate(float2(cosine_2, roughness_10)) * 11.0f;
    uint2 _S1014 = min(uint2(at_24), uint2(10U, 10U));
    float2 t_4 = at_24 - float2(_S1014);
    uint _S1015 = _S1014.y;
    uint _S1016 = _S1014.x;
    uint _S1017 = _S1015 * 12U + _S1016;
    float _S1018 = t_4.x;
    uint _S1019 = (_S1015 + 1U) * 12U + _S1016;
    return lerp(lerp(kSheenAlbedo_0[_S1017], kSheenAlbedo_0[_S1017 + 1U], _S1018), lerp(kSheenAlbedo_0[_S1019], kSheenAlbedo_0[_S1019 + 1U], _S1018), t_4.y);
}

bool ClusterLights_0(float3 position_28, out uint first_6, out uint count_4)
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
    float4 clip_15 = mul(gSetView_gViewData_0[frameIndex_5][viewId_4].viewProjection_1, float4(position_28, 1.0f));
    float2 tiles_1 = float2(16.0f, 9.0f);
    uint2 _S1020 = uint2(clamp(floor((clip_15.xy / clip_15.w * 0.5f + 0.5f) * tiles_1), (float2)0.0f, tiles_1 - 1.0f));
    uint2 range_1 = gSetModelInstances_gClusters_0[frameIndex_5].Load(viewId_4 * 3456U + (uint(clamp(floor(log2(1.0f + max(dot(cluster_0.depthPlane_0.xyz, position_28) + cluster_0.depthPlane_0.w, 0.0f) * cluster_0.depthInverseUnit_0) * cluster_0.depthScale_0), 0.0f, 23.0f)) * 9U + _S1020.y) * 16U + _S1020.x);
    first_6 = range_1.x;
    count_4 = range_1.y;
    return true;
}

float LightFalloff_0(LightData_0 light_9, float3 position_29, out float3 toLight_5)
{
    float attenuation_2;
    if((light_9.type_0) == 0U)
    {
        toLight_5 = - light_9.direction_0.xyz;
        attenuation_2 = 1.0f;
    }
    else
    {
        float3 offset_6 = light_9.positionRange_0.xyz - position_29;
        float _S1021 = max(dot(offset_6, offset_6), 9.99999993922529029e-09f);
        toLight_5 = offset_6 * rsqrt(_S1021);
        float attenuation_3 = 1.0f / max(_S1021 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S1022 = light_9.positionRange_0.w;
        if(_S1022 > 0.0f)
        {
            float ratio_1 = sqrt(_S1021) / _S1022;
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
        attenuation_2 = attenuation_2 * LightFog_0(light_9, position_29, toLight_5) * LightClouds_0(light_9, position_29, toLight_5);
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

float OceanLightLevelHeld_0(uint _S1023, int _S1024, uint _S1025, uint _S1026, float2 _S1027, float _S1028, out float2 _S1029)
{
    StructuredBuffer<OceanData_0 > _S1030 = gSetModelInstances_gOceanData_0[_S1023];
    float size_7 = float(_S1030[_S1024].lightSize_0);
    uint entry_0 = _S1025 * 2U + _S1026;
    float4 shape_1 = _S1030[_S1024].lightLevels_0[entry_0];
    float2 shear_0;
    if(_S1025 == 0U)
    {
        shear_0 = _S1030[_S1024].lightShear_0.xy;
    }
    else
    {
        shear_0 = _S1030[_S1024].lightShear_0.zw;
    }
    _S1029 = (_S1027 + shear_0 * _S1028 - shape_1.xy) / shape_1.z;
    float _S1031 = shape_1.w;
    if(!(_S1028 < _S1031))
    {
        return 0.0f;
    }
    float held_1 = saturate(min(min(_S1029.x, _S1029.y), size_7 - max(_S1029.x, _S1029.y)) / 8.0f);
    bool _S1032;
    if((_S1026 + 1U) < (_S1030[_S1024].lightLevelCount_0))
    {
        _S1032 = _S1031 < (_S1030[_S1024].lightLevels_0[entry_0 + 1U].w);
    }
    else
    {
        _S1032 = false;
    }
    float held_2;
    if(_S1032)
    {
        held_2 = held_1 * saturate((_S1031 - _S1028) / (_S1031 - OceanLightDepth_0(shape_1, float(_S1030[_S1024].lightSliceCount_0 - 2U), _S1030[_S1024].lightSliceCount_0)));
    }
    else
    {
        held_2 = held_1;
    }
    return held_2;
}

float OceanLightHeld_0(uint _S1033, int _S1034, uint _S1035, uint _S1036, float2 _S1037, float _S1038)
{
    StructuredBuffer<OceanData_0 > _S1039 = gSetModelInstances_gOceanData_0[_S1033];
    if(_S1035 != (_S1039[_S1034].light_0))
    {
        return 0.0f;
    }
    float2 at_25;
    uint _S1040 = _S1039[_S1034].lightLevelCount_0;
    float held_3;
    if(0U < (_S1039[_S1034].lightLevelCount_0))
    {
        held_3 = max(0.0f, OceanLightLevelHeld_0(_S1033, _S1034, _S1036, 0U, _S1037, _S1038, at_25));
    }
    else
    {
        held_3 = 0.0f;
    }
    float2 at_26;
    if(1U < _S1040)
    {
        held_3 = max(held_3, OceanLightLevelHeld_0(_S1033, _S1034, _S1036, 1U, _S1037, _S1038, at_26));
    }
    return held_3;
}

float LightWaterHeld_0(uint lightIndex_0, LightData_0 light_10, float3 position_30)
{
    bool _S1041;
    if(Skipped_0(4096U))
    {
        _S1041 = true;
    }
    else
    {
        _S1041 = (light_10.type_0) != 0U;
    }
    if(_S1041)
    {
        return 0.0f;
    }
    uint _S1042 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {
        return 0.0f;
    }
    float _S1043 = LightWaterDepth_0(_S1042, int(0), position_30);
    float _S1044;
    if(_S1043 > 0.0f)
    {
        _S1044 = OceanLightHeld_0(_S1042, int(0), lightIndex_0, 0U, position_30.xz * gPushConstants_0.metersPerUnit_0, _S1043);
    }
    else
    {
        _S1044 = 0.0f;
    }
    return _S1044;
}

int TracedShadowSlot_0(uint lightIndex_1)
{
    ShadowTraceData_0 _S1045 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
    int _S1046;
    if((_S1045.lights_0.x) == lightIndex_1)
    {
        _S1046 = int(0);
    }
    else
    {
        if((_S1045.lights_0.y) == lightIndex_1)
        {
            _S1046 = int(1);
        }
        else
        {
            if((_S1045.lights_0.z) == lightIndex_1)
            {
                _S1046 = int(2);
            }
            else
            {
                if((_S1045.lights_0.w) == lightIndex_1)
                {
                    _S1046 = int(3);
                }
                else
                {
                    _S1046 = int(-1);
                }
            }
        }
    }
    return _S1046;
}

struct ShadowMapPlace_0
{
    ShadowData_0 view_23;
    float2 uv_8;
    float depth_8;
};

uint PlaceInShadowMap_0(uint lightIndex_2, LightData_0 light_11, float3 position_31, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_8)
{
    float4x4 _S1047 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1048 = (float4)0.0f;
    ShadowData_0 _S1049 = { _S1047, _S1047, _S1048, _S1048, (uint4)0U };
    float2 _S1050 = (float2)0.0f;
    place_8.view_23 = _S1049;
    place_8.uv_8 = _S1050;
    place_8.depth_8 = 0.0f;
    uint frameIndex_6 = gPushConstants_0.frameIndex_0;
    uint first_7 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_2);
    if(first_7 == 4294967295U)
    {
        return 1U;
    }
    bool _S1051;
    uint viewIndex_0;
    if((light_11.type_0) == 1U)
    {
        float3 d_13 = position_31 - light_11.positionRange_0.xyz;
        float3 a_4 = abs(d_13);
        float _S1052 = a_4.x;
        float _S1053 = a_4.y;
        if(_S1052 >= _S1053)
        {
            _S1051 = _S1052 >= (a_4.z);
        }
        else
        {
            _S1051 = false;
        }
        if(_S1051)
        {
            if((d_13.x) >= 0.0f)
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
            if(_S1053 >= (a_4.z))
            {
                if((d_13.y) >= 0.0f)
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
                if((d_13.z) >= 0.0f)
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
    float2 _S1054 = 1.0f / atlasSize_0;
    uint _S1055;
    if((light_11.type_0) == 0U)
    {
        _S1055 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    }
    else
    {
        _S1055 = 1U;
    }
    uint cascade_4 = 0U;
    for(;;)
    {
        if(cascade_4 < _S1055)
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
            texelSize_1 = texelSize_0 * length(position_31 - light_11.positionRange_0.xyz);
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
        float _S1056 = min(abs(nDotL_1), 1.0f);
        float4 clip_16 = mul(shadow_2.viewProjection_0, float4(position_31 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S1056 * _S1056))), 1.0f));
        float _S1057 = clip_16.w;
        if(_S1057 <= 0.0f)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float3 ndc_1 = clip_16.xyz / _S1057;
        float2 local_1 = ndc_1.xy * 0.5f + 0.5f;
        float2 _S1058 = shadow_2.atlasRect_0.zw;
        float2 margin_0 = 2.5f * _S1054 / _S1058;
        if(any(local_1 < margin_0))
        {
            _S1051 = true;
        }
        else
        {
            _S1051 = any(local_1 > (1.0f - margin_0));
        }
        bool _S1059;
        if(_S1051)
        {
            _S1059 = true;
        }
        else
        {
            _S1059 = (ndc_1.z) < 0.0f;
        }
        if(_S1059)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float _S1060 = ndc_1.z;
        if(_S1060 > 1.0f)
        {
            return 2U;
        }
        place_8.view_23 = shadow_2;
        place_8.uv_8 = shadow_2.atlasRect_0.xy + local_1 * _S1058;
        place_8.depth_8 = _S1060;
        return 0U;
    }
    return 1U;
}

float ShadowTexelSize_0(ShadowData_0 view_24, float toLightDistance_0)
{
    float _S1061 = view_24.params_0.x;
    float _S1062;
    if((view_24.params_0.y) > 0.0f)
    {
        _S1062 = toLightDistance_0;
    }
    else
    {
        _S1062 = 1.0f;
    }
    return _S1061 * _S1062;
}

float ShadowViewDistance_0(ShadowData_0 view_25, float depth_9)
{
    float n_4 = view_25.params_0.z;
    float f_3 = view_25.params_0.w;
    float _S1063;
    if((view_25.params_0.y) > 0.0f)
    {
        _S1063 = n_4 * f_3 / max(n_4 + depth_9 * (f_3 - n_4), 9.999999960041972e-13f);
    }
    else
    {
        _S1063 = f_3 - depth_9 * (f_3 - n_4);
    }
    return _S1063;
}

float ShadowPenumbraHalfWidth_0(LightData_0 light_12, float d_14, float s_3)
{
    float _S1064;
    if((light_12.type_0) == 0U)
    {
        _S1064 = d_14 * tan(light_12.size_0);
    }
    else
    {
        _S1064 = light_12.size_0 * d_14 / max(s_3 - d_14, 0.0010000000474974513f);
    }
    return _S1064;
}

float ShadowMapFilter_0(float2 uv_9, float depth_10)
{
    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S1065 = 1.0f / atlasSize_1;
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
            float2 st_0 = (uv_9 + float2(float(x_5), float(y_2)) * _S1065) * atlasSize_1 - 0.5f;
            float2 base_0 = floor(st_0);
            float2 f_4 = st_0 - base_0;
            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_0 + 1.0f) * _S1065);
            float4 visible_0 = select(stored_0 <= depth_10, (float4)1.0f, (float4)0.0f);
            float _S1066 = f_4.x;
            float lit_6 = lit_5 + lerp(lerp(visible_0.w, visible_0.z, _S1066), lerp(visible_0.x, visible_0.y, _S1066), f_4.y);
            x_5 = x_5 + int(1);
            lit_5 = lit_6;
        }
        y_2 = y_2 + int(1);
    }
    return lit_5 / 9.0f;
}

void ShadowBasis_0(float3 n_5, out float3 t_5, out float3 b_5)
{
    float _S1067 = n_5.z;
    float s_4;
    if(_S1067 >= 0.0f)
    {
        s_4 = 1.0f;
    }
    else
    {
        s_4 = -1.0f;
    }
    float a_5 = -1.0f / (s_4 + _S1067);
    float _S1068 = n_5.x;
    float _S1069 = n_5.y;
    float c_2 = _S1068 * _S1069 * a_5;
    t_5 = float3(1.0f + s_4 * _S1068 * _S1068 * a_5, s_4 * c_2, - s_4 * _S1068);
    b_5 = float3(c_2, s_4 + _S1069 * _S1069 * a_5, - _S1069);
    return;
}

float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_9, float3 position_32, float3 normal_28, float texelSize_2)
{
    float3 t_6;
    float3 b_6;
    ShadowBasis_0(normal_28, t_6, b_6);
    float3  _S1070[int(3)] = { position_32, position_32 + t_6 * texelSize_2, position_32 + b_6 * texelSize_2 };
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
        float4 clip_17 = mul(place_9.view_23.viewProjection_0, float4(_S1070[i_0], 1.0f));
        float3 ndc_2 = clip_17.xyz / max(clip_17.w, 9.99999997475242708e-07f);
        projected_0[i_0] = float3(place_9.view_23.atlasRect_0.xy + (ndc_2.xy * 0.5f + 0.5f) * place_9.view_23.atlasRect_0.zw, ndc_2.z);
        i_0 = i_0 + 1U;
    }
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S1071 = du_0.x;
    float _S1072 = dv_0.y;
    float _S1073 = du_0.y;
    float _S1074 = dv_0.x;
    float determinant_0 = _S1071 * _S1072 - _S1073 * _S1074;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {
        return (float2)0.0f;
    }
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S1072 - dzV_0 * _S1073, dzV_0 * _S1071 - dzU_0 * _S1074) / determinant_0;
}

float InterleavedGradientNoise_0(float2 pixel_7)
{
    return frac(52.982917785644531f * frac(dot(pixel_7, float2(0.067110560834407806f, 0.0058371499180793762f))));
}

float ShadowMapSoft_0(ShadowMapPlace_0 place_10, LightData_0 light_13, float3 position_33, float3 geometryNormal_2)
{
    float toLightDistance_1;
    if((light_13.type_0) == 0U)
    {
        toLightDistance_1 = 1.0e+09f;
    }
    else
    {
        toLightDistance_1 = length(light_13.positionRange_0.xyz - position_33);
    }
    float texelSize_3 = ShadowTexelSize_0(place_10.view_23, toLightDistance_1);
    float widest_0 = ShadowPenumbraHalfWidth_0(light_13, max(ShadowViewDistance_0(place_10.view_23, place_10.depth_8) - place_10.view_23.params_0.z, 0.0f), toLightDistance_1) / texelSize_3;
    bool _S1075;
    if((light_13.size_0) <= 0.0f)
    {
        _S1075 = true;
    }
    else
    {
        _S1075 = widest_0 < 1.5f;
    }
    if(_S1075)
    {
        float _S1076 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1076;
    }
    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_1 = 1.0f / atlasSize_2;
    float2 _S1077 = place_10.view_23.atlasRect_0.xy;
    float2 _S1078 = _S1077 + texel_1;
    float2 _S1079 = _S1077 + place_10.view_23.atlasRect_0.zw - texel_1;
    float2 gradient_5 = ShadowReceiverGradient_0(place_10, position_33, geometryNormal_2, texelSize_3);
    float _S1080 = abs(dot(abs(gradient_5), texel_1)) * 2.0f + 9.9999997473787516e-06f;
    float _S1081 = InterleavedGradientNoise_0(float2(gFragmentPixel_0)) * 6.2831854820251465f;
    float _S1082 = min(widest_0, 16.0f);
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
        float _S1083 = float(tapIt_1);
        float angle_3 = _S1083 * 2.3999631404876709f;
        float2 uv_10 = clamp(place_10.uv_8 + _S1082 * sqrt((_S1083 + 0.5f) / 16.0f) * float2(cos(angle_3), sin(angle_3)) * texel_1, _S1078, _S1079);
        float stored_1 = gSetGlobalTextures_gTextures_0[11U].Load(int3(int2(uv_10 * atlasSize_2), int(0))).x;
        float plane_0 = place_10.depth_8 + dot(gradient_5, uv_10 - place_10.uv_8);
        if(stored_1 > (plane_0 + _S1080))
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
    float _S1084 = min(ShadowPenumbraHalfWidth_0(light_13, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S1084 < 1.5f)
    {
        float _S1085 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1085;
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
        float _S1086 = float(tapIt_1);
        float angle_4 = _S1086 * 2.3999631404876709f + _S1081;
        float2 st_1 = clamp(place_10.uv_8 + _S1084 * sqrt((_S1086 + 0.5f) / 16.0f) * float2(cos(angle_4), sin(angle_4)) * texel_1, _S1078, _S1079) * atlasSize_2 - 0.5f;
        float2 base_1 = floor(st_1);
        float2 f_5 = st_1 - base_1;
        float2 corner_4 = (base_1 + 0.5f) * texel_1 - place_10.uv_8;
        float4 plane_1 = place_10.depth_8 + float4(dot(gradient_5, corner_4 + float2(0.0f, texel_1.y)), dot(gradient_5, corner_4 + texel_1), dot(gradient_5, corner_4 + float2(texel_1.x, 0.0f)), dot(gradient_5, corner_4));
        float4 stored_2 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_1 + 1.0f) * texel_1);
        float4 visible_1 = select(stored_2 <= (plane_1 + _S1080), (float4)1.0f, (float4)0.0f);
        float _S1087 = f_5.x;
        float lit_8 = lit_7 + lerp(lerp(visible_1.w, visible_1.z, _S1087), lerp(visible_1.x, visible_1.y, _S1087), f_5.y);
        tapIt_1 = tapIt_1 + 1U;
        lit_7 = lit_8;
    }
    return lit_7 / 16.0f;
}

float3 ShadowTransmittance_0(ShadowMapPlace_0 place_11, bool receives_0)
{
    float2 size_8;
    gSetGlobalTextures_gTextures_0[81U].GetDimensions(size_8[int(0)], size_8[int(1)]);
    bool _S1088 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S1089 = place_11.view_23.atlasRect_0.xy;
    float2 _S1090 = _S1089 * size_8;
    float2 _S1091 = (_S1089 + place_11.view_23.atlasRect_0.zw) * size_8 - 1.0f;
    float2 st_2 = place_11.uv_8 * size_8 - 0.5f;
    float2 base_2 = floor(st_2);
    float2 f_6 = st_2 - base_2;
    float2 inverse_1 = 1.0f - f_6;
    float2 _S1092 = 3.0f * f_6;
    float2 _S1093 = _S1092 * f_6;
    float2 _S1094 = _S1093 * f_6;
    float2  _S1095[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_6 * f_6 + _S1094) / 6.0f, (1.0f + _S1092 + _S1093 - _S1094) / 6.0f, f_6 * f_6 * f_6 / 6.0f };
    float3 _S1096 = (float3)0.0f;
    int y_3 = int(0);
    float3 through_1 = _S1096;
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
            float4 texel_2 = gSetGlobalTextures_gTextures_0[81U].Load(int3(int2(clamp(base_2 + float2(float(x_6 - int(1)), float(y_3 - int(1))), _S1090, _S1091)), int(0)));
            bool behind_3 = (place_11.depth_8) < (texel_2.w);
            float3 value_2;
            if(_S1088)
            {
                float _S1097;
                if(behind_3)
                {
                    _S1097 = 0.0f;
                }
                else
                {
                    _S1097 = 1.0f;
                }
                if(receives_0)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = _S1096;
                }
                value_2 = _S1097 + value_2;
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
            float3 through_2 = through_1 + _S1095[x_6].x * _S1095[y_3].y * value_2;
            x_6 = x_6 + int(1);
            through_1 = through_2;
        }
        y_3 = y_3 + int(1);
    }
    return through_1;
}

float3 ShadowFactor_0(uint lightIndex_3, LightData_0 light_14, float3 position_34, float3 geometryNormal_3, float3 toLight_7)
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
    bool _S1098 = slot_0 >= int(0);
    float shadow_3;
    if(_S1098)
    {
        shadow_3 = gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];
    }
    else
    {
        shadow_3 = 1.0f;
    }
    bool _S1099;
    if(_S1098)
    {
        if(!transmittance_0)
        {
            _S1099 = true;
        }
        else
        {
            _S1099 = shadow_3 <= 0.0f;
        }
    }
    else
    {
        _S1099 = false;
    }
    if(_S1099)
    {
        return (float3)shadow_3;
    }
    ShadowMapPlace_0 place_12;
    uint _S1100 = PlaceInShadowMap_0(lightIndex_3, light_14, position_34, geometryNormal_3, toLight_7, place_12);
    if(_S1100 != 0U)
    {
        return (float3)shadow_3;
    }
    if(slot_0 < int(0))
    {
        float _S1101 = ShadowMapSoft_0(place_12, light_14, position_34, geometryNormal_3);
        shadow_3 = _S1101;
    }
    if(transmittance_0)
    {
        _S1099 = shadow_3 > 0.0f;
    }
    else
    {
        _S1099 = false;
    }
    float3 _S1102;
    if(_S1099)
    {
        _S1102 = shadow_3 * ShadowTransmittance_0(place_12, !gShadingTransmissive_0);
    }
    else
    {
        _S1102 = (float3)shadow_3;
    }
    return _S1102;
}

float OceanFresnelIn_0(float cosine_3)
{
    float sine_1 = sqrt(max(1.0f - cosine_3 * cosine_3, 0.0f)) / 1.3400000333786011f;
    float cosineOut_0 = sqrt(1.0f - sine_1 * sine_1);
    float _S1103 = 1.3400000333786011f * cosineOut_0;
    float s_5 = (cosine_3 - _S1103) / (cosine_3 + _S1103);
    float _S1104 = 1.3400000333786011f * cosine_3;
    float p_4 = (cosineOut_0 - _S1104) / (cosineOut_0 + _S1104);
    return 0.5f * (s_5 * s_5 + p_4 * p_4);
}

float OceanLightMean_0(float cosine_4)
{
    return cosine_4 * (1.0f - OceanFresnelIn_0(cosine_4));
}

float3 OceanSeenOptics_0(float3 optics_0)
{
    float _S1105 = optics_0.x;
    float scattering_1 = _S1105 * optics_0.y;
    float _S1106 = optics_0.z;
    float cone_2 = 0.54553759098052979f * scattering_1 * (1.0f - _S1106);
    float _S1107 = _S1105 - cone_2;
    float _S1108 = scattering_1 - cone_2;
    return float3(_S1107, _S1108 / _S1107, scattering_1 * _S1106 / max(_S1108, 9.999999960041972e-13f));
}

float3 OceanWaterLeft_0(uint _S1109, int _S1110, float _S1111)
{
    StructuredBuffer<OceanData_0 > _S1112 = gSetModelInstances_gOceanData_0[_S1109];
    float3 _S1113 = (float3)0.0f;
    uint it_0 = 0U;
    float3 left_3 = _S1113;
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
        float3 left_4 = left_3 + _S1112[_S1110].waterRgb_0[it_0].xyz * exp(- OceanSeenOptics_0(_S1112[_S1110].waterOptics_0[it_0].xyz).x * _S1111);
        it_0 = it_0 + 1U;
        left_3 = left_4;
    }
    return max(left_3, _S1113);
}

uint OceanLightImageWidth_0(uint _S1114, int _S1115)
{
    return gSetModelInstances_gOceanData_0[_S1114][_S1115].lightSize_0 * 4U;
}

uint OceanLightImageHeight_0(uint _S1116, int _S1117)
{
    return gSetModelInstances_gOceanData_0[_S1116][_S1117].lightSize_0 * (gSetModelInstances_gOceanData_0[_S1116][_S1117].lightSliceCount_0 / 4U) * gSetModelInstances_gOceanData_0[_S1116][_S1117].lightLevelCount_0 * gSetModelInstances_gOceanData_0[_S1116][_S1117].lightSideCount_0;
}

float2 OceanLightLevelAt_0(uint _S1118, int _S1119, uint _S1120, uint _S1121, float2 _S1122, float _S1123)
{
    float size_9 = float(gSetModelInstances_gOceanData_0[_S1118][_S1119].lightSize_0);
    float _S1124 = gSetModelInstances_gOceanData_0[_S1118][_S1119].lightLevels_0[_S1120 * 2U + _S1121].z;
    float slice_1 = float(gSetModelInstances_gOceanData_0[_S1118][_S1119].lightSliceCount_0 - 1U) * sqrt(saturate((_S1123 - _S1124) / (gSetModelInstances_gOceanData_0[_S1118][_S1119].lightLevels_0[_S1120 * 2U + _S1121].w - _S1124)));
    uint _S1125 = min(uint(slice_1), gSetModelInstances_gOceanData_0[_S1118][_S1119].lightSliceCount_0 - 2U);
    float2 _S1126 = clamp(_S1122, (float2)0.5f, (float2)(size_9 - 0.5f));
    float2 _S1127 = float2(float(OceanLightImageWidth_0(_S1118, _S1119)), float(OceanLightImageHeight_0(_S1118, _S1119)));
    uint _S1128 = (_S1120 * gSetModelInstances_gOceanData_0[_S1118][_S1119].lightLevelCount_0 + _S1121) * gSetModelInstances_gOceanData_0[_S1118][_S1119].lightSliceCount_0 + _S1125;
    float2  focusings_0[int(2)];
    focusings_0[0U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(_S1128 % 4U, _S1128 / 4U)) * size_9 + _S1126) / _S1127, 0.0f).xy;
    uint instance_6 = _S1128 + 1U;
    focusings_0[1U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(instance_6 % 4U, instance_6 / 4U)) * size_9 + _S1126) / _S1127, 0.0f).xy;
    float2 focusing_0 = lerp(focusings_0[int(0)], focusings_0[int(1)], (float2)saturate(slice_1 - float(_S1125)));
    float _S1129 = focusing_0.y;
    return float2(lerp(_S1129, focusing_0.x, saturate(_S1123 / _S1124)), _S1129);
}

float OceanLightFocusing_0(uint _S1130, int _S1131, uint _S1132, uint _S1133, float2 _S1134, float _S1135, float2 _S1136, out float _S1137, out float _S1138)
{
    StructuredBuffer<OceanData_0 > _S1139 = gSetModelInstances_gOceanData_0[_S1130];
    _S1137 = 1.0f;
    _S1138 = 0.0f;
    if(_S1132 != (_S1139[_S1131].light_0))
    {
        return 1.0f;
    }
    float  helds_0[int(2)];
    float2  ats_0[int(2)];
    helds_0[0U] = 0.0f;
    float2 _S1140 = (float2)0.0f;
    ats_0[0U] = _S1140;
    uint _S1141 = _S1139[_S1131].lightLevelCount_0;
    if(0U < (_S1139[_S1131].lightLevelCount_0))
    {
        float _S1142 = OceanLightLevelHeld_0(_S1130, _S1131, _S1133, 0U, _S1134, _S1135, ats_0[0U]);
        helds_0[0U] = _S1142;
        ats_0[0U] = ats_0[0U] + _S1136 * 1.5f;
    }
    helds_0[1U] = 0.0f;
    ats_0[1U] = _S1140;
    if(1U < _S1141)
    {
        float _S1143 = OceanLightLevelHeld_0(_S1130, _S1131, _S1133, 1U, _S1134, _S1135, ats_0[1U]);
        helds_0[1U] = _S1143;
        ats_0[1U] = ats_0[1U] + _S1136 * 1.5f;
    }
    float2 _S1144 = (float2)1.0f;
    bool _S1145;
    if((helds_0[1U]) > 0.0f)
    {
        _S1145 = !((helds_0[0U]) >= 1.0f);
    }
    else
    {
        _S1145 = false;
    }
    float2 light_15;
    if(_S1145)
    {
        float2 _S1146 = lerp(_S1144, OceanLightLevelAt_0(_S1130, _S1131, _S1133, 1U, ats_0[1U], _S1135), (float2)helds_0[1U]);
        _S1137 = _S1137 * (1.0f - helds_0[1U]);
        light_15 = _S1146;
    }
    else
    {
        light_15 = _S1144;
    }
    if((helds_0[0U]) > 0.0f)
    {
        float2 _S1147 = lerp(light_15, OceanLightLevelAt_0(_S1130, _S1131, _S1133, 0U, ats_0[0U], _S1135), (float2)helds_0[0U]);
        _S1137 = _S1137 * (1.0f - helds_0[0U]);
        light_15 = _S1147;
    }
    float _S1148 = light_15.x;
    _S1138 = _S1148 - light_15.y;
    return _S1148;
}

float3 LightWater_0(uint lightIndex_4, LightData_0 light_16, float3 position_35, float3 geometryNormal_4, inout float3 toLight_8, float3 shadow_4, out float3 unfocused_0, out float swing_0)
{
    unfocused_0 = (float3)0.0f;
    swing_0 = 0.0f;
    if(Skipped_0(4096U))
    {
        return shadow_4;
    }
    uint _S1149 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1150 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1150[int(0)].present_0) == 0U)
    {
        return shadow_4;
    }
    float metersPerUnit_3 = gPushConstants_0.metersPerUnit_0;
    float _S1151 = LightWaterDepth_0(_S1149, int(0), position_35);
    if((light_16.type_0) == 0U)
    {
        if(!(_S1151 > 0.0f))
        {
            return shadow_4;
        }
        float cosine_5 = saturate(toLight_8.y);
        float2 across_6 = toLight_8.xz / 1.3400000333786011f;
        float bent_0 = sqrt(max(1.0f - dot(across_6, across_6), 9.99999997475242708e-07f));
        toLight_8 = float3(across_6.x, bent_0, across_6.y);
        float3 through_3 = OceanLightMean_0(cosine_5) / bent_0 * OceanWaterLeft_0(_S1149, int(0), _S1151 / bent_0);
        if(lightIndex_4 != (_S1150[int(0)].light_0))
        {
            return through_3 * shadow_4;
        }
        float rest_0;
        float _S1152 = OceanLightFocusing_0(_S1149, int(0), lightIndex_4, 0U, position_35.xz * metersPerUnit_3, _S1151, geometryNormal_4.xz, rest_0, swing_0);
        unfocused_0 = through_3;
        return through_3 * (_S1152 + (shadow_4 - 1.0f) * rest_0);
    }
    float lightDepth_0 = (_S1150[int(0)].surface_0.x - light_16.positionRange_0.y) * metersPerUnit_3;
    bool _S1153 = _S1151 > 0.0f;
    bool _S1154;
    if(!_S1153)
    {
        _S1154 = !(lightDepth_0 > 0.0f);
    }
    else
    {
        _S1154 = false;
    }
    if(_S1154)
    {
        return shadow_4;
    }
    float meters_0 = distance(light_16.positionRange_0.xyz, position_35) * metersPerUnit_3;
    if(_S1153)
    {
        _S1154 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1154 = false;
    }
    float under_4;
    if(_S1154)
    {
        under_4 = 1.0f;
    }
    else
    {
        under_4 = max(_S1151, lightDepth_0) / max(abs(_S1151 - lightDepth_0), 9.99999997475242708e-07f);
    }
    float3 _S1155 = OceanWaterLeft_0(_S1149, int(0), meters_0 * under_4);
    if(_S1153)
    {
        _S1154 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1154 = false;
    }
    float3 _S1156;
    if(_S1154)
    {
        _S1156 = _S1155;
    }
    else
    {
        _S1156 = (1.0f - OceanFresnelIn_0(abs(toLight_8.y))) * _S1155;
    }
    return _S1156 * shadow_4;
}

float3 LightAttenuationWater_0(uint lightIndex_5, LightData_0 light_17, float3 position_36, float3 geometryNormal_5, out float3 toLight_9, out float3 unfocused_1, out float swing_1)
{
    float3 _S1157 = (float3)0.0f;
    unfocused_1 = _S1157;
    swing_1 = 0.0f;
    float falloff_0 = LightFalloff_0(light_17, position_36, toLight_9);
    if(falloff_0 <= 0.0f)
    {
        return _S1157;
    }
    float3 shadow_5;
    if((LightWaterHeld_0(lightIndex_5, light_17, position_36)) < 1.0f)
    {
        float3 _S1158 = ShadowFactor_0(lightIndex_5, light_17, position_36, geometryNormal_5, toLight_9);
        shadow_5 = _S1158;
    }
    else
    {
        shadow_5 = (float3)1.0f;
    }
    float3 attenuation_4 = LightWater_0(lightIndex_5, light_17, position_36, geometryNormal_5, toLight_9, shadow_5, unfocused_1, swing_1);
    unfocused_1 = unfocused_1 * falloff_0;
    return falloff_0 * attenuation_4;
}

float3 LightAttenuationWater_1(uint lightIndex_6, LightData_0 light_18, float3 position_37, float3 geometryNormal_6, out float3 toLight_10)
{
    float3 unfocused_2;
    float swing_2;
    float3 _S1159 = LightAttenuationWater_0(lightIndex_6, light_18, position_37, geometryNormal_6, toLight_10, unfocused_2, swing_2);
    return _S1159;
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

float3 ScatterLight_0(Surface_0 surface_3, float3 view_26, float3 position_38, float3 albedo_5, float3 throughVolume_0)
{
    float _S1160 = max(dot(surface_3.normal_29, view_26), 9.9999997473787516e-05f);
    float _S1161 = max(surface_3.sheenColor_0.x, max(surface_3.sheenColor_0.y, surface_3.sheenColor_0.z));
    float _S1162 = position_38.y;
    float _S1163 = 1.0f - _S1161 * SheenAlbedo_0(_S1160, surface_3.sheenRoughness_0);
    float3 _S1164 = (surface_3.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_3.normal_29, _S1162) * albedo_5 + EnvironmentIrradiance_0(int(0), - surface_3.normal_29, _S1162) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_3.f0_4, surface_3.f90_3, surface_3.roughness_11, _S1160)) * _S1163;
    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S1165 = ClusterLights_0(position_38, clusterFirst_0, clusterCount_0);
    uint clusterIt_0 = 0U;
    float3 result_17 = _S1164;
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
        if(_S1165)
        {
            lightIt_1 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_0 + clusterIt_0);
        }
        else
        {
            lightIt_1 = clusterIt_0;
        }
        LightData_0 light_19 = gSetModelInstances_gLights_0.Load(lightIt_1);
        float3 toLight_11;
        float3 attenuation_5 = LightAttenuationWater_1(lightIt_1, light_19, position_38, surface_3.geometryNormal_7, toLight_11);
        if(all(attenuation_5 <= 0.0f))
        {
            clusterIt_0 = clusterIt_0 + 1U;
            continue;
        }
        float nDotL_2 = dot(surface_3.normal_29, toLight_11);
        bool _S1166 = nDotL_2 >= 0.0f;
        float3 lit_9;
        if(_S1166)
        {
            lit_9 = nDotL_2 * albedo_5;
        }
        else
        {
            lit_9 = - nDotL_2 * throughVolume_0;
        }
        float3 _S1167;
        if(_S1166)
        {
            _S1167 = toLight_11;
        }
        else
        {
            _S1167 = toLight_11 - 2.0f * nDotL_2 * surface_3.normal_29;
        }
        float3 lit_10 = lit_9 * (1.0f - FresnelSchlick_0(surface_3.f0_4, surface_3.f90_3, saturate(dot(view_26, normalize(_S1167 + view_26)))));
        float3 lit_11;
        if(_S1161 > 0.0f)
        {
            lit_11 = lit_10 * min(_S1163, 1.0f - _S1161 * SheenAlbedo_0(abs(nDotL_2), surface_3.sheenRoughness_0));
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
    float _S1168 = 1.0f - a_6;
    return normalize(lerp(n_6, r_10, (float3)(_S1168 * (sqrt(_S1168) + a_6))));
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
    float2 _S1169 = float2(pixel_9);
    return frac(float2(InterleavedGradientNoise_0(_S1169), InterleavedGradientNoise_0((_S1169 + 17.0f).yx)) + float(index_9 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}

float2 TracedRandom_1(uint2 pixel_10)
{
    return TracedRandom_0(pixel_10, TracedFrame_0());
}

float3 TracedVisibleNormal_0(float3 view_28, float alpha_0, float2 u_2)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_28.x, alpha_0 * view_28.y, view_28.z));
    float _S1170 = stretched_0.x;
    float _S1171 = stretched_0.y;
    float lengthSquared_0 = _S1170 * _S1170 + _S1171 * _S1171;
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {
        t1_0 = float3(- _S1171, _S1170, 0.0f) * rsqrt(lengthSquared_0);
    }
    else
    {
        t1_0 = float3(1.0f, 0.0f, 0.0f);
    }
    float r_11 = sqrt(u_2.x);
    float phi_0 = 6.2831854820251465f * u_2.y;
    float p1_0 = r_11 * cos(phi_0);
    float s_6 = 0.5f * (1.0f + stretched_0.z);
    float _S1172 = 1.0f - p1_0 * p1_0;
    float p2_0 = (1.0f - s_6) * sqrt(max(_S1172, 0.0f)) + s_6 * (r_11 * sin(phi_0));
    float3 normal_30 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S1172 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_30.x, alpha_0 * normal_30.y, max(normal_30.z, 9.99999997475242708e-07f)));
}

float3 LightAttenuation_0(uint lightIndex_7, LightData_0 light_21, float3 position_39, float3 geometryNormal_8, out float3 toLight_12)
{
    float attenuation_6 = LightFalloff_0(light_21, position_39, toLight_12);
    if(attenuation_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 _S1173 = ShadowFactor_0(lightIndex_7, light_21, position_39, geometryNormal_8, toLight_12);
    return attenuation_6 * _S1173;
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
    float _S1174 = alphas_0.x;
    float _S1175 = direction_22.x;
    float _S1176 = alphas_0.y;
    float _S1177 = direction_22.y;
    float across_7 = sqrt(_S1174 * _S1174 * _S1175 * _S1175 + _S1176 * _S1176 * _S1177 * _S1177);
    if(across_7 <= (9.99999971718068537e-10f * z_5))
    {
        return 1.0f;
    }
    float a_7 = z_5 / across_7;
    return 1.0f / (1.0f + max(OceanNormalCdf_0(a_7 * sqrt(2.0f)) - 1.0f + exp(- a_7 * a_7) / (2.0f * a_7 * sqrt(3.1415927410125732f)), 0.0f));
}

float OceanLobeDistribution_0(float2 alphas_1, float3 m_1)
{
    float _S1178 = m_1.z;
    if(_S1178 <= 0.0f)
    {
        return 0.0f;
    }
    float z2_0 = _S1178 * _S1178;
    float _S1179 = m_1.x;
    float _S1180 = alphas_1.x;
    float _S1181 = m_1.y;
    float _S1182 = alphas_1.y;
    return exp(- ((_S1179 * _S1179 / (_S1180 * _S1180) + _S1181 * _S1181 / (_S1182 * _S1182)) / z2_0)) / (3.1415927410125732f * _S1180 * _S1182 * z2_0 * z2_0);
}

float OceanFresnelOut_0(float cosine_7)
{
    float sine_2 = sqrt(max(1.0f - cosine_7 * cosine_7, 0.0f)) * 1.3400000333786011f;
    if(sine_2 >= 1.0f)
    {
        return 1.0f;
    }
    float cosineOut_1 = sqrt(1.0f - sine_2 * sine_2);
    float _S1183 = 1.3400000333786011f * cosine_7;
    float s_7 = (_S1183 - cosineOut_1) / (_S1183 + cosineOut_1);
    float _S1184 = 1.3400000333786011f * cosineOut_1;
    float p_5 = (_S1184 - cosine_7) / (_S1184 + cosine_7);
    return 0.5f * (s_7 * s_7 + p_5 * p_5);
}

float CloudShaftAt_0(uint _S1185, int _S1186, float3 _S1187, float3 _S1188)
{
    float _S1189;
    if((gSetModelInstances_gAerialPerspectiveData_0[_S1185][_S1186].cloudShafts_0) != 0U)
    {
        _S1189 = CloudShadowAt_0(_S1185, _S1186, _S1187, _S1188);
    }
    else
    {
        _S1189 = 1.0f;
    }
    return _S1189;
}

void FogToSkyFrom_0(uint _S1190, int _S1191, float3 _S1192, float3 _S1193, float _S1194, out float3 _S1195, out float3 _S1196)
{
    FogToSky_0(_S1190, _S1191, _S1192, _S1193.y, _S1194, CloudShaftAt_0(_S1190, _S1191, _S1193, gSetModelInstances_gAerialPerspectiveData_0[_S1190][_S1191].sun_0.xyz), _S1195, _S1196);
    return;
}

bool EnvironmentUnderWater_0(int _S1197, float3 _S1198, float3 _S1199, out float3 _S1200)
{
    _S1200 = (float3)0.0f;
    if(Skipped_0(4096U))
    {
        return false;
    }
    uint _S1201 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1202 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1202[int(0)].present_0) == 0U)
    {
        return false;
    }
    float _S1203 = LightWaterDepth_0(_S1201, int(0), _S1198);
    bool _S1204;
    if(gLightWaterKnown_0)
    {
        _S1204 = all(_S1198 == gLightWaterAt_0);
    }
    else
    {
        _S1204 = false;
    }
    if(!_S1204)
    {
        _S1204 = (_S1199.y) >= 0.0f;
    }
    else
    {
        _S1204 = false;
    }
    if(_S1204)
    {
        _S1204 = _S1203 <= (_S1202[int(0)].seaHeight_0);
    }
    else
    {
        _S1204 = false;
    }
    if(_S1204)
    {
        return false;
    }
    if(!(_S1203 > 0.0f))
    {
        return false;
    }
    _S1200 = OceanEnvironmentAt_0(_S1201, int(0), _S1203, _S1199);
    return true;
}

float3 ReflectionPredictedEnvironment_0(int _S1205, uint _S1206, int _S1207, float3 _S1208, float3 _S1209, float _S1210, bool _S1211)
{
    float3 _S1212 = EnvironmentRadiance_1(_S1205, _S1209, _S1210);
    float3 fogLight_1;
    float3 fogTransmittance_1;
    FogToSkyFrom_0(_S1206, _S1207, _S1209, _S1208, _S1210, fogLight_1, fogTransmittance_1);
    float3 _S1213 = _S1212 * fogTransmittance_1 + fogLight_1;
    float3 under_5;
    bool _S1214;
    if(_S1211)
    {
        bool _S1215 = EnvironmentUnderWater_0(_S1205, _S1208, _S1209, under_5);
        _S1214 = _S1215;
    }
    else
    {
        _S1214 = false;
    }
    float3 predicted_0;
    if(_S1214)
    {
        predicted_0 = under_5;
    }
    else
    {
        predicted_0 = _S1213;
    }
    return predicted_0;
}

float3 SeaBelowSky_0(int _S1216, uint _S1217, int _S1218, float3 _S1219, float3 _S1220, float _S1221)
{
    return ReflectionPredictedEnvironment_0(_S1216, _S1217, _S1218, _S1219, _S1220, _S1221, false);
}

float3 ShadeSeaBelow_0(Surface_0 surface_6, float3 view_29, float3 position_40, float foam_1)
{
    uint frameIndex_7 = gPushConstants_0.frameIndex_0;
    float3 up_1 = - surface_6.geometryNormal_7;
    float roughness_14 = surface_6.roughness_11;
    float _S1222 = max(roughness_14 * roughness_14, 0.0010000000474974513f);
    float _S1223 = max(dot(surface_6.normal_29, view_29), 9.9999997473787516e-05f);
    StructuredBuffer<OceanData_0 > _S1224 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    uint debugView_2 = DebugView_0();
    gShadingAway_0 = surface_6.geometryNormal_7.xz;
    float reflectedShare_0 = EnvironmentBrdfTexel_0(surface_6.roughness_11, _S1223).w;
    float3 _S1225 = - view_29;
    float3 _S1226 = OceanEnvironmentAt_0(gPushConstants_0.frameIndex_0, int(0), 0.0f, DominantDirection_0(surface_6.normal_29, reflect(_S1225, surface_6.normal_29), surface_6.roughness_11));
    float throughShare_0 = 1.0f - reflectedShare_0;
    float3 through_4 = refract(_S1225, surface_6.normal_29, 1.3400000333786011f);
    float _S1227 = dot(through_4, surface_6.normal_29);
    float3 through_5;
    float throughRoughness_0;
    if(_S1227 < 0.0f)
    {
        float _S1228 = sqrt(min(_S1222 * 0.5f * (1.3400000333786011f * _S1223 / max(- _S1227, 9.9999997473787516e-05f) - 1.0f), 1.0f));
        through_5 = through_4;
        throughRoughness_0 = _S1228;
    }
    else
    {
        through_5 = normalize(surface_6.normal_29 * _S1223 - view_29);
        throughRoughness_0 = 1.0f;
    }
    float3 _S1229 = SeaBelowSky_0(int(0), frameIndex_7, int(0), position_40, through_5, throughRoughness_0);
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
            sky_1 = _S1229 * (1.0f - tracedShare_0);
        }
        else
        {
            sky_1 = _S1229;
        }
    }
    else
    {
        tracedShare_0 = 0.0f;
        sky_1 = _S1229;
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
    float _S1230 = 1.0f - foam_1;
    float3 water_1 = _S1230 * surface_6.occlusion_1 * (reflectedShare_0 * _S1226 + throughShare_0 * 1.7956000566482544f * sky_1);
    if(debugView_2 == 15U)
    {
        return water_1;
    }
    float3 result_18 = water_1 + foam_1 * surface_6.occlusion_1 * (0.40000000596046448f * OceanEnvironmentAt_0(frameIndex_7, int(0), 0.0f, - up_1) + 0.60000002384185791f * EnvironmentIrradiance_0(int(0), up_1, position_40.y));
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
    float2 alphas_2 = (float2)_S1222;
    if((surface_6.anisotropy_2) > 0.0f)
    {
        alphas_2[int(0)] = lerp(_S1222, 1.0f, surface_6.anisotropy_2 * surface_6.anisotropy_2);
    }
    float2 _S1231 = max(alphas_2, (float2)sqrt(2.0f * _S1224[int(0)].slopeVariance_0));
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1232 = ClusterLights_0(position_40, clusterFirst_1, clusterCount_1);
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
        if(_S1232)
        {
            lightIt_2 = gSetModelInstances_gClusterLights_0[frameIndex_7].Load(clusterFirst_1 + clusterIt_1);
        }
        else
        {
            lightIt_2 = clusterIt_1;
        }
        LightData_0 light_22 = gSetModelInstances_gLights_0.Load(lightIt_2);
        float3 toLight_13;
        float _S1233 = LightFalloff_0(light_22, position_40, toLight_13);
        if(_S1233 <= 0.0f)
        {
            clusterIt_1 = clusterIt_1 + 1U;
            continue;
        }
        float3 _S1234 = (float3)0.0f;
        float3 attenuation_7;
        float3 lit_12;
        float both_1;
        if((dot(toLight_13, up_1)) > 0.0f)
        {
            float3 _S1235 = LightAttenuation_0(lightIt_2, light_22, position_40, up_1, toLight_13);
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
                float _S1236 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, view_29));
                float _S1237 = OceanLobeSeen_0(_S1231, SeaBelowLocal_0(surface_6, up_1, toLight_13));
                bool _S1238;
                if(_S1236 > 0.0f)
                {
                    _S1238 = _S1237 > 0.0f;
                }
                else
                {
                    _S1238 = false;
                }
                if(_S1238)
                {
                    both_1 = 1.0f / (1.0f / _S1236 + 1.0f / _S1237 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                float denominator_0 = iDotH_0 + 1.3400000333786011f * oDotH_0;
                attenuation_7 = (float3)(_S1230 * iDotH_0 * - oDotH_0 / _S1223 * 1.7956000566482544f * (1.0f - OceanFresnelIn_0(iDotH_0)) * both_1 * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, facet_1)) / max(denominator_0 * denominator_0, 9.99999993922529029e-09f));
            }
            else
            {
                attenuation_7 = _S1234;
            }
            float3 lit_13 = attenuation_7 + foam_1 * 0.60000002384185791f / 3.1415927410125732f * dot(toLight_13, up_1);
            attenuation_7 = _S1235;
            lit_12 = lit_13;
        }
        else
        {
            float3 _S1239 = LightAttenuationWater_1(lightIt_2, light_22, position_40, surface_6.geometryNormal_7, toLight_13);
            if((dot(surface_6.normal_29, toLight_13)) > 0.0f)
            {
                float3 halfway_0 = normalize(toLight_13 + view_29);
                float _S1240 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_29, view_29));
                float _S1241 = OceanLobeSeen_0(_S1231, SeaBelowLocal_0(surface_6, surface_6.normal_29, toLight_13));
                if(_S1240 > 0.0f)
                {
                    shown_3 = _S1241 > 0.0f;
                }
                else
                {
                    shown_3 = false;
                }
                if(shown_3)
                {
                    both_1 = 1.0f / (1.0f / _S1240 + 1.0f / _S1241 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                attenuation_7 = (float3)(_S1230 * OceanFresnelOut_0(saturate(dot(view_29, halfway_0))) * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_29, halfway_0)) * both_1 / (4.0f * _S1223));
            }
            else
            {
                attenuation_7 = _S1234;
            }
            float3 lit_14 = attenuation_7 + foam_1 * 0.40000000596046448f / 3.1415927410125732f * saturate(- dot(toLight_13, up_1));
            attenuation_7 = _S1239;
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
    bool _S1242 = (IsHelperLane());
    return _S1242;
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
        float _S1243 = surface_7.roughness_11;
        float _S1244 = max(_S1243 * _S1243, 0.0010000000474974513f);
        float alphaT_0 = lerp(_S1244, 1.0f, surface_7.anisotropy_2 * surface_7.anisotropy_2);
        float sigma_2 = sqrt(0.5f * max(alphaT_0 * alphaT_0 - _S1244 * _S1244, 0.0f));
        float along_7 = dot(surface_7.anisotropyT_0, view_30);
        float _S1245 = abs(along_7);
        if((sigma_2 * _S1245) < 9.99999997475242708e-07f)
        {
            return surface_7.normal_29;
        }
        return normalize(surface_7.normal_29 + float(sign(along_7)) * OceanSeenSlope_0(sigma_2, max(dot(surface_7.normal_29, view_30), 0.0f) / _S1245) * surface_7.anisotropyT_0);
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
    float _S1246 = max(dot(surface_9.normal_29, view_32), 9.9999997473787516e-05f);
    if((surface_9.seaFoam_0) > 0.0f)
    {
        float3 texel_3 = EnvironmentBrdfTexel_0(surface_9.roughness_11, _S1246).xyz;
        return surface_9.f90_3 * texel_3.z * SpecularEnergyCompensation_0(surface_9.f0_4, texel_3.xy);
    }
    return lerp(EnvironmentBrdf_0(surface_9.f0_4, surface_9.f90_3, surface_9.roughness_11, _S1246), surface_9.iridescenceFresnel_0, (float3)surface_9.iridescence_1);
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
    float3 _S1247 = ClearcoatReflected_0(surface_10, view_33, coatStrength_0);
    coat_0 = _S1247;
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
    float _S1248;
    if(traced_1)
    {
        _S1248 = TracedShare_1(surface_10.roughness_11, Luminance_0(EnvironmentSpecular_0(surface_10, view_33)) * surface_10.occlusion_1);
    }
    else
    {
        _S1248 = 0.0f;
    }
    baseShare_0 = _S1248;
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
        _S1248 = TracedShare_1(surface_10.clearcoatRoughness_0, coatStrength_0);
    }
    else
    {
        _S1248 = 0.0f;
    }
    coatShare_0 = _S1248;
    return;
}

float3 TransmittedRay_0(float3 normal_31, float3 view_34, float ior_2)
{
    float3 _S1249 = - view_34;
    float3 ray_2 = refract(_S1249, normal_31, 1.0f / max(ior_2, 9.9999997473787516e-05f));
    float3 ray_3;
    if((dot(ray_2, ray_2)) == 0.0f)
    {
        ray_3 = _S1249;
    }
    else
    {
        ray_3 = ray_2;
    }
    return normalize(ray_3);
}

bool TransmissionSolid_0(float thickness_2)
{
    bool _S1250;
    if(thickness_2 > 0.0f)
    {
        _S1250 = true;
    }
    else
    {
        _S1250 = ((gPushConstants_0.traced_0) & 16U) != 0U;
    }
    return _S1250;
}

float3 TransmittedLobeRay_0(float3 normal_32, float3 view_35, float roughness_17, float ior_3, bool solid_0, uint sample_5)
{
    float3 sharp_0 = TransmittedRay_0(normal_32, view_35, ior_3);
    float _S1251 = max(roughness_17 * roughness_17, 0.0010000000474974513f);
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
    float3 h_1 = TracedVisibleNormal_0(local_2, _S1251, u_3);
    float3 _S1252 = - view_35;
    float3 into_1 = refract(_S1252, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_32), 1.0f / max(ior_3, 9.9999997473787516e-05f));
    bool _S1253;
    if((dot(into_1, into_1)) == 0.0f)
    {
        _S1253 = true;
    }
    else
    {
        _S1253 = (dot(into_1, normal_32)) >= 0.0f;
    }
    if(_S1253)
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
        into_0 = _S1252;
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

float TransmittedInView_0(float3 _S1254, uint _S1255, uint _S1256, out float2 _S1257)
{
    float4 clip_18 = mul(gSetView_gViewData_0[_S1255][_S1256].viewProjection_1, float4(_S1254, 1.0f));
    float _S1258 = clip_18.w;
    float2 _S1259;
    if(_S1258 > 0.0f)
    {
        _S1259 = clip_18.xy / _S1258 * 0.5f + 0.5f;
    }
    else
    {
        _S1259 = (float2)-1.0f;
    }
    _S1257 = _S1259;
    float2 _S1260 = min(_S1259, 1.0f - _S1259);
    return saturate(min(_S1260.x, _S1260.y) / 0.05000000074505806f);
}

bool TransmittedTraced_0(float3 normal_33, float3 view_36, float3 position_41, float roughness_19, float ior_5, float thickness_3, uint viewId_5, uint sample_6, out float3 direction_23)
{
    float3 ray_4 = TransmittedRay_0(normal_33, view_36, ior_5);
    direction_23 = TransmittedLobeRay_0(normal_33, view_36, roughness_19, ior_5, TransmissionSolid_0(thickness_3), sample_6);
    float2 local_3;
    bool _S1261;
    if(TracedRefractionsOn_0())
    {
        _S1261 = !TracedGlossyHere_0();
    }
    else
    {
        _S1261 = false;
    }
    if(_S1261)
    {
        if((TransmittedTracedShare_0(roughness_19, ior_5)) > 0.0f)
        {
            _S1261 = true;
        }
        else
        {
            _S1261 = (TransmittedInView_0(position_41 + ray_4 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_3)) < 1.0f;
        }
    }
    else
    {
        _S1261 = false;
    }
    return _S1261;
}

struct TracedCone_0
{
    float width_3;
    float spread_13;
};

TracedCone_0 TracedPixelCone_0(float3 position_42)
{
    StructuredBuffer<ViewData_0 > _S1262 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1263 = gShadingViewId_0;
    float4 clip_19 = mul(_S1262[_S1263].viewProjection_1, float4(position_42, 1.0f));
    float3 ndc_3 = clip_19.xyz / clip_19.w;
    float4 beside_2 = mul(_S1262[_S1263].inverseViewProjection_1, float4(ndc_3.x, ndc_3.y + 2.0f / max(_S1262[_S1263].viewport_0.w, 1.0f), ndc_3.z, 1.0f));
    TracedCone_0 cone_3;
    float _S1264 = max(distance(beside_2.xyz / beside_2.w, position_42), 9.99999997475242708e-07f);
    cone_3.width_3 = _S1264;
    cone_3.spread_13 = _S1264 / max(distance(_S1262[_S1263].eyePosition_0.xyz, position_42), 9.99999997475242708e-07f);
    return cone_3;
}

float3 TracedAboveGeometry_0(float3 direction_24, float3 geometryNormal_9)
{
    float below_9 = dot(direction_24, geometryNormal_9) - 0.019999999552965164f;
    float3 _S1265;
    if(below_9 < 0.0f)
    {
        _S1265 = normalize(direction_24 - geometryNormal_9 * below_9);
    }
    else
    {
        _S1265 = direction_24;
    }
    return _S1265;
}

float GlassRounding_0(float3 position_43, float3 origin_13)
{
    float3 _S1266 = max(abs(position_43), abs(origin_13));
    return 9.9999997473787516e-06f * max(max(_S1266.x, max(_S1266.y, _S1266.z)), 1.0f);
}

uint GlassSurfaceCount_0()
{
    uint count_5 = ((gPushConstants_0.traced_0) >> 10U) & 15U;
    uint _S1267;
    if(count_5 == 0U)
    {
        _S1267 = 8U;
    }
    else
    {
        _S1267 = min(count_5, 15U);
    }
    return _S1267;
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
    float3 position_44;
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
    float3 _S1268 = (float3)0.0f;
    lobe_1.position_44 = _S1268;
    float3 _S1269 = float3(0.0f, 0.0f, 1.0f);
    lobe_1.geometryNormal_10 = _S1269;
    lobe_1.normal_34 = _S1269;
    lobe_1.view_37 = _S1269;
    lobe_1.alpha_1 = 1.0f;
    lobe_1.push_0 = 0.0f;
    lobe_1.through_7 = _S1268;
    lobe_1.direction_25 = _S1269;
    lobe_1.drawn_3 = false;
    return lobe_1;
}

static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;

struct TracedIndirectRequest_0
{
    bool wanted_0;
    float3 position_45;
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
    float3 _S1270 = (float3)0.0f;
    TracedIndirectRequest_0 request_0;
    request_0.wanted_0 = false;
    request_0.position_45 = _S1270;
    request_0.normal_35 = _S1270;
    request_0.direction_26 = _S1270;
    request_0.roughness_20 = 0.0f;
    request_0.nearNormal_0 = _S1270;
    request_0.nearBias_0 = 0.0f;
    request_0.width_4 = 0.0f;
    request_0.diffuse_1 = _S1270;
    request_0.specular_2 = _S1270;
    request_0.wanted_0 = false;
    return request_0;
}

bool GlassReflectionsOn_0()
{
    bool _S1271;
    if(!Skipped_0(1024U))
    {
        _S1271 = ((gPushConstants_0.traced_0) & 262144U) != 0U;
    }
    else
    {
        _S1271 = false;
    }
    return _S1271;
}

float TracedConeLevel_0(TextureView_0 view_38, float4  texCoords_0[int(3)], float worldArea_0, float width_5)
{
    float2 uv0_0 = ViewTexCoord_0(view_38, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_38, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_38, texCoords_0[int(2)]);
    float _S1272 = uv0_0.x;
    float _S1273 = uv0_0.y;
    float uvArea_0 = abs((uv1_1.x - _S1272) * (uv2_0.y - _S1273) - (uv2_0.x - _S1272) * (uv1_1.y - _S1273)) * 0.5f;
    uint textureWidth_0;
    uint textureHeight_0;
    uint levels_0;
    gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(view_38.textureId_1)].GetDimensions(0U, textureWidth_0, textureHeight_0, levels_0);
    return log2(max(width_5 * sqrt(uvArea_0 * float(textureWidth_0) * float(textureHeight_0) / max(worldArea_0, 9.999999960041972e-13f)), 1.0f)) + gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0;
}

float4 TracedSample_0(uint viewId_6, float4  texCoords_1[int(3)], float3 weights_2, float worldArea_1, float width_6)
{
    TextureView_0 view_39 = gSetMaterial_gTextureViews_0.Load(viewId_6);
    float2 _S1274 = ViewTexCoord_0(view_39, texCoords_1[int(0)] * weights_2.x + texCoords_1[int(1)] * weights_2.y + texCoords_1[int(2)] * weights_2.z);
    float _S1275 = TracedConeLevel_0(view_39, texCoords_1, worldArea_1, width_6);
    float4 _S1276 = SampleViewLevel_0(view_39, _S1274, _S1275);
    return _S1276;
}

uint ShadowHash_0(uint2 v_8)
{
    uint2 _S1277 = v_8 * 1664525U + 1013904223U;
    uint2 _S1278 = _S1277;
    _S1278[int(0)] = _S1278[int(0)] + _S1277.y * 1664525U;
    _S1278[int(1)] = _S1278[int(1)] + _S1278.x * 1664525U;
    uint2 _S1279 = _S1278 ^ (_S1278 >> 16U);
    _S1278 = _S1279;
    _S1278[int(0)] = _S1278[int(0)] + _S1279.y * 1664525U;
    _S1278[int(1)] = _S1278[int(1)] + _S1278.x * 1664525U;
    uint2 _S1280 = _S1278 ^ (_S1278 >> 16U);
    _S1278 = _S1280;
    return (_S1280.x) ^ (_S1280.y);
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
    uint _S1281 = this_0.state_0 * 747796405U + 2891336453U;
    this_0.state_0 = _S1281;
    uint word_1 = ((_S1281 >> ((_S1281 >> 28U) + 4U)) ^ _S1281) * 277803737U;
    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}

float3 TracedLobeReflection_0(float3 normal_36, float3 view_40, float alpha_2, float2 u_4)
{
    float3 _S1282;
    if((abs(normal_36.z)) < 0.99900001287460327f)
    {
        _S1282 = cross(float3(0.0f, 0.0f, 1.0f), normal_36);
    }
    else
    {
        _S1282 = cross(float3(1.0f, 0.0f, 0.0f), normal_36);
    }
    float3 tangent_5 = normalize(_S1282);
    float3 bitangent_2 = cross(normal_36, tangent_5);
    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_40, tangent_5), dot(view_40, bitangent_2), max(dot(view_40, normal_36), 9.9999997473787516e-05f))), alpha_2, u_4);
    float3 _S1283 = - view_40;
    float3 direction_27 = reflect(_S1283, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_36);
    if((dot(direction_27, normal_36)) > 0.0f)
    {
        _S1282 = direction_27;
    }
    else
    {
        _S1282 = reflect(_S1283, normal_36);
    }
    return _S1282;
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
    bool _S1284;
    if(!BvhHitSomething_0(hit_13))
    {
        _S1284 = true;
    }
    else
    {
        _S1284 = hit_13.capped_0;
    }
    if(_S1284)
    {
        _S1284 = true;
    }
    else
    {
        if(!hit_13.frontFace_0)
        {
            _S1284 = ((hit_13.flags_3) & 1U) == 0U;
        }
        else
        {
            _S1284 = false;
        }
    }
    if(_S1284)
    {
        return false;
    }
    uint _S1285 = (hit_13.flags_3) >> 8U;
    float _S1286 = gSetMaterial_gMaterialData_0[_S1285].metallic_0;
    if((gSetMaterial_gMaterialData_0[_S1285].metallic_0) < 0.5f)
    {
        _S1284 = true;
    }
    else
    {
        _S1284 = ((gSetMaterial_gMaterialData_0[_S1285].flags_0) & 512U) != 0U;
    }
    if(_S1284)
    {
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S1287 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1288 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1289 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 2U));
    float _S1290 = hit_13.barycentrics_0.x;
    float _S1291 = hit_13.barycentrics_0.y;
    float _S1292 = 1.0f - _S1290 - _S1291;
    float3 weights_3 = float3(_S1292, _S1290, _S1291);
    float4  texCoords_2[int(3)] = { _S1287.texCoord01_0, _S1288.texCoord01_0, _S1289.texCoord01_0 };
    float3  positions_0[int(3)];
    positions_0[int(0)] = _S1287.position_0;
    positions_0[int(1)] = _S1288.position_0;
    positions_0[int(2)] = _S1289.position_0;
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
        float3 interpolated_0 = _S1287.normal_1 * _S1292 + _S1288.normal_1 * _S1290 + _S1289.normal_1 * _S1291;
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
    float roughness_21 = gSetMaterial_gMaterialData_0[_S1285].roughness_0;
    uint _S1293 = gSetMaterial_gMaterialData_0[_S1285].flags_0;
    float metallic_4;
    float roughness_22;
    if(((gSetMaterial_gMaterialData_0[_S1285].flags_0) & 32U) != 0U)
    {
        float4 _S1294 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1285].metallicRoughnessView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        float2 sample_7 = _S1294.xy;
        float roughness_23 = roughness_21 * sample_7.x;
        metallic_4 = _S1286 * sample_7.y;
        roughness_22 = roughness_23;
    }
    else
    {
        metallic_4 = _S1286;
        roughness_22 = roughness_21;
    }
    if(metallic_4 < 0.5f)
    {
        _S1284 = true;
    }
    else
    {
        _S1284 = roughness_22 > 0.44999998807907104f;
    }
    if(_S1284)
    {
        return false;
    }
    float3 color_10 = (_S1287.color_1.xyz * _S1292 + _S1288.color_1.xyz * _S1290 + _S1289.color_1.xyz * _S1291) * gSetMaterial_gMaterialData_0[_S1285].color_0.xyz;
    float3 color_11;
    if((_S1293 & 1U) != 0U)
    {
        float4 _S1295 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1285].baseColorView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        color_11 = color_10 * _S1295.xyz;
    }
    else
    {
        color_11 = color_10;
    }
    float3 position_46 = path_0.origin_14 + path_0.direction_28 * hit_13.t_0;
    float3 specular_3 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_11, (float3)metallic_4), 1.0f, roughness_22, max(dot(normal_37, view_41), 9.9999997473787516e-05f));
    float _S1296 = max(roughness_22 * roughness_22, 0.0010000000474974513f);
    EmitterRandom_0 random_4 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_3 * 40503U, 42319U), TracedFrame_0());
    float _S1297 = EmitterRandom_Next_0(random_4);
    float _S1298 = EmitterRandom_Next_0(random_4);
    float2 u_5 = float2(_S1297, _S1298);
    path_0.throughput_0 = path_0.throughput_0 * specular_3;
    path_0.direction_28 = TracedAboveGeometry_0(TracedLobeReflection_0(normal_37, view_41, _S1296, u_5), geometryNormal_11);
    path_0.origin_14 = position_46 + geometryNormal_11 * max(9.9999997473787516e-05f * hit_13.t_0, 9.9999997473787516e-05f);
    lobe_2.position_44 = position_46;
    lobe_2.geometryNormal_10 = geometryNormal_11;
    lobe_2.normal_34 = normal_37;
    lobe_2.view_37 = view_41;
    lobe_2.alpha_1 = _S1296;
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
        float _S1299 = dot(normal_39, glass_1.normal_2);
        if(_S1299 > 0.0f)
        {
            normal_38 = normal_39;
        }
        else
        {
            if(_S1299 < 0.0f)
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
    ModelInstance_0 _S1300 = gSetModelInstances_gModelInstances_0[frameIndex_9].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S1300.modelTransform_0[int(0)].xyz, _S1300.modelTransform_0[int(1)].xyz, _S1300.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}

struct GlassSurface_0
{
    float3 position_47;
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
    surface_11.position_47 = origin_15 + direction_29 * glass_3.t_0;
    surface_11.material_0 = gSetMaterial_gMaterialData_0.Load((glass_3.flags_3) >> 8U);
    float3 _S1301 = float3(1.0f - glass_3.barycentrics_0.x - glass_3.barycentrics_0.y, glass_3.barycentrics_0);
    surface_11.texCoord01_9 = (float4)0.0f;
    float3 _S1302 = (float3)0.0f;
    float3  normals_1[int(3)];
    float3  positions_2[int(3)];
    surface_11.vertexColor_0 = _S1302;
    uint cornerIt_5 = 0U;
    float3 vertexNormal_1 = _S1302;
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
        surface_11.texCoord01_9 = surface_11.texCoord01_9 + corner_5.texCoord01_0 * _S1301[cornerIt_5];
        normals_1[cornerIt_5] = corner_5.normal_1;
        positions_2[cornerIt_5] = corner_5.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_5.normal_1 * _S1301[cornerIt_5];
        surface_11.vertexColor_0 = surface_11.vertexColor_0 + corner_5.color_1.xyz * _S1301[cornerIt_5];
        cornerIt_5 = cornerIt_5 + 1U;
        vertexNormal_1 = vertexNormal_2;
    }
    surface_11.normal_40 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_10);
    bool _S1303 = GlassFlat_0(normals_1, positions_2, surface_11.radius_5);
    bool _S1304;
    if(_S1303)
    {
        _S1304 = true;
    }
    else
    {
        _S1304 = (glass_3.normalInstance_0) == 4294967295U;
    }
    surface_11.flat_0 = _S1304;
    if(_S1304)
    {
        surface_11.radius_5 = 1.00000001504746622e+30f;
    }
    else
    {
        surface_11.radius_5 = surface_11.radius_5 * GlassPlacedScale_0(glass_3, frameIndex_10);
    }
    surface_11.normalInstance_1 = glass_3.normalInstance_0;
    float _S1305 = max(surface_11.material_0.specularColor_0.w, 1.0f);
    surface_11.ior_6 = _S1305;
    float _S1306 = (_S1305 - 1.0f) / (_S1305 + 1.0f);
    surface_11.f0_5 = _S1306 * _S1306;
    surface_11.eps_0 = GlassRounding_0(surface_11.position_47, origin_15);
    return surface_11;
}

bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_12, uint frameIndex_11, bool alongPath_0)
{
    if(path_1.inside_2)
    {
        if(alongPath_0)
        {
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_14, surface_12.position_47));
        }
        float3 refracted_0 = refract(path_1.direction_28, surface_12.normal_40, surface_12.ior_6);
        if((dot(refracted_0, refracted_0)) == 0.0f)
        {
            path_1.direction_28 = reflect(path_1.direction_28, surface_12.normal_40);
            path_1.origin_14 = surface_12.position_47 + surface_12.normal_40 * surface_12.eps_0;
            return true;
        }
        float3 refracted_1 = normalize(refracted_0);
        path_1.throughput_0 = path_1.throughput_0 * (1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(refracted_1, - surface_12.normal_40))).x);
        path_1.direction_28 = refracted_1;
        path_1.origin_14 = surface_12.position_47 - surface_12.normal_40 * surface_12.eps_0;
        path_1.inside_2 = false;
        return true;
    }
    float3 color_12 = surface_12.material_0.color_0.xyz * surface_12.vertexColor_0;
    float3 color_13;
    if(((surface_12.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.baseColorView_0);
        float4 _S1307 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_12.texCoord01_9), 0.0f);
        color_13 = color_12 * _S1307.xyz;
    }
    else
    {
        color_13 = color_12;
    }
    float metallic_5;
    if(((surface_12.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.metallicRoughnessView_0);
        float4 _S1308 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_12.texCoord01_9), 0.0f);
        metallic_5 = surface_12.material_0.metallic_0 * _S1308.y;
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
        float4 _S1309 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_12.texCoord01_9), 0.0f);
        transmission_1 = transmission_1 * _S1309.x;
    }
    float _S1310 = 1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(- path_1.direction_28, surface_12.normal_40))).x;
    float3 _S1311 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_13 * _S1310);
    path_1.throughput_0 = _S1311;
    if(all(_S1311 <= 0.0f))
    {
        return false;
    }
    float _S1312 = surface_12.material_0.transmission_0.y;
    if(!TransmissionSolid_0(_S1312))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S1310;
        path_1.origin_14 = surface_12.position_47 + path_1.direction_28 * surface_12.eps_0;
        return true;
    }
    float thickness_4;
    if(((surface_12.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.thicknessView_0);
        float4 _S1313 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_12.texCoord01_9), 0.0f);
        thickness_4 = _S1312 * _S1313.x;
    }
    else
    {
        thickness_4 = _S1312;
    }
    if((surface_12.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S1314 = gSetModelInstances_gModelInstances_0[frameIndex_11].Load(surface_12.normalInstance_1);
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S1314.modelTransform_0[int(0)].xyz, _S1314.modelTransform_0[int(1)].xyz, _S1314.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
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
    path_1.origin_14 = surface_12.position_47 - surface_12.normal_40 * surface_12.eps_0;
    path_1.inside_2 = true;
    return true;
}

float3 EmitterUnpackNormal_0(float packed_0)
{
    uint value_3 = uint(packed_0);
    float2 folded_0 = float2(float(value_3 & 2047U), float(value_3 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S1315 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));
    float3 normal_41 = _S1315;
    if((_S1315.z) < 0.0f)
    {
        normal_41.xy = (1.0f - abs(normal_41.yx)) * select((normal_41.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(normal_41);
}

float3 TransmissionDecompress_0(float3 color_14, float exposure_2)
{
    return color_14 / max(1.0f - max(max(color_14.x, color_14.y), color_14.z) * exposure_2, 0.0010000000474974513f);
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
    float4 _S1316 = (float4)0.0f;
    light_23.positionRange_0 = _S1316;
    light_23.direction_0 = _S1316;
    light_23.intensity_0 = _S1316;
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
    bool _S1317;
    if((light_23.type_0) == 0U)
    {
        _S1317 = (toLight_14.y) > 0.0f;
    }
    else
    {
        _S1317 = false;
    }
    return _S1317;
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
        float _S1318 = -0.29174995422363281f * off_0;
        float _S1319 = 1.0f - deltaNu_0;
        first_8 = (_S1318 - _S1319 + (delta_0 * _S1319 - _S1318) / half2_0) / (12.566370964050293f * off_0 * off_0 * deltaNu_0);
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
    float3 _S1320 = (float3)0.0f;
    uint tapIt_2 = 0U;
    float3 value_4 = _S1320;
    for(;;)
    {
        if(tapIt_2 < (taps_0.count_6))
        {
        }
        else
        {
            break;
        }
        uint _S1321 = tapIt_2;
        if((taps_0.weights_4[tapIt_2]) > 0.0f)
        {
            value_4 = value_4 + taps_0.weights_4[_S1321] * gSetGlobalTextures_gAerialPerspective_0[image_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], taps_0.uvw_1[tapIt_2], 0.0f).xyz;
        }
        tapIt_2 = tapIt_2 + 1U;
    }
    return value_4;
}

float SkyAltitudeAlong_0(float r_12, float mu_2, float distance_7)
{
    float _S1322 = 2.0f * r_12;
    return max((distance_7 * (distance_7 + _S1322 * mu_2) + (r_12 - 6360.0f) * (r_12 + 6360.0f)) / (sqrt(max(r_12 * r_12 + distance_7 * distance_7 + _S1322 * distance_7 * mu_2, 0.0f)) + 6360.0f), 0.0f);
}

float3 SkyTransmittanceAlong_0(float r_13, float mu_3, float distance_8, float aerosols_1)
{
    float _S1323 = clamp(- r_13 * mu_3, 0.0f, distance_8);
    float3 _S1324 = (float3)0.0f;
    uint sideIt_0 = 0U;
    float3 depth_11 = _S1324;
    for(;;)
    {
        if(sideIt_0 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S1325 = sideIt_0 == 0U;
        float start_1;
        if(_S1325)
        {
            start_1 = 0.0f;
        }
        else
        {
            start_1 = _S1323;
        }
        float end_1;
        if(_S1325)
        {
            end_1 = _S1323;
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
        float _S1326 = (end_1 - start_1) / 4.0f;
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
            float to_2 = SkyAltitudeAlong_0(r_13, mu_3, start_1 + float(pieceIt_0) * _S1326);
            float3 depth_13 = depth_12 + SkyMediumAlong_0(from_9, to_2, aerosols_1).extinction_3 * _S1326;
            uint _S1327 = pieceIt_0 + 1U;
            from_9 = to_2;
            pieceIt_0 = _S1327;
            depth_12 = depth_13;
        }
        depth_11 = depth_12;
        sideIt_0 = sideIt_0 + 1U;
    }
    return exp(- depth_11);
}

float AerialPerspectiveShadow_0(uint lightIndex_8, float3 position_48)
{
    uint frameIndex_12 = gPushConstants_0.frameIndex_0;
    uint first_9 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_8);
    if(first_9 == 4294967295U)
    {
        return 1.0f;
    }
    float2 atlasSize_3;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_3[int(0)], atlasSize_3[int(1)]);
    uint _S1328 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    uint cascade_5 = 0U;
    for(;;)
    {
        if(cascade_5 < _S1328)
        {
        }
        else
        {
            break;
        }
        uint _S1329 = first_9 + cascade_5;
        StructuredBuffer<ShadowData_0 > _S1330 = gSetModelInstances_gShadowViews_0[frameIndex_12];
        float4 clip_20 = mul(_S1330[_S1329].viewProjection_0, float4(position_48, 1.0f));
        float _S1331 = clip_20.w;
        if(_S1331 <= 0.0f)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float3 ndc_4 = clip_20.xyz / _S1331;
        float2 local_4 = ndc_4.xy * 0.5f + 0.5f;
        float4 _S1332 = _S1330[_S1329].atlasRect_0;
        float2 _S1333 = _S1330[_S1329].atlasRect_0.zw;
        float2 margin_1 = 1.0f / (atlasSize_3 * _S1333);
        bool _S1334;
        if(any(local_4 < margin_1))
        {
            _S1334 = true;
        }
        else
        {
            _S1334 = any(local_4 > (1.0f - margin_1));
        }
        bool _S1335;
        if(_S1334)
        {
            _S1335 = true;
        }
        else
        {
            _S1335 = (ndc_4.z) < 0.0f;
        }
        if(_S1335)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float _S1336 = ndc_4.z;
        if(_S1336 > 1.0f)
        {
            return 1.0f;
        }
        float2 st_3 = (_S1332.xy + local_4 * _S1333) * atlasSize_3 - 0.5f;
        float2 base_4 = floor(st_3);
        float2 f_7 = st_3 - base_4;
        float4 stored_3 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_4 + 1.0f) / atlasSize_3);
        float4 visible_2 = select(stored_3 <= _S1336, (float4)1.0f, (float4)0.0f);
        float _S1337 = f_7.x;
        return lerp(lerp(visible_2.w, visible_2.z, _S1337), lerp(visible_2.x, visible_2.y, _S1337), f_7.y);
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
    float _S1338 = 1.0f - share_12;
    float3 frontDepth_0 = airDepth_1 * _S1338;
    float3 frontTransmittance_0 = exp(- frontDepth_0);
    float3 mixedDepth_0 = fogDepth_0 + airDepth_1 * share_12;
    float3 _S1339 = FogSourceShare_0(airDepth_1);
    light_24 = airLight_2 * _S1338 * _S1339 / FogSourceShare_0(frontDepth_0) + frontTransmittance_0 * ((fogLight_2 * FogSourceShare_0((float3)fogDepth_0) + airLight_2 * share_12 * _S1339) / FogSourceShare_0(mixedDepth_0));
    transmittance_1 = frontTransmittance_0 * exp(- mixedDepth_0);
    return;
}

bool OceanWaterInVolume_0(uint _S1340, int _S1341, uint _S1342)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1343 = gSetModelInstances_gAerialPerspectiveData_0[_S1340];
    bool _S1344;
    if((_S1343[_S1341].fogVolume_0) == 0U)
    {
        _S1344 = true;
    }
    else
    {
        _S1344 = Skipped_0(4096U);
    }
    if(_S1344)
    {
        _S1344 = true;
    }
    else
    {
        _S1344 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U;
    }
    if(_S1344)
    {
        return false;
    }
    if((_S1343[_S1341].fogReach_0[min(_S1342, 3U)]) > 0.0f)
    {
        _S1344 = (OceanEyeDepth_0(_S1342)) > 0.0f;
    }
    else
    {
        _S1344 = false;
    }
    return _S1344;
}

void FogVolumeAt_0(uint _S1345, int _S1346, float2 _S1347, uint _S1348, float _S1349, out float3 _S1350, out float _S1351)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1352 = gSetModelInstances_gAerialPerspectiveData_0[_S1345];
    _S1350 = (float3)0.0f;
    _S1351 = 1.0f;
    if((_S1352[_S1346].fogVolume_0) == 0U)
    {
        return;
    }
    uint _S1353 = min(_S1348, 3U);
    float4 _S1354 = _S1352[_S1346].fogReach_0;
    if((_S1352[_S1346].fogReach_0[_S1353]) <= 0.0f)
    {
        return;
    }
    uint3 volume_0 = _S1352[_S1346].fogVolumeSize_0.xyz;
    uint _S1355 = volume_0.z;
    float2 _S1356 = float2(volume_0.xy);
    float4 stored_4 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S1347 * _S1356, (float2)0.5f, _S1356 - 0.5f), float(_S1348 * _S1355) + FogVolumeSlice_0(min(_S1349, _S1354[_S1353]), _S1354[_S1353], _S1355) + 0.5f) / float3(240.0f, 135.0f, float(128U * max(_S1352[_S1346].viewCount_1, 1U))), 0.0f);
    _S1350 = stored_4.xyz;
    _S1351 = stored_4.w;
    return;
}

float3 OceanDiffuseSeen_0(uint _S1357, int _S1358, uint _S1359, uint _S1360, float _S1361, float _S1362)
{
    float scale_6 = gSetModelInstances_gOceanData_0[_S1357][_S1358].waterPure_0.w;
    float share_13 = saturate(max(_S1361, 0.0f) / scale_6);
    uint _S1363 = min(uint(23.0f * pow(share_13, 0.3333333432674408f)), 22U);
    float nearDepth_1 = scale_6 * pow(float(_S1363) / 23.0f, 3.0f);
    float way_1 = acos(clamp(_S1362, -1.0f, 1.0f)) / 3.1415927410125732f * 12.0f;
    uint _S1364 = min(uint(way_1), 11U);
    uint row_0 = gSetModelInstances_gOceanData_0[_S1357][_S1358].diffuseRow_0 + (_S1359 * 2U + _S1360) * 24U + _S1363;
    int _S1365 = int(_S1364);
    int _S1366 = int(row_0);
    int _S1367 = int(_S1364 + 1U);
    float3 _S1368 = (float3)saturate(way_1 - float(_S1364));
    int _S1369 = int(row_0 + 1U);
    float3 _S1370 = (float3)1.00000000317107685e-30f;
    return exp(lerp(log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1365, _S1366, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1367, _S1366, int(0))).xyz, _S1368), _S1370)), log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1365, _S1369, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1367, _S1369, int(0))).xyz, _S1368), _S1370)), (float3)saturate((share_13 * scale_6 - nearDepth_1) / (scale_6 * pow(float(_S1363 + 1U) / 23.0f, 3.0f) - nearDepth_1))));
}

float3 OceanDiffuseLight_0(uint _S1371, int _S1372, int _S1373, uint _S1374, float _S1375, float3 _S1376)
{
    float _S1377 = _S1376.y;
    float3 light_25 = OceanDiffuseSeen_0(_S1371, _S1372, _S1374, 1U, _S1375, _S1377) * (3.1415927410125732f * EnvironmentIrradiance_0(_S1373, float3(0.0f, 1.0f, 0.0f), gSetModelInstances_gOceanData_0[_S1371][_S1372].surface_0.x));
    LightData_0 sun_2;
    float3 toLight_15;
    bool _S1378 = OceanAirLight_0(sun_2, toLight_15);
    if(!_S1378)
    {
        return light_25;
    }
    float cosine_10 = toLight_15.y;
    return light_25 + OceanDiffuseSeen_0(_S1371, _S1372, _S1374, 0U, _S1375, _S1377) * (sun_2.intensity_0.xyz * cosine_10 * (1.0f - OceanFresnelIn_0(cosine_10)) / (1.0f - OceanFresnelIn_0(1.0f)));
}

float3 OceanBeamSeen_0(uint _S1379, int _S1380, float3 _S1381, float _S1382, float _S1383, float3 _S1384)
{
    StructuredBuffer<OceanData_0 > _S1385 = gSetModelInstances_gOceanData_0[_S1379];
    float cosine_11 = dot(_S1381, _S1384);
    float _S1386 = OceanPurePhase_0(cosine_11);
    float _S1387 = OceanParticlePhaseSeen_0(cosine_11);
    float _S1388 = _S1381.y;
    float up_2 = _S1384.y;
    bool _S1389 = up_2 > 0.0f;
    float _S1390;
    if(_S1389)
    {
        _S1390 = _S1383 / up_2;
    }
    else
    {
        _S1390 = 0.0f;
    }
    float3 _S1391 = (float3)0.0f;
    uint it_1 = 0U;
    float3 light_26 = _S1391;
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
        float3 optics_1 = OceanSeenOptics_0(_S1385[_S1380].waterOptics_0[it_1].xyz);
        float _S1392 = optics_1.x;
        float _S1393 = optics_1.z;
        float scattering_2 = _S1392 * optics_1.y * (_S1393 * _S1386 + (1.0f - _S1393) * _S1387);
        float down_0 = _S1392 * _S1383 / _S1388;
        float rate_4 = _S1392 * (1.0f - up_2 / _S1388);
        float sum_3;
        if(_S1389)
        {
            float gap_1 = rate_4 * _S1390;
            if((abs(gap_1)) < 0.0010000000474974513f)
            {
                sum_3 = exp(- down_0) * _S1390 * (1.0f - 0.5f * gap_1);
            }
            else
            {
                sum_3 = (exp(- down_0) - exp(- _S1392 * _S1390)) / rate_4;
            }
        }
        else
        {
            sum_3 = exp(- down_0) / rate_4;
        }
        float3 light_27 = light_26 + _S1385[_S1380].waterRgb_0[it_1].xyz * (scattering_2 * sum_3);
        it_1 = it_1 + 1U;
        light_26 = light_27;
    }
    return max(light_26 * _S1382, _S1391);
}

float3 OceanWaterLight_0(uint _S1394, int _S1395, int _S1396, float _S1397, float3 _S1398)
{
    float3 _S1399 = OceanDiffuseLight_0(_S1394, _S1395, _S1396, 1U, _S1397, _S1398);
    LightData_0 sun_3;
    float3 toLight_16;
    bool _S1400 = OceanAirLight_0(sun_3, toLight_16);
    if(!_S1400)
    {
        return _S1399;
    }
    float2 across_8 = toLight_16.xz / 1.3400000333786011f;
    float bent_1 = sqrt(max(1.0f - dot(across_8, across_8), 9.99999997475242708e-07f));
    return _S1399 + sun_3.intensity_0.xyz * OceanBeamSeen_0(_S1394, _S1395, float3(across_8.x, bent_1, across_8.y), OceanLightMean_0(toLight_16.y) / bent_1, _S1397, _S1398);
}

void OceanWaterAlong_0(uint _S1401, int _S1402, float2 _S1403, uint _S1404, float _S1405, out float3 _S1406, out float3 _S1407)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1408 = gSetModelInstances_gAerialPerspectiveData_0[_S1401];
    uint _S1409 = gPushConstants_0.frameIndex_0;
    float nearTransmittance_0;
    FogVolumeAt_0(_S1401, _S1402, _S1403, _S1404, _S1405, _S1406, nearTransmittance_0);
    _S1407 = OceanWaterLeft_0(_S1409, int(0), _S1405);
    uint _S1410 = min(_S1404, 3U);
    float4 _S1411 = _S1408[_S1402].fogReach_0;
    if(_S1405 <= (_S1408[_S1402].fogReach_0[_S1410]))
    {
        return;
    }
    float3 _S1412 = OceanWaterLeft_0(_S1409, int(0), _S1411[_S1410]);
    if(!any(_S1412 > 9.9999997473787516e-05f))
    {
        return;
    }
    float3 _S1413 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1404, _S1403 * 2.0f - 1.0f);
    _S1406 = _S1406 + _S1412 * OceanWaterLight_0(_S1409, int(0), int(0), max(OceanDepthAt_0(_S1409, int(0), gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1404].eyePosition_0.xyz + _S1413 * (_S1411[_S1410] / _S1408[_S1402].metersPerUnit_1), false), 0.0f), _S1413) * (1.0f - OceanWaterLeft_0(_S1409, int(0), _S1405 - _S1411[_S1410]));
    return;
}

float AerialPerspectiveRise_0(uint _S1414, uint _S1415, float2 _S1416)
{
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S1414][_S1415].inverseViewProjection_1, float4(_S1416, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S1414][_S1415].inverseViewProjection_1, float4(_S1416, 0.0f, 1.0f));
    return farPoint_1.y * nearPoint_1.w - nearPoint_1.y * farPoint_1.w;
}

AerialPerspectiveTaps_0 AerialPerspectiveTapsAt_0(uint _S1417, int _S1418, float2 _S1419, uint _S1420, float _S1421, uint _S1422)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1423 = gSetModelInstances_gAerialPerspectiveData_0[_S1417];
    float2 cells_2 = float2(160.0f, 90.0f);
    float _S1424 = float(_S1422);
    float2 size_11 = cells_2 / _S1424;
    uint sliceCount_3 = 64U / _S1422;
    float w_1 = (float(_S1420 * sliceCount_3) + min(_S1421 / _S1424, float(sliceCount_3 - 1U)) + 0.5f) / float(sliceCount_3 * max(_S1423[_S1418].viewCount_1, 1U));
    float2 cell_4 = clamp((_S1419 * cells_2 - 0.5f) / _S1424, (float2)0.0f, size_11 - 1.0f);
    AerialPerspectiveTaps_0 taps_1;
    taps_1.uvw_1[int(0)] = float3((cell_4 + 0.5f) / size_11, w_1);
    taps_1.weights_4 = float4(1.0f, 0.0f, 0.0f, 0.0f);
    taps_1.count_6 = 1U;
    uint _S1425 = gPushConstants_0.frameIndex_0;
    bool _S1426 = (AerialPerspectiveRise_0(gPushConstants_0.frameIndex_0, _S1420, _S1419 * 2.0f - 1.0f)) >= 0.0f;
    float2 _S1427 = min(floor(cell_4), size_11 - 2.0f);
    float2 f_8 = cell_4 - _S1427;
    float _S1428 = f_8.x;
    float _S1429 = 1.0f - _S1428;
    float _S1430 = f_8.y;
    float _S1431 = 1.0f - _S1430;
    float4 weights_5 = float4(_S1429 * _S1431, _S1428 * _S1431, _S1429 * _S1430, _S1428 * _S1430);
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
        float2 at_27 = _S1427 + float2(float(tapIt_3 & 1U), float(tapIt_3 >> 1U));
        uvw_2[tapIt_3] = float3((at_27 + 0.5f) / size_11, w_1);
        if(((AerialPerspectiveRise_0(_S1425, _S1420, (at_27 * _S1424 + 0.5f) / cells_2 * 2.0f - 1.0f)) >= 0.0f) != _S1426)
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

void AerialPerspectiveAirAt_0(uint _S1432, int _S1433, float2 _S1434, uint _S1435, float3 _S1436, float3 _S1437, float _S1438, out float3 _S1439, out float3 _S1440)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1441 = gSetModelInstances_gAerialPerspectiveData_0[_S1432];
    _S1439 = (float3)0.0f;
    _S1440 = (float3)1.0f;
    if((_S1441[_S1433].skyAir_0) == 0U)
    {
        return;
    }
    float _S1442 = _S1438 * _S1441[_S1433].metersPerUnit_1;
    AerialPerspectiveTaps_0 _S1443 = AerialPerspectiveTapsAt_0(_S1432, _S1433, _S1434, _S1435, AerialPerspectiveSlice_0(_S1442), 2U);
    _S1439 = AerialPerspectiveRead_0(2U, _S1443);
    _S1440 = SkyTransmittanceAlong_0(6360.0f + AerialPerspectiveAltitude_0(_S1432, _S1433, _S1436.y), _S1437.y, _S1442 * 0.0010000000474974513f, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x);
    return;
}

float FogWayBetween_0(uint _S1444, int _S1445, float3 _S1446, float _S1447, float _S1448, out float _S1449, out float _S1450)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1451 = gSetModelInstances_gAerialPerspectiveData_0[_S1444];
    _S1449 = 0.0f;
    _S1450 = 0.0f;
    bool _S1452;
    if((_S1451[_S1445].enabled_2) == 0U)
    {
        _S1452 = true;
    }
    else
    {
        _S1452 = (_S1451[_S1445].fog_0.x) <= 0.0f;
    }
    if(_S1452)
    {
        _S1452 = true;
    }
    else
    {
        _S1452 = !(_S1448 > 0.0f);
    }
    if(_S1452)
    {
        return 0.0f;
    }
    float _S1453 = AerialPerspectiveAltitude_0(_S1444, _S1445, _S1447);
    float _S1454 = 6360.0f + _S1453;
    float farAltitude_0 = length(float3(0.0f, _S1454, 0.0f) + _S1446 * (_S1448 * 0.0010000000474974513f)) - 6360.0f;
    float lowest_1;
    bool sky_2;
    float _S1455 = FogDepthAlongDirection_0(_S1444, _S1445, _S1446, _S1453, lowest_1, sky_2);
    float farLowest_0;
    float _S1456 = FogDepthAlongDirection_0(_S1444, _S1445, _S1446, farAltitude_0, farLowest_0, sky_2);
    float _S1457 = max(_S1455 - _S1456, 0.0f);
    float fall_3 = - _S1446.y;
    float over_1;
    if(fall_3 > 0.0f)
    {
        over_1 = _S1454 * fall_3 * 1000.0f;
    }
    else
    {
        over_1 = 0.0f;
    }
    if(over_1 > 0.0f)
    {
        _S1452 = _S1448 > over_1;
    }
    else
    {
        _S1452 = false;
    }
    float least_2;
    float at_28;
    if(_S1452)
    {
        least_2 = lowest_1;
        at_28 = over_1;
    }
    else
    {
        if(farAltitude_0 < _S1453)
        {
            least_2 = farAltitude_0;
            at_28 = _S1448;
        }
        else
        {
            least_2 = _S1453;
            at_28 = 0.0f;
        }
    }
    float _S1458 = _S1457 / max(FogExtinction_1(_S1444, _S1445, least_2), 9.999999960041972e-13f) * 1000.0f;
    _S1449 = _S1458;
    float half_1 = 0.5f * min(_S1458, _S1448);
    _S1450 = clamp(at_28, half_1, _S1448 - half_1);
    return _S1457;
}

void FogLightAlong_0(uint _S1459, int _S1460, float3 _S1461, float _S1462, float _S1463, float _S1464, out float3 _S1465, out float3 _S1466)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1467 = gSetModelInstances_gAerialPerspectiveData_0[_S1459];
    _S1465 = (float3)0.0f;
    _S1466 = (float3)1.0f;
    if(!(_S1463 > 0.0f))
    {
        return;
    }
    float _S1468 = AerialPerspectiveAltitude_0(_S1459, _S1460, _S1462);
    float _S1469 = - _S1463;
    float through_8 = exp(_S1469);
    float fall_4 = - _S1461.y;
    float muSun_0 = _S1467[_S1460].sun_0.y;
    bool _S1470;
    if(fall_4 > 0.0f)
    {
        _S1470 = muSun_0 > 0.0f;
    }
    else
    {
        _S1470 = false;
    }
    if(_S1470)
    {
        _S1470 = _S1463 > 9.9999997473787516e-05f;
    }
    else
    {
        _S1470 = false;
    }
    float sunShare_0;
    if(_S1470)
    {
        float deeper_0 = 1.0f + fall_4 / muSun_0;
        sunShare_0 = (1.0f - exp(_S1469 * deeper_0)) / (deeper_0 * (1.0f - through_8));
    }
    else
    {
        sunShare_0 = 1.0f;
    }
    _S1465 = _S1467[_S1460].fogScattering_0.xyz * (FogSunToward_0(_S1459, _S1460, _S1461, _S1468, _S1464) * sunShare_0 + FogAroundShaded_0(int(0), _S1461, _S1467[_S1460].fogForwardShare_0, _S1464)) * (1.0f - through_8);
    _S1466 = (float3)through_8;
    return;
}

void AerialPerspectiveAt_0(uint _S1471, int _S1472, float2 _S1473, uint _S1474, float _S1475, out float3 _S1476, out float3 _S1477)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1478 = gSetModelInstances_gAerialPerspectiveData_0[_S1471];
    float _S1479 = _S1478[_S1472].metersPerUnit_1;
    float meters_3 = _S1475 * _S1478[_S1472].metersPerUnit_1;
    if(OceanWaterInVolume_0(_S1471, _S1472, _S1474))
    {
        OceanWaterAlong_0(_S1471, _S1472, _S1473, _S1474, meters_3, _S1476, _S1477);
        return;
    }
    float3 fogLight_3;
    float fogTransmittance_2;
    FogVolumeAt_0(_S1471, _S1472, _S1473, _S1474, meters_3, fogLight_3, fogTransmittance_2);
    float reach_5;
    if((_S1478[_S1472].fogVolume_0) != 0U)
    {
        reach_5 = _S1478[_S1472].fogReach_0[min(_S1474, 3U)];
    }
    else
    {
        reach_5 = 0.0f;
    }
    if(reach_5 > 0.0f)
    {
        float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1474].eyePosition_0.xyz;
        float3 _S1480 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1474, _S1473 * 2.0f - 1.0f);
        AerialPerspectiveAirAt_0(_S1471, _S1472, _S1473, _S1474, eye_0, _S1480, min(meters_3, reach_5) / _S1479, _S1476, _S1477);
        if(meters_3 > reach_5)
        {
            float3 farAirLight_0;
            float3 farAirTransmittance_0;
            AerialPerspectiveAirAt_0(_S1471, _S1472, _S1473, _S1474, eye_0, _S1480, _S1475, farAirLight_0, farAirTransmittance_0);
            float y_4 = eye_0.y + _S1480.y * (reach_5 / _S1479);
            float _S1481 = meters_3 - reach_5;
            float way_2;
            float middle_0;
            float _S1482 = FogWayBetween_0(_S1471, _S1472, _S1480, y_4, _S1481, way_2, middle_0);
            float wayShare_0 = saturate(way_2 / 1000.0f);
            float3 point_7 = eye_0 + _S1480 * ((reach_5 + middle_0) / _S1479);
            float _S1483 = CloudShaftAt_0(_S1471, _S1472, point_7, _S1478[_S1472].sun_0.xyz);
            uint _S1484 = _S1478[_S1472].shaftLight_0;
            float sunShade_0;
            if((_S1478[_S1472].shaftLight_0) != 4294967295U)
            {
                float _S1485 = AerialPerspectiveShadow_0(_S1484, point_7);
                sunShade_0 = _S1483 * _S1485;
            }
            else
            {
                sunShade_0 = _S1483;
            }
            if(wayShare_0 > 0.0f)
            {
                sunShade_0 = lerp(sunShade_0, BackdropShadowsAt_0(_S1473, _S1474).w, wayShare_0);
            }
            float3 pastFogLight_0;
            float3 pastFogTransmittance_0;
            FogLightAlong_0(_S1471, _S1472, _S1480, y_4, _S1482, sunShade_0, pastFogLight_0, pastFogTransmittance_0);
            float3 _S1486 = (float3)9.99999997475242708e-07f;
            float3 pastLight_0;
            float3 pastTransmittance_0;
            FogWithAir_0(pastFogLight_0, _S1482, saturate(way_2 / _S1481), max(farAirLight_0 - _S1476, (float3)0.0f) / max(_S1477, _S1486), saturate(farAirTransmittance_0 / max(_S1477, _S1486)), pastLight_0, pastTransmittance_0);
            _S1476 = _S1476 + _S1477 * pastLight_0;
            _S1477 = _S1477 * pastTransmittance_0;
        }
    }
    else
    {
        AerialPerspectiveTaps_0 _S1487 = AerialPerspectiveTapsAt_0(_S1471, _S1472, _S1473, _S1474, AerialPerspectiveSlice_0(meters_3), 1U);
        _S1476 = AerialPerspectiveRead_0(0U, _S1487);
        _S1477 = AerialPerspectiveRead_0(1U, _S1487);
    }
    _S1476 = fogLight_3 + fogTransmittance_2 * _S1476;
    _S1477 = _S1477 * fogTransmittance_2;
    return;
}

bool TracedScreenSeen_0(float3 position_49, float3 normal_42, float3 direction_30, uint materialIndex_0, out float3 radiance_12)
{
    float3 _S1488 = (float3)0.0f;
    radiance_12 = _S1488;
    StructuredBuffer<ViewData_0 > _S1489 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1490 = gShadingViewId_0;
    uint _S1491 = gSetMaterial_gMaterialData_0[materialIndex_0].flags_0;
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
    if((_S1491 & 544U) != 0U)
    {
        alpha_3 = 0.0f;
    }
    else
    {
        alpha_3 = gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0 * gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0;
    }
    float _S1492;
    if(metal_0)
    {
        _S1492 = 0.035000000149011612f;
    }
    else
    {
        _S1492 = 0.51999998092651367f;
    }
    float3 _S1493 = _S1489[_S1490].eyePosition_0.xyz;
    if((dot(direction_30, normalize(position_49 - _S1493))) < (cos(max(alpha_3, _S1492))))
    {
        return false;
    }
    float4 clip_21 = mul(_S1489[_S1490].viewProjection_1, float4(position_49, 1.0f));
    float _S1494 = clip_21.w;
    if(_S1494 <= 0.0f)
    {
        return false;
    }
    float2 local_6 = clip_21.xy / _S1494 * 0.5f + 0.5f;
    float2 _S1495 = _S1489[_S1490].viewport_0.zw;
    float2 _S1496 = _S1489[_S1490].viewport_0.xy;
    float2 at_29 = local_6 * _S1495 + _S1496;
    if(any(at_29 < _S1496))
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = any(at_29 >= (_S1496 + _S1495));
    }
    if(metal_0)
    {
        return false;
    }
    int3 texel_4 = int3(int2(at_29), int(0));
    float2 seen_8 = gSetGlobalTextures_gTextures_0[114U].Load(texel_4).xy;
    float expected_0 = distance(_S1493, position_49);
    float _S1497 = seen_8.x;
    if(_S1497 < 0.0f)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (abs(_S1497 - expected_0)) > (0.0099999997764825821f * expected_0);
    }
    if(metal_0)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (dot(EmitterUnpackNormal_0(seen_8.y), normal_42)) < 0.89999997615814209f;
    }
    if(metal_0)
    {
        return false;
    }
    float4 copied_0 = gSetGlobalTextures_gTextures_0[13U].Load(texel_4);
    radiance_12 = TransmissionDecompress_0(copied_0.xyz, _S1489[_S1490].exposure_1);
    uint _S1498 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        float3 airLight_3;
        float3 airTransmittance_1;
        AerialPerspectiveAt_0(_S1498, int(0), local_6, gShadingViewId_0, expected_0, airLight_3, airTransmittance_1);
        radiance_12 = max(radiance_12 - copied_0.w * airLight_3, _S1488) / max(airTransmittance_1, (float3)9.99999997475242708e-07f);
    }
    return true;
}

void SurfaceUnderSpecular_0(inout Surface_0 surface_13, float3 specular_4)
{
    float3 _S1499 = 1.0f - specular_4;
    surface_13.diffuseColor_0 = surface_13.diffuseColor_0 * _S1499;
    surface_13.diffuseTransmissionColor_0 = surface_13.diffuseTransmissionColor_0 * _S1499;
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

uint2 TracedLightRange_0(float3 position_50, out bool cells_3)
{
    uint frameIndex_13 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_17 = GiClip_0(0U);
    bool _S1500 = (gi_17.enabled_1) != 0U;
    cells_3 = _S1500;
    if(!_S1500)
    {
        return uint2(0U, gPushConstants_0.lightCount_0);
    }
    uint clipIt_4 = 0U;
    for(;;)
    {
        uint _S1501 = clipIt_4 + 1U;
        if(_S1501 < (gi_17.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_4);
        if(all((abs(position_50 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_4 = _S1501;
    }
    GiData_0 gi_18 = GiClip_0(clipIt_4);
    float3 _S1502 = float3(GiLevelSize_0(gi_18, 0U));
    uint3 _S1503 = min(uint3(clamp((position_50 - gi_18.volumeOrigin_0.xyz) / gi_18.volumeOrigin_0.w, (float3)0.0f, _S1502 - 0.0010000000474974513f) / _S1502 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_13].Load(gi_18.lightCellFirst_0 + (_S1503.z * 16U + _S1503.y) * 16U + _S1503.x);
}

float3 LightMirror_0(uint lightIndex_9, LightData_0 light_28, float3 position_51, float3 geometryNormal_12, out float3 toMirror_0, out float3 unfocused_3, out float swing_3)
{
    toMirror_0 = float3(0.0f, -1.0f, 0.0f);
    float3 _S1504 = (float3)0.0f;
    unfocused_3 = _S1504;
    swing_3 = 0.0f;
    if(Skipped_0(12288U))
    {
        return _S1504;
    }
    uint _S1505 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1506 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    bool _S1507;
    if((_S1506[int(0)].present_0) == 0U)
    {
        _S1507 = true;
    }
    else
    {
        _S1507 = (_S1506[int(0)].lightSideCount_0) < 2U;
    }
    if(_S1507)
    {
        _S1507 = true;
    }
    else
    {
        _S1507 = lightIndex_9 != (_S1506[int(0)].light_0);
    }
    if(_S1507)
    {
        return _S1504;
    }
    float over_2 = - LightWaterDepth_0(_S1505, int(0), position_51);
    if(!(over_2 > 0.0f))
    {
        return _S1504;
    }
    float metersPerUnit_4 = gPushConstants_0.metersPerUnit_0;
    float3 toLight_17;
    float falloff_1 = LightFalloff_0(light_28, position_51, toLight_17);
    toMirror_0 = float3(toLight_17.x, - toLight_17.y, toLight_17.z);
    if(falloff_1 <= 0.0f)
    {
        _S1507 = true;
    }
    else
    {
        _S1507 = (dot(geometryNormal_12, toMirror_0)) <= 0.0f;
    }
    if(_S1507)
    {
        return _S1504;
    }
    float2 place_14 = position_51.xz * metersPerUnit_4;
    float outside_0;
    if((OceanLightHeld_0(_S1505, int(0), lightIndex_9, 1U, place_14, over_2)) < 1.0f)
    {
        float3 sea_4 = position_51 + toMirror_0 * (over_2 / (toLight_17.y * metersPerUnit_4));
        ShadowMapPlace_0 mapPlace_0;
        if((gPushConstants_0.shadows_0) != 0U)
        {
            uint _S1508 = PlaceInShadowMap_0(lightIndex_9, light_28, sea_4, float3(0.0f, 1.0f, 0.0f), toLight_17, mapPlace_0);
            _S1507 = _S1508 == 0U;
        }
        else
        {
            _S1507 = false;
        }
        if(_S1507)
        {
            float _S1509 = ShadowMapFilter_0(mapPlace_0.uv_8, mapPlace_0.depth_8);
            outside_0 = _S1509;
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
    float _S1510 = OceanLightFocusing_0(_S1505, int(0), lightIndex_9, 1U, place_14, over_2, geometryNormal_12.xz, rest_1, swing_3);
    float3 _S1511 = (float3)(falloff_1 * OceanFresnelIn_0(toLight_17.y));
    unfocused_3 = _S1511;
    return _S1511 * (_S1510 + (outside_0 - 1.0f) * rest_1);
}

float3 LightMirror_1(uint lightIndex_10, LightData_0 light_29, float3 position_52, float3 geometryNormal_13, out float3 toMirror_1)
{
    float3 unfocused_4;
    float swing_4;
    float3 _S1512 = LightMirror_0(lightIndex_10, light_29, position_52, geometryNormal_13, toMirror_1, unfocused_4, swing_4);
    return _S1512;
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
    float _S1513;
    if(sum_4 > 0.0f)
    {
        _S1513 = 0.5f / sum_4;
    }
    else
    {
        _S1513 = 0.0f;
    }
    return _S1513;
}

float DistributionGgx_0(float nDotH_1, float alpha_4)
{
    float alpha2_0 = alpha_4 * alpha_4;
    float d_15 = nDotH_1 * nDotH_1 * (alpha2_0 - 1.0f) + 1.0f;
    return alpha2_0 / (3.1415927410125732f * d_15 * d_15);
}

float VisibilitySmithGgxCorrelated_0(float nDotL_4, float nDotV_4, float alpha_5)
{
    float alpha2_1 = alpha_5 * alpha_5;
    float _S1514 = 1.0f - alpha2_1;
    float sum_5 = nDotL_4 * sqrt(nDotV_4 * nDotV_4 * _S1514 + alpha2_1) + nDotV_4 * sqrt(nDotL_4 * nDotL_4 * _S1514 + alpha2_1);
    float _S1515;
    if(sum_5 > 0.0f)
    {
        _S1515 = 0.5f / sum_5;
    }
    else
    {
        _S1515 = 0.0f;
    }
    return _S1515;
}

float3 BaseLobe_0(Surface_0 surface_15, float3 view_43, float3 toLight_18, float nDotL_5)
{
    float _S1516 = surface_15.roughness_11;
    float _S1517 = max(_S1516 * _S1516, 0.0010000000474974513f);
    float _S1518 = max(dot(surface_15.normal_29, view_43), 9.9999997473787516e-05f);
    float3 halfway_1 = normalize(toLight_18 + view_43);
    float nDotH_2 = saturate(dot(surface_15.normal_29, halfway_1));
    float3 fresnel_0 = lerp(SpecularFresnel_0(surface_15, saturate(dot(view_43, halfway_1))), surface_15.iridescenceFresnel_0, (float3)surface_15.iridescence_1);
    float3 diffuse_2 = (1.0f - surface_15.diffuseTransmission_1) * (1.0f - surface_15.sea_3) * surface_15.diffuseColor_0 / 3.1415927410125732f;
    float3 specular_5;
    if((surface_15.seaFoam_0) > 0.0f)
    {
        float2 alphas_3 = (float2)_S1517;
        float3 _S1519 = float3(sqrt(max(1.0f - nDotH_2 * nDotH_2, 0.0f)), 0.0f, nDotH_2);
        float3 _S1520 = float3(sqrt(max(1.0f - _S1518 * _S1518, 0.0f)), 0.0f, _S1518);
        float3 _S1521 = float3(sqrt(max(1.0f - nDotL_5 * nDotL_5, 0.0f)), 0.0f, nDotL_5);
        float3 l_0;
        float3 h_3;
        if((surface_15.anisotropy_2) > 0.0f)
        {
            alphas_3[int(0)] = lerp(_S1517, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);
            float3 _S1522 = float3(dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), nDotH_2);
            float3 _S1523 = float3(dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), nDotL_5);
            specular_5 = float3(dot(surface_15.anisotropyT_0, view_43), dot(surface_15.anisotropyB_0, view_43), _S1518);
            l_0 = _S1523;
            h_3 = _S1522;
        }
        else
        {
            specular_5 = _S1520;
            l_0 = _S1521;
            h_3 = _S1519;
        }
        float _S1524 = OceanLobeSeen_0(alphas_3, specular_5);
        float _S1525 = OceanLobeSeen_0(max(alphas_3, (float2)sqrt(2.0f * gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].slopeVariance_0)), l_0);
        bool _S1526;
        if(_S1524 > 0.0f)
        {
            _S1526 = _S1525 > 0.0f;
        }
        else
        {
            _S1526 = false;
        }
        float both_2;
        if(_S1526)
        {
            both_2 = 1.0f / (1.0f / _S1524 + 1.0f / _S1525 - 1.0f);
        }
        else
        {
            both_2 = 0.0f;
        }
        specular_5 = fresnel_0 * OceanLobeDistribution_0(alphas_3, h_3) * both_2 / (4.0f * max(nDotL_5, 9.9999997473787516e-05f) * _S1518);
    }
    else
    {
        if((surface_15.anisotropy_2) > 0.0f)
        {
            float alphaT_3 = lerp(_S1517, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);
            specular_5 = fresnel_0 * DistributionGgxAnisotropic_0(nDotH_2, dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), alphaT_3, _S1517) * VisibilityGgxAnisotropic_0(nDotL_5, _S1518, dot(surface_15.anisotropyT_0, view_43), dot(surface_15.anisotropyB_0, view_43), dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), alphaT_3, _S1517);
        }
        else
        {
            specular_5 = fresnel_0 * DistributionGgx_0(nDotH_2, _S1517) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S1518, _S1517);
        }
    }
    return diffuse_2 + specular_5 * SpecularEnergyCompensation_0(surface_15.f0_4, EnvironmentBrdfTerms_0(surface_15.roughness_11, _S1518));
}

float ShadowOccluder_0(float3 origin_16, float3 direction_31, float tmax_7, bool moving_4)
{
    BvhHit_0 _S1527 = BvhTraceScene_0(origin_16, direction_31, tmax_7, true, moving_4);
    float _S1528;
    if(BvhHitSomething_0(_S1527))
    {
        _S1528 = _S1527.t_0;
    }
    else
    {
        _S1528 = -1.0f;
    }
    return _S1528;
}

float3 LightWater_1(uint lightIndex_11, LightData_0 light_30, float3 position_53, float3 geometryNormal_14, inout float3 toLight_19, float3 shadow_6)
{
    float3 unfocused_5;
    float swing_5;
    float3 _S1529 = LightWater_0(lightIndex_11, light_30, position_53, geometryNormal_14, toLight_19, shadow_6, unfocused_5, swing_5);
    return _S1529;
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

float3 TracedEmitterSeen_0(float3 position_54, float3 normal_43, out bool hidden_3)
{
    hidden_3 = false;
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    StructuredBuffer<ViewData_0 > _S1530 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1531 = gShadingViewId_0;
    float4 clip_22 = mul(_S1530[_S1531].viewProjection_1, float4(position_54, 1.0f));
    float _S1532 = clip_22.w;
    if(_S1532 <= 0.0f)
    {
        return (float3)-1.0f;
    }
    float2 _S1533 = _S1530[_S1531].viewport_0.zw;
    float2 _S1534 = _S1530[_S1531].viewport_0.xy;
    float2 at_30 = (clip_22.xy / _S1532 * 0.5f + 0.5f) * _S1533 + _S1534;
    bool _S1535;
    if(any(at_30 < _S1534))
    {
        _S1535 = true;
    }
    else
    {
        _S1535 = any(at_30 >= (_S1534 + _S1533));
    }
    if(_S1535)
    {
        return (float3)-1.0f;
    }
    int2 _S1536 = int2(at_30);
    uint current_0 = (data_0.frame_0) & 1U;
    int3 _S1537 = int3(_S1536, int(0));
    float2 seen_9 = gSetGlobalTextures_gTextures_0[71U + current_0].Load(_S1537).xy;
    float expected_1 = distance(_S1530[_S1531].eyePosition_0.xyz, position_54);
    float _S1538 = seen_9.x;
    if(_S1538 < 0.0f)
    {
        _S1535 = true;
    }
    else
    {
        _S1535 = (abs(_S1538 - expected_1)) > (0.0099999997764825821f * expected_1);
    }
    if(_S1535)
    {
        _S1535 = true;
    }
    else
    {
        _S1535 = (dot(EmitterUnpackNormal_0(seen_9.y), normal_43)) < 0.89999997615814209f;
    }
    hidden_3 = _S1535;
    if(_S1535)
    {
        return (float3)-1.0f;
    }
    float4 light_31 = gSetGlobalTextures_gTextures_0[47U + current_0].Load(_S1537);
    float3 _S1539;
    if((light_31.w) >= 0.0f)
    {
        _S1539 = light_31.xyz + EmitterCausticsAt_0(_S1536);
    }
    else
    {
        _S1539 = (float3)-1.0f;
    }
    return _S1539;
}

bool GiKeptInside_0(uint2 kept_14)
{
    return ((kept_14.y) & 16777215U) == 16777215U;
}

float3 TracedEmitterKeptIn_0(GiClipView_0 clip_23, bool moves_1, float3 position_55, float3 normal_44, float3 geometryNormal_15, out float weights_6)
{
    uint3 _S1540 = clip_23.volumeSize_1.xyz;
    float3 along_8 = abs(geometryNormal_15);
    float _S1541 = along_8.x;
    float _S1542 = along_8.y;
    bool _S1543;
    if(_S1541 >= _S1542)
    {
        _S1543 = _S1541 >= (along_8.z);
    }
    else
    {
        _S1543 = false;
    }
    int _S1544 = int(_S1543);
    if(_S1542 > _S1541)
    {
        _S1543 = _S1542 >= (along_8.z);
    }
    else
    {
        _S1543 = false;
    }
    int _S1545 = int(_S1543);
    float _S1546 = along_8.z;
    if(_S1546 > _S1541)
    {
        _S1543 = _S1546 > _S1542;
    }
    else
    {
        _S1543 = false;
    }
    int _S1547 = int(_S1543);
    int3 axis_3 = int3(_S1544, _S1545, _S1547);
    int3 _S1548 = axis_3 * sign(geometryNormal_15);
    int3 acrossA_0;
    if(_S1544 != int(0))
    {
        acrossA_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossA_0 = int3(int(1), int(0), int(0));
    }
    int3 acrossB_0;
    if(_S1547 != int(0))
    {
        acrossB_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossB_0 = int3(int(0), int(0), int(1));
    }
    float3 coordinate_9 = (position_55 - clip_23.volumeOrigin_1.xyz) / clip_23.volumeOrigin_1.w - geometryNormal_15 * 0.05000000074505806f;
    float3 tap_3 = coordinate_9 - 0.5f;
    float3 _S1549 = floor(tap_3);
    int3 _S1550 = int3(_S1549) * (int(1) - axis_3) + int3(floor(coordinate_9)) * axis_3;
    float3 _S1551 = tap_3 - _S1549;
    float _S1552 = dot(_S1551, float3(acrossA_0));
    float _S1553 = dot(_S1551, float3(acrossB_0));
    float3 _S1554 = (float3)0.0f;
    weights_6 = 0.0f;
    uint columnIt_0 = 0U;
    float3 light_32 = _S1554;
    for(;;)
    {
        if(columnIt_0 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S1555 = columnIt_0 & 1U;
        float _S1556;
        if(_S1555 != 0U)
        {
            _S1556 = _S1552;
        }
        else
        {
            _S1556 = 1.0f - _S1552;
        }
        float _S1557;
        if((columnIt_0 & 2U) != 0U)
        {
            _S1557 = _S1553;
        }
        else
        {
            _S1557 = 1.0f - _S1553;
        }
        float weight_5 = _S1556 * _S1557;
        float3 light_33;
        if(weight_5 <= 0.0f)
        {
            light_33 = light_32;
            columnIt_0 = columnIt_0 + 1U;
            light_32 = light_33;
            continue;
        }
        int3 _S1558 = _S1550 + acrossA_0 * int(_S1555) + acrossB_0 * int(columnIt_0 >> int(1));
        uint tryIt_0 = 0U;
        int3 at_31 = _S1558;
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
                _S1543 = true;
            }
            else
            {
                _S1543 = any(at_31 >= int3(_S1540));
            }
            if(_S1543)
            {
                int3 at_32 = at_31 + _S1548;
                tryIt_0 = tryIt_0 + 1U;
                at_31 = at_32;
                continue;
            }
            uint index_10 = clip_23.voxelFirst_1 + GiVoxelIndex_0(uint3(at_31), _S1540);
            GiVoxel_0 voxel_17 = gSetModelInstances_gGiVoxels_0[index_10];
            bool _S1559;
            if(((gSetModelInstances_gGiVoxels_0[index_10].albedo_0) >> int(24)) == 0U)
            {
                _S1559 = true;
            }
            else
            {
                _S1559 = (dot(GiVoxelNormal_0(voxel_17.normal_0), geometryNormal_15)) < 0.5f;
            }
            if(_S1559)
            {
                int3 at_32 = at_31 + _S1548;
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
            bool _S1560;
            if(still_0)
            {
                _S1560 = !GiKeptInside_0(kept_16);
            }
            else
            {
                _S1560 = false;
            }
            if(_S1560)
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
        light_32 = _S1554;
    }
    return light_32;
}

float3 TracedEmitterKept_0(float3 position_56, float3 normal_45, float3 geometryNormal_16, out bool found_3)
{
    found_3 = false;
    GiData_0 gi_19 = GiClip_0(0U);
    if((gi_19.enabled_1) == 0U)
    {
        return (float3)0.0f;
    }
    bool _S1561 = (gi_19.moving_0) != 0U;
    float3 _S1562 = (float3)0.0f;
    uint clipIt_5 = 0U;
    float remaining_2 = 1.0f;
    float3 light_35 = _S1562;
    float covered_2 = 0.0f;
    for(;;)
    {
        bool _S1563;
        if(clipIt_5 < (gi_19.clipCount_0))
        {
            _S1563 = remaining_2 > 0.0f;
        }
        else
        {
            _S1563 = false;
        }
        if(_S1563)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_24 = GiClipViewAt_0(clipIt_5);
        float weight_6 = GiClipWeight_0(clip_24, position_56);
        if(weight_6 <= 0.0f)
        {
            clipIt_5 = clipIt_5 + 1U;
            continue;
        }
        float share_14 = remaining_2 * weight_6;
        float remaining_3 = remaining_2 - share_14;
        float weights_7;
        float3 kept_17 = TracedEmitterKeptIn_0(clip_24, _S1561, position_56, normal_45, geometryNormal_16, weights_7);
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
    bool _S1564 = covered_2 > 0.0f;
    found_3 = _S1564;
    if(_S1564)
    {
        light_35 = light_35 / covered_2;
    }
    else
    {
        light_35 = _S1562;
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
    float _S1565 = extent_1.x;
    float _S1566 = extent_1.y;
    bool _S1567;
    if(_S1565 >= _S1566)
    {
        _S1567 = _S1565 >= (extent_1.z);
    }
    else
    {
        _S1567 = false;
    }
    uint axis_4;
    if(_S1567)
    {
        axis_4 = 0U;
    }
    else
    {
        if(_S1566 >= (extent_1.z))
        {
            axis_4 = 1U;
        }
        else
        {
            axis_4 = 2U;
        }
    }
    uint _S1568 = axis_4 * 2U;
    if((normal_46[axis_4]) < 0.0f)
    {
        axis_4 = 1U;
    }
    else
    {
        axis_4 = 0U;
    }
    return _S1568 + axis_4;
}

float3 ViewRay_1(uint _S1569, int _S1570, float2 _S1571)
{
    float4 nearPoint_2 = mul(gSetView_gViewData_0[_S1569][_S1570].inverseViewProjection_1, float4(_S1571, 1.0f, 1.0f));
    float4 farPoint_2 = mul(gSetView_gViewData_0[_S1569][_S1570].inverseViewProjection_1, float4(_S1571, 0.0f, 1.0f));
    return normalize(farPoint_2.xyz * nearPoint_2.w - nearPoint_2.xyz * farPoint_2.w);
}

int EmitterCausticCellLevel_0(float3 position_57, float3 normal_47)
{
    float3 toEye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz - position_57;
    float _S1572 = max(length(toEye_0), 1.00000000317107685e-30f);
    return clamp(int(round(log2(max(_S1572 * length(ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(0.0f, 0.0f)) - ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(2.0f / gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].viewport_0.z, 0.0f))) * 2.0f * rsqrt(max(abs(dot(normal_47, toEye_0 / _S1572)), 0.0625f)), 1.00000000317107685e-30f)))), int(-120), int(120));
}

uint GiWorldMix_0(uint h_4)
{
    uint _S1573 = (h_4 ^ (h_4 >> int(16))) * 2146121005U;
    uint _S1574 = (_S1573 ^ (_S1573 >> int(15))) * 2221713035U;
    return _S1574 ^ (_S1574 >> int(16));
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
    bool _S1575;
    made_0 = false;
    EmitterData_0 data_1 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint _S1576 = data_1.causticCellCount_0 - 1U;
    uint _S1577 = EmitterCausticCellHash_0(place_17, level_12, bucket_2);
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
        uint index_11 = (_S1577 + probeIt_0) & _S1576;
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
            bool _S1578 = previous_0 == 0U;
            made_0 = _S1578;
            if(_S1578)
            {
                _S1575 = true;
            }
            else
            {
                _S1575 = previous_0 == key_0;
            }
            if(_S1575)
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
            _S1575 = age_0 > stalestAge_1;
        }
        else
        {
            _S1575 = false;
        }
        bool _S1579;
        if(_S1575)
        {
            _S1579 = age_0 > 64U;
        }
        else
        {
            _S1579 = false;
        }
        uint stalest_1;
        uint stalestStamp_1;
        if(_S1579)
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
        _S1575 = true;
    }
    else
    {
        _S1575 = stalest_0 == 4294967295U;
    }
    if(_S1575)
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

float3 EmitterCausticLevelLight_0(float3 position_58, uint bucket_3, int level_13, bool touch_0, out float weights_8, out float photons_0)
{
    EmitterData_0 data_2 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    float side_0 = (exp2((float(level_13))));
    float3 at_33 = position_58 / side_0 + 0.38196602463722229f - 0.5f;
    int3 _S1580 = int3(floor(at_33));
    float3 _S1581 = at_33 - float3(_S1580);
    float3 _S1582 = (float3)0.0f;
    weights_8 = 0.0f;
    photons_0 = 0.0f;
    uint cornerIt_6 = 0U;
    float3 total_5 = _S1582;
    for(;;)
    {
        if(cornerIt_6 < 8U)
        {
        }
        else
        {
            break;
        }
        int _S1583 = int(cornerIt_6 & 1U);
        int _S1584 = int((cornerIt_6 >> 1U) & 1U);
        int _S1585 = int(cornerIt_6 >> 2U);
        bool made_1;
        uint cell_6 = EmitterCausticCellFind_0(_S1580 + int3(_S1583, _S1584, _S1585), level_13, bucket_3, false, made_1);
        if(cell_6 == 4294967295U)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        uint age_1 = data_2.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 2U)];
        float area_0 = asfloat(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 7U)]);
        bool _S1586;
        if(age_1 == 0U)
        {
            _S1586 = true;
        }
        else
        {
            _S1586 = !(area_0 > 0.0f);
        }
        if(_S1586)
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
        float _S1587;
        if(_S1583 != int(0))
        {
            _S1587 = _S1581.x;
        }
        else
        {
            _S1587 = 1.0f - _S1581.x;
        }
        float _S1588;
        if(_S1584 != int(0))
        {
            _S1588 = _S1581.y;
        }
        else
        {
            _S1588 = 1.0f - _S1581.y;
        }
        float _S1589 = _S1587 * _S1588;
        float _S1590;
        if(_S1585 != int(0))
        {
            _S1590 = _S1581.z;
        }
        else
        {
            _S1590 = 1.0f - _S1581.z;
        }
        float _S1591 = float(age_1);
        float w_2 = _S1589 * _S1590 * saturate(max(_S1591 / 32.0f, count_7 / 16.0f));
        float3 sums_0 = _S1582;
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
        float3 total_6 = total_5 + sums_0 * (w_2 * side_0 * side_0 / (area_0 * _S1591));
        weights_8 = weights_8 + w_2;
        photons_0 = photons_0 + w_2 * count_7;
        total_5 = total_6;
        cornerIt_6 = cornerIt_6 + 1U;
    }
    if(weights_8 < 9.9999997473787516e-05f)
    {
        weights_8 = 0.0f;
        photons_0 = 0.0f;
        return _S1582;
    }
    photons_0 = photons_0 / weights_8;
    return total_5 / (weights_8 * max(data_2.causticUnit_0, 1.00000000317107685e-30f));
}

float3 EmitterCausticCellLight_0(float3 position_59, float3 normal_48, bool touch_1, int finest_0)
{
    uint _S1592 = GiWorldBucket_0(normal_48);
    int _S1593 = EmitterCausticCellLevel_0(position_59, normal_48);
    float3 _S1594 = (float3)0.0f;
    bool any_2 = false;
    float3 light_37 = _S1594;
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
        float3 here_0 = EmitterCausticLevelLight_0(position_59, _S1592, _S1593 + levelIt_0, touch_1, weights_9, photons_1);
        if(weights_9 <= 0.0f)
        {
            int missed_1 = missed_0 + int(1);
            bool _S1595;
            if(missed_1 >= int(2))
            {
                _S1595 = !any_2;
            }
            else
            {
                _S1595 = false;
            }
            if(_S1595)
            {
                break;
            }
            missed_0 = missed_1;
            levelIt_0 = levelIt_0 - int(1);
            continue;
        }
        float3 _S1596;
        if(any_2)
        {
            _S1596 = lerp(light_37, here_0, (float3)saturate((photons_1 - 8.0f) / 40.0f));
        }
        else
        {
            _S1596 = here_0;
        }
        any_2 = true;
        light_37 = _S1596;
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
    float _S1597;
    if(cosA_0 > cosB_0)
    {
        _S1597 = 1.0f;
    }
    else
    {
        _S1597 = cosA_0 * cosB_0 + sinA_0 * sinB_0;
    }
    return _S1597;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{
    float _S1598;
    if(cosA_1 > cosB_1)
    {
        _S1598 = 0.0f;
    }
    else
    {
        _S1598 = sinA_1 * cosB_1 - cosA_1 * sinB_1;
    }
    return _S1598;
}

float EmitterImportance_0(EmitterNode_0 node_0, float3 position_60, float3 normal_49)
{
    float3 _S1599 = node_0.low_0.xyz;
    float3 _S1600 = node_0.high_0.xyz;
    float3 offset_7 = position_60 - (_S1599 + _S1600) * 0.5f;
    float distance2_0 = dot(offset_7, offset_7);
    float3 extent_2 = (_S1600 - _S1599) * 0.5f;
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

uint EmitterPickBy_0(inout EmitterRandom_0 random_5, bool one_0, float number_0, float3 position_61, float3 normal_50, out float probability_0)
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
        uint _S1601 = node_1 + 1U;
        float first_10 = EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1601), position_61, normal_50);
        float _S1602 = first_10 + EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_0), position_61, normal_50);
        if(!(_S1602 > 0.0f))
        {
            break;
        }
        float share_15 = first_10 / _S1602;
        float u_7;
        if(!one_0)
        {
            float _S1603 = EmitterRandom_Next_0(random_5);
            u_7 = _S1603;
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
            node_1 = _S1601;
        }
        else
        {
            float _S1604 = 1.0f - share_15;
            probability_0 = probability_0 * _S1604;
            u_8 = (u_7 - share_15) / _S1604;
            node_1 = second_0;
        }
        float _S1605 = min(u_8, 0.99999994039535522f);
        uint _S1606 = depthIt_0 + 1U;
        u_6 = _S1605;
        depthIt_0 = _S1606;
    }
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_6, float3 position_62, float3 normal_51, out float probability_1)
{
    uint _S1607 = EmitterPickBy_0(random_6, false, 0.0f, position_62, normal_51, probability_1);
    return _S1607;
}

float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_7)
{
    float _S1608 = EmitterRandom_Next_0(random_7);
    float _S1609 = EmitterRandom_Next_0(random_7);
    float2 u_9 = float2(_S1608, _S1609);
    float2 _S1610;
    if((_S1608 + _S1609) > 1.0f)
    {
        _S1610 = 1.0f - u_9;
    }
    else
    {
        _S1610 = u_9;
    }
    return _S1610;
}

struct EmitterPoint_0
{
    float3 position_63;
    float3 normal_52;
    float3 emission_7;
    float area_1;
    bool doubleSided_0;
};

EmitterPoint_0 EmitterPointAt_0(uint triangle_1, float2 barycentrics_4)
{
    EmitterTriangle_0 emitter_0 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_1);
    EmitterPoint_0 point_8;
    float3 _S1611 = emitter_0.edge1_0.xyz;
    float3 _S1612 = emitter_0.edge2_0.xyz;
    point_8.position_63 = emitter_0.corner_0.xyz + _S1611 * barycentrics_4.x + _S1612 * barycentrics_4.y;
    float3 across_10 = cross(_S1611, _S1612);
    float _S1613 = max(length(across_10), 1.00000000317107685e-30f);
    point_8.normal_52 = across_10 / _S1613;
    point_8.area_1 = 0.5f * _S1613;
    uint flags_6 = asuint(emitter_0.edge2_0.w);
    point_8.doubleSided_0 = (flags_6 & 1U) != 0U;
    uint _S1614 = asuint(emitter_0.corner_0.w);
    float3 _S1615 = gSetMaterial_gMaterialData_0[_S1614].emissive_0.xyz;
    point_8.emission_7 = _S1615;
    bool _S1616;
    if(any(_S1615 > 0.0f))
    {
        _S1616 = ((gSetMaterial_gMaterialData_0[_S1614].flags_0) & 8U) != 0U;
    }
    else
    {
        _S1616 = false;
    }
    if(_S1616)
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
        float _S1617 = weights_10.x;
        float _S1618 = weights_10.y;
        TextureView_0 view_44 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S1614].emissiveView_0);
        float4 _S1619 = SampleViewLevel_0(view_44, ViewTexCoord_0(view_44, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11)).texCoord01_0 * (1.0f - _S1617 - _S1618) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 1U)).texCoord01_0 * _S1617 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 2U)).texCoord01_0 * _S1618), 3.0f);
        point_8.emission_7 = point_8.emission_7 * EmissiveTexel_0(_S1619.xyz);
    }
    return point_8;
}

float EmitterGeometry_0(float3 position_64, float3 normal_53, EmitterPoint_0 point_9, float nearest2_0, out float3 toPoint_0, out float distance_9)
{
    float3 offset_8 = point_9.position_63 - position_64;
    float distance2_1 = dot(offset_8, offset_8);
    float _S1620 = sqrt(distance2_1);
    distance_9 = _S1620;
    toPoint_0 = offset_8 / max(_S1620, 1.00000000317107685e-30f);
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

float EmitterTarget_0(float3 position_65, float3 normal_54, EmitterPoint_0 point_10, float nearest2_1)
{
    float3 toPoint_1;
    float distance_10;
    return Luminance_0(point_10.emission_7) * EmitterGeometry_0(position_65, normal_54, point_10, nearest2_1, toPoint_1, distance_10);
}

bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_2, float2 at_34, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_8)
{
    this_1.weight_7 = this_1.weight_7 + candidateWeight_0;
    bool _S1621;
    if(candidateWeight_0 > 0.0f)
    {
        float _S1622 = EmitterRandom_Next_0(random_8);
        _S1621 = (_S1622 * this_1.weight_7) < candidateWeight_0;
    }
    else
    {
        _S1621 = false;
    }
    if(!_S1621)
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
    bool _S1623;
    if((this_2.triangle_0) != 4294967295U)
    {
        _S1623 = (this_2.target_0) > 0.0f;
    }
    else
    {
        _S1623 = false;
    }
    if(_S1623)
    {
        _S1623 = (this_2.count_8) > 0.0f;
    }
    else
    {
        _S1623 = false;
    }
    float _S1624;
    if(_S1623)
    {
        _S1624 = this_2.weight_7 / (this_2.count_8 * this_2.target_0);
    }
    else
    {
        _S1624 = 0.0f;
    }
    this_2.weight_7 = _S1624;
    if(_S1624 <= 0.0f)
    {
        this_2.triangle_0 = 4294967295U;
    }
    return;
}

EmitterReservoir_0 EmitterCandidates_0(float3 position_66, float3 normal_55, uint count_9, float nearest2_2, inout EmitterRandom_0 random_9)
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
        uint triangle_2 = EmitterPick_0(random_9, position_66, normal_55, probability_2);
        float2 barycentrics_5 = EmitterBarycentrics_0(random_9);
        if(triangle_2 == 4294967295U)
        {
            candidateIt_2 = candidateIt_2 + 1U;
            continue;
        }
        EmitterPoint_0 point_11 = EmitterPointAt_0(triangle_2, barycentrics_5);
        float target_1 = EmitterTarget_0(position_66, normal_55, point_11, nearest2_2);
        bool _S1625 = EmitterReservoir_Add_0(reservoir_1, triangle_2, barycentrics_5, target_1, target_1 * point_11.area_1 / max(probability_2, 1.00000000317107685e-30f), random_9);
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
    BvhHit_0 _S1626 = BvhTraceInstances_3(origin_17, direction_32, tmax_8, false, 4U);
    return _S1626;
}

float3 GlassNormalAt_0(BvhHit_0 glass_4, uint frameIndex_14, out bool flat_1, out float radius_6)
{
    float3 _S1627 = float3(1.0f - glass_4.barycentrics_0.x - glass_4.barycentrics_0.y, glass_4.barycentrics_0);
    float3 _S1628 = (float3)0.0f;
    float3  normals_2[int(3)];
    float3  positions_3[int(3)];
    uint cornerIt_7 = 0U;
    float3 vertexNormal_3 = _S1628;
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
        float3 vertexNormal_4 = vertexNormal_3 + corner_6.normal_1 * _S1627[cornerIt_7];
        cornerIt_7 = cornerIt_7 + 1U;
        vertexNormal_3 = vertexNormal_4;
    }
    bool _S1629 = GlassFlat_0(normals_2, positions_3, radius_6);
    bool _S1630;
    if(_S1629)
    {
        _S1630 = true;
    }
    else
    {
        _S1630 = (glass_4.normalInstance_0) == 4294967295U;
    }
    flat_1 = _S1630;
    if(_S1630)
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
    uint _S1631 = gPushConstants_0.frameIndex_0;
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
        bool _S1632 = EmitterGlassWalkStep_0(walk_5, hit_15, step_5, _S1631);
        if(_S1632)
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

float3 EmitterShade_0(EmitterReservoir_0 reservoir_2, float3 position_67, float3 normal_57, float bias_4, float nearest2_3, bool moving_5, bool trace_1, bool glass_5, out bool visible_3, out bool throughGlass_0)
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
    float geometry_6 = EmitterGeometry_0(position_67, normal_57, point_12, nearest2_3, toPoint_2, distance_11);
    if(geometry_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 origin_19 = position_67 + normal_57 * bias_4;
    float3 direction_34 = point_12.position_63 - origin_19;
    float span_0 = sqrt(dot(direction_34, direction_34));
    bool _S1633;
    if(trace_1)
    {
        float _S1634 = ShadowOccluder_0(origin_19, direction_34 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, moving_5);
        _S1633 = _S1634 >= 0.0f;
    }
    else
    {
        _S1633 = false;
    }
    if(_S1633)
    {
        return (float3)0.0f;
    }
    if(trace_1)
    {
        _S1633 = glass_5;
    }
    else
    {
        _S1633 = false;
    }
    if(_S1633)
    {
        bool _S1635 = EmitterGatheredByGlass_0(origin_19, direction_34 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f);
        _S1633 = _S1635;
    }
    else
    {
        _S1633 = false;
    }
    throughGlass_0 = _S1633;
    visible_3 = true;
    return point_12.emission_7 * geometry_6 * reservoir_2.weight_7;
}

float3 TracedEmitterHidden_0(float3 position_68, float3 normal_58, float3 geometryNormal_17, float push_1, float nearest2_4, float3 kept_18, bool found_5)
{
    float3 light_38 = EmitterCausticCellLight_0(position_68, geometryNormal_17, false, int(1));
    EmitterRandom_0 random_10 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(40503U, 31161U), gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0);
    EmitterReservoir_0 reservoir_3 = EmitterCandidates_0(position_68, normal_58, 2U, nearest2_4, random_10);
    if((reservoir_3.triangle_0) == 4294967295U)
    {
        float3 _S1636;
        if(found_5)
        {
            _S1636 = kept_18;
        }
        else
        {
            _S1636 = (float3)0.0f;
        }
        return light_38 + _S1636;
    }
    float3 origin_20 = position_68 + normal_58 * push_1;
    EmitterPoint_0 _S1637 = EmitterPointAt_0(reservoir_3.triangle_0, reservoir_3.barycentrics_3);
    float3 direction_35 = _S1637.position_63 - origin_20;
    float span_1 = sqrt(dot(direction_35, direction_35));
    bool _S1638 = EmitterGatheredByGlass_0(origin_20, direction_35 / max(span_1, 1.00000000317107685e-30f), span_1 * 0.99900001287460327f);
    if(_S1638)
    {
        return light_38;
    }
    if(found_5)
    {
        return light_38 + kept_18;
    }
    bool visible_4;
    bool throughGlass_1;
    float3 _S1639 = EmitterShade_0(reservoir_3, position_68, normal_58, push_1, nearest2_4, true, true, false, visible_4, throughGlass_1);
    return light_38 + _S1639 / 3.1415927410125732f;
}

bool PathSamples_0()
{
    return !Skipped_0(512U);
}

float3 TracedHitRadiance_0(float3 direction_36, BvhHit_0 hit_16, float3 position_69, float coneWidth_1, out TracedIndirectRequest_0 indirect_0)
{
    float3 radiance_13;
    indirect_0 = TracedIndirectNone_0();
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    uint _S1640 = (hit_16.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S1641 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1642 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1643 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 2U));
    float _S1644 = hit_16.barycentrics_0.x;
    float _S1645 = hit_16.barycentrics_0.y;
    float _S1646 = 1.0f - _S1644 - _S1645;
    float3 weights_11 = float3(_S1646, _S1644, _S1645);
    float4  texCoords_3[int(3)] = { _S1641.texCoord01_0, _S1642.texCoord01_0, _S1643.texCoord01_0 };
    float3  positions_4[int(3)];
    positions_4[int(0)] = _S1641.position_0;
    positions_4[int(1)] = _S1642.position_0;
    positions_4[int(2)] = _S1643.position_0;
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
        float3 interpolated_1 = _S1641.normal_1 * _S1646 + _S1642.normal_1 * _S1644 + _S1643.normal_1 * _S1645;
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
    float4 color_15 = (_S1641.color_1 * _S1646 + _S1642.color_1 * _S1644 + _S1643.color_1 * _S1645) * gSetMaterial_gMaterialData_0[_S1640].color_0;
    uint _S1647 = gSetMaterial_gMaterialData_0[_S1640].flags_0;
    float4 color_16;
    if(((gSetMaterial_gMaterialData_0[_S1640].flags_0) & 1U) != 0U)
    {
        float4 _S1648 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1640].baseColorView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        color_16 = color_15 * _S1648;
    }
    else
    {
        color_16 = color_15;
    }
    float3 emission_8 = gSetMaterial_gMaterialData_0[_S1640].emissive_0.xyz;
    bool _S1649;
    if(any(emission_8 > 0.0f))
    {
        _S1649 = (_S1647 & 8U) != 0U;
    }
    else
    {
        _S1649 = false;
    }
    float3 emission_9;
    if(_S1649)
    {
        float4 _S1650 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1640].emissiveView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        emission_9 = emission_8 * EmissiveTexel_0(_S1650.xyz);
    }
    else
    {
        emission_9 = emission_8;
    }
    if((_S1647 & 64U) != 0U)
    {
        return color_16.xyz;
    }
    Surface_0 surface_16;
    surface_16.occlusion_1 = 1.0f;
    surface_16.normal_29 = normal_59;
    surface_16.geometryNormal_7 = hit_16.normal_2;
    surface_16.clearcoat_1 = 0.0f;
    surface_16.clearcoatRoughness_0 = 0.0f;
    surface_16.clearcoatNormal_0 = normal_59;
    float3 _S1651 = (float3)0.0f;
    surface_16.sheenColor_0 = _S1651;
    surface_16.sheenRoughness_0 = 0.0f;
    surface_16.transmitted_0 = _S1651;
    surface_16.anisotropy_2 = 0.0f;
    surface_16.anisotropyT_0 = _S1651;
    surface_16.anisotropyB_0 = _S1651;
    surface_16.iridescence_1 = 0.0f;
    surface_16.iridescenceFresnel_0 = _S1651;
    surface_16.diffuseTransmission_1 = 0.0f;
    surface_16.diffuseTransmissionColor_0 = _S1651;
    surface_16.retroreflection_1 = 0.0f;
    surface_16.sea_3 = 0.0f;
    surface_16.seaUp_0 = float3(0.0f, 1.0f, 0.0f);
    surface_16.seaPlace_0 = (float2)0.0f;
    surface_16.seaWide_0 = 0.0f;
    surface_16.seaFoam_0 = 0.0f;
    float4 _S1652 = gSetMaterial_gMaterialData_0[_S1640].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[_S1640].specularColor_0.xyz, 1.0f);
    float side_1;
    float reach_6;
    if((_S1647 & 512U) != 0U)
    {
        surface_16.f0_4 = specularColor_2.xyz;
        surface_16.f90_3 = 1.0f;
        surface_16.diffuseColor_0 = color_16.xyz;
        surface_16.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[_S1640].roughness_0);
    }
    else
    {
        float metallic_6 = gSetMaterial_gMaterialData_0[_S1640].metallic_0;
        float roughness_24 = gSetMaterial_gMaterialData_0[_S1640].roughness_0;
        if((_S1647 & 32U) != 0U)
        {
            float4 _S1653 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1640].metallicRoughnessView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
            float2 sample_8 = _S1653.xy;
            float roughness_25 = roughness_24 * sample_8.x;
            side_1 = metallic_6 * sample_8.y;
            reach_6 = roughness_25;
        }
        else
        {
            side_1 = metallic_6;
            reach_6 = roughness_24;
        }
        float3 _S1654 = color_16.xyz;
        float3 _S1655 = (float3)side_1;
        surface_16.f0_4 = lerp(DielectricFresnel0_0(_S1652.w, SurroundingIor_0(position_69), specularColor_2.xyz, gSetMaterial_gMaterialData_0[_S1640].specular_0), _S1654, _S1655);
        surface_16.f90_3 = lerp(gSetMaterial_gMaterialData_0[_S1640].specular_0, 1.0f, side_1);
        surface_16.diffuseColor_0 = lerp(_S1654, _S1651, _S1655);
        surface_16.roughness_11 = reach_6;
    }
    float3 view_45 = - direction_36;
    float3 specularShare_0 = EnvironmentBrdf_0(surface_16.f0_4, surface_16.f90_3, surface_16.roughness_11, max(dot(normal_59, view_45), 9.9999997473787516e-05f));
    SurfaceUnderSpecular_0(surface_16, specularShare_0);
    gTracedHitEmission_0 = emission_9;
    gTracedHitPoint_0 = position_69;
    if(any(emission_9 > 0.0f))
    {
        _S1649 = EmittersLight_0();
    }
    else
    {
        _S1649 = false;
    }
    gTracedHitEmitter_0 = _S1649;
    bool cells_4;
    uint2 _S1656 = TracedLightRange_0(position_69, cells_4);
    bool _S1657 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    float _S1658 = max(1.5f * coneWidth_1, 9.9999997473787516e-05f * hit_16.t_0);
    lightIt_3 = 0U;
    float3 radiance_14 = emission_9;
    for(;;)
    {
        if(lightIt_3 < (_S1656.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_12;
        if(cells_4)
        {
            lightIndex_12 = gSetModelInstances_gGiLightIndices_0[frameIndex_16].Load(_S1656.x + lightIt_3);
        }
        else
        {
            lightIndex_12 = lightIt_3;
        }
        LightData_0 light_39 = gSetModelInstances_gLights_0.Load(lightIndex_12);
        float3 toMirror_2;
        float3 mirrored_2 = LightMirror_1(lightIndex_12, light_39, position_69, hit_16.normal_2, toMirror_2);
        float mirrorNDotL_0 = dot(normal_59, toMirror_2);
        if(any(mirrored_2 > 0.0f))
        {
            _S1649 = mirrorNDotL_0 > 0.0f;
        }
        else
        {
            _S1649 = false;
        }
        if(_S1649)
        {
            radiance_13 = radiance_14 + BaseLobe_0(surface_16, view_45, toMirror_2, mirrorNDotL_0) * mirrorNDotL_0 * light_39.intensity_0.xyz * mirrored_2;
        }
        else
        {
            radiance_13 = radiance_14;
        }
        float3 toLight_20;
        float falloff_2 = LightFalloff_0(light_39, position_69, toLight_20);
        float nDotL_6 = dot(normal_59, toLight_20);
        bool _S1659;
        if(falloff_2 <= 0.0f)
        {
            _S1659 = true;
        }
        else
        {
            _S1659 = nDotL_6 <= 0.0f;
        }
        if(_S1659)
        {
            radiance_14 = radiance_13;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 _S1660 = (float3)1.0f;
        float3 through_9;
        if((LightWaterHeld_0(lightIndex_12, light_39, position_69)) < 1.0f)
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
                reach_6 = distance(light_39.positionRange_0.xyz, position_69) - _S1658;
            }
            float _S1661 = ShadowOccluder_0(position_69 + hit_16.normal_2 * side_1 * _S1658, toLight_20, reach_6, true);
            if(_S1661 >= 0.0f)
            {
                through_9 = _S1651;
            }
            else
            {
                through_9 = _S1660;
            }
            ShadowMapPlace_0 place_18;
            bool _S1662;
            if(any(through_9 > 0.0f))
            {
                _S1662 = _S1657;
            }
            else
            {
                _S1662 = false;
            }
            bool _S1663;
            if(_S1662)
            {
                uint _S1664 = PlaceInShadowMap_0(lightIndex_12, light_39, position_69, hit_16.normal_2, toLight_20, place_18);
                _S1663 = _S1664 == 0U;
            }
            else
            {
                _S1663 = false;
            }
            float3 through_10;
            if(_S1663)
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
            through_9 = _S1660;
        }
        float3 through_11 = LightWater_1(lightIndex_12, light_39, position_69, hit_16.normal_2, toLight_20, through_9);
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
            float3 seen_10 = TracedEmitterSeen_0(position_69, normal_59, hidden_4);
            if((seen_10.x) < 0.0f)
            {
                bool kept_19;
                float3 seen_11 = TracedEmitterKept_0(position_69, normal_59, hit_16.normal_2, kept_19);
                if(hidden_4)
                {
                    _S1649 = EmitterCausticsTraced_0();
                }
                else
                {
                    _S1649 = false;
                }
                if(_S1649)
                {
                    float _S1665 = max(coneWidth_1, _S1658);
                    float3 _S1666 = TracedEmitterHidden_0(position_69, normal_59, hit_16.normal_2, _S1658, _S1665 * _S1665, seen_11, kept_19);
                    radiance_13 = _S1666;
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
            _S1649 = (Luminance_0(specularShare_0)) >= 0.10000000149011612f;
        }
        else
        {
            _S1649 = false;
        }
        if(_S1649)
        {
            EmitterRandom_0 random_11 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(9541U, 62609U), gSetModelInstances_gEmitterData_0[frameIndex_16].Load(int(0)).frame_0);
            float _S1667 = max(coneWidth_1, _S1658);
            float _S1668 = _S1667 * _S1667;
            EmitterReservoir_0 reservoir_4 = EmitterCandidates_0(position_69, normal_59, 2U, _S1668, random_11);
            bool visible_5;
            bool throughGlass_2;
            float3 irradiance_2 = EmitterShade_0(reservoir_4, position_69, normal_59, _S1658, _S1668, true, true, false, visible_5, throughGlass_2);
            if(visible_5)
            {
                Surface_0 specular_6 = surface_16;
                specular_6.diffuseColor_0 = _S1651;
                EmitterPoint_0 _S1669 = EmitterPointAt_0(reservoir_4.triangle_0, reservoir_4.barycentrics_3);
                float3 toPoint_3 = normalize(_S1669.position_63 - position_69);
                radiance_14 = radiance_14 + BaseLobe_0(specular_6, view_45, toPoint_3, max(dot(normal_59, toPoint_3), 9.9999997473787516e-05f)) * irradiance_2;
            }
        }
    }
    indirect_0.wanted_0 = true;
    indirect_0.position_45 = position_69;
    indirect_0.normal_35 = normal_59;
    indirect_0.direction_26 = direction_36;
    indirect_0.roughness_20 = surface_16.roughness_11;
    indirect_0.nearNormal_0 = hit_16.normal_2;
    indirect_0.nearBias_0 = _S1658;
    indirect_0.width_4 = coneWidth_1;
    indirect_0.diffuse_1 = surface_16.diffuseColor_0;
    indirect_0.specular_2 = specularShare_0;
    return radiance_14;
}

float3 TracedShade_0(BvhHit_0 hit_17, float3 origin_21, float3 direction_37, TracedCone_0 cone_4, float roughness_26, bool fromGlass_0, out float t_7, out bool valid_2, out bool moving_6, out TracedIndirectRequest_0 indirect_1)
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
        float3 water_2;
        bool _S1670 = EnvironmentUnderWater_0(int(0), origin_21, direction_37, water_2);
        if(_S1670)
        {
            return water_2;
        }
        float3 fogLight_4;
        float3 fogTransmittance_3;
        FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), direction_37, origin_21, roughness_26, fogLight_4, fogTransmittance_3);
        return EnvironmentRadiance_1(int(0), direction_37, roughness_26) * fogTransmittance_3 + fogLight_4;
    }
    t_7 = hit_17.t_0;
    moving_6 = hit_17.moves_0;
    bool _S1671;
    if(!fromGlass_0)
    {
        _S1671 = !hit_17.frontFace_0;
    }
    else
    {
        _S1671 = false;
    }
    if(_S1671)
    {
        _S1671 = ((hit_17.flags_3) & 1U) == 0U;
    }
    else
    {
        _S1671 = false;
    }
    if(_S1671)
    {
        valid_2 = false;
        return (float3)0.0f;
    }
    float3 _S1672 = TracedHitRadiance_0(direction_37, hit_17, origin_21 + direction_37 * hit_17.t_0, cone_4.width_3 + cone_4.spread_13 * hit_17.t_0, indirect_1);
    return _S1672;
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
    float _S1673;
    if(code_0 < 32768U)
    {
        _S1673 = float(code_0) / 128.0f;
    }
    else
    {
        _S1673 = float(code_0 - 32768U) + 256.0f;
    }
    surface_17.frames_0 = _S1673;
    if((bits_3 & 2147483648U) != 0U)
    {
        _S1673 = 1.0f;
    }
    else
    {
        _S1673 = 0.0f;
    }
    surface_17.mark_0 = _S1673;
    return surface_17;
}

GiNearSurface_0 GiNearSurfaceLoad_0(Texture2D<float4 > surfaces_0, int2 pixel_12)
{
    return GiNearSurfaceUnpack_0(surfaces_0.Load(int3(pixel_12, int(0))).xy);
}

float GiHeld_0(float3 position_70)
{
    uint _S1674 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_6 = 0U;
    float unheld_2 = 1.0f;
    for(;;)
    {
        bool _S1675;
        if(clipIt_6 < _S1674)
        {
            _S1675 = unheld_2 > 0.0f;
        }
        else
        {
            _S1675 = false;
        }
        if(_S1675)
        {
        }
        else
        {
            break;
        }
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_6), position_70);
        clipIt_6 = clipIt_6 + 1U;
        unheld_2 = unheld_3;
    }
    return 1.0f - unheld_2;
}

bool TracedIndirectSeen_0(float3 position_71, float3 normal_61, out float3 light_40)
{
    light_40 = (float3)0.0f;
    StructuredBuffer<ViewData_0 > _S1676 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1677 = gShadingViewId_0;
    GiData_0 gi_21 = GiClip_0(0U);
    bool _S1678;
    if((gi_21.enabled_1) == 0U)
    {
        _S1678 = true;
    }
    else
    {
        _S1678 = !GiNearAccumulated_0(gi_21);
    }
    if(_S1678)
    {
        _S1678 = true;
    }
    else
    {
        _S1678 = (gi_21.nearShow_0) != 0U;
    }
    if(_S1678)
    {
        return false;
    }
    float4 clip_25 = mul(_S1676[_S1677].viewProjection_1, float4(position_71, 1.0f));
    float _S1679 = clip_25.w;
    if(_S1679 <= 0.0f)
    {
        return false;
    }
    float2 _S1680 = _S1676[_S1677].viewport_0.zw;
    float2 _S1681 = _S1676[_S1677].viewport_0.xy;
    float2 at_35 = (clip_25.xy / _S1679 * 0.5f + 0.5f) * _S1680 + _S1681;
    if(any(at_35 < _S1681))
    {
        _S1678 = true;
    }
    else
    {
        _S1678 = any(at_35 >= (_S1681 + _S1680));
    }
    if(_S1678)
    {
        return false;
    }
    int2 _S1682 = int2(at_35);
    uint current_1 = (gi_21.nearFrame_0) & 1U;
    GiNearSurface_0 surface_18 = GiNearSurfaceLoad_0(gSetGlobalTextures_gTextures_0[36U + current_1], _S1682);
    float expected_2 = distance(_S1676[_S1677].eyePosition_0.xyz, position_71);
    if((surface_18.distance_12) < 0.0f)
    {
        _S1678 = true;
    }
    else
    {
        _S1678 = (abs(surface_18.distance_12 - expected_2)) > (0.0099999997764825821f * expected_2);
    }
    if(_S1678)
    {
        _S1678 = true;
    }
    else
    {
        _S1678 = (dot(surface_18.normal_60, normal_61)) < 0.89999997615814209f;
    }
    if(_S1678)
    {
        return false;
    }
    float4 near_0 = gSetGlobalTextures_gTextures_0[38U + current_1].Load(int3(_S1682, int(0)));
    float _S1683 = near_0.w;
    if(!(_S1683 >= 0.10000000149011612f))
    {
        return false;
    }
    light_40 = lerp(EnvironmentIrradiance_0(int(0), normal_61, position_71.y), near_0.xyz / _S1683, (float3)GiHeld_0(position_71));
    return true;
}

float EnvironmentSeenWhole_0(float3 indirect_2, float3 irradiance_3)
{
    float3 _S1684 = (float3)9.99999997475242708e-07f;
    float3 stops_0 = abs(log2(max(indirect_2, _S1684) / max(irradiance_3, _S1684)));
    return 1.0f - smoothstep(0.0f, 0.5f, max(stops_0.x, max(stops_0.y, stops_0.z)));
}

float ReflectionIndirectShare_0(float roughness_27, float whole_0)
{
    return smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_27) * (1.0f - whole_0);
}

float3 GiVoxelCoordinate_0(GiData_0 gi_22, float3 position_72, uint level_14)
{
    return (position_72 - gi_22.volumeOrigin_0.xyz) / (gi_22.volumeOrigin_0.w * float(1U << level_14));
}

GiSample_0 GiSampleVoxel_0(GiClipView_0 gi_23, int3 at_36)
{
    int4 texel_5 = int4(at_36.x + int(gi_23.volumeImageX_1), at_36.y, at_36.z + int(gi_23.volumeImage_1.w), int(0));
    float4 last_6 = gSetGlobalTextures_gGiVolumes_0[int(4)].Load(texel_5);
    GiSample_0 result_20;
    float _S1685 = last_6.w;
    bool _S1686 = _S1685 > 1.00000001168609742e-07f;
    result_20.valid_1 = _S1686;
    float scale_7;
    if(_S1686)
    {
        scale_7 = 1.0f / _S1685;
    }
    else
    {
        scale_7 = 0.0f;
    }
    result_20.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].Load(texel_5) * scale_7;
    result_20.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].Load(texel_5) * scale_7;
    result_20.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].Load(texel_5) * scale_7;
    result_20.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].Load(texel_5) * scale_7;
    float3 _S1687 = last_6.xyz * scale_7;
    if(result_20.valid_1)
    {
        scale_7 = _S1685;
    }
    else
    {
        scale_7 = 0.0f;
    }
    result_20.last_4 = float4(_S1687, scale_7);
    result_20.inside_0 = true;
    result_20.held_0 = 1.0f;
    return result_20;
}

float GiNearVoxelSize_0(float3 position_73)
{
    uint _S1688 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_7 = 0U;
    float remaining_4 = 1.0f;
    float size_13 = 0.0f;
    for(;;)
    {
        bool _S1689;
        if(clipIt_7 < _S1688)
        {
            _S1689 = remaining_4 > 0.0f;
        }
        else
        {
            _S1689 = false;
        }
        if(_S1689)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_26 = GiClipViewAt_0(clipIt_7);
        float weight_8 = GiClipWeight_0(clip_26, position_73);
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

bool GiHitSample_0(GiData_0 walk_6, float3 position_74, float3 normal_62, float3 from_12, out GiSample_0 sample_9)
{
    float4 _S1690 = (float4)0.0f;
    sample_9.r_6 = _S1690;
    sample_9.g_1 = _S1690;
    sample_9.b_2 = _S1690;
    sample_9.z_0 = _S1690;
    sample_9.last_4 = _S1690;
    sample_9.valid_1 = false;
    sample_9.inside_0 = false;
    sample_9.held_0 = 0.0f;
    uint index_12;
    float4 radiance_15;
    GiVoxel_0 voxel_18;
    uint clipIndex_4;
    bool _S1691 = GiHitVoxelFrom_1(walk_6.clip_0, walk_6.clipCount_0, position_74, normal_62, from_12, index_12, radiance_15, voxel_18, clipIndex_4);
    if(!_S1691)
    {
        return false;
    }
    GiVoxel_0 kept_20 = gSetModelInstances_gGiStaticVoxels_0[index_12];
    bool _S1692;
    if((gSetModelInstances_gGiStaticVoxels_0[index_12].albedo_0) != (voxel_18.albedo_0))
    {
        _S1692 = true;
    }
    else
    {
        _S1692 = (kept_20.normal_0) != (voxel_18.normal_0);
    }
    if(_S1692)
    {
        return false;
    }
    GiClipView_0 clip_27 = GiClipViewAt_0(clipIndex_4);
    uint3 size_15 = clip_27.volumeSize_1.xyz;
    uint local_7 = index_12 - clip_27.voxelFirst_1;
    uint _S1693 = size_15.x;
    uint _S1694 = local_7 % _S1693;
    int _S1695 = int(_S1694);
    uint _S1696 = local_7 / _S1693;
    uint _S1697 = size_15.y;
    uint _S1698 = _S1696 % _S1697;
    int _S1699 = int(_S1698);
    uint _S1700 = local_7 / (_S1693 * _S1697);
    sample_9 = GiSampleVoxel_0(clip_27, int3(_S1695, _S1699, int(_S1700)));
    return sample_9.valid_1;
}

void GiSidesClips_0(float3 position_75, float3 normal_63, out uint  clips_0[int(2)])
{
    clips_0[int(0)] = 4294967295U;
    clips_0[int(1)] = 4294967295U;
    uint _S1701 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_8 = 0U;
    float remaining_5 = 1.0f;
    uint found_6 = 0U;
    for(;;)
    {
        bool _S1702;
        if(clipIt_8 < _S1701)
        {
            _S1702 = remaining_5 > 0.0f;
        }
        else
        {
            _S1702 = false;
        }
        bool _S1703;
        if(_S1702)
        {
            _S1703 = found_6 < 2U;
        }
        else
        {
            _S1703 = false;
        }
        if(_S1703)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_28 = GiClipViewAt_0(clipIt_8);
        float weight_9 = GiClipWeight_0(clip_28, position_75);
        if(weight_9 <= 0.0f)
        {
            clipIt_8 = clipIt_8 + 1U;
            continue;
        }
        float3 _S1704 = float3(clip_28.volumeSize_1.xyz);
        float _S1705 = clip_28.volumeOrigin_1.w;
        float3 _S1706 = (position_75 + normal_63 * (0.5f * _S1705) - clip_28.volumeOrigin_1.xyz) / _S1705;
        float3 coordinate_10 = _S1706;
        coordinate_10[int(0)] = clamp(_S1706.x, 0.5f, _S1704.x - 0.5f) + float(clip_28.volumeImageX_1);
        coordinate_10[int(2)] = clamp(coordinate_10.z, 0.5f, _S1704.z - 0.5f) + float(clip_28.volumeImage_1.w);
        float4 last_7 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], coordinate_10 / float3(clip_28.volumeImage_1.xyz), 0.0f);
        float _S1707 = last_7.w;
        float settled_0;
        if(_S1707 > 1.00000001168609742e-07f)
        {
            settled_0 = 1.0f - GiYoung_0(last_7.z / _S1707);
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
        uint _S1708 = found_6 + 1U;
        clips_0[found_6] = clipIt_8;
        remaining_5 = remaining_5 - remaining_5 * weight_9 * settled_0;
        found_6 = _S1708;
        clipIt_8 = clipIt_8 + 1U;
    }
    return;
}

bool GiMarkedApart_0(float4 texel_6)
{
    float _S1709 = texel_6.w;
    float marks_1;
    if(_S1709 > 0.0f)
    {
        marks_1 = texel_6.z / _S1709;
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

bool GiClipSees_0(GiClipView_0 gi_24, float3 position_76, float3 normal_64, int3 at_37)
{
    uint index_13 = gi_24.voxelFirst_1 + GiVoxelIndex_0(uint3(at_37), gi_24.volumeSize_1.xyz);
    GiVoxel_0 voxel_19 = gSetModelInstances_gGiVoxels_0[index_13];
    float _S1710 = gi_24.volumeOrigin_1.w;
    float3 point_13 = position_76 + normal_64 * (0.10000000149011612f * _S1710);
    uint ahead_2 = gSetModelInstances_gGiAhead_0[index_13];
    float3 _S1711 = GiVoxelApex_0(gi_24, index_13, gSetModelInstances_gGiVoxels_0[index_13], at_37);
    bool _S1712;
    if(((gSetModelInstances_gGiVoxels_0[index_13].albedo_0) >> int(24)) != 0U)
    {
        _S1712 = GiAheadPlaneKnown_0(ahead_2);
    }
    else
    {
        _S1712 = false;
    }
    float3 from_13;
    if(_S1712)
    {
        from_13 = gi_24.volumeOrigin_1.xyz + (float3(at_37) + 0.5f) * _S1710 + GiVoxelNormal_0(voxel_19.normal_0) * ((GiAheadPlane_0(ahead_2) + 0.10000000149011612f) * _S1710);
    }
    else
    {
        from_13 = _S1711;
    }
    bool _S1713 = GiPointSees_0(gi_24, from_13, point_13);
    return _S1713;
}

uint GiSidesMask_0(GiClipView_0 clip_31, float3 position_77, float3 normal_65)
{
    uint3 _S1714 = clip_31.volumeSize_1.xyz;
    float _S1715 = clip_31.volumeOrigin_1.w;
    int3 _S1716 = int3(floor((position_77 + normal_65 * (0.10000000149011612f * _S1715) - clip_31.volumeOrigin_1.xyz) / _S1715));
    bool marked_0 = false;
    uint voxelIt_0 = 0U;
    for(;;)
    {
        bool _S1717;
        if(voxelIt_0 < 27U)
        {
            _S1717 = !marked_0;
        }
        else
        {
            _S1717 = false;
        }
        if(_S1717)
        {
        }
        else
        {
            break;
        }
        int3 at_38 = _S1716 + int3(int(voxelIt_0 % 3U), int(voxelIt_0 / 3U % 3U), int(voxelIt_0 / 9U)) - int(1);
        if(GiInside_0(at_38, _S1714))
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
    int3 _S1718 = int3(floor(GiSidesTap_0(clip_31, position_77, normal_65)));
    uint _S1719 = GiSidesHeader_0(clip_31, _S1718);
    uint cornerIt_8 = 0U;
    uint mask_5 = _S1719;
    for(;;)
    {
        if(cornerIt_8 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 at_39 = _S1718 + int3(int(cornerIt_8 & 1U), int((cornerIt_8 >> int(1)) & 1U), int(cornerIt_8 >> int(2)));
        if(!GiInside_0(at_39, _S1714))
        {
            marked_0 = true;
        }
        else
        {
            bool _S1720 = GiClipSees_0(clip_31, position_77, normal_65, at_39);
            marked_0 = _S1720;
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

GiSeen_0 GiSeenAt_0(float3 position_78, float3 normal_66)
{
    uint  clips_1[int(2)];
    GiSidesClips_0(position_78, normal_66, clips_1);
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
        uint _S1721 = slotIt_2;
        uint _S1722 = slotIt_2;
        uint _S1723;
        if((clips_1[_S1722]) != 4294967295U)
        {
            uint _S1724 = GiSidesMask_0(GiClipViewAt_0(clips_1[_S1722]), position_78, normal_66);
            _S1723 = _S1724;
        }
        else
        {
            _S1723 = 0U;
        }
        seen_12.masks_0[_S1721] = _S1723;
        slotIt_2 = slotIt_2 + 1U;
    }
    return seen_12;
}

uint GiFlagIndex_0(GiData_0 gi_25, uint block_0)
{
    return gi_25.flagFirst_0 + block_0 * 3U;
}

bool GiMovingSurface_0(float3 position_79, float3 normal_67)
{
    uint _S1725 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_9 = 0U;
    for(;;)
    {
        if(clipIt_9 < _S1725)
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
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_26, position_79, 0U))), size_16))
        {
            clipIt_9 = clipIt_9 + 1U;
            continue;
        }
        uint3 _S1726 = GiLevelSize_0(gi_26, 2U);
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
            int3 _S1727 = int3(floor(GiVoxelCoordinate_0(gi_26, position_79 + normal_67 * (0.5f * float(stepIt_0) * gi_26.volumeOrigin_0.w), 0U)));
            bool _S1728;
            if(!GiInside_0(_S1727, size_16))
            {
                _S1728 = true;
            }
            else
            {
                _S1728 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_26, GiVoxelIndex_0(uint3(_S1727) >> 2U, _S1726)) + 1U] != (gi_26.frameStamp_0);
            }
            if(_S1728)
            {
                stepIt_0 = stepIt_0 + int(1);
                continue;
            }
            uint index_14 = gi_26.voxelFirst_0 + GiVoxelIndex_0(uint3(_S1727), size_16);
            GiVoxel_0 held_4 = gSetModelInstances_gGiVoxels_0[index_14];
            GiVoxel_0 kept_21 = gSetModelInstances_gGiStaticVoxels_0[index_14];
            bool _S1729;
            if((gSetModelInstances_gGiVoxels_0[index_14].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_14].albedo_0))
            {
                _S1729 = true;
            }
            else
            {
                _S1729 = (held_4.normal_0) != (kept_21.normal_0);
            }
            if(_S1729)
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
    float3 _S1730;
    if(anchored_0)
    {
        _S1730 = normal_68 * 0.5f;
    }
    else
    {
        _S1730 = normal_68 * 0.75f + view_46 * 1.5f;
    }
    return _S1730;
}

float3 GiSurfaceBias_1(float3 position_80, float3 normal_69, float3 view_47, out bool moving_8)
{
    bool _S1731 = GiMovingSurface_0(position_80, normal_69);
    moving_8 = _S1731;
    return GiSurfaceBias_0(normal_69, view_47, _S1731);
}

float GiWorldClipLevel_0(float3 position_81)
{
    uint _S1732 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint last_8 = 0U;
    uint clipIt_10 = 0U;
    float remaining_6 = 1.0f;
    float level_15 = 0.0f;
    for(;;)
    {
        bool _S1733;
        if(clipIt_10 < _S1732)
        {
            _S1733 = remaining_6 > 0.0f;
        }
        else
        {
            _S1733 = false;
        }
        if(_S1733)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_32 = GiClipViewAt_0(clipIt_10);
        float weight_10 = GiClipWeight_0(clip_32, position_81);
        if(weight_10 <= 0.0f)
        {
            uint _S1734 = clipIt_10 + 1U;
            last_8 = clip_32.level_1;
            clipIt_10 = _S1734;
            continue;
        }
        float _S1735 = remaining_6 * weight_10;
        float level_16 = level_15 + _S1735 * float(clip_32.level_1);
        remaining_6 = remaining_6 - _S1735;
        level_15 = level_16;
        uint _S1734 = clipIt_10 + 1U;
        last_8 = clip_32.level_1;
        clipIt_10 = _S1734;
    }
    return level_15 + remaining_6 * float(last_8);
}

uint GiFinestClipHolding_0(float3 position_82, uint clip_33)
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
        if(all((abs(position_82 - view_48.fadeCenter_1.xyz)) < (view_48.fadeExtent_1.xyz)))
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
    uint _S1736 = level_19 + 1U;
    if(_S1736 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {
        return;
    }
    int3 parentPlace_0 = place_21 >> int(1);
    uint _S1737 = GiWorldHash_0(parentPlace_0, _S1736, bucket_6);
    uint _S1738 = GiWorldKey_0(parentPlace_0, _S1736, bucket_6);
    uint _S1739 = gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldCellCount_0;
    uint parent_0 = 4294967295U;
    uint probeIt_1 = 0U;
    for(;;)
    {
        bool _S1740;
        if(probeIt_1 < 16U)
        {
            _S1740 = parent_0 == 4294967295U;
        }
        else
        {
            _S1740 = false;
        }
        if(_S1740)
        {
        }
        else
        {
            break;
        }
        uint index_15 = (_S1737 + probeIt_1) & (_S1739 - 1U);
        uint found_7 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)] == 0U)
        {
            break;
        }
        if(found_7 == _S1738)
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
        uint _S1741 = 4U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1741)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1741)];
        uint _S1742 = 16U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1742)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1742)];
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
    uint _S1743 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;
    uint _S1744 = GiWorldHash_0(place_22, level_20, bucket_7);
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
        uint index_16 = (_S1744 + probeIt_2) & (_S1743 - 1U);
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
                uint _S1745;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S1745);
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
    bool _S1746;
    if(stalest_3 != 4294967295U)
    {
        _S1746 = stalestAge_3 > 0U;
    }
    else
    {
        _S1746 = false;
    }
    if(_S1746)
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
            uint _S1747;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S1747);
            GiWorldSeed_0(stalest_3, place_22, level_20, bucket_7);
            return stalest_3;
        }
        if(previous_3 == key_1)
        {
            return stalest_3;
        }
    }
    uint _S1748;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S1748);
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
    float _S1749 = clip_34.volumeOrigin_1.w;
    float3 start_2 = (from_14 - clip_34.volumeOrigin_1.xyz) / _S1749;
    float3 delta_1 = (to_3 - from_14) / _S1749;
    float end_2 = length(delta_1);
    if(end_2 <= 9.99999997475242708e-07f)
    {
        return 1.0f;
    }
    float3 direction_38 = delta_1 / end_2;
    int3 _S1750 = int3(floor(start_2));
    int3 voxel_20 = _S1750;
    vector<bool,3> _S1751 = direction_38 >= 0.0f;
    int3 _S1752 = select(_S1751, (int3)int(1), (int3)int(-1));
    float3 inverse_2 = 1.0f / max(abs(direction_38), (float3)9.99999993922529029e-09f);
    float3 next_3 = select(_S1751, float3(_S1750 + int(1)) - start_2, start_2 - float3(_S1750)) * inverse_2;
    bool clear_1;
    if(!GiInside_0(_S1750, size_17))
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
        float _S1753 = min(next_3.x, min(next_3.y, next_3.z));
        if(_S1753 >= end_2)
        {
            break;
        }
        bool _S1754;
        if((next_3.x) < (next_3.y))
        {
            _S1754 = (next_3.x) < (next_3.z);
        }
        else
        {
            _S1754 = false;
        }
        if(_S1754)
        {
            next_3[int(0)] = next_3[int(0)] + inverse_2.x;
            voxel_20[int(0)] = voxel_20[int(0)] + _S1752.x;
        }
        else
        {
            if((next_3.y) < (next_3.z))
            {
                next_3[int(1)] = next_3[int(1)] + inverse_2.y;
                voxel_20[int(1)] = voxel_20[int(1)] + _S1752.y;
            }
            else
            {
                next_3[int(2)] = next_3[int(2)] + inverse_2.z;
                voxel_20[int(2)] = voxel_20[int(2)] + _S1752.z;
            }
        }
        if(!GiInside_0(voxel_20, size_17))
        {
            return 1.0f;
        }
        GiVoxel_0 found_9 = gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)];
        if(((gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)].albedo_0) >> int(24)) != 0U)
        {
            bool _S1755;
            if(!clear_1)
            {
                _S1755 = (dot(GiVoxelNormal_0(found_9.normal_0), direction_38)) > -0.5f;
            }
            else
            {
                _S1755 = false;
            }
            if(_S1755)
            {
                stepIt_1 = stepIt_1 + 1U;
                continue;
            }
            return _S1753 / end_2;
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
        uint _S1756 = wordIt_1 * 2U;
        halves_0[_S1756] = pair_0.x;
        halves_0[_S1756 + 1U] = pair_0.y;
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
        uint _S1757 = faceIt_0 * 3U;
        faces_2[faceIt_0] = float3(halves_0[_S1757], halves_0[_S1757 + 1U], halves_0[_S1757 + 2U]);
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
        uint _S1758 = wordIt_2 / 4U;
        uint _S1759 = wordIt_2 % 4U;
        uint _S1760;
        if(wordIt_2 < 9U)
        {
            _S1760 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, first_14 + wordIt_2)];
        }
        else
        {
            _S1760 = 0U;
        }
        words_1[_S1758][_S1759] = _S1760;
        wordIt_2 = wordIt_2 + 1U;
    }
    GiCacheUnpackFaces_0(words_1, faces_3);
    return;
}

float GiWorldLevelFaces_0(float3 position_83, float3 normal_70, uint bucket_8, uint level_21, GiClipView_0 clip_35, float3 lifted_0, float lift_0, float share_17, inout float3  sum_6[int(6)])
{
    float side_2 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_21);
    float3 coordinate_11 = position_83 / side_2 - 0.5f;
    int3 _S1761 = int3(floor(coordinate_11));
    float3 _S1762 = coordinate_11 - float3(_S1761);
    uint _S1763 = min(bucket_8, 5U) / 2U;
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
        float3 weights_12 = lerp(1.0f - _S1762, _S1762, float3(corner_7));
        weights_12[_S1763] = 1.0f;
        float weight_11 = weights_12.x * weights_12.y * weights_12.z;
        if(weight_11 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        int3 _S1764 = _S1761 + corner_7;
        uint cell_11 = GiWorldFind_0(_S1764, level_21, bucket_8, false);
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
        float weight_12 = weight_11 * saturate((0.75f - abs(coordinate_11[_S1763] + 0.5f - float(_S1761[_S1763] + corner_7[_S1763]) - where_1[_S1763])) / 0.5f);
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
        float3 target_2 = (float3(_S1764) + where_1) * side_2;
        float weight_14 = weight_13 * GiWorldReach_0(clip_35, lifted_0, target_2 + normal_70 * (lift_0 - dot(target_2 - position_83, normal_70)));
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

bool GiWorldFaces_0(float3 position_84, float3 normal_71, out float3  faces_4[int(6)], out float confidence_0)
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
    bool _S1765;
    if(Skipped_0(4U))
    {
        _S1765 = true;
    }
    else
    {
        _S1765 = (gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldOn_0) == 0U;
    }
    if(_S1765)
    {
        return false;
    }
    uint _S1766 = gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldLevelCount_0 - 1U;
    float _S1767 = min(GiWorldClipLevel_0(position_84), float(_S1766));
    uint _S1768 = GiWorldBucket_0(normal_71);
    uint lower_0 = uint(floor(_S1767));
    float _S1769 = _S1767 - float(lower_0);
    GiClipView_0 clip_36 = GiClipViewAt_0(GiFinestClipHolding_0(position_84, gSetModelInstances_gGi_0[frameIndex_19][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_36.volumeOrigin_1.w;
    float3 _S1770 = position_84 + normal_71 * lift_1;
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
        uint _S1771 = min(lower_0 + passIt_0, _S1766);
        float share_18;
        if(passIt_0 == 0U)
        {
            share_18 = 1.0f - _S1769;
        }
        else
        {
            share_18 = _S1769;
        }
        if(share_18 <= 0.0f)
        {
            passIt_0 = passIt_0 + 1U;
            continue;
        }
        float _S1772 = GiWorldLevelFaces_0(position_84, normal_71, _S1768, _S1771, clip_36, _S1770, lift_1, share_18, faces_4);
        confidence_0 = confidence_0 + share_18 * _S1772;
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

GiSample_0 GiWorldBlend_0(GiSample_0 sample_10, float3 position_85, float3 normal_72)
{
    GiSample_0 _S1773 = sample_10;
    float3  faces_5[int(6)];
    float confidence_1;
    bool _S1774 = GiWorldFaces_0(position_85, normal_72, faces_5, confidence_1);
    if(!_S1774)
    {
        return _S1773;
    }
    float keep_0;
    if(_S1773.valid_1)
    {
        keep_0 = 1.0f - confidence_1;
    }
    else
    {
        keep_0 = 0.0f;
    }
    float take_0 = 1.0f - keep_0;
    _S1773.r_6 = _S1773.r_6 * keep_0 + float4(faces_5[int(0)].x, faces_5[int(1)].x, faces_5[int(2)].x, faces_5[int(3)].x) * take_0;
    _S1773.g_1 = _S1773.g_1 * keep_0 + float4(faces_5[int(0)].y, faces_5[int(1)].y, faces_5[int(2)].y, faces_5[int(3)].y) * take_0;
    _S1773.b_2 = _S1773.b_2 * keep_0 + float4(faces_5[int(0)].z, faces_5[int(1)].z, faces_5[int(2)].z, faces_5[int(3)].z) * take_0;
    _S1773.z_0 = _S1773.z_0 * keep_0 + float4(faces_5[int(4)].x, faces_5[int(5)].x, faces_5[int(4)].y, faces_5[int(5)].y) * take_0;
    _S1773.last_4.xy = _S1773.last_4.xy * keep_0 + float2(faces_5[int(4)].z, faces_5[int(5)].z) * take_0;
    _S1773.valid_1 = true;
    return _S1773;
}

GiSample_0 GiSampleSurface_0(float3 position_86, float3 normal_73, float3 view_49, GiSeen_0 seen_13, bool retry_0, out bool moving_9, bool world_0)
{
    float3 bias_5 = GiSurfaceBias_1(position_86, normal_73, view_49, moving_9);
    GiSample_0 sample_11 = GiSampleAt_0(position_86, normal_73, bias_5, seen_13);
    bool _S1775;
    if(retry_0)
    {
        _S1775 = !sample_11.valid_1;
    }
    else
    {
        _S1775 = false;
    }
    if(_S1775)
    {
        _S1775 = sample_11.inside_0;
    }
    else
    {
        _S1775 = false;
    }
    GiSample_0 sample_12;
    if(_S1775)
    {
        sample_12 = GiSampleAt_0(position_86, normal_73, bias_5 * 2.0f, seen_13);
    }
    else
    {
        sample_12 = sample_11;
    }
    if(world_0)
    {
        _S1775 = !moving_9;
    }
    else
    {
        _S1775 = false;
    }
    if(_S1775)
    {
        GiSample_0 _S1776 = GiWorldBlend_0(sample_12, position_86, normal_73);
        sample_12 = _S1776;
    }
    return sample_12;
}

void GiMarkSeenHit_0(float3 position_87, float3 bias_6, float width_7)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) == 0U)
    {
        return;
    }
    uint _S1777 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_12 = 0U;
    float remaining_7 = 1.0f;
    for(;;)
    {
        bool _S1778;
        if(clipIt_12 < _S1777)
        {
            _S1778 = remaining_7 > 0.0f;
        }
        else
        {
            _S1778 = false;
        }
        if(_S1778)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_37 = GiClipViewAt_0(clipIt_12);
        float weight_15 = GiClipWeight_0(clip_37, position_87);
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
        float _S1779 = clip_37.volumeOrigin_1.w;
        bool _S1780;
        if(width_7 > _S1779)
        {
            _S1780 = true;
        }
        else
        {
            uint _S1781 = clip_37.frameStamp_1 % period_0;
            _S1780 = _S1781 != 0U;
        }
        if(_S1780)
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        int3 _S1782 = int3(floor((position_87 + bias_6 * _S1779 - clip_37.volumeOrigin_1.xyz) / _S1779 / 4.0f));
        uint3 blocks_0 = GiLevelVoxels_0(clip_37.volumeSize_1.xyz, 2U);
        if(!GiInside_0(_S1782, blocks_0))
        {
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;
            continue;
        }
        uint index_17 = clip_37.flagFirst_1 + GiVoxelIndex_0(uint3(_S1782), blocks_0) * 3U + 2U;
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
    float _S1783;
    if(sample_13.valid_1)
    {
        _S1783 = saturate(sample_13.last_4.w / 0.20000000298023224f);
    }
    else
    {
        _S1783 = 0.0f;
    }
    return _S1783;
}

GiScreen_0 GiScreenNone_0()
{
    float4x4 _S1784 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1785 = (float4)0.0f;
    ViewData_0 _S1786 = { _S1784, _S1785, _S1784, _S1785, _S1784, _S1785, _S1785, 0.0f, 0.0f, 0.0f, 0U, 0U, 0U, 0U, 0U };
    int2 _S1787 = (int2)int(0);
    float3 _S1788 = (float3)0.0f;
    GiScreen_0 screen_6;
    screen_6.valid_0 = false;
    screen_6.view_12 = _S1786;
    screen_6.pixel_0 = _S1787;
    screen_6.position_8 = _S1788;
    screen_6.normal_11 = _S1788;
    screen_6.metersPerPixel_0 = 0.0f;
    screen_6.turn_0 = 0U;
    screen_6.around_0 = _S1788;
    screen_6.valid_0 = false;
    screen_6.around_0 = (float3)-1.0f;
    return screen_6;
}

float3 TracedNearLight_0(GiData_0 gi_27, float3 position_88, float3 normal_74, float bias_7, float voxel_21, float3 fallback_0)
{
    float2 _S1789 = TracedRandom_1(gFragmentPixel_0 + uint2(17U, 59U));
    float3 t_8;
    float3 b_8;
    ShadowBasis_0(normal_74, t_8, b_8);
    float3 _S1790 = (float3)0.0f;
    uint rayIt_0 = 0U;
    float3 light_41 = _S1790;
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
        float2 u_10 = frac(_S1789 + float(rayIt_0) * float2(0.75487768650054932f, 0.56984031200408936f));
        float _S1791 = 6.2831854820251465f * u_10.y;
        float2 disk_1 = sqrt(u_10.x) * float2(cos(_S1791), sin(_S1791));
        float4 ray_5 = GiNearTrace_1(gi_27, position_88, normal_74, normalize(disk_1.x * t_8 + disk_1.y * b_8 + sqrt(max(1.0f - dot(disk_1, disk_1), 0.0f)) * normal_74), bias_7, voxel_21, false, GiScreenNone_0());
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

void TracedIndirect_0(float3 position_89, float3 normal_75, float3 direction_39, float roughness_28, float3 nearNormal_1, float nearBias_1, float width_8, out float3 indirect_3, out float3 specularRadiance_0)
{
    float3 reflected_2 = DominantDirection_0(normal_75, reflect(direction_39, normal_75), roughness_28);
    specularRadiance_0 = EnvironmentRadiance_1(int(0), reflected_2, roughness_28);
    bool _S1792 = TracedIndirectSeen_0(position_89, normal_75, indirect_3);
    if(_S1792)
    {
        float3 _S1793 = EnvironmentIrradiance_0(int(0), normal_75, position_89.y);
        specularRadiance_0 = lerp(specularRadiance_0 * saturate(Luminance_0(indirect_3) / max(Luminance_0(_S1793), 9.9999997473787516e-05f)), indirect_3, (float3)ReflectionIndirectShare_0(roughness_28, EnvironmentSeenWhole_0(indirect_3, _S1793)));
        if(TracedGlossyHere_0())
        {
            return;
        }
        GiData_0 _S1794 = GiClip_0(0U);
        uint clipIt_13 = 0U;
        for(;;)
        {
            if(clipIt_13 < (_S1794.clipCount_0))
            {
            }
            else
            {
                break;
            }
            GiData_0 clip_38 = GiClip_0(clipIt_13);
            int3 _S1795 = int3(floor(GiVoxelCoordinate_0(clip_38, position_89 + normal_75 * (0.5f * clip_38.volumeOrigin_0.w), 0U)));
            if(!GiInside_0(_S1795, GiLevelSize_0(clip_38, 0U)))
            {
                clipIt_13 = clipIt_13 + 1U;
                continue;
            }
            GiSample_0 held_5 = GiSampleVoxel_0(GiClipViewAt_0(clipIt_13), _S1795);
            if(held_5.valid_1)
            {
                specularRadiance_0 = GiEvaluate_0(held_5, reflected_2);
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
        voxel_22 = GiNearVoxelSize_0(position_89);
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
    bool _S1796;
    if(single_0)
    {
        bool _S1797 = GiHitSample_0(gi_28, position_89, nearNormal_1, position_89 - direction_39, sample_14);
        _S1796 = _S1797;
    }
    else
    {
        _S1796 = false;
    }
    if(!_S1796)
    {
        GiSeen_0 _S1798 = GiSeenNone_0();
        GiSeen_0 seen_14;
        if(!single_0)
        {
            GiSeen_0 _S1799 = GiSeenAt_0(position_89, normal_75);
            seen_14 = _S1799;
        }
        else
        {
            seen_14 = _S1798;
        }
        GiSample_0 _S1800 = GiSampleSurface_0(position_89, normal_75, - direction_39, seen_14, voxel_22 <= 0.0f, moving_10, false);
        sample_14 = _S1800;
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
        GiMarkSeenHit_0(position_89, GiSurfaceBias_0(normal_75, - direction_39, false), width_8);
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
    float3 _S1801;
    if(sample_14.valid_1)
    {
        _S1801 = GiEvaluate_0(sample_14, normal_75);
    }
    else
    {
        float _S1802;
        if(sample_14.inside_0)
        {
            _S1802 = 0.0f;
        }
        else
        {
            _S1802 = -1.0f;
        }
        _S1801 = (float3)_S1802;
    }
    indirect_3 = _S1801;
    if((_S1801.x) >= 0.0f)
    {
        if(trust_0 < 1.0f)
        {
            float3 _S1803 = TracedNearLight_0(gi_28, position_89, nearNormal_1, nearBias_1, voxel_22, indirect_3);
            indirect_3 = lerp(_S1803, indirect_3, (float3)trust_0);
        }
        specularRadiance_0 = lerp(indirect_3, GiEvaluate_0(sample_14, reflected_2), (float3)trust_0);
    }
    else
    {
        indirect_3 = EnvironmentIrradiance_0(int(0), normal_75, position_89.y);
    }
    return;
}

float TracedGlossyDensity_0(float3 normal_76, float3 view_50, float alpha_6, float3 direction_40)
{
    if((dot(normal_76, direction_40)) <= 0.0f)
    {
        return 0.0f;
    }
    float _S1804 = max(dot(normal_76, view_50), 9.9999997473787516e-05f);
    float nDotH_3 = saturate(dot(normal_76, normalize(view_50 + direction_40)));
    float alpha2_2 = alpha_6 * alpha_6;
    float d_16 = nDotH_3 * nDotH_3 * (alpha2_2 - 1.0f) + 1.0f;
    return 2.0f * _S1804 / (_S1804 + sqrt(alpha2_2 + (1.0f - alpha2_2) * _S1804 * _S1804)) * alpha2_2 / (3.1415927410125732f * d_16 * d_16) / (4.0f * _S1804);
}

float3 TracedLobeLights_0(TracedLobe_0 at_40)
{
    uint frameIndex_20 = gPushConstants_0.frameIndex_0;
    bool cells_5;
    uint2 _S1805 = TracedLightRange_0(at_40.position_44, cells_5);
    float _S1806 = 0.0010000000474974513f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].exposure_1, 9.99999997475242708e-07f);
    float3 _S1807 = (float3)0.0f;
    uint lightIt_4 = 0U;
    float3 total_7 = _S1807;
    for(;;)
    {
        if(lightIt_4 < (_S1805.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_13;
        if(cells_5)
        {
            lightIndex_13 = gSetModelInstances_gGiLightIndices_0[frameIndex_20].Load(_S1805.x + lightIt_4);
        }
        else
        {
            lightIndex_13 = lightIt_4;
        }
        LightData_0 light_42 = gSetModelInstances_gLights_0.Load(lightIndex_13);
        float3 toLight_21;
        float falloff_3 = LightFalloff_0(light_42, at_40.position_44, toLight_21);
        bool _S1808;
        if(falloff_3 <= 0.0f)
        {
            _S1808 = true;
        }
        else
        {
            _S1808 = (dot(at_40.geometryNormal_10, toLight_21)) <= 0.0f;
        }
        if(_S1808)
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float3 _S1809 = light_42.intensity_0.xyz;
        float3 gives_0 = at_40.through_7 * TracedGlossyDensity_0(at_40.normal_34, at_40.view_37, at_40.alpha_1, toLight_21) * _S1809 * falloff_3;
        if(!((Luminance_0(gives_0)) >= _S1806))
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float shadow_7;
        if((LightWaterHeld_0(lightIndex_13, light_42, at_40.position_44)) < 1.0f)
        {
            float reach_7;
            if((light_42.type_0) == 0U)
            {
                reach_7 = 1.00000001504746622e+30f;
            }
            else
            {
                reach_7 = distance(light_42.positionRange_0.xyz, at_40.position_44) - at_40.push_0;
            }
            float _S1810 = ShadowOccluder_0(at_40.position_44 + at_40.geometryNormal_10 * at_40.push_0, toLight_21, reach_7, true);
            if(_S1810 >= 0.0f)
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
        float3 water_3 = LightWater_1(lightIndex_13, light_42, at_40.position_44, at_40.geometryNormal_10, toLight_21, (float3)shadow_7);
        if(all(water_3 <= 0.0f))
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float3 _S1811;
        if(any(water_3 != 1.0f))
        {
            _S1811 = at_40.through_7 * TracedGlossyDensity_0(at_40.normal_34, at_40.view_37, at_40.alpha_1, toLight_21) * _S1809 * falloff_3 * water_3;
        }
        else
        {
            _S1811 = gives_0;
        }
        total_7 = total_7 + _S1811;
        lightIt_4 = lightIt_4 + 1U;
    }
    return total_7;
}

float EmitterWalk_0(float3 position_90, float3 normal_77, float3 point_14, out uint triangle_3)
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
        uint _S1812 = node_2 + 1U;
        EmitterNode_0 firstNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1812);
        EmitterNode_0 secondNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_1);
        float first_15 = EmitterImportance_0(firstNode_0, position_90, normal_77);
        float other_5 = EmitterImportance_0(secondNode_0, position_90, normal_77);
        float _S1813 = first_15 + other_5;
        if(!(_S1813 > 0.0f))
        {
            return 0.0f;
        }
        float3 _S1814 = (float3)0.0f;
        float3 _S1815 = max(max(firstNode_0.low_0.xyz - point_14, point_14 - firstNode_0.high_0.xyz), _S1814);
        float3 _S1816 = max(max(secondNode_0.low_0.xyz - point_14, point_14 - secondNode_0.high_0.xyz), _S1814);
        bool toFirst_0 = (dot(_S1815, _S1815)) <= (dot(_S1816, _S1816));
        float _S1817;
        if(toFirst_0)
        {
            _S1817 = first_15;
        }
        else
        {
            _S1817 = other_5;
        }
        float probability_4 = probability_3 * (_S1817 / _S1813);
        if(toFirst_0)
        {
            node_2 = _S1812;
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

float EmitterDensity_0(float3 position_91, float3 normal_78, float3 point_15)
{
    uint triangle_4;
    float probability_5 = EmitterWalk_0(position_91, normal_78, point_15, triangle_4);
    if(!(probability_5 > 0.0f))
    {
        return 0.0f;
    }
    EmitterTriangle_0 emitter_1 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_4);
    float3 across_11 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S1818 = max(length(across_11), 1.00000000317107685e-30f);
    float3 offset_9 = point_15 - position_91;
    float distance2_2 = dot(offset_9, offset_9);
    float cosine_14 = - dot(across_11 / _S1818, offset_9 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));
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
        cosine_15 = probability_5 / (0.5f * _S1818) * distance2_2 / cosine_15;
    }
    else
    {
        cosine_15 = 0.0f;
    }
    return cosine_15;
}

float3 TracedGlossyEmitters_0(float3 position_92, float3 geometryNormal_18, float3 normal_79, float3 view_51, float alpha_7, float push_2, float nearest2_5, float3 take_1, float least_3, uint2 pixel_13, bool balanced_0)
{
    EmitterRandom_0 random_12 = EmitterRandomAt_0(pixel_13 ^ uint2(32586U, 7047U), TracedFrame_0());
    EmitterReservoir_0 reservoir_5 = EmitterEmpty_0();
    EmitterPoint_0 chosen_2;
    float3 _S1819 = (float3)0.0f;
    chosen_2.position_63 = _S1819;
    chosen_2.normal_52 = _S1819;
    chosen_2.emission_7 = _S1819;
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
        uint triangle_5 = EmitterPick_0(random_12, position_92, normal_79, probability_6);
        float2 barycentrics_6 = EmitterBarycentrics_0(random_12);
        if(triangle_5 == 4294967295U)
        {
            candidateIt_3 = candidateIt_3 + 1U;
            continue;
        }
        EmitterPoint_0 point_16 = EmitterPointAt_0(triangle_5, barycentrics_6);
        float3 offset_10 = point_16.position_63 - position_92;
        float distance2_3 = dot(offset_10, offset_10);
        float3 toPoint_4 = offset_10 * rsqrt(max(distance2_3, 1.00000000317107685e-30f));
        float emitted_2 = - dot(point_16.normal_52, toPoint_4);
        float emitted_3;
        if(point_16.doubleSided_0)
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
            lobe_3 = TracedGlossyDensity_0(normal_79, view_51, alpha_7, toPoint_4);
        }
        else
        {
            lobe_3 = 0.0f;
        }
        float gives_1 = lobe_3 * max(emitted_3, 0.0f) / max(distance2_3, nearest2_5);
        float target_3 = Luminance_0(point_16.emission_7) * gives_1;
        bool _S1820 = EmitterReservoir_Add_0(reservoir_5, triangle_5, barycentrics_6, target_3, target_3 * point_16.area_1 / max(probability_6, 1.00000000317107685e-30f), random_12);
        float chosenGives_1;
        float chosenLobe_1;
        if(_S1820)
        {
            chosen_2 = point_16;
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
    reservoir_5.count_8 = 1.0f;
    EmitterReservoir_Finish_0(reservoir_5);
    if((reservoir_5.triangle_0) == 4294967295U)
    {
        return _S1819;
    }
    float3 estimate_0 = chosen_2.emission_7 * chosenGives_0 * reservoir_5.weight_7;
    float3 estimate_1;
    if(balanced_0)
    {
        float light_43 = EmitterDensity_0(position_92, normal_79, chosen_2.position_63);
        estimate_1 = estimate_0 * (light_43 / (light_43 + chosenLobe_0));
    }
    else
    {
        estimate_1 = estimate_0;
    }
    float takes_0 = Luminance_0(take_1 * estimate_1);
    if(takes_0 < least_3)
    {
        float chance_0 = takes_0 / least_3;
        float _S1821 = EmitterRandom_Next_0(random_12);
        if(!(_S1821 < chance_0))
        {
            return _S1819;
        }
        estimate_1 = estimate_1 / chance_0;
    }
    float3 origin_22 = position_92 + geometryNormal_18 * push_2;
    float3 ray_6 = chosen_2.position_63 - origin_22;
    float span_2 = length(ray_6);
    float _S1822 = ShadowOccluder_0(origin_22, ray_6 / max(span_2, 1.00000000317107685e-30f), span_2 * 0.99900001287460327f, (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).movingBvh_1) != 0U);
    if(_S1822 >= 0.0f)
    {
        return _S1819;
    }
    return estimate_1;
}

float3 TracedPath_0(GlassPath_0 path_2, TracedCone_0 cone_5, float traveled_0, float roughness_29, uint queryCount_0, bool reflection_1, TracedLobe_0 lobe_4, float3 take_2, float least_4, out float t_9, out bool valid_3, out bool moving_11, out float3 highlights_0, out float3 own_0)
{
    uint lastDrawn_0;
    uint lobeIt_0;
    uint lobeCount_0;
    uint requestIt_0;
    bool reached_0;
    bool mirror_0;
    bool _S1823;
    bool _S1824;
    bool _S1825;
    bool _S1826;
    bool _S1827;
    bool fromGlass_1;
    bool _S1828;
    bool _S1829;
    bool mirroring_0;
    bool going_0;
    float3 light_44;
    float3 direction_41;
    float3 light_45;
    float share_19;
    GlassPath_0 _S1830 = path_2;
    TracedCone_0 _S1831 = cone_5;
    uint _S1832 = gPushConstants_0.frameIndex_0;
    float3 _S1833 = (float3)0.0f;
    t_9 = 60000.0f;
    valid_3 = false;
    moving_11 = false;
    bool _S1834 = !reflection_1;
    BvhHit_0 _S1835 = BvhNothing_0(1.00000001504746622e+30f);
    gTracedHitEmission_0 = _S1833;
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
    uint _S1836 = MetalBounceCount_0(reflection_1);
    TracedCone_0 mirrorCone_0 = _S1831;
    TracedIndirectRequest_0 _S1837 = TracedIndirectNone_0();
    TracedIndirectRequest_0  requests_0[int(2)];
    requests_0[int(0)] = _S1837;
    requests_0[int(1)] = _S1837;
    bool going_1 = true;
    bool mirroring_1 = false;
    float3 mirrorOrigin_0 = _S1833;
    float3 mirrorDirection_0 = _S1833;
    BvhHit_0 hit_18 = _S1835;
    bool fromGlass_2 = _S1834;
    float3 mirrorWeight_0 = _S1833;
    uint queryIt_0 = 0U;
    uint bounceIt_0 = queryCount_0;
    uint bouncesLeft_0 = _S1836;
    uint lobeCount_1 = 1U;
    float _S1838 = traveled_0;
    float3 light_46 = _S1833;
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
        float _S1839 = _S1838;
        [loop]
        for(;;)
        {
            bool _S1840;
            if(queryIt_1 < lobeIt_0)
            {
                if(going_1)
                {
                    _S1840 = true;
                }
                else
                {
                    _S1840 = mirroring_2;
                }
            }
            else
            {
                _S1840 = false;
            }
            if(_S1840)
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
            bool _S1841 = GlassReflectionsOn_0();
            if(_S1841)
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
                light_44 = _S1830.origin_14;
            }
            if(reached_0)
            {
                direction_41 = mirrorDirection_1;
            }
            else
            {
                direction_41 = _S1830.direction_28;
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
            BvhHit_0 _S1842 = BvhTraceInstances_0(light_44, direction_41, 1.00000001504746622e+30f, false, 3U | lobeCount_0, instance_9);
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
                _S1823 = true;
            }
            else
            {
                _S1823 = !mirror_0;
            }
            if(reached_0)
            {
                uint _S1843 = queryIt_1 + 1U;
                bool _S1844 = reached_0;
                reached_0 = _S1823;
                mirror_0 = _S1844;
                hit_18 = _S1842;
                mirroring_0 = false;
                queryIt_0 = _S1843;
                break;
            }
            bool _S1845 = queryIt_1 == 0U;
            if(_S1845)
            {
                _S1824 = BvhHitSomething_0(_S1842);
            }
            else
            {
                _S1824 = false;
            }
            if(_S1824)
            {
                t_9 = _S1842.t_0;
            }
            TracedLobe_0 bounce_4;
            if(!mirror_0)
            {
                _S1825 = bouncesLeft_1 > 0U;
            }
            else
            {
                _S1825 = false;
            }
            if(_S1825)
            {
                _S1826 = (queryIt_1 + 1U) < lobeIt_0;
            }
            else
            {
                _S1826 = false;
            }
            if(_S1826)
            {
                bool _S1846 = TracedMirror_0(_S1830, _S1842, lobeCount_2 - 1U, _S1831.width_3 + _S1831.spread_13 * (_S1839 + _S1842.t_0), bounce_4);
                _S1827 = _S1846;
            }
            else
            {
                _S1827 = false;
            }
            float3 mirrorDirection_2;
            float3 mirrorWeight_2;
            if(_S1827)
            {
                uint _S1847 = bouncesLeft_1 - 1U;
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S1842.moves_0;
                }
                moving_11 = fromGlass_1;
                float _S1848 = _S1831.width_3 + _S1831.spread_13 * (_S1839 + _S1842.t_0);
                _S1831.width_3 = _S1848;
                bounce_4.push_0 = max(1.5f * _S1848, 9.9999997473787516e-05f * _S1842.t_0);
                _S1831.spread_13 = _S1831.spread_13 + bounce_4.alpha_1;
                lobes_0[lobeCount_2] = bounce_4;
                uint _S1849 = lobeCount_2 + 1U;
                going_0 = true;
                mirroring_0 = false;
                light_45 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                reached_1 = false;
                fromGlass_3 = false;
                mirrorWeight_2 = mirrorWeight_1;
                lastDrawn_0 = lobeCount_2;
                bouncesLeft_1 = _S1847;
                lobeCount_2 = _S1849;
                _S1839 = 0.0f;
                uint _S1850 = queryIt_1 + 1U;
                going_1 = going_0;
                mirroring_2 = mirroring_0;
                mirrorOrigin_1 = light_45;
                mirrorDirection_1 = mirrorDirection_2;
                mirror_1 = reached_0;
                hit_19 = _S1842;
                mirrorWeight_1 = mirrorWeight_2;
                queryIt_1 = _S1850;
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
                    fromGlass_1 = _S1842.moves_0;
                }
                moving_11 = fromGlass_1;
                GlassSurface_0 surface_19 = GlassSurfaceAt_0(_S1830.origin_14, _S1830.direction_28, _S1842, _S1832);
                if(reflection_1)
                {
                    _S1828 = _S1845;
                }
                else
                {
                    _S1828 = false;
                }
                if(_S1828)
                {
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {
                        _S1829 = !_S1842.frontFace_0;
                    }
                    else
                    {
                        _S1829 = false;
                    }
                    _S1830.inside_2 = _S1829;
                    if(_S1829)
                    {
                        light_45 = surface_19.material_0.attenuationColor_0.xyz;
                    }
                    else
                    {
                        light_45 = (float3)1.0f;
                    }
                    _S1830.attenuationColor_2 = light_45;
                    if(_S1830.inside_2)
                    {
                        share_19 = surface_19.material_0.transmission_0.z;
                    }
                    else
                    {
                        share_19 = 0.0f;
                    }
                    _S1830.attenuationDistance_1 = share_19;
                    if(!_S1830.inside_2)
                    {
                        mirroring_0 = !_S1841;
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
                            float4 _S1851 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_19.texCoord01_9), 0.0f);
                            glassRoughness_0 = surface_19.material_0.roughness_0 * _S1851.x;
                        }
                        else
                        {
                            glassRoughness_0 = surface_19.material_0.roughness_0;
                        }
                        float _S1852 = max(dot(surface_19.normal_40, - _S1830.direction_28), 9.9999997473787516e-05f);
                        requests_0[int(0)].wanted_0 = true;
                        requests_0[int(0)].position_45 = surface_19.position_47;
                        requests_0[int(0)].normal_35 = surface_19.normal_40;
                        requests_0[int(0)].direction_26 = _S1830.direction_28;
                        requests_0[int(0)].roughness_20 = glassRoughness_0;
                        requests_0[int(0)].nearNormal_0 = surface_19.normal_40;
                        requests_0[int(0)].nearBias_0 = 0.0f;
                        requests_0[int(0)].width_4 = -1.0f;
                        requests_0[int(0)].diffuse_1 = _S1833;
                        requests_0[int(0)].specular_2 = EnvironmentBrdf_0((float3)surface_19.f0_5, 1.0f, glassRoughness_0, _S1852);
                    }
                }
                float _S1853 = _S1839 + _S1842.t_0;
                if(_S1841)
                {
                    _S1829 = !_S1830.inside_2;
                }
                else
                {
                    _S1829 = false;
                }
                if(_S1829)
                {
                    float fresnel_1 = FresnelSchlick_0((float3)surface_19.f0_5, 1.0f, saturate(dot(- _S1830.direction_28, surface_19.normal_40))).x;
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {
                        share_19 = fresnel_1;
                    }
                    else
                    {
                        share_19 = 2.0f * fresnel_1 / (1.0f + fresnel_1);
                    }
                    uint _S1854 = lobeIt_0 + 1U;
                    float3 _S1855 = surface_19.position_47 + surface_19.normal_40 * surface_19.eps_0;
                    float3 _S1856 = reflect(_S1830.direction_28, surface_19.normal_40);
                    float3 _S1857 = _S1830.throughput_0 * share_19;
                    mirrorCone_0 = _S1831;
                    mirrorCone_0.width_3 = mirrorCone_0.width_3 + _S1831.spread_13 * _S1853;
                    mirroring_0 = true;
                    light_45 = _S1855;
                    mirrorDirection_2 = _S1856;
                    mirrorWeight_2 = _S1857;
                    requestIt_0 = _S1854;
                }
                else
                {
                    mirroring_0 = false;
                    light_45 = mirrorOrigin_1;
                    mirrorDirection_2 = mirrorDirection_1;
                    mirrorWeight_2 = mirrorWeight_1;
                    requestIt_0 = lobeIt_0;
                }
                bool _S1858 = GlassPathStep_0(_S1830, surface_19, _S1832, true);
                if(!_S1858)
                {
                    valid_3 = true;
                    going_0 = false;
                }
                else
                {
                    going_0 = mirror_0;
                }
                fromGlass_1 = true;
                share_19 = _S1853;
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
                share_19 = _S1839;
            }
            reached_1 = _S1823;
            fromGlass_3 = fromGlass_1;
            lobeIt_0 = requestIt_0;
            _S1839 = share_19;
            uint _S1850 = queryIt_1 + 1U;
            going_1 = going_0;
            mirroring_2 = mirroring_0;
            mirrorOrigin_1 = light_45;
            mirrorDirection_1 = mirrorDirection_2;
            mirror_1 = reached_0;
            hit_19 = _S1842;
            mirrorWeight_1 = mirrorWeight_2;
            queryIt_1 = _S1850;
        }
        requests_0[int(1)] = _S1837;
        if(reached_0)
        {
            if(mirror_0)
            {
                light_44 = mirrorOrigin_1;
            }
            else
            {
                light_44 = _S1830.origin_14;
            }
            if(mirror_0)
            {
                direction_41 = mirrorDirection_1;
            }
            else
            {
                direction_41 = _S1830.direction_28;
            }
            float3 seen_15;
            bool _S1859 = !mirror_0;
            if(_S1859)
            {
                _S1823 = _S1834;
            }
            else
            {
                _S1823 = false;
            }
            if(_S1823)
            {
                _S1824 = lobeCount_2 == 1U;
            }
            else
            {
                _S1824 = false;
            }
            if(_S1824)
            {
                _S1825 = BvhHitSomething_0(hit_18);
            }
            else
            {
                _S1825 = false;
            }
            if(_S1825)
            {
                _S1826 = !hit_18.capped_0;
            }
            else
            {
                _S1826 = false;
            }
            if(_S1826)
            {
                bool _S1860 = TracedScreenSeen_0(light_44 + direction_41 * hit_18.t_0, hit_18.normal_2, direction_41, (hit_18.flags_3) >> 8U, seen_15);
                _S1827 = _S1860;
            }
            else
            {
                _S1827 = false;
            }
            if(_S1827)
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
                light_45 = light_46 + _S1830.throughput_0 * seen_15;
                lobeCount_0 = lobeCount_2;
            }
            else
            {
                if(_S1859)
                {
                    _S1831.width_3 = _S1831.width_3 + _S1831.spread_13 * _S1839;
                }
                float shadedT_0;
                bool shadedValid_0;
                bool shadedMoving_0;
                TracedCone_0 _S1861;
                if(mirror_0)
                {
                    _S1861 = mirrorCone_0;
                }
                else
                {
                    _S1861 = _S1831;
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
                float3 radiance_16 = TracedShade_0(hit_18, light_44, direction_41, _S1861, share_19, fromGlass_1, shadedT_0, shadedValid_0, shadedMoving_0, requests_0[int(1)]);
                if(moving_11)
                {
                    _S1828 = true;
                }
                else
                {
                    _S1828 = shadedMoving_0;
                }
                moving_11 = _S1828;
                if(mirror_0)
                {
                    if(shadedValid_0)
                    {
                        light_45 = mirrorWeight_1 * radiance_16;
                    }
                    else
                    {
                        light_45 = _S1833;
                    }
                    float3 light_47 = light_46 + light_45;
                    if(requests_0[int(1)].wanted_0)
                    {
                        _S1829 = shadedValid_0;
                    }
                    else
                    {
                        _S1829 = false;
                    }
                    requests_0[int(1)].wanted_0 = _S1829;
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * mirrorWeight_1;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * mirrorWeight_1;
                    gTracedHitEmission_0 = _S1833;
                    gTracedHitEmitter_0 = false;
                    light_45 = light_47;
                    lobeCount_0 = lobeCount_2;
                }
                else
                {
                    valid_3 = shadedValid_0;
                    float3 light_48 = light_46 + _S1830.throughput_0 * radiance_16;
                    gTracedHitEmission_0 = gTracedHitEmission_0 * _S1830.throughput_0;
                    if(PathSamples_0())
                    {
                        _S1829 = requests_0[int(1)].wanted_0;
                    }
                    else
                    {
                        _S1829 = false;
                    }
                    if(_S1829)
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
                        last_9.position_44 = requests_0[int(1)].position_45;
                        last_9.geometryNormal_10 = requests_0[int(1)].nearNormal_0;
                        last_9.normal_34 = requests_0[int(1)].normal_35;
                        last_9.view_37 = - requests_0[int(1)].direction_26;
                        last_9.alpha_1 = max(requests_0[int(1)].roughness_20 * requests_0[int(1)].roughness_20, 0.0010000000474974513f);
                        last_9.push_0 = requests_0[int(1)].nearBias_0;
                        last_9.through_7 = requests_0[int(1)].specular_2 * _S1830.throughput_0;
                        last_9.direction_25 = requests_0[int(1)].direction_26;
                        last_9.drawn_3 = false;
                        lobes_0[lobeCount_2] = last_9;
                        lobeCount_0 = lobeCount_2 + 1U;
                    }
                    else
                    {
                        lobeCount_0 = lobeCount_2;
                    }
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * _S1830.throughput_0;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * _S1830.throughput_0;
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
            TracedIndirect_0(request_1.position_45, request_1.normal_35, request_1.direction_26, request_1.roughness_20, request_1.nearNormal_0, request_1.nearBias_0, request_1.width_4, indirect_4, specularRadiance_1);
            light_44 = light_44 + (request_1.diffuse_1 * indirect_4 + request_1.specular_2 * specularRadiance_1);
            requestIt_0 = requestIt_0 + 1U;
        }
        requests_0[int(0)] = _S1837;
        if(!GlassReflectionsOn_0())
        {
            _S1823 = true;
        }
        else
        {
            _S1823 = !reached_0;
        }
        if(_S1823)
        {
            _S1824 = true;
        }
        else
        {
            _S1824 = !mirror_0;
        }
        if(_S1824)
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
        _S1838 = _S1839;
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
            float3 _S1862 = TracedLobeLights_0(at_41);
            light_45 = light_45 + _S1862;
        }
        bounceIt_0 = bounceIt_0 + 1U;
    }
    highlights_0 = _S1833;
    own_0 = _S1833;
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
                float _S1863 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_44, lobes_0[lastDrawn_0].normal_34, gTracedHitPoint_0);
                if(_S1863 > 0.0f)
                {
                    _S1838 = lobeDensity_0 / _S1863;
                }
                else
                {
                    _S1838 = 1.0f;
                }
                share_19 = _S1838;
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
            float _S1864 = at_42.push_0;
            float3 _S1865 = TracedGlossyEmitters_0(at_42.position_44, at_42.geometryNormal_10, at_42.normal_34, at_42.view_37, at_42.alpha_1, at_42.push_0, _S1864 * _S1864, take_2 * at_42.through_7, least_4, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_42.drawn_3);
            float3 sampled_2 = at_42.through_7 * _S1865;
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
    return light_45;
}

void AerialPerspectiveBetween_0(float near_1, float far_8, out float3 light_50, out float3 transmittance_2)
{
    float3 _S1866 = (float3)0.0f;
    light_50 = _S1866;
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
    float3 _S1867 = (float3)9.99999997475242708e-07f;
    transmittance_2 = farTransmittance_0 / max(nearTransmittance_1, _S1867);
    light_50 = max(farLight_0 - nearLight_0, _S1866) / max(nearTransmittance_1, _S1867);
    return;
}

void TracedFragmentRays_0(float3 position_93, float3 geometryNormal_19, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_51[int(5)])
{
    TracedCone_0 _S1868 = TracedPixelCone_0(position_93);
    float3 eye_1 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S1869 = distance(eye_1, position_93);
    float _S1870 = 9.9999997473787516e-05f * _S1869;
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
        uint _S1871 = rayIt_1;
        light_51[_S1871] = (float4)0.0f;
        if(traced_2[rayIt_1])
        {
            bool refraction_0 = rayIt_1 >= 2U;
            GlassPath_0 path_3;
            float3 _S1872;
            if(refraction_0)
            {
                _S1872 = directions_0[rayIt_1];
            }
            else
            {
                _S1872 = TracedAboveGeometry_0(directions_0[rayIt_1], geometryNormal_19);
            }
            path_3.direction_28 = _S1872;
            float _S1873;
            if(refraction_0)
            {
                _S1873 = 1.0f;
            }
            else
            {
                _S1873 = 1.5f;
            }
            float _S1874 = max(_S1873 * _S1868.width_3, _S1870);
            bool _S1875;
            if(refraction_0)
            {
                _S1875 = volume_1;
            }
            else
            {
                _S1875 = false;
            }
            float push_3;
            if(_S1875)
            {
                push_3 = GlassRounding_0(position_93, eye_1);
            }
            else
            {
                push_3 = _S1874;
            }
            float3 _S1876;
            if(refraction_0)
            {
                _S1876 = path_3.direction_28;
            }
            else
            {
                _S1876 = geometryNormal_19;
            }
            path_3.origin_14 = position_93 + _S1876 * push_3;
            float3 _S1877 = (float3)1.0f;
            path_3.throughput_0 = _S1877;
            bool _S1878;
            if(refraction_0)
            {
                _S1878 = volume_1;
            }
            else
            {
                _S1878 = false;
            }
            path_3.inside_2 = _S1878;
            float3 _S1879;
            if(_S1878)
            {
                _S1879 = attenuationColor_3;
            }
            else
            {
                _S1879 = _S1877;
            }
            path_3.attenuationColor_2 = _S1879;
            float _S1880;
            if(path_3.inside_2)
            {
                _S1880 = attenuationDistance_2;
            }
            else
            {
                _S1880 = 0.0f;
            }
            path_3.attenuationDistance_1 = _S1880;
            float t_10;
            bool valid_4;
            bool moving_12;
            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S1881 = path_3;
            float _S1882;
            if(refraction_0)
            {
                _S1882 = push_3;
            }
            else
            {
                _S1882 = 0.0f;
            }
            uint _S1883;
            if(refraction_0)
            {
                _S1883 = GlassSurfaceCount_0();
            }
            else
            {
                _S1883 = 3U;
            }
            bool _S1884 = !refraction_0;
            float3 radiance_17 = TracedPath_0(_S1881, _S1868, _S1882, 0.0f, _S1883 + MetalBounceCount_0(_S1884), _S1884, TracedLobeNone_0(), _S1877, 0.0f, t_10, valid_4, moving_12, highlights_1, own_1);
            float3 radiance_18 = radiance_17 + highlights_1;
            bool _S1885;
            if(valid_4)
            {
                _S1885 = t_10 < 60000.0f;
            }
            else
            {
                _S1885 = false;
            }
            float3 radiance_19;
            if(_S1885)
            {
                float3 airLight_4;
                float3 airTransmittance_2;
                AerialPerspectiveBetween_0(_S1869, _S1869 + t_10, airLight_4, airTransmittance_2);
                radiance_19 = radiance_18 * airTransmittance_2 + airLight_4;
            }
            else
            {
                radiance_19 = radiance_18;
            }
            float _S1886;
            if(valid_4)
            {
                _S1886 = 1.0f;
            }
            else
            {
                _S1886 = 0.0f;
            }
            light_51[_S1871] = float4(radiance_19, _S1886);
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
    uint _S1887;
    if(dispersion_0)
    {
        _S1887 = 1U;
    }
    else
    {
        _S1887 = 0U;
    }
    float4 green_0 = traced_3[2U + _S1887];
    if(dispersion_0)
    {
        _S1887 = 2U;
    }
    else
    {
        _S1887 = 0U;
    }
    float4 blue_0 = traced_3[2U + _S1887];
    bool _S1888;
    if(share_20 <= 0.0f)
    {
        _S1888 = true;
    }
    else
    {
        _S1888 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;
    }
    if(_S1888)
    {
        return;
    }
    float3 light_52 = float3(red_0.x, green_0.y, blue_0.z);
    StructuredBuffer<ViewData_0 > _S1889 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1890 = gShadingViewId_0;
    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {
        _S1888 = (_S1889[_S1890].previousEyePosition_0.w) > 1.5f;
    }
    else
    {
        _S1888 = false;
    }
    float3 light_53;
    float count_11;
    if(_S1888)
    {
        float4 kept_22 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1891 = kept_22.w;
        if(_S1891 >= 1.0f)
        {
            float count_12 = min(_S1891, 127.0f) + 1.0f;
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
        float3 _S1892 = light_53 * count_11 * 9.0f;
        float _S1893 = count_11 * 9.0f;
        int y_5 = int(-2);
        float3 sum_7 = _S1892;
        float weights_13 = _S1893;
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
                    _S1888 = y_5 == int(0);
                }
                else
                {
                    _S1888 = false;
                }
                if(_S1888)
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

float3 TransmittedLight_0(float3 normal_80, float3 view_52, float3 position_94, float roughness_31, float ior_7, float thickness_6, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{
    float3 ray_7 = TransmittedRay_0(normal_80, view_52, ior_7);
    StructuredBuffer<ViewData_0 > _S1894 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    float2 local_9;
    float _S1895 = TransmittedInView_0(position_94 + ray_7 * thickness_6, gPushConstants_0.frameIndex_0, viewId_7, local_9);
    uint width_9;
    uint height_5;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_9, height_5, levels_1);
    float4 behind_4 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1894[viewId_7].viewport_0.xy + saturate(local_9) * _S1894[viewId_7].viewport_0.zw) / float2(float(width_9), float(height_5)), log2(float(width_9)) * roughness_31 * saturate(ior_7 * 2.0f - 2.0f));
    uint _S1896 = gPushConstants_0.frameIndex_0;
    float3 seen_16 = TransmissionDecompress_0(behind_4.xyz, _S1894[viewId_7].exposure_1);
    bool _S1897;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        _S1897 = (behind_4.w) > 0.0f;
    }
    else
    {
        _S1897 = false;
    }
    float3 seen_17;
    if(_S1897)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;
        AerialPerspectiveAt_0(_S1896, int(0), saturate(local_9), viewId_7, distance(_S1894[viewId_7].eyePosition_0.xyz, position_94), toHereLight_0, toHereTransmittance_0);
        seen_17 = max(seen_16 - behind_4.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    else
    {
        seen_17 = seen_16;
    }
    float3 _S1898 = EnvironmentRadiance_1(int(0), ray_7, roughness_31);
    float3 fogLight_5;
    float3 fogTransmittance_4;
    FogToSkyFrom_0(_S1896, int(0), ray_7, position_94, roughness_31, fogLight_5, fogTransmittance_4);
    float3 _S1899 = _S1898 * fogTransmittance_4 + fogLight_5;
    float3 water_4;
    bool _S1900 = EnvironmentUnderWater_0(int(0), position_94, ray_7, water_4);
    float3 environment_0;
    if(_S1900)
    {
        environment_0 = water_4;
    }
    else
    {
        environment_0 = _S1899;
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
    float3 _S1901 = (float3)_S1895;
    float3 _S1902 = lerp(environment_0, seen_18, _S1901) * absorbed_0;
    float3 light_54;
    if((traced_4.w) > 0.0f)
    {
        float3 _S1903 = traced_4.xyz;
        light_54 = lerp(lerp(_S1903, seen_18 * absorbed_0, _S1901), _S1903, (float3)TransmittedTracedShare_0(roughness_31, ior_7));
    }
    else
    {
        light_54 = _S1902;
    }
    return light_54;
}

uint DebugViewGi_0(uint debugView_3)
{
    bool _S1904;
    if(debugView_3 >= 16U)
    {
        _S1904 = debugView_3 < 31U;
    }
    else
    {
        _S1904 = false;
    }
    uint _S1905;
    if(_S1904)
    {
        _S1905 = debugView_3 - 16U + 1U;
    }
    else
    {
        _S1905 = 0U;
    }
    return _S1905;
}

uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
}

GiVoxel_0 GiVoxelAt_0(GiData_0 gi_29, uint3 voxel_23)
{
    return gSetModelInstances_gGiVoxels_0[gi_29.voxelFirst_0 + GiVoxelIndex_0(voxel_23, GiLevelSize_0(gi_29, 0U))];
}

float3 GiReferenceOrigin_0(GiData_0 gi_30, float3 position_95, float3 normal_81, float3 view_53)
{
    float _S1906 = gi_30.volumeOrigin_0.w;
    float3 _S1907 = position_95 + normal_81 * (2.0f * _S1906);
    uint stepIt_2 = 0U;
    float3 origin_23 = _S1907;
    for(;;)
    {
        if(stepIt_2 < 3U)
        {
        }
        else
        {
            break;
        }
        int3 _S1908 = int3(floor(GiVoxelCoordinate_0(gi_30, origin_23, 0U)));
        if(!GiInside_0(_S1908, GiLevelSize_0(gi_30, 0U)))
        {
            break;
        }
        GiVoxel_0 voxel_24 = GiVoxelAt_0(gi_30, uint3(_S1908));
        if(((voxel_24.albedo_0) >> int(24)) == 0U)
        {
            break;
        }
        float3 out_0 = GiVoxelNormal_0(voxel_24.normal_0);
        float3 center_1 = gi_30.volumeOrigin_0.xyz + (float3(_S1908) + 0.5f) * _S1906;
        float3 _S1909;
        if(any(view_53 != 0.0f))
        {
            _S1909 = view_53;
        }
        else
        {
            _S1909 = position_95 - center_1;
        }
        float3 out_1;
        if((dot(out_0, _S1909)) < 0.0f)
        {
            out_1 = - out_0;
        }
        else
        {
            out_1 = out_0;
        }
        float3 origin_24 = origin_23 + out_1 * (1.5f * _S1906);
        stepIt_2 = stepIt_2 + 1U;
        origin_23 = origin_24;
    }
    return origin_23;
}

float4 GiMarch_0(GiData_0 gi_31, float3 origin_25, float3 direction_42, float end_3, bool skipEmptyBlocks_0, float emissionReach_2)
{
    bool left_7;
    float _S1910;
    if(EmittersLight_0())
    {
        _S1910 = 1.00000001504746622e+30f;
    }
    else
    {
        _S1910 = emissionReach_2;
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
        uint3 _S1911 = GiLevelVoxels_0(size_18, 2U);
        float3 _S1912 = origin_25 + direction_42 * travelled_2;
        float _S1913 = clip_39.volumeOrigin_1.w;
        float3 start_3 = (_S1912 - clip_39.volumeOrigin_1.xyz) / _S1913 + direction_42 * 0.0010000000474974513f;
        int3 _S1914 = int3(floor(start_3));
        int3 voxel_25 = _S1914;
        vector<bool,3> _S1915 = direction_42 >= 0.0f;
        int3 _S1916 = (int3)int(-1);
        int3 _S1917 = select(_S1915, (int3)int(1), _S1916);
        float3 inverse_3 = 1.0f / max(abs(direction_42), (float3)9.99999993922529029e-09f);
        float3 next_4 = select(_S1915, float3(_S1914 + int(1)) - start_3, start_3 - float3(_S1914)) * inverse_3;
        float _S1918 = (end_3 - travelled_2) / _S1913;
        float _S1919 = GiFadeBoxExit_0(clip_39.fadeCenter_1, clip_39.fadeExtent_1, _S1912, direction_42) / _S1913;
        float3 _S1920 = (float3)0.0f;
        float t_11 = 0.0f;
        int3 block_1 = _S1916;
        float passedT_1 = -1.0e+09f;
        float3 passedRadiance_0 = _S1920;
        uint steps_0 = 0U;
        for(;;)
        {
            if(t_11 < _S1918)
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
                uint _S1921;
                InterlockedAdd(gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][1U], 1U, _S1921);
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
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][10U] = asuint(_S1918);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][11U] = asuint(_S1919);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][15U] = asuint(travelled_2);
                return float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            bool _S1922;
            if(!GiInside_0(voxel_25, size_18))
            {
                _S1922 = true;
            }
            else
            {
                _S1922 = t_11 > _S1919;
            }
            if(_S1922)
            {
                left_7 = true;
                break;
            }
            int3 at_43 = voxel_25 >> 2U;
            bool _S1923;
            if(skipEmptyBlocks_0)
            {
                _S1923 = any(at_43 != block_1);
            }
            else
            {
                _S1923 = false;
            }
            float t_12;
            float passedT_2;
            float t_13;
            bool skipped_0;
            if(_S1923)
            {
                if((gSetModelInstances_gGiFlags_0[clip_39.flagFirst_1 + GiVoxelIndex_0(uint3(at_43), _S1911) * 3U] >> 8U) != (clip_39.frameStamp_1))
                {
                    float3 _S1924 = float3(select(_S1915, (at_43 + int(1)) << 2U, at_43 << 2U));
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
                    float3 exits_0 = (_S1924 - start_3) * inverse_3 * float3(t_12, passedT_2, t_13);
                    float t_14 = max(min(exits_0.x, min(exits_0.y, exits_0.z)), t_11) + 0.0010000000474974513f;
                    float3 position_96 = start_3 + direction_42 * t_14;
                    int3 _S1925 = int3(floor(position_96));
                    voxel_25 = _S1925;
                    next_4 = select(_S1915, float3(_S1925 + int(1)) - position_96, position_96 - float3(_S1925)) * inverse_3 + t_14;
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
                uint _S1926 = clip_39.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_25), size_18);
                float4 found_10 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[_S1926]);
                float3 passedRadiance_1;
                if((found_10.w) > 0.0f)
                {
                    float3 _S1927;
                    if((GiVoxelFaces_0(gSetModelInstances_gGiVoxels_0[_S1926])) == 2U)
                    {
                        _S1927 = found_10.xyz;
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
                            float hit_20 = travelled_2 + t_12 * _S1913;
                            if(hit_20 < _S1910)
                            {
                                passedRadiance_1 = max(radiance_20 - float3(GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1926].emissionRG_0), GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1926].emissionB_0).x) * (1.0f - hit_20 * hit_20 / (_S1910 * _S1910)), _S1920);
                            }
                            else
                            {
                                passedRadiance_1 = radiance_20;
                            }
                            return float4(passedRadiance_1, 0.0f);
                        }
                    }
                    passedT_2 = t_12;
                    passedRadiance_1 = _S1927;
                }
                else
                {
                    passedT_2 = passedT_1;
                    passedRadiance_1 = passedRadiance_0;
                }
                bool _S1928;
                if((next_4.x) < (next_4.y))
                {
                    _S1928 = (next_4.x) < (next_4.z);
                }
                else
                {
                    _S1928 = false;
                }
                if(_S1928)
                {
                    float _S1929 = next_4.x;
                    next_4[int(0)] = next_4[int(0)] + inverse_3.x;
                    voxel_25[int(0)] = voxel_25[int(0)] + _S1917.x;
                    t_13 = _S1929;
                }
                else
                {
                    if((next_4.y) < (next_4.z))
                    {
                        float _S1930 = next_4.y;
                        next_4[int(1)] = next_4[int(1)] + inverse_3.y;
                        voxel_25[int(1)] = voxel_25[int(1)] + _S1917.y;
                        t_13 = _S1930;
                    }
                    else
                    {
                        float _S1931 = next_4.z;
                        next_4[int(2)] = next_4[int(2)] + inverse_3.z;
                        voxel_25[int(2)] = voxel_25[int(2)] + _S1917.z;
                        t_13 = _S1931;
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
        float travelled_3 = travelled_2 + t_11 * _S1913;
        clipIt_14 = clipIt_14 + 1U;
        travelled_2 = travelled_3;
    }
    return float4(0.0f, 0.0f, 0.0f, 1.0f);
}

float3 GiPixelReference_0(float3 position_97, float3 normal_82, float3 view_54)
{
    uint clipCount_4 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiData_0 last_10 = GiClip_0(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0 - 1U);
    float _S1932 = length(float3(last_10.volumeSize_0.xyz)) * last_10.volumeOrigin_0.w;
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
    float3 _S1933 = cross(normal_82, tangent_6);
    uint kRays_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].referenceRayCount_0;
    uint hash_10 = ((asuint(position_97.x * 7919.0f) * 73856093U) ^ (asuint(position_97.y * 7919.0f) * 19349663U)) ^ (asuint(position_97.z * 7919.0f) * 83492791U);
    uint hash_11 = (hash_10 ^ (hash_10 >> int(16))) * 73244475U;
    float _S1934 = float(hash_11 & 65535U) / 6.5536e+04f * 6.2831854820251465f;
    float _S1935 = float(hash_11 >> int(16)) / 6.5536e+04f;
    float3 _S1936 = (float3)0.0f;
    uint rayFirst_1 = 0U;
    uint clipIt_15 = 0U;
    float remaining_9 = 1.0f;
    sum_9 = _S1936;
    for(;;)
    {
        bool _S1937;
        if(clipIt_15 < clipCount_4)
        {
            _S1937 = rayFirst_1 < kRays_0;
        }
        else
        {
            _S1937 = false;
        }
        if(_S1937)
        {
        }
        else
        {
            break;
        }
        uint _S1938 = clipIt_15 + 1U;
        bool _S1939 = _S1938 == clipCount_4;
        float weight_17;
        if(_S1939)
        {
            weight_17 = 1.0f;
        }
        else
        {
            weight_17 = GiClipWeight_0(GiClipViewAt_0(clipIt_15), position_97);
        }
        if(weight_17 <= 0.0f)
        {
            clipIt_15 = _S1938;
            continue;
        }
        uint rayEnd_0;
        if(_S1939)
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
            clipIt_15 = _S1938;
            continue;
        }
        GiData_0 gi_32 = GiClip_0(clipIt_15);
        float3 _S1940 = GiReferenceOrigin_0(gi_32, position_97, normal_82, view_54);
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
            float _S1941 = float(rayIt_2);
            float u_11 = frac((_S1941 + _S1935) / float(kRays_0));
            float r_14 = sqrt(u_11);
            float phi_1 = _S1941 * 2.3999631404876709f + _S1934;
            float3 direction_43 = normalize(tangent_6 * (r_14 * cos(phi_1)) + _S1933 * (r_14 * sin(phi_1)) + normal_82 * sqrt(max(1.0f - u_11, 0.0f)));
            GiRayHit_0 hit_21;
            bool _S1942 = GiTraceBvh_0(gi_32, _S1940, direction_43, _S1932, 0.0f, hit_21, false, -1.0f);
            float4 traced_5;
            if(_S1942)
            {
                traced_5 = hit_21.radiance_9;
            }
            else
            {
                float4 _S1943 = GiMarch_0(gi_32, _S1940, direction_43, _S1932, false, 0.0f);
                traced_5 = _S1943;
            }
            float3 sum_11 = sum_10 + (traced_5.xyz + traced_5.w * EnvironmentRadianceSeenAt_0(int(0), direction_43, _S1940));
            rayIt_2 = rayIt_2 + 1U;
            sum_10 = sum_11;
        }
        rayFirst_1 = rayEnd_0;
        remaining_9 = remaining_10;
        sum_9 = sum_10;
        clipIt_15 = _S1938;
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

GiSample_0 GiSampleAt_1(float3 position_98, float3 normal_83, GiSeen_0 seen_19)
{
    return GiSampleAt_0(position_98, normal_83, normal_83 * 1.5f, seen_19);
}

float3 GiClipDebug_0(float3 position_99, float3 normal_84, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    uint clipCount_5 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    float3 _S1944 = (float3)0.0f;
    uint finest_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_16 = 0U;
    float remaining_11 = 1.0f;
    float3 color_17 = _S1944;
    for(;;)
    {
        bool _S1945;
        if(clipIt_16 < clipCount_5)
        {
            _S1945 = remaining_11 > 0.0f;
        }
        else
        {
            _S1945 = false;
        }
        if(_S1945)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_40 = GiClipViewAt_0(clipIt_16);
        float weight_18 = GiClipWeight_0(clip_40, position_99);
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
        float3 color_18 = color_17 + remaining_11 * weight_18 * DebugClipColor_0(clip_40.level_1);
        float remaining_12 = remaining_11 * (1.0f - weight_18);
        finest_1 = finest_2;
        remaining_11 = remaining_12;
        color_17 = color_18;
        clipIt_16 = clipIt_16 + 1U;
    }
    if(!grid_0)
    {
        if(finest_1 == clipCount_5)
        {
            color_17 = (float3)0.019999999552965164f;
        }
        return color_17;
    }
    GiSample_0 sample_15 = GiSampleAt_1(position_99, normal_84, GiSeenNone_0());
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
    float3 coordinate_12 = (position_99 - clip_41.volumeOrigin_1.xyz) / clip_41.volumeOrigin_1.w;
    float3 across_12 = step(abs(normal_84), (float3)0.89999997615814209f);
    bool onVoxel_0 = any(select((abs(frac(coordinate_12 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_12, _S1944) > 0.0f);
    float3 _S1946 = max(irradiance_4, _S1944);
    if(any(select((abs(frac(coordinate_12 / clip_41.probeSpacing_0) - 0.5f) * clip_41.probeSpacing_0) < 0.079999998211860657f, across_12, _S1944) > 0.0f))
    {
        return (float3)1.0f;
    }
    if(onVoxel_0)
    {
        return lerp(_S1946, DebugClipColor_0(GiClipViewAt_0(finest_1).level_1), (float3)0.60000002384185791f);
    }
    return irradiance_4;
}

int3 GiProbeBase_0(GiData_0 gi_33, float3 position_100, out float3 fraction_0)
{
    float3 coordinate_13 = (position_100 - gi_33.probeOrigin_0.xyz) / gi_33.probeOrigin_0.w - 0.5f;
    int3 _S1947 = int3(floor(coordinate_13));
    fraction_0 = coordinate_13 - float3(_S1947);
    return _S1947;
}

uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}

float3 GiProbesDebug_0(float3 position_101, float3 normal_85)
{
    uint _S1948 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_17 = 0U;
    for(;;)
    {
        if(clipIt_17 < _S1948)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_34 = GiClip_0(clipIt_17);
        float3 coordinate_14 = GiVoxelCoordinate_0(gi_34, position_101, 0U);
        bool _S1949;
        if(any(coordinate_14 < 0.0f))
        {
            _S1949 = true;
        }
        else
        {
            _S1949 = any(coordinate_14 >= float3(GiLevelSize_0(gi_34, 0U)));
        }
        if(_S1949)
        {
            clipIt_17 = clipIt_17 + 1U;
            continue;
        }
        float3 fraction_1;
        int3 _S1950 = GiProbeBase_0(gi_34, position_101, fraction_1);
        float3 _S1951 = normal_85 * normal_85;
        float3 _S1952 = (float3)0.0f;
        uint cornerIt_10 = 0U;
        float3 result_21 = _S1952;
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
            uint first_16 = (gi_34.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1950 + offset_11, (int3)int(0), int3(gi_34.probeSize_0.xyz) - int(1))), gi_34.probeSize_0)) * 6U;
            float _S1953 = _S1951.x;
            float3 _S1954;
            if((normal_85.x) >= 0.0f)
            {
                _S1954 = gSetModelInstances_gGiIrradiance_0[first_16].xyz;
            }
            else
            {
                _S1954 = gSetModelInstances_gGiIrradiance_0[first_16 + 1U].xyz;
            }
            float3 _S1955 = _S1953 * _S1954;
            float _S1956 = _S1951.y;
            float3 _S1957;
            if((normal_85.y) >= 0.0f)
            {
                _S1957 = gSetModelInstances_gGiIrradiance_0[first_16 + 2U].xyz;
            }
            else
            {
                _S1957 = gSetModelInstances_gGiIrradiance_0[first_16 + 3U].xyz;
            }
            float3 _S1958 = _S1955 + _S1956 * _S1957;
            float _S1959 = _S1951.z;
            float3 _S1960;
            if((normal_85.z) >= 0.0f)
            {
                _S1960 = gSetModelInstances_gGiIrradiance_0[first_16 + 4U].xyz;
            }
            else
            {
                _S1960 = gSetModelInstances_gGiIrradiance_0[first_16 + 5U].xyz;
            }
            float3 result_22 = result_21 + weights_16.x * weights_16.y * weights_16.z * max(_S1958 + _S1959 * _S1960, _S1952);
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
    int2 _S1961 = texel_7;
    bool _S1962;
    if((texel_7.x) < int(0))
    {
        _S1962 = true;
    }
    else
    {
        _S1962 = (_S1961.x) >= int(16);
    }
    int _S1963;
    if(_S1962)
    {
        if((_S1961.x) < int(0))
        {
            _S1963 = int(-1) - _S1961.x;
        }
        else
        {
            _S1963 = int(31) - _S1961.x;
        }
        _S1961[int(0)] = _S1963;
        _S1961[int(1)] = int(15) - _S1961.y;
    }
    if((_S1961.y) < int(0))
    {
        _S1962 = true;
    }
    else
    {
        _S1962 = (_S1961.y) >= int(16);
    }
    if(_S1962)
    {
        if((_S1961.y) < int(0))
        {
            _S1963 = int(-1) - _S1961.y;
        }
        else
        {
            _S1963 = int(31) - _S1961.y;
        }
        _S1961[int(1)] = _S1963;
        _S1961[int(0)] = int(15) - _S1961.x;
    }
    return _S1961;
}

struct GiDepthTaps_0
{
    uint  texel_8[int(4)];
    float  weight_19[int(4)];
};

GiDepthTaps_0 GiDepthTapsAt_0(float3 direction_44)
{
    float2 st_4 = (GiOctahedral_0(direction_44) * 0.5f + 0.5f) * 16.0f - 0.5f;
    int2 _S1964 = int2(floor(st_4));
    float2 _S1965 = st_4 - float2(_S1964);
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
        int2 texel_9 = GiDepthTexelWrap_0(_S1964 + offset_12);
        float2 weights_17 = select(offset_12 != int(0), _S1965, 1.0f - _S1965);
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
    float _S1966 = spread_14 * spread_14 + mean_2 * mean_2;
    float _S1967;
    if(mean_2 < 0.0f)
    {
        _S1967 = - nearest_0;
    }
    else
    {
        _S1967 = nearest_0;
    }
    return float3(mean_2, _S1966, _S1967);
}

float3 GiProbeStateDebug_0(float3 position_102, float3 normal_86)
{
    uint _S1968 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_18 = 0U;
    for(;;)
    {
        if(clipIt_18 < _S1968)
        {
        }
        else
        {
            break;
        }
        if((GiClipWeight_0(GiClipViewAt_0(clipIt_18), position_102)) <= 0.0f)
        {
            clipIt_18 = clipIt_18 + 1U;
            continue;
        }
        GiData_0 gi_37 = GiClip_0(clipIt_18);
        float _S1969 = gi_37.probeOrigin_0.w;
        float _S1970 = gi_37.volumeOrigin_0.w;
        float3 _S1971 = position_102 + normal_86 * max(0.20000000298023224f * _S1969, _S1970);
        float3 fraction_2;
        int3 _S1972 = GiProbeBase_0(gi_37, position_102, fraction_2);
        float3 _S1973 = (float3)0.0f;
        uint cornerIt_12 = 0U;
        float3 result_23 = _S1973;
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
            uint3 _S1974 = uint3(clamp(_S1972 + offset_13, (int3)int(0), int3(gi_37.probeSize_0.xyz) - int(1)));
            float3 weights_18 = select(offset_13 != int(0), fraction_2, 1.0f - fraction_2);
            float weight_20 = weights_18.x * weights_18.y * weights_18.z;
            uint probeIndex_0 = gi_37.probeFirst_0 + GiProbeIndex_0(_S1974, gi_37.probeSize_0);
            float3 probePosition_0 = GiProbePosition_0(gi_37, _S1974, probeIndex_0);
            float inside_4;
            if((gSetModelInstances_gGiIrradiance_0[probeIndex_0 * 6U + 5U].w) > 0.25f)
            {
                inside_4 = 1.0f;
            }
            else
            {
                inside_4 = 0.0f;
            }
            float3 toProbe_0 = probePosition_0 - _S1971;
            uint state_1;
            float nearest_1;
            float empty_0;
            bool _S1975;
            bool _S1976;
            if(GiTracesBvh_0(gi_37))
            {
                if((dot(toProbe_0, normal_86)) < 0.0f)
                {
                    cornerIt_12 = cornerIt_12 + 1U;
                    continue;
                }
                float3 toPoint_5 = position_102 + normal_86 * (0.5f * _S1970) - probePosition_0;
                float pointDistance_0 = length(toPoint_5);
                BvhHit_0 hit_22 = GiTraceTriangles_0(gi_37, probePosition_0, toPoint_5 / max(pointDistance_0, 9.99999997475242708e-07f), max(pointDistance_0 - 0.05000000074505806f * _S1970, 0.0f), false, false, false);
                bool _S1977 = !BvhHitSomething_0(hit_22);
                if(_S1977)
                {
                    _S1975 = !hit_22.capped_0;
                }
                else
                {
                    _S1975 = false;
                }
                bool _S1978;
                if(_S1975)
                {
                    state_1 = 0U;
                }
                else
                {
                    if(_S1977)
                    {
                        _S1976 = true;
                    }
                    else
                    {
                        _S1976 = hit_22.frontFace_0;
                    }
                    if(_S1976)
                    {
                        _S1978 = true;
                    }
                    else
                    {
                        _S1978 = ((hit_22.flags_3) & 1U) != 0U;
                    }
                    if(_S1978)
                    {
                        clipIt_18 = 1U;
                    }
                    else
                    {
                        clipIt_18 = 2U;
                    }
                    state_1 = clipIt_18;
                }
                bool _S1979 = inside_4 == 0.0f;
                if(_S1979)
                {
                    _S1976 = state_1 == 2U;
                }
                else
                {
                    _S1976 = false;
                }
                if(_S1976)
                {
                    nearest_1 = 1.0f;
                }
                else
                {
                    nearest_1 = 0.0f;
                }
                if(_S1979)
                {
                    _S1978 = state_1 == 1U;
                }
                else
                {
                    _S1978 = false;
                }
                if(_S1978)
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
            GiDepthTaps_0 _S1980 = GiDepthTapsAt_0(- toProbe_0 / max(distance_13, 9.99999997475242708e-07f));
            float2 _S1981 = (float2)0.0f;
            nearest_1 = 1.0e+09f;
            state_1 = 0U;
            float2 moments_1 = _S1981;
            for(;;)
            {
                if(state_1 < 4U)
                {
                }
                else
                {
                    break;
                }
                float3 tap_4 = GiUnpackDepth_0(gSetModelInstances_gGiProbeDepth_0[gi_37.depthFirst_0 + (probeIndex_0 - gi_37.probeFirst_0) * 256U + _S1980.texel_8[state_1]]);
                float2 moments_2 = moments_1 + _S1980.weight_19[state_1] * float2(abs(tap_4.x), tap_4.y);
                float _S1982 = min(nearest_1, abs(tap_4.z));
                uint _S1983 = state_1 + 1U;
                nearest_1 = _S1982;
                state_1 = _S1983;
                moments_1 = moments_2;
            }
            float _S1984 = moments_1.x;
            if(_S1984 < 0.0010000000474974513f)
            {
                empty_0 = 1.0f;
            }
            else
            {
                empty_0 = 0.0f;
            }
            float d_17 = distance_13 / _S1969;
            float variance_3 = max(moments_1.y - _S1984 * _S1984, 0.0f) + 9.9999997473787516e-05f;
            float visibility_0;
            if(d_17 > _S1984)
            {
                float delta_2 = d_17 - _S1984;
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
                visibility_2 = visibility_0 * (1.0f - smoothstep(nearest_1 * 1.5f + 0.10000000149011612f, nearest_1 * 2.0f + 0.20000000298023224f, d_17));
            }
            else
            {
                visibility_2 = visibility_0;
            }
            if(empty_0 == 0.0f)
            {
                _S1975 = inside_4 == 0.0f;
            }
            else
            {
                _S1975 = false;
            }
            if(_S1975)
            {
                _S1976 = visibility_2 < 0.5f;
            }
            else
            {
                _S1976 = false;
            }
            float failing_0;
            if(_S1976)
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

int3 GiWorldCellOf_0(float3 position_103, uint level_23)
{
    return int3(floor(position_103 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_23))));
}

float3 GiWorldIrradiance_0(float3 position_104, float3 normal_87, float distance_14)
{
    uint frameIndex_22 = gPushConstants_0.frameIndex_0;
    bool _S1985;
    if(Skipped_0(4U))
    {
        _S1985 = true;
    }
    else
    {
        _S1985 = (gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldOn_0) == 0U;
    }
    if(_S1985)
    {
        return (float3)-1.0f;
    }
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0;
    uint _S1986 = GiWorldBucket_0(normal_87);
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
        uint cell_12 = GiWorldFind_0(GiWorldCellOf_0(position_104, levelIt_1), levelIt_1, _S1986, false);
        if(cell_12 == 4294967295U)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        uint count_13 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)] == 0U)
        {
            _S1985 = true;
        }
        else
        {
            if(count_13 < 16U)
            {
                _S1985 = (levelIt_1 + 1U) < levelCount_2;
            }
            else
            {
                _S1985 = false;
            }
        }
        if(_S1985)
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
    GiSeen_0 _S1987;
    if(gFragmentGiSides_0)
    {
        _S1987 = GiSeenPixel_0(gFragmentPixel_0);
    }
    else
    {
        _S1987 = GiSeenNone_0();
    }
    return _S1987;
}

GiSample_0 GiSampleSurface_1(float3 position_105, float3 normal_88, float3 view_55, GiSeen_0 seen_21, bool retry_1)
{
    bool moving_13;
    GiSample_0 _S1988 = GiSampleSurface_0(position_105, normal_88, view_55, seen_21, retry_1, moving_13, true);
    return _S1988;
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

float3 GiVoxelDebug_0(GiData_0 gi_39, float3 position_106, float3 normal_89, uint debug_1)
{
    float _S1989;
    if(debug_1 == 4U)
    {
        _S1989 = 1.0f;
    }
    else
    {
        _S1989 = -1.0f;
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
        int3 _S1990 = int3(floor(GiVoxelCoordinate_0(gi_39, position_106 + normal_89 * (_S1989 * t_15 * gi_39.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1990, GiLevelSize_0(gi_39, 0U)))
        {
            return float3(0.0f, 1.0f, 1.0f);
        }
        GiVoxel_0 found_11 = GiVoxelAt_0(gi_39, uint3(_S1990));
        if(((found_11.albedo_0) >> int(24)) == 0U)
        {
            t_15 = t_15 + 0.5f;
            continue;
        }
        if(debug_1 == 5U)
        {
            return GiUnpackRgba8_0(found_11.albedo_0).xyz;
        }
        return GiRadianceAt_0(gi_39, _S1990).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}

GiSample_0 GiSampleClip_1(GiClipView_0 gi_40, float3 position_107, float3 normal_90, float3 bias_8)
{
    return GiSampleClip_0(gi_40, position_107, normal_90, bias_8, false, GiSeenNone_0());
}

float3 GiIrradianceResolved_0(GiData_0 gi_41, float3 position_108, float3 normal_91, bool weightOnly_0)
{
    GiSample_0 sample_16 = GiSampleClip_1(GiClipViewAt_0(gi_41.clip_0), position_108, normal_91, normal_91 * 1.5f);
    if(weightOnly_0)
    {
        return (float3)sample_16.last_4.w;
    }
    float3 _S1991;
    if(sample_16.valid_1)
    {
        _S1991 = GiEvaluate_0(sample_16, normal_91);
    }
    else
    {
        _S1991 = (float3)-1.0f;
    }
    return _S1991;
}

float3 GiIrradianceAt_0(GiData_0 gi_42, float3 position_109, float3 normal_92, uint debug_2)
{
    bool _S1992;
    if(debug_2 >= 3U)
    {
        _S1992 = debug_2 <= 5U;
    }
    else
    {
        _S1992 = false;
    }
    if(_S1992)
    {
        return GiVoxelDebug_0(gi_42, position_109, normal_92, debug_2);
    }
    return GiIrradianceResolved_0(gi_42, position_109, normal_92, debug_2 == 2U);
}

float3 GiIrradiance_0(float3 position_110, float3 normal_93, uint debug_3, float3 view_56)
{
    if(debug_3 == 13U)
    {
        float3 _S1993 = GiPixelReference_0(position_110, normal_93, view_56);
        return _S1993;
    }
    bool _S1994;
    if(debug_3 == 7U)
    {
        _S1994 = true;
    }
    else
    {
        _S1994 = debug_3 == 8U;
    }
    if(_S1994)
    {
        return GiClipDebug_0(position_110, normal_93, debug_3 == 8U);
    }
    if(debug_3 == 12U)
    {
        return GiProbesDebug_0(position_110, normal_93);
    }
    if(debug_3 == 14U)
    {
        float3 _S1995 = GiProbeStateDebug_0(position_110, normal_93);
        return _S1995;
    }
    if(debug_3 == 15U)
    {
        float3 _S1996 = GiWorldIrradiance_0(position_110, normal_93, length(position_110 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));
        return _S1996;
    }
    if(debug_3 < 2U)
    {
        _S1994 = true;
    }
    else
    {
        _S1994 = debug_3 > 5U;
    }
    float3 result_24;
    if(_S1994)
    {
        GiSample_0 sample_17;
        if(any(view_56 != 0.0f))
        {
            GiSample_0 _S1997 = GiSampleSurface_1(position_110, normal_93, view_56, GiSeenFragment_0(), true);
            sample_17 = _S1997;
        }
        else
        {
            sample_17 = GiSampleAt_1(position_110, normal_93, GiSeenNone_0());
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
    float3 _S1998 = (float3)0.0f;
    uint clipIt_19 = 0U;
    float remaining_13 = 1.0f;
    result_24 = _S1998;
    float covered_5 = 0.0f;
    for(;;)
    {
        if(clipIt_19 < (gi_43.clipCount_0))
        {
            _S1994 = remaining_13 > 0.0f;
        }
        else
        {
            _S1994 = false;
        }
        if(_S1994)
        {
        }
        else
        {
            break;
        }
        float weight_21 = GiClipWeight_0(GiClipViewAt_0(clipIt_19), position_110);
        if(weight_21 <= 0.0f)
        {
            clipIt_19 = clipIt_19 + 1U;
            continue;
        }
        GiData_0 _S1999;
        if(clipIt_19 == 0U)
        {
            _S1999 = gi_43;
        }
        else
        {
            _S1999 = GiClip_0(clipIt_19);
        }
        float3 value_5 = GiIrradianceAt_0(_S1999, position_110, normal_93, debug_3);
        bool _S2000;
        if(debug_3 >= 3U)
        {
            _S2000 = debug_3 <= 5U;
        }
        else
        {
            _S2000 = false;
        }
        if(_S2000)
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
    float _S2001;
    if(sample_18.valid_1)
    {
        float _S2002 = sample_18.last_4.w;
        if(moving_14)
        {
            _S2001 = 0.019999999552965164f;
        }
        else
        {
            _S2001 = 0.20000000298023224f;
        }
        _S2001 = saturate(_S2002 / _S2001);
    }
    else
    {
        _S2001 = 0.0f;
    }
    return _S2001;
}

float3 GiNearIrradiance_0(float4 near_2, float3 indirect_5, float trust_1)
{
    float _S2003 = near_2.w;
    bool _S2004;
    if(_S2003 < 0.0f)
    {
        _S2004 = true;
    }
    else
    {
        _S2004 = (indirect_5.x) < 0.0f;
    }
    if(_S2004)
    {
        return indirect_5;
    }
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {
        _S2004 = true;
    }
    else
    {
        _S2004 = show_0 == 3U;
    }
    if(_S2004)
    {
        _S2004 = true;
    }
    else
    {
        _S2004 = show_0 == 4U;
    }
    if(_S2004)
    {
        return near_2.xyz;
    }
    if(show_0 == 2U)
    {
        return (float3)pow(saturate(_S2003), 2.2000000476837158f);
    }
    return lerp(near_2.xyz, indirect_5, (float3)(pow(saturate(_S2003), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_1));
}

float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {
        return (float3)-1.0f;
    }
    float4 light_55 = gSetGlobalTextures_gTextures_0[47U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    float3 _S2005;
    if((light_55.w) >= 0.0f)
    {
        _S2005 = light_55.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));
    }
    else
    {
        _S2005 = (float3)-1.0f;
    }
    return _S2005;
}

float4 ReflectionPredictedIndirect_0(GiSample_0 gi_44, float3 indirect_6, float seen_22, float giTrust_0, float share_22, float3 direction_45)
{
    float4 _S2006;
    if((indirect_6.x) >= 0.0f)
    {
        _S2006 = float4(lerp(indirect_6, GiEvaluate_0(gi_44, direction_45), (float3)giTrust_0) * share_22, seen_22 * (1.0f - share_22));
    }
    else
    {
        _S2006 = float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    return _S2006;
}

float3 ReflectionPredictedFrom_0(float3 environmentPart_0, float4 indirectPart_0)
{
    float _S2007 = indirectPart_0.w;
    float3 _S2008;
    if(_S2007 >= 0.0f)
    {
        _S2008 = environmentPart_0 * _S2007 + indirectPart_0.xyz;
    }
    else
    {
        _S2008 = environmentPart_0;
    }
    return _S2008;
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
    float _S2009 = surface_20.roughness_11;
    float _S2010 = max(_S2009 * _S2009, 0.0010000000474974513f);
    float _S2011 = surface_20.anisotropy_2;
    float alphaT_4 = lerp(_S2010, 1.0f, _S2011 * _S2011);
    float cosine_16 = dot(toward_3, surface_20.anisotropyT_0);
    return normalize(surface_20.normal_29 + OceanSeenSlope_0(sqrt(0.5f * lerp(_S2010 * _S2010, alphaT_4 * alphaT_4, cosine_16 * cosine_16)), max(nDotV_5, 0.0f) / flatLength_0) * toward_3);
}

float3 OceanSeen_0(float3 normal_94, float3 up_3, float3 view_58, out float seenUp_0)
{
    float nDotV_6 = saturate(dot(normal_94, view_58));
    float3 seen_23 = 0.746268630027771f * view_58 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - nDotV_6 * nDotV_6)) - 0.746268630027771f * nDotV_6) * normal_94;
    float _S2012 = dot(seen_23, up_3);
    seenUp_0 = _S2012;
    float3 seen_24;
    if(_S2012 < 0.0f)
    {
        float3 _S2013 = normalize(seen_23 - seenUp_0 * up_3);
        seenUp_0 = 0.0f;
        seen_24 = _S2013;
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
    uint _S2014 = min(uint(at_44), 31U);
    float3 parts_0 = lerp(kOceanWaterSky_0[_S2014], kOceanWaterSky_0[_S2014 + 1U], (float3)(at_44 - float(_S2014)));
    float _S2015 = parts_0.y;
    return _S2015 + pure_0 * (parts_0.x - _S2015) + many_0 * parts_0.z;
}

float3 OceanWaterSky_0(float3 pure_1, float3 many_1, float3 normal_95, float3 up_4, float3 view_59)
{
    float seenUp_2;
    float3 _S2016 = OceanSeen_0(normal_95, up_4, view_59, seenUp_2);
    return OceanWaterSkyAt_0(pure_1, many_1, seenUp_2);
}

uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S2017 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S2018 = (extent_3 + _S2017.stride_0 - 1U) / _S2017.stride_0;
    return _S2018;
}

float3 EmitterSpecular_0(Surface_0 surface_21, float3 view_60, float3 position_111)
{
    EmitterData_0 data_3 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S2019 = extent_4.x;
    uint _S2020 = _S2019 * extent_4.y;
    uint _S2021 = 49U + ((data_3.frame_0) & 1U);
    float _S2022 = distance(position_111, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);
    float _S2023 = max(0.0099999997764825821f * _S2022, 9.99999997475242708e-07f);
    float _S2024 = 0.0020000000949949026f * _S2022;
    Surface_0 specular_7 = surface_21;
    float3 _S2025 = (float3)0.0f;
    specular_7.diffuseColor_0 = _S2025;
    specular_7.sea_3 = 0.0f;
    float2 at_45 = float2(gFragmentPixel_0) / float(data_3.stride_0);
    int2 _S2026 = int2(floor(at_45));
    float2 _S2027 = at_45 - float2(_S2026);
    int corner_8 = int(0);
    float weights_19 = 0.0f;
    float3 total_8 = _S2025;
    for(;;)
    {
        if(corner_8 < int(4))
        {
        }
        else
        {
            break;
        }
        int _S2028 = corner_8 & int(1);
        int _S2029 = corner_8 >> int(1);
        int2 tap_5 = _S2026 + int2(_S2028, _S2029);
        bool _S2030;
        if(any(tap_5 < int(0)))
        {
            _S2030 = true;
        }
        else
        {
            _S2030 = any(tap_5 >= int2(extent_4));
        }
        if(_S2030)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float4 seen_25 = gSetGlobalTextures_gTextures_0[_S2021].Load(int3(tap_5, int(0)));
        float _S2031 = seen_25.w;
        if(_S2031 < 0.0f)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float similar_0 = exp(- abs(dot(seen_25.xyz - position_111, surface_21.geometryNormal_7)) / _S2023) * pow(saturate(dot(EmitterUnpackNormal_0(_S2031), surface_21.geometryNormal_7)), 8.0f);
        float _S2032;
        if(_S2028 != int(0))
        {
            _S2032 = _S2027.x;
        }
        else
        {
            _S2032 = 1.0f - _S2027.x;
        }
        float _S2033;
        if(_S2029 != int(0))
        {
            _S2033 = _S2027.y;
        }
        else
        {
            _S2033 = 1.0f - _S2027.y;
        }
        float w_4 = _S2032 * _S2033 * similar_0;
        float weights_20 = weights_19 + w_4;
        uint index_18 = uint(tap_5.y) * _S2019 + uint(tap_5.x);
        uint4 light_56 = gSetModelInstances_gEmitterReservoirs_0[4U * _S2020 + index_18];
        uint _S2034 = gSetModelInstances_gEmitterReservoirs_0[4U * _S2020 + index_18].w;
        if(_S2034 == 0U)
        {
            weights_19 = weights_20;
            corner_8 = corner_8 + int(1);
            continue;
        }
        uint _S2035 = 3U * _S2020 + index_18;
        EmitterPoint_0 point_17;
        point_17.position_63 = asfloat(gSetModelInstances_gEmitterReservoirs_0[_S2035].xyz);
        point_17.normal_52 = EmitterUnpackNormal_0(asfloat(gSetModelInstances_gEmitterReservoirs_0[_S2035].w));
        point_17.emission_7 = asfloat(light_56.xyz);
        point_17.area_1 = 0.0f;
        point_17.doubleSided_0 = _S2034 == 2U;
        float3 toPoint_6;
        float distance_15;
        float geometry_7 = EmitterGeometry_0(position_111, surface_21.normal_29, point_17, _S2024 * _S2024, toPoint_6, distance_15);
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
        total_8 = _S2025;
    }
    return total_8;
}

float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_2)
{
    return now_0;
}

float3 DebugHeat_0(float t_16)
{
    float _S2036 = saturate(t_16);
    float3 color_19;
    if(_S2036 < 0.20000000298023224f)
    {
        color_19 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S2036 / 0.20000000298023224f));
    }
    else
    {
        if(_S2036 < 0.40000000596046448f)
        {
            color_19 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S2036 - 0.20000000298023224f) / 0.20000000298023224f));
        }
        else
        {
            if(_S2036 < 0.60000002384185791f)
            {
                color_19 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S2036 - 0.40000000596046448f) / 0.20000000298023224f));
            }
            else
            {
                if(_S2036 < 0.80000001192092896f)
                {
                    color_19 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S2036 - 0.60000002384185791f) / 0.20000000298023224f));
                }
                else
                {
                    color_19 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S2036 - 0.80000001192092896f) / 0.20000000298023224f));
                }
            }
        }
    }
    return color_19 * color_19;
}

bool LightOutOfRange_0(uint lightIndex_14, float3 position_112)
{
    LightData_0 _S2037 = gSetModelInstances_gLights_0.Load(lightIndex_14);
    float3 offset_14 = _S2037.positionRange_0.xyz - position_112;
    float _S2038 = _S2037.positionRange_0.w;
    bool _S2039;
    if(_S2038 > 0.0f)
    {
        _S2039 = (dot(offset_14, offset_14)) >= (_S2038 * _S2038);
    }
    else
    {
        _S2039 = false;
    }
    return _S2039;
}

float SheenAlpha_0(float roughness_32)
{
    float _S2040 = max(roughness_32, 0.070000000298023224f);
    return _S2040 * _S2040;
}

float DistributionCharlie_0(float nDotH_4, float roughness_33)
{
    float alpha_8 = SheenAlpha_0(roughness_33);
    return (2.0f + 1.0f / alpha_8) * pow(max(1.0f - nDotH_4 * nDotH_4, 0.0f), 0.5f / alpha_8) / 6.2831854820251465f;
}

float SheenLambda_0(float cosine_17, float alpha_9)
{
    float _S2041 = 1.0f - alpha_9;
    float t_17 = _S2041 * _S2041;
    float a_9 = lerp(25.324499130249023f, 21.547300338745117f, t_17);
    float b_9 = lerp(3.324350118637085f, 3.8298699855804443f, t_17);
    float c_5 = lerp(0.16800999641418457f, 0.19822999835014343f, t_17);
    float d_18 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_17);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_17);
    bool _S2042 = cosine_17 < 0.5f;
    float x_10;
    if(_S2042)
    {
        x_10 = cosine_17;
    }
    else
    {
        x_10 = 0.5f;
    }
    float l_1 = a_9 / (1.0f + b_9 * pow(x_10, c_5)) + d_18 * x_10 + e_0;
    if(_S2042)
    {
        return exp(l_1);
    }
    float x1_0 = 1.0f - cosine_17;
    return exp(2.0f * l_1 - (a_9 / (1.0f + b_9 * pow(x1_0, c_5)) + d_18 * x1_0 + e_0));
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
    float _S2043 = 1.0f - delta_3;
    float _S2044 = -0.29174995422363281f * _S2043;
    float _S2045 = 1.0f - deltaNu_1;
    float back_3 = pow(133.33332824707031f, -0.29174995422363281f);
    return (_S2044 - _S2045 + (delta_3 * _S2045 - _S2044) / half2_1) / (12.566370964050293f * _S2043 * _S2043 * deltaNu_1) + (1.0f - back_3) / (6651.798828125f * back_3) * (3.0f * cosine_18 * cosine_18 - 1.0f);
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
    float _S2046 = min(cosine_20, cos(0.082199998199939728f));
    float half2_2 = 0.5f * (1.0f - _S2046);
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
        float _S2047 = -0.29174995422363281f * off_1;
        float _S2048 = 1.0f - deltaNu_2;
        first_18 = (_S2047 - _S2048 + (delta_4 * _S2048 - _S2047) / half2_2) / (12.566370964050293f * off_1 * off_1 * deltaNu_2);
    }
    float back_4 = pow(133.33332824707031f, -0.29174995422363281f);
    return first_18 + (1.0f - back_4) / (6651.798828125f * back_4) * (3.0f * _S2046 * _S2046 - 1.0f);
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
    bool _S2049;
    if(deviation_0 < 9.9999997473787516e-05f)
    {
        _S2049 = true;
    }
    else
    {
        _S2049 = flatLength_1 < 9.9999997473787516e-05f;
    }
    if(_S2049)
    {
        return OceanWaterAngles_0(pure_3, many_3, normal_97, into_3, view_62, toLight_23) * intoDotL_0;
    }
    float3 _S2050 = flat_4 / flatLength_1;
    float seenUp_4;
    float3 _S2051 = OceanSeen_0(normal_97, into_3, view_62, seenUp_4);
    float3 _S2052 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                float3 facet_2 = normalize(into_3 - -2.8569700717926025f * deviation_0 * _S2050);
                float facetDotL_0 = dot(facet_2, toLight_23);
                if(facetDotL_0 <= 0.0f)
                {
                    shares_1 = 0.0f;
                    sum_12 = _S2052;
                    break;
                }
                float share_23 = 0.011257399804890156f * facetDotL_0 / dot(facet_2, into_3);
                float3 back_5 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_0 * facetDotL_0)) - 0.746268630027771f * facetDotL_0) * facet_2;
                float backUp_0 = dot(back_5, into_3);
                if(backUp_0 <= 0.0f)
                {
                    shares_1 = share_23;
                    sum_12 = _S2052;
                    break;
                }
                float cosine_21 = - dot(back_5, _S2051);
                float particles_1 = OceanParticlePhaseAt_0(cosine_21) / OceanParticlePhase_0(-1.0f);
                float3 _S2053 = share_23 * (2.0f * (particles_1 + pure_3 * (OceanPurePhase_0(cosine_21) / OceanPurePhase_0(-1.0f) - particles_1) + many_3 * (1.0f - cosine_21 * cosine_21))) / (backUp_0 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_0));
                shares_1 = share_23;
                sum_12 = _S2053;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_3 = normalize(into_3 - -1.3556262254714966f * deviation_0 * _S2050);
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
                float cosine_22 = - dot(back_6, _S2051);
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
                float3 facet_4 = normalize(into_3 - 0.0f * deviation_0 * _S2050);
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
                float cosine_23 = - dot(back_7, _S2051);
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
                float3 facet_5 = normalize(into_3 - 1.3556262254714966f * deviation_0 * _S2050);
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
                float cosine_24 = - dot(back_8, _S2051);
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
                float3 facet_6 = normalize(into_3 - 2.8569700717926025f * deviation_0 * _S2050);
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
                float cosine_25 = - dot(back_9, _S2051);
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

OceanSmooth_0 OceanSmoothAt_0(uint _S2054, int _S2055, float2 _S2056, float _S2057)
{
    float4 _S2058;
    float4 slopes_16;
    float dxz_15;
    float3 _S2059;
    float3 _S2060;
    float3 _S2061;
    float3 _S2062;
    float4 _S2063 = (float4)0.0f;
    OceanWaves_0 _S2064 = gSetModelInstances_gOceanData_0[_S2054][_S2055].waves_0;
    float2 wind_3 = gSetModelInstances_gOceanData_0[_S2054][_S2055].waves_0.wind_0.xy;
    OceanSmooth_0 smooth_1;
    float4 _S2065 = gSetModelInstances_gOceanData_0[_S2054][_S2055].surface_0;
    float _S2066 = gSetModelInstances_gOceanData_0[_S2054][_S2055].surface_0.z;
    float _S2067 = gSetModelInstances_gOceanData_0[_S2054][_S2055].surface_0.w;
    float _S2068 = wind_3.x;
    float _S2069 = wind_3.y;
    smooth_1.covariance_16 = 0.5f * _S2066 * (1.0f - _S2067) * float3(1.0f, 1.0f, 0.0f) + _S2066 * _S2067 * float3(_S2068 * _S2068, _S2069 * _S2069, _S2068 * _S2069);
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S2058 = _S2064.cascadeSizes_0;
                if(_S2057 >= (_S2064.cascadeSizes_0[0U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    slopes_16 = _S2063;
                    dxz_15 = 0.0f;
                    break;
                }
                float texelsWide_0 = _S2057 * 256.0f / _S2064.cascadeSizes_0[0U];
                float _S2070 = max(log2(texelsWide_0), 0.0f);
                float _S2071 = saturate(texelsWide_0 - 1.0f);
                OceanTiles_0 _S2072 = OceanTilesAt_0(_S2056, 0U, _S2064.cascadeSizes_0[0U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2059 = _S2072.weights_0;
                            if((_S2072.weights_0[0U]) <= 0.0f)
                            {
                                slopes_16 = _S2063;
                                dxz_15 = 0.0f;
                                break;
                            }
                            float2 uv_11 = _S2056 / _S2064.cascadeSizes_0[0U] + _S2072.offsets_0[0U];
                            float4 copySlopes_0 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S2070);
                            float4 moments_3 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S2070);
                            float4 _S2073 = _S2072.weights_0[0U] * copySlopes_0;
                            float _S2074 = _S2072.weights_0[0U] * moments_3.w;
                            float _S2075 = copySlopes_0.x;
                            float _S2076 = copySlopes_0.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2072.weights_0[0U] * _S2072.weights_0[0U] * _S2071 * float3(max(moments_3.x - _S2075 * _S2075, 0.0f), max(moments_3.y - _S2076 * _S2076, 0.0f), moments_3.z - _S2075 * _S2076);
                            slopes_16 = _S2073;
                            dxz_15 = _S2074;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S2077 = _S2059;
                            if((_S2059[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_12 = _S2056 / _S2064.cascadeSizes_0[0U] + _S2072.offsets_0[1U];
                            float4 copySlopes_1 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S2070);
                            float4 moments_4 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S2070);
                            float4 slopes_17 = slopes_16 + _S2077[1U] * copySlopes_1;
                            float dxz_16 = dxz_15 + _S2077[1U] * moments_4.w;
                            float _S2078 = copySlopes_1.x;
                            float _S2079 = copySlopes_1.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2077[1U] * _S2077[1U] * _S2071 * float3(max(moments_4.x - _S2078 * _S2078, 0.0f), max(moments_4.y - _S2079 * _S2079, 0.0f), moments_4.z - _S2078 * _S2079);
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
                            float3 _S2080 = _S2059;
                            if((_S2059[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_13 = _S2056 / _S2064.cascadeSizes_0[0U] + _S2072.offsets_0[2U];
                            float4 copySlopes_2 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S2070);
                            float4 moments_5 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S2070);
                            float4 slopes_18 = slopes_16 + _S2080[2U] * copySlopes_2;
                            float dxz_17 = dxz_15 + _S2080[2U] * moments_5.w;
                            float _S2081 = copySlopes_2.x;
                            float _S2082 = copySlopes_2.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2080[2U] * _S2080[2U] * _S2071 * float3(max(moments_5.x - _S2081 * _S2081, 0.0f), max(moments_5.y - _S2082 * _S2082, 0.0f), moments_5.z - _S2081 * _S2082);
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
                float4 _S2083 = _S2058;
                if(_S2057 >= (_S2058[1U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_1 = _S2057 * 256.0f / _S2083[1U];
                float _S2084 = max(log2(texelsWide_1), 0.0f);
                float _S2085 = saturate(texelsWide_1 - 1.0f);
                OceanTiles_0 _S2086 = OceanTilesAt_0(_S2056, 1U, _S2083[1U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2060 = _S2086.weights_0;
                            if((_S2086.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_14 = _S2056 / _S2083[1U] + _S2086.offsets_0[0U];
                            float4 copySlopes_3 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S2084);
                            float4 moments_6 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S2084);
                            float4 slopes_19 = slopes_16 + _S2086.weights_0[0U] * copySlopes_3;
                            float dxz_18 = dxz_15 + _S2086.weights_0[0U] * moments_6.w;
                            float _S2087 = copySlopes_3.x;
                            float _S2088 = copySlopes_3.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2086.weights_0[0U] * _S2086.weights_0[0U] * _S2085 * float3(max(moments_6.x - _S2087 * _S2087, 0.0f), max(moments_6.y - _S2088 * _S2088, 0.0f), moments_6.z - _S2087 * _S2088);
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
                            float3 _S2089 = _S2060;
                            if((_S2060[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_15 = _S2056 / _S2083[1U] + _S2086.offsets_0[1U];
                            float4 copySlopes_4 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S2084);
                            float4 moments_7 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S2084);
                            float4 slopes_20 = slopes_16 + _S2089[1U] * copySlopes_4;
                            float dxz_19 = dxz_15 + _S2089[1U] * moments_7.w;
                            float _S2090 = copySlopes_4.x;
                            float _S2091 = copySlopes_4.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2089[1U] * _S2089[1U] * _S2085 * float3(max(moments_7.x - _S2090 * _S2090, 0.0f), max(moments_7.y - _S2091 * _S2091, 0.0f), moments_7.z - _S2090 * _S2091);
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
                            float3 _S2092 = _S2060;
                            if((_S2060[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_16 = _S2056 / _S2083[1U] + _S2086.offsets_0[2U];
                            float4 copySlopes_5 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S2084);
                            float4 moments_8 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S2084);
                            float4 slopes_21 = slopes_16 + _S2092[2U] * copySlopes_5;
                            float dxz_20 = dxz_15 + _S2092[2U] * moments_8.w;
                            float _S2093 = copySlopes_5.x;
                            float _S2094 = copySlopes_5.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2092[2U] * _S2092[2U] * _S2085 * float3(max(moments_8.x - _S2093 * _S2093, 0.0f), max(moments_8.y - _S2094 * _S2094, 0.0f), moments_8.z - _S2093 * _S2094);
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
                float4 _S2095 = _S2058;
                if(_S2057 >= (_S2058[2U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_2 = _S2057 * 256.0f / _S2095[2U];
                float _S2096 = max(log2(texelsWide_2), 0.0f);
                float _S2097 = saturate(texelsWide_2 - 1.0f);
                OceanTiles_0 _S2098 = OceanTilesAt_0(_S2056, 2U, _S2095[2U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2061 = _S2098.weights_0;
                            if((_S2098.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_17 = _S2056 / _S2095[2U] + _S2098.offsets_0[0U];
                            float4 copySlopes_6 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S2096);
                            float4 moments_9 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S2096);
                            float4 slopes_22 = slopes_16 + _S2098.weights_0[0U] * copySlopes_6;
                            float dxz_21 = dxz_15 + _S2098.weights_0[0U] * moments_9.w;
                            float _S2099 = copySlopes_6.x;
                            float _S2100 = copySlopes_6.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2098.weights_0[0U] * _S2098.weights_0[0U] * _S2097 * float3(max(moments_9.x - _S2099 * _S2099, 0.0f), max(moments_9.y - _S2100 * _S2100, 0.0f), moments_9.z - _S2099 * _S2100);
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
                            float3 _S2101 = _S2061;
                            if((_S2061[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_18 = _S2056 / _S2095[2U] + _S2098.offsets_0[1U];
                            float4 copySlopes_7 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S2096);
                            float4 moments_10 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S2096);
                            float4 slopes_23 = slopes_16 + _S2101[1U] * copySlopes_7;
                            float dxz_22 = dxz_15 + _S2101[1U] * moments_10.w;
                            float _S2102 = copySlopes_7.x;
                            float _S2103 = copySlopes_7.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2101[1U] * _S2101[1U] * _S2097 * float3(max(moments_10.x - _S2102 * _S2102, 0.0f), max(moments_10.y - _S2103 * _S2103, 0.0f), moments_10.z - _S2102 * _S2103);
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
                            float3 _S2104 = _S2061;
                            if((_S2061[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_19 = _S2056 / _S2095[2U] + _S2098.offsets_0[2U];
                            float4 copySlopes_8 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S2096);
                            float4 moments_11 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S2096);
                            float4 slopes_24 = slopes_16 + _S2104[2U] * copySlopes_8;
                            float dxz_23 = dxz_15 + _S2104[2U] * moments_11.w;
                            float _S2105 = copySlopes_8.x;
                            float _S2106 = copySlopes_8.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2104[2U] * _S2104[2U] * _S2097 * float3(max(moments_11.x - _S2105 * _S2105, 0.0f), max(moments_11.y - _S2106 * _S2106, 0.0f), moments_11.z - _S2105 * _S2106);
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
                float4 _S2107 = _S2058;
                if(_S2057 >= (_S2058[3U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_3 = _S2057 * 256.0f / _S2107[3U];
                float _S2108 = max(log2(texelsWide_3), 0.0f);
                float _S2109 = saturate(texelsWide_3 - 1.0f);
                OceanTiles_0 _S2110 = OceanTilesAt_0(_S2056, 3U, _S2107[3U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S2062 = _S2110.weights_0;
                            if((_S2110.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_20 = _S2056 / _S2107[3U] + _S2110.offsets_0[0U];
                            float4 copySlopes_9 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2108);
                            float4 moments_12 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2108);
                            float4 slopes_25 = slopes_16 + _S2110.weights_0[0U] * copySlopes_9;
                            float dxz_24 = dxz_15 + _S2110.weights_0[0U] * moments_12.w;
                            float _S2111 = copySlopes_9.x;
                            float _S2112 = copySlopes_9.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2110.weights_0[0U] * _S2110.weights_0[0U] * _S2109 * float3(max(moments_12.x - _S2111 * _S2111, 0.0f), max(moments_12.y - _S2112 * _S2112, 0.0f), moments_12.z - _S2111 * _S2112);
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
                            float3 _S2113 = _S2062;
                            if((_S2062[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_21 = _S2056 / _S2107[3U] + _S2110.offsets_0[1U];
                            float4 copySlopes_10 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2108);
                            float4 moments_13 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2108);
                            float4 slopes_26 = slopes_16 + _S2113[1U] * copySlopes_10;
                            float dxz_25 = dxz_15 + _S2113[1U] * moments_13.w;
                            float _S2114 = copySlopes_10.x;
                            float _S2115 = copySlopes_10.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2113[1U] * _S2113[1U] * _S2109 * float3(max(moments_13.x - _S2114 * _S2114, 0.0f), max(moments_13.y - _S2115 * _S2115, 0.0f), moments_13.z - _S2114 * _S2115);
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
                            float3 _S2116 = _S2062;
                            if((_S2062[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_22 = _S2056 / _S2107[3U] + _S2110.offsets_0[2U];
                            float4 copySlopes_11 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2108);
                            float4 moments_14 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2108);
                            float4 slopes_27 = slopes_16 + _S2116[2U] * copySlopes_11;
                            float dxz_26 = dxz_15 + _S2116[2U] * moments_14.w;
                            float _S2117 = copySlopes_11.x;
                            float _S2118 = copySlopes_11.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2116[2U] * _S2116[2U] * _S2109 * float3(max(moments_14.x - _S2117 * _S2117, 0.0f), max(moments_14.y - _S2118 * _S2118, 0.0f), moments_14.z - _S2117 * _S2118);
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
    smooth_1.normal_98 = OceanSurfaceNormal_0(slopes_16, dxz_15, _S2056, _S2065.y);
    return smooth_1;
}

float3 OceanWaterLight_1(Surface_0 surface_22, float3 view_63, float3 toLight_24, bool distant_0)
{
    float upDotL_1 = dot(surface_22.seaUp_0, toLight_24);
    uint _S2119 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S2120 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float3 seenNormal_0 = OceanSeenNormal_0(surface_22, view_63);
    bool _S2121;
    if(distant_0)
    {
        _S2121 = upDotL_1 > 0.0f;
    }
    else
    {
        _S2121 = false;
    }
    float3 into_4;
    float deviation_1;
    if(_S2121)
    {
        float seenUp_5;
        float3 seen_27 = OceanSeen_0(seenNormal_0, surface_22.seaUp_0, view_63, seenUp_5);
        float underL_1 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_1 * upDotL_1));
        float _S2122 = _S2120[int(0)].water_0.w;
        float3 along_9 = _S2122 / (underL_1 + seenUp_5) * (seenUp_5 * (0.746268630027771f * toLight_24 + (underL_1 - 0.746268630027771f * upDotL_1) * surface_22.seaUp_0) - underL_1 * seen_27);
        float3 along_10 = along_9 - dot(along_9, surface_22.seaUp_0) * surface_22.seaUp_0;
        OceanSmooth_0 _S2123 = OceanSmoothAt_0(_S2119, int(0), surface_22.seaPlace_0 + along_10.xz, max(max(2.0f * length(along_10), 0.5f * _S2122), surface_22.seaWide_0));
        float2 _S2124 = (toLight_24 - dot(_S2123.normal_98, toLight_24) * _S2123.normal_98).xz;
        float2 azimuth_0 = _S2124 / max(length(_S2124), 9.99999997475242708e-07f);
        float _S2125 = azimuth_0.x;
        float _S2126 = azimuth_0.y;
        float _S2127 = sqrt(max(_S2123.covariance_16.x * _S2125 * _S2125 + _S2123.covariance_16.y * _S2126 * _S2126 + 2.0f * _S2123.covariance_16.z * _S2125 * _S2126, 0.0f));
        into_4 = _S2123.normal_98;
        deviation_1 = _S2127;
    }
    else
    {
        into_4 = surface_22.seaUp_0;
        deviation_1 = 0.0f;
    }
    return surface_22.sea_3 * surface_22.diffuseColor_0 / 3.1415927410125732f * OceanWaterLit_0(_S2120[int(0)].waterPure_0.xyz, _S2120[int(0)].waterMany_0.xyz, seenNormal_0, into_4, view_63, toLight_24, deviation_1);
}

float3 OceanFoamLight_0(Surface_0 surface_23, float3 toLight_25, float nDotL_9)
{
    return surface_23.seaFoam_0 * (1.0f - surface_23.sea_3) * surface_23.diffuseColor_0 / 3.1415927410125732f * (saturate(dot(surface_23.seaUp_0, toLight_25)) - saturate(nDotL_9));
}

static float3 gShadingBeam_0 = (float3)0.0f;

static float3 gShadingFocused_0 = (float3)0.0f;

float3 EnvironmentSheenRadiance_0(int _S2128, float3 _S2129, float _S2130)
{
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S2128].samplerId_0], EnvironmentCoordinates_0(EnvironmentDirection_0(_S2129)), _S2130 * (gSetModelInstances_gEnvironment_0[_S2128].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}

float3 Shade_0(Surface_0 surface_24, float3 view_64, float3 position_113, float4 tracedBase_0, float4 tracedCoat_0)
{
    Surface_0 _S2131 = surface_24;
    float3 normal_99 = _S2131.normal_29;
    float roughness_35 = _S2131.roughness_11;
    float _S2132 = max(dot(_S2131.normal_29, view_64), 9.9999997473787516e-05f);
    float3 environmentSpecular_0 = EnvironmentSpecular_0(surface_24, view_64);
    SurfaceUnderSpecular_0(_S2131, environmentSpecular_0);
    float3 reflectionNormal_1 = ReflectionNormal_0(_S2131, view_64);
    float3 _S2133 = - view_64;
    float3 reflected_3 = DominantDirection_0(reflectionNormal_1, reflect(_S2133, reflectionNormal_1), roughness_35);
    float3 _S2134 = 2.0f * _S2132 * normal_99 - view_64;
    float3 _S2135 = EnvironmentRadiance_1(int(0), reflected_3, roughness_35);
    float3 environmentRadiance_0;
    if((_S2131.retroreflection_1) > 0.0f)
    {
        environmentRadiance_0 = lerp(_S2135, EnvironmentRadiance_1(int(0), DominantDirection_0(reflectionNormal_1, view_64, roughness_35), roughness_35), (float3)_S2131.retroreflection_1);
    }
    else
    {
        environmentRadiance_0 = _S2135;
    }
    float3 fogLight_6;
    float3 fogTransmittance_5;
    FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), reflected_3, position_113, roughness_35, fogLight_6, fogTransmittance_5);
    float3 _S2136 = environmentRadiance_0 * fogTransmittance_5 + fogLight_6;
    float3 water_5;
    bool _S2137 = EnvironmentUnderWater_0(int(0), position_113, reflected_3, water_5);
    if(_S2137)
    {
        environmentRadiance_0 = water_5;
    }
    else
    {
        environmentRadiance_0 = _S2136;
    }
    uint debugView_4 = DebugView_0();
    if((DebugViewGi_0(debugView_4)) != 0U)
    {
        float3 debug_4 = GiIrradiance_0(position_113, normal_99, GiDebug_0(), view_64);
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
        float _S2138 = near_3.w;
        if(_S2138 > 0.0f)
        {
            environmentRadiance_0 = near_3.xyz / _S2138;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    float _S2139 = near_3.w;
    bool _S2140 = _S2139 >= 0.0f;
    bool gather_2;
    if(_S2140)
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
        gatherShare_0 = smoothstep(0.019999999552965164f, 0.10000000149011612f, _S2139);
    }
    else
    {
        gatherShare_0 = 0.0f;
    }
    bool gathered_1 = gatherShare_0 >= 1.0f;
    bool giMoving_0 = false;
    float4 _S2141 = (float4)0.0f;
    GiSample_0 gi_45;
    gi_45.r_6 = _S2141;
    gi_45.g_1 = _S2141;
    gi_45.b_2 = _S2141;
    gi_45.z_0 = _S2141;
    gi_45.last_4 = _S2141;
    gi_45.valid_1 = false;
    gi_45.inside_0 = false;
    gi_45.held_0 = 0.0f;
    gi_45.inside_0 = true;
    gi_45.held_0 = 1.0f;
    bool highlights_2;
    if(!gathered_1)
    {
        GiSeen_0 _S2142 = GiSeenFragment_0();
        if(_S2139 < 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = gather_2;
        }
        GiSample_0 _S2143 = GiSampleSurface_0(position_113, normal_99, view_64, _S2142, highlights_2, giMoving_0, true);
        gi_45 = _S2143;
    }
    float giTrust_1;
    if(gather_2)
    {
        if(gi_45.valid_1)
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
        if(_S2140)
        {
            giTrust_1 = GiLookupTrust_1(gi_45, giMoving_0);
        }
        else
        {
            giTrust_1 = 1.0f;
        }
    }
    float3 indirect_7;
    float tracedShare_1;
    if(gi_45.valid_1)
    {
        indirect_7 = GiEvaluate_0(gi_45, normal_99);
    }
    else
    {
        if(gi_45.inside_0)
        {
            tracedShare_1 = 0.0f;
        }
        else
        {
            tracedShare_1 = -1.0f;
        }
        indirect_7 = (float3)tracedShare_1;
    }
    if(gi_45.inside_0)
    {
        highlights_2 = (gi_45.held_0) < 1.0f;
    }
    else
    {
        highlights_2 = false;
    }
    if(highlights_2)
    {
        indirect_7 = lerp(EnvironmentIrradiance_0(int(0), normal_99, position_113.y), indirect_7, (float3)gi_45.held_0);
    }
    float3 diffuseEnvironment_0;
    if(gather_2)
    {
        uint show_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
        float3 light_57 = near_3.xyz / max(_S2139, 0.0010000000474974513f);
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 0U)
        {
            float3 _S2144 = EnvironmentIrradiance_0(int(0), normal_99, position_113.y);
            if(gathered_1)
            {
                tracedShare_1 = GiHeld_0(position_113);
            }
            else
            {
                tracedShare_1 = gi_45.held_0;
            }
            diffuseEnvironment_0 = lerp(_S2144, light_57, (float3)tracedShare_1);
        }
        else
        {
            diffuseEnvironment_0 = light_57;
        }
        if(show_1 == 2U)
        {
            indirect_7 = (float3)pow(saturate(_S2139), 2.2000000476837158f);
        }
        else
        {
            if(show_1 == 1U)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = !gi_45.valid_1;
            }
            if(gather_2)
            {
                indirect_7 = diffuseEnvironment_0;
            }
            else
            {
                indirect_7 = lerp(indirect_7, diffuseEnvironment_0, (float3)gatherShare_0);
            }
        }
    }
    else
    {
        indirect_7 = GiNearIrradiance_0(near_3, indirect_7, giTrust_1);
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
        if((indirect_7.x) >= 0.0f)
        {
            environmentRadiance_0 = indirect_7;
        }
        else
        {
            environmentRadiance_0 = EnvironmentIrradiance_0(int(0), normal_99, position_113.y);
        }
        return environmentRadiance_0;
    }
    bool _S2145 = (indirect_7.x) >= 0.0f;
    if(_S2145)
    {
        float3 _S2146 = EnvironmentIrradiance_0(int(0), normal_99, position_113.y);
        environmentRadiance_0 = ReflectionPredictedFrom_0(environmentRadiance_0, ReflectionPredictedIndirect_0(gi_45, indirect_7, saturate(Luminance_0(indirect_7) / max(Luminance_0(_S2146), 9.9999997473787516e-05f)), giTrust_1, ReflectionIndirectShare_0(roughness_35, EnvironmentSeenWhole_0(indirect_7, _S2146)), reflected_3));
    }
    bool _S2147 = TracedReflectionsOn_0();
    bool coatShown_0;
    float untraced_0;
    float unshadowed_1;
    float coatGlossyShare_0;
    if(_S2147)
    {
        float strength_5 = Luminance_0(environmentSpecular_0) * _S2131.occlusion_1;
        if(TracedGlossyHere_0())
        {
            bool _S2148 = debugView_4 == 0U;
            if(_S2148)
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
                tracedShare_1 = TracedGlossyShare_0(roughness_35, strength_5);
            }
            else
            {
                tracedShare_1 = 0.0f;
            }
            float coatStrength_1 = 0.0f;
            if((_S2131.clearcoat_1) > 0.0f)
            {
                float3 _S2149 = ClearcoatReflected_0(_S2131, view_64, coatStrength_1);
            }
            if(_S2148)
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
                gather_2 = (_S2131.clearcoat_1) > 0.0f;
            }
            else
            {
                gather_2 = false;
            }
            if(gather_2)
            {
                untraced_0 = TracedGlossyShare_0(_S2131.clearcoatRoughness_0, coatStrength_1);
            }
            else
            {
                untraced_0 = 0.0f;
            }
            if((_S2131.clearcoatRoughness_0) > 0.15000000596046448f)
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
            float tracedShare_2 = TracedShare_1(roughness_35, strength_5);
            if((tracedBase_0.w) > 0.0f)
            {
                float3 _S2150 = lerp(environmentRadiance_0, tracedBase_0.xyz, (float3)tracedShare_2);
                tracedShare_1 = tracedShare_2;
                environmentRadiance_0 = _S2150;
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
        return _S2131.occlusion_1 * environmentSpecular_0 * environmentRadiance_0;
    }
    float3 _S2151 = _S2131.diffuseColor_0;
    if(_S2145)
    {
    }
    else
    {
        indirect_7 = EnvironmentIrradiance_0(int(0), normal_99, position_113.y);
    }
    float3 diffuseEnvironment_1 = _S2151 * indirect_7;
    if((_S2131.sea_3) > 0.0f)
    {
        diffuseEnvironment_0 = diffuseEnvironment_1 * (1.0f - _S2131.sea_3 + _S2131.sea_3 * OceanWaterSky_0(gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterPure_0.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterMany_0.xyz, OceanSeenNormal_0(_S2131, view_64), _S2131.seaUp_0, view_64));
    }
    else
    {
        diffuseEnvironment_0 = diffuseEnvironment_1;
    }
    if((_S2131.diffuseTransmission_1) > 0.0f)
    {
        float3 _S2152 = - normal_99;
        float3 behind_5 = GiIrradiance_0(position_113, _S2152, 0U, (float3)0.0f);
        float3 _S2153 = _S2131.diffuseTransmissionColor_0;
        if((behind_5.x) >= 0.0f)
        {
            indirect_7 = behind_5;
        }
        else
        {
            indirect_7 = EnvironmentIrradiance_0(int(0), _S2152, position_113.y);
        }
        diffuseEnvironment_0 = lerp(diffuseEnvironment_0, _S2153 * indirect_7, (float3)_S2131.diffuseTransmission_1);
    }
    float3 result_26 = _S2131.occlusion_1 * (diffuseEnvironment_0 + environmentSpecular_0 * environmentRadiance_0) + _S2131.transmitted_0 * (1.0f - environmentSpecular_0);
    float _S2154 = max(_S2131.sheenColor_0.x, max(_S2131.sheenColor_0.y, _S2131.sheenColor_0.z));
    float sheenAlbedoView_0 = SheenAlbedo_0(_S2132, _S2131.sheenRoughness_0);
    bool _S2155 = _S2154 > 0.0f;
    float3 result_27;
    if(_S2155)
    {
        result_27 = result_26 * (1.0f - _S2154 * sheenAlbedoView_0) + _S2131.occlusion_1 * _S2131.sheenColor_0 * sheenAlbedoView_0 * EnvironmentSheenRadiance_0(int(0), reflect(_S2133, normal_99), _S2131.sheenRoughness_0);
    }
    else
    {
        result_27 = result_26;
    }
    float coatFresnel_0 = ClearcoatFresnel_0(_S2131, view_64);
    float _S2156 = max(dot(_S2131.clearcoatNormal_0, view_64), 9.9999997473787516e-05f);
    float _S2157 = max(_S2131.clearcoatRoughness_0 * _S2131.clearcoatRoughness_0, 0.0010000000474974513f);
    if((_S2131.clearcoat_1) > 0.0f)
    {
        gatherShare_0 = SpecularEnergyCompensation_0((float3)0.039999999105930328f, EnvironmentBrdfTerms_0(_S2131.clearcoatRoughness_0, _S2156)).x;
    }
    else
    {
        gatherShare_0 = 1.0f;
    }
    float3 attenuation_8;
    if((_S2131.clearcoat_1) > 0.0f)
    {
        float coatStrength_2;
        float3 coatReflected_0 = ClearcoatReflected_0(_S2131, view_64, coatStrength_2);
        float3 _S2158 = EnvironmentRadiance_1(int(0), coatReflected_0, _S2131.clearcoatRoughness_0);
        if(_S2147)
        {
            untraced_0 = TracedShare_1(_S2131.clearcoatRoughness_0, coatStrength_2);
        }
        else
        {
            untraced_0 = 0.0f;
        }
        if(TracedGlossyHere_0())
        {
            if(coatGlossyShare_0 > 0.0f)
            {
                attenuation_8 = _S2158 * (1.0f - coatGlossyShare_0);
            }
            else
            {
                attenuation_8 = _S2158;
            }
        }
        else
        {
            if((tracedCoat_0.w) > 0.0f)
            {
                attenuation_8 = lerp(_S2158, tracedCoat_0.xyz, (float3)untraced_0);
            }
            else
            {
                attenuation_8 = _S2158;
            }
        }
        result_27 = result_27 * (1.0f - coatFresnel_0) + _S2131.occlusion_1 * _S2131.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, _S2131.clearcoatRoughness_0, _S2156) * attenuation_8;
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
        untraced_0 = 1.0f - TracedGlossyShare_0(roughness_35, 1.0f);
    }
    bool _S2159 = (emitted_4.x) >= 0.0f;
    if(_S2159)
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
        float3 _S2160 = EmitterSpecular_0(_S2131, view_64, position_113);
        environmentRadiance_0 = _S2160;
    }
    else
    {
        environmentRadiance_0 = (float3)0.0f;
    }
    float3 specular_8 = EmitterSpecularOverFrames_0(environmentRadiance_0, highlights_2);
    if(_S2159)
    {
        result_27 = result_27 + _S2131.diffuseColor_0 * emitted_4;
    }
    if(highlights_2)
    {
        result_27 = result_27 + untraced_0 * specular_8;
    }
    uint clusterFirst_2;
    uint clusterCount_2;
    bool _S2161 = ClusterLights_0(position_113, clusterFirst_2, clusterCount_2);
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
            if(_S2161)
            {
                lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
            }
            else
            {
                lightIt_5 = clusterIt_2;
            }
            LightData_0 light_58 = gSetModelInstances_gLights_0.Load(lightIt_5);
            float3 toLight_26;
            float _S2162 = LightFalloff_0(light_58, position_113, toLight_26);
            float weight_22 = _S2162 * saturate(dot(normal_99, toLight_26)) * Luminance_0(light_58.intensity_0.xyz);
            if(weight_22 <= 0.0f)
            {
                clusterIt_2 = clusterIt_2 + 1U;
                continue;
            }
            float unshadowed_2 = unshadowed_1 + weight_22;
            float3 _S2163 = ShadowFactor_0(lightIt_5, light_58, position_113, _S2131.geometryNormal_7, toLight_26);
            float reaching_1 = reaching_0 + weight_22 * Luminance_0(_S2163);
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
    gShadingAway_0 = _S2131.geometryNormal_7.xz;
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
        if(_S2161)
        {
            lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
        }
        else
        {
            lightIt_5 = clusterIt_2;
        }
        if(LightOutOfRange_0(lightIt_5, position_113))
        {
            clusterIt_2 = clusterIt_2 + 1U;
            continue;
        }
        LightData_0 light_59 = gSetModelInstances_gLights_0.Load(lightIt_5);
        float3 toLight_27;
        float3 _S2164 = (float3)0.0f;
        float3 unfocused_6 = _S2164;
        float swing_6 = 0.0f;
        if((_S2131.sea_3) > 0.0f)
        {
            gather_2 = true;
        }
        else
        {
            gather_2 = (_S2131.seaFoam_0) > 0.0f;
        }
        if(gather_2)
        {
            float3 _S2165 = LightAttenuation_0(lightIt_5, light_59, position_113, _S2131.geometryNormal_7, toLight_27);
            environmentRadiance_0 = _S2165;
        }
        else
        {
            float3 _S2166 = LightAttenuationWater_0(lightIt_5, light_59, position_113, _S2131.geometryNormal_7, toLight_27, unfocused_6, swing_6);
            environmentRadiance_0 = _S2166;
        }
        float3 toMirror_3 = _S2164;
        float3 mirroredUnfocused_0 = _S2164;
        float mirroredSwing_0 = 0.0f;
        if((_S2131.sea_3) > 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = (_S2131.seaFoam_0) > 0.0f;
        }
        if(highlights_2)
        {
            indirect_7 = _S2164;
        }
        else
        {
            float3 _S2167 = LightMirror_0(lightIt_5, light_59, position_113, _S2131.geometryNormal_7, toMirror_3, mirroredUnfocused_0, mirroredSwing_0);
            indirect_7 = _S2167;
        }
        uint _S2168;
        if(Skipped_0(12288U))
        {
            _S2168 = 1U;
        }
        else
        {
            _S2168 = 2U;
        }
        attenuation_8 = environmentRadiance_0;
        uint wayIt_0 = 0U;
        float3 result_28 = result_27;
        for(;;)
        {
            if(wayIt_0 < _S2168)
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
                attenuation_8 = indirect_7;
            }
            if(all(attenuation_8 <= 0.0f))
            {
                wayIt_0 = wayIt_0 + 1U;
                continue;
            }
            float3 halfway_2 = normalize(toLight_27 + view_64);
            float vDotH_0 = saturate(dot(view_64, halfway_2));
            float nDotL_10 = dot(normal_99, toLight_27);
            float3 lit_15;
            float3 lit_16;
            if(nDotL_10 > 0.0f)
            {
                float nDotH_5 = saturate(dot(normal_99, halfway_2));
                float3 lit_17 = BaseLobe_0(_S2131, view_64, toLight_27, nDotL_10);
                if((_S2131.retroreflection_1) > 0.0f)
                {
                    lit_15 = lerp(lit_17, BaseLobe_0(_S2131, _S2134, toLight_27, nDotL_10), (float3)_S2131.retroreflection_1);
                }
                else
                {
                    lit_15 = lit_17;
                }
                float3 lit_18 = lit_15 * nDotL_10;
                if(_S2155)
                {
                    lit_16 = lit_18 * min(1.0f - _S2154 * sheenAlbedoView_0, 1.0f - _S2154 * SheenAlbedo_0(nDotL_10, _S2131.sheenRoughness_0)) + _S2131.sheenColor_0 * DistributionCharlie_0(nDotH_5, _S2131.sheenRoughness_0) * VisibilitySheen_0(nDotL_10, _S2132, _S2131.sheenRoughness_0) * nDotL_10;
                }
                else
                {
                    lit_16 = lit_18;
                }
                lit_15 = lit_16;
            }
            else
            {
                lit_15 = _S2164;
            }
            if((_S2131.sea_3) > 0.0f)
            {
                lit_16 = lit_15 + OceanWaterLight_1(_S2131, view_64, toLight_27, (light_59.type_0) == 0U);
            }
            else
            {
                lit_16 = lit_15;
            }
            float3 lit_19;
            if((_S2131.seaFoam_0) > 0.0f)
            {
                lit_19 = lit_16 + OceanFoamLight_0(_S2131, toLight_27, nDotL_10);
            }
            else
            {
                lit_19 = lit_16;
            }
            if((_S2131.diffuseTransmission_1) > 0.0f)
            {
                coatShown_0 = nDotL_10 < 0.0f;
            }
            else
            {
                coatShown_0 = false;
            }
            float3 lit_20;
            if(coatShown_0)
            {
                lit_20 = lit_19 + _S2131.diffuseTransmission_1 * _S2131.diffuseTransmissionColor_0 / 3.1415927410125732f * - nDotL_10;
            }
            else
            {
                lit_20 = lit_19;
            }
            float coatNDotL_0 = dot(_S2131.clearcoatNormal_0, toLight_27);
            float3 lit_21;
            if((_S2131.clearcoat_1) > 0.0f)
            {
                float3 lit_22 = lit_20 * (1.0f - coatFresnel_0);
                if(coatNDotL_0 > 0.0f)
                {
                    lit_21 = lit_22 + _S2131.clearcoat_1 * gatherShare_0 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, vDotH_0) * DistributionGgx_0(saturate(dot(_S2131.clearcoatNormal_0, halfway_2)), _S2157) * VisibilitySmithGgxCorrelated_0(coatNDotL_0, _S2156, _S2157) * coatNDotL_0;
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
            float3 _S2169 = lit_21 * light_59.intensity_0.xyz;
            float3 result_29 = result_28 + _S2169 * attenuation_8;
            float3 beam_0 = _S2169 * unfocused_6;
            gShadingBeam_0 = gShadingBeam_0 + beam_0;
            gShadingFocused_0 = gShadingFocused_0 + beam_0 * swing_6;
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

bool MaterialOcean_0(uint _S2170)
{
    bool _S2171;
    if(!Skipped_0(4096U))
    {
        _S2171 = (gSetMaterial_gMaterialData_0[_S2170].ocean_0) == 1U;
    }
    else
    {
        _S2171 = false;
    }
    return _S2171;
}

bool MaterialSeabed_0(uint _S2172)
{
    bool _S2173;
    if(!Skipped_0(4096U))
    {
        _S2173 = (gSetMaterial_gMaterialData_0[_S2172].ocean_0) == 2U;
    }
    else
    {
        _S2173 = false;
    }
    return _S2173;
}

bool Layer_0(uint _S2174, uint _S2175)
{
    return ((gSetMaterial_gMaterialData_0[_S2174].flags_0) & _S2175) != 0U;
}

float3 MultiscatterColor_0(uint _S2176, float4 _S2177)
{
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S2176].multiscatterColor_0.xyz;
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S2176].flags_0) & 2147483648U) != 0U)
    {
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S2176].multiscatterColorView_0, _S2177).xyz;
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
    float2 _S2178 = float2(1.0f, 0.0f);
    float3 _S2179 = float3(0.0f, 1.0f, 0.0f);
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
        oceanUp_0 = _S2179;
        oceanWide_0 = 0.0f;
        oceanAnisotropy_0 = 0.0f;
        oceanAlong_0 = _S2178;
    }
    if(MaterialSeabed_0(input_0.materialId_2))
    {
        v_10.normal_1 = SeabedNormal_0(v_10.texCoord01_0.xy);
    }
    float4 _S2180 = gSetMaterial_gMaterialData_0[materialId_3].color_0;
    float4 color_20 = v_10.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        color_20.xyz = lerp(color_20.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].bubbleWater_0.xyz * _S2180.xyz, (float3)oceanBubbles_0);
    }
    float3 waterColor_0 = color_20.xyz;
    color_20.xyz = lerp(color_20.xyz, (float3)0.40000000596046448f, (float3)oceanFoam_0);
    float sea_5;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        sea_5 = (1.0f - oceanFoam_0) * Luminance_0(waterColor_0) / max(Luminance_0(color_20.xyz), 9.99999993922529029e-09f);
    }
    else
    {
        sea_5 = 0.0f;
    }
    float _S2181 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {
        color_20.xyz = color_20.xyz * GroundPattern_0(v_10.texCoord01_0.xy, _S2181, gSetMaterial_gMaterialData_0[materialId_3].groundPattern_0);
    }
    uint _S2182 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;
    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_19 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, v_10.texCoord01_0);
        if((sample_19.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {
            CutOutFragment_0();
        }
        color_20 = color_20 * sample_19;
    }
    bool unlit_0;
    if((_S2182 & 2U) != 0U)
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
        unlit_0 = (_S2182 & 64U) != 0U;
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
    bool _S2183;
    if(!unlit_0)
    {
        _S2183 = (_S2182 & 4U) != 0U;
    }
    else
    {
        _S2183 = false;
    }
    if(_S2183)
    {
        normal_100 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_100, v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
    }
    else
    {
        normal_100 = geometryNormal_20;
    }
    float4 _S2184 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;
    float3 emissive_2;
    if((_S2182 & 8U) != 0U)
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
        if((_S2182 & 64U) != 0U)
        {
            unlitEmissive_0 = (float3)0.0f;
        }
        else
        {
            unlitEmissive_0 = emissive_2;
        }
        float3 value_6;
        bool _S2185 = DebugSurfaceValue_0(debugView_5, color_20.xyz, normal_100, geometryNormal_20, 1.0f, 0.0f, 1.0f, input_0.materialId_2, v_10.texCoord01_0.xy, value_6);
        if(_S2185)
        {
            return float4(value_6, color_20.w);
        }
        if(debugView_5 != 0U)
        {
            if(debugView_5 == 11U)
            {
                oceanUp_0 = color_20.xyz + unlitEmissive_0;
            }
            else
            {
                oceanUp_0 = (float3)0.0f;
            }
            return float4(oceanUp_0, color_20.w);
        }
        return float4(color_20.xyz + unlitEmissive_0, color_20.w);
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
    if((_S2182 & 32U) != 0U)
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
    if((_S2182 & 16U) != 0U)
    {
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, v_10.texCoord01_0).x, _S2184.w);
    }
    else
    {
        occlusion_2 = 1.0f;
    }
    float _S2186 = 1.0f - oceanFoam_0;
    float specular_9 = gSetMaterial_gMaterialData_0[materialId_3].specular_0 * _S2186;
    float specular_10;
    if((_S2182 & 128U) != 0U)
    {
        specular_10 = specular_9 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, v_10.texCoord01_0).x;
    }
    else
    {
        specular_10 = specular_9;
    }
    float4 _S2187 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;
    float4 specularColor_3 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);
    float4 specularColor_4;
    if((_S2182 & 256U) != 0U)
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
        float4 _S2188 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;
        surface_25.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S2182 & 2048U) != 0U)
        {
            surface_25.clearcoat_1 = surface_25.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, v_10.texCoord01_0).x;
        }
        surface_25.clearcoatRoughness_0 = _S2188.y;
        if((_S2182 & 4096U) != 0U)
        {
            surface_25.clearcoatRoughness_0 = surface_25.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, v_10.texCoord01_0).x;
        }
        if((_S2182 & 8192U) != 0U)
        {
            surface_25.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S2188.z, normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);
        }
    }
    float3 _S2189 = (float3)0.0f;
    surface_25.sheenColor_0 = _S2189;
    surface_25.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {
        float4 _S2190 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;
        surface_25.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S2182 & 32768U) != 0U)
        {
            surface_25.sheenColor_0 = surface_25.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, v_10.texCoord01_0).xyz;
        }
        surface_25.sheenRoughness_0 = _S2190.w;
        if((_S2182 & 65536U) != 0U)
        {
            surface_25.sheenRoughness_0 = surface_25.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, v_10.texCoord01_0).x;
        }
    }
    float outsideIor_2 = SurroundingIor_0(v_10.position_0);
    if((_S2182 & 512U) != 0U)
    {
        surface_25.f0_4 = specularColor_4.xyz;
        surface_25.f90_3 = 1.0f;
        surface_25.diffuseColor_0 = color_20.xyz;
        surface_25.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[materialId_3].roughness_0 * specularColor_4.w);
    }
    else
    {
        float3 _S2191 = (float3)metallic_8;
        surface_25.f0_4 = lerp(DielectricFresnel0_0(_S2187.w, outsideIor_2, specularColor_4.xyz, specular_10), color_20.xyz, _S2191);
        surface_25.f90_3 = lerp(specular_10, 1.0f, metallic_8);
        surface_25.diffuseColor_0 = lerp(color_20.xyz, _S2189, _S2191);
        surface_25.roughness_11 = roughness_36;
    }
    uint viewId_8 = gShadingViewId_0;
    float3 view_65 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - v_10.position_0);
    surface_25.transmitted_0 = _S2189;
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
        float4 _S2192 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S2182 & 262144U) != 0U)
        {
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionSpread_0 = transmission_3;
        }
        float transmissionThickness_1 = _S2192.y;
        if((_S2182 & 524288U) != 0U)
        {
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            transmissionIor_0 = transmissionThickness_1;
        }
        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S2187.w;
        float _S2193 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S2192.w;
        surface_25.diffuseColor_0 = surface_25.diffuseColor_0 * (1.0f - transmissionSpread_0);
        float _S2194 = transmissionSpread_0;
        transmissionSpread_0 = _S2193;
        transmissionIor_0 = transmissionIor_1;
        transmission_2 = _S2194;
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
    surface_25.anisotropyT_0 = _S2189;
    surface_25.anisotropyB_0 = _S2189;
    float thickness_7;
    if(Layer_0(input_0.materialId_2, 1048576U))
    {
        TextureView_0 frameView_0;
        frameView_0.uTransform_0 = float4(1.0f, 0.0f, 0.0f, 0.0f);
        frameView_0.vTransform_0 = float4(0.0f, 1.0f, 0.0f, 0.0f);
        frameView_0.textureId_1 = 0U;
        frameView_0.samplerId_1 = 0U;
        frameView_0.texCoordSet_0 = 0U;
        frameView_0.flags_1 = 0U;
        float4 _S2195 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;
        float strength_6 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;
        float2 direction_46;
        if((_S2182 & 2097152U) != 0U)
        {
            TextureView_0 _S2196 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);
            frameView_0 = _S2196;
            float3 sample_21 = SampleView_0(_S2196, ViewTexCoord_0(_S2196, v_10.texCoord01_0)).xyz;
            float strength_7 = strength_6 * sample_21.z;
            direction_46 = sample_21.xy * 2.0f - 1.0f;
            thickness_7 = strength_7;
        }
        else
        {
            direction_46 = _S2178;
            thickness_7 = strength_6;
        }
        float _S2197 = _S2195.y;
        float _S2198 = direction_46.x;
        float _S2199 = _S2195.z;
        float _S2200 = direction_46.y;
        float3x3 frame_4 = SurfaceFrame_0(normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, frameView_0, faceSign_2);
        float3 t_18 = (_S2197 * _S2198 - _S2199 * _S2200) * frame_4[int(0)] - (_S2199 * _S2198 + _S2197 * _S2200) * frame_4[int(1)];
        float3 t_19 = t_18 - normal_100 * dot(normal_100, t_18);
        if((dot(t_19, t_19)) > 9.99999993922529029e-09f)
        {
            surface_25.anisotropy_2 = saturate(thickness_7);
            float3 _S2201 = normalize(t_19);
            surface_25.anisotropyT_0 = _S2201;
            surface_25.anisotropyB_0 = cross(normal_100, _S2201);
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
            surface_25.anisotropy_2 = oceanAnisotropy_0 * _S2186;
            float3 _S2202 = normalize(t_21);
            surface_25.anisotropyT_0 = _S2202;
            surface_25.anisotropyB_0 = cross(normal_100, _S2202);
        }
    }
    surface_25.iridescence_1 = 0.0f;
    surface_25.iridescenceFresnel_0 = _S2189;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {
        float4 _S2203 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;
        surface_25.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S2182 & 8388608U) != 0U)
        {
            surface_25.iridescence_1 = surface_25.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, v_10.texCoord01_0).x;
        }
        float _S2204 = _S2203.w;
        if((_S2182 & 16777216U) != 0U)
        {
            thickness_7 = lerp(_S2203.z, _S2204, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, v_10.texCoord01_0).x);
        }
        else
        {
            thickness_7 = _S2204;
        }
        surface_25.iridescenceFresnel_0 = IridescenceFresnel_0(outsideIor_2, _S2203.y, max(dot(normal_100, view_65), 9.9999997473787516e-05f), thickness_7, surface_25.f0_4);
    }
    surface_25.diffuseTransmission_1 = 0.0f;
    surface_25.diffuseTransmissionColor_0 = _S2189;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {
        float4 _S2205 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;
        surface_25.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S2182 & 67108864U) != 0U)
        {
            surface_25.diffuseTransmission_1 = surface_25.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, v_10.texCoord01_0).x;
        }
        surface_25.diffuseTransmissionColor_0 = _S2205.xyz;
        if((_S2182 & 134217728U) != 0U)
        {
            surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, v_10.texCoord01_0).xyz;
        }
    }
    float3 _S2206 = (float3)1.0f;
    if((surface_25.diffuseTransmission_1) > 0.0f)
    {
        float4 _S2207 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float thickness_8 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S2182 & 524288U) != 0U)
        {
            thickness_7 = thickness_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;
        }
        else
        {
            thickness_7 = thickness_8;
        }
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S2207.z, thickness_7 * input_0.modelScale_0);
    }
    else
    {
        unlitEmissive_0 = _S2206;
    }
    surface_25.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_25.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S2182 & 536870912U) != 0U)
        {
            surface_25.retroreflection_1 = surface_25.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, v_10.texCoord01_0).x;
        }
    }
    float3 value_7;
    bool _S2208 = DebugSurfaceValue_0(debugView_5, color_20.xyz, normal_100, geometryNormal_20, surface_25.roughness_11, metallic_8, occlusion_2, input_0.materialId_2, v_10.texCoord01_0.xy, value_7);
    if(_S2208)
    {
        return float4(value_7, color_20.w);
    }
    float3 scattered_1 = _S2189;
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
        float3 _S2209 = MultiscatterColor_0(input_0.materialId_2, v_10.texCoord01_0);
        if(scatterPass_0)
        {
            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, v_10.position_0);
            if(measured_0 >= 0.0f)
            {
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);
            }
            float3 _S2210 = ScatterLight_0(surface_25, view_65, v_10.position_0, _S2209, unlitEmissive_0);
            return float4(_S2210, float(input_0.materialId_2 + 1U));
        }
        bool _S2211 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);
        if(!_S2211)
        {
            float3 _S2212 = ScatterLight_0(surface_25, view_65, v_10.position_0, _S2209, unlitEmissive_0);
            scattered_1 = _S2212;
        }
        scattered_1 = scattered_1 * ((1.0f - metallic_8) * (1.0f - surface_25.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_25, view_65)));
        unlitEmissive_0 = _S2189;
    }
    else
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
    }
    float _S2213 = 1.0f - metallic_8;
    surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S2213 * (1.0f - transmission_2));
    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_25, view_65));
    if(debugView_5 == 11U)
    {
        return float4(emissive_3, color_20.w);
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
        return float4(oceanUp_0, color_20.w);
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
        bool _S2214 = FragmentHelper_0();
        unlit_0 = !_S2214;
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
            directions_1[rayIt_3] = _S2189;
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
            uint _S2215 = 2U + channel_1;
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
                bool _S2216 = TransmittedTraced_0(normal_100, view_65, v_10.position_0, surface_25.roughness_11, oceanUp_0[channel_1], transmissionThickness_0, viewId_8, channel_1, directions_1[_S2215]);
                _S2183 = _S2216;
            }
            else
            {
                _S2183 = false;
            }
            tracing_0[_S2215] = _S2183;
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
        surface_25.transmitted_0 = transmission_2 * _S2213 * color_20.xyz * light_60;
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
    return float4(oceanUp_0, color_20.w);
}

bool OceanBeamApart_0()
{
    return ((gPushConstants_0.upscale_0) & 16U) != 0U;
}

void OceanBeamStore_0(uint2 pixel_16, float3 value_8, float2 away_0)
{
    uint3 halves_1 = f32tof16(clamp(value_8, (float3)0.0f, (float3)65000.0f));
    uint2 _S2217 = uint2(round(saturate(away_0 * 0.5f + 0.5f) * 255.0f));
    gSetGlobalBuffers_gOceanBeam_0[pixel_16.y * gPushConstants_0.framebufferWidth_0 + pixel_16.x] = uint2((halves_1.x) | ((halves_1.y) << 16U), ((halves_1.z) | ((_S2217.x) << 16U)) | ((_S2217.y) << 24U));
    return;
}

float3 BackdropHorizon_0(int _S2218, float3 _S2219, float _S2220)
{
    if((gPushConstants_0.environmentBackdrop_0) == 0U)
    {
        return (float3)0.20000000298023224f;
    }
    float across_13 = length(_S2219.xz);
    float3 horizon_0;
    if(across_13 > 9.99999997475242708e-07f)
    {
        horizon_0 = float3(_S2219.x, 0.0f, _S2219.z) / across_13;
    }
    else
    {
        horizon_0 = float3(0.0f, 0.0f, -1.0f);
    }
    float3 d_19 = EnvironmentDirection_0(horizon_0);
    float3 glow_1;
    if((gSetModelInstances_gEnvironment_0[_S2218].skySunRadiance_0.w) > 0.0f)
    {
        glow_1 = SkyGlow_0(_S2218, d_19);
    }
    else
    {
        glow_1 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S2218].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S2218].samplerId_0], EnvironmentCoordinates_0(d_19), 0.0f).xyz;
    }
    float3 glow_2 = glow_1 * gPushConstants_0.environmentIntensity_0;
    float3 fogLight_7;
    float3 fogTransmittance_6;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), horizon_0, _S2220, 0.0f, 1.0f, fogLight_7, fogTransmittance_6);
    return glow_2 * fogTransmittance_6 + fogLight_7;
}

float3 GroundHorizonHaze_0(float3 color_21, float3 position_114, uint viewId_9)
{
    uint frameIndex_23 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S2221 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S2222;
    if((_S2221[int(0)].enabled_2) == 0U)
    {
        _S2222 = true;
    }
    else
    {
        _S2222 = (_S2221[int(0)].fog_0.x) <= 0.0f;
    }
    if(_S2222)
    {
        return color_21;
    }
    float3 eye_2 = gSetView_gViewData_0[frameIndex_23][viewId_9].eyePosition_0.xyz;
    float3 ray_8 = position_114 - eye_2;
    float distance_16 = length(ray_8);
    if(distance_16 <= 0.0f)
    {
        _S2222 = true;
    }
    else
    {
        _S2222 = (ray_8.y) >= 0.0f;
    }
    if(_S2222)
    {
        return color_21;
    }
    float _S2223 = eye_2.y;
    return lerp(color_21, BackdropHorizon_0(int(0), ray_8, _S2223), (float3)(1.0f - exp(- FogDepthToSky_1(frameIndex_23, int(0), AerialPerspectiveAltitude_0(frameIndex_23, int(0), _S2223), 1.0f) / max(- ray_8.y / distance_16, 9.9999997473787516e-05f))));
}

float4 MainColor_0(VertexOutput_0 input_1, bool isFrontFace_1, uint2 pixel_17, uint viewId_10)
{
    gShadingViewId_0 = viewId_10;
    gFragmentPixel_0 = pixel_17;
    gFragmentShadowMask_0 = ((gPushConstants_0.prepassImages_0) & 1U) != 0U;
    gFragmentGiNear_0 = ((gPushConstants_0.prepassImages_0) & 2U) != 0U;
    gFragmentGiSides_0 = ((gPushConstants_0.prepassImages_0) & 8U) != 0U;
    gFragmentEmitters_0 = ((gPushConstants_0.prepassImages_0) & 4U) != 0U;
    uint debugView_6 = DebugView_0();
    bool _S2224;
    if(debugView_6 == 31U)
    {
        _S2224 = true;
    }
    else
    {
        _S2224 = debugView_6 == 32U;
    }
    if(_S2224)
    {
        _S2224 = true;
    }
    else
    {
        _S2224 = debugView_6 == 33U;
    }
    if(_S2224)
    {
        ShadowTraceData_0 _S2225 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
        if(!gFragmentShadowMask_0)
        {
            _S2224 = true;
        }
        else
        {
            _S2224 = (_S2225.lights_0.x) == 4294967295U;
        }
        if(_S2224)
        {
            return float4(1.0f, 0.0f, 1.0f, 1.0f);
        }
        return float4(pow((float3)gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0))).x, (float3)2.2000000476837158f), 1.0f);
    }
    if(!MaterialOcean_0(input_1.materialId_2))
    {
        LightWaterAt_0(input_1.vertex_0.position_0);
    }
    float4 _S2226 = ShadeFragment_0(input_1, isFrontFace_1, false);
    float4 color_22 = _S2226;
    if(OceanBeamApart_0())
    {
        color_22.xyz = max(color_22.xyz - gShadingFocused_0, (float3)0.0f);
        OceanBeamStore_0(pixel_17, gShadingBeam_0, gShadingAway_0);
    }
    if((gSetMaterial_gMaterialData_0[input_1.materialId_2].checker_0) != 0.0f)
    {
        _S2224 = debugView_6 == 0U;
    }
    else
    {
        _S2224 = false;
    }
    if(_S2224)
    {
        color_22.xyz = GroundHorizonHaze_0(color_22.xyz, input_1.vertex_0.position_0, viewId_10);
    }
    return float4(min(color_22.xyz, (float3)65000.0f), 1.0f);
}

float TransmissiveMotionReactivity_0(VertexOutput_0 input_2)
{
    StructuredBuffer<ViewData_0 > _S2227 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S2228 = gPushConstants_0.viewId_0;
    float4 current_2 = mul(_S2227[_S2228].viewProjection_1, float4(input_2.vertex_0.position_0, 1.0f));
    float4 previous_4 = mul(_S2227[_S2228].viewProjection_1, float4(input_2.previousPosition_0, 1.0f));
    float _S2229 = current_2.w;
    bool _S2230;
    if(_S2229 <= 0.0f)
    {
        _S2230 = true;
    }
    else
    {
        _S2230 = (previous_4.w) <= 0.0f;
    }
    if(_S2230)
    {
        return 0.0f;
    }
    return saturate(length((previous_4.xy / previous_4.w - current_2.xy / _S2229) * 0.5f * _S2227[_S2228].viewport_0.zw));
}

struct FragmentOutput_0
{
    float4 color_23 : SV_Target;
    float4 glass_6 : SV_Target1;
};

[shader("pixel")][earlydepthstencil]
FragmentOutput_0 FragmentTransparent(VertexOutput_0 input_3, bool isFrontFace_2 : SV_IsFrontFace)
{
    FragmentOutput_0 output_0;
    float4 _S2231 = MainColor_0(input_3, isFrontFace_2, uint2(input_3.hPos_0.xy), gPushConstants_0.viewId_0);
    output_0.color_23 = _S2231;
    if(gShadingTransmissive_0)
    {
        output_0.color_23[int(3)] = output_0.color_23[int(3)] + TransmissiveMotionReactivity_0(input_3);
    }
    output_0.glass_6 = gFragmentGlass_0;
    return output_0;
}

