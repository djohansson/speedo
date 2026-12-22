#include <rhi/pipelinefiles.h>
#include <rhi/vulkan/pipelinecache.h>

#include <core/file.h>

#include <cstring>
#include <string_view>
#include <system_error>
#include <utility>
#include <vector>

namespace rhi::pipeline
{

namespace cachestore
{

constexpr std::string_view kExtension = ".cache";

} // namespace cachestore

CacheStore::CacheStore(
	std::filesystem::path directory, VkDevice device, const VkAllocationCallbacks* allocator, const VkPhysicalDeviceProperties& properties)
	: myDirectory(std::move(directory))
	, myDevice(device)
	, myAllocator(allocator)
	, myVendorId(properties.vendorID)
	, myDeviceId(properties.deviceID)
{
	std::memcpy(myUuid.data(), properties.pipelineCacheUUID, myUuid.size());
	std::error_code error;
	std::filesystem::create_directories(myDirectory, error);
}

bool CacheStore::InternalIsOfDriver(std::span<const std::byte> data) const
{
	VkPipelineCacheHeaderVersionOne header{};
	if (data.size() < sizeof(header))
		return false;
	std::memcpy(&header, data.data(), sizeof(header));
	return header.headerVersion == VK_PIPELINE_CACHE_HEADER_VERSION_ONE && header.vendorID == myVendorId && header.deviceID == myDeviceId &&
		   std::memcmp(header.pipelineCacheUUID, myUuid.data(), myUuid.size()) == 0;
}

VkPipeline CacheStore::Create(uint64_t key, core::std_extra::function_ref<VkPipeline(VkPipelineCache)> create) const
{
	const auto path = myDirectory / PipelineFileName(key, cachestore::kExtension);
	VkPipelineCache cache = VK_NULL_HANDLE;
	size_t loadedByteCount = 0;
	{
		VkPipelineCacheCreateInfo info{.sType = VK_STRUCTURE_TYPE_PIPELINE_CACHE_CREATE_INFO};
		auto file = core::file::Map(path);
		if (file)
			if (std::span<const std::byte> data(file->data(), file->size()); InternalIsOfDriver(data))
			{
				loadedByteCount = data.size();
				info.initialDataSize = data.size();
				info.pInitialData = data.data();
			}
		VK_CHECK(vkCreatePipelineCache(myDevice, &info, myAllocator, &cache));
		// (the file unmapped here: a mapped one can't be replaced on Windows)
	}

	VkPipeline pipeline = create(cache);

	// as large as it was read: the pipeline came from it
	size_t byteCount = 0;
	VK_CHECK(vkGetPipelineCacheData(myDevice, cache, &byteCount, nullptr));
	if (byteCount == loadedByteCount)
		NoteUse(path);
	else
	{
		std::vector<std::byte> data(byteCount);
		if (vkGetPipelineCacheData(myDevice, cache, &byteCount, data.data()) == VK_SUCCESS)
			WriteReplacing(path, std::span(data).first(byteCount));
	}
	vkDestroyPipelineCache(myDevice, cache, myAllocator);
	return pipeline;
}

uint64_t CacheStore::Evict(uint64_t byteCount) const
{
	return EvictLeastRecentlyUsed(myDirectory, cachestore::kExtension, byteCount);
}

} // namespace rhi::pipeline
