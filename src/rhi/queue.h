#pragma once

#include <rhi/command.h>
#include <rhi/object.h>
#include <rhi/fence.h>
#include <rhi/gpuprofiler.h>
#include <rhi/capi.h>
#include <rhi/semaphore.h>
#include <rhi/types.h>

#include <core/taskexecutor.h>
#include <core/std_extra.h>

#include <atomic>

#include <cstdint>
#include <deque>
#include <format>
#include <memory>
#include <mutex>
//#include <source_location>
#include <string_view>
#include <tuple>
#include <utility>
#include <vector>

namespace rhi
{

template <GraphicsApi G>
struct QueueFamilyDesc
{
	uint32_t queueCount = 0UL;
	uint32_t flags = 0UL;
	uint32_t timestampValidBits = 0UL;
	Extent3d minImageTransferGranularity{};
};

template <GraphicsApi G>
struct QueueDeviceSyncInfo
{
	std::vector<SemaphoreHandle<G>> waitSemaphores;
	std::vector<PipelineStage> waitDstStageMasks; // one per wait semaphore
	std::vector<uint64_t> waitSemaphoreValues;
	std::vector<SemaphoreHandle<G>> signalSemaphores;
	std::vector<uint64_t> signalSemaphoreValues;
	// These will be passed on and stored internally in the queue to be called after the queue has finished executing the command buffers on the device.
	// They will then be called and deleted through manually calling the Queue::SubmitCallbacks from the host.
	std::vector<core::TaskHandle> callbacks;
};

template <GraphicsApi G>
struct QueueHostSyncInfo
{
	std::vector<Fence<G>> fences;
	uint64_t maxTimelineValue = 0ULL;

	QueueHostSyncInfo<G>& operator|=(QueueHostSyncInfo<G>&& other);
	friend QueueHostSyncInfo<G> operator|(QueueHostSyncInfo<G>&& lhs, QueueHostSyncInfo<G>&& rhs);
};

template <GraphicsApi G>
struct QueueSubmitInfo : QueueDeviceSyncInfo<G>
{
	std::vector<CommandBufferHandle<G>> commandBuffers;
	uint64_t timelineValue = 0ULL;
};

template <GraphicsApi G>
struct QueuePresentInfo
{
	std::vector<SemaphoreHandle<G>> waitSemaphores;
	std::vector<SwapchainHandle<G>> swapchains;
	std::vector<uint32_t> imageIndices;
	std::vector<Result<G>> results;
	std::vector<uint64_t> presentIds;

	QueuePresentInfo<G>& operator|=(QueuePresentInfo<G>&& other);
	friend QueuePresentInfo<G> operator|(QueuePresentInfo<G>&& lhs, QueuePresentInfo<G>&& rhs);
};

enum QueueType : uint8_t
{
	kQueueTypeGraphics = 0,
	kQueueTypeCompute = 1,
	kQueueTypeTransfer = 2,
	kQueueTypeSparseBinding = 3,
	kQueueTypeVideoDecode = 5,
	kQueueTypeVideoEncode = 6
};

constexpr std::array<QueueType, 6> kAllQueueTypes{
	kQueueTypeGraphics,
	kQueueTypeCompute,
	kQueueTypeTransfer,
	kQueueTypeSparseBinding,
	kQueueTypeVideoDecode,
	kQueueTypeVideoEncode};

enum QueueFamilyFlagBits : uint8_t
{
	kQueueFamilyFlagBitsGraphics = 1 << kQueueTypeGraphics,
	kQueueFamilyFlagBitsCompute = 1 << kQueueTypeCompute,
	kQueueFamilyFlagBitsTransfer = 1 << kQueueTypeTransfer,
	kQueueFamilyFlagBitsSparseBinding = 1 << kQueueTypeSparseBinding,
	kQueueFamilyFlagBitsVideoDecode = 1 << kQueueTypeVideoDecode,
	kQueueFamilyFlagBitsVideoEncode = 1 << kQueueTypeVideoEncode
};

template <GraphicsApi G>
struct QueueCreateDesc final : DeviceObjectCreateDesc<G>
{
	uint32_t queueIndex = 0UL;
	uint32_t queueFamilyIndex : 31;
	uint32_t supportsProfiling : 1;
};

template <GraphicsApi G>
class Queue;

template <GraphicsApi G>
struct ObjectTraits<Queue<G>>
{
	using CreateDescType = QueueCreateDesc<G>;
};

// a command pool leased from a queue (Queue::AcquirePool): one thread's at a time while it is held, and handed back as
// the lease goes, after everything recorded from it was submitted (or dropped). the queue hands it out again once the
// gpu is done with what was recorded from it
template <GraphicsApi G>
class CommandPoolLease final
{
public:
	constexpr CommandPoolLease() noexcept = default;
	CommandPoolLease(Queue<G>& queue, std::unique_ptr<CommandPool<G>>&& pool) noexcept
		: myQueue(&queue)
		, myPool(std::move(pool))
	{}
	CommandPoolLease(CommandPoolLease&& other) noexcept
		: myQueue(std::exchange(other.myQueue, nullptr))
		, myPool(std::move(other.myPool))
	{}
	CommandPoolLease(const CommandPoolLease&) = delete;
	~CommandPoolLease() { Return(); }

	[[maybe_unused]] CommandPoolLease& operator=(CommandPoolLease&& other) noexcept
	{
		Return();
		myQueue = std::exchange(other.myQueue, nullptr);
		myPool = std::move(other.myPool);
		return *this;
	}
	CommandPoolLease& operator=(const CommandPoolLease&) = delete;

	[[nodiscard]] explicit operator bool() const noexcept { return myPool != nullptr; }
	[[nodiscard]] CommandPool<G>& operator*() const noexcept { return *myPool; }
	[[nodiscard]] CommandPool<G>* operator->() const noexcept { return myPool.get(); }

	// hands the pool back now (the destructor does)
	void Return() noexcept;

private:
	Queue<G>* myQueue = nullptr;
	std::unique_ptr<CommandPool<G>> myPool;
};

// a queue type's queue and state (Device::GetQueue): the backend's queue, the timeline its submits signal, each with the
// timeline's next value, the callbacks to run as the timeline reaches their submits', the queue's gpu scopes, and the
// command pools recorded from for it. any thread's: it locks for itself, a submit (its value taken and its commands
// sent together, so that the timeline's values are submitted in order), a present and a wait each at a time, and the
// pools apart. what a thread records it records from a pool it leased, unlocked
template <GraphicsApi G>
class Queue final : public DeviceObject<Queue<G>>
{
public:
	using SuperType = DeviceObject<Queue<G>>;
	using CreateDescType = ObjectTraits<Queue<G>>::CreateDescType;

	explicit Queue(CreateDescType&& queueDesc);
	Queue(const Queue&) = delete;
	~Queue();

	Queue& operator=(const Queue&) = delete;
	[[nodiscard]] operator auto() const noexcept { return myQueue; }//NOLINT(google-explicit-constructor)

	[[nodiscard]] uint32_t GetQueueFamilyIndex() const noexcept { return this->GetDesc().queueFamilyIndex; }

	// the timeline, and the value of the last submit: what all the queue's work submitted so far is done by
	[[nodiscard]] const Semaphore<G>& GetSemaphore() const noexcept { return myTimeline; }
	[[nodiscard]] uint64_t GetSubmittedValue() const noexcept { return mySubmittedValue.load(std::memory_order_acquire); }
	// the waits of a submission (on any queue) that runs after all this queue's work submitted so far
	[[nodiscard]] QueueDeviceSyncInfo<G> AfterSubmitted(PipelineStage stages = PipelineStage::kAllCommands) const;

	// submits commands (each ended if it is still recording, and handed back to its pool), with syncInfo's waits, its
	// signals (of other semaphores than the timeline) and its callbacks, signaling the timeline with its next value, which
	// is returned. commands may be none: a submission that only waits and signals
	[[maybe_unused]] uint64_t Submit(QueueDeviceSyncInfo<G>&& syncInfo, std::vector<CommandBuffer<G>>&& commands);
	[[maybe_unused]] uint64_t Submit(QueueDeviceSyncInfo<G>&& syncInfo, CommandBuffer<G>&& commands);
	[[maybe_unused]] uint64_t Submit(QueueDeviceSyncInfo<G>&& syncInfo);

	// presents. presentResult (optional) receives the result, e.g. to recreate an out of date swapchain
	[[maybe_unused]] QueueHostSyncInfo<G> Present(QueuePresentInfo<G>&& present, PresentResult* presentResult = nullptr);

	void WaitIdle() const;

	// hands the executor the callbacks of the submits the timeline is past (timelineValue: the timeline's, or more to run
	// them all, the gpu idle)
	bool SubmitCallbacks(core::TaskExecutor& executor, uint64_t timelineValue) const;
	bool SubmitCallbacks(core::TaskExecutor& executor) const { return SubmitCallbacks(executor, myTimeline.GetValue()); }

	// a command pool of the queue's family, the caller's alone until the lease goes: one the gpu is done with (the timeline
	// has reached the value submitted last when it was handed back), reset, or a new one. any thread
	[[nodiscard]] CommandPoolLease<G> AcquirePool();
	// how many pools the queue has made: as many as were ever in use at once (leased, or waiting for the gpu)
	[[nodiscard]] uint32_t GetPoolCount() const
	{
		std::scoped_lock lock(myPoolMutex);
		return myPoolCount;
	}

	// totals over all queues: gpu submits (vkQueueSubmit calls), and the submit batches (VkSubmitInfos) they carried
	[[nodiscard]] static uint64_t GetSubmitCount() noexcept { return gSubmitCount.load(std::memory_order_relaxed); }
	[[nodiscard]] static uint64_t GetSubmitBatchCount() noexcept { return gSubmitBatchCount.load(std::memory_order_relaxed); }

	// the queue's gpu scopes (see GpuProfiler, GPU_SCOPE): null in builds that don't profile, or for a queue family
	// without timestamps
	[[nodiscard]] GpuProfiler<G>* GetProfiler() const noexcept { return myProfiler.get(); }
	template <SourceLocationData Location>
	[[nodiscard]] typename GpuProfiler<G>::Scope CreateGpuScope(CommandBufferHandle<G> cmd);

private:
	friend class CommandPoolLease<G>;

	Queue(
		CreateDescType&& queueDesc,
		QueueHandle<G>&& handle);

	// the backend's: the pending submits sent, the pending present presented, the queue waited for, and a command pool
	// of its family made
	void InternalSubmit();
	[[nodiscard]] QueueHostSyncInfo<G> InternalPresent(PresentResult* presentResult);
	void InternalWaitIdle() const;
	[[nodiscard]] std::unique_ptr<CommandPool<G>> InternalCreatePool(std::string_view name) const;

	void InternalReturnPool(std::unique_ptr<CommandPool<G>>&& pool) noexcept;
	// the pools the queue keeps, destroyed (the gpu idle, none leased): before the backend's queue goes
	void InternalDestroyPools();

	[[nodiscard]] typename GpuProfiler<G>::Scope InternalGpuScope(CommandBufferHandle<G> cmd, const SourceLocationData& srcLoc);

	QueueHandle<G> myQueue{};
	Semaphore<G> myTimeline;
	// held by a submit, a present and a wait: the backend's queue is one thread's at a time, and so are the three below
	mutable std::mutex mySubmitMutex;
	std::atomic_uint64_t mySubmittedValue = 0; // written under mySubmitMutex, once the submit is sent
	std::vector<QueueSubmitInfo<G>> myPendingSubmits;
	QueuePresentInfo<G> myPendingPresent{};
	std::vector<char> myScratchMemory;
	using TimelineCallbackData = std::tuple<std::vector<core::TaskHandle>, uint64_t>;
	mutable core::ConcurrentQueue<TimelineCallbackData> myTimelineCallbacks;

	// the pools handed back, in the order of the values submitted last as each was (see AcquirePool)
	struct RetiredPool
	{
		std::unique_ptr<CommandPool<G>> pool;
		uint64_t value = 0;
	};
	mutable std::mutex myPoolMutex;
	std::deque<RetiredPool> myRetiredPools;
	uint64_t myCompletedValue = 0; // the timeline's value when last read
	uint32_t myPoolCount = 0; // made so far
	uint32_t myLeasedPoolCount = 0;

	std::unique_ptr<GpuProfiler<G>> myProfiler;

	static inline std::atomic_uint64_t gSubmitCount = 0; //NOLINT(readability-identifier-naming)
	static inline std::atomic_uint64_t gSubmitBatchCount = 0; //NOLINT(readability-identifier-naming)
};

// who records for a queue and submits to it: the queue, and a command pool leased from it for the recording (a frame's,
// a load's). one thread's
template <GraphicsApi G>
struct QueueRecorder
{
	Queue<G>& queue;
	CommandPool<G>& pool;
};

#if (SPEEDO_PROFILING_LEVEL > 0)
#	define GPU_SCOPE(cmd, queue, tag) auto COUNTED_VAR_DECLARE(tag) = (queue).CreateGpuScope<SOURCE_LOCATION_DATA(tag)>(cmd)
#else
#	define GPU_SCOPE(cmd, queue, tag) {}
#endif

} // namespace rhi

#include "queue.inl"
