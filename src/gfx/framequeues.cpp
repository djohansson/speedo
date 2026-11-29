#include "framequeues.h"

#include <core/assert.h>
#include <core/profiling.h>

#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

FrameQueues::FrameQueues(
	QueueTimelineContextData& graphics,
	Queue& graphicsQueue,
	QueueDeviceSyncInfo&& firstWaits,
	QueueTimelineContextData* compute,
	Queue* computeQueue)
	: myGraphics(graphics)
	, myGraphicsQueue(graphicsQueue)
	, myGraphicsCmd(graphicsQueue.GetPool().Begin())
	, myGraphicsWaits(std::move(firstWaits))
	, myCompute(compute)
	, myComputeQueue(computeQueue)
{
	ENSURE((compute == nullptr) == (computeQueue == nullptr));
}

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
	auto sync = std::exchange(myGraphicsWaits, {});
	sync.signalSemaphores.push_back(myGraphics.semaphore);
	sync.signalSemaphoreValues.push_back(++myGraphics.timeline);
	auto& [graphicsQueue, graphicsSubmits] = myGraphics.queues.Get();
	ENSURE(&graphicsQueue == &myGraphicsQueue);
	myGraphicsQueue.EnqueueSubmit(std::move(sync), std::move(*myGraphicsCmd));
	graphicsSubmits |= myGraphicsQueue.Submit();
	myGraphicsCmd = myGraphicsQueue.GetPool().Begin();

	if (waitCompute)
	{
		// (what is submitted: not the open compute command buffer, if any)
		ENSUREF(myCompute != nullptr, "the frame has no compute queue apart");
		myGraphicsWaits.waitSemaphores.push_back(myCompute->semaphore);
		myGraphicsWaits.waitDstStageMasks.push_back(PipelineStage::kAllCommands);
		myGraphicsWaits.waitSemaphoreValues.push_back(myCompute->timeline);
	}
}

void FrameQueues::BeginCompute()
{
	ENSUREF(myCompute != nullptr, "the frame has no compute queue apart");
	ENSUREF(!myComputeCmd, "a compute command buffer is open already");
	myComputeCmd = myComputeQueue->GetPool().Begin();
	myComputeWait = myGraphics.timeline;
}

void FrameQueues::SubmitCompute()
{
	ZoneScopedN("FrameQueues::SubmitCompute");

	ENSUREF(myComputeCmd, "no compute command buffer is open (FrameQueues::BeginCompute)");
	QueueDeviceSyncInfo sync{
		.waitSemaphores = {myGraphics.semaphore},
		.waitDstStageMasks = {PipelineStage::kAllCommands},
		.waitSemaphoreValues = {myComputeWait},
		.signalSemaphores = {myCompute->semaphore},
		.signalSemaphoreValues = {++myCompute->timeline},
	};
	auto& [computeQueue, computeSubmits] = myCompute->queues.Get();
	ENSURE(&computeQueue == myComputeQueue);
	myComputeQueue->EnqueueSubmit(std::move(sync), std::move(*myComputeCmd));
	computeSubmits |= myComputeQueue->Submit();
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
