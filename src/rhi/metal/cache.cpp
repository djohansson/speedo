#include <rhi/metal/cache.h>

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <print>
#include <string>
#include <system_error>

#include <limits.h>
#include <unistd.h>

namespace rhi::metal
{

namespace cache
{

// what libSystem appends to the user's cache and temporary folders as it names them (confstr), read each time
constexpr const char* kFolderVariable = "DIRHELPER_USER_DIR_SUFFIX";
constexpr const char* kFolder = "speedo";
// a file of Metal's this large (of the 1 GB or so it fills them to) is nearly full
constexpr uint64_t kFullFileByteCount = 900ULL << 20U;

} // namespace cache

void ConfigureCache()
{
	using namespace cache;

	// (set already: the user's own, or the process that started this one's)
	if (const char* set = std::getenv(kFolderVariable); set == nullptr || *set == '\0')
		setenv(kFolderVariable, kFolder, 1);
	else if (std::string(set) != kFolder)
		return;

	std::string folder(PATH_MAX, '\0');
	const size_t length = confstr(_CS_DARWIN_USER_CACHE_DIR, folder.data(), folder.size());
	if (length == 0 || length > folder.size())
		return;
	folder.resize(length - 1);
	// (never the folder every program shares, should the variable not have been taken)
	const auto path = std::filesystem::path(folder).lexically_normal();
	if (path.filename() != kFolder && path.parent_path().filename() != kFolder)
		return;

	uint64_t largest = 0;
	uint64_t total = 0;
	std::error_code error;
	for (auto it = std::filesystem::recursive_directory_iterator(path, error); !error && it != std::filesystem::recursive_directory_iterator();
		 it.increment(error))
	{
		std::error_code entryError;
		if (!it->is_regular_file(entryError))
			continue;
		if (auto byteCount = it->file_size(entryError); !entryError)
		{
			largest = std::max<uint64_t>(largest, byteCount);
			total += byteCount;
		}
	}
	if (largest < kFullFileByteCount)
		return;
	// what it holds alone: the folder stays, named by the processes that use it now (one with a file open keeps it)
	for (auto it = std::filesystem::directory_iterator(path, error); !error && it != std::filesystem::directory_iterator(); it.increment(error))
	{
		std::error_code entryError;
		std::filesystem::remove_all(it->path(), entryError);
	}
	std::println("Metal's shader cache: {} held {} MB, a file of it nearly full, emptied", path.string(), total >> 20U);
}

} // namespace rhi::metal
