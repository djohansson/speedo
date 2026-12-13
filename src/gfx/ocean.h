#pragma once

#include <gfx/shaders/capi.h>

#include <array>

// the ocean's waves (docs/ocean-plan.md; the gpu's simulation is shaders/ocean.h's and ocean.slang's): their settings, physical,
// and what the gpu is given of them (OceanData). cpu only
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
{

// the cascades' patches (m): the coarsest holds the longest swells (a 20 s swell is 624 m long), the finest the ripples of a few
// centimeters (its texels are 3.3 cm); none a multiple of another, so that their repeats don't line up
constexpr std::array<float, SHADER_TYPES_OCEAN_CASCADE_COUNT> kCascadeSizes{2000.0F, 310.0F, 53.0F, 8.4F};
// where a cascade's band of wave numbers ends and the next's begins: at this many of the finer cascade's steps (2 pi over its
// size), so that its longest waves, which its coarse steps draw poorly, are the coarser's
constexpr float kBandStepCount = 6.0F;
// JONSWAP's peak enhancement (the North Sea's mean, Hasselmann et al. 1973), the wind's sea's and the swell's
constexpr float kGamma = 3.3F;
// the swell's spread's s at its peak (see OceanSwellSpread), narrowest and broadest (Goda's: 75 for a swell from far away, 10
// for the wind's own sea), between which its Spread setting goes (log-linearly, 0 to 1)
constexpr float kSwellNarrowS = 75.0F;
constexpr float kSwellBroadS = 10.0F;

// the defaults: a fresh breeze (Beaufort 5) blowing over 100 km of sea (significant height 2.1 m, its peak's period 6.2 s:
// Beaufort's probable 2 m), the clouds' wind's direction, deep water, a swell of 1 m and 11 s from another direction
constexpr float kDefaultWindSpeed = 10.0F;
constexpr float kDefaultWindDirection = 30.0F;
constexpr float kDefaultFetch = 100.0F;
constexpr float kDefaultDepth = 0.0F;
constexpr float kDefaultSwellHeight = 1.0F;
constexpr float kDefaultSwellPeriod = 11.0F;
constexpr float kDefaultSwellDirection = 75.0F;
constexpr float kDefaultSwellSpread = 0.5F;
constexpr float kDefaultChoppiness = 0.8F;
// the foam (see OceanFoam): made where the surface's Jacobian is under the threshold, fading over its life (s). to be calibrated
// against the whitecaps' coverage by the wind (docs/ocean-plan.md, step 3)
constexpr float kFoamThreshold = 0.3F;
constexpr float kFoamGain = 2.0F;
constexpr float kFoamLife = 3.0F;

// the waves' settings (the Environment window's Ocean, docs/ocean-plan.md): the wind 10 m over the sea (m/s) and its direction
// (degrees from +x toward +z, where it blows toward), the fetch (km: how far it has blown over the sea), the water's depth (m;
// 0: deep), the swell's significant height (m; 0: none), its peak's period (s), its direction (degrees, where it travels
// toward) and its spread (0 narrow to 1 broad), and the choppiness (Tessendorf's lambda)
struct Waves
{
	float windSpeed = kDefaultWindSpeed;
	float windDirection = kDefaultWindDirection;
	float fetch = kDefaultFetch;
	float depth = kDefaultDepth;
	float swellHeight = kDefaultSwellHeight;
	float swellPeriod = kDefaultSwellPeriod;
	float swellDirection = kDefaultSwellDirection;
	float swellSpread = kDefaultSwellSpread;
	float choppiness = kDefaultChoppiness;

	bool operator==(const Waves&) const = default;
};

// the variance of a deep sea's height (m^2) by a JONSWAP spectrum (see OceanJonswap) of energy alpha, its peak at angular
// frequency peak (rad/s), enhanced by gamma: integrated numerically, as the swell's alpha is found from its height
[[nodiscard]] double JonswapVariance(double alpha, double peak, double gamma);
// the wind's sea's JONSWAP (alpha, and its peak's angular frequency) for a wind (m/s) over a fetch (m) (Hasselmann et al.
// 1973), the fetch at most what makes a fully developed sea (Pierson and Moskowitz's peak: 0.855 g / U); {0, 0} without wind
[[nodiscard]] std::array<double, 2> WindJonswap(double windSpeed, double fetch);
// OceanData's cascades, spectrum, choppiness and foam for the waves (the time, the parity and the history are the frame's)
void SetWaves(OceanData& data, const Waves& waves);
// OceanData's time (see OceanPhase) at the ocean's (s, the scene's: wrapped by SHADER_TYPES_OCEAN_PERIOD, which the sea
// repeats over), and how far it went since the last frame (s)
void SetTime(OceanData& data, double time, float step);

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
