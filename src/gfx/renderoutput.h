#pragma once

#include <gfx/framegraph.h>
#include <gfx/gpu.h>

#include <platform/capi.h>

#include <cstdint>
#include <memory>
#include <vector>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

struct FrameInputs;

// no ui to record (the default of FrameInputs' and Scene::FrameTarget's prepareUi and drawUi)
inline void NoUi(CommandBufferHandle /*cmd*/) noexcept {}
inline void NoUiDraw(CommandBufferHandle /*cmd*/, IRenderTarget& /*target*/) noexcept {}

// what the passes that end a frame (RenderOutput::AddFinalPasses) see of the frame being recorded (see Renderer::Record),
// while it is
struct RecordingFrame
{
	const FrameInputs* inputs = nullptr;
	// the renderer's layouts of the frame's pipeline (see Scene::Prepare), which its passes bind
	PipelineLayoutHandle mainLayout{};
	PipelineLayoutHandle flareLayout{};
};

// where a scene's frames go (see Renderer): ComputeMain writes each into the output's target as a storage image (by
// the image the frame is drawn into, FrameInputs::outputIndex), then the output's final passes end the frame. its owner (re)creates it, then has the scene
// resize after it (Scene::Resize)
class RenderOutput
{
public:
	virtual ~RenderOutput() = default;

	// the extent frames are drawn at
	[[nodiscard]] virtual rhi::Extent2d GetExtent() const = 0;

	// how many images there are, and each one's storage view: bound up front, since a dirty descriptor set is updated
	// as a whole (see Scene)
	[[nodiscard]] virtual uint32_t GetImageCount() const = 0;
	[[nodiscard]] virtual ImageViewHandle GetImageView(uint32_t imageIndex) const = 0;

	// what a frame drawn into the image of imageIndex is drawn into
	[[nodiscard]] virtual IRenderTarget& GetTarget(uint32_t imageIndex) = 0;

	// puts a (re)created output in the state its first frame expects. with the gpu idle, outside a render pass
	virtual void Prepare(CommandBufferHandle cmd) = 0;

	// adds the passes that end a frame to graph, after ComputeMain wrote output (the target, bound each frame). returns
	// those of them that use the output's image (the ui drawn over it, its present), which a frame drawn into another
	// output skips (see Renderer::SetCaptureOutput)
	[[nodiscard]] virtual std::vector<FrameGraph::PassId> AddFinalPasses(FrameGraph& graph, FrameGraph::ImageId output, const RecordingFrame& frame) = 0;
};

// a window's swapchain: the ui is drawn over each frame (FrameInputs::prepareUi and drawUi), which is then presented
class SwapchainOutput final : public RenderOutput
{
public:
	// the swapchain is looked up each time (the rhi recreates it with the window)
	SwapchainOutput(RHI& rhi, WindowHandle window);

	[[nodiscard]] rhi::Extent2d GetExtent() const final;
	[[nodiscard]] uint32_t GetImageCount() const final;
	[[nodiscard]] ImageViewHandle GetImageView(uint32_t imageIndex) const final;
	[[nodiscard]] IRenderTarget& GetTarget(uint32_t imageIndex) final;
	void Prepare(CommandBufferHandle cmd) final;
	[[nodiscard]] std::vector<FrameGraph::PassId> AddFinalPasses(FrameGraph& graph, FrameGraph::ImageId output, const RecordingFrame& frame) final;

private:
	[[nodiscard]] Swapchain& InternalSwapchain() const;

	RHI& myRHI;
	WindowHandle myWindow;
};

// an image, left for sampling (an off-screen view, e.g. shown in the ui), or the frames' whole output with their ui
// (headless): RGBA8 unorm, srgb encoded as the swapchain's image is, and read back as a transfer's source (a thumbnail,
// a capture). one serves every frame: the frames are serial on the graphics queue, and the frame graph orders each
// frame's write after the previous frame's sampling
class ImageOutput final : public RenderOutput
{
public:
	// drawsUi: the frames' ui is drawn over the image as over a swapchain's (headless, see client::WindowedApplication),
	// rather than the image sampled by it (the file browser's preview)
	ImageOutput(Device& device, rhi::Extent2d extent, bool drawsUi = false);

	// recreates the image at extent: its view changes. with the gpu done with the previous one
	void Resize(rhi::Extent2d extent);

	// the view the ui samples, in kShaderReadOnly once a frame is done (and before the first: see Prepare)
	[[nodiscard]] ImageViewHandle GetView() const;
	// the image itself (e.g. to read it back, between frames, leaving it in kShaderReadOnly)
	[[nodiscard]] Image& GetImage() noexcept { return *myImage; }

	[[nodiscard]] rhi::Extent2d GetExtent() const final { return myExtent; }
	[[nodiscard]] uint32_t GetImageCount() const final;
	[[nodiscard]] ImageViewHandle GetImageView(uint32_t imageIndex) const final;
	[[nodiscard]] IRenderTarget& GetTarget(uint32_t imageIndex) final;
	void Prepare(CommandBufferHandle cmd) final;
	[[nodiscard]] std::vector<FrameGraph::PassId> AddFinalPasses(FrameGraph& graph, FrameGraph::ImageId output, const RecordingFrame& frame) final;

private:
	Device& myDevice;
	rhi::Extent2d myExtent{};
	bool myDrawsUi = false;
	std::shared_ptr<Image> myImage;
	std::unique_ptr<RenderImageSet> myTarget;
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
