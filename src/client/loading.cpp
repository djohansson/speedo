#include "windowedapplicationdetail.h"

#include <core/application.h>
#include <core/file.h>
#include <core/math.h>
#include <core/utils.h>
#include <core/zip.h>

#include <gfx/environment.h>
#include <gfx/quality.h>

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <format>
#include <print>
#include <ranges>

namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE::windowedapplication
{

const char* ModelConditions::Get(std::string_view name) const
{
	auto found = std::ranges::find(variables, name, [](const auto& variable) { return std::string_view(variable.first); });
	return found != variables.end() ? found->second.c_str() : nullptr;
}

// the conditions of a model's reference, where its folder has them (see ModelConditions)
[[nodiscard]] static std::optional<ModelConditions> ReadReferenceConditions(const std::filesystem::path& model)
{
	auto yaml = model.parent_path() / "conversion.yaml";
	std::error_code error;
	if (!std::filesystem::is_regular_file(yaml, error))
		return std::nullopt;
	auto file = core::file::Map(yaml);
	if (!file)
	{
		std::println(stderr, "{}: can't read it: {}", yaml.string(), file.error().message());
		return std::nullopt;
	}
	std::string_view text(reinterpret_cast<const char*>(file->data()), file->size());

	// reference_render's flat keys, two spaces in (its camera's keys four), to the next key of the top level
	std::optional<std::string> environment;
	std::optional<float> strength;
	std::optional<float> exposure;
	bool inside = false;
	auto unquoted = [](std::string_view value)
	{
		while (!value.empty() && (value.back() == ' ' || value.back() == '\r'))
			value.remove_suffix(1);
		if (value.size() >= 2 && value.front() == '"' && value.back() == '"')
			value = value.substr(1, value.size() - 2);
		return value;
	};
	auto number = [](std::string_view value) -> std::optional<float>
	{
		std::string copy(value);
		char* end = nullptr;
		float parsed = std::strtof(copy.c_str(), &end);
		return !copy.empty() && end == copy.c_str() + copy.size() && std::isfinite(parsed) ? std::optional(parsed) : std::nullopt;
	};
	for (size_t begin = 0; begin < text.size();)
	{
		auto end = std::min(text.find('\n', begin), text.size());
		auto line = text.substr(begin, end - begin);
		begin = end + 1;
		if (line.starts_with("reference_render:"))
		{
			inside = true;
			continue;
		}
		if (!inside)
			continue;
		if (!line.empty() && line.front() != ' ' && line.front() != '\r')
			break;
		if (!line.starts_with("  ") || line.starts_with("   "))
			continue;
		line.remove_prefix(2);
		auto colon = line.find(": ");
		if (colon == std::string_view::npos)
			continue;
		auto key = line.substr(0, colon);
		auto value = unquoted(line.substr(colon + 2));
		if (key == "environment_map")
			environment = std::string(value);
		else if (key == "environment_strength")
			strength = number(value);
		else if (key == "exposure_multiplier")
			exposure = number(value);
	}
	if (!inside)
		return std::nullopt;

	ModelConditions conditions;
	auto set = [&conditions](std::string name, std::string value) { conditions.variables.emplace_back(std::move(name), std::move(value)); };
	// the environment: none (null, or no key: pbrt lights a scene with what it declares alone, and cornell-caustic, the
	// set's one reference of pbrt's, names none; the client's default sky lit its cubes' fronts through the box's open
	// side, a bluish grey where the reference's are brown: the user's report, 2026-11-23), a uniform color ("uniform color
	// [0.3, 0.3, 0.3]"), or a panorama beside the file or in a common folder above it (the set's own: scenes/common)
	{
		std::string name = environment.value_or("null");
		if (name == "null")
			set("SPEEDO_AUTOLOAD_ENVIRONMENT", gfx::environment::UniformName(glm::vec3(0.0F)));
		else if (auto open = name.find('['); name.starts_with("uniform") && open != std::string::npos)
		{
			std::string values = name.substr(open + 1, name.find(']') - open - 1);
			std::erase(values, ' ');
			if (auto color = gfx::environment::ParseUniform("uniform:" + values))
				set("SPEEDO_AUTOLOAD_ENVIRONMENT", gfx::environment::UniformName(*color));
			else
				std::println(stderr, "{}: environment_map {} not understood", yaml.string(), name);
		}
		else
		{
			std::optional<std::filesystem::path> found;
			for (auto directory = model.parent_path(); !found && !directory.empty(); directory = directory.parent_path())
			{
				for (const auto& candidate : {directory / name, directory / "common" / name})
					if (std::filesystem::is_regular_file(candidate, error))
					{
						found = candidate;
						break;
					}
				if (directory == directory.parent_path())
					break;
			}
			if (found)
				set("SPEEDO_AUTOLOAD_ENVIRONMENT", std::filesystem::absolute(*found, error).string());
			else
				std::println(stderr, "{}: environment_map {} is neither beside it nor in a common folder above it", yaml.string(), name);
		}
	}
	if (strength)
		set("SPEEDO_ENVIRONMENT_INTENSITY", std::format("{}", *strength));
	// the exposure: manual, the renderer's 0 stops showing a unit of radiance as white (f/16, 1/160 s, ISO 100: see
	// gfx/physicalcamera.h), the multiplier's stops on top
	if (exposure && *exposure > 0.0F)
	{
		set("SPEEDO_AUTO_EXPOSURE", "0");
		set("SPEEDO_APERTURE", "16");
		set("SPEEDO_SHUTTER", "1/160");
		set("SPEEDO_ISO", "100");
		set("SPEEDO_EXPOSURE", std::format("{}", core::Log2(*exposure)));
	}
	set("SPEEDO_TONEMAPPER", "pbr-neutral");
	set("SPEEDO_GROUND_PLANE", "0");
	// the set's dielectrics are pbrt's solids, which its references refract as solids (the user's call, 2026-11-22)
	set("SPEEDO_SOLID_TRANSMISSION", "1");
	// the reference's camera (reference_render's camera, the file's own): a pinhole at its field of view, which a prime
	// pins its own in place of, with none of a lens's depth of field, vignetting, distortion, glare, motion blur or grain.
	// the lens chosen otherwise (a prime from the camera popup) is for a model without its own conditions (the user's call),
	// and so is the pinhole's glare (see lens::kPinholeGlare: the references have none)
	set("SPEEDO_LENS", "pinhole");
	set("SPEEDO_LENS_GLARE", "0");
	return conditions;
}

std::optional<ModelConditions> ReadModelConditions(const std::filesystem::path& model)
{
	if (auto conditions = ReadReferenceConditions(model))
		return conditions;
	ModelConditions conditions;
	// a model that brings its own camera opens looking through it (see gfx::Views::SetScene), at its field of view: the
	// pinhole lens, which a prime would pin its own in place of (the user's call: a lens chosen otherwise is for the models
	// without a camera of their own)
	if (mesh::HasCameras(model))
		conditions.variables.emplace_back("SPEEDO_LENS", "pinhole");
	// a model made for the sea (its scene names its water line) stands on it, where any other stands on the ground plane
	// (the user's call: the ocean is no default)
	if (mesh::HasWaterLine(model))
		conditions.variables.emplace_back("SPEEDO_OCEAN", "1");
	if (conditions.variables.empty())
		return std::nullopt;
	return conditions;
}

ModelGround WishedGround()
{
	auto& scene = App().GetScene();
	// (the ocean the scene stands on, chosen in the Environment window, kept for the next model; not the one a model made
	// for the sea brought, see ReadModelConditions)
	auto [ground, filePath] = [&scene]
	{
		auto scenes = scene.GetScenes().Read();
		return std::pair(scenes.Get().ground, scenes.Get().filePath);
	}();
	if (ground == ModelGround::kOcean && !mesh::HasWaterLine(filePath))
		return ModelGround::kOcean;
	return scene.GetSettings().groundPlane.load(std::memory_order_relaxed) ? ModelGround::kPlane : ModelGround::kNone;
}

void LoadAndInstallModel(RHI& rhi, std::string_view filePath, std::atomic_uint8_t& progress, ModelGround ground, LoadChoice choice, bool conditions)
{
	if (conditions)
		if (auto found = ReadModelConditions(filePath))
		{
			ApplyModelConditions(*found, progress);
			progress = 0;
			// (a reference's: a model's camera alone keeps the ground plane)
			if (const char* off = found->Get("SPEEDO_GROUND_PLANE"); off != nullptr && std::string_view(off) == "0")
				if (const char* plane = std::getenv("SPEEDO_GROUND_PLANE"); plane == nullptr)
					ground = ModelGround::kNone;
			// (a model made for the sea's: the ocean)
			if (const char* ocean = found->Get("SPEEDO_OCEAN"); ocean != nullptr && std::string_view(ocean) == "1")
				if (const char* set = std::getenv("SPEEDO_OCEAN"); set == nullptr || *set == '\0')
					ground = ModelGround::kOcean;
		}

	if (choice == LoadChoice::kAsk)
		if (auto variants = mesh::VariantNames(filePath); !variants.empty())
		{
			std::scoped_lock lock(gVariantChoiceMutex);
			gVariantChoice = VariantChoice{.filePath = std::string(filePath), .variants = std::move(variants), .ground = ground};
			return;
		}

	App().GetScene().LoadModels({std::string(filePath)}, progress, {}, ModelArrangement::kSideBySide, ground);
}

// extracts a zip archive into the user profile directory, once: later loads of the same file (by path, size and time)
// reuse it. returns the directory it was extracted to, or nothing if it failed (the reason is printed to stderr) or was
// cancelled.
std::optional<std::filesystem::path> ExtractArchive(const std::filesystem::path& archive, std::atomic_uint8_t& progress)
{
	ZoneScopedN("WindowedApplication::ExtractArchive");

	auto app = core::Application::Get();
	auto userProfilePath = std::get<std::filesystem::path>(app->GetEnv().variables["UserProfilePath"]);

	std::error_code error;
	auto absolute = std::filesystem::absolute(archive, error);
	auto size = std::filesystem::file_size(archive, error);
	auto time = std::filesystem::last_write_time(archive, error).time_since_epoch().count();
	if (error)
	{
		std::println(stderr, "Failed to load archive {}: {}", archive.string(), error.message());
		return std::nullopt;
	}

	auto key = std::hash<std::string>{}(std::format("{}|{}|{}", absolute.string(), size, time));
	auto directory = userProfilePath / "archives" / std::format("{}-{:016x}", archive.stem().string(), key);
	// done, by this extractor: its marker's length says which (1 byte, before an entry shorter than a page was cut to its
	// size: its file kept the tail of the page mio made it, which failed geodesic.zip's small objs), and an older one's
	// extraction is done again, in the same place
	static constexpr std::array kMarker{std::byte{'2'}, std::byte{'\n'}};
	auto marker = directory / ".extracted";
	if (std::filesystem::exists(marker, error) && std::filesystem::file_size(marker, error) == kMarker.size() && !error)
		return directory;
	error.clear();

	// a previous extraction that didn't finish
	std::filesystem::remove_all(directory, error);

	auto result = core::zip::ExtractAll(
		archive, directory, &app->GetExecutor(), &progress, [&app] { return app->IsExitRequested(); });
	if (!result)
	{
		if (!app->IsExitRequested())
			std::println(stderr, "Failed to load archive {}: {}", archive.string(), result.error());
		std::filesystem::remove_all(directory, error);
		return std::nullopt;
	}

	if (auto written = core::file::Write(marker, kMarker); !written)
		std::println(stderr, "Failed to write {}: {}", marker.string(), written.error().message());

	return directory;
}

// the model files (.obj, .gltf, .glb) below a directory, sorted
std::vector<std::filesystem::path> FindModels(const std::filesystem::path& directory)
{
	std::vector<std::filesystem::path> models;
	std::error_code error;
	for (auto it = std::filesystem::recursive_directory_iterator(directory, error);
		 !error && it != std::filesystem::recursive_directory_iterator();
		 it.increment(error))
	{
		if (mesh::IsModelFile(it->path()) && it->is_regular_file(error))
			models.push_back(it->path());
	}
	std::ranges::sort(models);
	return models;
}

// extracts a zip archive and loads the model in it. with several, see LoadChoice. call from a load (see gLoads).
void LoadAndInstallArchive(RHI& rhi, std::string_view archivePath, std::atomic_uint8_t& progress, LoadChoice choice, ModelGround ground)
{
	auto directory = ExtractArchive(archivePath, progress);
	if (!directory) // failed or cancelled
		return;

	auto models = FindModels(*directory);
	if (models.empty())
	{
		std::println(stderr, "Failed to load archive {}: it holds no model files", archivePath);
		return;
	}

	if (models.size() == 1)
	{
		progress = 0;
		LoadAndInstallModel(rhi, models.front().string(), progress, ground, choice);
		return;
	}

	if (choice == LoadChoice::kDefault)
	{
		progress = 0;
		std::vector<std::string> paths;
		for (const auto& model : models)
			paths.push_back(model.string());
		App().GetScene().LoadModels(paths, progress, {}, ModelArrangement::kSideBySide, ground);
		return;
	}

	std::scoped_lock lock(gArchiveChoiceMutex);
	gArchiveChoice = ArchiveChoice{
		.archive = std::filesystem::path(archivePath).filename().string(),
		.directory = std::move(*directory),
		.models = std::move(models),
		.ground = ground};
}

// loads the models below a directory (e.g. the encodings of a gltf sample model) as one, side by side (see Model::Load).
// call from a load (see gLoads).
void LoadAndInstallFolder(RHI& rhi, std::string_view directoryPath, std::atomic_uint8_t& progress, ModelGround ground)
{
	auto models = FindModels(directoryPath);
	if (models.empty())
	{
		std::println(stderr, "Failed to load folder {}: it holds no model files", directoryPath);
		return;
	}

	std::vector<std::string> paths;
	for (const auto& model : models)
		paths.push_back(model.string());
	App().GetScene().LoadModels(paths, progress, {}, ModelArrangement::kSideBySide, ground);
}


[[nodiscard]] bool IsImageFile(const std::filesystem::path& path)
{
	auto extension = path.extension().string();
	if (extension.empty())
		return false;
	std::ranges::transform(extension, extension.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
	std::string_view extensions = kImageExtensions;
	for (size_t begin = 0; begin < extensions.size();)
	{
		auto end = std::min(extensions.find(',', begin), extensions.size());
		if (extensions.substr(begin, end - begin) == std::string_view(extension).substr(1))
			return true;
		begin = end + 1;
	}
	return false;
}

// loads whatever path is, by its type: a directory's models or a zip archive's, a model (choice: what of either it asks
// the user, see LoadChoice), an environment panorama (.hdr), or an image (on the default material). call from a load
// (see gLoads).
void LoadAndInstallFile(RHI& rhi, std::string_view filePath, std::atomic_uint8_t& progress, LoadChoice choice, ModelGround ground, bool conditions)
{
	std::filesystem::path path(filePath);
	auto extension = path.extension().string();
	std::ranges::transform(extension, extension.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });

	if (std::error_code error; std::filesystem::is_directory(path, error))
		LoadAndInstallFolder(rhi, filePath, progress, ground);
	else if (extension == ".zip")
		LoadAndInstallArchive(rhi, filePath, progress, choice, ground);
	else if (mesh::IsModelFile(path))
		LoadAndInstallModel(rhi, filePath, progress, ground, choice, conditions);
	else if (extension == ".hdr")
		LoadSceneEnvironment(std::string(filePath), progress);
	else if (IsImageFile(path))
		App().GetScene().LoadImage(filePath, progress);
	else
		std::println(stderr, "Failed to load file {}: not a model, zip archive, environment or image", filePath);
}

// the recent files, newest first, read from the user profile once (see RecentFiles). ui thread
static std::vector<RecentFile> gRecentFiles;
static bool gRecentFilesRead = false;

[[nodiscard]] static std::filesystem::path RecentFilesPath()
{
	return std::get<std::filesystem::path>(core::Application::Get()->GetEnv().variables["UserProfilePath"]) / "recent.txt";
}

// a line a recent file: its option (side-by-side or as-authored; files written before the ground was the scene's have
// +ground or +ocean after it, which is passed over), then its paths, each after a tab
static void WriteRecentFiles()
{
	std::string text;
	for (const auto& recent : gRecentFiles)
	{
		text += recent.arrangement == ModelArrangement::kAsAuthored ? "as-authored" : "side-by-side";
		for (const auto& path : recent.paths)
			text += std::format("\t{}", path);
		text += '\n';
	}
	auto path = RecentFilesPath();
	if (auto written = core::file::Write(path, std::as_bytes(std::span(text))); !written)
		std::println(stderr, "Failed to write {}: {}", path.string(), written.error().message());
}

const std::vector<RecentFile>& RecentFiles()
{
	if (gRecentFilesRead)
		return gRecentFiles;
	gRecentFilesRead = true;

	auto mapped = core::file::Map(RecentFilesPath());
	if (!mapped || mapped->size() == 0) // none yet
		return gRecentFiles;
	std::string_view text(reinterpret_cast<const char*>(mapped->data()), mapped->size());
	for (auto line : text | std::views::split('\n'))
	{
		std::string_view row(line.begin(), line.end());
		if (row.ends_with('\r'))
			row.remove_suffix(1);
		RecentFile recent;
		bool options = true;
		for (auto field : row | std::views::split('\t'))
		{
			std::string_view value(field.begin(), field.end());
			if (std::exchange(options, false))
			{
				recent.arrangement = value.starts_with("as-authored") ? ModelArrangement::kAsAuthored : ModelArrangement::kSideBySide;
			}
			else if (!value.empty())
				recent.paths.emplace_back(value);
		}
		if (!recent.paths.empty() && gRecentFiles.size() < kRecentFileCount)
			gRecentFiles.push_back(std::move(recent));
	}
	return gRecentFiles;
}

void AddRecentFile(RecentFile file)
{
	(void)RecentFiles();
	std::erase(gRecentFiles, file);
	gRecentFiles.insert(gRecentFiles.begin(), std::move(file));
	if (gRecentFiles.size() > kRecentFileCount)
		gRecentFiles.resize(kRecentFileCount);
	WriteRecentFiles();
}

// the units remembered for files (see RememberedUnit), read from the user profile once. ui thread
static core::UnorderedMap<std::string, float> gRememberedUnits;
static bool gRememberedUnitsRead = false;

[[nodiscard]] static std::filesystem::path RememberedUnitsPath()
{
	return std::get<std::filesystem::path>(core::Application::Get()->GetEnv().variables["UserProfilePath"]) / "units.txt";
}

static void ReadRememberedUnits()
{
	if (std::exchange(gRememberedUnitsRead, true))
		return;
	auto mapped = core::file::Map(RememberedUnitsPath());
	if (!mapped || mapped->size() == 0) // none yet
		return;
	// a line a file: its meters per unit, then its path after a tab
	std::string_view text(reinterpret_cast<const char*>(mapped->data()), mapped->size());
	for (auto line : text | std::views::split('\n'))
	{
		std::string_view row(line.begin(), line.end());
		if (row.ends_with('\r'))
			row.remove_suffix(1);
		auto tab = row.find('\t');
		if (tab == std::string_view::npos || tab + 1 >= row.size())
			continue;
		float metersPerUnit = std::strtof(std::string(row.substr(0, tab)).c_str(), nullptr);
		if (metersPerUnit > 0.0F)
			gRememberedUnits[std::string(row.substr(tab + 1))] = metersPerUnit;
	}
}

static void WriteRememberedUnits()
{
	std::vector<std::string_view> paths;
	paths.reserve(gRememberedUnits.size());
	for (const auto& [path, metersPerUnit] : gRememberedUnits)
		paths.emplace_back(path);
	std::ranges::sort(paths);
	std::string text;
	for (auto path : paths)
		text += std::format("{:.6g}\t{}\n", static_cast<double>(gRememberedUnits[std::string(path)]), path);
	auto path = RememberedUnitsPath();
	if (auto written = core::file::Write(path, std::as_bytes(std::span(text))); !written)
		std::println(stderr, "Failed to write {}: {}", path.string(), written.error().message());
}

std::optional<float> RememberedUnit(std::string_view filePath)
{
	ReadRememberedUnits();
	auto found = gRememberedUnits.find(std::string(filePath));
	return found != gRememberedUnits.end() ? std::optional(found->second) : std::nullopt;
}

void RememberUnit(std::string_view filePath, std::optional<float> metersPerUnit)
{
	ReadRememberedUnits();
	if (metersPerUnit)
		gRememberedUnits[std::string(filePath)] = *metersPerUnit;
	else if (gRememberedUnits.erase(std::string(filePath)) == 0)
		return;
	WriteRememberedUnits();
}

[[nodiscard]] static std::filesystem::path SavedQualityPath()
{
	return std::get<std::filesystem::path>(core::Application::Get()->GetEnv().variables["UserProfilePath"]) / "quality.txt";
}

uint8_t SavedQuality()
{
	auto mapped = core::file::Map(SavedQualityPath());
	if (!mapped || mapped->size() == 0) // none chosen
		return 0;
	std::string_view name(reinterpret_cast<const char*>(mapped->data()), mapped->size());
	while (!name.empty() && (name.back() == '\n' || name.back() == '\r' || name.back() == ' '))
		name.remove_suffix(1);
	for (size_t levelIt = 0; levelIt < gfx::quality::kLevels.size(); levelIt++)
		if (gfx::quality::kLevels[levelIt].name == name)
			return static_cast<uint8_t>(levelIt + 1);
	return 0;
}

void SaveQuality(uint8_t quality)
{
	// (the device's by a name no level has: a file there is none of stays that way)
	std::string text = std::format("{}\n", quality != 0 && quality <= gfx::quality::kLevels.size() ? gfx::quality::kLevels[quality - 1].name : "device");
	auto path = SavedQualityPath();
	if (auto written = core::file::Write(path, std::as_bytes(std::span(text))); !written)
		std::println(stderr, "Failed to write {}: {}", path.string(), written.error().message());
}

void ClearRecentFiles()
{
	gRecentFiles.clear();
	gRecentFilesRead = true;
	WriteRecentFiles();
}

std::string RecentFileName(const RecentFile& file)
{
	if (file.paths.empty())
		return {};
	auto name = std::filesystem::path(file.paths.front()).filename().string();
	return file.paths.size() == 1 ? name : std::format("{} and {} more", name, file.paths.size() - 1);
}

std::string RecentFileDetail(const RecentFile& file)
{
	if (file.paths.empty())
		return {};
	// the folder holding them all (a gltf sample model's encodings are each in a folder named after the encoding)
	auto folder = std::filesystem::path(file.paths.front()).parent_path();
	for (const auto& path : file.paths)
		while (!folder.empty() && std::filesystem::path(path).lexically_relative(folder).string().starts_with(".."))
			folder = folder.parent_path();
	auto detail = folder.filename().string();
	if (file.paths.size() > 1)
		detail += file.arrangement == ModelArrangement::kAsAuthored ? ", as authored" : ", side by side";
	return detail;
}

} // namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE::windowedapplication
