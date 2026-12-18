#pragma once

#include <gfx/upscaling.h>

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <string_view>

// the rendering's quality (Scene::Settings::quality; View > Quality, SPEEDO_QUALITY=low|medium|high): one level that the
// presets left to it take, each its own of the same name: the indirect lighting's (gi::kQualities), the fog's
// (environment::kFogQualities), the clouds' (environment::kCloudQualities), the Ocean Light volume's
// (ocean::kLightQualities) and the temporal upscaling's render size (Level::upscaling). a preset set on its own keeps
// what it was set to. the user's ask (2026-12-04): one setting over the presets, by default by the hardware
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::quality
{

// a level: its name (SPEEDO_QUALITY's, and the presets' own variables') and the upscaling it renders with (performance,
// half the output's size each way, was every device's default: the user's call, 2026-12-03)
struct Level
{
	std::string_view name;
	Upscaling upscaling;
};
inline constexpr std::array<Level, 3> kLevels{{
	{.name = "low", .upscaling = Upscaling::kPerformance},
	{.name = "medium", .upscaling = Upscaling::kBalanced},
	{.name = "high", .upscaling = Upscaling::kQuality},
}};

// the level in effect for a setting, an index of kLevels: the device's where it is 0 (low where the rays go through the
// BVHs, whose rays cost several times a ray query's: an M4; high with ray queries), else the setting less one
[[nodiscard]] constexpr uint8_t LevelOf(uint8_t setting, bool rayQueries)
{
	if (setting == 0)
		return rayQueries ? 2 : 0;
	return static_cast<uint8_t>(std::min<size_t>(setting, kLevels.size()) - 1);
}

// a preset's level in effect, an index of its count levels: the quality's (level, of kLevels: a preset's first levels
// are theirs) where its setting is 0, else the setting less one
[[nodiscard]] constexpr uint8_t PresetOf(uint8_t setting, uint8_t level, size_t count)
{
	return static_cast<uint8_t>(std::min<size_t>(setting == 0 ? level : setting - 1U, count - 1));
}

// the upscaling in effect for a setting: the level's where it is left to the quality
[[nodiscard]] constexpr Upscaling UpscalingOf(Upscaling setting, uint8_t level)
{
	return setting == Upscaling::kByQuality ? kLevels[std::min<size_t>(level, kLevels.size() - 1)].upscaling : setting;
}

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::quality
