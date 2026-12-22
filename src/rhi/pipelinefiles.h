#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <span>
#include <string>
#include <string_view>

// the pipelines a backend keeps on disk a file each (Vulkan's binaries or caches), in a directory of the profile: a run
// reads the files of the pipelines it makes and no others, a file's time is its last use, and past a size the least
// recently used go. the backend's own (not part of rhi's api)
namespace rhi::pipeline
{

// the most a directory of them holds (the user's call, 2026-12-22): one version of the shaders' kernels are 650 to 820 MB
// on KosmicKrisp, and a file costs a run nothing until its pipeline is made, unlike a cache loaded whole
// (kPipelineCacheByteCount)
inline constexpr uint64_t kPipelineFilesByteCount = 2ULL << 30U;

// a pipeline's file name of its key (16 hex digits) and the extension, which has its dot
[[nodiscard]] std::string PipelineFileName(uint64_t key, std::string_view extension);

// bytes written beside path and put in its place at once: another thread or process never reads half of it. a write that
// fails leaves none: the pipeline is made again next time
void WriteReplacing(const std::filesystem::path& path, std::span<const std::byte> bytes);

// a pipeline was made from path's file: its time, which EvictLeastRecentlyUsed goes by
void NoteUse(const std::filesystem::path& path);

// the least recently used of directory's files of extension removed while they hold more than byteCount, to three quarters
// of it (so that the next runs' new ones don't each evict again), and what writes that didn't finish left; returns how many
// bytes they hold
[[maybe_unused]] uint64_t EvictLeastRecentlyUsed(const std::filesystem::path& directory, std::string_view extension, uint64_t byteCount);

} // namespace rhi::pipeline
