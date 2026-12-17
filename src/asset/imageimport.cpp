#include <asset/imageimport.h>
#include <asset/importversions.h>

#include <core/file.h>
#include <core/taskexecutor.h>
#include <core/profiling.h>

#include <algorithm>
#include <bit>
#include <cctype>
#include <cmath>
#include <cstring>
#include <format>
#include <iterator>
#include <memory>
#include <utility>

#include <glm/glm.hpp>
#include <ktx.h>
#include <webp/decode.h>
#include <webp/demux.h>

// their implementations in asset/libraries.cpp
#include <stb_dxt.h>
#include <stb_image.h>
#include <stb_image_resize2.h>

//NOLINTBEGIN(readability-magic-numbers)

namespace asset::image
{

namespace detail
{

constexpr uint32_t kBlockDim = 4;
constexpr uint32_t kRgba = 4;

[[nodiscard]] constexpr uint32_t BlockCount(uint32_t extent) noexcept { return (extent + kBlockDim - 1) / kBlockDim; }

[[nodiscard]] Format FormatOf(Usage usage, bool alpha) noexcept
{
	switch (usage)
	{
	case Usage::kNormal:
	case Usage::kBump:
	case Usage::kMetallicRoughness: return Format::kBC5;
	case Usage::kMask:
	case Usage::kOcclusion:
	case Usage::kAlpha: return Format::kBC4;
	default: return alpha ? Format::kBC3 : Format::kBC1;
	}
}

// compresses rgba pixels to blocks of format, row by row (bc4 from r, bc5 from r and g). pixels outside the image (in
// the blocks along the right and bottom edges when the extent isn't a multiple of 4) repeat the last row and column. the
// rows are spread over executor's threads if there is one (std::execution::par did nothing: libc++ runs it serially)
[[nodiscard]] bool CompressLevel(
	const uint8_t* src,
	uint32_t width,
	uint32_t height,
	Format format,
	std::byte* dst,
	core::TaskExecutor* executor,
	core::CancelledFn cancelled)
{
	ZoneScopedN("image::CompressLevel");

	auto blockColCount = BlockCount(width);
	auto blockRowCount = BlockCount(height);
	auto blockSize = BlockSize(format);

	std::atomic_bool stopped = false;
	auto compressRow = [&](size_t blockRowIndex)
	{
		auto blockRowIt = static_cast<uint32_t>(blockRowIndex);
		if (stopped.load(std::memory_order_relaxed))
			return;

		if (cancelled())
		{
			stopped = true;
			return;
		}

		std::array<uint8_t, kBlockDim * kBlockDim * kRgba> block;
		std::array<uint8_t, kBlockDim * kBlockDim * 2> channels;
		for (uint32_t blockColIt = 0; blockColIt < blockColCount; blockColIt++)
		{
			for (uint32_t y = 0; y < kBlockDim; y++)
			{
				auto row = std::min((blockRowIt * kBlockDim) + y, height - 1);
				for (uint32_t x = 0; x < kBlockDim; x++)
				{
					auto col = std::min((blockColIt * kBlockDim) + x, width - 1);
					std::copy_n(&src[((static_cast<size_t>(row) * width) + col) * kRgba], kRgba, &block[((y * kBlockDim) + x) * kRgba]);
				}
			}

			auto* out = reinterpret_cast<unsigned char*>(
				dst + ((static_cast<size_t>(blockRowIt) * blockColCount) + blockColIt) * blockSize);
			switch (format)
			{
			case Format::kBC1:
			case Format::kBC3:
				stb_compress_dxt_block(out, block.data(), format == Format::kBC3 ? 1 : 0, STB_DXT_HIGHQUAL);
				break;
			case Format::kBC4:
				for (uint32_t pixelIt = 0; pixelIt < kBlockDim * kBlockDim; pixelIt++)
					channels[pixelIt] = block[pixelIt * kRgba];
				stb_compress_bc4_block(out, channels.data());
				break;
			case Format::kBC5:
				for (uint32_t pixelIt = 0; pixelIt < kBlockDim * kBlockDim; pixelIt++)
				{
					channels[pixelIt * 2] = block[pixelIt * kRgba];
					channels[(pixelIt * 2) + 1] = block[(pixelIt * kRgba) + 1];
				}
				stb_compress_bc5_block(out, channels.data());
				break;
			case Format::kBC7: // only from KTX2 files (see ImportKtx2), never compressed here
				break;
			}
		}
	};

	if (executor != nullptr && blockRowCount > 1)
		executor->ForEach(blockRowCount, compressRow);
	else
		for (uint32_t blockRowIt = 0; blockRowIt < blockRowCount; blockRowIt++)
			compressRow(blockRowIt);

	return !stopped;
}

[[nodiscard]] uint8_t Encode(float value) noexcept // [-1, 1] to [0, 255]
{
	return static_cast<uint8_t>(std::lround(std::clamp((value * 0.5F) + 0.5F, 0.0F, 1.0F) * 255.0F));
}

[[nodiscard]] float DecodeSigned(uint8_t value) noexcept // [0, 255] to [-1, 1]
{
	return (static_cast<float>(value) / 255.0F * 2.0F) - 1.0F;
}

void EncodeNormal(float x, float y, float z, uint8_t* rgba) noexcept
{
	auto length = std::sqrt((x * x) + (y * y) + (z * z));
	if (!(length > 0.0F))
	{
		x = y = 0.0F;
		z = length = 1.0F;
	}
	rgba[0] = Encode(x / length);
	rgba[1] = Encode(y / length);
	rgba[2] = Encode(z / length);
	rgba[3] = 255;
}

// normal maps are bluish (z mostly up) with x and y around 0 (0.5 encoded). a height map is grey, so it can't be both.
[[nodiscard]] bool IsNormalMap(const uint8_t* rgba, size_t pixelCount, uint32_t channelCount) noexcept
{
	if (channelCount < 3 || pixelCount == 0)
		return false;

	glm::dvec3 mean(0.0);
	for (size_t pixelIt = 0; pixelIt < pixelCount; pixelIt++)
		mean += glm::dvec3(rgba[pixelIt * kRgba], rgba[(pixelIt * kRgba) + 1], rgba[(pixelIt * kRgba) + 2]);
	mean /= 255.0 * static_cast<double>(pixelCount);

	return mean.z > 0.6 && std::abs(mean.x - 0.5) < 0.15 && std::abs(mean.y - 0.5) < 0.15;
}

// scales every pixel's normal back to unit length
void RenormalizeLevel(std::vector<uint8_t>& rgba) noexcept
{
	for (size_t i = 0; i + 3 < rgba.size(); i += kRgba)
		EncodeNormal(DecodeSigned(rgba[i]), DecodeSigned(rgba[i + 1]), DecodeSigned(rgba[i + 2]), &rgba[i]);
}

// the 4 colors of a bc1 color block, as rgba. three colors and transparent black if fourColors is false.
void DecodeColors(std::span<const std::byte, 4> endpoints, bool fourColors, std::array<std::array<uint8_t, 4>, 4>& colorsOut)
{
	std::array<uint16_t, 2> c{};
	std::memcpy(c.data(), endpoints.data(), sizeof(c)); // little endian, as is everything we run on
	for (size_t i = 0; i < 2; i++)
	{
		auto r = (c[i] >> 11) & 31U;
		auto g = (c[i] >> 5) & 63U;
		auto b = c[i] & 31U;
		colorsOut[i] = {
			static_cast<uint8_t>((r << 3) | (r >> 2)),
			static_cast<uint8_t>((g << 2) | (g >> 4)),
			static_cast<uint8_t>((b << 3) | (b >> 2)),
			255};
	}

	for (size_t ch = 0; ch < 3; ch++)
	{
		if (fourColors)
		{
			colorsOut[2][ch] = static_cast<uint8_t>(((2 * colorsOut[0][ch]) + colorsOut[1][ch] + 1) / 3);
			colorsOut[3][ch] = static_cast<uint8_t>((colorsOut[0][ch] + (2 * colorsOut[1][ch]) + 1) / 3);
		}
		else
		{
			colorsOut[2][ch] = static_cast<uint8_t>((colorsOut[0][ch] + colorsOut[1][ch]) / 2);
			colorsOut[3][ch] = 0;
		}
	}
	colorsOut[2][3] = 255;
	colorsOut[3][3] = fourColors ? 255 : 0;
}

// the 16 values of an 8 byte bc3 alpha / bc4 / bc5 channel block
[[nodiscard]] std::array<uint8_t, 16> DecodeChannel(std::span<const std::byte> block) noexcept
{
	std::array<uint8_t, 8> values{};
	values[0] = static_cast<uint8_t>(block[0]);
	values[1] = static_cast<uint8_t>(block[1]);
	if (values[0] > values[1])
	{
		for (uint32_t i = 1; i < 7; i++)
			values[i + 1] = static_cast<uint8_t>((((7 - i) * values[0]) + (i * values[1]) + 3) / 7);
	}
	else
	{
		for (uint32_t i = 1; i < 5; i++)
			values[i + 1] = static_cast<uint8_t>((((5 - i) * values[0]) + (i * values[1]) + 2) / 5);
		values[6] = 0;
		values[7] = 255;
	}

	uint64_t indices = 0;
	std::memcpy(&indices, block.data() + 2, 6);

	std::array<uint8_t, 16> out{};
	for (uint32_t pixelIt = 0; pixelIt < 16; pixelIt++)
		out[pixelIt] = values[(indices >> (3 * pixelIt)) & 7U];
	return out;
}

} // namespace detail

// a file's pixels as rgba8, with its channel count (see Decode)
// an image's pixels as rgba8, with its channel count (see Decode), from its bytes: told apart by their signature
[[nodiscard]] static std::expected<Pixels, std::string> DecodeRgba8(std::span<const std::byte> data, std::string_view name)
{
	const auto* bytes = reinterpret_cast<const uint8_t*>(data.data());
	auto startsWith = [&data, bytes](std::span<const uint8_t> signature, size_t offset = 0)
	{ return data.size() >= offset + signature.size() && std::equal(signature.begin(), signature.end(), bytes + offset); };
	static constexpr std::array<uint8_t, 12> kKtx2{0xab, 'K', 'T', 'X', ' ', '2', '0', 0xbb, '\r', '\n', 0x1a, '\n'};
	static constexpr std::array<uint8_t, 4> kRiff{'R', 'I', 'F', 'F'};
	static constexpr std::array<uint8_t, 4> kWebp{'W', 'E', 'B', 'P'};

	if (startsWith(kRiff) && startsWith(kWebp, 8))
	{
		WebPBitstreamFeatures features{};
		if (WebPGetFeatures(bytes, data.size(), &features) != VP8_STATUS_OK)
			return std::unexpected(std::format("failed to decode {}: not a WebP image", name));
		// an animation: its first frame
		if (features.has_animation != 0)
		{
			WebPAnimDecoderOptions options{};
			WebPAnimDecoderOptionsInit(&options);
			options.color_mode = MODE_RGBA;
			WebPData webpData{.bytes = bytes, .size = data.size()};
			std::unique_ptr<WebPAnimDecoder, decltype(&WebPAnimDecoderDelete)> decoder(
				WebPAnimDecoderNew(&webpData, &options), &WebPAnimDecoderDelete);
			WebPAnimInfo info{};
			uint8_t* frame = nullptr;
			int timestamp = 0;
			if (!decoder || WebPAnimDecoderGetInfo(decoder.get(), &info) == 0 ||
				WebPAnimDecoderGetNext(decoder.get(), &frame, &timestamp) == 0)
				return std::unexpected(std::format("failed to decode {}: its first animation frame doesn't decode", name));
			Pixels pixels{.width = info.canvas_width, .height = info.canvas_height, .channelCount = 4};
			pixels.rgba.assign(frame, frame + (static_cast<size_t>(info.canvas_width) * info.canvas_height * 4));
			return pixels;
		}

		int width = 0;
		int height = 0;
		std::unique_ptr<uint8_t, decltype(&WebPFree)> rgba(WebPDecodeRGBA(bytes, data.size(), &width, &height), &WebPFree);
		if (!rgba)
			return std::unexpected(std::format("failed to decode {}: WebPDecodeRGBA failed", name));
		Pixels pixels{
			.width = static_cast<uint32_t>(width),
			.height = static_cast<uint32_t>(height),
			.channelCount = features.has_alpha != 0 ? 4U : 3U};
		pixels.rgba.assign(rgba.get(), rgba.get() + (static_cast<size_t>(width) * height * 4));
		return pixels;
	}

	if (startsWith(kKtx2))
	{
		ktxTexture2* texture = nullptr;
		if (auto result = ktxTexture2_CreateFromMemory(bytes, data.size(), KTX_TEXTURE_CREATE_LOAD_IMAGE_DATA_BIT, &texture);
			result != KTX_SUCCESS)
			return std::unexpected(std::format("failed to decode {}: {}", name, ktxErrorString(result)));
		std::unique_ptr<ktxTexture2, void (*)(ktxTexture2*)> owner(texture, [](ktxTexture2* t) { ktxTexture2_Destroy(t); });

		if (ktxTexture2_NeedsTranscoding(texture))
			if (auto result = ktxTexture2_TranscodeBasis(texture, KTX_TTF_RGBA32, 0); result != KTX_SUCCESS)
				return std::unexpected(std::format("failed to transcode {}: {}", name, ktxErrorString(result)));

		// VK_FORMAT_R8G8B8A8_UNORM, _SRGB, VK_FORMAT_R8G8B8_UNORM, _SRGB
		constexpr uint32_t kRgba8Unorm = 37;
		constexpr uint32_t kRgba8Srgb = 43;
		constexpr uint32_t kRgb8Unorm = 23;
		constexpr uint32_t kRgb8Srgb = 29;
		auto format = texture->vkFormat;
		uint32_t sourceChannels = format == kRgba8Unorm || format == kRgba8Srgb ? 4 : format == kRgb8Unorm || format == kRgb8Srgb ? 3 : 0;
		if (sourceChannels == 0)
			return std::unexpected(std::format("failed to decode {}: KTX2 format {} isn't supported", name, format));

		ktx_size_t offset = 0;
		ktxTexture_GetImageOffset(ktxTexture(texture), 0, 0, 0, &offset);
		const auto* data = ktxTexture_GetData(ktxTexture(texture)) + offset;
		Pixels pixels{.width = texture->baseWidth, .height = texture->baseHeight, .channelCount = sourceChannels};
		auto pixelCount = static_cast<size_t>(pixels.width) * pixels.height;
		pixels.rgba.resize(pixelCount * 4);
		for (size_t pixelIt = 0; pixelIt < pixelCount; pixelIt++)
		{
			std::copy_n(&data[pixelIt * sourceChannels], sourceChannels, &pixels.rgba[pixelIt * 4]);
			if (sourceChannels == 3)
				pixels.rgba[(pixelIt * 4) + 3] = 255;
		}
		return pixels;
	}

	int width = 0;
	int height = 0;
	int channelCount = 0;
	std::unique_ptr<stbi_uc, decltype(&stbi_image_free)> decoded(
		stbi_load_from_memory(bytes, static_cast<int>(data.size()), &width, &height, &channelCount, STBI_rgb_alpha), &stbi_image_free);
	if (!decoded)
		return std::unexpected(std::format("failed to decode {}: {}", name, stbi_failure_reason()));

	Pixels pixels{
		.width = static_cast<uint32_t>(width),
		.height = static_cast<uint32_t>(height),
		.channelCount = static_cast<uint32_t>(channelCount)};
	pixels.rgba.assign(decoded.get(), decoded.get() + (static_cast<size_t>(width) * height * 4));
	return pixels;
}

// a file's bytes (mapped), or an error message
[[nodiscard]] static std::expected<core::file::MappedFile, std::string> ReadFile(const std::filesystem::path& path)
{
	auto file = core::file::Map(path);
	if (!file)
		return std::unexpected(std::format("failed to open {}: {}", path.string(), file.error().message()));
	return std::move(*file);
}

std::expected<Pixels, std::string> Decode(const std::filesystem::path& path, const Options& options)
{
	auto bytes = ReadFile(path);
	if (!bytes)
		return std::unexpected(bytes.error());
	return Decode(std::span<const std::byte>(bytes->data(), bytes->size()), path.string(), options);
}

std::expected<Pixels, std::string> Decode(std::span<const std::byte> data, std::string_view name, const Options& options)
{
	using namespace detail;

	ZoneScopedN("image::Decode");

	// rgba8 pixels of the first image (level 0, layer 0, face 0): WebP with libwebp, KTX2 with libktx (Basis Universal
	// transcoded to rgba8, or an uncompressed rgba8 or rgb8 format), anything else with stb_image
	auto decoded = DecodeRgba8(data, name);
	if (!decoded)
		return std::unexpected(decoded.error());

	Pixels pixels = std::move(*decoded);
	auto width = static_cast<int>(pixels.width);
	auto height = static_cast<int>(pixels.height);
	auto channelCount = pixels.channelCount;
	auto pixelCount = static_cast<size_t>(pixels.width) * pixels.height;

	auto& rgba = pixels.rgba;

	bool alpha = false;
	if (channelCount == 2 || channelCount == 4)
		for (size_t pixelIt = 0; pixelIt < pixelCount && !alpha; pixelIt++)
			alpha = rgba[(pixelIt * kRgba) + 3] != 255;

	switch (options.usage)
	{
	case Usage::kColor:
	case Usage::kLinear:
		pixels.alpha = alpha;
		break;

	case Usage::kMask:
		for (size_t i = 0; i < rgba.size(); i += kRgba)
		{
			auto value = alpha ? rgba[i + 3]
							   : static_cast<uint8_t>(std::lround((0.299 * rgba[i]) + (0.587 * rgba[i + 1]) + (0.114 * rgba[i + 2])));
			rgba[i] = rgba[i + 1] = rgba[i + 2] = value;
			rgba[i + 3] = 255;
		}
		break;

	case Usage::kOcclusion:
		for (size_t i = 0; i < rgba.size(); i += kRgba)
		{
			rgba[i + 1] = rgba[i + 2] = rgba[i];
			rgba[i + 3] = 255;
		}
		break;

	case Usage::kAlpha:
		for (size_t i = 0; i < rgba.size(); i += kRgba)
		{
			rgba[i] = rgba[i + 1] = rgba[i + 2] = rgba[i + 3];
			rgba[i + 3] = 255;
		}
		break;

	case Usage::kMetallicRoughness:
		for (size_t i = 0; i < rgba.size(); i += kRgba)
		{
			rgba[i] = rgba[i + 1];
			rgba[i + 1] = rgba[i + 2];
			rgba[i + 2] = 0;
			rgba[i + 3] = 255;
		}
		break;

	case Usage::kNormal:
	case Usage::kBump:
		if (options.usage == Usage::kNormal || IsNormalMap(rgba.data(), pixelCount, pixels.channelCount))
		{
			// +y up to +y down the image
			for (size_t i = 0; i < rgba.size(); i += kRgba)
				EncodeNormal(DecodeSigned(rgba[i]), -DecodeSigned(rgba[i + 1]), DecodeSigned(rgba[i + 2]), &rgba[i]);
		}
		else
		{
			pixels.fromHeight = true;

			// the luminance as height, and its slope (central differences, wrapping around since textures tile) as the
			// normal: n = (-dh/du, -dh/dv, 1), with u and v in widths of the image. bumpScale is the full range's depth
			// in 1/64ths of the width.
			std::vector<float> heights(pixelCount);
			for (size_t pixelIt = 0; pixelIt < pixelCount; pixelIt++)
			{
				const auto* p = &rgba[pixelIt * kRgba];
				heights[pixelIt] = static_cast<float>((0.299 * p[0]) + (0.587 * p[1]) + (0.114 * p[2])) / 255.0F;
			}

			auto scale = options.bumpScale * static_cast<float>(width) / 64.0F;
			auto at = [&heights, width, height](int x, int y)
			{
				return heights[(static_cast<size_t>((y + height) % height) * width) + ((x + width) % width)];
			};
			for (int y = 0; y < height; y++)
			{
				for (int x = 0; x < width; x++)
				{
					auto dx = (at(x + 1, y) - at(x - 1, y)) * 0.5F;
					auto dy = (at(x, y + 1) - at(x, y - 1)) * 0.5F;
					EncodeNormal(-dx * scale, -dy * scale, 1.0F, &rgba[((static_cast<size_t>(y) * width) + x) * kRgba]);
				}
			}
		}
		break;
	}

	return pixels;
}

std::expected<Image, std::string> Import(
	const std::filesystem::path& path,
	const Options& options,
	core::std_extra::function_ref<std::byte*(size_t size)> allocate,
	std::atomic_uint8_t* progress,
	core::CancelledFn cancelled)
{
	auto bytes = ReadFile(path);
	if (!bytes)
		return std::unexpected(bytes.error());
	return Import(std::span<const std::byte>(bytes->data(), bytes->size()), path.string(), options, allocate, progress, cancelled);
}

// a KTX2 file's own block compressed mip chain, rather than decoded and compressed again (a second lossy step):
//   color and linear textures: Basis Universal transcoded to BC7, or BC1, BC3 or BC7 data as it is (the transfer
//     function is the usage's: color textures are srgb, as gltf's KTX2 color textures are)
//   normal maps: Basis Universal transcoded to BC7 (x and y in r and g, as the file has them: Image::normalYUp; Basis's
//     BC5 takes y from alpha, and BC7 keeps more of UASTC)
//   occlusion: Basis transcoded to BC4 from r
//   metallic-roughness: Basis transcoded to BC7, sampled with r from g and g from b (Image::channels), as kMetallicRoughness
//     keeps them
// nullopt if the file isn't such (another format or usage, or not a full mip chain of one 2d image), which Import then
// decodes to rgba8 and compresses itself
[[nodiscard]] static std::optional<std::expected<Image, std::string>> ImportKtx2(
	std::span<const std::byte> data,
	std::string_view name,
	const Options& options,
	core::std_extra::function_ref<std::byte*(size_t size)> allocate)
{
	using namespace detail;

	static constexpr std::array<uint8_t, 12> kKtx2{0xab, 'K', 'T', 'X', ' ', '2', '0', 0xbb, '\r', '\n', 0x1a, '\n'};
	if ((options.usage != Usage::kColor && options.usage != Usage::kLinear && options.usage != Usage::kNormal &&
		 options.usage != Usage::kOcclusion && options.usage != Usage::kMetallicRoughness) ||
		data.size() < kKtx2.size() || !std::equal(kKtx2.begin(), kKtx2.end(), reinterpret_cast<const uint8_t*>(data.data())))
		return std::nullopt;

	ktxTexture2* texture = nullptr;
	if (ktxTexture2_CreateFromMemory(
			reinterpret_cast<const ktx_uint8_t*>(data.data()), data.size(), KTX_TEXTURE_CREATE_LOAD_IMAGE_DATA_BIT, &texture) !=
		KTX_SUCCESS)
		return std::nullopt;
	std::unique_ptr<ktxTexture2, void (*)(ktxTexture2*)> owner(texture, [](ktxTexture2* t) { ktxTexture2_Destroy(t); });

	auto width = texture->baseWidth;
	auto height = texture->baseHeight;
	auto levelCount = static_cast<uint32_t>(std::bit_width(std::max(width, height)));
	if (texture->numLevels != levelCount || texture->numLayers != 1 || texture->numFaces != 1 || texture->baseDepth != 1)
		return std::nullopt;

	// the usages other than color and linear only from Basis Universal, transcoded to their formats
	bool basis = ktxTexture2_NeedsTranscoding(texture);
	auto target = KTX_TTF_BC7_RGBA;
	switch (options.usage)
	{
	case Usage::kNormal:
	case Usage::kMetallicRoughness:
		if (!basis)
			return std::nullopt;
		break;
	case Usage::kOcclusion:
		if (!basis)
			return std::nullopt;
		target = KTX_TTF_BC4_R;
		break;
	default: break;
	}
	if (basis)
		if (auto result = ktxTexture2_TranscodeBasis(texture, target, 0); result != KTX_SUCCESS)
			return std::unexpected(std::format("failed to transcode {}: {}", name, ktxErrorString(result)));

	// VK_FORMAT_BC1_RGB_UNORM_BLOCK and _SRGB, BC3, BC4, BC5, BC7
	std::optional<Format> format;
	switch (texture->vkFormat)
	{
	case 131:
	case 132: format = Format::kBC1; break;
	case 137:
	case 138: format = Format::kBC3; break;
	case 139: format = Format::kBC4; break;
	case 141: format = Format::kBC5; break;
	case 145:
	case 146: format = Format::kBC7; break;
	default: return std::nullopt;
	}
	// what each usage keeps: the formats it can be
	bool expected = options.usage == Usage::kOcclusion ? *format == Format::kBC4
					: options.usage == Usage::kNormal || options.usage == Usage::kMetallicRoughness ? *format == Format::kBC7
																									  : *format != Format::kBC4 && *format != Format::kBC5;
	if (!expected)
		return std::nullopt;

	Image image{.channelCount = 4, .format = *format, .usage = options.usage, .ownBlocks = true};
	if (options.usage == Usage::kMetallicRoughness)
		image.channels = {1, 2, Image::kZero, Image::kOne};
	image.normalYUp = options.usage == Usage::kNormal;
	image.mipLevels.resize(levelCount);
	for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
	{
		auto& level = image.mipLevels[levelIt];
		level.width = std::max(width >> levelIt, 1U);
		level.height = std::max(height >> levelIt, 1U);
		level.offset = static_cast<uint32_t>(image.size);
		level.size = BlockCount(level.width) * BlockCount(level.height) * BlockSize(image.format);
		if (ktxTexture_GetImageSize(ktxTexture(texture), levelIt) != level.size)
			return std::nullopt;
		image.size += level.size;
	}

	auto* dst = allocate(image.size);
	if (dst == nullptr)
		return std::unexpected(std::format("failed to allocate {} bytes for {}", image.size, name));
	const auto* source = ktxTexture_GetData(ktxTexture(texture));
	for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
	{
		ktx_size_t offset = 0;
		ktxTexture_GetImageOffset(ktxTexture(texture), levelIt, 0, 0, &offset);
		std::memcpy(dst + image.mipLevels[levelIt].offset, source + offset, image.mipLevels[levelIt].size);
	}
	return image;
}

std::expected<Image, std::string> Import(
	std::span<const std::byte> data,
	std::string_view name,
	const Options& options,
	core::std_extra::function_ref<std::byte*(size_t size)> allocate,
	std::atomic_uint8_t* progress,
	core::CancelledFn cancelled)
{
	using namespace detail;

	ZoneScopedN("image::Import");

	if (auto ktx2 = ImportKtx2(data, name, options, allocate))
		return std::move(*ktx2);

	auto pixels = Decode(data, name, options);
	if (!pixels)
		return std::unexpected(pixels.error());

	Image image{
		.channelCount = pixels->channelCount,
		.format = FormatOf(options.usage, pixels->alpha),
		.usage = options.usage,
		.fromHeight = pixels->fromHeight};

	auto width = pixels->width;
	auto height = pixels->height;
	auto levelCount = static_cast<uint32_t>(std::bit_width(std::max(width, height)));
	image.mipLevels.resize(levelCount);
	size_t totalPixels = 0;
	for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
	{
		auto& level = image.mipLevels[levelIt];
		level.width = std::max(width >> levelIt, 1U);
		level.height = std::max(height >> levelIt, 1U);
		level.offset = static_cast<uint32_t>(image.size);
		level.size = BlockCount(level.width) * BlockCount(level.height) * BlockSize(image.format);
		image.size += level.size;
		totalPixels += static_cast<size_t>(level.width) * level.height;
	}

	if (image.size > std::numeric_limits<uint32_t>::max())
		return std::unexpected(std::format("{} is too large: {}x{}", name, width, height));

	auto* dst = allocate(image.size);
	if (dst == nullptr)
		return std::unexpected(std::format("failed to allocate {} bytes for {}", image.size, name));

	constexpr uint8_t kProgressEnd = 224;
	auto progressBegin = progress != nullptr ? std::min(progress->load(), kProgressEnd) : kProgressEnd;
	size_t pixelsDone = 0;

	std::vector<uint8_t> previous = std::move(pixels->rgba);
	std::vector<uint8_t> current;
	for (uint32_t levelIt = 0; levelIt < levelCount; levelIt++)
	{
		const auto& level = image.mipLevels[levelIt];

		if (levelIt > 0)
		{
			ZoneScopedN("image::Import::resize");

			const auto& previousLevel = image.mipLevels[levelIt - 1];
			current.resize(static_cast<size_t>(level.width) * level.height * kRgba);
			auto resize = options.usage == Usage::kColor ? &stbir_resize_uint8_srgb : &stbir_resize_uint8_linear;
			if (resize(
					previous.data(),
					static_cast<int>(previousLevel.width),
					static_cast<int>(previousLevel.height),
					static_cast<int>(previousLevel.width * kRgba),
					current.data(),
					static_cast<int>(level.width),
					static_cast<int>(level.height),
					static_cast<int>(level.width * kRgba),
					STBIR_RGBA) == nullptr)
				return std::unexpected(std::format("failed to resize {} to {}x{}", name, level.width, level.height));

			// averaged normals are shorter than unit length
			if (options.usage == Usage::kNormal || options.usage == Usage::kBump)
				RenormalizeLevel(current);

			std::swap(previous, current);
		}

		if (!CompressLevel(previous.data(), level.width, level.height, image.format, dst + level.offset, options.executor, cancelled))
			return std::unexpected("cancelled");

		pixelsDone += static_cast<size_t>(level.width) * level.height;
		if (progress != nullptr)
			*progress = static_cast<uint8_t>(progressBegin + ((kProgressEnd - progressBegin) * pixelsDone / totalPixels));
	}

	return image;
}

void DecompressBlock(Format format, std::span<const std::byte> block, std::span<uint8_t, 64> rgbaOut) noexcept
{
	using namespace detail;

	if (format == Format::kBC7) // not decoded: rgbaOut is left as it is
		return;

	if (format == Format::kBC4 || format == Format::kBC5)
	{
		auto x = DecodeChannel(block.subspan(0, 8));
		auto y = format == Format::kBC5 ? DecodeChannel(block.subspan(8, 8)) : x;
		for (uint32_t pixelIt = 0; pixelIt < 16; pixelIt++)
		{
			auto* out = &rgbaOut[pixelIt * 4];
			if (format == Format::kBC4)
			{
				out[0] = out[1] = out[2] = x[pixelIt];
			}
			else
			{
				auto nx = DecodeSigned(x[pixelIt]);
				auto ny = DecodeSigned(y[pixelIt]);
				out[0] = x[pixelIt];
				out[1] = y[pixelIt];
				out[2] = Encode(std::sqrt(std::max(0.0F, 1.0F - (nx * nx) - (ny * ny))));
			}
			out[3] = 255;
		}
		return;
	}

	auto colorBlock = format == Format::kBC3 ? block.subspan(8, 8) : block.subspan(0, 8);

	std::array<uint16_t, 2> endpoints{};
	std::memcpy(endpoints.data(), colorBlock.data(), sizeof(endpoints));
	// bc3's color block always has four colors
	bool fourColors = format == Format::kBC3 || endpoints[0] > endpoints[1];

	std::array<std::array<uint8_t, 4>, 4> colors{};
	DecodeColors(colorBlock.first<4>(), fourColors, colors);

	uint32_t indices = 0;
	std::memcpy(&indices, colorBlock.data() + 4, sizeof(indices));
	for (uint32_t pixelIt = 0; pixelIt < 16; pixelIt++)
		std::ranges::copy(colors[(indices >> (2 * pixelIt)) & 3U], rgbaOut.begin() + (pixelIt * 4));

	if (format != Format::kBC3)
		return;

	auto alphas = DecodeChannel(block.subspan(0, 8));
	for (uint32_t pixelIt = 0; pixelIt < 16; pixelIt++)
		rgbaOut[(pixelIt * 4) + 3] = alphas[pixelIt];
}

std::string ImportVersion()
{
	// stb_image, stb_image_resize2 and stb_dxt; bump imageimport when Import changes what it produces
	return std::format("stb-{}|imageimport-v4", kStbVersion);
}

std::string ImportParams(const std::filesystem::path& path, std::optional<uint32_t> embeddedImage, const Options& options)
{
	auto params = ImportVersion();
	// the decoders of the formats stb_image doesn't read
	auto extension = path.extension().string();
	std::ranges::transform(extension, extension.begin(), [](unsigned char character) { return static_cast<char>(std::tolower(character)); });
	if (extension == ".webp")
		params.append(std::format("|libwebp-{}", kLibWebpVersion));
	else if (extension == ".ktx2")
		params.append(std::format("|ktx-{}|ktx2-direct-v2", kKtxVersion));
	// an image a model embeds is cached against the model's file: any of the decoders may read it
	if (embeddedImage)
		params.append(std::format("|embedded-{}|libwebp-{}|ktx-{}|ktx2-direct-v2", *embeddedImage, kLibWebpVersion, kKtxVersion));
	params.append(std::format("|usage-{}", std::to_underlying(options.usage)));
	if (options.usage == Usage::kBump)
		params.append(std::format("|bump-scale-{}", options.bumpScale));
	return params;
}

} // namespace asset::image

//NOLINTEND(readability-magic-numbers)
