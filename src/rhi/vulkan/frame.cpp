#include <rhi/commandencoder.h>
#include <rhi/frame.h>
#include <rhi/rhi.h>
#include <rhi/rendertarget.h>
#include <rhi/vulkan/utils.h>

#include <string_view>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(Frame<kVk>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(Frame<kVk>);

template <>
Frame<kVk>::Frame(CreateDescType&& desc)
	: RenderTarget<Frame<kVk>, kVk>(std::forward<CreateDescType>(desc))
	, myImageLayout(ImageLayout::kUndefined)
{}

template <>
void Frame<kVk>::Swap(Frame& rhs) noexcept
{
	RenderTarget<Frame<kVk>, kVk>::Swap(rhs);
	std::swap(myImageLayout, rhs.myImageLayout);
}

template <>
Frame<kVk>::Frame(Frame&& other) noexcept
{
	Swap(other);
}

template <>
Frame<kVk>& Frame<kVk>::operator=(Frame&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
ImageLayout Frame<kVk>::GetLayout(uint32_t) const
{
	return myImageLayout;
}

template <>
void Frame<kVk>::SetLayout(ImageLayout layout, ImageAspect /*aspectFlags*/, uint32_t index)
{
	ENSURE(index == 0);

	myImageLayout = layout;
}

template <>
void Frame<kVk>::TransitionFrom(
	BarrierBatch<kVk>& barriers, ImageLayout from, ImageLayout to, ImageAspect aspectFlags, uint32_t index) const
{
	ENSURE(index == 0);

	if (from != to)
		barriers.images.push_back({.image = GetDesc().images[index], .from = from, .to = to, .aspect = aspectFlags, .levelCount = 1});
}

template <>
void Frame<kVk>::Transition(CommandBufferHandle<kVk> cmd, ImageLayout layout, ImageAspect aspectFlags, uint32_t index)
{
	ZoneScopedN("Frame::Transition");

	ENSURE(index == 0);

	if (myImageLayout != layout)
		TransitionImageLayout(cmd, GetDesc().images[index], vk::ToVk(myImageLayout), vk::ToVk(layout), 0, 1, vk::ToVk(aspectFlags));
	SetLayout(layout, aspectFlags, index);
}

template <>
QueuePresentInfo<kVk> Frame<kVk>::PreparePresent()
{
	return QueuePresentInfo<kVk>{.swapchains = {}, .imageIndices = { GetDesc().index }, .results = {}};
}

} // namespace rhi
