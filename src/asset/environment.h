#pragma once

#include <glm/vec3.hpp>

#include <cstddef>
#include <cstdint>
#include <expected>
#include <filesystem>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

// the panorama an environment is lit by (gfx prefilters it on the gpu, gfx/environment.h): its file read and decoded,
// or one of a color
namespace asset::environment
{

// an equirectangular panorama of radiance, linear rgb, row by row: direction d is at u = 0.5 + atan2(d.z, d.x) / 2pi
// (+x in the middle, +z three quarters across: Blender's convention, and the glTF research set's, whose notes state it)
// and v = acos(d.y) / pi (+y up, the top row)
struct Panorama
{
	uint32_t width = 0; // twice the height
	uint32_t height = 0;
	std::vector<float> rgb;
};

// the panorama's widths: a file's is scaled down to kMaxFileWidth (a 8k panorama is 256 MB as half floats), and up to
// kMinWidth: gfx prefilters it 6 levels deep, and its sheen's an eighth as wide (a 64 wide panorama's chains were past
// what its size has, which the validation layer reported); its sky is as wide
constexpr uint32_t kMaxFileWidth = 2048;
constexpr uint32_t kMinWidth = 256;

// reads a panorama (Radiance .hdr, or anything else stb_image reads, as linear), scaled down to at most maxWidth, and
// up to at least kMinWidth
[[nodiscard]] std::expected<Panorama, std::string> Import(const std::filesystem::path& path, uint32_t maxWidth = kMaxFileWidth);
// the same, from a file's bytes (name is for messages)
[[nodiscard]] std::expected<Panorama, std::string> Import(
	std::span<const std::byte> data, std::string_view name, uint32_t maxWidth = kMaxFileWidth);
// what Import produces depends on, for the caches of what it imports: the decoder's version and the importer's tag
[[nodiscard]] std::string ImportVersion();

// a panorama of one color, kMinWidth wide: an environment as uniform as a furnace's, or none (black). its source is named
// "uniform:<r>,<g>,<b>" where a file's path would be (gfx::LoadEnvironment, Copy Scene's SPEEDO_AUTOLOAD_ENVIRONMENT)
[[nodiscard]] Panorama Uniform(const glm::vec3& color);
// the color of a uniform environment's name ("uniform:0.3,0.3,0.3"), or nothing where it names a file
[[nodiscard]] std::optional<glm::vec3> ParseUniform(std::string_view name);
// a uniform environment's name, as ParseUniform reads it
[[nodiscard]] std::string UniformName(const glm::vec3& color);

} // namespace asset::environment
