// the D3D12 backend's crash reports (docs/backends-plan.md, step 6): DRED, D3D12's device removed extended data, on before
// the device is made (SPEEDO_D3D12_DRED=0 off): its automatic breadcrumbs (each command list's operations, and how far
// the gpu got through them), their contexts (the passes' names, CrashBreadcrumb's events) and the page faults' allocations.
// a call that finds the device removed (a present's, a list's close, ...: d3d12::Check) reads them into the report
// (rhi/crashreport.h's CrashFatal): the lists the gpu hadn't finished, each with its operations around the last it
// finished and the passes they were in, and where it faulted, which allocation was there or had been
#include <rhi/d3d12/backend.h>

#include <rhi/crashreport.h>

#include <core/assert.h>
#include <core/utils.h>

#include <algorithm>
#include <array>
#include <atomic>
#include <mutex>
#include <vector>
#include <cstdlib>
#include <format>
#include <print>
#include <string>
#include <string_view>

namespace rhi::d3d12
{

namespace crashreport
{

std::atomic<ID3D12Device*> gDevice = nullptr;

// the breadcrumbs' markers (CrashBreadcrumb, see BeginCrashMarker): per slot, the cpu's record of a breadcrumb (its
// sequence number, name and queue), and the gpu's begin and end of it, the low 32 bits of its sequence number, written by
// WriteBufferImmediate into a buffer in the host's memory that the host reads after the device is lost (DRED names no
// pass: its contexts are recorded for none of the lists' events). a buffer per queue type, the direct's and the
// compute's: a buffer has one writer at a time across queues (the debug layer's error 1047). a ring as long as many
// frames' breadcrumbs, so that the gpu is long done with a slot when it comes round again
constexpr uint32_t kSlotCount = 8192;
constexpr uint32_t kRingCount = 2; // the direct queue's, the compute queue's
struct Slot
{
	std::atomic_uint64_t sequence{0}; // 0: never used
	uint32_t name = 0;
	uint32_t ring = 0;
};
std::array<Slot, kSlotCount> gSlots;
std::atomic_uint64_t gNextSequence{2}; // (1: CrashBreadcrumb's event without a marker, see BeginCrashMarker)
std::array<ID3D12Resource*, kRingCount> gMarkerBuffers{};
std::array<volatile uint32_t*, kRingCount> gMarkers{};
std::array<D3D12_GPU_VIRTUAL_ADDRESS, kRingCount> gMarkerAddresses{};

uint32_t RingOf(D3D12_COMMAND_LIST_TYPE type)
{
	return type == D3D12_COMMAND_LIST_TYPE_COMPUTE ? 1 : 0;
}

// the breadcrumbs' names, interned
std::mutex gNameMutex;
core::UnorderedMap<std::string, uint32_t> gNameIds;
std::vector<std::string> gNames;

uint32_t InternName(std::string_view name)
{
	std::scoped_lock lock(gNameMutex);
	auto [nameIt, inserted] = gNameIds.try_emplace(std::string(name), static_cast<uint32_t>(gNames.size()));
	if (inserted)
		gNames.emplace_back(name);
	return nameIt->second;
}

std::string NameOf(uint32_t nameId)
{
	std::scoped_lock lock(gNameMutex);
	return nameId < gNames.size() ? gNames[nameId] : std::string("?");
}

void DestroyMarkers()
{
	for (uint32_t ringIt = 0; ringIt < kRingCount; ringIt++)
	{
		gMarkers[ringIt] = nullptr;
		gMarkerAddresses[ringIt] = 0;
		if (gMarkerBuffers[ringIt] != nullptr)
			gMarkerBuffers[ringIt]->Release();
		gMarkerBuffers[ringIt] = nullptr;
	}
}

// the marker rings, in the host's memory (a custom heap's: write back, the system's pool), kept mapped; none at all
// where one can't be made
void CreateMarkers(ID3D12Device* device)
{
	const D3D12_HEAP_PROPERTIES heap{
		.Type = D3D12_HEAP_TYPE_CUSTOM,
		.CPUPageProperty = D3D12_CPU_PAGE_PROPERTY_WRITE_BACK,
		.MemoryPoolPreference = D3D12_MEMORY_POOL_L0,
		.CreationNodeMask = 0,
		.VisibleNodeMask = 0};
	const D3D12_RESOURCE_DESC desc{
		.Dimension = D3D12_RESOURCE_DIMENSION_BUFFER,
		.Alignment = 0,
		.Width = sizeof(uint32_t) * 2 * kSlotCount,
		.Height = 1,
		.DepthOrArraySize = 1,
		.MipLevels = 1,
		.Format = DXGI_FORMAT_UNKNOWN,
		.SampleDesc = {.Count = 1, .Quality = 0},
		.Layout = D3D12_TEXTURE_LAYOUT_ROW_MAJOR,
		.Flags = D3D12_RESOURCE_FLAG_NONE};
	for (uint32_t ringIt = 0; ringIt < kRingCount; ringIt++)
	{
		void* data = nullptr;
		const D3D12_RANGE none{.Begin = 0, .End = 0};
		if (FAILED(device->CreateCommittedResource(&heap, D3D12_HEAP_FLAG_NONE, &desc, D3D12_RESOURCE_STATE_COMMON, nullptr, IID_PPV_ARGS(&gMarkerBuffers[ringIt]))) ||
			FAILED(gMarkerBuffers[ringIt]->Map(0, &none, &data)))
		{
			std::println(stderr, "D3D12: no breadcrumb markers (crash reports will name no pass)");
			DestroyMarkers();
			return;
		}
		gMarkerBuffers[ringIt]->SetName(ringIt == 0 ? L"Crash Breadcrumbs (direct)" : L"Crash Breadcrumbs (compute)");
		gMarkers[ringIt] = static_cast<volatile uint32_t*>(data);
		for (uint32_t markerIt = 0; markerIt < 2 * kSlotCount; markerIt++)
			gMarkers[ringIt][markerIt] = 0;
		gMarkerAddresses[ringIt] = gMarkerBuffers[ringIt]->GetGPUVirtualAddress();
	}
}

// the breadcrumbs the gpu began and hadn't ended, and the last it ended before the first of them, by sequence
std::string ReportMarkers()
{
	if (gMarkers[0] == nullptr)
		return "markers: none\n";
	struct Crumb
	{
		uint64_t sequence;
		uint32_t name;
		uint32_t ring;
		bool began;
		bool ended;
	};
	std::vector<Crumb> crumbs;
	for (uint32_t slotIt = 0; slotIt < kSlotCount; slotIt++)
	{
		const auto& slot = gSlots[slotIt];
		auto sequence = slot.sequence.load(std::memory_order_acquire);
		if (sequence == 0)
			continue;
		auto value = static_cast<uint32_t>(sequence);
		const auto* markers = gMarkers[slot.ring];
		crumbs.push_back(
			{.sequence = sequence,
			 .name = slot.name,
			 .ring = slot.ring,
			 .began = markers[static_cast<size_t>(slotIt) * 2] == value,
			 .ended = markers[(static_cast<size_t>(slotIt) * 2) + 1] == value});
	}
	std::ranges::sort(crumbs, {}, &Crumb::sequence);
	std::string report;
	constexpr size_t kEndedShown = 6;
	auto queueOf = [](const Crumb& crumb) { return crumb.ring == 0 ? "direct" : "compute"; };
	auto firstInFlight = std::ranges::find_if(crumbs, [](const Crumb& crumb) { return crumb.began && !crumb.ended; });
	if (firstInFlight == crumbs.end())
		return "markers: no breadcrumb in flight\n";
	std::vector<const Crumb*> ended;
	for (auto it = crumbs.begin(); it != firstInFlight; ++it)
		if (it->ended)
			ended.push_back(&*it);
	report += "markers: the last ended before the first in flight\n";
	for (size_t endedIt = ended.size() > kEndedShown ? ended.size() - kEndedShown : 0; endedIt < ended.size(); endedIt++)
		report += std::format("  ended     {} {} ({})\n", ended[endedIt]->sequence, NameOf(ended[endedIt]->name), queueOf(*ended[endedIt]));
	report += "markers: in flight (begun, not ended)\n";
	for (const auto& crumb : crumbs)
		if (crumb.began && !crumb.ended)
			report += std::format("  in flight {} {} ({})\n", crumb.sequence, NameOf(crumb.name), queueOf(crumb));
	return report;
}

std::string_view OpName(D3D12_AUTO_BREADCRUMB_OP op)
{
	switch (op)
	{
#define SPEEDO_D3D12_OP(name) \
	case D3D12_AUTO_BREADCRUMB_OP_##name: return #name;
		SPEEDO_D3D12_OP(SETMARKER)
		SPEEDO_D3D12_OP(BEGINEVENT)
		SPEEDO_D3D12_OP(ENDEVENT)
		SPEEDO_D3D12_OP(DRAWINSTANCED)
		SPEEDO_D3D12_OP(DRAWINDEXEDINSTANCED)
		SPEEDO_D3D12_OP(EXECUTEINDIRECT)
		SPEEDO_D3D12_OP(DISPATCH)
		SPEEDO_D3D12_OP(COPYBUFFERREGION)
		SPEEDO_D3D12_OP(COPYTEXTUREREGION)
		SPEEDO_D3D12_OP(COPYRESOURCE)
		SPEEDO_D3D12_OP(CLEARRENDERTARGETVIEW)
		SPEEDO_D3D12_OP(CLEARUNORDEREDACCESSVIEW)
		SPEEDO_D3D12_OP(CLEARDEPTHSTENCILVIEW)
		SPEEDO_D3D12_OP(RESOURCEBARRIER)
		SPEEDO_D3D12_OP(PRESENT)
		SPEEDO_D3D12_OP(RESOLVEQUERYDATA)
		SPEEDO_D3D12_OP(BEGINSUBMISSION)
		SPEEDO_D3D12_OP(ENDSUBMISSION)
		SPEEDO_D3D12_OP(WRITEBUFFERIMMEDIATE)
		SPEEDO_D3D12_OP(BUILDRAYTRACINGACCELERATIONSTRUCTURE)
		SPEEDO_D3D12_OP(EMITRAYTRACINGACCELERATIONSTRUCTUREPOSTBUILDINFO)
		SPEEDO_D3D12_OP(COPYRAYTRACINGACCELERATIONSTRUCTURE)
		SPEEDO_D3D12_OP(SETPIPELINESTATE1)
		SPEEDO_D3D12_OP(BARRIER)
		SPEEDO_D3D12_OP(BEGIN_COMMAND_LIST)
#undef SPEEDO_D3D12_OP
	default: break;
	}
	return "(another)";
}

std::string Narrow(const wchar_t* text)
{
	if (text == nullptr)
		return {};
	const int count = WideCharToMultiByte(CP_UTF8, 0, text, -1, nullptr, 0, nullptr, nullptr);
	if (count <= 1)
		return {};
	std::string result(static_cast<size_t>(count - 1), '\0');
	WideCharToMultiByte(CP_UTF8, 0, text, -1, result.data(), count, nullptr, nullptr);
	return result;
}

std::string NameOf(const char* narrow, const wchar_t* wide)
{
	if (narrow != nullptr && *narrow != '\0')
		return narrow;
	auto name = Narrow(wide);
	return name.empty() ? std::string("(unnamed)") : name;
}

// what DRED kept: the lists the gpu hadn't finished, and the page fault
std::string Report(ID3D12Device* device)
{
	if (device == nullptr)
		return "DRED: no device\n";
	ID3D12DeviceRemovedExtendedData1* dred = nullptr;
	if (FAILED(device->QueryInterface(IID_PPV_ARGS(&dred))))
		return "DRED: none (SPEEDO_D3D12_DRED=0, or the runtime has none)\n";

	std::string report;
	D3D12_DRED_AUTO_BREADCRUMBS_OUTPUT1 breadcrumbs{};
	if (SUCCEEDED(dred->GetAutoBreadcrumbsOutput1(&breadcrumbs)))
	{
		// each list the gpu began and didn't finish, its operations from a few before the last it finished to a few after
		constexpr uint32_t kOpsAround = 4;
		uint32_t unfinished = 0;
		for (const auto* node = breadcrumbs.pHeadAutoBreadcrumbNode; node != nullptr; node = node->pNext)
		{
			const uint32_t last = node->pLastBreadcrumbValue != nullptr ? *node->pLastBreadcrumbValue : 0;
			if (last == 0 || last >= node->BreadcrumbCount)
				continue;
			unfinished++;
			report += std::format(
				"DRED: list {} on queue {}: {} of {} operations done\n",
				NameOf(node->pCommandListDebugNameA, node->pCommandListDebugNameW),
				NameOf(node->pCommandQueueDebugNameA, node->pCommandQueueDebugNameW),
				last,
				node->BreadcrumbCount);
			// the pass each operation is in: the last event begun before it and not ended (the contexts' strings)
			const uint32_t first = last > kOpsAround ? last - kOpsAround : 0;
			const uint32_t end = std::min(node->BreadcrumbCount, last + kOpsAround);
			for (uint32_t opIt = first; opIt < end; opIt++)
			{
				std::string context;
				for (uint32_t contextIt = 0; contextIt < node->BreadcrumbContextsCount; contextIt++)
					if (node->pBreadcrumbContexts[contextIt].BreadcrumbIndex <= opIt)
						context = Narrow(node->pBreadcrumbContexts[contextIt].pContextString);
				report += std::format(
					"  {} {} {}{}\n",
					opIt < last ? "done   " : (opIt == last ? "FAILED?" : "pending"),
					opIt,
					OpName(node->pCommandHistory[opIt]),
					context.empty() ? std::string() : std::format(" ({})", context));
			}
		}
		if (unfinished == 0)
			report += "DRED: no list was left unfinished\n";
	}
	D3D12_DRED_PAGE_FAULT_OUTPUT1 pageFault{};
	if (SUCCEEDED(dred->GetPageFaultAllocationOutput1(&pageFault)) && pageFault.PageFaultVA != 0)
	{
		report += std::format("DRED: a page fault at {:#x}\n", pageFault.PageFaultVA);
		for (const auto* node = pageFault.pHeadExistingAllocationNode; node != nullptr; node = node->pNext)
			report += std::format("  there: {}\n", NameOf(node->ObjectNameA, node->ObjectNameW));
		for (const auto* node = pageFault.pHeadRecentFreedAllocationNode; node != nullptr; node = node->pNext)
			report += std::format("  freed there: {}\n", NameOf(node->ObjectNameA, node->ObjectNameW));
	}
	dred->Release();
	return report;
}

} // namespace crashreport

void EnableDeviceRemovedReports()
{
	if (const char* value = std::getenv("SPEEDO_D3D12_DRED"); value != nullptr && std::string_view(value) == "0")
		return;
	ID3D12DeviceRemovedExtendedDataSettings1* settings = nullptr;
	if (FAILED(D3D12GetDebugInterface(IID_PPV_ARGS(&settings))))
	{
		std::println(stderr, "D3D12: no DRED settings (device removed reports will say less)");
		return;
	}
	settings->SetAutoBreadcrumbsEnablement(D3D12_DRED_ENABLEMENT_FORCED_ON);
	settings->SetBreadcrumbContextEnablement(D3D12_DRED_ENABLEMENT_FORCED_ON);
	settings->SetPageFaultEnablement(D3D12_DRED_ENABLEMENT_FORCED_ON);
	settings->Release();
}

void SetDeviceRemovedReportDevice(ID3D12Device* device) noexcept
{
	if (device == nullptr)
		crashreport::DestroyMarkers();
	crashreport::gDevice = device;
	if (device != nullptr && crashreport::gMarkers[0] == nullptr)
		crashreport::CreateMarkers(device);
}

uint64_t BeginCrashMarker(CommandBufferObject& cmd, std::string_view name)
{
	using namespace crashreport;
	if (gMarkers[0] == nullptr || cmd.list == nullptr || cmd.type == D3D12_COMMAND_LIST_TYPE_COPY)
		return 0;
	const uint32_t ring = RingOf(cmd.type);
	auto sequence = gNextSequence.fetch_add(1, std::memory_order_relaxed);
	auto slotIndex = static_cast<uint32_t>(sequence % kSlotCount);
	auto& slot = gSlots[slotIndex];
	slot.name = InternName(name);
	slot.ring = ring;
	// the gpu is long done with the slot's last use (see kSlotCount): cleared for this one
	gMarkers[ring][static_cast<size_t>(slotIndex) * 2] = 0;
	gMarkers[ring][(static_cast<size_t>(slotIndex) * 2) + 1] = 0;
	slot.sequence.store(sequence, std::memory_order_release);
	const D3D12_WRITEBUFFERIMMEDIATE_PARAMETER parameter{
		.Dest = gMarkerAddresses[ring] + sizeof(uint32_t) * slotIndex * 2, .Value = static_cast<uint32_t>(sequence)};
	const D3D12_WRITEBUFFERIMMEDIATE_MODE mode = D3D12_WRITEBUFFERIMMEDIATE_MODE_MARKER_IN;
	cmd.list->WriteBufferImmediate(1, &parameter, &mode);
	return sequence;
}

void EndCrashMarker(CommandBufferObject& cmd, uint64_t sequence)
{
	using namespace crashreport;
	if (sequence <= 1 || gMarkers[0] == nullptr)
		return;
	const uint32_t ring = RingOf(cmd.type);
	const D3D12_WRITEBUFFERIMMEDIATE_PARAMETER parameter{
		.Dest = gMarkerAddresses[ring] + sizeof(uint32_t) * (((sequence % kSlotCount) * 2) + 1), .Value = static_cast<uint32_t>(sequence)};
	const D3D12_WRITEBUFFERIMMEDIATE_MODE mode = D3D12_WRITEBUFFERIMMEDIATE_MODE_MARKER_OUT;
	cmd.list->WriteBufferImmediate(1, &parameter, &mode);
}

bool IsDeviceRemoved(HRESULT result) noexcept
{
	return result == DXGI_ERROR_DEVICE_REMOVED || result == DXGI_ERROR_DEVICE_HUNG || result == DXGI_ERROR_DEVICE_RESET ||
		   result == DXGI_ERROR_DRIVER_INTERNAL_ERROR;
}

void ReportDeviceRemoved(HRESULT result, std::string_view what)
{
	auto* device = crashreport::gDevice.load();
	const HRESULT reason = device != nullptr ? device->GetDeviceRemovedReason() : result;
	CrashFatal(
		std::format("{:#010x} (the device's removed reason {:#010x})", static_cast<uint32_t>(result), static_cast<uint32_t>(reason)),
		std::format("D3D12: {} found the device removed\n{}{}", what, crashreport::Report(device), crashreport::ReportMarkers()));
}

} // namespace rhi::d3d12
