#pragma once

#include <world/shaders/sea.h>
#include <world/weather.h>

#include <array>
#include <cstddef>
#include <string_view>

// the sea's waves as the world has them (docs/ocean-plan.md, step 10): their physical settings, what the waves' functions
// take of them (OceanWaves, world/shaders/waves.h), and the spectra's statistics. the server and the client alike: cpu only,
// the same to the bit on every platform (core's math). gfx's ocean (gfx/ocean.h) draws them
namespace world::ocean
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
// gravity (m/s^2), as world/shaders/waves.h's kOceanGravity
constexpr double kGravity = 9.81;

// the waves' time the scene starts at (s, see Scene::GetOceanTime): a moment of the default sea, the user's pick
constexpr double kDefaultTime = 1753.374;
// the defaults (the user's picks, a sea to look at rather than a calibrated one): the wind's (weather::kDefaultWindSpeed,
// a fresh breeze, Beaufort 5) over its preset's fetch (see BeaufortFetch), deep water, a swell of 2 m and 11 s from another
// direction, from far away (its spread the narrowest)
constexpr float kDefaultFetch = 88.66F;
constexpr float kDefaultDepth = 0.0F;
constexpr float kDefaultSwellHeight = 2.0F;
constexpr float kDefaultSwellPeriod = 11.0F;
constexpr float kDefaultSwellDirection = 75.0F;
constexpr float kDefaultSwellSpread = 0.0F;
constexpr float kDefaultChoppiness = 0.8F;
// the wind's sea's chop (SeaState::chop, see OceanChop): how many times JONSWAP's energy its short waves hold (1: JONSWAP's
// own, which the checks against the measured slopes and heights are at), within 0 and kMostChop
constexpr float kDefaultChop = 4.0F;
constexpr float kMostChop = 8.0F;

// the Beaufort scale, the Ocean section's presets: each force's name, the least wind of its band (m/s, 10 m over the sea:
// WMO's), its mean wind (m/s: the Met Office's table; force 12's, which it doesn't give, as far over its band's least as force
// 11's is) and its probable wave height (m: the table's, "well-developed wind waves of the open sea"; force 12's "14+")
struct BeaufortForce
{
	std::string_view name;
	float leastWind = 0.0F;
	float wind = 0.0F;
	float height = 0.0F;
};
inline constexpr std::array<BeaufortForce, 13> kBeaufort{{
	{"Calm", 0.0F, 0.0F, 0.0F},
	{"Light air", 0.3F, 1.0F, 0.1F},
	{"Light breeze", 1.6F, 3.0F, 0.2F},
	{"Gentle breeze", 3.4F, 5.0F, 0.6F},
	{"Moderate breeze", 5.5F, 7.0F, 1.0F},
	{"Fresh breeze", 8.0F, 10.0F, 2.0F},
	{"Strong breeze", 10.8F, 12.0F, 3.0F},
	{"Near gale", 13.9F, 15.0F, 4.0F},
	{"Gale", 17.2F, 19.0F, 5.5F},
	{"Strong gale", 20.8F, 23.0F, 7.0F},
	{"Storm", 24.5F, 27.0F, 9.0F},
	{"Violent storm", 28.5F, 31.0F, 11.5F},
	{"Hurricane", 32.7F, 35.0F, 14.0F},
}};
// the fetches the presets take (km): at least this, and at most where the sea is fully developed
constexpr float kLeastFetch = 1.0F;

// the sea's state (the Environment window's Ocean, docs/ocean-plan.md): the wind 10 m over the sea (m/s) and its direction
// (degrees from +x toward +z, where it blows toward), the fetch (km: how far it has blown over the sea), the water's depth
// (m; 0: deep), the swell's significant height (m; 0: none), its peak's period (s), its direction (degrees, where it travels
// toward) and its spread (0 narrow to 1 broad), the choppiness (Tessendorf's lambda) and the chop (see kDefaultChop)
struct SeaState
{
	float windSpeed = weather::kDefaultWindSpeed;
	float windDirection = weather::kDefaultWindDirection;
	float fetch = kDefaultFetch;
	float depth = kDefaultDepth;
	float swellHeight = kDefaultSwellHeight;
	float swellPeriod = kDefaultSwellPeriod;
	float swellDirection = kDefaultSwellDirection;
	float swellSpread = kDefaultSwellSpread;
	float choppiness = kDefaultChoppiness;
	float chop = kDefaultChop;

	bool operator==(const SeaState&) const = default;
};

// the waves of a sea state (OceanWaves: the cascades, their spectrum and the choppiness; its time SetTime's)
[[nodiscard]] OceanWaves WavesOf(const SeaState& state);
// OceanWaves' time (see OceanPhase) at the sea's (s, the scene's: wrapped by SHADER_TYPES_OCEAN_PERIOD, which the sea repeats
// over)
void SetTime(OceanWaves& waves, double time);

// the variance of a deep sea's height (m^2) by a JONSWAP spectrum (see OceanJonswap) of energy alpha, its peak at angular
// frequency peak (rad/s), enhanced by gamma, its short waves' energy times chop (see OceanChop; 1: its own): integrated
// numerically, as the swell's alpha is found from its height
[[nodiscard]] double JonswapVariance(double alpha, double peak, double gamma, double chop = 1.0);
// the wind's sea's JONSWAP (alpha, and its peak's angular frequency) for a wind (m/s) over a fetch (m) (Hasselmann et al.
// 1973), the fetch at most what makes a fully developed sea (Pierson and Moskowitz's peak: 0.855 g / U); {0, 0} without wind
[[nodiscard]] std::array<double, 2> WindJonswap(double windSpeed, double fetch);
// the fetch (m) over which a wind (m/s) raises a fully developed sea (see WindJonswap)
[[nodiscard]] double FullyDevelopedFetch(double windSpeed);
// the force of a wind (m/s) on the Beaufort scale (see kBeaufort)
[[nodiscard]] size_t BeaufortOf(float windSpeed);
// a force's preset fetch (km): where its mean wind's sea (deep, see WindJonswap) has the force's probable wave height as its
// significant height (JONSWAP's own: the chop's short waves add a few percent), within kLeastFetch and the fully developed
// sea's fetch (the light winds' seas stay under the table's heights, which the swell and the ripples on it make up); force
// 0's, without wind, the default
[[nodiscard]] float BeaufortFetch(size_t force);

// the waves' functions in double, for the spectra's statistics (gfx's SlopesOver and the checks), as world/shaders/waves.h's:
// JONSWAP's variance per angular frequency (OceanJonswap), the chop's factor (OceanChop), a wave number's angular frequency
// over a depth (m; 0: deep) and its derivative along it (OceanDispersion), and what the depth leaves of a deep sea's spectrum
// (OceanTma)
[[nodiscard]] double Jonswap(double omega, double alpha, double peak, double gamma);
[[nodiscard]] double Chop(double peaks, double chop);
[[nodiscard]] std::array<double, 2> Dispersion(double k, double depth);
[[nodiscard]] double Tma(double omega, double depth);

} // namespace world::ocean
