// the Metal backend's device: an MTL::Device (the instance's, retained), one queue family of one queue for every queue
// type (compute and transfer alias graphics, see docs/backends-plan.md), and the pipeline
#include <rhi/metal/backend.h>

#include <rhi/crashreport.h>
#include <rhi/device.h>
#include <rhi/rhi.h>

#include <core/application.h>
#include <core/assert.h>
#include <core/profiling.h>

#include <algorithm>
#include <array>
#include <filesystem>
#include <format>
#include <memory>
#include <mutex>
#include <print>
#include <utility>
#include <vector>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(Device<kMetal>);

namespace device
{

// ray queries where the device traces from every stage and the application asks for them (opt in on macOS)
[[nodiscard]] static bool RayQueries(MTL::Device* device)
{
	return metal::RayQueriesEnabled() && device->supportsRaytracing() && device->supportsRaytracingFromRender();
}

} // namespace device

namespace metal
{

namespace
{

[[nodiscard]] const char* ErrorText(NS::Error* error)
{
	return error != nullptr ? error->localizedDescription()->utf8String() : "(no error)";
}

// the live devices' allocator objects (not owned: their Device<kMetal>'s)
std::mutex gDevicesMutex;
std::vector<AllocatorObject*> gDevices;

AllocatorObject* FindDevice(MTL::Device* device) noexcept
{
	auto found = std::ranges::find(gDevices, device, &AllocatorObject::device);
	return found != gDevices.end() ? *found : nullptr;
}

AllocatorObject& DeviceOf(MTL::Device* device)
{
	std::scoped_lock lock{gDevicesMutex};
	auto* allocator = FindDevice(device);
	ENSUREF(allocator != nullptr, "a Metal device without its allocator object (Device's constructor registers it)");
	return *allocator;
}

} // namespace

AllocatorObject::AllocatorObject(MTL::Device* metalDevice)
	: device(metalDevice)
{
	auto* setDescriptor = MTL::ResidencySetDescriptor::alloc()->init();
	setDescriptor->setLabel(NS::String::string("Resources", NS::UTF8StringEncoding));
	NS::Error* error = nullptr;
	residencySet = device->newResidencySet(setDescriptor, &error);
	setDescriptor->release();
	ENSUREF(residencySet != nullptr, "Failed to create a Metal residency set: {}", ErrorText(error));
	auto* compilerDescriptor = MTL4::CompilerDescriptor::alloc()->init();
	compilerDescriptor->setLabel(NS::String::string("Compiler", NS::UTF8StringEncoding));
	compiler = device->newCompiler(compilerDescriptor, &error);
	compilerDescriptor->release();
	ENSUREF(compiler != nullptr, "Failed to create a Metal 4 compiler: {}", ErrorText(error));
}

AllocatorObject::~AllocatorObject()
{
	if (instancePipeline != nullptr)
		instancePipeline->release();
	compiler->release();
	residencySet->release();
}

void RegisterDevice(AllocatorObject& allocator)
{
	std::scoped_lock lock{gDevicesMutex};
	gDevices.push_back(&allocator);
}

void UnregisterDevice(MTL::Device* device) noexcept
{
	std::scoped_lock lock{gDevicesMutex};
	if (auto found = std::ranges::find(gDevices, device, &AllocatorObject::device); found != gDevices.end())
		gDevices.erase(found);
}

void MakeResident(MTL::Device* device, const MTL::Allocation* allocation)
{
	auto& allocator = DeviceOf(device);
	std::scoped_lock lock{allocator.residencyMutex};
	allocator.residencySet->addAllocation(allocation);
	allocator.residencyChanged = true;
}

void EndResident(MTL::Device* device, const MTL::Allocation* allocation) noexcept
{
	// (none once the device is unregistered: its residency set goes with it)
	std::scoped_lock devicesLock{gDevicesMutex};
	auto* allocator = FindDevice(device);
	if (allocator == nullptr)
		return;
	std::scoped_lock lock{allocator->residencyMutex};
	allocator->residencySet->removeAllocation(allocation);
	allocator->residencyChanged = true;
}

void CommitResidency(MTL::Device* device)
{
	auto& allocator = DeviceOf(device);
	std::scoped_lock lock{allocator.residencyMutex};
	if (!std::exchange(allocator.residencyChanged, false))
		return;
	ZoneScopedN("metal::CommitResidency");
	allocator.residencySet->commit();
}

MTL::ResidencySet* ResidencySetOf(MTL::Device* device)
{
	return DeviceOf(device).residencySet;
}

MTL4::Compiler* CompilerOf(MTL::Device* device)
{
	return DeviceOf(device).compiler;
}

} // namespace metal

template <>
Device<kMetal>::Device(CreateDescType&& desc, const Instance<kMetal>& /*instance*/)
	: Object(std::forward<CreateDescType>(desc))
{
	ZoneScopedN("Device()");

	myDevice = reinterpret_cast<MTL::Device*>(GetPhysicalDevice())->retain();
	myAllocator = new metal::AllocatorObject(myDevice); //NOLINT(cppcoreguidelines-owning-memory): the device's handle
	metal::RegisterDevice(*myAllocator);
	// timestamps where the device has the timestamp counter set and samples it where encoders begin and end (see
	// QueryPool): 64 bits of nanoseconds
	bool timestamps = false;
	NS::Array* sets = myDevice->counterSets();
	for (NS::UInteger setIt = 0; sets != nullptr && setIt < sets->count(); setIt++)
		timestamps = timestamps || sets->object<MTL::CounterSet>(setIt)->name()->isEqualToString(MTL::CommonCounterSetTimestamp);
	timestamps = timestamps && myDevice->supportsCounterSampling(MTL::CounterSamplingPointAtStageBoundary);
	// a family each queue type, dedicated as Vulkan's backend takes them where a device has them (graphics, compute,
	// transfer: see InternalCreateQueues), a queue each
	for (uint32_t flags : std::array<uint32_t, 3>{
			 kQueueFamilyFlagBitsGraphics | kQueueFamilyFlagBitsCompute | kQueueFamilyFlagBitsTransfer,
			 kQueueFamilyFlagBitsCompute | kQueueFamilyFlagBitsTransfer,
			 kQueueFamilyFlagBitsTransfer})
		myQueueFamilyDescs.push_back(QueueFamilyDesc<kMetal>{
			.queueCount = 1,
			.flags = flags,
			.timestampValidBits = timestamps ? 64U : 0U,
		});
	std::println("\"{}\" is selected as primary graphics device (Metal)", myDevice->name()->utf8String());
	SetCrashReportDevice(std::format("{} (Metal)", myDevice->name()->utf8String()));
	std::println("ray tracing hardware: {}", device::RayQueries(myDevice) ? "yes" : "no");
}

template <>
void Device<kMetal>::Swap(Device& other) noexcept
{
	SuperType::Swap(other);
	std::swap(myDevice, other.myDevice);
	std::swap(myAllocator, other.myAllocator);
	std::swap(myQueueFamilyDescs, other.myQueueFamilyDescs);
	std::swap(myQueues, other.myQueues);
	std::swap(myPipeline, other.myPipeline);
	std::swap(myResources, other.myResources);
}

template <>
Device<kMetal>::Device(Device&& other) noexcept
{
	Swap(other);
}

template <>
Device<kMetal>& Device<kMetal>::operator=(Device<kMetal>&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
Device<kMetal>::~Device()
{
	ZoneScopedN("~Device()");

	if (!IsValid())
		return;

	myResources.clear();
	myPipeline = Pipeline<kMetal>{};
	myQueues.clear();
	metal::UnregisterDevice(myDevice);
	delete myAllocator;
	myDevice->release();
}

template <>
DeviceLimits Device<kMetal>::GetLimits() const
{
	// Apple's gpus' (the Metal feature set tables, Apple7 and up): argument buffers of tier 2 hold up to 500000 textures;
	// no draw count indirect in Metal (the renderer draws its commands' slots then, zeroed past the count, see
	// DeviceLimits::drawIndirectCountEmulated), an indirect draw's commands issued one by one (CommandEncoder::
	// DrawIndexedIndirect); timestamps in nanoseconds (Metal 4 counter heaps' ticks converted); ray queries where the device traces from
	// every stage and they're asked for (opt in on macOS, metal::RayQueriesEnabled)
	constexpr uint32_t kArgumentBufferTextureCount = 500000;
	constexpr uint32_t kMaxDrawIndirectCount = 1U << 24U;
	constexpr uint32_t kMaxImageDimension2d = 16384;
	constexpr uint32_t kMaxImageDimension3d = 2048;
	constexpr uint32_t kScratchAlignment = 256;
	return DeviceLimits{
		.maxStorageBufferRange = myDevice->maxBufferLength(),
		.maxPerStageSampledImages = kArgumentBufferTextureCount,
		.maxDrawIndirectCount = kMaxDrawIndirectCount,
		.maxImageDimension2d = kMaxImageDimension2d,
		.maxImageDimension3d = kMaxImageDimension3d,
		.timestampPeriod = 1.0F,
		.drawIndirectCount = false,
		.drawIndirectCountEmulated = false,
		.specializationConstants = true,
		.rayQuery = device::RayQueries(myDevice),
		.accelerationStructureScratchAlignment = kScratchAlignment};
}

template <>
Format Device<kMetal>::FindSupportedFormat(std::span<const Format> candidates, ImageTiling /*tiling*/, FormatFeature features) const
{
	// the first Metal has (no 24 bit color, no depth 24 stencil 8 on Apple's gpus) that can be what features ask: a block
	// compressed format no attachment, a color attachment a color format, a depth stencil attachment a depth format
	for (auto candidate : candidates)
	{
		if (candidate == Format::kUndefined || candidate == Format::kR8G8B8Unorm || candidate == Format::kB8G8R8Unorm ||
			candidate == Format::kD24UnormS8Uint)
			continue;
		const bool compressed = BlockOf(candidate).width > 1;
		const bool attachment = Any(features & (FormatFeature::kColorAttachment | FormatFeature::kDepthStencilAttachment));
		if (compressed && attachment)
			continue;
		if (Any(features & FormatFeature::kColorAttachment) && !HasColorComponent(candidate))
			continue;
		if (Any(features & FormatFeature::kDepthStencilAttachment) && !HasDepthComponent(candidate))
			continue;
		return candidate;
	}
	return Format::kUndefined;
}

template <>
std::string_view Device<kMetal>::GetName() const
{
	return myDevice->name()->utf8String();
}

template <>
void Device<kMetal>::WaitIdle() const
{
	ZoneScopedN("Device::WaitIdle");

	for (const auto& [type, queue] : myQueues)
	{
		auto access = queue->Read();
		for (const auto& [deviceQueue, syncInfo] : access->queues)
			deviceQueue.WaitIdle();
	}
}

template <>
void Device<kMetal>::InternalCreateQueues()
{
	ZoneScopedN("Device::InternalCreateQueues");

	// a queue of its own each queue type, in its family (see the constructor), with its own timeline: a Metal 4 command
	// queue each (Metal makes any number, and Apple's gpus run independent queues' work concurrently; no copy engine is
	// exposed, so the transfer queue's gain is uploads that don't wait behind the frames' work). an encoder's barrier
	// after its queue's work doesn't cross queues: their timelines' waits order them (Queue::Submit has the queue wait for
	// another queue's)
	constexpr std::array kQueueTypes{
		std::pair{kQueueTypeGraphics, "Graphics"}, std::pair{kQueueTypeCompute, "Compute"}, std::pair{kQueueTypeTransfer, "Transfer"}};
	auto& queues = GetQueues();
	for (uint32_t familyIt = 0; familyIt < kQueueTypes.size(); familyIt++)
	{
		const auto [type, name] = kQueueTypes[familyIt];
		auto context = std::make_shared<QueueTimelineContext<kMetal>>(std::make_shared<QueueTimelineContextData<kMetal>>(
			Semaphore<kMetal>{SemaphoreCreateDesc<kMetal>{
				CreateDeviceObjectCreateDesc(std::format("{} Queue Timeline Semaphore", name)), SemaphoreType::kTimeline}},
			uint64_t{},
			uint32_t{},
			core::CircularContainer<QueueContext<kMetal>>{}));
		{
			auto data = context->Write();
			data->queues = std::vector<QueueContext<kMetal>>(1);
			data->queueFamilyIndex = familyIt;
			auto& [queue, syncInfo] = data->queues.FetchAdd();
			queue = Queue<kMetal>(QueueCreateDesc<kMetal>{
				CreateDeviceObjectCreateDesc(std::format("{} Queue 0", name)),
				0,
				familyIt,
				static_cast<uint32_t>(GetQueueFamilies()[familyIt].timestampValidBits > 0)});
		}
		queues.emplace(type, context);
	}
}

template <>
void Device<kMetal>::InternalCreatePipeline(std::vector<DescriptorPoolSize>&& descriptorPoolSizes)
{
	ZoneScopedN("Device::InternalCreatePipeline");

	myPipeline = Pipeline<kMetal>(PipelineCreateDesc<kMetal>{
		CreateDeviceObjectCreateDesc("Pipeline"),
		(std::get<std::filesystem::path>(core::Application::Get()->GetEnv().variables["UserProfilePath"]) / "pipeline.metal.cache").string(),
		std::move(descriptorPoolSizes)});
}

} // namespace rhi
