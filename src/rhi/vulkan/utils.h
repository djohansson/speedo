#pragma once

#include <rhi/deviceobject.h>
#include <rhi/types.h>
#include <rhi/vulkan/convert.h>

#include <span>
#include <string_view>
#include <type_traits>

// checked in every build, release included: an error (a lost device, out of memory, ...) writes a crash report and ends
// the process (see crashreport.h); another unexpected result (a timeout, suboptimal, ...) is logged, and traps in builds
// that profile. the optional argument is the queue the call was on (its checkpoints, in the report)
void OnCheckFailedDefault(VkResult result, uintptr_t count, ...);
#define VK_CHECK_RESULT_IMPL(Expression, ExpectedResult, FailCallback, ...) do \
{ \
	VkResult __result = (Expression); \
	if (__result != ExpectedResult) [[unlikely]] \
		FailCallback(__result, SIZEOF__VA_ARGS__(__VA_ARGS__) __VA_OPT__(,) __VA_ARGS__); \
} while(false)
#define VK_CHECK_RESULT(Expression, ExpectedResult, ...) \
	VK_CHECK_RESULT_IMPL(Expression, ExpectedResult, OnCheckFailedDefault __VA_OPT__(,) __VA_ARGS__)
#define VK_CHECK(Expression, ...) \
	VK_CHECK_RESULT_IMPL(Expression, VK_SUCCESS, OnCheckFailedDefault __VA_OPT__(,) __VA_ARGS__)

// the vulkan version the instance asks for and the devices must support: what it made core (dynamic rendering,
// synchronization2, the dynamic cull mode and front face, inline uniform blocks, push descriptors, ...) is called and
// enabled as core, rather than through extensions
inline constexpr uint32_t kVulkanApiVersion = VK_API_VERSION_1_4;

// the extensions' functions (what isn't core in kVulkanApiVersion)
extern PFN_vkWaitForPresentKHR gVkWaitForPresentKHR;
#if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
extern PFN_vkCreateDebugUtilsMessengerEXT gVkCreateDebugUtilsMessengerEXT;
extern PFN_vkDestroyDebugUtilsMessengerEXT gVkDestroyDebugUtilsMessengerEXT;
extern PFN_vkSetDebugUtilsObjectNameEXT gVkSetDebugUtilsObjectNameExt;
#endif
extern PFN_vkCmdSetCheckpointNV gVkCmdSetCheckpointNV;
extern PFN_vkGetQueueCheckpointData2NV gVkGetQueueCheckpointData2NV;
// ray queries' acceleration structures (null unless the device enables them, see WantsRayQueries)
extern PFN_vkCreateAccelerationStructureKHR gVkCreateAccelerationStructureKHR;
extern PFN_vkDestroyAccelerationStructureKHR gVkDestroyAccelerationStructureKHR;
extern PFN_vkGetAccelerationStructureBuildSizesKHR gVkGetAccelerationStructureBuildSizesKHR;
extern PFN_vkGetAccelerationStructureDeviceAddressKHR gVkGetAccelerationStructureDeviceAddressKHR;
extern PFN_vkCmdBuildAccelerationStructuresKHR gVkCmdBuildAccelerationStructuresKHR;
extern PFN_vkCmdWriteAccelerationStructuresPropertiesKHR gVkCmdWriteAccelerationStructuresPropertiesKHR;
extern PFN_vkCmdCopyAccelerationStructureKHR gVkCmdCopyAccelerationStructureKHR;
// pipelines' binaries (null unless the device enables VK_KHR_pipeline_binary, see rhi/vulkan/pipelinebinaries.h)
extern PFN_vkGetPipelineKeyKHR gVkGetPipelineKeyKHR;
extern PFN_vkCreatePipelineBinariesKHR gVkCreatePipelineBinariesKHR;
extern PFN_vkDestroyPipelineBinaryKHR gVkDestroyPipelineBinaryKHR;
extern PFN_vkGetPipelineBinaryDataKHR gVkGetPipelineBinaryDataKHR;
extern PFN_vkReleaseCapturedPipelineDataKHR gVkReleaseCapturedPipelineDataKHR;
// pipelines' statistics (null unless the device enables VK_KHR_pipeline_executable_properties: SPEEDO_PIPELINE_STATISTICS=1)
extern PFN_vkGetPipelineExecutablePropertiesKHR gVkGetPipelineExecutablePropertiesKHR;
extern PFN_vkGetPipelineExecutableStatisticsKHR gVkGetPipelineExecutableStatisticsKHR;

// tracks (and names) a vulkan object, or stops tracking it, see rhi::TrackObject/TrackInstanceObject
template <typename HandleT>
[[nodiscard]] constexpr uint64_t ToObjectHandle(HandleT handle) noexcept
{
	if constexpr (std::is_pointer_v<HandleT>)
		return reinterpret_cast<uint64_t>(handle);
	else
		return static_cast<uint64_t>(handle);
}
template <typename HandleT>
void Track(VkDevice device, VkObjectType type, HandleT handle, std::string_view name)
{
	rhi::TrackObject<kVk>(device, type, ToObjectHandle(handle), name);
}
template <typename HandleT>
void TrackInstance(VkObjectType type, HandleT handle, std::string_view name)
{
	rhi::TrackInstanceObject<kVk>(type, ToObjectHandle(handle), name);
}
template <typename HandleT>
void Untrack(VkObjectType type, HandleT handle)
{
	rhi::UntrackObject<kVk>(type, ToObjectHandle(handle));
}

void InitInstanceExtensions(VkInstance instance);
void InitDeviceExtensions(VkDevice device);

[[nodiscard]] bool SupportsExtension(const char* extensionName, VkInstance device);
[[nodiscard]] bool SupportsExtension(const char* extensionName, VkPhysicalDevice device);
// whether the application asks for ray queries: unless SPEEDO_RAY_QUERY=0 (whether the shaders use them is the scene's
// choice: the BVHs by default on macOS, where Metal's ray tracing restarts the gpu now and then, see utils.cpp)
[[nodiscard]] bool RayQueriesEnabled();
// whether a device is made with ray queries (VK_KHR_ray_query, its acceleration structures and their deferred host
// operations, see DeviceLimits::rayQuery): where it has the extensions and they are asked for (RayQueriesEnabled)
[[nodiscard]] bool WantsRayQueries(VkPhysicalDevice device);

template <typename T>
[[nodiscard]] extern bool SupportsFeature(const T& feature);

[[nodiscard]] bool HasColorComponent(VkFormat format);
[[nodiscard]] bool HasStencilComponent(VkFormat format);
[[nodiscard]] bool HasDepthComponent(VkFormat format);

// (rhi's formats' aspects, HasColorComponent, HasDepthComponent, HasStencilComponent and AspectOf, are rhi's vocabulary:
// argument-dependent lookup finds them for an rhi::Format)

[[nodiscard]] uint32_t
FindMemoryType(VkPhysicalDevice device, uint32_t typeFilter, VkMemoryPropertyFlags properties);

[[nodiscard]] VkFormat
FindSupportedFormat(
	VkPhysicalDevice device,
	std::span<const VkFormat> candidates,
	VkImageTiling tiling,
	VkFormatFeatureFlags features);

void CopyBuffer(
	VkCommandBuffer commandBuffer, VkBuffer srcBuffer, VkBuffer dstBuffer, VkDeviceSize size);

// a buffer's or image's sharing (VkBufferCreateInfo's, VkImageCreateInfo's): concurrent by sharedFamilies where there are
// any (rhi::Device::GetSharedQueueFamilies, which outlive the info), else exclusive to one family at a time
template <typename CreateInfo>
void SetSharing(CreateInfo& info, std::span<const uint32_t> sharedFamilies)
{
	info.sharingMode = sharedFamilies.empty() ? VK_SHARING_MODE_EXCLUSIVE : VK_SHARING_MODE_CONCURRENT;
	info.queueFamilyIndexCount = static_cast<uint32_t>(sharedFamilies.size());
	info.pQueueFamilyIndices = sharedFamilies.empty() ? nullptr : sharedFamilies.data();
}

// (sharedFamilies: see SetSharing)
[[nodiscard]] std::tuple<VkBuffer, VmaAllocation> CreateBuffer(
	VmaAllocator allocator,
	VkDeviceSize size,
	VkBufferUsageFlags usage,
	VkMemoryPropertyFlags flags,
	const char* debugName,
	std::span<const uint32_t> sharedFamilies);

[[nodiscard]] std::tuple<VkBuffer, VmaAllocation> CreateBuffer(
	VkCommandBuffer commandBuffer,
	VmaAllocator allocator,
	VkBuffer stagingBuffer,
	VkDeviceSize bufferSize,
	VkBufferUsageFlags usage,
	VkMemoryPropertyFlags memoryFlags,
	const char* debugName,
	std::span<const uint32_t> sharedFamilies);

// an image of one array layer and sample: a volume (VK_IMAGE_TYPE_3D) if extent.depth is more than 1, else 2D
[[nodiscard]] VkImageCreateInfo ImageCreateInfo(
	VkExtent3D extent,
	uint32_t mipLevels,
	VkFormat format,
	VkImageTiling tiling,
	VkImageUsageFlags usage,
	VkImageLayout initialLayout,
	std::span<const uint32_t> sharedFamilies);

// a buffer or image placed at offset in allocation (which they don't own: Destroy* them with a null allocation), and
// what such an image or buffer needs of the memory, from a temporary one
[[nodiscard]] VkBuffer CreateAliasingBuffer(
	VmaAllocator allocator,
	VmaAllocation allocation,
	VkDeviceSize offset,
	VkDeviceSize size,
	VkBufferUsageFlags usage,
	const char* debugName,
	std::span<const uint32_t> sharedFamilies);
[[nodiscard]] VkMemoryRequirements
GetBufferMemoryRequirements(VmaAllocator allocator, VkDeviceSize size, VkBufferUsageFlags usage, std::span<const uint32_t> sharedFamilies);
[[nodiscard]] VkImage CreateAliasingImage(
	VmaAllocator allocator, VmaAllocation allocation, VkDeviceSize offset, const VkImageCreateInfo& info, const char* debugName);
[[nodiscard]] VkMemoryRequirements GetImageMemoryRequirements(VmaAllocator allocator, const VkImageCreateInfo& info);

// destroy what the Create* functions in this file created (they track the objects, see Track)
void DestroyBuffer(VmaAllocator allocator, VkBuffer buffer, VmaAllocation memory);
void DestroyImage(VmaAllocator allocator, VkImage image, VmaAllocation memory);
void DestroyImageView(VkDevice device, const VkAllocationCallbacks* hostAllocationCallbacks, VkImageView imageView);
void DestroyFramebuffer(VkDevice device, const VkAllocationCallbacks* hostAllocator, VkFramebuffer framebuffer);
void DestroyRenderPass(VkDevice device, const VkAllocationCallbacks* hostAllocator, VkRenderPass renderPass);

[[nodiscard]] std::tuple<VkBuffer, VmaAllocation> CreateStagingBuffer(
	VmaAllocator allocator,
	const void* srcData,
	size_t srcDataSize,
	const char* debugName);

// the command buffers of a family without graphics (a dedicated compute family's): a barrier there takes no graphics
// stages, nor their accesses (ComputeOnlyStages). noted as their pool allocates them, forgotten as it frees them
void NoteComputeOnly(std::span<const VkCommandBuffer> handles);
void ForgetComputeOnly(std::span<const VkCommandBuffer> handles);
[[nodiscard]] bool IsComputeOnly(VkCommandBuffer handle);
// a barrier's side as such a command buffer takes it: the graphics stages and their accesses left out (the graphics
// queue's work, which the semaphores between the queues order); a shader stage left out is the compute shader's, which
// such a queue's shaders are
void ComputeOnlyStages(VkPipelineStageFlags2& stages, VkAccessFlags2& access);

// the barrier of an image's move between layouts, levelCount mip levels from baseMipLevel, on commandBuffer (a compute
// family's takes its stages and accesses as ComputeOnlyStages makes them)
[[nodiscard]] VkImageMemoryBarrier2 ImageLayoutBarrier(
	VkCommandBuffer commandBuffer,
	VkImage image,
	VkImageLayout oldLayout,
	VkImageLayout newLayout,
	uint32_t baseMipLevel,
	uint32_t levelCount,
	VkImageAspectFlags aspectFlags);
// that barrier recorded alone
void TransitionImageLayout(
	VkCommandBuffer commandBuffer,
	VkImage image,
	VkFormat format,
	VkImageLayout oldLayout,
	VkImageLayout newLayout,
	uint32_t mipLevels,
	VkImageAspectFlags aspectFlags);
// the same for levelCount mip levels from baseMipLevel
void TransitionImageLayout(
	VkCommandBuffer commandBuffer,
	VkImage image,
	VkImageLayout oldLayout,
	VkImageLayout newLayout,
	uint32_t baseMipLevel,
	uint32_t levelCount,
	VkImageAspectFlags aspectFlags);

// an image of info in memory of its own, with memoryFlags
[[nodiscard]] std::tuple<VkImage, VmaAllocation> CreateImage(
	VmaAllocator allocator, const VkImageCreateInfo& info, VkMemoryPropertyFlags memoryFlags, const char* debugName);

[[nodiscard]] VkImageView CreateImageView(
	VkDevice device,
	const VkAllocationCallbacks* hostAllocationCallbacks,
	VkImageViewCreateFlags flags,
	VkImage image,
	VkFormat format,
	VkImageAspectFlags aspectFlags,
	uint32_t mipLevels,
	std::string_view debugName = {},
	VkComponentMapping components = {},
	uint32_t baseMipLevel = 0,
	VkImageViewType viewType = VK_IMAGE_VIEW_TYPE_2D);

[[nodiscard]] VkFramebuffer CreateFramebuffer(
	VkDevice device,
	const VkAllocationCallbacks* hostAllocator,
	VkRenderPass renderPass,
	uint32_t attachmentCount,
	const VkImageView* attachments,
	uint32_t width,
	uint32_t height,
	uint32_t layers,
	std::string_view debugName = {});

[[nodiscard]] VkRenderPass CreateRenderPass(
	VkDevice device,
	const VkAllocationCallbacks* hostAllocator,
	std::span<const VkAttachmentDescription2> attachments,
	std::span<const VkSubpassDescription2> subpasses,
	std::span<const VkSubpassDependency2> subpassDependencies,
	std::string_view debugName = {});

[[nodiscard]] VkRenderPass CreateRenderPass(
	VkDevice device,
	const VkAllocationCallbacks* hostAllocator,
	VkPipelineBindPoint bindPoint,
	VkFormat colorFormat,
	VkAttachmentLoadOp colorLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE,
	VkAttachmentStoreOp colorStoreOp = VK_ATTACHMENT_STORE_OP_STORE,
	VkImageLayout colorInitialLayout = VK_IMAGE_LAYOUT_UNDEFINED,
	VkImageLayout colorFinalLayout = VK_IMAGE_LAYOUT_PRESENT_SRC_KHR,
	VkFormat depthFormat = VK_FORMAT_UNDEFINED,
	VkAttachmentLoadOp depthLoadOp = VK_ATTACHMENT_LOAD_OP_DONT_CARE,
	VkAttachmentStoreOp depthStoreOp = VK_ATTACHMENT_STORE_OP_DONT_CARE,
	VkImageLayout depthInitialLayout = VK_IMAGE_LAYOUT_UNDEFINED,
	VkImageLayout depthFinalLayout = VK_IMAGE_LAYOUT_DEPTH_STENCIL_ATTACHMENT_OPTIMAL);

[[nodiscard]] VkSurfaceKHR CreateSurface(VkInstance instance, const VkAllocationCallbacks* hostAllocator, WindowHandle handle);
