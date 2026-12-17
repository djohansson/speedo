#pragma once

#include <core/std_extra.h>

#include <glm/gtc/quaternion.hpp>
#include <glm/vec2.hpp>
#include <glm/vec3.hpp>

#include <cstdint>
#include <memory>
#include <span>
#include <variant>

namespace core
{
class TaskExecutor;
}

// rigid bodies (docs/ocean-plan.md, step 10): what floats on the sea and collides, on the cpu and the same to the bit on
// every platform, the server's and the client's. Jolt Physics behind this one header (world/physics.cpp holds all of it):
// glm here, Jolt's types there
namespace world::physics
{

// what a body moves by: not at all, by the caller's hand (moved to its places), or by its forces and contacts
enum class Motion : uint8_t
{
	kStatic,
	kKinematic,
	kDynamic,
};

// a body's shape about its position: a box by its half extents (m), a sphere by its radius (m)
struct Box
{
	glm::vec3 halfExtents{0.5F};
};
struct Sphere
{
	float radius = 0.5F;
};
using Shape = std::variant<Box, Sphere>;

struct BodyDesc
{
	Shape shape;
	Motion motion = Motion::kDynamic;
	glm::vec3 position{0.0F};
	glm::quat rotation = glm::identity<glm::quat>();
	// its mass's, uniform (kg/m³): its mass is its shape's volume times it
	float density = 1000.0F;
	// whether the water carries it (by the water's heights over its footprint, see Simulation::Step)
	bool floats = false;
};

// a body, by the order it was added in
enum class BodyId : uint32_t
{
};

struct BodyState
{
	glm::vec3 position{0.0F};
	glm::quat rotation = glm::identity<glm::quat>();
	glm::vec3 velocity{0.0F}; // m/s
	glm::vec3 angularVelocity{0.0F}; // rad/s
};

// the water's surface under the floating bodies: its heights (m, over the sea's level) at points across it (m, x and z),
// one each
using WaterHeights = core::std_extra::function_ref<void(std::span<const glm::vec2> points, std::span<float> heights)>;

// the water's density (kg/m³, the sea's): a body of half of it floats half under
constexpr float kWaterDensity = 1025.0F;

class Simulation
{
public:
	// room for bodyCount bodies (a hard failure past them); its jobs run on the executor
	Simulation(uint32_t bodyCount, core::TaskExecutor& executor);
	Simulation(const Simulation&) = delete;
	Simulation& operator=(const Simulation&) = delete;
	~Simulation();

	// a body, at rest where desc puts it
	[[nodiscard]] BodyId Add(const BodyDesc& desc);

	// a step of seconds: the water's buoyancy and drag on the floating bodies first, by a plane through its heights at their
	// footprints' corners and middles (still water, flowing nowhere), then the bodies moved and their contacts solved
	void Step(float seconds, WaterHeights water);

	[[nodiscard]] BodyState Get(BodyId body) const;

private:
	struct Impl;
	std::unique_ptr<Impl> myImpl;
};

} // namespace world::physics
