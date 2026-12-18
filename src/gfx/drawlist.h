#pragma once

#include <core/bounds.h>
#include <gfx/frustum.h>
#include <gfx/gpu.h>
#include <gfx/shaders/types/draws.h>
#include <gfx/shaders/types/frame.h>

#include <core/std_extra.h>

#include <array>
#include <cstdint>
#include <memory>
#include <mutex>
#include <optional>
#include <span>
#include <vector>

namespace core
{
class TaskExecutor;
} // namespace core

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

class Model;

// the main render target's color attachments (see FragmentOutput in the shaders), then its depth
constexpr uint32_t kColorAttachment = 0;
constexpr uint32_t kDepthAttachment = 1;
// opaque draws write the color; blended ones nothing (with FragmentTransparent, the layout's second fragment entry point,
// they go in the per pixel lists of the order independent transparency, see OitNode), so they needn't be sorted
constexpr std::array kOpaqueBlend{rhi::BlendMode::kOpaque, rhi::BlendMode::kNone, rhi::BlendMode::kNone, rhi::BlendMode::kNone};
constexpr std::array kTransparentBlend{rhi::BlendMode::kNone, rhi::BlendMode::kNone, rhi::BlendMode::kNone, rhi::BlendMode::kNone};
// the main pass's transmissive phase's draws write its second color attachment too: the rough glass's light (see
// SHADER_TYPES_GLASS_LIGHT_TEXTURE)
constexpr std::array kTransmissiveBlend{rhi::BlendMode::kOpaque, rhi::BlendMode::kOpaque, rhi::BlendMode::kNone, rhi::BlendMode::kNone};
constexpr uint8_t kTransparentFragmentShader = 1;
// the shadow pass's fragments: depth only, cut out by alpha masks (FragmentShadow, the layout's third fragment entry
// point). with no color attachments, a kOpaque first blend mode is what makes the pipeline write depth
constexpr uint8_t kShadowFragmentShader = 2;
// the scatter pass's fragments: the light entering scattering materials (FragmentScatter, the fourth), and their
// multiscatter color, in its two color attachments
constexpr uint8_t kScatterFragmentShader = 3;
constexpr std::array kScatterBlend{rhi::BlendMode::kOpaque, rhi::BlendMode::kOpaque, rhi::BlendMode::kNone, rhi::BlendMode::kNone};
// the pre-pass's fragments (FragmentPrepass, the fifth): depth, cut out by alpha masks as the main pass's are, the
// geometry normal, the motion since the last frame and the visibility buffer in its three color attachments (see Renderer:
// the main pass then shades only what it wrote, kEqual, or the visibility buffer's shading does)
constexpr uint8_t kPrepassFragmentShader = 4;
constexpr std::array kPrepassBlend{rhi::BlendMode::kOpaque, rhi::BlendMode::kOpaque, rhi::BlendMode::kOpaque, rhi::BlendMode::kNone};
// the shadow transmittance's fragments (FragmentShadowTransmittance, the sixth): what a transmissive surface lets through
// of a light, multiplied over the layers a texel of the light's view sees, and the nearest one's depth (see
// SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE)
constexpr uint8_t kShadowTransmittanceFragmentShader = 5;
constexpr std::array kShadowTransmittanceBlend{rhi::BlendMode::kMultiplyMax, rhi::BlendMode::kNone, rhi::BlendMode::kNone, rhi::BlendMode::kNone};
// the ocean's spray's fragments (FragmentSpray, the seventh): its drops' light and coverage added, and what they let through
// multiplied (weighted blended transparency, see SHADER_TYPES_OCEAN_SPRAY_TEXTURE)
constexpr uint8_t kSprayFragmentShader = 6;
constexpr std::array kSprayBlend{rhi::BlendMode::kAdd, rhi::BlendMode::kMultiplyInverse, rhi::BlendMode::kNone, rhi::BlendMode::kNone};
// the Ocean Light volume's beams: their vertices (VertexOceanLight, the second vertex entry point, all they need and no
// more: two sides' millions of vertices a frame), and their fragments (FragmentOceanLight, the eighth), their light added
// into its slices' image
constexpr uint8_t kOceanLightVertexShader = 1;
constexpr uint8_t kOceanLightFragmentShader = 7;
constexpr std::array kOceanLightBlend{rhi::BlendMode::kAdd, rhi::BlendMode::kNone, rhi::BlendMode::kNone, rhi::BlendMode::kNone};
static_assert(kOpaqueBlend.size() == rhi::kMaxColorAttachments);

// the gMaterialData slot drawn for a submesh's material (-1: none)
[[nodiscard]] uint32_t ModelMaterialSlot(int32_t material);

// the main pass draws in two phases when the model has transmissive materials: the opaque ones that aren't, then (after
// the color is copied to the transmission texture) the transmissive and blended ones. else the first draws everything.
enum class MainPassPhase : uint8_t
{
	kOpaque,
	kTransmissive,
};

// one draw: a range of indices, of instances (gModelInstances from firstInstance, by SV_InstanceID), with the pipeline
// variant, dynamic state and per draw push constants it needs
struct DrawItem
{
	uint32_t firstIndex = 0;
	uint32_t indexCount = 0;
	uint32_t firstInstance = 0;
	uint32_t instanceCount = 0;
	rhi::GraphicsPipelineVariant variant{.blend = kOpaqueBlend};
	rhi::CullMode cullMode = rhi::CullMode::kBack;
	rhi::FrontFace frontFace = rhi::FrontFace::kCounterClockwise;
	uint32_t materialSlot = 0;
	uint32_t jointBase = SHADER_TYPES_NOT_SKINNED;
	uint32_t morphTargetCount = 0;
	uint32_t morphDeltaBase = 0;
	uint32_t morphFirstVertex = 0;
	uint32_t morphWeightBase = 0;
	// where it is drawn (its chunk's bounds, see mesh::Chunk; what moves, everywhere its animations take it, see
	// AnimatedBounds in model.cpp), and whether a view may skip it by them
	Bounds3f bounds;
	bool cullable = false;
	// whether it moves (skinned, morphed, or following animated nodes): it marks its pixels in the stencil (see DrawState),
	// and the indirect lighting voxelizes it each frame
	bool moves = false;
	// its DrawRecord in the frame's gDrawRecords (see WriteDrawRecords)
	uint32_t record = 0;
};

// a run of a draw list's items with the same pipeline variant and dynamic state (see PlanDrawRuns)
struct DrawRun
{
	uint32_t first = 0;
	uint32_t count = 0;
};

// what a view draws of the scene, in order, from one index buffer
struct DrawList
{
	const Buffer* indexBuffer = nullptr;
	std::vector<DrawItem> items;
	std::vector<DrawRun> runs; // see PlanDrawRuns

	[[nodiscard]] bool Empty() const noexcept { return items.empty(); }
};

// a model's draws for a phase of the main pass: per submesh (material and topology, see InstallModel for where the
// materials are) its instances, the mirroring ones separately (they reverse the winding: clockwise front faces); the
// opaque submeshes first, then the blended ones (in any order, see kTransparentBlend), which depth test against them.
// with transmissive ones (two phases, see MainPassPhase), those and the blended ones in the second phase.
// transmissive(material) says whether a material is, and specialization(material) the layer groups its pipeline can
// skip (SHADER_TYPES_LAYERS_*, see GraphicsPipelineVariant::specialization: none for the generic pipelines)
[[nodiscard]] DrawList BuildDrawList(
	const Model& model,
	MainPassPhase phase,
	bool twoPhases,
	core::std_extra::function_ref<bool(size_t material)> transmissive,
	std::optional<core::std_extra::function_ref<uint16_t(size_t material)>> specialization = std::nullopt);

// a model's draws for the shadow pass: the triangles of the submeshes that cast shadows (opaque or alpha masked, not
// blended or transmissive, nor the ground plane under it)
[[nodiscard]] DrawList BuildShadowDrawList(const Model& model, core::std_extra::function_ref<bool(size_t material)> transmissive);

// a model's draws for the Shadow Transmittance pass, from its transmissive phase's (keeping their records): the triangles
// of the transmissive submeshes (not blended), as FragmentShadowTransmittance's, a volume's (a thickness) faces toward
// the light alone (the back faces culled in the light's view), a thin wall's both
[[nodiscard]] DrawList BuildShadowTransmittanceDrawList(const Model& model, const DrawList& transmissivePhase);

// a model's draws for the scatter pass: the triangles of the submeshes whose material scatters (KHR_materials_volume_scatter),
// unless blended
[[nodiscard]] DrawList BuildScatterDrawList(
	const Model& model,
	core::std_extra::function_ref<bool(size_t material)> scatters,
	std::optional<core::std_extra::function_ref<uint16_t(size_t material)>> specialization = std::nullopt);

// the scatter pass's draws, for their back faces' depth (FragmentShadow, the front faces culled): single sided ones only,
// since a double sided surface's nearest back face is its front
[[nodiscard]] DrawList BuildScatterBackDrawList(const DrawList& scatter);

// cuts a list's items into runs of the same pipeline variant, cull mode, front face and cullability (what moves marks
// the stencil, see DrawState), of at most maxDrawCount
// (DeviceLimits::maxDrawIndirectCount): each an indirect draw when the gpu culls (see RecordCulledDrawList)
void PlanDrawRuns(DrawList& list, uint32_t maxDrawCount);

// gives each draw of lists its DrawRecord (materialSlot and on), in order, written to records (DrawItem::record), which
// must hold them all
void WriteDrawRecords(std::span<DrawList* const> lists, std::span<DrawRecord> records);

// a frame index's indirect draws' commands, handed out in blocks of consecutive ones (Take, by RecordDrawList) from
// chunks of kChunkCommandCount, made as the frame needs them and kept for its next use. a block is its taker's alone, and
// Take any thread's (the frame's passes record at once, see FrameGraph::Execute); a chunk is mapped from the first block
// taken from it until End, which the frame calls once it has recorded
class DrawStream final
{
public:
	static constexpr uint32_t kChunkCommandCount = 1U << 14;
	// a block's commands: what a recording takes at a time (those it leaves unused are lost to the frame, at most a
	// block's per draw list recorded)
	static constexpr uint32_t kBlockCommandCount = 1U << 8;

	DrawStream() = default;
	explicit DrawStream(Device& device) : myDevice(&device), myMaxDrawCount(device.GetLimits().maxDrawIndirectCount) {}
	DrawStream(const DrawStream&) = delete;
	DrawStream(DrawStream&&) noexcept = default;
	~DrawStream();
	DrawStream& operator=(const DrawStream&) = delete;
	DrawStream& operator=(DrawStream&&) noexcept = default;

	// a block's place: its buffer (BufferUsage::kIndirect), its first command's index in it, and the commands' memory, to
	// write them to
	struct Block
	{
		const Buffer* buffer = nullptr;
		uint32_t first = 0;
		std::span<DrawIndexedIndirectCommand> memory;
	};
	[[nodiscard]] Block Take();
	// makes the commands taken visible to the gpu and unmaps their chunks, for the next frame to start over. the draw
	// thread, nothing recording
	void End();

	// each run of draws with the same pipeline and state as one indirect draw, else direct draws (see RecordDrawList)
	bool indirect = true;

	// the most draws one indirect draw may make (DeviceLimits::maxDrawIndirectCount)
	[[nodiscard]] uint32_t GetMaxDrawCount() const noexcept { return myMaxDrawCount; }

private:
	struct Chunk
	{
		std::unique_ptr<Buffer> buffer;
		std::span<DrawIndexedIndirectCommand> memory; // while mapped
	};

	Device* myDevice = nullptr;
	uint32_t myMaxDrawCount = 1;
	// guards what follows while the frame records (Take). its own object: a stream moves (the renderer's are a vector's)
	std::unique_ptr<std::mutex> myMutex = std::make_unique<std::mutex>();
	std::vector<Chunk> myChunks;
	size_t myChunk = 0; // the one blocks are taken from
	uint32_t myUsedCount = 0; // of its commands
};

// records a draw list for a view (in its viewport, set by the caller): the draws not outside frustum (if given), with
// their state set only where it changes from the draw before (chunks of a submesh share it), each draw naming its
// DrawRecord by its first instance (an indirect draw's commands from stream). binds
// the pipeline variants it needs (the first draw's whatever the caller bound, and the last one's stays bound). a specialized variant (see
// GraphicsPipelineVariant::specialization) is only drawn with once its pipeline exists: until then the generic one
// draws, and the task creating it (see PipelineBinding::RequestGraphicsPipeline) runs on executor, the first time it is asked for
void RecordDrawList(
	CommandBufferHandle cmd,
	PipelineBinding& binding,
	const DrawList& list,
	PushConstants pushConstants,
	uint16_t viewIndex,
	DrawStream& stream,
	const Frustum* frustum = nullptr,
	core::TaskExecutor* executor = nullptr,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include = std::nullopt);

// where the gpu's culling (the Cull pass, ComputeCull) put a list's draws for a view: a place per item from commandBase
// in commands, each run's from its first item's, and a count per run from countBase in counts
struct CulledDraws
{
	const Buffer* commands = nullptr;
	const Buffer* counts = nullptr;
	uint32_t commandBase = 0;
	uint32_t countBase = 0;
	// whether they are compacted and counted (else every draw has its place, of no instances if culled: see CullJob)
	bool counted = true;
};

// records a draw list for a view as the gpu culled it: each of its runs (see PlanDrawRuns) one indirect draw of as many
// of its commands as its count says (or of all of them, uncounted). binds the pipeline variants it needs as RecordDrawList
// does. both record only the items include takes (a run by its first item), if given
void RecordCulledDrawList(
	CommandBufferHandle cmd,
	PipelineBinding& binding,
	const DrawList& list,
	PushConstants pushConstants,
	uint16_t viewIndex,
	const CulledDraws& culled,
	core::TaskExecutor* executor = nullptr,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include = std::nullopt);

// asks for the graphics pipelines recording a list binds, for the binding's layout and render target, without
// waiting (see PipelineBinding::RequestGraphicsPipeline): the caller's own variants and those of the items include takes (a run
// by its first item, where planned), each as it is, specialized or not. those never asked for are created on executor;
// returns how many are missing, which is those that don't exist yet and that nothing else can draw in the place of
// meanwhile (PipelineBinding::FindGraphicsPipelineStandIn: a specialized one's generic one, or the one drawn with before a
// setting changed what it is specialized without). a pass records the list only once none is missing, so the draw
// thread never waits for the driver's compile (a cold first launch's generic main pass pipeline took 16.5 s on
// KosmicKrisp, the window frozen meanwhile). the generic ones are not asked for beside the specialized: at a cold start
// they were made first and waited for, the largest there are, and then the specialized ones the frames draw with
// (KosmicKrisp: 102 s and 50 s for the forward fragments'). without an executor, none: they are made on first use, the
// draw thread waiting. requested, if given, gets the variants asked for; standInCount, how many of them are being made
// with another drawing in their place meanwhile (not missing, but not made either)
// the variant recording a list binds first, as it binds it now: that of the first item include takes (a run by its
// first item), its own once its pipeline exists, else the one drawn with in its place meanwhile (see RecordDrawList);
// none where the list has no such item. for a pass to bind ahead of its views' state without asking for a pipeline none
// of its draws use
[[nodiscard]] std::optional<rhi::GraphicsPipelineVariant> FirstDrawVariant(
	PipelineBinding& binding,
	const DrawList& list,
	core::TaskExecutor* executor,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include = std::nullopt);

[[nodiscard]] uint32_t RequestDrawListPipelines(
	PipelineBinding& binding,
	const DrawList& list,
	std::span<const rhi::GraphicsPipelineVariant> variants,
	core::TaskExecutor* executor,
	std::optional<core::std_extra::function_ref<bool(const DrawItem& item)>> include = std::nullopt,
	std::vector<rhi::GraphicsPipelineVariant>* requested = nullptr,
	uint32_t* standInCount = nullptr);

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
