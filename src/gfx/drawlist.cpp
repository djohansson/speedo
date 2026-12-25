#include "drawlist.h"

#include <gfx/model.h>

#include <core/assert.h>
#include <core/profiling.h>
#include <core/taskexecutor.h>

#include <algorithm>
#include <bit>
#include <cstring>
#include <format>
#include <optional>
#include <span>
#include <tuple>
#include <utility>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace rhi;

uint32_t ModelMaterialSlot(int32_t material)
{
	return material >= 0 ? static_cast<uint32_t>(material) + 1 : 0;
}

DrawList BuildDrawList(
	const Model& model,
	MainPassPhase phase,
	bool twoPhases,
	core::std_extra::function_ref<bool(size_t material)> transmissive,
	std::optional<core::std_extra::function_ref<uint16_t(size_t material)>> specialization)
{
	ZoneScopedN("gfx::BuildDrawList");

	const auto& desc = model.GetDesc();
	const auto& materials = desc.materials;
	const auto& skins = desc.animation.skins;

	DrawList list{.indexBuffer = &model.GetIndexBuffer()};
	auto add = [&](const ModelSubmesh& submesh, const std::array<BlendMode, kMaxColorAttachments>& blend, MainFragmentShader fragmentShader)
	{
		// double sided materials' back faces are drawn too (the cull mode is dynamic state)
		bool doubleSided = submesh.material >= 0 && materials[submesh.material].doubleSided;
		DrawItem item{
			.firstIndex = submesh.firstIndex,
			.indexCount = submesh.indexCount,
			.variant =
				{.topology = submesh.topology,
				 .blend = blend,
				 .fragmentShader = std::to_underlying(fragmentShader),
				 .specialization = specialization
									   ? Specialization(
											 fragmentShader,
											 submesh.material >= 0 ? (*specialization)(static_cast<size_t>(submesh.material)) : uint16_t{SHADER_TYPES_LAYERS_EXTENDED})
									   : uint16_t{0}},
			.cullMode = doubleSided ? CullMode::kNone : CullMode::kBack,
			.materialSlot = ModelMaterialSlot(submesh.material),
			.jointBase = submesh.skin >= 0 ? skins[submesh.skin].jointBase : SHADER_TYPES_NOT_SKINNED,
			.morphTargetCount = submesh.morphTargetCount,
			.morphDeltaBase = submesh.morphDeltaBase,
			.morphFirstVertex = submesh.morphFirstVertex,
			.morphWeightBase = submesh.morphWeightBase,
			.bounds = submesh.bounds,
			.cullable = true,
			.moves = submesh.moves};

		auto unmirrored = submesh.instanceCount - submesh.mirroredInstanceCount;
		if (unmirrored > 0)
		{
			item.firstInstance = submesh.firstInstance;
			item.instanceCount = unmirrored;
			item.frontFace = FrontFace::kCounterClockwise;
			list.items.push_back(item);
		}
		if (submesh.mirroredInstanceCount > 0)
		{
			item.firstInstance = submesh.firstInstance + unmirrored;
			item.instanceCount = submesh.mirroredInstanceCount;
			item.frontFace = FrontFace::kClockwise;
			list.items.push_back(item);
		}
	};

	auto blended = [&materials](const ModelSubmesh& submesh) { return submesh.material >= 0 && materials[submesh.material].blend; };
	auto phaseOf = [&](const ModelSubmesh& submesh)
	{
		return twoPhases && submesh.material >= 0 && transmissive(static_cast<size_t>(submesh.material)) ? MainPassPhase::kTransmissive
																										  : MainPassPhase::kOpaque;
	};
	// each group by pipeline variant, for fewer pipeline switches: the opaque submeshes depth test, and the blended ones
	// are order independent (see FragmentTransparent), so their order doesn't matter
	auto byVariant = [&list](size_t first)
	{
		std::ranges::stable_sort(
			std::span(list.items).subspan(first),
			[](const DrawItem& a, const DrawItem& b)
			{
				return std::tie(a.variant.specialization, a.variant.topology, a.variant.fragmentShader) <
					   std::tie(b.variant.specialization, b.variant.topology, b.variant.fragmentShader);
			});
	};
	for (const auto& submesh : desc.submeshes)
		if (!blended(submesh) && phaseOf(submesh) == phase)
			add(submesh, phase == MainPassPhase::kTransmissive ? kTransmissiveBlend : kOpaqueBlend, MainFragmentShader::kMain);
	byVariant(0);
	auto opaqueCount = list.items.size();
	if (!twoPhases || phase == MainPassPhase::kTransmissive)
		for (const auto& submesh : desc.submeshes)
			if (blended(submesh))
				add(submesh, kTransparentBlend, MainFragmentShader::kTransparent);
	byVariant(opaqueCount);

	return list;
}

DrawList BuildShadowDrawList(const Model& model, core::std_extra::function_ref<bool(size_t material)> transmissive)
{
	ZoneScopedN("gfx::BuildShadowDrawList");

	auto list = BuildDrawList(model, MainPassPhase::kOpaque, false, transmissive);
	const auto& materials = model.GetDesc().materials;
	// nor the ground plane (see ModelGround): it takes the model's shadows, and nothing is under it to cast its own on
	auto ground = model.GetGroundMaterial();
	auto horizon = model.GetHorizonMaterial();
	std::erase_if(
		list.items,
		[&](const DrawItem& item)
		{
			auto material = static_cast<int32_t>(item.materialSlot) - 1;
			return item.variant.topology != PrimitiveTopology::kTriangleList ||
				   item.variant.fragmentShader != std::to_underlying(MainFragmentShader::kMain) ||
				   (material >= 0 && std::cmp_less(material, materials.size()) && transmissive(static_cast<size_t>(material))) ||
				   (material >= 0 && ground && std::cmp_equal(material, *ground)) ||
				   (material >= 0 && horizon && std::cmp_equal(material, *horizon));
		});
	// both faces of every caster: a single sided triangle blocks the light from behind too, as the traced shadows' rays
	// and the indirect lighting's voxels have it. culled as the main pass draws them, CornellBox's ceiling, its back to
	// the sun, cast nothing, the box's inside was lit where the rays (which the atlas sends its unsure pixels to) found it
	// in shadow, and its corners drew dark lines (the user's pose 0.0465,-0.0665,1.2875,-1.722,0.393)
	for (auto& item : list.items)
	{
		item.variant.fragmentShader = std::to_underlying(MainFragmentShader::kShadow);
		item.cullMode = CullMode::kNone;
	}
	return list;
}

DrawList BuildShadowTransmittanceDrawList(const Model& model, const DrawList& transmissivePhase)
{
	ZoneScopedN("gfx::BuildShadowTransmittanceDrawList");

	const auto& materials = model.GetDesc().materials;
	DrawList list{.indexBuffer = transmissivePhase.indexBuffer};
	for (const auto& source : transmissivePhase.items)
	{
		if (source.variant.topology != PrimitiveTopology::kTriangleList || source.variant.fragmentShader != std::to_underlying(MainFragmentShader::kMain))
			continue;
		auto material = static_cast<int32_t>(source.materialSlot) - 1;
		bool volume = material >= 0 && std::cmp_less(material, materials.size()) &&
					  (materials[material].thickness > 0.0F || !materials[material].thicknessTexture.path.empty());
		auto& item = list.items.emplace_back(source);
		item.variant = {
			.topology = source.variant.topology,
			.blend = kShadowTransmittanceBlend,
			.fragmentShader = std::to_underlying(MainFragmentShader::kShadowTransmittance)};
		item.cullMode = volume ? CullMode::kBack : CullMode::kNone;
	}
	return list;
}

DrawList BuildScatterDrawList(
	const Model& model, core::std_extra::function_ref<bool(size_t material)> scatters, std::optional<core::std_extra::function_ref<uint16_t(size_t material)>> specialization)
{
	ZoneScopedN("gfx::BuildScatterDrawList");

	auto list = BuildDrawList(model, MainPassPhase::kOpaque, false, [](size_t) { return false; }, specialization);
	const auto& materials = model.GetDesc().materials;
	std::erase_if(
		list.items,
		[&](const DrawItem& item)
		{
			auto material = static_cast<int32_t>(item.materialSlot) - 1;
			return item.variant.topology != PrimitiveTopology::kTriangleList ||
				   item.variant.fragmentShader != std::to_underlying(MainFragmentShader::kMain) || material < 0 ||
				   std::cmp_greater_equal(material, materials.size()) || !scatters(static_cast<size_t>(material));
		});
	for (auto& item : list.items)
	{
		item.variant.fragmentShader = std::to_underlying(MainFragmentShader::kScatter);
		item.variant.specialization =
			specialization ? Specialization(MainFragmentShader::kScatter, (*specialization)(static_cast<size_t>(item.materialSlot) - 1)) : uint16_t{0};
		item.variant.blend = kScatterBlend;
	}
	return list;
}

DrawList BuildScatterBackDrawList(const DrawList& scatter)
{
	DrawList list{.indexBuffer = scatter.indexBuffer};
	for (auto item : scatter.items)
	{
		if (item.cullMode != CullMode::kBack)
			continue;
		item.cullMode = CullMode::kFront;
		item.variant.fragmentShader = std::to_underlying(MainFragmentShader::kShadow);
		list.items.push_back(item);
	}
	return list;
}

void WriteDrawRecords(std::span<DrawList* const> lists, std::span<DrawRecord> records)
{
	size_t next = 0;
	for (auto* list : lists)
	{
		if (list == nullptr)
			continue;
		for (auto& item : list->items)
		{
			ENSUREF(next < records.size(), "more than {} draws in a frame (SHADER_TYPES_DRAW_RECORD_COUNT)", records.size());
			ENSUREF(next < SHADER_TYPES_VISIBILITY_EXTENDED, "more than {} draws in a frame (the visibility buffer's record bits)", SHADER_TYPES_VISIBILITY_EXTENDED);
			// its primitive and instance in the visibility buffer's one word (see DrawRecord::primitiveBits): the instance at
			// least a bit, so that neither is shifted by 32
			uint32_t primitiveBits = 32 - std::max<uint32_t>(std::bit_width(std::max(item.instanceCount, 1U) - 1U), 1);
			uint64_t primitiveCount = item.variant.topology == PrimitiveTopology::kTriangleList ? item.indexCount / 3 : item.indexCount;
			ENSUREF(
				primitiveCount <= (uint64_t{1} << primitiveBits),
				"a draw of {} primitives and {} instances doesn't fit the visibility buffer's 32 bits of both",
				primitiveCount,
				item.instanceCount);
			item.record = static_cast<uint32_t>(next);
			records[next++] = DrawRecord{
					.materialId = item.materialSlot,
					.modelInstanceId = item.firstInstance,
					.jointBase = item.jointBase,
					.morphTargetCount = item.morphTargetCount,
					.morphDeltaBase = item.morphDeltaBase,
					.morphFirstVertex = item.morphFirstVertex,
				.morphWeightBase = item.morphWeightBase,
				.flags = (item.moves ? SHADER_TYPES_DRAW_FLAG_MOVES : 0U) | (item.variant.topology == PrimitiveTopology::kTriangleList ? SHADER_TYPES_DRAW_FLAG_TRIANGLES : 0U),
				.firstIndex = item.firstIndex,
				.primitiveBits = primitiveBits};
		}
	}
}

DrawStream::~DrawStream()
{
	End();
}

DrawStream::Block DrawStream::Take()
{
	static_assert(kChunkCommandCount % kBlockCommandCount == 0); // a chunk is whole blocks

	ENSURE(myDevice != nullptr);
	std::scoped_lock lock(*myMutex);
	if (myChunk < myChunks.size() && myUsedCount == kChunkCommandCount)
	{
		myChunk++;
		myUsedCount = 0;
	}
	if (myChunk == myChunks.size())
		myChunks.push_back({.buffer = std::make_unique<Buffer>(BufferCreateDesc{
								myDevice->CreateDeviceObjectCreateDesc(std::format("Draw Commands {}", myChunks.size())),
								kChunkCommandCount * sizeof(DrawIndexedIndirectCommand),
								BufferUsage::kIndirect,
								MemoryProperty::kHostVisible})});
	auto& chunk = myChunks[myChunk];
	if (chunk.memory.empty())
	{
		auto memory = chunk.buffer->Map();
		chunk.memory = std::span(reinterpret_cast<DrawIndexedIndirectCommand*>(memory.data()), kChunkCommandCount);
	}
	auto first = std::exchange(myUsedCount, myUsedCount + kBlockCommandCount);
	return {.buffer = chunk.buffer.get(), .first = first, .memory = chunk.memory.subspan(first, kBlockCommandCount)};
}

void DrawStream::End()
{
	for (size_t chunkIt = 0; chunkIt < myChunks.size(); chunkIt++)
	{
		auto& chunk = myChunks[chunkIt];
		if (chunk.memory.empty())
			continue;
		auto used = chunkIt < myChunk ? kChunkCommandCount : myUsedCount;
		if (used > 0)
			chunk.buffer->Flush(0, used * sizeof(DrawIndexedIndirectCommand));
		chunk.buffer->Unmap();
		chunk.memory = {};
	}
	myChunk = 0;
	myUsedCount = 0;
}

void PlanDrawRuns(DrawList& list, uint32_t maxDrawCount)
{
	ENSURE(maxDrawCount > 0);
	list.runs.clear();
	for (uint32_t itemIt = 0; itemIt < list.items.size(); itemIt++)
	{
		const auto& item = list.items[itemIt];
		if (!list.runs.empty())
		{
			auto& run = list.runs.back();
			const auto& first = list.items[run.first];
			if (run.count < maxDrawCount && item.variant == first.variant && item.cullMode == first.cullMode &&
				item.frontFace == first.frontFace && item.cullable == first.cullable && item.moves == first.moves)
			{
				run.count++;
				continue;
			}
		}
		list.runs.push_back({.first = itemIt, .count = 1});
	}
}

namespace drawlist
{

// the pipeline and dynamic state a list's draws are recorded with, set only where it changes from the draw before
class DrawState final
{
public:
	DrawState(CommandBufferHandle cmd, PipelineBinding& binding, PushConstants pushConstants, core::TaskExecutor* executor)
		: myCmd(cmd)
		, myBinding(binding)
		, myPushConstants(pushConstants)
		, myExecutor(executor)
	{}
	DrawState(const DrawState&) = delete;
	DrawState& operator=(const DrawState&) = delete;

	// whether drawing item needs other state than the draw before. a specialized variant (see
	// GraphicsPipelineVariant::specialization) is only drawn with once its pipeline exists: until then the generic one
	// draws, and the task creating it runs on the executor, the first time it is asked for
	[[nodiscard]] bool Changes(const DrawItem& item)
	{
		myVariant = item.variant;
		if (myVariant.specialization != 0 && myExecutor != nullptr)
		{
			// its creation takes tens of milliseconds
			auto request = myBinding.RequestGraphicsPipeline(myVariant);
			if (request.handle == nullptr)
			{
				if (request.create)
					myExecutor->Submit({&request.create, 1});
				// (another that exists meanwhile, the generic one first: see RequestDrawListPipelines, which a pass that
				// records has asked: there is one. else the generic one, made here)
				auto standIn = myBinding.FindGraphicsPipelineStandIn(myVariant);
				myVariant.specialization = standIn ? standIn->specialization : uint16_t{0};
			}
		}
		return myBound != myVariant || myCullMode != item.cullMode || myFrontFace != item.frontFace || myMoves != item.moves;
	}

	// sets the state Changes found item needs
	void Set(const DrawItem& item)
	{
		CommandEncoder encoder(myCmd);
		if (myBound != myVariant)
		{
			myBound = myVariant;
			myBinding.BindPipelineAuto(myCmd, myVariant);
			// push constants outlive a pipeline bind with the same layout, as here, but variants switch rarely enough (the
			// draws are sorted by them) not to rely on it
			myPushed = false;
		}
		if (myCullMode != item.cullMode)
		{
			myCullMode = item.cullMode;
			encoder.SetCullMode(item.cullMode);
		}
		if (myFrontFace != item.frontFace)
		{
			myFrontFace = item.frontFace;
			encoder.SetFrontFace(item.frontFace);
		}
		// what moves marks its pixels in the stencil, which the depth reprojection leaves out (its depth is last frame's
		// place)
		if (myMoves != item.moves)
		{
			myMoves = item.moves;
			encoder.SetStencilReference(*myMoves ? 1U : 0U);
		}
	}

	// before a draw: the push constants, if the pipeline bound since they were pushed
	void Push()
	{
		if (std::exchange(myPushed, true))
			return;
		myBinding.PushConstants(myCmd, std::as_bytes(std::span(&myPushConstants, 1)));
	}

private:
	CommandBufferHandle myCmd;
	PipelineBinding& myBinding;
	PushConstants myPushConstants;
	core::TaskExecutor* myExecutor = nullptr;
	// what the caller bound isn't assumed (the pre-pass binds another default than the main pass): the first draw binds
	// its own, and the last one's stays bound
	std::optional<GraphicsPipelineVariant> myBound;
	GraphicsPipelineVariant myVariant{.blend = kOpaqueBlend}; // the one Changes found
	// the state the draw before set (none yet: a secondary command buffer starts without dynamic state)
	std::optional<CullMode> myCullMode;
	std::optional<FrontFace> myFrontFace;
	std::optional<bool> myMoves;
	bool myPushed = false;
};

} // namespace drawlist

void RecordDrawList(
	CommandBufferHandle cmd,
	PipelineBinding& binding,
	const DrawList& list,
	PushConstants pushConstants,
	uint16_t viewIndex,
	DrawStream& stream,
	const Frustum* frustum,
	core::TaskExecutor* executor,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include)
{
	ZoneScopedN("gfx::RecordDrawList");

	CommandEncoder encoder(cmd);
	pushConstants.viewId = viewIndex;
	drawlist::DrawState state(cmd, binding, pushConstants, executor);
	// indirect: the commands taken from the stream, a block at a time, and the run of draws since the state last changed,
	// one indirect draw of their consecutive commands (a run ends too where the next block isn't the one after: another
	// recording took it)
	DrawStream::Block block;
	uint32_t blockUsedCount = 0;
	const Buffer* runBuffer = nullptr;
	uint32_t runFirst = 0;
	uint32_t runCount = 0;
	auto flush = [&]
	{
		if (runCount == 0)
			return;
		state.Push();
		encoder.DrawIndexedIndirect(*runBuffer, runFirst * sizeof(DrawIndexedIndirectCommand), runCount, sizeof(DrawIndexedIndirectCommand));
		runCount = 0;
	};
	for (const auto& item : list.items)
	{
		if (frustum != nullptr && item.cullable && frustum->Excludes(item.bounds))
			continue;
		if (include && !(*include)(item))
			continue;

		if (state.Changes(item))
		{
			flush();
			state.Set(item);
		}

		// the first instance names the draw's record (SV_StartInstanceLocation), which the shader adds the instance to
		if (stream.indirect)
		{
			if (blockUsedCount == block.memory.size())
			{
				block = stream.Take();
				blockUsedCount = 0;
			}
			auto index = block.first + blockUsedCount;
			if (runCount > 0 && (block.buffer != runBuffer || runFirst + runCount != index || runCount == stream.GetMaxDrawCount()))
				flush();
			if (runCount == 0)
			{
				runBuffer = block.buffer;
				runFirst = index;
			}
			runCount++;
			block.memory[blockUsedCount++] = DrawIndexedIndirectCommand{
				.indexCount = item.indexCount, .instanceCount = item.instanceCount, .firstIndex = item.firstIndex, .firstInstance = item.record};
		}
		else
		{
			state.Push();
			encoder.DrawIndexed(item.indexCount, item.instanceCount, item.firstIndex, 0, item.record);
		}
	}
	flush();
}

std::optional<GraphicsPipelineVariant> FirstDrawVariant(
	PipelineBinding& binding,
	const DrawList& list,
	core::TaskExecutor* executor,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include)
{
	const DrawItem* first = nullptr;
	auto takes = [&](const DrawItem& item) { return !include || (*include)(item); };
	if (list.runs.empty())
	{
		if (auto it = std::ranges::find_if(list.items, takes); it != list.items.end())
			first = &*it;
	}
	else
	{
		for (const auto& run : list.runs)
			if (takes(list.items[run.first]))
			{
				first = &list.items[run.first];
				break;
			}
	}
	if (first == nullptr)
		return std::nullopt;
	// (as DrawState::Changes binds it)
	auto variant = first->variant;
	if (variant.specialization != 0 && executor != nullptr)
		if (auto request = binding.RequestGraphicsPipeline(variant); request.handle == nullptr)
		{
			if (request.create)
				executor->Submit({&request.create, 1});
			auto standIn = binding.FindGraphicsPipelineStandIn(variant);
			variant.specialization = standIn ? standIn->specialization : uint16_t{0};
		}
	return variant;
}

uint32_t RequestDrawListPipelines(
	PipelineBinding& binding,
	const DrawList& list,
	std::span<const GraphicsPipelineVariant> variants,
	core::TaskExecutor* executor,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include,
	std::vector<GraphicsPipelineVariant>* requested,
	uint32_t* standInCount)
{
	ZoneScopedN("gfx::RequestDrawListPipelines");

	if (standInCount != nullptr)
		*standInCount = 0;

	if (executor == nullptr)
		return 0;

	// a few: the items are sorted by variant
	std::vector<GraphicsPipelineVariant> needed(variants.begin(), variants.end());
	auto add = [&](const DrawItem& item)
	{
		if (include && !(*include)(item))
			return;
		if (std::ranges::find(needed, item.variant) == needed.end())
			needed.push_back(item.variant);
	};
	if (list.runs.empty())
		std::ranges::for_each(list.items, add);
	else
		for (const auto& run : list.runs)
			add(list.items[run.first]);

	uint32_t missingCount = 0;
	std::vector<core::TaskHandle> creates;
	for (const auto& variant : needed)
	{
		auto request = binding.RequestGraphicsPipeline(variant);
		if (request.handle != nullptr)
			continue;
		if (request.create)
			creates.push_back(request.create);
		// (missing only where nothing can draw in its place meanwhile: see PipelineBinding::FindGraphicsPipelineStandIn)
		if (!binding.FindGraphicsPipelineStandIn(variant))
			missingCount++;
		else if (standInCount != nullptr)
			++*standInCount;
	}
	if (!creates.empty())
		executor->Submit(creates);
	if (requested != nullptr)
		*requested = std::move(needed);
	return missingCount;
}

void RecordCulledDrawList(
	CommandBufferHandle cmd,
	PipelineBinding& binding,
	const DrawList& list,
	PushConstants pushConstants,
	uint16_t viewIndex,
	const CulledDraws& culled,
	core::TaskExecutor* executor,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include)
{
	ZoneScopedN("gfx::RecordCulledDrawList");

	ENSURE(culled.commands != nullptr && culled.counts != nullptr);

	CommandEncoder encoder(cmd);
	pushConstants.viewId = viewIndex;
	drawlist::DrawState state(cmd, binding, pushConstants, executor);
	for (uint32_t runIt = 0; runIt < list.runs.size(); runIt++)
	{
		const auto& run = list.runs[runIt];
		const auto& item = list.items[run.first];
		if (include && !(*include)(item))
			continue;
		if (state.Changes(item))
			state.Set(item);
		state.Push();
		if (!culled.counted)
		{
			encoder.DrawIndexedIndirect(
				*culled.commands,
				static_cast<uint64_t>(culled.commandBase + run.first) * sizeof(DrawIndexedIndirectCommand),
				run.count,
				sizeof(DrawIndexedIndirectCommand));
			continue;
		}
		encoder.DrawIndexedIndirectCount(
			*culled.commands,
			static_cast<uint64_t>(culled.commandBase + run.first) * sizeof(DrawIndexedIndirectCommand),
			*culled.counts,
			static_cast<uint64_t>(culled.countBase + runIt) * sizeof(uint32_t),
			run.count,
			sizeof(DrawIndexedIndirectCommand));
	}
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
