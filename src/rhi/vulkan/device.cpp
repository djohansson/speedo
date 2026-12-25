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
		.maxTimestampQueryCount = info.deviceProperties12Ex.driverID == VK_DRIVER_ID_MESA_KOSMICKRISP ? 4096U : UINT32_MAX,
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
		.asyncCompute = GetDesc().asyncCompute,
		.asyncComputeWork = GetDesc().asyncComputeWork};
}

template <>
std::string_view Device<kVk>::GetName() const
{
	return GetInstance().GetPhysicalDeviceInfo(GetPhysicalDevice()).deviceProperties.properties.deviceName;
}

template <>
Format Device<kVk>::FindSupportedFormat(std::span<const Format> candidates, ImageTiling tiling, FormatFeature features) const
{
	// (the 1.3 core's flags2, which name a storage write without a format apart: kStorageWrite)
	for (auto candidate : candidates)
	{
		VkFormatProperties3 properties3{.sType = VK_STRUCTURE_TYPE_FORMAT_PROPERTIES_3};
		VkFormatProperties2 properties{.sType = VK_STRUCTURE_TYPE_FORMAT_PROPERTIES_2, .pNext = &properties3};
		vkGetPhysicalDeviceFormatProperties2(GetPhysicalDevice(), vk::ToVk(candidate), &properties);
		auto supported = tiling == ImageTiling::kLinear ? properties.formatProperties.linearTilingFeatures : properties.formatProperties.optimalTilingFeatures;
		auto supported2 = tiling == ImageTiling::kLinear ? properties3.linearTilingFeatures : properties3.optimalTilingFeatures;
		if ((supported & vk::ToVk(features)) != vk::ToVk(features))
			continue;
		if (Any(features & FormatFeature::kStorageWrite) &&
			(supported2 & (VK_FORMAT_FEATURE_2_STORAGE_IMAGE_BIT | VK_FORMAT_FEATURE_2_STORAGE_WRITE_WITHOUT_FORMAT_BIT)) !=
				(VK_FORMAT_FEATURE_2_STORAGE_IMAGE_BIT | VK_FORMAT_FEATURE_2_STORAGE_WRITE_WITHOUT_FORMAT_BIT))
			continue;
		return candidate;
	}
	return Format::kUndefined;
}

template <>
void Device<kVk>::WaitIdle() const
{
	ZoneScopedN("Device::waitIdle");

	// each queue's own wait, under its lock (vkDeviceWaitIdle wants every queue the caller's alone, and other threads
	// submit: the loaders). a queue several queue types have, once
	std::vector<const Queue<kVk>*> waited;
	for (const auto& [type, queue] : myQueues)
	{
		if (std::ranges::contains(waited, queue.get()))
			continue;
		waited.push_back(queue.get());
		queue->WaitIdle();
	}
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
				[&supported](const VkPhysicalDevicePresentIdFeaturesKHR& featureVariant) { supported = featureVariant.presentId; },
				[&supported](const VkPhysicalDevicePresentWaitFeaturesKHR& featureVariant) { supported = featureVariant.presentWait; },
				[&supported](const VkPhysicalDevicePresentId2FeaturesKHR& featureVariant) { supported = featureVariant.presentId2; },
				[&supported](const VkPhysicalDevicePresentWait2FeaturesKHR& featureVariant) { supported = featureVariant.presentWait2; },
				[&supported](const VkPhysicalDevicePipelineBinaryFeaturesKHR& featureVariant) { supported = featureVariant.pipelineBinaries; }
			},
			*featureIt);
	return supported;
}

template <>
void Device<kVk>::InternalCreateQueues()
{
	ZoneScopedN("Device::InternalCreateQueues");

	// a queue for each of the families chosen (device::DedicatedFamilies, as the constructor chose the families the
	// resources are shared by): the family's first queue, the device being made with one a family
	constexpr std::array kQueueTypes{
		std::pair{kQueueTypeGraphics, "Graphics"}, std::pair{kQueueTypeCompute, "Compute"}, std::pair{kQueueTypeTransfer, "Transfer"}};
	const auto& queueFamilies = GetQueueFamilies();
	const auto families = device::DedicatedFamilies(queueFamilies);
	ENSUREF(families[0] != UINT32_MAX, "Failed to find a suitable graphics queue!");

	auto& queues = GetQueues();
	for (size_t typeIt = 0; typeIt < kQueueTypes.size(); typeIt++)
	{
		const auto [type, name] = kQueueTypes[typeIt];
		const uint32_t family = families[typeIt];
		if (family == UINT32_MAX)
			continue;

		// timestamps need a family with graphics or compute: the transfer family has neither
		const bool supportsProfiling = type != kQueueTypeTransfer && queueFamilies[family].timestampValidBits > 0;
		queues.emplace(
			type,
			std::make_shared<Queue<kVk>>(QueueCreateDesc<kVk>{
				CreateDeviceObjectCreateDesc(std::format("{} Queue", name)), 0, family, static_cast<uint32_t>(supportsProfiling)}));
	}

	// queue types without a dedicated queue have another type's, copied before it is added: a key added to the map may
	// move its values (unordered_dense keeps them in a vector), the one copied too

	// Alias compute to graphics queue if no dedicated compute queue is found.
	// This is valid as long as the graphics queue family supports compute operations, which is guaranteed by the Vulkan spec.
	if (families[1] == UINT32_MAX)
	{
		auto graphics = queues.at(kQueueTypeGraphics);
		queues.emplace(kQueueTypeCompute, std::move(graphics));
	}

	// Alias transfer to compute queue if no dedicated transfer queue is found.
	// This is valid as long as the compute queue family supports transfer operations, which is guaranteed by the Vulkan spec.
	if (families[2] == UINT32_MAX)
	{
		auto compute = queues.at(kQueueTypeCompute);
		queues.emplace(kQueueTypeTransfer, std::move(compute));
	}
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
		// one queue a family: a queue type's work is one queue's (see Queue)
		queuePriorities.resize(std::min<uint32_t>(queueFamilyProperty.queueCount, 1));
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
			 {physicalDeviceInfo.deviceFeatures14Ex.pushDescriptor, "pushDescriptor"},
			 // storage images written without a format (rhi::FormatFeature::kStorageWrite)
			 {physicalDeviceInfo.deviceFeatures.features.shaderStorageImageWriteWithoutFormat, "shaderStorageImageWriteWithoutFormat"}})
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

	// present ids and waits (see Swapchain::WaitPresent), whose features the instance chained where the device presents
	// (GetPhysicalDeviceInfo2): the second versions' too where it has them, which each swapchain takes as its surface
	// supports them (the first's promise every surface, which not every window system keeps)
	for (const char* extensionName : {VK_KHR_PRESENT_ID_EXTENSION_NAME, VK_KHR_PRESENT_WAIT_EXTENSION_NAME, VK_KHR_PRESENT_ID_2_EXTENSION_NAME, VK_KHR_PRESENT_WAIT_2_EXTENSION_NAME})
		if (instance.GetConfig().presentation && SupportsExtension(extensionName, GetDesc().physicalDevice))
			desiredExtensions.emplace_back(extensionName);
	if (instance.GetConfig().presentation)
		std::println(
			"present waits: {}",
			SupportsFeature(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_WAIT_2_FEATURES_KHR, instance) ? VK_KHR_PRESENT_WAIT_2_EXTENSION_NAME " where the surface has it"
			: SupportsFeature(VK_STRUCTURE_TYPE_PHYSICAL_DEVICE_PRESENT_WAIT_FEATURES_KHR, instance)	? VK_KHR_PRESENT_WAIT_EXTENSION_NAME
																										: "no");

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
