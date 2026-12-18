#pragma once

#include <world/shaders/air.h>

#include <glm/vec3.hpp>
#include <glm/vec4.hpp>

#include <cstdint>
#include <span>
#include <vector>

namespace core
{
class TaskExecutor;
}

// the air on the cpu (docs/ocean-plan.md, step 10, 3c): what a point sees of another through the atmosphere, the fog and
// the clouds (AirMedium), by the gpu's own functions (world/shaders/transmittance.h, compiled to C++ by slang's c++
// target, world/air.slang) with core's math, so that it is the same to the bit on every platform, the server's and the
// client's. its clouds' images are made as the gpu makes its own, and read as it reads them
namespace world::air
{

class Air
{
public:
	// the clouds' images for a medium's (its shape's irregularity shapes the weather's): about 3.4 million texels, made
	// on the executor
	Air(const AirMedium& medium, core::TaskExecutor& executor);

	// a medium the air now holds (the wind moves the clouds and the fog's banks; the settings change), its weather made
	// again where its irregularity differs
	void SetMedium(const AirMedium& medium, core::TaskExecutor& executor);

	// a segment between two points (meters, the world's)
	struct Segment
	{
		glm::vec3 from{0.0F};
		glm::vec3 to{0.0F};
	};

	// the air's transmittance (rgb) along segments
	[[nodiscard]] std::vector<glm::vec3> TransmittancesAlong(std::span<const Segment> segments, core::TaskExecutor& executor) const;

	[[nodiscard]] const AirMedium& Medium() const noexcept { return myMedium; }

private:
	void InternalMakeWeather(core::TaskExecutor& executor);

	AirMedium myMedium{};
	std::vector<uint32_t> myShape;
	std::vector<uint32_t> myDetail;
	std::vector<glm::vec4> myWeather;
};

} // namespace world::air
