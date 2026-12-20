#pragma once

#include <gfx/environment.h>
#include <gfx/shaders/types/ocean.h>
#include <world/ocean.h>

#include <algorithm>
#include <array>
#include <bit>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string_view>
#include <vector>

// the ocean's waves (docs/ocean-plan.md; the gpu's simulation is world/shaders/waves.h's and ocean.slang's): their settings
// (the sea's state is world's, world/ocean.h), and what the gpu is given of them (OceanData). cpu only
namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
{

// whether the scene starts on the ocean (SPEEDO_OCEAN=1 on, the Environment window's Ocean): off, the user's call; a model
// made for the sea (its water line, ModelDesc::waterLine) opens on it all the same (the client's conditions for it)
constexpr bool kDefaultOcean = false;
// the sea's level over the model's floor (m; the Environment window's Ocean's Sea level, SPEEDO_OCEAN_SEA_LEVEL): its water
// line where it has one (ModelDesc::waterLine), else where the ground plane would be by default, and as much higher as
// asked, so that what the model holds under it is under the water
constexpr float kDefaultSeaLevel = 0.0F;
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

// the waves' settings (the Environment window's Ocean, docs/ocean-plan.md): the sea's state (world's: the wind, the
// fetch, the depth, the swell, the choppiness and the chop), and how it looks: the whitecaps' foam (a factor of their share
// of the sea, see WhitecapThreshold) and scale (m, see kDefaultWhitecapScale), the spray they throw (see kDefaultSpray),
// how high, its froth and its size and how far off it is drawn (see kDefaultSprayHeight), the foam they leave behind: how
// much, how soft and how curled (see kDefaultFoamTrails), and how far ahead of the breaking the breakers' foam and spray
// are drawn (see kDefaultBreakLead)
struct Waves
{
	world::ocean::SeaState sea;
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
// what SPEEDO_OCEAN_DUMP writes (see Renderer::myOceanDumpPath): this, then each cascade's displacement texels as its image
// takes them (SHADER_TYPES_OCEAN_SIZE each way, row by row, four half floats each: the displacement and its divergence squared)
struct OceanDump
{
	double time = 0.0; // the frame's (s, SetTime's)
	OceanWaves waves{};
};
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
// a spectrum at those wavelengths in linear sRGB: each sample's share of red, green and blue, the spectrum taken as linear
// between the samples and as its ends' past them, under D65, by the CIE 1931 2-degree observer from 380 to 780 nm at 1 nm
// (the CIE's tables) and IEC 61966-2-1's matrix, so that a flat spectrum is white (each column's sum 1)
constexpr std::array<std::array<double, 3>, kWaterSampleCount> kSpectrumRgb{{
	{0.004546, -0.003991, 0.028358},
	{0.032913, -0.030954, 0.239900},
	{0.030004, -0.040923, 0.472695},
	{-0.060093, 0.033630, 0.300576},
	{-0.160968, 0.167530, 0.068722},
	{-0.199816, 0.329405, -0.018267},
	{-0.019724, 0.340469, -0.039129},
	{0.289896, 0.201418, -0.030638},
	{0.492770, 0.042747, -0.015192},
	{0.386116, -0.019849, -0.005320},
	{0.157005, -0.014499, -0.001368},
	{0.039264, -0.004108, -0.000282},
	{0.008089, -0.000875, -0.000055},
}};
[[nodiscard]] constexpr bool SpectrumWhite()
{
	for (size_t channelIt = 0; channelIt < 3; channelIt++)
	{
		double sum = 0.0;
		for (const auto& sample : kSpectrumRgb)
			sum += sample[channelIt];
		if (sum < 1.0 - 1e-5 || sum > 1.0 + 1e-5)
			return false;
	}
	return true;
}
static_assert(SpectrumWhite());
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
// the diffuse light under a deep sea of each water type (oceandiffuse.h's tables, made by assettest --water-tables from its
// Monte Carlo of the light under a flat surface, watercarlo.h; its check holds them to a fresh run), per unit of the
// irradiance on the sea above, of white light (linear sRGB as WaterColor's, no channel under 0), from two sources apart
// (kDiffuseSourceCount): the sun overhead less its direct beam's first scattering (the shafts', made where the beam is: what
// is left is its light scattered more than once), and a sky alike in every direction. the particles' light within their
// forward cone goes on as it went (kParticleConeShare: the direct beam keeps it). by depth (kDiffuseDepthCount, DiffuseDepth's:
// dense near the surface) and the eye's way (kDiffuseDirectionCount, from straight up to straight down evenly by angle,
// DiffuseUp's), rgb each:
// - kDiffuseScattered: what a point scatters toward the eye (per m per sr), what the water's cells take
// - kDiffuseSeen: the light along the eye's way (per sr), to the surface where it looks up (not what the surface reflects
//   back down from under it, which goes by the way mirrored at the surface's depth) and endlessly otherwise: what a ray under
//   the water that meets nothing sees
constexpr size_t kDiffuseSourceCount = 2;
constexpr size_t kDiffuseDepthCount = 24;
constexpr size_t kDiffuseDirectionCount = 13;
constexpr size_t kDiffuseTableCount = kDiffuseSourceCount * kDiffuseDepthCount * kDiffuseDirectionCount * 3;
// how deep a type's tables reach: this many of the longest of its wavelengths' lengths 1 / (absorption + backscattering)
constexpr double kDiffuseReach = 10.0;
// a type's (an index of kWaterTypes) deepest depth (m)
[[nodiscard]] double DiffuseDepthScale(size_t water);
// a depth's (an index under kDiffuseDepthCount) depth (m): the deepest's times the cube of its share of the way there
[[nodiscard]] constexpr double DiffuseDepth(double scale, size_t depth)
{
	double share = static_cast<double>(depth) / static_cast<double>(kDiffuseDepthCount - 1);
	return scale * share * share * share;
}
// a direction's (an index under kDiffuseDirectionCount) cosine of the eye's way from straight up
[[nodiscard]] double DiffuseUp(size_t direction);
// where a source's, depth's and direction's rgb starts in a type's table
[[nodiscard]] constexpr size_t DiffuseIndex(size_t source, size_t depth, size_t direction)
{
	return ((((source * kDiffuseDepthCount) + depth) * kDiffuseDirectionCount) + direction) * 3;
}
// the image of every type's tables (SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE's, kDiffuseRowCount rows of kDiffuseDirectionCount
// rgba texels, a 0: a row each depth of each source of each table, kDiffuseScattered's then kDiffuseSeen's, of each
// type), and a type's first row in it (OceanData::diffuseRow)
constexpr size_t kDiffuseRowCount = kWaterTypes.size() * 2 * kDiffuseSourceCount * kDiffuseDepthCount;
[[nodiscard]] std::vector<std::array<float, 4>> DiffuseImage();
[[nodiscard]] constexpr uint32_t DiffuseRow(size_t water)
{
	return static_cast<uint32_t>(water * 2 * kDiffuseSourceCount * kDiffuseDepthCount);
}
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
// its quality's texels, LightQuality::size; each level inside it a quarter as wide), how deep its last slice is at most
// (m, where the model's floor isn't higher; a level inside as much less as it is narrower), and the least height of a
// light over the horizon (the sine) it is made for; and how high its mirror's last slice is at most (m over the sea
// level, where the model's top isn't lower; a level inside as much less)
constexpr float kLightWidth = 32.0F;
constexpr float kLightDepth = 40.0F;
constexpr float kLightHeight = 16.0F;
constexpr float kLightLeastHeight = 0.02F;
// the volume's quality (Scene::Settings::oceanLightQuality; Ocean > Caustics Quality, SPEEDO_OCEAN_LIGHT_QUALITY=low|medium|
// high; by default the rendering's quality's, LightQualityOf): its levels a side, its slices' texels each way and its slices
// a level (OceanData::lightLevelCount, lightSize, lightSliceCount; high's the most there are: shaders/types/ocean.h's
// SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT, _SIZE, _SLICE_COUNT), and whether rays through the scene end its beams (a grid
// point's each, see OceanData::lightCasterMin; without them the shadow views' over the water alone). its passes' time
// goes by the beams' texels drawn, the levels' and the slices' count times the texels'; fewer slices take the least from
// what the eye sees, a level fewer or coarser texels its finest pattern
struct LightQuality
{
	std::string_view name;
	uint32_t levelCount;
	uint32_t size;
	uint32_t sliceCount;
	bool rays;
};
constexpr std::array<LightQuality, 3> kLightQualities{{
	{.name = "low", .levelCount = 1, .size = 128, .sliceCount = 8, .rays = false},
	{.name = "medium", .levelCount = SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT, .size = SHADER_TYPES_OCEAN_LIGHT_SIZE, .sliceCount = 8, .rays = true},
	{.name = "high",
	 .levelCount = SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT,
	 .size = SHADER_TYPES_OCEAN_LIGHT_SIZE,
	 .sliceCount = SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT,
	 .rays = true},
}};
// (each a whole number of the image's rows of tiles a level, at least two slices, and of the blurs' thread groups across a
// tile, two texels a thread along y: see ComputeOceanLightBlurY; a power of two texels a side: see OceanLightInterpolants)
static_assert(std::ranges::all_of(kLightQualities, [](const LightQuality& quality) {
	return quality.levelCount >= 1 && quality.levelCount <= SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT && quality.sliceCount >= 2 &&
		   quality.sliceCount <= SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT && quality.sliceCount % SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT == 0 &&
		   quality.size <= SHADER_TYPES_OCEAN_LIGHT_SIZE && quality.size >= 16 && std::has_single_bit(quality.size);
}));
// (the beams' fragments' word: the lightLevels entries and the texels' exponent four bits each, see OceanLightInterpolants)
static_assert(SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT * SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT <= 16 && SHADER_TYPES_OCEAN_LIGHT_SIZE < (1u << 16));
// the quality in effect for a setting (0: the rendering's quality's, level, see quality::LevelOf; else an index of
// kLightQualities plus one), as an index of kLightQualities
[[nodiscard]] constexpr uint8_t LightQualityOf(uint8_t setting, uint8_t level)
{
	return quality::PresetOf(setting, level, kLightQualities.size());
}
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
// OceanData's Ocean Light volume for that light, of a quality's sizes (one of kLightQualities): each level's slices from a
// texel under the sea level down to a texel of the outermost past the model's floor (floorDepth, m under the sea level:
// the floor in it, its ripples and the planet's curve too) or kLightDepth (less for the narrower levels), about the point
// under the first view's eye (m across the sea) at its depth (m under the sea level) within them, its corner on its
// texels (the grid's points stay where they are on the sea as the eye moves); and each slice's blur (OceanData::
// lightBlurs) in the water of the given type: the light's disk, and what the particles send on within their forward cone,
// as many small angles' scattering spreads it (its variance across the light, Fermi and Eyges': the cone's scattering
// times half its angles' mean square times the length cubed over 3, of which the light no particle scattered has none),
// each wavelength's by its share of the beam's luminance there. and its mirror's, each level's slices from a texel over
// the sea level up to the model's top (ceilingHeight, m over the sea level: none where negative) or kLightHeight, about
// the point over the eye's place at its height within them, blurred by the light's disk alone
void SetLight(OceanData& data,
			  const LightQuality& quality,
			  const VolumeLight& light,
			  const std::array<float, 2>& eye,
			  float eyeDepth,
			  float floorDepth,
			  float ceilingHeight,
			  size_t water);
} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
