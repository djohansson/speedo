#include "framegraph.h"

#include <core/assert.h>
#include <core/profiling.h>
#include <core/taskexecutor.h>

#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdlib>
#include <format>
#include <functional>
#include <numeric>
#include <ranges>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

bool ResourceUse::Writes() const noexcept
{
	return Any(
		access & (Access::kShaderWrite | Access::kTransferWrite | Access::kHostWrite | Access::kColorAttachmentWrite |
				  Access::kDepthStencilAttachmentWrite));
}

ResourceUse ResourceUse::ColorAttachment()
{
	return {
		.layout = ImageLayout::kColorAttachment,
		.stages = PipelineStage::kColorAttachmentOutput,
		.access = Access::kColorAttachmentRead | Access::kColorAttachmentWrite};
}

ResourceUse ResourceUse::DepthAttachment()
{
	return {
		.layout = ImageLayout::kDepthStencilAttachment,
		.stages = PipelineStage::kEarlyFragmentTests | PipelineStage::kLateFragmentTests,
		.access = Access::kDepthStencilAttachmentRead | Access::kDepthStencilAttachmentWrite};
}

ResourceUse ResourceUse::Sampled(PipelineStage stages)
{
	return {.layout = ImageLayout::kShaderReadOnly, .stages = stages, .access = Access::kShaderRead};
}

ResourceUse ResourceUse::Storage(PipelineStage stages, Access access)
{
	return {.layout = ImageLayout::kGeneral, .stages = stages, .access = access};
}

ResourceUse ResourceUse::TransferSource()
{
	return {.layout = ImageLayout::kTransferSource, .stages = PipelineStage::kTransfer, .access = Access::kTransferRead};
}

ResourceUse ResourceUse::TransferDestination()
{
	return {.layout = ImageLayout::kTransferDestination, .stages = PipelineStage::kTransfer, .access = Access::kTransferWrite};
}

ResourceUse ResourceUse::HostRead()
{
	return {.layout = ImageLayout::kUndefined, .stages = PipelineStage::kHost, .access = Access::kHostRead};
}

ResourceUse ResourceUse::Indirect()
{
	return {.layout = ImageLayout::kUndefined, .stages = PipelineStage::kDrawIndirect, .access = Access::kIndirectCommandRead};
}

ResourceUse ResourceUse::Present()
{
	return {.layout = ImageLayout::kPresent, .stages = PipelineStage::kBottomOfPipe, .access = Access::kNone};
}

void FrameGraph::PassBuilder::Use(ImageId image, const ResourceUse& use)
{
	ENSURE(image.index < myGraph.myResources.size() && myGraph.myResources[image.index].image);
	myGraph.myPasses[myPass].uses.emplace_back(image.index, use);
}

void FrameGraph::PassBuilder::Use(BufferId buffer, const ResourceUse& use)
{
	ENSURE(buffer.index < myGraph.myResources.size() && !myGraph.myResources[buffer.index].image);
	myGraph.myPasses[myPass].uses.emplace_back(buffer.index, use);
}

void FrameGraph::PassBuilder::ColorAttachment(ImageId image, LoadOp load, StoreOp store, const ClearValue& clear)
{
	auto& pass = myGraph.myPasses[myPass];
	// color attachments come before the depth attachment
	ENSURE(pass.attachments.empty() || !Any(myGraph.myResources[pass.attachments.back().resource].imageDesc.aspect & ImageAspect::kDepth));
	Use(image, ResourceUse::ColorAttachment());
	pass.attachments.push_back({.resource = image.index, .load = load, .store = store, .clear = clear});
}

void FrameGraph::PassBuilder::DepthAttachment(ImageId image, LoadOp load, StoreOp store, const ClearValue& clear)
{
	Use(image, ResourceUse::DepthAttachment());
	myGraph.myPasses[myPass].attachments.push_back({.resource = image.index, .load = load, .store = store, .clear = clear});
}

void FrameGraph::PassBuilder::Contents(SubpassContents contents)
{
	myGraph.myPasses[myPass].contents = contents;
}

void FrameGraph::PassBuilder::SideEffects()
{
	myGraph.myPasses[myPass].sideEffects = true;
}

void FrameGraph::PassBuilder::AsyncCompute()
{
	myGraph.myPasses[myPass].async = true;
}

void FrameGraph::PassBuilder::Serial()
{
	myGraph.myPasses[myPass].serial = true;
}

FrameGraph::~FrameGraph()
{
	// what is placed in the blocks goes before them
	for (auto& pass : myPasses)
		pass.renderTarget.reset();
	for (auto& resource : myResources)
	{
		resource.transientView.reset();
		resource.transientImage.reset();
		resource.transientBuffer.reset();
	}
	myBlocks.clear();
}

FrameGraph::ImageId FrameGraph::CreateImage(ImageDesc desc)
{
	ENSURE(!myCompiled);
	auto& resource = myResources.emplace_back();
	resource.name = desc.name;
	resource.imageDesc = std::move(desc);
	return {static_cast<uint32_t>(myResources.size() - 1)};
}

void FrameGraph::SetImageDownscale(ImageId image, uint32_t downscale)
{
	auto& resource = myResources.at(image.index);
	ENSUREF(!resource.imported && downscale > 0, "{} takes no share of the frame's size", resource.name);
	if (resource.imageDesc.downscale == downscale)
		return;
	resource.imageDesc.downscale = downscale;
	myTransientsStale = true;
}

void FrameGraph::SetImageExtent(ImageId image, rhi::Extent2d extent)
{
	auto& resource = myResources.at(image.index);
	ENSUREF(!resource.imported && resource.imageDesc.extent.width > 0 && extent.width > 0 && extent.height > 0, "{} has no extent of its own", resource.name);
	if (resource.imageDesc.extent.width == extent.width && resource.imageDesc.extent.height == extent.height)
		return;
	resource.imageDesc.extent = extent;
	myTransientsStale = true;
}

void FrameGraph::SetBufferSize(BufferId buffer, uint64_t size)
{
	auto& resource = myResources.at(buffer.index);
	ENSUREF(!resource.imported && !resource.bufferDesc.sizeOf && size > 0, "{} has no size of its own", resource.name);
	if (resource.bufferDesc.size == size)
		return;
	resource.bufferDesc.size = size;
	myTransientsStale = true;
}

FrameGraph::BufferId FrameGraph::CreateBuffer(BufferDesc desc)
{
	ENSURE(!myCompiled);
	auto& resource = myResources.emplace_back();
	resource.name = desc.name;
	resource.image = false;
	resource.bufferDesc = std::move(desc);
	return {static_cast<uint32_t>(myResources.size() - 1)};
}

FrameGraph::ImageId FrameGraph::ImportImage(std::string name, ImageAspect aspect)
{
	ENSURE(!myCompiled);
	auto& resource = myResources.emplace_back();
	resource.name = std::move(name);
	resource.imported = true;
	resource.imageDesc.aspect = aspect;
	return {static_cast<uint32_t>(myResources.size() - 1)};
}

FrameGraph::BufferId FrameGraph::ImportBuffer(std::string name)
{
	ENSURE(!myCompiled);
	auto& resource = myResources.emplace_back();
	resource.name = std::move(name);
	resource.image = false;
	resource.imported = true;
	return {static_cast<uint32_t>(myResources.size() - 1)};
}

FrameGraph::PassId FrameGraph::AddPass(std::string name, core::std_extra::function_ref<void(PassBuilder& builder)> setup, ExecuteFunction execute)
{
	ENSURE(!myCompiled);
	auto& pass = myPasses.emplace_back();
	pass.name = std::move(name);
	pass.execute = std::move(execute);
	PassBuilder builder(*this, static_cast<uint32_t>(myPasses.size() - 1));
	setup(builder);
	// a pass on the compute queue is a compute pass
	auto& added = myPasses.back();
	added.async = framegraph::Async(added.name, added.async);
	if (added.async)
	{
		constexpr auto kGraphicsStages = PipelineStage::kVertexShader | PipelineStage::kFragmentShader |
										 PipelineStage::kColorAttachmentOutput | PipelineStage::kAllGraphics |
										 PipelineStage::kEarlyFragmentTests | PipelineStage::kLateFragmentTests;
		ENSUREF(added.attachments.empty(), "{} has attachments: it can't run on the compute queue (PassBuilder::AsyncCompute, SPEEDO_ASYNC_COMPUTE)", added.name);
		for (const auto& [index, use] : added.uses)
			ENSUREF(
				!Any(use.stages & kGraphicsStages),
				"{} uses {} in graphics stages: it can't run on the compute queue (PassBuilder::AsyncCompute, SPEEDO_ASYNC_COMPUTE)",
				added.name,
				myResources[index].name);
	}
	return {static_cast<uint32_t>(myPasses.size() - 1)};
}

void FrameGraph::SetEnabled(PassId pass, bool enabled)
{
	myPasses.at(pass.index).enabled = enabled;
}

void FrameGraph::Bind(ImageId image, IRenderTarget& target, uint32_t index)
{
	auto& resource = myResources.at(image.index);
	ENSURE(resource.imported && resource.image);
	resource.boundImage = std::pair{&target, index};
}

void FrameGraph::Bind(ImageId image, Image& bound)
{
	auto& resource = myResources.at(image.index);
	ENSURE(resource.imported && resource.image);
	resource.boundImage = &bound;
}

void FrameGraph::Bind(BufferId buffer, Buffer& bound)
{
	auto& resource = myResources.at(buffer.index);
	ENSURE(resource.imported && !resource.image);
	resource.boundBuffer = &bound;
}

IRenderTarget* FrameGraph::GetRenderTarget(std::string_view pass)
{
	for (const auto& candidate : myPasses)
	{
		if (candidate.name != pass || !candidate.live || !candidate.renderTarget)
			continue;
		// its attachments' operations and clear values as the pass records them (see InternalRecord): a render target
		// knows the formats a pipeline is made for once they are set (Vulkan's dynamic rendering info), and before the
		// pass first recorded, a pipeline asked for from it was made for none (two cold FragmentMain pipelines, 17 s each,
		// that no pass drew with)
		auto* target = candidate.renderTarget.get();
		for (size_t attachmentIt = 0; attachmentIt < candidate.attachments.size(); attachmentIt++)
		{
			const auto& attachment = candidate.attachments[attachmentIt];
			const auto& resource = myResources[attachment.resource];
			bool depth = Any(resource.imageDesc.aspect & ImageAspect::kDepth);
			auto index = static_cast<uint32_t>(attachmentIt);
			target->SetLoadOp(attachment.load, index, depth ? attachment.load : LoadOp{});
			target->SetStoreOp(attachment.store, index, depth ? attachment.store : StoreOp{});
			target->SetClearValue(attachment.clear, index);
		}
		return target;
	}
	return nullptr;
}

Image& FrameGraph::GetImage(ImageId image) const
{
	const auto& resource = myResources.at(image.index);
	if (resource.imported)
	{
		ENSUREF(std::holds_alternative<Image*>(resource.boundImage), "{} isn't bound as an image", resource.name);
		return *std::get<Image*>(resource.boundImage);
	}
	ENSUREF(resource.transientImage, "{} isn't used by any pass", resource.name);
	return *resource.transientImage;
}

const ImageView& FrameGraph::GetView(ImageId image) const
{
	const auto& resource = myResources.at(image.index);
	ENSUREF(resource.transientView, "{} isn't a transient used by any pass", resource.name);
	return *resource.transientView;
}

Buffer& FrameGraph::GetBuffer(BufferId buffer) const
{
	const auto& resource = myResources.at(buffer.index);
	if (resource.imported)
	{
		ENSUREF(resource.boundBuffer, "{} isn't bound", resource.name);
		return *resource.boundBuffer;
	}
	ENSUREF(resource.transientBuffer, "{} isn't used by any pass", resource.name);
	return *resource.transientBuffer;
}

void FrameGraph::InternalCull()
{
	// backwards: a pass is needed if it has side effects, writes an imported resource, or writes what a needed pass after
	// it uses
	std::vector<bool> needed(myResources.size(), false);
	for (auto passIt = myPasses.rbegin(); passIt != myPasses.rend(); ++passIt)
	{
		auto& pass = *passIt;
		pass.live = pass.sideEffects;
		for (const auto& [resource, use] : pass.uses)
			pass.live |= use.Writes() && (myResources[resource].imported || needed[resource]);
		if (pass.live)
			for (const auto& [resource, use] : pass.uses)
				needed[resource] = true;
	}
}

void FrameGraph::InternalSchedule(bool async)
{
	// the live passes' dependencies, by what they use, as added: a pass follows the last that wrote what it uses, and if
	// it writes it, the passes that used it since (a move to another layout, where images have layouts, is a write)
	const auto passCount = static_cast<uint32_t>(myPasses.size());
	std::vector<std::vector<uint32_t>> dependencies(passCount);
	{
		std::vector<uint32_t> lastWriter(myResources.size(), UINT32_MAX);
		std::vector<std::vector<uint32_t>> usersSince(myResources.size());
		std::vector<ImageLayout> layouts(myResources.size(), ImageLayout::kUndefined);
		uint32_t lastPinned = UINT32_MAX; // the last pass with side effects (see below)
		std::vector<uint32_t> sincePinned;
		for (uint32_t passIt = 0; passIt < passCount; passIt++)
		{
			const auto& pass = myPasses[passIt];
			if (!pass.live)
				continue;
			auto& passDependencies = dependencies[passIt];
			auto follow = [&](uint32_t other)
			{
				if (other != UINT32_MAX && other != passIt)
					passDependencies.push_back(other);
			};
			// a pass with side effects does what its uses don't say (the ui's uploads, the host's reads): no pass moves past
			// it, either way
			follow(lastPinned);
			if (pass.sideEffects)
				for (auto other : sincePinned)
					follow(other);
			for (const auto& [index, use] : pass.uses)
			{
				bool moves = myImageLayouts && myResources[index].image && use.layout != ImageLayout::kUndefined &&
							 layouts[index] != ImageLayout::kUndefined && layouts[index] != use.layout;
				follow(lastWriter[index]);
				if (use.Writes() || moves)
				{
					for (auto other : usersSince[index])
						follow(other);
					lastWriter[index] = passIt;
					usersSince[index].clear();
				}
				else
					usersSince[index].push_back(passIt);
				if (use.layout != ImageLayout::kUndefined)
					layouts[index] = use.layout;
			}
			std::ranges::sort(passDependencies);
			const auto [first, last] = std::ranges::unique(passDependencies);
			passDependencies.erase(first, last);
			if (pass.sideEffects)
			{
				lastPinned = passIt;
				sincePinned.clear();
			}
			else
				sincePinned.push_back(passIt);
		}
	}

	// the order: a list schedule, each step the first pass as added among those whose dependencies are recorded. where
	// a pass runs on the compute queue, the compute queue's passes before the graphics queue's (they start as soon as what
	// they use is recorded), and the graphics queue's that don't use what the compute queue's recorded since the graphics
	// queue last waited for it before those that do (which wait: see Execute)
	static const bool kReorder = []
	{
		const char* value = std::getenv("SPEEDO_REORDER_PASSES");
		return value == nullptr || std::string_view(value) != "0";
	}();
	bool reorder = kReorder && async && std::ranges::any_of(myPasses, [](const Pass& pass) { return pass.live && pass.async; });
	myOrder.clear();
	{
		std::vector<uint32_t> waiting(passCount, 0);
		std::vector<std::vector<uint32_t>> dependents(passCount);
		std::vector<uint32_t> ready;
		for (uint32_t passIt = 0; passIt < passCount; passIt++)
		{
			if (!myPasses[passIt].live)
				continue;
			waiting[passIt] = static_cast<uint32_t>(dependencies[passIt].size());
			for (auto other : dependencies[passIt])
				dependents[other].push_back(passIt);
			if (waiting[passIt] == 0)
				ready.push_back(passIt);
		}
		std::vector<bool> pending(passCount, false); // the compute queue's, recorded since the graphics queue last waited
		auto waitsForCompute = [&](uint32_t passIt)
		{ return std::ranges::any_of(dependencies[passIt], [&](uint32_t other) { return pending[other]; }); };
		while (!ready.empty())
		{
			std::ranges::sort(ready);
			auto chosen = ready.begin();
			if (reorder)
			{
				auto computePass = std::ranges::find_if(ready, [this](uint32_t passIt) { return myPasses[passIt].async; });
				auto freeGraphicsPass = std::ranges::find_if(
					ready, [&](uint32_t passIt) { return !myPasses[passIt].async && !waitsForCompute(passIt); });
				chosen = computePass != ready.end() ? computePass : freeGraphicsPass != ready.end() ? freeGraphicsPass : ready.begin();
			}
			auto passIt = *chosen;
			ready.erase(chosen);
			if (myPasses[passIt].async && reorder)
				pending[passIt] = true;
			else if (waitsForCompute(passIt))
				std::ranges::fill(pending, false);
			myOrder.push_back(passIt);
			for (auto other : dependents[passIt])
				if (--waiting[other] == 0)
					ready.push_back(other);
		}
	}
	ENSURE(myOrder.size() == static_cast<size_t>(std::ranges::count_if(myPasses, [](const Pass& pass) { return pass.live; })));

	// the live passes' resources: their lifetimes, by their places in the order, and the usages of the transients
	for (uint32_t place = 0; place < myOrder.size(); place++)
	{
		const auto& pass = myPasses[myOrder[place]];
		for (const auto& [index, use] : pass.uses)
		{
			auto& resource = myResources[index];
			resource.firstPass = std::min(resource.firstPass, place);
			resource.lastPass = std::max(resource.lastPass, place);
			if (resource.image)
			{
				switch (use.layout)
				{
				case ImageLayout::kColorAttachment: resource.imageUsage |= ImageUsage::kColorAttachment; break;
				case ImageLayout::kDepthStencilAttachment: resource.imageUsage |= ImageUsage::kDepthStencilAttachment; break;
				case ImageLayout::kShaderReadOnly: resource.imageUsage |= ImageUsage::kSampled; break;
				case ImageLayout::kGeneral: resource.imageUsage |= ImageUsage::kStorage; break;
				case ImageLayout::kTransferSource: resource.imageUsage |= ImageUsage::kTransferSource; break;
				case ImageLayout::kTransferDestination: resource.imageUsage |= ImageUsage::kTransferDestination; break;
				default: break;
				}
			}
			else
			{
				if (Any(use.access & (Access::kShaderRead | Access::kShaderWrite)))
					resource.bufferUsage |= BufferUsage::kStorage;
				if (Any(use.access & Access::kTransferRead))
					resource.bufferUsage |= BufferUsage::kTransferSource;
				if (Any(use.access & Access::kTransferWrite))
					resource.bufferUsage |= BufferUsage::kTransferDestination;
				if (Any(use.access & Access::kIndirectCommandRead))
					resource.bufferUsage |= BufferUsage::kIndirect;
			}
		}
	}
	// a transient's contents don't outlive the frame: its first use must write it, not read or load it
	for (uint32_t place = 0; place < myOrder.size(); place++)
	{
		const auto& pass = myPasses[myOrder[place]];
		for (const auto& [index, use] : pass.uses)
			ENSUREF(
				myResources[index].imported || myResources[index].imageDesc.persistent || myResources[index].firstPass != place ||
					use.Writes(),
				"{}: the first use of transient {} reads it",
				pass.name,
				myResources[index].name);
		for (const auto& attachment : pass.attachments)
			ENSUREF(
				myResources[attachment.resource].imported || myResources[attachment.resource].imageDesc.persistent ||
					myResources[attachment.resource].firstPass != place || attachment.load != LoadOp::kLoad,
				"{}: the first use of transient {} loads it",
				pass.name,
				myResources[attachment.resource].name);
	}

	for (auto& resource : myResources)
		if (resource.image && resource.imageDesc.mipChain)
			// mips are blitted from the level above (see Image::GenerateMips)
			resource.imageUsage |= ImageUsage::kTransferSource | ImageUsage::kTransferDestination;
}

void FrameGraph::InternalCreateTransients(Device& device)
{
	ZoneScopedN("FrameGraph::InternalCreateTransients");

	// what is placed in the blocks goes before them
	for (auto& pass : myPasses)
		pass.renderTarget.reset();
	for (auto& resource : myResources)
	{
		resource.transientView.reset();
		resource.transientImage.reset();
		resource.transientBuffer.reset();
		resource.overlaps.clear();
		resource.states = {};
		resource.queueUses = {};
	}
	myBlocks.clear();

	// the transients the live passes use, with what they need of the memory
	std::vector<uint32_t> transients;
	std::vector<ImageCreateDesc> imageDescs(myResources.size());
	std::vector<BufferCreateDesc> bufferDescs(myResources.size());
	std::vector<MemoryRequirements> requirements(myResources.size());
	for (uint32_t index = 0; index < myResources.size(); index++)
	{
		auto& resource = myResources[index];
		if (resource.imported || resource.firstPass == UINT32_MAX)
			continue;

		transients.push_back(index);
		if (resource.image)
		{
			const auto& desc = resource.imageDesc;
			const auto& frame = desc.outputSized ? myOutputExtent : myExtent;
			auto extent = desc.extent.width > 0 ? desc.extent
												: Extent2d{
													  .width = std::max((frame.width + desc.downscale - 1) / desc.downscale, 1U),
													  .height = std::max((frame.height + desc.downscale - 1) / desc.downscale, 1U)};
			imageDescs[index] = ImageCreateDesc{
				device.CreateDeviceObjectCreateDesc(resource.name),
				extent,
				desc.format,
				ImageTiling::kOptimal,
				resource.imageUsage,
				MemoryProperty::kDeviceLocal,
				desc.aspect,
				ImageLayout::kUndefined,
				// a chain down to 1x1
				desc.mipChain ? static_cast<uint32_t>(std::bit_width(std::max(extent.width, extent.height))) : 1};
			requirements[index] = Image::GetMemoryRequirements(device, imageDescs[index]);
		}
		else
		{
			const auto& desc = resource.bufferDesc;
			bufferDescs[index] = BufferCreateDesc{
				device.CreateDeviceObjectCreateDesc(resource.name),
				std::max<uint64_t>(desc.sizeOf ? desc.sizeOf(myExtent) : desc.size, 4),
				resource.bufferUsage,
				MemoryProperty::kDeviceLocal};
			requirements[index] = Buffer::GetMemoryRequirements(device, bufferDescs[index]);
		}
		resource.size = requirements[index].size;
	}

	// what the compute queue's passes use, where the device runs it beside the graphics queue: its passes run while the
	// graphics queue's after them do, so the passes' order is no lifetime
	std::vector<bool> asyncUsed(myResources.size(), false);
	if (device.GetLimits().asyncCompute && &device.GetQueue(kQueueTypeCompute) != &device.GetQueue(kQueueTypeGraphics))
		for (const auto& pass : myPasses)
			if (pass.live && pass.async)
				for (const auto& [index, use] : pass.uses)
					asyncUsed[index] = true;

	// placement: images and buffers in blocks of their own (so that no buffer-image granularity applies between them),
	// per set of memory types they allow. largest first, each at the lowest offset where it overlaps none of the
	// transients placed there whose lifetimes overlap its own.
	// (a persistent one's lifetime is every frame's: it overlaps them all; and so is one the compute queue's passes use)
	auto lifetimesOverlap = [this, &asyncUsed](uint32_t a, uint32_t b)
	{
		const auto& ra = myResources[a];
		const auto& rb = myResources[b];
		return ra.imageDesc.persistent || rb.imageDesc.persistent || asyncUsed[a] || asyncUsed[b] ||
			   !(ra.lastPass < rb.firstPass || rb.lastPass < ra.firstPass);
	};
	auto bytesOverlap = [this](uint32_t a, uint32_t b)
	{
		const auto& ra = myResources[a];
		const auto& rb = myResources[b];
		return ra.offset < rb.offset + rb.size && rb.offset < ra.offset + ra.size;
	};

	std::ranges::sort(transients, [&](uint32_t a, uint32_t b) { return requirements[a].size > requirements[b].size; });
	struct Block
	{
		bool image;
		uint32_t memoryTypeBits;
		uint64_t size = 0;
		uint64_t alignment = 1;
		std::vector<uint32_t> placed;
	};
	std::vector<Block> blocks;
	myUnaliasedTransientMemorySize = 0;
	for (auto index : transients)
	{
		auto& resource = myResources[index];
		const auto& requirement = requirements[index];
		myUnaliasedTransientMemorySize += requirement.size;

		auto blockIt = std::ranges::find_if(
			blocks,
			[&](const Block& block) { return block.image == resource.image && block.memoryTypeBits == requirement.memoryTypeBits; });
		if (blockIt == blocks.end())
			blockIt = blocks.insert(blocks.end(), Block{.image = resource.image, .memoryTypeBits = requirement.memoryTypeBits});
		auto& block = *blockIt;

		// candidates: the start, and the end of every placed transient whose lifetime overlaps
		auto alignUp = [&requirement](uint64_t offset) { return (offset + requirement.alignment - 1) / requirement.alignment * requirement.alignment; };
		std::vector<uint64_t> candidates{0};
		for (auto other : block.placed)
			if (lifetimesOverlap(index, other))
				candidates.push_back(alignUp(myResources[other].offset + myResources[other].size));
		std::ranges::sort(candidates);
		for (auto candidate : candidates)
		{
			resource.offset = candidate;
			if (std::ranges::none_of(block.placed, [&](uint32_t other) { return lifetimesOverlap(index, other) && bytesOverlap(index, other); }))
				break;
		}
		resource.block = static_cast<uint32_t>(blockIt - blocks.begin());
		block.placed.push_back(index);
		block.size = std::max(block.size, resource.offset + resource.size);
		block.alignment = std::max(block.alignment, requirement.alignment);
	}

	myTransientMemorySize = 0;
	myBlocks.reserve(blocks.size());
	for (const auto& block : blocks)
	{
		myTransientMemorySize += block.size;
		myBlocks.emplace_back(
			device.GetAllocator(),
			MemoryRequirements{.size = block.size, .alignment = block.alignment, .memoryTypeBits = block.memoryTypeBits},
			MemoryProperty::kDeviceLocal,
			block.image ? "FrameGraph Images" : "FrameGraph Buffers");
	}

	for (auto index : transients)
	{
		auto& resource = myResources[index];
		for (auto other : blocks[resource.block].placed)
			if (bytesOverlap(index, other))
				resource.overlaps.push_back(other);

		if (resource.image)
		{
			auto format = imageDescs[index].format;
			resource.transientImage = std::make_shared<Image>(std::move(imageDescs[index]), myBlocks[resource.block], resource.offset);
			// for sampling or storage (views need one of those usages, or an attachment's): the depth of a depth stencil image
			if (Any(resource.imageUsage & (ImageUsage::kSampled | ImageUsage::kStorage)))
			{
				auto aspect = Any(resource.imageDesc.aspect & ImageAspect::kDepth) ? ImageAspect::kDepth : resource.imageDesc.aspect;
				resource.transientView = std::make_unique<ImageView>(ImageViewCreateDesc{
					device.CreateDeviceObjectCreateDesc(std::format("{} View", resource.name)), *resource.transientImage, format, aspect});
			}
		}
		else
			resource.transientBuffer = std::make_unique<Buffer>(std::move(bufferDescs[index]), myBlocks[resource.block], resource.offset);
	}

	// the raster passes over transients get a render target each, also those with the same attachments: a render target
	// holds what its pass began it with (the attachments' operations and clear values, the rendering begun), and the
	// passes record at once
	for (auto& pass : myPasses)
	{
		if (!pass.live || pass.attachments.empty() || myResources[pass.attachments.front().resource].imported)
			continue;

		std::vector<std::shared_ptr<Image>> images;
		for (const auto& attachment : pass.attachments)
		{
			const auto& resource = myResources[attachment.resource];
			ENSUREF(!resource.imported, "{}: attachments are all transient or all imported", pass.name);
			images.push_back(resource.transientImage);
		}
		pass.renderTarget = std::make_unique<RenderImageSet>(std::move(images));
	}
}

bool FrameGraph::Compile(Device& device, Extent2d extent, Extent2d outputExtent)
{
	ZoneScopedN("FrameGraph::Compile");

	if (!myCompiled)
	{
		myImageLayouts = device.GetLimits().imageLayouts;
		myGeneralLayoutShared = device.GetLimits().generalLayoutShared;
		myParallelRecording = framegraph::ParallelRecording();
		InternalCull();
		InternalSchedule(device.GetLimits().asyncCompute && &device.GetQueue(kQueueTypeCompute) != &device.GetQueue(kQueueTypeGraphics));
		myCompiled = true;
	}
	else if (
		!myTransientsStale && extent.width == myExtent.width && extent.height == myExtent.height &&
		outputExtent.width == myOutputExtent.width && outputExtent.height == myOutputExtent.height)
		return false;

	myExtent = extent;
	myOutputExtent = outputExtent;
	myTransientsStale = false;
	for (auto& resource : myResources)
		resource.persistentValid = false;
	InternalCreateTransients(device);
	return true;
}

ImageLayout FrameGraph::InternalLayout(const Resource& resource) const
{
	if (!resource.imported)
		return resource.transientImage->GetDesc().layout;
	if (const auto* bound = std::get_if<std::pair<IRenderTarget*, uint32_t>>(&resource.boundImage))
		return bound->first->GetLayout(bound->second);
	ENSUREF(std::holds_alternative<Image*>(resource.boundImage), "{} isn't bound", resource.name);
	return std::get<Image*>(resource.boundImage)->GetDesc().layout;
}

FrameGraph::Step FrameGraph::InternalBeginStep(QueueIndex queue, uint32_t pass) const
{
	return {
		.queue = queue,
		.pass = pass,
		.firstTransition = static_cast<uint32_t>(myPlannedTransitions.size()),
		.firstHandOff = static_cast<uint32_t>(myPlannedHandOffs.size())};
}

void FrameGraph::InternalPlanTransition(Step& step, uint32_t index, ImageLayout layout, QueueIndex queue)
{
	auto& resource = myResources[index];
	myPlannedTransitions.push_back({.resource = index, .from = InternalLayout(resource), .to = layout});
	step.transitionCount++;
	// the image is tracked where the transition leaves it, for what is planned next (and for what is recorded outside
	// the graph, after all of it)
	if (!resource.imported)
		resource.transientImage->SetLayout(layout, resource.imageDesc.aspect);
	else if (auto* bound = std::get_if<std::pair<IRenderTarget*, uint32_t>>(&resource.boundImage))
		bound->first->SetLayout(layout, resource.imageDesc.aspect, bound->second);
	else
		std::get<Image*>(resource.boundImage)->SetLayout(layout, resource.imageDesc.aspect);
	resource.generalHolder = layout == ImageLayout::kGeneral ? queue : kQueueCount;
}

Image* FrameGraph::InternalImage(const Resource& resource) const
{
	if (!resource.imported)
		return resource.transientImage.get();
	if (const auto* bound = std::get_if<Image*>(&resource.boundImage))
		return *bound;
	return nullptr;
}

bool FrameGraph::InternalGraphicsMove(const Resource& resource, const ResourceUse& use, bool discards) const
{
	if (!myImageLayouts || !resource.image || use.layout == ImageLayout::kUndefined || discards)
		return false;
	auto layout = InternalLayout(resource);
	if (layout == ImageLayout::kColorAttachment || layout == ImageLayout::kDepthStencilAttachment || layout == ImageLayout::kPresent)
		return true;
	return myHandOffs && layout == ImageLayout::kGeneral && resource.generalHolder == kGraphicsQueue;
}

void FrameGraph::InternalPlanRelease(Step& step, uint32_t index, QueueIndex queue)
{
	auto& resource = myResources[index];
	ENSUREF(
		InternalImage(resource) != nullptr,
		"{}: a render target's attachment can't move between queues in the general layout",
		resource.name);
	const auto& state = resource.states[queue];
	auto stages = state.writeStages | state.readStages;
	myPlannedHandOffs.push_back(
		{.resource = index,
		 .acquire = false,
		 .stages = stages == PipelineStage::kNone ? PipelineStage::kAllCommands : stages,
		 .access = state.writeAccess});
	step.handOffCount++;
	resource.generalHolder = kQueueCount;
}

void FrameGraph::InternalPlanAcquire(Step& step, uint32_t index, QueueIndex queue, const ResourceUse& use)
{
	auto& resource = myResources[index];
	ENSUREF(
		InternalImage(resource) != nullptr,
		"{}: a render target's attachment can't move between queues in the general layout",
		resource.name);
	ENSUREF(resource.generalHolder != (queue == kGraphicsQueue ? kComputeQueue : kGraphicsQueue), "{}: used while the other queue holds it", resource.name);
	myPlannedHandOffs.push_back({.resource = index, .acquire = true, .stages = use.stages, .access = use.access});
	step.handOffCount++;
	resource.generalHolder = queue;
}

void FrameGraph::InternalPlanBarriers(Step& step, const Pass& pass, QueueIndex queue)
{
	std::vector<std::pair<uint32_t, ImageLayout>> transitions;
	std::vector<std::pair<uint32_t, const ResourceUse*>> acquires; // hand-offs (see Resource::generalHolder)

	auto wait = [&step](PipelineStage stages, Access access, const ResourceUse& use)
	{
		if (stages == PipelineStage::kNone)
			return;
		step.srcStages |= stages;
		step.srcAccess |= access;
		step.dstStages |= use.stages;
		step.dstAccess |= use.access;
	};

	for (const auto& [index, use] : pass.uses)
	{
		auto& resource = myResources[index];
		auto prior = resource.states[queue];
		bool layoutChange = resource.image && use.layout != ImageLayout::kUndefined && InternalLayout(resource) != use.layout;

		if (!resource.imported && !resource.usedThisFrame && resource.imageDesc.persistent && resource.persistentValid)
			resource.usedThisFrame = true; // what the last frame left in it, as it left it
		else if (!resource.imported && !resource.usedThisFrame)
		{
			// the first use this frame: after whatever last used its memory (it, or a transient over the same bytes), whose
			// contents it doesn't need (see ImageDesc)
			resource.usedThisFrame = true;
			resource.persistentValid = resource.imageDesc.persistent;
			for (auto other : resource.overlaps)
			{
				const auto& state = myResources[other].states[queue];
				wait(state.writeStages | state.readStages, state.writeAccess, use);
			}
			if (resource.image)
			{
				resource.transientImage->Discard();
				layoutChange = use.layout != ImageLayout::kUndefined;
			}
			prior = {};
		}

		// in the general layout, released by a hand-off: acquired before its use, and before its move to another layout (an
		// ownership transfer keeps the layout: rhi's CommandEncoder::AcquireOwnership). the other queue's uses are made
		// visible by the timeline wait for its release; this queue's own still wait as below
		if (myHandOffs && resource.image && use.layout != ImageLayout::kUndefined && InternalLayout(resource) == ImageLayout::kGeneral &&
			resource.generalHolder != queue)
			acquires.emplace_back(index, &use);

		if (layoutChange)
		{
			// the transition waits for its old layout's uses, and makes the image available to its new layout's
			transitions.emplace_back(index, use.layout);
			prior = {};
		}
		else if (use.Writes())
			wait(prior.writeStages | prior.readStages, prior.writeAccess, use);
		else if (prior.writeStages != PipelineStage::kNone &&
				 ((use.stages & prior.readStages) != use.stages || (use.access & prior.readAccess) != use.access))
			wait(prior.writeStages, prior.writeAccess, use);

		if (use.Writes())
			resource.states[queue] = {.writeStages = use.stages, .writeAccess = use.access};
		else
		{
			resource.states[queue] = prior;
			resource.states[queue].readStages |= use.stages;
			resource.states[queue].readAccess |= use.access;
		}
	}

	// (after the loop: a transition's old layout is the one the image is in before the pass, which an acquire keeps)
	for (auto [index, use] : acquires)
		InternalPlanAcquire(step, index, queue, *use);
	for (auto [index, layout] : transitions)
		InternalPlanTransition(step, index, layout, queue);
}

void FrameGraph::InternalRecordBarriers(const Step& step, CommandBufferHandle cmd) const
{
	CommandEncoder encoder(cmd);
	// the step's memory barrier and its images' moves recorded together, in one command where the backend can (see
	// rhi::BarrierBatch)
	BarrierBatch barriers{.srcStages = step.srcStages, .srcAccess = step.srcAccess, .dstStages = step.dstStages, .dstAccess = step.dstAccess};
	if (step.srcStages == PipelineStage::kNone)
		barriers.dstStages = PipelineStage::kNone;
	// the hand-offs in the general layout, which they keep (see Resource::generalHolder): the acquires before the
	// transitions (a pass's, out of the layout it was acquired in), the releases after (the graphics queue's before a
	// compute submission, of what its moves left in the layout)
	auto other = step.queue == kGraphicsQueue ? kComputeQueue : kGraphicsQueue;
	auto handOffs = std::span(myPlannedHandOffs).subspan(step.firstHandOff, step.handOffCount);
	for (const auto& handOff : handOffs)
		if (handOff.acquire)
			encoder.AcquireOwnership(
				*InternalImage(myResources[handOff.resource]),
				ImageLayout::kGeneral,
				myQueueFamilies[other],
				myQueueFamilies[step.queue],
				handOff.stages,
				handOff.access);
	auto transitions = std::span(myPlannedTransitions).subspan(step.firstTransition, step.transitionCount);
	barriers.images.reserve(transitions.size());
	for (const auto& transition : transitions)
	{
		const auto& resource = myResources[transition.resource];
		if (!resource.imported)
			resource.transientImage->TransitionFrom(barriers, transition.from, transition.to, resource.imageDesc.aspect);
		else if (const auto* bound = std::get_if<std::pair<IRenderTarget*, uint32_t>>(&resource.boundImage))
			bound->first->TransitionFrom(barriers, transition.from, transition.to, resource.imageDesc.aspect, bound->second);
		else
			std::get<Image*>(resource.boundImage)->TransitionFrom(barriers, transition.from, transition.to, resource.imageDesc.aspect);
	}
	encoder.Barrier(barriers);
	for (const auto& handOff : handOffs)
		if (!handOff.acquire)
			encoder.ReleaseOwnership(
				*InternalImage(myResources[handOff.resource]),
				ImageLayout::kGeneral,
				myQueueFamilies[step.queue],
				myQueueFamilies[other],
				handOff.stages,
				handOff.access);
}

namespace framegraph
{

// a pass's gpu scope, named after it
GpuProfiler::Scope BeginPassScope(
	GpuProfiler* profiler, CommandBufferHandle cmd, std::string_view name, uint64_t group, rhi::PipelineStage stage)
{
	static constexpr SourceLocationData kLocation = SOURCE_LOCATION_DATA(pass);
	if (profiler == nullptr)
		return {};
	return profiler->Begin(cmd, name, kLocation, group, stage);
}

// the passes an environment variable names: <name>[;<name>...]
std::vector<std::string> NamedPasses(const char* variable)
{
	std::vector<std::string> names;
	if (const char* value = std::getenv(variable); value != nullptr)
		for (auto part : std::views::split(std::string_view(value), ';'))
			if (!part.empty())
				names.emplace_back(part.begin(), part.end());
	return names;
}

// SPEEDO_SKIP_PASSES=<name>[;<name>...]: passes left out as if disabled, to measure what each costs by the frame's time
// without it where the gpu's timestamps can't (KosmicKrisp times almost none of the passes); what is drawn is then
// undefined, and a pass whose output decides another's work (a classification, a cull) changes that work too
bool Skipped(std::string_view name)
{
	static const auto kSkipped = NamedPasses("SPEEDO_SKIP_PASSES");
	return std::ranges::contains(kSkipped, name);
}

bool Async(std::string_view name, bool asked)
{
	static const bool kSet = std::getenv("SPEEDO_ASYNC_COMPUTE") != nullptr;
	static const auto kAsync = NamedPasses("SPEEDO_ASYNC_COMPUTE");
	return kSet ? std::ranges::contains(kAsync, name) : asked;
}

bool ParallelRecording()
{
	static const bool kOn = []
	{
		const char* value = std::getenv("SPEEDO_PARALLEL_RECORDING");
		return value == nullptr || std::string_view(value) != "0";
	}();
	return kOn;
}

bool AsyncWanted()
{
	return std::getenv("SPEEDO_ASYNC_COMPUTE") == nullptr || AsyncNamed();
}

bool AsyncNamed()
{
	return std::getenv("SPEEDO_ASYNC_COMPUTE") != nullptr && !NamedPasses("SPEEDO_ASYNC_COMPUTE").empty();
}

} // namespace framegraph

bool FrameGraph::IsPersistentValid(ImageId image) const
{
	return myResources[image.index].persistentValid;
}

void FrameGraph::Execute(CommandBufferHandle cmd, GpuProfiler* profiler)
{
	ZoneScopedN("FrameGraph::Execute");

	ENSURE(myCompiled);

	for (auto& resource : myResources)
		resource.usedThisFrame = false;
	myHandOffs = false;

	InternalPlan(false, false);
	for (const auto& step : mySteps)
	{
		ENSURE(step.kind == Step::Kind::kRecord);
		InternalRecord(step, cmd, nullptr, profiler, 0);
	}
}

uint32_t FrameGraph::GetRecorderCount(const core::TaskExecutor* executor) const noexcept
{
	return myParallelRecording && executor != nullptr ? executor->GetThreadCount() + 1 : 1;
}

void FrameGraph::Execute(
	FrameQueues& queues, GpuProfiler* graphicsProfiler, GpuProfiler* computeProfiler, bool compute, core::TaskExecutor* executor)
{
	ZoneScopedN("FrameGraph::Execute");

	ENSURE(myCompiled);

	// the frame before's compute work is done before this frame's graphics work begins (the frame's last graphics
	// submission waits for it), and this frame's compute work begins after the graphics work submitted before it: what
	// the compute queue did is visible to both queues, and nothing it did is left for either to wait for
	for (auto& resource : myResources)
	{
		resource.usedThisFrame = false;
		resource.states[kComputeQueue] = {};
		resource.queueUses = {};
	}

	// hand-offs where the queues share no general layout (see Resource::generalHolder), between the queues' families
	myHandOffs = !myGeneralLayoutShared && queues.HasCompute();
	myQueueFamilies[kGraphicsQueue] = queues.GetGraphicsQueue().GetDesc().queueFamilyIndex;
	myQueueFamilies[kComputeQueue] = queues.HasCompute() ? queues.GetComputeQueue()->GetDesc().queueFamilyIndex : myQueueFamilies[kGraphicsQueue];

	InternalPlan(queues.HasCompute(), compute);

	// the runs, recorded before any of them is handed to the queues, where the passes record at once (see Run)
	bool runs = GetRecorderCount(executor) > 1;
	if (runs)
	{
		InternalPlanRuns();
		InternalRecordRuns(queues, graphicsProfiler, computeProfiler, *executor);
	}

	// the steps in their order: each queue's recorded into its open command buffer; or, of a run, the run's command buffer
	// (and the pool it is of) handed to the queue where the run's first step is
	for (uint32_t stepIt = 0; stepIt < mySteps.size(); stepIt++)
	{
		const auto& step = mySteps[stepIt];
		switch (step.kind)
		{
		case Step::Kind::kRecord:
			if (runs)
			{
				auto& run = myRuns[myStepRuns[stepIt]];
				if (!run.commands.IsValid())
					break; // (handed over at an earlier step of it)
				if (run.pool)
					queues.Keep(std::move(run.pool));
				if (step.queue == kComputeQueue)
					queues.AppendCompute(std::move(run.commands));
				else
					queues.AppendGraphics(std::move(run.commands));
			}
			else if (step.queue == kComputeQueue)
				InternalRecord(step, queues.Compute(), queues.GetComputePool(), computeProfiler, 0);
			else
				InternalRecord(step, queues.Graphics(), &queues.GetGraphicsPool(), graphicsProfiler, 0);
			break;
		case Step::Kind::kSplitGraphics:
			queues.SplitGraphics(false);
			break;
		case Step::Kind::kSplitGraphicsWaitCompute:
			queues.SplitGraphics(true);
			break;
		case Step::Kind::kBeginCompute:
			queues.BeginCompute();
			break;
		case Step::Kind::kSubmitCompute:
			queues.SubmitCompute();
			break;
		}
	}
}

void FrameGraph::InternalPlanRuns()
{
	ZoneScopedN("FrameGraph::InternalPlanRuns");

	myRuns.clear();
	myStepRuns.assign(mySteps.size(), UINT32_MAX);

	// each queue's run that the next of its steps may join, if any
	std::array<uint32_t, kQueueCount> open{UINT32_MAX, UINT32_MAX};
	for (uint32_t stepIt = 0; stepIt < mySteps.size(); stepIt++)
	{
		const auto& step = mySteps[stepIt];
		switch (step.kind)
		{
		case Step::Kind::kRecord:
			break;
		case Step::Kind::kSplitGraphics:
		case Step::Kind::kSplitGraphicsWaitCompute:
			open[kGraphicsQueue] = UINT32_MAX;
			continue;
		case Step::Kind::kSubmitCompute:
			open[kComputeQueue] = UINT32_MAX;
			continue;
		case Step::Kind::kBeginCompute:
			continue;
		}

		// (what a queue records between passes goes with the run before it, or begins one)
		const auto* pass = step.pass != UINT32_MAX ? &myPasses[step.pass] : nullptr;
		bool serial = pass != nullptr && InternalSerial(*pass);
		bool alone = pass != nullptr && !serial && !pass->attachments.empty();
		auto& runIt = open[step.queue];
		if (runIt != UINT32_MAX && pass != nullptr)
			if (const auto& run = myRuns[runIt]; run.serial != serial || run.alone || alone || (!serial && run.passCount == kRunPassCount))
				runIt = UINT32_MAX;
		if (runIt == UINT32_MAX)
		{
			runIt = static_cast<uint32_t>(myRuns.size());
			auto& run = myRuns.emplace_back();
			run.queue = step.queue;
			run.serial = serial;
			run.alone = alone;
		}
		myRuns[runIt].stepCount++;
		myRuns[runIt].passCount += pass != nullptr ? 1 : 0;
		myStepRuns[stepIt] = runIt;
	}

	// the runs' steps, each run's together
	uint32_t stepCount = 0;
	for (auto& run : myRuns)
	{
		run.firstStep = stepCount;
		stepCount += std::exchange(run.stepCount, 0);
	}
	myRunSteps.resize(stepCount);
	for (uint32_t stepIt = 0; stepIt < mySteps.size(); stepIt++)
		if (auto runIt = myStepRuns[stepIt]; runIt != UINT32_MAX)
			myRunSteps[myRuns[runIt].firstStep + myRuns[runIt].stepCount++] = stepIt;
}

void FrameGraph::InternalRecordRuns(
	FrameQueues& queues, GpuProfiler* graphicsProfiler, GpuProfiler* computeProfiler, core::TaskExecutor& executor)
{
	ZoneScopedN("FrameGraph::InternalRecordRuns");

	auto record = [&](const Run& run, CommandBufferHandle cmd, CommandPool& pool, uint32_t recorder)
	{
		auto* profiler = run.queue == kComputeQueue ? computeProfiler : graphicsProfiler;
		for (auto stepIt : std::span(myRunSteps).subspan(run.firstStep, run.stepCount))
			InternalRecord(mySteps[stepIt], cmd, &pool, profiler, recorder);
	};

	// the runs whose passes record apart, at once on the executor's threads and this one: each into a command buffer of
	// a pool leased for it (a pool is one thread's at a time), by a recorder that is its thread's while it records
	myParallelRuns.clear();
	for (uint32_t runIt = 0; runIt < myRuns.size(); runIt++)
		if (!myRuns[runIt].serial)
			myParallelRuns.push_back(runIt);
	myFreeRecorders.resize(GetRecorderCount(&executor));
	std::iota(myFreeRecorders.rbegin(), myFreeRecorders.rend(), 0U);
	executor.ForEach(
		myParallelRuns.size(),
		[&](size_t index)
		{
			auto& run = myRuns[myParallelRuns[index]];
			uint32_t recorder = 0;
			{
				std::scoped_lock lock(myRecorderMutex);
				ENSUREF(!myFreeRecorders.empty(), "more threads record the frame's passes than the executor has, and the caller");
				recorder = myFreeRecorders.back();
				myFreeRecorders.pop_back();
			}
			run.pool = (run.queue == kComputeQueue ? *queues.GetComputeQueue() : queues.GetGraphicsQueue()).AcquirePool();
			run.commands = run.pool->Begin();
			record(run, run.commands, *run.pool, recorder);
			run.commands.End();
			std::scoped_lock lock(myRecorderMutex);
			myFreeRecorders.push_back(recorder);
		});

	// the serial ones on this thread, in their order, into command buffers of the frame's own pools (none records now:
	// any recorder is free)
	for (auto& run : myRuns)
	{
		if (!run.serial)
			continue;
		auto& pool = run.queue == kComputeQueue ? *queues.GetComputePool() : queues.GetGraphicsPool();
		run.commands = pool.Begin();
		record(run, run.commands, pool, 0);
		run.commands.End();
	}
}

bool FrameGraph::InternalSerial(const Pass& pass) noexcept
{
	return pass.serial || (!pass.attachments.empty() && !pass.renderTarget);
}

void FrameGraph::InternalPlan(bool hasCompute, bool compute)
{
	ZoneScopedN("FrameGraph::InternalPlan");

	mySteps.clear();
	myPlannedTransitions.clear();
	myPlannedHandOffs.clear();

	auto enabled = [](const Pass& pass) { return pass.enabled && !framegraph::Skipped(pass.name); };
	// a pass asked for the compute queue runs there, where the frame has one, unless it uses a render target's attachment
	// (the swapchain's frame, the output's image) in the general layout where the queues share none (myHandOffs): an
	// attachment isn't an image rhi hands between them (CommandEncoder::ReleaseOwnership takes an Image), so it stays on
	// the graphics queue
	auto onCompute = [this, hasCompute, compute](const Pass& pass)
	{
		return pass.async && compute && hasCompute &&
			   !(myHandOffs &&
				 std::ranges::any_of(
					 pass.uses,
					 [this](const auto& entry)
					 {
						 const auto& resource = myResources[entry.first];
						 return resource.image && entry.second.layout == ImageLayout::kGeneral && InternalImage(resource) == nullptr;
					 }));
	};
	// a transient's first use this frame, and whether that discards its contents (not a persistent one's that holds what
	// an earlier frame left in it)
	auto first = [](const Resource& resource) { return !resource.imported && !resource.usedThisFrame; };
	auto discards = [&first](const Resource& resource)
	{ return first(resource) && !(resource.imageDesc.persistent && resource.persistentValid); };

	// each queue's submissions this frame, counted from 0: the open one's (the compute queue's while none is open: its
	// next), and the latest of the other queue's that the open one waits for
	std::array<int32_t, kQueueCount> submission{0, 0};
	std::array<int32_t, kQueueCount> waited{-1, -1};
	bool computeOpen = false; // a compute command buffer is (see FrameQueues::ComputeOpen)
	bool computeUsed = false;
	// a step between passes, if it records anything
	auto add = [this](const Step& step)
	{
		if (step.transitionCount > 0 || step.handOffCount > 0)
			mySteps.push_back(step);
	};
	// a compute submission ends with what the compute queue holds in its general layout released (see
	// Resource::generalHolder): the graphics queue never waits on it to leave that layout
	auto submitCompute = [&]
	{
		if (myHandOffs)
		{
			auto step = InternalBeginStep(kComputeQueue);
			for (uint32_t index = 0; index < myResources.size(); index++)
				if (const auto& resource = myResources[index]; resource.image && resource.generalHolder == kComputeQueue)
					InternalPlanRelease(step, index, kComputeQueue);
			add(step);
		}
		mySteps.push_back({.kind = Step::Kind::kSubmitCompute});
		computeOpen = false;
		submission[kComputeQueue]++;
	};
	auto splitGraphics = [&](bool waitCompute)
	{
		mySteps.push_back({.kind = waitCompute ? Step::Kind::kSplitGraphicsWaitCompute : Step::Kind::kSplitGraphics});
		submission[kGraphicsQueue]++;
		if (waitCompute)
			waited[kGraphicsQueue] = submission[kComputeQueue] - 1;
	};
	// a compute submission begins after the graphics work recorded so far (the graphics command buffer submitted), in
	// which the graphics queue first moves what the compute passes recorded next (from orderIt up to the next graphics
	// pass) use out of where the compute queue can't take it (see InternalGraphicsMove), into the layout of its first use
	// there: a write on the graphics queue, whose submission the compute one waits for
	auto beginCompute = [&](size_t orderIt)
	{
		auto step = InternalBeginStep(kGraphicsQueue);
		std::vector<uint32_t> seen;
		for (auto it = orderIt; it < myOrder.size(); it++)
		{
			const auto& pass = myPasses[myOrder[it]];
			if (!enabled(pass))
				continue;
			if (!onCompute(pass))
				break;
			for (const auto& [index, use] : pass.uses)
			{
				if (std::ranges::contains(seen, index))
					continue;
				seen.push_back(index);
				auto& resource = myResources[index];
				if (!InternalGraphicsMove(resource, use, discards(resource)))
					continue;
				if (InternalLayout(resource) != use.layout)
				{
					InternalPlanTransition(step, index, use.layout, kGraphicsQueue);
					resource.states[kGraphicsQueue] = {};
				}
				if (myHandOffs && resource.generalHolder == kGraphicsQueue)
					InternalPlanRelease(step, index, kGraphicsQueue);
				resource.queueUses[kGraphicsQueue].lastUse = submission[kGraphicsQueue];
				resource.queueUses[kGraphicsQueue].lastWrite = submission[kGraphicsQueue];
			}
		}
		add(step);
		splitGraphics(false);
		mySteps.push_back({.kind = Step::Kind::kBeginCompute});
		computeOpen = true;
		waited[kComputeQueue] = submission[kGraphicsQueue] - 1;
		computeUsed = true;
	};

	// what a pass does to each resource it uses, as the other queue sees it, before it records: whether it writes it (a
	// transient's first use this frame takes its memory from whatever last used it, an image's move to another layout
	// changes it where images have layouts, and so does its hand-off to the queue where the general layout is a queue's
	// own: all are writes), and whether it is the transient's first use (its memory's other transients too)
	struct QueueAccess
	{
		uint32_t resource;
		bool writes;
		bool first;
	};
	std::vector<QueueAccess> accesses;
	auto collect = [&](const Pass& pass, QueueIndex queue)
	{
		accesses.clear();
		for (const auto& [index, use] : pass.uses)
		{
			const auto& resource = myResources[index];
			bool isFirst = first(resource);
			bool moves = myImageLayouts && resource.image && use.layout != ImageLayout::kUndefined && InternalLayout(resource) != use.layout;
			bool handOff = myHandOffs && resource.image && use.layout == ImageLayout::kGeneral && resource.generalHolder != queue;
			accesses.push_back({.resource = index, .writes = use.Writes() || isFirst || moves || handOff, .first = isFirst});
		}
	};
	// the latest submission of the other queue's this frame that the pass, on queue, must wait for (-1: none)
	auto crossQueueWait = [&](QueueIndex queue)
	{
		auto other = queue == kGraphicsQueue ? kComputeQueue : kGraphicsQueue;
		int32_t wait = -1;
		for (const auto& access : accesses)
		{
			const auto& uses = myResources[access.resource].queueUses[other];
			wait = std::max(wait, access.writes ? uses.lastUse : uses.lastWrite);
			if (access.first)
				for (auto overlap : myResources[access.resource].overlaps)
					wait = std::max(wait, myResources[overlap].queueUses[other].lastUse);
		}
		return wait;
	};

	for (size_t orderIt = 0; orderIt < myOrder.size(); orderIt++)
	{
		auto& pass = myPasses[myOrder[orderIt]];
		if (!enabled(pass))
			continue;

		auto queue = onCompute(pass) ? kComputeQueue : kGraphicsQueue;
		collect(pass, queue);
		auto wait = crossQueueWait(queue);
		if (queue == kComputeQueue)
		{
			// what the graphics queue did since the compute submission began, or what it must move for this pass (see
			// beginCompute): the submission ends, and the next begins after
			bool move = std::ranges::any_of(
				pass.uses,
				[&](const auto& entry)
				{
					const auto& resource = myResources[entry.first];
					return InternalGraphicsMove(resource, entry.second, discards(resource));
				});
			if (computeOpen && (wait > waited[kComputeQueue] || move))
				submitCompute();
			if (!computeOpen)
			{
				beginCompute(orderIt);
				collect(pass, queue); // (what it uses as the graphics queue's moves left it)
			}
		}
		else if (wait > waited[kGraphicsQueue])
		{
			// what the compute queue did and the graphics queue doesn't yet wait for: its submission ends (if it is the open
			// one), and the graphics commands from here on wait for it
			if (computeOpen && wait == submission[kComputeQueue])
				submitCompute();
			splitGraphics(true);
		}

		auto step = InternalBeginStep(queue, myOrder[orderIt]);
		InternalPlanBarriers(step, pass, queue);
		mySteps.push_back(step);
		for (const auto& access : accesses)
		{
			auto& uses = myResources[access.resource].queueUses[queue];
			uses.lastUse = submission[queue];
			if (access.writes)
				uses.lastWrite = submission[queue];
		}
	}

	// and the frame's graphics work after the graph waits for its compute work (unless it does already)
	if (computeOpen)
		submitCompute();
	if (computeUsed && waited[kGraphicsQueue] < submission[kComputeQueue] - 1)
		splitGraphics(true);
}

void FrameGraph::InternalRecord(const Step& step, CommandBufferHandle cmd, CommandPool* pool, GpuProfiler* profiler, uint32_t recorder)
{
	if (step.pass == UINT32_MAX)
	{
		InternalRecordBarriers(step, cmd);
		return;
	}
	auto& pass = myPasses[step.pass];

	ZoneScoped;
	ZoneName(pass.name.c_str(), pass.name.size());

	// the pass's scope: inside its render target if it has one with inline contents (at the top and bottom of the pipe:
	// KosmicKrisp samples the render encoder's stages there, the pass's own work), else around it (one begun for
	// secondary command buffers can hold no timestamps; KosmicKrisp writes those from a compute encoder, whose samples
	// read 0, or one from long before, when the encoder also holds dispatches: ComputeMain's, the UI pass's begin)
	bool inside = !pass.attachments.empty() && pass.contents == SubpassContents::kInline;
	auto start = myTimesRecording ? std::chrono::steady_clock::now() : std::chrono::steady_clock::time_point{};
	auto scope = framegraph::BeginPassScope(inside ? nullptr : profiler, cmd, pass.name, myTimingGroup, PipelineStage::kBottomOfPipe);
	// for crash reports, what the gpu had begun and not ended: around the pass, outside its render pass (one begun for
	// secondary command buffers can hold nothing else)
	CrashBreadcrumb breadcrumb(cmd, pass.name);
	InternalRecordPass(step, cmd, pool, pass, inside ? profiler : nullptr, recorder);
	breadcrumb.End();
	scope.End();
	if (myTimesRecording)
	{
		pass.recordTime += std::chrono::steady_clock::now() - start;
		pass.recordCount++;
	}
}

std::vector<std::pair<std::string, double>> FrameGraph::GetRecordTimes() const
{
	std::vector<std::pair<std::string, double>> times;
	for (const auto& pass : myPasses)
		if (pass.recordCount > 0)
			times.emplace_back(
				pass.name, std::chrono::duration<double, std::milli>(pass.recordTime).count() / static_cast<double>(pass.recordCount));
	std::ranges::sort(times, std::greater{}, [](const auto& time) { return time.second; });
	return times;
}

void FrameGraph::InternalRecordPass(
	const Step& step, CommandBufferHandle cmd, CommandPool* pool, Pass& pass, GpuProfiler* profiler, uint32_t recorder)
{
	InternalRecordBarriers(step, cmd);

	PassContext context{.graph = *this, .cmd = cmd, .pool = pool, .pass = pass.name, .recorder = recorder};
	if (pass.attachments.empty())
	{
		pass.execute(context);
		return;
	}

	// the render target: the pass's own, or the one the imported attachments are bound to
	IRenderTarget* target = pass.renderTarget.get();
	std::vector<uint32_t> indices(pass.attachments.size());
	if (target == nullptr)
		for (size_t attachmentIt = 0; attachmentIt < pass.attachments.size(); attachmentIt++)
		{
			const auto& resource = myResources[pass.attachments[attachmentIt].resource];
			const auto* bound = std::get_if<std::pair<IRenderTarget*, uint32_t>>(&resource.boundImage);
			ENSUREF(bound && (target == nullptr || target == bound->first), "{}: attachments of one render target", pass.name);
			target = bound->first;
			indices[attachmentIt] = bound->second;
		}
	else
		std::iota(indices.begin(), indices.end(), 0U);

	for (size_t attachmentIt = 0; attachmentIt < pass.attachments.size(); attachmentIt++)
	{
		const auto& attachment = pass.attachments[attachmentIt];
		const auto& resource = myResources[attachment.resource];
		bool depth = Any(resource.imageDesc.aspect & ImageAspect::kDepth);
		auto index = indices[attachmentIt];
		target->SetLoadOp(attachment.load, index, depth ? attachment.load : LoadOp{});
		target->SetStoreOp(attachment.store, index, depth ? attachment.store : StoreOp{});
		target->SetClearValue(attachment.clear, index);
	}

	// (the attachments are in their layouts by the step's transitions, which the render target begins with)
	context.target = target;
	context.beginInfo = &target->Begin(cmd, pass.contents);
	auto scope = framegraph::BeginPassScope(profiler, cmd, pass.name, myTimingGroup, PipelineStage::kTopOfPipe);
	pass.execute(context);
	scope.End(PipelineStage::kBottomOfPipe);
	target->End(cmd);
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
