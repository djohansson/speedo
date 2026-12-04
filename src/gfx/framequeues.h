#pragma once

#include <gfx/gpu.h>

#include <cstdint>
#include <optional>

// the command buffers a frame is recorded into (see FrameGraph::Execute and docs/backends-plan.md, "Async compute"): the
// graphics queue's, ended and submitted where what follows must wait for the compute queue (a timeline wait begins a
// submission), and the compute queue's, where the device runs one beside the graphics queue
// (rhi::DeviceLimits::asyncCompute). the frame's last graphics command buffer is the caller's to submit (TakeGraphics).
// draw thread, with the queues' contexts locked by the caller for the frame
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

class FrameQueues final
{
public:
	// graphics: the graphics queue and the frame's command pool of it. firstWaits: what the frame's first graphics
	// submission waits for (the swapchain image). compute: the compute queue and the frame's pool of it, or none, where
	// everything is recorded on the graphics queue
	FrameQueues(QueueRecorder graphics, QueueDeviceSyncInfo&& firstWaits, std::optional<QueueRecorder> compute = std::nullopt);
	FrameQueues(const FrameQueues&) = delete;
	FrameQueues& operator=(const FrameQueues&) = delete;
	~FrameQueues();

	[[nodiscard]] CommandBufferHandle Graphics() const;
	[[nodiscard]] Queue& GetGraphicsQueue() const noexcept { return myGraphics.queue; }
	// the frame's command pool of the graphics queue: for what is recorded beside the frame's command buffers (secondary
	// command buffers)
	[[nodiscard]] CommandPool& GetGraphicsPool() const noexcept { return myGraphics.pool; }
	// whether the frame has a compute queue apart, and its queue (null without)
	[[nodiscard]] bool HasCompute() const noexcept { return myCompute.has_value(); }
	[[nodiscard]] Queue* GetComputeQueue() const noexcept { return myCompute ? &myCompute->queue : nullptr; }
	[[nodiscard]] CommandPool* GetComputePool() const noexcept { return myCompute ? &myCompute->pool : nullptr; }
	// the open compute command buffer (see BeginCompute)
	[[nodiscard]] CommandBufferHandle Compute() const;
	[[nodiscard]] bool ComputeOpen() const noexcept { return myComputeCmd.has_value(); }

	// submits the graphics commands recorded so far (signaling the graphics timeline), and begins the next command
	// buffer, whose submission waits for the compute queue's work submitted so far if waitCompute
	void SplitGraphics(bool waitCompute);
	// begins a compute command buffer, whose submission waits for the graphics queue's work submitted so far (see
	// SplitGraphics)
	void BeginCompute();
	// submits the open compute command buffer, signaling the compute timeline
	void SubmitCompute();

	// the last graphics command buffer, and what its submission waits for (the frame's first waits if it is the frame's
	// only one, the compute queue's last submission if it is to wait for it), for the caller to submit with the frame's
	// signals and callbacks
	[[nodiscard]] std::pair<CommandBuffer, QueueDeviceSyncInfo> TakeGraphics();

private:
	QueueRecorder myGraphics;
	std::optional<CommandBuffer> myGraphicsCmd;
	QueueDeviceSyncInfo myGraphicsWaits; // what the open graphics command buffer's submission waits for
	std::optional<QueueRecorder> myCompute;
	std::optional<CommandBuffer> myComputeCmd;
	QueueDeviceSyncInfo myComputeWaits; // what the open compute command buffer's submission waits for
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
