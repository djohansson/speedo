// the Metal backend's gpu profiler: its first timestamp, the device's (the rest is every backend's,
// rhi/gpuprofiler.inl; the timestamps are Metal 4 counter heaps' entries, see querypool.cpp), and crash
// breadcrumbs: the passes' names on the encoders, which a failed command buffer's report prints (see command.cpp)
#include <rhi/metal/backend.h>

#include <rhi/crashreport.h>
#include <rhi/device.h>
#include <rhi/gpuprofiler.h>
#include <rhi/rhi.h>

#include <core/profiling.h>

#include <string_view>

namespace rhi
{

#if (SPEEDO_PROFILING_LEVEL > 0)

// the gpu's clock now, in the counter heaps' timestamps' units: their ticks in nanoseconds (QueryPool::Read; no command
// buffer needed)
template <>
uint64_t GpuProfiler<kMetal>::InternalFirstTimestamp(QueueHandle<kMetal> /*queue*/, CommandBufferHandle<kMetal> /*setup*/)
{
	auto* device = static_cast<MTL::Device*>(myPool.GetDevice());
	MTL::Timestamp cpu = 0;
	MTL::Timestamp gpu = 0;
	device->sampleTimestamps(&cpu, &gpu);
	return static_cast<uint64_t>(static_cast<double>(gpu) * 1e9 / static_cast<double>(device->queryTimestampFrequency()));
}

#endif

// a pass's name on the command buffer's encoders, which a failed command buffer's report prints (an encoder's label and
// debug signposts, see CommandBufferObject::BeginBreadcrumb); no report of the device's own yet (docs/backends-plan.md,
// step 10)
template <>
CrashBreadcrumb<kMetal>::CrashBreadcrumb(CommandBufferHandle<kMetal> cmd, std::string_view name)
	: myCmd(cmd)
{
	myCmd->BeginBreadcrumb(name);
	mySequence = 1;
}

template <>
void CrashBreadcrumb<kMetal>::End()
{
	if (mySequence == 0)
		return;
	myCmd->EndBreadcrumb();
	mySequence = 0;
}

} // namespace rhi

#include <rhi/gpuprofiler.inl>

template class rhi::GpuProfiler<kMetal>;
