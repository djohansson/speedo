#include "bodies.h"
#include "sea.h"

#include <core/assert.h>

#include <algorithm>
#include <variant>

namespace world
{

namespace
{

// a body from the model's units into the simulation's meters, its sea's level at 0
asset::physics::Body InMeters(asset::physics::Body body, const BodiesFrame& frame)
{
	float meters = frame.metersPerUnit;
	body.position = (body.position - glm::vec3(0.0F, frame.seaLevel, 0.0F)) * meters;
	for (auto& collider : body.colliders)
	{
		collider.position *= meters;
		// (a triangle collider's in its body's space, unscaled)
		if (auto* triangles = std::get_if<asset::physics::Triangles>(&collider.shape))
			for (auto& position : triangles->positions)
				position *= meters;
		else
			collider.scale *= meters;
	}
	if (body.motion)
	{
		if (body.motion->centerOfMass)
			*body.motion->centerOfMass *= meters;
		body.motion->linearVelocity *= meters;
	}
	return body;
}

} // namespace

struct Bodies::Impl
{
	Impl(core::TaskExecutor& executor, const BodiesFrame& frame)
		: executor(executor)
		, frame(frame)
	{}

	core::TaskExecutor& executor;
	BodiesFrame frame;
	std::vector<asset::physics::Body> bodies; // in meters, those that can be simulated
	std::vector<asset::physics::Material> materials;
	std::optional<ocean::Sea> sea;
	std::unique_ptr<physics::Simulation> simulation;
	std::vector<physics::BodyId> ids;
	uint64_t step = 0;
};

Bodies::Bodies(
	const asset::physics::Bodies& bodies, const BodiesFrame& frame, const std::optional<OceanWaves>& waves, double time,
	core::TaskExecutor& executor)
	: myImpl(std::make_unique<Impl>(executor, frame))
{
	ENSUREF(frame.metersPerUnit > 0.0F, "a model's meters a unit: {}", frame.metersPerUnit);
	myImpl->materials = bodies.materials;
	if (waves)
		myImpl->sea.emplace(*waves, kSeaTexelCount, executor);
	// (each body tried alone first: those that can't be simulated left out, with why)
	for (const auto& body : bodies.bodies)
	{
		auto inMeters = InMeters(body, frame);
		physics::Simulation trial(1, executor);
		if (auto added = trial.Add(inMeters, myImpl->materials); !added)
		{
			myErrors.push_back(added.error());
			continue;
		}
		myImpl->bodies.push_back(std::move(inMeters));
		myNodes.push_back(body.node);
		myScales.push_back(body.scale);
	}
	InternalReset(static_cast<uint64_t>(std::max(time, 0.0) / kStepSeconds));
}

Bodies::~Bodies() = default;

void Bodies::InternalReset(uint64_t step)
{
	auto& impl = *myImpl;
	impl.simulation = std::make_unique<physics::Simulation>(static_cast<uint32_t>(impl.bodies.size() + 1), impl.executor);
	impl.ids.clear();
	// the floor, a body of no node's (in no snapshot)
	if (impl.frame.floor)
	{
		asset::physics::Body floor{
			.position = glm::vec3(0.0F, *impl.frame.floor, 0.0F),
			.colliders = {asset::physics::Collider{.shape = asset::physics::Plane{}},
			},
		};
		auto added = impl.simulation->Add(InMeters(std::move(floor), impl.frame));
		ENSUREF(added.has_value(), "the bodies' floor isn't added: {}", added.error());
	}
	for (const auto& body : impl.bodies)
	{
		bool dynamic = body.motion && !body.motion->kinematic;
		auto added = impl.simulation->Add(body, impl.materials, dynamic && impl.sea.has_value());
		ENSUREF(added.has_value(), "a body that was added isn't: {}", added.error());
		impl.ids.push_back(*added);
	}
	impl.step = step;
	InternalSnapshot(step);
	mySnapshots[myLast ^ 1U] = mySnapshots[myLast];
}

void Bodies::InternalSnapshot(uint64_t step)
{
	const auto& impl = *myImpl;
	myLast ^= 1U;
	auto& snapshot = mySnapshots[myLast];
	snapshot.step = step;
	snapshot.bodies.resize(impl.ids.size());
	float units = 1.0F / impl.frame.metersPerUnit;
	for (size_t bodyIt = 0; bodyIt < impl.ids.size(); bodyIt++)
	{
		auto state = impl.simulation->Get(impl.ids[bodyIt]);
		state.position = state.position * units + glm::vec3(0.0F, impl.frame.seaLevel, 0.0F);
		state.velocity *= units;
		snapshot.bodies[bodyIt] = state;
	}
}

void Bodies::StepTo(double time)
{
	auto& impl = *myImpl;
	auto target = static_cast<uint64_t>(std::max(time, 0.0) / kStepSeconds);
	if (target < impl.step || static_cast<double>(target - impl.step) * kStepSeconds > kCatchUpSeconds)
	{
		InternalReset(target);
		return;
	}
	auto water = [&impl](std::span<const glm::vec2> points, std::span<float> heights)
	{
		auto measured = impl.sea->HeightsAt(points, kHeightStepCount, impl.executor);
		for (size_t pointIt = 0; pointIt < heights.size(); pointIt++)
			heights[pointIt] = measured[pointIt].height;
	};
	while (impl.step < target)
	{
		// (the water where the step begins)
		if (impl.sea)
			impl.sea->Update(static_cast<double>(impl.step) * kStepSeconds, impl.executor);
		impl.simulation->Step(static_cast<float>(kStepSeconds), water);
		impl.step++;
		InternalSnapshot(impl.step);
	}
}

} // namespace world
