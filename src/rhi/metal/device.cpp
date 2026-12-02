// the Metal backend's device: an MTL::Device (the instance's, retained, checked for Metal 4), a queue family of one
// queue for each queue type (graphics, compute, transfer: an MTL4CommandQueue each, see InternalCreateQueues), and the
// pipeline
#include <rhi/metal/backend.h>

#include <rhi/crashreport.h>
#include <rhi/device.h>
#include <rhi/rhi.h>
#include <rhi/unsupported.h>

#include <core/application.h>
#include <core/assert.h>
#include <core/profiling.h>

#include <algorithm>
#include <cstdlib>
#include <array>
#include <filesystem>
#include <format>
#include <memory>
#include <mutex>
#include <print>
#include <string>
#include <string_view>
#include <utility>
#include <variant>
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

// an install's archive, beside its precompiled shaders (scripts/package.ps1 records it)
constexpr const char* kArchiveFileName = "pipelines.mtl4archive";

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

	// recording the pipelines into an archive (scripts/package.ps1): the compiler's serializer, every pipeline compiled
	// (none from an archive then), its binaries alone (with its descriptors too the archive fails to serialize, saying
	// nothing: they're for serializeAsPipelinesScript)
	if (const char* record = std::getenv("SPEEDO_METAL_ARCHIVE_RECORD"); record != nullptr && *record != '\0')
	{
		auto* serializerDescriptor = MTL4::PipelineDataSetSerializerDescriptor::alloc()->init();
		serializerDescriptor->setConfiguration(MTL4::PipelineDataSetSerializerConfigurationCaptureBinaries);
		serializer = device->newPipelineDataSetSerializer(serializerDescriptor);
		serializerDescriptor->release();
		ENSUREF(serializer != nullptr, "Failed to create a Metal 4 pipeline data set serializer");
		recordPath = record;
	}
	auto* compilerDescriptor = MTL4::CompilerDescriptor::alloc()->init();
	compilerDescriptor->setLabel(NS::String::string("Compiler", NS::UTF8StringEncoding));
	if (serializer != nullptr)
		compilerDescriptor->setPipelineDataSetSerializer(serializer);
	compiler = device->newCompiler(compilerDescriptor, &error);
	compilerDescriptor->release();
	ENSUREF(compiler != nullptr, "Failed to create a Metal 4 compiler: {}", ErrorText(error));

	// the archive pipelines come from: SPEEDO_METAL_ARCHIVE's, else an install's beside its precompiled shaders (the
	// application's ShaderPath: a checkout's sources have none)
	if (serializer != nullptr)
		return;
	std::filesystem::path path;
	if (const char* named = std::getenv("SPEEDO_METAL_ARCHIVE"); named != nullptr && *named != '\0')
		path = named;
	else if (auto application = core::Application::Get(); application != nullptr)
		if (auto shaders = application->GetEnv().variables.find("ShaderPath"); shaders != application->GetEnv().variables.end())
			if (const auto* shaderPath = std::get_if<std::filesystem::path>(&shaders->second))
				path = *shaderPath / kArchiveFileName;
	std::error_code exists;
	if (path.empty() || !std::filesystem::exists(path, exists))
		return;
	NS::AutoreleasePool* pool = NS::AutoreleasePool::alloc()->init();
	auto* url = NS::URL::fileURLWithPath(NS::String::string(path.string().c_str(), NS::UTF8StringEncoding));
	archive = device->newArchive(url, &error);
	pool->release();
	ENSUREF(archive != nullptr, "Failed to load the Metal 4 archive {}: {}", path.string(), ErrorText(error));
}

AllocatorObject::~AllocatorObject()
{
	if (serializer != nullptr)
	{
		NS::AutoreleasePool* pool = NS::AutoreleasePool::alloc()->init();
		auto* url = NS::URL::fileURLWithPath(NS::String::string(recordPath.c_str(), NS::UTF8StringEncoding));
		NS::Error* error = nullptr;
		ENSUREF(serializer->serializeAsArchiveAndFlushToURL(url, &error), "Failed to write the Metal 4 archive {}: {}", recordPath, ErrorText(error));
		pool->release();
		std::println("Metal 4 archive: {} pipelines recorded into {}", archiveMisses.load(), recordPath);
		serializer->release();
	}
	// what the archive missed: a pipeline the packaged scenes didn't make, or a gpu it wasn't made for
	if (archive != nullptr)
	{
		if (archiveMisses.load() > 0)
			std::println(
				"Metal 4 archive: {} of {} pipelines missed it and were compiled", archiveMisses.load(), archiveHits.load() + archiveMisses.load());
		archive->release();
	}
	if (instancePipeline != nullptr)
		instancePipeline->release();
	compiler->release();
	residencySet->release();
}

MTL::ComputePipelineState* NewComputePipeline(MTL::Device* device, const MTL4::ComputePipelineDescriptor* descriptor, std::string_view name)
{
	auto& allocator = DeviceOf(device);
	NS::Error* error = nullptr;
	if (allocator.archive != nullptr)
		if (auto* state = allocator.archive->newComputePipelineState(descriptor, &error); state != nullptr)
		{
			allocator.archiveHits++;
			return state;
		}
	allocator.archiveMisses++;
	error = nullptr;
	auto* state = allocator.compiler->newComputePipelineState(descriptor, nullptr, &error);
	ENSUREF(state != nullptr, "Failed to make {}'s Metal compute pipeline: {}", name, ErrorText(error));
	return state;
}

MTL::RenderPipelineState* NewRenderPipeline(MTL::Device* device, const MTL4::RenderPipelineDescriptor* descriptor, std::string_view name)
{
	auto& allocator = DeviceOf(device);
	NS::Error* error = nullptr;
	if (allocator.archive != nullptr)
		if (auto* state = allocator.archive->newRenderPipelineState(descriptor, &error); state != nullptr)
		{
			allocator.archiveHits++;
			return state;
		}
	allocator.archiveMisses++;
	error = nullptr;
	auto* state = allocator.compiler->newRenderPipelineState(descriptor, nullptr, &error);
	ENSUREF(state != nullptr, "{}: Failed to make a Metal render pipeline: {}", name, ErrorText(error));
	return state;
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
	// Metal 4, which the backend is on throughout (docs/backends-plan.md, "Metal 4"), told to the user where the device lacks
	// it (rhi::Unsupported), before its first Metal 4 object (the residency set, which Metal's api validation asserts on
	// otherwise): a macOS virtual machine's paravirtual gpu, CI's runner's for one (docs/notes/build.md, "CI")
	REQUIREF(
		myDevice->supportsFamily(MTL::GPUFamilyMetal4),
		"This Mac's GPU, {}, doesn't support Metal 4 (MTLGPUFamilyMetal4), which Speedo draws with. Every Mac with Apple "
		"silicon that runs macOS 27 has it, but a macOS virtual machine's GPU doesn't: run Speedo on the Mac itself.",
		myDevice->name()->utf8String());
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
	std::swap(mySharedQueueFamilies, other.mySharedQueueFamilies);
	std::swap(myQueues, other.myQueues);
	std::swap(myPipeline, other.myPipeline);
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
		.accelerationStructureScratchAlignment = kScratchAlignment,
		.asyncCompute = GetDesc().asyncCompute,
		.imageLayouts = false};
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
