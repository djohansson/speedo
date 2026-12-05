#include <rhi/crashreport.h>

#include <chrono>
#include <cstdlib>
#include <print>
#include <string_view>
#include <type_traits>

// the backends' parts of SetDescriptorData (a neutral binding in the backend's stored form, and how two stored values
// compare), before the generic definitions below: those find them by ordinary lookup at their definition, since the
// backends' structs (vulkan's are global) put rhi::pipeline out of argument-dependent lookup's reach
#include "vulkan/pipeline.inl"
#if defined(__OSX__)
#include "metal/pipeline.inl"
#endif
#if defined(__WINDOWS__)
#include "d3d12/pipeline.inl"
#endif

namespace rhi
{

namespace pipeline
{

// a pipeline's creation, timed (by the backend creating it): one that took a second or more is logged (KosmicKrisp
// compiles each in Metal, which took minutes for a cold uber-kernel), and every one with SPEEDO_LOG_PIPELINES=1
inline void LogCreation(std::string_view kind, std::string_view entryPoint, uint32_t specialization, std::chrono::steady_clock::time_point start)
{
	static const bool kAll = []
	{
		const char* setting = std::getenv("SPEEDO_LOG_PIPELINES");
		return setting != nullptr && std::string_view(setting) == "1";
	}();
	double seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
	if (kAll || seconds >= 1.0)
		std::println(stderr, "pipeline: {} {} (specialization {}) took {:.2f} s to create", kind, entryPoint, specialization, seconds);
}

} // namespace pipeline

template <GraphicsApi G>
const DescriptorSetLayout<G>& PipelineLayout<G>::GetDescriptorSetLayout(uint32_t set) const noexcept
{
	const auto& setLayouts = GetDescriptorSetLayouts();
	auto setLayoutIt = std::lower_bound(
		setLayouts.begin(),
		setLayouts.end(),
		set,
		[](const auto& setLayout, uint32_t set) { return setLayout.first < set; });
	ENSURE(setLayoutIt != setLayouts.end());
	const auto& [_set, setLayout] = *setLayoutIt;
	ENSURE(_set == set);

	return setLayout;
}

// PipelineLayout's Swap and moves: the same for every backend

template <GraphicsApi G>
void PipelineLayout<G>::Swap(PipelineLayout& rhs) noexcept
{
	DeviceObject<PipelineLayout<G>>::Swap(rhs);
	std::swap(myShaderModules, rhs.myShaderModules);
	std::swap(myDescriptorSetLayouts, rhs.myDescriptorSetLayouts);
	std::swap(myPushConstantRanges, rhs.myPushConstantRanges);
	std::swap(myLayout, rhs.myLayout);
}

template <GraphicsApi G>
PipelineLayout<G>::PipelineLayout(PipelineLayout&& other) noexcept
{
	Swap(other);
}

template <GraphicsApi G>
PipelineLayout<G>& PipelineLayout<G>::operator=(PipelineLayout&& other) noexcept
{
	Swap(other);
	return *this;
}

// what a recording has bound (Pipeline::Binding): the pipelines' requests and binds and the compute layouts' launch
// parameters, the same for every backend, which makes the state the pipelines are created from (InternalSetStages,
// SetRenderTarget, InternalCalculateHashKey, InternalSnapshotGraphicsState)

template <GraphicsApi G>
Pipeline<G>::Binding::Binding(Pipeline& pipeline)
	: myPipeline(&pipeline)
{
	InternalResetGraphicsState();
	InternalResetComputeState();
}

template <GraphicsApi G>
void Pipeline<G>::Binding::BindLayoutAuto(PipelineLayoutHandle<G> layout, PipelineBindPoint bindPoint)
{
	const auto generation = myPipeline->myLayoutGeneration->load(std::memory_order_acquire);
	myBindPoint = bindPoint;
	if (myLayout != layout || myGeneration != generation)
	{
		const auto& found = myPipeline->InternalLayout(layout);
		myLayout = layout;
		myGeneration = generation;
		myBoundLayout = &found;
		mySets.clear();
		for (const auto& [set, setLayout] : found.GetDescriptorSetLayouts())
			mySets.emplace_back(set, &myPipeline->InternalDescriptorSetState(setLayout));
	}
	// the layout's stages at the bind point, unless they are its already: a pass binds its layout each time it records,
	// and the renderer's has scores of compute entry points
	auto& stagesOf = bindPoint == PipelineBindPoint::kGraphics ? myGraphicsStagesOf : myComputeStagesOf;
	if (stagesOf.layout != layout || stagesOf.generation != generation)
	{
		InternalSetStages();
		stagesOf = {.layout = layout, .generation = generation};
	}
}

template <GraphicsApi G>
const PipelineLayout<G>& Pipeline<G>::Binding::InternalLayout() const
{
	ENSUREF(myBoundLayout != nullptr, "no layout is bound");
	ENSUREF(
		myGeneration == myPipeline->myLayoutGeneration->load(std::memory_order_acquire),
		"the pipeline's layouts changed since the binding bound its layout: bind it again");
	return *myBoundLayout;
}

template <GraphicsApi G>
PipelineHandle<G> Pipeline<G>::Binding::InternalGetPipeline(GraphicsPipelineVariant variant, ComputePipelineVariant computeVariant)
{
	ZoneScopedN("Pipeline::InternalGetPipeline");

	auto& pipeline = *myPipeline;
	auto key = InternalCalculateHashKey(variant, computeVariant);
	auto& sync = *pipeline.myPipelineMapSync;
	std::unique_lock lock(sync.mutex);
	auto [it, inserted] = pipeline.myPipelineMap.try_emplace(key, PipelineHandle<G>{});
	// (requested, its task not begun: this binding creates it, below, and the task finds it taken; see PipelineMapSync)
	if (!inserted && (it->second != nullptr || sync.requested.erase(key) == 0))
	{
		// created, or being created (by another binding, or by a task that began): wait for it
		if (it->second == nullptr)
		{
			ZoneScopedN("Pipeline::InternalGetPipeline::wait");
			CrashBusy busy; // another thread compiles it (see CrashBusy)
			sync.created.wait(lock, [&pipeline, key] { return pipeline.myPipelineMap.at(key) != nullptr; });
		}
		return pipeline.myPipelineMap.at(key);
	}

	// create it, without holding the lock (others asking for it wait above)
	lock.unlock();
	PipelineHandle<G> handle{};
	{
		ZoneScopedN("Pipeline::InternalGetPipeline::create");
		CrashBusy busy; // inside the driver's compile (see CrashBusy)
		switch (myBindPoint)
		{
		case PipelineBindPoint::kGraphics:
			handle = pipeline.InternalCreateGraphicsPipeline(key, variant, *InternalSnapshotGraphicsState());
			break;
		case PipelineBindPoint::kCompute:
			ENSUREF(
				computeVariant.entryPoint < myComputeState.shaderStages.size(),
				"the layout has no compute entry point {} (it has {})",
				computeVariant.entryPoint,
				myComputeState.shaderStages.size());
			handle = pipeline.InternalCreateComputePipeline(
				key, computeVariant, myComputeState.shaderStages[computeVariant.entryPoint], InternalLayout());
			break;
		default:
			ASSERTF(false, "Not implemented");
		}
	}
	// the draw thread made progress (CrashWatch): after a shader change, its first frames create the GI's compute pipelines
	// cold, which KosmicKrisp compiles in Metal, over 20 s in all, and the watch reported a hang at startup (here, where the
	// draw thread binds, not in the background jobs of RequestGraphicsPipeline, whose progress isn't the draw thread's)
	CrashHeartbeat();
	lock.lock();
	pipeline.myPipelineMap.at(key) = handle;
	sync.created.notify_all();
	return handle;
}

template <GraphicsApi G>
typename Pipeline<G>::GraphicsPipelineRequest Pipeline<G>::Binding::RequestGraphicsPipeline(GraphicsPipelineVariant variant)
{
	ZoneScopedN("Pipeline::RequestGraphicsPipeline");

	ENSURE(myBindPoint == PipelineBindPoint::kGraphics);
	auto* pipeline = myPipeline;
	auto key = InternalCalculateHashKey(variant);
	auto& sync = *pipeline->myPipelineMapSync;
	{
		std::unique_lock lock(sync.mutex);
		auto [it, inserted] = pipeline->myPipelineMap.try_emplace(key, PipelineHandle<G>{});
		if (!inserted)
			return {.handle = it->second};
		sync.requested.insert(key);
		auto& specializations = pipeline->myGraphicsSpecializations;
		if (std::ranges::find(specializations, variant.specialization) == specializations.end())
			specializations.push_back(variant.specialization);
	}

	// the first ask: a task creating it from the state as it is now, unless a binding that needed it came first
	return {
		.handle = {},
		.create = core::CreateTask(
			[pipeline, key, variant, snapshot = InternalSnapshotGraphicsState()]
			{
				auto& sync = *pipeline->myPipelineMapSync;
				std::unique_lock lock(sync.mutex);
				if (sync.requested.erase(key) == 0)
					return;
				lock.unlock();
				auto handle = pipeline->InternalCreateGraphicsPipeline(key, variant, *snapshot);
				lock.lock();
				pipeline->myPipelineMap.at(key) = handle;
				sync.created.notify_all();
			}).handle};
}

template <GraphicsApi G>
std::optional<GraphicsPipelineVariant> Pipeline<G>::Binding::FindGraphicsPipelineStandIn(GraphicsPipelineVariant variant)
{
	ENSURE(myBindPoint == PipelineBindPoint::kGraphics);
	auto& pipeline = *myPipeline;
	std::vector<uint16_t> specializations;
	{
		std::unique_lock lock(pipeline.myPipelineMapSync->mutex);
		specializations = pipeline.myGraphicsSpecializations;
	}
	// the generic one too, whether or not it was asked for by name
	if (std::ranges::find(specializations, uint16_t{0}) == specializations.end())
		specializations.push_back(0);
	std::optional<GraphicsPipelineVariant> best;
	int bestMissing = std::numeric_limits<int>::max();
	for (auto it = specializations.rbegin(); it != specializations.rend(); ++it)
	{
		if (*it == variant.specialization)
			continue;
		// (what it leaves out that the variant has: its specialization's bits the variant's hasn't)
		int missing = std::popcount(static_cast<uint16_t>(*it & ~variant.specialization));
		if (missing >= bestMissing)
			continue;
		auto candidate = variant;
		candidate.specialization = *it;
		auto key = InternalCalculateHashKey(candidate);
		std::unique_lock lock(pipeline.myPipelineMapSync->mutex);
		if (auto found = pipeline.myPipelineMap.find(key); found != pipeline.myPipelineMap.end() && found->second != nullptr)
		{
			best = candidate;
			bestMissing = missing;
		}
	}
	return best;
}

template <GraphicsApi G>
std::vector<core::TaskCreateInfo<void>> Pipeline<G>::Binding::RequestComputePipelines(std::span<const ComputePipelineVariant> variants)
{
	ZoneScopedN("Pipeline::RequestComputePipelines");

	ENSURE(myBindPoint == PipelineBindPoint::kCompute);
	auto* pipeline = myPipeline;
	PipelineLayoutHandle<G> layout = InternalLayout();

	std::vector<core::TaskCreateInfo<void>> tasks;
	auto& sync = *pipeline->myPipelineMapSync;
	for (const auto& variant : variants)
	{
		ENSUREF(
			variant.entryPoint < myComputeState.shaderStages.size(),
			"the layout has no compute entry point {} (it has {})",
			variant.entryPoint,
			myComputeState.shaderStages.size());
		auto key = InternalCalculateHashKey({}, variant);
		{
			std::unique_lock lock(sync.mutex);
			if (auto [it, inserted] = pipeline->myPipelineMap.try_emplace(key, PipelineHandle<G>{}); !inserted)
				continue; // created, or being created
			sync.requested.insert(key);
		}
		// its entry point's stage as it is now (the module and name are the layout's, which outlives the task), unless a
		// binding that needed it came first
		tasks.push_back(core::CreateTask(
			[pipeline, key, variant, stage = myComputeState.shaderStages[variant.entryPoint], layout]
			{
				auto& sync = *pipeline->myPipelineMapSync;
				std::unique_lock lock(sync.mutex);
				if (sync.requested.erase(key) == 0)
					return;
				lock.unlock();
				auto handle = pipeline->InternalCreateComputePipeline(key, variant, stage, layout);
				lock.lock();
				pipeline->myPipelineMap.at(key) = handle;
				sync.created.notify_all();
			}));
	}
	return tasks;
}

template <GraphicsApi G>
uint32_t Pipeline<G>::Binding::GetComputeEntryPointCount() const noexcept
{
	return static_cast<uint32_t>(myComputeState.shaderStages.size());
}

template <GraphicsApi G>
PipelineHandle<G> Pipeline<G>::Binding::BindPipelineAuto(CommandBufferHandle<G> cmd, GraphicsPipelineVariant variant)
{
	auto handle = InternalGetPipeline(variant);

	myPipeline->BindPipeline(cmd, myBindPoint, handle);

	return handle;
}

template <GraphicsApi G>
PipelineHandle<G> Pipeline<G>::Binding::BindPipelineAuto(CommandBufferHandle<G> cmd, ComputePipelineVariant variant)
{
	ENSURE(myBindPoint == PipelineBindPoint::kCompute);
	auto handle = InternalGetPipeline({}, variant);

	myPipeline->BindPipeline(cmd, myBindPoint, handle);

	return handle;
}

template <GraphicsApi G>
const ComputeLaunchParameters& Pipeline<G>::Binding::GetComputeLaunchParameters(ComputePipelineVariant variant) const
{
	ENSURE(myBindPoint == PipelineBindPoint::kCompute && variant.entryPoint < myComputeState.launchParameters.size());
	return myComputeState.launchParameters[variant.entryPoint];
}

template <GraphicsApi G>
void Pipeline<G>::Binding::BindDescriptorSetAuto(CommandBufferHandle<G> cmd, uint32_t set, std::optional<uint32_t> bufferOffset)
{
	ZoneScopedN("Pipeline::BindDescriptorSetAuto");

	ENSUREF(
		myGeneration == myPipeline->myLayoutGeneration->load(std::memory_order_acquire),
		"the pipeline's layouts changed since the binding bound its layout: bind it again");
	auto setIt = std::ranges::find(mySets, set, [](const auto& entry) { return entry.first; });
	ENSUREF(setIt != mySets.end(), "the bound layout has no set {}", set);
	auto& [mutex, setState, bindingsMap, bindingsData, setTemplate, setOptionalArrayList] = *setIt->second;

	if (setOptionalArrayList)
	{
		// a set whose values didn't change since its last bind (nearly every bind's: they are set before a frame records)
		// is bound under its shared lock alone. an upgrade lock is one thread's at a time and holds new readers back,
		// which the recorders binding the same sets at once all waited for
		if (std::atomic_ref(setState).load(std::memory_order_acquire) != DescriptorSetStatus::kDirty) [[likely]]
		{
			mutex.lock_shared();
		}
		else
		{
			mutex.lock_upgrade();

			auto dirtyState = DescriptorSetStatus::kDirty;
			if (std::atomic_ref(setState).compare_exchange_strong(dirtyState, DescriptorSetStatus::kReady, std::memory_order_acq_rel))
			{
				mutex.unlock_upgrade_and_lock();

				myPipeline->InternalUpdateDescriptorSet(
					InternalLayout().GetDescriptorSetLayout(set), bindingsData, setTemplate, setOptionalArrayList.value());

				mutex.unlock_and_lock_shared();
			}
			else
			{
				// (another binding wrote it meanwhile)
				mutex.unlock_upgrade_and_lock_shared();
			}
		}

		auto& setArrayList = setOptionalArrayList.value();
		ENSURE(!setArrayList.empty());
		auto& [setArray, setIndex] = setArrayList.front();
		auto handle = setArray[setIndex];

		myPipeline->BindDescriptorSet(cmd, handle, myBindPoint, myLayout, set, bufferOffset);
	}
	else // push descriptors (core in vulkan 1.4; the Metal backend's are a dispatch's own argument buffer)
	{
		mutex.lock_shared();

		InternalPushDescriptorSet(cmd, myLayout, bindingsData, setTemplate);
	}

	mutex.unlock_shared();
}

// the pipeline's layouts, by handle and by name, and their sets' states

template <GraphicsApi G>
const PipelineLayout<G>& Pipeline<G>::InternalLayout(PipelineLayoutHandle<G> layout) const
{
	auto layoutIt = myPipelineLayouts.find(layout);
	ENSUREF(layoutIt != myPipelineLayouts.end(), "not a layout of the pipeline's (one replaced? see ReplaceLayout)");
	return *layoutIt;
}

template <GraphicsApi G>
PipelineBindPoint Pipeline<G>::InternalBindPoint(const PipelineLayout<G>& layout)
{
	bool graphics = std::ranges::any_of(
		layout.GetShaderModules(), [](const auto& shader) { return Any(std::get<1>(shader.GetEntryPoint()) & ShaderStage::kAllGraphics); });
	return graphics ? PipelineBindPoint::kGraphics : PipelineBindPoint::kCompute;
}

template <GraphicsApi G>
DescriptorSetState<G>& Pipeline<G>::InternalDescriptorSetState(const DescriptorSetLayout<G>& setLayout)
{
	auto stateIt = myDescriptorMap.find(static_cast<DescriptorSetLayoutHandle<G>>(setLayout));
	ENSUREF(stateIt != myDescriptorMap.end(), "not a set layout of one of the pipeline's layouts");
	return *stateIt->second;
}

template <GraphicsApi G>
PipelineLayoutHandle<G> Pipeline<G>::CreateLayout(std::string_view name, const ShaderSet& shaderSet, std::span<const uint32_t> pushDescriptorSets)
{
	ENSUREF(!myLayoutNames.contains(std::string(name)), "pipeline layout {} exists", name);

	const auto& [layoutIt, wasInserted] = myPipelineLayouts.emplace(
		PipelineLayout<G>(
			PipelineLayoutCreateDesc<G>{
				SuperType::CreateDeviceObjectCreateDesc(name),
			},
			shaderSet,
			pushDescriptorSets));

	auto handle = static_cast<PipelineLayoutHandle<G>>(*layoutIt);
	InternalPrepareDescriptorSets(*layoutIt);
	myLayoutNames.emplace(std::string(name), handle);
	InternalNoteLayoutShaders(name, shaderSet);
	InternalUpdateCacheVersion();
	myLayoutGeneration->fetch_add(1, std::memory_order_acq_rel);
	return handle;
}

template <GraphicsApi G>
void Pipeline<G>::InternalNoteLayoutShaders(std::string_view name, const ShaderSet& shaderSet)
{
	// the layout's: its shaders' code and entry points' names, and the code of their specializations
	uint64_t hash = 0;
	for (const auto& [code, entryPoint] : shaderSet.shaders)
	{
		hash = XXH3_64bits_withSeed(code.data(), code.size(), hash);
		const auto& entryName = std::get<0>(entryPoint);
		hash = XXH3_64bits_withSeed(entryName.data(), entryName.size(), hash);
	}
	for (const auto& specialization : shaderSet.specializations)
		hash = XXH3_64bits_withSeed(specialization.code.data(), specialization.code.size(), hash);
	auto noted = std::ranges::find(myLayoutShaderHashes, name, [](const auto& entry) { return std::string_view(entry.first); });
	if (noted != myLayoutShaderHashes.end())
		noted->second = hash;
	else
		myLayoutShaderHashes.emplace_back(std::string(name), hash);
}

template <GraphicsApi G>
void Pipeline<G>::InternalUpdateCacheVersion()
{
	// every layout's together, whatever order they were made in
	auto sorted = myLayoutShaderHashes;
	std::ranges::sort(sorted);
	uint64_t version = 0;
	for (const auto& [layoutName, layoutHash] : sorted)
	{
		version = XXH3_64bits_withSeed(layoutName.data(), layoutName.size(), version);
		version = XXH3_64bits_withSeed(&layoutHash, sizeof(layoutHash), version);
	}
	InternalSetCacheVersion(std::format("{:016x}", version));
}

template <GraphicsApi G>
bool Pipeline<G>::ReplaceShaders(std::span<const std::pair<std::string, ShaderSet>> layouts)
{
	{
		std::scoped_lock lock(myPipelineMapSync->mutex);
		if (std::ranges::any_of(myPipelineMap, [](const auto& entry) { return entry.second == PipelineHandle<G>{}; }))
			return false;
		InternalDestroyPipelines();
	}
	for (const auto& [name, shaderSet] : layouts)
	{
		auto handle = GetLayoutHandle(name);
		auto layoutIt = myPipelineLayouts.find(handle);
		ENSURE(layoutIt != myPipelineLayouts.end());
		// (the set's elements are hashed and compared by the layout's handle, which this keeps)
		const_cast<PipelineLayout<G>&>(*layoutIt).ReplaceShaders(shaderSet);
		InternalNoteLayoutShaders(name, shaderSet);
	}
	InternalUpdateCacheVersion();
	// (a binding's stages name the old modules: its next bind of the layout makes them again)
	myLayoutGeneration->fetch_add(1, std::memory_order_acq_rel);
	return true;
}

template <GraphicsApi G>
bool Pipeline<G>::ReplaceLayout(std::string_view name, const ShaderSet& shaderSet, std::span<const uint32_t> pushDescriptorSets)
{
	{
		std::scoped_lock lock(myPipelineMapSync->mutex);
		if (std::ranges::any_of(myPipelineMap, [](const auto& entry) { return entry.second == PipelineHandle<G>{}; }))
			return false;
		InternalDestroyPipelines();
	}
	auto oldHandle = GetLayoutHandle(name);
	auto [newLayoutIt, inserted] = myPipelineLayouts.emplace(
		PipelineLayout<G>(PipelineLayoutCreateDesc<G>{SuperType::CreateDeviceObjectCreateDesc(name)}, shaderSet, pushDescriptorSets));
	ENSURE(inserted);
	auto newHandle = static_cast<PipelineLayoutHandle<G>>(*newLayoutIt);
	InternalPrepareDescriptorSets(*newLayoutIt);

	auto oldLayoutIt = myPipelineLayouts.find(oldHandle);
	ENSURE(oldLayoutIt != myPipelineLayouts.end());
	const auto& newSetLayouts = myPipelineLayouts.find(newHandle)->GetDescriptorSetLayouts();
	for (const auto& [set, oldSetLayout] : oldLayoutIt->GetDescriptorSetLayouts())
	{
		auto oldStateIt = myDescriptorMap.find(static_cast<DescriptorSetLayoutHandle<G>>(oldSetLayout));
		ENSURE(oldStateIt != myDescriptorMap.end());
		auto newSetIt = newSetLayouts.find(set);
		if (newSetIt != newSetLayouts.end())
		{
			const auto& newSetLayout = newSetIt->second;
			const auto& newBindings = newSetLayout.GetShaderVariableBindings();
			const auto& [oldMutex, oldStatus, oldBindingsMap, oldBindingsData, oldTemplate, oldArrays] = *oldStateIt->second;
			// each shader variable's values set into the old set, by its binding in the new one (sorted by it, as the
			// state's offsets go)
			std::flat_map<uint32_t, std::pair<BindingValue<G>, BindingsData<G>>> carried;
			for (const auto& [nameHash, oldBinding] : oldSetLayout.GetShaderVariableBindings())
			{
				const auto& [oldIndex, oldType, oldCount] = oldBinding;
				auto valueIt = oldBindingsMap.find(oldIndex);
				auto newBindingIt = newBindings.find(nameHash);
				if (valueIt == oldBindingsMap.end() || newBindingIt == newBindings.end())
					continue;
				const auto& [newIndex, newType, newCount] = newBindingIt->second;
				if (newType != oldType || newCount < oldCount)
					continue;
				const auto& [offset, count, type, ranges] = valueIt->second;
				auto first = oldBindingsData.begin() + offset;
				carried.emplace(newIndex, std::make_pair(BindingValue<G>{0U, count, type, ranges}, BindingsData<G>(first, first + count)));
			}
			auto& [mutex, setState, bindingsMap, bindingsData, setTemplate, setOptionalArrayList] = InternalDescriptorSetState(newSetLayout);
			auto lock = std::lock_guard(mutex);
			ENSURE(bindingsMap.empty());
			for (auto&& [index, entry] : carried)
			{
				auto& [value, data] = entry;
				std::get<0>(value) = static_cast<uint32_t>(bindingsData.size());
				bindingsMap.emplace(index, std::move(value));
				bindingsData.insert(bindingsData.end(), std::make_move_iterator(data.begin()), std::make_move_iterator(data.end()));
			}
			if (!bindingsMap.empty())
			{
				std::atomic_ref(setState).store(DescriptorSetStatus::kDirty, std::memory_order_release);
				InternalUpdateDescriptorSetTemplate(bindingsMap, setTemplate);
			}
		}
		// (the gpu idle: its sets go back to the pool)
		myDescriptorMap.erase(oldStateIt);
	}
	myPipelineLayouts.erase(oldLayoutIt);
	myLayoutNames[std::string(name)] = newHandle;
	InternalNoteLayoutShaders(name, shaderSet);
	InternalUpdateCacheVersion();
	// (a binding's layout may be the one gone, its sets' states with it: its next bind finds what there is)
	myLayoutGeneration->fetch_add(1, std::memory_order_acq_rel);
	return true;
}

template <GraphicsApi G>
PipelineLayoutHandle<G> Pipeline<G>::GetLayoutHandle(std::string_view name) const
{
	auto nameIt = myLayoutNames.find(std::string(name));
	ENSUREF(nameIt != myLayoutNames.end(), "no pipeline layout {}", name);
	return nameIt->second;
}

template <GraphicsApi G>
void Pipeline<G>::Swap(Pipeline& rhs) noexcept
{
	DeviceObject<Pipeline<G>>::Swap(rhs);
	std::swap(myDescriptorMap, rhs.myDescriptorMap);
	std::swap(myDescriptorPool, rhs.myDescriptorPool);
	std::swap(myDescriptorPoolMutex, rhs.myDescriptorPoolMutex);
	std::swap(myPipelineMap, rhs.myPipelineMap);
	std::swap(myPipelineMapSync, rhs.myPipelineMapSync);
	std::swap(myGraphicsSpecializations, rhs.myGraphicsSpecializations);
	std::swap(myCache, rhs.myCache);
	std::swap(myBinaryStore, rhs.myBinaryStore);
	std::swap(myLayoutShaderHashes, rhs.myLayoutShaderHashes);
	std::swap(myCacheVersion, rhs.myCacheVersion);
	std::swap(myPipelineLayouts, rhs.myPipelineLayouts);
	std::swap(myLayoutNames, rhs.myLayoutNames);
	std::swap(myLayoutGeneration, rhs.myLayoutGeneration);
}

template <GraphicsApi G>
Pipeline<G>::Pipeline(Pipeline&& other) noexcept
{
	Swap(other);
}

template <GraphicsApi G>
Pipeline<G>& Pipeline<G>::operator=(Pipeline&& other) noexcept
{
	Swap(other);
	return *this;
}

// the descriptor sets' state: the same for every backend, which updates, pushes and binds them (InternalUpdateDescriptorSet,
// InternalPushDescriptorSet, BindDescriptorSet)

template <GraphicsApi G>
void Pipeline<G>::InvalidateDescriptorSets()
{
	for (auto& [setLayout, state] : myDescriptorMap)
	{
		auto& [mutex, setState, bindingsMap, bindingsData, setTemplate, setOptionalArrayList] = *state;
		auto lock = std::lock_guard(mutex);
		std::atomic_ref(setState).store(DescriptorSetStatus::kDirty, std::memory_order_release);
	}
}

template <GraphicsApi G>
std::shared_ptr<void> Pipeline<G>::TakeDescriptorSets(PipelineLayoutHandle<G> layout, uint32_t set)
{
	auto& [mutex, setState, bindingsMap, bindingsData, setTemplate, setOptionalArrayList] =
		InternalDescriptorSetState(InternalLayout(layout).GetDescriptorSetLayout(set));
	auto lock = std::lock_guard(mutex);
	if (!setOptionalArrayList || setOptionalArrayList->empty())
		return {};
	auto taken = std::make_shared<DescriptorSetArrayList<G>>(std::exchange(*setOptionalArrayList, {}));
	std::atomic_ref(setState).store(DescriptorSetStatus::kDirty, std::memory_order_release);
	return taken;
}

namespace pipeline
{

template <typename T>
[[nodiscard]] bool SameBindingValue(const T& lhs, const T& rhs) noexcept // handles, inline uniform blocks, a backend's comparable structs
{
	return lhs == rhs;
}

// the stored form of a descriptor value: neutral bindings become the backend's structs (its ToBackendBinding),
// everything else is stored as is
template <typename T>
[[nodiscard]] decltype(auto) ToBindingValue(T&& value) noexcept
{
	if constexpr (requires { ToBackendBinding(value); })
		return ToBackendBinding(value);
	else
		return std::forward<T>(value);
}

template <typename T>
[[nodiscard]] std::vector<std::remove_cvref_t<decltype(ToBindingValue(std::declval<const T&>()))>> ToBindingValues(
	const std::vector<T>& values)
{
	std::vector<std::remove_cvref_t<decltype(ToBindingValue(std::declval<const T&>()))>> result;
	result.reserve(values.size());
	for (const auto& value : values)
		result.push_back(ToBindingValue(value));
	return result;
}

// used to skip redundant descriptor updates: every update marks the descriptor set dirty, and binding a dirty set
// consumes a fresh descriptor set from the pool
template <GraphicsApi G, typename T>
[[nodiscard]] bool SameBinding(const BindingVariant<G>& existing, const T& data) noexcept
{
	const auto* current = std::get_if<std::remove_cvref_t<T>>(&existing);
	return current != nullptr && SameBindingValue(*current, data);
}

} // namespace pipeline

template <GraphicsApi G>
template <typename T>
void Pipeline<G>::SetDescriptorData(
	uint64_t shaderVariableNameHash, const DescriptorSetLayout<G>& layout, T&& data)
{
	const auto& [binding, descriptorType, descriptorCount] =
		layout.GetShaderVariableBinding(shaderVariableNameHash);
	auto& [mutex, setState, bindingsMap, bindingsData, setTemplate, setOptionalArrayList] = InternalDescriptorSetState(layout);

	auto lock = std::lock_guard(mutex);

	auto [bindingIt, emplaceResult] =
		bindingsMap.emplace(binding, std::make_tuple(0, 0, descriptorType, core::RangeSet<uint32_t>{}));

	ENSURE(bindingIt != bindingsMap.end());

	auto& [offset, count, type, ranges] = bindingIt->second;

	if (emplaceResult)
	{
		ENSURE(count == 0);
		ENSURE(ranges.empty());

		count = 1;
		ranges.insert({0U, 1U});

		if (bindingIt == bindingsMap.begin())
			offset = 0;
		else
			offset = std::get<0>(std::prev(bindingIt)->second) +
					 std::get<1>(std::prev(bindingIt)->second);

		bindingsData.emplace(bindingsData.begin() + offset, std::forward<T>(data));

		// prefix sum offset
		for (auto it = std::next(bindingIt), prev = bindingIt; it != bindingsMap.end();
			 it++, prev++)
			std::get<0>(it->second) = std::get<0>(prev->second) + std::get<1>(prev->second);
	}
	else
	{
		ENSURE(count == 1);

		if (pipeline::SameBinding<G>(bindingsData[offset], data))
			return;

		std::get<std::remove_cvref_t<T>>(bindingsData[offset]) = std::forward<T>(data);
	}

	std::atomic_ref(setState).store(DescriptorSetStatus::kDirty, std::memory_order_release);

	InternalUpdateDescriptorSetTemplate(bindingsMap, setTemplate);
}

template <GraphicsApi G>
template <typename T>
void Pipeline<G>::SetDescriptorData(
	PipelineLayoutHandle<G> layout, std::string_view shaderVariableName, T&& data, uint32_t set)
{
	SetDescriptorData(
		XXH3_64bits(shaderVariableName.data(), shaderVariableName.size()),
		InternalLayout(layout).GetDescriptorSetLayout(set),
		pipeline::ToBindingValue(std::forward<T>(data)));
}

template <GraphicsApi G>
template <typename T>
void Pipeline<G>::SetDescriptorData(
	uint64_t shaderVariableNameHash,
	const DescriptorSetLayout<G>& layout,
	const std::vector<T>& data)
{
	const auto& [binding, descriptorType, descriptorCount] =
		layout.GetShaderVariableBinding(shaderVariableNameHash);
	auto& [mutex, setState, bindingsMap, bindingsData, setTemplate, setOptionalArrayList] = InternalDescriptorSetState(layout);

	ENSURE(data.size() <= descriptorCount);

	auto lock = std::lock_guard(mutex);

	auto [bindingIt, emplaceResult] =
		bindingsMap.emplace(binding, std::make_tuple(0, 0, descriptorType, core::RangeSet<uint32_t>{}));

	ENSURE(bindingIt != bindingsMap.end());

	auto& [offset, count, type, ranges] = bindingIt->second;

	if (emplaceResult)
	{
		ENSURE(count == 0);
		ENSURE(ranges.empty());

		count = data.size();
		ranges.insert({0U, count});

		if (bindingIt == bindingsMap.begin())
			offset = 0;
		else
			offset = std::get<0>(std::prev(bindingIt)->second) +
					 std::get<1>(std::prev(bindingIt)->second);

		bindingsData.insert(bindingsData.begin() + offset, data.begin(), data.end());

		// prefix sum offset
		for (auto it = std::next(bindingIt), prev = bindingIt; it != bindingsMap.end();
			 it++, prev++)
			std::get<0>(it->second) = std::get<0>(prev->second) + std::get<1>(prev->second);
	}
	else
	{
		ENSURE(count > 0);

		if (count == data.size())
		{
			if (std::equal(data.begin(), data.end(), bindingsData.begin() + offset,
					[](const T& value, const BindingVariant<G>& existing) { return pipeline::SameBinding<G>(existing, value); }))
				return;

			std::copy(data.begin(), data.end(), bindingsData.begin() + offset);
		}
		else
		{
			auto minCount = std::min(static_cast<uint32_t>(data.size()), count);

			std::copy(data.begin(), data.begin() + minCount, bindingsData.begin() + offset);

			if (count < data.size())
				bindingsData.insert(
					bindingsData.begin() + offset + minCount, data.begin() + minCount, data.end());
			else // must erase: bindingsData is packed, each binding's offset is the prefix sum of the counts before it
				bindingsData.erase(
					bindingsData.begin() + offset + minCount,
					bindingsData.begin() + offset + count);

			count = data.size();
			ranges.clear();
			ranges.insert({0U, count});

			// prefix sum offset
			for (auto it = std::next(bindingIt), prev = bindingIt; it != bindingsMap.end();
				 it++, prev++)
				std::get<0>(it->second) = std::get<0>(prev->second) + std::get<1>(prev->second);
		}
	}

	std::atomic_ref(setState).store(DescriptorSetStatus::kDirty, std::memory_order_release);

	InternalUpdateDescriptorSetTemplate(bindingsMap, setTemplate);
}

template <GraphicsApi G>
template <typename T>
void Pipeline<G>::SetDescriptorData(
	PipelineLayoutHandle<G> layout, std::string_view shaderVariableName, const std::vector<T>& data, uint32_t set)
{
	SetDescriptorData(
		XXH3_64bits(shaderVariableName.data(), shaderVariableName.size()),
		InternalLayout(layout).GetDescriptorSetLayout(set),
		pipeline::ToBindingValues(data));
}

template <GraphicsApi G>
template <typename T>
void Pipeline<G>::SetDescriptorData(
	uint64_t shaderVariableNameHash,
	const DescriptorSetLayout<G>& layout,
	T&& data,
	uint32_t index)
{
	const auto& [binding, descriptorType, descriptorCount] =
		layout.GetShaderVariableBinding(shaderVariableNameHash);
	auto& [mutex, setState, bindingsMap, bindingsData, setTemplate, setOptionalArrayList] = InternalDescriptorSetState(layout);

	auto lock = std::lock_guard(mutex);

	auto [bindingIt, emplaceResult] =
		bindingsMap.emplace(binding, std::make_tuple(0, 0, descriptorType, core::RangeSet<uint32_t>{}));

	ENSURE(bindingIt != bindingsMap.end());

	auto& [offset, count, type, ranges] = bindingIt->second;

	if (emplaceResult)
	{
		ENSURE(count == 0);
		ENSURE(ranges.empty());

		count = 1;
		ranges.insert({index, index + 1});

		if (bindingIt == bindingsMap.begin())
			offset = 0;
		else
			offset = std::get<0>(std::prev(bindingIt)->second) +
					 std::get<1>(std::prev(bindingIt)->second);

		bindingsData.emplace(bindingsData.begin() + offset, std::forward<T>(data));

		// prefix sum offset
		for (auto it = std::next(bindingIt), prev = bindingIt; it != bindingsMap.end();
			 it++, prev++)
			std::get<0>(it->second) = std::get<0>(prev->second) + std::get<1>(prev->second);
	}
	else
	{
		ENSURE(count > 0);

		// the binding's elements are stored in index order (the update template walks ranges in order): the element's
		// position is the number of elements in the ranges before it. a new index goes before the first range above it,
		// not at the end.
		auto rangeIt = ranges.begin();
		uint32_t indexOffset = 0;
		bool found = false;
		for (; rangeIt != ranges.end(); rangeIt++)
		{
			const auto& [low, high] = *rangeIt;

			if (index < low)
				break;

			if (index < high)
			{
				indexOffset += index - low;
				found = true;
				break;
			}

			indexOffset += high - low;
		}

		if (found)
		{
			if (pipeline::SameBinding<G>(bindingsData[offset + indexOffset], data))
				return;

			std::get<std::remove_cvref_t<T>>(bindingsData[offset + indexOffset]) = std::forward<T>(data);
		}
		else
		{
			bindingsData.emplace(
				bindingsData.begin() + offset + indexOffset, std::forward<T>(data));

			count++;
			ranges.insert({index, index + 1});

			// prefix sum offset
			for (auto it = std::next(bindingIt), prev = bindingIt; it != bindingsMap.end();
				 it++, prev++)
				std::get<0>(it->second) = std::get<0>(prev->second) + std::get<1>(prev->second);
		}
	}

	std::atomic_ref(setState).store(DescriptorSetStatus::kDirty, std::memory_order_release);

	InternalUpdateDescriptorSetTemplate(bindingsMap, setTemplate);
}

template <GraphicsApi G>
template <typename T>
void Pipeline<G>::SetDescriptorData(
	PipelineLayoutHandle<G> layout, std::string_view shaderVariableName, T&& data, uint32_t set, uint32_t index)
{
	SetDescriptorData(
		XXH3_64bits(shaderVariableName.data(), shaderVariableName.size()),
		InternalLayout(layout).GetDescriptorSetLayout(set),
		pipeline::ToBindingValue(std::forward<T>(data)),
		index);
}

} // namespace rhi
