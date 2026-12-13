#include "ocean.h"

#include <core/assert.h>
#include <core/math.h>

#include <algorithm>
#include <cmath>
#include <numbers>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
{

namespace
{

constexpr double kGravity = 9.81;
// Elfouhaily et al. 1997's short waves (see UnresolvedSlopeVariance): the gravity-capillary peak's wave number (rad/m) and
// phase speed (m/s), and the drag coefficient that makes the wind's friction velocity, sqrt(Cd) U10 (from their Fig. 11, as
// Mobley's Ocean Optics Web Book reads it)
constexpr double kCapillaryWaveNumber = 370.0;
constexpr double kCapillarySpeed = 0.23;
constexpr double kDragCoefficient = 1.44e-3;
// the dimensionless fetch (g F / U^2) of a fully developed sea: where the fetch law's peak, 22 (g^2 / (U F))^(1/3), is
// Pierson and Moskowitz's, 0.855 g / U
constexpr double kFullyDevelopedFetch = (22.0 / 0.855) * (22.0 / 0.855) * (22.0 / 0.855);

// a coarser cascade's texels reach past the band it holds (its Nyquist frequency above the next's start)
constexpr bool BandsFit()
{
	for (size_t cascadeIt = 0; cascadeIt + 1 < kCascadeSizes.size(); cascadeIt++)
		if (std::numbers::pi * SHADER_TYPES_OCEAN_SIZE / kCascadeSizes[cascadeIt] <= kBandStepCount * 2.0 * std::numbers::pi / kCascadeSizes[cascadeIt + 1])
			return false;
	return true;
}
static_assert(BandsFit());

double Jonswap(double omega, double alpha, double peak, double gamma)
{
	double p = peak / omega;
	double p4 = p * p * p * p;
	double sigma = omega <= peak ? 0.07 : 0.09;
	double d = (omega - peak) / (sigma * peak);
	return alpha * kGravity * kGravity / core::Pow(omega, 5.0) * core::Exp(-1.25 * p4) * core::Pow(gamma, core::Exp(-0.5 * d * d));
}

// the surface tension over the water's density (m^3/s^2), as shaders/ocean.h's kOceanSurfaceTension
constexpr double kSurfaceTension = 7.2e-5;

// the angular frequency of a wave of wave number k over a depth (m; 0: deep) and its derivative along k, as shaders/ocean.h's
// OceanDispersion
std::array<double, 2> Dispersion(double k, double depth)
{
	double tension = kSurfaceTension * k * k;
	double bottom = 1.0;
	double bottomSlope = 0.0;
	if (depth > 0.0)
	{
		double kh = std::min(k * depth, 10.0);
		bottom = std::tanh(kh);
		double c = std::cosh(kh);
		bottomSlope = depth / (c * c);
	}
	double omega = std::sqrt(k * (kGravity + tension) * bottom);
	return {omega, (((kGravity + (3.0 * tension)) * bottom) + (k * (kGravity + tension) * bottomSlope)) / (2.0 * omega)};
}

// what a depth (m; 0: deep) leaves of a deep sea's spectrum at an angular frequency, as shaders/ocean.h's OceanTma
double Tma(double omega, double depth)
{
	if (depth <= 0.0)
		return 1.0;
	double wh = omega * std::sqrt(depth / kGravity);
	if (wh <= 1.0)
		return 0.5 * wh * wh;
	return wh < 2.0 ? 1.0 - (0.5 * (2.0 - wh) * (2.0 - wh)) : 1.0;
}

} // namespace

double JonswapVariance(double alpha, double peak, double gamma)
{
	// Simpson's rule over the log of the frequency, from a tenth of the peak's (nothing below: e^(-12500)) to 100 times it (the
	// tail past it under a millionth of the whole)
	constexpr int kStepCount = 4000;
	double low = core::Log2(0.1) * std::numbers::ln2;
	double high = core::Log2(100.0) * std::numbers::ln2;
	double step = (high - low) / kStepCount;
	double sum = 0.0;
	for (int stepIt = 0; stepIt <= kStepCount; stepIt++)
	{
		double omega = peak * core::Exp(low + step * stepIt);
		double weight = stepIt == 0 || stepIt == kStepCount ? 1.0 : (stepIt % 2 == 1 ? 4.0 : 2.0);
		// (d omega = omega d log omega)
		sum += weight * Jonswap(omega, alpha, peak, gamma) * omega;
	}
	return sum * step / 3.0;
}

std::array<double, 2> WindJonswap(double windSpeed, double fetch)
{
	if (windSpeed < 0.1 || fetch <= 0.0)
		return {0.0, 0.0};
	// the dimensionless fetch, at most a fully developed sea's
	double dimensionless = std::min(kGravity * fetch / (windSpeed * windSpeed), kFullyDevelopedFetch);
	double alpha = 0.076 * core::Pow(dimensionless, -0.22);
	double peak = 22.0 * kGravity / windSpeed * core::Cbrt(1.0 / dimensionless);
	return {alpha, peak};
}

double FullyDevelopedFetch(double windSpeed)
{
	return kFullyDevelopedFetch * windSpeed * windSpeed / kGravity;
}

size_t BeaufortOf(float windSpeed)
{
	size_t force = 0;
	while (force + 1 < kBeaufort.size() && windSpeed >= kBeaufort[force + 1].leastWind)
		force++;
	return force;
}

float BeaufortFetch(size_t force)
{
	if (force == 0 || force >= kBeaufort.size())
		return kDefaultFetch;
	double wind = kBeaufort[force].wind;
	auto height = [wind](double fetch)
	{
		auto [alpha, peak] = WindJonswap(wind, fetch);
		return 4.0 * std::sqrt(JonswapVariance(alpha, peak, kGamma));
	};
	// the significant height grows with the fetch up to the fully developed sea's: halved over the fetch's log to a
	// thousandth of a percent
	double target = kBeaufort[force].height;
	double low = kLeastFetch * 1e3;
	double high = FullyDevelopedFetch(wind);
	if (height(high) <= target)
		return static_cast<float>(high * 1e-3);
	if (height(low) >= target)
		return kLeastFetch;
	while (high > low * (1.0 + 1e-5))
	{
		double middle = std::sqrt(low * high);
		if (height(middle) < target)
			low = middle;
		else
			high = middle;
	}
	return static_cast<float>(std::sqrt(low * high) * 1e-3);
}

double UnresolvedSlopeVariance(double windSpeed, double finestWaveNumber)
{
	// their curvature spectrum, k^3 S(k): Bh = alpha_m / 2 (c_m / c) F_m (eq. 40), F_m = exp(-(k / k_m - 1)^2 / 4) (eq. 41;
	// its long waves' factors L_PM J_p, which Mobley restores, are 1 this far past any peak), the slopes' variance its
	// integral over ln k, here by the midpoint rule from the finest band's end to 10 k_m, where F_m is 2e-9
	double friction = std::sqrt(kDragCoefficient) * windSpeed;
	if (friction <= 0.0)
		return 0.0;
	// eq. 44: the short waves' equilibrium, none under a friction velocity of c_m / e (a wind of 2.2 m/s)
	double age = core::Log2(friction / kCapillarySpeed) * std::numbers::ln2;
	double equilibrium = std::max(0.01 * (1.0 + ((friction <= kCapillarySpeed ? 1.0 : 3.0) * age)), 0.0);
	constexpr size_t kStepCount = 256;
	double from = core::Log2(finestWaveNumber) * std::numbers::ln2;
	double step = ((core::Log2(10.0 * kCapillaryWaveNumber) * std::numbers::ln2) - from) / kStepCount;
	double variance = 0.0;
	for (size_t stepIt = 0; stepIt < kStepCount; stepIt++)
	{
		double k = core::Exp(from + ((static_cast<double>(stepIt) + 0.5) * step));
		double ratio = k / kCapillaryWaveNumber;
		double speed = std::sqrt(kGravity / k * (1.0 + (ratio * ratio)));
		variance += 0.5 * equilibrium * (kCapillarySpeed / speed) * core::Exp(-0.25 * (ratio - 1.0) * (ratio - 1.0)) * step;
	}
	return variance;
}

double SlopeVariance(const OceanData& data)
{
	// the spectrum over the wave number, its spread a unit integral over the directions: S(omega(k)) TMA d omega / dk, whose
	// slopes' variance k^2 times it integrates to, by Simpson's rule over log k from a tenth of the lower peak's frequency's
	// wave number (nothing below, as JonswapVariance has it) to the finest band's end
	double depth = data.windSpectrum[3];
	bool wind = data.windSpectrum[0] > 0.0F;
	bool swell = data.swell[2] > 0.0F;
	if (!wind && !swell)
		return data.surface[2];
	double peak = std::min(wind ? data.windSpectrum[1] : data.swell[3], swell ? data.swell[3] : data.windSpectrum[1]);
	double lowOmega = 0.1 * peak;
	constexpr int kStepCount = 2000;
	double low = core::Log2(lowOmega * lowOmega / kGravity) * std::numbers::ln2;
	double high = core::Log2(static_cast<double>(data.bandHigh[kCascadeSizes.size() - 1])) * std::numbers::ln2;
	double step = (high - low) / kStepCount;
	double sum = 0.0;
	for (int stepIt = 0; stepIt <= kStepCount; stepIt++)
	{
		double k = core::Exp(low + (step * stepIt));
		auto [omega, slope] = Dispersion(k, depth);
		double spectrum = 0.0;
		if (wind)
			spectrum += Jonswap(omega, data.windSpectrum[0], data.windSpectrum[1], data.windSpectrum[2]);
		if (swell)
			spectrum += Jonswap(omega, data.swell[2], data.swell[3], data.swellShape[0]);
		double weight = stepIt == 0 || stepIt == kStepCount ? 1.0 : (stepIt % 2 == 1 ? 4.0 : 2.0);
		// (dk = k d log k)
		sum += weight * k * k * spectrum * Tma(omega, depth) * slope * k;
	}
	return (sum * step / 3.0) + data.surface[2];
}

void SetWaves(OceanData& data, const Waves& waves)
{
	for (size_t cascadeIt = 0; cascadeIt < kCascadeSizes.size(); cascadeIt++)
	{
		data.cascadeSizes[cascadeIt] = kCascadeSizes[cascadeIt];
		data.bandLow[cascadeIt] = cascadeIt == 0 ? 0.0F : kBandStepCount * 2.0F * std::numbers::pi_v<float> / kCascadeSizes[cascadeIt];
		data.bandHigh[cascadeIt] = cascadeIt + 1 < kCascadeSizes.size()
									   ? kBandStepCount * 2.0F * std::numbers::pi_v<float> / kCascadeSizes[cascadeIt + 1]
									   : std::numbers::pi_v<float> * SHADER_TYPES_OCEAN_SIZE / kCascadeSizes[cascadeIt];
	}
	auto direction = [](float degrees)
	{
		float radians = degrees * std::numbers::pi_v<float> / 180.0F;
		return std::array{core::Cos(radians), core::Sin(radians)};
	};
	auto windDirection = direction(waves.windDirection);
	auto windSpectrum = WindJonswap(waves.windSpeed, waves.fetch * 1e3);
	data.wind[0] = windDirection[0];
	data.wind[1] = windDirection[1];
	data.wind[2] = waves.windSpeed;
	data.wind[3] = waves.fetch * 1e3F;
	data.windSpectrum[0] = static_cast<float>(windSpectrum[0]);
	data.windSpectrum[1] = static_cast<float>(windSpectrum[1]);
	data.windSpectrum[2] = kGamma;
	data.windSpectrum[3] = std::max(waves.depth, 0.0F);
	// the swell's alpha, by its height (4 times the root of its variance) over its JONSWAP's of alpha 1
	auto swellDirection = direction(waves.swellDirection);
	double swellPeak = waves.swellPeriod > 0.0F ? 2.0 * std::numbers::pi / waves.swellPeriod : 0.0;
	double swellAlpha =
		waves.swellHeight > 0.0F && swellPeak > 0.0 ? (waves.swellHeight / 4.0) * (waves.swellHeight / 4.0) / JonswapVariance(1.0, swellPeak, kGamma) : 0.0;
	data.swell[0] = swellDirection[0];
	data.swell[1] = swellDirection[1];
	data.swell[2] = static_cast<float>(swellAlpha);
	data.swell[3] = static_cast<float>(swellPeak);
	float spread = std::clamp(waves.swellSpread, 0.0F, 1.0F);
	data.swellShape[0] = kGamma;
	data.swellShape[1] = kSwellNarrowS * core::Pow(kSwellBroadS / kSwellNarrowS, spread);
	data.swellShape[2] = 0.0F;
	data.swellShape[3] = 0.0F;
	data.surface[2] = static_cast<float>(UnresolvedSlopeVariance(waves.windSpeed, data.bandHigh[kCascadeSizes.size() - 1]));
	data.choppiness = std::max(waves.choppiness, 0.0F);
	data.foamThreshold = kFoamThreshold;
	data.foamGain = kFoamGain;
	data.foamLife = kFoamLife;
}

void SetTime(OceanData& data, double time, float step)
{
	// whole steps of the period, and what is left of one as a share of the period
	constexpr double kStepsPerSecond = SHADER_TYPES_OCEAN_TIME_STEPS / SHADER_TYPES_OCEAN_PERIOD;
	double steps = std::floor(time * kStepsPerSecond);
	double wrapped = std::fmod(steps, static_cast<double>(SHADER_TYPES_OCEAN_TIME_STEPS));
	data.timeSteps = static_cast<uint32_t>(wrapped < 0.0 ? wrapped + SHADER_TYPES_OCEAN_TIME_STEPS : wrapped);
	data.timeRest = static_cast<float>((time * kStepsPerSecond - steps) / SHADER_TYPES_OCEAN_TIME_STEPS);
	data.timeStep = step;
}

float FinestSpacing(float height)
{
	constexpr float kFinestTexel = kCascadeSizes.back() / SHADER_TYPES_OCEAN_SIZE;
	float wanted = std::max(std::abs(height), kNearestHeight) * kSpacingPerHeight;
	return kFinestTexel * core::Pow(2.0F, std::max(std::ceil(core::Log2(wanted / kFinestTexel)), 0.0F));
}

uint32_t LevelCount(float height, float finestSpacing)
{
	// the horizon's distance over the planet's sphere, and the levels' half sizes: the finest's half its grid, each next twice
	double h = std::max(std::abs(height), kNearestHeight);
	double radius = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS * 1000.0;
	double reach = kHorizonReach * std::sqrt((2.0 * radius * h) + (h * h));
	double finestHalf = 0.5 * SHADER_TYPES_OCEAN_GRID_SIZE * finestSpacing;
	auto count = 1U + static_cast<uint32_t>(std::max(std::ceil(core::Log2(reach / finestHalf)), 0.0));
	ENSUREF(count <= kLevelMost, "the ocean's surface takes {} levels from an eye {} m over the sea, more than {} (ocean::kLevelMost)", count, height, kLevelMost);
	return count;
}

uint32_t SetSurface(OceanData& data, float seaLevel, std::span<const float> eyeHeights)
{
	data.surface[0] = seaLevel;
	data.surface[1] = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS * 1000.0F;
	data.surface[3] = 0.0F;
	uint32_t levelCount = 1;
	for (uint32_t viewIt = 0; viewIt < SHADER_TYPES_SPLIT_VIEW_COUNT; viewIt++)
	{
		float height = eyeHeights.empty() ? kNearestHeight : eyeHeights[viewIt < eyeHeights.size() ? viewIt : 0];
		data.finestSpacings[viewIt] = FinestSpacing(height);
		if (viewIt < std::max<size_t>(eyeHeights.size(), 1))
			levelCount = std::max(levelCount, LevelCount(height, data.finestSpacings[viewIt]));
	}
	std::ranges::copy(kWaterColor, data.water);
	data.water[3] = 0.0F;
	return levelCount;
}
} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
