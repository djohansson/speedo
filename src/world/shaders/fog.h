#pragma once

// the fog's medium (docs/ocean-plan.md, step 10, 3c): the fog near the ground over the atmosphere's air (FogMedium, air.h):
// its layers' extinction and optical depths, and its banks' noise, where they are and their extinction. pure functions,
// slang alone, the one source of the gpu's fog and the cpu's air: no bindings. altitudes in km over the planet's surface,
// places in meters, the world's

#include <world/shaders/atmosphere.h>

// the fog near the ground (see FogMedium::fog): two layers whose density falls exponentially with the
// altitude, the haze (fog's x and y: its extinction at the surface, per km, and its scale height, km) and its banks' mean
// (z and w; see FogMedium::fogBanks), each by the same forms. a layer's extinction at an altitude (km), per km
public float FogLayerExtinction(float extinction, float height, float altitude)
{
	return extinction * exp(-max(altitude, 0.0) / height);
}

// its optical depth from an altitude (km) to the sky, along a direction rising at a sine of rise: the layer is level over
// the ground it covers, and a ray along the ground leaves it where the planet's curve has taken it up the scale height,
// sqrt(2 R H) away (the least rise, sqrt(2 H / (pi R)), gives that depth: Chapman's at the horizon)
public float FogLayerDepthToSky(float extinction, float height, float altitude, float rise)
{
	float least = sqrt(2.0 * height / (kSkyPi * SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS));
	return extinction * height * exp(-max(altitude, 0.0) / height) / max(rise, least);
}

// its optical depth from an altitude (km) down to the surface, along a direction falling at a sine of fall: the layer
// below the eye (its density's mean over it times the way through it), the way no longer than the surface's horizon from
// the eye, sqrt(2 R h), where a ray along the ground meets it (the environment's ground is the surface: a ray toward it
// used to take the whole layer above the eye, as toward the sky)
public float FogLayerDepthToGround(float extinction, float height, float altitude, float fall)
{
	float above = max(altitude, 1e-6);
	float way = above / max(fall, above / sqrt(2.0 * SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS * above));
	return extinction * height * (1.0 - exp(-above / height)) / above * way;
}

// its optical depth along a straight segment of a length (km) from an altitude to another (km): the mean of its density
// between them, which falls exponentially with the height, times the length
public float FogLayerDepthAlong(float extinction, float height, float from, float to, float length)
{
	float low = max(from, 0.0);
	float high = max(to, 0.0);
	float a = exp(-low / height);
	float b = exp(-high / height);
	float mean = abs(high - low) > 1e-3 * height ? (a - b) * height / (high - low) : 0.5 * (a + b);
	return extinction * mean * length;
}

// the fog's, both layers' (the banks' over their floor: FogMedium::fogBankPlace's w)
public float FogExtinction(FogMedium medium, float altitude)
{
	return FogLayerExtinction(medium.fog.x, medium.fog.y, altitude) + FogLayerExtinction(medium.fog.z, medium.fog.w, altitude - medium.fogBankPlace.w);
}

public float FogDepthToSky(FogMedium medium, float altitude, float rise)
{
	return FogLayerDepthToSky(medium.fog.x, medium.fog.y, altitude, rise) + FogLayerDepthToSky(medium.fog.z, medium.fog.w, altitude - medium.fogBankPlace.w, rise);
}

public float FogDepthToGround(FogMedium medium, float altitude, float fall)
{
	return FogLayerDepthToGround(medium.fog.x, medium.fog.y, altitude, fall) + FogLayerDepthToGround(medium.fog.z, medium.fog.w, altitude - medium.fogBankPlace.w, fall);
}

public float FogDepthAlong(FogMedium medium, float from, float to, float length)
{
	return FogLayerDepthAlong(medium.fog.x, medium.fog.y, from, to, length) +
		   FogLayerDepthAlong(medium.fog.z, medium.fog.w, from - medium.fogBankPlace.w, to - medium.fogBankPlace.w, length);
}

// the fog's banks (FogMedium::fogBanks; docs/volumetrics-plan.md, step 6): a value noise over the world's
// lattice of whole numbers, smooth (quintic between the corners' hashes, pcg3d's), 0 to 1
public float FogNoise(float3 p)
{
	float3 cell = floor(p);
	float3 f = p - cell;
	float3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	int3 i = int3(cell);
	float corners[8];
	for (uint cornerIt = 0; cornerIt < 8u; cornerIt++)
	{
		uint3 v = uint3(i + int3(cornerIt & 1u, (cornerIt >> 1u) & 1u, cornerIt >> 2u)) * 1664525u + 1013904223u;
		v.x += v.y * v.z;
		v.y += v.z * v.x;
		v.z += v.x * v.y;
		v ^= v >> 16u;
		v.x += v.y * v.z;
		corners[cornerIt] = float(v.x >> 8u) * (1.0 / 16777216.0);
	}
	float x0 = lerp(lerp(corners[0], corners[1], u.x), lerp(corners[2], corners[3], u.x), u.y);
	float x1 = lerp(lerp(corners[4], corners[5], u.x), lerp(corners[6], corners[7], u.x), u.y);
	return lerp(x0, x1, u.z);
}

// and its octaves summed, each twice as fine and half as strong (fractal Brownian motion), 0 to 1, about a half on average
public float FogFbm(float3 p, uint octaveCount)
{
	float sum = 0.0;
	float weight = 0.5;
	float total = 0.0;
	for (uint octaveIt = 0; octaveIt < octaveCount; octaveIt++)
	{
		sum += weight * FogNoise(p);
		total += weight;
		p = p * 2.03 + 17.17;
		weight *= 0.5;
	}
	return sum / total;
}

// the octaves the banks' density takes (FogBankExtinction): the cells' and their rays'; the sun's few steps through them
// take fewer (FogBankDepthToSun)
public static const uint kFogBankOctaveCount = 4u;
public static const uint kFogBankSunOctaveCount = 2u;
public static const uint kFogBankSunStepCount = 4u;

// where the banks are at a point (meters, the world's): 0 to 1, the noise cut at the share of the ground they cover
// (fogBanks' z: the noise's fractal sums lie about a half, a few tenths either way, so that the cut at its coverage's
// place there leaves about that share of the ground in them), its frame carried by the wind (fogBankPlace's xyz) and its places
// pushed about by a coarser noise of their own (a domain warp: wisps and curls rather than round blobs), the banks flatter
// than they are wide
public float FogBankMask(FogMedium medium, float3 meters, uint octaveCount)
{
	float3 p = (meters - medium.fogBankPlace.xyz) / medium.fogBanks.w * float3(1.0, 2.5, 1.0);
	float3 warp = float3(FogNoise(p * 0.5 + 11.3), FogNoise(p * 0.5 + 47.9), FogNoise(p * 0.5 + 83.1)) - 0.5;
	float noise = FogFbm(p + warp * 1.2, octaveCount);
	float cut = lerp(0.72, 0.28, medium.fogBanks.z);
	return smoothstep(cut - 0.08, cut + 0.08, noise);
}

// and their extinction there (per km), at an altitude (km): their density within a bank on their floor (fogBankPlace's
// w), falling by their scale height over it, where they are
public float FogBankExtinction(FogMedium medium, float3 meters, float altitude, uint octaveCount)
{
	if (!(medium.fogBanks.x > 0.0))
		return 0.0;
	float layer = FogLayerExtinction(medium.fogBanks.x, medium.fogBanks.y, altitude - medium.fogBankPlace.w);
	return layer > 1e-4 * medium.fogBanks.x ? layer * FogBankMask(medium, meters, octaveCount) : 0.0;
}

// their optical depth from a point (meters, the world's, at an altitude, km) toward the sun (toSun, a unit vector): a few
// steps up through them to three of their scale heights above the point's altitude, the steps' places offset by a share of
// a step (turned every frame by the cell, see ComputeFogScattering), so that a bank's top is lit and its inside shaded by
// what lies between, as they are; the steps no longer than the banks' height over a sine of a tenth toward a low sun
public float FogBankDepthToSun(FogMedium medium, float3 meters, float altitude, float3 toSun, float offset)
{
	if (!(medium.fogBanks.x > 0.0))
		return 0.0;
	float above = 3.0 * medium.fogBanks.y - max(altitude - medium.fogBankPlace.w, 0.0); // km
	if (!(above > 0.0))
		return 0.0;
	float way = above / max(toSun.y, 0.1) * 1e3; // meters
	float step = way / float(kFogBankSunStepCount);
	float depth = 0.0;
	for (uint stepIt = 0; stepIt < kFogBankSunStepCount; stepIt++)
	{
		float along = (float(stepIt) + offset) * step;
		depth += FogBankExtinction(medium, meters + toSun * along, altitude + toSun.y * along * 1e-3, kFogBankSunOctaveCount);
	}
	return depth * step * 1e-3; // per km over meters
}
