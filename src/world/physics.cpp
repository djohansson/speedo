#include "physics.h"
#include "ocean.h"

#include <core/assert.h>
#include <core/task.h>
#include <core/taskexecutor.h>
#include <core/utils.h>

// Jolt's own first, then what it builds on
#include <Jolt/Jolt.h>

#include <Jolt/Core/Factory.h>
#include <Jolt/Core/FixedSizeFreeList.h>
#include <Jolt/Core/JobSystemWithBarrier.h>
#include <Jolt/Core/TempAllocator.h>
#include <Jolt/Physics/Body/BodyCreationSettings.h>
#include <Jolt/Physics/Body/BodyLock.h>
#include <Jolt/Physics/Collision/BroadPhase/BroadPhaseLayerInterfaceTable.h>
#include <Jolt/Physics/Collision/ContactListener.h>
#include <Jolt/Physics/Collision/BroadPhase/ObjectVsBroadPhaseLayerFilterTable.h>
#include <Jolt/Physics/Collision/ObjectLayerPairFilterTable.h>
#include <Jolt/Physics/Collision/Shape/BoxShape.h>
#include <Jolt/Physics/Collision/Shape/CapsuleShape.h>
#include <Jolt/Physics/Collision/Shape/ConvexHullShape.h>
#include <Jolt/Physics/Collision/Shape/CylinderShape.h>
#include <Jolt/Physics/Collision/Shape/MeshShape.h>
#include <Jolt/Physics/Collision/Shape/OffsetCenterOfMassShape.h>
#include <Jolt/Physics/Collision/Shape/PlaneShape.h>
#include <Jolt/Physics/Collision/Shape/RotatedTranslatedShape.h>
#include <Jolt/Physics/Collision/Shape/ScaledShape.h>
#include <Jolt/Physics/Collision/Shape/SphereShape.h>
#include <Jolt/Physics/Collision/Shape/StaticCompoundShape.h>
#include <Jolt/Physics/Collision/Shape/TaperedCapsuleShape.h>
#include <Jolt/Physics/Collision/Shape/TaperedCylinderShape.h>
#include <Jolt/Physics/Constraints/DistanceConstraint.h>
#include <Jolt/Physics/PhysicsSystem.h>
#include <Jolt/RegisterTypes.h>

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <format>
#include <limits>
#include <mutex>
#include <print>
#include <type_traits>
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

// a body's colliders' materials, one each (by its colliders' order, which their leaf shapes' user data index), which its
// body's user data points to (the simulation owns them): what a contact's friction and restitution are combined from
struct ColliderMaterials
{
	std::vector<asset::physics::Material> materials;
};

const asset::physics::Material& MaterialOf(const JPH::Body& body, const JPH::SubShapeID& subShape)
{
	const auto* colliders = std::bit_cast<const ColliderMaterials*>(body.GetUserData());
	return colliders->materials[body.GetShape()->GetSubShapeUserData(subShape)];
}

// the extension's combining (asset::physics::Combined), of the materials' dynamic friction (Jolt's one coefficient)
float CombineFriction(const JPH::Body& body, const JPH::SubShapeID& subShape, const JPH::Body& other, const JPH::SubShapeID& otherSubShape)
{
	const auto& material = MaterialOf(body, subShape);
	const auto& otherMaterial = MaterialOf(other, otherSubShape);
	return asset::physics::Combined(
		material.dynamicFriction, material.frictionCombine, otherMaterial.dynamicFriction, otherMaterial.frictionCombine);
}

float CombineRestitution(const JPH::Body& body, const JPH::SubShapeID& subShape, const JPH::Body& other, const JPH::SubShapeID& otherSubShape)
{
	const auto& material = MaterialOf(body, subShape);
	const auto& otherMaterial = MaterialOf(other, otherSubShape);
	return asset::physics::Combined(
		material.restitution, material.restitutionCombine, otherMaterial.restitution, otherMaterial.restitutionCombine);
}

using ShapeRef = JPH::RefConst<JPH::Shape>;

// what keeps the bodies a joint joins from colliding with each other (the extension's default, see Simulation::Join): their
// pairs, made before the steps, which read them from the step's jobs
class JoinedContacts final : public JPH::ContactListener
{
public:
	void Add(JPH::BodyID body, JPH::BodyID other) { myPairs.insert(InternalKeyOf(body, other)); }

	JPH::ValidateResult OnContactValidate(
		const JPH::Body& body, const JPH::Body& other, JPH::RVec3Arg /*baseOffset*/, const JPH::CollideShapeResult& /*result*/) override
	{
		return myPairs.contains(InternalKeyOf(body.GetID(), other.GetID())) ? JPH::ValidateResult::RejectAllContactsForThisBodyPair
																	 : JPH::ValidateResult::AcceptAllContactsForThisBodyPair;
	}

private:
	static uint64_t InternalKeyOf(JPH::BodyID body, JPH::BodyID other)
	{
		uint32_t first = body.GetIndexAndSequenceNumber();
		uint32_t second = other.GetIndexAndSequenceNumber();
		return (uint64_t{std::min(first, second)} << 32U) | std::max(first, second);
	}

	core::UnorderedSet<uint64_t> myPairs;
};

std::expected<ShapeRef, std::string> Made(const JPH::ShapeSettings::ShapeResult& result)
{
	if (result.HasError())
		return std::unexpected(std::string(std::string_view(result.GetError())));
	return ShapeRef(result.Get());
}

// Jolt's rounding of a convex shape's corners (m), no more than its smallest extent allows
float ConvexRadius(float smallest)
{
	return std::min(JPH::cDefaultConvexRadius, smallest);
}

// a collider's shape about its own origin, unscaled (a triangle collider's in its body's space), its leaf shapes' user
// data its collider's index
std::expected<ShapeRef, std::string> ShapeOf(const asset::physics::Shape& shape, bool dynamic, uint64_t collider)
{
	using namespace asset::physics;
	auto leaf = [collider]<typename Settings>(Settings&& settings)
	{
		settings.mUserData = collider;
		if constexpr (std::is_base_of_v<JPH::ConvexShapeSettings, std::remove_cvref_t<Settings>>)
			settings.SetDensity(kDensity);
		return Made(settings.Create());
	};
	return std::visit(
		[&](const auto& shape) -> std::expected<ShapeRef, std::string>
		{
			using T = std::decay_t<decltype(shape)>;
			if constexpr (std::is_same_v<T, Sphere>)
			{
				return leaf(JPH::SphereShapeSettings(shape.radius));
			}
			else if constexpr (std::is_same_v<T, Box>)
			{
				glm::vec3 half = 0.5F * shape.size;
				return leaf(JPH::BoxShapeSettings(ToJolt(half), ConvexRadius(std::min({half.x, half.y, half.z}))));
			}
			else if constexpr (std::is_same_v<T, Capsule>)
			{
				float halfHeight = 0.5F * shape.height;
				if (shape.radiusTop == shape.radiusBottom)
					return leaf(JPH::CapsuleShapeSettings(halfHeight, shape.radiusTop));
				return leaf(JPH::TaperedCapsuleShapeSettings(halfHeight, shape.radiusTop, shape.radiusBottom));
			}
			else if constexpr (std::is_same_v<T, Cylinder>)
			{
				float halfHeight = 0.5F * shape.height;
				float radius = ConvexRadius(std::min({halfHeight, shape.radiusTop, shape.radiusBottom}));
				if (shape.radiusTop == shape.radiusBottom)
					return leaf(JPH::CylinderShapeSettings(halfHeight, shape.radiusTop, radius));
				return leaf(JPH::TaperedCylinderShapeSettings(halfHeight, shape.radiusTop, shape.radiusBottom, radius));
			}
			else if constexpr (std::is_same_v<T, Plane>)
			{
				if (!shape.sizeX || !shape.sizeZ)
				{
					if (dynamic)
						return std::unexpected("an unbounded plane on a dynamic body");
					return leaf(JPH::PlaneShapeSettings(JPH::Plane(JPH::Vec3::sAxisY(), 0.0F)));
				}
				float halfThickness = 0.5F * kPlaneThickness;
				auto box = leaf(JPH::BoxShapeSettings(
					JPH::Vec3(0.5F * *shape.sizeX, halfThickness, 0.5F * *shape.sizeZ), ConvexRadius(halfThickness)));
				if (!box || shape.doubleSided)
					return box;
				return Made(JPH::RotatedTranslatedShapeSettings(JPH::Vec3(0.0F, -halfThickness, 0.0F), JPH::Quat::sIdentity(), *box).Create());
			}
			else
			{
				static_assert(std::is_same_v<T, Triangles>);
				if (shape.convexHull || dynamic)
				{
					JPH::Array<JPH::Vec3> points;
					points.reserve(shape.positions.size());
					for (const auto& position : shape.positions)
						points.push_back(ToJolt(position));
					return leaf(JPH::ConvexHullShapeSettings(points));
				}
				JPH::VertexList vertices;
				vertices.reserve(shape.positions.size());
				for (const auto& position : shape.positions)
					vertices.emplace_back(position.x, position.y, position.z);
				JPH::IndexedTriangleList triangles;
				triangles.reserve(shape.indices.size() / 3);
				for (size_t indexIt = 0; indexIt + 2 < shape.indices.size(); indexIt += 3)
					triangles.emplace_back(shape.indices[indexIt], shape.indices[indexIt + 1], shape.indices[indexIt + 2]);
				return leaf(JPH::MeshShapeSettings(std::move(vertices), std::move(triangles)));
			}
		},
		shape);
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
		system.SetCombineFriction(CombineFriction);
		system.SetCombineRestitution(CombineRestitution);
		system.SetContactListener(&joined);
		bodies.reserve(bodyCount);
		colliderMaterials.reserve(bodyCount);
	}

	ExecutorJobSystem jobs;
	JPH::TempAllocatorImpl temporaries{kStepByteCount};
	JPH::BroadPhaseLayerInterfaceTable broadPhaseLayers;
	JPH::ObjectLayerPairFilterTable layerPairs;
	std::unique_ptr<JPH::ObjectVsBroadPhaseLayerFilterTable> layerVsBroadPhase;
	// each body's colliders' materials (its user data points to them; before the system, to outlive its bodies)
	std::vector<std::unique_ptr<ColliderMaterials>> colliderMaterials;
	JoinedContacts joined; // (before the system, which calls it)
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

std::expected<BodyId, std::string>
Simulation::Add(const asset::physics::Body& body, std::span<const asset::physics::Material> materials, bool floats)
{
	const auto& motion = body.motion;
	bool dynamic = motion && !motion->kinematic;
	if (body.colliders.empty())
		return std::unexpected(std::format("node {}'s body has no colliders", body.node));

	// its shape: its one collider's, or a compound of them, its colliders' materials beside it
	auto colliderMaterials = std::make_unique<ColliderMaterials>();
	colliderMaterials->materials.reserve(body.colliders.size());
	JPH::StaticCompoundShapeSettings compound;
	ShapeRef shape;
	for (size_t colliderIt = 0; colliderIt < body.colliders.size(); colliderIt++)
	{
		const auto& collider = body.colliders[colliderIt];
		ENSUREF(std::cmp_less(collider.material, materials.size()), "a collider's material {} of {}", collider.material, materials.size());
		colliderMaterials->materials.push_back(
			collider.material >= 0 ? materials[static_cast<size_t>(collider.material)] : asset::physics::Material{});
		auto made = ShapeOf(collider.shape, dynamic, colliderIt);
		if (made && collider.scale != glm::vec3(1.0F))
			made = Made(JPH::ScaledShapeSettings(*made, (*made)->MakeScaleValid(ToJolt(collider.scale))).Create());
		bool placed = collider.position != glm::vec3(0.0F) || collider.rotation != glm::identity<glm::quat>();
		if (made && placed && body.colliders.size() == 1)
			made = Made(JPH::RotatedTranslatedShapeSettings(ToJolt(collider.position), ToJolt(collider.rotation), *made).Create());
		if (!made)
			return std::unexpected(std::format("node {}'s collider: {}", collider.node, made.error()));
		if (body.colliders.size() == 1)
			shape = *made;
		else
			compound.AddShape(ToJolt(collider.position), ToJolt(collider.rotation), *made);
	}
	if (body.colliders.size() > 1)
	{
		auto made = Made(compound.Create());
		if (!made)
			return std::unexpected(std::format("node {}'s colliders: {}", body.node, made.error()));
		shape = *made;
	}
	if (motion && motion->centerOfMass)
	{
		auto made = Made(JPH::OffsetCenterOfMassShapeSettings(ToJolt(*motion->centerOfMass) - shape->GetCenterOfMass(), shape).Create());
		if (!made)
			return std::unexpected(std::format("node {}'s center of mass: {}", body.node, made.error()));
		shape = *made;
	}

	JPH::EMotionType type = JPH::EMotionType::Static;
	if (motion)
		type = motion->kinematic ? JPH::EMotionType::Kinematic : JPH::EMotionType::Dynamic;
	JPH::BodyCreationSettings settings(shape, ToJolt(body.position), ToJolt(body.rotation), type, motion ? kMovingLayer : kStillLayer);
	settings.mUserData = std::bit_cast<uint64_t>(colliderMaterials.get());
	bool floating = floats && dynamic;
	// (what floats never sleeps: the water moves it, by impulses that don't wake it, see Step)
	settings.mAllowSleeping = !floating;
	if (motion)
	{
		settings.mLinearVelocity = ToJolt(body.rotation * motion->linearVelocity);
		settings.mAngularVelocity = ToJolt(body.rotation * motion->angularVelocity);
		settings.mGravityFactor = motion->gravityFactor;
		if (motion->mass && *motion->mass > 0.0F)
		{
			settings.mOverrideMassProperties = JPH::EOverrideMassProperties::CalculateInertia;
			settings.mMassPropertiesOverride.mMass = *motion->mass;
		}
	}
	auto& bodyInterface = myImpl->system.GetBodyInterface();
	JPH::Body* created = bodyInterface.CreateBody(settings);
	ENSUREF(created != nullptr, "more bodies than the simulation's room ({})", myImpl->bodies.capacity());
	if (dynamic)
	{
		// (an infinite mass, or inertia about an axis, the file's 0, is Jolt's inverse 0)
		JPH::MotionProperties& properties = *created->GetMotionProperties();
		if (motion->mass == 0.0F)
			properties.SetInverseMass(0.0F);
		if (motion->inertiaDiagonal)
		{
			glm::vec3 inverse = glm::vec3(1.0F) / *motion->inertiaDiagonal;
			for (glm::length_t axis = 0; axis < 3; axis++)
				inverse[axis] = (*motion->inertiaDiagonal)[axis] > 0.0F ? inverse[axis] : 0.0F;
			properties.SetInverseInertia(ToJolt(inverse), ToJolt(motion->inertiaOrientation.value_or(glm::identity<glm::quat>())));
		}
		if (floating)
		{
			// the water's density over its own
			float buoyancy = kWaterDensity * shape->GetVolume() * properties.GetInverseMass();
			myImpl->floating.push_back({.body = created->GetID(), .buoyancy = buoyancy});
		}
	}
	bodyInterface.AddBody(created->GetID(), motion ? JPH::EActivation::Activate : JPH::EActivation::DontActivate);
	myImpl->bodies.push_back(created->GetID());
	myImpl->colliderMaterials.push_back(std::move(colliderMaterials));
	return static_cast<BodyId>(myImpl->bodies.size() - 1);
}

std::expected<void, std::string>
Simulation::Join(const asset::physics::Joint& joint, std::optional<BodyId> body, std::optional<BodyId> connected)
{
	ENSUREF(body || connected, "node {}'s joint joins the world to itself", joint.node);
	constexpr uint8_t kAllAxes = 7; // x, y and z
	if (joint.limits.size() != 1 || joint.limits[0].linearAxes != kAllAxes)
		return std::unexpected(std::format(
			"node {}'s joint: only a distance between its frames is simulated yet (one limit on all three linear axes)", joint.node));
	const auto& limit = joint.limits[0];
	float min = std::max(limit.min.value_or(0.0F), 0.0F);
	float max = limit.max.value_or(std::numeric_limits<float>::max());
	if (min > max)
		return std::unexpected(std::format("node {}'s joint: its distance's least {} is past its most {}", joint.node, min, max));

	// (the frames in the world, where the bodies are now: Jolt's constraint takes them as they are there)
	auto& bodyInterface = myImpl->system.GetBodyInterface();
	auto idOf = [this](std::optional<BodyId> which) { return which ? myImpl->bodies[static_cast<size_t>(*which)] : JPH::BodyID(); };
	auto worldOf = [&](std::optional<BodyId> which, const glm::vec3& position)
	{
		if (!which)
			return JPH::RVec3(ToJolt(position));
		JPH::BodyID joltId = idOf(which);
		return bodyInterface.GetPosition(joltId) + (bodyInterface.GetRotation(joltId) * ToJolt(position));
	};
	JPH::DistanceConstraintSettings settings;
	settings.mSpace = JPH::EConstraintSpace::WorldSpace;
	settings.mPoint1 = worldOf(body, joint.position);
	settings.mPoint2 = worldOf(connected, joint.connectedPosition);
	settings.mMinDistance = min;
	settings.mMaxDistance = max;
	if (limit.stiffness)
		settings.mLimitsSpringSettings = JPH::SpringSettings(JPH::ESpringMode::StiffnessAndDamping, *limit.stiffness, limit.damping);
	// (a world's side is Jolt's fixed body)
	myImpl->system.AddConstraint(bodyInterface.CreateConstraint(&settings, idOf(body), idOf(connected)));
	if (!joint.collide && body && connected)
		myImpl->joined.Add(idOf(body), idOf(connected));
	return {};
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
