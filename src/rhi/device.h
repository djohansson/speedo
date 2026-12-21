#pragma once

#include <core/utils.h>
#include <rhi/object.h>
#include <rhi/instance.h>
#include <rhi/queue.h>
#include <rhi/pipeline.h>

#include <uuid.h>

#include <cstddef>
#include <cstdint>
#include <memory>
#include <span>
#include <string_view>
#include <vector>

namespace rhi
{

template <GraphicsApi G>
class Device;

// the PCI vendor id of the gpus' maker rhi tells apart
constexpr uint32_t kVendorIdApple = 0x106B;

// what a vendor's gpus run on the compute queue by default (DeviceLimits::asyncComputeWork; every vendor's run one beside
// the graphics queue where the client asks, RHIInitializationData::asyncCompute): Apple's the tracing (measured on
// Metal), the others' the volumes (measured on NVIDIA's with Vulkan, where Clouds and Clouds Resolve took Bistro 0.48 ms
// off the frame; on D3D12 every set cost, which is the D3D12 backend's to explain: docs/backlog.md). the same on every
// backend of a platform (the user's call), docs/backends-plan.md, "Async compute"
[[nodiscard]] constexpr AsyncComputeWork AsyncComputeWorkOf(uint32_t vendorId) noexcept
{
	return vendorId == kVendorIdApple ? AsyncComputeWork::kTracing : AsyncComputeWork::kVolumes;
}

template <GraphicsApi G>
struct DeviceCreateDesc final : ObjectCreateDesc<G>
{
	//uint64_t vendorAndDeviceId = 0ULL; // deviceID & (vendorID << 32)
	PhysicalDeviceHandle<G> physicalDevice{};
	// whether it runs its compute queue beside the graphics queue (RHIInitializationData::asyncCompute), and what runs
	// there by default (AsyncComputeWorkOf its vendor: decided by the backend, which knows it)
	bool asyncCompute = false;
	AsyncComputeWork asyncComputeWork = AsyncComputeWork::kVolumes;
};

template <GraphicsApi G>
struct ObjectTraits<Device<G>>
{
	using CreateDescType = DeviceCreateDesc<G>;
};

template <GraphicsApi G>
class Device final : public Object<Device<G>>
{
public:
	using SuperType = Object<Device<G>>;
	using CreateDescType = ObjectTraits<Device<G>>::CreateDescType;
	
	constexpr Device() noexcept = default;
	explicit Device(CreateDescType&& desc, const Instance<G>& instance);
	Device(const Device&) = delete;
	Device(Device&& other) noexcept;
	~Device();

	[[nodiscard]] Device& operator=(const Device&) = delete;
	[[nodiscard]] Device& operator=(Device&& other) noexcept;

	void Swap(Device& other) noexcept;
	friend void Swap(Device& lhs, Device& rhs) noexcept { lhs.Swap(rhs); }

	[[nodiscard]] operator auto() const noexcept { return myDevice; }//NOLINT(google-explicit-constructor)

	[[nodiscard]] auto GetAllocator() const noexcept { return myAllocator; }

	[[nodiscard]] PhysicalDeviceHandle<G> GetPhysicalDevice() const noexcept { return SuperType::GetDesc().physicalDevice; }
	[[nodiscard]] DeviceLimits GetLimits() const;
	// the physical device's name, as its driver reports it (e.g. "Apple M4 Pro")
	[[nodiscard]] std::string_view GetName() const;
	// the first of candidates that supports features with tiling, or kUndefined if none does
	[[nodiscard]] Format FindSupportedFormat(std::span<const Format> candidates, ImageTiling tiling, FormatFeature features) const;

	[[nodiscard]] const auto& GetQueueFamilies() const noexcept { return myQueueFamilyDescs; }
	// the queue families every resource is shared by at once (Vulkan's concurrent sharing), where the device runs its
	// compute queue in a family apart (async compute, see InternalCreateQueues); empty where a resource is one family's at
	// a time (ownership transfers move it) or the backend has no families' ownership
	[[nodiscard]] std::span<const uint32_t> GetSharedQueueFamilies() const noexcept { return mySharedQueueFamilies; }

	[[nodiscard]] auto& GetQueues() noexcept { return myQueues; }
	[[nodiscard]] const auto& GetQueues() const noexcept { return myQueues; }
	// a queue type's queue, any thread's (it locks for itself, see Queue). a type without a dedicated queue has another
	// type's (see InternalCreateQueues): compare addresses to tell whether two types' queues are apart
	[[nodiscard]] Queue<G>& GetQueue(QueueType type) const { return *myQueues.at(type); }

	[[nodiscard]] auto& GetPipeline() noexcept { return myPipeline; }
	[[nodiscard]] const auto& GetPipeline() const noexcept { return myPipeline; }

	// a desc for an object on this device, with a new uuid
	[[nodiscard]] DeviceObjectCreateDesc<G> CreateDeviceObjectCreateDesc(std::string_view name = {}) const noexcept;

	[[nodiscard]] bool SupportsFeature(StructureType<G> feature, const Instance<G>& instance) const;

	void WaitIdle() const;

private:
	// queues and pipeline are created by RHI once the device is registered in RHI::myDevices,
	// since DeviceObject<T>::GetDevice() resolves devices through GetRHI<G>().
	template <GraphicsApi> friend class RHI;

	void InternalCreateQueues();
	void InternalCreatePipeline(std::vector<DescriptorPoolSize>&& descriptorPoolSizes);

	DeviceHandle<G> myDevice{};
	AllocatorHandle<G> myAllocator{};//NOLINT(google-readability-casting)
	std::vector<QueueFamilyDesc<G>> myQueueFamilyDescs;
	std::vector<uint32_t> mySharedQueueFamilies; // see GetSharedQueueFamilies
	// shared, as a queue type without a dedicated queue has another type's
	core::UnorderedMap<QueueType, std::shared_ptr<Queue<G>>> myQueues;
	Pipeline<G> myPipeline;
};

} // namespace rhi

#include "device.inl"
