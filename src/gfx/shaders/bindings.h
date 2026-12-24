#pragma once

// the main layout's macros, which every part of shaders.slang that uses them includes (macros don't cross a module's
// files): the ray query switches (rayquery.h), and a name per field of bindings.slang's parameter blocks, the name the
// global had (see bindings.slang). slang only

#include "rayquery.h"

// gSetGlobalBuffers's fields
#define gVertexBuffer gSetGlobalBuffers.gVertexBuffer
#define gSkinVertices gSetGlobalBuffers.gSkinVertices
#define gMorphDeltas gSetGlobalBuffers.gMorphDeltas
#define gOitHeads gSetGlobalBuffers.gOitHeads
#define gOitNodes gSetGlobalBuffers.gOitNodes
#define gOitCounter gSetGlobalBuffers.gOitCounter
#define gExposureHistogram gSetGlobalBuffers.gExposureHistogram
#define gIndexBuffer gSetGlobalBuffers.gIndexBuffer
#define gBvhNodes gSetGlobalBuffers.gBvhNodes
#define gBvhTriangles gSetGlobalBuffers.gBvhTriangles
#define gVisibilityTiles gSetGlobalBuffers.gVisibilityTiles
#define gReflectionList gSetGlobalBuffers.gReflectionList
#define gLensSourceCount gSetGlobalBuffers.gLensSourceCount
#define gLensSources gSetGlobalBuffers.gLensSources
#define gOceanBeam gSetGlobalBuffers.gOceanBeam

// gSetGlobalTextures's fields
#define gTextures gSetGlobalTextures.gTextures
#define gMainStencil gSetGlobalTextures.gMainStencil
#define gGiVolumes gSetGlobalTextures.gGiVolumes
#define gVisibility gSetGlobalTextures.gVisibility
#define gAerialPerspective gSetGlobalTextures.gAerialPerspective
#define gAerialPerspectiveHistory gSetGlobalTextures.gAerialPerspectiveHistory
#define gFogVolume gSetGlobalTextures.gFogVolume
#define gFogScattering gSetGlobalTextures.gFogScattering
#define gCloudNoise gSetGlobalTextures.gCloudNoise
#define gCloudVolume gSetGlobalTextures.gCloudVolume

// gSetGlobalRwTextures's fields
#define gRWTextures gSetGlobalRwTextures.gRWTextures
#define gDepthPyramid gSetGlobalRwTextures.gDepthPyramid
#define gShadowDepthPyramid gSetGlobalRwTextures.gShadowDepthPyramid
#define gGiVolumeImages gSetGlobalRwTextures.gGiVolumeImages
#define gMainColor gSetGlobalRwTextures.gMainColor
#define gShadowTransmittanceImage gSetGlobalRwTextures.gShadowTransmittanceImage
#define gAerialPerspectiveLightImages gSetGlobalRwTextures.gAerialPerspectiveLightImages
#define gAerialPerspectiveTransmittanceImage gSetGlobalRwTextures.gAerialPerspectiveTransmittanceImage
#define gAerialPerspectiveHistoryImages gSetGlobalRwTextures.gAerialPerspectiveHistoryImages
#define gFogVolumeImage gSetGlobalRwTextures.gFogVolumeImage
#define gFogScatteringImages gSetGlobalRwTextures.gFogScatteringImages
#define gCloudNoiseImages gSetGlobalRwTextures.gCloudNoiseImages
#define gCloudVolumeImage gSetGlobalRwTextures.gCloudVolumeImage
#define gBloomLevels gSetGlobalRwTextures.gBloomLevels
#define gOceanReference gSetGlobalRwTextures.gOceanReference

// gSetGlobalSamplers's fields
#define gSamplers gSetGlobalSamplers.gSamplers

// gSetView's fields
#define gViewData gSetView.gViewData

// gSetMaterial's fields
#define gMaterialData gSetMaterial.gMaterialData
#define gTextureViews gSetMaterial.gTextureViews

// gSetModelInstances's fields
#define gModelInstances gSetModelInstances.gModelInstances
#define gLights gSetModelInstances.gLights
#define gJointMatrices gSetModelInstances.gJointMatrices
#define gMorphWeights gSetModelInstances.gMorphWeights
#define gEnvironment gSetModelInstances.gEnvironment
#define gShadowViews gSetModelInstances.gShadowViews
#define gLightShadows gSetModelInstances.gLightShadows
#define gClusterViews gSetModelInstances.gClusterViews
#define gClusters gSetModelInstances.gClusters
#define gClusterLights gSetModelInstances.gClusterLights
#define gUiBlurRects gSetModelInstances.gUiBlurRects
#define gDrawRecords gSetModelInstances.gDrawRecords
#define gCullCandidates gSetModelInstances.gCullCandidates
#define gCullJobs gSetModelInstances.gCullJobs
#define gCullViews gSetModelInstances.gCullViews
#define gCullCommands gSetModelInstances.gCullCommands
#define gCullCounts gSetModelInstances.gCullCounts
#define gCullVisibility gSetModelInstances.gCullVisibility
#define gPreviousDepth gSetModelInstances.gPreviousDepth
#define gReprojectedDepth gSetModelInstances.gReprojectedDepth
#define gCullStatistics gSetModelInstances.gCullStatistics
#define gGi gSetModelInstances.gGi
#define gGiVoxels gSetModelInstances.gGiVoxels
#define gGiVoxelEmission gSetModelInstances.gGiVoxelEmission
#define gGiRadiance gSetModelInstances.gGiRadiance
#define gGiDirect gSetModelInstances.gGiDirect
#define gGiKept gSetModelInstances.gGiKept
#define gGiAhead gSetModelInstances.gGiAhead
#define gGiWorld gSetModelInstances.gGiWorld
#define gGiRays gSetModelInstances.gGiRays
#define gGiIrradiance gSetModelInstances.gGiIrradiance
#define gGiJobs gSetModelInstances.gGiJobs
#define gGiLightCells gSetModelInstances.gGiLightCells
#define gGiLightIndices gSetModelInstances.gGiLightIndices
#define gGiProbeDepth gSetModelInstances.gGiProbeDepth
#define gGiStaticVoxels gSetModelInstances.gGiStaticVoxels
#define gGiStaticVoxelEmission gSetModelInstances.gGiStaticVoxelEmission
#define gGiFlags gSetModelInstances.gGiFlags
#define gGiStatistics gSetModelInstances.gGiStatistics
#define gAirDump gSetModelInstances.gAirDump
#define gBvhMovingNodes gSetModelInstances.gBvhMovingNodes
#define gBvhMovingTriangles gSetModelInstances.gBvhMovingTriangles
#define gEmitters gSetModelInstances.gEmitters
#define gEmitterTree gSetModelInstances.gEmitterTree
#define gGiVisibility gSetModelInstances.gGiVisibility
#define gShadowTrace gSetModelInstances.gShadowTrace
#define gShadowTraceList gSetModelInstances.gShadowTraceList
#define gShadowTraceTiles gSetModelInstances.gShadowTraceTiles
#define gGiCache gSetModelInstances.gGiCache
#define gGiCacheRecords gSetModelInstances.gGiCacheRecords
#define gGiCacheBlocks gSetModelInstances.gGiCacheBlocks
#define gGiCacheFree gSetModelInstances.gGiCacheFree
#define gEmitterData gSetModelInstances.gEmitterData
#define gEmitterReservoirs gSetModelInstances.gEmitterReservoirs
#define gUpscaleDepth gSetModelInstances.gUpscaleDepth
#define gVisibilityStatistics gSetModelInstances.gVisibilityStatistics
#define gCausticPhotons gSetModelInstances.gCausticPhotons
#define gEmitterCausticCells gSetModelInstances.gEmitterCausticCells
#define gAerialPerspectiveData gSetModelInstances.gAerialPerspectiveData
#define gLensData gSetModelInstances.gLensData
#define gLensGhosts gSetModelInstances.gLensGhosts
#define gOceanData gSetModelInstances.gOceanData
#define gOceanSpectrum gSetModelInstances.gOceanSpectrum
#define gOceanFft gSetModelInstances.gOceanFft
#define gOceanImages gSetModelInstances.gOceanImages
#define gOceanFoam gSetModelInstances.gOceanFoam
#define gOceanBreaks gSetModelInstances.gOceanBreaks
#define gOceanSpray gSetModelInstances.gOceanSpray
#define gOceanSprayCounts gSetModelInstances.gOceanSprayCounts
#define gOceanSprayDraw gSetModelInstances.gOceanSprayDraw
#define gOceanLightGrid gSetModelInstances.gOceanLightGrid
#define gOceanLightBlur gSetModelInstances.gOceanLightBlur
#define gOceanLightTexels gSetModelInstances.gOceanLightTexels
#define gOceanLightArgs gSetModelInstances.gOceanLightArgs
#if HARDWARE_RAY_QUERY
#define gBvhScene gSetModelInstances.gBvhScene
#if HARDWARE_RAY_QUERY_WATCH
#define gRayQueryWatch gSetModelInstances.gRayQueryWatch
#define gRayQueryReplay gSetModelInstances.gRayQueryReplay
#endif
#endif
