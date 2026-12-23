#include <gfx/views.h>

#include <gfx/physicalcamera.h>

#include <gfx/shaders/types/slots.h>
#include <gfx/shaders/types/view.h>

#include <core/assert.h>
#include <core/file.h>
#include <core/glm_extra.h>
#include <core/math.h>
#include <core/profiling.h>

#include <glm/gtc/matrix_transform.hpp>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <format>
#include <print>
#include <span>


namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

Views::Views(Device& device, glm::uvec2 framebufferExtent)
	: myFramebufferExtent(framebufferExtent)
{
	ZoneScopedN("Views()");

	myBuffers.reserve(SHADER_TYPES_FRAME_COUNT);
	for (uint32_t frameIt = 0; frameIt < SHADER_TYPES_FRAME_COUNT; frameIt++)
		myBuffers.emplace_back(BufferCreateDesc{
			device.CreateDeviceObjectCreateDesc(std::format("ViewBuffer{}", frameIt)),
			SHADER_TYPES_VIEW_COUNT * sizeof(ViewData),
			rhi::BufferUsage::kStorage,
			rhi::MemoryProperty::kHostVisible});

	InternalLayout();
}

Views::~Views()
{
	StopRecording();
}

void Views::StopRecording()
{
	// the poses recorded since the last write (see RecordPath), and at what pace: a replay draws one a frame, at
	// SPEEDO_TIME_FRAME_SECONDS each
	auto recording = myRecording.Write();
	auto& state = recording.Get();
	if (!state.file.empty() && state.poseCount > 0)
	{
		InternalWriteRecording(state);
		auto seconds = std::chrono::duration<double>(state.last - state.first).count();
		std::println(
			stderr,
			"camera path recorded: {} poses over {:.2f} s in {} (a frame every {:.4f} s; SPEEDO_CAMERA_PATH=@<file> replays it)",
			state.poseCount,
			seconds,
			state.file.string(),
			state.poseCount > 1 ? seconds / static_cast<double>(state.poseCount - 1) : 0.0);
	}
	state = Recording{};
}

bool Views::IsRecording() const
{
	return !myRecording.Read().Get().file.empty();
}

void Views::InternalWriteRecording(const Recording& recording)
{
	if (auto written = core::file::Write(recording.file, std::as_bytes(std::span(recording.poses))); !written)
		std::println(stderr, "SPEEDO_CAMERA_RECORD: couldn't write {}: {}", recording.file.string(), written.error().message());
}

ViewportCreateDesc ScaleViewport(const ViewportCreateDesc& viewport, glm::vec2 scale)
{
	auto scaled = viewport;
	auto x = static_cast<uint32_t>(static_cast<float>(viewport.x) * scale.x);
	auto y = static_cast<uint32_t>(static_cast<float>(viewport.y) * scale.y);
	auto right = static_cast<uint32_t>(static_cast<float>(viewport.x + viewport.width) * scale.x);
	auto bottom = static_cast<uint32_t>(static_cast<float>(viewport.y + viewport.height) * scale.y);
	scaled.x = static_cast<uint16_t>(x);
	scaled.y = static_cast<uint16_t>(y);
	scaled.width = static_cast<uint16_t>(std::max(right, x + 1) - x);
	scaled.height = static_cast<uint16_t>(std::max(bottom, y + 1) - y);
	return scaled;
}

namespace views
{

// the textures' mip bias while jittering (see ViewData::textureLodBias), past the render scale's: the resolve averages
// what the frames sampled, so they may sample finer (FSR's recommendation takes a whole level, which shimmers more)
constexpr float kJitterTextureLodBias = -0.5F;

// how far a view's still frames are counted (ViewData::stillFrameCount): past what anything reading them waits for
constexpr uint32_t kStillFrameCount = 1024;

// how many frames a recorded path (see Views::RecordPath) is written out after: a second at 60 frames a second, so a
// client that ends without its views going loses no more
constexpr uint32_t kRecordWriteFrameCount = 60;

// the radical inverse of index in base: Halton's sequence
[[nodiscard]] float Halton(uint32_t index, uint32_t base)
{
	float fraction = 1.0F;
	float result = 0.0F;
	for (; index > 0; index /= base)
	{
		fraction /= static_cast<float>(base);
		result += fraction * static_cast<float>(index % base);
	}
	return result;
}

} // namespace views

// lays out a camera per view, over the framebuffer
void Views::InternalLayout()
{
	auto cameras = myCameras.Write();

	// a view the grid adds takes the first view's camera: its pose and projection, and its sensor and lens (see SetLens;
	// the first view itself the default field through its lens)
	auto before = cameras.Get().size();
	cameras.Get().resize(static_cast<size_t>(myGrid.x) * myGrid.y);
	for (size_t cameraIt = before; cameraIt < cameras.Get().size(); cameraIt++)
	{
		if (cameraIt == 0)
		{
			cameras.Get()[cameraIt].GetDesc().fovY = InternalRenderedFov(cameraIt, InternalPinnedFov(cameraIt, CameraCreateDesc{}.fovY));
			continue;
		}
		const auto& first = myLenses.front();
		auto& lens = InternalLens(cameraIt);
		lens.sensorHeight.store(first.sensorHeight.load(std::memory_order_relaxed), std::memory_order_relaxed);
		lens.focalLength.store(first.focalLength.load(std::memory_order_relaxed), std::memory_order_relaxed);
		lens.margin.store(first.margin.load(std::memory_order_relaxed), std::memory_order_relaxed);
		lens.squeeze.store(first.squeeze.load(std::memory_order_relaxed), std::memory_order_relaxed);
		cameras.Get()[cameraIt] = cameras.Get().front();
	}

	auto width = myFramebufferExtent.x / myGrid.x;
	auto height = myFramebufferExtent.y / myGrid.y;

	for (uint32_t j = 0; j < myGrid.y; j++)
	{
		for (uint32_t i = 0; i < myGrid.x; i++)
		{
			// the cell, or the largest rectangle of the camera's aspect ratio centered in it; the view's anamorphic lens's
			// image is the squeeze wider than the sensor's (the cell's, or the camera's), see SetLens
			auto view = (static_cast<size_t>(j) * myGrid.x) + i;
			auto& camera = cameras.Get()[view];
			auto& viewport = camera.GetDesc().viewport;
			auto squeeze = GetLensSqueeze(view);
			auto aspectRatio = camera.GetDesc().aspectRatio;
			if (squeeze != 1.0F && height > 0)
				aspectRatio = (aspectRatio > 0.0F ? aspectRatio : static_cast<float>(width) / static_cast<float>(height)) * squeeze;
			auto viewWidth = width;
			auto viewHeight = height;
			if (aspectRatio > 0.0F && height > 0)
			{
				if (static_cast<float>(width) / static_cast<float>(height) > aspectRatio)
					viewWidth = std::max(1U, static_cast<uint32_t>(std::lround(static_cast<float>(height) * aspectRatio)));
				else
					viewHeight = std::max(1U, static_cast<uint32_t>(std::lround(static_cast<float>(width) / aspectRatio)));
			}
			viewport.x = static_cast<uint16_t>((i * width) + ((width - viewWidth) / 2));
			viewport.y = static_cast<uint16_t>((j * height) + ((height - viewHeight) / 2));
			viewport.width = static_cast<uint16_t>(viewWidth);
			viewport.height = static_cast<uint16_t>(viewHeight);
			camera.UpdateAll();
		}
	}
}

std::vector<ViewportCreateDesc> Views::GetViewports() const
{
	auto cameras = myCameras.Read();
	std::vector<ViewportCreateDesc> viewports;
	viewports.reserve(cameras.Get().size());
	for (const auto& camera : cameras.Get())
		viewports.push_back(camera.GetDesc().viewport);
	return viewports;
}

void Views::OnResizeFramebuffer(glm::uvec2 framebufferExtent)
{
	{
		// input handling reads the extent and grid with the cameras locked
		auto cameras = myCameras.Write();
		myFramebufferExtent = framebufferExtent;
	}
	InternalLayout();
}

void Views::OnResizeGrid(glm::uvec2 grid)
{
	grid = glm::max(grid, glm::uvec2(1));
	ENSUREF(
		static_cast<size_t>(grid.x) * grid.y <= SHADER_TYPES_SPLIT_VIEW_COUNT,
		"a {}x{} grid has more views than SHADER_TYPES_SPLIT_VIEW_COUNT ({})",
		grid.x,
		grid.y,
		SHADER_TYPES_SPLIT_VIEW_COUNT);
	{
		auto cameras = myCameras.Write();
		myGrid = grid;
	}
	auto before = myCameras.Read().Get().size();
	InternalLayout();
	// a view the grid drops looks through no scene camera, and one it adds through the first view's (whose pose it took)
	{
		auto viewCount = static_cast<size_t>(grid.x) * grid.y;
		auto scene = myScene.Write();
		auto& current = scene.Get().current;
		for (size_t viewIt = 1; viewIt < current.size(); viewIt++)
			if (viewIt >= viewCount)
				current[viewIt].reset();
			else if (viewIt >= before)
				current[viewIt] = current.front();
	}
}

void Views::FreeSceneCamera(size_t view)
{
	auto scene = myScene.Write();
	if (view < scene.Get().current.size())
		scene.Get().current[view].reset();
}

void Views::FrameBounds(const Bounds3f& bounds, const Bounds3f& reach, std::optional<float> framePitch, bool horizon, bool whole, std::optional<size_t> view)
{
	auto radius = std::max(bounds.Radius(), 1e-3F);
	{
		auto cameras = myCameras.Write();
		for (size_t cameraIt = 0; cameraIt < cameras.Get().size(); cameraIt++)
		{
			if (view && *view != cameraIt)
				continue;
			// far enough back for a sphere around the bounds to fit the view's field of view (the default's 75 degrees, or
			// its lens's where one pins it, see SetLens), from pitch above: all of it where whole (its radius over the sine
			// of half the field of view), else as 1.4 times its radius is in the default field, which a compact model
			// doesn't fill (a row of copies does, and the nearest was cut off)
			auto nominal = InternalPinnedFov(cameraIt, CameraCreateDesc{}.fovY);
			auto distance = (whole ? 1.0F : 1.4F * core::Sin(0.5F * CameraCreateDesc{}.fovY)) * radius / core::Sin(0.5F * nominal);
			// the horizon, pitch over the view's center, is tan(pitch) over tan(half the field of view) of the way to its top
			auto pitch = framePitch.value_or(core::Atan((1.0F - (2.0F * kFrameSkyShare)) * core::Tan(0.5F * nominal)));
			auto eye = bounds.Center() + (distance * glm::vec3(0.0F, core::Sin(pitch), core::Cos(pitch)));
			// and seeing as far as the farthest corner of reach
			auto farPlane = 4.0F * radius;
			for (uint32_t corner = 0; corner < 8; corner++)
			{
				glm::vec3 point(
					(corner & 1U) != 0U ? reach.GetMax().x : reach.GetMin().x,
					(corner & 2U) != 0U ? reach.GetMax().y : reach.GetMin().y,
					(corner & 4U) != 0U ? reach.GetMax().z : reach.GetMin().z);
				farPlane = std::max(farPlane, 1.1F * glm::distance(eye, point));
			}
			auto& camera = cameras.Get()[cameraIt];
			auto& desc = camera.GetDesc();
			desc.position = -eye;
			desc.cameraRotation = glm::vec3(pitch, 0.0F, 0.0F);
			desc.viewport.type = ViewType::Perspective;
			desc.fovY = InternalRenderedFov(cameraIt, nominal);
			desc.aspectRatio = 0.0F;
			desc.farPlane = horizon ? 0.0F : farPlane; // none (see CameraCreateDesc::farPlane)
			desc.nearPlane = farPlane * 1e-4F;
			camera.UpdateAll();
		}
	}

	// the viewports follow the cameras' aspect ratios
	InternalLayout();

	SetMoveSpeed(0.25F * radius);
}

void Views::Place(const glm::vec3& eye, const glm::vec3& rotation)
{
	auto cameras = myCameras.Write();
	for (auto& camera : cameras.Get())
	{
		auto& desc = camera.GetDesc();
		desc.position = -eye;
		desc.cameraRotation = rotation;
		camera.UpdateAll();
	}
}

void Views::Place(size_t view, const glm::vec3& eye, const glm::vec3& rotation)
{
	auto cameras = myCameras.Write();
	if (view >= cameras.Get().size())
		return;
	auto& camera = cameras.Get()[view];
	auto& desc = camera.GetDesc();
	desc.position = -eye;
	desc.cameraRotation = rotation;
	camera.UpdateAll();
}

void Views::Turn(float yaw, float forward)
{
	auto cameras = myCameras.Write();
	for (auto& camera : cameras.Get())
	{
		const auto& view = camera.GetViewMatrix();
		glm::vec3 direction(-view[0][2], -view[1][2], -view[2][2]);
		auto& desc = camera.GetDesc();
		desc.position -= direction * forward; // the camera is at -position
		desc.cameraRotation.y += yaw;
		camera.UpdateAll();
	}
}

void Views::Orbit(float yaw, float pitch, std::optional<size_t> view)
{
	auto center = myScene.Read().Get().framed.Center();
	auto cameras = myCameras.Write();
	for (size_t cameraIt = 0; cameraIt < cameras.Get().size(); cameraIt++)
	{
		if (view && *view != cameraIt)
			continue;
		auto& camera = cameras.Get()[cameraIt];
		auto& desc = camera.GetDesc();
		glm::vec3 eye = -desc.position;
		float distance = glm::length(eye - center);
		if (distance <= 0.0F)
			continue;
		// where it looks from, as yaw (from -z towards +x) and pitch (positive looking down), turned
		glm::vec3 look = (center - eye) / distance;
		constexpr float kPitchLimit = 1.5F;
		float lookPitch = std::clamp(core::Asin(std::clamp(-look.y, -1.0F, 1.0F)) + pitch, -kPitchLimit, kPitchLimit);
		float lookYaw = core::Atan2(look.x, -look.z) + yaw;
		look = glm::vec3(core::Sin(lookYaw) * core::Cos(lookPitch), -core::Sin(lookPitch), -core::Cos(lookYaw) * core::Cos(lookPitch));
		desc.position = -(center - look * distance);
		desc.cameraRotation = glm::vec3(lookPitch, lookYaw, 0.0F);
		camera.UpdateAll();
	}
}

void Views::SetScene(
	const Bounds3f& bounds, const Bounds3f& framed, std::vector<SceneCamera> cameras, std::optional<float> framePitch, bool horizon, bool frameWhole, bool keepViews)
{
	bool hasCameras = !cameras.empty();
	bool horizonChanged = false;
	{
		auto scene = myScene.Write();
		horizonChanged = scene.Get().horizon != horizon;
		// kept, each view's that the scene still has
		auto current = scene.Get().current;
		for (auto& viewCurrent : current)
			if (!keepViews || (viewCurrent && *viewCurrent >= cameras.size()))
				viewCurrent.reset();
		scene.Get() = Scene{
			.bounds = bounds,
			.framed = framed,
			.framePitch = framePitch,
			.horizon = horizon,
			.frameWhole = frameWhole,
			.cameras = std::move(cameras),
			.current = current,
		};
	}
	if (!keepViews)
		UseSceneCamera(hasCameras ? std::optional<size_t>(0) : std::nullopt);
	// kept views, where the scene now reaches the horizon or no longer does (the ground switched, see Scene::LoadModelAgain):
	// their perspective cameras' far plane none, or as far as FrameBounds sees from where they are (the bounds' farthest
	// corner), their places kept
	else if (horizonChanged)
	{
		auto cameras = myCameras.Write();
		for (auto& camera : cameras.Get())
		{
			auto& desc = camera.GetDesc();
			if (desc.viewport.type != ViewType::Perspective)
				continue;
			glm::vec3 eye = -desc.position;
			auto farPlane = 4.0F * std::max(framed.Radius(), 1e-3F);
			for (uint32_t corner = 0; corner < 8; corner++)
			{
				glm::vec3 point(
					(corner & 1U) != 0U ? bounds.GetMax().x : bounds.GetMin().x,
					(corner & 2U) != 0U ? bounds.GetMax().y : bounds.GetMin().y,
					(corner & 4U) != 0U ? bounds.GetMax().z : bounds.GetMin().z);
				farPlane = std::max(farPlane, 1.1F * glm::distance(eye, point));
			}
			desc.farPlane = horizon ? 0.0F : farPlane;
			camera.UpdateAll();
		}
	}
}

void Views::UseSceneCamera(size_t view, std::optional<size_t> camera)
{
	InternalUseSceneCamera(view, camera);
}

void Views::UseSceneCamera(std::optional<size_t> camera)
{
	InternalUseSceneCamera(std::nullopt, camera);
}

void Views::InternalUseSceneCamera(std::optional<size_t> view, std::optional<size_t> cameraIndex)
{
	ZoneScopedN("Views::UseSceneCamera");

	Bounds3f bounds;
	Bounds3f framed;
	std::optional<float> framePitch;
	bool horizon = false;
	bool frameWhole = false;
	std::optional<SceneCamera> sceneCamera;
	{
		auto viewCount = static_cast<size_t>(GetGrid().x) * GetGrid().y;
		auto scene = myScene.Write();
		if (cameraIndex && *cameraIndex >= scene.Get().cameras.size())
			cameraIndex.reset();
		for (size_t viewIt = 0; viewIt < std::min(viewCount, scene.Get().current.size()); viewIt++)
			if (!view || *view == viewIt)
				scene.Get().current[viewIt] = cameraIndex;
		bounds = scene.Get().bounds;
		framed = scene.Get().framed;
		framePitch = scene.Get().framePitch;
		horizon = scene.Get().horizon;
		frameWhole = scene.Get().frameWhole;
		if (cameraIndex)
			sceneCamera = scene.Get().cameras[*cameraIndex];
	}

	if (!sceneCamera)
	{
		FrameBounds(framed, bounds, framePitch, horizon, frameWhole, view);
		return;
	}

	InternalApplySceneCamera(*sceneCamera, bounds, horizon, view);
	SetMoveSpeed(0.25F * std::max(framed.Radius(), 1e-3F));
}

void Views::UpdateSceneCameras(std::span<const SceneCamera> cameras)
{
	ZoneScopedN("Views::UpdateSceneCameras");

	Bounds3f bounds;
	bool horizon = false;
	std::array<std::optional<size_t>, SHADER_TYPES_SPLIT_VIEW_COUNT> current{};
	{
		auto scene = myScene.Write();
		if (scene.Get().cameras.size() != cameras.size())
			return;
		scene.Get().cameras.assign(cameras.begin(), cameras.end());
		current = scene.Get().current;
		bounds = scene.Get().bounds;
		horizon = scene.Get().horizon;
	}
	// each view that looks through an animated camera
	for (size_t viewIt = 0; viewIt < current.size(); viewIt++)
		if (current[viewIt] && cameras[*current[viewIt]].animated)
			InternalApplySceneCamera(cameras[*current[viewIt]], bounds, horizon, viewIt);
}

void Views::InternalApplySceneCamera(const SceneCamera& camera, const Bounds3f& bounds, bool horizon, std::optional<size_t> view)
{
	const auto* sceneCamera = &camera;

	// the views' cameras turn by pitch (about x) and then yaw (about y), looking down -z: forward is
	// (cos(pitch) sin(yaw), -sin(pitch), -cos(pitch) cos(yaw))
	auto eye = glm::vec3(sceneCamera->position[0], sceneCamera->position[1], sceneCamera->position[2]);
	auto forward = glm::vec3(sceneCamera->forward[0], sceneCamera->forward[1], sceneCamera->forward[2]);
	auto pitch = core::Asin(std::clamp(-forward.y, -1.0F, 1.0F));
	auto yaw = core::Atan2(forward.x, -forward.z);
	// roll (about the view's z, before pitch and yaw, see Camera::UpdateViewMatrix) turns pitch and yaw's up, up0, to
	// cos(roll) * up0 - sin(roll) * right0, which is the file's up
	auto turn = core::Rotation(yaw, glm::vec3(0, -1, 0)) * core::Rotation(pitch, glm::vec3(-1, 0, 0));
	auto up0 = glm::vec3(turn * glm::vec4(0, 1, 0, 0));
	auto right0 = glm::vec3(turn * glm::vec4(1, 0, 0, 0));
	auto up = glm::vec3(sceneCamera->up[0], sceneCamera->up[1], sceneCamera->up[2]);
	auto roll = core::Atan2(-glm::dot(up, right0), glm::dot(up, up0));

	// no far plane where the scene reaches the horizon (a perspective camera over the ground plane): the ground runs to the
	// horizon whatever the file's zfar (ThousandsOfLights' camera has one of 500 m, which cut the plane's rings 4 degrees
	// below the horizon from 32 m up, and the sky model's own sun-lit ground showed between the cut and the horizon, a gray
	// band, 2026-11-05); else the file's, or, left out (an infinite perspective), one taking in all of the bounds. the near
	// plane the file's, else a ten thousandth of the far (of the bounds' where there is none)
	auto radius = std::max(bounds.Radius(), 1e-3F);
	auto boundsFar = 2.0F * (glm::distance(eye, bounds.Center()) + radius);
	auto farPlane = horizon && !sceneCamera->orthographic ? 0.0F : sceneCamera->zfar > 0.0F ? sceneCamera->zfar : boundsFar;
	auto nearPlane = sceneCamera->znear > 0.0F ? sceneCamera->znear : (farPlane > 0.0F ? std::min(farPlane, boundsFar) : boundsFar) * 1e-4F;

	{
		auto cameras = myCameras.Write();
		for (size_t cameraIt = 0; cameraIt < cameras.Get().size(); cameraIt++)
		{
			if (view && *view != cameraIt)
				continue;
			auto& camera = cameras.Get()[cameraIt];
			auto& desc = camera.GetDesc();
			desc.position = -eye;
			desc.cameraRotation = glm::vec3(pitch, yaw, roll);
			desc.aspectRatio = sceneCamera->aspectRatio;
			desc.viewport.type = sceneCamera->orthographic ? ViewType::Orthographic : ViewType::Perspective;
			// the file's field of view, unless the view's lens pins it (see SetLens)
			desc.fovY = InternalRenderedFov(cameraIt, InternalPinnedFov(cameraIt, sceneCamera->yfov > 0.0F ? sceneCamera->yfov : CameraCreateDesc{}.fovY));
			desc.orthoHalfHeight = sceneCamera->ymag > 0.0F ? sceneCamera->ymag : 1.0F;
			desc.nearPlane = nearPlane;
			desc.farPlane = farPlane;
			camera.UpdateAll();
		}
	}

	// the viewports follow the cameras' aspect ratios
	InternalLayout();
}

std::vector<std::string> Views::GetSceneCameraNames() const
{
	auto scene = myScene.Read();
	std::vector<std::string> names;
	names.reserve(scene.Get().cameras.size());
	for (const auto& camera : scene.Get().cameras)
		names.push_back(camera.name);
	return names;
}

std::optional<size_t> Views::GetSceneCamera(size_t view) const
{
	auto scene = myScene.Read();
	return view < scene.Get().current.size() ? scene.Get().current[view] : std::nullopt;
}

void Views::SetSensorHeight(size_t view, float height)
{
	// the focal length kept: the field of view follows the sensor
	auto focalLength = GetFocalLength(view);
	InternalLens(view).sensorHeight.store(std::clamp(height, 1.0F, 100.0F), std::memory_order_relaxed);
	SetFocalLength(view, focalLength);
}

float Views::GetFieldOfView(size_t view) const
{
	auto cameras = myCameras.Read();
	return view < cameras.Get().size() ? InternalNominalFov(view, cameras.Get()[view].GetDesc().fovY) : InternalPinnedFov(view, CameraCreateDesc{}.fovY);
}

void Views::SetFieldOfView(size_t view, float fieldOfView)
{
	// the view's lens's where one pins it (see SetLens)
	auto nominal = InternalPinnedFov(view, std::clamp(fieldOfView, glm::radians(1.0F), glm::radians(170.0F)));
	auto cameras = myCameras.Write();
	if (view >= cameras.Get().size())
		return;
	auto& camera = cameras.Get()[view];
	camera.GetDesc().fovY = InternalRenderedFov(view, nominal);
	camera.UpdateProjectionMatrix();
}

float Views::InternalRenderedFov(size_t view, float nominal) const noexcept
{
	// wider by the margin, as the tangent: clamped short of the projection's limit
	auto rendered = 2.0F * core::Atan(GetLensMargin(view) * core::Tan(0.5F * nominal));
	return std::clamp(rendered, glm::radians(1.0F), glm::radians(175.0F));
}

float Views::InternalNominalFov(size_t view, float rendered) const noexcept
{
	return 2.0F * core::Atan(core::Tan(0.5F * rendered) / GetLensMargin(view));
}

float Views::InternalPinnedFov(size_t view, float fieldOfView) const noexcept
{
	auto focalLength = InternalLens(view).focalLength.load(std::memory_order_relaxed);
	return focalLength > 0.0F ? camera::FieldOfView(GetSensorHeight(view), focalLength) : fieldOfView;
}

void Views::SetLens(size_t view, std::optional<float> focalLength, float margin, float squeeze)
{
	{
		auto cameras = myCameras.Write();
		// the nominal field as it is, by the margin before
		std::optional<float> nominal;
		if (view < cameras.Get().size())
			nominal = InternalNominalFov(view, cameras.Get()[view].GetDesc().fovY);
		auto& lens = InternalLens(view);
		lens.focalLength.store(focalLength.value_or(0.0F), std::memory_order_relaxed);
		lens.margin.store(std::clamp(margin, 1.0F, 2.0F), std::memory_order_relaxed);
		lens.squeeze.store(std::clamp(squeeze, 1.0F, 4.0F), std::memory_order_relaxed);
		if (nominal)
		{
			auto& camera = cameras.Get()[view];
			camera.GetDesc().fovY = InternalRenderedFov(view, InternalPinnedFov(view, *nominal));
			camera.UpdateProjectionMatrix();
		}
	}
	// the viewports follow the squeeze (and the projections them)
	InternalLayout();
}

float Views::GetFocalLength(size_t view) const
{
	return camera::FocalLength(GetSensorHeight(view), GetFieldOfView(view));
}

void Views::SetFocalLength(size_t view, float focalLength)
{
	SetFieldOfView(view, camera::FieldOfView(GetSensorHeight(view), focalLength));
}

void Views::SetMoveSpeed(float speed) noexcept
{
	// within reach of any scale, and never zero or negative (which the scroll wheel couldn't get out of)
	constexpr float kMinSpeed = 1e-6F;
	constexpr float kMaxSpeed = 1e9F;
	myMoveSpeed.store(std::clamp(speed, kMinSpeed, kMaxSpeed), std::memory_order_relaxed);
}

std::optional<Camera> Views::GetCamera(size_t view) const
{
	auto cameras = myCameras.Read();
	if (view >= cameras.Get().size())
		return std::nullopt;
	return cameras.Get()[view];
}

void Views::FollowPath(std::vector<std::pair<glm::vec3, glm::vec3>> poses)
{
	myPath.Write().Get() = Path{.poses = std::move(poses)};
}

std::optional<size_t> Views::GetPlacedPose() const
{
	return myPath.Read().Get().placed;
}

void Views::RecordPath(std::filesystem::path file)
{
	myRecording.Write().Get() = Recording{.file = std::move(file)};
}

bool Views::OnPath() const
{
	auto path = myPath.Read();
	return path.Get().next < path.Get().poses.size();
}

void Views::RestartPath()
{
	myPath.Write().Get().next = 0;
}

std::vector<Camera> Views::Upload(
	uint32_t frameIndex, glm::vec2 viewportScale, bool jitter, std::span<const float> exposures, std::span<const float> scotopics, std::optional<Solo> solo)
{
	ZoneScopedN("Views::Upload");

	// the path's next pose, or its last kept (see FollowPath)
	{
		auto path = myPath.Write();
		auto& [poses, next, placed] = path.Get();
		placed.reset();
		if (!poses.empty())
		{
			const auto& [eye, rotation] = poses[std::min(next, poses.size() - 1)];
			Place(eye, rotation);
			if (next < poses.size())
				placed = next;
			next = std::min(next + 1, poses.size());
		}
	}

	auto cameras = myCameras.Read().Get();
	ENSUREF(cameras.size() <= SHADER_TYPES_VIEW_COUNT, "{} views, more than SHADER_TYPES_VIEW_COUNT ({})", cameras.size(), SHADER_TYPES_VIEW_COUNT);
	// the first view's pose, recorded (see RecordPath): as Copy Scene writes it, the eye, and pitch and yaw in degrees
	if (auto recording = myRecording.Write(); !recording.Get().file.empty() && !cameras.empty())
	{
		auto& state = recording.Get();
		const auto& desc = cameras.front().GetDesc();
		glm::vec3 eye = -desc.position;
		state.poses += std::format(
			"{:.4f},{:.4f},{:.4f},{:.3f},{:.3f}\n",
			static_cast<double>(eye.x),
			static_cast<double>(eye.y),
			static_cast<double>(eye.z),
			static_cast<double>(glm::degrees(desc.cameraRotation.x)),
			static_cast<double>(glm::degrees(desc.cameraRotation.y)));
		auto now = std::chrono::steady_clock::now();
		if (state.poseCount++ == 0)
			state.first = now;
		state.last = now;
		if (state.poseCount % views::kRecordWriteFrameCount == 0)
			InternalWriteRecording(state);
	}
	// a view alone (see Solo): its camera over the extent, the frame's view 0
	if (solo)
	{
		ENSUREF(solo->view < cameras.size(), "view {} drawn alone, of {} views", solo->view, cameras.size());
		ENSUREF(
			solo->extent.x > 0 && solo->extent.y > 0 && solo->extent.x <= UINT16_MAX && solo->extent.y <= UINT16_MAX,
			"a view drawn alone at {}x{}, past a viewport's {} each way",
			solo->extent.x,
			solo->extent.y,
			UINT16_MAX);
		auto camera = cameras[solo->view];
		camera.GetDesc().viewport.x = 0;
		camera.GetDesc().viewport.y = 0;
		camera.GetDesc().viewport.width = static_cast<uint16_t>(solo->extent.x);
		camera.GetDesc().viewport.height = static_cast<uint16_t>(solo->extent.y);
		camera.UpdateAll();
		cameras.assign(1, camera);
	}
	auto viewCount = cameras.size();
	// a view shows a mirrored image while the scene's camera it looks through is a reflection (SceneCamera::mirrored)
	std::array<bool, SHADER_TYPES_SPLIT_VIEW_COUNT> mirrored{};
	{
		auto scene = myScene.Read();
		const auto& state = scene.Get();
		for (size_t viewIt = 0; viewIt < mirrored.size(); viewIt++)
		{
			const auto& current = state.current[viewIt];
			mirrored[viewIt] = current && *current < state.cameras.size() && state.cameras[*current].mirrored;
		}
		if (solo)
			mirrored[0] = mirrored[solo->view];
	}

	// the jitter's point this frame: Halton's in bases 2 and 3 (from its second point: the first, 0, is a corner of the pixel), over
	// more points the fewer pixels a frame renders (8 at the output's size, 72 at a third of it each way, the least), so that each output pixel's samples cover it
	glm::vec2 offset{0.0F};
	if (jitter)
	{
		auto pointCount = std::clamp(static_cast<uint32_t>(std::lround(8.0F / (viewportScale.x * viewportScale.y))), 8U, 72U);
		auto index = (myJitterFrame++ % pointCount) + 1;
		offset = glm::vec2(views::Halton(index, 2) - 0.5F, views::Halton(index, 3) - 0.5F);
	}

	auto& buffer = myBuffers[frameIndex];
	auto memory = buffer.Map();
	auto* views = reinterpret_cast<ViewData*>(memory.data());
	for (size_t viewIt = 0; viewIt < viewCount; viewIt++)
	{
		const auto& camera = cameras[viewIt];
		auto viewport = ScaleViewport(camera.GetDesc().viewport, viewportScale);
		// the offset in normalized device coordinates, a translation of clip space by w (so as well for orthographic views)
		glm::vec2 ndcJitter = offset * 2.0F / glm::vec2(static_cast<float>(viewport.width), static_cast<float>(viewport.height));
		auto unjittered = camera.GetProjectionMatrix() * camera.GetViewMatrix();
		auto viewProjection = glm::translate(glm::mat4(1.0F), glm::vec3(ndcJitter, 0.0F)) * unjittered;
		std::copy_n(&viewProjection[0][0], 16, &views[viewIt].viewProjection[0][0]); //NOLINT(readability-magic-numbers)
		auto eye = glm::inverse(camera.GetViewMatrix())[3];
		std::copy_n(&eye[0], 4, views[viewIt].eyePosition);
		auto inverseViewProjection = glm::inverse(viewProjection);
		std::copy_n(&inverseViewProjection[0][0], 16, &views[viewIt].inverseViewProjection[0][0]); //NOLINT(readability-magic-numbers)
		views[viewIt].viewport[0] = viewport.x;
		views[viewIt].viewport[1] = viewport.y;
		views[viewIt].viewport[2] = viewport.width;
		views[viewIt].viewport[3] = viewport.height;
		// the last frame's, where it had this view at the same place in the target (else this frame's, w 0: none)
		glm::vec4 place(viewport.x, viewport.y, viewport.width, viewport.height);
		bool previous = viewIt < myUploaded.size() && myUploaded[viewIt].viewport == place;
		Uploaded uploaded{.viewProjection = viewProjection, .unjittered = unjittered, .eye = eye, .viewport = place, .jitter = ndcJitter};
		const auto& last = previous ? myUploaded[viewIt] : uploaded;
		std::copy_n(&last.viewProjection[0][0], 16, &views[viewIt].previousViewProjection[0][0]); //NOLINT(readability-magic-numbers)
		std::copy_n(&last.eye[0], 3, views[viewIt].previousEyePosition);
		// 2 where the view hasn't moved since (the jittered view projections differ every frame while it is still), and
		// for how many frames
		bool still = previous && last.unjittered == unjittered;
		views[viewIt].previousEyePosition[3] = previous ? (still ? 2.0F : 1.0F) : 0.0F;
		uploaded.stillFrameCount = still ? std::min(last.stillFrameCount + 1, views::kStillFrameCount) : 0;
		views[viewIt].stillFrameCount = uploaded.stillFrameCount;
		views[viewIt].jitter[0] = ndcJitter.x;
		views[viewIt].jitter[1] = ndcJitter.y;
		views[viewIt].jitter[2] = last.jitter.x;
		views[viewIt].jitter[3] = last.jitter.y;
		views[viewIt].textureLodBias = jitter ? core::Log2(std::min(viewportScale.x, viewportScale.y)) + views::kJitterTextureLodBias : 0.0F;
		views[viewIt].exposure = viewIt < exposures.size() ? exposures[viewIt] : (exposures.empty() ? 1.0F : exposures.front());
		views[viewIt].scotopic = viewIt < scotopics.size() ? scotopics[viewIt] : 0.0F;
		views[viewIt].flags = viewIt < mirrored.size() && mirrored[viewIt] ? SHADER_TYPES_VIEW_FLAG_MIRRORED : 0U;
		if (myUploaded.size() <= viewIt)
			myUploaded.resize(viewIt + 1);
		myUploaded[viewIt] = uploaded;
	}
	myUploaded.resize(viewCount);
	buffer.Flush(0, viewCount * sizeof(ViewData));
	buffer.Unmap();

	cameras.resize(viewCount);
	return cameras;
}

void Views::OnInputStateChanged(const core::InputState& input)
{
	ZoneScopedN("Views::OnInputStateChanged");

	// each notch of the wheel up makes the cameras 20% faster, down slower. trackpads scroll in fractions of notches.
	if (input.mouse.insideWindow && input.mouse.scroll[1] != 0.0F)
	{
		constexpr float kSpeedStep = 1.2F;
		SetMoveSpeed(GetMoveSpeed() * core::Pow(kSpeedStep, input.mouse.scroll[1]));
	}

	auto cameras = myCameras.Write();

	// mouse positions are in framebuffer pixels (converted by the client), like the framebuffer extent and viewports
	if (input.mouse.insideWindow && !input.mouse.leftDown && myFramebufferExtent.x > 0 && myFramebufferExtent.y > 0)
	{
		auto viewX = static_cast<size_t>(static_cast<float>(myGrid.x) * input.mouse.position[0] / static_cast<float>(myFramebufferExtent.x));
		auto viewY = static_cast<size_t>(static_cast<float>(myGrid.y) * input.mouse.position[1] / static_cast<float>(myFramebufferExtent.y));
		myActiveCamera = std::min((viewY * myGrid.x) + viewX, cameras.Get().size() - 1);
	}
	else if (!input.mouse.leftDown)
	{
		myActiveCamera.reset();
	}

	if (!myActiveCamera)
		return;

	// look up the movement keys directly, rather than scanning every key; opposite keys cancel out
	const auto& keysDown = input.keyboard.keysDown;
	auto axis = [&keysDown](int negativeKey, int positiveKey)
	{
		return static_cast<float>(keysDown[positiveKey]) - static_cast<float>(keysDown[negativeKey]);
	};
	const float deltaX = axis(KEY_A, KEY_D);
	const float deltaZ = axis(KEY_W, KEY_S);

	auto& view = cameras.Get()[*myActiveCamera];

	bool doUpdateViewMatrix = false;

	if (deltaX != 0 || deltaZ != 0)
	{
		const auto& viewMatrix = view.GetViewMatrix();
		auto forward = glm::vec3(viewMatrix[0][2], viewMatrix[1][2], viewMatrix[2][2]);
		auto strafe = glm::vec3(viewMatrix[0][0], viewMatrix[1][0], viewMatrix[2][0]);

		constexpr auto kSecondsPerTick = 1e-9F; // input.dt is in nanoseconds

		view.GetDesc().position += input.dt * kSecondsPerTick * (deltaZ * forward + deltaX * strafe) * GetMoveSpeed();

		doUpdateViewMatrix = true;
	}

	if (input.mouse.leftDown && input.mouse.position != input.mouse.lastPosition)
	{
		constexpr auto kRotSpeed = 5.0F;

		const auto windowWidth = static_cast<float>(view.GetDesc().viewport.width);
		const auto windowHeight = static_cast<float>(view.GetDesc().viewport.height);
		// the raw cursor movement: wrapping the positions into the view (fmod) made the delta jump by a whole view
		// size whenever the cursor crossed the window edge (or a split screen view boundary) while dragging
		const std::array deltaMouse{
			input.mouse.lastPosition[0] - input.mouse.position[0],
			input.mouse.lastPosition[1] - input.mouse.position[1],
		};

		view.GetDesc().cameraRotation -= glm::vec3(deltaMouse[1] / windowHeight, deltaMouse[0] / windowWidth, 0.0F) * kRotSpeed;

		doUpdateViewMatrix = true;
	}

	if (doUpdateViewMatrix)
		view.UpdateViewMatrix();
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
