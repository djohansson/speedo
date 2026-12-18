#pragma once

#include <gfx/gpu.h>
#include <gfx/imguirenderer.h>
#include <gfx/scene.h>
#include <gfx/shaders/types/slots.h>
#include <gfx/shaders/types/ui.h>
#include <gfx/views.h>

#include "framestats.h"
#include "preview.h"
#include "thumbnails.h"

#include <platform/imguilayer.h>
#include <platform/windowedapplication.h>

#include <core/loadqueue.h>
#include <core/inputstate.h>
#include <core/task.h>

#include <array>
#include <atomic>
#include <cstdint>
#include <filesystem>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

namespace windowedapplication
{
struct RecentFile;
}

// whether the client runs for a script, not for a person: headless (PlatformIsHeadless), its window in the background
// (SPEEDO_BACKGROUND=1) or exiting after so many frames (SPEEDO_AUTOLOAD_EXIT). Nothing then waits on a person: no
// test assets offered, no alert when the gpu can't run the client (see rhi::Unsupported)
[[nodiscard]] bool AutomatedRun();

// the client's windowed application (see platform::WindowedApplication): it owns the rhi, draws the scene (gfx::Scene)
// through the window's views, and runs the user interface (platform::ImGuiLayer, drawn by gfx::ImGuiRenderer), the frame loop and the loads
class WindowedApplication : public platform::WindowedApplication
{	
public:
	~WindowedApplication() override;

	// recreates the swapchain and what is sized after it (unless minimized)
	void OnResizeFramebuffer(WindowHandle window, int width, int height) override;
	// the change waits for Draw to stop presenting, and for what it presented to be shown (see Draw)
	void RequestWindowChange(core::std_extra::move_only_function<void()> change) override;
	void OnInputStateChanged(const core::InputState& input);
	
	// call as soon as you want the application to redraw itself, e.g. after changing the scene or camera
	// typically called from the ticking function, but can be called from anywhere (e.g. from a file dialogue callback after loading a new scene)
	void PrepareDraw();

	// will redraw the application as soon as possible. typically this should not be called directly, 
	// but rather PrepareDraw should be called to schedule a draw, and then the application will call Draw at the appropriate time.
	// returns false if no frame was presented (e.g. minimized window), so the caller can back off
	[[nodiscard]] bool Draw();

	// waits for all in-flight work and destroys the rhi. must be called while the application is still registered
	// in core::gApplication (i.e. before the last shared_ptr to it is released), since device objects resolve their
	// instance/device through Application::Get(), which returns null once the application is being destroyed.
	void Shutdown();

	[[nodiscard]] gfx::RHI& GetRHI() noexcept { return *myRHI; }
	[[nodiscard]] const gfx::RHI& GetRHI() const noexcept { return *myRHI; }
	[[nodiscard]] gfx::Views& GetViews() noexcept { return *myViews; }
	[[nodiscard]] gfx::Scene& GetScene() noexcept { return *myScene; }

	// the file browser's preview (see Preview): requested by the ui, made by the next Draw, null until then. recorded in
	// the frames the ui marks it visible in. ui thread
	void RequestPreview() noexcept { myPreviewRequested.store(true, std::memory_order_relaxed); }
	[[nodiscard]] Preview* GetPreview() noexcept { return myPreviewReady.load(std::memory_order_acquire) ? myPreview.get() : nullptr; }
	void SetPreviewVisible(bool visible) noexcept { myPreviewVisible.store(visible, std::memory_order_relaxed); }

protected:
	WindowedApplication(
		std::string_view name,
		core::Environment&& env);

private:
	// the file browser (File > Open...): folders and the files the client loads as tiles, with multi-select, the
	// selection previewed off-screen (see Preview), and opened side by side or as authored. ui thread, in PrepareDraw
	void InternalDrawBrowser();
	// Edit > Copy Scene (ctrl/cmd+shift+c): the view as the variables that reproduce it, to the clipboard
	void InternalCopyScene();
	// Edit > Paste Scene (ctrl/cmd+shift+v): a pose of Copy Scene's from the clipboard, applied (see PrepareDraw)
	void InternalPasteScene();
	// Edit > Record Camera Path (ctrl/cmd+shift+r): starts recording the first view's pose every frame, to a file in the
	// user folder's camera-paths that SPEEDO_CAMERA_PATH=@<file> replays, or stops it (see Views::RecordPath)
	void InternalToggleCameraRecording();
	// opens what the browser or File > Open Recent says (a file by its type, or several models as one, see RecentFile),
	// and makes it the most recent. ui thread
	void InternalOpen(const windowedapplication::RecentFile& file);
	// before a frame: the window's changes (RequestWindowChange), the presentation the ui asked for, exclusive fullscreen,
	// and the swapchain (or headless, the image) and the render targets resized after the window. false where no frame is
	// drawn now (a change under way, minimized, no area). draw thread, under gDrawMutex (windowedapplicationwindow.cpp)
	[[nodiscard]] bool InternalPrepareWindow(gfx::Swapchain* swapchain);
	// before a frame (what it makes submits and waits of its own): the window (InternalPrepareWindow, whose false it returns),
	// then what the scene makes once its shaders are compiled (Scene::Prepare), and the browser's preview, made once
	// asked for and the scene ready, and prepared the same. draw thread, under gDrawMutex
	[[nodiscard]] bool InternalPrepare(gfx::Swapchain* swapchain);
	// a view's capture (see gViewCaptureRequest), before the frame: one the ui asked for begun, its image made and the
	// scene drawing the view alone into it (Scene::BeginViewCapture), or one read back ended, the scene drawing into the
	// window's output again; with the graphics queues idle. returns whether the frame is one of a capture's, which
	// acquires and presents nothing (the window keeps its last frame) and leaves the window's changes for after.
	// draw thread, under gDrawMutex
	[[nodiscard]] bool InternalPrepareViewCapture();

	// the frame being drawn, as its phases take it (see Draw): begun once its slot's last frame is done, then updated
	// (InternalUpdate), recorded (InternalRecord), submitted and presented. draw thread, under gDrawMutex
	struct FrameContext
	{
		gfx::QueueRecorder graphics; // the graphics queue, and the frame's command pool of it
		gfx::Swapchain* swapchain = nullptr; // none headless
		uint16_t frameSlot = 0; // the frame's slot of the per frame buffers (see SHADER_TYPES_FRAME_COUNT)
		uint16_t outputIndex = 0; // the output's image it is drawn into (the swapchain's, or headless the image output's)
		bool drawPreview = false; // the browser's preview drawn this frame (see SetPreviewVisible)
		std::vector<core::TaskHandle> callbacks; // run by the frame's submit's timeline once the gpu is done with it
		gfx::Semaphore acquireSemaphore; // the acquired image's (none headless), which the frame's submit waits for
	};
	// the frame's updates of its per frame buffers, before its command buffer is begun: the scene's, and the preview's
	// where drawn (their updates submit command buffers of their own, ordered before the frame's)
	void InternalUpdate(FrameContext& frame);
	// what the frame's first submission waits for: the acquire (see FrameQueues)
	[[nodiscard]] gfx::QueueDeviceSyncInfo InternalFrameWaits(FrameContext& frame);
	// the frame recorded onto queues, in order: the preview (its image sampled by the ui), the scene with the ui drawn over
	// it, then the captures asked for
	void InternalRecord(gfx::FrameQueues& queues, FrameContext& frame);
	// the frame's last graphics submission sent, after what it waits for (see FrameQueues::TakeGraphics), and the image
	// presented (by the queue the swapchain says): what the present waits on and its fences kept by the frame's slot
	// (InternalRetirePresents)
	void InternalSubmit(gfx::FrameQueues& queues, FrameContext& frame);

	
	std::unique_ptr<gfx::RHI> myRHI;
	std::unique_ptr<gfx::Views> myViews; // of the window
	// what the scene draws into: the window's swapchain, or headless (PlatformIsHeadless: no surface to present to) an
	// image, myImageOutput, which the frames' ui is drawn over and captures read back
	std::unique_ptr<gfx::RenderOutput> myOutput;
	gfx::ImageOutput* myImageOutput = nullptr;
	// headless: the window's framebuffer size, width << 32 | height, as its last resize reported (see OnResizeFramebuffer),
	// which Draw sizes the image after
	std::atomic_uint64_t myFramebufferSize = 0;
	std::unique_ptr<gfx::Scene> myScene; // drawn through the views
	// the view's capture drawing (see InternalPrepareViewCapture): its image, the frames left before it is read back (0:
	// read back, ended before the next frame), and where it is saved. draw thread
	struct ViewCapture
	{
		std::unique_ptr<gfx::ImageOutput> output;
		uint32_t frameCount = 0;
		std::filesystem::path path;
		core::std_extra::move_only_function<void(bool saved)> done;
	};
	std::optional<ViewCapture> myViewCapture;
	std::unique_ptr<platform::ImGuiLayer> myImGui; // the user interface: imgui's context and frames
	std::unique_ptr<gfx::ImGuiRenderer> myImGuiRenderer; // which draws them
	uint64_t myImGuiShaderGeneration = 0; // the scene's last shader reload its shaders took (see InternalPrepare)
	std::vector<UiBlurRect> myUiBlurRects; // the ui frame drawn's frosted panels (see Draw), draw thread only
	FrameStats myFrameStats; // the frame rate, submits per frame and frame times (see Draw), draw thread only
	std::unique_ptr<Preview> myPreview; // made on the draw thread once requested (see RequestPreview)
	// the browser's thumbnails, and its image preview (one big slot): made with its first frame, ui thread. destroyed after
	// imgui's renderer, which destroys their textures
	std::unique_ptr<Thumbnails> myThumbnails;
	std::unique_ptr<Thumbnails> myImagePreview;
	// the About window's icon (resources/icons/speedo.png), loaded when it first opens (once tried: a missing file isn't
	// read again each frame), ui thread. registered with imgui, whose renderer destroys its texture: destroyed after it,
	// as the thumbnails are
	std::unique_ptr<ImTextureData> myAboutIcon;
	bool myAboutIconTried = false;
	std::atomic_bool myPreviewRequested = false;
	std::atomic_bool myPreviewReady = false;
	std::atomic_bool myPreviewVisible = false;
	// the frames' slots of the per frame buffers (see SHADER_TYPES_FRAME_COUNT), taken in turn: the next one, and per
	// slot the graphics timeline value the last frame in it signaled, which the frame that next writes the slot before it
	// waits for (see Draw)
	// the window's framebuffer was resized (OnResizeFramebuffer, main thread): Draw recreates the swapchain
	std::atomic_bool myResizeRequested = false;
	// a window change (RequestWindowChange): asked for, then Draw stopped and its presents shown, the main thread changing
	// the window (Draw skips frames meanwhile), done. one at a time: the ones asked for meanwhile wait their turn
	enum WindowChangeState : uint8_t
	{
		kWindowChangeNone,
		kWindowChangeRequested,
		kWindowChangeChanging,
	};
	std::atomic<WindowChangeState> myWindowChangeState = kWindowChangeNone;
	std::mutex myWindowChangesMutex;
	std::vector<core::std_extra::move_only_function<void()>> myWindowChanges; // guarded by myWindowChangesMutex
	uint32_t myFrameSlot = 0;
	// per frame slot, what its frame presented with: the semaphore the present waited on, and its present fences, where the
	// device has them (VK_EXT_swapchain_maintenance1). released when the slot comes round again (InternalRetirePresents)
	std::array<std::vector<gfx::Semaphore>, SHADER_TYPES_FRAME_COUNT> myPresentSemaphores;
	std::array<std::vector<rhi::Fence<gfx::kGraphicsApi>>, SHADER_TYPES_FRAME_COUNT> myPresentFences;
	void InternalRetirePresents(uint32_t frameSlot);
	void InternalRetirePresents(gfx::Swapchain& swapchain);
	std::array<uint64_t, SHADER_TYPES_FRAME_COUNT> myFrameSlotTimelines{};
	// the frames are recorded onto the compute queue too: the device runs it beside the graphics queue, a queue apart
	// (rhi::DeviceLimits::asyncCompute, see gfx::FrameQueues)
	bool myAsyncCompute = false;
	// the window's presentation (View > Presentation): what the ui asked for, which Draw applies to the swapchain before
	// its next frame (Swapchain::Configure), and what the swapchain has, with what the surface supports (the modes' bits,
	// and the image counts). packed by PackPresentation, 8 bits each (none: 0)
	struct Presentation
	{
		rhi::PresentationMode mode = rhi::PresentationMode::kFifo;
		uint32_t imageCount = 0;
		uint32_t modes = 0;
		uint32_t minImageCount = 0;
		uint32_t maxImageCount = 0; // 0: no limit
	};
	std::atomic_uint64_t myPresentationRequest = 0;
	std::atomic_uint64_t myPresentation = 0;
	[[nodiscard]] static constexpr uint64_t PackPresentation(const Presentation& presentation) noexcept
	{
		return (1ULL << 63) | (static_cast<uint64_t>(presentation.modes & 0xffU) << 32) |
			   (static_cast<uint64_t>(presentation.mode) << 24) | ((presentation.maxImageCount & 0xffU) << 16) |
			   ((presentation.minImageCount & 0xffU) << 8) | (presentation.imageCount & 0xffU);
	}
	[[nodiscard]] static constexpr Presentation UnpackPresentation(uint64_t packed) noexcept
	{
		return {
			.mode = static_cast<rhi::PresentationMode>((packed >> 24) & 0xffU),
			.imageCount = static_cast<uint32_t>(packed & 0xffU),
			.modes = static_cast<uint32_t>((packed >> 32) & 0xffU),
			.minImageCount = static_cast<uint32_t>((packed >> 8) & 0xffU),
			.maxImageCount = static_cast<uint32_t>((packed >> 16) & 0xffU)};
	}
	std::string myImGuiIniSettings;
	static std::mutex gDrawMutex; //NOLINT(readability-identifier-naming) only ever locked exclusively
	static core::LoadQueue gLoads; //NOLINT(readability-identifier-naming) asset loads, shown with their progress
	static bool gShowAbout; //NOLINT(readability-identifier-naming)
	static bool gShowFps; //NOLINT(readability-identifier-naming)
};

} // namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE

