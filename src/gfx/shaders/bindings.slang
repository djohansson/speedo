// the resources the main layout binds: push constants, the layer groups' specialization constant, buffers, textures and samplers. a part of shaders.slang, which includes it after types/'s headers and sky.h
//
// a descriptor set's resources are a parameter block's fields (see docs/backends-plan.md): a descriptor set on Vulkan, an
// argument buffer on Metal, a register space's descriptor table on D3D12. the fields bind in their order (0, 1, 2...), and
// the reflection names each binding by its field (ShaderCompile's CreateLayoutBindings), which gfx binds by
// (Pipeline::SetDescriptorData), so the fields keep the names the globals had, and a define per field lets the other
// parts use them as before

// (D3D's b0 explicitly, for DXIL: where the code reads the specialization constant as a uniform, slang puts the
// implicit constant buffer of the global uniforms first, at b0, and the push constants after it, but a specialization
// compiled with the constant a literal has none; so that every binary of the layout has them where its root signature
// does. Vulkan's and Metal's code ignore it)
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL)]]
[[vk::push_constant]]
ConstantBuffer<PushConstants> gPushConstants : register(b0);

// the layer groups (SHADER_TYPES_LAYERS_*) this pipeline is specialized without: their code compiles away. 0 in the
// generic pipelines, which draw any material. a specialization constant, set at the pipeline's creation; where the format
// has none (DXIL), the shader compiler links each value in, the constant a link-time one that a module of its own
// defines (SHADER_SPECIALIZATION_CONSTANT_LINKED), or compiles each with it a literal (SHADER_SPECIALIZATION_CONSTANT_0;
// see gfx/shadercompiler.cpp's CompileSpecializations)
#if defined(SHADER_SPECIALIZATION_CONSTANT_LINKED)
extern static const uint kSkippedLayers;
#elif defined(SHADER_SPECIALIZATION_CONSTANT_0)
static const uint kSkippedLayers = SHADER_SPECIALIZATION_CONSTANT_0;
#else
[vk::constant_id(0)]
const uint kSkippedLayers = 0;
#endif

// whether this pipeline is specialized without what a frame as it is set leaves unused (SHADER_TYPES_LAYERS_WORLD and
// after it): never where the format has no specialization constants (SHADER_TARGET_NO_SPECIALIZATION_CONSTANTS: DXIL,
// where every entry point that read the constant here would be compiled again for each of its values)
bool Skipped(uint group)
{
#if defined(SHADER_TARGET_NO_SPECIALIZATION_CONSTANTS)
	return false;
#else
	return (kSkippedLayers & group) != 0u;
#endif
}

// whether a material is the sea's (MaterialData::ocean), in a pipeline not specialized without it (SHADER_TYPES_LAYERS_OCEAN)
bool MaterialOcean(MaterialData material)
{
	return !Skipped(SHADER_TYPES_LAYERS_OCEAN) && material.ocean != 0u;
}

// whether a material's layer can be drawn by this pipeline
bool Layer(MaterialData material, uint flag)
{
	return (kSkippedLayers & SHADER_TYPES_LAYERS_EXTENDED) == 0u && (material.flags & flag) != 0u;
}

struct GlobalBuffersSet
{
	StructuredBuffer<VertexP3fN3fTa4fT014fC4f> gVertexBuffer;
	StructuredBuffer<SkinVertex> gSkinVertices;
	StructuredBuffer<MorphDelta> gMorphDeltas;
	// order independent transparency (see OitNode)
	RWStructuredBuffer<uint> gOitHeads;
	RWStructuredBuffer<OitNode> gOitNodes;
	RWStructuredBuffer<uint> gOitCounter;
	// the frames' histograms, SHADER_TYPES_HISTOGRAM_BINS per frame index: auto exposure's bins, then the distances' (see
	// SHADER_TYPES_DISTANCE_BINS)
	RWStructuredBuffer<uint> gExposureHistogram;
	// the model's indices (the index buffer's), for what reads its triangles in compute (the indirect lighting's voxelizer)
	StructuredBuffer<uint> gIndexBuffer;
	// the model's BVH over what doesn't move (see gfx/bvh.h, bvh.slang): CWBVH nodes and triangles, for the indirect
	// lighting's rays (GiData::trace)
	StructuredBuffer<float4> gBvhNodes;
	StructuredBuffer<float4> gBvhTriangles;
	// the model's emissive triangles that don't move (see EmitterTriangle)
	StructuredBuffer<EmitterTriangle> gEmitters;
	// and the tree they are picked through (see EmitterNode)
	StructuredBuffer<EmitterNode> gEmitterTree;
	// the visibility buffer's tiles sorted by the kernel that shades them (see ComputeMainVisibilityClassify): the
	// specialized kernel's indirect dispatch (its thread group counts, x the tiles), the generic kernel's, then each one's
	// tiles (VisibilityTileFirst), x and y in 16 bits each
	RWStructuredBuffer<uint> gVisibilityTiles;
	// the glare's sources this frame (see ComputeFlareSources, LensSource): how many, then the sources
	RWStructuredBuffer<uint> gLensSourceCount;
	RWStructuredBuffer<LensSource> gLensSources;
};
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS)]]
ParameterBlock<GlobalBuffersSet> gSetGlobalBuffers;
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
#define gEmitters gSetGlobalBuffers.gEmitters
#define gEmitterTree gSetGlobalBuffers.gEmitterTree
#define gVisibilityTiles gSetGlobalBuffers.gVisibilityTiles
#define gLensSourceCount gSetGlobalBuffers.gLensSourceCount
#define gLensSources gSetGlobalBuffers.gLensSources

struct GlobalTexturesSet
{
	Texture2D gTextures[SHADER_TYPES_GLOBAL_TEXTURE_COUNT];
	// the main depth's stencil: its first bit marks what moves (see CommandEncoder::SetStencilReference)
	Texture2D<uint> gMainStencil;
	// the indirect lighting's voxels' resolved probes (see ComputeGiResolve), the clips stacked along z: the irradiance
	// along the axes times the weight of the probes seen (per color its faces +x, -x, +y and -y, then red's and green's +z
	// and -z, then blue's and the weight: see GiSample). sampled trilinearly, and
	// written as storage images (gGiVolumeImages), always in the general layout
	Texture3D<float4> gGiVolumes[SHADER_TYPES_GI_VOLUME_COUNT];
	// the visibility buffer (see FragmentPrepass): per pixel the draw record (marked SHADER_TYPES_VISIBILITY_EXTENDED), and the triangle
	// (SV_PrimitiveID) and the instance (by DrawRecord::primitiveBits) the pre-pass drew there, which the main pass's shading reconstructs the
	// surface from (ComputeMainVisibility)
	Texture2D<uint2> gVisibility;
	// the aerial perspective's volume (see AerialPerspectiveData): the light the air scatters toward the eye up to each
	// slice (rgb), what it lets through (rgb), and the light of the air alone, without the fog, in a coarser volume (rgb, see
	// AerialPerspectiveAirAt and SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE), the views' stacked along z, sampled trilinearly,
	// and written as storage images (gAerialPerspectiveLightImages, gAerialPerspectiveTransmittanceImage), always in the
	// general layout
	Texture3D<float4> gAerialPerspective[3];
	// its history (see ComputeAerialPerspective): each slice's light per meter (rgb) and the fog's share of it (a), kept over
	// frames, the frame's and the last's (AerialPerspectiveData::historySlot), the views' stacked along z as the volume's
	Texture3D<float4> gAerialPerspectiveHistory[2];
	// the fog's near volume (see ComputeFogIntegrate): the light the fog scatters toward the eye up to each slice (rgb) and
	// what it lets through (a), sampled trilinearly, written as a storage image (gFogVolumeImage), always in the general
	// layout; the views' stacked along z
	Texture3D<float4> gFogVolume;
	// and its cells (see ComputeFogScattering): each's light it scatters per meter (rgb) and the frames it gathers (a), kept
	// over frames, the frame's and the last's (AerialPerspectiveData::historySlot)
	Texture3D<float4> gFogScattering[2];
	// the clouds' noises (see ComputeCloudNoise): their shape's and their detail's, tiling, sampled through the default
	// sampler (SHADER_TYPES_DEFAULT_SAMPLER), written once as storage images (gCloudNoiseImages)
	Texture3D<float4> gCloudNoise[2];
	// the clouds' volume (see ComputeCloudVolume): their density and their columns' depths about the eye, its levels
	// stacked along z, sampled trilinearly, written as a storage image (gCloudVolumeImage), always in the general layout
	Texture3D<float4> gCloudVolume;
};
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES)]]
ParameterBlock<GlobalTexturesSet> gSetGlobalTextures;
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

struct GlobalRwTexturesSet
{
	RWTexture2D gRWTextures[SHADER_TYPES_GLOBAL_RW_TEXTURE_COUNT];
	// the depth pyramid's levels (see SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT): read as storage images too, so of a format
	// (reading without one needs shaderStorageImageReadWithoutFormat, which KosmicKrisp lacks)
	[[vk::image_format("r32f")]] RWTexture2D<float> gDepthPyramid[SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT];
	[[vk::image_format("r32f")]] RWTexture2D<float> gShadowDepthPyramid[SHADER_TYPES_SHADOW_DEPTH_PYRAMID_LEVEL_COUNT];
	[[vk::image_format("rgba16f")]] RWTexture3D<float4> gGiVolumeImages[SHADER_TYPES_GI_VOLUME_COUNT];
	// the main color, which the visibility buffer's shading writes (see ComputeMainVisibility)
	[[vk::image_format("rgba16f")]] RWTexture2D<float4> gMainColor;
	// the shadow transmittance (SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE), which the caustics' photons start from and their
	// light goes in (see ComputeCaustics)
	[[vk::image_format("rgba16f")]] RWTexture2D<float4> gShadowTransmittanceImage;
	// (the light's two, the volume's and the air's, written only: without a format, which is the device's, three floats
	// in 32 bits where it writes them, see Renderer::InternalFitVolumes)
	WTexture3D<float4> gAerialPerspectiveLightImages[2];
	[[vk::image_format("rgba16f")]] RWTexture3D<float4> gAerialPerspectiveTransmittanceImage;
	[[vk::image_format("rgba16f")]] RWTexture3D<float4> gAerialPerspectiveHistoryImages[2];
	[[vk::image_format("rgba16f")]] RWTexture3D<float4> gFogVolumeImage;
	[[vk::image_format("rgba16f")]] RWTexture3D<float4> gFogScatteringImages[2];
	[[vk::image_format("rgba8")]] RWTexture3D<float4> gCloudNoiseImages[2];
	[[vk::image_format("rgba16f")]] RWTexture3D<float4> gCloudVolumeImage;
	// the bloom's levels (see ComputeBloomDown), a storage view per level of its chain (SHADER_TYPES_BLOOM_TEXTURE sampled)
	[[vk::image_format("rgba16f")]] RWTexture2D<float4> gBloomLevels[SHADER_TYPES_BLOOM_LEVEL_COUNT];
	// the sea's path traced reference's image (see ComputeOceanReference): each pixel's paths' mean (rgb) and how many they
	// are (a), read and written in place
	[[vk::image_format("rgba16f")]] RWTexture2D<float4> gOceanReference;
};
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES)]]
ParameterBlock<GlobalRwTexturesSet> gSetGlobalRwTextures;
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

struct GlobalSamplersSet
{
	SamplerState gSamplers[SHADER_TYPES_GLOBAL_SAMPLER_COUNT];
};
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS)]]
ParameterBlock<GlobalSamplersSet> gSetGlobalSamplers;
#define gSamplers gSetGlobalSamplers.gSamplers

struct ViewSet
{
	StructuredBuffer<ViewData> gViewData[SHADER_TYPES_FRAME_COUNT];
};
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW)]]
ParameterBlock<ViewSet> gSetView;
#define gViewData gSetView.gViewData

struct MaterialSet
{
	StructuredBuffer<MaterialData> gMaterialData;
	StructuredBuffer<TextureView> gTextureViews;
};
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL)]]
ParameterBlock<MaterialSet> gSetMaterial;
#define gMaterialData gSetMaterial.gMaterialData
#define gTextureViews gSetMaterial.gTextureViews

struct ModelInstancesSet
{
	StructuredBuffer<ModelInstance> gModelInstances[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<LightData> gLights;
	StructuredBuffer<float4x4> gJointMatrices[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<float> gMorphWeights[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<EnvironmentData> gEnvironment;
	// the shadows' views, and each light's first (see ShadowData)
	StructuredBuffer<ShadowData> gShadowViews[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<uint> gLightShadows[SHADER_TYPES_FRAME_COUNT];
	// clustered lighting (see SHADER_TYPES_CLUSTER_COUNT): per view its clusters' slicing, per cluster its range of light
	// indices, and the indices
	StructuredBuffer<ClusterView> gClusterViews[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<uint2> gClusters[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<uint> gClusterLights[SHADER_TYPES_FRAME_COUNT];
	// the ui's frosted panels (see UiBlurRect)
	StructuredBuffer<UiBlurRect> gUiBlurRects[SHADER_TYPES_FRAME_COUNT];
	// the frame's draws' per draw values (see DrawRecord)
	StructuredBuffer<DrawRecord> gDrawRecords[SHADER_TYPES_FRAME_COUNT];
	// the gpu's culling of the frame's draws (see CullCandidate, ComputeCull)
	StructuredBuffer<CullCandidate> gCullCandidates[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<CullJob> gCullJobs[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<CullView> gCullViews[SHADER_TYPES_FRAME_COUNT];
	RWStructuredBuffer<DrawIndexedIndirectCommand> gCullCommands[SHADER_TYPES_FRAME_COUNT];
	RWStructuredBuffer<uint> gCullCounts[SHADER_TYPES_FRAME_COUNT];
	// per draw and main view, whether it was seen (1) the last frame that culled it: one buffer, frames run in order
	RWStructuredBuffer<uint> gCullVisibility;
	// the depth reprojection (see ComputeDepthSave, ComputeDepthReproject): the last frame's depth of what doesn't move (0,
	// the far plane, where something moved), a float per pixel, and the frame's depth reprojected from it, a float's bits
	// per pixel (an atomic maximum, the nearest being the largest, the depth reversed: depths are positive, so their bits
	// order as they do)
	RWStructuredBuffer<float> gPreviousDepth;
	RWStructuredBuffer<uint> gReprojectedDepth;
	// what the occlusion culling decided (SHADER_TYPES_CULL_STATISTIC_*), host visible, per frame index
	RWStructuredBuffer<uint> gCullStatistics[SHADER_TYPES_FRAME_COUNT];
	// the indirect lighting (see GiData): its parameters per frame index, the voxels, their radiance (rgba16f: radiance times
	// occupancy, and occupancy) by level, the probes' rays of the frame (rgba16f: the radiance along each, and the distance
	// to what it meets in probe spacings) per probe and ray, and the probes' irradiance (an ambient cube: a float4 per face,
	// +x, -x, +y, -y, +z, -z, rgb; face 0's w the frames the probe has accumulated, 1's its noise, 2 to 4's its offset, 5's
	// the share of its rays that met a surface's back, blended: inside above kGiInsideShare), in two halves (see
	// GiData::probeFirst)
	StructuredBuffer<GiData> gGi[SHADER_TYPES_FRAME_COUNT];
	RWStructuredBuffer<GiVoxel> gGiVoxels;
	// a voxel's radiance, a uint2 each at GiData::voxelFirst: the frame's, the static voxels' direct, and its part the
	// lights don't change (see GiData::voxelFirst)
	RWStructuredBuffer<uint2> gGiRadiance;
	RWStructuredBuffer<uint2> gGiDirect;
	RWStructuredBuffer<uint2> gGiKept;
	// and how far a voxel's surface cache entry's last samples are ahead of its whole mean (see GiCacheUpdate): a float each
	RWStructuredBuffer<uint> gGiAhead;
	// the world cache (docs/world-cache-plan.md, GiData::worldOn): its counters, cells and a frame's slots of sums, uints (see
	// GiWorldCellWord, GiWorldSlotWord)
	RWStructuredBuffer<uint> gGiWorld;
	RWStructuredBuffer<uint2> gGiRays;
	RWStructuredBuffer<float4> gGiIrradiance;
	// what the voxelizer reads (a uint4 per run of triangles: its first triangle of all, first index, DrawRecord and
	// instance count), and the lights per cell of the volume, per frame index
	StructuredBuffer<uint4> gGiJobs[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<uint2> gGiLightCells[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<uint> gGiLightIndices[SHADER_TYPES_FRAME_COUNT];
	// the probes' depth maps (see SHADER_TYPES_GI_DEPTH_SIDE: half2 per texel, the mean distance and the mean of its square),
	// in two halves as the irradiance
	RWStructuredBuffer<uint> gGiProbeDepth; // per texel: the mean distance, its spread and the nearest (see GiPackDepth)
	// the static voxels kept, which the clips that move shift theirs from (see ComputeGiShift)
	RWStructuredBuffer<GiVoxel> gGiStaticVoxels;
	// per block of voxels of each clip, whether anything is voxelized near it (see SHADER_TYPES_GI_FLAG_LEVEL)
	RWStructuredBuffer<uint> gGiFlags;
	// what the probes' update counts (SHADER_TYPES_GI_STATISTIC_*), host visible, per frame index
	RWStructuredBuffer<uint> gGiStatistics[SHADER_TYPES_FRAME_COUNT];
	// the gpu's air at world's probes (SPEEDO_AIR_DUMP, see ComputeAirProbes), host visible, per frame index
	RWStructuredBuffer<AirDump> gAirDump[SHADER_TYPES_FRAME_COUNT];
	// the BVH of what of the model moves (see gfx::bvh::Moving), per frame index: its nodes and triangles (GiData::bvhMoving)
	StructuredBuffer<float4> gBvhMovingNodes[SHADER_TYPES_FRAME_COUNT];
	StructuredBuffer<float4> gBvhMovingTriangles[SHADER_TYPES_FRAME_COUNT];
	// which of each voxel's 8 probes see it, traced through the BVHs (see ComputeGiResolve), in two halves (this frame's and
	// the last's, see GiData::visibilityFirst)
	RWStructuredBuffer<uint> gGiVisibility;
	// the frame's traced shadows (see ShadowTraceData), per frame index
	StructuredBuffer<ShadowTraceData> gShadowTrace[SHADER_TYPES_FRAME_COUNT];
	// the pixels the traced shadows' rays are traced for (see ComputeShadowClassify): a count, then the pixels
	RWStructuredBuffer<uint> gShadowTraceList;
	// per 8x8 tile, whether it is within the filter's reach of a traced pixel (see ComputeShadowClassify)
	RWStructuredBuffer<uint> gShadowTraceTiles;
	// the surface cache (see GiCacheEntry): per voxel near a surface, the irradiance along the axes its own rays saw,
	// accumulated over frames, 3 uint4 an entry, in pages of a block's 64 entries (GiData::cachePageCapacity); the
	// filter's records of this frame's active blocks, in two halves (GiData::cacheRecordCapacity); the blocks' pages and
	// records (GiData::cacheTableFirst); and the free pages (the count, the records taken this frame, then the pages: see
	// GiCachePopPage)
	RWStructuredBuffer<uint4> gGiCache;
	RWStructuredBuffer<uint4> gGiCacheRecords;
	RWStructuredBuffer<uint> gGiCacheBlocks;
	RWStructuredBuffer<uint> gGiCacheFree;
	// the frame's emitters (see EmitterData), per frame index
	StructuredBuffer<EmitterData> gEmitterData[SHADER_TYPES_FRAME_COUNT];
	// the emitters' reservoirs per traced pixel (see EmitterReservoir): the frame's before their spatial reuse, then the
	// frame's and the last frame's after it, by the frame's parity (EmitterData::frame)
	RWStructuredBuffer<uint4> gEmitterReservoirs;
	// temporal upscaling's reconstructed previous depth (see ComputeUpscaleReconstruct): per render pixel the nearest depth
	// of the points that were there the last frame, a float's bits (an atomic maximum: the depth reversed), cleared to the
	// far plane each frame
	RWStructuredBuffer<uint> gUpscaleDepth;
	// how the visibility buffer's tiles were sorted (SHADER_TYPES_VISIBILITY_STATISTIC_*), host visible, per frame index: what decides whether
	// the next frames sort them (see Renderer::myVisibilityPlainShare)
	RWStructuredBuffer<uint> gVisibilityStatistics[SHADER_TYPES_FRAME_COUNT];
	// the caustics' photons' light as they land, per texel of the shadow transmittance and channel, in fixed point (see
	// SHADER_TYPES_SHADOWS_CAUSTICS), emptied each frame they are traced in
	RWStructuredBuffer<uint> gCausticPhotons;
	// the cells of the world the emitters' caustics' photons land in (see EmitterData::causticCellCount), kept from frame
	// to frame
	RWStructuredBuffer<uint> gEmitterCausticCells;
	// the frame's aerial perspective (see AerialPerspectiveData), per frame index
	StructuredBuffer<AerialPerspectiveData> gAerialPerspectiveData[SHADER_TYPES_FRAME_COUNT];
	// the views' cameras' lenses (see LensData): what the Lens pass and the flares take, per frame index, a view's each
	// (gLensData[frame][view], see LensOfView)
	StructuredBuffer<LensData> gLensData[SHADER_TYPES_FRAME_COUNT];
	// and their ghosts (see LensGhost), per frame index: a view's LensData::ghostCount from the view times
	// SHADER_TYPES_LENS_GHOST_COUNT
	StructuredBuffer<LensGhost> gLensGhosts[SHADER_TYPES_FRAME_COUNT];
	// the ocean (see OceanData), per frame index
	StructuredBuffer<OceanData> gOceanData[SHADER_TYPES_FRAME_COUNT];
	// its cascades' spectra (see ComputeOceanSpectrum), kept while its settings don't change
	RWStructuredBuffer<float4> gOceanSpectrum;
	// the frame's fields transformed along x (see ComputeOceanRows), and the foam's steps' (ComputeOceanFoamRows)
	RWStructuredBuffer<float2> gOceanFft;
	// the cascades' images' texels as ComputeOceanColumns writes them (an RGBA16F texel's bytes each), and then the whitecaps'
	// of the cascade the whitecap scale cuts, which the renderer copies into the images
	RWStructuredBuffer<uint2> gOceanImages[SHADER_TYPES_OCEAN_CASCADE_COUNT * SHADER_TYPES_OCEAN_IMAGE_COUNT + 1u];
	// the foam's texels as ComputeOceanFoamColumns writes them (as gOceanImages'): what their foam covers at the frame's time,
	// which the renderer copies into the foam's images
	RWStructuredBuffer<uint2> gOceanFoam[SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT];
	// each foam texel's last whitecap, kept (see OceanBreakPack): its steps since the last step it was one, the steps from its
	// first to that last, and how old its foam was as it began, the foam cascades' texels one after the other: when it broke,
	// which the foam's cover arrives by and the spray's bursts are born in (see ComputeOceanSpray)
	RWStructuredBuffer<uint> gOceanBreaks;
	// the spray's bursts (see OceanSprayBurst), each group's live ones at the start of its slots, their counts and the draw's
	// arguments (see SHADER_TYPES_OCEAN_SPRAY_STARTS), as ComputeOceanSpray and ComputeOceanSprayCount write them
	RWStructuredBuffer<OceanSprayBurst> gOceanSpray;
	RWStructuredBuffer<uint> gOceanSprayCounts;
	RWStructuredBuffer<uint> gOceanSprayDraw;
	// the Ocean Light volume's grid of the surface's points as ComputeOceanLightGrid leaves it for its draw (see
	// OceanLightVertex), two a point: where the point is (m: across from the volume's corner, and its height over the mean
	// level) and its beam's share of the light (w), and the direction the light goes on in, refracted (xyz)
	RWStructuredBuffer<float4> gOceanLightGrid;
	// its blur's (see ComputeOceanLightBlurX, ComputeOceanLightBlurY): the drawn slices blurred along x, a texel's two
	// Gaussians' (half floats, the sharp part's in the low bits); and then along y, the parts by their shares, two texels'
	// half floats a word (the left's in the low bits), which the renderer copies into the image LightWater reads
	RWStructuredBuffer<uint> gOceanLightBlur;
	RWStructuredBuffer<uint> gOceanLightTexels;
#if HARDWARE_RAY_QUERY
	// where the device's ray queries trace instead (see gfx/accelerationstructures.h), its top level structure per frame index:
	// what doesn't move (gBvhTriangles' triangles) and what moves (gBvhMovingTriangles[frame]'s), see BvhTraceScene. last, as
	// the watch's, so that the other bindings are the same with ray queries and without
	RaytracingAccelerationStructure gBvhScene[SHADER_TYPES_FRAME_COUNT];
#if HARDWARE_RAY_QUERY_WATCH
	// diagnostic: what the ray queries do, host visible (see SHADER_TYPES_RAY_QUERY_WATCH_BEGUN)
	RWStructuredBuffer<uint> gRayQueryWatch;
	// diagnostic: the rays replayed (see ComputeRayQueryReplay): their count in the first's x, then two a ray
	StructuredBuffer<float4> gRayQueryReplay;
#endif
#endif
};
[[vk::binding(0, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES)]]
ParameterBlock<ModelInstancesSet> gSetModelInstances;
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
#define gGiFlags gSetModelInstances.gGiFlags
#define gGiStatistics gSetModelInstances.gGiStatistics
#define gAirDump gSetModelInstances.gAirDump
#define gBvhMovingNodes gSetModelInstances.gBvhMovingNodes
#define gBvhMovingTriangles gSetModelInstances.gBvhMovingTriangles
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
#if HARDWARE_RAY_QUERY
#define gBvhScene gSetModelInstances.gBvhScene
#if HARDWARE_RAY_QUERY_WATCH
#define gRayQueryWatch gSetModelInstances.gRayQueryWatch
#define gRayQueryReplay gSetModelInstances.gRayQueryReplay
#endif
#endif
