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

// the water types' (kWaterTypes') absorption and scattering (1/m, water's own included) every 25 nm from 400 to 700 nm:
// Solonenko and Mobley, "Inherent optical properties of Jerlov water types", Applied Optics 54, 5392-5401 (2015), their
// tables 4 to 8 as printed (I's and IA's scattering is their own Eq. 8's with other parameters than their Table 3 gives them)
struct WaterSpectrum
{
	std::array<double, kWaterSampleCount> absorption;
	std::array<double, kWaterSampleCount> scattering;
};
constexpr std::array<WaterSpectrum, kWaterTypes.size()> kWaterSpectra{{
	{.absorption = {0.022, 0.017, 0.018, 0.019, 0.026, 0.046, 0.062, 0.082, 0.228, 0.295, 0.334, 0.434, 0.582},
	 .scattering = {0.0062, 0.00482, 0.00381, 0.00306, 0.00249, 0.00205, 0.0017, 0.00143, 0.00122, 0.00104, 0.000899, 0.000782, 0.000685}},
	{.absorption = {0.0295, 0.0225, 0.0221, 0.0216, 0.0282, 0.0468, 0.0622, 0.0821, 0.228, 0.295, 0.334, 0.435, 0.582},
	 .scattering = {0.0092, 0.00755, 0.00631, 0.00536, 0.00461, 0.00402, 0.00354, 0.00315, 0.00283, 0.00256, 0.00234, 0.00214, 0.00198}},
	{.absorption = {0.0331, 0.0246, 0.0235, 0.0225, 0.0287, 0.0469, 0.0623, 0.0822, 0.2278, 0.296, 0.334, 0.435, 0.582},
	 .scattering = {0.0795, 0.0732, 0.068, 0.0635, 0.0597, 0.0565, 0.0536, 0.0511, 0.0488, 0.0468, 0.045, 0.0434, 0.042}},
	{.absorption = {0.0355, 0.0257, 0.0241, 0.0228, 0.0288, 0.0469, 0.0622, 0.0821, 0.228, 0.296, 0.334, 0.436, 0.582},
	 .scattering = {0.616, 0.555, 0.504, 0.459, 0.421, 0.387, 0.358, 0.332, 0.309, 0.288, 0.27, 0.253, 0.238}},
	{.absorption = {0.0615, 0.0449, 0.0388, 0.0335, 0.0358, 0.0507, 0.0646, 0.0838, 0.229, 0.297, 0.336, 0.439, 0.583},
	 .scattering = {1.69, 1.52, 1.38, 1.26, 1.152, 1.06, 0.98, 0.908, 0.845, 0.788, 0.737, 0.692, 0.65}},
	{.absorption = {0.227, 0.147, 0.105, 0.077, 0.064, 0.068, 0.076, 0.092, 0.236, 0.304, 0.344, 0.455, 0.586},
	 .scattering = {0.63, 0.567, 0.514, 0.469, 0.429, 0.395, 0.365, 0.338, 0.314, 0.293, 0.274, 0.257, 0.242}},
	{.absorption = {1.03, 0.753, 0.542, 0.388, 0.29, 0.233, 0.195, 0.175, 0.301, 0.367, 0.403, 0.559, 0.621},
	 .scattering = {4.02, 3.63, 3.3, 3.01, 2.76, 2.54, 2.35, 2.18, 2.03, 1.89, 1.77, 1.66, 1.56}},
	{.absorption = {1.613, 1.242, 0.943, 0.709, 0.543, 0.43, 0.348, 0.291, 0.39, 0.436, 0.456, 0.604, 0.651},
	 .scattering = {5.36, 4.84, 4.39, 4.01, 3.67, 3.38, 3.12, 2.89, 2.69, 2.51, 2.35, 2.2, 2.07}},
}};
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
constexpr bool SpectrumWhite()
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
// the scattering of pure water (1/m) at 400 nm and its power of the wavelength (Haltrin 1999, the model under Solonenko and
// Mobley's scattering), half of it back; the particles' backscattering share, Petzold's average particle phase function's
// (as Mobley, Sundman and Boss 2002 give it); and the reflectance under the surface (the radiance straight up over the
// irradiance that went in, the sun overhead) by pure water's and the particles' backscattering over the absorption and
// backscattering, uw and up, as Lee et al. 2011 keep them apart, (g0w + g1w uw) uw + (g0p + g1p up) up: its coefficients
// fitted to assettest's Monte Carlo of the light under a flat surface (pure water's phase function and Fournier and
// Forand's of Petzold's backscattering share for the particles) at the types' 13 wavelengths each, by least squares of the
// ratio. Gordon et al. 1988's single polynomial of their sum, taken above the surface as Lee et al. 2002 do, is 12% from
// it (rms; the clearest waters' blue 14% under, where pure water's backscattering leads)
constexpr double kPureWaterScattering = 0.005826;
constexpr double kPureWaterScatteringPower = 4.322;
constexpr double kParticleBackscattering = 0.0183;
constexpr std::array<double, 2> kPureWaterReflectance{0.1176, 0.0062};
constexpr std::array<double, 2> kParticleReflectance{0.0753, 0.1982};
// water's reflectance straight down (its f0), which the specular's share takes off the base color under it
constexpr double kWaterF0 = 0.02;
// the light scattered once and seen at an angle goes by the absorption, the backscattering and this share of the rest of the
// scattering (forward, most of it nearly along the light's way, as if not scattered): a + bb + 0.3 (b - bb). assettest's
// Monte Carlo at the sun 30 and 60 degrees from overhead holds IB best by 0.2 and I, III and 9C by more
constexpr double kForwardScatteringSeen = 0.3;

// the shader's OceanErfcScaled, OceanNormalCdf, OceanNormalPdf and OceanWhitecapShares, as they are there
double ErfcScaled(double z)
{
	double t = 1.0 / (1.0 + (0.3275911 * z));
	return t * (0.254829592 + (t * (-0.284496736 + (t * (1.421413741 + (t * (-1.453152027 + (t * 1.061405429))))))));
}
double NormalCdf(double x)
{
	double z = std::abs(x) / std::numbers::sqrt2;
	double tail = 0.5 * ErfcScaled(z) * core::Exp(-z * z);
	return x < 0.0 ? tail : 1.0 - tail;
}
double NormalPdf(double x)
{
	return core::Exp(-0.5 * x * x) / std::sqrt(2.0 * std::numbers::pi);
}
struct WhitecapShares
{
	double share = 0.0;
	double area = 0.0;
};
WhitecapShares WhitecapSharesOf(double threshold, double variance)
{
	double v = std::max(variance, 1e-8);
	double s = std::sqrt(v);
	double third = 1.0 / std::numbers::sqrt3;
	if (threshold <= 0.0)
	{
		double tails = core::Exp(((4.0 * threshold) - (4.0 / 3.0)) / v) * third;
		return {.share = tails, .area = (threshold - (0.25 * v)) * tails};
	}
	double r = std::sqrt(threshold);
	double a = ((-2.0 * r) - 2.0) / s;
	double b = ((2.0 * r) - 2.0) / s;
	double inside = NormalCdf(b) - NormalCdf(a);
	double lower = ((2.0 * r) + (2.0 / 3.0)) * std::numbers::sqrt3 / s;
	double left = 0.5 * ErfcScaled(lower / std::numbers::sqrt2) * core::Exp(-2.0 * (r + 1.0) * (r + 1.0) / v);
	double upper = ((2.0 * r) - (2.0 / 3.0)) * std::numbers::sqrt3 / s;
	double right = upper >= 0.0 ? 0.5 * ErfcScaled(upper / std::numbers::sqrt2) * core::Exp(-2.0 * (r - 1.0) * (r - 1.0) / v)
								: core::Exp(((4.0 * threshold) - (4.0 / 3.0)) / v) * (1.0 - (0.5 * ErfcScaled(-upper / std::numbers::sqrt2) * core::Exp(-0.5 * upper * upper)));
	double tails = (left + right) * third;
	double insideArea = inside + (0.5 * s * (((1.0 - r) * NormalPdf(a)) - ((1.0 + r) * NormalPdf(b))));
	return {.share = std::clamp(inside + tails, 0.0, 1.0), .area = insideArea + ((threshold - (0.25 * v)) * tails)};
}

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

WindSlopes UnresolvedSlopeVariance(double windSpeed, double peakSpeed, double finestWaveNumber)
{
	// their curvature spectrum, k^3 S(k): Bh = alpha_m / 2 (c_m / c) F_m (eq. 40), F_m = exp(-(k / k_m - 1)^2 / 4) (eq. 41;
	// its long waves' factors L_PM J_p, which Mobley restores, are 1 this far past any peak), the slopes' variance its
	// integral over ln k, here by the midpoint rule from the finest band's end to 10 k_m, where F_m is 2e-9. spread over the
	// directions phi from the wind by (1 + Delta(k) cos 2 phi) / 2 pi, Delta = tanh(ln 2 / 4 + 4 (c / c_p)^2.5 + 0.13 u* / c_m
	// (c_m / c)^2.5) (as Mobley's Ocean Optics Web Book gives it, the constants their eq. 59's), along the wind a share
	// 1/2 + Delta / 4 of each wave's, across it 1/2 - Delta / 4
	double friction = std::sqrt(kDragCoefficient) * windSpeed;
	if (friction <= 0.0)
		return {};
	// eq. 44: the short waves' equilibrium, none under a friction velocity of c_m / e (a wind of 2.2 m/s)
	double age = core::Log2(friction / kCapillarySpeed) * std::numbers::ln2;
	double equilibrium = std::max(0.01 * (1.0 + ((friction <= kCapillarySpeed ? 1.0 : 3.0) * age)), 0.0);
	constexpr size_t kStepCount = 256;
	double from = core::Log2(finestWaveNumber) * std::numbers::ln2;
	double step = ((core::Log2(10.0 * kCapillaryWaveNumber) * std::numbers::ln2) - from) / kStepCount;
	double shortness = 0.13 * friction / kCapillarySpeed;
	WindSlopes slopes;
	for (size_t stepIt = 0; stepIt < kStepCount; stepIt++)
	{
		double k = core::Exp(from + ((static_cast<double>(stepIt) + 0.5) * step));
		double ratio = k / kCapillaryWaveNumber;
		double speed = std::sqrt(kGravity / k * (1.0 + (ratio * ratio)));
		double variance = 0.5 * equilibrium * (kCapillarySpeed / speed) * core::Exp(-0.25 * (ratio - 1.0) * (ratio - 1.0)) * step;
		double exponent = (0.25 * std::numbers::ln2) + (peakSpeed > 0.0 ? 4.0 * core::Pow(speed / peakSpeed, 2.5) : 0.0) + (shortness * core::Pow(kCapillarySpeed / speed, 2.5));
		// (tanh of it, at least 0, by core::Exp)
		double spread = 1.0 - (2.0 / (core::Exp(2.0 * exponent) + 1.0));
		slopes.upwind += variance * (0.5 + (0.25 * spread));
		slopes.crosswind += variance * (0.5 - (0.25 * spread));
	}
	return slopes;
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
	// (the shorter waves' slopes: their variance both ways together, and how much more of it is along the wind than across it,
	// over the whole; spread about the wind sea's peak's phase speed in deep water)
	auto shortSlopes = UnresolvedSlopeVariance(waves.windSpeed, data.windSpectrum[1] > 0.0F ? kGravity / data.windSpectrum[1] : 0.0, data.bandHigh[kCascadeSizes.size() - 1]);
	double shortVariance = shortSlopes.upwind + shortSlopes.crosswind;
	data.surface[2] = static_cast<float>(shortVariance);
	data.surface[3] = shortVariance > 0.0 ? static_cast<float>((shortSlopes.upwind - shortSlopes.crosswind) / shortVariance) : 0.0F;
	data.choppiness = std::max(waves.choppiness, 0.0F);
	data.whitecapThreshold = kNoWhitecaps;
}

float WhitecapThreshold(const Waves& waves, double resolvedSlopeVariance)
{
	double coverage = std::min(std::max(static_cast<double>(waves.foam), 0.0) * kWhitecapCoefficient * core::Pow(std::max(static_cast<double>(waves.windSpeed), 0.0), kWhitecapPower), kWhitecapMost);
	double deviation = std::max(static_cast<double>(waves.choppiness), 0.0) * std::sqrt(std::max(resolvedSlopeVariance, 0.0));
	if (coverage <= 0.0 || deviation <= 0.0)
		return kNoWhitecaps;
	// (the area's share grows with a threshold over 0, by the threshold times the Jacobian's density there: from none at 0, where
	// the folded surface's is under none, to all far over the Jacobians)
	double variance = deviation * deviation;
	double low = 0.0;
	double high = 3.0;
	for (int stepIt = 0; stepIt < 64; stepIt++)
		(WhitecapSharesOf(0.5 * (low + high), variance).area < coverage ? low : high) = 0.5 * (low + high);
	return static_cast<float>(0.5 * (low + high));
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

WaterOptics WaterOpticsAt(size_t water, size_t sample)
{
	ENSUREF(water < kWaterSpectra.size(), "water type {} is not one of the {} (ocean::kWaterTypes)", water, kWaterSpectra.size());
	ENSUREF(sample < kWaterSampleCount, "wavelength {} is not one of the {} (ocean::kWaterSampleCount)", sample, kWaterSampleCount);
	const auto& spectrum = kWaterSpectra[water];
	double wavelength = 400.0 + (25.0 * static_cast<double>(sample));
	double pureScattering = kPureWaterScattering * core::Pow(400.0 / wavelength, kPureWaterScatteringPower);
	return {
		.absorption = spectrum.absorption[sample],
		.scattering = spectrum.scattering[sample],
		.pureScattering = pureScattering,
		.backscattering = (0.5 * pureScattering) + (kParticleBackscattering * std::max(spectrum.scattering[sample] - pureScattering, 0.0))};
}

WaterLight WaterLightOf(const WaterOptics& optics)
{
	double pureBackscattering = 0.5 * optics.pureScattering;
	double pure = pureBackscattering / (optics.absorption + optics.backscattering);
	double particles = (optics.backscattering - pureBackscattering) / (optics.absorption + optics.backscattering);
	double seen = optics.absorption + optics.backscattering + (kForwardScatteringSeen * (optics.scattering - optics.backscattering));
	return {
		.under = ((kPureWaterReflectance[0] + (kPureWaterReflectance[1] * pure)) * pure) + ((kParticleReflectance[0] + (kParticleReflectance[1] * particles)) * particles),
		.pure = optics.pureScattering / seen,
		.particles = std::max(optics.scattering - optics.pureScattering, 0.0) / seen};
}

double WaterReflectance(const WaterOptics& optics)
{
	// (out through the surface straight up, and the light in through it straight down: the light the surface sends back
	// down from under it is in the fit)
	constexpr double kReflected = (kSeaWaterIndex - 1.0) * (kSeaWaterIndex - 1.0) / ((kSeaWaterIndex + 1.0) * (kSeaWaterIndex + 1.0));
	return WaterLightOf(optics).under * (1.0 - kReflected) * (1.0 - kReflected) / (kSeaWaterIndex * kSeaWaterIndex);
}

std::array<float, 3> WaterColor(size_t water)
{
	std::array<double, 3> reflectance{};
	for (size_t sampleIt = 0; sampleIt < kWaterSampleCount; sampleIt++)
	{
		double above = WaterReflectance(WaterOpticsAt(water, sampleIt));
		for (size_t channelIt = 0; channelIt < 3; channelIt++)
			reflectance[channelIt] += kSpectrumRgb[sampleIt][channelIt] * above;
	}
	// (the bluest waters' red a little under zero, past sRGB's gamut, taken as none)
	std::array<float, 3> color{};
	for (size_t channelIt = 0; channelIt < 3; channelIt++)
		color[channelIt] = static_cast<float>(std::max(reflectance[channelIt], 0.0) * std::numbers::pi / (1.0 - kWaterF0));
	return color;
}

uint32_t SetSurface(OceanData& data, float seaLevel, std::span<const float> eyeHeights, size_t water)
{
	data.surface[0] = seaLevel;
	data.surface[1] = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS * 1000.0F;
	uint32_t levelCount = 1;
	for (uint32_t viewIt = 0; viewIt < SHADER_TYPES_SPLIT_VIEW_COUNT; viewIt++)
	{
		float height = eyeHeights.empty() ? kNearestHeight : eyeHeights[viewIt < eyeHeights.size() ? viewIt : 0];
		data.finestSpacings[viewIt] = FinestSpacing(height);
		if (viewIt < std::max<size_t>(eyeHeights.size(), 1))
			levelCount = std::max(levelCount, LevelCount(height, data.finestSpacings[viewIt]));
	}
	std::ranges::copy(WaterColor(water), data.water);
	data.water[3] = 0.0F;
	std::array<double, 3> under{};
	std::array<double, 3> pure{};
	std::array<double, 3> particles{};
	for (size_t sampleIt = 0; sampleIt < kWaterSampleCount; sampleIt++)
	{
		auto light = WaterLightOf(WaterOpticsAt(water, sampleIt));
		for (size_t channelIt = 0; channelIt < 3; channelIt++)
		{
			under[channelIt] += kSpectrumRgb[sampleIt][channelIt] * light.under;
			pure[channelIt] += kSpectrumRgb[sampleIt][channelIt] * light.pure;
			particles[channelIt] += kSpectrumRgb[sampleIt][channelIt] * light.particles;
		}
	}
	// (none where the color has none: the bluest waters' red)
	for (size_t channelIt = 0; channelIt < 3; channelIt++)
	{
		data.waterPure[channelIt] = under[channelIt] > 0.0 ? static_cast<float>(pure[channelIt] / under[channelIt]) : 0.0F;
		data.waterParticles[channelIt] = under[channelIt] > 0.0 ? static_cast<float>(particles[channelIt] / under[channelIt]) : 0.0F;
	}
	data.waterPure[3] = 0.0F;
	data.waterParticles[3] = 0.0F;
	return levelCount;
}
} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
