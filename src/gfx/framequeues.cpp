#include "framequeues.h"

#include <core/assert.h>
#include <core/profiling.h>

#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

CommandBufferHandle FrameQueues::Submission::Open(CommandPool& pool)
{
	if (!open)
	{
		commands.push_back(pool.Begin());
		open = true;
	}
	return commands.back();
}

void FrameQueues::Submission::Append(CommandBuffer&& appended)
{
	if (open)
	{
		commands.back().End();
		open = false;
	}
	commands.push_back(std::move(appended));
}

std::vector<CommandBuffer> FrameQueues::Submission::Take()
{
	open = false;
	return std::exchange(commands, {});
}

FrameQueues::FrameQueues(QueueRecorder graphics, QueueDeviceSyncInfo&& firstWaits, std::optional<QueueRecorder> compute)
	: myGraphics(graphics)
	, myGraphicsWaits(std::move(firstWaits))
	, myCompute(compute)
{}

FrameQueues::~FrameQueues()
{
	// the caller took the last graphics submission (TakeGraphics), and the graph submitted its compute ones
	ENSUREF(!myComputeBegun, "a frame's compute submission wasn't submitted");
}

CommandBufferHandle FrameQueues::Graphics()
{
	ENSUREF(!myGraphicsTaken, "the frame's graphics command buffers were taken");
	return myGraphicsSubmission.Open(myGraphics.pool);
}

CommandBufferHandle FrameQueues::Compute()
{
	ENSUREF(myComputeBegun, "no compute submission is begun (FrameQueues::BeginCompute)");
	return myComputeSubmission.Open(myCompute->pool);
}

void FrameQueues::AppendGraphics(CommandBuffer&& commands)
{
	ENSUREF(!myGraphicsTaken, "the frame's graphics command buffers were taken");
	myGraphicsSubmission.Append(std::move(commands));
}

void FrameQueues::AppendCompute(CommandBuffer&& commands)
{
	ENSUREF(myComputeBegun, "no compute submission is begun (FrameQueues::BeginCompute)");
	myComputeSubmission.Append(std::move(commands));
}

void FrameQueues::SplitGraphics(bool waitCompute)
{
	ZoneScopedN("FrameQueues::SplitGraphics");

	ENSUREF(!myGraphicsTaken, "the frame's graphics command buffers were taken");
	myGraphics.queue.Submit(std::exchange(myGraphicsWaits, {}), myGraphicsSubmission.Take());

	if (waitCompute)
	{
		// (what is submitted: not the compute submission begun, if any)
		ENSUREF(myCompute, "the frame has no compute queue apart");
		myGraphicsWaits = myCompute->queue.AfterSubmitted();
	}
}

void FrameQueues::BeginCompute()
{
	ENSUREF(myCompute, "the frame has no compute queue apart");
	ENSUREF(!myComputeBegun, "a compute submission is begun already");
	myComputeBegun = true;
	myComputeWaits = myGraphics.queue.AfterSubmitted();
}

void FrameQueues::SubmitCompute()
{
	ZoneScopedN("FrameQueues::SubmitCompute");

	ENSUREF(myComputeBegun, "no compute submission is begun (FrameQueues::BeginCompute)");
	myCompute->queue.Submit(std::exchange(myComputeWaits, {}), myComputeSubmission.Take());
	myComputeBegun = false;
}

std::pair<std::vector<CommandBuffer>, QueueDeviceSyncInfo> FrameQueues::TakeGraphics()
{
	ENSUREF(!myGraphicsTaken, "the frame's graphics command buffers were taken");
	ENSUREF(!myComputeBegun, "a frame's compute submission wasn't submitted");
	myGraphicsTaken = true;
	return {myGraphicsSubmission.Take(), std::exchange(myGraphicsWaits, {})};
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
