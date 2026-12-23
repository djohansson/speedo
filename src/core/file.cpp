#include <core/file.h>

#include <core/application.h>
#include <core/assert.h>//NOLINT(modernize-deprecated-headers)

#include <algorithm>
#include <cstring>
#include <ctime>
#include <chrono>
#include <format>
#include <print>
#include <random>

#include <core/uuids_extra.h>

#if defined(__APPLE__) || defined(__linux__)
#include <fcntl.h>
#endif
#if defined(__APPLE__)
#include <mach-o/dyld.h>
#endif

namespace core
{

namespace file
{

namespace detail
{

const char* ToString(AssetManifestErrorCode code) noexcept
{
	switch (code)
	{
	case AssetManifestErrorCode::kMissing: return "Missing";
	case AssetManifestErrorCode::kInvalidLocation: return "InvalidLocation";
	case AssetManifestErrorCode::kInvalidSourceFile: return "InvalidSourceFile";
	case AssetManifestErrorCode::kInvalidCacheFile: return "InvalidCacheFile";
	case AssetManifestErrorCode::kInvalidDependencyFile: return "InvalidDependencyFile";
	}

	return "Unknown";
}

} // namespace detail

std::expected<std::string, std::error_code>
GetTimeStamp(const std::filesystem::path& filePath) noexcept
{
	ZoneScoped;

	std::error_code error;

	std::time_t timestamp = std::chrono::duration_cast<std::chrono::seconds>(std::chrono::duration_cast<std::chrono::milliseconds>(
		std::filesystem::last_write_time(filePath, error).time_since_epoch())).count();

	if (error)
		return std::unexpected(error);
	
	static constexpr size_t kBufferSize = 80;
	std::array<char, kBufferSize> buffer;

	// (into a struct of its own: std::localtime's is one static struct for every thread, which the asset loads' tasks,
	// each reading its file's time, overwrote under each other, a data race tsan reported on the CI's tsan build)
	std::tm local{};
#if defined(_WIN32)
	bool converted = localtime_s(&local, &timestamp) == 0;
#else
	bool converted = localtime_r(&timestamp, &local) != nullptr;
#endif

	if (!converted)
		return std::unexpected(std::make_error_code(std::errc::invalid_argument));

	auto timeStrSize = std::strftime(buffer.data(), buffer.size(), "%c", &local);

	if (timeStrSize == 0)
		return std::unexpected(std::make_error_code(std::errc::invalid_argument));

	return std::string(buffer.data(), timeStrSize);
}

std::expected<std::filesystem::path, std::error_code>
GetCanonicalPath(const char* pathStr, const char* defaultPathStr, bool createIfMissing) noexcept
{
	ENSURE(defaultPathStr != nullptr);

	std::error_code error;

	auto path = std::filesystem::path((pathStr != nullptr) ? pathStr : defaultPathStr);

	if (createIfMissing && !std::filesystem::exists(path, error) && !error)
		std::filesystem::create_directories(path, error);
	
	if (error)
		return std::unexpected(error);

	//ASSERT(std::filesystem::is_directory(path, error));

	path = std::filesystem::canonical(path, error);

	if (error)
		return std::unexpected(error);

	return path;
}

std::expected<std::filesystem::path, std::error_code> GetExecutablePath() noexcept
{
	std::error_code error;
#if defined(_WIN32)
	std::wstring buffer(MAX_PATH, L'\0');
	for (;;)
	{
		auto length = GetModuleFileNameW(nullptr, buffer.data(), static_cast<DWORD>(buffer.size()));
		if (length == 0)
			return std::unexpected(std::error_code(static_cast<int>(GetLastError()), std::system_category()));
		if (length < buffer.size())
		{
			buffer.resize(length);
			break;
		}
		buffer.resize(buffer.size() * 2);
	}
	auto path = std::filesystem::path(buffer);
#elif defined(__APPLE__)
	uint32_t size = 0;
	_NSGetExecutablePath(nullptr, &size);
	std::string buffer(size, '\0');
	if (_NSGetExecutablePath(buffer.data(), &size) != 0)
		return std::unexpected(std::make_error_code(std::errc::filename_too_long));
	auto path = std::filesystem::path(buffer.c_str());
#else
	auto path = std::filesystem::read_symlink("/proc/self/exe", error);
	if (error)
		return std::unexpected(error);
#endif
	path = std::filesystem::canonical(path, error);
	if (error)
		return std::unexpected(error);
	return path;
}

std::filesystem::path GetUserDataPath(std::string_view name)
{
	auto fromEnvironment = [](const char* variable) -> std::filesystem::path
	{
		const char* value = std::getenv(variable);
		return (value != nullptr && *value != '\0') ? std::filesystem::path(value) : std::filesystem::path();
	};
#if defined(_WIN32)
	auto base = fromEnvironment("LOCALAPPDATA");
	if (base.empty())
		base = fromEnvironment("APPDATA");
	return base / name;
#elif defined(__APPLE__)
	return fromEnvironment("HOME") / "Library/Application Support" / name;
#else
	auto base = fromEnvironment("XDG_DATA_HOME");
	if (base.empty())
		base = fromEnvironment("HOME") / ".local/share";
	return base / name;
#endif
}

std::expected<Record, std::error_code> LoadAsset(
	const std::filesystem::path& assetFilePath,
	LoadFn loadSourceFileFn,
	LoadFn loadBinaryCacheFn,
	SaveFn saveBinaryCacheFn,
	const std::string& parameterHash,
	DependenciesFn dependenciesFn,
	std::atomic_uint8_t* progressOut,
	CancelledFn cancelled)
{
	using namespace detail;
	
	ZoneScoped;

	auto rootPath = std::get<std::filesystem::path>(Application::Get()->GetEnv().variables["RootPath"]);
	auto cacheDir = std::get<std::filesystem::path>(Application::Get()->GetEnv().variables["UserProfilePath"]);
	auto cacheDirStatus = std::filesystem::status(cacheDir);
	if (!std::filesystem::exists(cacheDirStatus) ||
		!std::filesystem::is_directory(cacheDirStatus))
		std::filesystem::create_directories(cacheDir);

	std::error_code error;
	auto relativePath = std::filesystem::relative(assetFilePath, rootPath, error);
	if (error)
		return std::unexpected(error);

	// assets outside the root (e.g. opened from anywhere with the file dialog) would otherwise put their manifest
	// outside the cache directory, so they go under external/ by their absolute path
	if (relativePath.empty() || *relativePath.begin() == "..")
		relativePath = std::filesystem::path("external") / std::filesystem::absolute(assetFilePath, error).relative_path();
	if (error)
		return std::unexpected(error);

	std::filesystem::path manifestPath(cacheDir / relativePath);

	manifestPath /= parameterHash + ".manifest.bin";

	auto manifestStatus = std::filesystem::status(manifestPath);

	// importing reports progress (0-255) as: hashing the source file up to kImportBegin, then the import itself
	// (loadSourceFileFn and saveBinaryCacheFn, which should leave room for the rest), then hashing the cache file it saved
	// up to kCacheHashEnd. loading a cached asset leaves all of it to loadBinaryCacheFn.
	static constexpr uint8_t kImportBegin = 32;
	static constexpr uint8_t kCacheHashEnd = 255;

	auto importSourceFile = [&cacheDir, &manifestPath, &assetFilePath, &loadSourceFileFn, &saveBinaryCacheFn, &dependenciesFn, progressOut, &cancelled]() -> std::expected<AssetManifest, std::error_code>
	{
		ZoneScopedN("LoadAsset::importSourceFile");

		auto uuid = uuids::NewUuid();
		auto uuidStr = uuids::to_string(uuid);

		std::error_code error;

		auto parentPath = manifestPath.parent_path();
		auto parentPathStatus = std::filesystem::status(parentPath);
		if (!std::filesystem::exists(parentPathStatus) ||
			!std::filesystem::is_directory(parentPathStatus))
			std::filesystem::create_directories(parentPath, error);

		if (error)
			return std::unexpected(error);

		// the manifest is written apart and renamed into its place once complete: another load of the same asset (e.g.
		// the file browser's preview and opening it, a double click apart) must never see one half written. it mapped the
		// empty manifest an import had just created, failed, and the model wasn't loaded. beside the cache file rather
		// than the manifest: a longer manifest path can pass MAX_PATH (the executables aren't long path aware)
		auto cachePath = cacheDir / uuidStr;
		auto manifestTempPath = cacheDir / std::format("{}.manifest", uuidStr);

		auto manifestFile = mio_extra::resizeable_mmap_sink<std::byte>();
		manifestFile.map(manifestTempPath.string(), error);

		if (error)
			return std::unexpected(error);

		// a failed (e.g. cancelled) import leaves neither a manifest nor an orphaned cache file behind
		auto fail = [&manifestFile, &manifestTempPath, &cachePath](std::error_code failure)
		{
			manifestFile.unmap();
			std::error_code ignored;
			std::filesystem::remove(manifestTempPath, ignored);
			std::filesystem::remove(cachePath, ignored);
			return std::unexpected(failure);
		};

		auto asset = LoadBinary<true>(
			assetFilePath, loadSourceFileFn, {.value = progressOut, .end = kImportBegin, .cancelled = cancelled});
		if (!asset)
			return fail(asset.error());

		auto cache = SaveBinary<true>(
			cachePath, saveBinaryCacheFn, {.value = progressOut, .end = kCacheHashEnd, .cancelled = cancelled});
		if (!cache)
			return fail(cache.error());

		AssetManifest manifest{.assetFileInfo = asset.value(), .cacheFileInfo=cache.value()};

		for (const auto& dependencyPath : dependenciesFn())
		{
			// a dependency that can't be read can't be checked either, so it is left out rather than failing the load
			if (auto dependency = GetRecord<true>(dependencyPath); dependency)
				manifest.dependencyFileInfos.emplace_back(std::move(dependency.value()));
			else
				std::println(stderr, "Failed to record asset dependency: \"{}\"", dependencyPath.string());
		}

		auto outStream = zpp::bits::out(manifestFile, zpp::bits::no_fit_size{}, zpp::bits::no_enlarge_overflow{});

		if (auto result = outStream(manifest); failure(result))
			return fail(std::make_error_code(result));

		manifestFile.truncate(outStream.position(), error);

		if (error)
			return fail(error);

		manifestFile.unmap();

		// a concurrent import of the same asset that published first wins (it may be being read, which windows doesn't
		// rename over): this one's files go, and its result, already loaded, is still good
		std::error_code ignored;
		if (std::filesystem::exists(manifestPath, ignored))
			error = std::make_error_code(std::errc::file_exists);
		else
			std::filesystem::rename(manifestTempPath, manifestPath, error);
		if (error)
		{
			std::filesystem::remove(manifestTempPath, ignored);
			std::filesystem::remove(cachePath, ignored);
		}

		return manifest;
	};

	std::expected<AssetManifest, AssetManifestError> manifest;

	if (std::filesystem::exists(manifestStatus) && std::filesystem::is_regular_file(manifestStatus))
	{
		ZoneScopedN("LoadAsset::LoadAssetManifest");

		// one that can't be mapped (e.g. left empty by an older version or a crash) is reimported
		auto manifestFile = mio::basic_mmap_source<std::byte>();
		manifestFile.map(manifestPath.string(), error);

		if (error)
			manifest = std::unexpected(error);
		else
			manifest = LoadAssetManifest<false>(
				std::span<const std::byte>(manifestFile.data(), manifestFile.size()),
				[](std::span<const std::byte> buffer) { return LoadObject<AssetManifest>(buffer); });
	}
	else
	{
		manifest = std::unexpected(AssetManifestErrorCode::kMissing);
	}

	// a manifest is found by the asset's path under the root and checked against the files it names. one written from
	// another root (a user folder used from two checkouts, or from a copy of the shaders) names that root's file, and is
	// valid while that file is: this asset's it is not. (its cache file stays: a copied user folder's manifests name the
	// cache files of the folder it was copied from, which that folder still loads)
	if (manifest && !std::filesystem::equivalent(manifest->assetFileInfo.path, assetFilePath, error))
		manifest = std::unexpected(AssetManifestErrorCode::kInvalidLocation);

	if (!manifest)
	{
		if (std::holds_alternative<AssetManifestErrorCode>(manifest.error()))
			std::println(
				stderr,
				"Asset manifest is invalid: {}, Path: \"{}\"",
				ToString(std::get<AssetManifestErrorCode>(manifest.error())),
				manifestPath.string());
		else if (std::holds_alternative<std::error_code>(manifest.error()))
			std::println(stderr, "Asset manifest is invalid: {}, Path: \"{}\"", std::get<std::error_code>(manifest.error()).message(), manifestPath.string());
		else
			std::println(stderr, "Asset manifest is invalid: Unknown error, Path: \"{}\"", manifestPath.string());

		// may fail (on windows, while another load reads it): the import replaces it if it can, else the next load retries
		std::filesystem::remove(manifestPath, error);

		std::println(stderr, "Reimporting source file");

		if (auto result = importSourceFile(); result)
			manifest = result;
		else
			return std::unexpected(result.error());

		return manifest->cacheFileInfo;
	}

	auto cache = LoadBinary<false>(manifest->cacheFileInfo.path, loadBinaryCacheFn);
	if (cache || cache.error() == std::errc::operation_canceled)
		return cache;

	// e.g. a cache written by an older version with the same layout hash, that can't be read anymore
	std::println(stderr, "Asset cache is invalid: {}, Path: {}", cache.error().message(), manifest->cacheFileInfo.path);

	std::filesystem::remove(manifestPath, error);
	std::filesystem::remove(manifest->cacheFileInfo.path, error);

	std::println(stderr, "Reimporting source file");

	if (auto result = importSourceFile(); result)
		return result->cacheFileInfo;
	else
		return std::unexpected(result.error());
}

std::expected<MappedFile, std::error_code> Map(const std::filesystem::path& filePath)
{
	ZoneScoped;

	std::error_code error;
	auto size = std::filesystem::file_size(filePath, error);
	if (error)
		return std::unexpected(error);
	if (size == 0)
		return MappedFile{};

	MappedFile file;
	file.map(filePath.string(), error);
	if (error)
		return std::unexpected(error);

	// read-ahead of the whole file: mapped pages are otherwise faulted in one at a time
#if defined(__APPLE__)
	radvisory advisory{.ra_offset = 0, .ra_count = static_cast<int>(std::min<uint64_t>(size, INT32_MAX))};
	::fcntl(file.file_handle(), F_RDADVISE, &advisory);
#elif defined(__linux__)
	::posix_fadvise(file.file_handle(), 0, 0, POSIX_FADV_WILLNEED);
#endif

	return file;
}

std::expected<void, std::error_code> Write(const std::filesystem::path& filePath, std::span<const std::byte> data)
{
	ZoneScoped;

	std::error_code error;
	{
		mio_extra::resizeable_mmap_sink<std::byte> file;
		file.map(filePath.string(), error); // creates it
		if (error)
			return std::unexpected(error);

		if (!data.empty())
		{
			if (auto resized = file.resize(data.size()); !resized)
				return std::unexpected(resized.error());
			std::memcpy(file.data(), data.data(), data.size());
			file.sync(error);
			if (error)
				return std::unexpected(error);
		}
	}

	// shorter than the file it replaces
	if (std::filesystem::file_size(filePath, error) != data.size() && !error)
		std::filesystem::resize_file(filePath, data.size(), error);
	if (error)
		return std::unexpected(error);

	return {};
}

std::expected<void, std::error_code> WriteReplacing(const std::filesystem::path& filePath, std::span<const std::byte> data)
{
	std::random_device device;
	auto temporary = filePath;
	temporary += std::format(".{:08x}{:08x}", device(), device());

	std::error_code error;
	if (auto written = Write(temporary, data); written)
		std::filesystem::rename(temporary, filePath, error);
	else
		error = written.error();
	if (error)
	{
		std::error_code ignored;
		std::filesystem::remove(temporary, ignored);
		return std::unexpected(error);
	}

	return {};
}

} // namespace file

} // namespace core
