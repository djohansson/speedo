#pragma once

// what the sampling patterns are built of, by pixel and by frame: low discrepancy steps and a pixel's noise. in gfx's
// shared module (gfx/shaders/shared.slang)

// the golden angle, radians (2 pi (2 - phi)): taps turned by it each spread over a disk evenly (Vogel's spiral)
public static const float kGoldenAngle = 2.39996323;
// 1 / phi: frac(n * it) spreads a value over [0, 1) evenly as n counts (frames, taps)
public static const float kInverseGoldenRatio = 0.6180339887;
// the R2 sequence's step (Roberts 2018: 1 / g and 1 / g^2, g the plastic number), its two dimensions' as the golden
// ratio's is one's
public static const float2 kR2 = float2(0.7548776662, 0.5698402910);

// interleaved gradient noise (Jimenez 2014): 0 to 1 at a pixel, neighbors far apart
public float InterleavedGradientNoise(float2 pixel)
{
	return frac(52.9829189 * frac(dot(pixel, float2(0.06711056, 0.00583715))));
}
