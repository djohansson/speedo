#pragma once

#include <world/shaders/sea.h>

#include <glm/vec2.hpp>
#include <glm/vec3.hpp>
#include <glm/vec4.hpp>

#include <cstdint>
#include <span>
#include <vector>

namespace core
{
class TaskExecutor;
}

// the sea's surface on the cpu (docs/ocean-plan.md, step 10): the gpu's waves (OceanWaves, world/ocean.h's WavesOf), made
// by the gpu's own functions (world/shaders/waves.h, compiled to C++ by slang's c++ target, world/sea.slang) with core's
// math, so that it is the same to the bit on every platform, the server's and the client's: what floats on the sea rides it
namespace world::ocean
{

class Sea
{
public:
	// the waves' cascades, texelCount texels each way (a power of 2, at most SHADER_TYPES_OCEAN_SIZE): the central texelCount
	// of the gpu's spectra, the same waves up to their Nyquist frequency
	Sea(const OceanWaves& waves, uint32_t texelCount, core::TaskExecutor& executor);

	// the surface at the waves' time (s, as SetTime takes it)
	void Update(double time, core::TaskExecutor& executor);

	// the displacement (m: along x, up, along z) at places across the sea (m, its x and z), as the gpu's surface places its
	// vertices there (bilinearly, from the cascades' texels as its images hold them)
	[[nodiscard]] std::vector<glm::vec3> DisplacementsAt(std::span<const glm::vec2> places, core::TaskExecutor& executor) const;

	// the surface's height (m, from the sea's level) at points across the sea (m): the place displaced to the point, from
	// the point less its displacement, stepCount times; and how far the last step's place, displaced, is from the point (m)
	struct Height
	{
		float height = 0.0F;
		float miss = 0.0F;
	};
	[[nodiscard]] std::vector<Height> HeightsAt(std::span<const glm::vec2> points, uint32_t stepCount, core::TaskExecutor& executor) const;

	// the cascades' texels each way, their spectra (each texel's initial amplitude and its mirror's conjugate, as the gpu's) and
	// their displacements (xyz, m), the cascades one after the other, row by row
	[[nodiscard]] uint32_t GetTexelCount() const noexcept { return myTexelCount; }
	[[nodiscard]] std::span<const glm::vec4> GetSpectrum() const noexcept { return mySpectrum; }
	[[nodiscard]] std::span<const glm::vec4> GetDisplacements() const noexcept { return myDisplacements; }

private:
	OceanWaves myWaves{};
	uint32_t myTexelCount = 0;
	std::vector<glm::vec4> mySpectrum;
	std::vector<glm::vec2> myFields;
	std::vector<glm::vec4> myDisplacements;
};

} // namespace world::ocean
