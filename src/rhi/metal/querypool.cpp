// the Metal backend's query pools (Metal 4 step 5): of timestamps, a Metal 4 counter heap of the gpu's timestamps, an
// entry each query, written where the commands recorded before it are done (in an encoder or between them:
// CommandBufferObject::WriteTimestamp) and read back once its command buffer is done, in nanoseconds (the heap's ticks
// by the device's timestamp frequency: DeviceLimits::timestampPeriod 1); of acceleration structures' compacted sizes, a
// shared buffer of them, 8 bytes a query
#include <rhi/metal/backend.h>

#include <rhi/querypool.h>
#include <rhi/rhi.h>

#include <core/assert.h>

#include <algorithm>
#include <optional>
#include <span>
#include <utility>
#include <vector>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(QueryPool<kMetal>);
IMPLEMENT_DEVICEOBJECT_GETDEVICE(QueryPool<kMetal>);

template <>
QueryPool<kMetal>::QueryPool(CreateDescType&& desc)
	: DeviceObject<QueryPool<kMetal>>(std::forward<CreateDescType>(desc))
{
	const auto& poolDesc = GetDesc();
	ENSURE(poolDesc.count > 0);

	auto* device = static_cast<MTL::Device*>(GetDevice());
	auto* object = new metal::QueryPoolObject{};
	object->queries.resize(poolDesc.count);
	if (poolDesc.type == QueryType::kAccelerationStructureCompactedSize)
	{
		// 8 bytes a query, written by the compute encoder (CommandEncoder::WriteAccelerationStructureCompactedSize), read
		// once its command buffer is done
		object->sizes = device->newBuffer(
			uint64_t{poolDesc.count} * sizeof(uint64_t), MTL::ResourceStorageModeShared | MTL::ResourceHazardTrackingModeUntracked);
		ENSUREF(object->sizes != nullptr, "Failed to make a Metal buffer of {} compacted sizes", poolDesc.count);
		object->sizes->setLabel(NS::String::string(std::string(GetName()).c_str(), NS::UTF8StringEncoding));
		metal::MakeResident(device, object->sizes);
		myPool = object;
		return;
	}

	auto* descriptor = MTL4::CounterHeapDescriptor::alloc()->init();
	descriptor->setType(MTL4::CounterHeapTypeTimestamp);
	descriptor->setCount(poolDesc.count);
	NS::Error* error = nullptr;
	object->heap = device->newCounterHeap(descriptor, &error);
	descriptor->release();
	ENSUREF(
		object->heap != nullptr,
		"Failed to make a Metal 4 counter heap of {} timestamps: {}",
		poolDesc.count,
		error != nullptr ? error->localizedDescription()->utf8String() : "(no error)");
	object->heap->setLabel(NS::String::string(std::string(GetName()).c_str(), NS::UTF8StringEncoding));
	const auto frequency = device->queryTimestampFrequency();
	ENSUREF(frequency > 0, "the Metal device reports no timestamp frequency");
	object->nanosecondsPerTick = 1e9 / static_cast<double>(frequency);
	myPool = object;
}

template <>
void QueryPool<kMetal>::Swap(QueryPool& rhs) noexcept
{
	DeviceObject<QueryPool<kMetal>>::Swap(rhs);
	std::swap(myPool, rhs.myPool);
}

template <>
QueryPool<kMetal>::QueryPool(QueryPool&& other) noexcept
{
	Swap(other);
}

template <>
QueryPool<kMetal>::~QueryPool()
{
	if (!IsValid() || myPool == nullptr)
		return;
	if (myPool->heap != nullptr)
		myPool->heap->release();
	if (myPool->sizes != nullptr)
	{
		metal::EndResident(myPool->sizes->device(), myPool->sizes);
		myPool->sizes->release();
	}
	delete myPool; //NOLINT(cppcoreguidelines-owning-memory)
}

template <>
QueryPool<kMetal>& QueryPool<kMetal>::operator=(QueryPool&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
void QueryPool<kMetal>::Reset(uint32_t first, uint32_t count) const
{
	std::scoped_lock lock{myPool->mutex};
	ENSURE(uint64_t{first} + count <= myPool->queries.size());
	for (uint32_t queryIt = first; queryIt < first + count; queryIt++)
		myPool->queries[queryIt].reset();
}

template <>
void QueryPool<kMetal>::Reset(CommandBufferHandle<kMetal> /*cmd*/, uint32_t first, uint32_t count) const
{
	// the queries are the host's (an entry needs no reset before it is written again)
	Reset(first, count);
}

template <>
void QueryPool<kMetal>::WriteTimestamp(CommandBufferHandle<kMetal> cmd, uint32_t index, PipelineStage /*stage*/) const
{
	std::scoped_lock lock{myPool->mutex};
	ENSUREF(myPool->heap != nullptr, "a timestamp written to a query pool of compacted sizes");
	myPool->queries.at(index) = cmd->Root().completion;
	cmd->WriteTimestamp(myPool->heap, index);
}

template <>
void QueryPool<kMetal>::Read(uint32_t first, std::span<std::optional<uint64_t>> timestamps) const
{
	std::scoped_lock lock{myPool->mutex};
	ENSURE(first + timestamps.size() <= myPool->queries.size());

	// those done (their command buffer's commands done), and the range of them in the heap
	uint32_t low = ~0U;
	uint32_t high = 0;
	for (uint32_t queryIt = 0; queryIt < timestamps.size(); queryIt++)
	{
		const auto& query = myPool->queries[first + queryIt];
		timestamps[queryIt].reset();
		if (query == nullptr || !query->done.load(std::memory_order_acquire))
			continue;
		if (myPool->sizes != nullptr)
		{
			timestamps[queryIt] = static_cast<const uint64_t*>(myPool->sizes->contents())[first + queryIt];
			continue;
		}
		timestamps[queryIt] = 0;
		low = std::min(low, first + queryIt);
		high = std::max(high, first + queryIt);
	}
	if (myPool->heap == nullptr || low > high)
		return;

	// resolved on the cpu: the heap's entries as the gpu's ticks, in nanoseconds
	NS::AutoreleasePool* pool = NS::AutoreleasePool::alloc()->init();
	NS::Data* data = myPool->heap->resolveCounterRange(NS::Range::Make(low, high - low + 1));
	ENSUREF(data != nullptr, "Failed to resolve a Metal 4 counter heap's timestamps {} to {}", low, high);
	ENSURE(data->length() >= (high - low + 1) * sizeof(MTL4::TimestampHeapEntry));
	const auto* entries = static_cast<const MTL4::TimestampHeapEntry*>(data->bytes());
	for (uint32_t queryIt = 0; queryIt < timestamps.size(); queryIt++)
		if (timestamps[queryIt])
			timestamps[queryIt] = static_cast<uint64_t>(
				static_cast<double>(entries[first + queryIt - low].timestamp) * myPool->nanosecondsPerTick);
	pool->release();
}

} // namespace rhi
