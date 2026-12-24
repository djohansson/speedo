#pragma pack_matrix(column_major)
#ifdef SLANG_HLSL_ENABLE_NVAPI
#include "nvHLSLExtns.h"
#endif

#ifndef __DXC_VERSION_MAJOR
// warning X3557: loop doesn't seem to do anything, forcing loop to unroll
#pragma warning(disable : 3557)
#endif


#line 195 "src/gfx/shaders/types/frame.h"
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


#line 20 "src/gfx/shaders/bindings.slang"
cbuffer gPushConstants_0 : register(b0)
{
    PushConstants_0 gPushConstants_0;
}

#line 75 "src/gfx/shaders/types/materials.h"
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


#line 191 "src/gfx/shaders/bindings.slang"
StructuredBuffer<MaterialData_0 > gSetMaterial_gMaterialData_0 : register(t0, space6);


#line 22 "src/gfx/shaders/types/materials.h"
struct TextureView_0
{
    float4 uTransform_0;
    float4 vTransform_0;
    uint textureId_0;
    uint samplerId_0;
    uint texCoordSet_0;
    uint flags_1;
};


#line 191 "src/gfx/shaders/bindings.slang"
StructuredBuffer<TextureView_0 > gSetMaterial_gTextureViews_0 : register(t1, space6);


#line 143 "src/gfx/shaders/types/materials.h"
struct ModelInstance_0
{
    float4x4 modelTransform_0;
    float4x4 inverseTransposeModelTransform_0;
};


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<ModelInstance_0 >  gSetModelInstances_gModelInstances_0[int(4)] : register(t0, space7);


#line 52 "src/gfx/shaders/types/lights.h"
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


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<LightData_0 > gSetModelInstances_gLights_0 : register(t4, space7);


#line 92 "src/gfx/shaders/types/sky.h"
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


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<EnvironmentData_0 > gSetModelInstances_gEnvironment_0 : register(t13, space7);


#line 85 "src/gfx/shaders/types/lights.h"
struct ShadowData_0
{
    float4x4 viewProjection_0;
    float4x4 inverseViewProjection_0;
    float4 atlasRect_0;
    float4 params_0;
    uint4 lightViews_0;
};


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<ShadowData_0 >  gSetModelInstances_gShadowViews_0[int(4)] : register(t14, space7);


#line 361
StructuredBuffer<uint >  gSetModelInstances_gLightShadows_0[int(4)] : register(t18, space7);


#line 222 "src/gfx/shaders/types/lights.h"
struct ClusterView_0
{
    float4 depthPlane_0;
    float depthInverseUnit_0;
    float depthScale_0;
    uint enabled_0;
    uint padding_0;
};


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<ClusterView_0 >  gSetModelInstances_gClusterViews_0[int(4)] : register(t22, space7);


#line 361
StructuredBuffer<uint2 >  gSetModelInstances_gClusters_0[int(4)] : register(t26, space7);


#line 361
StructuredBuffer<uint >  gSetModelInstances_gClusterLights_0[int(4)] : register(t30, space7);


#line 236 "src/gfx/shaders/types/gi.h"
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


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<GiData_0 >  gSetModelInstances_gGi_0[int(4)] : register(t54, space7);


#line 206 "src/gfx/shaders/types/gi.h"
struct GiVoxel_0
{
    uint albedo_0;
    uint normal_0;
    uint emissionRG_0;
    uint emissionB_0;
};


#line 361 "src/gfx/shaders/bindings.slang"
RWStructuredBuffer<GiVoxel_0 > gSetModelInstances_gGiVoxels_0 : register(u15, space7);


#line 361
RWStructuredBuffer<uint2 > gSetModelInstances_gGiRadiance_0 : register(u16, space7);


#line 361
RWStructuredBuffer<uint2 > gSetModelInstances_gGiDirect_0 : register(u17, space7);


#line 361
RWStructuredBuffer<uint2 > gSetModelInstances_gGiKept_0 : register(u18, space7);


#line 361
RWStructuredBuffer<uint > gSetModelInstances_gGiAhead_0 : register(u19, space7);


#line 361
RWStructuredBuffer<uint > gSetModelInstances_gGiWorld_0 : register(u20, space7);


#line 361
RWStructuredBuffer<float4 > gSetModelInstances_gGiIrradiance_0 : register(u22, space7);


#line 361
StructuredBuffer<uint2 >  gSetModelInstances_gGiLightCells_0[int(4)] : register(t62, space7);


#line 361
StructuredBuffer<uint >  gSetModelInstances_gGiLightIndices_0[int(4)] : register(t66, space7);


#line 361
RWStructuredBuffer<uint > gSetModelInstances_gGiProbeDepth_0 : register(u23, space7);


#line 361
RWStructuredBuffer<GiVoxel_0 > gSetModelInstances_gGiStaticVoxels_0 : register(u24, space7);


#line 361
RWStructuredBuffer<uint > gSetModelInstances_gGiFlags_0 : register(u25, space7);


#line 361
RWStructuredBuffer<uint >  gSetModelInstances_gGiStatistics_0[int(4)] : register(u26, space7);


#line 361
StructuredBuffer<float4 >  gSetModelInstances_gBvhMovingTriangles_0[int(4)] : register(t74, space7);


#line 104 "src/gfx/shaders/types/lights.h"
struct EmitterTriangle_0
{
    float4 corner_0;
    float4 edge1_0;
    float4 edge2_0;
};


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<EmitterTriangle_0 >  gSetModelInstances_gEmitters_0[int(4)] : register(t78, space7);


#line 119 "src/gfx/shaders/types/lights.h"
struct EmitterNode_0
{
    float4 low_0;
    float4 high_0;
    float4 axis_0;
};


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<EmitterNode_0 >  gSetModelInstances_gEmitterTree_0[int(4)] : register(t82, space7);


#line 70 "src/gfx/shaders/types/lights.h"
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


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<ShadowTraceData_0 >  gSetModelInstances_gShadowTrace_0[int(4)] : register(t86, space7);


#line 136 "src/gfx/shaders/types/lights.h"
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


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<EmitterData_0 >  gSetModelInstances_gEmitterData_0[int(4)] : register(t90, space7);


#line 361
RWStructuredBuffer<uint4 > gSetModelInstances_gEmitterReservoirs_0 : register(u41, space7);


#line 361
RWStructuredBuffer<uint > gSetModelInstances_gEmitterCausticCells_0 : register(u48, space7);


#line 134 "src/gfx/shaders/types/sky.h"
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


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<AerialPerspectiveData_0 >  gSetModelInstances_gAerialPerspectiveData_0[int(4)] : register(t94, space7);


#line 27 "src/world/shaders/sea.h"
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


#line 112 "src/gfx/shaders/types/ocean.h"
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


#line 361 "src/gfx/shaders/bindings.slang"
StructuredBuffer<OceanData_0 >  gSetModelInstances_gOceanData_0[int(4)] : register(t106, space7);


#line 361
RaytracingAccelerationStructure  gSetModelInstances_gBvhScene_0[int(4)] : register(t110, space7);


#line 176
SamplerState  gSetGlobalSamplers_gSamplers_0[int(64)] : register(s0, space4);


#line 16 "src/gfx/shaders/types/view.h"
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


#line 183 "src/gfx/shaders/bindings.slang"
StructuredBuffer<ViewData_0 >  gSetView_gViewData_0[int(4)] : register(t0, space5);


#line 138
Texture2D<float4 >  gSetGlobalTextures_gTextures_0[int(1024)] : register(t0, space2);


#line 138
Texture3D<float4 >  gSetGlobalTextures_gGiVolumes_0[int(5)] : register(t1025, space2);


#line 138
Texture3D<float4 >  gSetGlobalTextures_gAerialPerspective_0[int(3)] : register(t1031, space2);


#line 138
Texture3D<float4 > gSetGlobalTextures_gFogVolume_0 : register(t1036, space2);


#line 13 "src/asset/shaders/vertex.h"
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


#line 98 "src/gfx/shaders/bindings.slang"
StructuredBuffer<VertexP3fN3fTa4fT014fC4f_0 > gSetGlobalBuffers_gVertexBuffer_0 : register(t0, space1);


#line 98
RWStructuredBuffer<uint > gSetGlobalBuffers_gOitHeads_0 : register(u0, space1);


#line 132 "src/gfx/shaders/types/frame.h"
struct OitNode_0
{
    uint color_2;
    uint alphaDepth_0;
    uint next_0;
};


#line 98 "src/gfx/shaders/bindings.slang"
RWStructuredBuffer<OitNode_0 > gSetGlobalBuffers_gOitNodes_0 : register(u1, space1);


#line 98
RWStructuredBuffer<uint > gSetGlobalBuffers_gOitCounter_0 : register(u2, space1);


#line 98
StructuredBuffer<uint > gSetGlobalBuffers_gIndexBuffer_0 : register(t3, space1);


#line 98
StructuredBuffer<float4 > gSetGlobalBuffers_gBvhTriangles_0 : register(t5, space1);


#line 256 "src/gfx/shaders/gi.slang"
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


#line 39 "src/gfx/shaders/bindings.slang"
bool Skipped_0(uint group_0)
{

    return false;
}


#line 235 "src/gfx/shaders/gi.slang"
bool GiInside_0(int3 voxel_0, uint3 size_1)
{

#line 235
    bool _S1;

    if(all(voxel_0 >= int(0)))
    {

#line 237
        _S1 = all(voxel_0 < int3(size_1));

#line 237
    }
    else
    {

#line 237
        _S1 = false;

#line 237
    }

#line 237
    return _S1;
}


#line 224
uint GiVoxelIndex_0(uint3 voxel_1, uint3 size_2)
{
    return (voxel_1.z * size_2.y + voxel_1.y) * size_2.x + voxel_1.x;
}


#line 19
float2 GiUnpackHalf2_0(uint v_0)
{
    return float2((f16tof32((v_0 & 65535U))), (f16tof32((v_0 >> int(16)))));
}


#line 52
float4 GiUnpackRgba16_0(uint2 v_1)
{
    return float4(GiUnpackHalf2_0(v_1.x), GiUnpackHalf2_0(v_1.y));
}


#line 66
float3 GiFromOctahedral_0(float2 o_0)
{
    float3 _S2 = float3(o_0, 1.0f - abs(o_0.x) - abs(o_0.y));

#line 68
    float3 n_0 = _S2;
    if((_S2.z) < 0.0f)
    {

#line 70
        n_0.xy = (1.0f - abs(n_0.yx)) * select((n_0.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);

#line 69
    }

    return normalize(n_0);
}


#line 185
float3 GiVoxelNormal_0(uint bits_0)
{
    return GiFromOctahedral_0(float2(float((bits_0 >> int(8)) & 2047U) / 2047.0f, float((bits_0 >> int(19)) & 1023U) / 1023.0f) * 2.0f - 1.0f);
}


#line 805
bool GiRadianceApart_0(float a_0)
{
    return (uint(round(a_0 * 8.0f)) & 1U) != 0U;
}


#line 5787
float3 GiVoxelApex_0(GiClipView_0 gi_0, uint index_0, GiVoxel_0 voxel_2, int3 at_0)
{
    float _S3 = gi_0.volumeOrigin_1.w;

#line 5789
    float3 apex_0 = gi_0.volumeOrigin_1.xyz + (float3(at_0) + 0.5f) * _S3;

#line 5789
    float3 apex_1;
    if(((voxel_2.albedo_0) >> int(24)) != 0U)
    {

#line 5790
        apex_1 = apex_0 + GiVoxelNormal_0(voxel_2.normal_0) * min(0.5f * _S3, 0.5f * (GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_0]).w * _S3));

#line 5790
    }
    else
    {

#line 5790
        apex_1 = apex_0;

#line 5790
    }

#line 5795
    return apex_1;
}


#line 241
GiData_0 GiClip_0(uint clip_2)
{
    return gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0].Load(clip_2);
}


#line 30 "src/gfx/shaders/bvh.slang"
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


#line 14 "src/gfx/shaders/bvhtrace.slang"
uint4 BvhRayQueryGeometry_0(uint customIndex_0, uint geometry_0)
{
    return asuint(gSetGlobalBuffers_gBvhTriangles_0.Load(customIndex_0 + geometry_0));
}


#line 147 "src/gfx/shaders/texturing.slang"
float2 ViewTexCoord_0(TextureView_0 view_0, float4 texCoord01_1)
{

#line 147
    float2 _S4;

    if((view_0.texCoordSet_0) == 0U)
    {

#line 149
        _S4 = texCoord01_1.xy;

#line 149
    }
    else
    {

#line 149
        _S4 = texCoord01_1.zw;

#line 149
    }

#line 149
    float3 uv1_0 = float3(_S4, 1.0f);
    return float2(dot(view_0.uTransform_0.xyz, uv1_0), dot(view_0.vTransform_0.xyz, uv1_0));
}


#line 176
float4 SampleViewLevel_0(TextureView_0 view_1, float2 uv_0, float level_2)
{

#line 176
    uint _S5 = view_1.textureId_0;

    return gSetGlobalTextures_gTextures_0[NonUniformResourceIndex(_S5)].SampleLevel(gSetGlobalSamplers_gSamplers_0[NonUniformResourceIndex(view_1.samplerId_0)], uv_0, level_2);
}


#line 701 "src/gfx/shaders/gi.slang"
bool GiAlphaMask_Accept_0(uint flags_4, uint firstIndex_1, float2 barycentrics_1)
{
    if((flags_4 & 4U) != 0U)
    {

#line 704
        return false;
    }

#line 705
    if((flags_4 & 2U) == 0U)
    {

#line 706
        return true;
    }

#line 707
    uint _S6 = flags_4 >> 8U;
    float _S7 = barycentrics_1.x;

#line 708
    float _S8 = barycentrics_1.y;
    float4 texCoord01_2 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(firstIndex_1)).texCoord01_0 * (1.0f - _S7 - _S8) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(firstIndex_1 + 1U)).texCoord01_0 * _S7 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(firstIndex_1 + 2U)).texCoord01_0 * _S8;

#line 709
    uint _S9 = gSetMaterial_gMaterialData_0[_S6].flags_0;

    if(((gSetMaterial_gMaterialData_0[_S6].flags_0) & 1U) != 0U)
    {
        TextureView_0 view_2 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S6].baseColorView_0);
        float4 _S10 = SampleViewLevel_0(view_2, ViewTexCoord_0(view_2, texCoord01_2), 1.0f);

#line 714
        if((_S10.w) < (gSetMaterial_gMaterialData_0[_S6].alphaCutoff_0))
        {

#line 715
            return false;
        }

#line 711
    }

#line 717
    if((_S9 & 2U) != 0U)
    {
        TextureView_0 view_3 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S6].alphaView_0);
        float4 _S11 = SampleViewLevel_0(view_3, ViewTexCoord_0(view_3, texCoord01_2), 1.0f);

#line 720
        if((_S11.x) < (gSetMaterial_gMaterialData_0[_S6].alphaCutoff_0))
        {

#line 721
            return false;
        }

#line 717
    }

#line 723
    return true;
}


#line 55 "src/gfx/shaders/bvh.slang"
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


#line 20 "src/gfx/shaders/bvhtrace.slang"
bool BvhRayQueryMoving_0(uint instance_0)
{

#line 20
    bool _S12;

    if(instance_0 == 1U)
    {

#line 22
        _S12 = true;

#line 22
    }
    else
    {

#line 22
        _S12 = instance_0 == 3U;

#line 22
    }

#line 22
    return _S12;
}



void BvhRayQueryCorners_0(uint instance_1, uint4 geometry_1, uint primitive_1, out float3  corners_0[int(3)])
{
    uint _S13 = gPushConstants_0.frameIndex_0;

#line 29
    uint cornerIt_0 = 0U;
    for(;;)
    {

#line 30
        if(cornerIt_0 < 3U)
        {
        }
        else
        {

#line 30
            break;
        }
        if(BvhRayQueryMoving_0(instance_1))
        {

#line 33
            corners_0[cornerIt_0] = gSetModelInstances_gBvhMovingTriangles_0[_S13].Load(geometry_1.z + primitive_1 * 3U + cornerIt_0).xyz;

#line 32
        }
        else
        {
            corners_0[cornerIt_0] = mul(gSetModelInstances_gModelInstances_0[_S13].Load(geometry_1.z).modelTransform_0, float4(gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(geometry_1.y + primitive_1 * 3U + cornerIt_0)).position_0, 1.0f)).xyz;

#line 32
        }

#line 30
        cornerIt_0 = cornerIt_0 + 1U;

#line 30
    }

#line 39
    return;
}


#line 206
BvhHit_0 BvhTraceInstances_0(float3 origin_0, float3 direction_1, float tmax_1, bool anyHit_0, uint mask_0, out uint instance_2)
{
    instance_2 = 4294967295U;

#line 214
    RayDesc ray_0;
    ray_0.Origin = origin_0;
    ray_0.TMin = 0.0f;
    ray_0.Direction = direction_1;
    ray_0.TMax = tmax_1;
    RayQuery<512U > query_0;
    uint _S14 = gPushConstants_0.frameIndex_0;

#line 220
    uint _S15;

#line 220
    if(anyHit_0)
    {

#line 220
        _S15 = 4U;

#line 220
    }
    else
    {

#line 220
        _S15 = 0U;

#line 220
    }

#line 220
    query_0.TraceRayInline(gSetModelInstances_gBvhScene_0[_S14], _S15, mask_0, ray_0);

#line 225
    for(;;)
    {

#line 225
        bool _S16 = query_0.Proceed();

#line 225
        if(_S16)
        {
        }
        else
        {

#line 225
            break;
        }

#line 231
        uint _S17 = query_0.CandidateInstanceID();

#line 231
        uint _S18 = query_0.CandidateGeometryIndex();

#line 231
        uint4 geometry_2 = BvhRayQueryGeometry_0(_S17, _S18);
        uint _S19 = geometry_2.x;

#line 232
        uint _S20 = geometry_2.y;

#line 232
        uint _S21 = query_0.CandidatePrimitiveIndex();

#line 232
        uint _S22 = _S20 + _S21 * 3U;

#line 232
        float2 _S23 = query_0.CandidateTriangleBarycentrics();

#line 232
        bool _S24 = GiAlphaMask_Accept_0(_S19, _S22, _S23);

#line 232
        if(_S24)
        {

#line 233
            query_0.CommitNonOpaqueTriangleHit();

#line 232
        }

#line 225
    }

#line 238
    uint _S25 = query_0.CommittedStatus();

#line 238
    if(_S25 != 1U)
    {

#line 239
        return BvhNothing_0(tmax_1);
    }

#line 240
    uint _S26 = query_0.CommittedInstanceIndex();

#line 240
    instance_2 = _S26;
    uint _S27 = query_0.CommittedInstanceID();

#line 241
    uint _S28 = query_0.CommittedGeometryIndex();

#line 241
    uint4 geometry_3 = BvhRayQueryGeometry_0(_S27, _S28);
    uint primitive_2 = query_0.CommittedPrimitiveIndex();

    uint _S29 = query_0.CommittedInstanceIndex();

#line 243
    float3  corners_1[int(3)];
    BvhRayQueryCorners_0(_S29, geometry_3, primitive_2, corners_1);
    BvhHit_0 hit_1 = BvhNothing_0(tmax_1);
    float _S30 = query_0.CommittedRayT();

#line 246
    hit_1.t_0 = _S30;
    float2 _S31 = query_0.CommittedTriangleBarycentrics();

#line 247
    hit_1.barycentrics_0 = _S31;
    hit_1.primitive_0 = primitive_2;
    hit_1.flags_3 = geometry_3.x;
    hit_1.firstIndex_0 = geometry_3.y + primitive_2 * 3U;
    bool _S32 = BvhRayQueryMoving_0(_S26);

#line 251
    hit_1.moves_0 = _S32;
    if(!_S32)
    {

#line 253
        hit_1.modelInstance_0 = geometry_3.z;

#line 252
    }

    hit_1.normalInstance_0 = geometry_3.w;
    float3 normal_3 = normalize(cross(corners_1[int(1)] - corners_1[int(0)], corners_1[int(2)] - corners_1[int(0)]));
    bool _S33 = (dot(normal_3, direction_1)) < 0.0f;

#line 256
    hit_1.frontFace_0 = _S33;

#line 256
    float3 _S34;
    if(_S33)
    {

#line 257
        _S34 = normal_3;

#line 257
    }
    else
    {

#line 257
        _S34 = - normal_3;

#line 257
    }

#line 257
    hit_1.normal_2 = _S34;
    return hit_1;
}


#line 144
BvhHit_0 BvhTraceInstances_1(float3 origin_1, float3 direction_2, float tmax_2, bool anyHit_1, uint mask_1)
{
    uint instance_3;

#line 146
    BvhHit_0 _S35 = BvhTraceInstances_0(origin_1, direction_2, tmax_2, anyHit_1, mask_1, instance_3);
    return _S35;
}


#line 118
BvhHit_0 BvhTraceScene_0(float3 origin_2, float3 direction_3, float tmax_3, bool anyHit_2, bool moving_1)
{

#line 118
    uint _S36;


    if(moving_1)
    {

#line 121
        _S36 = 3U;

#line 121
    }
    else
    {

#line 121
        _S36 = 1U;

#line 121
    }

#line 121
    BvhHit_0 _S37 = BvhTraceInstances_1(origin_2, direction_3, tmax_3, anyHit_2, _S36);

#line 120
    return _S37;
}


#line 731 "src/gfx/shaders/gi.slang"
BvhHit_0 GiTraceTriangles_0(GiData_0 gi_1, float3 origin_3, float3 direction_4, float tmax_4, bool anyHit_3, bool moving_2, bool count_1)
{

#line 731
    bool _S38;


    if(moving_2)
    {

#line 734
        _S38 = (gi_1.bvhMoving_0) != 0U;

#line 734
    }
    else
    {

#line 734
        _S38 = false;

#line 734
    }

#line 734
    BvhHit_0 _S39 = BvhTraceScene_0(origin_3, direction_4, tmax_4, anyHit_3, _S38);

#line 734
    return _S39;
}


#line 50 "src/gfx/shaders/bvh.slang"
bool BvhHitSomething_0(BvhHit_0 hit_2)
{
    return (hit_2.primitive_0) != 4294967295U;
}


#line 5807 "src/gfx/shaders/gi.slang"
bool GiPointSees_0(GiClipView_0 gi_2, float3 from_0, float3 point_0)
{
    float3 way_0 = point_0 - from_0;
    float distance_0 = length(way_0);
    if(distance_0 <= 9.9999997473787516e-06f)
    {

#line 5812
        return true;
    }

#line 5813
    BvhHit_0 _S40 = GiTraceTriangles_0(GiClip_0(gi_2.clip_1), from_0, way_0 / distance_0, distance_0, true, true, false);

#line 5813
    return !BvhHitSomething_0(_S40);
}


#line 5801
bool GiApexSees_0(GiClipView_0 gi_3, uint index_1, GiVoxel_0 voxel_3, int3 at_1, float3 point_1)
{
    bool _S41 = GiPointSees_0(gi_3, GiVoxelApex_0(gi_3, index_1, voxel_3, at_1), point_1);

#line 5803
    return _S41;
}


#line 197
float GiVoxelPlane_0(uint bits_1)
{
    return float(bits_1 & 255U) / 255.0f * 2.0f - 1.5f;
}


#line 889
bool GiHitVoxel_0(GiClipView_0 clip_3, float3 coordinate_0, float3 normal_4, float3 from_1, out uint index_2, out float4 radiance_0, out GiVoxel_0 voxel_4, out bool last_0)
{

    bool _S42 = !Skipped_0(64U);
    bool _S43 = !Skipped_0(128U);
    uint3 _S44 = clip_3.volumeSize_1.xyz;
    index_2 = 0U;
    radiance_0 = (float4)0.0f;

#line 896
    voxel_4.albedo_0 = 0U;

#line 896
    voxel_4.normal_0 = 0U;

#line 896
    voxel_4.emissionRG_0 = 0U;

#line 896
    voxel_4.emissionB_0 = 0U;

    last_0 = false;

#line 903
    float3 point_2 = coordinate_0 + normal_4 * 0.5f;
    int3 _S45 = int3(floor(point_2));
    float3 within_0 = point_2 - float3(_S45) - 0.5f;
    float3 _S46 = abs(within_0);

#line 906
    float3 nearness_0 = _S46;

#line 906
    bool _S47;


    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {

#line 909
        _S47 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) != 0U;

#line 909
    }
    else
    {

#line 909
        _S47 = false;

#line 909
    }
    float3 _S48 = clip_3.volumeOrigin_1.xyz + (coordinate_0 + normal_4 * 0.10000000149011612f) * clip_3.volumeOrigin_1.w;

#line 910
    bool look_0 = false;

#line 910
    uint refused_0 = 4294967295U;

#line 910
    uint other_0 = 4294967295U;

#line 910
    uint candidateIt_0 = 0U;

#line 916
    for(;;)
    {

#line 916
        if(candidateIt_0 < 9U)
        {
        }
        else
        {

#line 916
            break;
        }

        bool beside_0 = candidateIt_0 >= 3U;

#line 919
        bool _S49;

#line 919
        bool apart_0;

#line 919
        uint refused_1;

#line 919
        int3 at_2;
        if(!beside_0)
        {
            float  kOffsets_0[int(3)] = { 0.5f, 0.0f, 1.0f };

#line 922
            at_2 = int3(floor(coordinate_0 + normal_4 * kOffsets_0[candidateIt_0]));

#line 920
        }
        else
        {

#line 927
            if(!look_0)
            {

#line 927
                _S49 = true;

#line 927
            }
            else
            {

#line 927
                _S49 = !_S43;

#line 927
            }

#line 927
            if(_S49)
            {

#line 928
                break;
            }

#line 929
            if(candidateIt_0 == 6U)
            {

#line 930
                nearness_0 = _S46;

#line 929
            }

            if((nearness_0.x) >= (nearness_0.y))
            {

#line 931
                apart_0 = (nearness_0.x) >= (nearness_0.z);

#line 931
            }
            else
            {

#line 931
                apart_0 = false;

#line 931
            }

#line 931
            if(apart_0)
            {

#line 931
                refused_1 = 0U;

#line 931
            }
            else
            {

#line 931
                if((nearness_0.y) >= (nearness_0.z))
                {

#line 931
                    refused_1 = 1U;

#line 931
                }
                else
                {

#line 931
                    refused_1 = 2U;

#line 931
                }

#line 931
            }
            int3 step_0 = int3(int(0), int(0), int(0));

#line 932
            uint _S50 = refused_1;

#line 932
            int _S51;
            if(((within_0[refused_1]) >= 0.0f) == (candidateIt_0 < 6U))
            {

#line 933
                _S51 = int(1);

#line 933
            }
            else
            {

#line 933
                _S51 = int(-1);

#line 933
            }

#line 933
            step_0[_S50] = _S51;
            nearness_0[refused_1] = -1.0f;

#line 934
            at_2 = _S45 + step_0;

#line 920
        }

#line 937
        if(!GiInside_0(at_2, _S44))
        {

#line 938
            candidateIt_0 = candidateIt_0 + 1U;

#line 916
            continue;
        }

#line 939
        uint candidate_0 = clip_3.voxelFirst_1 + GiVoxelIndex_0(uint3(at_2), _S44);
        float4 found_0 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[candidate_0]);
        float _S52 = found_0.w;

#line 941
        if(_S52 <= 0.0f)
        {

#line 942
            candidateIt_0 = candidateIt_0 + 1U;

#line 916
            continue;
        }

#line 943
        GiVoxel_0 met_0 = gSetModelInstances_gGiVoxels_0[candidate_0];

#line 954
        bool drawn_0 = ((gSetModelInstances_gGiVoxels_0[candidate_0].normal_0) & 2147483648U) != 0U;
        float3 facing_0 = GiVoxelNormal_0(gSetModelInstances_gGiVoxels_0[candidate_0].normal_0);
        bool same_0 = (dot(normal_4, facing_0)) >= 0.5f;
        if(_S42)
        {

#line 957
            _S49 = _S47;

#line 957
        }
        else
        {

#line 957
            _S49 = false;

#line 957
        }

#line 957
        if(_S49)
        {

#line 957
            apart_0 = GiRadianceApart_0(_S52);

#line 957
        }
        else
        {

#line 957
            apart_0 = false;

#line 957
        }

#line 957
        bool _S53;



        if(apart_0)
        {

#line 961
            bool _S54 = GiApexSees_0(clip_3, candidate_0, met_0, at_2, _S48);

#line 961
            _S53 = !_S54;

#line 961
        }
        else
        {

#line 961
            _S53 = false;

#line 961
        }

#line 961
        bool behind_0;

#line 961
        if(_S53)
        {
            if(apart_0)
            {

#line 964
                candidateIt_0 = candidateIt_0 + 1U;

#line 916
                continue;
            }

#line 916
            behind_0 = true;

#line 961
        }
        else
        {

#line 961
            behind_0 = false;

#line 961
        }

#line 967
        if(behind_0)
        {

#line 967
            look_0 = true;


            candidateIt_0 = candidateIt_0 + 1U;

#line 916
            continue;
        }

#line 916
        bool _S55;

#line 972
        if(_S52 < 0.75f)
        {

#line 972
            _S55 = true;

#line 972
        }
        else
        {

#line 972
            if(!drawn_0)
            {

#line 972
                _S55 = !same_0;

#line 972
            }
            else
            {

#line 972
                _S55 = false;

#line 972
            }

#line 972
        }

#line 972
        if(_S55)
        {
            if(refused_0 == 4294967295U)
            {

#line 974
                refused_1 = candidate_0;

#line 974
            }
            else
            {

#line 974
                refused_1 = refused_0;

#line 974
            }

#line 974
            look_0 = true;

#line 974
            refused_0 = refused_1;


            candidateIt_0 = candidateIt_0 + 1U;

#line 916
            continue;
        }

#line 916
        bool _S56;

#line 979
        if(beside_0)
        {

#line 979
            if(drawn_0)
            {

#line 979
                _S56 = same_0;

#line 979
            }
            else
            {

#line 979
                _S56 = false;

#line 979
            }

#line 979
            bool _S57;

#line 979
            if(_S56)
            {

#line 979
                _S57 = (abs(dot(coordinate_0 - (float3(at_2) + 0.5f), facing_0) - GiVoxelPlane_0(met_0.normal_0))) < 0.25f;

#line 979
            }
            else
            {

#line 979
                _S57 = false;

#line 979
            }

#line 979
            _S56 = !_S57;

#line 979
        }
        else
        {

#line 979
            _S56 = false;

#line 979
        }

#line 979
        if(_S56)
        {
            if(other_0 == 4294967295U)
            {

#line 981
                refused_1 = candidate_0;

#line 981
            }
            else
            {

#line 981
                refused_1 = other_0;

#line 981
            }

#line 981
            other_0 = refused_1;

            candidateIt_0 = candidateIt_0 + 1U;

#line 916
            continue;
        }

#line 985
        index_2 = candidate_0;
        radiance_0 = found_0;
        voxel_4 = met_0;
        return true;
    }
    if(other_0 != 4294967295U)
    {

#line 990
        refused_0 = other_0;

#line 990
    }

#line 990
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


#line 273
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


#line 1012
bool GiHitVoxelFrom_0(uint first_0, uint clipCount_2, float3 position_1, float3 normal_5, float3 from_2, out uint index_3, out float4 radiance_1, out GiVoxel_0 voxel_5, out uint clipIndex_0)
{

#line 1012
    uint _S58;

    bool _S59 = !Skipped_0(256U);
    clipIndex_0 = first_0;
    index_3 = 0U;
    radiance_1 = (float4)0.0f;

#line 1017
    voxel_5.albedo_0 = 0U;

#line 1017
    voxel_5.normal_0 = 0U;

#line 1017
    voxel_5.emissionRG_0 = 0U;

#line 1017
    voxel_5.emissionB_0 = 0U;

#line 1017
    uint clipIt_0 = first_0;


    for(;;)
    {

#line 1020
        uint _S60 = clipIt_0 + 1U;

#line 1020
        _S58 = _S60;

#line 1020
        if(_S60 < clipCount_2)
        {
        }
        else
        {

#line 1020
            break;
        }
        GiClipView_0 view_5 = GiClipViewAt_0(clipIt_0);
        if(all((abs(position_1 - view_5.fadeCenter_1.xyz)) < (view_5.fadeExtent_1.xyz)))
        {

#line 1024
            break;
        }

#line 1020
        clipIt_0 = _S60;

#line 1020
    }

#line 1020
    uint _S61;

#line 1027
    if(_S59)
    {

#line 1027
        _S61 = clipCount_2;

#line 1027
    }
    else
    {

#line 1027
        _S61 = min(_S58, clipCount_2);

#line 1027
    }

#line 1027
    bool any_0 = false;
    for(;;)
    {

#line 1028
        if(clipIt_0 < _S61)
        {
        }
        else
        {

#line 1028
            break;
        }
        GiClipView_0 clip_5 = GiClipViewAt_0(clipIt_0);

#line 1035
        float3 _S62 = clip_5.volumeOrigin_1.xyz;

#line 1035
        float _S63 = clip_5.volumeOrigin_1.w;

#line 1031
        uint foundIndex_0;
        float4 foundRadiance_0;
        GiVoxel_0 foundVoxel_0;
        bool last_1;
        bool _S64 = GiHitVoxel_0(clip_5, (position_1 - _S62) / _S63, normal_5, (from_2 - _S62) / _S63, foundIndex_0, foundRadiance_0, foundVoxel_0, last_1);

#line 1035
        if(!_S64)
        {

#line 1036
            clipIt_0 = clipIt_0 + 1U;

#line 1028
            continue;
        }

#line 1043
        if((dot(GiVoxelNormal_0(foundVoxel_0.normal_0), normal_5)) < 0.0f)
        {

#line 1044
            clipIt_0 = clipIt_0 + 1U;

#line 1028
            continue;
        }

#line 1028
        bool _S65;

#line 1045
        if(any_0)
        {

#line 1045
            _S65 = last_1;

#line 1045
        }
        else
        {

#line 1045
            _S65 = false;

#line 1045
        }

#line 1045
        if(_S65)
        {

#line 1046
            clipIt_0 = clipIt_0 + 1U;

#line 1028
            continue;
        }

#line 1047
        index_3 = foundIndex_0;
        radiance_1 = foundRadiance_0;
        voxel_5 = foundVoxel_0;
        clipIndex_0 = clipIt_0;

        if(!last_1)
        {

#line 1052
            any_0 = true;
            break;
        }

#line 1053
        any_0 = true;

#line 1028
        clipIt_0 = clipIt_0 + 1U;

#line 1028
    }

#line 1055
    return any_0;
}


#line 1496
float4 GiUnpackRgba8_0(uint v_2)
{
    return float4(float(v_2 & 255U), float((v_2 >> int(8)) & 255U), float((v_2 >> int(16)) & 255U), float(v_2 >> int(24))) / 255.0f;
}


#line 2037
float3 GiKeptLight_0(uint2 kept_0)
{
    uint _S66 = kept_0.x;

#line 2039
    return float3(float(_S66 & 511U), float((_S66 >> int(9)) & 511U), float((_S66 >> int(18)) & 511U)) * (exp2((float(int(_S66 >> int(27)) - int(15) - int(9)))));
}

float3 GiKeptToward_0(uint2 kept_1)
{
    uint _S67 = kept_1.y;

#line 2044
    return float3(float(_S67 & 255U), float((_S67 >> int(8)) & 255U), float((_S67 >> int(16)) & 255U)) / 255.0f * 2.0f - 1.0f;
}



float3 GiKeptIrradiance_0(uint2 kept_2, float3 normal_6)
{
    return GiKeptLight_0(kept_2) * max(dot(normal_6, GiKeptToward_0(kept_2)), 0.0f);
}


#line 1330
float GiAheadLead_0(uint word_0)
{
    return (f16tof32((word_0 & 65535U)));
}


#line 297 "src/gfx/shaders/lights.slang"
float AerialPerspectiveAltitude_0(uint _S68, int _S69, float _S70)
{

#line 35 "src/gfx/shaders/aerialperspective.slang"
    return 0.00050000002374872565f + max(_S70 - gSetModelInstances_gAerialPerspectiveData_0[_S68][_S69].groundHeight_0, 0.0f) * gSetModelInstances_gAerialPerspectiveData_0[_S68][_S69].metersPerUnit_1 * 0.0010000000474974513f;
}


#line 69 "src/world/shaders/air.h"
struct FogMedium_0
{
    float4 fog_1;
    float4 fogBanks_1;
    float4 fogBankPlace_1;
};


#line 41 "src/gfx/shaders/aerialperspective.slang"
FogMedium_0 FogMediumOf_0(uint _S71, int _S72)
{

#line 41
    StructuredBuffer<AerialPerspectiveData_0 > _S73 = gSetModelInstances_gAerialPerspectiveData_0[_S71];

#line 41
    FogMedium_0 medium_0;
    medium_0.fog_1 = _S73[_S72].fog_0;
    medium_0.fogBanks_1 = _S73[_S72].fogBanks_0;
    medium_0.fogBankPlace_1 = _S73[_S72].fogBankPlace_0;
    return medium_0;
}


#line 21 "src/world/shaders/fog.h"
float FogLayerDepthToSky_0(float extinction_0, float height_0, float altitude_0, float rise_0)
{

    return extinction_0 * height_0 * exp(- max(altitude_0, 0.0f) / height_0) / max(rise_0, sqrt(2.0f * height_0 / 19980.529296875f));
}


#line 56
float FogDepthToSky_0(FogMedium_0 medium_1, float altitude_1, float rise_1)
{
    return FogLayerDepthToSky_0(medium_1.fog_1.x, medium_1.fog_1.y, altitude_1, rise_1) + FogLayerDepthToSky_0(medium_1.fog_1.z, medium_1.fog_1.w, altitude_1 - medium_1.fogBankPlace_1.w, rise_1);
}


#line 58
float FogDepthToSky_1(uint _S74, int _S75, float _S76, float _S77)
{

#line 55 "src/gfx/shaders/aerialperspective.slang"
    return FogDepthToSky_0(FogMediumOf_0(_S74, _S75), _S76, _S77);
}


#line 40 "src/world/shaders/fog.h"
float FogLayerDepthAlong_0(float extinction_1, float height_1, float from_3, float to_0, float length_0)
{
    float _S78 = max(from_3, 0.0f);
    float _S79 = max(to_0, 0.0f);
    float a_1 = exp(- _S78 / height_1);
    float b_0 = exp(- _S79 / height_1);
    float _S80 = _S79 - _S78;

#line 46
    float mean_0;

#line 46
    if((abs(_S80)) > (0.0010000000474974513f * height_1))
    {

#line 46
        mean_0 = (a_1 - b_0) * height_1 / _S80;

#line 46
    }
    else
    {

#line 46
        mean_0 = 0.5f * (a_1 + b_0);

#line 46
    }
    return extinction_1 * mean_0 * length_0;
}


#line 66
float FogDepthAlong_0(FogMedium_0 medium_2, float from_4, float to_1, float length_1)
{

    float _S81 = medium_2.fogBankPlace_1.w;

#line 68
    return FogLayerDepthAlong_0(medium_2.fog_1.x, medium_2.fog_1.y, from_4, to_1, length_1) + FogLayerDepthAlong_0(medium_2.fog_1.z, medium_2.fog_1.w, from_4 - _S81, to_1 - _S81, length_1);
}


#line 68
float FogDepthAlong_1(uint _S82, int _S83, float _S84, float _S85, float _S86)
{

#line 65 "src/gfx/shaders/aerialperspective.slang"
    return FogDepthAlong_0(FogMediumOf_0(_S82, _S83), _S84, _S85, _S86);
}


#line 56 "src/gfx/shaders/lights.slang"
float LightFog_0(LightData_0 light_1, float3 position_2, float3 toLight_0)
{
    uint _S87 = gPushConstants_0.frameIndex_0;

#line 58
    StructuredBuffer<AerialPerspectiveData_0 > _S88 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];

#line 58
    bool _S89;
    if((_S88[int(0)].enabled_2) == 0U)
    {

#line 59
        _S89 = true;

#line 59
    }
    else
    {

#line 59
        _S89 = (_S88[int(0)].fog_0.x) <= 0.0f;

#line 59
    }

#line 59
    if(_S89)
    {

#line 60
        return 1.0f;
    }

#line 60
    float _S90 = AerialPerspectiveAltitude_0(_S87, int(0), position_2.y);

    if((light_1.type_0) == 0U)
    {

#line 63
        return exp(- FogDepthToSky_1(_S87, int(0), _S90, toLight_0.y));
    }
    return exp(- FogDepthAlong_1(_S87, int(0), _S90, AerialPerspectiveAltitude_0(_S87, int(0), light_1.positionRange_0.y), distance(light_1.positionRange_0.xyz, position_2) * _S88[int(0)].metersPerUnit_1 * 0.0010000000474974513f));
}


#line 460 "src/gfx/shaders/clouds.slang"
float3 CloudShadowDirection_0(float3 toLight_1)
{
    return normalize(float3(toLight_1.x, max(toLight_1.y, 0.079999998211860657f), toLight_1.z));
}


#line 442
float CloudShadowExtent_0(uint level_3)
{
    return 60.0f / pow(3.0f, float(3U - level_3));
}


#line 13309 "hlsl.meta.slang"
float CloudShadowAt_0(uint _S91, int _S92, float3 _S93, float3 _S94)
{

#line 13309
    StructuredBuffer<AerialPerspectiveData_0 > _S95 = gSetModelInstances_gAerialPerspectiveData_0[_S91];

#line 577 "src/gfx/shaders/clouds.slang"
    if(!((_S95[_S92].cloudShadow_0.x) > 0.0f))
    {

#line 578
        return 1.0f;
    }

#line 579
    float under_0 = _S95[_S92].clouds_0.y - AerialPerspectiveAltitude_0(_S91, _S92, _S93.y);
    if(!(under_0 > 0.0f))
    {

#line 581
        return 1.0f;
    }

#line 582
    float3 along_0 = CloudShadowDirection_0(_S94);

    float2 place_0 = _S93.xz * (_S95[_S92].metersPerUnit_1 * 0.0010000000474974513f) + along_0.xz * (under_0 / along_0.y) - _S95[_S92].cloudShadowPlace_0.xy;
    float2 fromEye_0 = abs(place_0 - _S95[_S92].cloudShadowMiddle_0.xy);
    float _S96 = max(fromEye_0.x, fromEye_0.y);

#line 586
    uint level_4 = 0U;


    for(;;)
    {

#line 589
        if(level_4 < 3U)
        {
        }
        else
        {

#line 589
            break;
        }
        float extent_0 = CloudShadowExtent_0(level_4);
        float half_0 = 0.5f * extent_0;
        float _S97 = half_0 * 0.89999997615814209f;

#line 593
        if(_S96 < _S97)
        {
            uint _S98 = 120U + level_4;

#line 595
            float shadow_0 = gSetGlobalTextures_gTextures_0[_S98].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / extent_0, 0.0f).x;
            float next_1 = smoothstep(half_0 * 0.69999998807907104f, _S97, _S96);

#line 596
            float shadow_1;
            if(next_1 > 0.0f)
            {

#line 597
                shadow_1 = lerp(shadow_0, gSetGlobalTextures_gTextures_0[_S98 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / (extent_0 * 3.0f), 0.0f).x, next_1);

#line 597
            }
            else
            {

#line 597
                shadow_1 = shadow_0;

#line 597
            }

#line 602
            return shadow_1;
        }

#line 589
        level_4 = level_4 + 1U;

#line 589
    }

#line 605
    return gSetGlobalTextures_gTextures_0[123U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], place_0 / 60.0f, 0.0f).x;
}


#line 256 "src/gfx/shaders/lights.slang"
float LightClouds_0(LightData_0 light_2, float3 position_3, float3 toLight_2)
{

    if(Skipped_0(2048U))
    {

#line 260
        return 1.0f;
    }

#line 261
    uint _S99 = gPushConstants_0.frameIndex_0;

#line 261
    StructuredBuffer<AerialPerspectiveData_0 > _S100 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];

#line 261
    bool _S101;
    if(!((_S100[int(0)].cloudShadow_0.x) > 0.0f))
    {

#line 262
        _S101 = true;

#line 262
    }
    else
    {

#line 262
        _S101 = (light_2.type_0) != 0U;

#line 262
    }

#line 262
    if(_S101)
    {

#line 262
        _S101 = true;

#line 262
    }
    else
    {

#line 262
        _S101 = (dot(toLight_2, _S100[int(0)].sun_0.xyz)) < 0.99949997663497925f;

#line 262
    }

#line 262
    if(_S101)
    {

#line 263
        return 1.0f;
    }

#line 264
    return CloudShadowAt_0(_S99, int(0), position_3, toLight_2);
}


#line 8 "src/gfx/shaders/color.h"
float Luminance_0(float3 color_3)
{
    return dot(color_3, float3(0.2125999927520752f, 0.71520000696182251f, 0.072200000286102295f));
}


#line 690 "src/gfx/shaders/gi.slang"
bool GiTracesBvh_0(GiData_0 gi_4)
{
    return (gi_4.trace_0) == 1U;
}


#line 370
float GiFadeBoxExit_0(float4 fadeCenter_2, float4 fadeExtent_2, float3 origin_4, float3 direction_5)
{
    float3 relative_0 = origin_4 - fadeCenter_2.xyz;
    float3 _S102 = fadeExtent_2.xyz;

#line 373
    if(any((abs(relative_0)) > _S102))
    {

#line 374
        return 0.0f;
    }
    float3 distances_0 = (select(direction_5 >= 0.0f, _S102, - _S102) - relative_0) / select((abs(direction_5)) > 9.99999993922529029e-09f, direction_5, (float3)9.99999993922529029e-09f);
    return max(min(distances_0.x, min(distances_0.y, distances_0.z)), 0.0f);
}


#line 116
uint GiVoxelFaces_0(GiVoxel_0 voxel_6)
{
    return ((voxel_6.emissionB_0) >> int(16)) & 3U;
}


#line 549
float GiOccluderHit_0(GiData_0 gi_5, float3 origin_5, float3 direction_6, float distance_1, bool box_0, out bool backface_0)
{

#line 549
    bool left_0;

    backface_0 = false;

#line 551
    uint clipIt_1 = gi_5.clip_0;

#line 551
    float travelled_0 = 0.0f;

    for(;;)
    {

#line 553
        if(clipIt_1 < (gi_5.clipCount_0))
        {
        }
        else
        {

#line 553
            break;
        }
        GiClipView_0 clip_6 = GiClipViewAt_0(clipIt_1);
        uint3 _S103 = clip_6.volumeSize_1.xyz;
        float3 _S104 = origin_5 + direction_6 * travelled_0;

#line 557
        float _S105 = clip_6.volumeOrigin_1.w;

#line 557
        float3 start_0 = (_S104 - clip_6.volumeOrigin_1.xyz) / _S105 + direction_6 * 0.0010000000474974513f;
        int3 _S106 = int3(floor(start_0));

#line 558
        int3 voxel_7 = _S106;
        vector<bool,3> _S107 = direction_6 >= 0.0f;

#line 559
        int3 _S108 = select(_S107, (int3)int(1), (int3)int(-1));
        float3 inverse_0 = 1.0f / max(abs(direction_6), (float3)9.99999993922529029e-09f);

        float3 next_2 = select(_S107, float3(_S106 + int(1)) - start_0, start_0 - float3(_S106)) * inverse_0;

        float _S109 = (distance_1 - travelled_0) / _S105;

#line 564
        float _S110;

        if(box_0)
        {

#line 566
            _S110 = GiFadeBoxExit_0(clip_6.fadeCenter_1, clip_6.fadeExtent_1, _S104, direction_6) / _S105;

#line 566
        }
        else
        {

#line 566
            _S110 = 1.00000001504746622e+30f;

#line 566
        }


        bool _S111 = clipIt_1 > (gi_5.clip_0);

#line 569
        float t_1 = 0.0f;

#line 569
        bool first_1 = _S111;

#line 569
        float passedT_0 = -1.0e+09f;

#line 569
        uint passedNormal_0 = 0U;


        for(;;)
        {

#line 572
            if(t_1 < _S109)
            {
            }
            else
            {

#line 572
                left_0 = false;

#line 572
                break;
            }
            if(!GiInside_0(voxel_7, _S103))
            {

#line 574
                left_0 = true;

#line 574
            }
            else
            {

#line 574
                left_0 = t_1 > _S110;

#line 574
            }

#line 574
            if(left_0)
            {

#line 574
                left_0 = true;


                break;
            }
            GiVoxel_0 found_1 = gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S103)];

#line 579
            bool _S112;
            if(((gSetModelInstances_gGiVoxels_0[clip_6.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_7), _S103)].albedo_0) >> int(24)) != 0U)
            {

#line 580
                _S112 = !first_1;

#line 580
            }
            else
            {

#line 580
                _S112 = false;

#line 580
            }

#line 580
            if(_S112)
            {
                uint faces_0 = GiVoxelFaces_0(found_1);
                if(faces_0 == 2U)
                {

#line 583
                }
                else
                {

#line 583
                    uint normalBits_0;

#line 590
                    if((t_1 - passedT_0) < 2.0f)
                    {

#line 590
                        normalBits_0 = passedNormal_0;

#line 590
                    }
                    else
                    {

#line 590
                        normalBits_0 = found_1.normal_0;

#line 590
                    }
                    float3 normal_7 = GiVoxelNormal_0(normalBits_0);
                    if((travelled_0 + t_1) > 0.0f)
                    {

#line 592
                        first_1 = faces_0 != 3U;

#line 592
                    }
                    else
                    {

#line 592
                        first_1 = false;

#line 592
                    }

#line 592
                    if(first_1)
                    {

#line 592
                        first_1 = (dot(normal_7, direction_6)) > 0.0f;

#line 592
                    }
                    else
                    {

#line 592
                        first_1 = false;

#line 592
                    }

#line 592
                    backface_0 = first_1;
                    return travelled_0 + t_1 * _S105;
                }

#line 593
                passedT_0 = t_1;

#line 593
                passedNormal_0 = found_1.normal_0;

#line 580
            }

#line 580
            bool _S113;

#line 597
            if((next_2.x) < (next_2.y))
            {

#line 597
                _S113 = (next_2.x) < (next_2.z);

#line 597
            }
            else
            {

#line 597
                _S113 = false;

#line 597
            }

#line 597
            if(_S113)
            {
                float _S114 = next_2.x;
                next_2[int(0)] = next_2[int(0)] + inverse_0.x;
                voxel_7[int(0)] = voxel_7[int(0)] + _S108.x;

#line 601
                t_1 = _S114;

#line 597
            }
            else
            {

#line 597
                float t_2;

#line 603
                if((next_2.y) < (next_2.z))
                {
                    float _S115 = next_2.y;
                    next_2[int(1)] = next_2[int(1)] + inverse_0.y;
                    voxel_7[int(1)] = voxel_7[int(1)] + _S108.y;

#line 607
                    t_2 = _S115;

#line 603
                }
                else
                {

#line 611
                    float _S116 = next_2.z;
                    next_2[int(2)] = next_2[int(2)] + inverse_0.z;
                    voxel_7[int(2)] = voxel_7[int(2)] + _S108.z;

#line 613
                    t_2 = _S116;

#line 603
                }

#line 603
                t_1 = t_2;

#line 597
            }

#line 597
            first_1 = false;

#line 572
        }

#line 616
        if(!left_0)
        {

#line 617
            return distance_1;
        }

#line 618
        float travelled_1 = travelled_0 + t_1 * _S105;

#line 553
        clipIt_1 = clipIt_1 + 1U;

#line 553
        travelled_0 = travelled_1;

#line 553
    }

#line 620
    return distance_1;
}

float GiOccluderDistance_0(GiData_0 gi_6, float3 origin_6, float3 direction_7, float distance_2)
{
    bool backface_1;
    return GiOccluderHit_0(gi_6, origin_6, direction_7, distance_2, true, backface_1);
}


#line 755
float GiVisibility_0(GiData_0 gi_7, float3 origin_7, float3 direction_8, float distance_3, bool moving_3)
{

#line 755
    float _S117;

    if(GiTracesBvh_0(gi_7))
    {

        BvhHit_0 hit_3 = GiTraceTriangles_0(gi_7, origin_7, direction_8, distance_3, true, moving_3, true);

#line 760
        bool _S118;
        if(BvhHitSomething_0(hit_3))
        {

#line 761
            _S118 = true;

#line 761
        }
        else
        {

#line 761
            _S118 = hit_3.capped_0;

#line 761
        }

#line 761
        if(_S118)
        {

#line 761
            _S117 = 0.0f;

#line 761
        }
        else
        {

#line 761
            _S117 = 1.0f;

#line 761
        }

#line 761
        return _S117;
    }
    if((GiOccluderDistance_0(gi_7, origin_7, direction_8, distance_3)) < distance_3)
    {

#line 763
        _S117 = 0.0f;

#line 763
    }
    else
    {

#line 763
        _S117 = 1.0f;

#line 763
    }

#line 763
    return _S117;
}


#line 1225
float3 GiHitIrradiance_0(GiData_0 gi_8, float3 position_4, float3 normal_8, float random_0, float room_0)
{
    uint frameIndex_1 = gPushConstants_0.frameIndex_0;
    uint lastClip_0 = gi_8.clipCount_0 - 1U;

#line 1233
    float3 _S119 = (float3)0.0f;

#line 1233
    uint3 _S120 = uint3(clamp((position_4 - gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.xyz) / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeOrigin_0.w * float3(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].volumeSize_0.xyz)) * 16.0f, _S119, (float3)15.0f));
    uint2 range_0 = gSetModelInstances_gGiLightCells_0[gPushConstants_0.frameIndex_0].Load(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][lastClip_0].lightCellFirst_0 + (_S120.z * 16U + _S120.y) * 16U + _S120.x);

#line 1240
    uint _S121 = range_0.x;

#line 1240
    float chosenWeight_0 = 0.0f;

#line 1240
    float3 chosen_0 = _S119;

#line 1240
    float3 chosenToLight_0 = _S119;

#line 1240
    float chosenDistance_0 = 0.0f;

#line 1240
    uint lightIt_0 = _S121;

#line 1240
    float total_0 = 0.0f;

#line 1240
    float _S122 = random_0;

#line 1240
    for(;;)
    {

#line 1240
        if(lightIt_0 < (_S121 + range_0.y))
        {
        }
        else
        {

#line 1240
            break;
        }
        LightData_0 light_3 = gSetModelInstances_gLights_0.Load(gSetModelInstances_gGiLightIndices_0[frameIndex_1].Load(lightIt_0));

#line 1242
        float distance_4;

#line 1242
        float attenuation_0;

#line 1242
        float3 toLight_3;



        if((light_3.type_0) == 0U)
        {

#line 1246
            toLight_3 = - light_3.direction_0.xyz;

#line 1246
            distance_4 = 1.00000001504746622e+30f;

#line 1246
            attenuation_0 = 1.0f;

#line 1246
        }
        else
        {

            float3 offset_0 = light_3.positionRange_0.xyz - position_4;
            float _S123 = max(dot(offset_0, offset_0), 9.99999993922529029e-09f);
            float distance_5 = sqrt(_S123);
            float3 toLight_4 = offset_0 / distance_5;
            float attenuation_1 = 1.0f / _S123;
            float _S124 = light_3.positionRange_0.w;

#line 1255
            if(_S124 > 0.0f)
            {
                float ratio_0 = distance_5 / _S124;
                float window_0 = saturate(1.0f - ratio_0 * ratio_0 * ratio_0 * ratio_0);

#line 1258
                distance_4 = attenuation_1 * (window_0 * window_0);

#line 1255
            }
            else
            {

#line 1255
                distance_4 = attenuation_1;

#line 1255
            }

#line 1261
            if((light_3.type_0) == 2U)
            {
                float cone_0 = saturate(dot(light_3.direction_0.xyz, - toLight_4) * light_3.spotScale_0 + light_3.spotOffset_0);

#line 1263
                attenuation_0 = distance_4 * (cone_0 * cone_0);

#line 1261
            }
            else
            {

#line 1261
                attenuation_0 = distance_4;

#line 1261
            }

#line 1261
            toLight_3 = toLight_4;

#line 1261
            distance_4 = distance_5;

#line 1246
        }

#line 1267
        float nDotL_0 = dot(normal_8, toLight_3);
        if((attenuation_0 * nDotL_0) <= 0.0f)
        {

#line 1269
            lightIt_0 = lightIt_0 + 1U;

#line 1240
            continue;
        }

#line 1270
        float3 unshadowed_0 = light_3.intensity_0.xyz * attenuation_0 * LightFog_0(light_3, position_4, toLight_3) * LightClouds_0(light_3, position_4, toLight_3) * nDotL_0;
        float weight_0 = Luminance_0(unshadowed_0);
        if(weight_0 <= 0.0f)
        {

#line 1273
            lightIt_0 = lightIt_0 + 1U;

#line 1240
            continue;
        }

#line 1275
        float total_1 = total_0 + weight_0;
        float share_0 = weight_0 / total_1;

#line 1276
        float chosenWeight_1;

#line 1276
        float chosenDistance_1;

#line 1276
        float _S125;

#line 1276
        float3 chosen_1;

#line 1276
        float3 chosenToLight_1;
        if(_S122 < share_0)
        {

#line 1283
            float _S126 = _S122 / share_0;

#line 1283
            chosenWeight_1 = weight_0;

#line 1283
            chosen_1 = unshadowed_0;

#line 1283
            chosenToLight_1 = toLight_3;

#line 1283
            chosenDistance_1 = distance_4;

#line 1283
            _S125 = _S126;

#line 1277
        }
        else
        {

#line 1286
            float _S127 = (_S122 - share_0) / max(1.0f - share_0, 9.99999997475242708e-07f);

#line 1286
            chosenWeight_1 = chosenWeight_0;

#line 1286
            chosen_1 = chosen_0;

#line 1286
            chosenToLight_1 = chosenToLight_0;

#line 1286
            chosenDistance_1 = chosenDistance_0;

#line 1286
            _S125 = _S127;

#line 1277
        }

#line 1277
        chosenWeight_0 = chosenWeight_1;

#line 1277
        chosen_0 = chosen_1;

#line 1277
        chosenToLight_0 = chosenToLight_1;

#line 1277
        chosenDistance_0 = chosenDistance_1;

#line 1277
        total_0 = total_1;

#line 1277
        _S122 = _S125;

#line 1240
        lightIt_0 = lightIt_0 + 1U;

#line 1240
    }

#line 1288
    if(chosenWeight_0 <= 0.0f)
    {

#line 1289
        return _S119;
    }

#line 1290
    float _S128 = min(gi_8.cacheAnchorBias_0, max(0.5f * room_0, gi_8.cacheAnchorBias_0 / 32.0f));
    float3 _S129 = chosen_0 * (total_0 / chosenWeight_0);

#line 1291
    float _S130 = GiVisibility_0(gi_8, position_4 + normal_8 * _S128, chosenToLight_0, chosenDistance_0 - _S128, true);

#line 1291
    return _S129 * _S130;
}


#line 36 "src/gfx/shaders/emitters.slang"
bool EmittersLight_0()
{

#line 36
    bool _S131;

    if(!Skipped_0(16U))
    {

#line 38
        _S131 = (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).count_0) > 0U;

#line 38
    }
    else
    {

#line 38
        _S131 = false;

#line 38
    }

#line 38
    return _S131;
}


#line 196 "src/gfx/shaders/texturing.slang"
float3 EmissiveTexel_0(float3 sample_0)
{
    return max(sample_0 - 0.0012199999764561653f, (float3)0.0f);
}


#line 1183 "src/gfx/shaders/gi.slang"
float3 GiHitEmission_0(BvhHit_0 hit_4)
{
    if(EmittersLight_0())
    {

#line 1186
        return (float3)0.0f;
    }

#line 1187
    uint _S132 = (hit_4.flags_3) >> 8U;
    float3 emission_0 = gSetMaterial_gMaterialData_0[_S132].emissive_0.xyz;

#line 1188
    bool _S133;
    if(any(emission_0 > 0.0f))
    {

#line 1189
        _S133 = ((gSetMaterial_gMaterialData_0[_S132].flags_0) & 8U) != 0U;

#line 1189
    }
    else
    {

#line 1189
        _S133 = false;

#line 1189
    }

#line 1189
    float3 emission_1;

#line 1189
    if(_S133)
    {

        float _S134 = hit_4.barycentrics_0.x;

#line 1192
        float _S135 = hit_4.barycentrics_0.y;


        TextureView_0 view_6 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S132].emissiveView_0);
        float4 _S136 = SampleViewLevel_0(view_6, ViewTexCoord_0(view_6, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0)).texCoord01_0 * (1.0f - _S134 - _S135) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 1U)).texCoord01_0 * _S134 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_4.firstIndex_0 + 2U)).texCoord01_0 * _S135), 1.0f);

#line 1196
        emission_1 = emission_0 * EmissiveTexel_0(_S136.xyz);

#line 1189
    }
    else
    {

#line 1189
        emission_1 = emission_0;

#line 1189
    }

#line 1198
    return emission_1;
}


#line 13327 "hlsl.meta.slang"
float3 GiDiffuseColor_0(uint _S137, float3 _S138, float4 _S139)
{

#line 13327
    uint _S140 = gSetMaterial_gMaterialData_0[_S137].flags_0;

#line 13327
    bool _S141;

#line 1081 "src/gfx/shaders/gi.slang"
    if(((gSetMaterial_gMaterialData_0[_S137].flags_0) & 1073741824U) == 0U)
    {

#line 1081
        _S141 = true;

#line 1081
    }
    else
    {

#line 1081
        _S141 = (_S140 & 33554432U) == 0U;

#line 1081
    }

#line 1081
    if(_S141)
    {

#line 1082
        return _S138;
    }

#line 1083
    float share_1 = gSetMaterial_gMaterialData_0[_S137].diffuseTransmission_0.w;

#line 1083
    float share_2;
    if((_S140 & 67108864U) != 0U)
    {
        TextureView_0 view_7 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S137].diffuseTransmissionView_0);
        float4 _S142 = SampleViewLevel_0(view_7, ViewTexCoord_0(view_7, _S139), 6.0f);

#line 1087
        share_2 = share_1 * _S142.x;

#line 1084
    }
    else
    {

#line 1084
        share_2 = share_1;

#line 1084
    }

#line 1089
    float3 multiscatter_0 = gSetMaterial_gMaterialData_0[_S137].multiscatterColor_0.xyz;

#line 1089
    float3 multiscatter_1;
    if((_S140 & 2147483648U) != 0U)
    {
        TextureView_0 view_8 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S137].multiscatterColorView_0);
        float4 _S143 = SampleViewLevel_0(view_8, ViewTexCoord_0(view_8, _S139), 6.0f);

#line 1093
        multiscatter_1 = multiscatter_0 * _S143.xyz;

#line 1090
    }
    else
    {

#line 1090
        multiscatter_1 = multiscatter_0;

#line 1090
    }

#line 1095
    return lerp(_S138, multiscatter_1, (float3)saturate(share_2));
}


#line 38 "src/gfx/shaders/brdf.slang"
float4 EnvironmentBrdfTexel_0(float roughness_1, float nDotV_0)
{


    return gSetGlobalTextures_gTextures_0[113U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], saturate(float2(nDotV_0, roughness_1)) * 0.96875f + 0.015625f, 0.0f);
}

float2 EnvironmentBrdfTerms_0(float roughness_2, float nDotV_1)
{
    return EnvironmentBrdfTexel_0(roughness_2, nDotV_1).xy;
}


#line 55
float3 SpecularEnergyCompensation_0(float3 f0_0, float2 terms_0)
{
    return 1.0f + f0_0 * (1.0f / max(terms_0.x + terms_0.y, 9.9999997473787516e-05f) - 1.0f);
}


float3 EnvironmentBrdf_0(float3 f0_1, float f90_0, float roughness_3, float nDotV_2)
{
    float2 terms_1 = EnvironmentBrdfTerms_0(roughness_3, nDotV_2);
    return (f0_1 * terms_1.x + f90_0 * terms_1.y) * SpecularEnergyCompensation_0(f0_1, terms_1);
}


#line 15902 "hlsl.meta.slang"
float3 GiReflectance_0(uint _S144, float3 _S145, float _S146, float _S147)
{

#line 15902
    float3 f0_2;

#line 15902
    float3 diffuse_0;

#line 15902
    float f90_1;

#line 15902
    float _S148;

#line 1108 "src/gfx/shaders/gi.slang"
    if(((gSetMaterial_gMaterialData_0[_S144].flags_0) & 512U) != 0U)
    {



        float _S149 = 1.0f - saturate(_S147);

#line 1113
        f0_2 = gSetMaterial_gMaterialData_0[_S144].specularColor_0.xyz;

#line 1113
        f90_1 = 1.0f;

#line 1113
        _S148 = _S149;

#line 1113
        diffuse_0 = _S145;

#line 1108
    }
    else
    {

#line 1117
        float _S150 = gSetMaterial_gMaterialData_0[_S144].specularColor_0.w;

#line 1117
        float reflectance_0 = (_S150 - 1.0f) / (_S150 + 1.0f);


        float _S151 = lerp(gSetMaterial_gMaterialData_0[_S144].specular_0, 1.0f, _S146);
        float3 _S152 = _S145 * (1.0f - _S146);

#line 1121
        f0_2 = lerp(min(reflectance_0 * reflectance_0 * gSetMaterial_gMaterialData_0[_S144].specularColor_0.xyz, (float3)1.0f) * gSetMaterial_gMaterialData_0[_S144].specular_0, _S145, (float3)_S146);

#line 1121
        f90_1 = _S151;

#line 1121
        _S148 = _S147;

#line 1121
        diffuse_0 = _S152;

#line 1108
    }

#line 1124
    float3 specularMean_0 = 0.36392000317573547f * EnvironmentBrdf_0(f0_2, f90_1, _S148, 0.35504999756813049f) + 0.63608002662658691f * EnvironmentBrdf_0(f0_2, f90_1, _S148, 0.84495002031326294f);
    return saturate(diffuse_0 * (1.0f - specularMean_0) + specularMean_0);
}


#line 1133
float3 GiHitAlbedo_0(BvhHit_0 hit_5)
{
    uint _S153 = (hit_5.flags_3) >> 8U;


    VertexP3fN3fTa4fT014fC4f_0 _S154 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S155 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S156 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_5.firstIndex_0 + 2U));

    float _S157 = hit_5.barycentrics_0.x;

#line 1142
    float _S158 = hit_5.barycentrics_0.y;

#line 1142
    float _S159 = 1.0f - _S157 - _S158;

#line 1142
    float3 color_4 = (_S154.color_1.xyz * _S159 + _S155.color_1.xyz * _S157 + _S156.color_1.xyz * _S158) * gSetMaterial_gMaterialData_0[_S153].color_0.xyz;

#line 1142
    float metallic_1 = gSetMaterial_gMaterialData_0[_S153].metallic_0;

#line 1142
    float roughness_4 = gSetMaterial_gMaterialData_0[_S153].roughness_0;



    float4 texCoord01_3 = _S154.texCoord01_0 * _S159 + _S155.texCoord01_0 * _S157 + _S156.texCoord01_0 * _S158;

#line 1146
    uint _S160 = gSetMaterial_gMaterialData_0[_S153].flags_0;

#line 1146
    float3 color_5;

#line 1146
    float metallic_2;

#line 1146
    float roughness_5;
    if(((gSetMaterial_gMaterialData_0[_S153].flags_0) & 33U) != 0U)
    {
        if((_S160 & 1U) != 0U)
        {
            TextureView_0 view_9 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S153].baseColorView_0);
            float4 _S161 = SampleViewLevel_0(view_9, ViewTexCoord_0(view_9, texCoord01_3), 6.0f);

#line 1152
            color_5 = color_4 * _S161.xyz;

#line 1149
        }
        else
        {

#line 1149
            color_5 = color_4;

#line 1149
        }

#line 1154
        if((_S160 & 32U) != 0U)
        {
            TextureView_0 view_10 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S153].metallicRoughnessView_0);
            float4 _S162 = SampleViewLevel_0(view_10, ViewTexCoord_0(view_10, texCoord01_3), 6.0f);

#line 1157
            float2 metallicRoughness_0 = _S162.yx;

            float roughness_6 = roughness_4 * metallicRoughness_0.y;

#line 1159
            metallic_2 = metallic_1 * metallicRoughness_0.x;

#line 1159
            roughness_5 = roughness_6;

#line 1154
        }
        else
        {

#line 1154
            metallic_2 = metallic_1;

#line 1154
            roughness_5 = roughness_4;

#line 1154
        }

#line 1147
    }
    else
    {

#line 1147
        color_5 = color_4;

#line 1147
        metallic_2 = metallic_1;

#line 1147
        roughness_5 = roughness_4;

#line 1147
    }

#line 1147
    float3 _S163 = GiDiffuseColor_0(_S153, color_5, texCoord01_3);

#line 1162
    return GiReflectance_0(_S153, _S163, metallic_2, roughness_5);
}


#line 1171
float3 GiHitShare_0(BvhHit_0 hit_6, float3 voxelAlbedo_0)
{
    float3 _S164 = GiHitAlbedo_0(hit_6);

#line 1173
    return min(_S164 / max(voxelAlbedo_0, (float3)0.0039215688593685627f), (float3)1.0f);
}


#line 1373
float3 GiHitLitAt_0(GiData_0 walk_0, float3 position_5, float3 lightAt_0, BvhHit_0 hit_7, float3 from_5, float random_1, out float3 emission_2, bool lead_0, bool lit_0, bool bounce_1)
{


    float3 _S165 = (float3)0.0f;

#line 1377
    emission_2 = _S165;
    uint index_4;
    float4 radiance_2;
    GiVoxel_0 voxel_8;
    uint clipIndex_1;
    bool _S166 = GiHitVoxelFrom_0(walk_0.clip_0, walk_0.clipCount_0, position_5, hit_7.normal_2, from_5, index_4, radiance_2, voxel_8, clipIndex_1);

#line 1382
    if(!_S166)
    {

#line 1383
        return float3(-1.0f, -1.0f, -1.0f);
    }

#line 1384
    float3 voxelEmission_0 = float3(GiUnpackHalf2_0(voxel_8.emissionRG_0), GiUnpackHalf2_0(voxel_8.emissionB_0).x);
    float3 voxelAlbedo_1 = GiUnpackRgba8_0(voxel_8.albedo_0).xyz;
    float3 _S167 = max(radiance_2.xyz - voxelEmission_0, _S165);

#line 1386
    bool back_0;
    if(!hit_7.frontFace_0)
    {

#line 1387
        back_0 = ((hit_7.flags_3) & 1U) == 0U;

#line 1387
    }
    else
    {

#line 1387
        back_0 = false;

#line 1387
    }
    GiVoxel_0 kept_3 = gSetModelInstances_gGiStaticVoxels_0[index_4];
    if(lit_0)
    {

#line 1389
        back_0 = !back_0;

#line 1389
    }
    else
    {

#line 1389
        back_0 = false;

#line 1389
    }

#line 1389
    if(back_0)
    {

#line 1389
        back_0 = (kept_3.albedo_0) == (voxel_8.albedo_0);

#line 1389
    }
    else
    {

#line 1389
        back_0 = false;

#line 1389
    }

#line 1389
    if(back_0)
    {

#line 1389
        back_0 = (kept_3.normal_0) == (voxel_8.normal_0);

#line 1389
    }
    else
    {

#line 1389
        back_0 = false;

#line 1389
    }

#line 1389
    float3 reflected_0;

#line 1389
    if(back_0)
    {

        float3 albedo_1 = voxelAlbedo_1 / 3.1415927410125732f;
        uint2 keptLight_0 = gSetModelInstances_gGiKept_0[index_4];
        float3 emitters_0 = albedo_1 * GiKeptIrradiance_0(gSetModelInstances_gGiKept_0[index_4], GiVoxelNormal_0(voxel_8.normal_0));
        float3 _S168 = max(GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_4]).xyz - voxelEmission_0, _S165);


        if(lead_0)
        {

#line 1398
            back_0 = (walk_0.cacheFastCount_0) != 0U;

#line 1398
        }
        else
        {

#line 1398
            back_0 = false;

#line 1398
        }

#line 1398
        if(back_0)
        {

#line 1398
            back_0 = (walk_0.reset_0) == 0U;

#line 1398
        }
        else
        {

#line 1398
            back_0 = false;

#line 1398
        }

#line 1398
        float ahead_0;

#line 1398
        if(back_0)
        {

#line 1398
            ahead_0 = GiAheadLead_0(gSetModelInstances_gGiAhead_0[index_4]);

#line 1398
        }
        else
        {

#line 1398
            ahead_0 = 0.0f;

#line 1398
        }
        if(isnan(ahead_0))
        {

#line 1399
            back_0 = true;

#line 1399
        }
        else
        {

#line 1399
            back_0 = isinf(ahead_0);

#line 1399
        }

#line 1399
        if(back_0)
        {

#line 1399
            ahead_0 = 0.0f;

#line 1399
        }

#line 1404
        float _S169 = max(dot(from_5 - lightAt_0, hit_7.normal_2), 0.0f);
        float3 _S170 = GiKeptIrradiance_0(keptLight_0, hit_7.normal_2);
        if(bounce_1)
        {

#line 1406
            reflected_0 = max(_S167 - _S168 - emitters_0, _S165) + voxelAlbedo_1 * ahead_0;

#line 1406
        }
        else
        {

#line 1406
            reflected_0 = _S165;

#line 1406
        }
        float3 _S171 = GiHitIrradiance_0(walk_0, lightAt_0, hit_7.normal_2, random_1, _S169);

#line 1407
        reflected_0 = reflected_0 + albedo_1 * (_S171 + _S170);

#line 1389
    }
    else
    {

#line 1409
        if(!bounce_1)
        {

#line 1409
            reflected_0 = _S165;

#line 1409
        }
        else
        {

#line 1409
            reflected_0 = _S167;

#line 1409
        }

#line 1389
    }

#line 1413
    float3 _S172 = GiHitEmission_0(hit_7);

#line 1413
    emission_2 = _S172;

    float3 _S173 = GiHitShare_0(hit_7, voxelAlbedo_1);

#line 1415
    return reflected_0 * _S173 + _S172;
}


#line 889
bool GiHitVoxel_1(GiClipView_0 clip_7, float3 coordinate_1, float3 normal_9, float3 from_6, out uint index_5, out float4 radiance_3, out GiVoxel_0 voxel_9, out bool last_2)
{

    bool _S174 = !Skipped_0(64U);

    uint3 _S175 = clip_7.volumeSize_1.xyz;
    index_5 = 0U;
    radiance_3 = (float4)0.0f;

#line 896
    voxel_9.albedo_0 = 0U;

#line 896
    voxel_9.normal_0 = 0U;

#line 896
    voxel_9.emissionRG_0 = 0U;

#line 896
    voxel_9.emissionB_0 = 0U;

    last_2 = false;

#line 898
    bool _S176;

#line 909
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {

#line 909
        _S176 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) != 0U;

#line 909
    }
    else
    {

#line 909
        _S176 = false;

#line 909
    }
    float3 _S177 = clip_7.volumeOrigin_1.xyz + (coordinate_1 + normal_9 * 0.10000000149011612f) * clip_7.volumeOrigin_1.w;

#line 910
    uint refused_2 = 4294967295U;

#line 910
    uint other_1 = 4294967295U;

#line 910
    uint candidateIt_1 = 0U;

#line 916
    for(;;)
    {

#line 916
        if(candidateIt_1 < 9U)
        {
        }
        else
        {

#line 916
            break;
        }

#line 916
        int3 _S178;


        bool beside_1 = candidateIt_1 >= 3U;
        if(!beside_1)
        {
            float  kOffsets_1[int(3)] = { 0.5f, 0.0f, 1.0f };

#line 922
            _S178 = int3(floor(coordinate_1 + normal_9 * kOffsets_1[candidateIt_1]));

#line 920
        }
        else
        {

#line 928
            break;
        }

#line 937
        if(!GiInside_0(_S178, _S175))
        {

#line 938
            candidateIt_1 = candidateIt_1 + 1U;

#line 916
            continue;
        }

#line 939
        uint candidate_1 = clip_7.voxelFirst_1 + GiVoxelIndex_0(uint3(_S178), _S175);
        float4 found_2 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[candidate_1]);
        float _S179 = found_2.w;

#line 941
        if(_S179 <= 0.0f)
        {

#line 942
            candidateIt_1 = candidateIt_1 + 1U;

#line 916
            continue;
        }

#line 943
        GiVoxel_0 met_1 = gSetModelInstances_gGiVoxels_0[candidate_1];

#line 954
        bool drawn_1 = ((gSetModelInstances_gGiVoxels_0[candidate_1].normal_0) & 2147483648U) != 0U;
        float3 facing_1 = GiVoxelNormal_0(gSetModelInstances_gGiVoxels_0[candidate_1].normal_0);
        bool same_1 = (dot(normal_9, facing_1)) >= 0.5f;

#line 956
        bool _S180;
        if(_S174)
        {

#line 957
            _S180 = _S176;

#line 957
        }
        else
        {

#line 957
            _S180 = false;

#line 957
        }

#line 957
        bool apart_1;

#line 957
        if(_S180)
        {

#line 957
            apart_1 = GiRadianceApart_0(_S179);

#line 957
        }
        else
        {

#line 957
            apart_1 = false;

#line 957
        }

#line 957
        bool _S181;



        if(apart_1)
        {

#line 961
            bool _S182 = GiApexSees_0(clip_7, candidate_1, met_1, _S178, _S177);

#line 961
            _S181 = !_S182;

#line 961
        }
        else
        {

#line 961
            _S181 = false;

#line 961
        }

#line 961
        bool behind_1;

#line 961
        if(_S181)
        {
            if(apart_1)
            {

#line 964
                candidateIt_1 = candidateIt_1 + 1U;

#line 916
                continue;
            }

#line 916
            behind_1 = true;

#line 961
        }
        else
        {

#line 961
            behind_1 = false;

#line 961
        }

#line 967
        if(behind_1)
        {

            candidateIt_1 = candidateIt_1 + 1U;

#line 916
            continue;
        }

#line 916
        bool _S183;

#line 972
        if(_S179 < 0.75f)
        {

#line 972
            _S183 = true;

#line 972
        }
        else
        {

#line 972
            if(!drawn_1)
            {

#line 972
                _S183 = !same_1;

#line 972
            }
            else
            {

#line 972
                _S183 = false;

#line 972
            }

#line 972
        }

#line 972
        uint refused_3;

#line 972
        if(_S183)
        {
            if(refused_2 == 4294967295U)
            {

#line 974
                refused_3 = candidate_1;

#line 974
            }
            else
            {

#line 974
                refused_3 = refused_2;

#line 974
            }

#line 974
            refused_2 = refused_3;


            candidateIt_1 = candidateIt_1 + 1U;

#line 916
            continue;
        }

#line 916
        bool _S184;

#line 979
        if(beside_1)
        {

#line 979
            if(drawn_1)
            {

#line 979
                _S184 = same_1;

#line 979
            }
            else
            {

#line 979
                _S184 = false;

#line 979
            }

#line 979
            bool _S185;

#line 979
            if(_S184)
            {

#line 979
                _S185 = (abs(dot(coordinate_1 - (float3(_S178) + 0.5f), facing_1) - GiVoxelPlane_0(met_1.normal_0))) < 0.25f;

#line 979
            }
            else
            {

#line 979
                _S185 = false;

#line 979
            }

#line 979
            _S184 = !_S185;

#line 979
        }
        else
        {

#line 979
            _S184 = false;

#line 979
        }

#line 979
        if(_S184)
        {
            if(other_1 == 4294967295U)
            {

#line 981
                refused_3 = candidate_1;

#line 981
            }
            else
            {

#line 981
                refused_3 = other_1;

#line 981
            }

#line 981
            other_1 = refused_3;

            candidateIt_1 = candidateIt_1 + 1U;

#line 916
            continue;
        }

#line 985
        index_5 = candidate_1;
        radiance_3 = found_2;
        voxel_9 = met_1;
        return true;
    }
    if(other_1 != 4294967295U)
    {

#line 990
        refused_2 = other_1;

#line 990
    }

#line 990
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


#line 1012
bool GiHitVoxelFrom_1(uint first_2, uint clipCount_3, float3 position_6, float3 normal_10, float3 from_7, out uint index_6, out float4 radiance_4, out GiVoxel_0 voxel_10, out uint clipIndex_2)
{

#line 1012
    uint _S186;


    clipIndex_2 = first_2;
    index_6 = 0U;
    radiance_4 = (float4)0.0f;

#line 1017
    voxel_10.albedo_0 = 0U;

#line 1017
    voxel_10.normal_0 = 0U;

#line 1017
    voxel_10.emissionRG_0 = 0U;

#line 1017
    voxel_10.emissionB_0 = 0U;

#line 1017
    uint clipIt_2 = first_2;


    for(;;)
    {

#line 1020
        uint _S187 = clipIt_2 + 1U;

#line 1020
        _S186 = _S187;

#line 1020
        if(_S187 < clipCount_3)
        {
        }
        else
        {

#line 1020
            break;
        }
        GiClipView_0 view_11 = GiClipViewAt_0(clipIt_2);
        if(all((abs(position_6 - view_11.fadeCenter_1.xyz)) < (view_11.fadeExtent_1.xyz)))
        {

#line 1024
            break;
        }

#line 1020
        clipIt_2 = _S187;

#line 1020
    }

#line 1027
    uint _S188 = min(_S186, clipCount_3);

#line 1027
    bool any_1 = false;
    for(;;)
    {

#line 1028
        if(clipIt_2 < _S188)
        {
        }
        else
        {

#line 1028
            break;
        }
        GiClipView_0 clip_8 = GiClipViewAt_0(clipIt_2);

#line 1035
        float3 _S189 = clip_8.volumeOrigin_1.xyz;

#line 1035
        float _S190 = clip_8.volumeOrigin_1.w;

#line 1031
        uint foundIndex_1;
        float4 foundRadiance_1;
        GiVoxel_0 foundVoxel_1;
        bool last_3;
        bool _S191 = GiHitVoxel_1(clip_8, (position_6 - _S189) / _S190, normal_10, (from_7 - _S189) / _S190, foundIndex_1, foundRadiance_1, foundVoxel_1, last_3);

#line 1035
        if(!_S191)
        {

#line 1036
            clipIt_2 = clipIt_2 + 1U;

#line 1028
            continue;
        }

#line 1043
        if((dot(GiVoxelNormal_0(foundVoxel_1.normal_0), normal_10)) < 0.0f)
        {

#line 1044
            clipIt_2 = clipIt_2 + 1U;

#line 1028
            continue;
        }

#line 1028
        bool _S192;

#line 1045
        if(any_1)
        {

#line 1045
            _S192 = last_3;

#line 1045
        }
        else
        {

#line 1045
            _S192 = false;

#line 1045
        }

#line 1045
        if(_S192)
        {

#line 1046
            clipIt_2 = clipIt_2 + 1U;

#line 1028
            continue;
        }

#line 1047
        index_6 = foundIndex_1;
        radiance_4 = foundRadiance_1;
        voxel_10 = foundVoxel_1;
        clipIndex_2 = clipIt_2;

        if(!last_3)
        {

#line 1052
            any_1 = true;
            break;
        }

#line 1053
        any_1 = true;

#line 1028
        clipIt_2 = clipIt_2 + 1U;

#line 1028
    }

#line 1055
    return any_1;
}


#line 1373
float3 GiHitLitAt_1(GiData_0 walk_1, float3 position_7, float3 lightAt_1, BvhHit_0 hit_8, float3 from_8, float random_2, out float3 emission_3, bool lead_1, bool lit_1, bool bounce_2)
{


    float3 _S193 = (float3)0.0f;

#line 1377
    emission_3 = _S193;
    uint index_7;
    float4 radiance_5;
    GiVoxel_0 voxel_11;
    uint clipIndex_3;
    bool _S194 = GiHitVoxelFrom_1(walk_1.clip_0, walk_1.clipCount_0, position_7, hit_8.normal_2, from_8, index_7, radiance_5, voxel_11, clipIndex_3);

#line 1382
    if(!_S194)
    {

#line 1383
        return float3(-1.0f, -1.0f, -1.0f);
    }

#line 1384
    float3 voxelEmission_1 = float3(GiUnpackHalf2_0(voxel_11.emissionRG_0), GiUnpackHalf2_0(voxel_11.emissionB_0).x);
    float3 voxelAlbedo_2 = GiUnpackRgba8_0(voxel_11.albedo_0).xyz;
    float3 _S195 = max(radiance_5.xyz - voxelEmission_1, _S193);

#line 1386
    bool back_1;
    if(!hit_8.frontFace_0)
    {

#line 1387
        back_1 = ((hit_8.flags_3) & 1U) == 0U;

#line 1387
    }
    else
    {

#line 1387
        back_1 = false;

#line 1387
    }
    GiVoxel_0 kept_4 = gSetModelInstances_gGiStaticVoxels_0[index_7];
    if(lit_1)
    {

#line 1389
        back_1 = !back_1;

#line 1389
    }
    else
    {

#line 1389
        back_1 = false;

#line 1389
    }

#line 1389
    if(back_1)
    {

#line 1389
        back_1 = (kept_4.albedo_0) == (voxel_11.albedo_0);

#line 1389
    }
    else
    {

#line 1389
        back_1 = false;

#line 1389
    }

#line 1389
    if(back_1)
    {

#line 1389
        back_1 = (kept_4.normal_0) == (voxel_11.normal_0);

#line 1389
    }
    else
    {

#line 1389
        back_1 = false;

#line 1389
    }

#line 1389
    float3 reflected_1;

#line 1389
    if(back_1)
    {

        float3 albedo_2 = voxelAlbedo_2 / 3.1415927410125732f;
        uint2 keptLight_1 = gSetModelInstances_gGiKept_0[index_7];
        float3 emitters_1 = albedo_2 * GiKeptIrradiance_0(gSetModelInstances_gGiKept_0[index_7], GiVoxelNormal_0(voxel_11.normal_0));
        float3 _S196 = max(GiUnpackRgba16_0(gSetModelInstances_gGiDirect_0[index_7]).xyz - voxelEmission_1, _S193);


        if(lead_1)
        {

#line 1398
            back_1 = (walk_1.cacheFastCount_0) != 0U;

#line 1398
        }
        else
        {

#line 1398
            back_1 = false;

#line 1398
        }

#line 1398
        if(back_1)
        {

#line 1398
            back_1 = (walk_1.reset_0) == 0U;

#line 1398
        }
        else
        {

#line 1398
            back_1 = false;

#line 1398
        }

#line 1398
        float ahead_1;

#line 1398
        if(back_1)
        {

#line 1398
            ahead_1 = GiAheadLead_0(gSetModelInstances_gGiAhead_0[index_7]);

#line 1398
        }
        else
        {

#line 1398
            ahead_1 = 0.0f;

#line 1398
        }
        if(isnan(ahead_1))
        {

#line 1399
            back_1 = true;

#line 1399
        }
        else
        {

#line 1399
            back_1 = isinf(ahead_1);

#line 1399
        }

#line 1399
        if(back_1)
        {

#line 1399
            ahead_1 = 0.0f;

#line 1399
        }

#line 1404
        float _S197 = max(dot(from_8 - lightAt_1, hit_8.normal_2), 0.0f);
        float3 _S198 = GiKeptIrradiance_0(keptLight_1, hit_8.normal_2);
        if(bounce_2)
        {

#line 1406
            reflected_1 = max(_S195 - _S196 - emitters_1, _S193) + voxelAlbedo_2 * ahead_1;

#line 1406
        }
        else
        {

#line 1406
            reflected_1 = _S193;

#line 1406
        }
        float3 _S199 = GiHitIrradiance_0(walk_1, lightAt_1, hit_8.normal_2, random_2, _S197);

#line 1407
        reflected_1 = reflected_1 + albedo_2 * (_S199 + _S198);

#line 1389
    }
    else
    {

#line 1409
        if(!bounce_2)
        {

#line 1409
            reflected_1 = _S193;

#line 1409
        }
        else
        {

#line 1409
            reflected_1 = _S195;

#line 1409
        }

#line 1389
    }

#line 1413
    float3 _S200 = GiHitEmission_0(hit_8);

#line 1413
    emission_3 = _S200;

    float3 _S201 = GiHitShare_0(hit_8, voxelAlbedo_2);

#line 1415
    return reflected_1 * _S201 + _S200;
}


#line 330 "src/gfx/shaders/ginear.slang"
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


#line 152
bool GiNearFarApart_0(GiData_0 gi_9)
{

#line 152
    bool _S202;

    if(((gi_9.nearGather_0) & 4U) != 0U)
    {

#line 154
        _S202 = (gi_9.nearReach_0) > 0.0f;

#line 154
    }
    else
    {

#line 154
        _S202 = false;

#line 154
    }

#line 154
    return _S202;
}


#line 1062 "src/gfx/shaders/gi.slang"
bool GiHitKnown_0(float3 radiance_6)
{
    return (radiance_6.x) >= 0.0f;
}


#line 13 "src/gfx/shaders/tracedshadows.slang"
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

#line 31
    surface_1.position_9 = _S203;

#line 31
    surface_1.normal_12 = _S203;

#line 31
    surface_1.fromBehind_0 = false;

#line 31
    surface_1.metersPerPixel_1 = 0.0f;
    int3 _S204 = int3(pixel_2, int(0));

#line 32
    float depth_1 = gSetGlobalTextures_gTextures_0[4U].Load(_S204).x;
    if(depth_1 <= 0.0f)
    {

#line 34
        return false;
    }

#line 35
    float4 normal_13 = gSetGlobalTextures_gTextures_0[18U].Load(_S204);
    float2 _S205 = float2(pixel_2);

#line 36
    float3 _S206 = ShadowPosition_0(view_14, _S205, depth_1);

#line 36
    surface_1.position_9 = _S206;
    surface_1.normal_12 = normalize(normal_13.xyz * 2.0f - 1.0f);
    surface_1.fromBehind_0 = (normal_13.w) > 0.5f;
    surface_1.metersPerPixel_1 = max(distance(_S206, ShadowPosition_0(view_14, _S205 + float2(1.0f, 0.0f), depth_1)), 9.99999997475242708e-07f);
    return true;
}


#line 351 "src/gfx/shaders/ginear.slang"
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

#line 363
        return false;
    }

#line 364
    float4 clip_9 = mul(screen_1.view_12.viewProjection_1, float4(point_3, 1.0f));
    float _S208 = clip_9.w;

#line 365
    if(_S208 <= 0.0f)
    {

#line 366
        return false;
    }

#line 367
    float2 ndc_0 = clip_9.xy / _S208;
    if(any((abs(ndc_0)) >= 1.0f))
    {

#line 369
        return false;
    }

#line 370
    int2 _S209 = int2(screen_1.view_12.viewport_0.xy + (ndc_0 * 0.5f + 0.5f) * screen_1.view_12.viewport_0.zw);
    ShadowSurface_0 there_0;
    bool _S210 = ShadowSurfaceAt_0(_S209, screen_1.view_12, there_0);

#line 372
    if(!_S210)
    {

#line 373
        return false;
    }

#line 373
    bool _S211;

    if((abs(dot(there_0.position_9 - point_3, facing_2))) > (3.0f * there_0.metersPerPixel_1))
    {

#line 375
        _S211 = true;

#line 375
    }
    else
    {

#line 375
        _S211 = (dot(there_0.normal_12, facing_2)) < 0.5f;

#line 375
    }

#line 375
    if(_S211)
    {

#line 376
        return false;
    }

#line 377
    light_4 = GiScreenLast_0(screen_1, _S209);
    return true;
}



bool GiScreenAround_0(GiScreen_0 screen_2, float reach_0, out float3 light_5)
{
    light_5 = (float3)0.0f;
    if(!screen_2.valid_0)
    {

#line 387
        return false;
    }
    float _S212 = clamp(1.7000000476837158f * reach_0 / screen_2.metersPerPixel_0, 1.0f, 256.0f);

#line 389
    uint tapIt_0 = 0U;

#line 389
    uint count_2 = 0U;

    for(;;)
    {

#line 391
        if(tapIt_0 < 4U)
        {
        }
        else
        {

#line 391
            break;
        }
        float _S213 = float(tapIt_0);

#line 393
        float angle_0 = (_S213 + frac(float(screen_2.turn_0) * 0.6180340051651001f)) * 1.5707963705062866f;

        int2 pixel_4 = screen_2.pixel_0 + int2(round(float2(cos(angle_0), sin(angle_0)) * (_S212 * sqrt((_S213 + 0.5f) / 4.0f))));
        float2 _S214 = float2(pixel_4);

#line 396
        float2 _S215 = screen_2.view_12.viewport_0.xy;

#line 396
        bool _S216;

#line 396
        if(any(_S214 < _S215))
        {

#line 396
            _S216 = true;

#line 396
        }
        else
        {

#line 396
            _S216 = any(_S214 >= (_S215 + screen_2.view_12.viewport_0.zw));

#line 396
        }

#line 396
        if(_S216)
        {

#line 397
            tapIt_0 = tapIt_0 + 1U;

#line 391
            continue;
        }

#line 398
        ShadowSurface_0 there_1;
        bool _S217 = ShadowSurfaceAt_0(pixel_4, screen_2.view_12, there_1);

#line 399
        if(!_S217)
        {

#line 400
            tapIt_0 = tapIt_0 + 1U;

#line 391
            continue;
        }

#line 391
        bool _S218;

#line 401
        if((abs(dot(there_1.position_9 - screen_2.position_8, screen_2.normal_11))) > (max(0.10000000149011612f * reach_0, 3.0f * screen_2.metersPerPixel_0)))
        {

#line 401
            _S218 = true;

#line 401
        }
        else
        {

#line 401
            _S218 = (dot(there_1.normal_12, screen_2.normal_11)) < 0.80000001192092896f;

#line 401
        }

#line 401
        if(_S218)
        {
            tapIt_0 = tapIt_0 + 1U;

#line 391
            continue;
        }

#line 404
        light_5 = light_5 + GiScreenLast_0(screen_2, pixel_4);

#line 404
        count_2 = count_2 + 1U;

#line 391
        tapIt_0 = tapIt_0 + 1U;

#line 391
    }

#line 407
    if(count_2 == 0U)
    {

#line 408
        return false;
    }

#line 409
    light_5 = light_5 / float(count_2);
    return true;
}


#line 417
bool GiScreenHit_0(GiScreen_0 screen_3, BvhHit_0 hit_9, float3 point_4, float3 albedo_3, float3 emission_4, out float3 radiance_7, out bool shown_0)
{
    float3 _S219 = (float3)0.0f;

#line 419
    radiance_7 = _S219;
    shown_0 = false;
    float3 light_6;
    bool _S220 = GiScreenAt_0(screen_3, point_4, hit_9.normal_2, light_6);

#line 422
    if(_S220)
    {
        radiance_7 = max(light_6 - emission_4, _S219);
        shown_0 = true;
        return true;
    }
    float faces_1 = saturate(- dot(hit_9.normal_2, screen_3.normal_11));
    float3 leaving_0;

#line 429
    bool left_1;
    if(faces_1 > 0.0f)
    {

#line 430
        bool _S221 = GiScreenAround_0(screen_3, hit_9.t_0, leaving_0);

#line 430
        left_1 = _S221;

#line 430
    }
    else
    {

#line 430
        left_1 = false;

#line 430
    }

#line 430
    bool _S222;
    if(!left_1)
    {

#line 431
        _S222 = (screen_3.around_0.x) < 0.0f;

#line 431
    }
    else
    {

#line 431
        _S222 = false;

#line 431
    }

#line 431
    if(_S222)
    {

#line 432
        return false;
    }

#line 433
    float3 _S223 = max(screen_3.around_0, _S219);

#line 433
    float3 _S224;
    if(left_1)
    {

#line 434
        _S224 = lerp(_S223, leaving_0, (float3)faces_1);

#line 434
    }
    else
    {

#line 434
        _S224 = _S223;

#line 434
    }

#line 434
    radiance_7 = albedo_3 * _S224;
    return true;
}


#line 11360 "hlsl.meta.slang"
float3 OceanEnvironmentAt_0(uint _S225, int _S226, float _S227, float3 _S228)
{

#line 592 "src/gfx/shaders/ibl.slang"
    float scale_0 = gSetModelInstances_gOceanData_0[_S225][_S226].waterPure_0.w;
    float share_3 = saturate(max(_S227, 0.0f) / scale_0);
    uint _S229 = min(uint(23.0f * pow(share_3, 0.3333333432674408f)), 22U);
    float _S230 = float(_S229);

#line 595
    float nearDepth_0 = scale_0 * pow(_S230 / 23.0f, 3.0f);
    float _S231 = float(_S229 + 1U);

    float u_0 = frac(atan2(_S228.z, _S228.x) / 6.2831854820251465f);

    float v_3 = clamp(acos(clamp(_S228.y, -1.0f, 1.0f)) / 3.1415927410125732f * 64.0f, 0.5f, 63.5f);

#line 606
    float3 _S232 = (float3)9.99999968265522539e-21f;

#line 606
    return exp(lerp(log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_0, (_S230 * 64.0f + v_3) / 1536.0f), 0.0f).xyz, _S232)), log(max(gSetGlobalTextures_gTextures_0[151U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], float2(u_0, (_S231 * 64.0f + v_3) / 1536.0f), 0.0f).xyz, _S232)), (float3)saturate((share_3 * scale_0 - nearDepth_0) / (scale_0 * pow(_S231 / 23.0f, 3.0f) - nearDepth_0))));
}


#line 31 "src/world/shaders/fog.h"
float FogLayerDepthToGround_0(float extinction_2, float height_2, float altitude_2, float fall_0)
{
    float _S233 = max(altitude_2, 9.99999997475242708e-07f);

    return extinction_2 * height_2 * (1.0f - exp(- _S233 / height_2)) / _S233 * (_S233 / max(fall_0, _S233 / sqrt(12720.0f * _S233)));
}


#line 61
float FogDepthToGround_0(FogMedium_0 medium_3, float altitude_3, float fall_1)
{
    return FogLayerDepthToGround_0(medium_3.fog_1.x, medium_3.fog_1.y, altitude_3, fall_1) + FogLayerDepthToGround_0(medium_3.fog_1.z, medium_3.fog_1.w, altitude_3 - medium_3.fogBankPlace_1.w, fall_1);
}


#line 63
float FogDepthToGround_1(uint _S234, int _S235, float _S236, float _S237)
{

#line 60 "src/gfx/shaders/aerialperspective.slang"
    return FogDepthToGround_0(FogMediumOf_0(_S234, _S235), _S236, _S237);
}


#line 60
float FogDepthAlongDirection_0(uint _S238, int _S239, float3 _S240, float _S241, out float _S242, out bool _S243)
{

#line 1001
    float _S244 = _S240.y;

#line 1001
    float fall_2 = - _S244;
    float _S245 = 6360.0f + _S241;

#line 1002
    float dip_0 = sqrt(_S241 * (12720.0f + _S241)) / _S245;
    _S242 = _S241;
    bool _S246 = fall_2 <= dip_0;

#line 1004
    _S243 = _S246;
    if(fall_2 <= 0.0f)
    {

#line 1006
        return FogDepthToSky_1(_S238, _S239, _S241, _S244);
    }

#line 1007
    if(_S246)
    {
        float _S247 = max(_S241 - _S245 * fall_2 * fall_2 / (1.0f + sqrt(1.0f - fall_2 * fall_2)), 0.0f);

#line 1009
        _S242 = _S247;
        return 2.0f * FogDepthToSky_1(_S238, _S239, _S247, 0.0f) - FogDepthToSky_1(_S238, _S239, _S241, fall_2);
    }
    return FogDepthToGround_1(_S238, _S239, _S241, fall_2);
}


#line 12 "src/world/shaders/atmosphere.h"
struct SkyMedium_0
{
    float3 scattering_0;
    float3 extinction_3;
    float3 rayleigh_0;
    float mie_0;
};


#line 45
float SkyExponentialMean_0(float altitude0_0, float altitude1_0, float scaleHeight_0)
{
    float _S248 = min(altitude0_0, altitude1_0);
    float _S249 = max(altitude0_0, altitude1_0);
    float _S250 = _S249 - _S248;

#line 49
    float _S251;

#line 49
    if(_S250 > (9.9999997473787516e-05f * scaleHeight_0))
    {

#line 49
        _S251 = (exp(- _S248 / scaleHeight_0) - exp(- _S249 / scaleHeight_0)) * scaleHeight_0 / _S250;

#line 49
    }
    else
    {

#line 49
        _S251 = exp(-0.5f * (_S248 + _S249) / scaleHeight_0);

#line 49
    }

#line 49
    return _S251;
}


#line 31
float SkyOzoneDensity_0(float altitude_4)
{
    return max(0.0f, 1.0f - abs(altitude_4 - 25.0f) / 15.0f);
}


#line 20
SkyMedium_0 SkyMediumOf_0(float rayleighDensity_0, float mieDensity_0, float ozoneDensity_0)
{
    SkyMedium_0 medium_4;
    float3 _S252 = float3(0.0058019999414682388f, 0.013558000326156616f, 0.033100001513957977f) * rayleighDensity_0;

#line 23
    medium_4.rayleigh_0 = _S252;
    float _S253 = 0.0039960001595318317f * mieDensity_0;

#line 24
    medium_4.mie_0 = _S253;
    medium_4.scattering_0 = _S252 + _S253;
    medium_4.extinction_3 = _S252 + 0.0044399998150765896f * mieDensity_0 + float3(0.00065000000176951289f, 0.0018810000037774444f, 8.4999999671708792e-05f) * ozoneDensity_0;

    return medium_4;
}


#line 55
SkyMedium_0 SkyMediumAlong_0(float altitude0_1, float altitude1_1, float aerosols_0)
{
    return SkyMediumOf_0(SkyExponentialMean_0(altitude0_1, altitude1_1, 8.0f), SkyExponentialMean_0(altitude0_1, altitude1_1, 1.2000000476837158f) * aerosols_0, SkyOzoneDensity_0(0.5f * (altitude0_1 + altitude1_1)));
}


#line 13 "src/world/shaders/fog.h"
float FogLayerExtinction_0(float extinction_4, float height_3, float altitude_5)
{
    return extinction_4 * exp(- max(altitude_5, 0.0f) / height_3);
}


#line 51
float FogExtinction_0(FogMedium_0 medium_5, float altitude_6)
{
    return FogLayerExtinction_0(medium_5.fog_1.x, medium_5.fog_1.y, altitude_6) + FogLayerExtinction_0(medium_5.fog_1.z, medium_5.fog_1.w, altitude_6 - medium_5.fogBankPlace_1.w);
}


#line 53
float FogExtinction_1(uint _S254, int _S255, float _S256)
{

#line 50 "src/gfx/shaders/aerialperspective.slang"
    return FogExtinction_0(FogMediumOf_0(_S254, _S255), _S256);
}


#line 969
float FogExponentialIntegral_0(float x_0)
{
    if(x_0 < 1.0f)
    {

#line 972
        return - log(max(x_0, 1.00000000317107685e-30f)) - 0.57721567153930664f + x_0 * (0.99999195337295532f + x_0 * (-0.24991054832935333f + x_0 * (0.055199678987264633f + x_0 * (-0.009760039858520031f + x_0 * 0.0010785700287669897f))));
    }

#line 973
    return exp(- x_0) / x_0 * (x_0 * (x_0 + 2.3347330093383789f) + 0.25062099099159241f) / (x_0 * (x_0 + 3.3306570053100586f) + 1.6815340518951416f);
}


#line 980
float FogThroughIntegral_0(float depth_2, float least_0, float sine_0)
{
    if(!(depth_2 > 0.0f))
    {

#line 983
        return sine_0;
    }

#line 984
    float _S257 = clamp(least_0, 9.99999997475242708e-07f, 1.0f);
    float _S258 = - depth_2;

#line 985
    float total_2 = min(sine_0, _S257) * exp(_S258 / _S257);

#line 985
    float total_3;
    if(sine_0 > _S257)
    {

#line 986
        total_3 = total_2 + (sine_0 * exp(_S258 / sine_0) - _S257 * exp(_S258 / _S257) - depth_2 * (FogExponentialIntegral_0(depth_2 / sine_0) - FogExponentialIntegral_0(depth_2 / _S257)));

#line 986
    }
    else
    {

#line 986
        total_3 = total_2;

#line 986
    }

    return total_3;
}


#line 16 "src/gfx/shaders/sky.h"
float SkySubUv_0(float unit_0, float size_3)
{
    return 0.5f / size_3 + unit_0 * (size_3 - 1.0f) / size_3;
}


#line 28
float2 SkyTransmittanceUv_0(float r_0, float mu_0)
{


    float h_0 = sqrt(1.282e+06f);
    float _S259 = r_0 * r_0;

#line 33
    float rho_0 = sqrt(max(_S259 - 4.04496e+07f, 0.0f));

    float least_1 = 6460.0f - r_0;

    return float2(SkySubUv_0(saturate((max(- r_0 * mu_0 + sqrt(max(_S259 * (mu_0 * mu_0 - 1.0f) + 4.17316e+07f, 0.0f)), 0.0f) - least_1) / max(rho_0 + h_0 - least_1, 9.99999997475242708e-07f)), 256.0f), SkySubUv_0(saturate(rho_0 / h_0), 64.0f));
}


#line 57
float3 SkyTransmittance_0(Texture2D<float4 > table_0, SamplerState linear_0, float r_1, float mu_1)
{
    return table_0.SampleLevel(linear_0, SkyTransmittanceUv_0(r_1, mu_1), 0.0f).xyz;
}


#line 65 "src/world/shaders/atmosphere.h"
float SkySphere_0(float3 origin_8, float3 direction_9, float radius_0)
{
    float b_1 = dot(origin_8, direction_9);

    float discriminant_0 = b_1 * b_1 - (dot(origin_8, origin_8) - radius_0 * radius_0);
    if(discriminant_0 < 0.0f)
    {

#line 71
        return -1.0f;
    }

#line 72
    float root_0 = sqrt(discriminant_0);
    float _S260 = - b_1;

#line 73
    float _S261 = _S260 - root_0;

#line 73
    if(_S261 >= 0.0f)
    {

#line 74
        return _S261;
    }

#line 75
    float _S262 = _S260 + root_0;

#line 75
    float _S263;

#line 75
    if(_S262 >= 0.0f)
    {

#line 75
        _S263 = _S262;

#line 75
    }
    else
    {

#line 75
        _S263 = -1.0f;

#line 75
    }

#line 75
    return _S263;
}


#line 122
float SkySunVisible_0(float3 position_11, float3 sunDirection_0)
{

#line 122
    float _S264;

    if((SkySphere_0(position_11, sunDirection_0, 6360.0f)) >= 0.0f)
    {

#line 124
        _S264 = 0.0f;

#line 124
    }
    else
    {

#line 124
        _S264 = 1.0f;

#line 124
    }

#line 124
    return _S264;
}


#line 133
float SkyCornetteShanksPhase_0(float cosine_0, float g_0)
{
    float _S265 = g_0 * g_0;
    return 0.11936620622873306f * (1.0f - _S265) / (2.0f + _S265) * (1.0f + cosine_0 * cosine_0) / pow(max(1.0f + _S265 - 2.0f * g_0 * cosine_0, 9.99999997475242708e-07f), 1.5f);
}


#line 136
float3 FogSunToward_0(uint _S266, int _S267, float3 _S268, float _S269, float _S270)
{

#line 136
    StructuredBuffer<AerialPerspectiveData_0 > _S271 = gSetModelInstances_gAerialPerspectiveData_0[_S266];

#line 136
    float4 _S272 = _S271[_S267].sun_0;

#line 1020 "src/gfx/shaders/aerialperspective.slang"
    float3 sun_1 = _S271[_S267].sun_0.xyz;
    float r_2 = 6360.0f + _S269;

#line 1021
    float3 _S273;

    if((_S271[_S267].skyLighting_0) != 0U)
    {

#line 1023
        _S273 = SkyTransmittance_0(gSetGlobalTextures_gTextures_0[84U], gSetGlobalSamplers_gSamplers_0[3U], r_2, sun_1.y) * SkySunVisible_0(float3(0.0f, r_2, 0.0f), sun_1);

#line 1023
    }
    else
    {

#line 1023
        _S273 = _S271[_S267].airColor_0.xyz;

#line 1023
    }



    return _S273 * exp(- FogDepthToSky_1(_S266, _S267, _S269, sun_1.y)) * (SkyCornetteShanksPhase_0(dot(_S268, sun_1), _S271[_S267].fogScattering_0.w) * _S272.w * _S270);
}


#line 1027
float3 EnvironmentMean_0(int _S274)
{

#line 80 "src/gfx/shaders/ibl.slang"
    float3 coefficient_0 = gSetModelInstances_gEnvironment_0[_S274].irradiance_0[int(0)].xyz;

#line 80
    bool _S275;
    if(!Skipped_0(2048U))
    {

#line 81
        _S275 = (gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f;

#line 81
    }
    else
    {

#line 81
        _S275 = false;

#line 81
    }

#line 81
    float3 coefficient_1;

#line 81
    if(_S275)
    {

#line 81
        coefficient_1 = coefficient_0 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;

#line 81
    }
    else
    {

#line 81
        coefficient_1 = coefficient_0;

#line 81
    }

    return max(coefficient_1 * 0.28209498524665833f, (float3)0.0f) * gPushConstants_0.environmentIntensity_0;
}


#line 8
float3 EnvironmentDirection_0(float3 d_0)
{
    float angle_1 = - gPushConstants_0.environmentRotation_0;
    float c_0 = cos(angle_1);
    float s_0 = sin(angle_1);
    float _S276 = d_0.x;

#line 13
    float _S277 = d_0.z;

#line 13
    return float3(c_0 * _S276 + s_0 * _S277, d_0.y, - s_0 * _S276 + c_0 * _S277);
}


float2 EnvironmentCoordinates_0(float3 d_1)
{
    return float2(0.5f + atan2(d_1.z, d_1.x) / 6.2831854820251465f, acos(clamp(d_1.y, -1.0f, 1.0f)) / 3.1415927410125732f);
}


#line 19
bool SkySeaOn_0(int _S278)
{

#line 177 "src/gfx/shaders/sky.h"
    return any((gSetModelInstances_gEnvironment_0[_S278].skySea_0.xyz) > 0.0f);
}


#line 14 "src/gfx/shaders/shadows.slang"
static uint gShadingViewId_0;


#line 166 "src/gfx/shaders/sky.h"
float SkySunViewCos_0(float3 direction_10, float3 sunDirection_1)
{
    float2 across_0 = direction_10.xz;
    float2 sunAcross_0 = sunDirection_1.xz;
    float lengths_0 = length(across_0) * length(sunAcross_0);

#line 170
    float _S279;
    if(lengths_0 > 9.99999997475242708e-07f)
    {

#line 171
        _S279 = dot(across_0, sunAcross_0) / lengths_0;

#line 171
    }
    else
    {

#line 171
        _S279 = 1.0f;

#line 171
    }

#line 171
    return _S279;
}


#line 122
float2 SkyViewUvFrom_0(float viewZenithCos_0, float sunViewCos_0, float r_3)
{

    float beta_0 = acos(sqrt(max(r_3 * r_3 - 4.04496e+07f, 0.0f)) / r_3);
    float zenithHorizon_0 = 3.1415927410125732f - beta_0;
    float zenithAngle_0 = acos(clamp(viewZenithCos_0, -1.0f, 1.0f));

#line 127
    float v_4;
    if(zenithAngle_0 < zenithHorizon_0)
    {

#line 128
        v_4 = (1.0f - sqrt(max(1.0f - zenithAngle_0 / zenithHorizon_0, 0.0f))) * 0.5f;

#line 128
    }
    else
    {

#line 128
        v_4 = sqrt(saturate((zenithAngle_0 - zenithHorizon_0) / beta_0)) * 0.5f + 0.5f;

#line 128
    }


    return float2(SkySubUv_0(sqrt(saturate(- sunViewCos_0 * 0.5f + 0.5f)), 256.0f), SkySubUv_0(v_4, 128.0f));
}


#line 230
float3 SkyViewRadianceFrom_0(Texture2D<float4 > views_0, SamplerState linear_1, float3 direction_11, float3 sunDirection_2, float r_4, uint slab_0, uint slabCount_0)
{
    float2 _S280 = SkyViewUvFrom_0(direction_11.y, SkySunViewCos_0(direction_11, sunDirection_2), r_4);

#line 232
    float2 uv_1 = _S280;
    uv_1[int(1)] = (float(slab_0) + _S280.y) / float(slabCount_0);
    return views_0.SampleLevel(linear_1, uv_1, 0.0f).xyz;
}


#line 135
float2 SkyViewUv_0(float viewZenithCos_1, float sunViewCos_1)
{
    return SkyViewUvFrom_0(viewZenithCos_1, sunViewCos_1, 6360.00048828125f);
}


#line 223
float4 SkyViewSunLit_0(Texture2D<float4 > view_15, SamplerState linear_2, float3 direction_12, float3 sunDirection_3)
{
    return view_15.SampleLevel(linear_2, SkyViewUv_0(direction_12.y, SkySunViewCos_0(direction_12, sunDirection_3)), 0.0f);
}


#line 217
float3 SkyViewRadiance_0(Texture2D<float4 > view_16, SamplerState linear_3, float3 direction_13, float3 sunDirection_4)
{
    return SkyViewSunLit_0(view_16, linear_3, direction_13, sunDirection_4).xyz;
}


#line 219
float3 SkyGlowSeen_0(int _S281, float3 _S282)
{

#line 183 "src/gfx/shaders/ibl.slang"
    uint frameIndex_2 = gPushConstants_0.frameIndex_0;

#line 183
    bool _S283;


    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].skyEyeView_0) != 0U)
    {

#line 186
        _S283 = gShadingViewId_0 < 4U;

#line 186
    }
    else
    {

#line 186
        _S283 = false;

#line 186
    }

#line 186
    float3 color_6;

#line 186
    if(_S283)
    {

#line 186
        color_6 = SkyViewRadianceFrom_0(gSetGlobalTextures_gTextures_0[86U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S281].samplerId_1], _S282, gSetModelInstances_gEnvironment_0[_S281].skySun_0.xyz, 6360.0f + AerialPerspectiveAltitude_0(frameIndex_2, int(0), gSetView_gViewData_0[frameIndex_2][gShadingViewId_0].eyePosition_0.y), gShadingViewId_0, 4U);

#line 186
    }
    else
    {

#line 186
        color_6 = SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[51U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S281].samplerId_1], _S282, gSetModelInstances_gEnvironment_0[_S281].skySun_0.xyz);

#line 186
    }

#line 195
    float3 color_7 = color_6 + gSetModelInstances_gEnvironment_0[_S281].skyNight_0.z;
    if((gSetModelInstances_gEnvironment_0[_S281].skyMoonRadiance_0.w) > 0.0f)
    {

#line 196
        color_6 = color_7 + SkyViewRadiance_0(gSetGlobalTextures_gTextures_0[88U], gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S281].samplerId_1], _S282, gSetModelInstances_gEnvironment_0[_S281].skyMoon_0.xyz);

#line 196
    }
    else
    {

#line 196
        color_6 = color_7;

#line 196
    }

    return color_6;
}


#line 198
float3 SkySunIrradiance_0(int _S284)
{

#line 212 "src/gfx/shaders/sky.h"
    return gSetModelInstances_gEnvironment_0[_S284].skySunRadiance_0.xyz * (6.2831854820251465f * (1.0f - gSetModelInstances_gEnvironment_0[_S284].skySun_0.w));
}


#line 185
float SkySeaReflectance_0(float cosView_0, float slopeVariance_1)
{
    float sigma_0 = sqrt(max(slopeVariance_1, 0.0f));
    return 0.019999999552965164f + 0.98000001907348633f * pow(1.0f - saturate(cosView_0), 5.0f * exp(-2.690000057220459f * sigma_0)) / (1.0f + 22.700000762939453f * sigma_0 * sqrt(sigma_0));
}


#line 203
float3 SkySeaWaterLight_0(float4 sea_0, float cosView_1, float3 sunIrradiance_0, float sunHeight_0)
{
    return (1.0f - SkySeaReflectance_0(cosView_1, sea_0.w)) * sea_0.xyz / 3.1415927410125732f * sunIrradiance_0 * saturate(sunHeight_0);
}


#line 197
float3 SkySeaRadiance_0(float4 sea_1, float3 mirrored_0, float cosView_2, float3 sunIrradiance_1, float sunHeight_1)
{
    return SkySeaReflectance_0(cosView_2, sea_1.w) * mirrored_0 + SkySeaWaterLight_0(sea_1, cosView_2, sunIrradiance_1, sunHeight_1);
}


#line 199
float3 SkyGlow_0(int _S285, float3 _S286)
{

#line 199
    float cosView_3;

#line 212 "src/gfx/shaders/ibl.slang"
    if(SkySeaOn_0(_S285))
    {

#line 212
        cosView_3 = - _S286.y;

#line 212
    }
    else
    {

#line 212
        cosView_3 = 0.0f;

#line 212
    }
    uint frameIndex_3 = gPushConstants_0.frameIndex_0;

#line 213
    StructuredBuffer<AerialPerspectiveData_0 > _S287 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];

#line 213
    bool _S288;

    if(cosView_3 > 0.0f)
    {

#line 215
        _S288 = (_S287[int(0)].skyEyeView_0) != 0U;

#line 215
    }
    else
    {

#line 215
        _S288 = false;

#line 215
    }

#line 215
    if(_S288)
    {

#line 215
        _S288 = gShadingViewId_0 < 4U;

#line 215
    }
    else
    {

#line 215
        _S288 = false;

#line 215
    }

#line 215
    if(_S288)
    {

#line 215
        float _S289 = AerialPerspectiveAltitude_0(frameIndex_3, int(0), gSetView_gViewData_0[frameIndex_3][gShadingViewId_0].eyePosition_0.y);

#line 221
        float r_5 = 6360.0f + _S289;
        float _S290 = _S286.y;

#line 222
        float under_1 = r_5 * _S290 * r_5 * _S290 - _S289 * (12720.0f + _S289);
        if(under_1 > 0.0f)
        {

#line 223
            cosView_3 = min(sqrt(under_1) / 6360.0f, 1.0f);

#line 223
        }
        else
        {

#line 223
            cosView_3 = 0.0f;

#line 223
        }

#line 215
    }

#line 225
    bool sea_2 = cosView_3 > 0.0f;

#line 225
    float3 seen_0;

    if(sea_2)
    {
        float2 _S291 = _S286.xz;

#line 229
        float across_1 = length(_S291);

#line 229
        float2 level_5;
        if(across_1 > 9.99999997475242708e-07f)
        {

#line 230
            level_5 = _S291 / across_1;

#line 230
        }
        else
        {

#line 230
            level_5 = float2(1.0f, 0.0f);

#line 230
        }
        float _S292 = sqrt(1.0f - cosView_3 * cosView_3);

#line 231
        seen_0 = float3(level_5.x * _S292, cosView_3, level_5.y * _S292);

#line 227
    }
    else
    {

#line 227
        seen_0 = _S286;

#line 227
    }

#line 227
    float3 _S293 = SkyGlowSeen_0(_S285, seen_0);

#line 227
    float3 glow_0;

#line 234
    if(sea_2)
    {

#line 234
        glow_0 = SkySeaRadiance_0(gSetModelInstances_gEnvironment_0[_S285].skySea_0, _S293, cosView_3, SkySunIrradiance_0(_S285), gSetModelInstances_gEnvironment_0[_S285].skySun_0.y);

#line 234
    }
    else
    {

#line 234
        glow_0 = _S293;

#line 234
    }

    return glow_0;
}


#line 8891 "hlsl.meta.slang"
float3 SkySunDisk_0(int _S294, float3 _S295)
{

#line 245 "src/gfx/shaders/ibl.slang"
    float radius_1 = acos(gSetModelInstances_gEnvironment_0[_S294].skySun_0.w);

    return gSetModelInstances_gEnvironment_0[_S294].skySunRadiance_0.xyz * (1.0f - smoothstep(radius_1 * 0.89999997615814209f, radius_1 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S295 - gSetModelInstances_gEnvironment_0[_S294].skySun_0.xyz), 1.0f))));
}


#line 247
float3 SkyMoonDisk_0(int _S296, float3 _S297)
{

#line 100
    float3 moon_0 = gSetModelInstances_gEnvironment_0[_S296].skyMoon_0.xyz;
    float radius_2 = acos(clamp(gSetModelInstances_gEnvironment_0[_S296].skyMoon_0.w, -1.0f, 1.0f));

#line 101
    bool _S298;
    if(radius_2 <= 0.0f)
    {

#line 102
        _S298 = true;

#line 102
    }
    else
    {

#line 102
        _S298 = (gSetModelInstances_gEnvironment_0[_S296].skyMoonRadiance_0.w) <= 0.0f;

#line 102
    }

#line 102
    if(_S298)
    {

#line 103
        return (float3)0.0f;
    }
    float disk_0 = 1.0f - smoothstep(radius_2 * 0.89999997615814209f, radius_2 * 1.1000000238418579f, 2.0f * asin(min(0.5f * length(_S297 - moon_0), 1.0f)));
    if(disk_0 <= 0.0f)
    {

#line 107
        return (float3)0.0f;
    }

#line 108
    float3 across_2 = (_S297 - moon_0 * dot(_S297, moon_0)) / max(sin(radius_2), 9.99999997475242708e-07f);

    return gSetModelInstances_gEnvironment_0[_S296].skyMoonRadiance_0.xyz * saturate(dot(normalize(across_2 - moon_0 * sqrt(saturate(1.0f - dot(across_2, across_2)))), gSetModelInstances_gEnvironment_0[_S296].skySun_0.xyz)) * disk_0;
}


#line 57 "src/gfx/shaders/gi.slang"
float2 GiOctahedral_0(float3 n_1)
{
    float3 _S299 = n_1 / (abs(n_1.x) + abs(n_1.y) + abs(n_1.z));
    float2 _S300 = _S299.xy;

#line 60
    float2 o_1;
    if((_S299.z) < 0.0f)
    {

#line 61
        o_1 = (1.0f - abs(_S299.yx)) * select(_S300 >= 0.0f, (float2)1.0f, (float2)-1.0f);

#line 61
    }
    else
    {

#line 61
        o_1 = _S300;

#line 61
    }

    return o_1;
}


#line 12001 "hlsl.meta.slang"
float3 ViewRay_0(uint _S301, uint _S302, float2 _S303)
{

#line 39 "src/gfx/shaders/common.slang"
    float4 nearPoint_0 = mul(gSetView_gViewData_0[_S301][_S302].inverseViewProjection_1, float4(_S303, 1.0f, 1.0f));
    float4 farPoint_0 = mul(gSetView_gViewData_0[_S301][_S302].inverseViewProjection_1, float4(_S303, 0.0f, 1.0f));
    return normalize(farPoint_0.xyz * nearPoint_0.w - nearPoint_0.xyz * farPoint_0.w);
}


#line 113 "src/gfx/shaders/ibl.slang"
uint SkyStarHash_0(uint2 cell_0)
{
    uint hash_0 = (cell_0.x * 2376512323U) ^ (cell_0.y * 3625334849U);

    uint hash_1 = (hash_0 ^ (hash_0 >> int(13))) * 2146121005U;

    return hash_1 ^ (hash_1 >> int(15));
}


#line 13442 "hlsl.meta.slang"
float3 SkyStars_0(int _S304, float3 _S305)
{

#line 13442
    bool _S306;

#line 135 "src/gfx/shaders/ibl.slang"
    if((gSetModelInstances_gEnvironment_0[_S304].skySun_0.y) > 0.0f)
    {

#line 135
        _S306 = true;

#line 135
    }
    else
    {

#line 135
        _S306 = (gSetModelInstances_gEnvironment_0[_S304].skySunRadiance_0.w) <= 0.0f;

#line 135
    }

#line 135
    if(_S306)
    {

#line 136
        return (float3)0.0f;
    }

#line 137
    float latitude_0 = gSetModelInstances_gEnvironment_0[_S304].skyNight_0.y;
    float _S307 = _S305.y;

#line 138
    float _S308 = - _S305.z;
    float _S309 = sin(latitude_0);

#line 139
    float _S310 = cos(latitude_0);

#line 139
    float sinDeclination_0 = _S307 * _S309 + _S308 * _S310;

    float ascension_0 = gSetModelInstances_gEnvironment_0[_S304].skyNight_0.x - atan2(- _S305.x, _S307 * _S310 - _S308 * _S309);
    float cosDeclination_0 = sqrt(saturate(1.0f - sinDeclination_0 * sinDeclination_0));
    float3 equatorial_0 = float3(cosDeclination_0 * cos(ascension_0), cosDeclination_0 * sin(ascension_0), sinDeclination_0);

    int2 _S311 = int2(floor((GiOctahedral_0(equatorial_0) * 0.5f + 0.5f) * 1024.0f));
    uint _S312 = min(gShadingViewId_0, 3U);

    float _S313 = 0.69999998807907104f * max(length(ViewRay_0(gPushConstants_0.frameIndex_0, _S312, float2(0.0f, 2.0f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S312].viewport_0.w, 1.0f))) - ViewRay_0(gPushConstants_0.frameIndex_0, _S312, float2(0.0f, 0.0f))), 9.9999997473787516e-06f);
    float3 _S314 = (float3)0.0f;

#line 149
    int y_0 = int(-1);

#line 149
    float3 light_7 = _S314;
    for(;;)
    {

#line 150
        if(y_0 <= int(1))
        {
        }
        else
        {

#line 150
            break;
        }

#line 150
        int x_1 = int(-1);

#line 150
        float3 light_8 = light_7;
        for(;;)
        {

#line 151
            if(x_1 <= int(1))
            {
            }
            else
            {

#line 151
                break;
            }
            int2 other_2 = _S311 + int2(x_1, y_0);
            int _S315 = other_2.x;

#line 154
            int2 other_3;

#line 154
            if(_S315 < int(0))
            {

#line 154
                other_3 = int2(int(0), int(1023) - other_2.y);

#line 154
            }
            else
            {

#line 156
                if(_S315 >= int(1024))
                {

#line 156
                    other_3 = int2(int(1023), int(1023) - other_2.y);

#line 156
                }
                else
                {

#line 156
                    other_3 = other_2;

#line 156
                }

#line 154
            }



            int _S316 = other_3.y;

#line 158
            int2 other_4;

#line 158
            if(_S316 < int(0))
            {

#line 158
                other_4 = int2(int(1023) - other_3.x, int(0));

#line 158
            }
            else
            {

#line 160
                if(_S316 >= int(1024))
                {

#line 160
                    other_4 = int2(int(1023) - other_3.x, int(1023));

#line 160
                }
                else
                {

#line 160
                    other_4 = other_3;

#line 160
                }

#line 158
            }



            uint hash_2 = SkyStarHash_0(uint2(other_4));
            if((hash_2 & 255U) >= 3U)
            {

#line 164
                x_1 = x_1 + int(1);

#line 151
                continue;
            }

#line 170
            float angle_2 = length(GiFromOctahedral_0((float2(other_4) + float2(float((hash_2 >> int(8)) & 255U), float((hash_2 >> int(16)) & 255U)) / 255.0f) / 1024.0f * 2.0f - 1.0f) - equatorial_0);

#line 170
            light_8 = light_8 + 5.07812472627655609e-11f * pow(10.0f, -0.40000000596046448f * max(6.5f + 2.0f * log10((float(SkyStarHash_0(uint2(hash_2, 2654435769U))) + 0.5f) / 4.294967296e+09f), -1.5f)) / (6.2831854820251465f * _S313 * _S313) * exp(-0.5f * angle_2 * angle_2 / (_S313 * _S313));

#line 151
            x_1 = x_1 + int(1);

#line 151
        }

#line 150
        y_0 = y_0 + int(1);

#line 150
        light_7 = light_8;

#line 150
    }

#line 173
    return light_7;
}


#line 173
float3 SkyRadiance_0(int _S317, float3 _S318)
{

#line 253
    float3 color_8 = SkyGlow_0(_S317, _S318) + SkySunDisk_0(_S317, _S318);

#line 253
    float3 color_9;
    if((gSetModelInstances_gEnvironment_0[_S317].skyMoonRadiance_0.w) > 0.0f)
    {

#line 254
        color_9 = color_8 + SkyMoonDisk_0(_S317, _S318);

#line 254
    }
    else
    {

#line 254
        color_9 = color_8;

#line 254
    }

    return color_9 + SkyStars_0(_S317, _S318);
}


#line 256
float4 EnvironmentRadianceClearSunLit_0(int _S319, float3 _S320, float _S321)
{

#line 292
    float lod_0 = _S321 * (gSetModelInstances_gEnvironment_0[_S319].levelCount_0 - 1.0f);
    float3 d_2 = EnvironmentDirection_0(_S320);

    float4 sampled_0 = gSetGlobalTextures_gTextures_0[gSetModelInstances_gEnvironment_0[_S319].textureId_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S319].samplerId_1], EnvironmentCoordinates_0(d_2), lod_0);

#line 295
    bool _S322;
    if((gSetModelInstances_gEnvironment_0[_S319].skySunRadiance_0.w) > 0.0f)
    {

#line 296
        _S322 = lod_0 < 1.0f;

#line 296
    }
    else
    {

#line 296
        _S322 = false;

#line 296
    }

#line 296
    if(_S322)
    {

#line 297
        sampled_0.xyz = lerp(SkyRadiance_0(_S319, d_2), sampled_0.xyz, (float3)lod_0);

#line 296
    }

    return sampled_0 * gPushConstants_0.environmentIntensity_0;
}


#line 1461 "src/gfx/shaders/clouds.slang"
float2 CloudEnvironmentUv_0(float3 d_3)
{

#line 1461
    float3 _S323 = d_3;

    _S323[int(1)] = max(d_3.y, 0.0f);
    float2 p_0 = _S323.xz / max(abs(_S323.x) + _S323.y + abs(_S323.z), 9.99999997475242708e-07f);
    float _S324 = p_0.x;

#line 1465
    float _S325 = p_0.y;

#line 1465
    return float2(_S324 + _S325, _S324 - _S325) * 0.5f + 0.5f;
}


#line 1547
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

#line 1559
        float under_2;
        if(reach_1 > 9.99999997475242708e-07f)
        {

#line 1560
            under_2 = saturate(0.5f - 0.5f * direction_14.y / reach_1);

#line 1560
        }
        else
        {

#line 1560
            if((direction_14.y) < 0.0f)
            {

#line 1560
                under_2 = 1.0f;

#line 1560
            }
            else
            {

#line 1560
                under_2 = 0.0f;

#line 1560
            }

#line 1560
        }
        float4 seen_1 = (float4)0.0f;

#line 1561
        float4 seen_2;
        if(under_2 < 1.0f)
        {

#line 1562
            seen_2 = (1.0f - under_2) * gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_14), level_6);

#line 1562
        }
        else
        {

#line 1562
            seen_2 = seen_1;

#line 1562
        }

        if(under_2 > 0.0f)
        {
            float _S326 = max(- direction_14.y, 0.0f);
            float4 mirrored_1 = gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(float3(direction_14.x, _S326, direction_14.z)), level_6);

#line 1567
            seen_2 = seen_2 + under_2 * float4(mirrored_1.xyz * SkySeaReflectance_0(_S326, gSetModelInstances_gEnvironment_0[int(0)].skySea_0.w), mirrored_1.w);

#line 1564
        }

#line 1570
        return seen_2;
    }

    return lerp(float4(0.0f, 0.0f, 0.0f, 1.0f), gSetGlobalTextures_gTextures_0[124U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], CloudEnvironmentUv_0(direction_14), level_6), (float4)saturate(1.0f + direction_14.y / max(roughness_7, 0.05000000074505806f)));
}


#line 1573
float4 EnvironmentRadianceSunLit_0(int _S327, float3 _S328, float _S329, float _S330)
{

#line 1573
    float4 _S331 = EnvironmentRadianceClearSunLit_0(_S327, _S328, _S329);

#line 334 "src/gfx/shaders/ibl.slang"
    if(Skipped_0(2048U))
    {

#line 335
        return _S331;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {

#line 338
        return _S331;
    }

#line 339
    float4 clouds_1 = CloudEnvironmentAt_0(_S328, _S330);
    float _S332 = clouds_1.w;

#line 340
    return float4(_S331.xyz * _S332 + clouds_1.xyz, _S331.w * _S332);
}


#line 313 "src/gfx/shaders/aerialperspective.slang"
float FogSunLitShare_0(float3 radiance_8, float sunLit_0)
{
    return saturate(sunLit_0 / max(Luminance_0(radiance_8), 9.999999960041972e-13f));
}


#line 315
float EnvironmentMeanSunLit_0(int _S333)
{

#line 90 "src/gfx/shaders/ibl.slang"
    return max(gSetModelInstances_gEnvironment_0[_S333].irradiance_0[int(0)].w * 0.28209498524665833f, 0.0f) * gPushConstants_0.environmentIntensity_0;
}


#line 90
float3 FogAround_0(int _S334, float3 _S335, float _S336, out float3 _S337)
{

#line 90
    float3 _S338 = EnvironmentMean_0(_S334);

#line 90
    float4 _S339 = EnvironmentRadianceSunLit_0(_S334, _S335, 0.20000000298023224f, 0.60000002384185791f);

#line 307 "src/gfx/shaders/aerialperspective.slang"
    float3 _S340 = _S339.xyz;

#line 307
    float3 _S341 = _S336 * _S340;
    float3 _S342 = (1.0f - _S336) * _S338;

#line 307
    _S337 = _S341 * FogSunLitShare_0(_S340, _S339.w) + _S342 * FogSunLitShare_0(_S338, EnvironmentMeanSunLit_0(_S334));

    return _S341 + _S342;
}


#line 309
float3 FogAroundShaded_0(int _S343, float3 _S344, float _S345, float _S346)
{

#line 321
    float3 ground_0;

#line 321
    float3 _S347 = FogAround_0(_S343, _S344, _S345, ground_0);

    return _S347 - (1.0f - _S346) * ground_0;
}


#line 323
float3 FogSourceToward_0(uint _S348, int _S349, float3 _S350, float _S351, float _S352)
{

#line 1034
    return FogSunToward_0(_S348, _S349, _S350, _S351, _S352) + FogAroundShaded_0(int(0), _S350, gSetModelInstances_gAerialPerspectiveData_0[_S348][_S349].fogForwardShare_0, _S352);
}


#line 1034
void FogToSky_0(uint _S353, int _S354, float3 _S355, float _S356, float _S357, float _S358, out float3 _S359, out float3 _S360)
{

#line 1034
    StructuredBuffer<AerialPerspectiveData_0 > _S361 = gSetModelInstances_gAerialPerspectiveData_0[_S353];

#line 1154
    float3 _S362 = (float3)0.0f;

#line 1154
    _S359 = _S362;
    _S360 = (float3)1.0f;

#line 1155
    bool _S363;
    if((_S361[_S354].enabled_2) == 0U)
    {

#line 1156
        _S363 = true;

#line 1156
    }
    else
    {

#line 1156
        _S363 = (_S361[_S354].fog_0.x) <= 0.0f;

#line 1156
    }

#line 1156
    if(_S363)
    {

#line 1157
        return;
    }

#line 1157
    float _S364 = AerialPerspectiveAltitude_0(_S353, _S354, _S356);

#line 1162
    float _S365 = min(2.0f * _S357 * _S357, 1.0f);

#line 1162
    float3 airDepth_0;

#line 1162
    float through_0;

#line 1162
    float depth_3;
    if(_S365 < 0.0010000000474974513f)
    {

        float lowest_0;
        bool sky_0;

#line 1167
        float _S366 = FogDepthAlongDirection_0(_S353, _S354, _S355, _S364, lowest_0, sky_0);

        float _S367 = exp(- _S366);


        if(sky_0)
        {

#line 1172
            _S363 = (_S361[_S354].skyAir_0) != 0U;

#line 1172
        }
        else
        {

#line 1172
            _S363 = false;

#line 1172
        }

#line 1172
        if(_S363)
        {

#line 1172
            _S363 = _S366 > 9.99999997475242708e-07f;

#line 1172
        }
        else
        {

#line 1172
            _S363 = false;

#line 1172
        }

#line 1172
        if(_S363)
        {

#line 1172
            airDepth_0 = SkyMediumAlong_0(lowest_0, lowest_0, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x).extinction_3 * (_S366 / max(FogExtinction_1(_S353, _S354, lowest_0), 9.999999960041972e-13f));

#line 1172
        }
        else
        {

#line 1172
            airDepth_0 = _S362;

#line 1172
        }

#line 1172
        through_0 = _S367;

#line 1172
        depth_3 = _S366;

#line 1163
    }
    else
    {

#line 1163
        float _S368 = FogDepthToSky_1(_S353, _S354, _S364, 1.0f);

#line 1163
        float _S369 = FogDepthToGround_1(_S353, _S354, _S364, 1.0f);

#line 1181
        float upLeast_0 = _S368 / max(FogDepthToSky_1(_S353, _S354, _S364, 0.0f), 9.999999960041972e-13f);
        float downLeast_0 = _S369 / max(FogDepthToGround_1(_S353, _S354, _S364, 0.0f), 9.999999960041972e-13f);
        float _S370 = _S355.y;

#line 1183
        float _S371 = max(_S370 - _S365, -1.0f);
        float _S372 = min(_S370 + _S365, 1.0f);

#line 1184
        through_0 = saturate((FogThroughIntegral_0(_S368, upLeast_0, max(_S372, 0.0f)) - FogThroughIntegral_0(_S368, upLeast_0, max(_S371, 0.0f)) + FogThroughIntegral_0(_S369, downLeast_0, max(- _S371, 0.0f)) - FogThroughIntegral_0(_S369, downLeast_0, max(- _S372, 0.0f))) / max(_S372 - _S371, 9.99999997475242708e-07f));

#line 1184
        airDepth_0 = _S362;

#line 1184
        depth_3 = 0.0f;

#line 1163
    }

#line 1190
    float3 _S373 = _S361[_S354].fogScattering_0.xyz * FogSourceToward_0(_S353, _S354, _S355, _S364, _S358);

#line 1190
    _S359 = _S373 * (1.0f - through_0);
    _S360 = (float3)through_0;

#line 1200
    if(any(airDepth_0 > 0.0f))
    {
        float3 both_0 = airDepth_0 + depth_3;
        float3 _S374 = exp(- both_0);

#line 1203
        float3 hidden_0 = 1.0f - _S374;

        _S359 = _S373 * (depth_3 / both_0) * hidden_0 + SkyGlow_0(int(0), EnvironmentDirection_0(_S355)) * gPushConstants_0.environmentIntensity_0 * (airDepth_0 / both_0 * hidden_0 + _S374 - through_0);

#line 1200
    }

#line 1207
    return;
}


#line 1207
float3 EnvironmentRadiance_0(int _S375, float3 _S376, float _S377, float _S378)
{

#line 325 "src/gfx/shaders/ibl.slang"
    return EnvironmentRadianceSunLit_0(_S375, _S376, _S377, _S378).xyz;
}


#line 325
float3 EnvironmentRadiance_1(int _S379, float3 _S380, float _S381)
{

#line 345
    return EnvironmentRadiance_0(_S379, _S380, _S381, _S381);
}


#line 345
float3 EnvironmentRadianceClear_0(int _S382, float3 _S383, float _S384)
{

#line 285
    return EnvironmentRadianceClearSunLit_0(_S382, _S383, _S384).xyz;
}


#line 285
float3 BackdropRadiance_0(int _S385, float3 _S386, out float3 _S387)
{

#line 307
    _S387 = (float3)0.0f;
    if(!((gSetModelInstances_gEnvironment_0[_S385].skySunRadiance_0.w) > 0.0f))
    {

#line 309
        return EnvironmentRadianceClear_0(_S385, _S386, 0.0f);
    }

#line 310
    float3 d_4 = EnvironmentDirection_0(_S386);
    _S387 = SkySunDisk_0(_S385, d_4);
    if((gSetModelInstances_gEnvironment_0[_S385].skyMoonRadiance_0.w) > 0.0f)
    {

#line 313
        _S387 = _S387 + SkyMoonDisk_0(_S385, d_4);

#line 312
    }

    _S387 = _S387 * gPushConstants_0.environmentIntensity_0;
    return (SkyGlow_0(_S385, d_4) + SkyStars_0(_S385, d_4)) * gPushConstants_0.environmentIntensity_0;
}


#line 315
float3 EnvironmentRadianceWithoutLights_0(int _S388, float3 _S389)
{

#line 356
    if(!((gSetModelInstances_gEnvironment_0[_S388].skySunRadiance_0.w) > 0.0f))
    {

#line 357
        return EnvironmentRadiance_1(_S388, _S389, 1.0f / max(gSetModelInstances_gEnvironment_0[_S388].levelCount_0 - 1.0f, 1.0f));
    }

#line 358
    float3 disks_0;

#line 358
    float3 _S390 = BackdropRadiance_0(_S388, _S389, disks_0);

    if(Skipped_0(2048U))
    {

#line 361
        return _S390;
    }
    if(!((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].cloudEnvironment_0.x) > 0.0f))
    {

#line 364
        return _S390;
    }

#line 365
    float4 clouds_2 = CloudEnvironmentAt_0(_S389, 0.0f);
    return _S390 * clouds_2.w + clouds_2.xyz;
}


#line 366
float3 EnvironmentRadianceSeenFrom_0(int _S391, float3 _S392, float _S393)
{

#line 379
    float3 fogLight_0;
    float3 fogTransmittance_0;

#line 380
    FogToSky_0(gPushConstants_0.frameIndex_0, int(0), _S392, _S393, 0.0f, 1.0f, fogLight_0, fogTransmittance_0);

    return EnvironmentRadianceWithoutLights_0(_S391, _S392) * fogTransmittance_0 + fogLight_0;
}


#line 382
float3 EnvironmentRadianceSeenAt_0(int _S394, float3 _S395, float3 _S396)
{

#line 637
    if(!Skipped_0(4096U))
    {
        uint _S397 = gPushConstants_0.frameIndex_0;
        float depth_4 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].surface_0.x - _S396.y) * gPushConstants_0.metersPerUnit_0;

#line 640
        bool _S398;
        if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
        {

#line 641
            _S398 = depth_4 > 0.0f;

#line 641
        }
        else
        {

#line 641
            _S398 = false;

#line 641
        }

#line 641
        if(_S398)
        {

#line 642
            return OceanEnvironmentAt_0(_S397, int(0), depth_4, _S395);
        }

#line 637
    }

#line 644
    return EnvironmentRadianceSeenFrom_0(_S394, _S395, _S396.y);
}


#line 6202 "src/gfx/shaders/gi.slang"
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


#line 5625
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


#line 296
float GiClipWeight_0(GiClipView_0 clip_10, float3 position_12)
{

#line 296
    uint lookupLevel_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0;

#line 296
    bool _S399;



    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].lookupLevel_0) != 0U)
    {

#line 300
        _S399 = (clip_10.level_1 + 1U) < lookupLevel_1;

#line 300
    }
    else
    {

#line 300
        _S399 = false;

#line 300
    }

#line 300
    if(_S399)
    {

#line 301
        return 0.0f;
    }

#line 302
    float3 _S400 = clip_10.volumeOrigin_1.xyz;

#line 302
    float _S401 = clip_10.volumeOrigin_1.w;

#line 302
    float3 coordinate_2 = (position_12 - _S400) / _S401;
    float3 _S402 = float3(clip_10.volumeSize_1.xyz);
    float _S403 = coordinate_2.x;

#line 304
    float _S404 = coordinate_2.y;

#line 304
    float _S405 = coordinate_2.z;

#line 304
    float _S406 = min(min(_S403, _S404), min(_S405, min(min(_S402.x - _S403, _S402.y - _S404), _S402.z - _S405)));



    if((clip_10.clip_1 + 1U) >= (clip_10.clipCount_1))
    {

#line 309
        return saturate(_S406 / clip_10.probeSpacing_0);
    }

#line 317
    GiClipView_0 last_5 = GiClipViewAt_0(clip_10.clipCount_1 - 1U);
    float3 lastLow_0 = (last_5.volumeOrigin_1.xyz - _S400) / _S401;



    vector<bool,3> _S407 = lastLow_0 > -0.5f;
    vector<bool,3> _S408 = (lastLow_0 + float3(last_5.volumeSize_1.xyz) * (last_5.volumeOrigin_1.w / _S401)) < (_S402 + clip_10.probeSpacing_0 - 0.5f);

#line 323
    float clampedEdge_0 = 1.00000001504746622e+30f;

#line 323
    uint axisIt_0 = 0U;

    for(;;)
    {

#line 325
        if(axisIt_0 < 3U)
        {
        }
        else
        {

#line 325
            break;
        }

#line 325
        float clampedEdge_1;

        if(_S407[axisIt_0])
        {

#line 327
            clampedEdge_1 = min(clampedEdge_0, coordinate_2[axisIt_0]);

#line 327
        }
        else
        {

#line 327
            clampedEdge_1 = clampedEdge_0;

#line 327
        }

        if(_S408[axisIt_0])
        {

#line 329
            clampedEdge_0 = min(clampedEdge_1, _S402[axisIt_0] - coordinate_2[axisIt_0]);

#line 329
        }
        else
        {

#line 329
            clampedEdge_0 = clampedEdge_1;

#line 329
        }

#line 325
        axisIt_0 = axisIt_0 + 1U;

#line 325
    }

#line 332
    float width_1 = clip_10.fadeExtent_1.w;
    float3 beyond_0 = abs(position_12 - clip_10.fadeCenter_1.xyz) - (clip_10.fadeExtent_1.xyz - (clip_10.probeSpacing_0 * _S401 + width_1));
    float fade_0 = 1.0f - smoothstep(0.0f, width_1, max(beyond_0.x, max(beyond_0.y, beyond_0.z)));

    if(_S406 <= (clip_10.probeSpacing_0))
    {

#line 337
        return 0.0f;
    }

#line 338
    return min(fade_0, saturate((clampedEdge_0 - clip_10.probeSpacing_0) * _S401 / width_1));
}


#line 5870
bool GiSidesHas_0(GiSeen_0 seen_4, GiClipView_0 clip_11)
{

#line 5870
    bool has_0 = false;

#line 5870
    uint slotIt_0 = 0U;


    for(;;)
    {

#line 5873
        if(slotIt_0 < 2U)
        {
        }
        else
        {

#line 5873
            break;
        }

#line 5874
        if(has_0)
        {

#line 5874
            has_0 = true;

#line 5874
        }
        else
        {

#line 5873
            uint _S409 = slotIt_0;

#line 5873
            bool _S410;
            if(((seen_4.masks_0[slotIt_0]) & 536870912U) != 0U)
            {

#line 5874
                _S410 = (((seen_4.masks_0[_S409]) >> 27U) & 3U) == ((clip_11.level_1) & 3U);

#line 5874
            }
            else
            {

#line 5874
                _S410 = false;

#line 5874
            }

#line 5874
            has_0 = _S410;

#line 5874
        }

#line 5873
        slotIt_0 = slotIt_0 + 1U;

#line 5873
    }

    return has_0;
}


#line 5644
GiSample_0 GiSampleClipAt_0(GiClipView_0 gi_10, float3 coordinate_3)
{

#line 5644
    float3 _S411 = coordinate_3;


    float3 _S412 = float3(gi_10.volumeSize_1.xyz);



    _S411[int(0)] = clamp(coordinate_3.x, 0.5f, _S412.x - 0.5f) + float(gi_10.volumeImageX_1);
    _S411[int(2)] = clamp(_S411.z, 0.5f, _S412.z - 0.5f) + float(gi_10.volumeImage_1.w);
    float3 uvw_0 = _S411 / float3(gi_10.volumeImage_1.xyz);

#line 5646
    GiSample_0 result_0;

#line 5654
    float4 _S413 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], uvw_0, 0.0f);

#line 5654
    result_0.last_4 = _S413;
    float weight_1 = _S413.w;
    bool _S414 = weight_1 > 1.00000001168609742e-07f;

#line 5656
    result_0.valid_1 = _S414;

#line 5656
    float scale_1;
    if(_S414)
    {

#line 5657
        scale_1 = 1.0f / weight_1;

#line 5657
    }
    else
    {

#line 5657
        scale_1 = 0.0f;

#line 5657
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


#line 5851
float3 GiSidesTap_0(GiClipView_0 clip_12, float3 position_13, float3 normal_14)
{
    float _S415 = clip_12.volumeOrigin_1.w;
    return clamp((position_13 + normal_14 * (0.5f * _S415) - clip_12.volumeOrigin_1.xyz) / _S415, (float3)0.5f, float3(clip_12.volumeSize_1.xyz) - 0.5f) - 0.5f;
}


#line 5909
int3 GiSidesStep_0(uint step_1)
{
    if(step_1 == 0U)
    {

#line 5912
        return int3(int(0), int(0), int(0));
    }

#line 5913
    uint _S416 = step_1 - 1U;

#line 5913
    uint axis_1 = _S416 >> int(1);
    int3 _S417 = int3(int(axis_1 == 0U), int(axis_1 == 1U), int(axis_1 == 2U));

#line 5914
    int _S418;

#line 5914
    if((_S416 & 1U) == 0U)
    {

#line 5914
        _S418 = int(1);

#line 5914
    }
    else
    {

#line 5914
        _S418 = int(-1);

#line 5914
    }

#line 5914
    return _S417 * _S418;
}


#line 6264
uint GiSidesHidden_0(GiClipView_0 clip_13, float3 coordinate_4, float3 position_14, float3 normal_15, GiSeen_0 seen_5, out int3 step_2)
{

#line 6264
    bool _S419;

    int3 _S420 = int3(int(0), int(0), int(0));

#line 6266
    step_2 = _S420;
    if(((seen_5.masks_0[int(0)]) | (seen_5.masks_0[int(1)])) == 0U)
    {

#line 6268
        return 0U;
    }

#line 6268
    uint mask_2 = 0U;

#line 6268
    uint slotIt_1 = 0U;

    for(;;)
    {

#line 6270
        if(slotIt_1 < 2U)
        {
        }
        else
        {

#line 6270
            break;
        }

#line 6270
        uint _S421 = slotIt_1;


        if(((seen_5.masks_0[slotIt_1]) & 536870912U) != 0U)
        {

#line 6273
            _S419 = (((seen_5.masks_0[_S421]) >> 27U) & 3U) == ((clip_13.level_1) & 3U);

#line 6273
        }
        else
        {

#line 6273
            _S419 = false;

#line 6273
        }

#line 6273
        if(_S419)
        {

#line 6273
            mask_2 = seen_5.masks_0[_S421];

#line 6273
        }

#line 6270
        slotIt_1 = slotIt_1 + 1U;

#line 6270
    }

#line 6276
    if(mask_2 == 0U)
    {

#line 6276
        _S419 = true;

#line 6276
    }
    else
    {

#line 6276
        _S419 = (mask_2 & 16384U) != 0U;

#line 6276
    }

#line 6276
    if(_S419)
    {

#line 6277
        return 0U;
    }

#line 6278
    float3 tap_0 = GiSidesTap_0(clip_13, position_14, normal_15);
    int3 first_3 = int3(floor(tap_0));

    int3 first_4 = first_3 + select((first_3 & int(1)) != int3(int((mask_2 >> 8U) & 1U), int((mask_2 >> 9U) & 1U), int((mask_2 >> 10U) & 1U)), select((tap_0 - float3(first_3)) < 0.5f, int3(int(-1), int(-1), int(-1)), int3(int(1), int(1), int(1))), _S420);

    int3 _S422 = GiSidesStep_0((mask_2 >> 11U) & 7U);

#line 6283
    step_2 = _S422;
    int3 first_5 = first_4 + _S422;

    float3 lookup_0 = clamp(coordinate_4 + float3(_S422), (float3)0.5f, float3(clip_13.volumeSize_1.xyz) - 0.5f) - 0.5f;
    int3 _S423 = int3(floor(lookup_0));
    float3 _S424 = lookup_0 - float3(_S423);

#line 6288
    uint cornerIt_1 = 0U;

#line 6288
    uint hidden_1 = 0U;

    for(;;)
    {

#line 6290
        if(cornerIt_1 < 8U)
        {
        }
        else
        {

#line 6290
            break;
        }
        int3 corner_1 = int3(int(cornerIt_1 & 1U), int((cornerIt_1 >> int(1)) & 1U), int(cornerIt_1 >> int(2)));
        int3 offset_1 = _S423 + corner_1 - first_5;
        if(any(offset_1 < int(0)))
        {

#line 6294
            _S419 = true;

#line 6294
        }
        else
        {

#line 6294
            _S419 = any(offset_1 > int(1));

#line 6294
        }

#line 6294
        uint hidden_2;

#line 6294
        if(_S419)
        {

#line 6301
            float3 share_4 = lerp(1.0f - _S424, _S424, float3(corner_1));
            if((share_4.x * share_4.y * share_4.z) < 0.03125f)
            {

#line 6302
                hidden_2 = hidden_1 | (1U << cornerIt_1);

#line 6302
            }
            else
            {

#line 6302
                hidden_2 = hidden_1;

#line 6302
            }

            cornerIt_1 = cornerIt_1 + 1U;

#line 6304
            hidden_1 = hidden_2;

#line 6290
            continue;
        }

#line 6306
        if((mask_2 & (1U << uint(offset_1.x + offset_1.y * int(2) + offset_1.z * int(4)))) == 0U)
        {

#line 6306
            hidden_2 = hidden_1 | (1U << cornerIt_1);

#line 6306
        }
        else
        {

#line 6306
            hidden_2 = hidden_1;

#line 6306
        }

#line 6290
        cornerIt_1 = cornerIt_1 + 1U;

#line 6290
        hidden_1 = hidden_2;

#line 6290
    }

#line 6309
    return hidden_1;
}


#line 138
float3 GiFacingAxis_0(uint facing_3)
{
    float3 axis_2 = (float3)0.0f;
    uint _S425 = facing_3 >> int(1);

#line 141
    float _S426;

#line 141
    if((facing_3 & 1U) != 0U)
    {

#line 141
        _S426 = -1.0f;

#line 141
    }
    else
    {

#line 141
        _S426 = 1.0f;

#line 141
    }

#line 141
    axis_2[_S425] = _S426;
    return axis_2;
}


#line 211
bool GiVoxelBetweenSides_0(GiVoxel_0 voxel_12)
{
    return ((((voxel_12.emissionB_0) >> 19U) & ((voxel_12.emissionB_0) >> 25U)) & 63U) != 0U;
}




bool GiVoxelSided_0(GiVoxel_0 voxel_13, bool sheets_0)
{

#line 219
    bool _S427;

    if(((voxel_13.normal_0) & 2147483648U) != 0U)
    {

#line 221
        if(GiVoxelBetweenSides_0(voxel_13))
        {

#line 221
            _S427 = true;

#line 221
        }
        else
        {

#line 221
            if(sheets_0)
            {

#line 221
                _S427 = ((voxel_13.emissionB_0) & 262144U) != 0U;

#line 221
            }
            else
            {

#line 221
                _S427 = false;

#line 221
            }

#line 221
        }

#line 221
    }
    else
    {

#line 221
        _S427 = false;

#line 221
    }

#line 221
    return _S427;
}


#line 5695
uint GiFarSides_0(GiClipView_0 gi_11, float3 coordinate_5, float3 normal_16, float3 surface_2)
{

#line 5695
    bool _S428;

    uint3 size_4 = gi_11.volumeSize_1.xyz;
    float3 tap_1 = clamp(coordinate_5, (float3)0.5f, float3(size_4) - 0.5f) - 0.5f;
    int3 _S429 = int3(floor(tap_1));
    float3 _S430 = tap_1 - float3(_S429);

    bool _S431 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheThin_0) > 1U;

#line 5702
    uint cornerIt_2 = 0U;

#line 5702
    uint far_0 = 0U;
    for(;;)
    {

#line 5703
        if(cornerIt_2 < 8U)
        {
        }
        else
        {

#line 5703
            break;
        }
        int3 corner_2 = int3(int(cornerIt_2 & 1U), int((cornerIt_2 >> int(1)) & 1U), int(cornerIt_2 >> int(2)));
        float3 share_5 = lerp(1.0f - _S430, _S430, float3(corner_2));
        int3 at_3 = _S429 + corner_2;

#line 5707
        bool _S432;
        if((share_5.x * share_5.y * share_5.z) <= 0.0f)
        {

#line 5708
            _S432 = true;

#line 5708
        }
        else
        {

#line 5708
            _S432 = !GiInside_0(at_3, size_4);

#line 5708
        }

#line 5708
        if(_S432)
        {

#line 5709
            cornerIt_2 = cornerIt_2 + 1U;

#line 5703
            continue;
        }

#line 5710
        GiVoxel_0 voxel_14 = gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)];
        float3 _S433 = float3(at_3) + 0.5f;

#line 5711
        float3 offset_2 = coordinate_5 - _S433;

#line 5724
        uint _S434 = ((gSetModelInstances_gGiVoxels_0[gi_11.voxelFirst_1 + GiVoxelIndex_0(uint3(at_3), size_4)].emissionB_0) >> 19U) & 63U;

#line 5724
        bool behind_2 = false;

#line 5724
        uint facingIt_0 = 0U;

        for(;;)
        {

#line 5726
            bool _S435;

#line 5726
            if(facingIt_0 < 6U)
            {

#line 5726
                _S435 = _S434 != 0U;

#line 5726
            }
            else
            {

#line 5726
                _S435 = false;

#line 5726
            }

#line 5726
            if(_S435)
            {
            }
            else
            {

#line 5726
                break;
            }

#line 5727
            if(behind_2)
            {

#line 5727
                behind_2 = true;

#line 5727
            }
            else
            {

#line 5727
                if((_S434 & (1U << facingIt_0)) != 0U)
                {

#line 5727
                    _S428 = (dot(offset_2, GiFacingAxis_0(facingIt_0))) < -0.5f;

#line 5727
                }
                else
                {

#line 5727
                    _S428 = false;

#line 5727
                }

#line 5727
                behind_2 = _S428;

#line 5727
            }

#line 5726
            facingIt_0 = facingIt_0 + 1U;

#line 5726
        }

        if(behind_2)
        {

#line 5728
            if(((voxel_14.normal_0) & 2147483648U) != 0U)
            {

#line 5728
                _S428 = (dot(GiVoxelNormal_0(voxel_14.normal_0), normal_16)) >= 0.5f;

#line 5728
            }
            else
            {

#line 5728
                _S428 = false;

#line 5728
            }

#line 5728
            _S428 = !_S428;

#line 5728
        }
        else
        {

#line 5728
            _S428 = false;

#line 5728
        }

#line 5728
        uint far_1;

#line 5728
        if(_S428)
        {

#line 5728
            far_1 = far_0 | (1U << cornerIt_2);

#line 5728
        }
        else
        {

#line 5728
            far_1 = far_0;

#line 5728
        }

        if(!GiVoxelSided_0(voxel_14, _S431))
        {

#line 5730
            far_0 = far_1;
            cornerIt_2 = cornerIt_2 + 1U;

#line 5703
            continue;
        }

#line 5739
        float3 voxelNormal_0 = GiVoxelNormal_0(voxel_14.normal_0);

#line 5739
        bool _S436;
        if((dot(offset_2, voxelNormal_0) - GiVoxelPlane_0(voxel_14.normal_0)) < -0.03125f)
        {

#line 5740
            _S436 = true;

#line 5740
        }
        else
        {

#line 5740
            if((dot(voxelNormal_0, normal_16)) < -0.5f)
            {

#line 5740
                _S436 = (dot(_S433 - surface_2, normal_16)) < 0.0f;

#line 5740
            }
            else
            {

#line 5740
                _S436 = false;

#line 5740
            }

#line 5740
        }

#line 5740
        uint far_2;

#line 5740
        if(_S436)
        {

#line 5740
            far_2 = far_1 | (1U << cornerIt_2);

#line 5740
        }
        else
        {

#line 5740
            far_2 = far_1;

#line 5740
        }

#line 5740
        far_0 = far_2;

#line 5703
        cornerIt_2 = cornerIt_2 + 1U;

#line 5703
    }

#line 5743
    return far_0;
}


#line 6317
GiSample_0 GiSampleClipWithout_0(GiClipView_0 gi_12, float3 coordinate_6, uint without_0)
{
    uint3 size_5 = gi_12.volumeSize_1.xyz;
    float3 tap_2 = clamp(coordinate_6, (float3)0.5f, float3(size_5) - 0.5f) - 0.5f;
    int3 _S437 = int3(floor(tap_2));
    float3 _S438 = tap_2 - float3(_S437);
    float4  sum_0[int(5)];

#line 6323
    uint volumeIt_0 = 0U;
    for(;;)
    {

#line 6324
        if(volumeIt_0 < 5U)
        {
        }
        else
        {

#line 6324
            break;
        }

#line 6325
        sum_0[volumeIt_0] = (float4)0.0f;

#line 6324
        volumeIt_0 = volumeIt_0 + 1U;

#line 6324
    }

#line 6324
    uint cornerIt_3 = 0U;

#line 6324
    float kept_5 = 0.0f;


    for(;;)
    {

#line 6327
        if(cornerIt_3 < 8U)
        {
        }
        else
        {

#line 6327
            break;
        }
        int3 corner_3 = int3(int(cornerIt_3 & 1U), int((cornerIt_3 >> int(1)) & 1U), int(cornerIt_3 >> int(2)));
        float3 share_6 = lerp(1.0f - _S438, _S438, float3(corner_3));
        int3 at_4 = _S437 + corner_3;
        float weight_2 = share_6.x * share_6.y * share_6.z;

#line 6332
        bool _S439;
        if((without_0 & (1U << cornerIt_3)) != 0U)
        {

#line 6333
            _S439 = true;

#line 6333
        }
        else
        {

#line 6333
            _S439 = weight_2 <= 0.0f;

#line 6333
        }

#line 6333
        bool _S440;

#line 6333
        if(_S439)
        {

#line 6333
            _S440 = true;

#line 6333
        }
        else
        {

#line 6333
            _S440 = !GiInside_0(at_4, size_5);

#line 6333
        }

#line 6333
        if(_S440)
        {

#line 6334
            cornerIt_3 = cornerIt_3 + 1U;

#line 6327
            continue;
        }

#line 6335
        float kept_6 = kept_5 + weight_2;
        int4 _S441 = int4(at_4.x + int(gi_12.volumeImageX_1), at_4.y, at_4.z + int(gi_12.volumeImage_1.w), int(0));

#line 6336
        volumeIt_0 = 0U;
        for(;;)
        {

#line 6337
            if(volumeIt_0 < 5U)
            {
            }
            else
            {

#line 6337
                break;
            }

#line 6338
            sum_0[volumeIt_0] = sum_0[volumeIt_0] + weight_2 * gSetGlobalTextures_gGiVolumes_0[volumeIt_0].Load(_S441);

#line 6337
            volumeIt_0 = volumeIt_0 + 1U;

#line 6337
        }

#line 6337
        kept_5 = kept_6;

#line 6327
        cornerIt_3 = cornerIt_3 + 1U;

#line 6327
    }

#line 6341
    float weight_3 = sum_0[int(4)].w;

#line 6340
    GiSample_0 result_1;

    bool _S442 = weight_3 > 1.00000001168609742e-07f;

#line 6342
    result_1.valid_1 = _S442;

#line 6342
    float scale_2;
    if(_S442)
    {

#line 6343
        scale_2 = 1.0f / weight_3;

#line 6343
    }
    else
    {

#line 6343
        scale_2 = 0.0f;

#line 6343
    }
    result_1.r_6 = sum_0[int(0)] * scale_2;
    result_1.g_1 = sum_0[int(1)] * scale_2;
    result_1.b_2 = sum_0[int(2)] * scale_2;
    result_1.z_0 = sum_0[int(3)] * scale_2;

#line 6353
    float3 _S443 = sum_0[int(4)].xyz * scale_2;

#line 6353
    if(result_1.valid_1)
    {

#line 6353
        kept_5 = weight_3 / kept_5;

#line 6353
    }
    else
    {

#line 6353
        kept_5 = 0.0f;

#line 6353
    }

#line 6353
    result_1.last_4 = float4(_S443, kept_5);
    result_1.inside_0 = true;
    result_1.held_0 = 1.0f;
    return result_1;
}


#line 6406
GiSample_0 GiSampleClip_0(GiClipView_0 gi_13, float3 position_15, float3 normal_17, float3 bias_0, bool sides_0, GiSeen_0 seen_6)
{



    float _S444 = gi_13.volumeOrigin_1.w;
    float3 _S445 = gi_13.volumeOrigin_1.xyz;

#line 6412
    float3 coordinate_7 = (position_15 + bias_0 * _S444 - _S445) / _S444;
    GiSample_0 result_2 = GiSampleClipAt_0(gi_13, coordinate_7);

#line 6413
    GiSample_0 result_3;
    if(sides_0)
    {



        int3 step_3;
        uint far_3 = GiSidesHidden_0(gi_13, coordinate_7, position_15, normal_17, seen_6, step_3);
        bool stepped_0 = any(step_3 != int(0));
        float3 coordinate_8 = coordinate_7 + float3(step_3);

#line 6422
        bool _S446;
        if((result_2.last_4.z) > 0.0f)
        {

#line 6423
            _S446 = true;

#line 6423
        }
        else
        {

#line 6423
            _S446 = stepped_0;

#line 6423
        }

#line 6423
        uint far_4;

#line 6423
        if(_S446)
        {

#line 6423
            far_4 = far_3 | (GiFarSides_0(gi_13, coordinate_8, normal_17, (position_15 - _S445) / _S444 + float3(step_3)));

#line 6423
        }
        else
        {

#line 6423
            far_4 = far_3;

#line 6423
        }

        if(far_4 != 0U)
        {

#line 6425
            _S446 = true;

#line 6425
        }
        else
        {

#line 6425
            _S446 = stepped_0;

#line 6425
        }

#line 6425
        if(_S446)
        {

#line 6425
            result_3 = GiSampleClipWithout_0(gi_13, coordinate_8, far_4);

#line 6425
        }
        else
        {

#line 6425
            result_3 = result_2;

#line 6425
        }

#line 6414
    }
    else
    {

#line 6414
        result_3 = result_2;

#line 6414
    }

#line 6428
    return result_3;
}


#line 788
float GiYoung_0(float marks_0)
{

    return saturate((marks_0 - 65.0f) / 4031.0f);
}


#line 6443
GiSample_0 GiSampleAt_0(float3 position_16, float3 normal_18, float3 bias_1, GiSeen_0 seen_7)
{
    GiSample_0 none_0;
    float4 _S447 = (float4)0.0f;

#line 6446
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

#line 6455
        return none_0;
    }

#line 6455
    uint _S448 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 6463
    GiSample_0 result_4 = none_0;



    bool _S449 = (((seen_7.masks_0[int(0)]) | (seen_7.masks_0[int(1)])) & 536870912U) != 0U;

#line 6467
    uint clipIt_3 = 0U;

#line 6467
    float remaining_0 = 1.0f;

#line 6467
    float unheld_0 = 1.0f;

#line 6467
    float covered_0 = 0.0f;
    for(;;)
    {

#line 6468
        bool _S450;

#line 6468
        if(clipIt_3 < _S448)
        {

#line 6468
            _S450 = remaining_0 > 0.0f;

#line 6468
        }
        else
        {

#line 6468
            _S450 = false;

#line 6468
        }

#line 6468
        if(_S450)
        {
        }
        else
        {

#line 6468
            break;
        }
        GiClipView_0 clip_14 = GiClipViewAt_0(clipIt_3);
        float weight_4 = GiClipWeight_0(clip_14, position_16);
        if(weight_4 <= 0.0f)
        {

#line 6473
            clipIt_3 = clipIt_3 + 1U;

#line 6468
            continue;
        }

#line 6474
        none_0.inside_0 = true;
        float unheld_1 = unheld_0 - unheld_0 * weight_4;

#line 6475
        bool _S451;

#line 6480
        if(_S449)
        {

#line 6480
            _S451 = covered_0 > 0.0f;

#line 6480
        }
        else
        {

#line 6480
            _S451 = false;

#line 6480
        }

#line 6480
        bool _S452;

#line 6480
        if(_S451)
        {

#line 6480
            _S452 = !GiSidesHas_0(seen_7, clip_14);

#line 6480
        }
        else
        {

#line 6480
            _S452 = false;

#line 6480
        }

#line 6480
        if(_S452)
        {

#line 6480
            unheld_0 = unheld_1;
            clipIt_3 = clipIt_3 + 1U;

#line 6468
            continue;
        }

#line 6482
        GiSample_0 sample_1 = GiSampleClip_0(clip_14, position_16, normal_18, bias_1, true, seen_7);
        if(!sample_1.valid_1)
        {

#line 6483
            remaining_0 = remaining_0 - remaining_0 * weight_4;

#line 6483
            unheld_0 = unheld_1;


            clipIt_3 = clipIt_3 + 1U;

#line 6468
            continue;
        }

#line 6488
        float share_7 = remaining_0 * weight_4 * (1.0f - GiYoung_0(sample_1.last_4.z));
        float remaining_1 = remaining_0 - share_7;
        result_4.r_6 = result_4.r_6 + share_7 * sample_1.r_6;
        result_4.g_1 = result_4.g_1 + share_7 * sample_1.g_1;
        result_4.b_2 = result_4.b_2 + share_7 * sample_1.b_2;
        result_4.z_0 = result_4.z_0 + share_7 * sample_1.z_0;
        result_4.last_4 = result_4.last_4 + share_7 * sample_1.last_4;
        float covered_1 = covered_0 + share_7;

#line 6495
        remaining_0 = remaining_1;

#line 6495
        unheld_0 = unheld_1;

#line 6495
        covered_0 = covered_1;

#line 6468
        clipIt_3 = clipIt_3 + 1U;

#line 6468
    }

#line 6498
    float _S453 = 1.0f - unheld_0;

#line 6498
    none_0.held_0 = _S453;
    if(covered_0 <= 0.0f)
    {

#line 6500
        return none_0;
    }

#line 6501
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


#line 6677
float3 GiEvaluate_0(GiSample_0 sample_2, float3 direction_15)
{

    float3 w_0 = direction_15 * direction_15;

#line 6680
    float3 x_2;
    if((direction_15.x) >= 0.0f)
    {

#line 6681
        x_2 = float3(sample_2.r_6.x, sample_2.g_1.x, sample_2.b_2.x);

#line 6681
    }
    else
    {

#line 6681
        x_2 = float3(sample_2.r_6.y, sample_2.g_1.y, sample_2.b_2.y);

#line 6681
    }

#line 6681
    float3 y_1;
    if((direction_15.y) >= 0.0f)
    {

#line 6682
        y_1 = float3(sample_2.r_6.z, sample_2.g_1.z, sample_2.b_2.z);

#line 6682
    }
    else
    {

#line 6682
        y_1 = float3(sample_2.r_6.w, sample_2.g_1.w, sample_2.b_2.w);

#line 6682
    }

#line 6682
    float3 z_1;
    if((direction_15.z) >= 0.0f)
    {

#line 6683
        z_1 = float3(sample_2.z_0.x, sample_2.z_0.z, sample_2.last_4.x);

#line 6683
    }
    else
    {

#line 6683
        z_1 = float3(sample_2.z_0.y, sample_2.z_0.w, sample_2.last_4.y);

#line 6683
    }
    return max(w_0.x * x_2 + w_0.y * y_1 + w_0.z * z_1, (float3)0.0f);
}


#line 18 "src/gfx/shaders/harmonics.h"
void ShBasis_0(float3 d_5, out float  _S454[int(9)])
{


    float _S455 = d_5.y;

#line 22
    float _S456 = 0.48860299587249756f * _S455;
    float _S457 = d_5.z;

#line 23
    float _S458 = 0.48860299587249756f * _S457;
    float _S459 = d_5.x;

#line 24
    float _S460 = 0.48860299587249756f * _S459;
    float _S461 = 1.0925480127334595f * _S459;

#line 25
    float _S462 = _S461 * _S455;
    float _S463 = 1.0925480127334595f * _S455 * _S457;
    float _S464 = 0.31539198756217957f * (3.0f * _S457 * _S457 - 1.0f);
    float _S465 = _S461 * _S457;
    float _S466 = 0.54627400636672974f * (_S459 * _S459 - _S455 * _S455);

#line 29
    _S454[int(0)] = 0.28209498524665833f;

#line 29
    _S454[int(1)] = _S456;

#line 29
    _S454[int(2)] = _S458;

#line 29
    _S454[int(3)] = _S460;

#line 29
    _S454[int(4)] = _S462;

#line 29
    _S454[int(5)] = _S463;

#line 29
    _S454[int(6)] = _S464;

#line 29
    _S454[int(7)] = _S465;

#line 29
    _S454[int(8)] = _S466;

#line 29
    return;
}


#line 29
bool FogIrradianceAt_0(uint _S467, int _S468, float _S469, out uint _S470, out float _S471)
{

#line 29
    StructuredBuffer<AerialPerspectiveData_0 > _S472 = gSetModelInstances_gAerialPerspectiveData_0[_S467];

#line 29 "src/gfx/shaders/ibl.slang"
    _S470 = 0U;
    _S471 = 0.0f;

#line 30
    bool _S473;
    if((_S472[_S468].enabled_2) == 0U)
    {

#line 31
        _S473 = true;

#line 31
    }
    else
    {

#line 31
        _S473 = (_S472[_S468].fog_0.x) <= 0.0f;

#line 31
    }

#line 31
    if(_S473)
    {

#line 31
        _S473 = true;

#line 31
    }
    else
    {

#line 31
        _S473 = (_S472[_S468].fogIrradiance_0) == 0U;

#line 31
    }

#line 31
    if(_S473)
    {

#line 32
        return false;
    }

#line 32
    float _S474 = FogDepthToSky_1(_S467, _S468, AerialPerspectiveAltitude_0(_S467, _S468, _S472[_S468].groundHeight_0), 1.0f);

    if(!(_S474 > 0.0f))
    {

#line 35
        return false;
    }
    float at_5 = (1.0f - saturate(FogDepthToSky_1(_S467, _S468, AerialPerspectiveAltitude_0(_S467, _S468, _S469), 1.0f) / _S474)) * 7.0f;
    uint _S475 = min(uint(at_5), 6U);

#line 38
    _S470 = _S475;
    _S471 = saturate(at_5 - float(_S475));
    return true;
}


#line 40
float3 EnvironmentIrradiance_0(int _S476, float3 _S477, float _S478)
{

#line 40
    float  _S479[int(9)];

#line 40
    ShBasis_0(EnvironmentDirection_0(_S477), _S479);

#line 40
    float  _S480[int(9)] = _S479;

#line 54
    uint _S481 = gPushConstants_0.frameIndex_0;

#line 54
    StructuredBuffer<AerialPerspectiveData_0 > _S482 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0];

#line 54
    bool _S483;
    if(!Skipped_0(2048U))
    {

#line 55
        _S483 = (_S482[int(0)].cloudEnvironment_0.x) > 0.0f;

#line 55
    }
    else
    {

#line 55
        _S483 = false;

#line 55
    }
    uint level_7;
    float along_1;

#line 57
    bool _S484 = FogIrradianceAt_0(_S481, int(0), _S478, level_7, along_1);

#line 63
    float3 coefficient_2 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[0U].xyz;

#line 63
    float3 coefficient_3;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_2 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_2;

#line 64
    }

#line 64
    float3 next_3;

    if(_S484)
    {
        float3 below_0 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(0), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_0, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 _S485 = coefficient_3 * _S480[0U];

#line 63
    float3 coefficient_4 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[1U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_4 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_4;

#line 64
    }

    if(_S484)
    {
        float3 below_1 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(1), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_1, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_5 = _S485 + coefficient_3 * _S480[1U];

#line 63
    float3 coefficient_5 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[2U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_5 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_5;

#line 64
    }

    if(_S484)
    {
        float3 below_2 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(2), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_2, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_6 = result_5 + coefficient_3 * _S480[2U];

#line 63
    float3 coefficient_6 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[3U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_6 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_6;

#line 64
    }

    if(_S484)
    {
        float3 below_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(3), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_3, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_7 = result_6 + coefficient_3 * _S480[3U];

#line 63
    float3 coefficient_7 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[4U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_7 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_7;

#line 64
    }

    if(_S484)
    {
        float3 below_4 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(4), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_4, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_8 = result_7 + coefficient_3 * _S480[4U];

#line 63
    float3 coefficient_8 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[5U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_8 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_8;

#line 64
    }

    if(_S484)
    {
        float3 below_5 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(5), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_5, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_9 = result_8 + coefficient_3 * _S480[5U];

#line 63
    float3 coefficient_9 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[6U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_9 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_9;

#line 64
    }

    if(_S484)
    {
        float3 below_6 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(6), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_6, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_10 = result_9 + coefficient_3 * _S480[6U];

#line 63
    float3 coefficient_10 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[7U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_10 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_10;

#line 64
    }

    if(_S484)
    {
        float3 below_7 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(7), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_7, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_11 = result_10 + coefficient_3 * _S480[7U];

#line 63
    float3 coefficient_11 = gSetModelInstances_gEnvironment_0[_S476].irradiance_0[8U].xyz;
    if(_S483)
    {

#line 64
        coefficient_3 = coefficient_11 + gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(0), int(0))).xyz;

#line 64
    }
    else
    {

#line 64
        coefficient_3 = coefficient_11;

#line 64
    }

    if(_S484)
    {
        float3 below_8 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(1U + level_7), int(0))).xyz;
        if((level_7 + 2U) < 8U)
        {

#line 69
            next_3 = gSetGlobalTextures_gTextures_0[125U].Load(int3(int(8), int(2U + level_7), int(0))).xyz;

#line 69
        }
        else
        {

#line 69
            next_3 = (float3)0.0f;

#line 69
        }

#line 69
        coefficient_3 = coefficient_3 + lerp(below_8, next_3, (float3)along_1);

#line 66
    }

#line 72
    float3 result_12 = result_11 + coefficient_3 * _S480[8U];

    return max(result_12, (float3)0.0f) * gPushConstants_0.environmentIntensity_0;
}


#line 440 "src/gfx/shaders/ginear.slang"
float4 GiNearTrace_0(GiData_0 gi_14, float3 position_17, float3 normal_19, float3 direction_16, float bias_2, float voxel_15, bool gather_0, GiScreen_0 screen_4, out bool far_5, out float4 sample_3, out float3 sampleNormal_0)
{
    float reach_2;

    if(gather_0)
    {

#line 444
        reach_2 = 60000.0f;

#line 444
    }
    else
    {

#line 444
        reach_2 = gi_14.nearReach_0 * voxel_15;

#line 444
    }
    float3 origin_9 = position_17 + normal_19 * bias_2;
    BvhHit_0 hit_10 = GiTraceTriangles_0(gi_14, origin_9, direction_16, reach_2, false, true, false);

#line 446
    bool gap_0;
    if(gather_0)
    {

#line 447
        gap_0 = GiNearFarApart_0(gi_14);

#line 447
    }
    else
    {

#line 447
        gap_0 = false;

#line 447
    }

#line 447
    if(gap_0)
    {

#line 447
        if(!BvhHitSomething_0(hit_10))
        {

#line 447
            gap_0 = true;

#line 447
        }
        else
        {

#line 447
            gap_0 = (hit_10.t_0) >= (gi_14.nearReach_0 * voxel_15);

#line 447
        }

#line 447
    }
    else
    {

#line 447
        gap_0 = false;

#line 447
    }

#line 447
    far_5 = gap_0;
    bool _S486 = BvhHitSomething_0(hit_10);

#line 448
    float4 _S487;

#line 448
    if(_S486)
    {

#line 448
        _S487 = float4(origin_9 + direction_16 * hit_10.t_0, 1.0f);

#line 448
    }
    else
    {

#line 448
        _S487 = float4(direction_16, 0.0f);

#line 448
    }

#line 448
    sample_3 = _S487;

#line 448
    float3 point_5;
    if(_S486)
    {

#line 449
        if((dot(hit_10.normal_2, direction_16)) < 0.0f)
        {

#line 449
            point_5 = hit_10.normal_2;

#line 449
        }
        else
        {

#line 449
            point_5 = - hit_10.normal_2;

#line 449
        }

#line 449
    }
    else
    {

#line 449
        point_5 = (float3)0.0f;

#line 449
    }

#line 449
    sampleNormal_0 = point_5;
    if(_S486)
    {

        if(gather_0)
        {

#line 453
            gap_0 = true;

#line 453
        }
        else
        {

#line 453
            gap_0 = (hit_10.t_0) >= (gi_14.nearContact_0 * voxel_15);

#line 453
        }

#line 453
        float clear_0;

#line 453
        if(gap_0)
        {

#line 453
            clear_0 = 1.0f;

#line 453
        }
        else
        {

#line 453
            clear_0 = 0.0f;

#line 453
        }


        if(!hit_10.frontFace_0)
        {

#line 456
            gap_0 = ((hit_10.flags_3) & 1U) == 0U;

#line 456
        }
        else
        {

#line 456
            gap_0 = false;

#line 456
        }

#line 456
        if(gap_0)
        {

#line 457
            if(gather_0)
            {

#line 457
                reach_2 = 0.0f;

#line 457
            }
            else
            {

#line 457
                reach_2 = clear_0;

#line 457
            }

#line 457
            return float4(0.0f, 0.0f, 0.0f, reach_2);
        }

#line 458
        if((gi_14.nearShow_0) == 4U)
        {

#line 459
            return float4(0.0f, 0.0f, 0.0f, clear_0);
        }

#line 471
        float3 point_6 = origin_9 + direction_16 * hit_10.t_0;
        float _S488 = 1.5f * voxel_15;

#line 472
        float _S489 = max(_S488 - dot(point_6 - position_17, normal_19), 0.0f);

#line 472
        bool close_0;

#line 480
        if(_S489 > 0.0f)
        {
            float3 along_2 = normal_19 - hit_10.normal_2 * dot(normal_19, hit_10.normal_2);
            float alongLength_0 = length(along_2);
            bool _S490 = alongLength_0 > 0.0010000000474974513f;

#line 484
            float move_0;

#line 484
            if(_S490)
            {

#line 484
                move_0 = _S489 / alongLength_0;

#line 484
            }
            else
            {

#line 484
                move_0 = 3.0f * voxel_15 + 1.0f;

#line 484
            }
            float _S491 = 3.0f * voxel_15;

#line 485
            if(move_0 > _S491)
            {
                if((dot(hit_10.normal_2, normal_19)) < 0.0f)
                {
                    if(!gather_0)
                    {

#line 490
                        return float4(0.0f, 0.0f, 0.0f, clear_0);
                    }

#line 490
                    gap_0 = true;

#line 487
                }
                else
                {

#line 487
                    gap_0 = false;

#line 487
                }

#line 487
                move_0 = _S491;

#line 485
            }
            else
            {

#line 485
                gap_0 = false;

#line 485
            }

#line 495
            if(_S490)
            {

#line 495
                close_0 = !gap_0;

#line 495
            }
            else
            {

#line 495
                close_0 = false;

#line 495
            }

#line 495
            if(close_0)
            {

#line 495
                point_5 = point_6 + along_2 * (move_0 / alongLength_0);

#line 495
            }
            else
            {

#line 495
                point_5 = point_6;

#line 495
            }

#line 480
        }
        else
        {

#line 480
            gap_0 = false;

#line 480
            point_5 = point_6;

#line 480
        }

#line 506
        uint seed_0 = ((asuint(direction_16.x) * 2654435761U) ^ (asuint(direction_16.y) * 2246822507U)) ^ (asuint(direction_16.z) * 3266489909U);

        uint seed_1 = (seed_0 ^ (seed_0 >> int(15))) * 739982445U;
        uint seed_2 = seed_1 ^ (seed_1 >> int(12));
        float3 emission_5;

#line 520
        if(gather_0)
        {

#line 520
            close_0 = (hit_10.t_0) < _S488;

#line 520
        }
        else
        {

#line 520
            close_0 = false;

#line 520
        }
        float _S492 = float(seed_2 & 16777215U);

#line 521
        float _S493 = _S492 / 1.6777216e+07f;

#line 521
        bool _S494;

#line 521
        if(gap_0)
        {

#line 521
            _S494 = true;

#line 521
        }
        else
        {

#line 521
            _S494 = close_0;

#line 521
        }

#line 521
        float3 lit_2 = GiHitLitAt_1(gi_14, point_5, point_6, hit_10, origin_9, _S493, emission_5, false, true, !_S494);


        if(gap_0)
        {

#line 524
            gap_0 = true;

#line 524
        }
        else
        {

#line 524
            gap_0 = close_0;

#line 524
        }

#line 524
        if(gap_0)
        {

#line 524
            gap_0 = GiHitKnown_0(lit_2);

#line 524
        }
        else
        {

#line 524
            gap_0 = false;

#line 524
        }

#line 524
        if(gap_0)
        {

#line 524
            gap_0 = gather_0;

#line 524
        }
        else
        {

#line 524
            gap_0 = false;

#line 524
        }

#line 524
        float3 lit_3;

#line 524
        if(gap_0)
        {


            float3 _S495 = GiHitAlbedo_0(hit_10);

#line 526
            float3 fromScreen_0;
            bool shown_1;
            bool _S496 = GiScreenHit_0(screen_4, hit_10, point_6, _S495, emission_5, fromScreen_0, shown_1);

#line 528
            if(_S496)
            {

#line 529
                if(shown_1)
                {

#line 529
                    point_5 = fromScreen_0 + emission_5;

#line 529
                }
                else
                {

#line 529
                    point_5 = lit_2 + fromScreen_0;

#line 529
                }

#line 529
                lit_3 = point_5;

#line 528
            }
            else
            {

#line 528
                lit_3 = lit_2;

#line 528
            }

#line 524
        }
        else
        {

#line 524
            lit_3 = lit_2;

#line 524
        }

#line 550
        bool _S497 = !GiHitKnown_0(lit_3);

#line 550
        if(_S497)
        {

#line 550
            gap_0 = gather_0;

#line 550
        }
        else
        {

#line 550
            gap_0 = false;

#line 550
        }

#line 550
        if(gap_0)
        {

            float3 albedo_4 = GiHitAlbedo_0(hit_10);


            float3 _S498 = GiHitEmission_0(hit_10);

#line 554
            float3 fromScreen_1;
            bool shown_2;
            bool bounced_0 = GiScreenHit_0(screen_4, hit_10, point_6, albedo_4, _S498, fromScreen_1, shown_2);
            if(shown_2)
            {

#line 558
                return float4(fromScreen_1, 1.0f);
            }

#line 559
            float3 irradiance_1 = GiHitIrradiance_0(gi_14, point_6, hit_10.normal_2, _S492 / 1.6777216e+07f, max(dot(origin_9 - point_6, hit_10.normal_2), 0.0f));
            float3 _S499 = albedo_4 * irradiance_1 / 3.1415927410125732f;

#line 560
            if(bounced_0)
            {

#line 560
                point_5 = fromScreen_1;

#line 560
            }
            else
            {

#line 560
                point_5 = (float3)0.0f;

#line 560
            }

#line 560
            return float4(_S499 + point_5, 1.0f);
        }
        if(_S497)
        {

#line 563
            if(gather_0)
            {

#line 563
                _S487 = float4(0.0f, 0.0f, 0.0f, 0.0f);

#line 563
            }
            else
            {

#line 563
                _S487 = float4(0.0f, 0.0f, 0.0f, -1.0f);

#line 563
            }

#line 563
            return _S487;
        }

#line 564
        return float4(max(lit_3 - emission_5, (float3)0.0f), clear_0);
    }
    if((gi_14.nearShow_0) == 3U)
    {

#line 567
        return float4(0.0f, 0.0f, 0.0f, 1.0f);
    }

#line 568
    if(hit_10.capped_0)
    {

#line 569
        return float4(0.0f, 0.0f, 0.0f, 0.0f);
    }

#line 570
    if(gather_0)
    {

#line 571
        return float4(EnvironmentRadianceSeenAt_0(int(0), direction_16, origin_9), 1.0f);
    }

    GiSample_0 end_0 = GiSampleAt_0(origin_9 + direction_16 * reach_2, direction_16, (float3)0.0f, GiSeenNone_0());
    if(end_0.valid_1)
    {

#line 576
        return float4(GiEvaluate_0(end_0, direction_16), 1.0f);
    }

#line 577
    if(end_0.inside_0)
    {

#line 578
        return float4(0.0f, 0.0f, 0.0f, -1.0f);
    }

#line 579
    return float4(EnvironmentIrradiance_0(int(0), direction_16, origin_9.y + direction_16.y * reach_2), 1.0f);
}


#line 82 "src/gfx/shaders/bvh.slang"
bool BvhOpaque_Accept_0(uint flags_5, uint firstIndex_2, float2 barycentrics_2)
{
    return true;
}


#line 206 "src/gfx/shaders/bvhtrace.slang"
BvhHit_0 BvhTraceInstances_2(float3 origin_10, float3 direction_17, float tmax_5, bool anyHit_4, uint mask_3, out uint instance_4)
{
    instance_4 = 4294967295U;

#line 214
    RayDesc ray_1;
    ray_1.Origin = origin_10;
    ray_1.TMin = 0.0f;
    ray_1.Direction = direction_17;
    ray_1.TMax = tmax_5;
    RayQuery<512U > query_1;
    uint _S500 = gPushConstants_0.frameIndex_0;

#line 220
    uint _S501;

#line 220
    if(anyHit_4)
    {

#line 220
        _S501 = 4U;

#line 220
    }
    else
    {

#line 220
        _S501 = 0U;

#line 220
    }

#line 220
    query_1.TraceRayInline(gSetModelInstances_gBvhScene_0[_S500], _S501, mask_3, ray_1);

#line 225
    for(;;)
    {

#line 225
        bool _S502 = query_1.Proceed();

#line 225
        if(_S502)
        {
        }
        else
        {

#line 225
            break;
        }

#line 231
        uint _S503 = query_1.CandidateInstanceID();

#line 231
        uint _S504 = query_1.CandidateGeometryIndex();

#line 231
        uint4 geometry_4 = BvhRayQueryGeometry_0(_S503, _S504);
        uint _S505 = geometry_4.x;

#line 232
        uint _S506 = geometry_4.y;

#line 232
        uint _S507 = query_1.CandidatePrimitiveIndex();

#line 232
        uint _S508 = _S506 + _S507 * 3U;

#line 232
        float2 _S509 = query_1.CandidateTriangleBarycentrics();

#line 232
        if(BvhOpaque_Accept_0(_S505, _S508, _S509))
        {

#line 233
            query_1.CommitNonOpaqueTriangleHit();

#line 232
        }

#line 225
    }

#line 238
    uint _S510 = query_1.CommittedStatus();

#line 238
    if(_S510 != 1U)
    {

#line 239
        return BvhNothing_0(tmax_5);
    }

#line 240
    uint _S511 = query_1.CommittedInstanceIndex();

#line 240
    instance_4 = _S511;
    uint _S512 = query_1.CommittedInstanceID();

#line 241
    uint _S513 = query_1.CommittedGeometryIndex();

#line 241
    uint4 geometry_5 = BvhRayQueryGeometry_0(_S512, _S513);
    uint primitive_3 = query_1.CommittedPrimitiveIndex();

    uint _S514 = query_1.CommittedInstanceIndex();

#line 243
    float3  corners_2[int(3)];
    BvhRayQueryCorners_0(_S514, geometry_5, primitive_3, corners_2);
    BvhHit_0 hit_11 = BvhNothing_0(tmax_5);
    float _S515 = query_1.CommittedRayT();

#line 246
    hit_11.t_0 = _S515;
    float2 _S516 = query_1.CommittedTriangleBarycentrics();

#line 247
    hit_11.barycentrics_0 = _S516;
    hit_11.primitive_0 = primitive_3;
    hit_11.flags_3 = geometry_5.x;
    hit_11.firstIndex_0 = geometry_5.y + primitive_3 * 3U;
    bool _S517 = BvhRayQueryMoving_0(_S511);

#line 251
    hit_11.moves_0 = _S517;
    if(!_S517)
    {

#line 253
        hit_11.modelInstance_0 = geometry_5.z;

#line 252
    }

    hit_11.normalInstance_0 = geometry_5.w;
    float3 normal_20 = normalize(cross(corners_2[int(1)] - corners_2[int(0)], corners_2[int(2)] - corners_2[int(0)]));
    bool _S518 = (dot(normal_20, direction_17)) < 0.0f;

#line 256
    hit_11.frontFace_0 = _S518;

#line 256
    float3 _S519;
    if(_S518)
    {

#line 257
        _S519 = normal_20;

#line 257
    }
    else
    {

#line 257
        _S519 = - normal_20;

#line 257
    }

#line 257
    hit_11.normal_2 = _S519;
    return hit_11;
}


#line 900 "src/gfx/shaders/ocean.h"
static const float3  kOceanWaterSky_0[int(33)] = { float3(1.3330719470977783f, 4.8329548835754395f, 1.9439959526062012f), float3(1.2849639654159546f, 4.3966422080993652f, 1.8729480504989624f), float3(1.2414239645004272f, 4.0156621932983398f, 1.8045120239257812f), float3(1.2019809484481812f, 3.6814630031585693f, 1.7384079694747925f), float3(1.1662319898605347f, 3.3870730400085449f, 1.674394965171814f), float3(1.133823037147522f, 3.1267640590667725f, 1.6122620105743408f), float3(1.1044429540634155f, 2.8957939147949219f, 1.5518280267715454f), float3(1.0778219699859619f, 2.6902139186859131f, 1.4929330348968506f), float3(1.0537179708480835f, 2.5067129135131836f, 1.4354389905929565f), float3(1.0319199562072754f, 2.3424980640411377f, 1.3792200088500977f), float3(1.0122369527816772f, 2.195202112197876f, 1.3241690397262573f), float3(0.99450081586837769f, 2.0628080368041992f, 1.2701879739761353f), float3(0.97855997085571289f, 1.9435880184173584f, 1.2171909809112549f), float3(0.96427851915359497f, 1.8360559940338135f, 1.1650999784469604f), float3(0.95153367519378662f, 1.7389290332794189f, 1.1138459444046021f), float3(0.94021499156951904f, 1.6510930061340332f, 1.0633670091629028f), float3(0.93022221326828003f, 1.5715800523757935f, 1.013604998588562f), float3(0.92146408557891846f, 1.4995419979095459f, 0.96451109647750854f), float3(0.91385787725448608f, 1.434237003326416f, 0.91603738069534302f), float3(0.90732812881469727f, 1.3750120401382446f, 0.86814230680465698f), float3(0.901805579662323f, 1.3212900161743164f, 0.82078737020492554f), float3(0.89722722768783569f, 1.2725609540939331f, 0.77393770217895508f), float3(0.89353471994400024f, 1.2283740043640137f, 0.72756117582321167f), float3(0.890674889087677f, 1.188325047492981f, 0.68162840604782104f), float3(0.88859850168228149f, 1.1520539522171021f, 0.6361122727394104f), float3(0.8872603178024292f, 1.1192409992218018f, 0.59098809957504272f), float3(0.88661819696426392f, 1.0895969867706299f, 0.54623281955718994f), float3(0.88663357496261597f, 1.0628639459609985f, 0.50182527303695679f), float3(0.88727051019668579f, 1.0388079881668091f, 0.45774608850479126f), float3(0.88849562406539917f, 1.0172200202941895f, 0.41397708654403687f), float3(0.89027780294418335f, 0.99790799617767334f, 0.370501309633255f), float3(0.89258819818496704f, 0.9807010293006897f, 0.3273032009601593f), float3(0.89539998769760132f, 0.9654424786567688f, 0.28436830639839172f) };

#line 1205 "src/gfx/shaders/gi.slang"
struct GiRayHit_0
{
    float4 radiance_9;
    float distance_6;
    bool backface_2;
    bool unknown_0;
};


#line 1420
bool GiTraceBvh_0(GiData_0 walk_2, float3 origin_11, float3 direction_18, float far_6, float emissionReach_1, out GiRayHit_0 result_13, bool count_3, float lit_4)
{
    result_13.radiance_9 = float4(0.0f, 0.0f, 0.0f, 1.0f);
    result_13.distance_6 = far_6;
    result_13.backface_2 = false;
    result_13.unknown_0 = false;
    if(!GiTracesBvh_0(walk_2))
    {

#line 1427
        return false;
    }

#line 1428
    BvhHit_0 hit_12 = GiTraceTriangles_0(walk_2, origin_11, direction_18, far_6, false, true, count_3);
    if(!BvhHitSomething_0(hit_12))
    {

#line 1430
        return true;
    }

#line 1431
    result_13.distance_6 = hit_12.t_0;

#line 1442
    float3 hitAt_0 = origin_11 + direction_18 * hit_12.t_0;

#line 1432
    float3 emission_6;

#line 1443
    float3 radiance_10 = GiHitLitAt_0(walk_2, hitAt_0, hitAt_0, hit_12, origin_11, max(lit_4, 0.0f), emission_6, true, lit_4 >= 0.0f, true);
    result_13.unknown_0 = !GiHitKnown_0(radiance_10);
    float3 _S520 = (float3)0.0f;

#line 1445
    float3 _S521 = max(radiance_10, _S520);

#line 1445
    float3 radiance_11;
    if((hit_12.t_0) < emissionReach_1)
    {

#line 1446
        radiance_11 = max(_S521 - emission_6 * (1.0f - hit_12.t_0 * hit_12.t_0 / (emissionReach_1 * emissionReach_1)), _S520);

#line 1446
    }
    else
    {

#line 1446
        radiance_11 = _S521;

#line 1446
    }

    result_13.radiance_9 = float4(radiance_11, 0.0f);

#line 1448
    bool _S522;
    if(!hit_12.frontFace_0)
    {

#line 1449
        _S522 = ((hit_12.flags_3) & 1U) == 0U;

#line 1449
    }
    else
    {

#line 1449
        _S522 = false;

#line 1449
    }

#line 1449
    result_13.backface_2 = _S522;
    return true;
}


#line 582 "src/gfx/shaders/ginear.slang"
float4 GiNearTrace_1(GiData_0 gi_15, float3 position_18, float3 normal_21, float3 direction_19, float bias_3, float voxel_16, bool gather_1, GiScreen_0 screen_5)
{

    bool far_7;
    float4 sample_4;
    float3 sampleNormal_1;
    float4 _S523 = GiNearTrace_0(gi_15, position_18, normal_21, direction_19, bias_3, voxel_16, gather_1, screen_5, far_7, sample_4, sampleNormal_1);

#line 588
    return _S523;
}


#line 144 "src/gfx/shaders/bvhtrace.slang"
BvhHit_0 BvhTraceInstances_3(float3 origin_12, float3 direction_20, float tmax_6, bool anyHit_5, uint mask_4)
{
    uint instance_5;

#line 146
    BvhHit_0 _S524 = BvhTraceInstances_2(origin_12, direction_20, tmax_6, anyHit_5, mask_4, instance_5);
    return _S524;
}


#line 208 "src/gfx/shaders/brdf.slang"
static const float  kSheenAlbedo_0[int(144)] = { 1.0f, 0.62300002574920654f, 0.14679999649524689f, 0.024100000038743019f, 0.0024000001139938831f, 9.9999997473787516e-05f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.81999999284744263f, 0.28769999742507935f, 0.080399997532367706f, 0.016499999910593033f, 0.0024000001139938831f, 0.00019999999494757503f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 1.0f, 0.64230000972747803f, 0.35490000247955322f, 0.17880000174045563f, 0.083300001919269562f, 0.035500001162290573f, 0.013500000350177288f, 0.00419999985024333f, 0.0010000000474974513f, 9.9999997473787516e-05f, 0.0f, 1.0f, 0.97850000858306885f, 0.67750000953674316f, 0.45080000162124634f, 0.28819999098777771f, 0.17900000512599945f, 0.10700000077486038f, 0.060699999332427979f, 0.031700000166893005f, 0.014399999752640724f, 0.0049000000581145287f, 0.000699999975040555f, 0.98009997606277466f, 0.83160001039505005f, 0.61779999732971191f, 0.44940000772476196f, 0.32179999351501465f, 0.22740000486373901f, 0.15729999542236328f, 0.10610000044107437f, 0.068199999630451202f, 0.040399998426437378f, 0.020500000566244125f, 0.0070000002160668373f, 0.78039997816085815f, 0.69279998540878296f, 0.53609997034072876f, 0.41150000691413879f, 0.31529998779296875f, 0.24009999632835388f, 0.18039999902248383f, 0.1339000016450882f, 0.0966000035405159f, 0.066100001335144043f, 0.041200000792741776f, 0.0210999995470047f, 0.62959998846054077f, 0.57330000400543213f, 0.45500001311302185f, 0.36250001192092896f, 0.2906000018119812f, 0.23240000009536743f, 0.18440000712871552f, 0.14560000598430634f, 0.11309999972581863f, 0.085000000894069672f, 0.060100000351667404f, 0.038100000470876694f, 0.51569998264312744f, 0.4747999906539917f, 0.38330000638961792f, 0.31400001049041748f, 0.25979998707771301f, 0.21500000357627869f, 0.17720000445842743f, 0.14630000293254852f, 0.11990000307559967f, 0.096100002527236938f, 0.074100002646446228f, 0.053399998694658279f, 0.4309999942779541f, 0.39710000157356262f, 0.32440000772476196f, 0.27140000462532043f, 0.22980000078678131f, 0.19490000605583191f, 0.16519999504089355f, 0.14100000262260437f, 0.12020000070333481f, 0.10119999945163727f, 0.083099998533725739f, 0.065200001001358032f, 0.37040001153945923f, 0.33959999680519104f, 0.28009998798370361f, 0.23790000379085541f, 0.20489999651908875f, 0.17710000276565552f, 0.15320000052452087f, 0.13410000503063202f, 0.11779999732971191f, 0.10300000011920929f, 0.088600002229213715f, 0.074100002646446228f, 0.33059999346733093f, 0.30189999938011169f, 0.25099998712539673f, 0.21559999883174896f, 0.18799999356269836f, 0.1648000031709671f, 0.14480000734329224f, 0.12909999489784241f, 0.1160999983549118f, 0.10440000146627426f, 0.093099996447563171f, 0.081699997186660767f, 0.31040000915527344f, 0.2840999960899353f, 0.23810000717639923f, 0.20640000700950623f, 0.18170000612735748f, 0.16089999675750732f, 0.14309999346733093f, 0.12939999997615814f, 0.11829999834299088f, 0.10859999805688858f, 0.099399998784065247f, 0.090199999511241913f };

#line 11 "src/gfx/shaders/shadows.slang"
static uint2 gFragmentPixel_0;



static bool gFragmentShadowMask_0;


#line 16
static bool gFragmentGiNear_0;


#line 6191 "src/gfx/shaders/gi.slang"
static bool gFragmentGiSides_0 = false;


#line 17 "src/gfx/shaders/shadows.slang"
static bool gFragmentEmitters_0;


#line 70 "src/gfx/shaders/texturing.slang"
float4 FirstTexCoordDerivatives_0(float2 uv_2)
{



    return float4(ddx(uv_2), ddy(uv_2));
}


#line 395 "src/gfx/shaders/ocean.h"
float OceanFoamDrawn_0(float windSpeed_0)
{
    return saturate((windSpeed_0 - 12.0f) / 16.0f);
}


#line 184 "src/world/shaders/waves.h"
uint3 OceanPcg3d_0(uint3 v_5)
{
    uint3 _S525 = v_5 * 1664525U + 1013904223U;

#line 184
    uint3 _S526 = _S525;


    _S526[int(0)] = _S526[int(0)] + _S525.y * _S525.z;
    _S526[int(1)] = _S526[int(1)] + _S526.z * _S526.x;
    _S526[int(2)] = _S526[int(2)] + _S526.x * _S526.y;
    uint3 _S527 = _S526 ^ (_S526 >> 16U);

#line 190
    _S526 = _S527;
    _S526[int(0)] = _S526[int(0)] + _S527.y * _S527.z;
    _S526[int(1)] = _S526[int(1)] + _S526.z * _S526.x;
    _S526[int(2)] = _S526[int(2)] + _S526.x * _S526.y;
    return _S526;
}


#line 224
float OceanPhase_0(float omega_0, uint timeSteps_1, float timeRest_1)
{
    uint n_2 = uint(omega_0 * 10430.3779296875f + 0.5f);

    return frac(float((n_2 * timeSteps_1) & 1048575U) * 9.5367431640625e-07f + float(n_2) * timeRest_1);
}


#line 201 "src/gfx/shaders/ocean.h"
float2 OceanFoamNoise_0(float2 at_6, uint seed_3, float swirl_0, uint timeSteps_2, float timeRest_2)
{
    float2 cell_1 = floor(at_6);
    float2 local_0 = at_6 - cell_1;
    int2 _S528 = int2(cell_1);
    float2 blend_1 = local_0 * local_0 * local_0 * (local_0 * (local_0 * 6.0f - 15.0f) + 10.0f);
    float2  values_0[int(4)];

#line 212
    uint3 hash_3 = OceanPcg3d_0(uint3(asuint(_S528), seed_3));
    float2 angles_0 = float2((hash_3.xy) >> 8U) * 3.74507038714000373e-07f;
    bool _S529 = swirl_0 > 0.0f;

#line 214
    float _S530;

#line 214
    float2 angles_1;

#line 214
    if(_S529)
    {
        float rate_0 = swirl_0 * (float((hash_3.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_0 < 0.0f)
        {

#line 217
            _S530 = -2.0f;

#line 217
        }
        else
        {

#line 217
            _S530 = 2.0f;

#line 217
        }

#line 217
        angles_1 = angles_0 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_0), timeSteps_2, timeRest_2);

#line 214
    }
    else
    {

#line 214
        angles_1 = angles_0;

#line 214
    }

#line 220
    float _S531 = angles_1.x;

#line 220
    float _S532 = angles_1.y;

#line 220
    values_0[0U] = float2(dot(float2(cos(_S531), sin(_S531)), local_0), dot(float2(cos(_S532), sin(_S532)), local_0));

#line 211
    int2 offset_3 = int2(int(1), int(0));
    uint3 hash_4 = OceanPcg3d_0(uint3(asuint(_S528 + offset_3), seed_3));
    float2 angles_2 = float2((hash_4.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S529)
    {
        float rate_1 = swirl_0 * (float((hash_4.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_1 < 0.0f)
        {

#line 217
            _S530 = -2.0f;

#line 217
        }
        else
        {

#line 217
            _S530 = 2.0f;

#line 217
        }

#line 217
        angles_1 = angles_2 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_1), timeSteps_2, timeRest_2);

#line 214
    }
    else
    {

#line 214
        angles_1 = angles_2;

#line 214
    }

#line 219
    float2 toward_0 = local_0 - float2(offset_3);
    float _S533 = angles_1.x;

#line 220
    float _S534 = angles_1.y;

#line 220
    values_0[1U] = float2(dot(float2(cos(_S533), sin(_S533)), toward_0), dot(float2(cos(_S534), sin(_S534)), toward_0));

#line 211
    int2 offset_4 = int2(int(0), int(1));
    uint3 hash_5 = OceanPcg3d_0(uint3(asuint(_S528 + offset_4), seed_3));
    float2 angles_3 = float2((hash_5.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S529)
    {
        float rate_2 = swirl_0 * (float((hash_5.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_2 < 0.0f)
        {

#line 217
            _S530 = -2.0f;

#line 217
        }
        else
        {

#line 217
            _S530 = 2.0f;

#line 217
        }

#line 217
        angles_1 = angles_3 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_2), timeSteps_2, timeRest_2);

#line 214
    }
    else
    {

#line 214
        angles_1 = angles_3;

#line 214
    }

#line 219
    float2 toward_1 = local_0 - float2(offset_4);
    float _S535 = angles_1.x;

#line 220
    float _S536 = angles_1.y;

#line 220
    values_0[2U] = float2(dot(float2(cos(_S535), sin(_S535)), toward_1), dot(float2(cos(_S536), sin(_S536)), toward_1));

#line 211
    int2 offset_5 = int2(int(1), int(1));
    uint3 hash_6 = OceanPcg3d_0(uint3(asuint(_S528 + offset_5), seed_3));
    float2 angles_4 = float2((hash_6.xy) >> 8U) * 3.74507038714000373e-07f;
    if(_S529)
    {
        float rate_3 = swirl_0 * (float((hash_6.z) >> 8U) * 1.1920928955078125e-07f - 1.0f);
        if(rate_3 < 0.0f)
        {

#line 217
            _S530 = -2.0f;

#line 217
        }
        else
        {

#line 217
            _S530 = 2.0f;

#line 217
        }

#line 217
        angles_1 = angles_4 + _S530 * 3.1415927410125732f * OceanPhase_0(abs(rate_3), timeSteps_2, timeRest_2);

#line 214
    }
    else
    {

#line 214
        angles_1 = angles_4;

#line 214
    }

#line 219
    float2 toward_2 = local_0 - float2(offset_5);
    float _S537 = angles_1.x;

#line 220
    float _S538 = angles_1.y;

#line 220
    values_0[3U] = float2(dot(float2(cos(_S537), sin(_S537)), toward_2), dot(float2(cos(_S538), sin(_S538)), toward_2));

    float2 _S539 = (float2)blend_1.x;

#line 222
    return lerp(lerp(values_0[int(0)], values_0[int(1)], _S539), lerp(values_0[int(2)], values_0[int(3)], _S539), (float2)blend_1.y);
}


#line 224
float2 OceanFoamNoise_1(float2 at_7, uint seed_4)
{
    return OceanFoamNoise_0(at_7, seed_4, 0.0f, 0U, 0.0f);
}


#line 233
float2 OceanFoamRagged_0(float2 place_1)
{

    float _S540 = place_1.x;

#line 236
    float _S541 = place_1.y;

#line 236
    return place_1 + 0.40000000596046448f * (OceanFoamNoise_1(place_1, 24U) + OceanFoamNoise_1(3.0f * float2(0.80000001192092896f * _S540 - 0.60000002384185791f * _S541, 0.60000002384185791f * _S540 + 0.80000001192092896f * _S541), 25U) / 3.0f);
}


#line 341 "src/world/shaders/waves.h"
struct OceanTiles_0
{
    int2  corners_3[int(3)];
    float2  offsets_0[int(3)];
    float3 weights_0;
    float3 gradientsX_0;
    float3 gradientsZ_0;
};


#line 359
OceanTiles_0 OceanTilesAt_0(float2 place_2, uint cascade_0, float size_6)
{
    float unit_1 = size_6 / 0.81649661064147949f;
    float2 at_8 = place_2 / unit_1;
    float2 skewed_0 = at_8 + (at_8.x + at_8.y) * 0.3660254180431366f;
    float2 cell_2 = floor(skewed_0);
    float2 f_0 = skewed_0 - cell_2;
    OceanTiles_0 tiles_0;
    int2 _S542 = int2(cell_2);

#line 367
    tiles_0.corners_3[int(0)] = _S542;

#line 367
    int2 _S543;
    if((f_0.x) >= (f_0.y))
    {

#line 368
        _S543 = int2(int(1), int(0));

#line 368
    }
    else
    {

#line 368
        _S543 = int2(int(0), int(1));

#line 368
    }

#line 368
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

#line 381
    float2 gradient_0 = -6.0f * _S545 * _S545 / _S546 * d_6;
    gradientsX_1[0U] = gradient_0.x;
    gradientsZ_1[0U] = gradient_0.y;
    uint _S547 = cascade_0 + 2654435769U;
    tiles_0.offsets_0[0U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[0U]), _S547)).xy) >> 8U) * 5.9604644775390625e-08f;

#line 377
    float2 _S548 = float2(tiles_0.corners_3[1U]);
    float2 d_7 = at_8 - (_S548 - (_S548.x + _S548.y) * 0.21132487058639526f);
    float _S549 = max(1.0f - dot(d_7, d_7) / 0.42666670680046082f, 0.0f);
    weights_1[1U] = _S549 * _S549 * _S549;
    float2 gradient_1 = -6.0f * _S549 * _S549 / _S546 * d_7;
    gradientsX_1[1U] = gradient_1.x;
    gradientsZ_1[1U] = gradient_1.y;

    tiles_0.offsets_0[1U] = float2((OceanPcg3d_0(uint3(asuint(tiles_0.corners_3[1U]), _S547)).xy) >> 8U) * 5.9604644775390625e-08f;

#line 377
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

#line 390
    tiles_0.weights_0 = _S552;
    tiles_0.gradientsX_0 = (gradientsX_1 - _S552 * (dot(weights_1, gradientsX_1) / n_3)) / n_3;
    tiles_0.gradientsZ_0 = (gradientsZ_1 - _S552 * (dot(weights_1, gradientsZ_1) / n_3)) / n_3;
    return tiles_0;
}


#line 244 "src/gfx/shaders/ocean.h"
float2 OceanFoamRaggedTexels_0(float2 place_3, float texel_0, uint cascade_1)
{
    float cell_3 = 1.2000000476837158f * texel_0;
    if(cell_3 <= 3.0f)
    {

#line 248
        return (float2)0.0f;
    }

#line 249
    float _S553 = place_3.x;

#line 249
    float _S554 = place_3.y;

#line 249
    return texel_0 * OceanFoamNoise_1(float2(0.80000001192092896f * _S553 - 0.60000002384185791f * _S554, 0.60000002384185791f * _S553 + 0.80000001192092896f * _S554) / cell_3, 48U + cascade_1);
}


#line 538 "src/gfx/shaders/ocean.slang"
float4 OceanCatmullRom_0(Texture2D<float4 > image_0, SamplerState wrap_0, float2 uv_3)
{

    float2 position_19 = frac(uv_3) * 256.0f;
    float2 center_0 = floor(position_19 - 0.5f) + 0.5f;
    float2 f_1 = position_19 - center_0;
    float2 _S555 = 0.5f * f_1;

#line 544
    float2 w0_0 = f_1 * (-0.5f + f_1 * (1.0f - _S555));
    float2 _S556 = f_1 * f_1;

#line 545
    float2 _S557 = 1.5f * f_1;
    float2 w2_0 = f_1 * (0.5f + f_1 * (2.0f - _S557));
    float2 w3_0 = _S556 * (-0.5f + _S555);
    float2 w12_0 = 1.0f + _S556 * (-2.5f + _S557) + w2_0;
    float2 at0_0 = (center_0 - 1.0f) / 256.0f;
    float2 at12_0 = (center_0 + w2_0 / w12_0) / 256.0f;
    float2 at3_0 = (center_0 + 2.0f) / 256.0f;
    float _S558 = at12_0.x;

#line 552
    float _S559 = w12_0.x;

#line 552
    float _S560 = _S559 * w0_0.y;

#line 552
    float _S561 = at12_0.y;

#line 552
    float _S562 = w12_0.y;

#line 552
    float _S563 = w0_0.x * _S562;
    float _S564 = _S559 * _S562;

#line 553
    float _S565 = w3_0.x * _S562;
    float _S566 = _S559 * w3_0.y;
    return (image_0.SampleLevel(wrap_0, float2(_S558, at0_0.y), 0.0f) * _S560 + image_0.SampleLevel(wrap_0, float2(at0_0.x, _S561), 0.0f) * _S563 + image_0.SampleLevel(wrap_0, at12_0, 0.0f) * _S564 + image_0.SampleLevel(wrap_0, float2(at3_0.x, _S561), 0.0f) * _S565 + image_0.SampleLevel(wrap_0, float2(_S558, at3_0.y), 0.0f) * _S566) / (_S560 + _S563 + _S564 + _S565 + _S566);
}


#line 563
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

#line 576
    float4 slopes_1 = gSetGlobalTextures_gTextures_0[_S567].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    uint _S568 = 138U + cascade_2;

#line 577
    float4 moments_0 = gSetGlobalTextures_gTextures_0[_S568].SampleGrad(wrap_1, uv_4, dx_0, dy_0);
    float _S569 = slopes_1.x;

#line 578
    float _S570 = slopes_1.y;

#line 578
    copy_0.covariance_0 = texels_0 * float3(max(moments_0.x - _S569 * _S569, 0.0f), max(moments_0.y - _S570 * _S570, 0.0f), moments_0.z - _S569 * _S570);
    copy_0.across_3 = (float4)0.0f;
    if(texels_0 < 1.0f)
    {


        float2 _S571 = float2(0.001953125f, 0.0f);

#line 584
        float2 alongX_0 = gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 + _S571, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 - _S571, 0.0f).xy;
        float2 _S572 = float2(0.0f, 0.001953125f);

#line 585
        float2 alongZ_0 = gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 + _S572, 0.0f).xy - gSetGlobalTextures_gTextures_0[_S567].SampleLevel(wrap_1, uv_4 - _S572, 0.0f).xy;
        float2 sideX_0 = dx_0 * 256.0f / max(length(dx_0) * 256.0f, 1.0f);
        float2 sideY_0 = dy_0 * 256.0f / max(length(dy_0) * 256.0f, 1.0f);
        copy_0.across_3 = sqrt(1.0f - texels_0) * float4(alongX_0 * sideX_0.x + alongZ_0 * sideX_0.y, alongX_0 * sideY_0.x + alongZ_0 * sideY_0.y);

#line 580
    }

#line 590
    copy_0.slopes_0 = slopes_1;
    float _S573 = moments_0.w;

#line 591
    copy_0.dxz_0 = _S573;
    if(smooth_0 > 0.0f)
    {
        copy_0.slopes_0 = lerp(slopes_1, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S567], wrap_1, uv_4), (float4)smooth_0);
        copy_0.dxz_0 = lerp(_S573, OceanCatmullRom_0(gSetGlobalTextures_gTextures_0[_S568], wrap_1, uv_4).w, smooth_0);

#line 592
    }

#line 597
    return copy_0;
}


#line 584 "src/gfx/shaders/ocean.h"
float4 OceanTileSlopes_0(float3 displacement_1, float2 gradient_3, out float dxz_1)
{
    float _S574 = displacement_1.x;

#line 586
    float _S575 = gradient_3.y;

#line 586
    float _S576 = displacement_1.z;

#line 586
    float _S577 = gradient_3.x;

#line 586
    dxz_1 = 0.5f * (_S574 * _S575 + _S576 * _S577);
    return float4(displacement_1.y * gradient_3, _S574 * _S577, _S576 * _S575);
}


#line 325 "src/world/shaders/waves.h"
float OceanJacobian_0(float3 derivatives_0)
{
    float _S578 = derivatives_0.z;

#line 327
    return (1.0f + derivatives_0.x) * (1.0f + derivatives_0.y) - _S578 * _S578;
}


#line 9 "src/gfx/shaders/ocean.h"
float OceanErfcScaled_0(float z_2)
{
    float t_3 = 1.0f / (1.0f + 0.32759109139442444f * z_2);
    return t_3 * (0.25482958555221558f + t_3 * (-0.2844967246055603f + t_3 * (1.421413779258728f + t_3 * (-1.453152060508728f + t_3 * 1.0614054203033447f))));
}


float OceanNormalCdf_0(float x_3)
{
    float z_3 = abs(x_3) * 0.70710676908493042f;
    float tail_0 = 0.5f * OceanErfcScaled_0(z_3) * exp(- z_3 * z_3);

#line 19
    float _S579;
    if(x_3 < 0.0f)
    {

#line 20
        _S579 = tail_0;

#line 20
    }
    else
    {

#line 20
        _S579 = 1.0f - tail_0;

#line 20
    }

#line 20
    return _S579;
}


float OceanNormalPdf_0(float x_4)
{
    return 0.39894229173660278f * exp(-0.5f * x_4 * x_4);
}


#line 43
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

#line 54
    float b_3 = (_S581 - 2.0f) / s_1;
    float inside_1 = OceanNormalCdf_0(b_3) - OceanNormalCdf_0(a_2);

    float _S582 = r_7 + 1.0f;

#line 57
    float left_2 = 0.5f * OceanErfcScaled_0((_S581 + 0.66666668653488159f) * 1.7320507764816284f / s_1 * 0.70710676908493042f) * exp(-2.0f * _S582 * _S582 / _S580);
    float upper_0 = (_S581 - 0.66666668653488159f) * 1.7320507764816284f / s_1;

#line 58
    float right_0;
    if(upper_0 >= 0.0f)
    {

#line 59
        float _S583 = r_7 - 1.0f;

#line 59
        right_0 = 0.5f * OceanErfcScaled_0(upper_0 * 0.70710676908493042f) * exp(-2.0f * _S583 * _S583 / _S580);

#line 59
    }
    else
    {

#line 59
        right_0 = exp((4.0f * threshold_0 - 1.3333333730697632f) / _S580) * (1.0f - 0.5f * OceanErfcScaled_0(- upper_0 * 0.70710676908493042f) * exp(-0.5f * upper_0 * upper_0));

#line 59
    }

    float tails_1 = (left_2 + right_0) * 0.57735025882720947f;

    return float2(saturate(inside_1 + tails_1), inside_1 + 0.5f * s_1 * ((1.0f - r_7) * OceanNormalPdf_0(a_2) - (1.0f + r_7) * OceanNormalPdf_0(b_3)) + (threshold_0 - 0.25f * _S580) * tails_1);
}


#line 91
float OceanWhitecaps_0(float threshold_1, float jacobian_0, float variance_1)
{
    if(jacobian_0 <= 0.05000000074505806f)
    {

#line 93
        float _S584;
        if(jacobian_0 < threshold_1)
        {

#line 94
            _S584 = 1.0f;

#line 94
        }
        else
        {

#line 94
            _S584 = 0.0f;

#line 94
        }

#line 94
        return _S584;
    }

#line 95
    float2 shares_0 = OceanWhitecapShares_0(threshold_1 - jacobian_0 + 1.0f, variance_1);
    return saturate(((jacobian_0 - 1.0f) * shares_0.x + shares_0.y) / jacobian_0);
}


#line 573
float3 OceanSurfaceNormal_0(float4 slopes_2, float dxz_2, float2 place_4, float radius_3)
{



    return normalize(normalize(cross(float3(dxz_2, slopes_2.y, 1.0f + slopes_2.w), float3(1.0f + slopes_2.z, slopes_2.x, dxz_2))) + float3(place_4.x, 0.0f, place_4.y) / radius_3);
}


#line 504
float4 OceanLobe_0(float3 covariance_1)
{
    float _S585 = covariance_1.x;

#line 506
    float _S586 = covariance_1.y;

#line 506
    float mean_1 = 0.5f * (_S585 + _S586);
    float difference_0 = 0.5f * (_S585 - _S586);
    float _S587 = covariance_1.z;

#line 508
    float spread_0 = sqrt(difference_0 * difference_0 + _S587 * _S587);
    float _S588 = min(sqrt(2.0f * (mean_1 + spread_0)), 1.0f);
    float _S589 = min(sqrt(2.0f * max(mean_1 - spread_0, 0.0f)), 1.0f);

#line 510
    float2 along_3;

    if(difference_0 >= 0.0f)
    {

#line 512
        along_3 = float2(difference_0 + spread_0, _S587);

#line 512
    }
    else
    {

#line 512
        along_3 = float2(_S587, spread_0 - difference_0);

#line 512
    }
    if((dot(along_3, along_3)) > 9.99999968265522539e-21f)
    {

#line 513
        along_3 = normalize(along_3);

#line 513
    }
    else
    {

#line 513
        along_3 = float2(1.0f, 0.0f);

#line 513
    }

#line 513
    float strength_0;
    if(_S589 < 1.0f)
    {

#line 514
        strength_0 = sqrt(saturate((_S588 - _S589) / (1.0f - _S589)));

#line 514
    }
    else
    {

#line 514
        strength_0 = 0.0f;

#line 514
    }
    return float4(sqrt(_S589), strength_0, along_3);
}


#line 30
float OceanNormalQuantile_0(float p_1)
{
    return 4.9099998474121094f * (pow(p_1, 0.14000000059604645f) - pow(1.0f - p_1, 0.14000000059604645f));
}


#line 162
float OceanFoamGathered_0(float share_8, float3 crests_0)
{

#line 162
    bool _S590;

    if(share_8 <= 0.0010000000474974513f)
    {

#line 164
        _S590 = true;

#line 164
    }
    else
    {

#line 164
        _S590 = share_8 >= 0.99900001287460327f;

#line 164
    }

#line 164
    if(_S590)
    {

#line 165
        return share_8;
    }

#line 166
    float thick_0 = smoothstep(0.05000000074505806f, 0.15000000596046448f, share_8);
    float _S591 = thick_0 * thick_0;

#line 167
    float3 _S592 = crests_0 * float3(thick_0, _S591, _S591);
    return OceanNormalCdf_0((OceanNormalQuantile_0(share_8) * sqrt(1.0f + _S592.z) - _S592.x) / sqrt(1.0f + _S592.y));
}


#line 267
float2 OceanFoamDetail_0(float2 at_9, float footprint_0)
{
    float2 _S593 = at_9 / 0.60000002384185791f;

#line 277
    float _S594 = 4.0f * footprint_0;

#line 277
    float kept_7 = saturate(2.0f - _S594 / 0.60000002384185791f);

#line 277
    float sum_1;
    if(kept_7 > 0.0f)
    {

#line 278
        sum_1 = kept_7 * OceanFoamNoise_1(_S593, 32U).x;

#line 278
    }
    else
    {

#line 278
        sum_1 = 0.0f;

#line 278
    }

    float _S595 = 1.0f - kept_7 * kept_7;
    float _S596 = _S593.x;

#line 281
    float _S597 = _S593.y;

#line 281
    float2 _S598 = 2.130000114440918f * float2(0.80000001192092896f * _S596 - 0.60000002384185791f * _S597, 0.60000002384185791f * _S596 + 0.80000001192092896f * _S597);

#line 277
    float kept_8 = saturate(2.0f - _S594 / 0.28169015049934387f);
    if(kept_8 > 0.0f)
    {

#line 278
        sum_1 = sum_1 + kept_8 * 0.80000001192092896f * OceanFoamNoise_1(_S598, 33U).x;

#line 278
    }

    float faded_0 = _S595 + (1.0f - kept_8 * kept_8) * 0.80000001192092896f * 0.80000001192092896f;
    float _S599 = _S598.x;

#line 281
    float _S600 = _S598.y;

#line 281
    float2 _S601 = 2.130000114440918f * float2(0.80000001192092896f * _S599 - 0.60000002384185791f * _S600, 0.60000002384185791f * _S599 + 0.80000001192092896f * _S600);

#line 277
    float kept_9 = saturate(2.0f - _S594 / 0.1322488933801651f);
    if(kept_9 > 0.0f)
    {

#line 278
        sum_1 = sum_1 + kept_9 * 0.64000004529953003f * OceanFoamNoise_1(_S601, 34U).x;

#line 278
    }

    float faded_1 = faded_0 + (1.0f - kept_9 * kept_9) * 0.64000004529953003f * 0.64000004529953003f;
    float _S602 = _S601.x;

#line 281
    float _S603 = _S601.y;

#line 281
    float2 _S604 = 2.130000114440918f * float2(0.80000001192092896f * _S602 - 0.60000002384185791f * _S603, 0.60000002384185791f * _S602 + 0.80000001192092896f * _S603);

#line 277
    float kept_10 = saturate(2.0f - _S594 / 0.062088679522275925f);
    if(kept_10 > 0.0f)
    {

#line 278
        sum_1 = sum_1 + kept_10 * 0.51200002431869507f * OceanFoamNoise_1(_S604, 35U).x;

#line 278
    }

    float faded_2 = faded_1 + (1.0f - kept_10 * kept_10) * 0.51200002431869507f * 0.51200002431869507f;
    float _S605 = _S604.x;

#line 281
    float _S606 = _S604.y;

#line 281
    float2 _S607 = 2.130000114440918f * float2(0.80000001192092896f * _S605 - 0.60000002384185791f * _S606, 0.60000002384185791f * _S605 + 0.80000001192092896f * _S606);

#line 277
    float kept_11 = saturate(2.0f - _S594 / 0.029149612411856651f);
    if(kept_11 > 0.0f)
    {

#line 278
        sum_1 = sum_1 + kept_11 * 0.40960001945495605f * OceanFoamNoise_1(_S607, 36U).x;

#line 278
    }

    float faded_3 = faded_2 + (1.0f - kept_11 * kept_11) * 0.40960001945495605f * 0.40960001945495605f;

#line 285
    return float2(sum_1, faded_3 * 0.21570000052452087f * 0.21570000052452087f);
}


#line 294
float OceanFoamDetailVariance_0()
{

    return 0.046526491641998291f * (1.0f - pow(0.64000004529953003f, 5.0f)) / 0.35999995470046997f;
}


#line 299
float OceanFoamDissolve_0(float share_9, float2 detail_0)
{
    if(share_9 <= 0.0f)
    {

#line 302
        return 0.0f;
    }

#line 303
    float variance_2 = OceanFoamDetailVariance_0();
    float soft_0 = 0.25f * variance_2;

    return OceanNormalCdf_0((OceanNormalQuantile_0(min(share_9, 0.85000002384185791f)) * sqrt(variance_2 + soft_0) - detail_0.x) / sqrt(detail_0.y + soft_0));
}


#line 335
float OceanLace_0(float2 at_10, float2 detail_1, float share_10, float2 look_1, float footprint_1, float drawn_2, uint timeSteps_3, float timeRest_3)
{

#line 335
    float2 _S608 = at_10;

    if(share_10 <= 0.0f)
    {

#line 338
        return 0.0f;
    }

#line 339
    float2 widths_0 = float2(0.039999999105930328f, 0.019999999552965164f) * (1.0f + drawn_2);
    float2 threads_0 = widths_0 * 1.5189200639724731f / float2(0.69999998807907104f, 0.25f);
    float all_0 = 1.0f - (1.0f - threads_0.x) * (1.0f - threads_0.y);
    float densest_0 = lerp(0.60000002384185791f, 0.89999997615814209f, drawn_2);

#line 342
    float2 patches_0;



    if(drawn_2 > 0.0f)
    {
        float2 bends_0 = float2(_S608.x / 5.0f, _S608.y) / 1.1000000238418579f;
        _S608[int(1)] = _S608[int(1)] + 0.80000001192092896f * look_1.y * drawn_2 * (OceanFoamNoise_1(bends_0, 26U).x + OceanFoamNoise_1(3.0f * bends_0, 27U).x / 3.0f);
        float2 _S609 = float2(_S608.x / 6.0f, _S608.y);
        _S608[int(0)] = _S608[int(0)] / (1.0f + 20.0f * drawn_2);

#line 359
        float _S610 = 4.0f * footprint_1;

#line 359
        float kept_12 = saturate(2.0f - _S610 / 1.1000000238418579f);

#line 359
        float sum_2;
        if(kept_12 > 0.0f)
        {

#line 360
            sum_2 = kept_12 * OceanFoamNoise_0(_S609 / 1.1000000238418579f, 28U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;

#line 360
        }
        else
        {

#line 360
            sum_2 = 0.0f;

#line 360
        }

        float _S611 = 1.0f - kept_12 * kept_12;

#line 359
        float kept_13 = saturate(2.0f - _S610 / 0.34999999403953552f);
        if(kept_13 > 0.0f)
        {

#line 360
            sum_2 = sum_2 + kept_13 * 0.80000001192092896f * OceanFoamNoise_0(_S609 / 0.34999999403953552f, 29U, 0.34999999403953552f, timeSteps_3, timeRest_3).x;

#line 360
        }

        float faded_4 = _S611 + (1.0f - kept_13 * kept_13) * 0.80000001192092896f * 0.80000001192092896f;



        float gathered_0 = 0.80000001192092896f * drawn_2;
        float _S612 = 1.0f - gathered_0;

#line 367
        float _S613 = gathered_0 * (OceanFoamDetailVariance_0() / 0.076303452253341675f);

#line 367
        patches_0 = float2(sqrt(_S612) * detail_1.x + sqrt(_S613) * sum_2, _S612 * detail_1.y + _S613 * faded_4 * 0.21570000052452087f * 0.21570000052452087f);

#line 346
    }
    else
    {

#line 346
        patches_0 = detail_1;

#line 346
    }

#line 369
    float patch_0 = OceanFoamDissolve_0(min(share_10 / all_0, densest_0), patches_0);
    if(patch_0 <= 0.0f)
    {

#line 371
        return 0.0f;
    }

#line 372
    float _S614 = all_0 * densest_0;

#line 372
    float _S615 = clamp(share_10 / _S614, 1.0f, 2.0f);
    float _S616 = look_1.x * (0.5f + 3.0f * drawn_2 * (1.0f - saturate(share_10 / _S614)));

#line 381
    float2 cells_0 = _S608 / 0.69999998807907104f;
    float _S617 = look_1.y * lerp(0.80000001192092896f, 0.30000001192092896f, drawn_2);
    float _S618 = 0.60000002384185791f * detail_1.x;

#line 383
    float noise_0 = abs(OceanFoamNoise_0(cells_0 + _S617 * OceanFoamNoise_0(cells_0, 16U, 0.80000001192092896f, timeSteps_3, timeRest_3), 40U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S618);

    float halfWidth_0 = 0.5f * widths_0[0U] * 1.3142857551574707f * _S615;
    float _S619 = _S616 * _S616;

#line 386
    float _S620 = 0.25f * footprint_1 * footprint_1;

#line 386
    float _S621 = max(sqrt(_S619 * halfWidth_0 * halfWidth_0 + _S620 * 1.3142857551574707f * 1.3142857551574707f), 9.99999997475242708e-07f);

    float _S622 = 4.0f * footprint_1;

#line 381
    float2 cells_1 = _S608 / 0.25f;

    float noise_1 = abs(OceanFoamNoise_0(cells_1 + _S617 * OceanFoamNoise_0(cells_1, 17U, 0.80000001192092896f, timeSteps_3, timeRest_3), 41U, 0.40000000596046448f, timeSteps_3, timeRest_3).x + _S618);

    float halfWidth_1 = 0.5f * widths_0[1U] * 3.6800000667572021f * _S615;
    float _S623 = max(sqrt(_S619 * halfWidth_1 * halfWidth_1 + _S620 * 3.6800000667572021f * 3.6800000667572021f), 9.99999997475242708e-07f);

#line 391
    return patch_0 * (1.0f - (1.0f - saturate(lerp(threads_0[0U] * _S615, OceanNormalCdf_0((halfWidth_0 - noise_0) / _S621) - OceanNormalCdf_0((- halfWidth_0 - noise_0) / _S621), saturate(2.0f - _S622 / 0.69999998807907104f)))) * (1.0f - saturate(lerp(threads_0[1U] * _S615, OceanNormalCdf_0((halfWidth_1 - noise_1) / _S623) - OceanNormalCdf_0((- halfWidth_1 - noise_1) / _S623), saturate(2.0f - _S622 / 0.25f)))));
}


#line 406
float OceanFoam_0(float2 place_5, float2 wind_1, float scale_4, float dense_0, float lace_0, float streaks_0, float2 look_2, float footprint_2, uint timeSteps_4, float timeRest_4)
{

#line 406
    bool _S624;

    if(dense_0 <= 0.0f)
    {

#line 408
        _S624 = lace_0 <= 0.0f;

#line 408
    }
    else
    {

#line 408
        _S624 = false;

#line 408
    }

#line 408
    if(_S624)
    {

#line 408
        _S624 = streaks_0 <= 0.0f;

#line 408
    }
    else
    {

#line 408
        _S624 = false;

#line 408
    }

#line 408
    if(_S624)
    {

#line 409
        return 0.0f;
    }

#line 410
    float2 at_11 = float2(dot(place_5, wind_1) / 1.5f, wind_1.x * place_5.y - wind_1.y * place_5.x) / scale_4;
    float _S625 = footprint_2 / scale_4;
    float2 detail_2 = OceanFoamDetail_0(at_11, _S625);

    float bare_0 = (1.0f - OceanFoamDissolve_0(dense_0, detail_2)) * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, lace_0, look_2, _S625, 0.0f, timeSteps_4, timeRest_4));

#line 414
    float bare_1;
    if(streaks_0 > 0.0f)
    {

#line 415
        bare_1 = bare_0 * (1.0f - 0.69999998807907104f * OceanLace_0(at_11, detail_2, streaks_0, look_2, _S625, 1.0f, timeSteps_4, timeRest_4));

#line 415
    }
    else
    {

#line 415
        bare_1 = bare_0;

#line 415
    }

    return 1.0f - bare_1;
}


#line 509 "src/gfx/shaders/ocean.slang"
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


#line 66 "src/gfx/shaders/fragment.slang"
bool OceanBreaks_0(uint _S626, int _S627, uint _S628)
{

#line 66
    StructuredBuffer<OceanData_0 > _S629 = gSetModelInstances_gOceanData_0[_S626];

#line 66
    bool _S630;

#line 70 "src/gfx/shaders/ocean.h"
    if(_S628 < 3U)
    {

#line 70
        _S630 = (_S629[_S627].waves_0.bandLow_0[_S628]) < (_S629[_S627].whitecapWaveNumber_0);

#line 70
    }
    else
    {

#line 70
        _S630 = false;

#line 70
    }

#line 70
    return _S630;
}


#line 70
uint OceanWhitecapCut_0(uint _S631, int _S632)
{

#line 70
    StructuredBuffer<OceanData_0 > _S633 = gSetModelInstances_gOceanData_0[_S631];

#line 70
    uint cascade_3 = 0U;

#line 78
    for(;;)
    {

#line 78
        if(cascade_3 < 3U)
        {
        }
        else
        {

#line 78
            break;
        }

#line 78
        bool _S634;
        if(OceanBreaks_0(_S631, _S632, cascade_3))
        {

#line 79
            _S634 = (_S633[_S632].whitecapWaveNumber_0) < (_S633[_S632].waves_0.bandHigh_0[cascade_3]);

#line 79
        }
        else
        {

#line 79
            _S634 = false;

#line 79
        }

#line 79
        if(_S634)
        {

#line 80
            return cascade_3;
        }

#line 78
        cascade_3 = cascade_3 + 1U;

#line 78
    }


    return 4U;
}


#line 673 "src/gfx/shaders/ocean.slang"
OceanPixel_0 OceanPixelAt_0(float2 place_6)
{

#line 673
    float4 _S635;

#line 673
    float2 _S636;

#line 673
    float2 _S637;

#line 673
    float2 _S638;

#line 673
    float2 _S639;

#line 673
    float2 _S640;

#line 673
    float _S641;

#line 673
    float4 _S642;

#line 673
    float2 raggedTexels_0;

#line 673
    float3 _S643;

#line 673
    float2 shorter_0;

#line 673
    bool _S644;

#line 673
    float4 slopes_3;

#line 673
    float4 slopesAcross_0;

#line 673
    float3 covariance_2;

#line 673
    float dxz_3;

#line 673
    float dense_1;

#line 673
    float lace_1;

#line 673
    float streaks_1;

#line 673
    float newest_0;

#line 673
    float bubbles_1;

#line 673
    float4 blurred_0;

#line 673
    float3 beyond_1;

#line 673
    float under_3;

#line 673
    float _S645;

#line 673
    float _S646;

#line 673
    float _S647;

#line 673
    float _S648;

#line 673
    float _S649;

#line 673
    float3 _S650;

#line 673
    float _S651;

#line 673
    float _S652;

#line 673
    float _S653;

#line 673
    float _S654;

#line 673
    float _S655;

#line 673
    float3 _S656;

#line 673
    float _S657;

#line 673
    float _S658;

#line 673
    float _S659;

#line 673
    float _S660;

#line 673
    float _S661;

#line 673
    float3 _S662;

#line 673
    float _S663;

#line 673
    float _S664;

#line 673
    float _S665;

#line 673
    float _S666;

#line 673
    float _S667;

    uint frameIndex_4 = gPushConstants_0.frameIndex_0;

#line 675
    StructuredBuffer<OceanData_0 > _S668 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];


    float4 derivatives_1 = FirstTexCoordDerivatives_0(place_6) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0)));
    float4 _S669 = (float4)0.0f;

#line 679
    OceanWaves_0 _S670 = _S668[int(0)].waves_0;


    float2 wind_2 = _S668[int(0)].waves_0.wind_0.xy;

#line 682
    float4 _S671 = _S668[int(0)].surface_0;
    float _S672 = _S668[int(0)].surface_0.z;

#line 683
    float _S673 = _S668[int(0)].surface_0.w;
    float _S674 = wind_2.x;

#line 684
    float _S675 = wind_2.y;

#line 683
    float3 _S676 = 0.5f * _S672 * (1.0f - _S673) * float3(1.0f, 1.0f, 0.0f) + _S672 * _S673 * float3(_S674 * _S674, _S675 * _S675, _S674 * _S675);


    float2 _S677 = (float2)0.0f;

#line 694
    float _S678 = max(OceanFoamDrawn_0(_S668[int(0)].waves_0.wind_0.z), _S668[int(0)].foamTrailStreaks_0);
    float2 raggedTexels_1 = OceanFoamRagged_0(place_6);
    uint _S679 = 126U + _S668[int(0)].parity_0 * 4U;

#line 696
    uint _S680 = OceanWhitecapCut_0(gPushConstants_0.frameIndex_0, int(0));

#line 696
    for(;;)
    {

#line 696
        for(;;)
        {

            for(;;)
            {

#line 699
                _S635 = _S670.cascadeSizes_0;


                float2 _S681 = place_6 / _S670.cascadeSizes_0[0U];
                float2 _S682 = derivatives_1.xy;

#line 703
                _S636 = _S682;

#line 703
                float2 dx_1 = _S682 / _S670.cascadeSizes_0[0U];
                float2 _S683 = derivatives_1.zw;

#line 704
                _S637 = _S683;

#line 704
                float2 dy_1 = _S683 / _S670.cascadeSizes_0[0U];

#line 710
                float wide_1 = sqrt(max(dot(dx_1, dx_1), dot(dy_1, dy_1))) * 256.0f;
                float _S684 = saturate(wide_1 - 1.0f);
                float _S685 = saturate(2.0f - 2.0f * wide_1);


                OceanTiles_0 _S686 = OceanTilesAt_0(place_6, 0U, _S670.cascadeSizes_0[0U]);

#line 715
                bool _S687 = OceanBreaks_0(frameIndex_4, int(0), 0U);

#line 725
                float2 alongStill_0 = wind_2 * 0.0078125f;

#line 725
                _S638 = alongStill_0;
                float2 _S688 = float2(- _S675, _S674);

#line 726
                _S639 = _S688;

#line 726
                float2 acrossStill_0 = _S688 / 256.0f;


                float longer_0 = 1.0f + 5.0f * _S678;
                float2 _S689 = alongStill_0 * longer_0;

#line 730
                _S640 = _S689;
                float _S690 = sqrt(longer_0);

#line 731
                _S641 = _S690;

#line 731
                float2 _S691 = acrossStill_0 / _S690;

#line 731
                float4 _S692 = _S668[int(0)].breakingSpeeds_0;

#line 731
                _S642 = _S668[int(0)].breakingSpeeds_0;

                float2 _S693 = wind_2 * (0.62831854820251465f * _S668[int(0)].breakingSpeeds_0[0U] * _S668[int(0)].breakingSpeeds_0[0U] / (9.8100004196166992f * _S670.cascadeSizes_0[0U]));



                if(_S687)
                {

#line 737
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S670.cascadeSizes_0[0U] / 256.0f, 0U) - wind_2 * (_S668[int(0)].breakLead_0 * _S692[0U]));

#line 737
                }
                else
                {

#line 737
                    raggedTexels_0 = raggedTexels_1;

#line 737
                }


                float2 _S694 = dx_1 * max(1.0f, 0.00390625f / max(length(dx_1), 9.999999960041972e-13f));
                float2 _S695 = dy_1 * max(1.0f, 0.00390625f / max(length(dy_1), 9.999999960041972e-13f));

#line 741
                for(;;)
                {

#line 741
                    for(;;)
                    {
                        for(;;)
                        {

#line 743
                            _S643 = _S686.weights_0;


                            if((_S686.weights_0[0U]) <= 0.0f)
                            {

#line 746
                                slopes_3 = _S669;

#line 746
                                dxz_3 = 0.0f;

#line 746
                                covariance_2 = _S676;

#line 746
                                slopesAcross_0 = _S669;

#line 746
                                shorter_0 = _S677;

#line 746
                                dense_1 = 0.0f;

#line 746
                                lace_1 = 0.0f;

#line 746
                                streaks_1 = 0.0f;

#line 746
                                newest_0 = 0.0f;

#line 746
                                bubbles_1 = 0.0f;
                                break;
                            }

#line 748
                            float2 _S696 = _S681 + _S686.offsets_0[0U];

#line 748
                            OceanPixelCopy_0 copy_1 = OceanPixelCopyAt_0(_S679, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S696, dx_1, dy_1, _S684, _S685);

                            float4 _S697 = _S686.weights_0[0U] * copy_1.slopes_0;

#line 749
                            float tileDxz_0;
                            float4 _S698 = OceanTileSlopes_0(copy_1.displacement_0.xyz, float2(_S686.gradientsX_0[0U], _S686.gradientsZ_0[0U]), tileDxz_0);

#line 750
                            float4 _S699 = _S697 + _S698;
                            float _S700 = _S686.weights_0[0U] * copy_1.dxz_0 + tileDxz_0;
                            float _S701 = _S686.weights_0[0U] * _S686.weights_0[0U];

#line 752
                            float3 covariance_3 = _S676 + _S701 * copy_1.covariance_0;
                            float4 _S702 = _S686.weights_0[0U] * copy_1.across_3;


                            if(!_S687)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 0U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_0 = float2(copy_1.slopes_0.z + copy_1.slopes_0.w, copy_1.displacement_0.w);
                                if(_S687)
                                {
                                    float4 longer_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S696, dx_1, dy_1);
                                    float _S703 = longer_1.x + longer_1.y;

#line 762
                                    float2 _S704 = divergence_0 - float2(_S703, longer_1.w);

#line 762
                                    divergence_0 = _S704;
                                    divergence_0[int(1)] = divergence_0[int(1)] - 2.0f * _S703 * _S704.x;

#line 759
                                }

#line 759
                                shorter_0 = float2(_S686.weights_0[0U] * divergence_0.x, _S701 * max(divergence_0.y - divergence_0.x * divergence_0.x, 0.0f));

#line 756
                            }
                            else
                            {

#line 756
                                shorter_0 = _S677;

#line 756
                            }

#line 767
                            if(_S687)
                            {



                                float2 at_12 = raggedTexels_0 / _S670.cascadeSizes_0[0U] + _S686.offsets_0[0U];

                                bool _S705 = 0U == _S680;

#line 774
                                if(_S705)
                                {

#line 774
                                    slopes_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695);

#line 774
                                }
                                else
                                {

#line 774
                                    slopes_3 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695).w, gSetGlobalTextures_gTextures_0[_S679].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, _S694, _S695).w);

#line 774
                                }

#line 781
                                float divergence_1 = slopes_3.x + slopes_3.y;
                                float _S706 = max(slopes_3.w - divergence_1 * divergence_1, 0.0f);

#line 782
                                float _S707 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_0 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(slopes_3.xyz), _S706);


                                if(_S705)
                                {

#line 786
                                    covariance_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12 + _S693, _S694, _S695).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S708 = at_12 + _S693;

#line 790
                                    covariance_2 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S708, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S708, _S694, _S695).w);

#line 786
                                }

#line 792
                                float front_0 = whitecap_0 * (1.0f - OceanWhitecaps_0(_S707, OceanJacobian_0(covariance_2), _S706));

                                float4 plain_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1, dy_1);

                                float fresh_0 = plain_0.z;
                                float2 spread_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S689 * 2.0f, dy_1 + _S691 * 2.0f).xy;
                                float old_0 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + _S689 * 6.0f, dy_1 + _S691 * 6.0f).w;

#line 804
                                float _S709 = plain_0.x - fresh_0;

#line 804
                                float _S710 = 1.0f - _S678;

#line 804
                                float wake_0 = fresh_0 + _S709 * _S710;
                                float _S711 = _S701 * (1.0f - (1.0f - (front_0 + 0.69999998807907104f * (whitecap_0 - front_0))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_0));
                                float _S712 = spread_1.y;

#line 806
                                float _S713 = _S701 * saturate(0.30000001192092896f * wake_0 + _S710 * (_S712 + old_0));
                                float _S714 = _S701 * saturate(_S678 * (_S709 + _S712 + old_0));
                                float _S715 = _S701 * max(whitecap_0, fresh_0);

                                float _S716 = spread_1.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    dxz_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_12, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    dxz_3 = _S716;

#line 811
                                }

                                float _S717 = _S701 * max(whitecap_0 * whitecap_0, dxz_3 * dxz_3);

#line 813
                                dxz_3 = _S711;

#line 813
                                dense_1 = _S713;

#line 813
                                lace_1 = _S714;

#line 813
                                streaks_1 = _S715;

#line 813
                                newest_0 = _S717;

#line 767
                            }
                            else
                            {

#line 767
                                dxz_3 = 0.0f;

#line 767
                                dense_1 = 0.0f;

#line 767
                                lace_1 = 0.0f;

#line 767
                                streaks_1 = 0.0f;

#line 767
                                newest_0 = 0.0f;

#line 767
                            }

#line 716
                            float _S718 = dxz_3;
                            float _S719 = dense_1;
                            float _S720 = lace_1;
                            float _S721 = streaks_1;
                            float _S722 = newest_0;

#line 720
                            slopes_3 = _S699;

#line 720
                            dxz_3 = _S700;

#line 720
                            covariance_2 = covariance_3;

#line 720
                            slopesAcross_0 = _S702;

#line 720
                            dense_1 = _S718;

#line 720
                            lace_1 = _S719;

#line 720
                            streaks_1 = _S720;

#line 720
                            newest_0 = _S721;

#line 720
                            bubbles_1 = _S722;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S723 = _S643;


                            if((_S643[1U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            float2 _S724 = _S681 + _S686.offsets_0[1U];

#line 748
                            OceanPixelCopy_0 copy_2 = OceanPixelCopyAt_0(_S679, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S724, dx_1, dy_1, _S684, _S685);

                            float4 _S725 = _S723[1U] * copy_2.slopes_0;

#line 749
                            float tileDxz_1;
                            float4 _S726 = OceanTileSlopes_0(copy_2.displacement_0.xyz, float2(_S686.gradientsX_0[1U], _S686.gradientsZ_0[1U]), tileDxz_1);

#line 750
                            float4 slopes_4 = slopes_3 + (_S725 + _S726);
                            float dxz_4 = dxz_3 + (_S723[1U] * copy_2.dxz_0 + tileDxz_1);
                            float _S727 = _S723[1U] * _S723[1U];

#line 752
                            float3 covariance_4 = covariance_2 + _S727 * copy_2.covariance_0;
                            float4 slopesAcross_1 = slopesAcross_0 + _S723[1U] * copy_2.across_3;


                            if(!_S687)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 0U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_2 = float2(copy_2.slopes_0.z + copy_2.slopes_0.w, copy_2.displacement_0.w);
                                if(_S687)
                                {
                                    float4 longer_2 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S724, dx_1, dy_1);
                                    float _S728 = longer_2.x + longer_2.y;

#line 762
                                    float2 _S729 = divergence_2 - float2(_S728, longer_2.w);

#line 762
                                    divergence_2 = _S729;
                                    divergence_2[int(1)] = divergence_2[int(1)] - 2.0f * _S728 * _S729.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S723[1U] * divergence_2.x, _S727 * max(divergence_2.y - divergence_2.x * divergence_2.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S687)
                            {



                                float2 at_13 = raggedTexels_0 / _S670.cascadeSizes_0[0U] + _S686.offsets_0[1U];

                                bool _S730 = 0U == _S680;

#line 774
                                if(_S730)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695).w, gSetGlobalTextures_gTextures_0[_S679].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, _S694, _S695).w);

#line 774
                                }

#line 781
                                float divergence_3 = blurred_0.x + blurred_0.y;
                                float _S731 = max(blurred_0.w - divergence_3 * divergence_3, 0.0f);

#line 782
                                float _S732 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_1 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S731);


                                if(_S730)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13 + _S693, _S694, _S695).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S733 = at_13 + _S693;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S733, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S733, _S694, _S695).w);

#line 786
                                }

#line 792
                                float front_1 = whitecap_1 * (1.0f - OceanWhitecaps_0(_S732, OceanJacobian_0(beyond_1), _S731));

                                float4 plain_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1, dy_1);

                                float fresh_1 = plain_1.z;
                                float2 spread_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S689 * 2.0f, dy_1 + _S691 * 2.0f).xy;
                                float old_1 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + _S689 * 6.0f, dy_1 + _S691 * 6.0f).w;

#line 804
                                float _S734 = plain_1.x - fresh_1;

#line 804
                                float _S735 = 1.0f - _S678;

#line 804
                                float wake_1 = fresh_1 + _S734 * _S735;
                                float dense_2 = dense_1 + _S727 * (1.0f - (1.0f - (front_1 + 0.69999998807907104f * (whitecap_1 - front_1))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_1));
                                float _S736 = spread_2.y;

#line 806
                                float lace_2 = lace_1 + _S727 * saturate(0.30000001192092896f * wake_1 + _S735 * (_S736 + old_1));
                                float streaks_2 = streaks_1 + _S727 * saturate(_S678 * (_S734 + _S736 + old_1));
                                float newest_1 = newest_0 + _S727 * max(whitecap_1, fresh_1);

                                float _S737 = spread_2.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_13, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S737;

#line 811
                                }

                                float bubbles_2 = bubbles_1 + _S727 * max(whitecap_1 * whitecap_1, under_3 * under_3);

#line 813
                                dense_1 = dense_2;

#line 813
                                lace_1 = lace_2;

#line 813
                                streaks_1 = streaks_2;

#line 813
                                newest_0 = newest_1;

#line 813
                                bubbles_1 = bubbles_2;

#line 767
                            }

#line 767
                            slopes_3 = slopes_4;

#line 767
                            dxz_3 = dxz_4;

#line 767
                            covariance_2 = covariance_4;

#line 767
                            slopesAcross_0 = slopesAcross_1;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S738 = _S643;


                            if((_S643[2U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            float2 _S739 = _S681 + _S686.offsets_0[2U];

#line 748
                            OceanPixelCopy_0 copy_3 = OceanPixelCopyAt_0(_S679, 0U, gSetGlobalSamplers_gSamplers_0[2U], _S739, dx_1, dy_1, _S684, _S685);

                            float4 _S740 = _S738[2U] * copy_3.slopes_0;

#line 749
                            float tileDxz_2;
                            float4 _S741 = OceanTileSlopes_0(copy_3.displacement_0.xyz, float2(_S686.gradientsX_0[2U], _S686.gradientsZ_0[2U]), tileDxz_2);

#line 750
                            float4 slopes_5 = slopes_3 + (_S740 + _S741);
                            float dxz_5 = dxz_3 + (_S738[2U] * copy_3.dxz_0 + tileDxz_2);
                            float _S742 = _S738[2U] * _S738[2U];

#line 752
                            float3 covariance_5 = covariance_2 + _S742 * copy_3.covariance_0;
                            float4 slopesAcross_2 = slopesAcross_0 + _S738[2U] * copy_3.across_3;


                            if(!_S687)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 0U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_4 = float2(copy_3.slopes_0.z + copy_3.slopes_0.w, copy_3.displacement_0.w);
                                if(_S687)
                                {
                                    float4 longer_3 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S739, dx_1, dy_1);
                                    float _S743 = longer_3.x + longer_3.y;

#line 762
                                    float2 _S744 = divergence_4 - float2(_S743, longer_3.w);

#line 762
                                    divergence_4 = _S744;
                                    divergence_4[int(1)] = divergence_4[int(1)] - 2.0f * _S743 * _S744.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S738[2U] * divergence_4.x, _S742 * max(divergence_4.y - divergence_4.x * divergence_4.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S687)
                            {



                                float2 at_14 = raggedTexels_0 / _S670.cascadeSizes_0[0U] + _S686.offsets_0[2U];

                                bool _S745 = 0U == _S680;

#line 774
                                if(_S745)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695).w, gSetGlobalTextures_gTextures_0[_S679].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, _S694, _S695).w);

#line 774
                                }

#line 781
                                float divergence_5 = blurred_0.x + blurred_0.y;
                                float _S746 = max(blurred_0.w - divergence_5 * divergence_5, 0.0f);

#line 782
                                float _S747 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_2 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S746);


                                if(_S745)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14 + _S693, _S694, _S695).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S748 = at_14 + _S693;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[134U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S748, _S694, _S695).zw, gSetGlobalTextures_gTextures_0[138U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S748, _S694, _S695).w);

#line 786
                                }

#line 792
                                float front_2 = whitecap_2 * (1.0f - OceanWhitecaps_0(_S747, OceanJacobian_0(beyond_1), _S746));

                                float4 plain_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1, dy_1);

                                float fresh_2 = plain_2.z;
                                float2 spread_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S689 * 2.0f, dy_1 + _S691 * 2.0f).xy;
                                float old_2 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + _S689 * 6.0f, dy_1 + _S691 * 6.0f).w;

#line 804
                                float _S749 = plain_2.x - fresh_2;

#line 804
                                float _S750 = 1.0f - _S678;

#line 804
                                float wake_2 = fresh_2 + _S749 * _S750;
                                float dense_3 = dense_1 + _S742 * (1.0f - (1.0f - (front_2 + 0.69999998807907104f * (whitecap_2 - front_2))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_2));
                                float _S751 = spread_3.y;

#line 806
                                float lace_3 = lace_1 + _S742 * saturate(0.30000001192092896f * wake_2 + _S750 * (_S751 + old_2));
                                float streaks_3 = streaks_1 + _S742 * saturate(_S678 * (_S749 + _S751 + old_2));
                                float newest_2 = newest_0 + _S742 * max(whitecap_2, fresh_2);

                                float _S752 = spread_3.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[143U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_14, dx_1 + alongStill_0 * 2.0f, dy_1 + acrossStill_0 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S752;

#line 811
                                }

                                float bubbles_3 = bubbles_1 + _S742 * max(whitecap_2 * whitecap_2, under_3 * under_3);

#line 813
                                dense_1 = dense_3;

#line 813
                                lace_1 = lace_3;

#line 813
                                streaks_1 = streaks_3;

#line 813
                                newest_0 = newest_2;

#line 813
                                bubbles_1 = bubbles_3;

#line 767
                            }

#line 767
                            slopes_3 = slopes_5;

#line 767
                            dxz_3 = dxz_5;

#line 767
                            covariance_2 = covariance_5;

#line 767
                            slopesAcross_0 = slopesAcross_2;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    break;
                }

#line 743
                _S645 = 1.0f - dense_1;

#line 743
                _S646 = 1.0f - lace_1;

#line 743
                _S647 = 1.0f - streaks_1;

#line 743
                _S648 = 1.0f - newest_0;

#line 743
                _S649 = 1.0f - bubbles_1;

#line 699
                break;
            }

#line 699
            break;
        }

#line 699
        for(;;)
        {

#line 699
            for(;;)
            {

#line 699
                float4 _S753 = _S635;


                float2 _S754 = place_6 / _S635[1U];
                float2 dx_2 = _S636 / _S635[1U];
                float2 dy_2 = _S637 / _S635[1U];

#line 710
                float wide_2 = sqrt(max(dot(dx_2, dx_2), dot(dy_2, dy_2))) * 256.0f;
                float _S755 = saturate(wide_2 - 1.0f);
                float _S756 = saturate(2.0f - 2.0f * wide_2);


                OceanTiles_0 _S757 = OceanTilesAt_0(place_6, 1U, _S635[1U]);

#line 715
                bool _S758 = OceanBreaks_0(frameIndex_4, int(0), 1U);

#line 726
                float2 acrossStill_1 = _S639 / 256.0f;

#line 731
                float2 _S759 = acrossStill_1 / _S641;

#line 731
                float4 _S760 = _S642;

                float2 _S761 = wind_2 * (0.62831854820251465f * _S642[1U] * _S642[1U] / (9.8100004196166992f * _S635[1U]));



                if(_S758)
                {

#line 737
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S753[1U] / 256.0f, 1U) - wind_2 * (_S668[int(0)].breakLead_0 * _S760[1U]));

#line 737
                }
                else
                {

#line 737
                    raggedTexels_0 = raggedTexels_1;

#line 737
                }


                float2 _S762 = dx_2 * max(1.0f, 0.00390625f / max(length(dx_2), 9.999999960041972e-13f));
                float2 _S763 = dy_2 * max(1.0f, 0.00390625f / max(length(dy_2), 9.999999960041972e-13f));

#line 741
                for(;;)
                {

#line 741
                    for(;;)
                    {
                        for(;;)
                        {

#line 743
                            _S650 = _S757.weights_0;


                            if((_S757.weights_0[0U]) <= 0.0f)
                            {

#line 746
                                dense_1 = 0.0f;

#line 746
                                lace_1 = 0.0f;

#line 746
                                streaks_1 = 0.0f;

#line 746
                                newest_0 = 0.0f;

#line 746
                                bubbles_1 = 0.0f;
                                break;
                            }

#line 748
                            uint _S764 = _S679 + 1U;

#line 748
                            float2 _S765 = _S754 + _S757.offsets_0[0U];

#line 748
                            OceanPixelCopy_0 copy_4 = OceanPixelCopyAt_0(_S764, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S765, dx_2, dy_2, _S755, _S756);

                            float4 _S766 = _S757.weights_0[0U] * copy_4.slopes_0;

#line 749
                            float tileDxz_3;
                            float4 _S767 = OceanTileSlopes_0(copy_4.displacement_0.xyz, float2(_S757.gradientsX_0[0U], _S757.gradientsZ_0[0U]), tileDxz_3);

#line 750
                            float4 slopes_6 = slopes_3 + (_S766 + _S767);
                            float dxz_6 = dxz_3 + (_S757.weights_0[0U] * copy_4.dxz_0 + tileDxz_3);
                            float _S768 = _S757.weights_0[0U] * _S757.weights_0[0U];

#line 752
                            float3 covariance_6 = covariance_2 + _S768 * copy_4.covariance_0;
                            float4 slopesAcross_3 = slopesAcross_0 + _S757.weights_0[0U] * copy_4.across_3;


                            if(!_S758)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 1U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_6 = float2(copy_4.slopes_0.z + copy_4.slopes_0.w, copy_4.displacement_0.w);
                                if(_S758)
                                {
                                    float4 longer_4 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S765, dx_2, dy_2);
                                    float _S769 = longer_4.x + longer_4.y;

#line 762
                                    float2 _S770 = divergence_6 - float2(_S769, longer_4.w);

#line 762
                                    divergence_6 = _S770;
                                    divergence_6[int(1)] = divergence_6[int(1)] - 2.0f * _S769 * _S770.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S757.weights_0[0U] * divergence_6.x, _S768 * max(divergence_6.y - divergence_6.x * divergence_6.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S758)
                            {



                                float2 at_15 = raggedTexels_0 / _S753[1U] + _S757.offsets_0[0U];

                                bool _S771 = 1U == _S680;

#line 774
                                if(_S771)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763).w, gSetGlobalTextures_gTextures_0[_S764].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, _S762, _S763).w);

#line 774
                                }

#line 781
                                float divergence_7 = blurred_0.x + blurred_0.y;
                                float _S772 = max(blurred_0.w - divergence_7 * divergence_7, 0.0f);

#line 782
                                float _S773 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_3 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S772);


                                if(_S771)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15 + _S761, _S762, _S763).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S774 = at_15 + _S761;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S774, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S774, _S762, _S763).w);

#line 786
                                }

#line 792
                                float front_3 = whitecap_3 * (1.0f - OceanWhitecaps_0(_S773, OceanJacobian_0(beyond_1), _S772));

                                float4 plain_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2, dy_2);

                                float fresh_3 = plain_3.z;
                                float2 spread_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S640 * 2.0f, dy_2 + _S759 * 2.0f).xy;
                                float old_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S640 * 6.0f, dy_2 + _S759 * 6.0f).w;

#line 804
                                float _S775 = plain_3.x - fresh_3;

#line 804
                                float _S776 = 1.0f - _S678;

#line 804
                                float wake_3 = fresh_3 + _S775 * _S776;
                                float _S777 = _S768 * (1.0f - (1.0f - (front_3 + 0.69999998807907104f * (whitecap_3 - front_3))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_3));
                                float _S778 = spread_4.y;

#line 806
                                float _S779 = _S768 * saturate(0.30000001192092896f * wake_3 + _S776 * (_S778 + old_3));
                                float _S780 = _S768 * saturate(_S678 * (_S775 + _S778 + old_3));
                                float _S781 = _S768 * max(whitecap_3, fresh_3);

                                float _S782 = spread_4.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_15, dx_2 + _S638 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S782;

#line 811
                                }

                                float _S783 = _S768 * max(whitecap_3 * whitecap_3, under_3 * under_3);

#line 813
                                dense_1 = _S777;

#line 813
                                lace_1 = _S779;

#line 813
                                streaks_1 = _S780;

#line 813
                                newest_0 = _S781;

#line 813
                                bubbles_1 = _S783;

#line 767
                            }
                            else
                            {

#line 767
                                dense_1 = 0.0f;

#line 767
                                lace_1 = 0.0f;

#line 767
                                streaks_1 = 0.0f;

#line 767
                                newest_0 = 0.0f;

#line 767
                                bubbles_1 = 0.0f;

#line 767
                            }

#line 767
                            slopes_3 = slopes_6;

#line 767
                            dxz_3 = dxz_6;

#line 767
                            covariance_2 = covariance_6;

#line 767
                            slopesAcross_0 = slopesAcross_3;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S784 = _S650;


                            if((_S650[1U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            uint _S785 = _S679 + 1U;

#line 748
                            float2 _S786 = _S754 + _S757.offsets_0[1U];

#line 748
                            OceanPixelCopy_0 copy_5 = OceanPixelCopyAt_0(_S785, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S786, dx_2, dy_2, _S755, _S756);

                            float4 _S787 = _S784[1U] * copy_5.slopes_0;

#line 749
                            float tileDxz_4;
                            float4 _S788 = OceanTileSlopes_0(copy_5.displacement_0.xyz, float2(_S757.gradientsX_0[1U], _S757.gradientsZ_0[1U]), tileDxz_4);

#line 750
                            float4 slopes_7 = slopes_3 + (_S787 + _S788);
                            float dxz_7 = dxz_3 + (_S784[1U] * copy_5.dxz_0 + tileDxz_4);
                            float _S789 = _S784[1U] * _S784[1U];

#line 752
                            float3 covariance_7 = covariance_2 + _S789 * copy_5.covariance_0;
                            float4 slopesAcross_4 = slopesAcross_0 + _S784[1U] * copy_5.across_3;


                            if(!_S758)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 1U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_8 = float2(copy_5.slopes_0.z + copy_5.slopes_0.w, copy_5.displacement_0.w);
                                if(_S758)
                                {
                                    float4 longer_5 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S786, dx_2, dy_2);
                                    float _S790 = longer_5.x + longer_5.y;

#line 762
                                    float2 _S791 = divergence_8 - float2(_S790, longer_5.w);

#line 762
                                    divergence_8 = _S791;
                                    divergence_8[int(1)] = divergence_8[int(1)] - 2.0f * _S790 * _S791.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S784[1U] * divergence_8.x, _S789 * max(divergence_8.y - divergence_8.x * divergence_8.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S758)
                            {



                                float2 at_16 = raggedTexels_0 / _S753[1U] + _S757.offsets_0[1U];

                                bool _S792 = 1U == _S680;

#line 774
                                if(_S792)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763).w, gSetGlobalTextures_gTextures_0[_S785].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, _S762, _S763).w);

#line 774
                                }

#line 781
                                float divergence_9 = blurred_0.x + blurred_0.y;
                                float _S793 = max(blurred_0.w - divergence_9 * divergence_9, 0.0f);

#line 782
                                float _S794 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_4 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S793);


                                if(_S792)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16 + _S761, _S762, _S763).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S795 = at_16 + _S761;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S795, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S795, _S762, _S763).w);

#line 786
                                }

#line 792
                                float front_4 = whitecap_4 * (1.0f - OceanWhitecaps_0(_S794, OceanJacobian_0(beyond_1), _S793));

                                float4 plain_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2, dy_2);

                                float fresh_4 = plain_4.z;
                                float2 spread_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S640 * 2.0f, dy_2 + _S759 * 2.0f).xy;
                                float old_4 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S640 * 6.0f, dy_2 + _S759 * 6.0f).w;

#line 804
                                float _S796 = plain_4.x - fresh_4;

#line 804
                                float _S797 = 1.0f - _S678;

#line 804
                                float wake_4 = fresh_4 + _S796 * _S797;
                                float dense_4 = dense_1 + _S789 * (1.0f - (1.0f - (front_4 + 0.69999998807907104f * (whitecap_4 - front_4))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_4));
                                float _S798 = spread_5.y;

#line 806
                                float lace_4 = lace_1 + _S789 * saturate(0.30000001192092896f * wake_4 + _S797 * (_S798 + old_4));
                                float streaks_4 = streaks_1 + _S789 * saturate(_S678 * (_S796 + _S798 + old_4));
                                float newest_3 = newest_0 + _S789 * max(whitecap_4, fresh_4);

                                float _S799 = spread_5.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_16, dx_2 + _S638 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S799;

#line 811
                                }

                                float bubbles_4 = bubbles_1 + _S789 * max(whitecap_4 * whitecap_4, under_3 * under_3);

#line 813
                                dense_1 = dense_4;

#line 813
                                lace_1 = lace_4;

#line 813
                                streaks_1 = streaks_4;

#line 813
                                newest_0 = newest_3;

#line 813
                                bubbles_1 = bubbles_4;

#line 767
                            }

#line 767
                            slopes_3 = slopes_7;

#line 767
                            dxz_3 = dxz_7;

#line 767
                            covariance_2 = covariance_7;

#line 767
                            slopesAcross_0 = slopesAcross_4;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S800 = _S650;


                            if((_S650[2U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            uint _S801 = _S679 + 1U;

#line 748
                            float2 _S802 = _S754 + _S757.offsets_0[2U];

#line 748
                            OceanPixelCopy_0 copy_6 = OceanPixelCopyAt_0(_S801, 1U, gSetGlobalSamplers_gSamplers_0[2U], _S802, dx_2, dy_2, _S755, _S756);

                            float4 _S803 = _S800[2U] * copy_6.slopes_0;

#line 749
                            float tileDxz_5;
                            float4 _S804 = OceanTileSlopes_0(copy_6.displacement_0.xyz, float2(_S757.gradientsX_0[2U], _S757.gradientsZ_0[2U]), tileDxz_5);

#line 750
                            float4 slopes_8 = slopes_3 + (_S803 + _S804);
                            float dxz_8 = dxz_3 + (_S800[2U] * copy_6.dxz_0 + tileDxz_5);
                            float _S805 = _S800[2U] * _S800[2U];

#line 752
                            float3 covariance_8 = covariance_2 + _S805 * copy_6.covariance_0;
                            float4 slopesAcross_5 = slopesAcross_0 + _S800[2U] * copy_6.across_3;


                            if(!_S758)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 1U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_10 = float2(copy_6.slopes_0.z + copy_6.slopes_0.w, copy_6.displacement_0.w);
                                if(_S758)
                                {
                                    float4 longer_6 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S802, dx_2, dy_2);
                                    float _S806 = longer_6.x + longer_6.y;

#line 762
                                    float2 _S807 = divergence_10 - float2(_S806, longer_6.w);

#line 762
                                    divergence_10 = _S807;
                                    divergence_10[int(1)] = divergence_10[int(1)] - 2.0f * _S806 * _S807.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S800[2U] * divergence_10.x, _S805 * max(divergence_10.y - divergence_10.x * divergence_10.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S758)
                            {



                                float2 at_17 = raggedTexels_0 / _S753[1U] + _S757.offsets_0[2U];

                                bool _S808 = 1U == _S680;

#line 774
                                if(_S808)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763).w, gSetGlobalTextures_gTextures_0[_S801].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, _S762, _S763).w);

#line 774
                                }

#line 781
                                float divergence_11 = blurred_0.x + blurred_0.y;
                                float _S809 = max(blurred_0.w - divergence_11 * divergence_11, 0.0f);

#line 782
                                float _S810 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_5 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S809);


                                if(_S808)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17 + _S761, _S762, _S763).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S811 = at_17 + _S761;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[135U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S811, _S762, _S763).zw, gSetGlobalTextures_gTextures_0[139U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S811, _S762, _S763).w);

#line 786
                                }

#line 792
                                float front_5 = whitecap_5 * (1.0f - OceanWhitecaps_0(_S810, OceanJacobian_0(beyond_1), _S809));

                                float4 plain_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2, dy_2);

                                float fresh_5 = plain_5.z;
                                float2 spread_6 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S640 * 2.0f, dy_2 + _S759 * 2.0f).xy;
                                float old_5 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S640 * 6.0f, dy_2 + _S759 * 6.0f).w;

#line 804
                                float _S812 = plain_5.x - fresh_5;

#line 804
                                float _S813 = 1.0f - _S678;

#line 804
                                float wake_5 = fresh_5 + _S812 * _S813;
                                float dense_5 = dense_1 + _S805 * (1.0f - (1.0f - (front_5 + 0.69999998807907104f * (whitecap_5 - front_5))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_5));
                                float _S814 = spread_6.y;

#line 806
                                float lace_5 = lace_1 + _S805 * saturate(0.30000001192092896f * wake_5 + _S813 * (_S814 + old_5));
                                float streaks_5 = streaks_1 + _S805 * saturate(_S678 * (_S812 + _S814 + old_5));
                                float newest_4 = newest_0 + _S805 * max(whitecap_5, fresh_5);

                                float _S815 = spread_6.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[144U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_17, dx_2 + _S638 * 2.0f, dy_2 + acrossStill_1 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S815;

#line 811
                                }

                                float bubbles_5 = bubbles_1 + _S805 * max(whitecap_5 * whitecap_5, under_3 * under_3);

#line 813
                                dense_1 = dense_5;

#line 813
                                lace_1 = lace_5;

#line 813
                                streaks_1 = streaks_5;

#line 813
                                newest_0 = newest_4;

#line 813
                                bubbles_1 = bubbles_5;

#line 767
                            }

#line 767
                            slopes_3 = slopes_8;

#line 767
                            dxz_3 = dxz_8;

#line 767
                            covariance_2 = covariance_8;

#line 767
                            slopesAcross_0 = slopesAcross_5;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    break;
                }

#line 743
                _S651 = _S645 * (1.0f - dense_1);

#line 743
                _S652 = _S646 * (1.0f - lace_1);

#line 743
                _S653 = _S647 * (1.0f - streaks_1);

#line 743
                _S654 = _S648 * (1.0f - newest_0);

#line 743
                _S655 = _S649 * (1.0f - bubbles_1);

#line 699
                break;
            }

#line 699
            break;
        }

#line 699
        for(;;)
        {

#line 699
            for(;;)
            {

#line 699
                float4 _S816 = _S635;


                float2 _S817 = place_6 / _S635[2U];
                float2 dx_3 = _S636 / _S635[2U];
                float2 dy_3 = _S637 / _S635[2U];

#line 710
                float wide_3 = sqrt(max(dot(dx_3, dx_3), dot(dy_3, dy_3))) * 256.0f;
                float _S818 = saturate(wide_3 - 1.0f);
                float _S819 = saturate(2.0f - 2.0f * wide_3);


                OceanTiles_0 _S820 = OceanTilesAt_0(place_6, 2U, _S635[2U]);

#line 715
                bool _S821 = OceanBreaks_0(frameIndex_4, int(0), 2U);

#line 726
                float2 acrossStill_2 = _S639 / 256.0f;

#line 731
                float2 _S822 = acrossStill_2 / _S641;

#line 731
                float4 _S823 = _S642;

                float2 _S824 = wind_2 * (0.62831854820251465f * _S642[2U] * _S642[2U] / (9.8100004196166992f * _S635[2U]));



                if(_S821)
                {

#line 737
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S816[2U] / 256.0f, 2U) - wind_2 * (_S668[int(0)].breakLead_0 * _S823[2U]));

#line 737
                }
                else
                {

#line 737
                    raggedTexels_0 = raggedTexels_1;

#line 737
                }


                float2 _S825 = dx_3 * max(1.0f, 0.00390625f / max(length(dx_3), 9.999999960041972e-13f));
                float2 _S826 = dy_3 * max(1.0f, 0.00390625f / max(length(dy_3), 9.999999960041972e-13f));

#line 741
                for(;;)
                {

#line 741
                    for(;;)
                    {
                        for(;;)
                        {

#line 743
                            _S656 = _S820.weights_0;


                            if((_S820.weights_0[0U]) <= 0.0f)
                            {

#line 746
                                dense_1 = 0.0f;

#line 746
                                lace_1 = 0.0f;

#line 746
                                streaks_1 = 0.0f;

#line 746
                                newest_0 = 0.0f;

#line 746
                                bubbles_1 = 0.0f;
                                break;
                            }

#line 748
                            uint _S827 = _S679 + 2U;

#line 748
                            float2 _S828 = _S817 + _S820.offsets_0[0U];

#line 748
                            OceanPixelCopy_0 copy_7 = OceanPixelCopyAt_0(_S827, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S828, dx_3, dy_3, _S818, _S819);

                            float4 _S829 = _S820.weights_0[0U] * copy_7.slopes_0;

#line 749
                            float tileDxz_6;
                            float4 _S830 = OceanTileSlopes_0(copy_7.displacement_0.xyz, float2(_S820.gradientsX_0[0U], _S820.gradientsZ_0[0U]), tileDxz_6);

#line 750
                            float4 slopes_9 = slopes_3 + (_S829 + _S830);
                            float dxz_9 = dxz_3 + (_S820.weights_0[0U] * copy_7.dxz_0 + tileDxz_6);
                            float _S831 = _S820.weights_0[0U] * _S820.weights_0[0U];

#line 752
                            float3 covariance_9 = covariance_2 + _S831 * copy_7.covariance_0;
                            float4 slopesAcross_6 = slopesAcross_0 + _S820.weights_0[0U] * copy_7.across_3;


                            if(!_S821)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 2U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_12 = float2(copy_7.slopes_0.z + copy_7.slopes_0.w, copy_7.displacement_0.w);
                                if(_S821)
                                {
                                    float4 longer_7 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S828, dx_3, dy_3);
                                    float _S832 = longer_7.x + longer_7.y;

#line 762
                                    float2 _S833 = divergence_12 - float2(_S832, longer_7.w);

#line 762
                                    divergence_12 = _S833;
                                    divergence_12[int(1)] = divergence_12[int(1)] - 2.0f * _S832 * _S833.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S820.weights_0[0U] * divergence_12.x, _S831 * max(divergence_12.y - divergence_12.x * divergence_12.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S821)
                            {



                                float2 at_18 = raggedTexels_0 / _S816[2U] + _S820.offsets_0[0U];

                                bool _S834 = 2U == _S680;

#line 774
                                if(_S834)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826).w, gSetGlobalTextures_gTextures_0[_S827].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, _S825, _S826).w);

#line 774
                                }

#line 781
                                float divergence_13 = blurred_0.x + blurred_0.y;
                                float _S835 = max(blurred_0.w - divergence_13 * divergence_13, 0.0f);

#line 782
                                float _S836 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_6 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S835);


                                if(_S834)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18 + _S824, _S825, _S826).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S837 = at_18 + _S824;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S837, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S837, _S825, _S826).w);

#line 786
                                }

#line 792
                                float front_6 = whitecap_6 * (1.0f - OceanWhitecaps_0(_S836, OceanJacobian_0(beyond_1), _S835));

                                float4 plain_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3, dy_3);

                                float fresh_6 = plain_6.z;
                                float2 spread_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S640 * 2.0f, dy_3 + _S822 * 2.0f).xy;
                                float old_6 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S640 * 6.0f, dy_3 + _S822 * 6.0f).w;

#line 804
                                float _S838 = plain_6.x - fresh_6;

#line 804
                                float _S839 = 1.0f - _S678;

#line 804
                                float wake_6 = fresh_6 + _S838 * _S839;
                                float _S840 = _S831 * (1.0f - (1.0f - (front_6 + 0.69999998807907104f * (whitecap_6 - front_6))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_6));
                                float _S841 = spread_7.y;

#line 806
                                float _S842 = _S831 * saturate(0.30000001192092896f * wake_6 + _S839 * (_S841 + old_6));
                                float _S843 = _S831 * saturate(_S678 * (_S838 + _S841 + old_6));
                                float _S844 = _S831 * max(whitecap_6, fresh_6);

                                float _S845 = spread_7.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_18, dx_3 + _S638 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S845;

#line 811
                                }

                                float _S846 = _S831 * max(whitecap_6 * whitecap_6, under_3 * under_3);

#line 813
                                dense_1 = _S840;

#line 813
                                lace_1 = _S842;

#line 813
                                streaks_1 = _S843;

#line 813
                                newest_0 = _S844;

#line 813
                                bubbles_1 = _S846;

#line 767
                            }
                            else
                            {

#line 767
                                dense_1 = 0.0f;

#line 767
                                lace_1 = 0.0f;

#line 767
                                streaks_1 = 0.0f;

#line 767
                                newest_0 = 0.0f;

#line 767
                                bubbles_1 = 0.0f;

#line 767
                            }

#line 767
                            slopes_3 = slopes_9;

#line 767
                            dxz_3 = dxz_9;

#line 767
                            covariance_2 = covariance_9;

#line 767
                            slopesAcross_0 = slopesAcross_6;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S847 = _S656;


                            if((_S656[1U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            uint _S848 = _S679 + 2U;

#line 748
                            float2 _S849 = _S817 + _S820.offsets_0[1U];

#line 748
                            OceanPixelCopy_0 copy_8 = OceanPixelCopyAt_0(_S848, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S849, dx_3, dy_3, _S818, _S819);

                            float4 _S850 = _S847[1U] * copy_8.slopes_0;

#line 749
                            float tileDxz_7;
                            float4 _S851 = OceanTileSlopes_0(copy_8.displacement_0.xyz, float2(_S820.gradientsX_0[1U], _S820.gradientsZ_0[1U]), tileDxz_7);

#line 750
                            float4 slopes_10 = slopes_3 + (_S850 + _S851);
                            float dxz_10 = dxz_3 + (_S847[1U] * copy_8.dxz_0 + tileDxz_7);
                            float _S852 = _S847[1U] * _S847[1U];

#line 752
                            float3 covariance_10 = covariance_2 + _S852 * copy_8.covariance_0;
                            float4 slopesAcross_7 = slopesAcross_0 + _S847[1U] * copy_8.across_3;


                            if(!_S821)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 2U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_14 = float2(copy_8.slopes_0.z + copy_8.slopes_0.w, copy_8.displacement_0.w);
                                if(_S821)
                                {
                                    float4 longer_8 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S849, dx_3, dy_3);
                                    float _S853 = longer_8.x + longer_8.y;

#line 762
                                    float2 _S854 = divergence_14 - float2(_S853, longer_8.w);

#line 762
                                    divergence_14 = _S854;
                                    divergence_14[int(1)] = divergence_14[int(1)] - 2.0f * _S853 * _S854.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S847[1U] * divergence_14.x, _S852 * max(divergence_14.y - divergence_14.x * divergence_14.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S821)
                            {



                                float2 at_19 = raggedTexels_0 / _S816[2U] + _S820.offsets_0[1U];

                                bool _S855 = 2U == _S680;

#line 774
                                if(_S855)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826).w, gSetGlobalTextures_gTextures_0[_S848].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, _S825, _S826).w);

#line 774
                                }

#line 781
                                float divergence_15 = blurred_0.x + blurred_0.y;
                                float _S856 = max(blurred_0.w - divergence_15 * divergence_15, 0.0f);

#line 782
                                float _S857 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_7 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S856);


                                if(_S855)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19 + _S824, _S825, _S826).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S858 = at_19 + _S824;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S858, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S858, _S825, _S826).w);

#line 786
                                }

#line 792
                                float front_7 = whitecap_7 * (1.0f - OceanWhitecaps_0(_S857, OceanJacobian_0(beyond_1), _S856));

                                float4 plain_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3, dy_3);

                                float fresh_7 = plain_7.z;
                                float2 spread_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S640 * 2.0f, dy_3 + _S822 * 2.0f).xy;
                                float old_7 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S640 * 6.0f, dy_3 + _S822 * 6.0f).w;

#line 804
                                float _S859 = plain_7.x - fresh_7;

#line 804
                                float _S860 = 1.0f - _S678;

#line 804
                                float wake_7 = fresh_7 + _S859 * _S860;
                                float dense_6 = dense_1 + _S852 * (1.0f - (1.0f - (front_7 + 0.69999998807907104f * (whitecap_7 - front_7))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_7));
                                float _S861 = spread_8.y;

#line 806
                                float lace_6 = lace_1 + _S852 * saturate(0.30000001192092896f * wake_7 + _S860 * (_S861 + old_7));
                                float streaks_6 = streaks_1 + _S852 * saturate(_S678 * (_S859 + _S861 + old_7));
                                float newest_5 = newest_0 + _S852 * max(whitecap_7, fresh_7);

                                float _S862 = spread_8.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_19, dx_3 + _S638 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S862;

#line 811
                                }

                                float bubbles_6 = bubbles_1 + _S852 * max(whitecap_7 * whitecap_7, under_3 * under_3);

#line 813
                                dense_1 = dense_6;

#line 813
                                lace_1 = lace_6;

#line 813
                                streaks_1 = streaks_6;

#line 813
                                newest_0 = newest_5;

#line 813
                                bubbles_1 = bubbles_6;

#line 767
                            }

#line 767
                            slopes_3 = slopes_10;

#line 767
                            dxz_3 = dxz_10;

#line 767
                            covariance_2 = covariance_10;

#line 767
                            slopesAcross_0 = slopesAcross_7;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S863 = _S656;


                            if((_S656[2U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            uint _S864 = _S679 + 2U;

#line 748
                            float2 _S865 = _S817 + _S820.offsets_0[2U];

#line 748
                            OceanPixelCopy_0 copy_9 = OceanPixelCopyAt_0(_S864, 2U, gSetGlobalSamplers_gSamplers_0[2U], _S865, dx_3, dy_3, _S818, _S819);

                            float4 _S866 = _S863[2U] * copy_9.slopes_0;

#line 749
                            float tileDxz_8;
                            float4 _S867 = OceanTileSlopes_0(copy_9.displacement_0.xyz, float2(_S820.gradientsX_0[2U], _S820.gradientsZ_0[2U]), tileDxz_8);

#line 750
                            float4 slopes_11 = slopes_3 + (_S866 + _S867);
                            float dxz_11 = dxz_3 + (_S863[2U] * copy_9.dxz_0 + tileDxz_8);
                            float _S868 = _S863[2U] * _S863[2U];

#line 752
                            float3 covariance_11 = covariance_2 + _S868 * copy_9.covariance_0;
                            float4 slopesAcross_8 = slopesAcross_0 + _S863[2U] * copy_9.across_3;


                            if(!_S821)
                            {

#line 756
                                _S644 = true;

#line 756
                            }
                            else
                            {

#line 756
                                _S644 = 2U == _S680;

#line 756
                            }

#line 756
                            if(_S644)
                            {
                                float2 divergence_16 = float2(copy_9.slopes_0.z + copy_9.slopes_0.w, copy_9.displacement_0.w);
                                if(_S821)
                                {
                                    float4 longer_9 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S865, dx_3, dy_3);
                                    float _S869 = longer_9.x + longer_9.y;

#line 762
                                    float2 _S870 = divergence_16 - float2(_S869, longer_9.w);

#line 762
                                    divergence_16 = _S870;
                                    divergence_16[int(1)] = divergence_16[int(1)] - 2.0f * _S869 * _S870.x;

#line 759
                                }

#line 759
                                shorter_0 = shorter_0 + float2(_S863[2U] * divergence_16.x, _S868 * max(divergence_16.y - divergence_16.x * divergence_16.x, 0.0f));

#line 756
                            }

#line 767
                            if(_S821)
                            {



                                float2 at_20 = raggedTexels_0 / _S816[2U] + _S820.offsets_0[2U];

                                bool _S871 = 2U == _S680;

#line 774
                                if(_S871)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826).w, gSetGlobalTextures_gTextures_0[_S864].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, _S825, _S826).w);

#line 774
                                }

#line 781
                                float divergence_17 = blurred_0.x + blurred_0.y;
                                float _S872 = max(blurred_0.w - divergence_17 * divergence_17, 0.0f);

#line 782
                                float _S873 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_8 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S872);


                                if(_S871)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20 + _S824, _S825, _S826).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S874 = at_20 + _S824;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[136U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S874, _S825, _S826).zw, gSetGlobalTextures_gTextures_0[140U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S874, _S825, _S826).w);

#line 786
                                }

#line 792
                                float front_8 = whitecap_8 * (1.0f - OceanWhitecaps_0(_S873, OceanJacobian_0(beyond_1), _S872));

                                float4 plain_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3, dy_3);

                                float fresh_8 = plain_8.z;
                                float2 spread_9 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S640 * 2.0f, dy_3 + _S822 * 2.0f).xy;
                                float old_8 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S640 * 6.0f, dy_3 + _S822 * 6.0f).w;

#line 804
                                float _S875 = plain_8.x - fresh_8;

#line 804
                                float _S876 = 1.0f - _S678;

#line 804
                                float wake_8 = fresh_8 + _S875 * _S876;
                                float dense_7 = dense_1 + _S868 * (1.0f - (1.0f - (front_8 + 0.69999998807907104f * (whitecap_8 - front_8))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_8));
                                float _S877 = spread_9.y;

#line 806
                                float lace_7 = lace_1 + _S868 * saturate(0.30000001192092896f * wake_8 + _S876 * (_S877 + old_8));
                                float streaks_7 = streaks_1 + _S868 * saturate(_S678 * (_S875 + _S877 + old_8));
                                float newest_6 = newest_0 + _S868 * max(whitecap_8, fresh_8);

                                float _S878 = spread_9.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[145U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_20, dx_3 + _S638 * 2.0f, dy_3 + acrossStill_2 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S878;

#line 811
                                }

                                float bubbles_7 = bubbles_1 + _S868 * max(whitecap_8 * whitecap_8, under_3 * under_3);

#line 813
                                dense_1 = dense_7;

#line 813
                                lace_1 = lace_7;

#line 813
                                streaks_1 = streaks_7;

#line 813
                                newest_0 = newest_6;

#line 813
                                bubbles_1 = bubbles_7;

#line 767
                            }

#line 767
                            slopes_3 = slopes_11;

#line 767
                            dxz_3 = dxz_11;

#line 767
                            covariance_2 = covariance_11;

#line 767
                            slopesAcross_0 = slopesAcross_8;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    break;
                }

#line 743
                _S657 = _S651 * (1.0f - dense_1);

#line 743
                _S658 = _S652 * (1.0f - lace_1);

#line 743
                _S659 = _S653 * (1.0f - streaks_1);

#line 743
                _S660 = _S654 * (1.0f - newest_0);

#line 743
                _S661 = _S655 * (1.0f - bubbles_1);

#line 699
                break;
            }

#line 699
            break;
        }

#line 699
        for(;;)
        {

#line 699
            for(;;)
            {

#line 699
                float4 _S879 = _S635;


                float2 _S880 = place_6 / _S635[3U];
                float2 dx_4 = _S636 / _S635[3U];
                float2 dy_4 = _S637 / _S635[3U];

#line 710
                float wide_4 = sqrt(max(dot(dx_4, dx_4), dot(dy_4, dy_4))) * 256.0f;
                float _S881 = saturate(wide_4 - 1.0f);
                float _S882 = saturate(2.0f - 2.0f * wide_4);


                OceanTiles_0 _S883 = OceanTilesAt_0(place_6, 3U, _S635[3U]);

#line 715
                bool _S884 = OceanBreaks_0(frameIndex_4, int(0), 3U);

#line 726
                float2 acrossStill_3 = _S639 / 256.0f;

#line 731
                float2 _S885 = acrossStill_3 / _S641;

#line 731
                float4 _S886 = _S642;

                float2 _S887 = wind_2 * (0.62831854820251465f * _S642[3U] * _S642[3U] / (9.8100004196166992f * _S635[3U]));



                if(_S884)
                {

#line 737
                    raggedTexels_0 = raggedTexels_1 + (OceanFoamRaggedTexels_0(place_6, _S879[3U] / 256.0f, 3U) - wind_2 * (_S668[int(0)].breakLead_0 * _S886[3U]));

#line 737
                }
                else
                {

#line 737
                    raggedTexels_0 = raggedTexels_1;

#line 737
                }


                float2 _S888 = dx_4 * max(1.0f, 0.00390625f / max(length(dx_4), 9.999999960041972e-13f));
                float2 _S889 = dy_4 * max(1.0f, 0.00390625f / max(length(dy_4), 9.999999960041972e-13f));

#line 741
                for(;;)
                {

#line 741
                    for(;;)
                    {
                        for(;;)
                        {

#line 743
                            _S662 = _S883.weights_0;


                            if((_S883.weights_0[0U]) <= 0.0f)
                            {

#line 746
                                dense_1 = 0.0f;

#line 746
                                lace_1 = 0.0f;

#line 746
                                streaks_1 = 0.0f;

#line 746
                                newest_0 = 0.0f;

#line 746
                                bubbles_1 = 0.0f;
                                break;
                            }

#line 748
                            uint _S890 = _S679 + 3U;

#line 748
                            OceanPixelCopy_0 copy_10 = OceanPixelCopyAt_0(_S890, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S880 + _S883.offsets_0[0U], dx_4, dy_4, _S881, _S882);

                            float4 _S891 = _S883.weights_0[0U] * copy_10.slopes_0;

#line 749
                            float tileDxz_9;
                            float4 _S892 = OceanTileSlopes_0(copy_10.displacement_0.xyz, float2(_S883.gradientsX_0[0U], _S883.gradientsZ_0[0U]), tileDxz_9);

#line 750
                            float4 slopes_12 = slopes_3 + (_S891 + _S892);
                            float dxz_12 = dxz_3 + (_S883.weights_0[0U] * copy_10.dxz_0 + tileDxz_9);
                            float _S893 = _S883.weights_0[0U] * _S883.weights_0[0U];

#line 752
                            float3 covariance_12 = covariance_2 + _S893 * copy_10.covariance_0;
                            float4 slopesAcross_9 = slopesAcross_0 + _S883.weights_0[0U] * copy_10.across_3;

#line 767
                            if(_S884)
                            {



                                float2 at_21 = raggedTexels_0 / _S879[3U] + _S883.offsets_0[0U];

                                bool _S894 = 3U == _S680;

#line 774
                                if(_S894)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889).w, gSetGlobalTextures_gTextures_0[_S890].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, _S888, _S889).w);

#line 774
                                }

#line 781
                                float divergence_18 = blurred_0.x + blurred_0.y;
                                float _S895 = max(blurred_0.w - divergence_18 * divergence_18, 0.0f);

#line 782
                                float _S896 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_9 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S895);


                                if(_S894)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21 + _S887, _S888, _S889).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S897 = at_21 + _S887;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S897, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S897, _S888, _S889).w);

#line 786
                                }

#line 792
                                float front_9 = whitecap_9 * (1.0f - OceanWhitecaps_0(_S896, OceanJacobian_0(beyond_1), _S895));

                                float4 plain_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4, dy_4);

                                float fresh_9 = plain_9.z;
                                float2 spread_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S640 * 2.0f, dy_4 + _S885 * 2.0f).xy;
                                float old_9 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S640 * 6.0f, dy_4 + _S885 * 6.0f).w;

#line 804
                                float _S898 = plain_9.x - fresh_9;

#line 804
                                float _S899 = 1.0f - _S678;

#line 804
                                float wake_9 = fresh_9 + _S898 * _S899;
                                float _S900 = _S893 * (1.0f - (1.0f - (front_9 + 0.69999998807907104f * (whitecap_9 - front_9))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_9));
                                float _S901 = spread_10.y;

#line 806
                                float _S902 = _S893 * saturate(0.30000001192092896f * wake_9 + _S899 * (_S901 + old_9));
                                float _S903 = _S893 * saturate(_S678 * (_S898 + _S901 + old_9));
                                float _S904 = _S893 * max(whitecap_9, fresh_9);

                                float _S905 = spread_10.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_21, dx_4 + _S638 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S905;

#line 811
                                }

                                float _S906 = _S893 * max(whitecap_9 * whitecap_9, under_3 * under_3);

#line 813
                                dense_1 = _S900;

#line 813
                                lace_1 = _S902;

#line 813
                                streaks_1 = _S903;

#line 813
                                newest_0 = _S904;

#line 813
                                bubbles_1 = _S906;

#line 767
                            }
                            else
                            {

#line 767
                                dense_1 = 0.0f;

#line 767
                                lace_1 = 0.0f;

#line 767
                                streaks_1 = 0.0f;

#line 767
                                newest_0 = 0.0f;

#line 767
                                bubbles_1 = 0.0f;

#line 767
                            }

#line 767
                            slopes_3 = slopes_12;

#line 767
                            dxz_3 = dxz_12;

#line 767
                            covariance_2 = covariance_12;

#line 767
                            slopesAcross_0 = slopesAcross_9;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S907 = _S662;


                            if((_S662[1U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            uint _S908 = _S679 + 3U;

#line 748
                            OceanPixelCopy_0 copy_11 = OceanPixelCopyAt_0(_S908, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S880 + _S883.offsets_0[1U], dx_4, dy_4, _S881, _S882);

                            float4 _S909 = _S907[1U] * copy_11.slopes_0;

#line 749
                            float tileDxz_10;
                            float4 _S910 = OceanTileSlopes_0(copy_11.displacement_0.xyz, float2(_S883.gradientsX_0[1U], _S883.gradientsZ_0[1U]), tileDxz_10);

#line 750
                            float4 slopes_13 = slopes_3 + (_S909 + _S910);
                            float dxz_13 = dxz_3 + (_S907[1U] * copy_11.dxz_0 + tileDxz_10);
                            float _S911 = _S907[1U] * _S907[1U];

#line 752
                            float3 covariance_13 = covariance_2 + _S911 * copy_11.covariance_0;
                            float4 slopesAcross_10 = slopesAcross_0 + _S907[1U] * copy_11.across_3;

#line 767
                            if(_S884)
                            {



                                float2 at_22 = raggedTexels_0 / _S879[3U] + _S883.offsets_0[1U];

                                bool _S912 = 3U == _S680;

#line 774
                                if(_S912)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889).w, gSetGlobalTextures_gTextures_0[_S908].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, _S888, _S889).w);

#line 774
                                }

#line 781
                                float divergence_19 = blurred_0.x + blurred_0.y;
                                float _S913 = max(blurred_0.w - divergence_19 * divergence_19, 0.0f);

#line 782
                                float _S914 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_10 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S913);


                                if(_S912)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22 + _S887, _S888, _S889).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S915 = at_22 + _S887;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S915, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S915, _S888, _S889).w);

#line 786
                                }

#line 792
                                float front_10 = whitecap_10 * (1.0f - OceanWhitecaps_0(_S914, OceanJacobian_0(beyond_1), _S913));

                                float4 plain_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4, dy_4);

                                float fresh_10 = plain_10.z;
                                float2 spread_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S640 * 2.0f, dy_4 + _S885 * 2.0f).xy;
                                float old_10 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S640 * 6.0f, dy_4 + _S885 * 6.0f).w;

#line 804
                                float _S916 = plain_10.x - fresh_10;

#line 804
                                float _S917 = 1.0f - _S678;

#line 804
                                float wake_10 = fresh_10 + _S916 * _S917;
                                float dense_8 = dense_1 + _S911 * (1.0f - (1.0f - (front_10 + 0.69999998807907104f * (whitecap_10 - front_10))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_10));
                                float _S918 = spread_11.y;

#line 806
                                float lace_8 = lace_1 + _S911 * saturate(0.30000001192092896f * wake_10 + _S917 * (_S918 + old_10));
                                float streaks_8 = streaks_1 + _S911 * saturate(_S678 * (_S916 + _S918 + old_10));
                                float newest_7 = newest_0 + _S911 * max(whitecap_10, fresh_10);

                                float _S919 = spread_11.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_22, dx_4 + _S638 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S919;

#line 811
                                }

                                float bubbles_8 = bubbles_1 + _S911 * max(whitecap_10 * whitecap_10, under_3 * under_3);

#line 813
                                dense_1 = dense_8;

#line 813
                                lace_1 = lace_8;

#line 813
                                streaks_1 = streaks_8;

#line 813
                                newest_0 = newest_7;

#line 813
                                bubbles_1 = bubbles_8;

#line 767
                            }

#line 767
                            slopes_3 = slopes_13;

#line 767
                            dxz_3 = dxz_13;

#line 767
                            covariance_2 = covariance_13;

#line 767
                            slopesAcross_0 = slopesAcross_10;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    for(;;)
                    {

#line 743
                        for(;;)
                        {

#line 743
                            float3 _S920 = _S662;


                            if((_S662[2U]) <= 0.0f)
                            {

#line 747
                                break;
                            }

#line 748
                            uint _S921 = _S679 + 3U;

#line 748
                            OceanPixelCopy_0 copy_12 = OceanPixelCopyAt_0(_S921, 3U, gSetGlobalSamplers_gSamplers_0[2U], _S880 + _S883.offsets_0[2U], dx_4, dy_4, _S881, _S882);

                            float4 _S922 = _S920[2U] * copy_12.slopes_0;

#line 749
                            float tileDxz_11;
                            float4 _S923 = OceanTileSlopes_0(copy_12.displacement_0.xyz, float2(_S883.gradientsX_0[2U], _S883.gradientsZ_0[2U]), tileDxz_11);

#line 750
                            float4 slopes_14 = slopes_3 + (_S922 + _S923);
                            float dxz_14 = dxz_3 + (_S920[2U] * copy_12.dxz_0 + tileDxz_11);
                            float _S924 = _S920[2U] * _S920[2U];

#line 752
                            float3 covariance_14 = covariance_2 + _S924 * copy_12.covariance_0;
                            float4 slopesAcross_11 = slopesAcross_0 + _S920[2U] * copy_12.across_3;

#line 767
                            if(_S884)
                            {



                                float2 at_23 = raggedTexels_0 / _S879[3U] + _S883.offsets_0[2U];

                                bool _S925 = 3U == _S680;

#line 774
                                if(_S925)
                                {

#line 774
                                    blurred_0 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889);

#line 774
                                }
                                else
                                {

#line 774
                                    blurred_0 = float4(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889).w, gSetGlobalTextures_gTextures_0[_S921].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, _S888, _S889).w);

#line 774
                                }

#line 781
                                float divergence_20 = blurred_0.x + blurred_0.y;
                                float _S926 = max(blurred_0.w - divergence_20 * divergence_20, 0.0f);

#line 782
                                float _S927 = _S668[int(0)].whitecapThreshold_0;
                                float whitecap_11 = OceanWhitecaps_0(_S668[int(0)].whitecapThreshold_0, OceanJacobian_0(blurred_0.xyz), _S926);


                                if(_S925)
                                {

#line 786
                                    beyond_1 = gSetGlobalTextures_gTextures_0[142U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23 + _S887, _S888, _S889).xyz;

#line 786
                                }
                                else
                                {

                                    float2 _S928 = at_23 + _S887;

#line 790
                                    beyond_1 = float3(gSetGlobalTextures_gTextures_0[137U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S928, _S888, _S889).zw, gSetGlobalTextures_gTextures_0[141U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], _S928, _S888, _S889).w);

#line 786
                                }

#line 792
                                float front_11 = whitecap_11 * (1.0f - OceanWhitecaps_0(_S927, OceanJacobian_0(beyond_1), _S926));

                                float4 plain_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4, dy_4);

                                float fresh_11 = plain_11.z;
                                float2 spread_12 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S640 * 2.0f, dy_4 + _S885 * 2.0f).xy;
                                float old_11 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S640 * 6.0f, dy_4 + _S885 * 6.0f).w;

#line 804
                                float _S929 = plain_11.x - fresh_11;

#line 804
                                float _S930 = 1.0f - _S678;

#line 804
                                float wake_11 = fresh_11 + _S929 * _S930;
                                float dense_9 = dense_1 + _S924 * (1.0f - (1.0f - (front_11 + 0.69999998807907104f * (whitecap_11 - front_11))) * (1.0f - 0.69999998807907104f * saturate(_S668[int(0)].foamTrails_0) * wake_11));
                                float _S931 = spread_12.y;

#line 806
                                float lace_9 = lace_1 + _S924 * saturate(0.30000001192092896f * wake_11 + _S930 * (_S931 + old_11));
                                float streaks_9 = streaks_1 + _S924 * saturate(_S678 * (_S929 + _S931 + old_11));
                                float newest_8 = newest_0 + _S924 * max(whitecap_11, fresh_11);

                                float _S932 = spread_12.x;
                                if(_S678 > 0.0f)
                                {

#line 811
                                    under_3 = gSetGlobalTextures_gTextures_0[146U].SampleGrad(gSetGlobalSamplers_gSamplers_0[2U], at_23, dx_4 + _S638 * 2.0f, dy_4 + acrossStill_3 * 2.0f).x;

#line 811
                                }
                                else
                                {

#line 811
                                    under_3 = _S932;

#line 811
                                }

                                float bubbles_9 = bubbles_1 + _S924 * max(whitecap_11 * whitecap_11, under_3 * under_3);

#line 813
                                dense_1 = dense_9;

#line 813
                                lace_1 = lace_9;

#line 813
                                streaks_1 = streaks_9;

#line 813
                                newest_0 = newest_8;

#line 813
                                bubbles_1 = bubbles_9;

#line 767
                            }

#line 767
                            slopesAcross_0 = slopesAcross_11;

#line 767
                            covariance_2 = covariance_14;

#line 767
                            slopes_3 = slopes_14;

#line 767
                            dxz_3 = dxz_14;

#line 743
                            break;
                        }

#line 743
                        break;
                    }

#line 743
                    break;
                }

#line 743
                _S663 = _S657 * (1.0f - dense_1);

#line 743
                _S664 = _S658 * (1.0f - lace_1);

#line 743
                _S665 = _S659 * (1.0f - streaks_1);

#line 743
                _S666 = _S660 * (1.0f - newest_0);

#line 743
                _S667 = _S661 * (1.0f - bubbles_1);

#line 699
                break;
            }

#line 699
            break;
        }

#line 699
        break;
    }

#line 825
    float2 _S933 = slopesAcross_0.xz;

#line 825
    float2 _S934 = slopesAcross_0.yw;

#line 824
    float3 covariance_15 = covariance_2 + float3(dot(_S933, _S933), dot(_S934, _S934), slopesAcross_0.x * slopesAcross_0.y + slopesAcross_0.z * slopesAcross_0.w) / 12.0f;



    OceanPixel_0 pixel_5;
    float _S935 = _S671.y;

#line 829
    pixel_5.normal_22 = OceanSurfaceNormal_0(slopes_3, dxz_3, place_6, _S935);
    float4 lobe_0 = OceanLobe_0(covariance_15);
    pixel_5.roughness_8 = lobe_0.x;
    pixel_5.anisotropy_1 = lobe_0.y;
    pixel_5.along_4 = lobe_0.zw;

#line 840
    pixel_5.foam_0 = OceanFoam_0(place_6, wind_2, 6.2831854820251465f / (_S668[int(0)].whitecapWaveNumber_0 * 8.8000001907348633f), OceanFoamGathered_0(1.0f - _S663, float3(4.0f * shorter_0.x, 16.0f * float2(shorter_0.y, _S668[int(0)].shorterDivergence_0))), saturate((1.0f - _S664) * _S668[int(0)].foamTrails_0), saturate((1.0f - _S665) * _S666 * _S668[int(0)].foamTrails_0), float2(_S668[int(0)].foamTrailBlur_0, _S668[int(0)].foamTrailCurl_0), max(length(_S636), length(_S637)), _S670.timeSteps_0, _S670.timeRest_0);


    pixel_5.bubbles_0 = 1.0f - _S667;
    pixel_5.up_0 = normalize(float3(place_6.x, _S935, place_6.y));
    pixel_5.wide_0 = sqrt(max(dot(_S636, _S636), dot(_S637, _S637)));
    return pixel_5;
}


#line 7 "src/world/shaders/noise.h"
float3 NoiseHash_0(int3 p_2)
{
    uint3 _S936 = uint3(p_2) * 1664525U + 1013904223U;

#line 9
    uint3 v_6 = _S936;
    v_6[int(0)] = v_6[int(0)] + _S936.y * _S936.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    uint3 _S937 = v_6 ^ (v_6 >> 16U);

#line 13
    v_6 = _S937;
    v_6[int(0)] = v_6[int(0)] + _S937.y * _S937.z;
    v_6[int(1)] = v_6[int(1)] + v_6.z * v_6.x;
    v_6[int(2)] = v_6[int(2)] + v_6.x * v_6.y;
    return float3(v_6 >> 8U) * 5.9604644775390625e-08f;
}


#line 413 "src/gfx/shaders/ocean.slang"
float SeabedValueNoise_0(float2 p_3, out float2 gradient_4)
{
    int2 _S938 = int2(floor(p_3));
    float2 f_2 = p_3 - float2(_S938);
    float2 u_1 = f_2 * f_2 * f_2 * (f_2 * (f_2 * 6.0f - 15.0f) + 10.0f);

    float a_3 = NoiseHash_0(int3(_S938, int(0))).x;
    float b_4 = NoiseHash_0(int3(_S938 + int2(int(1), int(0)), int(0))).x;
    float c_1 = NoiseHash_0(int3(_S938 + int2(int(0), int(1)), int(0))).x;

    float _S939 = b_4 - a_3;

#line 423
    float _S940 = u_1.x;

#line 423
    float _S941 = c_1 - a_3;

#line 423
    float _S942 = u_1.y;

#line 423
    float _S943 = a_3 - b_4 - c_1 + NoiseHash_0(int3(_S938 + int2(int(1), int(1)), int(0))).x;

#line 423
    float _S944 = _S943 * _S940;

#line 423
    float value_0 = a_3 + _S939 * _S940 + _S941 * _S942 + _S944 * _S942;
    gradient_4 = 2.0f * (30.0f * f_2 * f_2 * (f_2 * (f_2 - 2.0f) + 1.0f)) * float2(_S939 + _S943 * _S942, _S941 + _S944);
    return 2.0f * value_0 - 1.0f;
}


#line 391
float3 SeabedNormal_0(float2 place_7)
{

#line 391
    StructuredBuffer<OceanData_0 > _S945 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];

#line 391
    OceanWaves_0 _S946 = _S945[int(0)].waves_0;

#line 391
    float2 across_4;


    if((_S945[int(0)].waves_0.swell_0.z) > 0.0f)
    {

#line 394
        across_4 = _S946.swell_0.xy;

#line 394
    }
    else
    {

#line 394
        across_4 = _S946.wind_0.xy;

#line 394
    }
    float4 d_9 = FirstTexCoordDerivatives_0(place_7);


    float fade_1 = saturate(1.0f - max(length(d_9.xy), length(d_9.zw)) * (exp2((gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0))) * 20.0f);
    float2 _S947 = (float2)0.0f;

#line 399
    float2 slopes_15;
    if(fade_1 > 0.0f)
    {
        float2 bendGradient_0;
        float _S948 = SeabedValueNoise_0(place_7 / 0.30000001192092896f, bendGradient_0);

#line 403
        slopes_15 = 0.0060000000521540642f * cos(62.831855773925781f * dot(place_7, across_4) + 2.0f * _S948) * fade_1 * (62.831855773925781f * across_4 + 6.6666665077209473f * bendGradient_0);

#line 400
    }
    else
    {

#line 400
        slopes_15 = _S947;

#line 400
    }

#line 409
    return OceanSurfaceNormal_0(float4(slopes_15, 0.0f, 0.0f), 0.0f, place_7, _S945[int(0)].surface_0.y);
}


#line 83 "src/gfx/shaders/texturing.slang"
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

#line 98
        return 1.0f + contrast_0 * (abs(frac(along_5 - _S950) - 0.5f) - abs(frac(along_5 + _S950) - 0.5f)) / across_5;
    }
    float2 _S951 = 0.5f * width_2;

#line 100
    float2 wave_0 = 2.0f * (abs(frac((_S949 - _S951) * 0.5f) - 0.5f) - abs(frac((_S949 + _S951) * 0.5f) - 0.5f)) / width_2;
    return 1.0f + contrast_0 * wave_0.x * wave_0.y;
}


#line 155
float4 SampleView_0(TextureView_0 view_17, float2 uv_6)
{

#line 161
    return gSetGlobalTextures_gTextures_0[view_17.textureId_0].SampleBias(gSetGlobalSamplers_gSamplers_0[view_17.samplerId_0], uv_6, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].textureLodBias_0);
}


#line 181
float4 SampleView_1(uint viewId_1, float4 texCoord01_4)
{
    TextureView_0 view_18 = gSetMaterial_gTextureViews_0.Load(viewId_1);
    return SampleView_0(view_18, ViewTexCoord_0(view_18, texCoord01_4));
}


#line 20 "src/gfx/shaders/fragment.slang"
void CutOutFragment_0()
{



    discard;



    return;
}


#line 130 "src/gfx/shaders/texturing.slang"
float3x3 TangentFrame_0(float3 normal_23, float3 alongU_0, float handedness_0, TextureView_0 view_19)
{
    float3 alongV_0 = - cross(normal_23, alongU_0) * float(sign(handedness_0));

    float _S952 = view_19.uTransform_0.x;

#line 134
    float _S953 = view_19.vTransform_0.y;

#line 134
    float _S954 = view_19.uTransform_0.y;

#line 134
    float _S955 = view_19.vTransform_0.x;

#line 134
    float det_0 = _S952 * _S953 - _S954 * _S955;

#line 134
    float3 _S956;

#line 134
    float3 alongV_1;
    if(det_0 != 0.0f)
    {
        float s_2 = float(sign(det_0));

        float3 v_7 = normalize((alongV_0 * _S952 - alongU_0 * _S954) * s_2);

#line 139
        _S956 = normalize((alongU_0 * _S953 - alongV_0 * _S955) * s_2);

#line 139
        alongV_1 = v_7;

#line 135
    }
    else
    {

#line 135
        _S956 = alongU_0;

#line 135
        alongV_1 = alongV_0;

#line 135
    }

#line 143
    return float3x3(_S956, alongV_1, normal_23);
}


#line 24
struct SurfaceDerivatives_0
{
    float3 dp1_0;
    float3 dp2_0;
    float2 duv1_0;
    float2 duv2_0;
};

SurfaceDerivatives_0 SurfaceDerivativesAt_0(float3 position_20, TextureView_0 view_20, float4 texCoord01_5)
{

#line 39
    float2 uv_7 = ViewTexCoord_0(view_20, texCoord01_5);

#line 34
    SurfaceDerivatives_0 result_14;

#line 40
    result_14.dp1_0 = ddx(position_20);
    result_14.dp2_0 = ddy(position_20);
    result_14.duv1_0 = ddx(uv_7);
    result_14.duv2_0 = ddy(uv_7);
    return result_14;
}


#line 107
float3x3 CotangentFrame_0(float3 normal_24, float3 position_21, TextureView_0 view_21, float4 texCoord01_6)
{
    SurfaceDerivatives_0 d_11 = SurfaceDerivativesAt_0(position_21, view_21, texCoord01_6);

#line 115
    float3 dp2perp_0 = cross(d_11.dp2_0, normal_24);
    float3 dp1perp_0 = cross(normal_24, d_11.dp1_0);
    float3 tangent_1 = dp2perp_0 * d_11.duv1_0.x + dp1perp_0 * d_11.duv2_0.x;
    float3 bitangent_0 = dp2perp_0 * d_11.duv1_0.y + dp1perp_0 * d_11.duv2_0.y;

#line 118
    float handedness_1;



    if((dot(cross(d_11.dp1_0, d_11.dp2_0), normal_24)) < 0.0f)
    {

#line 122
        handedness_1 = -1.0f;

#line 122
    }
    else
    {

#line 122
        handedness_1 = 1.0f;

#line 122
    }
    float invmax_0 = handedness_1 * rsqrt(max(max(dot(tangent_1, tangent_1), dot(bitangent_0, bitangent_0)), 9.99999968265522539e-21f));
    return float3x3(tangent_1 * invmax_0, bitangent_0 * invmax_0, normal_24);
}


#line 218
float3 NormalFromMap_0(uint viewId_2, float scale_5, float3 normal_25, float4 tangent_2, float3 position_22, float4 texCoord01_7, float faceSign_0)
{
    TextureView_0 normalView_1 = gSetMaterial_gTextureViews_0.Load(viewId_2);

    float2 xy_0 = SampleView_0(normalView_1, ViewTexCoord_0(normalView_1, texCoord01_7)).xy * 2.0f - 1.0f;
    if(((normalView_1.flags_1) & 1U) != 0U)
    {

#line 224
        xy_0[int(1)] = - xy_0.y;

#line 223
    }



    float3 tangentSpaceNormal_0 = float3(xy_0 * scale_5, sqrt(saturate(1.0f - dot(xy_0, xy_0))));
    float3 _S957 = tangent_2.xyz;

#line 228
    float3 alongU_1 = _S957 - normal_25 * dot(normal_25, _S957);
    float _S958 = tangent_2.w;

#line 229
    bool _S959;

#line 229
    if((abs(_S958)) > 0.5f)
    {

#line 229
        _S959 = (dot(alongU_1, alongU_1)) > (9.9999997473787516e-05f * dot(_S957, _S957));

#line 229
    }
    else
    {

#line 229
        _S959 = false;

#line 229
    }

#line 229
    if(_S959)
    {

#line 230
        return faceSign_0 * normalize(mul(tangentSpaceNormal_0, TangentFrame_0(normal_25, normalize(alongU_1), _S958, normalView_1)));
    }

#line 231
    return normalize(mul(tangentSpaceNormal_0, CotangentFrame_0(faceSign_0 * normal_25, position_22, normalView_1, texCoord01_7)));
}


#line 7 "src/gfx/shaders/debug.slang"
uint DebugView_0()
{

#line 7
    uint _S960;

    if(Skipped_0(8U))
    {

#line 9
        _S960 = 0U;

#line 9
    }
    else
    {

#line 9
        _S960 = gPushConstants_0.debugView_0;

#line 9
    }

#line 9
    return _S960;
}


#line 80
float3 DebugIndexColor_0(uint index_8)
{
    uint hash_7 = index_8 * 747796405U + 2891336453U;
    uint hash_8 = ((hash_7 >> ((hash_7 >> 28U) + 4U)) ^ hash_7) * 277803737U;
    uint hash_9 = (hash_8 >> 22U) ^ hash_8;

    float3 color_10 = 0.20000000298023224f + 0.80000001192092896f * (float3(float(hash_9 & 255U), float((hash_9 >> 8U) & 255U), float((hash_9 >> 16U) & 255U)) / 255.0f);
    return color_10 * color_10;
}


#line 453 "src/gfx/shaders/fragment.slang"
bool DebugSurfaceValue_0(uint debugView_1, float3 baseColor_0, float3 normal_26, float3 geometryNormal_0, float roughness_9, float metallic_3, float occlusion_0, uint materialId_0, float2 texCoord_0, out float3 value_1)
{

#line 465
    value_1 = (float3)0.0f;
    switch(debugView_1)
    {
    case 1U:
        {

#line 468
            value_1 = baseColor_0;

#line 468
            return true;
        }
    case 2U:
        {

#line 470
            value_1 = pow(normal_26 * 0.5f + 0.5f, (float3)2.2000000476837158f);

#line 470
            return true;
        }
    case 3U:
        {

#line 471
            value_1 = pow(geometryNormal_0 * 0.5f + 0.5f, (float3)2.2000000476837158f);

#line 471
            return true;
        }
    case 4U:
        {

#line 472
            value_1 = (float3)pow(saturate(roughness_9), 2.2000000476837158f);

#line 472
            return true;
        }
    case 5U:
        {

#line 473
            value_1 = (float3)pow(saturate(metallic_3), 2.2000000476837158f);

#line 473
            return true;
        }
    case 6U:
        {

#line 474
            value_1 = (float3)pow(saturate(occlusion_0), 2.2000000476837158f);

#line 474
            return true;
        }
    case 7U:
        {

#line 475
            value_1 = DebugIndexColor_0(materialId_0);

#line 475
            return true;
        }
    case 8U:
        {

#line 476
            value_1 = pow(float3(frac(texCoord_0), 0.0f), (float3)2.2000000476837158f);

#line 476
            return true;
        }
    default:
        {

#line 477
            return false;
        }
    }

#line 477
}


#line 70 "src/gfx/shaders/lights.slang"
static bool gLightWaterKnown_0 = false;


#line 71
static float3 gLightWaterAt_0 = (float3)0.0f;


#line 72
static float gLightWaterDepth_0 = 0.0f;


#line 72
float3 OceanSprayDisplacement_0(uint _S961, int _S962, float2 _S963, float _S964, uint _S965)
{

#line 72
    float3 displacement_2;

#line 72
    int _S966;

#line 72
    float4 _S967;

#line 72
    float _S968;

#line 72
    float3 displacement_3;

#line 72
    StructuredBuffer<OceanData_0 > _S969 = gSetModelInstances_gOceanData_0[_S961];

#line 1038 "src/gfx/shaders/ocean.slang"
    uint _S970 = 126U + _S969[_S962].parity_0 * 4U;
    float3 _S971 = (float3)0.0f;

#line 1039
    for(;;)
    {

#line 1039
        for(;;)
        {
            for(;;)
            {
                if(0U >= _S965)
                {

#line 1043
                    _S966 = int(0);

#line 1043
                    break;
                }

#line 1043
                OceanWaves_0 _S972 = _S969[_S962].waves_0;


                float _S973 = _S964 * 256.0f;

#line 1046
                float _S974 = max(log2(_S973 / _S969[_S962].waves_0.cascadeSizes_0[0U]), 0.0f);
                OceanTiles_0 _S975 = OceanTilesAt_0(_S963, 0U, _S969[_S962].waves_0.cascadeSizes_0[0U]);


                if((_S975.weights_0[0U]) > 0.0f)
                {

#line 1050
                    displacement_2 = _S975.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S972.cascadeSizes_0[0U] + _S975.offsets_0[0U], _S974).xyz;

#line 1050
                }
                else
                {

#line 1050
                    displacement_2 = _S971;

#line 1050
                }

#line 1050
                if((_S975.weights_0[1U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S975.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S972.cascadeSizes_0[0U] + _S975.offsets_0[1U], _S974).xyz;

#line 1050
                }

#line 1050
                if((_S975.weights_0[2U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S975.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S972.cascadeSizes_0[0U] + _S975.offsets_0[2U], _S974).xyz;

#line 1050
                }

#line 1049
                _S966 = int(2);

#line 1049
                _S967 = _S972.cascadeSizes_0;

#line 1049
                _S968 = _S973;

#line 1049
                break;
            }

#line 1049
            if(_S966 != int(2))
            {

#line 1049
                break;
            }

#line 1041
            _S966 = int(1);

#line 1041
            break;
        }

#line 1041
        if(_S966 != int(1))
        {

#line 1041
            displacement_2 = _S971;

#line 1041
            break;
        }

#line 1041
        for(;;)
        {

#line 1041
            for(;;)
            {
                if(1U >= _S965)
                {

#line 1043
                    _S966 = int(0);

#line 1043
                    displacement_3 = displacement_2;

#line 1043
                    break;
                }

#line 1043
                float4 _S976 = _S967;


                float _S977 = max(log2(_S968 / _S967[1U]), 0.0f);
                OceanTiles_0 _S978 = OceanTilesAt_0(_S963, 1U, _S967[1U]);


                if((_S978.weights_0[0U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S978.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S976[1U] + _S978.offsets_0[0U], _S977).xyz;

#line 1050
                }

#line 1050
                if((_S978.weights_0[1U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S978.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S976[1U] + _S978.offsets_0[1U], _S977).xyz;

#line 1050
                }

#line 1050
                if((_S978.weights_0[2U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S978.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970 + 1U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S976[1U] + _S978.offsets_0[2U], _S977).xyz;

#line 1050
                }

#line 1049
                _S966 = int(2);

#line 1049
                displacement_3 = _S971;

#line 1049
                break;
            }

#line 1049
            if(_S966 != int(2))
            {

#line 1049
                break;
            }

#line 1041
            _S966 = int(1);

#line 1041
            break;
        }

#line 1041
        if(_S966 != int(1))
        {

#line 1041
            displacement_2 = displacement_3;

#line 1041
            break;
        }

#line 1041
        for(;;)
        {

#line 1041
            for(;;)
            {
                if(2U >= _S965)
                {

#line 1043
                    _S966 = int(0);

#line 1043
                    displacement_3 = displacement_2;

#line 1043
                    break;
                }

#line 1043
                float4 _S979 = _S967;


                float _S980 = max(log2(_S968 / _S967[2U]), 0.0f);
                OceanTiles_0 _S981 = OceanTilesAt_0(_S963, 2U, _S967[2U]);


                if((_S981.weights_0[0U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S981.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S979[2U] + _S981.offsets_0[0U], _S980).xyz;

#line 1050
                }

#line 1050
                if((_S981.weights_0[1U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S981.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S979[2U] + _S981.offsets_0[1U], _S980).xyz;

#line 1050
                }

#line 1050
                if((_S981.weights_0[2U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S981.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970 + 2U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S979[2U] + _S981.offsets_0[2U], _S980).xyz;

#line 1050
                }

#line 1049
                _S966 = int(2);

#line 1049
                break;
            }

#line 1049
            if(_S966 != int(2))
            {

#line 1049
                break;
            }

#line 1041
            _S966 = int(1);

#line 1041
            break;
        }

#line 1041
        if(_S966 != int(1))
        {

#line 1041
            displacement_2 = displacement_3;

#line 1041
            break;
        }

#line 1041
        for(;;)
        {

#line 1041
            for(;;)
            {
                if(3U >= _S965)
                {

#line 1043
                    _S966 = int(0);

#line 1043
                    displacement_3 = displacement_2;

#line 1043
                    break;
                }

#line 1043
                float4 _S982 = _S967;


                float _S983 = max(log2(_S968 / _S967[3U]), 0.0f);
                OceanTiles_0 _S984 = OceanTilesAt_0(_S963, 3U, _S967[3U]);


                if((_S984.weights_0[0U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S984.weights_0[0U] * gSetGlobalTextures_gTextures_0[_S970 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S982[3U] + _S984.offsets_0[0U], _S983).xyz;

#line 1050
                }

#line 1050
                if((_S984.weights_0[1U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S984.weights_0[1U] * gSetGlobalTextures_gTextures_0[_S970 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S982[3U] + _S984.offsets_0[1U], _S983).xyz;

#line 1050
                }

#line 1050
                if((_S984.weights_0[2U]) > 0.0f)
                {

#line 1050
                    displacement_2 = displacement_2 + _S984.weights_0[2U] * gSetGlobalTextures_gTextures_0[_S970 + 3U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], _S963 / _S982[3U] + _S984.offsets_0[2U], _S983).xyz;

#line 1050
                }

#line 1049
                _S966 = int(2);

#line 1049
                break;
            }

#line 1049
            if(_S966 != int(2))
            {

#line 1049
                break;
            }

#line 1041
            _S966 = int(1);

#line 1041
            break;
        }

#line 1041
        if(_S966 != int(1))
        {

#line 1041
            displacement_2 = displacement_3;

#line 1041
            break;
        }

#line 1041
        break;
    }

#line 1053
    return displacement_2;
}


#line 1053
float OceanDepthAt_0(uint _S985, int _S986, float3 _S987, bool _S988)
{

#line 1053
    StructuredBuffer<OceanData_0 > _S989 = gSetModelInstances_gOceanData_0[_S985];

#line 1066
    float metersPerUnit_2 = gPushConstants_0.metersPerUnit_0;
    float depth_5 = (_S989[_S986].surface_0.x - _S987.y) * gPushConstants_0.metersPerUnit_0;

#line 1067
    bool _S990;
    if(_S988)
    {

#line 1068
        _S990 = (abs(depth_5)) < (_S989[_S986].seaHeight_0);

#line 1068
    }
    else
    {

#line 1068
        _S990 = false;

#line 1068
    }

#line 1068
    float depth_6;

#line 1068
    if(_S990)
    {
        float2 over_0 = _S987.xz * metersPerUnit_2;

#line 1070
        depth_6 = depth_5 + OceanSprayDisplacement_0(_S985, _S986, over_0 - OceanSprayDisplacement_0(_S985, _S986, over_0 - OceanSprayDisplacement_0(_S985, _S986, over_0, 0.0f, 2U).xz, 0.0f, 2U).xz, 0.0f, 4U).y * saturate(2.0f - 2.0f * abs(depth_5) / _S989[_S986].seaHeight_0);

#line 1068
    }
    else
    {

#line 1068
        depth_6 = depth_5;

#line 1068
    }

#line 1075
    return depth_6;
}


#line 1075
float LightWaterDepth_0(uint _S991, int _S992, float3 _S993)
{

#line 1075
    bool _S994;

#line 92 "src/gfx/shaders/lights.slang"
    if(gLightWaterKnown_0)
    {

#line 92
        _S994 = all(_S993 == gLightWaterAt_0);

#line 92
    }
    else
    {

#line 92
        _S994 = false;

#line 92
    }

#line 92
    if(_S994)
    {

#line 93
        return gLightWaterDepth_0;
    }

#line 94
    return OceanDepthAt_0(_S991, _S992, _S993, false);
}




float SurroundingIor_0(float3 position_23)
{
    if(Skipped_0(4096U))
    {

#line 103
        return 1.0f;
    }

#line 104
    uint _S995 = gPushConstants_0.frameIndex_0;

#line 104
    bool _S996;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) != 0U)
    {

#line 105
        _S996 = (LightWaterDepth_0(_S995, int(0), position_23)) > 0.0f;

#line 105
    }
    else
    {

#line 105
        _S996 = false;

#line 105
    }

#line 105
    float _S997;

#line 105
    if(_S996)
    {

#line 105
        _S997 = 1.3400000333786011f;

#line 105
    }
    else
    {

#line 105
        _S997 = 1.0f;

#line 105
    }

#line 105
    return _S997;
}


#line 89 "src/gfx/shaders/brdf.slang"
float IorToFresnel0_0(float transmittedIor_0, float incidentIor_0)
{
    float r_8 = (transmittedIor_0 - incidentIor_0) / (transmittedIor_0 + incidentIor_0);
    return r_8 * r_8;
}


#line 103
float3 DielectricFresnel0_0(float ior_0, float outsideIor_0, float3 specularColor_1, float specular_1)
{
    return min(IorToFresnel0_0(ior_0, outsideIor_0) * specularColor_1, (float3)1.0f) * specular_1;
}


#line 19 "src/gfx/shaders/shadows.slang"
static bool gShadingTransmissive_0 = false;


#line 291 "src/gfx/shaders/traced.slang"
bool TracedGlossyHere_0()
{

#line 298
    return false;
}


#line 203 "src/gfx/shaders/texturing.slang"
float3x3 SurfaceFrame_0(float3 normal_27, float4 tangent_3, float3 position_24, float4 texCoord01_8, TextureView_0 view_22, float faceSign_1)
{
    float3 _S998 = tangent_3.xyz;

#line 205
    float3 alongU_2 = _S998 - normal_27 * dot(normal_27, _S998);
    float _S999 = tangent_3.w;

#line 206
    bool _S1000;

#line 206
    if((abs(_S999)) > 0.5f)
    {

#line 206
        _S1000 = (dot(alongU_2, alongU_2)) > (9.9999997473787516e-05f * dot(_S998, _S998));

#line 206
    }
    else
    {

#line 206
        _S1000 = false;

#line 206
    }

#line 206
    if(_S1000)
    {
        float3x3 frame_2 = TangentFrame_0(normal_27, normalize(alongU_2), _S999, view_22);
        return float3x3(frame_2[int(0)], frame_2[int(1)], faceSign_1 * normal_27);
    }
    return CotangentFrame_0(faceSign_1 * normal_27, position_24, view_22, texCoord01_8);
}


#line 108 "src/gfx/shaders/brdf.slang"
float3 Fresnel0ToIor_0(float3 fresnel0_0)
{
    float3 root_1 = sqrt(fresnel0_0);
    return (1.0f + root_1) / (1.0f - root_1);
}


#line 95
float3 IorToFresnel0_1(float3 transmittedIor_1, float incidentIor_1)
{
    float3 r_9 = (transmittedIor_1 - incidentIor_1) / (transmittedIor_1 + incidentIor_1);
    return r_9 * r_9;
}


#line 115
float3 IridescenceSensitivity_0(float opd_0, float3 shift_0)
{
    float phase_0 = 6.2831854820251465f * opd_0 * 9.99999971718068537e-10f;


    float3 var_0 = float3(4.327799808e+09f, 9.304599552e+09f, 6.612100096e+09f);
    float3 xyz_0 = float3(5.48560003844900113e-13f, 4.42010008238832852e-13f, 5.24810013155518895e-13f) * sqrt(6.2831854820251465f * var_0) * cos(float3(1.681e+06f, 1.7953e+06f, 2.2084e+06f) * phase_0 + shift_0) * exp(- (phase_0 * phase_0) * var_0);
    xyz_0[int(0)] = xyz_0[int(0)] + 9.74699989231449238e-14f * sqrt(2.845152256e+10f) * cos(2.2399e+06f * phase_0 + shift_0.x) * exp(-4.528200192e+09f * phase_0 * phase_0);
    float3 _S1001 = xyz_0 / 1.06850002623559703e-07f;

#line 123
    xyz_0 = _S1001;
    return float3(dot(float3(3.2404541969299316f, -1.5371384620666504f, -0.49853140115737915f), _S1001), dot(float3(-0.96926599740982056f, 1.8760107755661011f, 0.041556000709533691f), _S1001), dot(float3(0.055643398314714432f, -0.20402589440345764f, 1.057225227355957f), _S1001));
}




float3 IridescenceFresnel_0(float outsideIor_1, float filmIor_0, float cosine_1, float thickness_0, float3 baseF0_0)
{

    float ior_1 = lerp(outsideIor_1, filmIor_0, smoothstep(0.0f, 0.029999999329447746f, thickness_0));

    float cosTheta2Sq_0 = 1.0f - outsideIor_1 / ior_1 * (outsideIor_1 / ior_1) * (1.0f - cosine_1 * cosine_1);
    if(cosTheta2Sq_0 < 0.0f)
    {

#line 137
        return (float3)1.0f;
    }

#line 138
    float cosTheta2_0 = sqrt(cosTheta2Sq_0);


    float r0_0 = IorToFresnel0_0(ior_1, outsideIor_1);
    float r12_0 = r0_0 + (1.0f - r0_0) * pow(saturate(1.0f - cosine_1), 5.0f);
    float t121_0 = 1.0f - r12_0;

#line 143
    float phi12_0;
    if(ior_1 < outsideIor_1)
    {

#line 144
        phi12_0 = 3.1415927410125732f;

#line 144
    }
    else
    {

#line 144
        phi12_0 = 0.0f;

#line 144
    }



    float3 _S1002 = (float3)0.0f;

#line 148
    float3 _S1003 = (float3)0.99989998340606689f;

#line 148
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

#line 160
    uint m_0 = 1U;

#line 160
    float3 cm_0 = _S1008;

#line 160
    float3 result_15 = _S1007;
    for(;;)
    {

#line 161
        if(m_0 <= 2U)
        {
        }
        else
        {

#line 161
            break;
        }
        float3 cm_1 = cm_0 * _S1006;
        float _S1009 = float(m_0);

#line 164
        float3 result_16 = result_15 + cm_1 * 2.0f * IridescenceSensitivity_0(_S1009 * _S1004, _S1009 * _S1005);

#line 161
        m_0 = m_0 + 1U;

#line 161
        cm_0 = cm_1;

#line 161
        result_15 = result_16;

#line 161
    }

#line 166
    return max(result_15, _S1002);
}


#line 8 "src/gfx/shaders/transmission.slang"
float3 VolumeAttenuation_0(float3 attenuationColor_1, float attenuationDistance_0, float thickness_1)
{

#line 8
    float3 _S1010;

    if(attenuationDistance_0 > 0.0f)
    {

#line 10
        _S1010 = pow(attenuationColor_1, (float3)(thickness_1 / attenuationDistance_0));

#line 10
    }
    else
    {

#line 10
        _S1010 = (float3)1.0f;

#line 10
    }

#line 10
    return _S1010;
}


#line 366 "src/gfx/shaders/fragment.slang"
float3 ScatterPosition_0(uint _S1011, uint _S1012, float2 _S1013, float _S1014)
{

#line 110 "src/gfx/shaders/scatter.slang"
    float4 position_25 = mul(gSetView_gViewData_0[_S1011][_S1012].inverseViewProjection_1, float4((_S1013 + 0.5f - gSetView_gViewData_0[_S1011][_S1012].viewport_0.xy) / gSetView_gViewData_0[_S1011][_S1012].viewport_0.zw * 2.0f - 1.0f, _S1014, 1.0f));
    return position_25.xyz / position_25.w;
}



float ScatterThickness_0(float2 pixel_6, uint viewId_3, float3 position_26)
{
    float depth_7 = gSetGlobalTextures_gTextures_0[8U].Load(int3(int2(pixel_6), int(0))).x;
    if(depth_7 <= 0.0f)
    {

#line 120
        return -1.0f;
    }
    return distance(position_26, ScatterPosition_0(gPushConstants_0.frameIndex_0, viewId_3, floor(pixel_6), depth_7));
}


#line 223 "src/gfx/shaders/brdf.slang"
float SheenAlbedo_0(float cosine_2, float roughness_10)
{
    float2 at_24 = saturate(float2(cosine_2, roughness_10)) * 11.0f;
    uint2 _S1015 = min(uint2(at_24), uint2(10U, 10U));
    float2 t_4 = at_24 - float2(_S1015);
    uint _S1016 = _S1015.y;

#line 228
    uint _S1017 = _S1015.x;

#line 228
    uint _S1018 = _S1016 * 12U + _S1017;

#line 228
    float _S1019 = t_4.x;
    uint _S1020 = (_S1016 + 1U) * 12U + _S1017;
    return lerp(lerp(kSheenAlbedo_0[_S1018], kSheenAlbedo_0[_S1018 + 1U], _S1019), lerp(kSheenAlbedo_0[_S1020], kSheenAlbedo_0[_S1020 + 1U], _S1019), t_4.y);
}


#line 12 "src/gfx/shaders/lights.slang"
bool ClusterLights_0(float3 position_27, out uint first_6, out uint count_4)
{
    uint frameIndex_5 = gPushConstants_0.frameIndex_0;
    uint viewId_4 = gShadingViewId_0;
    ClusterView_0 cluster_0 = gSetModelInstances_gClusterViews_0[gPushConstants_0.frameIndex_0].Load(gShadingViewId_0);
    first_6 = 0U;
    count_4 = gPushConstants_0.lightCount_0;
    if((cluster_0.enabled_0) == 0U)
    {

#line 20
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


#line 269
float LightFalloff_0(LightData_0 light_9, float3 position_28, out float3 toLight_5)
{

#line 269
    float attenuation_2;


    if((light_9.type_0) == 0U)
    {
        toLight_5 = - light_9.direction_0.xyz;

#line 274
        attenuation_2 = 1.0f;

#line 272
    }
    else
    {



        float3 offset_6 = light_9.positionRange_0.xyz - position_28;
        float _S1022 = max(dot(offset_6, offset_6), 9.99999993922529029e-09f);
        toLight_5 = offset_6 * rsqrt(_S1022);



        float attenuation_3 = 1.0f / max(_S1022 * gPushConstants_0.metersPerUnit_0 * gPushConstants_0.metersPerUnit_0, 1.00000001335143196e-10f);
        float _S1023 = light_9.positionRange_0.w;

#line 285
        if(_S1023 > 0.0f)
        {
            float ratio_1 = sqrt(_S1022) / _S1023;
            float window_1 = saturate(1.0f - ratio_1 * ratio_1 * ratio_1 * ratio_1);

#line 288
            attenuation_2 = attenuation_3 * (window_1 * window_1);

#line 285
        }
        else
        {

#line 285
            attenuation_2 = attenuation_3;

#line 285
        }

#line 291
        if((light_9.type_0) == 2U)
        {
            float cone_1 = saturate(dot(light_9.direction_0.xyz, - toLight_5) * light_9.spotScale_0 + light_9.spotOffset_0);

#line 293
            attenuation_2 = attenuation_2 * (cone_1 * cone_1);

#line 291
        }

#line 272
    }

#line 297
    if(attenuation_2 > 0.0f)
    {

#line 297
        attenuation_2 = attenuation_2 * LightFog_0(light_9, position_28, toLight_5) * LightClouds_0(light_9, position_28, toLight_5);

#line 297
    }
    else
    {

#line 297
        attenuation_2 = 0.0f;

#line 297
    }

#line 297
    return attenuation_2;
}


#line 1913 "src/gfx/shaders/ocean.slang"
float OceanLightDepth_0(float4 shape_0, float slice_0, uint sliceCount_0)
{
    float share_11 = slice_0 / float(sliceCount_0 - 1U);
    return lerp(shape_0.z, shape_0.w, share_11 * share_11);
}


#line 187 "src/gfx/shaders/lights.slang"
float OceanLightLevelHeld_0(uint _S1024, int _S1025, uint _S1026, uint _S1027, float2 _S1028, float _S1029, out float2 _S1030)
{

#line 187
    StructuredBuffer<OceanData_0 > _S1031 = gSetModelInstances_gOceanData_0[_S1024];

#line 2408 "src/gfx/shaders/ocean.slang"
    float size_7 = float(_S1031[_S1025].lightSize_0);
    uint entry_0 = _S1026 * 2U + _S1027;

#line 2409
    float4 shape_1 = _S1031[_S1025].lightLevels_0[entry_0];

#line 2409
    float2 shear_0;

    if(_S1026 == 0U)
    {

#line 2411
        shear_0 = _S1031[_S1025].lightShear_0.xy;

#line 2411
    }
    else
    {

#line 2411
        shear_0 = _S1031[_S1025].lightShear_0.zw;

#line 2411
    }
    _S1030 = (_S1028 + shear_0 * _S1029 - shape_1.xy) / shape_1.z;
    float _S1032 = shape_1.w;

#line 2413
    if(!(_S1029 < _S1032))
    {

#line 2414
        return 0.0f;
    }

#line 2415
    float held_1 = saturate(min(min(_S1030.x, _S1030.y), size_7 - max(_S1030.x, _S1030.y)) / 8.0f);

#line 2415
    bool _S1033;
    if((_S1027 + 1U) < (_S1031[_S1025].lightLevelCount_0))
    {

#line 2416
        _S1033 = _S1032 < (_S1031[_S1025].lightLevels_0[entry_0 + 1U].w);

#line 2416
    }
    else
    {

#line 2416
        _S1033 = false;

#line 2416
    }

#line 2416
    float held_2;

#line 2416
    if(_S1033)
    {

#line 2416
        held_2 = held_1 * saturate((_S1032 - _S1029) / (_S1032 - OceanLightDepth_0(shape_1, float(_S1031[_S1025].lightSliceCount_0 - 2U), _S1031[_S1025].lightSliceCount_0)));

#line 2416
    }
    else
    {

#line 2416
        held_2 = held_1;

#line 2416
    }

#line 2421
    return held_2;
}


#line 2421
float OceanLightHeld_0(uint _S1034, int _S1035, uint _S1036, uint _S1037, float2 _S1038, float _S1039)
{

#line 2421
    StructuredBuffer<OceanData_0 > _S1040 = gSetModelInstances_gOceanData_0[_S1034];

#line 2428
    if(_S1036 != (_S1040[_S1035].light_0))
    {

#line 2429
        return 0.0f;
    }



    float2 at_25;

#line 2434
    uint _S1041 = _S1040[_S1035].lightLevelCount_0;

#line 2434
    float held_3;
    if(0U < (_S1040[_S1035].lightLevelCount_0))
    {

#line 2435
        held_3 = max(0.0f, OceanLightLevelHeld_0(_S1034, _S1035, _S1037, 0U, _S1038, _S1039, at_25));

#line 2435
    }
    else
    {

#line 2435
        held_3 = 0.0f;

#line 2435
    }

#line 2434
    float2 at_26;
    if(1U < _S1041)
    {

#line 2435
        held_3 = max(held_3, OceanLightLevelHeld_0(_S1034, _S1035, _S1037, 1U, _S1038, _S1039, at_26));

#line 2435
    }


    return held_3;
}


#line 167 "src/gfx/shaders/lights.slang"
float LightWaterHeld_0(uint lightIndex_0, LightData_0 light_10, float3 position_29)
{

#line 167
    bool _S1042;

    if(Skipped_0(4096U))
    {

#line 169
        _S1042 = true;

#line 169
    }
    else
    {

#line 169
        _S1042 = (light_10.type_0) != 0U;

#line 169
    }

#line 169
    if(_S1042)
    {

#line 170
        return 0.0f;
    }

#line 171
    uint _S1043 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U)
    {

#line 173
        return 0.0f;
    }

#line 173
    float _S1044 = LightWaterDepth_0(_S1043, int(0), position_29);

#line 173
    float _S1045;

    if(_S1044 > 0.0f)
    {

#line 175
        _S1045 = OceanLightHeld_0(_S1043, int(0), lightIndex_0, 0U, position_29.xz * gPushConstants_0.metersPerUnit_0, _S1044);

#line 175
    }
    else
    {

#line 175
        _S1045 = 0.0f;

#line 175
    }

#line 175
    return _S1045;
}


#line 22 "src/gfx/shaders/shadows.slang"
int TracedShadowSlot_0(uint lightIndex_1)
{
    ShadowTraceData_0 _S1046 = gSetModelInstances_gShadowTrace_0[gPushConstants_0.frameIndex_0].Load(int(0));

#line 24
    int _S1047;
    if((_S1046.lights_0.x) == lightIndex_1)
    {

#line 25
        _S1047 = int(0);

#line 25
    }
    else
    {

#line 25
        if((_S1046.lights_0.y) == lightIndex_1)
        {

#line 25
            _S1047 = int(1);

#line 25
        }
        else
        {

#line 25
            if((_S1046.lights_0.z) == lightIndex_1)
            {

#line 25
                _S1047 = int(2);

#line 25
            }
            else
            {

#line 25
                if((_S1046.lights_0.w) == lightIndex_1)
                {

#line 25
                    _S1047 = int(3);

#line 25
                }
                else
                {

#line 25
                    _S1047 = int(-1);

#line 25
                }

#line 25
            }

#line 25
        }

#line 25
    }

#line 25
    return _S1047;
}


#line 36
struct ShadowMapPlace_0
{
    ShadowData_0 view_23;
    float2 uv_8;
    float depth_8;
};

uint PlaceInShadowMap_0(uint lightIndex_2, LightData_0 light_11, float3 position_30, float3 geometryNormal_1, float3 toLight_6, out ShadowMapPlace_0 place_8)
{
    float4x4 _S1048 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);

#line 45
    float4 _S1049 = (float4)0.0f;

#line 45
    ShadowData_0 _S1050 = { _S1048, _S1048, _S1049, _S1049, (uint4)0U };

#line 45
    float2 _S1051 = (float2)0.0f;

#line 45
    place_8.view_23 = _S1050;

#line 45
    place_8.uv_8 = _S1051;

#line 45
    place_8.depth_8 = 0.0f;
    uint frameIndex_6 = gPushConstants_0.frameIndex_0;
    uint first_7 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_2);
    if(first_7 == 4294967295U)
    {

#line 49
        return 1U;
    }

#line 49
    bool _S1052;

#line 49
    uint viewIndex_0;


    if((light_11.type_0) == 1U)
    {

        float3 d_12 = position_30 - light_11.positionRange_0.xyz;
        float3 a_4 = abs(d_12);
        float _S1053 = a_4.x;

#line 57
        float _S1054 = a_4.y;

#line 57
        if(_S1053 >= _S1054)
        {

#line 57
            _S1052 = _S1053 >= (a_4.z);

#line 57
        }
        else
        {

#line 57
            _S1052 = false;

#line 57
        }

#line 57
        if(_S1052)
        {

#line 57
            if((d_12.x) >= 0.0f)
            {

#line 57
                viewIndex_0 = 0U;

#line 57
            }
            else
            {

#line 57
                viewIndex_0 = 1U;

#line 57
            }

#line 57
        }
        else
        {

#line 57
            if(_S1054 >= (a_4.z))
            {

#line 57
                if((d_12.y) >= 0.0f)
                {

#line 57
                    viewIndex_0 = 2U;

#line 57
                }
                else
                {

#line 57
                    viewIndex_0 = 3U;

#line 57
                }

#line 57
            }
            else
            {

#line 57
                if((d_12.z) >= 0.0f)
                {

#line 57
                    viewIndex_0 = 4U;

#line 57
                }
                else
                {

#line 57
                    viewIndex_0 = 5U;

#line 57
                }

#line 57
            }

#line 57
        }

#line 57
        viewIndex_0 = first_7 + viewIndex_0;

#line 52
    }
    else
    {

#line 52
        viewIndex_0 = first_7;

#line 52
    }

#line 62
    float2 atlasSize_0;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_0[int(0)], atlasSize_0[int(1)]);
    float2 _S1055 = 1.0f / atlasSize_0;

#line 64
    uint _S1056;

#line 69
    if((light_11.type_0) == 0U)
    {

#line 69
        _S1056 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);

#line 69
    }
    else
    {

#line 69
        _S1056 = 1U;

#line 69
    }

#line 69
    uint cascade_4 = 0U;
    for(;;)
    {

#line 70
        if(cascade_4 < _S1056)
        {
        }
        else
        {

#line 70
            break;
        }
        ShadowData_0 shadow_2 = gSetModelInstances_gShadowViews_0[frameIndex_6].Load(viewIndex_0 + cascade_4);
        float texelSize_0 = shadow_2.params_0.x;

#line 73
        float texelSize_1;
        if((shadow_2.params_0.y) > 0.0f)
        {

#line 74
            texelSize_1 = texelSize_0 * length(position_30 - light_11.positionRange_0.xyz);

#line 74
        }
        else
        {

#line 74
            texelSize_1 = texelSize_0;

#line 74
        }

#line 80
        float nDotL_1 = dot(geometryNormal_1, toLight_6);

#line 80
        float3 offsetNormal_0;
        if(nDotL_1 >= 0.0f)
        {

#line 81
            offsetNormal_0 = geometryNormal_1;

#line 81
        }
        else
        {

#line 81
            offsetNormal_0 = - geometryNormal_1;

#line 81
        }
        float _S1057 = min(abs(nDotL_1), 1.0f);

        float4 clip_16 = mul(shadow_2.viewProjection_0, float4(position_30 + offsetNormal_0 * (texelSize_1 * (1.0f + 2.0f * sqrt(1.0f - _S1057 * _S1057))), 1.0f));
        float _S1058 = clip_16.w;

#line 85
        if(_S1058 <= 0.0f)
        {

#line 86
            cascade_4 = cascade_4 + 1U;

#line 70
            continue;
        }

#line 87
        float3 ndc_1 = clip_16.xyz / _S1058;
        float2 local_1 = ndc_1.xy * 0.5f + 0.5f;

        float2 _S1059 = shadow_2.atlasRect_0.zw;

#line 90
        float2 margin_0 = 2.5f * _S1055 / _S1059;
        if(any(local_1 < margin_0))
        {

#line 91
            _S1052 = true;

#line 91
        }
        else
        {

#line 91
            _S1052 = any(local_1 > (1.0f - margin_0));

#line 91
        }

#line 91
        bool _S1060;

#line 91
        if(_S1052)
        {

#line 91
            _S1060 = true;

#line 91
        }
        else
        {

#line 91
            _S1060 = (ndc_1.z) < 0.0f;

#line 91
        }

#line 91
        if(_S1060)
        {

#line 92
            cascade_4 = cascade_4 + 1U;

#line 70
            continue;
        }

#line 93
        float _S1061 = ndc_1.z;

#line 93
        if(_S1061 > 1.0f)
        {

#line 94
            return 2U;
        }

#line 95
        place_8.view_23 = shadow_2;
        place_8.uv_8 = shadow_2.atlasRect_0.xy + local_1 * _S1059;
        place_8.depth_8 = _S1061;
        return 0U;
    }
    return 1U;
}


#line 127
float ShadowTexelSize_0(ShadowData_0 view_24, float toLightDistance_0)
{
    float _S1062 = view_24.params_0.x;

#line 129
    float _S1063;

#line 129
    if((view_24.params_0.y) > 0.0f)
    {

#line 129
        _S1063 = toLightDistance_0;

#line 129
    }
    else
    {

#line 129
        _S1063 = 1.0f;

#line 129
    }

#line 129
    return _S1062 * _S1063;
}


#line 117 "src/gfx/shaders/tracedshadows.slang"
float ShadowViewDistance_0(ShadowData_0 view_25, float depth_9)
{
    float n_4 = view_25.params_0.z;
    float f_3 = view_25.params_0.w;

#line 120
    float _S1064;

    if((view_25.params_0.y) > 0.0f)
    {

#line 122
        _S1064 = n_4 * f_3 / max(n_4 + depth_9 * (f_3 - n_4), 9.999999960041972e-13f);

#line 122
    }
    else
    {

#line 122
        _S1064 = f_3 - depth_9 * (f_3 - n_4);

#line 122
    }

#line 122
    return _S1064;
}



float ShadowPenumbraHalfWidth_0(LightData_0 light_12, float d_13, float s_3)
{

#line 127
    float _S1065;

    if((light_12.type_0) == 0U)
    {

#line 129
        _S1065 = d_13 * tan(light_12.size_0);

#line 129
    }
    else
    {

#line 129
        _S1065 = light_12.size_0 * d_13 / max(s_3 - d_13, 0.0010000000474974513f);

#line 129
    }

#line 129
    return _S1065;
}


#line 105 "src/gfx/shaders/shadows.slang"
float ShadowMapFilter_0(float2 uv_9, float depth_10)
{

    float2 atlasSize_1;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_1[int(0)], atlasSize_1[int(1)]);
    float2 _S1066 = 1.0f / atlasSize_1;

#line 110
    int y_2 = int(-1);

#line 110
    float lit_5 = 0.0f;

    for(;;)
    {

#line 112
        if(y_2 <= int(1))
        {
        }
        else
        {

#line 112
            break;
        }

#line 112
        int x_5 = int(-1);
        for(;;)
        {

#line 113
            if(x_5 <= int(1))
            {
            }
            else
            {

#line 113
                break;
            }
            float2 st_0 = (uv_9 + float2(float(x_5), float(y_2)) * _S1066) * atlasSize_1 - 0.5f;
            float2 base_0 = floor(st_0);
            float2 f_4 = st_0 - base_0;

            float4 stored_0 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_0 + 1.0f) * _S1066);
            float4 visible_0 = select(stored_0 <= depth_10, (float4)1.0f, (float4)0.0f);
            float _S1067 = f_4.x;

#line 121
            float lit_6 = lit_5 + lerp(lerp(visible_0.w, visible_0.z, _S1067), lerp(visible_0.x, visible_0.y, _S1067), f_4.y);

#line 113
            x_5 = x_5 + int(1);

#line 113
            lit_5 = lit_6;

#line 113
        }

#line 112
        y_2 = y_2 + int(1);

#line 112
    }

#line 123
    return lit_5 / 9.0f;
}


#line 80 "src/gfx/shaders/tracedshadows.slang"
void ShadowBasis_0(float3 n_5, out float3 t_5, out float3 b_5)
{

    float _S1068 = n_5.z;

#line 83
    float s_4;

#line 83
    if(_S1068 >= 0.0f)
    {

#line 83
        s_4 = 1.0f;

#line 83
    }
    else
    {

#line 83
        s_4 = -1.0f;

#line 83
    }
    float a_5 = -1.0f / (s_4 + _S1068);
    float _S1069 = n_5.x;

#line 85
    float _S1070 = n_5.y;

#line 85
    float c_2 = _S1069 * _S1070 * a_5;
    t_5 = float3(1.0f + s_4 * _S1069 * _S1069 * a_5, s_4 * c_2, - s_4 * _S1069);
    b_5 = float3(c_2, s_4 + _S1070 * _S1070 * a_5, - _S1070);
    return;
}


#line 135 "src/gfx/shaders/shadows.slang"
float2 ShadowReceiverGradient_0(ShadowMapPlace_0 place_9, float3 position_31, float3 normal_28, float texelSize_2)
{
    float3 t_6;
    float3 b_6;
    ShadowBasis_0(normal_28, t_6, b_6);
    float3  _S1071[int(3)] = { position_31, position_31 + t_6 * texelSize_2, position_31 + b_6 * texelSize_2 };
    float3  projected_0[int(3)];

#line 141
    uint i_0 = 0U;
    for(;;)
    {

#line 142
        if(i_0 < 3U)
        {
        }
        else
        {

#line 142
            break;
        }
        float4 clip_17 = mul(place_9.view_23.viewProjection_0, float4(_S1071[i_0], 1.0f));
        float3 ndc_2 = clip_17.xyz / max(clip_17.w, 9.99999997475242708e-07f);
        projected_0[i_0] = float3(place_9.view_23.atlasRect_0.xy + (ndc_2.xy * 0.5f + 0.5f) * place_9.view_23.atlasRect_0.zw, ndc_2.z);

#line 142
        i_0 = i_0 + 1U;

#line 142
    }

#line 148
    float2 du_0 = projected_0[int(1)].xy - projected_0[int(0)].xy;
    float2 dv_0 = projected_0[int(2)].xy - projected_0[int(0)].xy;
    float _S1072 = du_0.x;

#line 150
    float _S1073 = dv_0.y;

#line 150
    float _S1074 = du_0.y;

#line 150
    float _S1075 = dv_0.x;

#line 150
    float determinant_0 = _S1072 * _S1073 - _S1074 * _S1075;
    if((abs(determinant_0)) <= 9.999999960041972e-13f)
    {

#line 152
        return (float2)0.0f;
    }

#line 153
    float dzU_0 = projected_0[int(1)].z - projected_0[int(0)].z;
    float dzV_0 = projected_0[int(2)].z - projected_0[int(0)].z;
    return float2(dzU_0 * _S1073 - dzV_0 * _S1074, dzV_0 * _S1072 - dzU_0 * _S1075) / determinant_0;
}


#line 15 "src/gfx/shaders/sampling.h"
float InterleavedGradientNoise_0(float2 pixel_7)
{
    return frac(52.982917785644531f * frac(dot(pixel_7, float2(0.067110560834407806f, 0.0058371499180793762f))));
}


#line 171 "src/gfx/shaders/shadows.slang"
float ShadowMapSoft_0(ShadowMapPlace_0 place_10, LightData_0 light_13, float3 position_32, float3 geometryNormal_2)
{

#line 171
    float toLightDistance_1;

    if((light_13.type_0) == 0U)
    {

#line 173
        toLightDistance_1 = 1.0e+09f;

#line 173
    }
    else
    {

#line 173
        toLightDistance_1 = length(light_13.positionRange_0.xyz - position_32);

#line 173
    }
    float texelSize_3 = ShadowTexelSize_0(place_10.view_23, toLightDistance_1);

    float widest_0 = ShadowPenumbraHalfWidth_0(light_13, max(ShadowViewDistance_0(place_10.view_23, place_10.depth_8) - place_10.view_23.params_0.z, 0.0f), toLightDistance_1) / texelSize_3;

#line 176
    bool _S1076;
    if((light_13.size_0) <= 0.0f)
    {

#line 177
        _S1076 = true;

#line 177
    }
    else
    {

#line 177
        _S1076 = widest_0 < 1.5f;

#line 177
    }

#line 177
    if(_S1076)
    {

#line 178
        float _S1077 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);

#line 178
        return _S1077;
    }

    float2 atlasSize_2;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_2[int(0)], atlasSize_2[int(1)]);
    float2 texel_1 = 1.0f / atlasSize_2;
    float2 _S1078 = place_10.view_23.atlasRect_0.xy;

#line 184
    float2 _S1079 = _S1078 + texel_1;
    float2 _S1080 = _S1078 + place_10.view_23.atlasRect_0.zw - texel_1;
    float2 gradient_5 = ShadowReceiverGradient_0(place_10, position_32, geometryNormal_2, texelSize_3);
    float _S1081 = abs(dot(abs(gradient_5), texel_1)) * 2.0f + 9.9999997473787516e-06f;
    float _S1082 = InterleavedGradientNoise_0(float2(gFragmentPixel_0)) * 6.2831854820251465f;

    float _S1083 = min(widest_0, 16.0f);

#line 190
    uint tapIt_1 = 0U;

#line 190
    float blockerSum_0 = 0.0f;

#line 190
    float blockerCount_0 = 0.0f;


    for(;;)
    {

#line 193
        if(tapIt_1 < 16U)
        {
        }
        else
        {

#line 193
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

#line 203
            blockerSum_0 = blockerSum_0 + max(ShadowViewDistance_0(place_10.view_23, plane_0) - ShadowViewDistance_0(place_10.view_23, stored_1), 0.0f);

#line 203
            blockerCount_0 = blockerCount_1;

#line 200
        }

#line 193
        tapIt_1 = tapIt_1 + 1U;

#line 193
    }

#line 208
    if(blockerCount_0 <= 0.0f)
    {

#line 209
        return 1.0f;
    }

#line 210
    if(blockerCount_0 >= 16.0f)
    {

#line 211
        return 0.0f;
    }

#line 212
    float _S1085 = min(ShadowPenumbraHalfWidth_0(light_13, blockerSum_0 / blockerCount_0, toLightDistance_1) / texelSize_3, 16.0f);
    if(_S1085 < 1.5f)
    {

#line 214
        float _S1086 = ShadowMapFilter_0(place_10.uv_8, place_10.depth_8);

#line 214
        return _S1086;
    }

#line 214
    tapIt_1 = 0U;

#line 214
    float lit_7 = 0.0f;


    for(;;)
    {

#line 217
        if(tapIt_1 < 16U)
        {
        }
        else
        {

#line 217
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

#line 232
        float lit_8 = lit_7 + lerp(lerp(visible_1.w, visible_1.z, _S1088), lerp(visible_1.x, visible_1.y, _S1088), f_5.y);

#line 217
        tapIt_1 = tapIt_1 + 1U;

#line 217
        lit_7 = lit_8;

#line 217
    }

#line 234
    return lit_7 / 16.0f;
}


#line 249
float3 ShadowTransmittance_0(ShadowMapPlace_0 place_11, bool receives_0)
{

    float2 size_8;
    gSetGlobalTextures_gTextures_0[81U].GetDimensions(size_8[int(0)], size_8[int(1)]);
    bool _S1089 = ((gPushConstants_0.shadows_0) & 4U) != 0U;
    float2 _S1090 = place_11.view_23.atlasRect_0.xy;

#line 255
    float2 _S1091 = _S1090 * size_8;
    float2 _S1092 = (_S1090 + place_11.view_23.atlasRect_0.zw) * size_8 - 1.0f;
    float2 st_2 = place_11.uv_8 * size_8 - 0.5f;
    float2 base_2 = floor(st_2);
    float2 f_6 = st_2 - base_2;

    float2 inverse_1 = 1.0f - f_6;

    float2 _S1093 = 3.0f * f_6;

#line 263
    float2 _S1094 = _S1093 * f_6;

#line 263
    float2 _S1095 = _S1094 * f_6;

#line 262
    float2  _S1096[int(4)] = { inverse_1 * inverse_1 * inverse_1 / 6.0f, (4.0f - 6.0f * f_6 * f_6 + _S1095) / 6.0f, (1.0f + _S1093 + _S1094 - _S1095) / 6.0f, f_6 * f_6 * f_6 / 6.0f };


    float3 _S1097 = (float3)0.0f;

#line 265
    int y_3 = int(0);

#line 265
    float3 through_1 = _S1097;
    for(;;)
    {

#line 266
        if(y_3 < int(4))
        {
        }
        else
        {

#line 266
            break;
        }

#line 266
        int x_6 = int(0);
        for(;;)
        {

#line 267
            if(x_6 < int(4))
            {
            }
            else
            {

#line 267
                break;
            }
            float4 texel_2 = gSetGlobalTextures_gTextures_0[81U].Load(int3(int2(clamp(base_2 + float2(float(x_6 - int(1)), float(y_3 - int(1))), _S1091, _S1092)), int(0)));
            bool behind_3 = (place_11.depth_8) < (texel_2.w);

#line 270
            float3 value_2;
            if(_S1089)
            {

#line 271
                float _S1098;

#line 271
                if(behind_3)
                {

#line 271
                    _S1098 = 0.0f;

#line 271
                }
                else
                {

#line 271
                    _S1098 = 1.0f;

#line 271
                }

#line 271
                if(receives_0)
                {

#line 271
                    value_2 = texel_2.xyz;

#line 271
                }
                else
                {

#line 271
                    value_2 = _S1097;

#line 271
                }

#line 271
                value_2 = _S1098 + value_2;

#line 271
            }
            else
            {

#line 271
                if(behind_3)
                {

#line 271
                    value_2 = texel_2.xyz;

#line 271
                }
                else
                {

#line 271
                    value_2 = (float3)1.0f;

#line 271
                }

#line 271
            }
            float3 through_2 = through_1 + _S1096[x_6].x * _S1096[y_3].y * value_2;

#line 267
            x_6 = x_6 + int(1);

#line 267
            through_1 = through_2;

#line 267
        }

#line 266
        y_3 = y_3 + int(1);

#line 266
    }

#line 274
    return through_1;
}


#line 283
float3 ShadowFactor_0(uint lightIndex_3, LightData_0 light_14, float3 position_33, float3 geometryNormal_3, float3 toLight_7)
{
    if((gPushConstants_0.shadows_0) == 0U)
    {

#line 286
        return (float3)1.0f;
    }

#line 287
    bool transmittance_0 = ((gPushConstants_0.shadows_0) & 2U) != 0U;

#line 287
    int slot_0;
    if(gFragmentShadowMask_0)
    {

#line 288
        slot_0 = TracedShadowSlot_0(lightIndex_3);

#line 288
    }
    else
    {

#line 288
        slot_0 = int(-1);

#line 288
    }
    bool _S1099 = slot_0 >= int(0);

#line 289
    float shadow_3;

#line 289
    if(_S1099)
    {

#line 289
        shadow_3 = gSetGlobalTextures_gTextures_0[22U].Load(int3(int2(gFragmentPixel_0), int(0)))[slot_0];

#line 289
    }
    else
    {

#line 289
        shadow_3 = 1.0f;

#line 289
    }

#line 289
    bool _S1100;
    if(_S1099)
    {

#line 290
        if(!transmittance_0)
        {

#line 290
            _S1100 = true;

#line 290
        }
        else
        {

#line 290
            _S1100 = shadow_3 <= 0.0f;

#line 290
        }

#line 290
    }
    else
    {

#line 290
        _S1100 = false;

#line 290
    }

#line 290
    if(_S1100)
    {

#line 291
        return (float3)shadow_3;
    }

#line 292
    ShadowMapPlace_0 place_12;
    uint _S1101 = PlaceInShadowMap_0(lightIndex_3, light_14, position_33, geometryNormal_3, toLight_7, place_12);

#line 293
    if(_S1101 != 0U)
    {

#line 294
        return (float3)shadow_3;
    }

#line 295
    if(slot_0 < int(0))
    {

#line 296
        float _S1102 = ShadowMapSoft_0(place_12, light_14, position_33, geometryNormal_3);

#line 296
        shadow_3 = _S1102;

#line 295
    }

    if(transmittance_0)
    {

#line 297
        _S1100 = shadow_3 > 0.0f;

#line 297
    }
    else
    {

#line 297
        _S1100 = false;

#line 297
    }

#line 297
    float3 _S1103;

#line 297
    if(_S1100)
    {

#line 297
        _S1103 = shadow_3 * ShadowTransmittance_0(place_12, !gShadingTransmissive_0);

#line 297
    }
    else
    {

#line 297
        _S1103 = (float3)shadow_3;

#line 297
    }

#line 297
    return _S1103;
}


#line 594 "src/gfx/shaders/ocean.h"
float OceanFresnelIn_0(float cosine_3)
{
    float sine_1 = sqrt(max(1.0f - cosine_3 * cosine_3, 0.0f)) / 1.3400000333786011f;
    float cosineOut_0 = sqrt(1.0f - sine_1 * sine_1);
    float _S1104 = 1.3400000333786011f * cosineOut_0;

#line 598
    float s_5 = (cosine_3 - _S1104) / (cosine_3 + _S1104);
    float _S1105 = 1.3400000333786011f * cosine_3;

#line 599
    float p_4 = (cosineOut_0 - _S1105) / (cosineOut_0 + _S1105);
    return 0.5f * (s_5 * s_5 + p_4 * p_4);
}


#line 1921 "src/gfx/shaders/ocean.slang"
float OceanLightMean_0(float cosine_4)
{
    return cosine_4 * (1.0f - OceanFresnelIn_0(cosine_4));
}


#line 698 "src/gfx/shaders/ocean.h"
float3 OceanSeenOptics_0(float3 optics_0)
{
    float _S1106 = optics_0.x;

#line 700
    float scattering_1 = _S1106 * optics_0.y;
    float _S1107 = optics_0.z;

#line 701
    float cone_2 = 0.54553759098052979f * scattering_1 * (1.0f - _S1107);
    float _S1108 = _S1106 - cone_2;

#line 702
    float _S1109 = scattering_1 - cone_2;

#line 702
    return float3(_S1108, _S1109 / _S1108, scattering_1 * _S1107 / max(_S1109, 9.999999960041972e-13f));
}


#line 188 "src/gfx/shaders/lights.slang"
float3 OceanWaterLeft_0(uint _S1110, int _S1111, float _S1112)
{

#line 188
    StructuredBuffer<OceanData_0 > _S1113 = gSetModelInstances_gOceanData_0[_S1110];

#line 712 "src/gfx/shaders/ocean.h"
    float3 _S1114 = (float3)0.0f;

#line 712
    uint it_0 = 0U;

#line 712
    float3 left_3 = _S1114;



    [unroll]
    for(;;)
    {

#line 716
        if(it_0 < 13U)
        {
        }
        else
        {

#line 716
            break;
        }

#line 717
        float3 left_4 = left_3 + _S1113[_S1111].waterRgb_0[it_0].xyz * exp(- OceanSeenOptics_0(_S1113[_S1111].waterOptics_0[it_0].xyz).x * _S1112);

#line 716
        it_0 = it_0 + 1U;

#line 716
        left_3 = left_4;

#line 716
    }

    return max(left_3, _S1114);
}


#line 2484 "src/gfx/shaders/ocean.slang"
uint OceanLightImageWidth_0(uint _S1115, int _S1116)
{

#line 1895
    return gSetModelInstances_gOceanData_0[_S1115][_S1116].lightSize_0 * 4U;
}


#line 1895
uint OceanLightImageHeight_0(uint _S1117, int _S1118)
{


    return gSetModelInstances_gOceanData_0[_S1117][_S1118].lightSize_0 * (gSetModelInstances_gOceanData_0[_S1117][_S1118].lightSliceCount_0 / 4U) * gSetModelInstances_gOceanData_0[_S1117][_S1118].lightLevelCount_0 * gSetModelInstances_gOceanData_0[_S1117][_S1118].lightSideCount_0;
}


#line 1899
float2 OceanLightLevelAt_0(uint _S1119, int _S1120, uint _S1121, uint _S1122, float2 _S1123, float _S1124)
{

#line 2449
    float size_9 = float(gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSize_0);


    float _S1125 = gSetModelInstances_gOceanData_0[_S1119][_S1120].lightLevels_0[_S1121 * 2U + _S1122].z;

#line 2452
    float slice_1 = float(gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSliceCount_0 - 1U) * sqrt(saturate((_S1124 - _S1125) / (gSetModelInstances_gOceanData_0[_S1119][_S1120].lightLevels_0[_S1121 * 2U + _S1122].w - _S1125)));
    uint _S1126 = min(uint(slice_1), gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSliceCount_0 - 2U);
    float2 _S1127 = clamp(_S1123, (float2)0.5f, (float2)(size_9 - 0.5f));

    float2 _S1128 = float2(float(OceanLightImageWidth_0(_S1119, _S1120)), float(OceanLightImageHeight_0(_S1119, _S1120)));

#line 2461
    uint _S1129 = (_S1121 * gSetModelInstances_gOceanData_0[_S1119][_S1120].lightLevelCount_0 + _S1122) * gSetModelInstances_gOceanData_0[_S1119][_S1120].lightSliceCount_0 + _S1126;

#line 2457
    float2  focusings_0[int(2)];

#line 2463
    focusings_0[0U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(_S1129 % 4U, _S1129 / 4U)) * size_9 + _S1127) / _S1128, 0.0f).xy;

#line 2461
    uint instance_6 = _S1129 + 1U;

    focusings_0[1U] = gSetGlobalTextures_gTextures_0[148U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (float2(uint2(instance_6 % 4U, instance_6 / 4U)) * size_9 + _S1127) / _S1128, 0.0f).xy;

    float2 focusing_0 = lerp(focusings_0[int(0)], focusings_0[int(1)], (float2)saturate(slice_1 - float(_S1126)));
    float _S1130 = focusing_0.y;

#line 2466
    return float2(lerp(_S1130, focusing_0.x, saturate(_S1124 / _S1125)), _S1130);
}


#line 2466
float OceanLightFocusing_0(uint _S1131, int _S1132, uint _S1133, uint _S1134, float2 _S1135, float _S1136, float2 _S1137, out float _S1138, out float _S1139)
{

#line 2466
    StructuredBuffer<OceanData_0 > _S1140 = gSetModelInstances_gOceanData_0[_S1131];

#line 2479
    _S1138 = 1.0f;
    _S1139 = 0.0f;
    if(_S1133 != (_S1140[_S1132].light_0))
    {

#line 2482
        return 1.0f;
    }

#line 2483
    float  helds_0[int(2)];
    float2  ats_0[int(2)];



    helds_0[0U] = 0.0f;
    float2 _S1141 = (float2)0.0f;

#line 2489
    ats_0[0U] = _S1141;

#line 2489
    uint _S1142 = _S1140[_S1132].lightLevelCount_0;
    if(0U < (_S1140[_S1132].lightLevelCount_0))
    {

#line 2490
        float _S1143 = OceanLightLevelHeld_0(_S1131, _S1132, _S1134, 0U, _S1135, _S1136, ats_0[0U]);

        helds_0[0U] = _S1143;
        ats_0[0U] = ats_0[0U] + _S1137 * 1.5f;

#line 2490
    }

#line 2488
    helds_0[1U] = 0.0f;
    ats_0[1U] = _S1141;
    if(1U < _S1142)
    {

#line 2490
        float _S1144 = OceanLightLevelHeld_0(_S1131, _S1132, _S1134, 1U, _S1135, _S1136, ats_0[1U]);

        helds_0[1U] = _S1144;
        ats_0[1U] = ats_0[1U] + _S1137 * 1.5f;

#line 2490
    }

#line 2496
    float2 _S1145 = (float2)1.0f;

#line 2496
    bool _S1146;

#line 2502
    if((helds_0[1U]) > 0.0f)
    {

#line 2502
        _S1146 = !((helds_0[0U]) >= 1.0f);

#line 2502
    }
    else
    {

#line 2502
        _S1146 = false;

#line 2502
    }

#line 2502
    float2 light_15;

#line 2502
    if(_S1146)
    {
        float2 _S1147 = lerp(_S1145, OceanLightLevelAt_0(_S1131, _S1132, _S1134, 1U, ats_0[1U], _S1136), (float2)helds_0[1U]);
        _S1138 = _S1138 * (1.0f - helds_0[1U]);

#line 2505
        light_15 = _S1147;

#line 2502
    }
    else
    {

#line 2502
        light_15 = _S1145;

#line 2502
    }

#line 2502
    if((helds_0[0U]) > 0.0f)
    {
        float2 _S1148 = lerp(light_15, OceanLightLevelAt_0(_S1131, _S1132, _S1134, 0U, ats_0[0U], _S1136), (float2)helds_0[0U]);
        _S1138 = _S1138 * (1.0f - helds_0[0U]);

#line 2505
        light_15 = _S1148;

#line 2502
    }

#line 2508
    float _S1149 = light_15.x;

#line 2508
    _S1139 = _S1149 - light_15.y;
    return _S1149;
}


#line 121 "src/gfx/shaders/lights.slang"
float3 LightWater_0(uint lightIndex_4, LightData_0 light_16, float3 position_34, float3 geometryNormal_4, inout float3 toLight_8, float3 shadow_4, out float3 unfocused_0, out float swing_0)
{
    unfocused_0 = (float3)0.0f;
    swing_0 = 0.0f;
    if(Skipped_0(4096U))
    {

#line 126
        return shadow_4;
    }

#line 127
    uint _S1150 = gPushConstants_0.frameIndex_0;

#line 127
    StructuredBuffer<OceanData_0 > _S1151 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1151[int(0)].present_0) == 0U)
    {

#line 129
        return shadow_4;
    }

#line 130
    float metersPerUnit_3 = gPushConstants_0.metersPerUnit_0;

#line 130
    float _S1152 = LightWaterDepth_0(_S1150, int(0), position_34);


    if((light_16.type_0) == 0U)
    {
        if(!(_S1152 > 0.0f))
        {

#line 136
            return shadow_4;
        }

#line 137
        float cosine_5 = saturate(toLight_8.y);
        float2 across_6 = toLight_8.xz / 1.3400000333786011f;
        float bent_0 = sqrt(max(1.0f - dot(across_6, across_6), 9.99999997475242708e-07f));
        toLight_8 = float3(across_6.x, bent_0, across_6.y);
        float3 through_3 = OceanLightMean_0(cosine_5) / bent_0 * OceanWaterLeft_0(_S1150, int(0), _S1152 / bent_0);
        if(lightIndex_4 != (_S1151[int(0)].light_0))
        {

#line 143
            return through_3 * shadow_4;
        }

#line 144
        float rest_0;

#line 144
        float _S1153 = OceanLightFocusing_0(_S1150, int(0), lightIndex_4, 0U, position_34.xz * metersPerUnit_3, _S1152, geometryNormal_4.xz, rest_0, swing_0);

        unfocused_0 = through_3;
        return through_3 * (_S1153 + (shadow_4 - 1.0f) * rest_0);
    }
    float lightDepth_0 = (_S1151[int(0)].surface_0.x - light_16.positionRange_0.y) * metersPerUnit_3;
    bool _S1154 = _S1152 > 0.0f;

#line 150
    bool _S1155;

#line 150
    if(!_S1154)
    {

#line 150
        _S1155 = !(lightDepth_0 > 0.0f);

#line 150
    }
    else
    {

#line 150
        _S1155 = false;

#line 150
    }

#line 150
    if(_S1155)
    {

#line 151
        return shadow_4;
    }

#line 152
    float meters_0 = distance(light_16.positionRange_0.xyz, position_34) * metersPerUnit_3;
    if(_S1154)
    {

#line 153
        _S1155 = lightDepth_0 > 0.0f;

#line 153
    }
    else
    {

#line 153
        _S1155 = false;

#line 153
    }

#line 153
    float under_4;

#line 153
    if(_S1155)
    {

#line 153
        under_4 = 1.0f;

#line 153
    }
    else
    {

#line 153
        under_4 = max(_S1152, lightDepth_0) / max(abs(_S1152 - lightDepth_0), 9.99999997475242708e-07f);

#line 153
    }

#line 153
    float3 _S1156 = OceanWaterLeft_0(_S1150, int(0), meters_0 * under_4);

    if(_S1154)
    {

#line 155
        _S1155 = lightDepth_0 > 0.0f;

#line 155
    }
    else
    {

#line 155
        _S1155 = false;

#line 155
    }

#line 155
    float3 _S1157;

#line 155
    if(_S1155)
    {

#line 155
        _S1157 = _S1156;

#line 155
    }
    else
    {

#line 155
        _S1157 = (1.0f - OceanFresnelIn_0(abs(toLight_8.y))) * _S1156;

#line 155
    }

#line 155
    return _S1157 * shadow_4;
}


#line 180
float3 LightAttenuationWater_0(uint lightIndex_5, LightData_0 light_17, float3 position_35, float3 geometryNormal_5, out float3 toLight_9, out float3 unfocused_1, out float swing_1)
{
    float3 _S1158 = (float3)0.0f;

#line 182
    unfocused_1 = _S1158;
    swing_1 = 0.0f;
    float falloff_0 = LightFalloff_0(light_17, position_35, toLight_9);
    if(falloff_0 <= 0.0f)
    {

#line 186
        return _S1158;
    }

#line 186
    float3 shadow_5;
    if((LightWaterHeld_0(lightIndex_5, light_17, position_35)) < 1.0f)
    {

#line 187
        float3 _S1159 = ShadowFactor_0(lightIndex_5, light_17, position_35, geometryNormal_5, toLight_9);

#line 187
        shadow_5 = _S1159;

#line 187
    }
    else
    {

#line 187
        shadow_5 = (float3)1.0f;

#line 187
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

#line 197
    return _S1160;
}


#line 9 "src/gfx/shaders/brdf.slang"
float3 FresnelSchlick_0(float3 f0_3, float f90_2, float cosine_6)
{
    return f0_3 + (f90_2 - f0_3) * pow(saturate(1.0f - cosine_6), 5.0f);
}


#line 10 "src/gfx/shaders/shading.slang"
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


#line 28 "src/gfx/shaders/scatter.slang"
float3 ScatterLight_0(Surface_0 surface_3, float3 view_26, float3 position_37, float3 albedo_5, float3 throughVolume_0)
{

    float _S1161 = max(dot(surface_3.normal_29, view_26), 9.9999997473787516e-05f);
    float _S1162 = max(surface_3.sheenColor_0.x, max(surface_3.sheenColor_0.y, surface_3.sheenColor_0.z));

#line 37
    float _S1163 = position_37.y;
    float _S1164 = 1.0f - _S1162 * SheenAlbedo_0(_S1161, surface_3.sheenRoughness_0);

#line 38
    float3 _S1165 = (surface_3.occlusion_1 * EnvironmentIrradiance_0(int(0), surface_3.normal_29, _S1163) * albedo_5 + EnvironmentIrradiance_0(int(0), - surface_3.normal_29, _S1163) * throughVolume_0) * (1.0f - EnvironmentBrdf_0(surface_3.f0_4, surface_3.f90_3, surface_3.roughness_11, _S1161)) * _S1164;

    uint clusterFirst_0;
    uint clusterCount_0;
    bool _S1166 = ClusterLights_0(position_37, clusterFirst_0, clusterCount_0);

#line 42
    uint clusterIt_0 = 0U;

#line 42
    float3 result_17 = _S1165;
    for(;;)
    {

#line 43
        if(clusterIt_0 < clusterCount_0)
        {
        }
        else
        {

#line 43
            break;
        }

#line 43
        uint lightIt_1;

        if(_S1166)
        {

#line 45
            lightIt_1 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_0 + clusterIt_0);

#line 45
        }
        else
        {

#line 45
            lightIt_1 = clusterIt_0;

#line 45
        }
        LightData_0 light_19 = gSetModelInstances_gLights_0.Load(lightIt_1);
        float3 toLight_11;
        float3 attenuation_5 = LightAttenuationWater_1(lightIt_1, light_19, position_37, surface_3.geometryNormal_7, toLight_11);
        if(all(attenuation_5 <= 0.0f))
        {

#line 50
            clusterIt_0 = clusterIt_0 + 1U;

#line 43
            continue;
        }

#line 53
        float nDotL_2 = dot(surface_3.normal_29, toLight_11);
        bool _S1167 = nDotL_2 >= 0.0f;

#line 54
        float3 lit_9;

#line 54
        if(_S1167)
        {

#line 54
            lit_9 = nDotL_2 * albedo_5;

#line 54
        }
        else
        {

#line 54
            lit_9 = - nDotL_2 * throughVolume_0;

#line 54
        }

#line 54
        float3 _S1168;
        if(_S1167)
        {

#line 55
            _S1168 = toLight_11;

#line 55
        }
        else
        {

#line 55
            _S1168 = toLight_11 - 2.0f * nDotL_2 * surface_3.normal_29;

#line 55
        }
        float3 lit_10 = lit_9 * (1.0f - FresnelSchlick_0(surface_3.f0_4, surface_3.f90_3, saturate(dot(view_26, normalize(_S1168 + view_26)))));

#line 56
        float3 lit_11;
        if(_S1162 > 0.0f)
        {

#line 57
            lit_11 = lit_10 * min(_S1164, 1.0f - _S1162 * SheenAlbedo_0(abs(nDotL_2), surface_3.sheenRoughness_0));

#line 57
        }
        else
        {

#line 57
            lit_11 = lit_10;

#line 57
        }

#line 57
        result_17 = result_17 + lit_11 / 3.1415927410125732f * light_19.intensity_0.xyz * attenuation_5;

#line 43
        clusterIt_0 = clusterIt_0 + 1U;

#line 43
    }

#line 62
    return result_17 * surface_3.diffuseTransmission_1 * surface_3.diffuseTransmissionColor_0;
}


#line 251
bool ScatteredLight_0(float2 pixel_8, uint materialId_1, out float3 light_20)
{
    light_20 = (float3)0.0f;
    if((gPushConstants_0.scatter_0) == 0U)
    {

#line 255
        return false;
    }

#line 256
    float4 scattered_0 = gSetGlobalTextures_gTextures_0[7U].Load(int3(int2(pixel_8), int(0)));
    if((scattered_0.w) != float(materialId_1 + 1U))
    {

#line 258
        return false;
    }

#line 259
    light_20 = scattered_0.xyz;
    return true;
}


#line 200 "src/gfx/shaders/shading.slang"
float ClearcoatFresnel_0(Surface_0 surface_4, float3 view_27)
{
    return surface_4.clearcoat_1 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, max(dot(surface_4.clearcoatNormal_0, view_27), 9.9999997473787516e-05f)).x;
}


#line 357
static float2 gShadingAway_0 = (float2)0.0f;


#line 660 "src/gfx/shaders/ibl.slang"
float3 DominantDirection_0(float3 n_6, float3 r_10, float roughness_12)
{
    float a_6 = roughness_12 * roughness_12;
    float _S1169 = 1.0f - a_6;

#line 663
    return normalize(lerp(n_6, r_10, (float3)(_S1169 * (sqrt(_S1169) + a_6))));
}


#line 198 "src/gfx/shaders/traced.slang"
bool TracedReflectionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 1U) != 0U;
}


#line 192
float TracedGlossyShare_0(float roughness_13, float strength_1)
{
    return (1.0f - smoothstep(0.44999998807907104f, 0.60000002384185791f, roughness_13)) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_1);
}


#line 209
uint TracedFrame_0()
{
    return (gPushConstants_0.traced_0) >> 19U;
}


#line 1582
float2 TracedRandom_0(uint2 pixel_9, uint index_9)
{
    float2 _S1170 = float2(pixel_9);



    return frac(float2(InterleavedGradientNoise_0(_S1170), InterleavedGradientNoise_0((_S1170 + 17.0f).yx)) + float(index_9 & 65535U) * float2(0.75487768650054932f, 0.56984031200408936f));
}


#line 1576
float2 TracedRandom_1(uint2 pixel_10)
{
    return TracedRandom_0(pixel_10, TracedFrame_0());
}


#line 1593
float3 TracedVisibleNormal_0(float3 view_28, float alpha_0, float2 u_2)
{
    float3 stretched_0 = normalize(float3(alpha_0 * view_28.x, alpha_0 * view_28.y, view_28.z));
    float _S1171 = stretched_0.x;

#line 1596
    float _S1172 = stretched_0.y;

#line 1596
    float lengthSquared_0 = _S1171 * _S1171 + _S1172 * _S1172;

#line 1596
    float3 t1_0;
    if(lengthSquared_0 > 0.0f)
    {

#line 1597
        t1_0 = float3(- _S1172, _S1171, 0.0f) * rsqrt(lengthSquared_0);

#line 1597
    }
    else
    {

#line 1597
        t1_0 = float3(1.0f, 0.0f, 0.0f);

#line 1597
    }

    float r_11 = sqrt(u_2.x);
    float phi_0 = 6.2831854820251465f * u_2.y;
    float p1_0 = r_11 * cos(phi_0);

    float s_6 = 0.5f * (1.0f + stretched_0.z);
    float _S1173 = 1.0f - p1_0 * p1_0;

#line 1604
    float p2_0 = (1.0f - s_6) * sqrt(max(_S1173, 0.0f)) + s_6 * (r_11 * sin(phi_0));
    float3 normal_30 = p1_0 * t1_0 + p2_0 * cross(stretched_0, t1_0) + sqrt(max(_S1173 - p2_0 * p2_0, 0.0f)) * stretched_0;
    return normalize(float3(alpha_0 * normal_30.x, alpha_0 * normal_30.y, max(normal_30.z, 9.99999997475242708e-07f)));
}


#line 45 "src/gfx/shaders/lights.slang"
float3 LightAttenuation_0(uint lightIndex_7, LightData_0 light_21, float3 position_38, float3 geometryNormal_8, out float3 toLight_12)
{
    float attenuation_6 = LightFalloff_0(light_21, position_38, toLight_12);
    if(attenuation_6 <= 0.0f)
    {

#line 49
        return (float3)0.0f;
    }

#line 50
    float3 _S1174 = ShadowFactor_0(lightIndex_7, light_21, position_38, geometryNormal_8, toLight_12);

#line 50
    return attenuation_6 * _S1174;
}


#line 770 "src/gfx/shaders/shading.slang"
float3 SeaBelowLocal_0(Surface_0 surface_5, float3 z_4, float3 direction_21)
{
    float along_6 = dot(z_4, direction_21);
    if((surface_5.anisotropy_2) > 0.0f)
    {

#line 774
        return float3(dot(surface_5.anisotropyT_0, direction_21), dot(surface_5.anisotropyB_0, direction_21), along_6);
    }

#line 775
    return float3(sqrt(max(1.0f - along_6 * along_6, 0.0f)), 0.0f, along_6);
}


#line 545 "src/gfx/shaders/ocean.h"
float OceanLobeSeen_0(float2 alphas_0, float3 direction_22)
{
    float z_5 = abs(direction_22.z);
    if(z_5 <= 0.0f)
    {

#line 549
        return 0.0f;
    }

#line 550
    float _S1175 = alphas_0.x;

#line 550
    float _S1176 = direction_22.x;

#line 550
    float _S1177 = alphas_0.y;

#line 550
    float _S1178 = direction_22.y;

#line 550
    float across_7 = sqrt(_S1175 * _S1175 * _S1176 * _S1176 + _S1177 * _S1177 * _S1178 * _S1178);
    if(across_7 <= (9.99999971718068537e-10f * z_5))
    {

#line 552
        return 1.0f;
    }

#line 553
    float a_7 = z_5 / across_7;

    return 1.0f / (1.0f + max(OceanNormalCdf_0(a_7 * sqrt(2.0f)) - 1.0f + exp(- a_7 * a_7) / (2.0f * a_7 * sqrt(3.1415927410125732f)), 0.0f));
}


#line 533
float OceanLobeDistribution_0(float2 alphas_1, float3 m_1)
{
    float _S1179 = m_1.z;

#line 535
    if(_S1179 <= 0.0f)
    {

#line 536
        return 0.0f;
    }

#line 537
    float z2_0 = _S1179 * _S1179;
    float _S1180 = m_1.x;

#line 538
    float _S1181 = alphas_1.x;

#line 538
    float _S1182 = m_1.y;

#line 538
    float _S1183 = alphas_1.y;
    return exp(- ((_S1180 * _S1180 / (_S1181 * _S1181) + _S1182 * _S1182 / (_S1183 * _S1183)) / z2_0)) / (3.1415927410125732f * _S1181 * _S1183 * z2_0 * z2_0);
}


#line 605
float OceanFresnelOut_0(float cosine_7)
{
    float sine_2 = sqrt(max(1.0f - cosine_7 * cosine_7, 0.0f)) * 1.3400000333786011f;
    if(sine_2 >= 1.0f)
    {

#line 609
        return 1.0f;
    }

#line 610
    float cosineOut_1 = sqrt(1.0f - sine_2 * sine_2);
    float _S1184 = 1.3400000333786011f * cosine_7;

#line 611
    float s_7 = (_S1184 - cosineOut_1) / (_S1184 + cosineOut_1);
    float _S1185 = 1.3400000333786011f * cosineOut_1;

#line 612
    float p_5 = (_S1185 - cosine_7) / (_S1185 + cosine_7);
    return 0.5f * (s_7 * s_7 + p_5 * p_5);
}


#line 398 "src/gfx/shaders/fragment.slang"
float CloudShaftAt_0(uint _S1186, int _S1187, float3 _S1188, float3 _S1189)
{

#line 398
    float _S1190;

#line 613 "src/gfx/shaders/clouds.slang"
    if((gSetModelInstances_gAerialPerspectiveData_0[_S1186][_S1187].cloudShafts_0) != 0U)
    {

#line 613
        _S1190 = CloudShadowAt_0(_S1186, _S1187, _S1188, _S1189);

#line 613
    }
    else
    {

#line 613
        _S1190 = 1.0f;

#line 613
    }

#line 613
    return _S1190;
}


#line 613
void FogToSkyFrom_0(uint _S1191, int _S1192, float3 _S1193, float3 _S1194, float _S1195, out float3 _S1196, out float3 _S1197)
{

#line 613
    FogToSky_0(_S1191, _S1192, _S1193, _S1194.y, _S1195, CloudShaftAt_0(_S1191, _S1192, _S1194, gSetModelInstances_gAerialPerspectiveData_0[_S1191][_S1192].sun_0.xyz), _S1196, _S1197);

#line 1216 "src/gfx/shaders/aerialperspective.slang"
    return;
}


#line 1216
bool EnvironmentUnderWater_0(int _S1198, float3 _S1199, float3 _S1200, out float3 _S1201)
{

#line 617 "src/gfx/shaders/ibl.slang"
    _S1201 = (float3)0.0f;
    if(Skipped_0(4096U))
    {

#line 619
        return false;
    }

#line 620
    uint _S1202 = gPushConstants_0.frameIndex_0;

#line 620
    StructuredBuffer<OceanData_0 > _S1203 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];
    if((_S1203[int(0)].present_0) == 0U)
    {

#line 622
        return false;
    }

#line 622
    float _S1204 = LightWaterDepth_0(_S1202, int(0), _S1199);

#line 622
    bool _S1205;

    if(gLightWaterKnown_0)
    {

#line 624
        _S1205 = all(_S1199 == gLightWaterAt_0);

#line 624
    }
    else
    {

#line 624
        _S1205 = false;

#line 624
    }

#line 624
    if(!_S1205)
    {

#line 624
        _S1205 = (_S1200.y) >= 0.0f;

#line 624
    }
    else
    {

#line 624
        _S1205 = false;

#line 624
    }

#line 624
    if(_S1205)
    {

#line 624
        _S1205 = _S1204 <= (_S1203[int(0)].seaHeight_0);

#line 624
    }
    else
    {

#line 624
        _S1205 = false;

#line 624
    }

#line 624
    if(_S1205)
    {

#line 625
        return false;
    }

#line 626
    if(!(_S1204 > 0.0f))
    {

#line 627
        return false;
    }

#line 628
    _S1201 = OceanEnvironmentAt_0(_S1202, int(0), _S1204, _S1200);
    return true;
}


#line 629
float3 ReflectionPredictedEnvironment_0(int _S1206, uint _S1207, int _S1208, float3 _S1209, float3 _S1210, float _S1211, bool _S1212)
{

#line 629
    float3 _S1213 = EnvironmentRadiance_1(_S1206, _S1210, _S1211);

#line 292 "src/gfx/shaders/shading.slang"
    float3 fogLight_1;
    float3 fogTransmittance_1;

#line 293
    FogToSkyFrom_0(_S1207, _S1208, _S1210, _S1209, _S1211, fogLight_1, fogTransmittance_1);

    float3 _S1214 = _S1213 * fogTransmittance_1 + fogLight_1;
    float3 under_5;

#line 296
    bool _S1215;
    if(_S1212)
    {

#line 297
        bool _S1216 = EnvironmentUnderWater_0(_S1206, _S1209, _S1210, under_5);

#line 297
        _S1215 = _S1216;

#line 297
    }
    else
    {

#line 297
        _S1215 = false;

#line 297
    }

#line 297
    float3 predicted_0;

#line 297
    if(_S1215)
    {

#line 297
        predicted_0 = under_5;

#line 297
    }
    else
    {

#line 297
        predicted_0 = _S1214;

#line 297
    }

    return predicted_0;
}


#line 299
float3 SeaBelowSky_0(int _S1217, uint _S1218, int _S1219, float3 _S1220, float3 _S1221, float _S1222)
{

#line 765
    return ReflectionPredictedEnvironment_0(_S1217, _S1218, _S1219, _S1220, _S1221, _S1222, false);
}


#line 790
float3 ShadeSeaBelow_0(Surface_0 surface_6, float3 view_29, float3 position_39, float foam_1)
{
    uint frameIndex_7 = gPushConstants_0.frameIndex_0;

    float3 up_1 = - surface_6.geometryNormal_7;

#line 794
    float roughness_14 = surface_6.roughness_11;

    float _S1223 = max(roughness_14 * roughness_14, 0.0010000000474974513f);
    float _S1224 = max(dot(surface_6.normal_29, view_29), 9.9999997473787516e-05f);

#line 797
    StructuredBuffer<OceanData_0 > _S1225 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];

#line 802
    uint debugView_2 = DebugView_0();
    gShadingAway_0 = surface_6.geometryNormal_7.xz;


    float reflectedShare_0 = EnvironmentBrdfTexel_0(surface_6.roughness_11, _S1224).w;
    float3 _S1226 = - view_29;

#line 807
    float3 _S1227 = OceanEnvironmentAt_0(gPushConstants_0.frameIndex_0, int(0), 0.0f, DominantDirection_0(surface_6.normal_29, reflect(_S1226, surface_6.normal_29), surface_6.roughness_11));


    float throughShare_0 = 1.0f - reflectedShare_0;
    float3 through_4 = refract(_S1226, surface_6.normal_29, 1.3400000333786011f);

    float _S1228 = dot(through_4, surface_6.normal_29);

#line 813
    float3 through_5;

#line 813
    float throughRoughness_0;

#line 813
    if(_S1228 < 0.0f)
    {

#line 814
        float _S1229 = sqrt(min(_S1223 * 0.5f * (1.3400000333786011f * _S1224 / max(- _S1228, 9.9999997473787516e-05f) - 1.0f), 1.0f));

#line 814
        through_5 = through_4;

#line 814
        throughRoughness_0 = _S1229;

#line 813
    }
    else
    {

#line 813
        through_5 = normalize(surface_6.normal_29 * _S1224 - view_29);

#line 813
        throughRoughness_0 = 1.0f;

#line 813
    }

#line 813
    float3 _S1230 = SeaBelowSky_0(int(0), frameIndex_7, int(0), position_39, through_5, throughRoughness_0);

#line 813
    bool shown_3;

#line 820
    if(TracedReflectionsOn_0())
    {

#line 820
        shown_3 = TracedGlossyHere_0();

#line 820
    }
    else
    {

#line 820
        shown_3 = false;

#line 820
    }

#line 820
    float3 sky_1;

#line 820
    float tracedShare_0;

#line 820
    if(shown_3)
    {
        if(debugView_2 == 0U)
        {

#line 822
            shown_3 = true;

#line 822
        }
        else
        {

#line 822
            shown_3 = debugView_2 == 13U;

#line 822
        }

#line 822
        if(shown_3)
        {

#line 822
            shown_3 = true;

#line 822
        }
        else
        {

#line 822
            shown_3 = debugView_2 == 15U;

#line 822
        }

#line 822
        if(shown_3)
        {

#line 822
            shown_3 = true;

#line 822
        }
        else
        {

#line 822
            shown_3 = debugView_2 == 37U;

#line 822
        }

        float strength_2 = (1.0f - foam_1) * surface_6.occlusion_1 * throughShare_0;
        if(shown_3)
        {

#line 825
            tracedShare_0 = TracedGlossyShare_0(throughRoughness_0, strength_2);

#line 825
        }
        else
        {

#line 825
            tracedShare_0 = 0.0f;

#line 825
        }
        if(tracedShare_0 > 0.0f)
        {

#line 826
            sky_1 = _S1230 * (1.0f - tracedShare_0);

#line 826
        }
        else
        {

#line 826
            sky_1 = _S1230;

#line 826
        }

#line 820
    }
    else
    {

#line 820
        tracedShare_0 = 0.0f;

#line 820
        sky_1 = _S1230;

#line 820
    }

#line 837
    if(debugView_2 == 37U)
    {

#line 838
        if(tracedShare_0 > 0.0f)
        {

#line 838
            through_5 = (float3)0.0f;

#line 838
        }
        else
        {

#line 838
            through_5 = float3(1.0f, 0.0f, 1.0f);

#line 838
        }

#line 838
        return through_5;
    }

#line 839
    float _S1231 = 1.0f - foam_1;

#line 839
    float3 water_1 = _S1231 * surface_6.occlusion_1 * (reflectedShare_0 * _S1227 + throughShare_0 * 1.7956000566482544f * sky_1);
    if(debugView_2 == 15U)
    {

#line 841
        return water_1;
    }

#line 842
    float3 result_18 = water_1 + foam_1 * surface_6.occlusion_1 * (0.40000000596046448f * OceanEnvironmentAt_0(frameIndex_7, int(0), 0.0f, - up_1) + 0.60000002384185791f * EnvironmentIrradiance_0(int(0), up_1, position_39.y));
    if(debugView_2 == 13U)
    {

#line 844
        return result_18;
    }

#line 844
    float3 result_19;
    if(debugView_2 == 12U)
    {

#line 845
        result_19 = (float3)0.0f;

#line 845
    }
    else
    {

#line 845
        result_19 = result_18;

#line 845
    }



    float2 alphas_2 = (float2)_S1223;
    if((surface_6.anisotropy_2) > 0.0f)
    {

#line 851
        alphas_2[int(0)] = lerp(_S1223, 1.0f, surface_6.anisotropy_2 * surface_6.anisotropy_2);

#line 850
    }

    float2 _S1232 = max(alphas_2, (float2)sqrt(2.0f * _S1225[int(0)].slopeVariance_0));
    uint clusterFirst_1;
    uint clusterCount_1;
    bool _S1233 = ClusterLights_0(position_39, clusterFirst_1, clusterCount_1);

#line 855
    uint clusterIt_1 = 0U;
    for(;;)
    {

#line 856
        if(clusterIt_1 < clusterCount_1)
        {
        }
        else
        {

#line 856
            break;
        }

#line 856
        uint lightIt_2;

        if(_S1233)
        {

#line 858
            lightIt_2 = gSetModelInstances_gClusterLights_0[frameIndex_7].Load(clusterFirst_1 + clusterIt_1);

#line 858
        }
        else
        {

#line 858
            lightIt_2 = clusterIt_1;

#line 858
        }
        LightData_0 light_22 = gSetModelInstances_gLights_0.Load(lightIt_2);
        float3 toLight_13;
        float _S1234 = LightFalloff_0(light_22, position_39, toLight_13);

#line 861
        if(_S1234 <= 0.0f)
        {

#line 862
            clusterIt_1 = clusterIt_1 + 1U;

#line 856
            continue;
        }

#line 863
        float3 _S1235 = (float3)0.0f;

#line 863
        float3 attenuation_7;

#line 863
        float3 lit_12;

#line 863
        float both_1;

        if((dot(toLight_13, up_1)) > 0.0f)
        {
            float3 _S1236 = LightAttenuation_0(lightIt_2, light_22, position_39, up_1, toLight_13);

            float3 facet_0 = - (toLight_13 + 1.3400000333786011f * view_29);
            if((dot(facet_0, up_1)) < 0.0f)
            {

#line 870
                through_5 = - facet_0;

#line 870
            }
            else
            {

#line 870
                through_5 = facet_0;

#line 870
            }

#line 870
            float3 facet_1 = normalize(through_5);
            float iDotH_0 = dot(toLight_13, facet_1);
            float oDotH_0 = dot(view_29, facet_1);
            if(iDotH_0 > 0.0f)
            {

#line 873
                shown_3 = oDotH_0 < 0.0f;

#line 873
            }
            else
            {

#line 873
                shown_3 = false;

#line 873
            }

#line 873
            if(shown_3)
            {
                float _S1237 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, view_29));

#line 875
                float _S1238 = OceanLobeSeen_0(_S1232, SeaBelowLocal_0(surface_6, up_1, toLight_13));

#line 875
                bool _S1239;
                if(_S1237 > 0.0f)
                {

#line 876
                    _S1239 = _S1238 > 0.0f;

#line 876
                }
                else
                {

#line 876
                    _S1239 = false;

#line 876
                }

#line 876
                if(_S1239)
                {

#line 876
                    both_1 = 1.0f / (1.0f / _S1237 + 1.0f / _S1238 - 1.0f);

#line 876
                }
                else
                {

#line 876
                    both_1 = 0.0f;

#line 876
                }
                float denominator_0 = iDotH_0 + 1.3400000333786011f * oDotH_0;

#line 877
                attenuation_7 = (float3)(_S1231 * iDotH_0 * - oDotH_0 / _S1224 * 1.7956000566482544f * (1.0f - OceanFresnelIn_0(iDotH_0)) * both_1 * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, up_1, facet_1)) / max(denominator_0 * denominator_0, 9.99999993922529029e-09f));

#line 873
            }
            else
            {

#line 873
                attenuation_7 = _S1235;

#line 873
            }

#line 881
            float3 lit_13 = attenuation_7 + foam_1 * 0.60000002384185791f / 3.1415927410125732f * dot(toLight_13, up_1);

#line 881
            attenuation_7 = _S1236;

#line 881
            lit_12 = lit_13;

#line 865
        }
        else
        {

#line 885
            float3 _S1240 = LightAttenuationWater_1(lightIt_2, light_22, position_39, surface_6.geometryNormal_7, toLight_13);

            if((dot(surface_6.normal_29, toLight_13)) > 0.0f)
            {
                float3 halfway_0 = normalize(toLight_13 + view_29);
                float _S1241 = OceanLobeSeen_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_29, view_29));

#line 890
                float _S1242 = OceanLobeSeen_0(_S1232, SeaBelowLocal_0(surface_6, surface_6.normal_29, toLight_13));
                if(_S1241 > 0.0f)
                {

#line 891
                    shown_3 = _S1242 > 0.0f;

#line 891
                }
                else
                {

#line 891
                    shown_3 = false;

#line 891
                }

#line 891
                if(shown_3)
                {

#line 891
                    both_1 = 1.0f / (1.0f / _S1241 + 1.0f / _S1242 - 1.0f);

#line 891
                }
                else
                {

#line 891
                    both_1 = 0.0f;

#line 891
                }

#line 891
                attenuation_7 = (float3)(_S1231 * OceanFresnelOut_0(saturate(dot(view_29, halfway_0))) * OceanLobeDistribution_0(alphas_2, SeaBelowLocal_0(surface_6, surface_6.normal_29, halfway_0)) * both_1 / (4.0f * _S1224));

#line 887
            }
            else
            {

#line 887
                attenuation_7 = _S1235;

#line 887
            }

#line 895
            float3 lit_14 = attenuation_7 + foam_1 * 0.40000000596046448f / 3.1415927410125732f * saturate(- dot(toLight_13, up_1));

#line 895
            attenuation_7 = _S1240;

#line 895
            lit_12 = lit_14;

#line 865
        }

#line 865
        result_19 = result_19 + lit_12 * light_22.intensity_0.xyz * attenuation_7;

#line 856
        clusterIt_1 = clusterIt_1 + 1U;

#line 856
    }

#line 899
    return result_19;
}


#line 203 "src/gfx/shaders/traced.slang"
bool TracedRefractionsOn_0()
{
    return ((gPushConstants_0.traced_0) & 2U) != 0U;
}


#line 35 "src/gfx/shaders/fragment.slang"
bool FragmentHelper_0()
{



    bool _S1243 = (IsHelperLane());

#line 40
    return _S1243;
}


#line 522 "src/gfx/shaders/ocean.h"
float OceanSeenSlope_0(float sigma_1, float steepness_0)
{
    float c_3 = steepness_0 / sigma_1;
    float cdf_0 = OceanNormalCdf_0(c_3);
    return sigma_1 * cdf_0 / (c_3 * cdf_0 + OceanNormalPdf_0(c_3));
}


#line 237 "src/gfx/shaders/shading.slang"
float3 ReflectionNormal_0(Surface_0 surface_7, float3 view_30)
{
    if((surface_7.anisotropy_2) <= 0.0f)
    {

#line 240
        return surface_7.normal_29;
    }

#line 241
    if((surface_7.sea_3) > 0.0f)
    {

#line 241
        float _S1244 = surface_7.roughness_11;

        float _S1245 = max(_S1244 * _S1244, 0.0010000000474974513f);
        float alphaT_0 = lerp(_S1245, 1.0f, surface_7.anisotropy_2 * surface_7.anisotropy_2);
        float sigma_2 = sqrt(0.5f * max(alphaT_0 * alphaT_0 - _S1245 * _S1245, 0.0f));
        float along_7 = dot(surface_7.anisotropyT_0, view_30);
        float _S1246 = abs(along_7);

#line 247
        if((sigma_2 * _S1246) < 9.99999997475242708e-07f)
        {

#line 248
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


#line 208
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


#line 104 "src/gfx/shaders/traced.slang"
float TracedShare_0(float roughness_15)
{
    return 1.0f - smoothstep(0.15000000596046448f, 0.40000000596046448f, roughness_15);
}


float TracedShare_1(float roughness_16, float strength_4)
{
    return TracedShare_0(roughness_16) * smoothstep(0.004999999888241291f, 0.014999999664723873f, strength_4);
}


#line 338 "src/gfx/shaders/shading.slang"
void SharpReflections_0(Surface_0 surface_10, float3 view_33, out float3 base_3, out float baseShare_0, out float3 coat_0, out float coatShare_0)
{
    float3 reflectionNormal_0 = ReflectionNormal_0(surface_10, view_33);
    base_3 = DominantDirection_0(reflectionNormal_0, reflect(- view_33, reflectionNormal_0), surface_10.roughness_11);
    float coatStrength_0;
    float3 _S1248 = ClearcoatReflected_0(surface_10, view_33, coatStrength_0);

#line 343
    coat_0 = _S1248;

#line 343
    bool traced_1;
    if(TracedReflectionsOn_0())
    {

#line 344
        traced_1 = !TracedGlossyHere_0();

#line 344
    }
    else
    {

#line 344
        traced_1 = false;

#line 344
    }

#line 344
    if(traced_1)
    {

#line 344
        traced_1 = ((gPushConstants_0.traced_0) & 512U) != 0U;

#line 344
    }
    else
    {

#line 344
        traced_1 = false;

#line 344
    }

#line 344
    float _S1249;
    if(traced_1)
    {

#line 345
        _S1249 = TracedShare_1(surface_10.roughness_11, Luminance_0(EnvironmentSpecular_0(surface_10, view_33)) * surface_10.occlusion_1);

#line 345
    }
    else
    {

#line 345
        _S1249 = 0.0f;

#line 345
    }

#line 345
    baseShare_0 = _S1249;
    if(traced_1)
    {

#line 346
        traced_1 = (surface_10.clearcoat_1) > 0.0f;

#line 346
    }
    else
    {

#line 346
        traced_1 = false;

#line 346
    }

#line 346
    if(traced_1)
    {

#line 346
        _S1249 = TracedShare_1(surface_10.clearcoatRoughness_0, coatStrength_0);

#line 346
    }
    else
    {

#line 346
        _S1249 = 0.0f;

#line 346
    }

#line 346
    coatShare_0 = _S1249;
    return;
}


#line 83 "src/gfx/shaders/transmission.slang"
float3 TransmittedRay_0(float3 normal_31, float3 view_34, float ior_2)
{
    float3 _S1250 = - view_34;

#line 85
    float3 ray_2 = refract(_S1250, normal_31, 1.0f / max(ior_2, 9.9999997473787516e-05f));

#line 85
    float3 ray_3;
    if((dot(ray_2, ray_2)) == 0.0f)
    {

#line 86
        ray_3 = _S1250;

#line 86
    }
    else
    {

#line 86
        ray_3 = ray_2;

#line 86
    }

    return normalize(ray_3);
}


#line 107
bool TransmissionSolid_0(float thickness_2)
{

#line 107
    bool _S1251;

    if(thickness_2 > 0.0f)
    {

#line 109
        _S1251 = true;

#line 109
    }
    else
    {

#line 109
        _S1251 = ((gPushConstants_0.traced_0) & 16U) != 0U;

#line 109
    }

#line 109
    return _S1251;
}


#line 133
float3 TransmittedLobeRay_0(float3 normal_32, float3 view_35, float roughness_17, float ior_3, bool solid_0, uint sample_5)
{
    float3 sharp_0 = TransmittedRay_0(normal_32, view_35, ior_3);
    float _S1252 = max(roughness_17 * roughness_17, 0.0010000000474974513f);

#line 136
    float3 into_0;
    if((abs(normal_32.z)) < 0.99900001287460327f)
    {

#line 137
        into_0 = cross(float3(0.0f, 0.0f, 1.0f), normal_32);

#line 137
    }
    else
    {

#line 137
        into_0 = cross(float3(1.0f, 0.0f, 0.0f), normal_32);

#line 137
    }

#line 137
    float3 tangent_4 = normalize(into_0);
    float3 bitangent_1 = cross(normal_32, tangent_4);
    float3 local_2 = normalize(float3(dot(view_35, tangent_4), dot(view_35, bitangent_1), max(dot(view_35, normal_32), 9.9999997473787516e-05f)));

    float2 u_3 = TracedRandom_0(gFragmentPixel_0, TracedFrame_0() * 3U + sample_5);
    u_3[int(0)] = u_3[int(0)] * 0.97000002861022949f;
    float3 h_1 = TracedVisibleNormal_0(local_2, _S1252, u_3);

    float3 _S1253 = - view_35;

#line 145
    float3 into_1 = refract(_S1253, normalize(h_1.x * tangent_4 + h_1.y * bitangent_1 + h_1.z * normal_32), 1.0f / max(ior_3, 9.9999997473787516e-05f));

#line 145
    bool _S1254;
    if((dot(into_1, into_1)) == 0.0f)
    {

#line 146
        _S1254 = true;

#line 146
    }
    else
    {

#line 146
        _S1254 = (dot(into_1, normal_32)) >= 0.0f;

#line 146
    }

#line 146
    if(_S1254)
    {

#line 146
        into_0 = sharp_0;

#line 146
    }
    else
    {

#line 146
        into_0 = into_1;

#line 146
    }

    float3 into_2 = normalize(into_0);
    if(solid_0)
    {

#line 150
        return into_2;
    }

#line 151
    float3 through_6 = refract(into_2, normal_32, ior_3);
    if((dot(through_6, through_6)) == 0.0f)
    {

#line 152
        into_0 = _S1253;

#line 152
    }
    else
    {

#line 152
        into_0 = normalize(through_6);

#line 152
    }

#line 152
    return into_0;
}


#line 115
float TransmittedTracedShare_0(float roughness_18, float ior_4)
{
    return TracedShare_0(roughness_18 * saturate(ior_4 * 2.0f - 2.0f));
}


#line 421 "src/gfx/shaders/fragment.slang"
float TransmittedInView_0(float3 _S1255, uint _S1256, uint _S1257, out float2 _S1258)
{

#line 96 "src/gfx/shaders/transmission.slang"
    float4 clip_18 = mul(gSetView_gViewData_0[_S1256][_S1257].viewProjection_1, float4(_S1255, 1.0f));
    float _S1259 = clip_18.w;

#line 97
    float2 _S1260;

#line 97
    if(_S1259 > 0.0f)
    {

#line 97
        _S1260 = clip_18.xy / _S1259 * 0.5f + 0.5f;

#line 97
    }
    else
    {

#line 97
        _S1260 = (float2)-1.0f;

#line 97
    }

#line 97
    _S1258 = _S1260;
    float2 _S1261 = min(_S1260, 1.0f - _S1260);
    return saturate(min(_S1261.x, _S1261.y) / 0.05000000074505806f);
}


#line 248
bool TransmittedTraced_0(float3 normal_33, float3 view_36, float3 position_40, float roughness_19, float ior_5, float thickness_3, uint viewId_5, uint sample_6, out float3 direction_23)
{

    float3 ray_4 = TransmittedRay_0(normal_33, view_36, ior_5);
    direction_23 = TransmittedLobeRay_0(normal_33, view_36, roughness_19, ior_5, TransmissionSolid_0(thickness_3), sample_6);
    float2 local_3;

#line 253
    bool _S1262;
    if(TracedRefractionsOn_0())
    {

#line 254
        _S1262 = !TracedGlossyHere_0();

#line 254
    }
    else
    {

#line 254
        _S1262 = false;

#line 254
    }

#line 254
    if(_S1262)
    {

#line 255
        if((TransmittedTracedShare_0(roughness_19, ior_5)) > 0.0f)
        {

#line 255
            _S1262 = true;

#line 255
        }
        else
        {

#line 255
            _S1262 = (TransmittedInView_0(position_40 + ray_4 * thickness_3, gPushConstants_0.frameIndex_0, viewId_5, local_3)) < 1.0f;

#line 255
        }

#line 254
    }
    else
    {

#line 254
        _S1262 = false;

#line 254
    }

#line 254
    return _S1262;
}


#line 343 "src/gfx/shaders/traced.slang"
struct TracedCone_0
{
    float width_3;
    float spread_13;
};



TracedCone_0 TracedPixelCone_0(float3 position_41)
{

#line 351
    StructuredBuffer<ViewData_0 > _S1263 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];

#line 351
    uint _S1264 = gShadingViewId_0;


    float4 clip_19 = mul(_S1263[_S1264].viewProjection_1, float4(position_41, 1.0f));
    float3 ndc_3 = clip_19.xyz / clip_19.w;
    float4 beside_2 = mul(_S1263[_S1264].inverseViewProjection_1, float4(ndc_3.x, ndc_3.y + 2.0f / max(_S1263[_S1264].viewport_0.w, 1.0f), ndc_3.z, 1.0f));
    TracedCone_0 cone_3;
    float _S1265 = max(distance(beside_2.xyz / beside_2.w, position_41), 9.99999997475242708e-07f);

#line 358
    cone_3.width_3 = _S1265;
    cone_3.spread_13 = _S1265 / max(distance(_S1263[_S1264].eyePosition_0.xyz, position_41), 9.99999997475242708e-07f);
    return cone_3;
}


#line 1547
float3 TracedAboveGeometry_0(float3 direction_24, float3 geometryNormal_9)
{
    float below_9 = dot(direction_24, geometryNormal_9) - 0.019999999552965164f;

#line 1549
    float3 _S1266;
    if(below_9 < 0.0f)
    {

#line 1550
        _S1266 = normalize(direction_24 - geometryNormal_9 * below_9);

#line 1550
    }
    else
    {

#line 1550
        _S1266 = direction_24;

#line 1550
    }

#line 1550
    return _S1266;
}


#line 110 "src/gfx/shaders/caustics.slang"
float GlassRounding_0(float3 position_42, float3 origin_13)
{
    float3 _S1267 = max(abs(position_42), abs(origin_13));
    return 9.9999997473787516e-06f * max(max(_S1267.x, max(_S1267.y, _S1267.z)), 1.0f);
}


#line 218 "src/gfx/shaders/traced.slang"
uint GlassSurfaceCount_0()
{
    uint count_5 = ((gPushConstants_0.traced_0) >> 10U) & 15U;

#line 220
    uint _S1268;
    if(count_5 == 0U)
    {

#line 221
        _S1268 = 8U;

#line 221
    }
    else
    {

#line 221
        _S1268 = min(count_5, 15U);

#line 221
    }

#line 221
    return _S1268;
}


#line 248
uint MetalBounceCount_0(bool reflection_0)
{

#line 248
    uint shift_1;

    if(reflection_0)
    {

#line 250
        shift_1 = 14U;

#line 250
    }
    else
    {

#line 250
        shift_1 = 16U;

#line 250
    }
    return min(((gPushConstants_0.traced_0) >> shift_1) & 3U, 3U);
}


#line 66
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

#line 82
    lobe_1.position_43 = _S1269;
    float3 _S1270 = float3(0.0f, 0.0f, 1.0f);

#line 83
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


#line 57
static float3 gTracedHitEmission_0;

static bool gTracedHitEmitter_0;


#line 634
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

#line 650
    TracedIndirectRequest_0 request_0;

#line 650
    request_0.wanted_0 = false;

#line 650
    request_0.position_44 = _S1271;

#line 650
    request_0.normal_35 = _S1271;

#line 650
    request_0.direction_26 = _S1271;

#line 650
    request_0.roughness_20 = 0.0f;

#line 650
    request_0.nearNormal_0 = _S1271;

#line 650
    request_0.nearBias_0 = 0.0f;

#line 650
    request_0.width_4 = 0.0f;

#line 650
    request_0.diffuse_1 = _S1271;

#line 650
    request_0.specular_2 = _S1271;
    request_0.wanted_0 = false;
    return request_0;
}


#line 243
bool GlassReflectionsOn_0()
{

#line 243
    bool _S1272;

    if(!Skipped_0(1024U))
    {

#line 245
        _S1272 = ((gPushConstants_0.traced_0) & 262144U) != 0U;

#line 245
    }
    else
    {

#line 245
        _S1272 = false;

#line 245
    }

#line 245
    return _S1272;
}


#line 366
float TracedConeLevel_0(TextureView_0 view_38, float4  texCoords_0[int(3)], float worldArea_0, float width_5)
{
    float2 uv0_0 = ViewTexCoord_0(view_38, texCoords_0[int(0)]);
    float2 uv1_1 = ViewTexCoord_0(view_38, texCoords_0[int(1)]);
    float2 uv2_0 = ViewTexCoord_0(view_38, texCoords_0[int(2)]);
    float _S1273 = uv0_0.x;

#line 371
    float _S1274 = uv0_0.y;

#line 371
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

#line 385
    float _S1276 = TracedConeLevel_0(view_39, texCoords_1, worldArea_1, width_6);

#line 385
    float4 _S1277 = SampleViewLevel_0(view_39, _S1275, _S1276);

#line 385
    return _S1277;
}


#line 43 "src/gfx/shaders/tracedshadows.slang"
uint ShadowHash_0(uint2 v_8)
{

    uint2 _S1278 = v_8 * 1664525U + 1013904223U;

#line 43
    uint2 _S1279 = _S1278;



    _S1279[int(0)] = _S1279[int(0)] + _S1278.y * 1664525U;
    _S1279[int(1)] = _S1279[int(1)] + _S1279.x * 1664525U;
    uint2 _S1280 = _S1279 ^ (_S1279 >> 16U);

#line 49
    _S1279 = _S1280;
    _S1279[int(0)] = _S1279[int(0)] + _S1280.y * 1664525U;
    _S1279[int(1)] = _S1279[int(1)] + _S1279.x * 1664525U;
    uint2 _S1281 = _S1279 ^ (_S1279 >> 16U);

#line 52
    _S1279 = _S1281;
    return (_S1281.x) ^ (_S1281.y);
}


#line 58 "src/gfx/shaders/emitters.slang"
struct EmitterRandom_0
{
    uint state_0;
};


#line 72
EmitterRandom_0 EmitterRandomAt_0(uint2 place_13, uint seed_5)
{
    EmitterRandom_0 random_3;
    random_3.state_0 = ShadowHash_0(place_13 ^ uint2(seed_5 * 2654435769U, seed_5 * 2246822507U));
    return random_3;
}


#line 63
float EmitterRandom_Next_0(inout EmitterRandom_0 this_0)
{
    uint _S1282 = this_0.state_0 * 747796405U + 2891336453U;

#line 65
    this_0.state_0 = _S1282;
    uint word_1 = ((_S1282 >> ((_S1282 >> 28U) + 4U)) ^ _S1282) * 277803737U;

    return float(((word_1 >> 22U) ^ word_1) >> 8U) * 5.9604644775390625e-08f;
}


#line 1639 "src/gfx/shaders/traced.slang"
float3 TracedLobeReflection_0(float3 normal_36, float3 view_40, float alpha_2, float2 u_4)
{

#line 1639
    float3 _S1283;

    if((abs(normal_36.z)) < 0.99900001287460327f)
    {

#line 1641
        _S1283 = cross(float3(0.0f, 0.0f, 1.0f), normal_36);

#line 1641
    }
    else
    {

#line 1641
        _S1283 = cross(float3(1.0f, 0.0f, 0.0f), normal_36);

#line 1641
    }

#line 1641
    float3 tangent_5 = normalize(_S1283);
    float3 bitangent_2 = cross(normal_36, tangent_5);

    float3 h_2 = TracedVisibleNormal_0(normalize(float3(dot(view_40, tangent_5), dot(view_40, bitangent_2), max(dot(view_40, normal_36), 9.9999997473787516e-05f))), alpha_2, u_4);
    float3 _S1284 = - view_40;

#line 1645
    float3 direction_27 = reflect(_S1284, h_2.x * tangent_5 + h_2.y * bitangent_2 + h_2.z * normal_36);
    if((dot(direction_27, normal_36)) > 0.0f)
    {

#line 1646
        _S1283 = direction_27;

#line 1646
    }
    else
    {

#line 1646
        _S1283 = reflect(_S1284, normal_36);

#line 1646
    }

#line 1646
    return _S1283;
}


#line 93 "src/gfx/shaders/caustics.slang"
struct GlassPath_0
{
    float3 origin_14;
    float3 direction_28;
    float3 throughput_0;
    bool inside_2;
    float3 attenuationColor_2;
    float attenuationDistance_1;
};


#line 1083 "src/gfx/shaders/traced.slang"
bool TracedMirror_0(inout GlassPath_0 path_0, BvhHit_0 hit_13, uint bounce_3, float coneWidth_0, out TracedLobe_0 lobe_2)
{
    lobe_2 = TracedLobeNone_0();

#line 1085
    bool _S1285;
    if(!BvhHitSomething_0(hit_13))
    {

#line 1086
        _S1285 = true;

#line 1086
    }
    else
    {

#line 1086
        _S1285 = hit_13.capped_0;

#line 1086
    }

#line 1086
    if(_S1285)
    {

#line 1086
        _S1285 = true;

#line 1086
    }
    else
    {

#line 1086
        if(!hit_13.frontFace_0)
        {

#line 1086
            _S1285 = ((hit_13.flags_3) & 1U) == 0U;

#line 1086
        }
        else
        {

#line 1086
            _S1285 = false;

#line 1086
        }

#line 1086
    }

#line 1086
    if(_S1285)
    {

#line 1087
        return false;
    }

#line 1088
    uint _S1286 = (hit_13.flags_3) >> 8U;

#line 1088
    float _S1287 = gSetMaterial_gMaterialData_0[_S1286].metallic_0;

    if((gSetMaterial_gMaterialData_0[_S1286].metallic_0) < 0.5f)
    {

#line 1090
        _S1285 = true;

#line 1090
    }
    else
    {

#line 1090
        _S1285 = ((gSetMaterial_gMaterialData_0[_S1286].flags_0) & 512U) != 0U;

#line 1090
    }

#line 1090
    if(_S1285)
    {

#line 1091
        return false;
    }
    VertexP3fN3fTa4fT014fC4f_0 _S1288 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1289 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1290 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_13.firstIndex_0 + 2U));

    float _S1291 = hit_13.barycentrics_0.x;

#line 1097
    float _S1292 = hit_13.barycentrics_0.y;

#line 1097
    float _S1293 = 1.0f - _S1291 - _S1292;

#line 1097
    float3 weights_3 = float3(_S1293, _S1291, _S1292);
    float4  texCoords_2[int(3)] = { _S1288.texCoord01_0, _S1289.texCoord01_0, _S1290.texCoord01_0 };
    float3  positions_0[int(3)];

#line 1099
    positions_0[int(0)] = _S1288.position_0;

#line 1099
    positions_0[int(1)] = _S1289.position_0;

#line 1099
    positions_0[int(2)] = _S1290.position_0;
    float3 view_41 = - path_0.direction_28;

#line 1100
    float3 geometryNormal_11;
    if((dot(hit_13.normal_2, view_41)) >= 0.0f)
    {

#line 1101
        geometryNormal_11 = hit_13.normal_2;

#line 1101
    }
    else
    {

#line 1101
        geometryNormal_11 = - hit_13.normal_2;

#line 1101
    }

#line 1101
    float3 normal_37;

    if((hit_13.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_7 = gSetModelInstances_gModelInstances_0[gPushConstants_0.frameIndex_0].Load(hit_13.modelInstance_0);

#line 1105
        uint cornerIt_4 = 0U;
        for(;;)
        {

#line 1106
            if(cornerIt_4 < 3U)
            {
            }
            else
            {

#line 1106
                break;
            }

#line 1107
            positions_0[cornerIt_4] = mul(instance_7.modelTransform_0, float4(positions_0[cornerIt_4], 1.0f)).xyz;

#line 1106
            cornerIt_4 = cornerIt_4 + 1U;

#line 1106
        }

        float3 interpolated_0 = _S1288.normal_1 * _S1293 + _S1289.normal_1 * _S1291 + _S1290.normal_1 * _S1292;
        if((dot(interpolated_0, interpolated_0)) > 9.99999993922529029e-09f)
        {
            float3 placed_0 = normalize(mul(instance_7.inverseTransposeModelTransform_0, float4(interpolated_0, 0.0f)).xyz);
            if((dot(placed_0, geometryNormal_11)) < 0.0f)
            {

#line 1112
                normal_37 = - placed_0;

#line 1112
            }
            else
            {

#line 1112
                normal_37 = placed_0;

#line 1112
            }

#line 1109
        }
        else
        {

#line 1109
            normal_37 = geometryNormal_11;

#line 1109
        }

#line 1103
    }
    else
    {

#line 1103
        normal_37 = geometryNormal_11;

#line 1103
    }

#line 1115
    float worldArea_2 = length(cross(positions_0[int(1)] - positions_0[int(0)], positions_0[int(2)] - positions_0[int(0)])) * 0.5f;

#line 1115
    float roughness_21 = gSetMaterial_gMaterialData_0[_S1286].roughness_0;

#line 1115
    uint _S1294 = gSetMaterial_gMaterialData_0[_S1286].flags_0;

#line 1115
    float metallic_4;

#line 1115
    float roughness_22;


    if(((gSetMaterial_gMaterialData_0[_S1286].flags_0) & 32U) != 0U)
    {
        float4 _S1295 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1286].metallicRoughnessView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);

#line 1120
        float2 sample_7 = _S1295.xy;
        float roughness_23 = roughness_21 * sample_7.x;

#line 1121
        metallic_4 = _S1287 * sample_7.y;

#line 1121
        roughness_22 = roughness_23;

#line 1118
    }
    else
    {

#line 1118
        metallic_4 = _S1287;

#line 1118
        roughness_22 = roughness_21;

#line 1118
    }

#line 1124
    if(metallic_4 < 0.5f)
    {

#line 1124
        _S1285 = true;

#line 1124
    }
    else
    {

#line 1124
        _S1285 = roughness_22 > 0.44999998807907104f;

#line 1124
    }

#line 1124
    if(_S1285)
    {

#line 1125
        return false;
    }

#line 1126
    float3 color_11 = (_S1288.color_1.xyz * _S1293 + _S1289.color_1.xyz * _S1291 + _S1290.color_1.xyz * _S1292) * gSetMaterial_gMaterialData_0[_S1286].color_0.xyz;

#line 1126
    float3 color_12;
    if((_S1294 & 1U) != 0U)
    {

#line 1128
        float4 _S1296 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1286].baseColorView_0, texCoords_2, weights_3, worldArea_2, coneWidth_0);

#line 1128
        color_12 = color_11 * _S1296.xyz;

#line 1127
    }
    else
    {

#line 1127
        color_12 = color_11;

#line 1127
    }

    float3 position_45 = path_0.origin_14 + path_0.direction_28 * hit_13.t_0;

    float3 specular_3 = EnvironmentBrdf_0(lerp((float3)0.039999999105930328f, color_12, (float3)metallic_4), 1.0f, roughness_22, max(dot(normal_37, view_41), 9.9999997473787516e-05f));
    float _S1297 = max(roughness_22 * roughness_22, 0.0010000000474974513f);


    EmitterRandom_0 random_4 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(15470U + bounce_3 * 40503U, 42319U), TracedFrame_0());
    float _S1298 = EmitterRandom_Next_0(random_4);

#line 1136
    float _S1299 = EmitterRandom_Next_0(random_4);

#line 1136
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


#line 171 "src/gfx/shaders/caustics.slang"
float3 GlassPlacedNormal_0(float3 vertexNormal_0, BvhHit_0 glass_1, uint frameIndex_8)
{

#line 171
    float3 normal_38;


    if((glass_1.normalInstance_0) != 4294967295U)
    {
        float3 normal_39 = normalize(mul(gSetModelInstances_gModelInstances_0[frameIndex_8].Load(glass_1.normalInstance_0).inverseTransposeModelTransform_0, float4(vertexNormal_0, 0.0f)).xyz);
        float _S1300 = dot(normal_39, glass_1.normal_2);

#line 177
        if(_S1300 > 0.0f)
        {

#line 177
            normal_38 = normal_39;

#line 177
        }
        else
        {

#line 177
            if(_S1300 < 0.0f)
            {

#line 177
                normal_38 = - normal_39;

#line 177
            }
            else
            {

#line 177
                normal_38 = glass_1.normal_2;

#line 177
            }

#line 177
        }

#line 174
    }
    else
    {

#line 174
        normal_38 = glass_1.normal_2;

#line 174
    }

#line 179
    if(all(isfinite(normal_38)))
    {
    }
    else
    {

#line 179
        normal_38 = glass_1.normal_2;

#line 179
    }

#line 179
    return normal_38;
}


#line 144
bool GlassFlat_0(float3  normals_0[int(3)], float3  positions_1[int(3)], out float radius_4)
{
    float3 a_8 = normalize(normals_0[int(0)]);
    float3 b_7 = normalize(normals_0[int(1)]);
    float3 c_4 = normalize(normals_0[int(2)]);
    radius_4 = 1.00000001504746622e+30f;
    if(!((min(dot(a_8, b_7), min(dot(b_7, c_4), dot(a_8, c_4)))) < 0.99996191263198853f))
    {

#line 151
        return true;
    }


    radius_4 = 1.0f / max(max(length(a_8 - b_7) / max(length(positions_1[int(0)] - positions_1[int(1)]), 1.00000000317107685e-30f), max(length(b_7 - c_4) / max(length(positions_1[int(1)] - positions_1[int(2)]), 1.00000000317107685e-30f), length(a_8 - c_4) / max(length(positions_1[int(0)] - positions_1[int(2)]), 1.00000000317107685e-30f))), 1.00000000317107685e-30f);
    return false;
}


float GlassPlacedScale_0(BvhHit_0 glass_2, uint frameIndex_9)
{
    if((glass_2.normalInstance_0) == 4294967295U)
    {

#line 163
        return 1.0f;
    }

#line 164
    ModelInstance_0 _S1301 = gSetModelInstances_gModelInstances_0[frameIndex_9].Load(glass_2.normalInstance_0);
    return pow(abs(determinant(float3x3(_S1301.modelTransform_0[int(0)].xyz, _S1301.modelTransform_0[int(1)].xyz, _S1301.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);
}


#line 122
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


#line 205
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

#line 215
    uint cornerIt_5 = 0U;

#line 215
    float3 vertexNormal_1 = _S1303;
    for(;;)
    {

#line 216
        if(cornerIt_5 < 3U)
        {
        }
        else
        {

#line 216
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_5 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_3.firstIndex_0 + cornerIt_5));
        surface_11.texCoord01_9 = surface_11.texCoord01_9 + corner_5.texCoord01_0 * _S1302[cornerIt_5];
        normals_1[cornerIt_5] = corner_5.normal_1;
        positions_2[cornerIt_5] = corner_5.position_0;
        float3 vertexNormal_2 = vertexNormal_1 + corner_5.normal_1 * _S1302[cornerIt_5];
        surface_11.vertexColor_0 = surface_11.vertexColor_0 + corner_5.color_1.xyz * _S1302[cornerIt_5];

#line 216
        cornerIt_5 = cornerIt_5 + 1U;

#line 216
        vertexNormal_1 = vertexNormal_2;

#line 216
    }

#line 225
    surface_11.normal_40 = GlassPlacedNormal_0(vertexNormal_1, glass_3, frameIndex_10);
    bool _S1304 = GlassFlat_0(normals_1, positions_2, surface_11.radius_5);

#line 226
    bool _S1305;

#line 226
    if(_S1304)
    {

#line 226
        _S1305 = true;

#line 226
    }
    else
    {

#line 226
        _S1305 = (glass_3.normalInstance_0) == 4294967295U;

#line 226
    }

#line 226
    surface_11.flat_0 = _S1305;
    if(_S1305)
    {

#line 228
        surface_11.radius_5 = 1.00000001504746622e+30f;

#line 227
    }
    else
    {
        surface_11.radius_5 = surface_11.radius_5 * GlassPlacedScale_0(glass_3, frameIndex_10);

#line 227
    }



    surface_11.normalInstance_1 = glass_3.normalInstance_0;
    float _S1306 = max(surface_11.material_0.specularColor_0.w, 1.0f);

#line 232
    surface_11.ior_6 = _S1306;
    float _S1307 = (_S1306 - 1.0f) / (_S1306 + 1.0f);
    surface_11.f0_5 = _S1307 * _S1307;
    surface_11.eps_0 = GlassRounding_0(surface_11.position_46, origin_15);
    return surface_11;
}


#line 249
bool GlassPathStep_0(inout GlassPath_0 path_1, GlassSurface_0 surface_12, uint frameIndex_11, bool alongPath_0)
{

#line 260
    if(path_1.inside_2)
    {

#line 266
        if(alongPath_0)
        {

#line 267
            path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(path_1.attenuationColor_2, path_1.attenuationDistance_1, distance(path_1.origin_14, surface_12.position_46));

#line 266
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

#line 285
    float3 color_14;
    if(((surface_12.material_0.flags_0) & 1U) != 0U)
    {
        TextureView_0 textureView_0 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.baseColorView_0);
        float4 _S1308 = SampleViewLevel_0(textureView_0, ViewTexCoord_0(textureView_0, surface_12.texCoord01_9), 0.0f);

#line 289
        color_14 = color_13 * _S1308.xyz;

#line 286
    }
    else
    {

#line 286
        color_14 = color_13;

#line 286
    }

#line 286
    float metallic_5;

#line 292
    if(((surface_12.material_0.flags_0) & 32U) != 0U)
    {
        TextureView_0 textureView_1 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.metallicRoughnessView_0);
        float4 _S1309 = SampleViewLevel_0(textureView_1, ViewTexCoord_0(textureView_1, surface_12.texCoord01_9), 0.0f);

#line 295
        metallic_5 = surface_12.material_0.metallic_0 * _S1309.y;

#line 292
    }
    else
    {

#line 292
        metallic_5 = surface_12.material_0.metallic_0;

#line 292
    }

#line 292
    float transmission_1;

#line 297
    if(((surface_12.material_0.flags_0) & 131072U) != 0U)
    {

#line 297
        transmission_1 = surface_12.material_0.transmission_0.x;

#line 297
    }
    else
    {

#line 297
        transmission_1 = 0.0f;

#line 297
    }
    if(((surface_12.material_0.flags_0) & 262144U) != 0U)
    {
        TextureView_0 textureView_2 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.transmissionView_0);
        float4 _S1310 = SampleViewLevel_0(textureView_2, ViewTexCoord_0(textureView_2, surface_12.texCoord01_9), 0.0f);

#line 301
        transmission_1 = transmission_1 * _S1310.x;

#line 298
    }

#line 304
    float _S1311 = 1.0f - FresnelSchlick_0((float3)surface_12.f0_5, 1.0f, saturate(dot(- path_1.direction_28, surface_12.normal_40))).x;

#line 304
    float3 _S1312 = path_1.throughput_0 * (transmission_1 * (1.0f - metallic_5) * color_14 * _S1311);

#line 304
    path_1.throughput_0 = _S1312;
    if(all(_S1312 <= 0.0f))
    {

#line 306
        return false;
    }
    float _S1313 = surface_12.material_0.transmission_0.y;

#line 308
    if(!TransmissionSolid_0(_S1313))
    {
        path_1.throughput_0 = path_1.throughput_0 * _S1311;
        path_1.origin_14 = surface_12.position_46 + path_1.direction_28 * surface_12.eps_0;
        return true;
    }

#line 312
    float thickness_4;

#line 319
    if(((surface_12.material_0.flags_0) & 524288U) != 0U)
    {
        TextureView_0 textureView_3 = gSetMaterial_gTextureViews_0.Load(surface_12.material_0.thicknessView_0);
        float4 _S1314 = SampleViewLevel_0(textureView_3, ViewTexCoord_0(textureView_3, surface_12.texCoord01_9), 0.0f);

#line 322
        thickness_4 = _S1313 * _S1314.x;

#line 319
    }
    else
    {

#line 319
        thickness_4 = _S1313;

#line 319
    }

#line 324
    if((surface_12.normalInstance_1) != 4294967295U)
    {
        ModelInstance_0 _S1315 = gSetModelInstances_gModelInstances_0[frameIndex_11].Load(surface_12.normalInstance_1);

#line 326
        thickness_4 = thickness_4 * pow(abs(determinant(float3x3(_S1315.modelTransform_0[int(0)].xyz, _S1315.modelTransform_0[int(1)].xyz, _S1315.modelTransform_0[int(2)].xyz))), 0.3333333432674408f);

#line 324
    }

#line 329
    if(alongPath_0)
    {
        path_1.attenuationColor_2 = surface_12.material_0.attenuationColor_0.xyz;
        path_1.attenuationDistance_1 = surface_12.material_0.transmission_0.z;

#line 329
    }
    else
    {



        path_1.throughput_0 = path_1.throughput_0 * VolumeAttenuation_0(surface_12.material_0.attenuationColor_0.xyz, surface_12.material_0.transmission_0.z, thickness_4);

#line 329
    }

#line 336
    path_1.direction_28 = normalize(refract(path_1.direction_28, surface_12.normal_40, 1.0f / surface_12.ior_6));
    path_1.origin_14 = surface_12.position_46 - surface_12.normal_40 * surface_12.eps_0;
    path_1.inside_2 = true;
    return true;
}


#line 664 "src/gfx/shaders/emitters.slang"
float3 EmitterUnpackNormal_0(float packed_0)
{
    uint value_3 = uint(packed_0);
    float2 folded_0 = float2(float(value_3 & 2047U), float(value_3 >> 11U)) / 2047.0f * 2.0f - 1.0f;
    float3 _S1316 = float3(folded_0, 1.0f - abs(folded_0.x) - abs(folded_0.y));

#line 668
    float3 normal_41 = _S1316;
    if((_S1316.z) < 0.0f)
    {

#line 670
        normal_41.xy = (1.0f - abs(normal_41.yx)) * select((normal_41.xy) >= 0.0f, (float2)1.0f, (float2)-1.0f);

#line 669
    }

    return normalize(normal_41);
}


#line 25 "src/gfx/shaders/transmission.slang"
float3 TransmissionDecompress_0(float3 color_15, float exposure_2)
{
    return color_15 / max(1.0f - max(max(color_15.x, color_15.y), color_15.z) * exposure_2, 0.0010000000474974513f);
}


#line 580 "src/gfx/shaders/ibl.slang"
float OceanEyeDepth_0(uint view_42)
{
    return gSetGlobalTextures_gTextures_0[151U].Load(int3(int(view_42), int(0), int(0))).w;
}


#line 18 "src/gfx/shaders/fogvolume.slang"
float FogVolumeRate_0(float reach_3, uint sliceCount_1)
{
    return log(max(reach_3, 0.0010000000474974513f) / 2.0f + 1.0f) / float(sliceCount_1 - 1U);
}

float FogVolumeSlice_0(float meters_1, float reach_4, uint sliceCount_2)
{
    return log(max(meters_1, 0.0f) / 2.0f + 1.0f) / FogVolumeRate_0(reach_4, sliceCount_2);
}


#line 475 "src/gfx/shaders/ibl.slang"
bool OceanAirLight_0(out LightData_0 light_23, out float3 toLight_14)
{
    toLight_14 = float3(0.0f, 1.0f, 0.0f);
    float4 _S1317 = (float4)0.0f;

#line 478
    light_23.positionRange_0 = _S1317;

#line 478
    light_23.direction_0 = _S1317;

#line 478
    light_23.intensity_0 = _S1317;

#line 478
    light_23.spotScale_0 = 0.0f;

#line 478
    light_23.spotOffset_0 = 0.0f;

#line 478
    light_23.type_0 = 0U;

#line 478
    light_23.size_0 = 0.0f;

#line 478
    uint airLight_1 = gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0;

    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].airLight_0) == 4294967295U)
    {

#line 481
        return false;
    }

#line 482
    light_23 = gSetModelInstances_gLights_0.Load(airLight_1);
    toLight_14 = - light_23.direction_0.xyz;

#line 483
    bool _S1318;
    if((light_23.type_0) == 0U)
    {

#line 484
        _S1318 = (toLight_14.y) > 0.0f;

#line 484
    }
    else
    {

#line 484
        _S1318 = false;

#line 484
    }

#line 484
    return _S1318;
}


#line 618 "src/gfx/shaders/ocean.h"
float OceanPurePhase_0(float cosine_8)
{

    return (1.0f + 0.92492783069610596f * cosine_8 * cosine_8) / 16.440700531005859f;
}


#line 652
float OceanParticlePhaseSeen_0(float cosine_9)
{
    if(cosine_9 > (cos(0.082199998199939728f)))
    {

#line 655
        return 0.0f;
    }

    float half2_0 = 0.5f * (1.0f - cosine_9);
    float delta_0 = 133.33332824707031f * half2_0;
    float deltaNu_0 = pow(delta_0, -0.29174995422363281f);
    float off_0 = 1.0f - delta_0;

#line 661
    float first_8;

    if((abs(off_0)) < 0.019999999552965164f)
    {

#line 663
        first_8 = (0.18843398988246918f - -0.86368715763092041f * off_0 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_0 / 6.0f) / half2_0) / (12.566370964050293f * deltaNu_0);

#line 663
    }
    else
    {

        float _S1319 = -0.29174995422363281f * off_0;

#line 667
        float _S1320 = 1.0f - deltaNu_0;

#line 667
        first_8 = (_S1319 - _S1320 + (delta_0 * _S1320 - _S1319) / half2_0) / (12.566370964050293f * off_0 * off_0 * deltaNu_0);

#line 663
    }

#line 668
    float back_2 = pow(133.33332824707031f, -0.29174995422363281f);
    return (first_8 + (1.0f - back_2) / (6651.798828125f * back_2) * (3.0f * cosine_9 * cosine_9 - 1.0f)) / 0.45446240901947021f;
}


#line 13 "src/gfx/shaders/aerialperspective.slang"
float AerialPerspectiveSlice_0(float meters_2)
{


    if(meters_2 <= 1.0f)
    {

#line 18
        return max(meters_2, 0.0f);
    }

#line 19
    return min(1.0f + log2(meters_2) / log2(2.0e+05f) * 62.0f, 63.0f);
}


#line 821
struct AerialPerspectiveTaps_0
{
    float3  uvw_1[int(4)];
    float4 weights_4;
    uint count_6;
};


#line 867
float3 AerialPerspectiveRead_0(uint image_1, AerialPerspectiveTaps_0 taps_0)
{

    float3 _S1321 = (float3)0.0f;

#line 870
    uint tapIt_2 = 0U;

#line 870
    float3 value_4 = _S1321;
    for(;;)
    {

#line 871
        if(tapIt_2 < (taps_0.count_6))
        {
        }
        else
        {

#line 871
            break;
        }

#line 871
        uint _S1322 = tapIt_2;
        if((taps_0.weights_4[tapIt_2]) > 0.0f)
        {

#line 872
            value_4 = value_4 + taps_0.weights_4[_S1322] * gSetGlobalTextures_gAerialPerspective_0[image_1].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], taps_0.uvw_1[tapIt_2], 0.0f).xyz;

#line 872
        }

#line 871
        tapIt_2 = tapIt_2 + 1U;

#line 871
    }


    return value_4;
}


#line 81 "src/world/shaders/atmosphere.h"
float SkyAltitudeAlong_0(float r_12, float mu_2, float distance_7)
{

    float _S1323 = 2.0f * r_12;
    return max((distance_7 * (distance_7 + _S1323 * mu_2) + (r_12 - 6360.0f) * (r_12 + 6360.0f)) / (sqrt(max(r_12 * r_12 + distance_7 * distance_7 + _S1323 * distance_7 * mu_2, 0.0f)) + 6360.0f), 0.0f);
}


#line 99
float3 SkyTransmittanceAlong_0(float r_13, float mu_3, float distance_8, float aerosols_1)
{
    float _S1324 = clamp(- r_13 * mu_3, 0.0f, distance_8);
    float3 _S1325 = (float3)0.0f;

#line 102
    uint sideIt_0 = 0U;

#line 102
    float3 depth_11 = _S1325;
    for(;;)
    {

#line 103
        if(sideIt_0 < 2U)
        {
        }
        else
        {

#line 103
            break;
        }
        bool _S1326 = sideIt_0 == 0U;

#line 105
        float start_1;

#line 105
        if(_S1326)
        {

#line 105
            start_1 = 0.0f;

#line 105
        }
        else
        {

#line 105
            start_1 = _S1324;

#line 105
        }

#line 105
        float end_1;
        if(_S1326)
        {

#line 106
            end_1 = _S1324;

#line 106
        }
        else
        {

#line 106
            end_1 = distance_8;

#line 106
        }
        if(!(end_1 > start_1))
        {

#line 108
            sideIt_0 = sideIt_0 + 1U;

#line 103
            continue;
        }

#line 109
        float _S1327 = (end_1 - start_1) / 4.0f;

#line 109
        float from_9 = SkyAltitudeAlong_0(r_13, mu_3, start_1);

#line 109
        uint pieceIt_0 = 1U;

#line 109
        float3 depth_12 = depth_11;

        for(;;)
        {

#line 111
            if(pieceIt_0 <= 4U)
            {
            }
            else
            {

#line 111
                break;
            }
            float to_2 = SkyAltitudeAlong_0(r_13, mu_3, start_1 + float(pieceIt_0) * _S1327);
            float3 depth_13 = depth_12 + SkyMediumAlong_0(from_9, to_2, aerosols_1).extinction_3 * _S1327;

#line 111
            uint _S1328 = pieceIt_0 + 1U;

#line 111
            from_9 = to_2;

#line 111
            pieceIt_0 = _S1328;

#line 111
            depth_12 = depth_13;

#line 111
        }

#line 111
        depth_11 = depth_12;

#line 103
        sideIt_0 = sideIt_0 + 1U;

#line 103
    }

#line 118
    return exp(- depth_11);
}


#line 81 "src/gfx/shaders/aerialperspective.slang"
float AerialPerspectiveShadow_0(uint lightIndex_8, float3 position_47)
{
    uint frameIndex_12 = gPushConstants_0.frameIndex_0;
    uint first_9 = gSetModelInstances_gLightShadows_0[gPushConstants_0.frameIndex_0].Load(lightIndex_8);
    if(first_9 == 4294967295U)
    {

#line 86
        return 1.0f;
    }
    float2 atlasSize_3;
    gSetGlobalTextures_gTextures_0[11U].GetDimensions(atlasSize_3[int(0)], atlasSize_3[int(1)]);
    uint _S1329 = 4U * max(gPushConstants_0.mainViewCount_0, 1U);

#line 90
    uint cascade_5 = 0U;
    for(;;)
    {

#line 91
        if(cascade_5 < _S1329)
        {
        }
        else
        {

#line 91
            break;
        }
        uint _S1330 = first_9 + cascade_5;

#line 93
        StructuredBuffer<ShadowData_0 > _S1331 = gSetModelInstances_gShadowViews_0[frameIndex_12];
        float4 clip_20 = mul(_S1331[_S1330].viewProjection_0, float4(position_47, 1.0f));
        float _S1332 = clip_20.w;

#line 95
        if(_S1332 <= 0.0f)
        {

#line 96
            cascade_5 = cascade_5 + 1U;

#line 91
            continue;
        }

#line 97
        float3 ndc_4 = clip_20.xyz / _S1332;
        float2 local_4 = ndc_4.xy * 0.5f + 0.5f;

#line 98
        float4 _S1333 = _S1331[_S1330].atlasRect_0;

        float2 _S1334 = _S1331[_S1330].atlasRect_0.zw;

#line 100
        float2 margin_1 = 1.0f / (atlasSize_3 * _S1334);

#line 100
        bool _S1335;
        if(any(local_4 < margin_1))
        {

#line 101
            _S1335 = true;

#line 101
        }
        else
        {

#line 101
            _S1335 = any(local_4 > (1.0f - margin_1));

#line 101
        }

#line 101
        bool _S1336;

#line 101
        if(_S1335)
        {

#line 101
            _S1336 = true;

#line 101
        }
        else
        {

#line 101
            _S1336 = (ndc_4.z) < 0.0f;

#line 101
        }

#line 101
        if(_S1336)
        {

#line 102
            cascade_5 = cascade_5 + 1U;

#line 91
            continue;
        }

#line 103
        float _S1337 = ndc_4.z;

#line 103
        if(_S1337 > 1.0f)
        {

#line 104
            return 1.0f;
        }

#line 105
        float2 st_3 = (_S1333.xy + local_4 * _S1334) * atlasSize_3 - 0.5f;
        float2 base_4 = floor(st_3);
        float2 f_7 = st_3 - base_4;

        float4 stored_3 = gSetGlobalTextures_gTextures_0[11U].GatherRed(gSetGlobalSamplers_gSamplers_0[3U], (base_4 + 1.0f) / atlasSize_3);
        float4 visible_2 = select(stored_3 <= _S1337, (float4)1.0f, (float4)0.0f);
        float _S1338 = f_7.x;

#line 111
        return lerp(lerp(visible_2.w, visible_2.z, _S1338), lerp(visible_2.x, visible_2.y, _S1338), f_7.y);
    }
    return 1.0f;
}


#line 762
float4 BackdropShadowsAt_0(float2 local_5, uint viewIndex_1)
{
    float2 size_10 = float2(160.0f, 90.0f);


    return gSetGlobalTextures_gTextures_0[87U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (clamp(local_5 * size_10, (float2)0.5f, size_10 - 0.5f) + float2(0.0f, float(viewIndex_1) * 90.0f)) / float2(160.0f, 360.0f), 0.0f);
}


#line 1113
float3 FogSourceShare_0(float3 x_7)
{
    return select(x_7 < 9.9999997473787516e-05f, 1.0f + 0.5f * x_7, x_7 / (1.0f - exp(- x_7)));
}


#line 1122
void FogWithAir_0(float3 fogLight_2, float fogDepth_0, float share_12, float3 airLight_2, float3 airTransmittance_0, out float3 light_24, out float3 transmittance_1)
{
    float3 airDepth_1 = - log(max(airTransmittance_0, (float3)9.99999997475242708e-07f));
    float _S1339 = 1.0f - share_12;

#line 1125
    float3 frontDepth_0 = airDepth_1 * _S1339;
    float3 frontTransmittance_0 = exp(- frontDepth_0);
    float3 mixedDepth_0 = fogDepth_0 + airDepth_1 * share_12;
    float3 _S1340 = FogSourceShare_0(airDepth_1);

    light_24 = airLight_2 * _S1339 * _S1340 / FogSourceShare_0(frontDepth_0) + frontTransmittance_0 * ((fogLight_2 * FogSourceShare_0((float3)fogDepth_0) + airLight_2 * share_12 * _S1340) / FogSourceShare_0(mixedDepth_0));
    transmittance_1 = frontTransmittance_0 * exp(- mixedDepth_0);
    return;
}


#line 1382 "src/gfx/shaders/traced.slang"
bool OceanWaterInVolume_0(uint _S1341, int _S1342, uint _S1343)
{

#line 1382
    StructuredBuffer<AerialPerspectiveData_0 > _S1344 = gSetModelInstances_gAerialPerspectiveData_0[_S1341];

#line 1382
    bool _S1345;

#line 98 "src/gfx/shaders/fogvolume.slang"
    if((_S1344[_S1342].fogVolume_0) == 0U)
    {

#line 98
        _S1345 = true;

#line 98
    }
    else
    {

#line 98
        _S1345 = Skipped_0(4096U);

#line 98
    }

#line 98
    if(_S1345)
    {

#line 98
        _S1345 = true;

#line 98
    }
    else
    {

#line 98
        _S1345 = (gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].present_0) == 0U;

#line 98
    }

#line 98
    if(_S1345)
    {

#line 99
        return false;
    }

#line 100
    if((_S1344[_S1342].fogReach_0[min(_S1343, 3U)]) > 0.0f)
    {

#line 100
        _S1345 = (OceanEyeDepth_0(_S1343)) > 0.0f;

#line 100
    }
    else
    {

#line 100
        _S1345 = false;

#line 100
    }

#line 100
    return _S1345;
}


#line 100
void FogVolumeAt_0(uint _S1346, int _S1347, float2 _S1348, uint _S1349, float _S1350, out float3 _S1351, out float _S1352)
{

#line 100
    StructuredBuffer<AerialPerspectiveData_0 > _S1353 = gSetModelInstances_gAerialPerspectiveData_0[_S1346];

#line 59
    _S1351 = (float3)0.0f;
    _S1352 = 1.0f;
    if((_S1353[_S1347].fogVolume_0) == 0U)
    {

#line 62
        return;
    }

#line 63
    uint _S1354 = min(_S1349, 3U);

#line 63
    float4 _S1355 = _S1353[_S1347].fogReach_0;
    if((_S1353[_S1347].fogReach_0[_S1354]) <= 0.0f)
    {

#line 65
        return;
    }

#line 66
    uint3 volume_0 = _S1353[_S1347].fogVolumeSize_0.xyz;
    uint _S1356 = volume_0.z;


    float2 _S1357 = float2(volume_0.xy);

    float4 stored_4 = gSetGlobalTextures_gFogVolume_0.SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], float3(clamp(_S1348 * _S1357, (float2)0.5f, _S1357 - 0.5f), float(_S1349 * _S1356) + FogVolumeSlice_0(min(_S1350, _S1355[_S1354]), _S1355[_S1354], _S1356) + 0.5f) / float3(240.0f, 135.0f, float(128U * max(_S1353[_S1347].viewCount_1, 1U))), 0.0f);
    _S1351 = stored_4.xyz;
    _S1352 = stored_4.w;
    return;
}


#line 75
float3 OceanDiffuseSeen_0(uint _S1358, int _S1359, uint _S1360, uint _S1361, float _S1362, float _S1363)
{

#line 395 "src/gfx/shaders/ibl.slang"
    float scale_6 = gSetModelInstances_gOceanData_0[_S1358][_S1359].waterPure_0.w;
    float share_13 = saturate(max(_S1362, 0.0f) / scale_6);
    uint _S1364 = min(uint(23.0f * pow(share_13, 0.3333333432674408f)), 22U);
    float nearDepth_1 = scale_6 * pow(float(_S1364) / 23.0f, 3.0f);


    float way_1 = acos(clamp(_S1363, -1.0f, 1.0f)) / 3.1415927410125732f * 12.0f;
    uint _S1365 = min(uint(way_1), 11U);

    uint row_0 = gSetModelInstances_gOceanData_0[_S1358][_S1359].diffuseRow_0 + (_S1360 * 2U + _S1361) * 24U + _S1364;

    int _S1366 = int(_S1365);

#line 406
    int _S1367 = int(row_0);

#line 406
    int _S1368 = int(_S1365 + 1U);

#line 406
    float3 _S1369 = (float3)saturate(way_1 - float(_S1365));
    int _S1370 = int(row_0 + 1U);
    float3 _S1371 = (float3)1.00000000317107685e-30f;

#line 408
    return exp(lerp(log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1366, _S1367, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1368, _S1367, int(0))).xyz, _S1369), _S1371)), log(max(lerp(gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1366, _S1370, int(0))).xyz, gSetGlobalTextures_gTextures_0[150U].Load(int3(_S1368, _S1370, int(0))).xyz, _S1369), _S1371)), (float3)saturate((share_13 * scale_6 - nearDepth_1) / (scale_6 * pow(float(_S1364 + 1U) / 23.0f, 3.0f) - nearDepth_1))));
}


#line 46 "src/gfx/shaders/scatter.slang"
float3 OceanDiffuseLight_0(uint _S1372, int _S1373, int _S1374, uint _S1375, float _S1376, float3 _S1377)
{

#line 493 "src/gfx/shaders/ibl.slang"
    float _S1378 = _S1377.y;

#line 493
    float3 light_25 = OceanDiffuseSeen_0(_S1372, _S1373, _S1375, 1U, _S1376, _S1378) * (3.1415927410125732f * EnvironmentIrradiance_0(_S1374, float3(0.0f, 1.0f, 0.0f), gSetModelInstances_gOceanData_0[_S1372][_S1373].surface_0.x));
    LightData_0 sun_2;
    float3 toLight_15;
    bool _S1379 = OceanAirLight_0(sun_2, toLight_15);

#line 496
    if(!_S1379)
    {

#line 497
        return light_25;
    }

#line 498
    float cosine_10 = toLight_15.y;
    return light_25 + OceanDiffuseSeen_0(_S1372, _S1373, _S1375, 0U, _S1376, _S1378) * (sun_2.intensity_0.xyz * cosine_10 * (1.0f - OceanFresnelIn_0(cosine_10)) / (1.0f - OceanFresnelIn_0(1.0f)));
}


#line 499
float3 OceanBeamSeen_0(uint _S1380, int _S1381, float3 _S1382, float _S1383, float _S1384, float3 _S1385)
{

#line 499
    StructuredBuffer<OceanData_0 > _S1386 = gSetModelInstances_gOceanData_0[_S1380];

#line 420
    float cosine_11 = dot(_S1382, _S1385);
    float _S1387 = OceanPurePhase_0(cosine_11);
    float _S1388 = OceanParticlePhaseSeen_0(cosine_11);
    float _S1389 = _S1382.y;

    float up_2 = _S1385.y;
    bool _S1390 = up_2 > 0.0f;

#line 426
    float _S1391;

#line 426
    if(_S1390)
    {

#line 426
        _S1391 = _S1384 / up_2;

#line 426
    }
    else
    {

#line 426
        _S1391 = 0.0f;

#line 426
    }
    float3 _S1392 = (float3)0.0f;

#line 427
    uint it_1 = 0U;

#line 427
    float3 light_26 = _S1392;



    [unroll]
    for(;;)
    {

#line 431
        if(it_1 < 13U)
        {
        }
        else
        {

#line 431
            break;
        }
        float3 optics_1 = OceanSeenOptics_0(_S1386[_S1381].waterOptics_0[it_1].xyz);
        float _S1393 = optics_1.x;

#line 434
        float _S1394 = optics_1.z;

#line 434
        float scattering_2 = _S1393 * optics_1.y * (_S1394 * _S1387 + (1.0f - _S1394) * _S1388);
        float down_0 = _S1393 * _S1384 / _S1389;
        float rate_4 = _S1393 * (1.0f - up_2 / _S1389);

#line 436
        float sum_3;

        if(_S1390)
        {
            float gap_1 = rate_4 * _S1391;
            if((abs(gap_1)) < 0.0010000000474974513f)
            {

#line 441
                sum_3 = exp(- down_0) * _S1391 * (1.0f - 0.5f * gap_1);

#line 441
            }
            else
            {

#line 441
                sum_3 = (exp(- down_0) - exp(- _S1393 * _S1391)) / rate_4;

#line 441
            }

#line 438
        }
        else
        {

#line 438
            sum_3 = exp(- down_0) / rate_4;

#line 438
        }

#line 445
        float3 light_27 = light_26 + _S1386[_S1381].waterRgb_0[it_1].xyz * (scattering_2 * sum_3);

#line 431
        it_1 = it_1 + 1U;

#line 431
        light_26 = light_27;

#line 431
    }

#line 447
    return max(light_26 * _S1383, _S1392);
}


#line 447
float3 OceanWaterLight_0(uint _S1395, int _S1396, int _S1397, float _S1398, float3 _S1399)
{

#line 447
    float3 _S1400 = OceanDiffuseLight_0(_S1395, _S1396, _S1397, 1U, _S1398, _S1399);

#line 508
    LightData_0 sun_3;
    float3 toLight_16;
    bool _S1401 = OceanAirLight_0(sun_3, toLight_16);

#line 510
    if(!_S1401)
    {

#line 511
        return _S1400;
    }

#line 512
    float2 across_8 = toLight_16.xz / 1.3400000333786011f;
    float bent_1 = sqrt(max(1.0f - dot(across_8, across_8), 9.99999997475242708e-07f));
    return _S1400 + sun_3.intensity_0.xyz * OceanBeamSeen_0(_S1395, _S1396, float3(across_8.x, bent_1, across_8.y), OceanLightMean_0(toLight_16.y) / bent_1, _S1398, _S1399);
}


#line 514
void OceanWaterAlong_0(uint _S1402, int _S1403, float2 _S1404, uint _S1405, float _S1406, out float3 _S1407, out float3 _S1408)
{

#line 514
    StructuredBuffer<AerialPerspectiveData_0 > _S1409 = gSetModelInstances_gAerialPerspectiveData_0[_S1402];

#line 141 "src/gfx/shaders/fogvolume.slang"
    uint _S1410 = gPushConstants_0.frameIndex_0;
    float nearTransmittance_0;

#line 142
    FogVolumeAt_0(_S1402, _S1403, _S1404, _S1405, _S1406, _S1407, nearTransmittance_0);

    _S1408 = OceanWaterLeft_0(_S1410, int(0), _S1406);
    uint _S1411 = min(_S1405, 3U);

#line 145
    float4 _S1412 = _S1409[_S1403].fogReach_0;
    if(_S1406 <= (_S1409[_S1403].fogReach_0[_S1411]))
    {

#line 147
        return;
    }

#line 147
    float3 _S1413 = OceanWaterLeft_0(_S1410, int(0), _S1412[_S1411]);

    if(!any(_S1413 > 9.9999997473787516e-05f))
    {

#line 150
        return;
    }

#line 150
    float3 _S1414 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1405, _S1404 * 2.0f - 1.0f);

#line 155
    _S1407 = _S1407 + _S1413 * OceanWaterLight_0(_S1410, int(0), int(0), max(OceanDepthAt_0(_S1410, int(0), gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1405].eyePosition_0.xyz + _S1414 * (_S1412[_S1411] / _S1409[_S1403].metersPerUnit_1), false), 0.0f), _S1414) * (1.0f - OceanWaterLeft_0(_S1410, int(0), _S1406 - _S1412[_S1411]));
    return;
}


#line 830 "src/gfx/shaders/aerialperspective.slang"
float AerialPerspectiveRise_0(uint _S1415, uint _S1416, float2 _S1417)
{

#line 807
    float4 nearPoint_1 = mul(gSetView_gViewData_0[_S1415][_S1416].inverseViewProjection_1, float4(_S1417, 1.0f, 1.0f));
    float4 farPoint_1 = mul(gSetView_gViewData_0[_S1415][_S1416].inverseViewProjection_1, float4(_S1417, 0.0f, 1.0f));
    return farPoint_1.y * nearPoint_1.w - nearPoint_1.y * farPoint_1.w;
}


#line 838
AerialPerspectiveTaps_0 AerialPerspectiveTapsAt_0(uint _S1418, int _S1419, float2 _S1420, uint _S1421, float _S1422, uint _S1423)
{

#line 838
    StructuredBuffer<AerialPerspectiveData_0 > _S1424 = gSetModelInstances_gAerialPerspectiveData_0[_S1418];

#line 831
    float2 cells_2 = float2(160.0f, 90.0f);
    float _S1425 = float(_S1423);

#line 832
    float2 size_11 = cells_2 / _S1425;
    uint sliceCount_3 = 64U / _S1423;


    float w_1 = (float(_S1421 * sliceCount_3) + min(_S1422 / _S1425, float(sliceCount_3 - 1U)) + 0.5f) / float(sliceCount_3 * max(_S1424[_S1419].viewCount_1, 1U));
    float2 cell_4 = clamp((_S1420 * cells_2 - 0.5f) / _S1425, (float2)0.0f, size_11 - 1.0f);

#line 830
    AerialPerspectiveTaps_0 taps_1;

#line 838
    taps_1.uvw_1[int(0)] = float3((cell_4 + 0.5f) / size_11, w_1);
    taps_1.weights_4 = float4(1.0f, 0.0f, 0.0f, 0.0f);
    taps_1.count_6 = 1U;
    uint _S1426 = gPushConstants_0.frameIndex_0;
    bool _S1427 = (AerialPerspectiveRise_0(gPushConstants_0.frameIndex_0, _S1421, _S1420 * 2.0f - 1.0f)) >= 0.0f;
    float2 _S1428 = min(floor(cell_4), size_11 - 2.0f);
    float2 f_8 = cell_4 - _S1428;
    float _S1429 = f_8.x;

#line 845
    float _S1430 = 1.0f - _S1429;

#line 845
    float _S1431 = f_8.y;

#line 845
    float _S1432 = 1.0f - _S1431;

#line 845
    float4 weights_5 = float4(_S1430 * _S1432, _S1429 * _S1432, _S1430 * _S1431, _S1429 * _S1431);
    float3  uvw_2[int(4)];

#line 846
    bool across_9 = false;

#line 846
    uint tapIt_3 = 0U;

    for(;;)
    {

#line 848
        if(tapIt_3 < 4U)
        {
        }
        else
        {

#line 848
            break;
        }
        float2 at_27 = _S1428 + float2(float(tapIt_3 & 1U), float(tapIt_3 >> 1U));
        uvw_2[tapIt_3] = float3((at_27 + 0.5f) / size_11, w_1);
        if(((AerialPerspectiveRise_0(_S1426, _S1421, (at_27 * _S1425 + 0.5f) / cells_2 * 2.0f - 1.0f)) >= 0.0f) != _S1427)
        {
            weights_5[tapIt_3] = 0.0f;

#line 854
            across_9 = true;

#line 852
        }

#line 848
        tapIt_3 = tapIt_3 + 1U;

#line 848
    }

#line 858
    float total_4 = weights_5.x + weights_5.y + weights_5.z + weights_5.w;
    if(!across_9)
    {

#line 859
        across_9 = true;

#line 859
    }
    else
    {

#line 859
        across_9 = !(total_4 > 0.0f);

#line 859
    }

#line 859
    if(across_9)
    {

#line 860
        return taps_1;
    }

#line 861
    taps_1.uvw_1 = uvw_2;
    taps_1.weights_4 = weights_5 / total_4;
    taps_1.count_6 = 4U;
    return taps_1;
}


#line 864
void AerialPerspectiveAirAt_0(uint _S1433, int _S1434, float2 _S1435, uint _S1436, float3 _S1437, float3 _S1438, float _S1439, out float3 _S1440, out float3 _S1441)
{

#line 864
    StructuredBuffer<AerialPerspectiveData_0 > _S1442 = gSetModelInstances_gAerialPerspectiveData_0[_S1433];

#line 884
    _S1440 = (float3)0.0f;
    _S1441 = (float3)1.0f;
    if((_S1442[_S1434].skyAir_0) == 0U)
    {

#line 887
        return;
    }

#line 888
    float _S1443 = _S1439 * _S1442[_S1434].metersPerUnit_1;

#line 888
    AerialPerspectiveTaps_0 _S1444 = AerialPerspectiveTapsAt_0(_S1433, _S1434, _S1435, _S1436, AerialPerspectiveSlice_0(_S1443), 2U);
    _S1440 = AerialPerspectiveRead_0(2U, _S1444);

    _S1441 = SkyTransmittanceAlong_0(6360.0f + AerialPerspectiveAltitude_0(_S1433, _S1434, _S1437.y), _S1438.y, _S1443 * 0.0010000000474974513f, gSetModelInstances_gEnvironment_0[int(0)].skyAtmosphere_0.x);
    return;
}


#line 892
float FogWayBetween_0(uint _S1445, int _S1446, float3 _S1447, float _S1448, float _S1449, out float _S1450, out float _S1451)
{

#line 892
    StructuredBuffer<AerialPerspectiveData_0 > _S1452 = gSetModelInstances_gAerialPerspectiveData_0[_S1445];

#line 1043
    _S1450 = 0.0f;
    _S1451 = 0.0f;

#line 1044
    bool _S1453;
    if((_S1452[_S1446].enabled_2) == 0U)
    {

#line 1045
        _S1453 = true;

#line 1045
    }
    else
    {

#line 1045
        _S1453 = (_S1452[_S1446].fog_0.x) <= 0.0f;

#line 1045
    }

#line 1045
    if(_S1453)
    {

#line 1045
        _S1453 = true;

#line 1045
    }
    else
    {

#line 1045
        _S1453 = !(_S1449 > 0.0f);

#line 1045
    }

#line 1045
    if(_S1453)
    {

#line 1046
        return 0.0f;
    }

#line 1046
    float _S1454 = AerialPerspectiveAltitude_0(_S1445, _S1446, _S1448);



    float _S1455 = 6360.0f + _S1454;

#line 1050
    float farAltitude_0 = length(float3(0.0f, _S1455, 0.0f) + _S1447 * (_S1449 * 0.0010000000474974513f)) - 6360.0f;
    float lowest_1;

    bool sky_2;

#line 1053
    float _S1456 = FogDepthAlongDirection_0(_S1445, _S1446, _S1447, _S1454, lowest_1, sky_2);

#line 1052
    float farLowest_0;

#line 1052
    float _S1457 = FogDepthAlongDirection_0(_S1445, _S1446, _S1447, farAltitude_0, farLowest_0, sky_2);

    float _S1458 = max(_S1456 - _S1457, 0.0f);
    float fall_3 = - _S1447.y;

#line 1055
    float over_1;
    if(fall_3 > 0.0f)
    {

#line 1056
        over_1 = _S1455 * fall_3 * 1000.0f;

#line 1056
    }
    else
    {

#line 1056
        over_1 = 0.0f;

#line 1056
    }


    if(over_1 > 0.0f)
    {

#line 1059
        _S1453 = _S1449 > over_1;

#line 1059
    }
    else
    {

#line 1059
        _S1453 = false;

#line 1059
    }

#line 1059
    float least_2;

#line 1059
    float at_28;

#line 1059
    if(_S1453)
    {

#line 1059
        least_2 = lowest_1;

#line 1059
        at_28 = over_1;

#line 1059
    }
    else
    {


        if(farAltitude_0 < _S1454)
        {

#line 1064
            least_2 = farAltitude_0;

#line 1064
            at_28 = _S1449;

#line 1064
        }
        else
        {

#line 1064
            least_2 = _S1454;

#line 1064
            at_28 = 0.0f;

#line 1064
        }

#line 1059
    }

#line 1069
    float _S1459 = _S1458 / max(FogExtinction_1(_S1445, _S1446, least_2), 9.999999960041972e-13f) * 1000.0f;

#line 1069
    _S1450 = _S1459;
    float half_1 = 0.5f * min(_S1459, _S1449);
    _S1451 = clamp(at_28, half_1, _S1449 - half_1);
    return _S1458;
}


#line 1072
void FogLightAlong_0(uint _S1460, int _S1461, float3 _S1462, float _S1463, float _S1464, float _S1465, out float3 _S1466, out float3 _S1467)
{

#line 1072
    StructuredBuffer<AerialPerspectiveData_0 > _S1468 = gSetModelInstances_gAerialPerspectiveData_0[_S1460];

#line 1083
    _S1466 = (float3)0.0f;
    _S1467 = (float3)1.0f;
    if(!(_S1464 > 0.0f))
    {

#line 1086
        return;
    }

#line 1086
    float _S1469 = AerialPerspectiveAltitude_0(_S1460, _S1461, _S1463);

    float _S1470 = - _S1464;

#line 1088
    float through_8 = exp(_S1470);
    float fall_4 = - _S1462.y;

    float muSun_0 = _S1468[_S1461].sun_0.y;

#line 1091
    bool _S1471;
    if(fall_4 > 0.0f)
    {

#line 1092
        _S1471 = muSun_0 > 0.0f;

#line 1092
    }
    else
    {

#line 1092
        _S1471 = false;

#line 1092
    }

#line 1092
    if(_S1471)
    {

#line 1092
        _S1471 = _S1464 > 9.9999997473787516e-05f;

#line 1092
    }
    else
    {

#line 1092
        _S1471 = false;

#line 1092
    }

#line 1092
    float sunShare_0;

#line 1092
    if(_S1471)
    {
        float deeper_0 = 1.0f + fall_4 / muSun_0;

#line 1094
        sunShare_0 = (1.0f - exp(_S1470 * deeper_0)) / (deeper_0 * (1.0f - through_8));

#line 1092
    }
    else
    {

#line 1092
        sunShare_0 = 1.0f;

#line 1092
    }

#line 1097
    _S1466 = _S1468[_S1461].fogScattering_0.xyz * (FogSunToward_0(_S1460, _S1461, _S1462, _S1469, _S1465) * sunShare_0 + FogAroundShaded_0(int(0), _S1462, _S1468[_S1461].fogForwardShare_0, _S1465)) * (1.0f - through_8);

    _S1467 = (float3)through_8;
    return;
}


#line 1100
void AerialPerspectiveAt_0(uint _S1472, int _S1473, float2 _S1474, uint _S1475, float _S1476, out float3 _S1477, out float3 _S1478)
{

#line 1100
    StructuredBuffer<AerialPerspectiveData_0 > _S1479 = gSetModelInstances_gAerialPerspectiveData_0[_S1472];

#line 1100
    float _S1480 = _S1479[_S1473].metersPerUnit_1;

#line 913
    float meters_3 = _S1476 * _S1479[_S1473].metersPerUnit_1;

    if(OceanWaterInVolume_0(_S1472, _S1473, _S1475))
    {

#line 915
        OceanWaterAlong_0(_S1472, _S1473, _S1474, _S1475, meters_3, _S1477, _S1478);


        return;
    }
    float3 fogLight_3;
    float fogTransmittance_2;

#line 921
    FogVolumeAt_0(_S1472, _S1473, _S1474, _S1475, meters_3, fogLight_3, fogTransmittance_2);

#line 921
    float reach_5;

    if((_S1479[_S1473].fogVolume_0) != 0U)
    {

#line 923
        reach_5 = _S1479[_S1473].fogReach_0[min(_S1475, 3U)];

#line 923
    }
    else
    {

#line 923
        reach_5 = 0.0f;

#line 923
    }
    if(reach_5 > 0.0f)
    {

        float3 eye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][_S1475].eyePosition_0.xyz;

#line 927
        float3 _S1481 = ViewRay_0(gPushConstants_0.frameIndex_0, _S1475, _S1474 * 2.0f - 1.0f);

#line 927
        AerialPerspectiveAirAt_0(_S1472, _S1473, _S1474, _S1475, eye_0, _S1481, min(meters_3, reach_5) / _S1480, _S1477, _S1478);


        if(meters_3 > reach_5)
        {
            float3 farAirLight_0;
            float3 farAirTransmittance_0;

#line 933
            AerialPerspectiveAirAt_0(_S1472, _S1473, _S1474, _S1475, eye_0, _S1481, _S1476, farAirLight_0, farAirTransmittance_0);

            float y_4 = eye_0.y + _S1481.y * (reach_5 / _S1480);


            float _S1482 = meters_3 - reach_5;

#line 936
            float way_2;
            float middle_0;

#line 937
            float _S1483 = FogWayBetween_0(_S1472, _S1473, _S1481, y_4, _S1482, way_2, middle_0);

            float wayShare_0 = saturate(way_2 / 1000.0f);
            float3 point_7 = eye_0 + _S1481 * ((reach_5 + middle_0) / _S1480);

#line 940
            float _S1484 = CloudShaftAt_0(_S1472, _S1473, point_7, _S1479[_S1473].sun_0.xyz);

#line 940
            uint _S1485 = _S1479[_S1473].shaftLight_0;

#line 940
            float sunShade_0;

            if((_S1479[_S1473].shaftLight_0) != 4294967295U)
            {

#line 943
                float _S1486 = AerialPerspectiveShadow_0(_S1485, point_7);

#line 943
                sunShade_0 = _S1484 * _S1486;

#line 942
            }
            else
            {

#line 942
                sunShade_0 = _S1484;

#line 942
            }

            if(wayShare_0 > 0.0f)
            {

#line 944
                sunShade_0 = lerp(sunShade_0, BackdropShadowsAt_0(_S1474, _S1475).w, wayShare_0);

#line 944
            }

            float3 pastFogLight_0;
            float3 pastFogTransmittance_0;

#line 947
            FogLightAlong_0(_S1472, _S1473, _S1481, y_4, _S1483, sunShade_0, pastFogLight_0, pastFogTransmittance_0);



            float3 _S1487 = (float3)9.99999997475242708e-07f;

#line 949
            float3 pastLight_0;
            float3 pastTransmittance_0;
            FogWithAir_0(pastFogLight_0, _S1483, saturate(way_2 / _S1482), max(farAirLight_0 - _S1477, (float3)0.0f) / max(_S1478, _S1487), saturate(farAirTransmittance_0 / max(_S1478, _S1487)), pastLight_0, pastTransmittance_0);

            _S1477 = _S1477 + _S1478 * pastLight_0;
            _S1478 = _S1478 * pastTransmittance_0;

#line 930
        }

#line 924
    }
    else
    {

#line 924
        AerialPerspectiveTaps_0 _S1488 = AerialPerspectiveTapsAt_0(_S1472, _S1473, _S1474, _S1475, AerialPerspectiveSlice_0(meters_3), 1U);

#line 960
        _S1477 = AerialPerspectiveRead_0(0U, _S1488);
        _S1478 = AerialPerspectiveRead_0(1U, _S1488);

#line 924
    }

#line 963
    _S1477 = fogLight_3 + fogTransmittance_2 * _S1477;
    _S1478 = _S1478 * fogTransmittance_2;
    return;
}


#line 835 "src/gfx/shaders/traced.slang"
bool TracedScreenSeen_0(float3 position_48, float3 normal_42, float3 direction_30, uint materialIndex_0, out float3 radiance_12)
{
    float3 _S1489 = (float3)0.0f;

#line 837
    radiance_12 = _S1489;

#line 837
    StructuredBuffer<ViewData_0 > _S1490 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];

#line 837
    uint _S1491 = gShadingViewId_0;

#line 837
    uint _S1492 = gSetMaterial_gMaterialData_0[materialIndex_0].flags_0;

#line 837
    bool metal_0;


    if(((gSetMaterial_gMaterialData_0[materialIndex_0].flags_0) & 512U) != 0U)
    {

#line 840
        metal_0 = true;

#line 840
    }
    else
    {

#line 840
        metal_0 = (gSetMaterial_gMaterialData_0[materialIndex_0].metallic_0) >= 0.5f;

#line 840
    }

#line 840
    float alpha_3;

    if((_S1492 & 544U) != 0U)
    {

#line 842
        alpha_3 = 0.0f;

#line 842
    }
    else
    {

#line 842
        alpha_3 = gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0 * gSetMaterial_gMaterialData_0[materialIndex_0].roughness_0;

#line 842
    }

#line 842
    float _S1493;
    if(metal_0)
    {

#line 843
        _S1493 = 0.035000000149011612f;

#line 843
    }
    else
    {

#line 843
        _S1493 = 0.51999998092651367f;

#line 843
    }
    float3 _S1494 = _S1490[_S1491].eyePosition_0.xyz;

#line 844
    if((dot(direction_30, normalize(position_48 - _S1494))) < (cos(max(alpha_3, _S1493))))
    {

#line 845
        return false;
    }

#line 846
    float4 clip_21 = mul(_S1490[_S1491].viewProjection_1, float4(position_48, 1.0f));
    float _S1495 = clip_21.w;

#line 847
    if(_S1495 <= 0.0f)
    {

#line 848
        return false;
    }

#line 849
    float2 local_6 = clip_21.xy / _S1495 * 0.5f + 0.5f;
    float2 _S1496 = _S1490[_S1491].viewport_0.zw;

#line 850
    float2 _S1497 = _S1490[_S1491].viewport_0.xy;

#line 850
    float2 at_29 = local_6 * _S1496 + _S1497;
    if(any(at_29 < _S1497))
    {

#line 851
        metal_0 = true;

#line 851
    }
    else
    {

#line 851
        metal_0 = any(at_29 >= (_S1497 + _S1496));

#line 851
    }

#line 851
    if(metal_0)
    {

#line 852
        return false;
    }

#line 853
    int3 texel_4 = int3(int2(at_29), int(0));
    float2 seen_8 = gSetGlobalTextures_gTextures_0[114U].Load(texel_4).xy;
    float expected_0 = distance(_S1494, position_48);
    float _S1498 = seen_8.x;

#line 856
    if(_S1498 < 0.0f)
    {

#line 856
        metal_0 = true;

#line 856
    }
    else
    {

#line 856
        metal_0 = (abs(_S1498 - expected_0)) > (0.0099999997764825821f * expected_0);

#line 856
    }

#line 856
    if(metal_0)
    {

#line 856
        metal_0 = true;

#line 856
    }
    else
    {

#line 856
        metal_0 = (dot(EmitterUnpackNormal_0(seen_8.y), normal_42)) < 0.89999997615814209f;

#line 856
    }

#line 856
    if(metal_0)
    {

#line 857
        return false;
    }

#line 858
    float4 copied_0 = gSetGlobalTextures_gTextures_0[13U].Load(texel_4);
    radiance_12 = TransmissionDecompress_0(copied_0.xyz, _S1490[_S1491].exposure_1);
    uint _S1499 = gPushConstants_0.frameIndex_0;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {
        float3 airLight_3;
        float3 airTransmittance_1;

#line 864
        AerialPerspectiveAt_0(_S1499, int(0), local_6, gShadingViewId_0, expected_0, airLight_3, airTransmittance_1);

        radiance_12 = max(radiance_12 - copied_0.w * airLight_3, _S1489) / max(airTransmittance_1, (float3)9.99999997475242708e-07f);

#line 861
    }

#line 868
    return true;
}


#line 226 "src/gfx/shaders/shading.slang"
void SurfaceUnderSpecular_0(inout Surface_0 surface_13, float3 specular_4)
{
    float3 _S1500 = 1.0f - specular_4;

#line 228
    surface_13.diffuseColor_0 = surface_13.diffuseColor_0 * _S1500;
    surface_13.diffuseTransmissionColor_0 = surface_13.diffuseTransmissionColor_0 * _S1500;
    return;
}


#line 58 "src/gfx/shaders/traced.slang"
static float3 gTracedHitPoint_0;


#line 104 "src/gfx/shaders/gi.slang"
uint3 GiLevelVoxels_0(uint3 size_12, uint level_8)
{
    return max((size_12 + (1U << level_8) - 1U) >> level_8, uint3((int3)int(1)));
}

uint3 GiLevelSize_0(GiData_0 gi_16, uint level_9)
{
    return GiLevelVoxels_0(gi_16.volumeSize_0.xyz, level_9);
}


#line 390 "src/gfx/shaders/traced.slang"
uint2 TracedLightRange_0(float3 position_49, out bool cells_3)
{
    uint frameIndex_13 = gPushConstants_0.frameIndex_0;
    GiData_0 gi_17 = GiClip_0(0U);
    bool _S1501 = (gi_17.enabled_1) != 0U;

#line 394
    cells_3 = _S1501;
    if(!_S1501)
    {

#line 396
        return uint2(0U, gPushConstants_0.lightCount_0);
    }

#line 396
    uint clipIt_4 = 0U;

    for(;;)
    {

#line 398
        uint _S1502 = clipIt_4 + 1U;

#line 398
        if(_S1502 < (gi_17.clipCount_0))
        {
        }
        else
        {

#line 398
            break;
        }
        GiClipView_0 clipView_0 = GiClipViewAt_0(clipIt_4);
        if(all((abs(position_49 - clipView_0.fadeCenter_1.xyz)) < (clipView_0.fadeExtent_1.xyz)))
        {

#line 402
            break;
        }

#line 398
        clipIt_4 = _S1502;

#line 398
    }

#line 404
    GiData_0 gi_18 = GiClip_0(clipIt_4);
    float3 _S1503 = float3(GiLevelSize_0(gi_18, 0U));

    uint3 _S1504 = min(uint3(clamp((position_49 - gi_18.volumeOrigin_0.xyz) / gi_18.volumeOrigin_0.w, (float3)0.0f, _S1503 - 0.0010000000474974513f) / _S1503 * 16.0f), (uint3)15U);
    return gSetModelInstances_gGiLightCells_0[frameIndex_13].Load(gi_18.lightCellFirst_0 + (_S1504.z * 16U + _S1504.y) * 16U + _S1504.x);
}


#line 210 "src/gfx/shaders/lights.slang"
float3 LightMirror_0(uint lightIndex_9, LightData_0 light_28, float3 position_50, float3 geometryNormal_12, out float3 toMirror_0, out float3 unfocused_3, out float swing_3)
{
    toMirror_0 = float3(0.0f, -1.0f, 0.0f);
    float3 _S1505 = (float3)0.0f;

#line 213
    unfocused_3 = _S1505;
    swing_3 = 0.0f;
    if(Skipped_0(12288U))
    {

#line 216
        return _S1505;
    }

#line 217
    uint _S1506 = gPushConstants_0.frameIndex_0;

#line 217
    StructuredBuffer<OceanData_0 > _S1507 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];

#line 217
    bool _S1508;
    if((_S1507[int(0)].present_0) == 0U)
    {

#line 218
        _S1508 = true;

#line 218
    }
    else
    {

#line 218
        _S1508 = (_S1507[int(0)].lightSideCount_0) < 2U;

#line 218
    }

#line 218
    if(_S1508)
    {

#line 218
        _S1508 = true;

#line 218
    }
    else
    {

#line 218
        _S1508 = lightIndex_9 != (_S1507[int(0)].light_0);

#line 218
    }

#line 218
    if(_S1508)
    {

#line 219
        return _S1505;
    }
    float over_2 = - LightWaterDepth_0(_S1506, int(0), position_50);
    if(!(over_2 > 0.0f))
    {

#line 223
        return _S1505;
    }

#line 224
    float metersPerUnit_4 = gPushConstants_0.metersPerUnit_0;
    float3 toLight_17;
    float falloff_1 = LightFalloff_0(light_28, position_50, toLight_17);
    toMirror_0 = float3(toLight_17.x, - toLight_17.y, toLight_17.z);
    if(falloff_1 <= 0.0f)
    {

#line 228
        _S1508 = true;

#line 228
    }
    else
    {

#line 228
        _S1508 = (dot(geometryNormal_12, toMirror_0)) <= 0.0f;

#line 228
    }

#line 228
    if(_S1508)
    {

#line 229
        return _S1505;
    }

#line 230
    float2 place_14 = position_50.xz * metersPerUnit_4;

#line 230
    float outside_0;

    if((OceanLightHeld_0(_S1506, int(0), lightIndex_9, 1U, place_14, over_2)) < 1.0f)
    {

        float3 sea_4 = position_50 + toMirror_0 * (over_2 / (toLight_17.y * metersPerUnit_4));
        ShadowMapPlace_0 mapPlace_0;
        if((gPushConstants_0.shadows_0) != 0U)
        {

#line 237
            uint _S1509 = PlaceInShadowMap_0(lightIndex_9, light_28, sea_4, float3(0.0f, 1.0f, 0.0f), toLight_17, mapPlace_0);

#line 237
            _S1508 = _S1509 == 0U;

#line 237
        }
        else
        {

#line 237
            _S1508 = false;

#line 237
        }

#line 237
        if(_S1508)
        {

#line 238
            float _S1510 = ShadowMapFilter_0(mapPlace_0.uv_8, mapPlace_0.depth_8);

#line 238
            outside_0 = _S1510;

#line 237
        }
        else
        {

#line 237
            outside_0 = 1.0f;

#line 237
        }

#line 232
    }
    else
    {

#line 232
        outside_0 = 1.0f;

#line 232
    }

#line 240
    float rest_1;

#line 240
    float _S1511 = OceanLightFocusing_0(_S1506, int(0), lightIndex_9, 1U, place_14, over_2, geometryNormal_12.xz, rest_1, swing_3);

    float3 _S1512 = (float3)(falloff_1 * OceanFresnelIn_0(toLight_17.y));

#line 242
    unfocused_3 = _S1512;
    return _S1512 * (_S1511 + (outside_0 - 1.0f) * rest_1);
}

float3 LightMirror_1(uint lightIndex_10, LightData_0 light_29, float3 position_51, float3 geometryNormal_13, out float3 toMirror_1)
{
    float3 unfocused_4;
    float swing_4;
    float3 _S1513 = LightMirror_0(lightIndex_10, light_29, position_51, geometryNormal_13, toMirror_1, unfocused_4, swing_4);

#line 250
    return _S1513;
}


#line 63 "src/gfx/shaders/shading.slang"
float3 SpecularFresnel_0(Surface_0 surface_14, float cosine_12)
{
    if((surface_14.seaFoam_0) > 0.0f)
    {

#line 66
        return (float3)(surface_14.f90_3 * OceanFresnelIn_0(cosine_12));
    }

#line 67
    return FresnelSchlick_0(surface_14.f0_4, surface_14.f90_3, cosine_12);
}


#line 69 "src/gfx/shaders/brdf.slang"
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

#line 82
    float _S1514;
    if(sum_4 > 0.0f)
    {

#line 83
        _S1514 = 0.5f / sum_4;

#line 83
    }
    else
    {

#line 83
        _S1514 = 0.0f;

#line 83
    }

#line 83
    return _S1514;
}


#line 14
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

#line 26
    float _S1516;
    if(sum_5 > 0.0f)
    {

#line 27
        _S1516 = 0.5f / sum_5;

#line 27
    }
    else
    {

#line 27
        _S1516 = 0.0f;

#line 27
    }

#line 27
    return _S1516;
}


#line 74 "src/gfx/shaders/shading.slang"
float3 BaseLobe_0(Surface_0 surface_15, float3 view_43, float3 toLight_18, float nDotL_5)
{

#line 74
    float _S1517 = surface_15.roughness_11;


    float _S1518 = max(_S1517 * _S1517, 0.0010000000474974513f);
    float _S1519 = max(dot(surface_15.normal_29, view_43), 9.9999997473787516e-05f);
    float3 halfway_1 = normalize(toLight_18 + view_43);

    float nDotH_2 = saturate(dot(surface_15.normal_29, halfway_1));
    float3 fresnel_0 = lerp(SpecularFresnel_0(surface_15, saturate(dot(view_43, halfway_1))), surface_15.iridescenceFresnel_0, (float3)surface_15.iridescence_1);

    float3 diffuse_2 = (1.0f - surface_15.diffuseTransmission_1) * (1.0f - surface_15.sea_3) * surface_15.diffuseColor_0 / 3.1415927410125732f;

#line 84
    float3 specular_5;

    if((surface_15.seaFoam_0) > 0.0f)
    {


        float2 alphas_3 = (float2)_S1518;
        float3 _S1520 = float3(sqrt(max(1.0f - nDotH_2 * nDotH_2, 0.0f)), 0.0f, nDotH_2);
        float3 _S1521 = float3(sqrt(max(1.0f - _S1519 * _S1519, 0.0f)), 0.0f, _S1519);
        float3 _S1522 = float3(sqrt(max(1.0f - nDotL_5 * nDotL_5, 0.0f)), 0.0f, nDotL_5);

#line 93
        float3 l_0;

#line 93
        float3 h_3;
        if((surface_15.anisotropy_2) > 0.0f)
        {


            alphas_3[int(0)] = lerp(_S1518, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);
            float3 _S1523 = float3(dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), nDotH_2);

            float3 _S1524 = float3(dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), nDotL_5);

#line 101
            specular_5 = float3(dot(surface_15.anisotropyT_0, view_43), dot(surface_15.anisotropyB_0, view_43), _S1519);

#line 101
            l_0 = _S1524;

#line 101
            h_3 = _S1523;

#line 94
        }
        else
        {

#line 94
            specular_5 = _S1521;

#line 94
            l_0 = _S1522;

#line 94
            h_3 = _S1520;

#line 94
        }

#line 107
        float _S1525 = OceanLobeSeen_0(alphas_3, specular_5);

#line 107
        float _S1526 = OceanLobeSeen_0(max(alphas_3, (float2)sqrt(2.0f * gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].slopeVariance_0)), l_0);

#line 107
        bool _S1527;
        if(_S1525 > 0.0f)
        {

#line 108
            _S1527 = _S1526 > 0.0f;

#line 108
        }
        else
        {

#line 108
            _S1527 = false;

#line 108
        }

#line 108
        float both_2;

#line 108
        if(_S1527)
        {

#line 108
            both_2 = 1.0f / (1.0f / _S1525 + 1.0f / _S1526 - 1.0f);

#line 108
        }
        else
        {

#line 108
            both_2 = 0.0f;

#line 108
        }

#line 108
        specular_5 = fresnel_0 * OceanLobeDistribution_0(alphas_3, h_3) * both_2 / (4.0f * max(nDotL_5, 9.9999997473787516e-05f) * _S1519);

#line 86
    }
    else
    {

#line 111
        if((surface_15.anisotropy_2) > 0.0f)
        {

            float alphaT_3 = lerp(_S1518, 1.0f, surface_15.anisotropy_2 * surface_15.anisotropy_2);

#line 114
            specular_5 = fresnel_0 * DistributionGgxAnisotropic_0(nDotH_2, dot(surface_15.anisotropyT_0, halfway_1), dot(surface_15.anisotropyB_0, halfway_1), alphaT_3, _S1518) * VisibilityGgxAnisotropic_0(nDotL_5, _S1519, dot(surface_15.anisotropyT_0, view_43), dot(surface_15.anisotropyB_0, view_43), dot(surface_15.anisotropyT_0, toLight_18), dot(surface_15.anisotropyB_0, toLight_18), alphaT_3, _S1518);

#line 111
        }
        else
        {

#line 111
            specular_5 = fresnel_0 * DistributionGgx_0(nDotH_2, _S1518) * VisibilitySmithGgxCorrelated_0(nDotL_5, _S1519, _S1518);

#line 111
        }

#line 86
    }

#line 124
    return diffuse_2 + specular_5 * SpecularEnergyCompensation_0(surface_15.f0_4, EnvironmentBrdfTerms_0(surface_15.roughness_11, _S1519));
}


#line 92 "src/gfx/shaders/tracedshadows.slang"
float ShadowOccluder_0(float3 origin_16, float3 direction_31, float tmax_7, bool moving_4)
{

#line 92
    BvhHit_0 _S1528 = BvhTraceScene_0(origin_16, direction_31, tmax_7, true, moving_4);

#line 92
    float _S1529;



    if(BvhHitSomething_0(_S1528))
    {

#line 96
        _S1529 = _S1528.t_0;

#line 96
    }
    else
    {

#line 96
        _S1529 = -1.0f;

#line 96
    }

#line 96
    return _S1529;
}


#line 158 "src/gfx/shaders/lights.slang"
float3 LightWater_1(uint lightIndex_11, LightData_0 light_30, float3 position_52, float3 geometryNormal_14, inout float3 toLight_19, float3 shadow_6)
{
    float3 unfocused_5;
    float swing_5;
    float3 _S1530 = LightWater_0(lightIndex_11, light_30, position_52, geometryNormal_14, toLight_19, shadow_6, unfocused_5, swing_5);

#line 162
    return _S1530;
}


#line 42 "src/gfx/shaders/emitters.slang"
bool EmitterCausticsTraced_0()
{
    return (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).causticPhotonCount_0) > 0U;
}


#line 1737
float3 EmitterCausticsAt_0(int2 pixel_11)
{
    if(!EmitterCausticsTraced_0())
    {

#line 1740
        return (float3)0.0f;
    }

#line 1741
    return gSetGlobalTextures_gTextures_0[108U].Load(int3(pixel_11, int(0))).xyz;
}


#line 799 "src/gfx/shaders/traced.slang"
float3 TracedEmitterSeen_0(float3 position_53, float3 normal_43, out bool hidden_3)
{
    hidden_3 = false;
    EmitterData_0 data_0 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));

#line 802
    StructuredBuffer<ViewData_0 > _S1531 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];

#line 802
    uint _S1532 = gShadingViewId_0;

    float4 clip_22 = mul(_S1531[_S1532].viewProjection_1, float4(position_53, 1.0f));
    float _S1533 = clip_22.w;

#line 805
    if(_S1533 <= 0.0f)
    {

#line 806
        return (float3)-1.0f;
    }

#line 807
    float2 _S1534 = _S1531[_S1532].viewport_0.zw;

#line 807
    float2 _S1535 = _S1531[_S1532].viewport_0.xy;

#line 807
    float2 at_30 = (clip_22.xy / _S1533 * 0.5f + 0.5f) * _S1534 + _S1535;

#line 807
    bool _S1536;
    if(any(at_30 < _S1535))
    {

#line 808
        _S1536 = true;

#line 808
    }
    else
    {

#line 808
        _S1536 = any(at_30 >= (_S1535 + _S1534));

#line 808
    }

#line 808
    if(_S1536)
    {

#line 809
        return (float3)-1.0f;
    }

#line 810
    int2 _S1537 = int2(at_30);
    uint current_0 = (data_0.frame_0) & 1U;
    int3 _S1538 = int3(_S1537, int(0));

#line 812
    float2 seen_9 = gSetGlobalTextures_gTextures_0[71U + current_0].Load(_S1538).xy;
    float expected_1 = distance(_S1531[_S1532].eyePosition_0.xyz, position_53);
    float _S1539 = seen_9.x;

#line 814
    if(_S1539 < 0.0f)
    {

#line 814
        _S1536 = true;

#line 814
    }
    else
    {

#line 814
        _S1536 = (abs(_S1539 - expected_1)) > (0.0099999997764825821f * expected_1);

#line 814
    }

#line 814
    if(_S1536)
    {

#line 814
        _S1536 = true;

#line 814
    }
    else
    {

#line 814
        _S1536 = (dot(EmitterUnpackNormal_0(seen_9.y), normal_43)) < 0.89999997615814209f;

#line 814
    }

#line 814
    hidden_3 = _S1536;
    if(_S1536)
    {

#line 816
        return (float3)-1.0f;
    }

#line 817
    float4 light_31 = gSetGlobalTextures_gTextures_0[47U + current_0].Load(_S1538);

#line 817
    float3 _S1540;
    if((light_31.w) >= 0.0f)
    {

#line 818
        _S1540 = light_31.xyz + EmitterCausticsAt_0(_S1537);

#line 818
    }
    else
    {

#line 818
        _S1540 = (float3)-1.0f;

#line 818
    }

#line 818
    return _S1540;
}


#line 2027 "src/gfx/shaders/gi.slang"
bool GiKeptInside_0(uint2 kept_14)
{
    return ((kept_14.y) & 16777215U) == 16777215U;
}


#line 909 "src/gfx/shaders/traced.slang"
float3 TracedEmitterKeptIn_0(GiClipView_0 clip_23, bool moves_1, float3 position_54, float3 normal_44, float3 geometryNormal_15, out float weights_6)
{
    uint3 _S1541 = clip_23.volumeSize_1.xyz;
    float3 along_8 = abs(geometryNormal_15);
    float _S1542 = along_8.x;

#line 913
    float _S1543 = along_8.y;

#line 913
    bool _S1544;

#line 913
    if(_S1542 >= _S1543)
    {

#line 913
        _S1544 = _S1542 >= (along_8.z);

#line 913
    }
    else
    {

#line 913
        _S1544 = false;

#line 913
    }

#line 913
    int _S1545 = int(_S1544);

#line 913
    if(_S1543 > _S1542)
    {

#line 913
        _S1544 = _S1543 >= (along_8.z);

#line 913
    }
    else
    {

#line 913
        _S1544 = false;

#line 913
    }

#line 913
    int _S1546 = int(_S1544);

#line 913
    float _S1547 = along_8.z;

#line 913
    if(_S1547 > _S1542)
    {

#line 913
        _S1544 = _S1547 > _S1543;

#line 913
    }
    else
    {

#line 913
        _S1544 = false;

#line 913
    }

#line 913
    int _S1548 = int(_S1544);

#line 913
    int3 axis_3 = int3(_S1545, _S1546, _S1548);
    int3 _S1549 = axis_3 * sign(geometryNormal_15);

#line 914
    int3 acrossA_0;
    if(_S1545 != int(0))
    {

#line 915
        acrossA_0 = int3(int(0), int(1), int(0));

#line 915
    }
    else
    {

#line 915
        acrossA_0 = int3(int(1), int(0), int(0));

#line 915
    }

#line 915
    int3 acrossB_0;
    if(_S1548 != int(0))
    {

#line 916
        acrossB_0 = int3(int(0), int(1), int(0));

#line 916
    }
    else
    {

#line 916
        acrossB_0 = int3(int(0), int(0), int(1));

#line 916
    }
    float3 coordinate_9 = (position_54 - clip_23.volumeOrigin_1.xyz) / clip_23.volumeOrigin_1.w - geometryNormal_15 * 0.05000000074505806f;
    float3 tap_3 = coordinate_9 - 0.5f;

    float3 _S1550 = floor(tap_3);

#line 920
    int3 _S1551 = int3(_S1550) * (int(1) - axis_3) + int3(floor(coordinate_9)) * axis_3;
    float3 _S1552 = tap_3 - _S1550;

#line 921
    float _S1553 = dot(_S1552, float3(acrossA_0));

#line 921
    float _S1554 = dot(_S1552, float3(acrossB_0));
    float3 _S1555 = (float3)0.0f;
    weights_6 = 0.0f;

#line 923
    uint columnIt_0 = 0U;

#line 923
    float3 light_32 = _S1555;
    for(;;)
    {

#line 924
        if(columnIt_0 < 4U)
        {
        }
        else
        {

#line 924
            break;
        }
        uint _S1556 = columnIt_0 & 1U;

#line 926
        float _S1557;

#line 926
        if(_S1556 != 0U)
        {

#line 926
            _S1557 = _S1553;

#line 926
        }
        else
        {

#line 926
            _S1557 = 1.0f - _S1553;

#line 926
        }

#line 926
        float _S1558;

#line 926
        if((columnIt_0 & 2U) != 0U)
        {

#line 926
            _S1558 = _S1554;

#line 926
        }
        else
        {

#line 926
            _S1558 = 1.0f - _S1554;

#line 926
        }

#line 926
        float weight_5 = _S1557 * _S1558;

#line 926
        float3 light_33;
        if(weight_5 <= 0.0f)
        {

#line 927
            light_33 = light_32;
            columnIt_0 = columnIt_0 + 1U;

#line 928
            light_32 = light_33;

#line 924
            continue;
        }



        int3 _S1559 = _S1551 + acrossA_0 * int(_S1556) + acrossB_0 * int(columnIt_0 >> int(1));

#line 929
        uint tryIt_0 = 0U;

#line 929
        int3 at_31 = _S1559;
        for(;;)
        {

#line 930
            if(tryIt_0 < 2U)
            {
            }
            else
            {

#line 930
                light_33 = light_32;

#line 930
                break;
            }
            if(any(at_31 < int(0)))
            {

#line 932
                _S1544 = true;

#line 932
            }
            else
            {

#line 932
                _S1544 = any(at_31 >= int3(_S1541));

#line 932
            }

#line 932
            if(_S1544)
            {

#line 930
                int3 at_32 = at_31 + _S1549;

#line 930
                tryIt_0 = tryIt_0 + 1U;

#line 930
                at_31 = at_32;

#line 930
                continue;
            }


            uint index_10 = clip_23.voxelFirst_1 + GiVoxelIndex_0(uint3(at_31), _S1541);
            GiVoxel_0 voxel_17 = gSetModelInstances_gGiVoxels_0[index_10];

#line 935
            bool _S1560;
            if(((gSetModelInstances_gGiVoxels_0[index_10].albedo_0) >> int(24)) == 0U)
            {

#line 936
                _S1560 = true;

#line 936
            }
            else
            {

#line 936
                _S1560 = (dot(GiVoxelNormal_0(voxel_17.normal_0), geometryNormal_15)) < 0.5f;

#line 936
            }

#line 936
            if(_S1560)
            {

#line 930
                int3 at_32 = at_31 + _S1549;

#line 930
                tryIt_0 = tryIt_0 + 1U;

#line 930
                at_31 = at_32;

#line 930
                continue;
            }

#line 930
            bool still_0;

#line 939
            if(moves_1)
            {
                GiVoxel_0 kept_15 = gSetModelInstances_gGiStaticVoxels_0[index_10];
                if((gSetModelInstances_gGiStaticVoxels_0[index_10].albedo_0) == (voxel_17.albedo_0))
                {

#line 942
                    still_0 = (kept_15.normal_0) == (voxel_17.normal_0);

#line 942
                }
                else
                {

#line 942
                    still_0 = false;

#line 942
                }

#line 939
            }
            else
            {

#line 939
                still_0 = true;

#line 939
            }

#line 944
            uint2 kept_16 = gSetModelInstances_gGiKept_0[index_10];

#line 944
            bool _S1561;
            if(still_0)
            {

#line 945
                _S1561 = !GiKeptInside_0(kept_16);

#line 945
            }
            else
            {

#line 945
                _S1561 = false;

#line 945
            }

#line 945
            if(_S1561)
            {
                float3 light_34 = light_32 + weight_5 * GiKeptIrradiance_0(kept_16, normal_44);
                weights_6 = weights_6 + weight_5;

#line 948
                light_33 = light_34;

#line 945
            }
            else
            {

#line 945
                light_33 = light_32;

#line 945
            }

#line 950
            break;
        }

#line 924
        columnIt_0 = columnIt_0 + 1U;

#line 924
        light_32 = light_33;

#line 924
    }

#line 953
    if(weights_6 > 0.0f)
    {

#line 953
        light_32 = light_32 / (weights_6 * 3.1415927410125732f);

#line 953
    }
    else
    {

#line 953
        light_32 = _S1555;

#line 953
    }

#line 953
    return light_32;
}


#line 970
float3 TracedEmitterKept_0(float3 position_55, float3 normal_45, float3 geometryNormal_16, out bool found_3)
{
    found_3 = false;
    GiData_0 gi_19 = GiClip_0(0U);
    if((gi_19.enabled_1) == 0U)
    {

#line 975
        return (float3)0.0f;
    }

#line 976
    bool _S1562 = (gi_19.moving_0) != 0U;
    float3 _S1563 = (float3)0.0f;

#line 977
    uint clipIt_5 = 0U;

#line 977
    float remaining_2 = 1.0f;

#line 977
    float3 light_35 = _S1563;

#line 977
    float covered_2 = 0.0f;


    for(;;)
    {

#line 980
        bool _S1564;

#line 980
        if(clipIt_5 < (gi_19.clipCount_0))
        {

#line 980
            _S1564 = remaining_2 > 0.0f;

#line 980
        }
        else
        {

#line 980
            _S1564 = false;

#line 980
        }

#line 980
        if(_S1564)
        {
        }
        else
        {

#line 980
            break;
        }
        GiClipView_0 clip_24 = GiClipViewAt_0(clipIt_5);
        float weight_6 = GiClipWeight_0(clip_24, position_55);
        if(weight_6 <= 0.0f)
        {

#line 985
            clipIt_5 = clipIt_5 + 1U;

#line 980
            continue;
        }

#line 986
        float share_14 = remaining_2 * weight_6;
        float remaining_3 = remaining_2 - share_14;
        float weights_7;
        float3 kept_17 = TracedEmitterKeptIn_0(clip_24, _S1562, position_55, normal_45, geometryNormal_16, weights_7);
        if(weights_7 <= 0.0f)
        {

#line 990
            remaining_2 = remaining_3;
            clipIt_5 = clipIt_5 + 1U;

#line 980
            continue;
        }

#line 992
        float3 light_36 = light_35 + share_14 * kept_17;
        float covered_3 = covered_2 + share_14;

#line 993
        remaining_2 = remaining_3;

#line 993
        light_35 = light_36;

#line 993
        covered_2 = covered_3;

#line 980
        clipIt_5 = clipIt_5 + 1U;

#line 980
    }

#line 995
    bool _S1565 = covered_2 > 0.0f;

#line 995
    found_3 = _S1565;
    if(_S1565)
    {

#line 996
        light_35 = light_35 / covered_2;

#line 996
    }
    else
    {

#line 996
        light_35 = _S1563;

#line 996
    }

#line 996
    return light_35;
}


#line 107 "src/gfx/shaders/giworld.slang"
uint GiWorldBucket_0(float3 normal_46)
{
    if((dot(normal_46, normal_46)) < 0.5f)
    {

#line 110
        return 6U;
    }

#line 111
    float3 extent_1 = abs(normal_46);
    float _S1566 = extent_1.x;

#line 112
    float _S1567 = extent_1.y;

#line 112
    bool _S1568;

#line 112
    if(_S1566 >= _S1567)
    {

#line 112
        _S1568 = _S1566 >= (extent_1.z);

#line 112
    }
    else
    {

#line 112
        _S1568 = false;

#line 112
    }

#line 112
    uint axis_4;

#line 112
    if(_S1568)
    {

#line 112
        axis_4 = 0U;

#line 112
    }
    else
    {

#line 112
        if(_S1567 >= (extent_1.z))
        {

#line 112
            axis_4 = 1U;

#line 112
        }
        else
        {

#line 112
            axis_4 = 2U;

#line 112
        }

#line 112
    }
    uint _S1569 = axis_4 * 2U;

#line 113
    if((normal_46[axis_4]) < 0.0f)
    {

#line 113
        axis_4 = 1U;

#line 113
    }
    else
    {

#line 113
        axis_4 = 0U;

#line 113
    }

#line 113
    return _S1569 + axis_4;
}


#line 2081 "src/gfx/shaders/emitters.slang"
float3 ViewRay_1(uint _S1570, int _S1571, float2 _S1572)
{

#line 39 "src/gfx/shaders/common.slang"
    float4 nearPoint_2 = mul(gSetView_gViewData_0[_S1570][_S1571].inverseViewProjection_1, float4(_S1572, 1.0f, 1.0f));
    float4 farPoint_2 = mul(gSetView_gViewData_0[_S1570][_S1571].inverseViewProjection_1, float4(_S1572, 0.0f, 1.0f));
    return normalize(farPoint_2.xyz * nearPoint_2.w - nearPoint_2.xyz * farPoint_2.w);
}


#line 1799 "src/gfx/shaders/emitters.slang"
int EmitterCausticCellLevel_0(float3 position_56, float3 normal_47)
{


    float3 toEye_0 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz - position_56;
    float _S1573 = max(length(toEye_0), 1.00000000317107685e-30f);


    return clamp(int(round(log2(max(_S1573 * length(ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(0.0f, 0.0f)) - ViewRay_1(gPushConstants_0.frameIndex_0, int(0), float2(2.0f / gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].viewport_0.z, 0.0f))) * 2.0f * rsqrt(max(abs(dot(normal_47, toEye_0 / _S1573)), 0.0625f)), 1.00000000317107685e-30f)))), int(-120), int(120));
}


#line 80 "src/gfx/shaders/giworld.slang"
uint GiWorldMix_0(uint h_4)
{

    uint _S1574 = (h_4 ^ (h_4 >> int(16))) * 2146121005U;

    uint _S1575 = (_S1574 ^ (_S1574 >> int(15))) * 2221713035U;

    return _S1575 ^ (_S1575 >> int(16));
}


#line 1816 "src/gfx/shaders/emitters.slang"
uint EmitterCausticCellHash_0(int3 place_15, int level_10, uint bucket_0)
{
    return GiWorldMix_0((uint(place_15.x) * 73856093U) ^ (GiWorldMix_0((uint(place_15.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_15.z) * 83492791U) ^ (uint(level_10 + int(128)) << int(3))) ^ bucket_0)))));
}

uint EmitterCausticCellKey_0(int3 place_16, int level_11, uint bucket_1)
{
    return (GiWorldMix_0((uint(place_16.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_16.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_16.y) * 2654435761U) ^ (uint(level_11 + int(128)) << int(3))) ^ bucket_1) ^ 2769414579U)))))) | 1U;
}


#line 1789
uint EmitterCausticCellWord_0(uint cell_5, uint word_2)
{
    return cell_5 * 8U + word_2;
}


#line 1830
uint EmitterCausticCellFind_0(int3 place_17, int level_12, uint bucket_2, bool insert_0, out bool made_0)
{

#line 1830
    uint stalestAge_0;

#line 1830
    bool _S1576;

    made_0 = false;
    EmitterData_0 data_1 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));

    uint _S1577 = data_1.causticCellCount_0 - 1U;
    uint _S1578 = EmitterCausticCellHash_0(place_17, level_12, bucket_2);
    uint key_0 = EmitterCausticCellKey_0(place_17, level_12, bucket_2);

#line 1837
    uint stalestAge_1 = 0U;

#line 1837
    uint stalest_0 = 4294967295U;

#line 1837
    uint stalestStamp_0 = 0U;

#line 1837
    uint probeIt_0 = 0U;



    for(;;)
    {

#line 1841
        if(probeIt_0 < 16U)
        {
        }
        else
        {

#line 1841
            break;
        }
        uint index_11 = (_S1578 + probeIt_0) & _S1577;
        uint keyWord_0 = EmitterCausticCellWord_0(index_11, 0U);
        uint found_4 = gSetModelInstances_gEmitterCausticCells_0[keyWord_0];
        if(gSetModelInstances_gEmitterCausticCells_0[keyWord_0] == key_0)
        {

#line 1847
            return index_11;
        }

#line 1848
        if(found_4 == 0U)
        {
            if(!insert_0)
            {

#line 1851
                return 4294967295U;
            }
            uint previous_0;
            InterlockedCompareExchange(gSetModelInstances_gEmitterCausticCells_0[keyWord_0], 0U, key_0, previous_0);

#line 1854
            bool _S1579 = previous_0 == 0U;

#line 1854
            made_0 = _S1579;
            if(_S1579)
            {

#line 1855
                _S1576 = true;

#line 1855
            }
            else
            {

#line 1855
                _S1576 = previous_0 == key_0;

#line 1855
            }

#line 1855
            if(_S1576)
            {

#line 1856
                return index_11;
            }

#line 1857
            probeIt_0 = probeIt_0 + 1U;

#line 1841
            continue;
        }

#line 1860
        uint stamp_0 = gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_11, 1U)];
        uint age_0 = data_1.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_11, 1U)];
        if(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(index_11, 1U)] != 0U)
        {

#line 1862
            _S1576 = age_0 > stalestAge_1;

#line 1862
        }
        else
        {

#line 1862
            _S1576 = false;

#line 1862
        }

#line 1862
        bool _S1580;

#line 1862
        if(_S1576)
        {

#line 1862
            _S1580 = age_0 > 64U;

#line 1862
        }
        else
        {

#line 1862
            _S1580 = false;

#line 1862
        }

#line 1862
        uint stalest_1;

#line 1862
        uint stalestStamp_1;

#line 1862
        if(_S1580)
        {

#line 1862
            stalestAge_0 = age_0;

#line 1862
            stalest_1 = index_11;

#line 1862
            stalestStamp_1 = stamp_0;

#line 1862
        }
        else
        {

#line 1862
            stalestAge_0 = stalestAge_1;

#line 1862
            stalest_1 = stalest_0;

#line 1862
            stalestStamp_1 = stalestStamp_0;

#line 1862
        }

#line 1862
        stalestAge_1 = stalestAge_0;

#line 1862
        stalest_0 = stalest_1;

#line 1862
        stalestStamp_0 = stalestStamp_1;

#line 1841
        probeIt_0 = probeIt_0 + 1U;

#line 1841
    }

#line 1869
    if(!insert_0)
    {

#line 1869
        _S1576 = true;

#line 1869
    }
    else
    {

#line 1869
        _S1576 = stalest_0 == 4294967295U;

#line 1869
    }

#line 1869
    if(_S1576)
    {

#line 1870
        return 4294967295U;
    }

#line 1876
    uint previous_1;
    InterlockedCompareExchange(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(stalest_0, 1U)], stalestStamp_0, data_1.frame_0, previous_1);

#line 1877
    if(previous_1 != stalestStamp_0)
    {

#line 1878
        return 4294967295U;
    }

#line 1879
    gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(stalest_0, 0U)] = key_0;

#line 1879
    stalestAge_0 = 2U;
    for(;;)
    {

#line 1880
        if(stalestAge_0 < 8U)
        {
        }
        else
        {

#line 1880
            break;
        }

#line 1881
        gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(stalest_0, stalestAge_0)] = 0U;

#line 1880
        stalestAge_0 = stalestAge_0 + 1U;

#line 1880
    }

    made_0 = true;
    return stalest_0;
}


#line 2021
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

#line 2030
    uint cornerIt_6 = 0U;

#line 2030
    float3 total_5 = _S1583;
    for(;;)
    {

#line 2031
        if(cornerIt_6 < 8U)
        {
        }
        else
        {

#line 2031
            break;
        }
        int _S1584 = int(cornerIt_6 & 1U);

#line 2033
        int _S1585 = int((cornerIt_6 >> 1U) & 1U);

#line 2033
        int _S1586 = int(cornerIt_6 >> 2U);
        bool made_1;
        uint cell_6 = EmitterCausticCellFind_0(_S1581 + int3(_S1584, _S1585, _S1586), level_13, bucket_3, false, made_1);
        if(cell_6 == 4294967295U)
        {

#line 2037
            cornerIt_6 = cornerIt_6 + 1U;

#line 2031
            continue;
        }

#line 2038
        uint age_1 = data_2.frame_0 - gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 2U)];
        float area_0 = asfloat(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 7U)]);

#line 2039
        bool _S1587;
        if(age_1 == 0U)
        {

#line 2040
            _S1587 = true;

#line 2040
        }
        else
        {

#line 2040
            _S1587 = !(area_0 > 0.0f);

#line 2040
        }

#line 2040
        if(_S1587)
        {

#line 2041
            cornerIt_6 = cornerIt_6 + 1U;

#line 2031
            continue;
        }

#line 2042
        if(touch_0)
        {
            uint stampWord_0 = EmitterCausticCellWord_0(cell_6, 1U);
            if(gSetModelInstances_gEmitterCausticCells_0[stampWord_0] != (data_2.frame_0))
            {

#line 2046
                gSetModelInstances_gEmitterCausticCells_0[stampWord_0] = data_2.frame_0;

#line 2045
            }

#line 2042
        }

#line 2048
        float count_7 = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 3U)]);

#line 2048
        float _S1588;
        if(_S1584 != int(0))
        {

#line 2049
            _S1588 = _S1582.x;

#line 2049
        }
        else
        {

#line 2049
            _S1588 = 1.0f - _S1582.x;

#line 2049
        }

#line 2049
        float _S1589;

#line 2049
        if(_S1585 != int(0))
        {

#line 2049
            _S1589 = _S1582.y;

#line 2049
        }
        else
        {

#line 2049
            _S1589 = 1.0f - _S1582.y;

#line 2049
        }

#line 2049
        float _S1590 = _S1588 * _S1589;

#line 2049
        float _S1591;

#line 2049
        if(_S1586 != int(0))
        {

#line 2049
            _S1591 = _S1582.z;

#line 2049
        }
        else
        {

#line 2049
            _S1591 = 1.0f - _S1582.z;

#line 2049
        }
        float _S1592 = float(age_1);

#line 2050
        float w_2 = _S1590 * _S1591 * saturate(max(_S1592 / 32.0f, count_7 / 16.0f));
        float3 sums_0 = _S1583;

#line 2051
        uint channel_0 = 0U;
        for(;;)
        {

#line 2052
            if(channel_0 < 3U)
            {
            }
            else
            {

#line 2052
                break;
            }

#line 2053
            sums_0[channel_0] = float(gSetModelInstances_gEmitterCausticCells_0[EmitterCausticCellWord_0(cell_6, 4U + channel_0)]);

#line 2052
            channel_0 = channel_0 + 1U;

#line 2052
        }

        float3 total_6 = total_5 + sums_0 * (w_2 * side_0 * side_0 / (area_0 * _S1592));
        weights_8 = weights_8 + w_2;
        photons_0 = photons_0 + w_2 * count_7;

#line 2056
        total_5 = total_6;

#line 2031
        cornerIt_6 = cornerIt_6 + 1U;

#line 2031
    }

#line 2058
    if(weights_8 < 9.9999997473787516e-05f)
    {
        weights_8 = 0.0f;
        photons_0 = 0.0f;
        return _S1583;
    }
    photons_0 = photons_0 / weights_8;
    return total_5 / (weights_8 * max(data_2.causticUnit_0, 1.00000000317107685e-30f));
}


#line 2078
float3 EmitterCausticCellLight_0(float3 position_58, float3 normal_48, bool touch_1, int finest_0)
{
    uint _S1593 = GiWorldBucket_0(normal_48);
    int _S1594 = EmitterCausticCellLevel_0(position_58, normal_48);
    float3 _S1595 = (float3)0.0f;

#line 2082
    bool any_2 = false;

#line 2082
    float3 light_37 = _S1595;

#line 2082
    int levelIt_0 = int(2);

#line 2082
    int missed_0 = int(0);


    for(;;)
    {

#line 2085
        if(levelIt_0 >= finest_0)
        {
        }
        else
        {

#line 2085
            break;
        }
        float weights_9;
        float photons_1;
        float3 here_0 = EmitterCausticLevelLight_0(position_58, _S1593, _S1594 + levelIt_0, touch_1, weights_9, photons_1);
        if(weights_9 <= 0.0f)
        {
            int missed_1 = missed_0 + int(1);

#line 2092
            bool _S1596;
            if(missed_1 >= int(2))
            {

#line 2093
                _S1596 = !any_2;

#line 2093
            }
            else
            {

#line 2093
                _S1596 = false;

#line 2093
            }

#line 2093
            if(_S1596)
            {

#line 2094
                break;
            }

#line 2094
            missed_0 = missed_1;
            levelIt_0 = levelIt_0 - int(1);

#line 2085
            continue;
        }

#line 2085
        float3 _S1597;

#line 2097
        if(any_2)
        {

#line 2097
            _S1597 = lerp(light_37, here_0, (float3)saturate((photons_1 - 8.0f) / 40.0f));

#line 2097
        }
        else
        {

#line 2097
            _S1597 = here_0;

#line 2097
        }

#line 2097
        any_2 = true;

#line 2097
        light_37 = _S1597;

#line 2085
        levelIt_0 = levelIt_0 - int(1);

#line 2085
    }

#line 2101
    return light_37;
}


#line 257
struct EmitterReservoir_0
{
    uint triangle_0;
    float2 barycentrics_3;
    float target_0;
    float weight_7;
    float count_8;
    uint age_2;
};


#line 299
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


#line 119
float EmitterCosineLess_0(float sinA_0, float cosA_0, float sinB_0, float cosB_0)
{

#line 119
    float _S1598;

    if(cosA_0 > cosB_0)
    {

#line 121
        _S1598 = 1.0f;

#line 121
    }
    else
    {

#line 121
        _S1598 = cosA_0 * cosB_0 + sinA_0 * sinB_0;

#line 121
    }

#line 121
    return _S1598;
}

float EmitterSineLess_0(float sinA_1, float cosA_1, float sinB_1, float cosB_1)
{

#line 124
    float _S1599;

    if(cosA_1 > cosB_1)
    {

#line 126
        _S1599 = 0.0f;

#line 126
    }
    else
    {

#line 126
        _S1599 = sinA_1 * cosB_1 - cosA_1 * sinB_1;

#line 126
    }

#line 126
    return _S1599;
}


#line 134
float EmitterImportance_0(EmitterNode_0 node_0, float3 position_59, float3 normal_49)
{
    float3 _S1600 = node_0.low_0.xyz;

#line 136
    float3 _S1601 = node_0.high_0.xyz;
    float3 offset_7 = position_59 - (_S1600 + _S1601) * 0.5f;
    float distance2_0 = dot(offset_7, offset_7);
    float3 extent_2 = (_S1601 - _S1600) * 0.5f;
    float radius2_0 = dot(extent_2, extent_2);
    float3 toSurface_0 = offset_7 * rsqrt(max(distance2_0, 1.00000000317107685e-30f));

#line 141
    float cosBox_0;

    if(distance2_0 > radius2_0)
    {

#line 143
        cosBox_0 = sqrt(max(1.0f - radius2_0 / distance2_0, 0.0f));

#line 143
    }
    else
    {

#line 143
        cosBox_0 = -1.0f;

#line 143
    }
    float sinBox_0 = sqrt(max(1.0f - cosBox_0 * cosBox_0, 0.0f));

    float cosCone_0 = node_0.high_0.w;
    float sinCone_0 = sqrt(max(1.0f - cosCone_0 * cosCone_0, 0.0f));
    float cosAxis_0 = dot(node_0.axis_0.xyz, toSurface_0);

#line 148
    float cosAxis_1;
    if(((asuint(node_0.axis_0.w)) & 1073741824U) != 0U)
    {

#line 149
        cosAxis_1 = abs(cosAxis_0);

#line 149
    }
    else
    {

#line 149
        cosAxis_1 = cosAxis_0;

#line 149
    }

    float sinAxis_0 = sqrt(max(1.0f - cosAxis_1 * cosAxis_1, 0.0f));


    float cosEmitted_0 = EmitterCosineLess_0(EmitterSineLess_0(sinAxis_0, cosAxis_1, sinCone_0, cosCone_0), EmitterCosineLess_0(sinAxis_0, cosAxis_1, sinCone_0, cosCone_0), sinBox_0, cosBox_0);
    if(cosEmitted_0 <= 0.0f)
    {

#line 156
        return 0.0f;
    }
    float cosIncident_0 = - dot(normal_49, toSurface_0);
    float sinIncident_0 = sqrt(max(1.0f - cosIncident_0 * cosIncident_0, 0.0f));

#line 159
    float cosReceived_0;
    if((dot(normal_49, normal_49)) > 0.5f)
    {

#line 160
        cosReceived_0 = EmitterCosineLess_0(sinIncident_0, cosIncident_0, sinBox_0, cosBox_0);

#line 160
    }
    else
    {

#line 160
        cosReceived_0 = 1.0f;

#line 160
    }
    if(cosReceived_0 <= 0.0f)
    {

#line 162
        return 0.0f;
    }

#line 163
    return node_0.low_0.w * cosEmitted_0 * cosReceived_0 / max(distance2_0, radius2_0);
}


#line 171
uint EmitterPickBy_0(inout EmitterRandom_0 random_5, bool one_0, float number_0, float3 position_60, float3 normal_50, out float probability_0)
{
    probability_0 = 1.0f;

#line 173
    uint node_1 = 0U;

#line 173
    float u_6 = number_0;

#line 173
    uint depthIt_0 = 0U;


    for(;;)
    {

#line 176
        if(depthIt_0 < 64U)
        {
        }
        else
        {

#line 176
            break;
        }
        uint bits_2 = asuint(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(node_1).axis_0.w);
        if((bits_2 & 2147483648U) != 0U)
        {

#line 180
            return bits_2 & 1073741823U;
        }

#line 181
        uint second_0 = bits_2 & 1073741823U;
        uint _S1602 = node_1 + 1U;

#line 182
        float first_10 = EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1602), position_60, normal_50);

        float _S1603 = first_10 + EmitterImportance_0(gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_0), position_60, normal_50);

#line 184
        if(!(_S1603 > 0.0f))
        {

#line 185
            break;
        }

#line 186
        float share_15 = first_10 / _S1603;

#line 186
        float u_7;
        if(!one_0)
        {

#line 188
            float _S1604 = EmitterRandom_Next_0(random_5);

#line 188
            u_7 = _S1604;

#line 187
        }
        else
        {

#line 187
            u_7 = u_6;

#line 187
        }

#line 187
        float u_8;

        if(u_7 < share_15)
        {

            probability_0 = probability_0 * share_15;

#line 192
            u_8 = u_7 / share_15;

#line 192
            node_1 = _S1602;

#line 189
        }
        else
        {

#line 198
            float _S1605 = 1.0f - share_15;

#line 198
            probability_0 = probability_0 * _S1605;

#line 198
            u_8 = (u_7 - share_15) / _S1605;

#line 198
            node_1 = second_0;

#line 189
        }

#line 201
        float _S1606 = min(u_8, 0.99999994039535522f);

#line 176
        uint _S1607 = depthIt_0 + 1U;

#line 176
        u_6 = _S1606;

#line 176
        depthIt_0 = _S1607;

#line 176
    }

#line 203
    probability_0 = 0.0f;
    return 4294967295U;
}

uint EmitterPick_0(inout EmitterRandom_0 random_6, float3 position_61, float3 normal_51, out float probability_1)
{
    uint _S1608 = EmitterPickBy_0(random_6, false, 0.0f, position_61, normal_51, probability_1);

#line 209
    return _S1608;
}


#line 220
float2 EmitterBarycentrics_0(inout EmitterRandom_0 random_7)
{
    float _S1609 = EmitterRandom_Next_0(random_7);

#line 222
    float _S1610 = EmitterRandom_Next_0(random_7);

#line 222
    float2 u_9 = float2(_S1609, _S1610);

#line 222
    float2 _S1611;
    if((_S1609 + _S1610) > 1.0f)
    {

#line 223
        _S1611 = 1.0f - u_9;

#line 223
    }
    else
    {

#line 223
        _S1611 = u_9;

#line 223
    }

#line 223
    return _S1611;
}


#line 82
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

#line 95
    float3 _S1613 = emitter_0.edge2_0.xyz;

#line 95
    point_8.position_62 = emitter_0.corner_0.xyz + _S1612 * barycentrics_4.x + _S1613 * barycentrics_4.y;
    float3 across_10 = cross(_S1612, _S1613);
    float _S1614 = max(length(across_10), 1.00000000317107685e-30f);
    point_8.normal_52 = across_10 / _S1614;
    point_8.area_1 = 0.5f * _S1614;
    uint flags_6 = asuint(emitter_0.edge2_0.w);
    point_8.doubleSided_0 = (flags_6 & 1U) != 0U;
    uint _S1615 = asuint(emitter_0.corner_0.w);
    float3 _S1616 = gSetMaterial_gMaterialData_0[_S1615].emissive_0.xyz;

#line 103
    point_8.emission_7 = _S1616;

#line 103
    bool _S1617;
    if(any(_S1616 > 0.0f))
    {

#line 104
        _S1617 = ((gSetMaterial_gMaterialData_0[_S1615].flags_0) & 8U) != 0U;

#line 104
    }
    else
    {

#line 104
        _S1617 = false;

#line 104
    }

#line 104
    if(_S1617)
    {
        uint first_11 = asuint(emitter_0.edge1_0.w);

#line 106
        float2 weights_10;

        if((flags_6 & 2U) != 0U)
        {

#line 108
            weights_10 = barycentrics_4.yx;

#line 108
        }
        else
        {

#line 108
            weights_10 = barycentrics_4;

#line 108
        }
        float _S1618 = weights_10.x;

#line 109
        float _S1619 = weights_10.y;


        TextureView_0 view_44 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[_S1615].emissiveView_0);
        float4 _S1620 = SampleViewLevel_0(view_44, ViewTexCoord_0(view_44, gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11)).texCoord01_0 * (1.0f - _S1618 - _S1619) + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 1U)).texCoord01_0 * _S1618 + gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(first_11 + 2U)).texCoord01_0 * _S1619), 3.0f);

#line 113
        point_8.emission_7 = point_8.emission_7 * EmissiveTexel_0(_S1620.xyz);

#line 104
    }

#line 115
    return point_8;
}


#line 229
float EmitterGeometry_0(float3 position_63, float3 normal_53, EmitterPoint_0 point_9, float nearest2_0, out float3 toPoint_0, out float distance_9)
{
    float3 offset_8 = point_9.position_62 - position_63;
    float distance2_1 = dot(offset_8, offset_8);
    float _S1621 = sqrt(distance2_1);

#line 233
    distance_9 = _S1621;
    toPoint_0 = offset_8 / max(_S1621, 1.00000000317107685e-30f);

#line 234
    float cosine_13;

    if((dot(normal_53, normal_53)) > 0.5f)
    {

#line 236
        cosine_13 = dot(normal_53, toPoint_0);

#line 236
    }
    else
    {

#line 236
        cosine_13 = 1.0f;

#line 236
    }
    float emitted_0 = - dot(point_9.normal_52, toPoint_0);

#line 237
    float emitted_1;
    if(point_9.doubleSided_0)
    {

#line 238
        emitted_1 = abs(emitted_0);

#line 238
    }
    else
    {

#line 238
        emitted_1 = emitted_0;

#line 238
    }

    return max(cosine_13, 0.0f) * max(emitted_1, 0.0f) / max(distance2_1, nearest2_0);
}


float EmitterTarget_0(float3 position_64, float3 normal_54, EmitterPoint_0 point_10, float nearest2_1)
{
    float3 toPoint_1;
    float distance_10;
    return Luminance_0(point_10.emission_7) * EmitterGeometry_0(position_64, normal_54, point_10, nearest2_1, toPoint_1, distance_10);
}


#line 268
bool EmitterReservoir_Add_0(inout EmitterReservoir_0 this_1, uint candidate_2, float2 at_34, float candidateTarget_0, float candidateWeight_0, inout EmitterRandom_0 random_8)
{
    this_1.weight_7 = this_1.weight_7 + candidateWeight_0;

#line 270
    bool _S1622;
    if(candidateWeight_0 > 0.0f)
    {

#line 271
        float _S1623 = EmitterRandom_Next_0(random_8);

#line 271
        _S1622 = (_S1623 * this_1.weight_7) < candidateWeight_0;

#line 271
    }
    else
    {

#line 271
        _S1622 = false;

#line 271
    }

#line 271
    if(!_S1622)
    {

#line 272
        return false;
    }

#line 273
    this_1.triangle_0 = candidate_2;
    this_1.barycentrics_3 = at_34;
    this_1.target_0 = candidateTarget_0;
    this_1.age_2 = 0U;
    return true;
}


#line 291
void EmitterReservoir_Finish_0(inout EmitterReservoir_0 this_2)
{

#line 291
    bool _S1624;

    if((this_2.triangle_0) != 4294967295U)
    {

#line 293
        _S1624 = (this_2.target_0) > 0.0f;

#line 293
    }
    else
    {

#line 293
        _S1624 = false;

#line 293
    }

#line 293
    if(_S1624)
    {

#line 293
        _S1624 = (this_2.count_8) > 0.0f;

#line 293
    }
    else
    {

#line 293
        _S1624 = false;

#line 293
    }

#line 293
    float _S1625;

#line 293
    if(_S1624)
    {

#line 293
        _S1625 = this_2.weight_7 / (this_2.count_8 * this_2.target_0);

#line 293
    }
    else
    {

#line 293
        _S1625 = 0.0f;

#line 293
    }

#line 293
    this_2.weight_7 = _S1625;
    if(_S1625 <= 0.0f)
    {

#line 295
        this_2.triangle_0 = 4294967295U;

#line 294
    }

    return;
}


#line 342
EmitterReservoir_0 EmitterCandidates_0(float3 position_65, float3 normal_55, uint count_9, float nearest2_2, inout EmitterRandom_0 random_9)
{
    EmitterReservoir_0 reservoir_1 = EmitterEmpty_0();

#line 344
    uint candidateIt_2 = 0U;
    for(;;)
    {

#line 345
        if(candidateIt_2 < count_9)
        {
        }
        else
        {

#line 345
            break;
        }
        float probability_2;
        uint triangle_2 = EmitterPick_0(random_9, position_65, normal_55, probability_2);
        float2 barycentrics_5 = EmitterBarycentrics_0(random_9);
        if(triangle_2 == 4294967295U)
        {

#line 351
            candidateIt_2 = candidateIt_2 + 1U;

#line 345
            continue;
        }

#line 352
        EmitterPoint_0 point_11 = EmitterPointAt_0(triangle_2, barycentrics_5);
        float target_1 = EmitterTarget_0(position_65, normal_55, point_11, nearest2_2);

        bool _S1626 = EmitterReservoir_Add_0(reservoir_1, triangle_2, barycentrics_5, target_1, target_1 * point_11.area_1 / max(probability_2, 1.00000000317107685e-30f), random_9);

#line 345
        candidateIt_2 = candidateIt_2 + 1U;

#line 345
    }

#line 357
    reservoir_1.count_8 = float(count_9);
    EmitterReservoir_Finish_0(reservoir_1);
    return reservoir_1;
}


#line 458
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


#line 126 "src/gfx/shaders/bvhtrace.slang"
BvhHit_0 BvhTraceGlass_0(float3 origin_17, float3 direction_32, float tmax_8)
{

#line 126
    BvhHit_0 _S1627 = BvhTraceInstances_3(origin_17, direction_32, tmax_8, false, 4U);

    return _S1627;
}


#line 184 "src/gfx/shaders/caustics.slang"
float3 GlassNormalAt_0(BvhHit_0 glass_4, uint frameIndex_14, out bool flat_1, out float radius_6)
{
    float3 _S1628 = float3(1.0f - glass_4.barycentrics_0.x - glass_4.barycentrics_0.y, glass_4.barycentrics_0);
    float3 _S1629 = (float3)0.0f;
    float3  normals_2[int(3)];
    float3  positions_3[int(3)];

#line 189
    uint cornerIt_7 = 0U;

#line 189
    float3 vertexNormal_3 = _S1629;
    for(;;)
    {

#line 190
        if(cornerIt_7 < 3U)
        {
        }
        else
        {

#line 190
            break;
        }
        VertexP3fN3fTa4fT014fC4f_0 corner_6 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(glass_4.firstIndex_0 + cornerIt_7));
        normals_2[cornerIt_7] = corner_6.normal_1;
        positions_3[cornerIt_7] = corner_6.position_0;
        float3 vertexNormal_4 = vertexNormal_3 + corner_6.normal_1 * _S1628[cornerIt_7];

#line 190
        cornerIt_7 = cornerIt_7 + 1U;

#line 190
        vertexNormal_3 = vertexNormal_4;

#line 190
    }

#line 197
    bool _S1630 = GlassFlat_0(normals_2, positions_3, radius_6);

#line 197
    bool _S1631;

#line 197
    if(_S1630)
    {

#line 197
        _S1631 = true;

#line 197
    }
    else
    {

#line 197
        _S1631 = (glass_4.normalInstance_0) == 4294967295U;

#line 197
    }

#line 197
    flat_1 = _S1631;
    if(_S1631)
    {

#line 199
        radius_6 = 1.00000001504746622e+30f;

#line 198
    }
    else
    {
        radius_6 = radius_6 * GlassPlacedScale_0(glass_4, frameIndex_14);

#line 198
    }



    return GlassPlacedNormal_0(vertexNormal_3, glass_4, frameIndex_14);
}


#line 480 "src/gfx/shaders/emitters.slang"
bool EmitterGlassWalkStep_0(inout EmitterGlassWalk_0 walk_4, BvhHit_0 hit_14, float step_4, uint frameIndex_15)
{
    walk_4.thickness_5 = walk_4.thickness_5 + step_4;
    if(!TransmissionSolid_0(gSetMaterial_gMaterialData_0[(hit_14.flags_3) >> 8U].transmission_0.y))
    {

#line 484
        return false;
    }

#line 485
    bool flat_2;
    float radius_7;
    float3 normal_56 = GlassNormalAt_0(hit_14, frameIndex_15, flat_2, radius_7);
    if(hit_14.frontFace_0)
    {
        if(walk_4.inside_3)
        {

#line 491
            return true;
        }

#line 492
        walk_4.inside_3 = true;
        walk_4.farNormal_0 = normal_56;
        walk_4.farFlat_0 = flat_2;
        walk_4.thickness_5 = 0.0f;

#line 488
    }
    else
    {

#line 488
        bool slab_1;

#line 497
        if(walk_4.inside_3)
        {

            if((dot(walk_4.farNormal_0, normal_56)) >= 0.99939084053039551f)
            {

#line 500
                if(flat_2)
                {

#line 500
                    slab_1 = true;

#line 500
                }
                else
                {

#line 500
                    slab_1 = (walk_4.thickness_5) <= (0.25f * radius_7);

#line 500
                }

#line 500
            }
            else
            {

#line 500
                slab_1 = false;

#line 500
            }
            if(slab_1)
            {

#line 501
                slab_1 = true;

#line 501
            }
            else
            {

#line 501
                if(flat_2)
                {

#line 501
                    slab_1 = walk_4.farFlat_0;

#line 501
                }
                else
                {

#line 501
                    slab_1 = false;

#line 501
                }

#line 501
            }

#line 501
            if(!slab_1)
            {

#line 502
                return true;
            }

#line 503
            walk_4.inside_3 = false;

#line 497
        }
        else
        {

#line 505
            if(walk_4.first_12)
            {

#line 505
                slab_1 = !flat_2;

#line 505
            }
            else
            {

#line 505
                slab_1 = false;

#line 505
            }

#line 505
            if(slab_1)
            {

#line 506
                return true;
            }

#line 497
        }

#line 488
    }

#line 507
    walk_4.first_12 = false;
    return false;
}


bool EmitterGatheredByGlass_0(float3 origin_18, float3 direction_33, float tmax_9)
{
    if(!EmitterCausticsTraced_0())
    {

#line 515
        return false;
    }

#line 516
    uint _S1632 = gPushConstants_0.frameIndex_0;
    EmitterGlassWalk_0 walk_5 = EmitterGlassWalkStart_0();

#line 517
    uint surfaceIt_0 = 0U;

#line 517
    float3 from_10 = origin_18;

#line 517
    float left_5 = tmax_9;


    for(;;)
    {

#line 520
        if(surfaceIt_0 < (GlassSurfaceCount_0()))
        {
        }
        else
        {

#line 520
            break;
        }
        BvhHit_0 hit_15 = BvhTraceGlass_0(from_10, direction_33, left_5);
        if(!BvhHitSomething_0(hit_15))
        {

#line 524
            break;
        }
        float step_5 = hit_15.t_0 + GlassRounding_0(from_10 + direction_33 * hit_15.t_0, from_10);
        bool _S1633 = EmitterGlassWalkStep_0(walk_5, hit_15, step_5, _S1632);

#line 527
        if(_S1633)
        {

#line 528
            return true;
        }

#line 529
        float3 from_11 = from_10 + direction_33 * step_5;
        float left_6 = left_5 - step_5;
        if(left_6 <= 0.0f)
        {

#line 532
            break;
        }

#line 520
        surfaceIt_0 = surfaceIt_0 + 1U;

#line 520
        from_10 = from_11;

#line 520
        left_5 = left_6;

#line 520
    }

#line 534
    return false;
}


#line 542
float3 EmitterShade_0(EmitterReservoir_0 reservoir_2, float3 position_66, float3 normal_57, float bias_4, float nearest2_3, bool moving_5, bool trace_1, bool glass_5, out bool visible_3, out bool throughGlass_0)
{


    visible_3 = false;
    throughGlass_0 = false;
    if((reservoir_2.triangle_0) == 4294967295U)
    {

#line 549
        return (float3)0.0f;
    }

#line 550
    EmitterPoint_0 point_12 = EmitterPointAt_0(reservoir_2.triangle_0, reservoir_2.barycentrics_3);
    float3 toPoint_2;
    float distance_11;
    float geometry_6 = EmitterGeometry_0(position_66, normal_57, point_12, nearest2_3, toPoint_2, distance_11);
    if(geometry_6 <= 0.0f)
    {

#line 555
        return (float3)0.0f;
    }

#line 556
    float3 origin_19 = position_66 + normal_57 * bias_4;
    float3 direction_34 = point_12.position_62 - origin_19;
    float span_0 = sqrt(dot(direction_34, direction_34));

#line 558
    bool _S1634;
    if(trace_1)
    {

#line 559
        float _S1635 = ShadowOccluder_0(origin_19, direction_34 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f, moving_5);

#line 559
        _S1634 = _S1635 >= 0.0f;

#line 559
    }
    else
    {

#line 559
        _S1634 = false;

#line 559
    }

#line 559
    if(_S1634)
    {

#line 560
        return (float3)0.0f;
    }

#line 561
    if(trace_1)
    {

#line 561
        _S1634 = glass_5;

#line 561
    }
    else
    {

#line 561
        _S1634 = false;

#line 561
    }

#line 561
    if(_S1634)
    {

#line 561
        bool _S1636 = EmitterGatheredByGlass_0(origin_19, direction_34 / max(span_0, 1.00000000317107685e-30f), span_0 * 0.99900001287460327f);

#line 561
        _S1634 = _S1636;

#line 561
    }
    else
    {

#line 561
        _S1634 = false;

#line 561
    }

#line 561
    throughGlass_0 = _S1634;
    visible_3 = true;
    return point_12.emission_7 * geometry_6 * reservoir_2.weight_7;
}


#line 888 "src/gfx/shaders/traced.slang"
float3 TracedEmitterHidden_0(float3 position_67, float3 normal_58, float3 geometryNormal_17, float push_1, float nearest2_4, float3 kept_18, bool found_5)
{
    float3 light_38 = EmitterCausticCellLight_0(position_67, geometryNormal_17, false, int(1));
    EmitterRandom_0 random_10 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(40503U, 31161U), gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0);
    EmitterReservoir_0 reservoir_3 = EmitterCandidates_0(position_67, normal_58, 2U, nearest2_4, random_10);
    if((reservoir_3.triangle_0) == 4294967295U)
    {

#line 893
        float3 _S1637;
        if(found_5)
        {

#line 894
            _S1637 = kept_18;

#line 894
        }
        else
        {

#line 894
            _S1637 = (float3)0.0f;

#line 894
        }

#line 894
        return light_38 + _S1637;
    }

#line 895
    float3 origin_20 = position_67 + normal_58 * push_1;
    EmitterPoint_0 _S1638 = EmitterPointAt_0(reservoir_3.triangle_0, reservoir_3.barycentrics_3);

#line 896
    float3 direction_35 = _S1638.position_62 - origin_20;
    float span_1 = sqrt(dot(direction_35, direction_35));
    bool _S1639 = EmitterGatheredByGlass_0(origin_20, direction_35 / max(span_1, 1.00000000317107685e-30f), span_1 * 0.99900001287460327f);

#line 898
    if(_S1639)
    {

#line 899
        return light_38;
    }

#line 900
    if(found_5)
    {

#line 901
        return light_38 + kept_18;
    }

#line 902
    bool visible_4;
    bool throughGlass_1;
    float3 _S1640 = EmitterShade_0(reservoir_3, position_67, normal_58, push_1, nearest2_4, true, true, false, visible_4, throughGlass_1);

#line 904
    return light_38 + _S1640 / 3.1415927410125732f;
}


#line 235
bool PathSamples_0()
{
    return !Skipped_0(512U);
}


#line 420
float3 TracedHitRadiance_0(float3 direction_36, BvhHit_0 hit_16, float3 position_68, float coneWidth_1, out TracedIndirectRequest_0 indirect_0)
{

#line 420
    float3 radiance_13;

    indirect_0 = TracedIndirectNone_0();
    uint frameIndex_16 = gPushConstants_0.frameIndex_0;
    uint _S1641 = (hit_16.flags_3) >> 8U;

    VertexP3fN3fTa4fT014fC4f_0 _S1642 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0));
    VertexP3fN3fTa4fT014fC4f_0 _S1643 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 1U));
    VertexP3fN3fTa4fT014fC4f_0 _S1644 = gSetGlobalBuffers_gVertexBuffer_0.Load(gSetGlobalBuffers_gIndexBuffer_0.Load(hit_16.firstIndex_0 + 2U));

    float _S1645 = hit_16.barycentrics_0.x;

#line 430
    float _S1646 = hit_16.barycentrics_0.y;

#line 430
    float _S1647 = 1.0f - _S1645 - _S1646;

#line 430
    float3 weights_11 = float3(_S1647, _S1645, _S1646);
    float4  texCoords_3[int(3)] = { _S1642.texCoord01_0, _S1643.texCoord01_0, _S1644.texCoord01_0 };


    float3  positions_4[int(3)];

#line 434
    positions_4[int(0)] = _S1642.position_0;

#line 434
    positions_4[int(1)] = _S1643.position_0;

#line 434
    positions_4[int(2)] = _S1644.position_0;

#line 434
    uint lightIt_3;

#line 434
    float3 normal_59;

    if((hit_16.modelInstance_0) != 4294967295U)
    {
        ModelInstance_0 instance_8 = gSetModelInstances_gModelInstances_0[frameIndex_16].Load(hit_16.modelInstance_0);

#line 438
        lightIt_3 = 0U;
        for(;;)
        {

#line 439
            if(lightIt_3 < 3U)
            {
            }
            else
            {

#line 439
                break;
            }

#line 440
            positions_4[lightIt_3] = mul(instance_8.modelTransform_0, float4(positions_4[lightIt_3], 1.0f)).xyz;

#line 439
            lightIt_3 = lightIt_3 + 1U;

#line 439
        }

        float3 interpolated_1 = _S1642.normal_1 * _S1647 + _S1643.normal_1 * _S1645 + _S1644.normal_1 * _S1646;
        if((dot(interpolated_1, interpolated_1)) > 9.99999993922529029e-09f)
        {
            float3 placed_1 = normalize(mul(instance_8.inverseTransposeModelTransform_0, float4(interpolated_1, 0.0f)).xyz);
            if((dot(placed_1, hit_16.normal_2)) < 0.0f)
            {

#line 445
                normal_59 = - placed_1;

#line 445
            }
            else
            {

#line 445
                normal_59 = placed_1;

#line 445
            }

#line 442
        }
        else
        {

#line 442
            normal_59 = hit_16.normal_2;

#line 442
        }

#line 436
    }
    else
    {

#line 436
        normal_59 = hit_16.normal_2;

#line 436
    }

#line 448
    float worldArea_3 = length(cross(positions_4[int(1)] - positions_4[int(0)], positions_4[int(2)] - positions_4[int(0)])) * 0.5f;


    float4 color_16 = (_S1642.color_1 * _S1647 + _S1643.color_1 * _S1645 + _S1644.color_1 * _S1646) * gSetMaterial_gMaterialData_0[_S1641].color_0;

#line 451
    uint _S1648 = gSetMaterial_gMaterialData_0[_S1641].flags_0;

#line 451
    float4 color_17;
    if(((gSetMaterial_gMaterialData_0[_S1641].flags_0) & 1U) != 0U)
    {

#line 453
        float4 _S1649 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1641].baseColorView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);

#line 453
        color_17 = color_16 * _S1649;

#line 452
    }
    else
    {

#line 452
        color_17 = color_16;

#line 452
    }

    float3 emission_8 = gSetMaterial_gMaterialData_0[_S1641].emissive_0.xyz;

#line 454
    bool _S1650;
    if(any(emission_8 > 0.0f))
    {

#line 455
        _S1650 = (_S1648 & 8U) != 0U;

#line 455
    }
    else
    {

#line 455
        _S1650 = false;

#line 455
    }

#line 455
    float3 emission_9;

#line 455
    if(_S1650)
    {

#line 456
        float4 _S1651 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1641].emissiveView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);

#line 456
        emission_9 = emission_8 * EmissiveTexel_0(_S1651.xyz);

#line 455
    }
    else
    {

#line 455
        emission_9 = emission_8;

#line 455
    }

    if((_S1648 & 64U) != 0U)
    {

#line 458
        return color_17.xyz;
    }

#line 459
    Surface_0 surface_16;
    surface_16.occlusion_1 = 1.0f;
    surface_16.normal_29 = normal_59;
    surface_16.geometryNormal_7 = hit_16.normal_2;
    surface_16.clearcoat_1 = 0.0f;
    surface_16.clearcoatRoughness_0 = 0.0f;
    surface_16.clearcoatNormal_0 = normal_59;
    float3 _S1652 = (float3)0.0f;

#line 466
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

#line 481
    float4 _S1653 = gSetMaterial_gMaterialData_0[_S1641].specularColor_0;
    float4 specularColor_2 = float4(gSetMaterial_gMaterialData_0[_S1641].specularColor_0.xyz, 1.0f);

#line 482
    float side_1;

#line 482
    float reach_6;
    if((_S1648 & 512U) != 0U)
    {
        surface_16.f0_4 = specularColor_2.xyz;
        surface_16.f90_3 = 1.0f;
        surface_16.diffuseColor_0 = color_17.xyz;
        surface_16.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[_S1641].roughness_0);

#line 483
    }
    else
    {

#line 483
        float metallic_6 = gSetMaterial_gMaterialData_0[_S1641].metallic_0;

#line 483
        float roughness_24 = gSetMaterial_gMaterialData_0[_S1641].roughness_0;

#line 494
        if((_S1648 & 32U) != 0U)
        {
            float4 _S1654 = TracedSample_0(gSetMaterial_gMaterialData_0[_S1641].metallicRoughnessView_0, texCoords_3, weights_11, worldArea_3, coneWidth_1);

#line 496
            float2 sample_8 = _S1654.xy;
            float roughness_25 = roughness_24 * sample_8.x;

#line 497
            side_1 = metallic_6 * sample_8.y;

#line 497
            reach_6 = roughness_25;

#line 494
        }
        else
        {

#line 494
            side_1 = metallic_6;

#line 494
            reach_6 = roughness_24;

#line 494
        }

#line 501
        float3 _S1655 = color_17.xyz;

#line 501
        float3 _S1656 = (float3)side_1;

#line 501
        surface_16.f0_4 = lerp(DielectricFresnel0_0(_S1653.w, SurroundingIor_0(position_68), specularColor_2.xyz, gSetMaterial_gMaterialData_0[_S1641].specular_0), _S1655, _S1656);
        surface_16.f90_3 = lerp(gSetMaterial_gMaterialData_0[_S1641].specular_0, 1.0f, side_1);
        surface_16.diffuseColor_0 = lerp(_S1655, _S1652, _S1656);
        surface_16.roughness_11 = reach_6;

#line 483
    }

#line 507
    float3 view_45 = - direction_36;


    float3 specularShare_0 = EnvironmentBrdf_0(surface_16.f0_4, surface_16.f90_3, surface_16.roughness_11, max(dot(normal_59, view_45), 9.9999997473787516e-05f));
    SurfaceUnderSpecular_0(surface_16, specularShare_0);

    gTracedHitEmission_0 = emission_9;
    gTracedHitPoint_0 = position_68;
    if(any(emission_9 > 0.0f))
    {

#line 515
        _S1650 = EmittersLight_0();

#line 515
    }
    else
    {

#line 515
        _S1650 = false;

#line 515
    }

#line 515
    gTracedHitEmitter_0 = _S1650;

    bool cells_4;
    uint2 _S1657 = TracedLightRange_0(position_68, cells_4);

#line 524
    bool _S1658 = ((gPushConstants_0.shadows_0) & 2U) != 0U;
    float _S1659 = max(1.5f * coneWidth_1, 9.9999997473787516e-05f * hit_16.t_0);

#line 525
    lightIt_3 = 0U;

#line 525
    float3 radiance_14 = emission_9;
    for(;;)
    {

#line 526
        if(lightIt_3 < (_S1657.y))
        {
        }
        else
        {

#line 526
            break;
        }

#line 526
        uint lightIndex_12;

        if(cells_4)
        {

#line 528
            lightIndex_12 = gSetModelInstances_gGiLightIndices_0[frameIndex_16].Load(_S1657.x + lightIt_3);

#line 528
        }
        else
        {

#line 528
            lightIndex_12 = lightIt_3;

#line 528
        }
        LightData_0 light_39 = gSetModelInstances_gLights_0.Load(lightIndex_12);


        float3 toMirror_2;
        float3 mirrored_2 = LightMirror_1(lightIndex_12, light_39, position_68, hit_16.normal_2, toMirror_2);
        float mirrorNDotL_0 = dot(normal_59, toMirror_2);
        if(any(mirrored_2 > 0.0f))
        {

#line 535
            _S1650 = mirrorNDotL_0 > 0.0f;

#line 535
        }
        else
        {

#line 535
            _S1650 = false;

#line 535
        }

#line 535
        if(_S1650)
        {

#line 535
            radiance_13 = radiance_14 + BaseLobe_0(surface_16, view_45, toMirror_2, mirrorNDotL_0) * mirrorNDotL_0 * light_39.intensity_0.xyz * mirrored_2;

#line 535
        }
        else
        {

#line 535
            radiance_13 = radiance_14;

#line 535
        }

        float3 toLight_20;
        float falloff_2 = LightFalloff_0(light_39, position_68, toLight_20);
        float nDotL_6 = dot(normal_59, toLight_20);

#line 539
        bool _S1660;
        if(falloff_2 <= 0.0f)
        {

#line 540
            _S1660 = true;

#line 540
        }
        else
        {

#line 540
            _S1660 = nDotL_6 <= 0.0f;

#line 540
        }

#line 540
        if(_S1660)
        {

#line 540
            radiance_14 = radiance_13;
            lightIt_3 = lightIt_3 + 1U;

#line 526
            continue;
        }

#line 543
        float3 _S1661 = (float3)1.0f;

#line 543
        float3 through_9;
        if((LightWaterHeld_0(lightIndex_12, light_39, position_68)) < 1.0f)
        {
            if((dot(hit_16.normal_2, toLight_20)) >= 0.0f)
            {

#line 546
                side_1 = 1.0f;

#line 546
            }
            else
            {

#line 546
                side_1 = -1.0f;

#line 546
            }
            if((light_39.type_0) == 0U)
            {

#line 547
                reach_6 = 1.00000001504746622e+30f;

#line 547
            }
            else
            {

#line 547
                reach_6 = distance(light_39.positionRange_0.xyz, position_68) - _S1659;

#line 547
            }
            float _S1662 = ShadowOccluder_0(position_68 + hit_16.normal_2 * side_1 * _S1659, toLight_20, reach_6, true);

#line 548
            if(_S1662 >= 0.0f)
            {

#line 548
                through_9 = _S1652;

#line 548
            }
            else
            {

#line 548
                through_9 = _S1661;

#line 548
            }

            ShadowMapPlace_0 place_18;

#line 550
            bool _S1663;
            if(any(through_9 > 0.0f))
            {

#line 551
                _S1663 = _S1658;

#line 551
            }
            else
            {

#line 551
                _S1663 = false;

#line 551
            }

#line 551
            bool _S1664;

#line 551
            if(_S1663)
            {

#line 551
                uint _S1665 = PlaceInShadowMap_0(lightIndex_12, light_39, position_68, hit_16.normal_2, toLight_20, place_18);

#line 551
                _S1664 = _S1665 == 0U;

#line 551
            }
            else
            {

#line 551
                _S1664 = false;

#line 551
            }

#line 551
            float3 through_10;

#line 551
            if(_S1664)
            {

#line 551
                through_10 = ShadowTransmittance_0(place_18, true);

#line 551
            }
            else
            {

#line 551
                through_10 = through_9;

#line 551
            }

#line 551
            through_9 = through_10;

#line 544
        }
        else
        {

#line 544
            through_9 = _S1661;

#line 544
        }

#line 555
        float3 through_11 = LightWater_1(lightIndex_12, light_39, position_68, hit_16.normal_2, toLight_20, through_9);
        if(all(through_11 <= 0.0f))
        {

#line 556
            radiance_14 = radiance_13;
            lightIt_3 = lightIt_3 + 1U;

#line 526
            continue;
        }

#line 558
        float nDotL_7 = dot(normal_59, toLight_20);
        if(nDotL_7 <= 0.0f)
        {

#line 559
            radiance_14 = radiance_13;
            lightIt_3 = lightIt_3 + 1U;

#line 526
            continue;
        }

#line 526
        radiance_14 = radiance_13 + BaseLobe_0(surface_16, view_45, toLight_20, nDotL_7) * nDotL_7 * light_39.intensity_0.xyz * falloff_2 * through_11;

#line 526
        lightIt_3 = lightIt_3 + 1U;

#line 526
    }

#line 570
    if(EmittersLight_0())
    {

#line 576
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

#line 584
                    _S1650 = EmitterCausticsTraced_0();

#line 584
                }
                else
                {

#line 584
                    _S1650 = false;

#line 584
                }

#line 584
                if(_S1650)
                {
                    float _S1666 = max(coneWidth_1, _S1659);
                    float3 _S1667 = TracedEmitterHidden_0(position_68, normal_59, hit_16.normal_2, _S1659, _S1666 * _S1666, seen_11, kept_19);

#line 587
                    radiance_13 = _S1667;

#line 584
                }
                else
                {

#line 584
                    radiance_13 = seen_11;

#line 584
                }

#line 580
            }
            else
            {

#line 580
                radiance_13 = seen_10;

#line 580
            }

#line 580
            radiance_14 = radiance_14 + surface_16.diffuseColor_0 * radiance_13;

#line 576
        }

#line 594
        if(!PathSamples_0())
        {

#line 594
            _S1650 = (Luminance_0(specularShare_0)) >= 0.10000000149011612f;

#line 594
        }
        else
        {

#line 594
            _S1650 = false;

#line 594
        }

#line 594
        if(_S1650)
        {
            EmitterRandom_0 random_11 = EmitterRandomAt_0(gFragmentPixel_0 ^ uint2(9541U, 62609U), gSetModelInstances_gEmitterData_0[frameIndex_16].Load(int(0)).frame_0);
            float _S1668 = max(coneWidth_1, _S1659);
            float _S1669 = _S1668 * _S1668;

#line 598
            EmitterReservoir_0 reservoir_4 = EmitterCandidates_0(position_68, normal_59, 2U, _S1669, random_11);
            bool visible_5;
            bool throughGlass_2;
            float3 irradiance_2 = EmitterShade_0(reservoir_4, position_68, normal_59, _S1659, _S1669, true, true, false, visible_5, throughGlass_2);
            if(visible_5)
            {
                Surface_0 specular_6 = surface_16;
                specular_6.diffuseColor_0 = _S1652;
                EmitterPoint_0 _S1670 = EmitterPointAt_0(reservoir_4.triangle_0, reservoir_4.barycentrics_3);

#line 606
                float3 toPoint_3 = normalize(_S1670.position_62 - position_68);

#line 606
                radiance_14 = radiance_14 + BaseLobe_0(specular_6, view_45, toPoint_3, max(dot(normal_59, toPoint_3), 9.9999997473787516e-05f)) * irradiance_2;

#line 602
            }

#line 594
        }

#line 570
    }

#line 612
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


#line 1509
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

#line 1527
        bool _S1671 = EnvironmentUnderWater_0(int(0), origin_21, direction_37, water_2);
        if(_S1671)
        {

#line 1529
            return water_2;
        }
        float3 fogLight_4;
        float3 fogTransmittance_3;

#line 1532
        FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), direction_37, origin_21, roughness_26, fogLight_4, fogTransmittance_3);

        return EnvironmentRadiance_1(int(0), direction_37, roughness_26) * fogTransmittance_3 + fogLight_4;
    }
    t_7 = hit_17.t_0;
    moving_6 = hit_17.moves_0;

#line 1537
    bool _S1672;
    if(!fromGlass_0)
    {

#line 1538
        _S1672 = !hit_17.frontFace_0;

#line 1538
    }
    else
    {

#line 1538
        _S1672 = false;

#line 1538
    }

#line 1538
    if(_S1672)
    {

#line 1538
        _S1672 = ((hit_17.flags_3) & 1U) == 0U;

#line 1538
    }
    else
    {

#line 1538
        _S1672 = false;

#line 1538
    }

#line 1538
    if(_S1672)
    {
        valid_2 = false;
        return (float3)0.0f;
    }
    float3 _S1673 = TracedHitRadiance_0(direction_37, hit_17, origin_21 + direction_37 * hit_17.t_0, cone_4.width_3 + cone_4.spread_13 * hit_17.t_0, indirect_1);

#line 1543
    return _S1673;
}


#line 167 "src/gfx/shaders/ginear.slang"
bool GiNearAccumulated_0(GiData_0 gi_20)
{
    return ((gi_20.nearGather_0) & 9U) == 1U;
}


#line 2125
struct GiNearSurface_0
{
    float distance_12;
    float3 normal_60;
    float frames_0;
    float mark_0;
};


#line 2151
GiNearSurface_0 GiNearSurfaceUnpack_0(float2 packed_1)
{
    uint bits_3 = asuint(packed_1.y);
    uint code_0 = bits_3 & 131071U;
    GiNearSurface_0 surface_17;
    surface_17.distance_12 = packed_1.x;
    surface_17.normal_60 = GiFromOctahedral_0(float2(float((bits_3 >> 17U) & 63U), float((bits_3 >> 23U) & 63U)) / 63.0f * 2.0f - 1.0f);

#line 2157
    float _S1674;
    if(code_0 < 32768U)
    {

#line 2158
        _S1674 = float(code_0) / 128.0f;

#line 2158
    }
    else
    {

#line 2158
        _S1674 = float(code_0 - 32768U) + 256.0f;

#line 2158
    }

#line 2158
    surface_17.frames_0 = _S1674;
    if((bits_3 & 2147483648U) != 0U)
    {

#line 2159
        _S1674 = 1.0f;

#line 2159
    }
    else
    {

#line 2159
        _S1674 = 0.0f;

#line 2159
    }

#line 2159
    surface_17.mark_0 = _S1674;
    return surface_17;
}

GiNearSurface_0 GiNearSurfaceLoad_0(Texture2D<float4 > surfaces_0, int2 pixel_12)
{
    return GiNearSurfaceUnpack_0(surfaces_0.Load(int3(pixel_12, int(0))).xy);
}


#line 344 "src/gfx/shaders/gi.slang"
float GiHeld_0(float3 position_69)
{

#line 344
    uint _S1675 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 344
    uint clipIt_6 = 0U;

#line 344
    float unheld_2 = 1.0f;



    for(;;)
    {

#line 348
        bool _S1676;

#line 348
        if(clipIt_6 < _S1675)
        {

#line 348
            _S1676 = unheld_2 > 0.0f;

#line 348
        }
        else
        {

#line 348
            _S1676 = false;

#line 348
        }

#line 348
        if(_S1676)
        {
        }
        else
        {

#line 348
            break;
        }

#line 349
        float unheld_3 = unheld_2 - unheld_2 * GiClipWeight_0(GiClipViewAt_0(clipIt_6), position_69);

#line 348
        clipIt_6 = clipIt_6 + 1U;

#line 348
        unheld_2 = unheld_3;

#line 348
    }

    return 1.0f - unheld_2;
}


#line 672 "src/gfx/shaders/traced.slang"
bool TracedIndirectSeen_0(float3 position_70, float3 normal_61, out float3 light_40)
{
    light_40 = (float3)0.0f;

#line 674
    StructuredBuffer<ViewData_0 > _S1677 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];

#line 674
    uint _S1678 = gShadingViewId_0;

    GiData_0 gi_21 = GiClip_0(0U);

#line 676
    bool _S1679;
    if((gi_21.enabled_1) == 0U)
    {

#line 677
        _S1679 = true;

#line 677
    }
    else
    {

#line 677
        _S1679 = !GiNearAccumulated_0(gi_21);

#line 677
    }

#line 677
    if(_S1679)
    {

#line 677
        _S1679 = true;

#line 677
    }
    else
    {

#line 677
        _S1679 = (gi_21.nearShow_0) != 0U;

#line 677
    }

#line 677
    if(_S1679)
    {

#line 678
        return false;
    }

#line 679
    float4 clip_25 = mul(_S1677[_S1678].viewProjection_1, float4(position_70, 1.0f));
    float _S1680 = clip_25.w;

#line 680
    if(_S1680 <= 0.0f)
    {

#line 681
        return false;
    }

#line 682
    float2 _S1681 = _S1677[_S1678].viewport_0.zw;

#line 682
    float2 _S1682 = _S1677[_S1678].viewport_0.xy;

#line 682
    float2 at_35 = (clip_25.xy / _S1680 * 0.5f + 0.5f) * _S1681 + _S1682;
    if(any(at_35 < _S1682))
    {

#line 683
        _S1679 = true;

#line 683
    }
    else
    {

#line 683
        _S1679 = any(at_35 >= (_S1682 + _S1681));

#line 683
    }

#line 683
    if(_S1679)
    {

#line 684
        return false;
    }

#line 685
    int2 _S1683 = int2(at_35);
    uint current_1 = (gi_21.nearFrame_0) & 1U;
    GiNearSurface_0 surface_18 = GiNearSurfaceLoad_0(gSetGlobalTextures_gTextures_0[36U + current_1], _S1683);
    float expected_2 = distance(_S1677[_S1678].eyePosition_0.xyz, position_70);
    if((surface_18.distance_12) < 0.0f)
    {

#line 689
        _S1679 = true;

#line 689
    }
    else
    {

#line 689
        _S1679 = (abs(surface_18.distance_12 - expected_2)) > (0.0099999997764825821f * expected_2);

#line 689
    }

#line 689
    if(_S1679)
    {

#line 689
        _S1679 = true;

#line 689
    }
    else
    {

#line 689
        _S1679 = (dot(surface_18.normal_60, normal_61)) < 0.89999997615814209f;

#line 689
    }

#line 689
    if(_S1679)
    {

#line 690
        return false;
    }

#line 691
    float4 near_0 = gSetGlobalTextures_gTextures_0[38U + current_1].Load(int3(_S1683, int(0)));
    float _S1684 = near_0.w;

#line 692
    if(!(_S1684 >= 0.10000000149011612f))
    {

#line 693
        return false;
    }

#line 694
    light_40 = lerp(EnvironmentIrradiance_0(int(0), normal_61, position_70.y), near_0.xyz / _S1684, (float3)GiHeld_0(position_70));
    return true;
}


#line 329 "src/gfx/shaders/shading.slang"
float EnvironmentSeenWhole_0(float3 indirect_2, float3 irradiance_3)
{
    float3 _S1685 = (float3)9.99999997475242708e-07f;

#line 331
    float3 stops_0 = abs(log2(max(indirect_2, _S1685) / max(irradiance_3, _S1685)));
    return 1.0f - smoothstep(0.0f, 0.5f, max(stops_0.x, max(stops_0.y, stops_0.z)));
}


#line 318
float ReflectionIndirectShare_0(float roughness_27, float whole_0)
{
    return smoothstep(0.20000000298023224f, 0.89999997615814209f, roughness_27) * (1.0f - whole_0);
}


#line 230 "src/gfx/shaders/gi.slang"
float3 GiVoxelCoordinate_0(GiData_0 gi_22, float3 position_71, uint level_14)
{
    return (position_71 - gi_22.volumeOrigin_0.xyz) / (gi_22.volumeOrigin_0.w * float(1U << level_14));
}


#line 6360
GiSample_0 GiSampleVoxel_0(GiClipView_0 gi_23, int3 at_36)
{
    int4 texel_5 = int4(at_36.x + int(gi_23.volumeImageX_1), at_36.y, at_36.z + int(gi_23.volumeImage_1.w), int(0));

    float4 last_6 = gSetGlobalTextures_gGiVolumes_0[int(4)].Load(texel_5);

#line 6363
    GiSample_0 result_20;

    float _S1686 = last_6.w;

#line 6365
    bool _S1687 = _S1686 > 1.00000001168609742e-07f;

#line 6365
    result_20.valid_1 = _S1687;

#line 6365
    float scale_7;
    if(_S1687)
    {

#line 6366
        scale_7 = 1.0f / _S1686;

#line 6366
    }
    else
    {

#line 6366
        scale_7 = 0.0f;

#line 6366
    }
    result_20.r_6 = gSetGlobalTextures_gGiVolumes_0[int(0)].Load(texel_5) * scale_7;
    result_20.g_1 = gSetGlobalTextures_gGiVolumes_0[int(1)].Load(texel_5) * scale_7;
    result_20.b_2 = gSetGlobalTextures_gGiVolumes_0[int(2)].Load(texel_5) * scale_7;
    result_20.z_0 = gSetGlobalTextures_gGiVolumes_0[int(3)].Load(texel_5) * scale_7;
    float3 _S1688 = last_6.xyz * scale_7;

#line 6371
    if(result_20.valid_1)
    {

#line 6371
        scale_7 = _S1686;

#line 6371
    }
    else
    {

#line 6371
        scale_7 = 0.0f;

#line 6371
    }

#line 6371
    result_20.last_4 = float4(_S1688, scale_7);
    result_20.inside_0 = true;
    result_20.held_0 = 1.0f;
    return result_20;
}


#line 18 "src/gfx/shaders/ginear.slang"
float GiNearVoxelSize_0(float3 position_72)
{

#line 18
    uint _S1689 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 18
    uint clipIt_7 = 0U;

#line 18
    float remaining_4 = 1.0f;

#line 18
    float size_13 = 0.0f;

#line 23
    for(;;)
    {

#line 23
        bool _S1690;

#line 23
        if(clipIt_7 < _S1689)
        {

#line 23
            _S1690 = remaining_4 > 0.0f;

#line 23
        }
        else
        {

#line 23
            _S1690 = false;

#line 23
        }

#line 23
        if(_S1690)
        {
        }
        else
        {

#line 23
            break;
        }
        GiClipView_0 clip_26 = GiClipViewAt_0(clipIt_7);
        float weight_8 = GiClipWeight_0(clip_26, position_72);
        if(weight_8 <= 0.0f)
        {

#line 28
            clipIt_7 = clipIt_7 + 1U;

#line 23
            continue;
        }

#line 29
        float share_16 = remaining_4 * weight_8;

        float size_14 = size_13 + share_16 * clip_26.volumeOrigin_1.w;

#line 31
        remaining_4 = remaining_4 - share_16;

#line 31
        size_13 = size_14;

#line 23
        clipIt_7 = clipIt_7 + 1U;

#line 23
    }

#line 33
    if(remaining_4 < 1.0f)
    {

#line 33
        remaining_4 = size_13 / (1.0f - remaining_4);

#line 33
    }
    else
    {

#line 33
        remaining_4 = 0.0f;

#line 33
    }

#line 33
    return remaining_4;
}


#line 6384 "src/gfx/shaders/gi.slang"
bool GiHitSample_0(GiData_0 walk_6, float3 position_73, float3 normal_62, float3 from_12, out GiSample_0 sample_9)
{
    float4 _S1691 = (float4)0.0f;

#line 6386
    sample_9.r_6 = _S1691;

#line 6386
    sample_9.g_1 = _S1691;

#line 6386
    sample_9.b_2 = _S1691;

#line 6386
    sample_9.z_0 = _S1691;

#line 6386
    sample_9.last_4 = _S1691;

#line 6386
    sample_9.valid_1 = false;

#line 6386
    sample_9.inside_0 = false;

#line 6386
    sample_9.held_0 = 0.0f;
    uint index_12;
    float4 radiance_15;
    GiVoxel_0 voxel_18;
    uint clipIndex_4;
    bool _S1692 = GiHitVoxelFrom_1(walk_6.clip_0, walk_6.clipCount_0, position_73, normal_62, from_12, index_12, radiance_15, voxel_18, clipIndex_4);

#line 6391
    if(!_S1692)
    {

#line 6392
        return false;
    }

#line 6393
    GiVoxel_0 kept_20 = gSetModelInstances_gGiStaticVoxels_0[index_12];

#line 6393
    bool _S1693;
    if((gSetModelInstances_gGiStaticVoxels_0[index_12].albedo_0) != (voxel_18.albedo_0))
    {

#line 6394
        _S1693 = true;

#line 6394
    }
    else
    {

#line 6394
        _S1693 = (kept_20.normal_0) != (voxel_18.normal_0);

#line 6394
    }

#line 6394
    if(_S1693)
    {

#line 6395
        return false;
    }

#line 6396
    GiClipView_0 clip_27 = GiClipViewAt_0(clipIndex_4);
    uint3 size_15 = clip_27.volumeSize_1.xyz;
    uint local_7 = index_12 - clip_27.voxelFirst_1;
    uint _S1694 = size_15.x;

#line 6399
    uint _S1695 = local_7 % _S1694;

#line 6399
    int _S1696 = int(_S1695);

#line 6399
    uint _S1697 = local_7 / _S1694;

#line 6399
    uint _S1698 = size_15.y;

#line 6399
    uint _S1699 = _S1697 % _S1698;

#line 6399
    int _S1700 = int(_S1699);

#line 6399
    uint _S1701 = local_7 / (_S1694 * _S1698);

#line 6399
    sample_9 = GiSampleVoxel_0(clip_27, int3(_S1696, _S1700, int(_S1701)));
    return sample_9.valid_1;
}


#line 6163
void GiSidesClips_0(float3 position_74, float3 normal_63, out uint  clips_0[int(2)])
{
    clips_0[int(0)] = 4294967295U;
    clips_0[int(1)] = 4294967295U;

#line 6166
    uint _S1702 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 6166
    uint clipIt_8 = 0U;

#line 6166
    float remaining_5 = 1.0f;

#line 6166
    uint found_6 = 0U;



    for(;;)
    {

#line 6170
        bool _S1703;

#line 6170
        if(clipIt_8 < _S1702)
        {

#line 6170
            _S1703 = remaining_5 > 0.0f;

#line 6170
        }
        else
        {

#line 6170
            _S1703 = false;

#line 6170
        }

#line 6170
        bool _S1704;

#line 6170
        if(_S1703)
        {

#line 6170
            _S1704 = found_6 < 2U;

#line 6170
        }
        else
        {

#line 6170
            _S1704 = false;

#line 6170
        }

#line 6170
        if(_S1704)
        {
        }
        else
        {

#line 6170
            break;
        }
        GiClipView_0 clip_28 = GiClipViewAt_0(clipIt_8);
        float weight_9 = GiClipWeight_0(clip_28, position_74);
        if(weight_9 <= 0.0f)
        {

#line 6175
            clipIt_8 = clipIt_8 + 1U;

#line 6170
            continue;
        }

#line 6176
        float3 _S1705 = float3(clip_28.volumeSize_1.xyz);
        float _S1706 = clip_28.volumeOrigin_1.w;

#line 6177
        float3 _S1707 = (position_74 + normal_63 * (0.5f * _S1706) - clip_28.volumeOrigin_1.xyz) / _S1706;

#line 6177
        float3 coordinate_10 = _S1707;
        coordinate_10[int(0)] = clamp(_S1707.x, 0.5f, _S1705.x - 0.5f) + float(clip_28.volumeImageX_1);
        coordinate_10[int(2)] = clamp(coordinate_10.z, 0.5f, _S1705.z - 0.5f) + float(clip_28.volumeImage_1.w);
        float4 last_7 = gSetGlobalTextures_gGiVolumes_0[int(4)].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], coordinate_10 / float3(clip_28.volumeImage_1.xyz), 0.0f);
        float _S1708 = last_7.w;

#line 6181
        float settled_0;

#line 6181
        if(_S1708 > 1.00000001168609742e-07f)
        {

#line 6181
            settled_0 = 1.0f - GiYoung_0(last_7.z / _S1708);

#line 6181
        }
        else
        {

#line 6181
            settled_0 = 1.0f;

#line 6181
        }
        if(settled_0 <= 0.0f)
        {

#line 6183
            clipIt_8 = clipIt_8 + 1U;

#line 6170
            continue;
        }

#line 6184
        uint _S1709 = found_6 + 1U;

#line 6184
        clips_0[found_6] = clipIt_8;

#line 6184
        remaining_5 = remaining_5 - remaining_5 * weight_9 * settled_0;

#line 6184
        found_6 = _S1709;

#line 6170
        clipIt_8 = clipIt_8 + 1U;

#line 6170
    }

#line 6187
    return;
}


#line 794
bool GiMarkedApart_0(float4 texel_6)
{
    float _S1710 = texel_6.w;

#line 796
    float marks_1;

#line 796
    if(_S1710 > 0.0f)
    {

#line 796
        marks_1 = texel_6.z / _S1710;

#line 796
    }
    else
    {

#line 796
        marks_1 = 0.0f;

#line 796
    }
    return (fmod(marks_1, 128.0f)) > 32.0f;
}


#line 5864
uint GiSidesPlain_0(GiClipView_0 clip_29)
{
    return (536870912U | (((clip_29.level_1) & 3U) << 27U)) | 16384U;
}


#line 5857
uint GiSidesHeader_0(GiClipView_0 clip_30, int3 base_5)
{

    uint3 parity_1 = uint3(base_5) & 1U;
    return ((536870912U | (((clip_30.level_1) & 3U) << 27U)) | ((((parity_1.x) | ((parity_1.y) << 1U)) | ((parity_1.z) << 2U)) << 8U)) | 255U;
}


#line 1335
bool GiAheadPlaneKnown_0(uint word_3)
{
    return (word_3 >> int(16)) != 0U;
}

float GiAheadPlane_0(uint word_4)
{
    return float((word_4 >> int(16)) - 1U) / 65534.0f * 4.0f - 3.0f;
}


#line 5770
bool GiClipSees_0(GiClipView_0 gi_24, float3 position_75, float3 normal_64, int3 at_37)
{

    uint index_13 = gi_24.voxelFirst_1 + GiVoxelIndex_0(uint3(at_37), gi_24.volumeSize_1.xyz);
    GiVoxel_0 voxel_19 = gSetModelInstances_gGiVoxels_0[index_13];
    float _S1711 = gi_24.volumeOrigin_1.w;

#line 5775
    float3 point_13 = position_75 + normal_64 * (0.10000000149011612f * _S1711);



    uint ahead_2 = gSetModelInstances_gGiAhead_0[index_13];
    float3 _S1712 = GiVoxelApex_0(gi_24, index_13, gSetModelInstances_gGiVoxels_0[index_13], at_37);

#line 5780
    bool _S1713;
    if(((gSetModelInstances_gGiVoxels_0[index_13].albedo_0) >> int(24)) != 0U)
    {

#line 5781
        _S1713 = GiAheadPlaneKnown_0(ahead_2);

#line 5781
    }
    else
    {

#line 5781
        _S1713 = false;

#line 5781
    }

#line 5781
    float3 from_13;

#line 5781
    if(_S1713)
    {

#line 5781
        from_13 = gi_24.volumeOrigin_1.xyz + (float3(at_37) + 0.5f) * _S1711 + GiVoxelNormal_0(voxel_19.normal_0) * ((GiAheadPlane_0(ahead_2) + 0.10000000149011612f) * _S1711);

#line 5781
    }
    else
    {

#line 5781
        from_13 = _S1712;

#line 5781
    }

    bool _S1714 = GiPointSees_0(gi_24, from_13, point_13);

#line 5783
    return _S1714;
}


#line 5878
uint GiSidesMask_0(GiClipView_0 clip_31, float3 position_76, float3 normal_65)
{

#line 5884
    uint3 _S1715 = clip_31.volumeSize_1.xyz;
    float _S1716 = clip_31.volumeOrigin_1.w;

#line 5885
    int3 _S1717 = int3(floor((position_76 + normal_65 * (0.10000000149011612f * _S1716) - clip_31.volumeOrigin_1.xyz) / _S1716));

#line 5885
    bool marked_0 = false;

#line 5885
    uint voxelIt_0 = 0U;

    for(;;)
    {

#line 5887
        bool _S1718;

#line 5887
        if(voxelIt_0 < 27U)
        {

#line 5887
            _S1718 = !marked_0;

#line 5887
        }
        else
        {

#line 5887
            _S1718 = false;

#line 5887
        }

#line 5887
        if(_S1718)
        {
        }
        else
        {

#line 5887
            break;
        }
        int3 at_38 = _S1717 + int3(int(voxelIt_0 % 3U), int(voxelIt_0 / 3U % 3U), int(voxelIt_0 / 9U)) - int(1);
        if(GiInside_0(at_38, _S1715))
        {

#line 5890
            marked_0 = GiMarkedApart_0(gSetGlobalTextures_gGiVolumes_0[int(4)].Load(int4(at_38.x + int(clip_31.volumeImageX_1), at_38.y, at_38.z + int(clip_31.volumeImage_1.w), int(0))));

#line 5890
        }
        else
        {

#line 5890
            marked_0 = false;

#line 5890
        }

#line 5887
        voxelIt_0 = voxelIt_0 + 1U;

#line 5887
    }

#line 5892
    if(!marked_0)
    {

#line 5893
        return GiSidesPlain_0(clip_31);
    }

    int3 _S1719 = int3(floor(GiSidesTap_0(clip_31, position_76, normal_65)));
    uint _S1720 = GiSidesHeader_0(clip_31, _S1719);

#line 5897
    uint cornerIt_8 = 0U;

#line 5897
    uint mask_5 = _S1720;
    for(;;)
    {

#line 5898
        if(cornerIt_8 < 8U)
        {
        }
        else
        {

#line 5898
            break;
        }
        int3 at_39 = _S1719 + int3(int(cornerIt_8 & 1U), int((cornerIt_8 >> int(1)) & 1U), int(cornerIt_8 >> int(2)));
        if(!GiInside_0(at_39, _S1715))
        {

#line 5901
            marked_0 = true;

#line 5901
        }
        else
        {

#line 5901
            bool _S1721 = GiClipSees_0(clip_31, position_76, normal_65, at_39);

#line 5901
            marked_0 = _S1721;

#line 5901
        }

#line 5901
        if(marked_0)
        {

#line 5902
            cornerIt_8 = cornerIt_8 + 1U;

#line 5898
            continue;
        }

#line 5898
        mask_5 = mask_5 & (~(1U << cornerIt_8));

#line 5898
        cornerIt_8 = cornerIt_8 + 1U;

#line 5898
    }

#line 5905
    return mask_5;
}


#line 6215
GiSeen_0 GiSeenAt_0(float3 position_77, float3 normal_66)
{
    uint  clips_1[int(2)];
    GiSidesClips_0(position_77, normal_66, clips_1);
    GiSeen_0 seen_12;

#line 6219
    uint slotIt_2 = 0U;
    for(;;)
    {

#line 6220
        if(slotIt_2 < 2U)
        {
        }
        else
        {

#line 6220
            break;
        }

#line 6220
        uint _S1722 = slotIt_2;

#line 6220
        uint _S1723 = slotIt_2;

#line 6220
        uint _S1724;
        if((clips_1[_S1723]) != 4294967295U)
        {

#line 6221
            uint _S1725 = GiSidesMask_0(GiClipViewAt_0(clips_1[_S1723]), position_77, normal_66);

#line 6221
            _S1724 = _S1725;

#line 6221
        }
        else
        {

#line 6221
            _S1724 = 0U;

#line 6221
        }

#line 6221
        seen_12.masks_0[_S1722] = _S1724;

#line 6220
        slotIt_2 = slotIt_2 + 1U;

#line 6220
    }

    return seen_12;
}


#line 1460
uint GiFlagIndex_0(GiData_0 gi_25, uint block_0)
{
    return gi_25.flagFirst_0 + block_0 * 3U;
}


#line 6517
bool GiMovingSurface_0(float3 position_78, float3 normal_67)
{

#line 6517
    uint _S1726 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 6517
    uint clipIt_9 = 0U;


    for(;;)
    {

#line 6520
        if(clipIt_9 < _S1726)
        {
        }
        else
        {

#line 6520
            break;
        }
        GiData_0 gi_26 = GiClip_0(clipIt_9);
        if((gi_26.moving_0) == 0U)
        {

#line 6524
            return false;
        }

#line 6525
        uint3 size_16 = GiLevelSize_0(gi_26, 0U);
        if(!GiInside_0(int3(floor(GiVoxelCoordinate_0(gi_26, position_78, 0U))), size_16))
        {

#line 6527
            clipIt_9 = clipIt_9 + 1U;

#line 6520
            continue;
        }

#line 6528
        uint3 _S1727 = GiLevelSize_0(gi_26, 2U);

#line 6528
        int stepIt_0 = int(-1);
        for(;;)
        {

#line 6529
            if(stepIt_0 <= int(1))
            {
            }
            else
            {

#line 6529
                break;
            }
            int3 _S1728 = int3(floor(GiVoxelCoordinate_0(gi_26, position_78 + normal_67 * (0.5f * float(stepIt_0) * gi_26.volumeOrigin_0.w), 0U)));

#line 6531
            bool _S1729;
            if(!GiInside_0(_S1728, size_16))
            {

#line 6532
                _S1729 = true;

#line 6532
            }
            else
            {

#line 6532
                _S1729 = gSetModelInstances_gGiFlags_0[GiFlagIndex_0(gi_26, GiVoxelIndex_0(uint3(_S1728) >> 2U, _S1727)) + 1U] != (gi_26.frameStamp_0);

#line 6532
            }

#line 6532
            if(_S1729)
            {

#line 6533
                stepIt_0 = stepIt_0 + int(1);

#line 6529
                continue;
            }



            uint index_14 = gi_26.voxelFirst_0 + GiVoxelIndex_0(uint3(_S1728), size_16);
            GiVoxel_0 held_4 = gSetModelInstances_gGiVoxels_0[index_14];
            GiVoxel_0 kept_21 = gSetModelInstances_gGiStaticVoxels_0[index_14];

#line 6536
            bool _S1730;
            if((gSetModelInstances_gGiVoxels_0[index_14].albedo_0) != (gSetModelInstances_gGiStaticVoxels_0[index_14].albedo_0))
            {

#line 6537
                _S1730 = true;

#line 6537
            }
            else
            {

#line 6537
                _S1730 = (held_4.normal_0) != (kept_21.normal_0);

#line 6537
            }

#line 6537
            if(_S1730)
            {

#line 6538
                return true;
            }

#line 6529
            stepIt_0 = stepIt_0 + int(1);

#line 6529
        }

#line 6540
        return false;
    }
    return false;
}


#line 6555
float3 GiSurfaceBias_0(float3 normal_68, float3 view_46, bool moving_7)
{
    uint frameIndex_17 = gPushConstants_0.frameIndex_0;

#line 6557
    bool anchored_0;
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].trace_0) == 1U)
    {

#line 6558
        anchored_0 = (gSetModelInstances_gGi_0[frameIndex_17][int(0)].cacheRayCount_0) != 0U;

#line 6558
    }
    else
    {

#line 6558
        anchored_0 = false;

#line 6558
    }
    if(anchored_0)
    {

#line 6559
        anchored_0 = !moving_7;

#line 6559
    }
    else
    {

#line 6559
        anchored_0 = false;

#line 6559
    }

#line 6559
    float3 _S1731;

#line 6559
    if(anchored_0)
    {

#line 6559
        _S1731 = normal_68 * 0.5f;

#line 6559
    }
    else
    {

#line 6559
        _S1731 = normal_68 * 0.75f + view_46 * 1.5f;

#line 6559
    }

#line 6559
    return _S1731;
}

float3 GiSurfaceBias_1(float3 position_79, float3 normal_69, float3 view_47, out bool moving_8)
{
    bool _S1732 = GiMovingSurface_0(position_79, normal_69);

#line 6564
    moving_8 = _S1732;
    return GiSurfaceBias_0(normal_69, view_47, _S1732);
}


#line 800 "src/gfx/shaders/giworld.slang"
float GiWorldClipLevel_0(float3 position_80)
{

#line 800
    uint _S1733 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 800
    uint last_8 = 0U;

#line 800
    uint clipIt_10 = 0U;

#line 800
    float remaining_6 = 1.0f;

#line 800
    float level_15 = 0.0f;

#line 806
    for(;;)
    {

#line 806
        bool _S1734;

#line 806
        if(clipIt_10 < _S1733)
        {

#line 806
            _S1734 = remaining_6 > 0.0f;

#line 806
        }
        else
        {

#line 806
            _S1734 = false;

#line 806
        }

#line 806
        if(_S1734)
        {
        }
        else
        {

#line 806
            break;
        }
        GiClipView_0 clip_32 = GiClipViewAt_0(clipIt_10);

        float weight_10 = GiClipWeight_0(clip_32, position_80);
        if(weight_10 <= 0.0f)
        {

#line 806
            uint _S1735 = clipIt_10 + 1U;

#line 806
            last_8 = clip_32.level_1;

#line 806
            clipIt_10 = _S1735;

#line 806
            continue;
        }

#line 813
        float _S1736 = remaining_6 * weight_10;

#line 813
        float level_16 = level_15 + _S1736 * float(clip_32.level_1);

#line 813
        remaining_6 = remaining_6 - _S1736;

#line 813
        level_15 = level_16;

#line 806
        uint _S1735 = clipIt_10 + 1U;

#line 806
        last_8 = clip_32.level_1;

#line 806
        clipIt_10 = _S1735;

#line 806
    }

#line 816
    return level_15 + remaining_6 * float(last_8);
}


#line 2693 "src/gfx/shaders/gi.slang"
uint GiFinestClipHolding_0(float3 position_81, uint clip_33)
{

#line 2693
    uint clipIt_11 = 0U;

    for(;;)
    {

#line 2695
        if(clipIt_11 < clip_33)
        {
        }
        else
        {

#line 2695
            break;
        }
        GiClipView_0 view_48 = GiClipViewAt_0(clipIt_11);
        if(all((abs(position_81 - view_48.fadeCenter_1.xyz)) < (view_48.fadeExtent_1.xyz)))
        {

#line 2699
            return clipIt_11;
        }

#line 2695
        clipIt_11 = clipIt_11 + 1U;

#line 2695
    }

#line 2701
    return clip_33;
}


#line 96 "src/gfx/shaders/giworld.slang"
uint GiWorldHash_0(int3 place_19, uint level_17, uint bucket_4)
{
    return GiWorldMix_0((uint(place_19.x) * 73856093U) ^ (GiWorldMix_0((uint(place_19.y) * 19349663U) ^ (GiWorldMix_0(((uint(place_19.z) * 83492791U) ^ (level_17 << int(3))) ^ bucket_4)))));
}

uint GiWorldKey_0(int3 place_20, uint level_18, uint bucket_5)
{
    return (GiWorldMix_0((uint(place_20.z) * 1663821211U) ^ (GiWorldMix_0((uint(place_20.x) * 2232777461U) ^ (GiWorldMix_0((((uint(place_20.y) * 2654435761U) ^ (bucket_5 << int(5))) ^ level_18) ^ 2769414579U)))))) | 1U;
}


#line 70
uint GiWorldCellWord_0(uint cell_7, uint word_5)
{
    return 8U + cell_7 * 37U + word_5;
}


#line 147
void GiWorldSeed_0(uint cell_8, int3 place_21, uint level_19, uint bucket_6)
{
    uint frameIndex_18 = gPushConstants_0.frameIndex_0;
    uint _S1737 = level_19 + 1U;

#line 150
    if(_S1737 >= (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldLevelCount_0))
    {

#line 151
        return;
    }
    int3 parentPlace_0 = place_21 >> int(1);

    uint _S1738 = GiWorldHash_0(parentPlace_0, _S1737, bucket_6);
    uint _S1739 = GiWorldKey_0(parentPlace_0, _S1737, bucket_6);

#line 156
    uint _S1740 = gSetModelInstances_gGi_0[frameIndex_18][int(0)].worldCellCount_0;

#line 156
    uint parent_0 = 4294967295U;

#line 156
    uint probeIt_1 = 0U;


    for(;;)
    {

#line 159
        bool _S1741;

#line 159
        if(probeIt_1 < 16U)
        {

#line 159
            _S1741 = parent_0 == 4294967295U;

#line 159
        }
        else
        {

#line 159
            _S1741 = false;

#line 159
        }

#line 159
        if(_S1741)
        {
        }
        else
        {

#line 159
            break;
        }
        uint index_15 = (_S1738 + probeIt_1) & (_S1740 - 1U);
        uint found_7 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_15, 0U)] == 0U)
        {

#line 164
            break;
        }

#line 165
        if(found_7 == _S1739)
        {

#line 165
            parent_0 = index_15;

#line 165
        }

#line 159
        probeIt_1 = probeIt_1 + 1U;

#line 159
    }

#line 168
    if(parent_0 == 4294967295U)
    {

#line 169
        return;
    }

#line 170
    uint count_10 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 2U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 2U)] == 0U)
    {

#line 172
        return;
    }

#line 172
    uint wordIt_0 = 0U;
    for(;;)
    {

#line 173
        if(wordIt_0 < 9U)
        {
        }
        else
        {

#line 173
            break;
        }
        uint _S1742 = 4U + wordIt_0;

#line 175
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1742)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1742)];
        uint _S1743 = 16U + wordIt_0;

#line 176
        gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, _S1743)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, _S1743)];

#line 173
        wordIt_0 = wordIt_0 + 1U;

#line 173
    }

#line 178
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 2U)] = min(count_10, 64U);
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 15U)] = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 15U)];
    gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_8, 3U)] = min(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(parent_0, 3U)], 64U);
    return;
}




uint GiWorldFind_0(int3 place_22, uint level_20, uint bucket_7, bool insert_1)
{

#line 187
    uint stalestAge_2;

#line 187
    uint stalest_2;

#line 187
    uint _S1744 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellCount_0;

#line 187
    uint frame_3 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0;

#line 192
    uint _S1745 = GiWorldHash_0(place_22, level_20, bucket_7);
    uint key_1 = GiWorldKey_0(place_22, level_20, bucket_7);

#line 193
    uint stalestAge_3 = 0U;

#line 193
    uint stalest_3 = 4294967295U;

#line 193
    uint probeIt_2 = 0U;


    for(;;)
    {

#line 196
        if(probeIt_2 < 16U)
        {
        }
        else
        {

#line 196
            break;
        }
        uint index_16 = (_S1745 + probeIt_2) & (_S1744 - 1U);
        uint keyWord_1 = GiWorldCellWord_0(index_16, 0U);
        uint found_8 = gSetModelInstances_gGiWorld_0[keyWord_1];
        if(gSetModelInstances_gGiWorld_0[keyWord_1] == key_1)
        {

#line 202
            return index_16;
        }

#line 203
        if(found_8 == 0U)
        {
            if(!insert_1)
            {

#line 206
                return 4294967295U;
            }
            uint previous_2;
            InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_1], 0U, key_1, previous_2);

#line 209
            if(previous_2 == 0U)
            {
                uint _S1746;
                InterlockedAdd(gSetModelInstances_gGiWorld_0[2U], 1U, _S1746);

#line 212
                GiWorldSeed_0(index_16, place_22, level_20, bucket_7);
                return index_16;
            }
            if(previous_2 == key_1)
            {

#line 216
                return index_16;
            }

#line 217
            probeIt_2 = probeIt_2 + 1U;

#line 196
            continue;
        }

#line 219
        uint age_3 = frame_3 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(index_16, 1U)];
        if(age_3 > stalestAge_3)
        {

#line 220
            stalestAge_2 = age_3;

#line 220
            stalest_2 = index_16;

#line 220
        }
        else
        {

#line 220
            stalestAge_2 = stalestAge_3;

#line 220
            stalest_2 = stalest_3;

#line 220
        }

#line 220
        stalestAge_3 = stalestAge_2;

#line 220
        stalest_3 = stalest_2;

#line 196
        probeIt_2 = probeIt_2 + 1U;

#line 196
    }

#line 226
    if(!insert_1)
    {

#line 227
        return 4294967295U;
    }

#line 227
    bool _S1747;
    if(stalest_3 != 4294967295U)
    {

#line 228
        _S1747 = stalestAge_3 > 0U;

#line 228
    }
    else
    {

#line 228
        _S1747 = false;

#line 228
    }

#line 228
    if(_S1747)
    {
        uint keyWord_2 = GiWorldCellWord_0(stalest_3, 0U);
        uint old_12 = gSetModelInstances_gGiWorld_0[keyWord_2];

        uint previous_3;
        InterlockedCompareExchange(gSetModelInstances_gGiWorld_0[keyWord_2], gSetModelInstances_gGiWorld_0[keyWord_2], key_1, previous_3);

#line 234
        if(previous_3 == old_12)
        {
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 1U)] = frame_3;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 2U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 3U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 14U)] = 0U;
            gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 15U)] = 0U;

#line 240
            stalestAge_2 = 0U;
            for(;;)
            {

#line 241
                if(stalestAge_2 < 3U)
                {
                }
                else
                {

#line 241
                    break;
                }

#line 242
                gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 34U + stalestAge_2)] = 0U;

#line 241
                stalestAge_2 = stalestAge_2 + 1U;

#line 241
            }

#line 241
            stalest_2 = 0U;

            for(;;)
            {

#line 243
                if(stalest_2 < 9U)
                {
                }
                else
                {

#line 243
                    break;
                }

#line 244
                gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(stalest_3, 4U + stalest_2)] = 0U;

#line 243
                stalest_2 = stalest_2 + 1U;

#line 243
            }

            uint _S1748;
            InterlockedAdd(gSetModelInstances_gGiWorld_0[3U], 1U, _S1748);

#line 246
            GiWorldSeed_0(stalest_3, place_22, level_20, bucket_7);
            return stalest_3;
        }
        if(previous_3 == key_1)
        {

#line 250
            return stalest_3;
        }

#line 228
    }

#line 252
    uint _S1749;
    InterlockedAdd(gSetModelInstances_gGiWorld_0[4U], 1U, _S1749);

#line 253
    return 4294967295U;
}


#line 130
float3 GiWorldWhereOf_0(uint cell_9)
{
    uint first_13 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 34U)];
    if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 34U)] == 0U)
    {

#line 134
        return (float3)-2.0f;
    }

#line 135
    return float3(asfloat(first_13), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 35U)]), asfloat(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_9, 36U)])) - 1.0f;
}


#line 658
float GiWorldReach_0(GiClipView_0 clip_34, float3 from_14, float3 to_3)
{
    uint3 size_17 = clip_34.volumeSize_1.xyz;
    float _S1750 = clip_34.volumeOrigin_1.w;

#line 661
    float3 start_2 = (from_14 - clip_34.volumeOrigin_1.xyz) / _S1750;
    float3 delta_1 = (to_3 - from_14) / _S1750;
    float end_2 = length(delta_1);
    if(end_2 <= 9.99999997475242708e-07f)
    {

#line 665
        return 1.0f;
    }

#line 666
    float3 direction_38 = delta_1 / end_2;
    int3 _S1751 = int3(floor(start_2));

#line 667
    int3 voxel_20 = _S1751;
    vector<bool,3> _S1752 = direction_38 >= 0.0f;

#line 668
    int3 _S1753 = select(_S1752, (int3)int(1), (int3)int(-1));
    float3 inverse_2 = 1.0f / max(abs(direction_38), (float3)9.99999993922529029e-09f);
    float3 next_4 = select(_S1752, float3(_S1751 + int(1)) - start_2, start_2 - float3(_S1751)) * inverse_2;

#line 670
    bool clear_1;

#line 675
    if(!GiInside_0(_S1751, size_17))
    {

#line 675
        clear_1 = true;

#line 675
    }
    else
    {

#line 675
        clear_1 = ((gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)].albedo_0) >> int(24)) == 0U;

#line 675
    }

#line 675
    uint stepIt_1 = 0U;
    for(;;)
    {

#line 676
        if(stepIt_1 < 16U)
        {
        }
        else
        {

#line 676
            break;
        }
        float _S1754 = min(next_4.x, min(next_4.y, next_4.z));
        if(_S1754 >= end_2)
        {

#line 680
            break;
        }

#line 680
        bool _S1755;
        if((next_4.x) < (next_4.y))
        {

#line 681
            _S1755 = (next_4.x) < (next_4.z);

#line 681
        }
        else
        {

#line 681
            _S1755 = false;

#line 681
        }

#line 681
        if(_S1755)
        {
            next_4[int(0)] = next_4[int(0)] + inverse_2.x;
            voxel_20[int(0)] = voxel_20[int(0)] + _S1753.x;

#line 681
        }
        else
        {


            if((next_4.y) < (next_4.z))
            {
                next_4[int(1)] = next_4[int(1)] + inverse_2.y;
                voxel_20[int(1)] = voxel_20[int(1)] + _S1753.y;

#line 686
            }
            else
            {

#line 693
                next_4[int(2)] = next_4[int(2)] + inverse_2.z;
                voxel_20[int(2)] = voxel_20[int(2)] + _S1753.z;

#line 686
            }

#line 681
        }

#line 696
        if(!GiInside_0(voxel_20, size_17))
        {

#line 697
            return 1.0f;
        }

#line 698
        GiVoxel_0 found_9 = gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)];
        if(((gSetModelInstances_gGiVoxels_0[clip_34.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_20), size_17)].albedo_0) >> int(24)) != 0U)
        {

#line 699
            bool _S1756;

            if(!clear_1)
            {

#line 701
                _S1756 = (dot(GiVoxelNormal_0(found_9.normal_0), direction_38)) > -0.5f;

#line 701
            }
            else
            {

#line 701
                _S1756 = false;

#line 701
            }

#line 701
            if(_S1756)
            {

#line 702
                stepIt_1 = stepIt_1 + 1U;

#line 676
                continue;
            }

#line 703
            return _S1754 / end_2;
        }

#line 703
        clear_1 = true;

#line 676
        stepIt_1 = stepIt_1 + 1U;

#line 676
    }

#line 707
    return 1.0f;
}


#line 3600 "src/gfx/shaders/gi.slang"
void GiCacheUnpackFaces_0(uint4  words_0[int(3)], out float3  faces_2[int(6)])
{
    float  halves_0[int(18)];

#line 3602
    uint wordIt_1 = 0U;
    for(;;)
    {

#line 3603
        if(wordIt_1 < 9U)
        {
        }
        else
        {

#line 3603
            break;
        }
        float2 pair_0 = GiUnpackHalf2_0(words_0[wordIt_1 / 4U][wordIt_1 % 4U]);
        uint _S1757 = wordIt_1 * 2U;

#line 3606
        halves_0[_S1757] = pair_0.x;
        halves_0[_S1757 + 1U] = pair_0.y;

#line 3603
        wordIt_1 = wordIt_1 + 1U;

#line 3603
    }

#line 3603
    uint faceIt_0 = 0U;

#line 3609
    for(;;)
    {

#line 3609
        if(faceIt_0 < 6U)
        {
        }
        else
        {

#line 3609
            break;
        }

#line 3610
        uint _S1758 = faceIt_0 * 3U;

#line 3610
        faces_2[faceIt_0] = float3(halves_0[_S1758], halves_0[_S1758 + 1U], halves_0[_S1758 + 2U]);

#line 3609
        faceIt_0 = faceIt_0 + 1U;

#line 3609
    }

    return;
}


#line 379 "src/gfx/shaders/giworld.slang"
void GiWorldLoadFaces_0(uint cell_10, out float3  faces_3[int(6)], uint first_14)
{
    uint4  words_1[int(3)];

#line 381
    uint wordIt_2 = 0U;
    for(;;)
    {

#line 382
        if(wordIt_2 < 12U)
        {
        }
        else
        {

#line 382
            break;
        }

#line 383
        uint _S1759 = wordIt_2 / 4U;

#line 383
        uint _S1760 = wordIt_2 % 4U;

#line 383
        uint _S1761;

#line 383
        if(wordIt_2 < 9U)
        {

#line 383
            _S1761 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_10, first_14 + wordIt_2)];

#line 383
        }
        else
        {

#line 383
            _S1761 = 0U;

#line 383
        }

#line 383
        words_1[_S1759][_S1760] = _S1761;

#line 382
        wordIt_2 = wordIt_2 + 1U;

#line 382
    }

    GiCacheUnpackFaces_0(words_1, faces_3);
    return;
}


#line 722
float GiWorldLevelFaces_0(float3 position_82, float3 normal_70, uint bucket_8, uint level_21, GiClipView_0 clip_35, float3 lifted_0, float lift_0, float share_17, inout float3  sum_6[int(6)])
{

    float side_2 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_21);
    float3 coordinate_11 = position_82 / side_2 - 0.5f;
    int3 _S1762 = int3(floor(coordinate_11));
    float3 _S1763 = coordinate_11 - float3(_S1762);
    uint _S1764 = min(bucket_8, 5U) / 2U;
    float3  levelSum_0[int(6)];

#line 730
    uint faceIt_1 = 0U;
    for(;;)
    {

#line 731
        if(faceIt_1 < 6U)
        {
        }
        else
        {

#line 731
            break;
        }

#line 732
        levelSum_0[faceIt_1] = (float3)0.0f;

#line 731
        faceIt_1 = faceIt_1 + 1U;

#line 731
    }

#line 731
    uint cornerIt_9 = 0U;

#line 731
    float weightSum_0 = 0.0f;


    for(;;)
    {

#line 734
        if(cornerIt_9 < 8U)
        {
        }
        else
        {

#line 734
            break;
        }
        int3 corner_7 = int3(int(cornerIt_9 & 1U), int((cornerIt_9 >> int(1)) & 1U), int(cornerIt_9 >> int(2)));
        float3 weights_12 = lerp(1.0f - _S1763, _S1763, float3(corner_7));
        weights_12[_S1764] = 1.0f;
        float weight_11 = weights_12.x * weights_12.y * weights_12.z;
        if(weight_11 <= 0.0f)
        {

#line 741
            cornerIt_9 = cornerIt_9 + 1U;

#line 734
            continue;
        }

#line 742
        int3 _S1765 = _S1762 + corner_7;

#line 742
        uint cell_11 = GiWorldFind_0(_S1765, level_21, bucket_8, false);
        if(cell_11 == 4294967295U)
        {

#line 744
            cornerIt_9 = cornerIt_9 + 1U;

#line 734
            continue;
        }

#line 745
        float3 where_0 = GiWorldWhereOf_0(cell_11);

#line 745
        float3 where_1;
        if((where_0.x) < -1.0f)
        {

#line 746
            where_1 = (float3)0.5f;

#line 746
        }
        else
        {

#line 746
            where_1 = where_0;

#line 746
        }

        float weight_12 = weight_11 * saturate((0.75f - abs(coordinate_11[_S1764] + 0.5f - float(_S1762[_S1764] + corner_7[_S1764]) - where_1[_S1764])) / 0.5f);
        if(weight_12 <= 0.0f)
        {

#line 750
            cornerIt_9 = cornerIt_9 + 1U;

#line 734
            continue;
        }

#line 754
        float weight_13 = weight_12 * min(float(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 3U)]) / 16.0f, 1.0f) * saturate((192.0f - float(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldFrame_0 - gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_11, 1U)])) / 128.0f);
        if(weight_13 <= 0.0f)
        {

#line 756
            cornerIt_9 = cornerIt_9 + 1U;

#line 734
            continue;
        }

#line 762
        float3 target_2 = (float3(_S1765) + where_1) * side_2;
        float weight_14 = weight_13 * GiWorldReach_0(clip_35, lifted_0, target_2 + normal_70 * (lift_0 - dot(target_2 - position_82, normal_70)));
        if(weight_14 <= 0.0f)
        {

#line 765
            cornerIt_9 = cornerIt_9 + 1U;

#line 734
            continue;
        }

#line 766
        float3  cellFaces_0[int(6)];
        GiWorldLoadFaces_0(cell_11, cellFaces_0, 16U);

#line 767
        faceIt_1 = 0U;
        for(;;)
        {

#line 768
            if(faceIt_1 < 6U)
            {
            }
            else
            {

#line 768
                break;
            }

#line 769
            levelSum_0[faceIt_1] = levelSum_0[faceIt_1] + cellFaces_0[faceIt_1] * weight_14;

#line 768
            faceIt_1 = faceIt_1 + 1U;

#line 768
        }

#line 768
        weightSum_0 = weightSum_0 + weight_14;

#line 734
        cornerIt_9 = cornerIt_9 + 1U;

#line 734
    }

#line 772
    if(!(weightSum_0 > 9.9999997473787516e-05f))
    {

#line 773
        return 0.0f;
    }

#line 774
    float covered_4 = saturate(weightSum_0);

#line 774
    faceIt_1 = 0U;
    for(;;)
    {

#line 775
        if(faceIt_1 < 6U)
        {
        }
        else
        {

#line 775
            break;
        }

#line 776
        sum_6[faceIt_1] = sum_6[faceIt_1] + levelSum_0[faceIt_1] * (share_17 * covered_4 / weightSum_0);

#line 775
        faceIt_1 = faceIt_1 + 1U;

#line 775
    }

    return covered_4;
}


#line 819
bool GiWorldFaces_0(float3 position_83, float3 normal_71, out float3  faces_4[int(6)], out float confidence_0)
{

#line 819
    uint faceIt_2 = 0U;

    for(;;)
    {

#line 821
        if(faceIt_2 < 6U)
        {
        }
        else
        {

#line 821
            break;
        }

#line 822
        faces_4[faceIt_2] = (float3)0.0f;

#line 821
        faceIt_2 = faceIt_2 + 1U;

#line 821
    }

    confidence_0 = 0.0f;
    uint frameIndex_19 = gPushConstants_0.frameIndex_0;

#line 824
    bool _S1766;
    if(Skipped_0(4U))
    {

#line 825
        _S1766 = true;

#line 825
    }
    else
    {

#line 825
        _S1766 = (gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldOn_0) == 0U;

#line 825
    }

#line 825
    if(_S1766)
    {

#line 826
        return false;
    }
    uint _S1767 = gSetModelInstances_gGi_0[frameIndex_19][int(0)].worldLevelCount_0 - 1U;

#line 828
    float _S1768 = min(GiWorldClipLevel_0(position_83), float(_S1767));
    uint _S1769 = GiWorldBucket_0(normal_71);
    uint lower_0 = uint(floor(_S1768));
    float _S1770 = _S1768 - float(lower_0);


    GiClipView_0 clip_36 = GiClipViewAt_0(GiFinestClipHolding_0(position_83, gSetModelInstances_gGi_0[frameIndex_19][int(0)].clipCount_0 - 1U));
    float lift_1 = 2.0f * clip_36.volumeOrigin_1.w;
    float3 _S1771 = position_83 + normal_71 * lift_1;

#line 836
    uint passIt_0 = 0U;
    for(;;)
    {

#line 837
        if(passIt_0 < 2U)
        {
        }
        else
        {

#line 837
            break;
        }
        uint _S1772 = min(lower_0 + passIt_0, _S1767);

#line 839
        float share_18;
        if(passIt_0 == 0U)
        {

#line 840
            share_18 = 1.0f - _S1770;

#line 840
        }
        else
        {

#line 840
            share_18 = _S1770;

#line 840
        }
        if(share_18 <= 0.0f)
        {

#line 842
            passIt_0 = passIt_0 + 1U;

#line 837
            continue;
        }

#line 843
        float _S1773 = GiWorldLevelFaces_0(position_83, normal_71, _S1769, _S1772, clip_36, _S1771, lift_1, share_18, faces_4);

#line 843
        confidence_0 = confidence_0 + share_18 * _S1773;

#line 837
        passIt_0 = passIt_0 + 1U;

#line 837
    }

#line 845
    if(!(confidence_0 > 9.9999997473787516e-05f))
    {

#line 846
        return false;
    }

#line 846
    faceIt_2 = 0U;
    for(;;)
    {

#line 847
        if(faceIt_2 < 6U)
        {
        }
        else
        {

#line 847
            break;
        }

#line 848
        faces_4[faceIt_2] = faces_4[faceIt_2] / confidence_0;

#line 847
        faceIt_2 = faceIt_2 + 1U;

#line 847
    }

    confidence_0 = saturate(confidence_0);
    return true;
}




GiSample_0 GiWorldBlend_0(GiSample_0 sample_10, float3 position_84, float3 normal_72)
{

#line 856
    GiSample_0 _S1774 = sample_10;

    float3  faces_5[int(6)];
    float confidence_1;
    bool _S1775 = GiWorldFaces_0(position_84, normal_72, faces_5, confidence_1);

#line 860
    if(!_S1775)
    {

#line 861
        return _S1774;
    }

#line 861
    float keep_0;
    if(_S1774.valid_1)
    {

#line 862
        keep_0 = 1.0f - confidence_1;

#line 862
    }
    else
    {

#line 862
        keep_0 = 0.0f;

#line 862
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


#line 6578 "src/gfx/shaders/gi.slang"
GiSample_0 GiSampleSurface_0(float3 position_85, float3 normal_73, float3 view_49, GiSeen_0 seen_13, bool retry_0, out bool moving_9, bool world_0)
{
    float3 bias_5 = GiSurfaceBias_1(position_85, normal_73, view_49, moving_9);
    GiSample_0 sample_11 = GiSampleAt_0(position_85, normal_73, bias_5, seen_13);

#line 6581
    bool _S1776;
    if(retry_0)
    {

#line 6582
        _S1776 = !sample_11.valid_1;

#line 6582
    }
    else
    {

#line 6582
        _S1776 = false;

#line 6582
    }

#line 6582
    if(_S1776)
    {

#line 6582
        _S1776 = sample_11.inside_0;

#line 6582
    }
    else
    {

#line 6582
        _S1776 = false;

#line 6582
    }

#line 6582
    GiSample_0 sample_12;

#line 6582
    if(_S1776)
    {

#line 6582
        sample_12 = GiSampleAt_0(position_85, normal_73, bias_5 * 2.0f, seen_13);

#line 6582
    }
    else
    {

#line 6582
        sample_12 = sample_11;

#line 6582
    }

#line 6587
    if(world_0)
    {

#line 6587
        _S1776 = !moving_9;

#line 6587
    }
    else
    {

#line 6587
        _S1776 = false;

#line 6587
    }

#line 6587
    if(_S1776)
    {

#line 6588
        GiSample_0 _S1777 = GiWorldBlend_0(sample_12, position_85, normal_73);

#line 6588
        sample_12 = _S1777;

#line 6587
    }

    return sample_12;
}


#line 6647
void GiMarkSeenHit_0(float3 position_86, float3 bias_6, float width_7)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].cacheRayCount_0) == 0U)
    {

#line 6650
        return;
    }

#line 6650
    uint _S1778 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 6650
    uint clipIt_12 = 0U;

#line 6650
    float remaining_7 = 1.0f;


    for(;;)
    {

#line 6653
        bool _S1779;

#line 6653
        if(clipIt_12 < _S1778)
        {

#line 6653
            _S1779 = remaining_7 > 0.0f;

#line 6653
        }
        else
        {

#line 6653
            _S1779 = false;

#line 6653
        }

#line 6653
        if(_S1779)
        {
        }
        else
        {

#line 6653
            break;
        }
        GiClipView_0 clip_37 = GiClipViewAt_0(clipIt_12);
        float weight_15 = GiClipWeight_0(clip_37, position_86);
        if(weight_15 <= 0.0f)
        {

#line 6658
            clipIt_12 = clipIt_12 + 1U;

#line 6653
            continue;
        }

#line 6659
        float remaining_8 = remaining_7 - remaining_7 * weight_15;

#line 6659
        uint period_0;
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][clipIt_12].cacheSeenFrameCount_0) >= 8U)
        {

#line 6660
            period_0 = 8U;

#line 6660
        }
        else
        {

#line 6660
            period_0 = 1U;

#line 6660
        }
        float _S1780 = clip_37.volumeOrigin_1.w;

#line 6661
        bool _S1781;

#line 6661
        if(width_7 > _S1780)
        {

#line 6661
            _S1781 = true;

#line 6661
        }
        else
        {

#line 6661
            uint _S1782 = clip_37.frameStamp_1 % period_0;

#line 6661
            _S1781 = _S1782 != 0U;

#line 6661
        }

#line 6661
        if(_S1781)
        {

#line 6661
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;

#line 6653
            continue;
        }

#line 6664
        int3 _S1783 = int3(floor((position_86 + bias_6 * _S1780 - clip_37.volumeOrigin_1.xyz) / _S1780 / 4.0f));
        uint3 blocks_0 = GiLevelVoxels_0(clip_37.volumeSize_1.xyz, 2U);
        if(!GiInside_0(_S1783, blocks_0))
        {

#line 6666
            remaining_7 = remaining_8;
            clipIt_12 = clipIt_12 + 1U;

#line 6653
            continue;
        }

#line 6668
        uint index_17 = clip_37.flagFirst_1 + GiVoxelIndex_0(uint3(_S1783), blocks_0) * 3U + 2U;
        if(gSetModelInstances_gGiFlags_0[index_17] != (clip_37.frameStamp_1))
        {

#line 6670
            gSetModelInstances_gGiFlags_0[index_17] = clip_37.frameStamp_1;

#line 6669
        }

#line 6669
        remaining_7 = remaining_8;

#line 6653
        clipIt_12 = clipIt_12 + 1U;

#line 6653
    }

#line 6672
    return;
}


#line 2589 "src/gfx/shaders/ginear.slang"
float GiLookupTrust_0(GiSample_0 sample_13)
{

#line 2589
    float _S1784;

    if(sample_13.valid_1)
    {

#line 2591
        _S1784 = saturate(sample_13.last_4.w / 0.20000000298023224f);

#line 2591
    }
    else
    {

#line 2591
        _S1784 = 0.0f;

#line 2591
    }

#line 2591
    return _S1784;
}


#line 342
GiScreen_0 GiScreenNone_0()
{
    float4x4 _S1785 = float4x4(0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f);

#line 344
    float4 _S1786 = (float4)0.0f;

#line 344
    ViewData_0 _S1787 = { _S1785, _S1786, _S1785, _S1786, _S1785, _S1786, _S1786, 0.0f, 0.0f, 0.0f, 0U, 0U, 0U, 0U, 0U };

#line 344
    int2 _S1788 = (int2)int(0);

#line 344
    float3 _S1789 = (float3)0.0f;

#line 344
    GiScreen_0 screen_6;

#line 344
    screen_6.valid_0 = false;

#line 344
    screen_6.view_12 = _S1787;

#line 344
    screen_6.pixel_0 = _S1788;

#line 344
    screen_6.position_8 = _S1789;

#line 344
    screen_6.normal_11 = _S1789;

#line 344
    screen_6.metersPerPixel_0 = 0.0f;

#line 344
    screen_6.turn_0 = 0U;

#line 344
    screen_6.around_0 = _S1789;
    screen_6.valid_0 = false;
    screen_6.around_0 = (float3)-1.0f;
    return screen_6;
}


#line 1008 "src/gfx/shaders/traced.slang"
float3 TracedNearLight_0(GiData_0 gi_27, float3 position_87, float3 normal_74, float bias_7, float voxel_21, float3 fallback_0)
{

    float2 _S1790 = TracedRandom_1(gFragmentPixel_0 + uint2(17U, 59U));
    float3 t_8;
    float3 b_8;
    ShadowBasis_0(normal_74, t_8, b_8);
    float3 _S1791 = (float3)0.0f;

#line 1015
    uint rayIt_0 = 0U;

#line 1015
    float3 light_41 = _S1791;

#line 1015
    float known_0 = 0.0f;

    for(;;)
    {

#line 1017
        if(rayIt_0 < 1U)
        {
        }
        else
        {

#line 1017
            break;
        }
        float2 u_10 = frac(_S1790 + float(rayIt_0) * float2(0.75487768650054932f, 0.56984031200408936f));
        float _S1792 = 6.2831854820251465f * u_10.y;

#line 1020
        float2 disk_1 = sqrt(u_10.x) * float2(cos(_S1792), sin(_S1792));

        float4 ray_5 = GiNearTrace_1(gi_27, position_87, normal_74, normalize(disk_1.x * t_8 + disk_1.y * b_8 + sqrt(max(1.0f - dot(disk_1, disk_1), 0.0f)) * normal_74), bias_7, voxel_21, false, GiScreenNone_0());
        if((ray_5.w) < 0.0f)
        {

#line 1024
            rayIt_0 = rayIt_0 + 1U;

#line 1017
            continue;
        }

#line 1026
        float known_1 = known_0 + 1.0f;

#line 1026
        light_41 = light_41 + ray_5.xyz;

#line 1026
        known_0 = known_1;

#line 1017
        rayIt_0 = rayIt_0 + 1U;

#line 1017
    }

#line 1028
    if(known_0 > 0.0f)
    {

#line 1028
        light_41 = light_41 / known_0;

#line 1028
    }
    else
    {

#line 1028
        light_41 = fallback_0;

#line 1028
    }

#line 1028
    return light_41;
}


#line 706
void TracedIndirect_0(float3 position_88, float3 normal_75, float3 direction_39, float roughness_28, float3 nearNormal_1, float nearBias_1, float width_8, out float3 indirect_3, out float3 specularRadiance_0)
{



    float3 reflected_2 = DominantDirection_0(normal_75, reflect(direction_39, normal_75), roughness_28);
    specularRadiance_0 = EnvironmentRadiance_1(int(0), reflected_2, roughness_28);

#line 719
    bool _S1793 = TracedIndirectSeen_0(position_88, normal_75, indirect_3);

#line 719
    if(_S1793)
    {

#line 719
        float3 _S1794 = EnvironmentIrradiance_0(int(0), normal_75, position_88.y);



        specularRadiance_0 = lerp(specularRadiance_0 * saturate(Luminance_0(indirect_3) / max(Luminance_0(_S1794), 9.9999997473787516e-05f)), indirect_3, (float3)ReflectionIndirectShare_0(roughness_28, EnvironmentSeenWhole_0(indirect_3, _S1794)));
        if(TracedGlossyHere_0())
        {

#line 725
            return;
        }

#line 734
        GiData_0 _S1795 = GiClip_0(0U);

#line 734
        uint clipIt_13 = 0U;
        for(;;)
        {

#line 735
            if(clipIt_13 < (_S1795.clipCount_0))
            {
            }
            else
            {

#line 735
                break;
            }
            GiData_0 clip_38 = GiClip_0(clipIt_13);
            int3 _S1796 = int3(floor(GiVoxelCoordinate_0(clip_38, position_88 + normal_75 * (0.5f * clip_38.volumeOrigin_0.w), 0U)));
            if(!GiInside_0(_S1796, GiLevelSize_0(clip_38, 0U)))
            {

#line 740
                clipIt_13 = clipIt_13 + 1U;

#line 735
                continue;
            }

#line 741
            GiSample_0 held_5 = GiSampleVoxel_0(GiClipViewAt_0(clipIt_13), _S1796);
            if(held_5.valid_1)
            {

#line 743
                specularRadiance_0 = GiEvaluate_0(held_5, reflected_2);

#line 742
            }

            break;
        }
        return;
    }
    GiData_0 gi_28 = GiClip_0(0U);

#line 748
    bool single_0;
    if(nearBias_1 > 0.0f)
    {

#line 749
        single_0 = (gi_28.enabled_1) != 0U;

#line 749
    }
    else
    {

#line 749
        single_0 = false;

#line 749
    }

#line 749
    if(single_0)
    {

#line 749
        single_0 = (gi_28.nearReach_0) > 0.0f;

#line 749
    }
    else
    {

#line 749
        single_0 = false;

#line 749
    }

#line 749
    if(single_0)
    {

#line 749
        single_0 = GiTracesBvh_0(gi_28);

#line 749
    }
    else
    {

#line 749
        single_0 = false;

#line 749
    }

#line 749
    float voxel_22;

#line 749
    if(single_0)
    {

#line 749
        voxel_22 = GiNearVoxelSize_0(position_88);

#line 749
    }
    else
    {

#line 749
        voxel_22 = 0.0f;

#line 749
    }


    bool moving_10 = false;

#line 761
    if((gi_28.enabled_1) != 0U)
    {

#line 761
        single_0 = (gi_28.trace_0) == 1U;

#line 761
    }
    else
    {

#line 761
        single_0 = false;

#line 761
    }

#line 761
    if(single_0)
    {

#line 761
        single_0 = (gi_28.cacheRayCount_0) != 0U;

#line 761
    }
    else
    {

#line 761
        single_0 = false;

#line 761
    }
    GiSample_0 sample_14;

#line 762
    bool _S1797;
    if(single_0)
    {

#line 763
        bool _S1798 = GiHitSample_0(gi_28, position_88, nearNormal_1, position_88 - direction_39, sample_14);

#line 763
        _S1797 = _S1798;

#line 763
    }
    else
    {

#line 763
        _S1797 = false;

#line 763
    }

#line 763
    if(!_S1797)
    {
        GiSeen_0 _S1799 = GiSeenNone_0();

#line 765
        GiSeen_0 seen_14;
        if(!single_0)
        {

#line 767
            GiSeen_0 _S1800 = GiSeenAt_0(position_88, normal_75);

#line 767
            seen_14 = _S1800;

#line 766
        }
        else
        {

#line 766
            seen_14 = _S1799;

#line 766
        }

        GiSample_0 _S1801 = GiSampleSurface_0(position_88, normal_75, - direction_39, seen_14, voxel_22 <= 0.0f, moving_10, false);

#line 768
        sample_14 = _S1801;

#line 763
    }

#line 773
    if(TracedGlossyHere_0())
    {

#line 773
        single_0 = width_8 >= 0.0f;

#line 773
    }
    else
    {

#line 773
        single_0 = false;

#line 773
    }

#line 773
    if(single_0)
    {

#line 773
        single_0 = !moving_10;

#line 773
    }
    else
    {

#line 773
        single_0 = false;

#line 773
    }

#line 773
    if(single_0)
    {

#line 774
        GiMarkSeenHit_0(position_88, GiSurfaceBias_0(normal_75, - direction_39, false), width_8);

#line 773
    }

#line 773
    float trust_0;

    if(voxel_22 > 0.0f)
    {

#line 775
        trust_0 = GiLookupTrust_0(sample_14);

#line 775
    }
    else
    {

#line 775
        trust_0 = 1.0f;

#line 775
    }

#line 775
    float3 _S1802;
    if(sample_14.valid_1)
    {

#line 776
        _S1802 = GiEvaluate_0(sample_14, normal_75);

#line 776
    }
    else
    {

#line 776
        float _S1803;

#line 776
        if(sample_14.inside_0)
        {

#line 776
            _S1803 = 0.0f;

#line 776
        }
        else
        {

#line 776
            _S1803 = -1.0f;

#line 776
        }

#line 776
        _S1802 = (float3)_S1803;

#line 776
    }

#line 776
    indirect_3 = _S1802;
    if((_S1802.x) >= 0.0f)
    {
        if(trust_0 < 1.0f)
        {

#line 780
            float3 _S1804 = TracedNearLight_0(gi_28, position_88, nearNormal_1, nearBias_1, voxel_22, indirect_3);

#line 780
            indirect_3 = lerp(_S1804, indirect_3, (float3)trust_0);

#line 779
        }

#line 786
        specularRadiance_0 = lerp(indirect_3, GiEvaluate_0(sample_14, reflected_2), (float3)trust_0);

#line 777
    }
    else
    {

#line 789
        indirect_3 = EnvironmentIrradiance_0(int(0), normal_75, position_88.y);

#line 777
    }

#line 790
    return;
}


#line 1652
float TracedGlossyDensity_0(float3 normal_76, float3 view_50, float alpha_6, float3 direction_40)
{
    if((dot(normal_76, direction_40)) <= 0.0f)
    {

#line 1655
        return 0.0f;
    }

#line 1656
    float _S1805 = max(dot(normal_76, view_50), 9.9999997473787516e-05f);
    float nDotH_3 = saturate(dot(normal_76, normalize(view_50 + direction_40)));
    float alpha2_2 = alpha_6 * alpha_6;
    float d_15 = nDotH_3 * nDotH_3 * (alpha2_2 - 1.0f) + 1.0f;

    return 2.0f * _S1805 / (_S1805 + sqrt(alpha2_2 + (1.0f - alpha2_2) * _S1805 * _S1805)) * alpha2_2 / (3.1415927410125732f * d_15 * d_15) / (4.0f * _S1805);
}


#line 1158
float3 TracedLobeLights_0(TracedLobe_0 at_40)
{
    uint frameIndex_20 = gPushConstants_0.frameIndex_0;
    bool cells_5;
    uint2 _S1806 = TracedLightRange_0(at_40.position_43, cells_5);
    float _S1807 = 0.0010000000474974513f / max(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].exposure_1, 9.99999997475242708e-07f);
    float3 _S1808 = (float3)0.0f;

#line 1164
    uint lightIt_4 = 0U;

#line 1164
    float3 total_7 = _S1808;
    for(;;)
    {

#line 1165
        if(lightIt_4 < (_S1806.y))
        {
        }
        else
        {

#line 1165
            break;
        }

#line 1165
        uint lightIndex_13;

        if(cells_5)
        {

#line 1167
            lightIndex_13 = gSetModelInstances_gGiLightIndices_0[frameIndex_20].Load(_S1806.x + lightIt_4);

#line 1167
        }
        else
        {

#line 1167
            lightIndex_13 = lightIt_4;

#line 1167
        }
        LightData_0 light_42 = gSetModelInstances_gLights_0.Load(lightIndex_13);
        float3 toLight_21;
        float falloff_3 = LightFalloff_0(light_42, at_40.position_43, toLight_21);

#line 1170
        bool _S1809;
        if(falloff_3 <= 0.0f)
        {

#line 1171
            _S1809 = true;

#line 1171
        }
        else
        {

#line 1171
            _S1809 = (dot(at_40.geometryNormal_10, toLight_21)) <= 0.0f;

#line 1171
        }

#line 1171
        if(_S1809)
        {

#line 1172
            lightIt_4 = lightIt_4 + 1U;

#line 1165
            continue;
        }

#line 1173
        float3 _S1810 = light_42.intensity_0.xyz;

#line 1173
        float3 gives_0 = at_40.through_7 * TracedGlossyDensity_0(at_40.normal_34, at_40.view_37, at_40.alpha_1, toLight_21) * _S1810 * falloff_3;
        if(!((Luminance_0(gives_0)) >= _S1807))
        {

#line 1175
            lightIt_4 = lightIt_4 + 1U;

#line 1165
            continue;
        }

#line 1165
        float shadow_7;

#line 1178
        if((LightWaterHeld_0(lightIndex_13, light_42, at_40.position_43)) < 1.0f)
        {

#line 1178
            float reach_7;

            if((light_42.type_0) == 0U)
            {

#line 1180
                reach_7 = 1.00000001504746622e+30f;

#line 1180
            }
            else
            {

#line 1180
                reach_7 = distance(light_42.positionRange_0.xyz, at_40.position_43) - at_40.push_0;

#line 1180
            }
            float _S1811 = ShadowOccluder_0(at_40.position_43 + at_40.geometryNormal_10 * at_40.push_0, toLight_21, reach_7, true);

#line 1181
            if(_S1811 >= 0.0f)
            {

#line 1181
                shadow_7 = 0.0f;

#line 1181
            }
            else
            {

#line 1181
                shadow_7 = 1.0f;

#line 1181
            }

#line 1178
        }
        else
        {

#line 1178
            shadow_7 = 1.0f;

#line 1178
        }

#line 1185
        float3 water_3 = LightWater_1(lightIndex_13, light_42, at_40.position_43, at_40.geometryNormal_10, toLight_21, (float3)shadow_7);
        if(all(water_3 <= 0.0f))
        {

#line 1187
            lightIt_4 = lightIt_4 + 1U;

#line 1165
            continue;
        }

#line 1165
        float3 _S1812;

#line 1188
        if(any(water_3 != 1.0f))
        {

#line 1188
            _S1812 = at_40.through_7 * TracedGlossyDensity_0(at_40.normal_34, at_40.view_37, at_40.alpha_1, toLight_21) * _S1810 * falloff_3 * water_3;

#line 1188
        }
        else
        {

#line 1188
            _S1812 = gives_0;

#line 1188
        }

#line 1188
        total_7 = total_7 + _S1812;

#line 1165
        lightIt_4 = lightIt_4 + 1U;

#line 1165
    }

#line 1190
    return total_7;
}


#line 367 "src/gfx/shaders/emitters.slang"
float EmitterWalk_0(float3 position_89, float3 normal_77, float3 point_14, out uint triangle_3)
{
    triangle_3 = 4294967295U;

#line 369
    uint node_2 = 0U;

#line 369
    uint depthIt_1 = 0U;

#line 369
    float probability_3 = 1.0f;


    for(;;)
    {

#line 372
        if(depthIt_1 < 64U)
        {
        }
        else
        {

#line 372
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

#line 381
        EmitterNode_0 firstNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(_S1813);
        EmitterNode_0 secondNode_0 = gSetModelInstances_gEmitterTree_0[gPushConstants_0.frameIndex_0].Load(second_1);
        float first_15 = EmitterImportance_0(firstNode_0, position_89, normal_77);
        float other_5 = EmitterImportance_0(secondNode_0, position_89, normal_77);
        float _S1814 = first_15 + other_5;

#line 385
        if(!(_S1814 > 0.0f))
        {

#line 386
            return 0.0f;
        }

#line 387
        float3 _S1815 = (float3)0.0f;

#line 387
        float3 _S1816 = max(max(firstNode_0.low_0.xyz - point_14, point_14 - firstNode_0.high_0.xyz), _S1815);
        float3 _S1817 = max(max(secondNode_0.low_0.xyz - point_14, point_14 - secondNode_0.high_0.xyz), _S1815);
        bool toFirst_0 = (dot(_S1816, _S1816)) <= (dot(_S1817, _S1817));

#line 389
        float _S1818;
        if(toFirst_0)
        {

#line 390
            _S1818 = first_15;

#line 390
        }
        else
        {

#line 390
            _S1818 = other_5;

#line 390
        }

#line 390
        float probability_4 = probability_3 * (_S1818 / _S1814);
        if(toFirst_0)
        {

#line 391
            node_2 = _S1813;

#line 391
        }
        else
        {

#line 391
            node_2 = second_1;

#line 391
        }

#line 372
        depthIt_1 = depthIt_1 + 1U;

#line 372
        probability_3 = probability_4;

#line 372
    }

#line 393
    return 0.0f;
}


#line 401
float EmitterDensity_0(float3 position_90, float3 normal_78, float3 point_15)
{
    uint triangle_4;
    float probability_5 = EmitterWalk_0(position_90, normal_78, point_15, triangle_4);
    if(!(probability_5 > 0.0f))
    {

#line 406
        return 0.0f;
    }

#line 407
    EmitterTriangle_0 emitter_1 = gSetModelInstances_gEmitters_0[gPushConstants_0.frameIndex_0].Load(triangle_4);
    float3 across_11 = cross(emitter_1.edge1_0.xyz, emitter_1.edge2_0.xyz);
    float _S1819 = max(length(across_11), 1.00000000317107685e-30f);
    float3 offset_9 = point_15 - position_90;
    float distance2_2 = dot(offset_9, offset_9);
    float cosine_14 = - dot(across_11 / _S1819, offset_9 * rsqrt(max(distance2_2, 1.00000000317107685e-30f)));

#line 412
    float cosine_15;
    if(((asuint(emitter_1.edge2_0.w)) & 1U) != 0U)
    {

#line 413
        cosine_15 = abs(cosine_14);

#line 413
    }
    else
    {

#line 413
        cosine_15 = cosine_14;

#line 413
    }

    if(cosine_15 > 0.0f)
    {

#line 415
        cosine_15 = probability_5 / (0.5f * _S1819) * distance2_2 / cosine_15;

#line 415
    }
    else
    {

#line 415
        cosine_15 = 0.0f;

#line 415
    }

#line 415
    return cosine_15;
}


#line 1675 "src/gfx/shaders/traced.slang"
float3 TracedGlossyEmitters_0(float3 position_91, float3 geometryNormal_18, float3 normal_79, float3 view_51, float alpha_7, float push_2, float nearest2_5, float3 take_1, float least_3, uint2 pixel_13, bool balanced_0)
{


    EmitterRandom_0 random_12 = EmitterRandomAt_0(pixel_13 ^ uint2(32586U, 7047U), TracedFrame_0());
    EmitterReservoir_0 reservoir_5 = EmitterEmpty_0();

    EmitterPoint_0 chosen_2;
    float3 _S1820 = (float3)0.0f;

#line 1683
    chosen_2.position_62 = _S1820;
    chosen_2.normal_52 = _S1820;
    chosen_2.emission_7 = _S1820;
    chosen_2.area_1 = 0.0f;
    chosen_2.doubleSided_0 = false;

#line 1687
    float chosenGives_0 = 0.0f;

#line 1687
    float chosenLobe_0 = 0.0f;

#line 1687
    uint candidateIt_3 = 0U;


    for(;;)
    {

#line 1690
        if(candidateIt_3 < 1U)
        {
        }
        else
        {

#line 1690
            break;
        }
        float probability_6;
        uint triangle_5 = EmitterPick_0(random_12, position_91, normal_79, probability_6);
        float2 barycentrics_6 = EmitterBarycentrics_0(random_12);
        if(triangle_5 == 4294967295U)
        {

#line 1696
            candidateIt_3 = candidateIt_3 + 1U;

#line 1690
            continue;
        }

#line 1697
        EmitterPoint_0 point_16 = EmitterPointAt_0(triangle_5, barycentrics_6);
        float3 offset_10 = point_16.position_62 - position_91;
        float distance2_3 = dot(offset_10, offset_10);
        float3 toPoint_4 = offset_10 * rsqrt(max(distance2_3, 1.00000000317107685e-30f));
        float emitted_2 = - dot(point_16.normal_52, toPoint_4);

#line 1701
        float emitted_3;
        if(point_16.doubleSided_0)
        {

#line 1702
            emitted_3 = abs(emitted_2);

#line 1702
        }
        else
        {

#line 1702
            emitted_3 = emitted_2;

#line 1702
        }

#line 1702
        float lobe_3;

        if((dot(geometryNormal_18, toPoint_4)) > 0.0f)
        {

#line 1704
            lobe_3 = TracedGlossyDensity_0(normal_79, view_51, alpha_7, toPoint_4);

#line 1704
        }
        else
        {

#line 1704
            lobe_3 = 0.0f;

#line 1704
        }
        float gives_1 = lobe_3 * max(emitted_3, 0.0f) / max(distance2_3, nearest2_5);
        float target_3 = Luminance_0(point_16.emission_7) * gives_1;

        bool _S1821 = EmitterReservoir_Add_0(reservoir_5, triangle_5, barycentrics_6, target_3, target_3 * point_16.area_1 / max(probability_6, 1.00000000317107685e-30f), random_12);

#line 1708
        float chosenGives_1;

#line 1708
        float chosenLobe_1;

#line 1708
        if(_S1821)
        {
            chosen_2 = point_16;

#line 1710
            chosenGives_1 = gives_1;

#line 1710
            chosenLobe_1 = lobe_3;

#line 1708
        }
        else
        {

#line 1708
            chosenGives_1 = chosenGives_0;

#line 1708
            chosenLobe_1 = chosenLobe_0;

#line 1708
        }

#line 1708
        chosenGives_0 = chosenGives_1;

#line 1708
        chosenLobe_0 = chosenLobe_1;

#line 1690
        candidateIt_3 = candidateIt_3 + 1U;

#line 1690
    }

#line 1715
    reservoir_5.count_8 = 1.0f;
    EmitterReservoir_Finish_0(reservoir_5);
    if((reservoir_5.triangle_0) == 4294967295U)
    {

#line 1718
        return _S1820;
    }

#line 1719
    float3 estimate_0 = chosen_2.emission_7 * chosenGives_0 * reservoir_5.weight_7;

#line 1719
    float3 estimate_1;
    if(balanced_0)
    {
        float light_43 = EmitterDensity_0(position_91, normal_79, chosen_2.position_62);

#line 1722
        estimate_1 = estimate_0 * (light_43 / (light_43 + chosenLobe_0));

#line 1720
    }
    else
    {

#line 1720
        estimate_1 = estimate_0;

#line 1720
    }

#line 1726
    float takes_0 = Luminance_0(take_1 * estimate_1);
    if(takes_0 < least_3)
    {
        float chance_0 = takes_0 / least_3;
        float _S1822 = EmitterRandom_Next_0(random_12);

#line 1730
        if(!(_S1822 < chance_0))
        {

#line 1731
            return _S1820;
        }

#line 1731
        estimate_1 = estimate_1 / chance_0;

#line 1727
    }

#line 1734
    float3 origin_22 = position_91 + geometryNormal_18 * push_2;
    float3 ray_6 = chosen_2.position_62 - origin_22;
    float span_2 = length(ray_6);
    float _S1823 = ShadowOccluder_0(origin_22, ray_6 / max(span_2, 1.00000000317107685e-30f), span_2 * 0.99900001287460327f, (gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).movingBvh_1) != 0U);

#line 1737
    if(_S1823 >= 0.0f)
    {

#line 1738
        return _S1820;
    }

#line 1739
    return estimate_1;
}


#line 1223
float3 TracedPath_0(GlassPath_0 path_2, TracedCone_0 cone_5, float traveled_0, float roughness_29, uint queryCount_0, bool reflection_1, TracedLobe_0 lobe_4, float3 take_2, float least_4, out float t_9, out bool valid_3, out bool moving_11, out float3 highlights_0, out float3 own_0)
{
    uint lastDrawn_0;

#line 1225
    uint lobeIt_0;

#line 1225
    uint lobeCount_0;

#line 1225
    uint requestIt_0;

#line 1225
    bool reached_0;

#line 1225
    bool mirror_0;

#line 1225
    bool _S1824;

#line 1225
    bool _S1825;

#line 1225
    bool _S1826;

#line 1225
    bool _S1827;

#line 1225
    bool _S1828;

#line 1225
    bool fromGlass_1;

#line 1225
    bool _S1829;

#line 1225
    bool _S1830;

#line 1225
    bool mirroring_0;

#line 1225
    bool going_0;

#line 1225
    float3 light_44;

#line 1225
    float3 direction_41;

#line 1225
    float3 light_45;

#line 1225
    float share_19;

#line 1223
    GlassPath_0 _S1831 = path_2;

#line 1223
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

#line 1241
    uint lastDrawn_1;

    if(lobe_4.drawn_3)
    {

#line 1243
        lastDrawn_1 = 0U;

#line 1243
    }
    else
    {

#line 1243
        lastDrawn_1 = 4294967295U;

#line 1243
    }
    uint _S1837 = MetalBounceCount_0(reflection_1);

#line 1251
    TracedCone_0 mirrorCone_0 = _S1832;


    TracedIndirectRequest_0 _S1838 = TracedIndirectNone_0();

#line 1254
    TracedIndirectRequest_0  requests_0[int(2)];

#line 1254
    requests_0[int(0)] = _S1838;

#line 1254
    requests_0[int(1)] = _S1838;

#line 1254
    bool going_1 = true;

#line 1254
    bool mirroring_1 = false;

#line 1254
    float3 mirrorOrigin_0 = _S1834;

#line 1254
    float3 mirrorDirection_0 = _S1834;

#line 1254
    BvhHit_0 hit_18 = _S1836;

#line 1254
    bool fromGlass_2 = _S1835;

#line 1254
    float3 mirrorWeight_0 = _S1834;

#line 1254
    uint queryIt_0 = 0U;

#line 1254
    uint bounceIt_0 = queryCount_0;

#line 1254
    uint bouncesLeft_0 = _S1837;

#line 1254
    uint lobeCount_1 = 1U;

#line 1254
    float _S1839 = traveled_0;

#line 1254
    float3 light_46 = _S1834;

#line 1259
    for(;;)
    {

#line 1259
        bool mirroring_2 = mirroring_1;

#line 1259
        float3 mirrorOrigin_1 = mirrorOrigin_0;

#line 1259
        float3 mirrorDirection_1 = mirrorDirection_0;

#line 1259
        bool reached_1 = false;

#line 1259
        bool mirror_1 = false;

#line 1259
        BvhHit_0 hit_19 = hit_18;

#line 1259
        bool fromGlass_3 = fromGlass_2;

#line 1259
        float3 mirrorWeight_1 = mirrorWeight_0;

#line 1259
        lastDrawn_0 = lastDrawn_1;

#line 1259
        uint queryIt_1 = queryIt_0;

#line 1259
        lobeIt_0 = bounceIt_0;

#line 1259
        uint bouncesLeft_1 = bouncesLeft_0;

#line 1259
        uint lobeCount_2 = lobeCount_1;

#line 1259
        float _S1840 = _S1839;

#line 1269
        [loop]
        for(;;)
        {

#line 1269
            bool _S1841;

#line 1269
            if(queryIt_1 < lobeIt_0)
            {

#line 1269
                if(going_1)
                {

#line 1269
                    _S1841 = true;

#line 1269
                }
                else
                {

#line 1269
                    _S1841 = mirroring_2;

#line 1269
                }

#line 1269
            }
            else
            {

#line 1269
                _S1841 = false;

#line 1269
            }

#line 1269
            if(_S1841)
            {
            }
            else
            {

#line 1269
                reached_0 = reached_1;

#line 1269
                mirror_0 = mirror_1;

#line 1269
                hit_18 = hit_19;

#line 1269
                mirroring_0 = mirroring_2;

#line 1269
                queryIt_0 = queryIt_1;

#line 1269
                break;
            }
            bool _S1842 = GlassReflectionsOn_0();

#line 1271
            if(_S1842)
            {

#line 1271
                reached_0 = mirroring_2;

#line 1271
            }
            else
            {

#line 1271
                reached_0 = false;

#line 1271
            }

            if(reached_0)
            {

#line 1273
                light_44 = mirrorOrigin_1;

#line 1273
            }
            else
            {

#line 1273
                light_44 = _S1831.origin_14;

#line 1273
            }
            if(reached_0)
            {

#line 1274
                direction_41 = mirrorDirection_1;

#line 1274
            }
            else
            {

#line 1274
                direction_41 = _S1831.direction_28;

#line 1274
            }

#line 1279
            if(!reached_0)
            {

#line 1279
                lobeCount_0 = 4U;

#line 1279
            }
            else
            {

#line 1279
                lobeCount_0 = 0U;

#line 1279
            }
            uint instance_9;

#line 1280
            BvhHit_0 _S1843 = BvhTraceInstances_0(light_44, direction_41, 1.00000001504746622e+30f, false, 3U | lobeCount_0, instance_9);


            if(instance_9 == 2U)
            {

#line 1283
                mirror_0 = true;

#line 1283
            }
            else
            {

#line 1283
                mirror_0 = instance_9 == 3U;

#line 1283
            }
            if(reached_0)
            {

#line 1284
                _S1824 = true;

#line 1284
            }
            else
            {

#line 1284
                _S1824 = !mirror_0;

#line 1284
            }

            if(reached_0)
            {
                uint _S1844 = queryIt_1 + 1U;

#line 1271
                bool _S1845 = reached_0;

#line 1271
                reached_0 = _S1824;

#line 1271
                mirror_0 = _S1845;

#line 1271
                hit_18 = _S1843;

#line 1271
                mirroring_0 = false;

#line 1271
                queryIt_0 = _S1844;

#line 1289
                break;
            }

            bool _S1846 = queryIt_1 == 0U;

#line 1292
            if(_S1846)
            {

#line 1292
                _S1825 = BvhHitSomething_0(_S1843);

#line 1292
            }
            else
            {

#line 1292
                _S1825 = false;

#line 1292
            }

#line 1292
            if(_S1825)
            {

#line 1293
                t_9 = _S1843.t_0;

#line 1292
            }

#line 1297
            TracedLobe_0 bounce_4;
            if(!mirror_0)
            {

#line 1298
                _S1826 = bouncesLeft_1 > 0U;

#line 1298
            }
            else
            {

#line 1298
                _S1826 = false;

#line 1298
            }

#line 1298
            if(_S1826)
            {

#line 1298
                _S1827 = (queryIt_1 + 1U) < lobeIt_0;

#line 1298
            }
            else
            {

#line 1298
                _S1827 = false;

#line 1298
            }

#line 1298
            if(_S1827)
            {

#line 1298
                bool _S1847 = TracedMirror_0(_S1831, _S1843, lobeCount_2 - 1U, _S1832.width_3 + _S1832.spread_13 * (_S1840 + _S1843.t_0), bounce_4);

#line 1298
                _S1828 = _S1847;

#line 1298
            }
            else
            {

#line 1298
                _S1828 = false;

#line 1298
            }

#line 1298
            float3 mirrorDirection_2;

#line 1298
            float3 mirrorWeight_2;

#line 1298
            if(_S1828)
            {
                uint _S1848 = bouncesLeft_1 - 1U;
                if(moving_11)
                {

#line 1301
                    fromGlass_1 = true;

#line 1301
                }
                else
                {

#line 1301
                    fromGlass_1 = _S1843.moves_0;

#line 1301
                }

#line 1301
                moving_11 = fromGlass_1;



                float _S1849 = _S1832.width_3 + _S1832.spread_13 * (_S1840 + _S1843.t_0);

#line 1305
                _S1832.width_3 = _S1849;
                bounce_4.push_0 = max(1.5f * _S1849, 9.9999997473787516e-05f * _S1843.t_0);
                _S1832.spread_13 = _S1832.spread_13 + bounce_4.alpha_1;


                lobes_0[lobeCount_2] = bounce_4;
                uint _S1850 = lobeCount_2 + 1U;

#line 1311
                going_0 = true;

#line 1311
                mirroring_0 = false;

#line 1311
                light_45 = mirrorOrigin_1;

#line 1311
                mirrorDirection_2 = mirrorDirection_1;

#line 1311
                reached_1 = false;

#line 1311
                fromGlass_3 = false;

#line 1311
                mirrorWeight_2 = mirrorWeight_1;

#line 1311
                lastDrawn_0 = lobeCount_2;

#line 1311
                bouncesLeft_1 = _S1848;

#line 1311
                lobeCount_2 = _S1850;

#line 1311
                _S1840 = 0.0f;

#line 1269
                uint _S1851 = queryIt_1 + 1U;

#line 1269
                going_1 = going_0;

#line 1269
                mirroring_2 = mirroring_0;

#line 1269
                mirrorOrigin_1 = light_45;

#line 1269
                mirrorDirection_1 = mirrorDirection_2;

#line 1269
                mirror_1 = reached_0;

#line 1269
                hit_19 = _S1843;

#line 1269
                mirrorWeight_1 = mirrorWeight_2;

#line 1269
                queryIt_1 = _S1851;

#line 1269
                continue;
            }

#line 1316
            if(mirror_0)
            {

                if(moving_11)
                {

#line 1319
                    fromGlass_1 = true;

#line 1319
                }
                else
                {

#line 1319
                    fromGlass_1 = _S1843.moves_0;

#line 1319
                }

#line 1319
                moving_11 = fromGlass_1;
                GlassSurface_0 surface_19 = GlassSurfaceAt_0(_S1831.origin_14, _S1831.direction_28, _S1843, _S1833);
                if(reflection_1)
                {

#line 1321
                    _S1829 = _S1846;

#line 1321
                }
                else
                {

#line 1321
                    _S1829 = false;

#line 1321
                }

#line 1321
                if(_S1829)
                {
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {

#line 1323
                        _S1830 = !_S1843.frontFace_0;

#line 1323
                    }
                    else
                    {

#line 1323
                        _S1830 = false;

#line 1323
                    }

#line 1323
                    _S1831.inside_2 = _S1830;

                    if(_S1830)
                    {

#line 1325
                        light_45 = surface_19.material_0.attenuationColor_0.xyz;

#line 1325
                    }
                    else
                    {

#line 1325
                        light_45 = (float3)1.0f;

#line 1325
                    }

#line 1325
                    _S1831.attenuationColor_2 = light_45;
                    if(_S1831.inside_2)
                    {

#line 1326
                        share_19 = surface_19.material_0.transmission_0.z;

#line 1326
                    }
                    else
                    {

#line 1326
                        share_19 = 0.0f;

#line 1326
                    }

#line 1326
                    _S1831.attenuationDistance_1 = share_19;

                    if(!_S1831.inside_2)
                    {

#line 1328
                        mirroring_0 = !_S1842;

#line 1328
                    }
                    else
                    {

#line 1328
                        mirroring_0 = false;

#line 1328
                    }

#line 1328
                    if(mirroring_0)
                    {

#line 1328
                        float glassRoughness_0;


                        if(((surface_19.material_0.flags_0) & 32U) != 0U)
                        {
                            TextureView_0 textureView_4 = gSetMaterial_gTextureViews_0.Load(surface_19.material_0.metallicRoughnessView_0);
                            float4 _S1852 = SampleViewLevel_0(textureView_4, ViewTexCoord_0(textureView_4, surface_19.texCoord01_9), 0.0f);

#line 1334
                            glassRoughness_0 = surface_19.material_0.roughness_0 * _S1852.x;

#line 1331
                        }
                        else
                        {

#line 1331
                            glassRoughness_0 = surface_19.material_0.roughness_0;

#line 1331
                        }

#line 1336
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

#line 1328
                    }

#line 1321
                }

#line 1349
                float _S1854 = _S1840 + _S1843.t_0;

#line 1354
                if(_S1842)
                {

#line 1354
                    _S1830 = !_S1831.inside_2;

#line 1354
                }
                else
                {

#line 1354
                    _S1830 = false;

#line 1354
                }

#line 1354
                if(_S1830)
                {
                    float fresnel_1 = FresnelSchlick_0((float3)surface_19.f0_5, 1.0f, saturate(dot(- _S1831.direction_28, surface_19.normal_40))).x;
                    if(TransmissionSolid_0(surface_19.material_0.transmission_0.y))
                    {

#line 1357
                        share_19 = fresnel_1;

#line 1357
                    }
                    else
                    {

#line 1357
                        share_19 = 2.0f * fresnel_1 / (1.0f + fresnel_1);

#line 1357
                    }

                    uint _S1855 = lobeIt_0 + 1U;
                    float3 _S1856 = surface_19.position_46 + surface_19.normal_40 * surface_19.eps_0;
                    float3 _S1857 = reflect(_S1831.direction_28, surface_19.normal_40);
                    float3 _S1858 = _S1831.throughput_0 * share_19;
                    mirrorCone_0 = _S1832;
                    mirrorCone_0.width_3 = mirrorCone_0.width_3 + _S1832.spread_13 * _S1854;

#line 1364
                    mirroring_0 = true;

#line 1364
                    light_45 = _S1856;

#line 1364
                    mirrorDirection_2 = _S1857;

#line 1364
                    mirrorWeight_2 = _S1858;

#line 1364
                    requestIt_0 = _S1855;

#line 1354
                }
                else
                {

#line 1354
                    mirroring_0 = false;

#line 1354
                    light_45 = mirrorOrigin_1;

#line 1354
                    mirrorDirection_2 = mirrorDirection_1;

#line 1354
                    mirrorWeight_2 = mirrorWeight_1;

#line 1354
                    requestIt_0 = lobeIt_0;

#line 1354
                }

#line 1366
                bool _S1859 = GlassPathStep_0(_S1831, surface_19, _S1833, true);

#line 1366
                if(!_S1859)
                {
                    valid_3 = true;

#line 1368
                    going_0 = false;

#line 1366
                }
                else
                {

#line 1366
                    going_0 = mirror_0;

#line 1366
                }

#line 1366
                fromGlass_1 = true;

#line 1366
                share_19 = _S1854;

#line 1316
            }
            else
            {

#line 1316
                going_0 = mirror_0;

#line 1316
                mirroring_0 = false;

#line 1316
                light_45 = mirrorOrigin_1;

#line 1316
                mirrorDirection_2 = mirrorDirection_1;

#line 1316
                fromGlass_1 = fromGlass_3;

#line 1316
                mirrorWeight_2 = mirrorWeight_1;

#line 1316
                requestIt_0 = lobeIt_0;

#line 1316
                share_19 = _S1840;

#line 1316
            }

#line 1316
            reached_1 = _S1824;

#line 1316
            fromGlass_3 = fromGlass_1;

#line 1316
            lobeIt_0 = requestIt_0;

#line 1316
            _S1840 = share_19;

#line 1269
            uint _S1851 = queryIt_1 + 1U;

#line 1269
            going_1 = going_0;

#line 1269
            mirroring_2 = mirroring_0;

#line 1269
            mirrorOrigin_1 = light_45;

#line 1269
            mirrorDirection_1 = mirrorDirection_2;

#line 1269
            mirror_1 = reached_0;

#line 1269
            hit_19 = _S1843;

#line 1269
            mirrorWeight_1 = mirrorWeight_2;

#line 1269
            queryIt_1 = _S1851;

#line 1269
        }

#line 1373
        requests_0[int(1)] = _S1838;
        if(reached_0)
        {
            if(mirror_0)
            {

#line 1376
                light_44 = mirrorOrigin_1;

#line 1376
            }
            else
            {

#line 1376
                light_44 = _S1831.origin_14;

#line 1376
            }
            if(mirror_0)
            {

#line 1377
                direction_41 = mirrorDirection_1;

#line 1377
            }
            else
            {

#line 1377
                direction_41 = _S1831.direction_28;

#line 1377
            }



            float3 seen_15;
            bool _S1860 = !mirror_0;

#line 1382
            if(_S1860)
            {

#line 1382
                _S1824 = _S1835;

#line 1382
            }
            else
            {

#line 1382
                _S1824 = false;

#line 1382
            }

#line 1382
            if(_S1824)
            {

#line 1382
                _S1825 = lobeCount_2 == 1U;

#line 1382
            }
            else
            {

#line 1382
                _S1825 = false;

#line 1382
            }

#line 1382
            if(_S1825)
            {

#line 1382
                _S1826 = BvhHitSomething_0(hit_18);

#line 1382
            }
            else
            {

#line 1382
                _S1826 = false;

#line 1382
            }

#line 1382
            if(_S1826)
            {

#line 1382
                _S1827 = !hit_18.capped_0;

#line 1382
            }
            else
            {

#line 1382
                _S1827 = false;

#line 1382
            }

#line 1382
            if(_S1827)
            {

#line 1382
                bool _S1861 = TracedScreenSeen_0(light_44 + direction_41 * hit_18.t_0, hit_18.normal_2, direction_41, (hit_18.flags_3) >> 8U, seen_15);

#line 1382
                _S1828 = _S1861;

#line 1382
            }
            else
            {

#line 1382
                _S1828 = false;

#line 1382
            }

#line 1382
            if(_S1828)
            {
                valid_3 = true;
                if(moving_11)
                {

#line 1385
                    fromGlass_1 = true;

#line 1385
                }
                else
                {

#line 1385
                    fromGlass_1 = hit_18.moves_0;

#line 1385
                }

#line 1385
                moving_11 = fromGlass_1;

#line 1385
                light_45 = light_46 + _S1831.throughput_0 * seen_15;

#line 1385
                lobeCount_0 = lobeCount_2;

#line 1382
            }
            else
            {

#line 1390
                if(_S1860)
                {

#line 1391
                    _S1832.width_3 = _S1832.width_3 + _S1832.spread_13 * _S1840;

#line 1390
                }

                float shadedT_0;
                bool shadedValid_0;
                bool shadedMoving_0;

#line 1394
                TracedCone_0 _S1862;

                if(mirror_0)
                {

#line 1396
                    _S1862 = mirrorCone_0;

#line 1396
                }
                else
                {

#line 1396
                    _S1862 = _S1832;

#line 1396
                }

#line 1396
                if(mirror_0)
                {

#line 1396
                    share_19 = 0.0f;

#line 1396
                }
                else
                {

#line 1396
                    share_19 = roughness_29;

#line 1396
                }

#line 1396
                if(mirror_0)
                {

#line 1396
                    fromGlass_1 = true;

#line 1396
                }
                else
                {

#line 1396
                    fromGlass_1 = fromGlass_3;

#line 1396
                }

#line 1395
                float3 radiance_16 = TracedShade_0(hit_18, light_44, direction_41, _S1862, share_19, fromGlass_1, shadedT_0, shadedValid_0, shadedMoving_0, requests_0[int(1)]);


                if(moving_11)
                {

#line 1398
                    _S1829 = true;

#line 1398
                }
                else
                {

#line 1398
                    _S1829 = shadedMoving_0;

#line 1398
                }

#line 1398
                moving_11 = _S1829;
                if(mirror_0)
                {


                    if(shadedValid_0)
                    {

#line 1403
                        light_45 = mirrorWeight_1 * radiance_16;

#line 1403
                    }
                    else
                    {

#line 1403
                        light_45 = _S1834;

#line 1403
                    }

#line 1403
                    float3 light_47 = light_46 + light_45;
                    if(requests_0[int(1)].wanted_0)
                    {

#line 1404
                        _S1830 = shadedValid_0;

#line 1404
                    }
                    else
                    {

#line 1404
                        _S1830 = false;

#line 1404
                    }

#line 1404
                    requests_0[int(1)].wanted_0 = _S1830;
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * mirrorWeight_1;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * mirrorWeight_1;
                    gTracedHitEmission_0 = _S1834;
                    gTracedHitEmitter_0 = false;

#line 1408
                    light_45 = light_47;

#line 1408
                    lobeCount_0 = lobeCount_2;

#line 1399
                }
                else
                {

#line 1412
                    valid_3 = shadedValid_0;
                    float3 light_48 = light_46 + _S1831.throughput_0 * radiance_16;
                    gTracedHitEmission_0 = gTracedHitEmission_0 * _S1831.throughput_0;

                    if(PathSamples_0())
                    {

#line 1416
                        _S1830 = requests_0[int(1)].wanted_0;

#line 1416
                    }
                    else
                    {

#line 1416
                        _S1830 = false;

#line 1416
                    }

#line 1416
                    if(_S1830)
                    {

#line 1416
                        going_0 = (Luminance_0(requests_0[int(1)].specular_2)) >= 0.10000000149011612f;

#line 1416
                    }
                    else
                    {

#line 1416
                        going_0 = false;

#line 1416
                    }

#line 1416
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

#line 1428
                        lobeCount_0 = lobeCount_2 + 1U;

#line 1416
                    }
                    else
                    {

#line 1416
                        lobeCount_0 = lobeCount_2;

#line 1416
                    }

#line 1431
                    requests_0[int(1)].diffuse_1 = requests_0[int(1)].diffuse_1 * _S1831.throughput_0;
                    requests_0[int(1)].specular_2 = requests_0[int(1)].specular_2 * _S1831.throughput_0;

#line 1432
                    light_45 = light_48;

#line 1399
                }

#line 1382
            }

#line 1374
        }
        else
        {

#line 1374
            light_45 = light_46;

#line 1374
            lobeCount_0 = lobeCount_2;

#line 1374
        }

#line 1374
        requestIt_0 = 0U;

#line 1374
        light_44 = light_45;

#line 1437
        [loop]
        for(;;)
        {

#line 1437
            if(requestIt_0 < 2U)
            {
            }
            else
            {

#line 1437
                break;
            }
            TracedIndirectRequest_0 request_1 = requests_0[requestIt_0];
            if(!requests_0[requestIt_0].wanted_0)
            {

#line 1441
                requestIt_0 = requestIt_0 + 1U;

#line 1437
                continue;
            }



            float3 indirect_4;
            float3 specularRadiance_1;
            TracedIndirect_0(request_1.position_44, request_1.normal_35, request_1.direction_26, request_1.roughness_20, request_1.nearNormal_0, request_1.nearBias_0, request_1.width_4, indirect_4, specularRadiance_1);

#line 1444
            light_44 = light_44 + (request_1.diffuse_1 * indirect_4 + request_1.specular_2 * specularRadiance_1);

#line 1437
            requestIt_0 = requestIt_0 + 1U;

#line 1437
        }

#line 1449
        requests_0[int(0)] = _S1838;


        if(!GlassReflectionsOn_0())
        {

#line 1452
            _S1824 = true;

#line 1452
        }
        else
        {

#line 1452
            _S1824 = !reached_0;

#line 1452
        }

#line 1452
        if(_S1824)
        {

#line 1452
            _S1825 = true;

#line 1452
        }
        else
        {

#line 1452
            _S1825 = !mirror_0;

#line 1452
        }

#line 1452
        if(_S1825)
        {

#line 1453
            break;
        }

#line 1259
        mirroring_1 = mirroring_0;

#line 1259
        mirrorOrigin_0 = mirrorOrigin_1;

#line 1259
        mirrorDirection_0 = mirrorDirection_1;

#line 1259
        fromGlass_2 = fromGlass_3;

#line 1259
        mirrorWeight_0 = mirrorWeight_1;

#line 1259
        lastDrawn_1 = lastDrawn_0;

#line 1259
        bounceIt_0 = lobeIt_0;

#line 1259
        bouncesLeft_0 = bouncesLeft_1;

#line 1259
        lobeCount_1 = lobeCount_0;

#line 1259
        _S1839 = _S1840;

#line 1259
        light_46 = light_44;

#line 1259
    }

#line 1259
    bounceIt_0 = 1U;

#line 1259
    light_45 = light_44;

#line 1458
    [loop]
    for(;;)
    {

#line 1458
        if(bounceIt_0 < lobeCount_0)
        {
        }
        else
        {

#line 1458
            break;
        }
        TracedLobe_0 at_41 = lobes_0[bounceIt_0];
        if(lobes_0[bounceIt_0].drawn_3)
        {

#line 1461
            going_1 = any((at_41.through_7) > 0.0f);

#line 1461
        }
        else
        {

#line 1461
            going_1 = false;

#line 1461
        }

#line 1461
        if(going_1)
        {

#line 1462
            float3 _S1863 = TracedLobeLights_0(at_41);

#line 1462
            light_45 = light_45 + _S1863;

#line 1461
        }

#line 1458
        bounceIt_0 = bounceIt_0 + 1U;

#line 1458
    }

#line 1464
    highlights_0 = _S1834;
    own_0 = _S1834;
    if(PathSamples_0())
    {

#line 1466
        going_1 = EmittersLight_0();

#line 1466
    }
    else
    {

#line 1466
        going_1 = false;

#line 1466
    }

#line 1466
    if(going_1)
    {


        if(gTracedHitEmitter_0)
        {

            if(lastDrawn_0 != 4294967295U)
            {

                float lobeDensity_0 = TracedGlossyDensity_0(lobes_0[lastDrawn_0].normal_34, lobes_0[lastDrawn_0].view_37, lobes_0[lastDrawn_0].alpha_1, lobes_0[lastDrawn_0].direction_25);

                float _S1864 = lobeDensity_0 + EmitterDensity_0(lobes_0[lastDrawn_0].position_43, lobes_0[lastDrawn_0].normal_34, gTracedHitPoint_0);

#line 1478
                if(_S1864 > 0.0f)
                {

#line 1478
                    _S1839 = lobeDensity_0 / _S1864;

#line 1478
                }
                else
                {

#line 1478
                    _S1839 = 1.0f;

#line 1478
                }

#line 1478
                share_19 = _S1839;

#line 1473
            }
            else
            {

#line 1473
                share_19 = 1.0f;

#line 1473
            }

#line 1480
            float3 light_49 = light_45 - gTracedHitEmission_0;
            highlights_0 = highlights_0 + gTracedHitEmission_0 * share_19;

#line 1481
            light_45 = light_49;

#line 1470
        }

#line 1470
        lobeIt_0 = 0U;

#line 1484
        [loop]
        for(;;)
        {

#line 1484
            if(lobeIt_0 < lobeCount_0)
            {
            }
            else
            {

#line 1484
                break;
            }
            TracedLobe_0 at_42 = lobes_0[lobeIt_0];
            if(!any((lobes_0[lobeIt_0].through_7) > 0.0f))
            {

#line 1488
                lobeIt_0 = lobeIt_0 + 1U;

#line 1484
                continue;
            }

#line 1484
            float _S1865 = at_42.push_0;

#line 1489
            float3 _S1866 = TracedGlossyEmitters_0(at_42.position_43, at_42.geometryNormal_10, at_42.normal_34, at_42.view_37, at_42.alpha_1, at_42.push_0, _S1865 * _S1865, take_2 * at_42.through_7, least_4, gFragmentPixel_0 ^ (uint2(40503U, 31161U) * lobeIt_0), at_42.drawn_3);

#line 1489
            float3 sampled_1 = at_42.through_7 * _S1866;


            if(lobeIt_0 == 0U)
            {

#line 1493
                own_0 = own_0 + sampled_1;

#line 1492
            }
            else
            {
                highlights_0 = highlights_0 + sampled_1;

#line 1492
            }

#line 1484
            lobeIt_0 = lobeIt_0 + 1U;

#line 1484
        }

#line 1466
    }

#line 1498
    return light_45;
}


#line 1326 "src/gfx/shaders/aerialperspective.slang"
void AerialPerspectiveBetween_0(float near_1, float far_8, out float3 light_50, out float3 transmittance_2)
{
    float3 _S1867 = (float3)0.0f;

#line 1328
    light_50 = _S1867;
    transmittance_2 = (float3)1.0f;
    uint frameIndex_21 = gPushConstants_0.frameIndex_0;

    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) == 0U)
    {

#line 1333
        return;
    }
    float2 local_8 = (float2(gFragmentPixel_0) + 0.5f - gSetView_gViewData_0[frameIndex_21][gShadingViewId_0].viewport_0.xy) / gSetView_gViewData_0[frameIndex_21][gShadingViewId_0].viewport_0.zw;
    float3 nearLight_0;
    float3 nearTransmittance_1;

#line 1337
    AerialPerspectiveAt_0(frameIndex_21, int(0), local_8, gShadingViewId_0, near_1, nearLight_0, nearTransmittance_1);
    float3 farLight_0;
    float3 farTransmittance_0;

#line 1339
    AerialPerspectiveAt_0(frameIndex_21, int(0), local_8, gShadingViewId_0, far_8, farLight_0, farTransmittance_0);


    float3 _S1868 = (float3)9.99999997475242708e-07f;

#line 1342
    transmittance_2 = farTransmittance_0 / max(nearTransmittance_1, _S1868);
    light_50 = max(farLight_0 - nearLight_0, _S1867) / max(nearTransmittance_1, _S1868);
    return;
}


#line 1761 "src/gfx/shaders/traced.slang"
void TracedFragmentRays_0(float3 position_92, float3 geometryNormal_19, float3  directions_0[int(5)], bool  traced_2[int(5)], bool volume_1, float3 attenuationColor_3, float attenuationDistance_2, out float4  light_51[int(5)])
{


    TracedCone_0 _S1869 = TracedPixelCone_0(position_92);
    float3 eye_1 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz;
    float _S1870 = distance(eye_1, position_92);

#line 1767
    float _S1871 = 9.9999997473787516e-05f * _S1870;

#line 1767
    uint rayIt_1 = 0U;

    [loop]
    for(;;)
    {

#line 1769
        if(rayIt_1 < 5U)
        {
        }
        else
        {

#line 1769
            break;
        }

#line 1769
        uint _S1872 = rayIt_1;

        light_51[_S1872] = (float4)0.0f;
        if(traced_2[rayIt_1])
        {
            bool refraction_0 = rayIt_1 >= 2U;
            GlassPath_0 path_3;

#line 1775
            float3 _S1873;
            if(refraction_0)
            {

#line 1776
                _S1873 = directions_0[rayIt_1];

#line 1776
            }
            else
            {

#line 1776
                _S1873 = TracedAboveGeometry_0(directions_0[rayIt_1], geometryNormal_19);

#line 1776
            }

#line 1776
            path_3.direction_28 = _S1873;

#line 1776
            float _S1874;

#line 1782
            if(refraction_0)
            {

#line 1782
                _S1874 = 1.0f;

#line 1782
            }
            else
            {

#line 1782
                _S1874 = 1.5f;

#line 1782
            }

#line 1782
            float _S1875 = max(_S1874 * _S1869.width_3, _S1871);

#line 1782
            bool _S1876;
            if(refraction_0)
            {

#line 1783
                _S1876 = volume_1;

#line 1783
            }
            else
            {

#line 1783
                _S1876 = false;

#line 1783
            }

#line 1783
            float push_3;

#line 1783
            if(_S1876)
            {

#line 1783
                push_3 = GlassRounding_0(position_92, eye_1);

#line 1783
            }
            else
            {

#line 1783
                push_3 = _S1875;

#line 1783
            }

#line 1783
            float3 _S1877;

            if(refraction_0)
            {

#line 1785
                _S1877 = path_3.direction_28;

#line 1785
            }
            else
            {

#line 1785
                _S1877 = geometryNormal_19;

#line 1785
            }

#line 1785
            path_3.origin_14 = position_92 + _S1877 * push_3;
            float3 _S1878 = (float3)1.0f;

#line 1786
            path_3.throughput_0 = _S1878;

#line 1786
            bool _S1879;
            if(refraction_0)
            {

#line 1787
                _S1879 = volume_1;

#line 1787
            }
            else
            {

#line 1787
                _S1879 = false;

#line 1787
            }

#line 1787
            path_3.inside_2 = _S1879;

#line 1787
            float3 _S1880;


            if(_S1879)
            {

#line 1790
                _S1880 = attenuationColor_3;

#line 1790
            }
            else
            {

#line 1790
                _S1880 = _S1878;

#line 1790
            }

#line 1790
            path_3.attenuationColor_2 = _S1880;

#line 1790
            float _S1881;
            if(path_3.inside_2)
            {

#line 1791
                _S1881 = attenuationDistance_2;

#line 1791
            }
            else
            {

#line 1791
                _S1881 = 0.0f;

#line 1791
            }

#line 1791
            path_3.attenuationDistance_1 = _S1881;
            float t_10;
            bool valid_4;
            bool moving_12;

            float3 highlights_1;
            float3 own_1;
            GlassPath_0 _S1882 = path_3;

#line 1798
            float _S1883;
            if(refraction_0)
            {

#line 1799
                _S1883 = push_3;

#line 1799
            }
            else
            {

#line 1799
                _S1883 = 0.0f;

#line 1799
            }

#line 1799
            uint _S1884;
            if(refraction_0)
            {

#line 1800
                _S1884 = GlassSurfaceCount_0();

#line 1800
            }
            else
            {

#line 1800
                _S1884 = 3U;

#line 1800
            }

#line 1800
            bool _S1885 = !refraction_0;

#line 1798
            float3 radiance_17 = TracedPath_0(_S1882, _S1869, _S1883, 0.0f, _S1884 + MetalBounceCount_0(_S1885), _S1885, TracedLobeNone_0(), _S1878, 0.0f, t_10, valid_4, moving_12, highlights_1, own_1);



            float3 radiance_18 = radiance_17 + highlights_1;

#line 1802
            bool _S1886;


            if(valid_4)
            {

#line 1805
                _S1886 = t_10 < 60000.0f;

#line 1805
            }
            else
            {

#line 1805
                _S1886 = false;

#line 1805
            }

#line 1805
            float3 radiance_19;

#line 1805
            if(_S1886)
            {
                float3 airLight_4;
                float3 airTransmittance_2;

                AerialPerspectiveBetween_0(_S1870, _S1870 + t_10, airLight_4, airTransmittance_2);

#line 1810
                radiance_19 = radiance_18 * airTransmittance_2 + airLight_4;

#line 1805
            }
            else
            {

#line 1805
                radiance_19 = radiance_18;

#line 1805
            }

#line 1805
            float _S1887;

#line 1813
            if(valid_4)
            {

#line 1813
                _S1887 = 1.0f;

#line 1813
            }
            else
            {

#line 1813
                _S1887 = 0.0f;

#line 1813
            }

#line 1813
            light_51[_S1872] = float4(radiance_19, _S1887);

#line 1772
        }

#line 1769
        rayIt_1 = rayIt_1 + 1U;

#line 1769
    }

#line 1816
    return;
}


#line 175 "src/gfx/shaders/transmission.slang"
static float4 gFragmentGlass_0 = float4(0.0f, 0.0f, 0.0f, 0.0f);



void GlassLight_0(float roughness_30, bool dispersion_0, inout float4  traced_3[int(5)])
{
    float share_20 = smoothstep(0.019999999552965164f, 0.059999998658895493f, roughness_30);
    float4 red_0 = traced_3[2U];

#line 182
    uint _S1888;
    if(dispersion_0)
    {

#line 183
        _S1888 = 1U;

#line 183
    }
    else
    {

#line 183
        _S1888 = 0U;

#line 183
    }

#line 183
    float4 green_0 = traced_3[2U + _S1888];
    if(dispersion_0)
    {

#line 184
        _S1888 = 2U;

#line 184
    }
    else
    {

#line 184
        _S1888 = 0U;

#line 184
    }

#line 184
    float4 blue_0 = traced_3[2U + _S1888];

#line 184
    bool _S1889;
    if(share_20 <= 0.0f)
    {

#line 185
        _S1889 = true;

#line 185
    }
    else
    {

#line 185
        _S1889 = (min(red_0.w, min(green_0.w, blue_0.w))) <= 0.0f;

#line 185
    }

#line 185
    if(_S1889)
    {

#line 186
        return;
    }

#line 187
    float3 light_52 = float3(red_0.x, green_0.y, blue_0.z);

#line 187
    StructuredBuffer<ViewData_0 > _S1890 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];

#line 187
    uint _S1891 = gShadingViewId_0;


    if(((gPushConstants_0.traced_0) & 32U) != 0U)
    {

#line 190
        _S1889 = (_S1890[_S1891].previousEyePosition_0.w) > 1.5f;

#line 190
    }
    else
    {

#line 190
        _S1889 = false;

#line 190
    }

#line 190
    float3 light_53;

#line 190
    float count_11;

#line 190
    if(_S1889)
    {
        float4 kept_22 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0), int(0)));
        float _S1892 = kept_22.w;

#line 193
        if(_S1892 >= 1.0f)
        {
            float count_12 = min(_S1892, 127.0f) + 1.0f;

#line 195
            light_53 = lerp(kept_22.xyz, light_52, (float3)(1.0f / count_12));

#line 195
            count_11 = count_12;

#line 193
        }
        else
        {

#line 193
            light_53 = light_52;

#line 193
            count_11 = 1.0f;

#line 193
        }

#line 190
    }
    else
    {

#line 190
        light_53 = light_52;

#line 190
        count_11 = 1.0f;

#line 190
    }

#line 199
    gFragmentGlass_0 = float4(light_53, count_11);

#line 206
    if(count_11 > 1.0f)
    {
        float3 _S1893 = light_53 * count_11 * 9.0f;
        float _S1894 = count_11 * 9.0f;

#line 209
        int y_5 = int(-2);

#line 209
        float3 sum_7 = _S1893;

#line 209
        float weights_13 = _S1894;
        for(;;)
        {

#line 210
            if(y_5 <= int(2))
            {
            }
            else
            {

#line 210
                break;
            }

#line 210
            int x_8 = int(-2);

#line 210
            float3 sum_8 = sum_7;

#line 210
            float weights_14 = weights_13;
            for(;;)
            {

#line 211
                if(x_8 <= int(2))
                {
                }
                else
                {

#line 211
                    break;
                }
                if(x_8 == int(0))
                {

#line 213
                    _S1889 = y_5 == int(0);

#line 213
                }
                else
                {

#line 213
                    _S1889 = false;

#line 213
                }

#line 213
                if(_S1889)
                {

#line 214
                    x_8 = x_8 + int(1);

#line 211
                    continue;
                }


                float4 beside_3 = gSetGlobalTextures_gTextures_0[109U].Load(int3(int2(gFragmentPixel_0) + int2(x_8, y_5), int(0)));
                float weight_16 = beside_3.w * float((int(3) - abs(x_8)) * (int(3) - abs(y_5)));

                float weights_15 = weights_14 + weight_16;

#line 218
                sum_8 = sum_8 + weight_16 * beside_3.xyz;

#line 218
                weights_14 = weights_15;

#line 211
                x_8 = x_8 + int(1);

#line 211
            }

#line 210
            y_5 = y_5 + int(1);

#line 210
            sum_7 = sum_8;

#line 210
            weights_13 = weights_14;

#line 210
        }

#line 210
        light_53 = sum_7 / weights_13;

#line 206
    }

#line 222
    float3 shown_4 = lerp(light_52, light_53, (float3)share_20);
    if(dispersion_0)
    {
        traced_3[2U][int(0)] = shown_4.x;
        traced_3[3U][int(1)] = shown_4.y;
        traced_3[4U][int(2)] = shown_4.z;

#line 223
    }
    else
    {

#line 230
        traced_3[2U].xyz = shown_4;

#line 223
    }

#line 231
    return;
}


#line 267
float3 TransmittedLight_0(float3 normal_80, float3 view_52, float3 position_93, float roughness_31, float ior_7, float thickness_6, float3 attenuationColor_4, float attenuationDistance_3, uint viewId_7, float4 traced_4)
{


    float3 ray_7 = TransmittedRay_0(normal_80, view_52, ior_7);

#line 271
    StructuredBuffer<ViewData_0 > _S1895 = gSetView_gViewData_0[gPushConstants_0.frameIndex_0];



    float2 local_9;

#line 275
    float _S1896 = TransmittedInView_0(position_93 + ray_7 * thickness_6, gPushConstants_0.frameIndex_0, viewId_7, local_9);


    uint width_9;
    uint height_5;
    uint levels_1;
    gSetGlobalTextures_gTextures_0[13U].GetDimensions(0U, width_9, height_5, levels_1);


    float4 behind_4 = gSetGlobalTextures_gTextures_0[13U].SampleLevel(gSetGlobalSamplers_gSamplers_0[3U], (_S1895[viewId_7].viewport_0.xy + saturate(local_9) * _S1895[viewId_7].viewport_0.zw) / float2(float(width_9), float(height_5)), log2(float(width_9)) * roughness_31 * saturate(ior_7 * 2.0f - 2.0f));

#line 290
    uint _S1897 = gPushConstants_0.frameIndex_0;
    float3 seen_16 = TransmissionDecompress_0(behind_4.xyz, _S1895[viewId_7].exposure_1);

#line 291
    bool _S1898;
    if((gSetModelInstances_gAerialPerspectiveData_0[gPushConstants_0.frameIndex_0][int(0)].enabled_2) != 0U)
    {

#line 292
        _S1898 = (behind_4.w) > 0.0f;

#line 292
    }
    else
    {

#line 292
        _S1898 = false;

#line 292
    }

#line 292
    float3 seen_17;

#line 292
    if(_S1898)
    {
        float3 toHereLight_0;
        float3 toHereTransmittance_0;

#line 295
        AerialPerspectiveAt_0(_S1897, int(0), saturate(local_9), viewId_7, distance(_S1895[viewId_7].eyePosition_0.xyz, position_93), toHereLight_0, toHereTransmittance_0);

#line 295
        seen_17 = max(seen_16 - behind_4.w * toHereLight_0, (float3)0.0f) / max(toHereTransmittance_0, (float3)9.99999997475242708e-07f);

#line 292
    }
    else
    {

#line 292
        seen_17 = seen_16;

#line 292
    }

#line 292
    float3 _S1899 = EnvironmentRadiance_1(int(0), ray_7, roughness_31);

#line 301
    float3 fogLight_5;
    float3 fogTransmittance_4;

#line 302
    FogToSkyFrom_0(_S1897, int(0), ray_7, position_93, roughness_31, fogLight_5, fogTransmittance_4);

    float3 _S1900 = _S1899 * fogTransmittance_4 + fogLight_5;



    float3 water_4;

#line 308
    bool _S1901 = EnvironmentUnderWater_0(int(0), position_93, ray_7, water_4);

#line 308
    float3 environment_0;
    if(_S1901)
    {

#line 309
        environment_0 = water_4;

#line 309
    }
    else
    {

#line 309
        environment_0 = _S1900;

#line 309
    }


    float3 seen_18 = seen_17 + (1.0f - behind_4.w) * environment_0;

#line 312
    float3 absorbed_0;


    if(attenuationDistance_3 > 0.0f)
    {

#line 315
        absorbed_0 = pow(max(attenuationColor_4, (float3)9.99999997475242708e-07f), (float3)(thickness_6 / attenuationDistance_3));

#line 315
    }
    else
    {

#line 315
        absorbed_0 = (float3)1.0f;

#line 315
    }
    float3 _S1902 = (float3)_S1896;

#line 316
    float3 _S1903 = lerp(environment_0, seen_18, _S1902) * absorbed_0;

#line 316
    float3 light_54;
    if((traced_4.w) > 0.0f)
    {

#line 318
        float3 _S1904 = traced_4.xyz;

#line 318
        light_54 = lerp(lerp(_S1904, seen_18 * absorbed_0, _S1902), _S1904, (float3)TransmittedTracedShare_0(roughness_31, ior_7));

#line 317
    }
    else
    {

#line 317
        light_54 = _S1903;

#line 317
    }

    return light_54;
}


#line 55 "src/gfx/shaders/debug.slang"
uint DebugViewGi_0(uint debugView_3)
{

#line 55
    bool _S1905;

    if(debugView_3 >= 16U)
    {

#line 57
        _S1905 = debugView_3 < 31U;

#line 57
    }
    else
    {

#line 57
        _S1905 = false;

#line 57
    }

#line 57
    uint _S1906;

#line 57
    if(_S1905)
    {

#line 57
        _S1906 = debugView_3 - 16U + 1U;

#line 57
    }
    else
    {

#line 57
        _S1906 = 0U;

#line 57
    }

#line 57
    return _S1906;
}


#line 3266 "src/gfx/shaders/gi.slang"
uint GiDebug_0()
{
    return DebugViewGi_0(DebugView_0());
}


#line 354
GiVoxel_0 GiVoxelAt_0(GiData_0 gi_29, uint3 voxel_23)
{
    return gSetModelInstances_gGiVoxels_0[gi_29.voxelFirst_0 + GiVoxelIndex_0(voxel_23, GiLevelSize_0(gi_29, 0U))];
}


#line 3309
float3 GiReferenceOrigin_0(GiData_0 gi_30, float3 position_94, float3 normal_81, float3 view_53)
{
    float _S1907 = gi_30.volumeOrigin_0.w;

#line 3311
    float3 _S1908 = position_94 + normal_81 * (2.0f * _S1907);

#line 3311
    uint stepIt_2 = 0U;

#line 3311
    float3 origin_23 = _S1908;
    for(;;)
    {

#line 3312
        if(stepIt_2 < 3U)
        {
        }
        else
        {

#line 3312
            break;
        }
        int3 _S1909 = int3(floor(GiVoxelCoordinate_0(gi_30, origin_23, 0U)));
        if(!GiInside_0(_S1909, GiLevelSize_0(gi_30, 0U)))
        {

#line 3316
            break;
        }

#line 3317
        GiVoxel_0 voxel_24 = GiVoxelAt_0(gi_30, uint3(_S1909));
        if(((voxel_24.albedo_0) >> int(24)) == 0U)
        {

#line 3319
            break;
        }

#line 3320
        float3 out_0 = GiVoxelNormal_0(voxel_24.normal_0);
        float3 center_1 = gi_30.volumeOrigin_0.xyz + (float3(_S1909) + 0.5f) * _S1907;

#line 3321
        float3 _S1910;
        if(any(view_53 != 0.0f))
        {

#line 3322
            _S1910 = view_53;

#line 3322
        }
        else
        {

#line 3322
            _S1910 = position_94 - center_1;

#line 3322
        }

#line 3322
        float3 out_1;

#line 3322
        if((dot(out_0, _S1910)) < 0.0f)
        {

#line 3322
            out_1 = - out_0;

#line 3322
        }
        else
        {

#line 3322
            out_1 = out_0;

#line 3322
        }

        float3 origin_24 = origin_23 + out_1 * (1.5f * _S1907);

#line 3312
        stepIt_2 = stepIt_2 + 1U;

#line 3312
        origin_23 = origin_24;

#line 3312
    }

#line 3326
    return origin_23;
}


#line 405
float4 GiMarch_0(GiData_0 gi_31, float3 origin_25, float3 direction_42, float end_3, bool skipEmptyBlocks_0, float emissionReach_2)
{

#line 405
    bool left_7;

#line 405
    float _S1911;

    if(EmittersLight_0())
    {

#line 407
        _S1911 = 1.00000001504746622e+30f;

#line 407
    }
    else
    {

#line 407
        _S1911 = emissionReach_2;

#line 407
    }

#line 407
    uint clipIt_14 = gi_31.clip_0;

#line 407
    float travelled_2 = 0.0f;



    for(;;)
    {

#line 411
        if(clipIt_14 < (gi_31.clipCount_0))
        {
        }
        else
        {

#line 411
            break;
        }
        GiClipView_0 clip_39 = GiClipViewAt_0(clipIt_14);
        uint3 size_18 = clip_39.volumeSize_1.xyz;
        uint3 _S1912 = GiLevelVoxels_0(size_18, 2U);
        float3 _S1913 = origin_25 + direction_42 * travelled_2;

#line 416
        float _S1914 = clip_39.volumeOrigin_1.w;

#line 416
        float3 start_3 = (_S1913 - clip_39.volumeOrigin_1.xyz) / _S1914 + direction_42 * 0.0010000000474974513f;
        int3 _S1915 = int3(floor(start_3));

#line 417
        int3 voxel_25 = _S1915;
        vector<bool,3> _S1916 = direction_42 >= 0.0f;

#line 418
        int3 _S1917 = (int3)int(-1);

#line 418
        int3 _S1918 = select(_S1916, (int3)int(1), _S1917);
        float3 inverse_3 = 1.0f / max(abs(direction_42), (float3)9.99999993922529029e-09f);
        float3 next_5 = select(_S1916, float3(_S1915 + int(1)) - start_3, start_3 - float3(_S1915)) * inverse_3;

        float _S1919 = (end_3 - travelled_2) / _S1914;
        float _S1920 = GiFadeBoxExit_0(clip_39.fadeCenter_1, clip_39.fadeExtent_1, _S1913, direction_42) / _S1914;

#line 429
        float3 _S1921 = (float3)0.0f;

#line 429
        float t_11 = 0.0f;

#line 429
        int3 block_1 = _S1917;

#line 429
        float passedT_1 = -1.0e+09f;

#line 429
        float3 passedRadiance_0 = _S1921;

#line 429
        uint steps_0 = 0U;
        for(;;)
        {

#line 430
            if(t_11 < _S1919)
            {
            }
            else
            {

#line 430
                left_7 = false;

#line 430
                break;
            }


            if(skipEmptyBlocks_0)
            {

#line 434
                uint steps_1 = steps_0 + 1U;

#line 434
                left_7 = steps_1 > 4096U;

#line 434
                steps_0 = steps_1;

#line 434
            }
            else
            {

#line 434
                left_7 = false;

#line 434
            }

#line 434
            if(left_7)
            {
                uint _S1922;
                InterlockedAdd(gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][1U], 1U, _S1922);

#line 436
                uint axisIt_1 = 0U;
                for(;;)
                {

#line 437
                    if(axisIt_1 < 3U)
                    {
                    }
                    else
                    {

#line 437
                        break;
                    }
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][2U + axisIt_1] = asuint(origin_25[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][5U + axisIt_1] = asuint(direction_42[axisIt_1]);
                    gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][12U + axisIt_1] = asuint(float(voxel_25[axisIt_1]));

#line 437
                    axisIt_1 = axisIt_1 + 1U;

#line 437
                }

#line 443
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][8U] = asuint(float(clipIt_14));
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][9U] = asuint(t_11);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][10U] = asuint(_S1919);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][11U] = asuint(_S1920);
                gSetModelInstances_gGiStatistics_0[gPushConstants_0.frameIndex_0][15U] = asuint(travelled_2);
                return float4(0.0f, 0.0f, 0.0f, 0.0f);
            }

#line 448
            bool _S1923;

            if(!GiInside_0(voxel_25, size_18))
            {

#line 450
                _S1923 = true;

#line 450
            }
            else
            {

#line 450
                _S1923 = t_11 > _S1920;

#line 450
            }

#line 450
            if(_S1923)
            {

#line 450
                left_7 = true;


                break;
            }



            int3 at_43 = voxel_25 >> 2U;

#line 458
            bool _S1924;

            if(skipEmptyBlocks_0)
            {

#line 460
                _S1924 = any(at_43 != block_1);

#line 460
            }
            else
            {

#line 460
                _S1924 = false;

#line 460
            }

#line 460
            float t_12;

#line 460
            float passedT_2;

#line 460
            float t_13;

#line 460
            bool skipped_0;

#line 460
            if(_S1924)
            {


                if((gSetModelInstances_gGiFlags_0[clip_39.flagFirst_1 + GiVoxelIndex_0(uint3(at_43), _S1912) * 3U] >> 8U) != (clip_39.frameStamp_1))
                {
                    float3 _S1925 = float3(select(_S1916, (at_43 + int(1)) << 2U, at_43 << 2U));
                    if((direction_42.x) >= 0.0f)
                    {

#line 467
                        t_12 = 1.0f;

#line 467
                    }
                    else
                    {

#line 467
                        t_12 = -1.0f;

#line 467
                    }

#line 467
                    if((direction_42.y) >= 0.0f)
                    {

#line 467
                        passedT_2 = 1.0f;

#line 467
                    }
                    else
                    {

#line 467
                        passedT_2 = -1.0f;

#line 467
                    }

#line 467
                    if((direction_42.z) >= 0.0f)
                    {

#line 467
                        t_13 = 1.0f;

#line 467
                    }
                    else
                    {

#line 467
                        t_13 = -1.0f;

#line 467
                    }
                    float3 exits_0 = (_S1925 - start_3) * inverse_3 * float3(t_12, passedT_2, t_13);
                    float t_14 = max(min(exits_0.x, min(exits_0.y, exits_0.z)), t_11) + 0.0010000000474974513f;
                    float3 position_95 = start_3 + direction_42 * t_14;
                    int3 _S1926 = int3(floor(position_95));

#line 471
                    voxel_25 = _S1926;
                    next_5 = select(_S1916, float3(_S1926 + int(1)) - position_95, position_95 - float3(_S1926)) * inverse_3 + t_14;

#line 472
                    skipped_0 = true;

#line 472
                    t_12 = t_14;

#line 464
                }
                else
                {

#line 464
                    skipped_0 = false;

#line 464
                    t_12 = t_11;

#line 464
                }

#line 464
                block_1 = at_43;

#line 460
            }
            else
            {

#line 460
                skipped_0 = false;

#line 460
                t_12 = t_11;

#line 460
            }

#line 476
            if(!skipped_0)
            {

                uint _S1927 = clip_39.voxelFirst_1 + GiVoxelIndex_0(uint3(voxel_25), size_18);

#line 479
                float4 found_10 = GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[_S1927]);

#line 479
                float3 passedRadiance_1;
                if((found_10.w) > 0.0f)
                {

#line 480
                    float3 _S1928;



                    if((GiVoxelFaces_0(gSetModelInstances_gGiVoxels_0[_S1927])) == 2U)
                    {

#line 484
                        _S1928 = found_10.xyz;

#line 484
                    }
                    else
                    {


                        if((t_12 - passedT_1) < 2.0f)
                        {

#line 490
                            return float4(passedRadiance_0, 0.0f);
                        }
                        else
                        {

#line 493
                            float3 radiance_20 = found_10.xyz;
                            float hit_20 = travelled_2 + t_12 * _S1914;
                            if(hit_20 < _S1911)
                            {

#line 495
                                passedRadiance_1 = max(radiance_20 - float3(GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1927].emissionRG_0), GiUnpackHalf2_0(gSetModelInstances_gGiVoxels_0[_S1927].emissionB_0).x) * (1.0f - hit_20 * hit_20 / (_S1911 * _S1911)), _S1921);

#line 495
                            }
                            else
                            {

#line 495
                                passedRadiance_1 = radiance_20;

#line 495
                            }

#line 501
                            return float4(passedRadiance_1, 0.0f);
                        }

#line 501
                    }

#line 501
                    passedT_2 = t_12;

#line 501
                    passedRadiance_1 = _S1928;

#line 480
                }
                else
                {

#line 480
                    passedT_2 = passedT_1;

#line 480
                    passedRadiance_1 = passedRadiance_0;

#line 480
                }

#line 480
                bool _S1929;

#line 504
                if((next_5.x) < (next_5.y))
                {

#line 504
                    _S1929 = (next_5.x) < (next_5.z);

#line 504
                }
                else
                {

#line 504
                    _S1929 = false;

#line 504
                }

#line 504
                if(_S1929)
                {
                    float _S1930 = next_5.x;
                    next_5[int(0)] = next_5[int(0)] + inverse_3.x;
                    voxel_25[int(0)] = voxel_25[int(0)] + _S1918.x;

#line 508
                    t_13 = _S1930;

#line 504
                }
                else
                {



                    if((next_5.y) < (next_5.z))
                    {
                        float _S1931 = next_5.y;
                        next_5[int(1)] = next_5[int(1)] + inverse_3.y;
                        voxel_25[int(1)] = voxel_25[int(1)] + _S1918.y;

#line 514
                        t_13 = _S1931;

#line 510
                    }
                    else
                    {

#line 518
                        float _S1932 = next_5.z;
                        next_5[int(2)] = next_5[int(2)] + inverse_3.z;
                        voxel_25[int(2)] = voxel_25[int(2)] + _S1918.z;

#line 520
                        t_13 = _S1932;

#line 510
                    }

#line 504
                }

#line 504
                passedT_1 = passedT_2;

#line 504
                passedRadiance_0 = passedRadiance_1;

#line 476
            }
            else
            {

#line 476
                t_13 = t_12;

#line 476
            }

#line 476
            t_11 = t_13;

#line 430
        }

#line 524
        if(!left_7)
        {

#line 525
            break;
        }

#line 526
        float travelled_3 = travelled_2 + t_11 * _S1914;

#line 411
        clipIt_14 = clipIt_14 + 1U;

#line 411
        travelled_2 = travelled_3;

#line 411
    }

#line 528
    return float4(0.0f, 0.0f, 0.0f, 1.0f);
}


#line 3335
float3 GiPixelReference_0(float3 position_96, float3 normal_82, float3 view_54)
{

#line 3335
    uint clipCount_4 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;


    GiData_0 last_10 = GiClip_0(gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0 - 1U);
    float _S1933 = length(float3(last_10.volumeSize_0.xyz)) * last_10.volumeOrigin_0.w;

#line 3339
    float3 sum_9;
    if((abs(normal_82.y)) < 0.89999997615814209f)
    {

#line 3340
        sum_9 = cross(normal_82, float3(0.0f, 1.0f, 0.0f));

#line 3340
    }
    else
    {

#line 3340
        sum_9 = cross(normal_82, float3(1.0f, 0.0f, 0.0f));

#line 3340
    }

#line 3340
    float3 tangent_6 = normalize(sum_9);
    float3 _S1934 = cross(normal_82, tangent_6);

#line 3341
    uint kRays_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].referenceRayCount_0;

#line 3346
    uint hash_10 = ((asuint(position_96.x * 7919.0f) * 73856093U) ^ (asuint(position_96.y * 7919.0f) * 19349663U)) ^ (asuint(position_96.z * 7919.0f) * 83492791U);
    uint hash_11 = (hash_10 ^ (hash_10 >> int(16))) * 73244475U;
    float _S1935 = float(hash_11 & 65535U) / 6.5536e+04f * 6.2831854820251465f;
    float _S1936 = float(hash_11 >> int(16)) / 6.5536e+04f;
    float3 _S1937 = (float3)0.0f;

#line 3350
    uint rayFirst_1 = 0U;

#line 3350
    uint clipIt_15 = 0U;

#line 3350
    float remaining_9 = 1.0f;

#line 3350
    sum_9 = _S1937;


    for(;;)
    {

#line 3353
        bool _S1938;

#line 3353
        if(clipIt_15 < clipCount_4)
        {

#line 3353
            _S1938 = rayFirst_1 < kRays_0;

#line 3353
        }
        else
        {

#line 3353
            _S1938 = false;

#line 3353
        }

#line 3353
        if(_S1938)
        {
        }
        else
        {

#line 3353
            break;
        }
        uint _S1939 = clipIt_15 + 1U;

#line 3355
        bool _S1940 = _S1939 == clipCount_4;

#line 3355
        float weight_17;

#line 3355
        if(_S1940)
        {

#line 3355
            weight_17 = 1.0f;

#line 3355
        }
        else
        {

#line 3355
            weight_17 = GiClipWeight_0(GiClipViewAt_0(clipIt_15), position_96);

#line 3355
        }
        if(weight_17 <= 0.0f)
        {

#line 3357
            clipIt_15 = _S1939;

#line 3353
            continue;
        }

#line 3353
        uint rayEnd_0;

#line 3358
        if(_S1940)
        {

#line 3358
            rayEnd_0 = kRays_0;

#line 3358
        }
        else
        {

#line 3358
            rayEnd_0 = min(rayFirst_1 + uint(round(remaining_9 * weight_17 * float(kRays_0))), kRays_0);

#line 3358
        }
        float remaining_10 = remaining_9 * (1.0f - weight_17);
        if(rayEnd_0 <= rayFirst_1)
        {

#line 3360
            remaining_9 = remaining_10;
            clipIt_15 = _S1939;

#line 3353
            continue;
        }

#line 3362
        GiData_0 gi_32 = GiClip_0(clipIt_15);
        float3 _S1941 = GiReferenceOrigin_0(gi_32, position_96, normal_82, view_54);

#line 3363
        uint rayIt_2 = rayFirst_1;

#line 3363
        float3 sum_10 = sum_9;
        for(;;)
        {

#line 3364
            if(rayIt_2 < rayEnd_0)
            {
            }
            else
            {

#line 3364
                break;
            }

            float _S1942 = float(rayIt_2);

#line 3367
            float u_11 = frac((_S1942 + _S1936) / float(kRays_0));
            float r_14 = sqrt(u_11);
            float phi_1 = _S1942 * 2.3999631404876709f + _S1935;
            float3 direction_43 = normalize(tangent_6 * (r_14 * cos(phi_1)) + _S1934 * (r_14 * sin(phi_1)) + normal_82 * sqrt(max(1.0f - u_11, 0.0f)));
            GiRayHit_0 hit_21;
            bool _S1943 = GiTraceBvh_0(gi_32, _S1941, direction_43, _S1933, 0.0f, hit_21, false, -1.0f);

#line 3372
            float4 traced_5;

#line 3372
            if(_S1943)
            {

#line 3372
                traced_5 = hit_21.radiance_9;

#line 3372
            }
            else
            {

#line 3372
                float4 _S1944 = GiMarch_0(gi_32, _S1941, direction_43, _S1933, false, 0.0f);

#line 3372
                traced_5 = _S1944;

#line 3372
            }
            float3 sum_11 = sum_10 + (traced_5.xyz + traced_5.w * EnvironmentRadianceSeenAt_0(int(0), direction_43, _S1941));

#line 3364
            rayIt_2 = rayIt_2 + 1U;

#line 3364
            sum_10 = sum_11;

#line 3364
        }

#line 3364
        rayFirst_1 = rayEnd_0;

#line 3364
        remaining_9 = remaining_10;

#line 3364
        sum_9 = sum_10;

#line 3353
        clipIt_15 = _S1939;

#line 3353
    }

#line 3377
    return sum_9 / float(kRays_0);
}


#line 91 "src/gfx/shaders/debug.slang"
float3 DebugClipColor_0(uint level_22)
{
    switch(level_22)
    {
    case 0U:
        {

#line 95
            return float3(1.0f, 0.10000000149011612f, 0.10000000149011612f);
        }
    case 1U:
        {

#line 96
            return float3(0.10000000149011612f, 1.0f, 0.10000000149011612f);
        }
    case 2U:
        {

#line 97
            return float3(0.10000000149011612f, 0.20000000298023224f, 1.0f);
        }
    default:
        {

#line 98
            return float3(1.0f, 1.0f, 0.10000000149011612f);
        }
    }

#line 98
}


#line 6438 "src/gfx/shaders/gi.slang"
GiSample_0 GiSampleAt_1(float3 position_97, float3 normal_83, GiSeen_0 seen_19)
{
    return GiSampleAt_0(position_97, normal_83, normal_83 * 1.5f, seen_19);
}


#line 6692
float3 GiClipDebug_0(float3 position_98, float3 normal_84, bool grid_0)
{
    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].enabled_1) == 0U)
    {

#line 6695
        return (float3)-1.0f;
    }

#line 6695
    uint clipCount_5 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

    float3 _S1945 = (float3)0.0f;

#line 6697
    uint finest_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 6697
    uint clipIt_16 = 0U;

#line 6697
    float remaining_11 = 1.0f;

#line 6697
    float3 color_18 = _S1945;


    for(;;)
    {

#line 6700
        bool _S1946;

#line 6700
        if(clipIt_16 < clipCount_5)
        {

#line 6700
            _S1946 = remaining_11 > 0.0f;

#line 6700
        }
        else
        {

#line 6700
            _S1946 = false;

#line 6700
        }

#line 6700
        if(_S1946)
        {
        }
        else
        {

#line 6700
            break;
        }
        GiClipView_0 clip_40 = GiClipViewAt_0(clipIt_16);
        float weight_18 = GiClipWeight_0(clip_40, position_98);
        if(weight_18 <= 0.0f)
        {

#line 6705
            clipIt_16 = clipIt_16 + 1U;

#line 6700
            continue;
        }

#line 6700
        uint finest_2;

#line 6706
        if(finest_1 == clipCount_5)
        {

#line 6706
            finest_2 = clipIt_16;

#line 6706
        }
        else
        {

#line 6706
            finest_2 = finest_1;

#line 6706
        }

        float3 color_19 = color_18 + remaining_11 * weight_18 * DebugClipColor_0(clip_40.level_1);
        float remaining_12 = remaining_11 * (1.0f - weight_18);

#line 6709
        finest_1 = finest_2;

#line 6709
        remaining_11 = remaining_12;

#line 6709
        color_18 = color_19;

#line 6700
        clipIt_16 = clipIt_16 + 1U;

#line 6700
    }

#line 6711
    if(!grid_0)
    {

#line 6712
        if(finest_1 == clipCount_5)
        {

#line 6712
            color_18 = (float3)0.019999999552965164f;

#line 6712
        }

#line 6712
        return color_18;
    }
    GiSample_0 sample_15 = GiSampleAt_1(position_98, normal_84, GiSeenNone_0());

#line 6714
    float3 irradiance_4;
    if(sample_15.valid_1)
    {

#line 6715
        irradiance_4 = GiEvaluate_0(sample_15, normal_84);

#line 6715
    }
    else
    {

#line 6715
        irradiance_4 = (float3)-1.0f;

#line 6715
    }
    if(finest_1 == clipCount_5)
    {

#line 6717
        return irradiance_4;
    }

#line 6718
    GiClipView_0 clip_41 = GiClipViewAt_0(finest_1);
    float3 coordinate_12 = (position_98 - clip_41.volumeOrigin_1.xyz) / clip_41.volumeOrigin_1.w;
    float3 across_12 = step(abs(normal_84), (float3)0.89999997615814209f);



    bool onVoxel_0 = any(select((abs(frac(coordinate_12 + 0.5f) - 0.5f)) < 0.029999999329447746f, across_12, _S1945) > 0.0f);
    float3 _S1947 = max(irradiance_4, _S1945);
    if(any(select((abs(frac(coordinate_12 / clip_41.probeSpacing_0) - 0.5f) * clip_41.probeSpacing_0) < 0.079999998211860657f, across_12, _S1945) > 0.0f))
    {

#line 6727
        return (float3)1.0f;
    }

#line 6728
    if(onVoxel_0)
    {

#line 6729
        return lerp(_S1947, DebugClipColor_0(GiClipViewAt_0(finest_1).level_1), (float3)0.60000002384185791f);
    }

#line 6730
    return irradiance_4;
}


#line 2553
int3 GiProbeBase_0(GiData_0 gi_33, float3 position_99, out float3 fraction_0)
{
    float3 coordinate_13 = (position_99 - gi_33.probeOrigin_0.xyz) / gi_33.probeOrigin_0.w - 0.5f;
    int3 _S1948 = int3(floor(coordinate_13));
    fraction_0 = coordinate_13 - float3(_S1948);
    return _S1948;
}


#line 2542
uint GiProbeIndex_0(uint3 probe_0, uint4 probeSize_1)
{
    return (probe_0.z * probeSize_1.y + probe_0.y) * probeSize_1.x + probe_0.x;
}


#line 6918
float3 GiProbesDebug_0(float3 position_100, float3 normal_85)
{

#line 6918
    uint _S1949 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 6918
    uint clipIt_17 = 0U;


    for(;;)
    {

#line 6921
        if(clipIt_17 < _S1949)
        {
        }
        else
        {

#line 6921
            break;
        }
        GiData_0 gi_34 = GiClip_0(clipIt_17);
        float3 coordinate_14 = GiVoxelCoordinate_0(gi_34, position_100, 0U);

#line 6924
        bool _S1950;
        if(any(coordinate_14 < 0.0f))
        {

#line 6925
            _S1950 = true;

#line 6925
        }
        else
        {

#line 6925
            _S1950 = any(coordinate_14 >= float3(GiLevelSize_0(gi_34, 0U)));

#line 6925
        }

#line 6925
        if(_S1950)
        {

#line 6926
            clipIt_17 = clipIt_17 + 1U;

#line 6921
            continue;
        }

#line 6927
        float3 fraction_1;
        int3 _S1951 = GiProbeBase_0(gi_34, position_100, fraction_1);
        float3 _S1952 = normal_85 * normal_85;
        float3 _S1953 = (float3)0.0f;

#line 6930
        uint cornerIt_10 = 0U;

#line 6930
        float3 result_21 = _S1953;
        for(;;)
        {

#line 6931
            if(cornerIt_10 < 8U)
            {
            }
            else
            {

#line 6931
                break;
            }
            int3 offset_11 = int3(int(cornerIt_10 & 1U), int((cornerIt_10 >> int(1)) & 1U), int(cornerIt_10 >> int(2)));

            float3 weights_16 = select(offset_11 != int(0), fraction_1, 1.0f - fraction_1);
            uint first_16 = (gi_34.probeFirst_0 + GiProbeIndex_0(uint3(clamp(_S1951 + offset_11, (int3)int(0), int3(gi_34.probeSize_0.xyz) - int(1))), gi_34.probeSize_0)) * 6U;
            float _S1954 = _S1952.x;

#line 6937
            float3 _S1955;

#line 6937
            if((normal_85.x) >= 0.0f)
            {

#line 6937
                _S1955 = gSetModelInstances_gGiIrradiance_0[first_16].xyz;

#line 6937
            }
            else
            {

#line 6937
                _S1955 = gSetModelInstances_gGiIrradiance_0[first_16 + 1U].xyz;

#line 6937
            }

#line 6937
            float3 _S1956 = _S1954 * _S1955;
            float _S1957 = _S1952.y;

#line 6938
            float3 _S1958;

#line 6938
            if((normal_85.y) >= 0.0f)
            {

#line 6938
                _S1958 = gSetModelInstances_gGiIrradiance_0[first_16 + 2U].xyz;

#line 6938
            }
            else
            {

#line 6938
                _S1958 = gSetModelInstances_gGiIrradiance_0[first_16 + 3U].xyz;

#line 6938
            }

#line 6937
            float3 _S1959 = _S1956 + _S1957 * _S1958;

            float _S1960 = _S1952.z;

#line 6939
            float3 _S1961;

#line 6939
            if((normal_85.z) >= 0.0f)
            {

#line 6939
                _S1961 = gSetModelInstances_gGiIrradiance_0[first_16 + 4U].xyz;

#line 6939
            }
            else
            {

#line 6939
                _S1961 = gSetModelInstances_gGiIrradiance_0[first_16 + 5U].xyz;

#line 6939
            }
            float3 result_22 = result_21 + weights_16.x * weights_16.y * weights_16.z * max(_S1959 + _S1960 * _S1961, _S1953);

#line 6931
            cornerIt_10 = cornerIt_10 + 1U;

#line 6931
            result_21 = result_22;

#line 6931
        }

#line 6942
        return result_21;
    }
    return (float3)-1.0f;
}


#line 2468
float3 GiProbeLatticePosition_0(GiData_0 gi_35, uint3 probe_1)
{
    return gi_35.probeOrigin_0.xyz + (float3(probe_1) + 0.5f) * gi_35.probeOrigin_0.w;
}


#line 2498
float3 GiProbeOffset_0(uint offsetIndex_0)
{
    if(offsetIndex_0 == 4294967295U)
    {

#line 2501
        return (float3)0.0f;
    }

#line 2502
    uint first_17 = offsetIndex_0 * 6U;
    return float3(gSetModelInstances_gGiIrradiance_0[first_17 + 2U].w, gSetModelInstances_gGiIrradiance_0[first_17 + 3U].w, gSetModelInstances_gGiIrradiance_0[first_17 + 4U].w);
}


float3 GiProbePosition_0(GiData_0 gi_36, uint3 probe_2, uint offsetIndex_1)
{
    return GiProbeLatticePosition_0(gi_36, probe_2) + GiProbeOffset_0(offsetIndex_1);
}


#line 2647
int2 GiDepthTexelWrap_0(int2 texel_7)
{

#line 2647
    int2 _S1962 = texel_7;

#line 2647
    bool _S1963;


    if((texel_7.x) < int(0))
    {

#line 2650
        _S1963 = true;

#line 2650
    }
    else
    {

#line 2650
        _S1963 = (_S1962.x) >= int(16);

#line 2650
    }

#line 2650
    int _S1964;

#line 2650
    if(_S1963)
    {
        if((_S1962.x) < int(0))
        {

#line 2652
            _S1964 = int(-1) - _S1962.x;

#line 2652
        }
        else
        {

#line 2652
            _S1964 = int(31) - _S1962.x;

#line 2652
        }

#line 2652
        _S1962[int(0)] = _S1964;
        _S1962[int(1)] = int(15) - _S1962.y;

#line 2650
    }

#line 2655
    if((_S1962.y) < int(0))
    {

#line 2655
        _S1963 = true;

#line 2655
    }
    else
    {

#line 2655
        _S1963 = (_S1962.y) >= int(16);

#line 2655
    }

#line 2655
    if(_S1963)
    {
        if((_S1962.y) < int(0))
        {

#line 2657
            _S1964 = int(-1) - _S1962.y;

#line 2657
        }
        else
        {

#line 2657
            _S1964 = int(31) - _S1962.y;

#line 2657
        }

#line 2657
        _S1962[int(1)] = _S1964;
        _S1962[int(0)] = int(15) - _S1962.x;

#line 2655
    }

#line 2660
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

#line 2676
    uint cornerIt_11 = 0U;
    for(;;)
    {

#line 2677
        if(cornerIt_11 < 4U)
        {
        }
        else
        {

#line 2677
            break;
        }
        int2 offset_12 = int2(int(cornerIt_11 & 1U), int(cornerIt_11 >> int(1)));
        int2 texel_9 = GiDepthTexelWrap_0(_S1965 + offset_12);
        float2 weights_17 = select(offset_12 != int(0), _S1966, 1.0f - _S1966);
        taps_2.texel_8[cornerIt_11] = uint(texel_9.y) * 16U + uint(texel_9.x);
        taps_2.weight_19[cornerIt_11] = weights_17.x * weights_17.y;

#line 2677
        cornerIt_11 = cornerIt_11 + 1U;

#line 2677
    }

#line 2685
    return taps_2;
}


#line 38
float3 GiUnpackDepth_0(uint v_9)
{
    float mean_2 = (f16tof32((v_9 & 65535U)));
    float magnitude_0 = abs(mean_2);
    float spread_14 = float((v_9 >> int(16)) & 255U) / 255.0f * 4.0f * magnitude_0;
    float nearest_0 = float(v_9 >> int(24)) / 255.0f * magnitude_0;
    float _S1967 = spread_14 * spread_14 + mean_2 * mean_2;

#line 44
    float _S1968;

#line 44
    if(mean_2 < 0.0f)
    {

#line 44
        _S1968 = - nearest_0;

#line 44
    }
    else
    {

#line 44
        _S1968 = nearest_0;

#line 44
    }

#line 44
    return float3(mean_2, _S1967, _S1968);
}


#line 6842
float3 GiProbeStateDebug_0(float3 position_101, float3 normal_86)
{

#line 6842
    uint _S1969 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].clipCount_0;

#line 6842
    uint clipIt_18 = 0U;


    for(;;)
    {

#line 6845
        if(clipIt_18 < _S1969)
        {
        }
        else
        {

#line 6845
            break;
        }


        if((GiClipWeight_0(GiClipViewAt_0(clipIt_18), position_101)) <= 0.0f)
        {

#line 6850
            clipIt_18 = clipIt_18 + 1U;

#line 6845
            continue;
        }

#line 6851
        GiData_0 gi_37 = GiClip_0(clipIt_18);
        float _S1970 = gi_37.probeOrigin_0.w;

#line 6852
        float _S1971 = gi_37.volumeOrigin_0.w;

#line 6852
        float3 _S1972 = position_101 + normal_86 * max(0.20000000298023224f * _S1970, _S1971);
        float3 fraction_2;
        int3 _S1973 = GiProbeBase_0(gi_37, position_101, fraction_2);

        float3 _S1974 = (float3)0.0f;

#line 6856
        uint cornerIt_12 = 0U;

#line 6856
        float3 result_23 = _S1974;
        for(;;)
        {

#line 6857
            if(cornerIt_12 < 8U)
            {
            }
            else
            {

#line 6857
                break;
            }
            int3 offset_13 = int3(int(cornerIt_12 & 1U), int((cornerIt_12 >> int(1)) & 1U), int(cornerIt_12 >> int(2)));
            uint3 _S1975 = uint3(clamp(_S1973 + offset_13, (int3)int(0), int3(gi_37.probeSize_0.xyz) - int(1)));
            float3 weights_18 = select(offset_13 != int(0), fraction_2, 1.0f - fraction_2);
            float weight_20 = weights_18.x * weights_18.y * weights_18.z;
            uint probeIndex_0 = gi_37.probeFirst_0 + GiProbeIndex_0(_S1975, gi_37.probeSize_0);
            float3 probePosition_0 = GiProbePosition_0(gi_37, _S1975, probeIndex_0);

#line 6864
            float inside_4;
            if((gSetModelInstances_gGiIrradiance_0[probeIndex_0 * 6U + 5U].w) > 0.25f)
            {

#line 6865
                inside_4 = 1.0f;

#line 6865
            }
            else
            {

#line 6865
                inside_4 = 0.0f;

#line 6865
            }
            float3 toProbe_0 = probePosition_0 - _S1972;

#line 6866
            uint state_1;

#line 6866
            float nearest_1;

#line 6866
            float empty_0;

#line 6866
            bool _S1976;

#line 6866
            bool _S1977;
            if(GiTracesBvh_0(gi_37))
            {

                if((dot(toProbe_0, normal_86)) < 0.0f)
                {

#line 6871
                    cornerIt_12 = cornerIt_12 + 1U;

#line 6857
                    continue;
                }

#line 6872
                float3 toPoint_5 = position_101 + normal_86 * (0.5f * _S1971) - probePosition_0;
                float pointDistance_0 = length(toPoint_5);
                BvhHit_0 hit_22 = GiTraceTriangles_0(gi_37, probePosition_0, toPoint_5 / max(pointDistance_0, 9.99999997475242708e-07f), max(pointDistance_0 - 0.05000000074505806f * _S1971, 0.0f), false, false, false);
                bool _S1978 = !BvhHitSomething_0(hit_22);

#line 6875
                if(_S1978)
                {

#line 6875
                    _S1976 = !hit_22.capped_0;

#line 6875
                }
                else
                {

#line 6875
                    _S1976 = false;

#line 6875
                }

#line 6875
                bool _S1979;

#line 6875
                if(_S1976)
                {

#line 6875
                    state_1 = 0U;

#line 6875
                }
                else
                {

#line 6876
                    if(_S1978)
                    {

#line 6876
                        _S1977 = true;

#line 6876
                    }
                    else
                    {

#line 6876
                        _S1977 = hit_22.frontFace_0;

#line 6876
                    }

#line 6876
                    if(_S1977)
                    {

#line 6876
                        _S1979 = true;

#line 6876
                    }
                    else
                    {

#line 6876
                        _S1979 = ((hit_22.flags_3) & 1U) != 0U;

#line 6876
                    }

#line 6876
                    if(_S1979)
                    {

#line 6876
                        clipIt_18 = 1U;

#line 6876
                    }
                    else
                    {

#line 6876
                        clipIt_18 = 2U;

#line 6876
                    }

#line 6876
                    state_1 = clipIt_18;

#line 6875
                }



                bool _S1980 = inside_4 == 0.0f;

#line 6879
                if(_S1980)
                {

#line 6879
                    _S1977 = state_1 == 2U;

#line 6879
                }
                else
                {

#line 6879
                    _S1977 = false;

#line 6879
                }

#line 6879
                if(_S1977)
                {

#line 6879
                    nearest_1 = 1.0f;

#line 6879
                }
                else
                {

#line 6879
                    nearest_1 = 0.0f;

#line 6879
                }

#line 6879
                if(_S1980)
                {

#line 6879
                    _S1979 = state_1 == 1U;

#line 6879
                }
                else
                {

#line 6879
                    _S1979 = false;

#line 6879
                }

#line 6879
                if(_S1979)
                {

#line 6879
                    empty_0 = 1.0f;

#line 6879
                }
                else
                {

#line 6879
                    empty_0 = 0.0f;

#line 6879
                }

#line 6879
                result_23 = result_23 + weight_20 * float3(inside_4, nearest_1, empty_0);
                cornerIt_12 = cornerIt_12 + 1U;

#line 6857
                continue;
            }

#line 6882
            float distance_13 = length(toProbe_0);
            GiDepthTaps_0 _S1981 = GiDepthTapsAt_0(- toProbe_0 / max(distance_13, 9.99999997475242708e-07f));
            float2 _S1982 = (float2)0.0f;

#line 6884
            nearest_1 = 1.0e+09f;

#line 6884
            state_1 = 0U;

#line 6884
            float2 moments_1 = _S1982;

            for(;;)
            {

#line 6886
                if(state_1 < 4U)
                {
                }
                else
                {

#line 6886
                    break;
                }
                float3 tap_4 = GiUnpackDepth_0(gSetModelInstances_gGiProbeDepth_0[gi_37.depthFirst_0 + (probeIndex_0 - gi_37.probeFirst_0) * 256U + _S1981.texel_8[state_1]]);
                float2 moments_2 = moments_1 + _S1981.weight_19[state_1] * float2(abs(tap_4.x), tap_4.y);
                float _S1983 = min(nearest_1, abs(tap_4.z));

#line 6886
                uint _S1984 = state_1 + 1U;

#line 6886
                nearest_1 = _S1983;

#line 6886
                state_1 = _S1984;

#line 6886
                moments_1 = moments_2;

#line 6886
            }

#line 6892
            float _S1985 = moments_1.x;

#line 6892
            if(_S1985 < 0.0010000000474974513f)
            {

#line 6892
                empty_0 = 1.0f;

#line 6892
            }
            else
            {

#line 6892
                empty_0 = 0.0f;

#line 6892
            }
            float d_16 = distance_13 / _S1970;
            float variance_3 = max(moments_1.y - _S1985 * _S1985, 0.0f) + 9.9999997473787516e-05f;

#line 6894
            float visibility_0;

            if(d_16 > _S1985)
            {
                float delta_2 = d_16 - _S1985;
                float visibility_1 = variance_3 / (variance_3 + delta_2 * delta_2);

#line 6899
                visibility_0 = visibility_1 * (visibility_1 * visibility_1);

#line 6896
            }
            else
            {

#line 6896
                visibility_0 = 1.0f;

#line 6896
            }

#line 6896
            float visibility_2;

#line 6902
            if(nearest_1 < 1.0e+08f)
            {

#line 6902
                visibility_2 = visibility_0 * (1.0f - smoothstep(nearest_1 * 1.5f + 0.10000000149011612f, nearest_1 * 2.0f + 0.20000000298023224f, d_16));

#line 6902
            }
            else
            {

#line 6902
                visibility_2 = visibility_0;

#line 6902
            }

            if(empty_0 == 0.0f)
            {

#line 6904
                _S1976 = inside_4 == 0.0f;

#line 6904
            }
            else
            {

#line 6904
                _S1976 = false;

#line 6904
            }

#line 6904
            if(_S1976)
            {

#line 6904
                _S1977 = visibility_2 < 0.5f;

#line 6904
            }
            else
            {

#line 6904
                _S1977 = false;

#line 6904
            }

#line 6904
            float failing_0;

#line 6904
            if(_S1977)
            {

#line 6904
                failing_0 = 1.0f;

#line 6904
            }
            else
            {

#line 6904
                failing_0 = 0.0f;

#line 6904
            }

            if((dot(toProbe_0, normal_86)) < 0.0f)
            {

#line 6907
                cornerIt_12 = cornerIt_12 + 1U;

#line 6857
                continue;
            }

#line 6857
            result_23 = result_23 + weight_20 * float3(inside_4, empty_0, failing_0);

#line 6857
            cornerIt_12 = cornerIt_12 + 1U;

#line 6857
        }

#line 6911
        return pow(result_23, (float3)2.2000000476837158f);
    }
    return (float3)-1.0f;
}


#line 116 "src/gfx/shaders/giworld.slang"
int3 GiWorldCellOf_0(float3 position_102, uint level_23)
{

    return int3(floor(position_102 / (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].worldCellSide_0 * float(1U << level_23))));
}


#line 614
float3 GiWorldIrradiance_0(float3 position_103, float3 normal_87, float distance_14)
{
    uint frameIndex_22 = gPushConstants_0.frameIndex_0;

#line 616
    bool _S1986;
    if(Skipped_0(4U))
    {

#line 617
        _S1986 = true;

#line 617
    }
    else
    {

#line 617
        _S1986 = (gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldOn_0) == 0U;

#line 617
    }

#line 617
    if(_S1986)
    {

#line 618
        return (float3)-1.0f;
    }

#line 618
    uint levelCount_2 = gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0;



    uint _S1987 = GiWorldBucket_0(normal_87);

#line 622
    uint levelIt_1 = uint(clamp(floor(log2(max(distance_14 / 64.0f, gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldCellSide_0) / gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldCellSide_0)), 0.0f, float(gSetModelInstances_gGi_0[frameIndex_22][int(0)].worldLevelCount_0 - 1U)));
    for(;;)
    {

#line 623
        if(levelIt_1 < levelCount_2)
        {
        }
        else
        {

#line 623
            break;
        }
        uint cell_12 = GiWorldFind_0(GiWorldCellOf_0(position_103, levelIt_1), levelIt_1, _S1987, false);
        if(cell_12 == 4294967295U)
        {

#line 627
            levelIt_1 = levelIt_1 + 1U;

#line 623
            continue;
        }



        uint count_13 = gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)];
        if(gSetModelInstances_gGiWorld_0[GiWorldCellWord_0(cell_12, 3U)] == 0U)
        {

#line 629
            _S1986 = true;

#line 629
        }
        else
        {

#line 629
            if(count_13 < 16U)
            {

#line 629
                _S1986 = (levelIt_1 + 1U) < levelCount_2;

#line 629
            }
            else
            {

#line 629
                _S1986 = false;

#line 629
            }

#line 629
        }

#line 629
        if(_S1986)
        {

#line 630
            levelIt_1 = levelIt_1 + 1U;

#line 623
            continue;
        }

#line 631
        float3  faces_6[int(6)];
        GiWorldLoadFaces_0(cell_12, faces_6, 16U);
        float3 w_3 = normal_87 * normal_87;

#line 633
        float3 x_9;
        if((normal_87.x) >= 0.0f)
        {

#line 634
            x_9 = faces_6[int(0)];

#line 634
        }
        else
        {

#line 634
            x_9 = faces_6[int(1)];

#line 634
        }

#line 634
        float3 y_6;
        if((normal_87.y) >= 0.0f)
        {

#line 635
            y_6 = faces_6[int(2)];

#line 635
        }
        else
        {

#line 635
            y_6 = faces_6[int(3)];

#line 635
        }

#line 635
        float3 z_6;
        if((normal_87.z) >= 0.0f)
        {

#line 636
            z_6 = faces_6[int(4)];

#line 636
        }
        else
        {

#line 636
            z_6 = faces_6[int(5)];

#line 636
        }
        return max(w_3.x * x_9 + w_3.y * y_6 + w_3.z * z_6, (float3)0.0f);
    }
    return (float3)-1.0f;
}


#line 6236 "src/gfx/shaders/gi.slang"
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

#line 6246
    GiSeen_0 _S1988;

    if(gFragmentGiSides_0)
    {

#line 6248
        _S1988 = GiSeenPixel_0(gFragmentPixel_0);

#line 6248
    }
    else
    {

#line 6248
        _S1988 = GiSeenNone_0();

#line 6248
    }

#line 6248
    return _S1988;
}


#line 6592
GiSample_0 GiSampleSurface_1(float3 position_104, float3 normal_88, float3 view_55, GiSeen_0 seen_21, bool retry_1)
{
    bool moving_13;
    GiSample_0 _S1989 = GiSampleSurface_0(position_104, normal_88, view_55, seen_21, retry_1, moving_13, true);

#line 6595
    return _S1989;
}


#line 360
float4 GiRadianceAt_0(GiData_0 gi_38, int3 voxel_26)
{
    uint3 size_19 = GiLevelSize_0(gi_38, 0U);
    if(!GiInside_0(voxel_26, size_19))
    {

#line 364
        return (float4)0.0f;
    }

#line 365
    return GiUnpackRgba16_0(gSetModelInstances_gGiRadiance_0[gi_38.voxelFirst_0 + GiVoxelIndex_0(uint3(voxel_26), size_19)]);
}


#line 3279
float3 GiVoxelDebug_0(GiData_0 gi_39, float3 position_105, float3 normal_89, uint debug_1)
{

#line 3279
    float _S1990;

    if(debug_1 == 4U)
    {

#line 3281
        _S1990 = 1.0f;

#line 3281
    }
    else
    {

#line 3281
        _S1990 = -1.0f;

#line 3281
    }

#line 3281
    float t_15 = 0.25f;
    for(;;)
    {

#line 3282
        if(t_15 <= 1.75f)
        {
        }
        else
        {

#line 3282
            break;
        }
        int3 _S1991 = int3(floor(GiVoxelCoordinate_0(gi_39, position_105 + normal_89 * (_S1990 * t_15 * gi_39.volumeOrigin_0.w), 0U)));
        if(!GiInside_0(_S1991, GiLevelSize_0(gi_39, 0U)))
        {

#line 3286
            return float3(0.0f, 1.0f, 1.0f);
        }

#line 3287
        GiVoxel_0 found_11 = GiVoxelAt_0(gi_39, uint3(_S1991));
        if(((found_11.albedo_0) >> int(24)) == 0U)
        {

#line 3289
            t_15 = t_15 + 0.5f;

#line 3282
            continue;
        }

#line 3290
        if(debug_1 == 5U)
        {

#line 3291
            return GiUnpackRgba8_0(found_11.albedo_0).xyz;
        }

#line 3292
        return GiRadianceAt_0(gi_39, _S1991).xyz;
    }
    return float3(1.0f, 0.0f, 1.0f);
}


#line 6431
GiSample_0 GiSampleClip_1(GiClipView_0 gi_40, float3 position_106, float3 normal_90, float3 bias_8)
{
    return GiSampleClip_0(gi_40, position_106, normal_90, bias_8, false, GiSeenNone_0());
}


#line 3437
float3 GiIrradianceResolved_0(GiData_0 gi_41, float3 position_107, float3 normal_91, bool weightOnly_0)
{
    GiSample_0 sample_16 = GiSampleClip_1(GiClipViewAt_0(gi_41.clip_0), position_107, normal_91, normal_91 * 1.5f);
    if(weightOnly_0)
    {

#line 3441
        return (float3)sample_16.last_4.w;
    }

#line 3441
    float3 _S1992;
    if(sample_16.valid_1)
    {

#line 3442
        _S1992 = GiEvaluate_0(sample_16, normal_91);

#line 3442
    }
    else
    {

#line 3442
        _S1992 = (float3)-1.0f;

#line 3442
    }

#line 3442
    return _S1992;
}


#line 3426
float3 GiIrradianceAt_0(GiData_0 gi_42, float3 position_108, float3 normal_92, uint debug_2)
{

#line 3426
    bool _S1993;

    if(debug_2 >= 3U)
    {

#line 3428
        _S1993 = debug_2 <= 5U;

#line 3428
    }
    else
    {

#line 3428
        _S1993 = false;

#line 3428
    }

#line 3428
    if(_S1993)
    {

#line 3429
        return GiVoxelDebug_0(gi_42, position_108, normal_92, debug_2);
    }

#line 3430
    return GiIrradianceResolved_0(gi_42, position_108, normal_92, debug_2 == 2U);
}


#line 3380
float3 GiIrradiance_0(float3 position_109, float3 normal_93, uint debug_3, float3 view_56)
{
    if(debug_3 == 13U)
    {

#line 3383
        float3 _S1994 = GiPixelReference_0(position_109, normal_93, view_56);

#line 3383
        return _S1994;
    }

#line 3383
    bool _S1995;
    if(debug_3 == 7U)
    {

#line 3384
        _S1995 = true;

#line 3384
    }
    else
    {

#line 3384
        _S1995 = debug_3 == 8U;

#line 3384
    }

#line 3384
    if(_S1995)
    {

#line 3385
        return GiClipDebug_0(position_109, normal_93, debug_3 == 8U);
    }

#line 3386
    if(debug_3 == 12U)
    {

#line 3387
        return GiProbesDebug_0(position_109, normal_93);
    }

#line 3388
    if(debug_3 == 14U)
    {

#line 3389
        float3 _S1996 = GiProbeStateDebug_0(position_109, normal_93);

#line 3389
        return _S1996;
    }

#line 3390
    if(debug_3 == 15U)
    {

#line 3391
        float3 _S1997 = GiWorldIrradiance_0(position_109, normal_93, length(position_109 - gSetView_gViewData_0[gPushConstants_0.frameIndex_0][int(0)].eyePosition_0.xyz));

#line 3391
        return _S1997;
    }

#line 3392
    if(debug_3 < 2U)
    {

#line 3392
        _S1995 = true;

#line 3392
    }
    else
    {

#line 3392
        _S1995 = debug_3 > 5U;

#line 3392
    }

#line 3392
    float3 result_24;

#line 3392
    if(_S1995)
    {

#line 3392
        GiSample_0 sample_17;


        if(any(view_56 != 0.0f))
        {

#line 3395
            GiSample_0 _S1998 = GiSampleSurface_1(position_109, normal_93, view_56, GiSeenFragment_0(), true);

#line 3395
            sample_17 = _S1998;

#line 3395
        }
        else
        {

#line 3395
            sample_17 = GiSampleAt_1(position_109, normal_93, GiSeenNone_0());

#line 3395
        }
        if(sample_17.valid_1)
        {

#line 3396
            result_24 = GiEvaluate_0(sample_17, normal_93);

#line 3396
        }
        else
        {

#line 3396
            result_24 = (float3)-1.0f;

#line 3396
        }

#line 3396
        return result_24;
    }
    GiData_0 gi_43 = GiClip_0(0U);
    if((gi_43.enabled_1) == 0U)
    {

#line 3400
        return (float3)-1.0f;
    }

    float3 _S1999 = (float3)0.0f;

#line 3403
    uint clipIt_19 = 0U;

#line 3403
    float remaining_13 = 1.0f;

#line 3403
    result_24 = _S1999;

#line 3403
    float covered_5 = 0.0f;


    for(;;)
    {

#line 3406
        if(clipIt_19 < (gi_43.clipCount_0))
        {

#line 3406
            _S1995 = remaining_13 > 0.0f;

#line 3406
        }
        else
        {

#line 3406
            _S1995 = false;

#line 3406
        }

#line 3406
        if(_S1995)
        {
        }
        else
        {

#line 3406
            break;
        }
        float weight_21 = GiClipWeight_0(GiClipViewAt_0(clipIt_19), position_109);
        if(weight_21 <= 0.0f)
        {

#line 3410
            clipIt_19 = clipIt_19 + 1U;

#line 3406
            continue;
        }

#line 3406
        GiData_0 _S2000;

#line 3411
        if(clipIt_19 == 0U)
        {

#line 3411
            _S2000 = gi_43;

#line 3411
        }
        else
        {

#line 3411
            _S2000 = GiClip_0(clipIt_19);

#line 3411
        }

#line 3411
        float3 value_5 = GiIrradianceAt_0(_S2000, position_109, normal_93, debug_3);

#line 3411
        bool _S2001;
        if(debug_3 >= 3U)
        {

#line 3412
            _S2001 = debug_3 <= 5U;

#line 3412
        }
        else
        {

#line 3412
            _S2001 = false;

#line 3412
        }

#line 3412
        if(_S2001)
        {

#line 3413
            return value_5;
        }

#line 3414
        float share_21 = remaining_13 * weight_21;
        float remaining_14 = remaining_13 - share_21;
        if(any(value_5 < 0.0f))
        {

#line 3416
            remaining_13 = remaining_14;
            clipIt_19 = clipIt_19 + 1U;

#line 3406
            continue;
        }

#line 3418
        float3 result_25 = result_24 + share_21 * value_5;
        float covered_6 = covered_5 + share_21;

#line 3419
        remaining_13 = remaining_14;

#line 3419
        result_24 = result_25;

#line 3419
        covered_5 = covered_6;

#line 3406
        clipIt_19 = clipIt_19 + 1U;

#line 3406
    }

#line 3421
    if(covered_5 > 0.0f)
    {

#line 3421
        result_24 = result_24 / covered_5;

#line 3421
    }
    else
    {

#line 3421
        result_24 = (float3)-1.0f;

#line 3421
    }

#line 3421
    return result_24;
}


#line 2568 "src/gfx/shaders/ginear.slang"
float4 GiNearAtFragment_0()
{
    if(!gFragmentGiNear_0)
    {

#line 2571
        return float4(0.0f, 0.0f, 0.0f, -1.0f);
    }
    if(GiNearAccumulated_0(GiClip_0(0U)))
    {

#line 2574
        return gSetGlobalTextures_gTextures_0[38U + ((GiClip_0(0U).nearFrame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
    }

#line 2575
    return gSetGlobalTextures_gTextures_0[34U + ((GiClip_0(0U).nearFrame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));
}


#line 2603
float GiLookupTrust_1(GiSample_0 sample_18, bool moving_14)
{

#line 2603
    float _S2002;

    if(sample_18.valid_1)
    {

#line 2605
        float _S2003 = sample_18.last_4.w;

#line 2605
        if(moving_14)
        {

#line 2605
            _S2002 = 0.019999999552965164f;

#line 2605
        }
        else
        {

#line 2605
            _S2002 = 0.20000000298023224f;

#line 2605
        }

#line 2605
        _S2002 = saturate(_S2003 / _S2002);

#line 2605
    }
    else
    {

#line 2605
        _S2002 = 0.0f;

#line 2605
    }

#line 2605
    return _S2002;
}


#line 2618
float3 GiNearIrradiance_0(float4 near_2, float3 indirect_5, float trust_1)
{
    float _S2004 = near_2.w;

#line 2620
    bool _S2005;

#line 2620
    if(_S2004 < 0.0f)
    {

#line 2620
        _S2005 = true;

#line 2620
    }
    else
    {

#line 2620
        _S2005 = (indirect_5.x) < 0.0f;

#line 2620
    }

#line 2620
    if(_S2005)
    {

#line 2621
        return indirect_5;
    }

#line 2621
    uint show_0 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;

    if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 1U)
    {

#line 2623
        _S2005 = true;

#line 2623
    }
    else
    {

#line 2623
        _S2005 = show_0 == 3U;

#line 2623
    }

#line 2623
    if(_S2005)
    {

#line 2623
        _S2005 = true;

#line 2623
    }
    else
    {

#line 2623
        _S2005 = show_0 == 4U;

#line 2623
    }

#line 2623
    if(_S2005)
    {

#line 2624
        return near_2.xyz;
    }

#line 2625
    if(show_0 == 2U)
    {

#line 2626
        return (float3)pow(saturate(_S2004), 2.2000000476837158f);
    }

#line 2627
    return lerp(near_2.xyz, indirect_5, (float3)(pow(saturate(_S2004), gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearPower_0) * trust_1));
}


#line 1409 "src/gfx/shaders/emitters.slang"
float3 EmitterIrradiance_0()
{
    if(!gFragmentEmitters_0)
    {

#line 1412
        return (float3)-1.0f;
    }
    float4 light_55 = gSetGlobalTextures_gTextures_0[47U + ((gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0)).frame_0) & 1U)].Load(int3(int2(gFragmentPixel_0), int(0)));

#line 1414
    float3 _S2006;
    if((light_55.w) >= 0.0f)
    {

#line 1415
        _S2006 = light_55.xyz + EmitterCausticsAt_0(int2(gFragmentPixel_0));

#line 1415
    }
    else
    {

#line 1415
        _S2006 = (float3)-1.0f;

#line 1415
    }

#line 1415
    return _S2006;
}


#line 302 "src/gfx/shaders/shading.slang"
float4 ReflectionPredictedIndirect_0(GiSample_0 gi_44, float3 indirect_6, float seen_22, float giTrust_0, float share_22, float3 direction_45)
{

#line 302
    float4 _S2007;

    if((indirect_6.x) >= 0.0f)
    {

#line 304
        _S2007 = float4(lerp(indirect_6, GiEvaluate_0(gi_44, direction_45), (float3)giTrust_0) * share_22, seen_22 * (1.0f - share_22));

#line 304
    }
    else
    {

#line 304
        _S2007 = float4(0.0f, 0.0f, 0.0f, -1.0f);

#line 304
    }

#line 304
    return _S2007;
}


float3 ReflectionPredictedFrom_0(float3 environmentPart_0, float4 indirectPart_0)
{
    float _S2008 = indirectPart_0.w;

#line 310
    float3 _S2009;

#line 310
    if(_S2008 >= 0.0f)
    {

#line 310
        _S2009 = environmentPart_0 * _S2008 + indirectPart_0.xyz;

#line 310
    }
    else
    {

#line 310
        _S2009 = environmentPart_0;

#line 310
    }

#line 310
    return _S2009;
}


#line 258 "src/gfx/shaders/traced.slang"
uint ReflectionStride_0()
{
    return 1U << (((gPushConstants_0.traced_0) >> 7U) & 3U);
}


#line 131 "src/gfx/shaders/shading.slang"
float3 OceanSeenNormal_0(Surface_0 surface_20, float3 view_57)
{
    float nDotV_5 = dot(surface_20.normal_29, view_57);
    float3 flat_3 = view_57 - nDotV_5 * surface_20.normal_29;
    float flatLength_0 = length(flat_3);
    if(flatLength_0 < 9.9999997473787516e-05f)
    {

#line 137
        return surface_20.normal_29;
    }

#line 138
    float3 toward_3 = flat_3 / flatLength_0;

#line 138
    float _S2010 = surface_20.roughness_11;
    float _S2011 = max(_S2010 * _S2010, 0.0010000000474974513f);

#line 139
    float _S2012 = surface_20.anisotropy_2;
    float alphaT_4 = lerp(_S2011, 1.0f, _S2012 * _S2012);
    float cosine_16 = dot(toward_3, surface_20.anisotropyT_0);

    return normalize(surface_20.normal_29 + OceanSeenSlope_0(sqrt(0.5f * lerp(_S2011 * _S2011, alphaT_4 * alphaT_4, cosine_16 * cosine_16)), max(nDotV_5, 0.0f) / flatLength_0) * toward_3);
}


#line 790 "src/gfx/shaders/ocean.h"
float3 OceanSeen_0(float3 normal_94, float3 up_3, float3 view_58, out float seenUp_0)
{

    float nDotV_6 = saturate(dot(normal_94, view_58));
    float3 seen_23 = 0.746268630027771f * view_58 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - nDotV_6 * nDotV_6)) - 0.746268630027771f * nDotV_6) * normal_94;
    float _S2013 = dot(seen_23, up_3);

#line 795
    seenUp_0 = _S2013;

#line 795
    float3 seen_24;
    if(_S2013 < 0.0f)
    {
        float3 _S2014 = normalize(seen_23 - seenUp_0 * up_3);
        seenUp_0 = 0.0f;

#line 799
        seen_24 = _S2014;

#line 796
    }
    else
    {

#line 796
        seen_24 = seen_23;

#line 796
    }

#line 801
    return seen_24;
}


#line 938
float3 OceanWaterSkyAt_0(float3 pure_0, float3 many_0, float seenUp_1)
{
    float at_44 = saturate(seenUp_1) * 32.0f;
    uint _S2015 = min(uint(at_44), 31U);
    float3 parts_0 = lerp(kOceanWaterSky_0[_S2015], kOceanWaterSky_0[_S2015 + 1U], (float3)(at_44 - float(_S2015)));
    float _S2016 = parts_0.y;

#line 943
    return _S2016 + pure_0 * (parts_0.x - _S2016) + many_0 * parts_0.z;
}



float3 OceanWaterSky_0(float3 pure_1, float3 many_1, float3 normal_95, float3 up_4, float3 view_59)
{
    float seenUp_2;
    float3 _S2017 = OceanSeen_0(normal_95, up_4, view_59, seenUp_2);
    return OceanWaterSkyAt_0(pure_1, many_1, seenUp_2);
}


#line 646 "src/gfx/shaders/emitters.slang"
uint2 EmitterTracedExtent_0()
{
    uint2 extent_3;
    gSetGlobalTextures_gTextures_0[4U].GetDimensions(extent_3[int(0)], extent_3[int(1)]);
    EmitterData_0 _S2018 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 _S2019 = (extent_3 + _S2018.stride_0 - 1U) / _S2018.stride_0;

#line 651
    return _S2019;
}


#line 1423
float3 EmitterSpecular_0(Surface_0 surface_21, float3 view_60, float3 position_110)
{
    EmitterData_0 data_3 = gSetModelInstances_gEmitterData_0[gPushConstants_0.frameIndex_0].Load(int(0));
    uint2 extent_4 = EmitterTracedExtent_0();
    uint _S2020 = extent_4.x;

#line 1427
    uint _S2021 = _S2020 * extent_4.y;
    uint _S2022 = 49U + ((data_3.frame_0) & 1U);

    float _S2023 = distance(position_110, gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz);

#line 1430
    float _S2024 = max(0.0099999997764825821f * _S2023, 9.99999997475242708e-07f);
    float _S2025 = 0.0020000000949949026f * _S2023;
    Surface_0 specular_7 = surface_21;
    float3 _S2026 = (float3)0.0f;

#line 1433
    specular_7.diffuseColor_0 = _S2026;
    specular_7.sea_3 = 0.0f;
    float2 at_45 = float2(gFragmentPixel_0) / float(data_3.stride_0);
    int2 _S2027 = int2(floor(at_45));
    float2 _S2028 = at_45 - float2(_S2027);

#line 1437
    int corner_8 = int(0);

#line 1437
    float weights_19 = 0.0f;

#line 1437
    float3 total_8 = _S2026;


    for(;;)
    {

#line 1440
        if(corner_8 < int(4))
        {
        }
        else
        {

#line 1440
            break;
        }
        int _S2029 = corner_8 & int(1);

#line 1442
        int _S2030 = corner_8 >> int(1);
        int2 tap_5 = _S2027 + int2(_S2029, _S2030);

#line 1443
        bool _S2031;
        if(any(tap_5 < int(0)))
        {

#line 1444
            _S2031 = true;

#line 1444
        }
        else
        {

#line 1444
            _S2031 = any(tap_5 >= int2(extent_4));

#line 1444
        }

#line 1444
        if(_S2031)
        {

#line 1445
            corner_8 = corner_8 + int(1);

#line 1440
            continue;
        }

#line 1446
        float4 seen_25 = gSetGlobalTextures_gTextures_0[_S2022].Load(int3(tap_5, int(0)));
        float _S2032 = seen_25.w;

#line 1447
        if(_S2032 < 0.0f)
        {

#line 1448
            corner_8 = corner_8 + int(1);

#line 1440
            continue;
        }

#line 1449
        float similar_0 = exp(- abs(dot(seen_25.xyz - position_110, surface_21.geometryNormal_7)) / _S2024) * pow(saturate(dot(EmitterUnpackNormal_0(_S2032), surface_21.geometryNormal_7)), 8.0f);

#line 1449
        float _S2033;

        if(_S2029 != int(0))
        {

#line 1451
            _S2033 = _S2028.x;

#line 1451
        }
        else
        {

#line 1451
            _S2033 = 1.0f - _S2028.x;

#line 1451
        }

#line 1451
        float _S2034;

#line 1451
        if(_S2030 != int(0))
        {

#line 1451
            _S2034 = _S2028.y;

#line 1451
        }
        else
        {

#line 1451
            _S2034 = 1.0f - _S2028.y;

#line 1451
        }

#line 1451
        float w_4 = _S2033 * _S2034 * similar_0;
        float weights_20 = weights_19 + w_4;
        uint index_18 = uint(tap_5.y) * _S2020 + uint(tap_5.x);
        uint4 light_56 = gSetModelInstances_gEmitterReservoirs_0[4U * _S2021 + index_18];
        uint _S2035 = gSetModelInstances_gEmitterReservoirs_0[4U * _S2021 + index_18].w;

#line 1455
        if(_S2035 == 0U)
        {

#line 1455
            weights_19 = weights_20;
            corner_8 = corner_8 + int(1);

#line 1440
            continue;
        }

#line 1457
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

#line 1467
            weights_19 = weights_20;
            corner_8 = corner_8 + int(1);

#line 1440
            continue;
        }

#line 1469
        float3 total_9 = total_8 + w_4 * BaseLobe_0(specular_7, view_60, toPoint_6, dot(surface_21.normal_29, toPoint_6)) * point_17.emission_7 * geometry_7;

#line 1469
        weights_19 = weights_20;

#line 1469
        total_8 = total_9;

#line 1440
        corner_8 = corner_8 + int(1);

#line 1440
    }

#line 1471
    if(weights_19 > 9.9999997473787516e-05f)
    {

#line 1471
        total_8 = total_8 / weights_19;

#line 1471
    }
    else
    {

#line 1471
        total_8 = _S2026;

#line 1471
    }

#line 1471
    return total_8;
}


#line 1481
float3 EmitterSpecularOverFrames_0(float3 now_0, bool known_2)
{

#line 1512
    return now_0;
}


#line 62 "src/gfx/shaders/debug.slang"
float3 DebugHeat_0(float t_16)
{
    float _S2037 = saturate(t_16);

#line 64
    float3 color_20;

    if(_S2037 < 0.20000000298023224f)
    {

#line 66
        color_20 = lerp(float3(0.0f, 0.0f, 0.0f), float3(0.0f, 0.0f, 1.0f), (float3)(_S2037 / 0.20000000298023224f));

#line 66
    }
    else
    {

#line 68
        if(_S2037 < 0.40000000596046448f)
        {

#line 68
            color_20 = lerp(float3(0.0f, 0.0f, 1.0f), float3(0.0f, 1.0f, 1.0f), (float3)((_S2037 - 0.20000000298023224f) / 0.20000000298023224f));

#line 68
        }
        else
        {

#line 70
            if(_S2037 < 0.60000002384185791f)
            {

#line 70
                color_20 = lerp(float3(0.0f, 1.0f, 1.0f), float3(0.0f, 1.0f, 0.0f), (float3)((_S2037 - 0.40000000596046448f) / 0.20000000298023224f));

#line 70
            }
            else
            {

#line 72
                if(_S2037 < 0.80000001192092896f)
                {

#line 72
                    color_20 = lerp(float3(0.0f, 1.0f, 0.0f), float3(1.0f, 1.0f, 0.0f), (float3)((_S2037 - 0.60000002384185791f) / 0.20000000298023224f));

#line 72
                }
                else
                {

#line 72
                    color_20 = lerp(float3(1.0f, 1.0f, 0.0f), float3(1.0f, 0.0f, 0.0f), (float3)((_S2037 - 0.80000001192092896f) / 0.20000000298023224f));

#line 72
                }

#line 70
            }

#line 68
        }

#line 66
    }

#line 76
    return color_20 * color_20;
}


#line 38 "src/gfx/shaders/lights.slang"
bool LightOutOfRange_0(uint lightIndex_14, float3 position_111)
{
    LightData_0 _S2038 = gSetModelInstances_gLights_0.Load(lightIndex_14);
    float3 offset_14 = _S2038.positionRange_0.xyz - position_111;
    float _S2039 = _S2038.positionRange_0.w;

#line 42
    bool _S2040;

#line 42
    if(_S2039 > 0.0f)
    {

#line 42
        _S2040 = (dot(offset_14, offset_14)) >= (_S2039 * _S2039);

#line 42
    }
    else
    {

#line 42
        _S2040 = false;

#line 42
    }

#line 42
    return _S2040;
}


#line 171 "src/gfx/shaders/brdf.slang"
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

#line 186
    float t_17 = _S2042 * _S2042;
    float a_9 = lerp(25.324499130249023f, 21.547300338745117f, t_17);
    float b_9 = lerp(3.324350118637085f, 3.8298699855804443f, t_17);
    float c_5 = lerp(0.16800999641418457f, 0.19822999835014343f, t_17);
    float d_17 = lerp(-1.2739299535751343f, -1.9775999784469604f, t_17);
    float e_0 = lerp(-4.8596701622009277f, -4.3205399513244629f, t_17);
    bool _S2043 = cosine_17 < 0.5f;

#line 192
    float x_10;

#line 192
    if(_S2043)
    {

#line 192
        x_10 = cosine_17;

#line 192
    }
    else
    {

#line 192
        x_10 = 0.5f;

#line 192
    }
    float l_1 = a_9 / (1.0f + b_9 * pow(x_10, c_5)) + d_17 * x_10 + e_0;
    if(_S2043)
    {

#line 195
        return exp(l_1);
    }

#line 196
    float x1_0 = 1.0f - cosine_17;
    return exp(2.0f * l_1 - (a_9 / (1.0f + b_9 * pow(x1_0, c_5)) + d_17 * x1_0 + e_0));
}

float VisibilitySheen_0(float nDotL_8, float nDotV_7, float roughness_34)
{
    float alpha_10 = SheenAlpha_0(roughness_34);
    return saturate(1.0f / ((1.0f + SheenLambda_0(nDotV_7, alpha_10) + SheenLambda_0(nDotL_8, alpha_10)) * 4.0f * nDotV_7 * nDotL_8));
}


#line 629 "src/gfx/shaders/ocean.h"
float OceanParticlePhase_0(float cosine_18)
{


    float half2_1 = 0.5f * (1.0f - cosine_18);
    float delta_3 = 133.33332824707031f * half2_1;
    float deltaNu_1 = pow(delta_3, -0.29174995422363281f);
    float _S2044 = 1.0f - delta_3;

#line 636
    float _S2045 = -0.29174995422363281f * _S2044;

#line 636
    float _S2046 = 1.0f - deltaNu_1;

    float back_3 = pow(133.33332824707031f, -0.29174995422363281f);
    return (_S2045 - _S2046 + (delta_3 * _S2046 - _S2045) / half2_1) / (12.566370964050293f * _S2044 * _S2044 * deltaNu_1) + (1.0f - back_3) / (6651.798828125f * back_3) * (3.0f * cosine_18 * cosine_18 - 1.0f);
}


#line 815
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


#line 676
float OceanParticlePhaseAt_0(float cosine_20)
{
    float _S2047 = min(cosine_20, cos(0.082199998199939728f));


    float half2_2 = 0.5f * (1.0f - _S2047);
    float delta_4 = 133.33332824707031f * half2_2;
    float deltaNu_2 = pow(delta_4, -0.29174995422363281f);
    float off_1 = 1.0f - delta_4;

#line 684
    float first_18;

    if((abs(off_1)) < 0.019999999552965164f)
    {

#line 686
        first_18 = (0.18843398988246918f - -0.86368715763092041f * off_1 / 6.0f + (0.10331595689058304f + 0.26691675186157227f * off_1 / 6.0f) / half2_2) / (12.566370964050293f * deltaNu_2);

#line 686
    }
    else
    {

        float _S2048 = -0.29174995422363281f * off_1;

#line 690
        float _S2049 = 1.0f - deltaNu_2;

#line 690
        first_18 = (_S2048 - _S2049 + (delta_4 * _S2049 - _S2048) / half2_2) / (12.566370964050293f * off_1 * off_1 * deltaNu_2);

#line 686
    }

#line 691
    float back_4 = pow(133.33332824707031f, -0.29174995422363281f);
    return first_18 + (1.0f - back_4) / (6651.798828125f * back_4) * (3.0f * _S2047 * _S2047 - 1.0f);
}


#line 853
float3 OceanWaterLit_0(float3 pure_3, float3 many_3, float3 normal_97, float3 into_3, float3 view_62, float3 toLight_23, float deviation_0)
{

#line 853
    float shares_1;

#line 853
    float3 sum_12;


    float intoDotL_0 = dot(into_3, toLight_23);
    if(intoDotL_0 <= 0.0f)
    {

#line 858
        return (float3)0.0f;
    }

#line 859
    float3 flat_4 = toLight_23 - intoDotL_0 * into_3;
    float flatLength_1 = length(flat_4);

#line 860
    bool _S2050;
    if(deviation_0 < 9.9999997473787516e-05f)
    {

#line 861
        _S2050 = true;

#line 861
    }
    else
    {

#line 861
        _S2050 = flatLength_1 < 9.9999997473787516e-05f;

#line 861
    }

#line 861
    if(_S2050)
    {

#line 862
        return OceanWaterAngles_0(pure_3, many_3, normal_97, into_3, view_62, toLight_23) * intoDotL_0;
    }

#line 863
    float3 _S2051 = flat_4 / flatLength_1;
    float seenUp_4;
    float3 _S2052 = OceanSeen_0(normal_97, into_3, view_62, seenUp_4);
    float3 _S2053 = (float3)0.0f;

#line 866
    for(;;)
    {

#line 866
        for(;;)
        {

            for(;;)
            {

                float3 facet_2 = normalize(into_3 - -2.8569700717926025f * deviation_0 * _S2051);
                float facetDotL_0 = dot(facet_2, toLight_23);
                if(facetDotL_0 <= 0.0f)
                {

#line 874
                    shares_1 = 0.0f;

#line 874
                    sum_12 = _S2053;
                    break;
                }

#line 876
                float share_23 = 0.011257399804890156f * facetDotL_0 / dot(facet_2, into_3);


                float3 back_5 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_0 * facetDotL_0)) - 0.746268630027771f * facetDotL_0) * facet_2;
                float backUp_0 = dot(back_5, into_3);
                if(backUp_0 <= 0.0f)
                {

#line 881
                    shares_1 = share_23;

#line 881
                    sum_12 = _S2053;
                    break;
                }

#line 883
                float cosine_21 = - dot(back_5, _S2052);
                float particles_1 = OceanParticlePhaseAt_0(cosine_21) / OceanParticlePhase_0(-1.0f);

                float3 _S2054 = share_23 * (2.0f * (particles_1 + pure_3 * (OceanPurePhase_0(cosine_21) / OceanPurePhase_0(-1.0f) - particles_1) + many_3 * (1.0f - cosine_21 * cosine_21))) / (backUp_0 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_0));

#line 886
                shares_1 = share_23;

#line 886
                sum_12 = _S2054;

#line 869
                break;
            }

#line 869
            break;
        }

#line 869
        for(;;)
        {

#line 869
            for(;;)
            {

                float3 facet_3 = normalize(into_3 - -1.3556262254714966f * deviation_0 * _S2051);
                float facetDotL_1 = dot(facet_3, toLight_23);
                if(facetDotL_1 <= 0.0f)
                {

#line 875
                    break;
                }

#line 876
                float share_24 = 0.22207589447498322f * facetDotL_1 / dot(facet_3, into_3);
                float shares_2 = shares_1 + share_24;

                float3 back_6 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_1 * facetDotL_1)) - 0.746268630027771f * facetDotL_1) * facet_3;
                float backUp_1 = dot(back_6, into_3);
                if(backUp_1 <= 0.0f)
                {

#line 881
                    shares_1 = shares_2;
                    break;
                }

#line 883
                float cosine_22 = - dot(back_6, _S2052);
                float particles_2 = OceanParticlePhaseAt_0(cosine_22) / OceanParticlePhase_0(-1.0f);

                float3 sum_13 = sum_12 + share_24 * (2.0f * (particles_2 + pure_3 * (OceanPurePhase_0(cosine_22) / OceanPurePhase_0(-1.0f) - particles_2) + many_3 * (1.0f - cosine_22 * cosine_22))) / (backUp_1 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_1));

#line 886
                shares_1 = shares_2;

#line 886
                sum_12 = sum_13;

#line 869
                break;
            }

#line 869
            break;
        }

#line 869
        for(;;)
        {

#line 869
            for(;;)
            {

                float3 facet_4 = normalize(into_3 - 0.0f * deviation_0 * _S2051);
                float facetDotL_2 = dot(facet_4, toLight_23);
                if(facetDotL_2 <= 0.0f)
                {

#line 875
                    break;
                }

#line 876
                float share_25 = 0.53333330154418945f * facetDotL_2 / dot(facet_4, into_3);
                float shares_3 = shares_1 + share_25;

                float3 back_7 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_2 * facetDotL_2)) - 0.746268630027771f * facetDotL_2) * facet_4;
                float backUp_2 = dot(back_7, into_3);
                if(backUp_2 <= 0.0f)
                {

#line 881
                    shares_1 = shares_3;
                    break;
                }

#line 883
                float cosine_23 = - dot(back_7, _S2052);
                float particles_3 = OceanParticlePhaseAt_0(cosine_23) / OceanParticlePhase_0(-1.0f);

                float3 sum_14 = sum_12 + share_25 * (2.0f * (particles_3 + pure_3 * (OceanPurePhase_0(cosine_23) / OceanPurePhase_0(-1.0f) - particles_3) + many_3 * (1.0f - cosine_23 * cosine_23))) / (backUp_2 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_2));

#line 886
                shares_1 = shares_3;

#line 886
                sum_12 = sum_14;

#line 869
                break;
            }

#line 869
            break;
        }

#line 869
        for(;;)
        {

#line 869
            for(;;)
            {

                float3 facet_5 = normalize(into_3 - 1.3556262254714966f * deviation_0 * _S2051);
                float facetDotL_3 = dot(facet_5, toLight_23);
                if(facetDotL_3 <= 0.0f)
                {

#line 875
                    break;
                }

#line 876
                float share_26 = 0.22207589447498322f * facetDotL_3 / dot(facet_5, into_3);
                float shares_4 = shares_1 + share_26;

                float3 back_8 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_3 * facetDotL_3)) - 0.746268630027771f * facetDotL_3) * facet_5;
                float backUp_3 = dot(back_8, into_3);
                if(backUp_3 <= 0.0f)
                {

#line 881
                    shares_1 = shares_4;
                    break;
                }

#line 883
                float cosine_24 = - dot(back_8, _S2052);
                float particles_4 = OceanParticlePhaseAt_0(cosine_24) / OceanParticlePhase_0(-1.0f);

                float3 sum_15 = sum_12 + share_26 * (2.0f * (particles_4 + pure_3 * (OceanPurePhase_0(cosine_24) / OceanPurePhase_0(-1.0f) - particles_4) + many_3 * (1.0f - cosine_24 * cosine_24))) / (backUp_3 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_3));

#line 886
                shares_1 = shares_4;

#line 886
                sum_12 = sum_15;

#line 869
                break;
            }

#line 869
            break;
        }

#line 869
        for(;;)
        {

#line 869
            for(;;)
            {

                float3 facet_6 = normalize(into_3 - 2.8569700717926025f * deviation_0 * _S2051);
                float facetDotL_4 = dot(facet_6, toLight_23);
                if(facetDotL_4 <= 0.0f)
                {

#line 875
                    break;
                }

#line 876
                float share_27 = 0.011257399804890156f * facetDotL_4 / dot(facet_6, into_3);
                float shares_5 = shares_1 + share_27;

                float3 back_9 = 0.746268630027771f * toLight_23 + (sqrt(1.0f - 0.55691689252853394f * (1.0f - facetDotL_4 * facetDotL_4)) - 0.746268630027771f * facetDotL_4) * facet_6;
                float backUp_4 = dot(back_9, into_3);
                if(backUp_4 <= 0.0f)
                {

#line 881
                    shares_1 = shares_5;
                    break;
                }

#line 883
                float cosine_25 = - dot(back_9, _S2052);
                float particles_5 = OceanParticlePhaseAt_0(cosine_25) / OceanParticlePhase_0(-1.0f);

                float3 sum_16 = sum_12 + share_27 * (2.0f * (particles_5 + pure_3 * (OceanPurePhase_0(cosine_25) / OceanPurePhase_0(-1.0f) - particles_5) + many_3 * (1.0f - cosine_25 * cosine_25))) / (backUp_4 + seenUp_4) * (1.0f - OceanFresnelIn_0(facetDotL_4));

#line 886
                shares_1 = shares_5;

#line 886
                sum_12 = sum_16;

#line 869
                break;
            }

#line 869
            break;
        }

#line 869
        break;
    }

#line 889
    return sum_12 * (intoDotL_0 / (shares_1 * 0.97888815402984619f));
}


#line 607 "src/gfx/shaders/ocean.slang"
struct OceanSmooth_0
{
    float3 normal_98;
    float3 covariance_16;
};


#line 181 "src/gfx/shaders/shading.slang"
OceanSmooth_0 OceanSmoothAt_0(uint _S2055, int _S2056, float2 _S2057, float _S2058)
{

#line 181
    float4 _S2059;

#line 181
    float4 slopes_16;

#line 181
    float dxz_15;

#line 181
    float3 _S2060;

#line 181
    float3 _S2061;

#line 181
    float3 _S2062;

#line 181
    float3 _S2063;

#line 616 "src/gfx/shaders/ocean.slang"
    float4 _S2064 = (float4)0.0f;

#line 616
    OceanWaves_0 _S2065 = gSetModelInstances_gOceanData_0[_S2055][_S2056].waves_0;

    float2 wind_3 = gSetModelInstances_gOceanData_0[_S2055][_S2056].waves_0.wind_0.xy;
    OceanSmooth_0 smooth_1;

#line 619
    float4 _S2066 = gSetModelInstances_gOceanData_0[_S2055][_S2056].surface_0;
    float _S2067 = gSetModelInstances_gOceanData_0[_S2055][_S2056].surface_0.z;

#line 620
    float _S2068 = gSetModelInstances_gOceanData_0[_S2055][_S2056].surface_0.w;
    float _S2069 = wind_3.x;

#line 621
    float _S2070 = wind_3.y;

#line 620
    smooth_1.covariance_16 = 0.5f * _S2067 * (1.0f - _S2068) * float3(1.0f, 1.0f, 0.0f) + _S2067 * _S2068 * float3(_S2069 * _S2069, _S2070 * _S2070, _S2069 * _S2070);

#line 620
    for(;;)
    {

#line 620
        for(;;)
        {

            for(;;)
            {

#line 623
                _S2059 = _S2065.cascadeSizes_0;


                if(_S2058 >= (_S2065.cascadeSizes_0[0U]))
                {
                    smooth_1.covariance_16 = smooth_1.covariance_16 + gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], (float2)0.5f, log2(256.0f)).xyz;

#line 628
                    slopes_16 = _S2064;

#line 628
                    dxz_15 = 0.0f;
                    break;
                }
                float texelsWide_0 = _S2058 * 256.0f / _S2065.cascadeSizes_0[0U];
                float _S2071 = max(log2(texelsWide_0), 0.0f);
                float _S2072 = saturate(texelsWide_0 - 1.0f);
                OceanTiles_0 _S2073 = OceanTilesAt_0(_S2057, 0U, _S2065.cascadeSizes_0[0U]);

#line 634
                for(;;)
                {

#line 634
                    for(;;)
                    {
                        for(;;)
                        {

#line 636
                            _S2060 = _S2073.weights_0;


                            if((_S2073.weights_0[0U]) <= 0.0f)
                            {

#line 639
                                slopes_16 = _S2064;

#line 639
                                dxz_15 = 0.0f;
                                break;
                            }

#line 641
                            float2 uv_11 = _S2057 / _S2065.cascadeSizes_0[0U] + _S2073.offsets_0[0U];
                            float4 copySlopes_0 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S2071);
                            float4 moments_3 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_11, _S2071);
                            float4 _S2074 = _S2073.weights_0[0U] * copySlopes_0;
                            float _S2075 = _S2073.weights_0[0U] * moments_3.w;

                            float _S2076 = copySlopes_0.x;

#line 647
                            float _S2077 = copySlopes_0.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2073.weights_0[0U] * _S2073.weights_0[0U] * _S2072 * float3(max(moments_3.x - _S2076 * _S2076, 0.0f), max(moments_3.y - _S2077 * _S2077, 0.0f), moments_3.z - _S2076 * _S2077);

#line 646
                            slopes_16 = _S2074;

#line 646
                            dxz_15 = _S2075;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2078 = _S2060;


                            if((_S2060[1U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_12 = _S2057 / _S2065.cascadeSizes_0[0U] + _S2073.offsets_0[1U];
                            float4 copySlopes_1 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S2071);
                            float4 moments_4 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_12, _S2071);
                            float4 slopes_17 = slopes_16 + _S2078[1U] * copySlopes_1;
                            float dxz_16 = dxz_15 + _S2078[1U] * moments_4.w;

                            float _S2079 = copySlopes_1.x;

#line 647
                            float _S2080 = copySlopes_1.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2078[1U] * _S2078[1U] * _S2072 * float3(max(moments_4.x - _S2079 * _S2079, 0.0f), max(moments_4.y - _S2080 * _S2080, 0.0f), moments_4.z - _S2079 * _S2080);

#line 646
                            slopes_16 = slopes_17;

#line 646
                            dxz_15 = dxz_16;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2081 = _S2060;


                            if((_S2060[2U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_13 = _S2057 / _S2065.cascadeSizes_0[0U] + _S2073.offsets_0[2U];
                            float4 copySlopes_2 = gSetGlobalTextures_gTextures_0[134U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S2071);
                            float4 moments_5 = gSetGlobalTextures_gTextures_0[138U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_13, _S2071);
                            float4 slopes_18 = slopes_16 + _S2081[2U] * copySlopes_2;
                            float dxz_17 = dxz_15 + _S2081[2U] * moments_5.w;

                            float _S2082 = copySlopes_2.x;

#line 647
                            float _S2083 = copySlopes_2.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2081[2U] * _S2081[2U] * _S2072 * float3(max(moments_5.x - _S2082 * _S2082, 0.0f), max(moments_5.y - _S2083 * _S2083, 0.0f), moments_5.z - _S2082 * _S2083);

#line 646
                            slopes_16 = slopes_18;

#line 646
                            dxz_15 = dxz_17;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    break;
                }

#line 623
                break;
            }

#line 623
            break;
        }

#line 623
        for(;;)
        {

#line 623
            for(;;)
            {

#line 623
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

#line 634
                for(;;)
                {

#line 634
                    for(;;)
                    {
                        for(;;)
                        {

#line 636
                            _S2061 = _S2087.weights_0;


                            if((_S2087.weights_0[0U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_14 = _S2057 / _S2084[1U] + _S2087.offsets_0[0U];
                            float4 copySlopes_3 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S2085);
                            float4 moments_6 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_14, _S2085);
                            float4 slopes_19 = slopes_16 + _S2087.weights_0[0U] * copySlopes_3;
                            float dxz_18 = dxz_15 + _S2087.weights_0[0U] * moments_6.w;

                            float _S2088 = copySlopes_3.x;

#line 647
                            float _S2089 = copySlopes_3.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2087.weights_0[0U] * _S2087.weights_0[0U] * _S2086 * float3(max(moments_6.x - _S2088 * _S2088, 0.0f), max(moments_6.y - _S2089 * _S2089, 0.0f), moments_6.z - _S2088 * _S2089);

#line 646
                            slopes_16 = slopes_19;

#line 646
                            dxz_15 = dxz_18;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2090 = _S2061;


                            if((_S2061[1U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_15 = _S2057 / _S2084[1U] + _S2087.offsets_0[1U];
                            float4 copySlopes_4 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S2085);
                            float4 moments_7 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_15, _S2085);
                            float4 slopes_20 = slopes_16 + _S2090[1U] * copySlopes_4;
                            float dxz_19 = dxz_15 + _S2090[1U] * moments_7.w;

                            float _S2091 = copySlopes_4.x;

#line 647
                            float _S2092 = copySlopes_4.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2090[1U] * _S2090[1U] * _S2086 * float3(max(moments_7.x - _S2091 * _S2091, 0.0f), max(moments_7.y - _S2092 * _S2092, 0.0f), moments_7.z - _S2091 * _S2092);

#line 646
                            slopes_16 = slopes_20;

#line 646
                            dxz_15 = dxz_19;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2093 = _S2061;


                            if((_S2061[2U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_16 = _S2057 / _S2084[1U] + _S2087.offsets_0[2U];
                            float4 copySlopes_5 = gSetGlobalTextures_gTextures_0[135U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S2085);
                            float4 moments_8 = gSetGlobalTextures_gTextures_0[139U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_16, _S2085);
                            float4 slopes_21 = slopes_16 + _S2093[2U] * copySlopes_5;
                            float dxz_20 = dxz_15 + _S2093[2U] * moments_8.w;

                            float _S2094 = copySlopes_5.x;

#line 647
                            float _S2095 = copySlopes_5.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2093[2U] * _S2093[2U] * _S2086 * float3(max(moments_8.x - _S2094 * _S2094, 0.0f), max(moments_8.y - _S2095 * _S2095, 0.0f), moments_8.z - _S2094 * _S2095);

#line 646
                            slopes_16 = slopes_21;

#line 646
                            dxz_15 = dxz_20;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    break;
                }

#line 623
                break;
            }

#line 623
            break;
        }

#line 623
        for(;;)
        {

#line 623
            for(;;)
            {

#line 623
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

#line 634
                for(;;)
                {

#line 634
                    for(;;)
                    {
                        for(;;)
                        {

#line 636
                            _S2062 = _S2099.weights_0;


                            if((_S2099.weights_0[0U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_17 = _S2057 / _S2096[2U] + _S2099.offsets_0[0U];
                            float4 copySlopes_6 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S2097);
                            float4 moments_9 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_17, _S2097);
                            float4 slopes_22 = slopes_16 + _S2099.weights_0[0U] * copySlopes_6;
                            float dxz_21 = dxz_15 + _S2099.weights_0[0U] * moments_9.w;

                            float _S2100 = copySlopes_6.x;

#line 647
                            float _S2101 = copySlopes_6.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2099.weights_0[0U] * _S2099.weights_0[0U] * _S2098 * float3(max(moments_9.x - _S2100 * _S2100, 0.0f), max(moments_9.y - _S2101 * _S2101, 0.0f), moments_9.z - _S2100 * _S2101);

#line 646
                            slopes_16 = slopes_22;

#line 646
                            dxz_15 = dxz_21;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2102 = _S2062;


                            if((_S2062[1U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_18 = _S2057 / _S2096[2U] + _S2099.offsets_0[1U];
                            float4 copySlopes_7 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S2097);
                            float4 moments_10 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_18, _S2097);
                            float4 slopes_23 = slopes_16 + _S2102[1U] * copySlopes_7;
                            float dxz_22 = dxz_15 + _S2102[1U] * moments_10.w;

                            float _S2103 = copySlopes_7.x;

#line 647
                            float _S2104 = copySlopes_7.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2102[1U] * _S2102[1U] * _S2098 * float3(max(moments_10.x - _S2103 * _S2103, 0.0f), max(moments_10.y - _S2104 * _S2104, 0.0f), moments_10.z - _S2103 * _S2104);

#line 646
                            slopes_16 = slopes_23;

#line 646
                            dxz_15 = dxz_22;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2105 = _S2062;


                            if((_S2062[2U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_19 = _S2057 / _S2096[2U] + _S2099.offsets_0[2U];
                            float4 copySlopes_8 = gSetGlobalTextures_gTextures_0[136U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S2097);
                            float4 moments_11 = gSetGlobalTextures_gTextures_0[140U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_19, _S2097);
                            float4 slopes_24 = slopes_16 + _S2105[2U] * copySlopes_8;
                            float dxz_23 = dxz_15 + _S2105[2U] * moments_11.w;

                            float _S2106 = copySlopes_8.x;

#line 647
                            float _S2107 = copySlopes_8.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2105[2U] * _S2105[2U] * _S2098 * float3(max(moments_11.x - _S2106 * _S2106, 0.0f), max(moments_11.y - _S2107 * _S2107, 0.0f), moments_11.z - _S2106 * _S2107);

#line 646
                            slopes_16 = slopes_24;

#line 646
                            dxz_15 = dxz_23;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    break;
                }

#line 623
                break;
            }

#line 623
            break;
        }

#line 623
        for(;;)
        {

#line 623
            for(;;)
            {

#line 623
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

#line 634
                for(;;)
                {

#line 634
                    for(;;)
                    {
                        for(;;)
                        {

#line 636
                            _S2063 = _S2111.weights_0;


                            if((_S2111.weights_0[0U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_20 = _S2057 / _S2108[3U] + _S2111.offsets_0[0U];
                            float4 copySlopes_9 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2109);
                            float4 moments_12 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_20, _S2109);
                            float4 slopes_25 = slopes_16 + _S2111.weights_0[0U] * copySlopes_9;
                            float dxz_24 = dxz_15 + _S2111.weights_0[0U] * moments_12.w;

                            float _S2112 = copySlopes_9.x;

#line 647
                            float _S2113 = copySlopes_9.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2111.weights_0[0U] * _S2111.weights_0[0U] * _S2110 * float3(max(moments_12.x - _S2112 * _S2112, 0.0f), max(moments_12.y - _S2113 * _S2113, 0.0f), moments_12.z - _S2112 * _S2113);

#line 646
                            slopes_16 = slopes_25;

#line 646
                            dxz_15 = dxz_24;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2114 = _S2063;


                            if((_S2063[1U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_21 = _S2057 / _S2108[3U] + _S2111.offsets_0[1U];
                            float4 copySlopes_10 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2109);
                            float4 moments_13 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_21, _S2109);
                            float4 slopes_26 = slopes_16 + _S2114[1U] * copySlopes_10;
                            float dxz_25 = dxz_15 + _S2114[1U] * moments_13.w;

                            float _S2115 = copySlopes_10.x;

#line 647
                            float _S2116 = copySlopes_10.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2114[1U] * _S2114[1U] * _S2110 * float3(max(moments_13.x - _S2115 * _S2115, 0.0f), max(moments_13.y - _S2116 * _S2116, 0.0f), moments_13.z - _S2115 * _S2116);

#line 646
                            slopes_16 = slopes_26;

#line 646
                            dxz_15 = dxz_25;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    for(;;)
                    {

#line 636
                        for(;;)
                        {

#line 636
                            float3 _S2117 = _S2063;


                            if((_S2063[2U]) <= 0.0f)
                            {

#line 640
                                break;
                            }

#line 641
                            float2 uv_22 = _S2057 / _S2108[3U] + _S2111.offsets_0[2U];
                            float4 copySlopes_11 = gSetGlobalTextures_gTextures_0[137U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2109);
                            float4 moments_14 = gSetGlobalTextures_gTextures_0[141U].SampleLevel(gSetGlobalSamplers_gSamplers_0[2U], uv_22, _S2109);
                            float4 slopes_27 = slopes_16 + _S2117[2U] * copySlopes_11;
                            float dxz_26 = dxz_15 + _S2117[2U] * moments_14.w;

                            float _S2118 = copySlopes_11.x;

#line 647
                            float _S2119 = copySlopes_11.y;

#line 646
                            smooth_1.covariance_16 = smooth_1.covariance_16 + _S2117[2U] * _S2117[2U] * _S2110 * float3(max(moments_14.x - _S2118 * _S2118, 0.0f), max(moments_14.y - _S2119 * _S2119, 0.0f), moments_14.z - _S2118 * _S2119);

#line 646
                            slopes_16 = slopes_27;

#line 646
                            dxz_15 = dxz_26;

#line 636
                            break;
                        }

#line 636
                        break;
                    }

#line 636
                    break;
                }

#line 623
                break;
            }

#line 623
            break;
        }

#line 623
        break;
    }

#line 650
    smooth_1.normal_98 = OceanSurfaceNormal_0(slopes_16, dxz_15, _S2057, _S2066.y);
    return smooth_1;
}


#line 161 "src/gfx/shaders/shading.slang"
float3 OceanWaterLight_1(Surface_0 surface_22, float3 view_63, float3 toLight_24, bool distant_0)
{

    float upDotL_1 = dot(surface_22.seaUp_0, toLight_24);
    uint _S2120 = gPushConstants_0.frameIndex_0;

#line 165
    StructuredBuffer<OceanData_0 > _S2121 = gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0];


    float3 seenNormal_0 = OceanSeenNormal_0(surface_22, view_63);

#line 168
    bool _S2122;
    if(distant_0)
    {

#line 169
        _S2122 = upDotL_1 > 0.0f;

#line 169
    }
    else
    {

#line 169
        _S2122 = false;

#line 169
    }

#line 169
    float3 into_4;

#line 169
    float deviation_1;

#line 169
    if(_S2122)
    {



        float seenUp_5;
        float3 seen_27 = OceanSeen_0(seenNormal_0, surface_22.seaUp_0, view_63, seenUp_5);
        float underL_1 = sqrt(1.0f - 0.55691689252853394f * (1.0f - upDotL_1 * upDotL_1));

        float _S2123 = _S2121[int(0)].water_0.w;

#line 178
        float3 along_9 = _S2123 / (underL_1 + seenUp_5) * (seenUp_5 * (0.746268630027771f * toLight_24 + (underL_1 - 0.746268630027771f * upDotL_1) * surface_22.seaUp_0) - underL_1 * seen_27);
        float3 along_10 = along_9 - dot(along_9, surface_22.seaUp_0) * surface_22.seaUp_0;

#line 179
        OceanSmooth_0 _S2124 = OceanSmoothAt_0(_S2120, int(0), surface_22.seaPlace_0 + along_10.xz, max(max(2.0f * length(along_10), 0.5f * _S2123), surface_22.seaWide_0));

#line 184
        float2 _S2125 = (toLight_24 - dot(_S2124.normal_98, toLight_24) * _S2124.normal_98).xz;

#line 184
        float2 azimuth_0 = _S2125 / max(length(_S2125), 9.99999997475242708e-07f);
        float _S2126 = azimuth_0.x;

#line 185
        float _S2127 = azimuth_0.y;

#line 185
        float _S2128 = sqrt(max(_S2124.covariance_16.x * _S2126 * _S2126 + _S2124.covariance_16.y * _S2127 * _S2127 + 2.0f * _S2124.covariance_16.z * _S2126 * _S2127, 0.0f));

#line 185
        into_4 = _S2124.normal_98;

#line 185
        deviation_1 = _S2128;

#line 169
    }
    else
    {

#line 169
        into_4 = surface_22.seaUp_0;

#line 169
        deviation_1 = 0.0f;

#line 169
    }

#line 187
    return surface_22.sea_3 * surface_22.diffuseColor_0 / 3.1415927410125732f * OceanWaterLit_0(_S2121[int(0)].waterPure_0.xyz, _S2121[int(0)].waterMany_0.xyz, seenNormal_0, into_4, view_63, toLight_24, deviation_1);
}




float3 OceanFoamLight_0(Surface_0 surface_23, float3 toLight_25, float nDotL_9)
{
    return surface_23.seaFoam_0 * (1.0f - surface_23.sea_3) * surface_23.diffuseColor_0 / 3.1415927410125732f * (saturate(dot(surface_23.seaUp_0, toLight_25)) - saturate(nDotL_9));
}


#line 354
static float3 gShadingBeam_0 = (float3)0.0f;


#line 355
static float3 gShadingFocused_0 = (float3)0.0f;


#line 447 "src/gfx/shaders/fragment.slang"
float3 EnvironmentSheenRadiance_0(int _S2129, float3 _S2130, float _S2131)
{

#line 653 "src/gfx/shaders/ibl.slang"
    return gSetGlobalTextures_gTextures_0[14U].SampleLevel(gSetGlobalSamplers_gSamplers_0[gSetModelInstances_gEnvironment_0[_S2129].samplerId_1], EnvironmentCoordinates_0(EnvironmentDirection_0(_S2130)), _S2131 * (gSetModelInstances_gEnvironment_0[_S2129].sheenLevelCount_0 - 1.0f)).xyz * gPushConstants_0.environmentIntensity_0;
}


#line 362 "src/gfx/shaders/shading.slang"
float3 Shade_0(Surface_0 surface_24, float3 view_64, float3 position_112, float4 tracedBase_0, float4 tracedCoat_0)
{

#line 362
    Surface_0 _S2132 = surface_24;

    float3 normal_99 = _S2132.normal_29;
    float roughness_35 = _S2132.roughness_11;

    float _S2133 = max(dot(_S2132.normal_29, view_64), 9.9999997473787516e-05f);

    float3 environmentSpecular_0 = EnvironmentSpecular_0(surface_24, view_64);
    SurfaceUnderSpecular_0(_S2132, environmentSpecular_0);

    float3 reflectionNormal_1 = ReflectionNormal_0(_S2132, view_64);
    float3 _S2134 = - view_64;

#line 373
    float3 reflected_3 = DominantDirection_0(reflectionNormal_1, reflect(_S2134, reflectionNormal_1), roughness_35);


    float3 _S2135 = 2.0f * _S2133 * normal_99 - view_64;

#line 376
    float3 _S2136 = EnvironmentRadiance_1(int(0), reflected_3, roughness_35);

#line 376
    float3 environmentRadiance_0;

    if((_S2132.retroreflection_1) > 0.0f)
    {

#line 378
        environmentRadiance_0 = lerp(_S2136, EnvironmentRadiance_1(int(0), DominantDirection_0(reflectionNormal_1, view_64, roughness_35), roughness_35), (float3)_S2132.retroreflection_1);

#line 378
    }
    else
    {

#line 378
        environmentRadiance_0 = _S2136;

#line 378
    }

#line 386
    float3 fogLight_6;
    float3 fogTransmittance_5;

#line 387
    FogToSkyFrom_0(gPushConstants_0.frameIndex_0, int(0), reflected_3, position_112, roughness_35, fogLight_6, fogTransmittance_5);

    float3 _S2137 = environmentRadiance_0 * fogTransmittance_5 + fogLight_6;



    float3 water_5;

#line 393
    bool _S2138 = EnvironmentUnderWater_0(int(0), position_112, reflected_3, water_5);
    if(_S2138)
    {

#line 394
        environmentRadiance_0 = water_5;

#line 394
    }
    else
    {

#line 394
        environmentRadiance_0 = _S2137;

#line 394
    }

#line 401
    uint debugView_4 = DebugView_0();
    if((DebugViewGi_0(debugView_4)) != 0U)
    {
        float3 debug_4 = GiIrradiance_0(position_112, normal_99, GiDebug_0(), view_64);
        if((debug_4.x) >= 0.0f)
        {

#line 405
            environmentRadiance_0 = debug_4;

#line 405
        }
        else
        {

#line 405
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);

#line 405
        }

#line 405
        return environmentRadiance_0;
    }


    float4 near_3 = GiNearAtFragment_0();


    if(debugView_4 == 38U)
    {

#line 413
        float _S2139 = near_3.w;

#line 413
        if(_S2139 > 0.0f)
        {

#line 413
            environmentRadiance_0 = near_3.xyz / _S2139;

#line 413
        }
        else
        {

#line 413
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);

#line 413
        }

#line 413
        return environmentRadiance_0;
    }

#line 423
    float _S2140 = near_3.w;

#line 423
    bool _S2141 = _S2140 >= 0.0f;

#line 423
    bool gather_2;

#line 423
    if(_S2141)
    {

#line 423
        gather_2 = (gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearGather_0) != 0U;

#line 423
    }
    else
    {

#line 423
        gather_2 = false;

#line 423
    }

#line 423
    float gatherShare_0;
    if(gather_2)
    {

#line 424
        gatherShare_0 = smoothstep(0.019999999552965164f, 0.10000000149011612f, _S2140);

#line 424
    }
    else
    {

#line 424
        gatherShare_0 = 0.0f;

#line 424
    }
    bool gathered_1 = gatherShare_0 >= 1.0f;
    bool giMoving_0 = false;
    float4 _S2142 = (float4)0.0f;

#line 427
    GiSample_0 gi_45;

#line 427
    gi_45.r_6 = _S2142;

#line 427
    gi_45.g_1 = _S2142;

#line 427
    gi_45.b_2 = _S2142;

#line 427
    gi_45.z_0 = _S2142;

#line 427
    gi_45.last_4 = _S2142;

#line 427
    gi_45.valid_1 = false;

#line 427
    gi_45.inside_0 = false;

#line 427
    gi_45.held_0 = 0.0f;
    gi_45.inside_0 = true;
    gi_45.held_0 = 1.0f;

#line 429
    bool highlights_2;
    if(!gathered_1)
    {

#line 431
        GiSeen_0 _S2143 = GiSeenFragment_0();

#line 431
        if(_S2140 < 0.0f)
        {

#line 431
            highlights_2 = true;

#line 431
        }
        else
        {

#line 431
            highlights_2 = gather_2;

#line 431
        }

#line 431
        GiSample_0 _S2144 = GiSampleSurface_0(position_112, normal_99, view_64, _S2143, highlights_2, giMoving_0, true);

#line 431
        gi_45 = _S2144;

#line 430
    }

#line 430
    float giTrust_1;



    if(gather_2)
    {

#line 434
        if(gi_45.valid_1)
        {

#line 434
            giTrust_1 = 1.0f - gatherShare_0;

#line 434
        }
        else
        {

#line 434
            giTrust_1 = 0.0f;

#line 434
        }

#line 434
    }
    else
    {

#line 434
        if(_S2141)
        {

#line 434
            giTrust_1 = GiLookupTrust_1(gi_45, giMoving_0);

#line 434
        }
        else
        {

#line 434
            giTrust_1 = 1.0f;

#line 434
        }

#line 434
    }

#line 434
    float3 indirect_7;

#line 434
    float tracedShare_1;


    if(gi_45.valid_1)
    {

#line 437
        indirect_7 = GiEvaluate_0(gi_45, normal_99);

#line 437
    }
    else
    {

#line 437
        if(gi_45.inside_0)
        {

#line 437
            tracedShare_1 = 0.0f;

#line 437
        }
        else
        {

#line 437
            tracedShare_1 = -1.0f;

#line 437
        }

#line 437
        indirect_7 = (float3)tracedShare_1;

#line 437
    }


    if(gi_45.inside_0)
    {

#line 440
        highlights_2 = (gi_45.held_0) < 1.0f;

#line 440
    }
    else
    {

#line 440
        highlights_2 = false;

#line 440
    }

#line 440
    if(highlights_2)
    {

#line 440
        indirect_7 = lerp(EnvironmentIrradiance_0(int(0), normal_99, position_112.y), indirect_7, (float3)gi_45.held_0);

#line 440
    }

#line 440
    float3 diffuseEnvironment_0;

    if(gather_2)
    {

#line 442
        uint show_1 = gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0;


        float3 light_57 = near_3.xyz / max(_S2140, 0.0010000000474974513f);

#line 450
        if((gSetModelInstances_gGi_0[gPushConstants_0.frameIndex_0][int(0)].nearShow_0) == 0U)
        {

#line 450
            float3 _S2145 = EnvironmentIrradiance_0(int(0), normal_99, position_112.y);
            if(gathered_1)
            {

#line 451
                tracedShare_1 = GiHeld_0(position_112);

#line 451
            }
            else
            {

#line 451
                tracedShare_1 = gi_45.held_0;

#line 451
            }

#line 451
            diffuseEnvironment_0 = lerp(_S2145, light_57, (float3)tracedShare_1);

#line 450
        }
        else
        {

#line 450
            diffuseEnvironment_0 = light_57;

#line 450
        }


        if(show_1 == 2U)
        {

#line 453
            indirect_7 = (float3)pow(saturate(_S2140), 2.2000000476837158f);

#line 453
        }
        else
        {
            if(show_1 == 1U)
            {

#line 456
                gather_2 = true;

#line 456
            }
            else
            {

#line 456
                gather_2 = !gi_45.valid_1;

#line 456
            }

#line 456
            if(gather_2)
            {

#line 456
                indirect_7 = diffuseEnvironment_0;

#line 456
            }
            else
            {

#line 456
                indirect_7 = lerp(indirect_7, diffuseEnvironment_0, (float3)gatherShare_0);

#line 456
            }

#line 453
        }

#line 442
    }
    else
    {

#line 442
        indirect_7 = GiNearIrradiance_0(near_3, indirect_7, giTrust_1);

#line 442
    }

#line 464
    float3 emitted_4 = EmitterIrradiance_0();
    if(debugView_4 == 34U)
    {

#line 465
        gather_2 = true;

#line 465
    }
    else
    {

#line 465
        gather_2 = debugView_4 == 35U;

#line 465
    }

#line 465
    if(gather_2)
    {

#line 465
        gather_2 = true;

#line 465
    }
    else
    {

#line 465
        gather_2 = debugView_4 == 36U;

#line 465
    }

#line 465
    if(gather_2)
    {

#line 466
        if((emitted_4.x) >= 0.0f)
        {

#line 466
            environmentRadiance_0 = emitted_4;

#line 466
        }
        else
        {

#line 466
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);

#line 466
        }

#line 466
        return environmentRadiance_0;
    }

    if(debugView_4 == 14U)
    {

#line 470
        if((indirect_7.x) >= 0.0f)
        {

#line 470
            environmentRadiance_0 = indirect_7;

#line 470
        }
        else
        {

#line 470
            environmentRadiance_0 = EnvironmentIrradiance_0(int(0), normal_99, position_112.y);

#line 470
        }

#line 470
        return environmentRadiance_0;
    }

#line 477
    bool _S2146 = (indirect_7.x) >= 0.0f;

#line 477
    if(_S2146)
    {

#line 477
        float3 _S2147 = EnvironmentIrradiance_0(int(0), normal_99, position_112.y);

#line 477
        environmentRadiance_0 = ReflectionPredictedFrom_0(environmentRadiance_0, ReflectionPredictedIndirect_0(gi_45, indirect_7, saturate(Luminance_0(indirect_7) / max(Luminance_0(_S2147), 9.9999997473787516e-05f)), giTrust_1, ReflectionIndirectShare_0(roughness_35, EnvironmentSeenWhole_0(indirect_7, _S2147)), reflected_3));

#line 477
    }

#line 501
    bool _S2148 = TracedReflectionsOn_0();

#line 501
    bool coatShown_0;

#line 501
    float untraced_0;

#line 501
    float unshadowed_1;

#line 501
    float coatGlossyShare_0;

#line 501
    if(_S2148)
    {
        float strength_5 = Luminance_0(environmentSpecular_0) * _S2132.occlusion_1;
        if(TracedGlossyHere_0())
        {
            bool _S2149 = debugView_4 == 0U;

#line 506
            if(_S2149)
            {

#line 506
                gather_2 = true;

#line 506
            }
            else
            {

#line 506
                gather_2 = debugView_4 == 13U;

#line 506
            }

#line 506
            if(gather_2)
            {

#line 506
                gather_2 = true;

#line 506
            }
            else
            {

#line 506
                gather_2 = debugView_4 == 15U;

#line 506
            }

#line 506
            if(gather_2)
            {

#line 506
                highlights_2 = true;

#line 506
            }
            else
            {

#line 506
                highlights_2 = debugView_4 == 37U;

#line 506
            }

            if(highlights_2)
            {

#line 508
                tracedShare_1 = TracedGlossyShare_0(roughness_35, strength_5);

#line 508
            }
            else
            {

#line 508
                tracedShare_1 = 0.0f;

#line 508
            }

#line 518
            float coatStrength_1 = 0.0f;

            if((_S2132.clearcoat_1) > 0.0f)
            {

#line 521
                float3 _S2150 = ClearcoatReflected_0(_S2132, view_64, coatStrength_1);

#line 520
            }

            if(_S2149)
            {

#line 522
                gather_2 = true;

#line 522
            }
            else
            {

#line 522
                gather_2 = debugView_4 == 13U;

#line 522
            }

#line 522
            if(gather_2)
            {

#line 522
                coatShown_0 = true;

#line 522
            }
            else
            {

#line 522
                coatShown_0 = debugView_4 == 37U;

#line 522
            }
            if(coatShown_0)
            {

#line 523
                gather_2 = (_S2132.clearcoat_1) > 0.0f;

#line 523
            }
            else
            {

#line 523
                gather_2 = false;

#line 523
            }

#line 523
            if(gather_2)
            {

#line 523
                untraced_0 = TracedGlossyShare_0(_S2132.clearcoatRoughness_0, coatStrength_1);

#line 523
            }
            else
            {

#line 523
                untraced_0 = 0.0f;

#line 523
            }



            if((_S2132.clearcoatRoughness_0) > 0.15000000596046448f)
            {

#line 527
                gather_2 = true;

#line 527
            }
            else
            {

#line 527
                gather_2 = (ReflectionStride_0()) > 1U;

#line 527
            }

#line 527
            bool coat_1;

#line 527
            if(gather_2)
            {

#line 527
                coat_1 = (untraced_0 * coatStrength_1) > (tracedShare_1 * strength_5);

#line 527
            }
            else
            {

#line 527
                coat_1 = false;

#line 527
            }
            if(coat_1)
            {

#line 528
                unshadowed_1 = untraced_0;

#line 528
            }
            else
            {

#line 528
                unshadowed_1 = tracedShare_1;

#line 528
            }
            if(unshadowed_1 > 0.0f)
            {

#line 547
                if(coat_1)
                {

#line 547
                    tracedShare_1 = 0.0f;

#line 547
                    coatGlossyShare_0 = untraced_0;

#line 547
                }
                else
                {

#line 554
                    float3 environmentRadiance_1 = environmentRadiance_0 * (1.0f - tracedShare_1);

#line 554
                    coatGlossyShare_0 = 0.0f;

#line 554
                    environmentRadiance_0 = environmentRadiance_1;

#line 547
                }

#line 529
            }
            else
            {

#line 529
                coatGlossyShare_0 = 0.0f;

#line 529
            }

#line 504
        }
        else
        {

#line 560
            float tracedShare_2 = TracedShare_1(roughness_35, strength_5);
            if((tracedBase_0.w) > 0.0f)
            {

#line 562
                float3 _S2151 = lerp(environmentRadiance_0, tracedBase_0.xyz, (float3)tracedShare_2);

#line 562
                tracedShare_1 = tracedShare_2;

#line 562
                environmentRadiance_0 = _S2151;

#line 561
            }
            else
            {

#line 561
                tracedShare_1 = 0.0f;

#line 561
            }

#line 561
            coatGlossyShare_0 = 0.0f;

#line 504
        }

#line 501
    }
    else
    {

#line 501
        tracedShare_1 = 0.0f;

#line 501
        coatGlossyShare_0 = 0.0f;

#line 501
    }

#line 567
    if(debugView_4 == 37U)
    {

#line 568
        if(tracedShare_1 > 0.0f)
        {

#line 568
            gather_2 = true;

#line 568
        }
        else
        {

#line 568
            gather_2 = coatGlossyShare_0 > 0.0f;

#line 568
        }

#line 568
        if(gather_2)
        {

#line 568
            if(TracedGlossyHere_0())
            {

#line 568
                environmentRadiance_0 = (float3)0.0f;

#line 568
            }

#line 568
        }
        else
        {

#line 568
            environmentRadiance_0 = float3(1.0f, 0.0f, 1.0f);

#line 568
        }

#line 568
        return environmentRadiance_0;
    }

#line 569
    if(debugView_4 == 15U)
    {

#line 570
        return _S2132.occlusion_1 * environmentSpecular_0 * environmentRadiance_0;
    }

#line 571
    float3 _S2152 = _S2132.diffuseColor_0;

#line 571
    if(_S2146)
    {
    }
    else
    {

#line 571
        indirect_7 = EnvironmentIrradiance_0(int(0), normal_99, position_112.y);

#line 571
    }

#line 571
    float3 diffuseEnvironment_1 = _S2152 * indirect_7;


    if((_S2132.sea_3) > 0.0f)
    {

#line 574
        diffuseEnvironment_0 = diffuseEnvironment_1 * (1.0f - _S2132.sea_3 + _S2132.sea_3 * OceanWaterSky_0(gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterPure_0.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].waterMany_0.xyz, OceanSeenNormal_0(_S2132, view_64), _S2132.seaUp_0, view_64));

#line 574
    }
    else
    {

#line 574
        diffuseEnvironment_0 = diffuseEnvironment_1;

#line 574
    }

#line 579
    if((_S2132.diffuseTransmission_1) > 0.0f)
    {


        float3 _S2153 = - normal_99;

#line 583
        float3 behind_5 = GiIrradiance_0(position_112, _S2153, 0U, (float3)0.0f);


        float3 _S2154 = _S2132.diffuseTransmissionColor_0;

#line 586
        if((behind_5.x) >= 0.0f)
        {

#line 586
            indirect_7 = behind_5;

#line 586
        }
        else
        {

#line 586
            indirect_7 = EnvironmentIrradiance_0(int(0), _S2153, position_112.y);

#line 586
        }

#line 586
        diffuseEnvironment_0 = lerp(diffuseEnvironment_0, _S2154 * indirect_7, (float3)_S2132.diffuseTransmission_1);

#line 579
    }

#line 591
    float3 result_26 = _S2132.occlusion_1 * (diffuseEnvironment_0 + environmentSpecular_0 * environmentRadiance_0) + _S2132.transmitted_0 * (1.0f - environmentSpecular_0);


    float _S2155 = max(_S2132.sheenColor_0.x, max(_S2132.sheenColor_0.y, _S2132.sheenColor_0.z));
    float sheenAlbedoView_0 = SheenAlbedo_0(_S2133, _S2132.sheenRoughness_0);
    bool _S2156 = _S2155 > 0.0f;

#line 596
    float3 result_27;

#line 596
    if(_S2156)
    {

#line 596
        result_27 = result_26 * (1.0f - _S2155 * sheenAlbedoView_0) + _S2132.occlusion_1 * _S2132.sheenColor_0 * sheenAlbedoView_0 * EnvironmentSheenRadiance_0(int(0), reflect(_S2134, normal_99), _S2132.sheenRoughness_0);

#line 596
    }
    else
    {

#line 596
        result_27 = result_26;

#line 596
    }

#line 602
    float coatFresnel_0 = ClearcoatFresnel_0(_S2132, view_64);
    float _S2157 = max(dot(_S2132.clearcoatNormal_0, view_64), 9.9999997473787516e-05f);
    float _S2158 = max(_S2132.clearcoatRoughness_0 * _S2132.clearcoatRoughness_0, 0.0010000000474974513f);

    if((_S2132.clearcoat_1) > 0.0f)
    {

#line 606
        gatherShare_0 = SpecularEnergyCompensation_0((float3)0.039999999105930328f, EnvironmentBrdfTerms_0(_S2132.clearcoatRoughness_0, _S2157)).x;

#line 606
    }
    else
    {

#line 606
        gatherShare_0 = 1.0f;

#line 606
    }

#line 606
    float3 attenuation_8;
    if((_S2132.clearcoat_1) > 0.0f)
    {
        float coatStrength_2;
        float3 coatReflected_0 = ClearcoatReflected_0(_S2132, view_64, coatStrength_2);

#line 610
        float3 _S2159 = EnvironmentRadiance_1(int(0), coatReflected_0, _S2132.clearcoatRoughness_0);


        if(_S2148)
        {

#line 613
            untraced_0 = TracedShare_1(_S2132.clearcoatRoughness_0, coatStrength_2);

#line 613
        }
        else
        {

#line 613
            untraced_0 = 0.0f;

#line 613
        }
        if(TracedGlossyHere_0())
        {



            if(coatGlossyShare_0 > 0.0f)
            {

#line 619
                attenuation_8 = _S2159 * (1.0f - coatGlossyShare_0);

#line 619
            }
            else
            {

#line 619
                attenuation_8 = _S2159;

#line 619
            }

#line 614
        }
        else
        {

#line 625
            if((tracedCoat_0.w) > 0.0f)
            {

#line 625
                attenuation_8 = lerp(_S2159, tracedCoat_0.xyz, (float3)untraced_0);

#line 625
            }
            else
            {

#line 625
                attenuation_8 = _S2159;

#line 625
            }

#line 614
        }

#line 614
        result_27 = result_27 * (1.0f - coatFresnel_0) + _S2132.occlusion_1 * _S2132.clearcoat_1 * EnvironmentBrdf_0((float3)0.039999999105930328f, 1.0f, _S2132.clearcoatRoughness_0, _S2157) * attenuation_8;

#line 607
    }

#line 633
    if(debugView_4 == 13U)
    {

#line 634
        return result_27;
    }

#line 635
    if(debugView_4 == 12U)
    {

#line 635
        result_27 = (float3)0.0f;

#line 635
    }

#line 641
    if(TracedGlossyHere_0())
    {

#line 641
        untraced_0 = 1.0f - tracedShare_1;

#line 641
    }
    else
    {

#line 641
        untraced_0 = 1.0f - TracedGlossyShare_0(roughness_35, 1.0f);

#line 641
    }
    bool _S2160 = (emitted_4.x) >= 0.0f;

#line 642
    if(_S2160)
    {

#line 642
        gather_2 = untraced_0 > 0.0f;

#line 642
    }
    else
    {

#line 642
        gather_2 = false;

#line 642
    }

#line 642
    if(gather_2)
    {

#line 642
        highlights_2 = coatGlossyShare_0 <= 0.0f;

#line 642
    }
    else
    {

#line 642
        highlights_2 = false;

#line 642
    }
    if(highlights_2)
    {

#line 643
        float3 _S2161 = EmitterSpecular_0(_S2132, view_64, position_112);

#line 643
        environmentRadiance_0 = _S2161;

#line 643
    }
    else
    {

#line 643
        environmentRadiance_0 = (float3)0.0f;

#line 643
    }

#line 643
    float3 specular_8 = EmitterSpecularOverFrames_0(environmentRadiance_0, highlights_2);
    if(_S2160)
    {

#line 644
        result_27 = result_27 + _S2132.diffuseColor_0 * emitted_4;

#line 644
    }

    if(highlights_2)
    {

#line 646
        result_27 = result_27 + untraced_0 * specular_8;

#line 646
    }



    uint clusterFirst_2;
    uint clusterCount_2;
    bool _S2162 = ClusterLights_0(position_112, clusterFirst_2, clusterCount_2);


    if(debugView_4 == 10U)
    {

#line 656
        if(clusterCount_2 == 0U)
        {

#line 656
            environmentRadiance_0 = (float3)0.0f;

#line 656
        }
        else
        {

#line 656
            environmentRadiance_0 = DebugHeat_0(log2(1.0f + float(clusterCount_2)) / 8.0f);

#line 656
        }

#line 656
        return environmentRadiance_0;
    }

#line 656
    uint clusterIt_2;

#line 656
    uint lightIt_5;


    if(debugView_4 == 9U)
    {

#line 659
        clusterIt_2 = 0U;

#line 659
        unshadowed_1 = 0.0f;

#line 659
        float reaching_0 = 0.0f;



        for(;;)
        {

#line 663
            if(clusterIt_2 < clusterCount_2)
            {
            }
            else
            {

#line 663
                break;
            }
            if(_S2162)
            {

#line 665
                lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);

#line 665
            }
            else
            {

#line 665
                lightIt_5 = clusterIt_2;

#line 665
            }
            LightData_0 light_58 = gSetModelInstances_gLights_0.Load(lightIt_5);
            float3 toLight_26;
            float _S2163 = LightFalloff_0(light_58, position_112, toLight_26);

#line 668
            float weight_22 = _S2163 * saturate(dot(normal_99, toLight_26)) * Luminance_0(light_58.intensity_0.xyz);

            if(weight_22 <= 0.0f)
            {

#line 671
                clusterIt_2 = clusterIt_2 + 1U;

#line 663
                continue;
            }

#line 672
            float unshadowed_2 = unshadowed_1 + weight_22;
            float3 _S2164 = ShadowFactor_0(lightIt_5, light_58, position_112, _S2132.geometryNormal_7, toLight_26);

#line 673
            float reaching_1 = reaching_0 + weight_22 * Luminance_0(_S2164);

#line 673
            unshadowed_1 = unshadowed_2;

#line 673
            reaching_0 = reaching_1;

#line 663
            clusterIt_2 = clusterIt_2 + 1U;

#line 663
        }

#line 676
        if(unshadowed_1 > 0.0f)
        {

#line 676
            environmentRadiance_0 = (float3)pow(reaching_0 / unshadowed_1, 2.2000000476837158f);

#line 676
        }
        else
        {

#line 676
            environmentRadiance_0 = float3(0.0f, 0.0f, 0.05000000074505806f);

#line 676
        }

#line 676
        return environmentRadiance_0;
    }
    gShadingAway_0 = _S2132.geometryNormal_7.xz;

#line 678
    clusterIt_2 = 0U;
    for(;;)
    {

#line 679
        if(clusterIt_2 < clusterCount_2)
        {
        }
        else
        {

#line 679
            break;
        }
        if(_S2162)
        {

#line 681
            lightIt_5 = gSetModelInstances_gClusterLights_0[gPushConstants_0.frameIndex_0].Load(clusterFirst_2 + clusterIt_2);

#line 681
        }
        else
        {

#line 681
            lightIt_5 = clusterIt_2;

#line 681
        }
        if(LightOutOfRange_0(lightIt_5, position_112))
        {

#line 683
            clusterIt_2 = clusterIt_2 + 1U;

#line 679
            continue;
        }



        LightData_0 light_59 = gSetModelInstances_gLights_0.Load(lightIt_5);
        float3 toLight_27;



        float3 _S2165 = (float3)0.0f;

#line 689
        float3 unfocused_6 = _S2165;
        float swing_6 = 0.0f;
        if((_S2132.sea_3) > 0.0f)
        {

#line 691
            gather_2 = true;

#line 691
        }
        else
        {

#line 691
            gather_2 = (_S2132.seaFoam_0) > 0.0f;

#line 691
        }

#line 691
        if(gather_2)
        {

#line 691
            float3 _S2166 = LightAttenuation_0(lightIt_5, light_59, position_112, _S2132.geometryNormal_7, toLight_27);

#line 691
            environmentRadiance_0 = _S2166;

#line 691
        }
        else
        {

#line 692
            float3 _S2167 = LightAttenuationWater_0(lightIt_5, light_59, position_112, _S2132.geometryNormal_7, toLight_27, unfocused_6, swing_6);

#line 692
            environmentRadiance_0 = _S2167;

#line 691
        }



        float3 toMirror_3 = _S2165;
        float3 mirroredUnfocused_0 = _S2165;
        float mirroredSwing_0 = 0.0f;
        if((_S2132.sea_3) > 0.0f)
        {

#line 698
            highlights_2 = true;

#line 698
        }
        else
        {

#line 698
            highlights_2 = (_S2132.seaFoam_0) > 0.0f;

#line 698
        }

#line 698
        if(highlights_2)
        {

#line 698
            indirect_7 = _S2165;

#line 698
        }
        else
        {

#line 699
            float3 _S2168 = LightMirror_0(lightIt_5, light_59, position_112, _S2132.geometryNormal_7, toMirror_3, mirroredUnfocused_0, mirroredSwing_0);

#line 699
            indirect_7 = _S2168;

#line 698
        }

#line 698
        uint _S2169;

        if(Skipped_0(12288U))
        {

#line 700
            _S2169 = 1U;

#line 700
        }
        else
        {

#line 700
            _S2169 = 2U;

#line 700
        }

#line 700
        attenuation_8 = environmentRadiance_0;

#line 700
        uint wayIt_0 = 0U;

#line 700
        float3 result_28 = result_27;
        for(;;)
        {

#line 701
            if(wayIt_0 < _S2169)
            {
            }
            else
            {

#line 701
                break;
            }
            if(wayIt_0 == 1U)
            {

                toLight_27 = toMirror_3;
                unfocused_6 = mirroredUnfocused_0;
                swing_6 = mirroredSwing_0;

#line 708
                attenuation_8 = indirect_7;

#line 703
            }

#line 710
            if(all(attenuation_8 <= 0.0f))
            {

#line 711
                wayIt_0 = wayIt_0 + 1U;

#line 701
                continue;
            }

#line 713
            float3 halfway_2 = normalize(toLight_27 + view_64);
            float vDotH_0 = saturate(dot(view_64, halfway_2));

            float nDotL_10 = dot(normal_99, toLight_27);

#line 716
            float3 lit_15;

#line 716
            float3 lit_16;
            if(nDotL_10 > 0.0f)
            {
                float nDotH_5 = saturate(dot(normal_99, halfway_2));
                float3 lit_17 = BaseLobe_0(_S2132, view_64, toLight_27, nDotL_10);


                if((_S2132.retroreflection_1) > 0.0f)
                {

#line 723
                    lit_15 = lerp(lit_17, BaseLobe_0(_S2132, _S2135, toLight_27, nDotL_10), (float3)_S2132.retroreflection_1);

#line 723
                }
                else
                {

#line 723
                    lit_15 = lit_17;

#line 723
                }

                float3 lit_18 = lit_15 * nDotL_10;
                if(_S2156)
                {

#line 726
                    lit_16 = lit_18 * min(1.0f - _S2155 * sheenAlbedoView_0, 1.0f - _S2155 * SheenAlbedo_0(nDotL_10, _S2132.sheenRoughness_0)) + _S2132.sheenColor_0 * DistributionCharlie_0(nDotH_5, _S2132.sheenRoughness_0) * VisibilitySheen_0(nDotL_10, _S2133, _S2132.sheenRoughness_0) * nDotL_10;

#line 726
                }
                else
                {

#line 726
                    lit_16 = lit_18;

#line 726
                }

#line 726
                lit_15 = lit_16;

#line 717
            }
            else
            {

#line 717
                lit_15 = _S2165;

#line 717
            }

#line 734
            if((_S2132.sea_3) > 0.0f)
            {

#line 734
                lit_16 = lit_15 + OceanWaterLight_1(_S2132, view_64, toLight_27, (light_59.type_0) == 0U);

#line 734
            }
            else
            {

#line 734
                lit_16 = lit_15;

#line 734
            }

#line 734
            float3 lit_19;


            if((_S2132.seaFoam_0) > 0.0f)
            {

#line 737
                lit_19 = lit_16 + OceanFoamLight_0(_S2132, toLight_27, nDotL_10);

#line 737
            }
            else
            {

#line 737
                lit_19 = lit_16;

#line 737
            }


            if((_S2132.diffuseTransmission_1) > 0.0f)
            {

#line 740
                coatShown_0 = nDotL_10 < 0.0f;

#line 740
            }
            else
            {

#line 740
                coatShown_0 = false;

#line 740
            }

#line 740
            float3 lit_20;

#line 740
            if(coatShown_0)
            {

#line 740
                lit_20 = lit_19 + _S2132.diffuseTransmission_1 * _S2132.diffuseTransmissionColor_0 / 3.1415927410125732f * - nDotL_10;

#line 740
            }
            else
            {

#line 740
                lit_20 = lit_19;

#line 740
            }

            float coatNDotL_0 = dot(_S2132.clearcoatNormal_0, toLight_27);

#line 742
            float3 lit_21;
            if((_S2132.clearcoat_1) > 0.0f)
            {
                float3 lit_22 = lit_20 * (1.0f - coatFresnel_0);
                if(coatNDotL_0 > 0.0f)
                {

#line 746
                    lit_21 = lit_22 + _S2132.clearcoat_1 * gatherShare_0 * FresnelSchlick_0((float3)0.039999999105930328f, 1.0f, vDotH_0) * DistributionGgx_0(saturate(dot(_S2132.clearcoatNormal_0, halfway_2)), _S2158) * VisibilitySmithGgxCorrelated_0(coatNDotL_0, _S2157, _S2158) * coatNDotL_0;

#line 746
                }
                else
                {

#line 746
                    lit_21 = lit_22;

#line 746
                }

#line 743
            }
            else
            {

#line 743
                lit_21 = lit_20;

#line 743
            }

#line 751
            float3 _S2170 = lit_21 * light_59.intensity_0.xyz;

#line 751
            float3 result_29 = result_28 + _S2170 * attenuation_8;
            float3 beam_0 = _S2170 * unfocused_6;
            gShadingBeam_0 = gShadingBeam_0 + beam_0;
            gShadingFocused_0 = gShadingFocused_0 + beam_0 * swing_6;

#line 754
            result_28 = result_29;

#line 701
            wayIt_0 = wayIt_0 + 1U;

#line 701
        }

#line 701
        result_27 = result_28;

#line 679
        clusterIt_2 = clusterIt_2 + 1U;

#line 679
    }

#line 758
    return result_27;
}


#line 72 "src/gfx/shaders/vertex.slang"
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


#line 51 "src/gfx/shaders/fragment.slang"
bool MaterialOcean_0(uint _S2171)
{

#line 51
    bool _S2172;

#line 51 "src/gfx/shaders/bindings.slang"
    if(!Skipped_0(4096U))
    {

#line 51
        _S2172 = (gSetMaterial_gMaterialData_0[_S2171].ocean_0) == 1U;

#line 51
    }
    else
    {

#line 51
        _S2172 = false;

#line 51
    }

#line 51
    return _S2172;
}


#line 51
bool MaterialSeabed_0(uint _S2173)
{

#line 51
    bool _S2174;

#line 57
    if(!Skipped_0(4096U))
    {

#line 57
        _S2174 = (gSetMaterial_gMaterialData_0[_S2173].ocean_0) == 2U;

#line 57
    }
    else
    {

#line 57
        _S2174 = false;

#line 57
    }

#line 57
    return _S2174;
}


#line 57
bool Layer_0(uint _S2175, uint _S2176)
{

#line 63
    return ((gSetMaterial_gMaterialData_0[_S2175].flags_0) & _S2176) != 0U;
}


#line 183 "src/gfx/shaders/texturing.slang"
float3 MultiscatterColor_0(uint _S2177, float4 _S2178)
{

#line 19 "src/gfx/shaders/scatter.slang"
    float3 multiscatter_2 = gSetMaterial_gMaterialData_0[_S2177].multiscatterColor_0.xyz;

#line 19
    float3 multiscatter_3;
    if(((gSetMaterial_gMaterialData_0[_S2177].flags_0) & 2147483648U) != 0U)
    {

#line 20
        multiscatter_3 = multiscatter_2 * SampleView_1(gSetMaterial_gMaterialData_0[_S2177].multiscatterColorView_0, _S2178).xyz;

#line 20
    }
    else
    {

#line 20
        multiscatter_3 = multiscatter_2;

#line 20
    }

    return multiscatter_3;
}


#line 49 "src/gfx/shaders/fragment.slang"
float4 ShadeFragment_0(VertexOutput_0 input_0, bool isFrontFace_0, bool scatterPass_0)
{
    VertexP3fN3fTa4fT014fC4f_0 v_10 = input_0.vertex_0;

#line 51
    uint materialId_3 = input_0.materialId_2;

#line 59
    float2 _S2179 = float2(1.0f, 0.0f);


    float3 _S2180 = float3(0.0f, 1.0f, 0.0f);

#line 62
    float oceanBubbles_0;

#line 62
    float oceanFoam_0;

#line 62
    float oceanRoughness_0;

#line 62
    float oceanWide_0;

#line 62
    float oceanAnisotropy_0;

#line 62
    float3 oceanUp_0;

#line 62
    float2 oceanAlong_0;

    if(MaterialOcean_0(input_0.materialId_2))
    {
        OceanPixel_0 pixel_15 = OceanPixelAt_0(v_10.texCoord01_0.xy);
        v_10.normal_1 = pixel_15.normal_22;

#line 67
        oceanBubbles_0 = pixel_15.bubbles_0;

#line 67
        oceanFoam_0 = pixel_15.foam_0;

#line 67
        oceanRoughness_0 = pixel_15.roughness_8;

#line 67
        oceanUp_0 = pixel_15.up_0;

#line 67
        oceanWide_0 = pixel_15.wide_0;

#line 67
        oceanAnisotropy_0 = pixel_15.anisotropy_1;

#line 67
        oceanAlong_0 = pixel_15.along_4;

#line 64
    }
    else
    {

#line 64
        oceanBubbles_0 = 0.0f;

#line 64
        oceanFoam_0 = 0.0f;

#line 64
        oceanRoughness_0 = 0.0f;

#line 64
        oceanUp_0 = _S2180;

#line 64
        oceanWide_0 = 0.0f;

#line 64
        oceanAnisotropy_0 = 0.0f;

#line 64
        oceanAlong_0 = _S2179;

#line 64
    }

#line 77
    if(MaterialSeabed_0(input_0.materialId_2))
    {

#line 78
        v_10.normal_1 = SeabedNormal_0(v_10.texCoord01_0.xy);

#line 77
    }

#line 77
    float4 _S2181 = gSetMaterial_gMaterialData_0[materialId_3].color_0;



    float4 color_21 = v_10.color_1 * gSetMaterial_gMaterialData_0[materialId_3].color_0;


    if(MaterialOcean_0(input_0.materialId_2))
    {

#line 85
        color_21.xyz = lerp(color_21.xyz, gSetModelInstances_gOceanData_0[gPushConstants_0.frameIndex_0][int(0)].bubbleWater_0.xyz * _S2181.xyz, (float3)oceanBubbles_0);

#line 84
    }

    float3 waterColor_0 = color_21.xyz;
    color_21.xyz = lerp(color_21.xyz, (float3)0.40000000596046448f, (float3)oceanFoam_0);

#line 87
    float sea_5;
    if(MaterialOcean_0(input_0.materialId_2))
    {

#line 88
        sea_5 = (1.0f - oceanFoam_0) * Luminance_0(waterColor_0) / max(Luminance_0(color_21.xyz), 9.99999993922529029e-09f);

#line 88
    }
    else
    {

#line 88
        sea_5 = 0.0f;

#line 88
    }

#line 88
    float _S2182 = gSetMaterial_gMaterialData_0[materialId_3].checker_0;
    if((gSetMaterial_gMaterialData_0[materialId_3].checker_0) != 0.0f)
    {

#line 90
        color_21.xyz = color_21.xyz * GroundPattern_0(v_10.texCoord01_0.xy, _S2182, gSetMaterial_gMaterialData_0[materialId_3].groundPattern_0);

#line 89
    }

#line 89
    uint _S2183 = gSetMaterial_gMaterialData_0[materialId_3].flags_0;



    if(((gSetMaterial_gMaterialData_0[materialId_3].flags_0) & 1U) != 0U)
    {
        float4 sample_19 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].baseColorView_0, v_10.texCoord01_0);
        if((sample_19.w) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0))
        {

#line 97
            CutOutFragment_0();

#line 96
        }


        color_21 = color_21 * sample_19;

#line 93
    }

#line 93
    bool unlit_0;

#line 102
    if((_S2183 & 2U) != 0U)
    {

#line 102
        unlit_0 = (SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].alphaView_0, v_10.texCoord01_0).x) < (gSetMaterial_gMaterialData_0[materialId_3].alphaCutoff_0);

#line 102
    }
    else
    {

#line 102
        unlit_0 = false;

#line 102
    }

#line 102
    if(unlit_0)
    {

#line 103
        CutOutFragment_0();

#line 102
    }

#line 102
    float faceSign_2;

#line 107
    if(isFrontFace_0)
    {

#line 107
        faceSign_2 = 1.0f;

#line 107
    }
    else
    {

#line 107
        faceSign_2 = -1.0f;

#line 107
    }


    if((dot(v_10.normal_1, v_10.normal_1)) == 0.0f)
    {

#line 110
        unlit_0 = true;

#line 110
    }
    else
    {

#line 110
        unlit_0 = (_S2183 & 64U) != 0U;

#line 110
    }

#line 110
    float3 normal_100;
    if(unlit_0)
    {

#line 111
        normal_100 = float3(0.0f, 0.0f, 1.0f);

#line 111
    }
    else
    {

#line 111
        normal_100 = normalize(v_10.normal_1);

#line 111
    }
    float3 geometryNormal_20 = faceSign_2 * normal_100;

#line 112
    bool _S2184;
    if(!unlit_0)
    {

#line 113
        _S2184 = (_S2183 & 4U) != 0U;

#line 113
    }
    else
    {

#line 113
        _S2184 = false;

#line 113
    }

#line 113
    if(_S2184)
    {

#line 113
        normal_100 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].normalView_0, gSetMaterial_gMaterialData_0[materialId_3].normalScale_0, normal_100, v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);

#line 113
    }
    else
    {

#line 113
        normal_100 = geometryNormal_20;

#line 113
    }

#line 113
    float4 _S2185 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0;

#line 119
    float3 emissive_1 = gSetMaterial_gMaterialData_0[materialId_3].emissive_0.xyz;

#line 119
    float3 emissive_2;
    if((_S2183 & 8U) != 0U)
    {

#line 120
        emissive_2 = emissive_1 * EmissiveTexel_0(SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].emissiveView_0, v_10.texCoord01_0).xyz);

#line 120
    }
    else
    {

#line 120
        emissive_2 = emissive_1;

#line 120
    }

#line 120
    uint debugView_5;



    if(scatterPass_0)
    {

#line 124
        debugView_5 = 0U;

#line 124
    }
    else
    {

#line 124
        debugView_5 = DebugView_0();

#line 124
    }

#line 124
    float3 unlitEmissive_0;


    if(unlit_0)
    {
        if(scatterPass_0)
        {

#line 130
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }
        if((_S2183 & 64U) != 0U)
        {

#line 132
            unlitEmissive_0 = (float3)0.0f;

#line 132
        }
        else
        {

#line 132
            unlitEmissive_0 = emissive_2;

#line 132
        }
        float3 value_6;
        bool _S2186 = DebugSurfaceValue_0(debugView_5, color_21.xyz, normal_100, geometryNormal_20, 1.0f, 0.0f, 1.0f, input_0.materialId_2, v_10.texCoord01_0.xy, value_6);

#line 134
        if(_S2186)
        {

#line 135
            return float4(value_6, color_21.w);
        }
        if(debugView_5 != 0U)
        {

#line 138
            if(debugView_5 == 11U)
            {

#line 138
                oceanUp_0 = color_21.xyz + unlitEmissive_0;

#line 138
            }
            else
            {

#line 138
                oceanUp_0 = (float3)0.0f;

#line 138
            }

#line 138
            return float4(oceanUp_0, color_21.w);
        }

#line 139
        return float4(color_21.xyz + unlitEmissive_0, color_21.w);
    }

#line 139
    float metallic_7 = gSetMaterial_gMaterialData_0[materialId_3].metallic_0;

#line 139
    float roughness_36;

#line 144
    if(MaterialOcean_0(input_0.materialId_2))
    {

#line 144
        roughness_36 = lerp(oceanRoughness_0, 1.0f, oceanFoam_0);

#line 144
    }
    else
    {

#line 144
        roughness_36 = gSetMaterial_gMaterialData_0[materialId_3].roughness_0;

#line 144
    }

#line 144
    float metallic_8;
    if((_S2183 & 32U) != 0U)
    {
        float2 sample_20 = SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].metallicRoughnessView_0, v_10.texCoord01_0).xy;
        float roughness_37 = roughness_36 * sample_20.x;

#line 148
        metallic_8 = metallic_7 * sample_20.y;

#line 148
        roughness_36 = roughness_37;

#line 145
    }
    else
    {

#line 145
        metallic_8 = metallic_7;

#line 145
    }

#line 145
    float occlusion_2;

#line 154
    if((_S2183 & 16U) != 0U)
    {

#line 154
        occlusion_2 = lerp(1.0f, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].occlusionView_0, v_10.texCoord01_0).x, _S2185.w);

#line 154
    }
    else
    {

#line 154
        occlusion_2 = 1.0f;

#line 154
    }



    float _S2187 = 1.0f - oceanFoam_0;

#line 158
    float specular_9 = gSetMaterial_gMaterialData_0[materialId_3].specular_0 * _S2187;

#line 158
    float specular_10;
    if((_S2183 & 128U) != 0U)
    {

#line 159
        specular_10 = specular_9 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularView_0, v_10.texCoord01_0).x;

#line 159
    }
    else
    {

#line 159
        specular_10 = specular_9;

#line 159
    }

#line 159
    float4 _S2188 = gSetMaterial_gMaterialData_0[materialId_3].specularColor_0;

    float4 specularColor_3 = float4(gSetMaterial_gMaterialData_0[materialId_3].specularColor_0.xyz, 1.0f);

#line 161
    float4 specularColor_4;
    if((_S2183 & 256U) != 0U)
    {

#line 162
        specularColor_4 = specularColor_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].specularColorView_0, v_10.texCoord01_0);

#line 162
    }
    else
    {

#line 162
        specularColor_4 = specularColor_3;

#line 162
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

#line 173
        oceanBubbles_0 = 0.80000001192092896f;

#line 173
    }
    else
    {

#line 173
        oceanBubbles_0 = 0.0f;

#line 173
    }

#line 173
    surface_25.seaFoam_0 = oceanBubbles_0;


    surface_25.clearcoat_1 = 0.0f;
    surface_25.clearcoatRoughness_0 = 0.0f;
    surface_25.clearcoatNormal_0 = geometryNormal_20;
    if(Layer_0(input_0.materialId_2, 1024U))
    {

#line 179
        float4 _S2189 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0;

        surface_25.clearcoat_1 = gSetMaterial_gMaterialData_0[materialId_3].clearcoat_0.x;
        if((_S2183 & 2048U) != 0U)
        {

#line 183
            surface_25.clearcoat_1 = surface_25.clearcoat_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatView_0, v_10.texCoord01_0).x;

#line 182
        }

        surface_25.clearcoatRoughness_0 = _S2189.y;
        if((_S2183 & 4096U) != 0U)
        {

#line 186
            surface_25.clearcoatRoughness_0 = surface_25.clearcoatRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].clearcoatRoughnessView_0, v_10.texCoord01_0).x;

#line 185
        }

        if((_S2183 & 8192U) != 0U)
        {

#line 188
            surface_25.clearcoatNormal_0 = NormalFromMap_0(gSetMaterial_gMaterialData_0[materialId_3].clearcoatNormalView_0, _S2189.z, normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, faceSign_2);

#line 187
        }

#line 179
    }

#line 193
    float3 _S2190 = (float3)0.0f;

#line 193
    surface_25.sheenColor_0 = _S2190;
    surface_25.sheenRoughness_0 = 0.0f;
    if(Layer_0(input_0.materialId_2, 16384U))
    {

#line 195
        float4 _S2191 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0;

        surface_25.sheenColor_0 = gSetMaterial_gMaterialData_0[materialId_3].sheen_0.xyz;
        if((_S2183 & 32768U) != 0U)
        {

#line 199
            surface_25.sheenColor_0 = surface_25.sheenColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenColorView_0, v_10.texCoord01_0).xyz;

#line 198
        }

        surface_25.sheenRoughness_0 = _S2191.w;
        if((_S2183 & 65536U) != 0U)
        {

#line 202
            surface_25.sheenRoughness_0 = surface_25.sheenRoughness_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].sheenRoughnessView_0, v_10.texCoord01_0).x;

#line 201
        }

#line 195
    }

#line 205
    float outsideIor_2 = SurroundingIor_0(v_10.position_0);
    if((_S2183 & 512U) != 0U)
    {


        surface_25.f0_4 = specularColor_4.xyz;
        surface_25.f90_3 = 1.0f;
        surface_25.diffuseColor_0 = color_21.xyz;
        surface_25.roughness_11 = 1.0f - saturate(gSetMaterial_gMaterialData_0[materialId_3].roughness_0 * specularColor_4.w);

#line 206
    }
    else
    {

#line 218
        float3 _S2192 = (float3)metallic_8;

#line 218
        surface_25.f0_4 = lerp(DielectricFresnel0_0(_S2188.w, outsideIor_2, specularColor_4.xyz, specular_10), color_21.xyz, _S2192);
        surface_25.f90_3 = lerp(specular_10, 1.0f, metallic_8);
        surface_25.diffuseColor_0 = lerp(color_21.xyz, _S2190, _S2192);
        surface_25.roughness_11 = roughness_36;

#line 206
    }

#line 224
    uint viewId_8 = gShadingViewId_0;

    float3 view_65 = normalize(gSetView_gViewData_0[gPushConstants_0.frameIndex_0][gShadingViewId_0].eyePosition_0.xyz - v_10.position_0);



    surface_25.transmitted_0 = _S2190;

#line 235
    gShadingTransmissive_0 = false;


    if(Layer_0(input_0.materialId_2, 131072U))
    {

#line 238
        unlit_0 = !TracedGlossyHere_0();

#line 238
    }
    else
    {

#line 238
        unlit_0 = false;

#line 238
    }

#line 238
    float transmissionSpread_0;

#line 238
    float transmissionIor_0;

#line 238
    float transmission_2;

#line 238
    float transmissionThickness_0;

#line 238
    if(unlit_0)
    {

#line 238
        float4 _S2193 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;

        float transmission_3 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.x;
        gShadingTransmissive_0 = transmission_3 > 0.0f;
        if((_S2183 & 262144U) != 0U)
        {

#line 242
            transmissionSpread_0 = transmission_3 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].transmissionView_0, v_10.texCoord01_0).x;

#line 242
        }
        else
        {

#line 242
            transmissionSpread_0 = transmission_3;

#line 242
        }

        float transmissionThickness_1 = _S2193.y;
        if((_S2183 & 524288U) != 0U)
        {

#line 245
            transmissionIor_0 = transmissionThickness_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;

#line 245
        }
        else
        {

#line 245
            transmissionIor_0 = transmissionThickness_1;

#line 245
        }

        float transmissionThickness_2 = transmissionIor_0 * input_0.modelScale_0;
        float transmissionIor_1 = _S2188.w;
        float _S2194 = (transmissionIor_1 - 1.0f) * 0.02500000037252903f * _S2193.w;
        surface_25.diffuseColor_0 = surface_25.diffuseColor_0 * (1.0f - transmissionSpread_0);

#line 231
        float _S2195 = transmissionSpread_0;

#line 231
        transmissionSpread_0 = _S2194;

#line 231
        transmissionIor_0 = transmissionIor_1;

#line 231
        transmission_2 = _S2195;

#line 231
        transmissionThickness_0 = transmissionThickness_2;

#line 238
    }
    else
    {

#line 238
        transmissionSpread_0 = 0.0f;

#line 238
        transmissionIor_0 = 1.0f;

#line 238
        transmission_2 = 0.0f;

#line 238
        transmissionThickness_0 = 0.0f;

#line 238
    }

#line 255
    surface_25.anisotropy_2 = 0.0f;
    surface_25.anisotropyT_0 = _S2190;
    surface_25.anisotropyB_0 = _S2190;

#line 257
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

#line 266
        float4 _S2196 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0;

        float strength_6 = gSetMaterial_gMaterialData_0[materialId_3].anisotropy_0.x;

#line 268
        float2 direction_46;
        if((_S2183 & 2097152U) != 0U)
        {
            TextureView_0 _S2197 = gSetMaterial_gTextureViews_0.Load(gSetMaterial_gMaterialData_0[materialId_3].anisotropyView_0);

#line 271
            frameView_0 = _S2197;
            float3 sample_21 = SampleView_0(_S2197, ViewTexCoord_0(_S2197, v_10.texCoord01_0)).xyz;

            float strength_7 = strength_6 * sample_21.z;

#line 274
            direction_46 = sample_21.xy * 2.0f - 1.0f;

#line 274
            thickness_7 = strength_7;

#line 269
        }
        else
        {

#line 269
            direction_46 = _S2179;

#line 269
            thickness_7 = strength_6;

#line 269
        }

#line 277
        float _S2198 = _S2196.y;

#line 277
        float _S2199 = direction_46.x;

#line 277
        float _S2200 = _S2196.z;

#line 277
        float _S2201 = direction_46.y;

        float3x3 frame_4 = SurfaceFrame_0(normalize(v_10.normal_1), v_10.tangent_0, v_10.position_0, v_10.texCoord01_0, frameView_0, faceSign_2);
        float3 t_18 = (_S2198 * _S2199 - _S2200 * _S2201) * frame_4[int(0)] - (_S2200 * _S2199 + _S2198 * _S2201) * frame_4[int(1)];
        float3 t_19 = t_18 - normal_100 * dot(normal_100, t_18);
        if((dot(t_19, t_19)) > 9.99999993922529029e-09f)
        {
            surface_25.anisotropy_2 = saturate(thickness_7);
            float3 _S2202 = normalize(t_19);

#line 285
            surface_25.anisotropyT_0 = _S2202;
            surface_25.anisotropyB_0 = cross(normal_100, _S2202);

#line 282
        }

#line 258
    }

#line 291
    if(MaterialOcean_0(input_0.materialId_2))
    {

#line 291
        unlit_0 = oceanAnisotropy_0 > 0.0f;

#line 291
    }
    else
    {

#line 291
        unlit_0 = false;

#line 291
    }

#line 291
    if(unlit_0)
    {
        float3 t_20 = float3(oceanAlong_0.x, 0.0f, oceanAlong_0.y);
        float3 t_21 = t_20 - normal_100 * dot(normal_100, t_20);
        if((dot(t_21, t_21)) > 9.99999993922529029e-09f)
        {
            surface_25.anisotropy_2 = oceanAnisotropy_0 * _S2187;
            float3 _S2203 = normalize(t_21);

#line 298
            surface_25.anisotropyT_0 = _S2203;
            surface_25.anisotropyB_0 = cross(normal_100, _S2203);

#line 295
        }

#line 291
    }

#line 304
    surface_25.iridescence_1 = 0.0f;
    surface_25.iridescenceFresnel_0 = _S2190;
    if(Layer_0(input_0.materialId_2, 4194304U))
    {

#line 306
        float4 _S2204 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0;

        surface_25.iridescence_1 = gSetMaterial_gMaterialData_0[materialId_3].iridescence_0.x;
        if((_S2183 & 8388608U) != 0U)
        {

#line 310
            surface_25.iridescence_1 = surface_25.iridescence_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceView_0, v_10.texCoord01_0).x;

#line 309
        }

        float _S2205 = _S2204.w;
        if((_S2183 & 16777216U) != 0U)
        {

#line 312
            thickness_7 = lerp(_S2204.z, _S2205, SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].iridescenceThicknessView_0, v_10.texCoord01_0).x);

#line 312
        }
        else
        {

#line 312
            thickness_7 = _S2205;

#line 312
        }

        surface_25.iridescenceFresnel_0 = IridescenceFresnel_0(outsideIor_2, _S2204.y, max(dot(normal_100, view_65), 9.9999997473787516e-05f), thickness_7, surface_25.f0_4);

#line 306
    }

#line 319
    surface_25.diffuseTransmission_1 = 0.0f;
    surface_25.diffuseTransmissionColor_0 = _S2190;
    if(Layer_0(input_0.materialId_2, 33554432U))
    {

#line 321
        float4 _S2206 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0;

        surface_25.diffuseTransmission_1 = gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmission_0.w;
        if((_S2183 & 67108864U) != 0U)
        {

#line 325
            surface_25.diffuseTransmission_1 = surface_25.diffuseTransmission_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionView_0, v_10.texCoord01_0).x;

#line 324
        }

        surface_25.diffuseTransmissionColor_0 = _S2206.xyz;
        if((_S2183 & 134217728U) != 0U)
        {

#line 328
            surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].diffuseTransmissionColorView_0, v_10.texCoord01_0).xyz;

#line 327
        }

#line 321
    }

#line 331
    float3 _S2207 = (float3)1.0f;
    if((surface_25.diffuseTransmission_1) > 0.0f)
    {

#line 332
        float4 _S2208 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0;

        float thickness_8 = gSetMaterial_gMaterialData_0[materialId_3].transmission_0.y;
        if((_S2183 & 524288U) != 0U)
        {

#line 335
            thickness_7 = thickness_8 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].thicknessView_0, v_10.texCoord01_0).x;

#line 335
        }
        else
        {

#line 335
            thickness_7 = thickness_8;

#line 335
        }

#line 335
        unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, _S2208.z, thickness_7 * input_0.modelScale_0);

#line 332
    }
    else
    {

#line 332
        unlitEmissive_0 = _S2207;

#line 332
    }

#line 341
    surface_25.retroreflection_1 = 0.0f;
    if(Layer_0(input_0.materialId_2, 268435456U))
    {
        surface_25.retroreflection_1 = gSetMaterial_gMaterialData_0[materialId_3].retroreflection_0;
        if((_S2183 & 536870912U) != 0U)
        {

#line 346
            surface_25.retroreflection_1 = surface_25.retroreflection_1 * SampleView_1(gSetMaterial_gMaterialData_0[materialId_3].retroreflectionView_0, v_10.texCoord01_0).x;

#line 345
        }

#line 342
    }

#line 351
    float3 value_7;
    bool _S2209 = DebugSurfaceValue_0(debugView_5, color_21.xyz, normal_100, geometryNormal_20, surface_25.roughness_11, metallic_8, occlusion_2, input_0.materialId_2, v_10.texCoord01_0.xy, value_7);

#line 352
    if(_S2209)
    {
        return float4(value_7, color_21.w);
    }



    float3 scattered_1 = _S2190;
    if(Layer_0(input_0.materialId_2, 1073741824U))
    {

#line 360
        unlit_0 = (surface_25.diffuseTransmission_1) > 0.0f;

#line 360
    }
    else
    {

#line 360
        unlit_0 = false;

#line 360
    }

#line 360
    if(unlit_0)
    {

#line 360
        float3 _S2210 = MultiscatterColor_0(input_0.materialId_2, v_10.texCoord01_0);


        if(scatterPass_0)
        {

            float measured_0 = ScatterThickness_0(input_0.hPos_0.xy, viewId_8, v_10.position_0);
            if(measured_0 >= 0.0f)
            {

#line 367
                unlitEmissive_0 = VolumeAttenuation_0(gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, measured_0);

#line 367
            }

            float3 _S2211 = ScatterLight_0(surface_25, view_65, v_10.position_0, _S2210, unlitEmissive_0);

#line 369
            return float4(_S2211, float(input_0.materialId_2 + 1U));
        }
        bool _S2212 = ScatteredLight_0(input_0.hPos_0.xy, input_0.materialId_2, scattered_1);

#line 371
        if(!_S2212)
        {

#line 372
            float3 _S2213 = ScatterLight_0(surface_25, view_65, v_10.position_0, _S2210, unlitEmissive_0);

#line 372
            scattered_1 = _S2213;

#line 371
        }

        scattered_1 = scattered_1 * ((1.0f - metallic_8) * (1.0f - surface_25.iridescence_1) * (1.0f - transmission_2) * (1.0f - ClearcoatFresnel_0(surface_25, view_65)));

#line 373
        unlitEmissive_0 = _S2190;

#line 360
    }
    else
    {

#line 377
        if(scatterPass_0)
        {
            return float4(0.0f, 0.0f, 0.0f, float(input_0.materialId_2 + 1U));
        }

#line 360
    }

#line 382
    float _S2214 = 1.0f - metallic_8;

#line 382
    surface_25.diffuseTransmissionColor_0 = surface_25.diffuseTransmissionColor_0 * (unlitEmissive_0 * _S2214 * (1.0f - transmission_2));


    float3 emissive_3 = emissive_2 * (1.0f - ClearcoatFresnel_0(surface_25, view_65));


    if(debugView_5 == 11U)
    {

#line 389
        return float4(emissive_3, color_21.w);
    }


    if(MaterialOcean_0(input_0.materialId_2))
    {

#line 393
        unlit_0 = !isFrontFace_0;

#line 393
    }
    else
    {

#line 393
        unlit_0 = false;

#line 393
    }

#line 393
    if(unlit_0)
    {
        surface_25.roughness_11 = oceanRoughness_0;
        if((surface_25.anisotropy_2) > 0.0f)
        {

#line 397
            surface_25.anisotropy_2 = oceanAnisotropy_0;

#line 396
        }

        float3 below_10 = ShadeSeaBelow_0(surface_25, view_65, v_10.position_0, oceanFoam_0);
        if(debugView_5 != 0U)
        {

#line 399
            oceanUp_0 = below_10;

#line 399
        }
        else
        {

#line 399
            oceanUp_0 = below_10 + emissive_3;

#line 399
        }

#line 399
        return float4(oceanUp_0, color_21.w);
    }



    bool dispersion_1 = transmissionSpread_0 > 0.0f;
    if(dispersion_1)
    {

#line 405
        oceanUp_0 = transmissionIor_0 + float3(- transmissionSpread_0, 0.0f, transmissionSpread_0);

#line 405
    }
    else
    {

#line 405
        oceanUp_0 = (float3)transmissionIor_0;

#line 405
    }
    float4  traced_6[int(5)];

#line 406
    uint rayIt_3 = 0U;
    for(;;)
    {

#line 407
        if(rayIt_3 < 5U)
        {
        }
        else
        {

#line 407
            break;
        }

#line 408
        traced_6[rayIt_3] = (float4)0.0f;

#line 407
        rayIt_3 = rayIt_3 + 1U;

#line 407
    }

    if(!TracedGlossyHere_0())
    {

#line 409
        if(TracedReflectionsOn_0())
        {

#line 409
            unlit_0 = true;

#line 409
        }
        else
        {

#line 409
            unlit_0 = TracedRefractionsOn_0();

#line 409
        }

#line 409
    }
    else
    {

#line 409
        unlit_0 = false;

#line 409
    }

#line 409
    if(unlit_0)
    {

#line 409
        bool _S2215 = FragmentHelper_0();

#line 409
        unlit_0 = !_S2215;

#line 409
    }
    else
    {

#line 409
        unlit_0 = false;

#line 409
    }

#line 409
    uint channel_1;

#line 409
    if(unlit_0)
    {
        float3  directions_1[int(5)];

#line 411
        rayIt_3 = 0U;
        for(;;)
        {

#line 412
            if(rayIt_3 < 5U)
            {
            }
            else
            {

#line 412
                break;
            }

#line 413
            directions_1[rayIt_3] = _S2190;

#line 412
            rayIt_3 = rayIt_3 + 1U;

#line 412
        }

        float  shares_6[int(2)];
        SharpReflections_0(surface_25, view_65, directions_1[0U], shares_6[int(0)], directions_1[1U], shares_6[int(1)]);
        bool  tracing_0[int(5)];
        tracing_0[0U] = (shares_6[int(0)]) > 0.0f;
        tracing_0[1U] = (shares_6[int(1)]) > 0.0f;

#line 418
        channel_1 = 0U;
        for(;;)
        {

#line 419
            if(channel_1 < 3U)
            {
            }
            else
            {

#line 419
                break;
            }

#line 420
            uint _S2216 = 2U + channel_1;

#line 420
            if(transmission_2 > 0.0f)
            {

#line 420
                if(dispersion_1)
                {

#line 420
                    unlit_0 = true;

#line 420
                }
                else
                {

#line 420
                    unlit_0 = channel_1 == 0U;

#line 420
                }

#line 420
            }
            else
            {

#line 420
                unlit_0 = false;

#line 420
            }

#line 420
            if(unlit_0)
            {

#line 421
                bool _S2217 = TransmittedTraced_0(normal_100, view_65, v_10.position_0, surface_25.roughness_11, oceanUp_0[channel_1], transmissionThickness_0, viewId_8, channel_1, directions_1[_S2216]);

#line 421
                _S2184 = _S2217;

#line 420
            }
            else
            {

#line 420
                _S2184 = false;

#line 420
            }

#line 420
            tracing_0[_S2216] = _S2184;

#line 419
            channel_1 = channel_1 + 1U;

#line 419
        }



        TracedFragmentRays_0(v_10.position_0, geometryNormal_20, directions_1, tracing_0, TransmissionSolid_0(transmissionThickness_0), gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, traced_6);



        if(transmission_2 > 0.0f)
        {

#line 428
            GlassLight_0(surface_25.roughness_11, dispersion_1, traced_6);

#line 427
        }

#line 409
    }

#line 431
    if(transmission_2 > 0.0f)
    {
        float3 light_60;

#line 433
        channel_1 = 0U;
        for(;;)
        {

#line 434
            if(dispersion_1)
            {

#line 434
                rayIt_3 = 3U;

#line 434
            }
            else
            {

#line 434
                rayIt_3 = 1U;

#line 434
            }

#line 434
            if(channel_1 < rayIt_3)
            {
            }
            else
            {

#line 434
                break;
            }
            float3 channelLight_0 = TransmittedLight_0(normal_100, view_65, v_10.position_0, surface_25.roughness_11, oceanUp_0[channel_1], transmissionThickness_0, gSetMaterial_gMaterialData_0[materialId_3].attenuationColor_0.xyz, gSetMaterial_gMaterialData_0[materialId_3].transmission_0.z, viewId_8, traced_6[2U + channel_1]);


            if(dispersion_1)
            {

#line 440
                light_60[channel_1] = channelLight_0[channel_1];

#line 439
            }
            else
            {
                light_60 = channelLight_0;

#line 439
            }

#line 434
            channel_1 = channel_1 + 1U;

#line 434
        }

#line 444
        surface_25.transmitted_0 = transmission_2 * _S2214 * color_21.xyz * light_60;

#line 431
    }

#line 447
    float3 shaded_0 = Shade_0(surface_25, view_65, v_10.position_0, traced_6[0U], traced_6[1U]);
    if(debugView_5 != 0U)
    {

#line 448
        oceanUp_0 = shaded_0;

#line 448
    }
    else
    {

#line 448
        oceanUp_0 = shaded_0 + scattered_1 + emissive_3;

#line 448
    }

#line 448
    return float4(oceanUp_0, color_21.w);
}


#line 8 "src/gfx/shaders/packing.slang"
uint PackR11G11B10_0(float3 color_22)
{
    uint3 bits_5 = f32tof16(clamp(color_22, (float3)0.0f, (float3)65000.0f));
    return ((((bits_5.x) >> int(4)) & 2047U) | ((((bits_5.y) >> int(4)) & 2047U) << int(11))) | ((((bits_5.z) >> int(5)) & 1023U) << int(22));
}


#line 960 "src/gfx/shaders/fragment.slang"
[shader("pixel")][earlydepthstencil]
void FragmentTransparent(VertexOutput_0 input_1, bool isFrontFace_1 : SV_IsFrontFace)
{

#line 962
    gShadingViewId_0 = gPushConstants_0.viewId_0;
    gFragmentPixel_0 = uint2(input_1.hPos_0.xy);
    gFragmentShadowMask_0 = false;
    gFragmentGiNear_0 = false;
    gFragmentGiSides_0 = false;
    gFragmentEmitters_0 = false;
    float4 color_23 = ShadeFragment_0(input_1, isFrontFace_1, false);
    float _S2218 = color_23.w;

#line 969
    if(_S2218 <= 0.0f)
    {

#line 970
        return;
    }

    uint node_3;
    InterlockedAdd(gSetGlobalBuffers_gOitCounter_0[int(0)], 1U, node_3);

#line 974
    if(node_3 >= (gPushConstants_0.oitNodeCapacity_0))
    {

#line 975
        return;
    }


    uint next_6;
    InterlockedExchange(gSetGlobalBuffers_gOitHeads_0[uint(input_1.hPos_0.y) * gPushConstants_0.framebufferWidth_0 + uint(input_1.hPos_0.x)], node_3, next_6);
    OitNode_0 result_30;
    float _S2219 = saturate(_S2218);

#line 982
    result_30.color_2 = PackR11G11B10_0(color_23.xyz * _S2219);
    result_30.alphaDepth_0 = (uint(_S2219 * 255.0f + 0.5f) << int(24)) | ((1065353216U - asuint(saturate(input_1.hPos_0.z))) >> int(6));
    result_30.next_0 = next_6;
    gSetGlobalBuffers_gOitNodes_0[node_3] = result_30;
    return;
}

