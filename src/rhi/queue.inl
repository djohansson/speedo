namespace rhi
{

template <GraphicsApi G>
QueueHostSyncInfo<G>& QueueHostSyncInfo<G>::operator|=(QueueHostSyncInfo<G>&& other)
{
	fences.insert(
		fences.end(),
		std::make_move_iterator(other.fences.begin()),
		std::make_move_iterator(other.fences.end()));
	maxTimelineValue = std::max(maxTimelineValue, other.maxTimelineValue);
	
	return *this;
}

template <GraphicsApi G>
QueueHostSyncInfo<G> operator|(QueueHostSyncInfo<G>&& lhs, QueueHostSyncInfo<G>&& rhs)
{
	return std::forward<QueueHostSyncInfo<G>>(lhs |= std::forward<QueueHostSyncInfo<G>>(rhs));
}

template <GraphicsApi G>
QueuePresentInfo<G>& QueuePresentInfo<G>::operator|=(QueuePresentInfo<G>&& other)
{
	waitSemaphores.insert(
		waitSemaphores.end(),
		std::make_move_iterator(other.waitSemaphores.begin()),
		std::make_move_iterator(other.waitSemaphores.end()));
	swapchains.insert(
		swapchains.end(),
		std::make_move_iterator(other.swapchains.begin()),
		std::make_move_iterator(other.swapchains.end()));
	imageIndices.insert(
		imageIndices.end(),
		std::make_move_iterator(other.imageIndices.begin()),
		std::make_move_iterator(other.imageIndices.end()));
	results.insert(
		results.end(),
		std::make_move_iterator(other.results.begin()),
		std::make_move_iterator(other.results.end()));
	presentIds.insert(
		presentIds.end(),
		std::make_move_iterator(other.presentIds.begin()),
		std::make_move_iterator(other.presentIds.end()));
	
	return *this;
}

template <GraphicsApi G>
QueuePresentInfo<G> operator|(QueuePresentInfo<G>&& lhs, QueuePresentInfo<G>&& rhs)
{
	return std::forward<QueuePresentInfo<G>>(lhs |= std::forward<QueuePresentInfo<G>>(rhs));
}

template <GraphicsApi G>
void CommandPoolLease<G>::Return() noexcept
{
	if (myPool)
		std::exchange(myQueue, nullptr)->InternalReturnPool(std::move(myPool));
}

// the command pools: the same for every backend (which makes them, InternalCreatePool)

template <GraphicsApi G>
CommandPoolLease<G> Queue<G>::AcquirePool()
{
	ZoneScopedN("Queue::AcquirePool");

	std::unique_ptr<CommandPool<G>> pool;
	uint32_t index = 0;
	{
		std::scoped_lock lock(myPoolMutex);
		// the one handed back first, if the gpu is done with it (the timeline read where the last reading doesn't say)
		if (!myRetiredPools.empty())
		{
			auto& first = myRetiredPools.front();
			if (first.value > myCompletedValue)
				myCompletedValue = myTimeline.GetValue();
			if (first.value <= myCompletedValue)
			{
				pool = std::move(first.pool);
				myRetiredPools.pop_front();
			}
		}
		if (!pool)
			index = myPoolCount++;
		myLeasedPoolCount++;
	}
	if (pool)
		pool->Reset();
	else
		pool = InternalCreatePool(std::format("{} CommandPool {}", this->GetDesc().name, index));

	return CommandPoolLease<G>(*this, std::move(pool));
}

template <GraphicsApi G>
void Queue<G>::InternalReturnPool(std::unique_ptr<CommandPool<G>>&& pool) noexcept
{
	ENSUREF(
		pool->GetOutstandingCount() == 0,
		"a command pool handed back while {} of its command buffers are held: submit (or drop) them first",
		pool->GetOutstandingCount());

	// reusable once the timeline reaches what was submitted last: everything recorded from it was submitted by now
	std::scoped_lock lock(myPoolMutex);
	ENSURE(myLeasedPoolCount > 0);
	myLeasedPoolCount--;
	myRetiredPools.push_back(RetiredPool{.pool = std::move(pool), .value = GetSubmittedValue()});
}

template <GraphicsApi G>
void Queue<G>::InternalDestroyPools()
{
	std::scoped_lock lock(myPoolMutex);
	ENSUREF(myLeasedPoolCount == 0, "{} command pools are leased from a queue as it goes", myLeasedPoolCount);
	myRetiredPools.clear();
}

// the submits, the presents and the timeline callbacks: the same for every backend (which sends them, InternalSubmit and
// InternalPresent)

template <GraphicsApi G>
QueueDeviceSyncInfo<G> Queue<G>::AfterSubmitted(PipelineStage stages) const
{
	return QueueDeviceSyncInfo<G>{
		.waitSemaphores = {myTimeline}, .waitDstStageMasks = {stages}, .waitSemaphoreValues = {GetSubmittedValue()}};
}

template <GraphicsApi G>
bool Queue<G>::SubmitCallbacks(core::TaskExecutor& executor, uint64_t timelineValue) const
{
	ZoneScopedN("Queue::SubmitCallbacks");

	TimelineCallbackData callbackData;
	std::vector<TimelineCallbackData> waitingCallbacks;
	while (myTimelineCallbacks.try_dequeue(callbackData))
	{
		auto& [callbackVector, callbackTimelineValue] = callbackData;

		if (timelineValue <= callbackTimelineValue)
			waitingCallbacks.emplace_back(std::move(callbackData));
		else
			executor.Submit(std::span(callbackVector.data(), callbackVector.size()));
	}

	myTimelineCallbacks.enqueue_bulk(waitingCallbacks.data(), waitingCallbacks.size());

	return true;
}

template <GraphicsApi G>
uint64_t Queue<G>::Submit(QueueDeviceSyncInfo<G>&& syncInfo, std::vector<CommandBuffer<G>>&& commands)
{
	ZoneScopedN("Queue::Submit");

	// the commands ended and handed back to their pools (the caller's)
	QueueSubmitInfo<G> submitInfo{std::move(syncInfo), {}, 0};
	submitInfo.commandBuffers.reserve(commands.size());
	for (auto& command : commands)
	{
		ENSURE(!command.IsSecondary());
		submitInfo.commandBuffers.push_back(command.Release());
	}

	// the timeline's next value, signaled by the submit: taken and sent together under the lock, so that the values are
	// submitted in order
	std::scoped_lock lock(mySubmitMutex);
	const uint64_t value = mySubmittedValue.load(std::memory_order_relaxed) + 1;
	submitInfo.signalSemaphores.push_back(myTimeline);
	submitInfo.signalSemaphoreValues.push_back(value);
	submitInfo.timelineValue = value;
	// (the gpu scopes recorded into the commands are this submit's: collected once the timeline has reached it)
	if (myProfiler)
		myProfiler->Submitted(submitInfo.commandBuffers, value);
	myPendingSubmits.emplace_back(std::move(submitInfo));
	InternalSubmit();
	mySubmittedValue.store(value, std::memory_order_release);

	return value;
}

template <GraphicsApi G>
uint64_t Queue<G>::Submit(QueueDeviceSyncInfo<G>&& syncInfo, CommandBuffer<G>&& commands)
{
	std::vector<CommandBuffer<G>> list;
	list.push_back(std::move(commands));
	return Submit(std::move(syncInfo), std::move(list));
}

template <GraphicsApi G>
uint64_t Queue<G>::Submit(QueueDeviceSyncInfo<G>&& syncInfo)
{
	return Submit(std::move(syncInfo), std::vector<CommandBuffer<G>>{});
}

template <GraphicsApi G>
QueueHostSyncInfo<G> Queue<G>::Present(QueuePresentInfo<G>&& present, PresentResult* presentResult)
{
	std::scoped_lock lock(mySubmitMutex);
	myPendingPresent |= std::move(present);
	return InternalPresent(presentResult);
}

template <GraphicsApi G>
void Queue<G>::WaitIdle() const
{
	// (what other threads submit meanwhile waits for it)
	std::scoped_lock lock(mySubmitMutex);
	InternalWaitIdle();
}

// a gpu profiler's scope: the same for every backend

template <GraphicsApi G>
template <SourceLocationData Location>
typename GpuProfiler<G>::Scope Queue<G>::CreateGpuScope(CommandBufferHandle<G> cmd)
{
	return InternalGpuScope(cmd, Location);
}

template <GraphicsApi G>
typename GpuProfiler<G>::Scope Queue<G>::InternalGpuScope(CommandBufferHandle<G> cmd, const SourceLocationData& srcLoc)
{
	if (myProfiler)
		return myProfiler->Begin(cmd, srcLoc);

	return {};
}

} // namespace rhi
