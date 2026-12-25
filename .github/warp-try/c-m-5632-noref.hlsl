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

RWStructuredBuffer<GiVoxel_0 > gSetModelInstances_gGiStaticVoxels_0 : register(u24, space7);

RWStructuredBuffer<uint > gSetModelInstances_gGiFlags_0 : register(u25, space7);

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

GiClipView_0 GiClipViewAt_0(uint clip_2)
{
    GiClipView_0 view_0;
    view_0.volumeOrigin_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].volumeOrigin_0;
    view_0.volumeSize_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].volumeSize_0;
    view_0.volumeImage_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].volumeImage_0;
    view_0.volumeImageX_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].volumeImageX_0;
    view_0.voxelFirst_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].voxelFirst_0;
    view_0.flagFirst_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].flagFirst_0;
    view_0.frameStamp_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].frameStamp_0;
    view_0.clip_1 = clip_2;
    view_0.clipCount_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].clipCount_0;
    view_0.level_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].level_0;
    view_0.probeSpacing_0 = float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].probeSize_0.w);
    view_0.fadeCenter_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].fadeCenter_0;
    view_0.fadeExtent_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clip_2].fadeExtent_0;
    return view_0;
}

bool Skipped_0(uint group_0)
{
    return (5632U & group_0) != 0U;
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

GiData_0 GiClip_0(uint clip_3)
{
    return gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0].Load(clip_3);
}

uint4 BvhRayQueryGeometry_0(uint customIndex_0, uint geometry_0)
{
    return asuint(gSetGlobalBuffers_gBvhTriangles_0.Load(customIndex_0 + geometry_0));
}

float2 ViewTexCoord_0(TextureView_0 view_1, float4 texCoord01_1)
{
    float2 _S4;
    if((view_1.texCoordSet_0) == 0U)
    {
        _S4 = texCoord01_1.xy;
    }
    else
    {
        _S4 = texCoord01_1.zw;
    }
    float3 uv1_0 = float3(_S4, 1.0f);
    return float2(dot(view_1.uTransform_0.xyz, uv1_0), dot(view_1.vTransform_0.xyz, uv1_0));
}

float4 SampleViewLevel_0(TextureView_0 view_2, float2 uv_0, float level_2)
{
    uint _S5 = view_2.textureId_1;
    return gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(_S5)].SampleLevel(gSetGlobalSamplers_gSamplers_0[NonUniformResourceIndex(view_2.samplerId_1)], uv_0, level_2);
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
        TextureView_0 view_3 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S6].baseColorView_0);
        float4 _S10 = SampleViewLevel_0(view_3, ViewTexCoord_0(view_3, texCoord01_2), 1.0f);
        if((_S10.w) < (gSetMaterial_gMaterialData_0[_S6].alphaCutoff_0))
        {
            return false;
        }
    }
    if((_S9 & 2U) != 0U)
    {
        TextureView_0 view_4 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S6].alphaView_0);
        float4 _S11 = SampleViewLevel_0(view_4, ViewTexCoord_0(view_4, texCoord01_2), 1.0f);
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

bool GiHitVoxel_0(GiClipView_0 clip_4, float3 coordinate_0, float3 normal_4, float3 from_1, out uint index_2, out float4 radiance_0, out GiVoxel_0 voxel_4, out bool last_0)
{
    bool _S42 = !Skipped_0(64U);
    uint3 _S43 = clip_4.volumeSize_1.xyz;
    index_2 = 0U;
    radiance_0 = (float4)0.0f;
    voxel_4.albedo_0 = 0U;
    voxel_4.normal_0 = 0U;
    voxel_4.emissionRG_0 = 0U;
    voxel_4.emissionB_0 = 0U;
    last_0 = false;
    bool _S44;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {
        _S44 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) != 0U;
    }
    else
    {
        _S44 = false;
    }
    float3 _S45 = clip_4.volumeOrigin_1.xyz + (coordinate_0 + normal_4 * 0.10000000149011612f) * clip_4.volumeOrigin_1.w;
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
        int3 _S46;
        bool beside_0 = candidateIt_0 >= 3U;
        if(!beside_0)
        {
            float  kOffsets_0[int(3)] = { 0.5f, 0.0f, 1.0f };
            _S46 = int3(floor(coordinate_0 + normal_4 * kOffsets_0[candidateIt_0]));
        }
        else
        {
            break;
        }
        if(!GiInside_0(_S46, _S43))
        {
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        uint candidate_0 = clip_4.voxelFirst_1 + GiVoxelIndex_0(uint3(_S46), _S43);
        float4 found_0 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[candidate_0]);
        float _S47 = found_0.w;
        if(_S47 <= 0.0f)
        {
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        GiVoxel_0 met_0 = gSetModelInstances_gGiVoxels_0[candidate_0];
        bool drawn_0 = ((gSetModelInstances_gGiVoxels_0[candidate_0].normal_0) & 2147483648U) != 0U;
        float3 facing_0 = GiVoxelNormal_0(gSetModelInstances_gGiVoxels_0[candidate_0].normal_0);
        bool same_0 = (dot(normal_4, facing_0)) >= 0.5f;
        bool _S48;
        if(_S42)
        {
            _S48 = _S44;
        }
        else
        {
            _S48 = false;
        }
        bool apart_0;
        if(_S48)
        {
            apart_0 = GiRadianceApart_0(_S47);
        }
        else
        {
            apart_0 = false;
        }
        bool _S49;
        if(apart_0)
        {
            bool _S50 = GiApexSees_0(clip_4, candidate_0, met_0, _S46, _S45);
            _S49 = !_S50;
        }
        else
        {
            _S49 = false;
        }
        bool behind_0;
        if(_S49)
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
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        bool _S51;
        if(_S47 < 0.75f)
        {
            _S51 = true;
        }
        else
        {
            if(!drawn_0)
            {
                _S51 = !same_0;
            }
            else
            {
                _S51 = false;
            }
        }
        uint refused_1;
        if(_S51)
        {
            if(refused_0 == 4294967295U)
            {
                refused_1 = candidate_0;
            }
            else
            {
                refused_1 = refused_0;
            }
            refused_0 = refused_1;
            candidateIt_0 = candidateIt_0 + 1U;
            continue;
        }
        bool _S52;
        if(beside_0)
        {
            if(drawn_0)
            {
                _S52 = same_0;
            }
            else
            {
                _S52 = false;
            }
            bool _S53;
            if(_S52)
            {
                _S53 = (abs(dot(coordinate_0 - (float3(_S46) + 0.5f), facing_0) - GiVoxelPlane_0(met_0.normal_0))) < 0.25f;
            }
            else
            {
                _S53 = false;
            }
            _S52 = !_S53;
        }
        else
        {
            _S52 = false;
        }
        if(_S52)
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

bool GiHitVoxelFrom_0(uint first_0, uint clipCount_2, float3 position_1, float3 normal_5, float3 from_2, out uint index_3, out float4 radiance_1, out GiVoxel_0 voxel_5, out uint clipIndex_0)
{
    uint _S54;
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
        uint _S55 = clipIt_0 + 1U;
        _S54 = _S55;
        if(_S55 < clipCount_2)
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
        clipIt_0 = _S55;
    }
    uint _S56 = min(_S54, clipCount_2);
    bool any_0 = false;
    for(;;)
    {
        if(clipIt_0 < _S56)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_5 = GiClipViewAt_0(clipIt_0);
        float3 _S57 = clip_5.volumeOrigin_1.xyz;
        float _S58 = clip_5.volumeOrigin_1.w;
        uint foundIndex_0;
        float4 foundRadiance_0;
        GiVoxel_0 foundVoxel_0;
        bool last_1;
        bool _S59 = GiHitVoxel_0(clip_5, (position_1 - _S57) / _S58, normal_5, (from_2 - _S57) / _S58, foundIndex_0, foundRadiance_0, foundVoxel_0, last_1);
        if(!_S59)
        {
            clipIt_0 = clipIt_0 + 1U;
            continue;
        }
        if((dot(GiVoxelNormal_0(foundVoxel_0.normal_0), normal_5)) < 0.0f)
        {
            clipIt_0 = clipIt_0 + 1U;
            continue;
        }
        bool _S60;
        if(any_0)
        {
            _S60 = last_1;
        }
        else
        {
            _S60 = false;
        }
        if(_S60)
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
    uint _S61 = kept_0.x;
    return float3(float(_S61 & 511U), float((_S61 >> int(9)) & 511U), float((_S61 >> int(18)) & 511U)) * (exp2((float(int(_S61 >> int(27)) - int(15) - int(9)))));
}

float3 GiKeptToward_0(uint2 kept_1)
{
    uint _S62 = kept_1.y;
    return float3(float(_S62 & 255U), float((_S62 >> int(8)) & 255U), float((_S62 >> int(16)) & 255U)) / 255.0f * 2.0f - 1.0f;
}

float3 GiKeptIrradiance_0(uint2 kept_2, float3 normal_6)
{
    return GiKeptLight_0(kept_2) * max(dot(normal_6, GiKeptToward_0(kept_2)), 0.0f);
}

float GiAheadLead_0(uint word_0)
{
    return (f16tof32((word_0 & 65535U)));
}

float AerialPerspectiveAltitude_0(uint _S63, int _S64, float _S65)
{
    return 0.00050000002374872565f + max(_S65 - gSetModelInstances_gAerialPerspectiveData_0[_S63][_S64].groundHeight_0, 0.0f) * gSetModelInstances_gAerialPerspectiveData_0[_S63][_S64].metersPerUnit_1 * 0.0010000000474974513f;
}

struct FogMedium_0
{
    float4 fog_1;
    float4 fogBanks_1;
    float4 fogBankPlace_1;
};

FogMedium_0 FogMediumOf_0(uint _S66, int _S67)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S68 = gSetModelInstances_gAerialPerspectiveData_0[_S66];
    FogMedium_0 medium_0;
    medium_0.fog_1 = _S68[_S67].fog_0;
    medium_0.fogBanks_1 = _S68[_S67].fogBanks_0;
    medium_0.fogBankPlace_1 = _S68[_S67].fogBankPlace_0;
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

float FogDepthToSky_1(uint _S69, int _S70, float _S71, float _S72)
{
    return FogDepthToSky_0(FogMediumOf_0(_S69, _S70), _S71, _S72);
}

float FogLayerDepthAlong_0(float extinction_1, float height_1, float from_3, float to_0, float length_0)
{
    float _S73 = max(from_3, 0.0f);
    float _S74 = max(to_0, 0.0f);
    float a_1 = exp(- _S73 / height_1);
    float b_0 = exp(- _S74 / height_1);
    float _S75 = _S74 - _S73;
    float mean_0;
    if((abs(_S75)) > (0.0010000000474974513f * height_1))
    {
        mean_0 = (a_1 - b_0) * height_1 / _S75;
    }
    else
    {
        mean_0 = 0.5f * (a_1 + b_0);
    }
    return extinction_1 * mean_0 * length_0;
}

float FogDepthAlong_0(FogMedium_0 medium_2, float from_4, float to_1, float length_1)
{
    float _S76 = medium_2.fogBankPlace_1.w;
    return FogLayerDepthAlong_0(medium_2.fog_1.x, medium_2.fog_1.y, from_4, to_1, length_1) + FogLayerDepthAlong_0(medium_2.fog_1.z, medium_2.fog_1.w, from_4 - _S76, to_1 - _S76, length_1);
}

float FogDepthAlong_1(uint _S77, int _S78, float _S79, float _S80, float _S81)
{
    return FogDepthAlong_0(FogMediumOf_0(_S77, _S78), _S79, _S80, _S81);
}

float LightFog_0(LightData_0 light_1, float3 position_2, float3 toLight_0)
{
    uint _S82 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S83 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S84;
    if((_S83[int(0)].enabled_2) == 0U)
    {
        _S84 = true;
    }
    else
    {
        _S84 = (_S83[int(0)].fog_0.x) <= 0.0f;
    }
    if(_S84)
    {
        return 1.0f;
    }
    float _S85 = AerialPerspectiveAltitude_0(_S82, int(0), position_2.y);
    if((light_1.type_0) == 0U)
    {
        return exp(- FogDepthToSky_1(_S82, int(0), _S85, toLight_0.y));
    }
    return exp(- FogDepthAlong_1(_S82, int(0), _S85, AerialPerspectiveAltitude_0(_S82, int(0), light_1.positionRange_0.y), distance(light_1.positionRange_0.xyz, position_2) * _S83[int(0)].metersPerUnit_1 * 0.0010000000474974513f));
}

float3 CloudShadowDirection_0(float3 toLight_1)
{
    return normalize(float3(toLight_1.x, max(toLight_1.y, 0.079999998211860657f), toLight_1.z));
}

float CloudShadowExtent_0(uint level_3)
{
    return 60.0f / pow(3.0f, float(3U - level_3));
}

float CloudShadowAt_0(uint _S86, int _S87, float3 _S88, float3 _S89)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S90 = gSetModelInstances_gAerialPerspectiveData_0[_S86];
    if(!((_S90[_S87].cloudShadow_0.x) > 0.0f))
    {
        return 1.0f;
    }
    float under_0 = _S90[_S87].clouds_0.y - AerialPerspectiveAltitude_0(_S86, _S87, _S88.y);
    if(!(under_0 > 0.0f))
    {
        return 1.0f;
    }
    float3 along_0 = CloudShadowDirection_0(_S89);
    float2 place_0 = _S88.xz * (_S90[_S87].metersPerUnit_1 * 0.0010000000474974513f) + along_0.xz * (under_0 / along_0.y) - _S90[_S87].cloudShadowPlace_0.xy;
    float2 fromEye_0 = abs(place_0 - _S90[_S87].cloudShadowMiddle_0.xy);
    float _S91 = max(fromEye_0.x, fromEye_0.y);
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
        float _S92 = half_0 * 0.89999997615814209f;
        if(_S91 < _S92)
        {
            uint _S93 = 120U + level_4;
            float shadow_0 = gSetGlobalTextures_gTextures_0[_S93].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / extent_0, 0.0f).x;
            float next_0 = smoothstep(half_0 * 0.69999998807907104f, _S92, _S91);
            float shadow_1;
            if(next_0 > 0.0f)
            {
                shadow_1 = lerp(shadow_0, gSetGlobalTextures_gTextures_0[_S93 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / (extent_0 * 3.0f), 0.0f).x, next_0);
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
    uint _S94 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S95 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S96;
    if(!((_S95[int(0)].cloudShadow_0.x) > 0.0f))
    {
        _S96 = true;
    }
    else
    {
        _S96 = (light_2.type_0) != 0U;
    }
    if(_S96)
    {
        _S96 = true;
    }
    else
    {
        _S96 = (dot(toLight_2, _S95[int(0)].sun_0.xyz)) < 0.99949997663497925f;
    }
    if(_S96)
    {
        return 1.0f;
    }
    return CloudShadowAt_0(_S94, int(0), position_3, toLight_2);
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
    float3 _S97 = fadeExtent_2.xyz;
    if(any((abs(relative_0)) > _S97))
    {
        return 0.0f;
    }
    float3 distances_0 = (select(direction_5 >= 0.0f, _S97, - _S97) - relative_0) / select((abs(direction_5)) > 9.99999993922529029e-09f, direction_5, (float3)9.99999993922529029e-09f);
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
        uint3 _S98 = clip_6.volumeSize_1.xyz;
        float3 _S99 = origin_5 + direction_6 * travelled_0;
        float _S100 = clip_6.volumeOrigin_1.w;
        float3 start_0 = (_S99 - clip_6.volumeOrigin_1.xyz) / _S100 + direction_6 * 0.0010000000474974513f;
        int3 _S101 = int3(floor(start_0));
        int3 voxel_7 = _S101;
        vector<bool,3> _S102 = direction_6 >= 0.0f;
        int3 _S103 = select(_S102, (int3)int(1), (int3)int(-1));
        float3 inverse_0 = 1.0f / max(abs(direction_6), (float3)9.99999993922529029e-09f);
        float3 next_1 = select(_S102, float3(_S101 + int(1)) - start_0, start_0 - float3(_S101)) * inverse_0;
        float _S104 = (distance_1 - travelled_0) / _S100;
        float _S105;
        if(box_0)
        {
            _S105 = GiFadeBoxExit_0(clip_6.fadeCenter_1, clip_6.fadeExtent_1, _S99, direction_6) / _S100;
        }
        else
        {
            _S105 = 1.00000001504746622e+30f;
        }
        bool _S106 = clipIt_1 > (gi_5.clip_0);
        float t_1 = 0.0f;
        bool first_1 = _S106;
        float passedT_0 = -1.0e+09f;
        uint passedNormal_0 = 0U;
        for(;;)
        {
            if(t_1 < _S104)
            {
            }
            else
            {
                left_0 = false;
                break;
            }
            if(!GiInside_0(voxel_7, _S98))
            {
                left_0 = true;
            }
            else
            {
                left_0 = t_1 > _S105;
            }
            if(left_0)
            {
                left_0 = true;
                break;
            }
            GiVoxel_0 found_1 = gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S98)];
            bool _S107;
            if(((gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S98)].albedo_0) >> int(24)) != 0U)
            {
                _S107 = !first_1;
            }
            else
            {
                _S107 = false;
            }
            if(_S107)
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
                    return travelled_0 + t_1 * _S100;
                }
                passedT_0 = t_1;
                passedNormal_0 = found_1.normal_0;
            }
            bool _S108;
            if((next_1.x) < (next_1.y))
            {
                _S108 = (next_1.x) < (next_1.z);
            }
            else
            {
                _S108 = false;
            }
            if(_S108)
            {
                float _S109 = next_1.x;
                next_1[int(0)] = next_1[int(0)] + inverse_0.x;
                voxel_7[int(0)] = voxel_7[int(0)] + _S103.x;
                t_1 = _S109;
            }
            else
            {
                float t_2;
                if((next_1.y) < (next_1.z))
                {
                    float _S110 = next_1.y;
                    next_1[int(1)] = next_1[int(1)] + inverse_0.y;
                    voxel_7[int(1)] = voxel_7[int(1)] + _S103.y;
                    t_2 = _S110;
                }
                else
                {
                    float _S111 = next_1.z;
                    next_1[int(2)] = next_1[int(2)] + inverse_0.z;
                    voxel_7[int(2)] = voxel_7[int(2)] + _S103.z;
                    t_2 = _S111;
                }
                t_1 = t_2;
            }
            first_1 = false;
        }
        if(!left_0)
        {
            return distance_1;
        }
        float travelled_1 = travelled_0 + t_1 * _S100;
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
    float _S112;
    if(GiTracesBvh_0(gi_7))
    {
        BvhHit_0 hit_3 = GiTraceTriangles_0(gi_7, origin_7, direction_8, distance_3, true, moving_3, true);
        bool _S113;
        if(BvhHitSomething_0(hit_3))
        {
            _S113 = true;
        }
        else
        {
            _S113 = hit_3.capped_0;
        }
        if(_S113)
        {
            _S112 = 0.0f;
        }
        else
        {
            _S112 = 1.0f;
        }
        return _S112;
    }
    if((GiOccluderDistance_0(gi_7, origin_7, direction_8, distance_3)) < distance_3)
    {
        _S112 = 0.0f;
    }
    else
    {
        _S112 = 1.0f;
    }
    return _S112;
}

float3 GiHitIrradiance_0(GiData_0 gi_8, float3 position_4, float3 normal_8, float random_0, float room_0)
{
    uint frameIndex_1 = gPushConstants_0.frameIndex_0;
    uint lastClip_0 = gi_8.clipCount_0 - 1U;
    float3 _S114 = (float3)0.0f;
    uint3 _S115 = uint3(clamp((position_4 - gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.xyz) / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.w * float3(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeSize_0.xyz)) * 16.0f, _S114, (float3)15.0f));
    uint2 range_0 = gSetModelInstances_gGiLightCells_0[gPushConstants_0.frameIndex_0].Load(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].lightCellFirst_0 + (_S115.z * 16U + _S115.y) * 16U + _S115.x);
    uint _S116 = range_0.x;
    float chosenWeight_0 = 0.0f;
    float3 chosen_0 = _S114;
    float3 chosenToLight_0 = _S114;
    float chosenDistance_0 = 0.0f;
    uint lightIt_0 = _S116;
    float total_0 = 0.0f;
    float _S117 = random_0;
    for(;;)
    {
        if(lightIt_0 < (_S116 + range_0.y))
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
            float _S118 = max(dot(offset_0, offset_0), 9.99999993922529029e-09f);
            float distance_5 = sqrt(_S118);
            float3 toLight_4 = offset_0 / distance_5;
            float attenuation_1 = 1.0f / _S118;
            float _S119 = light_3.positionRange_0.w;
            if(_S119 > 0.0f)
            {
                float ratio_0 = distance_5 / _S119;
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
        float _S120;
        float3 chosen_1;
        float3 chosenToLight_1;
        if(_S117 < share_0)
        {
            float _S121 = _S117 / share_0;
            chosenWeight_1 = weight_0;
            chosen_1 = unshadowed_0;
            chosenToLight_1 = toLight_3;
            chosenDistance_1 = distance_4;
            _S120 = _S121;
        }
        else
        {
            float _S122 = (_S117 - share_0) / max(1.0f - share_0, 9.99999997475242708e-07f);
            chosenWeight_1 = chosenWeight_0;
            chosen_1 = chosen_0;
            chosenToLight_1 = chosenToLight_0;
            chosenDistance_1 = chosenDistance_0;
            _S120 = _S122;
        }
        chosenWeight_0 = chosenWeight_1;
        chosen_0 = chosen_1;
        chosenToLight_0 = chosenToLight_1;
        chosenDistance_0 = chosenDistance_1;
        total_0 = total_1;
        _S117 = _S120;
        lightIt_0 = lightIt_0 + 1U;
    }
    if(chosenWeight_0 <= 0.0f)
    {
        return _S114;
    }
    float _S123 = min(gi_8.cacheAnchorBias_0, max(0.5f * room_0, gi_8.cacheAnchorBias_0 / 32.0f));
    float3 _S124 = chosen_0 * (total_0 / chosenWeight_0);
    float _S125 = GiVisibility_0(gi_8, position_4 + normal_8 * _S123, chosenToLight_0, chosenDistance_0 - _S123, true);
    return _S124 * _S125;
}

bool EmittersLight_0()
{
    bool _S126;
    if(!Skipped_0(16U))
    {
        _S126 = (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).count_0) > 0U;
    }
    else
    {
        _S126 = false;
    }
    return _S126;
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
    uint _S127 = (hit_4.flags_3) >> 8U;
    float3 emission_0 = gSetMaterial_gMaterialData_0[_S127].emissive_0.xyz;
    bool _S128;
    if(any(emission_0 > 0.0f))
    {
        _S128 = ((gSetMaterial_gMaterialData_0[_S127].flags_0) & 8U) != 0U;
    }
    else
    {
        _S128 = false;
    }
    float3 emission_1;
    if(_S128)
    {
        float _S129 = hit_4.barycentrics_0.x;
        float _S130 = hit_4.barycentrics_0.y;
        TextureView_0 view_6 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S127].emissiveView_0);
        float4 _S131 = SampleViewLevel_0(view_6, ViewTexCoord_0(view_6, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0)).texCoord01_0 * (1.0f - _S129 - _S130) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 1U)).texCoord01_0 * _S129 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 2U)).texCoord01_0 * _S130), 1.0f);
        emission_1 = emission_0 * EmissiveTexel_0(_S131.xyz);
    }
    else
    {
        emission_1 = emission_0;
    }
    return emission_1;
}

float3 GiDiffuseColor_0(uint _S132, float3 _S133, float4 _S134)
{
    uint _S135 = gSetMaterial_gMaterialData_0[_S132].flags_0;
    bool _S136;
    if(((gSetMaterial_gMaterialData_0[_S132].flags_0) & 1073741824U) == 0U)
    {
        _S136 = true;
    }
    else
    {
        _S136 = (_S135 & 33554432U) == 0U;
    }
    if(_S136)
    {
        return _S133;
    }
    float share_1 = gSetMaterial_gMaterialData_0[_S132].diffuseTransmission_0.w;
    float share_2;
    if((_S135 & 67108864U) != 0U)
    {
        TextureView_0 view_7 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S132].diffuseTransmissionView_0);
        float4 _S137 = SampleViewLevel_0(view_7, ViewTexCoord_0(view_7, _S134), 6.0f);
        share_2 = share_1 * _S137.x;
    }
    else
    {
        share_2 = share_1;
    }
    float3 multiscatter_0 = gSetMaterial_gMaterialData_0[_S132].multiscatterColor_0.xyz;
    float3 multiscatter_1;
    if((_S135 & 2147483648U) != 0U)
    {
        TextureView_0 view_8 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S132].multiscatterColorView_0);
        float4 _S138 = SampleViewLevel_0(view_8, ViewTexCoord_0(view_8, _S134), 6.0f);
        multiscatter_1 = multiscatter_0 * _S138.xyz;
    }
    else
    {
        multiscatter_1 = multiscatter_0;
    }
    return lerp(_S133, multiscatter_1, (float3)saturate(share_2));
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

float3 GiReflectance_0(uint _S139, float3 _S140, float _S141, float _S142)
{
    float3 f0_2;
    float3 diffuse_0;
    float f90_1;
    float _S143;
    if(((gSetMaterial_gMaterialData_0[_S139].flags_0) & 512U) != 0U)
    {
        float _S144 = 1.0f - saturate(_S142);
        f0_2 = gSetMaterial_gMaterialData_0[_S139].specularColor_0.xyz;
        f90_1 = 1.0f;
        _S143 = _S144;
        diffuse_0 = _S140;
    }
    else
    {
        float _S145 = gSetMaterial_gMaterialData_0[_S139].specularColor_0.w;
        float reflectance_0 = (_S145 - 1.0f) / (_S145 + 1.0f);
        float _S146 = lerp(gSetMaterial_gMaterialData_0[_S139].specular_0, 1.0f, _S141);
        float3 _S147 = _S140 * (1.0f - _S141);
        f0_2 = lerp(min(reflectance_0 * reflectance_0 * gSetMaterial_gMaterialData_0[_S139].specularColor_0.xyz, (float3)1.0f) * gSetMaterial_gMaterialData_0[_S139].specular_0, _S140, (float3)_S141);
        f90_1 = _S146;
        _S143 = _S142;
        diffuse_0 = _S147;
    }
    float3 specularMean_0 = 0.36392000317573547f * EnvironmentBrdf_0(f0_2, f90_1, _S143, 0.35504999756813049f) + 0.63608002662658691f * EnvironmentBrdf_0(f0_2, f90_1, _S143, 0.84495002031326294f);
    return saturate(diffuse_0 * (1.0f - specularMean_0) + specularMean_0);
}

float3 GiHitAlbedo_0(BvhHit_0 hit_5)
{
    uint _S148 = (hit_5.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S149 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S150 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S151 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 2U));
    float _S152 = hit_5.barycentrics_0.x;
    float _S153 = hit_5.barycentrics_0.y;
    float _S154 = 1.0f - _S152 - _S153;
    float3 color_3 = (_S149.color_1.xyz * _S154 + _S150.color_1.xyz * _S152 + _S151.color_1.xyz * _S153) * gSetMaterial_gMaterialData_0[_S148].color_0.xyz;
    float metallic_1 = gSetMaterial_gMaterialData_0[_S148].metallic_0;
    float roughness_4 = gSetMaterial_gMaterialData_0[_S148].roughness_0;
    float4 texCoord01_3 = _S149.texCoord01_0 * _S154 + _S150.texCoord01_0 * _S152 + _S151.texCoord01_0 * _S153;
    uint _S155 = gSetMaterial_gMaterialData_0[_S148].flags_0;
    float3 color_4;
    float metallic_2;
    float roughness_5;
    if(((gSetMaterial_gMaterialData_0[_S148].flags_0) & 33U) != 0U)
    {
        if((_S155 & 1U) != 0U)
        {
            TextureView_0 view_9 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S148].baseColorView_0);
            float4 _S156 = SampleViewLevel_0(view_9, ViewTexCoord_0(view_9, texCoord01_3), 6.0f);
            color_4 = color_3 * _S156.xyz;
        }
        else
        {
            color_4 = color_3;
        }
        if((_S155 & 32U) != 0U)
        {
            TextureView_0 view_10 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S148].metallicRoughnessView_0);
            float4 _S157 = SampleViewLevel_0(view_10, ViewTexCoord_0(view_10, texCoord01_3), 6.0f);
            float2 metallicRoughness_0 = _S157.yx;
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
    float3 _S158 = GiDiffuseColor_0(_S148, color_4, texCoord01_3);
    return GiReflectance_0(_S148, _S158, metallic_2, roughness_5);
}

float3 GiHitShare_0(BvhHit_0 hit_6, float3 voxelAlbedo_0)
{
    float3 _S159 = GiHitAlbedo_0(hit_6);
    return min(_S159 / max(voxelAlbedo_0, (float3)0.0039215688593685627f), (float3)1.0f);
}

float3 GiHitLitAt_0(GiData_0 walk_0, float3 position_5, float3 lightAt_0, BvhHit_0 hit_7, float3 from_5, float random_1, out float3 emission_2, bool lead_0, bool lit_0, bool bounce_1)
{
    float3 _S160 = (float3)0.0f;
    emission_2 = _S160;
    uint index_4;
    float4 radiance_2;
    GiVoxel_0 voxel_8;
    uint clipIndex_1;
    bool _S161 = GiHitVoxelFrom_0(walk_0.clip_0, walk_0.clipCount_0, position_5, hit_7.normal_2, from_5, index_4, radiance_2, voxel_8, clipIndex_1);
    if(!_S161)
    {
        return float3(-1.0f, -1.0f, -1.0f);
    }
    float3 voxelEmission_0 = float3(GiUnpackHalf2_0(voxel_8.emissionRG_0), GiUnpackHalf2_0(voxel_8.emissionB_0).x);
    float3 voxelAlbedo_1 = GiUnpackRgba8_0(voxel_8.albedo_0).xyz;
    float3 _S162 = max(radiance_2.xyz - voxelEmission_0, _S160);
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
        float3 _S163 = max(GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_4]).xyz - voxelEmission_0, _S160);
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
        float _S164 = max(dot(from_5 - lightAt_0, hit_7.normal_2), 0.0f);
        float3 _S165 = GiKeptIrradiance_0(keptLight_0, hit_7.normal_2);
        if(bounce_1)
        {
            reflected_0 = max(_S162 - _S163 - emitters_0, _S160) + voxelAlbedo_1 * ahead_0;
        }
        else
        {
            reflected_0 = _S160;
        }
        float3 _S166 = GiHitIrradiance_0(walk_0, lightAt_0, hit_7.normal_2, random_1, _S164);
        reflected_0 = reflected_0 + albedo_1 * (_S166 + _S165);
    }
    else
    {
        if(!bounce_1)
        {
            reflected_0 = _S160;
        }
        else
        {
            reflected_0 = _S162;
        }
    }
    float3 _S167 = GiHitEmission_0(hit_7);
    emission_2 = _S167;
    float3 _S168 = GiHitShare_0(hit_7, voxelAlbedo_1);
    return reflected_0 * _S168 + _S167;
}

struct GiScreen_0
{
    bool valid_0;
    ViewData_0 view_11;
    int2 pixel_0;
    float3 position_6;
    float3 normal_9;
    float metersPerPixel_0;
    uint turn_0;
    float3 around_0;
};

bool GiNearFarApart_0(GiData_0 gi_9)
{
    bool _S169;
    if(((gi_9.nearGather_0) & 4U) != 0U)
    {
        _S169 = (gi_9.nearReach_0) > 0.0f;
    }
    else
    {
        _S169 = false;
    }
    return _S169;
}

bool GiHitKnown_0(float3 radiance_3)
{
    return (radiance_3.x) >= 0.0f;
}

struct ShadowSurface_0
{
    float3 position_7;
    float3 normal_10;
    bool fromBehind_0;
    float metersPerPixel_1;
};

float3 ShadowPosition_0(ViewData_0 view_12, float2 pixel_1, float depth_0)
{
    float4 position_8 = mul(view_12.inverseViewProjection_1, float4((pixel_1 + 0.5f - view_12.viewport_0.xy) / view_12.viewport_0.zw * 2.0f - 1.0f, depth_0, 1.0f));
    return position_8.xyz / position_8.w;
}

bool ShadowSurfaceAt_0(int2 pixel_2, ViewData_0 view_13, out ShadowSurface_0 surface_1)
{
    float3 _S170 = (float3)0.0f;
    surface_1.position_7 = _S170;
    surface_1.normal_10 = _S170;
    surface_1.fromBehind_0 = false;
    surface_1.metersPerPixel_1 = 0.0f;
    int3 _S171 = int3(pixel_2, int(0));
    float depth_1 = gSetGlobalTextures_gTextures_0[4U].Load(_S171).x;
    if(depth_1 <= 0.0f)
    {
        return false;
    }
    float4 normal_11 = gSetGlobalTextures_gTextures_0[18U].Load(_S171);
    float2 _S172 = float2(pixel_2);
    float3 _S173 = ShadowPosition_0(view_13, _S172, depth_1);
    surface_1.position_7 = _S173;
    surface_1.normal_10 = normalize(normal_11.xyz * 2.0f - 1.0f);
    surface_1.fromBehind_0 = (normal_11.w) > 0.5f;
    surface_1.metersPerPixel_1 = max(distance(_S173, ShadowPosition_0(view_13, _S172 + float2(1.0f, 0.0f), depth_1)), 9.99999997475242708e-07f);
    return true;
}

float3 GiScreenLast_0(GiScreen_0 screen_0, int2 pixel_3)
{
    float2 _S174 = screen_0.view_11.viewport_0.xy;
    return gSetGlobalTextures_gTextures_0[1U].Load(int3(int2(clamp(float2(pixel_3) + gSetGlobalTextures_gTextures_0[52U].Load(int3(pixel_3, int(0))).xy, _S174, _S174 + screen_0.view_11.viewport_0.zw - 1.0f)), int(0))).xyz;
}

bool GiScreenAt_0(GiScreen_0 screen_1, float3 point_2, float3 facing_1, out float3 light_4)
{
    light_4 = (float3)0.0f;
    if(!screen_1.valid_0)
    {
        return false;
    }
    float4 clip_7 = mul(screen_1.view_11.viewProjection_1, float4(point_2, 1.0f));
    float _S175 = clip_7.w;
    if(_S175 <= 0.0f)
    {
        return false;
    }
    float2 ndc_0 = clip_7.xy / _S175;
    if(any((abs(ndc_0)) >= 1.0f))
    {
        return false;
    }
    int2 _S176 = int2(screen_1.view_11.viewport_0.xy + (ndc_0 * 0.5f + 0.5f) * screen_1.view_11.viewport_0.zw);
    ShadowSurface_0 there_0;
    bool _S177 = ShadowSurfaceAt_0(_S176, screen_1.view_11, there_0);
    if(!_S177)
    {
        return false;
    }
    bool _S178;
    if((abs(dot(there_0.position_7 - point_2, facing_1))) > (3.0f * there_0.metersPerPixel_1))
    {
        _S178 = true;
    }
    else
    {
        _S178 = (dot(there_0.normal_10, facing_1)) < 0.5f;
    }
    if(_S178)
    {
        return false;
    }
    light_4 = GiScreenLast_0(screen_1, _S176);
    return true;
}

bool GiScreenAround_0(GiScreen_0 screen_2, float reach_0, out float3 light_5)
{
    light_5 = (float3)0.0f;
    if(!screen_2.valid_0)
    {
        return false;
    }
    float _S179 = clamp(1.7000000476837158f * reach_0 / screen_2.metersPerPixel_0, 1.0f, 256.0f);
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
        float _S180 = float(tapIt_0);
        float angle_0 = (_S180 + frac(float(screen_2.turn_0) * 0.6180340051651001f)) * 1.5707963705062866f;
        int2 pixel_4 = screen_2.pixel_0 + int2(round(float2(cos(angle_0), sin(angle_0)) * (_S179 * sqrt((_S180 + 0.5f) / 4.0f))));
        float2 _S181 = float2(pixel_4);
        float2 _S182 = screen_2.view_11.viewport_0.xy;
        bool _S183;
        if(any(_S181 < _S182))
        {
            _S183 = true;
        }
        else
        {
            _S183 = any(_S181 >= (_S182 + screen_2.view_11.viewport_0.zw));
        }
        if(_S183)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        ShadowSurface_0 there_1;
        bool _S184 = ShadowSurfaceAt_0(pixel_4, screen_2.view_11, there_1);
        if(!_S184)
        {
            tapIt_0 = tapIt_0 + 1U;
            continue;
        }
        bool _S185;
        if((abs(dot(there_1.position_7 - screen_2.position_6, screen_2.normal_9))) > (max(0.10000000149011612f * reach_0, 3.0f * screen_2.metersPerPixel_0)))
        {
            _S185 = true;
        }
        else
        {
            _S185 = (dot(there_1.normal_10, screen_2.normal_9)) < 0.80000001192092896f;
        }
        if(_S185)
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

bool GiScreenHit_0(GiScreen_0 screen_3, BvhHit_0 hit_8, float3 point_3, float3 albedo_2, float3 emission_3, out float3 radiance_4, out bool shown_0)
{
    float3 _S186 = (float3)0.0f;
    radiance_4 = _S186;
    shown_0 = false;
    float3 light_6;
    bool _S187 = GiScreenAt_0(screen_3, point_3, hit_8.normal_2, light_6);
    if(_S187)
    {
        radiance_4 = max(light_6 - emission_3, _S186);
        shown_0 = true;
        return true;
    }
    float faces_1 = saturate(- dot(hit_8.normal_2, screen_3.normal_9));
    float3 leaving_0;
    bool left_1;
    if(faces_1 > 0.0f)
    {
        bool _S188 = GiScreenAround_0(screen_3, hit_8.t_0, leaving_0);
        left_1 = _S188;
    }
    else
    {
        left_1 = false;
    }
    bool _S189;
    if(!left_1)
    {
        _S189 = (screen_3.around_0.x) < 0.0f;
    }
    else
    {
        _S189 = false;
    }
    if(_S189)
    {
        return false;
    }
    float3 _S190 = max(screen_3.around_0, _S186);
    float3 _S191;
    if(left_1)
    {
        _S191 = lerp(_S190, leaving_0, (float3)faces_1);
    }
    else
    {
        _S191 = _S190;
    }
    radiance_4 = albedo_2 * _S191;
    return true;
}

float3 OceanEnvironmentAt_0(uint _S192, int _S193, float _S194, float3 _S195)
{
    float scale_0 = gSetModelInstances_gOceanData_0[_S192][_S193].waterPure_0.w;
    float share_3 = saturate(max(_S194, 0.0f) / scale_0);
    uint _S196 = min(uint(23.0f * pow(share_3, 0.3333333432674408f)), 22U);
    float _S197 = float(_S196);
    float nearDepth_0 = scale_0 * pow(_S197 / 23.0f, 3.0f);
    float _S198 = float(_S196 + 1U);
    float u_0 = frac(atan2(_S195.z, _S195.x) / 6.2831854820251465f);
    float v_3 = clamp(acos(clamp(_S195.y, -1.0f, 1.0f)) / 3.1415927410125732f * 64.0f, 0.5f, 63.5f);
    float3 _S199 = (float3)9.99999968265522539e-21f;
    return exp(lerp(log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_0, (_S197 * 64.0f + v_3) / 1536.0f), 0.0f).xyz, _S199)), log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_0, (_S198 * 64.0f + v_3) / 1536.0f), 0.0f).xyz, _S199)), (float3)saturate((share_3 * scale_0 - nearDepth_0) / (scale_0 * pow(_S198 / 23.0f, 3.0f) - nearDepth_0))));
}

float FogLayerDepthToGround_0(float extinction_2, float height_2, float altitude_2, float fall_0)
{
    float _S200 = max(altitude_2, 9.99999997475242708e-07f);
    return extinction_2 * height_2 * (1.0f - exp(- _S200 / height_2)) / _S200 * (_S200 / max(fall_0, _S200 / sqrt(12720.0f * _S200)));
}

float FogDepthToGround_0(FogMedium_0 medium_3, float altitude_3, float fall_1)
{
    return FogLayerDepthToGround_0(medium_3.fog_1.x, medium_3.fog_1.y, altitude_3, fall_1) + FogLayerDepthToGround_0(medium_3.fog_1.z, medium_3.fog_1.w, altitude_3 - medium_3.fogBankPlace_1.w, fall_1);
}

float FogDepthToGround_1(uint _S201, int _S202, float _S203, float _S204)
{
    return FogDepthToGround_0(FogMediumOf_0(_S201, _S202), _S203, _S204);
}

float FogDepthAlongDirection_0(uint _S205, int _S206, float3 _S207, float _S208, out float _S209, out bool _S210)
{
    float _S211 = _S207.y;
    float fall_2 = - _S211;
    float _S212 = 6360.0f + _S208;
    float dip_0 = sqrt(_S208 * (12720.0f + _S208)) / _S212;
    _S209 = _S208;
    bool _S213 = fall_2 <= dip_0;
    _S210 = _S213;
    if(fall_2 <= 0.0f)
    {
        return FogDepthToSky_1(_S205, _S206, _S208, _S211);
    }
    if(_S213)
    {
        float _S214 = max(_S208 - _S212 * fall_2 * fall_2 / (1.0f + sqrt(1.0f - fall_2 * fall_2)), 0.0f);
        _S209 = _S214;
        return 2.0f * FogDepthToSky_1(_S205, _S206, _S214, 0.0f) - FogDepthToSky_1(_S205, _S206, _S208, fall_2);
    }
    return FogDepthToGround_1(_S205, _S206, _S208, fall_2);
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
    float _S215 = min(altitude0_0, altitude1_0);
    float _S216 = max(altitude0_0, altitude1_0);
    float _S217 = _S216 - _S215;
    float _S218;
    if(_S217 > (9.9999997473787516e-05f * scaleHeight_0))
    {
        _S218 = (exp(- _S215 / scaleHeight_0) - exp(- _S216 / scaleHeight_0)) * scaleHeight_0 / _S217;
    }
    else
    {
        _S218 = exp(-0.5f * (_S215 + _S216) / scaleHeight_0);
    }
    return _S218;
}

float SkyOzoneDensity_0(float altitude_4)
{
    return max(0.0f, 1.0f - abs(altitude_4 - 25.0f) / 15.0f);
}

SkyMedium_0 SkyMediumOf_0(float rayleighDensity_0, float mieDensity_0, float ozoneDensity_0)
{
    SkyMedium_0 medium_4;
    float3 _S219 = float3(0.0058019999414682388f, 0.013558000326156616f, 0.033100001513957977f) * rayleighDensity_0;
    medium_4.rayleigh_0 = _S219;
    float _S220 = 0.0039960001595318317f * mieDensity_0;
    medium_4.mie_0 = _S220;
    medium_4.scattering_0 = _S219 + _S220;
    medium_4.extinction_3 = _S219 + 0.0044399998150765896f * mieDensity_0 + float3(0.00065000000176951289f, 0.0018810000037774444f, 8.4999999671708792e-05f) * ozoneDensity_0;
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

float FogExtinction_1(uint _S221, int _S222, float _S223)
{
    return FogExtinction_0(FogMediumOf_0(_S221, _S222), _S223);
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
    float _S224 = clamp(least_0, 9.99999997475242708e-07f, 1.0f);
    float _S225 = - depth_2;
    float total_2 = min(sine_0, _S224) * exp(_S225 / _S224);
    float total_3;
    if(sine_0 > _S224)
    {
        total_3 = total_2 + (sine_0 * exp(_S225 / sine_0) - _S224 * exp(_S225 / _S224) - depth_2 * (FogExponentialIntegral_0(depth_2 / sine_0) - FogExponentialIntegral_0(depth_2 / _S224)));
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
    float _S226 = r_0 * r_0;
    float rho_0 = sqrt(max(_S226 - 4.04496e+07f, 0.0f));
    float least_1 = 6460.0f - r_0;
    return float2(SkySubUv_0(saturate((max(- r_0 * mu_0 + sqrt(max(_S226 * (mu_0 * mu_0 - 1.0f) + 4.17316e+07f, 0.0f)), 0.0f) - least_1) / max(rho_0 + h_0 - least_1, 9.99999997475242708e-07f)), 256.0f), SkySubUv_0(saturate(rho_0 / h_0), 64.0f));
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
    float _S227 = - b_1;
    float _S228 = _S227 - root_0;
    if(_S228 >= 0.0f)
    {
        return _S228;
    }
    float _S229 = _S227 + root_0;
    float _S230;
    if(_S229 >= 0.0f)
    {
        _S230 = _S229;
    }
    else
    {
        _S230 = -1.0f;
    }
    return _S230;
}

float SkySunVisible_0(float3 position_9, float3 sunDirection_0)
{
    float _S231;
    if((SkySphere_0(position_9, sunDirection_0, 6360.0f)) >= 0.0f)
    {
        _S231 = 0.0f;
    }
    else
    {
        _S231 = 1.0f;
    }
    return _S231;
}

float SkyCornetteShanksPhase_0(float cosine_0, float g_0)
{
    float _S232 = g_0 * g_0;
    return 0.11936620622873306f * (1.0f - _S232) / (2.0f + _S232) * (1.0f + cosine_0 * cosine_0) / pow(max(1.0f + _S232 - 2.0f * g_0 * cosine_0, 9.99999997475242708e-07f), 1.5f);
}

float3 FogSunToward_0(uint _S233, int _S234, float3 _S235, float _S236, float _S237)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S238 = gSetModelInstances_gAerialPerspectiveData_0[_S233];
    float4 _S239 = _S238[_S234].sun_0;
    float3 sun_1 = _S238[_S234].sun_0.xyz;
    float r_2 = 6360.0f + _S236;
    float3 _S240;
    if((_S238[_S234].skyLighting_0) != 0U)
    {
        _S240 = SkyTransmittance_0(gSetGlobalTextures_gTextures_0[84U], gSetGlobalSamplers_gSamplers_0[3U], r_2, sun_1.y) * SkySunVisible_0(float3(0.0f, r_2, 0.0f), sun_1);
    }
    else
    {
        _S240 = _S238[_S234].airColor_0.xyz;
    }
    return _S240 * exp(- FogDepthToSky_1(_S233, _S234, _S236, sun_1.y)) * (SkyCornetteShanksPhase_0(dot(_S235, sun_1), _S238[_S234].fogScattering_0.w) * _S239.w * _S237);
}

float3 EnvironmentMean_0(int _S241)
{
    float3 coefficient_0 = gSetModelInstances_gEnvironment_0[_S241].irradiance_0[int(0)].xyz;
    bool _S242;
    if(!Skipped_0(2048U))
    {
        _S242 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S242 = false;
    }
    float3 coefficient_1;
    if(_S242)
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
    float _S243 = d_0.x;
    float _S244 = d_0.z;
    return float3(c_0 * _S243 + s_0 * _S244, d_0.y, - s_0 * _S243 + c_0 * _S244);
}

float2 EnvironmentCoordinates_0(float3 d_1)
{
    return float2(0.5f + atan2(d_1.z, d_1.x) / 6.2831854820251465f, acos(clamp(d_1.y, -1.0f, 1.0f)) / 3.1415927410125732f);
}

bool SkySeaOn_0(int _S245)
{
    return any((gSetModelInstances_gEnvironment_0[_S245].skySea_0.xyz) > 0.0f);
}

float2 CloudEnvironmentUv_0(float3 d_2)
{
    float3 _S246 = d_2;
    _S246[int(1)] = max(d_2.y, 0.0f);
    float2 p_0 = _S246.xz / max(abs(_S246.x) + _S246.y + abs(_S246.z), 9.99999997475242708e-07f);
    float _S247 = p_0.x;
    float _S248 = p_0.y;
    return float2(_S247 + _S248, _S247 - _S248) * 0.5f + 0.5f;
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
            float _S249 = max(- direction_10.y, 0.0f);
            float4 mirrored_0 = gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(float3(direction_10.x, _S249, direction_10.z)), level_5);
            seen_1 = seen_1 + under_1 * float4(mirrored_0.xyz * SkySeaReflectance_0(_S249, gSetModelInstances_gEnvironment_0[int(0)].skySea_0.w), mirrored_0.w);
        }
        return seen_1;
    }
    return lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_10), level_5), (float4)saturate(1.0f + direction_10.y / max(roughness_7, 0.05000000074505806f)));
}

float FogSunLitShare_0(float3 radiance_5, float sunLit_0)
{
    return saturate(sunLit_0 / max(Luminance_0(radiance_5), 9.999999960041972e-13f));
}

float EnvironmentMeanSunLit_0(int _S250)
{
    return max(gSetModelInstances_gEnvironment_0[_S250].irradiance_0[int(0)].w * 0.28209498524665833f, 0.0f) * gPushConstants_0.environmentIntensity_0;
}

float3 FogAround_0(int _S251, float3 _S252, float _S253, out float3 _S254)
{
    float4 _S255;
    float3 _S256 = EnvironmentMean_0(_S251);
    for(;;)
    {
        float4 _S257 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S251].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S251].samplerId_0], EnvironmentCoordinates_0(EnvironmentDirection_0(_S252)), 0.20000000298023224f * (gSetModelInstances_gEnvironment_0[_S251].levelCount_0 - 1.0f)) * gPushConstants_0.environmentIntensity_0;
        if(Skipped_0(2048U))
        {
            _S255 = _S257;
            break;
        }
        if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
        {
            _S255 = _S257;
            break;
        }
        float4 clouds_1 = CloudEnvironmentAt_0(_S252, 0.60000002384185791f);
        float _S258 = clouds_1.w;
        _S255 = float4(_S257.xyz * _S258 + clouds_1.xyz, _S257.w * _S258);
        break;
    }
    float3 _S259 = _S255.xyz;
    float3 _S260 = _S253 * _S259;
    float3 _S261 = (1.0f - _S253) * _S256;
    _S254 = _S260 * FogSunLitShare_0(_S259, _S255.w) + _S261 * FogSunLitShare_0(_S256, EnvironmentMeanSunLit_0(_S251));
    return _S260 + _S261;
}

float3 FogAroundShaded_0(int _S262, float3 _S263, float _S264, float _S265)
{
    float3 ground_0;
    float3 _S266 = FogAround_0(_S262, _S263, _S264, ground_0);
    return _S266 - (1.0f - _S265) * ground_0;
}

float3 FogSourceToward_0(uint _S267, int _S268, float3 _S269, float _S270, float _S271)
{
    return FogSunToward_0(_S267, _S268, _S269, _S270, _S271) + FogAroundShaded_0(int(0), _S269, gSetModelInstances_gAerialPerspectiveData_0[_S267][_S268].fogForwardShare_0, _S271);
}

static uint gShadingViewId_0;

float SkySunViewCos_0(float3 direction_11, float3 sunDirection_1)
{
    float2 across_0 = direction_11.xz;
    float2 sunAcross_0 = sunDirection_1.xz;
    float lengths_0 = length(across_0) * length(sunAcross_0);
    float _S272;
    if(lengths_0 > 9.99999997475242708e-07f)
    {
        _S272 = dot(across_0, sunAcross_0) / lengths_0;
    }
    else
    {
        _S272 = 1.0f;
    }
    return _S272;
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
    float2 _S273 = SkyViewUvFrom_0(direction_12.y, SkySunViewCos_0(direction_12, sunDirection_2), r_4);
    float2 uv_1 = _S273;
    uv_1[int(1)] = (float(slab_0) + _S273.y) / float(slabCount_0);
    return views_0.SampleLevel(linear_1, uv_1, 0.0f).xyz;
}

float2 SkyViewUv_0(float viewZenithCos_1, float sunViewCos_1)
{
    return SkyViewUvFrom_0(viewZenithCos_1, sunViewCos_1, 6360.00048828125f);
}

float4 SkyViewSunLit_0(Texture2D<float4 > view_14, SamplerState linear_2, float3 direction_13, float3 sunDirection_3)
{
    return view_14.SampleLevel(linear_2, SkyViewUv_0(direction_13.y, SkySunViewCos_0(direction_13, sunDirection_3)), 0.0f);
}

float3 SkyViewRadiance_0(Texture2D<float4 > view_15, SamplerState linear_3, float3 direction_14, float3 sunDirection_4)
{
    return SkyViewSunLit_0(view_15, linear_3, direction_14, sunDirection_4).xyz;
}

float3 SkyGlowSeen_0(int _S274, float3 _S275)
{
    uint frameIndex_2 = gPushConstants_0.frameIndex_0;
    bool _S276;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {
        _S276 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S276 = false;
    }
    float3 color_5;
    if(_S276)
    {
        color_5 = SkyViewRadianceFrom_0(gSetGlobalTextures_gTextures_0[86U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S274].samplerId_0], _S275, gSetModelInstances_gEnvironment_0[_S274].skySun_0.xyz, 6360.0f + AerialPerspectiveAltitude_0(frameIndex_2, int(0), gSetView_gViewData_0[frameIndex_2][gShadingViewId_0].eyePosition_0.y), gShadingViewId_0, 4U);
    }
    else
    {
        color_5 = SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[51U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S274].samplerId_0], _S275, gSetModelInstances_gEnvironment_0[_S274].skySun_0.xyz);
    }
    float3 color_6 = color_5 + gSetModelInstances_gEnvironment_0[_S274].skyNight_0.z;
    if((gSetModelInstances_gEnvironment_0[_S274].skyMoonRadiance_0.w) > 0.0f)
    {
        color_5 = color_6 + SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[88U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S274].samplerId_0], _S275, gSetModelInstances_gEnvironment_0[_S274].skyMoon_0.xyz);
    }
    else
    {
        color_5 = color_6;
    }
    return color_5;
}

float3 SkySunIrradiance_0(int _S277)
{
    return gSetModelInstances_gEnvironment_0[_S277].skySunRadiance_0.xyz * (6.2831854820251465f * (1.0f - gSetModelInstances_gEnvironment_0[_S277].skySun_0.w));
}

float3 SkySeaWaterLight_0(float4 sea_0, float cosView_1, float3 sunIrradiance_0, float sunHeight_0)
{
    return (1.0f - SkySeaReflectance_0(cosView_1, sea_0.w)) * sea_0.xyz / 3.1415927410125732f * sunIrradiance_0 * saturate(sunHeight_0);
}

float3 SkySeaRadiance_0(float4 sea_1, float3 mirrored_1, float cosView_2, float3 sunIrradiance_1, float sunHeight_1)
{
    return SkySeaReflectance_0(cosView_2, sea_1.w) * mirrored_1 + SkySeaWaterLight_0(sea_1, cosView_2, sunIrradiance_1, sunHeight_1);
}

float3 SkyGlow_0(int _S278, float3 _S279)
{
    float cosView_3;
    if(SkySeaOn_0(_S278))
    {
        cosView_3 = - _S279.y;
    }
    else
    {
        cosView_3 = 0.0f;
    }
    uint frameIndex_3 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S280 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S281;
    if(cosView_3 > 0.0f)
    {
        _S281 = (_S280[int(0)].skyEyeView_0) != 0U;
    }
    else
    {
        _S281 = false;
    }
    if(_S281)
    {
        _S281 = gShadingViewId_0 < 4U;
    }
    else
    {
        _S281 = false;
    }
    if(_S281)
    {
        float _S282 = AerialPerspectiveAltitude_0(frameIndex_3, int(0), gSetView_gViewData_0[frameIndex_3][gShadingViewId_0].eyePosition_0.y);
        float r_5 = 6360.0f + _S282;
        float _S283 = _S279.y;
        float under_2 = r_5 * _S283 * r_5 * _S283 - _S282 * (12720.0f + _S282);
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
        float2 _S284 = _S279.xz;
        float across_1 = length(_S284);
        float2 level_6;
        if(across_1 > 9.99999997475242708e-07f)
        {
            level_6 = _S284 / across_1;
        }
        else
        {
            level_6 = float2(1.0f, 0.0f);
        }
        float _S285 = sqrt(1.0f - cosView_3 * cosView_3);
        seen_2 = float3(level_6.x * _S285, cosView_3, level_6.y * _S285);
    }
    else
    {
        seen_2 = _S279;
    }
    float3 _S286 = SkyGlowSeen_0(_S278, seen_2);
    float3 glow_0;
    if(sea_2)
    {
        glow_0 = SkySeaRadiance_0(gSetModelInstances_gEnvironment_0[_S278].skySea_0, _S286, cosView_3, SkySunIrradiance_0(_S278), gSetModelInstances_gEnvironment_0[_S278].skySun_0.y);
    }
    else
    {
        glow_0 = _S286;
    }
    return glow_0;
}

void FogToSky_0(uint _S287, int _S288, float3 _S289, float _S290, float _S291, float _S292, out float3 _S293, out float3 _S294)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S295 = gSetModelInstances_gAerialPerspectiveData_0[_S287];
    float3 _S296 = (float3)0.0f;
    _S293 = _S296;
    _S294 = (float3)1.0f;
    bool _S297;
    if((_S295[_S288].enabled_2) == 0U)
    {
        _S297 = true;
    }
    else
    {
        _S297 = (_S295[_S288].fog_0.x) <= 0.0f;
    }
    if(_S297)
    {
        return;
    }
    float _S298 = AerialPerspectiveAltitude_0(_S287, _S288, _S290);
    float _S299 = min(2.0f * _S291 * _S291, 1.0f);
    float3 airDepth_0;
    float through_0;
    float depth_3;
    if(_S299 < 0.0010000000474974513f)
    {
        float lowest_0;
        bool sky_0;
        float _S300 = FogDepthAlongDirection_0(_S287, _S288, _S289, _S298, lowest_0, sky_0);
        float _S301 = exp(- _S300);
        if(sky_0)
        {
            _S297 = (_S295[_S288].skyAir_0) != 0U;
        }
        else
        {
            _S297 = false;
        }
        if(_S297)
        {
            _S297 = _S300 > 9.99999997475242708e-07f;
        }
        else
        {
            _S297 = false;
        }
        if(_S297)
        {
            airDepth_0 = SkyMediumAlong_0(lowest_0, lowest_0, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x).extinction_3 * (_S300 / max(FogExtinction_1(_S287, _S288, lowest_0), 9.999999960041972e-13f));
        }
        else
        {
            airDepth_0 = _S296;
        }
        through_0 = _S301;
        depth_3 = _S300;
    }
    else
    {
        float _S302 = FogDepthToSky_1(_S287, _S288, _S298, 1.0f);
        float _S303 = FogDepthToGround_1(_S287, _S288, _S298, 1.0f);
        float upLeast_0 = _S302 / max(FogDepthToSky_1(_S287, _S288, _S298, 0.0f), 9.999999960041972e-13f);
        float downLeast_0 = _S303 / max(FogDepthToGround_1(_S287, _S288, _S298, 0.0f), 9.999999960041972e-13f);
        float _S304 = _S289.y;
        float _S305 = max(_S304 - _S299, -1.0f);
        float _S306 = min(_S304 + _S299, 1.0f);
        through_0 = saturate((FogThroughIntegral_0(_S302, upLeast_0, max(_S306, 0.0f)) - FogThroughIntegral_0(_S302, upLeast_0, max(_S305, 0.0f)) + FogThroughIntegral_0(_S303, downLeast_0, max(- _S305, 0.0f)) - FogThroughIntegral_0(_S303, downLeast_0, max(- _S306, 0.0f))) / max(_S306 - _S305, 9.99999997475242708e-07f));
        airDepth_0 = _S296;
        depth_3 = 0.0f;
    }
    float3 _S307 = _S295[_S288].fogScattering_0.xyz * FogSourceToward_0(_S287, _S288, _S289, _S298, _S292);
    _S293 = _S307 * (1.0f - through_0);
    _S294 = (float3)through_0;
    if(any(airDepth_0 > 0.0f))
    {
        float3 both_0 = airDepth_0 + depth_3;
        float3 _S308 = exp(- both_0);
        float3 hidden_0 = 1.0f - _S308;
        _S293 = _S307 * (depth_3 / both_0) * hidden_0 + SkyGlow_0(int(0), EnvironmentDirection_0(_S289)) * gPushConstants_0.environmentIntensity_0 * (airDepth_0 / both_0 * hidden_0 + _S308 - through_0);
    }
    return;
}

float3 SkySunDisk_0(int _S309, float3 _S310)
{
    float radius_1 = acos(gSetModelInstances_gEnvironment_0[_S309].skySun_0.w);
    return gSetModelInstances_gEnvironment_0[_S309].skySunRadiance_0.xyz * (1.0f - smoothstep(radius_1 * 0.89999997615814209f, radius_1 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S310 - gSetModelInstances_gEnvironment_0[_S309].skySun_0.xyz), 1.0f))));
}

float3 SkyMoonDisk_0(int _S311, float3 _S312)
{
    float3 moon_0 = gSetModelInstances_gEnvironment_0[_S311].skyMoon_0.xyz;
    float radius_2 = acos(clamp(gSetModelInstances_gEnvironment_0[_S311].skyMoon_0.w, -1.0f, 1.0f));
    bool _S313;
    if(radius_2 <= 0.0f)
    {
        _S313 = true;
    }
    else
    {
        _S313 = (gSetModelInstances_gEnvironment_0[_S311].skyMoonRadiance_0.w) <= 0.0f;
    }
    if(_S313)
    {
        return (float3)0.0f;
    }
    float disk_0 = 1.0f - smoothstep(radius_2 * 0.89999997615814209f, radius_2 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S312 - moon_0), 1.0f)));
    if(disk_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 across_2 = (_S312 - moon_0 * dot(_S312, moon_0)) / max(sin(radius_2), 9.99999997475242708e-07f);
    return gSetModelInstances_gEnvironment_0[_S311].skyMoonRadiance_0.xyz * saturate(dot(normalize(across_2 - moon_0 * sqrt(saturate(1.0f - dot(across_2, across_2)))), gSetModelInstances_gEnvironment_0[_S311].skySun_0.xyz)) * disk_0;
}

float2 GiOctahedral_0(float3 n_1)
{
    float3 _S314 = n_1 / (abs(n_1.x) + abs(n_1.y) + abs(n_1.z));
    float2 _S315 = _S314.xy;
    float2 o_1;
    if((_S314.z) < 0.0f)
    {
        o_1 = (1.0f - abs(_S314.yx)) * select(_S315 >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    else
    {
        o_1 = _S315;
    }
    return o_1;
}

float3 ViewRay_0(uint _S316, uint _S317, float2 _S318)
{
    float4 nearPoint_0 = mul(gSetView_gViewData_0[_S316][_S317].inverseViewProjection_1, float4(_S318, 1.0f, 1.0f));
    float4 farPoint_0 = mul(gSetView_gViewData_0[_S316][_S317].inverseViewProjection_1, float4(_S318, 0.0f, 1.0f));
    return normalize(farPoint_0.xyz * nearPoint_0.w - nearPoint_0.xyz * farPoint_0.w);
}

uint SkyStarHash_0(uint2 cell_0)
{
    uint hash_0 = (cell_0.x * 2376512323U) ^ (cell_0.y * 3625334849U);
    uint hash_1 = (hash_0 ^ (hash_0 >> int(13))) * 2146121005U;
    return hash_1 ^ (hash_1 >> int(15));
}

float3 SkyStars_0(int _S319, float3 _S320)
{
    bool _S321;
    if((gSetModelInstances_gEnvironment_0[_S319].skySun_0.y) > 0.0f)
    {
        _S321 = true;
    }
    else
    {
        _S321 = (gSetModelInstances_gEnvironment_0[_S319].skySunRadiance_0.w) <= 0.0f;
    }
    if(_S321)
    {
        return (float3)0.0f;
    }
    float latitude_0 = gSetModelInstances_gEnvironment_0[_S319].skyNight_0.y;
    float _S322 = _S320.y;
    float _S323 = - _S320.z;
    float _S324 = sin(latitude_0);
    float _S325 = cos(latitude_0);
    float sinDeclination_0 = _S322 * _S324 + _S323 * _S325;
    float ascension_0 = gSetModelInstances_gEnvironment_0[_S319].skyNight_0.x - atan2(- _S320.x, _S322 * _S325 - _S323 * _S324);
    float cosDeclination_0 = sqrt(saturate(1.0f - sinDeclination_0 * sinDeclination_0));
    float3 equatorial_0 = float3(cosDeclination_0 * cos(ascension_0), cosDeclination_0 * sin(ascension_0), sinDeclination_0);
    int2 _S326 = int2(floor((GiOctahedral_0(equatorial_0) * 0.5f + 0.5f) * 1024.0f));
    uint _S327 = min(gShadingViewId_0, 3U);
    float _S328 = 0.69999998807907104f * max(length(ViewRay_0(gPushConstants_0.frameIndex_0, _S327, float2(0.0f, 2.0f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S327].viewport_0.w, 1.0f))) - ViewRay_0(gPushConstants_0.frameIndex_0, _S327, float2(0.0f, 0.0f))), 9.9999997473787516e-06f);
    float3 _S329 = (float3)0.0f;
    int y_0 = int(-1);
    float3 light_7 = _S329;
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
            int2 other_1 = _S326 + int2(x_1, y_0);
            int _S330 = other_1.x;
            int2 other_2;
            if(_S330 < int(0))
            {
                other_2 = int2(int(0), int(1023) - other_1.y);
            }
            else
            {
                if(_S330 >= int(1024))
                {
                    other_2 = int2(int(1023), int(1023) - other_1.y);
                }
                else
                {
                    other_2 = other_1;
                }
            }
            int _S331 = other_2.y;
            int2 other_3;
            if(_S331 < int(0))
            {
                other_3 = int2(int(1023) - other_2.x, int(0));
            }
            else
            {
                if(_S331 >= int(1024))
                {
                    other_3 = int2(int(1023) - other_2.x, int(1023));
                }
                else
                {
                    other_3 = other_2;
                }
            }
            uint hash_2 = SkyStarHash_0(uint2(other_3));
            if((hash_2 & 255U) >= 3U)
            {
                x_1 = x_1 + int(1);
                continue;
            }
            float angle_2 = length(GiFromOctahedral_0((float2(other_3) + float2(float((hash_2 >> int(8)) & 255U), float((hash_2 >> int(16)) & 255U)) / 255.0f) / 1024.0f * 2.0f - 1.0f) - equatorial_0);
            light_8 = light_8 + 5.07812472627655609e-11f * pow(10.0f, -0.40000000596046448f * max(6.5f + 2.0f * log10((float(SkyStarHash_0(uint2(hash_2, 2654435769U))) + 0.5f) / 4.294967296e+09f), -1.5f)) / (6.2831854820251465f * _S328 * _S328) * exp(-0.5f * angle_2 * angle_2 / (_S328 * _S328));
            x_1 = x_1 + int(1);
        }
        y_0 = y_0 + int(1);
        light_7 = light_8;
    }
    return light_7;
}

float3 SkyRadiance_0(int _S332, float3 _S333)
{
    float3 color_7 = SkyGlow_0(_S332, _S333) + SkySunDisk_0(_S332, _S333);
    float3 color_8;
    if((gSetModelInstances_gEnvironment_0[_S332].skyMoonRadiance_0.w) > 0.0f)
    {
        color_8 = color_7 + SkyMoonDisk_0(_S332, _S333);
    }
    else
    {
        color_8 = color_7;
    }
    return color_8 + SkyStars_0(_S332, _S333);
}

float3 EnvironmentRadiance_0(int _S334, float3 _S335, float _S336, float _S337)
{
    float4 _S338;
    for(;;)
    {
        float lod_0 = _S336 * (gSetModelInstances_gEnvironment_0[_S334].levelCount_0 - 1.0f);
        float3 d_3 = EnvironmentDirection_0(_S335);
        float4 sampled_0 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S334].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S334].samplerId_0], EnvironmentCoordinates_0(d_3), lod_0);
        bool _S339;
        if((gSetModelInstances_gEnvironment_0[_S334].skySunRadiance_0.w) > 0.0f)
        {
            _S339 = lod_0 < 1.0f;
        }
        else
        {
            _S339 = false;
        }
        if(_S339)
        {
            sampled_0.xyz = lerp(SkyRadiance_0(_S334, d_3), sampled_0.xyz, (float3)lod_0);
        }
        float4 _S340 = sampled_0 * gPushConstants_0.environmentIntensity_0;
        if(Skipped_0(2048U))
        {
            _S338 = _S340;
            break;
        }
        if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
        {
            _S338 = _S340;
            break;
        }
        float4 clouds_2 = CloudEnvironmentAt_0(_S335, _S337);
        float _S341 = clouds_2.w;
        _S338 = float4(_S340.xyz * _S341 + clouds_2.xyz, _S340.w * _S341);
        break;
    }
    return _S338.xyz;
}

float3 EnvironmentRadiance_1(int _S342, float3 _S343, float _S344)
{
    return EnvironmentRadiance_0(_S342, _S343, _S344, _S344);
}

float3 EnvironmentRadianceClear_0(int _S345, float3 _S346, float _S347)
{
    float lod_1 = _S347 * (gSetModelInstances_gEnvironment_0[_S345].levelCount_0 - 1.0f);
    float3 d_4 = EnvironmentDirection_0(_S346);
    float4 sampled_1 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S345].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S345].samplerId_0], EnvironmentCoordinates_0(d_4), lod_1);
    bool _S348;
    if((gSetModelInstances_gEnvironment_0[_S345].skySunRadiance_0.w) > 0.0f)
    {
        _S348 = lod_1 < 1.0f;
    }
    else
    {
        _S348 = false;
    }
    if(_S348)
    {
        sampled_1.xyz = lerp(SkyRadiance_0(_S345, d_4), sampled_1.xyz, (float3)lod_1);
    }
    float4 _S349 = sampled_1 * gPushConstants_0.environmentIntensity_0;
    return _S349.xyz;
}

float3 BackdropRadiance_0(int _S350, float3 _S351, out float3 _S352)
{
    _S352 = (float3)0.0f;
    if(!((gSetModelInstances_gEnvironment_0[_S350].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadianceClear_0(_S350, _S351, 0.0f);
    }
    float3 d_5 = EnvironmentDirection_0(_S351);
    _S352 = SkySunDisk_0(_S350, d_5);
    if((gSetModelInstances_gEnvironment_0[_S350].skyMoonRadiance_0.w) > 0.0f)
    {
        _S352 = _S352 + SkyMoonDisk_0(_S350, d_5);
    }
    _S352 = _S352 * gPushConstants_0.environmentIntensity_0;
    return (SkyGlow_0(_S350, d_5) + SkyStars_0(_S350, d_5)) * gPushConstants_0.environmentIntensity_0;
}

float3 EnvironmentRadianceWithoutLights_0(int _S353, float3 _S354)
{
    if(!((gSetModelInstances_gEnvironment_0[_S353].skySunRadiance_0.w) > 0.0f))
    {
        return EnvironmentRadiance_1(_S353, _S354, 1.0f / max(gSetModelInstances_gEnvironment_0[_S353].levelCount_0 - 1.0f, 1.0f));
    }
    float3 disks_0;
    float3 _S355 = BackdropRadiance_0(_S353, _S354, disks_0);
    if(Skipped_0(2048U))
    {
        return _S355;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {
        return _S355;
    }
    float4 clouds_3 = CloudEnvironmentAt_0(_S354, 0.0f);
    return _S355 * clouds_3.w + clouds_3.xyz;
}

float3 EnvironmentRadianceSeenFrom_0(int _S356, float3 _S357, float _S358)
{
    float3 fogLight_0;
    float3 fogTransmittance_0;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), _S357, _S358, 0.0f, 1.0f, fogLight_0, fogTransmittance_0);
    return EnvironmentRadianceWithoutLights_0(_S356, _S357) * fogTransmittance_0 + fogLight_0;
}

float3 EnvironmentRadianceSeenAt_0(int _S359, float3 _S360, float3 _S361)
{
    if(!Skipped_0(4096U))
    {
        uint _S362 = gPushConstants_0.frameIndex_0;
        float depth_4 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].surface_0.x - _S361.y) * gPushConstants_0.metersPerUnit_0;
        bool _S363;
        if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
        {
            _S363 = depth_4 > 0.0f;
        }
        else
        {
            _S363 = false;
        }
        if(_S363)
        {
            return OceanEnvironmentAt_0(_S362, int(0), depth_4, _S360);
        }
    }
    return EnvironmentRadianceSeenFrom_0(_S359, _S360, _S361.y);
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
    float4 last_2;
    bool valid_1;
    bool inside_0;
    float held_0;
};

float GiClipWeight_0(GiClipView_0 clip_8, float3 position_10)
{
    uint lookupLevel_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0;
    bool _S364;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0) != 0U)
    {
        _S364 = (clip_8.level_1 + 1U) < lookupLevel_1;
    }
    else
    {
        _S364 = false;
    }
    if(_S364)
    {
        return 0.0f;
    }
    float3 _S365 = clip_8.volumeOrigin_1.xyz;
    float _S366 = clip_8.volumeOrigin_1.w;
    float3 coordinate_1 = (position_10 - _S365) / _S366;
    float3 _S367 = float3(clip_8.volumeSize_1.xyz);
    float _S368 = coordinate_1.x;
    float _S369 = coordinate_1.y;
    float _S370 = coordinate_1.z;
    float _S371 = min(min(_S368, _S369), min(_S370, min(min(_S367.x - _S368, _S367.y - _S369), _S367.z - _S370)));
    if((clip_8.clip_1 + 1U) >= (clip_8.clipCount_1))
    {
        return saturate(_S371 / clip_8.probeSpacing_0);
    }
    GiClipView_0 last_3 = GiClipViewAt_0(clip_8.clipCount_1 - 1U);
    float3 lastLow_0 = (last_3.volumeOrigin_1.xyz - _S365) / _S366;
    vector<bool,3> _S372 = lastLow_0 > -0.5f;
    vector<bool,3> _S373 = (lastLow_0 + float3(last_3.volumeSize_1.xyz) * (last_3.volumeOrigin_1.w / _S366)) < (_S367 + clip_8.probeSpacing_0 - 0.5f);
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
        if(_S372[axisIt_0])
        {
            clampedEdge_1 = min(clampedEdge_0, coordinate_1[axisIt_0]);
        }
        else
        {
            clampedEdge_1 = clampedEdge_0;
        }
        if(_S373[axisIt_0])
        {
            clampedEdge_0 = min(clampedEdge_1, _S367[axisIt_0] - coordinate_1[axisIt_0]);
        }
        else
        {
            clampedEdge_0 = clampedEdge_1;
        }
        axisIt_0 = axisIt_0 + 1U;
    }
    float width_1 = clip_8.fadeExtent_1.w;
    float3 beyond_0 = abs(position_10 - clip_8.fadeCenter_1.xyz) - (clip_8.fadeExtent_1.xyz - (clip_8.probeSpacing_0 * _S366 + width_1));
    float fade_0 = 1.0f - smoothstep(0.0f, width_1, max(beyond_0.x, max(beyond_0.y, beyond_0.z)));
    if(_S371 <= (clip_8.probeSpacing_0))
    {
        return 0.0f;
    }
    return min(fade_0, saturate((clampedEdge_0 - clip_8.probeSpacing_0) * _S366 / width_1));
}

bool GiSidesHas_0(GiSeen_0 seen_4, GiClipView_0 clip_9)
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
            uint _S374 = slotIt_0;
            bool _S375;
            if(((seen_4.masks_0[slotIt_0]) & 536870912U) != 0U)
            {
                _S375 = (((seen_4.masks_0[_S374]) >> 27U) & 3U) == ((clip_9.level_1) & 3U);
            }
            else
            {
                _S375 = false;
            }
            has_0 = _S375;
        }
        slotIt_0 = slotIt_0 + 1U;
    }
    return has_0;
}

GiSample_0 GiSampleClipAt_0(GiClipView_0 gi_10, float3 coordinate_2)
{
    float3 _S376 = coordinate_2;
    float3 _S377 = float3(gi_10.volumeSize_1.xyz);
    _S376[int(0)] = clamp(coordinate_2.x, 0.5f, _S377.x - 0.5f) + float(gi_10.volumeImageX_1);
    _S376[int(2)] = clamp(_S376.z, 0.5f, _S377.z - 0.5f) + float(gi_10.volumeImage_1.w);
    float3 uvw_0 = _S376 / float3(gi_10.volumeImage_1.xyz);
    GiSample_0 result_0;
    float4 _S378 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f);
    result_0.last_2 = _S378;
    float weight_1 = _S378.w;
    bool _S379 = weight_1 > 1.00000001168609742e-07f;
    result_0.valid_1 = _S379;
    float scale_1;
    if(_S379)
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
    result_0.last_2 = float4(result_0.last_2.xyz * scale_1, weight_1);
    result_0.inside_0 = true;
    result_0.held_0 = 1.0f;
    return result_0;
}

float3 GiSidesTap_0(GiClipView_0 clip_10, float3 position_11, float3 normal_12)
{
    float _S380 = clip_10.volumeOrigin_1.w;
    return clamp((position_11 + normal_12 * (0.5f * _S380) - clip_10.volumeOrigin_1.xyz) / _S380, (float3)0.5f, float3(clip_10.volumeSize_1.xyz) - 0.5f) - 0.5f;
}

int3 GiSidesStep_0(uint step_0)
{
    if(step_0 == 0U)
    {
        return int3(int(0), int(0), int(0));
    }
    uint _S381 = step_0 - 1U;
    uint axis_1 = _S381 >> int(1);
    int3 _S382 = int3(int(axis_1 == 0U), int(axis_1 == 1U), int(axis_1 == 2U));
    int _S383;
    if((_S381 & 1U) == 0U)
    {
        _S383 = int(1);
    }
    else
    {
        _S383 = int(-1);
    }
    return _S382 * _S383;
}

uint GiSidesHidden_0(GiClipView_0 clip_11, float3 coordinate_3, float3 position_12, float3 normal_13, GiSeen_0 seen_5, out int3 step_1)
{
    bool _S384;
    int3 _S385 = int3(int(0), int(0), int(0));
    step_1 = _S385;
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
        uint _S386 = slotIt_1;
        if(((seen_5.masks_0[slotIt_1]) & 536870912U) != 0U)
        {
            _S384 = (((seen_5.masks_0[_S386]) >> 27U) & 3U) == ((clip_11.level_1) & 3U);
        }
        else
        {
            _S384 = false;
        }
        if(_S384)
        {
            mask_2 = seen_5.masks_0[_S386];
        }
        slotIt_1 = slotIt_1 + 1U;
    }
    if(mask_2 == 0U)
    {
        _S384 = true;
    }
    else
    {
        _S384 = (mask_2 & 16384U) != 0U;
    }
    if(_S384)
    {
        return 0U;
    }
    float3 tap_0 = GiSidesTap_0(clip_11, position_12, normal_13);
    int3 first_2 = int3(floor(tap_0));
    int3 first_3 = first_2 + select((first_2 & int(1)) != int3(int((mask_2 >> 8U) & 1U), int((mask_2 >> 9U) & 1U), int((mask_2 >> 10U) & 1U)), select((tap_0 - float3(first_2)) < 0.5f, int3(int(-1), int(-1), int(-1)), int3(int(1), int(1), int(1))), _S385);
    int3 _S387 = GiSidesStep_0((mask_2 >> 11U) & 7U);
    step_1 = _S387;
    int3 first_4 = first_3 + _S387;
    float3 lookup_0 = clamp(coordinate_3 + float3(_S387), (float3)0.5f, float3(clip_11.volumeSize_1.xyz) - 0.5f) - 0.5f;
    int3 _S388 = int3(floor(lookup_0));
    float3 _S389 = lookup_0 - float3(_S388);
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
        int3 offset_1 = _S388 + corner_1 - first_4;
        if(any(offset_1 < int(0)))
        {
            _S384 = true;
        }
        else
        {
            _S384 = any(offset_1 > int(1));
        }
        uint hidden_2;
        if(_S384)
        {
            float3 share_4 = lerp(1.0f - _S389, _S389, float3(corner_1));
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

float3 GiFacingAxis_0(uint facing_2)
{
    float3 axis_2 = (float3)0.0f;
    uint _S390 = facing_2 >> int(1);
    float _S391;
    if((facing_2 & 1U) != 0U)
    {
        _S391 = -1.0f;
    }
    else
    {
        _S391 = 1.0f;
    }
    axis_2[_S390] = _S391;
    return axis_2;
}

bool GiVoxelBetweenSides_0(GiVoxel_0 voxel_9)
{
    return ((((voxel_9.emissionB_0) >> 19U) & ((voxel_9.emissionB_0) >> 25U)) & 63U) != 0U;
}

bool GiVoxelSided_0(GiVoxel_0 voxel_10, bool sheets_0)
{
    bool _S392;
    if(((voxel_10.normal_0) & 2147483648U) != 0U)
    {
        if(GiVoxelBetweenSides_0(voxel_10))
        {
            _S392 = true;
        }
        else
        {
            if(sheets_0)
            {
                _S392 = ((voxel_10.emissionB_0) & 262144U) != 0U;
            }
            else
            {
                _S392 = false;
            }
        }
    }
    else
    {
        _S392 = false;
    }
    return _S392;
}

uint GiFarSides_0(GiClipView_0 gi_11, float3 coordinate_4, float3 normal_14, float3 surface_2)
{
    bool _S393;
    uint3 size_4 = gi_11.volumeSize_1.xyz;
    float3 tap_1 = clamp(coordinate_4, (float3)0.5f, float3(size_4) - 0.5f) - 0.5f;
    int3 _S394 = int3(floor(tap_1));
    float3 _S395 = tap_1 - float3(_S394);
    bool _S396 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheThin_0) > 1U;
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
        float3 share_5 = lerp(1.0f - _S395, _S395, float3(corner_2));
        int3 at_2 = _S394 + corner_2;
        bool _S397;
        if((share_5.x * share_5.y * share_5.z) <= 0.0f)
        {
            _S397 = true;
        }
        else
        {
            _S397 = !GiInside_0(at_2, size_4);
        }
        if(_S397)
        {
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        GiVoxel_0 voxel_11 = gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_2), size_4)];
        float3 _S398 = float3(at_2) + 0.5f;
        float3 offset_2 = coordinate_4 - _S398;
        uint _S399 = ((gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_2), size_4)].emissionB_0) >> 19U) & 63U;
        bool behind_1 = false;
        uint facingIt_0 = 0U;
        for(;;)
        {
            bool _S400;
            if(facingIt_0 < 6U)
            {
                _S400 = _S399 != 0U;
            }
            else
            {
                _S400 = false;
            }
            if(_S400)
            {
            }
            else
            {
                break;
            }
            if(behind_1)
            {
                behind_1 = true;
            }
            else
            {
                if((_S399 & (1U << facingIt_0)) != 0U)
                {
                    _S393 = (dot(offset_2, GiFacingAxis_0(facingIt_0))) < -0.5f;
                }
                else
                {
                    _S393 = false;
                }
                behind_1 = _S393;
            }
            facingIt_0 = facingIt_0 + 1U;
        }
        if(behind_1)
        {
            if(((voxel_11.normal_0) & 2147483648U) != 0U)
            {
                _S393 = (dot(GiVoxelNormal_0(voxel_11.normal_0), normal_14)) >= 0.5f;
            }
            else
            {
                _S393 = false;
            }
            _S393 = !_S393;
        }
        else
        {
            _S393 = false;
        }
        uint far_1;
        if(_S393)
        {
            far_1 = far_0 | (1U << cornerIt_2);
        }
        else
        {
            far_1 = far_0;
        }
        if(!GiVoxelSided_0(voxel_11, _S396))
        {
            far_0 = far_1;
            cornerIt_2 = cornerIt_2 + 1U;
            continue;
        }
        float3 voxelNormal_0 = GiVoxelNormal_0(voxel_11.normal_0);
        bool _S401;
        if((dot(offset_2, voxelNormal_0) - GiVoxelPlane_0(voxel_11.normal_0)) < -0.03125f)
        {
            _S401 = true;
        }
        else
        {
            if((dot(voxelNormal_0, normal_14)) < -0.5f)
            {
                _S401 = (dot(_S398 - surface_2, normal_14)) < 0.0f;
            }
            else
            {
                _S401 = false;
            }
        }
        uint far_2;
        if(_S401)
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

GiSample_0 GiSampleClipWithout_0(GiClipView_0 gi_12, float3 coordinate_5, uint without_0)
{
    uint3 size_5 = gi_12.volumeSize_1.xyz;
    float3 tap_2 = clamp(coordinate_5, (float3)0.5f, float3(size_5) - 0.5f) - 0.5f;
    int3 _S402 = int3(floor(tap_2));
    float3 _S403 = tap_2 - float3(_S402);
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
    float kept_4 = 0.0f;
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
        float3 share_6 = lerp(1.0f - _S403, _S403, float3(corner_3));
        int3 at_3 = _S402 + corner_3;
        float weight_2 = share_6.x * share_6.y * share_6.z;
        bool _S404;
        if((without_0 & (1U << cornerIt_3)) != 0U)
        {
            _S404 = true;
        }
        else
        {
            _S404 = weight_2 <= 0.0f;
        }
        bool _S405;
        if(_S404)
        {
            _S405 = true;
        }
        else
        {
            _S405 = !GiInside_0(at_3, size_5);
        }
        if(_S405)
        {
            cornerIt_3 = cornerIt_3 + 1U;
            continue;
        }
        float kept_5 = kept_4 + weight_2;
        int4 _S406 = int4(at_3.x + int(gi_12.volumeImageX_1), at_3.y, at_3.z + int(gi_12.volumeImage_1.w), int(0));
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
            sum_0[volumeIt_0] = sum_0[volumeIt_0] + weight_2 * gSetGlobalTextures_gGiVolumes_0[volumeIt_0].Load(_S406);
            volumeIt_0 = volumeIt_0 + 1U;
        }
        kept_4 = kept_5;
        cornerIt_3 = cornerIt_3 + 1U;
    }
    float weight_3 = sum_0[int(4)].w;
    GiSample_0 result_1;
    bool _S407 = weight_3 > 1.00000001168609742e-07f;
    result_1.valid_1 = _S407;
    float scale_2;
    if(_S407)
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
    float3 _S408 = sum_0[int(4)].xyz * scale_2;
    if(result_1.valid_1)
    {
        kept_4 = weight_3 / kept_4;
    }
    else
    {
        kept_4 = 0.0f;
    }
    result_1.last_2 = float4(_S408, kept_4);
    result_1.inside_0 = true;
    result_1.held_0 = 1.0f;
    return result_1;
}

GiSample_0 GiSampleClip_0(GiClipView_0 gi_13, float3 position_13, float3 normal_15, float3 bias_0, bool sides_0, GiSeen_0 seen_6)
{
    float _S409 = gi_13.volumeOrigin_1.w;
    float3 _S410 = gi_13.volumeOrigin_1.xyz;
    float3 coordinate_6 = (position_13 + bias_0 * _S409 - _S410) / _S409;
    GiSample_0 result_2 = GiSampleClipAt_0(gi_13, coordinate_6);
    GiSample_0 result_3;
    if(sides_0)
    {
        int3 step_2;
        uint far_3 = GiSidesHidden_0(gi_13, coordinate_6, position_13, normal_15, seen_6, step_2);
        bool stepped_0 = any(step_2 != int(0));
        float3 coordinate_7 = coordinate_6 + float3(step_2);
        bool _S411;
        if((result_2.last_2.z) > 0.0f)
        {
            _S411 = true;
        }
        else
        {
            _S411 = stepped_0;
        }
        uint far_4;
        if(_S411)
        {
            far_4 = far_3 | (GiFarSides_0(gi_13, coordinate_7, normal_15, (position_13 - _S410) / _S409 + float3(step_2)));
        }
        else
        {
            far_4 = far_3;
        }
        if(far_4 != 0U)
        {
            _S411 = true;
        }
        else
        {
            _S411 = stepped_0;
        }
        if(_S411)
        {
            result_3 = GiSampleClipWithout_0(gi_13, coordinate_7, far_4);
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

GiSample_0 GiSampleAt_0(float3 position_14, float3 normal_16, float3 bias_1, GiSeen_0 seen_7)
{
    GiSample_0 none_0;
    float4 _S412 = (float4)0.0f;
    none_0.r_6 = _S412;
    none_0.g_1 = _S412;
    none_0.b_2 = _S412;
    none_0.z_0 = _S412;
    none_0.last_2 = _S412;
    none_0.valid_1 = false;
    none_0.inside_0 = false;
    none_0.held_0 = 0.0f;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return none_0;
    }
    uint _S413 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    GiSample_0 result_4 = none_0;
    bool _S414 = (((seen_7.masks_0[int(0)]) | (seen_7.masks_0[int(1)])) & 536870912U) != 0U;
    uint clipIt_2 = 0U;
    float remaining_0 = 1.0f;
    float unheld_0 = 1.0f;
    float covered_0 = 0.0f;
    for(;;)
    {
        bool _S415;
        if(clipIt_2 < _S413)
        {
            _S415 = remaining_0 > 0.0f;
        }
        else
        {
            _S415 = false;
        }
        if(_S415)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_12 = GiClipViewAt_0(clipIt_2);
        float weight_4 = GiClipWeight_0(clip_12, position_14);
        if(weight_4 <= 0.0f)
        {
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        none_0.inside_0 = true;
        float unheld_1 = unheld_0 - unheld_0 * weight_4;
        bool _S416;
        if(_S414)
        {
            _S416 = covered_0 > 0.0f;
        }
        else
        {
            _S416 = false;
        }
        bool _S417;
        if(_S416)
        {
            _S417 = !GiSidesHas_0(seen_7, clip_12);
        }
        else
        {
            _S417 = false;
        }
        if(_S417)
        {
            unheld_0 = unheld_1;
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        GiSample_0 sample_1 = GiSampleClip_0(clip_12, position_14, normal_16, bias_1, true, seen_7);
        if(!sample_1.valid_1)
        {
            remaining_0 = remaining_0 - remaining_0 * weight_4;
            unheld_0 = unheld_1;
            clipIt_2 = clipIt_2 + 1U;
            continue;
        }
        float share_7 = remaining_0 * weight_4 * (1.0f - GiYoung_0(sample_1.last_2.z));
        float remaining_1 = remaining_0 - share_7;
        result_4.r_6 = result_4.r_6 + share_7 * sample_1.r_6;
        result_4.g_1 = result_4.g_1 + share_7 * sample_1.g_1;
        result_4.b_2 = result_4.b_2 + share_7 * sample_1.b_2;
        result_4.z_0 = result_4.z_0 + share_7 * sample_1.z_0;
        result_4.last_2 = result_4.last_2 + share_7 * sample_1.last_2;
        float covered_1 = covered_0 + share_7;
        remaining_0 = remaining_1;
        unheld_0 = unheld_1;
        covered_0 = covered_1;
        clipIt_2 = clipIt_2 + 1U;
    }
    float _S418 = 1.0f - unheld_0;
    none_0.held_0 = _S418;
    if(covered_0 <= 0.0f)
    {
        return none_0;
    }
    float scale_3 = 1.0f / covered_0;
    result_4.r_6 = result_4.r_6 * scale_3;
    result_4.g_1 = result_4.g_1 * scale_3;
    result_4.b_2 = result_4.b_2 * scale_3;
    result_4.z_0 = result_4.z_0 * scale_3;
    result_4.last_2 = result_4.last_2 * scale_3;
    result_4.valid_1 = true;
    result_4.inside_0 = true;
    result_4.held_0 = _S418;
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
        z_1 = float3(sample_2.z_0.x, sample_2.z_0.z, sample_2.last_2.x);
    }
    else
    {
        z_1 = float3(sample_2.z_0.y, sample_2.z_0.w, sample_2.last_2.y);
    }
    return max(w_0.x * x_2 + w_0.y * y_1 + w_0.z * z_1, (float3)0.0f);
}

void ShBasis_0(float3 d_6, out float  _S419[int(9)])
{
    float _S420 = d_6.y;
    float _S421 = 0.48860299587249756f * _S420;
    float _S422 = d_6.z;
    float _S423 = 0.48860299587249756f * _S422;
    float _S424 = d_6.x;
    float _S425 = 0.48860299587249756f * _S424;
    float _S426 = 1.0925480127334595f * _S424;
    float _S427 = _S426 * _S420;
    float _S428 = 1.0925480127334595f * _S420 * _S422;
    float _S429 = 0.31539198756217957f * (3.0f * _S422 * _S422 - 1.0f);
    float _S430 = _S426 * _S422;
    float _S431 = 0.54627400636672974f * (_S424 * _S424 - _S420 * _S420);
    _S419[int(0)] = 0.28209498524665833f;
    _S419[int(1)] = _S421;
    _S419[int(2)] = _S423;
    _S419[int(3)] = _S425;
    _S419[int(4)] = _S427;
    _S419[int(5)] = _S428;
    _S419[int(6)] = _S429;
    _S419[int(7)] = _S430;
    _S419[int(8)] = _S431;
    return;
}

bool FogIrradianceAt_0(uint _S432, int _S433, float _S434, out uint _S435, out float _S436)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S437 = gSetModelInstances_gAerialPerspectiveData_0[_S432];
    _S435 = 0U;
    _S436 = 0.0f;
    bool _S438;
    if((_S437[_S433].enabled_2) == 0U)
    {
        _S438 = true;
    }
    else
    {
        _S438 = (_S437[_S433].fog_0.x) <= 0.0f;
    }
    if(_S438)
    {
        _S438 = true;
    }
    else
    {
        _S438 = (_S437[_S433].fogIrradiance_0) == 0U;
    }
    if(_S438)
    {
        return false;
    }
    float _S439 = FogDepthToSky_1(_S432, _S433, AerialPerspectiveAltitude_0(_S432, _S433, _S437[_S433].groundHeight_0), 1.0f);
    if(!(_S439 > 0.0f))
    {
        return false;
    }
    float at_4 = (1.0f - saturate(FogDepthToSky_1(_S432, _S433, AerialPerspectiveAltitude_0(_S432, _S433, _S434), 1.0f) / _S439)) * 7.0f;
    uint _S440 = min(uint(at_4), 6U);
    _S435 = _S440;
    _S436 = saturate(at_4 - float(_S440));
    return true;
}

float3 EnvironmentIrradiance_0(int _S441, float3 _S442, float _S443)
{
    float  _S444[int(9)];
    ShBasis_0(EnvironmentDirection_0(_S442), _S444);
    float  _S445[int(9)] = _S444;
    uint _S446 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S447 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S448;
    if(!Skipped_0(2048U))
    {
        _S448 = (_S447[int(0)].cloudEnvironment_0.x) > 0.0f;
    }
    else
    {
        _S448 = false;
    }
    uint level_7;
    float along_1;
    bool _S449 = FogIrradianceAt_0(_S446, int(0), _S443, level_7, along_1);
    float3 coefficient_2 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[0U].xyz;
    float3 coefficient_3;
    if(_S448)
    {
        coefficient_3 = coefficient_2 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_2;
    }
    float3 next_2;
    if(_S449)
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
    float3 _S450 = coefficient_3 * _S445[0U];
    float3 coefficient_4 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[1U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_4 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_4;
    }
    if(_S449)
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
    float3 result_5 = _S450 + coefficient_3 * _S445[1U];
    float3 coefficient_5 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[2U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_5 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_5;
    }
    if(_S449)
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
    float3 result_6 = result_5 + coefficient_3 * _S445[2U];
    float3 coefficient_6 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[3U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_6 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_6;
    }
    if(_S449)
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
    float3 result_7 = result_6 + coefficient_3 * _S445[3U];
    float3 coefficient_7 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[4U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_7 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_7;
    }
    if(_S449)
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
    float3 result_8 = result_7 + coefficient_3 * _S445[4U];
    float3 coefficient_8 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[5U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_8 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_8;
    }
    if(_S449)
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
    float3 result_9 = result_8 + coefficient_3 * _S445[5U];
    float3 coefficient_9 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[6U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_9 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_9;
    }
    if(_S449)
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
    float3 result_10 = result_9 + coefficient_3 * _S445[6U];
    float3 coefficient_10 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[7U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_10 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_10;
    }
    if(_S449)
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
    float3 result_11 = result_10 + coefficient_3 * _S445[7U];
    float3 coefficient_11 = gSetModelInstances_gEnvironment_0[_S441].irradiance_0[8U].xyz;
    if(_S448)
    {
        coefficient_3 = coefficient_11 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(0), int(0))).xyz;
    }
    else
    {
        coefficient_3 = coefficient_11;
    }
    if(_S449)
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
    float3 result_12 = result_11 + coefficient_3 * _S445[8U];
    return max(result_12, (float3)0.0f) * gPushConstants_0.environmentIntensity_0;
}

float4 GiNearTrace_0(GiData_0 gi_14, float3 position_15, float3 normal_17, float3 direction_16, float bias_2, float voxel_12, bool gather_0, GiScreen_0 screen_4, out bool far_5, out float4 sample_3, out float3 sampleNormal_0)
{
    float reach_2;
    if(gather_0)
    {
        reach_2 = 60000.0f;
    }
    else
    {
        reach_2 = gi_14.nearReach_0 * voxel_12;
    }
    float3 origin_9 = position_15 + normal_17 * bias_2;
    BvhHit_0 hit_9 = GiTraceTriangles_0(gi_14, origin_9, direction_16, reach_2, false, true, false);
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
        if(!BvhHitSomething_0(hit_9))
        {
            gap_0 = true;
        }
        else
        {
            gap_0 = (hit_9.t_0) >= (gi_14.nearReach_0 * voxel_12);
        }
    }
    else
    {
        gap_0 = false;
    }
    far_5 = gap_0;
    bool _S451 = BvhHitSomething_0(hit_9);
    float4 _S452;
    if(_S451)
    {
        _S452 = float4(origin_9 + direction_16 * hit_9.t_0, 1.0f);
    }
    else
    {
        _S452 = float4(direction_16, 0.0f);
    }
    sample_3 = _S452;
    float3 point_4;
    if(_S451)
    {
        if((dot(hit_9.normal_2, direction_16)) < 0.0f)
        {
            point_4 = hit_9.normal_2;
        }
        else
        {
            point_4 = - hit_9.normal_2;
        }
    }
    else
    {
        point_4 = (float3)0.0f;
    }
    sampleNormal_0 = point_4;
    if(_S451)
    {
        if(gather_0)
        {
            gap_0 = true;
        }
        else
        {
            gap_0 = (hit_9.t_0) >= (gi_14.nearContact_0 * voxel_12);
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
        if(!hit_9.frontFace_0)
        {
            gap_0 = ((hit_9.flags_3) & 1U) == 0U;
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
        float3 point_5 = origin_9 + direction_16 * hit_9.t_0;
        float _S453 = 1.5f * voxel_12;
        float _S454 = max(_S453 - dot(point_5 - position_15, normal_17), 0.0f);
        bool close_0;
        if(_S454 > 0.0f)
        {
            float3 along_2 = normal_17 - hit_9.normal_2 * dot(normal_17, hit_9.normal_2);
            float alongLength_0 = length(along_2);
            bool _S455 = alongLength_0 > 0.0010000000474974513f;
            float move_0;
            if(_S455)
            {
                move_0 = _S454 / alongLength_0;
            }
            else
            {
                move_0 = 3.0f * voxel_12 + 1.0f;
            }
            float _S456 = 3.0f * voxel_12;
            if(move_0 > _S456)
            {
                if((dot(hit_9.normal_2, normal_17)) < 0.0f)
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
                move_0 = _S456;
            }
            else
            {
                gap_0 = false;
            }
            if(_S455)
            {
                close_0 = !gap_0;
            }
            else
            {
                close_0 = false;
            }
            if(close_0)
            {
                point_4 = point_5 + along_2 * (move_0 / alongLength_0);
            }
            else
            {
                point_4 = point_5;
            }
        }
        else
        {
            gap_0 = false;
            point_4 = point_5;
        }
        uint seed_0 = ((asuint(direction_16.x) * 2654435761U) ^ (asuint(direction_16.y) * 2246822507U)) ^ (asuint(direction_16.z) * 3266489909U);
        uint seed_1 = (seed_0 ^ (seed_0 >> int(15))) * 739982445U;
        uint seed_2 = seed_1 ^ (seed_1 >> int(12));
        float3 emission_4;
        if(gather_0)
        {
            close_0 = (hit_9.t_0) < _S453;
        }
        else
        {
            close_0 = false;
        }
        float _S457 = float(seed_2 & 16777215U);
        float _S458 = _S457 / 1.6777216e+07f;
        bool _S459;
        if(gap_0)
        {
            _S459 = true;
        }
        else
        {
            _S459 = close_0;
        }
        float3 lit_1 = GiHitLitAt_0(gi_14, point_4, point_5, hit_9, origin_9, _S458, emission_4, false, true, !_S459);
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
            gap_0 = GiHitKnown_0(lit_1);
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
        float3 lit_2;
        if(gap_0)
        {
            float3 _S460 = GiHitAlbedo_0(hit_9);
            float3 fromScreen_0;
            bool shown_1;
            bool _S461 = GiScreenHit_0(screen_4, hit_9, point_5, _S460, emission_4, fromScreen_0, shown_1);
            if(_S461)
            {
                if(shown_1)
                {
                    point_4 = fromScreen_0 + emission_4;
                }
                else
                {
                    point_4 = lit_1 + fromScreen_0;
                }
                lit_2 = point_4;
            }
            else
            {
                lit_2 = lit_1;
            }
        }
        else
        {
            lit_2 = lit_1;
        }
        bool _S462 = !GiHitKnown_0(lit_2);
        if(_S462)
        {
            gap_0 = gather_0;
        }
        else
        {
            gap_0 = false;
        }
        if(gap_0)
        {
            float3 albedo_3 = GiHitAlbedo_0(hit_9);
            float3 _S463 = GiHitEmission_0(hit_9);
            float3 fromScreen_1;
            bool shown_2;
            bool bounced_0 = GiScreenHit_0(screen_4, hit_9, point_5, albedo_3, _S463, fromScreen_1, shown_2);
            if(shown_2)
            {
                return float4(fromScreen_1, 1.0f);
            }
            float3 irradiance_1 = GiHitIrradiance_0(gi_14, point_5, hit_9.normal_2, _S457 / 1.6777216e+07f, max(dot(origin_9 - point_5, hit_9.normal_2), 0.0f));
            float3 _S464 = albedo_3 * irradiance_1 / 3.1415927410125732f;
            if(bounced_0)
            {
                point_4 = fromScreen_1;
            }
            else
            {
                point_4 = (float3)0.0f;
            }
            return float4(_S464 + point_4, 1.0f);
        }
        if(_S462)
        {
            if(gather_0)
            {
                _S452 = float4(0.0f, 0.0f, 0.0f, 0.0f);
            }
            else
            {
                _S452 = float4(0.0f, 0.0f, 0.0f, -1.0f);
            }
            return _S452;
        }
        return float4(max(lit_2 - emission_4, (float3)0.0f), clear_0);
    }
    if((gi_14.nearShow_0) == 3U)
    {
        return float4(0.0f, 0.0f, 0.0f, 1.0f);
    }
    if(hit_9.capped_0)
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
    uint _S465 = gPushConstants_0.frameIndex_0;
    uint _S466;
    if(anyHit_4)
    {
        _S466 = 4U;
    }
    else
    {
        _S466 = 0U;
    }
    query_1.TraceRayInline(gSetModelInstances_gBvhScene_0[_S465], _S466, mask_3, ray_1);
    for(;;)
    {
        bool _S467 = query_1.Proceed();
        if(_S467)
        {
        }
        else
        {
            break;
        }
        uint _S468 = query_1.CandidateInstanceID();
        uint _S469 = query_1.CandidateGeometryIndex();
        uint4 geometry_4 = BvhRayQueryGeometry_0(_S468, _S469);
        uint _S470 = geometry_4.x;
        uint _S471 = geometry_4.y;
        uint _S472 = query_1.CandidatePrimitiveIndex();
        uint _S473 = _S471 + _S472 * 3U;
        float2 _S474 = query_1.CandidateTriangleBarycentrics();
        if(BvhOpaque_Accept_0(_S470, _S473, _S474))
        {
            query_1.CommitNonOpaqueTriangleHit();
        }
    }
    uint _S475 = query_1.CommittedStatus();
    if(_S475 != 1U)
    {
        return BvhNothing_0(tmax_5);
    }
    uint _S476 = query_1.CommittedInstanceIndex();
    instance_4 = _S476;
    uint _S477 = query_1.CommittedInstanceID();
    uint _S478 = query_1.CommittedGeometryIndex();
    uint4 geometry_5 = BvhRayQueryGeometry_0(_S477, _S478);
    uint primitive_3 = query_1.CommittedPrimitiveIndex();
    uint _S479 = query_1.CommittedInstanceIndex();
    float3  corners_2[int(3)];
    BvhRayQueryCorners_0(_S479, geometry_5, primitive_3, corners_2);
    BvhHit_0 hit_10 = BvhNothing_0(tmax_5);
    float _S480 = query_1.CommittedRayT();
    hit_10.t_0 = _S480;
    float2 _S481 = query_1.CommittedTriangleBarycentrics();
    hit_10.barycentrics_0 = _S481;
    hit_10.primitive_0 = primitive_3;
    hit_10.flags_3 = geometry_5.x;
    hit_10.firstIndex_0 = geometry_5.y + primitive_3 * 3U;
    bool _S482 = BvhRayQueryMoving_0(_S476);
    hit_10.moves_0 = _S482;
    if(!_S482)
    {
        hit_10.modelInstance_0 = geometry_5.z;
    }
    hit_10.normalInstance_0 = geometry_5.w;
    float3 normal_18 = normalize(cross(corners_2[int(1)] - corners_2[int(0)], corners_2[int(2)] - corners_2[int(0)]));
    bool _S483 = (dot(normal_18, direction_17)) < 0.0f;
    hit_10.frontFace_0 = _S483;
    float3 _S484;
    if(_S483)
    {
        _S484 = normal_18;
    }
    else
    {
        _S484 = - normal_18;
    }
    hit_10.normal_2 = _S484;
    return hit_10;
}

static const float3  kOceanWaterSky_0[int(33)] = { float3(1.3330719470977783f, 4.8329548835754395f, 1.9439959526062012f), float3(1.2849639654159546f, 4.3966422080993652f, 1.8729480504989624f), float3(1.2414239645004272f, 4.0156621932983398f, 1.8045120239257812f), float3(1.2019809484481812f, 3.6814630031585693f, 1.7384079694747925f), float3(1.1662319898605347f, 3.3870730400085449f, 1.674394965171814f), float3(1.133823037147522f, 3.1267640590667725f, 1.6122620105743408f), float3(1.1044429540634155f, 2.8957939147949219f, 1.5518280267715454f), float3(1.0778219699859619f, 2.6902139186859131f, 1.4929330348968506f), float3(1.0537179708480835f, 2.5067129135131836f, 1.4354389905929565f), float3(1.0319199562072754f, 2.3424980640411377f, 1.3792200088500977f), float3(1.0122369527816772f, 2.195202112197876f, 1.3241690397262573f), float3(0.99450081586837769f, 2.0628080368041992f, 1.2701879739761353f), float3(0.97855997085571289f, 1.9435880184173584f, 1.2171909809112549f), float3(0.96427851915359497f, 1.8360559940338135f, 1.1650999784469604f), float3(0.95153367519378662f, 1.7389290332794189f, 1.1138459444046021f), float3(0.94021499156951904f, 1.6510930061340332f, 1.0633670091629028f), float3(0.93022221326828003f, 1.5715800523757935f, 1.013604998588562f), float3(0.92146408557891846f, 1.4995419979095459f, 0.96451109647750854f), float3(0.91385787725448608f, 1.434237003326416f, 0.91603738069534302f), float3(0.90732812881469727f, 1.3750120401382446f, 0.86814230680465698f), float3(0.901805579662323f, 1.3212900161743164f, 0.82078737020492554f), float3(0.89722722768783569f, 1.2725609540939331f, 0.77393770217895508f), float3(0.89353471994400024f, 1.2283740043640137f, 0.72756117582321167f), float3(0.890674889087677f, 1.188325047492981f, 0.68162840604782104f), float3(0.88859850168228149f, 1.1520539522171021f, 0.6361122727394104f), float3(0.8872603178024292f, 1.1192409992218018f, 0.59098809957504272f), float3(0.88661819696426392f, 1.0895969867706299f, 0.54623281955718994f), float3(0.88663357496261597f, 1.0628639459609985f, 0.50182527303695679f), float3(0.88727051019668579f, 1.0388079881668091f, 0.45774608850479126f), float3(0.88849562406539917f, 1.0172200202941895f, 0.41397708654403687f), float3(0.89027780294418335f, 0.99790799617767334f, 0.370501309633255f), float3(0.89258819818496704f, 0.9807010293006897f, 0.3273032009601593f), float3(0.89539998769760132f, 0.9654424786567688f, 0.28436830639839172f) };
float4 GiNearTrace_1(GiData_0 gi_15, float3 position_16, float3 normal_19, float3 direction_18, float bias_3, float voxel_13, bool gather_1, GiScreen_0 screen_5)
{
    bool far_6;
    float4 sample_4;
    float3 sampleNormal_1;
    float4 _S485 = GiNearTrace_0(gi_15, position_16, normal_19, direction_18, bias_3, voxel_13, gather_1, screen_5, far_6, sample_4, sampleNormal_1);
    return _S485;
}

BvhHit_0 BvhTraceInstances_3(float3 origin_11, float3 direction_19, float tmax_6, bool anyHit_5, uint mask_4)
{
    uint instance_5;
    BvhHit_0 _S486 = BvhTraceInstances_2(origin_11, direction_19, tmax_6, anyHit_5, mask_4, instance_5);
    return _S486;
}

static const float  kSheenAlbedo_0[int(144)] = { 1.0f, 0.62300002574920654f, 0.14679999649524689f, 0.024100000038743019f, 0.0024000001139938831f, 9.9999997473787516e-05f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.81999999284744263f, 0.28769999742507935f, 0.080399997532367706f, 0.016499999910593033f, 0.0024000001139938831f, 0.00019999999494757503f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0.64230000972747803f, 0.35490000247955322f, 0.17880000174045563f, 0.083300001919269562f, 0.035500001162290573f, 0.013500000350177288f, 0.00419999985024333f, 0.0010000000474974513f, 9.9999997473787516e-05f, 0.0f, 1.0f, 0.97850000858306885f, 0.67750000953674316f, 0.45080000162124634f, 0.28819999098777771f, 0.17900000512599945f, 0.10700000077486038f, 0.060699999332427979f, 0.031700000166893005f, 0.014399999752640724f, 0.0049000000581145287f, 0.000699999975040555f, 0.98009997606277466f, 0.83160001039505005f, 0.61779999732971191f, 0.44940000772476196f, 0.32179999351501465f, 0.22740000486373901f, 0.15729999542236328f, 0.10610000044107437f, 0.068199999630451202f, 0.040399998426437378f, 0.020500000566244125f, 0.0070000002160668373f, 0.78039997816085815f, 0.69279998540878296f, 0.53609997034072876f, 0.41150000691413879f, 0.31529998779296875f, 0.24009999632835388f, 0.18039999902248383f, 0.1339000016450882f, 0.0966000035405159f, 0.066100001335144043f, 0.041200000792741776f, 0.0210999995470047f, 0.62959998846054077f, 0.57330000400543213f, 0.45500001311302185f, 0.36250001192092896f, 0.2906000018119812f, 0.23240000009536743f, 0.18440000712871552f, 0.14560000598430634f, 0.11309999972581863f, 0.085000000894069672f, 0.060100000351667404f, 0.038100000470876694f, 0.51569998264312744f, 0.4747999906539917f, 0.38330000638961792f, 0.31400001049041748f, 0.25979998707771301f, 0.21500000357627869f, 0.17720000445842743f, 0.14630000293254852f, 0.11990000307559967f, 0.096100002527236938f, 0.074100002646446228f, 0.053399998694658279f, 0.4309999942779541f, 0.39710000157356262f, 0.32440000772476196f, 0.27140000462532043f, 0.22980000078678131f, 0.19490000605583191f, 0.16519999504089355f, 0.14100000262260437f, 0.12020000070333481f, 0.10119999945163727f, 0.083099998533725739f, 0.065200001001358032f, 0.37040001153945923f, 0.33959999680519104f, 0.28009998798370361f, 0.23790000379085541f, 0.20489999651908875f, 0.17710000276565552f, 0.15320000052452087f, 0.13410000503063202f, 0.11779999732971191f, 0.10300000011920929f, 0.088600002229213715f, 0.074100002646446228f, 0.33059999346733093f, 0.30189999938011169f, 0.25099998712539673f, 0.21559999883174896f, 0.18799999356269836f, 0.1648000031709671f, 0.14480000734329224f, 0.12909999489784241f, 0.1160999983549118f, 0.10440000146627426f, 0.093099996447563171f, 0.081699997186660767f, 0.31040000915527344f, 0.2840999960899353f, 0.23810000717639923f, 0.20640000700950623f, 0.18170000612735748f, 0.16089999675750732f, 0.14309999346733093f, 0.12939999997615814f, 0.11829999834299088f, 0.10859999805688858f, 0.099399998784065247f, 0.090199999511241913f };
static uint2 gFragmentPixel_0;

static bool gFragmentShadowMask_0;

static bool gFragmentGiNear_0;

static bool gFragmentGiSides_0 = false;

static bool gFragmentEmitters_0;

uint DebugView_0()
{
    uint _S487;
    if(Skipped_0(8U))
    {
        _S487 = 0U;
    }
    else
    {
        _S487 = gPushConstants_0.debugView_0;
    }
    return _S487;
}

static bool gLightWaterKnown_0 = false;

static float3 gLightWaterAt_0 = (float3)0.0f;

uint3 OceanPcg3d_0(uint3 v_5)
{
    uint3 _S488 = v_5 * 1664525U + 1013904223U;
    uint3 _S489 = _S488;
    _S489[int(0)] = _S489[int(0)] + _S488.y * _S488.z;
    _S489[int(1)] = _S489[int(1)] + _S489.z * _S489.x;
    _S489[int(2)] = _S489[int(2)] + _S489.x * _S489.y;
    uint3 _S490 = _S489 ^ (_S489 >> 16U);
    _S489 = _S490;
    _S489[int(0)] = _S489[int(0)] + _S490.y * _S490.z;
    _S489[int(1)] = _S489[int(1)] + _S489.z * _S489.x;
    _S489[int(2)] = _S489[int(2)] + _S489.x * _S489.y;
    return _S489;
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
    float2 at_5 = place_1 / unit_1;
    float2 skewed_0 = at_5 + (at_5.x + at_5.y) * 0.3660254180431366f;
    float2 cell_1 = floor(skewed_0);
    float2 f_0 = skewed_0 - cell_1;
    OceanTiles_0 tiles_0;
    int2 _S491 = int2(cell_1);
    tiles_0.corners_3[int(0)] = _S491;
    int2 _S492;
    if((f_0.x) >= (f_0.y))
    {
        _S492 = int2(int(1), int(0));
    }
    else
    {
        _S492 = int2(int(0), int(1));
    }
    tiles_0.corners_3[int(1)] = _S491 + _S492;
    tiles_0.corners_3[int(2)] = _S491 + int2(int(1), int(1));
    float3 weights_1;
    float3 gradientsX_1;
    float3 gradientsZ_1;
    float2 _S493 = float2(tiles_0.corners_3[0U]);
    float2 d_7 = at_5 - (_S493 - (_S493.x + _S493.y) * 0.21132487058639526f);
    float _S494 = max(1.0f - dot(d_7, d_7) / 0.42666670680046082f, 0.0f);
    weights_1[0U] = _S494 * _S494 * _S494;
    float _S495 = 0.42666670680046082f * unit_1;
    float2 gradient_0 = -6.0f * _S494 * _S494 / _S495 * d_7;
    gradientsX_1[0U] = gradient_0.x;
    gradientsZ_1[0U] = gradient_0.y;
    uint _S496 = cascade_0 + 2654435769U;
    tiles_0.offsets_0[0U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[0U]), _S496)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S497 = float2(tiles_0.corners_3[1U]);
    float2 d_8 = at_5 - (_S497 - (_S497.x + _S497.y) * 0.21132487058639526f);
    float _S498 = max(1.0f - dot(d_8, d_8) / 0.42666670680046082f, 0.0f);
    weights_1[1U] = _S498 * _S498 * _S498;
    float2 gradient_1 = -6.0f * _S498 * _S498 / _S495 * d_8;
    gradientsX_1[1U] = gradient_1.x;
    gradientsZ_1[1U] = gradient_1.y;
    tiles_0.offsets_0[1U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[1U]), _S496)).xy) >> 8U) * 5.9604644775390625e-08f;
    float2 _S499 = float2(tiles_0.corners_3[2U]);
    float2 d_9 = at_5 - (_S499 - (_S499.x + _S499.y) * 0.21132487058639526f);
    float _S500 = max(1.0f - dot(d_9, d_9) / 0.42666670680046082f, 0.0f);
    weights_1[2U] = _S500 * _S500 * _S500;
    float2 gradient_2 = -6.0f * _S500 * _S500 / _S495 * d_9;
    gradientsX_1[2U] = gradient_2.x;
    gradientsZ_1[2U] = gradient_2.y;
    tiles_0.offsets_0[2U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[2U]), _S496)).xy) >> 8U) * 5.9604644775390625e-08f;
    float n_2 = sqrt(dot(weights_1, weights_1));
    float3 _S501 = weights_1 / n_2;
    tiles_0.weights_0 = _S501;
    tiles_0.gradientsX_0 = (gradientsX_1 - _S501 * (dot(weights_1, gradientsX_1) / n_2)) / n_2;
    tiles_0.gradientsZ_0 = (gradientsZ_1 - _S501 * (dot(weights_1, gradientsZ_1) / n_2)) / n_2;
    return tiles_0;
}

static float gLightWaterDepth_0 = 0.0f;

float3 OceanSprayDisplacement_0(uint _S502, int _S503, float2 _S504, float _S505, uint _S506)
{
    float3 displacement_0;
    int _S507;
    float4 _S508;
    float _S509;
    float3 displacement_1;
    StructuredBuffer<OceanData_0 > _S510 = gSetModelInstances_gOceanData_0[_S502];
    uint _S511 = 126U + _S510[_S503].parity_0 * 4U;
    float3 _S512 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                if(0U >= _S506)
                {
                    _S507 = int(0);
                    break;
                }
                OceanWaves_0 _S513 = _S510[_S503].waves_0;
                float _S514 = _S505 * 256.0f;
                float _S515 = max(log2(_S514 / _S510[_S503].waves_0.cascadeSizes_0[0U]), 0.0f);
                OceanTiles_0 _S516 = OceanTilesAt_0(_S504, 0U, _S510[_S503].waves_0.cascadeSizes_0[0U]);
                if((_S516.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = _S516.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S511].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S513.cascadeSizes_0[0U] + _S516.offsets_0[0U], _S515).xyz;
                }
                else
                {
                    displacement_0 = _S512;
                }
                if((_S516.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S516.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S511].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S513.cascadeSizes_0[0U] + _S516.offsets_0[1U], _S515).xyz;
                }
                if((_S516.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S516.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S511].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S513.cascadeSizes_0[0U] + _S516.offsets_0[2U], _S515).xyz;
                }
                _S507 = int(2);
                _S508 = _S513.cascadeSizes_0;
                _S509 = _S514;
                break;
            }
            if(_S507 != int(2))
            {
                break;
            }
            _S507 = int(1);
            break;
        }
        if(_S507 != int(1))
        {
            displacement_0 = _S512;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(1U >= _S506)
                {
                    _S507 = int(0);
                    displacement_1 = displacement_0;
                    break;
                }
                float4 _S517 = _S508;
                float _S518 = max(log2(_S509 / _S508[1U]), 0.0f);
                OceanTiles_0 _S519 = OceanTilesAt_0(_S504, 1U, _S508[1U]);
                if((_S519.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S519.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S511 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S517[1U] + _S519.offsets_0[0U], _S518).xyz;
                }
                if((_S519.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S519.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S511 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S517[1U] + _S519.offsets_0[1U], _S518).xyz;
                }
                if((_S519.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S519.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S511 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S517[1U] + _S519.offsets_0[2U], _S518).xyz;
                }
                _S507 = int(2);
                displacement_1 = _S512;
                break;
            }
            if(_S507 != int(2))
            {
                break;
            }
            _S507 = int(1);
            break;
        }
        if(_S507 != int(1))
        {
            displacement_0 = displacement_1;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(2U >= _S506)
                {
                    _S507 = int(0);
                    displacement_1 = displacement_0;
                    break;
                }
                float4 _S520 = _S508;
                float _S521 = max(log2(_S509 / _S508[2U]), 0.0f);
                OceanTiles_0 _S522 = OceanTilesAt_0(_S504, 2U, _S508[2U]);
                if((_S522.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S522.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S511 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S520[2U] + _S522.offsets_0[0U], _S521).xyz;
                }
                if((_S522.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S522.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S511 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S520[2U] + _S522.offsets_0[1U], _S521).xyz;
                }
                if((_S522.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S522.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S511 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S520[2U] + _S522.offsets_0[2U], _S521).xyz;
                }
                _S507 = int(2);
                break;
            }
            if(_S507 != int(2))
            {
                break;
            }
            _S507 = int(1);
            break;
        }
        if(_S507 != int(1))
        {
            displacement_0 = displacement_1;
            break;
        }
        for(;;)
        {
            for(;;)
            {
                if(3U >= _S506)
                {
                    _S507 = int(0);
                    displacement_1 = displacement_0;
                    break;
                }
                float4 _S523 = _S508;
                float _S524 = max(log2(_S509 / _S508[3U]), 0.0f);
                OceanTiles_0 _S525 = OceanTilesAt_0(_S504, 3U, _S508[3U]);
                if((_S525.weights_0[0U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S525.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S511 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S523[3U] + _S525.offsets_0[0U], _S524).xyz;
                }
                if((_S525.weights_0[1U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S525.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S511 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S523[3U] + _S525.offsets_0[1U], _S524).xyz;
                }
                if((_S525.weights_0[2U]) > 0.0f)
                {
                    displacement_0 = displacement_0 + _S525.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S511 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S504 / _S523[3U] + _S525.offsets_0[2U], _S524).xyz;
                }
                _S507 = int(2);
                break;
            }
            if(_S507 != int(2))
            {
                break;
            }
            _S507 = int(1);
            break;
        }
        if(_S507 != int(1))
        {
            displacement_0 = displacement_1;
            break;
        }
        break;
    }
    return displacement_0;
}

float OceanDepthAt_0(uint _S526, int _S527, float3 _S528, bool _S529)
{
    StructuredBuffer<OceanData_0 > _S530 = gSetModelInstances_gOceanData_0[_S526];
    float metersPerUnit_2 = gPushConstants_0.metersPerUnit_0;
    float depth_5 = (_S530[_S527].surface_0.x - _S528.y) * gPushConstants_0.metersPerUnit_0;
    bool _S531;
    if(_S529)
    {
        _S531 = (abs(depth_5)) < (_S530[_S527].seaHeight_0);
    }
    else
    {
        _S531 = false;
    }
    float depth_6;
    if(_S531)
    {
        float2 over_0 = _S528.xz * metersPerUnit_2;
        depth_6 = depth_5 + OceanSprayDisplacement_0(_S526, _S527, over_0 - OceanSprayDisplacement_0(_S526, _S527, over_0 - OceanSprayDisplacement_0(_S526, _S527, over_0, 0.0f, 2U).xz, 0.0f, 2U).xz, 0.0f, 4U).y * saturate(2.0f - 2.0f * abs(depth_5) / _S530[_S527].seaHeight_0);
    }
    else
    {
        depth_6 = depth_5;
    }
    return depth_6;
}

void LightWaterAt_0(float3 position_17)
{
    if(Skipped_0(4096U))
    {
        return;
    }
    uint _S532 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {
        return;
    }
    gLightWaterKnown_0 = true;
    gLightWaterAt_0 = position_17;
    gLightWaterDepth_0 = OceanDepthAt_0(_S532, int(0), position_17, true);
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

float2 OceanFoamNoise_0(float2 at_6, uint seed_3, float swirl_0, uint timeSteps_2, float timeRest_2)
{
    float2 cell_2 = floor(at_6);
    float2 local_0 = at_6 - cell_2;
    int2 _S533 = int2(cell_2);
    float2 blend_1 = local_0 * local_0 * local_0 * (local_0 * (local_0 * 6.0f - 15.0f) + 10.0f);
    float2  values_0[int(4)];
    uint3 hash_3 = OceanPcg3d_0(uint3(asuint(_S533), seed_3));
    float2 angles_0 = float2((hash_3.xy) >> 8U) * 3.74507038714000373e-07f;
    bool _S534 = swirl_0 > 0.0f;
    float _S535;
    float2 angles_1;
    if(_S534)
    {
        float rate_0 = swirl_0 * (float((hash_3.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_0 < 0.0f)
        {
            _S535 = -2.0f;
        }
        else
        {
            _S535 = 2.0f;
        }
        angles_1 = angles_0 + _S535 * 3.1415927410125732f * OceanPhase_0(abs(rate_0), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_0;
    }
    float _S536 = angles_1.x;
    float _S537 = angles_1.y;
    values_0[0U] = float2(dot(float2(cos(_S536), sin(_S536)), local_0), dot(float2(cos(_S537), sin(_S537)), local_0));
    int2 offset_3 = int2(int(1), int(0));
    uint3 hash_4 = OceanPcg3d_0(uint3(asuint(_S533 + offset_3), seed_3));
    float2 angles_2 = float2((hash_4.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S534)
    {
        float rate_1 = swirl_0 * (float((hash_4.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_1 < 0.0f)
        {
            _S535 = -2.0f;
        }
        else
        {
            _S535 = 2.0f;
        }
        angles_1 = angles_2 + _S535 * 3.1415927410125732f * OceanPhase_0(abs(rate_1), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_2;
    }
    float2 toward_0 = local_0 - float2(offset_3);
    float _S538 = angles_1.x;
    float _S539 = angles_1.y;
    values_0[1U] = float2(dot(float2(cos(_S538), sin(_S538)), toward_0), dot(float2(cos(_S539), sin(_S539)), toward_0));
    int2 offset_4 = int2(int(0), int(1));
    uint3 hash_5 = OceanPcg3d_0(uint3(asuint(_S533 + offset_4), seed_3));
    float2 angles_3 = float2((hash_5.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S534)
    {
        float rate_2 = swirl_0 * (float((hash_5.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_2 < 0.0f)
        {
            _S535 = -2.0f;
        }
        else
        {
            _S535 = 2.0f;
        }
        angles_1 = angles_3 + _S535 * 3.1415927410125732f * OceanPhase_0(abs(rate_2), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_3;
    }
    float2 toward_1 = local_0 - float2(offset_4);
    float _S540 = angles_1.x;
    float _S541 = angles_1.y;
    values_0[2U] = float2(dot(float2(cos(_S540), sin(_S540)), toward_1), dot(float2(cos(_S541), sin(_S541)), toward_1));
    int2 offset_5 = int2(int(1), int(1));
    uint3 hash_6 = OceanPcg3d_0(uint3(asuint(_S533 + offset_5), seed_3));
    float2 angles_4 = float2((hash_6.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S534)
    {
        float rate_3 = swirl_0 * (float((hash_6.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_3 < 0.0f)
        {
            _S535 = -2.0f;
        }
        else
        {
            _S535 = 2.0f;
        }
        angles_1 = angles_4 + _S535 * 3.1415927410125732f * OceanPhase_0(abs(rate_3), timeSteps_2, timeRest_2);
    }
    else
    {
        angles_1 = angles_4;
    }
    float2 toward_2 = local_0 - float2(offset_5);
    float _S542 = angles_1.x;
    float _S543 = angles_1.y;
    values_0[3U] = float2(dot(float2(cos(_S542), sin(_S542)), toward_2), dot(float2(cos(_S543), sin(_S543)), toward_2));
    float2 _S544 = (float2)blend_1.x;
    return lerp(lerp(values_0[int(0)], values_0[int(1)], _S544), lerp(values_0[int(2)], values_0[int(3)], _S544), (float2)blend_1.y);
}

float2 OceanFoamNoise_1(float2 at_7, uint seed_4)
{
    return OceanFoamNoise_0(at_7, seed_4, 0.0f, 0U, 0.0f);
}

float2 OceanFoamRagged_0(float2 place_2)
{
    float _S545 = place_2.x;
    float _S546 = place_2.y;
    return place_2 + 0.40000000596046448f * (OceanFoamNoise_1(place_2, 24U) + OceanFoamNoise_1(3.0f * float2(0.80000001192092896f * _S545 - 0.60000002384185791f * _S546, 0.60000002384185791f * _S545 + 0.80000001192092896f * _S546), 25U) / 3.0f);
}

float2 OceanFoamRaggedTexels_0(float2 place_3, float texel_0, uint cascade_1)
{
    float cell_3 = 1.2000000476837158f * texel_0;
    if(cell_3 <= 3.0f)
    {
        return (float2)0.0f;
    }
    float _S547 = place_3.x;
    float _S548 = place_3.y;
    return texel_0 * OceanFoamNoise_1(float2(0.80000001192092896f * _S547 - 0.60000002384185791f * _S548, 0.60000002384185791f * _S547 + 0.80000001192092896f * _S548) / cell_3, 48U + cascade_1);
}

float4 OceanCatmullRom_0(Texture2D<float4 > image_0, SamplerState wrap_0, float2 uv_3)
{
    float2 position_18 = frac(uv_3) * 256.0f;
    float2 center_0 = floor(position_18 - 0.5f) + 0.5f;
    float2 f_1 = position_18 - center_0;
    float2 _S549 = 0.5f * f_1;
    float2 w0_0 = f_1 * (-0.5f + f_1 * (1.0f - _S549));
    float2 _S550 = f_1 * f_1;
    float2 _S551 = 1.5f * f_1;
    float2 w2_0 = f_1 * (0.5f + f_1 * (2.0f - _S551));
    float2 w3_0 = _S550 * (-0.5f + _S549);
    float2 w12_0 = 1.0f + _S550 * (-2.5f + _S551) + w2_0;
    float2 at0_0 = (center_0 - 1.0f) / 256.0f;
    float2 at12_0 = (center_0 + w2_0 / w12_0) / 256.0f;
    float2 at3_0 = (center_0 + 2.0f) / 256.0f;
    float _S552 = at12_0.x;
    float _S553 = w12_0.x;
    float _S554 = _S553 * w0_0.y;
    float _S555 = at12_0.y;
    float _S556 = w12_0.y;
    float _S557 = w0_0.x * _S556;
    float _S558 = _S553 * _S556;
    float _S559 = w3_0.x * _S556;
    float _S560 = _S553 * w3_0.y;
    return (image_0.SampleLevel(wrap_0, float2(_S552, at0_0.y), 0.0f) * _S554 + image_0.SampleLevel(wrap_0, float2(at0_0.x, _S555), 0.0f) * _S557 + image_0.SampleLevel(wrap_0, at12_0, 0.0f) * _S558 + image_0.SampleLevel(wrap_0, float2(at3_0.x, _S555), 0.0f) * _S559 + image_0.SampleLevel(wrap_0, float2(_S552, at3_0.y), 0.0f) * _S560) / (_S554 + _S557 + _S558 + _S559 + _S560);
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
    uint _S561 = 134U + cascade_2;
    float4 slopes_1 = gSetGlobalTextures_gTextures_0[_S561].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S562 = 138U + cascade_2;
    float4 moments_0 = gSetGlobalTextures_gTextures_0[_S562].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    float _S563 = slopes_1.x;
    float _S564 = slopes_1.y;
    copy_0.covariance_0 = texels_0 * float3(max(moments_0.x - _S563 * _S563, 0.0f), max(moments_0.y - _S564 * _S564, 0.0f), moments_0.z - _S563 * _S564);
    copy_0.across_3 = (float4)0.0f;
    if(texels_0 < 1.0f)
    {
        float2 _S565 = float2(0.001953125f, 0.0f);
        float2 alongX_0 = gSetGlobalTextures_gTextures_0[_S561].SampleLevel(wrap_1, uv_4 + _S565, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S561].SampleLevel(wrap_1, uv_4 - _S565, 0.0f).xy;
        float2 _S566 = float2(0.0f, 0.001953125f);
        float2 alongZ_0 = gSetGlobalTextures_gTextures_0[_S561].SampleLevel(wrap_1, uv_4 + _S566, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S561].SampleLevel(wrap_1, uv_4 - _S566, 0.0f).xy;
        float2 sideX_0 = dx_0 * 256.0f / max(length(dx_0) * 256.0f, 1.0f);
        float2 sideY_0 = dy_0 * 256.0f / max(length(dy_0) * 256.0f, 1.0f);
        copy_0.across_3 = sqrt(1.0f - texels_0) * float4(alongX_0 * sideX_0.x + alongZ_0 * sideX_0.y, alongX_0 * sideY_0.x + alongZ_0 * sideY_0.y);
    }
    copy_0.slopes_0 = slopes_1;
    float _S567 = moments_0.w;
    copy_0.dxz_0 = _S567;
    if(smooth_0 > 0.0f)
    {
        copy_0.slopes_0 = lerp(slopes_1, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S561], wrap_1, uv_4), (float4)smooth_0);
        copy_0.dxz_0 = lerp(_S567, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S562], wrap_1, uv_4).w, smooth_0);
    }
    return copy_0;
}

float4 OceanTileSlopes_0(float3 displacement_3, float2 gradient_3, out float dxz_1)
{
    float _S568 = displacement_3.x;
    float _S569 = gradient_3.y;
    float _S570 = displacement_3.z;
    float _S571 = gradient_3.x;
    dxz_1 = 0.5f * (_S568 * _S569 + _S570 * _S571);
    return float4(displacement_3.y * gradient_3, _S568 * _S571, _S570 * _S569);
}

float OceanJacobian_0(float3 derivatives_0)
{
    float _S572 = derivatives_0.z;
    return (1.0f + derivatives_0.x) * (1.0f + derivatives_0.y) - _S572 * _S572;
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
    float _S573;
    if(x_3 < 0.0f)
    {
        _S573 = tail_0;
    }
    else
    {
        _S573 = 1.0f - tail_0;
    }
    return _S573;
}

float OceanNormalPdf_0(float x_4)
{
    return 0.39894229173660278f * exp(-0.5f * x_4 * x_4);
}

float2 OceanWhitecapShares_0(float threshold_0, float variance_0)
{
    float _S574 = max(variance_0, 9.99999993922529029e-09f);
    float s_1 = sqrt(_S574);
    if(threshold_0 <= 0.0f)
    {
        float tails_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S574) * 0.57735025882720947f;
        return float2(tails_0, (threshold_0 - 0.25f * _S574) * tails_0);
    }
    float r_7 = sqrt(threshold_0);
    float a_2 = (-2.0f * r_7 - 2.0f) / s_1;
    float _S575 = 2.0f * r_7;
    float b_3 = (_S575 - 2.0f) / s_1;
    float inside_1 = OceanNormalCdf_0(b_3) - OceanNormalCdf_0(a_2);
    float _S576 = r_7 + 1.0f;
    float left_2 = 0.5f * OceanErfcScaled_0((_S575 + 0.66666668653488159f) * 1.7320507764816284f / s_1 * 0.70710676908493042f) * exp(-2.0f * _S576 * _S576 / _S574);
    float upper_0 = (_S575 - 0.66666668653488159f) * 1.7320507764816284f / s_1;
    float right_0;
    if(upper_0 >= 0.0f)
    {
        float _S577 = r_7 - 1.0f;
        right_0 = 0.5f * OceanErfcScaled_0(upper_0 * 0.70710676908493042f) * exp(-2.0f * _S577 * _S577 / _S574);
    }
    else
    {
        right_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S574) * (1.0f - 0.5f * OceanErfcScaled_0(- upper_0 * 0.70710676908493042f) * exp(-0.5f * upper_0 * upper_0));
    }
    float tails_1 = (left_2 + right_0) * 0.57735025882720947f;
    return float2(saturate(inside_1 + tails_1), inside_1 + 0.5f * s_1 * ((1.0f - r_7) * OceanNormalPdf_0(a_2) - (1.0f + r_7) * OceanNormalPdf_0(b_3)) + (threshold_0 - 0.25f * _S574) * tails_1);
}

float OceanWhitecaps_0(float threshold_1, float jacobian_0, float variance_1)
{
    if(jacobian_0 <= 0.05000000074505806f)
    {
        float _S578;
        if(jacobian_0 < threshold_1)
        {
            _S578 = 1.0f;
        }
        else
        {
            _S578 = 0.0f;
        }
        return _S578;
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
    float _S579 = covariance_1.x;
    float _S580 = covariance_1.y;
    float mean_1 = 0.5f * (_S579 + _S580);
    float difference_0 = 0.5f * (_S579 - _S580);
    float _S581 = covariance_1.z;
    float spread_0 = sqrt(difference_0 * difference_0 + _S581 * _S581);
    float _S582 = min(sqrt(2.0f * (mean_1 + spread_0)), 1.0f);
    float _S583 = min(sqrt(2.0f * max(mean_1 - spread_0, 0.0f)), 1.0f);
    float2 along_3;
    if(difference_0 >= 0.0f)
    {
        along_3 = float2(difference_0 + spread_0, _S581);
    }
    else
    {
        along_3 = float2(_S581, spread_0 - difference_0);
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
    if(_S583 < 1.0f)
    {
        strength_0 = sqrt(saturate((_S582 - _S583) / (1.0f - _S583)));
    }
    else
    {
        strength_0 = 0.0f;
    }
    return float4(sqrt(_S583), strength_0, along_3);
}

float OceanNormalQuantile_0(float p_1)
{
    return 4.9099998474121094f * (pow(p_1, 0.14000000059604645f) - pow(1.0f - p_1, 0.14000000059604645f));
}

float OceanFoamGathered_0(float share_8, float3 crests_0)
{
    bool _S584;
    if(share_8 <= 0.0010000000474974513f)
    {
        _S584 = true;
    }
    else
    {
        _S584 = share_8 >= 0.99900001287460327f;
    }
    if(_S584)
    {
        return share_8;
    }
    float thick_0 = smoothstep(0.05000000074505806f, 0.15000000596046448f, share_8);
    float _S585 = thick_0 * thick_0;
    float3 _S586 = crests_0 * float3(thick_0, _S585, _S585);
    return OceanNormalCdf_0((OceanNormalQuantile_0(share_8) * sqrt(1.0f + _S586.z) - _S586.x) / sqrt(1.0f + _S586.y));
}

float2 OceanFoamDetail_0(float2 at_8, float footprint_0)
{
    float2 _S587 = at_8 / 0.60000002384185791f;
    float _S588 = 4.0f * footprint_0;
    float kept_6 = saturate(2.0f - _S588 / 0.60000002384185791f);
    float sum_1;
    if(kept_6 > 0.0f)
    {
        sum_1 = kept_6 * OceanFoamNoise_1(_S587, 32U).x;
    }
    else
    {
        sum_1 = 0.0f;
    }
    float _S589 = 1.0f - kept_6 * kept_6;
    float _S590 = _S587.x;
    float _S591 = _S587.y;
    float2 _S592 = 2.130000114440918f * float2(0.80000001192092896f * _S590 - 0.60000002384185791f * _S591, 0.60000002384185791f * _S590 + 0.80000001192092896f * _S591);
    float kept_7 = saturate(2.0f - _S588 / 0.28169015049934387f);
    if(kept_7 > 0.0f)
    {
        sum_1 = sum_1 + kept_7 * 0.80000001192092896f * OceanFoamNoise_1(_S592, 33U).x;
    }
    float faded_0 = _S589 + (1.0f - kept_7 * kept_7) * 0.80000001192092896f * 0.80000001192092896f;
    float _S593 = _S592.x;
    float _S594 = _S592.y;
    float2 _S595 = 2.130000114440918f * float2(0.80000001192092896f * _S593 - 0.60000002384185791f * _S594, 0.60000002384185791f * _S593 + 0.80000001192092896f * _S594);
    float kept_8 = saturate(2.0f - _S588 / 0.1322488933801651f);
    if(kept_8 > 0.0f)
    {
        sum_1 = sum_1 + kept_8 * 0.64000004529953003f * OceanFoamNoise_1(_S595, 34U).x;
    }
    float faded_1 = faded_0 + (1.0f - kept_8 * kept_8) * 0.64000004529953003f * 0.64000004529953003f;
    float _S596 = _S595.x;
    float _S597 = _S595.y;
    float2 _S598 = 2.130000114440918f * float2(0.80000001192092896f * _S596 - 0.60000002384185791f * _S597, 0.60000002384185791f * _S596 + 0.80000001192092896f * _S597);
    float kept_9 = saturate(2.0f - _S588 / 0.062088679522275925f);
    if(kept_9 > 0.0f)
    {
        sum_1 = sum_1 + kept_9 * 0.51200002431869507f * OceanFoamNoise_1(_S598, 35U).x;
    }
    float faded_2 = faded_1 + (1.0f - kept_9 * kept_9) * 0.51200002431869507f * 0.51200002431869507f;
    float _S599 = _S598.x;
    float _S600 = _S598.y;
    float2 _S601 = 2.130000114440918f * float2(0.80000001192092896f * _S599 - 0.60000002384185791f * _S600, 0.60000002384185791f * _S599 + 0.80000001192092896f * _S600);
    float kept_10 = saturate(2.0f - _S588 / 0.029149612411856651f);
    if(kept_10 > 0.0f)
    {
        sum_1 = sum_1 + kept_10 * 0.40960001945495605f * OceanFoamNoise_1(_S601, 36U).x;
    }
    float faded_3 = faded_2 + (1.0f - kept_10 * kept_10) * 0.40960001945495605f * 0.40960001945495605f;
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

float OceanLace_0(float2 at_9, float2 detail_1, float share_10, float2 look_0, float footprint_1, float drawn_1, uint timeSteps_3, float timeRest_3)
{
    float2 _S602 = at_9;
    if(share_10 <= 0.0f)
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
        float2 bends_0 = float2(_S602.x / 5.0f, _S602.y) / 1.1000000238418579f;
        _S602[int(1)] = _S602[int(1)] + 0.80000001192092896f * look_0.y * drawn_1 * (OceanFoamNoise_1(bends_0, 26U).x + OceanFoamNoise_1(3.0f * bends_0, 27U).x / 3.0f);
        float2 _S603 = float2(_S602.x / 6.0f, _S602.y);
        _S602[int(0)] = _S602[int(0)] / (1.0f + 20.0f * drawn_1);
        float _S604 = 4.0f * footprint_1;
        float kept_11 = saturate(2.0f - _S604 / 1.1000000238418579f);
        float sum_2;
        if(kept_11 > 0.0f)
        {
            sum_2 = kept_11 * OceanFoamNoise_0(_S603 / 1.1000000238418579f, 28U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        else
        {
            sum_2 = 0.0f;
        }
        float _S605 = 1.0f - kept_11 * kept_11;
        float kept_12 = saturate(2.0f - _S604 / 0.34999999403953552f);
        if(kept_12 > 0.0f)
        {
            sum_2 = sum_2 + kept_12 * 0.80000001192092896f * OceanFoamNoise_0(_S603 / 0.34999999403953552f, 29U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;
        }
        float faded_4 = _S605 + (1.0f - kept_12 * kept_12) * 0.80000001192092896f * 0.80000001192092896f;
        float gathered_0 = 0.80000001192092896f * drawn_1;
        float _S606 = 1.0f - gathered_0;
        float _S607 = gathered_0 * (OceanFoamDetailVariance_0() / 0.076303452253341675f);
        patches_0 = float2(sqrt(_S606) * detail_1.x + sqrt(_S607) * sum_2, _S606 * detail_1.y + _S607 * faded_4 * 0.21570000052452087f * 0.21570000052452087f);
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
    float _S608 = all_0 * densest_0;
    float _S609 = clamp(share_10 / _S608, 1.0f, 2.0f);
    float _S610 = look_0.x * (0.5f + 3.0f * drawn_1 * (1.0f - saturate(share_10 / _S608)));
    float2 cells_0 = _S602 / 0.69999998807907104f;
    float _S611 = look_0.y * lerp(0.80000001192092896f, 0.30000001192092896f, drawn_1);
    float _S612 = 0.60000002384185791f * detail_1.x;
    float noise_0 = abs(OceanFoamNoise_0(cells_0 + _S611 * OceanFoamNoise_0(cells_0, 16U, 0.80000001192092896f, timeSteps_3, timeRest_3), 40U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S612);
    float halfWidth_0 = 0.5f * widths_0[0U] * 1.3142857551574707f * _S609;
    float _S613 = _S610 * _S610;
    float _S614 = 0.25f * footprint_1 * footprint_1;
    float _S615 = max(sqrt(_S613 * halfWidth_0 * halfWidth_0 + _S614 * 1.3142857551574707f * 1.3142857551574707f), 9.99999997475242708e-07f);
    float _S616 = 4.0f * footprint_1;
    float2 cells_1 = _S602 / 0.25f;
    float noise_1 = abs(OceanFoamNoise_0(cells_1 + _S611 * OceanFoamNoise_0(cells_1, 17U, 0.80000001192092896f, timeSteps_3, timeRest_3), 41U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S612);
    float halfWidth_1 = 0.5f * widths_0[1U] * 3.6800000667572021f * _S609;
    float _S617 = max(sqrt(_S613 * halfWidth_1 * halfWidth_1 + _S614 * 3.6800000667572021f * 3.6800000667572021f), 9.99999997475242708e-07f);
    return patch_0 * (1.0f - (1.0f - saturate(lerp(threads_0[0U] * _S609, OceanNormalCdf_0((halfWidth_0 - noise_0) / _S615) - OceanNormalCdf_0((- halfWidth_0 - noise_0) / _S615), saturate(2.0f - _S616 / 0.69999998807907104f)))) * (1.0f - saturate(lerp(threads_0[1U] * _S609, OceanNormalCdf_0((halfWidth_1 - noise_1) / _S617) - OceanNormalCdf_0((- halfWidth_1 - noise_1) / _S617), saturate(2.0f - _S616 / 0.25f)))));
}

float OceanFoam_0(float2 place_5, float2 wind_1, float scale_4, float dense_0, float lace_0, float streaks_0, float2 look_1, float footprint_2, uint timeSteps_4, float timeRest_4)
{
    bool _S618;
    if(dense_0 <= 0.0f)
    {
        _S618 = lace_0 <= 0.0f;
    }
    else
    {
        _S618 = false;
    }
    if(_S618)
    {
        _S618 = streaks_0 <= 0.0f;
    }
    else
    {
        _S618 = false;
    }
    if(_S618)
    {
        return 0.0f;
    }
    float2 at_10 = float2(dot(place_5, wind_1) / 1.5f, wind_1.x * place_5.y - wind_1.y * place_5.x) / scale_4;
    float _S619 = footprint_2 / scale_4;
    float2 detail_2 = OceanFoamDetail_0(at_10, _S619);
    float bare_0 = (1.0f - OceanFoamDissolve_0(dense_0, detail_2)) * (1.0f - 0.69999998807907104f * OceanLace_0(at_10, detail_2, lace_0, look_1, _S619, 0.0f, timeSteps_4, timeRest_4));
    float bare_1;
    if(streaks_0 > 0.0f)
    {
        bare_1 = bare_0 * (1.0f - 0.69999998807907104f * OceanLace_0(at_10, detail_2, streaks_0, look_1, _S619, 1.0f, timeSteps_4, timeRest_4));
    }
    else
    {
        bare_1 = bare_0;
    }
    return 1.0f - bare_1;
}

struct OceanPixel_0
{
    float3 normal_20;
    float roughness_8;
    float anisotropy_1;
    float2 along_4;
    float foam_0;
    float bubbles_0;
    float3 up_0;
    float wide_0;
};

bool OceanBreaks_0(uint _S620, int _S621, uint _S622)
{
    StructuredBuffer<OceanData_0 > _S623 = gSetModelInstances_gOceanData_0[_S620];
    bool _S624;
    if(_S622 < 3U)
    {
        _S624 = (_S623[_S621].waves_0.bandLow_0[_S622]) < (_S623[_S621].whitecapWaveNumber_0);
    }
    else
    {
        _S624 = false;
    }
    return _S624;
}

uint OceanWhitecapCut_0(uint _S625, int _S626)
{
    StructuredBuffer<OceanData_0 > _S627 = gSetModelInstances_gOceanData_0[_S625];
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
        bool _S628;
        if(OceanBreaks_0(_S625, _S626, cascade_3))
        {
            _S628 = (_S627[_S626].whitecapWaveNumber_0) < (_S627[_S626].waves_0.bandHigh_0[cascade_3]);
        }
        else
        {
            _S628 = false;
        }
        if(_S628)
        {
            return cascade_3;
        }
        cascade_3 = cascade_3 + 1U;
    }
    return 4U;
}

OceanPixel_0 OceanPixelAt_0(float2 place_6)
{
    float4 _S629;
    float2 _S630;
    float2 _S631;
    float2 _S632;
    float2 _S633;
    float2 _S634;
    float _S635;
    float4 _S636;
    float2 raggedTexels_0;
    float3 _S637;
    float2 shorter_0;
    bool _S638;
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
    float _S639;
    float _S640;
    float _S641;
    float _S642;
    float _S643;
    float3 _S644;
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
    uint frameIndex_4 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S662 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float4 derivatives_1 = FirstTexCoordDerivatives_0(place_6) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0)));
    float4 _S663 = (float4)0.0f;
    OceanWaves_0 _S664 = _S662[int(0)].waves_0;
    float2 wind_2 = _S662[int(0)].waves_0.wind_0.xy;
    float4 _S665 = _S662[int(0)].surface_0;
    float _S666 = _S662[int(0)].surface_0.z;
    float _S667 = _S662[int(0)].surface_0.w;
    float _S668 = wind_2.x;
    float _S669 = wind_2.y;
    float3 _S670 = 0.5f * _S666 * (1.0f - _S667) * float3(1.0f, 1.0f, 0.0f) + _S666 * _S667 * float3(_S668 * _S668, _S669 * _S669, _S668 * _S669);
    float2 _S671 = (float2)0.0f;
    float _S672 = max(OceanFoamDrawn_0(_S662[int(0)].waves_0.wind_0.z), _S662[int(0)].foamTrailStreaks_0);
    float2 raggedTexels_1 = OceanFoamRagged_0(place_6);
    uint _S673 = 126U + _S662[int(0)].parity_0 * 4U;
    uint _S674 = OceanWhitecapCut_0(gPushConstants_0.frameIndex_0, int(0));
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S629 = _S664.cascadeSizes_0;
                float2 _S675 = place_6 / _S664.cascadeSizes_0[0U];
                float2 _S676 = derivatives_1.xy;
                _S630 = _S676;
                float2 dx_1 = _S676 / _S664.cascadeSizes_0[0U];
                float2 _S677 = derivatives_1.zw;
                _S631 = _S677;
                float2 dy_1 = _S677 / _S664.cascadeSizes_0[0U];
                float wide_1 = sqrt(max(dot(dx_1, dx_1), dot(dy_1, dy_1))) * 256.0f;
                float _S678 = saturate(wide_1 - 1.0f);
                float _S679 = saturate(2.0f - 2.0f * wide_1);
                OceanTiles_0 _S680 = OceanTilesAt_0(place_6, 0U, _S664.cascadeSizes_0[0U]);
                bool _S681 = OceanBreaks_0(frameIndex_4, int(0), 0U);
                float2 alongStill_0 = wind_2 * 0.0078125f;
                _S632 = alongStill_0;
                float2 _S682 = float2(- _S669, _S668);
                _S633 = _S682;
                float2 acrossStill_0 = _S682 / 256.0f;
                float longer_0 = 1.0f + 5.0f * _S672;
                float2 _S683 = alongStill_0 * longer_0;
                _S634 = _S683;
                float _S684 = sqrt(longer_0);
                _S635 = _S684;
                float2 _S685 = acrossStill_0 / _S684;
                float4 _S686 = _S662[int(0)].breakingSpeeds_0;
                _S636 = _S662[int(0)].breakingSpeeds_0;
                float2 _S687 = wind_2 * (0.62831854820251465f * _S662[int(0)].breakingSpeeds_0[0U] * _S662[int(0)].breakingSpeeds_0[0U] / (9.8100004196166992f * _S664.cascadeSizes_0[0U]));
                if(_S681)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S664.cascadeSizes_0[0U] / 256.0f, 0U) - wind_2 * (_S662[int(0)].breakLead_0 * _S686[0U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S688 = dx_1 * max(1.0f, 0.00390625f / max(length(dx_1), 9.999999960041972e-13f));
                float2 _S689 = dy_1 * max(1.0f, 0.00390625f / max(length(dy_1), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S637 = _S680.weights_0;
                            if((_S680.weights_0[0U]) <= 0.0f)
                            {
                                slopes_3 = _S663;
                                dxz_3 = 0.0f;
                                covariance_2 = _S670;
                                slopesAcross_0 = _S663;
                                shorter_0 = _S671;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            float2 _S690 = _S675 + _S680.offsets_0[0U];
                            OceanPixelCopy_0 copy_1 = OceanPixelCopyAt_0(_S673, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S690, dx_1, dy_1, _S678, _S679);
                            float4 _S691 = _S680.weights_0[0U] * copy_1.slopes_0;
                            float tileDxz_0;
                            float4 _S692 = OceanTileSlopes_0(copy_1.displacement_2.xyz, float2(_S680.gradientsX_0[0U], _S680.gradientsZ_0[0U]), tileDxz_0);
                            float4 _S693 = _S691 + _S692;
                            float _S694 = _S680.weights_0[0U] * copy_1.dxz_0 + tileDxz_0;
                            float _S695 = _S680.weights_0[0U] * _S680.weights_0[0U];
                            float3 covariance_3 = _S670 + _S695 * copy_1.covariance_0;
                            float4 _S696 = _S680.weights_0[0U] * copy_1.across_3;
                            if(!_S681)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 0U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_0 = float2(copy_1.slopes_0.z + copy_1.slopes_0.w, copy_1.displacement_2.w);
                                if(_S681)
                                {
                                    float4 longer_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S690, dx_1, dy_1);
                                    float _S697 = longer_1.x + longer_1.y;
                                    float2 _S698 = divergence_0 - float2(_S697, longer_1.w);
                                    divergence_0 = _S698;
                                    divergence_0[int(1)] = divergence_0[int(1)] - 2.0f * _S697 * _S698.x;
                                }
                                shorter_0 = float2(_S680.weights_0[0U] * divergence_0.x, _S695 * max(divergence_0.y - divergence_0.x * divergence_0.x, 0.0f));
                            }
                            else
                            {
                                shorter_0 = _S671;
                            }
                            if(_S681)
                            {
                                float2 at_11 = raggedTexels_0 / _S664.cascadeSizes_0[0U] + _S680.offsets_0[0U];
                                bool _S699 = 0U == _S674;
                                if(_S699)
                                {
                                    slopes_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S688, _S689);
                                }
                                else
                                {
                                    slopes_3 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S688, _S689).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S688, _S689).w, gSetGlobalTextures_gTextures_0[_S673].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, _S688, _S689).w);
                                }
                                float divergence_1 = slopes_3.x + slopes_3.y;
                                float _S700 = max(slopes_3.w - divergence_1 * divergence_1, 0.0f);
                                float _S701 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_0 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(slopes_3.xyz), _S700);
                                if(_S699)
                                {
                                    covariance_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11 + _S687, _S688, _S689).xyz;
                                }
                                else
                                {
                                    float2 _S702 = at_11 + _S687;
                                    covariance_2 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S702, _S688, _S689).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S702, _S688, _S689).w);
                                }
                                float front_0 = whitecap_0 * (1.0f - OceanWhitecaps_0(_S701, OceanJacobian_0(covariance_2), _S700));
                                float4 plain_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1, dy_1);
                                float fresh_0 = plain_0.z;
                                float2 spread_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + _S683 * 2.0f, dy_1 + _S685 * 2.0f).xy;
                                float old_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + _S683 * 6.0f, dy_1 + _S685 * 6.0f).w;
                                float _S703 = plain_0.x - fresh_0;
                                float _S704 = 1.0f - _S672;
                                float wake_0 = fresh_0 + _S703 * _S704;
                                float _S705 = _S695 * (1.0f - (1.0f - (front_0 + 0.69999998807907104f * (whitecap_0 - front_0))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_0));
                                float _S706 = spread_1.y;
                                float _S707 = _S695 * saturate(0.30000001192092896f * wake_0 + _S704 * (_S706 + old_0));
                                float _S708 = _S695 * saturate(_S672 * (_S703 + _S706 + old_0));
                                float _S709 = _S695 * max(whitecap_0, fresh_0);
                                float _S710 = spread_1.x;
                                if(_S672 > 0.0f)
                                {
                                    dxz_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_11, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    dxz_3 = _S710;
                                }
                                float _S711 = _S695 * max(whitecap_0 * whitecap_0, dxz_3 * dxz_3);
                                dxz_3 = _S705;
                                dense_1 = _S707;
                                lace_1 = _S708;
                                streaks_1 = _S709;
                                newest_0 = _S711;
                            }
                            else
                            {
                                dxz_3 = 0.0f;
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                            }
                            float _S712 = dxz_3;
                            float _S713 = dense_1;
                            float _S714 = lace_1;
                            float _S715 = streaks_1;
                            float _S716 = newest_0;
                            slopes_3 = _S693;
                            dxz_3 = _S694;
                            covariance_2 = covariance_3;
                            slopesAcross_0 = _S696;
                            dense_1 = _S712;
                            lace_1 = _S713;
                            streaks_1 = _S714;
                            newest_0 = _S715;
                            bubbles_1 = _S716;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S717 = _S637;
                            if((_S637[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S718 = _S675 + _S680.offsets_0[1U];
                            OceanPixelCopy_0 copy_2 = OceanPixelCopyAt_0(_S673, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S718, dx_1, dy_1, _S678, _S679);
                            float4 _S719 = _S717[1U] * copy_2.slopes_0;
                            float tileDxz_1;
                            float4 _S720 = OceanTileSlopes_0(copy_2.displacement_2.xyz, float2(_S680.gradientsX_0[1U], _S680.gradientsZ_0[1U]), tileDxz_1);
                            float4 slopes_4 = slopes_3 + (_S719 + _S720);
                            float dxz_4 = dxz_3 + (_S717[1U] * copy_2.dxz_0 + tileDxz_1);
                            float _S721 = _S717[1U] * _S717[1U];
                            float3 covariance_4 = covariance_2 + _S721 * copy_2.covariance_0;
                            float4 slopesAcross_1 = slopesAcross_0 + _S717[1U] * copy_2.across_3;
                            if(!_S681)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 0U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_2 = float2(copy_2.slopes_0.z + copy_2.slopes_0.w, copy_2.displacement_2.w);
                                if(_S681)
                                {
                                    float4 longer_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S718, dx_1, dy_1);
                                    float _S722 = longer_2.x + longer_2.y;
                                    float2 _S723 = divergence_2 - float2(_S722, longer_2.w);
                                    divergence_2 = _S723;
                                    divergence_2[int(1)] = divergence_2[int(1)] - 2.0f * _S722 * _S723.x;
                                }
                                shorter_0 = shorter_0 + float2(_S717[1U] * divergence_2.x, _S721 * max(divergence_2.y - divergence_2.x * divergence_2.x, 0.0f));
                            }
                            if(_S681)
                            {
                                float2 at_12 = raggedTexels_0 / _S664.cascadeSizes_0[0U] + _S680.offsets_0[1U];
                                bool _S724 = 0U == _S674;
                                if(_S724)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S688, _S689);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S688, _S689).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S688, _S689).w, gSetGlobalTextures_gTextures_0[_S673].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S688, _S689).w);
                                }
                                float divergence_3 = blurred_0.x + blurred_0.y;
                                float _S725 = max(blurred_0.w - divergence_3 * divergence_3, 0.0f);
                                float _S726 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_1 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S725);
                                if(_S724)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12 + _S687, _S688, _S689).xyz;
                                }
                                else
                                {
                                    float2 _S727 = at_12 + _S687;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S727, _S688, _S689).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S727, _S688, _S689).w);
                                }
                                float front_1 = whitecap_1 * (1.0f - OceanWhitecaps_0(_S726, OceanJacobian_0(beyond_1), _S725));
                                float4 plain_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1, dy_1);
                                float fresh_1 = plain_1.z;
                                float2 spread_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S683 * 2.0f, dy_1 + _S685 * 2.0f).xy;
                                float old_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S683 * 6.0f, dy_1 + _S685 * 6.0f).w;
                                float _S728 = plain_1.x - fresh_1;
                                float _S729 = 1.0f - _S672;
                                float wake_1 = fresh_1 + _S728 * _S729;
                                float dense_2 = dense_1 + _S721 * (1.0f - (1.0f - (front_1 + 0.69999998807907104f * (whitecap_1 - front_1))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_1));
                                float _S730 = spread_2.y;
                                float lace_2 = lace_1 + _S721 * saturate(0.30000001192092896f * wake_1 + _S729 * (_S730 + old_1));
                                float streaks_2 = streaks_1 + _S721 * saturate(_S672 * (_S728 + _S730 + old_1));
                                float newest_1 = newest_0 + _S721 * max(whitecap_1, fresh_1);
                                float _S731 = spread_2.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S731;
                                }
                                float bubbles_2 = bubbles_1 + _S721 * max(whitecap_1 * whitecap_1, under_3 * under_3);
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
                            float3 _S732 = _S637;
                            if((_S637[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 _S733 = _S675 + _S680.offsets_0[2U];
                            OceanPixelCopy_0 copy_3 = OceanPixelCopyAt_0(_S673, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S733, dx_1, dy_1, _S678, _S679);
                            float4 _S734 = _S732[2U] * copy_3.slopes_0;
                            float tileDxz_2;
                            float4 _S735 = OceanTileSlopes_0(copy_3.displacement_2.xyz, float2(_S680.gradientsX_0[2U], _S680.gradientsZ_0[2U]), tileDxz_2);
                            float4 slopes_5 = slopes_3 + (_S734 + _S735);
                            float dxz_5 = dxz_3 + (_S732[2U] * copy_3.dxz_0 + tileDxz_2);
                            float _S736 = _S732[2U] * _S732[2U];
                            float3 covariance_5 = covariance_2 + _S736 * copy_3.covariance_0;
                            float4 slopesAcross_2 = slopesAcross_0 + _S732[2U] * copy_3.across_3;
                            if(!_S681)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 0U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_4 = float2(copy_3.slopes_0.z + copy_3.slopes_0.w, copy_3.displacement_2.w);
                                if(_S681)
                                {
                                    float4 longer_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S733, dx_1, dy_1);
                                    float _S737 = longer_3.x + longer_3.y;
                                    float2 _S738 = divergence_4 - float2(_S737, longer_3.w);
                                    divergence_4 = _S738;
                                    divergence_4[int(1)] = divergence_4[int(1)] - 2.0f * _S737 * _S738.x;
                                }
                                shorter_0 = shorter_0 + float2(_S732[2U] * divergence_4.x, _S736 * max(divergence_4.y - divergence_4.x * divergence_4.x, 0.0f));
                            }
                            if(_S681)
                            {
                                float2 at_13 = raggedTexels_0 / _S664.cascadeSizes_0[0U] + _S680.offsets_0[2U];
                                bool _S739 = 0U == _S674;
                                if(_S739)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S688, _S689);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S688, _S689).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S688, _S689).w, gSetGlobalTextures_gTextures_0[_S673].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S688, _S689).w);
                                }
                                float divergence_5 = blurred_0.x + blurred_0.y;
                                float _S740 = max(blurred_0.w - divergence_5 * divergence_5, 0.0f);
                                float _S741 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_2 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S740);
                                if(_S739)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13 + _S687, _S688, _S689).xyz;
                                }
                                else
                                {
                                    float2 _S742 = at_13 + _S687;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S742, _S688, _S689).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S742, _S688, _S689).w);
                                }
                                float front_2 = whitecap_2 * (1.0f - OceanWhitecaps_0(_S741, OceanJacobian_0(beyond_1), _S740));
                                float4 plain_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1, dy_1);
                                float fresh_2 = plain_2.z;
                                float2 spread_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S683 * 2.0f, dy_1 + _S685 * 2.0f).xy;
                                float old_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S683 * 6.0f, dy_1 + _S685 * 6.0f).w;
                                float _S743 = plain_2.x - fresh_2;
                                float _S744 = 1.0f - _S672;
                                float wake_2 = fresh_2 + _S743 * _S744;
                                float dense_3 = dense_1 + _S736 * (1.0f - (1.0f - (front_2 + 0.69999998807907104f * (whitecap_2 - front_2))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_2));
                                float _S745 = spread_3.y;
                                float lace_3 = lace_1 + _S736 * saturate(0.30000001192092896f * wake_2 + _S744 * (_S745 + old_2));
                                float streaks_3 = streaks_1 + _S736 * saturate(_S672 * (_S743 + _S745 + old_2));
                                float newest_2 = newest_0 + _S736 * max(whitecap_2, fresh_2);
                                float _S746 = spread_3.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S746;
                                }
                                float bubbles_3 = bubbles_1 + _S736 * max(whitecap_2 * whitecap_2, under_3 * under_3);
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
                _S639 = 1.0f - dense_1;
                _S640 = 1.0f - lace_1;
                _S641 = 1.0f - streaks_1;
                _S642 = 1.0f - newest_0;
                _S643 = 1.0f - bubbles_1;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S747 = _S629;
                float2 _S748 = place_6 / _S629[1U];
                float2 dx_2 = _S630 / _S629[1U];
                float2 dy_2 = _S631 / _S629[1U];
                float wide_2 = sqrt(max(dot(dx_2, dx_2), dot(dy_2, dy_2))) * 256.0f;
                float _S749 = saturate(wide_2 - 1.0f);
                float _S750 = saturate(2.0f - 2.0f * wide_2);
                OceanTiles_0 _S751 = OceanTilesAt_0(place_6, 1U, _S629[1U]);
                bool _S752 = OceanBreaks_0(frameIndex_4, int(0), 1U);
                float2 acrossStill_1 = _S633 / 256.0f;
                float2 _S753 = acrossStill_1 / _S635;
                float4 _S754 = _S636;
                float2 _S755 = wind_2 * (0.62831854820251465f * _S636[1U] * _S636[1U] / (9.8100004196166992f * _S629[1U]));
                if(_S752)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S747[1U] / 256.0f, 1U) - wind_2 * (_S662[int(0)].breakLead_0 * _S754[1U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S756 = dx_2 * max(1.0f, 0.00390625f / max(length(dx_2), 9.999999960041972e-13f));
                float2 _S757 = dy_2 * max(1.0f, 0.00390625f / max(length(dy_2), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S644 = _S751.weights_0;
                            if((_S751.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S758 = _S673 + 1U;
                            float2 _S759 = _S748 + _S751.offsets_0[0U];
                            OceanPixelCopy_0 copy_4 = OceanPixelCopyAt_0(_S758, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S759, dx_2, dy_2, _S749, _S750);
                            float4 _S760 = _S751.weights_0[0U] * copy_4.slopes_0;
                            float tileDxz_3;
                            float4 _S761 = OceanTileSlopes_0(copy_4.displacement_2.xyz, float2(_S751.gradientsX_0[0U], _S751.gradientsZ_0[0U]), tileDxz_3);
                            float4 slopes_6 = slopes_3 + (_S760 + _S761);
                            float dxz_6 = dxz_3 + (_S751.weights_0[0U] * copy_4.dxz_0 + tileDxz_3);
                            float _S762 = _S751.weights_0[0U] * _S751.weights_0[0U];
                            float3 covariance_6 = covariance_2 + _S762 * copy_4.covariance_0;
                            float4 slopesAcross_3 = slopesAcross_0 + _S751.weights_0[0U] * copy_4.across_3;
                            if(!_S752)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 1U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_6 = float2(copy_4.slopes_0.z + copy_4.slopes_0.w, copy_4.displacement_2.w);
                                if(_S752)
                                {
                                    float4 longer_4 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S759, dx_2, dy_2);
                                    float _S763 = longer_4.x + longer_4.y;
                                    float2 _S764 = divergence_6 - float2(_S763, longer_4.w);
                                    divergence_6 = _S764;
                                    divergence_6[int(1)] = divergence_6[int(1)] - 2.0f * _S763 * _S764.x;
                                }
                                shorter_0 = shorter_0 + float2(_S751.weights_0[0U] * divergence_6.x, _S762 * max(divergence_6.y - divergence_6.x * divergence_6.x, 0.0f));
                            }
                            if(_S752)
                            {
                                float2 at_14 = raggedTexels_0 / _S747[1U] + _S751.offsets_0[0U];
                                bool _S765 = 1U == _S674;
                                if(_S765)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S756, _S757);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S756, _S757).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S756, _S757).w, gSetGlobalTextures_gTextures_0[_S758].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S756, _S757).w);
                                }
                                float divergence_7 = blurred_0.x + blurred_0.y;
                                float _S766 = max(blurred_0.w - divergence_7 * divergence_7, 0.0f);
                                float _S767 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_3 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S766);
                                if(_S765)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14 + _S755, _S756, _S757).xyz;
                                }
                                else
                                {
                                    float2 _S768 = at_14 + _S755;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S768, _S756, _S757).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S768, _S756, _S757).w);
                                }
                                float front_3 = whitecap_3 * (1.0f - OceanWhitecaps_0(_S767, OceanJacobian_0(beyond_1), _S766));
                                float4 plain_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2, dy_2);
                                float fresh_3 = plain_3.z;
                                float2 spread_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2 + _S634 * 2.0f, dy_2 + _S753 * 2.0f).xy;
                                float old_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2 + _S634 * 6.0f, dy_2 + _S753 * 6.0f).w;
                                float _S769 = plain_3.x - fresh_3;
                                float _S770 = 1.0f - _S672;
                                float wake_3 = fresh_3 + _S769 * _S770;
                                float _S771 = _S762 * (1.0f - (1.0f - (front_3 + 0.69999998807907104f * (whitecap_3 - front_3))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_3));
                                float _S772 = spread_4.y;
                                float _S773 = _S762 * saturate(0.30000001192092896f * wake_3 + _S770 * (_S772 + old_3));
                                float _S774 = _S762 * saturate(_S672 * (_S769 + _S772 + old_3));
                                float _S775 = _S762 * max(whitecap_3, fresh_3);
                                float _S776 = spread_4.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_2 + _S632 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S776;
                                }
                                float _S777 = _S762 * max(whitecap_3 * whitecap_3, under_3 * under_3);
                                dense_1 = _S771;
                                lace_1 = _S773;
                                streaks_1 = _S774;
                                newest_0 = _S775;
                                bubbles_1 = _S777;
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
                            float3 _S778 = _S644;
                            if((_S644[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S779 = _S673 + 1U;
                            float2 _S780 = _S748 + _S751.offsets_0[1U];
                            OceanPixelCopy_0 copy_5 = OceanPixelCopyAt_0(_S779, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S780, dx_2, dy_2, _S749, _S750);
                            float4 _S781 = _S778[1U] * copy_5.slopes_0;
                            float tileDxz_4;
                            float4 _S782 = OceanTileSlopes_0(copy_5.displacement_2.xyz, float2(_S751.gradientsX_0[1U], _S751.gradientsZ_0[1U]), tileDxz_4);
                            float4 slopes_7 = slopes_3 + (_S781 + _S782);
                            float dxz_7 = dxz_3 + (_S778[1U] * copy_5.dxz_0 + tileDxz_4);
                            float _S783 = _S778[1U] * _S778[1U];
                            float3 covariance_7 = covariance_2 + _S783 * copy_5.covariance_0;
                            float4 slopesAcross_4 = slopesAcross_0 + _S778[1U] * copy_5.across_3;
                            if(!_S752)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 1U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_8 = float2(copy_5.slopes_0.z + copy_5.slopes_0.w, copy_5.displacement_2.w);
                                if(_S752)
                                {
                                    float4 longer_5 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S780, dx_2, dy_2);
                                    float _S784 = longer_5.x + longer_5.y;
                                    float2 _S785 = divergence_8 - float2(_S784, longer_5.w);
                                    divergence_8 = _S785;
                                    divergence_8[int(1)] = divergence_8[int(1)] - 2.0f * _S784 * _S785.x;
                                }
                                shorter_0 = shorter_0 + float2(_S778[1U] * divergence_8.x, _S783 * max(divergence_8.y - divergence_8.x * divergence_8.x, 0.0f));
                            }
                            if(_S752)
                            {
                                float2 at_15 = raggedTexels_0 / _S747[1U] + _S751.offsets_0[1U];
                                bool _S786 = 1U == _S674;
                                if(_S786)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S756, _S757);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S756, _S757).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S756, _S757).w, gSetGlobalTextures_gTextures_0[_S779].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S756, _S757).w);
                                }
                                float divergence_9 = blurred_0.x + blurred_0.y;
                                float _S787 = max(blurred_0.w - divergence_9 * divergence_9, 0.0f);
                                float _S788 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_4 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S787);
                                if(_S786)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15 + _S755, _S756, _S757).xyz;
                                }
                                else
                                {
                                    float2 _S789 = at_15 + _S755;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S789, _S756, _S757).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S789, _S756, _S757).w);
                                }
                                float front_4 = whitecap_4 * (1.0f - OceanWhitecaps_0(_S788, OceanJacobian_0(beyond_1), _S787));
                                float4 plain_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2, dy_2);
                                float fresh_4 = plain_4.z;
                                float2 spread_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S634 * 2.0f, dy_2 + _S753 * 2.0f).xy;
                                float old_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S634 * 6.0f, dy_2 + _S753 * 6.0f).w;
                                float _S790 = plain_4.x - fresh_4;
                                float _S791 = 1.0f - _S672;
                                float wake_4 = fresh_4 + _S790 * _S791;
                                float dense_4 = dense_1 + _S783 * (1.0f - (1.0f - (front_4 + 0.69999998807907104f * (whitecap_4 - front_4))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_4));
                                float _S792 = spread_5.y;
                                float lace_4 = lace_1 + _S783 * saturate(0.30000001192092896f * wake_4 + _S791 * (_S792 + old_4));
                                float streaks_4 = streaks_1 + _S783 * saturate(_S672 * (_S790 + _S792 + old_4));
                                float newest_3 = newest_0 + _S783 * max(whitecap_4, fresh_4);
                                float _S793 = spread_5.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S632 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S793;
                                }
                                float bubbles_4 = bubbles_1 + _S783 * max(whitecap_4 * whitecap_4, under_3 * under_3);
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
                            float3 _S794 = _S644;
                            if((_S644[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S795 = _S673 + 1U;
                            float2 _S796 = _S748 + _S751.offsets_0[2U];
                            OceanPixelCopy_0 copy_6 = OceanPixelCopyAt_0(_S795, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S796, dx_2, dy_2, _S749, _S750);
                            float4 _S797 = _S794[2U] * copy_6.slopes_0;
                            float tileDxz_5;
                            float4 _S798 = OceanTileSlopes_0(copy_6.displacement_2.xyz, float2(_S751.gradientsX_0[2U], _S751.gradientsZ_0[2U]), tileDxz_5);
                            float4 slopes_8 = slopes_3 + (_S797 + _S798);
                            float dxz_8 = dxz_3 + (_S794[2U] * copy_6.dxz_0 + tileDxz_5);
                            float _S799 = _S794[2U] * _S794[2U];
                            float3 covariance_8 = covariance_2 + _S799 * copy_6.covariance_0;
                            float4 slopesAcross_5 = slopesAcross_0 + _S794[2U] * copy_6.across_3;
                            if(!_S752)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 1U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_10 = float2(copy_6.slopes_0.z + copy_6.slopes_0.w, copy_6.displacement_2.w);
                                if(_S752)
                                {
                                    float4 longer_6 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S796, dx_2, dy_2);
                                    float _S800 = longer_6.x + longer_6.y;
                                    float2 _S801 = divergence_10 - float2(_S800, longer_6.w);
                                    divergence_10 = _S801;
                                    divergence_10[int(1)] = divergence_10[int(1)] - 2.0f * _S800 * _S801.x;
                                }
                                shorter_0 = shorter_0 + float2(_S794[2U] * divergence_10.x, _S799 * max(divergence_10.y - divergence_10.x * divergence_10.x, 0.0f));
                            }
                            if(_S752)
                            {
                                float2 at_16 = raggedTexels_0 / _S747[1U] + _S751.offsets_0[2U];
                                bool _S802 = 1U == _S674;
                                if(_S802)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S756, _S757);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S756, _S757).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S756, _S757).w, gSetGlobalTextures_gTextures_0[_S795].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S756, _S757).w);
                                }
                                float divergence_11 = blurred_0.x + blurred_0.y;
                                float _S803 = max(blurred_0.w - divergence_11 * divergence_11, 0.0f);
                                float _S804 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_5 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S803);
                                if(_S802)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16 + _S755, _S756, _S757).xyz;
                                }
                                else
                                {
                                    float2 _S805 = at_16 + _S755;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S805, _S756, _S757).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S805, _S756, _S757).w);
                                }
                                float front_5 = whitecap_5 * (1.0f - OceanWhitecaps_0(_S804, OceanJacobian_0(beyond_1), _S803));
                                float4 plain_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2, dy_2);
                                float fresh_5 = plain_5.z;
                                float2 spread_6 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S634 * 2.0f, dy_2 + _S753 * 2.0f).xy;
                                float old_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S634 * 6.0f, dy_2 + _S753 * 6.0f).w;
                                float _S806 = plain_5.x - fresh_5;
                                float _S807 = 1.0f - _S672;
                                float wake_5 = fresh_5 + _S806 * _S807;
                                float dense_5 = dense_1 + _S799 * (1.0f - (1.0f - (front_5 + 0.69999998807907104f * (whitecap_5 - front_5))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_5));
                                float _S808 = spread_6.y;
                                float lace_5 = lace_1 + _S799 * saturate(0.30000001192092896f * wake_5 + _S807 * (_S808 + old_5));
                                float streaks_5 = streaks_1 + _S799 * saturate(_S672 * (_S806 + _S808 + old_5));
                                float newest_4 = newest_0 + _S799 * max(whitecap_5, fresh_5);
                                float _S809 = spread_6.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S632 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S809;
                                }
                                float bubbles_5 = bubbles_1 + _S799 * max(whitecap_5 * whitecap_5, under_3 * under_3);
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
                _S645 = _S639 * (1.0f - dense_1);
                _S646 = _S640 * (1.0f - lace_1);
                _S647 = _S641 * (1.0f - streaks_1);
                _S648 = _S642 * (1.0f - newest_0);
                _S649 = _S643 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float4 _S810 = _S629;
                float2 _S811 = place_6 / _S629[2U];
                float2 dx_3 = _S630 / _S629[2U];
                float2 dy_3 = _S631 / _S629[2U];
                float wide_3 = sqrt(max(dot(dx_3, dx_3), dot(dy_3, dy_3))) * 256.0f;
                float _S812 = saturate(wide_3 - 1.0f);
                float _S813 = saturate(2.0f - 2.0f * wide_3);
                OceanTiles_0 _S814 = OceanTilesAt_0(place_6, 2U, _S629[2U]);
                bool _S815 = OceanBreaks_0(frameIndex_4, int(0), 2U);
                float2 acrossStill_2 = _S633 / 256.0f;
                float2 _S816 = acrossStill_2 / _S635;
                float4 _S817 = _S636;
                float2 _S818 = wind_2 * (0.62831854820251465f * _S636[2U] * _S636[2U] / (9.8100004196166992f * _S629[2U]));
                if(_S815)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S810[2U] / 256.0f, 2U) - wind_2 * (_S662[int(0)].breakLead_0 * _S817[2U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S819 = dx_3 * max(1.0f, 0.00390625f / max(length(dx_3), 9.999999960041972e-13f));
                float2 _S820 = dy_3 * max(1.0f, 0.00390625f / max(length(dy_3), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S650 = _S814.weights_0;
                            if((_S814.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S821 = _S673 + 2U;
                            float2 _S822 = _S811 + _S814.offsets_0[0U];
                            OceanPixelCopy_0 copy_7 = OceanPixelCopyAt_0(_S821, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S822, dx_3, dy_3, _S812, _S813);
                            float4 _S823 = _S814.weights_0[0U] * copy_7.slopes_0;
                            float tileDxz_6;
                            float4 _S824 = OceanTileSlopes_0(copy_7.displacement_2.xyz, float2(_S814.gradientsX_0[0U], _S814.gradientsZ_0[0U]), tileDxz_6);
                            float4 slopes_9 = slopes_3 + (_S823 + _S824);
                            float dxz_9 = dxz_3 + (_S814.weights_0[0U] * copy_7.dxz_0 + tileDxz_6);
                            float _S825 = _S814.weights_0[0U] * _S814.weights_0[0U];
                            float3 covariance_9 = covariance_2 + _S825 * copy_7.covariance_0;
                            float4 slopesAcross_6 = slopesAcross_0 + _S814.weights_0[0U] * copy_7.across_3;
                            if(!_S815)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 2U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_12 = float2(copy_7.slopes_0.z + copy_7.slopes_0.w, copy_7.displacement_2.w);
                                if(_S815)
                                {
                                    float4 longer_7 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S822, dx_3, dy_3);
                                    float _S826 = longer_7.x + longer_7.y;
                                    float2 _S827 = divergence_12 - float2(_S826, longer_7.w);
                                    divergence_12 = _S827;
                                    divergence_12[int(1)] = divergence_12[int(1)] - 2.0f * _S826 * _S827.x;
                                }
                                shorter_0 = shorter_0 + float2(_S814.weights_0[0U] * divergence_12.x, _S825 * max(divergence_12.y - divergence_12.x * divergence_12.x, 0.0f));
                            }
                            if(_S815)
                            {
                                float2 at_17 = raggedTexels_0 / _S810[2U] + _S814.offsets_0[0U];
                                bool _S828 = 2U == _S674;
                                if(_S828)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S819, _S820);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S819, _S820).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S819, _S820).w, gSetGlobalTextures_gTextures_0[_S821].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S819, _S820).w);
                                }
                                float divergence_13 = blurred_0.x + blurred_0.y;
                                float _S829 = max(blurred_0.w - divergence_13 * divergence_13, 0.0f);
                                float _S830 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_6 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S829);
                                if(_S828)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17 + _S818, _S819, _S820).xyz;
                                }
                                else
                                {
                                    float2 _S831 = at_17 + _S818;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S831, _S819, _S820).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S831, _S819, _S820).w);
                                }
                                float front_6 = whitecap_6 * (1.0f - OceanWhitecaps_0(_S830, OceanJacobian_0(beyond_1), _S829));
                                float4 plain_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3, dy_3);
                                float fresh_6 = plain_6.z;
                                float2 spread_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3 + _S634 * 2.0f, dy_3 + _S816 * 2.0f).xy;
                                float old_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3 + _S634 * 6.0f, dy_3 + _S816 * 6.0f).w;
                                float _S832 = plain_6.x - fresh_6;
                                float _S833 = 1.0f - _S672;
                                float wake_6 = fresh_6 + _S832 * _S833;
                                float _S834 = _S825 * (1.0f - (1.0f - (front_6 + 0.69999998807907104f * (whitecap_6 - front_6))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_6));
                                float _S835 = spread_7.y;
                                float _S836 = _S825 * saturate(0.30000001192092896f * wake_6 + _S833 * (_S835 + old_6));
                                float _S837 = _S825 * saturate(_S672 * (_S832 + _S835 + old_6));
                                float _S838 = _S825 * max(whitecap_6, fresh_6);
                                float _S839 = spread_7.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_3 + _S632 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S839;
                                }
                                float _S840 = _S825 * max(whitecap_6 * whitecap_6, under_3 * under_3);
                                dense_1 = _S834;
                                lace_1 = _S836;
                                streaks_1 = _S837;
                                newest_0 = _S838;
                                bubbles_1 = _S840;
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
                            float3 _S841 = _S650;
                            if((_S650[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S842 = _S673 + 2U;
                            float2 _S843 = _S811 + _S814.offsets_0[1U];
                            OceanPixelCopy_0 copy_8 = OceanPixelCopyAt_0(_S842, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S843, dx_3, dy_3, _S812, _S813);
                            float4 _S844 = _S841[1U] * copy_8.slopes_0;
                            float tileDxz_7;
                            float4 _S845 = OceanTileSlopes_0(copy_8.displacement_2.xyz, float2(_S814.gradientsX_0[1U], _S814.gradientsZ_0[1U]), tileDxz_7);
                            float4 slopes_10 = slopes_3 + (_S844 + _S845);
                            float dxz_10 = dxz_3 + (_S841[1U] * copy_8.dxz_0 + tileDxz_7);
                            float _S846 = _S841[1U] * _S841[1U];
                            float3 covariance_10 = covariance_2 + _S846 * copy_8.covariance_0;
                            float4 slopesAcross_7 = slopesAcross_0 + _S841[1U] * copy_8.across_3;
                            if(!_S815)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 2U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_14 = float2(copy_8.slopes_0.z + copy_8.slopes_0.w, copy_8.displacement_2.w);
                                if(_S815)
                                {
                                    float4 longer_8 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S843, dx_3, dy_3);
                                    float _S847 = longer_8.x + longer_8.y;
                                    float2 _S848 = divergence_14 - float2(_S847, longer_8.w);
                                    divergence_14 = _S848;
                                    divergence_14[int(1)] = divergence_14[int(1)] - 2.0f * _S847 * _S848.x;
                                }
                                shorter_0 = shorter_0 + float2(_S841[1U] * divergence_14.x, _S846 * max(divergence_14.y - divergence_14.x * divergence_14.x, 0.0f));
                            }
                            if(_S815)
                            {
                                float2 at_18 = raggedTexels_0 / _S810[2U] + _S814.offsets_0[1U];
                                bool _S849 = 2U == _S674;
                                if(_S849)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S819, _S820);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S819, _S820).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S819, _S820).w, gSetGlobalTextures_gTextures_0[_S842].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S819, _S820).w);
                                }
                                float divergence_15 = blurred_0.x + blurred_0.y;
                                float _S850 = max(blurred_0.w - divergence_15 * divergence_15, 0.0f);
                                float _S851 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_7 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S850);
                                if(_S849)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18 + _S818, _S819, _S820).xyz;
                                }
                                else
                                {
                                    float2 _S852 = at_18 + _S818;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S852, _S819, _S820).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S852, _S819, _S820).w);
                                }
                                float front_7 = whitecap_7 * (1.0f - OceanWhitecaps_0(_S851, OceanJacobian_0(beyond_1), _S850));
                                float4 plain_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3, dy_3);
                                float fresh_7 = plain_7.z;
                                float2 spread_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S634 * 2.0f, dy_3 + _S816 * 2.0f).xy;
                                float old_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S634 * 6.0f, dy_3 + _S816 * 6.0f).w;
                                float _S853 = plain_7.x - fresh_7;
                                float _S854 = 1.0f - _S672;
                                float wake_7 = fresh_7 + _S853 * _S854;
                                float dense_6 = dense_1 + _S846 * (1.0f - (1.0f - (front_7 + 0.69999998807907104f * (whitecap_7 - front_7))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_7));
                                float _S855 = spread_8.y;
                                float lace_6 = lace_1 + _S846 * saturate(0.30000001192092896f * wake_7 + _S854 * (_S855 + old_7));
                                float streaks_6 = streaks_1 + _S846 * saturate(_S672 * (_S853 + _S855 + old_7));
                                float newest_5 = newest_0 + _S846 * max(whitecap_7, fresh_7);
                                float _S856 = spread_8.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S632 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S856;
                                }
                                float bubbles_6 = bubbles_1 + _S846 * max(whitecap_7 * whitecap_7, under_3 * under_3);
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
                            float3 _S857 = _S650;
                            if((_S650[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S858 = _S673 + 2U;
                            float2 _S859 = _S811 + _S814.offsets_0[2U];
                            OceanPixelCopy_0 copy_9 = OceanPixelCopyAt_0(_S858, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S859, dx_3, dy_3, _S812, _S813);
                            float4 _S860 = _S857[2U] * copy_9.slopes_0;
                            float tileDxz_8;
                            float4 _S861 = OceanTileSlopes_0(copy_9.displacement_2.xyz, float2(_S814.gradientsX_0[2U], _S814.gradientsZ_0[2U]), tileDxz_8);
                            float4 slopes_11 = slopes_3 + (_S860 + _S861);
                            float dxz_11 = dxz_3 + (_S857[2U] * copy_9.dxz_0 + tileDxz_8);
                            float _S862 = _S857[2U] * _S857[2U];
                            float3 covariance_11 = covariance_2 + _S862 * copy_9.covariance_0;
                            float4 slopesAcross_8 = slopesAcross_0 + _S857[2U] * copy_9.across_3;
                            if(!_S815)
                            {
                                _S638 = true;
                            }
                            else
                            {
                                _S638 = 2U == _S674;
                            }
                            if(_S638)
                            {
                                float2 divergence_16 = float2(copy_9.slopes_0.z + copy_9.slopes_0.w, copy_9.displacement_2.w);
                                if(_S815)
                                {
                                    float4 longer_9 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S859, dx_3, dy_3);
                                    float _S863 = longer_9.x + longer_9.y;
                                    float2 _S864 = divergence_16 - float2(_S863, longer_9.w);
                                    divergence_16 = _S864;
                                    divergence_16[int(1)] = divergence_16[int(1)] - 2.0f * _S863 * _S864.x;
                                }
                                shorter_0 = shorter_0 + float2(_S857[2U] * divergence_16.x, _S862 * max(divergence_16.y - divergence_16.x * divergence_16.x, 0.0f));
                            }
                            if(_S815)
                            {
                                float2 at_19 = raggedTexels_0 / _S810[2U] + _S814.offsets_0[2U];
                                bool _S865 = 2U == _S674;
                                if(_S865)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S819, _S820);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S819, _S820).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S819, _S820).w, gSetGlobalTextures_gTextures_0[_S858].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S819, _S820).w);
                                }
                                float divergence_17 = blurred_0.x + blurred_0.y;
                                float _S866 = max(blurred_0.w - divergence_17 * divergence_17, 0.0f);
                                float _S867 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_8 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S866);
                                if(_S865)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19 + _S818, _S819, _S820).xyz;
                                }
                                else
                                {
                                    float2 _S868 = at_19 + _S818;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S868, _S819, _S820).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S868, _S819, _S820).w);
                                }
                                float front_8 = whitecap_8 * (1.0f - OceanWhitecaps_0(_S867, OceanJacobian_0(beyond_1), _S866));
                                float4 plain_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3, dy_3);
                                float fresh_8 = plain_8.z;
                                float2 spread_9 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S634 * 2.0f, dy_3 + _S816 * 2.0f).xy;
                                float old_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S634 * 6.0f, dy_3 + _S816 * 6.0f).w;
                                float _S869 = plain_8.x - fresh_8;
                                float _S870 = 1.0f - _S672;
                                float wake_8 = fresh_8 + _S869 * _S870;
                                float dense_7 = dense_1 + _S862 * (1.0f - (1.0f - (front_8 + 0.69999998807907104f * (whitecap_8 - front_8))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_8));
                                float _S871 = spread_9.y;
                                float lace_7 = lace_1 + _S862 * saturate(0.30000001192092896f * wake_8 + _S870 * (_S871 + old_8));
                                float streaks_7 = streaks_1 + _S862 * saturate(_S672 * (_S869 + _S871 + old_8));
                                float newest_6 = newest_0 + _S862 * max(whitecap_8, fresh_8);
                                float _S872 = spread_9.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S632 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S872;
                                }
                                float bubbles_7 = bubbles_1 + _S862 * max(whitecap_8 * whitecap_8, under_3 * under_3);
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
                float4 _S873 = _S629;
                float2 _S874 = place_6 / _S629[3U];
                float2 dx_4 = _S630 / _S629[3U];
                float2 dy_4 = _S631 / _S629[3U];
                float wide_4 = sqrt(max(dot(dx_4, dx_4), dot(dy_4, dy_4))) * 256.0f;
                float _S875 = saturate(wide_4 - 1.0f);
                float _S876 = saturate(2.0f - 2.0f * wide_4);
                OceanTiles_0 _S877 = OceanTilesAt_0(place_6, 3U, _S629[3U]);
                bool _S878 = OceanBreaks_0(frameIndex_4, int(0), 3U);
                float2 acrossStill_3 = _S633 / 256.0f;
                float2 _S879 = acrossStill_3 / _S635;
                float4 _S880 = _S636;
                float2 _S881 = wind_2 * (0.62831854820251465f * _S636[3U] * _S636[3U] / (9.8100004196166992f * _S629[3U]));
                if(_S878)
                {
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S873[3U] / 256.0f, 3U) - wind_2 * (_S662[int(0)].breakLead_0 * _S880[3U]));
                }
                else
                {
                    raggedTexels_0 = raggedTexels_1;
                }
                float2 _S882 = dx_4 * max(1.0f, 0.00390625f / max(length(dx_4), 9.999999960041972e-13f));
                float2 _S883 = dy_4 * max(1.0f, 0.00390625f / max(length(dy_4), 9.999999960041972e-13f));
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S656 = _S877.weights_0;
                            if((_S877.weights_0[0U]) <= 0.0f)
                            {
                                dense_1 = 0.0f;
                                lace_1 = 0.0f;
                                streaks_1 = 0.0f;
                                newest_0 = 0.0f;
                                bubbles_1 = 0.0f;
                                break;
                            }
                            uint _S884 = _S673 + 3U;
                            OceanPixelCopy_0 copy_10 = OceanPixelCopyAt_0(_S884, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S874 + _S877.offsets_0[0U], dx_4, dy_4, _S875, _S876);
                            float4 _S885 = _S877.weights_0[0U] * copy_10.slopes_0;
                            float tileDxz_9;
                            float4 _S886 = OceanTileSlopes_0(copy_10.displacement_2.xyz, float2(_S877.gradientsX_0[0U], _S877.gradientsZ_0[0U]), tileDxz_9);
                            float4 slopes_12 = slopes_3 + (_S885 + _S886);
                            float dxz_12 = dxz_3 + (_S877.weights_0[0U] * copy_10.dxz_0 + tileDxz_9);
                            float _S887 = _S877.weights_0[0U] * _S877.weights_0[0U];
                            float3 covariance_12 = covariance_2 + _S887 * copy_10.covariance_0;
                            float4 slopesAcross_9 = slopesAcross_0 + _S877.weights_0[0U] * copy_10.across_3;
                            if(_S878)
                            {
                                float2 at_20 = raggedTexels_0 / _S873[3U] + _S877.offsets_0[0U];
                                bool _S888 = 3U == _S674;
                                if(_S888)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S882, _S883);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S882, _S883).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S882, _S883).w, gSetGlobalTextures_gTextures_0[_S884].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S882, _S883).w);
                                }
                                float divergence_18 = blurred_0.x + blurred_0.y;
                                float _S889 = max(blurred_0.w - divergence_18 * divergence_18, 0.0f);
                                float _S890 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_9 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S889);
                                if(_S888)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20 + _S881, _S882, _S883).xyz;
                                }
                                else
                                {
                                    float2 _S891 = at_20 + _S881;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S891, _S882, _S883).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S891, _S882, _S883).w);
                                }
                                float front_9 = whitecap_9 * (1.0f - OceanWhitecaps_0(_S890, OceanJacobian_0(beyond_1), _S889));
                                float4 plain_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4, dy_4);
                                float fresh_9 = plain_9.z;
                                float2 spread_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4 + _S634 * 2.0f, dy_4 + _S879 * 2.0f).xy;
                                float old_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4 + _S634 * 6.0f, dy_4 + _S879 * 6.0f).w;
                                float _S892 = plain_9.x - fresh_9;
                                float _S893 = 1.0f - _S672;
                                float wake_9 = fresh_9 + _S892 * _S893;
                                float _S894 = _S887 * (1.0f - (1.0f - (front_9 + 0.69999998807907104f * (whitecap_9 - front_9))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_9));
                                float _S895 = spread_10.y;
                                float _S896 = _S887 * saturate(0.30000001192092896f * wake_9 + _S893 * (_S895 + old_9));
                                float _S897 = _S887 * saturate(_S672 * (_S892 + _S895 + old_9));
                                float _S898 = _S887 * max(whitecap_9, fresh_9);
                                float _S899 = spread_10.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_4 + _S632 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S899;
                                }
                                float _S900 = _S887 * max(whitecap_9 * whitecap_9, under_3 * under_3);
                                dense_1 = _S894;
                                lace_1 = _S896;
                                streaks_1 = _S897;
                                newest_0 = _S898;
                                bubbles_1 = _S900;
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
                            float3 _S901 = _S656;
                            if((_S656[1U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S902 = _S673 + 3U;
                            OceanPixelCopy_0 copy_11 = OceanPixelCopyAt_0(_S902, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S874 + _S877.offsets_0[1U], dx_4, dy_4, _S875, _S876);
                            float4 _S903 = _S901[1U] * copy_11.slopes_0;
                            float tileDxz_10;
                            float4 _S904 = OceanTileSlopes_0(copy_11.displacement_2.xyz, float2(_S877.gradientsX_0[1U], _S877.gradientsZ_0[1U]), tileDxz_10);
                            float4 slopes_13 = slopes_3 + (_S903 + _S904);
                            float dxz_13 = dxz_3 + (_S901[1U] * copy_11.dxz_0 + tileDxz_10);
                            float _S905 = _S901[1U] * _S901[1U];
                            float3 covariance_13 = covariance_2 + _S905 * copy_11.covariance_0;
                            float4 slopesAcross_10 = slopesAcross_0 + _S901[1U] * copy_11.across_3;
                            if(_S878)
                            {
                                float2 at_21 = raggedTexels_0 / _S873[3U] + _S877.offsets_0[1U];
                                bool _S906 = 3U == _S674;
                                if(_S906)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S882, _S883);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S882, _S883).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S882, _S883).w, gSetGlobalTextures_gTextures_0[_S902].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S882, _S883).w);
                                }
                                float divergence_19 = blurred_0.x + blurred_0.y;
                                float _S907 = max(blurred_0.w - divergence_19 * divergence_19, 0.0f);
                                float _S908 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_10 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S907);
                                if(_S906)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21 + _S881, _S882, _S883).xyz;
                                }
                                else
                                {
                                    float2 _S909 = at_21 + _S881;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S909, _S882, _S883).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S909, _S882, _S883).w);
                                }
                                float front_10 = whitecap_10 * (1.0f - OceanWhitecaps_0(_S908, OceanJacobian_0(beyond_1), _S907));
                                float4 plain_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4, dy_4);
                                float fresh_10 = plain_10.z;
                                float2 spread_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S634 * 2.0f, dy_4 + _S879 * 2.0f).xy;
                                float old_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S634 * 6.0f, dy_4 + _S879 * 6.0f).w;
                                float _S910 = plain_10.x - fresh_10;
                                float _S911 = 1.0f - _S672;
                                float wake_10 = fresh_10 + _S910 * _S911;
                                float dense_8 = dense_1 + _S905 * (1.0f - (1.0f - (front_10 + 0.69999998807907104f * (whitecap_10 - front_10))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_10));
                                float _S912 = spread_11.y;
                                float lace_8 = lace_1 + _S905 * saturate(0.30000001192092896f * wake_10 + _S911 * (_S912 + old_10));
                                float streaks_8 = streaks_1 + _S905 * saturate(_S672 * (_S910 + _S912 + old_10));
                                float newest_7 = newest_0 + _S905 * max(whitecap_10, fresh_10);
                                float _S913 = spread_11.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S632 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S913;
                                }
                                float bubbles_8 = bubbles_1 + _S905 * max(whitecap_10 * whitecap_10, under_3 * under_3);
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
                            float3 _S914 = _S656;
                            if((_S656[2U]) <= 0.0f)
                            {
                                break;
                            }
                            uint _S915 = _S673 + 3U;
                            OceanPixelCopy_0 copy_12 = OceanPixelCopyAt_0(_S915, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S874 + _S877.offsets_0[2U], dx_4, dy_4, _S875, _S876);
                            float4 _S916 = _S914[2U] * copy_12.slopes_0;
                            float tileDxz_11;
                            float4 _S917 = OceanTileSlopes_0(copy_12.displacement_2.xyz, float2(_S877.gradientsX_0[2U], _S877.gradientsZ_0[2U]), tileDxz_11);
                            float4 slopes_14 = slopes_3 + (_S916 + _S917);
                            float dxz_14 = dxz_3 + (_S914[2U] * copy_12.dxz_0 + tileDxz_11);
                            float _S918 = _S914[2U] * _S914[2U];
                            float3 covariance_14 = covariance_2 + _S918 * copy_12.covariance_0;
                            float4 slopesAcross_11 = slopesAcross_0 + _S914[2U] * copy_12.across_3;
                            if(_S878)
                            {
                                float2 at_22 = raggedTexels_0 / _S873[3U] + _S877.offsets_0[2U];
                                bool _S919 = 3U == _S674;
                                if(_S919)
                                {
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S882, _S883);
                                }
                                else
                                {
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S882, _S883).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S882, _S883).w, gSetGlobalTextures_gTextures_0[_S915].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S882, _S883).w);
                                }
                                float divergence_20 = blurred_0.x + blurred_0.y;
                                float _S920 = max(blurred_0.w - divergence_20 * divergence_20, 0.0f);
                                float _S921 = _S662[int(0)].whitecapThreshold_0;
                                float whitecap_11 = OceanWhitecaps_0(_S662[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S920);
                                if(_S919)
                                {
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22 + _S881, _S882, _S883).xyz;
                                }
                                else
                                {
                                    float2 _S922 = at_22 + _S881;
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S922, _S882, _S883).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S922, _S882, _S883).w);
                                }
                                float front_11 = whitecap_11 * (1.0f - OceanWhitecaps_0(_S921, OceanJacobian_0(beyond_1), _S920));
                                float4 plain_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4, dy_4);
                                float fresh_11 = plain_11.z;
                                float2 spread_12 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S634 * 2.0f, dy_4 + _S879 * 2.0f).xy;
                                float old_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S634 * 6.0f, dy_4 + _S879 * 6.0f).w;
                                float _S923 = plain_11.x - fresh_11;
                                float _S924 = 1.0f - _S672;
                                float wake_11 = fresh_11 + _S923 * _S924;
                                float dense_9 = dense_1 + _S918 * (1.0f - (1.0f - (front_11 + 0.69999998807907104f * (whitecap_11 - front_11))) * (1.0f - 0.69999998807907104f * saturate(_S662[int(0)].foamTrails_0) * wake_11));
                                float _S925 = spread_12.y;
                                float lace_9 = lace_1 + _S918 * saturate(0.30000001192092896f * wake_11 + _S924 * (_S925 + old_11));
                                float streaks_9 = streaks_1 + _S918 * saturate(_S672 * (_S923 + _S925 + old_11));
                                float newest_8 = newest_0 + _S918 * max(whitecap_11, fresh_11);
                                float _S926 = spread_12.x;
                                if(_S672 > 0.0f)
                                {
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S632 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;
                                }
                                else
                                {
                                    under_3 = _S926;
                                }
                                float bubbles_9 = bubbles_1 + _S918 * max(whitecap_11 * whitecap_11, under_3 * under_3);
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
                _S657 = _S651 * (1.0f - dense_1);
                _S658 = _S652 * (1.0f - lace_1);
                _S659 = _S653 * (1.0f - streaks_1);
                _S660 = _S654 * (1.0f - newest_0);
                _S661 = _S655 * (1.0f - bubbles_1);
                break;
            }
            break;
        }
        break;
    }
    float2 _S927 = slopesAcross_0.xz;
    float2 _S928 = slopesAcross_0.yw;
    float3 covariance_15 = covariance_2 + float3(dot(_S927, _S927), dot(_S928, _S928), slopesAcross_0.x * slopesAcross_0.y + slopesAcross_0.z * slopesAcross_0.w) / 12.0f;
    OceanPixel_0 pixel_5;
    float _S929 = _S665.y;
    pixel_5.normal_20 = OceanSurfaceNormal_0(slopes_3, dxz_3, place_6, _S929);
    float4 lobe_0 = OceanLobe_0(covariance_15);
    pixel_5.roughness_8 = lobe_0.x;
    pixel_5.anisotropy_1 = lobe_0.y;
    pixel_5.along_4 = lobe_0.zw;
    pixel_5.foam_0 = OceanFoam_0(place_6, wind_2, 6.2831854820251465f / (_S662[int(0)].whitecapWaveNumber_0 * 8.8000001907348633f), OceanFoamGathered_0(1.0f - _S657, float3(4.0f * shorter_0.x, 16.0f * float2(shorter_0.y, _S662[int(0)].shorterDivergence_0))), saturate((1.0f - _S658) * _S662[int(0)].foamTrails_0), saturate((1.0f - _S659) * _S660 * _S662[int(0)].foamTrails_0), float2(_S662[int(0)].foamTrailBlur_0, _S662[int(0)].foamTrailCurl_0), max(length(_S630), length(_S631)), _S664.timeSteps_0, _S664.timeRest_0);
    pixel_5.bubbles_0 = 1.0f - _S661;
    pixel_5.up_0 = normalize(float3(place_6.x, _S929, place_6.y));
    pixel_5.wide_0 = sqrt(max(dot(_S630, _S630), dot(_S631, _S631)));
    return pixel_5;
}

float3 NoiseHash_0(int3 p_2)
{
    uint3 _S930 = uint3(p_2) * 1664525U + 1013904223U;
    uint3 v_6 = _S930;
    v_6[int(0)] = v_6[int(0)] + _S930.y * _S930.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    uint3 _S931 = v_6 ^ (v_6 >> 16U);
    v_6 = _S931;
    v_6[int(0)] = v_6[int(0)] + _S931.y * _S931.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    return float3(v_6 >> 8U) * 5.9604644775390625e-08f;
}

float SeabedValueNoise_0(float2 p_3, out float2 gradient_4)
{
    int2 _S932 = int2(floor(p_3));
    float2 f_2 = p_3 - float2(_S932);
    float2 u_1 = f_2 * f_2 * f_2 * (f_2 * (f_2 * 6.0f - 15.0f) + 10.0f);
    float a_3 = NoiseHash_0(int3(_S932, int(0))).x;
    float b_4 = NoiseHash_0(int3(_S932 + int2(int(1), int(0)), int(0))).x;
    float c_1 = NoiseHash_0(int3(_S932 + int2(int(0), int(1)), int(0))).x;
    float _S933 = b_4 - a_3;
    float _S934 = u_1.x;
    float _S935 = c_1 - a_3;
    float _S936 = u_1.y;
    float _S937 = a_3 - b_4 - c_1 + NoiseHash_0(int3(_S932 + int2(int(1), int(1)), int(0))).x;
    float _S938 = _S937 * _S934;
    float value_0 = a_3 + _S933 * _S934 + _S935 * _S936 + _S938 * _S936;
    gradient_4 = 2.0f * (30.0f * f_2 * f_2 * (f_2 * (f_2 - 2.0f) + 1.0f)) * float2(_S933 + _S937 * _S936, _S935 + _S938);
    return 2.0f * value_0 - 1.0f;
}

float3 SeabedNormal_0(float2 place_7)
{
    StructuredBuffer<OceanData_0 > _S939 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    OceanWaves_0 _S940 = _S939[int(0)].waves_0;
    float2 across_4;
    if((_S939[int(0)].waves_0.swell_0.z) > 0.0f)
    {
        across_4 = _S940.swell_0.xy;
    }
    else
    {
        across_4 = _S940.wind_0.xy;
    }
    float4 d_10 = FirstTexCoordDerivatives_0(place_7);
    float fade_1 = saturate(1.0f - max(length(d_10.xy), length(d_10.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) * 20.0f);
    float2 _S941 = (float2)0.0f;
    float2 slopes_15;
    if(fade_1 > 0.0f)
    {
        float2 bendGradient_0;
        float _S942 = SeabedValueNoise_0(place_7 / 0.30000001192092896f, bendGradient_0);
        slopes_15 = 0.0060000000521540642f * cos(62.831855773925781f * dot(place_7, across_4) + 2.0f * _S942) * fade_1 * (62.831855773925781f * across_4 + 6.6666665077209473f * bendGradient_0);
    }
    else
    {
        slopes_15 = _S941;
    }
    return OceanSurfaceNormal_0(float4(slopes_15, 0.0f, 0.0f), 0.0f, place_7, _S939[int(0)].surface_0.y);
}

float GroundPattern_0(float2 uv_5, float contrast_0, uint pattern_0)
{
    float4 d_11 = FirstTexCoordDerivatives_0(uv_5) * gPushConstants_0.metersPerUnit_0;
    float2 _S943 = uv_5 * gPushConstants_0.metersPerUnit_0;
    float2 width_2 = max(abs(d_11.xy), abs(d_11.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) + 9.9999997473787516e-05f;
    if(pattern_0 == 1U)
    {
        float along_5 = (_S943.y - 2.0f * abs(frac(_S943.x / 2.0f) - 0.5f)) * 0.75f;
        float across_5 = (width_2.x + width_2.y) * 0.75f;
        float _S944 = 0.5f * across_5;
        return 1.0f + contrast_0 * (abs(frac(along_5 - _S944) - 0.5f) - abs(frac(along_5 + _S944) - 0.5f)) / across_5;
    }
    float2 _S945 = 0.5f * width_2;
    float2 wave_0 = 2.0f * (abs(frac((_S943 - _S945) * 0.5f) - 0.5f) - abs(frac((_S943 + _S945) * 0.5f) - 0.5f)) / width_2;
    return 1.0f + contrast_0 * wave_0.x * wave_0.y;
}

float4 SampleView_0(TextureView_0 view_16, float2 uv_6)
{
    return gSetGlobalTextures_gTextures_0[view_16.textureId_1].SampleBias(gSetGlobalSamplers_gSamplers_0[view_16.samplerId_1], uv_6, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0);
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

float3x3 TangentFrame_0(float3 normal_21, float3 alongU_0, float handedness_0, TextureView_0 view_18)
{
    float3 alongV_0 = - cross(normal_21, alongU_0) * float(sign(handedness_0));
    float _S946 = view_18.uTransform_0.x;
    float _S947 = view_18.vTransform_0.y;
    float _S948 = view_18.uTransform_0.y;
    float _S949 = view_18.vTransform_0.x;
    float det_0 = _S946 * _S947 - _S948 * _S949;
    float3 _S950;
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_2 = float(sign(det_0));
        float3 v_7 = normalize((alongV_0 * _S946 - alongU_0 * _S948) * s_2);
        _S950 = normalize((alongU_0 * _S947 - alongV_0 * _S949) * s_2);
        alongV_1 = v_7;
    }
    else
    {
        _S950 = alongU_0;
        alongV_1 = alongV_0;
    }
    return float3x3(_S950, alongV_1, normal_21);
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
    float2 uv_7 = ViewTexCoord_0(view_19, texCoord01_5);
    SurfaceDerivatives_0 result_13;
    result_13.dp1_0 = ddx(position_19);
    result_13.dp2_0 = ddy(position_19);
    result_13.duv1_0 = ddx(uv_7);
    result_13.duv2_0 = ddy(uv_7);
    return result_13;
}

float3x3 CotangentFrame_0(float3 normal_22, float3 position_20, TextureView_0 view_20, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_12 = SurfaceDerivativesAt_0(position_20, view_20, texCoord01_6);
    float3 dp2perp_0 = cross(d_12.dp2_0, normal_22);
    float3 dp1perp_0 = cross(normal_22, d_12.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_12.duv1_0.x + dp1perp_0 * d_12.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_12.duv1_0.y + dp1perp_0 * d_12.duv2_0.y;
    float handedness_1;
    if((dot(cross(d_12.dp1_0, d_12.dp2_0), normal_22)) < 0.0f)
    {
        handedness_1 = -1.0f;
    }
    else
    {
        handedness_1 = 1.0f;
    }
    float invmax_0 = handedness_1 * rsqrt(max(max(dot(tangent_1, tangent_1), dot(bitangent_0, bitangent_0)), 9.99999968265522539e-21f));
    return float3x3(tangent_1 * invmax_0, bitangent_0 * invmax_0, normal_22);
}

float3 NormalFromMap_0(uint viewId_2, float scale_5, float3 normal_23, float4 tangent_2, float3 position_21, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);
    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {
        xy_0[int(1)] = - xy_0.y;
    }
    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_5, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S951 = tangent_2.xyz;
    float3 alongU_1 = _S951 - normal_23 * dot(normal_23, _S951);
    float _S952 = tangent_2.w;
    bool _S953;
    if((abs(_S952)) > 0.5f)
    {
        _S953 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S951, _S951));
    }
    else
    {
        _S953 = false;
    }
    if(_S953)
    {
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_23, normalize(alongU_1), _S952, normalView_1)));
    }
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_23, position_21, normalView_1, texCoord01_7)));
}

float3 DebugIndexColor_0(uint index_5)
{
    uint hash_7 = index_5 * 747796405U + 2891336453U;
    uint hash_8 = ((hash_7 >> ((hash_7 >> 28U) + 4U)) ^ hash_7) * 277803737U;
    uint hash_9 = (hash_8 >> 22U) ^ hash_8;
    float3 color_9 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_9 & 255U), float((hash_9 >> 8U) & 255U), float((hash_9 >> 16U) & 255U)) / 255.0f);
    return color_9 * color_9;
}

bool DebugSurfaceValue_0(uint debugView_1, float3 baseColor_0, float3 normal_24, float3 geometryNormal_0, float roughness_9, float metallic_3, float occlusion_0, uint materialId_0, float2 texCoord_0, out float3 value_1)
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
            value_1 = pow(normal_24 * 0.5f + 0.5f, (float3)2.2000000476837158f);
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

float LightWaterDepth_0(uint _S954, int _S955, float3 _S956)
{
    bool _S957;
    if(gLightWaterKnown_0)
    {
        _S957 = all(_S956 == gLightWaterAt_0);
    }
    else
    {
        _S957 = false;
    }
    if(_S957)
    {
        return gLightWaterDepth_0;
    }
    return OceanDepthAt_0(_S954, _S955, _S956, false);
}

float SurroundingIor_0(float3 position_22)
{
    if(Skipped_0(4096U))
    {
        return 1.0f;
    }
    uint _S958 = gPushConstants_0.frameIndex_0;
    bool _S959;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
    {
        _S959 = (LightWaterDepth_0(_S958, int(0), position_22)) > 0.0f;
    }
    else
    {
        _S959 = false;
    }
    float _S960;
    if(_S959)
    {
        _S960 = 1.3400000333786011f;
    }
    else
    {
        _S960 = 1.0f;
    }
    return _S960;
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

float3x3 SurfaceFrame_0(float3 normal_25, float4 tangent_3, float3 position_23, float4 texCoord01_8, TextureView_0 view_21, float faceSign_1)
{
    float3 _S961 = tangent_3.xyz;
    float3 alongU_2 = _S961 - normal_25 * dot(normal_25, _S961);
    float _S962 = tangent_3.w;
    bool _S963;
    if((abs(_S962)) > 0.5f)
    {
        _S963 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S961, _S961));
    }
    else
    {
        _S963 = false;
    }
    if(_S963)
    {
        float3x3 frame_2 = TangentFrame_0(normal_25, normalize(alongU_2), _S962, view_21);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_25);
    }
    return CotangentFrame_0(faceSign_1 * normal_25, position_23, view_21, texCoord01_8);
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
    float3 _S964 = xyz_0 / 1.06850002623559703e-07f;
    xyz_0 = _S964;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S964), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S964), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S964));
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
    float3 _S965 = (float3)0.0f;
    float3 _S966 = (float3)0.99989998340606689f;
    float3 baseIor_0 = Fresnel0ToIor_0(clamp(baseF0_0, _S965, _S966));
    float3 r1_0 = IorToFresnel0_1(baseIor_0, ior_1);
    float3 r23_0 = r1_0 + (1.0f - r1_0) * pow(saturate(1.0f - cosTheta2_0), 5.0f);
    float _S967 = 2.0f * ior_1 * thickness_0 * cosTheta2_0;
    float3 _S968 = 3.1415927410125732f - phi12_0 + select(baseIor_0 < ior_1, (float3)3.1415927410125732f, _S965);
    float3 r123_0 = clamp(r12_0 * r23_0, (float3)9.9999997473787516e-06f, _S966);
    float3 _S969 = sqrt(r123_0);
    float3 rs_0 = t121_0 * t121_0 * r23_0 / (1.0f - r123_0);
    float3 _S970 = r12_0 + rs_0;
    float3 _S971 = rs_0 - t121_0;
    uint m_0 = 1U;
    float3 cm_0 = _S971;
    float3 result_14 = _S970;
    for(;;)
    {
        if(m_0 <= 2U)
        {
        }
        else
        {
            break;
        }
        float3 cm_1 = cm_0 * _S969;
        float _S972 = float(m_0);
        float3 result_15 = result_14 + cm_1 * 2.0f * IridescenceSensitivity_0(_S972 * _S967, _S972 * _S968);
        m_0 = m_0 + 1U;
        cm_0 = cm_1;
        result_14 = result_15;
    }
    return max(result_14, _S965);
}

float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{
    float3 _S973;
    if(attenuationDistance_0 > 0.0f)
    {
        _S973 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));
    }
    else
    {
        _S973 = (float3)1.0f;
    }
    return _S973;
}

float3 ScatterPosition_0(uint _S974, uint _S975, float2 _S976, float _S977)
{
    float4 position_24 = mul(gSetView_gViewData_0[_S974][_S975].inverseViewProjection_1, float4((_S976 + 0.5f - gSetView_gViewData_0[_S974][_S975].viewport_0.xy) / gSetView_gViewData_0[_S974][_S975].viewport_0.zw * 2.0f - 1.0f, _S977, 1.0f));
    return position_24.xyz / position_24.w;
}

float ScatterThickness_0(float2 pixel_6, uint viewId_3, float3 position_25)
{
    float depth_7 = gSetGlobalTextures_gTextures_0[8U].Load(int3(int2(pixel_6), int(0))).x;
    if(depth_7 <= 0.0f)
    {
        return -1.0f;
    }
    return distance(position_25, ScatterPosition_0(gPushConstants_0.frameIndex_0, viewId_3, floor(pixel_6), depth_7));
}

float SheenAlbedo_0(float cosine_2, float roughness_10)
{
    float2 at_23 = saturate(float2(cosine_2, roughness_10)) * 11.0f;
    uint2 _S978 = min(uint2(at_23), uint2(10U, 10U));
    float2 t_4 = at_23 - float2(_S978);
    uint _S979 = _S978.y;
    uint _S980 = _S978.x;
    uint _S981 = _S979 * 12U + _S980;
    float _S982 = t_4.x;
    uint _S983 = (_S979 + 1U) * 12U + _S980;
    return lerp(lerp(kSheenAlbedo_0[_S981], kSheenAlbedo_0[_S981 + 1U], _S982), lerp(kSheenAlbedo_0[_S983], kSheenAlbedo_0[_S983 + 1U], _S982), t_4.y);
}

bool ClusterLights_0(float3 position_26, out uint first_5, out uint count_3)
{
    uint frameIndex_5 = gPushConstants_0.frameIndex_0;
    uint viewId_4 = gShadingViewId_0;
    ClusterView_0 cluster_0 = gSetModelInstances_gClusterViews_0[gPushConstants_0.frameIndex_0].Load(gShadingViewId_0);
    first_5 = 0U;
    count_3 = gPushConstants_0.lightCount_0;
    if((cluster_0.enabled_0) == 0U)
    {
        return false;
    }
    float4 clip_13 = mul(gSetView_gViewData_0[frameIndex_5][viewId_4].viewProjection_1, float4(position_26, 1.0f));
    float2 tiles_1 = float2(16.0f, 9.0f);
    uint2 _S984 = uint2(clamp(floor((clip_13.xy / clip_13.w * 0.5f + 0.5f) * tiles_1), (float2)0.0f, tiles_1 - 1.0f));
    uint2 range_1 = gSetModelInstances_gClusters_0[frameIndex_5].Load(viewId_4 * 3456U + (uint(clamp(floor(log2(1.0f + max(dot(cluster_0.depthPlane_0.xyz, position_26) + cluster_0.depthPlane_0.w, 0.0f) * cluster_0.depthInverseUnit_0) * cluster_0.depthScale_0), 0.0f, 23.0f)) * 9U + _S984.y) * 16U + _S984.x);
    first_5 = range_1.x;
    count_3 = range_1.y;
    return true;
}

float LightFalloff_0(LightData_0 light_9, float3 position_27, out float3 toLight_5)
{
    float attenuation_2;
    if((light_9.type_0) == 0U)
    {
        toLight_5 = - light_9.direction_0.xyz;
        attenuation_2 = 1.0f;
    }
    else
    {
        float3 offset_6 = light_9.positionRange_0.xyz - position_27;
        float _S985 = max(dot(offset_6, offset_6), 9.99999993922529029e-09f);
        toLight_5 = offset_6 * rsqrt(_S985);
        float attenuation_3 = 1.0f / max(_S985 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S986 = light_9.positionRange_0.w;
        if(_S986 > 0.0f)
        {
            float ratio_1 = sqrt(_S985) / _S986;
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
        attenuation_2 = attenuation_2 * LightFog_0(light_9, position_27, toLight_5) * LightClouds_0(light_9, position_27, toLight_5);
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

float OceanLightLevelHeld_0(uint _S987, int _S988, uint _S989, uint _S990, float2 _S991, float _S992, out float2 _S993)
{
    StructuredBuffer<OceanData_0 > _S994 = gSetModelInstances_gOceanData_0[_S987];
    float size_7 = float(_S994[_S988].lightSize_0);
    uint entry_0 = _S989 * 2U + _S990;
    float4 shape_1 = _S994[_S988].lightLevels_0[entry_0];
    float2 shear_0;
    if(_S989 == 0U)
    {
        shear_0 = _S994[_S988].lightShear_0.xy;
    }
    else
    {
        shear_0 = _S994[_S988].lightShear_0.zw;
    }
    _S993 = (_S991 + shear_0 * _S992 - shape_1.xy) / shape_1.z;
    float _S995 = shape_1.w;
    if(!(_S992 < _S995))
    {
        return 0.0f;
    }
    float held_1 = saturate(min(min(_S993.x, _S993.y), size_7 - max(_S993.x, _S993.y)) / 8.0f);
    bool _S996;
    if((_S990 + 1U) < (_S994[_S988].lightLevelCount_0))
    {
        _S996 = _S995 < (_S994[_S988].lightLevels_0[entry_0 + 1U].w);
    }
    else
    {
        _S996 = false;
    }
    float held_2;
    if(_S996)
    {
        held_2 = held_1 * saturate((_S995 - _S992) / (_S995 - OceanLightDepth_0(shape_1, float(_S994[_S988].lightSliceCount_0 - 2U), _S994[_S988].lightSliceCount_0)));
    }
    else
    {
        held_2 = held_1;
    }
    return held_2;
}

float OceanLightHeld_0(uint _S997, int _S998, uint _S999, uint _S1000, float2 _S1001, float _S1002)
{
    StructuredBuffer<OceanData_0 > _S1003 = gSetModelInstances_gOceanData_0[_S997];
    if(_S999 != (_S1003[_S998].light_0))
    {
        return 0.0f;
    }
    float2 at_24;
    uint _S1004 = _S1003[_S998].lightLevelCount_0;
    float held_3;
    if(0U < (_S1003[_S998].lightLevelCount_0))
    {
        held_3 = max(0.0f, OceanLightLevelHeld_0(_S997, _S998, _S1000, 0U, _S1001, _S1002, at_24));
    }
    else
    {
        held_3 = 0.0f;
    }
    float2 at_25;
    if(1U < _S1004)
    {
        held_3 = max(held_3, OceanLightLevelHeld_0(_S997, _S998, _S1000, 1U, _S1001, _S1002, at_25));
    }
    return held_3;
}

float LightWaterHeld_0(uint lightIndex_0, LightData_0 light_10, float3 position_28)
{
    bool _S1005;
    if(Skipped_0(4096U))
    {
        _S1005 = true;
    }
    else
    {
        _S1005 = (light_10.type_0) != 0U;
    }
    if(_S1005)
    {
        return 0.0f;
    }
    uint _S1006 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {
        return 0.0f;
    }
    float _S1007 = LightWaterDepth_0(_S1006, int(0), position_28);
    float _S1008;
    if(_S1007 > 0.0f)
    {
        _S1008 = OceanLightHeld_0(_S1006, int(0), lightIndex_0, 0U, position_28.xz * gPushConstants_0.metersPerUnit_0, _S1007);
    }
    else
    {
        _S1008 = 0.0f;
    }
    return _S1008;
}

int TracedShadowSlot_0(uint lightIndex_1)
{
    ShadowTraceData_0 _S1009 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
    int _S1010;
    if((_S1009.lights_0.x) == lightIndex_1)
    {
        _S1010 = int(0);
    }
    else
    {
        if((_S1009.lights_0.y) == lightIndex_1)
        {
            _S1010 = int(1);
        }
        else
        {
            if((_S1009.lights_0.z) == lightIndex_1)
            {
                _S1010 = int(2);
            }
            else
            {
                if((_S1009.lights_0.w) == lightIndex_1)
                {
                    _S1010 = int(3);
                }
                else
                {
                    _S1010 = int(-1);
                }
            }
        }
    }
    return _S1010;
}

struct ShadowMapPlace_0
{
    ShadowData_0 view_22;
    float2 uv_8;
    float depth_8;
};

uint PlaceInShadowMap_0(uint lightIndex_2, LightData_0 light_11, float3 position_29, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_8)
{
    float4x4 _S1011 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1012 = (float4)0.0f;
    ShadowData_0 _S1013 = { _S1011, _S1011, _S1012, _S1012, (uint4)0U };
    float2 _S1014 = (float2)0.0f;
    place_8.view_22 = _S1013;
    place_8.uv_8 = _S1014;
    place_8.depth_8 = 0.0f;
    uint frameIndex_6 = gPushConstants_0.frameIndex_0;
    uint first_6 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_2);
    if(first_6 == 4294967295U)
    {
        return 1U;
    }
    bool _S1015;
    uint viewIndex_0;
    if((light_11.type_0) == 1U)
    {
        float3 d_13 = position_29 - light_11.positionRange_0.xyz;
        float3 a_4 = abs(d_13);
        float _S1016 = a_4.x;
        float _S1017 = a_4.y;
        if(_S1016 >= _S1017)
        {
            _S1015 = _S1016 >= (a_4.z);
        }
        else
        {
            _S1015 = false;
        }
        if(_S1015)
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
            if(_S1017 >= (a_4.z))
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
        viewIndex_0 = first_6 + viewIndex_0;
    }
    else
    {
        viewIndex_0 = first_6;
    }
    float2 atlasSize_0;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_0[int(0)], atlasSize_0[int(1)]);
    float2 _S1018 = 1.0f / atlasSize_0;
    uint _S1019;
    if((light_11.type_0) == 0U)
    {
        _S1019 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    }
    else
    {
        _S1019 = 1U;
    }
    uint cascade_4 = 0U;
    for(;;)
    {
        if(cascade_4 < _S1019)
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
            texelSize_1 = texelSize_0 * length(position_29 - light_11.positionRange_0.xyz);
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
        float _S1020 = min(abs(nDotL_1), 1.0f);
        float4 clip_14 = mul(shadow_2.viewProjection_0, float4(position_29 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S1020 * _S1020))), 1.0f));
        float _S1021 = clip_14.w;
        if(_S1021 <= 0.0f)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float3 ndc_1 = clip_14.xyz / _S1021;
        float2 local_1 = ndc_1.xy * 0.5f + 0.5f;
        float2 _S1022 = shadow_2.atlasRect_0.zw;
        float2 margin_0 = 2.5f * _S1018 / _S1022;
        if(any(local_1 < margin_0))
        {
            _S1015 = true;
        }
        else
        {
            _S1015 = any(local_1 > (1.0f - margin_0));
        }
        bool _S1023;
        if(_S1015)
        {
            _S1023 = true;
        }
        else
        {
            _S1023 = (ndc_1.z) < 0.0f;
        }
        if(_S1023)
        {
            cascade_4 = cascade_4 + 1U;
            continue;
        }
        float _S1024 = ndc_1.z;
        if(_S1024 > 1.0f)
        {
            return 2U;
        }
        place_8.view_22 = shadow_2;
        place_8.uv_8 = shadow_2.atlasRect_0.xy + local_1 * _S1022;
        place_8.depth_8 = _S1024;
        return 0U;
    }
    return 1U;
}

float ShadowTexelSize_0(ShadowData_0 view_23, float toLightDistance_0)
{
    float _S1025 = view_23.params_0.x;
    float _S1026;
    if((view_23.params_0.y) > 0.0f)
    {
        _S1026 = toLightDistance_0;
    }
    else
    {
        _S1026 = 1.0f;
    }
    return _S1025 * _S1026;
}

float ShadowViewDistance_0(ShadowData_0 view_24, float depth_9)
{
    float n_4 = view_24.params_0.z;
    float f_3 = view_24.params_0.w;
    float _S1027;
    if((view_24.params_0.y) > 0.0f)
    {
        _S1027 = n_4 * f_3 / max(n_4 + depth_9 * (f_3 - n_4), 9.999999960041972e-13f);
    }
    else
    {
        _S1027 = f_3 - depth_9 * (f_3 - n_4);
    }
    return _S1027;
}

float ShadowPenumbraHalfWidth_0(LightData_0 light_12, float d_14, float s_3)
{
    float _S1028;
    if((light_12.type_0) == 0U)
    {
        _S1028 = d_14 * tan(light_12.size_0);
    }
    else
    {
        _S1028 = light_12.size_0 * d_14 / max(s_3 - d_14, 0.0010000000474974513f);
    }
    return _S1028;
}

float ShadowMapFilter_0(float2 uv_9, float depth_10)
{
    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S1029 = 1.0f / atlasSize_1;
    int y_2 = int(-1);
    float lit_3 = 0.0f;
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
            float2 st_0 = (uv_9 + float2(float(x_5), float(y_2)) * _S1029) * atlasSize_1 - 0.5f;
            float2 base_0 = floor(st_0);
            float2 f_4 = st_0 - base_0;
            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_0 + 1.0f) * _S1029);
            float4 visible_0 = select(stored_0 <= depth_10, (float4)1.0f, (float4)0.0f);
            float _S1030 = f_4.x;
            float lit_4 = lit_3 + lerp(lerp(visible_0.w, visible_0.z, _S1030), lerp(visible_0.x, visible_0.y, _S1030), f_4.y);
            x_5 = x_5 + int(1);
            lit_3 = lit_4;
        }
        y_2 = y_2 + int(1);
    }
    return lit_3 / 9.0f;
}

void ShadowBasis_0(float3 n_5, out float3 t_5, out float3 b_5)
{
    float _S1031 = n_5.z;
    float s_4;
    if(_S1031 >= 0.0f)
    {
        s_4 = 1.0f;
    }
    else
    {
        s_4 = -1.0f;
    }
    float a_5 = -1.0f / (s_4 + _S1031);
    float _S1032 = n_5.x;
    float _S1033 = n_5.y;
    float c_2 = _S1032 * _S1033 * a_5;
    t_5 = float3(1.0f + s_4 * _S1032 * _S1032 * a_5, s_4 * c_2, - s_4 * _S1032);
    b_5 = float3(c_2, s_4 + _S1033 * _S1033 * a_5, - _S1033);
    return;
}

float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_9, float3 position_30, float3 normal_26, float texelSize_2)
{
    float3 t_6;
    float3 b_6;
    ShadowBasis_0(normal_26, t_6, b_6);
    float3  _S1034[int(3)] = { position_30, position_30 + t_6 * texelSize_2, position_30 + b_6 * texelSize_2 };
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
        float4 clip_15 = mul(place_9.view_22.viewProjection_0, float4(_S1034[i_0], 1.0f));
        float3 ndc_2 = clip_15.xyz / max(clip_15.w, 9.99999997475242708e-07f);
        projected_0[i_0] = float3(place_9.view_22.atlasRect_0.xy + (ndc_2.xy * 0.5f + 0.5f) * place_9.view_22.atlasRect_0.zw, ndc_2.z);
        i_0 = i_0 + 1U;
    }
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S1035 = du_0.x;
    float _S1036 = dv_0.y;
    float _S1037 = du_0.y;
    float _S1038 = dv_0.x;
    float determinant_0 = _S1035 * _S1036 - _S1037 * _S1038;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {
        return (float2)0.0f;
    }
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S1036 - dzV_0 * _S1037, dzV_0 * _S1035 - dzU_0 * _S1038) / determinant_0;
}

float InterleavedGradientNoise_0(float2 pixel_7)
{
    return frac(52.982917785644531f * frac(dot(pixel_7, float2(0.067110560834407806f, 0.0058371499180793762f))));
}

float ShadowMapSoft_0(ShadowMapPlace_0 place_10, LightData_0 light_13, float3 position_31, float3 geometryNormal_2)
{
    float toLightDistance_1;
    if((light_13.type_0) == 0U)
    {
        toLightDistance_1 = 1.0e+09f;
    }
    else
    {
        toLightDistance_1 = length(light_13.positionRange_0.xyz - position_31);
    }
    float texelSize_3 = ShadowTexelSize_0(place_10.view_22, toLightDistance_1);
    float widest_0 = ShadowPenumbraHalfWidth_0(light_13, max(ShadowViewDistance_0(place_10.view_22, place_10.depth_8) - place_10.view_22.params_0.z, 0.0f), toLightDistance_1) / texelSize_3;
    bool _S1039;
    if((light_13.size_0) <= 0.0f)
    {
        _S1039 = true;
    }
    else
    {
        _S1039 = widest_0 < 1.5f;
    }
    if(_S1039)
    {
        float _S1040 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1040;
    }
    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_1 = 1.0f / atlasSize_2;
    float2 _S1041 = place_10.view_22.atlasRect_0.xy;
    float2 _S1042 = _S1041 + texel_1;
    float2 _S1043 = _S1041 + place_10.view_22.atlasRect_0.zw - texel_1;
    float2 gradient_5 = ShadowReceiverGradient_0(place_10, position_31, geometryNormal_2, texelSize_3);
    float _S1044 = abs(dot(abs(gradient_5), texel_1)) * 2.0f + 9.9999997473787516e-06f;
    float _S1045 = InterleavedGradientNoise_0(float2(gFragmentPixel_0)) * 6.2831854820251465f;
    float _S1046 = min(widest_0, 16.0f);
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
        float _S1047 = float(tapIt_1);
        float angle_3 = _S1047 * 2.3999631404876709f;
        float2 uv_10 = clamp(place_10.uv_8 + _S1046 * sqrt((_S1047 + 0.5f) / 16.0f) * float2(cos(angle_3), sin(angle_3)) * texel_1, _S1042, _S1043);
        float stored_1 = gSetGlobalTextures_gTextures_0[11U].Load(int3(int2(uv_10 * atlasSize_2), int(0))).x;
        float plane_0 = place_10.depth_8 + dot(gradient_5, uv_10 - place_10.uv_8);
        if(stored_1 > (plane_0 + _S1044))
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
    float _S1048 = min(ShadowPenumbraHalfWidth_0(light_13, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S1048 < 1.5f)
    {
        float _S1049 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);
        return _S1049;
    }
    tapIt_1 = 0U;
    float lit_5 = 0.0f;
    for(;;)
    {
        if(tapIt_1 < 16U)
        {
        }
        else
        {
            break;
        }
        float _S1050 = float(tapIt_1);
        float angle_4 = _S1050 * 2.3999631404876709f + _S1045;
        float2 st_1 = clamp(place_10.uv_8 + _S1048 * sqrt((_S1050 + 0.5f) / 16.0f) * float2(cos(angle_4), sin(angle_4)) * texel_1, _S1042, _S1043) * atlasSize_2 - 0.5f;
        float2 base_1 = floor(st_1);
        float2 f_5 = st_1 - base_1;
        float2 corner_4 = (base_1 + 0.5f) * texel_1 - place_10.uv_8;
        float4 plane_1 = place_10.depth_8 + float4(dot(gradient_5, corner_4 + float2(0.0f, texel_1.y)), dot(gradient_5, corner_4 + texel_1), dot(gradient_5, corner_4 + float2(texel_1.x, 0.0f)), dot(gradient_5, corner_4));
        float4 stored_2 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_1 + 1.0f) * texel_1);
        float4 visible_1 = select(stored_2 <= (plane_1 + _S1044), (float4)1.0f, (float4)0.0f);
        float _S1051 = f_5.x;
        float lit_6 = lit_5 + lerp(lerp(visible_1.w, visible_1.z, _S1051), lerp(visible_1.x, visible_1.y, _S1051), f_5.y);
        tapIt_1 = tapIt_1 + 1U;
        lit_5 = lit_6;
    }
    return lit_5 / 16.0f;
}

float3 ShadowTransmittance_0(ShadowMapPlace_0 place_11, bool receives_0)
{
    float2 size_8;
    gSetGlobalTextures_gTextures_0[81U].GetDimensions(size_8[int(0)], size_8[int(1)]);
    bool _S1052 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S1053 = place_11.view_22.atlasRect_0.xy;
    float2 _S1054 = _S1053 * size_8;
    float2 _S1055 = (_S1053 + place_11.view_22.atlasRect_0.zw) * size_8 - 1.0f;
    float2 st_2 = place_11.uv_8 * size_8 - 0.5f;
    float2 base_2 = floor(st_2);
    float2 f_6 = st_2 - base_2;
    float2 inverse_1 = 1.0f - f_6;
    float2 _S1056 = 3.0f * f_6;
    float2 _S1057 = _S1056 * f_6;
    float2 _S1058 = _S1057 * f_6;
    float2  _S1059[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_6 * f_6 + _S1058) / 6.0f, (1.0f + _S1056 + _S1057 - _S1058) / 6.0f, f_6 * f_6 * f_6 / 6.0f };
    float3 _S1060 = (float3)0.0f;
    int y_3 = int(0);
    float3 through_1 = _S1060;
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
            float4 texel_2 = gSetGlobalTextures_gTextures_0[81U].Load(int3(int2(clamp(base_2 + float2(float(x_6 - int(1)), float(y_3 - int(1))), _S1054, _S1055)), int(0)));
            bool behind_2 = (place_11.depth_8) < (texel_2.w);
            float3 value_2;
            if(_S1052)
            {
                float _S1061;
                if(behind_2)
                {
                    _S1061 = 0.0f;
                }
                else
                {
                    _S1061 = 1.0f;
                }
                if(receives_0)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = _S1060;
                }
                value_2 = _S1061 + value_2;
            }
            else
            {
                if(behind_2)
                {
                    value_2 = texel_2.xyz;
                }
                else
                {
                    value_2 = (float3)1.0f;
                }
            }
            float3 through_2 = through_1 + _S1059[x_6].x * _S1059[y_3].y * value_2;
            x_6 = x_6 + int(1);
            through_1 = through_2;
        }
        y_3 = y_3 + int(1);
    }
    return through_1;
}

float3 ShadowFactor_0(uint lightIndex_3, LightData_0 light_14, float3 position_32, float3 geometryNormal_3, float3 toLight_7)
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
    bool _S1062 = slot_0 >= int(0);
    float shadow_3;
    if(_S1062)
    {
        shadow_3 = gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];
    }
    else
    {
        shadow_3 = 1.0f;
    }
    bool _S1063;
    if(_S1062)
    {
        if(!transmittance_0)
        {
            _S1063 = true;
        }
        else
        {
            _S1063 = shadow_3 <= 0.0f;
        }
    }
    else
    {
        _S1063 = false;
    }
    if(_S1063)
    {
        return (float3)shadow_3;
    }
    ShadowMapPlace_0 place_12;
    uint _S1064 = PlaceInShadowMap_0(lightIndex_3, light_14, position_32, geometryNormal_3, toLight_7, place_12);
    if(_S1064 != 0U)
    {
        return (float3)shadow_3;
    }
    if(slot_0 < int(0))
    {
        float _S1065 = ShadowMapSoft_0(place_12, light_14, position_32, geometryNormal_3);
        shadow_3 = _S1065;
    }
    if(transmittance_0)
    {
        _S1063 = shadow_3 > 0.0f;
    }
    else
    {
        _S1063 = false;
    }
    float3 _S1066;
    if(_S1063)
    {
        _S1066 = shadow_3 * ShadowTransmittance_0(place_12, !gShadingTransmissive_0);
    }
    else
    {
        _S1066 = (float3)shadow_3;
    }
    return _S1066;
}

float OceanFresnelIn_0(float cosine_3)
{
    float sine_1 = sqrt(max(1.0f - cosine_3 * cosine_3, 0.0f)) / 1.3400000333786011f;
    float cosineOut_0 = sqrt(1.0f - sine_1 * sine_1);
    float _S1067 = 1.3400000333786011f * cosineOut_0;
    float s_5 = (cosine_3 - _S1067) / (cosine_3 + _S1067);
    float _S1068 = 1.3400000333786011f * cosine_3;
    float p_4 = (cosineOut_0 - _S1068) / (cosineOut_0 + _S1068);
    return 0.5f * (s_5 * s_5 + p_4 * p_4);
}

float OceanLightMean_0(float cosine_4)
{
    return cosine_4 * (1.0f - OceanFresnelIn_0(cosine_4));
}

float3 OceanSeenOptics_0(float3 optics_0)
{
    float _S1069 = optics_0.x;
    float scattering_1 = _S1069 * optics_0.y;
    float _S1070 = optics_0.z;
    float cone_2 = 0.54553759098052979f * scattering_1 * (1.0f - _S1070);
    float _S1071 = _S1069 - cone_2;
    float _S1072 = scattering_1 - cone_2;
    return float3(_S1071, _S1072 / _S1071, scattering_1 * _S1070 / max(_S1072, 9.999999960041972e-13f));
}

float3 OceanWaterLeft_0(uint _S1073, int _S1074, float _S1075)
{
    StructuredBuffer<OceanData_0 > _S1076 = gSetModelInstances_gOceanData_0[_S1073];
    float3 _S1077 = (float3)0.0f;
    uint it_0 = 0U;
    float3 left_3 = _S1077;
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
        float3 left_4 = left_3 + _S1076[_S1074].waterRgb_0[it_0].xyz * exp(- OceanSeenOptics_0(_S1076[_S1074].waterOptics_0[it_0].xyz).x * _S1075);
        it_0 = it_0 + 1U;
        left_3 = left_4;
    }
    return max(left_3, _S1077);
}

uint OceanLightImageWidth_0(uint _S1078, int _S1079)
{
    return gSetModelInstances_gOceanData_0[_S1078][_S1079].lightSize_0 * 4U;
}

uint OceanLightImageHeight_0(uint _S1080, int _S1081)
{
    return gSetModelInstances_gOceanData_0[_S1080][_S1081].lightSize_0 * (gSetModelInstances_gOceanData_0[_S1080][_S1081].lightSliceCount_0 / 4U) * gSetModelInstances_gOceanData_0[_S1080][_S1081].lightLevelCount_0 * gSetModelInstances_gOceanData_0[_S1080][_S1081].lightSideCount_0;
}

float2 OceanLightLevelAt_0(uint _S1082, int _S1083, uint _S1084, uint _S1085, float2 _S1086, float _S1087)
{
    float size_9 = float(gSetModelInstances_gOceanData_0[_S1082][_S1083].lightSize_0);
    float _S1088 = gSetModelInstances_gOceanData_0[_S1082][_S1083].lightLevels_0[_S1084 * 2U + _S1085].z;
    float slice_1 = float(gSetModelInstances_gOceanData_0[_S1082][_S1083].lightSliceCount_0 - 1U) * sqrt(saturate((_S1087 - _S1088) / (gSetModelInstances_gOceanData_0[_S1082][_S1083].lightLevels_0[_S1084 * 2U + _S1085].w - _S1088)));
    uint _S1089 = min(uint(slice_1), gSetModelInstances_gOceanData_0[_S1082][_S1083].lightSliceCount_0 - 2U);
    float2 _S1090 = clamp(_S1086, (float2)0.5f, (float2)(size_9 - 0.5f));
    float2 _S1091 = float2(float(OceanLightImageWidth_0(_S1082, _S1083)), float(OceanLightImageHeight_0(_S1082, _S1083)));
    uint _S1092 = (_S1084 * gSetModelInstances_gOceanData_0[_S1082][_S1083].lightLevelCount_0 + _S1085) * gSetModelInstances_gOceanData_0[_S1082][_S1083].lightSliceCount_0 + _S1089;
    float2  focusings_0[int(2)];
    focusings_0[0U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(_S1092 % 4U, _S1092 / 4U)) * size_9 + _S1090) / _S1091, 0.0f).xy;
    uint instance_6 = _S1092 + 1U;
    focusings_0[1U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(instance_6 % 4U, instance_6 / 4U)) * size_9 + _S1090) / _S1091, 0.0f).xy;
    float2 focusing_0 = lerp(focusings_0[int(0)], focusings_0[int(1)], (float2)saturate(slice_1 - float(_S1089)));
    float _S1093 = focusing_0.y;
    return float2(lerp(_S1093, focusing_0.x, saturate(_S1087 / _S1088)), _S1093);
}

float OceanLightFocusing_0(uint _S1094, int _S1095, uint _S1096, uint _S1097, float2 _S1098, float _S1099, float2 _S1100, out float _S1101, out float _S1102)
{
    StructuredBuffer<OceanData_0 > _S1103 = gSetModelInstances_gOceanData_0[_S1094];
    _S1101 = 1.0f;
    _S1102 = 0.0f;
    if(_S1096 != (_S1103[_S1095].light_0))
    {
        return 1.0f;
    }
    float  helds_0[int(2)];
    float2  ats_0[int(2)];
    helds_0[0U] = 0.0f;
    float2 _S1104 = (float2)0.0f;
    ats_0[0U] = _S1104;
    uint _S1105 = _S1103[_S1095].lightLevelCount_0;
    if(0U < (_S1103[_S1095].lightLevelCount_0))
    {
        float _S1106 = OceanLightLevelHeld_0(_S1094, _S1095, _S1097, 0U, _S1098, _S1099, ats_0[0U]);
        helds_0[0U] = _S1106;
        ats_0[0U] = ats_0[0U] + _S1100 * 1.5f;
    }
    helds_0[1U] = 0.0f;
    ats_0[1U] = _S1104;
    if(1U < _S1105)
    {
        float _S1107 = OceanLightLevelHeld_0(_S1094, _S1095, _S1097, 1U, _S1098, _S1099, ats_0[1U]);
        helds_0[1U] = _S1107;
        ats_0[1U] = ats_0[1U] + _S1100 * 1.5f;
    }
    float2 _S1108 = (float2)1.0f;
    bool _S1109;
    if((helds_0[1U]) > 0.0f)
    {
        _S1109 = !((helds_0[0U]) >= 1.0f);
    }
    else
    {
        _S1109 = false;
    }
    float2 light_15;
    if(_S1109)
    {
        float2 _S1110 = lerp(_S1108, OceanLightLevelAt_0(_S1094, _S1095, _S1097, 1U, ats_0[1U], _S1099), (float2)helds_0[1U]);
        _S1101 = _S1101 * (1.0f - helds_0[1U]);
        light_15 = _S1110;
    }
    else
    {
        light_15 = _S1108;
    }
    if((helds_0[0U]) > 0.0f)
    {
        float2 _S1111 = lerp(light_15, OceanLightLevelAt_0(_S1094, _S1095, _S1097, 0U, ats_0[0U], _S1099), (float2)helds_0[0U]);
        _S1101 = _S1101 * (1.0f - helds_0[0U]);
        light_15 = _S1111;
    }
    float _S1112 = light_15.x;
    _S1102 = _S1112 - light_15.y;
    return _S1112;
}

float3 LightWater_0(uint lightIndex_4, LightData_0 light_16, float3 position_33, float3 geometryNormal_4, inout float3 toLight_8, float3 shadow_4, out float3 unfocused_0, out float swing_0)
{
    unfocused_0 = (float3)0.0f;
    swing_0 = 0.0f;
    if(Skipped_0(4096U))
    {
        return shadow_4;
    }
    uint _S1113 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1114 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1114[int(0)].present_0) == 0U)
    {
        return shadow_4;
    }
    float metersPerUnit_3 = gPushConstants_0.metersPerUnit_0;
    float _S1115 = LightWaterDepth_0(_S1113, int(0), position_33);
    if((light_16.type_0) == 0U)
    {
        if(!(_S1115 > 0.0f))
        {
            return shadow_4;
        }
        float cosine_5 = saturate(toLight_8.y);
        float2 across_6 = toLight_8.xz / 1.3400000333786011f;
        float bent_0 = sqrt(max(1.0f - dot(across_6, across_6), 9.99999997475242708e-07f));
        toLight_8 = float3(across_6.x, bent_0, across_6.y);
        float3 through_3 = OceanLightMean_0(cosine_5) / bent_0 * OceanWaterLeft_0(_S1113, int(0), _S1115 / bent_0);
        if(lightIndex_4 != (_S1114[int(0)].light_0))
        {
            return through_3 * shadow_4;
        }
        float rest_0;
        float _S1116 = OceanLightFocusing_0(_S1113, int(0), lightIndex_4, 0U, position_33.xz * metersPerUnit_3, _S1115, geometryNormal_4.xz, rest_0, swing_0);
        unfocused_0 = through_3;
        return through_3 * (_S1116 + (shadow_4 - 1.0f) * rest_0);
    }
    float lightDepth_0 = (_S1114[int(0)].surface_0.x - light_16.positionRange_0.y) * metersPerUnit_3;
    bool _S1117 = _S1115 > 0.0f;
    bool _S1118;
    if(!_S1117)
    {
        _S1118 = !(lightDepth_0 > 0.0f);
    }
    else
    {
        _S1118 = false;
    }
    if(_S1118)
    {
        return shadow_4;
    }
    float meters_0 = distance(light_16.positionRange_0.xyz, position_33) * metersPerUnit_3;
    if(_S1117)
    {
        _S1118 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1118 = false;
    }
    float under_4;
    if(_S1118)
    {
        under_4 = 1.0f;
    }
    else
    {
        under_4 = max(_S1115, lightDepth_0) / max(abs(_S1115 - lightDepth_0), 9.99999997475242708e-07f);
    }
    float3 _S1119 = OceanWaterLeft_0(_S1113, int(0), meters_0 * under_4);
    if(_S1117)
    {
        _S1118 = lightDepth_0 > 0.0f;
    }
    else
    {
        _S1118 = false;
    }
    float3 _S1120;
    if(_S1118)
    {
        _S1120 = _S1119;
    }
    else
    {
        _S1120 = (1.0f - OceanFresnelIn_0(abs(toLight_8.y))) * _S1119;
    }
    return _S1120 * shadow_4;
}

float3 LightAttenuationWater_0(uint lightIndex_5, LightData_0 light_17, float3 position_34, float3 geometryNormal_5, out float3 toLight_9, out float3 unfocused_1, out float swing_1)
{
    float3 _S1121 = (float3)0.0f;
    unfocused_1 = _S1121;
    swing_1 = 0.0f;
    float falloff_0 = LightFalloff_0(light_17, position_34, toLight_9);
    if(falloff_0 <= 0.0f)
    {
        return _S1121;
    }
    float3 shadow_5;
    if((LightWaterHeld_0(lightIndex_5, light_17, position_34)) < 1.0f)
    {
        float3 _S1122 = ShadowFactor_0(lightIndex_5, light_17, position_34, geometryNormal_5, toLight_9);
        shadow_5 = _S1122;
    }
    else
    {
        shadow_5 = (float3)1.0f;
    }
    float3 attenuation_4 = LightWater_0(lightIndex_5, light_17, position_34, geometryNormal_5, toLight_9, shadow_5, unfocused_1, swing_1);
    unfocused_1 = unfocused_1 * falloff_0;
    return falloff_0 * attenuation_4;
}

float3 LightAttenuationWater_1(uint lightIndex_6, LightData_0 light_18, float3 position_35, float3 geometryNormal_6, out float3 toLight_10)
{
    float3 unfocused_2;
    float swing_2;
    float3 _S1123 = LightAttenuationWater_0(lightIndex_6, light_18, position_35, geometryNormal_6, toLight_10, unfocused_2, swing_2);
    return _S1123;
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
    float3 normal_27;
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

float3 ScatterLight_0(Surface_0 surface_3, float3 view_25, float3 position_36, float3 albedo_4, float3 throughVolume_0)
{
    float _S1124 = max(dot(surface_3.normal_27, view_25), 9.9999997473787516e-05f);
    float _S1125 = max(surface_3.sheenColor_0.x, max(surface_3.sheenColor_0.y, surface_3.sheenColor_0.z));
    float _S1126 = position_36.y;
    float _S1127 = 1.0f - _S1125 * SheenAlbedo_0(_S1124, surface_3.sheenRoughness_0);
    float3 _S1128 = (surface_3.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_3.normal_27, _S1126) * albedo_4 + EnvironmentIrradiance_0(int(0), - surface_3.normal_27, _S1126) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_3.f0_4, surface_3.f90_3, surface_3.roughness_11, _S1124)) * _S1127;
    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S1129 = ClusterLights_0(position_36, clusterFirst_0, clusterCount_0);
    uint clusterIt_0 = 0U;
    float3 result_16 = _S1128;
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
        if(_S1129)
        {
            lightIt_1 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_0 + clusterIt_0);
        }
        else
        {
            lightIt_1 = clusterIt_0;
        }
        LightData_0 light_19 = gSetModelInstances_gLights_0.Load(lightIt_1);
        float3 toLight_11;
        float3 attenuation_5 = LightAttenuationWater_1(lightIt_1, light_19, position_36, surface_3.geometryNormal_7, toLight_11);
        if(all(attenuation_5 <= 0.0f))
        {
            clusterIt_0 = clusterIt_0 + 1U;
            continue;
        }
        float nDotL_2 = dot(surface_3.normal_27, toLight_11);
        bool _S1130 = nDotL_2 >= 0.0f;
        float3 lit_7;
        if(_S1130)
        {
            lit_7 = nDotL_2 * albedo_4;
        }
        else
        {
            lit_7 = - nDotL_2 * throughVolume_0;
        }
        float3 _S1131;
        if(_S1130)
        {
            _S1131 = toLight_11;
        }
        else
        {
            _S1131 = toLight_11 - 2.0f * nDotL_2 * surface_3.normal_27;
        }
        float3 lit_8 = lit_7 * (1.0f - FresnelSchlick_0(surface_3.f0_4, surface_3.f90_3, saturate(dot(view_25, normalize(_S1131 + view_25)))));
        float3 lit_9;
        if(_S1125 > 0.0f)
        {
            lit_9 = lit_8 * min(_S1127, 1.0f - _S1125 * SheenAlbedo_0(abs(nDotL_2), surface_3.sheenRoughness_0));
        }
        else
        {
            lit_9 = lit_8;
        }
        result_16 = result_16 + lit_9 / 3.1415927410125732f * light_19.intensity_0.xyz * attenuation_5;
        clusterIt_0 = clusterIt_0 + 1U;
    }
    return result_16 * surface_3.diffuseTransmission_1 * surface_3.diffuseTransmissionColor_0;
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

float ClearcoatFresnel_0(Surface_0 surface_4, float3 view_26)
{
    return surface_4.clearcoat_1 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, max(dot(surface_4.clearcoatNormal_0, view_26), 9.9999997473787516e-05f)).x;
}

static float2 gShadingAway_0 = (float2)0.0f;

float3 DominantDirection_0(float3 n_6, float3 r_10, float roughness_12)
{
    float a_6 = roughness_12 * roughness_12;
    float _S1132 = 1.0f - a_6;
    return normalize(lerp(n_6, r_10, (float3)(_S1132 * (sqrt(_S1132) + a_6))));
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

float2 TracedRandom_0(uint2 pixel_9, uint index_6)
{
    float2 _S1133 = float2(pixel_9);
    return frac(float2(InterleavedGradientNoise_0(_S1133), InterleavedGradientNoise_0((_S1133 + 17.0f).yx)) + float(index_6 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}

float2 TracedRandom_1(uint2 pixel_10)
{
    return TracedRandom_0(pixel_10, TracedFrame_0());
}

float3 TracedVisibleNormal_0(float3 view_27, float alpha_0, float2 u_2)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_27.x, alpha_0 * view_27.y, view_27.z));
    float _S1134 = stretched_0.x;
    float _S1135 = stretched_0.y;
    float lengthSquared_0 = _S1134 * _S1134 + _S1135 * _S1135;
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {
        t1_0 = float3(- _S1135, _S1134, 0.0f) * rsqrt(lengthSquared_0);
    }
    else
    {
        t1_0 = float3(1.0f, 0.0f, 0.0f);
    }
    float r_11 = sqrt(u_2.x);
    float phi_0 = 6.2831854820251465f * u_2.y;
    float p1_0 = r_11 * cos(phi_0);
    float s_6 = 0.5f * (1.0f + stretched_0.z);
    float _S1136 = 1.0f - p1_0 * p1_0;
    float p2_0 = (1.0f - s_6) * sqrt(max(_S1136, 0.0f)) + s_6 * (r_11 * sin(phi_0));
    float3 normal_28 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S1136 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_28.x, alpha_0 * normal_28.y, max(normal_28.z, 9.99999997475242708e-07f)));
}

float3 LightAttenuation_0(uint lightIndex_7, LightData_0 light_21, float3 position_37, float3 geometryNormal_8, out float3 toLight_12)
{
    float attenuation_6 = LightFalloff_0(light_21, position_37, toLight_12);
    if(attenuation_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 _S1137 = ShadowFactor_0(lightIndex_7, light_21, position_37, geometryNormal_8, toLight_12);
    return attenuation_6 * _S1137;
}

float3 SeaBelowLocal_0(Surface_0 surface_5, float3 z_4, float3 direction_20)
{
    float along_6 = dot(z_4, direction_20);
    if((surface_5.anisotropy_2) > 0.0f)
    {
        return float3(dot(surface_5.anisotropyT_0, direction_20), dot(surface_5.anisotropyB_0, direction_20), along_6);
    }
    return float3(sqrt(max(1.0f - along_6 * along_6, 0.0f)), 0.0f, along_6);
}

float OceanLobeSeen_0(float2 alphas_0, float3 direction_21)
{
    float z_5 = abs(direction_21.z);
    if(z_5 <= 0.0f)
    {
        return 0.0f;
    }
    float _S1138 = alphas_0.x;
    float _S1139 = direction_21.x;
    float _S1140 = alphas_0.y;
    float _S1141 = direction_21.y;
    float across_7 = sqrt(_S1138 * _S1138 * _S1139 * _S1139 + _S1140 * _S1140 * _S1141 * _S1141);
    if(across_7 <= (9.99999971718068537e-10f * z_5))
    {
        return 1.0f;
    }
    float a_7 = z_5 / across_7;
    return 1.0f / (1.0f + max(OceanNormalCdf_0(a_7 * sqrt(2.0f)) - 1.0f + exp(- a_7 * a_7) / (2.0f * a_7 * sqrt(3.1415927410125732f)), 0.0f));
}

float OceanLobeDistribution_0(float2 alphas_1, float3 m_1)
{
    float _S1142 = m_1.z;
    if(_S1142 <= 0.0f)
    {
        return 0.0f;
    }
    float z2_0 = _S1142 * _S1142;
    float _S1143 = m_1.x;
    float _S1144 = alphas_1.x;
    float _S1145 = m_1.y;
    float _S1146 = alphas_1.y;
    return exp(- ((_S1143 * _S1143 / (_S1144 * _S1144) + _S1145 * _S1145 / (_S1146 * _S1146)) / z2_0)) / (3.1415927410125732f * _S1144 * _S1146 * z2_0 * z2_0);
}

float OceanFresnelOut_0(float cosine_7)
{
    float sine_2 = sqrt(max(1.0f - cosine_7 * cosine_7, 0.0f)) * 1.3400000333786011f;
    if(sine_2 >= 1.0f)
    {
        return 1.0f;
    }
    float cosineOut_1 = sqrt(1.0f - sine_2 * sine_2);
    float _S1147 = 1.3400000333786011f * cosine_7;
    float s_7 = (_S1147 - cosineOut_1) / (_S1147 + cosineOut_1);
    float _S1148 = 1.3400000333786011f * cosineOut_1;
    float p_5 = (_S1148 - cosine_7) / (_S1148 + cosine_7);
    return 0.5f * (s_7 * s_7 + p_5 * p_5);
}

float CloudShaftAt_0(uint _S1149, int _S1150, float3 _S1151, float3 _S1152)
{
    float _S1153;
    if((gSetModelInstances_gAerialPerspectiveData_0[_S1149][_S1150].cloudShafts_0) != 0U)
    {
        _S1153 = CloudShadowAt_0(_S1149, _S1150, _S1151, _S1152);
    }
    else
    {
        _S1153 = 1.0f;
    }
    return _S1153;
}

void FogToSkyFrom_0(uint _S1154, int _S1155, float3 _S1156, float3 _S1157, float _S1158, out float3 _S1159, out float3 _S1160)
{
    FogToSky_0(_S1154, _S1155, _S1156, _S1157.y, _S1158, CloudShaftAt_0(_S1154, _S1155, _S1157, gSetModelInstances_gAerialPerspectiveData_0[_S1154][_S1155].sun_0.xyz), _S1159, _S1160);
    return;
}

bool EnvironmentUnderWater_0(int _S1161, float3 _S1162, float3 _S1163, out float3 _S1164)
{
    _S1164 = (float3)0.0f;
    if(Skipped_0(4096U))
    {
        return false;
    }
    uint _S1165 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1166 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1166[int(0)].present_0) == 0U)
    {
        return false;
    }
    float _S1167 = LightWaterDepth_0(_S1165, int(0), _S1162);
    bool _S1168;
    if(gLightWaterKnown_0)
    {
        _S1168 = all(_S1162 == gLightWaterAt_0);
    }
    else
    {
        _S1168 = false;
    }
    if(!_S1168)
    {
        _S1168 = (_S1163.y) >= 0.0f;
    }
    else
    {
        _S1168 = false;
    }
    if(_S1168)
    {
        _S1168 = _S1167 <= (_S1166[int(0)].seaHeight_0);
    }
    else
    {
        _S1168 = false;
    }
    if(_S1168)
    {
        return false;
    }
    if(!(_S1167 > 0.0f))
    {
        return false;
    }
    _S1164 = OceanEnvironmentAt_0(_S1165, int(0), _S1167, _S1163);
    return true;
}

float3 ReflectionPredictedEnvironment_0(int _S1169, uint _S1170, int _S1171, float3 _S1172, float3 _S1173, float _S1174, bool _S1175)
{
    float3 _S1176 = EnvironmentRadiance_1(_S1169, _S1173, _S1174);
    float3 fogLight_1;
    float3 fogTransmittance_1;
    FogToSkyFrom_0(_S1170, _S1171, _S1173, _S1172, _S1174, fogLight_1, fogTransmittance_1);
    float3 _S1177 = _S1176 * fogTransmittance_1 + fogLight_1;
    float3 under_5;
    bool _S1178;
    if(_S1175)
    {
        bool _S1179 = EnvironmentUnderWater_0(_S1169, _S1172, _S1173, under_5);
        _S1178 = _S1179;
    }
    else
    {
        _S1178 = false;
    }
    float3 predicted_0;
    if(_S1178)
    {
        predicted_0 = under_5;
    }
    else
    {
        predicted_0 = _S1177;
    }
    return predicted_0;
}

float3 SeaBelowSky_0(int _S1180, uint _S1181, int _S1182, float3 _S1183, float3 _S1184, float _S1185)
{
    return ReflectionPredictedEnvironment_0(_S1180, _S1181, _S1182, _S1183, _S1184, _S1185, false);
}

float3 ShadeSeaBelow_0(Surface_0 surface_6, float3 view_28, float3 position_38, float foam_1)
{
    uint frameIndex_7 = gPushConstants_0.frameIndex_0;
    float3 up_1 = - surface_6.geometryNormal_7;
    float roughness_14 = surface_6.roughness_11;
    float _S1186 = max(roughness_14 * roughness_14, 0.0010000000474974513f);
    float _S1187 = max(dot(surface_6.normal_27, view_28), 9.9999997473787516e-05f);
    StructuredBuffer<OceanData_0 > _S1188 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    uint debugView_2 = DebugView_0();
    gShadingAway_0 = surface_6.geometryNormal_7.xz;
    float reflectedShare_0 = EnvironmentBrdfTexel_0(surface_6.roughness_11, _S1187).w;
    float3 _S1189 = - view_28;
    float3 _S1190 = OceanEnvironmentAt_0(gPushConstants_0.frameIndex_0, int(0), 0.0f, DominantDirection_0(surface_6.normal_27, reflect(_S1189, surface_6.normal_27), surface_6.roughness_11));
    float throughShare_0 = 1.0f - reflectedShare_0;
    float3 through_4 = refract(_S1189, surface_6.normal_27, 1.3400000333786011f);
    float _S1191 = dot(through_4, surface_6.normal_27);
    float3 through_5;
    float throughRoughness_0;
    if(_S1191 < 0.0f)
    {
        float _S1192 = sqrt(min(_S1186 * 0.5f * (1.3400000333786011f * _S1187 / max(- _S1191, 9.9999997473787516e-05f) - 1.0f), 1.0f));
        through_5 = through_4;
        throughRoughness_0 = _S1192;
    }
    else
    {
        through_5 = normalize(surface_6.normal_27 * _S1187 - view_28);
        throughRoughness_0 = 1.0f;
    }
    float3 _S1193 = SeaBelowSky_0(int(0), frameIndex_7, int(0), position_38, through_5, throughRoughness_0);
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
            sky_1 = _S1193 * (1.0f - tracedShare_0);
        }
        else
        {
            sky_1 = _S1193;
        }
    }
    else
    {
        tracedShare_0 = 0.0f;
        sky_1 = _S1193;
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
    float _S1194 = 1.0f - foam_1;
    float3 water_1 = _S1194 * surface_6.occlusion_1 * (reflectedShare_0 * _S1190 + throughShare_0 * 1.7956000566482544f * sky_1);
    if(debugView_2 == 15U)
    {
        return water_1;
    }
    float3 result_17 = water_1 + foam_1 * surface_6.occlusion_1 * (0.40000000596046448f * OceanEnvironmentAt_0(frameIndex_7, int(0), 0.0f, - up_1) + 0.60000002384185791f * EnvironmentIrradiance_0(int(0), up_1, position_38.y));
    if(debugView_2 == 13U)
    {
        return result_17;
    }
    float3 result_18;
    if(debugView_2 == 12U)
    {
        result_18 = (float3)0.0f;
    }
    else
    {
        result_18 = result_17;
    }
    float2 alphas_2 = (float2)_S1186;
    if((surface_6.anisotropy_2) > 0.0f)
    {
        alphas_2[int(0)] = lerp(_S1186, 1.0f, surface_6.anisotropy_2 * surface_6.anisotropy_2);
    }
    float2 _S1195 = max(alphas_2, (float2)sqrt(2.0f * _S1188[int(0)].slopeVariance_0));
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1196 = ClusterLights_0(position_38, clusterFirst_1, clusterCount_1);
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
        if(_S1196)
        {
            lightIt_2 = gSetModelInstances_gClusterLights_0[frameIndex_7].Load(clusterFirst_1 + clusterIt_1);
        }
        else
        {
            lightIt_2 = clusterIt_1;
        }
        LightData_0 light_22 = gSetModelInstances_gLights_0.Load(lightIt_2);
        float3 toLight_13;
        float _S1197 = LightFalloff_0(light_22, position_38, toLight_13);
        if(_S1197 <= 0.0f)
        {
            clusterIt_1 = clusterIt_1 + 1U;
            continue;
        }
        float3 _S1198 = (float3)0.0f;
        float3 attenuation_7;
        float3 lit_10;
        float both_1;
        if((dot(toLight_13, up_1)) > 0.0f)
        {
            float3 _S1199 = LightAttenuation_0(lightIt_2, light_22, position_38, up_1, toLight_13);
            float3 facet_0 = - (toLight_13 + 1.3400000333786011f * view_28);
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
            float oDotH_0 = dot(view_28, facet_1);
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
                float _S1200 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, view_28));
                float _S1201 = OceanLobeSeen_0(_S1195, SeaBelowLocal_0(surface_6, up_1, toLight_13));
                bool _S1202;
                if(_S1200 > 0.0f)
                {
                    _S1202 = _S1201 > 0.0f;
                }
                else
                {
                    _S1202 = false;
                }
                if(_S1202)
                {
                    both_1 = 1.0f / (1.0f / _S1200 + 1.0f / _S1201 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                float denominator_0 = iDotH_0 + 1.3400000333786011f * oDotH_0;
                attenuation_7 = (float3)(_S1194 * iDotH_0 * - oDotH_0 / _S1187 * 1.7956000566482544f * (1.0f - OceanFresnelIn_0(iDotH_0)) * both_1 * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, facet_1)) / max(denominator_0 * denominator_0, 9.99999993922529029e-09f));
            }
            else
            {
                attenuation_7 = _S1198;
            }
            float3 lit_11 = attenuation_7 + foam_1 * 0.60000002384185791f / 3.1415927410125732f * dot(toLight_13, up_1);
            attenuation_7 = _S1199;
            lit_10 = lit_11;
        }
        else
        {
            float3 _S1203 = LightAttenuationWater_1(lightIt_2, light_22, position_38, surface_6.geometryNormal_7, toLight_13);
            if((dot(surface_6.normal_27, toLight_13)) > 0.0f)
            {
                float3 halfway_0 = normalize(toLight_13 + view_28);
                float _S1204 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_27, view_28));
                float _S1205 = OceanLobeSeen_0(_S1195, SeaBelowLocal_0(surface_6, surface_6.normal_27, toLight_13));
                if(_S1204 > 0.0f)
                {
                    shown_3 = _S1205 > 0.0f;
                }
                else
                {
                    shown_3 = false;
                }
                if(shown_3)
                {
                    both_1 = 1.0f / (1.0f / _S1204 + 1.0f / _S1205 - 1.0f);
                }
                else
                {
                    both_1 = 0.0f;
                }
                attenuation_7 = (float3)(_S1194 * OceanFresnelOut_0(saturate(dot(view_28, halfway_0))) * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_27, halfway_0)) * both_1 / (4.0f * _S1187));
            }
            else
            {
                attenuation_7 = _S1198;
            }
            float3 lit_12 = attenuation_7 + foam_1 * 0.40000000596046448f / 3.1415927410125732f * saturate(- dot(toLight_13, up_1));
            attenuation_7 = _S1203;
            lit_10 = lit_12;
        }
        result_18 = result_18 + lit_10 * light_22.intensity_0.xyz * attenuation_7;
        clusterIt_1 = clusterIt_1 + 1U;
    }
    return result_18;
}

bool TracedRefractionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 2U) != 0U;
}

bool FragmentHelper_0()
{
    bool _S1206 = (IsHelperLane());
    return _S1206;
}

float OceanSeenSlope_0(float sigma_1, float steepness_0)
{
    float c_3 = steepness_0 / sigma_1;
    float cdf_0 = OceanNormalCdf_0(c_3);
    return sigma_1 * cdf_0 / (c_3 * cdf_0 + OceanNormalPdf_0(c_3));
}

float3 ReflectionNormal_0(Surface_0 surface_7, float3 view_29)
{
    if((surface_7.anisotropy_2) <= 0.0f)
    {
        return surface_7.normal_27;
    }
    if((surface_7.sea_3) > 0.0f)
    {
        float _S1207 = surface_7.roughness_11;
        float _S1208 = max(_S1207 * _S1207, 0.0010000000474974513f);
        float alphaT_0 = lerp(_S1208, 1.0f, surface_7.anisotropy_2 * surface_7.anisotropy_2);
        float sigma_2 = sqrt(0.5f * max(alphaT_0 * alphaT_0 - _S1208 * _S1208, 0.0f));
        float along_7 = dot(surface_7.anisotropyT_0, view_29);
        float _S1209 = abs(along_7);
        if((sigma_2 * _S1209) < 9.99999997475242708e-07f)
        {
            return surface_7.normal_27;
        }
        return normalize(surface_7.normal_27 + float(sign(along_7)) * OceanSeenSlope_0(sigma_2, max(dot(surface_7.normal_27, view_29), 0.0f) / _S1209) * surface_7.anisotropyT_0);
    }
    float bend_0 = 1.0f - surface_7.anisotropy_2 * (1.0f - surface_7.roughness_11);
    return normalize(lerp(cross(cross(surface_7.anisotropyB_0, view_29), surface_7.anisotropyB_0), surface_7.normal_27, (float3)(bend_0 * bend_0 * bend_0 * bend_0)));
}

float3 ClearcoatReflected_0(Surface_0 surface_8, float3 view_30, out float strength_3)
{
    strength_3 = surface_8.occlusion_1 * surface_8.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, surface_8.clearcoatRoughness_0, max(dot(surface_8.clearcoatNormal_0, view_30), 9.9999997473787516e-05f)).y;
    return DominantDirection_0(surface_8.clearcoatNormal_0, reflect(- view_30, surface_8.clearcoatNormal_0), surface_8.clearcoatRoughness_0);
}

float3 EnvironmentSpecular_0(Surface_0 surface_9, float3 view_31)
{
    float _S1210 = max(dot(surface_9.normal_27, view_31), 9.9999997473787516e-05f);
    if((surface_9.seaFoam_0) > 0.0f)
    {
        float3 texel_3 = EnvironmentBrdfTexel_0(surface_9.roughness_11, _S1210).xyz;
        return surface_9.f90_3 * texel_3.z * SpecularEnergyCompensation_0(surface_9.f0_4, texel_3.xy);
    }
    return lerp(EnvironmentBrdf_0(surface_9.f0_4, surface_9.f90_3, surface_9.roughness_11, _S1210), surface_9.iridescenceFresnel_0, (float3)surface_9.iridescence_1);
}

float TracedShare_0(float roughness_15)
{
    return 1.0f - smoothstep(0.15000000596046448f, 0.40000000596046448f, roughness_15);
}

float TracedShare_1(float roughness_16, float strength_4)
{
    return TracedShare_0(roughness_16) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_4);
}

void SharpReflections_0(Surface_0 surface_10, float3 view_32, out float3 base_3, out float baseShare_0, out float3 coat_0, out float coatShare_0)
{
    float3 reflectionNormal_0 = ReflectionNormal_0(surface_10, view_32);
    base_3 = DominantDirection_0(reflectionNormal_0, reflect(- view_32, reflectionNormal_0), surface_10.roughness_11);
    float coatStrength_0;
    float3 _S1211 = ClearcoatReflected_0(surface_10, view_32, coatStrength_0);
    coat_0 = _S1211;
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
    float _S1212;
    if(traced_1)
    {
        _S1212 = TracedShare_1(surface_10.roughness_11, Luminance_0(EnvironmentSpecular_0(surface_10, view_32)) * surface_10.occlusion_1);
    }
    else
    {
        _S1212 = 0.0f;
    }
    baseShare_0 = _S1212;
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
        _S1212 = TracedShare_1(surface_10.clearcoatRoughness_0, coatStrength_0);
    }
    else
    {
        _S1212 = 0.0f;
    }
    coatShare_0 = _S1212;
    return;
}

float3 TransmittedRay_0(float3 normal_29, float3 view_33, float ior_2)
{
    float3 _S1213 = - view_33;
    float3 ray_2 = refract(_S1213, normal_29, 1.0f / max(ior_2, 9.9999997473787516e-05f));
    float3 ray_3;
    if((dot(ray_2, ray_2)) == 0.0f)
    {
        ray_3 = _S1213;
    }
    else
    {
        ray_3 = ray_2;
    }
    return normalize(ray_3);
}

bool TransmissionSolid_0(float thickness_2)
{
    bool _S1214;
    if(thickness_2 > 0.0f)
    {
        _S1214 = true;
    }
    else
    {
        _S1214 = ((gPushConstants_0.traced_0) & 16U) != 0U;
    }
    return _S1214;
}

float3 TransmittedLobeRay_0(float3 normal_30, float3 view_34, float roughness_17, float ior_3, bool solid_0, uint sample_5)
{
    float3 sharp_0 = TransmittedRay_0(normal_30, view_34, ior_3);
    float _S1215 = max(roughness_17 * roughness_17, 0.0010000000474974513f);
    float3 into_0;
    if((abs(normal_30.z)) < 0.99900001287460327f)
    {
        into_0 = cross(float3(0.0f, 0.0f, 1.0f), normal_30);
    }
    else
    {
        into_0 = cross(float3(1.0f, 0.0f, 0.0f), normal_30);
    }
    float3 tangent_4 = normalize(into_0);
    float3 bitangent_1 = cross(normal_30, tangent_4);
    float3 local_2 = normalize(float3(dot(view_34, tangent_4), dot(view_34, bitangent_1), max(dot(view_34, normal_30), 9.9999997473787516e-05f)));
    float2 u_3 = TracedRandom_0(gFragmentPixel_0, TracedFrame_0() * 3U + sample_5);
    u_3[int(0)] = u_3[int(0)] * 0.97000002861022949f;
    float3 h_1 = TracedVisibleNormal_0(local_2, _S1215, u_3);
    float3 _S1216 = - view_34;
    float3 into_1 = refract(_S1216, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_30), 1.0f / max(ior_3, 9.9999997473787516e-05f));
    bool _S1217;
    if((dot(into_1, into_1)) == 0.0f)
    {
        _S1217 = true;
    }
    else
    {
        _S1217 = (dot(into_1, normal_30)) >= 0.0f;
    }
    if(_S1217)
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
    float3 through_6 = refract(into_2, normal_30, ior_3);
    if((dot(through_6, through_6)) == 0.0f)
    {
        into_0 = _S1216;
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

float TransmittedInView_0(float3 _S1218, uint _S1219, uint _S1220, out float2 _S1221)
{
    float4 clip_16 = mul(gSetView_gViewData_0[_S1219][_S1220].viewProjection_1, float4(_S1218, 1.0f));
    float _S1222 = clip_16.w;
    float2 _S1223;
    if(_S1222 > 0.0f)
    {
        _S1223 = clip_16.xy / _S1222 * 0.5f + 0.5f;
    }
    else
    {
        _S1223 = (float2)-1.0f;
    }
    _S1221 = _S1223;
    float2 _S1224 = min(_S1223, 1.0f - _S1223);
    return saturate(min(_S1224.x, _S1224.y) / 0.05000000074505806f);
}

bool TransmittedTraced_0(float3 normal_31, float3 view_35, float3 position_39, float roughness_19, float ior_5, float thickness_3, uint viewId_5, uint sample_6, out float3 direction_22)
{
    float3 ray_4 = TransmittedRay_0(normal_31, view_35, ior_5);
    direction_22 = TransmittedLobeRay_0(normal_31, view_35, roughness_19, ior_5, TransmissionSolid_0(thickness_3), sample_6);
    float2 local_3;
    bool _S1225;
    if(TracedRefractionsOn_0())
    {
        _S1225 = !TracedGlossyHere_0();
    }
    else
    {
        _S1225 = false;
    }
    if(_S1225)
    {
        if((TransmittedTracedShare_0(roughness_19, ior_5)) > 0.0f)
        {
            _S1225 = true;
        }
        else
        {
            _S1225 = (TransmittedInView_0(position_39 + ray_4 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_3)) < 1.0f;
        }
    }
    else
    {
        _S1225 = false;
    }
    return _S1225;
}

struct TracedCone_0
{
    float width_3;
    float spread_13;
};

TracedCone_0 TracedPixelCone_0(float3 position_40)
{
    StructuredBuffer<ViewData_0 > _S1226 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1227 = gShadingViewId_0;
    float4 clip_17 = mul(_S1226[_S1227].viewProjection_1, float4(position_40, 1.0f));
    float3 ndc_3 = clip_17.xyz / clip_17.w;
    float4 beside_1 = mul(_S1226[_S1227].inverseViewProjection_1, float4(ndc_3.x, ndc_3.y + 2.0f / max(_S1226[_S1227].viewport_0.w, 1.0f), ndc_3.z, 1.0f));
    TracedCone_0 cone_3;
    float _S1228 = max(distance(beside_1.xyz / beside_1.w, position_40), 9.99999997475242708e-07f);
    cone_3.width_3 = _S1228;
    cone_3.spread_13 = _S1228 / max(distance(_S1226[_S1227].eyePosition_0.xyz, position_40), 9.99999997475242708e-07f);
    return cone_3;
}

float3 TracedAboveGeometry_0(float3 direction_23, float3 geometryNormal_9)
{
    float below_9 = dot(direction_23, geometryNormal_9) - 0.019999999552965164f;
    float3 _S1229;
    if(below_9 < 0.0f)
    {
        _S1229 = normalize(direction_23 - geometryNormal_9 * below_9);
    }
    else
    {
        _S1229 = direction_23;
    }
    return _S1229;
}

float GlassRounding_0(float3 position_41, float3 origin_12)
{
    float3 _S1230 = max(abs(position_41), abs(origin_12));
    return 9.9999997473787516e-06f * max(max(_S1230.x, max(_S1230.y, _S1230.z)), 1.0f);
}

uint GlassSurfaceCount_0()
{
    uint count_4 = ((gPushConstants_0.traced_0) >> 10U) & 15U;
    uint _S1231;
    if(count_4 == 0U)
    {
        _S1231 = 8U;
    }
    else
    {
        _S1231 = min(count_4, 15U);
    }
    return _S1231;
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
    float3 position_42;
    float3 geometryNormal_10;
    float3 normal_32;
    float3 view_36;
    float alpha_1;
    float push_0;
    float3 through_7;
    float3 direction_24;
    bool drawn_2;
};

TracedLobe_0 TracedLobeNone_0()
{
    TracedLobe_0 lobe_1;
    float3 _S1232 = (float3)0.0f;
    lobe_1.position_42 = _S1232;
    float3 _S1233 = float3(0.0f, 0.0f, 1.0f);
    lobe_1.geometryNormal_10 = _S1233;
    lobe_1.normal_32 = _S1233;
    lobe_1.view_36 = _S1233;
    lobe_1.alpha_1 = 1.0f;
    lobe_1.push_0 = 0.0f;
    lobe_1.through_7 = _S1232;
    lobe_1.direction_24 = _S1233;
    lobe_1.drawn_2 = false;
    return lobe_1;
}

static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;

struct TracedIndirectRequest_0
{
    bool wanted_0;
    float3 position_43;
    float3 normal_33;
    float3 direction_25;
    float roughness_20;
    float3 nearNormal_0;
    float nearBias_0;
    float width_4;
    float3 diffuse_1;
    float3 specular_2;
};

TracedIndirectRequest_0 TracedIndirectNone_0()
{
    float3 _S1234 = (float3)0.0f;
    TracedIndirectRequest_0 request_0;
    request_0.wanted_0 = false;
    request_0.position_43 = _S1234;
    request_0.normal_33 = _S1234;
    request_0.direction_25 = _S1234;
    request_0.roughness_20 = 0.0f;
    request_0.nearNormal_0 = _S1234;
    request_0.nearBias_0 = 0.0f;
    request_0.width_4 = 0.0f;
    request_0.diffuse_1 = _S1234;
    request_0.specular_2 = _S1234;
    request_0.wanted_0 = false;
    return request_0;
}

bool GlassReflectionsOn_0()
{
    bool _S1235;
    if(!Skipped_0(1024U))
    {
        _S1235 = ((gPushConstants_0.traced_0) & 262144U) != 0U;
    }
    else
    {
        _S1235 = false;
    }
    return _S1235;
}

float TracedConeLevel_0(TextureView_0 view_37, float4  texCoords_0[int(3)], float worldArea_0, float width_5)
{
    float2 uv0_0 = ViewTexCoord_0(view_37, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_37, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_37, texCoords_0[int(2)]);
    float _S1236 = uv0_0.x;
    float _S1237 = uv0_0.y;
    float uvArea_0 = abs((uv1_1.x - _S1236) * (uv2_0.y - _S1237) - (uv2_0.x - _S1236) * (uv1_1.y - _S1237)) * 0.5f;
    uint textureWidth_0;
    uint textureHeight_0;
    uint levels_0;
    gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(view_37.textureId_1)].GetDimensions(0U, textureWidth_0, textureHeight_0, levels_0);
    return log2(max(width_5 * sqrt(uvArea_0 * float(textureWidth_0) * float(textureHeight_0) / max(worldArea_0, 9.999999960041972e-13f)), 1.0f)) + gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0;
}

float4 TracedSample_0(uint viewId_6, float4  texCoords_1[int(3)], float3 weights_2, float worldArea_1, float width_6)
{
    TextureView_0 view_38 = gSetMaterial_gTextureViews_0.Load(viewId_6);
    float2 _S1238 = ViewTexCoord_0(view_38, texCoords_1[int(0)] * weights_2.x + texCoords_1[int(1)] * weights_2.y + texCoords_1[int(2)] * weights_2.z);
    float _S1239 = TracedConeLevel_0(view_38, texCoords_1, worldArea_1, width_6);
    float4 _S1240 = SampleViewLevel_0(view_38, _S1238, _S1239);
    return _S1240;
}

uint ShadowHash_0(uint2 v_8)
{
    uint2 _S1241 = v_8 * 1664525U + 1013904223U;
    uint2 _S1242 = _S1241;
    _S1242[int(0)] = _S1242[int(0)] + _S1241.y * 1664525U;
    _S1242[int(1)] = _S1242[int(1)] + _S1242.x * 1664525U;
    uint2 _S1243 = _S1242 ^ (_S1242 >> 16U);
    _S1242 = _S1243;
    _S1242[int(0)] = _S1242[int(0)] + _S1243.y * 1664525U;
    _S1242[int(1)] = _S1242[int(1)] + _S1242.x * 1664525U;
    uint2 _S1244 = _S1242 ^ (_S1242 >> 16U);
    _S1242 = _S1244;
    return (_S1244.x) ^ (_S1244.y);
}

struct EmitterRandom_0
{
    uint state_0;
};

EmitterRandom_0 EmitterRandomAt_0(uint2 place_13, uint seed_5)
{
    EmitterRandom_0 random_2;
    random_2.state_0 = ShadowHash_0(place_13 ^ uint2(seed_5 * 2654435769U, seed_5 * 2246822507U));
    return random_2;
}

float EmitterRandom_Next_0(inout EmitterRandom_0 this_0)
{
    uint _S1245 = this_0.state_0 * 747796405U + 2891336453U;
    this_0.state_0 = _S1245;
    uint word_1 = ((_S1245 >> ((_S1245 >> 28U) + 4U)) ^ _S1245) * 277803737U;
    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}

float3 TracedLobeReflection_0(float3 normal_34, float3 view_39, float alpha_2, float2 u_4)
{
    float3 _S1246;
    if((abs(normal_34.z)) < 0.99900001287460327f)
    {
        _S1246 = cross(float3(0.0f, 0.0f, 1.0f), normal_34);
    }
    else
    {
        _S1246 = cross(float3(1.0f, 0.0f, 0.0f), normal_34);
    }
    float3 tangent_5 = normalize(_S1246);
    float3 bitangent_2 = cross(normal_34, tangent_5);
    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_39, tangent_5), dot(view_39, bitangent_2), max(dot(view_39, normal_34), 9.9999997473787516e-05f))), alpha_2, u_4);
    float3 _S1247 = - view_39;
    float3 direction_26 = reflect(_S1247, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_34);
    if((dot(direction_26, normal_34)) > 0.0f)
    {
        _S1246 = direction_26;
    }
    else
    {
        _S1246 = reflect(_S1247, normal_34);
    }
    return _S1246;
}

struct GlassPath_0
{
    float3 origin_13;
    float3 direction_27;
    float3 throughput_0;
    bool inside_2;
    float3 attenuationColor_2;
    float attenuationDistance_1;
};

bool TracedMirror_0(inout GlassPath_0 path_0, BvhHit_0 hit_11, uint bounce_2, float coneWidth_0, out TracedLobe_0 lobe_2)
{
    lobe_2 = TracedLobeNone_0();
    bool _S1248;
    if(!BvhHitSomething_0(hit_11))
    {
        _S1248 = true;
    }
    else
    {
        _S1248 = hit_11.capped_0;
    }
    if(_S1248)
    {
        _S1248 = true;
    }
    else
    {
        if(!hit_11.frontFace_0)
        {
            _S1248 = ((hit_11.flags_3) & 1U) == 0U;
        }
        else
        {
            _S1248 = false;
        }
    }
    if(_S1248)
    {
        return false;
    }
    uint _S1249 = (hit_11.flags_3) >> 8U;
    float _S1250 = gSetMaterial_gMaterialData_0[_S1249].metallic_0;
    if((gSetMaterial_gMaterialData_0[_S1249].metallic_0) < 0.5f)
    {
        _S1248 = true;
    }
    else
    {
        _S1248 = ((gSetMaterial_gMaterialData_0[_S1249].flags_0) & 512U) != 0U;
    }
    if(_S1248)
    {
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S1251 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_11.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1252 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_11.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1253 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_11.firstIndex_0 + 2U));
    float _S1254 = hit_11.barycentrics_0.x;
    float _S1255 = hit_11.barycentrics_0.y;
    float _S1256 = 1.0f - _S1254 - _S1255;
    float3 weights_3 = float3(_S1256, _S1254, _S1255);
    float4  texCoords_2[int(3)] = { _S1251.texCoord01_0, _S1252.texCoord01_0, _S1253.texCoord01_0 };
    float3  positions_0[int(3)];
    positions_0[int(0)] = _S1251.position_0;
    positions_0[int(1)] = _S1252.position_0;
    positions_0[int(2)] = _S1253.position_0;
    float3 view_40 = - path_0.direction_27;
    float3 geometryNormal_11;
    if((dot(hit_11.normal_2, view_40)) >= 0.0f)
    {
        geometryNormal_11 = hit_11.normal_2;
    }
    else
    {
        geometryNormal_11 = - hit_11.normal_2;
    }
    float3 normal_35;
    if((hit_11.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_7 = gSetModelInstances_gModelInstances_0[gPushConstants_0.frameIndex_0].Load(hit_11.modelInstance_0);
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
        float3 interpolated_0 = _S1251.normal_1 * _S1256 + _S1252.normal_1 * _S1254 + _S1253.normal_1 * _S1255;
        if((dot(interpolated_0, interpolated_0)) > 9.99999993922529029e-09f)
        {
            float3 placed_0 = normalize(mul(instance_7.inverseTransposeModelTransform_0, float4(interpolated_0, 0.0f)).xyz);
            if((dot(placed_0, geometryNormal_11)) < 0.0f)
            {
                normal_35 = - placed_0;
            }
            else
            {
                normal_35 = placed_0;
            }
        }
        else
        {
            normal_35 = geometryNormal_11;
        }
    }
    else
    {
        normal_35 = geometryNormal_11;
    }
    float worldArea_2 = length(cross(positions_0[int(1)] - positions_0[int(0)], positions_0[int(2)] - positions_0[int(0)])) * 0.5f;
    float roughness_21 = gSetMaterial_gMaterialData_0[_S1249].roughness_0;
    uint _S1257 = gSetMaterial_gMaterialData_0[_S1249].flags_0;
    float metallic_4;
    float roughness_22;
    if(((gSetMaterial_gMaterialData_0[_S1249].flags_0) & 32U) != 0U)
    {
        float4 _S1258 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1249].metallicRoughnessView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        float2 sample_7 = _S1258.xy;
        float roughness_23 = roughness_21 * sample_7.x;
        metallic_4 = _S1250 * sample_7.y;
        roughness_22 = roughness_23;
    }
    else
    {
        metallic_4 = _S1250;
        roughness_22 = roughness_21;
    }
    if(metallic_4 < 0.5f)
    {
        _S1248 = true;
    }
    else
    {
        _S1248 = roughness_22 > 0.44999998807907104f;
    }
    if(_S1248)
    {
        return false;
    }
    float3 color_10 = (_S1251.color_1.xyz * _S1256 + _S1252.color_1.xyz * _S1254 + _S1253.color_1.xyz * _S1255) * gSetMaterial_gMaterialData_0[_S1249].color_0.xyz;
    float3 color_11;
    if((_S1257 & 1U) != 0U)
    {
        float4 _S1259 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1249].baseColorView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);
        color_11 = color_10 * _S1259.xyz;
    }
    else
    {
        color_11 = color_10;
    }
    float3 position_44 = path_0.origin_13 + path_0.direction_27 * hit_11.t_0;
    float3 specular_3 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_11, (float3)metallic_4), 1.0f, roughness_22, max(dot(normal_35, view_40), 9.9999997473787516e-05f));
    float _S1260 = max(roughness_22 * roughness_22, 0.0010000000474974513f);
    EmitterRandom_0 random_3 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_2 * 40503U, 42319U), TracedFrame_0());
    float _S1261 = EmitterRandom_Next_0(random_3);
    float _S1262 = EmitterRandom_Next_0(random_3);
    float2 u_5 = float2(_S1261, _S1262);
    path_0.throughput_0 = path_0.throughput_0 * specular_3;
    path_0.direction_27 = TracedAboveGeometry_0(TracedLobeReflection_0(normal_35, view_40, _S1260, u_5), geometryNormal_11);
    path_0.origin_13 = position_44 + geometryNormal_11 * max(9.9999997473787516e-05f * hit_11.t_0, 9.9999997473787516e-05f);
    lobe_2.position_42 = position_44;
    lobe_2.geometryNormal_10 = geometryNormal_11;
    lobe_2.normal_32 = normal_35;
    lobe_2.view_36 = view_40;
    lobe_2.alpha_1 = _S1260;
    lobe_2.through_7 = path_0.throughput_0;
    lobe_2.direction_24 = path_0.direction_27;
    lobe_2.drawn_2 = true;
    return true;
}

float3 GlassPlacedNormal_0(float3 vertexNormal_0, BvhHit_0 glass_1, uint frameIndex_8)
{
    float3 normal_36;
    if((glass_1.normalInstance_0) != 4294967295U)
    {
        float3 normal_37 = normalize(mul(gSetModelInstances_gModelInstances_0[frameIndex_8].Load(glass_1.normalInstance_0).inverseTransposeModelTransform_0, float4(vertexNormal_0, 0.0f)).xyz);
        float _S1263 = dot(normal_37, glass_1.normal_2);
        if(_S1263 > 0.0f)
        {
            normal_36 = normal_37;
        }
        else
        {
            if(_S1263 < 0.0f)
            {
                normal_36 = - normal_37;
            }
            else
            {
                normal_36 = glass_1.normal_2;
            }
        }
    }
    else
    {
        normal_36 = glass_1.normal_2;
    }
    if(all(isfinite(normal_36)))
    {
    }
    else
    {
        normal_36 = glass_1.normal_2;
    }
    return normal_36;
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
    ModelInstance_0 _S1264 = gSetModelInstances_gModelInstances_0[frameIndex_9].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S1264.modelTransform_0[int(0)].xyz, _S1264.modelTransform_0[int(1)].xyz, _S1264.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}

struct GlassSurface_0
{
    float3 position_45;
    float3 normal_38;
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

GlassSurface_0 GlassSurfaceAt_0(float3 origin_14, float3 direction_28, BvhHit_0 glass_3, uint frameIndex_10)
{
    GlassSurface_0 surface_11;
    surface_11.position_45 = origin_14 + direction_28 * glass_3.t_0;
    surface_11.material_0 = gSetMaterial_gMaterialData_0.Load((glass_3.flags_3) >> 8U);
    float3 _S1265 = float3(1.0f - glass_3.barycentrics_0.x - glass_3.barycentrics_0.y, glass_3.barycentrics_0);
    surface_11.texCoord01_9 = (float4)0.0f;
    float3 _S1266 = (float3)0.0f;
    float3  normals_1[int(3)];
    float3  positions_2[int(3)];
    surface_11.vertexColor_0 = _S1266;
    uint cornerIt_5 = 0U;
    float3 vertexNormal_1 = _S1266;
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
        surface_11.texCoord01_9 = surface_11.texCoord01_9 + corner_5.texCoord01_0 * _S1265[cornerIt_5];
        normals_1[cornerIt_5] = corner_5.normal_1;
        positions_2[cornerIt_5] = corner_5.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_5.normal_1 * _S1265[cornerIt_5];
        surface_11.vertexColor_0 = surface_11.vertexColor_0 + corner_5.color_1.xyz * _S1265[cornerIt_5];
        cornerIt_5 = cornerIt_5 + 1U;
        vertexNormal_1 = vertexNormal_2;
    }
    surface_11.normal_38 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_10);
    bool _S1267 = GlassFlat_0(normals_1, positions_2, surface_11.radius_5);
    bool _S1268;
    if(_S1267)
    {
        _S1268 = true;
    }
    else
    {
        _S1268 = (glass_3.normalInstance_0) == 4294967295U;
    }
    surface_11.flat_0 = _S1268;
    if(_S1268)
    {
        surface_11.radius_5 = 1.00000001504746622e+30f;
    }
    else
    {
        surface_11.radius_5 = surface_11.radius_5 * GlassPlacedScale_0(glass_3, frameIndex_10);
    }
    surface_11.normalInstance_1 = glass_3.normalInstance_0;
    float _S1269 = max(surface_11.material_0.specularColor_0.w, 1.0f);
    surface_11.ior_6 = _S1269;
    float _S1270 = (_S1269 - 1.0f) / (_S1269 + 1.0f);
    surface_11.f0_5 = _S1270 * _S1270;
    surface_11.eps_0 = GlassRounding_0(surface_11.position_45, origin_14);
    return surface_11;
}

bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_12, uint frameIndex_11, bool alongPath_0)
{
    if(path_1.inside_2)
    {
        if(alongPath_0)
        {
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_13, surface_12.position_45));
        }
        float3 refracted_0 = refract(path_1.direction_27, surface_12.normal_38, surface_12.ior_6);
        if((dot(refracted_0, refracted_0)) == 0.0f)
        {
            path_1.direction_27 = reflect(path_1.direction_27, surface_12.normal_38);
            path_1.origin_13 = surface_12.position_45 + surface_12.normal_38 * surface_12.eps_0;
            return true;
        }
        float3 refracted_1 = normalize(refracted_0);
        path_1.throughput_0 = path_1.throughput_0 * (1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(refracted_1, - surface_12.normal_38))).x);
        path_1.direction_27 = refracted_1;
        path_1.origin_13 = surface_12.position_45 - surface_12.normal_38 * surface_12.eps_0;
        path_1.inside_2 = false;
        return true;
    }
    float3 color_12 = surface_12.material_0.color_0.xyz * surface_12.vertexColor_0;
    float3 color_13;
    if(((surface_12.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.baseColorView_0);
        float4 _S1271 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_12.texCoord01_9), 0.0f);
        color_13 = color_12 * _S1271.xyz;
    }
    else
    {
        color_13 = color_12;
    }
    float metallic_5;
    if(((surface_12.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.metallicRoughnessView_0);
        float4 _S1272 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_12.texCoord01_9), 0.0f);
        metallic_5 = surface_12.material_0.metallic_0 * _S1272.y;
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
        float4 _S1273 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_12.texCoord01_9), 0.0f);
        transmission_1 = transmission_1 * _S1273.x;
    }
    float _S1274 = 1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(- path_1.direction_27, surface_12.normal_38))).x;
    float3 _S1275 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_13 * _S1274);
    path_1.throughput_0 = _S1275;
    if(all(_S1275 <= 0.0f))
    {
        return false;
    }
    float _S1276 = surface_12.material_0.transmission_0.y;
    if(!TransmissionSolid_0(_S1276))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S1274;
        path_1.origin_13 = surface_12.position_45 + path_1.direction_27 * surface_12.eps_0;
        return true;
    }
    float thickness_4;
    if(((surface_12.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.thicknessView_0);
        float4 _S1277 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_12.texCoord01_9), 0.0f);
        thickness_4 = _S1276 * _S1277.x;
    }
    else
    {
        thickness_4 = _S1276;
    }
    if((surface_12.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S1278 = gSetModelInstances_gModelInstances_0[frameIndex_11].Load(surface_12.normalInstance_1);
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S1278.modelTransform_0[int(0)].xyz, _S1278.modelTransform_0[int(1)].xyz, _S1278.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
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
    path_1.direction_27 = normalize(refract(path_1.direction_27, surface_12.normal_38, 1.0f / surface_12.ior_6));
    path_1.origin_13 = surface_12.position_45 - surface_12.normal_38 * surface_12.eps_0;
    path_1.inside_2 = true;
    return true;
}

float3 EmitterUnpackNormal_0(float packed_0)
{
    uint value_3 = uint(packed_0);
    float2 folded_0 = float2(float(value_3 & 2047U), float(value_3 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S1279 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));
    float3 normal_39 = _S1279;
    if((_S1279.z) < 0.0f)
    {
        normal_39.xy = (1.0f - abs(normal_39.yx)) * select((normal_39.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);
    }
    return normalize(normal_39);
}

float3 TransmissionDecompress_0(float3 color_14, float exposure_2)
{
    return color_14 / max(1.0f - max(max(color_14.x, color_14.y), color_14.z) * exposure_2, 0.0010000000474974513f);
}

float OceanEyeDepth_0(uint view_41)
{
    return gSetGlobalTextures_gTextures_0[151U].Load(int3(int(view_41), int(0), int(0))).w;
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
    float4 _S1280 = (float4)0.0f;
    light_23.positionRange_0 = _S1280;
    light_23.direction_0 = _S1280;
    light_23.intensity_0 = _S1280;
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
    bool _S1281;
    if((light_23.type_0) == 0U)
    {
        _S1281 = (toLight_14.y) > 0.0f;
    }
    else
    {
        _S1281 = false;
    }
    return _S1281;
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
    float first_7;
    if((abs(off_0)) < 0.019999999552965164f)
    {
        first_7 = (0.18843398988246918f - -0.86368715763092041f * off_0 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_0 / 6.0f) / half2_0) / (12.566370964050293f * deltaNu_0);
    }
    else
    {
        float _S1282 = -0.29174995422363281f * off_0;
        float _S1283 = 1.0f - deltaNu_0;
        first_7 = (_S1282 - _S1283 + (delta_0 * _S1283 - _S1282) / half2_0) / (12.566370964050293f * off_0 * off_0 * deltaNu_0);
    }
    float back_1 = pow(133.33332824707031f, -0.29174995422363281f);
    return (first_7 + (1.0f - back_1) / (6651.798828125f * back_1) * (3.0f * cosine_9 * cosine_9 - 1.0f)) / 0.45446240901947021f;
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
    uint count_5;
};

float3 AerialPerspectiveRead_0(uint image_1, AerialPerspectiveTaps_0 taps_0)
{
    float3 _S1284 = (float3)0.0f;
    uint tapIt_2 = 0U;
    float3 value_4 = _S1284;
    for(;;)
    {
        if(tapIt_2 < (taps_0.count_5))
        {
        }
        else
        {
            break;
        }
        uint _S1285 = tapIt_2;
        if((taps_0.weights_4[tapIt_2]) > 0.0f)
        {
            value_4 = value_4 + taps_0.weights_4[_S1285] * gSetGlobalTextures_gAerialPerspective_0[image_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], taps_0.uvw_1[tapIt_2], 0.0f).xyz;
        }
        tapIt_2 = tapIt_2 + 1U;
    }
    return value_4;
}

float SkyAltitudeAlong_0(float r_12, float mu_2, float distance_6)
{
    float _S1286 = 2.0f * r_12;
    return max((distance_6 * (distance_6 + _S1286 * mu_2) + (r_12 - 6360.0f) * (r_12 + 6360.0f)) / (sqrt(max(r_12 * r_12 + distance_6 * distance_6 + _S1286 * distance_6 * mu_2, 0.0f)) + 6360.0f), 0.0f);
}

float3 SkyTransmittanceAlong_0(float r_13, float mu_3, float distance_7, float aerosols_1)
{
    float _S1287 = clamp(- r_13 * mu_3, 0.0f, distance_7);
    float3 _S1288 = (float3)0.0f;
    uint sideIt_0 = 0U;
    float3 depth_11 = _S1288;
    for(;;)
    {
        if(sideIt_0 < 2U)
        {
        }
        else
        {
            break;
        }
        bool _S1289 = sideIt_0 == 0U;
        float start_1;
        if(_S1289)
        {
            start_1 = 0.0f;
        }
        else
        {
            start_1 = _S1287;
        }
        float end_1;
        if(_S1289)
        {
            end_1 = _S1287;
        }
        else
        {
            end_1 = distance_7;
        }
        if(!(end_1 > start_1))
        {
            sideIt_0 = sideIt_0 + 1U;
            continue;
        }
        float _S1290 = (end_1 - start_1) / 4.0f;
        float from_6 = SkyAltitudeAlong_0(r_13, mu_3, start_1);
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
            float to_2 = SkyAltitudeAlong_0(r_13, mu_3, start_1 + float(pieceIt_0) * _S1290);
            float3 depth_13 = depth_12 + SkyMediumAlong_0(from_6, to_2, aerosols_1).extinction_3 * _S1290;
            uint _S1291 = pieceIt_0 + 1U;
            from_6 = to_2;
            pieceIt_0 = _S1291;
            depth_12 = depth_13;
        }
        depth_11 = depth_12;
        sideIt_0 = sideIt_0 + 1U;
    }
    return exp(- depth_11);
}

float AerialPerspectiveShadow_0(uint lightIndex_8, float3 position_46)
{
    uint frameIndex_12 = gPushConstants_0.frameIndex_0;
    uint first_8 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_8);
    if(first_8 == 4294967295U)
    {
        return 1.0f;
    }
    float2 atlasSize_3;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_3[int(0)], atlasSize_3[int(1)]);
    uint _S1292 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);
    uint cascade_5 = 0U;
    for(;;)
    {
        if(cascade_5 < _S1292)
        {
        }
        else
        {
            break;
        }
        uint _S1293 = first_8 + cascade_5;
        StructuredBuffer<ShadowData_0 > _S1294 = gSetModelInstances_gShadowViews_0[frameIndex_12];
        float4 clip_18 = mul(_S1294[_S1293].viewProjection_0, float4(position_46, 1.0f));
        float _S1295 = clip_18.w;
        if(_S1295 <= 0.0f)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float3 ndc_4 = clip_18.xyz / _S1295;
        float2 local_4 = ndc_4.xy * 0.5f + 0.5f;
        float4 _S1296 = _S1294[_S1293].atlasRect_0;
        float2 _S1297 = _S1294[_S1293].atlasRect_0.zw;
        float2 margin_1 = 1.0f / (atlasSize_3 * _S1297);
        bool _S1298;
        if(any(local_4 < margin_1))
        {
            _S1298 = true;
        }
        else
        {
            _S1298 = any(local_4 > (1.0f - margin_1));
        }
        bool _S1299;
        if(_S1298)
        {
            _S1299 = true;
        }
        else
        {
            _S1299 = (ndc_4.z) < 0.0f;
        }
        if(_S1299)
        {
            cascade_5 = cascade_5 + 1U;
            continue;
        }
        float _S1300 = ndc_4.z;
        if(_S1300 > 1.0f)
        {
            return 1.0f;
        }
        float2 st_3 = (_S1296.xy + local_4 * _S1297) * atlasSize_3 - 0.5f;
        float2 base_4 = floor(st_3);
        float2 f_7 = st_3 - base_4;
        float4 stored_3 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_4 + 1.0f) / atlasSize_3);
        float4 visible_2 = select(stored_3 <= _S1300, (float4)1.0f, (float4)0.0f);
        float _S1301 = f_7.x;
        return lerp(lerp(visible_2.w, visible_2.z, _S1301), lerp(visible_2.x, visible_2.y, _S1301), f_7.y);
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
    float _S1302 = 1.0f - share_12;
    float3 frontDepth_0 = airDepth_1 * _S1302;
    float3 frontTransmittance_0 = exp(- frontDepth_0);
    float3 mixedDepth_0 = fogDepth_0 + airDepth_1 * share_12;
    float3 _S1303 = FogSourceShare_0(airDepth_1);
    light_24 = airLight_2 * _S1302 * _S1303 / FogSourceShare_0(frontDepth_0) + frontTransmittance_0 * ((fogLight_2 * FogSourceShare_0((float3)fogDepth_0) + airLight_2 * share_12 * _S1303) / FogSourceShare_0(mixedDepth_0));
    transmittance_1 = frontTransmittance_0 * exp(- mixedDepth_0);
    return;
}

bool OceanWaterInVolume_0(uint _S1304, int _S1305, uint _S1306)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1307 = gSetModelInstances_gAerialPerspectiveData_0[_S1304];
    bool _S1308;
    if((_S1307[_S1305].fogVolume_0) == 0U)
    {
        _S1308 = true;
    }
    else
    {
        _S1308 = Skipped_0(4096U);
    }
    if(_S1308)
    {
        _S1308 = true;
    }
    else
    {
        _S1308 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U;
    }
    if(_S1308)
    {
        return false;
    }
    if((_S1307[_S1305].fogReach_0[min(_S1306, 3U)]) > 0.0f)
    {
        _S1308 = (OceanEyeDepth_0(_S1306)) > 0.0f;
    }
    else
    {
        _S1308 = false;
    }
    return _S1308;
}

void FogVolumeAt_0(uint _S1309, int _S1310, float2 _S1311, uint _S1312, float _S1313, out float3 _S1314, out float _S1315)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1316 = gSetModelInstances_gAerialPerspectiveData_0[_S1309];
    _S1314 = (float3)0.0f;
    _S1315 = 1.0f;
    if((_S1316[_S1310].fogVolume_0) == 0U)
    {
        return;
    }
    uint _S1317 = min(_S1312, 3U);
    float4 _S1318 = _S1316[_S1310].fogReach_0;
    if((_S1316[_S1310].fogReach_0[_S1317]) <= 0.0f)
    {
        return;
    }
    uint3 volume_0 = _S1316[_S1310].fogVolumeSize_0.xyz;
    uint _S1319 = volume_0.z;
    float2 _S1320 = float2(volume_0.xy);
    float4 stored_4 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S1311 * _S1320, (float2)0.5f, _S1320 - 0.5f), float(_S1312 * _S1319) + FogVolumeSlice_0(min(_S1313, _S1318[_S1317]), _S1318[_S1317], _S1319) + 0.5f) / float3(240.0f, 135.0f, float(128U * max(_S1316[_S1310].viewCount_1, 1U))), 0.0f);
    _S1314 = stored_4.xyz;
    _S1315 = stored_4.w;
    return;
}

float3 OceanDiffuseSeen_0(uint _S1321, int _S1322, uint _S1323, uint _S1324, float _S1325, float _S1326)
{
    float scale_6 = gSetModelInstances_gOceanData_0[_S1321][_S1322].waterPure_0.w;
    float share_13 = saturate(max(_S1325, 0.0f) / scale_6);
    uint _S1327 = min(uint(23.0f * pow(share_13, 0.3333333432674408f)), 22U);
    float nearDepth_1 = scale_6 * pow(float(_S1327) / 23.0f, 3.0f);
    float way_1 = acos(clamp(_S1326, -1.0f, 1.0f)) / 3.1415927410125732f * 12.0f;
    uint _S1328 = min(uint(way_1), 11U);
    uint row_0 = gSetModelInstances_gOceanData_0[_S1321][_S1322].diffuseRow_0 + (_S1323 * 2U + _S1324) * 24U + _S1327;
    int _S1329 = int(_S1328);
    int _S1330 = int(row_0);
    int _S1331 = int(_S1328 + 1U);
    float3 _S1332 = (float3)saturate(way_1 - float(_S1328));
    int _S1333 = int(row_0 + 1U);
    float3 _S1334 = (float3)1.00000000317107685e-30f;
    return exp(lerp(log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1329, _S1330, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1331, _S1330, int(0))).xyz, _S1332), _S1334)), log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1329, _S1333, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1331, _S1333, int(0))).xyz, _S1332), _S1334)), (float3)saturate((share_13 * scale_6 - nearDepth_1) / (scale_6 * pow(float(_S1327 + 1U) / 23.0f, 3.0f) - nearDepth_1))));
}

float3 OceanDiffuseLight_0(uint _S1335, int _S1336, int _S1337, uint _S1338, float _S1339, float3 _S1340)
{
    float _S1341 = _S1340.y;
    float3 light_25 = OceanDiffuseSeen_0(_S1335, _S1336, _S1338, 1U, _S1339, _S1341) * (3.1415927410125732f * EnvironmentIrradiance_0(_S1337, float3(0.0f, 1.0f, 0.0f), gSetModelInstances_gOceanData_0[_S1335][_S1336].surface_0.x));
    LightData_0 sun_2;
    float3 toLight_15;
    bool _S1342 = OceanAirLight_0(sun_2, toLight_15);
    if(!_S1342)
    {
        return light_25;
    }
    float cosine_10 = toLight_15.y;
    return light_25 + OceanDiffuseSeen_0(_S1335, _S1336, _S1338, 0U, _S1339, _S1341) * (sun_2.intensity_0.xyz * cosine_10 * (1.0f - OceanFresnelIn_0(cosine_10)) / (1.0f - OceanFresnelIn_0(1.0f)));
}

float3 OceanBeamSeen_0(uint _S1343, int _S1344, float3 _S1345, float _S1346, float _S1347, float3 _S1348)
{
    StructuredBuffer<OceanData_0 > _S1349 = gSetModelInstances_gOceanData_0[_S1343];
    float cosine_11 = dot(_S1345, _S1348);
    float _S1350 = OceanPurePhase_0(cosine_11);
    float _S1351 = OceanParticlePhaseSeen_0(cosine_11);
    float _S1352 = _S1345.y;
    float up_2 = _S1348.y;
    bool _S1353 = up_2 > 0.0f;
    float _S1354;
    if(_S1353)
    {
        _S1354 = _S1347 / up_2;
    }
    else
    {
        _S1354 = 0.0f;
    }
    float3 _S1355 = (float3)0.0f;
    uint it_1 = 0U;
    float3 light_26 = _S1355;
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
        float3 optics_1 = OceanSeenOptics_0(_S1349[_S1344].waterOptics_0[it_1].xyz);
        float _S1356 = optics_1.x;
        float _S1357 = optics_1.z;
        float scattering_2 = _S1356 * optics_1.y * (_S1357 * _S1350 + (1.0f - _S1357) * _S1351);
        float down_0 = _S1356 * _S1347 / _S1352;
        float rate_4 = _S1356 * (1.0f - up_2 / _S1352);
        float sum_3;
        if(_S1353)
        {
            float gap_1 = rate_4 * _S1354;
            if((abs(gap_1)) < 0.0010000000474974513f)
            {
                sum_3 = exp(- down_0) * _S1354 * (1.0f - 0.5f * gap_1);
            }
            else
            {
                sum_3 = (exp(- down_0) - exp(- _S1356 * _S1354)) / rate_4;
            }
        }
        else
        {
            sum_3 = exp(- down_0) / rate_4;
        }
        float3 light_27 = light_26 + _S1349[_S1344].waterRgb_0[it_1].xyz * (scattering_2 * sum_3);
        it_1 = it_1 + 1U;
        light_26 = light_27;
    }
    return max(light_26 * _S1346, _S1355);
}

float3 OceanWaterLight_0(uint _S1358, int _S1359, int _S1360, float _S1361, float3 _S1362)
{
    float3 _S1363 = OceanDiffuseLight_0(_S1358, _S1359, _S1360, 1U, _S1361, _S1362);
    LightData_0 sun_3;
    float3 toLight_16;
    bool _S1364 = OceanAirLight_0(sun_3, toLight_16);
    if(!_S1364)
    {
        return _S1363;
    }
    float2 across_8 = toLight_16.xz / 1.3400000333786011f;
    float bent_1 = sqrt(max(1.0f - dot(across_8, across_8), 9.99999997475242708e-07f));
    return _S1363 + sun_3.intensity_0.xyz * OceanBeamSeen_0(_S1358, _S1359, float3(across_8.x, bent_1, across_8.y), OceanLightMean_0(toLight_16.y) / bent_1, _S1361, _S1362);
}

void OceanWaterAlong_0(uint _S1365, int _S1366, float2 _S1367, uint _S1368, float _S1369, out float3 _S1370, out float3 _S1371)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1372 = gSetModelInstances_gAerialPerspectiveData_0[_S1365];
    uint _S1373 = gPushConstants_0.frameIndex_0;
    float nearTransmittance_0;
    FogVolumeAt_0(_S1365, _S1366, _S1367, _S1368, _S1369, _S1370, nearTransmittance_0);
    _S1371 = OceanWaterLeft_0(_S1373, int(0), _S1369);
    uint _S1374 = min(_S1368, 3U);
    float4 _S1375 = _S1372[_S1366].fogReach_0;
    if(_S1369 <= (_S1372[_S1366].fogReach_0[_S1374]))
    {
        return;
    }
    float3 _S1376 = OceanWaterLeft_0(_S1373, int(0), _S1375[_S1374]);
    if(!any(_S1376 > 9.9999997473787516e-05f))
    {
        return;
    }
    float3 _S1377 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1368, _S1367 * 2.0f - 1.0f);
    _S1370 = _S1370 + _S1376 * OceanWaterLight_0(_S1373, int(0), int(0), max(OceanDepthAt_0(_S1373, int(0), gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1368].eyePosition_0.xyz + _S1377 * (_S1375[_S1374] / _S1372[_S1366].metersPerUnit_1), false), 0.0f), _S1377) * (1.0f - OceanWaterLeft_0(_S1373, int(0), _S1369 - _S1375[_S1374]));
    return;
}

float AerialPerspectiveRise_0(uint _S1378, uint _S1379, float2 _S1380)
{
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S1378][_S1379].inverseViewProjection_1, float4(_S1380, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S1378][_S1379].inverseViewProjection_1, float4(_S1380, 0.0f, 1.0f));
    return farPoint_1.y * nearPoint_1.w - nearPoint_1.y * farPoint_1.w;
}

AerialPerspectiveTaps_0 AerialPerspectiveTapsAt_0(uint _S1381, int _S1382, float2 _S1383, uint _S1384, float _S1385, uint _S1386)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1387 = gSetModelInstances_gAerialPerspectiveData_0[_S1381];
    float2 cells_2 = float2(160.0f, 90.0f);
    float _S1388 = float(_S1386);
    float2 size_11 = cells_2 / _S1388;
    uint sliceCount_3 = 64U / _S1386;
    float w_1 = (float(_S1384 * sliceCount_3) + min(_S1385 / _S1388, float(sliceCount_3 - 1U)) + 0.5f) / float(sliceCount_3 * max(_S1387[_S1382].viewCount_1, 1U));
    float2 cell_4 = clamp((_S1383 * cells_2 - 0.5f) / _S1388, (float2)0.0f, size_11 - 1.0f);
    AerialPerspectiveTaps_0 taps_1;
    taps_1.uvw_1[int(0)] = float3((cell_4 + 0.5f) / size_11, w_1);
    taps_1.weights_4 = float4(1.0f, 0.0f, 0.0f, 0.0f);
    taps_1.count_5 = 1U;
    uint _S1389 = gPushConstants_0.frameIndex_0;
    bool _S1390 = (AerialPerspectiveRise_0(gPushConstants_0.frameIndex_0, _S1384, _S1383 * 2.0f - 1.0f)) >= 0.0f;
    float2 _S1391 = min(floor(cell_4), size_11 - 2.0f);
    float2 f_8 = cell_4 - _S1391;
    float _S1392 = f_8.x;
    float _S1393 = 1.0f - _S1392;
    float _S1394 = f_8.y;
    float _S1395 = 1.0f - _S1394;
    float4 weights_5 = float4(_S1393 * _S1395, _S1392 * _S1395, _S1393 * _S1394, _S1392 * _S1394);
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
        float2 at_26 = _S1391 + float2(float(tapIt_3 & 1U), float(tapIt_3 >> 1U));
        uvw_2[tapIt_3] = float3((at_26 + 0.5f) / size_11, w_1);
        if(((AerialPerspectiveRise_0(_S1389, _S1384, (at_26 * _S1388 + 0.5f) / cells_2 * 2.0f - 1.0f)) >= 0.0f) != _S1390)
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
    taps_1.count_5 = 4U;
    return taps_1;
}

void AerialPerspectiveAirAt_0(uint _S1396, int _S1397, float2 _S1398, uint _S1399, float3 _S1400, float3 _S1401, float _S1402, out float3 _S1403, out float3 _S1404)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1405 = gSetModelInstances_gAerialPerspectiveData_0[_S1396];
    _S1403 = (float3)0.0f;
    _S1404 = (float3)1.0f;
    if((_S1405[_S1397].skyAir_0) == 0U)
    {
        return;
    }
    float _S1406 = _S1402 * _S1405[_S1397].metersPerUnit_1;
    AerialPerspectiveTaps_0 _S1407 = AerialPerspectiveTapsAt_0(_S1396, _S1397, _S1398, _S1399, AerialPerspectiveSlice_0(_S1406), 2U);
    _S1403 = AerialPerspectiveRead_0(2U, _S1407);
    _S1404 = SkyTransmittanceAlong_0(6360.0f + AerialPerspectiveAltitude_0(_S1396, _S1397, _S1400.y), _S1401.y, _S1406 * 0.0010000000474974513f, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x);
    return;
}

float FogWayBetween_0(uint _S1408, int _S1409, float3 _S1410, float _S1411, float _S1412, out float _S1413, out float _S1414)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1415 = gSetModelInstances_gAerialPerspectiveData_0[_S1408];
    _S1413 = 0.0f;
    _S1414 = 0.0f;
    bool _S1416;
    if((_S1415[_S1409].enabled_2) == 0U)
    {
        _S1416 = true;
    }
    else
    {
        _S1416 = (_S1415[_S1409].fog_0.x) <= 0.0f;
    }
    if(_S1416)
    {
        _S1416 = true;
    }
    else
    {
        _S1416 = !(_S1412 > 0.0f);
    }
    if(_S1416)
    {
        return 0.0f;
    }
    float _S1417 = AerialPerspectiveAltitude_0(_S1408, _S1409, _S1411);
    float _S1418 = 6360.0f + _S1417;
    float farAltitude_0 = length(float3(0.0f, _S1418, 0.0f) + _S1410 * (_S1412 * 0.0010000000474974513f)) - 6360.0f;
    float lowest_1;
    bool sky_2;
    float _S1419 = FogDepthAlongDirection_0(_S1408, _S1409, _S1410, _S1417, lowest_1, sky_2);
    float farLowest_0;
    float _S1420 = FogDepthAlongDirection_0(_S1408, _S1409, _S1410, farAltitude_0, farLowest_0, sky_2);
    float _S1421 = max(_S1419 - _S1420, 0.0f);
    float fall_3 = - _S1410.y;
    float over_1;
    if(fall_3 > 0.0f)
    {
        over_1 = _S1418 * fall_3 * 1000.0f;
    }
    else
    {
        over_1 = 0.0f;
    }
    if(over_1 > 0.0f)
    {
        _S1416 = _S1412 > over_1;
    }
    else
    {
        _S1416 = false;
    }
    float least_2;
    float at_27;
    if(_S1416)
    {
        least_2 = lowest_1;
        at_27 = over_1;
    }
    else
    {
        if(farAltitude_0 < _S1417)
        {
            least_2 = farAltitude_0;
            at_27 = _S1412;
        }
        else
        {
            least_2 = _S1417;
            at_27 = 0.0f;
        }
    }
    float _S1422 = _S1421 / max(FogExtinction_1(_S1408, _S1409, least_2), 9.999999960041972e-13f) * 1000.0f;
    _S1413 = _S1422;
    float half_1 = 0.5f * min(_S1422, _S1412);
    _S1414 = clamp(at_27, half_1, _S1412 - half_1);
    return _S1421;
}

void FogLightAlong_0(uint _S1423, int _S1424, float3 _S1425, float _S1426, float _S1427, float _S1428, out float3 _S1429, out float3 _S1430)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1431 = gSetModelInstances_gAerialPerspectiveData_0[_S1423];
    _S1429 = (float3)0.0f;
    _S1430 = (float3)1.0f;
    if(!(_S1427 > 0.0f))
    {
        return;
    }
    float _S1432 = AerialPerspectiveAltitude_0(_S1423, _S1424, _S1426);
    float _S1433 = - _S1427;
    float through_8 = exp(_S1433);
    float fall_4 = - _S1425.y;
    float muSun_0 = _S1431[_S1424].sun_0.y;
    bool _S1434;
    if(fall_4 > 0.0f)
    {
        _S1434 = muSun_0 > 0.0f;
    }
    else
    {
        _S1434 = false;
    }
    if(_S1434)
    {
        _S1434 = _S1427 > 9.9999997473787516e-05f;
    }
    else
    {
        _S1434 = false;
    }
    float sunShare_0;
    if(_S1434)
    {
        float deeper_0 = 1.0f + fall_4 / muSun_0;
        sunShare_0 = (1.0f - exp(_S1433 * deeper_0)) / (deeper_0 * (1.0f - through_8));
    }
    else
    {
        sunShare_0 = 1.0f;
    }
    _S1429 = _S1431[_S1424].fogScattering_0.xyz * (FogSunToward_0(_S1423, _S1424, _S1425, _S1432, _S1428) * sunShare_0 + FogAroundShaded_0(int(0), _S1425, _S1431[_S1424].fogForwardShare_0, _S1428)) * (1.0f - through_8);
    _S1430 = (float3)through_8;
    return;
}

void AerialPerspectiveAt_0(uint _S1435, int _S1436, float2 _S1437, uint _S1438, float _S1439, out float3 _S1440, out float3 _S1441)
{
    StructuredBuffer<AerialPerspectiveData_0 > _S1442 = gSetModelInstances_gAerialPerspectiveData_0[_S1435];
    float _S1443 = _S1442[_S1436].metersPerUnit_1;
    float meters_3 = _S1439 * _S1442[_S1436].metersPerUnit_1;
    if(OceanWaterInVolume_0(_S1435, _S1436, _S1438))
    {
        OceanWaterAlong_0(_S1435, _S1436, _S1437, _S1438, meters_3, _S1440, _S1441);
        return;
    }
    float3 fogLight_3;
    float fogTransmittance_2;
    FogVolumeAt_0(_S1435, _S1436, _S1437, _S1438, meters_3, fogLight_3, fogTransmittance_2);
    float reach_5;
    if((_S1442[_S1436].fogVolume_0) != 0U)
    {
        reach_5 = _S1442[_S1436].fogReach_0[min(_S1438, 3U)];
    }
    else
    {
        reach_5 = 0.0f;
    }
    if(reach_5 > 0.0f)
    {
        float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1438].eyePosition_0.xyz;
        float3 _S1444 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1438, _S1437 * 2.0f - 1.0f);
        AerialPerspectiveAirAt_0(_S1435, _S1436, _S1437, _S1438, eye_0, _S1444, min(meters_3, reach_5) / _S1443, _S1440, _S1441);
        if(meters_3 > reach_5)
        {
            float3 farAirLight_0;
            float3 farAirTransmittance_0;
            AerialPerspectiveAirAt_0(_S1435, _S1436, _S1437, _S1438, eye_0, _S1444, _S1439, farAirLight_0, farAirTransmittance_0);
            float y_4 = eye_0.y + _S1444.y * (reach_5 / _S1443);
            float _S1445 = meters_3 - reach_5;
            float way_2;
            float middle_0;
            float _S1446 = FogWayBetween_0(_S1435, _S1436, _S1444, y_4, _S1445, way_2, middle_0);
            float wayShare_0 = saturate(way_2 / 1000.0f);
            float3 point_6 = eye_0 + _S1444 * ((reach_5 + middle_0) / _S1443);
            float _S1447 = CloudShaftAt_0(_S1435, _S1436, point_6, _S1442[_S1436].sun_0.xyz);
            uint _S1448 = _S1442[_S1436].shaftLight_0;
            float sunShade_0;
            if((_S1442[_S1436].shaftLight_0) != 4294967295U)
            {
                float _S1449 = AerialPerspectiveShadow_0(_S1448, point_6);
                sunShade_0 = _S1447 * _S1449;
            }
            else
            {
                sunShade_0 = _S1447;
            }
            if(wayShare_0 > 0.0f)
            {
                sunShade_0 = lerp(sunShade_0, BackdropShadowsAt_0(_S1437, _S1438).w, wayShare_0);
            }
            float3 pastFogLight_0;
            float3 pastFogTransmittance_0;
            FogLightAlong_0(_S1435, _S1436, _S1444, y_4, _S1446, sunShade_0, pastFogLight_0, pastFogTransmittance_0);
            float3 _S1450 = (float3)9.99999997475242708e-07f;
            float3 pastLight_0;
            float3 pastTransmittance_0;
            FogWithAir_0(pastFogLight_0, _S1446, saturate(way_2 / _S1445), max(farAirLight_0 - _S1440, (float3)0.0f) / max(_S1441, _S1450), saturate(farAirTransmittance_0 / max(_S1441, _S1450)), pastLight_0, pastTransmittance_0);
            _S1440 = _S1440 + _S1441 * pastLight_0;
            _S1441 = _S1441 * pastTransmittance_0;
        }
    }
    else
    {
        AerialPerspectiveTaps_0 _S1451 = AerialPerspectiveTapsAt_0(_S1435, _S1436, _S1437, _S1438, AerialPerspectiveSlice_0(meters_3), 1U);
        _S1440 = AerialPerspectiveRead_0(0U, _S1451);
        _S1441 = AerialPerspectiveRead_0(1U, _S1451);
    }
    _S1440 = fogLight_3 + fogTransmittance_2 * _S1440;
    _S1441 = _S1441 * fogTransmittance_2;
    return;
}

bool TracedScreenSeen_0(float3 position_47, float3 normal_40, float3 direction_29, uint materialIndex_0, out float3 radiance_6)
{
    float3 _S1452 = (float3)0.0f;
    radiance_6 = _S1452;
    StructuredBuffer<ViewData_0 > _S1453 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1454 = gShadingViewId_0;
    uint _S1455 = gSetMaterial_gMaterialData_0[materialIndex_0].flags_0;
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
    if((_S1455 & 544U) != 0U)
    {
        alpha_3 = 0.0f;
    }
    else
    {
        alpha_3 = gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0 * gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0;
    }
    float _S1456;
    if(metal_0)
    {
        _S1456 = 0.035000000149011612f;
    }
    else
    {
        _S1456 = 0.51999998092651367f;
    }
    float3 _S1457 = _S1453[_S1454].eyePosition_0.xyz;
    if((dot(direction_29, normalize(position_47 - _S1457))) < (cos(max(alpha_3, _S1456))))
    {
        return false;
    }
    float4 clip_19 = mul(_S1453[_S1454].viewProjection_1, float4(position_47, 1.0f));
    float _S1458 = clip_19.w;
    if(_S1458 <= 0.0f)
    {
        return false;
    }
    float2 local_6 = clip_19.xy / _S1458 * 0.5f + 0.5f;
    float2 _S1459 = _S1453[_S1454].viewport_0.zw;
    float2 _S1460 = _S1453[_S1454].viewport_0.xy;
    float2 at_28 = local_6 * _S1459 + _S1460;
    if(any(at_28 < _S1460))
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = any(at_28 >= (_S1460 + _S1459));
    }
    if(metal_0)
    {
        return false;
    }
    int3 texel_4 = int3(int2(at_28), int(0));
    float2 seen_8 = gSetGlobalTextures_gTextures_0[114U].Load(texel_4).xy;
    float expected_0 = distance(_S1457, position_47);
    float _S1461 = seen_8.x;
    if(_S1461 < 0.0f)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (abs(_S1461 - expected_0)) > (0.0099999997764825821f * expected_0);
    }
    if(metal_0)
    {
        metal_0 = true;
    }
    else
    {
        metal_0 = (dot(EmitterUnpackNormal_0(seen_8.y), normal_40)) < 0.89999997615814209f;
    }
    if(metal_0)
    {
        return false;
    }
    float4 copied_0 = gSetGlobalTextures_gTextures_0[13U].Load(texel_4);
    radiance_6 = TransmissionDecompress_0(copied_0.xyz, _S1453[_S1454].exposure_1);
    uint _S1462 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        float3 airLight_3;
        float3 airTransmittance_1;
        AerialPerspectiveAt_0(_S1462, int(0), local_6, gShadingViewId_0, expected_0, airLight_3, airTransmittance_1);
        radiance_6 = max(radiance_6 - copied_0.w * airLight_3, _S1452) / max(airTransmittance_1, (float3)9.99999997475242708e-07f);
    }
    return true;
}

void SurfaceUnderSpecular_0(inout Surface_0 surface_13, float3 specular_4)
{
    float3 _S1463 = 1.0f - specular_4;
    surface_13.diffuseColor_0 = surface_13.diffuseColor_0 * _S1463;
    surface_13.diffuseTransmissionColor_0 = surface_13.diffuseTransmissionColor_0 * _S1463;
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

uint2 TracedLightRange_0(float3 position_48, out bool cells_3)
{
    uint frameIndex_13 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_17 = GiClip_0(0U);
    bool _S1464 = (gi_17.enabled_1) != 0U;
    cells_3 = _S1464;
    if(!_S1464)
    {
        return uint2(0U, gPushConstants_0.lightCount_0);
    }
    uint clipIt_3 = 0U;
    for(;;)
    {
        uint _S1465 = clipIt_3 + 1U;
        if(_S1465 < (gi_17.clipCount_0))
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_3);
        if(all((abs(position_48 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {
            break;
        }
        clipIt_3 = _S1465;
    }
    GiData_0 gi_18 = GiClip_0(clipIt_3);
    float3 _S1466 = float3(GiLevelSize_0(gi_18, 0U));
    uint3 _S1467 = min(uint3(clamp((position_48 - gi_18.volumeOrigin_0.xyz) / gi_18.volumeOrigin_0.w, (float3)0.0f, _S1466 - 0.0010000000474974513f) / _S1466 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_13].Load(gi_18.lightCellFirst_0 + (_S1467.z * 16U + _S1467.y) * 16U + _S1467.x);
}

float3 LightMirror_0(uint lightIndex_9, LightData_0 light_28, float3 position_49, float3 geometryNormal_12, out float3 toMirror_0, out float3 unfocused_3, out float swing_3)
{
    toMirror_0 = float3(0.0f, -1.0f, 0.0f);
    float3 _S1468 = (float3)0.0f;
    unfocused_3 = _S1468;
    swing_3 = 0.0f;
    if(Skipped_0(12288U))
    {
        return _S1468;
    }
    uint _S1469 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S1470 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    bool _S1471;
    if((_S1470[int(0)].present_0) == 0U)
    {
        _S1471 = true;
    }
    else
    {
        _S1471 = (_S1470[int(0)].lightSideCount_0) < 2U;
    }
    if(_S1471)
    {
        _S1471 = true;
    }
    else
    {
        _S1471 = lightIndex_9 != (_S1470[int(0)].light_0);
    }
    if(_S1471)
    {
        return _S1468;
    }
    float over_2 = - LightWaterDepth_0(_S1469, int(0), position_49);
    if(!(over_2 > 0.0f))
    {
        return _S1468;
    }
    float metersPerUnit_4 = gPushConstants_0.metersPerUnit_0;
    float3 toLight_17;
    float falloff_1 = LightFalloff_0(light_28, position_49, toLight_17);
    toMirror_0 = float3(toLight_17.x, - toLight_17.y, toLight_17.z);
    if(falloff_1 <= 0.0f)
    {
        _S1471 = true;
    }
    else
    {
        _S1471 = (dot(geometryNormal_12, toMirror_0)) <= 0.0f;
    }
    if(_S1471)
    {
        return _S1468;
    }
    float2 place_14 = position_49.xz * metersPerUnit_4;
    float outside_0;
    if((OceanLightHeld_0(_S1469, int(0), lightIndex_9, 1U, place_14, over_2)) < 1.0f)
    {
        float3 sea_4 = position_49 + toMirror_0 * (over_2 / (toLight_17.y * metersPerUnit_4));
        ShadowMapPlace_0 mapPlace_0;
        if((gPushConstants_0.shadows_0) != 0U)
        {
            uint _S1472 = PlaceInShadowMap_0(lightIndex_9, light_28, sea_4, float3(0.0f, 1.0f, 0.0f), toLight_17, mapPlace_0);
            _S1471 = _S1472 == 0U;
        }
        else
        {
            _S1471 = false;
        }
        if(_S1471)
        {
            float _S1473 = ShadowMapFilter_0(mapPlace_0.uv_8, mapPlace_0.depth_8);
            outside_0 = _S1473;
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
    float _S1474 = OceanLightFocusing_0(_S1469, int(0), lightIndex_9, 1U, place_14, over_2, geometryNormal_12.xz, rest_1, swing_3);
    float3 _S1475 = (float3)(falloff_1 * OceanFresnelIn_0(toLight_17.y));
    unfocused_3 = _S1475;
    return _S1475 * (_S1474 + (outside_0 - 1.0f) * rest_1);
}

float3 LightMirror_1(uint lightIndex_10, LightData_0 light_29, float3 position_50, float3 geometryNormal_13, out float3 toMirror_1)
{
    float3 unfocused_4;
    float swing_4;
    float3 _S1476 = LightMirror_0(lightIndex_10, light_29, position_50, geometryNormal_13, toMirror_1, unfocused_4, swing_4);
    return _S1476;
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
    float _S1477;
    if(sum_4 > 0.0f)
    {
        _S1477 = 0.5f / sum_4;
    }
    else
    {
        _S1477 = 0.0f;
    }
    return _S1477;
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
    float _S1478 = 1.0f - alpha2_1;
    float sum_5 = nDotL_4 * sqrt(nDotV_4 * nDotV_4 * _S1478 + alpha2_1) + nDotV_4 * sqrt(nDotL_4 * nDotL_4 * _S1478 + alpha2_1);
    float _S1479;
    if(sum_5 > 0.0f)
    {
        _S1479 = 0.5f / sum_5;
    }
    else
    {
        _S1479 = 0.0f;
    }
    return _S1479;
}

float3 BaseLobe_0(Surface_0 surface_15, float3 view_42, float3 toLight_18, float nDotL_5)
{
    float _S1480 = surface_15.roughness_11;
    float _S1481 = max(_S1480 * _S1480, 0.0010000000474974513f);
    float _S1482 = max(dot(surface_15.normal_27, view_42), 9.9999997473787516e-05f);
    float3 halfway_1 = normalize(toLight_18 + view_42);
    float nDotH_2 = saturate(dot(surface_15.normal_27, halfway_1));
    float3 fresnel_0 = lerp(SpecularFresnel_0(surface_15, saturate(dot(view_42, halfway_1))), surface_15.iridescenceFresnel_0, (float3)surface_15.iridescence_1);
    float3 diffuse_2 = (1.0f - surface_15.diffuseTransmission_1) * (1.0f - surface_15.sea_3) * surface_15.diffuseColor_0 / 3.1415927410125732f;
    float3 specular_5;
    if((surface_15.seaFoam_0) > 0.0f)
    {
        float2 alphas_3 = (float2)_S1481;
        float3 _S1483 = float3(sqrt(max(1.0f - nDotH_2 * nDotH_2, 0.0f)), 0.0f, nDotH_2);
        float3 _S1484 = float3(sqrt(max(1.0f - _S1482 * _S1482, 0.0f)), 0.0f, _S1482);
        float3 _S1485 = float3(sqrt(max(1.0f - nDotL_5 * nDotL_5, 0.0f)), 0.0f, nDotL_5);
        float3 l_0;
        float3 h_3;
        if((surface_15.anisotropy_2) > 0.0f)
        {
            alphas_3[int(0)] = lerp(_S1481, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);
            float3 _S1486 = float3(dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), nDotH_2);
            float3 _S1487 = float3(dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), nDotL_5);
            specular_5 = float3(dot(surface_15.anisotropyT_0, view_42), dot(surface_15.anisotropyB_0, view_42), _S1482);
            l_0 = _S1487;
            h_3 = _S1486;
        }
        else
        {
            specular_5 = _S1484;
            l_0 = _S1485;
            h_3 = _S1483;
        }
        float _S1488 = OceanLobeSeen_0(alphas_3, specular_5);
        float _S1489 = OceanLobeSeen_0(max(alphas_3, (float2)sqrt(2.0f * gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].slopeVariance_0)), l_0);
        bool _S1490;
        if(_S1488 > 0.0f)
        {
            _S1490 = _S1489 > 0.0f;
        }
        else
        {
            _S1490 = false;
        }
        float both_2;
        if(_S1490)
        {
            both_2 = 1.0f / (1.0f / _S1488 + 1.0f / _S1489 - 1.0f);
        }
        else
        {
            both_2 = 0.0f;
        }
        specular_5 = fresnel_0 * OceanLobeDistribution_0(alphas_3, h_3) * both_2 / (4.0f * max(nDotL_5, 9.9999997473787516e-05f) * _S1482);
    }
    else
    {
        if((surface_15.anisotropy_2) > 0.0f)
        {
            float alphaT_3 = lerp(_S1481, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);
            specular_5 = fresnel_0 * DistributionGgxAnisotropic_0(nDotH_2, dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), alphaT_3, _S1481) * VisibilityGgxAnisotropic_0(nDotL_5, _S1482, dot(surface_15.anisotropyT_0, view_42), dot(surface_15.anisotropyB_0, view_42), dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), alphaT_3, _S1481);
        }
        else
        {
            specular_5 = fresnel_0 * DistributionGgx_0(nDotH_2, _S1481) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S1482, _S1481);
        }
    }
    return diffuse_2 + specular_5 * SpecularEnergyCompensation_0(surface_15.f0_4, EnvironmentBrdfTerms_0(surface_15.roughness_11, _S1482));
}

float ShadowOccluder_0(float3 origin_15, float3 direction_30, float tmax_7, bool moving_4)
{
    BvhHit_0 _S1491 = BvhTraceScene_0(origin_15, direction_30, tmax_7, true, moving_4);
    float _S1492;
    if(BvhHitSomething_0(_S1491))
    {
        _S1492 = _S1491.t_0;
    }
    else
    {
        _S1492 = -1.0f;
    }
    return _S1492;
}

float3 LightWater_1(uint lightIndex_11, LightData_0 light_30, float3 position_51, float3 geometryNormal_14, inout float3 toLight_19, float3 shadow_6)
{
    float3 unfocused_5;
    float swing_5;
    float3 _S1493 = LightWater_0(lightIndex_11, light_30, position_51, geometryNormal_14, toLight_19, shadow_6, unfocused_5, swing_5);
    return _S1493;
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

float3 TracedEmitterSeen_0(float3 position_52, float3 normal_41, out bool hidden_3)
{
    hidden_3 = false;
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    StructuredBuffer<ViewData_0 > _S1494 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1495 = gShadingViewId_0;
    float4 clip_20 = mul(_S1494[_S1495].viewProjection_1, float4(position_52, 1.0f));
    float _S1496 = clip_20.w;
    if(_S1496 <= 0.0f)
    {
        return (float3)-1.0f;
    }
    float2 _S1497 = _S1494[_S1495].viewport_0.zw;
    float2 _S1498 = _S1494[_S1495].viewport_0.xy;
    float2 at_29 = (clip_20.xy / _S1496 * 0.5f + 0.5f) * _S1497 + _S1498;
    bool _S1499;
    if(any(at_29 < _S1498))
    {
        _S1499 = true;
    }
    else
    {
        _S1499 = any(at_29 >= (_S1498 + _S1497));
    }
    if(_S1499)
    {
        return (float3)-1.0f;
    }
    int2 _S1500 = int2(at_29);
    uint current_0 = (data_0.frame_0) & 1U;
    int3 _S1501 = int3(_S1500, int(0));
    float2 seen_9 = gSetGlobalTextures_gTextures_0[71U + current_0].Load(_S1501).xy;
    float expected_1 = distance(_S1494[_S1495].eyePosition_0.xyz, position_52);
    float _S1502 = seen_9.x;
    if(_S1502 < 0.0f)
    {
        _S1499 = true;
    }
    else
    {
        _S1499 = (abs(_S1502 - expected_1)) > (0.0099999997764825821f * expected_1);
    }
    if(_S1499)
    {
        _S1499 = true;
    }
    else
    {
        _S1499 = (dot(EmitterUnpackNormal_0(seen_9.y), normal_41)) < 0.89999997615814209f;
    }
    hidden_3 = _S1499;
    if(_S1499)
    {
        return (float3)-1.0f;
    }
    float4 light_31 = gSetGlobalTextures_gTextures_0[47U + current_0].Load(_S1501);
    float3 _S1503;
    if((light_31.w) >= 0.0f)
    {
        _S1503 = light_31.xyz + EmitterCausticsAt_0(_S1500);
    }
    else
    {
        _S1503 = (float3)-1.0f;
    }
    return _S1503;
}

bool GiKeptInside_0(uint2 kept_13)
{
    return ((kept_13.y) & 16777215U) == 16777215U;
}

float3 TracedEmitterKeptIn_0(GiClipView_0 clip_21, bool moves_1, float3 position_53, float3 normal_42, float3 geometryNormal_15, out float weights_6)
{
    uint3 _S1504 = clip_21.volumeSize_1.xyz;
    float3 along_8 = abs(geometryNormal_15);
    float _S1505 = along_8.x;
    float _S1506 = along_8.y;
    bool _S1507;
    if(_S1505 >= _S1506)
    {
        _S1507 = _S1505 >= (along_8.z);
    }
    else
    {
        _S1507 = false;
    }
    int _S1508 = int(_S1507);
    if(_S1506 > _S1505)
    {
        _S1507 = _S1506 >= (along_8.z);
    }
    else
    {
        _S1507 = false;
    }
    int _S1509 = int(_S1507);
    float _S1510 = along_8.z;
    if(_S1510 > _S1505)
    {
        _S1507 = _S1510 > _S1506;
    }
    else
    {
        _S1507 = false;
    }
    int _S1511 = int(_S1507);
    int3 axis_3 = int3(_S1508, _S1509, _S1511);
    int3 _S1512 = axis_3 * sign(geometryNormal_15);
    int3 acrossA_0;
    if(_S1508 != int(0))
    {
        acrossA_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossA_0 = int3(int(1), int(0), int(0));
    }
    int3 acrossB_0;
    if(_S1511 != int(0))
    {
        acrossB_0 = int3(int(0), int(1), int(0));
    }
    else
    {
        acrossB_0 = int3(int(0), int(0), int(1));
    }
    float3 coordinate_8 = (position_53 - clip_21.volumeOrigin_1.xyz) / clip_21.volumeOrigin_1.w - geometryNormal_15 * 0.05000000074505806f;
    float3 tap_3 = coordinate_8 - 0.5f;
    float3 _S1513 = floor(tap_3);
    int3 _S1514 = int3(_S1513) * (int(1) - axis_3) + int3(floor(coordinate_8)) * axis_3;
    float3 _S1515 = tap_3 - _S1513;
    float _S1516 = dot(_S1515, float3(acrossA_0));
    float _S1517 = dot(_S1515, float3(acrossB_0));
    float3 _S1518 = (float3)0.0f;
    weights_6 = 0.0f;
    uint columnIt_0 = 0U;
    float3 light_32 = _S1518;
    for(;;)
    {
        if(columnIt_0 < 4U)
        {
        }
        else
        {
            break;
        }
        uint _S1519 = columnIt_0 & 1U;
        float _S1520;
        if(_S1519 != 0U)
        {
            _S1520 = _S1516;
        }
        else
        {
            _S1520 = 1.0f - _S1516;
        }
        float _S1521;
        if((columnIt_0 & 2U) != 0U)
        {
            _S1521 = _S1517;
        }
        else
        {
            _S1521 = 1.0f - _S1517;
        }
        float weight_5 = _S1520 * _S1521;
        float3 light_33;
        if(weight_5 <= 0.0f)
        {
            light_33 = light_32;
            columnIt_0 = columnIt_0 + 1U;
            light_32 = light_33;
            continue;
        }
        int3 _S1522 = _S1514 + acrossA_0 * int(_S1519) + acrossB_0 * int(columnIt_0 >> int(1));
        uint tryIt_0 = 0U;
        int3 at_30 = _S1522;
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
            if(any(at_30 < int(0)))
            {
                _S1507 = true;
            }
            else
            {
                _S1507 = any(at_30 >= int3(_S1504));
            }
            if(_S1507)
            {
                int3 at_31 = at_30 + _S1512;
                tryIt_0 = tryIt_0 + 1U;
                at_30 = at_31;
                continue;
            }
            uint index_7 = clip_21.voxelFirst_1 + GiVoxelIndex_0(uint3(at_30), _S1504);
            GiVoxel_0 voxel_14 = gSetModelInstances_gGiVoxels_0[index_7];
            bool _S1523;
            if(((gSetModelInstances_gGiVoxels_0[index_7].albedo_0) >> int(24)) == 0U)
            {
                _S1523 = true;
            }
            else
            {
                _S1523 = (dot(GiVoxelNormal_0(voxel_14.normal_0), geometryNormal_15)) < 0.5f;
            }
            if(_S1523)
            {
                int3 at_31 = at_30 + _S1512;
                tryIt_0 = tryIt_0 + 1U;
                at_30 = at_31;
                continue;
            }
            bool still_0;
            if(moves_1)
            {
                GiVoxel_0 kept_14 = gSetModelInstances_gGiStaticVoxels_0[index_7];
                if((gSetModelInstances_gGiStaticVoxels_0[index_7].albedo_0) == (voxel_14.albedo_0))
                {
                    still_0 = (kept_14.normal_0) == (voxel_14.normal_0);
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
            uint2 kept_15 = gSetModelInstances_gGiKept_0[index_7];
            bool _S1524;
            if(still_0)
            {
                _S1524 = !GiKeptInside_0(kept_15);
            }
            else
            {
                _S1524 = false;
            }
            if(_S1524)
            {
                float3 light_34 = light_32 + weight_5 * GiKeptIrradiance_0(kept_15, normal_42);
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
        light_32 = _S1518;
    }
    return light_32;
}

float3 TracedEmitterKept_0(float3 position_54, float3 normal_43, float3 geometryNormal_16, out bool found_2)
{
    found_2 = false;
    GiData_0 gi_19 = GiClip_0(0U);
    if((gi_19.enabled_1) == 0U)
    {
        return (float3)0.0f;
    }
    bool _S1525 = (gi_19.moving_0) != 0U;
    float3 _S1526 = (float3)0.0f;
    uint clipIt_4 = 0U;
    float remaining_2 = 1.0f;
    float3 light_35 = _S1526;
    float covered_2 = 0.0f;
    for(;;)
    {
        bool _S1527;
        if(clipIt_4 < (gi_19.clipCount_0))
        {
            _S1527 = remaining_2 > 0.0f;
        }
        else
        {
            _S1527 = false;
        }
        if(_S1527)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_22 = GiClipViewAt_0(clipIt_4);
        float weight_6 = GiClipWeight_0(clip_22, position_54);
        if(weight_6 <= 0.0f)
        {
            clipIt_4 = clipIt_4 + 1U;
            continue;
        }
        float share_14 = remaining_2 * weight_6;
        float remaining_3 = remaining_2 - share_14;
        float weights_7;
        float3 kept_16 = TracedEmitterKeptIn_0(clip_22, _S1525, position_54, normal_43, geometryNormal_16, weights_7);
        if(weights_7 <= 0.0f)
        {
            remaining_2 = remaining_3;
            clipIt_4 = clipIt_4 + 1U;
            continue;
        }
        float3 light_36 = light_35 + share_14 * kept_16;
        float covered_3 = covered_2 + share_14;
        remaining_2 = remaining_3;
        light_35 = light_36;
        covered_2 = covered_3;
        clipIt_4 = clipIt_4 + 1U;
    }
    bool _S1528 = covered_2 > 0.0f;
    found_2 = _S1528;
    if(_S1528)
    {
        light_35 = light_35 / covered_2;
    }
    else
    {
        light_35 = _S1526;
    }
    return light_35;
}

uint GiWorldBucket_0(float3 normal_44)
{
    if((dot(normal_44, normal_44)) < 0.5f)
    {
        return 6U;
    }
    float3 extent_1 = abs(normal_44);
    float _S1529 = extent_1.x;
    float _S1530 = extent_1.y;
    bool _S1531;
    if(_S1529 >= _S1530)
    {
        _S1531 = _S1529 >= (extent_1.z);
    }
    else
    {
        _S1531 = false;
    }
    uint axis_4;
    if(_S1531)
    {
        axis_4 = 0U;
    }
    else
    {
        if(_S1530 >= (extent_1.z))
        {
            axis_4 = 1U;
        }
        else
        {
            axis_4 = 2U;
        }
    }
    uint _S1532 = axis_4 * 2U;
    if((normal_44[axis_4]) < 0.0f)
    {
        axis_4 = 1U;
    }
    else
    {
        axis_4 = 0U;
    }
    return _S1532 + axis_4;
}

float3 ViewRay_1(uint _S1533, int _S1534, float2 _S1535)
{
    float4 nearPoint_2 = mul(gSetView_gViewData_0[_S1533][_S1534].inverseViewProjection_1, float4(_S1535, 1.0f, 1.0f));
    float4 farPoint_2 = mul(gSetView_gViewData_0[_S1533][_S1534].inverseViewProjection_1, float4(_S1535, 0.0f, 1.0f));
    return normalize(farPoint_2.xyz * nearPoint_2.w - nearPoint_2.xyz * farPoint_2.w);
}

int EmitterCausticCellLevel_0(float3 position_55, float3 normal_45)
{
    float3 toEye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz - position_55;
    float _S1536 = max(length(toEye_0), 1.00000000317107685e-30f);
    return clamp(int(round(log2(max(_S1536 * length(ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(0.0f, 0.0f)) - ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(2.0f / gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].viewport_0.z, 0.0f))) * 2.0f * rsqrt(max(abs(dot(normal_45, toEye_0 / _S1536)), 0.0625f)), 1.00000000317107685e-30f)))), int(-120), int(120));
}

uint GiWorldMix_0(uint h_4)
{
    uint _S1537 = (h_4 ^ (h_4 >> int(16))) * 2146121005U;
    uint _S1538 = (_S1537 ^ (_S1537 >> int(15))) * 2221713035U;
    return _S1538 ^ (_S1538 >> int(16));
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
    bool _S1539;
    made_0 = false;
    EmitterData_0 data_1 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint _S1540 = data_1.causticCellCount_0 - 1U;
    uint _S1541 = EmitterCausticCellHash_0(place_17, level_12, bucket_2);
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
        uint index_8 = (_S1541 + probeIt_0) & _S1540;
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
            bool _S1542 = previous_0 == 0U;
            made_0 = _S1542;
            if(_S1542)
            {
                _S1539 = true;
            }
            else
            {
                _S1539 = previous_0 == key_0;
            }
            if(_S1539)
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
            _S1539 = age_0 > stalestAge_1;
        }
        else
        {
            _S1539 = false;
        }
        bool _S1543;
        if(_S1539)
        {
            _S1543 = age_0 > 64U;
        }
        else
        {
            _S1543 = false;
        }
        uint stalest_1;
        uint stalestStamp_1;
        if(_S1543)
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
        _S1539 = true;
    }
    else
    {
        _S1539 = stalest_0 == 4294967295U;
    }
    if(_S1539)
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

float3 EmitterCausticLevelLight_0(float3 position_56, uint bucket_3, int level_13, bool touch_0, out float weights_8, out float photons_0)
{
    EmitterData_0 data_2 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    float side_0 = (exp2((float(level_13))));
    float3 at_32 = position_56 / side_0 + 0.38196602463722229f - 0.5f;
    int3 _S1544 = int3(floor(at_32));
    float3 _S1545 = at_32 - float3(_S1544);
    float3 _S1546 = (float3)0.0f;
    weights_8 = 0.0f;
    photons_0 = 0.0f;
    uint cornerIt_6 = 0U;
    float3 total_5 = _S1546;
    for(;;)
    {
        if(cornerIt_6 < 8U)
        {
        }
        else
        {
            break;
        }
        int _S1547 = int(cornerIt_6 & 1U);
        int _S1548 = int((cornerIt_6 >> 1U) & 1U);
        int _S1549 = int(cornerIt_6 >> 2U);
        bool made_1;
        uint cell_6 = EmitterCausticCellFind_0(_S1544 + int3(_S1547, _S1548, _S1549), level_13, bucket_3, false, made_1);
        if(cell_6 == 4294967295U)
        {
            cornerIt_6 = cornerIt_6 + 1U;
            continue;
        }
        uint age_1 = data_2.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 2U)];
        float area_0 = asfloat(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 7U)]);
        bool _S1550;
        if(age_1 == 0U)
        {
            _S1550 = true;
        }
        else
        {
            _S1550 = !(area_0 > 0.0f);
        }
        if(_S1550)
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
        float count_6 = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 3U)]);
        float _S1551;
        if(_S1547 != int(0))
        {
            _S1551 = _S1545.x;
        }
        else
        {
            _S1551 = 1.0f - _S1545.x;
        }
        float _S1552;
        if(_S1548 != int(0))
        {
            _S1552 = _S1545.y;
        }
        else
        {
            _S1552 = 1.0f - _S1545.y;
        }
        float _S1553 = _S1551 * _S1552;
        float _S1554;
        if(_S1549 != int(0))
        {
            _S1554 = _S1545.z;
        }
        else
        {
            _S1554 = 1.0f - _S1545.z;
        }
        float _S1555 = float(age_1);
        float w_2 = _S1553 * _S1554 * saturate(max(_S1555 / 32.0f, count_6 / 16.0f));
        float3 sums_0 = _S1546;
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
        float3 total_6 = total_5 + sums_0 * (w_2 * side_0 * side_0 / (area_0 * _S1555));
        weights_8 = weights_8 + w_2;
        photons_0 = photons_0 + w_2 * count_6;
        total_5 = total_6;
        cornerIt_6 = cornerIt_6 + 1U;
    }
    if(weights_8 < 9.9999997473787516e-05f)
    {
        weights_8 = 0.0f;
        photons_0 = 0.0f;
        return _S1546;
    }
    photons_0 = photons_0 / weights_8;
    return total_5 / (weights_8 * max(data_2.causticUnit_0, 1.00000000317107685e-30f));
}

float3 EmitterCausticCellLight_0(float3 position_57, float3 normal_46, bool touch_1, int finest_0)
{
    uint _S1556 = GiWorldBucket_0(normal_46);
    int _S1557 = EmitterCausticCellLevel_0(position_57, normal_46);
    float3 _S1558 = (float3)0.0f;
    bool any_1 = false;
    float3 light_37 = _S1558;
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
        float3 here_0 = EmitterCausticLevelLight_0(position_57, _S1556, _S1557 + levelIt_0, touch_1, weights_9, photons_1);
        if(weights_9 <= 0.0f)
        {
            int missed_1 = missed_0 + int(1);
            bool _S1559;
            if(missed_1 >= int(2))
            {
                _S1559 = !any_1;
            }
            else
            {
                _S1559 = false;
            }
            if(_S1559)
            {
                break;
            }
            missed_0 = missed_1;
            levelIt_0 = levelIt_0 - int(1);
            continue;
        }
        float3 _S1560;
        if(any_1)
        {
            _S1560 = lerp(light_37, here_0, (float3)saturate((photons_1 - 8.0f) / 40.0f));
        }
        else
        {
            _S1560 = here_0;
        }
        any_1 = true;
        light_37 = _S1560;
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
    float _S1561;
    if(cosA_0 > cosB_0)
    {
        _S1561 = 1.0f;
    }
    else
    {
        _S1561 = cosA_0 * cosB_0 + sinA_0 * sinB_0;
    }
    return _S1561;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{
    float _S1562;
    if(cosA_1 > cosB_1)
    {
        _S1562 = 0.0f;
    }
    else
    {
        _S1562 = sinA_1 * cosB_1 - cosA_1 * sinB_1;
    }
    return _S1562;
}

float EmitterImportance_0(EmitterNode_0 node_0, float3 position_58, float3 normal_47)
{
    float3 _S1563 = node_0.low_0.xyz;
    float3 _S1564 = node_0.high_0.xyz;
    float3 offset_7 = position_58 - (_S1563 + _S1564) * 0.5f;
    float distance2_0 = dot(offset_7, offset_7);
    float3 extent_2 = (_S1564 - _S1563) * 0.5f;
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
    float cosIncident_0 = - dot(normal_47, toSurface_0);
    float sinIncident_0 = sqrt(max(1.0f - cosIncident_0 * cosIncident_0, 0.0f));
    float cosReceived_0;
    if((dot(normal_47, normal_47)) > 0.5f)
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

uint EmitterPickBy_0(inout EmitterRandom_0 random_4, bool one_0, float number_0, float3 position_59, float3 normal_48, out float probability_0)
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
        uint _S1565 = node_1 + 1U;
        float first_9 = EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1565), position_59, normal_48);
        float _S1566 = first_9 + EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_0), position_59, normal_48);
        if(!(_S1566 > 0.0f))
        {
            break;
        }
        float share_15 = first_9 / _S1566;
        float u_7;
        if(!one_0)
        {
            float _S1567 = EmitterRandom_Next_0(random_4);
            u_7 = _S1567;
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
            node_1 = _S1565;
        }
        else
        {
            float _S1568 = 1.0f - share_15;
            probability_0 = probability_0 * _S1568;
            u_8 = (u_7 - share_15) / _S1568;
            node_1 = second_0;
        }
        float _S1569 = min(u_8, 0.99999994039535522f);
        uint _S1570 = depthIt_0 + 1U;
        u_6 = _S1569;
        depthIt_0 = _S1570;
    }
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_5, float3 position_60, float3 normal_49, out float probability_1)
{
    uint _S1571 = EmitterPickBy_0(random_5, false, 0.0f, position_60, normal_49, probability_1);
    return _S1571;
}

float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_6)
{
    float _S1572 = EmitterRandom_Next_0(random_6);
    float _S1573 = EmitterRandom_Next_0(random_6);
    float2 u_9 = float2(_S1572, _S1573);
    float2 _S1574;
    if((_S1572 + _S1573) > 1.0f)
    {
        _S1574 = 1.0f - u_9;
    }
    else
    {
        _S1574 = u_9;
    }
    return _S1574;
}

struct EmitterPoint_0
{
    float3 position_61;
    float3 normal_50;
    float3 emission_5;
    float area_1;
    bool doubleSided_0;
};

EmitterPoint_0 EmitterPointAt_0(uint triangle_1, float2 barycentrics_4)
{
    EmitterTriangle_0 emitter_0 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_1);
    EmitterPoint_0 point_7;
    float3 _S1575 = emitter_0.edge1_0.xyz;
    float3 _S1576 = emitter_0.edge2_0.xyz;
    point_7.position_61 = emitter_0.corner_0.xyz + _S1575 * barycentrics_4.x + _S1576 * barycentrics_4.y;
    float3 across_10 = cross(_S1575, _S1576);
    float _S1577 = max(length(across_10), 1.00000000317107685e-30f);
    point_7.normal_50 = across_10 / _S1577;
    point_7.area_1 = 0.5f * _S1577;
    uint flags_6 = asuint(emitter_0.edge2_0.w);
    point_7.doubleSided_0 = (flags_6 & 1U) != 0U;
    uint _S1578 = asuint(emitter_0.corner_0.w);
    float3 _S1579 = gSetMaterial_gMaterialData_0[_S1578].emissive_0.xyz;
    point_7.emission_5 = _S1579;
    bool _S1580;
    if(any(_S1579 > 0.0f))
    {
        _S1580 = ((gSetMaterial_gMaterialData_0[_S1578].flags_0) & 8U) != 0U;
    }
    else
    {
        _S1580 = false;
    }
    if(_S1580)
    {
        uint first_10 = asuint(emitter_0.edge1_0.w);
        float2 weights_10;
        if((flags_6 & 2U) != 0U)
        {
            weights_10 = barycentrics_4.yx;
        }
        else
        {
            weights_10 = barycentrics_4;
        }
        float _S1581 = weights_10.x;
        float _S1582 = weights_10.y;
        TextureView_0 view_43 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S1578].emissiveView_0);
        float4 _S1583 = SampleViewLevel_0(view_43, ViewTexCoord_0(view_43, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_10)).texCoord01_0 * (1.0f - _S1581 - _S1582) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_10 + 1U)).texCoord01_0 * _S1581 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_10 + 2U)).texCoord01_0 * _S1582), 3.0f);
        point_7.emission_5 = point_7.emission_5 * EmissiveTexel_0(_S1583.xyz);
    }
    return point_7;
}

float EmitterGeometry_0(float3 position_62, float3 normal_51, EmitterPoint_0 point_8, float nearest2_0, out float3 toPoint_0, out float distance_8)
{
    float3 offset_8 = point_8.position_61 - position_62;
    float distance2_1 = dot(offset_8, offset_8);
    float _S1584 = sqrt(distance2_1);
    distance_8 = _S1584;
    toPoint_0 = offset_8 / max(_S1584, 1.00000000317107685e-30f);
    float cosine_13;
    if((dot(normal_51, normal_51)) > 0.5f)
    {
        cosine_13 = dot(normal_51, toPoint_0);
    }
    else
    {
        cosine_13 = 1.0f;
    }
    float emitted_0 = - dot(point_8.normal_50, toPoint_0);
    float emitted_1;
    if(point_8.doubleSided_0)
    {
        emitted_1 = abs(emitted_0);
    }
    else
    {
        emitted_1 = emitted_0;
    }
    return max(cosine_13, 0.0f) * max(emitted_1, 0.0f) / max(distance2_1, nearest2_0);
}

float EmitterTarget_0(float3 position_63, float3 normal_52, EmitterPoint_0 point_9, float nearest2_1)
{
    float3 toPoint_1;
    float distance_9;
    return Luminance_0(point_9.emission_5) * EmitterGeometry_0(position_63, normal_52, point_9, nearest2_1, toPoint_1, distance_9);
}

bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_1, float2 at_33, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_7)
{
    this_1.weight_7 = this_1.weight_7 + candidateWeight_0;
    bool _S1585;
    if(candidateWeight_0 > 0.0f)
    {
        float _S1586 = EmitterRandom_Next_0(random_7);
        _S1585 = (_S1586 * this_1.weight_7) < candidateWeight_0;
    }
    else
    {
        _S1585 = false;
    }
    if(!_S1585)
    {
        return false;
    }
    this_1.triangle_0 = candidate_1;
    this_1.barycentrics_3 = at_33;
    this_1.target_0 = candidateTarget_0;
    this_1.age_2 = 0U;
    return true;
}

void EmitterReservoir_Finish_0(inout EmitterReservoir_0 this_2)
{
    bool _S1587;
    if((this_2.triangle_0) != 4294967295U)
    {
        _S1587 = (this_2.target_0) > 0.0f;
    }
    else
    {
        _S1587 = false;
    }
    if(_S1587)
    {
        _S1587 = (this_2.count_7) > 0.0f;
    }
    else
    {
        _S1587 = false;
    }
    float _S1588;
    if(_S1587)
    {
        _S1588 = this_2.weight_7 / (this_2.count_7 * this_2.target_0);
    }
    else
    {
        _S1588 = 0.0f;
    }
    this_2.weight_7 = _S1588;
    if(_S1588 <= 0.0f)
    {
        this_2.triangle_0 = 4294967295U;
    }
    return;
}

EmitterReservoir_0 EmitterCandidates_0(float3 position_64, float3 normal_53, uint count_8, float nearest2_2, inout EmitterRandom_0 random_8)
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
        uint triangle_2 = EmitterPick_0(random_8, position_64, normal_53, probability_2);
        float2 barycentrics_5 = EmitterBarycentrics_0(random_8);
        if(triangle_2 == 4294967295U)
        {
            candidateIt_1 = candidateIt_1 + 1U;
            continue;
        }
        EmitterPoint_0 point_10 = EmitterPointAt_0(triangle_2, barycentrics_5);
        float target_1 = EmitterTarget_0(position_64, normal_53, point_10, nearest2_2);
        bool _S1589 = EmitterReservoir_Add_0(reservoir_1, triangle_2, barycentrics_5, target_1, target_1 * point_10.area_1 / max(probability_2, 1.00000000317107685e-30f), random_8);
        candidateIt_1 = candidateIt_1 + 1U;
    }
    reservoir_1.count_7 = float(count_8);
    EmitterReservoir_Finish_0(reservoir_1);
    return reservoir_1;
}

struct EmitterGlassWalk_0
{
    bool first_11;
    bool inside_3;
    float3 farNormal_0;
    bool farFlat_0;
    float thickness_5;
};

EmitterGlassWalk_0 EmitterGlassWalkStart_0()
{
    EmitterGlassWalk_0 walk_1;
    walk_1.first_11 = true;
    walk_1.inside_3 = false;
    walk_1.farNormal_0 = (float3)0.0f;
    walk_1.farFlat_0 = false;
    walk_1.thickness_5 = 0.0f;
    return walk_1;
}

BvhHit_0 BvhTraceGlass_0(float3 origin_16, float3 direction_31, float tmax_8)
{
    BvhHit_0 _S1590 = BvhTraceInstances_3(origin_16, direction_31, tmax_8, false, 4U);
    return _S1590;
}

float3 GlassNormalAt_0(BvhHit_0 glass_4, uint frameIndex_14, out bool flat_1, out float radius_6)
{
    float3 _S1591 = float3(1.0f - glass_4.barycentrics_0.x - glass_4.barycentrics_0.y, glass_4.barycentrics_0);
    float3 _S1592 = (float3)0.0f;
    float3  normals_2[int(3)];
    float3  positions_3[int(3)];
    uint cornerIt_7 = 0U;
    float3 vertexNormal_3 = _S1592;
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
        float3 vertexNormal_4 = vertexNormal_3 + corner_6.normal_1 * _S1591[cornerIt_7];
        cornerIt_7 = cornerIt_7 + 1U;
        vertexNormal_3 = vertexNormal_4;
    }
    bool _S1593 = GlassFlat_0(normals_2, positions_3, radius_6);
    bool _S1594;
    if(_S1593)
    {
        _S1594 = true;
    }
    else
    {
        _S1594 = (glass_4.normalInstance_0) == 4294967295U;
    }
    flat_1 = _S1594;
    if(_S1594)
    {
        radius_6 = 1.00000001504746622e+30f;
    }
    else
    {
        radius_6 = radius_6 * GlassPlacedScale_0(glass_4, frameIndex_14);
    }
    return GlassPlacedNormal_0(vertexNormal_3, glass_4, frameIndex_14);
}

bool EmitterGlassWalkStep_0(inout EmitterGlassWalk_0 walk_2, BvhHit_0 hit_12, float step_3, uint frameIndex_15)
{
    walk_2.thickness_5 = walk_2.thickness_5 + step_3;
    if(!TransmissionSolid_0(gSetMaterial_gMaterialData_0[(hit_12.flags_3) >> 8U].transmission_0.y))
    {
        return false;
    }
    bool flat_2;
    float radius_7;
    float3 normal_54 = GlassNormalAt_0(hit_12, frameIndex_15, flat_2, radius_7);
    if(hit_12.frontFace_0)
    {
        if(walk_2.inside_3)
        {
            return true;
        }
        walk_2.inside_3 = true;
        walk_2.farNormal_0 = normal_54;
        walk_2.farFlat_0 = flat_2;
        walk_2.thickness_5 = 0.0f;
    }
    else
    {
        bool slab_1;
        if(walk_2.inside_3)
        {
            if((dot(walk_2.farNormal_0, normal_54)) >= 0.99939084053039551f)
            {
                if(flat_2)
                {
                    slab_1 = true;
                }
                else
                {
                    slab_1 = (walk_2.thickness_5) <= (0.25f * radius_7);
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
                    slab_1 = walk_2.farFlat_0;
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
            walk_2.inside_3 = false;
        }
        else
        {
            if(walk_2.first_11)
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
    walk_2.first_11 = false;
    return false;
}

bool EmitterGatheredByGlass_0(float3 origin_17, float3 direction_32, float tmax_9)
{
    if(!EmitterCausticsTraced_0())
    {
        return false;
    }
    uint _S1595 = gPushConstants_0.frameIndex_0;
    EmitterGlassWalk_0 walk_3 = EmitterGlassWalkStart_0();
    uint surfaceIt_0 = 0U;
    float3 from_7 = origin_17;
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
        BvhHit_0 hit_13 = BvhTraceGlass_0(from_7, direction_32, left_5);
        if(!BvhHitSomething_0(hit_13))
        {
            break;
        }
        float step_4 = hit_13.t_0 + GlassRounding_0(from_7 + direction_32 * hit_13.t_0, from_7);
        bool _S1596 = EmitterGlassWalkStep_0(walk_3, hit_13, step_4, _S1595);
        if(_S1596)
        {
            return true;
        }
        float3 from_8 = from_7 + direction_32 * step_4;
        float left_6 = left_5 - step_4;
        if(left_6 <= 0.0f)
        {
            break;
        }
        surfaceIt_0 = surfaceIt_0 + 1U;
        from_7 = from_8;
        left_5 = left_6;
    }
    return false;
}

float3 EmitterShade_0(EmitterReservoir_0 reservoir_2, float3 position_65, float3 normal_55, float bias_4, float nearest2_3, bool moving_5, bool trace_1, bool glass_5, out bool visible_3, out bool throughGlass_0)
{
    visible_3 = false;
    throughGlass_0 = false;
    if((reservoir_2.triangle_0) == 4294967295U)
    {
        return (float3)0.0f;
    }
    EmitterPoint_0 point_11 = EmitterPointAt_0(reservoir_2.triangle_0, reservoir_2.barycentrics_3);
    float3 toPoint_2;
    float distance_10;
    float geometry_6 = EmitterGeometry_0(position_65, normal_55, point_11, nearest2_3, toPoint_2, distance_10);
    if(geometry_6 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 origin_18 = position_65 + normal_55 * bias_4;
    float3 direction_33 = point_11.position_61 - origin_18;
    float span_0 = sqrt(dot(direction_33, direction_33));
    bool _S1597;
    if(trace_1)
    {
        float _S1598 = ShadowOccluder_0(origin_18, direction_33 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, moving_5);
        _S1597 = _S1598 >= 0.0f;
    }
    else
    {
        _S1597 = false;
    }
    if(_S1597)
    {
        return (float3)0.0f;
    }
    if(trace_1)
    {
        _S1597 = glass_5;
    }
    else
    {
        _S1597 = false;
    }
    if(_S1597)
    {
        bool _S1599 = EmitterGatheredByGlass_0(origin_18, direction_33 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f);
        _S1597 = _S1599;
    }
    else
    {
        _S1597 = false;
    }
    throughGlass_0 = _S1597;
    visible_3 = true;
    return point_11.emission_5 * geometry_6 * reservoir_2.weight_7;
}

float3 TracedEmitterHidden_0(float3 position_66, float3 normal_56, float3 geometryNormal_17, float push_1, float nearest2_4, float3 kept_17, bool found_4)
{
    float3 light_38 = EmitterCausticCellLight_0(position_66, geometryNormal_17, false, int(1));
    EmitterRandom_0 random_9 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(40503U, 31161U), gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0);
    EmitterReservoir_0 reservoir_3 = EmitterCandidates_0(position_66, normal_56, 2U, nearest2_4, random_9);
    if((reservoir_3.triangle_0) == 4294967295U)
    {
        float3 _S1600;
        if(found_4)
        {
            _S1600 = kept_17;
        }
        else
        {
            _S1600 = (float3)0.0f;
        }
        return light_38 + _S1600;
    }
    float3 origin_19 = position_66 + normal_56 * push_1;
    EmitterPoint_0 _S1601 = EmitterPointAt_0(reservoir_3.triangle_0, reservoir_3.barycentrics_3);
    float3 direction_34 = _S1601.position_61 - origin_19;
    float span_1 = sqrt(dot(direction_34, direction_34));
    bool _S1602 = EmitterGatheredByGlass_0(origin_19, direction_34 / max(span_1, 1.00000000317107685e-30f), span_1 * 0.99900001287460327f);
    if(_S1602)
    {
        return light_38;
    }
    if(found_4)
    {
        return light_38 + kept_17;
    }
    bool visible_4;
    bool throughGlass_1;
    float3 _S1603 = EmitterShade_0(reservoir_3, position_66, normal_56, push_1, nearest2_4, true, true, false, visible_4, throughGlass_1);
    return light_38 + _S1603 / 3.1415927410125732f;
}

bool PathSamples_0()
{
    return !Skipped_0(512U);
}

float3 TracedHitRadiance_0(float3 direction_35, BvhHit_0 hit_14, float3 position_67, float coneWidth_1, out TracedIndirectRequest_0 indirect_0)
{
    float3 radiance_7;
    indirect_0 = TracedIndirectNone_0();
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    uint _S1604 = (hit_14.flags_3) >> 8U;
    VertexP3fN3fTa4fT014fC4f_0 _S1605 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_14.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1606 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_14.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1607 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_14.firstIndex_0 + 2U));
    float _S1608 = hit_14.barycentrics_0.x;
    float _S1609 = hit_14.barycentrics_0.y;
    float _S1610 = 1.0f - _S1608 - _S1609;
    float3 weights_11 = float3(_S1610, _S1608, _S1609);
    float4  texCoords_3[int(3)] = { _S1605.texCoord01_0, _S1606.texCoord01_0, _S1607.texCoord01_0 };
    float3  positions_4[int(3)];
    positions_4[int(0)] = _S1605.position_0;
    positions_4[int(1)] = _S1606.position_0;
    positions_4[int(2)] = _S1607.position_0;
    uint lightIt_3;
    float3 normal_57;
    if((hit_14.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_8 = gSetModelInstances_gModelInstances_0[frameIndex_16].Load(hit_14.modelInstance_0);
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
        float3 interpolated_1 = _S1605.normal_1 * _S1610 + _S1606.normal_1 * _S1608 + _S1607.normal_1 * _S1609;
        if((dot(interpolated_1, interpolated_1)) > 9.99999993922529029e-09f)
        {
            float3 placed_1 = normalize(mul(instance_8.inverseTransposeModelTransform_0, float4(interpolated_1, 0.0f)).xyz);
            if((dot(placed_1, hit_14.normal_2)) < 0.0f)
            {
                normal_57 = - placed_1;
            }
            else
            {
                normal_57 = placed_1;
            }
        }
        else
        {
            normal_57 = hit_14.normal_2;
        }
    }
    else
    {
        normal_57 = hit_14.normal_2;
    }
    float worldArea_3 = length(cross(positions_4[int(1)] - positions_4[int(0)], positions_4[int(2)] - positions_4[int(0)])) * 0.5f;
    float4 color_15 = (_S1605.color_1 * _S1610 + _S1606.color_1 * _S1608 + _S1607.color_1 * _S1609) * gSetMaterial_gMaterialData_0[_S1604].color_0;
    uint _S1611 = gSetMaterial_gMaterialData_0[_S1604].flags_0;
    float4 color_16;
    if(((gSetMaterial_gMaterialData_0[_S1604].flags_0) & 1U) != 0U)
    {
        float4 _S1612 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1604].baseColorView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        color_16 = color_15 * _S1612;
    }
    else
    {
        color_16 = color_15;
    }
    float3 emission_6 = gSetMaterial_gMaterialData_0[_S1604].emissive_0.xyz;
    bool _S1613;
    if(any(emission_6 > 0.0f))
    {
        _S1613 = (_S1611 & 8U) != 0U;
    }
    else
    {
        _S1613 = false;
    }
    float3 emission_7;
    if(_S1613)
    {
        float4 _S1614 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1604].emissiveView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
        emission_7 = emission_6 * EmissiveTexel_0(_S1614.xyz);
    }
    else
    {
        emission_7 = emission_6;
    }
    if((_S1611 & 64U) != 0U)
    {
        return color_16.xyz;
    }
    Surface_0 surface_16;
    surface_16.occlusion_1 = 1.0f;
    surface_16.normal_27 = normal_57;
    surface_16.geometryNormal_7 = hit_14.normal_2;
    surface_16.clearcoat_1 = 0.0f;
    surface_16.clearcoatRoughness_0 = 0.0f;
    surface_16.clearcoatNormal_0 = normal_57;
    float3 _S1615 = (float3)0.0f;
    surface_16.sheenColor_0 = _S1615;
    surface_16.sheenRoughness_0 = 0.0f;
    surface_16.transmitted_0 = _S1615;
    surface_16.anisotropy_2 = 0.0f;
    surface_16.anisotropyT_0 = _S1615;
    surface_16.anisotropyB_0 = _S1615;
    surface_16.iridescence_1 = 0.0f;
    surface_16.iridescenceFresnel_0 = _S1615;
    surface_16.diffuseTransmission_1 = 0.0f;
    surface_16.diffuseTransmissionColor_0 = _S1615;
    surface_16.retroreflection_1 = 0.0f;
    surface_16.sea_3 = 0.0f;
    surface_16.seaUp_0 = float3(0.0f, 1.0f, 0.0f);
    surface_16.seaPlace_0 = (float2)0.0f;
    surface_16.seaWide_0 = 0.0f;
    surface_16.seaFoam_0 = 0.0f;
    float4 _S1616 = gSetMaterial_gMaterialData_0[_S1604].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[_S1604].specularColor_0.xyz, 1.0f);
    float side_1;
    float reach_6;
    if((_S1611 & 512U) != 0U)
    {
        surface_16.f0_4 = specularColor_2.xyz;
        surface_16.f90_3 = 1.0f;
        surface_16.diffuseColor_0 = color_16.xyz;
        surface_16.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[_S1604].roughness_0);
    }
    else
    {
        float metallic_6 = gSetMaterial_gMaterialData_0[_S1604].metallic_0;
        float roughness_24 = gSetMaterial_gMaterialData_0[_S1604].roughness_0;
        if((_S1611 & 32U) != 0U)
        {
            float4 _S1617 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1604].metallicRoughnessView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);
            float2 sample_8 = _S1617.xy;
            float roughness_25 = roughness_24 * sample_8.x;
            side_1 = metallic_6 * sample_8.y;
            reach_6 = roughness_25;
        }
        else
        {
            side_1 = metallic_6;
            reach_6 = roughness_24;
        }
        float3 _S1618 = color_16.xyz;
        float3 _S1619 = (float3)side_1;
        surface_16.f0_4 = lerp(DielectricFresnel0_0(_S1616.w, SurroundingIor_0(position_67), specularColor_2.xyz, gSetMaterial_gMaterialData_0[_S1604].specular_0), _S1618, _S1619);
        surface_16.f90_3 = lerp(gSetMaterial_gMaterialData_0[_S1604].specular_0, 1.0f, side_1);
        surface_16.diffuseColor_0 = lerp(_S1618, _S1615, _S1619);
        surface_16.roughness_11 = reach_6;
    }
    float3 view_44 = - direction_35;
    float3 specularShare_0 = EnvironmentBrdf_0(surface_16.f0_4, surface_16.f90_3, surface_16.roughness_11, max(dot(normal_57, view_44), 9.9999997473787516e-05f));
    SurfaceUnderSpecular_0(surface_16, specularShare_0);
    gTracedHitEmission_0 = emission_7;
    gTracedHitPoint_0 = position_67;
    if(any(emission_7 > 0.0f))
    {
        _S1613 = EmittersLight_0();
    }
    else
    {
        _S1613 = false;
    }
    gTracedHitEmitter_0 = _S1613;
    bool cells_4;
    uint2 _S1620 = TracedLightRange_0(position_67, cells_4);
    bool _S1621 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    float _S1622 = max(1.5f * coneWidth_1, 9.9999997473787516e-05f * hit_14.t_0);
    lightIt_3 = 0U;
    float3 radiance_8 = emission_7;
    for(;;)
    {
        if(lightIt_3 < (_S1620.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_12;
        if(cells_4)
        {
            lightIndex_12 = gSetModelInstances_gGiLightIndices_0[frameIndex_16].Load(_S1620.x + lightIt_3);
        }
        else
        {
            lightIndex_12 = lightIt_3;
        }
        LightData_0 light_39 = gSetModelInstances_gLights_0.Load(lightIndex_12);
        float3 toMirror_2;
        float3 mirrored_2 = LightMirror_1(lightIndex_12, light_39, position_67, hit_14.normal_2, toMirror_2);
        float mirrorNDotL_0 = dot(normal_57, toMirror_2);
        if(any(mirrored_2 > 0.0f))
        {
            _S1613 = mirrorNDotL_0 > 0.0f;
        }
        else
        {
            _S1613 = false;
        }
        if(_S1613)
        {
            radiance_7 = radiance_8 + BaseLobe_0(surface_16, view_44, toMirror_2, mirrorNDotL_0) * mirrorNDotL_0 * light_39.intensity_0.xyz * mirrored_2;
        }
        else
        {
            radiance_7 = radiance_8;
        }
        float3 toLight_20;
        float falloff_2 = LightFalloff_0(light_39, position_67, toLight_20);
        float nDotL_6 = dot(normal_57, toLight_20);
        bool _S1623;
        if(falloff_2 <= 0.0f)
        {
            _S1623 = true;
        }
        else
        {
            _S1623 = nDotL_6 <= 0.0f;
        }
        if(_S1623)
        {
            radiance_8 = radiance_7;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float3 _S1624 = (float3)1.0f;
        float3 through_9;
        if((LightWaterHeld_0(lightIndex_12, light_39, position_67)) < 1.0f)
        {
            if((dot(hit_14.normal_2, toLight_20)) >= 0.0f)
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
                reach_6 = distance(light_39.positionRange_0.xyz, position_67) - _S1622;
            }
            float _S1625 = ShadowOccluder_0(position_67 + hit_14.normal_2 * side_1 * _S1622, toLight_20, reach_6, true);
            if(_S1625 >= 0.0f)
            {
                through_9 = _S1615;
            }
            else
            {
                through_9 = _S1624;
            }
            ShadowMapPlace_0 place_18;
            bool _S1626;
            if(any(through_9 > 0.0f))
            {
                _S1626 = _S1621;
            }
            else
            {
                _S1626 = false;
            }
            bool _S1627;
            if(_S1626)
            {
                uint _S1628 = PlaceInShadowMap_0(lightIndex_12, light_39, position_67, hit_14.normal_2, toLight_20, place_18);
                _S1627 = _S1628 == 0U;
            }
            else
            {
                _S1627 = false;
            }
            float3 through_10;
            if(_S1627)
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
            through_9 = _S1624;
        }
        float3 through_11 = LightWater_1(lightIndex_12, light_39, position_67, hit_14.normal_2, toLight_20, through_9);
        if(all(through_11 <= 0.0f))
        {
            radiance_8 = radiance_7;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        float nDotL_7 = dot(normal_57, toLight_20);
        if(nDotL_7 <= 0.0f)
        {
            radiance_8 = radiance_7;
            lightIt_3 = lightIt_3 + 1U;
            continue;
        }
        radiance_8 = radiance_7 + BaseLobe_0(surface_16, view_44, toLight_20, nDotL_7) * nDotL_7 * light_39.intensity_0.xyz * falloff_2 * through_11;
        lightIt_3 = lightIt_3 + 1U;
    }
    if(EmittersLight_0())
    {
        if(any((surface_16.diffuseColor_0) > 0.0f))
        {
            bool hidden_4;
            float3 seen_10 = TracedEmitterSeen_0(position_67, normal_57, hidden_4);
            if((seen_10.x) < 0.0f)
            {
                bool kept_18;
                float3 seen_11 = TracedEmitterKept_0(position_67, normal_57, hit_14.normal_2, kept_18);
                if(hidden_4)
                {
                    _S1613 = EmitterCausticsTraced_0();
                }
                else
                {
                    _S1613 = false;
                }
                if(_S1613)
                {
                    float _S1629 = max(coneWidth_1, _S1622);
                    float3 _S1630 = TracedEmitterHidden_0(position_67, normal_57, hit_14.normal_2, _S1622, _S1629 * _S1629, seen_11, kept_18);
                    radiance_7 = _S1630;
                }
                else
                {
                    radiance_7 = seen_11;
                }
            }
            else
            {
                radiance_7 = seen_10;
            }
            radiance_8 = radiance_8 + surface_16.diffuseColor_0 * radiance_7;
        }
        if(!PathSamples_0())
        {
            _S1613 = (Luminance_0(specularShare_0)) >= 0.10000000149011612f;
        }
        else
        {
            _S1613 = false;
        }
        if(_S1613)
        {
            EmitterRandom_0 random_10 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(9541U, 62609U), gSetModelInstances_gEmitterData_0[frameIndex_16].Load(int(0)).frame_0);
            float _S1631 = max(coneWidth_1, _S1622);
            float _S1632 = _S1631 * _S1631;
            EmitterReservoir_0 reservoir_4 = EmitterCandidates_0(position_67, normal_57, 2U, _S1632, random_10);
            bool visible_5;
            bool throughGlass_2;
            float3 irradiance_2 = EmitterShade_0(reservoir_4, position_67, normal_57, _S1622, _S1632, true, true, false, visible_5, throughGlass_2);
            if(visible_5)
            {
                Surface_0 specular_6 = surface_16;
                specular_6.diffuseColor_0 = _S1615;
                EmitterPoint_0 _S1633 = EmitterPointAt_0(reservoir_4.triangle_0, reservoir_4.barycentrics_3);
                float3 toPoint_3 = normalize(_S1633.position_61 - position_67);
                radiance_8 = radiance_8 + BaseLobe_0(specular_6, view_44, toPoint_3, max(dot(normal_57, toPoint_3), 9.9999997473787516e-05f)) * irradiance_2;
            }
        }
    }
    indirect_0.wanted_0 = true;
    indirect_0.position_43 = position_67;
    indirect_0.normal_33 = normal_57;
    indirect_0.direction_25 = direction_35;
    indirect_0.roughness_20 = surface_16.roughness_11;
    indirect_0.nearNormal_0 = hit_14.normal_2;
    indirect_0.nearBias_0 = _S1622;
    indirect_0.width_4 = coneWidth_1;
    indirect_0.diffuse_1 = surface_16.diffuseColor_0;
    indirect_0.specular_2 = specularShare_0;
    return radiance_8;
}

float3 TracedShade_0(BvhHit_0 hit_15, float3 origin_20, float3 direction_36, TracedCone_0 cone_4, float roughness_26, bool fromGlass_0, out float t_7, out bool valid_2, out bool moving_6, out TracedIndirectRequest_0 indirect_1)
{
    indirect_1 = TracedIndirectNone_0();
    valid_2 = true;
    moving_6 = false;
    if(hit_15.capped_0)
    {
        t_7 = 60000.0f;
        valid_2 = false;
        return (float3)0.0f;
    }
    if(!BvhHitSomething_0(hit_15))
    {
        t_7 = 60000.0f;
        float3 water_2;
        bool _S1634 = EnvironmentUnderWater_0(int(0), origin_20, direction_36, water_2);
        if(_S1634)
        {
            return water_2;
        }
        float3 fogLight_4;
        float3 fogTransmittance_3;
        FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), direction_36, origin_20, roughness_26, fogLight_4, fogTransmittance_3);
        return EnvironmentRadiance_1(int(0), direction_36, roughness_26) * fogTransmittance_3 + fogLight_4;
    }
    t_7 = hit_15.t_0;
    moving_6 = hit_15.moves_0;
    bool _S1635;
    if(!fromGlass_0)
    {
        _S1635 = !hit_15.frontFace_0;
    }
    else
    {
        _S1635 = false;
    }
    if(_S1635)
    {
        _S1635 = ((hit_15.flags_3) & 1U) == 0U;
    }
    else
    {
        _S1635 = false;
    }
    if(_S1635)
    {
        valid_2 = false;
        return (float3)0.0f;
    }
    float3 _S1636 = TracedHitRadiance_0(direction_36, hit_15, origin_20 + direction_36 * hit_15.t_0, cone_4.width_3 + cone_4.spread_13 * hit_15.t_0, indirect_1);
    return _S1636;
}

bool GiNearAccumulated_0(GiData_0 gi_20)
{
    return ((gi_20.nearGather_0) & 9U) == 1U;
}

struct GiNearSurface_0
{
    float distance_11;
    float3 normal_58;
    float frames_0;
    float mark_0;
};

GiNearSurface_0 GiNearSurfaceUnpack_0(float2 packed_1)
{
    uint bits_3 = asuint(packed_1.y);
    uint code_0 = bits_3 & 131071U;
    GiNearSurface_0 surface_17;
    surface_17.distance_11 = packed_1.x;
    surface_17.normal_58 = GiFromOctahedral_0(float2(float((bits_3 >> 17U) & 63U), float((bits_3 >> 23U) & 63U)) / 63.0f * 2.0f - 1.0f);
    float _S1637;
    if(code_0 < 32768U)
    {
        _S1637 = float(code_0) / 128.0f;
    }
    else
    {
        _S1637 = float(code_0 - 32768U) + 256.0f;
    }
    surface_17.frames_0 = _S1637;
    if((bits_3 & 2147483648U) != 0U)
    {
        _S1637 = 1.0f;
    }
    else
    {
        _S1637 = 0.0f;
    }
    surface_17.mark_0 = _S1637;
    return surface_17;
}

GiNearSurface_0 GiNearSurfaceLoad_0(Texture2D<float4 > surfaces_0, int2 pixel_12)
{
    return GiNearSurfaceUnpack_0(surfaces_0.Load(int3(pixel_12, int(0))).xy);
}

float GiHeld_0(float3 position_68)
{
    uint _S1638 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_5 = 0U;
    float unheld_2 = 1.0f;
    for(;;)
    {
        bool _S1639;
        if(clipIt_5 < _S1638)
        {
            _S1639 = unheld_2 > 0.0f;
        }
        else
        {
            _S1639 = false;
        }
        if(_S1639)
        {
        }
        else
        {
            break;
        }
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_5), position_68);
        clipIt_5 = clipIt_5 + 1U;
        unheld_2 = unheld_3;
    }
    return 1.0f - unheld_2;
}

bool TracedIndirectSeen_0(float3 position_69, float3 normal_59, out float3 light_40)
{
    light_40 = (float3)0.0f;
    StructuredBuffer<ViewData_0 > _S1640 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1641 = gShadingViewId_0;
    GiData_0 gi_21 = GiClip_0(0U);
    bool _S1642;
    if((gi_21.enabled_1) == 0U)
    {
        _S1642 = true;
    }
    else
    {
        _S1642 = !GiNearAccumulated_0(gi_21);
    }
    if(_S1642)
    {
        _S1642 = true;
    }
    else
    {
        _S1642 = (gi_21.nearShow_0) != 0U;
    }
    if(_S1642)
    {
        return false;
    }
    float4 clip_23 = mul(_S1640[_S1641].viewProjection_1, float4(position_69, 1.0f));
    float _S1643 = clip_23.w;
    if(_S1643 <= 0.0f)
    {
        return false;
    }
    float2 _S1644 = _S1640[_S1641].viewport_0.zw;
    float2 _S1645 = _S1640[_S1641].viewport_0.xy;
    float2 at_34 = (clip_23.xy / _S1643 * 0.5f + 0.5f) * _S1644 + _S1645;
    if(any(at_34 < _S1645))
    {
        _S1642 = true;
    }
    else
    {
        _S1642 = any(at_34 >= (_S1645 + _S1644));
    }
    if(_S1642)
    {
        return false;
    }
    int2 _S1646 = int2(at_34);
    uint current_1 = (gi_21.nearFrame_0) & 1U;
    GiNearSurface_0 surface_18 = GiNearSurfaceLoad_0(gSetGlobalTextures_gTextures_0[36U + current_1], _S1646);
    float expected_2 = distance(_S1640[_S1641].eyePosition_0.xyz, position_69);
    if((surface_18.distance_11) < 0.0f)
    {
        _S1642 = true;
    }
    else
    {
        _S1642 = (abs(surface_18.distance_11 - expected_2)) > (0.0099999997764825821f * expected_2);
    }
    if(_S1642)
    {
        _S1642 = true;
    }
    else
    {
        _S1642 = (dot(surface_18.normal_58, normal_59)) < 0.89999997615814209f;
    }
    if(_S1642)
    {
        return false;
    }
    float4 near_0 = gSetGlobalTextures_gTextures_0[38U + current_1].Load(int3(_S1646, int(0)));
    float _S1647 = near_0.w;
    if(!(_S1647 >= 0.10000000149011612f))
    {
        return false;
    }
    light_40 = lerp(EnvironmentIrradiance_0(int(0), normal_59, position_69.y), near_0.xyz / _S1647, (float3)GiHeld_0(position_69));
    return true;
}

float EnvironmentSeenWhole_0(float3 indirect_2, float3 irradiance_3)
{
    float3 _S1648 = (float3)9.99999997475242708e-07f;
    float3 stops_0 = abs(log2(max(indirect_2, _S1648) / max(irradiance_3, _S1648)));
    return 1.0f - smoothstep(0.0f, 0.5f, max(stops_0.x, max(stops_0.y, stops_0.z)));
}

float ReflectionIndirectShare_0(float roughness_27, float whole_0)
{
    return smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_27) * (1.0f - whole_0);
}

float3 GiVoxelCoordinate_0(GiData_0 gi_22, float3 position_70, uint level_14)
{
    return (position_70 - gi_22.volumeOrigin_0.xyz) / (gi_22.volumeOrigin_0.w * float(1U << level_14));
}

GiSample_0 GiSampleVoxel_0(GiClipView_0 gi_23, int3 at_35)
{
    int4 texel_5 = int4(at_35.x + int(gi_23.volumeImageX_1), at_35.y, at_35.z + int(gi_23.volumeImage_1.w), int(0));
    float4 last_4 = gSetGlobalTextures_gGiVolumes_0[int(4)].Load(texel_5);
    GiSample_0 result_19;
    float _S1649 = last_4.w;
    bool _S1650 = _S1649 > 1.00000001168609742e-07f;
    result_19.valid_1 = _S1650;
    float scale_7;
    if(_S1650)
    {
        scale_7 = 1.0f / _S1649;
    }
    else
    {
        scale_7 = 0.0f;
    }
    result_19.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].Load(texel_5) * scale_7;
    result_19.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].Load(texel_5) * scale_7;
    result_19.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].Load(texel_5) * scale_7;
    result_19.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].Load(texel_5) * scale_7;
    float3 _S1651 = last_4.xyz * scale_7;
    if(result_19.valid_1)
    {
        scale_7 = _S1649;
    }
    else
    {
        scale_7 = 0.0f;
    }
    result_19.last_2 = float4(_S1651, scale_7);
    result_19.inside_0 = true;
    result_19.held_0 = 1.0f;
    return result_19;
}

float GiNearVoxelSize_0(float3 position_71)
{
    uint _S1652 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_6 = 0U;
    float remaining_4 = 1.0f;
    float size_13 = 0.0f;
    for(;;)
    {
        bool _S1653;
        if(clipIt_6 < _S1652)
        {
            _S1653 = remaining_4 > 0.0f;
        }
        else
        {
            _S1653 = false;
        }
        if(_S1653)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_24 = GiClipViewAt_0(clipIt_6);
        float weight_8 = GiClipWeight_0(clip_24, position_71);
        if(weight_8 <= 0.0f)
        {
            clipIt_6 = clipIt_6 + 1U;
            continue;
        }
        float share_16 = remaining_4 * weight_8;
        float size_14 = size_13 + share_16 * clip_24.volumeOrigin_1.w;
        remaining_4 = remaining_4 - share_16;
        size_13 = size_14;
        clipIt_6 = clipIt_6 + 1U;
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

bool GiHitSample_0(GiData_0 walk_4, float3 position_72, float3 normal_60, float3 from_9, out GiSample_0 sample_9)
{
    float4 _S1654 = (float4)0.0f;
    sample_9.r_6 = _S1654;
    sample_9.g_1 = _S1654;
    sample_9.b_2 = _S1654;
    sample_9.z_0 = _S1654;
    sample_9.last_2 = _S1654;
    sample_9.valid_1 = false;
    sample_9.inside_0 = false;
    sample_9.held_0 = 0.0f;
    uint index_9;
    float4 radiance_9;
    GiVoxel_0 voxel_15;
    uint clipIndex_2;
    bool _S1655 = GiHitVoxelFrom_0(walk_4.clip_0, walk_4.clipCount_0, position_72, normal_60, from_9, index_9, radiance_9, voxel_15, clipIndex_2);
    if(!_S1655)
    {
        return false;
    }
    GiVoxel_0 kept_19 = gSetModelInstances_gGiStaticVoxels_0[index_9];
    bool _S1656;
    if((gSetModelInstances_gGiStaticVoxels_0[index_9].albedo_0) != (voxel_15.albedo_0))
    {
        _S1656 = true;
    }
    else
    {
        _S1656 = (kept_19.normal_0) != (voxel_15.normal_0);
    }
    if(_S1656)
    {
        return false;
    }
    GiClipView_0 clip_25 = GiClipViewAt_0(clipIndex_2);
    uint3 size_15 = clip_25.volumeSize_1.xyz;
    uint local_7 = index_9 - clip_25.voxelFirst_1;
    uint _S1657 = size_15.x;
    uint _S1658 = local_7 % _S1657;
    int _S1659 = int(_S1658);
    uint _S1660 = local_7 / _S1657;
    uint _S1661 = size_15.y;
    uint _S1662 = _S1660 % _S1661;
    int _S1663 = int(_S1662);
    uint _S1664 = local_7 / (_S1657 * _S1661);
    sample_9 = GiSampleVoxel_0(clip_25, int3(_S1659, _S1663, int(_S1664)));
    return sample_9.valid_1;
}

void GiSidesClips_0(float3 position_73, float3 normal_61, out uint  clips_0[int(2)])
{
    clips_0[int(0)] = 4294967295U;
    clips_0[int(1)] = 4294967295U;
    uint _S1665 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_7 = 0U;
    float remaining_5 = 1.0f;
    uint found_5 = 0U;
    for(;;)
    {
        bool _S1666;
        if(clipIt_7 < _S1665)
        {
            _S1666 = remaining_5 > 0.0f;
        }
        else
        {
            _S1666 = false;
        }
        bool _S1667;
        if(_S1666)
        {
            _S1667 = found_5 < 2U;
        }
        else
        {
            _S1667 = false;
        }
        if(_S1667)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_26 = GiClipViewAt_0(clipIt_7);
        float weight_9 = GiClipWeight_0(clip_26, position_73);
        if(weight_9 <= 0.0f)
        {
            clipIt_7 = clipIt_7 + 1U;
            continue;
        }
        float3 _S1668 = float3(clip_26.volumeSize_1.xyz);
        float _S1669 = clip_26.volumeOrigin_1.w;
        float3 _S1670 = (position_73 + normal_61 * (0.5f * _S1669) - clip_26.volumeOrigin_1.xyz) / _S1669;
        float3 coordinate_9 = _S1670;
        coordinate_9[int(0)] = clamp(_S1670.x, 0.5f, _S1668.x - 0.5f) + float(clip_26.volumeImageX_1);
        coordinate_9[int(2)] = clamp(coordinate_9.z, 0.5f, _S1668.z - 0.5f) + float(clip_26.volumeImage_1.w);
        float4 last_5 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], coordinate_9 / float3(clip_26.volumeImage_1.xyz), 0.0f);
        float _S1671 = last_5.w;
        float settled_0;
        if(_S1671 > 1.00000001168609742e-07f)
        {
            settled_0 = 1.0f - GiYoung_0(last_5.z / _S1671);
        }
        else
        {
            settled_0 = 1.0f;
        }
        if(settled_0 <= 0.0f)
        {
            clipIt_7 = clipIt_7 + 1U;
            continue;
        }
        uint _S1672 = found_5 + 1U;
        clips_0[found_5] = clipIt_7;
        remaining_5 = remaining_5 - remaining_5 * weight_9 * settled_0;
        found_5 = _S1672;
        clipIt_7 = clipIt_7 + 1U;
    }
    return;
}

bool GiMarkedApart_0(float4 texel_6)
{
    float _S1673 = texel_6.w;
    float marks_1;
    if(_S1673 > 0.0f)
    {
        marks_1 = texel_6.z / _S1673;
    }
    else
    {
        marks_1 = 0.0f;
    }
    return (fmod(marks_1, 128.0f)) > 32.0f;
}

uint GiSidesPlain_0(GiClipView_0 clip_27)
{
    return (536870912U | (((clip_27.level_1) & 3U) << 27U)) | 16384U;
}

uint GiSidesHeader_0(GiClipView_0 clip_28, int3 base_5)
{
    uint3 parity_1 = uint3(base_5) & 1U;
    return ((536870912U | (((clip_28.level_1) & 3U) << 27U)) | ((((parity_1.x) | ((parity_1.y) << 1U)) | ((parity_1.z) << 2U)) << 8U)) | 255U;
}

bool GiAheadPlaneKnown_0(uint word_3)
{
    return (word_3 >> int(16)) != 0U;
}

float GiAheadPlane_0(uint word_4)
{
    return float((word_4 >> int(16)) - 1U) / 65534.0f * 4.0f - 3.0f;
}

bool GiClipSees_0(GiClipView_0 gi_24, float3 position_74, float3 normal_62, int3 at_36)
{
    uint index_10 = gi_24.voxelFirst_1 + GiVoxelIndex_0(uint3(at_36), gi_24.volumeSize_1.xyz);
    GiVoxel_0 voxel_16 = gSetModelInstances_gGiVoxels_0[index_10];
    float _S1674 = gi_24.volumeOrigin_1.w;
    float3 point_12 = position_74 + normal_62 * (0.10000000149011612f * _S1674);
    uint ahead_1 = gSetModelInstances_gGiAhead_0[index_10];
    float3 _S1675 = GiVoxelApex_0(gi_24, index_10, gSetModelInstances_gGiVoxels_0[index_10], at_36);
    bool _S1676;
    if(((gSetModelInstances_gGiVoxels_0[index_10].albedo_0) >> int(24)) != 0U)
    {
        _S1676 = GiAheadPlaneKnown_0(ahead_1);
    }
    else
    {
        _S1676 = false;
    }
    float3 from_10;
    if(_S1676)
    {
        from_10 = gi_24.volumeOrigin_1.xyz + (float3(at_36) + 0.5f) * _S1674 + GiVoxelNormal_0(voxel_16.normal_0) * ((GiAheadPlane_0(ahead_1) + 0.10000000149011612f) * _S1674);
    }
    else
    {
        from_10 = _S1675;
    }
    bool _S1677 = GiPointSees_0(gi_24, from_10, point_12);
    return _S1677;
}

uint GiSidesMask_0(GiClipView_0 clip_29, float3 position_75, float3 normal_63)
{
    uint3 _S1678 = clip_29.volumeSize_1.xyz;
    float _S1679 = clip_29.volumeOrigin_1.w;
    int3 _S1680 = int3(floor((position_75 + normal_63 * (0.10000000149011612f * _S1679) - clip_29.volumeOrigin_1.xyz) / _S1679));
    bool marked_0 = false;
    uint voxelIt_0 = 0U;
    for(;;)
    {
        bool _S1681;
        if(voxelIt_0 < 27U)
        {
            _S1681 = !marked_0;
        }
        else
        {
            _S1681 = false;
        }
        if(_S1681)
        {
        }
        else
        {
            break;
        }
        int3 at_37 = _S1680 + int3(int(voxelIt_0 % 3U), int(voxelIt_0 / 3U % 3U), int(voxelIt_0 / 9U)) - int(1);
        if(GiInside_0(at_37, _S1678))
        {
            marked_0 = GiMarkedApart_0(gSetGlobalTextures_gGiVolumes_0[int(4)].Load(int4(at_37.x + int(clip_29.volumeImageX_1), at_37.y, at_37.z + int(clip_29.volumeImage_1.w), int(0))));
        }
        else
        {
            marked_0 = false;
        }
        voxelIt_0 = voxelIt_0 + 1U;
    }
    if(!marked_0)
    {
        return GiSidesPlain_0(clip_29);
    }
    int3 _S1682 = int3(floor(GiSidesTap_0(clip_29, position_75, normal_63)));
    uint _S1683 = GiSidesHeader_0(clip_29, _S1682);
    uint cornerIt_8 = 0U;
    uint mask_5 = _S1683;
    for(;;)
    {
        if(cornerIt_8 < 8U)
        {
        }
        else
        {
            break;
        }
        int3 at_38 = _S1682 + int3(int(cornerIt_8 & 1U), int((cornerIt_8 >> int(1)) & 1U), int(cornerIt_8 >> int(2)));
        if(!GiInside_0(at_38, _S1678))
        {
            marked_0 = true;
        }
        else
        {
            bool _S1684 = GiClipSees_0(clip_29, position_75, normal_63, at_38);
            marked_0 = _S1684;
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

GiSeen_0 GiSeenAt_0(float3 position_76, float3 normal_64)
{
    uint  clips_1[int(2)];
    GiSidesClips_0(position_76, normal_64, clips_1);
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
        uint _S1685 = slotIt_2;
        uint _S1686 = slotIt_2;
        uint _S1687;
        if((clips_1[_S1686]) != 4294967295U)
        {
            uint _S1688 = GiSidesMask_0(GiClipViewAt_0(clips_1[_S1686]), position_76, normal_64);
            _S1687 = _S1688;
        }
        else
        {
            _S1687 = 0U;
        }
        seen_12.masks_0[_S1685] = _S1687;
        slotIt_2 = slotIt_2 + 1U;
    }
    return seen_12;
}

uint GiFlagIndex_0(GiData_0 gi_25, uint block_0)
{
    return gi_25.flagFirst_0 + block_0 * 3U;
}

bool GiMovingSurface_0(float3 position_77, float3 normal_65)
{
    uint _S1689 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_8 = 0U;
    for(;;)
    {
        if(clipIt_8 < _S1689)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_26 = GiClip_0(clipIt_8);
        if((gi_26.moving_0) == 0U)
        {
            return false;
        }
        uint3 size_16 = GiLevelSize_0(gi_26, 0U);
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_26, position_77, 0U))), size_16))
        {
            clipIt_8 = clipIt_8 + 1U;
            continue;
        }
        uint3 _S1690 = GiLevelSize_0(gi_26, 2U);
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
            int3 _S1691 = int3(floor(GiVoxelCoordinate_0(gi_26, position_77 + normal_65 * (0.5f * float(stepIt_0) * gi_26.volumeOrigin_0.w), 0U)));
            bool _S1692;
            if(!GiInside_0(_S1691, size_16))
            {
                _S1692 = true;
            }
            else
            {
                _S1692 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_26, GiVoxelIndex_0(uint3(_S1691) >> 2U, _S1690)) + 1U] != (gi_26.frameStamp_0);
            }
            if(_S1692)
            {
                stepIt_0 = stepIt_0 + int(1);
                continue;
            }
            uint index_11 = gi_26.voxelFirst_0 + GiVoxelIndex_0(uint3(_S1691), size_16);
            GiVoxel_0 held_4 = gSetModelInstances_gGiVoxels_0[index_11];
            GiVoxel_0 kept_20 = gSetModelInstances_gGiStaticVoxels_0[index_11];
            bool _S1693;
            if((gSetModelInstances_gGiVoxels_0[index_11].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_11].albedo_0))
            {
                _S1693 = true;
            }
            else
            {
                _S1693 = (held_4.normal_0) != (kept_20.normal_0);
            }
            if(_S1693)
            {
                return true;
            }
            stepIt_0 = stepIt_0 + int(1);
        }
        return false;
    }
    return false;
}

float3 GiSurfaceBias_0(float3 normal_66, float3 view_45, bool moving_7)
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
    float3 _S1694;
    if(anchored_0)
    {
        _S1694 = normal_66 * 0.5f;
    }
    else
    {
        _S1694 = normal_66 * 0.75f + view_45 * 1.5f;
    }
    return _S1694;
}

float3 GiSurfaceBias_1(float3 position_78, float3 normal_67, float3 view_46, out bool moving_8)
{
    bool _S1695 = GiMovingSurface_0(position_78, normal_67);
    moving_8 = _S1695;
    return GiSurfaceBias_0(normal_67, view_46, _S1695);
}

float GiWorldClipLevel_0(float3 position_79)
{
    uint _S1696 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint last_6 = 0U;
    uint clipIt_9 = 0U;
    float remaining_6 = 1.0f;
    float level_15 = 0.0f;
    for(;;)
    {
        bool _S1697;
        if(clipIt_9 < _S1696)
        {
            _S1697 = remaining_6 > 0.0f;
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
        GiClipView_0 clip_30 = GiClipViewAt_0(clipIt_9);
        float weight_10 = GiClipWeight_0(clip_30, position_79);
        if(weight_10 <= 0.0f)
        {
            uint _S1698 = clipIt_9 + 1U;
            last_6 = clip_30.level_1;
            clipIt_9 = _S1698;
            continue;
        }
        float _S1699 = remaining_6 * weight_10;
        float level_16 = level_15 + _S1699 * float(clip_30.level_1);
        remaining_6 = remaining_6 - _S1699;
        level_15 = level_16;
        uint _S1698 = clipIt_9 + 1U;
        last_6 = clip_30.level_1;
        clipIt_9 = _S1698;
    }
    return level_15 + remaining_6 * float(last_6);
}

uint GiFinestClipHolding_0(float3 position_80, uint clip_31)
{
    uint clipIt_10 = 0U;
    for(;;)
    {
        if(clipIt_10 < clip_31)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 view_47 = GiClipViewAt_0(clipIt_10);
        if(all((abs(position_80 - view_47.fadeCenter_1.xyz)) < (view_47.fadeExtent_1.xyz)))
        {
            return clipIt_10;
        }
        clipIt_10 = clipIt_10 + 1U;
    }
    return clip_31;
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
    uint _S1700 = level_19 + 1U;
    if(_S1700 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {
        return;
    }
    int3 parentPlace_0 = place_21 >> int(1);
    uint _S1701 = GiWorldHash_0(parentPlace_0, _S1700, bucket_6);
    uint _S1702 = GiWorldKey_0(parentPlace_0, _S1700, bucket_6);
    uint _S1703 = gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldCellCount_0;
    uint parent_0 = 4294967295U;
    uint probeIt_1 = 0U;
    for(;;)
    {
        bool _S1704;
        if(probeIt_1 < 16U)
        {
            _S1704 = parent_0 == 4294967295U;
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
        uint index_12 = (_S1701 + probeIt_1) & (_S1703 - 1U);
        uint found_6 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_12, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_12, 0U)] == 0U)
        {
            break;
        }
        if(found_6 == _S1702)
        {
            parent_0 = index_12;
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
        uint _S1705 = 4U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1705)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1705)];
        uint _S1706 = 16U + wordIt_0;
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1706)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1706)];
        wordIt_0 = wordIt_0 + 1U;
    }
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 2U)] = min(count_9, 64U);
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 15U)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 15U)];
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 3U)] = min(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 3U)], 64U);
    return;
}

uint GiWorldFind_0(int3 place_22, uint level_20, uint bucket_7, bool insert_1)
{
    uint stalestAge_2;
    uint stalest_2;
    uint _S1707 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;
    uint _S1708 = GiWorldHash_0(place_22, level_20, bucket_7);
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
        uint index_13 = (_S1708 + probeIt_2) & (_S1707 - 1U);
        uint keyWord_1 = GiWorldCellWord_0(index_13, 0U);
        uint found_7 = gSetModelInstances_gGiWorld_0[keyWord_1];
        if(gSetModelInstances_gGiWorld_0[keyWord_1] == key_1)
        {
            return index_13;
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
                uint _S1709;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S1709);
                GiWorldSeed_0(index_13, place_22, level_20, bucket_7);
                return index_13;
            }
            if(previous_2 == key_1)
            {
                return index_13;
            }
            probeIt_2 = probeIt_2 + 1U;
            continue;
        }
        uint age_3 = frame_3 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_13, 1U)];
        if(age_3 > stalestAge_3)
        {
            stalestAge_2 = age_3;
            stalest_2 = index_13;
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
    bool _S1710;
    if(stalest_3 != 4294967295U)
    {
        _S1710 = stalestAge_3 > 0U;
    }
    else
    {
        _S1710 = false;
    }
    if(_S1710)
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
            uint _S1711;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S1711);
            GiWorldSeed_0(stalest_3, place_22, level_20, bucket_7);
            return stalest_3;
        }
        if(previous_3 == key_1)
        {
            return stalest_3;
        }
    }
    uint _S1712;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S1712);
    return 4294967295U;
}

float3 GiWorldWhereOf_0(uint cell_9)
{
    uint first_12 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 34U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 34U)] == 0U)
    {
        return (float3)-2.0f;
    }
    return float3(asfloat(first_12), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 35U)]), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 36U)])) - 1.0f;
}

float GiWorldReach_0(GiClipView_0 clip_32, float3 from_11, float3 to_3)
{
    uint3 size_17 = clip_32.volumeSize_1.xyz;
    float _S1713 = clip_32.volumeOrigin_1.w;
    float3 start_2 = (from_11 - clip_32.volumeOrigin_1.xyz) / _S1713;
    float3 delta_1 = (to_3 - from_11) / _S1713;
    float end_2 = length(delta_1);
    if(end_2 <= 9.99999997475242708e-07f)
    {
        return 1.0f;
    }
    float3 direction_37 = delta_1 / end_2;
    int3 _S1714 = int3(floor(start_2));
    int3 voxel_17 = _S1714;
    vector<bool,3> _S1715 = direction_37 >= 0.0f;
    int3 _S1716 = select(_S1715, (int3)int(1), (int3)int(-1));
    float3 inverse_2 = 1.0f / max(abs(direction_37), (float3)9.99999993922529029e-09f);
    float3 next_3 = select(_S1715, float3(_S1714 + int(1)) - start_2, start_2 - float3(_S1714)) * inverse_2;
    bool clear_1;
    if(!GiInside_0(_S1714, size_17))
    {
        clear_1 = true;
    }
    else
    {
        clear_1 = ((gSetModelInstances_gGiVoxels_0[clip_32.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_17), size_17)].albedo_0) >> int(24)) == 0U;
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
        float _S1717 = min(next_3.x, min(next_3.y, next_3.z));
        if(_S1717 >= end_2)
        {
            break;
        }
        bool _S1718;
        if((next_3.x) < (next_3.y))
        {
            _S1718 = (next_3.x) < (next_3.z);
        }
        else
        {
            _S1718 = false;
        }
        if(_S1718)
        {
            next_3[int(0)] = next_3[int(0)] + inverse_2.x;
            voxel_17[int(0)] = voxel_17[int(0)] + _S1716.x;
        }
        else
        {
            if((next_3.y) < (next_3.z))
            {
                next_3[int(1)] = next_3[int(1)] + inverse_2.y;
                voxel_17[int(1)] = voxel_17[int(1)] + _S1716.y;
            }
            else
            {
                next_3[int(2)] = next_3[int(2)] + inverse_2.z;
                voxel_17[int(2)] = voxel_17[int(2)] + _S1716.z;
            }
        }
        if(!GiInside_0(voxel_17, size_17))
        {
            return 1.0f;
        }
        GiVoxel_0 found_8 = gSetModelInstances_gGiVoxels_0[clip_32.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_17), size_17)];
        if(((gSetModelInstances_gGiVoxels_0[clip_32.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_17), size_17)].albedo_0) >> int(24)) != 0U)
        {
            bool _S1719;
            if(!clear_1)
            {
                _S1719 = (dot(GiVoxelNormal_0(found_8.normal_0), direction_37)) > -0.5f;
            }
            else
            {
                _S1719 = false;
            }
            if(_S1719)
            {
                stepIt_1 = stepIt_1 + 1U;
                continue;
            }
            return _S1717 / end_2;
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
        uint _S1720 = wordIt_1 * 2U;
        halves_0[_S1720] = pair_0.x;
        halves_0[_S1720 + 1U] = pair_0.y;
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
        uint _S1721 = faceIt_0 * 3U;
        faces_2[faceIt_0] = float3(halves_0[_S1721], halves_0[_S1721 + 1U], halves_0[_S1721 + 2U]);
        faceIt_0 = faceIt_0 + 1U;
    }
    return;
}

void GiWorldLoadFaces_0(uint cell_10, out float3  faces_3[int(6)], uint first_13)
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
        uint _S1722 = wordIt_2 / 4U;
        uint _S1723 = wordIt_2 % 4U;
        uint _S1724;
        if(wordIt_2 < 9U)
        {
            _S1724 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, first_13 + wordIt_2)];
        }
        else
        {
            _S1724 = 0U;
        }
        words_1[_S1722][_S1723] = _S1724;
        wordIt_2 = wordIt_2 + 1U;
    }
    GiCacheUnpackFaces_0(words_1, faces_3);
    return;
}

float GiWorldLevelFaces_0(float3 position_81, float3 normal_68, uint bucket_8, uint level_21, GiClipView_0 clip_33, float3 lifted_0, float lift_0, float share_17, inout float3  sum_6[int(6)])
{
    float side_2 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_21);
    float3 coordinate_10 = position_81 / side_2 - 0.5f;
    int3 _S1725 = int3(floor(coordinate_10));
    float3 _S1726 = coordinate_10 - float3(_S1725);
    uint _S1727 = min(bucket_8, 5U) / 2U;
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
        float3 weights_12 = lerp(1.0f - _S1726, _S1726, float3(corner_7));
        weights_12[_S1727] = 1.0f;
        float weight_11 = weights_12.x * weights_12.y * weights_12.z;
        if(weight_11 <= 0.0f)
        {
            cornerIt_9 = cornerIt_9 + 1U;
            continue;
        }
        int3 _S1728 = _S1725 + corner_7;
        uint cell_11 = GiWorldFind_0(_S1728, level_21, bucket_8, false);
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
        float weight_12 = weight_11 * saturate((0.75f - abs(coordinate_10[_S1727] + 0.5f - float(_S1725[_S1727] + corner_7[_S1727]) - where_1[_S1727])) / 0.5f);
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
        float3 target_2 = (float3(_S1728) + where_1) * side_2;
        float weight_14 = weight_13 * GiWorldReach_0(clip_33, lifted_0, target_2 + normal_68 * (lift_0 - dot(target_2 - position_81, normal_68)));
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

bool GiWorldFaces_0(float3 position_82, float3 normal_69, out float3  faces_4[int(6)], out float confidence_0)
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
    bool _S1729;
    if(Skipped_0(4U))
    {
        _S1729 = true;
    }
    else
    {
        _S1729 = (gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldOn_0) == 0U;
    }
    if(_S1729)
    {
        return false;
    }
    uint _S1730 = gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldLevelCount_0 - 1U;
    float _S1731 = min(GiWorldClipLevel_0(position_82), float(_S1730));
    uint _S1732 = GiWorldBucket_0(normal_69);
    uint lower_0 = uint(floor(_S1731));
    float _S1733 = _S1731 - float(lower_0);
    GiClipView_0 clip_34 = GiClipViewAt_0(GiFinestClipHolding_0(position_82, gSetModelInstances_gGi_0[frameIndex_19][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_34.volumeOrigin_1.w;
    float3 _S1734 = position_82 + normal_69 * lift_1;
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
        uint _S1735 = min(lower_0 + passIt_0, _S1730);
        float share_18;
        if(passIt_0 == 0U)
        {
            share_18 = 1.0f - _S1733;
        }
        else
        {
            share_18 = _S1733;
        }
        if(share_18 <= 0.0f)
        {
            passIt_0 = passIt_0 + 1U;
            continue;
        }
        float _S1736 = GiWorldLevelFaces_0(position_82, normal_69, _S1732, _S1735, clip_34, _S1734, lift_1, share_18, faces_4);
        confidence_0 = confidence_0 + share_18 * _S1736;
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

GiSample_0 GiWorldBlend_0(GiSample_0 sample_10, float3 position_83, float3 normal_70)
{
    GiSample_0 _S1737 = sample_10;
    float3  faces_5[int(6)];
    float confidence_1;
    bool _S1738 = GiWorldFaces_0(position_83, normal_70, faces_5, confidence_1);
    if(!_S1738)
    {
        return _S1737;
    }
    float keep_0;
    if(_S1737.valid_1)
    {
        keep_0 = 1.0f - confidence_1;
    }
    else
    {
        keep_0 = 0.0f;
    }
    float take_0 = 1.0f - keep_0;
    _S1737.r_6 = _S1737.r_6 * keep_0 + float4(faces_5[int(0)].x, faces_5[int(1)].x, faces_5[int(2)].x, faces_5[int(3)].x) * take_0;
    _S1737.g_1 = _S1737.g_1 * keep_0 + float4(faces_5[int(0)].y, faces_5[int(1)].y, faces_5[int(2)].y, faces_5[int(3)].y) * take_0;
    _S1737.b_2 = _S1737.b_2 * keep_0 + float4(faces_5[int(0)].z, faces_5[int(1)].z, faces_5[int(2)].z, faces_5[int(3)].z) * take_0;
    _S1737.z_0 = _S1737.z_0 * keep_0 + float4(faces_5[int(4)].x, faces_5[int(5)].x, faces_5[int(4)].y, faces_5[int(5)].y) * take_0;
    _S1737.last_2.xy = _S1737.last_2.xy * keep_0 + float2(faces_5[int(4)].z, faces_5[int(5)].z) * take_0;
    _S1737.valid_1 = true;
    return _S1737;
}

GiSample_0 GiSampleSurface_0(float3 position_84, float3 normal_71, float3 view_48, GiSeen_0 seen_13, bool retry_0, out bool moving_9, bool world_0)
{
    float3 bias_5 = GiSurfaceBias_1(position_84, normal_71, view_48, moving_9);
    GiSample_0 sample_11 = GiSampleAt_0(position_84, normal_71, bias_5, seen_13);
    bool _S1739;
    if(retry_0)
    {
        _S1739 = !sample_11.valid_1;
    }
    else
    {
        _S1739 = false;
    }
    if(_S1739)
    {
        _S1739 = sample_11.inside_0;
    }
    else
    {
        _S1739 = false;
    }
    GiSample_0 sample_12;
    if(_S1739)
    {
        sample_12 = GiSampleAt_0(position_84, normal_71, bias_5 * 2.0f, seen_13);
    }
    else
    {
        sample_12 = sample_11;
    }
    if(world_0)
    {
        _S1739 = !moving_9;
    }
    else
    {
        _S1739 = false;
    }
    if(_S1739)
    {
        GiSample_0 _S1740 = GiWorldBlend_0(sample_12, position_84, normal_71);
        sample_12 = _S1740;
    }
    return sample_12;
}

void GiMarkSeenHit_0(float3 position_85, float3 bias_6, float width_7)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) == 0U)
    {
        return;
    }
    uint _S1741 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_11 = 0U;
    float remaining_7 = 1.0f;
    for(;;)
    {
        bool _S1742;
        if(clipIt_11 < _S1741)
        {
            _S1742 = remaining_7 > 0.0f;
        }
        else
        {
            _S1742 = false;
        }
        if(_S1742)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_35 = GiClipViewAt_0(clipIt_11);
        float weight_15 = GiClipWeight_0(clip_35, position_85);
        if(weight_15 <= 0.0f)
        {
            clipIt_11 = clipIt_11 + 1U;
            continue;
        }
        float remaining_8 = remaining_7 - remaining_7 * weight_15;
        uint period_0;
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clipIt_11].cacheSeenFrameCount_0) >= 8U)
        {
            period_0 = 8U;
        }
        else
        {
            period_0 = 1U;
        }
        float _S1743 = clip_35.volumeOrigin_1.w;
        bool _S1744;
        if(width_7 > _S1743)
        {
            _S1744 = true;
        }
        else
        {
            uint _S1745 = clip_35.frameStamp_1 % period_0;
            _S1744 = _S1745 != 0U;
        }
        if(_S1744)
        {
            remaining_7 = remaining_8;
            clipIt_11 = clipIt_11 + 1U;
            continue;
        }
        int3 _S1746 = int3(floor((position_85 + bias_6 * _S1743 - clip_35.volumeOrigin_1.xyz) / _S1743 / 4.0f));
        uint3 blocks_0 = GiLevelVoxels_0(clip_35.volumeSize_1.xyz, 2U);
        if(!GiInside_0(_S1746, blocks_0))
        {
            remaining_7 = remaining_8;
            clipIt_11 = clipIt_11 + 1U;
            continue;
        }
        uint index_14 = clip_35.flagFirst_1 + GiVoxelIndex_0(uint3(_S1746), blocks_0) * 3U + 2U;
        if(gSetModelInstances_gGiFlags_0[index_14] != (clip_35.frameStamp_1))
        {
            gSetModelInstances_gGiFlags_0[index_14] = clip_35.frameStamp_1;
        }
        remaining_7 = remaining_8;
        clipIt_11 = clipIt_11 + 1U;
    }
    return;
}

float GiLookupTrust_0(GiSample_0 sample_13)
{
    float _S1747;
    if(sample_13.valid_1)
    {
        _S1747 = saturate(sample_13.last_2.w / 0.20000000298023224f);
    }
    else
    {
        _S1747 = 0.0f;
    }
    return _S1747;
}

GiScreen_0 GiScreenNone_0()
{
    float4x4 _S1748 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);
    float4 _S1749 = (float4)0.0f;
    ViewData_0 _S1750 = { _S1748, _S1749, _S1748, _S1749, _S1748, _S1749, _S1749, 0.0f, 0.0f, 0.0f, 0U, 0U, 0U, 0U, 0U };
    int2 _S1751 = (int2)int(0);
    float3 _S1752 = (float3)0.0f;
    GiScreen_0 screen_6;
    screen_6.valid_0 = false;
    screen_6.view_11 = _S1750;
    screen_6.pixel_0 = _S1751;
    screen_6.position_6 = _S1752;
    screen_6.normal_9 = _S1752;
    screen_6.metersPerPixel_0 = 0.0f;
    screen_6.turn_0 = 0U;
    screen_6.around_0 = _S1752;
    screen_6.valid_0 = false;
    screen_6.around_0 = (float3)-1.0f;
    return screen_6;
}

float3 TracedNearLight_0(GiData_0 gi_27, float3 position_86, float3 normal_72, float bias_7, float voxel_18, float3 fallback_0)
{
    float2 _S1753 = TracedRandom_1(gFragmentPixel_0 + uint2(17U, 59U));
    float3 t_8;
    float3 b_8;
    ShadowBasis_0(normal_72, t_8, b_8);
    float3 _S1754 = (float3)0.0f;
    uint rayIt_0 = 0U;
    float3 light_41 = _S1754;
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
        float2 u_10 = frac(_S1753 + float(rayIt_0) * float2(0.75487768650054932f, 0.56984031200408936f));
        float _S1755 = 6.2831854820251465f * u_10.y;
        float2 disk_1 = sqrt(u_10.x) * float2(cos(_S1755), sin(_S1755));
        float4 ray_5 = GiNearTrace_1(gi_27, position_86, normal_72, normalize(disk_1.x * t_8 + disk_1.y * b_8 + sqrt(max(1.0f - dot(disk_1, disk_1), 0.0f)) * normal_72), bias_7, voxel_18, false, GiScreenNone_0());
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

void TracedIndirect_0(float3 position_87, float3 normal_73, float3 direction_38, float roughness_28, float3 nearNormal_1, float nearBias_1, float width_8, out float3 indirect_3, out float3 specularRadiance_0)
{
    float3 reflected_1 = DominantDirection_0(normal_73, reflect(direction_38, normal_73), roughness_28);
    specularRadiance_0 = EnvironmentRadiance_1(int(0), reflected_1, roughness_28);
    bool _S1756 = TracedIndirectSeen_0(position_87, normal_73, indirect_3);
    if(_S1756)
    {
        float3 _S1757 = EnvironmentIrradiance_0(int(0), normal_73, position_87.y);
        specularRadiance_0 = lerp(specularRadiance_0 * saturate(Luminance_0(indirect_3) / max(Luminance_0(_S1757), 9.9999997473787516e-05f)), indirect_3, (float3)ReflectionIndirectShare_0(roughness_28, EnvironmentSeenWhole_0(indirect_3, _S1757)));
        if(TracedGlossyHere_0())
        {
            return;
        }
        GiData_0 _S1758 = GiClip_0(0U);
        uint clipIt_12 = 0U;
        for(;;)
        {
            if(clipIt_12 < (_S1758.clipCount_0))
            {
            }
            else
            {
                break;
            }
            GiData_0 clip_36 = GiClip_0(clipIt_12);
            int3 _S1759 = int3(floor(GiVoxelCoordinate_0(clip_36, position_87 + normal_73 * (0.5f * clip_36.volumeOrigin_0.w), 0U)));
            if(!GiInside_0(_S1759, GiLevelSize_0(clip_36, 0U)))
            {
                clipIt_12 = clipIt_12 + 1U;
                continue;
            }
            GiSample_0 held_5 = GiSampleVoxel_0(GiClipViewAt_0(clipIt_12), _S1759);
            if(held_5.valid_1)
            {
                specularRadiance_0 = GiEvaluate_0(held_5, reflected_1);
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
    float voxel_19;
    if(single_0)
    {
        voxel_19 = GiNearVoxelSize_0(position_87);
    }
    else
    {
        voxel_19 = 0.0f;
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
    bool _S1760;
    if(single_0)
    {
        bool _S1761 = GiHitSample_0(gi_28, position_87, nearNormal_1, position_87 - direction_38, sample_14);
        _S1760 = _S1761;
    }
    else
    {
        _S1760 = false;
    }
    if(!_S1760)
    {
        GiSeen_0 _S1762 = GiSeenNone_0();
        GiSeen_0 seen_14;
        if(!single_0)
        {
            GiSeen_0 _S1763 = GiSeenAt_0(position_87, normal_73);
            seen_14 = _S1763;
        }
        else
        {
            seen_14 = _S1762;
        }
        GiSample_0 _S1764 = GiSampleSurface_0(position_87, normal_73, - direction_38, seen_14, voxel_19 <= 0.0f, moving_10, false);
        sample_14 = _S1764;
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
        GiMarkSeenHit_0(position_87, GiSurfaceBias_0(normal_73, - direction_38, false), width_8);
    }
    float trust_0;
    if(voxel_19 > 0.0f)
    {
        trust_0 = GiLookupTrust_0(sample_14);
    }
    else
    {
        trust_0 = 1.0f;
    }
    float3 _S1765;
    if(sample_14.valid_1)
    {
        _S1765 = GiEvaluate_0(sample_14, normal_73);
    }
    else
    {
        float _S1766;
        if(sample_14.inside_0)
        {
            _S1766 = 0.0f;
        }
        else
        {
            _S1766 = -1.0f;
        }
        _S1765 = (float3)_S1766;
    }
    indirect_3 = _S1765;
    if((_S1765.x) >= 0.0f)
    {
        if(trust_0 < 1.0f)
        {
            float3 _S1767 = TracedNearLight_0(gi_28, position_87, nearNormal_1, nearBias_1, voxel_19, indirect_3);
            indirect_3 = lerp(_S1767, indirect_3, (float3)trust_0);
        }
        specularRadiance_0 = lerp(indirect_3, GiEvaluate_0(sample_14, reflected_1), (float3)trust_0);
    }
    else
    {
        indirect_3 = EnvironmentIrradiance_0(int(0), normal_73, position_87.y);
    }
    return;
}

float TracedGlossyDensity_0(float3 normal_74, float3 view_49, float alpha_6, float3 direction_39)
{
    if((dot(normal_74, direction_39)) <= 0.0f)
    {
        return 0.0f;
    }
    float _S1768 = max(dot(normal_74, view_49), 9.9999997473787516e-05f);
    float nDotH_3 = saturate(dot(normal_74, normalize(view_49 + direction_39)));
    float alpha2_2 = alpha_6 * alpha_6;
    float d_16 = nDotH_3 * nDotH_3 * (alpha2_2 - 1.0f) + 1.0f;
    return 2.0f * _S1768 / (_S1768 + sqrt(alpha2_2 + (1.0f - alpha2_2) * _S1768 * _S1768)) * alpha2_2 / (3.1415927410125732f * d_16 * d_16) / (4.0f * _S1768);
}

float3 TracedLobeLights_0(TracedLobe_0 at_39)
{
    uint frameIndex_20 = gPushConstants_0.frameIndex_0;
    bool cells_5;
    uint2 _S1769 = TracedLightRange_0(at_39.position_42, cells_5);
    float _S1770 = 0.0010000000474974513f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].exposure_1, 9.99999997475242708e-07f);
    float3 _S1771 = (float3)0.0f;
    uint lightIt_4 = 0U;
    float3 total_7 = _S1771;
    for(;;)
    {
        if(lightIt_4 < (_S1769.y))
        {
        }
        else
        {
            break;
        }
        uint lightIndex_13;
        if(cells_5)
        {
            lightIndex_13 = gSetModelInstances_gGiLightIndices_0[frameIndex_20].Load(_S1769.x + lightIt_4);
        }
        else
        {
            lightIndex_13 = lightIt_4;
        }
        LightData_0 light_42 = gSetModelInstances_gLights_0.Load(lightIndex_13);
        float3 toLight_21;
        float falloff_3 = LightFalloff_0(light_42, at_39.position_42, toLight_21);
        bool _S1772;
        if(falloff_3 <= 0.0f)
        {
            _S1772 = true;
        }
        else
        {
            _S1772 = (dot(at_39.geometryNormal_10, toLight_21)) <= 0.0f;
        }
        if(_S1772)
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float3 _S1773 = light_42.intensity_0.xyz;
        float3 gives_0 = at_39.through_7 * TracedGlossyDensity_0(at_39.normal_32, at_39.view_36, at_39.alpha_1, toLight_21) * _S1773 * falloff_3;
        if(!((Luminance_0(gives_0)) >= _S1770))
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float shadow_7;
        if((LightWaterHeld_0(lightIndex_13, light_42, at_39.position_42)) < 1.0f)
        {
            float reach_7;
            if((light_42.type_0) == 0U)
            {
                reach_7 = 1.00000001504746622e+30f;
            }
            else
            {
                reach_7 = distance(light_42.positionRange_0.xyz, at_39.position_42) - at_39.push_0;
            }
            float _S1774 = ShadowOccluder_0(at_39.position_42 + at_39.geometryNormal_10 * at_39.push_0, toLight_21, reach_7, true);
            if(_S1774 >= 0.0f)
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
        float3 water_3 = LightWater_1(lightIndex_13, light_42, at_39.position_42, at_39.geometryNormal_10, toLight_21, (float3)shadow_7);
        if(all(water_3 <= 0.0f))
        {
            lightIt_4 = lightIt_4 + 1U;
            continue;
        }
        float3 _S1775;
        if(any(water_3 != 1.0f))
        {
            _S1775 = at_39.through_7 * TracedGlossyDensity_0(at_39.normal_32, at_39.view_36, at_39.alpha_1, toLight_21) * _S1773 * falloff_3 * water_3;
        }
        else
        {
            _S1775 = gives_0;
        }
        total_7 = total_7 + _S1775;
        lightIt_4 = lightIt_4 + 1U;
    }
    return total_7;
}

float EmitterWalk_0(float3 position_88, float3 normal_75, float3 point_13, out uint triangle_3)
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
        uint _S1776 = node_2 + 1U;
        EmitterNode_0 firstNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1776);
        EmitterNode_0 secondNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_1);
        float first_14 = EmitterImportance_0(firstNode_0, position_88, normal_75);
        float other_4 = EmitterImportance_0(secondNode_0, position_88, normal_75);
        float _S1777 = first_14 + other_4;
        if(!(_S1777 > 0.0f))
        {
            return 0.0f;
        }
        float3 _S1778 = (float3)0.0f;
        float3 _S1779 = max(max(firstNode_0.low_0.xyz - point_13, point_13 - firstNode_0.high_0.xyz), _S1778);
        float3 _S1780 = max(max(secondNode_0.low_0.xyz - point_13, point_13 - secondNode_0.high_0.xyz), _S1778);
        bool toFirst_0 = (dot(_S1779, _S1779)) <= (dot(_S1780, _S1780));
        float _S1781;
        if(toFirst_0)
        {
            _S1781 = first_14;
        }
        else
        {
            _S1781 = other_4;
        }
        float probability_4 = probability_3 * (_S1781 / _S1777);
        if(toFirst_0)
        {
            node_2 = _S1776;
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

float EmitterDensity_0(float3 position_89, float3 normal_76, float3 point_14)
{
    uint triangle_4;
    float probability_5 = EmitterWalk_0(position_89, normal_76, point_14, triangle_4);
    if(!(probability_5 > 0.0f))
    {
        return 0.0f;
    }
    EmitterTriangle_0 emitter_1 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_4);
    float3 across_11 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S1782 = max(length(across_11), 1.00000000317107685e-30f);
    float3 offset_9 = point_14 - position_89;
    float distance2_2 = dot(offset_9, offset_9);
    float cosine_14 = - dot(across_11 / _S1782, offset_9 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));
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
        cosine_15 = probability_5 / (0.5f * _S1782) * distance2_2 / cosine_15;
    }
    else
    {
        cosine_15 = 0.0f;
    }
    return cosine_15;
}

float3 TracedGlossyEmitters_0(float3 position_90, float3 geometryNormal_18, float3 normal_77, float3 view_50, float alpha_7, float push_2, float nearest2_5, float3 take_1, float least_3, uint2 pixel_13, bool balanced_0)
{
    EmitterRandom_0 random_11 = EmitterRandomAt_0(pixel_13 ^ uint2(32586U, 7047U), TracedFrame_0());
    EmitterReservoir_0 reservoir_5 = EmitterEmpty_0();
    EmitterPoint_0 chosen_2;
    float3 _S1783 = (float3)0.0f;
    chosen_2.position_61 = _S1783;
    chosen_2.normal_50 = _S1783;
    chosen_2.emission_5 = _S1783;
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
        uint triangle_5 = EmitterPick_0(random_11, position_90, normal_77, probability_6);
        float2 barycentrics_6 = EmitterBarycentrics_0(random_11);
        if(triangle_5 == 4294967295U)
        {
            candidateIt_2 = candidateIt_2 + 1U;
            continue;
        }
        EmitterPoint_0 point_15 = EmitterPointAt_0(triangle_5, barycentrics_6);
        float3 offset_10 = point_15.position_61 - position_90;
        float distance2_3 = dot(offset_10, offset_10);
        float3 toPoint_4 = offset_10 * rsqrt(max(distance2_3, 1.00000000317107685e-30f));
        float emitted_2 = - dot(point_15.normal_50, toPoint_4);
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
        if((dot(geometryNormal_18, toPoint_4)) > 0.0f)
        {
            lobe_3 = TracedGlossyDensity_0(normal_77, view_50, alpha_7, toPoint_4);
        }
        else
        {
            lobe_3 = 0.0f;
        }
        float gives_1 = lobe_3 * max(emitted_3, 0.0f) / max(distance2_3, nearest2_5);
        float target_3 = Luminance_0(point_15.emission_5) * gives_1;
        bool _S1784 = EmitterReservoir_Add_0(reservoir_5, triangle_5, barycentrics_6, target_3, target_3 * point_15.area_1 / max(probability_6, 1.00000000317107685e-30f), random_11);
        float chosenGives_1;
        float chosenLobe_1;
        if(_S1784)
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
        candidateIt_2 = candidateIt_2 + 1U;
    }
    reservoir_5.count_7 = 1.0f;
    EmitterReservoir_Finish_0(reservoir_5);
    if((reservoir_5.triangle_0) == 4294967295U)
    {
        return _S1783;
    }
    float3 estimate_0 = chosen_2.emission_5 * chosenGives_0 * reservoir_5.weight_7;
    float3 estimate_1;
    if(balanced_0)
    {
        float light_43 = EmitterDensity_0(position_90, normal_77, chosen_2.position_61);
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
        float _S1785 = EmitterRandom_Next_0(random_11);
        if(!(_S1785 < chance_0))
        {
            return _S1783;
        }
        estimate_1 = estimate_1 / chance_0;
    }
    float3 origin_21 = position_90 + geometryNormal_18 * push_2;
    float3 ray_6 = chosen_2.position_61 - origin_21;
    float span_2 = length(ray_6);
    float _S1786 = ShadowOccluder_0(origin_21, ray_6 / max(span_2, 1.00000000317107685e-30f), span_2 * 0.99900001287460327f, (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).movingBvh_1) != 0U);
    if(_S1786 >= 0.0f)
    {
        return _S1783;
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
    bool _S1787;
    bool _S1788;
    bool _S1789;
    bool _S1790;
    bool _S1791;
    bool fromGlass_1;
    bool _S1792;
    bool _S1793;
    bool mirroring_0;
    bool going_0;
    float3 light_44;
    float3 direction_40;
    float3 light_45;
    float share_19;
    GlassPath_0 _S1794 = path_2;
    TracedCone_0 _S1795 = cone_5;
    uint _S1796 = gPushConstants_0.frameIndex_0;
    float3 _S1797 = (float3)0.0f;
    t_9 = 60000.0f;
    valid_3 = false;
    moving_11 = false;
    bool _S1798 = !reflection_1;
    BvhHit_0 _S1799 = BvhNothing_0(1.00000001504746622e+30f);
    gTracedHitEmission_0 = _S1797;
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
    uint _S1800 = MetalBounceCount_0(reflection_1);
    TracedCone_0 mirrorCone_0 = _S1795;
    TracedIndirectRequest_0 _S1801 = TracedIndirectNone_0();
    TracedIndirectRequest_0  requests_0[int(2)];
    requests_0[int(0)] = _S1801;
    requests_0[int(1)] = _S1801;
    bool going_1 = true;
    bool mirroring_1 = false;
    float3 mirrorOrigin_0 = _S1797;
    float3 mirrorDirection_0 = _S1797;
    BvhHit_0 hit_16 = _S1799;
    bool fromGlass_2 = _S1798;
    float3 mirrorWeight_0 = _S1797;
    uint queryIt_0 = 0U;
    uint bounceIt_0 = queryCount_0;
    uint bouncesLeft_0 = _S1800;
    uint lobeCount_1 = 1U;
    float _S1802 = traveled_0;
    float3 light_46 = _S1797;
    for(;;)
    {
        bool mirroring_2 = mirroring_1;
        float3 mirrorOrigin_1 = mirrorOrigin_0;
        float3 mirrorDirection_1 = mirrorDirection_0;
        bool reached_1 = false;
        bool mirror_1 = false;
        BvhHit_0 hit_17 = hit_16;
        bool fromGlass_3 = fromGlass_2;
        float3 mirrorWeight_1 = mirrorWeight_0;
        lastDrawn_0 = lastDrawn_1;
        uint queryIt_1 = queryIt_0;
        lobeIt_0 = bounceIt_0;
        uint bouncesLeft_1 = bouncesLeft_0;
        uint lobeCount_2 = lobeCount_1;
        float _S1803 = _S1802;
        [loop]
        for(;;)
        {
            bool _S1804;
            if(queryIt_1 < lobeIt_0)
            {
                if(going_1)
                {
                    _S1804 = true;
                }
                else
                {
                    _S1804 = mirroring_2;
                }
            }
            else
            {
                _S1804 = false;
            }
            if(_S1804)
            {
            }
            else
            {
                reached_0 = reached_1;
                mirror_0 = mirror_1;
                hit_16 = hit_17;
                mirroring_0 = mirroring_2;
                queryIt_0 = queryIt_1;
                break;
            }
            bool _S1805 = GlassReflectionsOn_0();
            if(_S1805)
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
                light_44 = _S1794.origin_13;
            }
            if(reached_0)
            {
                direction_40 = mirrorDirection_1;
            }
            else
            {
                direction_40 = _S1794.direction_27;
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
            BvhHit_0 _S1806 = BvhTraceInstances_0(light_44, direction_40, 1.00000001504746622e+30f, false, 3U | lobeCount_0, instance_9);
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
                _S1787 = true;
            }
            else
            {
                _S1787 = !mirror_0;
            }
            if(reached_0)
            {
                uint _S1807 = queryIt_1 + 1U;
                bool _S1808 = reached_0;
                reached_0 = _S1787;
                mirror_0 = _S1808;
                hit_16 = _S1806;
                mirroring_0 = false;
                queryIt_0 = _S1807;
                break;
            }
            bool _S1809 = queryIt_1 == 0U;
            if(_S1809)
            {
                _S1788 = BvhHitSomething_0(_S1806);
            }
            else
            {
                _S1788 = false;
            }
            if(_S1788)
            {
                t_9 = _S1806.t_0;
            }
            TracedLobe_0 bounce_3;
            if(!mirror_0)
            {
                _S1789 = bouncesLeft_1 > 0U;
            }
            else
            {
                _S1789 = false;
            }
            if(_S1789)
            {
                _S1790 = (queryIt_1 + 1U) < lobeIt_0;
            }
            else
            {
                _S1790 = false;
            }
            if(_S1790)
            {
                bool _S1810 = TracedMirror_0(_S1794, _S1806, lobeCount_2 - 1U, _S1795.width_3 + _S1795.spread_13 * (_S1803 + _S1806.t_0), bounce_3);
                _S1791 = _S1810;
            }
            else
            {
                _S1791 = false;
            }
            float3 mirrorDirection_2;
            float3 mirrorWeight_2;
            if(_S1791)
            {
                uint _S1811 = bouncesLeft_1 - 1U;
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = _S1806.moves_0;
                }
                moving_11 = fromGlass_1;
                float _S1812 = _S1795.width_3 + _S1795.spread_13 * (_S1803 + _S1806.t_0);
                _S1795.width_3 = _S1812;
                bounce_3.push_0 = max(1.5f * _S1812, 9.9999997473787516e-05f * _S1806.t_0);
                _S1795.spread_13 = _S1795.spread_13 + bounce_3.alpha_1;
                lobes_0[lobeCount_2] = bounce_3;
                uint _S1813 = lobeCount_2 + 1U;
                going_0 = true;
                mirroring_0 = false;
                light_45 = mirrorOrigin_1;
                mirrorDirection_2 = mirrorDirection_1;
                reached_1 = false;
                fromGlass_3 = false;
                mirrorWeight_2 = mirrorWeight_1;
                lastDrawn_0 = lobeCount_2;
                bouncesLeft_1 = _S1811;
                lobeCount_2 = _S1813;
                _S1803 = 0.0f;
                uint _S1814 = queryIt_1 + 1U;
                going_1 = going_0;
                mirroring_2 = mirroring_0;
                mirrorOrigin_1 = light_45;
                mirrorDirection_1 = mirrorDirection_2;
                mirror_1 = reached_0;
                hit_17 = _S1806;
                mirrorWeight_1 = mirrorWeight_2;
                queryIt_1 = _S1814;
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
                    fromGlass_1 = _S1806.moves_0;
                }
                moving_11 = fromGlass_1;
                GlassSurface_0 surface_19 = GlassSurfaceAt_0(_S1794.origin_13, _S1794.direction_27, _S1806, _S1796);
                if(reflection_1)
                {
                    _S1792 = _S1809;
                }
                else
                {
                    _S1792 = false;
                }
                if(_S1792)
                {
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {
                        _S1793 = !_S1806.frontFace_0;
                    }
                    else
                    {
                        _S1793 = false;
                    }
                    _S1794.inside_2 = _S1793;
                    if(_S1793)
                    {
                        light_45 = surface_19.material_0.attenuationColor_0.xyz;
                    }
                    else
                    {
                        light_45 = (float3)1.0f;
                    }
                    _S1794.attenuationColor_2 = light_45;
                    if(_S1794.inside_2)
                    {
                        share_19 = surface_19.material_0.transmission_0.z;
                    }
                    else
                    {
                        share_19 = 0.0f;
                    }
                    _S1794.attenuationDistance_1 = share_19;
                    if(!_S1794.inside_2)
                    {
                        mirroring_0 = !_S1805;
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
                            float4 _S1815 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_19.texCoord01_9), 0.0f);
                            glassRoughness_0 = surface_19.material_0.roughness_0 * _S1815.x;
                        }
                        else
                        {
                            glassRoughness_0 = surface_19.material_0.roughness_0;
                        }
                        float _S1816 = max(dot(surface_19.normal_38, - _S1794.direction_27), 9.9999997473787516e-05f);
                        requests_0[int(0)].wanted_0 = true;
                        requests_0[int(0)].position_43 = surface_19.position_45;
                        requests_0[int(0)].normal_33 = surface_19.normal_38;
                        requests_0[int(0)].direction_25 = _S1794.direction_27;
                        requests_0[int(0)].roughness_20 = glassRoughness_0;
                        requests_0[int(0)].nearNormal_0 = surface_19.normal_38;
                        requests_0[int(0)].nearBias_0 = 0.0f;
                        requests_0[int(0)].width_4 = -1.0f;
                        requests_0[int(0)].diffuse_1 = _S1797;
                        requests_0[int(0)].specular_2 = EnvironmentBrdf_0((float3)surface_19.f0_5, 1.0f, glassRoughness_0, _S1816);
                    }
                }
                float _S1817 = _S1803 + _S1806.t_0;
                if(_S1805)
                {
                    _S1793 = !_S1794.inside_2;
                }
                else
                {
                    _S1793 = false;
                }
                if(_S1793)
                {
                    float fresnel_1 = FresnelSchlick_0((float3)surface_19.f0_5, 1.0f, saturate(dot(- _S1794.direction_27, surface_19.normal_38))).x;
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {
                        share_19 = fresnel_1;
                    }
                    else
                    {
                        share_19 = 2.0f * fresnel_1 / (1.0f + fresnel_1);
                    }
                    uint _S1818 = lobeIt_0 + 1U;
                    float3 _S1819 = surface_19.position_45 + surface_19.normal_38 * surface_19.eps_0;
                    float3 _S1820 = reflect(_S1794.direction_27, surface_19.normal_38);
                    float3 _S1821 = _S1794.throughput_0 * share_19;
                    mirrorCone_0 = _S1795;
                    mirrorCone_0.width_3 = mirrorCone_0.width_3 + _S1795.spread_13 * _S1817;
                    mirroring_0 = true;
                    light_45 = _S1819;
                    mirrorDirection_2 = _S1820;
                    mirrorWeight_2 = _S1821;
                    requestIt_0 = _S1818;
                }
                else
                {
                    mirroring_0 = false;
                    light_45 = mirrorOrigin_1;
                    mirrorDirection_2 = mirrorDirection_1;
                    mirrorWeight_2 = mirrorWeight_1;
                    requestIt_0 = lobeIt_0;
                }
                bool _S1822 = GlassPathStep_0(_S1794, surface_19, _S1796, true);
                if(!_S1822)
                {
                    valid_3 = true;
                    going_0 = false;
                }
                else
                {
                    going_0 = mirror_0;
                }
                fromGlass_1 = true;
                share_19 = _S1817;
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
                share_19 = _S1803;
            }
            reached_1 = _S1787;
            fromGlass_3 = fromGlass_1;
            lobeIt_0 = requestIt_0;
            _S1803 = share_19;
            uint _S1814 = queryIt_1 + 1U;
            going_1 = going_0;
            mirroring_2 = mirroring_0;
            mirrorOrigin_1 = light_45;
            mirrorDirection_1 = mirrorDirection_2;
            mirror_1 = reached_0;
            hit_17 = _S1806;
            mirrorWeight_1 = mirrorWeight_2;
            queryIt_1 = _S1814;
        }
        requests_0[int(1)] = _S1801;
        if(reached_0)
        {
            if(mirror_0)
            {
                light_44 = mirrorOrigin_1;
            }
            else
            {
                light_44 = _S1794.origin_13;
            }
            if(mirror_0)
            {
                direction_40 = mirrorDirection_1;
            }
            else
            {
                direction_40 = _S1794.direction_27;
            }
            float3 seen_15;
            bool _S1823 = !mirror_0;
            if(_S1823)
            {
                _S1787 = _S1798;
            }
            else
            {
                _S1787 = false;
            }
            if(_S1787)
            {
                _S1788 = lobeCount_2 == 1U;
            }
            else
            {
                _S1788 = false;
            }
            if(_S1788)
            {
                _S1789 = BvhHitSomething_0(hit_16);
            }
            else
            {
                _S1789 = false;
            }
            if(_S1789)
            {
                _S1790 = !hit_16.capped_0;
            }
            else
            {
                _S1790 = false;
            }
            if(_S1790)
            {
                bool _S1824 = TracedScreenSeen_0(light_44 + direction_40 * hit_16.t_0, hit_16.normal_2, direction_40, (hit_16.flags_3) >> 8U, seen_15);
                _S1791 = _S1824;
            }
            else
            {
                _S1791 = false;
            }
            if(_S1791)
            {
                valid_3 = true;
                if(moving_11)
                {
                    fromGlass_1 = true;
                }
                else
                {
                    fromGlass_1 = hit_16.moves_0;
                }
                moving_11 = fromGlass_1;
                light_45 = light_46 + _S1794.throughput_0 * seen_15;
                lobeCount_0 = lobeCount_2;
            }
            else
            {
                if(_S1823)
                {
                    _S1795.width_3 = _S1795.width_3 + _S1795.spread_13 * _S1803;
                }
                float shadedT_0;
                bool shadedValid_0;
                bool shadedMoving_0;
                TracedCone_0 _S1825;
                if(mirror_0)
                {
                    _S1825 = mirrorCone_0;
                }
                else
                {
                    _S1825 = _S1795;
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
                float3 radiance_10 = TracedShade_0(hit_16, light_44, direction_40, _S1825, share_19, fromGlass_1, shadedT_0, shadedValid_0, shadedMoving_0, requests_0[int(1)]);
                if(moving_11)
                {
                    _S1792 = true;
                }
                else
                {
                    _S1792 = shadedMoving_0;
                }
                moving_11 = _S1792;
                if(mirror_0)
                {
                    if(shadedValid_0)
                    {
                        light_45 = mirrorWeight_1 * radiance_10;
                    }
                    else
                    {
                        light_45 = _S1797;
                    }
                    float3 light_47 = light_46 + light_45;
                    if(requests_0[int(1)].wanted_0)
                    {
                        _S1793 = shadedValid_0;
                    }
                    else
                    {
                        _S1793 = false;
                    }
                    requests_0[int(1)].wanted_0 = _S1793;
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * mirrorWeight_1;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * mirrorWeight_1;
                    gTracedHitEmission_0 = _S1797;
                    gTracedHitEmitter_0 = false;
                    light_45 = light_47;
                    lobeCount_0 = lobeCount_2;
                }
                else
                {
                    valid_3 = shadedValid_0;
                    float3 light_48 = light_46 + _S1794.throughput_0 * radiance_10;
                    gTracedHitEmission_0 = gTracedHitEmission_0 * _S1794.throughput_0;
                    if(PathSamples_0())
                    {
                        _S1793 = requests_0[int(1)].wanted_0;
                    }
                    else
                    {
                        _S1793 = false;
                    }
                    if(_S1793)
                    {
                        going_0 = (Luminance_0(requests_0[int(1)].specular_2)) >= 0.10000000149011612f;
                    }
                    else
                    {
                        going_0 = false;
                    }
                    if(going_0)
                    {
                        TracedLobe_0 last_7;
                        last_7.position_42 = requests_0[int(1)].position_43;
                        last_7.geometryNormal_10 = requests_0[int(1)].nearNormal_0;
                        last_7.normal_32 = requests_0[int(1)].normal_33;
                        last_7.view_36 = - requests_0[int(1)].direction_25;
                        last_7.alpha_1 = max(requests_0[int(1)].roughness_20 * requests_0[int(1)].roughness_20, 0.0010000000474974513f);
                        last_7.push_0 = requests_0[int(1)].nearBias_0;
                        last_7.through_7 = requests_0[int(1)].specular_2 * _S1794.throughput_0;
                        last_7.direction_24 = requests_0[int(1)].direction_25;
                        last_7.drawn_2 = false;
                        lobes_0[lobeCount_2] = last_7;
                        lobeCount_0 = lobeCount_2 + 1U;
                    }
                    else
                    {
                        lobeCount_0 = lobeCount_2;
                    }
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * _S1794.throughput_0;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * _S1794.throughput_0;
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
            TracedIndirect_0(request_1.position_43, request_1.normal_33, request_1.direction_25, request_1.roughness_20, request_1.nearNormal_0, request_1.nearBias_0, request_1.width_4, indirect_4, specularRadiance_1);
            light_44 = light_44 + (request_1.diffuse_1 * indirect_4 + request_1.specular_2 * specularRadiance_1);
            requestIt_0 = requestIt_0 + 1U;
        }
        requests_0[int(0)] = _S1801;
        if(!GlassReflectionsOn_0())
        {
            _S1787 = true;
        }
        else
        {
            _S1787 = !reached_0;
        }
        if(_S1787)
        {
            _S1788 = true;
        }
        else
        {
            _S1788 = !mirror_0;
        }
        if(_S1788)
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
        _S1802 = _S1803;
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
        TracedLobe_0 at_40 = lobes_0[bounceIt_0];
        if(lobes_0[bounceIt_0].drawn_2)
        {
            going_1 = any((at_40.through_7) > 0.0f);
        }
        else
        {
            going_1 = false;
        }
        if(going_1)
        {
            float3 _S1826 = TracedLobeLights_0(at_40);
            light_45 = light_45 + _S1826;
        }
        bounceIt_0 = bounceIt_0 + 1U;
    }
    highlights_0 = _S1797;
    own_0 = _S1797;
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
                float lobeDensity_0 = TracedGlossyDensity_0(lobes_0[lastDrawn_0].normal_32, lobes_0[lastDrawn_0].view_36, lobes_0[lastDrawn_0].alpha_1, lobes_0[lastDrawn_0].direction_24);
                float _S1827 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_42, lobes_0[lastDrawn_0].normal_32, gTracedHitPoint_0);
                if(_S1827 > 0.0f)
                {
                    _S1802 = lobeDensity_0 / _S1827;
                }
                else
                {
                    _S1802 = 1.0f;
                }
                share_19 = _S1802;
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
            TracedLobe_0 at_41 = lobes_0[lobeIt_0];
            if(!any((lobes_0[lobeIt_0].through_7) > 0.0f))
            {
                lobeIt_0 = lobeIt_0 + 1U;
                continue;
            }
            float _S1828 = at_41.push_0;
            float3 _S1829 = TracedGlossyEmitters_0(at_41.position_42, at_41.geometryNormal_10, at_41.normal_32, at_41.view_36, at_41.alpha_1, at_41.push_0, _S1828 * _S1828, take_2 * at_41.through_7, least_4, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_41.drawn_2);
            float3 sampled_2 = at_41.through_7 * _S1829;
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

void AerialPerspectiveBetween_0(float near_1, float far_7, out float3 light_50, out float3 transmittance_2)
{
    float3 _S1830 = (float3)0.0f;
    light_50 = _S1830;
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
    AerialPerspectiveAt_0(frameIndex_21, int(0), local_8, gShadingViewId_0, far_7, farLight_0, farTransmittance_0);
    float3 _S1831 = (float3)9.99999997475242708e-07f;
    transmittance_2 = farTransmittance_0 / max(nearTransmittance_1, _S1831);
    light_50 = max(farLight_0 - nearLight_0, _S1830) / max(nearTransmittance_1, _S1831);
    return;
}

void TracedFragmentRays_0(float3 position_91, float3 geometryNormal_19, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_51[int(5)])
{
    TracedCone_0 _S1832 = TracedPixelCone_0(position_91);
    float3 eye_1 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S1833 = distance(eye_1, position_91);
    float _S1834 = 9.9999997473787516e-05f * _S1833;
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
        uint _S1835 = rayIt_1;
        light_51[_S1835] = (float4)0.0f;
        if(traced_2[rayIt_1])
        {
            bool refraction_0 = rayIt_1 >= 2U;
            GlassPath_0 path_3;
            float3 _S1836;
            if(refraction_0)
            {
                _S1836 = directions_0[rayIt_1];
            }
            else
            {
                _S1836 = TracedAboveGeometry_0(directions_0[rayIt_1], geometryNormal_19);
            }
            path_3.direction_27 = _S1836;
            float _S1837;
            if(refraction_0)
            {
                _S1837 = 1.0f;
            }
            else
            {
                _S1837 = 1.5f;
            }
            float _S1838 = max(_S1837 * _S1832.width_3, _S1834);
            bool _S1839;
            if(refraction_0)
            {
                _S1839 = volume_1;
            }
            else
            {
                _S1839 = false;
            }
            float push_3;
            if(_S1839)
            {
                push_3 = GlassRounding_0(position_91, eye_1);
            }
            else
            {
                push_3 = _S1838;
            }
            float3 _S1840;
            if(refraction_0)
            {
                _S1840 = path_3.direction_27;
            }
            else
            {
                _S1840 = geometryNormal_19;
            }
            path_3.origin_13 = position_91 + _S1840 * push_3;
            float3 _S1841 = (float3)1.0f;
            path_3.throughput_0 = _S1841;
            bool _S1842;
            if(refraction_0)
            {
                _S1842 = volume_1;
            }
            else
            {
                _S1842 = false;
            }
            path_3.inside_2 = _S1842;
            float3 _S1843;
            if(_S1842)
            {
                _S1843 = attenuationColor_3;
            }
            else
            {
                _S1843 = _S1841;
            }
            path_3.attenuationColor_2 = _S1843;
            float _S1844;
            if(path_3.inside_2)
            {
                _S1844 = attenuationDistance_2;
            }
            else
            {
                _S1844 = 0.0f;
            }
            path_3.attenuationDistance_1 = _S1844;
            float t_10;
            bool valid_4;
            bool moving_12;
            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S1845 = path_3;
            float _S1846;
            if(refraction_0)
            {
                _S1846 = push_3;
            }
            else
            {
                _S1846 = 0.0f;
            }
            uint _S1847;
            if(refraction_0)
            {
                _S1847 = GlassSurfaceCount_0();
            }
            else
            {
                _S1847 = 3U;
            }
            bool _S1848 = !refraction_0;
            float3 radiance_11 = TracedPath_0(_S1845, _S1832, _S1846, 0.0f, _S1847 + MetalBounceCount_0(_S1848), _S1848, TracedLobeNone_0(), _S1841, 0.0f, t_10, valid_4, moving_12, highlights_1, own_1);
            float3 radiance_12 = radiance_11 + highlights_1;
            bool _S1849;
            if(valid_4)
            {
                _S1849 = t_10 < 60000.0f;
            }
            else
            {
                _S1849 = false;
            }
            float3 radiance_13;
            if(_S1849)
            {
                float3 airLight_4;
                float3 airTransmittance_2;
                AerialPerspectiveBetween_0(_S1833, _S1833 + t_10, airLight_4, airTransmittance_2);
                radiance_13 = radiance_12 * airTransmittance_2 + airLight_4;
            }
            else
            {
                radiance_13 = radiance_12;
            }
            float _S1850;
            if(valid_4)
            {
                _S1850 = 1.0f;
            }
            else
            {
                _S1850 = 0.0f;
            }
            light_51[_S1835] = float4(radiance_13, _S1850);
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
    uint _S1851;
    if(dispersion_0)
    {
        _S1851 = 1U;
    }
    else
    {
        _S1851 = 0U;
    }
    float4 green_0 = traced_3[2U + _S1851];
    if(dispersion_0)
    {
        _S1851 = 2U;
    }
    else
    {
        _S1851 = 0U;
    }
    float4 blue_0 = traced_3[2U + _S1851];
    bool _S1852;
    if(share_20 <= 0.0f)
    {
        _S1852 = true;
    }
    else
    {
        _S1852 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;
    }
    if(_S1852)
    {
        return;
    }
    float3 light_52 = float3(red_0.x, green_0.y, blue_0.z);
    StructuredBuffer<ViewData_0 > _S1853 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S1854 = gShadingViewId_0;
    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {
        _S1852 = (_S1853[_S1854].previousEyePosition_0.w) > 1.5f;
    }
    else
    {
        _S1852 = false;
    }
    float3 light_53;
    float count_10;
    if(_S1852)
    {
        float4 kept_21 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1855 = kept_21.w;
        if(_S1855 >= 1.0f)
        {
            float count_11 = min(_S1855, 127.0f) + 1.0f;
            light_53 = lerp(kept_21.xyz, light_52, (float3)(1.0f / count_11));
            count_10 = count_11;
        }
        else
        {
            light_53 = light_52;
            count_10 = 1.0f;
        }
    }
    else
    {
        light_53 = light_52;
        count_10 = 1.0f;
    }
    gFragmentGlass_0 = float4(light_53, count_10);
    if(count_10 > 1.0f)
    {
        float3 _S1856 = light_53 * count_10 * 9.0f;
        float _S1857 = count_10 * 9.0f;
        int y_5 = int(-2);
        float3 sum_7 = _S1856;
        float weights_13 = _S1857;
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
                    _S1852 = y_5 == int(0);
                }
                else
                {
                    _S1852 = false;
                }
                if(_S1852)
                {
                    x_8 = x_8 + int(1);
                    continue;
                }
                float4 beside_2 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0) + int2(x_8, y_5), int(0)));
                float weight_16 = beside_2.w * float((int(3) - abs(x_8)) * (int(3) - abs(y_5)));
                float weights_15 = weights_14 + weight_16;
                sum_8 = sum_8 + weight_16 * beside_2.xyz;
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

float3 TransmittedLight_0(float3 normal_78, float3 view_51, float3 position_92, float roughness_31, float ior_7, float thickness_6, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{
    float3 ray_7 = TransmittedRay_0(normal_78, view_51, ior_7);
    StructuredBuffer<ViewData_0 > _S1858 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    float2 local_9;
    float _S1859 = TransmittedInView_0(position_92 + ray_7 * thickness_6, gPushConstants_0.frameIndex_0, viewId_7, local_9);
    uint width_9;
    uint height_5;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_9, height_5, levels_1);
    float4 behind_3 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1858[viewId_7].viewport_0.xy + saturate(local_9) * _S1858[viewId_7].viewport_0.zw) / float2(float(width_9), float(height_5)), log2(float(width_9)) * roughness_31 * saturate(ior_7 * 2.0f - 2.0f));
    uint _S1860 = gPushConstants_0.frameIndex_0;
    float3 seen_16 = TransmissionDecompress_0(behind_3.xyz, _S1858[viewId_7].exposure_1);
    bool _S1861;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        _S1861 = (behind_3.w) > 0.0f;
    }
    else
    {
        _S1861 = false;
    }
    float3 seen_17;
    if(_S1861)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;
        AerialPerspectiveAt_0(_S1860, int(0), saturate(local_9), viewId_7, distance(_S1858[viewId_7].eyePosition_0.xyz, position_92), toHereLight_0, toHereTransmittance_0);
        seen_17 = max(seen_16 - behind_3.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);
    }
    else
    {
        seen_17 = seen_16;
    }
    float3 _S1862 = EnvironmentRadiance_1(int(0), ray_7, roughness_31);
    float3 fogLight_5;
    float3 fogTransmittance_4;
    FogToSkyFrom_0(_S1860, int(0), ray_7, position_92, roughness_31, fogLight_5, fogTransmittance_4);
    float3 _S1863 = _S1862 * fogTransmittance_4 + fogLight_5;
    float3 water_4;
    bool _S1864 = EnvironmentUnderWater_0(int(0), position_92, ray_7, water_4);
    float3 environment_0;
    if(_S1864)
    {
        environment_0 = water_4;
    }
    else
    {
        environment_0 = _S1863;
    }
    float3 seen_18 = seen_17 + (1.0f - behind_3.w) * environment_0;
    float3 absorbed_0;
    if(attenuationDistance_3 > 0.0f)
    {
        absorbed_0 = pow(max(attenuationColor_4, (float3)9.99999997475242708e-07f), (float3)(thickness_6 / attenuationDistance_3));
    }
    else
    {
        absorbed_0 = (float3)1.0f;
    }
    float3 _S1865 = (float3)_S1859;
    float3 _S1866 = lerp(environment_0, seen_18, _S1865) * absorbed_0;
    float3 light_54;
    if((traced_4.w) > 0.0f)
    {
        float3 _S1867 = traced_4.xyz;
        light_54 = lerp(lerp(_S1867, seen_18 * absorbed_0, _S1865), _S1867, (float3)TransmittedTracedShare_0(roughness_31, ior_7));
    }
    else
    {
        light_54 = _S1866;
    }
    return light_54;
}

uint DebugViewGi_0(uint debugView_3)
{
    bool _S1868;
    if(debugView_3 >= 16U)
    {
        _S1868 = debugView_3 < 31U;
    }
    else
    {
        _S1868 = false;
    }
    uint _S1869;
    if(_S1868)
    {
        _S1869 = debugView_3 - 16U + 1U;
    }
    else
    {
        _S1869 = 0U;
    }
    return _S1869;
}

uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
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

GiSample_0 GiSampleAt_1(float3 position_93, float3 normal_79, GiSeen_0 seen_19)
{
    return GiSampleAt_0(position_93, normal_79, normal_79 * 1.5f, seen_19);
}

float3 GiClipDebug_0(float3 position_94, float3 normal_80, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    uint clipCount_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    float3 _S1870 = (float3)0.0f;
    uint finest_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_13 = 0U;
    float remaining_9 = 1.0f;
    float3 color_17 = _S1870;
    for(;;)
    {
        bool _S1871;
        if(clipIt_13 < clipCount_3)
        {
            _S1871 = remaining_9 > 0.0f;
        }
        else
        {
            _S1871 = false;
        }
        if(_S1871)
        {
        }
        else
        {
            break;
        }
        GiClipView_0 clip_37 = GiClipViewAt_0(clipIt_13);
        float weight_17 = GiClipWeight_0(clip_37, position_94);
        if(weight_17 <= 0.0f)
        {
            clipIt_13 = clipIt_13 + 1U;
            continue;
        }
        uint finest_2;
        if(finest_1 == clipCount_3)
        {
            finest_2 = clipIt_13;
        }
        else
        {
            finest_2 = finest_1;
        }
        float3 color_18 = color_17 + remaining_9 * weight_17 * DebugClipColor_0(clip_37.level_1);
        float remaining_10 = remaining_9 * (1.0f - weight_17);
        finest_1 = finest_2;
        remaining_9 = remaining_10;
        color_17 = color_18;
        clipIt_13 = clipIt_13 + 1U;
    }
    if(!grid_0)
    {
        if(finest_1 == clipCount_3)
        {
            color_17 = (float3)0.019999999552965164f;
        }
        return color_17;
    }
    GiSample_0 sample_15 = GiSampleAt_1(position_94, normal_80, GiSeenNone_0());
    float3 irradiance_4;
    if(sample_15.valid_1)
    {
        irradiance_4 = GiEvaluate_0(sample_15, normal_80);
    }
    else
    {
        irradiance_4 = (float3)-1.0f;
    }
    if(finest_1 == clipCount_3)
    {
        return irradiance_4;
    }
    GiClipView_0 clip_38 = GiClipViewAt_0(finest_1);
    float3 coordinate_11 = (position_94 - clip_38.volumeOrigin_1.xyz) / clip_38.volumeOrigin_1.w;
    float3 across_12 = step(abs(normal_80), (float3)0.89999997615814209f);
    bool onVoxel_0 = any(select((abs(frac(coordinate_11 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_12, _S1870) > 0.0f);
    float3 _S1872 = max(irradiance_4, _S1870);
    if(any(select((abs(frac(coordinate_11 / clip_38.probeSpacing_0) - 0.5f) * clip_38.probeSpacing_0) < 0.079999998211860657f, across_12, _S1870) > 0.0f))
    {
        return (float3)1.0f;
    }
    if(onVoxel_0)
    {
        return lerp(_S1872, DebugClipColor_0(GiClipViewAt_0(finest_1).level_1), (float3)0.60000002384185791f);
    }
    return irradiance_4;
}

int3 GiProbeBase_0(GiData_0 gi_29, float3 position_95, out float3 fraction_0)
{
    float3 coordinate_12 = (position_95 - gi_29.probeOrigin_0.xyz) / gi_29.probeOrigin_0.w - 0.5f;
    int3 _S1873 = int3(floor(coordinate_12));
    fraction_0 = coordinate_12 - float3(_S1873);
    return _S1873;
}

uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}

float3 GiProbesDebug_0(float3 position_96, float3 normal_81)
{
    uint _S1874 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;
    uint clipIt_14 = 0U;
    for(;;)
    {
        if(clipIt_14 < _S1874)
        {
        }
        else
        {
            break;
        }
        GiData_0 gi_30 = GiClip_0(clipIt_14);
        float3 coordinate_13 = GiVoxelCoordinate_0(gi_30, position_96, 0U);
        bool _S1875;
        if(any(coordinate_13 < 0.0f))
        {
            _S1875 = true;
        }
        else
        {
            _S1875 = any(coordinate_13 >= float3(GiLevelSize_0(gi_30, 0U)));
        }
        if(_S1875)
        {
            clipIt_14 = clipIt_14 + 1U;
            continue;
        }
        float3 fraction_1;
        int3 _S1876 = GiProbeBase_0(gi_30, position_96, fraction_1);
        float3 _S1877 = normal_81 * normal_81;
        float3 _S1878 = (float3)0.0f;
        uint cornerIt_10 = 0U;
        float3 result_20 = _S1878;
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
            uint first_15 = (gi_30.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1876 + offset_11, (int3)int(0), int3(gi_30.probeSize_0.xyz) - int(1))), gi_30.probeSize_0)) * 6U;
            float _S1879 = _S1877.x;
            float3 _S1880;
            if((normal_81.x) >= 0.0f)
            {
                _S1880 = gSetModelInstances_gGiIrradiance_0[first_15].xyz;
            }
            else
            {
                _S1880 = gSetModelInstances_gGiIrradiance_0[first_15 + 1U].xyz;
            }
            float3 _S1881 = _S1879 * _S1880;
            float _S1882 = _S1877.y;
            float3 _S1883;
            if((normal_81.y) >= 0.0f)
            {
                _S1883 = gSetModelInstances_gGiIrradiance_0[first_15 + 2U].xyz;
            }
            else
            {
                _S1883 = gSetModelInstances_gGiIrradiance_0[first_15 + 3U].xyz;
            }
            float3 _S1884 = _S1881 + _S1882 * _S1883;
            float _S1885 = _S1877.z;
            float3 _S1886;
            if((normal_81.z) >= 0.0f)
            {
                _S1886 = gSetModelInstances_gGiIrradiance_0[first_15 + 4U].xyz;
            }
            else
            {
                _S1886 = gSetModelInstances_gGiIrradiance_0[first_15 + 5U].xyz;
            }
            float3 result_21 = result_20 + weights_16.x * weights_16.y * weights_16.z * max(_S1884 + _S1885 * _S1886, _S1878);
            cornerIt_10 = cornerIt_10 + 1U;
            result_20 = result_21;
        }
        return result_20;
    }
    return (float3)-1.0f;
}

int3 GiWorldCellOf_0(float3 position_97, uint level_23)
{
    return int3(floor(position_97 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_23))));
}

float3 GiWorldIrradiance_0(float3 position_98, float3 normal_82, float distance_12)
{
    uint frameIndex_22 = gPushConstants_0.frameIndex_0;
    bool _S1887;
    if(Skipped_0(4U))
    {
        _S1887 = true;
    }
    else
    {
        _S1887 = (gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldOn_0) == 0U;
    }
    if(_S1887)
    {
        return (float3)-1.0f;
    }
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0;
    uint _S1888 = GiWorldBucket_0(normal_82);
    uint levelIt_1 = uint(clamp(floor(log2(max(distance_12 / 64.0f, gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldCellSide_0) / gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldCellSide_0)), 0.0f, float(gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0 - 1U)));
    for(;;)
    {
        if(levelIt_1 < levelCount_2)
        {
        }
        else
        {
            break;
        }
        uint cell_12 = GiWorldFind_0(GiWorldCellOf_0(position_98, levelIt_1), levelIt_1, _S1888, false);
        if(cell_12 == 4294967295U)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        uint count_12 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)] == 0U)
        {
            _S1887 = true;
        }
        else
        {
            if(count_12 < 16U)
            {
                _S1887 = (levelIt_1 + 1U) < levelCount_2;
            }
            else
            {
                _S1887 = false;
            }
        }
        if(_S1887)
        {
            levelIt_1 = levelIt_1 + 1U;
            continue;
        }
        float3  faces_6[int(6)];
        GiWorldLoadFaces_0(cell_12, faces_6, 16U);
        float3 w_3 = normal_82 * normal_82;
        float3 x_9;
        if((normal_82.x) >= 0.0f)
        {
            x_9 = faces_6[int(0)];
        }
        else
        {
            x_9 = faces_6[int(1)];
        }
        float3 y_6;
        if((normal_82.y) >= 0.0f)
        {
            y_6 = faces_6[int(2)];
        }
        else
        {
            y_6 = faces_6[int(3)];
        }
        float3 z_6;
        if((normal_82.z) >= 0.0f)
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
    GiSeen_0 _S1889;
    if(gFragmentGiSides_0)
    {
        _S1889 = GiSeenPixel_0(gFragmentPixel_0);
    }
    else
    {
        _S1889 = GiSeenNone_0();
    }
    return _S1889;
}

GiSample_0 GiSampleSurface_1(float3 position_99, float3 normal_83, float3 view_52, GiSeen_0 seen_21, bool retry_1)
{
    bool moving_13;
    GiSample_0 _S1890 = GiSampleSurface_0(position_99, normal_83, view_52, seen_21, retry_1, moving_13, true);
    return _S1890;
}

GiVoxel_0 GiVoxelAt_0(GiData_0 gi_31, uint3 voxel_20)
{
    return gSetModelInstances_gGiVoxels_0[gi_31.voxelFirst_0 + GiVoxelIndex_0(voxel_20, GiLevelSize_0(gi_31, 0U))];
}

float4 GiRadianceAt_0(GiData_0 gi_32, int3 voxel_21)
{
    uint3 size_18 = GiLevelSize_0(gi_32, 0U);
    if(!GiInside_0(voxel_21, size_18))
    {
        return (float4)0.0f;
    }
    return GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[gi_32.voxelFirst_0 + GiVoxelIndex_0(uint3(voxel_21), size_18)]);
}

float3 GiVoxelDebug_0(GiData_0 gi_33, float3 position_100, float3 normal_84, uint debug_1)
{
    float _S1891;
    if(debug_1 == 4U)
    {
        _S1891 = 1.0f;
    }
    else
    {
        _S1891 = -1.0f;
    }
    float t_11 = 0.25f;
    for(;;)
    {
        if(t_11 <= 1.75f)
        {
        }
        else
        {
            break;
        }
        int3 _S1892 = int3(floor(GiVoxelCoordinate_0(gi_33, position_100 + normal_84 * (_S1891 * t_11 * gi_33.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1892, GiLevelSize_0(gi_33, 0U)))
        {
            return float3(0.0f, 1.0f, 1.0f);
        }
        GiVoxel_0 found_9 = GiVoxelAt_0(gi_33, uint3(_S1892));
        if(((found_9.albedo_0) >> int(24)) == 0U)
        {
            t_11 = t_11 + 0.5f;
            continue;
        }
        if(debug_1 == 5U)
        {
            return GiUnpackRgba8_0(found_9.albedo_0).xyz;
        }
        return GiRadianceAt_0(gi_33, _S1892).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}

GiSample_0 GiSampleClip_1(GiClipView_0 gi_34, float3 position_101, float3 normal_85, float3 bias_8)
{
    return GiSampleClip_0(gi_34, position_101, normal_85, bias_8, false, GiSeenNone_0());
}

float3 GiIrradianceResolved_0(GiData_0 gi_35, float3 position_102, float3 normal_86, bool weightOnly_0)
{
    GiSample_0 sample_16 = GiSampleClip_1(GiClipViewAt_0(gi_35.clip_0), position_102, normal_86, normal_86 * 1.5f);
    if(weightOnly_0)
    {
        return (float3)sample_16.last_2.w;
    }
    float3 _S1893;
    if(sample_16.valid_1)
    {
        _S1893 = GiEvaluate_0(sample_16, normal_86);
    }
    else
    {
        _S1893 = (float3)-1.0f;
    }
    return _S1893;
}

float3 GiIrradianceAt_0(GiData_0 gi_36, float3 position_103, float3 normal_87, uint debug_2)
{
    bool _S1894;
    if(debug_2 >= 3U)
    {
        _S1894 = debug_2 <= 5U;
    }
    else
    {
        _S1894 = false;
    }
    if(_S1894)
    {
        return GiVoxelDebug_0(gi_36, position_103, normal_87, debug_2);
    }
    return GiIrradianceResolved_0(gi_36, position_103, normal_87, debug_2 == 2U);
}

float3 GiIrradiance_0(float3 position_104, float3 normal_88, uint debug_3, float3 view_53)
{
    bool _S1895;
    if(debug_3 == 7U)
    {
        _S1895 = true;
    }
    else
    {
        _S1895 = debug_3 == 8U;
    }
    if(_S1895)
    {
        return GiClipDebug_0(position_104, normal_88, debug_3 == 8U);
    }
    if(debug_3 == 12U)
    {
        return GiProbesDebug_0(position_104, normal_88);
    }
    if(debug_3 == 15U)
    {
        float3 _S1896 = GiWorldIrradiance_0(position_104, normal_88, length(position_104 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));
        return _S1896;
    }
    if(debug_3 < 2U)
    {
        _S1895 = true;
    }
    else
    {
        _S1895 = debug_3 > 5U;
    }
    float3 result_22;
    if(_S1895)
    {
        GiSample_0 sample_17;
        if(any(view_53 != 0.0f))
        {
            GiSample_0 _S1897 = GiSampleSurface_1(position_104, normal_88, view_53, GiSeenFragment_0(), true);
            sample_17 = _S1897;
        }
        else
        {
            sample_17 = GiSampleAt_1(position_104, normal_88, GiSeenNone_0());
        }
        if(sample_17.valid_1)
        {
            result_22 = GiEvaluate_0(sample_17, normal_88);
        }
        else
        {
            result_22 = (float3)-1.0f;
        }
        return result_22;
    }
    GiData_0 gi_37 = GiClip_0(0U);
    if((gi_37.enabled_1) == 0U)
    {
        return (float3)-1.0f;
    }
    float3 _S1898 = (float3)0.0f;
    uint clipIt_15 = 0U;
    float remaining_11 = 1.0f;
    result_22 = _S1898;
    float covered_5 = 0.0f;
    for(;;)
    {
        if(clipIt_15 < (gi_37.clipCount_0))
        {
            _S1895 = remaining_11 > 0.0f;
        }
        else
        {
            _S1895 = false;
        }
        if(_S1895)
        {
        }
        else
        {
            break;
        }
        float weight_18 = GiClipWeight_0(GiClipViewAt_0(clipIt_15), position_104);
        if(weight_18 <= 0.0f)
        {
            clipIt_15 = clipIt_15 + 1U;
            continue;
        }
        GiData_0 _S1899;
        if(clipIt_15 == 0U)
        {
            _S1899 = gi_37;
        }
        else
        {
            _S1899 = GiClip_0(clipIt_15);
        }
        float3 value_5 = GiIrradianceAt_0(_S1899, position_104, normal_88, debug_3);
        bool _S1900;
        if(debug_3 >= 3U)
        {
            _S1900 = debug_3 <= 5U;
        }
        else
        {
            _S1900 = false;
        }
        if(_S1900)
        {
            return value_5;
        }
        float share_21 = remaining_11 * weight_18;
        float remaining_12 = remaining_11 - share_21;
        if(any(value_5 < 0.0f))
        {
            remaining_11 = remaining_12;
            clipIt_15 = clipIt_15 + 1U;
            continue;
        }
        float3 result_23 = result_22 + share_21 * value_5;
        float covered_6 = covered_5 + share_21;
        remaining_11 = remaining_12;
        result_22 = result_23;
        covered_5 = covered_6;
        clipIt_15 = clipIt_15 + 1U;
    }
    if(covered_5 > 0.0f)
    {
        result_22 = result_22 / covered_5;
    }
    else
    {
        result_22 = (float3)-1.0f;
    }
    return result_22;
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
    float _S1901;
    if(sample_18.valid_1)
    {
        float _S1902 = sample_18.last_2.w;
        if(moving_14)
        {
            _S1901 = 0.019999999552965164f;
        }
        else
        {
            _S1901 = 0.20000000298023224f;
        }
        _S1901 = saturate(_S1902 / _S1901);
    }
    else
    {
        _S1901 = 0.0f;
    }
    return _S1901;
}

float3 GiNearIrradiance_0(float4 near_2, float3 indirect_5, float trust_1)
{
    float _S1903 = near_2.w;
    bool _S1904;
    if(_S1903 < 0.0f)
    {
        _S1904 = true;
    }
    else
    {
        _S1904 = (indirect_5.x) < 0.0f;
    }
    if(_S1904)
    {
        return indirect_5;
    }
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {
        _S1904 = true;
    }
    else
    {
        _S1904 = show_0 == 3U;
    }
    if(_S1904)
    {
        _S1904 = true;
    }
    else
    {
        _S1904 = show_0 == 4U;
    }
    if(_S1904)
    {
        return near_2.xyz;
    }
    if(show_0 == 2U)
    {
        return (float3)pow(saturate(_S1903), 2.2000000476837158f);
    }
    return lerp(near_2.xyz, indirect_5, (float3)(pow(saturate(_S1903), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_1));
}

float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {
        return (float3)-1.0f;
    }
    float4 light_55 = gSetGlobalTextures_gTextures_0[47U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    float3 _S1905;
    if((light_55.w) >= 0.0f)
    {
        _S1905 = light_55.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));
    }
    else
    {
        _S1905 = (float3)-1.0f;
    }
    return _S1905;
}

float4 ReflectionPredictedIndirect_0(GiSample_0 gi_38, float3 indirect_6, float seen_22, float giTrust_0, float share_22, float3 direction_41)
{
    float4 _S1906;
    if((indirect_6.x) >= 0.0f)
    {
        _S1906 = float4(lerp(indirect_6, GiEvaluate_0(gi_38, direction_41), (float3)giTrust_0) * share_22, seen_22 * (1.0f - share_22));
    }
    else
    {
        _S1906 = float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    return _S1906;
}

float3 ReflectionPredictedFrom_0(float3 environmentPart_0, float4 indirectPart_0)
{
    float _S1907 = indirectPart_0.w;
    float3 _S1908;
    if(_S1907 >= 0.0f)
    {
        _S1908 = environmentPart_0 * _S1907 + indirectPart_0.xyz;
    }
    else
    {
        _S1908 = environmentPart_0;
    }
    return _S1908;
}

uint ReflectionStride_0()
{
    return 1U << (((gPushConstants_0.traced_0) >> 7U) & 3U);
}

float3 OceanSeenNormal_0(Surface_0 surface_20, float3 view_54)
{
    float nDotV_5 = dot(surface_20.normal_27, view_54);
    float3 flat_3 = view_54 - nDotV_5 * surface_20.normal_27;
    float flatLength_0 = length(flat_3);
    if(flatLength_0 < 9.9999997473787516e-05f)
    {
        return surface_20.normal_27;
    }
    float3 toward_3 = flat_3 / flatLength_0;
    float _S1909 = surface_20.roughness_11;
    float _S1910 = max(_S1909 * _S1909, 0.0010000000474974513f);
    float _S1911 = surface_20.anisotropy_2;
    float alphaT_4 = lerp(_S1910, 1.0f, _S1911 * _S1911);
    float cosine_16 = dot(toward_3, surface_20.anisotropyT_0);
    return normalize(surface_20.normal_27 + OceanSeenSlope_0(sqrt(0.5f * lerp(_S1910 * _S1910, alphaT_4 * alphaT_4, cosine_16 * cosine_16)), max(nDotV_5, 0.0f) / flatLength_0) * toward_3);
}

float3 OceanSeen_0(float3 normal_89, float3 up_3, float3 view_55, out float seenUp_0)
{
    float nDotV_6 = saturate(dot(normal_89, view_55));
    float3 seen_23 = 0.746268630027771f * view_55 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - nDotV_6 * nDotV_6)) - 0.746268630027771f * nDotV_6) * normal_89;
    float _S1912 = dot(seen_23, up_3);
    seenUp_0 = _S1912;
    float3 seen_24;
    if(_S1912 < 0.0f)
    {
        float3 _S1913 = normalize(seen_23 - seenUp_0 * up_3);
        seenUp_0 = 0.0f;
        seen_24 = _S1913;
    }
    else
    {
        seen_24 = seen_23;
    }
    return seen_24;
}

float3 OceanWaterSkyAt_0(float3 pure_0, float3 many_0, float seenUp_1)
{
    float at_42 = saturate(seenUp_1) * 32.0f;
    uint _S1914 = min(uint(at_42), 31U);
    float3 parts_0 = lerp(kOceanWaterSky_0[_S1914], kOceanWaterSky_0[_S1914 + 1U], (float3)(at_42 - float(_S1914)));
    float _S1915 = parts_0.y;
    return _S1915 + pure_0 * (parts_0.x - _S1915) + many_0 * parts_0.z;
}

float3 OceanWaterSky_0(float3 pure_1, float3 many_1, float3 normal_90, float3 up_4, float3 view_56)
{
    float seenUp_2;
    float3 _S1916 = OceanSeen_0(normal_90, up_4, view_56, seenUp_2);
    return OceanWaterSkyAt_0(pure_1, many_1, seenUp_2);
}

uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S1917 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S1918 = (extent_3 + _S1917.stride_0 - 1U) / _S1917.stride_0;
    return _S1918;
}

float3 EmitterSpecular_0(Surface_0 surface_21, float3 view_57, float3 position_105)
{
    EmitterData_0 data_3 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S1919 = extent_4.x;
    uint _S1920 = _S1919 * extent_4.y;
    uint _S1921 = 49U + ((data_3.frame_0) & 1U);
    float _S1922 = distance(position_105, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);
    float _S1923 = max(0.0099999997764825821f * _S1922, 9.99999997475242708e-07f);
    float _S1924 = 0.0020000000949949026f * _S1922;
    Surface_0 specular_7 = surface_21;
    float3 _S1925 = (float3)0.0f;
    specular_7.diffuseColor_0 = _S1925;
    specular_7.sea_3 = 0.0f;
    float2 at_43 = float2(gFragmentPixel_0) / float(data_3.stride_0);
    int2 _S1926 = int2(floor(at_43));
    float2 _S1927 = at_43 - float2(_S1926);
    int corner_8 = int(0);
    float weights_17 = 0.0f;
    float3 total_8 = _S1925;
    for(;;)
    {
        if(corner_8 < int(4))
        {
        }
        else
        {
            break;
        }
        int _S1928 = corner_8 & int(1);
        int _S1929 = corner_8 >> int(1);
        int2 tap_4 = _S1926 + int2(_S1928, _S1929);
        bool _S1930;
        if(any(tap_4 < int(0)))
        {
            _S1930 = true;
        }
        else
        {
            _S1930 = any(tap_4 >= int2(extent_4));
        }
        if(_S1930)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float4 seen_25 = gSetGlobalTextures_gTextures_0[_S1921].Load(int3(tap_4, int(0)));
        float _S1931 = seen_25.w;
        if(_S1931 < 0.0f)
        {
            corner_8 = corner_8 + int(1);
            continue;
        }
        float similar_0 = exp(- abs(dot(seen_25.xyz - position_105, surface_21.geometryNormal_7)) / _S1923) * pow(saturate(dot(EmitterUnpackNormal_0(_S1931), surface_21.geometryNormal_7)), 8.0f);
        float _S1932;
        if(_S1928 != int(0))
        {
            _S1932 = _S1927.x;
        }
        else
        {
            _S1932 = 1.0f - _S1927.x;
        }
        float _S1933;
        if(_S1929 != int(0))
        {
            _S1933 = _S1927.y;
        }
        else
        {
            _S1933 = 1.0f - _S1927.y;
        }
        float w_4 = _S1932 * _S1933 * similar_0;
        float weights_18 = weights_17 + w_4;
        uint index_15 = uint(tap_4.y) * _S1919 + uint(tap_4.x);
        uint4 light_56 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1920 + index_15];
        uint _S1934 = gSetModelInstances_gEmitterReservoirs_0[4U * _S1920 + index_15].w;
        if(_S1934 == 0U)
        {
            weights_17 = weights_18;
            corner_8 = corner_8 + int(1);
            continue;
        }
        uint _S1935 = 3U * _S1920 + index_15;
        EmitterPoint_0 point_16;
        point_16.position_61 = asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1935].xyz);
        point_16.normal_50 = EmitterUnpackNormal_0(asfloat(gSetModelInstances_gEmitterReservoirs_0[_S1935].w));
        point_16.emission_5 = asfloat(light_56.xyz);
        point_16.area_1 = 0.0f;
        point_16.doubleSided_0 = _S1934 == 2U;
        float3 toPoint_5;
        float distance_13;
        float geometry_7 = EmitterGeometry_0(position_105, surface_21.normal_27, point_16, _S1924 * _S1924, toPoint_5, distance_13);
        if(geometry_7 <= 0.0f)
        {
            weights_17 = weights_18;
            corner_8 = corner_8 + int(1);
            continue;
        }
        float3 total_9 = total_8 + w_4 * BaseLobe_0(specular_7, view_57, toPoint_5, dot(surface_21.normal_27, toPoint_5)) * point_16.emission_5 * geometry_7;
        weights_17 = weights_18;
        total_8 = total_9;
        corner_8 = corner_8 + int(1);
    }
    if(weights_17 > 9.9999997473787516e-05f)
    {
        total_8 = total_8 / weights_17;
    }
    else
    {
        total_8 = _S1925;
    }
    return total_8;
}

float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_2)
{
    return now_0;
}

float3 DebugHeat_0(float t_12)
{
    float _S1936 = saturate(t_12);
    float3 color_19;
    if(_S1936 < 0.20000000298023224f)
    {
        color_19 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S1936 / 0.20000000298023224f));
    }
    else
    {
        if(_S1936 < 0.40000000596046448f)
        {
            color_19 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S1936 - 0.20000000298023224f) / 0.20000000298023224f));
        }
        else
        {
            if(_S1936 < 0.60000002384185791f)
            {
                color_19 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S1936 - 0.40000000596046448f) / 0.20000000298023224f));
            }
            else
            {
                if(_S1936 < 0.80000001192092896f)
                {
                    color_19 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S1936 - 0.60000002384185791f) / 0.20000000298023224f));
                }
                else
                {
                    color_19 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S1936 - 0.80000001192092896f) / 0.20000000298023224f));
                }
            }
        }
    }
    return color_19 * color_19;
}

bool LightOutOfRange_0(uint lightIndex_14, float3 position_106)
{
    LightData_0 _S1937 = gSetModelInstances_gLights_0.Load(lightIndex_14);
    float3 offset_12 = _S1937.positionRange_0.xyz - position_106;
    float _S1938 = _S1937.positionRange_0.w;
    bool _S1939;
    if(_S1938 > 0.0f)
    {
        _S1939 = (dot(offset_12, offset_12)) >= (_S1938 * _S1938);
    }
    else
    {
        _S1939 = false;
    }
    return _S1939;
}

float SheenAlpha_0(float roughness_32)
{
    float _S1940 = max(roughness_32, 0.070000000298023224f);
    return _S1940 * _S1940;
}

float DistributionCharlie_0(float nDotH_4, float roughness_33)
{
    float alpha_8 = SheenAlpha_0(roughness_33);
    return (2.0f + 1.0f / alpha_8) * pow(max(1.0f - nDotH_4 * nDotH_4, 0.0f), 0.5f / alpha_8) / 6.2831854820251465f;
}

float SheenLambda_0(float cosine_17, float alpha_9)
{
    float _S1941 = 1.0f - alpha_9;
    float t_13 = _S1941 * _S1941;
    float a_9 = lerp(25.324499130249023f, 21.547300338745117f, t_13);
    float b_9 = lerp(3.324350118637085f, 3.8298699855804443f, t_13);
    float c_5 = lerp(0.16800999641418457f, 0.19822999835014343f, t_13);
    float d_17 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_13);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_13);
    bool _S1942 = cosine_17 < 0.5f;
    float x_10;
    if(_S1942)
    {
        x_10 = cosine_17;
    }
    else
    {
        x_10 = 0.5f;
    }
    float l_1 = a_9 / (1.0f + b_9 * pow(x_10, c_5)) + d_17 * x_10 + e_0;
    if(_S1942)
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
    float delta_2 = 133.33332824707031f * half2_1;
    float deltaNu_1 = pow(delta_2, -0.29174995422363281f);
    float _S1943 = 1.0f - delta_2;
    float _S1944 = -0.29174995422363281f * _S1943;
    float _S1945 = 1.0f - deltaNu_1;
    float back_2 = pow(133.33332824707031f, -0.29174995422363281f);
    return (_S1944 - _S1945 + (delta_2 * _S1945 - _S1944) / half2_1) / (12.566370964050293f * _S1943 * _S1943 * deltaNu_1) + (1.0f - back_2) / (6651.798828125f * back_2) * (3.0f * cosine_18 * cosine_18 - 1.0f);
}

float3 OceanWaterAngles_0(float3 pure_2, float3 many_2, float3 normal_91, float3 up_5, float3 view_58, float3 toLight_22)
{
    float upDotL_0 = saturate(dot(up_5, toLight_22));
    float seenUp_3;
    float3 seen_26 = OceanSeen_0(normal_91, up_5, view_58, seenUp_3);
    float underL_0 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_0 * upDotL_0));
    float cosine_19 = - dot(0.746268630027771f * toLight_22 + (underL_0 - 0.746268630027771f * upDotL_0) * up_5, seen_26);
    float particles_0 = OceanParticlePhase_0(cosine_19) / OceanParticlePhase_0(-1.0f);
    return 2.0f * (particles_0 + pure_2 * (OceanPurePhase_0(cosine_19) / OceanPurePhase_0(-1.0f) - particles_0) + many_2 * (1.0f - cosine_19 * cosine_19)) / (underL_0 + seenUp_3) * (1.0f - OceanFresnelIn_0(upDotL_0)) / 0.97888815402984619f;
}

float OceanParticlePhaseAt_0(float cosine_20)
{
    float _S1946 = min(cosine_20, cos(0.082199998199939728f));
    float half2_2 = 0.5f * (1.0f - _S1946);
    float delta_3 = 133.33332824707031f * half2_2;
    float deltaNu_2 = pow(delta_3, -0.29174995422363281f);
    float off_1 = 1.0f - delta_3;
    float first_16;
    if((abs(off_1)) < 0.019999999552965164f)
    {
        first_16 = (0.18843398988246918f - -0.86368715763092041f * off_1 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_1 / 6.0f) / half2_2) / (12.566370964050293f * deltaNu_2);
    }
    else
    {
        float _S1947 = -0.29174995422363281f * off_1;
        float _S1948 = 1.0f - deltaNu_2;
        first_16 = (_S1947 - _S1948 + (delta_3 * _S1948 - _S1947) / half2_2) / (12.566370964050293f * off_1 * off_1 * deltaNu_2);
    }
    float back_3 = pow(133.33332824707031f, -0.29174995422363281f);
    return first_16 + (1.0f - back_3) / (6651.798828125f * back_3) * (3.0f * _S1946 * _S1946 - 1.0f);
}

float3 OceanWaterLit_0(float3 pure_3, float3 many_3, float3 normal_92, float3 into_3, float3 view_59, float3 toLight_23, float deviation_0)
{
    float shares_1;
    float3 sum_9;
    float intoDotL_0 = dot(into_3, toLight_23);
    if(intoDotL_0 <= 0.0f)
    {
        return (float3)0.0f;
    }
    float3 flat_4 = toLight_23 - intoDotL_0 * into_3;
    float flatLength_1 = length(flat_4);
    bool _S1949;
    if(deviation_0 < 9.9999997473787516e-05f)
    {
        _S1949 = true;
    }
    else
    {
        _S1949 = flatLength_1 < 9.9999997473787516e-05f;
    }
    if(_S1949)
    {
        return OceanWaterAngles_0(pure_3, many_3, normal_92, into_3, view_59, toLight_23) * intoDotL_0;
    }
    float3 _S1950 = flat_4 / flatLength_1;
    float seenUp_4;
    float3 _S1951 = OceanSeen_0(normal_92, into_3, view_59, seenUp_4);
    float3 _S1952 = (float3)0.0f;
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                float3 facet_2 = normalize(into_3 - -2.8569700717926025f * deviation_0 * _S1950);
                float facetDotL_0 = dot(facet_2, toLight_23);
                if(facetDotL_0 <= 0.0f)
                {
                    shares_1 = 0.0f;
                    sum_9 = _S1952;
                    break;
                }
                float share_23 = 0.011257399804890156f * facetDotL_0 / dot(facet_2, into_3);
                float3 back_4 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_0 * facetDotL_0)) - 0.746268630027771f * facetDotL_0) * facet_2;
                float backUp_0 = dot(back_4, into_3);
                if(backUp_0 <= 0.0f)
                {
                    shares_1 = share_23;
                    sum_9 = _S1952;
                    break;
                }
                float cosine_21 = - dot(back_4, _S1951);
                float particles_1 = OceanParticlePhaseAt_0(cosine_21) / OceanParticlePhase_0(-1.0f);
                float3 _S1953 = share_23 * (2.0f * (particles_1 + pure_3 * (OceanPurePhase_0(cosine_21) / OceanPurePhase_0(-1.0f) - particles_1) + many_3 * (1.0f - cosine_21 * cosine_21))) / (backUp_0 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_0));
                shares_1 = share_23;
                sum_9 = _S1953;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_3 = normalize(into_3 - -1.3556262254714966f * deviation_0 * _S1950);
                float facetDotL_1 = dot(facet_3, toLight_23);
                if(facetDotL_1 <= 0.0f)
                {
                    break;
                }
                float share_24 = 0.22207589447498322f * facetDotL_1 / dot(facet_3, into_3);
                float shares_2 = shares_1 + share_24;
                float3 back_5 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_1 * facetDotL_1)) - 0.746268630027771f * facetDotL_1) * facet_3;
                float backUp_1 = dot(back_5, into_3);
                if(backUp_1 <= 0.0f)
                {
                    shares_1 = shares_2;
                    break;
                }
                float cosine_22 = - dot(back_5, _S1951);
                float particles_2 = OceanParticlePhaseAt_0(cosine_22) / OceanParticlePhase_0(-1.0f);
                float3 sum_10 = sum_9 + share_24 * (2.0f * (particles_2 + pure_3 * (OceanPurePhase_0(cosine_22) / OceanPurePhase_0(-1.0f) - particles_2) + many_3 * (1.0f - cosine_22 * cosine_22))) / (backUp_1 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_1));
                shares_1 = shares_2;
                sum_9 = sum_10;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_4 = normalize(into_3 - 0.0f * deviation_0 * _S1950);
                float facetDotL_2 = dot(facet_4, toLight_23);
                if(facetDotL_2 <= 0.0f)
                {
                    break;
                }
                float share_25 = 0.53333330154418945f * facetDotL_2 / dot(facet_4, into_3);
                float shares_3 = shares_1 + share_25;
                float3 back_6 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_2 * facetDotL_2)) - 0.746268630027771f * facetDotL_2) * facet_4;
                float backUp_2 = dot(back_6, into_3);
                if(backUp_2 <= 0.0f)
                {
                    shares_1 = shares_3;
                    break;
                }
                float cosine_23 = - dot(back_6, _S1951);
                float particles_3 = OceanParticlePhaseAt_0(cosine_23) / OceanParticlePhase_0(-1.0f);
                float3 sum_11 = sum_9 + share_25 * (2.0f * (particles_3 + pure_3 * (OceanPurePhase_0(cosine_23) / OceanPurePhase_0(-1.0f) - particles_3) + many_3 * (1.0f - cosine_23 * cosine_23))) / (backUp_2 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_2));
                shares_1 = shares_3;
                sum_9 = sum_11;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_5 = normalize(into_3 - 1.3556262254714966f * deviation_0 * _S1950);
                float facetDotL_3 = dot(facet_5, toLight_23);
                if(facetDotL_3 <= 0.0f)
                {
                    break;
                }
                float share_26 = 0.22207589447498322f * facetDotL_3 / dot(facet_5, into_3);
                float shares_4 = shares_1 + share_26;
                float3 back_7 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_3 * facetDotL_3)) - 0.746268630027771f * facetDotL_3) * facet_5;
                float backUp_3 = dot(back_7, into_3);
                if(backUp_3 <= 0.0f)
                {
                    shares_1 = shares_4;
                    break;
                }
                float cosine_24 = - dot(back_7, _S1951);
                float particles_4 = OceanParticlePhaseAt_0(cosine_24) / OceanParticlePhase_0(-1.0f);
                float3 sum_12 = sum_9 + share_26 * (2.0f * (particles_4 + pure_3 * (OceanPurePhase_0(cosine_24) / OceanPurePhase_0(-1.0f) - particles_4) + many_3 * (1.0f - cosine_24 * cosine_24))) / (backUp_3 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_3));
                shares_1 = shares_4;
                sum_9 = sum_12;
                break;
            }
            break;
        }
        for(;;)
        {
            for(;;)
            {
                float3 facet_6 = normalize(into_3 - 2.8569700717926025f * deviation_0 * _S1950);
                float facetDotL_4 = dot(facet_6, toLight_23);
                if(facetDotL_4 <= 0.0f)
                {
                    break;
                }
                float share_27 = 0.011257399804890156f * facetDotL_4 / dot(facet_6, into_3);
                float shares_5 = shares_1 + share_27;
                float3 back_8 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_4 * facetDotL_4)) - 0.746268630027771f * facetDotL_4) * facet_6;
                float backUp_4 = dot(back_8, into_3);
                if(backUp_4 <= 0.0f)
                {
                    shares_1 = shares_5;
                    break;
                }
                float cosine_25 = - dot(back_8, _S1951);
                float particles_5 = OceanParticlePhaseAt_0(cosine_25) / OceanParticlePhase_0(-1.0f);
                float3 sum_13 = sum_9 + share_27 * (2.0f * (particles_5 + pure_3 * (OceanPurePhase_0(cosine_25) / OceanPurePhase_0(-1.0f) - particles_5) + many_3 * (1.0f - cosine_25 * cosine_25))) / (backUp_4 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_4));
                shares_1 = shares_5;
                sum_9 = sum_13;
                break;
            }
            break;
        }
        break;
    }
    return sum_9 * (intoDotL_0 / (shares_1 * 0.97888815402984619f));
}

struct OceanSmooth_0
{
    float3 normal_93;
    float3 covariance_16;
};

OceanSmooth_0 OceanSmoothAt_0(uint _S1954, int _S1955, float2 _S1956, float _S1957)
{
    float4 _S1958;
    float4 slopes_16;
    float dxz_15;
    float3 _S1959;
    float3 _S1960;
    float3 _S1961;
    float3 _S1962;
    float4 _S1963 = (float4)0.0f;
    OceanWaves_0 _S1964 = gSetModelInstances_gOceanData_0[_S1954][_S1955].waves_0;
    float2 wind_3 = gSetModelInstances_gOceanData_0[_S1954][_S1955].waves_0.wind_0.xy;
    OceanSmooth_0 smooth_1;
    float4 _S1965 = gSetModelInstances_gOceanData_0[_S1954][_S1955].surface_0;
    float _S1966 = gSetModelInstances_gOceanData_0[_S1954][_S1955].surface_0.z;
    float _S1967 = gSetModelInstances_gOceanData_0[_S1954][_S1955].surface_0.w;
    float _S1968 = wind_3.x;
    float _S1969 = wind_3.y;
    smooth_1.covariance_16 = 0.5f * _S1966 * (1.0f - _S1967) * float3(1.0f, 1.0f, 0.0f) + _S1966 * _S1967 * float3(_S1968 * _S1968, _S1969 * _S1969, _S1968 * _S1969);
    for(;;)
    {
        for(;;)
        {
            for(;;)
            {
                _S1958 = _S1964.cascadeSizes_0;
                if(_S1957 >= (_S1964.cascadeSizes_0[0U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    slopes_16 = _S1963;
                    dxz_15 = 0.0f;
                    break;
                }
                float texelsWide_0 = _S1957 * 256.0f / _S1964.cascadeSizes_0[0U];
                float _S1970 = max(log2(texelsWide_0), 0.0f);
                float _S1971 = saturate(texelsWide_0 - 1.0f);
                OceanTiles_0 _S1972 = OceanTilesAt_0(_S1956, 0U, _S1964.cascadeSizes_0[0U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1959 = _S1972.weights_0;
                            if((_S1972.weights_0[0U]) <= 0.0f)
                            {
                                slopes_16 = _S1963;
                                dxz_15 = 0.0f;
                                break;
                            }
                            float2 uv_11 = _S1956 / _S1964.cascadeSizes_0[0U] + _S1972.offsets_0[0U];
                            float4 copySlopes_0 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S1970);
                            float4 moments_1 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S1970);
                            float4 _S1973 = _S1972.weights_0[0U] * copySlopes_0;
                            float _S1974 = _S1972.weights_0[0U] * moments_1.w;
                            float _S1975 = copySlopes_0.x;
                            float _S1976 = copySlopes_0.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1972.weights_0[0U] * _S1972.weights_0[0U] * _S1971 * float3(max(moments_1.x - _S1975 * _S1975, 0.0f), max(moments_1.y - _S1976 * _S1976, 0.0f), moments_1.z - _S1975 * _S1976);
                            slopes_16 = _S1973;
                            dxz_15 = _S1974;
                            break;
                        }
                        break;
                    }
                    for(;;)
                    {
                        for(;;)
                        {
                            float3 _S1977 = _S1959;
                            if((_S1959[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_12 = _S1956 / _S1964.cascadeSizes_0[0U] + _S1972.offsets_0[1U];
                            float4 copySlopes_1 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S1970);
                            float4 moments_2 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S1970);
                            float4 slopes_17 = slopes_16 + _S1977[1U] * copySlopes_1;
                            float dxz_16 = dxz_15 + _S1977[1U] * moments_2.w;
                            float _S1978 = copySlopes_1.x;
                            float _S1979 = copySlopes_1.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1977[1U] * _S1977[1U] * _S1971 * float3(max(moments_2.x - _S1978 * _S1978, 0.0f), max(moments_2.y - _S1979 * _S1979, 0.0f), moments_2.z - _S1978 * _S1979);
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
                            float3 _S1980 = _S1959;
                            if((_S1959[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_13 = _S1956 / _S1964.cascadeSizes_0[0U] + _S1972.offsets_0[2U];
                            float4 copySlopes_2 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S1970);
                            float4 moments_3 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S1970);
                            float4 slopes_18 = slopes_16 + _S1980[2U] * copySlopes_2;
                            float dxz_17 = dxz_15 + _S1980[2U] * moments_3.w;
                            float _S1981 = copySlopes_2.x;
                            float _S1982 = copySlopes_2.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1980[2U] * _S1980[2U] * _S1971 * float3(max(moments_3.x - _S1981 * _S1981, 0.0f), max(moments_3.y - _S1982 * _S1982, 0.0f), moments_3.z - _S1981 * _S1982);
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
                float4 _S1983 = _S1958;
                if(_S1957 >= (_S1958[1U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_1 = _S1957 * 256.0f / _S1983[1U];
                float _S1984 = max(log2(texelsWide_1), 0.0f);
                float _S1985 = saturate(texelsWide_1 - 1.0f);
                OceanTiles_0 _S1986 = OceanTilesAt_0(_S1956, 1U, _S1983[1U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1960 = _S1986.weights_0;
                            if((_S1986.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_14 = _S1956 / _S1983[1U] + _S1986.offsets_0[0U];
                            float4 copySlopes_3 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S1984);
                            float4 moments_4 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S1984);
                            float4 slopes_19 = slopes_16 + _S1986.weights_0[0U] * copySlopes_3;
                            float dxz_18 = dxz_15 + _S1986.weights_0[0U] * moments_4.w;
                            float _S1987 = copySlopes_3.x;
                            float _S1988 = copySlopes_3.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1986.weights_0[0U] * _S1986.weights_0[0U] * _S1985 * float3(max(moments_4.x - _S1987 * _S1987, 0.0f), max(moments_4.y - _S1988 * _S1988, 0.0f), moments_4.z - _S1987 * _S1988);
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
                            float3 _S1989 = _S1960;
                            if((_S1960[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_15 = _S1956 / _S1983[1U] + _S1986.offsets_0[1U];
                            float4 copySlopes_4 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S1984);
                            float4 moments_5 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S1984);
                            float4 slopes_20 = slopes_16 + _S1989[1U] * copySlopes_4;
                            float dxz_19 = dxz_15 + _S1989[1U] * moments_5.w;
                            float _S1990 = copySlopes_4.x;
                            float _S1991 = copySlopes_4.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1989[1U] * _S1989[1U] * _S1985 * float3(max(moments_5.x - _S1990 * _S1990, 0.0f), max(moments_5.y - _S1991 * _S1991, 0.0f), moments_5.z - _S1990 * _S1991);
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
                            float3 _S1992 = _S1960;
                            if((_S1960[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_16 = _S1956 / _S1983[1U] + _S1986.offsets_0[2U];
                            float4 copySlopes_5 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S1984);
                            float4 moments_6 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S1984);
                            float4 slopes_21 = slopes_16 + _S1992[2U] * copySlopes_5;
                            float dxz_20 = dxz_15 + _S1992[2U] * moments_6.w;
                            float _S1993 = copySlopes_5.x;
                            float _S1994 = copySlopes_5.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1992[2U] * _S1992[2U] * _S1985 * float3(max(moments_6.x - _S1993 * _S1993, 0.0f), max(moments_6.y - _S1994 * _S1994, 0.0f), moments_6.z - _S1993 * _S1994);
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
                float4 _S1995 = _S1958;
                if(_S1957 >= (_S1958[2U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_2 = _S1957 * 256.0f / _S1995[2U];
                float _S1996 = max(log2(texelsWide_2), 0.0f);
                float _S1997 = saturate(texelsWide_2 - 1.0f);
                OceanTiles_0 _S1998 = OceanTilesAt_0(_S1956, 2U, _S1995[2U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1961 = _S1998.weights_0;
                            if((_S1998.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_17 = _S1956 / _S1995[2U] + _S1998.offsets_0[0U];
                            float4 copySlopes_6 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S1996);
                            float4 moments_7 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S1996);
                            float4 slopes_22 = slopes_16 + _S1998.weights_0[0U] * copySlopes_6;
                            float dxz_21 = dxz_15 + _S1998.weights_0[0U] * moments_7.w;
                            float _S1999 = copySlopes_6.x;
                            float _S2000 = copySlopes_6.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S1998.weights_0[0U] * _S1998.weights_0[0U] * _S1997 * float3(max(moments_7.x - _S1999 * _S1999, 0.0f), max(moments_7.y - _S2000 * _S2000, 0.0f), moments_7.z - _S1999 * _S2000);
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
                            float3 _S2001 = _S1961;
                            if((_S1961[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_18 = _S1956 / _S1995[2U] + _S1998.offsets_0[1U];
                            float4 copySlopes_7 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S1996);
                            float4 moments_8 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S1996);
                            float4 slopes_23 = slopes_16 + _S2001[1U] * copySlopes_7;
                            float dxz_22 = dxz_15 + _S2001[1U] * moments_8.w;
                            float _S2002 = copySlopes_7.x;
                            float _S2003 = copySlopes_7.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2001[1U] * _S2001[1U] * _S1997 * float3(max(moments_8.x - _S2002 * _S2002, 0.0f), max(moments_8.y - _S2003 * _S2003, 0.0f), moments_8.z - _S2002 * _S2003);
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
                            float3 _S2004 = _S1961;
                            if((_S1961[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_19 = _S1956 / _S1995[2U] + _S1998.offsets_0[2U];
                            float4 copySlopes_8 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S1996);
                            float4 moments_9 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S1996);
                            float4 slopes_24 = slopes_16 + _S2004[2U] * copySlopes_8;
                            float dxz_23 = dxz_15 + _S2004[2U] * moments_9.w;
                            float _S2005 = copySlopes_8.x;
                            float _S2006 = copySlopes_8.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2004[2U] * _S2004[2U] * _S1997 * float3(max(moments_9.x - _S2005 * _S2005, 0.0f), max(moments_9.y - _S2006 * _S2006, 0.0f), moments_9.z - _S2005 * _S2006);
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
                float4 _S2007 = _S1958;
                if(_S1957 >= (_S1958[3U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;
                    break;
                }
                float texelsWide_3 = _S1957 * 256.0f / _S2007[3U];
                float _S2008 = max(log2(texelsWide_3), 0.0f);
                float _S2009 = saturate(texelsWide_3 - 1.0f);
                OceanTiles_0 _S2010 = OceanTilesAt_0(_S1956, 3U, _S2007[3U]);
                for(;;)
                {
                    for(;;)
                    {
                        for(;;)
                        {
                            _S1962 = _S2010.weights_0;
                            if((_S2010.weights_0[0U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_20 = _S1956 / _S2007[3U] + _S2010.offsets_0[0U];
                            float4 copySlopes_9 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2008);
                            float4 moments_10 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2008);
                            float4 slopes_25 = slopes_16 + _S2010.weights_0[0U] * copySlopes_9;
                            float dxz_24 = dxz_15 + _S2010.weights_0[0U] * moments_10.w;
                            float _S2011 = copySlopes_9.x;
                            float _S2012 = copySlopes_9.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2010.weights_0[0U] * _S2010.weights_0[0U] * _S2009 * float3(max(moments_10.x - _S2011 * _S2011, 0.0f), max(moments_10.y - _S2012 * _S2012, 0.0f), moments_10.z - _S2011 * _S2012);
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
                            float3 _S2013 = _S1962;
                            if((_S1962[1U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_21 = _S1956 / _S2007[3U] + _S2010.offsets_0[1U];
                            float4 copySlopes_10 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2008);
                            float4 moments_11 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2008);
                            float4 slopes_26 = slopes_16 + _S2013[1U] * copySlopes_10;
                            float dxz_25 = dxz_15 + _S2013[1U] * moments_11.w;
                            float _S2014 = copySlopes_10.x;
                            float _S2015 = copySlopes_10.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2013[1U] * _S2013[1U] * _S2009 * float3(max(moments_11.x - _S2014 * _S2014, 0.0f), max(moments_11.y - _S2015 * _S2015, 0.0f), moments_11.z - _S2014 * _S2015);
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
                            float3 _S2016 = _S1962;
                            if((_S1962[2U]) <= 0.0f)
                            {
                                break;
                            }
                            float2 uv_22 = _S1956 / _S2007[3U] + _S2010.offsets_0[2U];
                            float4 copySlopes_11 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2008);
                            float4 moments_12 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2008);
                            float4 slopes_27 = slopes_16 + _S2016[2U] * copySlopes_11;
                            float dxz_26 = dxz_15 + _S2016[2U] * moments_12.w;
                            float _S2017 = copySlopes_11.x;
                            float _S2018 = copySlopes_11.y;
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2016[2U] * _S2016[2U] * _S2009 * float3(max(moments_12.x - _S2017 * _S2017, 0.0f), max(moments_12.y - _S2018 * _S2018, 0.0f), moments_12.z - _S2017 * _S2018);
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
    smooth_1.normal_93 = OceanSurfaceNormal_0(slopes_16, dxz_15, _S1956, _S1965.y);
    return smooth_1;
}

float3 OceanWaterLight_1(Surface_0 surface_22, float3 view_60, float3 toLight_24, bool distant_0)
{
    float upDotL_1 = dot(surface_22.seaUp_0, toLight_24);
    uint _S2019 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<OceanData_0 > _S2020 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    float3 seenNormal_0 = OceanSeenNormal_0(surface_22, view_60);
    bool _S2021;
    if(distant_0)
    {
        _S2021 = upDotL_1 > 0.0f;
    }
    else
    {
        _S2021 = false;
    }
    float3 into_4;
    float deviation_1;
    if(_S2021)
    {
        float seenUp_5;
        float3 seen_27 = OceanSeen_0(seenNormal_0, surface_22.seaUp_0, view_60, seenUp_5);
        float underL_1 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_1 * upDotL_1));
        float _S2022 = _S2020[int(0)].water_0.w;
        float3 along_9 = _S2022 / (underL_1 + seenUp_5) * (seenUp_5 * (0.746268630027771f * toLight_24 + (underL_1 - 0.746268630027771f * upDotL_1) * surface_22.seaUp_0) - underL_1 * seen_27);
        float3 along_10 = along_9 - dot(along_9, surface_22.seaUp_0) * surface_22.seaUp_0;
        OceanSmooth_0 _S2023 = OceanSmoothAt_0(_S2019, int(0), surface_22.seaPlace_0 + along_10.xz, max(max(2.0f * length(along_10), 0.5f * _S2022), surface_22.seaWide_0));
        float2 _S2024 = (toLight_24 - dot(_S2023.normal_93, toLight_24) * _S2023.normal_93).xz;
        float2 azimuth_0 = _S2024 / max(length(_S2024), 9.99999997475242708e-07f);
        float _S2025 = azimuth_0.x;
        float _S2026 = azimuth_0.y;
        float _S2027 = sqrt(max(_S2023.covariance_16.x * _S2025 * _S2025 + _S2023.covariance_16.y * _S2026 * _S2026 + 2.0f * _S2023.covariance_16.z * _S2025 * _S2026, 0.0f));
        into_4 = _S2023.normal_93;
        deviation_1 = _S2027;
    }
    else
    {
        into_4 = surface_22.seaUp_0;
        deviation_1 = 0.0f;
    }
    return surface_22.sea_3 * surface_22.diffuseColor_0 / 3.1415927410125732f * OceanWaterLit_0(_S2020[int(0)].waterPure_0.xyz, _S2020[int(0)].waterMany_0.xyz, seenNormal_0, into_4, view_60, toLight_24, deviation_1);
}

float3 OceanFoamLight_0(Surface_0 surface_23, float3 toLight_25, float nDotL_9)
{
    return surface_23.seaFoam_0 * (1.0f - surface_23.sea_3) * surface_23.diffuseColor_0 / 3.1415927410125732f * (saturate(dot(surface_23.seaUp_0, toLight_25)) - saturate(nDotL_9));
}

static float3 gShadingBeam_0 = (float3)0.0f;

static float3 gShadingFocused_0 = (float3)0.0f;

float3 EnvironmentSheenRadiance_0(int _S2028, float3 _S2029, float _S2030)
{
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S2028].samplerId_0], EnvironmentCoordinates_0(EnvironmentDirection_0(_S2029)), _S2030 * (gSetModelInstances_gEnvironment_0[_S2028].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}

float3 Shade_0(Surface_0 surface_24, float3 view_61, float3 position_107, float4 tracedBase_0, float4 tracedCoat_0)
{
    Surface_0 _S2031 = surface_24;
    float3 normal_94 = _S2031.normal_27;
    float roughness_35 = _S2031.roughness_11;
    float _S2032 = max(dot(_S2031.normal_27, view_61), 9.9999997473787516e-05f);
    float3 environmentSpecular_0 = EnvironmentSpecular_0(surface_24, view_61);
    SurfaceUnderSpecular_0(_S2031, environmentSpecular_0);
    float3 reflectionNormal_1 = ReflectionNormal_0(_S2031, view_61);
    float3 _S2033 = - view_61;
    float3 reflected_2 = DominantDirection_0(reflectionNormal_1, reflect(_S2033, reflectionNormal_1), roughness_35);
    float3 _S2034 = 2.0f * _S2032 * normal_94 - view_61;
    float3 _S2035 = EnvironmentRadiance_1(int(0), reflected_2, roughness_35);
    float3 environmentRadiance_0;
    if((_S2031.retroreflection_1) > 0.0f)
    {
        environmentRadiance_0 = lerp(_S2035, EnvironmentRadiance_1(int(0), DominantDirection_0(reflectionNormal_1, view_61, roughness_35), roughness_35), (float3)_S2031.retroreflection_1);
    }
    else
    {
        environmentRadiance_0 = _S2035;
    }
    float3 fogLight_6;
    float3 fogTransmittance_5;
    FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), reflected_2, position_107, roughness_35, fogLight_6, fogTransmittance_5);
    float3 _S2036 = environmentRadiance_0 * fogTransmittance_5 + fogLight_6;
    float3 water_5;
    bool _S2037 = EnvironmentUnderWater_0(int(0), position_107, reflected_2, water_5);
    if(_S2037)
    {
        environmentRadiance_0 = water_5;
    }
    else
    {
        environmentRadiance_0 = _S2036;
    }
    uint debugView_4 = DebugView_0();
    if((DebugViewGi_0(debugView_4)) != 0U)
    {
        float3 debug_4 = GiIrradiance_0(position_107, normal_94, GiDebug_0(), view_61);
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
        float _S2038 = near_3.w;
        if(_S2038 > 0.0f)
        {
            environmentRadiance_0 = near_3.xyz / _S2038;
        }
        else
        {
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);
        }
        return environmentRadiance_0;
    }
    float _S2039 = near_3.w;
    bool _S2040 = _S2039 >= 0.0f;
    bool gather_2;
    if(_S2040)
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
        gatherShare_0 = smoothstep(0.019999999552965164f, 0.10000000149011612f, _S2039);
    }
    else
    {
        gatherShare_0 = 0.0f;
    }
    bool gathered_1 = gatherShare_0 >= 1.0f;
    bool giMoving_0 = false;
    float4 _S2041 = (float4)0.0f;
    GiSample_0 gi_39;
    gi_39.r_6 = _S2041;
    gi_39.g_1 = _S2041;
    gi_39.b_2 = _S2041;
    gi_39.z_0 = _S2041;
    gi_39.last_2 = _S2041;
    gi_39.valid_1 = false;
    gi_39.inside_0 = false;
    gi_39.held_0 = 0.0f;
    gi_39.inside_0 = true;
    gi_39.held_0 = 1.0f;
    bool highlights_2;
    if(!gathered_1)
    {
        GiSeen_0 _S2042 = GiSeenFragment_0();
        if(_S2039 < 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = gather_2;
        }
        GiSample_0 _S2043 = GiSampleSurface_0(position_107, normal_94, view_61, _S2042, highlights_2, giMoving_0, true);
        gi_39 = _S2043;
    }
    float giTrust_1;
    if(gather_2)
    {
        if(gi_39.valid_1)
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
        if(_S2040)
        {
            giTrust_1 = GiLookupTrust_1(gi_39, giMoving_0);
        }
        else
        {
            giTrust_1 = 1.0f;
        }
    }
    float3 indirect_7;
    float tracedShare_1;
    if(gi_39.valid_1)
    {
        indirect_7 = GiEvaluate_0(gi_39, normal_94);
    }
    else
    {
        if(gi_39.inside_0)
        {
            tracedShare_1 = 0.0f;
        }
        else
        {
            tracedShare_1 = -1.0f;
        }
        indirect_7 = (float3)tracedShare_1;
    }
    if(gi_39.inside_0)
    {
        highlights_2 = (gi_39.held_0) < 1.0f;
    }
    else
    {
        highlights_2 = false;
    }
    if(highlights_2)
    {
        indirect_7 = lerp(EnvironmentIrradiance_0(int(0), normal_94, position_107.y), indirect_7, (float3)gi_39.held_0);
    }
    float3 diffuseEnvironment_0;
    if(gather_2)
    {
        uint show_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;
        float3 light_57 = near_3.xyz / max(_S2039, 0.0010000000474974513f);
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 0U)
        {
            float3 _S2044 = EnvironmentIrradiance_0(int(0), normal_94, position_107.y);
            if(gathered_1)
            {
                tracedShare_1 = GiHeld_0(position_107);
            }
            else
            {
                tracedShare_1 = gi_39.held_0;
            }
            diffuseEnvironment_0 = lerp(_S2044, light_57, (float3)tracedShare_1);
        }
        else
        {
            diffuseEnvironment_0 = light_57;
        }
        if(show_1 == 2U)
        {
            indirect_7 = (float3)pow(saturate(_S2039), 2.2000000476837158f);
        }
        else
        {
            if(show_1 == 1U)
            {
                gather_2 = true;
            }
            else
            {
                gather_2 = !gi_39.valid_1;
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
            environmentRadiance_0 = EnvironmentIrradiance_0(int(0), normal_94, position_107.y);
        }
        return environmentRadiance_0;
    }
    bool _S2045 = (indirect_7.x) >= 0.0f;
    if(_S2045)
    {
        float3 _S2046 = EnvironmentIrradiance_0(int(0), normal_94, position_107.y);
        environmentRadiance_0 = ReflectionPredictedFrom_0(environmentRadiance_0, ReflectionPredictedIndirect_0(gi_39, indirect_7, saturate(Luminance_0(indirect_7) / max(Luminance_0(_S2046), 9.9999997473787516e-05f)), giTrust_1, ReflectionIndirectShare_0(roughness_35, EnvironmentSeenWhole_0(indirect_7, _S2046)), reflected_2));
    }
    bool _S2047 = TracedReflectionsOn_0();
    bool coatShown_0;
    float untraced_0;
    float unshadowed_1;
    float coatGlossyShare_0;
    if(_S2047)
    {
        float strength_5 = Luminance_0(environmentSpecular_0) * _S2031.occlusion_1;
        if(TracedGlossyHere_0())
        {
            bool _S2048 = debugView_4 == 0U;
            if(_S2048)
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
            if((_S2031.clearcoat_1) > 0.0f)
            {
                float3 _S2049 = ClearcoatReflected_0(_S2031, view_61, coatStrength_1);
            }
            if(_S2048)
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
                gather_2 = (_S2031.clearcoat_1) > 0.0f;
            }
            else
            {
                gather_2 = false;
            }
            if(gather_2)
            {
                untraced_0 = TracedGlossyShare_0(_S2031.clearcoatRoughness_0, coatStrength_1);
            }
            else
            {
                untraced_0 = 0.0f;
            }
            if((_S2031.clearcoatRoughness_0) > 0.15000000596046448f)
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
                float3 _S2050 = lerp(environmentRadiance_0, tracedBase_0.xyz, (float3)tracedShare_2);
                tracedShare_1 = tracedShare_2;
                environmentRadiance_0 = _S2050;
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
        return _S2031.occlusion_1 * environmentSpecular_0 * environmentRadiance_0;
    }
    float3 _S2051 = _S2031.diffuseColor_0;
    if(_S2045)
    {
    }
    else
    {
        indirect_7 = EnvironmentIrradiance_0(int(0), normal_94, position_107.y);
    }
    float3 diffuseEnvironment_1 = _S2051 * indirect_7;
    if((_S2031.sea_3) > 0.0f)
    {
        diffuseEnvironment_0 = diffuseEnvironment_1 * (1.0f - _S2031.sea_3 + _S2031.sea_3 * OceanWaterSky_0(gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterPure_0.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterMany_0.xyz, OceanSeenNormal_0(_S2031, view_61), _S2031.seaUp_0, view_61));
    }
    else
    {
        diffuseEnvironment_0 = diffuseEnvironment_1;
    }
    if((_S2031.diffuseTransmission_1) > 0.0f)
    {
        float3 _S2052 = - normal_94;
        float3 behind_4 = GiIrradiance_0(position_107, _S2052, 0U, (float3)0.0f);
        float3 _S2053 = _S2031.diffuseTransmissionColor_0;
        if((behind_4.x) >= 0.0f)
        {
            indirect_7 = behind_4;
        }
        else
        {
            indirect_7 = EnvironmentIrradiance_0(int(0), _S2052, position_107.y);
        }
        diffuseEnvironment_0 = lerp(diffuseEnvironment_0, _S2053 * indirect_7, (float3)_S2031.diffuseTransmission_1);
    }
    float3 result_24 = _S2031.occlusion_1 * (diffuseEnvironment_0 + environmentSpecular_0 * environmentRadiance_0) + _S2031.transmitted_0 * (1.0f - environmentSpecular_0);
    float _S2054 = max(_S2031.sheenColor_0.x, max(_S2031.sheenColor_0.y, _S2031.sheenColor_0.z));
    float sheenAlbedoView_0 = SheenAlbedo_0(_S2032, _S2031.sheenRoughness_0);
    bool _S2055 = _S2054 > 0.0f;
    float3 result_25;
    if(_S2055)
    {
        result_25 = result_24 * (1.0f - _S2054 * sheenAlbedoView_0) + _S2031.occlusion_1 * _S2031.sheenColor_0 * sheenAlbedoView_0 * EnvironmentSheenRadiance_0(int(0), reflect(_S2033, normal_94), _S2031.sheenRoughness_0);
    }
    else
    {
        result_25 = result_24;
    }
    float coatFresnel_0 = ClearcoatFresnel_0(_S2031, view_61);
    float _S2056 = max(dot(_S2031.clearcoatNormal_0, view_61), 9.9999997473787516e-05f);
    float _S2057 = max(_S2031.clearcoatRoughness_0 * _S2031.clearcoatRoughness_0, 0.0010000000474974513f);
    if((_S2031.clearcoat_1) > 0.0f)
    {
        gatherShare_0 = SpecularEnergyCompensation_0((float3)0.039999999105930328f, EnvironmentBrdfTerms_0(_S2031.clearcoatRoughness_0, _S2056)).x;
    }
    else
    {
        gatherShare_0 = 1.0f;
    }
    float3 attenuation_8;
    if((_S2031.clearcoat_1) > 0.0f)
    {
        float coatStrength_2;
        float3 coatReflected_0 = ClearcoatReflected_0(_S2031, view_61, coatStrength_2);
        float3 _S2058 = EnvironmentRadiance_1(int(0), coatReflected_0, _S2031.clearcoatRoughness_0);
        if(_S2047)
        {
            untraced_0 = TracedShare_1(_S2031.clearcoatRoughness_0, coatStrength_2);
        }
        else
        {
            untraced_0 = 0.0f;
        }
        if(TracedGlossyHere_0())
        {
            if(coatGlossyShare_0 > 0.0f)
            {
                attenuation_8 = _S2058 * (1.0f - coatGlossyShare_0);
            }
            else
            {
                attenuation_8 = _S2058;
            }
        }
        else
        {
            if((tracedCoat_0.w) > 0.0f)
            {
                attenuation_8 = lerp(_S2058, tracedCoat_0.xyz, (float3)untraced_0);
            }
            else
            {
                attenuation_8 = _S2058;
            }
        }
        result_25 = result_25 * (1.0f - coatFresnel_0) + _S2031.occlusion_1 * _S2031.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, _S2031.clearcoatRoughness_0, _S2056) * attenuation_8;
    }
    if(debugView_4 == 13U)
    {
        return result_25;
    }
    if(debugView_4 == 12U)
    {
        result_25 = (float3)0.0f;
    }
    if(TracedGlossyHere_0())
    {
        untraced_0 = 1.0f - tracedShare_1;
    }
    else
    {
        untraced_0 = 1.0f - TracedGlossyShare_0(roughness_35, 1.0f);
    }
    bool _S2059 = (emitted_4.x) >= 0.0f;
    if(_S2059)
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
        float3 _S2060 = EmitterSpecular_0(_S2031, view_61, position_107);
        environmentRadiance_0 = _S2060;
    }
    else
    {
        environmentRadiance_0 = (float3)0.0f;
    }
    float3 specular_8 = EmitterSpecularOverFrames_0(environmentRadiance_0, highlights_2);
    if(_S2059)
    {
        result_25 = result_25 + _S2031.diffuseColor_0 * emitted_4;
    }
    if(highlights_2)
    {
        result_25 = result_25 + untraced_0 * specular_8;
    }
    uint clusterFirst_2;
    uint clusterCount_2;
    bool _S2061 = ClusterLights_0(position_107, clusterFirst_2, clusterCount_2);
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
            if(_S2061)
            {
                lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
            }
            else
            {
                lightIt_5 = clusterIt_2;
            }
            LightData_0 light_58 = gSetModelInstances_gLights_0.Load(lightIt_5);
            float3 toLight_26;
            float _S2062 = LightFalloff_0(light_58, position_107, toLight_26);
            float weight_19 = _S2062 * saturate(dot(normal_94, toLight_26)) * Luminance_0(light_58.intensity_0.xyz);
            if(weight_19 <= 0.0f)
            {
                clusterIt_2 = clusterIt_2 + 1U;
                continue;
            }
            float unshadowed_2 = unshadowed_1 + weight_19;
            float3 _S2063 = ShadowFactor_0(lightIt_5, light_58, position_107, _S2031.geometryNormal_7, toLight_26);
            float reaching_1 = reaching_0 + weight_19 * Luminance_0(_S2063);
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
    gShadingAway_0 = _S2031.geometryNormal_7.xz;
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
        if(_S2061)
        {
            lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);
        }
        else
        {
            lightIt_5 = clusterIt_2;
        }
        if(LightOutOfRange_0(lightIt_5, position_107))
        {
            clusterIt_2 = clusterIt_2 + 1U;
            continue;
        }
        LightData_0 light_59 = gSetModelInstances_gLights_0.Load(lightIt_5);
        float3 toLight_27;
        float3 _S2064 = (float3)0.0f;
        float3 unfocused_6 = _S2064;
        float swing_6 = 0.0f;
        if((_S2031.sea_3) > 0.0f)
        {
            gather_2 = true;
        }
        else
        {
            gather_2 = (_S2031.seaFoam_0) > 0.0f;
        }
        if(gather_2)
        {
            float3 _S2065 = LightAttenuation_0(lightIt_5, light_59, position_107, _S2031.geometryNormal_7, toLight_27);
            environmentRadiance_0 = _S2065;
        }
        else
        {
            float3 _S2066 = LightAttenuationWater_0(lightIt_5, light_59, position_107, _S2031.geometryNormal_7, toLight_27, unfocused_6, swing_6);
            environmentRadiance_0 = _S2066;
        }
        float3 toMirror_3 = _S2064;
        float3 mirroredUnfocused_0 = _S2064;
        float mirroredSwing_0 = 0.0f;
        if((_S2031.sea_3) > 0.0f)
        {
            highlights_2 = true;
        }
        else
        {
            highlights_2 = (_S2031.seaFoam_0) > 0.0f;
        }
        if(highlights_2)
        {
            indirect_7 = _S2064;
        }
        else
        {
            float3 _S2067 = LightMirror_0(lightIt_5, light_59, position_107, _S2031.geometryNormal_7, toMirror_3, mirroredUnfocused_0, mirroredSwing_0);
            indirect_7 = _S2067;
        }
        uint _S2068;
        if(Skipped_0(12288U))
        {
            _S2068 = 1U;
        }
        else
        {
            _S2068 = 2U;
        }
        attenuation_8 = environmentRadiance_0;
        uint wayIt_0 = 0U;
        float3 result_26 = result_25;
        for(;;)
        {
            if(wayIt_0 < _S2068)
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
            float3 halfway_2 = normalize(toLight_27 + view_61);
            float vDotH_0 = saturate(dot(view_61, halfway_2));
            float nDotL_10 = dot(normal_94, toLight_27);
            float3 lit_13;
            float3 lit_14;
            if(nDotL_10 > 0.0f)
            {
                float nDotH_5 = saturate(dot(normal_94, halfway_2));
                float3 lit_15 = BaseLobe_0(_S2031, view_61, toLight_27, nDotL_10);
                if((_S2031.retroreflection_1) > 0.0f)
                {
                    lit_13 = lerp(lit_15, BaseLobe_0(_S2031, _S2034, toLight_27, nDotL_10), (float3)_S2031.retroreflection_1);
                }
                else
                {
                    lit_13 = lit_15;
                }
                float3 lit_16 = lit_13 * nDotL_10;
                if(_S2055)
                {
                    lit_14 = lit_16 * min(1.0f - _S2054 * sheenAlbedoView_0, 1.0f - _S2054 * SheenAlbedo_0(nDotL_10, _S2031.sheenRoughness_0)) + _S2031.sheenColor_0 * DistributionCharlie_0(nDotH_5, _S2031.sheenRoughness_0) * VisibilitySheen_0(nDotL_10, _S2032, _S2031.sheenRoughness_0) * nDotL_10;
                }
                else
                {
                    lit_14 = lit_16;
                }
                lit_13 = lit_14;
            }
            else
            {
                lit_13 = _S2064;
            }
            if((_S2031.sea_3) > 0.0f)
            {
                lit_14 = lit_13 + OceanWaterLight_1(_S2031, view_61, toLight_27, (light_59.type_0) == 0U);
            }
            else
            {
                lit_14 = lit_13;
            }
            float3 lit_17;
            if((_S2031.seaFoam_0) > 0.0f)
            {
                lit_17 = lit_14 + OceanFoamLight_0(_S2031, toLight_27, nDotL_10);
            }
            else
            {
                lit_17 = lit_14;
            }
            if((_S2031.diffuseTransmission_1) > 0.0f)
            {
                coatShown_0 = nDotL_10 < 0.0f;
            }
            else
            {
                coatShown_0 = false;
            }
            float3 lit_18;
            if(coatShown_0)
            {
                lit_18 = lit_17 + _S2031.diffuseTransmission_1 * _S2031.diffuseTransmissionColor_0 / 3.1415927410125732f * - nDotL_10;
            }
            else
            {
                lit_18 = lit_17;
            }
            float coatNDotL_0 = dot(_S2031.clearcoatNormal_0, toLight_27);
            float3 lit_19;
            if((_S2031.clearcoat_1) > 0.0f)
            {
                float3 lit_20 = lit_18 * (1.0f - coatFresnel_0);
                if(coatNDotL_0 > 0.0f)
                {
                    lit_19 = lit_20 + _S2031.clearcoat_1 * gatherShare_0 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, vDotH_0) * DistributionGgx_0(saturate(dot(_S2031.clearcoatNormal_0, halfway_2)), _S2057) * VisibilitySmithGgxCorrelated_0(coatNDotL_0, _S2056, _S2057) * coatNDotL_0;
                }
                else
                {
                    lit_19 = lit_20;
                }
            }
            else
            {
                lit_19 = lit_18;
            }
            float3 _S2069 = lit_19 * light_59.intensity_0.xyz;
            float3 result_27 = result_26 + _S2069 * attenuation_8;
            float3 beam_0 = _S2069 * unfocused_6;
            gShadingBeam_0 = gShadingBeam_0 + beam_0;
            gShadingFocused_0 = gShadingFocused_0 + beam_0 * swing_6;
            result_26 = result_27;
            wayIt_0 = wayIt_0 + 1U;
        }
        result_25 = result_26;
        clusterIt_2 = clusterIt_2 + 1U;
    }
    return result_25;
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

bool MaterialOcean_0(uint _S2070)
{
    bool _S2071;
    if(!Skipped_0(4096U))
    {
        _S2071 = (gSetMaterial_gMaterialData_0[_S2070].ocean_0) == 1U;
    }
    else
    {
        _S2071 = false;
    }
    return _S2071;
}

bool MaterialSeabed_0(uint _S2072)
{
    bool _S2073;
    if(!Skipped_0(4096U))
    {
        _S2073 = (gSetMaterial_gMaterialData_0[_S2072].ocean_0) == 2U;
    }
    else
    {
        _S2073 = false;
    }
    return _S2073;
}

bool Layer_0(uint _S2074, uint _S2075)
{
    return ((gSetMaterial_gMaterialData_0[_S2074].flags_0) & _S2075) != 0U;
}

float3 MultiscatterColor_0(uint _S2076, float4 _S2077)
{
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S2076].multiscatterColor_0.xyz;
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S2076].flags_0) & 2147483648U) != 0U)
    {
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S2076].multiscatterColorView_0, _S2077).xyz;
    }
    else
    {
        multiscatter_3 = multiscatter_2;
    }
    return multiscatter_3;
}

float4 ShadeFragment_0(VertexOutput_0 input_0, bool isFrontFace_0, bool scatterPass_0)
{
    VertexP3fN3fTa4fT014fC4f_0 v_9 = input_0.vertex_0;
    uint materialId_3 = input_0.materialId_2;
    float2 _S2078 = float2(1.0f, 0.0f);
    float3 _S2079 = float3(0.0f, 1.0f, 0.0f);
    float oceanBubbles_0;
    float oceanFoam_0;
    float oceanRoughness_0;
    float oceanWide_0;
    float oceanAnisotropy_0;
    float3 oceanUp_0;
    float2 oceanAlong_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        OceanPixel_0 pixel_15 = OceanPixelAt_0(v_9.texCoord01_0.xy);
        v_9.normal_1 = pixel_15.normal_20;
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
        oceanUp_0 = _S2079;
        oceanWide_0 = 0.0f;
        oceanAnisotropy_0 = 0.0f;
        oceanAlong_0 = _S2078;
    }
    if(MaterialSeabed_0(input_0.materialId_2))
    {
        v_9.normal_1 = SeabedNormal_0(v_9.texCoord01_0.xy);
    }
    float4 _S2080 = gSetMaterial_gMaterialData_0[materialId_3].color_0;
    float4 color_20 = v_9.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;
    if(MaterialOcean_0(input_0.materialId_2))
    {
        color_20.xyz = lerp(color_20.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].bubbleWater_0.xyz * _S2080.xyz, (float3)oceanBubbles_0);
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
    float _S2081 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {
        color_20.xyz = color_20.xyz * GroundPattern_0(v_9.texCoord01_0.xy, _S2081, gSetMaterial_gMaterialData_0[materialId_3].groundPattern_0);
    }
    uint _S2082 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;
    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_19 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, v_9.texCoord01_0);
        if((sample_19.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {
            CutOutFragment_0();
        }
        color_20 = color_20 * sample_19;
    }
    bool unlit_0;
    if((_S2082 & 2U) != 0U)
    {
        unlit_0 = (SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].alphaView_0, v_9.texCoord01_0).x) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0);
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
    if((dot(v_9.normal_1, v_9.normal_1)) == 0.0f)
    {
        unlit_0 = true;
    }
    else
    {
        unlit_0 = (_S2082 & 64U) != 0U;
    }
    float3 normal_95;
    if(unlit_0)
    {
        normal_95 = float3(0.0f, 0.0f, 1.0f);
    }
    else
    {
        normal_95 = normalize(v_9.normal_1);
    }
    float3 geometryNormal_20 = faceSign_2 * normal_95;
    bool _S2083;
    if(!unlit_0)
    {
        _S2083 = (_S2082 & 4U) != 0U;
    }
    else
    {
        _S2083 = false;
    }
    if(_S2083)
    {
        normal_95 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_95, v_9.tangent_0, v_9.position_0, v_9.texCoord01_0, faceSign_2);
    }
    else
    {
        normal_95 = geometryNormal_20;
    }
    float4 _S2084 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;
    float3 emissive_2;
    if((_S2082 & 8U) != 0U)
    {
        emissive_2 = emissive_1 * EmissiveTexel_0(SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].emissiveView_0, v_9.texCoord01_0).xyz);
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
        if((_S2082 & 64U) != 0U)
        {
            unlitEmissive_0 = (float3)0.0f;
        }
        else
        {
            unlitEmissive_0 = emissive_2;
        }
        float3 value_6;
        bool _S2085 = DebugSurfaceValue_0(debugView_5, color_20.xyz, normal_95, geometryNormal_20, 1.0f, 0.0f, 1.0f, input_0.materialId_2, v_9.texCoord01_0.xy, value_6);
        if(_S2085)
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
    if((_S2082 & 32U) != 0U)
    {
        float2 sample_20 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].metallicRoughnessView_0, v_9.texCoord01_0).xy;
        float roughness_37 = roughness_36 * sample_20.x;
        metallic_8 = metallic_7 * sample_20.y;
        roughness_36 = roughness_37;
    }
    else
    {
        metallic_8 = metallic_7;
    }
    float occlusion_2;
    if((_S2082 & 16U) != 0U)
    {
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, v_9.texCoord01_0).x, _S2084.w);
    }
    else
    {
        occlusion_2 = 1.0f;
    }
    float _S2086 = 1.0f - oceanFoam_0;
    float specular_9 = gSetMaterial_gMaterialData_0[materialId_3].specular_0 * _S2086;
    float specular_10;
    if((_S2082 & 128U) != 0U)
    {
        specular_10 = specular_9 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, v_9.texCoord01_0).x;
    }
    else
    {
        specular_10 = specular_9;
    }
    float4 _S2087 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;
    float4 specularColor_3 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);
    float4 specularColor_4;
    if((_S2082 & 256U) != 0U)
    {
        specularColor_4 = specularColor_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularColorView_0, v_9.texCoord01_0);
    }
    else
    {
        specularColor_4 = specularColor_3;
    }
    Surface_0 surface_25;
    surface_25.occlusion_1 = occlusion_2;
    surface_25.normal_27 = normal_95;
    surface_25.geometryNormal_7 = geometryNormal_20;
    surface_25.sea_3 = sea_5;
    surface_25.seaUp_0 = oceanUp_0;
    surface_25.seaPlace_0 = v_9.texCoord01_0.xy;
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
        float4 _S2088 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;
        surface_25.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S2082 & 2048U) != 0U)
        {
            surface_25.clearcoat_1 = surface_25.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, v_9.texCoord01_0).x;
        }
        surface_25.clearcoatRoughness_0 = _S2088.y;
        if((_S2082 & 4096U) != 0U)
        {
            surface_25.clearcoatRoughness_0 = surface_25.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, v_9.texCoord01_0).x;
        }
        if((_S2082 & 8192U) != 0U)
        {
            surface_25.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S2088.z, normalize(v_9.normal_1), v_9.tangent_0, v_9.position_0, v_9.texCoord01_0, faceSign_2);
        }
    }
    float3 _S2089 = (float3)0.0f;
    surface_25.sheenColor_0 = _S2089;
    surface_25.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {
        float4 _S2090 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;
        surface_25.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S2082 & 32768U) != 0U)
        {
            surface_25.sheenColor_0 = surface_25.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, v_9.texCoord01_0).xyz;
        }
        surface_25.sheenRoughness_0 = _S2090.w;
        if((_S2082 & 65536U) != 0U)
        {
            surface_25.sheenRoughness_0 = surface_25.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, v_9.texCoord01_0).x;
        }
    }
    float outsideIor_2 = SurroundingIor_0(v_9.position_0);
    if((_S2082 & 512U) != 0U)
    {
        surface_25.f0_4 = specularColor_4.xyz;
        surface_25.f90_3 = 1.0f;
        surface_25.diffuseColor_0 = color_20.xyz;
        surface_25.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[materialId_3].roughness_0 * specularColor_4.w);
    }
    else
    {
        float3 _S2091 = (float3)metallic_8;
        surface_25.f0_4 = lerp(DielectricFresnel0_0(_S2087.w, outsideIor_2, specularColor_4.xyz, specular_10), color_20.xyz, _S2091);
        surface_25.f90_3 = lerp(specular_10, 1.0f, metallic_8);
        surface_25.diffuseColor_0 = lerp(color_20.xyz, _S2089, _S2091);
        surface_25.roughness_11 = roughness_36;
    }
    uint viewId_8 = gShadingViewId_0;
    float3 view_62 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - v_9.position_0);
    surface_25.transmitted_0 = _S2089;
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
        float4 _S2092 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S2082 & 262144U) != 0U)
        {
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, v_9.texCoord01_0).x;
        }
        else
        {
            transmissionSpread_0 = transmission_3;
        }
        float transmissionThickness_1 = _S2092.y;
        if((_S2082 & 524288U) != 0U)
        {
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_9.texCoord01_0).x;
        }
        else
        {
            transmissionIor_0 = transmissionThickness_1;
        }
        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S2087.w;
        float _S2093 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S2092.w;
        surface_25.diffuseColor_0 = surface_25.diffuseColor_0 * (1.0f - transmissionSpread_0);
        float _S2094 = transmissionSpread_0;
        transmissionSpread_0 = _S2093;
        transmissionIor_0 = transmissionIor_1;
        transmission_2 = _S2094;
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
    surface_25.anisotropyT_0 = _S2089;
    surface_25.anisotropyB_0 = _S2089;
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
        float4 _S2095 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;
        float strength_6 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;
        float2 direction_42;
        if((_S2082 & 2097152U) != 0U)
        {
            TextureView_0 _S2096 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);
            frameView_0 = _S2096;
            float3 sample_21 = SampleView_0(_S2096, ViewTexCoord_0(_S2096, v_9.texCoord01_0)).xyz;
            float strength_7 = strength_6 * sample_21.z;
            direction_42 = sample_21.xy * 2.0f - 1.0f;
            thickness_7 = strength_7;
        }
        else
        {
            direction_42 = _S2078;
            thickness_7 = strength_6;
        }
        float _S2097 = _S2095.y;
        float _S2098 = direction_42.x;
        float _S2099 = _S2095.z;
        float _S2100 = direction_42.y;
        float3x3 frame_4 = SurfaceFrame_0(normalize(v_9.normal_1), v_9.tangent_0, v_9.position_0, v_9.texCoord01_0, frameView_0, faceSign_2);
        float3 t_14 = (_S2097 * _S2098 - _S2099 * _S2100) * frame_4[int(0)] - (_S2099 * _S2098 + _S2097 * _S2100) * frame_4[int(1)];
        float3 t_15 = t_14 - normal_95 * dot(normal_95, t_14);
        if((dot(t_15, t_15)) > 9.99999993922529029e-09f)
        {
            surface_25.anisotropy_2 = saturate(thickness_7);
            float3 _S2101 = normalize(t_15);
            surface_25.anisotropyT_0 = _S2101;
            surface_25.anisotropyB_0 = cross(normal_95, _S2101);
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
        float3 t_16 = float3(oceanAlong_0.x, 0.0f, oceanAlong_0.y);
        float3 t_17 = t_16 - normal_95 * dot(normal_95, t_16);
        if((dot(t_17, t_17)) > 9.99999993922529029e-09f)
        {
            surface_25.anisotropy_2 = oceanAnisotropy_0 * _S2086;
            float3 _S2102 = normalize(t_17);
            surface_25.anisotropyT_0 = _S2102;
            surface_25.anisotropyB_0 = cross(normal_95, _S2102);
        }
    }
    surface_25.iridescence_1 = 0.0f;
    surface_25.iridescenceFresnel_0 = _S2089;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {
        float4 _S2103 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;
        surface_25.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S2082 & 8388608U) != 0U)
        {
            surface_25.iridescence_1 = surface_25.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, v_9.texCoord01_0).x;
        }
        float _S2104 = _S2103.w;
        if((_S2082 & 16777216U) != 0U)
        {
            thickness_7 = lerp(_S2103.z, _S2104, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, v_9.texCoord01_0).x);
        }
        else
        {
            thickness_7 = _S2104;
        }
        surface_25.iridescenceFresnel_0 = IridescenceFresnel_0(outsideIor_2, _S2103.y, max(dot(normal_95, view_62), 9.9999997473787516e-05f), thickness_7, surface_25.f0_4);
    }
    surface_25.diffuseTransmission_1 = 0.0f;
    surface_25.diffuseTransmissionColor_0 = _S2089;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {
        float4 _S2105 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;
        surface_25.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S2082 & 67108864U) != 0U)
        {
            surface_25.diffuseTransmission_1 = surface_25.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, v_9.texCoord01_0).x;
        }
        surface_25.diffuseTransmissionColor_0 = _S2105.xyz;
        if((_S2082 & 134217728U) != 0U)
        {
            surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, v_9.texCoord01_0).xyz;
        }
    }
    float3 _S2106 = (float3)1.0f;
    if((surface_25.diffuseTransmission_1) > 0.0f)
    {
        float4 _S2107 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;
        float thickness_8 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S2082 & 524288U) != 0U)
        {
            thickness_7 = thickness_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_9.texCoord01_0).x;
        }
        else
        {
            thickness_7 = thickness_8;
        }
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S2107.z, thickness_7 * input_0.modelScale_0);
    }
    else
    {
        unlitEmissive_0 = _S2106;
    }
    surface_25.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_25.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S2082 & 536870912U) != 0U)
        {
            surface_25.retroreflection_1 = surface_25.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, v_9.texCoord01_0).x;
        }
    }
    float3 value_7;
    bool _S2108 = DebugSurfaceValue_0(debugView_5, color_20.xyz, normal_95, geometryNormal_20, surface_25.roughness_11, metallic_8, occlusion_2, input_0.materialId_2, v_9.texCoord01_0.xy, value_7);
    if(_S2108)
    {
        return float4(value_7, color_20.w);
    }
    float3 scattered_1 = _S2089;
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
        float3 _S2109 = MultiscatterColor_0(input_0.materialId_2, v_9.texCoord01_0);
        if(scatterPass_0)
        {
            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, v_9.position_0);
            if(measured_0 >= 0.0f)
            {
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);
            }
            float3 _S2110 = ScatterLight_0(surface_25, view_62, v_9.position_0, _S2109, unlitEmissive_0);
            return float4(_S2110, float(input_0.materialId_2 + 1U));
        }
        bool _S2111 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);
        if(!_S2111)
        {
            float3 _S2112 = ScatterLight_0(surface_25, view_62, v_9.position_0, _S2109, unlitEmissive_0);
            scattered_1 = _S2112;
        }
        scattered_1 = scattered_1 * ((1.0f - metallic_8) * (1.0f - surface_25.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_25, view_62)));
        unlitEmissive_0 = _S2089;
    }
    else
    {
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
    }
    float _S2113 = 1.0f - metallic_8;
    surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S2113 * (1.0f - transmission_2));
    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_25, view_62));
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
        float3 below_10 = ShadeSeaBelow_0(surface_25, view_62, v_9.position_0, oceanFoam_0);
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
    float4  traced_5[int(5)];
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
        traced_5[rayIt_2] = (float4)0.0f;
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
        bool _S2114 = FragmentHelper_0();
        unlit_0 = !_S2114;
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
            directions_1[rayIt_2] = _S2089;
            rayIt_2 = rayIt_2 + 1U;
        }
        float  shares_6[int(2)];
        SharpReflections_0(surface_25, view_62, directions_1[0U], shares_6[int(0)], directions_1[1U], shares_6[int(1)]);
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
            uint _S2115 = 2U + channel_1;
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
                bool _S2116 = TransmittedTraced_0(normal_95, view_62, v_9.position_0, surface_25.roughness_11, oceanUp_0[channel_1], transmissionThickness_0, viewId_8, channel_1, directions_1[_S2115]);
                _S2083 = _S2116;
            }
            else
            {
                _S2083 = false;
            }
            tracing_0[_S2115] = _S2083;
            channel_1 = channel_1 + 1U;
        }
        TracedFragmentRays_0(v_9.position_0, geometryNormal_20, directions_1, tracing_0, TransmissionSolid_0(transmissionThickness_0), gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, traced_5);
        if(transmission_2 > 0.0f)
        {
            GlassLight_0(surface_25.roughness_11, dispersion_1, traced_5);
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
            float3 channelLight_0 = TransmittedLight_0(normal_95, view_62, v_9.position_0, surface_25.roughness_11, oceanUp_0[channel_1], transmissionThickness_0, gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, viewId_8, traced_5[2U + channel_1]);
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
        surface_25.transmitted_0 = transmission_2 * _S2113 * color_20.xyz * light_60;
    }
    float3 shaded_0 = Shade_0(surface_25, view_62, v_9.position_0, traced_5[0U], traced_5[1U]);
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
    uint2 _S2117 = uint2(round(saturate(away_0 * 0.5f + 0.5f) * 255.0f));
    gSetGlobalBuffers_gOceanBeam_0[pixel_16.y * gPushConstants_0.framebufferWidth_0 + pixel_16.x] = uint2((halves_1.x) | ((halves_1.y) << 16U), ((halves_1.z) | ((_S2117.x) << 16U)) | ((_S2117.y) << 24U));
    return;
}

float3 BackdropHorizon_0(int _S2118, float3 _S2119, float _S2120)
{
    if((gPushConstants_0.environmentBackdrop_0) == 0U)
    {
        return (float3)0.20000000298023224f;
    }
    float across_13 = length(_S2119.xz);
    float3 horizon_0;
    if(across_13 > 9.99999997475242708e-07f)
    {
        horizon_0 = float3(_S2119.x, 0.0f, _S2119.z) / across_13;
    }
    else
    {
        horizon_0 = float3(0.0f, 0.0f, -1.0f);
    }
    float3 d_18 = EnvironmentDirection_0(horizon_0);
    float3 glow_1;
    if((gSetModelInstances_gEnvironment_0[_S2118].skySunRadiance_0.w) > 0.0f)
    {
        glow_1 = SkyGlow_0(_S2118, d_18);
    }
    else
    {
        glow_1 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S2118].textureId_0].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S2118].samplerId_0], EnvironmentCoordinates_0(d_18), 0.0f).xyz;
    }
    float3 glow_2 = glow_1 * gPushConstants_0.environmentIntensity_0;
    float3 fogLight_7;
    float3 fogTransmittance_6;
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), horizon_0, _S2120, 0.0f, 1.0f, fogLight_7, fogTransmittance_6);
    return glow_2 * fogTransmittance_6 + fogLight_7;
}

float3 GroundHorizonHaze_0(float3 color_21, float3 position_108, uint viewId_9)
{
    uint frameIndex_23 = gPushConstants_0.frameIndex_0;
    StructuredBuffer<AerialPerspectiveData_0 > _S2121 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];
    bool _S2122;
    if((_S2121[int(0)].enabled_2) == 0U)
    {
        _S2122 = true;
    }
    else
    {
        _S2122 = (_S2121[int(0)].fog_0.x) <= 0.0f;
    }
    if(_S2122)
    {
        return color_21;
    }
    float3 eye_2 = gSetView_gViewData_0[frameIndex_23][viewId_9].eyePosition_0.xyz;
    float3 ray_8 = position_108 - eye_2;
    float distance_14 = length(ray_8);
    if(distance_14 <= 0.0f)
    {
        _S2122 = true;
    }
    else
    {
        _S2122 = (ray_8.y) >= 0.0f;
    }
    if(_S2122)
    {
        return color_21;
    }
    float _S2123 = eye_2.y;
    return lerp(color_21, BackdropHorizon_0(int(0), ray_8, _S2123), (float3)(1.0f - exp(- FogDepthToSky_1(frameIndex_23, int(0), AerialPerspectiveAltitude_0(frameIndex_23, int(0), _S2123), 1.0f) / max(- ray_8.y / distance_14, 9.9999997473787516e-05f))));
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
    bool _S2124;
    if(debugView_6 == 31U)
    {
        _S2124 = true;
    }
    else
    {
        _S2124 = debugView_6 == 32U;
    }
    if(_S2124)
    {
        _S2124 = true;
    }
    else
    {
        _S2124 = debugView_6 == 33U;
    }
    if(_S2124)
    {
        ShadowTraceData_0 _S2125 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));
        if(!gFragmentShadowMask_0)
        {
            _S2124 = true;
        }
        else
        {
            _S2124 = (_S2125.lights_0.x) == 4294967295U;
        }
        if(_S2124)
        {
            return float4(1.0f, 0.0f, 1.0f, 1.0f);
        }
        return float4(pow((float3)gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0))).x, (float3)2.2000000476837158f), 1.0f);
    }
    if(!MaterialOcean_0(input_1.materialId_2))
    {
        LightWaterAt_0(input_1.vertex_0.position_0);
    }
    float4 _S2126 = ShadeFragment_0(input_1, isFrontFace_1, false);
    float4 color_22 = _S2126;
    if(OceanBeamApart_0())
    {
        color_22.xyz = max(color_22.xyz - gShadingFocused_0, (float3)0.0f);
        OceanBeamStore_0(pixel_17, gShadingBeam_0, gShadingAway_0);
    }
    if((gSetMaterial_gMaterialData_0[input_1.materialId_2].checker_0) != 0.0f)
    {
        _S2124 = debugView_6 == 0U;
    }
    else
    {
        _S2124 = false;
    }
    if(_S2124)
    {
        color_22.xyz = GroundHorizonHaze_0(color_22.xyz, input_1.vertex_0.position_0, viewId_10);
    }
    return float4(min(color_22.xyz, (float3)65000.0f), 1.0f);
}

float TransmissiveMotionReactivity_0(VertexOutput_0 input_2)
{
    StructuredBuffer<ViewData_0 > _S2127 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];
    uint _S2128 = gPushConstants_0.viewId_0;
    float4 current_2 = mul(_S2127[_S2128].viewProjection_1, float4(input_2.vertex_0.position_0, 1.0f));
    float4 previous_4 = mul(_S2127[_S2128].viewProjection_1, float4(input_2.previousPosition_0, 1.0f));
    float _S2129 = current_2.w;
    bool _S2130;
    if(_S2129 <= 0.0f)
    {
        _S2130 = true;
    }
    else
    {
        _S2130 = (previous_4.w) <= 0.0f;
    }
    if(_S2130)
    {
        return 0.0f;
    }
    return saturate(length((previous_4.xy / previous_4.w - current_2.xy / _S2129) * 0.5f * _S2127[_S2128].viewport_0.zw));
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
    float4 _S2131 = MainColor_0(input_3, isFrontFace_2, uint2(input_3.hPos_0.xy), gPushConstants_0.viewId_0);
    output_0.color_23 = _S2131;
    if(gShadingTransmissive_0)
    {
        output_0.color_23[int(3)] = output_0.color_23[int(3)] + TransmissiveMotionReactivity_0(input_3);
    }
    output_0.glass_6 = gFragmentGlass_0;
    return output_0;
}

