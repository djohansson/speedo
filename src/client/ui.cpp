#include "testassets.h"
#include "windowedapplicationdetail.h"

#include <core/file.h>
#include <core/math.h>
#include <core/runtimings.h>
#include <core/std_extra.h>
#include <core/utils.h>
#include <gfx/graphicsapi.h>
#include <gfx/lens.h>
#include <gfx/lightgizmos.h>
#include <gfx/quality.h>
#include <gfx/units.h>

#include <version.h>

#include <imgui.h>

#include <glm/gtc/constants.hpp>
#include <glm/mat4x4.hpp>

#include <algorithm>
#include <array>
#include <cctype>
#include <charconv>
#include <chrono>
#include <cmath>
#include <ctime>
#include <cstdio>
#include <cstdlib>
#include <format>
#include <limits>
#include <mutex>
#include <optional>
#include <print>
#include <ranges>
#include <span>
#include <string>
#include <thread>
#include <tuple>
#include <vector>
#include <numbers>

// a menu item's shortcut label, by the platform's name for ImGuiMod_Ctrl (cmd on macOS, see PrepareDraw)
#if defined(__APPLE__)
#	define SHORTCUT_LABEL(key) "Cmd+" key
#else
#	define SHORTCUT_LABEL(key) "Ctrl+" key
#endif

namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

namespace ui
{

// SPEEDO_OPEN_MENUS=<label>[/<label>...]: the menus of these labels are held open (each where its parent menu is), to
// show them in screenshots without clicking (which would bring the window to the front)
[[nodiscard]] bool BeginMenu(const char* label, bool enabled = true)
{
	static const std::string kOpenMenus = []
	{
		const char* menus = std::getenv("SPEEDO_OPEN_MENUS");
		return menus != nullptr ? std::format("/{}/", menus) : std::string();
	}();
	if (!kOpenMenus.empty() && kOpenMenus.find(std::format("/{}/", label)) != std::string::npos)
		ImGui::OpenPopup(ImGui::GetID(label));
	return ImGui::BeginMenu(label, enabled);
}

// View > Debug View's views (SHADER_TYPES_DEBUG_VIEW_*), by group: SPEEDO_DEBUG_VIEW takes their keys (or numbers)
struct DebugView
{
	const char* key;
	const char* name;
	uint32_t view;
	const char* description; // the tooltip, and the overlay's legend
};
enum class DebugViewGroup : uint8_t
{
	kSurface,
	kLighting,
	kIndirectLighting,
};
struct DebugViewEntry
{
	DebugViewGroup group;
	DebugView view;
};
constexpr std::array kDebugViews{
	DebugViewEntry{DebugViewGroup::kSurface, {"base-color", "Base Color", SHADER_TYPES_DEBUG_VIEW_BASE_COLOR, "The base color, textures and vertex colors applied."}},
	DebugViewEntry{DebugViewGroup::kSurface, {"normal", "Normal", SHADER_TYPES_DEBUG_VIEW_NORMAL, "The shading normal, normal mapped, in world space (x red, y green, z blue)."}},
	DebugViewEntry{DebugViewGroup::kSurface, {"geometry-normal", "Geometry Normal", SHADER_TYPES_DEBUG_VIEW_GEOMETRY_NORMAL, "The interpolated vertex normal, facing the viewer, in world space."}},
	DebugViewEntry{DebugViewGroup::kSurface, {"roughness", "Roughness", SHADER_TYPES_DEBUG_VIEW_ROUGHNESS, "Perceptual roughness: black is a mirror, white fully rough."}},
	DebugViewEntry{DebugViewGroup::kSurface, {"metallic", "Metallic", SHADER_TYPES_DEBUG_VIEW_METALLIC, "Metallic: white is metal."}},
	DebugViewEntry{DebugViewGroup::kSurface, {"occlusion", "Occlusion", SHADER_TYPES_DEBUG_VIEW_OCCLUSION, "The material's ambient occlusion (its texture, by its strength)."}},
	DebugViewEntry{DebugViewGroup::kSurface, {"material", "Material", SHADER_TYPES_DEBUG_VIEW_MATERIAL, "A color per material."}},
	DebugViewEntry{DebugViewGroup::kSurface, {"texcoord", "Texcoord", SHADER_TYPES_DEBUG_VIEW_TEXCOORD, "Texcoord set 0 (u red, v green), repeated."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"emissive", "Emissive", SHADER_TYPES_DEBUG_VIEW_EMISSIVE, "The light the surfaces give off."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"direct", "Direct Light", SHADER_TYPES_DEBUG_VIEW_DIRECT, "The direct light alone: the lights' (with their shadows) and the emissive surfaces'."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"indirect", "Ambient Light", SHADER_TYPES_DEBUG_VIEW_INDIRECT, "The ambient light alone, diffuse and specular: the indirect lighting's where it covers a point, else the environment's."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"indirect-diffuse", "Ambient Diffuse (white)", SHADER_TYPES_DEBUG_VIEW_INDIRECT_DIFFUSE, "The ambient light a white surface would reflect."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"indirect-specular", "Ambient Specular", SHADER_TYPES_DEBUG_VIEW_INDIRECT_SPECULAR, "The ambient light's specular reflection alone."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"traced-reflections", "Traced Reflections", SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS, "What the ray traced reflections see. Magenta where none is traced (too rough)."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"shadows", "Shadows", SHADER_TYPES_DEBUG_VIEW_SHADOWS, "The share of the direct light that reaches a point unshadowed: white lit, black shadowed, dark blue where no light faces it."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"traced-shadow", "Traced Shadow", SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW, "The first ray traced light's shadow, filtered. Magenta where none is traced."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"traced-shadow-raw", "Traced Shadow (rays)", SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_RAW, "The first ray traced light's shadow before it is filtered: noisy."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"traced-shadow-reference", "Traced Shadow (reference)", SHADER_TYPES_DEBUG_VIEW_TRACED_SHADOW_REFERENCE, "The first ray traced light's shadow with many rays a pixel: what the filtered shadow should look like. Slow."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"emitters", "Emissive Light (white)", SHADER_TYPES_DEBUG_VIEW_EMITTERS, "The emissive surfaces' light a white surface would reflect. Magenta where it isn't gathered."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"emitters-raw", "Emissive Light (rays)", SHADER_TYPES_DEBUG_VIEW_EMITTERS_RAW, "The emissive surfaces' light as gathered this frame, before it is filtered: noisy."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"emitters-reference", "Emissive Light (reference)", SHADER_TYPES_DEBUG_VIEW_EMITTERS_REFERENCE, "The emissive surfaces' light with many rays a pixel, refined while the camera is still: what the filtered light should look like. Slow."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"cloud-reference", "Clouds (reference)", SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE, "The clouds path traced through their density, refined while the camera is still: what their lighting should look like. Magenta where a path ran out of steps. Slow."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"ocean-reference", "Ocean (reference)", SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE, "The sea path traced off its surface and through its waves and the water under them, refined while the camera and the sea's time are still: what its light should look like. Without the model's shadows. Magenta where a ray ran out of steps. Slow."}},
	DebugViewEntry{DebugViewGroup::kLighting, {"light-count", "Light Count", SHADER_TYPES_DEBUG_VIEW_LIGHT_COUNT, "The lights each pixel loops over (its cluster's): blue 1, cyan to green about 15, red 255 or more."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-irradiance", "Irradiance", SHADER_TYPES_DEBUG_VIEW_GI_IRRADIANCE, "The indirect lighting's diffuse alone, a white surface's. Magenta where no clip covers a point."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-visibility", "Probe Visibility", SHADER_TYPES_DEBUG_VIEW_GI_VISIBILITY, "The weight of the probes around a point: how much of them it sees (by their depth maps). Dark where it sees little (inside walls, in corners)."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-voxel-behind", "Voxel Radiance (behind)", SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_BEHIND, "The radiance of the voxel behind a point: its back face's, lit from behind the surface. Magenta where there is none, cyan outside the clip."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-voxel-front", "Voxel Radiance (in front)", SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_FRONT, "The radiance of the voxel in front of a point: what a ray toward the surface meets first. Magenta where there is none, cyan outside the clip."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-voxel-albedo", "Voxel Albedo", SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_ALBEDO, "The albedo voxelized behind a point. Magenta where there is none, cyan outside the clip."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-clip", "Clips", SHADER_TYPES_DEBUG_VIEW_GI_CLIP, "Which clip lights a point, finest first: red, green, blue, yellow (blended where they meet). Dark outside them all."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-grid", "Voxel and Probe Grid", SHADER_TYPES_DEBUG_VIEW_GI_GRID, "The irradiance with the finest clip's voxels (thin lines, in its color) and probe cells (white) drawn over it."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-voxel-world", "Voxel World", SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD, "The voxels themselves, lit, as the indirect lighting's rays see them."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-voxel-world-albedo", "Voxel World Albedo", SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD_ALBEDO, "The albedo of the first voxel each pixel's ray meets (dark blue where it meets none)."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-voxel-world-normal", "Voxel World Normal", SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD_NORMAL, "The normal of the first voxel each pixel's ray meets, dimmed where it faces away from the eye (lit from behind what is seen)."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-surface-reference", "Surface Reference (slow)", SHADER_TYPES_DEBUG_VIEW_GI_SURFACE_REFERENCE, "The indirect light at each point with many rays a pixel: what the probes should give there. Seconds a frame."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-path-reference", "Path Traced Reference (slow)", SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE, "The indirect light a white surface would reflect, path traced from each pixel's own surface and refined while the camera is still: what Ambient Diffuse (white) should show. Slow."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-probe-state", "Probe State", SHADER_TYPES_DEBUG_VIEW_GI_PROBE_STATE, "Why the probes around a point don't light it: red inside something, green behind a surface, blue hidden by one. Black where every probe sees the point."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-world", "World Cache", SHADER_TYPES_DEBUG_VIEW_GI_WORLD, "The world grid's light a white surface would reflect (Light Store: World Grid). Magenta where it has none yet."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-probes", "Probes (unmasked)", SHADER_TYPES_DEBUG_VIEW_GI_PROBES, "The light of the probes around a point, blended without regard to what they can see of it."}},
	DebugViewEntry{DebugViewGroup::kIndirectLighting, {"gi-reference", "Reference (slow)", SHADER_TYPES_DEBUG_VIEW_GI_REFERENCE, "Each probe's light with many rays: what the probes should settle to. Seconds a frame."}},
};

[[nodiscard]] const DebugView* FindDebugView(uint32_t view)
{
	for (const auto& entry : kDebugViews)
		if (entry.view.view == view)
			return &entry.view;
	return nullptr;
}

// the tonemappers by the names SPEEDO_TONEMAPPER takes
constexpr std::array<std::pair<std::string_view, uint32_t>, 5> kTonemappers{{
	{"pbr-neutral", SHADER_TYPES_TONEMAPPER_PBR_NEUTRAL},
	{"aces", SHADER_TYPES_TONEMAPPER_ACES},
	{"agx", SHADER_TYPES_TONEMAPPER_AGX},
	{"reinhard", SHADER_TYPES_TONEMAPPER_REINHARD},
	{"linear", SHADER_TYPES_TONEMAPPER_LINEAR},
}};

// a pose as Copy Scene writes it (NAME=value ..., a value in quotes where it has spaces, then "# window <width>x<height>",
// the window's framebuffer), or as a shell takes it (with export or env, or the client's path, among the variables)
struct Pose
{
	core::UnorderedMap<std::string, std::string> variables;
	std::optional<std::array<uint32_t, 2>> windowSize;

	// a variable's value, or null where it isn't set
	[[nodiscard]] const char* Get(const char* name) const
	{
		auto it = variables.find(std::string(name));
		return it != variables.end() ? it->second.c_str() : nullptr;
	}
};

// none where the text has no SPEEDO_CAMERA: it isn't a pose
[[nodiscard]] std::optional<Pose> ParsePose(std::string_view text)
{
	Pose pose;
	size_t at = 0;
	auto space = [&text](size_t it) { return std::isspace(static_cast<unsigned char>(text[it])) != 0; };
	auto skipSpace = [&] { while (at < text.size() && space(at)) at++; };
	for (skipSpace(); at < text.size(); skipSpace())
	{
		if (text[at] == '#')
		{
			unsigned width = 0;
			unsigned height = 0;
			auto end = text.find('\n', at);
			std::string comment(text.substr(at + 1, end == std::string_view::npos ? std::string_view::npos : end - at - 1));
			if (std::sscanf(comment.c_str(), " window %ux%u", &width, &height) == 2 && width > 0 && height > 0)
				pose.windowSize = std::array<uint32_t, 2>{width, height};
			at = end == std::string_view::npos ? text.size() : end;
			continue;
		}
		size_t start = at;
		while (at < text.size() && text[at] != '=' && !space(at))
			at++;
		std::string name(text.substr(start, at - start));
		if (at == text.size() || text[at] != '=')
			continue; // a word that names no variable
		at++;
		std::string value;
		if (at < text.size() && (text[at] == '\'' || text[at] == '"'))
		{
			char quote = text[at++];
			auto end = text.find(quote, at);
			value = text.substr(at, end == std::string_view::npos ? std::string_view::npos : end - at);
			at = end == std::string_view::npos ? text.size() : end + 1;
		}
		else
		{
			start = at;
			while (at < text.size() && !space(at))
				at++;
			value = text.substr(start, at - start);
		}
		pose.variables[std::move(name)] = std::move(value);
	}
	if (!pose.variables.contains("SPEEDO_CAMERA"))
		return std::nullopt;
	return pose;
}

// the least visibility through the sky's air View > Environment... offers (km: mist, see environment::SkyAerosols)
constexpr float kMinVisibility = 1.0F;
// the years the moon's ephemeris is offered for (see environment::MoonAt)
constexpr int kMinYear = 1900;
constexpr int kMaxYear = 2200;
// the fog near the ground's (see Scene::Settings::fog): its visibility, from thick fog (km) to as good as none, and its
// scale height (m)
constexpr float kMinFogVisibility = 0.05F;
constexpr float kMaxFogVisibility = 1000.0F;
constexpr float kMinFogHeight = 1.0F;
constexpr float kMaxFogHeight = 5000.0F;
// and its banks' (see Scene::Settings::fogBanks): their visibility within a bank (km, down to a few metres) and their size
// across (m)
constexpr float kMinFogBankVisibility = 0.01F;
constexpr float kMinFogBankSize = 1.0F;
constexpr float kMaxFogBankSize = 5000.0F;
// the wind's (see Scene::Settings::windSpeed: m/s 10 m up, Beaufort 12, a hurricane's, from 32.7)
constexpr float kMaxWind = 40.0F;
// the clouds' (see Scene::Settings::clouds): their base's altitude and thickness (km) and their visibility within a cloud (m)
constexpr float kMinCloudBase = 0.1F;
constexpr float kMaxCloudBase = 12.0F;
constexpr float kMinCloudThickness = 0.1F;
constexpr float kMaxCloudThickness = 10.0F;
constexpr float kMinCloudVisibility = 5.0F;
constexpr float kMaxCloudVisibility = 5000.0F;
// and their shape's (see gfx::environment::kCloudDefaultFormation): the heaps' size and height, and the billows' size (km)
constexpr float kMinCloudHeapSize = 0.3F;
constexpr float kMaxCloudHeapSize = 10.0F;
constexpr float kMinCloudHeapHeight = 0.2F;
constexpr float kMaxCloudHeapHeight = 10.0F;
constexpr float kMinCloudBillowSize = 0.3F;
constexpr float kMaxCloudBillowSize = 6.0F;
// the ocean's waves' (see gfx::ocean::Waves): the fetch (km: the widest oceans'), the depth (m), the swell's height (m) and
// period (s), and the choppiness (the chop's range is world::ocean::kMostChop's)
constexpr float kMinOceanFetch = 1.0F;
constexpr float kMaxOceanFetch = 3000.0F;
constexpr float kMaxOceanDepth = 1000.0F;
constexpr float kMaxOceanSwellHeight = 15.0F;
constexpr float kMinOceanSwellPeriod = 4.0F;
constexpr float kMaxOceanSwellPeriod = 25.0F;
constexpr float kMaxOceanChoppiness = 1.5F;
constexpr float kMaxOceanFoam = 10.0F;
constexpr float kMinCloudSoftness = 0.01F;
constexpr float kMaxCloudSoftness = 0.5F;
// what lights the scene where the physical sky is switched off and it replaced nothing this session (see the Environment
// window's Physical Sky): a uniform gray, as gfx::environment::ParseUniform reads it
constexpr std::string_view kEnvironmentWithoutSky = "uniform:0.3,0.3,0.3";

// what a model's conditions set of the settings (see windowedapplication::ModelConditions), kept so that opening another
// model puts it back (see windowedapplication::UndoModelConditions): per setting the conditions name and the lookup
// took from them (the same value: a pose Copy Scene wrote of the model names its conditions' values too), a call that
// stores what the setting held before, or its default (toDefaults: at startup and for a pasted pose, where what was
// before is no scene's), where it still holds what the conditions set (not where the user has changed it since)
struct ConditionsRecord
{
	const windowedapplication::ModelConditions* conditions = nullptr;
	bool toDefaults = false;
	std::vector<core::std_extra::move_only_function<void()>> restores;
};

// a camera variable's for one split screen view (SPEEDO_LENS: SPEEDO_VIEW<view>_LENS), the views after the first (1 to
// SHADER_TYPES_SPLIT_VIEW_COUNT - 1, as SPEEDO_CAMERA_VIEWS numbers them): the camera variables set every view, then
// these each one's own (see ApplyPoseSettings, ApplyCameraVariables, and Copy Scene's, which writes them where a view's
// differs from the first's)
[[nodiscard]] std::string ViewVariable(std::string_view name, size_t view)
{
	constexpr std::string_view kPrefix = "SPEEDO_";
	return std::format("SPEEDO_VIEW{}_{}", view, name.starts_with(kPrefix) ? name.substr(kPrefix.size()) : name);
}

// the settings a pose names (see InternalCopyScene), as View sets them, from the variables that reproduce them, at startup
// from the environment and from a pose pasted (Paste Scene): lookup(name) is a variable's value, or null where it isn't
// set, which leaves its setting as it is, or where resetMissing (a pose names only what isn't the default) sets the default.
// record: what a model's conditions set, kept to put back (see ConditionsRecord)
template <typename Lookup>
void ApplyPoseSettings(gfx::Scene::Settings& settings, Lookup&& lookup, bool resetMissing, ConditionsRecord* record = nullptr)
{
	static const gfx::Scene::Settings kDefaults;
	// a variable's value parsed once and stored to each of targets, pairs of a setting and its fallback (the default, or
	// the setting itself where it is kept), stored where the variable is missing and reset
	auto applyEach = [&lookup, record](const auto& targets, const char* name, auto parse, bool reset)
	{
		if (const char* value = lookup(name); value != nullptr && *value != '\0')
		{
			if (auto parsed = parse(value))
			{
				const char* conditioned = record != nullptr && record->conditions != nullptr ? record->conditions->Get(name) : nullptr;
				for (auto [setting, fallback] : targets)
				{
					if (conditioned != nullptr && std::string_view(conditioned) == value)
					{
						using Value = decltype(setting->load());
						Value before = record->toDefaults ? fallback->load(std::memory_order_relaxed) : setting->load(std::memory_order_relaxed);
						auto set = static_cast<Value>(*parsed);
						record->restores.emplace_back(
							[setting, before, set]
							{
								if (setting->load(std::memory_order_relaxed) == set)
									setting->store(before, std::memory_order_relaxed);
							});
					}
					setting->store(*parsed, std::memory_order_relaxed);
				}
			}
			else
				std::println(stderr, "{}={}: not understood", name, value);
		}
		else if (reset)
			for (auto [setting, fallback] : targets)
				setting->store(fallback->load(std::memory_order_relaxed), std::memory_order_relaxed);
	};
	auto apply = [&applyEach, resetMissing](auto& setting, const auto& fallback, const char* name, auto parse)
	{ applyEach(std::array{std::pair{&setting, &fallback}}, name, parse, resetMissing); };
	// a camera setting (a ViewCamera member), every view's (keep: the setting itself is its fallback), then the views'
	// after the first each its own where SPEEDO_VIEW<n>_<NAME> names it (see ViewVariable; missing, what the plain variable
	// set stays)
	auto applyCameras = [&applyEach, &settings, resetMissing](auto member, const char* name, auto parse, bool keep = false)
	{
		using Setting = std::remove_reference_t<decltype(settings.cameras[0].*member)>;
		std::array<std::pair<Setting*, const Setting*>, SHADER_TYPES_SPLIT_VIEW_COUNT> targets{};
		for (size_t viewIt = 0; viewIt < targets.size(); viewIt++)
			targets[viewIt] = {&(settings.cameras[viewIt].*member), keep ? &(settings.cameras[viewIt].*member) : &(kDefaults.cameras[viewIt].*member)};
		applyEach(targets, name, parse, resetMissing);
		for (size_t viewIt = 1; viewIt < targets.size(); viewIt++)
			applyEach(std::array{targets[viewIt]}, ViewVariable(name, viewIt).c_str(), parse, false);
	};
	auto unless = [](std::string_view off) { return [off](const char* value) { return std::optional<bool>(std::string_view(value) != off); }; };
	auto number = [](float low, float high)
	{ return [low, high](const char* value) { return std::optional<float>(std::clamp(std::strtof(value, nullptr), low, high)); }; };
	constexpr float kAny = std::numeric_limits<float>::max();
	// the tonemapper (SPEEDO_TONEMAPPER: pbr-neutral, aces, agx, reinhard or linear)
	apply(
		settings.tonemapper,
		kDefaults.tonemapper,
		"SPEEDO_TONEMAPPER",
		[](const char* value) -> std::optional<uint32_t>
		{
			for (auto [name, tonemapper] : kTonemappers)
				if (name == value)
					return tonemapper;
			return std::nullopt;
		});
	// auto exposure (on by default: SPEEDO_AUTO_EXPOSURE=0 without), and SPEEDO_EXPOSURE=<stops>: the exposure (View >
	// Exposure), e.g. to capture a dark interior as it is, comparably (with SPEEDO_AUTO_EXPOSURE=0: else it is added to
	// what auto exposure picks)
	// the camera's exposure mode (SPEEDO_EXPOSURE_MODE=program|aperture|shutter|manual; SPEEDO_AUTO_EXPOSURE=0 is manual,
	// as before the camera), what it exposes with (SPEEDO_APERTURE=<f-number>, SPEEDO_SHUTTER=<seconds, or 1/<n>>,
	// SPEEDO_ISO) and the compensation on top (SPEEDO_EXPOSURE=<stops>)
	applyCameras(
		&gfx::ViewCamera::exposureMode,
		"SPEEDO_AUTO_EXPOSURE",
		[](const char* value) -> std::optional<uint8_t>
		{ return static_cast<uint8_t>(std::string_view(value) == "0" ? gfx::camera::ExposureMode::kManual : gfx::camera::ExposureMode::kProgram); });
	applyCameras(
		&gfx::ViewCamera::exposureMode,
		"SPEEDO_EXPOSURE_MODE",
		[](const char* value) -> std::optional<uint8_t>
		{
			auto mode = gfx::camera::ParseExposureMode(value);
			return mode ? std::optional(static_cast<uint8_t>(*mode)) : std::nullopt;
		},
		true);
	applyCameras(&gfx::ViewCamera::aperture, "SPEEDO_APERTURE", number(gfx::camera::ExposureLimits{}.widestAperture, gfx::camera::ExposureLimits{}.narrowestAperture));
	applyCameras(
		&gfx::ViewCamera::shutter,
		"SPEEDO_SHUTTER",
		[](const char* value) -> std::optional<float>
		{
			std::string_view text(value);
			float seconds = text.starts_with("1/") ? 1.0F / std::max(std::strtof(value + 2, nullptr), 1e-3F) : std::strtof(value, nullptr);
			return std::clamp(seconds, gfx::camera::ExposureLimits{}.fastestShutter, gfx::camera::ExposureLimits{}.slowestShutter);
		});
	applyCameras(&gfx::ViewCamera::iso, "SPEEDO_ISO", number(gfx::camera::ExposureLimits{}.lowestIso, gfx::camera::ExposureLimits{}.highestIso));
	applyCameras(&gfx::ViewCamera::exposureStops, "SPEEDO_EXPOSURE", number(-kAny, kAny));
	// the camera's lens (SPEEDO_LENS=<key>, one of lens::Lenses()' keys; lens::kDefaultLens without, SPEEDO_LENS=pinhole
	// shows the frame as it is: a prime pins the focal length and draws its vignetting, aberration and distortion)
	applyCameras(
		&gfx::ViewCamera::lens,
		"SPEEDO_LENS",
		[](const char* value) -> std::optional<uint32_t>
		{
			if (auto index = gfx::lens::LensOf(value))
				return static_cast<uint32_t>(*index);
			std::string keys;
			for (const auto& lens : gfx::lens::Lenses())
				keys += (keys.empty() ? "" : ", ") + lens.key;
			std::println(stderr, "SPEEDO_LENS={}: not a lens ({})", value, keys);
			return std::nullopt;
		});
	// and whether its glare is drawn (SPEEDO_LENS_GLARE=0 without: the bloom, and a prime's ghosts and starbursts)
	applyCameras(&gfx::ViewCamera::lensGlare, "SPEEDO_LENS_GLARE", unless("0"));
	// its motion blur and its sensor's grain (SPEEDO_MOTION_BLUR=0 and SPEEDO_GRAIN=0 without)
	applyCameras(&gfx::ViewCamera::motionBlur, "SPEEDO_MOTION_BLUR", unless("0"));
	applyCameras(&gfx::ViewCamera::grain, "SPEEDO_GRAIN", unless("0"));
	// and what it focuses at (SPEEDO_FOCUS=spot|zone|wide, an autofocus mode, or a distance in meters, manual; "auto" is
	// spot), continuously or held as first acquired (SPEEDO_FOCUS_CONTINUOUS=0)
	applyCameras(
		&gfx::ViewCamera::focusMode,
		"SPEEDO_FOCUS",
		[](const char* value) -> std::optional<uint8_t>
		{
			if (auto mode = gfx::ParseFocusMode(value))
				return static_cast<uint8_t>(*mode);
			if (std::string_view(value) == "auto")
				return static_cast<uint8_t>(gfx::FocusMode::kSpot);
			return static_cast<uint8_t>(gfx::FocusMode::kManual);
		});
	applyCameras(
		&gfx::ViewCamera::focusDistance,
		"SPEEDO_FOCUS",
		[](const char* value) -> std::optional<float>
		{
			if (gfx::ParseFocusMode(value) || std::string_view(value) == "auto")
				return kDefaults.cameras[0].focusDistance.load(std::memory_order_relaxed);
			return std::clamp(std::strtof(value, nullptr), 1e-3F, 1e6F);
		});
	applyCameras(&gfx::ViewCamera::focusContinuous, "SPEEDO_FOCUS_CONTINUOUS", unless("0"));
	// the shadows (SPEEDO_SHADOWS=0 without), and the ray traced ones (SPEEDO_TRACED_SHADOWS=0 for the atlas alone, all to
	// trace every pixel)
	apply(settings.shadows, kDefaults.shadows, "SPEEDO_SHADOWS", unless("0"));
	apply(settings.tracedShadows, kDefaults.tracedShadows, "SPEEDO_TRACED_SHADOWS", unless("0"));
	apply(
		settings.tracedShadowsEverywhere,
		kDefaults.tracedShadowsEverywhere,
		"SPEEDO_TRACED_SHADOWS",
		[](const char* value) { return std::optional<bool>(std::string_view(value) == "all"); });
	// the traced reflections and refractions (SPEEDO_TRACED_REFLECTIONS=0 and SPEEDO_TRACED_REFRACTIONS=0 without)
	apply(settings.tracedReflections, kDefaults.tracedReflections, "SPEEDO_TRACED_REFLECTIONS", unless("0"));
	apply(settings.tracedRefractions, kDefaults.tracedRefractions, "SPEEDO_TRACED_REFRACTIONS", unless("0"));
	// the glossy reflections' ray budget (SPEEDO_REFLECTION_STRIDE=1, 2 or 4: a ray every n-th pixel each way; unset, the
	// device's, see gfx::Scene::Settings::reflectionStride)
	apply(
		settings.reflectionStride,
		kDefaults.reflectionStride,
		"SPEEDO_REFLECTION_STRIDE",
		[](const char* value)
		{
			std::string_view text(value);
			return text == "1" || text == "2" || text == "4" ? std::optional<uint32_t>(static_cast<uint32_t>(text[0] - '0')) : std::nullopt;
		});
	// and whether the fragments' sharp reflections are traced too (SPEEDO_FRAGMENT_REFLECTIONS=0 or 1; unset, the device's)
	apply(
		settings.fragmentReflections,
		kDefaults.fragmentReflections,
		"SPEEDO_FRAGMENT_REFLECTIONS",
		[](const char* value)
		{
			std::string_view text(value);
			return text == "0" || text == "1" ? std::optional<int32_t>(text[0] - '0') : std::nullopt;
		});
	// transmission without a volume as a solid (SPEEDO_SOLID_TRANSMISSION=1, see gfx::Scene::Settings)
	apply(settings.solidTransmission, kDefaults.solidTransmission, "SPEEDO_SOLID_TRANSMISSION", unless("0"));
	// the caustics (SPEEDO_CAUSTICS=0 without)
	apply(settings.caustics, kDefaults.caustics, "SPEEDO_CAUSTICS", unless("0"));
	// and how many glass surfaces a refraction's path, a glossy reflection's and a caustic's photon cross
	// (SPEEDO_GLASS_SURFACE_COUNT=1 to SHADER_TYPES_GLASS_SURFACE_MOST)
	apply(
		settings.glassSurfaceCount,
		kDefaults.glassSurfaceCount,
		"SPEEDO_GLASS_SURFACE_COUNT",
		[](const char* value)
		{
			std::string_view text(value);
			uint32_t count = 0;
			auto [end, error] = std::from_chars(text.data(), text.data() + text.size(), count);
			return error == std::errc{} && end == text.data() + text.size() && count >= 1 && count <= SHADER_TYPES_GLASS_SURFACE_MOST
					   ? std::optional<uint32_t>(count)
					   : std::nullopt;
		});
	// and how many metals a reflection's path goes on off, and a refraction's (SPEEDO_REFLECTION_METAL_BOUNCE_COUNT and
	// SPEEDO_REFRACTION_METAL_BOUNCE_COUNT, 0 to 3)
	auto bounceCount = [](const char* value)
	{
		std::string_view text(value);
		return text.size() == 1 && text[0] >= '0' && static_cast<uint32_t>(text[0] - '0') <= SHADER_TYPES_METAL_BOUNCE_MOST
				   ? std::optional<uint32_t>(static_cast<uint32_t>(text[0] - '0'))
				   : std::nullopt;
	};
	apply(settings.reflectionMetalBounceCount, kDefaults.reflectionMetalBounceCount, "SPEEDO_REFLECTION_METAL_BOUNCE_COUNT", bounceCount);
	apply(settings.refractionMetalBounceCount, kDefaults.refractionMetalBounceCount, "SPEEDO_REFRACTION_METAL_BOUNCE_COUNT", bounceCount);
	// and whether a path takes the reflection of every glass surface it goes into (SPEEDO_GLASS_REFLECTIONS=1)
	apply(settings.glassReflections, kDefaults.glassReflections, "SPEEDO_GLASS_REFLECTIONS", unless("0"));
	// SPEEDO_EMISSIVE_LIGHTS=0: emissive surfaces don't light the scene as lights (the indirect lighting's rays take their
	// emission as they meet them)
	apply(settings.emissiveLights, kDefaults.emissiveLights, "SPEEDO_EMISSIVE_LIGHTS", unless("0"));
	// the indirect lighting (on by default; SPEEDO_GI=0 to start without it), how its rays find what they meet
	// (SPEEDO_GI_TRACE=voxels walks the voxels; the triangles' BVHs by default), whether its surface cache refines the
	// probes' light (SPEEDO_GI_CACHE=0 without), whether the shading takes its near field's rays near other surfaces
	// (SPEEDO_GI_NEAR=0 without them), accumulated over frames (SPEEDO_GI_NEAR_TEMPORAL=0 without), how near what they
	// meet is a contact (SPEEDO_GI_NEAR_CONTACT, in voxels: see gi::kDefaultNearContact), every how many pixels each way
	// they are traced (SPEEDO_GI_NEAR_STRIDE: 2, or 4, the default), and its resolution (SPEEDO_GI_RESOLUTION: voxels
	// along the scene's longest axis, any from 8 to 512; the menu offers gi::kResolutions)
	apply(settings.indirectLighting, kDefaults.indirectLighting, "SPEEDO_GI", unless("0"));
	apply(settings.traceTriangles, kDefaults.traceTriangles, "SPEEDO_GI_TRACE", unless("voxels"));
	apply(settings.giSurfaceCache, kDefaults.giSurfaceCache, "SPEEDO_GI_CACHE", unless("0"));
	// (and where the lookups take its light from: SPEEDO_GI_WORLD=1, the world cache's cells; the clipmap's voxels else)
	apply(settings.giWorldGrid, kDefaults.giWorldGrid, "SPEEDO_GI_WORLD", [](const char* value) { return std::optional<bool>(std::string_view(value) == "1"); });
	// (and its quality, SPEEDO_GI_QUALITY=low|medium|high, see gfx::gi::kQualities: the resolution, the warm-up's rays
	// and the final gather's and the emissive lights' strides where they aren't set, and the probes' ray budget; unset,
	// the rendering's quality's)
	apply(
		settings.giQuality,
		kDefaults.giQuality,
		"SPEEDO_GI_QUALITY",
		[](const char* value) -> std::optional<uint8_t>
		{
			for (size_t qualityIt = 0; qualityIt < gfx::gi::kQualities.size(); qualityIt++)
				if (gfx::gi::kQualities[qualityIt].name == value)
					return static_cast<uint8_t>(qualityIt + 1);
			std::println(stderr, "SPEEDO_GI_QUALITY={} not understood (low, medium or high)", value);
			return std::nullopt;
		});
	// (and the rays a voxel traces an update while its cache warms up, SPEEDO_GI_CACHE_WARM_RAYS: 1 to
	// gi::kMaxCacheWarmRayCount; unset, the quality's; the menu offers gi::kCacheWarmRayCounts)
	apply(
		settings.giCacheWarmRayCount,
		kDefaults.giCacheWarmRayCount,
		"SPEEDO_GI_CACHE_WARM_RAYS",
		[](const char* value) -> std::optional<uint32_t>
		{
			char* end = nullptr;
			auto count = std::strtoul(value, &end, 10);
			if (end == value || *end != '\0' || count == 0)
				return std::nullopt;
			return static_cast<uint32_t>(std::min<unsigned long>(count, gfx::gi::kMaxCacheWarmRayCount));
		});
	apply(settings.giNearField, kDefaults.giNearField, "SPEEDO_GI_NEAR", unless("0"));
	apply(settings.giNearTemporal, kDefaults.giNearTemporal, "SPEEDO_GI_NEAR_TEMPORAL", unless("0"));
	apply(settings.giNearContact, kDefaults.giNearContact, "SPEEDO_GI_NEAR_CONTACT", number(0.0F, gfx::gi::kMaxNearContact));
	apply(
		settings.giNearStride,
		kDefaults.giNearStride,
		"SPEEDO_GI_NEAR_STRIDE",
		[](const char* value) { return std::optional<uint32_t>(std::string_view(value) == "2" ? 2U : 4U); });
	// (and the final gather, on by default, SPEEDO_GI_GATHER=0 without: the opaque surfaces' indirect light gathered by
	// rays a pixel, every SPEEDO_GI_GATHER_STRIDE-th pixel each way, 1, 2 or 4; unset, the quality's, see
	// gfx::Scene::Settings::giGatherStride)
	apply(settings.giGather, kDefaults.giGather, "SPEEDO_GI_GATHER", unless("0"));
	apply(
		settings.giGatherStride,
		kDefaults.giGatherStride,
		"SPEEDO_GI_GATHER_STRIDE",
		[](const char* value) -> std::optional<uint32_t>
		{
			std::string_view text(value);
			return text == "1" ? 1U : text == "2" ? 2U : text == "4" ? std::optional<uint32_t>(4U) : std::nullopt;
		});
	apply(
		settings.giResolution,
		kDefaults.giResolution,
		"SPEEDO_GI_RESOLUTION",
		[](const char* value)
		{
			return std::optional<uint32_t>(
				std::clamp<uint32_t>(static_cast<uint32_t>(std::strtoul(value, nullptr, 10)), gfx::gi::kMinResolution, gfx::gi::kMaxResolution));
		});
	// the rendering's quality (SPEEDO_QUALITY=low|medium|high, see gfx::quality::kLevels; device for the device's, whatever
	// the user profile has saved: what a test's runs take), which the presets left to it take: the upscaling's, the
	// indirect lighting's, the fog's and the clouds'
	apply(
		settings.quality,
		kDefaults.quality,
		"SPEEDO_QUALITY",
		[](const char* value) -> std::optional<uint8_t>
		{
			if (std::string_view(value) == "device")
				return uint8_t{0};
			for (size_t levelIt = 0; levelIt < gfx::quality::kLevels.size(); levelIt++)
				if (gfx::quality::kLevels[levelIt].name == value)
					return static_cast<uint8_t>(levelIt + 1);
			std::println(stderr, "SPEEDO_QUALITY={} not understood (low, medium, high or device)", value);
			return std::nullopt;
		});
	// temporal upscaling (SPEEDO_UPSCALING=off|native|quality|balanced|performance, see gfx::Upscaling; unset, the quality's)
	apply(settings.upscaling, kDefaults.upscaling, "SPEEDO_UPSCALING", [](const char* value) { return gfx::ParseUpscaling(value); });
	// the debug view (SPEEDO_DEBUG_VIEW: a key of kDebugViews, or its number; anything else isn't understood, where a
	// misspelt key used to show the lit image without a word)
	apply(
		settings.debugView,
		kDefaults.debugView,
		"SPEEDO_DEBUG_VIEW",
		[](const char* value) -> std::optional<uint32_t>
		{
			for (const auto& entry : kDebugViews)
				if (std::string_view(value) == entry.view.key)
					return entry.view.view;
			char* end = nullptr;
			auto view = static_cast<uint32_t>(std::strtoul(value, &end, 10));
			return end != value && *end == '\0' && view < SHADER_TYPES_DEBUG_VIEW_COUNT ? std::optional<uint32_t>(view) : std::nullopt;
		});
	// the environment's rotation (degrees) and intensity (as View > Environment... sets them)
	apply(settings.environmentRotationDegrees, kDefaults.environmentRotationDegrees, "SPEEDO_ENVIRONMENT_ROTATION", number(-kAny, kAny));
	apply(settings.environmentIntensity, kDefaults.environmentIntensity, "SPEEDO_ENVIRONMENT_INTENSITY", number(0.0F, kAny));
	// the sky kept under a model's directional light, which replaces it otherwise (see gfx::Scene::Settings)
	apply(settings.skyWithModelLights, kDefaults.skyWithModelLights, "SPEEDO_SKY_WITH_MODEL_LIGHTS", unless("0"));
	// the sky's sun (as View > Environment... sets it): the time of day (hours of local solar time, or hours:minutes), the
	// latitude (degrees) and the day of the year, and the time advancing, as many times as fast as real time (0: still,
	// its speed left the default's for Advance Time to take up)
	apply(
		settings.timeOfDay,
		kDefaults.timeOfDay,
		"SPEEDO_TIME_OF_DAY",
		[](const char* value)
		{
			char* end = nullptr;
			float hours = std::strtof(value, &end);
			if (end != nullptr && *end == ':')
				hours = std::floor(hours) + (std::strtof(end + 1, nullptr) / 60.0F);
			return std::optional<float>(std::clamp(hours, 0.0F, 24.0F));
		});
	apply(settings.latitude, kDefaults.latitude, "SPEEDO_LATITUDE", number(-90.0F, 90.0F));
	apply(settings.dayOfYear, kDefaults.dayOfYear, "SPEEDO_DAY_OF_YEAR", number(1.0F, 365.0F));
	apply(
		settings.year,
		kDefaults.year,
		"SPEEDO_YEAR",
		[](const char* value) { return std::optional<int>(std::clamp(static_cast<int>(std::strtol(value, nullptr, 10)), kMinYear, kMaxYear)); });
	apply(
		settings.timeSpeed,
		kDefaults.timeSpeed,
		"SPEEDO_TIME_SPEED",
		[](const char* value)
		{
			float speed = std::strtof(value, nullptr);
			return std::optional<float>(speed != 0.0F ? speed : gfx::environment::kSkyDefaultTimeSpeed);
		});
	apply(
		settings.advanceTime,
		kDefaults.advanceTime,
		"SPEEDO_TIME_SPEED",
		[](const char* value) { return std::optional<bool>(std::strtof(value, nullptr) != 0.0F); });
	// how clear the sky's air is (km of visibility), the air between the eye and what it sees, its light shafts, and the
	// scene's unit in meters it goes by
	apply(settings.visibility, kDefaults.visibility, "SPEEDO_VISIBILITY", number(kMinVisibility, gfx::environment::kSkyClearestVisibility));
	apply(settings.aerialPerspective, kDefaults.aerialPerspective, "SPEEDO_AERIAL_PERSPECTIVE", unless("0"));
	apply(settings.lightShafts, kDefaults.lightShafts, "SPEEDO_LIGHT_SHAFTS", unless("0"));
	apply(settings.metersPerUnit, kDefaults.metersPerUnit, "SPEEDO_METERS_PER_UNIT", number(1e-6F, kAny));
	// the scene's unit by name (SPEEDO_UNITS=m, cm, mm, in or ft: View > Units, see gfx::SceneUnit), over a custom meters
	// per unit; left out, what SPEEDO_METERS_PER_UNIT set stays (the setting itself as the fallback)
	apply(
		settings.metersPerUnit,
		settings.metersPerUnit,
		"SPEEDO_UNITS",
		[](const char* value) -> std::optional<float>
		{
			auto unit = gfx::ParseUnit(value);
			return unit ? std::optional(gfx::MetersPerUnit(*unit)) : std::nullopt;
		});
	// the fog near the ground in it, its visibility at the ground (km) and its scale height (m): SPEEDO_FOG=0 off and 1 on,
	// with the physical sky (on by default) and without it (off by default: see Settings::fogWithoutSky) alike
	apply(settings.fog, kDefaults.fog, "SPEEDO_FOG", unless("0"));
	apply(settings.fogWithoutSky, kDefaults.fogWithoutSky, "SPEEDO_FOG", [](const char* value) { return std::optional<bool>(std::string_view(value) == "1"); });
	apply(settings.fogVisibility, kDefaults.fogVisibility, "SPEEDO_FOG_VISIBILITY", number(kMinFogVisibility, kMaxFogVisibility));
	apply(settings.fogHeight, kDefaults.fogHeight, "SPEEDO_FOG_HEIGHT", number(kMinFogHeight, kMaxFogHeight));
	// and how finely its near volume is cut (SPEEDO_FOG_QUALITY=low|medium|high, see gfx::environment::kFogQualities;
	// unset, the rendering's quality's)
	apply(
		settings.fogQuality,
		kDefaults.fogQuality,
		"SPEEDO_FOG_QUALITY",
		[](const char* value) -> std::optional<uint8_t>
		{
			for (size_t qualityIt = 0; qualityIt < gfx::environment::kFogQualities.size(); qualityIt++)
				if (gfx::environment::kFogQualities[qualityIt].name == value)
					return static_cast<uint8_t>(qualityIt + 1);
			std::println(stderr, "SPEEDO_FOG_QUALITY={} not understood (low, medium or high)", value);
			return std::nullopt;
		});
	// and its colour (SPEEDO_FOG_COLOR=r,g,b, each 0 to 1, or one value for a grey), a channel at a time, and its phase's
	// asymmetry (SPEEDO_FOG_ANISOTROPY, 0 to environment::kFogMostAnisotropy)
	for (size_t channelIt = 0; channelIt < settings.fogAlbedo.size(); channelIt++)
		apply(
			settings.fogAlbedo[channelIt],
			kDefaults.fogAlbedo[channelIt],
			"SPEEDO_FOG_COLOR",
			[channelIt](const char* value) -> std::optional<float>
			{
				std::array<float, 3> channels{};
				size_t count = 0;
				for (const char* at = value; count < channels.size();)
				{
					char* end = nullptr;
					float channel = std::strtof(at, &end);
					if (end == at)
						break;
					channels[count++] = std::clamp(channel, 0.0F, 1.0F);
					if (*end != ',')
						break;
					at = end + 1;
				}
				if (count == 1)
					return channels[0];
				return count == channels.size() ? std::optional(channels[channelIt]) : std::nullopt;
			});
	apply(settings.fogAnisotropy, kDefaults.fogAnisotropy, "SPEEDO_FOG_ANISOTROPY", number(0.0F, gfx::environment::kFogMostAnisotropy));
	// and its banks (SPEEDO_FOG_BANKS=0 off), their visibility within a bank (km), scale height (m), the share of the ground
	// they cover (0 to 1) and their size (m)
	apply(settings.fogBanks, kDefaults.fogBanks, "SPEEDO_FOG_BANKS", unless("0"));
	apply(settings.fogBankVisibility, kDefaults.fogBankVisibility, "SPEEDO_FOG_BANK_VISIBILITY", number(kMinFogBankVisibility, kMaxFogVisibility));
	apply(settings.fogBankHeight, kDefaults.fogBankHeight, "SPEEDO_FOG_BANK_HEIGHT", number(kMinFogHeight, kMaxFogHeight));
	apply(settings.fogBankCoverage, kDefaults.fogBankCoverage, "SPEEDO_FOG_BANK_COVERAGE", number(0.0F, 1.0F));
	apply(settings.fogBankSize, kDefaults.fogBankSize, "SPEEDO_FOG_BANK_SIZE", number(kMinFogBankSize, kMaxFogBankSize));
	// the wind, which carries the clouds and the fog's banks and raises the waves: its speed (m/s 10 m up) and direction
	// (degrees from +x toward +z, where it blows toward)
	apply(settings.windSpeed, kDefaults.windSpeed, "SPEEDO_WIND", number(0.0F, kMaxWind));
	apply(settings.windDirection, kDefaults.windDirection, "SPEEDO_WIND_DIRECTION", number(-360.0F, 360.0F));
	// the clouds (SPEEDO_CLOUDS=0 off), how much of the sky they cover (0 to 1), their base and thickness (km) and their
	// visibility within a cloud (m)
	apply(settings.clouds, kDefaults.clouds, "SPEEDO_CLOUDS", unless("0"));
	apply(settings.cloudCoverage, kDefaults.cloudCoverage, "SPEEDO_CLOUD_COVERAGE", number(0.0F, 1.0F));
	apply(settings.cloudBase, kDefaults.cloudBase, "SPEEDO_CLOUD_BASE", number(kMinCloudBase, kMaxCloudBase));
	apply(settings.cloudThickness, kDefaults.cloudThickness, "SPEEDO_CLOUD_THICKNESS", number(kMinCloudThickness, kMaxCloudThickness));
	apply(settings.cloudVisibility, kDefaults.cloudVisibility, "SPEEDO_CLOUD_VISIBILITY", number(kMinCloudVisibility, kMaxCloudVisibility));

	// and their shape: masses to heaps (0 to 1), the heaps' size and height (km) and irregularity (0 to 1), how deep the
	// billows cut them (0 to 1), the billows' size (km), the detail's erosion (0 to 1) and the edges' softness
	apply(settings.cloudFormation, kDefaults.cloudFormation, "SPEEDO_CLOUD_FORMATION", number(0.0F, 1.0F));
	apply(settings.cloudHeapSize, kDefaults.cloudHeapSize, "SPEEDO_CLOUD_HEAP_SIZE", number(kMinCloudHeapSize, kMaxCloudHeapSize));
	apply(settings.cloudHeapHeight, kDefaults.cloudHeapHeight, "SPEEDO_CLOUD_HEAP_HEIGHT", number(kMinCloudHeapHeight, kMaxCloudHeapHeight));
	apply(settings.cloudIrregularity, kDefaults.cloudIrregularity, "SPEEDO_CLOUD_IRREGULARITY", number(0.0F, 1.0F));
	apply(settings.cloudBillows, kDefaults.cloudBillows, "SPEEDO_CLOUD_BILLOWS", number(0.0F, 1.0F));
	apply(settings.cloudBillowSize, kDefaults.cloudBillowSize, "SPEEDO_CLOUD_BILLOW_SIZE", number(kMinCloudBillowSize, kMaxCloudBillowSize));
	apply(settings.cloudDetail, kDefaults.cloudDetail, "SPEEDO_CLOUD_DETAIL", number(0.0F, 1.0F));
	apply(settings.cloudSoftness, kDefaults.cloudSoftness, "SPEEDO_CLOUD_SOFTNESS", number(kMinCloudSoftness, kMaxCloudSoftness));
	// their shadows (SPEEDO_CLOUD_SHADOWS=0 off)
	apply(settings.cloudShadows, kDefaults.cloudShadows, "SPEEDO_CLOUD_SHADOWS", unless("0"));
	// the ground plane under the models opened (SPEEDO_GROUND_PLANE=0 none: the Environment window's Ground plane) and its
	// pattern (SPEEDO_GROUND_PATTERN=checker|zigzag, see gfx::kGroundPatternNames)
	apply(settings.groundPlane, kDefaults.groundPlane, "SPEEDO_GROUND_PLANE", unless("0"));
	apply(
		settings.groundPattern,
		kDefaults.groundPattern,
		"SPEEDO_GROUND_PATTERN",
		[](const char* value) -> std::optional<uint8_t>
		{
			for (size_t patternIt = 0; patternIt < gfx::kGroundPatternNames.size(); patternIt++)
				if (gfx::kGroundPatternNames[patternIt] == value)
					return static_cast<uint8_t>(patternIt);
			std::println(stderr, "SPEEDO_GROUND_PATTERN={} not understood (checker or zigzag)", value);
			return std::nullopt;
		});
	// and how finely they are marched (SPEEDO_CLOUD_QUALITY=low|medium|high|ultra, see gfx::environment::kCloudQualities;
	// unset, the rendering's quality's)
	apply(
		settings.cloudQuality,
		kDefaults.cloudQuality,
		"SPEEDO_CLOUD_QUALITY",
		[](const char* value) -> std::optional<uint8_t>
		{
			for (size_t qualityIt = 0; qualityIt < gfx::environment::kCloudQualities.size(); qualityIt++)
				if (gfx::environment::kCloudQualities[qualityIt].name == value)
					return static_cast<uint8_t>(qualityIt + 1);
			std::println(stderr, "SPEEDO_CLOUD_QUALITY={} not understood (low, medium, high or ultra)", value);
			return std::nullopt;
		});
	// the ocean's waves (where the scene stands on the ocean: SPEEDO_OCEAN, see the autoload), the fetch (km), the depth (m;
	// 0 deep), the swell's height (m), period (s), direction (degrees) and spread (0 to 1), the choppiness, and the chop (the
	// wind's sea's short waves' energy, a multiple of JONSWAP's)
	apply(settings.oceanFetch, kDefaults.oceanFetch, "SPEEDO_OCEAN_FETCH", number(kMinOceanFetch, kMaxOceanFetch));
	apply(settings.oceanDepth, kDefaults.oceanDepth, "SPEEDO_OCEAN_DEPTH", number(0.0F, kMaxOceanDepth));
	apply(settings.oceanSeaLevel, kDefaults.oceanSeaLevel, "SPEEDO_OCEAN_SEA_LEVEL", number(-kMaxOceanDepth, kMaxOceanDepth));
	apply(settings.oceanSwellHeight, kDefaults.oceanSwellHeight, "SPEEDO_OCEAN_SWELL", number(0.0F, kMaxOceanSwellHeight));
	apply(settings.oceanSwellPeriod, kDefaults.oceanSwellPeriod, "SPEEDO_OCEAN_SWELL_PERIOD", number(kMinOceanSwellPeriod, kMaxOceanSwellPeriod));
	apply(settings.oceanSwellDirection, kDefaults.oceanSwellDirection, "SPEEDO_OCEAN_SWELL_DIRECTION", number(-360.0F, 360.0F));
	apply(settings.oceanSwellSpread, kDefaults.oceanSwellSpread, "SPEEDO_OCEAN_SWELL_SPREAD", number(0.0F, 1.0F));
	apply(settings.oceanChoppiness, kDefaults.oceanChoppiness, "SPEEDO_OCEAN_CHOPPINESS", number(0.0F, kMaxOceanChoppiness));
	apply(settings.oceanChop, kDefaults.oceanChop, "SPEEDO_OCEAN_CHOP", number(0.0F, world::ocean::kMostChop));
	// the whitecaps' share against Monahan's (SPEEDO_OCEAN_FOAM: 0 none, 1 theirs)
	apply(settings.oceanFoam, kDefaults.oceanFoam, "SPEEDO_OCEAN_FOAM", number(0.0F, kMaxOceanFoam));
	// and the shortest waves that break into them (SPEEDO_OCEAN_WHITECAP_SCALE, m)
	apply(
		settings.oceanWhitecapScale,
		kDefaults.oceanWhitecapScale,
		"SPEEDO_OCEAN_WHITECAP_SCALE",
		number(gfx::ocean::kLeastWhitecapScale, gfx::ocean::kMostWhitecapScale));
	// how far ahead of the breaking their foam and spray are drawn (SPEEDO_OCEAN_BREAK_LEAD, s)
	apply(settings.oceanBreakLead, kDefaults.oceanBreakLead, "SPEEDO_OCEAN_BREAK_LEAD", number(gfx::ocean::kLeastBreakLead, gfx::ocean::kMostBreakLead));
	// and the spray they throw (SPEEDO_OCEAN_SPRAY: 0 none, to 1 more of its bursts, above it thicker ones)
	apply(settings.oceanSpray, kDefaults.oceanSpray, "SPEEDO_OCEAN_SPRAY", number(0.0F, gfx::ocean::kMostSpray));
	// how high it is thrown, and its froth (the mounds of white water on the breakers) and their size, each a factor, and
	// how far from the eye it is drawn (m); and the foam the breakers leave behind: how much, how soft its
	// threads and how curled, each a factor
	apply(settings.oceanSprayHeight, kDefaults.oceanSprayHeight, "SPEEDO_OCEAN_SPRAY_HEIGHT", number(0.0F, gfx::ocean::kMostSprayHeight));
	apply(settings.oceanFroth, kDefaults.oceanFroth, "SPEEDO_OCEAN_FROTH", number(0.0F, gfx::ocean::kMostFroth));
	apply(settings.oceanFrothSize, kDefaults.oceanFrothSize, "SPEEDO_OCEAN_FROTH_SIZE", number(gfx::ocean::kLeastFrothSize, gfx::ocean::kMostFrothSize));
	apply(
		settings.oceanSprayDistance,
		kDefaults.oceanSprayDistance,
		"SPEEDO_OCEAN_SPRAY_DISTANCE",
		number(gfx::ocean::kLeastSprayDistance, gfx::ocean::kMostSprayDistance));
	apply(settings.oceanFoamTrails, kDefaults.oceanFoamTrails, "SPEEDO_OCEAN_FOAM_TRAILS", number(0.0F, gfx::ocean::kMostFoamTrails));
	apply(settings.oceanFoamTrailBlur, kDefaults.oceanFoamTrailBlur, "SPEEDO_OCEAN_FOAM_TRAIL_BLUR", number(0.0F, gfx::ocean::kMostFoamTrailBlur));
	apply(settings.oceanFoamTrailCurl, kDefaults.oceanFoamTrailCurl, "SPEEDO_OCEAN_FOAM_TRAIL_CURL", number(0.0F, gfx::ocean::kMostFoamTrailCurl));
	apply(settings.oceanFoamTrailStreaks, kDefaults.oceanFoamTrailStreaks, "SPEEDO_OCEAN_FOAM_TRAIL_STREAKS", number(0.0F, 1.0F));
	// and the water's type (SPEEDO_OCEAN_WATER=I|IA|IB|II|III|1C|7C|9C, Jerlov's, see gfx::ocean::kWaterTypes)
	apply(
		settings.oceanWater,
		kDefaults.oceanWater,
		"SPEEDO_OCEAN_WATER",
		[](const char* value) -> std::optional<uint8_t>
		{
			for (size_t waterIt = 0; waterIt < gfx::ocean::kWaterTypes.size(); waterIt++)
				if (gfx::ocean::kWaterTypes[waterIt].name == value)
					return static_cast<uint8_t>(waterIt);
			std::println(stderr, "SPEEDO_OCEAN_WATER={} not understood (I, IA, IB, II, III, 1C, 7C or 9C)", value);
			return std::nullopt;
		});
	// and the caustics above, the light the sea throws onto what is over it (SPEEDO_OCEAN_CAUSTICS_ABOVE=1 on)
	apply(
		settings.oceanCausticsAbove,
		kDefaults.oceanCausticsAbove,
		"SPEEDO_OCEAN_CAUSTICS_ABOVE",
		[](const char* value) { return std::optional<bool>(std::string_view(value) == "1"); });
	// and how finely its Ocean Light volume is made (SPEEDO_OCEAN_LIGHT_QUALITY=low|medium|high, see
	// gfx::ocean::kLightQualities; unset, the rendering's quality's)
	apply(
		settings.oceanLightQuality,
		kDefaults.oceanLightQuality,
		"SPEEDO_OCEAN_LIGHT_QUALITY",
		[](const char* value) -> std::optional<uint8_t>
		{
			for (size_t qualityIt = 0; qualityIt < gfx::ocean::kLightQualities.size(); qualityIt++)
				if (gfx::ocean::kLightQualities[qualityIt].name == value)
					return static_cast<uint8_t>(qualityIt + 1);
			std::println(stderr, "SPEEDO_OCEAN_LIGHT_QUALITY={} not understood (low, medium or high)", value);
			return std::nullopt;
		});
	// and the waves' time to go to (s, the scene's: a moment reproduced; missing, the time goes on from where it is)
	apply(
		settings.oceanTime,
		kDefaults.oceanTime,
		"SPEEDO_OCEAN_TIME",
		[](const char* value) -> std::optional<double>
		{
			char* end = nullptr;
			double time = std::strtod(value, &end);
			return end != value && std::isfinite(time) ? std::optional(time) : std::nullopt;
		});
}

// a shutter's seconds as a camera shows them: a fraction under a second
[[nodiscard]] std::string ShutterText(float seconds)
{
	return seconds < 1.0F ? std::format("1/{:.0f} s", 1.0 / static_cast<double>(seconds)) : std::format("{:.3g} s", static_cast<double>(seconds));
}

// the sensor whose height a view's is (see Views::GetSensorHeight), none for a height of no preset's
[[nodiscard]] std::optional<gfx::camera::Sensor> SensorOfHeight(float height)
{
	for (auto sensor : gfx::camera::kSensors)
		if (std::abs(gfx::camera::SensorSizeOf(sensor).height - height) < 1e-3F)
			return sensor;
	return std::nullopt;
}

// a camera drawn in the box from min to max (points): a body with a viewfinder's hump and a lens, white at alpha, outlined
// in black so that it shows over a bright view too (each view's camera icon). the body and the hump are one silhouette,
// filled once and outlined once, and the lens a ring over it: drawn as shapes laid over each other, each at alpha, the
// icon showed where they overlapped (a band where the hump met the body, the body's outline across the hump's foot)
void DrawCameraIcon(ImDrawList& drawList, ImVec2 min, ImVec2 max, float alpha)
{
	constexpr float kOutlineThickness = 1.0F;
	// (inside the box by the outline's thickness: it is drawn about the silhouette's edge, with its anti-aliasing beyond)
	float left = min.x + kOutlineThickness;
	float right = max.x - kOutlineThickness;
	float top = min.y + kOutlineThickness;
	float bottom = max.y - kOutlineThickness;
	float width = right - left;
	float height = bottom - top;
	float bodyTop = top + (0.25F * height);
	float middle = 0.5F * (left + right);
	// the silhouette's corners, clockwise from the body's top left (as anti-aliased fills take them), and how far each is
	// rounded along its edges (points): the body's, the hump's feet on it, its slanted sides' tops
	struct Corner
	{
		ImVec2 at;
		float radius = 0.0F;
	};
	float bodyRadius = 0.2F * height;
	float footRadius = 0.06F * height;
	float humpRadius = 0.1F * height;
	const std::array<Corner, 8> corners{{
		{.at = ImVec2(left, bodyTop), .radius = bodyRadius},
		{.at = ImVec2(middle - (0.21F * width), bodyTop), .radius = footRadius},
		{.at = ImVec2(middle - (0.13F * width), top), .radius = humpRadius},
		{.at = ImVec2(middle + (0.13F * width), top), .radius = humpRadius},
		{.at = ImVec2(middle + (0.21F * width), bodyTop), .radius = footRadius},
		{.at = ImVec2(right, bodyTop), .radius = bodyRadius},
		{.at = ImVec2(right, bottom), .radius = bodyRadius},
		{.at = ImVec2(left, bottom), .radius = bodyRadius},
	}};
	// each corner a quadratic Bézier from its radius along the edge before it to its radius along the edge after it
	constexpr size_t kCornerPointCount = 5;
	std::array<ImVec2, corners.size() * kCornerPointCount> points{};
	for (size_t cornerIt = 0; cornerIt < corners.size(); cornerIt++)
	{
		const auto& corner = corners[cornerIt];
		auto along = [&corner](ImVec2 toward)
		{
			ImVec2 edge(toward.x - corner.at.x, toward.y - corner.at.y);
			float length = std::sqrt((edge.x * edge.x) + (edge.y * edge.y));
			float share = std::min(corner.radius, 0.5F * length) / length;
			return ImVec2(corner.at.x + (edge.x * share), corner.at.y + (edge.y * share));
		};
		ImVec2 from = along(corners[(cornerIt + corners.size() - 1) % corners.size()].at);
		ImVec2 to = along(corners[(cornerIt + 1) % corners.size()].at);
		for (size_t pointIt = 0; pointIt < kCornerPointCount; pointIt++)
		{
			float t = static_cast<float>(pointIt) / static_cast<float>(kCornerPointCount - 1);
			float s = 1.0F - t;
			points[(cornerIt * kCornerPointCount) + pointIt] = ImVec2(
				(s * s * from.x) + (2.0F * s * t * corner.at.x) + (t * t * to.x), (s * s * from.y) + (2.0F * s * t * corner.at.y) + (t * t * to.y));
		}
	}
	ImU32 fill = ImGui::ColorConvertFloat4ToU32(ImVec4(1.0F, 1.0F, 1.0F, alpha));
	ImU32 shade = ImGui::ColorConvertFloat4ToU32(ImVec4(0.0F, 0.0F, 0.0F, 0.6F * alpha));
	drawList.AddConcavePolyFilled(points.data(), static_cast<int>(points.size()), fill);
	drawList.AddPolyline(points.data(), static_cast<int>(points.size()), shade, kOutlineThickness, ImDrawFlags_Closed);
	// the lens, a ring in the outline's colour about the body's middle
	drawList.AddCircle(ImVec2(middle, 0.5F * (bodyTop + bottom)), 0.3F * (bottom - bodyTop), shade, 0, 1.5F * kOutlineThickness);
}

// the local date and time, yyyymmdd-hhmmss (a view's capture's file name), empty where it can't be had
std::string LocalTimeText()
{
	auto now = std::chrono::system_clock::to_time_t(std::chrono::system_clock::now());
	// (into a struct of its own, as core::file's file times: std::localtime's is shared by every thread)
	std::tm local{};
#if defined(_WIN32)
	bool converted = localtime_s(&local, &now) == 0;
#else
	bool converted = localtime_r(&now, &local) != nullptr;
#endif
	std::array<char, 32> buffer{};
	auto size = converted ? std::strftime(buffer.data(), buffer.size(), "%Y%m%d-%H%M%S", &local) : 0;
	return {buffer.data(), size};
}

// the camera's sensor and focal length a pose names (SPEEDO_SENSOR=<full-frame|aps-c|super35|1-inch|phone>,
// SPEEDO_FOCAL_LENGTH=<mm>), applied with the camera once the model is in (the install frames the views, which sets
// the field of view back: see PrepareDraw's gAutoLens): the sensor first, which keeps the focal length, then the focal
// length on it (none: the field of view as it is); left out where resetMissing, the defaults (full frame, the 15.6 mm of
// the default field of view); none to apply otherwise. every view's, then the views' after the first each its own where
// SPEEDO_VIEW<n>_SENSOR or SPEEDO_VIEW<n>_FOCAL_LENGTH names it (see ViewVariable)
struct AutoLens
{
	struct View
	{
		std::optional<float> sensorHeight;
		std::optional<float> focalLength;
		bool defaultFieldOfView = false;
	};
	std::array<View, SHADER_TYPES_SPLIT_VIEW_COUNT> views{};

	// to each view's camera
	void Apply(Views& target) const
	{
		for (size_t viewIt = 0; viewIt < views.size(); viewIt++)
		{
			const auto& view = views[viewIt];
			if (view.sensorHeight)
				target.SetSensorHeight(viewIt, *view.sensorHeight);
			if (view.focalLength)
				target.SetFocalLength(viewIt, *view.focalLength);
			else if (view.defaultFieldOfView)
				target.SetFieldOfView(viewIt, CameraCreateDesc{}.fovY);
		}
	}
};

// the scene's moment a pose names (see gfx::Scene::Moment, and InternalCopyScene), from its variables: the wind's shift
// (SPEEDO_WIND_SHIFT=x,z, m) and the moving bodies' places (SPEEDO_BODIES=node:x,y,z,qx,qy,qz,qw/..., the model's
// units), asked of the scene where either is set, or always where resetMissing (a pose names only what isn't the
// default: none shifted, the bodies at rest where the model puts them). a body whose numbers aren't understood is told
// of and left out
template <typename Lookup>
void ApplyPoseMoment(gfx::Scene& scene, Lookup&& lookup, bool resetMissing)
{
	const char* shift = lookup("SPEEDO_WIND_SHIFT");
	const char* bodies = lookup("SPEEDO_BODIES");
	bool hasShift = shift != nullptr && *shift != '\0';
	bool hasBodies = bodies != nullptr && *bodies != '\0';
	if (!hasShift && !hasBodies && !resetMissing)
		return;
	// (numbers parted by commas, as many as count)
	auto numbers = [](std::string_view text, std::span<double> values)
	{
		for (size_t valueIt = 0; valueIt < values.size(); valueIt++)
		{
			auto comma = text.find(',');
			if ((comma == std::string_view::npos) != (valueIt + 1 == values.size()))
				return false;
			auto part = text.substr(0, comma);
			auto [end, error] = std::from_chars(part.data(), part.data() + part.size(), values[valueIt]);
			if (error != std::errc{} || end != part.data() + part.size())
				return false;
			text = comma == std::string_view::npos ? std::string_view() : text.substr(comma + 1);
		}
		return true;
	};
	gfx::Scene::Moment moment;
	if (std::array<double, 2> values{}; hasShift)
	{
		if (numbers(shift, values))
			moment.windShift = glm::dvec2(values[0], values[1]);
		else
			std::println(stderr, "SPEEDO_WIND_SHIFT={} not understood (x,z)", shift);
	}
	for (auto body : std::string_view(hasBodies ? bodies : "") | std::views::split('/'))
	{
		std::string_view text(body.begin(), body.end());
		auto colon = text.find(':');
		uint32_t node = 0;
		std::array<double, 7> values{};
		if (colon == std::string_view::npos || std::from_chars(text.data(), text.data() + colon, node).ptr != text.data() + colon ||
			!numbers(text.substr(colon + 1), values))
		{
			std::println(stderr, "SPEEDO_BODIES: {} not understood (node:x,y,z,qx,qy,qz,qw)", text);
			continue;
		}
		glm::quat rotation(static_cast<float>(values[6]), static_cast<float>(values[3]), static_cast<float>(values[4]), static_cast<float>(values[5]));
		moment.bodies.push_back(
			{.node = node,
			 .position = glm::vec3(static_cast<float>(values[0]), static_cast<float>(values[1]), static_cast<float>(values[2])),
			 .rotation = glm::normalize(rotation),
			});
	}
	scene.AskMoment(std::move(moment));
}

template <typename Lookup>
[[nodiscard]] std::optional<AutoLens> ApplyCameraVariables(Lookup&& lookup, bool resetMissing)
{
	AutoLens lens;
	bool any = false;
	// a sensor variable's height (none where it isn't one), and a focal length variable's
	auto sensorHeight = [](const char* name, const char* value) -> std::optional<float>
	{
		if (auto sensor = gfx::camera::ParseSensor(value))
			return gfx::camera::SensorSizeOf(*sensor).height;
		std::println(stderr, "{}={}: not understood (full-frame, aps-c, super35, 1-inch or phone)", name, value);
		return std::nullopt;
	};
	auto focalLength = [](const char* value) { return std::clamp(std::strtof(value, nullptr), 1.0F, 5000.0F); };
	AutoLens::View every;
	if (const char* value = lookup("SPEEDO_SENSOR"); value != nullptr && *value != '\0')
	{
		every.sensorHeight = sensorHeight("SPEEDO_SENSOR", value);
		any = true;
	}
	else if (resetMissing)
	{
		every.sensorHeight = gfx::camera::SensorSizeOf(gfx::camera::Sensor::kFullFrame).height;
		any = true;
	}
	if (const char* value = lookup("SPEEDO_FOCAL_LENGTH"); value != nullptr && *value != '\0')
	{
		every.focalLength = focalLength(value);
		any = true;
	}
	else if (resetMissing)
	{
		every.defaultFieldOfView = true;
		any = true;
	}
	lens.views.fill(every);
	for (size_t viewIt = 1; viewIt < lens.views.size(); viewIt++)
	{
		auto& view = lens.views[viewIt];
		auto sensorName = ViewVariable("SPEEDO_SENSOR", viewIt);
		if (const char* value = lookup(sensorName.c_str()); value != nullptr && *value != '\0')
		{
			if (auto height = sensorHeight(sensorName.c_str(), value))
				view.sensorHeight = height;
			any = true;
		}
		if (const char* value = lookup(ViewVariable("SPEEDO_FOCAL_LENGTH", viewIt).c_str()); value != nullptr && *value != '\0')
		{
			view.focalLength = focalLength(value);
			view.defaultFieldOfView = false;
			any = true;
		}
	}
	return any ? std::optional(lens) : std::nullopt;
}

// a pose's text read from the clipboard (on the main thread, see InternalPasteScene), for the next PrepareDraw
static std::mutex gPastedPoseMutex;
static std::optional<std::string> gPastedPose;

// SPEEDO_AUTOLOAD_MODEL's: a file, folder or zip archive, or several files (separated by ;) loaded as one, as Copy Scene
// writes a set's (its name isn't a file), each absolute or relative to the resource dir
[[nodiscard]] std::vector<std::string> AutoLoadPaths(std::string_view value, const std::filesystem::path& resourcePath)
{
	std::vector<std::string> paths;
	for (auto path : value | std::views::split(';'))
		if (!path.empty())
			paths.push_back((resourcePath / std::string_view(path.begin(), path.end())).string());
	return paths;
}

// SPEEDO_AUTOLOAD_ARRANGEMENT's: how several files are arranged (as-authored, side-by-side or behind-each-other), else
// none: the default (a set side by side, variants laid out one behind the other, see LoadAutoModel)
[[nodiscard]] std::optional<ModelArrangement> AutoLoadArrangement(const char* value)
{
	std::string_view name = value != nullptr ? value : "";
	if (name == "as-authored")
		return ModelArrangement::kAsAuthored;
	if (name == "side-by-side")
		return ModelArrangement::kSideBySide;
	if (name == "behind-each-other")
		return ModelArrangement::kBehindEachOther;
	return std::nullopt;
}

// what an autoload's or a pasted pose's scene stands on, by the variables its lookup gives: the ocean (a model on it, or
// none) where SPEEDO_OCEAN=1 says, or the model's conditions for a model made for the sea (gfx::ocean::kDefaultOcean: off),
// else the ground plane (under a model, or alone) where SPEEDO_GROUND_PLANE says, or by default
// (Scene::Settings::groundPlane's: on)
[[nodiscard]] ModelGround AutoLoadGround(core::std_extra::function_ref<const char*(const char*)> lookup)
{
	static const gfx::Scene::Settings kDefaults;
	auto on = [&lookup](const char* name, bool byDefault)
	{
		const char* value = lookup(name);
		return value != nullptr && *value != '\0' ? std::string_view(value) != "0" : byDefault;
	};
	if (on("SPEEDO_OCEAN", gfx::ocean::kDefaultOcean))
		return ModelGround::kOcean;
	return on("SPEEDO_GROUND_PLANE", kDefaults.groundPlane.load(std::memory_order_relaxed)) ? ModelGround::kPlane : ModelGround::kNone;
}

// SPEEDO_AUTOLOAD_VARIANTS' variants (see Scene::LoadVariants), of a file of variantCount: "all" of them, else indices and
// "default" (the default materials) separated by commas, as Copy Scene writes them (VariantsText)
[[nodiscard]] std::vector<std::optional<uint32_t>> ParseVariants(std::string_view value, size_t variantCount)
{
	std::vector<std::optional<uint32_t>> variants;
	if (value == "all")
	{
		for (uint32_t variantIt = 0; variantIt < variantCount; variantIt++)
			variants.emplace_back(variantIt);
		return variants;
	}
	for (auto part : std::views::split(value, ','))
	{
		std::string_view item(part.begin(), part.end());
		uint32_t index = 0;
		if (item == "default")
			variants.emplace_back(std::nullopt);
		else if (auto [end, error] = std::from_chars(item.data(), item.data() + item.size(), index); error == std::errc{} && index < variantCount)
			variants.emplace_back(index);
	}
	return variants;
}

[[nodiscard]] std::string VariantsText(std::span<const std::optional<uint32_t>> variants)
{
	std::string text;
	for (auto variant : variants)
		text += std::format("{}{}", text.empty() ? "" : ",", variant ? std::to_string(*variant) : std::string("default"));
	return text;
}

// a variants layout's copies (see Scene::LoadVariants) of model files: each file's variants SPEEDO_AUTOLOAD_VARIANTS'
// value names (see ParseVariants), a file without any of them once, with its default materials (a gltf sample model's
// encoding without them, as StainedGlassLamp's JPG-PNG); none where no file has any
struct VariantCopies
{
	std::vector<std::string> filePaths;
	std::vector<std::optional<uint32_t>> variants;
};
[[nodiscard]] VariantCopies LayOutVariants(std::span<const std::string> files, std::string_view value)
{
	VariantCopies copies;
	bool any = false;
	for (const auto& file : files)
	{
		auto variants = ParseVariants(value, mesh::VariantNames(file).size());
		any = any || std::ranges::any_of(variants, [](std::optional<uint32_t> variant) { return variant.has_value(); });
		if (variants.empty())
			variants.emplace_back(std::nullopt);
		for (auto variant : variants)
		{
			copies.filePaths.push_back(file);
			copies.variants.push_back(variant);
		}
	}
	return any ? copies : VariantCopies{};
}

// what SPEEDO_AUTOLOAD_MODEL (or a pose pasted) loads, and how (see LoadAutoModel): its files (see AutoLoadPaths), a gltf
// file's scene and variant, how several are arranged (none: the default), what it stands on, and its variants laid out
// (SPEEDO_AUTOLOAD_VARIANTS' text, see ParseVariants). held by a shared pointer in the load (a load's callable holds 96
// bytes at most)
struct AutoModelLoad
{
	std::vector<std::string> paths;
	mesh::ImportOptions options;
	std::optional<ModelArrangement> arrangement;
	ModelGround ground = ModelGround::kPlane;
	std::string variants;
};

// loads it: its models' variants laid out (see LayOutVariants: a model file's, several files', or a folder's or a zip
// archive's models'), one behind the other unless arranged otherwise, else several files as one, a model file of a scene
// or variant, else by its type (a folder's or a zip archive's models all, side by side). call from a load
void LoadAutoModelFiles(RHI& rhi, const AutoModelLoad& load, std::atomic_uint8_t& progress)
{
	using namespace windowedapplication;

	const auto& [paths, options, arrangement, ground, variants] = load;
	if (!variants.empty() && !paths.empty())
	{
		// the model files: those named, or a folder's or a zip archive's (extracted, see ExtractArchive)
		std::vector<std::string> files = paths;
		if (std::filesystem::path path(paths.front()); paths.size() == 1 && !mesh::IsModelFile(path))
		{
			auto extension = path.extension().string();
			std::ranges::transform(extension, extension.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
			std::error_code error;
			auto directory = std::filesystem::is_directory(path, error) ? std::optional(path)
							 : extension == ".zip"						 ? ExtractArchive(path, progress)
																		 : std::nullopt;
			files.clear();
			if (directory)
				for (const auto& model : FindModels(*directory))
					files.push_back(model.string());
		}
		if (auto copies = LayOutVariants(files, variants); !copies.filePaths.empty())
		{
			progress = 0;
			App().GetScene().LoadVariants(
				copies.filePaths, copies.variants, options.scene, progress, arrangement.value_or(ModelArrangement::kBehindEachOther), ground);
			return;
		}
	}
	if (paths.size() > 1)
		App().GetScene().LoadModels(paths, progress, {}, arrangement.value_or(ModelArrangement::kSideBySide), ground);
	else if ((options.scene || options.variant) && mesh::IsModelFile(paths.front()))
		App().GetScene().LoadModels(paths, progress, options, ModelArrangement::kSideBySide, ground);
	else if (!paths.empty())
		LoadAndInstallFile(rhi, paths.front(), progress, LoadChoice::kDefault, ground, false); // the conditions applied with the load's variables
}

// loads it (see LoadAutoModelFiles); where no model is installed after (one failed to load, or the file is a panorama or
// an image) and none was before, the ground alone, as with no model named (see Scene::SetGround): the scene isn't left
// empty. call from a load
void LoadAutoModel(RHI& rhi, const AutoModelLoad& load, std::atomic_uint8_t& progress)
{
	using windowedapplication::App;

	LoadAutoModelFiles(rhi, load, progress);
	if (load.ground != ModelGround::kNone && !App().GetScene().HasPendingInstalls() && App().GetScene().GetScenes().Read().Get().filePath.empty())
		(void)App().GetScene().SetGround(load.ground, progress);
}

// an environment the autoload or a pose names (SPEEDO_AUTOLOAD_ENVIRONMENT): a panorama, absolute or relative to the
// resource dir, or a uniform one (gfx::environment::UniformName's, none at 0) as it is
[[nodiscard]] std::string EnvironmentSource(std::string_view named, const std::filesystem::path& resourcePath)
{
	return gfx::environment::ParseUniform(named) ? std::string(named) : (resourcePath / named).string();
}

// the conditions of the model the autoload or a pose names, where it is one model file that has them (see
// windowedapplication::ReadModelConditions)
[[nodiscard]] std::optional<windowedapplication::ModelConditions> AutoLoadConditions(const char* model, const std::filesystem::path& resourcePath)
{
	if (model == nullptr || *model == '\0')
		return std::nullopt;
	auto paths = AutoLoadPaths(model, resourcePath);
	return paths.size() == 1 && mesh::IsModelFile(paths.front()) ? windowedapplication::ReadModelConditions(paths.front()) : std::nullopt;
}

} // namespace ui

namespace windowedapplication
{

// what the installed model's conditions set (see ui::ConditionsRecord), and the environment they loaded (as the scene
// keeps its path, see Scene::GetEnvironmentPath) with the one before it (empty: the physical sky), until another model is
// opened (UndoModelConditions). a research scene's conditions (a black environment, a manual exposure, PBR Neutral, solid
// transmission) stayed with whatever was opened after it: Sponza opened after veach-bidir was black (the user's report,
// 2026-11-24: "if the previous scene has an environment embedded ... the physical sky is not enabled and everything
// turns black")
struct ConditionsUndo
{
	std::vector<core::std_extra::move_only_function<void()>> restores;
	std::optional<std::string> environmentSet;
	std::string environmentBefore;
};
static std::mutex gConditionsUndoMutex;
static ConditionsUndo gConditionsUndo; // guarded by gConditionsUndoMutex
static std::mutex gEnvironmentAskedMutex;
static std::string gEnvironmentAsked; // guarded by gEnvironmentAskedMutex, see EnvironmentAsked

void LoadSceneEnvironment(const std::optional<std::string>& path, std::atomic_uint8_t& progress)
{
	{
		std::scoped_lock lock(gEnvironmentAskedMutex);
		gEnvironmentAsked = path.value_or(std::string());
	}
	App().GetScene().LoadEnvironment(path, progress);
}

std::string EnvironmentAsked()
{
	std::scoped_lock lock(gEnvironmentAskedMutex);
	return gEnvironmentAsked;
}

// keeps what a model's conditions set, in place of what an earlier one's did
static void KeepModelConditions(ConditionsUndo undo)
{
	std::scoped_lock lock(gConditionsUndoMutex);
	gConditionsUndo = std::move(undo);
}

void UndoModelConditions(std::atomic_uint8_t& progress)
{
	ConditionsUndo undo = [] { std::scoped_lock lock(gConditionsUndoMutex); return std::exchange(gConditionsUndo, {}); }();
	// (last first: a setting two variables set, as the exposure's mode, goes back to what it held before the first)
	for (auto& restore : undo.restores | std::views::reverse)
		restore();
	bool environment = undo.environmentSet && EnvironmentAsked() == *undo.environmentSet;
	if (!undo.restores.empty() || environment)
		std::println(
			"the last model's conditions put back: {} settings{}", undo.restores.size(),
			environment ? std::format(", the environment ({})", undo.environmentBefore.empty() ? "the physical sky" : undo.environmentBefore) : "");
	if (environment)
	{
		LoadSceneEnvironment(undo.environmentBefore.empty() ? std::nullopt : std::optional(undo.environmentBefore), progress);
		progress = 0;
	}
}

void ApplyModelConditions(const ModelConditions& conditions, std::atomic_uint8_t& progress)
{
	std::string list;
	for (const auto& [name, value] : conditions.variables)
		list += std::format(" {}={}", name, value);
	std::println("the model's conditions (its conversion.yaml, or its camera and water line):{}", list);
	// the variables set (not empty, see the autoload's lookup) keep theirs
	auto lookup = [&conditions](const char* name) -> const char*
	{
		const char* value = std::getenv(name);
		return value != nullptr && *value != '\0' ? nullptr : conditions.Get(name);
	};
	ui::ConditionsRecord record{.conditions = &conditions};
	ui::ApplyPoseSettings(App().GetScene().GetSettings(), lookup, false, &record);
	ConditionsUndo undo{.restores = std::move(record.restores)};
	if (const char* environment = lookup("SPEEDO_AUTOLOAD_ENVIRONMENT"))
	{
		undo.environmentBefore = EnvironmentAsked();
		undo.environmentSet = std::string(environment);
		LoadSceneEnvironment(std::string(environment), progress);
	}
	KeepModelConditions(std::move(undo));
}

// what the autoload's or a pasted pose's model's conditions set (see ui::ConditionsRecord: put back to the defaults, and
// the environment to the physical sky, as another model is opened), where it comes with them; environment: the
// environment it loads, environmentNamed what named it (the conditions' own where it is the same)
static void KeepPoseConditions(
	ui::ConditionsRecord& record, const std::optional<ModelConditions>& conditions, const std::optional<std::string>& environment, const char* environmentNamed)
{
	ConditionsUndo undo{.restores = std::move(record.restores)};
	if (const char* conditioned = conditions ? conditions->Get("SPEEDO_AUTOLOAD_ENVIRONMENT") : nullptr;
		conditioned != nullptr && environment && environmentNamed != nullptr && std::string_view(conditioned) == environmentNamed)
		undo.environmentSet = *environment;
	KeepModelConditions(std::move(undo));
}

// the unit chosen for the model about to be installed (see ChooseSceneUnit), until it is: outer none, no choice; inner
// none, automatic (the file's remembered unit forgotten, the guess taken)
static std::optional<std::optional<float>> gUnitChoice;
// the scene file the unit was last resolved for (see ResolveSceneUnit)
static std::string gUnitResolvedFor;

void ChooseSceneUnit(std::optional<float> metersPerUnit)
{
	gUnitChoice = metersPerUnit;
}

// has the scene's unit resolved again next frame, as the installed model's would be (View > Units > Automatic, once its
// file's remembered unit is forgotten)
static void ForgetSceneUnit()
{
	gUnitResolvedFor.clear();
}

// the scene's unit (Scene::Settings::metersPerUnit, View > Units) as a model installs, once per scene file: the unit
// chosen for it (ChooseSceneUnit: the file browser's as it opened, SPEEDO_UNITS at startup, a pasted pose's), remembered
// for the file; else the file's remembered unit (RememberedUnit); else what gfx::GuessUnit says: a gltf's meters, an obj's
// by its size, a set's meters. ui thread, every frame (PrepareDraw)
static void ResolveSceneUnit()
{
	auto& scene = App().GetScene();
	Scene::SceneState state = scene.GetScenes().Read().Get();
	if (state.filePath.empty() || state.filePath == gUnitResolvedFor)
		return;
	gUnitResolvedFor = state.filePath;
	std::optional<float> metersPerUnit;
	if (gUnitChoice)
	{
		metersPerUnit = *gUnitChoice;
		RememberUnit(state.filePath, metersPerUnit);
		gUnitChoice.reset();
	}
	else
		metersPerUnit = RememberedUnit(state.filePath);
	if (!metersPerUnit)
	{
		bool gltf = !state.filePaths.empty() && std::ranges::all_of(
													state.filePaths,
													[](const std::string& path)
													{
														auto extension = std::filesystem::path(path).extension().string();
														std::ranges::transform(extension, extension.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });
														return extension == ".gltf" || extension == ".glb";
													});
		bool set = state.filePaths.size() > 1 || !state.layout.empty();
		auto size = state.bounds.GetMax() - state.bounds.GetMin();
		float longest = std::max({size.x, size.y, size.z, 0.0F});
		metersPerUnit = gfx::MetersPerUnit(gfx::GuessUnit(gltf, set, longest));
	}
	scene.GetSettings().metersPerUnit.store(*metersPerUnit, std::memory_order_relaxed);
}

} // namespace windowedapplication

void WindowedApplication::InternalToggleCameraRecording()
{
	if (myViews->IsRecording())
	{
		myViews->StopRecording();
		return;
	}
	// named by when it started (UTC), so that each recording keeps its own
	auto userProfilePath = std::get<std::filesystem::path>(core::Application::Get()->GetEnv().variables["UserProfilePath"]);
	auto directory = userProfilePath / "camera-paths";
	std::error_code error;
	std::filesystem::create_directories(directory, error);
	if (error)
	{
		std::println(stderr, "Record Camera Path: couldn't create {}: {}", directory.string(), error.message());
		return;
	}
	auto file = directory / std::format("{:%Y%m%d-%H%M%S}.txt", std::chrono::floor<std::chrono::seconds>(std::chrono::system_clock::now()));
	std::println(stderr, "camera path recording to {}", file.string());
	myViews->RecordPath(std::move(file));
}

void WindowedApplication::InternalCopyScene()
{
	// the first view's camera (what SPEEDO_CAMERA places: the eye, and pitch and yaw in degrees, see Views::Place), the
	// model (and its scene and variant), the environment, the settings that aren't the defaults (see ui::ApplyPoseSettings)
	// and the window's size, as the variables px/cap.sh takes (see CLAUDE.md), which Paste Scene applies again
	auto camera = myViews->GetCamera(0);
	if (!camera)
		return;
	auto pose = [](const gfx::Camera& view)
	{
		const auto& desc = view.GetDesc();
		glm::vec3 eye = -desc.position;
		return std::format(
			"{:.4f},{:.4f},{:.4f},{:.3f},{:.3f}",
			static_cast<double>(eye.x),
			static_cast<double>(eye.y),
			static_cast<double>(eye.z),
			static_cast<double>(glm::degrees(desc.cameraRotation.x)),
			static_cast<double>(glm::degrees(desc.cameraRotation.y)));
	};
	auto& scene = windowedapplication::App().GetScene();
	auto& settings = scene.GetSettings();
	std::string text = std::format("SPEEDO_CAMERA={}", pose(*camera));
	// and split screen's grid and its other views' cameras (quoted: a shell takes ; between commands)
	if (auto grid = myViews->GetGrid(); grid.x * grid.y > 1)
	{
		std::string views;
		for (size_t viewIt = 1; viewIt < static_cast<size_t>(grid.x) * grid.y; viewIt++)
			if (auto view = myViews->GetCamera(viewIt))
				views += (views.empty() ? "" : ";") + pose(*view);
		text += std::format(" SPEEDO_LAYOUT={}x{} SPEEDO_CAMERA_VIEWS='{}'", grid.x, grid.y, views);
	}
	{
		auto scenes = scene.GetScenes().Read();
		// files' variants laid out: the files, each once, and which variants (see ui::ParseVariants: those of the files
		// with any, which a file without takes as its default materials once, see ui::LayOutVariants) and how where not one
		// behind the other
		if (const auto& state = scenes.Get(); !state.layout.empty() && state.layout.size() == state.filePaths.size())
		{
			std::string paths;
			std::vector<std::optional<uint32_t>> variants;
			for (size_t first = 0; first < state.filePaths.size();)
			{
				// a file's copies
				auto end = first + 1;
				while (end < state.filePaths.size() && state.filePaths[end] == state.filePaths[first])
					end++;
				paths += (paths.empty() ? "" : ";") + state.filePaths[first];
				std::span copies(state.layout.begin() + static_cast<ptrdiff_t>(first), state.layout.begin() + static_cast<ptrdiff_t>(end));
				if (std::ranges::any_of(copies, [](std::optional<uint32_t> variant) { return variant.has_value(); }))
					for (auto variant : copies)
						if (std::ranges::find(variants, variant) == variants.end())
							variants.push_back(variant);
				first = end;
			}
			text += std::format(" SPEEDO_AUTOLOAD_MODEL='{}' SPEEDO_AUTOLOAD_VARIANTS={}", paths, ui::VariantsText(variants));
			if (state.arrangement == ModelArrangement::kSideBySide)
				text += " SPEEDO_AUTOLOAD_ARRANGEMENT=side-by-side";
			else if (state.arrangement == ModelArrangement::kAsAuthored)
				text += " SPEEDO_AUTOLOAD_ARRANGEMENT=as-authored";
		}
		// a set's files, each (its name isn't one), and how they are arranged where not side by side
		else if (scenes.Get().filePaths.size() > 1)
		{
			std::string paths;
			for (const auto& path : scenes.Get().filePaths)
				paths += (paths.empty() ? "" : ";") + path;
			text += std::format(" SPEEDO_AUTOLOAD_MODEL='{}'", paths);
			if (scenes.Get().arrangement == ModelArrangement::kAsAuthored)
				text += " SPEEDO_AUTOLOAD_ARRANGEMENT=as-authored";
			else if (scenes.Get().arrangement == ModelArrangement::kBehindEachOther)
				text += " SPEEDO_AUTOLOAD_ARRANGEMENT=behind-each-other";
		}
		else if (!scenes.Get().filePath.empty())
			text += std::format(" SPEEDO_AUTOLOAD_MODEL='{}'", scenes.Get().filePath);
		if (scenes.Get().current != 0)
			text += std::format(" SPEEDO_AUTOLOAD_SCENE={}", scenes.Get().current);
		if (scenes.Get().variant)
			text += std::format(" SPEEDO_AUTOLOAD_VARIANT={}", *scenes.Get().variant);
	}
	// what it stands on (a model or none), where it isn't the default: the ocean or not (off by default, on for a model
	// made for the sea, as its conditions have it: see ReadModelConditions), the ground plane or not (on by default: the
	// plane the model open stands on where it isn't on the ocean, else the Ground plane's wish), and the plane's pattern
	{
		static const gfx::Scene::Settings kDefaults;
		auto [ground, filePath] = [&scene]
		{
			auto scenes = scene.GetScenes().Read();
			return std::pair(scenes.Get().ground, scenes.Get().filePath);
		}();
		bool modelOpen = !filePath.empty();
		bool ocean = ground == ModelGround::kOcean;
		bool plane = modelOpen && !ocean ? ground == ModelGround::kPlane : settings.groundPlane.load(std::memory_order_relaxed);
		if (ocean != (gfx::ocean::kDefaultOcean || (modelOpen && mesh::HasWaterLine(filePath))))
			text += std::format(" SPEEDO_OCEAN={}", ocean ? 1 : 0);
		if (plane != kDefaults.groundPlane.load(std::memory_order_relaxed))
			text += std::format(" SPEEDO_GROUND_PLANE={}", plane ? 1 : 0);
		if (auto pattern = settings.groundPattern.load(std::memory_order_relaxed);
			pattern != kDefaults.groundPattern.load(std::memory_order_relaxed) && pattern < gfx::kGroundPatternNames.size())
			text += std::format(" SPEEDO_GROUND_PATTERN={}", gfx::kGroundPatternNames[pattern]);
	}
	// what moves: which of the model's animations (where not its first) and where it has got to, which
	// SPEEDO_ANIMATION_TIME holds it at, paused: the frame as it is (the user's ask, 2026-11-18, to report what shows at
	// one moment of MovingInterior's). the time the pose is made with (a float), wrapped to the animation's length as
	// the pose wraps it (sceneanimation.cpp: fmod is exact), so that playing up to it from the start is short too
	{
		auto animation = scene.GetAnimation().Read();
		const auto& state = animation.Get();
		if (!state.names.empty() && !state.selected)
			text += " SPEEDO_ANIMATION=none";
		else if (state.selected && *state.selected < state.names.size())
		{
			if (*state.selected != 0)
				text += std::format(" SPEEDO_ANIMATION={}", *state.selected);
			auto time = std::max(static_cast<float>(state.time), 0.0F);
			if (float duration = *state.selected < state.durations.size() ? state.durations[*state.selected] : 0.0F; duration > 0.0F)
				time = std::fmod(time, duration);
			text += std::format(" SPEEDO_ANIMATION_TIME={}", time);
		}
	}
	{
		std::string environment = scene.GetEnvironmentPath().Read().Get();
		if (!environment.empty())
			text += std::format(" SPEEDO_AUTOLOAD_ENVIRONMENT='{}'", environment);
	}
	// the sky's sun: the time of day, and where and when, and how fast the time advances, where not the defaults
	if (scene.IsSkyInstalled())
	{
		text += std::format(" SPEEDO_TIME_OF_DAY={:.3f}", static_cast<double>(settings.timeOfDay.load(std::memory_order_relaxed)));
		if (float latitude = settings.latitude.load(std::memory_order_relaxed); latitude != gfx::environment::kSkyDefaultLatitude)
			text += std::format(" SPEEDO_LATITUDE={:.2f}", static_cast<double>(latitude));
		if (float day = settings.dayOfYear.load(std::memory_order_relaxed); day != gfx::environment::kSkyDefaultDayOfYear)
			text += std::format(" SPEEDO_DAY_OF_YEAR={:.0f}", static_cast<double>(day));
		text += std::format(" SPEEDO_YEAR={}", settings.year.load(std::memory_order_relaxed)); // always: the default is this year's
		if (!settings.advanceTime.load(std::memory_order_relaxed))
			text += " SPEEDO_TIME_SPEED=0";
		else if (float speed = settings.timeSpeed.load(std::memory_order_relaxed); speed != gfx::environment::kSkyDefaultTimeSpeed)
			text += std::format(" SPEEDO_TIME_SPEED={:.4g}", static_cast<double>(speed));
		if (float visibility = settings.visibility.load(std::memory_order_relaxed); visibility != gfx::environment::kSkyDefaultVisibility)
			text += std::format(" SPEEDO_VISIBILITY={:.4g}", static_cast<double>(visibility));
		if (!settings.aerialPerspective.load(std::memory_order_relaxed))
			text += " SPEEDO_AERIAL_PERSPECTIVE=0";
	}
	// the fog, with the physical sky lighting the scene (on by default) or without (off by default: see
	// Settings::fogWithoutSky), and the light shafts in the sky's air and the fog
	bool skyLighting = scene.IsSkyLighting();
	bool fogOn = skyLighting ? settings.fog.load(std::memory_order_relaxed) : settings.fogWithoutSky.load(std::memory_order_relaxed);
	if (skyLighting && !fogOn)
		text += " SPEEDO_FOG=0";
	if (!skyLighting && fogOn)
		text += " SPEEDO_FOG=1";
	if ((scene.IsSkyInstalled() || fogOn) && !settings.lightShafts.load(std::memory_order_relaxed))
		text += " SPEEDO_LIGHT_SHAFTS=0";
	if (fogOn)
	{
		if (float visibility = settings.fogVisibility.load(std::memory_order_relaxed); visibility != gfx::environment::kFogDefaultVisibility)
			text += std::format(" SPEEDO_FOG_VISIBILITY={:.4g}", static_cast<double>(visibility));
		if (float height = settings.fogHeight.load(std::memory_order_relaxed); height != gfx::environment::kFogDefaultHeight)
			text += std::format(" SPEEDO_FOG_HEIGHT={:.4g}", static_cast<double>(height));
		// (its quality's default is the rendering's quality's, 0 for it: written where it was set)
		if (auto quality = settings.fogQuality.load(std::memory_order_relaxed); quality != 0 && quality <= gfx::environment::kFogQualities.size())
			text += std::format(" SPEEDO_FOG_QUALITY={}", gfx::environment::kFogQualities[quality - 1].name);
		std::array<float, 3> albedo{};
		for (size_t channelIt = 0; channelIt < albedo.size(); channelIt++)
			albedo[channelIt] = settings.fogAlbedo[channelIt].load(std::memory_order_relaxed);
		if (std::ranges::any_of(albedo, [](float channel) { return channel != gfx::environment::kFogDefaultAlbedo; }))
			text += std::format(
				" SPEEDO_FOG_COLOR={:.3g},{:.3g},{:.3g}", static_cast<double>(albedo[0]), static_cast<double>(albedo[1]), static_cast<double>(albedo[2]));
		if (float anisotropy = settings.fogAnisotropy.load(std::memory_order_relaxed); anisotropy != gfx::environment::kFogDefaultAnisotropy)
			text += std::format(" SPEEDO_FOG_ANISOTROPY={:.3g}", static_cast<double>(anisotropy));
		// and its banks: off, or their settings where they are on (the default)
		if (!settings.fogBanks.load(std::memory_order_relaxed))
			text += " SPEEDO_FOG_BANKS=0";
		else
		{
			auto append = [&text](const char* name, float value, float defaultValue)
			{
				if (value != defaultValue)
					text += std::format(" {}={:.4g}", name, static_cast<double>(value));
			};
			append("SPEEDO_FOG_BANK_VISIBILITY", settings.fogBankVisibility.load(std::memory_order_relaxed), gfx::environment::kFogBankDefaultVisibility);
			append("SPEEDO_FOG_BANK_HEIGHT", settings.fogBankHeight.load(std::memory_order_relaxed), gfx::environment::kFogBankDefaultHeight);
			append("SPEEDO_FOG_BANK_COVERAGE", settings.fogBankCoverage.load(std::memory_order_relaxed), gfx::environment::kFogBankDefaultCoverage);
			append("SPEEDO_FOG_BANK_SIZE", settings.fogBankSize.load(std::memory_order_relaxed), gfx::environment::kFogBankDefaultSize);
		}
	}
	// the wind, which moves the clouds, the fog's banks and the waves, where it isn't the default
	if (float wind = settings.windSpeed.load(std::memory_order_relaxed); wind != gfx::environment::kDefaultWindSpeed)
		text += std::format(" SPEEDO_WIND={:.4g}", static_cast<double>(wind));
	if (float direction = settings.windDirection.load(std::memory_order_relaxed); direction != gfx::environment::kDefaultWindDirection)
		text += std::format(" SPEEDO_WIND_DIRECTION={:.4g}", static_cast<double>(direction));
	// the clouds: off, or their settings where they are on (the default)
	if (!settings.clouds.load(std::memory_order_relaxed))
		text += " SPEEDO_CLOUDS=0";
	else
	{
		auto append = [&text](const char* name, float value, float defaultValue)
		{
			if (value != defaultValue)
				text += std::format(" {}={:.4g}", name, static_cast<double>(value));
		};
		append("SPEEDO_CLOUD_COVERAGE", settings.cloudCoverage.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultCoverage);
		append("SPEEDO_CLOUD_BASE", settings.cloudBase.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultBase);
		append("SPEEDO_CLOUD_THICKNESS", settings.cloudThickness.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultThickness);
		append("SPEEDO_CLOUD_VISIBILITY", settings.cloudVisibility.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultVisibility);

		append("SPEEDO_CLOUD_FORMATION", settings.cloudFormation.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultFormation);
		append("SPEEDO_CLOUD_HEAP_SIZE", settings.cloudHeapSize.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultHeapSize);
		append("SPEEDO_CLOUD_HEAP_HEIGHT", settings.cloudHeapHeight.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultHeapHeight);
		append("SPEEDO_CLOUD_IRREGULARITY", settings.cloudIrregularity.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultIrregularity);
		append("SPEEDO_CLOUD_BILLOWS", settings.cloudBillows.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultBillows);
		append("SPEEDO_CLOUD_BILLOW_SIZE", settings.cloudBillowSize.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultBillowSize);
		append("SPEEDO_CLOUD_DETAIL", settings.cloudDetail.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultDetail);
		append("SPEEDO_CLOUD_SOFTNESS", settings.cloudSoftness.load(std::memory_order_relaxed), gfx::environment::kCloudDefaultSoftness);
		if (!settings.cloudShadows.load(std::memory_order_relaxed))
			text += " SPEEDO_CLOUD_SHADOWS=0";
		if (auto quality = settings.cloudQuality.load(std::memory_order_relaxed); quality != 0 && quality <= gfx::environment::kCloudQualities.size())
			text += std::format(" SPEEDO_CLOUD_QUALITY={}", gfx::environment::kCloudQualities[quality - 1].name);
	}
	// the ocean's waves, where the scene stands on the ocean
	if (scene.GetScenes().Read().Get().ground == ModelGround::kOcean)
	{
		auto append = [&text](const char* name, float value, float defaultValue)
		{
			if (value != defaultValue)
				text += std::format(" {}={:.4g}", name, static_cast<double>(value));
		};

		append("SPEEDO_OCEAN_FETCH", settings.oceanFetch.load(std::memory_order_relaxed), world::ocean::kDefaultFetch);
		append("SPEEDO_OCEAN_DEPTH", settings.oceanDepth.load(std::memory_order_relaxed), world::ocean::kDefaultDepth);
		append("SPEEDO_OCEAN_SEA_LEVEL", settings.oceanSeaLevel.load(std::memory_order_relaxed), gfx::ocean::kDefaultSeaLevel);
		append("SPEEDO_OCEAN_SWELL", settings.oceanSwellHeight.load(std::memory_order_relaxed), world::ocean::kDefaultSwellHeight);
		append("SPEEDO_OCEAN_SWELL_PERIOD", settings.oceanSwellPeriod.load(std::memory_order_relaxed), world::ocean::kDefaultSwellPeriod);
		append("SPEEDO_OCEAN_SWELL_DIRECTION", settings.oceanSwellDirection.load(std::memory_order_relaxed), world::ocean::kDefaultSwellDirection);
		append("SPEEDO_OCEAN_SWELL_SPREAD", settings.oceanSwellSpread.load(std::memory_order_relaxed), world::ocean::kDefaultSwellSpread);
		append("SPEEDO_OCEAN_CHOPPINESS", settings.oceanChoppiness.load(std::memory_order_relaxed), world::ocean::kDefaultChoppiness);
		append("SPEEDO_OCEAN_CHOP", settings.oceanChop.load(std::memory_order_relaxed), world::ocean::kDefaultChop);
		append("SPEEDO_OCEAN_FOAM", settings.oceanFoam.load(std::memory_order_relaxed), gfx::ocean::kDefaultFoam);
		append("SPEEDO_OCEAN_WHITECAP_SCALE", settings.oceanWhitecapScale.load(std::memory_order_relaxed), gfx::ocean::kDefaultWhitecapScale);
		append("SPEEDO_OCEAN_BREAK_LEAD", settings.oceanBreakLead.load(std::memory_order_relaxed), gfx::ocean::kDefaultBreakLead);
		append("SPEEDO_OCEAN_SPRAY", settings.oceanSpray.load(std::memory_order_relaxed), gfx::ocean::kDefaultSpray);
		append("SPEEDO_OCEAN_SPRAY_HEIGHT", settings.oceanSprayHeight.load(std::memory_order_relaxed), gfx::ocean::kDefaultSprayHeight);
		append("SPEEDO_OCEAN_FROTH", settings.oceanFroth.load(std::memory_order_relaxed), gfx::ocean::kDefaultFroth);
		append("SPEEDO_OCEAN_FROTH_SIZE", settings.oceanFrothSize.load(std::memory_order_relaxed), gfx::ocean::kDefaultFrothSize);
		append("SPEEDO_OCEAN_SPRAY_DISTANCE", settings.oceanSprayDistance.load(std::memory_order_relaxed), gfx::ocean::kDefaultSprayDistance);
		append("SPEEDO_OCEAN_FOAM_TRAILS", settings.oceanFoamTrails.load(std::memory_order_relaxed), gfx::ocean::kDefaultFoamTrails);
		append("SPEEDO_OCEAN_FOAM_TRAIL_BLUR", settings.oceanFoamTrailBlur.load(std::memory_order_relaxed), gfx::ocean::kDefaultFoamTrailBlur);
		append("SPEEDO_OCEAN_FOAM_TRAIL_CURL", settings.oceanFoamTrailCurl.load(std::memory_order_relaxed), gfx::ocean::kDefaultFoamTrailCurl);
		append(
			"SPEEDO_OCEAN_FOAM_TRAIL_STREAKS",
			settings.oceanFoamTrailStreaks.load(std::memory_order_relaxed),
			gfx::ocean::kDefaultFoamTrailStreaks);
		if (auto water = settings.oceanWater.load(std::memory_order_relaxed); water != gfx::ocean::kDefaultWater && water < gfx::ocean::kWaterTypes.size())
			text += std::format(" SPEEDO_OCEAN_WATER={}", gfx::ocean::kWaterTypes[water].name);
		if (settings.oceanCausticsAbove.load(std::memory_order_relaxed))
			text += " SPEEDO_OCEAN_CAUSTICS_ABOVE=1";
		// (its quality's default is the rendering's quality's, 0 for it: written where it was set)
		if (auto quality = settings.oceanLightQuality.load(std::memory_order_relaxed); quality != 0 && quality <= gfx::ocean::kLightQualities.size())
			text += std::format(" SPEEDO_OCEAN_LIGHT_QUALITY={}", gfx::ocean::kLightQualities[quality - 1].name);
	}
	// the scene's moment: its time, to the millisecond, always (the sea's waves', and how far the wind has carried the
	// fog's banks and the clouds), and what else of it the time doesn't tell (see gfx::Scene::Moment): the wind's shift
	// where it changed, and where the moving bodies are
	{
		text += std::format(" SPEEDO_OCEAN_TIME={:.3f}", scene.GetOceanTime());
		auto moment = scene.GetMoment();
		if (moment.windShift != glm::dvec2(0.0))
			text += std::format(" SPEEDO_WIND_SHIFT={:.3f},{:.3f}", moment.windShift.x, moment.windShift.y);
		std::string bodies;
		for (const auto& body : moment.bodies)
			bodies += std::format(
				"{}{}:{:.4f},{:.4f},{:.4f},{:.6f},{:.6f},{:.6f},{:.6f}",
				bodies.empty() ? "" : "/",
				body.node,
				static_cast<double>(body.position.x),
				static_cast<double>(body.position.y),
				static_cast<double>(body.position.z),
				static_cast<double>(body.rotation.x),
				static_cast<double>(body.rotation.y),
				static_cast<double>(body.rotation.z),
				static_cast<double>(body.rotation.w));
		if (!bodies.empty())
			text += std::format(" SPEEDO_BODIES={}", bodies);
	}
	// the scene's unit (View > Units): by name where it is one of the units', else the custom meters per unit
	if (float metersPerUnit = settings.metersPerUnit.load(std::memory_order_relaxed); metersPerUnit != 1.0F)
	{
		if (auto unit = gfx::UnitOf(metersPerUnit))
			text += std::format(" SPEEDO_UNITS={}", gfx::UnitSymbol(*unit));
		else
			text += std::format(" SPEEDO_METERS_PER_UNIT={:.6g}", static_cast<double>(metersPerUnit));
	}
	float intensity = settings.environmentIntensity.load(std::memory_order_relaxed);
	if (intensity != 1.0F)
		text += std::format(" SPEEDO_ENVIRONMENT_INTENSITY={:.3f}", static_cast<double>(intensity));
	if (settings.skyWithModelLights.load(std::memory_order_relaxed))
		text += " SPEEDO_SKY_WITH_MODEL_LIGHTS=1";
	float rotation = settings.environmentRotationDegrees.load(std::memory_order_relaxed);
	if (rotation != 0.0F)
		text += std::format(" SPEEDO_ENVIRONMENT_ROTATION={:.2f}", static_cast<double>(rotation));
	// a view's camera as the variables that reproduce it (see ui::ApplyPoseSettings, ui::ApplyCameraVariables), each in the
	// same order: its name (SPEEDO_<name> sets every view, SPEEDO_VIEW<n>_<name> one), its value, whether that is the
	// default, and whether it matters for the view: the exposure's mode, what is set in it (all three in manual, the
	// pinned one in a priority mode) and the compensation; the sensor, the lens and, with a prime, its glare, focus, motion
	// blur and grain, or with the pinhole its focal length (see Views::GetFocalLength; the default 75 degree field of view's
	// 15.6 mm on full frame: a prime's focal length is its own)
	struct CameraVariable
	{
		std::string_view name;
		std::string value;
		bool isDefault = true;
		bool matters = true;
	};
	auto cameraVariables = [this, &settings](size_t view)
	{
		const auto& camera = settings.cameras[view];
		const gfx::camera::Exposure kDefault{};
		auto mode = static_cast<gfx::camera::ExposureMode>(camera.exposureMode.load(std::memory_order_relaxed));
		bool manual = mode == gfx::camera::ExposureMode::kManual;
		float aperture = camera.aperture.load(std::memory_order_relaxed);
		float shutter = camera.shutter.load(std::memory_order_relaxed);
		float iso = camera.iso.load(std::memory_order_relaxed);
		float stops = camera.exposureStops.load(std::memory_order_relaxed);
		auto sensor = ui::SensorOfHeight(myViews->GetSensorHeight(view));
		const auto& lenses = gfx::lens::Lenses();
		auto lensIndex = camera.lens.load(std::memory_order_relaxed);
		bool known = lensIndex < lenses.size();
		bool prime = known && !gfx::lens::IsPinhole(lenses[lensIndex]);
		auto focusMode = static_cast<gfx::FocusMode>(camera.focusMode.load(std::memory_order_relaxed));
		auto onOff = [](bool on) { return std::string(on ? "1" : "0"); };
		return std::vector<CameraVariable>{
			{.name = "EXPOSURE_MODE", .value = std::string(gfx::camera::ExposureModeName(mode)), .isDefault = mode == gfx::camera::ExposureMode::kProgram},
			{.name = "APERTURE",
			 .value = std::format("{:.3g}", static_cast<double>(aperture)),
			 .isDefault = aperture == kDefault.aperture,
			 .matters = manual || mode == gfx::camera::ExposureMode::kAperturePriority},
			{.name = "SHUTTER",
			 .value = shutter < 1.0F ? std::format("1/{:.0f}", 1.0 / static_cast<double>(shutter)) : std::format("{:.4g}", static_cast<double>(shutter)),
			 .isDefault = shutter == kDefault.shutter,
			 .matters = manual || mode == gfx::camera::ExposureMode::kShutterPriority},
			{.name = "ISO", .value = std::format("{:.0f}", static_cast<double>(iso)), .isDefault = iso == kDefault.iso, .matters = manual},
			{.name = "EXPOSURE", .value = std::format("{:.2f}", static_cast<double>(stops)), .isDefault = stops == 0.0F},
			{.name = "SENSOR",
			 .value = sensor ? std::string(gfx::camera::SensorKey(*sensor)) : std::string(),
			 .isDefault = sensor == gfx::camera::Sensor::kFullFrame,
			 .matters = sensor.has_value()},
			{.name = "LENS", .value = known ? lenses[lensIndex].key : std::string(), .isDefault = lensIndex == gfx::lens::DefaultLens(), .matters = known},
			{.name = "LENS_GLARE", .value = onOff(camera.lensGlare.load(std::memory_order_relaxed)), .isDefault = camera.lensGlare.load(std::memory_order_relaxed), .matters = known},
			{.name = "FOCUS",
			 .value = focusMode == gfx::FocusMode::kManual ? std::format("{:.4g}", static_cast<double>(camera.focusDistance.load(std::memory_order_relaxed)))
														   : std::string(gfx::FocusModeName(focusMode)),
			 .isDefault = focusMode == gfx::FocusMode::kSpot,
			 .matters = prime},
			{.name = "FOCUS_CONTINUOUS",
			 .value = onOff(camera.focusContinuous.load(std::memory_order_relaxed)),
			 .isDefault = camera.focusContinuous.load(std::memory_order_relaxed),
			 .matters = prime},
			{.name = "MOTION_BLUR", .value = onOff(camera.motionBlur.load(std::memory_order_relaxed)), .isDefault = camera.motionBlur.load(std::memory_order_relaxed), .matters = prime},
			{.name = "GRAIN", .value = onOff(camera.grain.load(std::memory_order_relaxed)), .isDefault = camera.grain.load(std::memory_order_relaxed), .matters = prime},
			{.name = "FOCAL_LENGTH",
			 .value = std::format("{:.4g}", static_cast<double>(myViews->GetFocalLength(view))),
			 .isDefault = std::abs(myViews->GetFieldOfView(view) - CameraCreateDesc{}.fovY) <= 1e-4F,
			 .matters = !prime},
		};
	};
	// the first view's, for every view, where it isn't the default (manual exposure as SPEEDO_AUTO_EXPOSURE=0, as before
	// the camera)
	auto firstCamera = cameraVariables(0);
	for (const auto& variable : firstCamera)
		if (variable.matters && !variable.isDefault)
			text += variable.name == "EXPOSURE_MODE" && variable.value == gfx::camera::ExposureModeName(gfx::camera::ExposureMode::kManual)
						? std::string(" SPEEDO_AUTO_EXPOSURE=0")
						: std::format(" SPEEDO_{}={}", variable.name, variable.value);
	// and each other view's where it differs from what those set it to (the first view's, or the default where they leave
	// it out), as SPEEDO_VIEW<n>_<name>
	for (size_t viewIt = 1; viewIt < myViews->GetViewports().size(); viewIt++)
	{
		auto viewCamera = cameraVariables(viewIt);
		for (size_t variableIt = 0; variableIt < viewCamera.size(); variableIt++)
		{
			const auto& variable = viewCamera[variableIt];
			const auto& first = firstCamera[variableIt];
			bool set = first.matters && !first.isDefault;
			if (variable.matters && (set ? variable.value != first.value : !variable.isDefault))
				text += std::format(" {}={}", ui::ViewVariable(std::format("SPEEDO_{}", variable.name), viewIt), variable.value);
		}
	}
	if (uint32_t tonemapper = settings.tonemapper.load(std::memory_order_relaxed); tonemapper != SHADER_TYPES_TONEMAPPER_PBR_NEUTRAL)
		for (auto [name, value] : ui::kTonemappers)
			if (value == tonemapper)
				text += std::format(" SPEEDO_TONEMAPPER={}", name);
	if (!settings.shadows.load(std::memory_order_relaxed))
		text += " SPEEDO_SHADOWS=0";
	if (!settings.tracedShadows.load(std::memory_order_relaxed))
		text += " SPEEDO_TRACED_SHADOWS=0";
	else if (settings.tracedShadowsEverywhere.load(std::memory_order_relaxed))
		text += " SPEEDO_TRACED_SHADOWS=all";
	if (!settings.tracedReflections.load(std::memory_order_relaxed))
		text += " SPEEDO_TRACED_REFLECTIONS=0";
	if (!settings.tracedRefractions.load(std::memory_order_relaxed))
		text += " SPEEDO_TRACED_REFRACTIONS=0";
	if (!settings.caustics.load(std::memory_order_relaxed))
		text += " SPEEDO_CAUSTICS=0";
	if (auto bounces = settings.reflectionMetalBounceCount.load(std::memory_order_relaxed); bounces != gfx::Scene::Settings::kDefaultReflectionMetalBounceCount)
		text += std::format(" SPEEDO_REFLECTION_METAL_BOUNCE_COUNT={}", bounces);
	if (auto bounces = settings.refractionMetalBounceCount.load(std::memory_order_relaxed); bounces != gfx::Scene::Settings::kDefaultRefractionMetalBounceCount)
		text += std::format(" SPEEDO_REFRACTION_METAL_BOUNCE_COUNT={}", bounces);
	if (settings.glassReflections.load(std::memory_order_relaxed))
		text += " SPEEDO_GLASS_REFLECTIONS=1";
	// (those whose default goes by the device, -1 or 0 for it: written where they were set, on or off)
	if (auto stride = settings.reflectionStride.load(std::memory_order_relaxed); stride != 0)
		text += std::format(" SPEEDO_REFLECTION_STRIDE={}", stride);
	if (auto traced = settings.fragmentReflections.load(std::memory_order_relaxed); traced >= 0)
		text += std::format(" SPEEDO_FRAGMENT_REFLECTIONS={}", traced);
	if (settings.solidTransmission.load(std::memory_order_relaxed))
		text += " SPEEDO_SOLID_TRANSMISSION=1";
	if (auto count = settings.glassSurfaceCount.load(std::memory_order_relaxed); count != 0)
		text += std::format(" SPEEDO_GLASS_SURFACE_COUNT={}", count);
	if (!settings.indirectLighting.load(std::memory_order_relaxed))
		text += " SPEEDO_GI=0";
	if (!settings.traceTriangles.load(std::memory_order_relaxed))
		text += " SPEEDO_GI_TRACE=voxels";
	if (!settings.giSurfaceCache.load(std::memory_order_relaxed))
		text += " SPEEDO_GI_CACHE=0";
	if (settings.giWorldGrid.load(std::memory_order_relaxed))
		text += " SPEEDO_GI_WORLD=1";
	// (its quality's default is the rendering's quality's, 0 for it, and the warm-up's rays, the final gather's stride
	// and the resolution go by it, 0 for it: written where they were set)
	if (auto quality = settings.giQuality.load(std::memory_order_relaxed); quality != 0 && quality <= gfx::gi::kQualities.size())
		text += std::format(" SPEEDO_GI_QUALITY={}", gfx::gi::kQualities[quality - 1].name);
	if (uint32_t rays = settings.giCacheWarmRayCount.load(std::memory_order_relaxed); rays != 0)
		text += std::format(" SPEEDO_GI_CACHE_WARM_RAYS={}", rays);
	if (!settings.giNearField.load(std::memory_order_relaxed))
		text += " SPEEDO_GI_NEAR=0";
	if (!settings.giNearTemporal.load(std::memory_order_relaxed))
		text += " SPEEDO_GI_NEAR_TEMPORAL=0";
	if (!settings.emissiveLights.load(std::memory_order_relaxed))
		text += " SPEEDO_EMISSIVE_LIGHTS=0";
	if (float contact = settings.giNearContact.load(std::memory_order_relaxed); contact != gfx::gi::kDefaultNearContact)
		text += std::format(" SPEEDO_GI_NEAR_CONTACT={:.2f}", static_cast<double>(contact));
	if (uint32_t stride = settings.giNearStride.load(std::memory_order_relaxed); stride != gfx::gi::kDefaultNearStride)
		text += std::format(" SPEEDO_GI_NEAR_STRIDE={}", stride);
	if (!settings.giGather.load(std::memory_order_relaxed))
		text += " SPEEDO_GI_GATHER=0";
	if (uint32_t stride = settings.giGatherStride.load(std::memory_order_relaxed); stride != 0)
		text += std::format(" SPEEDO_GI_GATHER_STRIDE={}", stride);
	// (the rendering's quality's default goes by the device, 0 for it, and the upscaling's by the quality: written where
	// they were set)
	if (auto quality = settings.quality.load(std::memory_order_relaxed); quality != 0 && quality <= gfx::quality::kLevels.size())
		text += std::format(" SPEEDO_QUALITY={}", gfx::quality::kLevels[quality - 1].name);
	if (auto upscaling = settings.upscaling.load(std::memory_order_relaxed); upscaling != gfx::Upscaling::kByQuality)
		text += std::format(" SPEEDO_UPSCALING={}", gfx::UpscalingName(upscaling));
	if (auto resolution = settings.giResolution.load(std::memory_order_relaxed); resolution != 0)
		text += std::format(" SPEEDO_GI_RESOLUTION={}", resolution);
	if (const auto* debugView = ui::FindDebugView(settings.debugView.load(std::memory_order_relaxed)))
		text += std::format(" SPEEDO_DEBUG_VIEW={}", debugView->key);
	if (!GetWindows().empty())
	{
		const auto& state = GetWindows().front().GetState();
		text += std::format(
			" # window {}x{}",
			static_cast<uint32_t>(static_cast<float>(state.width) * state.xscale),
			static_cast<uint32_t>(static_cast<float>(state.height) * state.yscale));
	}
	std::println("{}", text);
	// the clipboard is the window system's: on the main thread
	mainCalls.enqueue([text] { ImGui::SetClipboardText(text.c_str()); });
}

void WindowedApplication::InternalPasteScene()
{
	// the clipboard is the window system's: read on the main thread, and applied by the next PrepareDraw
	mainCalls.enqueue(
		[]
		{
			const char* text = ImGui::GetClipboardText();
			std::scoped_lock lock(ui::gPastedPoseMutex);
			ui::gPastedPose = std::string(text != nullptr ? text : "");
		});
}

void WindowedApplication::PrepareDraw()
{
	ZoneScopedN("WindowedApplication::PrepareDraw");

	using namespace windowedapplication;
	using namespace ImGui;

	auto& rhi = GetRHI();
	auto& device = rhi.GetPrimaryDevice();

	myImGui->BeginFrame();

	// frame/tick rate overlay in the top right corner, below the menu bar
	if (gShowFps)
	{
		constexpr float kFpsOverlayPadding = 10.0F;
		constexpr float kFpsOverlayBgAlpha = 0.35F;
		const auto* viewport = GetMainViewport();
		SetNextWindowPos(
			ImVec2(viewport->WorkPos.x + viewport->WorkSize.x - kFpsOverlayPadding, viewport->WorkPos.y + kFpsOverlayPadding),
			ImGuiCond_Always,
			ImVec2(1.0F, 0.0F));
		SetNextWindowBgAlpha(kFpsOverlayBgAlpha);
		if (Begin(
				"Rates",
				nullptr,
				ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings |
					ImGuiWindowFlags_NoFocusOnAppearing | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoInputs))
		{
			if (gShowFps)
			{
				float fps = gFramesPerSecond.load(std::memory_order_relaxed);
				Text("%.0f FPS (%.2f ms)", fps, fps > 0.0F ? 1000.0F / fps : 0.0F);
			}
		}
		End();
	}

	// the debug view shown (View > Debug View), in the bottom left corner (the Statistics window opens in the top left): its
	// name and what its colors mean
	if (const auto* debugView = ui::FindDebugView(App().GetScene().GetSettings().debugView.load(std::memory_order_relaxed)))
	{
		constexpr float kOverlayPadding = 10.0F;
		constexpr float kOverlayBgAlpha = 0.35F;
		constexpr float kOverlayWrapWidth = 360.0F;
		const auto* viewport = GetMainViewport();
		SetNextWindowPos(
			ImVec2(viewport->WorkPos.x + kOverlayPadding, viewport->WorkPos.y + viewport->WorkSize.y - kOverlayPadding),
			ImGuiCond_Always,
			ImVec2(0.0F, 1.0F));
		SetNextWindowBgAlpha(kOverlayBgAlpha);
		if (Begin(
				"Debug view",
				nullptr,
				ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings |
					ImGuiWindowFlags_NoFocusOnAppearing | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoInputs))
		{
			Text("Debug view: %s", debugView->name);
			PushTextWrapPos(kOverlayWrapWidth);
			TextDisabled("%s", debugView->description);
			PopTextWrapPos();
			if (debugView->view >= SHADER_TYPES_DEBUG_VIEW_GI_FIRST && debugView->view < SHADER_TYPES_DEBUG_VIEW_GI_END &&
				!App().GetScene().GetSettings().indirectLighting.load(std::memory_order_relaxed))
				TextColored(ImVec4(1.0F, 0.6F, 0.2F, 1.0F), "Indirect lighting is off (View > Rendering Features > Global Illumination... > Indirect Lighting)");
			TextDisabled(SHORTCUT_LABEL("0") " to go back to the light, " SHORTCUT_LABEL("[") " and " SHORTCUT_LABEL("]") " to step");
		}
		End();
	}

	// the move speed for a moment after it changes (with the mouse wheel, or a newly framed model), at the bottom
	{
		using namespace std::chrono_literals;
		static float gShownMoveSpeed = myViews->GetMoveSpeed();
		static auto gMoveSpeedChanged = std::chrono::steady_clock::time_point{};
		auto now = std::chrono::steady_clock::now();
		if (auto moveSpeed = myViews->GetMoveSpeed(); moveSpeed != gShownMoveSpeed)
		{
			gShownMoveSpeed = moveSpeed;
			gMoveSpeedChanged = now;
		}
		if (now - gMoveSpeedChanged < 1500ms)
		{
			constexpr float kOverlayPadding = 10.0F;
			constexpr float kOverlayBgAlpha = 0.35F;
			const auto* viewport = GetMainViewport();
			SetNextWindowPos(
				ImVec2(viewport->WorkPos.x + (0.5F * viewport->WorkSize.x), viewport->WorkPos.y + viewport->WorkSize.y - kOverlayPadding),
				ImGuiCond_Always,
				ImVec2(0.5F, 1.0F));
			SetNextWindowBgAlpha(kOverlayBgAlpha);
			if (Begin(
					"Move speed",
					nullptr,
					ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings |
						ImGuiWindowFlags_NoFocusOnAppearing | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoInputs))
			{
				// in the scene's unit (View > Units), a custom one's "units"
				auto unit = gfx::UnitOf(App().GetScene().GetSettings().metersPerUnit.load(std::memory_order_relaxed));
				Text("Move speed: %.3g %s/s", gShownMoveSpeed, unit ? gfx::UnitSymbol(*unit).data() : "units");
			}
			End();
		}
	}

	// what a view's capture saved (see gViewCaptureNote), a few seconds, at the window's bottom
	{
		using namespace std::chrono_literals;
		std::string note;
		{
			std::scoped_lock lock(gViewCaptureNoteMutex);
			if (!gViewCaptureNote.empty() && std::chrono::steady_clock::now() - gViewCaptureNoteTime < 4s)
				note = gViewCaptureNote;
		}
		if (!note.empty())
		{
			constexpr float kOverlayPadding = 10.0F;
			constexpr float kOverlayBgAlpha = 0.35F;
			const auto* viewport = GetMainViewport();
			SetNextWindowPos(
				ImVec2(viewport->WorkPos.x + (0.5F * viewport->WorkSize.x), viewport->WorkPos.y + viewport->WorkSize.y - kOverlayPadding),
				ImGuiCond_Always,
				ImVec2(0.5F, 1.0F));
			SetNextWindowBgAlpha(kOverlayBgAlpha);
			if (Begin(
					"View capture",
					nullptr,
					ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoSavedSettings |
						ImGuiWindowFlags_NoFocusOnAppearing | ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoInputs))
				TextUnformatted(note.c_str());
			End();
		}
	}

	// one row per load in progress, after the shaders' compile until the scene is made from them (Scene::Prepare: a first
	// launch's compile takes tens of seconds, the loads queued meanwhile wait for it)
	bool compilingShaders = myScene && !myScene->IsReady();
	// once ready, the graphics pipelines its passes wait for (a first launch's, cold, take seconds each)
	auto [graphicsCreated, graphicsCount] = myScene ? myScene->GetGraphicsPipelineProgress() : std::pair<uint32_t, uint32_t>{0, 0};
	bool creatingPipelines = graphicsCreated < graphicsCount;
	// and a shader reload (a checkout's, see Scene::WatchShaders): compiling, then for a moment how long it took
	using ReloadState = Scene::ShaderReloadStatus::State;
	auto reload = myScene ? myScene->GetShaderReloadStatus() : Scene::ShaderReloadStatus{};
	auto reloadSeconds = std::chrono::duration<float>(std::chrono::steady_clock::now() - reload.time).count();
	constexpr float kReloadedShownSeconds = 3.0F;
	bool reloading = reload.state == ReloadState::kCompiling;
	bool reloaded = reload.state == ReloadState::kReloaded && reloadSeconds < kReloadedShownSeconds;
	if (bool loading = (compilingShaders || creatingPipelines || reloading || reloaded || !gLoads.Empty()) &&
				 Begin(
					 "Loading",
					 &loading,
					 ImGuiWindowFlags_NoCollapse | ImGuiWindowFlags_NoDecoration |
						 ImGuiWindowFlags_NoInputs | ImGuiWindowFlags_NoSavedSettings |
						 ImGuiWindowFlags_AlwaysAutoResize |
						 // appearing, it would take the focus (the browser's, whose previews load through here)
						 ImGuiWindowFlags_NoFocusOnAppearing | ImGuiWindowFlags_NoNav))
	{
		constexpr uint8_t kProgressMax = 255;
		constexpr float kProgressBarWidth = 160.0F;
		// the shaders' compile, then the pipelines' creation (the driver's compile: a first launch's take minutes on
		// KosmicKrisp, see Scene::GetPipelineProgress)
		if (compilingShaders)
		{
			if (auto [created, count] = myScene->GetPipelineProgress(); count > 0)
			{
				auto overlay = std::format("{} of {}", created, count);
				ProgressBar(static_cast<float>(created) / static_cast<float>(count), ImVec2(kProgressBarWidth, 0), overlay.c_str());
				SameLine();
				TextUnformatted("Creating pipelines");
			}
			else
			{
				ProgressBar(myScene->GetShaderProgress(), ImVec2(kProgressBarWidth, 0));
				SameLine();
				TextUnformatted("Compiling shaders");
			}
		}
		else if (creatingPipelines)
		{
			auto overlay = std::format("{} of {}", graphicsCreated, graphicsCount);
			ProgressBar(static_cast<float>(graphicsCreated) / static_cast<float>(graphicsCount), ImVec2(kProgressBarWidth, 0), overlay.c_str());
			SameLine();
			TextUnformatted("Creating pipelines");
		}
		if (reloading)
		{
			// (slang says nothing of a compile's progress: the bar moves to show it is running)
			ProgressBar(-1.0F * static_cast<float>(GetTime()), ImVec2(kProgressBarWidth, 0), "");
			SameLine();
			Text("Reloading shaders (%.0f s)", reloadSeconds);
		}
		else if (reloaded)
			Text("Shaders reloaded %s", reload.message.c_str());
		gLoads.ForEach([](const core::LoadQueue::Load& load)
		{
			ProgressBar((1.F / kProgressMax) * static_cast<float>(load.progress), ImVec2(kProgressBarWidth, 0));
			SameLine();
			TextUnformatted(load.name.c_str());
		});
		End();
	}

	// a shader reload that failed (the compiler's diagnostics) or was refused (its resources changed: a restart loads
	// them), in a window until closed or the next reload starts: in the output alone, a windowed client's user didn't
	// see why an edit wasn't taken
	if (reload.state == ReloadState::kFailed || reload.state == ReloadState::kNeedsRestart)
	{
		static uint64_t gClosedReload = 0; // the reload whose window was closed
		if (gClosedReload != reload.generation)
		{
			bool open = true;
			const auto* viewport = GetMainViewport();
			SetNextWindowPos(ImVec2(viewport->WorkPos.x + (0.5F * viewport->WorkSize.x), viewport->WorkPos.y + (0.5F * viewport->WorkSize.y)), ImGuiCond_Appearing, ImVec2(0.5F, 0.5F));
			SetNextWindowSize(ImVec2(0.6F * viewport->WorkSize.x, 0.4F * viewport->WorkSize.y), ImGuiCond_Appearing);
			if (Begin("Shader Reload", &open, ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoFocusOnAppearing))
			{
				constexpr ImVec4 kFailureColor{1.0F, 0.45F, 0.4F, 1.0F};
				if (reload.state == ReloadState::kFailed)
				{
					TextColored(kFailureColor, "The shaders failed to compile; the ones running are kept. Fix the error and save to reload.");
					if (Button("Copy"))
						mainCalls.enqueue([text = reload.message] { ImGui::SetClipboardText(text.c_str()); });
					Separator();
					if (BeginChild("Diagnostics", ImVec2(0, 0), ImGuiChildFlags_None, ImGuiWindowFlags_HorizontalScrollbar))
						TextUnformatted(reload.message.c_str(), reload.message.c_str() + reload.message.size());
					EndChild();
				}
				else
					TextColored(kFailureColor, "Shader reload: %s.", reload.message.c_str());
			}
			End();
			if (!open)
				gClosedReload = reload.generation;
		}
	}

	static float gMenuBarHeight = 0.0F; // in imgui's coordinates, as the menu bar drew last frame
	// the ui fades out when it isn't in use: when the mouse isn't over the menu bar and no other window, menu or popup is
	// up, after a moment, and back in when it is (or one comes up, from a shortcut, a load's choice, ...). the overlays
	// above stay as they are. the windows are last frame's, the menu bar's height too
	{
		constexpr float kFadeInSeconds = 0.15F;
		constexpr float kFadeOutSeconds = 0.5F;
		constexpr float kHoldSeconds = 1.0F; // in use this recently counts as in use
		static float gFade = 1.0F; // 0: faded out, 1: shown
		static float gIdleSeconds = 0.0F;
		const auto& io = GetIO();
		bool overMenuBar = IsMousePosValid() && io.MousePos.y >= 0.0F && io.MousePos.y < gMenuBarHeight;
		bool inUse = overMenuBar || myImGui->ShowedFadingWindows() || IsAnyItemActive();
		gIdleSeconds = inUse ? 0.0F : gIdleSeconds + io.DeltaTime;
		gFade = gIdleSeconds < kHoldSeconds ? std::min(gFade + (io.DeltaTime / kFadeInSeconds), 1.0F)
											: std::max(gFade - (io.DeltaTime / kFadeOutSeconds), 0.0F);
		myImGui->Fade(gFade * gFade * (3.0F - (2.0F * gFade))); // eased
	}

	// View > Statistics (SPEEDO_SHOW_STATISTICS=1 at startup), in the builds that profile (debug and profile): the pass
	// timings (the frame graph's, written in those builds only), submits and transient memory, and in debug the vulkan
	// objects (tracked by validation builds only, and by the Vulkan backend alone)
#if (SPEEDO_PROFILING_LEVEL > 0)
	static bool gShowStatistics = []
	{
		const char* show = std::getenv("SPEEDO_SHOW_STATISTICS");
		return show != nullptr && std::string_view(show) == "1";
	}();
	{
		if (gShowStatistics)
		{
			if (Begin("Statistics", &gShowStatistics, ImGuiWindowFlags_AlwaysAutoResize))
			{
				CloseOnEscape(gShowStatistics);
				// the frame rate's overlay (on by default), switched here rather than in View (the user's ask, 2026-11-18)
				SmallCheckbox("Show FPS", &gShowFps);
				SetItemTooltip("The frame rate, in the top right corner.");
#if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
				if constexpr (gfx::kGraphicsApi == kVk)
					if (CollapsingHeader("Vulkan Objects"))
						for (const auto& [name, count] : GetObjectCounts<kVk>())
							Text("%.*s: %u", static_cast<int>(name.size()), name.data(), count);
#endif

				// gpu submits per frame, averaged over half a second as the frame rate is (see Draw)
				Text("Queue Submits: %.1f/frame", gSubmitsPerFrame.load(std::memory_order_relaxed));
				Text("Submit Batches: %.1f/frame", gSubmitBatchesPerFrame.load(std::memory_order_relaxed));
				// the task pool (core::GetTaskPoolStatistics): tasks allocated now, the most at once, what its chunks hold
				auto taskPool = core::GetTaskPoolStatistics();
				Text("Tasks: %zu (peak %zu, of %zu)", taskPool.used, taskPool.peak, taskPool.capacity);

				// the frame graph's passes, on the gpu (see GpuProfiler::Collect): only where the backend writes their timestamps
				// (KosmicKrisp: at the beginning and end of its own command encoders). in two columns of passes, which keeps
				// the window short enough for the sections below
				if (myScene && myScene->IsReady() && CollapsingHeader("GPU Passes", ImGuiTreeNodeFlags_DefaultOpen) &&
					BeginTable("GPU Passes", 4, ImGuiTableFlags_SizingFixedFit | ImGuiTableFlags_BordersInnerV))
				{
					auto timings = myScene->GetRenderer().GetPassTimings();
					size_t rowCount = (timings.size() + 1) / 2;
					for (size_t rowIt = 0; rowIt < rowCount; rowIt++)
					{
						TableNextRow();
						for (size_t index : {rowIt, rowIt + rowCount})
						{
							TableNextColumn();
							if (index < timings.size())
								TextUnformatted(timings[index].first.c_str());
							TableNextColumn();
							if (index < timings.size())
								Text("%.3f ms", timings[index].second);
						}
					}
					EndTable();
				}

				// what the frame draws and how the culling did (the cpu's plan for the last frame recorded; the gpu's decisions
				// of the last frame it finished, a frame or two behind), the lights and the indirect lighting
				if (myScene && myScene->IsReady())
				{
					const auto& renderer = myScene->GetRenderer();
					auto frame = renderer.GetFrameStatistics();
					auto decisions = renderer.GetCullStatistics();
					auto percent = [](uint64_t part, uint64_t whole)
					{ return whole > 0 ? 100.0 * static_cast<double>(part) / static_cast<double>(whole) : 0.0; };
					auto compact = [](uint64_t count)
					{
						return count >= 10'000'000 ? std::format("{:.1f} M", static_cast<double>(count) / 1e6)
							   : count >= 10'000	? std::format("{:.1f} k", static_cast<double>(count) / 1e3)
													: std::format("{}", count);
					};

					if (CollapsingHeader("Draws", ImGuiTreeNodeFlags_DefaultOpen))
					{
						// per list, one view's worth (a draw is a chunk of a submesh, see mesh::Chunk)
						if (BeginTable("Draw lists", 3, ImGuiTableFlags_SizingFixedFit | ImGuiTableFlags_RowBg))
						{
							TableSetupColumn("List");
							TableSetupColumn("Draws");
							TableSetupColumn("Triangles");
							TableHeadersRow();
							for (size_t listIt = 0; listIt < gfx::FrameStatistics::kListNames.size(); listIt++)
							{
								if (frame.listDraws[listIt] == 0)
									continue;
								TableNextRow();
								TableNextColumn();
								TextUnformatted(gfx::FrameStatistics::kListNames[listIt]);
								TableNextColumn();
								Text("%u", frame.listDraws[listIt]);
								TableNextColumn();
								TextUnformatted(compact(frame.listTriangles[listIt]).c_str());
							}
							EndTable();
						}
						Text("Views: %u main, %u shadow", frame.mainViewCount, frame.shadowViewCount);
					}

					if (CollapsingHeader("Culling", ImGuiTreeNodeFlags_DefaultOpen))
					{
						Text(
							"%s, occlusion %.*s%s",
							!frame.culling	   ? "Culling off"
							: frame.gpuCulling ? "On the gpu"
											   : "On the cpu (by the frustum: no gpu statistics)",
							static_cast<int>(renderer.GetOcclusionModeName().size()),
							renderer.GetOcclusionModeName().data(),
							frame.occlusion ? "" : " (not this frame)");
						// per group, the draw and view pairs tested, and what became of them: outside the frustum, hidden by
						// the depth pyramid, drawn (before it, or after it: the late phase's), and the triangles drawn
						if (frame.gpuCulling &&
							BeginTable("Culling", 3, ImGuiTableFlags_SizingFixedFit | ImGuiTableFlags_RowBg | ImGuiTableFlags_BordersInnerV))
						{
							TableSetupColumn("");
							TableSetupColumn("Main views");
							TableSetupColumn(frame.shadowOcclusion ? "Shadow views" : "Shadow views (no occlusion)");
							TableHeadersRow();
							auto row = [&](const char* label, auto&& cell)
							{
								TableNextRow();
								TableNextColumn();
								TextUnformatted(label);
								for (uint32_t groupIt = 0; groupIt < SHADER_TYPES_CULL_STATISTIC_GROUP_COUNT; groupIt++)
								{
									TableNextColumn();
									cell(groupIt, &decisions[groupIt * SHADER_TYPES_CULL_STATISTIC_COUNT]);
								}
							};
							row("Tested", [&](uint32_t group, const uint32_t*) { Text("%s", compact(frame.testedDraws[group]).c_str()); });
							row("Outside frustum", [&](uint32_t group, const uint32_t* d)
								{ Text("%u (%.0f%%)", d[SHADER_TYPES_CULL_STATISTIC_FRUSTUM], percent(d[SHADER_TYPES_CULL_STATISTIC_FRUSTUM], frame.testedDraws[group])); });
							row("Occluded", [&](uint32_t group, const uint32_t* d)
								{ Text("%u (%.0f%%)", d[SHADER_TYPES_CULL_STATISTIC_HIDDEN], percent(d[SHADER_TYPES_CULL_STATISTIC_HIDDEN], frame.testedDraws[group])); });
							row("Drawn early", [&](uint32_t, const uint32_t* d) { Text("%u", d[SHADER_TYPES_CULL_STATISTIC_EARLY]); });
							row("Drawn late", [&](uint32_t, const uint32_t* d)
								{ Text("%u (%u blended)", d[SHADER_TYPES_CULL_STATISTIC_LATE] + d[SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED], d[SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED]); });
							row("Drawn", [&](uint32_t group, const uint32_t* d)
								{
									uint64_t drawn = uint64_t{d[SHADER_TYPES_CULL_STATISTIC_EARLY]} + d[SHADER_TYPES_CULL_STATISTIC_LATE] + d[SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED];
									Text("%s (%.0f%%)", compact(drawn).c_str(), percent(drawn, frame.testedDraws[group]));
								});
							row("Triangles drawn", [&](uint32_t group, const uint32_t* d)
								{
									Text(
										"%s of %s (%.0f%%)",
										compact(d[SHADER_TYPES_CULL_STATISTIC_TRIANGLES]).c_str(),
										compact(frame.testedTriangles[group]).c_str(),
										percent(d[SHADER_TYPES_CULL_STATISTIC_TRIANGLES], frame.testedTriangles[group]));
								});
							EndTable();
						}
						// drawing late is what the reprojection alone would have missed (hybrid), or what moved into view
						// from behind something (two-phase): a lot of it means the early phase guesses badly
						if (frame.occlusion)
						{
							const auto* main = &decisions[SHADER_TYPES_CULL_STATISTIC_MAIN * SHADER_TYPES_CULL_STATISTIC_COUNT];
							uint64_t drawn = uint64_t{main[SHADER_TYPES_CULL_STATISTIC_EARLY]} + main[SHADER_TYPES_CULL_STATISTIC_LATE] + main[SHADER_TYPES_CULL_STATISTIC_LATE_BLENDED];
							TextDisabled("Late share of the main draws: %.1f%% (opaque %u)", percent(main[SHADER_TYPES_CULL_STATISTIC_LATE], drawn), main[SHADER_TYPES_CULL_STATISTIC_LATE]);
						}
					}

					if (CollapsingHeader("Lights", ImGuiTreeNodeFlags_DefaultOpen))
					{
						Text("Lights: %u, %u shadowed in %u shadow views", frame.lightCount, frame.shadowedLightCount, frame.shadowViewCount);
						if (frame.clusteredLights)
							Text(
								"Clusters: %u light indices, at most %u lights in a cluster, %.1f on average where any",
								frame.clusterLightIndexCount,
								frame.clusterMaxLightCount,
								static_cast<double>(frame.clusterMeanLightCount));
						else
							TextDisabled("Clusters: off (every pixel loops over every light)");
					}

					if (CollapsingHeader("Indirect Lighting", ImGuiTreeNodeFlags_DefaultOpen))
					{
						if (!frame.indirectLighting)
							TextDisabled("Off (View > Rendering Features > Global Illumination... > Indirect Lighting)");
						else
						{
							Text(
								"%u clips, %s probes (%s traced), %u rays a probe a frame through the %s, hysteresis %.2f; voxelized this frame: %u",
								frame.giClipCount,
								compact(frame.giProbeCount).c_str(),
								compact(frame.giActiveProbeCount).c_str(),
								frame.giRayCount,
								frame.giTraceTriangles ? "triangles (BVH)" : "voxels",
								static_cast<double>(frame.giHysteresis),
								frame.giClipsVoxelized);
							for (uint32_t clipIt = 0; clipIt < frame.giClipCount; clipIt++)
							{
								auto voxels = frame.giVoxelCounts[clipIt];
								Text(
									"Clip %u: %ux%ux%u voxels of %.3g units (%s)",
									clipIt,
									voxels.x,
									voxels.y,
									voxels.z,
									static_cast<double>(frame.giVoxelSize[clipIt]),
									compact(uint64_t{voxels.x} * voxels.y * voxels.z).c_str());
							}
							Text("Moving: %u draws, %s triangles voxelized every frame", frame.giMovingDraws, compact(frame.giMovingTriangles).c_str());
						}
					}
				}

				// the frame graph's transients (see FrameGraph), in shared memory
				Separator();
				constexpr double kMiB = 1024.0 * 1024.0;
				Text(
					"Transient Memory: %.1f MiB (%.1f MiB unaliased)",
					static_cast<double>(App().GetScene().GetTransientMemory()) / kMiB,
					static_cast<double>(App().GetScene().GetUnaliasedTransientMemory()) / kMiB);
			}
			End();
		}
	}
#endif

	// the scene's lights (View > Lights): listed, and drawn over the views (see gfx::BuildLightGizmos)
	static bool gShowLights = []
	{
		const char* show = std::getenv("SPEEDO_SHOW_LIGHTS");
		return show != nullptr && std::string_view(show) == "1";
	}();
	App().GetScene().GetSettings().captureLights.store(gShowLights, std::memory_order_relaxed);
	if (gShowLights && App().GetScene().IsReady())
	{
		static bool gLightMarkers = true;
		static bool gShadowFrusta = true;
		static std::optional<size_t> gSelectedLight;
		auto capture = App().GetScene().GetRenderer().GetLightCapture();
		if (gSelectedLight && *gSelectedLight >= capture.lights.size())
			gSelectedLight.reset();

		if (Begin("Lights", &gShowLights, ImGuiWindowFlags_AlwaysAutoResize))
		{
			CloseOnEscape(gShowLights);
			SmallCheckbox("Markers", &gLightMarkers);
			SameLine();
			SmallCheckbox("Shadow Frusta", &gShadowFrusta);
			SetItemTooltip("Each shadow view's frustum: a directional light's cascades, a point light's cube faces, a spot light's view.");
			TextDisabled("The model's lights, then the environment's dominant lights (merged ones aren't drawn).");
			if (Selectable("All", !gSelectedLight))
				gSelectedLight.reset();
			for (size_t lightIt = 0; lightIt < capture.lights.size(); lightIt++)
			{
				const auto& light = capture.lights[lightIt];
				static constexpr std::array kTypeNames{"Directional", "Point", "Spot"};
				const char* type = light.type < kTypeNames.size() ? kTypeNames[light.type] : "?";
				float luminance = (0.2126F * light.intensity[0]) + (0.7152F * light.intensity[1]) + (0.0722F * light.intensity[2]);
				uint32_t first = lightIt < capture.lightShadows.size() ? capture.lightShadows[lightIt] : SHADER_TYPES_NO_SHADOW;
				auto label = std::format(
					"#{} {} ({}): {:.3g} {}, {}",
					lightIt,
					type,
					lightIt < capture.modelLightCount ? "model" : "environment",
					luminance,
					light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL ? "lux" : "cd",
					first == SHADER_TYPES_NO_SHADOW ? std::string("no shadows") : std::format("{} shadow views", gfx::ShadowViewCount(light.type, capture.cascadeSets)));
				PushID(static_cast<int>(lightIt));
				float brightest = std::max({light.intensity[0], light.intensity[1], light.intensity[2], 1e-6F});
				ColorButton(
					"##color",
					ImVec4(light.intensity[0] / brightest, light.intensity[1] / brightest, light.intensity[2] / brightest, 1.0F),
					ImGuiColorEditFlags_NoTooltip,
					ImVec2(GetTextLineHeight(), GetTextLineHeight()));
				SameLine();
				if (Selectable(label.c_str(), gSelectedLight == lightIt))
					gSelectedLight = lightIt;
				PopID();
			}
			// the selected light's size (LightData::size), for its shadows' penumbrae: a model's light's is set here, an
			// environment's dominant light's is measured from its panorama
			if (gSelectedLight && *gSelectedLight < capture.lights.size())
			{
				const auto& light = capture.lights[*gSelectedLight];
				bool directional = light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL;
				float shown = directional ? glm::degrees(light.size) : light.size;
				Separator();
				if (*gSelectedLight < capture.modelLightCount)
				{
					SetNextItemWidth(GetFontSize() * 10.0F);
					if (DragFloat(
							directional ? "Angular radius (degrees)" : "Radius",
							&shown,
							directional ? 0.01F : 0.005F,
							0.0F,
							directional ? 10.0F : 1000.0F,
							directional ? "%.3f" : "%.4g"))
					{
						auto sizes = App().GetScene().GetLightSizes().Write();
						auto& set = sizes.Get();
						if (set.size() <= *gSelectedLight)
							set.resize(*gSelectedLight + 1, std::numeric_limits<float>::quiet_NaN());
						set[*gSelectedLight] = shown;
					}
					SetItemTooltip(
						directional ? "How big the light looks from the scene, for its shadows' penumbrae: the sun's is 0.267 degrees."
									: "The radius of the sphere the light emits from (in the model's units), for its shadows' penumbrae: 0 is a point (hard shadows).");
					SameLine();
					if (SmallButton("Default"))
					{
						auto sizes = App().GetScene().GetLightSizes().Write();
						if (auto& set = sizes.Get(); *gSelectedLight < set.size())
							set[*gSelectedLight] = std::numeric_limits<float>::quiet_NaN();
					}
				}
				else
					Text("Angular radius: %.3f degrees (measured from the panorama)", static_cast<double>(shown));
			}
		}
		End();

		// over each view: its camera's projection into its viewport (framebuffer pixels, imgui's coordinates are points)
		auto gizmos = gfx::BuildLightGizmos(capture, {.shadowFrusta = gShadowFrusta, .light = gSelectedLight});
		auto* drawList = GetBackgroundDrawList();
		ImVec2 scale = GetIO().DisplayFramebufferScale;
		auto viewports = myViews->GetViewports();
		for (size_t viewIt = 0; viewIt < viewports.size(); viewIt++)
		{
			auto camera = myViews->GetCamera(viewIt);
			if (!camera)
				continue;
			const auto& viewport = viewports[viewIt];
			glm::mat4 viewProjection = camera->GetProjectionMatrix() * camera->GetViewMatrix();
			auto toScreen = [&viewport, scale](glm::vec4 clip)
			{
				glm::vec2 ndc = glm::vec2(clip) / clip.w;
				return ImVec2(
					(static_cast<float>(viewport.x) + ((ndc.x * 0.5F) + 0.5F) * static_cast<float>(viewport.width)) / scale.x,
					(static_cast<float>(viewport.y) + ((ndc.y * 0.5F) + 0.5F) * static_cast<float>(viewport.height)) / scale.y);
			};
			constexpr float kNearW = 1e-3F; // in front of the camera
			drawList->PushClipRect(
				ImVec2(static_cast<float>(viewport.x) / scale.x, static_cast<float>(viewport.y) / scale.y),
				ImVec2(static_cast<float>(viewport.x + viewport.width) / scale.x, static_cast<float>(viewport.y + viewport.height) / scale.y),
				true);
			for (const auto& line : gizmos.lines)
			{
				glm::vec4 from = viewProjection * glm::vec4(line.from, 1.0F);
				glm::vec4 to = viewProjection * glm::vec4(line.to, 1.0F);
				if (from.w < kNearW && to.w < kNearW)
					continue;
				// clipped to what is in front of the camera
				if (from.w < kNearW)
					from += (to - from) * ((kNearW - from.w) / (to.w - from.w));
				else if (to.w < kNearW)
					to += (from - to) * ((kNearW - to.w) / (from.w - to.w));
				drawList->AddLine(
					toScreen(from), toScreen(to), ColorConvertFloat4ToU32(ImVec4(line.color.x, line.color.y, line.color.z, line.color.w)), 1.5F);
			}
			if (gLightMarkers)
				for (const auto& marker : gizmos.markers)
				{
					// a directional light where it is in the sky (at infinity), kept at the view's edge when it is out of
					// it, dimmed if behind the camera
					bool directional = marker.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL;
					glm::vec4 clip = viewProjection * glm::vec4(marker.position, directional ? 0.0F : 1.0F);
					float alpha = 1.0F;
					if (directional)
					{
						glm::vec2 ndc = glm::vec2(clip) / std::max(std::abs(clip.w), kNearW);
						if (clip.w < kNearW)
						{
							ndc = -glm::vec2(clip);
							alpha = 0.4F;
						}
						float extent = std::max({std::abs(ndc.x), std::abs(ndc.y), 1e-6F});
						constexpr float kEdge = 0.92F;
						if (clip.w < kNearW || extent > kEdge)
							ndc *= kEdge / extent;
						clip = glm::vec4(ndc, 0.0F, 1.0F);
					}
					else if (clip.w < kNearW)
						continue;
					ImVec2 at = toScreen(clip);
					ImU32 color = ColorConvertFloat4ToU32(ImVec4(marker.color.x, marker.color.y, marker.color.z, alpha));
					constexpr ImU32 kOutline = IM_COL32(0, 0, 0, 220);
					constexpr float kRadius = 7.0F;
					// a sun with rays, a bulb, or a spot's cone
					if (marker.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
						for (int rayIt = 0; rayIt < 8; rayIt++)
						{
							float angle = static_cast<float>(rayIt) * std::numbers::pi_v<float> / 4.0F;
							ImVec2 direction(core::Cos(angle), core::Sin(angle));
							drawList->AddLine(
								ImVec2(at.x + direction.x * kRadius * 1.4F, at.y + direction.y * kRadius * 1.4F),
								ImVec2(at.x + direction.x * kRadius * 2.1F, at.y + direction.y * kRadius * 2.1F),
								color,
								2.0F);
						}
					else if (marker.type == SHADER_TYPES_LIGHT_TYPE_SPOT)
						drawList->AddTriangleFilled(
							ImVec2(at.x, at.y + kRadius * 0.4F), ImVec2(at.x - kRadius * 1.3F, at.y + kRadius * 2.2F),
							ImVec2(at.x + kRadius * 1.3F, at.y + kRadius * 2.2F), color);
					drawList->AddCircleFilled(at, kRadius, color);
					drawList->AddCircle(at, kRadius, kOutline, 0, 1.5F);
					auto label = std::format("#{}", marker.light);
					drawList->AddText(ImVec2(at.x + kRadius * 2.3F, at.y - kRadius), IM_COL32(255, 255, 255, 230), label.c_str());
				}
			drawList->PopClipRect();
		}
	}

	// each view's camera (the user's call, 2026-12-03, in place of View > Cameras...): a translucent camera icon in the
	// view's top left corner (below the menu bar), brighter under the pointer, opens a popup under it, which a click
	// elsewhere closes, with the view's camera: what it looks through (one of the model's cameras, or free), Frame Model,
	// and the physical camera (see gfx/physicalcamera.h): its sensor and lens (gfx/lens.h), the focus (dof.slang), the
	// motion blur and the grain, the focal length and the exposure
	{
		ImVec2 scale = GetIO().DisplayFramebufferScale;
		const auto* mainViewport = GetMainViewport();
		auto viewports = myViews->GetViewports();
		for (size_t view = 0; view < viewports.size(); view++)
		{
			const auto& viewport = viewports[view];
			float margin = GetFontSize() * 0.5F;
			SetNextWindowPos(ImVec2(
				std::max(mainViewport->Pos.x + (static_cast<float>(viewport.x) / scale.x), mainViewport->WorkPos.x) + margin,
				std::max(mainViewport->Pos.y + (static_cast<float>(viewport.y) / scale.y), mainViewport->WorkPos.y) + margin));
			PushStyleVar(ImGuiStyleVar_WindowPadding, ImVec2(0.0F, 0.0F));
			PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0F);
			PushStyleVar(ImGuiStyleVar_WindowMinSize, ImVec2(1.0F, 1.0F));
			bool shown = Begin(
				std::format("##ViewCamera{}", view).c_str(),
				nullptr,
				ImGuiWindowFlags_NoDecoration | ImGuiWindowFlags_NoBackground | ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_NoFocusOnAppearing |
					ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_AlwaysAutoResize | ImGuiWindowFlags_NoBringToFrontOnFocus);
			PopStyleVar(3);
			if (!shown)
			{
				End();
				continue;
			}
			InvisibleButton("##Icon", ImVec2(GetFontSize() * 1.5F, GetFontSize() * 1.125F));
			bool bright = IsItemHovered() || IsPopupOpen("Camera");
			ui::DrawCameraIcon(*GetWindowDrawList(), GetItemRectMin(), GetItemRectMax(), bright ? 0.9F : 0.4F);
			if (viewports.size() > 1)
				SetItemTooltip("View %zu's camera: what it looks through, its lens and its exposure.", view + 1);
			else
				SetItemTooltip("The view's camera: what it looks through, its lens and its exposure.");
			if (IsItemClicked())
				OpenPopup("Camera");
			// the popup under the icon, or, where the view's corner is too low for it to fit there, beside it, shifted up to
			// fit the work area (by its size last frame: its first is hidden while it sizes itself)
			static std::array<ImVec2, SHADER_TYPES_SPLIT_VIEW_COUNT> gCameraPopupSizes{};
			{
				const auto& size = gCameraPopupSizes[view];
				ImVec2 workMax(mainViewport->WorkPos.x + mainViewport->WorkSize.x, mainViewport->WorkPos.y + mainViewport->WorkSize.y);
				ImVec2 at(GetItemRectMin().x, GetItemRectMax().y + GetStyle().ItemSpacing.y);
				if (at.y + size.y > workMax.y)
					at = ImVec2(GetItemRectMax().x + GetStyle().ItemSpacing.x, std::max(mainViewport->WorkPos.y, workMax.y - size.y));
				at.x = std::max(mainViewport->WorkPos.x, std::min(at.x, workMax.x - size.x));
				SetNextWindowPos(at);
				SetNextWindowSizeConstraints(ImVec2(0.0F, 0.0F), mainViewport->WorkSize);
			}
			if (!BeginPopup("Camera"))
			{
				End();
				continue;
			}
			gCameraPopupSizes[view] = GetWindowSize();
			PushItemWidth(GetFontSize() * 12.0F);
			// what the view looks through: one of the installed model's cameras (see Views::SetScene), or free; and Frame
			// Model, which frames the model in the view (free after). applied on the draw thread
			{
				auto current = myViews->GetSceneCamera(view);
				auto names = myViews->GetSceneCameraNames();
				BeginDisabled(names.empty());
				if (BeginCombo("Camera", current && *current < names.size() ? names[*current].c_str() : "Free"))
				{
					if (Selectable("Free", !current.has_value()))
						rhi.drawCalls.enqueue([this, view](QueueRecorder& /*graphics*/) { myViews->FreeSceneCamera(view); });
					for (size_t cameraIt = 0; cameraIt < names.size(); cameraIt++)
					{
						PushID(static_cast<int>(cameraIt));
						if (Selectable(names[cameraIt].c_str(), current == cameraIt))
							rhi.drawCalls.enqueue([this, view, cameraIt](QueueRecorder& /*graphics*/) { myViews->UseSceneCamera(view, cameraIt); });
						PopID();
					}
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip("What the view looks through: one of the model's cameras, or its own (free), which the mouse and w, a, s, d move.");
				if (Button("Frame Model"))
					rhi.drawCalls.enqueue([this, view](QueueRecorder& /*graphics*/) { myViews->UseSceneCamera(view, std::nullopt); });
				SetItemTooltip("Moves the view's camera to frame the model (the view is free after).");
				// Capture: the view drawn alone at its quality's size and saved as a png in the user profile's captures folder
				// (see gViewCaptureRequest), one at a time; the quality's shared by the views, high (4K's pixels) by default
				static ViewCaptureQuality gViewCaptureQuality = ViewCaptureQuality::kHigh;
				static constexpr std::array kViewCaptureQualities{
					std::pair{"Low", ViewCaptureQuality::kLow},
					std::pair{"Medium", ViewCaptureQuality::kMedium},
					std::pair{"High", ViewCaptureQuality::kHigh}};
				auto captureExtent = [&viewport](ViewCaptureQuality quality) { return ViewCaptureExtent(viewport.width, viewport.height, quality); };
				SameLine();
				BeginDisabled(gViewCapturing.load(std::memory_order_acquire) || !App().GetScene().IsReady());
				if (Button("Capture"))
				{
					// <model>-view<n>-<local date and time>.png (the sky's, without a model)
					std::string model = "sky";
					if (auto scenes = App().GetScene().GetScenes().Read(); !scenes.Get().filePath.empty())
						model = std::filesystem::path(scenes.Get().filePath).stem().string();
					else if (!scenes.Get().filePaths.empty())
						model = std::filesystem::path(scenes.Get().filePaths.front()).stem().string();
					auto path = std::get<std::filesystem::path>(GetEnv().variables["UserProfilePath"]) / "captures" /
								std::format("{}-view{}-{}.png", model, view + 1, ui::LocalTimeText());
					gViewCapturing.store(true, std::memory_order_relaxed);
					std::scoped_lock lock(gViewCaptureMutex);
					gViewCaptureRequest = ViewCaptureRequest{
						.view = view,
						.quality = gViewCaptureQuality,
						.path = path,
						.done = [path](bool saved)
						{
							std::scoped_lock noteLock(gViewCaptureNoteMutex);
							gViewCaptureNote = saved ? std::format("Saved {}", path.string()) : std::format("Couldn't save {}", path.string());
							gViewCaptureNoteTime = std::chrono::steady_clock::now();
						}};
				}
				EndDisabled();
				{
					auto extent = captureExtent(gViewCaptureQuality);
					SetItemTooltip("Saves what the view shows (without the interface) as a %u x %u png in the user profile's captures folder.", extent.width, extent.height);
				}
				SameLine();
				SetNextItemWidth(GetFontSize() * 5.0F);
				const char* qualityShown = "?";
				for (auto [name, quality] : kViewCaptureQualities)
					if (quality == gViewCaptureQuality)
						qualityShown = name;
				if (BeginCombo("##CaptureQuality", qualityShown))
				{
					for (auto [name, quality] : kViewCaptureQualities)
					{
						auto extent = captureExtent(quality);
						if (Selectable(std::format("{} ({} x {})", name, extent.width, extent.height).c_str(), quality == gViewCaptureQuality))
							gViewCaptureQuality = quality;
					}
					EndCombo();
				}
				SetItemTooltip("The capture's size: the view's shape at the pixels of 1080p (Low), 1440p (Medium) or 4K (High).");
			}
			// the view's camera's settings
			auto& settings = App().GetScene().GetSettings();
			auto& camera = settings.cameras[view];
			SeparatorText("Lens");
			{
				auto sensor = ui::SensorOfHeight(myViews->GetSensorHeight(view));
				if (BeginCombo("Sensor", sensor ? gfx::camera::SensorName(*sensor).data() : "Custom"))
				{
					for (auto preset : gfx::camera::kSensors)
						if (Selectable(gfx::camera::SensorName(preset).data(), sensor == preset))
							myViews->SetSensorHeight(view, gfx::camera::SensorSizeOf(preset).height);
					EndCombo();
				}
				SetItemTooltip("The sensor's size: with the focal length it sets the field of view (smaller is narrower).");
				// the lens: the pinhole shows the frame as it is at any focal length; a prime pins its own, and the Lens pass
				// draws its vignetting, aberration and distortion
				const auto& lenses = gfx::lens::Lenses();
				auto lensIndex = camera.lens.load(std::memory_order_relaxed);
				bool prime = lensIndex < lenses.size() && !gfx::lens::IsPinhole(lenses[lensIndex]);
				if (BeginCombo("Lens", lensIndex < lenses.size() ? lenses[lensIndex].name.c_str() : "?"))
				{
					for (size_t lensIt = 0; lensIt < lenses.size(); lensIt++)
						if (Selectable(lenses[lensIt].name.c_str(), lensIndex == lensIt))
							camera.lens.store(static_cast<uint32_t>(lensIt), std::memory_order_relaxed);
					EndCombo();
				}
				SetItemTooltip("The pinhole is a perfect lens at any focal length. A real lens has its own focal length and aperture range, and its vignetting, color fringes and distortion.");
				bool glare = camera.lensGlare.load(std::memory_order_relaxed);
				if (SmallCheckbox("Lens Glare", &glare, true))
					camera.lensGlare.store(glare, std::memory_order_relaxed);
				SetItemTooltip("The glow around bright lights in view, such as the sun or lamps; a real lens adds its flares, ghosts and starbursts.");
				// the focus (the depth of field): a system camera's modes
				auto focusMode = static_cast<gfx::FocusMode>(camera.focusMode.load(std::memory_order_relaxed));
				static constexpr std::array kFocusModes{
					std::tuple{"Spot", gfx::FocusMode::kSpot, "A single point: what is under the view's center."},
					std::tuple{"Zone", gfx::FocusMode::kZone, "A zone around the view's center (a fifth of the view)."},
					std::tuple{"Wide", gfx::FocusMode::kWide, "The nearest thing in the whole view."},
					std::tuple{"Manual", gfx::FocusMode::kManual, "The distance set below."}};
				const char* focusShown = "?";
				for (auto [name, mode, tip] : kFocusModes)
					if (mode == focusMode)
						focusShown = name;
				BeginDisabled(!prime);
				if (BeginCombo("Focus", focusShown))
				{
					for (auto [name, wanted, tip] : kFocusModes)
					{
						if (Selectable(name, focusMode == wanted))
						{
							// manual starts from the focus it had
							if (wanted == gfx::FocusMode::kManual)
								camera.focusDistance.store(App().GetScene().GetFocusDistance(view), std::memory_order_relaxed);
							camera.focusMode.store(static_cast<uint8_t>(wanted), std::memory_order_relaxed);
						}
						SetItemTooltip("%s", tip);
					}
					EndCombo();
				}
				SetItemTooltip("What the lens focuses on. What is nearer or farther blurs, more with a wider aperture.");
				bool continuous = camera.focusContinuous.load(std::memory_order_relaxed);
				BeginDisabled(focusMode == gfx::FocusMode::kManual);
				if (SmallCheckbox("Continuous", &continuous, prime && focusMode != gfx::FocusMode::kManual))
					camera.focusContinuous.store(continuous, std::memory_order_relaxed);
				SetItemTooltip("Follows what the mode measures every frame (AF-C); off, holds the focus last acquired (AF-S), until Focus Now.");
				SameLine();
				BeginDisabled(continuous);
				if (Button("Focus Now"))
					camera.focusAcquire.store(true, std::memory_order_relaxed);
				SetItemTooltip("Acquires the focus once, as a half press of the shutter does.");
				EndDisabled();
				EndDisabled();
				EndDisabled();
				BeginDisabled(!prime || focusMode != gfx::FocusMode::kManual);
				// (the pinhole focuses everywhere: the draw thread measures no focus for it)
				float focusDistance = App().GetScene().GetFocusDistance(view);
				if (DragFloat("Focus Distance", &focusDistance, 0.01F, 0.01F, 10000.0F, prime ? "%.3g m" : "everywhere", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					camera.focusDistance.store(focusDistance, std::memory_order_relaxed);
				EndDisabled();
				SetItemTooltip("The distance the lens focuses at, meters: set by hand with the Manual focus, else what it focuses at now. Drag, or double-click to type.");
				// the motion blur and the grain (see motionblur.slang, SharpenLens)
				bool motionBlur = camera.motionBlur.load(std::memory_order_relaxed);
				bool grain = camera.grain.load(std::memory_order_relaxed);
				if (SmallCheckbox("Motion Blur", &motionBlur, prime))
					camera.motionBlur.store(motionBlur, std::memory_order_relaxed);
				SetItemTooltip("What moves while the shutter is open blurs: the slower the shutter, the longer the blur. With a real lens.");
				if (SmallCheckbox("Grain", &grain, prime))
					camera.grain.store(grain, std::memory_order_relaxed);
				SetItemTooltip("The sensor's noise: grainier the higher the ISO. With a real lens.");
				auto viewCamera = myViews->GetCamera(view);
				bool orthographic = viewCamera && viewCamera->GetDesc().viewport.type == ViewType::Orthographic;
				BeginDisabled(orthographic || prime);
				float focalLength = myViews->GetFocalLength(view);
				if (DragFloat("Focal Length", &focalLength, 0.5F, 4.0F, 1200.0F, "%.3g mm", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					myViews->SetFocalLength(view, focalLength);
				EndDisabled();
				if (prime)
					SetItemTooltip("A vertical field of view of %.1f degrees. A real lens's is fixed: choose the pinhole to change it.", static_cast<double>(glm::degrees(myViews->GetFieldOfView(view))));
				else
					SetItemTooltip("A vertical field of view of %.1f degrees. Drag, or double-click to type.", static_cast<double>(glm::degrees(myViews->GetFieldOfView(view))));
			}
			SeparatorText("Exposure");
			{
				auto mode = static_cast<gfx::camera::ExposureMode>(camera.exposureMode.load(std::memory_order_relaxed));
				auto chosen = App().GetScene().GetViewExposure(view);
				// a mode change keeps what the camera chose as what is set, so a priority starts from the exposure it had
				static constexpr std::array kExposureModes{
					std::pair{"Program", gfx::camera::ExposureMode::kProgram},
					std::pair{"Aperture Priority", gfx::camera::ExposureMode::kAperturePriority},
					std::pair{"Shutter Priority", gfx::camera::ExposureMode::kShutterPriority},
					std::pair{"Manual", gfx::camera::ExposureMode::kManual}};
				const char* modeShown = "?";
				for (auto [name, wanted] : kExposureModes)
					if (wanted == mode)
						modeShown = name;
				if (BeginCombo("Mode", modeShown))
				{
					for (auto [name, wanted] : kExposureModes)
						if (Selectable(name, mode == wanted))
						{
							camera.aperture.store(chosen.aperture, std::memory_order_relaxed);
							camera.shutter.store(chosen.shutter, std::memory_order_relaxed);
							camera.iso.store(chosen.iso, std::memory_order_relaxed);
							camera.exposureMode.store(static_cast<uint8_t>(wanted), std::memory_order_relaxed);
						}
					EndCombo();
				}
				SetItemTooltip("Program: the camera picks the aperture, shutter and ISO for the scene's brightness. A priority mode lets you set one of them, Manual all three.");
				float stops = camera.exposureStops.load(std::memory_order_relaxed);
				if (DragFloat("Compensation", &stops, 0.05F, -16.0F, 16.0F, "%+.2f EV", ImGuiSliderFlags_AlwaysClamp))
					camera.exposureStops.store(stops, std::memory_order_relaxed);
				SetItemTooltip("Brightens or darkens the camera's exposure, in stops. Drag, or double-click to type.");
				// within the lens's aperture range (see Scene::GetExposureLimits)
				const auto limits = App().GetScene().GetExposureLimits(view);
				bool apertureSet = mode == gfx::camera::ExposureMode::kManual || mode == gfx::camera::ExposureMode::kAperturePriority;
				bool shutterSet = mode == gfx::camera::ExposureMode::kManual || mode == gfx::camera::ExposureMode::kShutterPriority;
				bool isoSet = mode == gfx::camera::ExposureMode::kManual;
				BeginDisabled(!apertureSet);
				float aperture = apertureSet ? camera.aperture.load(std::memory_order_relaxed) : chosen.aperture;
				if (DragFloat("Aperture", &aperture, 0.02F, limits.widestAperture, limits.narrowestAperture, "f/%.3g", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					camera.aperture.store(aperture, std::memory_order_relaxed);
				EndDisabled();
				SetItemTooltip("The f-number: lower is wider open, more light and a shallower focus. Drag, or double-click to type.");
				BeginDisabled(!shutterSet);
				float shutter = shutterSet ? camera.shutter.load(std::memory_order_relaxed) : chosen.shutter;
				if (DragFloat("Shutter", &shutter, 0.01F, limits.fastestShutter, limits.slowestShutter, "%.5g s", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					camera.shutter.store(shutter, std::memory_order_relaxed);
				EndDisabled();
				SetItemTooltip("The shutter's time, seconds: %s. Drag, or double-click to type.", ui::ShutterText(shutter).c_str());
				BeginDisabled(!isoSet);
				float iso = isoSet ? camera.iso.load(std::memory_order_relaxed) : chosen.iso;
				if (DragFloat("ISO", &iso, 1.0F, limits.lowestIso, limits.highestIso, "%.0f", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					camera.iso.store(iso, std::memory_order_relaxed);
				EndDisabled();
				SetItemTooltip("The sensor's sensitivity: higher is brighter and grainier. Drag, or double-click to type.");
				TextDisabled("EV100 %.2f, %+.2f EV", static_cast<double>(chosen.Ev100()), static_cast<double>(chosen.Stops()));
			}
			PopItemWidth();
			EndPopup();
			End();
		}
	}

	// the environment's settings, the sky's or a panorama's: its light's scale, its rotation and whether it is the backdrop
	// (environmentLight), and its strongest light sources (environmentLights), in the Environment window's Light either way
	auto environmentLight = []
	{
		float intensity = App().GetScene().GetSettings().environmentIntensity.load(std::memory_order_relaxed);
		// not rounded to what it shows: at "%.2f" a night's 0.002 came out 0 or 0.01, typed or dragged
		if (DragFloat("Intensity", &intensity, 0.01F, 0.0F, 100.0F, "%.3g",
					  ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
			App().GetScene().GetSettings().environmentIntensity.store(intensity, std::memory_order_relaxed);
		SetItemTooltip("Scales its light (0.002 or so for a night, with the exposure raised 5 stops). Drag, or double-click to type.");
		float rotation = App().GetScene().GetSettings().environmentRotationDegrees.load(std::memory_order_relaxed);
		if (DragFloat("Rotation", &rotation, 0.5F, -180.0F, 180.0F, "%.1f deg", ImGuiSliderFlags_WrapAround))
			App().GetScene().GetSettings().environmentRotationDegrees.store(rotation, std::memory_order_relaxed);
		SetItemTooltip("Turns it about the vertical axis. Drag, or double-click to type.");
		bool backdrop = App().GetScene().GetSettings().environmentBackdrop.load(std::memory_order_relaxed);
		if (SmallCheckbox("Backdrop", &backdrop))
			App().GetScene().GetSettings().environmentBackdrop.store(backdrop, std::memory_order_relaxed);
		SetItemTooltip("Draws the environment behind the model, where nothing else is. Off, a plain background; it lights the scene either way.");
	};
	auto environmentLights = []
	{
		// its strongest light sources, directional lights (with shadows) rather than part of the environment
		{
			auto info = App().GetScene().GetEnvironmentLightInfo().Read();
			if (info.Get().empty())
				TextDisabled("Dominant lights: none");
			for (size_t lightIt = 0; lightIt < info.Get().size(); lightIt++)
			{
				const auto& light = info.Get()[lightIt];
				if (light.merged)
					TextDisabled("Dominant light %zu: %.3g lux, the model's own", lightIt + 1, light.lux);
				else
					TextDisabled("Dominant light %zu: %.3g lux (x intensity)", lightIt + 1, light.lux);
				SetItemTooltip(
					"One of the environment's strongest light sources, which light the scene as directional "
					"lights (with shadows). Where the model has a directional light from the same direction, "
					"the model's is used instead, if merging is on.");
			}
		}
		bool merge = App().GetScene().GetSettings().mergeLights.load(std::memory_order_relaxed);
		if (SmallCheckbox("Merge with the model's lights", &merge))
			App().GetScene().GetSettings().mergeLights.store(merge, std::memory_order_relaxed);
		SetItemTooltip(
			"Treats a dominant light and a directional light of the model's within 5 degrees of it as one, "
			"the model's. Off: both light the scene.");
	};

	// the environment's settings (View > Environment...): what lights the scene from outside it and what fills
	// the air, in one window, in sections (the user's ask, 2026-12-01: the fog's settings with the environment's, which the
	// Physical Sky window held with the sun's and the air's; docs/volumetrics-plan.md, step 1). the light: the physical sky
	// or a panorama (a button to the other, and to open a panorama), its scale, rotation and backdrop, and its dominant
	// lights; the sun (the physical sky's alone): where the time of day puts it, at a latitude on a day of the year, the
	// time advancing, and the sky with the model's lights; the air (the sky's): how clear, the aerial perspective; the
	// light shafts; the fog near the ground, with any environment: its visibility, height, colour and asymmetry
	auto useSky = [&rhi]
	{
		(void)gLoads.Enqueue(
			"Physical sky", [](std::atomic_uint8_t& progress) { windowedapplication::LoadSceneEnvironment(std::nullopt, progress); });
	};
	auto openPanorama = []
	{
		// the file browser, listing panoramas only
		gShowBrowser = !(gShowBrowser && gBrowserPurpose == BrowserPurpose::kEnvironment);
		gBrowserPurpose = BrowserPurpose::kEnvironment;
	};
	// its Ocean and Ground plane switches (see Scene::SetGround): the scene on the ocean, or off it on what Ground plane
	// says; the installed model loaded again on it, the views kept, or with no model open the sea alone on or off
	auto setGround = [](const char* name, bool ocean)
	{
		(void)gLoads.Enqueue(
			name,
			[ocean](std::atomic_uint8_t& progress)
			{
				auto& scene = App().GetScene();
				bool plane = scene.GetSettings().groundPlane.load(std::memory_order_relaxed);
				(void)scene.SetGround(ocean ? ModelGround::kOcean : (plane ? ModelGround::kPlane : ModelGround::kNone), progress);
			});
	};
	// (SPEEDO_SHOW_ENVIRONMENT=1 opens it at start, as SPEEDO_SHOW_SKY=1 did the Physical Sky window it replaces)
	static bool gShowEnvironment = []
	{
		for (const char* name : {"SPEEDO_SHOW_ENVIRONMENT", "SPEEDO_SHOW_SKY"})
			if (const char* show = std::getenv(name); show != nullptr && std::string_view(show) == "1")
				return true;
		return false;
	}();
	if (gShowEnvironment)
	{
		{
			const auto* viewport = GetMainViewport();
			// (by its left edge: one that sizes itself to what it holds has no size the first frame, and anchored at its right
			// edge it grew off the screen)
			SetNextWindowPos(
				ImVec2(viewport->WorkPos.x + viewport->WorkSize.x - (GetFontSize() * 25.0F), viewport->WorkPos.y + (GetFontSize() * 4.0F)), ImGuiCond_FirstUseEver);
			// (no taller than the screen: it scrolls where its open sections are)
			SetNextWindowSizeConstraints(ImVec2(0.0F, 0.0F), ImVec2(FLT_MAX, viewport->WorkSize.y - (GetFontSize() * 2.0F)));
		}
		if (Begin("Environment", &gShowEnvironment, ImGuiWindowFlags_AlwaysAutoResize))
		{
			CloseOnEscape(gShowEnvironment);
			PushItemWidth(GetFontSize() * 12.0F);
			auto& settings = App().GetScene().GetSettings();
			bool sky = App().GetScene().IsSkyInstalled();
			// its sections fold (the user's ask, 2026-12-02: all of them open, the window was taller than a small screen): the
			// light's, the sun's and the clouds' open at first. what goes with the physical sky is grayed without it
			auto dragBank = [](const char* label, std::atomic<float>& setting, float speed, float least, float most, const char* format, ImGuiSliderFlags flags, const char* tooltip)
			{
				float value = setting.load(std::memory_order_relaxed);
				if (DragFloat(label, &value, speed, least, most, format, flags | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					setting.store(value, std::memory_order_relaxed);
				SetItemTooltip("%s", tooltip);
			};
			if (CollapsingHeader("Light", ImGuiTreeNodeFlags_DefaultOpen))
			{
				// the physical sky's switch (the Environment menu's until 2026-12-02, which could only turn it on): off, the
				// environment the sky replaced this session (a panorama, a uniform one), else a uniform gray
				// (kEnvironmentWithoutSky): the model's lights with a little light around, rather than black
				static std::string gEnvironmentBeforeSky;
				std::string current = App().GetScene().GetEnvironmentName().Read().Get();
				bool useTheSky = sky;
				if (SmallCheckbox("Physical Sky", &useTheSky))
				{
					if (useTheSky)
					{
						gEnvironmentBeforeSky = App().GetScene().GetEnvironmentPath().Read().Get();
						useSky();
					}
					else
						(void)gLoads.Enqueue(
							"Environment",
							[path = gEnvironmentBeforeSky.empty() ? std::string(ui::kEnvironmentWithoutSky) : gEnvironmentBeforeSky](std::atomic_uint8_t& progress)
							{ windowedapplication::LoadSceneEnvironment(path, progress); });
				}
				SetItemTooltip(
					"Lights the scene with a physical sky and sun: the time of day and the place put the sun, and the air's haze, "
					"the fog and the clouds are drawn. Off, the panorama it replaced lights the scene, or a plain gray: the sun's, "
					"the air's and the clouds' settings wait for it.");
				if (!sky)
					TextDisabled("%s", current.empty() ? "None" : current.c_str());
				if (SmallButton("Open Panorama..."))
					openPanorama();
				SetItemTooltip("Lights the scene with a panorama (an .hdr file) instead, from the file browser (" SHORTCUT_LABEL("E") ").");
				environmentLight();
				environmentLights();
			}
			if (CollapsingHeader("Sun", ImGuiTreeNodeFlags_DefaultOpen))
			{
				BeginDisabled(!sky);
				float hours = settings.timeOfDay.load(std::memory_order_relaxed);
				int minutes = static_cast<int>(std::round(hours * 60.0F)) % (24 * 60);
				// shown as hours and minutes (the format has no conversion: it is the label), typed as hours
				auto shown = std::format("{:02}:{:02}", minutes / 60, minutes % 60);
				if (DragFloat("Time of Day", &hours, 0.01F, 0.0F, 24.0F, shown.c_str(), ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					settings.timeOfDay.store(hours, std::memory_order_relaxed);
				SetItemTooltip("Local solar time (12:00: the sun highest), which puts the sun. Drag, or double-click to type hours (18.5 for 18:30).");
				bool advance = settings.advanceTime.load(std::memory_order_relaxed);
				if (SmallCheckbox("Advance Time", &advance))
					settings.advanceTime.store(advance, std::memory_order_relaxed);
				SetItemTooltip("The time of day moves on by itself, Time Speed times as fast as real time, and the winds carry the clouds and the fog's banks as many times as fast.");
				float speed = settings.timeSpeed.load(std::memory_order_relaxed);
				if (DragFloat("Time Speed", &speed, 1.0F, 0.1F, 100000.0F, "%.4gx", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					settings.timeSpeed.store(speed, std::memory_order_relaxed);
				SetItemTooltip("How many times as fast as real time the time of day advances, and the clouds and the fog's banks drift with it: 60 is an hour a minute, 3600 an hour a second.");
				float latitude = settings.latitude.load(std::memory_order_relaxed);
				if (DragFloat("Latitude", &latitude, 0.1F, -90.0F, 90.0F, "%.2f deg", ImGuiSliderFlags_AlwaysClamp))
					settings.latitude.store(latitude, std::memory_order_relaxed);
				SetItemTooltip("Where on Earth, north positive (48.86: Paris).");
				float day = settings.dayOfYear.load(std::memory_order_relaxed);
				if (DragFloat("Day of Year", &day, 0.5F, 1.0F, 365.0F, "%.0f", ImGuiSliderFlags_AlwaysClamp))
					settings.dayOfYear.store(day, std::memory_order_relaxed);
				SetItemTooltip("1 the 1st of January, 172 the 21st of June (the longest day north of the equator).");
				int year = settings.year.load(std::memory_order_relaxed);
				if (DragInt("Year", &year, 0.2F, ui::kMinYear, ui::kMaxYear, "%d", ImGuiSliderFlags_AlwaysClamp))
					settings.year.store(year, std::memory_order_relaxed);
				SetItemTooltip("The moon's place and phase go by it (and the stars' a little).");
				bool withModelLights = settings.skyWithModelLights.load(std::memory_order_relaxed);
				if (SmallCheckbox("Sky with the model's lights", &withModelLights))
					settings.skyWithModelLights.store(withModelLights, std::memory_order_relaxed);
				SetItemTooltip(
					"Keeps the sky, its sun and its air on where the model has a directional light of its own. Off (the "
					"default), the model's lights replace the sky: it is dark around the model.");
				EndDisabled();
			}
			// the fog near the ground, in the air (see AerialPerspectiveData::fog, fogScattering), with any environment: its
			// switch the physical sky's where it lights the scene (on by default), else the one without it (off by default,
			// Settings::fogWithoutSky; docs/volumetrics-plan.md, step 2); and the light shafts, the shadows in the sky's air and
			// the fog of what lights them (the sky's sun, else the strongest directional light)
			bool skyLighting = App().GetScene().IsSkyLighting();
			auto& fogSwitch = skyLighting ? settings.fog : settings.fogWithoutSky;
			bool fog = fogSwitch.load(std::memory_order_relaxed);
			// the wind (Scene::Settings::windSpeed and windDirection), one for all it moves: the clouds, the fog's banks and the
			// ocean's waves; by a force of the Beaufort scale, which sets the sea's fetch with it, or each
			if (CollapsingHeader("Wind##Section"))
			{
				PushID("Wind");
				auto force = world::ocean::BeaufortOf(settings.windSpeed.load(std::memory_order_relaxed));
				auto preview = std::format("{}: {}", force, world::ocean::kBeaufort[force].name);
				if (BeginCombo("Beaufort", preview.c_str()))
				{
					for (size_t forceIt = 0; forceIt < world::ocean::kBeaufort.size(); forceIt++)
					{
						const auto& beaufort = world::ocean::kBeaufort[forceIt];
						auto label = std::format("{}: {}", forceIt, beaufort.name);
						if (Selectable(label.c_str(), forceIt == force))
						{
							settings.windSpeed.store(beaufort.wind, std::memory_order_relaxed);
							settings.oceanFetch.store(world::ocean::BeaufortFetch(forceIt), std::memory_order_relaxed);
						}
						if (forceIt > 0)
							SetItemTooltip("A wind of %.0f m/s, its probable waves %.1f m high.", static_cast<double>(beaufort.wind), static_cast<double>(beaufort.height));
					}
					EndCombo();
				}
				SetItemTooltip(
					"The wind's force on the Beaufort scale. Picking one sets Wind Speed to its mean, and the ocean's Fetch to how "
					"far that wind blows to raise the scale's probable waves (the open sea's), or a fully developed sea where it "
					"can't; the swell is kept.");
				dragBank(
					"Wind Speed",
					settings.windSpeed,
					0.05F,
					0.0F,
					ui::kMaxWind,
					"%.3g m/s",
					ImGuiSliderFlags_None,
					"The wind 10 m up: it carries the clouds and the fog's banks while the time advances (Advance Time, Time Speed "
					"times as fast), and raises the ocean's waves, the stronger the higher, longer and faster. Drag, or "
					"double-click to type.");
				dragBank(
					"Wind Direction",
					settings.windDirection,
					1.0F,
					-360.0F,
					360.0F,
					"%.0f deg",
					ImGuiSliderFlags_None,
					"Which way the wind blows: degrees from the scene's +x toward its +z. Drag, or double-click to type.");
				PopID();
			}
			if (CollapsingHeader("Air"))
			{
				// how clear the air is (see environment::SkyAerosols), the air between the eye and what it sees (see
				// AerialPerspectiveData), and the sun's shadows in it
				BeginDisabled(!sky);
				float visibility = settings.visibility.load(std::memory_order_relaxed);
				if (DragFloat("Visibility", &visibility, 0.5F, ui::kMinVisibility, gfx::environment::kSkyClearestVisibility, "%.3g km", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					settings.visibility.store(visibility, std::memory_order_relaxed);
				SetItemTooltip(
					"How far one sees through the air: about 200 km on a very clear day, 20 km on a hazy one, 2 km in mist. "
					"Drag, or double-click to type.");
				bool aerial = settings.aerialPerspective.load(std::memory_order_relaxed);
				if (SmallCheckbox("Aerial Perspective", &aerial))
					settings.aerialPerspective.store(aerial, std::memory_order_relaxed);
				SetItemTooltip("The sky's air between the eye and what it sees: far things fade into the haze of the horizon. The fog is apart (below).");
				EndDisabled();
				// (with the fog as well, whatever the environment)
				bool air = (skyLighting && settings.aerialPerspective.load(std::memory_order_relaxed)) || fog;
				bool shafts = settings.lightShafts.load(std::memory_order_relaxed);
				if (SmallCheckbox("Light Shafts", &shafts, air))
					settings.lightShafts.store(shafts, std::memory_order_relaxed);
				SetItemTooltip(
					"The shadows in the air and the fog of what lights them (the sun, or the strongest directional light), the scene's and "
					"the clouds': shafts of light where it shines between what casts them. With the aerial perspective or the fog.");
			}
			if (CollapsingHeader("Fog##Section"))
			{
				if (SmallCheckbox("Fog", &fog))
					fogSwitch.store(fog, std::memory_order_relaxed);
				SetItemTooltip(
					"A layer of haze near the ground, densest at it: what is far along the ground fades into it, the lights "
					"shine through it, and the sun in shafts where it is dense. On by default with the physical sky, off with a "
					"panorama or the model's own lights (whose light has its air already).");
				BeginDisabled(!fog);
				float fogVisibility = settings.fogVisibility.load(std::memory_order_relaxed);
				if (DragFloat("Fog Visibility", &fogVisibility, 0.5F, ui::kMinFogVisibility, ui::kMaxFogVisibility, "%.3g km", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					settings.fogVisibility.store(fogVisibility, std::memory_order_relaxed);
				SetItemTooltip("How far one sees through the fog at the ground: 30 km a clear day, 2 km mist, 0.2 km fog. Drag, or double-click to type.");
				float fogHeight = settings.fogHeight.load(std::memory_order_relaxed);
				if (DragFloat("Fog Height", &fogHeight, 1.0F, ui::kMinFogHeight, ui::kMaxFogHeight, "%.3g m", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					settings.fogHeight.store(fogHeight, std::memory_order_relaxed);
				SetItemTooltip("How high the fog reaches. Drag, or double-click to type.");
				// its colour (what it scatters of what it takes, per channel: what it doesn't, it absorbs) and its phase's
				// asymmetry (see environment::kFogDefaultAnisotropy)
				std::array<float, 3> albedo{};
				for (size_t channelIt = 0; channelIt < albedo.size(); channelIt++)
					albedo[channelIt] = settings.fogAlbedo[channelIt].load(std::memory_order_relaxed);
				if (ColorEdit3("Fog Colour", albedo.data(), ImGuiColorEditFlags_Float))
					for (size_t channelIt = 0; channelIt < albedo.size(); channelIt++)
						settings.fogAlbedo[channelIt].store(std::clamp(albedo[channelIt], 0.0F, 1.0F), std::memory_order_relaxed);
				SetItemTooltip(
					"How much of the light the fog takes it scatters again, per colour (white, the default, scatters all of it): "
					"darker for smoke, tinted for coloured haze. How far one sees through it stays its visibility's.");
				float anisotropy = settings.fogAnisotropy.load(std::memory_order_relaxed);
				if (DragFloat("Fog Anisotropy", &anisotropy, 0.005F, 0.0F, gfx::environment::kFogMostAnisotropy, "%.3f", ImGuiSliderFlags_AlwaysClamp))
					settings.fogAnisotropy.store(anisotropy, std::memory_order_relaxed);
				SetItemTooltip(
					"How much more the fog scatters forward than sideways: 0 every way alike (thin mist lit around), 0.6 haze (the "
					"default), 0.9 droplets alone (a bright halo around a light behind it). Drag, or double-click to type.");
				// how finely its near volume is cut (Scene::Settings::fogQuality; 0 the rendering's quality's; SPEEDO_FOG_QUALITY)
				{
					static constexpr std::array<const char*, 3> kNames{"Low", "Medium", "High"};
					static_assert(kNames.size() == gfx::environment::kFogQualities.size());
					auto setting = settings.fogQuality.load(std::memory_order_relaxed);
					auto inEffect = App().GetScene().GetFogQuality();
					auto preview = std::format("{}{}", kNames[inEffect], setting == 0 ? " (default)" : "");
					if (BeginCombo("Fog Quality", preview.c_str()))
					{
						if (Selectable("The quality's default", setting == 0))
							settings.fogQuality.store(0, std::memory_order_relaxed);
						SetItemTooltip("What View > Quality is set to.");
						for (size_t qualityIt = 0; qualityIt < kNames.size(); qualityIt++)
						{
							const auto& quality = gfx::environment::kFogQualities[qualityIt];
							if (Selectable(kNames[qualityIt], setting == qualityIt + 1))
								settings.fogQuality.store(static_cast<uint8_t>(qualityIt + 1), std::memory_order_relaxed);
							SetItemTooltip("%u by %u cells across the view, %u slices deep.", quality.width, quality.height, quality.sliceCount);
						}
						EndCombo();
					}
					SetItemTooltip(
						"How finely a thick fog near the eye is cut into cells: finer for sharper shafts and tighter halos about "
						"the lamps, and costs more (the Fog Scattering pass's time goes by the cells' count).");
				}
				EndDisabled();
			}
			// its banks (Scene::Settings::fogBanks; docs/volumetrics-plan.md, step 6)
			// (each section's widgets in an ID scope of its own, so that a label may repeat in another: ImGui flags two widgets
			// of one ID as a conflict, and dragging one could move the other)
			if (CollapsingHeader("Fog Banks##Section"))
			{
				PushID("Fog Banks");
				BeginDisabled(!fog);
				bool banks = settings.fogBanks.load(std::memory_order_relaxed);
				if (SmallCheckbox("Fog Banks", &banks))
					settings.fogBanks.store(banks, std::memory_order_relaxed);
				SetItemTooltip(
					"A second layer of fog, low and dense, lying in banks and wisps over the ground rather than evenly, drifting with "
					"the wind: ground fog of a morning, mist in a meadow, banks between towers. With the fog.");
				BeginDisabled(!banks);
				dragBank(
					"Bank Visibility",
					settings.fogBankVisibility,
					0.5F,
					ui::kMinFogBankVisibility,
					ui::kMaxFogVisibility,
					"%.3g km",
					ImGuiSliderFlags_Logarithmic,
					"How far one sees within a bank at the ground: 0.1 km thick fog, 0.02 km a wall of it. Drag, or double-click to type.");
				dragBank(
					"Bank Height",
					settings.fogBankHeight,
					0.5F,
					ui::kMinFogHeight,
					ui::kMaxFogHeight,
					"%.3g m",
					ImGuiSliderFlags_Logarithmic,
					"How high the banks reach: their density falls by e over it. Drag, or double-click to type.");
				dragBank(
					"Bank Coverage",
					settings.fogBankCoverage,
					0.005F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"How much of the ground the banks cover: 0 none, 1 all of it. Drag, or double-click to type.");
				dragBank(
					"Bank Size",
					settings.fogBankSize,
					0.5F,
					ui::kMinFogBankSize,
					ui::kMaxFogBankSize,
					"%.3g m",
					ImGuiSliderFlags_Logarithmic,
					"How large the banks are across. Drag, or double-click to type.");
				EndDisabled();
				EndDisabled();
				PopID();
			}
			// the clouds (Scene::Settings::clouds; docs/volumetrics-plan.md, step 7), with the physical sky
			bool clouds = settings.clouds.load(std::memory_order_relaxed);
			if (CollapsingHeader("Clouds##Section", ImGuiTreeNodeFlags_DefaultOpen))
			{
				BeginDisabled(!skyLighting);
				if (SmallCheckbox("Clouds", &clouds))
					settings.clouds.store(clouds, std::memory_order_relaxed);
				SetItemTooltip("A layer of clouds over the scene, lit by the sun and the sky, drifting with the wind aloft. With the physical sky.");
				BeginDisabled(!clouds);
				// how finely they are marched (Scene::Settings::cloudQuality; 0 the rendering's quality's; SPEEDO_CLOUD_QUALITY)
				{
					static constexpr std::array<const char*, 4> kNames{"Low", "Medium", "High", "Ultra"};
					static_assert(kNames.size() == gfx::environment::kCloudQualities.size());
					auto setting = settings.cloudQuality.load(std::memory_order_relaxed);
					auto inEffect = App().GetScene().GetCloudQuality();
					auto preview = std::format("{}{}", kNames[inEffect], setting == 0 ? " (default)" : "");
					if (BeginCombo("Cloud Quality", preview.c_str()))
					{
						if (Selectable("The quality's default", setting == 0))
							settings.cloudQuality.store(0, std::memory_order_relaxed);
						SetItemTooltip("What View > Quality is set to.");
						for (size_t qualityIt = 0; qualityIt < kNames.size(); qualityIt++)
							if (Selectable(kNames[qualityIt], setting == qualityIt + 1))
								settings.cloudQuality.store(static_cast<uint8_t>(qualityIt + 1), std::memory_order_relaxed);
						EndCombo();
					}
					SetItemTooltip(
						"How finely the clouds are marched: higher shows the fine detail farther away and in finer shapes (small "
						"billows), with less grain, and costs more (the Clouds pass's time).");
				}
				bool cloudShadows = settings.cloudShadows.load(std::memory_order_relaxed);
				if (SmallCheckbox("Cloud Shadows", &cloudShadows))
					settings.cloudShadows.store(cloudShadows, std::memory_order_relaxed);
				SetItemTooltip(
					"The clouds shade the sun's (or the moon's) light: their shadows drift over the scene, and with Light Shafts the "
					"sun shines in shafts between them through the air and the fog.");
				dragBank(
					"Cloud Coverage",
					settings.cloudCoverage,
					0.005F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"How much of the sky the clouds cover: 0 clear, 1 overcast. Drag, or double-click to type.");
				dragBank(
					"Cloud Base",
					settings.cloudBase,
					0.02F,
					ui::kMinCloudBase,
					ui::kMaxCloudBase,
					"%.3g km",
					ImGuiSliderFlags_Logarithmic,
					"How high the clouds' base is over the ground. Drag, or double-click to type.");
				dragBank(
					"Cloud Thickness",
					settings.cloudThickness,
					0.02F,
					ui::kMinCloudThickness,
					ui::kMaxCloudThickness,
					"%.3g km",
					ImGuiSliderFlags_Logarithmic,
					"How deep the clouds' layer is: the tallest heaps reach its top. Drag, or double-click to type.");
				dragBank(
					"Cloud Visibility",
					settings.cloudVisibility,
					1.0F,
					ui::kMinCloudVisibility,
					ui::kMaxCloudVisibility,
					"%.3g m",
					ImGuiSliderFlags_Logarithmic,
					"How far one sees within a cloud: less for denser, darker clouds. Drag, or double-click to type.");
				EndDisabled();
				EndDisabled();
			}
			// their shape (Scene::Settings::cloudFormation and the rest)
			if (CollapsingHeader("Cloud Shape"))
			{
				BeginDisabled(!clouds || !skyLighting);
				dragBank(
					"Formation",
					settings.cloudFormation,
					0.005F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"From masses kilometers across (0) to separate cumulus heaps (1): toward 1 the masses wear away where no heap stands "
					"and gather on those that do. Drag, or double-click to type.");
				dragBank(
					"Heap Size",
					settings.cloudHeapSize,
					0.01F,
					ui::kMinCloudHeapSize,
					ui::kMaxCloudHeapSize,
					"%.3g km",
					ImGuiSliderFlags_Logarithmic,
					"How far apart the heaps stand, and so how large they are across. Drag, or double-click to type.");
				dragBank(
					"Heap Height",
					settings.cloudHeapHeight,
					0.01F,
					ui::kMinCloudHeapHeight,
					ui::kMaxCloudHeapHeight,
					"%.3g km",
					ImGuiSliderFlags_Logarithmic,
					"How tall a full heap rises over its base, within the layer's thickness: low for flat fair weather cumulus, high for "
					"towers. Drag, or double-click to type.");
				dragBank(
					"Irregularity",
					settings.cloudIrregularity,
					0.005F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"How irregular the heaps' outlines are: 0 round, 1 lumpy and run together with their neighbours. Drag, or double-click to type.");
				dragBank(
					"Billows",
					settings.cloudBillows,
					0.005F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"How deep the billows cut into a heap: 0 a smooth dome, 1 broken into separate puffs. Drag, or double-click to type.");
				dragBank(
					"Billow Size",
					settings.cloudBillowSize,
					0.01F,
					ui::kMinCloudBillowSize,
					ui::kMaxCloudBillowSize,
					"%.3g km",
					ImGuiSliderFlags_Logarithmic,
					"How large the billows are: the size at which their pattern repeats, the largest about a third of it. Drag, or "
					"double-click to type.");
				dragBank(
					"Detail",
					settings.cloudDetail,
					0.005F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"How much the fine noise erodes the clouds' surfaces: wisps under them, small billows over them. Drag, or double-click "
					"to type.");
				dragBank(
					"Edge Softness",
					settings.cloudSoftness,
					0.002F,
					ui::kMinCloudSoftness,
					ui::kMaxCloudSoftness,
					"%.3f",
					ImGuiSliderFlags_Logarithmic,
					"How gradually a cloud's edge fades in: low for crisp edges, high for hazy ones. Drag, or double-click to type.");
				EndDisabled();
			}
			// the ground plane (Scene::Settings::groundPlane: the wish, which every model opened follows): switched by loading
			// the model open again on it or off it, or with none by the plane alone (see Scene::SetGround), unless the scene
			// stands on the ocean, which takes the plane's place; and its pattern, which the installed plane follows at once
			if (CollapsingHeader("Ground##Section"))
			{
				ModelGround ground = App().GetScene().GetScenes().Read().Get().ground;
				bool onOcean = ground == ModelGround::kOcean;
				// (what the scene stands on, where it isn't the ocean: a model's conditions may have said otherwise than the
				// wish, see LoadAndInstallModel)
				bool plane = onOcean ? settings.groundPlane.load(std::memory_order_relaxed) : ground == ModelGround::kPlane;
				BeginDisabled(!gLoads.Empty());
				if (SmallCheckbox("Ground plane", &plane))
				{
					settings.groundPlane.store(plane, std::memory_order_relaxed);
					if (!onOcean)
						setGround("Ground plane", false);
				}
				SetItemTooltip(
					"A plane to the horizon, for the models' shadows and caustics to land on: under the model open (loaded again "
					"on it or off it, the views kept), or alone with none. The ocean takes its place while on.");
				EndDisabled();
				BeginDisabled(!plane);
				auto pattern = std::min<size_t>(settings.groundPattern.load(std::memory_order_relaxed), gfx::kGroundPatternNames.size() - 1);
				constexpr std::array kPatternLabels{"Checker", "Zigzag"};
				static_assert(kPatternLabels.size() == gfx::kGroundPatternNames.size());
				if (BeginCombo("Pattern", kPatternLabels[pattern]))
				{
					for (size_t patternIt = 0; patternIt < kPatternLabels.size(); patternIt++)
						if (Selectable(kPatternLabels[patternIt], patternIt == pattern))
							settings.groundPattern.store(static_cast<uint8_t>(patternIt), std::memory_order_relaxed);
					EndCombo();
				}
				SetItemTooltip("What is drawn on the plane: squares of a meter, or a zigzag's bands.");
				EndDisabled();
			}
			// the ocean (docs/ocean-plan.md): the scene's own, with a model open or none, in the ground plane's place under
			// one (switched by loading it again on the ocean, or off it, the views kept); and its waves' settings
			// (Scene::Settings::oceanFetch and the rest; the wind is the Wind section's)
			if (CollapsingHeader("Ocean##Section"))
			{
				PushID("Ocean");
				bool ocean = App().GetScene().GetScenes().Read().Get().ground == ModelGround::kOcean;
				BeginDisabled(!gLoads.Empty());
				if (SmallCheckbox("Ocean", &ocean))
					setGround("Ocean", ocean);
				SetItemTooltip(
					"The open sea: waves to the horizon, raised by the wind and a swell, moving in the scene's time. With a "
					"model open it takes the ground plane's place under it (the model is loaded again, the views kept); with "
					"none it is the sea alone.");
				EndDisabled();
				BeginDisabled(!ocean);
				dragBank(
					"Fetch",
					settings.oceanFetch,
					1.0F,
					ui::kMinOceanFetch,
					ui::kMaxOceanFetch,
					"%.3g km",
					ImGuiSliderFlags_Logarithmic,
					"How far the wind has blown over the sea: the farther, the higher and longer its waves, up to a fully developed "
					"sea. Drag, or double-click to type.");
				dragBank(
					"Depth",
					settings.oceanDepth,
					0.5F,
					0.0F,
					ui::kMaxOceanDepth,
					settings.oceanDepth.load(std::memory_order_relaxed) > 0.0F ? "%.3g m" : "Deep",
					ImGuiSliderFlags_Logarithmic,
					"How deep the water is: a shallow sea's waves are slower, shorter and lower. 0 deep. Drag, or double-click to type.");
				dragBank(
					"Sea Level",
					settings.oceanSeaLevel,
					0.05F,
					-ui::kMaxOceanDepth,
					ui::kMaxOceanDepth,
					"%.3g m",
					ImGuiSliderFlags_None,
					"How high the sea stands over the model's floor, where the ground plane would be: what the model holds under it is "
					"under the water. Drag, or double-click to type.");
				dragBank(
					"Swell",
					settings.oceanSwellHeight,
					0.02F,
					0.0F,
					ui::kMaxOceanSwellHeight,
					settings.oceanSwellHeight.load(std::memory_order_relaxed) > 0.0F ? "%.3g m" : "None",
					ImGuiSliderFlags_None,
					"The swell's significant height: long waves from a storm far away, beside the wind's own. Drag, or double-click "
					"to type.");
				BeginDisabled(settings.oceanSwellHeight.load(std::memory_order_relaxed) <= 0.0F);
				dragBank(
					"Swell Period",
					settings.oceanSwellPeriod,
					0.05F,
					ui::kMinOceanSwellPeriod,
					ui::kMaxOceanSwellPeriod,
					"%.3g s",
					ImGuiSliderFlags_None,
					"The time between the swell's crests: the longer, the longer and faster its waves. Drag, or double-click to type.");
				dragBank(
					"Swell Direction",
					settings.oceanSwellDirection,
					1.0F,
					-360.0F,
					360.0F,
					"%.0f deg",
					ImGuiSliderFlags_None,
					"Which way the swell travels: degrees from the scene's +x toward its +z. Drag, or double-click to type.");
				dragBank(
					"Swell Spread",
					settings.oceanSwellSpread,
					0.005F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"How widely the swell's directions spread: 0 long crests from far away, 1 as short as the wind's sea's. Drag, or "
					"double-click to type.");
				EndDisabled();
				dragBank(
					"Choppiness",
					settings.oceanChoppiness,
					0.005F,
					0.0F,
					ui::kMaxOceanChoppiness,
					"%.2f",
					ImGuiSliderFlags_None,
					"How far the water moves sideways with the waves: sharper crests and wider troughs. Drag, or double-click to type.");
				dragBank(
					"Chop",
					settings.oceanChop,
					0.02F,
					0.0F,
					world::ocean::kMostChop,
					"%.2f",
					ImGuiSliderFlags_None,
					"How steep the short waves riding the wind's sea are: their energy as a multiple of what its spectrum gives them. 1 is the "
					"spectrum's own; more crowds the sea with sharp crests. Drag, or double-click to type.");
				dragBank(
					"Foam",
					settings.oceanFoam,
					0.01F,
					0.0F,
					ui::kMaxOceanFoam,
					"%.2f",
					ImGuiSliderFlags_Logarithmic,
					"How much of the sea whitecaps cover, against what its wind makes on the open ocean (Monahan's measurements: about "
					"1% at 10 m/s, 4% at 15): 1 theirs, 0 none. They form where the waves' crests are sharpest. Drag, or double-click "
					"to type.");
				dragBank(
					"Whitecap Scale",
					settings.oceanWhitecapScale,
					0.05F,
					gfx::ocean::kLeastWhitecapScale,
					gfx::ocean::kMostWhitecapScale,
					"%.1f m",
					ImGuiSliderFlags_Logarithmic,
					"The shortest waves that break into whitecaps (their wavelength): shorter, more and smaller whitecaps, scattered "
					"over the sea; longer, fewer and larger ones, on the crests of the longest waves. The foam covers the same share "
					"of the sea either way. A rough sea breaks at a seventh of its peak wavelength at least. Drag, or double-click "
					"to type.");
				dragBank(
					"Break lead",
					settings.oceanBreakLead,
					0.01F,
					gfx::ocean::kLeastBreakLead,
					gfx::ocean::kMostBreakLead,
					"%.2f s",
					ImGuiSliderFlags_None,
					"How far ahead of where a wave breaks its foam and spray are drawn, as the time its crest takes to get there: "
					"more moves the white water forward, down the wave's front; under 0, behind the crest. Drag, or double-click to "
					"type.");
				dragBank(
					"Spray",
					settings.oceanSpray,
					0.01F,
					0.0F,
					gfx::ocean::kMostSpray,
					"%.2f",
					ImGuiSliderFlags_None,
					"How much spray the breaking whitecaps throw into the air, drops the wind carries off their crests: up to 1 more "
					"of them, above it thicker ones; 0 none. Drag, or double-click to type.");
				dragBank(
					"Spray height",
					settings.oceanSprayHeight,
					0.01F,
					0.0F,
					gfx::ocean::kMostSprayHeight,
					"%.2f",
					ImGuiSliderFlags_None,
					"How high the breaking whitecaps throw their spray: 0 along the water, more the higher. Drag, or double-click to "
					"type.");
				dragBank(
					"Froth",
					settings.oceanFroth,
					0.01F,
					0.0F,
					gfx::ocean::kMostFroth,
					"%.2f",
					ImGuiSliderFlags_None,
					"How much froth rides the breaking whitecaps, mounds of white water that roll on with them: more of them the "
					"higher; 0 none. Drag, or double-click to type.");
				dragBank(
					"Froth size",
					settings.oceanFrothSize,
					0.01F,
					gfx::ocean::kLeastFrothSize,
					gfx::ocean::kMostFrothSize,
					"%.2f",
					ImGuiSliderFlags_None,
					"How large the froth's mounds are: they cover the same share of a breaker, fewer of them the larger. Drag, or "
					"double-click to type.");
				dragBank(
					"Spray distance",
					settings.oceanSprayDistance,
					1.0F,
					gfx::ocean::kLeastSprayDistance,
					gfx::ocean::kMostSprayDistance,
					"%.0f m",
					ImGuiSliderFlags_Logarithmic,
					"How far from the camera the spray and the froth are drawn: they fade out over the outer half of it. Far off, "
					"and from high over the sea, the foam on the water is the breaker. Drag, or double-click to type.");
				dragBank(
					"Foam trails",
					settings.oceanFoamTrails,
					0.01F,
					0.0F,
					gfx::ocean::kMostFoamTrails,
					"%.2f",
					ImGuiSliderFlags_None,
					"How much foam the breakers leave behind them, their fresh wake and the lace and streaks that fade: a multiple "
					"of what their whitecaps leave (the wake at most whole); 0 none, the whitecaps alone. Drag, or double-click to "
					"type.");
				dragBank(
					"Trail blur",
					settings.oceanFoamTrailBlur,
					0.01F,
					0.0F,
					gfx::ocean::kMostFoamTrailBlur,
					"%.2f",
					ImGuiSliderFlags_None,
					"How soft the threads of that foam are: 0 distinct, more blurred. Drag, or double-click to type.");
				dragBank(
					"Trail curl",
					settings.oceanFoamTrailCurl,
					0.01F,
					0.0F,
					gfx::ocean::kMostFoamTrailCurl,
					"%.2f",
					ImGuiSliderFlags_None,
					"How much its threads curl into eddies, and its streaks meander: 0 straight. Drag, or double-click to type.");
				dragBank(
					"Trail streaks",
					settings.oceanFoamTrailStreaks,
					0.01F,
					0.0F,
					1.0F,
					"%.2f",
					ImGuiSliderFlags_None,
					"The least of that foam drawn out into long streaks along the wind: 0 by the wind alone, which draws none "
					"under 12 m/s and all of it from 28; 1 all of it at any wind. Drag, or double-click to type.");
				// the water's type (Jerlov's, see gfx::ocean::WaterColor)
				{
					auto water = settings.oceanWater.load(std::memory_order_relaxed);
					const auto& current = gfx::ocean::kWaterTypes[water < gfx::ocean::kWaterTypes.size() ? water : gfx::ocean::kDefaultWater];
					auto preview = std::format("{}: {}", current.name, current.description);
					if (BeginCombo("Water", preview.c_str()))
					{
						for (size_t waterIt = 0; waterIt < gfx::ocean::kWaterTypes.size(); waterIt++)
						{
							const auto& type = gfx::ocean::kWaterTypes[waterIt];
							auto label = std::format("{}: {}", type.name, type.description);
							if (Selectable(label.c_str(), waterIt == water))
								settings.oceanWater.store(static_cast<uint8_t>(waterIt), std::memory_order_relaxed);
						}
						EndCombo();
					}
					SetItemTooltip(
						"The water, by Jerlov's types: what it absorbs and scatters, which colors the light it gives back from under the "
						"surface. The open ocean's from the clearest (I) to the most turbid (III), navy to a brighter blue; the coastal "
						"waters' from the clearest (1C) to the most turbid (9C), teal to olive.");
				}
				bool causticsAbove = settings.oceanCausticsAbove.load(std::memory_order_relaxed);
				if (SmallCheckbox("Caustics Above", &causticsAbove))
					settings.oceanCausticsAbove.store(causticsAbove, std::memory_order_relaxed);
				SetItemTooltip(
					"The sun's light the waves reflect onto what is over the water: the light dancing under a pier's deck and on a "
					"hull. Off by default: it costs a few milliseconds a frame (the Ocean Light passes, twice the beams).");
				// how finely the Ocean Light volume is made (Scene::Settings::oceanLightQuality; 0 the rendering's quality's;
				// SPEEDO_OCEAN_LIGHT_QUALITY)
				{
					static constexpr std::array<const char*, 3> kNames{"Low", "Medium", "High"};
					static_assert(kNames.size() == gfx::ocean::kLightQualities.size());
					auto setting = settings.oceanLightQuality.load(std::memory_order_relaxed);
					auto inEffect = App().GetScene().GetOceanLightQuality();
					auto preview = std::format("{}{}", kNames[inEffect], setting == 0 ? " (default)" : "");
					if (BeginCombo("Caustics Quality", preview.c_str()))
					{
						if (Selectable("The quality's default", setting == 0))
							settings.oceanLightQuality.store(0, std::memory_order_relaxed);
						SetItemTooltip("What View > Quality is set to.");
						for (size_t qualityIt = 0; qualityIt < kNames.size(); qualityIt++)
						{
							const auto& quality = gfx::ocean::kLightQualities[qualityIt];
							if (Selectable(kNames[qualityIt], setting == qualityIt + 1))
								settings.oceanLightQuality.store(static_cast<uint8_t>(qualityIt + 1), std::memory_order_relaxed);
							SetItemTooltip(
								"%u level%s of %u by %u texels, %u slices deep%s.",
								quality.levelCount,
								quality.levelCount == 1 ? "" : "s",
								quality.size,
								quality.size,
								quality.sliceCount,
								quality.rays ? ", the scene's shadows traced" : ", the shadows over the water alone");
						}
						EndCombo();
					}
					SetItemTooltip(
						"How finely the sun's light under the water is made: the waves' caustics and the shadows in it. Finer for "
						"sharper caustics near the eye and the shafts of shadow under a hull, and costs more (the Ocean Light passes' "
						"time goes by the texels the beams are drawn into).");
				}
				// the waves' time (the scene's: going while the time advances), to scrub through while it stands still
				{
					double time = App().GetScene().GetOceanTime();
					if (DragScalar("Time", ImGuiDataType_Double, &time, 0.02F, nullptr, nullptr, "%.2f s"))
						settings.oceanTime.store(time, std::memory_order_relaxed);
					SetItemTooltip(
						"The waves' time, the scene's: it goes while the time advances (Advance Time), Time Speed times as fast. Drag "
						"through the waves' motion, or double-click to type a moment.");
				}
				EndDisabled();
				PopID();
			}
			PopItemWidth();
		}
		End();
	}

	// the ray traced features' options (View > Rendering Features > Ray Tracing...; the user's ask, 2026-11-24): each
	// feature, and its ray budget where it has one. every one traces through the device's ray queries where it has them and
	// through gfx's BVHs where it hasn't (a Mac by default), more slowly: the budgets' defaults go by which (the settings'
	// "the device's")
	static bool gShowRayTracing = []
	{
		const char* show = std::getenv("SPEEDO_SHOW_RAY_TRACING");
		return show != nullptr && std::string_view(show) == "1";
	}();
	// a switch of the ray queries' variant with a model installed (see gfx::Scene::Settings::hardwareRayQueries): the model
	// loaded again with the variant's structures, whose install switches the shaders with it
	if (App().GetScene().TakeModelReload())
		(void)gLoads.Enqueue("Ray queries", [](std::atomic_uint8_t& progress) { (void)App().GetScene().LoadModelAgain(progress); });
	// diagnostic: the variant switched once, the n-th frame after the scene is ready with nothing loading
	// (SPEEDO_RAY_QUERY_SWITCH_FRAME=<n>), to test the switch without the ui
	{
		static const int64_t kSwitchFrame = []
		{
			const char* frame = std::getenv("SPEEDO_RAY_QUERY_SWITCH_FRAME");
			return frame != nullptr ? std::strtoll(frame, nullptr, 10) : int64_t{-1};
		}();
		static int64_t gSwitchFrames = 0;
		if (kSwitchFrame >= 0 && App().GetScene().IsReady() && gLoads.Empty() && !App().GetScene().HasPendingInstalls() && gSwitchFrames++ == kSwitchFrame)
		{
			bool hardware = !App().GetScene().HasRayQueries() && App().GetScene().SupportsHardwareRayQueries();
			std::println("ray queries: switching to {} (SPEEDO_RAY_QUERY_SWITCH_FRAME)", hardware ? "hardware" : "software");
			App().GetScene().GetSettings().hardwareRayQueries.store(hardware ? 1 : 0, std::memory_order_relaxed);
		}
	}
	// diagnostic: the Ocean switch flipped the n-th frame after the scene is ready with nothing loading
	// (SPEEDO_OCEAN_SWITCH_FRAME=<n>, or several separated by commas: flipped at each), to test it without the ui
	{
		static const std::vector<int64_t> kSwitchFrames = []
		{
			std::vector<int64_t> frames;
			const char* list = std::getenv("SPEEDO_OCEAN_SWITCH_FRAME");
			for (auto frame : std::views::split(std::string_view(list != nullptr ? list : ""), ','))
				if (!frame.empty())
					frames.push_back(std::strtoll(std::string(std::string_view(frame)).c_str(), nullptr, 10));
			return frames;
		}();
		static int64_t gSwitchFrames = 0;
		if (!kSwitchFrames.empty() && App().GetScene().IsReady() && gLoads.Empty() && !App().GetScene().HasPendingInstalls() &&
			std::ranges::contains(kSwitchFrames, gSwitchFrames++))
		{
			bool ocean = App().GetScene().GetScenes().Read().Get().ground != ModelGround::kOcean;
			std::println("ocean: switching {} (SPEEDO_OCEAN_SWITCH_FRAME)", ocean ? "on" : "off");
			setGround("Ocean", ocean);
		}
	}
	if (gShowRayTracing)
	{
		{
			const auto* viewport = GetMainViewport();
			SetNextWindowPos(ImVec2(viewport->WorkPos.x + (GetFontSize() * 22.0F), viewport->WorkPos.y + (GetFontSize() * 1.5F)), ImGuiCond_FirstUseEver);
		}
		if (Begin("Ray Tracing", &gShowRayTracing, ImGuiWindowFlags_AlwaysAutoResize))
		{
			CloseOnEscape(gShowRayTracing);
			PushItemWidth(GetFontSize() * 12.0F);
			auto& settings = App().GetScene().GetSettings();
			bool rayQueries = App().GetScene().HasRayQueries();

			{
				// how the rays are traced: the device's ray tracing hardware (its ray queries, where it has them) or gfx's
				// BVHs (see gfx::Scene::Settings::hardwareRayQueries). a change compiles the shaders' other variant and loads
				// the model again with its structures
				bool supported = App().GetScene().SupportsHardwareRayQueries();
				bool switching = App().GetScene().IsSwitchingRayQueries();
				BeginDisabled(switching);
				if (BeginCombo("Ray Queries", switching ? "Switching..." : (rayQueries ? "Hardware" : "Software")))
				{
					BeginDisabled(!supported);
					if (Selectable("Hardware", rayQueries))
						settings.hardwareRayQueries.store(1, std::memory_order_relaxed);
					EndDisabled();
					SetItemTooltip("%s", supported ? "The gpu's ray tracing hardware." : "This gpu has no ray tracing hardware.");
					if (Selectable("Software", !rayQueries))
						settings.hardwareRayQueries.store(0, std::memory_order_relaxed);
					SetItemTooltip("Traced in the shaders: works on any gpu, more slowly.");
					EndCombo();
				}
				EndDisabled();
			}
			SeparatorText("Reflections");
			bool reflections = settings.tracedReflections.load(std::memory_order_relaxed);
			if (SmallCheckbox("Ray Traced Reflections", &reflections))
				settings.tracedReflections.store(reflections, std::memory_order_relaxed);
			// (a ray of each pixel's lobe up to a roughness of 0.45, fading into the indirect lighting's glossy reflection by
			// 0.6; SPEEDO_TRACED_REFLECTIONS=0 to start without)
			SetItemTooltip("Sharp reflections on shiny surfaces. Rougher surfaces use the indirect lighting's softer reflection.");
			{
				// a ray every how many pixels each way (see Scene::Settings::reflectionStride; 0 the device's; SPEEDO_REFLECTION_STRIDE).
				// through the BVHs, Bistro at night at 1440p took 64 ms a frame with every pixel, 14 with 1 in 4, 5 with 1 in
				// 16 (M4 Pro)
				static constexpr std::array kStrides{
					std::tuple{"Every pixel", 1U, "The sharpest, and the slowest."},
					std::tuple{"1 in 4 pixels", 2U, "About a quarter of the cost."},
					std::tuple{"1 in 16 pixels", 4U, "The fastest. A mirror's image is soft while the view moves, and sharpens when it stops."}};
				uint32_t setting = settings.reflectionStride.load(std::memory_order_relaxed);
				uint32_t stride = App().GetScene().GetReflectionStride();
				const char* shown = "?";
				for (auto [label, value, tooltip] : kStrides)
					if (value == stride)
						shown = label;
				auto preview = std::format("{}{}", shown, setting == 0 ? " (default)" : "");
				BeginDisabled(!reflections);
				if (BeginCombo("Reflection Rays", preview.c_str()))
				{
					if (Selectable("The device's default", setting == 0))
						settings.reflectionStride.store(0, std::memory_order_relaxed);
					SetItemTooltip("1 in 4 pixels with hardware ray queries, 1 in 16 pixels with software.");
					for (auto [label, value, tooltip] : kStrides)
					{
						if (Selectable(label, setting == value))
							settings.reflectionStride.store(value, std::memory_order_relaxed);
						SetItemTooltip("%s", tooltip);
					}
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip(
					"How many pixels trace a reflection ray each frame. Fewer is faster; a still view sharpens to the same "
					"result.");
			}
			{
				int32_t setting = settings.fragmentReflections.load(std::memory_order_relaxed);
				bool traced = App().GetScene().GetFragmentReflections();
				// (SPEEDO_FRAGMENT_REFLECTIONS; through the BVHs Bistro's windows at night took 19 ms a frame at 1440p, M4 Pro)
				static constexpr std::array kChoices{
					std::tuple{"The device's default", -1, "Traced with hardware ray queries, not with software."},
					std::tuple{"Traced", 1, "Sharp reflections on glass and other transparent surfaces."},
					std::tuple{"Not traced", 0, "The indirect lighting's and the environment's softer reflection."}};
				auto preview = std::format("{}{}", traced ? "Traced" : "Not traced", setting < 0 ? " (default)" : "");
				BeginDisabled(!reflections);
				if (BeginCombo("Transparent Surfaces", preview.c_str()))
				{
					for (auto [label, value, tooltip] : kChoices)
					{
						if (Selectable(label, setting == value))
							settings.fragmentReflections.store(value, std::memory_order_relaxed);
						SetItemTooltip("%s", tooltip);
					}
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip("Whether glass and other transparent surfaces get ray traced reflections too.");
			}
			// how many metals a traced path goes on off (see Scene::Settings::reflectionMetalBounceCount and
			// refractionMetalBounceCount; SPEEDO_REFLECTION_METAL_BOUNCE_COUNT, SPEEDO_REFRACTION_METAL_BOUNCE_COUNT), the
			// reflections' and the refractions' each
			auto metalBounces = [](const char* label, std::atomic<uint32_t>& setting, uint32_t fallback, bool enabled, const char* tooltip)
			{
				uint32_t count = setting.load(std::memory_order_relaxed);
				auto preview = std::format("{}{}", count, count == fallback ? " (default)" : "");
				BeginDisabled(!enabled);
				if (BeginCombo(label, preview.c_str()))
				{
					for (uint32_t value = 0; value <= SHADER_TYPES_METAL_BOUNCE_MOST; value++)
					{
						if (Selectable(std::format("{}{}", value, value == fallback ? " (default)" : "").c_str(), count == value))
							setting.store(value, std::memory_order_relaxed);
						if (value == 0)
							SetItemTooltip("A metal the path meets shows the indirect lighting's softer reflection.");
					}
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip("%s", tooltip);
			};
			metalBounces(
				"Metal Bounces##reflections",
				settings.reflectionMetalBounceCount,
				gfx::Scene::Settings::kDefaultReflectionMetalBounceCount,
				reflections,
				"How many metals a traced reflection goes on off: metals facing each other show each other's reflections and "
				"highlights. More is slower.");

			SeparatorText("Refractions");
			bool refractions = settings.tracedRefractions.load(std::memory_order_relaxed);
			if (SmallCheckbox("Ray Traced Refractions", &refractions))
				settings.tracedRefractions.store(refractions, std::memory_order_relaxed);
			SetItemTooltip("What glass and water show behind them, bent by refraction, including what is out of view.");
			bool shadows = settings.shadows.load(std::memory_order_relaxed);
			bool caustics = settings.caustics.load(std::memory_order_relaxed);
			{
				// how many glass surfaces a path goes through (see Scene::Settings::glassSurfaceCount; 0 the device's)
				uint32_t setting = settings.glassSurfaceCount.load(std::memory_order_relaxed);
				uint32_t count = App().GetScene().GetGlassSurfaceCount();
				auto preview = std::format("{}{}", count, setting == 0 ? " (default)" : "");
				BeginDisabled(!refractions && !caustics && !reflections);
				if (BeginCombo("Glass Surfaces", preview.c_str()))
				{
					if (Selectable("The device's default", setting == 0))
						settings.glassSurfaceCount.store(0, std::memory_order_relaxed);
					SetItemTooltip("8 with hardware ray queries, 4 with software.");
					for (uint32_t value = 1; value <= SHADER_TYPES_GLASS_SURFACE_MOST; value++)
						if (Selectable(std::format("{}", value).c_str(), setting == value))
							settings.glassSurfaceCount.store(value, std::memory_order_relaxed);
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip(
					"How many glass surfaces the refractions, the reflections and the caustics see through at most: a glass "
					"of water needs four, into the glass and the water and out of both; its ice and bubbles more.");
			}
			metalBounces(
				"Metal Bounces##refractions",
				settings.refractionMetalBounceCount,
				gfx::Scene::Settings::kDefaultRefractionMetalBounceCount,
				refractions,
				"How many metals a traced refraction goes on off: the metals behind glass show what they reflect, as the "
				"reference renders have them. Slow where glass shows mostly metal.");
			{
				// whether a path takes the reflection of every glass surface it goes into (see Scene::Settings::glassReflections)
				bool glassReflections = settings.glassReflections.load(std::memory_order_relaxed);
				BeginDisabled(!refractions && !reflections);
				if (SmallCheckbox("Every Surface's Reflection", &glassReflections))
					settings.glassReflections.store(glassReflections, std::memory_order_relaxed);
				EndDisabled();
				SetItemTooltip(
					"Whether the refractions and the reflections that go through glass take the reflection of every glass "
					"surface they meet, not only the first: the highlights on a glass's far side, as the reference renders "
					"have them. A ray each, slow where glass fills the view.");
			}
			bool solidTransmission = settings.solidTransmission.load(std::memory_order_relaxed);
			if (SmallCheckbox("Solid Transmission", &solidTransmission))
				settings.solidTransmission.store(solidTransmission, std::memory_order_relaxed);
			SetItemTooltip(
				"Glass the model doesn't give a thickness refracts as a solid rather than as a thin sheet, which bends "
				"nothing.");
			// (traced from the lights' shadow views: none without the shadows)
			if (SmallCheckbox("Caustics", &caustics, shadows))
				settings.caustics.store(caustics, std::memory_order_relaxed);
			SetItemTooltip("Light focused through glass and water onto what is behind them. Needs the shadows.");

			SeparatorText("Shadows");
			bool tracedShadows = settings.tracedShadows.load(std::memory_order_relaxed);
			if (SmallCheckbox("Ray Traced Shadows", &tracedShadows, shadows))
				settings.tracedShadows.store(tracedShadows, std::memory_order_relaxed);
			SetItemTooltip("Accurate soft shadows for the brightest lights (up to 4), softer the larger the light.");
			{
				bool everywhere = settings.tracedShadowsEverywhere.load(std::memory_order_relaxed);
				BeginDisabled(!shadows || !tracedShadows);
				if (BeginCombo("Shadow Rays", everywhere ? "Every pixel" : "Where unsure (default)"))
				{
					if (Selectable("Where unsure (default)", !everywhere))
						settings.tracedShadowsEverywhere.store(false, std::memory_order_relaxed);
					SetItemTooltip("Rays only along the shadows' edges, where they matter.");
					if (Selectable("Every pixel", everywhere))
						settings.tracedShadowsEverywhere.store(true, std::memory_order_relaxed);
					SetItemTooltip("A ray from every pixel: slower, for comparisons.");
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip("Which pixels trace shadow rays.");
			}
			PopItemWidth();
		}
		End();
	}

	// the global illumination's switches and options (View > Rendering Features > Global Illumination...): the emissive
	// lights, the indirect lighting and its options (what its rays meet, its surface cache, its near field and its
	// resolution), out of View's menu (the user's asks, 2026-11-18; the switches with them, 2026-11-25)
	static bool gShowGlobalIllumination = []
	{
		const char* show = std::getenv("SPEEDO_SHOW_GLOBAL_ILLUMINATION");
		return show != nullptr && std::string_view(show) == "1";
	}();
	if (gShowGlobalIllumination)
	{
		{
			const auto* viewport = GetMainViewport();
			SetNextWindowPos(ImVec2(viewport->WorkPos.x + (GetFontSize() * 22.0F), viewport->WorkPos.y + (GetFontSize() * 1.5F)), ImGuiCond_FirstUseEver);
		}
		if (Begin("Global Illumination", &gShowGlobalIllumination, ImGuiWindowFlags_AlwaysAutoResize))
		{
			CloseOnEscape(gShowGlobalIllumination);
			PushItemWidth(GetFontSize() * 12.0F);
			bool emissiveLights = App().GetScene().GetSettings().emissiveLights.load(std::memory_order_relaxed);
			if (SmallCheckbox("Emissive Lights", &emissiveLights))
				App().GetScene().GetSettings().emissiveLights.store(emissiveLights, std::memory_order_relaxed);
			SetItemTooltip("Glowing surfaces light the scene and cast shadows, as lights do. Off, only the indirect lighting picks up their glow.");
			SeparatorText("Indirect Lighting");
			bool indirectLighting = App().GetScene().GetSettings().indirectLighting.load(std::memory_order_relaxed);
			if (SmallCheckbox("Indirect Lighting", &indirectLighting))
				App().GetScene().GetSettings().indirectLighting.store(indirectLighting, std::memory_order_relaxed);
			SetItemTooltip("Light bounced off the surfaces: color bleeding, and darker interiors where the sky can't reach.");
			// its options, greyed out while it is off
			BeginDisabled(!indirectLighting);
			{
				// its quality (see Scene::Settings::giQuality; 0 the rendering's quality's; SPEEDO_GI_QUALITY): what the options below
				// that are left at their default are
				static constexpr std::array kQualityLabels{
					std::pair{"Low", "A coarser resolution, fewer rays and a rougher start while the light settles: for software ray tracing."},
					std::pair{"Medium", "The full resolution, with the final gather from every 4th pixel."},
					std::pair{"High", "The full resolution, with the final gather from every 2nd pixel: for hardware ray queries."}};
				static_assert(kQualityLabels.size() == gfx::gi::kQualities.size());
				auto setting = App().GetScene().GetSettings().giQuality.load(std::memory_order_relaxed);
				auto inEffect = static_cast<size_t>(&App().GetScene().GetGiQuality() - gfx::gi::kQualities.data());
				auto preview = std::format("{}{}", kQualityLabels[std::min(inEffect, kQualityLabels.size() - 1)].first, setting == 0 ? " (default)" : "");
				if (BeginCombo("Quality", preview.c_str()))
				{
					if (Selectable("The quality's default", setting == 0))
						App().GetScene().GetSettings().giQuality.store(0, std::memory_order_relaxed);
					SetItemTooltip("What View > Quality is set to.");
					for (size_t qualityIt = 0; qualityIt < kQualityLabels.size(); qualityIt++)
					{
						if (Selectable(kQualityLabels[qualityIt].first, setting == qualityIt + 1))
							App().GetScene().GetSettings().giQuality.store(static_cast<uint8_t>(qualityIt + 1), std::memory_order_relaxed);
						SetItemTooltip("%s", kQualityLabels[qualityIt].second);
					}
					EndCombo();
				}
				SetItemTooltip("Sets the resolution, the warm-up rays and the final gather's rays below where they are left at their default.");
			}
			{
				// how the probes' rays (and the voxels' shadow rays) find what they meet: the model's triangles through its
				// BVHs, or the voxels (see GiData::trace)
				bool traceTriangles = App().GetScene().GetSettings().traceTriangles.load(std::memory_order_relaxed);
				if (BeginCombo("Rays", traceTriangles ? "Triangles" : "Voxels"))
				{
					if (Selectable("Triangles", traceTriangles))
						App().GetScene().GetSettings().traceTriangles.store(true, std::memory_order_relaxed);
					SetItemTooltip("The rays hit the model's own triangles: more accurate, with light through narrow openings and cut-out leaves.");
					if (Selectable("Voxels", !traceTriangles))
						App().GetScene().GetSettings().traceTriangles.store(false, std::memory_order_relaxed);
					SetItemTooltip("The rays hit a blocky voxel copy of the scene: faster, coarser.");
					EndCombo();
				}
				SetItemTooltip("What the rays meet: the model's triangles, or the voxels.");
			}
			{
				// the last clip's voxels along the scene's longest axis (see gi::kResolutions): changing it voxelizes the
				// scene again
				// (0 the quality's, see Scene::Settings::giResolution)
				auto setting = App().GetScene().GetSettings().giResolution.load(std::memory_order_relaxed);
				auto shown = std::format("{}{}", App().GetScene().GetGiResolution(), setting == 0 ? " (default)" : "");
				if (BeginCombo("Resolution", shown.c_str()))
				{
					if (Selectable("The quality's default", setting == 0))
						App().GetScene().GetSettings().giResolution.store(0, std::memory_order_relaxed);
					for (auto resolution : gfx::gi::kResolutions)
						if (Selectable(std::format("{}", resolution).c_str(), setting == resolution))
							App().GetScene().GetSettings().giResolution.store(resolution, std::memory_order_relaxed);
					EndCombo();
				}
				SetItemTooltip("The detail of the indirect lighting. Higher catches light through narrower openings, but each step up about doubles its cost.");
			}
			bool surfaceCache = App().GetScene().GetSettings().giSurfaceCache.load(std::memory_order_relaxed);
			if (SmallCheckbox("Surface Cache", &surfaceCache))
				App().GetScene().GetSettings().giSurfaceCache.store(surfaceCache, std::memory_order_relaxed);
			SetItemTooltip("Finer indirect light on the surfaces, such as light through narrow openings. Uses more memory at higher resolutions.");
			{
				// where the surfaces' lookups take the surface cache's light from (see Scene::Settings::giWorldGrid)
				// (the world grid: 176 MB more, and 1.3 to 3.4 ms a frame more at 1080p in Sponza and Bistro)
				static constexpr std::array kLightStores{
					std::tuple{"Clipmap (default)", false, "Detail that follows the camera: finer near it, coarser farther away."},
					std::tuple{"World Grid", true, "Detail fixed in the world: steadier light while walking. Experimental: slower, and uses more memory."}};
				bool grid = App().GetScene().GetSettings().giWorldGrid.load(std::memory_order_relaxed);
				BeginDisabled(!surfaceCache);
				if (BeginCombo("Light Store", std::get<0>(kLightStores[grid ? 1 : 0])))
				{
					for (auto [label, value, tooltip] : kLightStores)
					{
						if (Selectable(label, grid == value))
							App().GetScene().GetSettings().giWorldGrid.store(value, std::memory_order_relaxed);
						SetItemTooltip("%s", tooltip);
					}
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip("Where the surface cache keeps its light.");
			}
			{
				// the rays a voxel traces an update while its cache warms up (see gi::kDefaultCacheWarmRayCount; 0 the
				// quality's, see Scene::Settings::giCacheWarmRayCount)
				uint32_t setting = App().GetScene().GetSettings().giCacheWarmRayCount.load(std::memory_order_relaxed);
				auto shown = std::format("{}{}", App().GetScene().GetGiCacheWarmRayCount(), setting == 0 ? " (default)" : "");
				BeginDisabled(!surfaceCache);
				if (BeginCombo("Warm-Up Rays", shown.c_str()))
				{
					if (Selectable("The quality's default", setting == 0))
						App().GetScene().GetSettings().giCacheWarmRayCount.store(0, std::memory_order_relaxed);
					for (auto count : gfx::gi::kCacheWarmRayCounts)
						if (Selectable(std::format("{}", count).c_str(), setting == count))
							App().GetScene().GetSettings().giCacheWarmRayCount.store(count, std::memory_order_relaxed);
					EndCombo();
				}
				EndDisabled();
				// (with 16 the first seconds are a quarter to nearly half less blotched, and the indirect lighting takes 1 to 3
				// ms a frame more in a small interior, 12 more in Sponza and 33 more in Bistro, 11 with 8)
				SetItemTooltip(
					"The rays used for the first seconds after loading or changing a light, while the light settles. More "
					"settle smoother, but slow those seconds down. Takes effect the next time the light settles.");
			}
			// (the near field's rays trace the triangles: with the voxels' rays it doesn't run, see Renderer's myGiNearOn)
			bool traced = App().GetScene().GetSettings().traceTriangles.load(std::memory_order_relaxed);
			bool nearField = App().GetScene().GetSettings().giNearField.load(std::memory_order_relaxed);
			if (SmallCheckbox("Near Field", &nearField, traced))
				App().GetScene().GetSettings().giNearField.store(nearField, std::memory_order_relaxed);
			bool nearOn = traced && nearField;
			SetItemTooltip("Smooth darkening where surfaces meet, without blocky artifacts. Needs Rays: Triangles.");
			{
				float contact = App().GetScene().GetSettings().giNearContact.load(std::memory_order_relaxed);
				BeginDisabled(!nearOn);
				if (DragFloat("Near Field Contact", &contact, 0.05F, 0.0F, gfx::gi::kMaxNearContact, "%.2f voxels", ImGuiSliderFlags_AlwaysClamp))
					App().GetScene().GetSettings().giNearContact.store(contact, std::memory_order_relaxed);
				EndDisabled();
				SetItemTooltip(
					"How far from where surfaces meet the near field reaches (%.1f by default). Drag, or double-click to type.",
					static_cast<double>(gfx::gi::kDefaultNearContact));
			}
			{
				// every how many pixels each way the near field's rays are traced (see GiData::nearStride)
				// (every 2nd: 1.3 to 3.2 ms more a frame at the benchmark poses)
				static constexpr std::array kNearStrides{
					std::tuple{"Every 2nd pixel", 2U, "Finer at thin features, slower."},
					std::tuple{"Every 4th pixel", 4U, "Faster (the default)."}};
				uint32_t stride = App().GetScene().GetSettings().giNearStride.load(std::memory_order_relaxed);
				const char* shown = "?";
				for (auto [label, value, tooltip] : kNearStrides)
					if (value == stride)
						shown = label;
				BeginDisabled(!nearOn);
				if (BeginCombo("Near Field Rays", shown))
				{
					for (auto [label, value, tooltip] : kNearStrides)
					{
						if (Selectable(label, stride == value))
							App().GetScene().GetSettings().giNearStride.store(value, std::memory_order_relaxed);
						SetItemTooltip("%s", tooltip);
					}
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip("How many of the pixels trace the near field's rays.");
			}
			{
				bool temporal = App().GetScene().GetSettings().giNearTemporal.load(std::memory_order_relaxed);
				if (SmallCheckbox("Near Field Over Frames", &temporal, nearOn))
					App().GetScene().GetSettings().giNearTemporal.store(temporal, std::memory_order_relaxed);
				SetItemTooltip("Blends the near field over several frames: smoother, but it lags a little when the light changes.");
			}
			{
				// the final gather (see GiData::nearGather): the near field's passes with rays as far as they go, their light
				// all of the opaque surfaces' indirect light; it traces the triangles as the near field does
				bool gather = App().GetScene().GetSettings().giGather.load(std::memory_order_relaxed);
				if (SmallCheckbox("Final Gather", &gather, traced))
					App().GetScene().GetSettings().giGather.store(gather, std::memory_order_relaxed);
				SetItemTooltip(
					"Each pixel gathers its indirect light with rays instead of reading the light stored around it: no blocky "
					"patches or light leaking at junctions, a little noisier while moving. On by default. Needs Rays: Triangles.");
				// a ray every how many pixels each way (see Scene::Settings::giGatherStride; 0 the quality's;
				// SPEEDO_GI_GATHER_STRIDE)
				static constexpr std::array kGatherStrides{
					std::tuple{"Every pixel", 1U, "Finest, slowest."},
					std::tuple{"Every 2nd pixel", 2U, "A quarter of the rays."},
					std::tuple{"Every 4th pixel", 4U, "Fastest, coarsest."}};
				uint32_t setting = App().GetScene().GetSettings().giGatherStride.load(std::memory_order_relaxed);
				uint32_t stride = App().GetScene().GetGatherStride();
				const char* shown = "?";
				for (auto [label, value, tooltip] : kGatherStrides)
					if (value == stride)
						shown = label;
				auto preview = std::format("{}{}", shown, setting == 0 ? " (default)" : "");
				BeginDisabled(!(traced && gather));
				if (BeginCombo("Final Gather Rays", preview.c_str()))
				{
					if (Selectable("The quality's default", setting == 0))
						App().GetScene().GetSettings().giGatherStride.store(0, std::memory_order_relaxed);
					SetItemTooltip("Every 2nd pixel at High, every 4th at Medium and Low.");
					for (auto [label, value, tooltip] : kGatherStrides)
					{
						if (Selectable(label, setting == value))
							App().GetScene().GetSettings().giGatherStride.store(value, std::memory_order_relaxed);
						SetItemTooltip("%s", tooltip);
					}
					EndCombo();
				}
				EndDisabled();
				SetItemTooltip("How many of the pixels trace the final gather's rays.");
			}
			EndDisabled();
			PopItemWidth();
		}
		End();
	}

	InternalDrawBrowser();
	// the test assets' download: offered on a first launch, and its progress (see testassets.h)
	testassets::Draw();

	// the models of an archive with several (see LoadAndInstallArchive)
	static std::optional<ArchiveChoice> gShownArchiveChoice;
	if (!gShownArchiveChoice)
	{
		std::scoped_lock lock(gArchiveChoiceMutex);
		if (gArchiveChoice)
		{
			gShownArchiveChoice = std::move(gArchiveChoice);
			gArchiveChoice.reset();
			OpenPopup("Load Model");
		}
	}
	if (BeginPopupModal("Load Model", nullptr, ImGuiWindowFlags_AlwaysAutoResize))
	{
		const auto& choice = *gShownArchiveChoice;
		Text("%s holds %zu models:", choice.archive.c_str(), choice.models.size());

		constexpr float kListHeight = 300.0F;
		std::optional<std::filesystem::path> chosen;
		if (BeginChild("Models", ImVec2(0.0F, kListHeight), ImGuiChildFlags_AutoResizeX | ImGuiChildFlags_Borders))
		{
			for (const auto& model : choice.models)
				if (Selectable(model.lexically_relative(choice.directory).string().c_str()))
					chosen = model;
		}
		EndChild();

		if (chosen)
			(void)gLoads.Enqueue(
				chosen->filename().string(),
				[&rhi, path = chosen->string(), ground = choice.ground](std::atomic_uint8_t& progress)
				{ LoadAndInstallModel(rhi, path, progress, ground, LoadChoice::kAsk); });

		bool all = Button("All, side by side");
		if (all)
		{
			std::vector<std::string> paths;
			for (const auto& model : choice.models)
				paths.push_back(model.string());
			(void)gLoads.Enqueue(
				choice.archive,
				[paths = std::move(paths), ground = choice.ground](std::atomic_uint8_t& progress)
				{ App().GetScene().LoadModels(paths, progress, {}, ModelArrangement::kSideBySide, ground); });
		}
		SameLine();

		// escape cancels too (see CloseOnEscape)
		if (chosen || all || Button("Cancel") || Shortcut(ImGuiKey_Escape))
		{
			gShownArchiveChoice.reset();
			CloseCurrentPopup();
		}
		EndPopup();
	}

	// the material variants of a model opened (see LoadAndInstallModel): which to open it with, a copy of it for each laid
	// out to compare (see Scene::LoadVariants), and how: all of its variants by default, one behind the other (the user's
	// call), not its default materials (often one of them); one alone opens the file with it
	static std::optional<VariantChoice> gShownVariantChoice;
	static std::vector<bool> gChosenVariants; // the default materials, then the file's variants
	static bool gVariantsBehind = true;
	if (!gShownVariantChoice)
	{
		std::scoped_lock lock(gVariantChoiceMutex);
		if (gVariantChoice)
		{
			gShownVariantChoice = std::move(gVariantChoice);
			gVariantChoice.reset();
			gChosenVariants.assign(gShownVariantChoice->variants.size() + 1, true);
			gChosenVariants.front() = false;
			gVariantsBehind = true;
			OpenPopup("Variants");
		}
	}
	if (BeginPopupModal("Variants", nullptr, ImGuiWindowFlags_AlwaysAutoResize))
	{
		const auto& choice = *gShownVariantChoice;
		auto file = std::filesystem::path(choice.filePath).filename().string();
		Text("%s has %zu material variants. Open it with:", file.c_str(), choice.variants.size());
		for (size_t slot = 0; slot < gChosenVariants.size(); slot++)
		{
			PushID(static_cast<int>(slot));
			bool chosen = gChosenVariants[slot];
			if (SmallCheckbox(slot == 0 ? "Default materials" : choice.variants[slot - 1].c_str(), &chosen))
				gChosenVariants[slot] = chosen;
			PopID();
		}
		if (SmallButton("All"))
			std::ranges::fill(gChosenVariants, true);
		SameLine();
		if (SmallButton("None"))
			std::ranges::fill(gChosenVariants, false);

		std::vector<std::optional<uint32_t>> variants;
		for (size_t slot = 0; slot < gChosenVariants.size(); slot++)
			if (gChosenVariants[slot])
				variants.push_back(slot == 0 ? std::nullopt : std::optional<uint32_t>(static_cast<uint32_t>(slot - 1)));
		Separator();
		// how several are laid out, a copy each
		BeginDisabled(variants.size() < 2);
		if (RadioButton("Behind each other", gVariantsBehind))
			gVariantsBehind = true;
		SameLine();
		if (RadioButton("Side by side", !gVariantsBehind))
			gVariantsBehind = false;
		EndDisabled();

		BeginDisabled(variants.empty());
		bool open = Button("Open");
		EndDisabled();
		if (open)
			(void)gLoads.Enqueue(
				variants.size() > 1	  ? std::format("{} ({} variants)", file, variants.size())
				: variants.front() ? std::format("{} ({})", file, choice.variants[*variants.front()])
									  : std::format("{} (default materials)", file),
				[path = choice.filePath,
				 variants,
				 arrangement = gVariantsBehind ? ModelArrangement::kBehindEachOther : ModelArrangement::kSideBySide,
				 ground = choice.ground](std::atomic_uint8_t& progress)
				{ App().GetScene().LoadVariants(std::vector(variants.size(), path), variants, std::nullopt, progress, arrangement, ground); });
		SameLine();

		// escape cancels too (see CloseOnEscape)
		if (open || Button("Cancel") || Shortcut(ImGuiKey_Escape))
		{
			gShownVariantChoice.reset();
			CloseCurrentPopup();
		}
		EndPopup();
	}

	auto resourcePath = std::get<std::filesystem::path>(core::Application::Get()->GetEnv().variables["ResourcePath"]);

	if (gShowAbout)
	{
		// the application's icon (scripts/package/make-icons.ps1 renders it), loaded the first time the window opens: a
		// 256 pixel png, decoded in a millisecond. without it (a resource directory that lacks it) the window has no icon
		if (!myAboutIcon && !myAboutIconTried)
		{
			myAboutIconTried = true;
			if (auto icon = LoadUiImage(resourcePath / "icons" / "speedo.png"))
				myAboutIcon = std::move(*icon);
			else
				std::println(stderr, "About: no icon, {}", icon.error());
		}

		if (Begin("About Speedo", &gShowAbout, ImGuiWindowFlags_AlwaysAutoResize))
		{
			CloseOnEscape(gShowAbout);
			// the icon beside the text, as tall as its six lines
			if (myAboutIcon)
			{
				const float side = GetTextLineHeightWithSpacing() * 6.0F; //NOLINT(readability-magic-numbers)
				ImGui::Image(myAboutIcon->GetTexRef(), ImVec2(side, side));
				SameLine();
			}
			BeginGroup();
			Text("Speedo %d.%d.%d", speedo::version::Major, speedo::version::Minor, speedo::version::Patch);
			TextDisabled("A real-time renderer and asset viewer, on Vulkan, Metal and D3D12.");
			Separator();
			auto name = device.GetName();
			Text("GPU: %.*s", static_cast<int>(name.size()), name.data());
			// the graphics api this copy of the client runs (SPEEDO_GRAPHICS_API, see client/capi.cpp)
			constexpr const char* kApiName = gfx::kGraphicsApi == kD3D12 ? "D3D12" : gfx::kGraphicsApi == kMetal ? "Metal" : "Vulkan";
			Text("Graphics API: %s", kApiName);
#if (SPEEDO_GRAPHICS_VALIDATION_LEVEL > 0)
			Text("Build: debug (validation on)");
#elif (SPEEDO_PROFILING_LEVEL > 0)
			Text("Build: profile");
#else
			Text("Build: release");
#endif
			EndGroup();
		}
		End();
	}


	// automation: SPEEDO_AUTOLOAD_MODEL (a model, or a zip archive or directory, whose models are loaded side by side)
	// and SPEEDO_AUTOLOAD_IMAGE (an image, on the default material) name files to load at startup, absolute or relative to
	// the resource directory, through the same load + install path as the "File" menu (SPEEDO_AUTOLOAD_SCENE=<index>: a
	// gltf model's scene, as View > Scene loads it). with
	// SPEEDO_AUTOLOAD_EXIT=<frames>, the application exits that many frames after the loads have finished (see
	// scripts/assettest.ps1).
	static std::vector<core::Future<void>> gAutoLoads;
	static std::optional<uint32_t> gAutoLoadExitFrames;
	// SPEEDO_CAMERA=<x>,<y>,<z>,<pitch>,<yaw> (world space, degrees): where the views look from once the autoloads are
	// installed (the model's install frames them first), for measurements and screenshots; SPEEDO_CAMERA=frame frames the
	// model, as a view's camera's Frame Model does (a model with cameras starts looking through its first)
	static std::optional<std::array<float, 5>> gAutoCamera;
	// SPEEDO_CAMERA_VIEWS=<x,y,z,pitch,yaw>[;...]: views 1 and on placed apart, after SPEEDO_CAMERA placed them all (view 0 its
	// pose): split screen's cameras, each where it is, for what follows one view only (the shadows, the indirect lighting)
	static std::vector<std::array<float, 5>> gAutoViewCameras;
	// SPEEDO_CAMERA_VIEWS=around: views 1 and on turned about the scene's center, 360 degrees over the views apart, after
	// SPEEDO_CAMERA placed them (or the model is framed): split screen's views apart for any model (the regression's)
	static bool gAutoViewsAround = false;
	// the views' grid a pose pasted names (SPEEDO_LAYOUT, 1x1 where it names none), for the layout's section below
	static std::optional<std::array<uint32_t, 2>> gPastedLayout;
	static bool gAutoFrame = false;
	// the camera's sensor and focal length the variables or a pasted pose name (see ui::ApplyCameraVariables), applied with
	// the camera once the model is in
	static std::optional<ui::AutoLens> gAutoLens;
	// what moves as a pasted pose has it (SPEEDO_ANIMATION, SPEEDO_ANIMATION_TIME: paused at that time; a pose that names
	// no time plays), applied with the camera once the model is in (its install starts its animation over; the variables
	// at startup are the install's own, see Scene)
	struct AutoAnimation
	{
		std::optional<size_t> selected = 0; // none: the rest pose
		std::optional<double> time;
	};
	static std::optional<AutoAnimation> gAutoAnimation;
	// SPEEDO_LIGHT_SIZES=<light>=<size>[,...]: the model's lights' sizes (as View > Lights sets them: a directional light's
	// angular radius in degrees, a point or spot light's radius), once it is installed (which clears them)
	static std::vector<std::pair<size_t, float>> gAutoLightSizes;
	static bool gAutoCameraAfterModel = false; // wait for the model's install (on the draw thread), which frames the views
	// (or, with no model named, for the scene to stand on what is asked of it alone, the sea or the ground plane, which
	// frames them over it: SPEEDO_OCEAN=1, or the plane by default)
	static std::optional<ModelGround> gAutoGround;
	// SPEEDO_CAMERA_TURN=<degrees per second>: the views turn about the vertical axis once the autoloads have installed
	// (after SPEEDO_CAMERA's placement), for comparing renders and timings with a camera that moves
	static float gAutoTurn = 0.0F;
	static float gAutoWalk = 0.0F; // SPEEDO_CAMERA_WALK=<units per second>: forward, as the turn
	static bool gAutoTurning = false;
	// SPEEDO_CAMERA_PATH=<x>,<y>,<z>,<pitch>,<yaw>[;...]: the views placed at each pose in turn, one per drawn frame, from
	// the frame after SPEEDO_CAMERA's placement, and kept at the last: an exact, repeatable move (the walk and the turn go
	// by the frame time), to compare a view arrived at with one started at
	static std::vector<std::array<float, 5>> gAutoPath;
	static bool gAutoPathFollowed = false;
	// a pose: x, y, z, pitch, yaw, separated by commas, up to the end or a semicolon
	auto parsePose = [](const char*& it) -> std::optional<std::array<float, 5>>
	{
		std::array<float, 5> values{};
		size_t count = 0;
		for (; count < values.size() && *it != '\0' && *it != ';'; count++)
		{
			char* end = nullptr;
			values[count] = std::strtof(it, &end);
			if (end == it)
				break;
			it = *end == ',' ? end + 1 : end;
		}
		if (count != values.size())
			return std::nullopt;
		return values;
	};
	// SPEEDO_CAMERA_VIEWS' poses, separated by ;, and SPEEDO_LAYOUT's grid (1x1, 1x2, 2x1 or 2x2)
	auto parseViewPoses = [&parsePose](const char* text) -> std::optional<std::vector<std::array<float, 5>>>
	{
		std::vector<std::array<float, 5>> poses;
		for (const char* it = text; *it != '\0';)
		{
			auto pose = parsePose(it);
			if (!pose)
				return std::nullopt;
			poses.push_back(*pose);
			it += *it == ';' ? 1 : 0;
		}
		return poses;
	};
	auto parseLayout = [](std::string_view text) -> std::optional<std::array<uint32_t, 2>>
	{
		if (text.size() == 3 && text[1] == 'x' && (text[0] == '1' || text[0] == '2') && (text[2] == '1' || text[2] == '2'))
			return std::array<uint32_t, 2>{static_cast<uint32_t>(text[0] - '0'), static_cast<uint32_t>(text[2] - '0')};
		return std::nullopt;
	};
	if (static bool gAutoLoadDone = false; !gAutoLoadDone)
	{
		gAutoLoadDone = true;

		// queued as separate loads, which run concurrently
		// a zip archive loads all of its models, side by side
		mesh::ImportOptions autoLoadOptions;
		if (const char* scene = std::getenv("SPEEDO_AUTOLOAD_SCENE"); scene != nullptr && *scene != '\0')
			autoLoadOptions.scene = std::strtoull(scene, nullptr, 10);
		if (const char* variant = std::getenv("SPEEDO_AUTOLOAD_VARIANT"); variant != nullptr && *variant != '\0')
			autoLoadOptions.variant = std::strtoull(variant, nullptr, 10);
		// the autoloaded model's own conditions, where it comes with them (see windowedapplication::ReadModelConditions: the
		// glTF research set's, or a camera's), under the variables set: the variables a lookup takes first, then the
		// conditions'
		auto autoConditions = ui::AutoLoadConditions(std::getenv("SPEEDO_AUTOLOAD_MODEL"), resourcePath);
		if (autoConditions)
		{
			std::string list;
			for (const auto& [name, value] : autoConditions->variables)
				list += std::format(" {}={}", name, value);
			std::println("the model's conditions (its conversion.yaml, or its camera and water line), under the variables set:{}", list);
		}
		// a variable set empty is unset, as everywhere the client reads them (PowerShell's Start-Process hands a child the
		// variables its script cleared as empty ones: visualtest.ps1's research checks lost their conditions' environment
		// and exposure to the checks before them, 2026-11-23)
		auto autoLookup = [&autoConditions](const char* name) -> const char*
		{
			if (const char* value = std::getenv(name); value != nullptr && *value != '\0')
				return value;
			return autoConditions ? autoConditions->Get(name) : nullptr;
		};
		// what it stands on (see ModelGround, ui::AutoLoadGround): the ocean with SPEEDO_OCEAN=1 or for a model made for
		// the sea, else the ground plane unless SPEEDO_GROUND_PLANE=0
		auto autoLoadGround = ui::AutoLoadGround(autoLookup);
		// SPEEDO_AUTOLOAD_VARIANTS=<all|indices and default, comma separated>: its models' variants laid out (see
		// ui::LoadAutoModel and ui::ParseVariants: a model file's, several files', or a folder's or a zip archive's), one
		// behind the other unless SPEEDO_AUTOLOAD_ARRANGEMENT says
		const char* autoLoadVariants = std::getenv("SPEEDO_AUTOLOAD_VARIANTS");
		std::string variants = autoLoadVariants != nullptr ? autoLoadVariants : "";
		if (const char* autoLoadModel = std::getenv("SPEEDO_AUTOLOAD_MODEL"); autoLoadModel != nullptr && *autoLoadModel != '\0')
			gAutoLoads.emplace_back(gLoads.Enqueue(
				autoLoadModel,
				[&rhi,
				 load = std::make_shared<ui::AutoModelLoad>(ui::AutoModelLoad{
					 .paths = ui::AutoLoadPaths(autoLoadModel, resourcePath),
					 .options = autoLoadOptions,
					 .arrangement = ui::AutoLoadArrangement(std::getenv("SPEEDO_AUTOLOAD_ARRANGEMENT")),
					 .ground = autoLoadGround,
					 .variants = variants})](std::atomic_uint8_t& progress) { ui::LoadAutoModel(rhi, *load, progress); }));
		// with no model to load, the ground alone (see Scene::SetGround): the sea, or the ground plane, as above
		else if (autoLoadGround != ModelGround::kNone)
		{
			gAutoLoads.emplace_back(gLoads.Enqueue(
				autoLoadGround == ModelGround::kOcean ? "Ocean" : "Ground plane",
				[autoLoadGround](std::atomic_uint8_t& progress) { (void)App().GetScene().SetGround(autoLoadGround, progress); }));
			gAutoGround = autoLoadGround;
		}
		// the settings a pose names (see ui::ApplyPoseSettings: the tonemapper, the exposure, the shadows, the emissive
		// lights, the indirect lighting, temporal upscaling, the debug view, the environment's rotation and intensity and the
		// sky's sun), as View sets them; SPEEDO_GI_DEBUG=<n> first, the indirect lighting's n-th debug view, as GiData::debug
		// numbers them, which SPEEDO_DEBUG_VIEW takes over from
		if (const char* giDebug = std::getenv("SPEEDO_GI_DEBUG"); giDebug != nullptr && *giDebug != '\0')
			if (auto index = static_cast<uint32_t>(std::strtoul(giDebug, nullptr, 10)); index > 0 && SHADER_TYPES_DEBUG_VIEW_GI_FIRST + index - 1 < SHADER_TYPES_DEBUG_VIEW_GI_END)
				App().GetScene().GetSettings().debugView.store(SHADER_TYPES_DEBUG_VIEW_GI_FIRST + index - 1, std::memory_order_relaxed);
		// (what the model's conditions set kept, to put back as another model is opened: see UndoModelConditions)
		ui::ConditionsRecord autoRecord{.conditions = autoConditions ? &*autoConditions : nullptr, .toDefaults = true};
		// (the quality the user chose last, View > Quality, where SPEEDO_QUALITY names none)
		App().GetScene().GetSettings().quality.store(SavedQuality(), std::memory_order_relaxed);
		ui::ApplyPoseSettings(App().GetScene().GetSettings(), autoLookup, false, &autoRecord);
		ui::ApplyPoseMoment(App().GetScene(), autoLookup, false);
		gAutoLens = ui::ApplyCameraVariables([](const char* name) -> const char* { return std::getenv(name); }, false);
		// the unit SPEEDO_UNITS or SPEEDO_METERS_PER_UNIT names is the autoloaded model's (see ChooseSceneUnit: set and
		// remembered for its file as it installs)
		if ((std::getenv("SPEEDO_UNITS") != nullptr || std::getenv("SPEEDO_METERS_PER_UNIT") != nullptr) && std::getenv("SPEEDO_AUTOLOAD_MODEL") != nullptr)
			windowedapplication::ChooseSceneUnit(App().GetScene().GetSettings().metersPerUnit.load(std::memory_order_relaxed));
		if (const char* culling = std::getenv("SPEEDO_CULLING"); culling != nullptr && std::string_view(culling) == "0")
			App().GetScene().GetSettings().culling.store(false, std::memory_order_relaxed);
		if (const char* clustered = std::getenv("SPEEDO_CLUSTERED_LIGHTS"); clustered != nullptr && std::string_view(clustered) == "0")
			App().GetScene().GetSettings().clusteredLights.store(false, std::memory_order_relaxed);
		if (const char* merge = std::getenv("SPEEDO_MERGE_LIGHTS"); merge != nullptr && std::string_view(merge) == "0")
			App().GetScene().GetSettings().mergeLights.store(false, std::memory_order_relaxed);
		// the environment: SPEEDO_AUTOLOAD_ENVIRONMENT's panorama (or the model's conditions'), else the sky
		std::optional<std::string> environmentPath;
		if (const char* autoLoadEnvironment = autoLookup("SPEEDO_AUTOLOAD_ENVIRONMENT"); autoLoadEnvironment != nullptr && *autoLoadEnvironment != '\0')
			environmentPath = ui::EnvironmentSource(autoLoadEnvironment, resourcePath);
		windowedapplication::KeepPoseConditions(autoRecord, autoConditions, environmentPath, autoLookup("SPEEDO_AUTOLOAD_ENVIRONMENT"));
		gAutoLoads.emplace_back(gLoads.Enqueue(
			environmentPath.value_or("Physical sky"),
			[environmentPath](std::atomic_uint8_t& progress) { windowedapplication::LoadSceneEnvironment(environmentPath, progress); }));
		if (const char* autoLoadImage = std::getenv("SPEEDO_AUTOLOAD_IMAGE"); autoLoadImage != nullptr && *autoLoadImage != '\0')
			gAutoLoads.emplace_back(gLoads.Enqueue(
				autoLoadImage,
				[&rhi, path = (resourcePath / autoLoadImage).string()](std::atomic_uint8_t& progress)
				{ App().GetScene().LoadImage(path, progress); }));
		if (const char* autoLoadExit = std::getenv("SPEEDO_AUTOLOAD_EXIT"); autoLoadExit != nullptr && *autoLoadExit != '\0')
			gAutoLoadExitFrames = static_cast<uint32_t>(std::strtoul(autoLoadExit, nullptr, 10));
		if (const char* turn = std::getenv("SPEEDO_CAMERA_TURN"); turn != nullptr && *turn != '\0')
			gAutoTurn = glm::radians(std::strtof(turn, nullptr));
		if (const char* walk = std::getenv("SPEEDO_CAMERA_WALK"); walk != nullptr && *walk != '\0')
			gAutoWalk = std::strtof(walk, nullptr);
		// either waits for the model's install, which frames the views (a big model's installs frames after its load is
		// ready: Bistro's came after 30 frames of placements), as SPEEDO_AUTOLOAD_EXIT's count does; with no model, for
		// the sea alone
		const char* model = std::getenv("SPEEDO_AUTOLOAD_MODEL");
		gAutoCameraAfterModel = (model != nullptr && *model != '\0') || gAutoGround.has_value();
		if (const char* camera = std::getenv("SPEEDO_CAMERA"); camera != nullptr && std::string_view(camera) == "frame")
			gAutoFrame = true;
		else if (camera != nullptr && *camera != '\0')
		{
			const char* it = camera;
			if (auto values = parsePose(it))
			{
				gAutoCamera = values;
				const char* model = std::getenv("SPEEDO_AUTOLOAD_MODEL");
				gAutoCameraAfterModel = (model != nullptr && *model != '\0') || gAutoGround.has_value();
			}
			else
				std::println(stderr, "SPEEDO_CAMERA: expected x,y,z,pitch,yaw, got {}", camera);
		}
		if (const char* views = std::getenv("SPEEDO_CAMERA_VIEWS"); views != nullptr && *views != '\0')
		{
			if (std::string_view(views) == "around")
			{
				gAutoViewsAround = true;
				gAutoFrame = !gAutoCamera;
				const char* model = std::getenv("SPEEDO_AUTOLOAD_MODEL");
				gAutoCameraAfterModel = (model != nullptr && *model != '\0') || gAutoGround.has_value();
			}
			else if (auto poses = parseViewPoses(views))
				gAutoViewCameras = std::move(*poses);
			else
				std::println(stderr, "SPEEDO_CAMERA_VIEWS: expected x,y,z,pitch,yaw[;...] or around, got {}", views);
		}
		if (const char* sizes = std::getenv("SPEEDO_LIGHT_SIZES"); sizes != nullptr && *sizes != '\0')
			for (const char* it = sizes; *it != '\0';)
			{
				char* end = nullptr;
				auto light = static_cast<size_t>(std::strtoul(it, &end, 10));
				if (end == it || *end != '=')
				{
					std::println(stderr, "SPEEDO_LIGHT_SIZES: expected <light>=<size>[,...], got {}", sizes);
					gAutoLightSizes.clear();
					break;
				}
				it = end + 1;
				float size = std::strtof(it, &end);
				gAutoLightSizes.emplace_back(light, size);
				it = *end == ',' ? end + 1 : end;
			}
		// SPEEDO_CAMERA_RECORD=<file>: the first view's pose every frame, written there as SPEEDO_CAMERA_PATH=@<file> reads
		// them (see Views::RecordPath)
		if (const char* record = std::getenv("SPEEDO_CAMERA_RECORD"); record != nullptr && *record != '\0')
			myViews->RecordPath(record);
		// SPEEDO_CAMERA_PATH=<x,y,z,pitch,yaw>[;...], or @<file> of them (separated by ; or lines), which an environment
		// variable on Windows can't hold more than 32767 characters of: a still pose repeated for 1200 frames is 50000
		if (const char* path = std::getenv("SPEEDO_CAMERA_PATH"); path != nullptr && *path != '\0')
		{
			std::string text = path;
			if (text.front() == '@')
			{
				if (auto file = core::file::Map(text.substr(1)))
					text.assign(reinterpret_cast<const char*>(file->data()), file->size());
				else
				{
					std::println(stderr, "SPEEDO_CAMERA_PATH: couldn't read {}", text.substr(1));
					text.clear();
				}
			}
			for (const char* it = text.c_str();;)
			{
				while (*it == ';' || std::isspace(static_cast<unsigned char>(*it)) != 0)
					it++;
				if (*it == '\0')
					break;
				auto pose = parsePose(it);
				if (!pose)
				{
					std::println(stderr, "SPEEDO_CAMERA_PATH: expected x,y,z,pitch,yaw[;...], got {}", path);
					gAutoPath.clear();
					break;
				}
				gAutoPath.push_back(*pose);
			}
		}
	}

	// the model a pasted pose loads (its file, as the scene names it once installed, its scene and variant), which its
	// camera waits for; at startup, any
	struct AutoModel
	{
		std::vector<std::string> filePaths; // a file, folder or archive, or several files as one (a layout's, its copies')
		ModelArrangement arrangement = ModelArrangement::kSideBySide;
		uint32_t scene = 0;
		std::optional<uint32_t> variant;
		ModelGround ground = ModelGround::kNone;
		std::vector<std::optional<uint32_t>> layout; // its variants laid out (see Scene::SceneState::layout)
	};
	static std::optional<AutoModel> gAutoModel;
	static std::optional<uint64_t> gAutoLoadsReadyFrame;
	constexpr uint32_t kAutoCameraRepeatCount = 30;
	static uint32_t gAutoCameraRepeats = kAutoCameraRepeatCount;
	auto modelIs = [](const AutoModel& model)
	{
		auto scenes = App().GetScene().GetScenes().Read();
		if (!model.layout.empty())
			return scenes.Get().layout == model.layout && scenes.Get().filePaths == model.filePaths && scenes.Get().arrangement == model.arrangement &&
				   scenes.Get().current == model.scene && scenes.Get().ground == model.ground;
		bool files = model.filePaths.size() > 1 ? scenes.Get().filePaths == model.filePaths && scenes.Get().arrangement == model.arrangement
												: scenes.Get().filePath == model.filePaths.front();
		return files && scenes.Get().layout.empty() && scenes.Get().current == model.scene && scenes.Get().variant == model.variant &&
			   scenes.Get().ground == model.ground;
	};

	// a pose pasted (Edit > Paste Scene, ctrl/cmd+shift+v): its settings (those it doesn't name back to their
	// defaults, which Copy Scene leaves out), its model and environment where they aren't the ones installed (no model
	// named keeps the installed one), the window's framebuffer at its size (unless fullscreen), and its camera, placed as
	// SPEEDO_CAMERA's once those are in: a view reported as a pose recreated exactly, to look at and mark
	if (auto text = [] { std::scoped_lock lock(ui::gPastedPoseMutex); return std::exchange(ui::gPastedPose, std::nullopt); }())
	{
		if (auto pose = ui::ParsePose(*text))
		{
			std::println("Paste Scene: {}", *text);
			auto& scene = App().GetScene();
			// the pose's model's own conditions (see windowedapplication::ReadModelConditions) under what the pose names
			auto poseConditions = ui::AutoLoadConditions(pose->Get("SPEEDO_AUTOLOAD_MODEL"), resourcePath);
			auto poseLookup = [&pose, &poseConditions](const char* name) -> const char*
			{
				if (const char* value = pose->Get(name))
					return value;
				return poseConditions ? poseConditions->Get(name) : nullptr;
			};
			// (what its model's conditions set kept, to put back as another model is opened: see UndoModelConditions)
			ui::ConditionsRecord poseRecord{.conditions = poseConditions ? &*poseConditions : nullptr, .toDefaults = true};
			ui::ApplyPoseSettings(scene.GetSettings(), poseLookup, true, &poseRecord);
			ui::ApplyPoseMoment(scene, poseLookup, true);
			gAutoLens = ui::ApplyCameraVariables([&pose](const char* name) { return pose->Get(name); }, true);
			gAutoCameraAfterModel = false;
			gAutoGround.reset();
			gAutoModel.reset();
			if (const char* model = pose->Get("SPEEDO_AUTOLOAD_MODEL"))
			{
				mesh::ImportOptions options;
				if (const char* index = pose->Get("SPEEDO_AUTOLOAD_SCENE"))
					options.scene = std::strtoull(index, nullptr, 10);
				if (const char* variant = pose->Get("SPEEDO_AUTOLOAD_VARIANT"))
					options.variant = std::strtoull(variant, nullptr, 10);
				std::string variants = pose->Get("SPEEDO_AUTOLOAD_VARIANTS") != nullptr ? pose->Get("SPEEDO_AUTOLOAD_VARIANTS") : "";
				auto paths = ui::AutoLoadPaths(model, resourcePath);
				auto arrangement = ui::AutoLoadArrangement(pose->Get("SPEEDO_AUTOLOAD_ARRANGEMENT"));
				AutoModel wanted{
					.filePaths = paths,
					.arrangement = arrangement.value_or(ModelArrangement::kSideBySide),
					.scene = static_cast<uint32_t>(options.scene.value_or(0)),
					.variant = options.variant ? std::optional<uint32_t>(static_cast<uint32_t>(*options.variant)) : std::nullopt,
					.ground = ui::AutoLoadGround(poseLookup)};
				// its models' variants laid out, which a pose names by their files (see InternalCopyScene: a folder's or an
				// archive's are loaded again, their names being no file)
				if (!variants.empty() && std::ranges::all_of(paths, [](const std::string& path) { return mesh::IsModelFile(path); }))
				{
					if (auto copies = ui::LayOutVariants(paths, variants); copies.filePaths.size() == 1)
						wanted.variant = copies.variants.front();
					else if (!copies.filePaths.empty())
					{
						wanted.filePaths = std::move(copies.filePaths);
						wanted.arrangement = arrangement.value_or(ModelArrangement::kBehindEachOther);
						wanted.layout = std::move(copies.variants);
					}
				}
				// the unit the pose names (SPEEDO_UNITS, SPEEDO_METERS_PER_UNIT) is its model's: chosen for it as it installs
				// (see ChooseSceneUnit), or remembered for it now where it is the one installed
				bool unitNamed = pose->Get("SPEEDO_UNITS") != nullptr || pose->Get("SPEEDO_METERS_PER_UNIT") != nullptr;
				if (!modelIs(wanted))
				{
					gAutoLoads.emplace_back(gLoads.Enqueue(
						model,
						[&rhi,
						 load = std::make_shared<ui::AutoModelLoad>(ui::AutoModelLoad{
							 .paths = paths, .options = options, .arrangement = arrangement, .ground = wanted.ground, .variants = variants})](
							std::atomic_uint8_t& progress) { ui::LoadAutoModel(rhi, *load, progress); }));
					gAutoModel = std::move(wanted);
					gAutoCameraAfterModel = true;
					gAutoLoadsReadyFrame.reset();
					if (unitNamed)
						windowedapplication::ChooseSceneUnit(scene.GetSettings().metersPerUnit.load(std::memory_order_relaxed));
				}
				else if (unitNamed)
					windowedapplication::RememberUnit(
						scene.GetScenes().Read().Get().filePath, scene.GetSettings().metersPerUnit.load(std::memory_order_relaxed));
			}
			// no model named: the model open is kept (or none), put on what the pose says it stands on where it doesn't
			else if (auto wanted = ui::AutoLoadGround(poseLookup); wanted != scene.GetScenes().Read().Get().ground)
			{
				gAutoLoads.emplace_back(gLoads.Enqueue(
					wanted == ModelGround::kOcean ? "Ocean" : "Ground plane",
					[wanted](std::atomic_uint8_t& progress) { (void)App().GetScene().SetGround(wanted, progress); }));
				gAutoGround = wanted;
				gAutoCameraAfterModel = true;
				gAutoLoadsReadyFrame.reset();
			}
			std::string environment;
			if (const char* named = poseLookup("SPEEDO_AUTOLOAD_ENVIRONMENT"))
				environment = ui::EnvironmentSource(named, resourcePath);
			windowedapplication::KeepPoseConditions(
				poseRecord, poseConditions, environment.empty() ? std::nullopt : std::optional(environment), poseLookup("SPEEDO_AUTOLOAD_ENVIRONMENT"));
			if (environment != windowedapplication::EnvironmentAsked())
			{
				auto path = environment.empty() ? std::nullopt : std::optional<std::string>(environment);
				gAutoLoads.emplace_back(gLoads.Enqueue(
					path.value_or("Physical sky"),
					[path](std::atomic_uint8_t& progress) { windowedapplication::LoadSceneEnvironment(path, progress); }));
			}
			if (pose->windowSize && !GetWindows().empty())
			{
				const auto& state = GetWindows().front().GetState();
				auto [width, height] = *pose->windowSize;
				if (state.fullscreenEnabled != 0U)
					std::println("Paste Scene: the window is fullscreen, so not {}x{}", width, height);
				else if (static_cast<uint32_t>(static_cast<float>(state.width) * state.xscale) != width ||
						 static_cast<uint32_t>(static_cast<float>(state.height) * state.yscale) != height)
				{
					auto window = GetCurrentWindow();
					int screenWidth = static_cast<int>(std::lround(static_cast<float>(width) / state.xscale));
					int screenHeight = static_cast<int>(std::lround(static_cast<float>(height) / state.yscale));
					RequestWindowChange([this, window, screenWidth, screenHeight] { SetWindowSize(window, screenWidth, screenHeight); });
				}
			}
			gAutoAnimation = AutoAnimation{};
			if (const char* index = pose->Get("SPEEDO_ANIMATION"); index != nullptr && *index != '\0')
				gAutoAnimation->selected =
					std::string_view(index) == "none" ? std::nullopt : std::optional<size_t>(std::strtoull(index, nullptr, 10));
			if (const char* time = pose->Get("SPEEDO_ANIMATION_TIME"); time != nullptr && *time != '\0')
				gAutoAnimation->time = std::strtod(time, nullptr);
			const char* camera = pose->Get("SPEEDO_CAMERA");
			gAutoCamera.reset();
			gAutoFrame = std::string_view(camera) == "frame";
			if (const char* it = camera; !gAutoFrame)
			{
				gAutoCamera = parsePose(it);
				if (!gAutoCamera)
					std::println(stderr, "Paste Scene: SPEEDO_CAMERA: expected x,y,z,pitch,yaw, got {}", camera);
			}
			// split screen's grid and its other views' cameras, each placed with view 0 (see SPEEDO_CAMERA_VIEWS)
			gAutoViewCameras.clear();
			gAutoViewsAround = false;
			if (const char* views = pose->Get("SPEEDO_CAMERA_VIEWS"); views != nullptr && *views != '\0')
			{
				if (auto poses = parseViewPoses(views))
					gAutoViewCameras = std::move(*poses);
				else
					std::println(stderr, "Paste Scene: SPEEDO_CAMERA_VIEWS: expected x,y,z,pitch,yaw[;...], got {}", views);
			}
			const char* layout = pose->Get("SPEEDO_LAYOUT");
			gPastedLayout = layout != nullptr ? parseLayout(layout) : std::array<uint32_t, 2>{1, 1};
			if (!gPastedLayout)
				std::println(stderr, "Paste Scene: SPEEDO_LAYOUT: expected 1x1, 1x2, 2x1 or 2x2, got {}", layout);
			gAutoCameraRepeats = kAutoCameraRepeatCount;
		}
		else
			std::println(stderr, "Paste Scene: the clipboard holds no scene (SPEEDO_CAMERA=... as Copy Scene writes it): {}", *text);
	}

	// the scene's unit, as a model installs (see windowedapplication::ResolveSceneUnit)
	windowedapplication::ResolveSceneUnit();

	// the autoloaded model installed (its file named by the scene; a pasted pose's, that one; with none named, the scene
	// standing on the ground asked for), or given up on 600 drawn
	// frames after the loads were ready: one that failed never installs, and the run must still end (and report it)
	bool autoLoadsReady = std::ranges::all_of(gAutoLoads, [](const auto& load) { return load.IsReady(); });
	if (autoLoadsReady && !gAutoLoadsReadyFrame)
		gAutoLoadsReadyFrame = gDrawnFrameCount.load(std::memory_order_relaxed);
	constexpr uint64_t kInstallWaitFrameCount = 600;
	bool sceneInstalled = gAutoGround
							  ? App().GetScene().GetScenes().Read().Get().ground == *gAutoGround
							  : (gAutoModel ? modelIs(*gAutoModel) : !App().GetScene().GetScenes().Read().Get().filePath.empty());
	bool modelInstalled = !gAutoCameraAfterModel || sceneInstalled ||
						  (gAutoLoadsReadyFrame && gDrawnFrameCount.load(std::memory_order_relaxed) > *gAutoLoadsReadyFrame + kInstallWaitFrameCount);
	// SPEEDO_RUN_TIMINGS: the automation's milestones, each once
	auto runTiming = [](bool& done, bool reached, std::string_view what)
	{
		if (!done && reached)
		{
			done = true;
			core::RunTiming(std::string(what));
		}
	};
	if (core::RunTimings())
	{
		static std::vector<bool> gAutoLoadTimed;
		gAutoLoadTimed.resize(gAutoLoads.size());
		for (size_t loadIt = 0; loadIt < gAutoLoads.size(); loadIt++)
		{
			bool done = gAutoLoadTimed[loadIt];
			runTiming(done, gAutoLoads[loadIt].IsReady(), std::format("autoload {} of {} ready", loadIt + 1, gAutoLoads.size()));
			gAutoLoadTimed[loadIt] = done;
		}
		static bool gModelInstalledTimed = false;
		runTiming(gModelInstalledTimed, autoLoadsReady && modelInstalled, "the autoloads ready, the model installed");
		static bool gSceneReadyTimed = false;
		runTiming(gSceneReadyTimed, myScene && myScene->IsReady(), "the scene ready (its shaders loaded, the compute pipelines made)");
	}
	if (!gAutoLightSizes.empty() && autoLoadsReady && modelInstalled && !App().GetScene().GetScenes().Read().Get().filePath.empty())
	{
		auto sizes = App().GetScene().GetLightSizes().Write();
		auto& set = sizes.Get();
		for (auto [light, size] : gAutoLightSizes)
		{
			if (set.size() <= light)
				set.resize(light + 1, std::numeric_limits<float>::quiet_NaN());
			set[light] = size;
		}
		gAutoLightSizes.clear();
	}
	if ((gAutoCamera || gAutoFrame || gAutoLens) && autoLoadsReady && modelInstalled)
	{
		if (gAutoFrame)
		{
			// on the draw thread, as the Camera menu does
			rhi.drawCalls.enqueue([this](QueueRecorder& /*graphics*/) { myViews->UseSceneCamera(std::nullopt); });
		}
		else if (gAutoCamera)
		{
			// on the draw thread too, after the install (which frames the views, or sets the model's camera), and for a
			// few frames: the install may be queued after the scene names its file
			auto values = *gAutoCamera;
			rhi.drawCalls.enqueue(
				[this, values, views = gAutoViewCameras](QueueRecorder& /*graphics*/)
				{
					myViews->Place(glm::vec3(values[0], values[1], values[2]), glm::vec3(glm::radians(values[3]), glm::radians(values[4]), 0.0F));
					for (size_t viewIt = 0; viewIt < views.size(); viewIt++)
						myViews->Place(viewIt + 1, glm::vec3(views[viewIt][0], views[viewIt][1], views[viewIt][2]), glm::vec3(glm::radians(views[viewIt][3]), glm::radians(views[viewIt][4]), 0.0F));
				});
		}
		// and split screen's views turned apart (after the placement or the framing, in the draw calls' order on this thread)
		if (gAutoViewsAround)
		{
			rhi.drawCalls.enqueue(
				[this](QueueRecorder& /*graphics*/)
				{
					auto grid = myViews->GetGrid();
					auto viewCount = static_cast<size_t>(grid.x) * grid.y;
					for (size_t viewIt = 1; viewIt < viewCount; viewIt++)
						myViews->Orbit(glm::two_pi<float>() * static_cast<float>(viewIt) / static_cast<float>(viewCount), 0.0F, viewIt);
				});
		}
		// and the sensor and the focal length named (after the placement or the framing, which set the field of view)
		if (gAutoLens)
		{
			rhi.drawCalls.enqueue([this, lens = *gAutoLens](QueueRecorder& /*graphics*/) { lens.Apply(*myViews); });
		}
		// and what moves where a pasted pose has it, held there (each of these frames, as the camera: the install starts
		// the animation over)
		if (gAutoAnimation)
		{
			auto animation = App().GetScene().GetAnimation().Write();
			auto& state = animation.Get();
			if (!state.names.empty())
			{
				state.selected = gAutoAnimation->selected ? std::optional<size_t>(std::min(*gAutoAnimation->selected, state.names.size() - 1)) : std::nullopt;
				state.previous.reset();
				state.fade = gfx::Scene::AnimationState::kCrossfade;
				state.playing = !gAutoAnimation->time;
				if (gAutoAnimation->time)
					state.time = *gAutoAnimation->time;
			}
		}
		if (--gAutoCameraRepeats == 0)
		{
			gAutoCamera.reset();
			gAutoFrame = false;
			gAutoLens.reset();
			gAutoAnimation.reset();
		}
	}
	if (!gAutoPath.empty() && !gAutoPathFollowed && !gAutoCamera && !gAutoFrame && autoLoadsReady && modelInstalled)
	{
		// placed by the views as they upload, a pose a frame (draw calls from the ui's frames needn't run in their order:
		// the queue keeps it per thread only, and the ui's frames run on any of the executor's)
		std::vector<std::pair<glm::vec3, glm::vec3>> poses;
		for (const auto& values : gAutoPath)
			poses.emplace_back(glm::vec3(values[0], values[1], values[2]), glm::vec3(glm::radians(values[3]), glm::radians(values[4]), 0.0F));
		myViews->FollowPath(std::move(poses));
		gAutoPathFollowed = true;
		core::RunTiming(std::format("the camera path of {} poses started", gAutoPath.size()));
	}
	if (core::RunTimings())
	{
		static bool gCameraPlacedTimed = false;
		runTiming(gCameraPlacedTimed, !gAutoCamera && !gAutoFrame && autoLoadsReady && modelInstalled, "the camera placed");
		static bool gPathEndTimed = false;
		runTiming(gPathEndTimed, gAutoPathFollowed && !myViews->OnPath(), "the camera path ended");
	}
	// (once the scene is installed: the autoloaded model, or with none the ground alone)
	if ((gAutoTurn != 0.0F || gAutoWalk != 0.0F) && std::ranges::all_of(gAutoLoads, [](const auto& load) { return load.IsReady(); }) && sceneInstalled)
	{
		// from the frame after the placement
		if (gAutoTurning && !gAutoCamera && !gAutoFrame)
			myViews->Turn(gAutoTurn * ImGui::GetIO().DeltaTime, gAutoWalk * ImGui::GetIO().DeltaTime);
		gAutoTurning = true;
	}

	// SPEEDO_PRESENTATION_TEST=<step>[;<step>...]: what View > Presentation and alt+enter do, a step every
	// SPEEDO_PRESENTATION_STEP_FRAMES (20) drawn frames once the autoloads are installed (scripts/assettest.ps1
	// -Presentation): fullscreen (in or out, as alt+enter), fullscreen=exclusive|borderless|native (how it goes in next),
	// present=fifo|fifo_relaxed|mailbox|immediate, images=<count> (both as the menu: a mode the surface hasn't is skipped),
	// size=<width>x<height> (the window's, in screen coordinates), monitor=<index> (the window centered on it, glfw's
	// order: the primary first). the exit (SPEEDO_AUTOLOAD_EXIT) counts from the last
	// step, and the run fails (traps) if no frame is drawn for 10 seconds meanwhile: a switch used to hang
	struct PresentationTest
	{
		std::vector<std::string> steps;
		size_t next = 0;
		uint64_t stepFrame = 0;
		uint64_t stepFrameCount = 20;
		uint64_t lastDrawn = 0;
		std::chrono::steady_clock::time_point lastProgress = std::chrono::steady_clock::now();
	};
	static PresentationTest gPresentationTest = []
	{
		PresentationTest test;
		if (const char* steps = std::getenv("SPEEDO_PRESENTATION_TEST"); steps != nullptr)
			for (auto step : std::string_view(steps) | std::views::split(';'))
				if (!step.empty())
					test.steps.emplace_back(std::string_view(step));
		if (const char* frames = std::getenv("SPEEDO_PRESENTATION_STEP_FRAMES"); frames != nullptr && *frames != '\0')
			test.stepFrameCount = std::max(1UL, std::strtoul(frames, nullptr, 10));
		return test;
	}();
	if (!gPresentationTest.steps.empty() && autoLoadsReady && modelInstalled && !gAutoCamera && !gAutoFrame)
	{
		auto& test = gPresentationTest;
		auto drawn = gDrawnFrameCount.load(std::memory_order_relaxed);
		auto now = std::chrono::steady_clock::now();
		if (drawn != test.lastDrawn)
		{
			test.lastDrawn = drawn;
			test.lastProgress = now;
		}
		using namespace std::chrono_literals;
		ENSUREF(
			now - test.lastProgress < 10s, "SPEEDO_PRESENTATION_TEST: no frame drawn for 10 s after step {} ({})", test.next,
			test.next > 0 ? test.steps[test.next - 1] : std::string("none"));
		if (test.next < test.steps.size() && drawn >= test.stepFrame + test.stepFrameCount)
		{
			const auto& step = test.steps[test.next++];
			test.stepFrame = drawn;
			std::println("SPEEDO_PRESENTATION_TEST: step {} of {}, {}", test.next, test.steps.size(), step);
			std::fflush(stdout);
			auto value = [&step](std::string_view name) -> std::optional<std::string_view>
			{
				if (step.starts_with(name) && step.size() > name.size() && step[name.size()] == '=')
					return std::string_view(step).substr(name.size() + 1);
				return std::nullopt;
			};
			auto window = GetCurrentWindow();
			if (step == "fullscreen")
				RequestToggleFullscreen(window);
			else if (auto mode = value("fullscreen"))
				GetWindow(window).GetState().fullscreenMode = *mode == "borderless" ? FULLSCREEN_MODE_BORDERLESS
															  : *mode == "native"   ? FULLSCREEN_MODE_NATIVE
																					: FULLSCREEN_MODE_EXCLUSIVE;
			else if (auto present = value("present"))
			{
				auto request = UnpackPresentation(myPresentation.load(std::memory_order_relaxed));
				request.mode = *present == "immediate"	  ? rhi::PresentationMode::kImmediate
							   : *present == "mailbox"	  ? rhi::PresentationMode::kMailbox
							   : *present == "fifo_relaxed" ? rhi::PresentationMode::kFifoRelaxed
															: rhi::PresentationMode::kFifo;
				if ((request.modes & (1U << static_cast<uint32_t>(request.mode))) != 0)
					myPresentationRequest.store(PackPresentation(request), std::memory_order_relaxed);
				else
					std::println("SPEEDO_PRESENTATION_TEST: the surface has no {}", *present);
			}
			else if (auto images = value("images"))
			{
				auto request = UnpackPresentation(myPresentation.load(std::memory_order_relaxed));
				request.imageCount = static_cast<uint32_t>(std::strtoul(std::string(*images).c_str(), nullptr, 10));
				myPresentationRequest.store(PackPresentation(request), std::memory_order_relaxed);
			}
			else if (auto monitor = value("monitor"))
			{
				auto index = static_cast<uint32_t>(std::strtoul(std::string(*monitor).c_str(), nullptr, 10));
				RequestWindowChange([this, window, index] { MoveWindowToMonitor(window, index); });
			}
			else if (auto size = value("size"))
			{
				int width = 0;
				int height = 0;
				if (std::sscanf(std::string(*size).c_str(), "%dx%d", &width, &height) == 2 && width > 0 && height > 0)
					RequestWindowChange([this, window, width, height] { SetWindowSize(window, width, height); });
				else
					std::println(stderr, "SPEEDO_PRESENTATION_TEST: expected size=<width>x<height>, got {}", step);
			}
			else
				std::println(stderr, "SPEEDO_PRESENTATION_TEST: unknown step {}", step);
		}
	}
	bool presentationTestDone = gPresentationTest.next == gPresentationTest.steps.size() &&
								gDrawnFrameCount.load(std::memory_order_relaxed) >= gPresentationTest.stepFrame + gPresentationTest.stepFrameCount;

	// the installs are queued to the draw thread when the loads finish, so they have happened a frame later. the count is
	// of drawn frames (the ui thread's run ahead of them), from when the views are placed (SPEEDO_CAMERA), after the model's
	// install: a big model's came late in a count of the ui's frames from the loads, and a capture showed the frame before
	// the placement
	static std::optional<uint64_t> gAutoLoadExitStart;
	// nor while the scene's passes wait for their graphics pipelines, not drawing the model meanwhile (a first run after a
	// shader change makes them for seconds), nor while a load's install waits to be bound (an environment's uploads: the
	// first frames of a run that imported its panorama drew the sky before it, a capture of them lit as by another
	// environment, 2026-11-11): counted from when all of that is done
	bool sceneSettled = true;
	if (myScene)
	{
		if (auto [created, count] = myScene->GetGraphicsPipelineProgress(); created < count)
			sceneSettled = false;
		if (myScene->HasPendingInstalls())
			sceneSettled = false;
	}
	if (!sceneSettled)
		gAutoLoadExitStart.reset();
	// (each change: it waits again for what a model's install brings, its graphics pipelines)
	if (static bool gSettledTimed = false; core::RunTimings() && myScene && myScene->IsReady() && sceneSettled != gSettledTimed)
	{
		gSettledTimed = sceneSettled;
		core::RunTiming(
			sceneSettled ? "the scene settled (its graphics pipelines made, its installs bound)"
						 : "the scene waits (for graphics pipelines or an install)");
	}
	if (gAutoLoadExitFrames && sceneSettled && std::ranges::all_of(gAutoLoads, [](const auto& load) { return load.IsReady(); }) &&
		!gAutoCamera && !gAutoFrame && modelInstalled && (gAutoPath.empty() || (gAutoPathFollowed && !myViews->OnPath())) &&
		presentationTestDone)
	{
		auto drawn = gDrawnFrameCount.load(std::memory_order_relaxed);
		const char* capture = std::getenv("SPEEDO_CAPTURE");
		bool capturing = capture != nullptr && *capture != '\0';
		if (!gAutoLoadExitStart)
		{
			gAutoLoadExitStart = drawn;
			core::RunTiming(std::format("the exit's count of {} frames started", *gAutoLoadExitFrames));
			// SPEEDO_REPEATABLE: the draw thread restarts the frames' sequences at the start of its next frame, and captures
			// the frame the count ends on itself (see gRepeatableCaptureFrame), counted from there. again if the count starts
			// over (a pipeline missing again)
			if (Repeatable())
				rhi.drawCalls.enqueue(
					[this, frames = *gAutoLoadExitFrames, path = capturing ? std::string(capture) : std::string()](
						QueueRecorder& /*graphics*/)
					{
						myScene->RestartSequences();
						myViews->RestartSequences();
						if (!path.empty())
						{
							gCapturePath = path;
							gRepeatableCaptureFrame = gDrawnFrameCount.load(std::memory_order_relaxed) + std::max<uint32_t>(frames, 1) - 1;
							gRepeatableCaptureCountFrames = std::max<uint32_t>(frames, 1);
						}
					});
		}
		if (Repeatable() && capturing)
		{
			// the draw thread's capture (see gRepeatableCaptureFrame), saved
			if (gCaptureState == 3)
			{
				core::RunTiming("exit requested");
				core::Application::Get()->RequestExit();
				gAutoLoadExitFrames.reset();
			}
		}
		else if (drawn < *gAutoLoadExitStart + *gAutoLoadExitFrames)
		{
			// still drawing
		}
		else if (capturing && gCaptureState != 3)
		{
			// the last frame read back first (see gCaptureState)
			uint8_t idle = 0;
			if (gCapturePath.empty())
				gCapturePath = capture;
			if (gCaptureState.compare_exchange_strong(idle, 1))
				core::RunTiming("the count ended, the capture asked for");
		}
		else
		{
			core::RunTiming("exit requested");
			core::Application::Get()->RequestExit();
			gAutoLoadExitFrames.reset();
		}
	}

	// the views' grid is owned by the draw thread (see Views::OnResizeGrid), so track the requested one here. nothing else
	// changes the grid, so the window's is current when this is initialized
	static Extent2d gSplitScreenGrid{.width = myViews->GetGrid().x, .height = myViews->GetGrid().y};
	// fromFirst: a view the grid adds takes the first view's camera's settings (View > Layout's; Views gives it the first
	// view's pose, lens and scene camera, see Views::OnResizeGrid), where a layout the variables or a pasted pose set
	// comes with its views' own
	auto setSplitScreenGrid = [this, &rhi](uint32_t width, uint32_t height, bool fromFirst = false)
	{
		if (gSplitScreenGrid.width == width && gSplitScreenGrid.height == height)
			return;
		if (fromFirst)
		{
			auto& cameras = App().GetScene().GetSettings().cameras;
			for (size_t viewIt = static_cast<size_t>(gSplitScreenGrid.width) * gSplitScreenGrid.height;
				 viewIt < std::min(static_cast<size_t>(width) * height, cameras.size());
				 viewIt++)
				cameras[viewIt].CopyFrom(cameras.front());
		}
		gSplitScreenGrid = {.width = width, .height = height};
		rhi.drawCalls.enqueue(
			[this, grid = gSplitScreenGrid](QueueRecorder& /*graphics*/) { myViews->OnResizeGrid({grid.width, grid.height}); });
	};
	// SPEEDO_LAYOUT=<columns>x<rows> (1x1, 1x2, 2x1 or 2x2): the views' grid at startup, as View > Layout sets it
	if (static bool gLayoutDone = false; !gLayoutDone)
	{
		gLayoutDone = true;
		if (const char* layout = std::getenv("SPEEDO_LAYOUT"); layout != nullptr)
		{
			if (auto grid = parseLayout(layout))
				setSplitScreenGrid((*grid)[0], (*grid)[1]);
			else
				std::println(stderr, "SPEEDO_LAYOUT: expected 1x1, 1x2, 2x1 or 2x2, got {}", layout);
		}
	}
	// and a pasted pose's (see gPastedLayout)
	if (gPastedLayout)
	{
		setSplitScreenGrid((*gPastedLayout)[0], (*gPastedLayout)[1]);
		gPastedLayout.reset();
	}
	// diagnostic: the layout switched between one view and four the n-th frame after the scene is ready with nothing
	// loading (SPEEDO_LAYOUT_SWITCH_FRAME=<n>, or several separated by commas: switched at each), to test what is made per
	// view (the renderer's volumes) as the views change
	{
		static const std::vector<int64_t> kSwitchFrames = []
		{
			std::vector<int64_t> frames;
			const char* list = std::getenv("SPEEDO_LAYOUT_SWITCH_FRAME");
			for (auto frame : std::views::split(std::string_view(list != nullptr ? list : ""), ','))
				if (!frame.empty())
					frames.push_back(std::strtoll(std::string(std::string_view(frame)).c_str(), nullptr, 10));
			return frames;
		}();
		static int64_t gSwitchFrames = 0;
		static bool gSwitchedToFour = false;
		if (!kSwitchFrames.empty() && App().GetScene().IsReady() && gLoads.Empty() && !App().GetScene().HasPendingInstalls() &&
			std::ranges::contains(kSwitchFrames, gSwitchFrames++))
		{
			gSwitchedToFour = !gSwitchedToFour;
			std::println("layout: switching to {} (SPEEDO_LAYOUT_SWITCH_FRAME)", gSwitchedToFour ? "2x2" : "1x1");
			setSplitScreenGrid(gSwitchedToFour ? 2 : 1, gSwitchedToFour ? 2 : 1);
		}
	}

	// the menus' shortcuts: the labels MenuItem shows are only text. global routes, so they work whichever window has
	// the focus, unless its active item takes the chord (a text field's ctrl+a). ImGuiMod_Ctrl is cmd on macOS
	// (io.ConfigMacOSXBehaviors swaps them), as the labels say
	if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_O, ImGuiInputFlags_RouteGlobal))
	{
		gShowBrowser = !(gShowBrowser && gBrowserPurpose == BrowserPurpose::kFiles);
		gBrowserPurpose = BrowserPurpose::kFiles;
	}
	if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_E, ImGuiInputFlags_RouteGlobal))
	{
		gShowBrowser = !(gShowBrowser && gBrowserPurpose == BrowserPurpose::kEnvironment);
		gBrowserPurpose = BrowserPurpose::kEnvironment;
	}
	if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_Q, ImGuiInputFlags_RouteGlobal))
		core::Application::Get()->RequestExit();
	// the pose and the settings as the variables that reproduce them, to the clipboard (and the terminal): Edit > Copy
	// Scene, for reporting what a view shows (a capture of it: px/cap.sh's variables, see CLAUDE.md)
	// (SPEEDO_COPY_SCENE_FRAME=<n> copies once n frames are drawn, for tests: the terminal has it. of the frames
	// SPEEDO_AUTOLOAD_EXIT counts where it is set, the model in, else of all: the first 500 of a run drew no model yet)
	static uint64_t gCopyPoseFrame = []
	{
		const char* frame = std::getenv("SPEEDO_COPY_SCENE_FRAME");
		return frame != nullptr ? std::strtoull(frame, nullptr, 10) : 0;
	}();
	bool copyPoseFrame = gCopyPoseFrame != 0 && (gAutoLoadExitFrames ? gAutoLoadExitStart.has_value() : true) &&
						 gDrawnFrameCount.load(std::memory_order_relaxed) >= (gAutoLoadExitFrames ? *gAutoLoadExitStart : 0) + gCopyPoseFrame;
	if (Shortcut(ImGuiMod_Ctrl | ImGuiMod_Shift | ImGuiKey_C, ImGuiInputFlags_RouteGlobal) || copyPoseFrame)
	{
		gCopyPoseFrame = 0;
		InternalCopyScene();
	}
	// and a pose of those from the clipboard, applied: Edit > Paste Scene (SPEEDO_PASTE_SCENE_FRAME=<n> pastes once
	// n frames are drawn, for tests)
	static uint64_t gPastePoseFrame = []
	{
		const char* frame = std::getenv("SPEEDO_PASTE_SCENE_FRAME");
		return frame != nullptr ? std::strtoull(frame, nullptr, 10) : 0;
	}();
	if (Shortcut(ImGuiMod_Ctrl | ImGuiMod_Shift | ImGuiKey_V, ImGuiInputFlags_RouteGlobal) ||
		(gPastePoseFrame != 0 && gDrawnFrameCount.load(std::memory_order_relaxed) >= gPastePoseFrame))
	{
		gPastePoseFrame = 0;
		InternalPasteScene();
	}
	if (Shortcut(ImGuiMod_Ctrl | ImGuiMod_Shift | ImGuiKey_R, ImGuiInputFlags_RouteGlobal))
		InternalToggleCameraRecording();
	if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_1, ImGuiInputFlags_RouteGlobal))
		setSplitScreenGrid(1, 1, true);
	if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_2, ImGuiInputFlags_RouteGlobal))
		setSplitScreenGrid(1, 2, true);
	if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_3, ImGuiInputFlags_RouteGlobal))
		setSplitScreenGrid(2, 1, true);
	if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_4, ImGuiInputFlags_RouteGlobal))
		setSplitScreenGrid(2, 2, true);
	// the debug views: back to the light, or the one before or after in View > Debug View's order (the indirect
	// lighting's only while it runs)
	{
		auto& settings = App().GetScene().GetSettings();
		if (Shortcut(ImGuiMod_Ctrl | ImGuiKey_0, ImGuiInputFlags_RouteGlobal))
			settings.debugView.store(SHADER_TYPES_DEBUG_VIEW_NONE, std::memory_order_relaxed);
		int step = Shortcut(ImGuiMod_Ctrl | ImGuiKey_RightBracket, ImGuiInputFlags_RouteGlobal) ? 1
				   : Shortcut(ImGuiMod_Ctrl | ImGuiKey_LeftBracket, ImGuiInputFlags_RouteGlobal) ? -1
																								  : 0;
		if (step != 0)
		{
			bool gi = settings.indirectLighting.load(std::memory_order_relaxed);
			std::vector<uint32_t> order{SHADER_TYPES_DEBUG_VIEW_NONE};
			for (const auto& entry : ui::kDebugViews)
				if (gi || entry.group != ui::DebugViewGroup::kIndirectLighting)
					order.push_back(entry.view.view);
			auto at = std::ranges::find(order, settings.debugView.load(std::memory_order_relaxed));
			auto index = at == order.end() ? 0 : static_cast<int>(at - order.begin());
			auto count = static_cast<int>(order.size());
			settings.debugView.store(order[static_cast<size_t>((index + step + count) % count)], std::memory_order_relaxed);
		}
	}

	// the menu bar, as macOS's: translucent over its backdrop, which the renderer blurs (a frosted panel, see
	// ImGuiLayer::TakeFrame), a little taller, without a border, with a faint edge below. its window would draw its own
	// background under the menu bar's (WindowBg, 85% opaque)
	// the bar's taller frame padding for the bar and its menus' labels alone (and where their menus open below it), not
	// the menus' items: their checkboxes and drags came out three quarters again as tall as a window's (the user's ask,
	// 2026-11-18, for smaller checkboxes)
	PushStyleColor(ImGuiCol_WindowBg, ImVec4(0.0F, 0.0F, 0.0F, 0.0F));
	PushStyleVar(ImGuiStyleVar_WindowBorderSize, 0.0F);
	const ImVec2 barPadding(GetStyle().FramePadding.x, GetStyle().FramePadding.y * 1.75F);
	auto barMenu = [&barPadding](const char* label)
	{
		PushStyleVar(ImGuiStyleVar_FramePadding, barPadding);
		bool open = ui::BeginMenu(label);
		PopStyleVar();
		return open;
	};
	PushStyleVar(ImGuiStyleVar_FramePadding, barPadding);
	bool menuBar = BeginMainMenuBar();
	PopStyleVar();
	if (menuBar)
	{
		gMenuBarHeight = GetWindowHeight();
		auto* drawList = GetWindowDrawList();
		drawList->PushClipRectFullScreen();
		drawList->AddLine(
			ImVec2(GetWindowPos().x, GetWindowPos().y + GetWindowHeight() - 0.5F),
			ImVec2(GetWindowPos().x + GetWindowWidth(), GetWindowPos().y + GetWindowHeight() - 0.5F),
			IM_COL32(255, 255, 255, 40));
		drawList->PopClipRect();

		// the menus' on/off settings are checkboxes: as menu items, unchecked, they showed no mark and read as headings (the
		// user couldn't find Advance Time), and a checkbox keeps the menu open to watch what it changes. menu items pick one
		// of several (a check on the current one) or open a window
		if (barMenu("File"))
		{
			if (MenuItem("Open...", SHORTCUT_LABEL("O"), gShowBrowser && gBrowserPurpose == BrowserPurpose::kFiles))
			{
				gShowBrowser = !(gShowBrowser && gBrowserPurpose == BrowserPurpose::kFiles);
				gBrowserPurpose = BrowserPurpose::kFiles;
			}
			SetItemTooltip("Opens models, zip archives, images and panoramas from the file browser: preview them, and open one or several (side by side, or as authored).");
			// the files opened last (see RecentFiles), with how they were (several models side by side or as authored, on a
			// ground plane), those no longer there disabled: checked as the menu opens
			std::optional<RecentFile> recentChosen;
			if (ui::BeginMenu("Open Recent", !RecentFiles().empty()))
			{
				static std::vector<bool> gRecentFound;
				const auto& recents = RecentFiles();
				if (IsWindowAppearing() || gRecentFound.size() != recents.size())
				{
					gRecentFound.assign(recents.size(), false);
					for (size_t recentIt = 0; recentIt < recents.size(); recentIt++)
						gRecentFound[recentIt] = std::ranges::all_of(
							recents[recentIt].paths, [](const std::string& path) { std::error_code error; return std::filesystem::exists(path, error); });
				}
				for (size_t recentIt = 0; recentIt < recents.size(); recentIt++)
				{
					PushID(static_cast<int>(recentIt));
					if (MenuItem(
							RecentFileName(recents[recentIt]).c_str(), RecentFileDetail(recents[recentIt]).c_str(), false, gRecentFound[recentIt]))
						recentChosen = recents[recentIt];
					if (BeginItemTooltip())
					{
						constexpr size_t kTooltipPathCount = 8;
						const auto& paths = recents[recentIt].paths;
						for (size_t pathIt = 0; pathIt < std::min(paths.size(), kTooltipPathCount); pathIt++)
							TextUnformatted(paths[pathIt].c_str());
						if (paths.size() > kTooltipPathCount)
							TextDisabled("and %zu more", paths.size() - kTooltipPathCount);
						if (!gRecentFound[recentIt])
							TextDisabled("Not found");
						EndTooltip();
					}
					PopID();
				}
				Separator();
				if (MenuItem("Clear Recent"))
					ClearRecentFiles();
				ImGui::EndMenu();
			}
			if (recentChosen)
				InternalOpen(*recentChosen);
			Separator();
			testassets::DrawMenuItem();
			// (a menu of its own held it alone)
			if (MenuItem("About Speedo...", nullptr, gShowAbout))
				gShowAbout = !gShowAbout;
			Separator();
			if (MenuItem("Exit", SHORTCUT_LABEL("Q")))
				core::Application::Get()->RequestExit();

			ImGui::EndMenu();
		}
		// the pose: the view, the model and the settings as the variables that reproduce them, copied and pasted (the user's
		// ask, 2026-11-18: in Edit, since a pose is more than the camera)
		if (barMenu("Edit"))
		{
			if (MenuItem("Copy Scene", SHORTCUT_LABEL("Shift+C")))
				InternalCopyScene();
			SetItemTooltip("Copies the camera, the model and the settings as text that reproduces this view, to paste into a report or back with Paste Scene.");
			if (MenuItem("Paste Scene", SHORTCUT_LABEL("Shift+V")))
				InternalPasteScene();
			SetItemTooltip("Restores a view copied with Copy Scene: its model, environment, settings, window size and camera.");
			if (MenuItem("Record Camera Path", SHORTCUT_LABEL("Shift+R"), myViews->IsRecording()))
				InternalToggleCameraRecording();
			SetItemTooltip("Records the camera every frame until chosen again, to a file in the user folder's camera-paths that SPEEDO_CAMERA_PATH=@<file> replays.");
			ImGui::EndMenu();
		}
		if (barMenu("View"))
		{
			// grouped under headings by what they are about (the user's ask, 2026-11-18): the window, the scene (its model,
			// its environment and units, its cameras and lights), the rendering, and what shows how it runs
			SeparatorText("Window");
			if (ui::BeginMenu("Layout"))
			{
				for (auto [label, shortcut, width, height] : std::array{
						 std::tuple{"1x1", SHORTCUT_LABEL("1"), 1U, 1U},
						 std::tuple{"1x2", SHORTCUT_LABEL("2"), 1U, 2U},
						 std::tuple{"2x1", SHORTCUT_LABEL("3"), 2U, 1U},
						 std::tuple{"2x2", SHORTCUT_LABEL("4"), 2U, 2U}})
					if (MenuItem(label, shortcut, gSplitScreenGrid.width == width && gSplitScreenGrid.height == height))
						setSplitScreenGrid(width, height, true);

				ImGui::EndMenu();
			}
			if (ui::BeginMenu("Presentation"))
			{
				// how the window goes fullscreen (alt+enter) and presents (see FULLSCREEN_MODE_* and Swapchain::Configure):
				// to compare them, e.g. a driver's direct scanout on macOS
				auto& windowState = GetWindow(GetCurrentWindow()).GetState();
				SeparatorText("Fullscreen");
				if (bool fullscreen = windowState.fullscreenEnabled != 0U; SmallCheckbox("Fullscreen", &fullscreen))
					RequestToggleFullscreen(GetCurrentWindow());
				SetItemTooltip("In or out of fullscreen (Alt+Enter), as below.");
				for (auto [label, mode] : std::array{
						 std::pair{"Exclusive", FULLSCREEN_MODE_EXCLUSIVE},
						 std::pair{"Borderless", FULLSCREEN_MODE_BORDERLESS},
#if defined(__APPLE__)
						 std::pair{"Native", FULLSCREEN_MODE_NATIVE},
#endif
					 })
				{
					if (MenuItem(label, nullptr, windowState.fullscreenMode == mode))
						windowState.fullscreenMode = mode;
					SetItemTooltip("Exclusive takes over the monitor; borderless is a window covering it. Takes effect the next time the window goes fullscreen.");
				}
				// what the swapchain has, of what the surface supports (none listed until the first frame)
				auto presentation = UnpackPresentation(myPresentation.load(std::memory_order_relaxed));
				SeparatorText("Swapchain");
				for (auto [label, option, tooltip] : std::array{
						 std::tuple{"FIFO", rhi::PresentationMode::kFifo, "In order, one frame per vertical blank."},
						 std::tuple{"FIFO Relaxed", rhi::PresentationMode::kFifoRelaxed, "As FIFO, but a late frame is shown at once (may tear then)."},
						 std::tuple{"Mailbox", rhi::PresentationMode::kMailbox, "One frame per vertical blank, the newest: no tearing, lowest latency."},
						 std::tuple{"Immediate", rhi::PresentationMode::kImmediate, "At once, without waiting for the vertical blank (may tear)."}})
				{
					if ((presentation.modes & (1U << static_cast<uint32_t>(option))) == 0)
						continue;
					if (MenuItem(label, nullptr, presentation.mode == option))
					{
						auto request = presentation;
						request.mode = option;
						myPresentationRequest.store(PackPresentation(request), std::memory_order_relaxed);
					}
					SetItemTooltip("%s", tooltip);
				}
				// the image counts the surface takes (no limit: two more than the least)
				auto maxImageCount = presentation.maxImageCount != 0 ? presentation.maxImageCount : presentation.minImageCount + 2;
				for (uint32_t count = presentation.minImageCount; count != 0 && count <= maxImageCount; count++)
				{
					bool only = presentation.minImageCount == maxImageCount;
					if (MenuItem(std::format("{} images{}", count, only ? " (all the surface takes)" : "").c_str(), nullptr, presentation.imageCount == count, !only))
					{
						auto request = presentation;
						request.imageCount = count;
						myPresentationRequest.store(PackPresentation(request), std::memory_order_relaxed);
					}
					SetItemTooltip("Takes effect on the next frame.");
				}
				ImGui::EndMenu();
			}
			SeparatorText("Scene");
			if (ui::BeginMenu("Scene"))
			{
				// the installed gltf file's scenes: choosing one loads the file again with it (with its variant, or its
				// variants laid out again in it, where they are: the layout's name is no file)
				Scene::SceneState scenes = App().GetScene().GetScenes().Read().Get();
				std::string file = scenes.layout.empty() || scenes.filePaths.empty() ? scenes.filePath : scenes.filePaths.front();
				if (scenes.names.size() < 2)
					TextDisabled(scenes.names.empty() ? "No scenes" : "One scene");
				for (size_t sceneIt = 0; sceneIt < scenes.names.size(); sceneIt++)
				{
					PushID(static_cast<int>(sceneIt));
					if (MenuItem(scenes.names[sceneIt].c_str(), nullptr, scenes.current == sceneIt) && scenes.current != sceneIt)
						(void)gLoads.Enqueue(
							std::format("{} ({})", std::filesystem::path(file).filename().string(), scenes.names[sceneIt]),
							[files = scenes.layout.empty() ? std::vector{file} : scenes.filePaths,
							 layout = scenes.layout,
							 sceneIt,
							 variant = scenes.variant,
							 arrangement = scenes.arrangement,
							 ground = scenes.ground](std::atomic_uint8_t& progress)
							{
								if (!layout.empty())
									App().GetScene().LoadVariants(files, layout, sceneIt, progress, arrangement, ground);
								else
									App().GetScene().LoadModels(
										files,
										progress,
										{.scene = sceneIt, .variant = variant ? std::optional<size_t>(*variant) : std::nullopt},
										ModelArrangement::kSideBySide,
										ground);
							});
					PopID();
				}
				ImGui::EndMenu();
			}
			if (ui::BeginMenu("Animation"))
			{
				// the installed model's animations (see Model::Animate)
				auto animation = App().GetScene().GetAnimation().Write();
				auto& state = animation.Get();
				SmallCheckbox("Play", &state.playing);
				if (MenuItem("Restart"))
					state.time = 0.0;
				// where it is (as the pose wraps it, see Copy Scene's SPEEDO_ANIMATION_TIME), to find a moment by hand: dragged,
				// it plays on from there, unless paused (the user's ask, 2026-11-18)
				{
					float duration = state.selected && *state.selected < state.durations.size() ? state.durations[*state.selected] : 0.0F;
					BeginDisabled(duration <= 0.0F);
					float time = duration > 0.0F ? std::fmod(std::max(static_cast<float>(state.time), 0.0F), duration) : 0.0F;
					SetNextItemWidth(GetFontSize() * 12.0F);
					if (SliderFloat("Time", &time, 0.0F, std::max(duration, 1e-3F), "%.3f s", ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
						state.time = time;
					EndDisabled();
					SetItemTooltip("Where the animation is, of its %.3g s: drag to move it (Ctrl/Cmd+click to type).", static_cast<double>(duration));
				}
				Separator();
				if (MenuItem("Rest pose", nullptr, !state.selected.has_value()))
					state.Select(std::nullopt);
				for (size_t animationIt = 0; animationIt < state.names.size(); animationIt++)
				{
					PushID(static_cast<int>(animationIt));
					if (MenuItem(state.names[animationIt].c_str(), nullptr, state.selected == animationIt))
						state.Select(animationIt);
					PopID();
				}
				ImGui::EndMenu();
			}
			// the scene's unit (see gfx::SceneUnit): one of the units, pinned for the scene's file (remembered, see
			// RememberUnit), a custom meters per unit, or automatic, the file's forgotten and guessed again (GuessUnit)
			if (ui::BeginMenu("Units"))
			{
				auto& settings = App().GetScene().GetSettings();
				float metersPerUnit = settings.metersPerUnit.load(std::memory_order_relaxed);
				auto current = gfx::UnitOf(metersPerUnit);
				std::string filePath = App().GetScene().GetScenes().Read().Get().filePath;
				auto set = [&settings, &filePath](float value)
				{
					settings.metersPerUnit.store(value, std::memory_order_relaxed);
					if (!filePath.empty())
						windowedapplication::RememberUnit(filePath, value);
				};
				for (auto unit : gfx::kSceneUnits)
				{
					if (MenuItem(gfx::UnitName(unit).data(), nullptr, current == unit))
						set(gfx::MetersPerUnit(unit));
					SetItemTooltip("The unit of the file's coordinates, which the lights' falloff, the ground plane and the air depend on. Remembered for the file.");
				}
				Separator();
				float custom = metersPerUnit;
				if (DragFloat("Meters per Unit", &custom, 0.01F, 1e-4F, 1e4F, "%.4g m", ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp | ImGuiSliderFlags_NoRoundToFormat))
					set(custom);
				SetItemTooltip("A custom unit: how long the file's unit is. Drag, or double-click to type. Remembered for the file.");
				BeginDisabled(filePath.empty() || !windowedapplication::RememberedUnit(filePath));
				if (MenuItem("Automatic"))
				{
					// forgotten, and resolved again as the file's would be (see ResolveSceneUnit)
					windowedapplication::RememberUnit(filePath, std::nullopt);
					windowedapplication::ForgetSceneUnit();
				}
				EndDisabled();
				SetItemTooltip("Forgets the unit chosen for the file and guesses it again.");
				// how fast the camera moves, in the scene's units (here since 2026-11-18, the user's ask)
				Separator();
				{
					// logarithmic: model scales span many orders of magnitude (see Views::FrameBounds). a drag box rather than a
					// slider: a double-click (or Ctrl/Cmd+click) types a number into it, which a slider only does on
					// Ctrl/Cmd+click. its speed is in the logarithmic range's terms: about 1% faster or slower per pixel.
					constexpr float kMinMoveSpeed = 1e-4F;
					constexpr float kMaxMoveSpeed = 1e6F;
					constexpr float kDragPixelsAcrossRange = 1000.0F;
					float moveSpeed = myViews->GetMoveSpeed();
					// in the scene's unit, a custom one's "units" (current: the one just chosen above)
					auto speedFormat = std::format("%.3g {}/s", current ? gfx::UnitSymbol(*current) : std::string_view("units"));
					if (DragFloat(
							"Move speed",
							&moveSpeed,
							(kMaxMoveSpeed - kMinMoveSpeed) / kDragPixelsAcrossRange,
							kMinMoveSpeed,
							kMaxMoveSpeed,
							speedFormat.c_str(),
							ImGuiSliderFlags_Logarithmic | ImGuiSliderFlags_AlwaysClamp))
						myViews->SetMoveSpeed(moveSpeed);
					SetItemTooltip(
						"Drag to change, or double-click to type a speed.\n"
						"w, a, s, d move the camera under the mouse, and the mouse wheel changes the speed.");
				}
				ImGui::EndMenu();
			}
			// what lights the scene (see InstallEnvironment), all of whose settings are in the Environment window, a
			// panorama's file too (Open Panorama..., or Ctrl+E): the window alone, among the other windows (the user's ask)
			if (MenuItem("Environment...", nullptr, gShowEnvironment))
				gShowEnvironment = !gShowEnvironment;
			SetItemTooltip("What lights the scene: the physical sky or a panorama, its light, the sun's time and place, the air's haze, the fog and the clouds.");
			if (MenuItem("Lights...", nullptr, gShowLights))
				gShowLights = !gShowLights;
			SetItemTooltip("Lists the lights, and shows them in the view: where they are, spot cones, point light ranges and shadow frusta.");
			SeparatorText("Rendering");
			{
				// the rendering's features, each switched on or off (some in windows of their own with their options: the
				// global illumination's, the ray tracing's), the user's ask (2026-11-18), out of View itself
				// the rendering's quality (Scene::Settings::quality; SPEEDO_QUALITY), over the presets: choosing a level leaves
				// them all to it again (the upscaling's, the indirect lighting's, the fog's and the clouds': the user's ask,
				// 2026-12-04) and keeps it in the user profile for the next start (SaveQuality); none chosen, the device's
				if (ui::BeginMenu("Quality"))
				{
					static constexpr std::array kLevelItems{
						std::pair{"Low", "The fastest: upscaled from half size, coarser indirect lighting, fog and clouds."},
						std::pair{"Medium", "Upscaled from 67% size, the full indirect lighting, finer fog and clouds."},
						std::pair{"High", "Upscaled from 77% size, the indirect lighting's final gather from every 2nd pixel, the finest fog."}};
					static_assert(kLevelItems.size() == gfx::quality::kLevels.size());
					auto& sceneSettings = App().GetScene().GetSettings();
					auto setting = sceneSettings.quality.load(std::memory_order_relaxed);
					auto choose = [&sceneSettings](uint8_t quality)
					{
						sceneSettings.quality.store(quality, std::memory_order_relaxed);
						sceneSettings.upscaling.store(gfx::Upscaling::kByQuality, std::memory_order_relaxed);
						sceneSettings.giQuality.store(0, std::memory_order_relaxed);
						sceneSettings.fogQuality.store(0, std::memory_order_relaxed);
						sceneSettings.cloudQuality.store(0, std::memory_order_relaxed);
						sceneSettings.oceanLightQuality.store(0, std::memory_order_relaxed);
						SaveQuality(quality);
					};
					for (size_t levelIt = 0; levelIt < kLevelItems.size(); levelIt++)
					{
						if (MenuItem(kLevelItems[levelIt].first, nullptr, setting == levelIt + 1))
							choose(static_cast<uint8_t>(levelIt + 1));
						SetItemTooltip("%s", kLevelItems[levelIt].second);
					}
					auto device = gfx::quality::LevelOf(0, App().GetScene().HasRayQueries());
					if (MenuItem(std::format("This Device's Default: {}", kLevelItems[device].first).c_str(), nullptr, setting == 0))
						choose(0);
					SetItemTooltip("High with hardware ray queries, Low with software ray tracing.");
					// (a preset set on its own since: said, so that the level's check mark isn't taken for all of them)
					bool custom = sceneSettings.upscaling.load(std::memory_order_relaxed) != gfx::Upscaling::kByQuality ||
								  sceneSettings.giQuality.load(std::memory_order_relaxed) != 0 || sceneSettings.fogQuality.load(std::memory_order_relaxed) != 0 ||
								  sceneSettings.cloudQuality.load(std::memory_order_relaxed) != 0 || sceneSettings.oceanLightQuality.load(std::memory_order_relaxed) != 0;
					if (custom)
					{
						Separator();
						TextDisabled("Some presets are set on their own.");
						SetItemTooltip(
							"Upscaling, the Global Illumination's Quality, Fog Quality, Cloud Quality or Caustics Quality: choosing a level "
							"here sets them all again.");
					}
					ImGui::EndMenu();
				}
				SetItemTooltip("One level for the presets: Upscaling, and the Global Illumination's, the fog's and the clouds' quality.");
				bool indirectLighting = App().GetScene().GetSettings().indirectLighting.load(std::memory_order_relaxed);
				if (ui::BeginMenu("Rendering Features"))
				{
					SeparatorText("Shadows");
					bool shadows = App().GetScene().GetSettings().shadows.load(std::memory_order_relaxed);
					if (SmallCheckbox("Shadows", &shadows))
						App().GetScene().GetSettings().shadows.store(shadows, std::memory_order_relaxed);
					SetItemTooltip("The lights' shadows.");
					// the traced features' options, each one's (the shadows', reflections', refractions' and caustics') and how the
					// rays are traced: View > Rendering Features > Ray Tracing...
					SeparatorText("Ray Tracing");
					if (MenuItem("Ray Tracing...", nullptr, gShowRayTracing))
						gShowRayTracing = !gShowRayTracing;
					SetItemTooltip("The ray traced features' options: each one's ray budget, and what is traced.");
					// the emissive lights and the indirect lighting, switched and set in their window (the user's ask, 2026-11-25):
					// View > Rendering Features > Global Illumination...
					SeparatorText("Global Illumination");
					if (MenuItem("Global Illumination...", nullptr, gShowGlobalIllumination))
						gShowGlobalIllumination = !gShowGlobalIllumination;
					SetItemTooltip("The emissive lights and the indirect lighting: each switched on or off, and the indirect lighting's options.");
					// what changes no picture, only how fast it is drawn
					SeparatorText("Performance");
					bool culling = App().GetScene().GetSettings().culling.load(std::memory_order_relaxed);
					if (SmallCheckbox("Culling", &culling))
						App().GetScene().GetSettings().culling.store(culling, std::memory_order_relaxed);
					SetItemTooltip("Skips drawing what is out of view: faster, the same picture.");
					bool clusteredLights = App().GetScene().GetSettings().clusteredLights.load(std::memory_order_relaxed);
					if (SmallCheckbox("Clustered Lights", &clusteredLights))
						App().GetScene().GetSettings().clusteredLights.store(clusteredLights, std::memory_order_relaxed);
					SetItemTooltip("Shades each pixel with only the lights near it: faster with many lights, the same picture.");
					ImGui::EndMenu();
				}
				if (ui::BeginMenu("Tonemapper"))
				{
					// (as tonemap.slang has them)
					static constexpr std::array<std::tuple<const char*, uint32_t, const char*>, 5> kTonemappers{{
						{"Khronos PBR Neutral", SHADER_TYPES_TONEMAPPER_PBR_NEUTRAL, "Keeps colors true, compressing only the brightest toward white (the default)."},
						{"ACES", SHADER_TYPES_TONEMAPPER_ACES, "The film industry's look: more contrast and saturation."},
						{"AgX", SHADER_TYPES_TONEMAPPER_AGX, "A filmic look that fades bright colors smoothly to white without shifting their hues."},
						{"Reinhard", SHADER_TYPES_TONEMAPPER_REINHARD, "Simple, and flat in the highlights."},
						{"Linear (clamped)", SHADER_TYPES_TONEMAPPER_LINEAR, "No curve: what is brighter than 1 clips, to judge the exposure itself."},
					}};
					auto current = App().GetScene().GetSettings().tonemapper.load(std::memory_order_relaxed);
					for (auto [name, tonemapper, tooltip] : kTonemappers)
					{
						if (MenuItem(name, nullptr, current == tonemapper))
							App().GetScene().GetSettings().tonemapper.store(tonemapper, std::memory_order_relaxed);
						SetItemTooltip("%s", tooltip);
					}
					ImGui::EndMenu();
				}
				if (ui::BeginMenu("Upscaling"))
				{
					// temporal upscaling (FSR 3.1's, see upscale.slang): the render size a share of the output's, reconstructed at it over frames
					// (Scene::Settings::upscaling: the rendering's quality's unless set, Upscaling::kByQuality)
					static constexpr std::array kUpscalingItems{
						std::tuple{"Off", gfx::Upscaling::kOff, "Rendered at full size, without antialiasing."},
						std::tuple{"Native", gfx::Upscaling::kNative, "Rendered at full size, antialiased by FSR 3.1."},
						std::tuple{"Quality (77%)", gfx::Upscaling::kQuality, "Rendered at 77% size and upscaled by FSR 3.1."},
						std::tuple{"Balanced (67%)", gfx::Upscaling::kBalanced, "Rendered at 67% size and upscaled by FSR 3.1."},
						std::tuple{"Performance (50%)", gfx::Upscaling::kPerformance, "Rendered at half size and upscaled by FSR 3.1."},
						std::tuple{"Ultra Performance (33%)", gfx::Upscaling::kUltraPerformance,
								   "Rendered at a third of the size and upscaled by FSR 3.1: the fastest, and the softest."}};
					auto current = App().GetScene().GetSettings().upscaling.load(std::memory_order_relaxed);
					// (the quality's own, whatever is set here)
					auto byQuality = gfx::quality::UpscalingOf(gfx::Upscaling::kByQuality, App().GetScene().GetQuality());
					const char* byQualityLabel = "";
					for (auto [label, upscaling, tooltip] : kUpscalingItems)
						if (upscaling == byQuality)
							byQualityLabel = label;
					if (MenuItem(std::format("The Quality's Default: {}", byQualityLabel).c_str(), nullptr, current == gfx::Upscaling::kByQuality))
						App().GetScene().GetSettings().upscaling.store(gfx::Upscaling::kByQuality, std::memory_order_relaxed);
					SetItemTooltip("What View > Quality is set to: Performance at Low, Balanced at Medium, Quality at High.");
					for (auto [label, upscaling, tooltip] : kUpscalingItems)
					{
						if (MenuItem(label, nullptr, current == upscaling))
							App().GetScene().GetSettings().upscaling.store(upscaling, std::memory_order_relaxed);
						SetItemTooltip("%s", tooltip);
					}
					ImGui::EndMenu();
				}
				SeparatorText("Diagnostics");
				if (ui::BeginMenu("Debug View"))
				{
					// what the views show instead of their light (see SHADER_TYPES_DEBUG_VIEW_*): values (base color, normals, ...) as they
					// are, light exposed and tonemapped
					auto& settings = App().GetScene().GetSettings();
					auto current = settings.debugView.load(std::memory_order_relaxed);
					if (MenuItem("Lit", SHORTCUT_LABEL("0"), current == SHADER_TYPES_DEBUG_VIEW_NONE))
						settings.debugView.store(SHADER_TYPES_DEBUG_VIEW_NONE, std::memory_order_relaxed);
					SetItemTooltip("The scene's light, as rendered. " SHORTCUT_LABEL("[") " and " SHORTCUT_LABEL("]") " step through the debug views.");
					auto group = [&](ui::DebugViewGroup kind, const char* label, bool enabled)
					{
						SeparatorText(label);
						BeginDisabled(!enabled);
						for (const auto& entry : ui::kDebugViews)
						{
							if (entry.group != kind)
								continue;
							if (MenuItem(entry.view.name, nullptr, current == entry.view.view))
								settings.debugView.store(entry.view.view, std::memory_order_relaxed);
							SetItemTooltip("%s", entry.view.description);
						}
						EndDisabled();
					};
					group(ui::DebugViewGroup::kSurface, "Surface", true);
					group(ui::DebugViewGroup::kLighting, "Lighting", true);
					group(ui::DebugViewGroup::kIndirectLighting, "Indirect Lighting", indirectLighting);
					if (!indirectLighting)
						TextDisabled("Turn on View > Rendering Features > Global Illumination... > Indirect Lighting for these.");
					ImGui::EndMenu();
				}
			}
#if (SPEEDO_PROFILING_LEVEL > 0)
			if (MenuItem("Statistics...", nullptr, gShowStatistics))
				gShowStatistics = !gShowStatistics;
			SetItemTooltip("The frame's timings and memory.");
#else
			// (the Statistics window holds it where there is one)
			SmallCheckbox("Show FPS", &gShowFps);
			SetItemTooltip("The frame rate, in the top right corner.");
#endif
			ImGui::EndMenu();
		}

		EndMainMenuBar();
	}
	PopStyleVar();
	PopStyleColor();

	myImGui->EndFrame([this](uint64_t sequence) { myImGuiRenderer->UpdateTextures(sequence); });
}

} // namespace client::inline SPEEDO_GRAPHICS_API_NAMESPACE
