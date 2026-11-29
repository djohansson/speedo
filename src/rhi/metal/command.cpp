// the Metal backend's command pools and command buffers: Metal 4's, each recorded into a command allocator of its own,
// both the pool's and kept for the next ones once the gpu is done with them (Queue::SwapAndResetPool resets the pool),
// with the argument tables they bind through and the upload chunks their bytes go in (Metal 4 has no setBytes)
#include <rhi/metal/backend.h>

#include <rhi/command.h>
#include <rhi/crashreport.h>
#include <rhi/device.h>
#include <rhi/rhi.h>

#include <core/assert.h>
#include <core/profiling.h>

#include <algorithm>
#include <array>
#include <cstring>
#include <format>
#include <ranges>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace rhi
{

namespace metal
{

namespace
{

// an upload chunk's size: the most a command's bytes take (a pushed set's argument buffer, 4 KB at most) many times over
constexpr uint64_t kUploadChunkByteCount = 256 * 1024;
// the bytes' alignment in it (constant buffers')
constexpr uint64_t kUploadAlignment = 16;

// a new encoder after everything before it on the queue (the resources are untracked, and Metal 4 orders nothing
// itself): of this command buffer, the ones committed before it, and the commands before them in their commit
void AfterQueue(MTL4::CommandEncoder* encoder)
{
	encoder->barrierAfterQueueStages(MTL::StageAll, MTL::StageAll, MTL4::VisibilityOptionDevice);
}

} // namespace

CommandPoolObject::~CommandPoolObject()
{
	// (the queue idle: whatever was retired is done)
	for (auto& entry : retired)
		entry.completion.reset();
	Recycle();
	for (auto* commandBuffer : commandBuffers)
		commandBuffer->release();
	for (auto* allocator : allocators)
		allocator->release();
	for (auto* table : tables)
		table->release();
	for (auto* upload : uploads)
	{
		EndResident(device, upload);
		upload->release();
	}
}

void CommandPoolObject::Recycle()
{
	std::erase_if(
		retired,
		[this](Retired& entry)
		{
			if (entry.completion != nullptr && !entry.completion->done.load(std::memory_order_acquire))
				return false;
			entry.allocator->reset();
			allocators.push_back(entry.allocator);
			commandBuffers.push_back(entry.commandBuffer);
			tables.insert(tables.end(), entry.tables.begin(), entry.tables.end());
			uploads.insert(uploads.end(), entry.uploads.begin(), entry.uploads.end());
			for (auto* transient : entry.transients)
			{
				EndResident(device, transient);
				transient->release();
			}
			return true;
		});
}

MTL4::ArgumentTable* CommandPoolObject::TakeTable()
{
	if (!tables.empty())
	{
		auto* table = tables.back();
		tables.pop_back();
		return table;
	}
	auto* descriptor = MTL4::ArgumentTableDescriptor::alloc()->init();
	descriptor->setMaxBufferBindCount(kArgumentTableBufferCount);
	descriptor->setMaxTextureBindCount(kArgumentTableTextureCount);
	descriptor->setMaxSamplerStateBindCount(kArgumentTableSamplerCount);
	NS::Error* error = nullptr;
	MTL4::ArgumentTable* table = device->newArgumentTable(descriptor, &error);
	descriptor->release();
	ENSUREF(
		table != nullptr,
		"Failed to make a Metal 4 argument table: {}",
		error != nullptr ? error->localizedDescription()->utf8String() : "(no error)");
	return table;
}

MTL::Buffer* CommandPoolObject::TakeUpload()
{
	if (!uploads.empty())
	{
		auto* upload = uploads.back();
		uploads.pop_back();
		return upload;
	}
	MTL::Buffer* upload = device->newBuffer(kUploadChunkByteCount, MTL::ResourceStorageModeShared | MTL::ResourceHazardTrackingModeUntracked);
	ENSUREF(upload != nullptr, "Failed to make a Metal upload chunk of {} bytes", kUploadChunkByteCount);
	upload->setLabel(NS::String::string("Upload", NS::UTF8StringEncoding));
	MakeResident(device, upload);
	return upload;
}

void CommandBufferObject::EndEncoders()
{
	// a pass begun but not drawn in: its encoder made now, for what its attachments load and store (a clear)
	if (pendingRenderPass != nullptr)
		(void)RenderEncoder();
	auto* open = OpenEncoder();
	if (open == nullptr)
		return;
	// the passes' debug groups pushed on it popped first, innermost first (they must balance within it)
	for (auto& breadcrumb : std::ranges::reverse_view(breadcrumbs))
		if (breadcrumb.encoder == open)
		{
			open->popDebugGroup();
			breadcrumb.encoder = nullptr;
		}
	open->endEncoding();
	computeEncoder = nullptr;
	renderEncoder = nullptr;
}

MTL4::CommandEncoder* CommandBufferObject::OpenEncoder() const
{
	if (computeEncoder != nullptr)
		return computeEncoder;
	return renderEncoder;
}

void CommandBufferObject::LabelEncoder(MTL4::CommandEncoder* encoder) const
{
	if (breadcrumbs.empty())
		return;
	std::string label;
	for (const auto& breadcrumb : breadcrumbs)
		label += (label.empty() ? "" : " > ") + breadcrumb.name;
	encoder->setLabel(NS::String::string(label.c_str(), NS::UTF8StringEncoding));
}

void CommandBufferObject::BeginBreadcrumb(std::string_view name)
{
	if (primary != nullptr)
	{
		primary->BeginBreadcrumb(name);
		return;
	}
	auto* open = OpenEncoder();
	if (open != nullptr)
		open->pushDebugGroup(NS::String::string(std::string(name).c_str(), NS::UTF8StringEncoding));
	breadcrumbs.push_back({.name = std::string(name), .encoder = open});
	passes += (passes.empty() ? "" : ", ") + std::string(name);
}

void CommandBufferObject::EndBreadcrumb()
{
	if (primary != nullptr)
	{
		primary->EndBreadcrumb();
		return;
	}
	ENSURE(!breadcrumbs.empty());
	if (breadcrumbs.back().encoder != nullptr && breadcrumbs.back().encoder == OpenEncoder())
		breadcrumbs.back().encoder->popDebugGroup();
	breadcrumbs.pop_back();
}

void CommandBufferObject::BeginRenderPass(MTL4::RenderPassDescriptor* descriptor)
{
	EndEncoders();
	pendingRenderPass = descriptor->retain();
	// a new encoder's state: its defaults
	viewport.reset();
	scissor.reset();
	cullMode = MTL::CullModeNone;
	stencilReference = 0;
}

MTL4::RenderCommandEncoder* CommandBufferObject::RenderEncoder()
{
	if (primary != nullptr)
		return primary->RenderEncoder();
	if (renderEncoder == nullptr && pendingRenderPass != nullptr)
	{
		renderEncoder = commandBuffer->renderCommandEncoder(pendingRenderPass);
		ENSUREF(renderEncoder != nullptr, "Failed to begin a Metal 4 render pass");
		AfterQueue(renderEncoder);
		WritePendingTimestamps(renderEncoder);
		if (vertexTable == nullptr)
		{
			vertexTable = pool->TakeTable();
			fragmentTable = pool->TakeTable();
		}
		renderEncoder->setArgumentTable(vertexTable, MTL::RenderStageVertex);
		renderEncoder->setArgumentTable(fragmentTable, MTL::RenderStageFragment);
		LabelEncoder(renderEncoder);
		pendingRenderPass->release();
		pendingRenderPass = nullptr;
	}
	ENSUREF(renderEncoder != nullptr, "a draw outside a render pass (the render target's Begin)");
	return renderEncoder;
}

MTL4::ComputeCommandEncoder* CommandBufferObject::ComputeEncoder()
{
	if (primary != nullptr)
		return primary->ComputeEncoder();
	if (computeEncoder == nullptr)
	{
		EndEncoders();
		computeEncoder = commandBuffer->computeCommandEncoder();
		ENSUREF(computeEncoder != nullptr, "Failed to begin a Metal 4 compute encoder");
		AfterQueue(computeEncoder);
		WritePendingTimestamps(computeEncoder);
		if (computeTable == nullptr)
			computeTable = pool->TakeTable();
		computeEncoder->setArgumentTable(computeTable);
		LabelEncoder(computeEncoder);
	}
	return computeEncoder;
}

std::pair<MTL::Buffer*, uint64_t> CommandBufferObject::Upload(const void* data, size_t size)
{
	if (primary != nullptr)
		return primary->Upload(data, size);
	ENSUREF(size <= kUploadChunkByteCount, "{} bytes bound at once, past an upload chunk's {}", size, kUploadChunkByteCount);
	uint64_t offset = (uploadUsed + kUploadAlignment - 1) / kUploadAlignment * kUploadAlignment;
	if (uploads.empty() || offset + size > kUploadChunkByteCount)
	{
		uploads.push_back(pool->TakeUpload());
		offset = 0;
	}
	auto* upload = uploads.back();
	std::memcpy(static_cast<std::byte*>(upload->contents()) + offset, data, size);
	uploadUsed = offset + size;
	return {upload, offset};
}

void CommandBufferObject::WriteTimestamp(MTL4::CounterHeap* heap, NS::UInteger index)
{
	auto& root = Root();
	// just inside a render pass begun: its encoder made, the timestamp where its work starts
	if (root.pendingRenderPass != nullptr)
		(void)root.RenderEncoder();
	// in an encoder, precisely there (an encoder's relaxed timestamps fall at its boundaries, where its passes began and
	// ended alike: 0 ms for the GI pass, its work in the next pass's). between encoders, where the next one begins, before
	// its work and after what came before it (the queue barrier it begins with): the command buffer's timestamps there,
	// beside the encoders' precise ones, came out of order, a pass's begin after its end in most frames, and an encoder
	// of a timestamp alone read 0 (the frame's scope never plausible: see GpuProfiler::Collect)
	if (root.renderEncoder != nullptr)
		root.renderEncoder->writeTimestamp(MTL4::TimestampGranularityPrecise, MTL::RenderStageFragment, heap, index);
	else if (root.computeEncoder != nullptr)
		root.computeEncoder->writeTimestamp(MTL4::TimestampGranularityPrecise, heap, index);
	else
		root.pendingTimestamps.emplace_back(heap, index);
}

void CommandBufferObject::WritePendingTimestamps(MTL4::CommandEncoder* begun)
{
	for (const auto& [heap, index] : pendingTimestamps)
	{
		if (begun == nullptr)
			commandBuffer->writeTimestampIntoHeap(heap, index);
		else if (begun == renderEncoder)
			renderEncoder->writeTimestamp(MTL4::TimestampGranularityPrecise, MTL::RenderStageFragment, heap, index);
		else
			computeEncoder->writeTimestamp(MTL4::TimestampGranularityPrecise, heap, index);
	}
	pendingTimestamps.clear();
}

} // namespace metal

namespace commandpool
{

// the kinds of command buffer a pool keeps apart (indices into its lists)
constexpr size_t kPrimary = 0;
constexpr size_t kSecondary = 1;

// a command buffer done with (its commands done, or never committed): what it recorded with back to its pool, its
// transients released
void Free(metal::CommandBufferObject* object)
{
	// a pass never ended (its command buffer dropped): no encoder made for it now
	if (object->pendingRenderPass != nullptr)
	{
		object->pendingRenderPass->release();
		object->pendingRenderPass = nullptr;
	}
	if (object->primary == nullptr && object->commandBuffer != nullptr)
	{
		object->EndEncoders();
		if (!object->ended)
			object->commandBuffer->endCommandBuffer();
		// retired until its commands are done (see CommandPoolObject)
		metal::CommandPoolObject::Retired entry{
			.completion = object->committed ? object->completion : nullptr,
			.commandBuffer = object->commandBuffer,
			.allocator = object->allocator,
			.tables = {},
			.uploads = std::move(object->uploads),
			.transients = std::move(object->transients),
		};
		for (auto* table : {object->computeTable, object->vertexTable, object->fragmentTable})
			if (table != nullptr)
				entry.tables.push_back(table);
		object->pool->retired.push_back(std::move(entry));
	}
	delete object; //NOLINT(cppcoreguidelines-owning-memory): the handle is the pool's
}

} // namespace commandpool

IMPLEMENT_OBJECT_GETINSTANCE(CommandPool<kMetal>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(CommandPool<kMetal>);

// defined before CommandBuffer's members, which use it (see CommandBuffer::Release)
template <>
void CommandPool<kMetal>::Retire(CommandBufferHandle<kMetal> handle, bool secondary)
{
	using namespace commandpool;

	ENSURE(myOutstanding > 0);
	myOutstanding--;
	myUsed[secondary ? kSecondary : kPrimary].push_back(handle);
}

template <>
void CommandBuffer<kMetal>::End()
{
	ZoneScopedN("CommandBuffer::End");

	ENSURE(myRecording);
	myRecording = false;
	myHandle->EndEncoders();
	if (myHandle->primary == nullptr && !myHandle->ended)
	{
		myHandle->WritePendingTimestamps(nullptr);
		myHandle->commandBuffer->endCommandBuffer();
		myHandle->ended = true;
	}
}

template <>
CommandBuffer<kMetal>::~CommandBuffer()
{
	if (!IsValid())
		return;

#if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	std::println(stderr, "a command buffer was dropped without being submitted: its commands won't run");
#endif
	(void)Release();
}

template <>
CommandPool<kMetal>::CommandPool(CreateDescType&& desc, CommandPoolHandle<kMetal>&& pool)
	: DeviceObject<CommandPool<kMetal>>(std::forward<CreateDescType>(desc))
	, myPool(std::forward<CommandPoolHandle<kMetal>>(pool))
{
	ENSUREF(myPool->queue != nullptr, "a Metal command pool needs its queue (CommandPoolCreateDesc::queue)");
}

template <>
CommandPool<kMetal>::CommandPool(CreateDescType&& desc)
	: CommandPool(
		std::forward<CreateDescType>(desc),
		[&desc]
		{
			auto* queue = reinterpret_cast<MTL4::CommandQueue*>(desc.queue);
			return new metal::CommandPoolObject{.queue = queue, .device = queue->device()}; //NOLINT(cppcoreguidelines-owning-memory)
		}())
{}

template <>
void CommandPool<kMetal>::Swap(CommandPool& other) noexcept
{
	DeviceObject<CommandPool<kMetal>>::Swap(other);
	std::swap(myPool, other.myPool);
	std::swap(myFree, other.myFree);
	std::swap(myUsed, other.myUsed);
	std::swap(myOutstanding, other.myOutstanding);
}

template <>
CommandPool<kMetal>::CommandPool(CommandPool&& other) noexcept
{
	Swap(other);
}

template <>
CommandPool<kMetal>& CommandPool<kMetal>::operator=(CommandPool&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
CommandPool<kMetal>::~CommandPool()
{
	if (!IsValid())
		return;

	for (auto& handles : myUsed)
		for (auto* handle : handles)
			commandpool::Free(handle);
	for (auto& handles : myFree)
		for (auto* handle : handles)
			commandpool::Free(handle);
	delete myPool; //NOLINT(cppcoreguidelines-owning-memory)
}

template <>
void CommandPool<kMetal>::Reset()
{
	ZoneScopedN("CommandPool::Reset");

	ENSUREF(myOutstanding == 0, "resetting a command pool while {} of its command buffers are held", myOutstanding);

	for (auto& handles : myUsed)
	{
		for (auto* handle : handles)
			commandpool::Free(handle);
		handles.clear();
	}
}

template <>
CommandBufferHandle<kMetal> CommandPool<kMetal>::InternalTake(bool /*secondary*/)
{
	myPool->Recycle();
	auto* object = new metal::CommandBufferObject(); //NOLINT(cppcoreguidelines-owning-memory): freed by Reset
	object->pool = myPool;
	if (!myPool->commandBuffers.empty())
	{
		object->commandBuffer = myPool->commandBuffers.back();
		myPool->commandBuffers.pop_back();
	}
	else
	{
		object->commandBuffer = myPool->device->newCommandBuffer();
		ENSUREF(object->commandBuffer != nullptr, "Failed to make a Metal 4 command buffer");
	}
	if (!myPool->allocators.empty())
	{
		object->allocator = myPool->allocators.back();
		myPool->allocators.pop_back();
	}
	else
	{
		object->allocator = myPool->device->newCommandAllocator();
		ENSUREF(object->allocator != nullptr, "Failed to make a Metal 4 command allocator");
	}
	NS::AutoreleasePool* pool = NS::AutoreleasePool::alloc()->init();
	object->commandBuffer->beginCommandBuffer(object->allocator);
	object->commandBuffer->setLabel(NS::String::string(std::string(GetName()).c_str(), NS::UTF8StringEncoding));
	pool->release();
	myOutstanding++;
	return object;
}

template <>
CommandBuffer<kMetal> CommandPool<kMetal>::Begin()
{
	return CommandBuffer<kMetal>(*this, InternalTake(false), false);
}

template <>
CommandBufferHandle<kMetal> CommandPool<kMetal>::Allocate()
{
	return InternalTake(false);
}

template <>
CommandBuffer<kMetal> CommandPool<kMetal>::BeginSecondary(const RenderTargetBeginInfo<kMetal>& renderTarget)
{
	// recorded inline, into the primary's open render encoder (see CommandBufferObject::primary)
	const auto* rendering = std::get_if<DynamicRenderingInfo<kMetal>>(&renderTarget);
	ENSUREF(rendering != nullptr && rendering->renderInfo.primary != nullptr, "a secondary command buffer outside a render target's pass");
	auto* object = new metal::CommandBufferObject(); //NOLINT(cppcoreguidelines-owning-memory): freed by Reset
	object->primary = rendering->renderInfo.primary;
	myOutstanding++;
	return CommandBuffer<kMetal>(*this, object, true);
}

} // namespace rhi
