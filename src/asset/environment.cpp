#include <asset/environment.h>
#include <asset/importversions.h>

#include <core/file.h>
#include <core/math.h>
#include <core/profiling.h>

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <memory>

// their implementations in asset/libraries.cpp
#include <stb_image.h>
#include <stb_image_resize2.h>

namespace asset::environment
{

std::expected<Panorama, std::string> Import(const std::filesystem::path& path, uint32_t maxWidth)
{
	auto file = core::file::Map(path);
	if (!file)
		return std::unexpected(std::format("{}: can't read the panorama: {}", path.string(), file.error().message()));
	return Import(std::span<const std::byte>(file->data(), file->size()), path.string(), maxWidth);
}

std::expected<Panorama, std::string> Import(std::span<const std::byte> data, std::string_view name, uint32_t maxWidth)
{
	ZoneScopedN("asset::environment::Import");

	int width = 0;
	int height = 0;
	int channelCount = 0;
	const auto* bytes = reinterpret_cast<const stbi_uc*>(data.data());
	const int byteCount = static_cast<int>(data.size());
	std::unique_ptr<float, decltype(&stbi_image_free)> hdrPixels(nullptr, &stbi_image_free);
	std::vector<float> ldrPixels;
	const float* pixels = nullptr;
	if (stbi_is_hdr_from_memory(bytes, byteCount) != 0)
	{
		hdrPixels.reset(stbi_loadf_from_memory(bytes, byteCount, &width, &height, &channelCount, 3));
		pixels = hdrPixels.get();
	}
	else if (std::unique_ptr<stbi_uc, decltype(&stbi_image_free)> levels(
				 stbi_load_from_memory(bytes, byteCount, &width, &height, &channelCount, 3), &stbi_image_free);
			 levels)
	{
		// an 8 bit panorama's levels made linear as stb_image's stbi_loadf would (gamma 2.2), with core's pow rather than
		// the platform's it calls (see core/math.h)
		ldrPixels.resize(static_cast<size_t>(width) * height * 3);
		for (size_t valueIt = 0; valueIt < ldrPixels.size(); valueIt++)
			ldrPixels[valueIt] = core::Pow(static_cast<float>(levels.get()[valueIt]) / 255.0F, 2.2F);
		pixels = ldrPixels.data();
	}
	if (pixels == nullptr)
		return std::unexpected(std::format("{}: can't read the panorama: {}", name, stbi_failure_reason()));
	if (width != 2 * height)
		return std::unexpected(std::format("{}: a panorama is twice as wide as high, not {}x{}", name, width, height));

	Panorama panorama{.width = static_cast<uint32_t>(width), .height = static_cast<uint32_t>(height)};
	if (panorama.width > maxWidth || panorama.width < kMinWidth)
	{
		panorama.width = std::clamp(panorama.width, kMinWidth, std::max(maxWidth, kMinWidth));
		panorama.height = panorama.width / 2;
		panorama.rgb.resize(static_cast<size_t>(panorama.width) * panorama.height * 3);
		if (stbir_resize_float_linear(
				pixels, width, height, 0, panorama.rgb.data(), static_cast<int>(panorama.width), static_cast<int>(panorama.height), 0,
				STBIR_RGB) == nullptr)
			return std::unexpected(std::format("{}: can't scale the panorama", name));
	}
	else
	{
		panorama.rgb.assign(pixels, pixels + (static_cast<size_t>(width) * height * 3));
	}

	// infinities (some files have them for the sun) and negatives would spread through the filtering
	for (auto& value : panorama.rgb)
		value = std::isfinite(value) ? std::clamp(value, 0.0F, 65504.0F) : 0.0F;

	return panorama;
}

std::string ImportVersion()
{
	// bump panorama when Import changes what it produces
	return std::format("stb-{}|panorama-v1", kStbVersion);
}

Panorama Uniform(const glm::vec3& color)
{
	Panorama panorama{.width = kMinWidth, .height = kMinWidth / 2};
	panorama.rgb.resize(static_cast<size_t>(panorama.width) * panorama.height * 3);
	for (size_t texelIt = 0; texelIt < static_cast<size_t>(panorama.width) * panorama.height; texelIt++)
		for (glm::length_t channelIt = 0; channelIt < 3; channelIt++)
			panorama.rgb[(texelIt * 3) + channelIt] = std::clamp(color[channelIt], 0.0F, 65504.0F);
	return panorama;
}

std::optional<glm::vec3> ParseUniform(std::string_view name)
{
	constexpr std::string_view kPrefix = "uniform:";
	if (!name.starts_with(kPrefix))
		return std::nullopt;
	name.remove_prefix(kPrefix.size());
	glm::vec3 color{0.0F};
	for (glm::length_t channelIt = 0; channelIt < 3; channelIt++)
	{
		auto end = name.find(',');
		std::string field(name.substr(0, end));
		char* last = nullptr;
		float value = std::strtof(field.c_str(), &last);
		if (field.empty() || last != field.c_str() + field.size() || !std::isfinite(value) || value < 0.0F)
			return std::nullopt;
		color[channelIt] = value;
		if (channelIt < 2)
		{
			if (end == std::string_view::npos)
				return std::nullopt;
			name.remove_prefix(end + 1);
		}
		else if (end != std::string_view::npos)
		{
			return std::nullopt;
		}
	}
	return color;
}

std::string UniformName(const glm::vec3& color)
{
	return std::format("uniform:{},{},{}", color.x, color.y, color.z);
}

} // namespace asset::environment
