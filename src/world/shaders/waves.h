#pragma once

// the sea's waves (docs/ocean-plan.md, see OceanWaves): a sea of oceanographic spectra (Horvath 2015's: JONSWAP and TMA, spread
// by frequency, and a swell of its own) drawn as random waves in SHADER_TYPES_OCEAN_CASCADE_COUNT square patches that repeat,
// each holding a band of wave numbers, evolved by their dispersion and brought back from wave numbers to the sea by inverse
// FFTs (Tessendorf 2001), with the horizontal displacement that sharpens the crests. pure functions over OceanWaves, slang
// alone, the one source of the gpu's sea and the cpu's: included by gfx's shaders (ocean.h, ocean.slang: the gpu's kernels)
// and by the cpu's (src/tools/oceankernels.slang's checks): no bindings


// gravity (m/s^2), and the surface tension over the water's density (m^3/s^2: seawater's, 0.074 N/m over 1025 kg/m^3), which
// speeds the waves of a few centimeters
public static const float kOceanGravity = 9.81;
public static const float kOceanSurfaceTension = 7.2e-5;
public static const float kOceanPi = 3.14159265358979;

// a cascade's wave vector at a texel (rad/m): its spectrum is centered, the texel SHADER_TYPES_OCEAN_SIZE / 2 each way k = 0,
// in steps of 2 pi over its patch's size (so its inverse FFT's results take (-1)^(x + y), see OceanResolve)
public float2 OceanWaveVector(uint2 texel, uint size, float patchSize)
{
	return (float2(texel) - float(size / 2u)) * (2.0 * kOceanPi / patchSize);
}

// the angular frequency of a wave of wave number k (rad/m, above 0) over water depth deep (m; 0: deep), and its derivative
// along k: gravity's and the surface tension's dispersion, slowed by the bottom (Horvath 2015, eq. 4 to 6)
public float2 OceanDispersion(float k, float depth)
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
public float OceanJonswap(float omega, float alpha, float peak, float gamma)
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
public float OceanTma(float omega, float depth)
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
public float OceanWindSpread(float theta, float omega, float peak)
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
public float OceanLnGamma(float x)
{
	float z = x + 3.0;
	float z2 = z * z;
	float series = (1.0 / 12.0 - (1.0 / 360.0 - 1.0 / (1260.0 * z2)) / z2) / z;
	return (z - 0.5) * log(z) - z + 0.918938533 + series - log(x * (x + 1.0) * (x + 2.0));
}

// the swell's spread over directions: cos^2s of half the angle from its direction (Longuet-Higgins et al. 1963, Horvath 2015,
// eq. 36 and 37), s narrowing toward the peak as Mitsuyasu et al. 1975 measured, peakS at it: per radian, a unit integral over
// the angles (-pi to pi)
public float OceanSwellSpread(float theta, float omega, float peak, float peakS)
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
public static const float2 kOceanChopPeaks = float2(2.0, 4.0);
public float OceanChop(float peaks, float chop)
{
	return 1.0 + (chop - 1.0) * smoothstep(kOceanChopPeaks.x, kOceanChopPeaks.y, peaks);
}

// the sea's directional spectrum at a wave vector (rad/m, not 0): the variance of its height per unit area of wave vectors (m^4),
// the wind's sea's (its short waves' by its chop) and the swell's, each by its angular frequency's spectrum, its spread and
// the change of variables from (omega, theta) to k (d omega / dk over k)
public float OceanSpectrum(OceanWaves waves, float2 k)
{
	float kLength = length(k);
	float2 dispersion = OceanDispersion(kLength, waves.windSpectrum.w);
	float omega = dispersion.x;
	float jacobian = dispersion.y / kLength;
	float tma = OceanTma(omega, waves.windSpectrum.w);
	float2 direction = k / kLength;
	float spectrum = 0.0;
	if (waves.windSpectrum.x > 0.0)
	{
		float theta = atan2(direction.y * waves.wind.x - direction.x * waves.wind.y, dot(direction, waves.wind.xy));
		spectrum += OceanJonswap(omega, waves.windSpectrum.x, waves.windSpectrum.y, waves.windSpectrum.z) *
					OceanWindSpread(theta, omega, waves.windSpectrum.y) * OceanChop(omega / waves.windSpectrum.y, waves.swellShape.z);
	}
	if (waves.swell.z > 0.0)
	{
		float theta = atan2(direction.y * waves.swell.x - direction.x * waves.swell.y, dot(direction, waves.swell.xy));
		spectrum += OceanJonswap(omega, waves.swell.z, waves.swell.w, waves.swellShape.x) *
					OceanSwellSpread(theta, omega, waves.swell.w, waves.swellShape.y);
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
public static const uint kOceanCellSampleCount = 8u;
public float OceanAmplitude2(OceanWaves waves, uint cascade, uint2 texel, uint size)
{
	if (texel.x == 0u || texel.y == 0u)
		return 0.0;
	float patchSize = waves.cascadeSizes[cascade];
	float2 k = OceanWaveVector(texel, size, patchSize);
	float kLength = length(k);
	float dk = 2.0 * kOceanPi / patchSize;
	// (a cell reaches half its diagonal from its middle)
	float reach = 0.70710678 * dk;
	if (kLength <= 0.0 || kLength + reach < waves.bandLow[cascade] || kLength - reach >= waves.bandHigh[cascade])
		return 0.0;
	float sum = 0.0;
	for (uint y = 0u; y < kOceanCellSampleCount; y++)
		for (uint x = 0u; x < kOceanCellSampleCount; x++)
		{
			float2 at = k + ((float2(x, y) + 0.5) / float(kOceanCellSampleCount) - 0.5) * dk;
			float atLength = length(at);
			if (atLength >= waves.bandLow[cascade] && atLength < waves.bandHigh[cascade])
				sum += OceanSpectrum(waves, at);
		}
	return 0.5 * sum / float(kOceanCellSampleCount * kOceanCellSampleCount) * dk * dk;
}

// three random words of three (pcg3d, Jarzynski and Olano 2020)
public uint3 OceanPcg3d(uint3 v)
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
public float2 OceanGaussian(uint2 texel, uint cascade)
{
	uint3 v = OceanPcg3d(uint3(texel, cascade));
	float u1 = (float(v.x >> 8u) + 0.5) * (1.0 / 16777216.0);
	float u2 = float(v.y >> 8u) * (1.0 / 16777216.0);
	float r = sqrt(-2.0 * log(u1));
	float angle = 2.0 * kOceanPi * u2;
	return r * float2(cos(angle), sin(angle));
}

// a cascade's initial complex amplitude at a texel (Tessendorf's h0(k)): complex normal, of mean square OceanAmplitude2
public float2 OceanInitial(OceanWaves waves, uint cascade, uint2 texel, uint size)
{
	return OceanGaussian(texel, cascade) * sqrt(0.5 * OceanAmplitude2(waves, cascade, texel, size));
}

// the texel of the opposite wave vector (-k), in a spectrum SHADER_TYPES_OCEAN_SIZE wide
public uint2 OceanMirror(uint2 texel, uint size)
{
	return (size - texel) % size;
}

// how many turns of its phase a wave of angular frequency omega has made at the time (OceanWaves::timeSteps, timeRest), modulo
// 1: its frequency a whole multiple n of the period's (2 pi / SHADER_TYPES_OCEAN_PERIOD, so that the sea repeats over it), its
// turns n times the time over the period, its whole steps' share exact in integers
public float OceanPhase(float omega, uint timeSteps, float timeRest)
{
	uint n = uint(omega * (SHADER_TYPES_OCEAN_PERIOD / (2.0 * kOceanPi)) + 0.5);
	float steps = float((n * timeSteps) & (SHADER_TYPES_OCEAN_TIME_STEPS - 1u)) * (1.0 / float(SHADER_TYPES_OCEAN_TIME_STEPS));
	return frac(steps + float(n) * timeRest);
}

public float2 OceanMultiply(float2 a, float2 b)
{
	return float2(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x);
}

// i times a complex number
public float2 OceanI(float2 a)
{
	return float2(-a.y, a.x);
}

// the four complex fields a texel's inverse FFTs take (SHADER_TYPES_OCEAN_FIELD_COUNT): the spectra of the surface's eight real
// fields, two each, the second times i (an inverse FFT of a + ib, a and b Hermitian, is the real a's plus i times the real b's):
// the height and the displacement along x; along z and the height's slope along x; the slope along z and the displacement along
// x's derivative along x; along z's along z and along x's along z
public struct OceanFields
{
	public float2 fields[SHADER_TYPES_OCEAN_FIELD_COUNT];
};

// a texel's fields at the time: its wave (h0, its initial amplitude) travelling along k and its mirror's (h0Mirror, conj(h0(-k)))
// against it, each turned by its phase (Tessendorf 2001, eq. 43), and the derivatives of the height and of the horizontal
// displacement, choppiness times i k / |k| times the height (as a Gerstner wave's: toward the crests, which it sharpens)
public OceanFields OceanEvolve(OceanWaves waves, float2 k, float2 h0, float2 h0Mirror)
{
	OceanFields result;
	float kLength = length(k);
	if (kLength <= 0.0)
	{
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			result.fields[fieldIt] = float2(0.0, 0.0);
		return result;
	}
	float omega = OceanDispersion(kLength, waves.windSpectrum.w).x;
	float angle = 2.0 * kOceanPi * OceanPhase(omega, waves.timeSteps, waves.timeRest);
	float2 turn = float2(cos(angle), sin(angle));
	float2 h = OceanMultiply(h0, float2(turn.x, -turn.y)) + OceanMultiply(h0Mirror, turn);
	float2 direction = k / kLength;
	float lambda = waves.choppiness;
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
public void OceanButterfly(uint j, uint span, float2 a, float2 b, out float2 first, out float2 second)
{
	uint k = j & (span - 1u);
	float angle = kOceanPi * float(k) / float(span);
	float2 twiddled = OceanMultiply(b, float2(cos(angle), sin(angle)));
	first = a + twiddled;
	second = a - twiddled;
}

public uint OceanButterflyDestination(uint j, uint span)
{
	uint k = j & (span - 1u);
	return ((j - k) << 1u) + k;
}

// a texel's surface from its fields' inverse FFTs (centered spectra: each times (-1)^(x + y)): its displacement (along x, up,
// along z: m), the height's slopes along x and z, the horizontal displacement's derivatives along x of its x, along z of its z,
// and along z of its x (= along x of its z)
public struct OceanSurface
{
	public float3 displacement;
	public float2 slope;
	public float3 derivatives;
};

public OceanSurface OceanResolve(uint2 texel, OceanFields fft)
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
public float OceanJacobian(float3 derivatives)
{
	return (1.0 + derivatives.x) * (1.0 + derivatives.y) - derivatives.z * derivatives.z;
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
public struct OceanTiles
{
	public int2 corners[3]; // the triangle's lattice points (in the lattice's skewed coordinates)
	public float2 offsets[3]; // each corner's copy's offset into the patch (its texture coordinates)
	public float3 weights; // each copy's weight: their squares sum to 1
	public float3 gradientsX; // each weight's derivative along the place's x (a m)
	public float3 gradientsZ; // and along z
};

// the lattice: Perlin's simplex skew, its triangles equilateral, their edges the root of 2/3 in its units; a corner's weight
// (1 - (d / reach)^2)^3 at a distance d under its reach, a share of an edge: over the farthest a place is from its nearest
// corner (the root of a third), under the nearest a corner is to its triangle's opposite edge (the root of 3/4)
public static const float kOceanTileSkew = 0.36602540378; // (the root of 3 less 1) over 2
public static const float kOceanTileUnskew = 0.21132486540; // (3 less the root of 3) over 6
public static const float kOceanTileEdge = 0.81649658093;
public static const float kOceanTileReach = 0.8;

// the tiles at a place (m across the sea) of the cascade of the given size (m)
public OceanTiles OceanTilesAt(float2 place, uint cascade, float size)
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

// a sea's cascades' displacements, as a side reads them (the cpu's from its buffers, see world/sea.slang)
public interface IOceanCascades
{
	// a cascade's displacement (along x, up, along z: m) at a point of its patch (its texture coordinates, repeating)
	float3 Displacement(uint cascade, float2 uv);
};

// the sea's displacement (m) at a place (m across the sea): each cascade's tiles' copies blended (OceanTilesAt), as the gpu's
// surface places its vertices (OceanPlaceVertex)
public float3 OceanDisplacementAt<T : IOceanCascades>(T cascades, OceanWaves waves, float2 place)
{
	float3 displacement = 0.0;
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = waves.cascadeSizes[cascade];
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		for (uint corner = 0u; corner < 3u; corner++)
			if (tiles.weights[corner] > 0.0)
				displacement += tiles.weights[corner] * cascades.Displacement(cascade, place / size + tiles.offsets[corner]);
	}
	return displacement;
}

// an inverse FFT of a line of size (a power of 2, at most SHADER_TYPES_OCEAN_SIZE) on one thread, as the gpu's stages run it
// (OceanButterfly): the cpu's
public void OceanTransformLine(inout float2 data[SHADER_TYPES_OCEAN_SIZE], uint size)
{
	for (uint span = 1u; span < size; span <<= 1u)
	{
		float2 next[SHADER_TYPES_OCEAN_SIZE];
		for (uint j = 0u; j < size / 2u; j++)
		{
			float2 first;
			float2 second;
			OceanButterfly(j, span, data[j], data[j + size / 2u], first, second);
			uint destination = OceanButterflyDestination(j, span);
			next[destination] = first;
			next[destination + span] = second;
		}
		for (uint i = 0u; i < size; i++)
			data[i] = next[i];
	}
}
