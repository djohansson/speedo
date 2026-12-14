#pragma once

// what the client's windowed application's sources (windowedapplication.cpp: the frame loop, ui.cpp: the user interface,
// loading.cpp: the load policy) share. internal to them.

#include <core/file.h>
#include <core/task.h>
#include <gfx/environmentfilter.h>
#include <gfx/gpu.h>
#include <gfx/graphicsqueue.h>
#include <gfx/imguirenderer.h>
#include <gfx/meshimport.h>
#include <gfx/model.h>
#include <gfx/renderer.h>
#include <gfx/scene.h>
#include <gfx/shaderloader.h>
#include <gfx/shaders/capi.h>
#include <gfx/texture.h>
#include <core/zip.h>
#include <platform/capi.h>
#include <platform/imguiplatform.h>
#include <rhi/capi.h>
#include <rhi/renderimageset.h>

#include <uuid.h>
#include <xxhash.h>

#include <imgui.h>

#include <glm/glm.hpp>
#include <glm/gtc/type_ptr.hpp>

#include <algorithm>
#include <bit>
#include <cstdlib>
#include <optional>
#include <atomic>
#include <chrono>
#include <thread>
#include <cmath>
#include <cstddef>
#include <cstring>
#include <format>
#include <functional>
#include <mutex>
#include <limits>
#include <span>
#include <array>
#include <memory>
#include <utility>

//#include <imnodes.h>
#include <client/windowedapplication.h>

#include <filesystem>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

using namespace gfx;
using namespace rhi;
using CommandBufferHandle = gfx::CommandBufferHandle;
using Queue = gfx::Queue;
using QueueDeviceSyncInfo = gfx::QueueDeviceSyncInfo;
using Semaphore = gfx::Semaphore;
using SemaphoreCreateDesc = gfx::SemaphoreCreateDesc;
using SemaphoreHandle = gfx::SemaphoreHandle;
using RHI = gfx::RHI;
using DrawCall = gfx::DrawCall;
using QueueRecorder = gfx::QueueRecorder;

namespace windowedapplication
{

[[nodiscard]] inline WindowedApplication& App()
{
	auto app = std::static_pointer_cast<WindowedApplication>(core::Application::Get());
	ENSURE(app);
	return *app;
}

// presented frames per second, and gpu submits (vkQueueSubmit calls) and their batches (VkSubmitInfos) per presented frame,
// over (at least) the last half second, from any thread. written by Draw
// SPEEDO_CAPTURE=<file>: the frame an autoload exit ends on, read back and saved as a bmp (32 bits, top down), for
// comparing renders without the screen (a locked one can't be captured). the ui asks for it (1), the draw thread records
// its read back (2), and its graphics timeline callback saves it (3), after which the ui exits
inline std::atomic_uint8_t gCaptureState{0};
inline std::string gCapturePath;
// SPEEDO_REPEATABLE=1: when the autoload exit starts counting (the loads installed, the views placed, the pipelines made),
// the draw thread restarts the frames' sequences and histories (Scene and Views::RestartSequences) and captures the
// SPEEDO_AUTOLOAD_EXIT-th frame from there itself, so that the capture is the same in every run whatever the frames before
// it were (how many, and how long), and whichever frame the ui's request would have met. its frame (gDrawnFrameCount's),
// the draw thread's
[[nodiscard]] inline bool Repeatable()
{
	static const bool kRepeatable = []
	{
		const char* value = std::getenv("SPEEDO_REPEATABLE");
		return value != nullptr && *value != '\0' && std::string_view(value) != "0";
	}();
	return kRepeatable;
}
inline std::optional<uint64_t> gRepeatableCaptureFrame;
// and SPEEDO_CAPTURE_COUNT=<n>: the n frames the count ends on, each saved as <capture>-<frame>.bmp (its frame of the
// count, from 1), to compare runs frame by frame (a flicker of a frame in a few). the count's frames (SPEEDO_AUTOLOAD_EXIT)
inline uint32_t gRepeatableCaptureCountFrames = 0;
// a view's capture (the Capture button of the view's camera popup, or SPEEDO_CAPTURE with SPEEDO_CAPTURE_VIEW): the view
// drawn alone into an image of its own at its quality's size (ViewCaptureExtent) for kViewCaptureFrameCount frames, then
// read back and saved at path (see WindowedApplication::InternalPrepareViewCapture, Scene::BeginViewCapture), done told
// whether it was, on the executor. asked for by the ui (or the draw thread, SPEEDO_CAPTURE's), taken by the draw thread
// between frames; one at a time, gViewCapturing from its request until it is saved
enum class ViewCaptureQuality : uint8_t
{
	kLow,
	kMedium,
	kHigh,
};
struct ViewCaptureRequest
{
	size_t view = 0;
	ViewCaptureQuality quality = ViewCaptureQuality::kHigh;
	std::filesystem::path path;
	core::std_extra::move_only_function<void(bool saved)> done;
};
inline std::mutex gViewCaptureMutex;
inline std::optional<ViewCaptureRequest> gViewCaptureRequest; // guarded by gViewCaptureMutex
inline std::atomic_bool gViewCapturing = false;
// the frames a capture draws before it is read back: its histories (the upscaling's, the reflections' and the indirect
// lighting's temporal passes) start over at its size, and settle over them. at 32 the indirect light still showed blotches
// in shade. the window holds its last frame meanwhile
inline constexpr uint32_t kViewCaptureFrameCount = 64;
// a quality's size for a view: the view's aspect ratio (its viewport's, letterboxed for an anamorphic lens) at the pixels
// of 1080p, 1440p or 4K (16:9 at 1920x1080, 2560x1440 or 3840x2160; a split screen's wider view wider and less tall)
[[nodiscard]] inline rhi::Extent2d ViewCaptureExtent(uint32_t viewportWidth, uint32_t viewportHeight, ViewCaptureQuality quality)
{
	static constexpr std::array<rhi::Extent2d, 3> kSixteenByNine{{{.width = 1920, .height = 1080}, {.width = 2560, .height = 1440}, {.width = 3840, .height = 2160}}};
	const auto& pixels = kSixteenByNine[static_cast<size_t>(quality)];
	if (viewportWidth == 0 || viewportHeight == 0)
		return pixels;
	auto scale = std::sqrt(
		(static_cast<double>(pixels.width) * pixels.height) / (static_cast<double>(viewportWidth) * viewportHeight));
	return {
		.width = std::max(static_cast<uint32_t>(std::lround(viewportWidth * scale)), 1U),
		.height = std::max(static_cast<uint32_t>(std::lround(viewportHeight * scale)), 1U)};
}
// what the last capture saved, for the note the ui shows a while (see ui.cpp)
inline std::mutex gViewCaptureNoteMutex;
inline std::string gViewCaptureNote; // guarded by gViewCaptureNoteMutex
inline std::chrono::steady_clock::time_point gViewCaptureNoteTime; // guarded by gViewCaptureNoteMutex
inline std::atomic<float> gFramesPerSecond;
// the frames Draw has submitted (SPEEDO_AUTOLOAD_EXIT counts them: the ui thread's frames aren't paced by them)
inline std::atomic_uint64_t gDrawnFrameCount{0};
inline std::atomic<float> gSubmitsPerFrame;
inline std::atomic<float> gSubmitBatchesPerFrame;

// the models of an archive with several, for the user to choose from (see PrepareDraw)
struct ArchiveChoice
{
	std::string archive;
	std::filesystem::path directory;
	std::vector<std::filesystem::path> models;
	ModelGround ground = ModelGround::kNone; // what they stand on (see ModelGround)
};
inline std::mutex gArchiveChoiceMutex;
inline std::optional<ArchiveChoice> gArchiveChoice; // guarded by gArchiveChoiceMutex

// the material variants of a model file opened, for the user to choose which to lay out (see PrepareDraw)
struct VariantChoice
{
	std::string filePath;
	std::vector<std::string> variants;
	ModelGround ground = ModelGround::kNone;
};
inline std::mutex gVariantChoiceMutex;
inline std::optional<VariantChoice> gVariantChoice; // guarded by gVariantChoiceMutex

// whether a load asks the user what it holds several of (see LoadAndInstallFile): which of an archive's models to load
// (sets of variants, such as the geodesic spheres), and which of a model's material variants to lay out (see
// Scene::LoadVariants), as File > Open and Open Recent do; or loads the default, an archive's models all side by side and
// a model with its default materials, as the autoloads do (what they load, their variables say)
enum class LoadChoice : uint8_t
{
	kAsk,
	kDefault,
};

// escape closes the window being built (called between its Begin and End) while it, or a child of it, has the focus:
// Shortcut's default route is the focused window's. a menu or popup open over it takes escape first, as does an active
// text field. ui thread
inline void CloseOnEscape(bool& open)
{
	if (ImGui::Shortcut(ImGuiKey_Escape))
		open = false;
}

// a checkbox as tall as a line of text: its square the font's size, where imgui's is a frame's (the font and the frame
// padding above and below it), which stood a third taller than the text beside it and the menus' items (the user's ask,
// 2026-11-18, for smaller checkboxes). ui thread
inline bool SmallCheckbox(const char* label, bool* value)
{
	ImGui::PushStyleVar(ImGuiStyleVar_FramePadding, ImVec2(ImGui::GetStyle().FramePadding.x, 0.0F));
	bool changed = ImGui::Checkbox(label, value);
	ImGui::PopStyleVar();
	return changed;
}

// the checkbox of something that runs only while available (another feature on, the device's ray queries, a real lens):
// while it isn't, greyed out and unchecked, its setting kept for when it is (greyed out but checked read as on: the
// user's ask, 2026-11-18). true where it was changed. ui thread
inline bool SmallCheckbox(const char* label, bool* value, bool available)
{
	bool shown = available && *value;
	ImGui::BeginDisabled(!available);
	bool changed = SmallCheckbox(label, &shown) && available;
	ImGui::EndDisabled();
	if (changed)
		*value = shown;
	return changed;
}

// whether the file browser (File > Open..., see WindowedApplication::InternalDrawBrowser) is open. ui thread
inline bool gShowBrowser = false;
// what it is open for: files of any kind (File > Open...), or an environment (View > Environment... > Open
// Environment..., panoramas only). each keeps its own listing options. ui thread
enum class BrowserPurpose : uint8_t
{
	kFiles,
	kEnvironment,
};
inline BrowserPurpose gBrowserPurpose = BrowserPurpose::kFiles;

// the environment panorama files gfx::Scene::LoadEnvironment takes, as a file dialog filter spec
inline constexpr const char* kEnvironmentExtensions = "hdr";

// the image files gfx::Scene::LoadImage takes, as a file dialog filter spec (see image::Import)
inline constexpr const char* kImageExtensions = "jpg,jpeg,png,bmp,tga,gif,psd,pic,pnm,webp,ktx2";

// the conditions a model's reference was rendered in, where the model comes with them: the glTF research set's
// conversion.yaml beside it (its reference_render: the panorama, beside the file or in the set's common folder, at its
// strength, or a uniform color, or none; the exposure multiplier as a manual exposure; PBR Neutral; no ground plane: the
// user's call, 2026-11-22, docs/research-scenes-plan.md, A1), as the SPEEDO_* variables a pose names them by
// (SPEEDO_AUTOLOAD_ENVIRONMENT a panorama's absolute path, or gfx::environment::UniformName's, none at 0); and the pinhole
// lens, at the reference's field of view. else, a model file that brings its own camera: the pinhole lens alone
// (gfx::mesh::HasCameras), at the camera's field of view
struct ModelConditions
{
	std::vector<std::pair<std::string, std::string>> variables;

	// a variable's value, or null where they don't name it
	[[nodiscard]] const char* Get(std::string_view name) const;
};
// a model file's conditions, where its folder has them (the file's reasons printed where it can't be read) or it has a
// camera
[[nodiscard]] std::optional<ModelConditions> ReadModelConditions(const std::filesystem::path& model);
// applies a model's conditions as it is opened (File > Open..., Open Recent, the file browser): the settings they name
// (see ui::ApplyPoseSettings) and their environment, loaded now; none that the process's environment names, which
// were applied at startup (SPEEDO_AUTO_EXPOSURE, say). the autoload and a pasted pose take them under their own variables
// instead (see WindowedApplication::PrepareDraw). call from a load (see gLoads).
void ApplyModelConditions(const ModelConditions& conditions, std::atomic_uint8_t& progress);
// puts back what the installed model's conditions set, as another model is opened (File > Open..., Open Recent, the file
// browser): the settings they set that still hold their values (to what they held before, or their defaults where the
// autoload or a pasted pose set them) and their environment where it is still shown (to the one before, or the physical
// sky), so that a research scene's black environment and manual exposure don't stay with the next model. call from a
// load (see gLoads), before the model's.
void UndoModelConditions(std::atomic_uint8_t& progress);
// loads the window's scene's environment (a panorama's path or gfx::environment::UniformName's; none: the physical sky),
// keeping it as the one asked for (EnvironmentAsked). call from a load (see gLoads)
void LoadSceneEnvironment(const std::optional<std::string>& path, std::atomic_uint8_t& progress);
// the environment the window's scene was last asked for (empty: the physical sky): what it shows once the loads queued
// have installed, which Scene::GetEnvironmentPath, set as an environment installs, isn't yet. what the conditions compare
// and keep: read from the scene, a model opened while the environment its conditions' undo asked for wasn't installed
// kept the black one before it, and the next model without conditions was black (the user's report, 2026-11-29)
[[nodiscard]] std::string EnvironmentAsked();

// loads a model standing on ground (see ModelGround), or with choice kAsk where it has material variants, offers them to
// lay out (see VariantChoice); with conditions, the model's (see ReadModelConditions: those beside it applied, and no
// ground then). call from a load (see gLoads).
void LoadAndInstallModel(
	RHI& rhi,
	std::string_view filePath,
	std::atomic_uint8_t& progress,
	ModelGround ground = ModelGround::kNone,
	LoadChoice choice = LoadChoice::kDefault,
	bool conditions = true);

// extracts a zip archive into the user profile directory, once: later loads of the same file (by path, size and time)
// reuse it. returns the directory it was extracted to, or nothing if it failed (the reason is printed to stderr) or was
// cancelled.
std::optional<std::filesystem::path> ExtractArchive(const std::filesystem::path& archive, std::atomic_uint8_t& progress);

// the model files (.obj, .gltf, .glb) below a directory, sorted
std::vector<std::filesystem::path> FindModels(const std::filesystem::path& directory);

// extracts a zip archive and loads the model in it. with several, see LoadChoice. call from a load (see gLoads).
void LoadAndInstallArchive(
	RHI& rhi, std::string_view archivePath, std::atomic_uint8_t& progress, LoadChoice choice, ModelGround ground = ModelGround::kNone);

// loads the models below a directory (e.g. the encodings of a gltf sample model) as one, side by side (see Model::Load).
// call from a load (see gLoads).
void LoadAndInstallFolder(RHI& rhi, std::string_view directoryPath, std::atomic_uint8_t& progress, ModelGround ground = ModelGround::kNone);

[[nodiscard]] bool IsImageFile(const std::filesystem::path& path);

// loads whatever path is, by its type: a directory's models or a zip archive's, a model (choice: what of either it asks
// the user, see LoadChoice; conditions: its own applied, see LoadAndInstallModel), an environment panorama (.hdr), or an
// image (on the default material). the models stand on ground (see ModelGround). call from a load (see gLoads).
void LoadAndInstallFile(
	RHI& rhi,
	std::string_view filePath,
	std::atomic_uint8_t& progress,
	LoadChoice choice,
	ModelGround ground = ModelGround::kNone,
	bool conditions = true);

// what a model opened now stands on (see ModelGround), by the Environment window's switches: the ocean where the scene
// stands on it (its Ocean, with a model installed or none), else the ground plane where its Ground plane is on
// (Scene::Settings::groundPlane), else nothing
[[nodiscard]] ModelGround WishedGround();

// what was opened (File > Open... or Open Recent): a file of any kind the client loads (see LoadAndInstallFile), or
// several models as one (see Scene::LoadModels), arranged as the browser said. what its models stand on is the scene's
// (see WishedGround), not the file's
struct RecentFile
{
	std::vector<std::string> paths;
	ModelArrangement arrangement = ModelArrangement::kSideBySide; // of several models

	bool operator==(const RecentFile&) const = default;
};
// the scene's unit remembered for a file (View > Units pins it, the file browser's Units as it opens): meters per unit
// (see gfx::SceneUnit) by the scene's file path (Scene::SceneState::filePath), in the user profile's units.txt, read when
// first asked for and written at each change. none: not told, taken as gfx::GuessUnit says. ui thread
[[nodiscard]] std::optional<float> RememberedUnit(std::string_view filePath);
void RememberUnit(std::string_view filePath, std::optional<float> metersPerUnit); // none forgets it
// the unit chosen for the model about to be installed (the file browser's Units as it opens, SPEEDO_UNITS at startup, a
// pasted pose's): set and remembered for its file as it installs; none, automatic, forgets the file's then. ui thread
void ChooseSceneUnit(std::optional<float> metersPerUnit);
// the rendering's quality the user chose (View > Quality: gfx::Scene::Settings::quality's, 0 for the device's), kept by
// its name in the user profile's quality.txt and taken at startup where SPEEDO_QUALITY names none: 0 where none was
// chosen, the device's then. ui thread
[[nodiscard]] uint8_t SavedQuality();
void SaveQuality(uint8_t quality);

// the files opened last (File > Open Recent), newest first, at most kRecentFileCount of them: read from the user profile
// (recent.txt) when first asked for, and written back whenever they change. ui thread
inline constexpr size_t kRecentFileCount = 6;
[[nodiscard]] const std::vector<RecentFile>& RecentFiles();
// makes it the newest (moved there if it is in the list already, the oldest dropped past kRecentFileCount)
void AddRecentFile(RecentFile file);
void ClearRecentFiles();
// what the menu calls it: the file's name, or the first's and how many more; and beside it, the folder holding them and
// how they were opened (several side by side or as authored, on a ground plane)
[[nodiscard]] std::string RecentFileName(const RecentFile& file);
[[nodiscard]] std::string RecentFileDetail(const RecentFile& file);

// recreates the swapchain at the current surface size, and everything sized after it. caller holds gDrawMutex.
// returns false if the surface has no area (minimized), in which case nothing is recreated.
bool RecreateWindowDependentObjects(RHI& rhi, platform::Window& window);

} // namespace windowedapplication

} // namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
