#pragma once

#include <core/bounds.h>
#include <gfx/asset.h>
#include <gfx/camera.h>
#include <gfx/gpu.h>
#include <gfx/shaders/types/view.h>

#include <core/concurrentaccess.h>
#include <core/inputstate.h>

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <optional>
#include <string>
#include <span>
#include <vector>

#include <glm/glm.hpp>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

// a viewport of the output's in the render target, which is scale of its size each way (see FrameInputs::upscaling): its
// edges at the scaled ones, rounded down, so that a grid's cells stay side by side
[[nodiscard]] ViewportCreateDesc ScaleViewport(const ViewportCreateDesc& viewport, glm::vec2 scale);

// the views of a window, split screen in a grid: a camera each, controlled with the mouse and keyboard over its view,
// and the buffers (one per frame) the shaders read the views' view projections from
class Views final
{
public:
	Views(Device& device, glm::uvec2 framebufferExtent);
	Views(const Views&) = delete;
	Views(Views&&) noexcept = delete;
	~Views();

	Views& operator=(const Views&) = delete;
	Views& operator=(Views&&) noexcept = delete;

	// the grid's width and height in views. read on the draw thread, which is the only one that changes it.
	[[nodiscard]] glm::uvec2 GetGrid() const noexcept { return myGrid; }
	[[nodiscard]] const Buffer& GetBuffer(size_t frameIndex) const noexcept { return myBuffers[frameIndex]; }

	// lays the views out over the framebuffer again, e.g. after a resize. call on the draw thread.
	void OnResizeFramebuffer(glm::uvec2 framebufferExtent);
	// changes the grid (at most SHADER_TYPES_SPLIT_VIEW_COUNT views): a view it adds takes the first view's camera (its
	// pose, projection, sensor and lens, and the scene camera it looks through). call on the draw thread.
	void OnResizeGrid(glm::uvec2 grid);
	// moves the active view's camera (the one under the mouse, or being dragged) by the input, and scales the movement
	// speed with the scroll wheel (the next frame uploads it, see Upload).
	void OnInputStateChanged(const core::InputState& input);

	// moves every camera back from bounds (looking down -z at its center, from pitch radians above: positive looks down;
	// nullopt: from as far above as leaves the view's top kFrameSkyShare to the sky, by its field of view) until all of
	// it is in view, fits the near and far planes to its size, as far as reach too (a ground beyond it, see ModelGround),
	// or with no far plane where the scene reaches the horizon (a ground to the horizon), back far enough for its whole
	// bounding sphere to fit the field of view where whole (a row of copies, which fills it: see Scene::LoadVariants; else
	// 1.4 times its radius, a compact model's), and sets the movement speed after
	// it (see GetMoveSpeed); view: that view's camera alone. call on the draw thread.
	void FrameBounds(
		const Bounds3f& bounds,
		const Bounds3f& reach,
		std::optional<float> pitch = 0.0F,
		bool horizon = false,
		bool whole = false,
		std::optional<size_t> view = std::nullopt);
	// places every view's camera at eye (world space), turned by rotation (pitch, yaw and roll, in radians: see
	// CameraCreateDesc::cameraRotation), keeping its projection (e.g. SPEEDO_CAMERA, for measurements and screenshots).
	// any thread
	void Place(const glm::vec3& eye, const glm::vec3& rotation);
	// and one view's (SPEEDO_CAMERA_VIEWS: a camera of its own each, as split screen has them), if there is that view
	void Place(size_t view, const glm::vec3& eye, const glm::vec3& rotation);
	// turns every view about the vertical axis (radians of yaw), and moves it forward (along where it looks), where it is
	void Turn(float yaw, float forward = 0.0F);
	// moves every view around the scene's bounds' center (radians of yaw about the vertical, and of pitch, positive
	// looking down from above, at most a little short of straight down or up), at its distance, looking at the center
	// (e.g. dragging the file browser's preview; one view only: SPEEDO_CAMERA_VIEWS=around). any thread
	void Orbit(float yaw, float pitch, std::optional<size_t> view = std::nullopt);

	// the installed model's bounds, those the views frame (without its ground, see Model::GetFramedBounds) and cameras
	// (see ModelDesc::cameras): sets the views to its first camera, or frames them if it has none, from framePitch above
	// (see FrameBounds; horizon: it reaches the horizon, so no far plane where a camera leaves it out). keepViews: the
	// views stay where they are, looking through the camera they did (the installed model loaded again, see
	// Scene::LoadModelAgain), their far plane following horizon. call on the draw thread.
	void SetScene(
		const Bounds3f& bounds,
		const Bounds3f& framed,
		std::vector<SceneCamera> cameras,
		std::optional<float> framePitch = 0.0F,
		bool horizon = false,
		bool frameWhole = false,
		bool keepViews = false);
	// sets a view to one of the scene's cameras (its projection too: field of view, orthographic, near and far planes;
	// not its roll, which the views don't have), or frames the scene's bounds in it (nullopt); without a view, every view
	// the grid has. call on the draw thread.
	void UseSceneCamera(size_t view, std::optional<size_t> camera);
	void UseSceneCamera(std::optional<size_t> camera);
	// a view stops looking through a scene camera, where it is (free). any thread.
	void FreeSceneCamera(size_t view);
	// the scene's cameras as an animation moves them (see Model::GetCameras): each view follows the one it looks through,
	// if it is animated (SceneCamera::animated). any thread.
	void UpdateSceneCameras(std::span<const SceneCamera> cameras);
	// the scene's camera names, and which one a view looks through (nullopt: free, framed, or a view the grid doesn't
	// have). any thread.
	[[nodiscard]] std::vector<std::string> GetSceneCameraNames() const;
	[[nodiscard]] std::optional<size_t> GetSceneCamera(size_t view) const;

	// how fast the cameras move (with w, a, s, d), in units per second: a quarter of the framed bounds' radius, so
	// crossing them takes the same time whatever the scale of the model. any thread.
	[[nodiscard]] float GetMoveSpeed() const noexcept { return myMoveSpeed.load(std::memory_order_relaxed); }
	void SetMoveSpeed(float speed) noexcept;

	// a view's camera's sensor height (mm, see gfx::camera::Sensor) and focal length (mm), which give its vertical field
	// of view (camera::FieldOfView; a scene camera's yfov reads as a focal length on the sensor, the default 75 degrees as
	// 15.6 mm on full frame). a change of the sensor keeps the focal length, so the field of view narrows on a smaller
	// sensor, as a lens's does. a view the grid doesn't have keeps its sensor and lens (a view of the split screen each,
	// SHADER_TYPES_SPLIT_VIEW_COUNT), and takes the first view's when the grid adds it, with its field of view (see
	// OnResizeGrid). any thread.
	[[nodiscard]] float GetSensorHeight(size_t view) const noexcept { return InternalLens(view).sensorHeight.load(std::memory_order_relaxed); }
	void SetSensorHeight(size_t view, float height);
	[[nodiscard]] float GetFocalLength(size_t view) const;
	void SetFocalLength(size_t view, float focalLength);
	[[nodiscard]] float GetFieldOfView(size_t view) const;
	void SetFieldOfView(size_t view, float fieldOfView);

	// a view's camera's lens (see gfx/lens.h, ViewCamera::lens; the scene applies it as it records a frame, before the
	// views upload): a prime's focal length, which pins the view's field of view (the framing and the scene cameras take
	// it, and the field of view's setters keep it; none for the pinhole, whose focal length is any), and the margin the
	// view is rendered wider by (the tangent of half the field of view times it: the lens's image reads the ideal image
	// beyond the sensor's corner under barrel distortion, and the red or the blue beyond the green's under lateral chromatic
	// aberration, see LensSample in lens.slang), so that the camera's fovY, the projection's, is the field rendered, and
	// GetFieldOfView the nominal one, the lens's; and an anamorphic lens's squeeze (lens::Prescription::squeeze, 1 for a
	// spherical lens): its image, squeezed that much across onto the sensor, is shown unsqueezed, that much wider than the
	// sensor (the view letterboxed to it, as to a scene camera's aspect ratio, see GetViewports), so the field across is
	// the squeeze times a spherical lens's. any thread.
	void SetLens(size_t view, std::optional<float> focalLength, float margin, float squeeze = 1.0F);
	[[nodiscard]] float GetLensMargin(size_t view) const noexcept { return InternalLens(view).margin.load(std::memory_order_relaxed); }
	[[nodiscard]] float GetLensSqueeze(size_t view) const noexcept { return InternalLens(view).squeeze.load(std::memory_order_relaxed); }

	// writes the views (ViewData: view projections, eyes, viewports) to frameIndex's buffer from the cameras as they are
	// now, and returns those cameras: what the frame draws with, so what it culls by and fits its shadows and clusters
	// to. the other frame indices' buffers may still be in use. call on the draw thread, recording that frame (after its
	// fence). with temporal upscaling (see FrameInputs::upscaling) the frame is rendered at viewportScale of the output's
	// size each way, and with jitter its projections are offset by a point of a sequence a frame, within a pixel (the
	// cameras returned aren't: what is culled and fitted by doesn't need it), and each view's image scaled by its exposure
	// before tonemapping (ViewData::exposure; past those given, the first's, 1 without any)
	// the jitter's sequence started again, and no last frame to move from, as on the first frame drawn (see
	// Scene::RestartSequences). call on the draw thread, before its frame's Upload
	void RestartSequences() noexcept
	{
		myJitterFrame = 0;
		myUploaded.clear();
	}

	// a view drawn alone, into an image of its own (a view's capture, see Scene::BeginViewCapture): its camera over the
	// whole of extent (of the view's aspect ratio), as the frame's only view; exposures and scotopics are then its
	struct Solo
	{
		size_t view = 0;
		glm::uvec2 extent{};
	};
	[[nodiscard]] std::vector<Camera> Upload(
		uint32_t frameIndex, glm::vec2 viewportScale = glm::vec2(1.0F), bool jitter = false, std::span<const float> exposures = {},
		std::span<const float> scotopics = {}, std::optional<Solo> solo = std::nullopt);

	// a path of poses (eye and rotation, as Place takes them): Upload places the views at the next before each frame it
	// writes, so one pose a frame, and keeps them at the last (SPEEDO_CAMERA_PATH: an exact, repeatable move, whatever the
	// frame times and in whatever order the draw calls run). any thread.
	void FollowPath(std::vector<std::pair<glm::vec3, glm::vec3>> poses);
	// whether poses of the path are left to place. any thread.
	[[nodiscard]] bool OnPath() const;
	// the path followed again from its first pose, by the next Upload: its frames drawn again after one drew without a
	// pipeline (SPEEDO_CAPTURE_PATH's captures). any thread.
	void RestartPath();
	// records the first view's pose each frame Upload writes, a line each as FollowPath's poses are read
	// (SPEEDO_CAMERA_RECORD=<file>, replayed by SPEEDO_CAMERA_PATH=@<file>: what a hand-flown move showed, frame by frame),
	// to file every kRecordWriteFrameCount frames and as it stops. any thread.
	void RecordPath(std::filesystem::path file);
	// the recording stopped (see RecordPath), its poses written out and what it holds printed; as the views go too. any
	// thread.
	void StopRecording();
	[[nodiscard]] bool IsRecording() const;
	// the pose of the path the last Upload placed, if it placed one of the path's for the first time (not the last kept):
	// which pose the frame being recorded draws (SPEEDO_CAPTURE_PATH). call on the draw thread, after Upload.
	[[nodiscard]] std::optional<size_t> GetPlacedPose() const;

	// where each view draws in the framebuffer: its grid cell, letterboxed to its camera's aspect ratio. any thread.
	[[nodiscard]] std::vector<ViewportCreateDesc> GetViewports() const;

	// a view's camera (a copy), if there is that view. any thread.
	[[nodiscard]] std::optional<Camera> GetCamera(size_t view) const;

private:
	void InternalLayout();

	std::vector<Buffer> myBuffers;
	core::ConcurrentAccess<std::vector<gfx::Camera>> myCameras;
	// what the last Upload wrote per view, which the next writes as its previous frame (ViewData::previousViewProjection).
	// the draw thread's
	struct Uploaded
	{
		glm::mat4 viewProjection;
		glm::mat4 unjittered; // the view projection without the jitter, by which the next tells whether the view moved
		glm::vec4 eye;
		glm::vec4 viewport;
		glm::vec2 jitter;
		uint32_t stillFrameCount = 0; // ViewData::stillFrameCount
	};
	std::vector<Uploaded> myUploaded;
	uint32_t myJitterFrame = 0; // the frames jittered (Upload's), the sequence's place
	glm::uvec2 myFramebufferExtent{};
	glm::uvec2 myGrid{1, 1};
	std::optional<size_t> myActiveCamera;
	struct Scene
	{
		Bounds3f bounds;
		Bounds3f framed; // what the views frame and orbit (the bounds without a ground)
		std::optional<float> framePitch = 0.0F; // from how far above (see FrameBounds)
		bool horizon = false; // it reaches the horizon (see SetScene)
		bool frameWhole = false; // framed whole (see FrameBounds)
		std::vector<SceneCamera> cameras;
		std::array<std::optional<size_t>, SHADER_TYPES_SPLIT_VIEW_COUNT> current{}; // the camera each view looks through
	};
	core::ConcurrentAccess<Scene> myScene;
	// see UseSceneCamera: a view, or every view the grid has (nullopt)
	void InternalUseSceneCamera(std::optional<size_t> view, std::optional<size_t> camera);
	// a scene camera's pose and projection, for a view or every view (see UseSceneCamera)
	void InternalApplySceneCamera(const SceneCamera& camera, const Bounds3f& bounds, bool horizon, std::optional<size_t> view);
	static constexpr float kDefaultMoveSpeed = 5.0F; // until a model is framed
	static constexpr float kFrameSkyShare = 1.0F / 3.0F; // of a view's height, over the horizon (see FrameBounds)

	std::atomic<float> myMoveSpeed{kDefaultMoveSpeed};
	// a view's sensor and lens (see SetSensorHeight, SetLens)
	struct ViewLens
	{
		std::atomic<float> sensorHeight{24.0F}; // full frame's
		std::atomic<float> focalLength{0.0F}; // a prime's, which pins the field of view; 0 none
		std::atomic<float> margin{1.0F};
		std::atomic<float> squeeze{1.0F};
	};
	std::array<ViewLens, SHADER_TYPES_SPLIT_VIEW_COUNT> myLenses{};
	[[nodiscard]] const ViewLens& InternalLens(size_t view) const noexcept { return myLenses[std::min(view, myLenses.size() - 1)]; }
	[[nodiscard]] ViewLens& InternalLens(size_t view) noexcept { return myLenses[std::min(view, myLenses.size() - 1)]; }
	// a view's camera's fovY, the field rendered, from the nominal field of view and back (see SetLens), and the nominal
	// field a framing, a scene camera or a setter takes: the view's lens's where one pins it, else the one given
	[[nodiscard]] float InternalRenderedFov(size_t view, float nominal) const noexcept;
	[[nodiscard]] float InternalNominalFov(size_t view, float rendered) const noexcept;
	[[nodiscard]] float InternalPinnedFov(size_t view, float fieldOfView) const noexcept;
	// see FollowPath: the poses, and the next to place
	struct Path
	{
		std::vector<std::pair<glm::vec3, glm::vec3>> poses;
		size_t next = 0;
		std::optional<size_t> placed; // see GetPlacedPose
	};
	core::ConcurrentAccess<Path> myPath;
	// see RecordPath: the file, the poses recorded (the file's text), their count, and when the first and the last were
	struct Recording
	{
		std::filesystem::path file;
		std::string poses;
		uint32_t poseCount = 0;
		std::chrono::steady_clock::time_point first;
		std::chrono::steady_clock::time_point last;
	};
	core::ConcurrentAccess<Recording> myRecording;
	static void InternalWriteRecording(const Recording& recording);
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
