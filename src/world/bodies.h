#pragma once

#include <world/physics.h>
#include <world/shaders/sea.h>

#include <asset/physics.h>

#include <glm/gtc/quaternion.hpp>
#include <glm/vec3.hpp>

#include <array>
#include <cstdint>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>

namespace core
{
class TaskExecutor;
}

// a scene's rigid bodies stepped by number (docs/ocean-plan.md, step 10, "The step"): what the server is to run unchanged
// (step 11). its inputs are what the server has too: the model's bodies (asset, from its file), its frame, the sea's waves
// and the scene's time; its output a snapshot a step, which is all the client draws. nothing of it reads a frame or the gpu
namespace world
{

// the model's frame: its units in meters, its sea's level and its floor (its units). the simulation runs in meters, the
// sea's level at 0; the snapshots are in the model's units
struct BodiesFrame
{
	float metersPerUnit = 1.0F;
	float seaLevel = 0.0F;
	std::optional<float> floor; // a still plane the bodies stand on (the ground under the model); none: nothing under them
	bool operator==(const BodiesFrame&) const = default;
};

// where the bodies are after a step: each body's place, turn and velocities (the model's units), by Bodies::GetNodes' order
struct BodiesSnapshot
{
	uint64_t step = 0; // the step count at the time it holds: step times kStepSeconds
	std::vector<physics::BodyState> bodies;
};

class Bodies
{
public:
	// the step (s): the scene's time in steps of it
	static constexpr double kStepSeconds = 1.0 / 60.0;
	// a jump of the scene's time further than this (s), ahead or back: the bodies at rest there again, rather than stepped
	// to it
	static constexpr double kCatchUpSeconds = 1.0;
	// the cpu sea's texels each way (see world::ocean::Sea): its heights 0.06 m rms off the full surface's, a surface in
	// 1.5 ms (64 texels: 0.32 m rms off, measured by assettest's ocean check)
	static constexpr uint32_t kSeaTexelCount = 128;
	// the steps each height takes, from a point to the place the surface displaces to it (see Sea::HeightsAt)
	static constexpr uint32_t kHeightStepCount = 8;

	// a model's bodies at rest at the step the scene's time is in, those that can't be simulated left out (GetErrors says
	// why); on the sea's waves where there is a sea (none: no water, and nothing floats), its dynamic bodies floating
	Bodies(const asset::physics::Bodies& bodies, const BodiesFrame& frame, const std::optional<OceanWaves>& waves, double time,
		core::TaskExecutor& executor);
	Bodies(const Bodies&) = delete;
	Bodies& operator=(const Bodies&) = delete;
	~Bodies();

	// stepped to the last step that ends by time (s, the scene's): kCatchUpSeconds or more away, ahead or back, the bodies
	// at rest again at its step
	void StepTo(double time);

	// the last snapshot, and the one before it (the same before a step)
	[[nodiscard]] const BodiesSnapshot& GetLast() const noexcept { return mySnapshots[myLast]; }
	[[nodiscard]] const BodiesSnapshot& GetBeforeLast() const noexcept { return mySnapshots[myLast ^ 1U]; }
	// the bodies' nodes (the file's) and their scale in the world (see asset::physics::Body::scale), by the snapshots' order
	[[nodiscard]] std::span<const uint32_t> GetNodes() const noexcept { return myNodes; }
	[[nodiscard]] std::span<const glm::vec3> GetScales() const noexcept { return myScales; }
	// why the bodies left out are
	[[nodiscard]] std::span<const std::string> GetErrors() const noexcept { return myErrors; }

private:
	void InternalReset(uint64_t step);
	void InternalSnapshot(uint64_t step);

	struct Impl;
	std::unique_ptr<Impl> myImpl;
	std::vector<uint32_t> myNodes;
	std::vector<glm::vec3> myScales;
	std::vector<std::string> myErrors;
	std::array<BodiesSnapshot, 2> mySnapshots;
	uint32_t myLast = 0;
};

} // namespace world
