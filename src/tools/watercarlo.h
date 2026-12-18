#pragma once

#include <gfx/ocean.h>

#include <core/math.h>

#include <glm/geometric.hpp>
#include <glm/vec3.hpp>

#include <cstddef>
#include <cstdint>
#include <numbers>
#include <vector>

// a Monte Carlo of the light in a deep sea under a flat surface (assettest's reference for the water's light, and what makes
// gfx::ocean's tables of the light under it): photons enter through the surface (Fresnel's, seawater's index), take
// exponential steps of the water's attenuation, are weighted by its albedo at each scattering, scatter by pure water's
// phase function (1 + 0.9249 cos^2: a depolarization of 0.039, Zhang et al. 2009, as the Ocean Optics Web Book gives it) or
// the particles' (Fournier and Forand's of n 1.10 and mu 3.5835, whose backscattering share is Petzold's average particle's
// 0.0183, as the book gives them), and reflect back down from under the surface (Fresnel's, all of it past the critical
// angle). z is down
namespace watercarlo
{

constexpr double kPi = std::numbers::pi;
constexpr double kIndex = gfx::ocean::kSeaWaterIndex;
constexpr double kWaterAnisotropy = (1.0 - 0.039) / (1.0 + 0.039);
constexpr double kParticleIndex = 1.10;
constexpr double kParticleSlope = 3.5835;

// unpolarized, from a medium of index from into one of index to, at an angle's cosine: 1 past the critical angle
[[nodiscard]] double Fresnel(double cosine, double from, double to);
// pure water's phase function (per steradian) at an angle's cosine
[[nodiscard]] double WaterPhase(double cosine);
// Fournier and Forand's per steradian at an angle (rad), as Fournier and Jonasz 1999 write it (the book's eqs. 1 and 2); at
// delta 1, where its first part is 0 over 0, the mean of either side
[[nodiscard]] double ParticlePhase(double angle);

// the particles' phase function tabulated: angles pi t^3 over kTableCount steps of t, dense toward 0, where it grows as
// about angle^-1.42; its values there, and its cumulative by the trapezoids of 2 pi p sin (total: its integral)
struct ParticleTable
{
	static constexpr size_t kTableCount = 8192;
	std::vector<double> angles;
	std::vector<double> phases;
	std::vector<double> cumulative;
	double total = 0.0;

	ParticleTable();
	// its value at an angle (rad), over its integral
	[[nodiscard]] double At(double angle) const;
	// the angle (rad) at which its cumulative is a number's share (in [0, 1]) of its integral
	[[nodiscard]] double Sample(double uniform) const;
};

// xorshift64*, seeded by a chunk's index: each chunk its own numbers, uniform in (0, 1)
class Random
{
public:
	explicit Random(uint32_t chunk)
		: myState(0x9E3779B97F4A7C15ULL * (static_cast<uint64_t>(chunk) + 1U))
	{}
	double operator()()
	{
		myState ^= myState >> 12U;
		myState ^= myState << 25U;
		myState ^= myState >> 27U;
		return (static_cast<double>((myState * 2685821657736338717ULL) >> 11U) + 0.5) / 9007199254740992.0;
	}

private:
	uint64_t myState;
};

// a water's optics as its photons take them: its attenuation and albedo (1/m), pure water's share of its scattering, and
// the share of the particles' light within a forward cone that goes on as it went (neither scattered nor lost, as the
// direct beam keeps it, see gfx::ocean::kParticleConeShare; 0 for none)
struct Medium
{
	double attenuation = 0.0;
	double albedo = 0.0;
	double pureShare = 0.0;
	double coneShare = 0.0;
};
[[nodiscard]] Medium MediumOf(const gfx::ocean::WaterOptics& optics, double coneShare);

// a photon as it enters the water under the surface: its way (a unit vector, z down) and its weight
struct Entry
{
	glm::dvec3 direction{0.0, 0.0, 1.0};
	double weight = 1.0;
};

// photonCount photons of a chunk (its numbers random's): each enter(random)'s, scored at each scattering by
// score(depth, direction, weight, scatterings) before it turns (weight its albedo's at that scattering, scatterings the
// how manieth it is, the first 1), Russian roulette under a thousandth
template <typename Enter, typename Score>
void Walk(const Medium& medium, const ParticleTable& particles, Random& random, size_t photonCount, Enter&& enter, Score&& score)
{
	auto log = [](double value) { return core::Log2(value) * std::numbers::ln2; };
	for (size_t photonIt = 0; photonIt < photonCount; photonIt++)
	{
		Entry entry = enter(random);
		glm::dvec3 direction = entry.direction;
		double weight = entry.weight;
		double depth = 0.0;
		uint32_t scatterings = 0;
		for (;;)
		{
			double next = depth - (log(random()) / medium.attenuation * direction.z);
			if (next < 0.0)
			{
				// (up through the surface: what it reflects goes on down, the rest of the step mirrored)
				weight *= Fresnel(-direction.z, kIndex, 1.0);
				direction.z = -direction.z;
				depth = -next;
				continue;
			}
			depth = next;
			weight *= medium.albedo;
			score(depth, direction, weight, ++scatterings);
			// (the scattering: pure water's, by rejection, or the particles', by the table, about the way it went)
			double cosine = 0.0;
			if (random() < medium.pureShare)
			{
				do
					cosine = (2.0 * random()) - 1.0;
				while (random() * (1.0 + kWaterAnisotropy) > 1.0 + (kWaterAnisotropy * cosine * cosine));
			}
			else
				cosine = core::Cos(particles.Sample(medium.coneShare + (random() * (1.0 - medium.coneShare))));
			double sine = std::sqrt(std::max(1.0 - (cosine * cosine), 0.0));
			double turn = 2.0 * kPi * random();
			glm::dvec3 across = std::abs(direction.z) < 0.9 ? glm::dvec3(0.0, 0.0, 1.0) : glm::dvec3(1.0, 0.0, 0.0);
			glm::dvec3 tangent = glm::normalize(glm::cross(direction, across));
			glm::dvec3 bitangent = glm::cross(direction, tangent);
			direction = glm::normalize((direction * cosine) + (tangent * (sine * core::Cos(turn))) + (bitangent * (sine * core::Sin(turn))));
			if (weight < 1e-3)
			{
				if (random() >= 0.1)
					break;
				weight *= 10.0;
			}
		}
	}
}

} // namespace watercarlo
