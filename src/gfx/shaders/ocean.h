// the ocean's waves (docs/ocean-plan.md, see OceanData): a sea of oceanographic spectra (Horvath 2015's: JONSWAP and TMA, spread
// by frequency, and a swell of its own) drawn as random waves in SHADER_TYPES_OCEAN_CASCADE_COUNT square patches that repeat,
// each holding a band of wave numbers, evolved by their dispersion and brought back from wave numbers to the sea by inverse
// FFTs (Tessendorf 2001), with the horizontal displacement that sharpens the crests. pure functions over OceanData, included by
// ocean.slang (the gpu's kernels) and by the cpu's checks (src/tools/oceankernels.slang): no bindings

// gravity (m/s^2), and the surface tension over the water's density (m^3/s^2: seawater's, 0.074 N/m over 1025 kg/m^3), which
// speeds the waves of a few centimeters
static const float kOceanGravity = 9.81;
static const float kOceanSurfaceTension = 7.2e-5;
static const float kOceanPi = 3.14159265358979;

// a cascade's wave vector at a texel (rad/m): its spectrum is centered, the texel SHADER_TYPES_OCEAN_SIZE / 2 each way k = 0,
// in steps of 2 pi over its patch's size (so its inverse FFT's results take (-1)^(x + y), see OceanResolve)
float2 OceanWaveVector(uint2 texel, uint size, float patchSize)
{
	return (float2(texel) - float(size / 2u)) * (2.0 * kOceanPi / patchSize);
}

// the angular frequency of a wave of wave number k (rad/m, above 0) over water depth deep (m; 0: deep), and its derivative
// along k: gravity's and the surface tension's dispersion, slowed by the bottom (Horvath 2015, eq. 4 to 6)
float2 OceanDispersion(float k, float depth)
{
	float tension = kOceanSurfaceTension * k * k;
	float bottom = 1.0;
	float bottomSlope = 0.0;
	if (depth > 0.0)
	{
		// (tanh is 1 to a float's precision past 10)
		float kh = min(k * depth, 10.0);
		bottom = tanh(kh);
		float c = cosh(kh);
		bottomSlope = depth / (c * c);
	}
	float omega = sqrt(k * (kOceanGravity + tension) * bottom);
	float slope = ((kOceanGravity + 3.0 * tension) * bottom + k * (kOceanGravity + tension) * bottomSlope) / (2.0 * omega);
	return float2(omega, slope);
}

// JONSWAP (Hasselmann et al. 1973): the variance of the sea's height per angular frequency (m^2 s) of a sea of energy alpha whose
// peak is at angular frequency peak (rad/s), enhanced there by gamma (3.3 for the wind's young sea; 1: Pierson-Moskowitz's)
float OceanJonswap(float omega, float alpha, float peak, float gamma)
{
	float p = peak / omega;
	float p4 = p * p * p * p;
	// (nothing of it so far below the peak, and no float's infinity)
	if (p4 > 64.0)
		return 0.0;
	float sigma = omega <= peak ? 0.07 : 0.09;
	float d = (omega - peak) / (sigma * peak);
	float enhancement = pow(gamma, exp(-0.5 * d * d));
	float o2 = omega * omega;
	return alpha * kOceanGravity * kOceanGravity / (o2 * o2 * omega) * exp(-1.25 * p4) * enhancement;
}

// TMA's factor (Bouws et al. 1985, Thompson and Vincent's approximation, Horvath 2015, eq. 29): what a depth of water (m; 0:
// deep) leaves of a deep sea's spectrum at an angular frequency
float OceanTma(float omega, float depth)
{
	if (depth <= 0.0)
		return 1.0;
	float wh = omega * sqrt(depth / kOceanGravity);
	if (wh <= 1.0)
		return 0.5 * wh * wh;
	if (wh < 2.0)
		return 1.0 - 0.5 * (2.0 - wh) * (2.0 - wh);
	return 1.0;
}

// the wind's sea's spread over directions (Donelan, Hamilton and Hui 1985 with Banner 1990's tail, Horvath 2015, eq. 38 and 39):
// per radian at an angle from the wind (-pi to pi), at an angular frequency, its peak's peak. a unit integral over the angles
float OceanWindSpread(float theta, float omega, float peak)
{
	float r = omega / peak;
	float beta;
	if (r < 0.95)
		beta = 2.61 * pow(r, 1.3);
	else if (r < 1.6)
		beta = 2.28 * pow(r, -0.65);
	else
		beta = pow(10.0, -0.4 + 0.8393 * exp(-0.567 * log(r * r)));
	// (far below the peak, all but uniform: 1 / 2pi, and no 0 / 0)
	beta = max(beta, 1e-3);
	float c = cosh(beta * theta);
	return beta / (2.0 * tanh(beta * kOceanPi) * c * c);
}

// the log of the gamma function, for x of 1 and up: Stirling's series past a shift by 3 (within 1e-7 there)
float OceanLnGamma(float x)
{
	float z = x + 3.0;
	float z2 = z * z;
	float series = (1.0 / 12.0 - (1.0 / 360.0 - 1.0 / (1260.0 * z2)) / z2) / z;
	return (z - 0.5) * log(z) - z + 0.918938533 + series - log(x * (x + 1.0) * (x + 2.0));
}

// the swell's spread over directions: cos^2s of half the angle from its direction (Longuet-Higgins et al. 1963, Horvath 2015,
// eq. 36 and 37), s narrowing toward the peak as Mitsuyasu et al. 1975 measured, peakS at it: per radian, a unit integral over
// the angles (-pi to pi)
float OceanSwellSpread(float theta, float omega, float peak, float peakS)
{
	float r = omega / peak;
	float s = peakS * (r < 1.0 ? pow(r, 5.0) : pow(r, -2.5));
	// Q(s) = 2^(2s) Gamma(s + 1)^2 / (2 pi Gamma(2s + 1)), the cosine's power's normalization, by logs (Gamma(151) is past
	// a float)
	float lnQ = 2.0 * s * 0.693147181 + 2.0 * OceanLnGamma(s + 1.0) - 1.837877066 - OceanLnGamma(2.0 * s + 1.0);
	float c = max(abs(cos(0.5 * theta)), 1e-20);
	return exp(lnQ + 2.0 * s * log(c));
}

// the wind's sea's short waves (ocean::Waves::chop): how many times JONSWAP's energy its waves hold at so many times its peak's
// frequency. JONSWAP's own up to kOceanChopPeaks.x of them, chop times it from its y on (smoothly between), so the tail falls
// as JONSWAP's does, at a level of its own: JONSWAP's one alpha is fitted to the energy at the peak, and its tail leaves the
// waves that ride the dominant ones low and round; steeper, they are the sharp crests that crowd a sea under a hard wind
static const float2 kOceanChopPeaks = float2(2.0, 4.0);
float OceanChop(float peaks, float chop)
{
	return 1.0 + (chop - 1.0) * smoothstep(kOceanChopPeaks.x, kOceanChopPeaks.y, peaks);
}

// the sea's directional spectrum at a wave vector (rad/m, not 0): the variance of its height per unit area of wave vectors (m^4),
// the wind's sea's (its short waves' by its chop) and the swell's, each by its angular frequency's spectrum, its spread and
// the change of variables from (omega, theta) to k (d omega / dk over k)
float OceanSpectrum(OceanData ocean, float2 k)
{
	float kLength = length(k);
	float2 dispersion = OceanDispersion(kLength, ocean.windSpectrum.w);
	float omega = dispersion.x;
	float jacobian = dispersion.y / kLength;
	float tma = OceanTma(omega, ocean.windSpectrum.w);
	float2 direction = k / kLength;
	float spectrum = 0.0;
	if (ocean.windSpectrum.x > 0.0)
	{
		float theta = atan2(direction.y * ocean.wind.x - direction.x * ocean.wind.y, dot(direction, ocean.wind.xy));
		spectrum += OceanJonswap(omega, ocean.windSpectrum.x, ocean.windSpectrum.y, ocean.windSpectrum.z) *
					OceanWindSpread(theta, omega, ocean.windSpectrum.y) * OceanChop(omega / ocean.windSpectrum.y, ocean.swellShape.z);
	}
	if (ocean.swell.z > 0.0)
	{
		float theta = atan2(direction.y * ocean.swell.x - direction.x * ocean.swell.y, dot(direction, ocean.swell.xy));
		spectrum += OceanJonswap(omega, ocean.swell.z, ocean.swell.w, ocean.swellShape.x) *
					OceanSwellSpread(theta, omega, ocean.swell.w, ocean.swellShape.y);
	}
	return spectrum * tma * jacobian;
}

// a cascade's mean square amplitude at a texel (m^2: E|h0|^2, half its share of the height's variance, the other half its
// mirror's): half the spectrum's integral over the texel's cell (dk each way about its wave vector) within the cascade's band
// (bandLow <= |k| < bandHigh), by kOceanCellSampleCount points each way; 0 at k = 0, and on the first row and column, the
// Nyquist frequency's, which has no mirror. the cell's integral, not the spectrum at its middle times its area: a coarse
// cascade's cells about the peak (its band beginning near it) differ a lot, and the band's circle cuts them, so that the middle's
// alone took a share of the sea's variance that went by where the texels fell, by the wind's direction (aligned with the rows,
// 11% more in the second cascade). so every cell's share is the spectrum's over it, the cascades' bands together hold the
// whole, whatever the wind's direction
static const uint kOceanCellSampleCount = 8u;
float OceanAmplitude2(OceanData ocean, uint cascade, uint2 texel, uint size)
{
	if (texel.x == 0u || texel.y == 0u)
		return 0.0;
	float patchSize = ocean.cascadeSizes[cascade];
	float2 k = OceanWaveVector(texel, size, patchSize);
	float kLength = length(k);
	float dk = 2.0 * kOceanPi / patchSize;
	// (a cell reaches half its diagonal from its middle)
	float reach = 0.70710678 * dk;
	if (kLength <= 0.0 || kLength + reach < ocean.bandLow[cascade] || kLength - reach >= ocean.bandHigh[cascade])
		return 0.0;
	float sum = 0.0;
	for (uint y = 0u; y < kOceanCellSampleCount; y++)
		for (uint x = 0u; x < kOceanCellSampleCount; x++)
		{
			float2 at = k + ((float2(x, y) + 0.5) / float(kOceanCellSampleCount) - 0.5) * dk;
			float atLength = length(at);
			if (atLength >= ocean.bandLow[cascade] && atLength < ocean.bandHigh[cascade])
				sum += OceanSpectrum(ocean, at);
		}
	return 0.5 * sum / float(kOceanCellSampleCount * kOceanCellSampleCount) * dk * dk;
}

// three random words of three (pcg3d, Jarzynski and Olano 2020)
uint3 OceanPcg3d(uint3 v)
{
	v = v * 1664525u + 1013904223u;
	v.x += v.y * v.z;
	v.y += v.z * v.x;
	v.z += v.x * v.y;
	v ^= v >> 16u;
	v.x += v.y * v.z;
	v.y += v.z * v.x;
	v.z += v.x * v.y;
	return v;
}

// two independent standard normal deviates per texel and cascade (OceanPcg3d, then Box-Muller): the sea's waves' random
// amplitudes and phases, the same every run
float2 OceanGaussian(uint2 texel, uint cascade)
{
	uint3 v = OceanPcg3d(uint3(texel, cascade));
	float u1 = (float(v.x >> 8u) + 0.5) * (1.0 / 16777216.0);
	float u2 = float(v.y >> 8u) * (1.0 / 16777216.0);
	float r = sqrt(-2.0 * log(u1));
	float angle = 2.0 * kOceanPi * u2;
	return r * float2(cos(angle), sin(angle));
}

// a cascade's initial complex amplitude at a texel (Tessendorf's h0(k)): complex normal, of mean square OceanAmplitude2
float2 OceanInitial(OceanData ocean, uint cascade, uint2 texel, uint size)
{
	return OceanGaussian(texel, cascade) * sqrt(0.5 * OceanAmplitude2(ocean, cascade, texel, size));
}

// the texel of the opposite wave vector (-k), in a spectrum SHADER_TYPES_OCEAN_SIZE wide
uint2 OceanMirror(uint2 texel, uint size)
{
	return (size - texel) % size;
}

// how many turns of its phase a wave of angular frequency omega has made at the time (OceanData::timeSteps, timeRest), modulo
// 1: its frequency a whole multiple n of the period's (2 pi / SHADER_TYPES_OCEAN_PERIOD, so that the sea repeats over it), its
// turns n times the time over the period, its whole steps' share exact in integers
float OceanPhase(float omega, uint timeSteps, float timeRest)
{
	uint n = uint(omega * (SHADER_TYPES_OCEAN_PERIOD / (2.0 * kOceanPi)) + 0.5);
	float steps = float((n * timeSteps) & (SHADER_TYPES_OCEAN_TIME_STEPS - 1u)) * (1.0 / float(SHADER_TYPES_OCEAN_TIME_STEPS));
	return frac(steps + float(n) * timeRest);
}

float2 OceanMultiply(float2 a, float2 b)
{
	return float2(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x);
}

// i times a complex number
float2 OceanI(float2 a)
{
	return float2(-a.y, a.x);
}

// the four complex fields a texel's inverse FFTs take (SHADER_TYPES_OCEAN_FIELD_COUNT): the spectra of the surface's eight real
// fields, two each, the second times i (an inverse FFT of a + ib, a and b Hermitian, is the real a's plus i times the real b's):
// the height and the displacement along x; along z and the height's slope along x; the slope along z and the displacement along
// x's derivative along x; along z's along z and along x's along z
struct OceanFields
{
	float2 fields[SHADER_TYPES_OCEAN_FIELD_COUNT];
};

// a texel's fields at the time: its wave (h0, its initial amplitude) travelling along k and its mirror's (h0Mirror, conj(h0(-k)))
// against it, each turned by its phase (Tessendorf 2001, eq. 43), and the derivatives of the height and of the horizontal
// displacement, choppiness times i k / |k| times the height (as a Gerstner wave's: toward the crests, which it sharpens)
OceanFields OceanEvolve(OceanData ocean, float2 k, float2 h0, float2 h0Mirror)
{
	OceanFields result;
	float kLength = length(k);
	if (kLength <= 0.0)
	{
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			result.fields[fieldIt] = float2(0.0, 0.0);
		return result;
	}
	float omega = OceanDispersion(kLength, ocean.windSpectrum.w).x;
	float angle = 2.0 * kOceanPi * OceanPhase(omega, ocean.timeSteps, ocean.timeRest);
	float2 turn = float2(cos(angle), sin(angle));
	float2 h = OceanMultiply(h0, float2(turn.x, -turn.y)) + OceanMultiply(h0Mirror, turn);
	float2 direction = k / kLength;
	float lambda = ocean.choppiness;
	float2 dx = OceanI(h) * (lambda * direction.x);
	float2 dz = OceanI(h) * (lambda * direction.y);
	float2 hx = OceanI(h) * k.x;
	float2 hz = OceanI(h) * k.y;
	float2 dxx = h * (-lambda * k.x * direction.x);
	float2 dzz = h * (-lambda * k.y * direction.y);
	float2 dxz = h * (-lambda * k.x * direction.y);
	result.fields[0] = h + OceanI(dx);
	result.fields[1] = dz + OceanI(hx);
	result.fields[2] = hz + OceanI(dxx);
	result.fields[3] = dzz + OceanI(dxz);
	return result;
}

// one butterfly of a stage of an inverse FFT (Stockham's radix 2, as Govindaraju et al. 2008 lay it out): from the stage's
// sources j and j + size / 2 (a and b) into its destinations OceanButterflyDestination(j, span) and that + span (first and
// second), the stages' spans 1, 2, 4 ... size / 2, each from the last's destinations. unnormalized: x_j = sum of X_k
// e^(2 pi i jk / size)
void OceanButterfly(uint j, uint span, float2 a, float2 b, out float2 first, out float2 second)
{
	uint k = j & (span - 1u);
	float angle = kOceanPi * float(k) / float(span);
	float2 twiddled = OceanMultiply(b, float2(cos(angle), sin(angle)));
	first = a + twiddled;
	second = a - twiddled;
}

uint OceanButterflyDestination(uint j, uint span)
{
	uint k = j & (span - 1u);
	return ((j - k) << 1u) + k;
}

// a texel's surface from its fields' inverse FFTs (centered spectra: each times (-1)^(x + y)): its displacement (along x, up,
// along z: m), the height's slopes along x and z, the horizontal displacement's derivatives along x of its x, along z of its z,
// and along z of its x (= along x of its z)
struct OceanSurface
{
	float3 displacement;
	float2 slope;
	float3 derivatives;
};

OceanSurface OceanResolve(uint2 texel, OceanFields fft)
{
	float sign = ((texel.x + texel.y) & 1u) != 0u ? -1.0 : 1.0;
	OceanSurface surface;
	surface.displacement = sign * float3(fft.fields[0].y, fft.fields[0].x, fft.fields[1].x);
	surface.slope = sign * float2(fft.fields[1].y, fft.fields[2].x);
	surface.derivatives = sign * float3(fft.fields[2].y, fft.fields[3].x, fft.fields[3].y);
	return surface;
}

// the Jacobian of the horizontal displacement (Tessendorf 2001, eq. 46): the share of its area a patch of the surface keeps, under
// 0 where the surface folds over itself (a crest breaking)
float OceanJacobian(float3 derivatives)
{
	return (1.0 + derivatives.x) * (1.0 + derivatives.y) - derivatives.z * derivatives.z;
}

// erfc(z) e^(z^2) for z at least 0 (Abramowitz and Stegun's 7.1.26: erfc within 1.5e-7), so that a tail times an exponential
// can be taken as one exponential
float OceanErfcScaled(float z)
{
	float t = 1.0 / (1.0 + 0.3275911 * z);
	return t * (0.254829592 + t * (-0.284496736 + t * (1.421413741 + t * (-1.453152027 + t * 1.061405429))));
}

// the standard normal distribution's cumulative at x
float OceanNormalCdf(float x)
{
	float z = abs(x) * 0.70710678;
	float tail = 0.5 * OceanErfcScaled(z) * exp(-z * z);
	return x < 0.0 ? tail : 1.0 - tail;
}

// the standard normal distribution's density at x
float OceanNormalPdf(float x)
{
	return 0.39894228 * exp(-0.5 * x * x);
}

// the standard normal distribution's quantile at p (Tukey's lambda of 0.14: within 0.05 of it from 0.1% to 99.9%)
float OceanNormalQuantile(float p)
{
	return 4.91 * (pow(p, 0.14) - pow(1.0 - p, 0.14));
}

// a sea whose slopes are Gaussian and alike every way: its divergence X normal of a variance, its Jacobian (1 + X/2)^2 - E, E
// the rest of the second order ((Dxx - Dzz)^2 / 4 + Dxz^2), exponential of mean the variance over 4 and independent of X, so
// that its mean is 1. under a threshold: its share (x, the mean over X of min(1, exp(-4 ((1 + X/2)^2 - threshold) /
// variance))), and its area's (y, the mean of the Jacobian where it is under the threshold: the share of the surface as the
// waves move it, which a view from over it sees and photographs of the sea measure), in closed form: X where (1 + X/2)^2 is
// under the threshold, and the rest a Gaussian of variance / 3 about -4/3 on either side, each tail's exponential folded into
// its own so that nothing overflows (the area's: where X is inside, the mean of (1 + X/2)^2 less E's; in the tails, the
// threshold less E's mean, E's tail over what it must reach being E's again)
float2 OceanWhitecapShares(float threshold, float variance)
{
	float v = max(variance, 1e-8);
	float s = sqrt(v);
	if (threshold <= 0.0)
	{
		float tails = exp((4.0 * threshold - 4.0 / 3.0) / v) * 0.57735027;
		return float2(tails, (threshold - 0.25 * v) * tails);
	}
	float r = sqrt(threshold);
	float a = (-2.0 * r - 2.0) / s;
	float b = (2.0 * r - 2.0) / s;
	float inside = OceanNormalCdf(b) - OceanNormalCdf(a);
	float lower = (2.0 * r + 2.0 / 3.0) * 1.7320508 / s;
	float left = 0.5 * OceanErfcScaled(lower * 0.70710678) * exp(-2.0 * (r + 1.0) * (r + 1.0) / v);
	float upper = (2.0 * r - 2.0 / 3.0) * 1.7320508 / s;
	float right = upper >= 0.0 ? 0.5 * OceanErfcScaled(upper * 0.70710678) * exp(-2.0 * (r - 1.0) * (r - 1.0) / v)
							   : exp((4.0 * threshold - 4.0 / 3.0) / v) * (1.0 - 0.5 * OceanErfcScaled(-upper * 0.70710678) * exp(-0.5 * upper * upper));
	float tails = (left + right) * 0.57735027;
	float insideArea = inside + 0.5 * s * ((1.0 - r) * OceanNormalPdf(a) - (1.0 + r) * OceanNormalPdf(b));
	return float2(saturate(inside + tails), insideArea + (threshold - 0.25 * v) * tails);
}

// whether a cascade breaks into foam (see SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT): one of the first so many, whose band holds
// waves longer than the whitecap scale (OceanData::whitecapWaveNumber; as ocean::FoamCascadeCount counts them)
bool OceanBreaks(OceanData ocean, uint cascade)
{
	return cascade < SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT && ocean.bandLow[cascade] < ocean.whitecapWaveNumber;
}

// the cascade that breaks into foam whose band the whitecap scale cuts (its waves from bandLow to the scale's wave number
// break, those on to bandHigh don't), whose whitecaps' derivatives are transformed apart (see ComputeOceanRows);
// SHADER_TYPES_OCEAN_CASCADE_COUNT where it cuts none (the scale on a band's end, or past the cascades that break)
uint OceanWhitecapCut(OceanData ocean)
{
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT; cascade++)
		if (OceanBreaks(ocean, cascade) && ocean.whitecapWaveNumber < ocean.bandHigh[cascade])
			return cascade;
	return SHADER_TYPES_OCEAN_CASCADE_COUNT;
}

// the share of a pixel of the sea whitecaps cover (Dupuy and Bruneton 2012): the surface is foam where its Jacobian is under
// the threshold (OceanData::whitecapThreshold). over the pixel's footprint its Jacobian is the one its filtered derivatives
// make (jacobian) and what the footprint averages away, OceanWhitecapShares' sea of the variance of the divergence it
// averages away (each cascade's mean square less its mean squared, from the mips) less its mean, 1. the pixel sees the
// surface as the waves move it, where each part of the footprint has its Jacobian's share: of that, the share whose
// Jacobian is under the threshold. near, the surface is foam or not; far off, its coverage is the sea's. a surface folded
// over, or nearly, is foam where any is
float OceanWhitecaps(float threshold, float jacobian, float variance)
{
	if (jacobian <= 0.05)
		return jacobian < threshold ? 1.0 : 0.0;
	float2 shares = OceanWhitecapShares(threshold - jacobian + 1.0, variance);
	return saturate(((jacobian - 1.0) * shares.x + shares.y) / jacobian);
}

// the steps of the time a second (see SHADER_TYPES_OCEAN_TIME_STEPS), which the foam is kept by
static const float kOceanStepsPerSecond = float(SHADER_TYPES_OCEAN_TIME_STEPS) / SHADER_TYPES_OCEAN_PERIOD;

// what is left of foam so long after its whitecap (s) that lasts so long (s, its life): from 1, faded by 1/e over its life,
// less what is left SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS on, so that none is from then on (none where it has no life)
float OceanFoamFade(float age, float life)
{
	if (life <= 0.0)
		return 0.0;
	float end = exp(-float(SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS) / (kOceanStepsPerSecond * life));
	return saturate((exp(-age / life) - end) / (1.0 - end));
}

// how foam spreads as it ages (see OceanFoamCover, OceanPixelAt): the middle's spread over kOceanFoamSpread.x texels of its
// cascade and the old's over kOceanFoamSpread.y (across the wind; along it kOceanFoamStreak times that), so that a whitecap's
// foam spreads and streaks along the wind, thinner, as it goes
static const float2 kOceanFoamSpread = float2(2.0, 6.0);
static const float kOceanFoamStreak = 2.0;
// how the wind draws foam out along it (see OceanFoamDrawn, OceanPixelAt, OceanLace): not at all up to kOceanFoamDrawnWinds.x
// (m/s at 10 m), wholly from its y (Beaufort's scale: foam blown in streaks from 7, the sea white with dense streaks at 10).
// drawn wholly, a whitecap's young foam is streaks at once, as its aged foam, which spreads 1 + kOceanFoamDrawnSpread times as
// far along the wind (and less across it, over the same area)
static const float2 kOceanFoamDrawnWinds = float2(12.0, 28.0);
static const float kOceanFoamDrawnSpread = 5.0;
// the lace drawn wholly (see OceanLace) is streaks: its cells 1 + kOceanStreakLonger times as long along the wind, its
// threads 1 + kOceanStreakWider times as wide and bent kOceanStreakBend of a cell, covering up to kOceanStreakDensest of the
// surface, along a way that meanders: moved across the wind by up to kOceanStreakMeander.z (m) times a noise of cells its x
// across (m) and its y times that along, and another a third the size, a third as far. and gathered into windrows: its
// patches by kOceanWindrowsShare of two noises of cells kOceanWindrows.x and y across (m), its w times that along (in the
// foam's texture's place, so kOceanFoamStretch times that), the second's kOceanWindrows.z times as strong, and the rest
// the foam's texture, so that the streaks come in bands, lenses along the wind, with ragged ends
static const float kOceanStreakLonger = 20.0;
static const float kOceanStreakWider = 1.0;
static const float kOceanStreakBend = 0.3;
static const float kOceanStreakDensest = 0.9;
static const float3 kOceanStreakMeander = float3(1.1, 5.0, 0.8);
static const float4 kOceanWindrows = float4(1.1, 0.35, 0.8, 6.0);
static const float kOceanWindrowsShare = 0.8;
// and the streaks change: the windrows churn at up to kOceanWindrowsSwirl (radians a second), and a streak's threads' edges
// soften by up to kOceanStreakBlur of their half widths as its foam fades, so that it blurs as it dissolves
static const float kOceanWindrowsSwirl = 0.35;
static const float kOceanStreakBlur = 3.0;
// how far a whitecap's edge is blurred (see OceanPixelAt): its Jacobian taken over a footprint at least so many texels of its
// cascade across, the share its whitecaps cover there, so that its edges are soft and their mean share kept
static const float kOceanWhitecapBlur = 1.0;
// how ragged foam's edges are (see OceanPixelAt): the place its whitecaps and its kept foam are looked up at moved by
// OceanFoamNoise of cells kOceanFoamRaggedSize across (m) times kOceanFoamRagged (m; a fifth of it on average), and by
// another of cells a third that size, a third as far, which keeps their share (the warp's mean area is the place's)
static const float kOceanFoamRagged = 0.4;
static const float kOceanFoamRaggedSize = 1.0;
// how the waves too short to break gather foam (see OceanPixelAt): those shorter than the whitecap scale, but the finest
// cascade's ripples. the dense foam's share (the whitecaps' and their wakes'; not the lace's or the streaks', which a crest
// squeezed into a bright speck that came and went with it, all over a breaker's wake) goes up where they squeeze the
// surface, at their crests, and down where they stretch it, in their troughs: its normal quantile moved by
// kOceanFoamCrests for each unit of their horizontal displacement's divergence (under 0 at the crests). so foam lies along
// the small crests and tears open between them, and goes with them; and the divergence being normal, of a variance the cpu
// knows (OceanData::shorterDivergence), the share's mean over the sea is kept (a normal's cdf of a normal is one), however
// much of the waves a pixel's footprint averages away (crests: this times the divergence over the footprint, and its
// square times the variance the footprint averages away and the whole). only foam thick enough: none of it where the share
// is under kOceanFoamGatherShares.x, all from its y (which keeps the mean as well, the move a function of the share alone), so
// that no crest passing a breaker's thin edge makes a patch that comes and goes
static const float kOceanFoamCrests = 4.0;
static const float2 kOceanFoamGatherShares = float2(0.05, 0.15);
float OceanFoamGathered(float share, float3 crests)
{
	if (share <= 0.001 || share >= 0.999)
		return share;
	float thick = smoothstep(kOceanFoamGatherShares.x, kOceanFoamGatherShares.y, share);
	crests *= float3(thick, thick * thick, thick * thick);
	return OceanNormalCdf((OceanNormalQuantile(share) * sqrt(1.0 + crests.z) - crests.x) / sqrt(1.0 + crests.y));
}

// what a texel's foam covers so many steps of the time since its surface was a whitecap (see ComputeOceanFoamColumns), its
// cascade's foam lasting so long (s, OceanData::foamLives): its share of the surface (OceanFoamFade's) apart by its age, the
// young's (x), the middle's (y) and the old's (z), each age's in turn as the foam ages: the young's from all of it at the
// whitecap to none after its life, the middle's then all of it, the old's all of it after two lives more
// (and w: its fresh foam's, the part of the young's of its first kOceanFoamFresh of a life, the wake just behind the whitecap)
static const float kOceanFoamFresh = 0.25;
float4 OceanFoamCover(float steps, float life)
{
	float age = steps / kOceanStepsPerSecond;
	float lives = life > 0.0 ? age / life : 0.0;
	float young = saturate(1.0 - lives);
	float old = saturate(0.5 * (lives - 1.0));
	return OceanFoamFade(age, life) * float4(young, 1.0 - young - old, old, saturate(1.0 - lives / kOceanFoamFresh));
}
// a breaking wave from above (see OceanPixelAt): a whitecap is whole at its front, a band kOceanFoamFront of its cascade's
// breaking waves' length deep where the surface just ahead (downwind) isn't a whitecap yet, the crest collapsing; behind it,
// in the rest of the whitecap and its fresh foam, the wake: kOceanFoamWake of it dense foam, breaking into clumps over the
// bubbles, the rest lace, swirling
static const float kOceanFoamFront = 0.1;
static const float kOceanFoamWake = 0.7;
// the foam's texture's sizes (OceanFoamDetail's, OceanLace's and its streaks') are for a sea whose whitecap scale
// (OceanData::whitecapWaveNumber's) is this (m): a sea that breaks at a larger scale has clumps, eddies and streaks as much
// larger (see OceanFoam)
static const float kOceanFoamTextureScale = 8.8;

// a lattice of cells at a place (in cells): two gradient noises (Perlin's, quintic) of a gradient at each corner by hash and
// seed, 0 at the corners and within about 0.7 of it, each corner's gradients turning at up to swirl (radians a second of the
// sea's time, OceanData::timeSteps and timeRest), either way by hash (Perlin and Neyret 2001's flow noise: the noise churns
// where it is, as eddies turn the water). measured (each the same, turning or not): its sigma, its density at 0 and its
// gradient's mean length where it is 0 (a cell)
float2 OceanFoamNoise(float2 at, uint seed, float swirl, uint timeSteps, float timeRest)
{
	float2 cell = floor(at);
	float2 local = at - cell;
	int2 corner = int2(cell);
	float2 blend = local * local * local * (local * (local * 6.0 - 15.0) + 10.0);
	float2 values[4];
	[unroll]
	for (uint cornerIt = 0u; cornerIt < 4u; cornerIt++)
	{
		int2 offset = int2(int(cornerIt & 1u), int(cornerIt >> 1u));
		uint3 hash = OceanPcg3d(uint3(asuint(corner + offset), seed));
		float2 angles = float2(hash.xy >> 8u) * (2.0 * kOceanPi / 16777216.0);
		if (swirl > 0.0)
		{
			float rate = swirl * (float(hash.z >> 8u) * (2.0 / 16777216.0) - 1.0);
			angles += (rate < 0.0 ? -2.0 : 2.0) * kOceanPi * OceanPhase(abs(rate), timeSteps, timeRest);
		}
		float2 toward = local - float2(offset);
		values[cornerIt] = float2(dot(float2(cos(angles.x), sin(angles.x)), toward), dot(float2(cos(angles.y), sin(angles.y)), toward));
	}
	return lerp(lerp(values[0], values[1], blend.x), lerp(values[2], values[3], blend.x), blend.y);
}
float2 OceanFoamNoise(float2 at, uint seed)
{
	return OceanFoamNoise(at, seed, 0.0, 0u, 0.0);
}
static const float kOceanNoiseSigma = 0.2157;
static const float kOceanNoiseDensity = 1.651;
static const float kOceanNoiseGradient = 0.920;

// the place foam is looked up at, moved so that its edges are ragged (see kOceanFoamRagged)
float2 OceanFoamRagged(float2 place)
{
	float2 coarse = place / kOceanFoamRaggedSize;
	return place + kOceanFoamRagged * (OceanFoamNoise(coarse, 24u) + OceanFoamNoise(3.0 * float2(0.8 * coarse.x - 0.6 * coarse.y, 0.6 * coarse.x + 0.8 * coarse.y), 25u) / 3.0);
}

// how far more the place a cascade's foam is looked up at is moved (m; see OceanFoamRagged), its texels so far across (m): by
// a noise of cells kOceanFoamRaggedTexel.y texels across times its x texels, where those cells are over three of
// kOceanFoamRaggedSize. a coarse cascade's texels are far larger than the foam's texture, which breaks up the finer ones'
// edges, and filtered between its texels its foam and the bubbles under it would show their straight edges and corners
static const float2 kOceanFoamRaggedTexel = float2(1.0, 1.2);
float2 OceanFoamRaggedTexels(float2 place, float texel, uint cascade)
{
	float cell = kOceanFoamRaggedTexel.y * texel;
	if (cell <= 3.0 * kOceanFoamRaggedSize)
		return 0.0;
	return kOceanFoamRaggedTexel.x * texel * OceanFoamNoise(float2(0.8 * place.x - 0.6 * place.y, 0.6 * place.x + 0.8 * place.y) / cell, 48u + cascade);
}

// the foam's texture (see OceanFoam): kOceanFoamDetailOctaveCount octaves of OceanFoamNoise, the coarsest's cells
// kOceanFoamDetailCell (m across the wind; along it kOceanFoamStretch times that), each next kOceanFoamLacunarity times finer,
// turned, and kOceanFoamPersistence times as strong, down to a few centimeters: the bubbles' clumps and the holes between them.
// foam is where the texture is under a level, softly over kOceanFoamSoftness of its sigma, so that its edges are fuzzy, and
// its whitecaps are never quite whole (kOceanFoamDensest)
static const uint kOceanFoamDetailOctaveCount = 5u;
static const float kOceanFoamDetailCell = 0.6;
static const float kOceanFoamStretch = 1.5;
static const float kOceanFoamLacunarity = 2.13;
static const float kOceanFoamPersistence = 0.8;
static const float kOceanFoamSoftness = 0.5;
static const float kOceanFoamDensest = 0.85;

// the foam's texture at a place (m along the wind, over kOceanFoamStretch, and across it) over a footprint (m): the octaves'
// sum, each octave's faded out as the footprint grows from a quarter of its cells to half, and the variance of what is faded
float2 OceanFoamDetail(float2 at, float footprint)
{
	float2 cells = at / kOceanFoamDetailCell;
	float size = kOceanFoamDetailCell;
	float amplitude = 1.0;
	float sum = 0.0;
	float faded = 0.0;
	[unroll]
	for (uint octave = 0u; octave < kOceanFoamDetailOctaveCount; octave++)
	{
		float kept = saturate(2.0 - 4.0 * footprint / size);
		if (kept > 0.0)
			sum += kept * amplitude * OceanFoamNoise(cells, 32u + octave).x;
		faded += (1.0 - kept * kept) * amplitude * amplitude;
		cells = kOceanFoamLacunarity * float2(0.8 * cells.x - 0.6 * cells.y, 0.6 * cells.x + 0.8 * cells.y);
		size /= kOceanFoamLacunarity;
		amplitude *= kOceanFoamPersistence;
	}
	return float2(sum, faded * kOceanNoiseSigma * kOceanNoiseSigma);
}

// the share of a place foam covers where it covers a share of the surface about it, by the foam's texture there
// (OceanFoamDetail's): foam where the texture is under the level whose share that is, a normal's quantile of the texture's
// sigma and its softness's (the octaves' sum is within 0.7% of a normal), softly by what the footprint resolves of it, so
// that the share's mean is kept however much of the texture a pixel resolves: thick foam whole but for pinholes, thinner
// foam breaking into clumps and wisps with soft edges, and none
// the variance of the foam's texture (OceanFoamDetail's sum, all its octaves kept)
float OceanFoamDetailVariance()
{
	const float persistence2 = kOceanFoamPersistence * kOceanFoamPersistence;
	return kOceanNoiseSigma * kOceanNoiseSigma * (1.0 - pow(persistence2, float(kOceanFoamDetailOctaveCount))) / (1.0 - persistence2);
}
float OceanFoamDissolve(float share, float2 detail)
{
	if (share <= 0.0)
		return 0.0;
	float variance = OceanFoamDetailVariance();
	float soft = kOceanFoamSoftness * kOceanFoamSoftness * variance;
	float level = OceanNormalQuantile(min(share, kOceanFoamDensest)) * sqrt(variance + soft);
	return OceanNormalCdf((level - detail.x) / sqrt(detail.y + soft));
}

// the lace aged foam leaves (see OceanLace): threads where a noise (OceanFoamNoise's) crosses 0, the coarse's cells and
// the fine's kOceanLaceCells' (m across the wind, along it kOceanFoamStretch times that), bent by another
// of cells kOceanLaceBendSize of theirs by up to kOceanLaceBend cells and wrinkled by kOceanLaceWrinkle times the foam's
// texture, kOceanLaceWidth's wide (m) and softly by kOceanLaceSoftness of their half widths: thin, curled threads, broken
// into pieces (in patches that cover at most kOceanLaceDensest of the surface, the threads at most kOceanLaceWidest times
// as wide), and swirling: the bends' noise churning at up to kOceanLaceSwirl (radians a second), the threads' at half that;
// and how much light they block, thin foam
static const float2 kOceanLaceCells = float2(0.7, 0.25);
static const float2 kOceanLaceWidth = float2(0.04, 0.02);
static const float kOceanLaceBend = 0.8;
static const float kOceanLaceBendSize = 1.0;
static const float kOceanLaceWrinkle = 0.6;
static const float kOceanLaceSoftness = 0.5;
static const float kOceanLaceDensest = 0.6;
static const float kOceanLaceWidest = 2.0;
static const float kOceanLaceSwirl = 0.8;
static const float kOceanLaceOpacity = 0.7;

// the share of a place the lace covers (see OceanFoam) where aged foam covers a share of the surface about it, at a place (as
// OceanFoamDetail's) by the foam's texture there over a footprint (m): its threads, where the texture is under the level of
// as much of them as the share is (OceanFoamDissolve), so that they break up as it fades, widened where it is more. a
// thread's share of the surface its width over the distance between them (where the noise is within its half width of 0,
// that over its gradient); over the footprint its edges filtered, and where it holds many threads their share. drawn out by
// the wind as much as drawn is (0 none, 1 wholly: see kOceanStreakLonger), streaks gathered into windrows. its look (the
// Ocean section's, OceanData::foamTrailBlur and foamTrailCurl): its threads' softness times look.x (0 distinct), and their
// bends and the streaks' meander times look.y (0 straight)
float OceanLace(float2 at, float2 detail, float share, float2 look, float footprint, float drawn, uint timeSteps, float timeRest)
{
	if (share <= 0.0)
		return 0.0;
	float2 widths = kOceanLaceWidth * (1.0 + kOceanStreakWider * drawn);
	float2 threads = widths * (kOceanNoiseGradient * kOceanNoiseDensity) / kOceanLaceCells;
	float all = 1.0 - (1.0 - threads.x) * (1.0 - threads.y);
	float densest = lerp(kOceanLaceDensest, kOceanStreakDensest, drawn);
	float2 patches = detail;
	// (drawn: along the meandering way, the windrows' place and the threads', each stretched along the wind; the patches' field
	// the texture's and the windrows' by their shares of its variance, which it keeps, and of what the footprint fades)
	if (drawn > 0.0)
	{
		float2 bends = float2(at.x / kOceanStreakMeander.y, at.y) / kOceanStreakMeander.x;
		at.y += kOceanStreakMeander.z * look.y * drawn * (OceanFoamNoise(bends, 26u).x + OceanFoamNoise(3.0 * bends, 27u).x / 3.0);
		float2 rows = float2(at.x / kOceanWindrows.w, at.y);
		at.x /= 1.0 + kOceanStreakLonger * drawn;
		float sum = 0.0;
		float faded = 0.0;
		float amplitude = 1.0;
		[unroll]
		for (uint row = 0u; row < 2u; row++)
		{
			float size = kOceanWindrows[row];
			float kept = saturate(2.0 - 4.0 * footprint / size);
			if (kept > 0.0)
				sum += kept * amplitude * OceanFoamNoise(rows / size, 28u + row, kOceanWindrowsSwirl, timeSteps, timeRest).x;
			faded += (1.0 - kept * kept) * amplitude * amplitude;
			amplitude *= kOceanWindrows.z;
		}
		float scale = OceanFoamDetailVariance() / (kOceanNoiseSigma * kOceanNoiseSigma * (1.0 + kOceanWindrows.z * kOceanWindrows.z));
		float gathered = kOceanWindrowsShare * drawn;
		patches = float2(sqrt(1.0 - gathered) * detail.x + sqrt(gathered * scale) * sum, (1.0 - gathered) * detail.y + gathered * scale * faded * kOceanNoiseSigma * kOceanNoiseSigma);
	}
	float patch = OceanFoamDissolve(min(share / all, densest), patches);
	if (patch <= 0.0)
		return 0.0;
	float widen = clamp(share / (all * densest), 1.0, kOceanLaceWidest);
	float softness = look.x * (kOceanLaceSoftness + kOceanStreakBlur * drawn * (1.0 - saturate(share / (all * densest))));
	float bare = 1.0;
	[unroll]
	for (uint octave = 0u; octave < 2u; octave++)
	{
		float size = kOceanLaceCells[octave];
		// (bent, which keeps their share: the bends' mean area is the cells'; the noise's half width, in its own units, by its
		// gradient where it is 0)
		float2 cells = at / size;
		cells += look.y * lerp(kOceanLaceBend, kOceanStreakBend, drawn) * OceanFoamNoise(cells / kOceanLaceBendSize, 16u + octave, kOceanLaceSwirl, timeSteps, timeRest);
		float noise = abs(OceanFoamNoise(cells, 40u + octave, 0.5 * kOceanLaceSwirl, timeSteps, timeRest).x + kOceanLaceWrinkle * detail.x);
		float gradient = kOceanNoiseGradient / size;
		float halfWidth = 0.5 * widths[octave] * gradient * widen;
		float spread = max(sqrt(softness * softness * halfWidth * halfWidth + 0.25 * footprint * footprint * gradient * gradient), 1e-6);
		float covered = OceanNormalCdf((halfWidth - noise) / spread) - OceanNormalCdf((-halfWidth - noise) / spread);
		covered = lerp(threads[octave] * widen, covered, saturate(2.0 - 4.0 * footprint / size));
		bare *= 1.0 - saturate(covered);
	}
	return patch * (1.0 - bare);
}

// how much of the foam the wind draws out along it (0: none, 1: all of it; see kOceanFoamDrawnWinds), blowing so fast (m/s)
float OceanFoamDrawn(float windSpeed)
{
	return saturate((windSpeed - kOceanFoamDrawnWinds.x) / (kOceanFoamDrawnWinds.y - kOceanFoamDrawnWinds.x));
}

// the share of a place on the sea foam covers (see OceanPixelAt), where whitecaps and their fresh foam cover a share of the
// surface about it (dense), the rest of their young foam another (lace) and their aged foam, drawn out by the wind, another
// (streaks), at a place (m across the sea, the undisplaced place, so that its texture moves and stretches with the water) over
// a footprint (m), at the sea's time (OceanData::timeSteps, timeRest), its texture scale times its sizes (the whitecap scale
// over kOceanFoamTextureScale): the dense foam's as its texture dissolves it (OceanFoamDissolve), and the lace's and the
// streaks' threads (OceanLace, of its look), kOceanLaceOpacity of the light through them blocked
float OceanFoam(float2 place, float2 wind, float scale, float dense, float lace, float streaks, float2 look, float footprint, uint timeSteps, float timeRest)
{
	if (dense <= 0.0 && lace <= 0.0 && streaks <= 0.0)
		return 0.0;
	float2 at = float2(dot(place, wind) / kOceanFoamStretch, wind.x * place.y - wind.y * place.x) / scale;
	footprint /= scale;
	float2 detail = OceanFoamDetail(at, footprint);
	float bare = 1.0 - OceanFoamDissolve(dense, detail);
	bare *= 1.0 - kOceanLaceOpacity * OceanLace(at, detail, lace, look, footprint, 0.0, timeSteps, timeRest);
	if (streaks > 0.0)
		bare *= 1.0 - kOceanLaceOpacity * OceanLace(at, detail, streaks, look, footprint, 1.0, timeSteps, timeRest);
	return 1.0 - bare;
}

// the surface's clipmap (docs/ocean-plan.md, step 2; see OceanPlaceVertex): about each view's eye, levels of
// SHADER_TYPES_OCEAN_GRID_SIZE quads each way, level l's spacing the finest's times 2^l, each level leaving out its middle,
// where the one inside it is. the eye's cell at the finest spacing (its place over that spacing, floored) places them all:
// level l's cell is that cell shifted right by l (floored), and the level is centered on the even cell at or below it, so
// that it moves by twice its spacing, where its odd grid points have the next coarser level's places (see OceanSnap) and
// nothing swims. the level inside it, centered on its cell, then covers its quads from a quarter of the way in, one further
// where the cell is odd (OceanLevelHole)

// a level's first grid point (each way: in its spacing, from the world's origin), from the eye's cell at the finest spacing
int2 OceanLevelFirst(int2 eyeCell, uint level)
{
	int2 cell = eyeCell >> int(level);
	return (cell & ~1) - int(SHADER_TYPES_OCEAN_GRID_SIZE / 2u);
}

// a ring's hole (a level past the finest), the quads the level inside it covers: its first each way (the hole is half the
// level's quads each way)
int2 OceanLevelHole(int2 eyeCell, uint level)
{
	int2 cell = eyeCell >> int(level);
	return int(SHADER_TYPES_OCEAN_GRID_SIZE / 4u) + (cell & 1);
}

// a level's quad (each way, from its first grid point) at an index of its draw: the finest level's whole grid, row by row;
// a ring's quads row by row with its hole left out (the rows under it, the hole's rows' quads left and right of it, the
// rows over it), three quarters of the grid's
int2 OceanLevelQuad(uint quad, bool ring, int2 hole)
{
	const uint n = SHADER_TYPES_OCEAN_GRID_SIZE;
	const uint half = n / 2u;
	uint below = ring ? uint(hole.y) * n : n * n;
	if (quad < below)
		return int2(int(quad % n), int(quad / n));
	quad -= below;
	if (quad < half * half)
	{
		int x = int(quad % half);
		return int2(x < hole.x ? x : x + int(half), hole.y + int(quad / half));
	}
	quad -= half * half;
	return int2(int(quad % n), hole.y + int(half) + int(quad / n));
}

// how far a level's grid point goes toward its place in the next coarser level (0 to 1, see OceanSnap), by how far it is from
// the eye (the larger of its distances along x and z, over the level's half size): from three quarters of the way out to
// short of the level's edge, which the eye is at most two of its quads from the middle of, so that each grid point of its
// edge is the coarser level's (with a margin of a quad) and the levels meet without cracks
float OceanMorph(float2 place, float2 eye, float spacing)
{
	const float half = float(SHADER_TYPES_OCEAN_GRID_SIZE / 2u);
	float2 distance = abs(place - eye) / (half * spacing);
	return saturate((max(distance.x, distance.y) - 0.75) / (0.25 - 3.0 / half));
}

// a level's grid point (each way, in its spacing from the world's origin) moved by morph toward its place in the next coarser
// level: its odd coordinates toward the even ones under them, the coarser grid's points, which it reaches at 1 (exactly: a
// level's edge is its neighbor's)
float2 OceanSnap(int2 grid, float morph)
{
	float2 from = float2(grid);
	return from + (float2(grid & ~1) - from) * morph;
}

// the corners of a quad's two triangles (each way, from its first), counter-clockwise seen from above: (0, 0), (0, 1), (1, 1)
// and (0, 0), (1, 1), (1, 0)
int2 OceanQuadCorner(uint corner)
{
	return int2(corner == 2u || corner >= 4u ? 1 : 0, corner == 1u || corner == 2u || corner == 4u ? 1 : 0);
}

// how far the sea's mean surface is below the plane at its level (m), a horizontal distance (m) from where it touches it (the
// world's origin): a sphere of radius radius (m; the form with no difference of large numbers)
float OceanDrop(float distance, float radius)
{
	float d2 = distance * distance;
	return d2 / (radius + sqrt(max(radius * radius - d2, 0.0)));
}

// the shading's lobe for a slope covariance (x: the slope along the world's x squared, y: along z squared, z: their product;
// each a mean): Beckmann's lobe of the same covariance, each principal direction's alpha the root of twice its variance
// (the lights' glitter is Beckmann's of them, BaseLobe; the environment's reflection takes them as GGX's, its filtered
// mips' and its table's), held as KHR_materials_anisotropy holds a stretched lobe: x the roughness (alpha's root)
// across, y the strength that stretches it toward 1 along, zw the direction along (the larger variance's: a unit vector
// along x and z, x's where the lobe is round)
float4 OceanLobe(float3 covariance)
{
	float mean = 0.5 * (covariance.x + covariance.y);
	float difference = 0.5 * (covariance.x - covariance.y);
	float spread = sqrt(difference * difference + covariance.z * covariance.z);
	float alphaAlong = min(sqrt(2.0 * (mean + spread)), 1.0);
	float alphaAcross = min(sqrt(2.0 * max(mean - spread, 0.0)), 1.0);
	// (the larger eigenvalue's eigenvector, of its two forms the longer)
	float2 along = difference >= 0.0 ? float2(difference + spread, covariance.z) : float2(covariance.z, spread - difference);
	along = dot(along, along) > 1e-20 ? normalize(along) : float2(1.0, 0.0);
	float strength = alphaAcross < 1.0 ? sqrt(saturate((alphaAlong - alphaAcross) / (1.0 - alphaAcross))) : 0.0;
	return float4(sqrt(alphaAcross), strength, along);
}

// how far the facets the eye sees of a rough sea lean toward it, on the mean (a slope): the facets' slopes along a direction
// Gaussian of a deviation sigma, each facet counted by the area it shows the eye, whose direction is steepness as far along
// the surface's normal as along that direction (at least 0). sigma / (c + pdf(c) / cdf(c)) at c = steepness / sigma: sigma^2 /
// steepness from high over the sea, 1.25 sigma along the horizon
float OceanSeenSlope(float sigma, float steepness)
{
	float c = steepness / sigma;
	float cdf = OceanNormalCdf(c);
	return sigma * cdf / (c * cdf + OceanNormalPdf(c));
}

// Beckmann's distribution of a lobe's facets' normals (per steradian; in the lobe's frame, z along its normal, the alphas
// along x and y): their slopes Gaussian, as the sea's are (Cox and Munk 1954) and as OceanLobe takes the alphas from
// their covariance. GGX's of the same alphas has tails far longer: of a lobe of alpha 0.25 a fifth of its facets are
// steeper than 0.5, under a fiftieth of Beckmann's, which is glitter wide of the sun's path that the sea doesn't send
float OceanLobeDistribution(float2 alphas, float3 m)
{
	if (m.z <= 0.0)
		return 0.0;
	float z2 = m.z * m.z;
	float slope2 = (m.x * m.x / (alphas.x * alphas.x) + m.y * m.y / (alphas.y * alphas.y)) / z2;
	return exp(-slope2) / (kOceanPi * alphas.x * alphas.y * z2 * z2);
}

// Smith's share of a direction's facets of that lobe that the others don't hide (Walter et al. 2007's: 1 over 1 plus
// lambda, which is (erf(a) - 1) / 2 + exp(-a^2) / (2 a root pi) at a, the direction's steepness over the alpha along
// it), from either side of the lobe's surface
float OceanLobeSeen(float2 alphas, float3 direction)
{
	float z = abs(direction.z);
	if (z <= 0.0)
		return 0.0;
	float across = sqrt(alphas.x * alphas.x * direction.x * direction.x + alphas.y * alphas.y * direction.y * direction.y);
	if (across <= 1e-9 * z)
		return 1.0;
	float a = z / across;
	float lambda = OceanNormalCdf(a * sqrt(2.0)) - 1.0 + exp(-a * a) / (2.0 * a * sqrt(kOceanPi));
	return 1.0 / (1.0 + max(lambda, 0.0));
}

// and of the facets two directions over the lobe's surface both see, the heights they are hidden at taken as one (Heitz
// 2014's height correlated form), which is what a reflection off a height field keeps: a facet low in a trough is hidden
// from both at once, and the two shares' product counts it twice, a tenth too few at grazing angles over a rough sea
float OceanLobeSeenBoth(float2 alphas, float3 first, float3 second)
{
	float2 seen = float2(OceanLobeSeen(alphas, first), OceanLobeSeen(alphas, second));
	if (seen.x <= 0.0 || seen.y <= 0.0)
		return 0.0;
	return 1.0 / (1.0 / seen.x + 1.0 / seen.y - 1.0);
}

// the surface's normal from the sum of the cascades' slopes (x: the height's along x, y: along z, z and w the horizontal
// displacement's derivatives along x of its x and along z of its z, see OceanSurface) and the derivative along z of its x:
// across its tangents along the undisplaced place's x and z (the displaced surface's, Lagrangian), tilted by the planet's
// curve at place (m from the world's origin) of the given radius (m)
float3 OceanSurfaceNormal(float4 slopes, float dxz, float2 place, float radius)
{
	float3 alongX = float3(1.0 + slopes.z, slopes.x, dxz);
	float3 alongZ = float3(dxz, slopes.y, 1.0 + slopes.w);
	float3 normal = normalize(cross(alongZ, alongX));
	return normalize(normal + float3(place.x, 0.0, place.y) / radius);
}

// a cascade's patch repeats every size, and seen along an axis its repeats line up: the eye follows a line of them toward the
// horizon, which averages the sea along it into a profile across that repeats as the patch does, and so would any blend of a
// fixed few copies of it. so each cascade's patch is tiled stochastically (Heitz and Neyret 2018, Mikkelsen 2022's hex
// tiling): a lattice of triangles whose edges are the size, each of its points an offset into the patch of its own (by
// hash and cascade), and each place the blend of its triangle's three corners' copies (OceanTilesAt). a corner's weight
// falls off with its distance, smoothly to nothing short of the triangle's opposite edge, so the weights are smooth (to
// their second derivatives) across the edges, and they are divided by their squares' sum's root: the blend of independent
// seas of one spectrum, so the waves' heights, slopes and whitecaps keep their statistics (the linear waves are Gaussian),
// and the variances (the slopes' and the divergence's the footprint averages away) blend by the weights squared. a line's
// repeats are then copies at unrelated offsets, which its average flattens. the blend's derivatives take the weights'
// gradients (OceanTileSlopes)
struct OceanTiles
{
	int2 corners[3]; // the triangle's lattice points (in the lattice's skewed coordinates)
	float2 offsets[3]; // each corner's copy's offset into the patch (its texture coordinates)
	float3 weights; // each copy's weight: their squares sum to 1
	float3 gradientsX; // each weight's derivative along the place's x (a m)
	float3 gradientsZ; // and along z
};

// the lattice: Perlin's simplex skew, its triangles equilateral, their edges the root of 2/3 in its units; a corner's weight
// (1 - (d / reach)^2)^3 at a distance d under its reach, a share of an edge: over the farthest a place is from its nearest
// corner (the root of a third), under the nearest a corner is to its triangle's opposite edge (the root of 3/4)
static const float kOceanTileSkew = 0.36602540378; // (the root of 3 less 1) over 2
static const float kOceanTileUnskew = 0.21132486540; // (3 less the root of 3) over 6
static const float kOceanTileEdge = 0.81649658093;
static const float kOceanTileReach = 0.8;

// the tiles at a place (m across the sea) of the cascade of the given size (m)
OceanTiles OceanTilesAt(float2 place, uint cascade, float size)
{
	float unit = size / kOceanTileEdge;
	float2 at = place / unit;
	float2 skewed = at + (at.x + at.y) * kOceanTileSkew;
	float2 cell = floor(skewed);
	float2 f = skewed - cell;
	OceanTiles tiles;
	tiles.corners[0] = int2(cell);
	tiles.corners[1] = int2(cell) + (f.x >= f.y ? int2(1, 0) : int2(0, 1));
	tiles.corners[2] = int2(cell) + int2(1, 1);
	float reach2 = kOceanTileReach * kOceanTileReach * kOceanTileEdge * kOceanTileEdge;
	float3 weights;
	float3 gradientsX;
	float3 gradientsZ;
	[unroll]
	for (uint corner = 0u; corner < 3u; corner++)
	{
		float2 lattice = float2(tiles.corners[corner]);
		float2 d = at - (lattice - (lattice.x + lattice.y) * kOceanTileUnskew);
		float t = max(1.0 - dot(d, d) / reach2, 0.0);
		weights[corner] = t * t * t;
		float2 gradient = (-6.0 * t * t / (reach2 * unit)) * d;
		gradientsX[corner] = gradient.x;
		gradientsZ[corner] = gradient.y;
		uint2 hash = OceanPcg3d(uint3(asuint(tiles.corners[corner]), cascade + 0x9e3779b9u)).xy;
		tiles.offsets[corner] = float2(hash >> 8u) * (1.0 / 16777216.0);
	}
	// (each weight over the root n of the squares' sum: its gradient is the weight's over n less the normalized weight times
	// n's gradient, the weights' and their gradients' products' sum over n, over n)
	float n = sqrt(dot(weights, weights));
	tiles.weights = weights / n;
	tiles.gradientsX = (gradientsX - tiles.weights * (dot(weights, gradientsX) / n)) / n;
	tiles.gradientsZ = (gradientsZ - tiles.weights * (dot(weights, gradientsZ) / n)) / n;
	return tiles;
}

// what a copy's displacement (along x, up, along z) adds through its weight's gradient (along x and z) to the blend's slopes
// (as OceanSurface's: the height's along x and z, the displacement's along x of its x and along z of its z), and in w to its
// derivative across (the mean of the x's along z and the z's along x)
float4 OceanTileSlopes(float3 displacement, float2 gradient, out float dxz)
{
	dxz = 0.5 * (displacement.x * gradient.y + displacement.z * gradient.x);
	return float4(displacement.y * gradient, displacement.x * gradient.x, displacement.z * gradient.y);
}

// seawater's index of refraction (ocean::kSeaWaterIndex)
static const float kOceanWaterIndex = 1.34;

// the share of light reflected at an angle's cosine going from the air into the sea (Fresnel's, unpolarized)
float OceanFresnelIn(float cosine)
{
	float sine = sqrt(max(1.0 - cosine * cosine, 0.0)) / kOceanWaterIndex;
	float cosineOut = sqrt(1.0 - sine * sine);
	float s = (cosine - kOceanWaterIndex * cosineOut) / (cosine + kOceanWaterIndex * cosineOut);
	float p = (cosineOut - kOceanWaterIndex * cosine) / (cosineOut + kOceanWaterIndex * cosine);
	return 0.5 * (s * s + p * p);
}

// pure water's phase function (per steradian) at the scattering angle's cosine: 1 + 0.9249 cos^2, a depolarization of 0.039
// (Zhang et al. 2009, as Mobley's Ocean Optics Web Book gives it)
float OceanPurePhase(float cosine)
{
	const float anisotropy = (1.0 - 0.039) / (1.0 + 0.039);
	return (1.0 + anisotropy * cosine * cosine) / (4.0 * kOceanPi * (1.0 + anisotropy / 3.0));
}

// the particles' phase function (per steradian) at the scattering angle's cosine: Fournier and Forand's of n 1.10 and mu
// 3.5835, whose backscattering share is Petzold's average particle's 0.0183 (as Fournier and Jonasz 1999 write it, the Ocean
// Optics Web Book's eqs. 1 and 2), for the angles OceanWaterAngles takes, past 40 degrees (the light's way under the surface
// within the critical angle of the mean surface's normal, 48 degrees, the eye's not below it): its first part is 0 over 0
// near 10
float OceanParticlePhase(float cosine)
{
	const float nu = (3.0 - 3.5835) / 2.0;
	const float deltaScale = 4.0 / (3.0 * 0.1 * 0.1);
	float half2 = 0.5 * (1.0 - cosine);
	float delta = deltaScale * half2;
	float deltaNu = pow(delta, nu);
	float first = (nu * (1.0 - delta) - (1.0 - deltaNu) + (delta * (1.0 - deltaNu) - nu * (1.0 - delta)) / half2) /
				  (4.0 * kOceanPi * (1.0 - delta) * (1.0 - delta) * deltaNu);
	float back = pow(deltaScale, nu);
	return first + (1.0 - back) / (16.0 * kOceanPi * (deltaScale - 1.0) * back) * (3.0 * cosine * cosine - 1.0);
}

// the particles' phase function as a path's scattering sees it (the reference's, ComputeOceanReference), at any angle's
// cosine, per steradian of the light it scatters there: OceanParticlePhase's, but near 10 degrees, where its first part is 0
// over 0 (delta 1), that part by its series there (to the first order of 1 - delta, under 0.02 of it); and none within
// kOceanParticleCone of the way the light goes, where it grows without bound (as about the angle to the power -1.42) and
// an estimate's variance with it. the light the particles send on within the cone, kOceanParticleConeShare of theirs, is
// taken to go on as it went, the water as much clearer (OceanSeenOptics) and the rest of their light as much more of what
// it scatters: over half of the scatterings are not walked, and the water's light seen from above comes out the same
// (assettest's Monte Carlo with and without, within its noise)
static const float kOceanParticleCone = 0.0822; // rad: the table's node 19, 4.7 degrees
static const float kOceanParticleConeShare = 0.5455376; // the table's value there
float OceanParticlePhaseSeen(float cosine)
{
	if (cosine > cos(kOceanParticleCone))
		return 0.0;
	const float nu = (3.0 - 3.5835) / 2.0;
	const float deltaScale = 4.0 / (3.0 * 0.1 * 0.1);
	float half2 = 0.5 * (1.0 - cosine);
	float delta = deltaScale * half2;
	float deltaNu = pow(delta, nu);
	float off = 1.0 - delta;
	float first;
	if (abs(off) < 0.02)
		first = (0.5 * nu * (nu - 1.0) - nu * (nu - 1.0) * (nu - 2.0) * off / 6.0 + (-0.5 * nu * (nu + 1.0) + nu * (nu - 1.0) * (nu + 1.0) * off / 6.0) / half2) /
				(4.0 * kOceanPi * deltaNu);
	else
		first = (nu * off - (1.0 - deltaNu) + (delta * (1.0 - deltaNu) - nu * off) / half2) / (4.0 * kOceanPi * off * off * deltaNu);
	float back = pow(deltaScale, nu);
	return (first + (1.0 - back) / (16.0 * kOceanPi * (deltaScale - 1.0) * back) * (3.0 * cosine * cosine - 1.0)) / (1.0 - kOceanParticleConeShare);
}

// the particles' phase function (per steradian) at any scattering angle's cosine no nearer the light's way than
// kOceanParticleCone, the angles nearer taken as that (see OceanParticlePhaseSeen: it grows without bound there):
// OceanParticlePhase's, but near 10 degrees, where its first part is 0 over 0 (delta 1), that part by its series there (to
// the first order of 1 - delta, under 0.02 of it)
float OceanParticlePhaseAt(float cosine)
{
	cosine = min(cosine, cos(kOceanParticleCone));
	const float nu = (3.0 - 3.5835) / 2.0;
	const float deltaScale = 4.0 / (3.0 * 0.1 * 0.1);
	float half2 = 0.5 * (1.0 - cosine);
	float delta = deltaScale * half2;
	float deltaNu = pow(delta, nu);
	float off = 1.0 - delta;
	float first;
	if (abs(off) < 0.02)
		first = (0.5 * nu * (nu - 1.0) - nu * (nu - 1.0) * (nu - 2.0) * off / 6.0 + (-0.5 * nu * (nu + 1.0) + nu * (nu - 1.0) * (nu + 1.0) * off / 6.0) / half2) /
				(4.0 * kOceanPi * deltaNu);
	else
		first = (nu * off - (1.0 - deltaNu) + (delta * (1.0 - deltaNu) - nu * off) / half2) / (4.0 * kOceanPi * off * off * deltaNu);
	float back = pow(deltaScale, nu);
	return first + (1.0 - back) / (16.0 * kOceanPi * (deltaScale - 1.0) * back) * (3.0 * cosine * cosine - 1.0);
}

// a water's optics as a path's scattering sees them (see OceanParticlePhaseSeen), of OceanData::waterOptics' (x its
// attenuation, 1/m, y its albedo, z pure water's share of its scattering): without the light the particles send on within
// kOceanParticleCone, which is neither scattered nor lost
float3 OceanSeenOptics(float3 optics)
{
	float scattering = optics.x * optics.y;
	float cone = kOceanParticleConeShare * scattering * (1.0 - optics.z);
	return float3(optics.x - cone, (scattering - cone) / (optics.x - cone), scattering * optics.z / max(scattering - cone, 1e-12));
}

// what is left of white light (a unit of red, green and blue) after a length (m) of the water along a beam: each of its
// type's wavelengths by its attenuation as a path sees it (OceanSeenOptics: what the particles send on within their
// forward cone stays in the beam), summed as the water's color weighs them (OceanData::waterRgb). water absorbs too
// unevenly within a channel for a coefficient a channel (pure water three times as much at 700 nm as at 600): red
// dimmed by one would go too fast. none under zero (the bluest waters' red far down, past sRGB's gamut)
float3 OceanWaterLeft(OceanData ocean, float length)
{
	float3 left = 0.0;
	[unroll]
	for (uint it = 0u; it < SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT; it++)
		left += ocean.waterRgb[it].rgb * exp(-OceanSeenOptics(ocean.waterOptics[it].xyz).x * length);
	return max(left, 0.0);
}

// the particles' phase function's cumulative over the angle from the way the light goes, at the angles pi (i / 64)^3 (dense
// toward 0, where half of it lies within 4 degrees): by the trapezoids of 2 pi p sin over 8192 steps (128 a node), as
// assettest tabulates it, which holds these to its own
static const uint kOceanParticleNodeCount = 65u;
static const float kOceanParticleCumulative[kOceanParticleNodeCount] = {
	0.0, 0.003739412, 0.01257926, 0.0255761, 0.04230551, 0.06248004, 0.08586284, 0.1122281,
	0.1413375, 0.1729256, 0.206691, 0.2422939, 0.2793589, 0.3174822, 0.3562438, 0.3952206,
	0.434002, 0.472204, 0.5094816, 0.5455376, 0.580129, 0.6130687, 0.6442245, 0.6735158,
	0.7009075, 0.726404, 0.7500418, 0.7718824, 0.7920062, 0.8105064, 0.8274842, 0.8430443,
	0.8572923, 0.8703317, 0.882262, 0.8931776, 0.9031667, 0.9123107, 0.9206841, 0.9283544,
	0.9353821, 0.9418211, 0.9477192, 0.9531184, 0.9580559, 0.9625646, 0.9666742, 0.9704123,
	0.9738052, 0.9768791, 0.9796609, 0.982179, 0.9844633, 0.9865447, 0.9884543, 0.9902213,
	0.99187, 0.993417, 0.9948674, 0.9962118, 0.9974251, 0.9984663, 0.9992819, 0.9998122,
	1.0
};

// the cosine of an angle the particles scatter light by, for a number (0 to 1) drawn evenly, of the light they scatter past
// kOceanParticleCone (see OceanParticlePhaseSeen): the table's node pair the number falls between, of the table past the
// cone, and between their angles as evenly over the directions as it lies between their values (each pair's share of the
// light kept, spread evenly over its ring of directions: at most 8 degrees wide, where the phase function is flat)
static const uint kOceanParticleConeNode = 19u;
float OceanParticleCosine(float number)
{
	float target = lerp(kOceanParticleCumulative[kOceanParticleConeNode], 1.0, number);
	uint low = kOceanParticleConeNode;
	uint high = kOceanParticleNodeCount - 1u;
	[loop]
	for (uint it = 0u; it < 6u; it++)
	{
		uint middle = (low + high) / 2u;
		if (kOceanParticleCumulative[middle] <= target)
			low = middle;
		else
			high = middle;
	}
	float share = saturate((target - kOceanParticleCumulative[low]) / max(kOceanParticleCumulative[high] - kOceanParticleCumulative[low], 1e-12));
	float2 t = float2(low, high) / float(kOceanParticleNodeCount - 1u);
	float2 cosines = cos(kOceanPi * t * t * t);
	return lerp(cosines.x, cosines.y, share);
}

// how densely (per steradian) OceanParticleCosine draws the directions at an angle's cosine from the way the light goes:
// none within the cone, past it the node pair's share of the light scattered there over its ring of directions
float OceanParticleDrawn(float cosine)
{
	if (cosine > cos(kOceanParticleCone))
		return 0.0;
	float t = pow(acos(clamp(cosine, -1.0, 1.0)) / kOceanPi, 1.0 / 3.0) * float(kOceanParticleNodeCount - 1u);
	uint low = clamp(uint(t), kOceanParticleConeNode, kOceanParticleNodeCount - 2u);
	float2 nodes = float2(low, low + 1u) / float(kOceanParticleNodeCount - 1u);
	float2 cosines = cos(kOceanPi * nodes * nodes * nodes);
	return (kOceanParticleCumulative[low + 1u] - kOceanParticleCumulative[low]) /
		   ((1.0 - kOceanParticleCumulative[kOceanParticleConeNode]) * 2.0 * kOceanPi * (cosines.x - cosines.y));
}

// the cosine of an angle pure water scatters light by (OceanPurePhase's), for a number (0 to 1) drawn evenly: its cumulative
// over the cosine, the cosine plus a third of its anisotropy times its cube, inverted (a cubic of one real root, Cardano's)
float OceanPureCosine(float number)
{
	const float anisotropy = (1.0 - 0.039) / (1.0 + 0.039);
	float p = 3.0 / anisotropy;
	float q = -(2.0 * number - 1.0) * (3.0 + anisotropy) / anisotropy;
	float root = sqrt(0.25 * q * q + p * p * p / 27.0);
	float3 cubes = float3(-0.5 * q + root, -0.5 * q - root, 0.0);
	return clamp(sign(cubes.x) * pow(abs(cubes.x), 1.0 / 3.0) + sign(cubes.y) * pow(abs(cubes.y), 1.0 / 3.0), -1.0, 1.0);
}

// the eye's way under the surface, toward it: the view (unit, above the facet of normal) refracted out through the facet,
// kept from going below the mean surface (of normal up), and its cosine from up
float3 OceanSeen(float3 normal, float3 up, float3 view, out float seenUp)
{
	const float eta = 1.0 / kOceanWaterIndex;
	float nDotV = saturate(dot(normal, view));
	float3 seen = eta * view + (sqrt(1.0 - eta * eta * (1.0 - nDotV * nDotV)) - eta * nDotV) * normal;
	seenUp = dot(seen, up);
	if (seenUp < 0.0)
	{
		seen = normalize(seen - seenUp * up);
		seenUp = 0.0;
	}
	return seen;
}

// the water's light lit along toLight through a mean surface (of normal up) and seen along view through a facet of it (of
// normal), over its light straight down with the sun overhead, per channel (unit vectors, the light above the mean surface
// and the eye above the facet). that light's two parts, pure water's (pure: its share of it, OceanData's waterPure) and
// the particles' (the rest), each go by their own phase function at the angle between the light's and the eye's ways under
// the surface, over its value straight back: single scattering in which the light the particles send on forward counts
// as not scattered (Gordon 1973's quasi single scattering, which the light straight down's fit is too). the light
// scattered many times is spread wider than the phase functions, and a view across the light's way sees more of it: many
// (waterMany) times the sine squared of that angle. all of it is slanted as single scattering is (over the sum of the
// cosines of the light's and the eye's ways under the surface from the mean surface's normal, the eye's not below it), and
// let in by Fresnel's. a deep sea under a flat surface: assettest's Monte Carlo of it holds the clearest water and the
// default type's, the sun 60 degrees from overhead, within 7%
float3 OceanWaterAngles(float3 pure, float3 many, float3 normal, float3 up, float3 view, float3 toLight)
{
	const float eta = 1.0 / kOceanWaterIndex;
	float upDotL = saturate(dot(up, toLight));
	// (each way under the surface, toward it: the light's to the eye, out through the facet, and back toward the light, in
	// through the mean surface)
	float seenUp;
	float3 seen = OceanSeen(normal, up, view, seenUp);
	float underL = sqrt(1.0 - eta * eta * (1.0 - upDotL * upDotL));
	float3 back = eta * toLight + (underL - eta * upDotL) * up;
	float cosine = -dot(back, seen);
	float particles = OceanParticlePhase(cosine) / OceanParticlePhase(-1.0);
	float3 light = 2.0 * (particles + pure * (OceanPurePhase(cosine) / OceanPurePhase(-1.0) - particles) + many * (1.0 - cosine * cosine));
	float straight = (kOceanWaterIndex - 1.0) / (kOceanWaterIndex + 1.0);
	return light / (underL + seenUp) * (1.0 - OceanFresnelIn(upDotL)) / (1.0 - straight * straight);
}

// Gauss and Hermite's nodes and weights for a normal deviate's mean (five: a polynomial's of the ninth degree whole), which
// OceanWaterLit takes its lobe's slopes at
static const uint kOceanWaterLitCount = 5u;
static const float kOceanWaterLitNodes[kOceanWaterLitCount] = {-2.8569700, -1.3556262, 0.0, 1.3556262, 2.8569700};
static const float kOceanWaterLitWeights[kOceanWaterLitCount] = {0.0112574, 0.2220759, 0.5333333, 0.2220759, 0.0112574};

// the water's light lit along toLight through a surface of waves (into: its normal as the light's reach in the water
// smooths it, OceanSmoothAt's; deviation: the standard deviation of the shorter waves' slopes along the light's azimuth,
// the lobe they are) and seen along view through a facet (of normal), over its light straight down with the sun
// overhead, per unit of the light's irradiance across its way and per channel: OceanWaterAngles' over the lobe's facets,
// each letting the light in by Fresnel's at its own angle and bending it its own way, with the share of the light its
// area toward the light is of its area along the surface. the lobe is shadowed as a whole, so that its facets take in
// what falls on the surface (Smith's: the shares' sum over the surface's cosine). a facet that leans toward a low sun
// takes more of its light, lets more of it in and sends it on flatter, nearer the eye's way out, where the particles
// scatter many times as much: a rough sea under a low sun gives back much more than a flat one, and most toward the sun
// (slopes of a deviation of 0.2 under a sun 10 degrees up: 1.6 times toward it, 1.3 away). the slopes across the
// light's azimuth turn the light's way a little and are left out; five slopes hold the lobe's mean (assettest's check of
// them against a sum over both slopes' facets: within 3%). the angles' form is a flat sea's: over a Monte Carlo of the
// default water it reads a tenth high where either way lies 70 degrees from the surface's normal under it, a third at
// 80, which a flat sea's refraction never sends and a few of a lobe's facets do. with no lobe it is OceanWaterAngles'
// times the cosine of the light's angle from the surface
float3 OceanWaterLit(float3 pure, float3 many, float3 normal, float3 into, float3 view, float3 toLight, float deviation)
{
	const float eta = 1.0 / kOceanWaterIndex;
	float intoDotL = dot(into, toLight);
	if (intoDotL <= 0.0)
		return 0.0;
	float3 flat = toLight - intoDotL * into;
	float flatLength = length(flat);
	if (deviation < 1e-4 || flatLength < 1e-4)
		return OceanWaterAngles(pure, many, normal, into, view, toLight) * intoDotL;
	float3 toward = flat / flatLength;
	float seenUp;
	float3 seen = OceanSeen(normal, into, view, seenUp);
	float3 sum = 0.0;
	float shares = 0.0;
	[unroll]
	for (uint node = 0u; node < kOceanWaterLitCount; node++)
	{
		// (a facet whose surface rises toward the light by the node's slope leans away from it)
		float3 facet = normalize(into - kOceanWaterLitNodes[node] * deviation * toward);
		float facetDotL = dot(facet, toLight);
		if (facetDotL <= 0.0)
			continue;
		float share = kOceanWaterLitWeights[node] * facetDotL / dot(facet, into);
		shares += share;
		float underL = sqrt(1.0 - eta * eta * (1.0 - facetDotL * facetDotL));
		float3 back = eta * toLight + (underL - eta * facetDotL) * facet;
		float backUp = dot(back, into);
		if (backUp <= 0.0)
			continue;
		float cosine = -dot(back, seen);
		float particles = OceanParticlePhaseAt(cosine) / OceanParticlePhase(-1.0);
		float3 light = 2.0 * (particles + pure * (OceanPurePhase(cosine) / OceanPurePhase(-1.0) - particles) + many * (1.0 - cosine * cosine));
		sum += share * light / (backUp + seenUp) * (1.0 - OceanFresnelIn(facetDotL));
	}
	float straight = (kOceanWaterIndex - 1.0) / (kOceanWaterIndex + 1.0);
	return sum * (intoDotL / (shares * (1.0 - straight * straight)));
}

// the water's light under a sky alike in every direction, over its light straight down with the sun overhead, per unit of
// the sky's irradiance: OceanWaterAngles' mean over the sky's directions weighted by their cosines. it is these three
// mixed, at the cosines of the eye's way under the surface from the mean surface's normal 0, 1/32, ..., 1 (by quadrature;
// assettest checks them against its own): the light of a water whose light straight down is all pure water's, that of
// one whose is all the particles' (mixed by pure water's share, OceanData::waterPure), and what a unit of the light
// scattered many times adds (waterMany). the light is let in from every direction and seen the more the more slanted the
// eye's way
static const uint kOceanWaterSkyCount = 33u;
static const float3 kOceanWaterSky[kOceanWaterSkyCount] = {
	float3(1.333072, 4.832955, 1.943996),
	float3(1.284964, 4.396642, 1.872948),
	float3(1.241424, 4.015662, 1.804512),
	float3(1.201981, 3.681463, 1.738408),
	float3(1.166232, 3.387073, 1.674395),
	float3(1.133823, 3.126764, 1.612262),
	float3(1.104443, 2.895794, 1.551828),
	float3(1.077822, 2.690214, 1.492933),
	float3(1.053718, 2.506713, 1.435439),
	float3(1.03192, 2.342498, 1.37922),
	float3(1.012237, 2.195202, 1.324169),
	float3(0.9945008, 2.062808, 1.270188),
	float3(0.97856, 1.943588, 1.217191),
	float3(0.9642785, 1.836056, 1.1651),
	float3(0.9515337, 1.738929, 1.113846),
	float3(0.940215, 1.651093, 1.063367),
	float3(0.9302222, 1.57158, 1.013605),
	float3(0.9214641, 1.499542, 0.9645111),
	float3(0.9138579, 1.434237, 0.9160374),
	float3(0.9073281, 1.375012, 0.8681423),
	float3(0.9018056, 1.32129, 0.8207874),
	float3(0.8972272, 1.272561, 0.7739377),
	float3(0.8935347, 1.228374, 0.7275612),
	float3(0.8906749, 1.188325, 0.6816284),
	float3(0.8885985, 1.152054, 0.6361123),
	float3(0.8872603, 1.119241, 0.5909881),
	float3(0.8866182, 1.089597, 0.5462328),
	float3(0.8866336, 1.062864, 0.5018253),
	float3(0.8872705, 1.038808, 0.4577461),
	float3(0.8884956, 1.01722, 0.4139771),
	float3(0.8902778, 0.997908, 0.3705013),
	float3(0.8925882, 0.980701, 0.3273032),
	float3(0.8954, 0.9654425, 0.2843683)
};

// the water's light under a sky alike in every direction at the cosine of the eye's way under the surface from the mean
// surface's normal (OceanSeen), per channel
float3 OceanWaterSkyAt(float3 pure, float3 many, float seenUp)
{
	float at = saturate(seenUp) * float(kOceanWaterSkyCount - 1u);
	uint index = min(uint(at), kOceanWaterSkyCount - 2u);
	float3 parts = lerp(kOceanWaterSky[index], kOceanWaterSky[index + 1u], at - float(index));
	return parts.y + pure * (parts.x - parts.y) + many * parts.z;
}

// the water's light under a sky alike in every direction, seen along view through a facet (of normal) of a mean surface (of
// normal up), per channel: what the sky's irradiance takes for the sea's water in place of its color straight down
float3 OceanWaterSky(float3 pure, float3 many, float3 normal, float3 up, float3 view)
{
	float seenUp;
	OceanSeen(normal, up, view, seenUp);
	return OceanWaterSkyAt(pure, many, seenUp);
}
