// the Metal backend's queue: a Metal 4 command queue (docs/backends-plan.md, Metal 4 step 4), and its submissions on the
// timelines (shared events, which the queue itself waits for and signals), each submission's command buffers committed
// together, their completions and any failure reported by the commit's feedback
#include <rhi/metal/backend.h>

#include <rhi/crashreport.h>
#include <rhi/device.h>
#include <rhi/queue.h>
#include <rhi/rhi.h>

#include <core/assert.h>
#include <core/profiling.h>

#include <algorithm>
#include <cstdio>
#include <format>
#include <memory>
#include <mutex>
#include <print>
#include <string>
#include <utility>
#include <vector>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(Queue<kMetal>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(Queue<kMetal>);

namespace queue
{

// a commit's feedback (on Metal's thread once its command buffers are done): their completions marked, or a failure
// printed and then the crash report's (rhi::CrashFatal: a failed command buffer is Vulkan's lost device, its signals never
// run), which ends the process. Metal 4's feedback names no encoder: the command buffers' labels and the passes they
// recorded stand in
static MTL4::CommitOptions* NewFeedback(std::vector<std::shared_ptr<metal::Completion>>&& completions, std::string&& what)
{
	auto* options = MTL4::CommitOptions::alloc()->init();
	options->addFeedbackHandler(
		[completions = std::move(completions), what = std::move(what)](MTL4::CommitFeedback* feedback)
		{
			if (NS::Error* error = feedback->error(); error != nullptr)
			{
				auto text = [](NS::String* string) { return string != nullptr ? string->utf8String() : "(none)"; };
				const std::string result = std::format("{} (code {})", text(error->localizedDescription()), error->code());
				std::println(stderr, "Metal: {} failed: {}", what, result);
				std::fflush(stderr);
				CrashFatal(result, what + " failed");
			}
			for (const auto& completion : completions)
				completion->done.store(true, std::memory_order_release);
		});
	return options;
}

} // namespace queue

template <>
Queue<kMetal>::Queue(CreateDescType&& desc, QueueHandle<kMetal>&& handle)
	: DeviceObject<Queue<kMetal>>(std::forward<CreateDescType>(desc))
	, myQueue(std::forward<QueueHandle<kMetal>>(handle))
	, myPools({
		  CommandPool<kMetal>(CommandPoolCreateDesc<kMetal>{
			  SuperType::CreateDeviceObjectCreateDesc("CommandPool 0"), 0, GetDesc().queueFamilyIndex, myQueue}),
		  CommandPool<kMetal>(CommandPoolCreateDesc<kMetal>{
			  SuperType::CreateDeviceObjectCreateDesc("CommandPool 1"), 0, GetDesc().queueFamilyIndex, myQueue}),
	  })
{
	// what the argument buffers reference made resident on it (see metal::ResidencySetOf)
	myQueue->addResidencySet(metal::ResidencySetOf(myQueue->device()));
#if (SPEEDO_PROFILING_LEVEL > 0)
	// a heap of 4096 timestamps, as Vulkan's backend has a pool of (a frame writes about 40). no setup command buffer:
	// the first timestamp is the device's (sampleTimestamps)
	if (GetDesc().supportsProfiling)
		myProfiler = std::make_unique<GpuProfiler<kMetal>>(
			QueryPool<kMetal>(QueryPoolCreateDesc<kMetal>{
				SuperType::CreateDeviceObjectCreateDesc(std::format("{} Profiler", GetDesc().name)), 4096}),
			myQueue,
			nullptr,
			GetDesc().name);
#endif
}

template <>
Queue<kMetal>::Queue(QueueCreateDesc<kMetal>&& queueDesc)
	: Queue(
		std::forward<QueueCreateDesc<kMetal>>(queueDesc),
		// read from queueDesc, not GetDesc(): this runs before the delegated constructor has initialized the base
		[&queueDesc]
		{
			auto* descriptor = MTL4::CommandQueueDescriptor::alloc()->init();
			descriptor->setLabel(NS::String::string(queueDesc.name.c_str(), NS::UTF8StringEncoding));
			NS::Error* error = nullptr;
			MTL4::CommandQueue* queue = queueDesc.device->newMTL4CommandQueue(descriptor, &error);
			descriptor->release();
			ENSUREF(
				queue != nullptr,
				"Failed to create a Metal 4 command queue: {}",
				error != nullptr ? error->localizedDescription()->utf8String() : "(no error)");
			return queue;
		}())
{}

template <>
void Queue<kMetal>::Swap(Queue& other) noexcept
{
	DeviceObject<Queue<kMetal>>::Swap(other);
	std::swap(myQueue, other.myQueue);
	std::swap(myPools, other.myPools);
	std::swap(myPendingSubmits, other.myPendingSubmits);
	std::swap(myScratchMemory, other.myScratchMemory);
	std::swap(myTimelineCallbacks, other.myTimelineCallbacks);
	std::swap(myProfiler, other.myProfiler);
}

template <>
Queue<kMetal>::Queue(Queue<kMetal>&& other) noexcept
{
	Swap(other);
}

template <>
Queue<kMetal>& Queue<kMetal>::operator=(Queue<kMetal>&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
Queue<kMetal>::~Queue()
{
	ZoneScopedN("Queue::~Queue()");

	myProfiler.reset();
	ASSERT(myTimelineCallbacks.size_approx() == 0);
	if (!IsValid())
		return;

	// the pools first: their command buffers are this queue's
	myPools = {};
	myQueue->release();
}

template <>
QueueHostSyncInfo<kMetal> Queue<kMetal>::Submit()
{
	ZoneScopedN("Queue::Submit");

	uint64_t maxTimelineValue = 0;
	// what was made or released since the last submit, resident or not before the command buffers that use it run
	metal::CommitResidency(myQueue->device());
	NS::AutoreleasePool* pool = NS::AutoreleasePool::alloc()->init();
	for (auto& submit : myPendingSubmits)
	{
		// the waits, on the queue: what is committed after them waits. binary semaphores are null (the swapchain's
		// acquires and presents: the queue orders them, see Present) and skipped
		for (size_t waitIt = 0; waitIt < submit.waitSemaphores.size(); waitIt++)
			if (submit.waitSemaphores[waitIt] != nullptr)
				myQueue->wait(submit.waitSemaphores[waitIt], submit.waitSemaphoreValues[waitIt]);

		if (!submit.commandBuffers.empty())
		{
			std::vector<MTL4::CommandBuffer*> commandBuffers;
			std::vector<std::shared_ptr<metal::Completion>> completions;
			std::string what;
			commandBuffers.reserve(submit.commandBuffers.size());
			completions.reserve(submit.commandBuffers.size());
			for (auto* object : submit.commandBuffers)
			{
				object->EndEncoders();
				if (!object->ended)
				{
					object->WritePendingTimestamps(nullptr);
					object->commandBuffer->endCommandBuffer();
					object->ended = true;
				}
				commandBuffers.push_back(object->commandBuffer);
				completions.push_back(object->completion);
				object->committed = true;
				auto* label = object->commandBuffer->label();
				what += std::format(
					"{}command buffer \"{}\"{}",
					what.empty() ? "" : "; ",
					label != nullptr ? label->utf8String() : "",
					object->passes.empty() ? "" : std::format(" (passes {})", object->passes));
			}
			auto* options = queue::NewFeedback(std::move(completions), std::move(what));
			myQueue->commit(commandBuffers.data(), commandBuffers.size(), options);
			options->release();
		}

		// the signals, on the queue: once what was committed before them is done
		for (size_t signalIt = 0; signalIt < submit.signalSemaphores.size(); signalIt++)
			if (submit.signalSemaphores[signalIt] != nullptr)
				myQueue->signalEvent(submit.signalSemaphores[signalIt], submit.signalSemaphoreValues[signalIt]);

		// the crash report's log of submits (Metal's backend has no hook of its own in it)
		CrashSubmit(reinterpret_cast<uint64_t>(myQueue), static_cast<uint32_t>(submit.commandBuffers.size()), submit.timelineValue);

		if (!submit.callbacks.empty())
			myTimelineCallbacks.enqueue({std::move(submit.callbacks), submit.timelineValue});

		maxTimelineValue = std::max(maxTimelineValue, submit.timelineValue);
	}
	pool->release();
	myPendingSubmits.clear();

	return QueueHostSyncInfo<kMetal>{.fences = {}, .maxTimelineValue = maxTimelineValue};
}

template <>
QueueHostSyncInfo<kMetal> Queue<kMetal>::Present(PresentResult* presentResult)
{
	ZoneScopedN("Queue::Present");

	// each swapchain's frame's image copied into its layer's next drawable (waiting for one, as the drawables pace the
	// frames) and presented: the queue waits for the drawable, a command buffer of its own copies into it after the
	// frame's work (the queue orders them: the present's wait semaphores are the swapchain's binary ones, null), and the
	// queue signals the drawable for the present. no drawable within the layer's second: suboptimal, the frame dropped
	// and the swapchain made again
	const auto swapchainCount = myPendingPresent.swapchains.size();
	ENSURE(swapchainCount > 0 && myPendingPresent.imageIndices.size() == swapchainCount);
	auto result = PresentResult::kSuccess;
	NS::AutoreleasePool* pool = NS::AutoreleasePool::alloc()->init();
	auto* device = myQueue->device();
	for (size_t swapchainIt = 0; swapchainIt < swapchainCount; swapchainIt++)
	{
		auto* swapchain = myPendingPresent.swapchains[swapchainIt];
		auto* image = swapchain->textures.at(myPendingPresent.imageIndices[swapchainIt]);
		// the layer's drawables resident on this queue (its own residency set, added at its first present)
		if (swapchain->presentQueue != myQueue)
		{
			myQueue->addResidencySet(swapchain->layer->residencySet());
			swapchain->presentQueue = myQueue;
		}
		CA::MetalDrawable* drawable = nullptr;
		{
			ZoneScopedN("Queue::Present::nextDrawable");
			drawable = swapchain->layer->nextDrawable();
		}
		if (drawable == nullptr)
		{
			result = PresentResult::kSuboptimal;
			continue;
		}
		// the present's id, and its drawable's report once presented (Swapchain::WaitPresent)
		uint64_t presentId = 0;
		{
			std::scoped_lock lock{swapchain->presents->mutex};
			presentId = ++swapchain->presents->submitted;
		}
		drawable->addPresentedHandler(
			[presents = swapchain->presents, presentId](MTL::Drawable* /*presented*/)
			{
				{
					std::scoped_lock lock{presents->mutex};
					presents->presented = std::max(presents->presented, presentId);
				}
				presents->presentedChanged.notify_all();
			});
		myQueue->wait(drawable);
		// the copy's command buffer and allocator released by its feedback, once it's done
		MTL4::CommandAllocator* allocator = device->newCommandAllocator();
		MTL4::CommandBuffer* commandBuffer = device->newCommandBuffer();
		ENSUREF(allocator != nullptr && commandBuffer != nullptr, "Failed to make a present's Metal 4 command buffer");
		commandBuffer->beginCommandBuffer(allocator);
		commandBuffer->setLabel(NS::String::string("Present", NS::UTF8StringEncoding));
		auto* copy = commandBuffer->computeCommandEncoder();
		copy->barrierAfterQueueStages(MTL::StageAll, MTL::StageBlit, MTL4::VisibilityOptionDevice);
		copy->copyFromTexture(image, drawable->texture());
		copy->endEncoding();
		commandBuffer->endCommandBuffer();
		auto* options = MTL4::CommitOptions::alloc()->init();
		options->addFeedbackHandler(
			[commandBuffer, allocator](MTL4::CommitFeedback* feedback)
			{
				if (NS::Error* error = feedback->error(); error != nullptr)
					CrashFatal(error->localizedDescription()->utf8String(), "a present's command buffer failed");
				commandBuffer->release();
				allocator->release();
			});
		const MTL4::CommandBuffer* commandBuffers[] = {commandBuffer};
		myQueue->commit(commandBuffers, 1, options);
		options->release();
		myQueue->signalDrawable(drawable);
		drawable->present();
	}
	pool->release();
	myPendingPresent = {};
	if (presentResult != nullptr)
		*presentResult = result;
	return {};
}

template <>
void Queue<kMetal>::WaitIdle() const
{
	ZoneScopedN("Queue::WaitIdle");

	// an event the queue signals once what was committed to it is done, waited for
	NS::AutoreleasePool* pool = NS::AutoreleasePool::alloc()->init();
	MTL::SharedEvent* idle = myQueue->device()->newSharedEvent();
	ENSUREF(idle != nullptr, "Failed to make a Metal shared event");
	myQueue->signalEvent(idle, 1);
	(void)idle->waitUntilSignaledValue(1, ~uint64_t{0});
	idle->release();
	pool->release();
}

} // namespace rhi
