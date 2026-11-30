#include <rhi/buffer.h>
#include <rhi/device.h>
#include <rhi/instance.h>
#include <rhi/rhi.h>
#include <rhi/vulkan/utils.h>

#include <utility>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(Buffer<kVk>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(Buffer<kVk>);
IMPLEMENT_OBJECT_GETINSTANCE(BufferView<kVk>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(BufferView<kVk>);

template <>
void Buffer<kVk>::Swap(Buffer& rhs) noexcept
{
	DeviceObject<Buffer<kVk>>::Swap(rhs);
	std::swap(myBuffer, rhs.myBuffer);
}

template <>
Buffer<kVk>::Buffer(Buffer&& other) noexcept
{
	Swap(other);
}

template <>
Buffer<kVk>::Buffer(
	CreateDescType&& desc,
	ValueType&& buffer)
	: DeviceObject(std::forward<CreateDescType>(desc))
	, myBuffer(std::forward<ValueType>(buffer))
{}

template <>
Buffer<kVk>::Buffer(CreateDescType&& desc, const MemoryBlock<kVk>& memory, uint64_t offset)
	: Buffer(
		std::forward<CreateDescType>(desc),
		ValueType{
			CreateAliasingBuffer(
				memory.GetAllocator(),
				memory.GetAllocation(),
				offset,
				desc.size,
				vk::ToVk(desc.usageFlags),
				GetDebugName(desc).c_str(),
				GetDevice(desc.device).GetSharedQueueFamilies()),
			VK_NULL_HANDLE})
{}

template <>
MemoryRequirements Buffer<kVk>::GetMemoryRequirements(const Device<kVk>& device, const CreateDescType& desc)
{
	auto requirements = ::GetBufferMemoryRequirements(device.GetAllocator(), desc.size, vk::ToVk(desc.usageFlags), device.GetSharedQueueFamilies());
	return {.size = requirements.size, .alignment = requirements.alignment, .memoryTypeBits = requirements.memoryTypeBits};
}

template <>
Buffer<kVk>::Buffer(
	CreateDescType&& desc)
	: Buffer(
		std::forward<CreateDescType>(desc),
		CreateBuffer(
			GetDevice(desc.device).GetAllocator(),
			desc.size,
			vk::ToVk(desc.usageFlags),
			vk::ToVk(desc.memoryFlags),
			nullptr,
			GetDevice(desc.device).GetSharedQueueFamilies()))
{}

template <>
Buffer<kVk>::Buffer(
	CreateDescType&& desc,
	std::tuple<BufferHandle<kVk>, AllocationHandle<kVk>>&& initialData,
	CommandBufferHandle<kVk> cmd,
	core::TaskCreateInfo<void>& timelineCallbackOut)
	: Buffer(
		std::forward<CreateDescType>(desc),
		CreateBuffer(
			cmd,
			GetDevice(desc.device).GetAllocator(),
			std::get<0>(initialData),
			desc.size,
			vk::ToVk(desc.usageFlags),
			vk::ToVk(desc.memoryFlags),
			nullptr,
			GetDevice(desc.device).GetSharedQueueFamilies()))
{
	timelineCallbackOut = core::CreateTask(
		[allocator = GetDevice().GetAllocator(), buffer = std::get<0>(initialData), memory = std::get<1>(initialData)]{
			DestroyBuffer(allocator, buffer, memory);
		});
}

template <>
Buffer<kVk>::Buffer(
	CreateDescType&& desc,
	const void* initialData,
	CommandBufferHandle<kVk> cmd,
	core::TaskCreateInfo<void>& timelineCallbackOut)
	: Buffer(
		std::forward<CreateDescType>(desc),
		CreateStagingBuffer(
			GetDevice(desc.device).GetAllocator(),
			initialData,
			desc.size,
			nullptr),
		cmd,
		timelineCallbackOut)
{}

template <>
Buffer<kVk>::Buffer(
	CreateDescType&& desc,
	Buffer&& staging,
	CommandBufferHandle<kVk> cmd,
	core::TaskCreateInfo<void>& timelineCallbackOut)
	: Buffer(
		std::forward<CreateDescType>(desc),
		CreateBuffer(
			cmd,
			GetDevice(desc.device).GetAllocator(),
			staging.GetBuffer(),
			desc.size,
			vk::ToVk(desc.usageFlags),
			vk::ToVk(desc.memoryFlags),
			nullptr,
			GetDevice(desc.device).GetSharedQueueFamilies()))
{
	timelineCallbackOut = core::CreateTask([staging = std::make_shared<Buffer>(std::move(staging))] {});
}

template <>
Buffer<kVk> Buffer<kVk>::CreateStaging(DeviceObjectCreateDesc<kVk>&& desc, size_t size)
{
	return Buffer(BufferCreateDesc<kVk>{
		std::forward<DeviceObjectCreateDesc<kVk>>(desc),
		size,
		BufferUsage::kTransferSource,
		MemoryProperty::kHostVisible | MemoryProperty::kHostCoherent});
}

template <>
std::span<std::byte> Buffer<kVk>::Map()
{
	void* data = nullptr;
	VK_CHECK(vmaMapMemory(GetDevice().GetAllocator(), GetMemory(), &data));
	ENSURE(data != nullptr);
	return {static_cast<std::byte*>(data), static_cast<size_t>(GetDesc().size)};
}

template <>
void Buffer<kVk>::Unmap()
{
	vmaUnmapMemory(GetDevice().GetAllocator(), GetMemory());
}

template <>
void Buffer<kVk>::Flush(size_t offset, size_t size)
{
	VK_CHECK(vmaFlushAllocation(GetDevice().GetAllocator(), GetMemory(), offset, size));
}

template <>
void Buffer<kVk>::Invalidate(size_t offset, size_t size)
{
	VK_CHECK(vmaInvalidateAllocation(GetDevice().GetAllocator(), GetMemory(), offset, size));
}

template <>
uint64_t Buffer<kVk>::GetDeviceAddress() const
{
	ENSURE(Any(GetDesc().usageFlags & BufferUsage::kDeviceAddress));
	VkBufferDeviceAddressInfo info{.sType = VK_STRUCTURE_TYPE_BUFFER_DEVICE_ADDRESS_INFO, .buffer = GetBuffer()};
	return vkGetBufferDeviceAddress(GetDevice(), &info);
}

template <>
Buffer<kVk>::~Buffer()
{
	if (IsValid())
		DestroyBuffer(
			GetDevice().GetAllocator(),
			GetBuffer(),
			GetMemory());
}

template <>
Buffer<kVk>& Buffer<kVk>::operator=(Buffer&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
void BufferView<kVk>::Swap(BufferView& rhs) noexcept
{
	DeviceObject<BufferView<kVk>>::Swap(rhs);
	std::swap(myView, rhs.myView);
}

template <>
BufferView<kVk>::BufferView(BufferView&& other) noexcept
{
	Swap(other);
}

template <>
BufferView<kVk>::BufferView(
	CreateDescType&& desc,
	BufferViewHandle<kVk>&& view)
	: DeviceObject<BufferView<kVk>>(std::forward<CreateDescType>(desc))
	, myView(std::forward<BufferViewHandle<kVk>>(view))
{}

template <>
BufferView<kVk>::BufferView(
	CreateDescType&& desc,
	const Buffer<kVk>& buffer)
	: BufferView<kVk>(
		std::forward<CreateDescType>(desc),
		// read from desc, not GetDesc(): this runs before the delegated constructor has initialized the base
		[&buffer, &desc, this]
		{
			VkBufferViewCreateInfo viewInfo{.sType = VK_STRUCTURE_TYPE_BUFFER_VIEW_CREATE_INFO};
			viewInfo.flags = 0; // "reserved for future use"
			viewInfo.buffer = buffer;
			viewInfo.format = vk::ToVk(desc.format);
			viewInfo.offset = desc.offset;
			viewInfo.range = desc.range;

			VkBufferView outBufferView;
			VK_CHECK(vkCreateBufferView(desc.device, &viewInfo, &GetInstance().GetHostAllocationCallbacks(), &outBufferView));

			Track(desc.device, VK_OBJECT_TYPE_BUFFER_VIEW, outBufferView, GetDebugName(desc));

			return outBufferView;
		}())
{}

template <>
BufferView<kVk>::~BufferView()
{
	if (!IsValid())
		return;

	Untrack(VK_OBJECT_TYPE_BUFFER_VIEW, myView);
	vkDestroyBufferView(
		GetDevice(),
		myView,
		&GetDevice().GetInstance().GetHostAllocationCallbacks());
}

template <>
BufferView<kVk>& BufferView<kVk>::operator=(BufferView&& other) noexcept
{
	Swap(other);
	return *this;
}

} // namespace rhi
