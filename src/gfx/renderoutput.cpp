#include "renderoutput.h"
#include "renderer.h"

#include <core/assert.h>

#include <format>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

SwapchainOutput::SwapchainOutput(RHI& rhi, WindowHandle window)
	: myRHI(rhi)
	, myWindow(window)
{}

Swapchain& SwapchainOutput::InternalSwapchain() const
{
	return myRHI.GetSwapchain(myWindow);
}

Extent2d SwapchainOutput::GetExtent() const
{
	return InternalSwapchain().GetDesc().extent;
}

uint32_t SwapchainOutput::GetImageCount() const
{
	return static_cast<uint32_t>(InternalSwapchain().GetFrames().size());
}

ImageViewHandle SwapchainOutput::GetImageView(uint32_t imageIndex) const
{
	return InternalSwapchain().GetFrames()[imageIndex].GetAttachments()[0];
}

IRenderTarget& SwapchainOutput::GetTarget(uint32_t /*imageIndex*/)
{
	// the swapchain itself: its current (acquired) image
	return InternalSwapchain();
}

void SwapchainOutput::Prepare(CommandBufferHandle /*cmd*/)
{
	// no layout transitions for the swapchain images here: they may only be used once acquired. the frame graph
	// transitions each acquired image from its tracked layout (UNDEFINED for a new swapchain)
	for (auto& frame : InternalSwapchain().GetFrames())
	{
		frame.SetLoadOp(LoadOp::kClear, 0);
		frame.SetStoreOp(StoreOp::kStore, 0);
	}
}

std::vector<FrameGraph::PassId> SwapchainOutput::AddFinalPasses(FrameGraph& graph, FrameGraph::ImageId output, const RecordingFrame& frame)
{
	// the ui: its texture uploads, then its draws over the frame, which is then presented. the uploads recorded with the
	// draws, one after the other (see FrameGraph::PassBuilder::Serial): they share the interface's renderer's state
	graph.AddPass(
		"UI Uploads",
		[](FrameGraph::PassBuilder& builder)
		{
			builder.SideEffects();
			builder.Serial();
		},
		[&frame](FrameGraph::PassContext& context)
		{
			frame.inputs->prepareUi(context.cmd);
		});
	auto ui = graph.AddPass(
		"UI",
		[output, &frame](FrameGraph::PassBuilder& builder)
		{
			builder.ColorAttachment(output, LoadOp::kLoad);
		},
		[this, &frame](FrameGraph::PassContext& context)
		{
			// into the swapchain frame the pass began
			frame.inputs->drawUi(context.cmd, InternalSwapchain().GetFrames()[frame.inputs->outputIndex]);
		});
	auto present = graph.AddPass(
		"Present",
		[output](FrameGraph::PassBuilder& builder)
		{
			builder.Use(output, ResourceUse::Present());
			builder.SideEffects();
		},
		[](FrameGraph::PassContext& /*context*/) {});
	return {ui, present};
}

ImageOutput::ImageOutput(Device& device, Extent2d extent, bool drawsUi)
	: myDevice(device)
	, myDrawsUi(drawsUi)
{
	Resize(extent);
}

void ImageOutput::Resize(Extent2d extent)
{
	myExtent = extent;
	myTarget.reset();
	myImage = std::make_shared<Image>(ImageCreateDesc{
		myDevice.CreateDeviceObjectCreateDesc("Image Output"),
		extent,
		Format::kR8G8B8A8Unorm,
		ImageTiling::kOptimal,
		ImageUsage::kStorage | ImageUsage::kSampled | ImageUsage::kColorAttachment | ImageUsage::kTransferSource,
		MemoryProperty::kDeviceLocal,
		ImageAspect::kColor,
		ImageLayout::kUndefined});
	myTarget = std::make_unique<RenderImageSet>(std::vector{myImage});
}

ImageViewHandle ImageOutput::GetView() const
{
	return myTarget->GetAttachments()[0];
}

uint32_t ImageOutput::GetImageCount() const
{
	return 1;
}

ImageViewHandle ImageOutput::GetImageView(uint32_t /*imageIndex*/) const
{
	return GetView();
}

IRenderTarget& ImageOutput::GetTarget(uint32_t /*imageIndex*/)
{
	return *myTarget;
}

void ImageOutput::Prepare(CommandBufferHandle cmd)
{
	// the ui may show it before its first frame is drawn
	myTarget->Transition(cmd, ImageLayout::kShaderReadOnly, ImageAspect::kColor, 0);
}

std::vector<FrameGraph::PassId> ImageOutput::AddFinalPasses(FrameGraph& graph, FrameGraph::ImageId output, const RecordingFrame& frame)
{
	std::vector<FrameGraph::PassId> usingOutput;
	// the ui over it, as over a swapchain's image (see SwapchainOutput::AddFinalPasses)
	if (myDrawsUi)
	{
		graph.AddPass(
			"UI Uploads",
			[](FrameGraph::PassBuilder& builder)
			{
				builder.SideEffects();
				builder.Serial();
			},
			[&frame](FrameGraph::PassContext& context)
			{
				frame.inputs->prepareUi(context.cmd);
			});
		usingOutput.push_back(graph.AddPass(
			"UI",
			[output](FrameGraph::PassBuilder& builder)
			{
				builder.ColorAttachment(output, LoadOp::kLoad);
			},
			[this, &frame](FrameGraph::PassContext& context)
			{
				frame.inputs->drawUi(context.cmd, *myTarget);
			}));
	}
	// the image, for sampling (by the ui) once the frame is done
	usingOutput.push_back(graph.AddPass(
		"Output",
		[output](FrameGraph::PassBuilder& builder)
		{
			builder.Use(output, ResourceUse::Sampled(PipelineStage::kFragmentShader));
			builder.SideEffects();
		},
		[](FrameGraph::PassContext& /*context*/) {}));
	return usingOutput;
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
