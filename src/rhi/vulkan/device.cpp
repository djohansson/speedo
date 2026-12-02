#include <core/application.h>
#include <core/std_extra.h>
#include <rhi/device.h>
#include <rhi/rhi.h>
#include <rhi/unsupported.h>
#include <rhi/vulkan/crashreport.h>
#include <rhi/vulkan/utils.h>

#include <array>
#include <cstdlib>
#include <list>
#include <print>
#include <span>
#include <string_view>
#include <vector>

#include <xxhash.h>

namespace rhi
{

IMPLEMENT_OBJECT_GETINSTANCE(Device<kVk>);

// (the resources' set and CreateDeviceObjectCreateDesc are every backend's, in device.inl)

// an extension's features, where the instance chained them (see GetPhysicalDeviceInfo2)
template <typename T>
[[nodiscard]] static const T* FindFeatures(const PhysicalDeviceInfo<kVk>& info)
{
	for (const auto& params : info.deviceFeatureParams)
		if (const auto* features = std::get_if<T>(&params))
			return features;
	return nullptr;
}

namespace device
{

// the families InternalCreateQueues gives the graphics, compute and transfer queues (UINT32_MAX where a kind has no
// dedicated one, and its queues alias another's): of the families with queues, the last with graphics, the last with
// compute and not graphics, and the last with transfer alone
[[nodiscard]] static std::array<uint32_t, 3> DedicatedFamilies(std::span<const QueueFamilyDesc<kVk>> families)
{
	std::array<uint32_t, 3> dedicated{UINT32_MAX, UINT32_MAX, UINT32_MAX};
	for (uint32_t familyIt = 0; familyIt < families.size(); familyIt++)
	{
		const auto& family = families[familyIt];
		if (family.queueCount == 0)
			continue;
		if ((family.flags & VK_QUEUE_GRAPHICS_BIT) != 0)
			dedicated[0] = familyIt;
		else if ((family.flags & VK_QUEUE_COMPUTE_BIT) != 0)
			dedicated[1] = familyIt;
		else if ((family.flags & VK_QUEUE_TRANSFER_BIT) != 0)
			dedicated[2] = familyIt;
	}
	return dedicated;
}

} // namespace device

template <>
DeviceLimits Device<kVk>::GetLimits() const
{
	const auto& info = GetInstance().GetPhysicalDeviceInfo(GetPhysicalDevice());
	const auto& limits = info.deviceProperties.properties.limits;
	const auto* rayQuery = FindFeatures<VkPhysicalDeviceRayQueryFeaturesKHR>(info);
	const auto* accelerationStructure = FindFeatures<VkPhysicalDeviceAccelerationStructureFeaturesKHR>(info);
	return DeviceLimits{
		.maxStorageBufferRange = limits.maxStorageBufferRange,
		.maxPerStageSampledImages = limits.maxPerStageDescriptorSampledImages,
		.maxDrawIndirectCount = info.deviceFeatures.features.multiDrawIndirect == VK_TRUE ? limits.maxDrawIndirectCount : 1U,
		.maxImageDimension2d = limits.maxImageDimension2D,
		.maxImageDimension3d = limits.maxImageDimension3D,
		.timestampPeriod = limits.timestampPeriod,
		.drawIndirectCount = info.deviceFeatures12Ex.drawIndirectCount == VK_TRUE,
		// mesa's kk_cmd_draw.c (main, 44fd0fde, 2026-10-19): a compute kernel per call zeroes the commands past the
		// count, then all maxDrawCount are drawn. revisit once it builds Metal indirect command buffers on the gpu
		.drawIndirectCountEmulated = info.deviceProperties12Ex.driverID == VK_DRIVER_ID_MESA_KOSMICKRISP,
		.graphicsPipelinesSerial = info.deviceProperties12Ex.driverID == VK_DRIVER_ID_MESA_KOSMICKRISP,
		.specializationConstants = true,
		.rayQuery = WantsRayQueries(GetPhysicalDevice()) && info.deviceFeatures12Ex.bufferDeviceAddress == VK_TRUE && rayQuery != nullptr &&
					rayQuery->rayQuery == VK_TRUE && accelerationStructure != nullptr && accelerationStructure->accelerationStructure == VK_TRUE,
		.accelerationStructureScratchAlignment = info.accelerationStructureProperties.minAccelerationStructureScratchOffsetAlignment,
		// where asked for (DeviceCreateDesc::asyncCompute) and the compute queue is a family apart (KosmicKrisp has one queue:
		// its compute queue is the graphics queue's): its resources shared by the families (see the constructor), its
		// barriers' stages the family's (vk::IsComputeOnly)
		.asyncCompute = GetDesc().asyncCompute};
}

template <>
std::string_view Device<kVk>::GetName() const
{
	return GetInstance().GetPhysicalDeviceInfo(GetPhysicalDevice()).deviceProperties.properties.deviceName;
}

template <>
Format Device<kVk>::FindSupportedFormat(std::span<const Format> candidates, ImageTiling tiling, FormatFeature features) const
{
	for (auto candidate : candidates)
	{
		VkFormatProperties properties;
		vkGetPhysicalDeviceFormatProperties(GetPhysicalDevice(), vk::ToVk(candidate), &properties);
		auto supported = tiling == ImageTiling::kLinear ? properties.linearTilingFeatures : properties.optimalTilingFeatures;
		if ((supported & vk::ToVk(features)) == vk::ToVk(features))
			return candidate;
	}
	return Format::kUndefined;
}

template <>
void Device<kVk>::WaitIdle() const
{
	ZoneScopedN("Device::waitIdle");

	VK_CHECK(vkDeviceWaitIdle(myDevice));
}

template <>
bool Device<kVk>::SupportsFeature(StructureType<kVk> feature, const Instance<kVk>& instance) const
{
	const auto& physicalDeviceInfo = instance.GetPhysicalDeviceInfo(GetPhysicalDevice());
	const auto& featureIt = physicalDeviceInfo.deviceFeatureParams.find(feature);
	bool supported = false;
	if (featureIt != physicalDeviceInfo.deviceFeatureParams.end())
		std::visit(
			core::std_extra::overloaded
			{
				[&supported](const auto& featureVariant) {},
				[&supported](const VkPhysicalDeviceSwapchainMaintenance1FeaturesKHR& featureVariant) { supported = featureVariant.swapchainMaintenance1; },
				[&supported](const VkPhysicalDevicePipelineBinaryFeaturesKHR& featureVariant) { supported = featureVariant.pipelineBinaries; }
			},
			*featureIt);
	return supported;
}

template <>
void Device<kVk>::InternalCreateQueues()
{
	ZoneScopedN("Device::InternalCreateQueues");

	auto& queues = GetQueues();

	queues.emplace(
		kQueueTypeGraphics,
		std::make_shared<QueueTimelineContext<kVk>>(std::make_shared<QueueTimelineContextData<kVk>>(
			Semaphore<kVk>{SemaphoreCreateDesc<kVk>{CreateDeviceObjectCreateDesc(std::format("Graphics Queue Timeline Semaphore")), SemaphoreType::kTimeline}},
			uint64_t{},
			uint32_t{},
			core::CircularContainer<QueueContext<kVk>>{})));
	queues.emplace(
		kQueueTypeCompute,
		std::make_shared<QueueTimelineContext<kVk>>(std::make_shared<QueueTimelineContextData<kVk>>(
			Semaphore<kVk>{SemaphoreCreateDesc<kVk>{CreateDeviceObjectCreateDesc(std::format("Compute Queue Timeline Semaphore")), SemaphoreType::kTimeline}},
			uint64_t{},
			uint32_t{},
			core::CircularContainer<QueueContext<kVk>>{})));
	queues.emplace(
		kQueueTypeTransfer,
		std::make_shared<QueueTimelineContext<kVk>>(std::make_shared<QueueTimelineContextData<kVk>>(
			Semaphore<kVk>{SemaphoreCreateDesc<kVk>{CreateDeviceObjectCreateDesc(std::format("Transfer Queue Timeline Semaphore")), SemaphoreType::kTimeline}},
			uint64_t{},
			uint32_t{},
			core::CircularContainer<QueueContext<kVk>>{})));

	auto isDedicatedQueueFamily = [](const QueueFamilyDesc<kVk>& queueFamily, VkQueueFlagBits type)
	{
		return (queueFamily.flags & type) && (queueFamily.flags >= type) && (queueFamily.queueCount > 0);
	};

	bool hasDedicatedCompute = false;
	bool hasDedicatedTransfer = false;
	std::array<uint32_t, 3> families{}; // the graphics, compute and transfer queues'
	{
		auto graphics = queues[kQueueTypeGraphics]->Write();
		auto compute = queues[kQueueTypeCompute]->Write();
		auto transfer = queues[kQueueTypeTransfer]->Write();
	
		const auto& queueFamilies = GetQueueFamilies();
		for (unsigned queueFamilyIt = 0; queueFamilyIt < queueFamilies.size(); queueFamilyIt++)
		{
			const auto& queueFamily = queueFamilies[queueFamilyIt];

			auto queueCount = queueFamily.queueCount;

			if (isDedicatedQueueFamily(queueFamily, VK_QUEUE_GRAPHICS_BIT))
			{
				graphics->queues = std::vector<QueueContext<kVk>>(queueCount);
				graphics->queueFamilyIndex = queueFamilyIt;
				for (unsigned queueIt = 0; queueIt < queueCount; queueIt++)
				{
					auto& [queue, syncInfo] = graphics->queues.FetchAdd();
					queue = Queue<kVk>(
						QueueCreateDesc<kVk>
						{
							CreateDeviceObjectCreateDesc(std::format("Graphics Queue {}", queueIt)),
							queueIt,
							queueFamilyIt,
							static_cast<uint32_t>(queueFamily.timestampValidBits > 0)
						}
					);
				}
			}
			else if (isDedicatedQueueFamily(queueFamily, VK_QUEUE_COMPUTE_BIT))
			{
				compute->queues = std::vector<QueueContext<kVk>>(queueCount);
				compute->queueFamilyIndex = queueFamilyIt;
				for (unsigned queueIt = 0; queueIt < queueCount; queueIt++)
				{
					auto& [queue, syncInfo] = compute->queues.FetchAdd();
					queue = Queue<kVk>(
						QueueCreateDesc<kVk>
						{
							CreateDeviceObjectCreateDesc(std::format("Compute Queue {}", queueIt)),
							queueIt,
							queueFamilyIt,
							static_cast<uint32_t>(queueFamily.timestampValidBits > 0)
						}
					);
				}
			}
			else if (isDedicatedQueueFamily(queueFamily, VK_QUEUE_TRANSFER_BIT))
			{
				transfer->queues = std::vector<QueueContext<kVk>>(queueCount);
				transfer->queueFamilyIndex = queueFamilyIt;
				for (unsigned queueIt = 0; queueIt < queueCount; queueIt++)
				{
					auto& [queue, syncInfo] = transfer->queues.FetchAdd();
					queue = Queue<kVk>(
						QueueCreateDesc<kVk>
						{
							CreateDeviceObjectCreateDesc(std::format("Transfer Queue {}", queueIt)),
							queueIt,
							queueFamilyIt,
							VK_FALSE, // requires VK_QUEUE_GRAPHICS_BIT or VK_QUEUE_COMPUTE_BIT
						}
					);
				}
			}
		}

		ENSUREF(!graphics->queues.Empty(), "Failed to find a suitable graphics queue!");

		hasDedicatedCompute = !compute->queues.Empty();
		hasDedicatedTransfer = !transfer->queues.Empty();
		families = {
			graphics->queueFamilyIndex,
			hasDedicatedCompute ? compute->queueFamilyIndex : UINT32_MAX,
			hasDedicatedTransfer ? transfer->queueFamilyIndex : UINT32_MAX};
	}
	// (the families the resources are shared by were chosen alike, before there were queues: see the constructor)
	ENSURE(families == device::DedicatedFamilies(GetQueueFamilies()));

	// alias queue types without a dedicated queue to another type. the whole ConcurrentAccess is shared (not just its
	// data), so that locking any alias locks the same mutex. done after the write scopes above have been released.

	// Alias compute to graphics queue if no dedicated compute queue is found.
	// This is valid as long as the graphics queue family supports compute operations, which is guaranteed by the Vulkan spec.
	if (!hasDedicatedCompute)
		queues[kQueueTypeCompute] = queues[kQueueTypeGraphics];

	// Alias transfer to compute queue if no dedicated transfer queue is found.
	// This is valid as long as the compute queue family supports transfer operations, which is guaranteed by the Vulkan spec.
	if (!hasDedicatedTransfer)
		queues[kQueueTypeTransfer] = queues[kQueueTypeCompute];
}

template <>
void Device<kVk>::InternalCreatePipeline(std::vector<DescriptorPoolSize>&& descriptorPoolSizes)
{
	ZoneScopedN("Device::InternalCreatePipeline");

	myPipeline = Pipeline<kVk>(
		PipelineCreateDesc<kVk>{
			CreateDeviceObjectCreateDesc("Pipeline"),
			(std::get<std::filesystem::path>(core::Application::Get()->GetEnv().variables["UserProfilePath"]) / "pipeline.cache").string(),
			std::move(descriptorPoolSizes)
		});
}

template <>
Device<kVk>::Device(CreateDescType&& desc, const Instance<kVk>& instance)
	: Object(std::forward<CreateDescType>(desc))
{
	ZoneScopedN("Device()");

	const auto& physicalDeviceInfo = instance.GetPhysicalDeviceInfo(GetPhysicalDevice());

	if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
		std::println("\"{}\" is selected as primary graphics device", physicalDeviceInfo.deviceProperties.properties.deviceName);

	if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	{
		// the ones the shaders' resource arrays and the model loader depend on
		const auto& limits = physicalDeviceInfo.deviceProperties.properties.limits;
		std::println(
			"maxPerStageDescriptorSampledImages: {}, maxDescriptorSetSampledImages: {}, maxPerStageResources: {}, maxStorageBufferRange: {}",
			limits.maxPerStageDescriptorSampledImages,
			limits.maxDescriptorSetSampledImages,
			limits.maxPerStageResources,
			limits.maxStorageBufferRange);
	}

	std::vector<VkDeviceQueueCreateInfo> queueCreateInfos;
	queueCreateInfos.reserve(physicalDeviceInfo.queueFamilyProperties.size());
	std::list<std::vector<float>> queuePriorityList;
	for (uint32_t queueFamilyIt = 0UL;
		 queueFamilyIt < physicalDeviceInfo.queueFamilyProperties.size();
		 queueFamilyIt++)
	{
		auto& queuePriorities = queuePriorityList.emplace_back();
		const auto& queueFamilyProperty = physicalDeviceInfo.queueFamilyProperties[queueFamilyIt];
		queuePriorities.resize(queueFamilyProperty.queueCount);
		std::ranges::fill(queuePriorities, 1.0F);

		if constexpr (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
			std::println(
				"Queue Family {}, queueFlags: {}, queueCount: {}, timestampValidBits: {}, minImageTransferGranularity: {}x{}x{}",
				queueFamilyIt,
				queueFamilyProperty.queueFlags,
				queueFamilyProperty.queueCount,
				queueFamilyProperty.timestampValidBits,
				queueFamilyProperty.minImageTransferGranularity.width,
				queueFamilyProperty.minImageTransferGranularity.height,
				queueFamilyProperty.minImageTransferGranularity.depth);

		queueCreateInfos.emplace_back(VkDeviceQueueCreateInfo{
			.sType=VK_STRUCTURE_TYPE_DEVICE_QUEUE_CREATE_INFO,
			.pNext=nullptr,
			.flags=0, //VK_DEVICE_QUEUE_CREATE_PROTECTED_BIT,
			.queueFamilyIndex=queueFamilyIt,
			.queueCount=static_cast<uint32_t>(queuePriorities.size()),
			.pQueuePriorities=queuePriorities.data(),});
	}

	// the core version's (kVulkanApiVersion): what were extensions (dynamic rendering, synchronization2, the dynamic cull
	// mode and front face, shader draw parameters, shader non semantic info, inline uniform blocks, push descriptors) are
	// core in it, the features of theirs that are optional checked here
	auto apiVersion = physicalDeviceInfo.deviceProperties.properties.apiVersion;
	REQUIREF(
		apiVersion >= kVulkanApiVersion, "The GPU, {}, supports Vulkan {}.{}, and Speedo needs {}.{}: update the GPU's driver.",
		physicalDeviceInfo.deviceProperties.properties.deviceName, VK_API_VERSION_MAJOR(apiVersion), VK_API_VERSION_MINOR(apiVersion),
		VK_API_VERSION_MAJOR(kVulkanApiVersion), VK_API_VERSION_MINOR(kVulkanApiVersion));
	for (auto [supported, name] : std::initializer_list<std::pair<VkBool32, const char*>>{
			 {physicalDeviceInfo.deviceFeatures13Ex.dynamicRendering, "dynamicRendering"},
			 {physicalDeviceInfo.deviceFeatures13Ex.synchronization2, "synchronization2"},
			 {physicalDeviceInfo.deviceFeatures11Ex.shaderDrawParameters, "shaderDrawParameters"}, // SV_StartInstanceLocation
			 {physicalDeviceInfo.deviceFeatures12Ex.timelineSemaphore, "timelineSemaphore"},
			 {physicalDeviceInfo.deviceFeatures14Ex.pushDescriptor, "pushDescriptor"}})
		REQUIREF(
			supported == VK_TRUE, "The GPU, {}, lacks the Vulkan feature {}, which Speedo needs: update the GPU's driver.",
			physicalDeviceInfo.deviceProperties.properties.deviceName, name);

	// the swapchain's, unless nothing is presented (headless, see InstanceCreateDesc::presentation)
	std::vector<const char*> requiredExtensions;
	if (instance.GetConfig().presentation)
		requiredExtensions.emplace_back(VK_KHR_SWAPCHAIN_EXTENSION_NAME);

	for (const char* extensionName : requiredExtensions)
		REQUIREF(
			SupportsExtension(extensionName, GetDesc().physicalDevice),
			"The GPU, {}, lacks the Vulkan extension {}, which Speedo needs: update the GPU's driver.",
			physicalDeviceInfo.deviceProperties.properties.deviceName, extensionName);

	std::vector<const char*> desiredExtensions = requiredExtensions;

#ifdef __OSX__
	if (SupportsExtension(VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME, GetDesc().physicalDevice))
		desiredExtensions.emplace_back(VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME);
#endif

	if (instance.GetConfig().presentation && SupportsExtension(VK_KHR_PRESENT_ID_EXTENSION_NAME, GetDesc().physicalDevice))
		desiredExtensions.emplace_back(VK_KHR_PRESENT_ID_EXTENSION_NAME);

	if (instance.GetConfig().presentation && SupportsExtension(VK_KHR_PRESENT_WAIT_EXTENSION_NAME, GetDesc().physicalDevice))
		desiredExtensions.emplace_back(VK_KHR_PRESENT_WAIT_EXTENSION_NAME);

	// swapchain maintenance (present fences, see Queue::Present), where the instance chained its features (see
	// GetPhysicalDeviceInfo2: the device has it, KHR's or EXT's, and the instance the surface's): KHR's where it has it
	if (physicalDeviceInfo.deviceFeatureParams.contains(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SWAPCHAIN_MAINTENANCE_1_FEATURES_KHR))
		desiredExtensions.emplace_back(
			SupportsExtension(VK_KHR_SWAPCHAIN_MAINTENANCE_1_EXTENSION_NAME, GetDesc().physicalDevice)
				? VK_KHR_SWAPCHAIN_MAINTENANCE_1_EXTENSION_NAME
				: VK_EXT_SWAPCHAIN_MAINTENANCE_1_EXTENSION_NAME);
	if (instance.GetConfig().presentation)
		std::println(
			"present fences: {}",
			physicalDeviceInfo.deviceFeatureParams.contains(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_SWAPCHAIN_MAINTENANCE_1_FEATURES_KHR)
				? desiredExtensions.back()
				: "no (a frame slot's presents retire once the slot comes round again)");

	// ray queries' (see DeviceLimits::rayQuery), whose features the instance chained (GetPhysicalDeviceInfo2)
	if (WantsRayQueries(GetDesc().physicalDevice))
		for (const char* extensionName :
			 {VK_KHR_ACCELERATION_STRUCTURE_EXTENSION_NAME, VK_KHR_RAY_QUERY_EXTENSION_NAME, VK_KHR_DEFERRED_HOST_OPERATIONS_EXTENSION_NAME})
			desiredExtensions.emplace_back(extensionName);

	// pipelines kept as their binaries (see rhi/vulkan/pipelinebinaries.h), where the instance chained the features (the
	// device has the extension)
	if (physicalDeviceInfo.deviceFeatureParams.contains(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PIPELINE_BINARY_FEATURES_KHR))
		desiredExtensions.emplace_back(VK_KHR_PIPELINE_BINARY_EXTENSION_NAME);

	// crash reports' (breadcrumbs, device faults, address bindings), see crashreport.h: decided by what the device has and
	// whether the Crash Diagnostic Layer is loaded
	vk::crash::Detect(instance, GetDesc().physicalDevice);
	vk::crash::AddDeviceExtensions(desiredExtensions, instance, GetDesc().physicalDevice);
	// the messenger of address bindings where the device enables them, before it binds any memory
	if (vk::crash::GetCapabilities().addressBindingReport)
		vk::crash::CreateMessenger(instance, &instance.GetHostAllocationCallbacks());

#if defined(_WIN32)
	// exclusive fullscreen (see Swapchain::SetExclusiveFullscreen; VK_EXT_FULL_SCREEN_EXCLUSIVE_EXTENSION_NAME is in
	// vulkan_win32.h, which needs windows.h), where something is presented: it needs the swapchain's extension and the
	// instance's surface ones (the validation layers built with the 1.4.363 headers say so: every headless client failed)
	if (instance.GetConfig().presentation && SupportsExtension("VK_EXT_full_screen_exclusive", GetDesc().physicalDevice))
		desiredExtensions.emplace_back("VK_EXT_full_screen_exclusive");
#endif
	
	VkDeviceCreateInfo deviceCreateInfo{.sType=VK_STRUCTURE_TYPE_DEVICE_CREATE_INFO};
	deviceCreateInfo.pNext = &physicalDeviceInfo.deviceFeatures;
	// the pipelines' statistics, printed as they're created (SPEEDO_PIPELINE_STATISTICS=1, see pipeline.cpp's
	// PrintStatistics), where the device has them: its features chained ahead of the others for this alone
	VkPhysicalDevicePipelineExecutablePropertiesFeaturesKHR executableFeatures{
		.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PIPELINE_EXECUTABLE_PROPERTIES_FEATURES_KHR, .pNext = nullptr, .pipelineExecutableInfo = VK_FALSE};
	if (const char* statistics = std::getenv("SPEEDO_PIPELINE_STATISTICS");
		statistics != nullptr && std::string_view(statistics) == "1" &&
		SupportsExtension(VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME, GetDesc().physicalDevice))
	{
		VkPhysicalDeviceFeatures2 features{.sType = VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_FEATURES_2, .pNext = &executableFeatures, .features = {}};
		vkGetPhysicalDeviceFeatures2(GetDesc().physicalDevice, &features);
		if (executableFeatures.pipelineExecutableInfo == VK_TRUE)
		{
			desiredExtensions.emplace_back(VK_KHR_PIPELINE_EXECUTABLE_PROPERTIES_EXTENSION_NAME);
			executableFeatures.pNext = const_cast<void*>(deviceCreateInfo.pNext);
			deviceCreateInfo.pNext = &executableFeatures;
		}
	}
	deviceCreateInfo.pQueueCreateInfos = queueCreateInfos.data();
	deviceCreateInfo.queueCreateInfoCount = queueCreateInfos.size();
	deviceCreateInfo.enabledExtensionCount = static_cast<uint32_t>(desiredExtensions.size());
	deviceCreateInfo.ppEnabledExtensionNames = desiredExtensions.data();

	VK_CHECK(vkCreateDevice(GetDesc().physicalDevice, &deviceCreateInfo, &instance.GetHostAllocationCallbacks(), &myDevice));

	InitDeviceExtensions(myDevice);
	if (executableFeatures.pipelineExecutableInfo != VK_TRUE)
	{
		gVkGetPipelineExecutablePropertiesKHR = nullptr;
		gVkGetPipelineExecutableStatisticsKHR = nullptr;
	}
	std::println("ray tracing hardware: {}", GetLimits().rayQuery ? "yes" : "no");

	Track(myDevice, VK_OBJECT_TYPE_DEVICE, myDevice, GetName());
	NameInstanceObjects<kVk>(myDevice, GetDesc().physicalDevice); // the instance, our physical device and surface, tracked before there was a device

	ENSURE(!physicalDeviceInfo.queueFamilyProperties.empty());

	myQueueFamilyDescs.resize(physicalDeviceInfo.queueFamilyProperties.size());

	for (uint32_t queueFamilyIt = 0UL;
		 queueFamilyIt < physicalDeviceInfo.queueFamilyProperties.size();
		 queueFamilyIt++)
	{
		const auto& queueFamilyProperty = physicalDeviceInfo.queueFamilyProperties[queueFamilyIt];

		auto& queueFamilyDesc = myQueueFamilyDescs[queueFamilyIt];
		queueFamilyDesc.queueCount = queueFamilyProperty.queueCount;
		queueFamilyDesc.flags = queueFamilyProperty.queueFlags;
		queueFamilyDesc.timestampValidBits = queueFamilyProperty.timestampValidBits;
		queueFamilyDesc.minImageTransferGranularity = vk::FromVk(queueFamilyProperty.minImageTransferGranularity);
	}

	// where the device runs async compute (asked for: DeviceCreateDesc::asyncCompute) and the compute queue is a family
	// apart, the frame's resources are used by it and the graphics queue both (see DeviceLimits::asyncCompute), and its
	// passes read what the frame graph doesn't track (geometry, the BVHs, instances, textures, the environment): every
	// resource is shared concurrently by the device's families (the transfer family's too, which uploads them), as the
	// swapchain's images are where another family presents. elsewhere each is one family's at a time, the uploads
	// transferred to the graphics family. chosen as InternalCreateQueues chooses the queues' families, before the crash
	// reports' breadcrumbs buffer is made (every queue writes it)
	if (auto families = device::DedicatedFamilies(myQueueFamilyDescs); GetDesc().asyncCompute && families[1] != UINT32_MAX)
	{
		mySharedQueueFamilies = {families[0], families[1]};
		if (families[2] != UINT32_MAX)
			mySharedQueueFamilies.push_back(families[2]);
	}

	// // merge queue families if they have the same flags.
	// // only platform qf:s with same flags has been observed on is osx using moltenvk.
	// // unclear what the spec says about this.
	// for (auto prevIt = myQueueFamilyDescs.begin(), qfIt = std::next(prevIt); qfIt != myQueueFamilyDescs.end(); qfIt++)
	// {
	// 	if (prevIt->flags == qfIt->flags)
	// 	{
	// 		qfIt->queueCount += prevIt->queueCount;
	// 		qfIt = myQueueFamilyDescs.erase(prevIt);
	// 	}
	// }

	myAllocator = [this, &instance]
	{
		VmaVulkanFunctions functions{};
		functions.vkGetPhysicalDeviceProperties = vkGetPhysicalDeviceProperties;
		functions.vkGetPhysicalDeviceMemoryProperties = vkGetPhysicalDeviceMemoryProperties;
		functions.vkAllocateMemory = vkAllocateMemory;
		functions.vkFreeMemory = vkFreeMemory;
		functions.vkMapMemory = vkMapMemory;
		functions.vkUnmapMemory = vkUnmapMemory;
		functions.vkFlushMappedMemoryRanges = vkFlushMappedMemoryRanges;
		functions.vkInvalidateMappedMemoryRanges = vkInvalidateMappedMemoryRanges;
		functions.vkBindBufferMemory = vkBindBufferMemory;
		functions.vkBindImageMemory = vkBindImageMemory;
		functions.vkGetBufferMemoryRequirements = vkGetBufferMemoryRequirements;
		functions.vkGetImageMemoryRequirements = vkGetImageMemoryRequirements;
		functions.vkCreateBuffer = vkCreateBuffer;
		functions.vkDestroyBuffer = vkDestroyBuffer;
		functions.vkCreateImage = vkCreateImage;
		functions.vkDestroyImage = vkDestroyImage;
		// core since vulkan 1.1 and 1.3, in the fields vma names after their extensions
		functions.vkGetBufferMemoryRequirements2KHR = vkGetBufferMemoryRequirements2;
		functions.vkGetImageMemoryRequirements2KHR = vkGetImageMemoryRequirements2;
		functions.vkBindBufferMemory2KHR = vkBindBufferMemory2;
		functions.vkBindImageMemory2KHR = vkBindImageMemory2;
		functions.vkGetPhysicalDeviceMemoryProperties2KHR = vkGetPhysicalDeviceMemoryProperties2;
		functions.vkGetDeviceBufferMemoryRequirements = vkGetDeviceBufferMemoryRequirements;
		functions.vkGetDeviceImageMemoryRequirements = vkGetDeviceImageMemoryRequirements;

		// vma allocates device memory itself, in blocks: count them as it does
		VmaDeviceMemoryCallbacks memoryCallbacks{
			.pfnAllocate = [](VmaAllocator /*allocator*/, uint32_t /*memoryType*/, VkDeviceMemory memory, VkDeviceSize /*size*/, void* device)
			{ Track(static_cast<VkDevice>(device), VK_OBJECT_TYPE_DEVICE_MEMORY, memory, "VMA block"); },
			.pfnFree = [](VmaAllocator /*allocator*/, uint32_t /*memoryType*/, VkDeviceMemory memory, VkDeviceSize /*size*/, void* /*device*/)
			{ Untrack(VK_OBJECT_TYPE_DEVICE_MEMORY, memory); },
			.pUserData = myDevice};

		VmaAllocator allocator;
		VmaAllocatorCreateInfo allocatorInfo{};
		// the crash reports' breadcrumbs ring takes device coherent memory where there is some (see crashreport.cpp)
		allocatorInfo.flags = vk::crash::GetCapabilities().deviceCoherentMemory ? VMA_ALLOCATOR_CREATE_AMD_DEVICE_COHERENT_MEMORY_BIT : 0U;
		// buffers whose addresses are read (BufferUsage::kDeviceAddress: ray queries' acceleration structures and their inputs;
		// VMA then allocates all its memory with addresses)
		if (WantsRayQueries(GetPhysicalDevice()) && GetInstance().GetPhysicalDeviceInfo(GetPhysicalDevice()).deviceFeatures12Ex.bufferDeviceAddress == VK_TRUE)
			allocatorInfo.flags |= VMA_ALLOCATOR_CREATE_BUFFER_DEVICE_ADDRESS_BIT;
		allocatorInfo.vulkanApiVersion = kVulkanApiVersion;
		allocatorInfo.physicalDevice = GetDesc().physicalDevice;
        allocatorInfo.preferredLargeHeapBlockSize = 0; // 0 = default (256Mb)
		allocatorInfo.device = myDevice;
		allocatorInfo.instance = instance;
        allocatorInfo.pAllocationCallbacks = &instance.GetHostAllocationCallbacks();
		allocatorInfo.pVulkanFunctions = &functions;
		allocatorInfo.pDeviceMemoryCallbacks = &memoryCallbacks;
		vmaCreateAllocator(&allocatorInfo, &allocator);

		return allocator;
	}();

	vk::crash::Init(*this);
}

template <>
void Device<kVk>::Swap(Device& other) noexcept
{
	SuperType::Swap(other);
	std::swap(myDevice, other.myDevice);
	std::swap(myAllocator, other.myAllocator);
	std::swap(myQueueFamilyDescs, other.myQueueFamilyDescs);
	std::swap(mySharedQueueFamilies, other.mySharedQueueFamilies);
	std::swap(myQueues, other.myQueues);
	std::swap(myPipeline, other.myPipeline);
}

template <>
Device<kVk>::Device(Device&& other) noexcept
{
	Swap(other);
}

template <>
Device<kVk>& Device<kVk>::operator=(Device<kVk>&& other) noexcept
{
	Swap(other);
	return *this;
}

template <>
Device<kVk>::~Device()
{
	ZoneScopedN("~Device()");

	// it is the applications responsibility to wait and destroy all queues complete gpu execution before destroying the Device.

	if (!IsValid())
		return;

	if constexpr(SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
	{
		char* allocatorStatsJSON = nullptr;
		vmaBuildStatsString(myAllocator, &allocatorStatsJSON, 1U);
		std::println("{}", allocatorStatsJSON);
		vmaFreeStatsString(myAllocator, allocatorStatsJSON);
	}

	// members are only destroyed after this body has run, so release everything that owns device memory/objects
	// before the allocator and device go away
	myPipeline = Pipeline<kVk>{};
	myQueues.clear();
	vk::crash::Shutdown();

	vmaDestroyAllocator(myAllocator);
	Untrack(VK_OBJECT_TYPE_DEVICE, myDevice);
	vkDestroyDevice(myDevice, &GetInstance().GetHostAllocationCallbacks());
}

} // namespace rhi
