#pragma once

#include <rhi/vulkan/utils.h>

#include <core/std_extra.h>

#include <array>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <span>

// the pipelines kept on disk where the device has no pipeline binaries (see rhi/vulkan/pipelinebinaries.h): a
// VkPipelineCache of its own for each, its data in a file of its own (rhi/pipelinefiles.h). a cache's data is all or
// nothing, a pipeline once made stays in it, so one cache for all of them could only grow until it was started over whole,
// and every run read and wrote all of it. the backend's own (not part of rhi's api)
namespace rhi::pipeline
{

class CacheStore final
{
public:
	// the caches in directory, made if it isn't there; properties name the driver whose they are (a file of another's is
	// left out, and written again)
	CacheStore(
		std::filesystem::path directory, VkDevice device, const VkAllocationCallbacks* allocator, const VkPhysicalDeviceProperties& properties);

	// the pipeline create makes with the cache it is given: key's file's, or an empty one, whose data is kept if the
	// pipeline wasn't in it. the key names the file alone, the driver what in it is the pipeline's: two pipelines of one
	// key share the file, and one whose state changed under its key is made again. any thread
	[[nodiscard]] VkPipeline Create(uint64_t key, core::std_extra::function_ref<VkPipeline(VkPipelineCache)> create) const;

	// the least recently used files removed past byteCount (EvictLeastRecentlyUsed); returns how many bytes are left
	[[maybe_unused]] uint64_t Evict(uint64_t byteCount) const;

	[[nodiscard]] const std::filesystem::path& GetDirectory() const noexcept { return myDirectory; }

private:
	[[nodiscard]] bool InternalIsOfDriver(std::span<const std::byte> data) const;

	std::filesystem::path myDirectory;
	VkDevice myDevice{};
	const VkAllocationCallbacks* myAllocator = nullptr;
	uint32_t myVendorId = 0;
	uint32_t myDeviceId = 0;
	std::array<uint8_t, VK_UUID_SIZE> myUuid{};
};

} // namespace rhi::pipeline
