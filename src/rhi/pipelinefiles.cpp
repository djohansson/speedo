#include <rhi/pipelinefiles.h>

#include <core/file.h>

#include <algorithm>
#include <chrono>
#include <format>
#include <random>
#include <system_error>
#include <vector>

namespace rhi::pipeline
{

std::string PipelineFileName(uint64_t key, std::string_view extension)
{
	return std::format("{:016x}{}", key, extension);
}

void WriteReplacing(const std::filesystem::path& path, std::span<const std::byte> bytes)
{
	std::random_device random;
	auto temporary = path;
	temporary += std::format(".{:08x}", random());
	std::error_code error;
	if (core::file::Write(temporary, bytes))
	{
		std::filesystem::rename(temporary, path, error);
		if (!error)
			return;
	}
	std::filesystem::remove(temporary, error);
}

void NoteUse(const std::filesystem::path& path)
{
	std::error_code error;
	std::filesystem::last_write_time(path, std::filesystem::file_time_type::clock::now(), error);
}

uint64_t EvictLeastRecentlyUsed(const std::filesystem::path& directory, std::string_view extension, uint64_t byteCount)
{
	struct Entry
	{
		std::filesystem::path path;
		uint64_t size = 0;
		std::filesystem::file_time_type time;
	};
	std::vector<Entry> entries;
	uint64_t total = 0;
	std::error_code error;
	const auto now = std::filesystem::file_time_type::clock::now();
	for (auto it = std::filesystem::directory_iterator(directory, error); !error && it != std::filesystem::directory_iterator(); it.increment(error))
	{
		std::error_code entryError;
		if (!it->is_regular_file(entryError))
			continue;
		auto size = it->file_size(entryError);
		auto time = it->last_write_time(entryError);
		if (entryError)
			continue;
		// a write that didn't finish (one in flight, another thread's or process's, is younger)
		if (it->path().extension() != extension)
		{
			if (now - time > std::chrono::minutes(10))
				std::filesystem::remove(it->path(), entryError);
			continue;
		}
		entries.push_back({.path = it->path(), .size = size, .time = time});
		total += size;
	}
	if (total <= byteCount)
		return total;
	std::ranges::sort(entries, {}, &Entry::time);
	for (const auto& entry : entries)
	{
		if (total <= byteCount / 4 * 3)
			break;
		if (std::filesystem::remove(entry.path, error))
			total -= entry.size;
	}
	return total;
}

} // namespace rhi::pipeline
