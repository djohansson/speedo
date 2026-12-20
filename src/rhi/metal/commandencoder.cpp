// the Metal backend's commands (Metal 4's): a dispatch on the command buffer's compute encoder, with what the pipeline
// bound for it in its argument table (the push constants and a pushed set uploaded, each set's argument buffer at the slot
// its layout gives it; what the sets reference resident by the device's set, see metal::ResidencySetOf), a draw on the
// render pass's encoder the same, barriers within an encoder (the resources are untracked: docs/backends-plan.md, Metal
// 4), and copies between buffers and images, which the compute encoder does too
#include <rhi/metal/backend.h>

#include <rhi/accelerationstructure.h>
#include <rhi/buffer.h>
#include <rhi/command.h>
#include <rhi/commandencoder.h>
#include <rhi/image.h>
#include <rhi/querypool.h>

#include <core/assert.h>
#include <core/profiling.h>

#include <algorithm>
#include <array>
#include <mutex>
#include <optional>
#include <utility>

namespace rhi
{

namespace commandencoder
{

// a set's argument buffer, or a pushed set's bytes uploaded, at its slot of table
static void BindSet(metal::CommandBufferObject& cmd, MTL4::ArgumentTable* table, NS::UInteger slot)
{
	const auto& binding = cmd.sets[slot];
	if (binding.argumentBuffer != nullptr)
		table->setAddress(binding.argumentBuffer->gpuAddress() + binding.offset, slot);
	else if (!binding.pushed.empty())
		table->setAddress(cmd.UploadAddress(binding.pushed.data(), binding.pushed.size()), slot);
}

// what the pipeline bound, set before a dispatch: the pipeline state on the compute encoder, and in its argument table
// the push constants (uploaded) and each set's argument buffer at the slots its layout gives them (what the sets
// reference resident by the device's set: see metal::ResidencySetOf)
static MTL4::ComputeCommandEncoder* PrepareDispatch(metal::CommandBufferObject& cmd)
{
	ENSUREF(cmd.computePipeline != nullptr, "a dispatch without a compute pipeline bound (Pipeline::BindPipelineAuto)");
	auto* encoder = cmd.ComputeEncoder();
	encoder->setComputePipelineState(cmd.computePipeline);
	auto& root = cmd.Root();
	if (!cmd.pushConstants.empty())
		root.computeTable->setAddress(cmd.UploadAddress(cmd.pushConstants.data(), cmd.pushConstants.size()), cmd.pushConstantSlot);
	for (NS::UInteger slot = 0; slot < cmd.sets.size(); slot++)
		BindSet(cmd, root.computeTable, slot);
	return encoder;
}

// what the pipeline bound, set before a draw: the render pipeline and its depth stencil state on the pass's encoder, and
// in both stages' argument tables the push constants (uploaded once) and each set's argument buffer at their slots
static MTL4::RenderCommandEncoder* PrepareDraw(metal::CommandBufferObject& cmd)
{
	ENSUREF(cmd.renderPipeline != nullptr, "a draw without a render pipeline bound (Pipeline::BindPipelineAuto)");
	auto* encoder = cmd.RenderEncoder();
	encoder->setRenderPipelineState(cmd.renderPipeline);
	if (cmd.depthStencil != nullptr)
		encoder->setDepthStencilState(cmd.depthStencil);
	auto& root = cmd.Root();
	if (!cmd.pushConstants.empty())
	{
		const auto address = cmd.UploadAddress(cmd.pushConstants.data(), cmd.pushConstants.size());
		root.vertexTable->setAddress(address, cmd.pushConstantSlot);
		root.fragmentTable->setAddress(address, cmd.pushConstantSlot);
	}
	for (NS::UInteger slot = 0; slot < cmd.sets.size(); slot++)
	{
		const auto& binding = cmd.sets[slot];
		if (binding.argumentBuffer == nullptr && binding.pushed.empty())
			continue;
		const auto address = binding.argumentBuffer != nullptr ? binding.argumentBuffer->gpuAddress() + binding.offset
															   : cmd.UploadAddress(binding.pushed.data(), binding.pushed.size());
		root.vertexTable->setAddress(address, slot);
		root.fragmentTable->setAddress(address, slot);
	}
	return encoder;
}

// a texture's format's texel block (for a copy's rows), from its Metal pixel format: rhi's formats that have one
static FormatBlock BlockOf(MTL::Texture* texture)
{
	constexpr std::array kFormats{
		Format::kR8G8B8A8Unorm, Format::kR8G8B8A8Srgb, Format::kB8G8R8A8Unorm, Format::kB8G8R8A8Srgb,
		Format::kA2R10G10B10UnormPack32, Format::kA2B10G10R10UnormPack32, Format::kR16G16B16A16Sfloat, Format::kR16Sfloat,
		Format::kD32Sfloat, Format::kBC1RgbUnorm, Format::kBC1RgbSrgb, Format::kBC3Unorm, Format::kBC3Srgb, Format::kBC4Unorm,
		Format::kBC5Unorm, Format::kBC7Unorm, Format::kBC7Srgb, Format::kR32Sfloat, Format::kR32G32B32A32Sfloat,
		Format::kR16G16Sfloat, Format::kR32G32Sfloat, Format::kR32G32Uint, Format::kB10G11R11UfloatPack32,
	};
	for (auto format : kFormats)
		if (metal::ToMetal(format) == texture->pixelFormat())
			return rhi::BlockOf(format);
	ENSUREF(false, "a copy of a texture of pixel format {}, whose texels aren't one run of bytes", std::to_underlying(texture->pixelFormat()));
	return {};
}

// a copy's rows of blocks, and for a volume its slices (Metal takes 0 for a 2D texture's)
static std::pair<uint64_t, uint64_t> CopyStrides(const FormatBlock& block, MTL::Size size)
{
	const uint64_t bytesPerRow = uint64_t{(size.width + block.width - 1) / block.width} * block.byteCount;
	const uint64_t bytesPerImage = size.depth > 1 ? bytesPerRow * ((size.height + block.height - 1) / block.height) : 0;
	return {bytesPerRow, bytesPerImage};
}

} // namespace commandencoder

template <>
void CommandEncoder<kMetal>::SetViewport(const Viewport& viewport) const
{
	// flipped: rhi's clip space is Vulkan's, y down, Metal's y up (the shaders are the same for both), so the viewport
	// starts at its bottom and goes up (a negative height), as MoltenVK flips Vulkan's
	myCmd->viewport = MTL::Viewport{
		.originX = viewport.x,
		.originY = viewport.y + viewport.height,
		.width = viewport.width,
		.height = -viewport.height,
		.znear = viewport.minDepth,
		.zfar = viewport.maxDepth};
	myCmd->RenderEncoder()->setViewport(*myCmd->viewport);
}

template <>
void CommandEncoder<kMetal>::SetScissor(const Rect& rect) const
{
	myCmd->scissor = MTL::ScissorRect{
		.x = static_cast<NS::UInteger>(std::max(rect.x, 0)),
		.y = static_cast<NS::UInteger>(std::max(rect.y, 0)),
		.width = rect.width,
		.height = rect.height};
	myCmd->RenderEncoder()->setScissorRect(*myCmd->scissor);
}

template <>
void CommandEncoder<kMetal>::SetCullMode(CullMode mode) const
{
	myCmd->cullMode =
		mode == CullMode::kNone ? MTL::CullModeNone : (mode == CullMode::kFront ? MTL::CullModeFront : MTL::CullModeBack);
	myCmd->RenderEncoder()->setCullMode(myCmd->cullMode);
}

template <>
void CommandEncoder<kMetal>::SetFrontFace(FrontFace face) const
{
	myCmd->RenderEncoder()->setFrontFacingWinding(
		face == FrontFace::kCounterClockwise ? MTL::WindingCounterClockwise : MTL::WindingClockwise);
}

template <>
void CommandEncoder<kMetal>::SetStencilReference(uint32_t reference) const
{
	myCmd->stencilReference = reference;
	myCmd->RenderEncoder()->setStencilReferenceValue(reference);
}

template <>
void CommandEncoder<kMetal>::BindIndexBuffer(const Buffer<kMetal>& buffer, uint64_t offset, IndexType type) const
{
	myCmd->indices = {.buffer = buffer, .offset = offset, .wide = type == IndexType::kUint32};
}

template <>
void CommandEncoder<kMetal>::Draw(uint32_t vertexCount, uint32_t instanceCount, uint32_t firstVertex, uint32_t firstInstance) const
{
	ZoneScopedN("CommandEncoder::Draw");

	commandencoder::PrepareDraw(*myCmd)->drawPrimitives(myCmd->primitiveType, firstVertex, vertexCount, instanceCount, firstInstance);
}

template <>
void CommandEncoder<kMetal>::DrawIndexed(
	uint32_t indexCount, uint32_t instanceCount, uint32_t firstIndex, int32_t vertexOffset, uint32_t firstInstance) const
{
	ZoneScopedN("CommandEncoder::DrawIndexed");

	const auto& indices = myCmd->indices;
	ENSUREF(indices.buffer != nullptr, "an indexed draw without an index buffer bound (CommandEncoder::BindIndexBuffer)");
	// the indices by gpu address, from the first one drawn to the buffer's end
	const uint64_t start = indices.offset + (uint64_t{firstIndex} * (indices.wide ? 4 : 2));
	commandencoder::PrepareDraw(*myCmd)->drawIndexedPrimitives(
		myCmd->primitiveType,
		indexCount,
		indices.wide ? MTL::IndexTypeUInt32 : MTL::IndexTypeUInt16,
		indices.buffer->gpuAddress() + start,
		indices.buffer->length() - start,
		instanceCount,
		vertexOffset,
		firstInstance);
}

template <>
void CommandEncoder<kMetal>::DrawIndexedIndirect(const Buffer<kMetal>& buffer, uint64_t offset, uint32_t drawCount, uint32_t stride) const
{
	ZoneScopedN("CommandEncoder::DrawIndexedIndirect");

	// a Metal indirect draw per command (its indexed arguments are laid out as rhi's commands: index count, instance count,
	// first index, vertex offset, first instance, which the vertex stage takes as its base instance), issued from the
	// host: an indirect command buffer would issue them in one call (later)
	const auto& indices = myCmd->indices;
	ENSUREF(indices.buffer != nullptr, "an indexed draw without an index buffer bound (CommandEncoder::BindIndexBuffer)");
	auto* encoder = commandencoder::PrepareDraw(*myCmd);
	MTL::Buffer* commands = buffer;
	for (uint32_t drawIt = 0; drawIt < drawCount; drawIt++)
		encoder->drawIndexedPrimitives(
			myCmd->primitiveType,
			indices.wide ? MTL::IndexTypeUInt32 : MTL::IndexTypeUInt16,
			indices.buffer->gpuAddress() + indices.offset,
			indices.buffer->length() - indices.offset,
			commands->gpuAddress() + offset + (uint64_t{drawIt} * stride));
}

template <>
void CommandEncoder<kMetal>::DrawIndexedIndirectCount(
	const Buffer<kMetal>& /*buffer*/,
	uint64_t /*offset*/,
	const Buffer<kMetal>& /*countBuffer*/,
	uint64_t /*countOffset*/,
	uint32_t /*maxDrawCount*/,
	uint32_t /*stride*/) const
{
	ENSUREF(false, "Metal has no draw count indirect (DeviceLimits::drawIndirectCount is false: draw the commands' slots instead)");
}

template <>
void CommandEncoder<kMetal>::CopyImageToBuffer(ImageHandle<kMetal> image, Extent2d extent, const Buffer<kMetal>& buffer) const
{
	ZoneScopedN("CommandEncoder::CopyImageToBuffer");

	const MTL::Size size(extent.width, extent.height, 1);
	const auto [bytesPerRow, bytesPerImage] = commandencoder::CopyStrides(commandencoder::BlockOf(image), size);
	myCmd->ComputeEncoder()->copyFromTexture(image, 0, 0, MTL::Origin(0, 0, 0), size, buffer, 0, bytesPerRow, bytesPerImage);
}

template <>
void CommandEncoder<kMetal>::CopyImageToBuffer(const Image<kMetal>& image, const Buffer<kMetal>& buffer) const
{
	ZoneScopedN("CommandEncoder::CopyImageToBuffer");

	const auto& extent = image.GetDesc().extent;
	const MTL::Size size(extent.width, extent.height, std::max(extent.depth, 1U));
	const auto [bytesPerRow, bytesPerImage] = commandencoder::CopyStrides(BlockOf(image.GetDesc().format), size);
	myCmd->ComputeEncoder()->copyFromTexture(image, 0, 0, MTL::Origin(0, 0, 0), size, buffer, 0, bytesPerRow, bytesPerImage);
}

template <>
void CommandEncoder<kMetal>::CopyBufferToImage(const Buffer<kMetal>& buffer, const Image<kMetal>& image, const Rect& region) const
{
	ZoneScopedN("CommandEncoder::CopyBufferToImage");

	const MTL::Size size(region.width, region.height, 1);
	const auto [bytesPerRow, bytesPerImage] = commandencoder::CopyStrides(BlockOf(image.GetDesc().format), size);
	myCmd->ComputeEncoder()->copyFromBuffer(
		buffer, 0, bytesPerRow, bytesPerImage, size, image, 0, 0, MTL::Origin(region.x, region.y, 0));
}

template <>
void CommandEncoder<kMetal>::CopyImage(const Image<kMetal>& source, const Image<kMetal>& destination, const Rect& region) const
{
	ZoneScopedN("CommandEncoder::CopyImage");

	ENSURE(source.GetDesc().format == destination.GetDesc().format);
	const MTL::Origin origin(region.x, region.y, 0);
	myCmd->ComputeEncoder()->copyFromTexture(source, 0, 0, origin, MTL::Size(region.width, region.height, 1), destination, 0, 0, origin);
}

template <>
void CommandEncoder<kMetal>::UpdateBuffer(const Buffer<kMetal>& buffer, uint64_t offset, std::span<const std::byte> data) const
{
	ZoneScopedN("CommandEncoder::UpdateBuffer");

	// the data copied into the command buffer's upload chunks, then on the compute encoder, in order with the other commands
	constexpr size_t kMaxUpdateByteCount = 65536;
	ENSUREF(data.size() <= kMaxUpdateByteCount && data.size() % 4 == 0, "UpdateBuffer takes at most 64 kB, a multiple of 4 bytes ({})", data.size());
	const auto [source, sourceOffset] = myCmd->Upload(data.data(), data.size());
	myCmd->ComputeEncoder()->copyFromBuffer(source, sourceOffset, buffer, offset, data.size());
}

template <>
void CommandEncoder<kMetal>::ExecuteCommands(std::vector<CommandBuffer<kMetal>>&& secondaries) const
{
	// their commands were recorded inline, into this command buffer's render encoder (see CommandPool::BeginSecondary):
	// each is ended and handed back to its pool
	for (auto& secondary : secondaries)
	{
		ENSURE(secondary.IsSecondary());
		if (secondary.IsRecording())
			secondary.End();
		(void)secondary.Release();
	}
}

template <>
void CommandEncoder<kMetal>::FillBuffer(const Buffer<kMetal>& buffer, uint64_t offset, uint64_t size, uint32_t value) const
{
	ZoneScopedN("CommandEncoder::FillBuffer");

	MTL::Buffer* target = buffer;
	const uint64_t byteCount = size != 0 ? size : target->length() - offset;
	const auto byte = static_cast<uint8_t>(value & 0xFFU);
	if (value == byte * 0x01010101U)
	{
		// a value of four equal bytes (0, or SHADER_TYPES_OIT_NONE's ~0): the compute encoder's fill
		myCmd->ComputeEncoder()->fillBuffer(target, NS::Range(offset, byteCount), byte);
		return;
	}
	// another value: a buffer of it copied in (the command buffer's to release once its commands are done, resident until
	// then: commandpool::Free)
	ENSUREF(byteCount % 4 == 0, "FillBuffer fills a multiple of 4 bytes ({})", byteCount);
	auto& root = myCmd->Root();
	MTL::Buffer* source = root.pool->device->newBuffer(byteCount, MTL::ResourceStorageModeShared | MTL::ResourceHazardTrackingModeUntracked);
	ENSUREF(source != nullptr, "Failed to create a Metal buffer of {} bytes", byteCount);
	std::fill_n(static_cast<uint32_t*>(source->contents()), byteCount / 4, value);
	metal::MakeResident(root.pool->device, source);
	root.transients.push_back(source);
	myCmd->ComputeEncoder()->copyFromBuffer(source, 0, target, offset, byteCount);
}

template <>
void CommandEncoder<kMetal>::DispatchIndirect(const Buffer<kMetal>& buffer, uint64_t offset) const
{
	ZoneScopedN("CommandEncoder::DispatchIndirect");

	// the thread group counts from the buffer; the group's size the bound pipeline's entry point's (its numthreads)
	const auto& size = myCmd->computeThreadGroupSize;
	const MTL::Buffer* counts = buffer;
	commandencoder::PrepareDispatch(*myCmd)->dispatchThreadgroups(counts->gpuAddress() + offset, MTL::Size(size[0], size[1], size[2]));
}

// queue family ownership: the Metal backend has one queue (compute and transfer alias it), so nothing changes hands
template <>
void CommandEncoder<kMetal>::ReleaseOwnership(const Buffer<kMetal>&, uint32_t, uint32_t, PipelineStage, Access) const
{}

template <>
void CommandEncoder<kMetal>::AcquireOwnership(const Buffer<kMetal>&, uint32_t, uint32_t, PipelineStage, Access) const
{}

template <>
void CommandEncoder<kMetal>::ReleaseOwnership(const Image<kMetal>&, ImageLayout, uint32_t, uint32_t, PipelineStage, Access) const
{}

template <>
void CommandEncoder<kMetal>::AcquireOwnership(const Image<kMetal>&, ImageLayout, uint32_t, uint32_t, PipelineStage, Access) const
{}

template <>
void CommandEncoder<kMetal>::WriteAccelerationStructureCompactedSize(
	const AccelerationStructure<kMetal>& structure, const QueryPool<kMetal>& pool, uint32_t query) const
{
	// into the pool's buffer of sizes, 8 bytes a query, read once the command buffer is done (see QueryPool::Read)
	QueryPoolHandle<kMetal> object = pool;
	AccelerationStructureHandle<kMetal> handle = structure;
	ENSUREF(object->sizes != nullptr, "a compacted size written to a query pool of timestamps");
	std::scoped_lock lock{object->mutex};
	object->queries.at(query) = myCmd->Root().completion;
	myCmd->ComputeEncoder()->writeCompactedAccelerationStructureSize(
		handle, MTL4::BufferRange::Make(object->sizes->gpuAddress() + (uint64_t{query} * sizeof(uint64_t)), sizeof(uint64_t)));
}

template <>
void CommandEncoder<kMetal>::CopyBuffer(const Buffer<kMetal>& source, const Buffer<kMetal>& destination, uint64_t size, uint64_t offset) const
{
	ZoneScopedN("CommandEncoder::CopyBuffer");

	myCmd->ComputeEncoder()->copyFromBuffer(source, offset, destination, offset, size);
}

template <>
void CommandEncoder<kMetal>::DispatchThreads(const ComputeLaunchParameters& launch, uint32_t threadsX, uint32_t threadsY, uint32_t threadsZ) const
{
	ZoneScopedN("CommandEncoder::DispatchThreads");

	auto* encoder = commandencoder::PrepareDispatch(*myCmd);
	encoder->dispatchThreads(
		MTL::Size(threadsX, threadsY, threadsZ),
		MTL::Size(launch.threadGroupSize[0], launch.threadGroupSize[1], launch.threadGroupSize[2]));
}

template <>
void CommandEncoder<kMetal>::Dispatch(uint32_t groupCountX, uint32_t groupCountY, uint32_t groupCountZ) const
{
	ZoneScopedN("CommandEncoder::Dispatch");

	// the group's size the bound pipeline's entry point's (its numthreads: Metal takes it at the dispatch)
	const auto& size = myCmd->computeThreadGroupSize;
	commandencoder::PrepareDispatch(*myCmd)->dispatchThreadgroups(
		MTL::Size(groupCountX, groupCountY, groupCountZ), MTL::Size(size[0], size[1], size[2]));
}

template <>
void CommandEncoder<kMetal>::Barrier(PipelineStage /*srcStages*/, Access /*srcAccess*/, PipelineStage /*dstStages*/, Access /*dstAccess*/) const
{
	// within the open encoder: a barrier between its commands, whatever the stages (the resources are untracked and Metal
	// 4 orders nothing itself: a dispatch's indirect arguments written by the dispatch before it are a kDrawIndirect
	// destination too). the work of other encoders, before or after, is ordered as each begins (after the queue's work,
	// see CommandBufferObject::ComputeEncoder); the host's reads after a wait
	auto& root = myCmd->Root();
	if (root.computeEncoder != nullptr)
		root.computeEncoder->barrierAfterEncoderStages(
			MTL::StageDispatch | MTL::StageBlit | MTL::StageAccelerationStructure,
			MTL::StageDispatch | MTL::StageBlit | MTL::StageAccelerationStructure,
			MTL4::VisibilityOptionDevice);
	else if (root.renderEncoder != nullptr)
		root.renderEncoder->barrierAfterEncoderStages(
			MTL::StageVertex | MTL::StageFragment, MTL::StageVertex | MTL::StageFragment, MTL4::VisibilityOptionDevice);
}

template <>
void CommandEncoder<kMetal>::Barrier(const BarrierBatch<kMetal>& batch) const
{
	// (an image's move is a barrier alone: one for all of it)
	if (batch.srcStages != PipelineStage::kNone || batch.dstStages != PipelineStage::kNone || !batch.images.empty())
		Barrier(batch.srcStages, batch.srcAccess, batch.dstStages, batch.dstAccess);
}

} // namespace rhi
