#include "framecapture.h"

#include "windowedapplicationdetail.h"

#include <core/runtimings.h>

#include <stb_image_write.h>

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <format>
#include <memory>
#include <print>
#include <string>
#include <utility>

namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

namespace framecapture
{

// what a read back's pixels are handed to, on the executor once the gpu wrote them (rgba, or bgra, top down)
using Readback = core::std_extra::move_only_function<void(std::span<const std::byte> pixels, rhi::Extent2d extent, bool bgra)>;

// a read back of the frame, handed to readback: out of the present layout and back (headless, or an image output of its
// own, out of the image output's and back)
void RecordReadback(CommandBufferHandle cmd, const FrameCaptureTarget& target, Readback readback, std::vector<core::TaskHandle>& callbacks)
{
	auto extent = target.extent;
	auto size = static_cast<size_t>(extent.width) * extent.height * 4;
	auto buffer = std::make_shared<gfx::Buffer>(gfx::BufferCreateDesc{
		target.device.CreateDeviceObjectCreateDesc("Frame Capture"), size, BufferUsage::kTransferDestination, MemoryProperty::kHostVisible});
	gfx::CommandEncoder encoder(cmd);
	Format format = Format::kUndefined;
	if (target.swapchain != nullptr)
	{
		auto& frame = target.swapchain->GetFrames()[target.outputIndex];
		auto layout = frame.GetLayout(0);
		frame.Transition(cmd, ImageLayout::kTransferSource, ImageAspect::kColor, 0);
		encoder.CopyImageToBuffer(frame.GetImages()[0], extent, *buffer);
		frame.Transition(cmd, layout, ImageAspect::kColor, 0);
		format = frame.GetDesc().imageFormats[0];
	}
	else
	{
		auto& image = target.imageOutput->GetImage();
		auto layout = image.GetDesc().layout;
		image.Transition(cmd, ImageLayout::kTransferSource, ImageAspect::kColor);
		encoder.CopyImageToBuffer(image, *buffer);
		image.Transition(cmd, layout, ImageAspect::kColor);
		format = image.GetDesc().format;
	}
	encoder.Barrier(PipelineStage::kTransfer, Access::kTransferWrite, PipelineStage::kHost, Access::kHostRead);
	bool bgra = format == Format::kB8G8R8A8Unorm || format == Format::kB8G8R8A8Srgb;
	// (shared: the task's callable is copied)
	callbacks.emplace_back(
		core::CreateTask(
			[buffer, extent, size, bgra, readback = std::make_shared<Readback>(std::move(readback))]
			{
				auto memory = buffer->Map();
				buffer->Invalidate(0, size);
				(*readback)(memory.first(size), extent, bgra);
				buffer->Unmap();
			}).handle);
}

// a read back of the frame into a bitmap file at path, then done (if given) once written
void RecordCapture(
	CommandBufferHandle cmd, const FrameCaptureTarget& target, std::string path, std::atomic_uint8_t* done, std::vector<core::TaskHandle>& callbacks)
{
	if (done != nullptr)
		core::RunTiming("the capture recorded");
	RecordReadback(
		cmd,
		target,
		[path = std::move(path), done](std::span<const std::byte> pixels, rhi::Extent2d extent, bool bgra)
		{
			if (done != nullptr)
				core::RunTiming("the capture's callback started");
			auto file = EncodeBmp(pixels, extent, bgra);
			if (done != nullptr)
				core::RunTiming("the capture encoded");
			if (!core::file::Write(path, file))
				std::println(stderr, "SPEEDO_CAPTURE: couldn't write {}", path);
			if (done != nullptr)
			{
				core::RunTiming("the capture saved");
				*done = 3;
			}
		},
		callbacks);
}

} // namespace framecapture

void RecordFrameCaptures(CommandBufferHandle cmd, const FrameCaptureTarget& target, std::vector<core::TaskHandle>& callbacks)
{
	using namespace windowedapplication;

	// the frame an autoload exit ends on (SPEEDO_CAPTURE, see gCaptureState): the ui's request, or with SPEEDO_REPEATABLE
	// the frame counted from the sequences' restart, here (see gRepeatableCaptureFrame). with SPEEDO_CAPTURE_VIEW=<view>
	// (0 the first), that view's capture from there instead (see gViewCaptureRequest: as its camera popup's Capture, at
	// SPEEDO_CAPTURE_QUALITY=low|medium|high, high by default), saved at SPEEDO_CAPTURE's path (a .bmp or a .png)
	static const std::optional<size_t> kCaptureView = []() -> std::optional<size_t>
	{
		const char* value = std::getenv("SPEEDO_CAPTURE_VIEW");
		if (value == nullptr || *value == '\0')
			return std::nullopt;
		return static_cast<size_t>(std::strtoul(value, nullptr, 10));
	}();
	auto exitCapture = [&cmd, &target, &callbacks]
	{
		if (!kCaptureView)
		{
			framecapture::RecordCapture(cmd, target, gCapturePath, &gCaptureState, callbacks);
			return;
		}
		static const ViewCaptureQuality kQuality = []
		{
			const char* value = std::getenv("SPEEDO_CAPTURE_QUALITY");
			std::string_view quality = value != nullptr ? value : "high";
			if (quality == "low")
				return ViewCaptureQuality::kLow;
			if (quality == "medium")
				return ViewCaptureQuality::kMedium;
			if (quality != "high")
				std::println(stderr, "SPEEDO_CAPTURE_QUALITY: expected low, medium or high, got {}", quality);
			return ViewCaptureQuality::kHigh;
		}();
		gViewCapturing.store(true, std::memory_order_relaxed);
		std::scoped_lock lock(gViewCaptureMutex);
		gViewCaptureRequest = ViewCaptureRequest{
			.view = *kCaptureView,
			.quality = kQuality,
			.path = gCapturePath,
			.done = [](bool /*saved*/)
			{
				core::RunTiming("the capture saved");
				gCaptureState = 3;
			}};
	};
	if (gRepeatableCaptureFrame && gDrawnFrameCount.load(std::memory_order_relaxed) == *gRepeatableCaptureFrame)
	{
		if (uint8_t idle = 0; gCaptureState.compare_exchange_strong(idle, 2))
			exitCapture();
	}
	else if (uint8_t requested = 1; gCaptureState.compare_exchange_strong(requested, 2))
		exitCapture();
	// SPEEDO_CAPTURE_COUNT=<n>: the n frames the count ends on (the last among them), as <capture>-<frame of the count>.bmp
	// (see gRepeatableCaptureCountFrames); SPEEDO_CAPTURE_STRIDE=<s>: every s-th frame back from the last instead (how
	// something converges from the count's start, in one run)
	auto captureSetting = [](const char* name)
	{
		const char* value = std::getenv(name);
		return value != nullptr && *value != '\0' ? std::max(static_cast<uint32_t>(std::strtoul(value, nullptr, 10)), 1U) : 1U;
	};
	static const uint32_t kCaptureCount = captureSetting("SPEEDO_CAPTURE_COUNT");
	static const uint32_t kCaptureStride = captureSetting("SPEEDO_CAPTURE_STRIDE");
	if (kCaptureCount > 1 && gRepeatableCaptureFrame && !gCapturePath.empty())
	{
		uint64_t drawn = gDrawnFrameCount.load(std::memory_order_relaxed);
		uint64_t last = *gRepeatableCaptureFrame;
		if (drawn <= last && (last - drawn) % kCaptureStride == 0 && (last - drawn) / kCaptureStride < kCaptureCount &&
			last - drawn < gRepeatableCaptureCountFrames)
		{
			std::filesystem::path path(gCapturePath);
			uint64_t frame = gRepeatableCaptureCountFrames - (last - drawn);
			auto numbered = path.parent_path() / std::format("{}-{:04}{}", path.stem().string(), frame, path.extension().string());
			framecapture::RecordCapture(cmd, target, numbered.string(), nullptr, callbacks);
		}
	}
	// each frame drawing a pose of SPEEDO_CAMERA_PATH for the first time (SPEEDO_CAPTURE_PATH=<directory>:
	// pose-<NNNN>.bmp), to compare a move's frames
	static const char* gCapturePathDirectory = std::getenv("SPEEDO_CAPTURE_PATH");
	// SPEEDO_CAPTURE_PATH_FIRST=<pose>: from that pose on (a still pose repeated, once what settles over frames has: the
	// indirect lighting, auto exposure); SPEEDO_CAPTURE_PATH_STRIDE=<n>: every n-th pose of those (a long move)
	auto setting = [](const char* name, uint32_t fallback)
	{
		const char* value = std::getenv(name);
		return value != nullptr && *value != '\0' ? static_cast<uint32_t>(std::strtoul(value, nullptr, 10)) : fallback;
	};
	static const uint32_t kCapturePathFirst = setting("SPEEDO_CAPTURE_PATH_FIRST", 0U);
	static const uint32_t kCapturePathStride = std::max(setting("SPEEDO_CAPTURE_PATH_STRIDE", 1U), 1U);
	if (gCapturePathDirectory != nullptr && *gCapturePathDirectory != '\0')
		if (auto pose = target.placedPose; pose && *pose >= kCapturePathFirst && (*pose - kCapturePathFirst) % kCapturePathStride == 0)
			framecapture::RecordCapture(
				cmd, target, (std::filesystem::path(gCapturePathDirectory) / std::format("pose-{:04}.bmp", *pose)).string(), nullptr, callbacks);
}

void RecordViewCapture(
	CommandBufferHandle cmd,
	gfx::Device& device,
	gfx::ImageOutput& output,
	std::filesystem::path path,
	core::std_extra::move_only_function<void(bool saved)> done,
	std::vector<core::TaskHandle>& callbacks)
{
	framecapture::RecordReadback(
		cmd,
		FrameCaptureTarget{.device = device, .imageOutput = &output, .extent = output.GetExtent()},
		[path = std::move(path), done = std::move(done)](std::span<const std::byte> pixels, rhi::Extent2d extent, bool bgra) mutable
		{
			auto extension = path.extension().string();
			std::ranges::transform(extension, extension.begin(), [](unsigned char character) { return static_cast<char>(std::tolower(character)); });
			auto file = extension == ".bmp" ? EncodeBmp(pixels, extent, bgra) : EncodePng(pixels, extent, bgra);
			std::error_code error;
			if (path.has_parent_path())
				std::filesystem::create_directories(path.parent_path(), error);
			bool saved = !file.empty() && !error && core::file::Write(path, file).has_value();
			if (!saved)
				std::println(stderr, "a view's capture: couldn't write {}", path.string());
			if (done)
				done(saved);
		},
		callbacks);
}

std::vector<std::byte> EncodePng(std::span<const std::byte> pixels, rhi::Extent2d extent, bool bgra)
{
	// rgb, the alpha dropped (the output's isn't coverage)
	std::vector<uint8_t> rgb(static_cast<size_t>(extent.width) * extent.height * 3);
	for (size_t pixelIt = 0; pixelIt < static_cast<size_t>(extent.width) * extent.height; pixelIt++)
	{
		const auto* source = reinterpret_cast<const uint8_t*>(pixels.data()) + (pixelIt * 4);
		rgb[(pixelIt * 3) + 0] = source[bgra ? 2 : 0];
		rgb[(pixelIt * 3) + 1] = source[1];
		rgb[(pixelIt * 3) + 2] = source[bgra ? 0 : 2];
	}
	std::vector<std::byte> file;
	auto append = [](void* context, void* data, int size)
	{
		auto& bytes = *static_cast<std::vector<std::byte>*>(context);
		const auto* begin = static_cast<const std::byte*>(data);
		bytes.insert(bytes.end(), begin, begin + size);
	};
	if (stbi_write_png_to_func(append, &file, static_cast<int>(extent.width), static_cast<int>(extent.height), 3, rgb.data(), static_cast<int>(extent.width) * 3) == 0)
		file.clear();
	return file;
}

std::vector<std::byte> EncodeBmp(std::span<const std::byte> pixels, rhi::Extent2d extent, bool bgra)
{
	// a bitmap file header and info header, then the pixels
	constexpr size_t kHeaderSize = 54;
	std::vector<std::byte> file(kHeaderSize + pixels.size());
	auto put = [&file](size_t offset, uint32_t value, size_t bytes)
	{
		for (size_t byteIt = 0; byteIt < bytes; byteIt++)
			file[offset + byteIt] = static_cast<std::byte>((value >> (8 * byteIt)) & 0xFFU);
	};
	file[0] = std::byte{'B'};
	file[1] = std::byte{'M'};
	put(2, static_cast<uint32_t>(file.size()), 4);
	put(10, kHeaderSize, 4);
	put(14, 40, 4);
	put(18, extent.width, 4);
	put(22, static_cast<uint32_t>(-static_cast<int32_t>(extent.height)), 4);
	put(26, 1, 2);
	put(28, 32, 2);
	std::ranges::copy(pixels, file.begin() + kHeaderSize);
	if (!bgra)
		for (size_t pixelIt = kHeaderSize; pixelIt + 3 < file.size(); pixelIt += 4)
			std::swap(file[pixelIt], file[pixelIt + 2]);
	return file;
}

} // namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
