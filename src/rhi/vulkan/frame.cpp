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
	CommandBufferHandle<kVk> cmd, ImageLayout from, ImageLayout to, ImageAspect aspectFlags, uint32_t index) const
{
	ZoneScopedN("Frame::TransitionColor");

	ENSURE(index == 0);

	if (from != to)
		TransitionImageLayout(
			cmd, GetDesc().images[index], vk::ToVk(GetDesc().imageFormats[index]), vk::ToVk(from), vk::ToVk(to), 1, vk::ToVk(aspectFlags));
}

template <>
void Frame<kVk>::Transition(CommandBufferHandle<kVk> cmd, ImageLayout layout, ImageAspect aspectFlags, uint32_t index)
{
	TransitionFrom(cmd, myImageLayout, layout, aspectFlags, index);
	SetLayout(layout, aspectFlags, index);
}

template <>
QueuePresentInfo<kVk> Frame<kVk>::PreparePresent()
{
	return QueuePresentInfo<kVk>{.swapchains = {}, .imageIndices = { GetDesc().index }, .results = {}};
}

} // namespace rhi
