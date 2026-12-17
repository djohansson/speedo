#pragma once

#include <asset/environment.h>
#include <asset/gltfimport.h>
#include <asset/imageimport.h>
#include <asset/meshimport.h>
#include <asset/objimport.h>
#include <asset/sceneanimation.h>
#include <asset/scenecamera.h>
#include <asset/scenelight.h>
#include <asset/textureref.h>
#include <asset/vocabulary.h>

#include <rhi/vocabulary.h>

#include <utility>

// what gfx takes of asset (the importers and what they make: meshes, materials, nodes, animations, lights, cameras,
// images and the environment's panorama) by gfx's own names, and asset's vocabulary as rhi's
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

namespace mesh = ::asset::mesh;
namespace gltf = ::asset::gltf;
namespace obj = ::asset::obj;
namespace image = ::asset::image;

// the panorama's import, beside what gfx makes of it (gfx/environment.h)
namespace environment
{
using ::asset::environment::Import;
using ::asset::environment::ImportVersion;
using ::asset::environment::kMaxFileWidth;
using ::asset::environment::kMinWidth;
using ::asset::environment::Panorama;
using ::asset::environment::ParseUniform;
using ::asset::environment::Uniform;
using ::asset::environment::UniformName;
} // namespace environment

using ::asset::ApplyCameraPointers;
using ::asset::ApplyLightPointers;
using ::asset::CameraProperty;
using ::asset::EvaluateNodes;
using ::asset::EvaluatePointers;
using ::asset::EvaluateWeights;
using ::asset::LightProperty;
using ::asset::MaterialProperty;
using ::asset::MaterialTexture;
using ::asset::MaterialTextureRef;
using ::asset::NodeVisibility;
using ::asset::PropertyComponents;
using ::asset::RestJoints;
using ::asset::SceneAnimation;
using ::asset::SceneAnimationChannel;
using ::asset::SceneAnimationData;
using ::asset::SceneCamera;
using ::asset::SceneInstanceLink;
using ::asset::SceneLight;
using ::asset::SceneLightLink;
using ::asset::SceneMatrix;
using ::asset::SceneMorph;
using ::asset::SceneNode;
using ::asset::ScenePlacement;
using ::asset::ScenePointerTarget;
using ::asset::ScenePose;
using ::asset::SceneSkin;
using ::asset::SkinPosition;
using ::asset::TextureRef;
using ::asset::TextureTransform;
using ::asset::WriteCameras;
using ::asset::WriteJoints;
using ::asset::WriteLights;

// asset's vocabulary as rhi's, whose values it has
static_assert(
	std::to_underlying(asset::PrimitiveTopology::kTriangleList) == std::to_underlying(rhi::PrimitiveTopology::kTriangleList));
static_assert(std::to_underlying(asset::PrimitiveTopology::kLineList) == std::to_underlying(rhi::PrimitiveTopology::kLineList));
static_assert(
	std::to_underlying(asset::PrimitiveTopology::kPointList) == std::to_underlying(rhi::PrimitiveTopology::kPointList));
static_assert(std::to_underlying(asset::Filter::kNearest) == std::to_underlying(rhi::Filter::kNearest));
static_assert(std::to_underlying(asset::Filter::kLinear) == std::to_underlying(rhi::Filter::kLinear));
static_assert(std::to_underlying(asset::AddressMode::kRepeat) == std::to_underlying(rhi::AddressMode::kRepeat));
static_assert(std::to_underlying(asset::AddressMode::kMirroredRepeat) == std::to_underlying(rhi::AddressMode::kMirroredRepeat));
static_assert(std::to_underlying(asset::AddressMode::kClampToEdge) == std::to_underlying(rhi::AddressMode::kClampToEdge));
static_assert(std::to_underlying(asset::AddressMode::kClampToBorder) == std::to_underlying(rhi::AddressMode::kClampToBorder));

[[nodiscard]] constexpr rhi::PrimitiveTopology ToRhi(asset::PrimitiveTopology topology) noexcept
{
	return static_cast<rhi::PrimitiveTopology>(topology);
}

[[nodiscard]] constexpr rhi::Filter ToRhi(asset::Filter filter) noexcept
{
	return static_cast<rhi::Filter>(filter);
}

[[nodiscard]] constexpr rhi::AddressMode ToRhi(asset::AddressMode mode) noexcept
{
	return static_cast<rhi::AddressMode>(mode);
}

[[nodiscard]] constexpr rhi::SamplerDesc ToRhi(const asset::SamplerDesc& desc) noexcept
{
	return {
		.magFilter = ToRhi(desc.magFilter),
		.minFilter = ToRhi(desc.minFilter),
		.mipmapFilter = ToRhi(desc.mipmapFilter),
		.addressModeU = ToRhi(desc.addressModeU),
		.addressModeV = ToRhi(desc.addressModeV),
		.addressModeW = ToRhi(desc.addressModeW),
		.mipLodBias = desc.mipLodBias,
		.maxAnisotropy = desc.maxAnisotropy,
		.minLod = desc.minLod,
		.maxLod = desc.maxLod,
	};
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
