#pragma once

#include <core/task.h>
#include <core/utils.h>

#include <rhi/descriptorset.h>
#include <rhi/deviceobject.h>
#include <rhi/rendertarget.h>
#include <rhi/shader.h>
#include <rhi/types.h>

#include <atomic>
#include <condition_variable>
#include <functional>
#include <memory>
#include <mutex>
#include <optional>
#include <span>
#include <string>
#include <vector>

namespace rhi
{

template <GraphicsApi G>
class Pipeline;

template <GraphicsApi G>
class PipelineLayout;

template <GraphicsApi G>
struct PipelineLayoutCreateDesc final : DeviceObjectCreateDesc<G>
{
	std::string cachePath;
};

template <GraphicsApi G>
struct ObjectTraits<PipelineLayout<G>>
{
	using CreateDescType = PipelineLayoutCreateDesc<G>;
};

template <GraphicsApi G>
class PipelineLayout final : public DeviceObject<PipelineLayout<G>>
{
public:
	using SuperType = DeviceObject<PipelineLayout<G>>;
	using CreateDescType = ObjectTraits<PipelineLayout<G>>::CreateDescType;

	constexpr PipelineLayout() noexcept = default;
	PipelineLayout(PipelineLayout&& other) noexcept;
	~PipelineLayout();

	[[maybe_unused]] PipelineLayout& operator=(PipelineLayout&& other) noexcept;
	[[nodiscard]] operator auto() const noexcept { return myLayout; }//NOLINT(google-explicit-constructor)
	[[nodiscard]] bool operator==(const PipelineLayout& other) const noexcept { return myLayout == other.myLayout; }
	[[nodiscard]] bool operator<(const PipelineLayout& other) const noexcept { return myLayout < other.myLayout; }

	void Swap(PipelineLayout& rhs) noexcept;
	friend void Swap(PipelineLayout& lhs, PipelineLayout& rhs) noexcept { lhs.Swap(rhs); }

	[[nodiscard]] const auto& GetShaderModules() const noexcept { return myShaderModules; }
	[[nodiscard]] const auto& GetDescriptorSetLayouts() const noexcept { return myDescriptorSetLayouts; }
	[[nodiscard]] const DescriptorSetLayout<G>& GetDescriptorSetLayout(uint32_t set) const noexcept;
	[[nodiscard]] const auto& GetPushConstantRanges() const noexcept { return myPushConstantRanges; }

	// the layout's shader modules made again from shaderSet (a shader reload, see Pipeline::ReplaceShaders), its other
	// state kept: its descriptor set layouts and push constants, and with them everything bound through them, so the set's
	// resources must be the layout's own (and its entry points as many). the gpu idle, no pipeline of the old modules in
	// use or being made
	void ReplaceShaders(const ShaderSet& shaderSet);

private:
	friend Pipeline<G>;
	explicit PipelineLayout(
		CreateDescType&& desc,
		const ShaderSet& shaderSet,
		std::span<const uint32_t> pushDescriptorSets = {});
	PipelineLayout( // takes ownership over provided handles
		CreateDescType&& desc,
		std::vector<ShaderModule<G>>&& shaderModules,
		DescriptorSetLayoutFlatMap<G>&& descriptorSetLayouts);
	PipelineLayout( // takes ownership over provided handles
		CreateDescType&& desc,
		std::vector<ShaderModule<G>>&& shaderModules,
		DescriptorSetLayoutFlatMap<G>&& descriptorSetLayouts,
		PipelineLayoutHandle<G>&& layout);

	std::vector<ShaderModule<G>> myShaderModules;
	DescriptorSetLayoutFlatMap<G> myDescriptorSetLayouts;
	std::vector<PushConstantRange<G>> myPushConstantRanges; // from myDescriptorSetLayouts, as the layout was created with
	PipelineLayoutHandle<G> myLayout{};
};

template <GraphicsApi G>
struct PipelineCacheHeader
{};

// the graphics state a pipeline is made from, in the backend's terms (its shader stages, the render target's formats,
// the fixed function state): set by BindLayoutAuto and SetRenderTarget, copied into a snapshot for each pipeline made,
// read by the backend alone. each backend's in its pipelinestate.inl, included below
template <GraphicsApi G>
struct PipelineGraphicsState;

} // namespace rhi

#include "vulkan/pipelinestate.inl"
#if defined(__OSX__)
#include "metal/pipelinestate.inl"
#endif
#if defined(__WINDOWS__)
#include "d3d12/pipelinestate.inl"
#endif

namespace rhi
{

// the most a pipeline cache keeps on disk (the user's calls: 256 MB, 2026-11-22, and 512 since 2026-11-27): each
// backend's kept only grew (a pipeline once made stayed), 240 to 460 MB in the GI experiments' profile slots after a
// day's shader variants, loaded and saved by every run (1.3 s a run at 458 MB). past it a backend keeps what the run
// used (D3D12's library, made again from them) or the most recently used (Vulkan's pipeline binaries), else starts over
// (Vulkan's pipeline cache). at 256 MB the quick tier's Vulkan profiles on KosmicKrisp started over within a run (299
// and 301 MB), and the clients after compiled every kernel cold again, the forward fragment ones minutes each
inline constexpr uint64_t kPipelineCacheByteCount = 512ULL << 20U;

template <GraphicsApi G>
struct PipelineCreateDesc final : DeviceObjectCreateDesc<G>
{
	// the backend's pipeline cache's file (or, with Vulkan's pipeline binaries, its directory beside it: see
	// rhi/vulkan/pipelinebinaries.h); empty, none
	std::string cachePath;
	std::vector<DescriptorPoolSize> descriptorPoolSizes; // of the descriptor pool its descriptor sets come from
};

template <GraphicsApi G>
struct ObjectTraits<Pipeline<G>>
{
	using CreateDescType = PipelineCreateDesc<G>;
};

// todo: create single-thread / multi-thread interface:
//         * fork() pushes/copies/pops thread-specific state on stack
//         * descriptor pools created in groups for each thread instance
//         * pipeline map/cache shared across thread instances
//         * descriptor data shared across thread instances (if possible. avoids excessive copying...)
template <GraphicsApi G>
class Pipeline final : public DeviceObject<Pipeline<G>>
{
	using PipelineMapType = core::UnorderedMap<
		uint64_t, // pipeline object key (pipeline layout + gfx/compute/raytrace state)
		PipelineHandle<G>,
		core::IdentityHash<uint64_t>>;

	using PipelineLayoutSetType = core::UnorderedSet<
		PipelineLayout<G>,
		core::HandleHash<PipelineLayout<G>, PipelineLayoutHandle<G>>,
		core::HandleCompareEqualTo<PipelineLayout<G>, PipelineLayoutHandle<G>>>;

	using DescriptorMapType = core::UnorderedMap<
		DescriptorSetLayoutHandle<G>, // todo: monitor mem usage, and find good strategy for recycling memory and to what level we should cache this data after being consumed.
		std::unique_ptr<DescriptorSetState<G>>>; // each its own allocation: it stays where it is whatever the map does (see Binding)

public:
	using SuperType = DeviceObject<Pipeline<G>>;
	using CreateDescType = ObjectTraits<Pipeline<G>>::CreateDescType;

	constexpr Pipeline() noexcept = default;
	explicit Pipeline(CreateDescType&& desc);
	Pipeline(Pipeline&& other) noexcept;
	~Pipeline();

	[[maybe_unused]] Pipeline& operator=(Pipeline&& other) noexcept;

	void Swap(Pipeline& rhs) noexcept;
	friend void Swap(Pipeline& lhs, Pipeline& rhs) noexcept { lhs.Swap(rhs); }

	[[nodiscard]] auto GetCache() const noexcept { return myCache; }
	[[nodiscard]] auto GetDescriptorPool() const noexcept { return myDescriptorPool; }

	// creates a layout of the pipeline's own, by name (a pipeline's descriptor sets and layouts are its own: another
	// pipeline has its own of the same name). GetLayoutHandle finds it by that name. pushDescriptorSets: the sets whose
	// descriptors are pushed into the command buffer at each bind (Binding::BindDescriptorSetAuto) rather than written
	// into a set from the pool: for a set whose bindings change at every dispatch (the environment filter's), which took a
	// set from the pool each; such a set's bindings are all written at each push (none partially bound), and at most
	// the device's push descriptor limit (32 at least)
	[[maybe_unused]] PipelineLayoutHandle<G> CreateLayout(
		std::string_view name, const ShaderSet& shaderSet, std::span<const uint32_t> pushDescriptorSets = {});
	[[nodiscard]] PipelineLayoutHandle<G> GetLayoutHandle(std::string_view name) const;
	// a shader reload: each named layout's shader modules made again from its set (see PipelineLayout::ReplaceShaders: its
	// resources the layout's own, so that nothing bound changes), and every pipeline destroyed, to be made again from them
	// as they are asked for (the pipeline cache gives back what didn't change). the gpu idle; false, and nothing done, while
	// a pipeline is being made (a request's task: try again once it has run). a binding binds its layout again after it
	// (see Binding)
	[[nodiscard]] bool ReplaceShaders(std::span<const std::pair<std::string, ShaderSet>> layouts);
	// a named layout made again from a set whose resources differ (ReplaceShaders' can't: the bindings or push constants
	// changed), under the same name, so that GetLayoutHandle finds the new one: what was set into each of the old one's
	// sets carried into the new one's binding of the same shader variable, where it has one of the same descriptor type
	// and at least as many descriptors (what has none there is dropped; what the new one has more stays unset, for the
	// caller to set), and the old layout and its sets' state destroyed. every pipeline destroyed, to be made again as they
	// are asked for. the gpu idle; false, and nothing done, while a pipeline is being made. the old layout's handle names
	// nothing after it: a binding binds the new one
	[[nodiscard]] bool ReplaceLayout(std::string_view name, const ShaderSet& shaderSet, std::span<const uint32_t> pushDescriptorSets = {});

	// "manual" api

	void BindPipeline(
		CommandBufferHandle<G> cmd,
		PipelineBindPoint bindPoint,
		PipelineHandle<G> handle) const;

	void BindDescriptorSet(
		CommandBufferHandle<G> cmd,
		DescriptorSetHandle<G> handle,
		PipelineBindPoint bindPoint,
		PipelineLayoutHandle<G> layoutHandle,
		uint32_t set,
		std::optional<uint32_t> bufferOffset = std::nullopt) const;

	// "auto" api: what a recording binds and draws or dispatches with goes through a Binding of its own (below); the
	// descriptor sets' values are the pipeline's, set here by layout and read by every binding of the layout

	// a graphics pipeline for a binding's layout and render target, as Binding::BindPipelineAuto would create it, without
	// waiting for it (see Binding::RequestGraphicsPipeline)
	struct GraphicsPipelineRequest
	{
		PipelineHandle<G> handle{};
		core::TaskHandle create{};
	};

	template <typename T>
	void SetDescriptorData(
		uint64_t shaderVariableNameHash, const DescriptorSetLayout<G>& layout, T&& data);

	template <typename T>
	void SetDescriptorData(PipelineLayoutHandle<G> layout, std::string_view shaderVariableName, T&& data, uint32_t set);

	template <typename T>
	void SetDescriptorData(
		uint64_t shaderVariableNameHash,
		const DescriptorSetLayout<G>& layout,
		const std::vector<T>& data);

	template <typename T>
	void SetDescriptorData(
		PipelineLayoutHandle<G> layout, std::string_view shaderVariableName, const std::vector<T>& data, uint32_t set);

	template <typename T>
	void SetDescriptorData(
		uint64_t shaderVariableNameHash,
		const DescriptorSetLayout<G>& layout,
		T&& data,
		uint32_t index);

	template <typename T>
	void SetDescriptorData(
		PipelineLayoutHandle<G> layout,
		std::string_view shaderVariableName,
		T&& data,
		uint32_t set,
		uint32_t index);

	// writes every descriptor set afresh at its next bind, from the values set, whether or not they changed since: call
	// after destroying and recreating what is bound (with the gpu idle). SetDescriptorData skips a value equal to the one
	// set, and a handle equals that of an object destroyed before it was made whenever the driver reuses the address
	// (NVIDIA's do): a swapchain's storage views recreated at a present mode change came back with the old ones' handles,
	// the set kept the destroyed views' descriptors, and ComputeMain lost the device writing through one (1 run in 10 of
	// the presentation test)
	void InvalidateDescriptorSets();

	// hands over the descriptor sets a layout's set has taken so far (a bind of changed values takes a new one from
	// the pool, which never has it back), to destroy once the gpu is done with the commands that bound them; its next bind
	// takes a fresh one, of the values set. for a layout whose bindings change at every dispatch: the environment filter's,
	// whose sky is drawn again every frame while the time of day advances fast (20 sets a frame, the pool's storage images
	// gone within minutes). empty where the set has taken none
	[[nodiscard]] std::shared_ptr<void> TakeDescriptorSets(PipelineLayoutHandle<G> layout, uint32_t set);

	// what a recording has bound of the pipeline: a layout at a bind point, the render target it draws into, and the
	// graphics and compute state they make, which the pipelines it binds are made from. a value of the recorder's (a
	// thread's while it records with it: a frame graph's passes get their recorder's), so that several record with the
	// pipeline at once; what they share is the pipeline's, which locks for it (the pipelines made, the descriptor sets)
	class Binding;

	// "auto" api end

private:
	// todo: create maps with sensible hash keys for each structure that goes into vkCreateGraphicsPipelines()
	//       combine them to get a compisite hash for the actual pipeline object (Merkle tree)
	//       might need more fine grained control here...
	void InternalResetDescriptorPool();
	// destroys every pipeline made (none being made: see ReplaceShaders), and empties the map. the destructor's too
	void InternalDestroyPipelines();
	//

	using GraphicsState = PipelineGraphicsState<G>;

	// a layout of the pipeline's, by its handle
	[[nodiscard]] const PipelineLayout<G>& InternalLayout(PipelineLayoutHandle<G> layout) const;
	// the bind point a layout's push descriptors are pushed at (see InternalPrepareDescriptorSets): the graphics one where
	// it has graphics entry points, else the compute one
	[[nodiscard]] static PipelineBindPoint InternalBindPoint(const PipelineLayout<G>& layout);
	// a layout's sets' states made, as the layout is (CreateLayout, ReplaceLayout)
	void InternalPrepareDescriptorSets(const PipelineLayout<G>& layout);
	// a set's state: it stays where it is until its layout goes (ReplaceLayout)
	[[nodiscard]] DescriptorSetState<G>& InternalDescriptorSetState(const DescriptorSetLayout<G>& setLayout);

	void InternalUpdateDescriptorSet(
		const DescriptorSetLayout<G>& BindLayoutAuto,
		const BindingsData<G>& bindingsData,
		const DescriptorUpdateTemplate<G>& setTemplate,
		DescriptorSetArrayList<G>& setArrayList) const;
	static void InternalPushDescriptorSet(
		CommandBufferHandle<G> cmd,
		PipelineLayoutHandle<G> layout,
		const BindingsData<G>& bindingsData,
		const DescriptorUpdateTemplate<G>& setTemplate);
	static void InternalUpdateDescriptorSetTemplate(
		const BindingsMap<G>& bindingsMap,
		DescriptorUpdateTemplate<G>& setTemplate);

	// the graphics state a pipeline is created from, copied (see the backend)
	struct GraphicsSnapshot;
	[[nodiscard]] PipelineHandle<G> InternalCreateGraphicsPipeline(
		uint64_t hashKey, GraphicsPipelineVariant variant, const GraphicsSnapshot& snapshot) const;
	// from the layout and entry point given (copied when it was asked for: a binding's may change meanwhile)
	[[nodiscard]] PipelineHandle<G> InternalCreateComputePipeline(
		uint64_t hashKey, ComputePipelineVariant variant, const PipelineShaderStageCreateInfo<G>& stage, PipelineLayoutHandle<G> layout);

	// the sets' states, by their set's layout: made with their pipeline layout and gone with it (CreateLayout,
	// ReplaceLayout), so the map itself is only read while anything records; each state locks for itself
	DescriptorMapType myDescriptorMap;

	// todo: should be handled differently to cater for multithread and explicit binds.
	DescriptorPoolHandle<G> myDescriptorPool{};
	// guards myDescriptorPool (see DescriptorSetArrayCreateDesc::poolMutex): the draw thread allocates sets from it while
	// a timeline callback frees those a sky redraw took (see TakeDescriptorSets); shared, since the arrays lock it
	std::shared_ptr<std::mutex> myDescriptorPoolMutex = std::make_shared<std::mutex>();

	// todo: move pipeline map & cache to its own class, and pass in reference to it.
	PipelineMapType myPipelineMap; // a null handle while it is being created
	// the specializations graphics pipelines were asked for with, each once, in the order they first were (under
	// myPipelineMapSync's mutex): a handful, the candidates to stand in for one being made (FindGraphicsPipelineStandIn)
	std::vector<uint16_t> myGraphicsSpecializations;
	// guards myPipelineMap: draw threads and creation jobs (see RequestGraphicsPipeline) use it. created signals a handle
	// stored. requested: the keys whose creation is a task's that hasn't begun it. whoever comes first takes the key out
	// and creates the pipeline: the task, or a binding that needs it now, so that a thread recording a frame waits only
	// for a creation that is under way, never for a task that waits for a thread (every one of the executor's may be
	// recording, see gfx's FrameGraph::Execute)
	struct PipelineMapSync
	{
		std::mutex mutex;
		std::condition_variable created;
		core::UnorderedSet<uint64_t, core::IdentityHash<uint64_t>> requested;
	};
	std::unique_ptr<PipelineMapSync> myPipelineMapSync = std::make_unique<PipelineMapSync>();
	PipelineCacheHandle<G> myCache{};
	// a backend's store of its pipelines' binaries, where it keeps them so (Vulkan's: see rhi/vulkan/pipelinebinaries.h),
	// in place of myCache
	std::shared_ptr<void> myBinaryStore;
	// the version of the shaders the layouts hold: a hash of each layout's shaders (by its name, as CreateLayout,
	// ReplaceShaders and ReplaceLayout were given them), and of all of them together, in hex. a backend whose pipeline
	// cache only grows keeps a file per version (InternalSetCacheVersion; Vulkan's, see rhi/vulkan/pipelinecache.h)
	std::vector<std::pair<std::string, uint64_t>> myLayoutShaderHashes;
	std::string myCacheVersion;
	void InternalNoteLayoutShaders(std::string_view name, const ShaderSet& shaderSet);
	void InternalUpdateCacheVersion();
	// the layouts' shaders are of another version: the backend's cache is that version's from here on. no pipeline is
	// being created by then, or it waits for them
	void InternalSetCacheVersion(const std::string& version);
	// (Vulkan's: its cache's data to its version's file)
	void InternalSaveCache();
	// the cache to create a pipeline in: read under the pipelines' lock, since a change of the shaders' version puts
	// another in its place (which waits for the pipelines being created: theirs is this one until they are)
	[[nodiscard]] PipelineCacheHandle<G> InternalCacheNow() const
	{
		std::scoped_lock lock(myPipelineMapSync->mutex);
		return myCache;
	}

	// the pipeline's layouts, by handle and by name; and how often they changed (a layout made, its shaders or itself
	// replaced), which tells a binding that what it keeps of its layout is of before (see Binding)
	PipelineLayoutSetType myPipelineLayouts;
	core::UnorderedMap<std::string, PipelineLayoutHandle<G>> myLayoutNames;
	std::unique_ptr<std::atomic_uint64_t> myLayoutGeneration = std::make_unique<std::atomic_uint64_t>(1);
};

template <GraphicsApi G>
class Pipeline<G>::Binding final
{
public:
	explicit Binding(Pipeline& pipeline);
	Binding(Binding&&) noexcept = default;
	Binding& operator=(Binding&&) noexcept = default;
	Binding(const Binding&) = delete;
	Binding& operator=(const Binding&) = delete;
	~Binding() = default;

	[[nodiscard]] Pipeline& GetPipeline() const noexcept { return *myPipeline; }
	[[nodiscard]] auto GetBindPoint() const noexcept { return myBindPoint; }
	// the layout bound, or none
	[[nodiscard]] PipelineLayoutHandle<G> GetLayout() const noexcept { return myLayout; }

	// binds a layout of the pipeline's at a bind point: what the calls below go by. bound again after the layout's
	// shaders were replaced, or the layout was (Pipeline::ReplaceShaders, ReplaceLayout: a pass binds its layout each
	// time it records)
	void BindLayoutAuto(PipelineLayoutHandle<G> layout, PipelineBindPoint bindPoint);
	// the render target the graphics pipelines bound are made for
	void SetRenderTarget(IRenderTarget<G>& renderTarget);

	// pushes data at offset into the bound layout, with the stage flags of the push constant ranges it overlaps
	void PushConstants(CommandBufferHandle<G> cmd, std::span<const std::byte> data, uint32_t offset = 0) const;

	// a graphics pipeline is created per variant (topology and blending, cached): it is a parameter rather than state
	[[maybe_unused]] PipelineHandle<G> BindPipelineAuto(CommandBufferHandle<G> cmd, GraphicsPipelineVariant variant = {}); // todo: make implicit and call internally whenever relevant state changes
	// a compute pipeline is created per variant (the layout's compute entry point, cached), as a graphics one is
	[[maybe_unused]] PipelineHandle<G> BindPipelineAuto(CommandBufferHandle<G> cmd, ComputePipelineVariant variant);

	// a graphics pipeline for the bound layout and render target, as BindPipelineAuto would create it, without waiting
	// for it: its handle if it exists; else none, and the first time it is asked for, a task that creates it from a copy
	// of the binding's state as it is, for the caller to submit (it runs on any thread: until it has, BindPipelineAuto for
	// the variant waits for it)
	[[nodiscard]] GraphicsPipelineRequest RequestGraphicsPipeline(GraphicsPipelineVariant variant);
	// a variant that exists to draw with while this one is being made, for the bound layout and render target: the same
	// but for its specialization, the one that leaves out least of what this one has (the generic one, of specialization
	// 0, leaves out nothing), the latest asked for among equals; none if no other exists. what it draws is what its own
	// specialization says, not this one's: for the frames until this one is there
	[[nodiscard]] std::optional<GraphicsPipelineVariant> FindGraphicsPipelineStandIn(GraphicsPipelineVariant variant);
	// compute pipelines for the bound compute layout, as BindPipelineAuto would create them, without waiting: for each
	// variant not created (nor being created), a task that creates it from the layout and its entry point as they are
	// now, for the caller to submit (any thread, several at once: until one has run, BindPipelineAuto for its variant
	// waits for it). made ahead of their first dispatch, all at once: pipelines created and dispatched at once through
	// Metal 4's queue restarted the gpu (FB25381275, see docs/notes/indirect-lighting.md)
	[[nodiscard]] std::vector<core::TaskCreateInfo<void>> RequestComputePipelines(std::span<const ComputePipelineVariant> variants);
	// how many compute entry points the bound compute layout has (ComputePipelineVariant::entryPoint below it)
	[[nodiscard]] uint32_t GetComputeEntryPointCount() const noexcept;
	// the thread group size (from the shader's reflection) of one of the bound compute layout's entry points, to dispatch
	// it by threads (see CommandEncoder::DispatchThreads)
	[[nodiscard]] const ComputeLaunchParameters& GetComputeLaunchParameters(ComputePipelineVariant variant = {}) const;

	// binds one of the bound layout's sets, of the values set into it (Pipeline::SetDescriptorData): written into a set
	// from the pool first where they changed since its last bind, by whichever binding binds it first
	void BindDescriptorSetAuto(
		CommandBufferHandle<G> cmd,
		uint32_t set,
		std::optional<uint32_t> bufferOffset = std::nullopt);

private:
	// (each backend's)
	void InternalResetGraphicsState();
	void InternalResetComputeState();
	// the bound layout's stages at the bind point, into the graphics or the compute state
	void InternalSetStages();
	[[nodiscard]] uint64_t InternalCalculateHashKey(GraphicsPipelineVariant variant, ComputePipelineVariant computeVariant = {}) const;
	[[nodiscard]] std::shared_ptr<const GraphicsSnapshot> InternalSnapshotGraphicsState() const;

	[[nodiscard]] PipelineHandle<G> InternalGetPipeline(GraphicsPipelineVariant variant, ComputePipelineVariant computeVariant = {});
	// the bound layout (one is, and the pipeline's layouts are as they were when it was bound)
	[[nodiscard]] const PipelineLayout<G>& InternalLayout() const;

	Pipeline* myPipeline = nullptr;
	PipelineBindPoint myBindPoint{};
	PipelineLayoutHandle<G> myLayout{};
	// the pipeline's layouts' generation as the layout was bound; the layout itself (where the pipeline keeps it until
	// its layouts change, which the generation tells), and its sets' states, by set
	uint64_t myGeneration = 0;
	const PipelineLayout<G>* myBoundLayout = nullptr;
	std::vector<std::pair<uint32_t, DescriptorSetState<G>*>> mySets;
	RenderTargetPassHandle<G> myRenderTarget;

	GraphicsState myGraphicsState{};
	struct ComputeState
	{
		// per compute entry point of the bound layout, in its order (see ComputePipelineVariant)
		std::vector<PipelineShaderStageCreateInfo<G>> shaderStages;
		std::vector<ComputeLaunchParameters> launchParameters;
	} myComputeState{};
	// the layout the graphics state's stages are of, and the compute state's, with the generation they were made at:
	// kept while the binding goes between the two bind points and back
	struct StagesOf
	{
		PipelineLayoutHandle<G> layout{};
		uint64_t generation = 0;
	};
	StagesOf myGraphicsStagesOf;
	StagesOf myComputeStagesOf;
};

template <GraphicsApi G>
using PipelineBinding = typename Pipeline<G>::Binding;

} // namespace rhi

#include "pipeline.inl"
