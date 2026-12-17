#include "ocean.h"

#include <core/assert.h>
#include <core/math.h>

#include <algorithm>
#include <cmath>
#include <numbers>
#include <tuple>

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
// linear sRGB's luminance by its channels (Rec. 709's)
constexpr std::array<double, 3> kLuminance{0.2126, 0.7152, 0.0722};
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
// seawater's reflectance straight down (its f0), which the specular's share takes off the base color under it
constexpr double kWaterF0 = (kSeaWaterIndex - 1.0) * (kSeaWaterIndex - 1.0) / ((kSeaWaterIndex + 1.0) * (kSeaWaterIndex + 1.0));
// the light scattered many times is spread wider than the phase functions it was scattered by: a view across the light's
// way under the surface sees this much more than the light straight back's own share there, per unit of the water's
// single scattering albedo (b / (a + b)), and less the nearer straight back, as the sine squared of the angle between the
// two (WaterLight::many, the shader's OceanWaterAngles). fitted to assettest's check's Monte Carlo, run for twelve waters
// (I at 450 and 550 nm, IA and IB at 475, IB at 550, II at 500, III at 550, 1C at 450, 500 and 550, 7C at 550, 9C at 575)
// under a sky alike in every direction and the sun 0, 30, 60 and 75 degrees from overhead, seen 0 to 85 degrees from
// straight down toward the sun, across and away: 2 to 3% off (rms; the Monte Carlo with the particles' forward cone taken as
// unscattered and with all of the phase function), 9% without it
constexpr double kScatteredManyTimes = 0.22;

// the mean cosines of twice and four times the angle from the wind of the wind's sea's spread at an angular frequency, its
// peak's peak: OceanWindSpread's sech^2's over all angles, x / sinh x at x = n pi / (2 beta) (by its exponential, which
// doesn't overflow), within the spread's tails past pi (1 - tanh(beta pi) of it, where the cosines are all but none)
std::array<double, 2> WindSpreadCosines(double omega, double peak)
{
	double r = omega / peak;
	double beta = 0.0;
	if (r < 0.95)
		beta = 2.61 * core::Pow(r, 1.3);
	else if (r < 1.6)
		beta = 2.28 * core::Pow(r, -0.65);
	else
		beta = core::Pow(10.0, -0.4 + (0.8393 * core::Pow(r * r, -0.567)));
	beta = std::max(beta, 1e-3);
	std::array<double, 2> cosines{};
	for (size_t cosineIt = 0; cosineIt < cosines.size(); cosineIt++)
	{
		double x = static_cast<double>(cosineIt + 1) * std::numbers::pi / beta;
		double e = core::Exp(-x);
		cosines[cosineIt] = 2.0 * x * e / (1.0 - (e * e));
	}
	return cosines;
}
// the same of the swell's spread about its own direction (OceanSwellSpread's cos^2s of half the angle: Gamma(s + 1)^2 /
// (Gamma(s + 1 - n) Gamma(s + 1 + n)), the product of (s + 1 - j) / (s + j) over j from 1 to n)
std::array<double, 2> SwellSpreadCosines(double omega, double peak, double peakS)
{
	double r = omega / peak;
	double s = peakS * (r < 1.0 ? core::Pow(r, 5.0) : core::Pow(r, -2.5));
	double twice = s * (s - 1.0) / ((s + 1.0) * (s + 2.0));
	return {twice, twice * (s - 2.0) * (s - 3.0) / ((s + 3.0) * (s + 4.0))};
}

// a band's derivatives of the displacement, Dxx, Dzz and Dxz (the choppiness times k_x^2 / k, k_z^2 / k and k_x k_z / k times
// each wave's height), as the divergence X = Dxx + Dzz, Y = (Dxx - Dzz) / 2 and Dxz, a Gaussian of three: X's variance (the
// choppiness squared times the slopes'), its covariances with Y and Dxz, and Y's variance, its covariance with Dxz and
// Dxz's variance; each X's times a mean over the waves' directions (BandSlopes::directions): cos 2 / 2, sin 2 / 2, (1 + cos 4)
// / 8, sin 4 / 8 and (1 - cos 4) / 8 of their angles. the Jacobian is (1 + X/2)^2 - Y^2 - Dxz^2, alike in any frame
struct Derivatives
{
	double x = 0.0;
	std::array<double, 2> withX{};
	std::array<double, 3> rest{};
};
Derivatives DerivativesOf(double variance, const std::array<double, 4>& directions)
{
	auto [cos2, sin2, cos4, sin4] = directions;
	return {
		.x = variance,
		.withX = {0.5 * variance * cos2, 0.5 * variance * sin2},
		.rest = {0.125 * variance * (1.0 + cos4), 0.125 * variance * sin4, 0.125 * variance * (1.0 - cos4)}};
}

// Mills's ratio, the standard normal's tail past z over its density there, for z of 0 and up
double Mills(double z)
{
	return std::sqrt(0.5 * std::numbers::pi) * core::ErfcScaled(z / std::numbers::sqrt2);
}

// a band's Jacobian J under a threshold, its derivatives' values and their rates each a Gaussian (Derivatives; a rate
// uncorrelated with the values at its point): the mean of J where it is under (the share of the surface there, as the waves
// move it) and how often a point's rises through it (a second: Rice's, the mean of its rate's positive part where it is at
// the threshold). by Simpson's rule over X, kReach deviations either way, in pieces split where (1 + X/2)^2 meets the
// threshold: between them all of J is under it; past them it is under it outside the circle of Y and Dxz on which it is at
// the threshold, radius R = sqrt((1 + X/2)^2 - threshold), whose density, Y and Dxz's given X, lies within a few of their
// deviations of where R is 0 (so X is spaced out from there exponentially, see below), integrated by the trapezoid's rule
// over the circle's angle (as many nodes as the density along it needs) and out from it along each angle's direction in
// closed form: r = R + t / sqrt(A), the density falls as e^(-z t - t^2 / 2), and J times it integrates by G_k(z), the
// integral over t of t^k times that (G_0 Mills's ratio, G_1 = 1 - z G_0, G_k+1 = k G_k-1 - z G_k)
struct JacobianTail
{
	double area = 0.0;
	double ends = 0.0;
};
JacobianTail JacobianTailOf(const Derivatives& values, const Derivatives& rates, double threshold)
{
	constexpr double kReach = 10.0;
	constexpr int kStepCount = 32;
	constexpr int kLeastNodeCount = 16;
	constexpr int kMostNodeCount = 1024;
	constexpr double kNegligible = 74.0;
	constexpr double kRootTwoPi = 2.5066282746310002;
	if (values.x <= 0.0)
		return {};
	// (Y and Dxz given X: their means X's regression's, beta X, and their covariance's inverse; how sharp the density's peak
	// along a circle can be, by its covariance's axes)
	std::array<double, 2> beta{values.withX[0] / values.x, values.withX[1] / values.x};
	double yy = values.rest[0] - (values.withX[0] * beta[0]);
	double yc = values.rest[1] - (values.withX[0] * beta[1]);
	double cc = values.rest[2] - (values.withX[1] * beta[1]);
	double determinant = (yy * cc) - (yc * yc);
	if (determinant <= 0.0)
		return {};
	std::array<double, 3> inverse{cc / determinant, -yc / determinant, yy / determinant};
	double normalization = 1.0 / (2.0 * std::numbers::pi * std::sqrt(determinant));
	double middle = 0.5 * (yy + cc);
	double apart = std::sqrt((0.25 * (yy - cc) * (yy - cc)) + (yc * yc));
	double peakedness = (1.0 / (middle - apart)) - (1.0 / (middle + apart));
	auto circle = [&](double x) -> JacobianTail
	{
		double h = 1.0 + (0.5 * x);
		double r2 = std::max((h * h) - threshold, 0.0);
		double r = std::sqrt(r2);
		std::array<double, 2> mean{beta[0] * x, beta[1] * x};
		std::array<double, 2> pulled{(inverse[0] * mean[0]) + (inverse[1] * mean[1]), (inverse[1] * mean[0]) + (inverse[2] * mean[1])};
		double far = (mean[0] * pulled[0]) + (mean[1] * pulled[1]);
		// (none where the circle is so far past the mean that its density is under e^(-kNegligible / 2) of the peak's all
		// along it: the farther X's, whose circles would take the most nodes)
		double past = std::max(r - std::sqrt((mean[0] * mean[0]) + (mean[1] * mean[1])), 0.0);
		if (past * past > kNegligible * (middle + apart))
			return {};
		double spread = (0.5 * r2 * peakedness) + (r * std::sqrt((pulled[0] * pulled[0]) + (pulled[1] * pulled[1])));
		int nodeCount = std::clamp(kLeastNodeCount * (1 + static_cast<int>(std::sqrt(spread))), kLeastNodeCount, kMostNodeCount);
		double step = 2.0 * std::numbers::pi / static_cast<double>(nodeCount);
		double turnCos = core::Cos(step);
		double turnSin = core::Sin(step);
		std::array<double, 2> u{1.0, 0.0};
		JacobianTail sum;
		for (int nodeIt = 0; nodeIt < nodeCount; nodeIt++)
		{
			// (the density on the circle, and G_0 to G_3 each times it: past the peak along the direction (z under 0), G_0 by
			// the whole line's, the root of 2 pi times the peak's density, less the side before the circle)
			double a = (inverse[0] * u[0] * u[0]) + (2.0 * inverse[1] * u[0] * u[1]) + (inverse[2] * u[1] * u[1]);
			double b = (pulled[0] * u[0]) + (pulled[1] * u[1]);
			double at = core::Exp(-0.5 * ((a * r2) - (2.0 * b * r) + far));
			double s = 1.0 / std::sqrt(a);
			double z = ((r * a) - b) * s;
			double g0 = z >= 0.0 ? at * Mills(z) : (core::Exp(-0.5 * (far - (b * b / a))) * kRootTwoPi) - (at * Mills(-z));
			double g1 = at - (z * g0);
			double g2 = g0 - (z * g1);
			double g3 = (2.0 * g1) - (z * g2);
			// (J the threshold less r^2 - R^2 = 2 R s t + s^2 t^2, over r dr = (R + s t) s dt)
			sum.area += s * ((threshold * ((r * g0) + (s * g1))) - (2.0 * r2 * s * g1) - (3.0 * r * s * s * g2) - (s * s * s * g3));
			// (J's rate, (1 + X/2) X' - 2 Y Y' - 2 Dxz Dxz', a normal by the rates' covariance, its positive part's mean its
			// deviation over the root of 2 pi; the density of J at the threshold half the circle's over the angle)
			double y = r * u[0];
			double c = r * u[1];
			double variance = (h * h * rates.x) + (4.0 * ((y * y * rates.rest[0]) + (2.0 * y * c * rates.rest[1]) + (c * c * rates.rest[2]))) -
							  (4.0 * h * ((y * rates.withX[0]) + (c * rates.withX[1])));
			sum.ends += 0.5 * at * std::sqrt(std::max(variance, 0.0)) / kRootTwoPi;
			u = {(u[0] * turnCos) - (u[1] * turnSin), (u[0] * turnSin) + (u[1] * turnCos)};
		}
		return {.area = normalization * step * sum.area, .ends = normalization * step * sum.ends};
	};
	// (X's pieces: between where (1 + X/2)^2 is the threshold all of J is under it, its mean (1 + X/2)^2 less Y^2 + Dxz^2's
	// given X, by Simpson's rule over X; and either side of them out, where the circle's density falls within a few of Y and
	// Dxz's deviations of the root, by Simpson's over s for |1 + X/2| = h0 + d, d = d0 + mu (e^s - 1), mu that fall's: the
	// smaller axis's variance over the rate R^2 grows by d, 2 h0, or at a threshold of 0 by d squared, its root)
	double deviation = std::sqrt(values.x);
	double low = -kReach * deviation;
	double high = kReach * deviation;
	double h0 = std::sqrt(std::max(threshold, 0.0));
	auto density = [&](double x) { return core::Exp(-0.5 * x * x / values.x) / (kRootTwoPi * deviation); };
	auto simpson = [](int stepIt) { return stepIt == 0 || stepIt == kStepCount ? 1.0 : (stepIt % 2 == 1 ? 4.0 : 2.0); };
	JacobianTail tail;
	double from = std::max(low, -2.0 - (2.0 * h0));
	double to = std::min(high, -2.0 + (2.0 * h0));
	if (to > from)
	{
		double width = (to - from) / kStepCount;
		for (int stepIt = 0; stepIt <= kStepCount; stepIt++)
		{
			double x = from + (width * stepIt);
			double h = 1.0 + (0.5 * x);
			tail.area += simpson(stepIt) * width / 3.0 * density(x) * ((h * h) - ((beta[0] * beta[0]) + (beta[1] * beta[1])) * x * x - yy - cc);
		}
	}
	double smaller = middle - apart;
	double mu = smaller / ((2.0 * h0) + std::sqrt(smaller));
	for (double side : {-1.0, 1.0})
	{
		double d0 = side > 0.0 ? (0.5 * std::max(low, -2.0 + (2.0 * h0))) + 1.0 - h0 : (-0.5 * (std::min(high, -2.0 - (2.0 * h0)) + 2.0)) - h0;
		double d1 = side > 0.0 ? (0.5 * high) + 1.0 - h0 : (-0.5 * (low + 2.0)) - h0;
		if (d1 <= d0)
			continue;
		double width = core::Log2(1.0 + ((d1 - d0) / mu)) * std::numbers::ln2 / kStepCount;
		for (int stepIt = 0; stepIt <= kStepCount; stepIt++)
		{
			double grown = core::Exp(width * stepIt);
			double x = -2.0 + (side * 2.0 * (h0 + d0 + (mu * (grown - 1.0))));
			double weight = simpson(stepIt) * width / 3.0 * 2.0 * mu * grown * density(x);
			auto [area, ends] = circle(x);
			tail.area += weight * area;
			tail.ends += weight * ends;
		}
	}
	return tail;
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

// the wind's sea's short waves' energy over JONSWAP's at so many peak frequencies, as world/shaders/waves.h's OceanChop
double Chop(double peaks, double chop)
{
	constexpr std::array<double, 2> kChopPeaks{2.0, 4.0};
	double t = std::clamp((peaks - kChopPeaks[0]) / (kChopPeaks[1] - kChopPeaks[0]), 0.0, 1.0);
	return 1.0 + ((chop - 1.0) * t * t * (3.0 - (2.0 * t)));
}

// the surface tension over the water's density (m^3/s^2), as world/shaders/waves.h's kOceanSurfaceTension
constexpr double kSurfaceTension = 7.2e-5;

// the angular frequency of a wave of wave number k over a depth (m; 0: deep) and its derivative along k, as
// world/shaders/waves.h's OceanDispersion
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

// what a depth (m; 0: deep) leaves of a deep sea's spectrum at an angular frequency, as world/shaders/waves.h's OceanTma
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

BandSlopes SlopesOver(const OceanData& data, double lowWaveNumber, double highWaveNumber)
{
	// the spectrum over the wave number, its spread a unit integral over the directions: S(omega(k)) TMA d omega / dk, whose
	// slopes' variance k^2 times it integrates to, by Simpson's rule over log k from the band's start, or a tenth of the lower
	// peak's frequency's wave number where that is past it (nothing below, as JonswapVariance has it), to its end; and the
	// spreads' mean cosines and sines (in the wind's frame: the swell's turned by its angle from the wind) weighted by it
	double depth = data.waves.windSpectrum[3];
	bool wind = data.waves.windSpectrum[0] > 0.0F;
	bool swell = data.waves.swell[2] > 0.0F;
	if (!wind && !swell)
		return {};
	double peak = std::min(wind ? data.waves.windSpectrum[1] : data.waves.swell[3], swell ? data.waves.swell[3] : data.waves.windSpectrum[1]);
	double lowOmega = 0.1 * peak;
	double from = std::max(lowWaveNumber, lowOmega * lowOmega / kGravity);
	if (from >= highWaveNumber)
		return {};
	double swellCos = (data.waves.wind[0] * data.waves.swell[0]) + (data.waves.wind[1] * data.waves.swell[1]);
	double swellSin = (data.waves.wind[0] * data.waves.swell[1]) - (data.waves.wind[1] * data.waves.swell[0]);
	std::array<double, 2> swellTwice{(swellCos * swellCos) - (swellSin * swellSin), 2.0 * swellCos * swellSin};
	std::array<double, 2> swellFour{(swellTwice[0] * swellTwice[0]) - (swellTwice[1] * swellTwice[1]), 2.0 * swellTwice[0] * swellTwice[1]};
	constexpr int kStepCount = 2000;
	double low = core::Log2(from) * std::numbers::ln2;
	double high = core::Log2(highWaveNumber) * std::numbers::ln2;
	double step = (high - low) / kStepCount;
	BandSlopes sum;
	double rates = 0.0;
	for (int stepIt = 0; stepIt <= kStepCount; stepIt++)
	{
		double k = core::Exp(low + (step * stepIt));
		auto [omega, slope] = Dispersion(k, depth);
		double weight = stepIt == 0 || stepIt == kStepCount ? 1.0 : (stepIt % 2 == 1 ? 4.0 : 2.0);
		// (dk = k d log k)
		double scale = weight * k * k * Tma(omega, depth) * slope * k;
		std::array<double, 4> directions{};
		double slopes = 0.0;
		if (wind)
		{
			double windSlopes = scale * Jonswap(omega, data.waves.windSpectrum[0], data.waves.windSpectrum[1], data.waves.windSpectrum[2]);
			windSlopes *= Chop(omega / data.waves.windSpectrum[1], data.waves.swellShape[2]);
			auto [twice, four] = WindSpreadCosines(omega, data.waves.windSpectrum[1]);
			directions[0] += windSlopes * twice;
			directions[2] += windSlopes * four;
			slopes += windSlopes;
		}
		if (swell)
		{
			double swellSlopes = scale * Jonswap(omega, data.waves.swell[2], data.waves.swell[3], data.waves.swellShape[0]);
			auto [twice, four] = SwellSpreadCosines(omega, data.waves.swell[3], data.waves.swellShape[1]);
			directions[0] += swellSlopes * twice * swellTwice[0];
			directions[1] += swellSlopes * twice * swellTwice[1];
			directions[2] += swellSlopes * four * swellFour[0];
			directions[3] += swellSlopes * four * swellFour[1];
			slopes += swellSlopes;
		}
		sum.variance += slopes;
		rates += slopes * omega * omega;
		for (size_t directionIt = 0; directionIt < directions.size(); directionIt++)
		{
			sum.directions[directionIt] += directions[directionIt];
			sum.rateDirections[directionIt] += directions[directionIt] * omega * omega;
		}
	}
	if (sum.variance <= 0.0)
		return {};
	for (size_t directionIt = 0; directionIt < sum.directions.size(); directionIt++)
	{
		sum.directions[directionIt] /= sum.variance;
		sum.rateDirections[directionIt] /= rates;
	}
	sum.frequency = std::sqrt(rates / sum.variance);
	sum.variance *= step / 3.0;
	return sum;
}

double SlopeVariance(const OceanData& data)
{
	return SlopesOver(data, 0.0, data.waves.bandHigh[kCascadeSizes.size() - 1]).variance + data.surface[2];
}

double ShorterDivergence(const OceanData& data)
{
	return data.waves.choppiness * data.waves.choppiness * SlopesOver(data, data.whitecapWaveNumber, data.waves.bandLow[kCascadeSizes.size() - 1]).variance;
}

void SetWaves(OceanData& data, const Waves& waves)
{
	for (size_t cascadeIt = 0; cascadeIt < kCascadeSizes.size(); cascadeIt++)
	{
		data.waves.cascadeSizes[cascadeIt] = kCascadeSizes[cascadeIt];
		data.waves.bandLow[cascadeIt] = cascadeIt == 0 ? 0.0F : kBandStepCount * 2.0F * std::numbers::pi_v<float> / kCascadeSizes[cascadeIt];
		data.waves.bandHigh[cascadeIt] = cascadeIt + 1 < kCascadeSizes.size()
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
	data.waves.wind[0] = windDirection[0];
	data.waves.wind[1] = windDirection[1];
	data.waves.wind[2] = waves.windSpeed;
	data.waves.wind[3] = waves.fetch * 1e3F;
	data.waves.windSpectrum[0] = static_cast<float>(windSpectrum[0]);
	data.waves.windSpectrum[1] = static_cast<float>(windSpectrum[1]);
	data.waves.windSpectrum[2] = kGamma;
	data.waves.windSpectrum[3] = std::max(waves.depth, 0.0F);
	// the swell's alpha, by its height (4 times the root of its variance) over its JONSWAP's of alpha 1
	auto swellDirection = direction(waves.swellDirection);
	double swellPeak = waves.swellPeriod > 0.0F ? 2.0 * std::numbers::pi / waves.swellPeriod : 0.0;
	double swellAlpha =
		waves.swellHeight > 0.0F && swellPeak > 0.0 ? (waves.swellHeight / 4.0) * (waves.swellHeight / 4.0) / JonswapVariance(1.0, swellPeak, kGamma) : 0.0;
	data.waves.swell[0] = swellDirection[0];
	data.waves.swell[1] = swellDirection[1];
	data.waves.swell[2] = static_cast<float>(swellAlpha);
	data.waves.swell[3] = static_cast<float>(swellPeak);
	float spread = std::clamp(waves.swellSpread, 0.0F, 1.0F);
	data.waves.swellShape[0] = kGamma;
	data.waves.swellShape[1] = kSwellNarrowS * core::Pow(kSwellBroadS / kSwellNarrowS, spread);
	data.waves.swellShape[2] = std::clamp(waves.chop, 0.0F, kMostChop);
	data.waves.swellShape[3] = 0.0F;
	// (the shorter waves' slopes: their variance both ways together, and how much more of it is along the wind than across it,
	// over the whole; spread about the wind sea's peak's phase speed in deep water)
	auto shortSlopes = UnresolvedSlopeVariance(waves.windSpeed, data.waves.windSpectrum[1] > 0.0F ? kGravity / data.waves.windSpectrum[1] : 0.0, data.waves.bandHigh[kCascadeSizes.size() - 1]);
	double shortVariance = shortSlopes.upwind + shortSlopes.crosswind;
	data.surface[2] = static_cast<float>(shortVariance);
	data.surface[3] = shortVariance > 0.0 ? static_cast<float>((shortSlopes.upwind - shortSlopes.crosswind) / shortVariance) : 0.0F;
	data.waves.choppiness = std::max(waves.choppiness, 0.0F);
	data.whitecapThreshold = kNoWhitecaps;
	float peakLength = data.waves.windSpectrum[1] > 0.0F ? 2.0F * std::numbers::pi_v<float> * static_cast<float>(kGravity) / (data.waves.windSpectrum[1] * data.waves.windSpectrum[1]) : 0.0F;
	data.whitecapWaveNumber =
		2.0F * std::numbers::pi_v<float> / std::clamp(std::max(waves.whitecapScale, peakLength / kPeakLengthsPerWhitecapScale), kLeastWhitecapScale, kMostWhitecapScale);
	for (size_t cascadeIt = 1; cascadeIt < kCascadeSizes.size(); cascadeIt++)
		if (std::abs(data.whitecapWaveNumber - data.waves.bandLow[cascadeIt]) < kBandEndTolerance * data.waves.bandLow[cascadeIt])
			data.whitecapWaveNumber = data.waves.bandLow[cascadeIt];
	data.spray = std::clamp(waves.spray, 0.0F, kMostSpray);
	data.sprayHeight = std::clamp(waves.sprayHeight, 0.0F, kMostSprayHeight);
	data.froth = std::clamp(waves.froth, 0.0F, kMostFroth);
	data.frothSize = std::clamp(waves.frothSize, kLeastFrothSize, kMostFrothSize);
	data.sprayDistance = std::clamp(waves.sprayDistance, kLeastSprayDistance, kMostSprayDistance);
	data.foamTrails = std::clamp(waves.foamTrails, 0.0F, kMostFoamTrails);
	data.foamTrailBlur = std::clamp(waves.foamTrailBlur, 0.0F, kMostFoamTrailBlur);
	data.foamTrailCurl = std::clamp(waves.foamTrailCurl, 0.0F, kMostFoamTrailCurl);
	data.foamTrailStreaks = std::clamp(waves.foamTrailStreaks, 0.0F, 1.0F);
	data.breakLead = std::clamp(waves.breakLead, kLeastBreakLead, kMostBreakLead);
	double heightVariance = windSpectrum[0] > 0.0 && windSpectrum[1] > 0.0 ? JonswapVariance(windSpectrum[0], windSpectrum[1], kGamma, data.waves.swellShape[2]) : 0.0;
	if (swellAlpha > 0.0)
		heightVariance += (waves.swellHeight / 4.0) * (waves.swellHeight / 4.0);
	data.seaHeight = static_cast<float>(kSeaHeightDeviations * std::sqrt(heightVariance));
}

BandFoam BandFoamOf(const BandSlopes& band, double choppiness, double threshold)
{
	// (the time a texel keeps foam after its last whitecap, s)
	constexpr double kKept = SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS * SHADER_TYPES_OCEAN_PERIOD / SHADER_TYPES_OCEAN_TIME_STEPS;
	double variance = choppiness * choppiness * band.variance;
	if (variance <= 0.0)
		return {};
	// (the derivatives' rates: each wave's frequency squared times its own)
	auto values = DerivativesOf(variance, band.directions);
	auto rates = DerivativesOf(variance * band.frequency * band.frequency, band.rateDirections);
	auto tail = JacobianTailOf(values, rates, threshold);
	// (OceanFoamCover's: from 1, faded by 1/e over the band's life, less what is left at the end, so that none is)
	double life = FoamLife(band);
	double end = core::Exp(-kKept / life);
	return {
		.whitecaps = tail.area,
		.ends = tail.ends,
		.kept = ((life * (1.0 - end)) - (kKept * end)) / (1.0 - end)};
}

double FoamCoverage(const std::array<BandSlopes, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT>& bands, double choppiness, double threshold)
{
	double bare = 1.0;
	for (const auto& band : bands)
	{
		auto foam = BandFoamOf(band, choppiness, threshold);
		bare *= 1.0 - std::min(foam.whitecaps + (foam.ends * foam.kept), 1.0);
	}
	return 1.0 - bare;
}

float WhitecapThreshold(const Waves& waves, const OceanData& data)
{
	double coverage = std::min(std::max(static_cast<double>(waves.foam), 0.0) * kWhitecapCoefficient * core::Pow(std::max(static_cast<double>(waves.windSpeed), 0.0), kWhitecapPower), kWhitecapMost);
	double choppiness = std::max(static_cast<double>(waves.choppiness), 0.0);
	auto bands = FoamBands(data);
	if (coverage <= 0.0 || choppiness <= 0.0 || std::ranges::all_of(bands, [](const BandSlopes& band) { return band.variance <= 0.0; }))
		return kNoWhitecaps;
	// (the coverage grows with a threshold over 0: from none at 0, where the folded surface's is under none, to all far over the
	// Jacobians. bisected on its log's error a few steps, then the false position's, Illinois's, which halves the side's error
	// that stays)
	constexpr int kBisectionStepCount = 8;
	constexpr int kMostStepCount = 24;
	constexpr double kClose = 1e-5;
	auto error = [&](double threshold) { return core::Log2(std::max(FoamCoverage(bands, choppiness, threshold), 1e-300) / coverage); };
	double low = 0.0;
	double high = 3.0;
	double lowError = error(low);
	double highError = error(high);
	if (lowError >= 0.0 || highError <= 0.0)
		return static_cast<float>(lowError >= 0.0 ? low : high);
	for (int stepIt = 0; stepIt < kBisectionStepCount; stepIt++)
	{
		double middle = 0.5 * (low + high);
		double middleError = error(middle);
		if (middleError < 0.0)
			std::tie(low, lowError) = std::pair{middle, middleError};
		else
			std::tie(high, highError) = std::pair{middle, middleError};
	}
	int side = 0;
	for (int stepIt = 0; stepIt < kMostStepCount; stepIt++)
	{
		double guess = ((low * highError) - (high * lowError)) / (highError - lowError);
		double guessError = error(guess);
		if (std::abs(guessError) < kClose || high - low < kClose * kClose)
			return static_cast<float>(guess);
		if (guessError < 0.0)
		{
			std::tie(low, lowError) = std::pair{guess, guessError};
			highError *= side < 0 ? 0.5 : 1.0;
			side = -1;
		}
		else
		{
			std::tie(high, highError) = std::pair{guess, guessError};
			lowError *= side > 0 ? 0.5 : 1.0;
			side = 1;
		}
	}
	ENSUREF(false, "the whitecaps' threshold didn't come within {} of the coverage's log in {} steps", kClose, kMostStepCount);
	return static_cast<float>(0.5 * (low + high));
}


uint32_t FoamCascadeCount(const OceanData& data)
{
	uint32_t count = 0;
	while (count < SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT && data.waves.bandLow[count] < data.whitecapWaveNumber)
		count++;
	return count;
}

uint32_t WhitecapCut(const OceanData& data)
{
	for (uint32_t cascadeIt = 0; cascadeIt < FoamCascadeCount(data); cascadeIt++)
		if (data.whitecapWaveNumber < data.waves.bandHigh[cascadeIt])
			return cascadeIt;
	return SHADER_TYPES_OCEAN_CASCADE_COUNT;
}

std::array<BandSlopes, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> FoamBands(const OceanData& data)
{
	std::array<BandSlopes, SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT> bands{};
	for (uint32_t cascadeIt = 0; cascadeIt < FoamCascadeCount(data); cascadeIt++)
		bands[cascadeIt] = SlopesOver(data, data.waves.bandLow[cascadeIt], std::min(data.waves.bandHigh[cascadeIt], data.whitecapWaveNumber));
	return bands;
}

double FoamLife(const BandSlopes& band)
{
	return band.frequency > 0.0 ? kFoamPeriods * 2.0 * std::numbers::pi / band.frequency : 0.0;
}

double BreakingSpeed(const BandSlopes& band)
{
	return band.frequency > 0.0 ? kGravity / band.frequency : 0.0;
}

void SetTime(OceanData& data, double time, float step)
{
	// whole steps of the period, and what is left of one as a share of the period
	constexpr double kStepsPerSecond = SHADER_TYPES_OCEAN_TIME_STEPS / SHADER_TYPES_OCEAN_PERIOD;
	double steps = std::floor(time * kStepsPerSecond);
	double wrapped = std::fmod(steps, static_cast<double>(SHADER_TYPES_OCEAN_TIME_STEPS));
	data.waves.timeSteps = static_cast<uint32_t>(wrapped < 0.0 ? wrapped + SHADER_TYPES_OCEAN_TIME_STEPS : wrapped);
	data.waves.timeRest = static_cast<float>((time * kStepsPerSecond - steps) / SHADER_TYPES_OCEAN_TIME_STEPS);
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
	double underPure = (kPureWaterReflectance[0] + (kPureWaterReflectance[1] * pure)) * pure;
	double under = underPure + ((kParticleReflectance[0] + (kParticleReflectance[1] * particles)) * particles);
	return {
		.under = under,
		.pure = underPure,
		.many = kScatteredManyTimes * optics.scattering / (optics.absorption + optics.scattering) * under};
}

double WaterReflectance(const WaterOptics& optics)
{
	// (out through the surface straight up, and the light in through it straight down: the light the surface sends back
	// down from under it is in the fit)
	constexpr double kReflected = (kSeaWaterIndex - 1.0) * (kSeaWaterIndex - 1.0) / ((kSeaWaterIndex + 1.0) * (kSeaWaterIndex + 1.0));
	return WaterLightOf(optics).under * (1.0 - kReflected) * (1.0 - kReflected) / (kSeaWaterIndex * kSeaWaterIndex);
}

namespace
{
// the water's color with this backscattering added (1/m, the same at every wavelength; see WaterColor)
std::array<float, 3> WaterColorWith(size_t water, double backscattering)
{
	std::array<double, 3> reflectance{};
	for (size_t sampleIt = 0; sampleIt < kWaterSampleCount; sampleIt++)
	{
		auto optics = WaterOpticsAt(water, sampleIt);
		optics.scattering += backscattering;
		optics.backscattering += backscattering;
		double above = WaterReflectance(optics);
		for (size_t channelIt = 0; channelIt < 3; channelIt++)
			reflectance[channelIt] += kSpectrumRgb[sampleIt][channelIt] * above;
	}
	// (the bluest waters' red a little under zero, past sRGB's gamut, taken as none)
	std::array<float, 3> color{};
	for (size_t channelIt = 0; channelIt < 3; channelIt++)
		color[channelIt] = static_cast<float>(std::max(reflectance[channelIt], 0.0) * std::numbers::pi / (1.0 - kWaterF0));
	return color;
}
} // namespace

std::array<float, 3> WaterColor(size_t water)
{
	return WaterColorWith(water, 0.0);
}

std::array<float, 3> BubbleWaterColor(size_t water)
{
	return WaterColorWith(water, kBubbleBackscattering);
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
	data.sprayCell = std::max(data.finestSpacings[0], kLeastSprayCell);
	std::ranges::copy(WaterColor(water), data.water);
	std::ranges::copy(BubbleWaterColor(water), data.bubbleWater);
	data.bubbleWater[3] = 0.0F;
	std::array<double, 3> under{};
	std::array<double, 3> pure{};
	std::array<double, 3> many{};
	// (the light's reach: the wavelengths' by their shares of the luminance of the light straight down)
	double reach = 0.0;
	double reachWeight = 0.0;
	static_assert(kWaterSampleCount == SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT);
	for (size_t sampleIt = 0; sampleIt < kWaterSampleCount; sampleIt++)
	{
		auto optics = WaterOpticsAt(water, sampleIt);
		auto light = WaterLightOf(optics);
		double luminance = 0.0;
		for (size_t channelIt = 0; channelIt < 3; channelIt++)
		{
			under[channelIt] += kSpectrumRgb[sampleIt][channelIt] * light.under;
			pure[channelIt] += kSpectrumRgb[sampleIt][channelIt] * light.pure;
			many[channelIt] += kSpectrumRgb[sampleIt][channelIt] * light.many;
			luminance += kLuminance[channelIt] * kSpectrumRgb[sampleIt][channelIt] * light.under;
			data.waterRgb[sampleIt][channelIt] = static_cast<float>(kSpectrumRgb[sampleIt][channelIt]);
		}
		reach += std::max(luminance, 0.0) / (optics.absorption + optics.backscattering);
		reachWeight += std::max(luminance, 0.0);
		// (the wavelength's own, for the reference's paths: see OceanData::waterOptics)
		double attenuation = optics.absorption + optics.scattering;
		data.waterOptics[sampleIt][0] = static_cast<float>(attenuation);
		data.waterOptics[sampleIt][1] = static_cast<float>(optics.scattering / attenuation);
		data.waterOptics[sampleIt][2] = static_cast<float>(std::min(optics.pureScattering / optics.scattering, 1.0));
	}
	data.water[3] = reachWeight > 0.0 ? static_cast<float>(reach / reachWeight) : 0.0F;
	// (none where the color has none: the bluest waters' red)
	for (size_t channelIt = 0; channelIt < 3; channelIt++)
	{
		data.waterPure[channelIt] = under[channelIt] > 0.0 ? static_cast<float>(pure[channelIt] / under[channelIt]) : 0.0F;
		data.waterMany[channelIt] = under[channelIt] > 0.0 ? static_cast<float>(many[channelIt] / under[channelIt]) : 0.0F;
	}
	data.waterPure[3] = 0.0F;
	data.waterMany[3] = 0.0F;
	return levelCount;
}

void SetLight(OceanData& data, const VolumeLight& light, const std::array<float, 2>& eye, float eyeDepth, float floorDepth, size_t water)
{
	constexpr auto kSize = static_cast<float>(SHADER_TYPES_OCEAN_LIGHT_SIZE);
	constexpr uint32_t kLevelCount = SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT;
	data.light = light.index;
	// (the shear: the light refracted at the mean surface goes across as its horizontal part over the water's index, for
	// the root of the rest down)
	constexpr auto kIndex = static_cast<float>(kSeaWaterIndex);
	std::array<float, 2> across{light.toLight[0] / kIndex, light.toLight[2] / kIndex};
	float down = std::sqrt(std::max(1.0F - (across[0] * across[0]) - (across[1] * across[1]), 1e-6F));
	for (size_t axisIt = 0; axisIt < 2; axisIt++)
		data.lightShear[axisIt] = across[axisIt] / down;
	// (each wavelength's luminance in white light, its attenuation along a beam and the particles' scattering within their
	// cone: see OceanSeenOptics)
	std::array<double, kWaterSampleCount> luminances{};
	std::array<double, kWaterSampleCount> attenuations{};
	std::array<double, kWaterSampleCount> cones{};
	for (size_t sampleIt = 0; sampleIt < kWaterSampleCount; sampleIt++)
	{
		auto optics = WaterOpticsAt(water, sampleIt);
		for (size_t channelIt = 0; channelIt < 3; channelIt++)
			luminances[sampleIt] += kLuminance[channelIt] * kSpectrumRgb[sampleIt][channelIt];
		luminances[sampleIt] = std::max(luminances[sampleIt], 0.0);
		cones[sampleIt] = kParticleConeShare * (optics.scattering - optics.pureScattering);
		attenuations[sampleIt] = optics.absorption + optics.scattering - cones[sampleIt];
	}
	// (the light's disk refracted, its angles narrowed by the index: a disk's variance across, its radius squared over 4)
	double disk = light.radius / kSeaWaterIndex;
	// the levels from the outermost in: each a quarter as wide as the one around it, as deep at most (its beams wander
	// across as far down as they go, within its grid's margin), its first slice a texel under the mean level
	float bottom = floorDepth > 0.0F ? std::min(floorDepth, kLightDepth) : kLightDepth;
	for (uint32_t levelIt = kLevelCount; levelIt-- > 0;)
	{
		float width = kLightWidth / static_cast<float>(1U << (2U * (kLevelCount - 1U - levelIt)));
		float texel = width / kSize;
		bottom = std::max(std::min(bottom, kLightDepth * width / kLightWidth), 2.0F * texel);
		auto& level = data.lightLevels[levelIt];
		float depth = std::clamp(eyeDepth, texel, bottom);
		for (size_t axisIt = 0; axisIt < 2; axisIt++)
			level[axisIt] = (std::floor((eye[axisIt] + (data.lightShear[axisIt] * depth)) / texel) - (kSize / 2.0F)) * texel;
		level[2] = texel;
		level[3] = bottom;
		for (uint32_t sliceIt = 0; sliceIt < SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT; sliceIt++)
		{
			double share = static_cast<double>(sliceIt) / (SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT - 1);
			double length = (texel + ((bottom - texel) * share * share)) / down;
			double beam = 0.0;
			double sharp = 0.0;
			double spread = 0.0;
			for (size_t sampleIt = 0; sampleIt < kWaterSampleCount; sampleIt++)
			{
				double left = luminances[sampleIt] * core::Exp(-attenuations[sampleIt] * length);
				beam += left;
				sharp += left * core::Exp(-cones[sampleIt] * length);
				spread += left * cones[sampleIt] * (0.5 * kParticleConeAngleSquare) * length * length * length / 3.0;
			}
			double sun = 0.25 * (length * disk) * (length * disk);
			double halo = beam - sharp > 1e-12 ? spread / (beam - sharp) : 0.0;
			auto& blur = data.lightBlurs[(levelIt * SHADER_TYPES_OCEAN_LIGHT_SLICE_COUNT) + sliceIt];
			blur[0] = static_cast<float>(std::sqrt(sun) / texel);
			blur[1] = static_cast<float>(std::sqrt(sun + halo) / texel);
			blur[2] = beam > 0.0 ? static_cast<float>(sharp / beam) : 1.0F;
			blur[3] = 0.0F;
		}
	}
}
} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE::ocean
