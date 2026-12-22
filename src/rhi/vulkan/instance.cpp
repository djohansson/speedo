#include <rhi/instance.h>
#if defined(__APPLE__)
#include <rhi/metal/cache.h>
#endif
#include <rhi/unsupported.h>
#include <rhi/vulkan/crashreport.h>
#include <rhi/vulkan/utils.h>

#include <core/assert.h>
#include <core/profiling.h>
#include <core/utils.h>

#include <algorithm>
#include <cstddef>
#include <cstdlib>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <format>
#include <print>
#include <string>
#include <string_view>
#include <vector>

#if defined(SPEEDO_USE_MIMALLOC)
#include <mimalloc.h>
#elif defined(__APPLE__)
#include <malloc/malloc.h>
#elif !defined(__WINDOWS__)
#include <malloc.h>
#endif

namespace rhi
{

namespace instance
{

#if !defined(SPEEDO_USE_MIMALLOC) && !defined(__WINDOWS__)
// aligned_alloc takes only sizes that are a multiple of the alignment, and on macos no alignment below a pointer's:
// otherwise it returns null, and vkCreateInstance and vkCreateDevice failed out of host memory
static void* AlignedAllocate(size_t size, size_t alignment)
{
	alignment = std::max(alignment, sizeof(void*));
	return std::aligned_alloc(alignment, (size + alignment - 1) / alignment * alignment);
}
#endif

#if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
static VkDebugUtilsMessengerEXT gDebugUtilsMessenger{};
#endif

SurfaceCapabilities<kVk>
GetSurfaceCapabilities(PhysicalDeviceHandle<kVk> device, SurfaceHandle<kVk> surface)
{
	SurfaceCapabilities<kVk> capabilities;
	vkGetPhysicalDeviceSurfaceCapabilitiesKHR(device, surface, &capabilities);

	return capabilities;
}

template <typename VariantContainerType>
void* GetPNextChain(const VariantContainerType& objects)
{
	auto nextObjectIt = objects.cbegin();
	const auto objectEndIt = objects.cend();
	std::ranges::for_each(objects,
		[&nextObjectIt, &objectEndIt](auto& objectVariant)
		{
			using VariantType = std::decay_t<decltype(objectVariant)>;
			std::visit(core::std_extra::overloaded{
				[&nextObjectIt, &objectEndIt](auto& object)
				{
					if (++nextObjectIt == objectEndIt) [[unlikely]]
						object.pNext = nullptr;
					else [[likely]]
						object.pNext = const_cast<void*>(static_cast<const void*>(&(*(nextObjectIt))));
				},
			}, const_cast<VariantType&>(objectVariant));
		});

	// (none where there is nothing to chain: begin() of an empty container isn't an object, which the sanitize build's
	// undefined behaviour check reported on a device without the extensions, lavapipe's on the CI)
	return objects.empty() ? nullptr : const_cast<void*>(static_cast<const void*>(&(*objects.begin())));
};

void GetPhysicalDeviceInfo2(
	PhysicalDeviceInfo<kVk>& deviceInfo,
	InstanceHandle<kVk> instance,
	PhysicalDeviceHandle<kVk> device,
	bool presentation,
	bool surfaceMaintenance1)
{
	// the core versions' structs where the device has them: a struct of a version it lacks mustn't be chained
	VkPhysicalDeviceProperties properties{};
	vkGetPhysicalDeviceProperties(device, &properties);
	bool has13 = properties.apiVersion >= VK_API_VERSION_1_3;
	bool has14 = properties.apiVersion >= VK_API_VERSION_1_4;

	// the extensions' (dynamic rendering, synchronization2, extended dynamic state, shader draw parameters, multiview and
	// inline uniform blocks are core: the version structs below)
	auto& deviceFeatureParams = deviceInfo.deviceFeatureParams;
	deviceFeatureParams.clear();
	// swapchain maintenance (present fences) where the device has its extension, KHR's or EXT's, and the instance the
	// surface's it depends on: the device enables it then (see Device::InternalCreateQueues). it was chained whatever the
	// device had, and never enabled, until 2026-11-10: a feature struct of an extension the device didn't enable passed
	// to vkCreateDevice, and present fences attached where the device reported the feature
	if (surfaceMaintenance1 &&
		(SupportsExtension(VK_KHR_SWAPCHAIN_MAINTENANCE_1_EXTENSION_NAME, device) ||
		 SupportsExtension(VK_EXT_SWAPCHAIN_MAINTENANCE_1_EXTENSION_NAME, device)))
	{
		deviceFeatureParams.emplace(VkPhysicalDeviceSwapchainMaintenance1FeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SWAPCHAIN_MAINTENANCE_1_FEATURES_KHR,
		});
	}
	// present ids and waits (see Swapchain::WaitPresent) where the device has their extensions and presents (it enables
	// them then, see Device::Device): the second versions' as each surface supports them, the first's for every surface
	if (presentation && SupportsExtension(VK_KHR_PRESENT_ID_EXTENSION_NAME, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDevicePresentIdFeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_ID_FEATURES_KHR,
		});
	}
	if (presentation && SupportsExtension(VK_KHR_PRESENT_WAIT_EXTENSION_NAME, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDevicePresentWaitFeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_WAIT_FEATURES_KHR,
		});
	}
	if (presentation && SupportsExtension(VK_KHR_PRESENT_ID_2_EXTENSION_NAME, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDevicePresentId2FeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_ID_2_FEATURES_KHR,
		});
	}
	if (presentation && SupportsExtension(VK_KHR_PRESENT_WAIT_2_EXTENSION_NAME, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDevicePresentWait2FeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_WAIT_2_FEATURES_KHR,
		});
	}
	// crash reports' (see crashreport.h: the device enables each of these extensions where it has it)
	if (vk::crash::ChainsFeatures(VK_EXT_DEVICE_FAULT_EXTENSION_NAME, instance, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDeviceFaultFeaturesEXT
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FAULT_FEATURES_EXT,
		});
	}
	if (vk::crash::ChainsFeatures(VK_EXT_DEVICE_ADDRESS_BINDING_REPORT_EXTENSION_NAME, instance, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDeviceAddressBindingReportFeaturesEXT
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ADDRESS_BINDING_REPORT_FEATURES_EXT,
		});
	}
	if (vk::crash::ChainsFeatures(VK_AMD_DEVICE_COHERENT_MEMORY_EXTENSION_NAME, instance, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDeviceCoherentMemoryFeaturesAMD
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_COHERENT_MEMORY_FEATURES_AMD,
		});
	}
	// ray queries' (see DeviceLimits::rayQuery: the device enables their extensions where it has them)
	if (WantsRayQueries(device))
	{
		deviceFeatureParams.emplace(VkPhysicalDeviceAccelerationStructureFeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ACCELERATION_STRUCTURE_FEATURES_KHR,
		});
		deviceFeatureParams.emplace(VkPhysicalDeviceRayQueryFeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_RAY_QUERY_FEATURES_KHR,
		});
	}
	// pipelines kept as their binaries (see rhi/vulkan/pipelinebinaries.h: the device enables the extension where it has
	// it). SPEEDO_PIPELINE_BINARIES=0 leaves it out: the pipeline cache's file then, as on a device without it
	if (const char* binaries = std::getenv("SPEEDO_PIPELINE_BINARIES");
		(binaries == nullptr || std::string_view(binaries) != "0") && SupportsExtension(VK_KHR_PIPELINE_BINARY_EXTENSION_NAME, device))
	{
		deviceFeatureParams.emplace(VkPhysicalDevicePipelineBinaryFeaturesKHR
		{
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PIPELINE_BINARY_FEATURES_KHR,
		});
	}
	
	// features 2 -> 1.1 -> 1.2 (-> 1.3 -> 1.4) -> the extensions'
	void* extensionFeatures = GetPNextChain(deviceFeatureParams);
	deviceInfo.deviceFeatures14Ex = {.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_4_FEATURES, .pNext = extensionFeatures};
	deviceInfo.deviceFeatures13Ex = {
		.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_FEATURES,
		.pNext = has14 ? static_cast<void*>(&deviceInfo.deviceFeatures14Ex) : extensionFeatures};
	deviceInfo.deviceFeatures12Ex = {
		.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_FEATURES,
		.pNext = has13 ? static_cast<void*>(&deviceInfo.deviceFeatures13Ex) : extensionFeatures};
	deviceInfo.deviceFeatures11Ex = {.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_FEATURES, .pNext = &deviceInfo.deviceFeatures12Ex};
	deviceInfo.deviceFeatures = {.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2, .pNext = &deviceInfo.deviceFeatures11Ex};

	vkGetPhysicalDeviceFeatures2(device, &deviceInfo.deviceFeatures);

	// properties 2 -> 1.1 -> 1.2 (-> 1.3 -> 1.4)
	deviceInfo.deviceProperties14Ex = {.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_4_PROPERTIES};
	deviceInfo.deviceProperties13Ex = {
		.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_3_PROPERTIES,
		.pNext = has14 ? &deviceInfo.deviceProperties14Ex : nullptr};
	deviceInfo.deviceProperties12Ex = {
		.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_2_PROPERTIES,
		.pNext = has13 ? &deviceInfo.deviceProperties13Ex : nullptr};
	deviceInfo.deviceProperties11Ex = {.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_VULKAN_1_1_PROPERTIES, .pNext = &deviceInfo.deviceProperties12Ex};
	deviceInfo.deviceProperties = {.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PROPERTIES_2, .pNext = &deviceInfo.deviceProperties11Ex};
	if (WantsRayQueries(device))
	{
		deviceInfo.accelerationStructureProperties = {
			.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_ACCELERATION_STRUCTURE_PROPERTIES_KHR, .pNext = deviceInfo.deviceProperties.pNext};
		deviceInfo.deviceProperties.pNext = &deviceInfo.accelerationStructureProperties;
	}

	vkGetPhysicalDeviceProperties2(device, &deviceInfo.deviceProperties);

	uint32_t queueFamilyCount = 0;
	vkGetPhysicalDeviceQueueFamilyProperties(device, &queueFamilyCount, nullptr);
	if (queueFamilyCount != 0)
	{
		deviceInfo.queueFamilyProperties.resize(queueFamilyCount);
		vkGetPhysicalDeviceQueueFamilyProperties(
			device, &queueFamilyCount, deviceInfo.queueFamilyProperties.data());
	}
}

SwapchainInfo<kVk>
GetPhysicalDeviceSwapchainInfo(PhysicalDeviceHandle<kVk> device, SurfaceHandle<kVk> surface)
{
	SwapchainInfo<kVk> swapchainInfo{};
	swapchainInfo.capabilities = GetSurfaceCapabilities(device, surface);

	uint32_t formatCount;
	vkGetPhysicalDeviceSurfaceFormatsKHR(device, surface, &formatCount, nullptr);
	if (formatCount != 0)
	{
		swapchainInfo.formats.resize(formatCount);
		vkGetPhysicalDeviceSurfaceFormatsKHR(
			device, surface, &formatCount, swapchainInfo.formats.data());
	}

	uint32_t presentModeCount;
	vkGetPhysicalDeviceSurfacePresentModesKHR(device, surface, &presentModeCount, nullptr);
	if (presentModeCount != 0)
	{
		swapchainInfo.presentModes.resize(presentModeCount);
		vkGetPhysicalDeviceSurfacePresentModesKHR(
			device, surface, &presentModeCount, swapchainInfo.presentModes.data());
	}

	uint32_t queueFamilyCount = 0;
	vkGetPhysicalDeviceQueueFamilyProperties(device, &queueFamilyCount, nullptr);
	if (queueFamilyCount != 0)
	{
		swapchainInfo.queueFamilyPresentSupport.resize(queueFamilyCount);
		for (uint32_t queueFamilyIt = 0; queueFamilyIt < queueFamilyCount; queueFamilyIt++)
			vkGetPhysicalDeviceSurfaceSupportKHR(
				device,
				queueFamilyIt,
				surface,
				&swapchainInfo.queueFamilyPresentSupport[queueFamilyIt]);
	}

	return swapchainInfo;
}

VkBool32 DebugUtilsMessengerCallback(
	VkDebugUtilsMessageSeverityFlagBitsEXT messageSeverity,
	VkDebugUtilsMessageTypeFlagsEXT messageTypes,
	const VkDebugUtilsMessengerCallbackDataEXT* pCallbackData,
	void* pUserData)
{
	if (pCallbackData->pMessageIdName != nullptr)
		std::print("{}: ", pCallbackData->pMessageIdName);
	if (pCallbackData->pMessage != nullptr)
		std::println("{}", pCallbackData->pMessage);

	std::fflush(stdout);

	// SPEEDO_VALIDATION_BREAK selects the message severities that break into an attached debugger:
	// "off" (the default, or "0") never breaks, "error" breaks on errors, "warning" on errors and warnings.
	// VK_DEBUG_UTILS_MESSAGE_SEVERITY flags are erroneously defined in hex instead of binary, so we cant and them together and check for combinations in any meaningful way.
	static const std::vector<VkFlags> gBreakOnSeverityCategory = []
	{
		std::vector<VkFlags> categories;
		if (const char* breakSetting = std::getenv("SPEEDO_VALIDATION_BREAK"))
		{
			std::string_view setting(breakSetting);
			if (setting == "warning")
				categories = {VK_DEBUG_UTILS_MESSAGE_SEVERITY_ERROR_BIT_EXT, VK_DEBUG_UTILS_MESSAGE_SEVERITY_WARNING_BIT_EXT};
			else if (setting == "error")
				categories = {VK_DEBUG_UTILS_MESSAGE_SEVERITY_ERROR_BIT_EXT};
			else if (setting != "off" && setting != "0")
				std::println(stderr, "Unknown SPEEDO_VALIDATION_BREAK value '{}', expected off, error or warning", setting);
		}
		return categories;
	}();

	if (!gBreakOnSeverityCategory.empty() && std::is_debugger_present())
	{
		for (const auto& category : gBreakOnSeverityCategory)
		{
			if ((messageSeverity & category) != 0U)
			{
				DEBUGTRAP();
			}
		}
	}

	return VK_FALSE;
}

VkDebugUtilsMessengerCreateInfoEXT gDebugUtilsMessengerCallbackCreateInfo{
	.sType=VK_STRUCTURE_TYPE_DEBUG_UTILS_MESSENGER_CREATE_INFO_EXT,
	.pNext=nullptr,
	.flags=0,
	.messageSeverity=VK_DEBUG_UTILS_MESSAGE_SEVERITY_ERROR_BIT_EXT |
		VK_DEBUG_UTILS_MESSAGE_SEVERITY_WARNING_BIT_EXT |
		VK_DEBUG_UTILS_MESSAGE_SEVERITY_INFO_BIT_EXT |
		VK_DEBUG_UTILS_MESSAGE_SEVERITY_VERBOSE_BIT_EXT,
	.messageType=VK_DEBUG_UTILS_MESSAGE_TYPE_GENERAL_BIT_EXT | VK_DEBUG_UTILS_MESSAGE_TYPE_VALIDATION_BIT_EXT |
		VK_DEBUG_UTILS_MESSAGE_TYPE_PERFORMANCE_BIT_EXT,
	.pfnUserCallback=DebugUtilsMessengerCallback,
	.pUserData=nullptr};

// sets an environment variable for the drivers this process loads, unless it is set already (the user's own)
static void SetDriverVariable(const char* name, const std::string& value)
{
	if (const char* set = std::getenv(name); set != nullptr && *set != '\0')
		return;
#if defined(__WINDOWS__)
	_putenv_s(name, value.c_str());
#else
	setenv(name, value.c_str(), 0);
#endif
}

// NVIDIA's driver keeps the pipelines it compiled in a cache of its own (on Windows %LOCALAPPDATA%\NVIDIA\GLCache, its
// OpenGL and Vulkan one despite the name; D3D's is DXCache), of 1 GB unless __GL_SHADER_DISK_CACHE_SIZE says, and a full
// one takes nothing more, keeping what it has: no eviction (driver 610.88 on Windows, 2026-11-22: capped at 16 MB, a
// variant's 10.6 MB kept, the next one's compute pipelines kept until it was full, its graphics pipelines not). the
// machine's had filled in its first 13 minutes, after which each profile slot compiled a changed shader's pipelines again
// (a run of a new variant in a second slot 45.5 s, 2.8 s from a shared cache). so the cache is path (the processes that
// should share compiles share it:
// the client's, every profile of a build), unless __GL_SHADER_DISK_CACHE_PATH is set, with room for
// kDriverCacheByteCount, and emptied as the process starts once it is nearly full (what another process holds open
// stays). other drivers read none of it
static constexpr uint64_t kDriverCacheByteCount = 10ULL << 30U;

static void ConfigureDriverCache(const std::string& path)
{
	if (path.empty())
		return;
	if (const char* set = std::getenv("__GL_SHADER_DISK_CACHE_PATH"); set != nullptr && *set != '\0')
		return;
	std::error_code error;
	uint64_t byteCount = 0;
	for (auto it = std::filesystem::recursive_directory_iterator(path, error); !error && it != std::filesystem::recursive_directory_iterator();
		 it.increment(error))
		if (it->is_regular_file(error))
			byteCount += it->file_size(error);
	if (byteCount > kDriverCacheByteCount / 10 * 9)
	{
		std::filesystem::remove_all(path, error);
		std::println("driver shader cache: {} held {} MB of its {}, emptied", path, byteCount >> 20U, kDriverCacheByteCount >> 20U);
	}
	// (one that can't be made, in a folder that is read only, leaves the driver's own)
	std::filesystem::create_directories(path, error);
	if (!std::filesystem::is_directory(path, error))
		return;
	SetDriverVariable("__GL_SHADER_DISK_CACHE_PATH", path);
	SetDriverVariable("__GL_SHADER_DISK_CACHE_SIZE", std::to_string(kDriverCacheByteCount));
}

} // namespace instance

template <>
InstanceCreateDesc<kVk>::InstanceCreateDesc(std::string&& applicationName, std::string&& engineName, bool presentation, std::string&& driverCachePath) noexcept
	: applicationName(std::forward<std::string>(applicationName))
	, engineName(std::forward<std::string>(engineName))
	, appInfo{
		.sType = VK_STRUCTURE_TYPE_APPLICATION_INFO,
		.pNext = nullptr,
		.pApplicationName = nullptr,
		.applicationVersion = VK_MAKE_VERSION(1, 0, 0),
		.pEngineName = nullptr,
		.engineVersion = VK_MAKE_VERSION(1, 0, 0),
		.apiVersion = kVulkanApiVersion}
	, presentation(presentation)
	, driverCachePath(std::forward<std::string>(driverCachePath))
{
	appInfo.pApplicationName = this->applicationName.c_str();
	appInfo.pEngineName = this->engineName.c_str();
}

template <>
InstanceCreateDesc<kVk>::InstanceCreateDesc(InstanceCreateDesc&& other) noexcept
	: applicationName(std::forward<std::string>(other.applicationName))
	, engineName(std::forward<std::string>(other.engineName))
	, appInfo(std::forward<ApplicationInfo<kVk>>(other.appInfo))
	, presentation(other.presentation)
	, driverCachePath(std::forward<std::string>(other.driverCachePath))
{
	appInfo.pApplicationName = applicationName.c_str();
	appInfo.pEngineName = engineName.c_str();
}

template <>
void Instance<kVk>::UpdateSurfaceCapabilities(
	PhysicalDeviceHandle<kVk> device, SurfaceHandle<kVk> surface)
{
	myPhysicalDeviceSwapchainInfos.at(std::make_tuple(device, surface)).capabilities =
		instance::GetSurfaceCapabilities(device, surface);
}

template <>
const SwapchainInfo<kVk>&
Instance<kVk>::UpdateSwapchainInfo(PhysicalDeviceHandle<kVk> device, SurfaceHandle<kVk> surface)
{
	ZoneScopedN("Instance::UpdateSwapchainInfo");

	auto infoInsertNode = myPhysicalDeviceSwapchainInfos.emplace(
		std::make_tuple(device, surface),
		instance::GetPhysicalDeviceSwapchainInfo(device, surface));

	return infoInsertNode.first->second;
}

template <>
const SwapchainInfo<kVk>&
Instance<kVk>::GetSwapchainInfo(PhysicalDeviceHandle<kVk> device, SurfaceHandle<kVk> surface) const
{
	ZoneScopedN("Instance::GetSwapchainInfo");

	return myPhysicalDeviceSwapchainInfos.at(std::make_tuple(device, surface));
}

template <>
Instance<kVk>::Instance(InstanceCreateDesc<kVk>&& desc)
: myConfig(std::forward<InstanceCreateDesc<kVk>>(desc))
// the instance's allocations zeroed: KosmicKrisp allocates its instance with vk_alloc and never sets force_vk_vendor in it
// (mesa main of 2026-10-30), whose nonzero value replaces its vendor id (Apple's, 0x106b), so the vendor id was whatever
// the memory held, another in each process: every pipeline cache was another vendor's to the next process (the cache's
// header), thrown away (all pipelines made cold at every start), and the crash reports' signature, which hashes the
// vendor, never grouped two runs. vulkan promises no zeroed memory, so drop this once the driver sets it
, myHostAllocationCallbacks{
	.pUserData = nullptr,
#if defined(SPEEDO_USE_MIMALLOC)
	.pfnAllocation = [](void* /*pUserData*/, size_t size, size_t alignment, VkSystemAllocationScope allocationScope)
	{
		return allocationScope == VK_SYSTEM_ALLOCATION_SCOPE_INSTANCE ? mi_zalloc_aligned(size, alignment) : mi_malloc_aligned(size, alignment);
	},
	.pfnReallocation = [](void* /*pUserData*/, void* pOriginal, size_t size, size_t alignment, VkSystemAllocationScope /*allocationScope*/)
	{
		return mi_realloc_aligned(pOriginal, size, alignment);
	},
	.pfnFree = [](void* /*pUserData*/, void* pMemory)
	{
		mi_free(pMemory);
	},
#elif defined(__WINDOWS__)
	.pfnAllocation = [](void* /*pUserData*/, size_t size, size_t alignment, VkSystemAllocationScope allocationScope)
	{
		void* memory = _aligned_malloc(size, alignment);
		if (memory != nullptr && allocationScope == VK_SYSTEM_ALLOCATION_SCOPE_INSTANCE)
			std::memset(memory, 0, size);
		return memory;
	},
	.pfnReallocation = [](void* /*pUserData*/, void* pOriginal, size_t size, size_t alignment, VkSystemAllocationScope /*allocationScope*/)
	{
		return _aligned_realloc(pOriginal, size, alignment);
	},
	.pfnFree = [](void* /*pUserData*/, void* pMemory)
	{
		_aligned_free(pMemory);
	},
#else
	// realloc keeps no alignment, so a reallocation is a new allocation and a copy
	.pfnAllocation = [](void* /*pUserData*/, size_t size, size_t alignment, VkSystemAllocationScope allocationScope)
	{
		void* memory = instance::AlignedAllocate(size, alignment);
		if (memory != nullptr && allocationScope == VK_SYSTEM_ALLOCATION_SCOPE_INSTANCE)
			std::memset(memory, 0, size);
		return memory;
	},
	.pfnReallocation = [](void* /*pUserData*/, void* pOriginal, size_t size, size_t alignment, VkSystemAllocationScope /*allocationScope*/) -> void*
	{
		if (size == 0)
		{
			std::free(pOriginal);
			return nullptr;
		}
		void* memory = instance::AlignedAllocate(size, alignment);
		if (memory != nullptr && pOriginal != nullptr)
		{
#if defined(__APPLE__)
			std::memcpy(memory, pOriginal, std::min(size, malloc_size(pOriginal)));
#else
			std::memcpy(memory, pOriginal, std::min(size, malloc_usable_size(pOriginal)));
#endif
			std::free(pOriginal);
		}
		return memory;
	},
	.pfnFree = [](void* /*pUserData*/, void* pMemory)
	{
		std::free(pMemory);
	},
#endif
	.pfnInternalAllocation = nullptr,
	.pfnInternalFree = nullptr}
{
	using namespace instance;

	ZoneScopedN("Instance()");

	// before the drivers are loaded for the instance
	ConfigureDriverCache(myConfig.driverCachePath);
#if defined(__APPLE__)
	metal::ConfigureCache(); // (KosmicKrisp's, which compiles through Metal)
	// KosmicKrisp has ray queries behind its experimental flags (MESA_KK_EXPERIMENTAL=ray_query), which it reads once, as
	// its instance is created: asked for where ray queries are wanted (unless SPEEDO_RAY_QUERY=0, see
	// RayQueriesEnabled) and the flags aren't set (an empty value: none). no other driver reads them
	if (RayQueriesEnabled())
		setenv("MESA_KK_EXPERIMENTAL", "ray_query", 0);
#endif

	if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	{
		static const char* gVkLoaderDebugStr = "VK_LOADER_DEBUG";
		if (char* vkLoaderDebug = getenv(gVkLoaderDebugStr))
			std::println("{}={}", gVkLoaderDebugStr, vkLoaderDebug);

		static const char* gVkLayerPathStr = "VK_LAYER_PATH";
		if (char* vkLayerPath = getenv(gVkLayerPathStr))
			std::println("{}={}", gVkLayerPathStr, vkLayerPath);

		static const char* gVkDriverFilesStr = "VK_DRIVER_FILES";
		if (char* vkDriverFiles = getenv(gVkDriverFilesStr))
			std::println("{}={}", gVkDriverFilesStr, vkDriverFiles);
	}

	uint32_t instanceLayerCount;
	VK_CHECK(vkEnumerateInstanceLayerProperties(&instanceLayerCount, nullptr));
	
	if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
		std::println("{} vulkan layer(s) found:", instanceLayerCount);
	
	if (instanceLayerCount > 0)
	{
		std::vector<VkLayerProperties> instanceLayers(instanceLayerCount);
		VK_CHECK(vkEnumerateInstanceLayerProperties(&instanceLayerCount, instanceLayers.data()));
		if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
		{
			for (uint32_t i = 0; i < instanceLayerCount; ++i)
				std::println("{}", instanceLayers[i].layerName);
		}
	}

	std::fflush(stdout);

	std::vector<const char*> requiredExtensions = {
	#if defined(__OSX__)
		VK_KHR_PORTABILITY_ENUMERATION_EXTENSION_NAME,
	#endif
	};
	// a window's surface's, unless nothing is presented (headless: a runner's driver may have no window system's)
	if (myConfig.presentation)
		requiredExtensions.insert(
			requiredExtensions.end(),
			{
	#if defined(__OSX__)
				VK_EXT_METAL_SURFACE_EXTENSION_NAME,
	#elif defined(__WINDOWS__)
				"VK_KHR_win32_surface", // VK_KHR_WIN32_SURFACE_EXTENSION_NAME, without vulkan_win32.h (which requires windows.h)
	#elif defined(__LINUX__)
				VK_KHR_WAYLAND_SURFACE_EXTENSION_NAME,
	#endif
				VK_KHR_SURFACE_EXTENSION_NAME,
				VK_KHR_GET_SURFACE_CAPABILITIES_2_EXTENSION_NAME,
			});
	// what a device's swapchain maintenance (its present fences, see Queue::Present) depends on: the surface's, KHR's and
	// EXT's where the instance has them (the device may have either swapchain extension, see GetPhysicalDeviceInfo2)
	bool surfaceMaintenance1 = false;
	if (myConfig.presentation)
		for (const char* extensionName : {VK_KHR_SURFACE_MAINTENANCE_1_EXTENSION_NAME, VK_EXT_SURFACE_MAINTENANCE_1_EXTENSION_NAME})
			if (SupportsExtension(extensionName, myInstance))
			{
				requiredExtensions.emplace_back(extensionName);
				surfaceMaintenance1 = true;
			}
	std::vector<const char*> requiredLayers = {};

	VkInstanceCreateInfo info{.sType=VK_STRUCTURE_TYPE_INSTANCE_CREATE_INFO};

	// in every build where it exists: crash reports name the objects bound around a faulting address through its messenger
	// (see crashreport.h); validation's messages need it too
	if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0 || vk::crash::WantsDebugUtils(myInstance))
		requiredExtensions.emplace_back(VK_EXT_DEBUG_UTILS_EXTENSION_NAME);

	if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	{

		static constexpr const char* kValidationLayerName = "VK_LAYER_KHRONOS_validation";

		requiredLayers.emplace_back(kValidationLayerName);

		static constexpr VkBool32 kSettingValidateCore = VK_TRUE;
		// synchronization validation (missing or wrong barriers) is slow: on with SPEEDO_VALIDATE_SYNC set
		static const VkBool32 kSettingValidateSync = std::getenv("SPEEDO_VALIDATE_SYNC") != nullptr ? VK_TRUE : VK_FALSE;
		static constexpr VkBool32 kSettingThreadSafety = VK_TRUE;
		static constexpr std::array<const char*, 1> kSettingDebugAction = {"VK_DBG_LAYER_ACTION_LOG_MSG"};
		static constexpr std::array<const char*, 4> kSettingReportFlags = {"info", "warn", "perf", "error"};
		static constexpr VkBool32 kSettingEnableMessageLimit = VK_TRUE;
		static constexpr int32_t kSsettingDuplicateMessageLimit = 3;
		// messages that are expected and not actionable
		static constexpr std::array<const char*, 1> kSettingMessageIdFilter = {"WARNING-CreateInstance-debug-warning"};
		static constexpr size_t kLayerSettingCount = 8;

		static constexpr std::array<VkLayerSettingEXT, kLayerSettingCount> kSettings = {{
			{.pLayerName = kValidationLayerName,
			 .pSettingName = "validate_core",
			 .type = VK_LAYER_SETTING_TYPE_BOOL32_EXT,
			 .valueCount = 1,
			 .pValues = &kSettingValidateCore},
			{.pLayerName = kValidationLayerName,
			 .pSettingName = "validate_sync",
			 .type = VK_LAYER_SETTING_TYPE_BOOL32_EXT,
			 .valueCount = 1,
			 .pValues = &kSettingValidateSync},
			{.pLayerName = kValidationLayerName,
			 .pSettingName = "thread_safety",
			 .type = VK_LAYER_SETTING_TYPE_BOOL32_EXT,
			 .valueCount = 1,
			 .pValues = &kSettingThreadSafety},
			{.pLayerName = kValidationLayerName,
			 .pSettingName = "debug_action",
			 .type = VK_LAYER_SETTING_TYPE_STRING_EXT,
			 .valueCount = kSettingDebugAction.size(),
			 .pValues = kSettingDebugAction.data()},//NOLINT(bugprone-multi-level-implicit-pointer-conversion)
			{.pLayerName = kValidationLayerName,
			 .pSettingName = "report_flags",
			 .type = VK_LAYER_SETTING_TYPE_STRING_EXT,
			 .valueCount = kSettingReportFlags.size(),
			 .pValues = kSettingReportFlags.data()},//NOLINT(bugprone-multi-level-implicit-pointer-conversion)
			{.pLayerName=kValidationLayerName,
			 .pSettingName = "enable_message_limit",
			 .type = VK_LAYER_SETTING_TYPE_BOOL32_EXT,
			 .valueCount = 1,
			 .pValues = &kSettingEnableMessageLimit},
			{.pLayerName = kValidationLayerName,
			 .pSettingName = "duplicate_message_limit",
			 .type = VK_LAYER_SETTING_TYPE_UINT32_EXT,
			 .valueCount = 1,
			 .pValues = &kSsettingDuplicateMessageLimit},
			{.pLayerName = kValidationLayerName,
			 .pSettingName = "message_id_filter",
			 .type = VK_LAYER_SETTING_TYPE_STRING_EXT,
			 .valueCount = kSettingMessageIdFilter.size(),
			 .pValues = kSettingMessageIdFilter.data()}}};//NOLINT(bugprone-multi-level-implicit-pointer-conversion)

		static constexpr VkLayerSettingsCreateInfoEXT kLayerSettingsCreateInfo = {
			.sType=VK_STRUCTURE_TYPE_LAYER_SETTINGS_CREATE_INFO_EXT,
			.pNext=&gDebugUtilsMessengerCallbackCreateInfo,
			.settingCount=static_cast<uint32_t>(kSettings.size()),
			.pSettings=kSettings.data()};

		info.pNext = &kLayerSettingsCreateInfo;
	}

	for (const char* extensionName : requiredExtensions)
		REQUIREF(
			SupportsExtension(extensionName, myInstance),
			"The Vulkan driver lacks the instance extension {}, which Speedo needs: update the GPU's driver.", extensionName);

	info.pApplicationInfo = &myConfig.appInfo;
	info.enabledLayerCount = static_cast<uint32_t>(requiredLayers.size());
	info.ppEnabledLayerNames = (info.enabledLayerCount != 0U) ? requiredLayers.data() : nullptr;
	info.enabledExtensionCount = static_cast<uint32_t>(requiredExtensions.size());
	info.ppEnabledExtensionNames =
		(info.enabledExtensionCount != 0U) ? requiredExtensions.data() : nullptr;
#if defined(__OSX__)
	info.flags |= VK_INSTANCE_CREATE_ENUMERATE_PORTABILITY_BIT_KHR;
#endif

	// no driver at all (the loader found none, or none of the api's version): the user's to fix, not a bug
	VkResult created = vkCreateInstance(&info, &myHostAllocationCallbacks, &myInstance);
	REQUIREF(
		created != VK_ERROR_INCOMPATIBLE_DRIVER, "No Vulkan {}.{} driver found, which Speedo needs: install or update the GPU's driver.",
		VK_API_VERSION_MAJOR(kVulkanApiVersion), VK_API_VERSION_MINOR(kVulkanApiVersion));
	VK_CHECK(created);

	InitInstanceExtensions(myInstance);

	// instance level objects are named once there is a device (see TrackInstanceObject)
	TrackInstance(VK_OBJECT_TYPE_INSTANCE, myInstance, std::format("{} Instance", myConfig.applicationName));

	uint32_t physicalDeviceCount = 0;
	VK_CHECK(vkEnumeratePhysicalDevices(myInstance, &physicalDeviceCount, nullptr));
	// (on macOS the driver is KosmicKrisp, which takes only gpus with Metal 4: mesa's kosmickrisp/bridge/mtl_device.m)
#if defined(__OSX__)
	constexpr std::string_view kNoGpuRemedy =
		"Speedo's Vulkan driver for macOS, KosmicKrisp, needs a GPU with Metal 4, as its Metal renderer does: every Mac with "
		"Apple silicon that runs macOS 27 has it, but a macOS virtual machine's GPU doesn't.";
#else
	constexpr std::string_view kNoGpuRemedy = "install or update the GPU's driver.";
#endif
	REQUIREF(physicalDeviceCount > 0, "No GPU with Vulkan found, which Speedo needs: {}", kNoGpuRemedy);
	
	myPhysicalDevices.resize(physicalDeviceCount);
	VK_CHECK(vkEnumeratePhysicalDevices(myInstance, &physicalDeviceCount, myPhysicalDevices.data()));

	for (auto* physicalDevice : myPhysicalDevices)
	{
		auto infoInsertNode = myPhysicalDeviceInfos.emplace(
			physicalDevice, std::make_unique<PhysicalDeviceInfo<kVk>>());
		GetPhysicalDeviceInfo2(*infoInsertNode.first->second, myInstance, physicalDevice, myConfig.presentation, surfaceMaintenance1);

		TrackInstance(
			VK_OBJECT_TYPE_PHYSICAL_DEVICE,
			physicalDevice,
			std::string_view(infoInsertNode.first->second->deviceProperties.properties.deviceName));
	}

#if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	//if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	{
		VK_CHECK(gVkCreateDebugUtilsMessengerEXT(
			myInstance,
			&gDebugUtilsMessengerCallbackCreateInfo,
			&myHostAllocationCallbacks,
			&gDebugUtilsMessenger));
	}
#endif
}

template <>
Instance<kVk>::~Instance()
{
	using namespace instance;

	ZoneScopedN("~Instance()");

	if (myInstance == VK_NULL_HANDLE) // e.g. the null instance GetInstance() falls back to
		return;

#if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	//if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	{
		gVkDestroyDebugUtilsMessengerEXT(
			myInstance, gDebugUtilsMessenger, &GetHostAllocationCallbacks());
	}
#endif

	vk::crash::DestroyMessenger(myInstance, &myHostAllocationCallbacks);

	for (auto* physicalDevice : myPhysicalDevices)
		Untrack(VK_OBJECT_TYPE_PHYSICAL_DEVICE, physicalDevice);

	Untrack(VK_OBJECT_TYPE_INSTANCE, myInstance);
	vkDestroyInstance(myInstance, &myHostAllocationCallbacks);
}

} // namespace rhi
