#include "ocean.h"

#include <core/math.h>

#include <algorithm>
#include <cmath>
#include <numbers>

namespace world::ocean
{

namespace
{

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

// the surface tension over the water's density (m^3/s^2), as world/shaders/waves.h's kOceanSurfaceTension
constexpr double kSurfaceTension = 7.2e-5;

} // namespace

double Jonswap(double omega, double alpha, double peak, double gamma)
{
	double p = peak / omega;
	double p4 = p * p * p * p;
	double sigma = omega <= peak ? 0.07 : 0.09;
	double d = (omega - peak) / (sigma * peak);
	return alpha * kGravity * kGravity / core::Pow(omega, 5.0) * core::Exp(-1.25 * p4) * core::Pow(gamma, core::Exp(-0.5 * d * d));
}

double Chop(double peaks, double chop)
{
	constexpr std::array<double, 2> kChopPeaks{2.0, 4.0};
	double t = std::clamp((peaks - kChopPeaks[0]) / (kChopPeaks[1] - kChopPeaks[0]), 0.0, 1.0);
	return 1.0 + ((chop - 1.0) * t * t * (3.0 - (2.0 * t)));
}

std::array<double, 2> Dispersion(double k, double depth)
{
	double tension = kSurfaceTension * k * k;
	double bottom = 1.0;
	double bottomSlope = 0.0;
	if (depth > 0.0)
	{
		double kh = std::min(k * depth, 10.0);
		// (tanh and cosh by core::Exp, which every platform computes alike)
		double grow = core::Exp(kh);
		double shrink = 1.0 / grow;
		bottom = (grow - shrink) / (grow + shrink);
		double c = 0.5 * (grow + shrink);
		bottomSlope = depth / (c * c);
	}
	double omega = std::sqrt(k * (kGravity + tension) * bottom);
	return {omega, (((kGravity + (3.0 * tension)) * bottom) + (k * (kGravity + tension) * bottomSlope)) / (2.0 * omega)};
}

double Tma(double omega, double depth)
{
	if (depth <= 0.0)
		return 1.0;
	double wh = omega * std::sqrt(depth / kGravity);
	if (wh <= 1.0)
		return 0.5 * wh * wh;
	return wh < 2.0 ? 1.0 - (0.5 * (2.0 - wh) * (2.0 - wh)) : 1.0;
}

double JonswapVariance(double alpha, double peak, double gamma, double chop)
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
		sum += weight * Jonswap(omega, alpha, peak, gamma) * Chop(omega / peak, chop) * omega;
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

OceanWaves WavesOf(const SeaState& state)
{
	OceanWaves waves{};
	for (size_t cascadeIt = 0; cascadeIt < kCascadeSizes.size(); cascadeIt++)
	{
		waves.cascadeSizes[cascadeIt] = kCascadeSizes[cascadeIt];
		waves.bandLow[cascadeIt] = cascadeIt == 0 ? 0.0F : kBandStepCount * 2.0F * std::numbers::pi_v<float> / kCascadeSizes[cascadeIt];
		waves.bandHigh[cascadeIt] = cascadeIt + 1 < kCascadeSizes.size()
										? kBandStepCount * 2.0F * std::numbers::pi_v<float> / kCascadeSizes[cascadeIt + 1]
										: std::numbers::pi_v<float> * SHADER_TYPES_OCEAN_SIZE / kCascadeSizes[cascadeIt];
	}
	auto direction = [](float degrees)
	{
		float radians = degrees * std::numbers::pi_v<float> / 180.0F;
		return std::array{core::Cos(radians), core::Sin(radians)};
	};
	auto windDirection = direction(state.windDirection);
	auto windSpectrum = WindJonswap(state.windSpeed, state.fetch * 1e3);
	waves.wind[0] = windDirection[0];
	waves.wind[1] = windDirection[1];
	waves.wind[2] = state.windSpeed;
	waves.wind[3] = state.fetch * 1e3F;
	waves.windSpectrum[0] = static_cast<float>(windSpectrum[0]);
	waves.windSpectrum[1] = static_cast<float>(windSpectrum[1]);
	waves.windSpectrum[2] = kGamma;
	waves.windSpectrum[3] = std::max(state.depth, 0.0F);
	// the swell's alpha, by its height (4 times the root of its variance) over its JONSWAP's of alpha 1
	auto swellDirection = direction(state.swellDirection);
	double swellPeak = state.swellPeriod > 0.0F ? 2.0 * std::numbers::pi / state.swellPeriod : 0.0;
	double swellAlpha =
		state.swellHeight > 0.0F && swellPeak > 0.0 ? (state.swellHeight / 4.0) * (state.swellHeight / 4.0) / JonswapVariance(1.0, swellPeak, kGamma) : 0.0;
	waves.swell[0] = swellDirection[0];
	waves.swell[1] = swellDirection[1];
	waves.swell[2] = static_cast<float>(swellAlpha);
	waves.swell[3] = static_cast<float>(swellPeak);
	float spread = std::clamp(state.swellSpread, 0.0F, 1.0F);
	waves.swellShape[0] = kGamma;
	waves.swellShape[1] = kSwellNarrowS * core::Pow(kSwellBroadS / kSwellNarrowS, spread);
	waves.swellShape[2] = std::clamp(state.chop, 0.0F, kMostChop);
	waves.swellShape[3] = 0.0F;
	waves.choppiness = std::max(state.choppiness, 0.0F);
	return waves;
}

void SetTime(OceanWaves& waves, double time)
{
	// whole steps of the period, and what is left of one as a share of the period
	constexpr double kStepsPerSecond = SHADER_TYPES_OCEAN_TIME_STEPS / SHADER_TYPES_OCEAN_PERIOD;
	double steps = std::floor(time * kStepsPerSecond);
	double wrapped = std::fmod(steps, static_cast<double>(SHADER_TYPES_OCEAN_TIME_STEPS));
	waves.timeSteps = static_cast<uint32_t>(wrapped < 0.0 ? wrapped + SHADER_TYPES_OCEAN_TIME_STEPS : wrapped);
	waves.timeRest = static_cast<float>((time * kStepsPerSecond - steps) / SHADER_TYPES_OCEAN_TIME_STEPS);
}

} // namespace world::ocean
