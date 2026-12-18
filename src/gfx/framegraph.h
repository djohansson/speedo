#pragma once

#include <gfx/framequeues.h>
#include <gfx/gpu.h>

#include <core/std_extra.h>

#include <array>
#include <chrono>
#include <cstdint>
#include <memory>
#include <mutex>
#include <optional>
#include <string_view>
#include <string>
#include <variant>
#include <vector>

// a frame's gpu work as a graph of passes over the resources they use, which records the barriers and layout
// transitions between them, and owns the resources that only live within a frame (transients), placed in shared memory
// where their lifetimes don't overlap.
//
// passes are added once, in the order they run, each declaring what it does with which resource (ResourceUse). Compile
// culls the passes nothing needs, creates the transients (sized by the frame's extent, recreated when it changes:
// call it with the gpu idle, as on a resize) and places them; Execute records the enabled passes into a command
// buffer, each after the barriers its uses need, given how the resources were last used (tracked across frames, and
// across the transients sharing memory). raster passes get their attachments begun as a render target.
//
// a frame may be recorded onto the graphics and the compute queues (see FrameQueues and docs/backends-plan.md, "Async
// compute"): the compute passes asked for it on the compute queue, the others on the graphics queue, each queue with its
// own barriers, and timeline waits where a pass on one uses what the other's work it doesn't yet wait for wrote, or
// writes (or moves to another layout, or hands off) what that work uses. the graphics queue moves an image out of the
// layouts the compute queue can't take (attachments', present) before the compute queue uses it, and where the queues
// share no general layout an image in it is handed off between them (see Resource::generalHolder).
// where a pass runs on the compute queue the graph reorders the passes (see myOrder): a pass's commands record later than
// those of a pass added after it only where neither uses what the other writes, nor has side effects.
//
// given an executor, Execute records the passes on its threads too (see Run): a pass's callback then runs on any
// thread, beside other passes' callbacks, and writes nothing but its command buffer, what is its recorder's
// (PassContext::recorder) and what locks for itself; a pass that can't asks to be recorded with its like, one after
// the other on the calling thread (PassBuilder::Serial). the commands run in the order they would have been recorded in.
namespace core
{
class TaskExecutor;
} // namespace core

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

// what a pass does with a resource: for an image, the layout it must be in; and the pipeline stages that access it
// with which accesses (whether it writes decides what waits for what)
struct ResourceUse
{
	rhi::ImageLayout layout = rhi::ImageLayout::kUndefined;
	rhi::PipelineStage stages = rhi::PipelineStage::kNone;
	rhi::Access access = rhi::Access::kNone;

	[[nodiscard]] bool Writes() const noexcept;

	[[nodiscard]] static ResourceUse ColorAttachment();
	[[nodiscard]] static ResourceUse DepthAttachment();
	[[nodiscard]] static ResourceUse Sampled(rhi::PipelineStage stages);
	// a storage image (in kGeneral) or buffer, read and or written by shaders in stages
	[[nodiscard]] static ResourceUse Storage(rhi::PipelineStage stages, rhi::Access access);
	[[nodiscard]] static ResourceUse TransferSource();
	[[nodiscard]] static ResourceUse TransferDestination();
	[[nodiscard]] static ResourceUse HostRead();
	// a buffer of indirect draws' commands or counts, read by the draws
	[[nodiscard]] static ResourceUse Indirect();
	[[nodiscard]] static ResourceUse Present();
};

class FrameGraph final
{
public:
	struct ImageId
	{
		uint32_t index = UINT32_MAX;
		[[nodiscard]] explicit operator bool() const noexcept { return index != UINT32_MAX; }
	};
	struct BufferId
	{
		uint32_t index = UINT32_MAX;
		[[nodiscard]] explicit operator bool() const noexcept { return index != UINT32_MAX; }
	};
	struct PassId
	{
		uint32_t index = UINT32_MAX;
	};

	// a transient image: 2d, of the frame's extent unless extent is set, with a full mip chain if mipChain. its usage
	// follows from what the passes do with it, and its contents don't outlive the frame: its first use in a frame must
	// write all of it (a cleared attachment, a transfer)
	struct ImageDesc
	{
		std::string name;
		rhi::Format format = rhi::Format::kUndefined;
		rhi::ImageAspect aspect = rhi::ImageAspect::kColor;
		rhi::Extent2d extent{};
		bool mipChain = false;
		// without an extent: the frame's divided by this, rounded up (so that its texels cover all of the frame's)
		uint32_t downscale = 1;
		// without an extent: the output's (see Compile) rather than the frame's, for what is drawn after the frame is
		// upscaled to it (the ui's frosted panels' backdrop)
		bool outputSized = false;
		// its contents outlive the frame (the shadow atlas's tiles, cached while their views don't change): placed apart,
		// where no other transient's bytes are, and its first use in a frame may read or load what the last frame left;
		// it holds nothing once Compile has (re)created it (see IsPersistentValid)
		bool persistent = false;
	};
	// a transient buffer of size bytes (computed from the frame's extent if sizeOf is set)
	struct BufferDesc
	{
		std::string name;
		uint64_t size = 0;
		core::std_extra::move_only_function<uint64_t(rhi::Extent2d extent) const> sizeOf;
	};

	// what a pass's execute callback records with
	struct PassContext
	{
		FrameGraph& graph;
		CommandBufferHandle cmd{};
		// the command pool cmd is of, for the secondary command buffers a pass records and runs in it (null where the
		// graph was given a command buffer alone, see Execute)
		CommandPool* pool = nullptr;
		// a raster pass's render target, begun (with the contents its builder asked for), and how
		IRenderTarget* target = nullptr;
		const RenderTargetBeginInfo* beginInfo = nullptr;
		// the pass's name (as AddPass was given it)
		std::string_view pass;
		// which of the graph's recorders records the pass: what a callback keeps while it records (what it has bound) is
		// per recorder, a pass's callback its recorder's alone while it runs
		uint32_t recorder = 0;
	};
	using ExecuteFunction = core::std_extra::move_only_function<void(PassContext& context)>;
	// records around a pass: calls record (the pass's barriers, render target and execute callback) in between

	// declares what a pass uses (called once, from AddPass)
	class PassBuilder
	{
	public:
		void Use(ImageId image, const ResourceUse& use);
		void Use(BufferId buffer, const ResourceUse& use);
		// makes the pass a raster pass over these attachments (all transient, or all of one bound render target), each
		// in its attachment layout, loaded (or cleared, or not) and stored as given
		void ColorAttachment(
			ImageId image,
			rhi::LoadOp load,
			rhi::StoreOp store = rhi::StoreOp::kStore,
			const rhi::ClearValue& clear = {});
		void DepthAttachment(
			ImageId image,
			rhi::LoadOp load,
			rhi::StoreOp store = rhi::StoreOp::kStore,
			const rhi::ClearValue& clear = {.depth = 0.0F, .stencil = 0});
		// how a raster pass records its commands: inline (default) or in secondary command buffers
		void Contents(rhi::SubpassContents contents);
		// keeps the pass even if nothing in the graph reads what it writes (writes to imported resources do that already)
		void SideEffects();
		// runs the pass on the compute queue where the frame has one apart (see Execute): a compute pass (no attachments, no
		// graphics stages) whose work overlaps the graphics passes that don't use its output (see myOrder).
		// the default set, which SPEEDO_ASYNC_COMPUTE replaces where set (see framegraph::Async)
		void AsyncCompute();
		// records the pass on the thread that calls Execute, one after the other with the others asked so, in their order
		// (see Run): for a pass whose callback shares what it writes with another's (the interface's uploads and its
		// draws). the passes over a bound render target are recorded so without asking: they share it
		void Serial();

	private:
		friend class FrameGraph;
		PassBuilder(FrameGraph& graph, uint32_t pass) : myGraph(graph), myPass(pass) {}

		FrameGraph& myGraph;
		uint32_t myPass;
	};

	FrameGraph() = default;
	FrameGraph(const FrameGraph&) = delete;
	FrameGraph& operator=(const FrameGraph&) = delete;
	~FrameGraph();

	[[nodiscard]] ImageId CreateImage(ImageDesc desc);
	[[nodiscard]] BufferId CreateBuffer(BufferDesc desc);
	// a transient image's share of the frame's size (ImageDesc::downscale) from the next Compile on, which (re)creates the
	// transients for it at the same extents too: a setting of how coarsely an image samples the frame, changed while
	// the graph runs
	void SetImageDownscale(ImageId image, uint32_t downscale);
	// and a transient image's own extent (ImageDesc::extent), or a buffer's own size (BufferDesc::size), so too: for what a
	// setting sizes (the Ocean Light volume's sides)
	void SetImageExtent(ImageId image, rhi::Extent2d extent);
	void SetBufferSize(BufferId buffer, uint64_t size);
	// images and buffers made elsewhere, bound before each Execute (see Bind): their contents persist, and they are
	// outputs (passes writing them are never culled)
	[[nodiscard]] ImageId ImportImage(std::string name, rhi::ImageAspect aspect = rhi::ImageAspect::kColor);
	[[nodiscard]] BufferId ImportBuffer(std::string name);

	PassId AddPass(std::string name, core::std_extra::function_ref<void(PassBuilder& builder)> setup, ExecuteFunction execute);
	// a disabled pass is skipped by Execute, with nothing else changed (default: enabled)
	void SetEnabled(PassId pass, bool enabled);

	// culls, and (re)creates the transients for extent (the frame's, which they are sized after) and outputExtent (the
	// output's, which the frame is upscaled to: see ImageDesc::outputSized) if either changed, an image's share of them
	// did (SetImageDownscale) or they don't exist yet. the gpu must be done with the previous transients. returns whether
	// it (re)created them, after which their views and buffers have changed.
	bool Compile(Device& device, rhi::Extent2d extent, rhi::Extent2d outputExtent);

	// binds an imported image: as an attachment of a render target (e.g. the swapchain's current frame), or alone
	void Bind(ImageId image, IRenderTarget& target, uint32_t index);
	void Bind(ImageId image, Image& bound);
	void Bind(BufferId buffer, Buffer& bound);

	// records the enabled passes, after their barriers, each a gpu scope of profiler's (if any: the queue's, see
	// Queue::GetProfiler), named after it, in the graph's timing group
	void Execute(CommandBufferHandle cmd, GpuProfiler* profiler = nullptr);
	// the same onto the frame's queues: the passes asked for the compute queue (SPEEDO_ASYNC_COMPUTE, see
	// framegraph::Async) on it where the frame has one apart and compute allows it this frame, timed by computeProfiler,
	// the others on the graphics queue. the frame's graphics work after the graph waits for its compute work.
	// executor: the passes are recorded on its threads and the calling one at once, unless SPEEDO_PARALLEL_RECORDING is
	// 0, into command buffers of their own that the queues get in the passes' order (see Run); else by the calling
	// thread, one after the other
	void Execute(
		FrameQueues& queues,
		GpuProfiler* graphicsProfiler = nullptr,
		GpuProfiler* computeProfiler = nullptr,
		bool compute = true,
		core::TaskExecutor* executor = nullptr);
	// how many recorders Execute records with at most, given executor (PassContext::recorder is below it): one for
	// each thread that may record at once. once compiled
	[[nodiscard]] uint32_t GetRecorderCount(const core::TaskExecutor* executor) const noexcept;

	// the group the passes' scopes are timed in: how long each took on the gpu is the profiler's TakeTimings of it
	[[nodiscard]] uint64_t GetTimingGroup() const noexcept { return myTimingGroup; }
	// how long each pass takes to record, on the cpu (its barriers, its render target and its callback): timed from here
	// on, and the passes recorded since with their mean a frame that recorded them, in milliseconds, the longest first
	void TimeRecording() noexcept { myTimesRecording = true; }
	[[nodiscard]] std::vector<std::pair<std::string, double>> GetRecordTimes() const;

	[[nodiscard]] Image& GetImage(ImageId image) const;
	// a raster pass's own render target (over transients), by the pass's name, once Compile has made it, its attachments'
	// operations and clear values set as the pass records them; none for a pass over imported attachments (bound only as
	// the graph executes), a culled one, or none of that name. what a pipeline drawing in the pass is made for (see
	// Pipeline::SetRenderTarget), before the pass first records. draw thread, between frames
	[[nodiscard]] IRenderTarget* GetRenderTarget(std::string_view pass);
	[[nodiscard]] const ImageView& GetView(ImageId image) const; // all of a sampled or storage transient's mips
	[[nodiscard]] Buffer& GetBuffer(BufferId buffer) const;
	[[nodiscard]] rhi::Extent2d GetExtent() const noexcept { return myExtent; }
	[[nodiscard]] rhi::Extent2d GetOutputExtent() const noexcept { return myOutputExtent; }
	// whether a persistent transient (see ImageDesc::persistent) holds what an earlier frame left in it: false from the
	// Compile that (re)created it until a frame has used it
	[[nodiscard]] bool IsPersistentValid(ImageId image) const;
	// the bytes of device memory the transients take, and how many they would take without sharing it
	[[nodiscard]] uint64_t GetTransientMemorySize() const noexcept { return myTransientMemorySize; }
	[[nodiscard]] uint64_t GetUnaliasedTransientMemorySize() const noexcept { return myUnaliasedTransientMemorySize; }

private:
	// how a resource was last used: the last write, and the reads since, which the next write waits for
	struct AccessState
	{
		rhi::PipelineStage writeStages = rhi::PipelineStage::kNone;
		rhi::Access writeAccess = rhi::Access::kNone;
		rhi::PipelineStage readStages = rhi::PipelineStage::kNone;
		rhi::Access readAccess = rhi::Access::kNone;
	};
	// the queues a frame is recorded onto, and the work of each that the other may have to wait for: per resource, the
	// last of a queue's submissions this frame that used it, and that wrote it (or moved it to another layout)
	enum QueueIndex : uint8_t
	{
		kGraphicsQueue = 0,
		kComputeQueue = 1,
		kQueueCount = 2,
	};
	struct QueueUse
	{
		int32_t lastUse = -1;
		int32_t lastWrite = -1;
	};
	struct Resource
	{
		std::string name;
		bool image = true;
		bool imported = false;
		ImageDesc imageDesc;
		BufferDesc bufferDesc;
		rhi::ImageUsage imageUsage{};
		rhi::BufferUsage bufferUsage{};
		// created (transient) or bound (imported)
		std::shared_ptr<Image> transientImage;
		std::unique_ptr<ImageView> transientView;
		std::unique_ptr<Buffer> transientBuffer;
		std::variant<std::monostate, std::pair<IRenderTarget*, uint32_t>, Image*> boundImage;
		Buffer* boundBuffer = nullptr;
		// placement: the memory block, the bytes it takes there, and the transients over the same bytes (itself included)
		uint32_t block = UINT32_MAX;
		uint64_t offset = 0;
		uint64_t size = 0;
		std::vector<uint32_t> overlaps;
		// the live passes from the first to the last that use it, by their places in the order they record in (myOrder)
		uint32_t firstPass = UINT32_MAX;
		uint32_t lastPass = 0;
		// how each queue last used it, for its own barriers (the other queue's uses are made visible by timeline waits)
		std::array<AccessState, kQueueCount> states{};
		std::array<QueueUse, kQueueCount> queueUses{}; // this frame's, see QueueUse
		// where the queues share no general layout (rhi::DeviceLimits::generalLayoutShared): the queue whose own general
		// layout an image in rhi's general layout is in, or none (kQueueCount: released by a hand-off). across frames
		QueueIndex generalHolder = kGraphicsQueue;
		bool usedThisFrame = false;
		bool persistentValid = false; // see IsPersistentValid
	};
	struct Attachment
	{
		uint32_t resource;
		rhi::LoadOp load;
		rhi::StoreOp store;
		rhi::ClearValue clear;
	};
	struct Pass
	{
		std::string name;
		std::vector<std::pair<uint32_t, ResourceUse>> uses;
		std::vector<Attachment> attachments; // color first, then depth
		rhi::SubpassContents contents = rhi::SubpassContents::kInline;
		ExecuteFunction execute;
		bool sideEffects = false;
		bool enabled = true;
		bool live = true;
		bool async = false; // asked for the compute queue (see framegraph::Async)
		bool serial = false; // asked to be recorded on the calling thread (see PassBuilder::Serial)
		// a raster pass over transients: its render target, its own (see InternalCreateTransients)
		std::unique_ptr<RenderImageSet> renderTarget;
		// how long it took to record, and how often (see TimeRecording)
		std::chrono::steady_clock::duration recordTime{};
		uint64_t recordCount = 0;
	};

	// the live passes, and the order they record in (see myOrder)
	void InternalCull();
	void InternalSchedule(bool async);
	void InternalCreateTransients(Device& device);

	// what Execute records is decided before any of it is recorded (InternalPlan), so that the recording needn't be in
	// the order the commands run in. a step is a pass's on its queue, after the barrier its uses wait behind, its images'
	// moves to the layouts it uses them in and the hand-offs it takes; or the same without a pass, what a queue records
	// between passes (the graphics queue's moves and hand-offs before a compute submission begins, a compute submission's
	// hand-offs as it ends); or what becomes of the queues' command buffers there (see FrameQueues). the layouts and
	// uses the resources track (and the images, see rhi's Image::SetLayout) are as the steps planned so far leave them:
	// recording a step reads what it was planned with, and changes none of that
	struct Transition
	{
		uint32_t resource;
		rhi::ImageLayout from;
		rhi::ImageLayout to;
	};
	// a hand-off of an image in the general layout (see Resource::generalHolder): its release by the step's queue, which
	// held it, to the other, or its acquire from the other
	struct HandOff
	{
		uint32_t resource;
		bool acquire;
		rhi::PipelineStage stages;
		rhi::Access access;
	};
	struct Step
	{
		enum class Kind : uint8_t
		{
			kRecord,
			kSplitGraphics, // FrameQueues::SplitGraphics
			kSplitGraphicsWaitCompute, // the same, what follows waiting for the compute queue's work
			kBeginCompute, // FrameQueues::BeginCompute
			kSubmitCompute, // FrameQueues::SubmitCompute
		};
		Kind kind = Kind::kRecord;
		// what records (kRecord): on which queue, the pass (of myPasses, or none), the barrier before it (if it waits for
		// any stages), and its transitions and hand-offs (of myPlannedTransitions and myPlannedHandOffs)
		QueueIndex queue = kGraphicsQueue;
		uint32_t pass = UINT32_MAX;
		rhi::PipelineStage srcStages = rhi::PipelineStage::kNone;
		rhi::Access srcAccess = rhi::Access::kNone;
		rhi::PipelineStage dstStages = rhi::PipelineStage::kNone;
		rhi::Access dstAccess = rhi::Access::kNone;
		uint32_t firstTransition = 0;
		uint32_t transitionCount = 0;
		uint32_t firstHandOff = 0;
		uint32_t handOffCount = 0;
	};
	// plans the frame's steps: all on the graphics queue, or (hasCompute: the frame has a compute queue apart) the passes
	// asked for the compute queue on it if compute allows it this frame
	void InternalPlan(bool hasCompute, bool compute);
	// a step that records on queue, with nothing planned for it yet (what is planned next is its own, until the next begins)
	[[nodiscard]] Step InternalBeginStep(QueueIndex queue, uint32_t pass = UINT32_MAX) const;
	// what a pass's uses need before it records on queue: the barrier, the transitions and the hand-offs
	void InternalPlanBarriers(Step& step, const Pass& pass, QueueIndex queue);
	// an image's transition on queue (which then holds it, if to the general layout: see Resource::generalHolder)
	void InternalPlanTransition(Step& step, uint32_t index, rhi::ImageLayout layout, QueueIndex queue);
	// records a step's barrier, transitions and hand-offs
	void InternalRecordBarriers(const Step& step, CommandBufferHandle cmd) const;
	// records a step (kRecord): its pass (if any) in profiler's scope (if any) named after it, inside its render target
	// or around it. recorder: which of the graph's recorders the calling thread records with. any thread, beside other
	// steps' (not a serial pass's, see Run)
	void InternalRecord(const Step& step, CommandBufferHandle cmd, CommandPool* pool, GpuProfiler* profiler, uint32_t recorder);
	// its barriers, and the callback (in its render target, if it has one: profiler's scope, if any, inside it)
	void InternalRecordPass(
		const Step& step, CommandBufferHandle cmd, CommandPool* pool, Pass& pass, GpuProfiler* profiler, uint32_t recorder);

	// where the passes record at once (see Execute), the steps that record are split into runs: a queue's steps next to
	// each other in one of its submissions, recorded together into a command buffer of the run's own, which the queue
	// gets where the run's first step is. so the commands run in the steps' order whichever run was recorded first, and
	// the runs record on any thread, several at once (TaskExecutor::ForEach: the calling thread takes runs as the others
	// do). a run is a few passes that record fast (kRunPassCount at most: compute passes, a bind and a dispatch each), or
	// one raster pass alone (its draws are what takes time to record). the serial passes' runs (PassBuilder::Serial, and
	// the passes over a bound render target) are recorded by the calling thread, in their order, after the others are
	// done: what their callbacks share needs no lock
	static constexpr uint32_t kRunPassCount = 8;
	struct Run
	{
		QueueIndex queue = kGraphicsQueue;
		bool serial = false;
		bool alone = false; // a raster pass's, which no other pass joins
		uint32_t passCount = 0;
		uint32_t firstStep = 0; // of myRunSteps
		uint32_t stepCount = 0;
		// recorded: its command buffer, and the pool leased for it (none for a serial run's, of the frame's own pool)
		CommandBuffer commands;
		CommandPoolLease pool;
	};
	[[nodiscard]] static bool InternalSerial(const Pass& pass) noexcept;
	// splits the frame's steps into runs
	void InternalPlanRuns();
	// records the runs, each into its command buffer
	void InternalRecordRuns(
		FrameQueues& queues, GpuProfiler* graphicsProfiler, GpuProfiler* computeProfiler, core::TaskExecutor& executor);
	[[nodiscard]] rhi::ImageLayout InternalLayout(const Resource& resource) const;
	// whether the graphics queue must move an image before a compute queue pass uses it as use says (see Execute): it is in
	// a layout the compute queue can't take or leave (an attachment's, present), or in the graphics queue's own general
	// layout (see Resource::generalHolder). discards: the use discards its contents (a transient's first this frame)
	[[nodiscard]] bool InternalGraphicsMove(const Resource& resource, const ResourceUse& use, bool discards) const;
	// a hand-off of an image in the general layout (see Resource::generalHolder): its release by queue, which holds it, or
	// its acquire by queue
	void InternalPlanRelease(Step& step, uint32_t index, QueueIndex queue);
	void InternalPlanAcquire(Step& step, uint32_t index, QueueIndex queue, const ResourceUse& use);
	// the image a resource is (a transient, or one bound alone), or none (a render target's attachment)
	[[nodiscard]] Image* InternalImage(const Resource& resource) const;

	std::vector<Resource> myResources;
	std::vector<Pass> myPasses;
	std::vector<MemoryBlock> myBlocks;
	uint64_t myTimingGroup = GpuProfiler::NewGroup();
	bool myTimesRecording = false; // see TimeRecording
	rhi::Extent2d myExtent{};
	rhi::Extent2d myOutputExtent{};
	bool myCompiled = false;
	// an image's share of the frame's size changed since the transients were made (SetImageDownscale)
	bool myTransientsStale = false;
	// the device's images have layouts (rhi::DeviceLimits::imageLayouts): moving one to another is a write to the other
	// queue (see Execute)
	bool myImageLayouts = true;
	// the device's queues share the general layout (rhi::DeviceLimits::generalLayoutShared); and where they don't and the
	// frame has a compute queue apart, the hand-offs between them (see Resource::generalHolder), with the queues' families
	// (the graphics queue's, the compute queue's: what rhi's ownership transfers name)
	bool myGeneralLayoutShared = true;
	bool myHandOffs = false;
	std::array<uint32_t, kQueueCount> myQueueFamilies{};
	// the live passes in the order Execute records them: as added, but where the frame has a compute queue apart and a pass
	// runs on it, a topological order of what they use that starts the compute queue's passes as soon as what they use
	// is recorded, and the graphics queue's that don't wait for them before those that do (SPEEDO_REORDER_PASSES=0: as
	// added)
	std::vector<uint32_t> myOrder;
	// the frame's steps, in the order their commands run in, and what they were planned with (see Step)
	std::vector<Step> mySteps;
	std::vector<Transition> myPlannedTransitions;
	std::vector<HandOff> myPlannedHandOffs;
	// the command buffers are recorded at once, in another order than they run in: SPEEDO_PARALLEL_RECORDING isn't 0 (a
	// backend's commands record what they are given, see rhi's Image::TransitionFrom)
	bool myParallelRecording = false;
	// the frame's runs (see Run): each step's (of mySteps: none for one that doesn't record), each run's steps (in
	// myRunSteps, the run's together), and those that record at once
	std::vector<Run> myRuns;
	std::vector<uint32_t> myStepRuns;
	std::vector<uint32_t> myRunSteps;
	std::vector<uint32_t> myParallelRuns;
	// the recorders no thread records with (see PassContext::recorder), while the runs record
	std::mutex myRecorderMutex;
	std::vector<uint32_t> myFreeRecorders;
	uint64_t myTransientMemorySize = 0;
	uint64_t myUnaliasedTransientMemorySize = 0;
};

namespace framegraph
{

// whether SPEEDO_SKIP_PASSES names a pass (Execute leaves it out), or a step a pass checks for itself (the GI pass's:
// "GI Light", "GI Flags", "GI Trace", "GI Probe Update", "GI Cache Release", "GI Resolve", "GI Cache Filter"), to measure
// each by the frame's time without it
[[nodiscard]] bool Skipped(std::string_view name);
// whether a pass runs on the compute queue where the frame has one apart (a compute pass: no attachments, no graphics
// stages): as its builder asked (PassBuilder::AsyncCompute), unless SPEEDO_ASYNC_COMPUTE is set, which names the passes
// that do (none if empty), to measure which overlap the graphics queue's work
[[nodiscard]] bool Async(std::string_view name, bool asked);
// whether the passes are recorded on an executor's threads at once where the device can (see FrameGraph::Execute):
// unless SPEEDO_PARALLEL_RECORDING is 0, to compare with the calling thread recording them one after the other
[[nodiscard]] bool ParallelRecording();
// whether passes go on the compute queue, which the device is made to run beside the graphics queue for (rhi's
// RHIInitializationData::asyncCompute): those SPEEDO_ASYNC_COMPUTE names, where set; else the builders' asks (the GI
// pass's and the traced shadows' chain's), which the device runs where its gpu gains from the overlap (rhi's
// AsyncComputeGains: Apple's and AMD's; see docs/backends-plan.md, "Async compute")
[[nodiscard]] bool AsyncWanted();
// whether SPEEDO_ASYNC_COMPUTE names passes, which the device then runs on the compute queue whatever its gpu (rhi's
// RHIInitializationData::asyncComputeAlways), to measure which overlap the graphics queue's work
[[nodiscard]] bool AsyncNamed();

} // namespace framegraph

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
