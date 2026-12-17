#pragma once

#include <glm/gtc/quaternion.hpp>
#include <glm/vec3.hpp>

#include <cstdint>
#include <numeric>
#include <optional>
#include <variant>
#include <vector>

// what a model file says moves and collides (glTF's KHR_physics_rigid_bodies, with KHR_implicit_shapes for its shapes),
// as the file says it: its bodies at rest, their colliders and materials. world simulates them (world/physics.h). the
// extensions are drafts (KhronosGroup/glTF pull requests 2424 and 2370); their joints, triggers and collision filters aren't
// read yet
namespace asset::physics
{

// KHR_implicit_shapes' shapes, centered on their node's origin, a cylinder's and a capsule's axis along its y (their
// bottom radius at -y), a plane's normal along its y
struct Sphere
{
	float radius = 0.5F;
};

struct Box
{
	glm::vec3 size{1.0F}; // full extents
};

struct Capsule
{
	float height = 0.5F; // between the caps' centers
	float radiusBottom = 0.25F;
	float radiusTop = 0.25F;
};

struct Cylinder
{
	float height = 0.5F;
	float radiusBottom = 0.25F;
	float radiusTop = 0.25F;
};

struct Plane
{
	std::optional<float> sizeX; // none: unbounded
	std::optional<float> sizeZ;
	bool doubleSided = false;
};

// a collider made of a mesh (geometry.node: the node's meshes and its descendants', at rest), its triangles in its body's
// space (Collider's transform is the identity), or their convex hull
struct Triangles
{
	std::vector<glm::vec3> positions;
	std::vector<uint32_t> indices; // three per triangle
	bool convexHull = false;
};

using Shape = std::variant<Sphere, Box, Capsule, Cylinder, Plane, Triangles>;

// how a collider's friction or restitution combines with the other's in a contact
enum class Combine : uint8_t
{
	kAverage,
	kMinimum,
	kMaximum,
	kMultiply,
};

// two colliders' values in a contact, combined by the extension's rule: average if either asks for it, else the minimum
// if either does, else the maximum, else their product; where neither asks (the extension doesn't say), their average
[[nodiscard]] constexpr float Combined(float value, std::optional<Combine> mode, float other, std::optional<Combine> otherMode) noexcept
{
	auto either = [&](Combine combine) { return mode == combine || otherMode == combine; };
	if (either(Combine::kAverage) || (!mode && !otherMode))
		return std::midpoint(value, other);
	if (either(Combine::kMinimum))
		return value < other ? value : other;
	if (either(Combine::kMaximum))
		return value > other ? value : other;
	return value * other;
}

struct Material
{
	float staticFriction = 0.6F;
	float dynamicFriction = 0.6F;
	float restitution = 0.0F;
	std::optional<Combine> frictionCombine; // none: the simulation's own
	std::optional<Combine> restitutionCombine;
};

// a shape where it is in its body: placed by position and rotation, sized by scale (the absolute of its nodes' scale
// from its body's on, which the file's sizes are multiplied by)
struct Collider
{
	Shape shape;
	glm::vec3 position{0.0F};
	glm::quat rotation = glm::identity<glm::quat>();
	glm::vec3 scale{1.0F};
	int32_t material = -1; // into Bodies::materials, -1 for the simulation's default
	uint32_t node = 0; // the file's node it is on
};

// a body's motion (KHR_physics_rigid_bodies' motion): its node moves, and its descendants with it, but those with a
// motion of their own. its values in its body's space: the file's, in its node's, with the node's scale applied to the
// center and the velocity (the inertia's orientation as given, a mirrored node's too); what it leaves out the simulation
// works out from its colliders
struct Motion
{
	bool kinematic = false; // moved, not pushed: as if of infinite mass, at a constant velocity
	std::optional<float> mass; // kg, 0 for an infinite mass
	std::optional<glm::vec3> centerOfMass;
	std::optional<glm::vec3> inertiaDiagonal; // kg m^2, about inertiaOrientation's axes, 0 for an infinite one
	std::optional<glm::quat> inertiaOrientation;
	glm::vec3 linearVelocity{0.0F}; // m/s
	glm::vec3 angularVelocity{0.0F}; // rad/s
	float gravityFactor = 1.0F;
};

// a rigid body at rest: its node's place in the world (its scale goes to its colliders), its motion (none: it stands
// still, a static collider's own body) and its colliders, a compound where there are several
struct Body
{
	uint32_t node = 0; // the file's node (see SceneAnimationData::nodes, which a moving one's are kept in)
	glm::vec3 position{0.0F};
	glm::quat rotation = glm::identity<glm::quat>();
	// its node's scale in the world (negative along x where the node mirrors), which its colliders carry and its node takes
	// back where the body puts it (see ScenePlacement)
	glm::vec3 scale{1.0F};
	std::optional<Motion> motion;
	std::vector<Collider> colliders;
};

struct Bodies
{
	std::vector<Body> bodies;
	std::vector<Material> materials;

	[[nodiscard]] bool Empty() const noexcept { return bodies.empty(); }
};

} // namespace asset::physics
