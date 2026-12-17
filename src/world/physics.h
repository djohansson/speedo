#pragma once

#include <asset/physics.h>
#include <core/std_extra.h>

#include <glm/gtc/quaternion.hpp>
#include <glm/vec2.hpp>
#include <glm/vec3.hpp>

#include <cstdint>
#include <expected>
#include <memory>
#include <optional>
#include <span>
#include <string>

namespace core
{
class TaskExecutor;
}

// rigid bodies (docs/ocean-plan.md, step 10): what floats on the sea and collides, on the cpu and the same to the bit on
// every platform, the server's and the client's. Jolt Physics behind this one header (world/physics.cpp holds all of it):
// glm here, Jolt's types there
namespace world::physics
{

// bodies are described as a model file describes them (asset/physics.h), whether read from one or made in code. where the
// extension leaves it to the simulation:
// - a mass left out is its colliders' volume at kDensity;
// - a collider's friction is its material's dynamic friction (Jolt's one coefficient);
// - a dynamic body's triangle collider is their convex hull (Jolt doesn't move a triangle mesh by its volume);
// - a plane bounded both ways is a thin box (kPlaneThickness: under its surface, or about it where double sided), an
//   unbounded one the half space under it, which only a static or kinematic body may have;
// - a sphere's, capsule's or cylinder's scale is made one Jolt can take (uniform across, Jolt's MakeScaleValid).

// the density of a body whose mass its file doesn't give (kg/m³, water's, Jolt's own)
constexpr float kDensity = 1000.0F;
// a bounded plane's thickness (m)
constexpr float kPlaneThickness = 0.02F;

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

	// a body at rest where it is, its colliders' materials indices into materials (the file's). floats: whether the water
	// carries it (by the water's heights over its footprint, see Step), a dynamic body's alone. an error where the body
	// can't be simulated: no colliders, an unbounded plane on a dynamic body, a shape Jolt can't make (its reason)
	[[nodiscard]] std::expected<BodyId, std::string>
	Add(const asset::physics::Body& body, std::span<const asset::physics::Material> materials = {}, bool floats = false);

	// a joint between two bodies added, or a body and the world (none), as they are: its frames (each in its body's space,
	// the world's for none) held within its limits; the two bodies no longer collide with each other unless it says so. an
	// error where its limits aren't simulated yet: only a distance between its frames is (one limit on all three linear
	// axes, hard or a spring past it)
	[[nodiscard]] std::expected<void, std::string>
	Join(const asset::physics::Joint& joint, std::optional<BodyId> body, std::optional<BodyId> connected);
	// a step of seconds: the water's buoyancy and drag on the floating bodies first, by a plane through its heights at their
	// footprints' corners and middles (still water, flowing nowhere), then the bodies moved and their contacts solved
	void Step(float seconds, WaterHeights water);

	[[nodiscard]] BodyState Get(BodyId body) const;

private:
	struct Impl;
	std::unique_ptr<Impl> myImpl;
};

} // namespace world::physics
