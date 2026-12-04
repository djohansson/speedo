#include "graphicsqueue.h"

#include <core/profiling.h>

#include <algorithm>
#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

// hands `resource` to a graphics queue submission that waits for all graphics work submitted so far, and releases it
// from that submission's timeline callback, i.e. once the gpu can no longer be using it. call on the draw thread.
void RetireAfterGraphicsWork(QueueRecorder& graphics, std::shared_ptr<void> resource)
{
	if (!resource)
		return;

	auto syncInfo = graphics.queue.AfterSubmitted();
	syncInfo.callbacks.emplace_back(core::CreateTask([resource = std::move(resource)] {}).handle);
	graphics.queue.Submit(std::move(syncInfo));
}

// writes data to buffer at offset, in a submission on the graphics queue that is ordered after all graphics work
// submitted so far, and before all that follows. call on the draw thread.
void RecordBufferUpdate(CommandBufferHandle cmd, const Buffer& buffer, uint64_t offset, std::span<const std::byte> data)
{
	if (data.empty())
		return;

	CommandEncoder encoder(cmd);

	// after the frames in flight have read the old data
	encoder.Barrier(PipelineStage::kAllCommands, Access::kShaderRead, PipelineStage::kTransfer, Access::kTransferWrite);

	// UpdateBuffer takes 64 kB at most
	constexpr size_t kMaxUpdateSize = 65536;
	for (size_t chunk = 0; chunk < data.size(); chunk += kMaxUpdateSize)
		encoder.UpdateBuffer(buffer, offset + chunk, data.subspan(chunk, std::min(kMaxUpdateSize, data.size() - chunk)));

	encoder.Barrier(PipelineStage::kTransfer, Access::kTransferWrite, PipelineStage::kAllCommands, Access::kShaderRead);
}

void UpdateBufferOnGraphics(
	QueueRecorder& graphics, const Buffer& buffer, uint64_t offset, std::span<const std::byte> data)
{
	if (data.empty())
		return;

	auto cmd = graphics.pool.Begin();
	{
		GPU_SCOPE(cmd, graphics.queue, UpdateBuffer); //NOLINT(bugprone-suspicious-stringview-data-usage)
		RecordBufferUpdate(cmd, buffer, offset, data);
	}
	cmd.End();

	graphics.queue.Submit(graphics.queue.AfterSubmitted(), std::move(cmd));
}

void RecordOnGraphics(QueueRecorder& graphics, core::std_extra::function_ref<void(CommandBufferHandle)> record)
{
	auto cmd = graphics.pool.Begin();
	record(cmd);
	cmd.End();

	graphics.queue.Submit(graphics.queue.AfterSubmitted(), std::move(cmd));
}

void TransitionThenBind(RHI& rhi, QueueRecorder& graphics, const Uploads& uploads, DrawCall bind)
{
	const uint32_t graphicsQueueFamilyIndex = graphics.queue.GetQueueFamilyIndex();

	// what to wait for: all graphics work so far, and the latest upload on each other semaphore. uploads on the graphics
	// semaphore (the transfer queue type aliases the graphics queue) are covered by the first.
	auto syncInfo = graphics.queue.AfterSubmitted();
	std::vector<const Semaphore*> waitSemaphores{&graphics.queue.GetSemaphore()};
	auto waitFor = [&](const Upload& upload)
	{
		ENSURE(upload.semaphore != nullptr);
		auto semaIt = std::ranges::find(waitSemaphores, upload.semaphore);
		auto index = static_cast<size_t>(semaIt - waitSemaphores.begin());
		if (semaIt == waitSemaphores.end())
		{
			waitSemaphores.push_back(upload.semaphore);
			syncInfo.waitSemaphores.emplace_back(*upload.semaphore);
			syncInfo.waitDstStageMasks.emplace_back(PipelineStage::kAllCommands);
			syncInfo.waitSemaphoreValues.emplace_back(upload.value);
		}
		else if (index > 0)
		{
			syncInfo.waitSemaphoreValues[index] = std::max(syncInfo.waitSemaphoreValues[index], upload.value);
		}
	};

	auto cmd = graphics.pool.Begin();
	{
		GPU_SCOPE(cmd, graphics.queue, Transition); //NOLINT(bugprone-suspicious-stringview-data-usage)

		CommandEncoder encoder(cmd);
		for (const auto& [buffer, upload] : uploads.buffers)
		{
			waitFor(upload);
			encoder.AcquireOwnership(
				*buffer,
				upload.queueFamilyIndex,
				graphicsQueueFamilyIndex,
				PipelineStage::kAllCommands,
				Access::kShaderRead | Access::kIndexRead);
		}

		for (const auto& [image, upload] : uploads.images)
		{
			waitFor(upload);
			// in the upload's layout, which the transition below starts from
			encoder.AcquireOwnership(
				*image, image->GetDesc().layout, upload.queueFamilyIndex, graphicsQueueFamilyIndex, PipelineStage::kAllCommands, Access::kShaderRead);
			image->Transition(cmd, ImageLayout::kShaderReadOnly);
		}
	}
	cmd.End();

	auto [transitionDoneTask, transitionDoneFuture] = core::CreateTask([&rhi, bind = std::move(bind)]() mutable { rhi.drawCalls.enqueue(std::move(bind)); });

	syncInfo.callbacks.emplace_back(transitionDoneTask);
	graphics.queue.Submit(std::move(syncInfo), std::move(cmd));
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
