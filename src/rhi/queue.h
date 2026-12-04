#pragma once

#include <rhi/command.h>
#include <rhi/object.h>
#include <rhi/fence.h>
#include <rhi/gpuprofiler.h>
#include <rhi/capi.h>
#include <rhi/semaphore.h>
#include <rhi/types.h>

#include <core/taskexecutor.h>
#include <core/concurrentaccess.h>
#include <core/std_extra.h>

#include <atomic>

#include <cstdint>
#include <memory>
//#include <source_location>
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

template <GraphicsApi G>
class Queue final : public DeviceObject<Queue<G>>
{
public:
	using SuperType = DeviceObject<Queue<G>>;
	using CreateDescType = ObjectTraits<Queue<G>>::CreateDescType;

	constexpr Queue() noexcept = default;
	explicit Queue(CreateDescType&& queueDesc);
	Queue(Queue<G>&& other) noexcept;
	~Queue();

	[[maybe_unused]] Queue& operator=(Queue&& other) noexcept;
	[[nodiscard]] operator auto() const noexcept { return myQueue; }//NOLINT(google-explicit-constructor)

	void Swap(Queue& rhs) noexcept;
	friend void Swap(Queue& lhs, Queue& rhs) noexcept { lhs.Swap(rhs); }

	// queues a submission of commands (each ended if it is still recording, and handed back to its pool), with syncInfo's
	// waits, signals and callbacks. commands may be empty: a submission that only waits and signals. Submit sends what is
	// queued
	void EnqueueSubmit(QueueDeviceSyncInfo<G>&& syncInfo, std::vector<CommandBuffer<G>>&& commands);
	void EnqueueSubmit(QueueDeviceSyncInfo<G>&& syncInfo, CommandBuffer<G>&& commands);
	void EnqueueSubmit(QueueDeviceSyncInfo<G>&& syncInfo);
	[[nodiscard]] QueueHostSyncInfo<G> Submit();

	template <typename T, typename... Ts>
	void EnqueuePresent(T&& first, Ts&&... rest);
	// presentResult (optional) receives the vkQueuePresentKHR result, e.g. to recreate an out of date swapchain
	[[maybe_unused]] QueueHostSyncInfo<G> Present(PresentResult* presentResult = nullptr);


	void WaitIdle() const;
	
	bool SubmitCallbacks(core::TaskExecutor& executor, uint64_t timelineValue) const;

	[[nodiscard]] auto& GetPool() noexcept { return myPools[0]; }
	[[nodiscard]] const auto& GetPool() const noexcept { return myPools[0]; }

	// switches to the other of the queue's two pools, and resets it (see CommandPool::Reset): once the gpu is done with
	// everything recorded from it, i.e. after the fences of the submits before the previous switch. no command buffer of
	// either pool may be held over it
	void SwapAndResetPool();

	// totals over all queues: gpu submits (vkQueueSubmit calls), and the submit batches (VkSubmitInfos) they carried
	[[nodiscard]] static uint64_t GetSubmitCount() noexcept { return gSubmitCount.load(std::memory_order_relaxed); }
	[[nodiscard]] static uint64_t GetSubmitBatchCount() noexcept { return gSubmitBatchCount.load(std::memory_order_relaxed); }

	// the queue's gpu scopes (see GpuProfiler, GPU_SCOPE): null in builds that don't profile, or for a queue family
	// without timestamps
	[[nodiscard]] GpuProfiler<G>* GetProfiler() const noexcept { return myProfiler.get(); }
	template <SourceLocationData Location>
	[[nodiscard]] typename GpuProfiler<G>::Scope CreateGpuScope(CommandBufferHandle<G> cmd);

private:
	Queue(
		CreateDescType&& queueDesc,
		QueueHandle<G>&& handle);

	[[nodiscard]] typename GpuProfiler<G>::Scope InternalGpuScope(CommandBufferHandle<G> cmd, const SourceLocationData& srcLoc);

	QueueHandle<G> myQueue{};
	std::array<CommandPool<G>, 2> myPools;
	std::vector<QueueSubmitInfo<G>> myPendingSubmits;
	QueuePresentInfo<G> myPendingPresent{};
	std::vector<char> myScratchMemory;
	using TimelineCallbackData = std::tuple<std::vector<core::TaskHandle>, uint64_t>;
	mutable core::ConcurrentQueue<TimelineCallbackData> myTimelineCallbacks;

	std::unique_ptr<GpuProfiler<G>> myProfiler;

	static inline std::atomic_uint64_t gSubmitCount = 0; //NOLINT(readability-identifier-naming)
	static inline std::atomic_uint64_t gSubmitBatchCount = 0; //NOLINT(readability-identifier-naming)
};

// a queue type's state: its queue (one: a family's queues ran nothing side by side, each frame's work waiting for the
// frame before's on the timeline), the timeline its submits signal, and the fences of its submits since they were last
// waited for
template <GraphicsApi G>
struct QueueTimelineContextData
{
	Semaphore<G> semaphore;
	uint64_t timeline = 0ULL;
	uint32_t queueFamilyIndex = 0UL;
	Queue<G> queue;
	QueueHostSyncInfo<G> submits;
};

template <GraphicsApi G>
using QueueTimelineContext = core::ConcurrentAccess<std::shared_ptr<QueueTimelineContextData<G>>>;

#if (SPEEDO_PROFILING_LEVEL > 0)
#	define GPU_SCOPE(cmd, queue, tag) auto COUNTED_VAR_DECLARE(tag) = (queue).CreateGpuScope<SOURCE_LOCATION_DATA(tag)>(cmd)
#else
#	define GPU_SCOPE(cmd, queue, tag) {}
#endif

} // namespace rhi

#include "queue.inl"
