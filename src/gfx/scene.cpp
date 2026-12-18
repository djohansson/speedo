#include "scene.h"

#include <core/application.h>
#include <core/assert.h>
#include <core/file.h>
#include <core/glm_extra.h>
#include <core/math.h>
#include <core/profiling.h>
#include <core/runtimings.h>
#include <core/task.h>
#include <core/taskexecutor.h>
#include <core/time.h>
#include <gfx/accelerationstructures.h>
#include <gfx/environment.h>
#include <gfx/environmentbrdf.h>
#include <gfx/environmentfilter.h>
#include <gfx/framegraph.h>
#include <gfx/lens.h>
#include <gfx/gpu.h>
#include <gfx/graphicsqueue.h>
#include <gfx/asset.h>
#include <gfx/model.h>
#include <gfx/ocean.h>
#include <gfx/rayquerywatch.h>
#include <gfx/renderer.h>
#include <gfx/renderoutput.h>
#include <gfx/shadercompiler.h>
#include <gfx/shaderlayouts.h>
#include <gfx/shaderloader.h>
#include <asset/shaders/vertex.h>
#include <gfx/shaders/types/draws.h>
#include <gfx/shaders/types/frame.h>
#include <gfx/shaders/types/gi.h>
#include <gfx/shaders/types/lens.h>
#include <gfx/shaders/types/lights.h>
#include <gfx/shaders/types/materials.h>
#include <gfx/shaders/types/ocean.h>
#include <gfx/shaders/types/sky.h>
#include <gfx/shaders/types/slots.h>
#include <gfx/shaders/types/view.h>
#include <gfx/texture.h>
#include <gfx/views.h>
#include <world/bodies.h>
#include <platform/capi.h>
#include <rhi/capi.h>

#include <uuid.h>
#include <xxhash.h>

#include <glm/glm.hpp>
#include <glm/gtc/constants.hpp>
#include <glm/gtc/packing.hpp>
#include <glm/gtc/type_ptr.hpp>

#include <algorithm>
#include <bit>
#include <array>
#include <atomic>
#include <charconv>
#include <chrono>
#include <expected>
#include <cmath>
#include <cstddef>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <format>
#include <functional>
#include <limits>
#include <memory>
#include <mutex>
#include <optional>
#include <print>
#include <span>
#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

// the layers a material draws: those on at rest, and those an animation turns on (KHR_animation_pointer: a factor that
// animates up from 0)
struct MaterialLayers
{
	bool clearcoat = false;
	bool sheen = false;
	bool transmission = false;
	bool anisotropy = false;
	bool iridescence = false;
	bool diffuseTransmission = false;
	bool retroreflection = false;
	bool volumeScatter = false;
};

// the glossy reflections' stride in effect (see Scene::Settings::reflectionStride): the setting's (1, 2 or 4), or with 0
// the device's, every 2nd pixel each way with ray queries (Bistro by day at 1440p, device quality, RTX 4070 Ti SUPER:
// Reflection Trace 6.7 ms at every pixel, 2.1 at every 2nd, the picture alike) and every 4th through the BVHs, whose rays
// cost many times theirs (Bistro at night at 1440p balanced, M4 Pro: 64 ms a frame at every pixel)
[[nodiscard]] static uint32_t ReflectionStrideOf(uint32_t setting, bool rayQueries)
{
	constexpr uint32_t kRayQueryReflectionStride = 2;
	constexpr uint32_t kBvhReflectionStride = 4;
	if (setting == 0)
		return rayQueries ? kRayQueryReflectionStride : kBvhReflectionStride;
	return std::bit_floor(std::clamp<uint32_t>(setting, 1, 4));
}

// the final gather's stride in effect (see Scene::Settings::giGatherStride): the setting's (1, 2 or 4), or with 0 the
// quality's
[[nodiscard]] static uint32_t GatherStrideOf(uint32_t setting, const gi::Quality& quality)
{
	if (setting == 0)
		return quality.gatherStride;
	return std::bit_floor(std::clamp<uint32_t>(setting, 1, 4));
}

// whether the shaders trace through the device's ray queries (see Scene::Settings::hardwareRayQueries): the setting's where
// the device has them, or with -1 the default: the ray queries, but on macOS only with SPEEDO_RAY_QUERY=1 (Metal's ray
// tracing restarts the gpu now and then; the device enables them anyway, so that the ray tracing panel can choose them)
[[nodiscard]] static bool HardwareRayQueriesOf(int32_t setting, bool supported)
{
	if (!supported)
		return false;
	if (setting >= 0)
		return setting != 0;
#if defined(__APPLE__)
	const char* rayQuery = std::getenv("SPEEDO_RAY_QUERY");
	return rayQuery != nullptr && std::string_view(rayQuery) == "1";
#else
	return true;
#endif
}

// whether a ray traced feature whose default goes by the device is on (Scene::Settings::fragmentReflections): the
// setting's (1 or 0), or with -1 the device's, on with ray queries and off through the
// BVHs, where it can still be turned on
[[nodiscard]] static bool RayTracedOn(int32_t setting, bool rayQueries)
{
	return setting < 0 ? rayQueries : setting != 0;
}

// how many transmissive surfaces a path goes through at most (see Scene::Settings::glassSurfaceCount): the setting's (1 to
// SHADER_TYPES_GLASS_SURFACE_MOST), or with 0 the device's, SHADER_TYPES_CAUSTIC_SURFACE_COUNT with ray queries and half
// of them through the BVHs
[[nodiscard]] static uint32_t GlassSurfaceCountOf(uint32_t setting, bool rayQueries)
{
	if (setting == 0)
		return rayQueries ? SHADER_TYPES_CAUSTIC_SURFACE_COUNT : SHADER_TYPES_CAUSTIC_SURFACE_COUNT / 2;
	return std::clamp<uint32_t>(setting, 1, SHADER_TYPES_GLASS_SURFACE_MOST);
}

[[nodiscard]] static MaterialLayers LayersOf(const ModelDesc& desc, size_t materialIndex)
{
	const auto& material = desc.materials[materialIndex];
	MaterialLayers layers{
		.clearcoat = material.clearcoat > 0.0F,
		.sheen = glm::any(glm::greaterThan(material.sheenColor, glm::vec3(0.0F))),
		.transmission = material.transmission > 0.0F,
		.anisotropy = material.anisotropy > 0.0F,
		.iridescence = material.iridescence > 0.0F,
		.diffuseTransmission = material.diffuseTransmission > 0.0F,
		.retroreflection = material.retroreflection > 0.0F,
		.volumeScatter = material.volumeScatter};
	for (const auto& target : desc.animation.pointerTargets)
	{
		if (target.kind != ScenePointerTarget::Kind::kMaterial || target.index != materialIndex)
			continue;
		switch (MaterialProperty{target.property})
		{
		case MaterialProperty::kClearcoat: layers.clearcoat = true; break;
		case MaterialProperty::kSheenColor: layers.sheen = true; break;
		case MaterialProperty::kTransmission: layers.transmission = true; break;
		case MaterialProperty::kAnisotropy: layers.anisotropy = true; break;
		case MaterialProperty::kIridescence: layers.iridescence = true; break;
		case MaterialProperty::kDiffuseTransmission: layers.diffuseTransmission = true; break;
		default: break;
		}
	}
	return layers;
}



// what the descriptor sets of the pipeline (see shaders/types/slots.h) are allocated from: room for many copies of the
// global arrays, since every change to one takes a new descriptor set
static std::vector<DescriptorPoolSize> DescriptorPoolSizes()
{
	constexpr uint32_t kGlobalResourceBaseCount = 128;
	constexpr uint32_t kBufferBaseCount = kGlobalResourceBaseCount * 1024;

	return {
		{.type = rhi::DescriptorType::kSampler, .count = kGlobalResourceBaseCount * SHADER_TYPES_GLOBAL_SAMPLER_COUNT},
		{.type = rhi::DescriptorType::kCombinedImageSampler, .count = kGlobalResourceBaseCount * SHADER_TYPES_GLOBAL_SAMPLER_COUNT},
		{.type = rhi::DescriptorType::kSampledImage,
		 // gTextures, gMainStencil, gGiVolumes, gVisibility, gAerialPerspective, gAerialPerspectiveHistory, gFogVolume,
		 // gFogScattering, gCloudNoise and gCloudVolume
		 .count = kGlobalResourceBaseCount * (SHADER_TYPES_GLOBAL_TEXTURE_COUNT + 1 + SHADER_TYPES_GI_VOLUME_COUNT + 1 + 3 + 2 + 1 + 2 + 2 + 1)},
		{.type = rhi::DescriptorType::kStorageImage,
		 // gRWTextures, gDepthPyramid, gShadowDepthPyramid, gGiVolumeImages, gMainColor, gShadowTransmittanceImage,
		 // gAerialPerspectiveLightImages, gAerialPerspectiveTransmittanceImage, gAerialPerspectiveHistoryImages,
		 // gFogVolumeImage, gFogScatteringImages, gCloudNoiseImages, gCloudVolumeImage and gOceanReference
		 .count = kGlobalResourceBaseCount * (SHADER_TYPES_GLOBAL_RW_TEXTURE_COUNT + SHADER_TYPES_DEPTH_PYRAMID_LEVEL_COUNT +
											  SHADER_TYPES_SHADOW_DEPTH_PYRAMID_LEVEL_COUNT + SHADER_TYPES_GI_VOLUME_COUNT + 2 + 2 + 1 + 2 + 1 + 2 + 2 + 1 + 1)},
		{.type = rhi::DescriptorType::kUniformTexelBuffer, .count = kBufferBaseCount},
		{.type = rhi::DescriptorType::kStorageTexelBuffer, .count = kBufferBaseCount},
		{.type = rhi::DescriptorType::kUniformBuffer, .count = kBufferBaseCount},
		{.type = rhi::DescriptorType::kStorageBuffer, .count = kBufferBaseCount},
		{.type = rhi::DescriptorType::kUniformBufferDynamic, .count = kBufferBaseCount},
		{.type = rhi::DescriptorType::kStorageBufferDynamic, .count = kBufferBaseCount},
		{.type = rhi::DescriptorType::kInputAttachment, .count = kBufferBaseCount},
		// gBvhScene, a frame index's each, in a set of the model's buffers, which takes a new one whenever one of them
		// changes: as many as of the buffers (the pipeline leaves the type out where the device has no ray queries)
		{.type = rhi::DescriptorType::kAccelerationStructure, .count = kBufferBaseCount},
	};
}


// material 0 is the default material, for models (or parts of them) without one: it samples this slot, which opening an
// image replaces
static constexpr uint32_t kMaterialTextureId = SHADER_TYPES_MATERIAL_TEXTURE;

// the loaded model's materials are 1 and up, and their textures are in the slots from here up: past the renderer's and
// the scene's own, types/slots.h's list of them (an enum, which keeps every slot apart)
static constexpr uint32_t kModelTextureFirstSlot = SHADER_TYPES_FIXED_TEXTURE_COUNT;

static constexpr uint32_t kModelTextureMaxCount = SHADER_TYPES_GLOBAL_TEXTURE_COUNT - kModelTextureFirstSlot;

static constexpr uint32_t kDefaultSamplerId = SHADER_TYPES_DEFAULT_SAMPLER;

// the sampler slots a model's samplers go in: all but the default's and the clamping one's
// (SHADER_TYPES_CLAMP_SAMPLER)
static_assert(kDefaultSamplerId != SHADER_TYPES_CLAMP_SAMPLER);

static constexpr auto kModelSamplerSlots = []
{
	std::array<uint32_t, SHADER_TYPES_GLOBAL_SAMPLER_COUNT - 2> slots{};
	for (uint32_t slot = 0, slotIt = 0; slot < SHADER_TYPES_GLOBAL_SAMPLER_COUNT; slot++)
		if (slot != kDefaultSamplerId && slot != SHADER_TYPES_CLAMP_SAMPLER)
			slots[slotIt++] = slot;
	return slots;
}();

// the specular's environment table's size, as the shaders know it
static_assert(SHADER_TYPES_ENVIRONMENT_BRDF_SIZE == kEnvironmentBrdfSize);

// what makes texture views the same, to share them: the transform by its bits, so that the key hashes as bytes
struct TextureViewKey
{
	uint32_t textureSlot = 0;
	uint32_t samplerSlot = 0;
	uint32_t texCoord = 0;
	std::array<uint32_t, 6> transform{};
	// 1 + the TextureRef::animatedTransform of a texture whose transform animates (its view is its own), else 0
	uint32_t animated = 0;
	uint32_t flags = 0; // TextureView::flags

	[[nodiscard]] bool operator==(const TextureViewKey&) const = default;
};

static_assert(std::has_unique_object_representations_v<TextureViewKey>, "TextureViewKey is hashed as bytes");


struct TextureViewKeyHash
{
	using is_avalanching = void; //NOLINT(readability-identifier-naming)

	[[nodiscard]] uint64_t operator()(const TextureViewKey& key) const noexcept { return XXH3_64bits(&key, sizeof(key)); }
};


// a view of a texture slot with a sampler slot, as a TextureRef samples it
[[nodiscard]] static TextureView MakeTextureView(uint32_t textureSlot, uint32_t samplerSlot, const TextureRef& ref, uint32_t flags = 0)
{
	const auto& tRef = ref.transform;
	return TextureView{
		.uTransform = {tRef[0], tRef[1], tRef[2], 0.0F},
		.vTransform = {tRef[3], tRef[4], tRef[5], 0.0F},
		.textureId = textureSlot,
		.samplerId = samplerSlot,
		.texCoordSet = ref.texCoord,
		.flags = flags,};
}


// a material's textures, null where it has none (or it failed to load)
struct MaterialTextures
{
	Texture diffuse;
	Texture alpha;
	Texture normal;
	Texture emissive;
	Texture occlusion;
	Texture metallicRoughness;
	Texture specular;
	Texture specularColor;
	Texture clearcoat;
	Texture clearcoatRoughness;
	Texture clearcoatNormal;
	Texture sheenColor;
	Texture sheenRoughness;
	Texture transmission;
	Texture thickness;
	Texture anisotropy;
	Texture iridescence;
	Texture iridescenceThickness;
	Texture diffuseTransmission;
	Texture diffuseTransmissionColor;
	Texture retroreflection;
	Texture multiscatterColor;
};


// the installed model's materials as uploaded (gMaterialData from 1), and its texture views whose transforms animate
// (KHR_animation_pointer), which ApplyPointerValues patches. draw thread only.
struct AnimatedTextureView
{
	uint32_t view = 0; // in gTextureViews
	uint32_t target = 0; // its offset's ScenePointerTarget (see TextureRef::animatedTransform)
	TextureView data; // as uploaded
};


// a material value a KHR_animation_pointer channel sets (see ScenePointerTarget::Kind::kMaterial), into its MaterialData
static void ApplyMaterialProperty(MaterialData& data, const ModelMaterial& desc, MaterialProperty property, std::span<const float> v, float scale)
{
	auto copy = [&v](float* out, size_t count) { std::copy_n(v.begin(), std::min(count, v.size()), out); };
	if (v.empty())
		return;
	switch (property)
	{
	case MaterialProperty::kBaseColor: copy(data.color, 4); break;
	case MaterialProperty::kEmissive:
		for (size_t channel = 0; channel < std::min<size_t>(3, v.size()); channel++)
			data.emissive[channel] = v[channel] * scale;
		break;
	case MaterialProperty::kMetallic:
		if (!desc.specularGlossiness)
			data.metallic = v[0];
		break;
	case MaterialProperty::kRoughness:
		if (!desc.specularGlossiness)
			data.roughness = v[0];
		break;
	case MaterialProperty::kAlphaCutoff:
		if (desc.alphaCutoff > 0.0F) // only masked materials test it
			data.alphaCutoff = v[0];
		break;
	case MaterialProperty::kNormalScale: data.normalScale = v[0]; break;
	case MaterialProperty::kOcclusionStrength: data.emissive[3] = v[0]; break;
	case MaterialProperty::kSpecular: data.specular = v[0]; break;
	case MaterialProperty::kSpecularColor: copy(data.specularColor, 3); break;
	case MaterialProperty::kIor: data.specularColor[3] = v[0]; break;
	case MaterialProperty::kClearcoat: data.clearcoat[0] = v[0]; break;
	case MaterialProperty::kClearcoatRoughness: data.clearcoat[1] = v[0]; break;
	case MaterialProperty::kClearcoatNormalScale: data.clearcoat[2] = v[0]; break;
	case MaterialProperty::kSheenColor: copy(data.sheen, 3); break;
	case MaterialProperty::kSheenRoughness: data.sheen[3] = v[0]; break;
	case MaterialProperty::kTransmission: data.transmission[0] = v[0]; break;
	case MaterialProperty::kThickness: data.transmission[1] = v[0]; break;
	case MaterialProperty::kAttenuationDistance: data.transmission[2] = v[0]; break;
	case MaterialProperty::kDispersion: data.transmission[3] = v[0]; break;
	case MaterialProperty::kAttenuationColor: copy(data.attenuationColor, 3); break;
	case MaterialProperty::kAnisotropy: data.anisotropy[0] = v[0]; break;
	case MaterialProperty::kIridescence: data.iridescence[0] = v[0]; break;
	case MaterialProperty::kIridescenceIor: data.iridescence[1] = v[0]; break;
	case MaterialProperty::kIridescenceThicknessMin: data.iridescence[2] = v[0]; break;
	case MaterialProperty::kIridescenceThicknessMax: data.iridescence[3] = v[0]; break;
	case MaterialProperty::kDiffuseTransmission: data.diffuseTransmission[3] = v[0]; break;
	case MaterialProperty::kDiffuseTransmissionColor: copy(data.diffuseTransmission, 3); break;
	case MaterialProperty::kAnisotropyRotation:
		data.anisotropy[1] = core::Cos(v[0]);
		data.anisotropy[2] = core::Sin(v[0]);
		break;
	case MaterialProperty::kEmissiveStrength: break; // with kEmissive
	}
}


// a material's defaults: white, untextured, rough, dielectric, with the default specular (ior 1.5, white)
[[nodiscard]] static MaterialData DefaultMaterialData()
{
	MaterialData material{};
	std::ranges::fill(material.color, 1.0F);
	material.specularColor[0] = material.specularColor[1] = material.specularColor[2] = 1.0F;
	material.specularColor[3] = 1.5F;
	material.roughness = 1.0F;
	material.specular = 1.0F;
	return material;
}

// the sea's material, the scene's own (in gMaterialData after the installed model's, see Impl::mySeaMaterialSlot): a
// model's defaults but seawater's index of refraction (the shading takes Fresnel's own of it for the sea: see
// EnvironmentSpecular), and a roughness that the sea's shading doesn't take (its own per pixel, the waves' slopes the pixel
// doesn't resolve, see OceanPixelAt)
[[nodiscard]] static MaterialData SeaMaterialData()
{
	constexpr float kRoughness = 0.1F;

	MaterialData material = DefaultMaterialData();
	material.alphaCutoff = ModelMaterial{}.alphaCutoff;
	material.roughness = kRoughness;
	material.specularColor[3] = static_cast<float>(ocean::kSeaWaterIndex);
	material.ocean = SHADER_TYPES_MATERIAL_OCEAN_SEA;
	return material;
}

// the seabed's (in the slot after the sea's, see SeabedPlaceVertex): wet sand, its base color linear, rough; its ripples
// the shading's (SeabedNormal)
[[nodiscard]] static MaterialData SeabedMaterialData()
{
	constexpr std::array<float, 3> kSand{0.32F, 0.26F, 0.17F};
	constexpr float kRoughness = 0.9F;

	MaterialData material = DefaultMaterialData();
	material.alphaCutoff = ModelMaterial{}.alphaCutoff;
	std::ranges::copy(kSand, material.color);
	material.roughness = kRoughness;
	material.ocean = SHADER_TYPES_MATERIAL_OCEAN_SEABED;
	return material;
}

// the scene's materials of the ocean, the sea's then the seabed's, in two slots from Impl::mySeaMaterialSlot
[[nodiscard]] static std::array<MaterialData, 2> OceanMaterialData()
{
	return {SeaMaterialData(), SeabedMaterialData()};
}

// how far above the level a model on a ground (or the sea alone) is framed from, so that a set's back rows show over
// its front ones (see model::Merge) and the shadows on the ground are in view
constexpr float kGroundFramePitch = glm::radians(30.0F);

std::vector<ShaderLayout> SceneShaderLayouts(const std::filesystem::path& shaderPath, bool rayQuery, bool rayQueryWatch)
{
	auto shaderSourceFile = shaderPath / "shaders.slang";

	// the device's ray queries where it has them (HARDWARE_RAY_QUERY, see AccelerationStructures), else gfx's BVHs traversed
	auto definitions = ShaderLoader::SlangConfiguration{}.preprocessorDefinitions;
	if (rayQuery)
		definitions.emplace_back("HARDWARE_RAY_QUERY", "1");
	if (rayQuery && rayQueryWatch)
		definitions.emplace_back("HARDWARE_RAY_QUERY_WATCH", "1");

	// the main layout's entry points (the renderer's passes)
	ShaderLoader::SlangConfiguration mainConfiguration{
		.sourceLanguage = SLANG_SOURCE_LANGUAGE_SLANG,
		.entryPoints = {
			{"VertexMain", SLANG_STAGE_VERTEX},
			{"FragmentMain", SLANG_STAGE_FRAGMENT},
			{"FragmentTransparent", SLANG_STAGE_FRAGMENT}, // see kTransparentFragmentShader
			{"FragmentShadow", SLANG_STAGE_FRAGMENT}, // see kShadowFragmentShader
			{"FragmentScatter", SLANG_STAGE_FRAGMENT}, // see kScatterFragmentShader
			{"FragmentPrepass", SLANG_STAGE_FRAGMENT}, // see kPrepassFragmentShader
			{"FragmentShadowTransmittance", SLANG_STAGE_FRAGMENT}, // see kShadowTransmittanceFragmentShader
			{"FragmentSpray", SLANG_STAGE_FRAGMENT}, // see kSprayFragmentShader
			{"FragmentOceanLight", SLANG_STAGE_FRAGMENT}, // see kOceanLightFragmentShader
			{"VertexOceanLight", SLANG_STAGE_VERTEX}, // see kOceanLightVertexShader
			{"ComputeMain", SLANG_STAGE_COMPUTE},
			{"ComputeScatter", SLANG_STAGE_COMPUTE}, // see the Scatter Blur pass
			{"ComputeScatterDenoise", SLANG_STAGE_COMPUTE}, // see the Scatter Denoise pass
			{"ComputeUiBlurX", SLANG_STAGE_COMPUTE}, // see the UI Blur passes
			{"ComputeUiBlurY", SLANG_STAGE_COMPUTE},
			{"ComputeCull", SLANG_STAGE_COMPUTE}, // see the Cull passes
			{"ComputeDepthPyramid", SLANG_STAGE_COMPUTE}, // see the Depth Pyramid pass
			{"ComputeDepthSave", SLANG_STAGE_COMPUTE}, // see the depth reprojection passes
			{"ComputeDepthReproject", SLANG_STAGE_COMPUTE},
			{"ComputeGiShift", SLANG_STAGE_COMPUTE}, // see the GI passes
			{"ComputeGiVoxelize", SLANG_STAGE_COMPUTE},
			{"ComputeGiLightStatic", SLANG_STAGE_COMPUTE},
			{"ComputeGiLight", SLANG_STAGE_COMPUTE},
			{"ComputeGiFlags", SLANG_STAGE_COMPUTE},
			{"ComputeGiTrace", SLANG_STAGE_COMPUTE},
			{"ComputeGiProbeUpdate", SLANG_STAGE_COMPUTE},
			{"ComputeGiResolve", SLANG_STAGE_COMPUTE},
			{"ComputeGiRestore", SLANG_STAGE_COMPUTE},
			{"ComputeShadowClassify", SLANG_STAGE_COMPUTE}, // see the Shadow Classify, Trace and Denoise passes
			{"ComputeShadowTrace", SLANG_STAGE_COMPUTE},
			{"ComputeShadowDenoiseX", SLANG_STAGE_COMPUTE},
			{"ComputeShadowDenoiseY", SLANG_STAGE_COMPUTE},
			{"ComputeGiCacheFilter", SLANG_STAGE_COMPUTE}, // the GI pass's, after the resolve (last: the indices before stay)
			{"ComputeGiCachePrepare", SLANG_STAGE_COMPUTE}, // and before it: the free pages,
			{"ComputeGiCacheRelease", SLANG_STAGE_COMPUTE}, // and those of the blocks no longer near a surface
			{"ComputeGiNear", SLANG_STAGE_COMPUTE}, // see the GI Near passes
			{"ComputeGiNearX", SLANG_STAGE_COMPUTE},
			{"ComputeGiNearY", SLANG_STAGE_COMPUTE},
			{"ComputeGiNearTemporal", SLANG_STAGE_COMPUTE},
			{"ComputeEmitterSample", SLANG_STAGE_COMPUTE}, // see the Emitter passes
			{"ComputeEmitterShade", SLANG_STAGE_COMPUTE},
			{"ComputeEmitterX", SLANG_STAGE_COMPUTE},
			{"ComputeEmitterY", SLANG_STAGE_COMPUTE},
			{"ComputeEmitterTemporal", SLANG_STAGE_COMPUTE},
			{"ComputeUpscalePrepareInputs", SLANG_STAGE_COMPUTE}, // see the Upscale passes (temporal upscaling)
			{"ComputeUpscaleShadingChangePyramid", SLANG_STAGE_COMPUTE},
			{"ComputeUpscaleShadingChange", SLANG_STAGE_COMPUTE},
			{"ComputeUpscalePrepareReactivity", SLANG_STAGE_COMPUTE},
			{"ComputeUpscaleLumaInstability", SLANG_STAGE_COMPUTE},
			{"ComputeUpscaleAccumulate", SLANG_STAGE_COMPUTE},
			{"ComputeSharpen", SLANG_STAGE_COMPUTE},
			{"ComputeGiResolveTraced", SLANG_STAGE_COMPUTE}, // see the GI Resolve step
			{"ComputeMainVisibility", SLANG_STAGE_COMPUTE}, // see the Main Visibility pass
			{"ComputeMainVisibilityClassify", SLANG_STAGE_COMPUTE}, // see the Main Visibility Classify pass
			{"ComputeReflectionX", SLANG_STAGE_COMPUTE}, // see the Reflection passes (the traced glossy reflections)
			{"ComputeReflectionY", SLANG_STAGE_COMPUTE},
			{"ComputeReflectionTemporal", SLANG_STAGE_COMPUTE},
			{"ComputeTransmissionCopy", SLANG_STAGE_COMPUTE}, // see the Transmission pass
			{"ComputeCaustics", SLANG_STAGE_COMPUTE}, // see the Caustics pass
			{"ComputeCausticsResolve", SLANG_STAGE_COMPUTE},
			{"ComputeReflectionTrace", SLANG_STAGE_COMPUTE}, // see the Reflection Trace pass
			{"ComputeAerialPerspective", SLANG_STAGE_COMPUTE}, // see the Aerial Perspective pass
			{"ComputeSkyEyeView", SLANG_STAGE_COMPUTE}, // see the Sky Eye View pass
			{"ComputeLens", SLANG_STAGE_COMPUTE}, // see the Lens pass
			{"ComputeBloomDown", SLANG_STAGE_COMPUTE}, // see the Bloom pass
			{"ComputeBloomUp", SLANG_STAGE_COMPUTE},
			{"ComputeFlareSources", SLANG_STAGE_COMPUTE}, // see the Flare Sources pass
			{"ComputeDofTiles", SLANG_STAGE_COMPUTE}, // see the DOF passes
			{"ComputeDofTilesDilate", SLANG_STAGE_COMPUTE},
			{"ComputeDofPrepare", SLANG_STAGE_COMPUTE},
			{"ComputeDofGather", SLANG_STAGE_COMPUTE},
			{"ComputeDofComposite", SLANG_STAGE_COMPUTE},
			{"ComputeMotionVelocity", SLANG_STAGE_COMPUTE}, // see the Motion passes
			{"ComputeMotionTiles", SLANG_STAGE_COMPUTE},
			{"ComputeMotionTilesDilate", SLANG_STAGE_COMPUTE},
			{"ComputeMotionBlur", SLANG_STAGE_COMPUTE},
			{"ComputeFlareTrack", SLANG_STAGE_COMPUTE}, // see the Flare Track pass
			{"ComputeStarTiles", SLANG_STAGE_COMPUTE}, // see the Starburst pass
			{"ComputeStarburst", SLANG_STAGE_COMPUTE},
			{"ComputeFlareSize", SLANG_STAGE_COMPUTE}, // see the Flare Track pass
			{"ComputeStreakScan", SLANG_STAGE_COMPUTE}, // see the Streak Scan pass
			{"ComputeEmitterNew", SLANG_STAGE_COMPUTE}, // see the Emitter New pass
			{"ComputeGiSeen", SLANG_STAGE_COMPUTE}, // see the GI Seen pass
			{"ComputeGiWorldFold", SLANG_STAGE_COMPUTE}, // see the GI World Fold pass
			{"ComputeGiWorldFilter", SLANG_STAGE_COMPUTE}, // and its filter, in the same pass
			{"ComputeGiSides", SLANG_STAGE_COMPUTE}, // see the GI Sides pass
			{"ComputeEmitterCaustics", SLANG_STAGE_COMPUTE}, // see the Emitter Caustics pass
			{"ComputeEmitterCausticCells", SLANG_STAGE_COMPUTE}, // see the Emitter Caustic Cells pass
			{"ComputeEmitterCausticLight", SLANG_STAGE_COMPUTE}, // see the Emitter Caustic Light pass
			{"ComputeGlassHistory", SLANG_STAGE_COMPUTE}, // see the Glass History pass
			{"ComputeFogScattering", SLANG_STAGE_COMPUTE}, // see the Fog Cull, Fog Scattering and Fog Integrate passes
			{"ComputeFogIntegrate", SLANG_STAGE_COMPUTE},
			{"ComputeFogCull", SLANG_STAGE_COMPUTE},
			{"ComputeCloudNoise", SLANG_STAGE_COMPUTE}, // see the Cloud Noise, Clouds and Clouds Resolve passes
			{"ComputeClouds", SLANG_STAGE_COMPUTE},
			{"ComputeCloudsResolve", SLANG_STAGE_COMPUTE},
			{"ComputeCloudShadow", SLANG_STAGE_COMPUTE}, // see the Cloud Shadow pass
			{"ComputeCloudEnvironment", SLANG_STAGE_COMPUTE}, // see the Cloud Environment and Cloud Irradiance passes
			{"ComputeCloudIrradiance", SLANG_STAGE_COMPUTE},
			{"ComputeCloudShadowSeam", SLANG_STAGE_COMPUTE}, // see the Cloud Shadow pass
			{"ComputeGiNearReference", SLANG_STAGE_COMPUTE}, // see the GI Near pass (the path traced reference's view)
			{"ComputeGiNearReuse", SLANG_STAGE_COMPUTE}, // see the GI Near Reuse pass
			{"ComputeCloudReference", SLANG_STAGE_COMPUTE}, // see the Cloud Reference pass (the clouds' path traced reference's view)
			{"ComputeCloudVolume", SLANG_STAGE_COMPUTE}, // see the Cloud Volume pass
			{"ComputeOceanSpectrum", SLANG_STAGE_COMPUTE}, // see the Ocean Spectrum pass
			{"ComputeOceanRows", SLANG_STAGE_COMPUTE}, // see the Ocean Rows and Ocean Columns passes
			{"ComputeOceanColumns", SLANG_STAGE_COMPUTE},
			{"ComputeOceanFoamRows", SLANG_STAGE_COMPUTE}, // see the Ocean Foam Rows and Ocean Foam Columns passes
			{"ComputeOceanFoamColumns", SLANG_STAGE_COMPUTE},
			{"ComputeOceanSpray", SLANG_STAGE_COMPUTE}, // see the Ocean Spray and Ocean Spray Count passes
			{"ComputeOceanSprayCount", SLANG_STAGE_COMPUTE},
			{"ComputeOceanReference", SLANG_STAGE_COMPUTE}, // see the Ocean Reference pass (the sea's path traced reference's view)
			{"ComputeOceanLightTest", SLANG_STAGE_COMPUTE}, // see the Ocean Light Test pass
			{"ComputeOceanLightGrid", SLANG_STAGE_COMPUTE}, // see the Ocean Light Grid pass
			{"ComputeOceanLightBlurX", SLANG_STAGE_COMPUTE}, // see the Ocean Light Blur X and Blur Y passes
			{"ComputeOceanLightBlurY", SLANG_STAGE_COMPUTE},
			{"ComputeAirProbes", SLANG_STAGE_COMPUTE}, // see the Air Probes pass (SPEEDO_AIR_DUMP)
			{"ComputeUpscaleCaustics", SLANG_STAGE_COMPUTE}, // see the Upscale Caustics pass
			{"ComputeOceanEnvironment", SLANG_STAGE_COMPUTE}, // see the Ocean Environment pass
		},
		.optimizationLevel = SLANG_OPTIMIZATION_LEVEL_MAXIMAL,
		.debugInfoLevel = kShaderDebugInfoLevel,
		.preprocessorDefinitions = definitions,
		// the specialization constant's values besides 0 (kSkippedLayers, the layer groups a pipeline skips: the renderer's
		// and the draw lists' variants), compiled each where the format has no specialization constants (DXIL)
		.specializations = {SHADER_TYPES_LAYERS_EXTENDED, SHADER_TYPES_LAYERS_GLASS, SHADER_TYPES_LAYERS_EXTENDED | SHADER_TYPES_LAYERS_GLASS},
	};
	// diagnostic: the ray query replay's kernel (see gfx/rayquerywatch.h), after the others (the renderer's
	// kRayQueryReplayEntryPoint), where the shaders have the watch
	if (rayQuery && rayQueryWatch)
		mainConfiguration.entryPoints.emplace_back("ComputeRayQueryReplay", SLANG_STAGE_COMPUTE);

	return {
		{.file = shaderSourceFile,
		 .config = {
			 .sourceLanguage = SLANG_SOURCE_LANGUAGE_SLANG,
			 .entryPoints = {{"VertexZPrepass", SLANG_STAGE_VERTEX}},
			 .optimizationLevel = SLANG_OPTIMIZATION_LEVEL_MAXIMAL,
			 .debugInfoLevel = kShaderDebugInfoLevel,
			 .preprocessorDefinitions = definitions,
		 }},
		{.file = shaderSourceFile, .config = std::move(mainConfiguration)},
		// the glare's flares' layout (see flare.slang, the renderer's Flare pass): a vertex and a fragment stage of its own
		{.file = shaderPath / "flare.slang",
		 .config = {
			 .sourceLanguage = SLANG_SOURCE_LANGUAGE_SLANG,
			 .entryPoints = {{"VertexFlare", SLANG_STAGE_VERTEX}, {"FragmentFlare", SLANG_STAGE_FRAGMENT}},
			 .optimizationLevel = SLANG_OPTIMIZATION_LEVEL_MAXIMAL,
			 .debugInfoLevel = kShaderDebugInfoLevel,
		 }},
		{.file = shaderPath / "environment.slang", .config = EnvironmentFilter::ShaderConfiguration()},
	};
}

struct Scene::Impl
{
	RHI& myRHI;
	// the pipeline the scene draws with: its descriptor sets hold the scene's bindings, so another scene needs one of its own
	Pipeline& myPipeline;
	Views& myViews;
	Settings mySettings;

	// draws the frames (see Renderer): its frame graph owns what is sized by the swapchain
	std::unique_ptr<Renderer> myRenderer;
	// where the scene's frames go: the window's swapchain, or an image (see RenderOutput)
	RenderOutput& myOutput;
	// a view drawn alone into an output of its own (see BeginViewCapture), and which frames (by their slot) drew it: their
	// histograms measure the capture, not the view as the window shows it, and are passed over (see UpdateAutoExposure)
	std::optional<Views::Solo> myViewCapture;
	RenderOutput* myCaptureOutput = nullptr;
	std::array<bool, SHADER_TYPES_FRAME_COUNT> myViewCaptureFrames{};
	// the output frames are drawn into: the capture's, else the scene's
	[[nodiscard]] RenderOutput& Output() const noexcept { return myCaptureOutput != nullptr ? *myCaptureOutput : myOutput; }
	// the view whose camera's settings and state (its exposure, lens and focus, see ViewCamera) the frame's view draws
	// with: itself, or the view a capture draws alone (as the frame's only view)
	[[nodiscard]] size_t ViewSlot(size_t view) const noexcept { return myViewCapture ? myViewCapture->view : view; }
	// prefilters the environments on the gpu (see InstallEnvironment)
	std::unique_ptr<EnvironmentFilter> myEnvironmentFilter;

	// what the scene compiles (see ShaderCompiles): each layout's source and configuration, the same for the compile in
	// the background and the load that makes the layout from its cache
	struct ShaderCompile
	{
		std::filesystem::path file;
		ShaderLoader::SlangConfiguration config;
	};
	struct ShaderCompileSet
	{
		std::filesystem::path includePath;
		std::filesystem::path cachePath;
		std::filesystem::path intermediatePath;
		ShaderCompile zPrepass;
		ShaderCompile main;
		ShaderCompile flare;
		ShaderCompile environment;

		[[nodiscard]] std::array<const ShaderCompile*, 4> All() const { return {&zPrepass, &main, &flare, &environment}; }
	};
	// a layout's compile: its entry points, which weigh it in the whole's progress (see ShaderProgress), whether it is done,
	// and how long its load took
	struct ShaderCompileProgress
	{
		uint32_t entryPointCount = 0;
		std::atomic_bool done{false};
		std::atomic<float> seconds{0.0F};
	};
	// the shaders compiling in the background from the constructor (see InternalStartShaderCompiles), each layout's
	// progress, the task compiling them and when it started, until Prepare has made the rest from them (myReady). the
	// frame drawn meanwhile: the output cleared and the ui over it (see RecordLoadingFrame), and what its final passes see
	// of it
	std::unique_ptr<ShaderCompileSet> myShaderCompiles;
	std::vector<std::unique_ptr<ShaderCompileProgress>> myShaderCompileProgress;
	core::Future<void> myShaderCompileFuture;
	std::chrono::steady_clock::time_point myShaderCompileStart;
	// how long the last cold compile took (seconds), which the progress of the compiles still running is estimated by:
	// kept with the shaders' cache (see kShaderCompileSecondsFile), else kDefaultShaderCompileSeconds
	float myShaderCompileSeconds = 0.0F;
	static constexpr const char* kShaderCompileSecondsFile = "compile-seconds";
	static constexpr float kDefaultShaderCompileSeconds = 30.0F; // about the M4 Pro's
	// a layout's load past this compiled (a cache hit takes milliseconds)
	static constexpr float kCachedShaderCompileSeconds = 1.0F;
	// the progress shown until the compiles are done
	static constexpr float kShaderProgressCap = 0.95F;
	// the compute pipelines created ahead (see InternalRequestPipelines): asked for once the shaders compiled, their tasks'
	// futures (draw thread), and how many there are and are done (for the ui)
	bool myPipelinesRequested = false;
	std::vector<core::Future<void>> myPipelineFutures;
	std::atomic_uint32_t myPipelineCount{0};
	// the file the graphics pipelines asked for are kept in (see Scene::KeepGraphicsPipelines), or none
	std::filesystem::path myGraphicsPipelinesPath;
	// a shader reload (see InternalWatchShaders, Scene::WatchShaders): whether the scene watches its shaders' sources, their
	// fingerprint (their files' times and sizes) and when it was last taken, the reload compiling (its task's future and
	// what it compiled, each layout's set or why it failed) and when it started, and each layout's resources as loaded
	// (serialized: a reload whose resources differ needs a restart, see Pipeline::ReplaceShaders)
	bool myWatchShaders = false;
	uint64_t myShaderFingerprint = 0;
	std::chrono::steady_clock::time_point myShaderWatchTime{};
	struct ShaderReload
	{
		std::vector<std::pair<std::string, std::expected<rhi::ShaderSet, std::string>>> layouts;
		std::chrono::steady_clock::time_point start;
		uint64_t fingerprint = 0;
		// its sets once they all compiled, to hand out (see InternalFinishShaderReload)
		std::shared_ptr<Scene::ReloadedShaders> published;
	};
	std::unique_ptr<ShaderReload> myShaderReload;
	core::Future<void> myShaderReloadFuture;
	core::UnorderedMap<std::string, std::vector<std::byte>> myShaderLayoutResources;
	// the layouts others draw with, compiled with the scene's (Scene::AddReloadedLayout); the sets of the last reload that
	// compiled, the scene's layouts first (Scene::GetReloadedShaders), and how many reloads started; where the scene takes
	// another's reloads instead (Scene::FollowShaders), that scene, and the last of its reloads taken
	std::vector<std::pair<std::string, ShaderLayout>> myAddedReloadLayouts;
	std::shared_ptr<const Scene::ReloadedShaders> myReloadedShaders;
	uint64_t myReloadGeneration = 0;
	const Scene* myShaderSource = nullptr;
	uint64_t myFollowedGeneration = 0;
	// what the last reload came to (Scene::GetShaderReloadStatus), for the ui thread
	mutable std::mutex myReloadStatusMutex;
	Scene::ShaderReloadStatus myReloadStatus; // guarded by myReloadStatusMutex
	// how often the sources are looked at
	static constexpr std::chrono::milliseconds kShaderWatchInterval{500};
	std::atomic_uint32_t myPipelinesCreated{0};
	std::chrono::steady_clock::time_point myPipelineRequestStart;
	std::atomic_bool myReady{false};
	std::unique_ptr<FrameGraph> myLoadingGraph;
	FrameGraph::ImageId myLoadingOutput;
	RecordingFrame myLoadingFrame;
	// the bytes of device memory its transients take, and would take without aliasing. written on resize, for the ui
	std::atomic_uint64_t myTransientMemory;
	std::atomic_uint64_t myUnaliasedTransientMemory;
	std::shared_ptr<Model> myModel; // the loaded model, see InstallModel. only the draw thread uses it
	std::shared_ptr<Image> myLoadedImage; // the loaded image and its view, see InstallImage. null until one is loaded
	std::shared_ptr<ImageView> myLoadedImageView;
	std::shared_ptr<Image> myBlackTexture;
	std::shared_ptr<ImageView> myBlackTextureView;
	// the specular's reflectance of a uniform environment (kEnvironmentBrdf and the sea's, kEnvironmentBrdfSea:
	// SHADER_TYPES_ENVIRONMENT_BRDF_TEXTURE)
	std::shared_ptr<Image> myEnvironmentBrdf;
	std::shared_ptr<ImageView> myEnvironmentBrdfView;
	// the diffuse light under the sea's tables (ocean::DiffuseImage: SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE)
	std::shared_ptr<Image> myOceanDiffuse;
	std::shared_ptr<ImageView> myOceanDiffuseView;
	// the environment (see InstallEnvironment): gEnvironment's buffer, and the prefiltered panorama in
	// SHADER_TYPES_ENVIRONMENT_TEXTURE (and for sheen, SHADER_TYPES_ENVIRONMENT_SHEEN_TEXTURE), null until one is
	// installed. its name, for the menu
	std::shared_ptr<Buffer> myEnvironment;
	// counts what is written to it and to the environment's textures (the buffer made, an environment installed, the
	// sky's fields or its tables made again): FrameInputs::environmentVersion
	std::atomic<uint32_t> myEnvironmentVersion{0};
	std::shared_ptr<Image> myEnvironmentImage;
	std::shared_ptr<ImageView> myEnvironmentView;
	std::shared_ptr<Image> myEnvironmentSheenImage;
	std::shared_ptr<ImageView> myEnvironmentSheenView;
	core::ConcurrentAccess<std::string> myEnvironmentName;
	core::ConcurrentAccess<std::string> myEnvironmentPath; // its file, empty for the sky
	// the installed environment if it is the sky, which UpdateSky draws again as the time of day moves its sun (see
	// kSkyRedrawAngle) and as its air changes, the sun and the aerosols it was last drawn for, and the time of day's clock
	// (draw thread)
	std::shared_ptr<const EnvironmentTexture> mySky;
	glm::vec3 mySkySunDrawn{0.0F};
	glm::vec3 mySkyMoonDrawn{0.0F};
	float mySkyAerosolsDrawn = 1.0F;
	float mySkySeaDrawn = -1.0F;
	uint8_t mySkyWaterDrawn = ocean::kDefaultWater;
	// what the waves make of the sea: its slopes' variance along a direction (see SeaVariance), the Jacobian under which its
	// surface is a whitecap (ocean::WhitecapThreshold), how long each foam band's foam lasts (ocean::FoamLife) and how fast its
	// breaking waves go (ocean::BreakingSpeed), and the variance of the divergence of its waves too short to break
	// (ocean::ShorterDivergence); with the waves it was found for, found again only when they change (SeaOf)
	struct Sea
	{
		float variance = 0.0F;
		float whitecapThreshold = ocean::kNoWhitecaps;
		std::array<float, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> foamLives{};
		std::array<float, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> breakingSpeeds{};
		float shorterDivergence = 0.0F;
	};
	mutable std::mutex mySeaMutex;
	mutable std::optional<ocean::Waves> mySeaWaves;
	mutable Sea mySea;
	// the moon's illuminance at the top of the atmosphere at its phase as the sky was last drawn, and whether the sun lit
	// the ground then (above the horizon): the air's light is the sun's else the moon's (FrameInputs::airLight)
	float mySkyMoonIlluminanceDrawn = 0.0F;
	bool mySkySunUpDrawn = true;
	// the sun and the moon gEnvironment's sky fields were last uploaded for (see kSkyUpdateAngle)
	glm::vec3 mySkySunUploaded{0.0F};
	glm::vec3 mySkyMoonUploaded{0.0F};
	std::chrono::steady_clock::time_point myTimeLast = std::chrono::steady_clock::now();
	std::atomic<bool> mySkyInstalled = false;
	// whether the model has a directional light, which replaces the sky (see EnvironmentIntensity)
	std::atomic<bool> myModelOutdoorLights = false;

	std::shared_ptr<SamplerVector> mySamplers;
	std::shared_ptr<SamplerVector> myModelSamplers; // the loaded model's samplers, see InstallModel. null until one is loaded
	std::shared_ptr<Buffer> myMaterials;
	// gMaterialData's size (in materials), which grows to hold the installed model's (see GrowMaterials), and material 0
	// (the default, textured by an opened image), which a grown buffer starts with
	uint32_t myMaterialCapacity = SHADER_TYPES_MATERIAL_COUNT;
	MaterialData myDefaultMaterial = DefaultMaterialData();
	// the sea's material's place in gMaterialData (SeaMaterialData, the seabed's after it): after the installed model's, the
	// first where there is none. and whether the sea is drawn with no model installed (Scene::SetGround; a model's ground
	// says for it, see InternalOcean). the draw thread's
	uint32_t mySeaMaterialSlot = 1;
	bool mySeaAlone = false;
	// the ground plane's pattern its materials were written with (Settings::groundPattern, see SyncGroundPattern)
	uint8_t myGroundPattern = 0;
	std::shared_ptr<Buffer> myTextureViews;
	std::shared_ptr<Buffer> myModelInstances;
	// bound as gSkinVertices, gJointMatrices, gMorphDeltas and gMorphWeights while the installed model has none (a model
	// that doesn't move, isn't skinned or has no animated morph targets): one zero skin vertex, one identity joint matrix,
	// one zero morph delta and one zero weight
	std::shared_ptr<Buffer> myDefaultSkinVertices;
	std::shared_ptr<Buffer> myDefaultJoints;
	std::shared_ptr<Buffer> myDefaultMorphDeltas;
	std::shared_ptr<Buffer> myDefaultMorphWeights;
	// bound as gBvhNodes and gBvhTriangles while the installed model has no BVH (see gfx/bvh.h): a node's worth of zeros,
	// which GiData::trace never has the rays traverse, and as gEmitters and gEmitterTree while it has no emitters (see
	// gfx/emitters.h: EmitterData::count is 0 then), and as gVertexBuffer and gIndexBuffer while no model is installed
	std::shared_ptr<Buffer> myDefaultBvh;
	// bound as gBvhScene while the installed model has nothing the device's ray queries trace (see AccelerationStructures):
	// top level structures of no instances. null where the device has no ray queries
	std::unique_ptr<AccelerationStructures> myDefaultAccelerationStructures;
	// diagnostic, bound as gRayQueryWatch (SPEEDO_RAY_QUERY_WATCH=1, see gfx/rayquerywatch.h): null without it
	std::unique_ptr<RayQueryWatch> myRayQueryWatch;
	// the shaders' variant in use: the device's ray queries' (HARDWARE_RAY_QUERY) or the BVHs' (see
	// Scene::Settings::hardwareRayQueries), chosen as the scene is made and switched while it runs (InternalFollowRayQueries)
	std::atomic_bool myHardwareRayQueries = false;
	// the rendering's quality in effect (Settings::quality, the device's where it is 0: quality::LevelOf), and the
	// upscaling with it (Settings::upscaling, the quality's where it is left to it)
	[[nodiscard]] uint8_t QualityInEffect() const noexcept
	{
		return quality::LevelOf(mySettings.quality.load(std::memory_order_relaxed), myHardwareRayQueries.load(std::memory_order_relaxed));
	}
	[[nodiscard]] Upscaling UpscalingInEffect() const noexcept
	{
		return quality::UpscalingOf(mySettings.upscaling.load(std::memory_order_relaxed), QualityInEffect());
	}
	// and the emissive lights' traced pixels' stride: the indirect lighting's quality's (gi::Quality::emitterStride), or
	// what SPEEDO_EMITTER_STRIDE asked for (Renderer::EmitterStrideOf)
	[[nodiscard]] uint32_t EmitterStrideInEffect() const noexcept
	{
		return myRenderer->EmitterStrideOf(gi::QualityOf(mySettings.giQuality.load(std::memory_order_relaxed), QualityInEffect()).emitterStride);
	}
	// the Ocean Light volume's sides the settings ask for: its mirror too where the caustics above are on
	[[nodiscard]] uint32_t OceanLightSideCountInEffect() const noexcept
	{
		return mySettings.oceanCausticsAbove.load(std::memory_order_relaxed) ? SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT : 1U;
	}
	// and its quality (an index of ocean::kLightQualities)
	[[nodiscard]] uint8_t OceanLightQualityInEffect() const noexcept
	{
		return ocean::LightQualityOf(mySettings.oceanLightQuality.load(std::memory_order_relaxed), QualityInEffect());
	}
	// a switch of it under way (draw thread): the other variant's layouts compiling (future), then compiled; and whether
	// it waits for the model to load again with its structures, which switches the layouts with it as it installs (else
	// Prepare switches them alone: no model, or one without structures)
	struct RayQuerySwitch
	{
		bool hardware = false;
		std::unique_ptr<ShaderCompileSet> compiles;
		std::vector<std::pair<std::string, std::expected<rhi::ShaderSet, std::string>>> layouts;
		core::Future<void> future;
		bool waitsForModel = false;
	};
	std::unique_ptr<RayQuerySwitch> myRayQuerySwitch;
	// the variant a switch has compiled (0, 1) while it waits to be applied, -1 for none: what a load of that variant's
	// structures waits for before it queues its install (any thread)
	std::atomic_int8_t myRayQuerySwitchCompiled = -1;
	std::atomic_bool mySwitchingRayQueries = false;
	std::atomic_bool myModelReloadWanted = false;
	// how the installed model was last loaded, to load it again for the other variant (LoadModelAgain)
	struct LastModelLoad
	{
		std::vector<std::string> filePaths;
		mesh::ImportOptions options;
		ModelArrangement arrangement = ModelArrangement::kSideBySide;
		ModelGround ground = ModelGround::kNone;
		std::vector<mesh::ImportOptions> fileOptions;
	};
	std::mutex myLastModelLoadMutex;
	std::optional<LastModelLoad> myLastModelLoad; // guarded by myLastModelLoadMutex
	bool myMovingPlaced = false; // whether this frame's Update placed what moves, for the rays (see Model::Animate)
	// what the last Update posed the model with (the model, its pose, the one crossfaded from and the weight), and whether
	// this frame's is the same: what may move is then where the last frame had it (see FrameInputs::modelStill)
	struct PosedAs
	{
		const Model* model = nullptr;
		std::optional<size_t> animation;
		float time = 0.0F;
		std::optional<size_t> previous;
		float previousTime = 0.0F;
		float weight = 1.0F;
		std::vector<ScenePlacement> bodies; // where the rigid bodies put their nodes (see InternalBodyPlacements)
		bool operator==(const PosedAs&) const = default;
	};
	std::optional<PosedAs> myPosedAs;
	bool myModelStill = false;
	// the model's rigid bodies (world::Bodies, docs/ocean-plan.md step 10): built and stepped toward the scene's sea time
	// on the executor, a task at a time (the sea's surface takes 1.5 ms a step), off the draw thread (but where the frames'
	// length is fixed: see InternalStepBodies), which draws their snapshots once a task is done: what the server is to send
	// (step 11). built again where the model, its frame or the waves change (the bodies at rest again)
	struct BodiesRun
	{
		struct Key
		{
			const Model* model = nullptr;
			std::optional<world::ocean::SeaState> sea; // none: no sea under the model
			world::BodiesFrame frame;
			bool operator==(const Key&) const = default;
		};
		Key key;
		asset::physics::Bodies source; // the model's, a copy (the task holds no model: its gpu objects end on the draw thread)
		bool report = false; // the bodies left out told of (the first build for the model)
		std::unique_ptr<world::Bodies> bodies; // null until its first task built them
	};
	std::shared_ptr<BodiesRun> myBodiesRun;
	core::Future<void> myBodiesStep;
	// the draw thread's copy of the last two snapshots, the bodies' nodes and their scales (see InternalTakeBodies)
	struct BodiesShown
	{
		const Model* model = nullptr;
		world::BodiesSnapshot beforeLast;
		world::BodiesSnapshot last;
		std::vector<uint32_t> nodes;
		std::vector<glm::vec3> scales;
	};
	BodiesShown myBodiesShown;
	core::ConcurrentAccess<AnimationState> myAnimation;
	core::ConcurrentAccess<SceneState> myScenes;
	// gLights (SHADER_TYPES_LIGHT_COUNT of them): the installed model's, or the default light. draw thread.
	std::shared_ptr<Buffer> myLights;
	uint32_t myLightCount = 0;
	std::vector<LightData> myLightData; // gLights' contents, for the shadows (see Renderer)
	// what gLights is made of (see SyncLights): the installed model's lights (draw thread), and the installed environment's
	// dominant lights (draw thread: nullopt until an environment is installed). per dominant light, its irradiance (lux,
	// luminance) and whether the model has the same light, for the ui
	std::vector<LightData> mySceneLightData;
	std::optional<std::vector<environment::DominantLight>> myEnvironmentLights;
	core::ConcurrentAccess<std::vector<DominantLightInfo>> myEnvironmentLightInfo;
	core::ConcurrentAccess<std::vector<float>> myLightSizes; // see Scene::GetLightSizes
	// per view (split screen's, each by its own pixels): written by the draw thread, shown by the ui (the first's), and whether
	// the view has been measured yet (its first measure is taken as it is)
	std::array<std::atomic<float>, SHADER_TYPES_SPLIT_VIEW_COUNT> myAutoExposureStops{};
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> myAutoExposureMeasured{};
	// how much each view's scene is seen by the eye's night vision (see ViewData::scotopic), by its luminance, adapted as
	// the exposure is
	std::array<std::atomic<float>, SHADER_TYPES_SPLIT_VIEW_COUNT> myScotopic{};
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> myScotopicMeasured{};
	// the upscaling the render targets were last sized for (Settings::upscaling, see CreateOutputDependentObjects). the
	// draw thread's
	Upscaling myUpscaling = Upscaling::kOff;
	std::optional<std::chrono::steady_clock::time_point> myAutoExposureLast;
	uint64_t myExposureLogFrame = 0; // SPEEDO_EXPOSURE_LOG's frame count
	// how far each view looks (see FrameInputs::lookDistances), by the draw thread, and whether it has been measured yet
	std::array<std::atomic<float>, SHADER_TYPES_SPLIT_VIEW_COUNT> myLookDistances{};
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> myLookDistanceMeasured{};
	// and whether its last measure had anything drawn, not the sky alone (none yet: no measure), where the autofocus
	// focuses at infinity (see FocusDistanceMeters)
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> myLookDrawn{};
	// and how far what is under each view's center spot and center zone is (see SHADER_TYPES_FOCUS_BINS), and the
	// nearest tenth of its pixels, the autofocus modes', likewise, and the focus held where it isn't continuous (meters)
	std::array<std::atomic<float>, SHADER_TYPES_SPLIT_VIEW_COUNT> myFocusDistances{};
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> myFocusMeasured{};
	std::array<std::atomic<float>, SHADER_TYPES_SPLIT_VIEW_COUNT> myZoneDistances{};
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> myZoneMeasured{};
	std::array<std::atomic<float>, SHADER_TYPES_SPLIT_VIEW_COUNT> myNearDistances{};
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> myNearMeasured{};
	std::array<float, SHADER_TYPES_SPLIT_VIEW_COUNT> myFocusHeld{};
	// and what each view focused at the last frame (meters, see FocusDistanceMeters), for the ui
	std::array<std::atomic<float>, SHADER_TYPES_SPLIT_VIEW_COUNT> myFocusUsed{};
	std::shared_ptr<Buffer> myExposureHistogram; // gExposureHistogram: SHADER_TYPES_FRAME_HISTOGRAM_BINS per frame, host visible
	size_t myModelSamplerCount = 0; // how many of kModelSamplerSlots the loaded model uses
	// a view's camera's lens as last appeared (see lens::Appear, FrameLens) and what it appeared for (the lens, the
	// aperture to a sixth of a stop, the sensor's height and the view's aspect, which give the sensor's half diagonal: made
	// again when any changes), and the margin the view is rendered wider by for it (see Views::SetLens, LensData::margin),
	// a view's each. the draw thread's
	struct LensState
	{
		uint32_t lens = std::numeric_limits<uint32_t>::max();
		int apertureSixths = 0;
		float sensorHeight = 0.0F;
		float aspect = 0.0F;
		float halfDiagonal = 0.0F;
		lens::Appearance appearance;
		float margin = 1.0F;
		// the glare's (see LensGhost, LensData::ghostGain and starGain)
		std::vector<LensGhost> ghosts;
		float ghostGain = 0.0F;
		float starGain = 0.0F;
	};
	std::array<LensState, SHADER_TYPES_SPLIT_VIEW_COUNT> myLensStates;
	// the frames' length (seconds, smoothed over about ten, see UpdateSky: SPEEDO_TIME_FRAME_SECONDS's where set), which
	// the motion blur's shutter is a share of, and the frames recorded (the grain's seed, and the flare sources' lists'
	// parity: every view's LensData::grainFrame). the draw thread's
	double myFrameSeconds = 1.0 / 60.0;
	uint32_t myLensFrame = 0;
	// where the wind has taken the fog's banks (meters, the world's) and the clouds (km: see UpdateSky), and how far the
	// clouds' billows have risen through them (km). the draw thread's
	glm::dvec3 myFogBankDrift{0.0};
	glm::dvec3 myCloudDrift{0.0};
	double myCloudRise = 0.0;
	// the ocean's time (s, the scene's: its waves move in it), and how far it went in the last frame. the draw thread's
	double myOceanTime = world::ocean::kDefaultTime;
	double myOceanTimeStep = 0.0;
	std::atomic<double> myOceanTimeShown = 0.0; // myOceanTime, for the ui (see Scene::GetOceanTime)


	// the loaded model's textures and their views, by slot (from kModelTextureFirstSlot)
	std::vector<std::pair<std::shared_ptr<Image>, std::shared_ptr<ImageView>>> myModelTextures;
	std::vector<MaterialData> myModelMaterialData;
	std::vector<AnimatedTextureView> myAnimatedTextureViews;
	std::vector<SceneLight> myAnimatedLights; // the lights as last uploaded, if some follow nodes


	// the exposure a view's camera exposes with (see ViewCamera::exposureMode, camera::Choose): what is set, or what it
	// chooses in its mode for the stops auto exposure asks for
	[[nodiscard]] camera::Exposure ChosenExposure(size_t view) const
	{
		const auto& camera = mySettings.cameras[std::min(view, mySettings.cameras.size() - 1)];
		auto mode = static_cast<camera::ExposureMode>(camera.exposureMode.load(std::memory_order_relaxed));
		camera::Exposure set{
			.aperture = camera.aperture.load(std::memory_order_relaxed),
			.shutter = camera.shutter.load(std::memory_order_relaxed),
			.iso = camera.iso.load(std::memory_order_relaxed)};
		float stops = view < myAutoExposureStops.size() ? myAutoExposureStops[view].load(std::memory_order_relaxed) : 0.0F;
		return camera::Choose(mode, stops, set, LensLimits(view));
	}

	// the limits a view's camera exposes within: its lens's aperture range (see lens::Prescription; the pinhole's any), the
	// rest the defaults
	[[nodiscard]] camera::ExposureLimits LensLimits(size_t view) const noexcept
	{
		camera::ExposureLimits limits{};
		const auto& lenses = lens::Lenses();
		auto index = mySettings.cameras[std::min(view, mySettings.cameras.size() - 1)].lens.load(std::memory_order_relaxed);
		if (index < lenses.size() && !lens::IsPinhole(lenses[index]))
		{
			limits.widestAperture = lenses[index].widestAperture;
			limits.narrowestAperture = lenses[index].narrowestAperture;
		}
		return limits;
	}

	// a view's camera's lens this frame (see LensData, lens::Appear): the appearance made again where what it depends on
	// changed (see LensState), and the view given the lens's focal length and margin then (see Views::SetLens: before the
	// views upload, so that the frame renders the field the lens shows); the pinhole's its glare's bloom alone (where the
	// camera's Lens Glare is on, lens::kPinholeGlare), the view passing through the other camera passes. the frame's grain
	// frame is the caller's. call on the draw thread, recording a frame, before views.Upload
	[[nodiscard]] LensData FrameLens(Views& views, size_t view)
	{
		const auto& camera = mySettings.cameras[view];
		auto& state = myLensStates[view];
		const auto& lenses = lens::Lenses();
		auto index = camera.lens.load(std::memory_order_relaxed);
		if (index >= lenses.size() || lens::IsPinhole(lenses[index]))
		{
			if (state.lens != index)
			{
				state = LensState{.lens = index};
				views.SetLens(view, std::nullopt, 1.0F);
			}
			LensData data{};
			if (camera.lensGlare.load(std::memory_order_relaxed))
				data.glare = lens::kPinholeGlare;
			return data;
		}
		const auto& prescription = lenses[index];
		// the aperture to a sixth of a stop (the vignetting changes smoothly with it, and the aperture every frame under
		// auto exposure), and the sensor's half diagonal: its height and the view's aspect, which an anamorphic lens's image
		// is the squeeze wider than (see Views::SetLens)
		auto aperture = ChosenExposure(view).aperture;
		auto apertureSixths = static_cast<int>(std::lround(6.0 * core::Log2(static_cast<double>(aperture) * static_cast<double>(aperture))));
		auto viewports = views.GetViewports();
		auto viewport = view < viewports.size() ? viewports[view] : ViewportCreateDesc{};
		float aspect = viewport.height == 0 ? 1.0F : static_cast<float>(viewport.width) / static_cast<float>(viewport.height);
		if (views.GetLensSqueeze(view) == prescription.squeeze)
			aspect /= prescription.squeeze; // the sensor's, which the view is letterboxed the squeeze wider than
		auto sensorHeight = views.GetSensorHeight(view);
		if (state.lens != index || state.apertureSixths != apertureSixths || state.sensorHeight != sensorHeight || state.aspect != aspect)
		{
			state.lens = index;
			state.apertureSixths = apertureSixths;
			state.sensorHeight = sensorHeight;
			state.aspect = aspect;
			state.halfDiagonal = 0.5F * sensorHeight * std::sqrt(1.0F + aspect * aspect);
			auto quantized = static_cast<float>(core::Exp2(static_cast<double>(apertureSixths) / 12.0));
			state.appearance = lens::Appear(prescription, quantized, state.halfDiagonal);
			// the view rendered wider than the lens's image by what reads beyond it: the ideal image's radius at the lens's
			// corner under barrel distortion, 1 - k, and the red or the blue beyond the green's (see LensSample)
			const auto& appearance = state.appearance;
			auto leastScale = std::clamp(std::min({1.0F, appearance.redScale, appearance.blueScale}), 0.5F, 1.0F);
			state.margin = (1.0F - std::min(prescription.distortion, 0.0F)) / leastScale;
			views.SetLens(view, prescription.focalLength, state.margin, prescription.squeeze);
			// the ghosts (see LensGhost: a, b to the sensor and as, bs to the stop per channel, and the reflectances) and
			// the gains the glare's sources are worth drawing by (see ComputeFlareSources): a ghost's irradiance over the
			// source's, the brightest's, as radiance (f^2 over pi times the pupil's radius squared), and the starburst's at
			// a millimeter (see FlareStarburst: the blades' edge squared times the f-number squared over pi^3, times its
			// width over a gaussian's integral at least a pixel wide)
			auto ghosts = lens::Ghosts(prescription, quantized);
			ENSUREF(
				ghosts.size() <= SHADER_TYPES_LENS_GHOST_COUNT,
				"{} has {} ghosts, more than SHADER_TYPES_LENS_GHOST_COUNT ({})",
				prescription.name,
				ghosts.size(),
				SHADER_TYPES_LENS_GHOST_COUNT);
			auto pupilRadius = std::max(appearance.entrancePupilRadius, 1e-3F);
			auto toRadiance = appearance.focalLength * appearance.focalLength / (glm::pi<float>() * pupilRadius * pupilRadius);
			state.ghosts.clear();
			state.ghostGain = 0.0F;
			for (const auto& ghost : ghosts)
			{
				LensGhost data{};
				for (glm::length_t channel = 0; channel < 3; channel++)
				{
					const auto& toSensor = ghost.toSensor[static_cast<size_t>(channel)];
					const auto& toStop = ghost.toStop[static_cast<size_t>(channel)];
					data.sensor[channel][0] = toSensor[0][0];
					data.sensor[channel][1] = toSensor[1][0];
					data.sensor[channel][2] = toStop[0][0];
					data.sensor[channel][3] = toStop[1][0];
					data.reflectance[channel] = ghost.reflectance[channel];
					auto magnification = std::max(toSensor[0][0] * toSensor[0][0], 1e-6F);
					state.ghostGain = std::max(state.ghostGain, ghost.reflectance[channel] / magnification * toRadiance);
				}
				state.ghosts.push_back(data);
			}
			auto fNumber = appearance.focalLength / (2.0F * pupilRadius);
			auto edge = lens::StraightEdgeLength(prescription, appearance.stopRadius);
			auto pixelMm = sensorHeight / static_cast<float>(std::max<uint32_t>(viewport.height, 1));
			constexpr float kGreenWavelengthMm = 550e-6F;
			auto width = kGreenWavelengthMm * appearance.focalLength / std::max(edge, 1e-6F);
			auto sigma = std::max(width / 2.5F, 0.6F * pixelMm);
			state.starGain = edge > 0.0F ? edge * edge * fNumber * fNumber / core::Pow(glm::pi<float>(), 3.0F) * width / (sigma * std::sqrt(2.0F * glm::pi<float>())) : 0.0F;
		}
		const auto& appearance = state.appearance;
		bool glare = camera.lensGlare.load(std::memory_order_relaxed);
		LensData data{};
		for (size_t sampleIt = 0; sampleIt < lens::Appearance::kVignettingSamples; sampleIt++)
			data.vignetting[sampleIt / 4][sampleIt % 4] = appearance.vignetting[sampleIt];
		data.fieldAngle = appearance.fieldAngle;
		data.focalLength = appearance.focalLength;
		data.halfDiagonal = state.halfDiagonal;
		data.redScale = appearance.redScale;
		data.blueScale = appearance.blueScale;
		data.distortion = prescription.distortion;
		data.margin = state.margin;
		data.transmittance = appearance.transmittance;
		data.squeeze = prescription.squeeze;
		data.enabled = 1U;
		data.bladeCount = prescription.bladeCount;
		data.ghostCount = glare ? static_cast<uint32_t>(state.ghosts.size()) : 0U;
		data.glare = glare ? appearance.glare : 0.0F;
		data.pupilRadius = appearance.entrancePupilRadius;
		data.stopRadius = appearance.stopRadius;
		data.openRadius = lens::OpenRadius(prescription);
		// an anamorphic lens's streaks at the aperture (see lens::Streaks), with the glare
		if (glare && appearance.entrancePupilRadius > 0.0F)
		{
			auto streaks = lens::Streaks(prescription, appearance.focalLength / (2.0F * appearance.entrancePupilRadius));
			ENSUREF(streaks.size() <= SHADER_TYPES_LENS_STREAK_COUNT, "lens {}: {} streaks, at most {} (SHADER_TYPES_LENS_STREAK_COUNT)", prescription.name, streaks.size(), SHADER_TYPES_LENS_STREAK_COUNT);
			for (size_t streakIt = 0; streakIt < streaks.size(); streakIt++)
			{
				for (glm::length_t channel = 0; channel < 3; channel++)
					data.streaks[streakIt][channel] = streaks[streakIt].reflectance[channel];
				data.streaks[streakIt][3] = streaks[streakIt].halfLength;
			}
			data.streakCount = static_cast<uint32_t>(streaks.size());
		}
		data.entranceRadius = prescription.surfaces.empty() ? 0.0F : prescription.surfaces.front().clearRadius;
		data.ghostGain = state.ghostGain;
		data.starGain = state.starGain;
		data.flares = glare ? 1U : 0U;
		for (size_t sampleIt = 0; sampleIt < lens::Appearance::kVignettingSamples; sampleIt++)
			data.catEye[sampleIt / 4][sampleIt % 4] = appearance.catEye[sampleIt];
		static_assert(lens::Appearance::kBokehSamples == lens::Appearance::kVignettingSamples);
		for (size_t sampleIt = 0; sampleIt < lens::Appearance::kBokehSamples; sampleIt++)
		{
			data.bokehNear[sampleIt / 4][sampleIt % 4] = appearance.bokehNear[sampleIt];
			data.bokehFar[sampleIt / 4][sampleIt % 4] = appearance.bokehFar[sampleIt];
		}
		data.bokehReference = appearance.bokehReference;
		// the depth of field: the focus in mm along the view (the view's own measure in the scene's units, or the setting in
		// meters), the aperture's diameter at the aperture the camera exposes with (not quantized: a stop's width of focus
		// would step)
		data.dof = 1U;
		data.focusDistance = FocusDistanceMeters(view) * 1000.0F;
		data.apertureDiameter = appearance.focalLength / std::max(aperture, 0.1F);
		data.focusShiftRed = appearance.focalLengthRed - appearance.focalLength;
		data.focusShiftBlue = appearance.focalLengthBlue - appearance.focalLength;
		// the motion blur over the shutter's share of the frame (a share of the frame's motion: at most a few frames'),
		// and the grain: the shot noise of a white pixel, the square root of the photons a full well holds at ISO 100 (a
		// sensor's twenty thousand electrons, kGrainFullWell) over the gain
		auto exposure = ChosenExposure(view);
		data.motionBlur = camera.motionBlur.load(std::memory_order_relaxed) ? 1U : 0U;
		data.shutterShare = static_cast<float>(std::clamp(static_cast<double>(exposure.shutter) / std::max(myFrameSeconds, 1e-3), 0.0, 4.0));
		constexpr float kGrainFullWell = 20000.0F;
		data.grain = camera.grain.load(std::memory_order_relaxed) ? 1U : 0U;
		data.grainNoise = std::sqrt(std::max(exposure.iso, 1.0F) / 100.0F / kGrainFullWell);
		return data;
	}

	// what a view's autofocus measures in its camera's mode (see ViewCamera::focusMode), in the scene's units: under the
	// center spot, the center zone, or the nearest thing in view (until measured, how far the view looks)
	[[nodiscard]] float MeasuredFocusUnits(size_t view) const
	{
		auto mode = static_cast<FocusMode>(mySettings.cameras[view].focusMode.load(std::memory_order_relaxed));
		switch (mode)
		{
		case FocusMode::kSpot:
			if (myFocusMeasured[view])
				return myFocusDistances[view].load(std::memory_order_relaxed);
			break;
		case FocusMode::kZone:
			if (myZoneMeasured[view])
				return myZoneDistances[view].load(std::memory_order_relaxed);
			break;
		case FocusMode::kWide:
			if (myNearMeasured[view])
				return myNearDistances[view].load(std::memory_order_relaxed);
			break;
		default: break;
		}
		return myLookDistances[view].load(std::memory_order_relaxed);
	}

	// what a view's camera focuses at, meters: the setting in manual, else the autofocus's measure, followed continuously
	// or held as last acquired (ViewCamera::focusContinuous, focusAcquire). where the view has nothing drawn (the sky
	// alone: no model, or none in view) or nothing measured yet, infinity (kFocusInfinityMeters), as a camera focuses on
	// clouds: the unmeasured distance, 0, focused at a millimeter, and the view without a model was all blurred (the user's
	// report). held, the focus waits for a measure of something drawn, unless acquired. kept for the ui (myFocusUsed).
	// draw thread
	[[nodiscard]] float FocusDistanceMeters(size_t view)
	{
		// as good as infinity for every lens (lens::Lenses()): the tele-135 wide open, f/2, blurs what is infinitely far by
		// under a micrometer on the sensor (its pupil times its focal length over this), a tenth of a pixel at 2160 rows of
		// a full frame sensor; and the Focus Distance slider's end
		constexpr float kFocusInfinityMeters = 1e4F;
		auto& camera = mySettings.cameras[view];
		auto& held = myFocusHeld[view];
		float focus = 0.0F;
		auto mode = static_cast<FocusMode>(camera.focusMode.load(std::memory_order_relaxed));
		if (mode == FocusMode::kManual)
			focus = std::max(camera.focusDistance.load(std::memory_order_relaxed), 1e-3F);
		else
		{
			bool drawn = myLookDrawn[view];
			auto measured = drawn ? MeasuredFocusUnits(view) * mySettings.metersPerUnit.load(std::memory_order_relaxed) : kFocusInfinityMeters;
			bool acquire = camera.focusAcquire.exchange(false, std::memory_order_relaxed);
			if (camera.focusContinuous.load(std::memory_order_relaxed) || acquire || (held <= 0.0F && drawn))
				held = measured;
			focus = held > 0.0F ? std::max(held, 1e-3F) : kFocusInfinityMeters;
		}
		myFocusUsed[view].store(focus, std::memory_order_relaxed);
		return focus;
	}

	// a view's exposure, as a factor: its camera's exposure in stops (see ChosenExposure) and its compensation (see
	// ViewData::exposure)
	float ViewExposure(size_t view) const
	{
		const auto& camera = mySettings.cameras[std::min(view, mySettings.cameras.size() - 1)];
		return core::Exp2(camera.exposureStops.load(std::memory_order_relaxed) + ChosenExposure(view).Stops());
	}
	float ViewScotopic(size_t view) const { return view < myScotopic.size() ? myScotopic[view].load(std::memory_order_relaxed) : 0.0F; }

	// the push constants every draw (and ComputeMain) of a frame shares
	PushConstants FramePushConstants(uint16_t frameIndex, uint16_t outputIndex)
	{
		return PushConstants{
			.frameIndex = frameIndex,
			.lightCount = myLightCount,
			.exposure = ViewExposure(ViewSlot(0)),
			.environmentIntensity = EnvironmentIntensity(),
			.environmentRotation = glm::radians(mySettings.environmentRotationDegrees.load(std::memory_order_relaxed)),
			// at most SHADER_TYPES_VIEW_COUNT (see Views::Upload); a capture's view alone
			.viewCount = myViewCapture ? 1U : myViews.GetGrid().x * myViews.GetGrid().y,
			.environmentBackdrop = mySettings.environmentBackdrop.load(std::memory_order_relaxed) ? 1U : 0U,
			.tonemapper = mySettings.tonemapper.load(std::memory_order_relaxed),
			.shadowView = SHADER_TYPES_NO_SHADOW,
			.debugView = std::min(mySettings.debugView.load(std::memory_order_relaxed), SHADER_TYPES_DEBUG_VIEW_COUNT - 1),
			.outputIndex = outputIndex,
			.metersPerUnit = std::max(mySettings.metersPerUnit.load(std::memory_order_relaxed), 1e-6F)};
	}


	// writes materials, starting at slot first (see UpdateBufferOnGraphics). call on the draw thread.
	void UpdateMaterials(
		RHI& rhi, QueueRecorder& graphics, uint32_t first, std::span<const MaterialData> materials)
	{
		ENSURE(first + materials.size() <= myMaterialCapacity);

		UpdateBufferOnGraphics(
			graphics, *myMaterials, first * sizeof(MaterialData), std::as_bytes(materials));
	}


	// makes gMaterialData hold count materials: if it is smaller, a new buffer of the next power of two, the default
	// materials in it (material 0 as it is), bound in its place, and the old one retired once the gpu is done with it
	// (NodePerformanceTest has 10000 materials per model). call on the draw thread, before writing the materials
	void GrowMaterials(RHI& rhi, QueueRecorder& graphics, size_t count)
	{
		if (count <= myMaterialCapacity)
			return;

		auto& device = rhi.GetPrimaryDevice();
		auto capacity = static_cast<uint32_t>(std::bit_ceil(count));
		std::vector<MaterialData> data(capacity, DefaultMaterialData());
		data.front() = myDefaultMaterial;
		auto buffer = std::make_shared<Buffer>(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc("Materials"),
			capacity * sizeof(MaterialData),
			BufferUsage::kStorage | BufferUsage::kTransferDestination, // UpdateMaterials writes it with UpdateBuffer
			MemoryProperty::kHostVisible});
		auto bytes = std::as_bytes(std::span(data));
		auto memory = buffer->Map();
		std::ranges::copy(bytes, memory.begin());
		buffer->Flush(0, bytes.size());
		buffer->Unmap();

		myPipeline.SetDescriptorData(myPipeline.GetLayoutHandle("Main"), "gMaterialData", BufferBinding{.buffer = *buffer, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);
		RetireAfterGraphicsWork(graphics, std::exchange(myMaterials, buffer));
		myMaterialCapacity = capacity;
	}

	// writes a model's lights to gLights, or the default light if it has none: a directional light from above that, with
	// the ambient light in the shader, lights matte surfaces as before there were lights. call on the draw thread.
	// sets the installed model's lights (none for a model without), for SyncLights to upload. call on the draw thread.
	void UpdateLights(std::span<const SceneLight> sceneLights)
	{
		// the rest are the environment's dominant lights
		constexpr size_t kModelLightCount = SHADER_TYPES_LIGHT_COUNT - environment::kMaxDominantLights;
		ENSUREF(
			sceneLights.size() <= kModelLightCount,
			"{} lights, more than the {} a model may have (SHADER_TYPES_LIGHT_COUNT)",
			sceneLights.size(),
			kModelLightCount);

		std::vector<LightData> lights(sceneLights.size());
		for (size_t lightIt = 0; lightIt < lights.size(); lightIt++)
		{
			const auto& sceneLight = sceneLights[lightIt];
			auto& light = lights[lightIt];
			std::copy_n(glm::value_ptr(sceneLight.position), 3, light.positionRange);
			light.positionRange[3] = sceneLight.range;
			std::copy_n(glm::value_ptr(sceneLight.direction), 3, light.direction);
			auto intensity = sceneLight.color * sceneLight.intensity;
			std::copy_n(glm::value_ptr(intensity), 3, light.intensity);
			light.type = sceneLight.type == SceneLight::Type::kPoint  ? SHADER_TYPES_LIGHT_TYPE_POINT
					   : sceneLight.type == SceneLight::Type::kSpot ? SHADER_TYPES_LIGHT_TYPE_SPOT
																	  : SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL;
			// KHR_lights_punctual's cone attenuation
			auto cosOuter = core::Cos(sceneLight.outerConeAngle);
			light.spotScale = 1.0F / std::max(0.001F, core::Cos(sceneLight.innerConeAngle) - cosOuter);
			light.spotOffset = -cosOuter * light.spotScale;
		}
		myModelOutdoorLights.store(
			std::ranges::any_of(lights, [](const LightData& light) { return light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL; }), std::memory_order_relaxed);
		mySceneLightData = std::move(lights);
	}

	// the environment's intensity the frame takes (the sky or panorama, its sun or moon, the air's light): the settings',
	// but none where the physical sky would light a model whose own lights play the outdoors' part (a directional light:
	// pbrt's distant, the glTF research set's), unless Settings::skyWithModelLights keeps it (the user's call, 2026-11-22:
	// the sky's sun beside the model's, merged only when they aligned, lit dragon and lamp twice; a model that brings its
	// own panorama replaces the sky by loading it)
	float EnvironmentIntensity() const
	{
		return SkyReplaced() ? 0.0F : mySettings.environmentIntensity.load(std::memory_order_relaxed);
	}

	// whether the physical sky is installed but replaced by the model's outdoor lights (see EnvironmentIntensity): no air
	// either, as with a panorama (aerial perspective, and the fog and light shafts that need it)
	bool SkyReplaced() const
	{
		return mySkyInstalled.load(std::memory_order_relaxed) && myModelOutdoorLights.load(std::memory_order_relaxed) &&
			   !mySettings.skyWithModelLights.load(std::memory_order_relaxed);
	}


	// toward the sky's sun, where the time of day puts it (in the panorama's space, see environment::SunDirection)
	glm::vec3 SkySunDirection() const
	{
		return environment::SunDirection(
			mySettings.latitude.load(std::memory_order_relaxed),
			mySettings.dayOfYear.load(std::memory_order_relaxed),
			mySettings.timeOfDay.load(std::memory_order_relaxed));
	}

	// how much of the aerosols the sky's air has, by the visibility through it (see environment::SkyAerosols)
	float SkyAerosols() const { return environment::SkyAerosols(mySettings.visibility.load(std::memory_order_relaxed)); }

	// the sky as the time, the place and the air put it: toward the sun (see SkySunDirection) and the moon, its phase and
	// illuminance (environment::MoonAt), the local sidereal time and the latitude (radians, the stars' frame) and the
	// aerosols: what gEnvironment's sky fields, the sky's lights and its redraws go by
	struct SkyState
	{
		glm::vec3 sun{0.0F, 1.0F, 0.0F};
		environment::Moon moon;
		float sidereal = 0.0F;
		float latitude = 0.0F;
		float aerosols = 1.0F;
		// the sea under it (see SeaVariance): its slopes' variance along a direction, below 0 none; and its water's type (an
		// index of ocean::kWaterTypes)
		float sea = -1.0F;
		uint8_t water = ocean::kDefaultWater;
	};
	SkyState SkyNow() const
	{
		float latitude = mySettings.latitude.load(std::memory_order_relaxed);
		float day = mySettings.dayOfYear.load(std::memory_order_relaxed);
		float time = mySettings.timeOfDay.load(std::memory_order_relaxed);
		int year = mySettings.year.load(std::memory_order_relaxed);
		return {
			.sun = environment::SunDirection(latitude, day, time),
			.moon = environment::MoonAt(latitude, day, time, year),
			.sidereal = environment::LocalSiderealTime(day, time, year),
			.latitude = glm::radians(latitude),
			.aerosols = SkyAerosols(),
			.sea = SeaVariance(),
			.water = OceanWater()};
	}

	// the water's type the settings ask for (an index of ocean::kWaterTypes, the default's where it is none of them)
	uint8_t OceanWater() const
	{
		auto water = mySettings.oceanWater.load(std::memory_order_relaxed);
		return water < ocean::kWaterTypes.size() ? water : ocean::kDefaultWater;
	}

	// the waves the settings ask for (see ocean::Waves)
	ocean::Waves OceanWaves() const
	{
		return {
			.sea =
				{.windSpeed = mySettings.windSpeed.load(std::memory_order_relaxed),
				 .windDirection = mySettings.windDirection.load(std::memory_order_relaxed),
				 .fetch = mySettings.oceanFetch.load(std::memory_order_relaxed),
				 .depth = mySettings.oceanDepth.load(std::memory_order_relaxed),
				 .swellHeight = mySettings.oceanSwellHeight.load(std::memory_order_relaxed),
				 .swellPeriod = mySettings.oceanSwellPeriod.load(std::memory_order_relaxed),
				 .swellDirection = mySettings.oceanSwellDirection.load(std::memory_order_relaxed),
				 .swellSpread = mySettings.oceanSwellSpread.load(std::memory_order_relaxed),
				 .choppiness = mySettings.oceanChoppiness.load(std::memory_order_relaxed),
				 .chop = mySettings.oceanChop.load(std::memory_order_relaxed)},
			.foam = mySettings.oceanFoam.load(std::memory_order_relaxed),
			.whitecapScale = mySettings.oceanWhitecapScale.load(std::memory_order_relaxed),
			.spray = mySettings.oceanSpray.load(std::memory_order_relaxed),
			.sprayHeight = mySettings.oceanSprayHeight.load(std::memory_order_relaxed),
			.froth = mySettings.oceanFroth.load(std::memory_order_relaxed),
			.frothSize = mySettings.oceanFrothSize.load(std::memory_order_relaxed),
			.sprayDistance = mySettings.oceanSprayDistance.load(std::memory_order_relaxed),
			.foamTrails = mySettings.oceanFoamTrails.load(std::memory_order_relaxed),
			.foamTrailBlur = mySettings.oceanFoamTrailBlur.load(std::memory_order_relaxed),
			.foamTrailCurl = mySettings.oceanFoamTrailCurl.load(std::memory_order_relaxed),
			.foamTrailStreaks = mySettings.oceanFoamTrailStreaks.load(std::memory_order_relaxed),
			.breakLead = mySettings.oceanBreakLead.load(std::memory_order_relaxed)};
	}

	// whether the sea is drawn: the installed model stands on the ocean, or with none installed the sea alone is on (see
	// Scene::SetGround). the draw thread's
	bool InternalOcean() const { return myModel ? myModel->GetGround() == ModelGround::kOcean : mySeaAlone; }

	// where the scene stands on the ocean, its sea's slopes' variance along a direction (half the whole, see
	// ocean::SlopeVariance), which the sky's environment draws the sea below the horizon by (EnvironmentData::skySea); else -1
	float SeaVariance() const
	{
		if (!InternalOcean())
			return -1.0F;
		return SeaOf(OceanWaves()).variance;
	}

	// what the waves make of the sea (see Sea), found on the cpu when they change
	Sea SeaOf(const ocean::Waves& waves) const
	{
		std::scoped_lock lock(mySeaMutex);
		if (mySeaWaves != waves)
		{
			OceanData data{};
			ocean::SetWaves(data, waves);
			double variance = ocean::SlopeVariance(data);
			mySea = {.variance = static_cast<float>(0.5 * variance), .whitecapThreshold = ocean::WhitecapThreshold(waves, data)};
			auto bands = ocean::FoamBands(data);
			for (size_t bandIt = 0; bandIt < bands.size(); bandIt++)
			{
				mySea.foamLives[bandIt] = static_cast<float>(ocean::FoamLife(bands[bandIt]));
				mySea.breakingSpeeds[bandIt] = static_cast<float>(ocean::BreakingSpeed(bands[bandIt]));
			}
			mySea.shorterDivergence = static_cast<float>(ocean::ShorterDivergence(data));
			mySeaWaves = waves;
		}
		return mySea;
	}

	// the sky's dominant lights through its air: the sun as a directional light while it is above the horizon, else the
	// moon while it is (by day its light is a millionth of the sun's, not worth its shadow views and traced rays)
	static std::vector<environment::DominantLight> SkyLights(const SkyState& sky)
	{
		if (auto sun = environment::SkySun(sky.sun, sky.aerosols))
			return {sun};
		if (auto moon = environment::SkyMoon(sky.moon, sky.aerosols))
			return {moon};
		return {};
	}

	// gEnvironment's sky fields (see EnvironmentData::skySun): the sun's and the moon's disks' radiance, their illuminance
	// through the atmosphere over their solid angle (the moon's over the share of a lit sphere's light its phase shows, as
	// SkyMoonDisk draws it: a Lambertian sphere's, 2/3 at full), the aerosols, and the stars' frame and the night's glow
	static void FillSkyData(EnvironmentData& data, const SkyState& sky)
	{
		std::copy_n(glm::value_ptr(sky.sun), 3, data.skySun);
		float cosRadius = core::Cos(environment::kSkySunRadius);
		float solidAngle = 2.0F * glm::pi<float>() * (1.0F - cosRadius);
		data.skySun[3] = cosRadius;
		auto radiance = environment::SkySun(sky.sun, sky.aerosols).irradiance / solidAngle;
		std::copy_n(glm::value_ptr(radiance), 3, data.skySunRadiance);
		data.skySunRadiance[3] = 1.0F;
		data.skyAtmosphere[0] = sky.aerosols;
		std::copy_n(glm::value_ptr(sky.moon.direction), 3, data.skyMoon);
		data.skyMoon[3] = cosRadius;
		// a Lambertian sphere's phase law: the share of its full light at an elongation e from the sun (a phase angle of pi
		// less e) is (sin e - e cos e) / pi, and its full disk's mean cosine is 2/3
		float elongation = sky.moon.elongation;
		float litShare = std::max(2.0F / 3.0F * (core::Sin(elongation) - (elongation * core::Cos(elongation))) / glm::pi<float>(), 0.01F);
		auto moonRadiance = environment::SkyMoon(sky.moon, sky.aerosols).irradiance / (solidAngle * litShare);
		std::copy_n(glm::value_ptr(moonRadiance), 3, data.skyMoonRadiance);
		data.skyMoonRadiance[3] = sky.moon.illuminance;
		data.skyNight[0] = sky.sidereal;
		data.skyNight[1] = sky.latitude;
		data.skyNight[2] = static_cast<float>(SHADER_TYPES_ATMOSPHERE_NIGHT_RADIANCE);
		data.skyNight[3] = 0.0F;
		if (sky.sea >= 0.0F)
			std::ranges::copy(ocean::WaterColor(sky.water), data.skySea);
		data.skySea[3] = std::max(sky.sea, 0.0F);
	}

	// a model's directional light within this (degrees) of a dominant light's direction is the same light (see SyncLights)
	static constexpr float kMergeAngle = 5.0F;

	// toward the sky's sun as last drawn, in the world (turned back by the environment's rotation, as SyncLights turns the
	// dominant lights), which the aerial perspective is lit by
	glm::vec3 SkySunWorld() const { return SkyWorld(mySkySunDrawn); }

	// which of the lights (gLights) is the sky's sun toward sun: its own dominant light, or a model's directional light
	// merged with it (the nearest within kMergeAngle), if any (none below the horizon), for the light shafts' shadow views
	std::optional<uint32_t> SkySunLight(const glm::vec3& sun) const
	{
		std::optional<uint32_t> found;
		float best = core::Cos(glm::radians(kMergeAngle));
		for (size_t lightIt = 0; lightIt < myLightData.size(); lightIt++)
		{
			const auto& light = myLightData[lightIt];
			glm::vec3 toward(-light.direction[0], -light.direction[1], -light.direction[2]);
			if (light.type != SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL || !(glm::length(toward) > 0.0F))
				continue;
			if (float cosine = glm::dot(glm::normalize(toward), sun); cosine >= best)
			{
				best = cosine;
				found = static_cast<uint32_t>(lightIt);
			}
		}
		return found;
	}

	// the strongest directional light of the lights (gLights) by its illuminance's luminance, if any: what lights the fog
	// where the physical sky doesn't light the scene (see Record)
	std::optional<uint32_t> StrongestDirectionalLight() const
	{
		std::optional<uint32_t> found;
		float best = 0.0F;
		for (size_t lightIt = 0; lightIt < myLightData.size(); lightIt++)
		{
			const auto& light = myLightData[lightIt];
			glm::vec3 toward(-light.direction[0], -light.direction[1], -light.direction[2]);
			float luminance = (0.2126F * light.intensity[0]) + (0.7152F * light.intensity[1]) + (0.0722F * light.intensity[2]);
			if (light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL && glm::length(toward) > 0.0F && luminance > best)
			{
				best = luminance;
				found = static_cast<uint32_t>(lightIt);
			}
		}
		return found;
	}

	// draws the sky again where the sun or the moon has moved more than this (degrees) since it was last drawn (see
	// UpdateSky): a still sun's minute at real time, so that a time advancing slowly draws it every few seconds, and fast,
	// every frame
	static constexpr float kSkyRedrawAngle = 0.05F;
	// and uploads gEnvironment's sky fields alone (the disks' places, the stars' frame) where either has moved more than
	// this: a tenth of it, under a pixel, so that the sun, the moon and the stars move smoothly between the redraws (the
	// stars stepped 3 pixels every 12 seconds at real time)
	static constexpr float kSkyUpdateAngle = 0.005F;

	// the sky's directions in the world: the panorama's space turned by the environment's rotation
	glm::vec3 SkyWorld(const glm::vec3& d) const
	{
		float angle = glm::radians(mySettings.environmentRotationDegrees.load(std::memory_order_relaxed));
		float c = core::Cos(angle);
		float s = core::Sin(angle);
		return {(c * d.x) + (s * d.z), d.y, (-s * d.x) + (c * d.z)};
	}

	// the light the sky's air is lit by, as the aerial perspective marches it (FrameInputs::airLight): toward it, in the
	// world, and its illuminance at the top of the atmosphere; the sun while it is above the horizon, else the moon, whose
	// light the sun's twilight outshines until the sun sets (the switch changes nothing to see)
	glm::vec4 SkyAirLight() const
	{
		if (mySkySunUpDrawn)
			return {SkyWorld(mySkySunDrawn), static_cast<float>(SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE)};
		return {SkyWorld(mySkyMoonDrawn), mySkyMoonIlluminanceDrawn};
	}

	// for comparing runs: as many seconds a drawn frame (SPEEDO_TIME_FRAME_SECONDS), so that two runs have the sun where it
	// was, and the exposure as far adapted, at the same frame, whatever their loads and frames took. negative where not set
	[[nodiscard]] static double FixedFrameSeconds()
	{
		static const double kFrameSeconds = []
		{
			const char* seconds = std::getenv("SPEEDO_TIME_FRAME_SECONDS");
			return seconds != nullptr && *seconds != '\0' ? std::max(std::strtod(seconds, nullptr), 0.0) : -1.0;
		}();
		return kFrameSeconds;
	}

	// the time of day advanced (Settings::advanceTime) by the real time since the last frame, and the sky drawn again for
	// its sun when it has moved (see kSkyRedrawAngle): gEnvironment's sky fields, its view of itself, its panorama and the
	// prefiltering, before the frame (the same queue), into the installed environment, and its dominant lights. draw thread.
	void UpdateSky(RHI& rhi, QueueRecorder& graphics)
	{
		auto now = std::chrono::steady_clock::now();
		auto elapsed = std::chrono::duration<double>(now - myTimeLast).count();
		myTimeLast = now;
		// a fixed frame's length, once a model is in (see FixedFrameSeconds)
		const double kFrameSeconds = FixedFrameSeconds();
		if (kFrameSeconds >= 0.0)
			elapsed = myModel ? kFrameSeconds : 0.0;
		// the frames' length, for the motion blur's shutter (smoothed; the fixed one as it is)
		if (elapsed > 0.0)
			myFrameSeconds = kFrameSeconds >= 0.0 ? elapsed : std::clamp(myFrameSeconds + 0.1 * (elapsed - myFrameSeconds), 1e-3, 1.0);
		// the scene's time: while the time of day advances (Settings::advanceTime), as many times the real seconds as it
		// does (Settings::timeSpeed), so that what the winds move moves with the sun in a time lapse: the clouds race as
		// the hours do, and back when the time runs back; still while it stands still (the user's asks)
		float speed = mySettings.timeSpeed.load(std::memory_order_relaxed);
		bool advance = mySettings.advanceTime.load(std::memory_order_relaxed) && speed != 0.0F;
		double sceneElapsed = advance ? elapsed * static_cast<double>(speed) : 0.0;
		// the fog's banks drift with the wind, by the same seconds (repeatable where they are fixed); toward its direction
		// across the ground
		if (mySettings.fogBanks.load(std::memory_order_relaxed))
		{
			double direction = glm::radians(static_cast<double>(mySettings.windDirection.load(std::memory_order_relaxed)));
			double wind = mySettings.windSpeed.load(std::memory_order_relaxed);
			myFogBankDrift += glm::dvec3(core::Cos(direction), 0.0, core::Sin(direction)) * (wind * sceneElapsed);
		}
		// and the clouds with it (km; aloft it would blow harder: one wind for now), their billows rising through them as
		// they go
		if (mySettings.clouds.load(std::memory_order_relaxed))
		{
			double direction = glm::radians(static_cast<double>(mySettings.windDirection.load(std::memory_order_relaxed)));
			double wind = mySettings.windSpeed.load(std::memory_order_relaxed);
			myCloudDrift += glm::dvec3(core::Cos(direction), 0.0, core::Sin(direction)) * (wind * sceneElapsed * 1e-3);
			myCloudRise += environment::kCloudRise * sceneElapsed * 1e-3;
		}
		// and the ocean's waves (docs/ocean-plan.md: they freeze while the time stands still), from a time asked for
		// where one was (Settings::oceanTime)
		if (double asked = mySettings.oceanTime.exchange(std::numeric_limits<double>::quiet_NaN(), std::memory_order_relaxed); !std::isnan(asked))
			myOceanTime = asked;
		myOceanTime += sceneElapsed;
		myOceanTimeStep = sceneElapsed;
		myOceanTimeShown.store(myOceanTime, std::memory_order_relaxed);
		if (advance)
		{
			double hours = mySettings.timeOfDay.load(std::memory_order_relaxed) + (elapsed * speed / 3600.0);
			hours = std::fmod(hours, 24.0);
			mySettings.timeOfDay.store(static_cast<float>(hours < 0.0 ? hours + 24.0 : hours), std::memory_order_relaxed);
		}
		if (!mySky)
			return;
		auto sky = SkyNow();
		float redraw = core::Cos(glm::radians(kSkyRedrawAngle));
		float update = core::Cos(glm::radians(kSkyUpdateAngle));
		bool redrawTables = glm::dot(sky.sun, mySkySunDrawn) < redraw || glm::dot(sky.moon.direction, mySkyMoonDrawn) < redraw ||
							sky.aerosols != mySkyAerosolsDrawn || sky.sea != mySkySeaDrawn || sky.water != mySkyWaterDrawn;
		if (!redrawTables && glm::dot(sky.sun, mySkySunUploaded) >= update && glm::dot(sky.moon.direction, mySkyMoonUploaded) >= update)
			return;

		auto& device = rhi.GetPrimaryDevice();
		auto& environmentBuffer = *myEnvironment;
		EnvironmentData data{};
		FillSkyData(data, sky);
		// the sky fields alone: the irradiance is the filter's to write
		static_assert(offsetof(EnvironmentData, skySunRadiance) == offsetof(EnvironmentData, skySun) + sizeof(data.skySun));
		static_assert(offsetof(EnvironmentData, skyAtmosphere) == offsetof(EnvironmentData, skySunRadiance) + sizeof(data.skySunRadiance));
		static_assert(offsetof(EnvironmentData, skyMoon) == offsetof(EnvironmentData, skyAtmosphere) + sizeof(data.skyAtmosphere));
		static_assert(offsetof(EnvironmentData, skyMoonRadiance) == offsetof(EnvironmentData, skyMoon) + sizeof(data.skyMoon));
		static_assert(offsetof(EnvironmentData, skyNight) == offsetof(EnvironmentData, skyMoonRadiance) + sizeof(data.skyMoonRadiance));
		static_assert(offsetof(EnvironmentData, skySea) == offsetof(EnvironmentData, skyNight) + sizeof(data.skyNight));
		auto first = reinterpret_cast<const std::byte*>(&data) + offsetof(EnvironmentData, skySun);
		std::span fields(first, offsetof(EnvironmentData, skySea) + sizeof(data.skySea) - offsetof(EnvironmentData, skySun));
		mySkySunUploaded = sky.sun;
		mySkyMoonUploaded = sky.moon.direction;
		myEnvironmentVersion.fetch_add(1, std::memory_order_relaxed);
		// the fields and the redraw in one command buffer (a submit each cost a time lapse of 600x about half a millisecond
		// a frame on KosmicKrisp); the sky's lights move with the tables (every kSkyRedrawAngle, not with the fields): a
		// change of the lights redraws the sun's shadow cascades and relights the static voxels, which a 0.05 degree step
		// doesn't show (a shadow's tip moves a centimetre at 10 m), and with the fields a time lapse of 60x paid them every
		// frame rather than every 12th
		std::shared_ptr<void> used;
		RecordOnGraphics(
			graphics,
			[&](CommandBufferHandle cmd)
			{
				RecordBufferUpdate(cmd, environmentBuffer, offsetof(EnvironmentData, skySun), fields);
				if (redrawTables)
					used = RecordEnvironment(cmd, graphics, *mySky, environmentBuffer, sky.aerosols);
			});
		if (!redrawTables)
			return;
		RetireAfterGraphicsWork(graphics, std::move(used));
		myEnvironmentLights = SkyLights(sky);
		RememberSkyDrawn(sky);
	}

	// what the sky was drawn for (see UpdateSky)
	void RememberSkyDrawn(const SkyState& sky)
	{
		mySkySunDrawn = sky.sun;
		mySkyMoonDrawn = sky.moon.direction;
		mySkyAerosolsDrawn = sky.aerosols;
		mySkySeaDrawn = sky.sea;
		mySkyWaterDrawn = sky.water;
		mySkyMoonIlluminanceDrawn = sky.moon.illuminance;
		mySkySunUpDrawn = static_cast<bool>(environment::SkySun(sky.sun, sky.aerosols));
		mySkySunUploaded = sky.sun;
		mySkyMoonUploaded = sky.moon.direction;
	}

	// prefilters an environment on the gpu (see EnvironmentFilter::Record), before the frames that sample it (the same
	// queue), keeping what it reads until the gpu is done. draw thread.
	// records an environment's prefiltering (see EnvironmentFilter::Record) into cmd, a command buffer of the graphics
	// queue's; returns what the commands use, to retire once the submit they are in is done
	[[nodiscard]] std::shared_ptr<void> RecordEnvironment(
		CommandBufferHandle cmd,
		QueueRecorder& graphics,
		const EnvironmentTexture& environment,
		const Buffer& environmentBuffer,
		float skyAerosols = 1.0F)
	{
		return myEnvironmentFilter->Record(
			cmd, myPipeline, environment, environmentBuffer, skyAerosols, graphics.queue.GetProfiler(), myRenderer ? myRenderer->GetTimingGroup() : 0);
	}

	// the same in a submit of its own
	void RecordEnvironment(
		QueueRecorder& graphics, const EnvironmentTexture& environment, const Buffer& environmentBuffer, float skyAerosols = 1.0F)
	{
		std::shared_ptr<void> used;
		RecordOnGraphics(graphics, [&](CommandBufferHandle cmd) { used = RecordEnvironment(cmd, graphics, environment, environmentBuffer, skyAerosols); });
		RetireAfterGraphicsWork(graphics, std::move(used));
	}

	// uploads gLights if it changed: the model's lights, then the environment's dominant lights as directional lights
	// (turned and scaled as the environment is: they were taken out of it, see environment::ExtractDominantLights), or
	// before any environment is installed, the sky's sun where the time of day puts it. if one of the model's directional
	// lights already shines from where one of them does (within kMergeAngle), they are the same light, merged: the model's
	// (as authored, and maybe animated) is kept alone, unless merging is off (mySettings.mergeLights). call on the draw thread.
	void SyncLights(RHI& rhi, QueueRecorder& graphics)
	{
		std::vector<LightData> lights = mySceneLightData;
		// the model's lights' sizes: the ui's, else a directional light the sun's, a point or spot light none
		{
			auto sizes = myLightSizes.Read();
			const auto& set = sizes.Get();
			for (size_t lightIt = 0; lightIt < lights.size(); lightIt++)
			{
				auto& light = lights[lightIt];
				float size = light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL ? environment::kSkySunRadius : 0.0F;
				if (lightIt < set.size() && !std::isnan(set[lightIt]))
					size = std::max(light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL ? glm::radians(set[lightIt]) : set[lightIt], 0.0F);
				light.size = size;
			}
		}
		std::vector<environment::DominantLight> dominants = myEnvironmentLights ? *myEnvironmentLights : SkyLights(SkyNow());

		// the panorama's space to the world's (the inverse of the shader's EnvironmentDirection)
		float angle = glm::radians(mySettings.environmentRotationDegrees.load(std::memory_order_relaxed));
		float intensity = EnvironmentIntensity();
		float c = core::Cos(angle);
		float s = core::Sin(angle);
		float cosMerge = core::Cos(glm::radians(kMergeAngle));
		bool merge = mySettings.mergeLights.load(std::memory_order_relaxed);

		std::vector<DominantLightInfo> info;
		for (const auto& dominant : dominants)
		{
			const auto& d = dominant.direction;
			LightData light{};
			light.direction[0] = -((c * d[0]) + (s * d[2]));
			light.direction[1] = -d[1];
			light.direction[2] = -((-s * d[0]) + (c * d[2]));
			for (size_t channel = 0; channel < 3; channel++)
				light.intensity[channel] = dominant.irradiance[channel] * intensity;
			light.type = SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL;
			light.size = dominant.angularRadius;

			glm::vec3 direction(light.direction[0], light.direction[1], light.direction[2]);
			bool merged = merge && std::ranges::any_of(
									   mySceneLightData,
									   [&direction, cosMerge](const LightData& sceneLight)
									   {
										   glm::vec3 sceneDirection(sceneLight.direction[0], sceneLight.direction[1], sceneLight.direction[2]);
										   return sceneLight.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL && glm::length(sceneDirection) > 0.0F &&
												  glm::dot(glm::normalize(sceneDirection), glm::normalize(direction)) >= cosMerge;
									   });
			// a model's lights leave room for the dominant lights (see UpdateLights)
			if (!merged)
				lights.push_back(light);
			info.push_back(
				{.lux = (0.2126F * dominant.irradiance[0]) + (0.7152F * dominant.irradiance[1]) + (0.0722F * dominant.irradiance[2]),
				 .merged = merged});
		}
		// for the ui, when it changed (one lock at a time)
		bool changed = false;
		{
			auto shown = myEnvironmentLightInfo.Read();
			changed = shown.Get() != info;
		}
		if (changed)
			myEnvironmentLightInfo.Write().Get() = std::move(info);

		auto bytes = std::as_bytes(std::span(lights));
		if (lights.size() == myLightData.size() && std::ranges::equal(bytes, std::as_bytes(std::span(myLightData))))
			return;
		UpdateBufferOnGraphics(graphics, *myLights, 0, bytes);
		myLightCount = static_cast<uint32_t>(lights.size());
		myLightData = std::move(lights);
	}


	// writes texture views, starting at slot first (see UpdateBufferOnGraphics). call on the draw thread.
	void UpdateTextureViews(
		RHI& rhi, QueueRecorder& graphics, uint32_t first, std::span<const TextureView> views)
	{
		ENSURE(first + views.size() <= SHADER_TYPES_TEXTURE_VIEW_COUNT);

		UpdateBufferOnGraphics(
			graphics, *myTextureViews, first * sizeof(TextureView), std::as_bytes(views));
	}


	// a frame's histograms (gExposureHistogram, read once the frame's previous use is done). auto exposure: what the
	// scene's luminance is, the mean log2 luminance of the pixels between the 50th and 95th percentile (the darkest and
	// the brightest left out; the lit pixels weighing most at night, where enough of the view is lit: see kLitShare), toward
	// which the exposure moves, a little each frame (by elapsed time), so that it is kAutoExposureKey, less up to
	// kNightStops as the scene darkens from daylight's luminance to a lit street's at night (see kDaylightLog2): a night
	// shown darker than a day, as the eye and a photographer have it (with one key, Bistro at night was lifted 8.7 stops
	// to look as bright as at noon, 2.5). and how far the camera looks: the median of the drawn
	// pixels' distances from the eye, toward which myLookDistances moves the same way (the indirect lighting's finer clips
	// are centered toward it, see gi::MakeClipmap). each view by its own pixels (split screen's: a sunlit roof beside a dark
	// corridor, one exposure for both blew the roof out). call on the draw thread.
	void UpdateAutoExposure(RHI& rhi, uint32_t frameIndex)
	{
		constexpr double kAdaptationSpeed = 2.0; // per second, of what is left to the target, as an exponential decay

		auto now = std::chrono::steady_clock::now();
		auto elapsed = myAutoExposureLast ? std::chrono::duration<double>(now - *myAutoExposureLast).count() : 0.0;
		myAutoExposureLast = now;
		// a fixed frame's length where runs are compared (see FixedFrameSeconds), as the scene's clock takes it: by the
		// real time a quicker run's frames arrived less adapted than a slower one's, the lighting having taken the frame's
		// length (the motion tests' exposures differed by the variants' speed). above 0: a clock that stands still would
		// leave the exposure where it began
		if (auto fixed = FixedFrameSeconds(); fixed > 0.0 && elapsed > 0.0)
			elapsed = fixed;
		// a view's first measure is taken as it is (a view split screen adds starts settled). by the time elapsed, whatever
		// it is, so that the exposure takes as long to settle at any frame rate (a long frame, a load's, used to take the
		// target at once past a second: whether it did depended on how the frames went)
		auto adapt = [elapsed](std::atomic<float>& value, bool& measured, float target)
		{
			auto current = value.load(std::memory_order_relaxed);
			if (elapsed <= 0.0 || !measured)
				current = target;
			else
				current += (target - current) * static_cast<float>(1.0 - core::Exp(-elapsed * kAdaptationSpeed));
			measured = true;
			value.store(current, std::memory_order_relaxed);
		};

		// a capture's frame measured its view alone, at the capture's size: the views' exposures and focus hold
		if (std::exchange(myViewCaptureFrames[frameIndex], false))
			return;

		auto& histogram = *myExposureHistogram;
		auto memory = histogram.Map();
		std::array<uint32_t, SHADER_TYPES_FRAME_HISTOGRAM_BINS> views{};
		std::memcpy(views.data(), memory.data() + (static_cast<size_t>(frameIndex) * sizeof(views)), sizeof(views));
		histogram.Unmap();

		auto grid = myViews.GetGrid();
		for (size_t viewIt = 0; viewIt < std::min<size_t>(static_cast<size_t>(grid.x) * grid.y, SHADER_TYPES_SPLIT_VIEW_COUNT); viewIt++)
			UpdateViewExposure(viewIt, std::span(views).subspan(viewIt * SHADER_TYPES_HISTOGRAM_BINS, SHADER_TYPES_HISTOGRAM_BINS), adapt);
	}

	// a view's auto exposure and look distance, by its histograms (see UpdateAutoExposure)
	template <typename Adapt>
	void UpdateViewExposure(size_t view, std::span<const uint32_t> bins, Adapt&& adapt)
	{
		constexpr double kAutoExposureKey = 0.2;
		// the scene's mean log2 luminance (in the renderer's units) of daylight and of night: 2^-4, about 2900 cd/m^2 scaled
		// as the sky's sun is (see SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE), EV100 14, a sunny street (Bistro's at noon, -4.2),
		// and 2^-11, 22 cd/m^2, EV100 7, a lit street at night (Bistro's, -10.5); between them the key falls linearly
		constexpr double kDaylightLog2 = -4.0;
		constexpr double kNightLog2 = -11.0;
		constexpr double kNightStops = 2.0;
		// and on down to moonlight, 2^-21 (a full moon's ground, 0.01 cd/m^2), by kMoonlightStops more: a moonlit night
		// darker still, as the eye has it (the user's call, 2026-11-05), seen by its rods (ViewData::scotopic, see
		// Scotopic): the moonlit ground about 0.02 linear, a dark gray the display still shows (3 stops more, 0.006, was
		// black but for the highlights)
		constexpr double kMoonlightLog2 = -21.0;
		constexpr double kMoonlightStops = 1.3;
		// the eye's night vision takes over as the scene darkens through the mesopic range, from 3 cd/m^2 (2^-14) to 0.003
		// (2^-24): the rods alone under a quarter moon
		constexpr double kPhotopicLog2 = -14.0;
		constexpr double kScotopicLog2 = -24.0;
		{
			std::span<const uint32_t> distances(bins.data() + SHADER_TYPES_EXPOSURE_BINS, SHADER_TYPES_DISTANCE_BINS);
			uint64_t drawn = std::accumulate(distances.begin(), distances.end(), uint64_t{0});
			myLookDrawn[view] = drawn > 0;
			if (drawn > 0)
			{
				uint64_t counted = 0;
				size_t medianBin = 0;
				for (; medianBin + 1 < distances.size(); medianBin++)
				{
					counted += distances[medianBin];
					if (counted * 2 >= drawn)
						break;
				}
				auto log2Distance = SHADER_TYPES_DISTANCE_LOG2_MIN +
									((static_cast<double>(medianBin) + 0.5) / SHADER_TYPES_DISTANCE_BINS * (SHADER_TYPES_DISTANCE_LOG2_MAX - SHADER_TYPES_DISTANCE_LOG2_MIN));
				adapt(myLookDistances[view], myLookDistanceMeasured[view], static_cast<float>(core::Exp2(log2Distance)));
			}
			// and the autofocus modes' (see MeasuredFocusUnits): the median of what is under the view's center spot and
			// its center zone, and the nearest tenth of the whole view; where nothing is drawn there (the sky), each stays
			auto percentile = [&adapt](std::span<const uint32_t> counts, uint64_t numerator, uint64_t denominator, std::atomic<float>& distance, bool& measured)
			{
				uint64_t total = std::accumulate(counts.begin(), counts.end(), uint64_t{0});
				if (total == 0)
					return;
				uint64_t counted = 0;
				size_t bin = 0;
				for (; bin + 1 < counts.size(); bin++)
				{
					counted += counts[bin];
					if (counted * denominator >= total * numerator)
						break;
				}
				auto log2Distance = SHADER_TYPES_DISTANCE_LOG2_MIN +
									((static_cast<double>(bin) + 0.5) / static_cast<double>(counts.size()) * (SHADER_TYPES_DISTANCE_LOG2_MAX - SHADER_TYPES_DISTANCE_LOG2_MIN));
				adapt(distance, measured, static_cast<float>(core::Exp2(log2Distance)));
			};
			const auto* focusBins = bins.data() + SHADER_TYPES_EXPOSURE_BINS + SHADER_TYPES_DISTANCE_BINS;
			percentile(std::span(focusBins, SHADER_TYPES_FOCUS_BINS), 1, 2, myFocusDistances[view], myFocusMeasured[view]);
			percentile(std::span(focusBins + SHADER_TYPES_FOCUS_BINS, SHADER_TYPES_FOCUS_BINS), 1, 2, myZoneDistances[view], myZoneMeasured[view]);
			percentile(distances, 1, 10, myNearDistances[view], myNearMeasured[view]);
		}

		// at night the lit parts of the view govern: each pixel weighs whole in the percentiles where it is in the eye's
		// photopic range (above kPhotopicLog2: every daylit surface, a lit street at 2^-11), and below it by its
		// luminance's share of that level (the mesopic range: a dim street between its lamps, a twilight sky, a moonlit
		// ground), as the eye's adaptation and the viewer's attention favour what is lit. by the whole view's percentiles
		// a lit street under a night sky, from above, with the sky and the unlit roofs over half of the view (the user's
		// pose 543.0920,1718.0579,716.2755,-20.047,-76.637 over Bistro at 21:52 on the 21st of June: p50 -25, p95 -11),
		// read as moonlight (a mean of -19), and its facades, lit at 2^-11, came out 8 times white. the weighed
		// percentiles' mean stands where the weight is kLitShare of the view or more, blended in stops from the plain
		// percentiles' below it (a lit street panned off the view's bottom hands the exposure to the sky over the last
		// kLitShare of it; a lamp in a dark field is a highlight), and a view with nothing lit, moonlight alone, keys on
		// its own percentiles, as before: the exposure follows the moon down. the day is photopic throughout (a daylit
		// interior is 10 to 100 cd/m^2; Sponza's darkest twentieth by day, 2^-14.5, weighs 0.7): unchanged. a step at a
		// level (whole above 2^-16, none below 2^-20) counted a dusk sky whole until it fell out: the exposure rose 1.3
		// stops as the sky dimmed and fell back 2 once it was gone, a dip in a time lapse; by the luminance the sky's
		// weight fades with its light, and the dip is half a stop
		constexpr double kLitShare = 0.03;

		uint64_t total = std::accumulate(bins.begin(), bins.begin() + SHADER_TYPES_EXPOSURE_BINS, uint64_t{0});
		if (total == 0)
			return;
		auto binLog2Luminance = [](size_t binIt)
		{
			return SHADER_TYPES_EXPOSURE_LOG2_MIN +
				   ((static_cast<double>(binIt) + 0.5) / SHADER_TYPES_EXPOSURE_BINS * (SHADER_TYPES_EXPOSURE_LOG2_MAX - SHADER_TYPES_EXPOSURE_LOG2_MIN));
		};
		// a view lit by nothing says nothing of the exposure: neither measured nor taken as its first measure. the frames
		// drawn before the environment is installed are black, every pixel in the histogram's floor (log2 of 1e-8, see
		// composite.slang), and their target, 21 stops up, was taken as it was: the lit frames after them came out white,
		// the exposure falling back over seconds (the startup's white flash, the user's report, 2026-11-11). lit is more
		// than a hundredth of the pixels above 2^-26, past the darkest a lit view keys on (moonlight's ground 2^-21, the
		// eye's night vision whole at 2^-24)
		constexpr double kUnlitLog2 = -26.0;
		constexpr uint64_t kLitPixelShareDivisor = 100;
		uint64_t litPixelCount = 0;
		for (size_t binIt = 0; binIt < SHADER_TYPES_EXPOSURE_BINS; binIt++)
			if (binLog2Luminance(binIt) > kUnlitLog2)
				litPixelCount += bins[binIt];
		if (litPixelCount * kLitPixelShareDivisor <= total)
			return;
		auto litWeight = [&binLog2Luminance](size_t binIt) { return core::Exp2(std::min(binLog2Luminance(binIt) - kPhotopicLog2, 0.0)); };
		// the mean log2 luminance of the pixels between the 50th and 95th percentile of the histogram with each bin's
		// pixels weighed by weightOf, none where it weighs nothing
		auto percentileMean = [&bins, &binLog2Luminance](auto&& weightOf) -> std::optional<double>
		{
			double weighted = 0.0;
			for (size_t binIt = 0; binIt < SHADER_TYPES_EXPOSURE_BINS; binIt++)
				weighted += weightOf(binIt) * bins[binIt];
			if (weighted <= 0.0)
				return std::nullopt;
			auto low = weighted * 0.5;
			auto high = weighted * 0.95;
			double counted = 0.0;
			double sum = 0.0;
			double weight = 0.0;
			for (size_t binIt = 0; binIt < SHADER_TYPES_EXPOSURE_BINS; binIt++)
			{
				// the part of the bin between the percentiles
				auto count = weightOf(binIt) * bins[binIt];
				auto from = std::max(counted, low);
				auto to = std::min(counted + count, high);
				counted += count;
				if (to <= from)
					continue;
				sum += binLog2Luminance(binIt) * (to - from);
				weight += to - from;
			}
			if (weight <= 0.0)
				return std::nullopt;
			return sum / weight;
		};
		auto meanAll = percentileMean([](size_t) { return 1.0; });
		if (!meanAll)
			return;
		double mean = *meanAll;
		double litShare = 0.0;
		for (size_t binIt = 0; binIt < SHADER_TYPES_EXPOSURE_BINS; binIt++)
			litShare += litWeight(binIt) * bins[binIt];
		litShare /= static_cast<double>(total);
		double lit = std::clamp(litShare / kLitShare, 0.0, 1.0);
		if (lit > 0.0)
			if (auto meanLit = percentileMean(litWeight))
				mean = std::lerp(*meanAll, *meanLit, lit);
		double darkness = std::clamp((kDaylightLog2 - mean) / (kDaylightLog2 - kNightLog2), 0.0, 1.0);
		// the night vision's share by the scene's luminance, whether or not the exposure follows it
		double night = std::clamp((kNightLog2 - mean) / (kNightLog2 - kMoonlightLog2), 0.0, 1.0);
		double scotopic = std::clamp((kPhotopicLog2 - mean) / (kPhotopicLog2 - kScotopicLog2), 0.0, 1.0);
		adapt(myScotopic[view], myScotopicMeasured[view], static_cast<float>(scotopic));
		double target = core::Log2(kAutoExposureKey) - (kNightStops * darkness) - (kMoonlightStops * night) - mean;
		// SPEEDO_EXPOSURE_LOG=1: what the exposure keys on, every frame for the first 120 measured (the startup's) and every
		// 30th after: the histogram's percentiles, the lit share, the mean and the target
		static const bool kLog = [] { const char* log = std::getenv("SPEEDO_EXPOSURE_LOG"); return log != nullptr && std::string_view(log) == "1"; }();
		uint64_t logFrame = view == 0 ? myExposureLogFrame++ : 0;
		if (kLog && view == 0 && (logFrame < 120 || logFrame % 30 == 0))
		{
			auto percentile = [&bins, &binLog2Luminance, total](double share)
			{
				double at = static_cast<double>(total) * share;
				double count = 0.0;
				for (size_t binIt = 0; binIt < SHADER_TYPES_EXPOSURE_BINS; binIt++)
				{
					count += bins[binIt];
					if (count >= at)
						return binLog2Luminance(binIt);
				}
				return static_cast<double>(SHADER_TYPES_EXPOSURE_LOG2_MAX);
			};
			std::println(
				"exposure: p5 {:.1f} p25 {:.1f} p50 {:.1f} p75 {:.1f} p95 {:.1f} p99 {:.1f} lit {:.3f} mean {:.2f} (all {:.2f}) darkness {:.2f} night {:.2f} scotopic {:.2f} target {:+.2f} current {:+.2f}",
				percentile(0.05), percentile(0.25), percentile(0.5), percentile(0.75), percentile(0.95), percentile(0.99), litShare, mean, *meanAll, darkness, night, scotopic,
				target, myAutoExposureStops[view].load(std::memory_order_relaxed));
		}
		if (!mySettings.cameras[view].AutoExposure())
			return;
		adapt(myAutoExposureStops[view], myAutoExposureMeasured[view], static_cast<float>(target));
	}


	// what KHR_animation_pointer channels (and lights that follow nodes) set, as the model's last Animate left it: patches
	// and uploads the materials, texture views and lights that changed. call on the draw thread.
	void ApplyPointerValues(RHI& rhi, QueueRecorder& graphics, const Model& model)
	{
		const auto& animation = model.GetDesc().animation;
		if (animation.pointerTargets.empty() && animation.lightLinks.empty())
			return;
		auto values = model.GetPointerValues();
		auto valuesOf = [&values](const ScenePointerTarget& target)
		{
			return target.valueBase + target.valueCount <= values.size() ? values.subspan(target.valueBase, target.valueCount)
																		 : std::span<const float>{};
		};

		// the materials, uploaded as one range from the first that changed to the last
		std::optional<size_t> first;
		size_t last = 0;
		for (size_t targetIt = 0; targetIt < animation.pointerTargets.size(); targetIt++)
		{
			const auto& target = animation.pointerTargets[targetIt];
			if (target.kind != ScenePointerTarget::Kind::kMaterial || target.index >= myModelMaterialData.size() ||
				target.index >= model.GetDesc().materials.size())
				continue;
			// the emissive factor times its strength, the target after it (see MaterialProperty::kEmissive)
			auto property = MaterialProperty{target.property};
			if (property == MaterialProperty::kEmissiveStrength)
				continue;
			float scale = 1.0F;
			if (property == MaterialProperty::kEmissive && targetIt + 1 < animation.pointerTargets.size())
				if (auto strength = valuesOf(animation.pointerTargets[targetIt + 1]); !strength.empty())
					scale = strength[0];
			auto& data = myModelMaterialData[target.index];
			auto before = data;
			ApplyMaterialProperty(data, model.GetDesc().materials[target.index], property, valuesOf(target), scale);
			if (std::memcmp(&before, &data, sizeof(MaterialData)) != 0)
			{
				first = std::min<size_t>(first.value_or(target.index), target.index);
				last = std::max<size_t>(last, target.index);
			}
		}
		if (first)
			UpdateMaterials(rhi, graphics, static_cast<uint32_t>(1 + *first), std::span(myModelMaterialData).subspan(*first, last - *first + 1));

		// the texture transforms (offset, rotation and scale, the three targets from the offset's)
		for (auto& animated : myAnimatedTextureViews)
		{
			if (animated.target + 2 >= animation.pointerTargets.size())
				continue;
			auto offset = valuesOf(animation.pointerTargets[animated.target]);
			auto rotation = valuesOf(animation.pointerTargets[animated.target + 1]);
			auto scale = valuesOf(animation.pointerTargets[animated.target + 2]);
			if (offset.size() < 2 || rotation.empty() || scale.size() < 2)
				continue;
			auto transform = TextureTransform({offset[0], offset[1]}, rotation[0], {scale[0], scale[1]});
			auto view = animated.data;
			std::ranges::copy(std::span(transform).first(3), view.uTransform);
			std::ranges::copy(std::span(transform).last(3), view.vTransform);
			if (std::memcmp(&view, &animated.data, sizeof(TextureView)) != 0)
			{
				animated.data = view;
				UpdateTextureViews(rhi, graphics, animated.view, std::span(&view, 1));
			}
		}

		// the lights that follow nodes (and their visibility), and whose values animate
		if (model.AnimatesLights())
		{
			auto lights = model.GetLights();
			auto same = [](const SceneLight& a, const SceneLight& b)
			{
				return a.position == b.position && a.direction == b.direction && a.intensity == b.intensity && a.color == b.color &&
					   a.range == b.range && a.innerConeAngle == b.innerConeAngle && a.outerConeAngle == b.outerConeAngle;
			};
			if (!std::ranges::equal(lights, myAnimatedLights, same))
			{
				myAnimatedLights.assign(lights.begin(), lights.end());
				UpdateLights(lights);
			}
		}

		// the views, when they look through a camera that animates
		if (model.AnimatesCameras())
			myViews.UpdateSceneCameras(model.GetCameras());
	}


	// binds what the device's ray queries trace (gBvhScene, a top level structure per frame index) in the main layout
	void BindAccelerationStructures(const AccelerationStructures& structures)
	{
		for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
			myPipeline.SetDescriptorData(
				myPipeline.GetLayoutHandle("Main"), "gBvhScene",
				static_cast<::AccelerationStructureHandle<kGraphicsApi>>(structures.GetTopLevel(frameIt)),
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
	}

	// an install's bind (draw thread), after the shaders' switch to the variant its model was loaded for (hardware: its
	// structures', see LoadAndInstallModels; none: either), where that isn't the one in use: no frame draws the one with
	// the other's structures. while pipelines are being made (KosmicKrisp's cold ray query kernels: a minute) it is kept,
	// and Prepare tries it again next frame, the installed model drawn meanwhile: waiting for them, the draw thread stopped
	// for longer than the crash watch's 20 s, and queued again as a draw call, it ran again in the same drain of them
	// (WindowedApplication's, until the queue is empty), as long as they were made; dropped where the switch was (the
	// settings chose the variant in use again before it installed)
	struct DeferredBind
	{
		std::optional<bool> hardware;
		std::string name;
		DrawCall bind;
	};
	std::vector<DeferredBind> myDeferredBinds; // draw thread
	void BindAfterRayQuerySwitch(QueueRecorder& graphics, std::optional<bool> hardware, std::string name, DrawCall bind)
	{
		if (hardware && *hardware != myHardwareRayQueries.load(std::memory_order_relaxed))
			switch (InternalApplyRayQuerySwitch(graphics))
			{
			case RayQuerySwitchResult::kApplied:
				break;
			case RayQuerySwitchResult::kBusy:
				myDeferredBinds.push_back({.hardware = hardware, .name = std::move(name), .bind = std::move(bind)});
				return;
			case RayQuerySwitchResult::kNone:
				std::println("{}: not installed, loaded for the ray queries' other variant than is now chosen", name);
				return;
			}
		bind(graphics);
	}

	// makes an uploaded model the one being drawn, with its materials and their textures (by material), retiring the
	// previous ones. call on the draw thread.
	// an install a load queued to the draw thread and not yet bound (see Scene::HasPendingInstalls): counted while one is
	// held, by the load as it queues the install and then by the install's bind (TransitionThenBind's, after its uploads),
	// and given back once the bind has run and is gone
	struct PendingInstall
	{
		explicit PendingInstall(std::atomic_uint32_t& count)
			: myCount(count)
		{
			myCount.fetch_add(1, std::memory_order_relaxed);
		}
		~PendingInstall() { myCount.fetch_sub(1, std::memory_order_release); }
		PendingInstall(const PendingInstall&) = delete;
		PendingInstall& operator=(const PendingInstall&) = delete;
		PendingInstall(PendingInstall&&) = delete;
		PendingInstall& operator=(PendingInstall&&) = delete;

	private:
		std::atomic_uint32_t& myCount;
	};
	std::atomic_uint32_t myPendingInstallCount{0};

	void InstallModel(
		RHI& rhi,
		QueueRecorder& graphics,
		const std::shared_ptr<Model>& model,
		std::vector<MaterialTextures> textures,
		std::vector<std::string> filePaths,
		ModelArrangement arrangement,
		std::optional<bool> hardware,
		bool again,
		std::shared_ptr<PendingInstall> pending)
	{
		ZoneScopedN("WindowedApplication::InstallModel");

		rhi::CrashEvent(std::format("model installed: {}", model->GetDesc().name));

		// each resource once: materials share textures
		Uploads uploads;
		for (const auto* buffer : model->GetUploadedBuffers())
			uploads.buffers.emplace_back(buffer, model->GetUpload());
		for (const auto& material : textures)
			for (const auto* texture :
				 {&material.diffuse, &material.alpha, &material.normal, &material.emissive, &material.occlusion, &material.metallicRoughness,
				  &material.specular, &material.specularColor, &material.clearcoat, &material.clearcoatRoughness, &material.clearcoatNormal,
				  &material.sheenColor, &material.sheenRoughness, &material.transmission, &material.thickness,
				  &material.anisotropy, &material.iridescence, &material.iridescenceThickness,
				  &material.diffuseTransmission, &material.diffuseTransmissionColor, &material.retroreflection, &material.multiscatterColor})
				if (texture->image &&
					std::ranges::none_of(uploads.images, [&texture](const auto& image) { return image.first == texture->image; }))
					uploads.images.emplace_back(texture->image, texture->upload);

		// everything is switched at once, after the textures are readable: one descriptor set update, and no frame draws
		// the new model with the old materials or the other way around
		// (after the shaders' switch to its variant, where it was loaded for the other: see BindAfterRayQuerySwitch)
		DrawCall bind = [this, &rhi, model, textures = std::move(textures), filePaths = std::move(filePaths), arrangement, again, pending = std::move(pending)](QueueRecorder& graphics) mutable
		{
			auto& device = rhi.GetPrimaryDevice();
			auto& pipeline = myPipeline;
			const auto& blackView = *myBlackTextureView;

			const auto mainLayout = pipeline.GetLayoutHandle("Main");

			// each texture once, in the slots from kModelTextureFirstSlot. the previous model's slots go back to black.
			std::vector<std::pair<std::shared_ptr<Image>, std::shared_ptr<ImageView>>> modelTextures;
			core::UnorderedMap<const Image*, uint32_t> textureSlots;
			auto slotOf = [&](const Texture& texture) -> std::optional<uint32_t>
			{
				const auto& [image, view, upload, normalYUp] = texture;
				if (!image)
					return std::nullopt;

				if (auto slotIt = textureSlots.find(image.get()); slotIt != textureSlots.end())
					return slotIt->second;

				ENSUREF(modelTextures.size() < kModelTextureMaxCount, "more than {} textures in a model", kModelTextureMaxCount);

				auto slot = static_cast<uint32_t>(kModelTextureFirstSlot + modelTextures.size());
				pipeline.SetDescriptorData(
					mainLayout, "gTextures",
					ImageBinding{.sampler = {}, .imageView = *view, .layout = image->GetDesc().layout},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
					slot);

				modelTextures.emplace_back(image, view);
				textureSlots.emplace(image.get(), slot);

				return slot;
			};

			const auto& descMaterials = model->GetDesc().materials;

			// each distinct sampler once: the default in its slot, the others in the rest (see TextureRef::sampler)
			std::vector<SamplerDesc> samplerDescs;
			auto samplerSlotOf = [&samplerDescs](const SamplerDesc& desc) -> uint32_t
			{
				static const SamplerDesc kDefault = ToRhi(TextureRef{}.sampler);
				if (desc == kDefault)
					return kDefaultSamplerId;
				auto samplerDescIt = std::ranges::find(samplerDescs, desc);
				if (samplerDescIt == samplerDescs.end())
				{
					ENSUREF(
						samplerDescs.size() < kModelSamplerSlots.size(),
						"more than {} different samplers in a model (kModelSamplerSlots)",
						kModelSamplerSlots.size());
					samplerDescIt = samplerDescs.insert(samplerDescs.end(), desc);
				}
				return kModelSamplerSlots[static_cast<size_t>(samplerDescIt - samplerDescs.begin())];
			};

			// each distinct view once, from 1 (0 is material 0's, see InstallImage)
			std::vector<TextureView> views;
			std::vector<AnimatedTextureView> animatedViews;
			core::UnorderedMap<TextureViewKey, uint32_t, TextureViewKeyHash> viewIds;
			auto viewOf = [&, this](const Texture& texture, const TextureRef& ref) -> std::optional<uint32_t>
			{
				auto textureSlot = slotOf(texture);
				if (!textureSlot)
					return std::nullopt;

				auto samplerSlot = samplerSlotOf(ToRhi(ref.sampler));
				auto [viewIdIt, inserted] = viewIds.try_emplace(
					TextureViewKey{
						.textureSlot = *textureSlot,
						.samplerSlot = samplerSlot,
						.texCoord = ref.texCoord,
						.transform = std::bit_cast<std::array<uint32_t, 6>>(ref.transform),
						.animated = static_cast<uint32_t>(ref.animatedTransform + 1),
						.flags = texture.normalYUp ? SHADER_TYPES_TEXTURE_VIEW_FLAG_NORMAL_Y_UP : 0U},
					0U);
				if (inserted)
				{
					ENSUREF(
						1 + views.size() < SHADER_TYPES_TEXTURE_VIEW_COUNT,
						"more than {} texture views in a model (SHADER_TYPES_TEXTURE_VIEW_COUNT)",
						SHADER_TYPES_TEXTURE_VIEW_COUNT - 1);
					viewIdIt->second = static_cast<uint32_t>(1 + views.size());
					views.push_back(MakeTextureView(*textureSlot, samplerSlot, ref, texture.normalYUp ? SHADER_TYPES_TEXTURE_VIEW_FLAG_NORMAL_Y_UP : 0U));
					if (ref.animatedTransform >= 0)
						animatedViews.push_back({.view = viewIdIt->second, .target = static_cast<uint32_t>(ref.animatedTransform), .data = views.back()});
				}
				return viewIdIt->second;
			};

			std::vector<MaterialData> materials(textures.size(), DefaultMaterialData());
			uint8_t groundPattern = mySettings.groundPattern.load(std::memory_order_relaxed);
			myGroundPattern = groundPattern;
			for (size_t materialIt = 0; materialIt < materials.size(); materialIt++)
			{
				auto& material = materials[materialIt];
				const auto& desc = descMaterials[materialIt];
				std::ranges::fill(material.color, 1.0F);
				material.alphaCutoff = desc.alphaCutoff;
				if (model->GetGroundMaterial() == materialIt || model->GetHorizonMaterial() == materialIt)
				{
					material.checker = kGroundChecker;
					material.groundPattern = groundPattern;
				}
				std::copy_n(glm::value_ptr(desc.emissive), 3, material.emissive);
				material.metallic = desc.metallic;
				material.roughness = desc.roughness;
				material.specular = desc.specular;
				std::copy_n(glm::value_ptr(desc.specularColor), 3, material.specularColor);
				material.specularColor[3] = desc.ior;
				if (desc.specularGlossiness)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS;
					material.roughness = desc.glossiness;
				}
				if (auto view = viewOf(textures[materialIt].specular, desc.specularTexture))
				{
					material.specularView = *view;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_SPECULAR_TEXTURE;
				}
				if (auto view = viewOf(textures[materialIt].specularColor, desc.specularColorTexture))
				{
					material.specularColorView = *view;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_SPECULAR_COLOR_TEXTURE;
				}
				auto layers = LayersOf(model->GetDesc(), materialIt);
				if (layers.clearcoat)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT;
					material.clearcoat[0] = desc.clearcoat;
					material.clearcoat[1] = desc.clearcoatRoughness;
					material.clearcoat[2] = desc.clearcoatNormalScale;
					for (auto [texture, ref, view, flag] : std::array{
							 std::tuple{&textures[materialIt].clearcoat, &desc.clearcoatTexture, &material.clearcoatView, SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_TEXTURE},
							 std::tuple{&textures[materialIt].clearcoatRoughness, &desc.clearcoatRoughnessTexture, &material.clearcoatRoughnessView, SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_ROUGHNESS_TEXTURE},
							 std::tuple{&textures[materialIt].clearcoatNormal, &desc.clearcoatNormalTexture, &material.clearcoatNormalView, SHADER_TYPES_MATERIAL_FLAG_CLEARCOAT_NORMAL_TEXTURE}})
						if (auto id = viewOf(*texture, *ref))
						{
							*view = *id;
							material.flags |= flag;
						}
				}
				if (layers.sheen)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_SHEEN;
					std::copy_n(glm::value_ptr(desc.sheenColor), 3, material.sheen);
					material.sheen[3] = desc.sheenRoughness;
					for (auto [texture, ref, view, flag] : std::array{
							 std::tuple{&textures[materialIt].sheenColor, &desc.sheenColorTexture, &material.sheenColorView, SHADER_TYPES_MATERIAL_FLAG_SHEEN_COLOR_TEXTURE},
							 std::tuple{&textures[materialIt].sheenRoughness, &desc.sheenRoughnessTexture, &material.sheenRoughnessView, SHADER_TYPES_MATERIAL_FLAG_SHEEN_ROUGHNESS_TEXTURE}})
						if (auto id = viewOf(*texture, *ref))
						{
							*view = *id;
							material.flags |= flag;
						}
				}
				if (layers.transmission)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION;
					material.transmission[0] = desc.transmission;
					material.transmission[3] = desc.dispersion;
					if (auto id = viewOf(textures[materialIt].transmission, desc.transmissionTexture))
					{
						material.transmissionView = *id;
						material.flags |= SHADER_TYPES_MATERIAL_FLAG_TRANSMISSION_TEXTURE;
					}
				}
				// the volume: what transmission refracts through, and what diffuse transmission and scattering light through
				if (layers.transmission || layers.diffuseTransmission || layers.volumeScatter)
				{
					material.transmission[1] = desc.thickness;
					material.transmission[2] = desc.attenuationDistance;
					std::copy_n(glm::value_ptr(desc.attenuationColor), 3, material.attenuationColor);
					if (auto id = viewOf(textures[materialIt].thickness, desc.thicknessTexture))
					{
						material.thicknessView = *id;
						material.flags |= SHADER_TYPES_MATERIAL_FLAG_THICKNESS_TEXTURE;
					}
				}
				if (layers.anisotropy)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY;
					material.anisotropy[0] = desc.anisotropy;
					material.anisotropy[1] = core::Cos(desc.anisotropyRotation);
					material.anisotropy[2] = core::Sin(desc.anisotropyRotation);
					if (auto id = viewOf(textures[materialIt].anisotropy, desc.anisotropyTexture))
					{
						material.anisotropyView = *id;
						material.flags |= SHADER_TYPES_MATERIAL_FLAG_ANISOTROPY_TEXTURE;
					}
				}
				if (layers.iridescence)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE;
					material.iridescence[0] = desc.iridescence;
					material.iridescence[1] = desc.iridescenceIor;
					material.iridescence[2] = desc.iridescenceThicknessMin;
					material.iridescence[3] = desc.iridescenceThicknessMax;
					for (auto [texture, ref, view, flag] : std::array{
							 std::tuple{&textures[materialIt].iridescence, &desc.iridescenceTexture, &material.iridescenceView, SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE_TEXTURE},
							 std::tuple{&textures[materialIt].iridescenceThickness, &desc.iridescenceThicknessTexture, &material.iridescenceThicknessView, SHADER_TYPES_MATERIAL_FLAG_IRIDESCENCE_THICKNESS_TEXTURE}})
						if (auto id = viewOf(*texture, *ref))
						{
							*view = *id;
							material.flags |= flag;
						}
				}
				if (layers.diffuseTransmission)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION;
					std::copy_n(glm::value_ptr(desc.diffuseTransmissionColor), 3, material.diffuseTransmission);
					material.diffuseTransmission[3] = desc.diffuseTransmission;
					for (auto [texture, ref, view, flag] : std::array{
							 std::tuple{&textures[materialIt].diffuseTransmission, &desc.diffuseTransmissionTexture, &material.diffuseTransmissionView, SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION_TEXTURE},
							 std::tuple{&textures[materialIt].diffuseTransmissionColor, &desc.diffuseTransmissionColorTexture, &material.diffuseTransmissionColorView, SHADER_TYPES_MATERIAL_FLAG_DIFFUSE_TRANSMISSION_COLOR_TEXTURE}})
						if (auto id = viewOf(*texture, *ref))
						{
							*view = *id;
							material.flags |= flag;
						}
				}
				if (layers.volumeScatter)
				{
					// the scatter pass writes its material + 1 to a half float (see SHADER_TYPES_SCATTER_TEXTURE), exact to 2048
					ENSUREF(
						materialIt + 2 <= 2048,
						"scattering material {} is past the 2047 the scatter texture tells apart",
						materialIt + 1);
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER;
					std::copy_n(glm::value_ptr(desc.multiscatterColor), 3, material.multiscatterColor);
					if (auto id = viewOf(textures[materialIt].multiscatterColor, desc.multiscatterColorTexture))
					{
						material.multiscatterColorView = *id;
						material.flags |= SHADER_TYPES_MATERIAL_FLAG_VOLUME_SCATTER_TEXTURE;
					}
				}
				if (layers.retroreflection)
				{
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION;
					material.retroreflection = desc.retroreflection;
					if (auto id = viewOf(textures[materialIt].retroreflection, desc.retroreflectionTexture))
					{
						material.retroreflectionView = *id;
						material.flags |= SHADER_TYPES_MATERIAL_FLAG_RETROREFLECTION_TEXTURE;
					}
				}
				if (desc.unlit)
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_UNLIT;
				if (auto view = viewOf(textures[materialIt].metallicRoughness, desc.metallicRoughnessTexture))
				{
					material.metallicRoughnessView = *view;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_METALLIC_ROUGHNESS_TEXTURE;
				}

				if (auto view = viewOf(textures[materialIt].diffuse, desc.diffuseTexture))
				{
					material.baseColorView = *view;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_TEXTURE;
				}
				if (auto view = viewOf(textures[materialIt].alpha, desc.alphaTexture))
				{
					material.alphaView = *view;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_ALPHA_TEXTURE;
				}
				// the normal map, or a bump texture turned into one (see LoadAndInstallModels)
				if (auto view = viewOf(textures[materialIt].normal, desc.normalTexture.empty() ? desc.bumpTexture : desc.normalTexture))
				{
					material.normalView = *view;
					material.normalScale = desc.normalScale;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_NORMAL_TEXTURE;
				}
				if (auto view = viewOf(textures[materialIt].emissive, desc.emissiveTexture))
				{
					material.emissiveView = *view;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_EMISSIVE_TEXTURE;
				}
				if (auto view = viewOf(textures[materialIt].occlusion, desc.occlusionTexture))
				{
					material.occlusionView = *view;
					material.emissive[3] = desc.occlusionStrength;
					material.flags |= SHADER_TYPES_MATERIAL_FLAG_OCCLUSION_TEXTURE;
				}
			}

			// the model's samplers in their slots, and the previous model's other slots back to the default sampler
			auto samplers = std::make_shared<SamplerVector>(
				SamplerVectorCreateDesc{device.CreateDeviceObjectCreateDesc("Model Samplers"), std::vector(samplerDescs)});
			const auto& defaultSampler = (*mySamplers)[0];
			for (size_t slotIt = 0; slotIt < kModelSamplerSlots.size(); slotIt++)
				if (slotIt < samplerDescs.size() || slotIt < myModelSamplerCount)
					pipeline.SetDescriptorData(
						mainLayout, "gSamplers",
						ImageBinding{.sampler = slotIt < samplerDescs.size() ? (*samplers)[slotIt] : defaultSampler},
						SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS,
						kModelSamplerSlots[slotIt]);
			RetireAfterGraphicsWork(graphics, std::exchange(myModelSamplers, std::move(samplers)));
			myModelSamplerCount = samplerDescs.size();

			UpdateTextureViews(rhi, graphics, 1, views);
			myAnimatedTextureViews = std::move(animatedViews);

			for (size_t slotIt = modelTextures.size(); slotIt < myModelTextures.size(); slotIt++)
				pipeline.SetDescriptorData(
					mainLayout, "gTextures",
					ImageBinding{.sampler = {}, .imageView = blackView, .layout = ImageLayout::kShaderReadOnly},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
					kModelTextureFirstSlot + slotIt);

			// the previous model's textures retired together, once the gpu is done with them
			if (!myModelTextures.empty())
				RetireAfterGraphicsWork(
					graphics, std::make_shared<decltype(myModelTextures)>(std::exchange(myModelTextures, std::move(modelTextures))));
			else
				myModelTextures = std::move(modelTextures);

			// (and the sea's and the seabed's after them)
			GrowMaterials(rhi, graphics, 3 + materials.size());
			UpdateMaterials(rhi, graphics, 1, materials);
			mySeaMaterialSlot = static_cast<uint32_t>(1 + materials.size());
			auto oceanMaterials = OceanMaterialData();
			UpdateMaterials(rhi, graphics, mySeaMaterialSlot, oceanMaterials);
			myModelMaterialData = materials;
			myAnimatedLights.clear();
			myLightSizes.Write().Get().clear();
			UpdateLights(model->GetDesc().lights);
			// and the values animations set, at rest
			ApplyPointerValues(rhi, graphics, *model);

			pipeline.SetDescriptorData(
				mainLayout, "gVertexBuffer",
				BufferBinding{.buffer = model->GetVertexBuffer(), .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			pipeline.SetDescriptorData(
				mainLayout, "gIndexBuffer", BufferBinding{.buffer = model->GetIndexBuffer(), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			const auto& defaultBvh = *myDefaultBvh;
			pipeline.SetDescriptorData(
				mainLayout, "gBvhNodes",
				BufferBinding{.buffer = model->GetBvhNodeBuffer() != nullptr ? *model->GetBvhNodeBuffer() : defaultBvh, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			pipeline.SetDescriptorData(
				mainLayout, "gBvhTriangles",
				BufferBinding{.buffer = model->GetBvhTriangleBuffer() != nullptr ? *model->GetBvhTriangleBuffer() : defaultBvh, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			pipeline.SetDescriptorData(
				mainLayout, "gEmitters",
				BufferBinding{.buffer = model->GetEmitterBuffer() != nullptr ? *model->GetEmitterBuffer() : defaultBvh, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			pipeline.SetDescriptorData(
				mainLayout, "gEmitterTree",
				BufferBinding{.buffer = model->GetEmitterTreeBuffer() != nullptr ? *model->GetEmitterTreeBuffer() : defaultBvh, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			pipeline.SetDescriptorData(
				mainLayout, "gSkinVertices",
				BufferBinding{
					.buffer = model->GetSkinBuffer() != nullptr ? *model->GetSkinBuffer() : *myDefaultSkinVertices,
					.offset = 0,},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			pipeline.SetDescriptorData(
				mainLayout, "gMorphDeltas",
				BufferBinding{
					.buffer = model->GetMorphDeltaBuffer() != nullptr ? *model->GetMorphDeltaBuffer()
																	  : *myDefaultMorphDeltas,
					.offset = 0,},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
			for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
			{
				pipeline.SetDescriptorData(
					mainLayout, "gModelInstances",
					BufferBinding{.buffer = model->GetInstanceBuffer(frameIt), .offset = 0},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
					frameIt);
				pipeline.SetDescriptorData(
					mainLayout, "gJointMatrices",
					BufferBinding{
						.buffer = model->GetJointBuffer(frameIt) != nullptr ? *model->GetJointBuffer(frameIt)
																			: *myDefaultJoints,
						.offset = 0,},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
					frameIt);
				pipeline.SetDescriptorData(
					mainLayout, "gMorphWeights",
					BufferBinding{
						.buffer = model->GetMorphWeightBuffer(frameIt) != nullptr ? *model->GetMorphWeightBuffer(frameIt)
																				  : *myDefaultMorphWeights,
						.offset = 0,},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
					frameIt);
				for (auto [binding, buffer] : {
						 std::pair{"gBvhMovingNodes", model->GetMovingBvhNodeBuffer(frameIt)},
						 std::pair{"gBvhMovingTriangles", model->GetMovingBvhTriangleBuffer(frameIt)}})
					pipeline.SetDescriptorData(
						mainLayout, binding,
						BufferBinding{.buffer = buffer != nullptr ? *buffer : *myDefaultBvh, .offset = 0},
						SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
						frameIt);
			}
			// what the device's ray queries trace of it, built in a submission before the frames that trace it (the default's
			// of nothing where it has none)
			if (auto* structures = model->GetAccelerationStructures())
			{
				std::shared_ptr<Buffer> scratch;
				RecordOnGraphics(graphics, [&scratch, structures](CommandBufferHandle cmd) { scratch = structures->RecordBuild(cmd); });
				RetireAfterGraphicsWork(graphics, std::move(scratch));
				BindAccelerationStructures(*structures);
			}
			else if (myDefaultAccelerationStructures && myHardwareRayQueries.load(std::memory_order_relaxed))
				BindAccelerationStructures(*myDefaultAccelerationStructures);

			{
				auto scenes = myScenes.Write();
				scenes.Get() = SceneState{
					// (none for the ground plane alone, see Model::LoadGroundPlane: no model is open)
					.filePath = filePaths.empty() ? std::string() : model->GetDesc().name,
					.filePaths = std::move(filePaths),
					.arrangement = arrangement,
					.names = model->GetDesc().scenes,
					.current = model->GetDesc().scene,
					.variants = model->GetDesc().variants,
					.variant = model->GetDesc().variant,
					.ground = model->GetGround(),
					.layout = std::vector(model->GetLayout().begin(), model->GetLayout().end()),
					.bounds = model->GetFramedBounds()};
			}

			// its first animation plays, from the start (SPEEDO_ANIMATION=<index>: that one, or none: the rest pose;
			// SPEEDO_ANIMATION_TIME: paused at that time, e.g. for tests and for a pose reported, see Copy Scene). the
			// installed model loaded again (again) plays on as it did
			if (!again)
			{
				auto animation = myAnimation.Write();
				auto& state = animation.Get();
				state.names.clear();
				state.durations.clear();
				for (const auto& clip : model->GetDesc().animation.animations)
				{
					state.names.push_back(clip.name);
					state.durations.push_back(clip.duration);
				}
				state.selected = state.names.empty() ? std::nullopt : std::optional<size_t>(0);
				if (const char* index = std::getenv("SPEEDO_ANIMATION"); index != nullptr && *index != '\0' && !state.names.empty())
				{
					if (std::string_view(index) == "none")
						state.selected.reset();
					else if (auto selected = std::strtoull(index, nullptr, 10); selected < state.names.size())
						state.selected = selected;
					else
						std::println(stderr, "SPEEDO_ANIMATION={}: the model has {} animations", index, state.names.size());
				}
				state.playing = true;
				state.time = 0.0;
				state.last = std::chrono::steady_clock::now();
				state.previous.reset();
				state.fade = AnimationState::kCrossfade;
				if (const char* time = std::getenv("SPEEDO_ANIMATION_TIME"); time != nullptr && *time != '\0')
				{
					state.playing = false;
					state.time = std::strtod(time, nullptr);
				}
			}

			RetireAfterGraphicsWork(graphics, std::exchange(myModel, model));

			// on a ground plane (or the ocean), framed from above (kGroundFramePitch), and seen without a far plane: the
			// ground reaches the horizon
			// and a file's variants laid out, whole (a row of copies fills its bounding sphere: the nearest was cut off)
			myViews.SetScene(
				model->GetDesc().bounds,
				model->GetFramedBounds(),
				model->GetDesc().cameras,
				model->GetGround() != ModelGround::kNone ? kGroundFramePitch : 0.0F,
				model->GetGround() != ModelGround::kNone,
				!model->GetLayout().empty(),
				again);
		};
		TransitionThenBind(
			rhi, graphics, uploads,
			[this, hardware, name = model->GetDesc().name, bind = std::move(bind)](QueueRecorder& graphics) mutable
			{ BindAfterRayQuerySwitch(graphics, hardware, std::move(name), std::move(bind)); });
	}


	// makes an uploaded image the texture sampled by material 0, retiring the previous one. call on the draw thread.
	void InstallImage(
		RHI& rhi,
		QueueRecorder& graphics,
		const std::shared_ptr<Image>& image,
		const std::shared_ptr<ImageView>& imageView,
		const Upload& upload,
		std::shared_ptr<PendingInstall> pending)
	{
		ZoneScopedN("WindowedApplication::InstallImage");

		rhi::CrashEvent(std::format("image installed: {}", image->GetName()));

		TransitionThenBind(rhi, graphics, Uploads{.images = {{image, upload}}}, [this, &rhi, image, imageView, pending = std::move(pending)](QueueRecorder& graphics)
		{
			auto& device = rhi.GetPrimaryDevice();
			auto& pipeline = myPipeline;

			const auto mainLayout = pipeline.GetLayoutHandle("Main");
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = *imageView, .layout = image->GetDesc().layout},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				kMaterialTextureId);

			// the default material is untextured until an image is loaded. it samples it through view 0.
			auto view = MakeTextureView(kMaterialTextureId, kDefaultSamplerId, TextureRef{});
			UpdateTextureViews(rhi, graphics, 0, std::span(&view, 1));
			MaterialData material = DefaultMaterialData();
			material.flags = SHADER_TYPES_MATERIAL_FLAG_TEXTURE;
			material.alphaCutoff = 0.5F;
			material.baseColorView = 0;
			myDefaultMaterial = material;
			UpdateMaterials(rhi, graphics, 0, std::span(&material, 1));

			RetireAfterGraphicsWork(graphics, std::exchange(myLoadedImage, image));
			RetireAfterGraphicsWork(graphics, std::exchange(myLoadedImageView, imageView));
		});
	}


	// loads a model (or several, side by side as one, see Model::Load) and its materials' textures, and has the draw thread
	// install them, unless the load was cancelled. call from a load (see gLoads).
	// scene: a gltf file's scene to load (one file only), else its default one. ground: what it stands on
	std::optional<std::string> LoadAndInstallModels(
		RHI& rhi,
		const std::vector<std::string>& filePaths,
		std::atomic_uint8_t& progress,
		const mesh::ImportOptions& options = {},
		ModelArrangement arrangement = ModelArrangement::kSideBySide,
		ModelGround ground = ModelGround::kNone,
		core::CancelledFn cancelled = core::NeverCancelled,
		std::span<const mesh::ImportOptions> fileOptions = {}, // several files' each (see Model::Load of several)
		bool again = false) // the installed model as it was last loaded: the views and its animation stay as they are
	{
		// its structures the shaders' variant's being switched to, or in use (see Settings::hardwareRayQueries): which the
		// install switches the shaders to, where they differ (see InstallModel). none without the BVHs: either variant's
		std::optional<bool> hardware;
		auto bvh = ModelBvh::kNone;
		if (mySettings.modelBvhs.load(std::memory_order_relaxed))
		{
			hardware = InternalWantsHardwareRayQueries();
			bvh = *hardware ? ModelBvh::kRayQueries : ModelBvh::kBuild;
		}
		{
			std::scoped_lock lock(myLastModelLoadMutex);
			myLastModelLoad = LastModelLoad{
				.filePaths = filePaths,
				.options = options,
				.arrangement = arrangement,
				.ground = ground,
				.fileOptions = std::vector<mesh::ImportOptions>(fileOptions.begin(), fileOptions.end())};
		}
		// (no files: the ground plane alone, see SetGround)
		auto model = filePaths.empty() ? (ground == ModelGround::kPlane ? Model::LoadGroundPlane(bvh) : nullptr)
					 : (options.scene || options.variant) && filePaths.size() == 1
						 ? Model::Load(filePaths.front(), progress, options, bvh, ground, cancelled)
						 : Model::Load(
							   std::vector<std::string_view>(filePaths.begin(), filePaths.end()), progress, arrangement, bvh, ground, cancelled, fileOptions);
		if (!model) // cancelled or failed
			return std::nullopt;

		const auto& filePath = model->GetDesc().name; // or the models' directory, for several

		const auto& materials = model->GetDesc().materials;

		// then the textures, each file and usage once. the progress starts over for them.
		struct TextureLoad
		{
			std::string path;
			std::optional<uint32_t> embeddedImage; // see TextureRef::embeddedImage
			gfx::image::Options options;
			Texture* result;
		};
		std::vector<MaterialTextures> textures(materials.size());
		std::vector<TextureLoad> loads;
		for (size_t materialIt = 0; materialIt < materials.size(); materialIt++)
		{
			const auto& material = materials[materialIt];
			auto& texture = textures[materialIt];
			auto layers = LayersOf(model->GetDesc(), materialIt);
			if (!material.diffuseTexture.empty())
				loads.push_back(
					{material.diffuseTexture.path, material.diffuseTexture.embeddedImage, {.usage = gfx::image::Usage::kColor}, &texture.diffuse});
			if (!material.alphaTexture.empty())
				loads.push_back(
					{material.alphaTexture.path, material.alphaTexture.embeddedImage, {.usage = gfx::image::Usage::kMask}, &texture.alpha});
			if (!material.normalTexture.empty())
				loads.push_back(
					{material.normalTexture.path, material.normalTexture.embeddedImage, {.usage = gfx::image::Usage::kNormal}, &texture.normal});
			else if (!material.bumpTexture.empty())
				loads.push_back(
					{material.bumpTexture.path, material.bumpTexture.embeddedImage, {.usage = gfx::image::Usage::kBump, .bumpScale = material.bumpScale}, &texture.normal});
			// the texture scales emissive, so it is only worth loading if that isn't black (obj map_Ke usually comes with Ke 0)
			if (!material.emissiveTexture.empty() && glm::any(glm::greaterThan(material.emissive, glm::vec3(0.0F))))
				loads.push_back(
					{material.emissiveTexture.path, material.emissiveTexture.embeddedImage, {.usage = gfx::image::Usage::kColor}, &texture.emissive});
			if (!material.occlusionTexture.empty())
				loads.push_back(
					{material.occlusionTexture.path, material.occlusionTexture.embeddedImage, {.usage = gfx::image::Usage::kOcclusion}, &texture.occlusion});
			if (!material.metallicRoughnessTexture.empty())
				loads.push_back(
					{material.metallicRoughnessTexture.path, material.metallicRoughnessTexture.embeddedImage, {.usage = gfx::image::Usage::kMetallicRoughness}, &texture.metallicRoughness});
			if (!material.specularTexture.empty())
				loads.push_back(
					{material.specularTexture.path, material.specularTexture.embeddedImage, {.usage = gfx::image::Usage::kAlpha}, &texture.specular});
			if (!material.specularColorTexture.empty())
				loads.push_back(
					{material.specularColorTexture.path, material.specularColorTexture.embeddedImage, {.usage = gfx::image::Usage::kColor}, &texture.specularColor});
			// the clearcoat's strength is the texture's red, its roughness the green (as kOcclusion and kMetallicRoughness
			// keep them), the sheen roughness the alpha
			if (layers.clearcoat)
				for (auto [ref, usage, result] : std::array{
						 std::tuple{&material.clearcoatTexture, gfx::image::Usage::kOcclusion, &texture.clearcoat},
						 std::tuple{&material.clearcoatRoughnessTexture, gfx::image::Usage::kMetallicRoughness, &texture.clearcoatRoughness},
						 std::tuple{&material.clearcoatNormalTexture, gfx::image::Usage::kNormal, &texture.clearcoatNormal}})
					if (!ref->empty())
						loads.push_back({ref->path, ref->embeddedImage, {.usage = usage}, result});
			// the anisotropy's direction and strength are a linear rgb texture; the iridescence's factor is the red, its
			// thickness the green
			if (layers.anisotropy && !material.anisotropyTexture.empty())
				loads.push_back(
					{material.anisotropyTexture.path, material.anisotropyTexture.embeddedImage, {.usage = gfx::image::Usage::kLinear}, &texture.anisotropy});
			if (layers.iridescence)
				for (auto [ref, usage, result] : std::array{
						 std::tuple{&material.iridescenceTexture, gfx::image::Usage::kOcclusion, &texture.iridescence},
						 std::tuple{&material.iridescenceThicknessTexture, gfx::image::Usage::kMetallicRoughness, &texture.iridescenceThickness}})
					if (!ref->empty())
						loads.push_back({ref->path, ref->embeddedImage, {.usage = usage}, result});
			// the diffuse transmission's factor is the texture's alpha, its color srgb
			if (layers.diffuseTransmission)
				for (auto [ref, usage, result] : std::array{
						 std::tuple{&material.diffuseTransmissionTexture, gfx::image::Usage::kAlpha, &texture.diffuseTransmission},
						 std::tuple{&material.diffuseTransmissionColorTexture, gfx::image::Usage::kColor, &texture.diffuseTransmissionColor}})
					if (!ref->empty())
						loads.push_back({ref->path, ref->embeddedImage, {.usage = usage}, result});
			// the multiple scattering albedo is an srgb color
			if (layers.volumeScatter && !material.multiscatterColorTexture.empty())
				loads.push_back({material.multiscatterColorTexture.path, material.multiscatterColorTexture.embeddedImage, {.usage = gfx::image::Usage::kColor}, &texture.multiscatterColor});
			// the retroreflection's weight is the texture's red
			if (layers.retroreflection && !material.retroreflectionTexture.empty())
				loads.push_back({material.retroreflectionTexture.path, material.retroreflectionTexture.embeddedImage, {.usage = gfx::image::Usage::kOcclusion}, &texture.retroreflection});
			// the transmission's factor is the texture's red, the thickness the green
			if (layers.transmission && !material.transmissionTexture.empty())
				loads.push_back({material.transmissionTexture.path, material.transmissionTexture.embeddedImage, {.usage = gfx::image::Usage::kOcclusion}, &texture.transmission});
			if ((layers.transmission || layers.diffuseTransmission || layers.volumeScatter) && !material.thicknessTexture.empty())
				loads.push_back({material.thicknessTexture.path, material.thicknessTexture.embeddedImage, {.usage = gfx::image::Usage::kMetallicRoughness}, &texture.thickness});
			if (layers.sheen)
				for (auto [ref, usage, result] : std::array{
						 std::tuple{&material.sheenColorTexture, gfx::image::Usage::kColor, &texture.sheenColor},
						 std::tuple{&material.sheenRoughnessTexture, gfx::image::Usage::kAlpha, &texture.sheenRoughness}})
					if (!ref->empty())
						loads.push_back({ref->path, ref->embeddedImage, {.usage = usage}, result});
		}

		// each distinct texture once (its cache entry is keyed the same way, so no two loads write the same files), on the
		// executor's threads (see TaskExecutor::ForEach)
		core::UnorderedMap<std::string, size_t> distinctIndex;
		std::vector<const TextureLoad*> distinct;
		std::vector<size_t> loadDistinct(loads.size());
		for (size_t loadIt = 0; loadIt < loads.size(); loadIt++)
		{
			const auto& load = loads[loadIt];
			auto key = std::format(
				"{}|{}|{}|{}", load.path, load.embeddedImage.value_or(~0U), std::to_underlying(load.options.usage), load.options.bumpScale);
			auto [it, inserted] = distinctIndex.try_emplace(std::move(key), distinct.size());
			if (inserted)
				distinct.push_back(&load);
			loadDistinct[loadIt] = it->second;
		}

		std::vector<Texture> loaded(distinct.size());
		progress = 0;
		std::atomic_size_t done = 0;
		core::Application::Get()->GetExecutor().ForEach(
			distinct.size(),
			[&distinct, &loaded, &progress, &done, cancelled](size_t textureIt)
			{
				if (core::Application::Get()->IsExitRequested() || cancelled())
					return;

				const auto& load = *distinct[textureIt];
				std::atomic_uint8_t textureProgress = 0;
				loaded[textureIt] = LoadTexture(load.path, textureProgress, load.options, load.embeddedImage, cancelled);
				progress = static_cast<uint8_t>(255 * ++done / distinct.size());
			});
		if (core::Application::Get()->IsExitRequested() || cancelled())
			return std::nullopt;

		for (size_t loadIt = 0; loadIt < loads.size(); loadIt++)
			*loads[loadIt].result = loaded[loadDistinct[loadIt]];

		ENSUREF(
			loaded.size() <= kModelTextureMaxCount,
			"{}: {} textures, more than a model may have ({}, SHADER_TYPES_GLOBAL_TEXTURE_COUNT)",
			filePath,
			loaded.size(),
			kModelTextureMaxCount);

		// installed once the scene is (the import ran meanwhile: during a first launch's compile, see WaitUntilReady), and
		// with structures of the other variant once its shaders have compiled (InternalFollowRayQueries), which the
		// install switches to; dropped if the settings chose the variant in use again meanwhile
		if (!WaitUntilReady(cancelled))
			return std::nullopt;
		if (hardware && !WaitForRayQueries(*hardware, cancelled))
		{
			if (!cancelled() && !core::Application::Get()->IsExitRequested())
				std::println("{}: not installed, loaded for the ray queries' other variant than is now chosen", filePath);
			return std::nullopt;
		}
		rhi.drawCalls.enqueue(
			[this, &rhi, model, textures = std::move(textures), filePaths, arrangement, hardware, again,
			 pending = std::make_shared<PendingInstall>(myPendingInstallCount)](QueueRecorder& graphics) mutable
			{ InstallModel(rhi, graphics, model, std::move(textures), std::move(filePaths), arrangement, hardware, again, std::move(pending)); });
		return filePath;
	}

	// loads an image and has the draw thread install it, unless the load was cancelled. call from a load (see gLoads).
	void LoadAndInstallImage(RHI& rhi, std::string_view filePath, std::atomic_uint8_t& progress)
	{
		auto [image, imageView, upload, normalYUp] = LoadTexture(filePath, progress);
		if (!image) // cancelled or failed
			return;

		if (!WaitUntilReady(core::NeverCancelled))
			return;
		rhi.drawCalls.enqueue(
			[this, &rhi, image, imageView, upload, pending = std::make_shared<PendingInstall>(myPendingInstallCount)](
				QueueRecorder& graphics) mutable { InstallImage(rhi, graphics, image, imageView, upload, std::move(pending)); });
	}


	// makes an uploaded environment the one the scene is lit by, retiring the previous one. call on the draw thread.
	void InstallEnvironment(
		RHI& rhi,
		QueueRecorder& graphics,
		const std::shared_ptr<const EnvironmentTexture>& environment,
		std::string name,
		std::string path,
		std::shared_ptr<PendingInstall> pending = {})
	{
		ZoneScopedN("WindowedApplication::InstallEnvironment");

		rhi::CrashEvent(std::format("environment installed: {}", name));

		// a file's panoramas are uploaded (the sky has none)
		Uploads uploads;
		for (const auto* texture : {&environment->original, &environment->lighting})
			if (*texture)
				uploads.images.emplace_back(texture->image, texture->upload);
		TransitionThenBind(
			rhi,
			graphics,
			uploads,
			[this, &rhi, environment, name = std::move(name), path = std::move(path), pending = std::move(pending)](QueueRecorder& graphics) mutable
			{
				auto& device = rhi.GetPrimaryDevice();
				auto& pipeline = myPipeline;
				const auto& [image, view, upload, normalYUp] = environment->texture;
				const auto& [sheenImage, sheenView, sheenUpload, sheenNormalYUp] = environment->sheenTexture;
				auto& environmentBuffer = *myEnvironment;

				EnvironmentData data{
					.textureId = SHADER_TYPES_ENVIRONMENT_TEXTURE,
					.samplerId = kDefaultSamplerId,
					.levelCount = static_cast<float>(environment->levelCount),
					.sheenLevelCount = static_cast<float>(environment->sheenLevelCount)};
				// the sky for the sun and the moon where the time puts them now, through its air (UpdateSky draws it again as they
				// change)
				auto sky = SkyNow();
				auto aerosols = sky.aerosols;
				if (environment->sky)
					FillSkyData(data, sky);
				// the irradiance is the filter's to write, after the rest
				myEnvironmentVersion.fetch_add(1, std::memory_order_relaxed);
				UpdateBufferOnGraphics(graphics, environmentBuffer, 0, std::as_bytes(std::span(&data, 1)));

				// prefiltered on the gpu, before the frames that sample it (the same queue); what the filter reads (the source,
				// a file's panoramas) kept until the gpu is done, and the sky's for as long as it is installed
				RecordEnvironment(graphics, *environment, environmentBuffer, aerosols);
				RetireAfterGraphicsWork(graphics, std::make_shared<std::shared_ptr<const EnvironmentTexture>>(environment));
				mySky = environment->sky ? environment : nullptr;
				RememberSkyDrawn(sky);
				mySkyInstalled.store(environment->sky, std::memory_order_relaxed);

				const auto mainLayout = pipeline.GetLayoutHandle("Main");
				pipeline.SetDescriptorData(
					mainLayout, "gTextures",
					ImageBinding{.sampler = {}, .imageView = *view, .layout = image->GetDesc().layout},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
					SHADER_TYPES_ENVIRONMENT_TEXTURE);
				pipeline.SetDescriptorData(
					mainLayout, "gTextures",
					ImageBinding{.sampler = {}, .imageView = *sheenView, .layout = sheenImage->GetDesc().layout},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
					SHADER_TYPES_ENVIRONMENT_SHEEN_TEXTURE);

				RetireAfterGraphicsWork(graphics, std::exchange(myEnvironmentImage, image));
				RetireAfterGraphicsWork(graphics, std::exchange(myEnvironmentView, view));
				RetireAfterGraphicsWork(graphics, std::exchange(myEnvironmentSheenImage, sheenImage));
				RetireAfterGraphicsWork(graphics, std::exchange(myEnvironmentSheenView, sheenView));
				myEnvironmentLights = environment->sky ? SkyLights(sky) : environment->dominantLights;
				myEnvironmentName.Write().Get() = std::move(name);
				myEnvironmentPath.Write().Get() = std::move(path);
			});
	}


	// loads an environment panorama (or without one, the sky) and has the draw thread install it, unless the
	// load was cancelled. call from a load (see gLoads).
	void LoadAndInstallEnvironment(
		RHI& rhi, std::optional<std::string> filePath, std::atomic_uint8_t& progress, core::CancelledFn cancelled = core::NeverCancelled)
	{
		auto environment = std::make_shared<const EnvironmentTexture>(
			gfx::LoadEnvironment(filePath ? std::optional<std::string_view>(*filePath) : std::nullopt, progress, cancelled));
		if (!*environment || cancelled()) // cancelled or failed
			return;

		if (!WaitUntilReady(cancelled))
			return;
		auto name = filePath ? std::filesystem::path(*filePath).filename().string() : std::string("Physical sky");
		if (auto color = filePath ? environment::ParseUniform(*filePath) : std::nullopt)
			name = *color == glm::vec3(0.0F) ? std::string("None") : std::format("Uniform {}, {}, {}", color->x, color->y, color->z);
		rhi.drawCalls.enqueue(
			[this, &rhi, environment = std::move(environment), name = std::move(name), path = filePath.value_or(std::string()),
			 pending = std::make_shared<PendingInstall>(myPendingInstallCount)](QueueRecorder& graphics) mutable
			{ InstallEnvironment(rhi, graphics, environment, name, path, std::move(pending)); });
	}

	// the size frames are rendered at (see Settings::upscaling): RenderScale of the output's each way, rounded
	[[nodiscard]] rhi::Extent2d RenderExtent() const
	{
		auto extent = Output().GetExtent();
		float scale = RenderScale(myUpscaling);
		return {
			.width = std::max(static_cast<uint32_t>(std::lround(static_cast<float>(extent.width) * scale)), 1U),
			.height = std::max(static_cast<uint32_t>(std::lround(static_cast<float>(extent.height) * scale)), 1U)};
	}
	// and over the output's, each way (the views' viewports' scale)
	[[nodiscard]] glm::vec2 RenderViewportScale() const
	{
		auto extent = Output().GetExtent();
		auto render = RenderExtent();
		return {
			static_cast<float>(render.width) / static_cast<float>(std::max(extent.width, 1U)),
			static_cast<float>(render.height) / static_cast<float>(std::max(extent.height, 1U))};
	}
	// where the frame's views draw in the output (the views', or a capture's view over all of it): the uploaded cameras'
	[[nodiscard]] static std::vector<ViewportCreateDesc> FrameViewports(std::span<const Camera> cameras)
	{
		std::vector<ViewportCreateDesc> viewports;
		viewports.reserve(cameras.size());
		for (const auto& camera : cameras)
			viewports.push_back(camera.GetDesc().viewport);
		return viewports;
	}
	[[nodiscard]] static std::vector<ViewportCreateDesc> ScaledViewports(std::vector<ViewportCreateDesc> viewports, glm::vec2 scale)
	{
		for (auto& viewport : viewports)
			viewport = ScaleViewport(viewport, scale);
		return viewports;
	}

	// (re)creates what is sized after the output (see RenderOutput), which its owner has (re)created. call with the gpu
	// idle
	void CreateOutputDependentObjects(RHI& rhi)
	{
		ZoneScopedN("CreateOutputDependentObjects");
		
		auto& device = rhi.GetPrimaryDevice();
		auto& pipeline = myPipeline;
		auto imageCount = Output().GetImageCount();
		ENSUREF(imageCount <= SHADER_TYPES_OUTPUT_IMAGE_COUNT, "{} output images, past SHADER_TYPES_OUTPUT_IMAGE_COUNT ({})", imageCount, SHADER_TYPES_OUTPUT_IMAGE_COUNT);
		auto extent = Output().GetExtent();

		// the render target, the transparency's lists and the transmission texture: the renderer's frame graph's, at the
		// render size (a share of the output's with temporal upscaling)
		myUpscaling = UpscalingInEffect();
		myRenderer->SetEmitterStride(EmitterStrideInEffect());
		myRenderer->SetOceanLightSideCount(OceanLightSideCountInEffect());
		myRenderer->SetOceanLightQuality(OceanLightQualityInEffect());
		myRenderer->Resize(device, pipeline, RenderExtent(), extent);
		myTransientMemory = myRenderer->GetGraph().GetTransientMemorySize();
		myUnaliasedTransientMemory = myRenderer->GetGraph().GetUnaliasedTransientMemorySize();

		{
			auto& graphicsQueue = device.GetQueue(kQueueTypeGraphics);

			auto pool = graphicsQueue.AcquirePool();
			auto cmd = pool->Begin();

			Output().Prepare(cmd);

			myRenderer->Prepare(cmd);

			cmd.End();

			graphicsQueue.Submit(QueueDeviceSyncInfo{}, std::move(cmd));
		}

		// Draw only writes the current output image's element of these arrays, but a dirty set is updated as a whole:
		// after a resize the other images' elements would still reference the destroyed views. so write all of them up
		// front, with the layouts Draw uses (so Draw's own writes are skipped as unchanged).
		const auto mainLayout = pipeline.GetLayoutHandle("Main");
		pipeline.SetDescriptorData(
			mainLayout, "gExposureHistogram",
			BufferBinding{.buffer = *myExposureHistogram, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		// every output slot: past the image count (fewer images than before) the first image's, never read, rather than
		// the views of a swapchain since destroyed, which the whole set's next update handed the driver (validation's
		// VUID-VkWriteDescriptorSet-descriptorType-02996 after going from 4 images to 3; NVIDIA's driver crashed reading
		// one, or lost the device)
		for (unsigned imageIt = 0; imageIt < SHADER_TYPES_OUTPUT_IMAGE_COUNT; imageIt++)
			pipeline.SetDescriptorData(
				mainLayout, "gRWTextures",
				ImageBinding{
					.sampler={},
					.imageView=Output().GetImageView(imageIt < imageCount ? imageIt : 0),
					.layout=ImageLayout::kGeneral},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_RW_TEXTURES,
				imageIt);

		// the output's views and the frame graph's transients were destroyed and made again: a new one with a destroyed one's
		// handle (which the driver may reuse) is skipped above as unchanged, and its set would keep the destroyed one's
		// descriptor (see Pipeline::InvalidateDescriptorSets)
		pipeline.InvalidateDescriptorSets();
	}

	Impl(RHI& rhi, Pipeline& pipeline, Views& views, RenderOutput& output)
		: myRHI(rhi)
		, myPipeline(pipeline)
		, myViews(views)
		, myOutput(output)
	{
		auto& device = rhi.GetPrimaryDevice();

		std::vector<core::TaskHandle> timelineCallbacks;

		constexpr uint32_t kBlackTextureWidth = 4;
		constexpr uint32_t kBlackTextureHeight = 4;

		auto blackTexture = std::make_shared<Image>(
			ImageCreateDesc{
				device.CreateDeviceObjectCreateDesc("Black Texture"),
				{.width = kBlackTextureWidth, .height = kBlackTextureHeight},
				Format::kR8G8B8A8Unorm,
				ImageTiling::kLinear,
				ImageUsage::kSampled | ImageUsage::kTransferDestination,
				MemoryProperty::kDeviceLocal,
				ImageAspect::kColor,
				ImageLayout::kUndefined
			});
		auto blackTextureView = std::make_shared<ImageView>(
			ImageViewCreateDesc{
				device.CreateDeviceObjectCreateDesc("Black Texture View"),
				*blackTexture,
				blackTexture->GetDesc().format,
				ImageAspect::kColor});
		myBlackTexture = blackTexture;
		myBlackTextureView = blackTextureView;

		// the specular's environment table, uploaded below (as half floats, which every backend filters): the split sum's terms
		// and the sea's (kEnvironmentBrdf's pairs and kEnvironmentBrdfSea), a texel of four
		myEnvironmentBrdf = std::make_shared<Image>(
			ImageCreateDesc{
				device.CreateDeviceObjectCreateDesc("Environment BRDF"),
				{.width = kEnvironmentBrdfSize, .height = kEnvironmentBrdfSize},
				Format::kR16G16B16A16Sfloat,
				ImageTiling::kOptimal,
				ImageUsage::kSampled | ImageUsage::kTransferDestination,
				MemoryProperty::kDeviceLocal,
				ImageAspect::kColor,
				ImageLayout::kUndefined});
		myEnvironmentBrdfView = std::make_shared<ImageView>(
			ImageViewCreateDesc{
				device.CreateDeviceObjectCreateDesc("Environment BRDF View"),
				*myEnvironmentBrdf,
				myEnvironmentBrdf->GetDesc().format,
				ImageAspect::kColor});
		// the diffuse light under the sea's tables, uploaded below (as floats, loaded: they span ten orders of magnitude)
		myOceanDiffuse = std::make_shared<Image>(
			ImageCreateDesc{
				device.CreateDeviceObjectCreateDesc("Ocean Diffuse"),
				{.width = static_cast<uint32_t>(ocean::kDiffuseDirectionCount), .height = static_cast<uint32_t>(ocean::kDiffuseRowCount)},
				Format::kR32G32B32A32Sfloat,
				ImageTiling::kOptimal,
				ImageUsage::kSampled | ImageUsage::kTransferDestination,
				MemoryProperty::kDeviceLocal,
				ImageAspect::kColor,
				ImageLayout::kUndefined});
		myOceanDiffuseView = std::make_shared<ImageView>(
			ImageViewCreateDesc{
				device.CreateDeviceObjectCreateDesc("Ocean Diffuse View"),
				*myOceanDiffuse,
				myOceanDiffuse->GetDesc().format,
				ImageAspect::kColor});

		constexpr float kDefaultSamplerMaxAnisotropy = 16.0F;
		// the default, and the clamping one (SHADER_TYPES_CLAMP_SAMPLER)
		std::vector<SamplerDesc> samplerDescs{
			SamplerDesc{.maxAnisotropy = kDefaultSamplerMaxAnisotropy},
			SamplerDesc{
				.addressModeU = AddressMode::kClampToEdge, .addressModeV = AddressMode::kClampToEdge, .addressModeW = AddressMode::kClampToEdge}};
		auto samplers = std::make_shared<SamplerVector>(
			SamplerVectorCreateDesc{
				device.CreateDeviceObjectCreateDesc("Samplers"),
				std::move(samplerDescs)});
		mySamplers = samplers;

		// initialize stuff on graphics queue
		static_assert(kDefaultSamplerId < SHADER_TYPES_GLOBAL_SAMPLER_COUNT);
		{
			auto& graphicsQueue = device.GetQueue(kQueueTypeGraphics);

			auto pool = graphicsQueue.AcquirePool();
			auto cmd = pool->Begin();

			blackTexture->Transition(cmd, ImageLayout::kTransferDestination);
			blackTexture->Clear(cmd, {.color = {0.0F, 0.0F, 0.0F, 1.0F}}, ImageLayout::kTransferDestination);
			blackTexture->Transition(cmd, ImageLayout::kShaderReadOnly);

			{
				constexpr size_t kChannelCount = 4;
				auto staging = std::make_shared<Buffer>(Buffer::CreateStaging(
					device.CreateDeviceObjectCreateDesc("Environment BRDF Staging"), kEnvironmentBrdfSea.size() * kChannelCount * sizeof(uint16_t)));
				auto bytes = staging->Map();
				for (size_t texelIt = 0; texelIt < kEnvironmentBrdfSea.size(); texelIt++)
				{
					const std::array<float, kChannelCount> texel{kEnvironmentBrdf[2 * texelIt], kEnvironmentBrdf[(2 * texelIt) + 1], kEnvironmentBrdfSea[texelIt], 0.0F};
					for (size_t channelIt = 0; channelIt < kChannelCount; channelIt++)
					{
						auto half = static_cast<uint16_t>(glm::packHalf1x16(texel[channelIt]));
						std::memcpy(bytes.data() + (((texelIt * kChannelCount) + channelIt) * sizeof(uint16_t)), &half, sizeof(uint16_t));
					}
				}
				staging->Unmap();
				myEnvironmentBrdf->Transition(cmd, ImageLayout::kTransferDestination);
				CommandEncoder(cmd).CopyBufferToImage(*staging, *myEnvironmentBrdf, Rect{.width = kEnvironmentBrdfSize, .height = kEnvironmentBrdfSize});
				myEnvironmentBrdf->Transition(cmd, ImageLayout::kShaderReadOnly);
				// (the staging buffer kept until the submission is done)
				timelineCallbacks.emplace_back(core::CreateTask([staging = std::move(staging)] {}).handle);
			}
			{
				auto texels = ocean::DiffuseImage();
				auto staging = std::make_shared<Buffer>(Buffer::CreateStaging(
					device.CreateDeviceObjectCreateDesc("Ocean Diffuse Staging"), texels.size() * sizeof(texels[0])));
				auto bytes = staging->Map();
				std::memcpy(bytes.data(), texels.data(), texels.size() * sizeof(texels[0]));
				staging->Unmap();
				myOceanDiffuse->Transition(cmd, ImageLayout::kTransferDestination);
				CommandEncoder(cmd).CopyBufferToImage(
					*staging,
					*myOceanDiffuse,
					Rect{.width = static_cast<uint32_t>(ocean::kDiffuseDirectionCount), .height = static_cast<uint32_t>(ocean::kDiffuseRowCount)});
				myOceanDiffuse->Transition(cmd, ImageLayout::kShaderReadOnly);
				timelineCallbacks.emplace_back(core::CreateTask([staging = std::move(staging)] {}).handle);
			}

			// white and untextured, until InstallModel and InstallImage fill them in
			// (and the sea's and the seabed's after the default one, see mySeaMaterialSlot)
			std::vector<MaterialData> materialData(SHADER_TYPES_MATERIAL_COUNT, DefaultMaterialData());
			std::ranges::copy(OceanMaterialData(), materialData.begin() + 1);

			core::TaskCreateInfo<void> materialTransfersDone;
			auto materials = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("Materials"),
					SHADER_TYPES_MATERIAL_COUNT * sizeof(MaterialData),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				materialData.data(),
				cmd,
				materialTransfersDone);
			myMaterials = materials;
			timelineCallbacks.emplace_back(materialTransfersDone.handle);

			// filled in by InstallModel and InstallImage
			std::vector<TextureView> textureViewData(SHADER_TYPES_TEXTURE_VIEW_COUNT);
			core::TaskCreateInfo<void> textureViewTransfersDone;
			auto textureViews = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("TextureViews"),
					SHADER_TYPES_TEXTURE_VIEW_COUNT * sizeof(TextureView),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				textureViewData.data(),
				cmd,
				textureViewTransfersDone);
			myTextureViews = textureViews;
			timelineCallbacks.emplace_back(textureViewTransfersDone.handle);

			// bound until a model is installed, which binds its own instance buffer (see Model::GetInstanceBuffer)
			constexpr uint32_t kMatrix4x4ElementCount = 16;
			std::vector<ModelInstance> modelInstances(1);
			static const auto kIdentityMatrix = glm::mat4x4(1.0);
			std::copy_n(&kIdentityMatrix[0][0], kMatrix4x4ElementCount, &modelInstances[0].modelTransform[0][0]);
			std::copy_n(&kIdentityMatrix[0][0], kMatrix4x4ElementCount, &modelInstances[0].inverseTransposeModelTransform[0][0]);

			core::TaskCreateInfo<void> modelTransfersDone;
			auto modelInstancesBuffer = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("ModelInstances"),
					modelInstances.size() * sizeof(ModelInstance),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible
				},
				modelInstances.data(),
				cmd,
				modelTransfersDone);
			myModelInstances = modelInstancesBuffer;
			timelineCallbacks.emplace_back(modelTransfersDone.handle);

			// written by SyncLights
			std::vector<LightData> lightData(SHADER_TYPES_LIGHT_COUNT);
			core::TaskCreateInfo<void> lightTransfersDone;
			auto lights = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("Lights"),
					lightData.size() * sizeof(LightData),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				lightData.data(),
				cmd,
				lightTransfersDone);
			myLights = lights;
			timelineCallbacks.emplace_back(lightTransfersDone.handle);

			// dark (and sampling the black texture) until an environment is installed (see InstallEnvironment)
			std::array<EnvironmentData, 1> environmentData{
				EnvironmentData{
					.textureId = SHADER_TYPES_ENVIRONMENT_TEXTURE, .samplerId = kDefaultSamplerId, .levelCount = 1.0F, .sheenLevelCount = 1.0F}};
			core::TaskCreateInfo<void> environmentTransfersDone;
			auto environmentBuffer = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("Environment"),
					sizeof(environmentData),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				environmentData.data(),
				cmd,
				environmentTransfersDone);
			myEnvironment = environmentBuffer;
			myEnvironmentVersion.fetch_add(1, std::memory_order_relaxed);
			timelineCallbacks.emplace_back(environmentTransfersDone.handle);

			// counted into by ComputeMain, read by UpdateAutoExposure
			std::vector<uint32_t> histograms(static_cast<size_t>(SHADER_TYPES_FRAME_COUNT) * SHADER_TYPES_FRAME_HISTOGRAM_BINS);
			core::TaskCreateInfo<void> histogramTransfersDone;
			auto histogramBuffer = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("Exposure Histogram"),
					histograms.size() * sizeof(uint32_t),
					BufferUsage::kStorage | BufferUsage::kTransferDestination,
					MemoryProperty::kHostVisible | MemoryProperty::kHostCoherent},
				histograms.data(),
				cmd,
				histogramTransfersDone);
			myExposureHistogram = histogramBuffer;
			timelineCallbacks.emplace_back(histogramTransfersDone.handle);

			std::array<SkinVertex, 1> defaultSkinVertices{};
			core::TaskCreateInfo<void> skinTransfersDone;
			auto skinVertices = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("DefaultSkinVertices"),
					sizeof(defaultSkinVertices),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				defaultSkinVertices.data(),
				cmd,
				skinTransfersDone);
			myDefaultSkinVertices = skinVertices;
			timelineCallbacks.emplace_back(skinTransfersDone.handle);

			std::array<glm::mat4, 1> defaultJoints{mesh::kIdentityTransform};
			core::TaskCreateInfo<void> jointTransfersDone;
			auto joints = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("DefaultJoints"),
					sizeof(defaultJoints),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				defaultJoints.data(),
				cmd,
				jointTransfersDone);
			myDefaultJoints = joints;
			timelineCallbacks.emplace_back(jointTransfersDone.handle);

			std::array<MorphDelta, 1> defaultMorphDeltas{};
			core::TaskCreateInfo<void> morphDeltaTransfersDone;
			auto morphDeltas = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("DefaultMorphDeltas"),
					sizeof(defaultMorphDeltas),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				defaultMorphDeltas.data(),
				cmd,
				morphDeltaTransfersDone);
			myDefaultMorphDeltas = morphDeltas;
			timelineCallbacks.emplace_back(morphDeltaTransfersDone.handle);

			std::array<glm::vec4, SHADER_TYPES_BVH_NODE_FLOAT4_COUNT> defaultBvh{};
			static_assert(sizeof(EmitterTriangle) <= sizeof(defaultBvh) && sizeof(EmitterNode) <= sizeof(defaultBvh)); // bound as gEmitters and gEmitterTree too
			static_assert(sizeof(VertexP3fN3fTa4fT014fC4f) <= sizeof(defaultBvh)); // and as gVertexBuffer and gIndexBuffer
			core::TaskCreateInfo<void> bvhTransfersDone;
			auto bvh = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("DefaultBvh"),
					sizeof(defaultBvh),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				defaultBvh.data(),
				cmd,
				bvhTransfersDone);
			myDefaultBvh = bvh;
			timelineCallbacks.emplace_back(bvhTransfersDone.handle);

			std::array<float, 1> defaultMorphWeights{};
			core::TaskCreateInfo<void> morphWeightTransfersDone;
			auto morphWeights = std::make_shared<Buffer>(
				BufferCreateDesc{
					device.CreateDeviceObjectCreateDesc("DefaultMorphWeights"),
					sizeof(defaultMorphWeights),
					BufferUsage::kStorage,
					MemoryProperty::kHostVisible},
				defaultMorphWeights.data(),
				cmd,
				morphWeightTransfersDone);
			myDefaultMorphWeights = morphWeights;
			timelineCallbacks.emplace_back(morphWeightTransfersDone.handle);

			// the shaders' variant, as the settings choose it (see InternalFollowRayQueries for a change), and the
			// acceleration structures of nothing, bound where a model has none (made where the variant is the ray queries': on
			// macOS, where the device's are enabled but not used by default, no Metal ray tracing is touched)
			myHardwareRayQueries.store(
				HardwareRayQueriesOf(mySettings.hardwareRayQueries.load(std::memory_order_relaxed), device.GetLimits().rayQuery), std::memory_order_relaxed);
			if (myHardwareRayQueries.load(std::memory_order_relaxed))
			{
				myDefaultAccelerationStructures = std::make_unique<AccelerationStructures>(device, "Default", AccelerationStructures::Inputs{});
				ENSURE(myDefaultAccelerationStructures->RecordBuild(cmd) == nullptr); // nothing static: no scratch
			}

			cmd.End();

			graphicsQueue.Submit(QueueDeviceSyncInfo{.callbacks = std::move(timelineCallbacks)}, std::move(cmd));
		}

		// the shaders compile in the background (see InternalStartShaderCompiles), and the rest is made from them once they
		// have (InternalFinishInitialization, on the draw thread): the first frames draw the ui alone (see Record)
		std::println("ray queries: {}", myHardwareRayQueries.load(std::memory_order_relaxed) ? "the hardware's" : "software (the shaders traverse gfx's BVHs)");
		InternalStartShaderCompiles();
	}

	~Impl()
	{
		// the compiles and the pipelines' creation use the scene and its pipeline (see InternalStartShaderCompiles,
		// InternalRequestPipelines): an application's exit has joined them
		// (WindowedApplication::Shutdown), a preview's scene waits for its own
		if (myShaderCompileFuture.Valid())
			myShaderCompileFuture.Wait();
		if (myShaderReloadFuture.Valid())
			myShaderReloadFuture.Wait();
		for (const auto& future : myPipelineFutures)
			future.Wait();
		if (myBodiesStep.Valid())
			myBodiesStep.Wait();
		InternalWriteKeptGraphicsPipelines();
	}

	Impl(const Impl&) = delete;
	Impl& operator=(const Impl&) = delete;

	// the layouts the scene compiles (see SceneShaderLayouts), for this device: with its ray queries where it has them
	[[nodiscard]] static ShaderCompileSet ShaderCompiles(bool hardwareRayQueries)
	{
		auto& variables = core::Application::Get()->GetEnv().variables;
		ShaderCompileSet compiles;
		compiles.includePath = std::get<std::filesystem::path>(variables["ShaderPath"]);
		const auto& profilePath = std::get<std::filesystem::path>(variables["UserProfilePath"]);
		compiles.cachePath = ShaderLoader::CachePathIn(profilePath);
		compiles.intermediatePath = profilePath / ".slang.intermediate";
		auto layouts = SceneShaderLayouts(compiles.includePath, hardwareRayQueries, RayQueryWatchOn());
		ENSURE(layouts.size() == 4);
		compiles.zPrepass = {.file = layouts[0].file, .config = layouts[0].config};
		compiles.main = {.file = layouts[1].file, .config = layouts[1].config};
		compiles.flare = {.file = layouts[2].file, .config = layouts[2].config};
		compiles.environment = {.file = layouts[3].file, .config = layouts[3].config};
		return compiles;
	}

	// the shaders compiled on the executor (a cold cache's first launch, or a changed shader: tens of seconds; a warm one,
	// milliseconds), into the cache that InternalFinishInitialization's loads then read (see ShaderLoader::Load): a task
	// loading the layouts in turn, with one loader (slang isn't thread safe: see ShaderLoader; compiling them at once, and
	// a layout's entry points in groups, crashed). its progress: the entry points of the layouts done, and an estimate by
	// the time taken against the last cold compile's (see ShaderProgress)
	void InternalStartShaderCompiles()
	{
		myShaderCompiles = std::make_unique<ShaderCompileSet>(ShaderCompiles(myHardwareRayQueries.load(std::memory_order_relaxed)));
		myShaderCompileStart = std::chrono::steady_clock::now();
		myShaderCompileSeconds = kDefaultShaderCompileSeconds;
		if (auto file = core::file::Map(myShaderCompiles->intermediatePath / kShaderCompileSecondsFile); file && file->size() == sizeof(float))
		{
			float seconds = 0.0F;
			std::memcpy(&seconds, file->data(), sizeof(seconds));
			if (std::isfinite(seconds) && seconds > 0.0F)
				myShaderCompileSeconds = seconds;
		}
		for (const auto* compile : myShaderCompiles->All())
		{
			auto& progress = myShaderCompileProgress.emplace_back(std::make_unique<ShaderCompileProgress>());
			progress->entryPointCount = static_cast<uint32_t>(compile->config.entryPoints.size());
		}
		auto task = core::CreateTask(
			[this]
			{
				ZoneScopedN("Scene::ShaderCompiles");
				const auto& compiles = *myShaderCompiles;
				ShaderLoader loader(ShaderLoader::IncludePaths(compiles.includePath), std::filesystem::path(compiles.cachePath), std::filesystem::path(compiles.intermediatePath));
				auto all = compiles.All();
				for (size_t compileIt = 0; compileIt < all.size(); compileIt++)
				{
					auto& progress = *myShaderCompileProgress[compileIt];
					auto start = std::chrono::steady_clock::now();
					(void)loader.Load(all[compileIt]->file, all[compileIt]->config);
					progress.seconds.store(std::chrono::duration<float>(std::chrono::steady_clock::now() - start).count(), std::memory_order_relaxed);
					if (shadercompiler::Timings())
						std::println(
							"shader timings: layout {} of {} ({}, {} entry points) loaded in {:.2f} s", compileIt + 1, all.size(), all[compileIt]->file.filename().string(),
							all[compileIt]->config.entryPoints.size(), progress.seconds.load(std::memory_order_relaxed));
					progress.done.store(true, std::memory_order_release);
					core::RunTiming(std::format(
						"shader layout {} of {} ({}) loaded in {:.3f} s", compileIt + 1, all.size(), all[compileIt]->file.filename().string(),
						progress.seconds.load(std::memory_order_relaxed)));
				}
			});
		myShaderCompileFuture = std::move(task.future);
		core::Application::Get()->GetExecutor().Submit(std::span(&task.handle, 1));
	}

	// makes the rest once the compiles are done (see InternalFinishInitialization; Scene::Prepare). returns whether the
	// scene is ready
	bool Prepare()
	{
		if (myReady.load(std::memory_order_relaxed))
		{
			if (myWatchShaders)
				InternalWatchShaders();
			else if (myShaderSource != nullptr)
				InternalFollowShaders();
			InternalFollowRayQueries();
			return true;
		}
		if (!myShaderCompileFuture.IsReady())
			return false;

		if (!myPipelinesRequested)
		{
			ZoneScopedN("Scene::Prepare");

			InternalFinishInitialization();
			core::RunTiming("the scene's initialization finished");

			// how long a cold compile took (the main layout's compiled, not cached), which the next one's progress is
			// estimated by
			auto all = myShaderCompiles->All();
			float seconds = 0.0F;
			bool cold = false;
			for (size_t compileIt = 0; compileIt < all.size(); compileIt++)
			{
				float layoutSeconds = myShaderCompileProgress[compileIt]->seconds.load(std::memory_order_relaxed);
				seconds += layoutSeconds;
				cold = cold || (all[compileIt] == &myShaderCompiles->main && layoutSeconds > kCachedShaderCompileSeconds);
			}
			if (cold)
				(void)core::file::Write(myShaderCompiles->intermediatePath / kShaderCompileSecondsFile, std::as_bytes(std::span(&seconds, 1)));

			InternalRequestPipelines();
			myPipelinesRequested = true;
		}

		auto created = static_cast<uint32_t>(std::ranges::count_if(myPipelineFutures, [](const auto& future) { return future.IsReady(); }));
		myPipelinesCreated.store(created, std::memory_order_relaxed);
		if (created < myPipelineFutures.size())
			return false;

		if (!myPipelineFutures.empty())
			std::println(
				"{} compute pipelines created ahead in {:.2f} s", myPipelineFutures.size(),
				std::chrono::duration<double>(std::chrono::steady_clock::now() - myPipelineRequestStart).count());
		std::fflush(stdout); // (a piped stdout: tests wait for it)
		core::RunTiming(std::format("{} compute pipelines made", myPipelineFutures.size()));
		myPipelineFutures.clear();
		myReady.store(true, std::memory_order_release);
		return true;
	}

	// the compute pipelines the scene dispatches (the environment filter's, and the renderer's: see
	// Renderer::ComputePipelineVariants), created on the executor before its first frame, several at once: on KosmicKrisp,
	// pipelines created on first use and dispatched at once restarted the gpu (FB25381275: release builds, from one
	// client, in about half the cold starts with a model; see docs/notes/indirect-lighting.md), and a first launch's cold
	// driver compiles took minutes of the draw thread, the window frozen. and the graphics pipelines kept from the last
	// run (see Scene::KeepGraphicsPipelines). draw thread (in Prepare)
	void InternalRequestPipelines()
	{
		ZoneScopedN("Scene::InternalRequestPipelines");

		auto& pipeline = myPipeline;
		auto& executor = core::Application::Get()->GetExecutor();

		// the graphics pipelines first: those this run's passes asked for (a shader reload's), else those the last run's did, in chains of their own (a
		// quarter of the executor's threads, beside the compute pipelines' half below), so that they compile alongside
		// rather than once the scene is ready. the passes find them made, or being made, when they ask
		if (!myGraphicsPipelinesPath.empty() && myRenderer)
		{
			auto kept = myRenderer->GetRequestedGraphicsPipelines();
			if (kept.empty())
				kept = InternalReadKeptGraphicsPipelines();
			auto creates = myRenderer->RequestGraphicsPipelinesAhead(pipeline, kept);
			size_t graphicsChainCount = std::max<size_t>(1, executor.GetThreadCount() / 4);
			std::vector<core::TaskHandle> graphicsHeads;
			for (size_t createIt = 0; createIt < creates.size(); createIt++)
			{
				if (createIt < graphicsChainCount)
					graphicsHeads.push_back(creates[createIt]);
				else
					core::AddDependency(creates[createIt - graphicsChainCount], creates[createIt]);
			}
			executor.Submit(graphicsHeads);
		}

		std::vector<core::TaskCreateInfo<void>> tasks;
		// (a binding of its own: the frames' are their recorders')
		PipelineBinding binding(pipeline);
		binding.BindLayoutAuto(pipeline.GetLayoutHandle("Environment"), PipelineBindPoint::kCompute);
		std::vector<ComputePipelineVariant> environment;
		for (uint32_t entryPointIt = 0; entryPointIt < binding.GetComputeEntryPointCount(); entryPointIt++)
			environment.push_back(ComputePipelineVariant{.entryPoint = static_cast<uint16_t>(entryPointIt)});
		std::ranges::move(binding.RequestComputePipelines(environment), std::back_inserter(tasks));
		binding.BindLayoutAuto(pipeline.GetLayoutHandle("Main"), PipelineBindPoint::kCompute);
		std::ranges::move(
			binding.RequestComputePipelines(
				Renderer::ComputePipelineVariants(binding.GetComputeEntryPointCount(), pipeline.GetDevice().GetLimits().specializationConstants)),
			std::back_inserter(tasks));

		std::vector<core::TaskHandle> handles;
		for (auto& task : tasks)
		{
			handles.push_back(task.handle);
			myPipelineFutures.push_back(std::move(task.future));
		}
		myPipelineCount.store(static_cast<uint32_t>(handles.size()), std::memory_order_relaxed);
		myPipelineRequestStart = std::chrono::steady_clock::now();
		// made in chains, each pipeline after the one before it in its chain, as many chains as half the executor's threads:
		// a cold driver compile takes seconds, and all of them submitted at once took every thread for tens of seconds, the
		// draw thread's frames (a task chain on the executor) waiting behind them, the window frozen until the hang watch
		// tripped (a packaged app's first launch, 2026-11-08: 9 of 12 threads compiling, 2 loads waiting to install, 1 the
		// Rpc chain's). warm, they take half a second either way
		size_t chainCount = std::max<size_t>(1, executor.GetThreadCount() / 2);
		std::vector<core::TaskHandle> heads;
		for (size_t taskIt = 0; taskIt < handles.size(); taskIt++)
		{
			if (taskIt < chainCount)
				heads.push_back(handles[taskIt]);
			else
				core::AddDependency(handles[taskIt - chainCount], handles[taskIt]);
		}
		executor.Submit(heads);
	}

	// the graphics pipelines kept in myGraphicsPipelinesPath (see Scene::KeepGraphicsPipelines): a header line, then one
	// a line, the variant's fields as numbers (the topology, each color attachment's blend mode, the vertex shader, the
	// fragment shader, the depth test, the specialization), a tab and its pass's name. what doesn't read as one (a value
	// another version's enums have) is left out: asked for ahead is only sooner, the passes ask for what they draw with
	// anyway. (2: a list of the first kind names the generic variants the passes asked for beside their draws' own, the
	// forward fragments' largest kernels, which no pass asks for any more unless it draws with one: not asked for ahead
	// either. 3: the vertex shader too, which a list of 2 read as VertexMain's: the Ocean Light beams' fragments with
	// VertexMain's outputs, a pipeline Metal refuses)
	static constexpr std::string_view kKeptGraphicsPipelinesHeader = "speedo graphics pipelines 3";

	[[nodiscard]] std::vector<Renderer::RequestedGraphicsPipeline> InternalReadKeptGraphicsPipelines() const
	{
		std::vector<Renderer::RequestedGraphicsPipeline> pipelines;
		auto file = core::file::Map(myGraphicsPipelinesPath);
		if (!file || file->size() == 0)
			return pipelines;
		std::string_view text(reinterpret_cast<const char*>(file->data()), file->size());
		auto nextLine = [&text]
		{
			auto end = text.find('\n');
			auto line = text.substr(0, end);
			text = end == std::string_view::npos ? std::string_view() : text.substr(end + 1);
			return line;
		};
		if (nextLine() != kKeptGraphicsPipelinesHeader)
			return pipelines;
		while (!text.empty())
		{
			auto line = nextLine();
			auto tab = line.find('\t');
			if (tab == std::string_view::npos || tab + 1 == line.size())
				continue;
			std::array<uint32_t, 5 + kMaxColorAttachments> values{};
			const char* it = line.data();
			const char* end = line.data() + tab;
			bool parsed = true;
			for (auto& value : values)
			{
				while (it < end && (*it == ' ' || *it == ','))
					it++;
				auto [at, error] = std::from_chars(it, end, value);
				parsed = parsed && error == std::errc();
				it = at;
			}
			const auto blends = std::span(values).subspan(1, kMaxColorAttachments);
			if (!parsed || values[0] > static_cast<uint32_t>(PrimitiveTopology::kPointList) ||
				std::ranges::any_of(blends, [](uint32_t blend) { return blend > static_cast<uint32_t>(BlendMode::kMultiplyMax); }) ||
				values[1 + kMaxColorAttachments] > UINT8_MAX || values[2 + kMaxColorAttachments] > UINT8_MAX ||
				values[3 + kMaxColorAttachments] > static_cast<uint32_t>(DepthTest::kEqual) || values[4 + kMaxColorAttachments] > UINT16_MAX)
				continue;
			GraphicsPipelineVariant variant{
				.topology = static_cast<PrimitiveTopology>(values[0]),
				.vertexShader = static_cast<uint8_t>(values[1 + kMaxColorAttachments]),
				.fragmentShader = static_cast<uint8_t>(values[2 + kMaxColorAttachments]),
				.depthTest = static_cast<DepthTest>(values[3 + kMaxColorAttachments]),
				.specialization = static_cast<uint16_t>(values[4 + kMaxColorAttachments])};
			for (size_t blendIt = 0; blendIt < kMaxColorAttachments; blendIt++)
				variant.blend[blendIt] = static_cast<BlendMode>(blends[blendIt]);
			pipelines.emplace_back(std::string(line.substr(tab + 1)), variant);
		}
		return pipelines;
	}

	// this run's (a run that drew nothing keeps the last one's)
	void InternalWriteKeptGraphicsPipelines() const
	{
		if (myGraphicsPipelinesPath.empty() || !myRenderer)
			return;
		auto pipelines = myRenderer->GetRequestedGraphicsPipelines();
		if (pipelines.empty())
			return;
		std::string text = std::format("{}\n", kKeptGraphicsPipelinesHeader);
		for (const auto& [pass, variant] : pipelines)
		{
			text += std::format("{}", static_cast<uint32_t>(variant.topology));
			for (size_t blendIt = 0; blendIt < kMaxColorAttachments; blendIt++)
				text += std::format("{}{}", blendIt == 0 ? " " : ",", static_cast<uint32_t>(variant.blend[blendIt]));
			text += std::format(
				" {} {} {} {}\t{}\n", static_cast<uint32_t>(variant.vertexShader), static_cast<uint32_t>(variant.fragmentShader),
				static_cast<uint32_t>(variant.depthTest), static_cast<uint32_t>(variant.specialization), pass);
		}
		(void)core::file::Write(myGraphicsPipelinesPath, std::as_bytes(std::span(text)));
	}

	// the shaders' sources' fingerprint: each file of the shader directory and its folders (types/), and of world's and
	// asset's shared ones beside it in a checkout (src/world/shaders and src/asset/shaders, which they include by their
	// paths from src, see ShaderLoader::IncludePaths) with their modules (src/world/shaders.slang, src/asset/shaders.slang,
	// which they import), its path, time and size hashed (an install's precompiled sets there are files too, which never
	// change; it has none of the others)
	[[nodiscard]] uint64_t ShaderFingerprint() const
	{
		uint64_t fingerprint = 0;
		std::error_code error;
		const auto hash = [&fingerprint, &error](const std::filesystem::directory_entry& entry)
		{
			if (!entry.is_regular_file(error))
				return;
			const auto name = entry.path().generic_string();
			const auto time = static_cast<uint64_t>(entry.last_write_time(error).time_since_epoch().count());
			const auto size = static_cast<uint64_t>(entry.file_size(error));
			const std::array<uint64_t, 2> words = {time, size};
			fingerprint ^= XXH3_64bits(name.data(), name.size()) ^ XXH3_64bits(words.data(), sizeof(words));
		};
		const auto source = myShaderCompiles->includePath / ".." / "..";
		for (const auto& directory : {myShaderCompiles->includePath, source / "world/shaders", source / "asset/shaders"})
			for (const auto& entry : std::filesystem::recursive_directory_iterator(directory, error))
				hash(entry);
		for (const auto& module : {source / "world/shaders.slang", source / "asset/shaders.slang"})
			hash(std::filesystem::directory_entry(module, error));
		return fingerprint;
	}

	// a shader reload (docs/shader-compile-plan.md, step 6), where the scene watches its shaders (Scene::WatchShaders: the
	// window's, in a checkout): every kShaderWatchInterval the sources' fingerprint taken, and when it changed, the
	// layouts compiled again on the executor (in the shader compiler's workers, the entry points that didn't change taken
	// from their cache: seconds). once they have, between frames (draw thread, in Prepare): a failed compile keeps the
	// shaders as they are (its diagnostics printed), as do resources that differ (bindings, push constants: a restart
	// loads them, since what is bound through them would change), otherwise the graphics queues waited for and the
	// pipeline's layouts given the new shaders (Pipeline::ReplaceShaders: every pipeline made again as it is asked for,
	// the compute ones ahead as at the start), the scene, its views and the indirect lighting's state kept
	void InternalWatchShaders()
	{
		auto now = std::chrono::steady_clock::now();
		if (myShaderReloadFuture.Valid())
		{
			if (!myShaderReloadFuture.IsReady())
				return;
			if (!InternalFinishShaderReload())
				return; // (pipelines being made: again next frame)
			myShaderReloadFuture = {};
			myShaderReload.reset();
		}
		if (now - myShaderWatchTime < kShaderWatchInterval)
			return;
		myShaderWatchTime = now;
		auto fingerprint = ShaderFingerprint();
		if (myShaderFingerprint == 0)
		{
			myShaderFingerprint = fingerprint;
			return;
		}
		if (fingerprint == myShaderFingerprint)
			return;
		myShaderFingerprint = fingerprint;
		std::println("shaders changed: compiling them again");
		myShaderReload = std::make_unique<ShaderReload>();
		myShaderReload->start = now;
		myShaderReload->fingerprint = fingerprint;
		InternalSetReloadStatus(ShaderReloadStatus::State::kCompiling, {}, ++myReloadGeneration);
		auto task = core::CreateTask(
			[this]
			{
				ZoneScopedN("Scene::ShaderReload");
				const auto& compiles = *myShaderCompiles;
				ShaderLoader loader(ShaderLoader::IncludePaths(compiles.includePath), std::filesystem::path(compiles.cachePath), std::filesystem::path(compiles.intermediatePath));
				for (auto [name, compile] : std::array{
						 std::pair{"VertexZPrepass", &compiles.zPrepass},
						 std::pair{"Main", &compiles.main},
						 std::pair{"Flare", &compiles.flare},
						 std::pair{"Environment", &compiles.environment}})
					myShaderReload->layouts.emplace_back(name, loader.TryLoad(compile->file, compile->config));
				// (and the layouts others draw with, after the scene's: see Scene::GetReloadedShaders)
				for (const auto& [name, layout] : myAddedReloadLayouts)
					myShaderReload->layouts.emplace_back(name, loader.TryLoad(layout.file, layout.config));
			});
		myShaderReloadFuture = std::move(task.future);
		core::Application::Get()->GetExecutor().Submit(std::span(&task.handle, 1));
	}

	using ShaderReloadStatus = Scene::ShaderReloadStatus;

	void InternalSetReloadStatus(ShaderReloadStatus::State state, std::string message, uint64_t generation)
	{
		std::scoped_lock lock(myReloadStatusMutex);
		myReloadStatus = {.state = state, .message = std::move(message), .time = std::chrono::steady_clock::now(), .generation = generation};
	}

	// the reload's sets into the pipeline's layouts, or why not (see InternalWatchShaders), and handed out to whoever
	// takes them (GetReloadedShaders: what failed or was refused isn't). false while the pipeline is making pipelines (try
	// again). what it comes to is said in the output and in the status the ui shows (Scene::GetShaderReloadStatus): the
	// output alone, a failed compile's diagnostics were where a windowed client's user doesn't look, and the shaders
	// seemed not to reload
	bool InternalFinishShaderReload()
	{
		auto& reload = *myShaderReload;
		// (each error once, with the layouts that met it: an error in a file they all include is every layout's, the same)
		std::vector<std::pair<std::string, std::string>> errors; // the layouts' names, the error
		for (const auto& [name, shaderSet] : reload.layouts)
			if (!shaderSet)
			{
				auto same = std::ranges::find(errors, shaderSet.error(), &std::pair<std::string, std::string>::second);
				if (same != errors.end())
					same->first += std::format(", {}", name);
				else
					errors.emplace_back(name, shaderSet.error());
			}
		std::string failures;
		for (const auto& [names, error] : errors)
			failures += std::format("{}{}:\n{}", failures.empty() ? "" : "\n", names, error);
		if (!failures.empty())
		{
			std::println(stderr, "shader reload failed, the shaders kept as they were:\n{}", failures);
			std::println("shader reload failed (see the error output), the shaders kept as they were");
			std::fflush(stdout);
			InternalSetReloadStatus(ShaderReloadStatus::State::kFailed, std::move(failures), myReloadGeneration);
			return true;
		}
		if (!reload.published)
		{
			auto published = std::make_shared<Scene::ReloadedShaders>();
			published->generation = myReloadGeneration;
			for (auto& [name, shaderSet] : reload.layouts)
				published->layouts.emplace_back(name, std::move(*shaderSet));
			reload.published = std::move(published);
		}
		auto applied = InternalApplyShaders(*reload.published);
		if (applied == ApplyResult::kBusy)
			return false;
		if (applied == ApplyResult::kApplied)
		{
			auto seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - reload.start).count();
			std::println("shaders reloaded {:.2f} s after the change was seen", seconds);
			std::fflush(stdout);
			InternalSetReloadStatus(ShaderReloadStatus::State::kReloaded, std::format("in {:.1f} s", seconds), myReloadGeneration);
		}
		else
			InternalSetReloadStatus(ShaderReloadStatus::State::kNeedsRestart, std::move(myApplyRefusal), myReloadGeneration);
		// (the others take what their layouts' resources allow, as this scene did: see InternalFollowShaders)
		myReloadedShaders = std::move(reload.published);
		return true;
	}

	enum class ApplyResult : uint8_t
	{
		kApplied,
		kBusy, // pipelines being made: again next frame
		kRefused, // a layout's resources changed (myApplyRefusal says which)
	};
	std::string myApplyRefusal;

	// a reload's sets of the scene's layouts (the leading ones: the scene's come first, see InternalWatchShaders) given to
	// its pipeline, once none is being made and the graphics queues are idle; the compute pipelines asked for again
	ApplyResult InternalApplyShaders(const Scene::ReloadedShaders& reloaded)
	{
		size_t ownCount = 0;
		while (ownCount < reloaded.layouts.size() && myShaderLayoutResources.contains(reloaded.layouts[ownCount].first))
			ownCount++;
		std::span own(reloaded.layouts.data(), ownCount);
		for (const auto& [name, shaderSet] : own)
			if (ShaderLoader::SerializedResources(shaderSet) != myShaderLayoutResources[name])
			{
				myApplyRefusal = std::format("the {} layout's resources changed (bindings or push constants): restart to load them", name);
				std::println("shader reload: {}", myApplyRefusal);
				std::fflush(stdout);
				return ApplyResult::kRefused;
			}
		// the pipelines made ahead done (a reload's own, or the start's), so that none is being made
		for (const auto& future : myPipelineFutures)
			if (!future.IsReady())
				return ApplyResult::kBusy;
		myPipelineFutures.clear();
		myRHI.GetPrimaryDevice().GetQueue(kQueueTypeGraphics).WaitIdle();
		if (!myPipeline.ReplaceShaders(own))
			return ApplyResult::kBusy;
		InternalRequestPipelines();
		return ApplyResult::kApplied;
	}

	// where the scene takes another's reloads (Scene::FollowShaders: the file browser's preview, the window's), each
	// once, in Prepare: watching the sources itself, it compiled every changed entry point again, at the same time
	void InternalFollowShaders()
	{
		auto reloaded = myShaderSource->GetReloadedShaders();
		if (!reloaded || reloaded->generation <= myFollowedGeneration)
			return;
		if (InternalApplyShaders(*reloaded) == ApplyResult::kBusy)
			return;
		myFollowedGeneration = reloaded->generation;
	}

	// the shaders' variant the settings choose (see Scene::Settings::hardwareRayQueries): the device's ray queries' where
	// it has them and they are chosen. any thread
	[[nodiscard]] bool InternalWantsHardwareRayQueries() const
	{
		return HardwareRayQueriesOf(
			mySettings.hardwareRayQueries.load(std::memory_order_relaxed), myRHI.GetPrimaryDevice().GetLimits().rayQuery);
	}

	// the layouts whose resources the variant changes: those of shaders.slang, which declares the ray queries' bindings
	// (bindings.slang) where it traces with them (the flare's and the environment's are the same in both)
	static constexpr std::array kRayQueryLayouts{std::pair{"VertexZPrepass", &ShaderCompileSet::zPrepass}, std::pair{"Main", &ShaderCompileSet::main}};

	// a change of the shaders' variant (see Scene::Settings::hardwareRayQueries), between frames (in Prepare): its layouts
	// compiled on the executor; then, with no model installed or one without structures, switched to at once
	// (InternalApplyRayQuerySwitch); else the model is loaded again with the variant's structures (Scene::TakeModelReload:
	// the client starts the load), and its install switches them, so that no frame draws the one with the other's. a
	// change back while the layouts compile drops them (but not once a load waits to install with them). a layout that
	// doesn't compile leaves the variant as it was, the setting with it
	void InternalFollowRayQueries()
	{
		// the installs kept while their switch was busy, tried again (see BindAfterRayQuerySwitch: kept again if it still is)
		if (!myDeferredBinds.empty())
		{
			auto deferred = std::exchange(myDeferredBinds, {});
			auto& graphicsQueue = myRHI.GetPrimaryDevice().GetQueue(kQueueTypeGraphics);
			auto pool = graphicsQueue.AcquirePool();
			QueueRecorder graphics{.queue = graphicsQueue, .pool = *pool};
			for (auto& [hardware, name, bind] : deferred)
				BindAfterRayQuerySwitch(graphics, hardware, std::move(name), std::move(bind));
			return;
		}
		bool wanted = InternalWantsHardwareRayQueries();
		bool current = myHardwareRayQueries.load(std::memory_order_relaxed);
		if (!myRayQuerySwitch)
		{
			if (wanted == current)
				return;
			auto& sw = *(myRayQuerySwitch = std::make_unique<RayQuerySwitch>());
			sw.hardware = wanted;
			sw.compiles = std::make_unique<ShaderCompileSet>(ShaderCompiles(wanted));
			sw.waitsForModel = myModel && myModel->HasBvh();
			mySwitchingRayQueries.store(true, std::memory_order_relaxed);
			if (sw.waitsForModel)
				myModelReloadWanted.store(true, std::memory_order_release);
			std::println(
				"ray queries: compiling the shaders for {}{}", wanted ? "the device's ray queries" : "the BVHs",
				sw.waitsForModel ? ", and loading the model again with their structures" : "");
			std::fflush(stdout);
			auto task = core::CreateTask(
				[&sw]
				{
					ZoneScopedN("Scene::RayQuerySwitch");
					const auto& compiles = *sw.compiles;
					ShaderLoader loader(ShaderLoader::IncludePaths(compiles.includePath), std::filesystem::path(compiles.cachePath), std::filesystem::path(compiles.intermediatePath));
					for (auto [name, compile] : kRayQueryLayouts)
						sw.layouts.emplace_back(name, loader.TryLoad((compiles.*compile).file, (compiles.*compile).config));
				});
			sw.future = std::move(task.future);
			core::Application::Get()->GetExecutor().Submit(std::span(&task.handle, 1));
			return;
		}
		auto& sw = *myRayQuerySwitch;
		if (!sw.future.IsReady())
			return;
		if (sw.hardware != wanted)
		{
			if (myPendingInstallCount.load(std::memory_order_acquire) != 0)
				return; // (a load may be about to install with them)
			std::println("ray queries: the switch to {} dropped, chosen back", sw.hardware ? "the device's ray queries" : "the BVHs");
			myRayQuerySwitchCompiled.store(-1, std::memory_order_release);
			myRayQuerySwitch.reset();
			mySwitchingRayQueries.store(wanted != current, std::memory_order_relaxed);
			return;
		}
		if (myRayQuerySwitchCompiled.load(std::memory_order_relaxed) < 0)
		{
			std::string failures;
			for (const auto& [name, shaderSet] : sw.layouts)
				if (!shaderSet)
					failures += std::format("{}{}:\n{}", failures.empty() ? "" : "\n", name, shaderSet.error());
			if (!failures.empty())
			{
				std::println(stderr, "ray queries: the shaders for {} didn't compile, kept as they were:\n{}", sw.hardware ? "the device's ray queries" : "the BVHs", failures);
				mySettings.hardwareRayQueries.store(current ? 1 : 0, std::memory_order_relaxed);
				myRayQuerySwitch.reset();
				myModelReloadWanted.store(false, std::memory_order_relaxed);
				mySwitchingRayQueries.store(false, std::memory_order_relaxed);
				return;
			}
			myRayQuerySwitchCompiled.store(sw.hardware ? 1 : 0, std::memory_order_release);
		}
		// (a model with structures switches them as its reload installs)
		if (sw.waitsForModel && myModel && myModel->HasBvh())
			return;
		auto& graphicsQueue = myRHI.GetPrimaryDevice().GetQueue(kQueueTypeGraphics);
		auto pool = graphicsQueue.AcquirePool();
		QueueRecorder graphics{.queue = graphicsQueue, .pool = *pool};
		(void)InternalApplyRayQuerySwitch(graphics);
	}

	// waits (from a load) until the shaders may be of the variant whose structures a model was loaded with: the variant in
	// use, or a switch to it compiled (whose install switches them, see InstallModel). false where the settings chose the
	// other meanwhile (the load is then dropped), or the load was cancelled. it runs the executor's other tasks meanwhile,
	// as WaitUntilReady does
	[[nodiscard]] bool WaitForRayQueries(bool hardware, core::CancelledFn cancelled) const
	{
		constexpr auto kPollInterval = std::chrono::milliseconds(10);
		auto& executor = core::Application::Get()->GetExecutor();
		while (myHardwareRayQueries.load(std::memory_order_relaxed) != hardware)
		{
			if (InternalWantsHardwareRayQueries() != hardware || core::Application::Get()->IsExitRequested() || cancelled())
				return false;
			if (myRayQuerySwitchCompiled.load(std::memory_order_acquire) == (hardware ? 1 : 0))
				return true;
			if (!executor.JoinOne())
				core::SleepUntil(std::chrono::steady_clock::now() + kPollInterval);
		}
		return true;
	}

	// a compiled switch of the shaders' variant applied (draw thread, graphics the queue's context, held): the layouts
	// whose resources it changes made again from its sets (Pipeline::ReplaceLayout, which carries what was bound into
	// them), the gpu idle, the ray queries' structures of nothing made and bound where it is theirs, and the compute
	// pipelines asked for again. busy while pipelines are being made, nothing changed (again next frame: waiting here, the
	// draw thread stopped for KosmicKrisp's cold ray query kernels, a minute, and the crash watch reported a hang); none
	// where no switch is compiled (it was dropped)
	enum class RayQuerySwitchResult : uint8_t
	{
		kApplied,
		kBusy,
		kNone,
	};
	[[nodiscard]] RayQuerySwitchResult InternalApplyRayQuerySwitch(QueueRecorder& graphics)
	{
		if (!myRayQuerySwitch || myRayQuerySwitchCompiled.load(std::memory_order_acquire) != (myRayQuerySwitch->hardware ? 1 : 0))
			return RayQuerySwitchResult::kNone;
		auto& sw = *myRayQuerySwitch;
		auto& device = myRHI.GetPrimaryDevice();
		auto& pipeline = myPipeline;
		if (std::ranges::any_of(myPipelineFutures, [](const auto& future) { return !future.IsReady(); }))
			return RayQuerySwitchResult::kBusy;
		myPipelineFutures.clear();
		graphics.queue.WaitIdle();
		for (const auto& [name, shaderSet] : sw.layouts)
		{
			if (!pipeline.ReplaceLayout(name, *shaderSet))
			{
				// (only the first can find a pipeline being made, before anything changed: it destroys them all, and the
				// draw thread, here, asks for none)
				ENSURE(name == sw.layouts.front().first);
				return RayQuerySwitchResult::kBusy;
			}
			myShaderLayoutResources[name] = ShaderLoader::SerializedResources(*shaderSet);
		}
		bool hardware = sw.hardware;
		myShaderCompiles = std::move(sw.compiles);
		myRayQuerySwitch.reset();
		myRayQuerySwitchCompiled.store(-1, std::memory_order_release);
		myHardwareRayQueries.store(hardware, std::memory_order_release);
		if (hardware)
		{
			const auto mainLayout = pipeline.GetLayoutHandle("Main");
			if (!myDefaultAccelerationStructures)
			{
				myDefaultAccelerationStructures = std::make_unique<AccelerationStructures>(device, "Default", AccelerationStructures::Inputs{});
				RecordOnGraphics(graphics, [this](CommandBufferHandle cmd) { ENSURE(myDefaultAccelerationStructures->RecordBuild(cmd) == nullptr); });
			}
			// (the installed model's, where it has them, its install binds next: see InstallModel)
			BindAccelerationStructures(*myDefaultAccelerationStructures);
			if (RayQueryWatchOn() && !myRayQueryWatch)
				myRayQueryWatch = std::make_unique<RayQueryWatch>(device);
			if (myRayQueryWatch)
			{
				pipeline.SetDescriptorData(mainLayout, "gRayQueryWatch", BufferBinding{.buffer = myRayQueryWatch->GetBuffer(), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
				pipeline.SetDescriptorData(
					mainLayout, "gRayQueryReplay", BufferBinding{.buffer = myRayQueryWatch->GetReplayBuffer(), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
			}
		}
		InternalRequestPipelines();
		mySwitchingRayQueries.store(false, std::memory_order_relaxed);
		std::println("ray queries: the shaders switched to {}", hardware ? "the device's ray queries" : "the BVHs");
		std::fflush(stdout);
		return RayQuerySwitchResult::kApplied;
	}

	// the installed model loaded again as it was last loaded, for the variant switched to (see Scene::LoadModelAgain)
	std::optional<std::string> LoadModelAgain(std::atomic_uint8_t& progress, core::CancelledFn cancelled, std::optional<ModelGround> ground)
	{
		std::optional<LastModelLoad> last;
		{
			std::scoped_lock lock(myLastModelLoadMutex);
			last = myLastModelLoad;
		}
		if (!last)
			return std::nullopt;
		return LoadAndInstallModels(
			myRHI, last->filePaths, progress, last->options, last->arrangement, ground.value_or(last->ground), cancelled, last->fileOptions, true);
	}

	// what the scene stands on, switched (see Scene::SetGround): the model file installed loaded again on it; with none,
	// the ground plane alone loaded (Model::LoadGroundPlane), or the sea alone or nothing in its place, on the draw thread.
	// the views are framed over the room the first time something stands alone, and kept while one alone gives way to
	// another
	std::optional<std::string> SetGround(ModelGround ground, std::atomic_uint8_t& progress, core::CancelledFn cancelled)
	{
		auto [fileOpen, alone] = [this]
		{
			auto scenes = myScenes.Read();
			return std::pair(!scenes.Get().filePath.empty(), scenes.Get().ground != ModelGround::kNone);
		}();
		if (fileOpen)
			return LoadModelAgain(progress, cancelled, ground);
		if (ground == ModelGround::kPlane)
			return LoadAndInstallModels(myRHI, {}, progress, {}, ModelArrangement::kSideBySide, ground, cancelled, {}, alone);
		if (!WaitUntilReady(cancelled))
			return std::nullopt;
		myRHI.drawCalls.enqueue(
			[this, &rhi = myRHI, ocean = ground == ModelGround::kOcean, pending = std::make_shared<PendingInstall>(myPendingInstallCount)](QueueRecorder& graphics)
			{
				// (a model file installed meanwhile stands on its load's ground)
				if (myModel && !myScenes.Read().Get().filePath.empty())
					return;
				bool keep = myScenes.Read().Get().ground != ModelGround::kNone;
				UninstallModel(rhi, graphics);
				mySeaAlone = ocean;
				myScenes.Write().Get().ground = ocean ? ModelGround::kOcean : ModelGround::kNone;
				// the views: over the sea, the room on the origin, framed from above as a model on it is, and seen without
				// a far plane; without it they stay where they are, their far plane back
				Bounds3f room(
					glm::vec3(-0.5F * kGroundAloneRoom, 0.0F, -0.5F * kGroundAloneRoom),
					glm::vec3(0.5F * kGroundAloneRoom, kGroundAloneRoom, 0.5F * kGroundAloneRoom));
				myViews.SetScene(room, room, {}, kGroundFramePitch, ocean, false, keep || !ocean);
			});
		progress = std::numeric_limits<uint8_t>::max();
		return std::nullopt;
	}

	// how far the compiles are, 0 to 1 (see Scene::GetShaderProgress): the entry points of the layouts done, or the time
	// taken against how long the last cold compile took, whichever is further (slang says nothing of a compile's progress,
	// and the main layout is most of it); kShaderProgressCap until it is done
	[[nodiscard]] float ShaderProgress() const
	{
		if (myReady.load(std::memory_order_relaxed) || myShaderCompileFuture.IsReady())
			return 1.0F;
		auto elapsed = std::chrono::duration<float>(std::chrono::steady_clock::now() - myShaderCompileStart).count();
		uint32_t doneEntryPointCount = 0;
		uint32_t entryPointCount = 0;
		for (const auto& progress : myShaderCompileProgress)
		{
			if (progress->done.load(std::memory_order_acquire))
				doneEntryPointCount += progress->entryPointCount;
			entryPointCount += progress->entryPointCount;
		}
		float done = static_cast<float>(doneEntryPointCount) / static_cast<float>(std::max(entryPointCount, 1U));
		return std::min(std::max(done, elapsed / myShaderCompileSeconds), kShaderProgressCap);
	}

	// waits until Prepare has made the rest (a load's install needs it, its import doesn't: a load imports during the
	// compile and the pipelines' creation, and installs once ready), unless cancelled or the application exits. returns
	// whether the scene is ready. it runs the executor's other tasks meanwhile, sleeping only when there are none: loads run
	// concurrently, any number of them, and a load that only slept here held its thread, so that enough of them left none
	// for the shader compile nor for the draw chain, whose Prepare makes the scene ready: a deadlock, met on 2 executor
	// threads (a 4-core machine) with the autoload, the server connection's task holding the other (2026-11-11). a task run
	// here holds up this load's install until it returns (another load's import, say). call from a load, holding nothing
	// another task may take (the tasks run here may)
	[[nodiscard]] bool WaitUntilReady(core::CancelledFn cancelled) const
	{
		constexpr auto kPollInterval = std::chrono::milliseconds(10);
		auto& executor = core::Application::Get()->GetExecutor();
		while (!myReady.load(std::memory_order_acquire))
		{
			if (core::Application::Get()->IsExitRequested() || cancelled())
				return false;
			if (!executor.JoinOne())
				core::SleepUntil(std::chrono::steady_clock::now() + kPollInterval);
		}
		return true;
	}

	// the frame until the scene is ready: the output cleared, and its final passes (the ui over a window's frame, see
	// RenderOutput::AddFinalPasses)
	void RecordLoadingFrame(CommandBufferHandle cmd, const FrameTarget& target)
	{
		if (!myLoadingGraph)
		{
			myLoadingGraph = std::make_unique<FrameGraph>();
			myLoadingOutput = myLoadingGraph->ImportImage("Output");
			myLoadingGraph->AddPass(
				"Clear",
				[output = myLoadingOutput](FrameGraph::PassBuilder& builder)
				{ builder.ColorAttachment(output, LoadOp::kClear, StoreOp::kStore, ClearValue{.color = {0.0F, 0.0F, 0.0F, 1.0F}}); },
				[](FrameGraph::PassContext& /*context*/) {});
			(void)myOutput.AddFinalPasses(*myLoadingGraph, myLoadingOutput, myLoadingFrame);
		}
		FrameInputs inputs{
			.frameIndex = target.frameIndex,
			.outputIndex = target.outputIndex,
			.graphicsQueue = target.graphicsQueue,
			.graphicsTimeline = target.graphicsTimeline,
			.prepareUi = target.prepareUi,
			.drawUi = target.drawUi,
			.executor = target.executor};
		myLoadingFrame = {.inputs = &inputs};
		auto extent = myOutput.GetExtent();
		(void)myLoadingGraph->Compile(myRHI.GetPrimaryDevice(), extent, extent);
		myLoadingGraph->Bind(myLoadingOutput, myOutput.GetTarget(target.outputIndex), 0);
		myLoadingGraph->Execute(cmd);
		myLoadingFrame = {};
	}

	// the rest of what the constructor made, once the shaders have compiled (their loads read the cache): on the draw
	// thread, before a frame (see Scene::Prepare)
	void InternalFinishInitialization()
	{
		auto& rhi = myRHI;
		auto& device = rhi.GetPrimaryDevice();
		auto& pipeline = myPipeline;
		const auto& compiles = *myShaderCompiles;
		ShaderLoader shaderLoader({std::filesystem::path(compiles.includePath)}, std::filesystem::path(compiles.cachePath), std::filesystem::path(compiles.intermediatePath));

		auto zPrepassSet = shaderLoader.Load(compiles.zPrepass.file, compiles.zPrepass.config);
		myShaderLayoutResources["VertexZPrepass"] = ShaderLoader::SerializedResources(zPrepassSet);
		auto zPrepassLayout = pipeline.CreateLayout("VertexZPrepass", zPrepassSet);

		for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
		{
			pipeline.SetDescriptorData(
				zPrepassLayout, "gModelInstances",
				BufferBinding{.buffer = *myModelInstances, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
			pipeline.SetDescriptorData(
				zPrepassLayout, "gJointMatrices",
				BufferBinding{.buffer = *myDefaultJoints, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
			pipeline.SetDescriptorData(
				zPrepassLayout, "gMorphWeights",
				BufferBinding{.buffer = *myDefaultMorphWeights, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
			for (const char* binding : {"gBvhMovingNodes", "gBvhMovingTriangles"})
				pipeline.SetDescriptorData(
					zPrepassLayout, binding,
					BufferBinding{.buffer = *myDefaultBvh, .offset = 0},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
					frameIt);
		}
		pipeline.SetDescriptorData(
			zPrepassLayout, "gSkinVertices",
			BufferBinding{.buffer = *myDefaultSkinVertices, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		pipeline.SetDescriptorData(
			zPrepassLayout, "gMorphDeltas",
			BufferBinding{.buffer = *myDefaultMorphDeltas, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		for (const char* binding : {"gBvhNodes", "gBvhTriangles", "gEmitters", "gEmitterTree"})
			pipeline.SetDescriptorData(
				zPrepassLayout, binding, BufferBinding{.buffer = *myDefaultBvh, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);

		for (uint8_t i = 0; i < SHADER_TYPES_FRAME_COUNT; i++)
		{
			pipeline.SetDescriptorData(
				zPrepassLayout, "gViewData",
				BufferBinding{.buffer = myViews.GetBuffer(i), .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW,
				i);
		}

		auto mainSet = shaderLoader.Load(compiles.main.file, compiles.main.config);
		myShaderLayoutResources["Main"] = ShaderLoader::SerializedResources(mainSet);
		auto mainLayout = pipeline.CreateLayout("Main", mainSet);
		auto flareSet = shaderLoader.Load(compiles.flare.file, compiles.flare.config);
		myShaderLayoutResources["Flare"] = ShaderLoader::SerializedResources(flareSet);
		[[maybe_unused]] auto flareLayout = pipeline.CreateLayout("Flare", flareSet);
		// (the environment filter loads its own: the same configuration, a cache hit)
		myShaderLayoutResources["Environment"] = ShaderLoader::SerializedResources(shaderLoader.Load(compiles.environment.file, compiles.environment.config));

		myEnvironmentFilter = std::make_unique<EnvironmentFilter>(device, pipeline, shaderLoader, compiles.environment.file);
		// the sky's view of itself, which the backdrop samples where the sky is the environment (see SkyRadiance), and its
		// other tables, which the aerial perspective is made from (see ComputeAerialPerspective)
		for (auto [view, slot] : std::array{
				 std::pair{&myEnvironmentFilter->GetSkyView(), SHADER_TYPES_SKY_VIEW_TEXTURE},
				 std::pair{&myEnvironmentFilter->GetSkyTransmittance(), SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE},
				 std::pair{&myEnvironmentFilter->GetSkyMultipleScattering(), SHADER_TYPES_SKY_MULTIPLE_SCATTERING_TEXTURE},
				 std::pair{&myEnvironmentFilter->GetSkyMoonView(), SHADER_TYPES_SKY_MOON_VIEW_TEXTURE}})
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = *view, .layout = ImageLayout::kShaderReadOnly}, // (as the filter leaves them)
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				slot);

		pipeline.SetDescriptorData(
			mainLayout, "gMaterialData",
			BufferBinding{.buffer = *myMaterials, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);

		pipeline.SetDescriptorData(
			mainLayout, "gLights",
			BufferBinding{.buffer = *myLights, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		if (myDefaultAccelerationStructures)
			BindAccelerationStructures(*myDefaultAccelerationStructures);
		if (myHardwareRayQueries.load(std::memory_order_relaxed) && RayQueryWatchOn())
		{
			myRayQueryWatch = std::make_unique<RayQueryWatch>(device);
			pipeline.SetDescriptorData(
				mainLayout, "gRayQueryWatch", BufferBinding{.buffer = myRayQueryWatch->GetBuffer(), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
			pipeline.SetDescriptorData(
				mainLayout, "gRayQueryReplay", BufferBinding{.buffer = myRayQueryWatch->GetReplayBuffer(), .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		}

		pipeline.SetDescriptorData(
			mainLayout, "gEnvironment",
			BufferBinding{.buffer = *myEnvironment, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES);
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = *myBlackTextureView, .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_ENVIRONMENT_TEXTURE);
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = *myBlackTextureView, .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_ENVIRONMENT_SHEEN_TEXTURE);
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = *myEnvironmentBrdfView, .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_ENVIRONMENT_BRDF_TEXTURE);
		pipeline.SetDescriptorData(
			mainLayout, "gTextures",
			ImageBinding{.sampler = {}, .imageView = *myOceanDiffuseView, .layout = ImageLayout::kShaderReadOnly},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
			SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE);

		pipeline.SetDescriptorData(
			mainLayout, "gTextureViews",
			BufferBinding{.buffer = *myTextureViews, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MATERIAL);

		BindModelDefaults();

		pipeline.SetDescriptorData(
			mainLayout, "gSamplers",
			ImageBinding{.sampler = (*mySamplers)[0]},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS,
			kDefaultSamplerId);
		pipeline.SetDescriptorData(
			mainLayout, "gSamplers",
			ImageBinding{.sampler = (*mySamplers)[1]},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_SAMPLERS,
			SHADER_TYPES_CLAMP_SAMPLER);

		for (uint8_t i = 0; i < SHADER_TYPES_FRAME_COUNT; i++)
		{
			pipeline.SetDescriptorData(
				mainLayout, "gViewData",
				BufferBinding{.buffer = myViews.GetBuffer(i), .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_VIEW,
				i);
		}

		myRenderer = std::make_unique<Renderer>(device, myOutput);
		CreateOutputDependentObjects(rhi);
	}

	// the bodies' last two snapshots, once their task is done (see myBodiesRun)
	void InternalTakeBodies()
	{
		if (!myBodiesRun || (myBodiesStep.Valid() && !myBodiesStep.IsReady()) || !myBodiesRun->bodies)
			return;
		const auto& bodies = *myBodiesRun->bodies;
		auto& shown = myBodiesShown;
		shown.model = myBodiesRun->key.model;
		shown.beforeLast = bodies.GetBeforeLast();
		shown.last = bodies.GetLast();
		shown.nodes.assign(bodies.GetNodes().begin(), bodies.GetNodes().end());
		shown.scales.assign(bodies.GetScales().begin(), bodies.GetScales().end());
	}

	// where the bodies put their nodes at time (s, the scene's sea time): between the last two snapshots, where it falls
	// between them, else at the nearer one's
	std::vector<ScenePlacement> InternalBodyPlacements(double time) const
	{
		const auto& shown = myBodiesShown;
		std::vector<ScenePlacement> placements;
		if (!myModel || shown.model != myModel.get())
			return placements;
		auto firstStep = static_cast<double>(shown.beforeLast.step);
		auto lastStep = static_cast<double>(shown.last.step);
		float amount = lastStep > firstStep ? static_cast<float>(std::clamp(((time / world::Bodies::kStepSeconds) - firstStep) / (lastStep - firstStep), 0.0, 1.0)) : 1.0F;
		placements.reserve(shown.nodes.size());
		for (size_t bodyIt = 0; bodyIt < shown.nodes.size(); bodyIt++)
		{
			const auto& before = shown.beforeLast.bodies[bodyIt];
			const auto& last = shown.last.bodies[bodyIt];
			placements.push_back(
				{.node = shown.nodes[bodyIt],
				 .position = glm::mix(before.position, last.position, amount),
				 .rotation = core::Slerp(before.rotation, last.rotation, amount),
				 .scale = shown.scales[bodyIt],
				});
		}
		return placements;
	}

	// the bodies stepped to the scene's sea time in a task, where the last one is done (built first where none are for the
	// model, its frame and its waves: see myBodiesRun). where the frames' length is fixed (SPEEDO_TIME_FRAME_SECONDS, for
	// comparing runs) stepped here instead, on the draw thread, so that each frame draws the step its time asks for, not
	// what a task had done by then (the draw thread waits for no task: a frame's recording may hold every thread)
	void InternalStepBodies()
	{
		if (myBodiesStep.Valid() && !myBodiesStep.IsReady())
			return;
		// (with nothing under the model, neither the sea nor the plane, or none of its bodies moving, its bodies where the
		// file puts them)
		auto moving = [](const asset::physics::Body& body) { return body.motion.has_value(); };
		if (!myModel || myModel->GetGround() == ModelGround::kNone || std::ranges::none_of(myModel->GetDesc().physics.bodies, moving))
		{
			myBodiesRun.reset();
			myBodiesShown = {};
			return;
		}
		float metersPerUnit = std::max(mySettings.metersPerUnit.load(std::memory_order_relaxed), 1e-6F);
		BodiesRun::Key key{
			.model = myModel.get(),
			.frame = {
				.metersPerUnit = metersPerUnit,
				.seaLevel = myModel->GetDesc().floor + (mySettings.oceanSeaLevel.load(std::memory_order_relaxed) / metersPerUnit),
			},
		};
		// on the sea, floating; on the plane, standing on it
		if (InternalOcean())
			key.sea = OceanWaves().sea;
		else
			key.frame.floor = myModel->GetDesc().floor;
		if (!myBodiesRun || myBodiesRun->key != key)
		{
			bool report = !myBodiesRun || myBodiesRun->key.model != key.model;
			myBodiesRun = std::make_shared<BodiesRun>(BodiesRun{.key = key, .source = myModel->GetDesc().physics, .report = report});
		}
		auto step = [run = myBodiesRun, time = myOceanTime]
		{
			ZoneScopedN("Scene::Bodies");
			auto& executor = core::Application::Get()->GetExecutor();
			if (run->bodies)
			{
				run->bodies->StepTo(time);
				return;
			}
			std::optional<::OceanWaves> waves;
			if (run->key.sea)
				waves = world::ocean::WavesOf(*run->key.sea);
			run->bodies = std::make_unique<world::Bodies>(run->source, run->key.frame, waves, time, executor);
			if (run->report)
				for (const auto& error : run->bodies->GetErrors())
					std::println("physics: {}", error);
		};
		if (FixedFrameSeconds() >= 0.0)
		{
			step();
			return;
		}
		auto task = core::CreateTask(std::move(step));
		myBodiesStep = std::move(task.future);
		core::Application::Get()->GetExecutor().Submit(std::span(&task.handle, 1));
	}

	void Update(QueueRecorder& graphics, uint32_t frameIndex)
	{
		myMovingPlaced = false;
		// what doesn't move compacted, once its build is done (see AccelerationStructures::RecordCompaction)
		if (auto* structures = myModel ? myModel->GetAccelerationStructures() : nullptr; structures != nullptr && structures->CanCompact())
		{
			std::shared_ptr<void> previous;
			RecordOnGraphics(graphics, [&previous, structures](CommandBufferHandle cmd) { previous = structures->RecordCompaction(cmd); });
			RetireAfterGraphicsWork(graphics, std::move(previous));
		}
		// the frame's exposure histogram, and instance and joint buffers, now that the frames that read them are done
		// (the caller waited for the last one, the next slot's, which read them as its last frame's:
		// WindowedApplication::Draw)
		UpdateAutoExposure(myRHI, frameIndex);
		InternalTakeBodies();
		if (myModel && myModel->Moves())
		{
			ScenePose pose;
			ScenePose from;
			float weight = 1.0F;
			{
				auto animation = myAnimation.Write();
				auto& state = animation.Get();
				auto now = std::chrono::steady_clock::now();
				auto elapsed = std::chrono::duration<double>(now - state.last).count();
				state.last = now;
				// for comparing runs: as many seconds a drawn frame (SPEEDO_ANIMATION_FRAME_SECONDS), so that two runs have
				// what moves where it was at the same frame, whatever their loads and frames took (as the time of day's
				// SPEEDO_TIME_FRAME_SECONDS)
				static const double kFrameSeconds = []
				{
					const char* seconds = std::getenv("SPEEDO_ANIMATION_FRAME_SECONDS");
					return seconds != nullptr && *seconds != '\0' ? std::max(std::strtod(seconds, nullptr), 0.0) : -1.0;
				}();
				if (kFrameSeconds >= 0.0)
					elapsed = kFrameSeconds;
				if (state.playing)
				{
					state.time += elapsed;
					state.previousTime += elapsed;
				}
				// the fade runs in real time, also while paused
				state.fade = std::min(state.fade + elapsed, AnimationState::kCrossfade);
				pose = {.animation = state.selected, .time = static_cast<float>(state.time)};
				from = {.animation = state.previous, .time = static_cast<float>(state.previousTime)};
				weight = static_cast<float>(state.fade / AnimationState::kCrossfade);
			}
			// the moving BVH only where rays trace it: the indirect lighting's, the traced shadows', the emitters', the traced
			// reflections' and refractions', or the caustics' photons' (through the device's ray queries, whose structures hold
			// the glass that moves too, or the BVHs: see BvhTraceInstances)
			myMovingPlaced =
				(mySettings.indirectLighting.load(std::memory_order_relaxed) && mySettings.traceTriangles.load(std::memory_order_relaxed)) ||
				(mySettings.shadows.load(std::memory_order_relaxed) && mySettings.tracedShadows.load(std::memory_order_relaxed)) ||
				(mySettings.emissiveLights.load(std::memory_order_relaxed) && myModel->GetEmitterCount() > 0) ||
				mySettings.tracedReflections.load(std::memory_order_relaxed) ||
				mySettings.tracedRefractions.load(std::memory_order_relaxed) ||
				(mySettings.shadows.load(std::memory_order_relaxed) && mySettings.caustics.load(std::memory_order_relaxed));
			// the rigid bodies a step behind the scene's sea time, between the last two snapshots that hold it
			auto bodies = InternalBodyPlacements(myOceanTime - world::Bodies::kStepSeconds);
			myModel->Animate(frameIndex, pose, from, weight, myMovingPlaced, bodies);
			ApplyPointerValues(myRHI, graphics, *myModel);
			// the pose and the bodies decide all that moves (the nodes, skins and morph weights, and the animated materials,
			// lights and visibility): the same as the last frame's (paused, SPEEDO_ANIMATION_TIME), nothing moved
			PosedAs posed{
				.model = myModel.get(),
				.animation = pose.animation,
				.time = pose.time,
				.previous = from.animation,
				.previousTime = from.time,
				.weight = weight,
				.bodies = std::move(bodies),
			};
			myModelStill = myPosedAs == posed;
			myPosedAs = std::move(posed);
		}
		else
			myModelStill = true;

		UpdateSky(myRHI, graphics);
		InternalStepBodies();
		SyncLights(myRHI, graphics);
		SyncGroundPattern(myRHI, graphics);
	}

	// the ground plane's pattern (Settings::groundPattern), where it changed since its materials were written: the installed
	// model's two written again with it
	// what the shaders read of a model, with none installed: the defaults (at start, and where one is taken out, see
	// UninstallModel)
	void BindModelDefaults()
	{
		auto& pipeline = myPipeline;
		const auto mainLayout = pipeline.GetLayoutHandle("Main");
		for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
		{
			pipeline.SetDescriptorData(
				mainLayout, "gModelInstances",
				BufferBinding{.buffer = *myModelInstances, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
			pipeline.SetDescriptorData(
				mainLayout, "gJointMatrices",
				BufferBinding{.buffer = *myDefaultJoints, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
			pipeline.SetDescriptorData(
				mainLayout, "gMorphWeights",
				BufferBinding{.buffer = *myDefaultMorphWeights, .offset = 0},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
				frameIt);
			for (const char* binding : {"gBvhMovingNodes", "gBvhMovingTriangles"})
				pipeline.SetDescriptorData(
					mainLayout, binding,
					BufferBinding{.buffer = *myDefaultBvh, .offset = 0},
					SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_MODEL_INSTANCES,
					frameIt);
		}
		pipeline.SetDescriptorData(
			mainLayout, "gSkinVertices",
			BufferBinding{.buffer = *myDefaultSkinVertices, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		pipeline.SetDescriptorData(
			mainLayout, "gMorphDeltas",
			BufferBinding{.buffer = *myDefaultMorphDeltas, .offset = 0},
			SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
		// (and the model's vertices and indices: the sea alone is drawn and shaded by the passes that read them for a
		// model's triangles, see Scene::SetGround)
		for (const char* binding : {"gBvhNodes", "gBvhTriangles", "gEmitters", "gEmitterTree", "gVertexBuffer", "gIndexBuffer"})
			pipeline.SetDescriptorData(
				mainLayout, binding, BufferBinding{.buffer = *myDefaultBvh, .offset = 0}, SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_BUFFERS);
	}

	// the installed model taken out (the ground plane alone, as the sea alone or nothing takes its place: see SetGround),
	// on the draw thread: the shaders read the defaults again, its textures' slots go back to black, its lights and
	// animations go, and it is retired once the gpu is done with it; nothing to load again (LoadModelAgain)
	void UninstallModel(RHI& rhi, QueueRecorder& graphics)
	{
		if (!myModel)
			return;
		auto& pipeline = myPipeline;
		const auto mainLayout = pipeline.GetLayoutHandle("Main");
		BindModelDefaults();
		if (myDefaultAccelerationStructures && myHardwareRayQueries.load(std::memory_order_relaxed))
			BindAccelerationStructures(*myDefaultAccelerationStructures);
		for (size_t slotIt = 0; slotIt < myModelTextures.size(); slotIt++)
			pipeline.SetDescriptorData(
				mainLayout, "gTextures",
				ImageBinding{.sampler = {}, .imageView = *myBlackTextureView, .layout = ImageLayout::kShaderReadOnly},
				SHADER_TYPES_DESCRIPTOR_SET_CATEGORY_GLOBAL_TEXTURES,
				kModelTextureFirstSlot + slotIt);
		if (!myModelTextures.empty())
			RetireAfterGraphicsWork(graphics, std::make_shared<decltype(myModelTextures)>(std::exchange(myModelTextures, {})));
		myAnimatedTextureViews.clear();
		myModelMaterialData.clear();
		// (the sea's and the seabed's materials first after the default one again, see mySeaMaterialSlot)
		mySeaMaterialSlot = 1;
		auto oceanMaterials = OceanMaterialData();
		UpdateMaterials(rhi, graphics, mySeaMaterialSlot, oceanMaterials);
		myAnimatedLights.clear();
		myLightSizes.Write().Get().clear();
		UpdateLights({});
		{
			auto animation = myAnimation.Write();
			animation.Get().names.clear();
			animation.Get().durations.clear();
			animation.Get().selected.reset();
		}
		RetireAfterGraphicsWork(graphics, std::exchange(myModel, nullptr));
		myScenes.Write().Get() = SceneState{};
		std::scoped_lock lock(myLastModelLoadMutex);
		myLastModelLoad.reset();
	}

	void SyncGroundPattern(RHI& rhi, QueueRecorder& graphics)
	{
		uint8_t pattern = mySettings.groundPattern.load(std::memory_order_relaxed);
		if (!myModel || pattern == myGroundPattern)
			return;
		myGroundPattern = pattern;
		for (auto material : {myModel->GetGroundMaterial(), myModel->GetHorizonMaterial()})
			if (material && *material < myModelMaterialData.size())
			{
				myModelMaterialData[*material].groundPattern = pattern;
				UpdateMaterials(rhi, graphics, static_cast<uint32_t>(1 + *material), std::span(myModelMaterialData).subspan(*material, 1));
			}
	}

	void Record(FrameQueues& queues, const FrameTarget& target)
	{
		auto& device = myRHI.GetPrimaryDevice();
		auto& pipeline = myPipeline;

		// what moves, where this frame's Update placed it, for the device's ray queries
		if (myModel && myMovingPlaced && myModel->GetAccelerationStructures() != nullptr)
			myModel->GetAccelerationStructures()->RecordUpdate(queues.Graphics(), target.frameIndex);

		// which materials are transmissive (the main pass's second phase), counting those an animation turns on, and which
		// layer groups their pipelines can skip (unless SPEEDO_SHADER_TIERS=0: the generic pipelines for all)
		static const bool kTiers = [] { const char* tiers = std::getenv("SPEEDO_SHADER_TIERS"); return tiers == nullptr || std::string_view(tiers) != "0"; }();
		std::vector<bool> transmissive;
		std::vector<bool> scatters;
		std::vector<uint16_t> specialization;
		if (myModel)
			for (size_t materialIt = 0; materialIt < myModel->GetDesc().materials.size(); materialIt++)
			{
				auto layers = LayersOf(myModel->GetDesc(), materialIt);
				transmissive.push_back(layers.transmission);
				// drawn into the scatter buffer too (unless the pipelines skip the extended layers, see Layer)
				scatters.push_back(layers.volumeScatter);
				bool extended = layers.clearcoat || layers.sheen || layers.transmission || layers.anisotropy || layers.iridescence ||
								layers.diffuseTransmission || layers.retroreflection || layers.volumeScatter;
				specialization.push_back(kTiers && !extended ? static_cast<uint16_t>(SHADER_TYPES_LAYERS_EXTENDED) : uint16_t{0});
			}
		auto specializationOf = [&specialization](size_t material)
		{ return material < specialization.size() ? specialization[material] : uint16_t{0}; };

		// the views as this frame draws them (the cameras may move while it records): what it culls by and fits its
		// shadows (to each view) and clusters to. a capture's frame draws its view alone, as its view 0, with the view's
		// camera's settings and state (see ViewSlot)
		auto& views = myViews;
		auto viewportScale = RenderViewportScale();
		myViewCaptureFrames[target.frameIndex] = myViewCapture.has_value();
		std::array<float, SHADER_TYPES_SPLIT_VIEW_COUNT> exposures{};
		std::array<float, SHADER_TYPES_SPLIT_VIEW_COUNT> scotopics{};
		std::array<float, SHADER_TYPES_SPLIT_VIEW_COUNT> lookDistances{};
		for (size_t viewIt = 0; viewIt < exposures.size(); viewIt++)
		{
			exposures[viewIt] = ViewExposure(ViewSlot(viewIt));
			scotopics[viewIt] = ViewScotopic(ViewSlot(viewIt));
			lookDistances[viewIt] = myLookDistances[ViewSlot(viewIt)].load(std::memory_order_relaxed);
		}
		// each view's camera's lens, which sets the field the view renders (see FrameLens), before they upload, and the
		// frame's grain frame in every view's. a view not in the grid has none, and appears its lens and acquires its focus
		// again when it is (it starts with the first view's field, see Views::InternalLayout); a capture's keeps the others'
		std::array<LensData, SHADER_TYPES_SPLIT_VIEW_COUNT> lenses{};
		std::array<std::span<const LensGhost>, SHADER_TYPES_SPLIT_VIEW_COUNT> lensGhosts{};
		auto viewCount = myViewCapture ? 1 : views.GetViewports().size();
		auto grainFrame = myLensFrame++;
		for (size_t viewIt = 0; viewIt < lenses.size(); viewIt++)
		{
			if (viewIt < viewCount)
				lenses[viewIt] = FrameLens(views, ViewSlot(viewIt));
			else if (!myViewCapture)
			{
				myLensStates[viewIt] = LensState{};
				myFocusHeld[viewIt] = 0.0F;
			}
			lenses[viewIt].grainFrame = grainFrame;
			if (lenses[viewIt].enabled != 0U)
				lensGhosts[viewIt] = myLensStates[ViewSlot(viewIt)].ghosts;
		}
		auto cameras = views.Upload(target.frameIndex, viewportScale, myUpscaling != Upscaling::kOff, exposures, scotopics, myViewCapture);
		std::vector<glm::mat4> viewProjections;
		for (const auto& camera : cameras)
			viewProjections.push_back(camera.GetProjectionMatrix() * camera.GetViewMatrix());
		std::vector<shadows::ShadowCamera> shadowCameras;
		for (size_t cameraIt = 0; cameraIt < cameras.size(); cameraIt++)
			shadowCameras.push_back(
				{.view = cameras[cameraIt].GetViewMatrix(),
				 .inverseViewProjection = glm::inverse(viewProjections[cameraIt]),
				 .nearPlane = cameras[cameraIt].GetDesc().nearPlane,
				 .farPlane = cameras[cameraIt].GetDesc().farPlane});
		auto skySun = SkySunWorld();
		// the air: the sky's (its air, by Aerial Perspective, and its fog) where the physical sky lights the scene, lit by
		// its sun or moon (SkyAirLight); elsewhere the fog alone (Settings::fogWithoutSky), lit by the strongest directional
		// light (a panorama's dominant light, the model's own sun) in its colour, whose shadow views cast its shafts
		// (docs/volumetrics-plan.md, step 2)
		bool skyLighting = mySkyInstalled.load(std::memory_order_relaxed) && !SkyReplaced();
		bool skyAir = skyLighting && mySettings.aerialPerspective.load(std::memory_order_relaxed);
		bool fogOn = skyLighting ? mySettings.fog.load(std::memory_order_relaxed) : mySettings.fogWithoutSky.load(std::memory_order_relaxed);
		auto airLight = SkyAirLight();
		glm::vec3 airLightColor(1.0F);
		std::optional<uint32_t> airLightIndex = skyLighting ? SkySunLight(glm::vec3(airLight)) : StrongestDirectionalLight();
		if (!skyLighting)
		{
			airLight = glm::vec4(0.0F, 1.0F, 0.0F, 1.0F);
			airLightColor = glm::vec3(0.0F);
			if (airLightIndex)
			{
				const auto& light = myLightData[*airLightIndex];
				airLight = glm::vec4(-glm::normalize(glm::vec3(light.direction[0], light.direction[1], light.direction[2])), 1.0F);
				airLightColor = glm::vec3(light.intensity[0], light.intensity[1], light.intensity[2]);
			}
		}
		// the indirect lighting's quality in effect, and its settings': the quality's where they are 0 (Settings::giQuality)
		uint8_t qualityLevel = QualityInEffect();
		const auto& giQuality = gi::QualityOf(mySettings.giQuality.load(std::memory_order_relaxed), qualityLevel);
		uint32_t giResolution = mySettings.giResolution.load(std::memory_order_relaxed);
		uint32_t giCacheWarmRayCount = mySettings.giCacheWarmRayCount.load(std::memory_order_relaxed);
		auto oceanWaves = OceanWaves();
		auto sea = SeaOf(oceanWaves);
		myRenderer->Record(
			queues,
			pipeline,
			FrameInputs{
				.frameIndex = target.frameIndex,
				.outputIndex = target.outputIndex,
				.pushConstants = FramePushConstants(target.frameIndex, target.outputIndex),
				.model = myModel.get(),
				.modelStill = myModelStill,
				.transmissive = [&transmissive](size_t material) { return material < transmissive.size() && transmissive[material]; },
				.scatters = [&scatters](size_t material) { return material < scatters.size() && scatters[material]; },
				.specialization = kTiers ? std::optional<core::std_extra::function_ref<uint16_t(size_t)>>(specializationOf) : std::nullopt,
				.grid = myViewCapture ? glm::uvec2(1) : views.GetGrid(),
				.viewports = ScaledViewports(FrameViewports(cameras), viewportScale),
				.viewProjections = std::move(viewProjections),
				.culling = mySettings.culling.load(std::memory_order_relaxed),
				.clusteredLights = mySettings.clusteredLights.load(std::memory_order_relaxed),
				.hardwareRayQueries = myHardwareRayQueries.load(std::memory_order_relaxed),
				.indirectLighting = mySettings.indirectLighting.load(std::memory_order_relaxed),
				.traceTriangles = mySettings.traceTriangles.load(std::memory_order_relaxed),
				.giResolution = giResolution != 0 ? giResolution : giQuality.resolution,
				.giRayBudget = giQuality.rayBudget,
				.giSurfaceCache = mySettings.giSurfaceCache.load(std::memory_order_relaxed),
				.giCacheWarmRayCount = giCacheWarmRayCount != 0 ? giCacheWarmRayCount : giQuality.cacheWarmRayCount,
				.giWorldGrid = mySettings.giWorldGrid.load(std::memory_order_relaxed),
				.giNearField = mySettings.giNearField.load(std::memory_order_relaxed),
				.giNearContact = mySettings.giNearContact.load(std::memory_order_relaxed),
				.giNearStride = mySettings.giNearStride.load(std::memory_order_relaxed),
				.giNearTemporal = mySettings.giNearTemporal.load(std::memory_order_relaxed),
				.giGather = mySettings.giGather.load(std::memory_order_relaxed),
				.giGatherStride = GatherStrideOf(mySettings.giGatherStride.load(std::memory_order_relaxed), giQuality),
				.lights = myLightData,
				.modelLightCount = std::min(mySceneLightData.size(), myLightData.size()),
				.captureLights = mySettings.captureLights.load(std::memory_order_relaxed),
				.shadows = mySettings.shadows.load(std::memory_order_relaxed),
				.tracedShadows = mySettings.tracedShadows.load(std::memory_order_relaxed),
				.tracedShadowsEverywhere = mySettings.tracedShadowsEverywhere.load(std::memory_order_relaxed),
				.tracedReflections = mySettings.tracedReflections.load(std::memory_order_relaxed),
				.tracedRefractions = mySettings.tracedRefractions.load(std::memory_order_relaxed),
				.reflectionStride = ReflectionStrideOf(mySettings.reflectionStride.load(std::memory_order_relaxed), myHardwareRayQueries.load(std::memory_order_relaxed)),
				.fragmentReflections = RayTracedOn(mySettings.fragmentReflections.load(std::memory_order_relaxed), myHardwareRayQueries.load(std::memory_order_relaxed)),
				.glassSurfaceCount = GlassSurfaceCountOf(mySettings.glassSurfaceCount.load(std::memory_order_relaxed), myHardwareRayQueries.load(std::memory_order_relaxed)),
				.reflectionMetalBounceCount = std::min<uint32_t>(mySettings.reflectionMetalBounceCount.load(std::memory_order_relaxed), SHADER_TYPES_METAL_BOUNCE_MOST),
				.refractionMetalBounceCount = std::min<uint32_t>(mySettings.refractionMetalBounceCount.load(std::memory_order_relaxed), SHADER_TYPES_METAL_BOUNCE_MOST),
				.glassReflections = mySettings.glassReflections.load(std::memory_order_relaxed),
				.solidTransmission = mySettings.solidTransmission.load(std::memory_order_relaxed),
				.caustics = mySettings.caustics.load(std::memory_order_relaxed),
				.exposure = exposures[0],
				.emissiveLights = mySettings.emissiveLights.load(std::memory_order_relaxed),
				.aerialPerspective = skyAir || fogOn,
				.skyAir = skyAir,
				.skyLighting = skyLighting,
				.skySun = skySun,
				.airLight = airLight,
				.airLightColor = airLightColor,
				.metersPerUnit = mySettings.metersPerUnit.load(std::memory_order_relaxed),
				.shaftLight = mySettings.lightShafts.load(std::memory_order_relaxed) ? airLightIndex : std::nullopt,
				.airLightIndex = airLightIndex,
				.fogVisibility = fogOn ? mySettings.fogVisibility.load(std::memory_order_relaxed) : 0.0F,
				.fogHeight = mySettings.fogHeight.load(std::memory_order_relaxed),
				.fogQuality = environment::FogQualityOf(mySettings.fogQuality.load(std::memory_order_relaxed), qualityLevel),
				.fogAlbedo = glm::vec3(
					mySettings.fogAlbedo[0].load(std::memory_order_relaxed), mySettings.fogAlbedo[1].load(std::memory_order_relaxed),
					mySettings.fogAlbedo[2].load(std::memory_order_relaxed)),
				.fogAnisotropy = mySettings.fogAnisotropy.load(std::memory_order_relaxed),
				.fogBankVisibility = fogOn && mySettings.fogBanks.load(std::memory_order_relaxed) ? mySettings.fogBankVisibility.load(std::memory_order_relaxed) : 0.0F,
				.fogBankHeight = mySettings.fogBankHeight.load(std::memory_order_relaxed),
				.fogBankCoverage = mySettings.fogBankCoverage.load(std::memory_order_relaxed),
				.fogBankSize = mySettings.fogBankSize.load(std::memory_order_relaxed),
				.fogBankDrift = glm::vec3(myFogBankDrift),
				.cloudCoverage = mySettings.clouds.load(std::memory_order_relaxed) ? mySettings.cloudCoverage.load(std::memory_order_relaxed) : 0.0F,
				.cloudBase = mySettings.cloudBase.load(std::memory_order_relaxed),
				.cloudThickness = mySettings.cloudThickness.load(std::memory_order_relaxed),
				.cloudVisibility = mySettings.cloudVisibility.load(std::memory_order_relaxed),
				.cloudDrift = myCloudDrift,
				.cloudRise = myCloudRise,
				.environmentVersion = myEnvironmentVersion.load(std::memory_order_relaxed),
				.cloudShape =
					glm::vec4(
						mySettings.cloudFormation.load(std::memory_order_relaxed),
						mySettings.cloudHeapSize.load(std::memory_order_relaxed),
						mySettings.cloudHeapHeight.load(std::memory_order_relaxed),
						mySettings.cloudIrregularity.load(std::memory_order_relaxed)),
				.cloudDetail =
					glm::vec4(
						mySettings.cloudBillows.load(std::memory_order_relaxed),
						mySettings.cloudBillowSize.load(std::memory_order_relaxed),
						mySettings.cloudDetail.load(std::memory_order_relaxed),
						mySettings.cloudSoftness.load(std::memory_order_relaxed)),
				.cloudQuality = environment::CloudQualityOf(mySettings.cloudQuality.load(std::memory_order_relaxed), qualityLevel),
				.cloudShadows = mySettings.cloudShadows.load(std::memory_order_relaxed),
				.sky = mySkyInstalled.load(std::memory_order_relaxed),
				.skyAerosols = mySkyAerosolsDrawn,
				.ocean = InternalOcean(),
				.oceanMaterialSlot = mySeaMaterialSlot,
				.oceanWaves = oceanWaves,
				.oceanWhitecapThreshold = sea.whitecapThreshold,
				.oceanFoamLives = sea.foamLives,
				.oceanBreakingSpeeds = sea.breakingSpeeds,
				.oceanShorterDivergence = sea.shorterDivergence,
				.oceanSlopeVariance = sea.variance,
				.oceanTime = myOceanTime,
				.oceanTimeStep = static_cast<float>(myOceanTimeStep),
				.oceanWater = OceanWater(),
				.oceanSeaLevel = mySettings.oceanSeaLevel.load(std::memory_order_relaxed),
				.cameras = std::move(shadowCameras),
				.sceneBounds = myModel ? myModel->GetDesc().bounds : Bounds3f{},
				.sceneFloor = myModel ? myModel->GetDesc().floor : 0.0F,
				.casterBounds = myModel ? myModel->GetFramedBounds() : Bounds3f{},
				.lookDistances = lookDistances,
				.exposureHistogram = &*myExposureHistogram,
				.graphicsQueue = target.graphicsQueue,
				.graphicsTimeline = target.graphicsTimeline,
				.prepareUi = target.prepareUi,
				.drawUi = target.drawUi,
				.uiBlurRects = target.uiBlurRects,
				.upscaling = myUpscaling,
				.lenses = lenses,
				.lensGhosts = lensGhosts,
				.executor = target.executor});
	}
};

Scene::Scene(RHI& rhi, Pipeline& pipeline, Views& views, RenderOutput& output)
	: myImpl(std::make_unique<Impl>(rhi, pipeline, views, output))
{}

Scene::~Scene() = default;

std::vector<DescriptorPoolSize> Scene::DescriptorPoolSizes()
{
	return gfx::DescriptorPoolSizes();
}

std::optional<std::string> Scene::LoadModels(
	const std::vector<std::string>& filePaths,
	std::atomic_uint8_t& progress,
	const mesh::ImportOptions& options,
	ModelArrangement arrangement,
	ModelGround ground,
	core::CancelledFn cancelled)
{
	return myImpl->LoadAndInstallModels(myImpl->myRHI, filePaths, progress, options, arrangement, ground, cancelled);
}

std::optional<std::string> Scene::LoadVariants(
	std::span<const std::string> filePaths,
	std::span<const std::optional<uint32_t>> variants,
	std::optional<size_t> scene,
	std::atomic_uint8_t& progress,
	ModelArrangement arrangement,
	ModelGround ground,
	core::CancelledFn cancelled)
{
	ENSURE(!filePaths.empty() && filePaths.size() == variants.size());

	auto optionsOf = [scene](std::optional<uint32_t> variant)
	{ return mesh::ImportOptions{.scene = scene, .variant = variant ? std::optional<size_t>(*variant) : std::nullopt}; };
	if (filePaths.size() == 1)
		return myImpl->LoadAndInstallModels(myImpl->myRHI, {filePaths.front()}, progress, optionsOf(variants.front()), arrangement, ground, cancelled);
	std::vector<mesh::ImportOptions> fileOptions;
	for (auto variant : variants)
		fileOptions.push_back(optionsOf(variant));
	return myImpl->LoadAndInstallModels(
		myImpl->myRHI, std::vector(filePaths.begin(), filePaths.end()), progress, {}, arrangement, ground, cancelled, fileOptions);
}

void Scene::LoadImage(std::string_view filePath, std::atomic_uint8_t& progress)
{
	myImpl->LoadAndInstallImage(myImpl->myRHI, filePath, progress);
}

void Scene::LoadEnvironment(std::optional<std::string> filePath, std::atomic_uint8_t& progress, core::CancelledFn cancelled)
{
	myImpl->LoadAndInstallEnvironment(myImpl->myRHI, std::move(filePath), progress, cancelled);
}

bool Scene::Prepare()
{
	return myImpl->Prepare();
}

void Scene::WatchShaders(bool watch) noexcept
{
	// (only where the sources are: a checkout's, not an install's precompiled sets)
	std::error_code error;
	myImpl->myWatchShaders = watch && std::filesystem::exists(myImpl->myShaderCompiles->includePath / "shaders.slang", error);
}

void Scene::KeepGraphicsPipelines(std::filesystem::path path)
{
	myImpl->myGraphicsPipelinesPath = std::move(path);
}

Scene::ShaderReloadStatus Scene::GetShaderReloadStatus() const
{
	std::scoped_lock lock(myImpl->myReloadStatusMutex);
	return myImpl->myReloadStatus;
}

void Scene::AddReloadedLayout(std::string name, ShaderLayout layout)
{
	ENSUREF(!myImpl->myShaderReload, "a layout added to the shader reload while one is compiling");
	myImpl->myAddedReloadLayouts.emplace_back(std::move(name), std::move(layout));
}

std::shared_ptr<const Scene::ReloadedShaders> Scene::GetReloadedShaders() const noexcept
{
	return myImpl->myReloadedShaders;
}

void Scene::FollowShaders(const Scene& source) noexcept
{
	// (from its next reload on: what it reloaded before this scene compiled its own was there already)
	auto reloaded = source.GetReloadedShaders();
	myImpl->myShaderSource = &source;
	myImpl->myFollowedGeneration = reloaded ? reloaded->generation : 0;
}

bool Scene::IsReady() const noexcept
{
	return myImpl->myReady.load(std::memory_order_acquire);
}

float Scene::GetShaderProgress() const noexcept
{
	return myImpl->ShaderProgress();
}

std::pair<uint32_t, uint32_t> Scene::GetPipelineProgress() const noexcept
{
	return {myImpl->myPipelinesCreated.load(std::memory_order_relaxed), myImpl->myPipelineCount.load(std::memory_order_relaxed)};
}

std::pair<uint32_t, uint32_t> Scene::GetGraphicsPipelineProgress() const noexcept
{
	// the renderer is made before the scene is ready (which IsReady acquires), and kept
	if (!IsReady())
		return {0, 0};
	return myImpl->myRenderer->GetGraphicsPipelineProgress();
}

void Scene::Resize()
{
	// before it is ready, Prepare makes what is sized after the output at its size then
	if (IsReady())
		myImpl->CreateOutputDependentObjects(myImpl->myRHI);
}

void Scene::BeginViewCapture(size_t view, RenderOutput& output)
{
	ENSUREF(IsReady(), "a view's capture before the scene is ready");
	auto extent = output.GetExtent();
	myImpl->myViewCapture = Views::Solo{.view = view, .extent = glm::uvec2(extent.width, extent.height)};
	myImpl->myCaptureOutput = &output;
	myImpl->myRenderer->SetCaptureOutput(&output);
	myImpl->CreateOutputDependentObjects(myImpl->myRHI);
}

void Scene::EndViewCapture()
{
	if (!myImpl->myViewCapture)
		return;
	myImpl->myViewCapture.reset();
	myImpl->myCaptureOutput = nullptr;
	myImpl->myRenderer->SetCaptureOutput(nullptr);
	myImpl->CreateOutputDependentObjects(myImpl->myRHI);
}

bool Scene::NeedsResize() const noexcept
{
	return IsReady() &&
		   (myImpl->UpscalingInEffect() != myImpl->myUpscaling || myImpl->EmitterStrideInEffect() != myImpl->myRenderer->GetEmitterStride() ||
			myImpl->OceanLightSideCountInEffect() != myImpl->myRenderer->GetOceanLightSideCount() ||
			myImpl->OceanLightQualityInEffect() != myImpl->myRenderer->GetOceanLightQuality());
}

void Scene::Update(QueueRecorder& graphics, uint32_t frameIndex)
{
	if (IsReady())
		myImpl->Update(graphics, frameIndex);
}

void Scene::Record(FrameQueues& queues, const FrameTarget& target)
{
	if (IsReady())
		myImpl->Record(queues, target);
	else
		myImpl->RecordLoadingFrame(queues.Graphics(), target);
}

Scene::Settings& Scene::GetSettings() noexcept { return myImpl->mySettings; }
core::ConcurrentAccess<Scene::AnimationState>& Scene::GetAnimation() noexcept { return myImpl->myAnimation; }
core::ConcurrentAccess<Scene::SceneState>& Scene::GetScenes() noexcept { return myImpl->myScenes; }
bool Scene::IsSkyInstalled() const noexcept { return myImpl->mySkyInstalled.load(std::memory_order_relaxed); }
bool Scene::IsSkyLighting() const noexcept { return myImpl->mySkyInstalled.load(std::memory_order_relaxed) && !myImpl->SkyReplaced(); }
bool Scene::HasRayQueries() const noexcept { return myImpl->myHardwareRayQueries.load(std::memory_order_relaxed); }
bool Scene::SupportsHardwareRayQueries() const noexcept { return myImpl->myRHI.GetPrimaryDevice().GetLimits().rayQuery; }
bool Scene::IsSwitchingRayQueries() const noexcept { return myImpl->mySwitchingRayQueries.load(std::memory_order_relaxed); }
bool Scene::TakeModelReload() noexcept { return myImpl->myModelReloadWanted.exchange(false, std::memory_order_acq_rel); }
std::optional<std::string> Scene::LoadModelAgain(std::atomic_uint8_t& progress, core::CancelledFn cancelled, std::optional<ModelGround> ground)
{
	return myImpl->LoadModelAgain(progress, cancelled, ground);
}

std::optional<std::string> Scene::SetGround(ModelGround ground, std::atomic_uint8_t& progress, core::CancelledFn cancelled)
{
	return myImpl->SetGround(ground, progress, cancelled);
}
const gi::Quality& Scene::GetGiQuality() const noexcept
{
	return gi::QualityOf(myImpl->mySettings.giQuality.load(std::memory_order_relaxed), GetQuality());
}

uint8_t Scene::GetQuality() const noexcept
{
	return myImpl->QualityInEffect();
}

Upscaling Scene::GetUpscaling() const noexcept
{
	return myImpl->UpscalingInEffect();
}

uint8_t Scene::GetFogQuality() const noexcept
{
	return environment::FogQualityOf(myImpl->mySettings.fogQuality.load(std::memory_order_relaxed), GetQuality());
}

uint8_t Scene::GetCloudQuality() const noexcept
{
	return environment::CloudQualityOf(myImpl->mySettings.cloudQuality.load(std::memory_order_relaxed), GetQuality());
}

uint8_t Scene::GetOceanLightQuality() const noexcept
{
	return myImpl->OceanLightQualityInEffect();
}

double Scene::GetOceanTime() const noexcept
{
	return myImpl->myOceanTimeShown.load(std::memory_order_relaxed);
}

uint32_t Scene::GetGiResolution() const noexcept
{
	uint32_t resolution = myImpl->mySettings.giResolution.load(std::memory_order_relaxed);
	return resolution != 0 ? resolution : GetGiQuality().resolution;
}

uint32_t Scene::GetGiCacheWarmRayCount() const noexcept
{
	uint32_t count = myImpl->mySettings.giCacheWarmRayCount.load(std::memory_order_relaxed);
	return count != 0 ? count : GetGiQuality().cacheWarmRayCount;
}

uint32_t Scene::GetGatherStride() const noexcept
{
	return GatherStrideOf(myImpl->mySettings.giGatherStride.load(std::memory_order_relaxed), GetGiQuality());
}

uint32_t Scene::GetReflectionStride() const noexcept
{
	return ReflectionStrideOf(myImpl->mySettings.reflectionStride.load(std::memory_order_relaxed), HasRayQueries());
}
bool Scene::GetFragmentReflections() const noexcept
{
	return RayTracedOn(myImpl->mySettings.fragmentReflections.load(std::memory_order_relaxed), HasRayQueries());
}
bool Scene::GetTracedRefractions() const noexcept
{
	return myImpl->mySettings.tracedRefractions.load(std::memory_order_relaxed);
}
bool Scene::GetCaustics() const noexcept { return myImpl->mySettings.caustics.load(std::memory_order_relaxed); }
uint32_t Scene::GetGlassSurfaceCount() const noexcept
{
	return GlassSurfaceCountOf(myImpl->mySettings.glassSurfaceCount.load(std::memory_order_relaxed), HasRayQueries());
}
core::ConcurrentAccess<std::string>& Scene::GetEnvironmentName() noexcept { return myImpl->myEnvironmentName; }
core::ConcurrentAccess<std::string>& Scene::GetEnvironmentPath() noexcept { return myImpl->myEnvironmentPath; }
core::ConcurrentAccess<std::vector<Scene::DominantLightInfo>>& Scene::GetEnvironmentLightInfo() noexcept { return myImpl->myEnvironmentLightInfo; }
core::ConcurrentAccess<std::vector<float>>& Scene::GetLightSizes() noexcept { return myImpl->myLightSizes; }
camera::Exposure Scene::GetViewExposure(size_t view) const noexcept { return myImpl->ChosenExposure(view); }

camera::ExposureLimits Scene::GetExposureLimits(size_t view) const noexcept { return myImpl->LensLimits(view); }

float Scene::GetFocusDistance(size_t view) const noexcept
{
	return myImpl->myFocusUsed[std::min<size_t>(view, SHADER_TYPES_SPLIT_VIEW_COUNT - 1)].load(std::memory_order_relaxed);
}
uint64_t Scene::GetTransientMemory() const noexcept { return myImpl->myTransientMemory.load(std::memory_order_relaxed); }
uint64_t Scene::GetUnaliasedTransientMemory() const noexcept { return myImpl->myUnaliasedTransientMemory.load(std::memory_order_relaxed); }
const Renderer& Scene::GetRenderer() const noexcept { return *myImpl->myRenderer; }

bool Scene::HasPendingInstalls() const noexcept
{
	return myImpl->myPendingInstallCount.load(std::memory_order_acquire) != 0;
}

void Scene::RestartSequences()
{
	if (myImpl->myRenderer)
		myImpl->myRenderer->RestartSequences();
	myImpl->myLensFrame = 0;
	// and what plays starts over (a paused one stays where it is): with a fixed step a frame
	// (SPEEDO_ANIMATION_FRAME_SECONDS) what moves is then where it was in every run, however many frames the load and
	// the shaders' compile took
	auto animation = myImpl->myAnimation.Write();
	auto& state = animation.Get();
	if (state.playing)
	{
		state.time = 0.0;
		state.previous.reset();
		state.fade = AnimationState::kCrossfade;
	}
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
