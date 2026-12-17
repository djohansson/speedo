#include "physics.h"
#include "ocean.h"

#include <core/assert.h>
#include <core/task.h>
#include <core/taskexecutor.h>

// Jolt's own first, then what it builds on
#include <Jolt/Jolt.h>

#include <Jolt/Core/Factory.h>
#include <Jolt/Core/FixedSizeFreeList.h>
#include <Jolt/Core/JobSystemWithBarrier.h>
#include <Jolt/Core/TempAllocator.h>
#include <Jolt/Physics/Body/BodyCreationSettings.h>
#include <Jolt/Physics/Body/BodyLock.h>
#include <Jolt/Physics/Collision/BroadPhase/BroadPhaseLayerInterfaceTable.h>
#include <Jolt/Physics/Collision/BroadPhase/ObjectVsBroadPhaseLayerFilterTable.h>
#include <Jolt/Physics/Collision/ObjectLayerPairFilterTable.h>
#include <Jolt/Physics/Collision/Shape/BoxShape.h>
#include <Jolt/Physics/Collision/Shape/SphereShape.h>
#include <Jolt/Physics/PhysicsSystem.h>
#include <Jolt/RegisterTypes.h>

#include <array>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <mutex>
#include <print>
#include <vector>

namespace world::physics
{

namespace
{

// what stands still and what moves, the layers Jolt sorts bodies into: the still never collide with each other
constexpr JPH::ObjectLayer kStillLayer = 0;
constexpr JPH::ObjectLayer kMovingLayer = 1;
constexpr JPH::uint kLayerCount = 2;
// (the broad phase's, one each)
constexpr JPH::uint kBroadPhaseLayerCount = 2;
// how many pairs of bodies whose bounds touch, and contacts among them, a body may have in a step: Jolt's capacities, a
// hard failure past them (see Simulation::Step)
constexpr JPH::uint kBodyPairCountPerBody = 8;
constexpr JPH::uint kContactCountPerBody = 8;
// the memory a step takes for its temporaries (bytes)
constexpr size_t kStepByteCount = size_t{4} << 20;
// how much the water slows what moves through it, along and about its axes (Jolt's suggestions)
constexpr float kLinearDrag = 0.5F;
constexpr float kAngularDrag = 0.01F;
// and how much it damps a floating body's heave, a share of the critical damping: Jolt's drag is quadratic in the speed and
// leaves a body bobbing for half a minute, where a body heaving sends out waves, which damp it linearly (of the order of a
// tenth to a third of the critical damping for a box, the more the wider it is against its draft; seakeeping texts, e.g.
// Faltinsen, "Sea Loads on Ships and Offshore Structures", 1990): a fifth, between, settles it within a few swings
constexpr float kHeaveDampingRatio = 0.2F;

// a footprint's corners and middle, where the water's plane under a floating body is found
constexpr size_t kFootprintPointCount = 5;

JPH::Vec3 ToJolt(const glm::vec3& value)
{
	return {value.x, value.y, value.z};
}
JPH::Quat ToJolt(const glm::quat& value)
{
	return {value.x, value.y, value.z, value.w};
}
glm::vec3 FromJolt(JPH::Vec3Arg value)
{
	return {value.GetX(), value.GetY(), value.GetZ()};
}
glm::quat FromJolt(JPH::QuatArg value)
{
	return {value.GetW(), value.GetX(), value.GetY(), value.GetZ()};
}

// what Jolt reports, printed (its hook takes a printf format)
constexpr size_t kTraceCharCount = 1024;
void Trace(const char* format, ...) //NOLINT(modernize-avoid-variadic-functions, cert-dcl50-cpp): Jolt's signature
{
	std::array<char, kTraceCharCount> text{};
	va_list arguments;
	va_start(arguments, format);
	(void)std::vsnprintf(text.data(), text.size(), format, arguments);
	va_end(arguments);
	std::println(stderr, "jolt: {}", text.data());
}

// Jolt's process-wide state: its allocations through malloc (mimalloc, the process's), its types' factory, its reports
// printed. made by the first simulation, before anything of Jolt's is allocated, and kept to the end
class Registration
{
public:
	Registration()
	{
		JPH::RegisterDefaultAllocator();
		JPH::Trace = Trace;
		myFactory = std::make_unique<JPH::Factory>();
		JPH::Factory::sInstance = myFactory.get();
		JPH::RegisterTypes();
		ENSUREF(JPH::VerifyJoltVersionID(), "Jolt's headers were configured as its library wasn't");
	}
	Registration(const Registration&) = delete;
	Registration& operator=(const Registration&) = delete;
	~Registration()
	{
		JPH::UnregisterTypes();
		JPH::Factory::sInstance = nullptr;
	}

private:
	std::unique_ptr<JPH::Factory> myFactory; // (made through the allocator, once registered)
};

// Jolt's jobs as tasks on the executor (no threads of its own). a step's waits are its barriers' (JobSystemWithBarrier's):
// the waiting thread runs every job of the barrier that can run, and waits only while the rest run on other threads or
// wait on those, so it never waits for a job no thread has taken (docs/notes/core.md, tasks never wait on another)
class ExecutorJobSystem final : public JPH::JobSystemWithBarrier
{
public:
	explicit ExecutorJobSystem(core::TaskExecutor& executor)
		: JobSystemWithBarrier(JPH::cMaxPhysicsBarriers)
		, myExecutor(executor)
	{
		myJobs.Init(JPH::cMaxPhysicsJobs, JPH::cMaxPhysicsJobs);
	}

	// the tasks queued since the last call, done: a job the waiting thread ran itself leaves its task queued, which still
	// releases the job, so a step ends with them (Join runs what is ready meanwhile)
	void JoinQueued()
	{
		std::vector<core::Future<void>> queued;
		{
			std::scoped_lock lock(myQueuedMutex);
			queued.swap(myQueued);
		}
		for (auto& future : queued)
			(void)myExecutor.Join(std::move(future));
	}

	// the executor's threads, and the one that waits
	[[nodiscard]] int GetMaxConcurrency() const override { return static_cast<int>(myExecutor.GetThreadCount()) + 1; }

	JobHandle CreateJob(const char* name, JPH::ColorArg color, const JobFunction& function, JPH::uint32 dependencyCount) override
	{
		JPH::uint32 index = myJobs.ConstructObject(name, color, this, function, dependencyCount);
		ENSUREF(index != decltype(myJobs)::cInvalidObjectIndex, "more than JPH::cMaxPhysicsJobs ({}) physics jobs at once", JPH::cMaxPhysicsJobs);
		Job* job = &myJobs.Get(index);
		JobHandle handle(job);
		if (dependencyCount == 0)
			QueueJob(job);
		return handle;
	}

protected:
	void QueueJob(Job* job) override
	{
		job->AddRef();
		auto task = core::CreateTask(
			[job]
			{
				(void)job->Execute();
				job->Release();
			});
		{
			std::scoped_lock lock(myQueuedMutex);
			myQueued.push_back(std::move(task.future));
		}
		myExecutor.Submit({&task.handle, 1});
	}

	void QueueJobs(Job** jobs, JPH::uint jobCount) override
	{
		for (JPH::uint jobIt = 0; jobIt < jobCount; jobIt++)
			QueueJob(jobs[jobIt]); //NOLINT(cppcoreguidelines-pro-bounds-pointer-arithmetic)
	}

	void FreeJob(Job* job) override { myJobs.DestructObject(job); }

private:
	core::TaskExecutor& myExecutor;
	JPH::FixedSizeFreeList<Job> myJobs;
	std::mutex myQueuedMutex;
	std::vector<core::Future<void>> myQueued;
};

} // namespace

struct Simulation::Impl
{
	explicit Impl(uint32_t bodyCount, core::TaskExecutor& executor)
		: jobs(executor)
		, broadPhaseLayers(kLayerCount, kBroadPhaseLayerCount)
		, layerPairs(kLayerCount)
	{
		broadPhaseLayers.MapObjectToBroadPhaseLayer(kStillLayer, JPH::BroadPhaseLayer(0));
		broadPhaseLayers.MapObjectToBroadPhaseLayer(kMovingLayer, JPH::BroadPhaseLayer(1));
		layerPairs.EnableCollision(kStillLayer, kMovingLayer);
		layerPairs.EnableCollision(kMovingLayer, kMovingLayer);
		// (which reads the two above as they are then)
		layerVsBroadPhase = std::make_unique<JPH::ObjectVsBroadPhaseLayerFilterTable>(broadPhaseLayers, kBroadPhaseLayerCount, layerPairs, kLayerCount);
		system.Init(bodyCount, 0, bodyCount * kBodyPairCountPerBody, bodyCount * kContactCountPerBody, broadPhaseLayers, *layerVsBroadPhase, layerPairs);
		system.SetGravity(JPH::Vec3(0.0F, -static_cast<float>(ocean::kGravity), 0.0F));
		bodies.reserve(bodyCount);
	}

	ExecutorJobSystem jobs;
	JPH::TempAllocatorImpl temporaries{kStepByteCount};
	JPH::BroadPhaseLayerInterfaceTable broadPhaseLayers;
	JPH::ObjectLayerPairFilterTable layerPairs;
	std::unique_ptr<JPH::ObjectVsBroadPhaseLayerFilterTable> layerVsBroadPhase;
	JPH::PhysicsSystem system;
	std::vector<JPH::BodyID> bodies;
	// the floating bodies, and the water's buoyancy for each (its density over theirs)
	struct Floating
	{
		JPH::BodyID body;
		float buoyancy = 1.0F;
	};
	std::vector<Floating> floating;
};

Simulation::Simulation(uint32_t bodyCount, core::TaskExecutor& executor)
{
	static Registration gRegistration;
	myImpl = std::make_unique<Impl>(bodyCount, executor);
}

Simulation::~Simulation() = default;

BodyId Simulation::Add(const BodyDesc& desc)
{
	JPH::Shape::ShapeResult shape = std::visit(
		[&desc](const auto& shape) -> JPH::Shape::ShapeResult
		{
			using T = std::decay_t<decltype(shape)>;
			if constexpr (std::is_same_v<T, Box>)
			{
				JPH::BoxShapeSettings settings(ToJolt(shape.halfExtents));
				settings.SetDensity(desc.density);
				return settings.Create();
			}
			else
			{
				JPH::SphereShapeSettings settings(shape.radius);
				settings.SetDensity(desc.density);
				return settings.Create();
			}
		},
		desc.shape);
	ENSUREF(!shape.HasError(), "a body's shape: {}", shape.GetError().c_str());
	JPH::EMotionType motion = JPH::EMotionType::Dynamic;
	switch (desc.motion)
	{
	case Motion::kStatic:
		motion = JPH::EMotionType::Static;
		break;
	case Motion::kKinematic:
		motion = JPH::EMotionType::Kinematic;
		break;
	case Motion::kDynamic:
		break;
	}
	JPH::BodyCreationSettings settings(
		shape.Get(), ToJolt(desc.position), ToJolt(desc.rotation), motion, desc.motion == Motion::kStatic ? kStillLayer : kMovingLayer);
	// (what floats never sleeps: the water moves it, by impulses that don't wake it, see Step)
	settings.mAllowSleeping = !desc.floats;
	auto& bodyInterface = myImpl->system.GetBodyInterface();
	JPH::BodyID body = bodyInterface.CreateAndAddBody(
		settings, desc.motion == Motion::kStatic ? JPH::EActivation::DontActivate : JPH::EActivation::Activate);
	ENSUREF(!body.IsInvalid(), "more bodies than the simulation's room ({})", myImpl->bodies.capacity());
	if (desc.floats)
		myImpl->floating.push_back({.body = body, .buoyancy = kWaterDensity / desc.density});
	myImpl->bodies.push_back(body);
	return static_cast<BodyId>(myImpl->bodies.size() - 1);
}

void Simulation::Step(float seconds, WaterHeights water)
{
	auto& bodyInterface = myImpl->system.GetBodyInterface();
	const auto& floating = myImpl->floating;
	if (!floating.empty())
	{
		// each floating body's footprint: its bounds' corners and middle across the water
		std::vector<glm::vec2> points(floating.size() * kFootprintPointCount);
		std::vector<glm::vec4> footprints(floating.size()); // its middle (x, z) and half extents (x, z)
		for (size_t floatingIt = 0; floatingIt < floating.size(); floatingIt++)
		{
			JPH::AABox bounds = bodyInterface.GetTransformedShape(floating[floatingIt].body).GetWorldSpaceBounds();
			glm::vec2 middle(bounds.GetCenter().GetX(), bounds.GetCenter().GetZ());
			glm::vec2 half(bounds.GetExtent().GetX(), bounds.GetExtent().GetZ());
			footprints[floatingIt] = glm::vec4(middle, half);
			auto corners = std::span(points).subspan(floatingIt * kFootprintPointCount, kFootprintPointCount);
			corners[0] = middle - half;
			corners[1] = middle + glm::vec2(half.x, -half.y);
			corners[2] = middle + glm::vec2(-half.x, half.y);
			corners[3] = middle + half;
			corners[4] = middle;
		}
		std::vector<float> heights(points.size());
		water(points, heights);
		// the plane through them, by least squares (the corners symmetric about the middle): its height at the middle the
		// points' mean, its slopes the mean of the corners' two differences across, over the footprint's width
		JPH::Vec3 gravity = myImpl->system.GetGravity();
		for (size_t floatingIt = 0; floatingIt < floating.size(); floatingIt++)
		{
			auto around = std::span(heights).subspan(floatingIt * kFootprintPointCount, kFootprintPointCount);
			const glm::vec4& footprint = footprints[floatingIt];
			float level = (around[0] + around[1] + around[2] + around[3] + around[4]) / static_cast<float>(kFootprintPointCount);
			float slopeX = footprint.z > 0.0F ? 0.5F * ((around[1] - around[0]) + (around[3] - around[2])) / (2.0F * footprint.z) : 0.0F;
			float slopeZ = footprint.w > 0.0F ? 0.5F * ((around[2] - around[0]) + (around[3] - around[1])) / (2.0F * footprint.w) : 0.0F;
			JPH::Vec3 normal = JPH::Vec3(-slopeX, 1.0F, -slopeZ).Normalized();
			JPH::BodyLockWrite lock(myImpl->system.GetBodyLockInterface(), floating[floatingIt].body);
			if (!lock.Succeeded())
				continue;
			JPH::Body& body = lock.GetBody();
			// (its speed before the buoyancy, whose impulse holds the step's lift against its gravity, to come in the step)
			float speed = body.GetLinearVelocity().Dot(normal);
			if (!body.ApplyBuoyancyImpulse(
					JPH::RVec3(footprint.x, level, footprint.y), normal, floating[floatingIt].buoyancy, kLinearDrag, kAngularDrag, JPH::Vec3::sZero(), gravity, seconds))
				continue;
			// its heave damped (see kHeaveDampingRatio): the water's spring under it, rho g A by its footprint's area, and its
			// mass make the critical damping, 2 sqrt(k m), of which it takes the ratio, against its speed along the normal
			// (the still water's none); implicit in the step, so that it never more than stops it
			float mass = 1.0F / body.GetMotionProperties()->GetInverseMass();
			float area = 4.0F * footprint.z * footprint.w;
			float stiffness = kWaterDensity * static_cast<float>(ocean::kGravity) * area;
			float damping = 2.0F * kHeaveDampingRatio * std::sqrt(stiffness * mass);
			float share = damping * seconds / mass;
			body.AddImpulse(-normal * (speed * mass * share / (1.0F + share)));
		}
	}
	JPH::EPhysicsUpdateError error = myImpl->system.Update(seconds, 1, &myImpl->temporaries, &myImpl->jobs);
	myImpl->jobs.JoinQueued();
	ENSUREF(
		error == JPH::EPhysicsUpdateError::None,
		"a physics step ran out of room ({:#x}: the bodies' pairs or contacts, kBodyPairCountPerBody ({}) or kContactCountPerBody ({}) a body)",
		static_cast<uint32_t>(error),
		kBodyPairCountPerBody,
		kContactCountPerBody);
}

BodyState Simulation::Get(BodyId body) const
{
	const auto& bodyInterface = myImpl->system.GetBodyInterface();
	JPH::BodyID id = myImpl->bodies[static_cast<size_t>(body)];
	return {
		.position = FromJolt(JPH::Vec3(bodyInterface.GetPosition(id))),
		.rotation = FromJolt(bodyInterface.GetRotation(id)),
		.velocity = FromJolt(bodyInterface.GetLinearVelocity(id)),
		.angularVelocity = FromJolt(bodyInterface.GetAngularVelocity(id)),
	};
}

} // namespace world::physics
