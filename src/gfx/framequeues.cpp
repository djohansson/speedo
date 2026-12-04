#include "framequeues.h"

#include <core/assert.h>
#include <core/profiling.h>

#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

FrameQueues::FrameQueues(QueueRecorder graphics, QueueDeviceSyncInfo&& firstWaits, std::optional<QueueRecorder> compute)
	: myGraphics(graphics)
	, myGraphicsCmd(graphics.pool.Begin())
	, myGraphicsWaits(std::move(firstWaits))
	, myCompute(compute)
{}

FrameQueues::~FrameQueues()
{
	// the caller took the last graphics command buffer (TakeGraphics), and the graph submitted its compute ones
	ENSUREF(!myComputeCmd, "a frame's compute command buffer wasn't submitted");
}

CommandBufferHandle FrameQueues::Graphics() const
{
	ENSUREF(myGraphicsCmd, "the frame's graphics command buffer was taken");
	return *myGraphicsCmd;
}

CommandBufferHandle FrameQueues::Compute() const
{
	ENSUREF(myComputeCmd, "no compute command buffer is open (FrameQueues::BeginCompute)");
	return *myComputeCmd;
}

void FrameQueues::SplitGraphics(bool waitCompute)
{
	ZoneScopedN("FrameQueues::SplitGraphics");

	ENSUREF(myGraphicsCmd, "the frame's graphics command buffer was taken");
	myGraphics.queue.Submit(std::exchange(myGraphicsWaits, {}), std::move(*myGraphicsCmd));
	myGraphicsCmd = myGraphics.pool.Begin();

	if (waitCompute)
	{
		// (what is submitted: not the open compute command buffer, if any)
		ENSUREF(myCompute, "the frame has no compute queue apart");
		myGraphicsWaits = myCompute->queue.AfterSubmitted();
	}
}

void FrameQueues::BeginCompute()
{
	ENSUREF(myCompute, "the frame has no compute queue apart");
	ENSUREF(!myComputeCmd, "a compute command buffer is open already");
	myComputeCmd = myCompute->pool.Begin();
	myComputeWaits = myGraphics.queue.AfterSubmitted();
}

void FrameQueues::SubmitCompute()
{
	ZoneScopedN("FrameQueues::SubmitCompute");

	ENSUREF(myComputeCmd, "no compute command buffer is open (FrameQueues::BeginCompute)");
	myCompute->queue.Submit(std::exchange(myComputeWaits, {}), std::move(*myComputeCmd));
	myComputeCmd.reset();
}

std::pair<CommandBuffer, QueueDeviceSyncInfo> FrameQueues::TakeGraphics()
{
	ENSUREF(myGraphicsCmd, "the frame's graphics command buffer was taken");
	ENSUREF(!myComputeCmd, "a frame's compute command buffer wasn't submitted");
	auto cmd = std::move(*myGraphicsCmd);
	myGraphicsCmd.reset();
	return {std::move(cmd), std::exchange(myGraphicsWaits, {})};
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
