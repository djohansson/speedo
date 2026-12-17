#include "bodies.h"
#include "sea.h"

#include <core/assert.h>

#include <algorithm>
#include <format>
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

// a joint likewise: its frames in its bodies' space in meters (the world's, the sea's level at 0), its linear limits'
// distances in meters and their springs per meter
asset::physics::Joint InMeters(asset::physics::Joint joint, const BodiesFrame& frame)
{
	float meters = frame.metersPerUnit;
	auto inMeters = [&frame, meters](glm::vec3 position, int32_t body)
	{
		if (body == asset::physics::Joint::kWorld)
			position.y -= frame.seaLevel;
		return position * meters;
	};
	joint.position = inMeters(joint.position, joint.body);
	joint.connectedPosition = inMeters(joint.connectedPosition, joint.connectedBody);
	for (auto& limit : joint.limits)
	{
		if (limit.linearAxes == 0)
			continue;
		limit.min = limit.min.transform([meters](float value) { return value * meters; });
		limit.max = limit.max.transform([meters](float value) { return value * meters; });
		limit.stiffness = limit.stiffness.transform([meters](float value) { return value / meters; });
		limit.damping /= meters;
	}
	return joint;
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
	std::vector<asset::physics::Joint> joints; // in meters, their bodies by bodies' order, those that can be simulated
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
	constexpr int32_t kWorld = asset::physics::Joint::kWorld;
	std::vector<int32_t> kept(bodies.bodies.size(), kWorld); // each body's place among those kept (kWorld: left out)
	for (size_t bodyIt = 0; bodyIt < bodies.bodies.size(); bodyIt++)
	{
		const auto& body = bodies.bodies[bodyIt];
		auto inMeters = InMeters(body, frame);
		physics::Simulation trial(1, executor);
		if (auto added = trial.Add(inMeters, myImpl->materials); !added)
		{
			myErrors.push_back(added.error());
			continue;
		}
		kept[bodyIt] = static_cast<int32_t>(myImpl->bodies.size());
		myImpl->bodies.push_back(std::move(inMeters));
		myNodes.push_back(body.node);
		myScales.push_back(body.scale);
	}
	// (then each joint with its bodies: one joining a body left out, or whose limits can't be simulated, left out)
	for (const auto& joint : bodies.joints)
	{
		auto inMeters = InMeters(joint, frame);
		auto keptOf = [&kept](int32_t body) { return body == kWorld ? kWorld : kept[static_cast<size_t>(body)]; };
		inMeters.body = keptOf(joint.body);
		inMeters.connectedBody = keptOf(joint.connectedBody);
		if ((joint.body != kWorld && inMeters.body == kWorld) || (joint.connectedBody != kWorld && inMeters.connectedBody == kWorld))
		{
			myErrors.push_back(std::format("node {}'s joint: a body it joins is left out", joint.node));
			continue;
		}
		physics::Simulation trial(2, executor);
		auto trialOf = [&](int32_t body) -> std::optional<physics::BodyId>
		{
			if (body == kWorld)
				return std::nullopt;
			auto added = trial.Add(myImpl->bodies[static_cast<size_t>(body)], myImpl->materials);
			ENSUREF(added.has_value(), "a body that was added isn't: {}", added.error());
			return *added;
		};
		auto first = trialOf(inMeters.body);
		auto second = trialOf(inMeters.connectedBody);
		if (auto joined = trial.Join(inMeters, first, second); !joined)
		{
			myErrors.push_back(joined.error());
			continue;
		}
		myImpl->joints.push_back(std::move(inMeters));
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
	for (const auto& joint : impl.joints)
	{
		auto idOf = [&impl](int32_t body)
		{ return body == asset::physics::Joint::kWorld ? std::nullopt : std::optional(impl.ids[static_cast<size_t>(body)]); };
		auto joined = impl.simulation->Join(joint, idOf(joint.body), idOf(joint.connectedBody));
		ENSUREF(joined.has_value(), "a joint that was joined isn't: {}", joined.error());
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
