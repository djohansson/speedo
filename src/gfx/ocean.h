#pragma once

#include <gfx/environment.h>
#include <gfx/shaders/capi.h>

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string_view>

// the ocean's waves (docs/ocean-plan.md; the gpu's simulation is world/shaders/waves.h's and ocean.slang's): their settings,
// physical, and what the gpu is given of them (OceanData). cpu only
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

// whether the scene starts on the ocean (SPEEDO_OCEAN=0 off, the Environment window's Ocean): on, the user's call
constexpr bool kDefaultOcean = true;
// the waves' time the scene starts at (s, see Scene::GetOceanTime): a moment of the default sea, the user's pick
constexpr double kDefaultTime = 1753.374;
// the defaults (the user's picks, a sea to look at rather than a calibrated one): the wind's (environment::kDefaultWindSpeed,
// a fresh breeze, Beaufort 5) over its preset's fetch (see BeaufortFetch), deep water, a swell of 2 m and 11 s from another
// direction, from far away (its spread the narrowest)
constexpr float kDefaultFetch = 88.66F;
constexpr float kDefaultDepth = 0.0F;
constexpr float kDefaultSwellHeight = 2.0F;
constexpr float kDefaultSwellPeriod = 11.0F;
constexpr float kDefaultSwellDirection = 75.0F;
constexpr float kDefaultSwellSpread = 0.0F;
constexpr float kDefaultChoppiness = 0.8F;
// the sea's level over the model's floor (m; the Environment window's Ocean's Sea level, SPEEDO_OCEAN_SEA_LEVEL): its water
// line where it has one (ModelDesc::waterLine), else where the ground plane would be by default, and as much higher as
// asked, so that what the model holds under it is under the water
constexpr float kDefaultSeaLevel = 0.0F;
// the wind's sea's chop (Waves::chop, see OceanChop): how many times JONSWAP's energy its short waves hold (1: JONSWAP's own,
// which the checks against the measured slopes and heights are at), within 0 and kMostChop
constexpr float kDefaultChop = 4.0F;
constexpr float kMostChop = 8.0F;
// the whitecaps (see WhitecapThreshold): the share of the sea they cover by the wind 10 m over it (m/s), Monahan and
// O'Muircheartaigh 1980's W = 3.84e-6 U^3.41 (a fraction: about 1% at 10 m/s, 4% at 15), times the Foam setting (0 none, 1
// theirs), at most kWhitecapMost; and a threshold under every Jacobian, where there are none
constexpr double kWhitecapCoefficient = 3.84e-6;
constexpr double kWhitecapPower = 3.41;
constexpr double kWhitecapMost = 0.99;
constexpr float kNoWhitecaps = -1e4F;
constexpr float kDefaultFoam = 3.0F;
// the whitecap scale (m, Waves::whitecapScale): the shortest wavelength that breaks into foam (see
// SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT), within kLeastWhitecapScale and kMostWhitecapScale; by default a little over
// where the third cascade's band begins (8.8 m): the first breaks whole, the second's band cut there (see OceanWhitecapCut)
constexpr float kDefaultWhitecapScale = 10.98F;
constexpr float kLeastWhitecapScale = 2.0F;
constexpr float kMostWhitecapScale = 100.0F;
// and no shorter than the wind sea's peak wavelength over this: the waves that break into whitecaps are the dominant waves'
// kin, of phase speeds from about 0.4 of the peak's (a seventh of its length), and a storm's sea doesn't break at the scale a
// breeze's does. the default sea's peak over it is under the default scale, which it leaves
constexpr float kPeakLengthsPerWhitecapScale = 7.0F;
// how many of its height's standard deviations the surface goes from its level at most (OceanData::seaHeight): a linear sea's
// height is normal, and one place in hundreds of millions goes past this many
constexpr double kSeaHeightDeviations = 6.0;
// the spray (Waves::spray, see OceanData::spray): how much of it its whitecaps throw (the share of its slots under them whose
// drops live, see ComputeOceanSpray: 0 none, 1 all; above 1 their coverage that many times), within 0 and kMostSpray; and
// its finest cells (m, OceanData::sprayCell): the surface's finest spacing (FinestSpacing, by the first view's eye's
// height), at least kLeastSprayCell, so that its coarsest level reaches about as far as its drops show from near the sea
constexpr float kDefaultSpray = 2.5F;
constexpr float kMostSpray = 4.0F;
constexpr float kLeastSprayCell = 0.25F;
// the spray's look (see OceanData::sprayHeight): how high it is thrown (Waves::sprayHeight, a factor: 0 along the
// water), its froth, the mounds of white water that ride the breakers: how many (Waves::froth, a factor: 0 none)
// and how large (Waves::frothSize, a factor), and how far from the eye it is drawn (Waves::sprayDistance, m: it fades out
// over the outer half; far off and from high over the sea its sprites are specks that shimmer)
constexpr float kDefaultSprayHeight = 1.5F;
constexpr float kMostSprayHeight = 2.0F;
constexpr float kDefaultFroth = 2.5F;
constexpr float kMostFroth = 4.0F;
constexpr float kDefaultFrothSize = 1.5F;
constexpr float kLeastFrothSize = 0.25F;
constexpr float kMostFrothSize = 3.0F;
constexpr float kDefaultSprayDistance = 200.0F;
constexpr float kLeastSprayDistance = 10.0F;
constexpr float kMostSprayDistance = 2000.0F;
// the foam the breakers leave behind, their fresh wake, lace and streaks (see OceanData::foamTrails): how much
// (Waves::foamTrails, a factor of what their whitecaps' kept foam covers, the wake's at most whole: 0 none; outside the
// whitecaps' calibration, WhitecapThreshold), how soft the lace's and the streaks' threads are (Waves::foamTrailBlur, a
// factor: 0 distinct) and how much they curl (Waves::foamTrailCurl, a factor: 0 straight)
constexpr float kDefaultFoamTrails = 0.5F;
constexpr float kMostFoamTrails = 2.0F;
constexpr float kDefaultFoamTrailBlur = 0.2F;
constexpr float kMostFoamTrailBlur = 4.0F;
constexpr float kDefaultFoamTrailCurl = 2.0F;
constexpr float kMostFoamTrailCurl = 3.0F;
// the least of that foam drawn out into streaks along the wind (Waves::foamTrailStreaks, 0 to 1, see
// OceanData::foamTrailStreaks): the wind draws none under 12 m/s (shaders/ocean.h's kOceanFoamDrawnWinds), so a calmer
// sea's foam is lace alone unless this asks for streaks. 0: by the wind alone (the default's, the user's pick: 0.6)
constexpr float kDefaultFoamTrailStreaks = 0.6F;
// the breakers' lead (s, Waves::breakLead, see OceanData::breakLead): how far ahead of where its waves break the foam and
// the spray of a breaker are drawn, downwind, as the way its breaking waves go in that time: the white water of a breaker
// spills down the wave's front and rides on with it, where the foam's texels and the spray's bursts stay where the crest
// folded, and are behind it by the time they show; within kLeastBreakLead and kMostBreakLead (under 0: behind)
constexpr float kDefaultBreakLead = 0.5F;
constexpr float kLeastBreakLead = -1.0F;
constexpr float kMostBreakLead = 3.0F;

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

// the surface (docs/ocean-plan.md, step 2; see OceanPlaceVertex): its clipmap's finest spacing is this share of the eye's height
// over the sea (its nearest quads about as large on the screen from any height), at least the finest cascade's texel and a
// power of two times it (so that as the eye climbs the grid moves to the next level whole, its points kept); heights nearer the
// sea than kNearestHeight (m), above or below it, are taken as that
constexpr float kSpacingPerHeight = 1.0F / 32.0F;
constexpr float kNearestHeight = 1.0F;
// its levels reach this far past the horizon (its distance's factor), where the crests over it show
constexpr float kHorizonReach = 1.25F;
// at most this many levels (the clipmap's from the nearest height reach the horizon in 13)
constexpr uint32_t kLevelMost = 16;
// the water's types (the Environment window's Ocean's Water, SPEEDO_OCEAN_WATER): Jerlov's, by their absorption and scattering
// (see WaterColor), the open ocean's from the clearest (I) to the most turbid (III) and the coastal waters' from the clearest
// (1C) to the most turbid (9C); the coastal 3C and 5C left out, Solonenko and Mobley's red rows for them their ultraviolet's
// again (their absorption there lost). the default, 1C, the clearest coastal water's (the user's pick)
struct WaterType
{
	std::string_view name;
	std::string_view description;
};
constexpr std::array<WaterType, 8> kWaterTypes{{
	{.name = "I", .description = "Clearest open ocean"},
	{.name = "IA", .description = "Clear open ocean"},
	{.name = "IB", .description = "Open ocean"},
	{.name = "II", .description = "Turbid open ocean"},
	{.name = "III", .description = "Most turbid open ocean"},
	{.name = "1C", .description = "Clearest coastal water"},
	{.name = "7C", .description = "Turbid coastal water"},
	{.name = "9C", .description = "Most turbid coastal water"},
}};
constexpr uint8_t kDefaultWater = 5;

// the waves' settings (the Environment window's Ocean, docs/ocean-plan.md): the wind 10 m over the sea (m/s) and its direction
// (degrees from +x toward +z, where it blows toward), the fetch (km: how far it has blown over the sea), the water's depth (m;
// 0: deep), the swell's significant height (m; 0: none), its peak's period (s), its direction (degrees, where it travels
// toward) and its spread (0 narrow to 1 broad), the choppiness (Tessendorf's lambda), the chop (see kDefaultChop), and the
// whitecaps' foam (a factor of their share of the sea, see WhitecapThreshold) and scale (m, see kDefaultWhitecapScale), the
// spray they throw (see kDefaultSpray), how high, its froth and its size and how far off it is drawn (see
// kDefaultSprayHeight), the foam they leave behind: how much, how soft and how curled (see kDefaultFoamTrails), and how far
// ahead of the breaking the breakers' foam and spray are drawn (see kDefaultBreakLead)
struct Waves
{
	float windSpeed = environment::kDefaultWindSpeed;
	float windDirection = environment::kDefaultWindDirection;
	float fetch = kDefaultFetch;
	float depth = kDefaultDepth;
	float swellHeight = kDefaultSwellHeight;
	float swellPeriod = kDefaultSwellPeriod;
	float swellDirection = kDefaultSwellDirection;
	float swellSpread = kDefaultSwellSpread;
	float choppiness = kDefaultChoppiness;
	float chop = kDefaultChop;
	float foam = kDefaultFoam;
	float whitecapScale = kDefaultWhitecapScale;
	float spray = kDefaultSpray;
	float sprayHeight = kDefaultSprayHeight;
	float froth = kDefaultFroth;
	float frothSize = kDefaultFrothSize;
	float sprayDistance = kDefaultSprayDistance;
	float foamTrails = kDefaultFoamTrails;
	float foamTrailBlur = kDefaultFoamTrailBlur;
	float foamTrailCurl = kDefaultFoamTrailCurl;
	float foamTrailStreaks = kDefaultFoamTrailStreaks;
	float breakLead = kDefaultBreakLead;

	bool operator==(const Waves&) const = default;
};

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
// slope variances along the wind and across it
struct WindSlopes
{
	double upwind = 0.0;
	double crosswind = 0.0;
};
// the slope variances of the waves shorter than the finest cascade's, past finestWaveNumber (rad/m), raised by a wind of
// windSpeed (m/s) over a sea whose peak's phase speed is peakSpeed (m/s): Elfouhaily, Chapron, Katsaros and Vandemark 1997's
// short waves, about the gravity-capillary peak at 1.7 cm (made to meet Cox and Munk's slopes, where JONSWAP's tail, which
// the cascades end on, falls short of them more the stronger the wind; a swell has none), spread about the wind by their
// spreading function. the shading's lobe takes them (see OceanPixelAt)
[[nodiscard]] WindSlopes UnresolvedSlopeVariance(double windSpeed, double peakSpeed, double finestWaveNumber);
// OceanData's cascades, spectrum, choppiness, whitecap scale and spray for the waves (the time, the parity and the history are
// the frame's, the whitecaps' threshold, the foam's lives and the breaking waves' speeds the scene's: see WhitecapThreshold,
// FoamLife, BreakingSpeed); a whitecap scale within kBandEndTolerance of a band's end (as a share of its wave number) is taken
// as on it, so that it cuts no band
constexpr float kBandEndTolerance = 1e-4F;
void SetWaves(OceanData& data, const Waves& waves);
// a band of the waves of the sea SetWaves made data for, from a wave number to another (rad/m): its slopes' variance (both ways
// together), its frequencies' root mean square weighted by it (rad/s), and the mean cosine and sine of twice and four times
// its waves' angles from the wind weighted by it (directions) and by it times the frequency squared (rateDirections): its
// derivatives' covariances, the choppiness squared times the slopes', and how fast they change at a point (see
// BandFoamOf)
struct BandSlopes
{
	double variance = 0.0;
	double frequency = 0.0;
	std::array<double, 4> directions{};
	std::array<double, 4> rateDirections{};
};
[[nodiscard]] BandSlopes SlopesOver(const OceanData& data, double lowWaveNumber, double highWaveNumber);
// the slope variance (both ways together) of the sea SetWaves made data for: its spectrum's up to the finest band's end, as the
// cascades hold it, and the shorter waves' (UnresolvedSlopeVariance): what a pixel that sees the sea from afar averages
[[nodiscard]] double SlopeVariance(const OceanData& data);
// the variance of the horizontal displacement's divergence of the waves too short to break (OceanData::shorterDivergence):
// the choppiness squared times the slopes' of the waves from the whitecap scale to the finest cascade's band's start (its
// ripples left out, see kOceanFoamCrests)
[[nodiscard]] double ShorterDivergence(const OceanData& data);
// how many cascades break into foam (see OceanBreaks): of the first SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT, those whose bands
// hold waves longer than the whitecap scale; and the one of them whose band it cuts (OceanWhitecapCut's:
// SHADER_TYPES_OCEAN_CASCADE_COUNT where none)
[[nodiscard]] uint32_t FoamCascadeCount(const OceanData& data);
[[nodiscard]] uint32_t WhitecapCut(const OceanData& data);
// the bands of the cascades that break into foam (SlopesOver theirs, of the waves longer than the whitecap scale; the rest's
// none)
[[nodiscard]] std::array<BandSlopes, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> FoamBands(const OceanData& data);
// how long a band's foam lasts (s, see OceanFoamCover): kFoamPeriods of its waves' periods, 2 pi over its frequency (none where
// it has no waves): the whitecaps' foam fades about as fast as their waves go by (Callaghan et al. 2012 measured 1.4 to 4.8 s
// for its bright part), and its lace lasts on after that
constexpr double kFoamPeriods = 1.0;
[[nodiscard]] double FoamLife(const BandSlopes& band);
// how fast a band's breaking waves go (m/s, see OceanData::breakingSpeeds): deep water's phase speed at its frequency, g
// over it (none where it has no waves)
[[nodiscard]] double BreakingSpeed(const BandSlopes& band);
// a band's foam where its surface is a whitecap under a threshold of its own Jacobian (see ComputeOceanFoamColumns), its
// derivatives a Gaussian of its slopes' variance and directions (BandSlopes) times the choppiness squared: the share of its
// area under the threshold now (as the waves move it), how often a point's whitecap ends (a second: Rice's, its Jacobian's
// rate where it rises through the threshold), and the foam it leaves (s: OceanFoamCover's share of a texel's surface over
// the time after, its band's life FoamLife's)
struct BandFoam
{
	double whitecaps = 0.0;
	double ends = 0.0;
	double kept = 0.0;
};
[[nodiscard]] BandFoam BandFoamOf(const BandSlopes& band, double choppiness, double threshold);
// the share of the sea foam covers, of the bands that break into it: each's whitecaps and its whitecaps' ends times the foam
// they leave (BandFoamOf's), foam where any band's is
[[nodiscard]] double FoamCoverage(const std::array<BandSlopes, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT>& bands, double choppiness, double threshold);
// the Jacobian under which the surface of a cascade that breaks into foam is a whitecap (OceanData::whitecapThreshold, see
// OceanWhitecaps), so that foam covers the share of the sea its wind makes (kWhitecapCoefficient, times the waves' foam):
// found on FoamCoverage of data's bands (SetWaves' for the waves)
[[nodiscard]] float WhitecapThreshold(const Waves& waves, const OceanData& data);
// OceanData's time (see OceanPhase) at the ocean's (s, the scene's: wrapped by SHADER_TYPES_OCEAN_PERIOD, which the sea
// repeats over), and how far it went since the last frame (s)
void SetTime(OceanData& data, double time, float step);
// the clipmap's finest spacing (m) for an eye at a height over the sea (m), and how many levels from it reach past the horizon
[[nodiscard]] float FinestSpacing(float height);
[[nodiscard]] uint32_t LevelCount(float height, float finestSpacing);
// the water's color (linear) for its type (an index of kWaterTypes): the light it gives back from under the surface, as the
// base color of a surface under the specular's share. its remote sensing reflectance (the radiance it sends up over the
// irradiance on the sea, WaterReflectance's), spectral, from the type's absorption and scattering (Solonenko and Mobley
// 2015) and its backscattering (water's own half its scattering, the particles' Petzold's average share, 0.0183), made
// linear sRGB under D65. seen straight down the sea gives back that reflectance times the irradiance (the light the specular
// reflects there, water's 2%, already out of it)
[[nodiscard]] std::array<float, 3> WaterColor(size_t water);
// the bubbles the whitecaps leave under their foam (see OceanPixel::bubbles): their backscattering where they are densest (1/m),
// the same at every wavelength (they are many times its size), and the water's color there, WaterColor's with it added
constexpr double kBubbleBackscattering = 0.05;
[[nodiscard]] std::array<float, 3> BubbleWaterColor(size_t water);
// the water types' optics are sampled every 25 nm from 400 nm, kWaterSampleCount wavelengths
constexpr size_t kWaterSampleCount = 13;
// a water type's optics at a wavelength (1/m): its absorption, its scattering and pure water's part of it, and its
// backscattering (as WaterColor takes them)
struct WaterOptics
{
	double absorption = 0.0;
	double scattering = 0.0;
	double pureScattering = 0.0;
	double backscattering = 0.0;
};
// a water type's (an index of kWaterTypes) at one of its wavelengths (an index under kWaterSampleCount)
[[nodiscard]] WaterOptics WaterOpticsAt(size_t water, size_t sample);
// seawater's index of refraction
constexpr double kSeaWaterIndex = 1.34;
// the light under the surface of a deep sea of those optics: the radiance straight up over the irradiance that went in
// straight down (pure water's backscattering and the particles' apart, fitted to assettest's Monte Carlo of it); pure
// water's part of it (the rest the particles': at other angles each goes by its own phase function, the shader's
// OceanWaterAngles); and the light scattered many times that a view across the light's way sees besides
// (kScatteredManyTimes of it a unit of the single scattering albedo)
struct WaterLight
{
	double under = 0.0;
	double pure = 0.0;
	double many = 0.0;
};
[[nodiscard]] WaterLight WaterLightOf(const WaterOptics& optics);
// the remote sensing reflectance (1/sr) of a deep sea of those optics under a flat surface, the sun overhead seen straight
// down (WaterColor's at one wavelength): WaterLightOf's under, out through the surface
[[nodiscard]] double WaterReflectance(const WaterOptics& optics);
// OceanData's surface: its sea level (world space, the scene's units), the planet's radius, each view's finest spacing by its
// eye's height over the sea (m; the first SHADER_TYPES_SPLIT_VIEW_COUNT, the rest the first's), the water's color
// (WaterColor's for its type, and BubbleWaterColor's) and its light by angle (waterPure and waterMany: WaterLightOf's
// pure and many over its under, each channel's, as WaterColor weighs the wavelengths), how far the light reaches in it
// (water's a, m: the mean of the lengths 1 / (absorption + backscattering), each wavelength's by its share of the
// luminance of the light straight down: how wide a surface the light seen at a point came in through), and each
// wavelength's own optics and weights (waterOptics, waterRgb: what the reference's paths go by); the shorter waves' slopes,
// its z and w, are SetWaves' and stay as they are. returns how many levels the views need (the most any of them does)
[[nodiscard]] uint32_t SetSurface(OceanData& data, float seaLevel, std::span<const float> eyeHeights, size_t water);
// the Ocean Light volume (OceanData::light): how wide its outermost level's slices are (m: its texels' spacing this over
// SHADER_TYPES_OCEAN_LIGHT_SIZE; each level inside it a quarter as wide), how deep its last slice is at most (m, where the
// model's floor isn't higher; a level inside as much less as it is narrower), and the least height of a light over the
// horizon (the sine) it is made for
constexpr float kLightWidth = 32.0F;
constexpr float kLightDepth = 40.0F;
constexpr float kLightLeastHeight = 0.02F;
// the particles' light within their forward cone (shaders/ocean.h's kOceanParticleCone, 4.7 degrees), which stays in a beam
// (OceanSeenOptics): its share of their scattering (kOceanParticleConeShare) and the mean square of its angles (rad^2),
// of their phase function (OceanParticlePhase's, integrated over the cone; assettest holds both to its table)
constexpr double kParticleConeShare = 0.5455376;
constexpr double kParticleConeAngleSquare = 1.2548e-3;
// the directional light an Ocean Light volume holds the beam of: its gLights index, the way toward it (normalized, over
// the horizon, see kLightLeastHeight) and its disk's angular radius (rad, LightData::size)
struct VolumeLight
{
	uint32_t index = 0;
	std::array<float, 3> toLight{};
	float radius = 0.0F;
};
// OceanData's Ocean Light volume for that light: each level's slices from a texel under the sea level down to the model's
// floor (floorDepth, m under the sea level) or kLightDepth (less for the narrower levels), about the point under the
// first view's eye (m across the sea) at its depth (m under the sea level) within them, its corner on its texels (the
// grid's points stay where they are on the sea as the eye moves); and each slice's blur (OceanData::lightBlurs) in the
// water of the given type: the light's disk, and what the particles send on within their forward cone, as many small
// angles' scattering spreads it (its variance across the light, Fermi and Eyges': the cone's scattering times half its
// angles' mean square times the length cubed over 3, of which the light no particle scattered has none), each
// wavelength's by its share of the beam's luminance there
void SetLight(OceanData& data, const VolumeLight& light, const std::array<float, 2>& eye, float eyeDepth, float floorDepth, size_t water);
} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
