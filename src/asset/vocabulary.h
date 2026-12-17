#pragma once

#include <cstdint>

// what a model file says of how its geometry is drawn and its textures sampled, in asset's own words: gfx converts them to
// rhi's (gfx/asset.h). their values are rhi's, which the model caches hold
namespace asset
{

enum class PrimitiveTopology : uint8_t
{
	kTriangleList,
	kLineList,
	kPointList,
};

enum class Filter : uint8_t
{
	kNearest,
	kLinear,
};

enum class AddressMode : uint8_t
{
	kRepeat,
	kMirroredRepeat,
	kClampToEdge,
	kClampToBorder,
};

struct SamplerDesc
{
	Filter magFilter = Filter::kLinear;
	Filter minFilter = Filter::kLinear;
	Filter mipmapFilter = Filter::kLinear;
	AddressMode addressModeU = AddressMode::kRepeat;
	AddressMode addressModeV = AddressMode::kRepeat;
	AddressMode addressModeW = AddressMode::kRepeat;
	float mipLodBias = 0.0F;
	float maxAnisotropy = 1.0F; // anisotropic filtering if above 1
	float minLod = 0.0F;
	float maxLod = 1000.0F;

	[[nodiscard]] bool operator==(const SamplerDesc&) const = default; // by field: it has padding
};

} // namespace asset
