#include <rhi/queue.h>
#include <rhi/device.h>
#include <rhi/instance.h>
#include <rhi/rhi.h>
#include <rhi/vulkan/crashreport.h>
#include <rhi/vulkan/utils.h>

#include <algorithm>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(Queue<kVk>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(Queue<kVk>);

// (SubmitCallbacks, Submit and the command pools are every backend's, in queue.inl)

template <>
std::unique_ptr<CommandPool<kVk>> Queue<kVk>::InternalCreatePool(std::string_view name) const
{
	return std::make_unique<CommandPool<kVk>>(CommandPoolCreateDesc<kVk>{
		SuperType::CreateDeviceObjectCreateDesc(name),
		VK_COMMAND_POOL_CREATE_TRANSIENT_BIT | VK_COMMAND_POOL_CREATE_RESET_COMMAND_BUFFER_BIT,
		GetDesc().queueFamilyIndex,
		myQueue});
}

template <>
Queue<kVk>::Queue(
	CreateDescType&& desc,
	QueueHandle<kVk>&& handle)
	: DeviceObject<Queue<kVk>>(std::forward<CreateDescType>(desc))
	, myQueue(std::forward<QueueHandle<kVk>>(handle))
	, myTimeline(SemaphoreCreateDesc<kVk>{
		  SuperType::CreateDeviceObjectCreateDesc(std::format("{} Timeline Semaphore", GetDesc().name)), SemaphoreType::kTimeline})
{
	static_assert(
		static_cast<uint32_t>(kQueueFamilyFlagBitsGraphics) ==
		static_cast<uint32_t>(VK_QUEUE_GRAPHICS_BIT));
	static_assert(
		static_cast<uint32_t>(kQueueFamilyFlagBitsCompute) ==
		static_cast<uint32_t>(VK_QUEUE_COMPUTE_BIT));
	static_assert(
		static_cast<uint32_t>(kQueueFamilyFlagBitsTransfer) ==
		static_cast<uint32_t>(VK_QUEUE_TRANSFER_BIT));
	static_assert(
		static_cast<uint32_t>(kQueueFamilyFlagBitsSparseBinding) ==
		static_cast<uint32_t>(VK_QUEUE_SPARSE_BINDING_BIT));
	static_assert(
		static_cast<uint32_t>(kQueueFamilyFlagBitsVideoDecode) ==
		static_cast<uint32_t>(VK_QUEUE_VIDEO_DECODE_BIT_KHR));
	static_assert(
		static_cast<uint32_t>(kQueueFamilyFlagBitsVideoEncode) ==
		static_cast<uint32_t>(VK_QUEUE_VIDEO_ENCODE_BIT_KHR));

#if (SPEEDO_PROFILING_LEVEL > 0)
	// a ring of timestamps: kProfilerTimestampCount, or as many as the device's query pools hold (KosmicKrisp's are Metal
	// counter heaps: DeviceLimits::maxTimestampQueryCount). its setup's command buffer from a pool of its own, gone once it
	// ran (the profiler waits for it)
	if (GetDesc().supportsProfiling)
	{
		auto setupPool = InternalCreatePool(std::format("{} Profiler Setup CommandPool", GetDesc().name));
		myProfiler = std::make_unique<GpuProfiler<kVk>>(
			QueryPool<kVk>(QueryPoolCreateDesc<kVk>{
				SuperType::CreateDeviceObjectCreateDesc(std::format("{} Profiler", GetDesc().name)),
				std::min(kProfilerTimestampCount, this->GetDevice().GetLimits().maxTimestampQueryCount)}),
			myQueue,
			setupPool->Allocate(),
			GetDesc().name);
	}
#endif
}

template <>
Queue<kVk>::Queue(QueueCreateDesc<kVk>&& queueDesc)
	: Queue(
		std::forward<QueueCreateDesc<kVk>>(queueDesc),
		// read from queueDesc, not GetDesc(): this runs before the delegated constructor has initialized the base
		[&queueDesc]
		{
			QueueHandle<kVk> queue;
			vkGetDeviceQueue(
				queueDesc.device,
				queueDesc.queueFamilyIndex,
				queueDesc.queueIndex,
				&queue);
			Track(queueDesc.device, VK_OBJECT_TYPE_QUEUE, queue, GetDebugName(queueDesc));
			return queue;
		}())
{}

template <>
Queue<kVk>::~Queue()
{
	ZoneScopedN("Queue::~Queue()");

	myProfiler.reset();

	ASSERT(myTimelineCallbacks.size_approx() == 0);

	InternalDestroyPools();

	// queues are owned by the device, and only stop being tracked
	if (IsValid())
		Untrack(VK_OBJECT_TYPE_QUEUE, myQueue);
}

// (Submit, Present, the pools' leases and the gpu profiler's scopes are every backend's, in queue.inl)

template <>
void Queue<kVk>::InternalSubmit()
{
	ZoneScopedN("Queue::InternalSubmit");

	if (myPendingSubmits.empty())
		return;

	myScratchMemory.resize(
		(sizeof(VkSubmitInfo) + sizeof(VkTimelineSemaphoreSubmitInfo)) *
		myPendingSubmits.size());

	auto* timelineBegin =
		reinterpret_cast<VkTimelineSemaphoreSubmitInfo*>(myScratchMemory.data());
	auto* timelinePtr = timelineBegin;

	uint64_t maxTimelineValue = 0ULL;

	for (const auto& pendingSubmit : myPendingSubmits)
	{
		auto& timelineInfo = *(timelinePtr++);

		timelineInfo.sType = VK_STRUCTURE_TYPE_TIMELINE_SEMAPHORE_SUBMIT_INFO;
		timelineInfo.pNext = nullptr;
		timelineInfo.waitSemaphoreValueCount = pendingSubmit.waitSemaphoreValues.size();
		timelineInfo.pWaitSemaphoreValues = pendingSubmit.waitSemaphoreValues.data();
		timelineInfo.signalSemaphoreValueCount = pendingSubmit.signalSemaphoreValues.size();
		timelineInfo.pSignalSemaphoreValues = pendingSubmit.signalSemaphoreValues.data();

		maxTimelineValue = std::max<uint64_t>(maxTimelineValue, pendingSubmit.timelineValue);

		myTimelineCallbacks.enqueue(std::make_tuple(pendingSubmit.callbacks, maxTimelineValue));
	}

	auto* submitBegin = reinterpret_cast<VkSubmitInfo*>(timelinePtr);
	auto* submitPtr = submitBegin;
	timelinePtr = timelineBegin;

	// the wait stages in vulkan's terms, alive until the submit
	std::vector<std::vector<VkPipelineStageFlags>> waitDstStageMasks;
	waitDstStageMasks.reserve(myPendingSubmits.size());

	for (const auto& pendingSubmit : myPendingSubmits)
	{
		auto& submitInfo = *(submitPtr++);

		auto& stageMasks = waitDstStageMasks.emplace_back();
		stageMasks.reserve(pendingSubmit.waitDstStageMasks.size());
		for (auto stages : pendingSubmit.waitDstStageMasks)
			stageMasks.push_back(vk::ToVk(stages));

		submitInfo.sType = VK_STRUCTURE_TYPE_SUBMIT_INFO;
		submitInfo.pNext = timelinePtr++;
		submitInfo.waitSemaphoreCount = pendingSubmit.waitSemaphores.size();
		submitInfo.pWaitSemaphores = pendingSubmit.waitSemaphores.data();
		submitInfo.pWaitDstStageMask = stageMasks.data();
		submitInfo.signalSemaphoreCount = pendingSubmit.signalSemaphores.size();
		submitInfo.pSignalSemaphores = pendingSubmit.signalSemaphores.data();
		submitInfo.commandBufferCount = pendingSubmit.commandBuffers.size();
		submitInfo.pCommandBuffers = pendingSubmit.commandBuffers.data();
	}

	// (no fence: the submits signal the queue's timeline, which is what is waited for)
	{
		ZoneScopedN("Queue::Submit::vkQueueSubmit");

		VK_CHECK(vkQueueSubmit(
			myQueue,
			myPendingSubmits.size(),
			submitBegin,
			VK_NULL_HANDLE),
			reinterpret_cast<uintptr_t>(myQueue));
	}

	{
		uint32_t commandBufferCount = 0;
		for (const auto& pendingSubmit : myPendingSubmits)
			commandBufferCount += static_cast<uint32_t>(pendingSubmit.commandBuffers.size());
		vk::crash::OnSubmit(myQueue, commandBufferCount, maxTimelineValue);
	}

	gSubmitCount.fetch_add(1, std::memory_order_relaxed);
	gSubmitBatchCount.fetch_add(myPendingSubmits.size(), std::memory_order_relaxed);

	myPendingSubmits.clear();
}

template <>
void Queue<kVk>::InternalWaitIdle() const
{
	ZoneScopedN("Queue::WaitIdle");

	VK_CHECK(vkQueueWaitIdle(myQueue), reinterpret_cast<uintptr_t>(myQueue));
}

template <>
QueueHostSyncInfo<kVk> Queue<kVk>::InternalPresent(PresentResult* presentResult)
{
	ZoneScopedN("Queue::Present");

	static bool gSupportsPresentFence = GetDevice().SupportsFeature(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SWAPCHAIN_MAINTENANCE_1_FEATURES_KHR, GetInstance());
	// the presents' ids (see Swapchain::PreparePresent): VK_KHR_present_id2's where the device has it, else VK_KHR_present_id's
	static bool gSupportsPresentId2 = GetDevice().SupportsFeature(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_ID_2_FEATURES_KHR, GetInstance());
	static bool gSupportsPresentId = gSupportsPresentId2 || GetDevice().SupportsFeature(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_ID_FEATURES_KHR, GetInstance());

	const auto swapchainCount = static_cast<uint32_t>(myPendingPresent.swapchains.size());
	ENSURE(swapchainCount > 0);
	ENSURE(myPendingPresent.imageIndices.size() == swapchainCount);
	ENSURE(!gSupportsPresentId || myPendingPresent.presentIds.size() == swapchainCount);

	// one present fence per swapchain (VkSwapchainPresentFenceInfoEXT takes an array matching pSwapchains)
	QueueHostSyncInfo<kVk> result;
	std::vector<FenceHandle<kVk>> presentFences;
	if (gSupportsPresentFence)
	{
		result.fences.reserve(swapchainCount);
		presentFences.reserve(swapchainCount);
		for (uint32_t swapchainIt = 0; swapchainIt < swapchainCount; swapchainIt++)
		{
			auto& fence = result.fences.emplace_back(FenceCreateDesc<kVk>{SuperType::CreateDeviceObjectCreateDesc("presentFence")});
			presentFences.push_back(fence.GetHandle());
		}
	}

	VkSwapchainPresentFenceInfoKHR presentFenceInfo{.sType=VK_STRUCTURE_TYPE_SWAPCHAIN_PRESENT_FENCE_INFO_EXT};
	presentFenceInfo.swapchainCount = swapchainCount;
	presentFenceInfo.pFences = presentFences.data();

	void* presentFenceInfoPtr = 
		gSupportsPresentFence ?
			reinterpret_cast<void*>(&presentFenceInfo) :
			nullptr;

	VkPresentIdKHR presentId{.sType=VK_STRUCTURE_TYPE_PRESENT_ID_KHR};
	presentId.pNext = presentFenceInfoPtr;
	presentId.swapchainCount = myPendingPresent.swapchains.size();
	presentId.pPresentIds = gSupportsPresentId ? myPendingPresent.presentIds.data() : nullptr;

	void* presentIdPtr = 
		gSupportsPresentId ?
			reinterpret_cast<void*>(&presentId) :
			nullptr;

	// a VkPresentId2KHR only where they have ids, which each swapchain has where its surface supports them: none or all
	// (VUID-VkPresentId2KHR-None-10820)
	VkPresentId2KHR presentId2{.sType = VK_STRUCTURE_TYPE_PRESENT_ID_2_KHR};
	if (gSupportsPresentId2)
	{
		auto withIds = static_cast<uint32_t>(std::ranges::count_if(myPendingPresent.presentIds, [](uint64_t id) { return id != 0; }));
		ENSUREF(
			withIds == 0 || withIds == swapchainCount,
			"a present of {} swapchains, {} of them with present ids: their surfaces differ in VK_KHR_present_id2's support",
			swapchainCount, withIds);
		presentId2.pNext = presentFenceInfoPtr;
		presentId2.swapchainCount = swapchainCount;
		presentId2.pPresentIds = myPendingPresent.presentIds.data();
		presentIdPtr = withIds != 0 ? reinterpret_cast<void*>(&presentId2) : nullptr;
	}

	VkPresentInfoKHR presentInfo{.sType=VK_STRUCTURE_TYPE_PRESENT_INFO_KHR};
	presentInfo.pNext = (presentIdPtr != nullptr) ? presentIdPtr : presentFenceInfoPtr;
	presentInfo.waitSemaphoreCount = myPendingPresent.waitSemaphores.size();
	presentInfo.pWaitSemaphores = myPendingPresent.waitSemaphores.data();
	presentInfo.swapchainCount = myPendingPresent.swapchains.size();
	presentInfo.pSwapchains = myPendingPresent.swapchains.data();
	presentInfo.pImageIndices = myPendingPresent.imageIndices.data();
	presentInfo.pResults = myPendingPresent.results.data();

	{
		ZoneScopedN("Queue::Present::vkQueuePresentKHR");
		// out of date / suboptimal are expected while resizing: reported through result, so the swapchain can be recreated
		auto vkResult = vkQueuePresentKHR(myQueue, &presentInfo);
		if (vkResult != VK_SUBOPTIMAL_KHR && vkResult != VK_ERROR_OUT_OF_DATE_KHR &&
			vkResult != VK_ERROR_FULL_SCREEN_EXCLUSIVE_MODE_LOST_EXT)
			VK_CHECK(vkResult, reinterpret_cast<uintptr_t>(myQueue));
		if (presentResult != nullptr)
			*presentResult = vk::ToPresentResult(vkResult);
	}

	myPendingPresent = {};

	return result;
}

} // namespace rhi
