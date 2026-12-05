#pragma once

#include <rhi/capi.h>
#include <rhi/device.h>
#include <rhi/instance.h>
#include <rhi/shaderset.h>
#include <rhi/types.h>
#include <rhi/swapchain.h>

#include <core/assert.h>
#include <core/task.h>

#include <string_view>
#include <utility>

namespace rhi
{

// (the graphics api the code above rhi uses is a copy's of it: gfx and the client are compiled once per graphics api, see
// gfx/graphicsapi.h; rhi has every backend the platform has)

struct RHIInitializationData
{
	std::string_view name;
	// the window drawn to (the platform's, see platform::Window): its surface picks the devices that can present to it,
	// and gets a swapchain. none (0) for no presentation at all (headless): no surface, no swapchain (GetSwapchain has
	// none to give), and the surface and swapchain extensions aren't asked for
	WindowHandle window{};
	// the descriptors the primary device's pipeline allocates its descriptor sets from, per type
	std::vector<DescriptorPoolSize> descriptorPoolSizes;
	// the most swapchain images the application keeps per image state for (0: no limit), see
	// SwapchainCreateDesc::maxImageCount
	uint32_t maxSwapchainImageCount = 0;
	// a directory for the driver's own cache of the pipelines it compiled, where the backend can choose it (NVIDIA's on
	// Vulkan, see rhi::vk's Instance), shared by the processes that should share compiles; empty: the driver's default
	std::string driverCachePath;
	// whether the primary device runs its compute queue beside the graphics queue (DeviceLimits::asyncCompute, where it
	// has one apart), where its gpu gains from it (AsyncComputeGains) or asyncComputeAlways says so: Vulkan shares its
	// resources between its queue families only then
	bool asyncCompute = false;
	// with asyncCompute, on any gpu, also where it doesn't gain (to measure)
	bool asyncComputeAlways = false;
};

template <GraphicsApi G>
class RHI;

// the RHI of a graphics api while one exists, from the start of its construction to the end of its destruction (so
// that the objects it creates and destroys can find their instance and devices through it), else null
template <GraphicsApi G>
[[nodiscard]] RHI<G>* GetRHI() noexcept;

namespace detail
{

// registers an RHI for GetRHI for as long as it lives, as its first member
template <GraphicsApi G>
class RHIRegistration final
{
public:
	explicit RHIRegistration(RHI<G>* rhi) noexcept;
	RHIRegistration(const RHIRegistration&) = delete;
	RHIRegistration(RHIRegistration&&) = delete;
	~RHIRegistration();

	RHIRegistration& operator=(const RHIRegistration&) = delete;
	RHIRegistration& operator=(RHIRegistration&&) = delete;
};

} // namespace detail

// a call for the draw thread, with the graphics queue and the frame's command pool (see RHI::drawCalls)
template <GraphicsApi G>
using DrawCall = core::std_extra::move_only_function<void(QueueRecorder<G>&)>;

template <GraphicsApi G>
class RHI final
{
public:
	// called once on the draw thread, in their order (e.g. installing what was loaded). functions rather than tasks: they
	// have no dependencies, and nothing waits on them. first: constructed before, and destroyed after, the rest
	mutable core::ConcurrentQueue<DrawCall<G>> drawCalls;

	explicit RHI(RHIInitializationData&& initData);
	RHI(const RHI&) = delete;
	RHI(RHI&& other) noexcept = delete;
	~RHI() = default;

	[[maybe_unused]] RHI& operator=(const RHI&) = delete;
	[[maybe_unused]] RHI& operator=(RHI&& other) noexcept = delete;

	[[nodiscard]] auto& GetInstance() noexcept { return myInstance; }
	[[nodiscard]] const auto& GetInstance() const noexcept { return myInstance; }
	
	// the swapchain drawn to window
	[[nodiscard]] Swapchain<G>& GetSwapchain(WindowHandle window) { return const_cast<Swapchain<G>&>(std::as_const(*this).GetSwapchain(window)); }
	[[nodiscard]] const Swapchain<G>& GetSwapchain(WindowHandle window) const
	{
		auto swapchainIt = std::ranges::find(mySwapchains, window, &WindowSwapchain::window);
		ASSERTF(swapchainIt != mySwapchains.end(), "Window {} has no swapchain", window);
		return swapchainIt->swapchain;
	}

	[[nodiscard]] auto& GetDevice(DeviceHandle<G> handle) noexcept { return const_cast<Device<G>&>(std::as_const(*this).GetDevice(handle)); }
	[[nodiscard]] const auto& GetDevice(DeviceHandle<G> handle) const noexcept
	{
		auto deviceIt = std::ranges::find_if(myDevices, [handle](const auto& device){ return device == handle; });
		ASSERTF(deviceIt != myDevices.end(), "Device {} is not registered in RHI (accessed during Device construction?)", static_cast<const void*>(handle));
		return *deviceIt;
	}

	[[nodiscard]] auto& GetPrimaryDevice() noexcept { return myDevices.front(); }
	[[nodiscard]] const auto& GetPrimaryDevice() const noexcept { return myDevices.front(); }

private:
	// with the window's surface, the backend's (none when headless), which the public constructor makes: the devices are
	// picked by it, and the swapchain made of it
	RHI(RHIInitializationData&& initData, SurfaceHandle<G> surface);

	detail::RHIRegistration<G> myRegistration{this}; // first after drawCalls: constructed before, and destroyed after, the rest
	Instance<G> myInstance;
	std::vector<Device<G>> myDevices;
	struct WindowSwapchain
	{
		WindowHandle window{};
		Swapchain<G> swapchain;
	};
	std::vector<WindowSwapchain> mySwapchains;
};

} // namespace rhi
