#include "ocean.h"

#include <core/math.h>

#include <algorithm>
#include <cmath>
#include <numbers>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
{

namespace
{

constexpr double kGravity = 9.81;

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
	// the dimensionless fetch, at most where the peak's 22 (g^2 / (U F))^(1/3) is 0.855 g / U
	constexpr double kFullyDeveloped = (22.0 / 0.855) * (22.0 / 0.855) * (22.0 / 0.855);
	double dimensionless = std::min(kGravity * fetch / (windSpeed * windSpeed), kFullyDeveloped);
	double alpha = 0.076 * core::Pow(dimensionless, -0.22);
	double peak = 22.0 * kGravity / windSpeed * core::Cbrt(1.0 / dimensionless);
	return {alpha, peak};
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

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
