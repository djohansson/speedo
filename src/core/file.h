#pragma once

#include <core/cancelled.h>
#include <core/mio_extra.h>
#include <core/path.h>
#include <core/std_extra.h>

#include <atomic>
#include <cstdint>
#include <expected>
#include <filesystem>
#include <span>
#include <string>
#include <system_error>
#include <variant>
#include <vector>

#include <zpp_bits.h>

namespace core
{

namespace file
{

enum class AccessMode : uint8_t
{
	kReadOnly,
	kReadWrite
};

struct Record
{
	std::string path;
	std::string timeStamp;
	std::string sha2;
	uint64_t size = 0;
};

// a step's share of a load's progress (0-255): advanced from its value when the step starts, to `end` when it is done.
// a step that takes long checks `cancelled` as it goes, and fails with std::errc::operation_canceled.
struct Progress
{
	std::atomic_uint8_t* value = nullptr;
	uint8_t end = 0;
	CancelledFn cancelled = NeverCancelled;
};

template <typename T, AccessMode Mode, bool SaveOnDestruct = false>
class Object : public T
{
	// todo: implement mechanism to only write changes when contents have changed.
	// todo: implement mechanism to update contents if an external process has changed the file.
	// todo: construct or cast directly on mapped memory.
	// todo: parameter to chose format (binary/json/whatever)
	// todo: retire this class and remake it as taking a std::span instead of a filename
	//       this way we can create an API that tracks changes to data, and only wries to the backing store when changes have been made.

public:

	static constexpr auto kMode = Mode;

	constexpr Object() noexcept = default;
	Object(const Object&) = delete;
	explicit Object(const std::filesystem::path& filePath, T&& defaultObject = T{});
	Object(Object&& other) noexcept;
	~Object();

	Object& operator=(const Object&) = delete;
	[[maybe_unused]] Object& operator=(Object&& other) noexcept;

	void Swap(Object& rhs) noexcept;
	friend void Swap(Object& lhs, Object& rhs) noexcept { lhs.Swap(rhs); }

	void Reload();

	std::enable_if_t<kMode == AccessMode::kReadWrite, void> Save() const;

private:
	Record myInfo;
};

using MappedFile = mio::basic_mmap_source<std::byte>;

// maps a file whole for reading (an empty file maps to nothing, size 0), and asks the os to read all of it ahead: a cold
// file mapped without that is read a page fault at a time, ten times slower than read() on macos (see
// src/tools/filebench.cpp)
[[nodiscard]] std::expected<MappedFile, std::error_code> Map(const std::filesystem::path& filePath);

// writes data to filePath, creating or replacing it
[[nodiscard]] std::expected<void, std::error_code> Write(const std::filesystem::path& filePath, std::span<const std::byte> data);

// writes data beside filePath and renames it into place, so that another process reading filePath never gets half of it
[[nodiscard]] std::expected<void, std::error_code> WriteReplacing(const std::filesystem::path& filePath, std::span<const std::byte> data);

using InputSerializer = zpp::bits::in<mio::basic_mmap_source<std::byte>>;
using OutputSerializer = zpp::bits::out<mio_extra::resizeable_mmap_sink<std::byte>, zpp::bits::no_fit_size, zpp::bits::no_enlarge_overflow>;

// called during the call they are passed to (see std_extra::function_ref)
using LoadFn = std_extra::function_ref<std::error_code(InputSerializer&)>;
using SaveFn = std_extra::function_ref<std::error_code(OutputSerializer&)>;
// files the source file pulled in while loading (e.g. shader includes/imports). called after a successful source load;
// their records are kept in the manifest, so that changing any of them invalidates the cache as well.
using DependenciesFn = std_extra::function_ref<std::vector<std::filesystem::path>()>;
[[nodiscard]] inline std::vector<std::filesystem::path> NoDependencies() { return {}; }

template <bool Sha256ChecksumEnable>
[[nodiscard]] std::expected<Record, std::error_code> GetRecord(const std::filesystem::path& filePath, Progress progress = {});

template <bool Sha256ChecksumEnable>
[[nodiscard]] std::expected<Record, std::error_code> LoadBinary(const std::filesystem::path& filePath, LoadFn loadOp, Progress hashProgress = {});

template <bool Sha256ChecksumEnable>
[[nodiscard]] std::expected<Record, std::error_code> SaveBinary(const std::filesystem::path& filePath, SaveFn saveOp, Progress hashProgress = {});

template <typename T>
[[nodiscard]] std::expected<T, std::error_code> LoadObject(std::span<std::byte> buffer) noexcept;

template <typename T>
[[nodiscard]] std::expected<T, std::error_code> LoadObject(const std::filesystem::path& filePath);

template <typename T>
[[nodiscard]] std::expected<void, std::error_code> SaveObject(const T& object, const std::string& filePath);

[[nodiscard]] std::expected<Record, std::error_code> LoadAsset(
	const std::filesystem::path& filePath,
	LoadFn loadSourceFileFn,
	LoadFn loadBinaryCacheFn,
	SaveFn saveBinaryCacheFn,
	const std::string& parameterHash,
	DependenciesFn dependenciesFn = NoDependencies,
	std::atomic_uint8_t* progressOut = nullptr, // see LoadAsset in file.cpp for the share its steps take
	CancelledFn cancelled = NeverCancelled); // checked while hashing (the load ops check it themselves)

} // namespace file

} // namespace core

#include "file.inl"
