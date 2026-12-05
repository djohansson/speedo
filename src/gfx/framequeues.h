#pragma once

#include <gfx/gpu.h>

#include <cstdint>
#include <optional>
#include <utility>
#include <vector>

// the command buffers a frame is recorded into (see FrameGraph::Execute and docs/backends-plan.md, "Async compute"): the
// graphics queue's, ended and submitted where what follows must wait for the compute queue (a timeline wait begins a
// submission), and the compute queue's, where the device runs one beside the graphics queue
// (rhi::DeviceLimits::asyncCompute). a queue's submission is one command buffer or several, in the order they run in:
// the one open for the draw thread to record into (Graphics, Compute: begun where none is), and those recorded apart
// and handed over (AppendGraphics, AppendCompute: the frame graph's runs), after which the draw thread's next is
// another. the frame's last graphics submission is the caller's to submit (TakeGraphics).
// draw thread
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

	// the open graphics command buffer (of the frame's pool)
	[[nodiscard]] CommandBufferHandle Graphics();
	[[nodiscard]] Queue& GetGraphicsQueue() const noexcept { return myGraphics.queue; }
	// the frame's command pool of the graphics queue: for what the draw thread records beside the frame's open command
	// buffer (secondary command buffers, and command buffers it appends)
	[[nodiscard]] CommandPool& GetGraphicsPool() const noexcept { return myGraphics.pool; }
	// whether the frame has a compute queue apart, and its queue (null without)
	[[nodiscard]] bool HasCompute() const noexcept { return myCompute.has_value(); }
	[[nodiscard]] Queue* GetComputeQueue() const noexcept { return myCompute ? &myCompute->queue : nullptr; }
	[[nodiscard]] CommandPool* GetComputePool() const noexcept { return myCompute ? &myCompute->pool : nullptr; }
	// the open compute command buffer, of the compute submission begun (see BeginCompute)
	[[nodiscard]] CommandBufferHandle Compute();
	// whether a compute submission is begun and not submitted
	[[nodiscard]] bool ComputeOpen() const noexcept { return myComputeBegun; }

	// a command buffer recorded apart, to run after what its queue's submission holds so far (the open command buffer,
	// if any, is ended: what the draw thread records next for the queue runs after it). of any pool of the queue's that
	// outlives the frame's queues (the frame's, or one kept: see Keep)
	void AppendGraphics(CommandBuffer&& commands);
	void AppendCompute(CommandBuffer&& commands);
	// a pool leased for command buffers appended, held until the frame's queues go (when all of them were submitted)
	void Keep(CommandPoolLease&& pool) { myKeptPools.push_back(std::move(pool)); }

	// submits the graphics commands recorded so far (signaling the graphics timeline), and begins the next submission,
	// which waits for the compute queue's work submitted so far if waitCompute
	void SplitGraphics(bool waitCompute);
	// begins a compute submission, which waits for the graphics queue's work submitted so far (see SplitGraphics)
	void BeginCompute();
	// submits the compute submission begun, signaling the compute timeline
	void SubmitCompute();

	// the last graphics submission's command buffers, and what it waits for (the frame's first waits if it is the frame's
	// only one, the compute queue's last submission if it is to wait for it), for the caller to submit with the frame's
	// signals and callbacks
	[[nodiscard]] std::pair<std::vector<CommandBuffer>, QueueDeviceSyncInfo> TakeGraphics();

private:
	// a queue's submission being recorded: its command buffers in the order they run in, the last one open for the draw
	// thread (still recording) or not
	struct Submission
	{
		std::vector<CommandBuffer> commands;
		bool open = false;

		[[nodiscard]] CommandBufferHandle Open(CommandPool& pool);
		void Append(CommandBuffer&& appended);
		[[nodiscard]] std::vector<CommandBuffer> Take();
	};

	QueueRecorder myGraphics;
	Submission myGraphicsSubmission;
	bool myGraphicsTaken = false;
	QueueDeviceSyncInfo myGraphicsWaits; // what the graphics submission being recorded waits for
	std::optional<QueueRecorder> myCompute;
	Submission myComputeSubmission;
	bool myComputeBegun = false;
	QueueDeviceSyncInfo myComputeWaits; // what the compute submission begun waits for
	std::vector<CommandPoolLease> myKeptPools;
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
