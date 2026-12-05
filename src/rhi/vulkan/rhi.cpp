#include <rhi/rhi.h>
#include <rhi/capi.h>
#include <rhi/swapchain.h>
#include <rhi/unsupported.h>
#include <rhi/vulkan/utils.h>

#include <core/assert.h>
#include <core/runtimings.h>

#include <algorithm>
#include <atomic>
#include <cstdint>
#include <cstdlib>
#include <format>
#include <print>
#include <string_view>
#include <tuple>
#include <vector>

namespace rhi
{

namespace detail
{

static std::atomic<RHI<kVk>*> gRHI = nullptr;

template <>
RHIRegistration<kVk>::RHIRegistration(RHI<kVk>* rhi) noexcept
{
	[[maybe_unused]] RHI<kVk>* expected = nullptr;
	ENSUREF(gRHI.compare_exchange_strong(expected, rhi), "only one RHI<kVk> may exist at a time");
}

template <>
RHIRegistration<kVk>::~RHIRegistration()
{
	gRHI = nullptr;
}


// the devices that can draw (and present to surface, unless it is null: headless), running async compute where asked
// for and the gpu gains from it, or always (see RHIInitializationData::asyncCompute)
std::vector<Device<kVk>> DetectAndCreateDevices(Instance<kVk>& instance, SurfaceHandle<kVk> surface, bool asyncCompute, bool asyncComputeAlways)
{
	const auto& physicalDevices = instance.GetPhysicalDevices();

	std::vector<std::tuple<uint32_t, uint32_t>> graphicsDeviceCandidates;
	graphicsDeviceCandidates.reserve(physicalDevices.size());

	if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
		std::println("{} vulkan physical device(s) found: ", physicalDevices.size());

	for (uint32_t physicalDeviceIt = 0; physicalDeviceIt < physicalDevices.size();
			physicalDeviceIt++)
	{
		auto* physicalDevice = physicalDevices[physicalDeviceIt];

		const auto& physicalDeviceInfo = instance.GetPhysicalDeviceInfo(physicalDevice);
		const auto* swapchainInfo = surface != VK_NULL_HANDLE ? &instance.UpdateSwapchainInfo(physicalDevice, surface) : nullptr;

		if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
			std::println("{}", physicalDeviceInfo.deviceProperties.properties.deviceName);

		// the api version the instance asks for (kVulkanApiVersion): an older device is no candidate
		const auto& properties = physicalDeviceInfo.deviceProperties.properties;
		if (properties.apiVersion < kVulkanApiVersion)
		{
			std::println(
				"{}: Vulkan {}.{}.{}, not {}.{}: skipped", properties.deviceName, VK_API_VERSION_MAJOR(properties.apiVersion),
				VK_API_VERSION_MINOR(properties.apiVersion), VK_API_VERSION_PATCH(properties.apiVersion),
				VK_API_VERSION_MAJOR(kVulkanApiVersion), VK_API_VERSION_MINOR(kVulkanApiVersion));
			continue;
		}

		for (uint32_t queueFamilyIt = 0;
				queueFamilyIt < physicalDeviceInfo.queueFamilyProperties.size();
				queueFamilyIt++)
		{
			const auto& queueFamilyProperties =
				physicalDeviceInfo.queueFamilyProperties[queueFamilyIt];
			bool presents = swapchainInfo == nullptr || swapchainInfo->queueFamilyPresentSupport[queueFamilyIt] != 0U;

			if (((queueFamilyProperties.queueFlags & VK_QUEUE_GRAPHICS_BIT) != 0U) && presents)
				graphicsDeviceCandidates.emplace_back(physicalDeviceIt, queueFamilyIt);
		}
	}

	// stable: of devices of a type, the first enumerated
	std::ranges::stable_sort(
		graphicsDeviceCandidates,
		[&instance, &physicalDevices](const auto& lhs, const auto& rhs)
		{
			constexpr std::array<uint32_t, 6> kDeviceTypePriority{
				4,		   //VK_PHYSICAL_DEVICE_TYPE_OTHER = 0,
				1,		   //VK_PHYSICAL_DEVICE_TYPE_INTEGRATED_GPU = 1,
				0,		   //VK_PHYSICAL_DEVICE_TYPE_DISCRETE_GPU = 2,
				2,		   //VK_PHYSICAL_DEVICE_TYPE_VIRTUAL_GPU = 3,
				3,		   //VK_PHYSICAL_DEVICE_TYPE_CPU = 4,
				0x7FFFFFFF //VK_PHYSICAL_DEVICE_TYPE_MAX_ENUM = 0x7FFFFFFF
			};
			const auto& [lhsPhysicalDeviceIndex, lhsQueueFamilyIndex] = lhs;
			const auto& [rhsPhysicalDeviceIndex, rhsQueueFamilyIndex] = rhs;

			auto lhsDeviceType =
				instance.GetPhysicalDeviceInfo(physicalDevices[lhsPhysicalDeviceIndex])
					.deviceProperties.properties.deviceType;
			auto rhsDeviceType =
				instance.GetPhysicalDeviceInfo(physicalDevices[rhsPhysicalDeviceIndex])
					.deviceProperties.properties.deviceType;

			return kDeviceTypePriority[lhsDeviceType] < kDeviceTypePriority[rhsDeviceType];
		});

	REQUIREF(
		!graphicsDeviceCandidates.empty(), "No GPU supports Vulkan {}.{}{}, which Speedo needs: update the GPU's driver.",
		VK_API_VERSION_MAJOR(kVulkanApiVersion), VK_API_VERSION_MINOR(kVulkanApiVersion),
		surface != VK_NULL_HANDLE ? " and can present to the window" : "");

	// the best candidate only: everything draws on the primary device (GetPrimaryDevice), and each device made its own
	// queues and pipeline for nothing. RenderDoc refuses a second logical device (a discrete gpu and an integrated one
	// that can both present: "RenderDoc does not support multiple simultaneous logical devices")
	const auto& [physicalDeviceIt, queueFamilyIt] = graphicsDeviceCandidates.front();
	const auto vendorId = instance.GetPhysicalDeviceInfo(physicalDevices[physicalDeviceIt]).deviceProperties.properties.vendorID;
	std::vector<Device<kVk>> devices;
	devices.emplace_back(
		DeviceCreateDesc<kVk>{
			ObjectCreateDesc<kVk>{
				.uuid = uuids::NewUuid(),
				.instance = instance,
				.name = std::format("Device {}", physicalDeviceIt),},
			physicalDevices[physicalDeviceIt],
			asyncCompute && (asyncComputeAlways || AsyncComputeGains(vendorId)),
		},
		instance);

	return devices;
}

SwapchainCreateDesc<kVk> DetectSuitableSwapchain(
	Instance<kVk>& instance,
	Device<kVk>& device,
	SurfaceHandle<kVk> surface,
	uint32_t maxImageCount)
{
	const auto& swapchainInfo =
		instance.GetSwapchainInfo(device.GetPhysicalDevice(), surface);

	SwapchainCreateDesc<kVk> config{
		RenderTargetCreateDesc<kVk>
		{
			device.CreateDeviceObjectCreateDesc("Swapchain"),
			vk::FromVk(swapchainInfo.capabilities.currentExtent),
			{Format::kUndefined},
			{ImageLayout::kUndefined},
			{ImageAspect::kColor}
		},
		surface,
		{.format=VK_FORMAT_UNDEFINED, .colorSpace=VK_COLOR_SPACE_SRGB_NONLINEAR_KHR},
		VK_PRESENT_MODE_FIFO_KHR,
		maxImageCount
	};
	// presented from the compute queue where its family is a dedicated one that can present to the surface: on NVIDIA's
	// Windows driver, a swapchain whose frames the graphics queue presented hung in vkDestroySwapchainKHR when a
	// fullscreen switch released it (4 runs of the presentation test in 8; from the compute queue, 0 in 12). (the
	// graphics family can present: devices are picked for it, see DetectAndCreateDevices)
	auto queueFamily = [&device](QueueType type) { return static_cast<uint32_t>(device.GetQueue(type).GetQueueFamilyIndex()); };
	config.graphicsQueueFamily = queueFamily(kQueueTypeGraphics);
	config.presentQueueFamily = config.graphicsQueueFamily;
	if (auto computeFamily = queueFamily(kQueueTypeCompute);
		computeFamily != config.graphicsQueueFamily && swapchainInfo.queueFamilyPresentSupport[computeFamily] != 0U)
	{
		config.presentQueueType = kQueueTypeCompute;
		config.presentQueueFamily = computeFamily;
	}
	// the counts that may be asked for: the surface's, within the application's (as Swapchain::GetImageCountLimits)
	auto minImageCount = swapchainInfo.capabilities.minImageCount;
	auto imageCountLimit = swapchainInfo.capabilities.maxImageCount;
	if (maxImageCount != 0)
		imageCountLimit = std::max(imageCountLimit != 0 ? std::min(imageCountLimit, maxImageCount) : maxImageCount, minImageCount);

	constexpr std::array<VkFormat, 4> kRequestSurfaceImageFormat{
		VK_FORMAT_B8G8R8A8_UNORM,
		VK_FORMAT_R8G8B8A8_UNORM,
		VK_FORMAT_B8G8R8_UNORM,
		VK_FORMAT_R8G8B8_UNORM};
	constexpr VkColorSpaceKHR kRequestSurfaceColorSpace = VK_COLOR_SPACE_SRGB_NONLINEAR_KHR;

	// Request several formats, the first found will be used
	// If none of the requested image formats could be found, use the first available
	auto formatIt = swapchainInfo.formats.begin();
	for (auto requestIt : kRequestSurfaceImageFormat)
	{
		SurfaceFormat<kVk> requestedFormat{.format=requestIt, .colorSpace=kRequestSurfaceColorSpace};

		formatIt = std::ranges::find_if(
			swapchainInfo.formats,
			[&requestedFormat](VkSurfaceFormatKHR format)
			{
				return requestedFormat.format == format.format &&
						requestedFormat.colorSpace == format.colorSpace;
			});

		if (formatIt != swapchainInfo.formats.end())
			break;
	}
	config.surfaceFormat = *formatIt;

	// fifo (config's, which every surface has): the display's variable refresh rate engages under it, not under mailbox,
	// the default where the surface had it until 2026-11-01 (the user's call; NVIDIA's Windows driver, fullscreen). 3
	// images, as mailbox had, where the surface allows: with 2, a frame a little longer than a refresh waits for the next
	// one where the refresh rate is fixed
	auto imageCount = std::max(3U, minImageCount);
	if (imageCountLimit != 0)
		imageCount = std::min(imageCount, imageCountLimit);
	config.images.resize(imageCount);

	// overrides, for trying out presentation (e.g. macOS's direct scanout in fullscreen): SPEEDO_PRESENT_MODE=fifo,
	// fifo_relaxed, mailbox or immediate (if the surface has it), SPEEDO_SWAPCHAIN_IMAGE_COUNT=<count> (within the surface's
	// limits)
	if (const char* presentMode = std::getenv("SPEEDO_PRESENT_MODE"); presentMode != nullptr)
	{
		std::string_view name(presentMode);
		auto mode = name == "immediate" ? VK_PRESENT_MODE_IMMEDIATE_KHR
			: name == "mailbox"         ? VK_PRESENT_MODE_MAILBOX_KHR
			: name == "fifo_relaxed"    ? VK_PRESENT_MODE_FIFO_RELAXED_KHR
										: VK_PRESENT_MODE_FIFO_KHR;
		if (std::ranges::find(swapchainInfo.presentModes, mode) != swapchainInfo.presentModes.end())
			config.presentMode = mode;
		else
			std::println(stderr, "SPEEDO_PRESENT_MODE={}: the surface doesn't support it", presentMode);
	}
	if (const char* imageCount = std::getenv("SPEEDO_SWAPCHAIN_IMAGE_COUNT"); imageCount != nullptr)
	{
		auto requested = static_cast<uint32_t>(std::strtoul(imageCount, nullptr, 10));
		auto count = std::max(requested, minImageCount);
		if (imageCountLimit != 0)
			count = std::min(count, imageCountLimit);
		if (count != requested)
			std::println(stderr, "SPEEDO_SWAPCHAIN_IMAGE_COUNT={}: {} can be asked for ({} to {})", imageCount, count, minImageCount, imageCountLimit);
		config.images.resize(count);
	}
	std::println(
		"swapchain: {} images (the surface takes {} to {}, the application at most {}), {}", config.images.size(),
		swapchainInfo.capabilities.minImageCount, swapchainInfo.capabilities.maxImageCount, maxImageCount,
		config.presentMode == VK_PRESENT_MODE_IMMEDIATE_KHR		 ? "immediate"
		: config.presentMode == VK_PRESENT_MODE_MAILBOX_KHR	  ? "mailbox"
		: config.presentMode == VK_PRESENT_MODE_FIFO_RELAXED_KHR ? "fifo relaxed"
																 : "fifo");

	return config;
};

} // namespace detail

template <>
RHI<kVk>* GetRHI<kVk>() noexcept
{
	return detail::gRHI.load(std::memory_order_acquire);
}

template <>
RHI<kVk>::RHI(RHIInitializationData&& initData, SurfaceHandle<kVk> surface)
	: myInstance(InstanceCreateDesc<kVk>{std::string(initData.name), "speedo", initData.window != 0, std::string(initData.driverCachePath)})
	, myDevices{[&initData, &surface](Instance<kVk>& instance)
	{
		using namespace detail;

		core::RunTiming("rhi: the instance made");

		// none without a window (headless)
		if (initData.window != 0)
			surface = CreateSurface(instance, &instance.GetHostAllocationCallbacks(), initData.window);

		auto devices = DetectAndCreateDevices(instance, surface, initData.asyncCompute, initData.asyncComputeAlways);
		core::RunTiming("rhi: the devices made");
		return devices;
	}(myInstance),}
{
	using namespace detail;

	// device objects resolve their Device via GetRHI<kVk>()->GetDevice(), so these
	// can only be created once the devices are registered in myDevices.
	for (auto& device : myDevices)
	{
		device.InternalCreateQueues();
		core::RunTiming("rhi: the queues made");
		device.InternalCreatePipeline(std::vector(initData.descriptorPoolSizes));
		core::RunTiming("rhi: the pipeline made");
	}

	if (initData.window != 0)
		mySwapchains.push_back({
			.window = initData.window,
			.swapchain = Swapchain<kVk>(DetectSuitableSwapchain(myInstance, GetPrimaryDevice(), surface, initData.maxSwapchainImageCount))});

	//(std::get<std::filesystem::path>(Application::Get()->GetEnv().variables["UserProfilePath"]) / "pipeline.cache").string()
}

template <>
RHI<kVk>::RHI(RHIInitializationData&& initData)
	: RHI(std::forward<RHIInitializationData>(initData), VK_NULL_HANDLE)
{}

} // namespace rhi
