#pragma once

// the atmosphere's medium (docs/ocean-plan.md, step 10, 3c): what Earth's air holds at a point and what it lets through
// along a way, after Hillaire 2020 (see gfx's sky.h, which draws the sky from it): its densities, scattering and
// extinction, their means along a segment, its transmittance along a ray worked out in steps, and its phase functions.
// pure functions of world/shaders/air.h's constants, slang alone, the one source of the gpu's sky and the cpu's air: no
// bindings, no tables. distances in km, the planet's center at the origin, +y up


public static const float kSkyPi = 3.14159265358979;

// what the air is made of at an altitude: its scattering (air and aerosols), the air's and the aerosols' apart (for their
// phase functions), and its extinction (both scatter, aerosols absorb a little, ozone absorbs). aerosols: how much of
// them there is, times Hillaire's (EnvironmentData::skyAtmosphere's x: how clear the air is)
public struct SkyMedium
{
	public float3 scattering;
	public float3 extinction;
	public float3 rayleigh;
	public float mie;
};

public SkyMedium SkyMediumOf(float rayleighDensity, float mieDensity, float ozoneDensity)
{
	SkyMedium medium;
	medium.rayleigh = float3(SHADER_TYPES_ATMOSPHERE_RAYLEIGH_R, SHADER_TYPES_ATMOSPHERE_RAYLEIGH_G, SHADER_TYPES_ATMOSPHERE_RAYLEIGH_B) * rayleighDensity;
	medium.mie = SHADER_TYPES_ATMOSPHERE_MIE_SCATTERING * mieDensity;
	medium.scattering = medium.rayleigh + medium.mie;
	medium.extinction = medium.rayleigh + SHADER_TYPES_ATMOSPHERE_MIE_EXTINCTION * mieDensity +
						float3(SHADER_TYPES_ATMOSPHERE_OZONE_R, SHADER_TYPES_ATMOSPHERE_OZONE_G, SHADER_TYPES_ATMOSPHERE_OZONE_B) * ozoneDensity;
	return medium;
}

public float SkyOzoneDensity(float altitude)
{
	return max(0.0, 1.0 - abs(altitude - SHADER_TYPES_ATMOSPHERE_OZONE_CENTER) / SHADER_TYPES_ATMOSPHERE_OZONE_HALF_WIDTH);
}

public SkyMedium SkyMediumAt(float altitude, float aerosols)
{
	return SkyMediumOf(
		exp(-altitude / SHADER_TYPES_ATMOSPHERE_RAYLEIGH_SCALE_HEIGHT), exp(-altitude / SHADER_TYPES_ATMOSPHERE_MIE_SCALE_HEIGHT) * aerosols,
		SkyOzoneDensity(altitude));
}

// an exponential layer's mean density along a straight segment between two altitudes (km): its scale height times the
// difference of its ends' densities over the altitudes' difference (the middle's where they are the same)
public float SkyExponentialMean(float altitude0, float altitude1, float scaleHeight)
{
	float low = min(altitude0, altitude1);
	float high = max(altitude0, altitude1);
	return high - low > 1e-4 * scaleHeight ? (exp(-low / scaleHeight) - exp(-high / scaleHeight)) * scaleHeight / (high - low)
										   : exp(-0.5 * (low + high) / scaleHeight);
}

// the medium's mean along a straight segment between two altitudes (km): the exponential layers' exactly, the ozone's at
// the middle. a step kilometres long taken at a point missed the layers it crossed (see ComputeAerialPerspective)
public SkyMedium SkyMediumAlong(float altitude0, float altitude1, float aerosols)
{
	return SkyMediumOf(
		SkyExponentialMean(altitude0, altitude1, SHADER_TYPES_ATMOSPHERE_RAYLEIGH_SCALE_HEIGHT),
		SkyExponentialMean(altitude0, altitude1, SHADER_TYPES_ATMOSPHERE_MIE_SCALE_HEIGHT) * aerosols,
		SkyOzoneDensity(0.5 * (altitude0 + altitude1)));
}

// the distance along a ray (from origin, a unit direction) to a sphere around the planet's center: where it crosses it
// ahead, the nearer, -1 if it doesn't
public float SkySphere(float3 origin, float3 direction, float radius)
{
	float b = dot(origin, direction);
	float c = dot(origin, origin) - radius * radius;
	float discriminant = b * b - c;
	if (discriminant < 0.0)
		return -1.0;
	float root = sqrt(discriminant);
	if (-b - root >= 0.0)
		return -b - root;
	return -b + root >= 0.0 ? -b + root : -1.0;
}

// the altitude (km) of the point a distance (km) along a ray from radius r at mu, no lower than the ground's (as the
// transmittance table has it): the radius's difference from the ground's without subtracting the two (in floats a radius
// over 6000 km is a quarter of a metre apart)
public float SkyAltitudeAlong(float r, float mu, float distance)
{
	const float bottom = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	float there = sqrt(max(r * r + distance * distance + 2.0 * r * distance * mu, 0.0));
	return max((distance * (distance + 2.0 * r * mu) + (r - bottom) * (r + bottom)) / (there + bottom), 0.0);
}

// how many pieces of a segment on each side of its lowest point SkyTransmittanceAlong takes the air's medium over: each
// exact for the exponential layers if its altitude were linear along it, which over the planet's curve it isn't (most
// near the lowest point, where it is quadratic): from the ground along the horizon, the optical depth to 30 km is within
// 2e-4 of a fine march's, to 300 km within 1.2%
public static const uint kSkyDepthPieceCount = 4u;

// the transmittance from radius r at mu to the point a distance (km) along it: the air's optical depth along the way
// (SkyMediumAlong over kSkyDepthPieceCount pieces each side of its lowest point), of the air's aerosols (SkyMediumAt's).
// not as the table's to the top of the atmosphere from the nearer over the farther's (Bruneton 2017's GetTransmittance):
// along the horizon both are nearly nothing, the blue's under what the table's half floats hold, and the sea under it
// took the blue's transmittance as none, a yellow band at the horizon
public float3 SkyTransmittanceAlong(float r, float mu, float distance, float aerosols)
{
	float lowest = clamp(-r * mu, 0.0, distance);
	float3 depth = 0.0;
	for (uint sideIt = 0; sideIt < 2u; sideIt++)
	{
		float start = sideIt == 0u ? 0.0 : lowest;
		float end = sideIt == 0u ? lowest : distance;
		if (!(end > start))
			continue;
		float step = (end - start) / float(kSkyDepthPieceCount);
		float from = SkyAltitudeAlong(r, mu, start);
		for (uint pieceIt = 1u; pieceIt <= kSkyDepthPieceCount; pieceIt++)
		{
			float to = SkyAltitudeAlong(r, mu, start + float(pieceIt) * step);
			depth += SkyMediumAlong(from, to, aerosols).extinction * step;
			from = to;
		}
	}
	return exp(-depth);
}

// whether the sun is above the planet's horizon from a point
public float SkySunVisible(float3 position, float3 sunDirection)
{
	return SkySphere(position, sunDirection, SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS) >= 0.0 ? 0.0 : 1.0;
}

// the phase functions: air's (Rayleigh), and the aerosols' (Cornette and Shanks, of an asymmetry g)
public float SkyRayleighPhase(float cosine)
{
	return 3.0 / (16.0 * kSkyPi) * (1.0 + cosine * cosine);
}

public float SkyCornetteShanksPhase(float cosine, float g)
{
	float k = 3.0 / (8.0 * kSkyPi) * (1.0 - g * g) / (2.0 + g * g);
	return k * (1.0 + cosine * cosine) / pow(max(1.0 + g * g - 2.0 * g * cosine, 1e-6), 1.5);
}

public float SkyMiePhase(float cosine)
{
	return SkyCornetteShanksPhase(cosine, SHADER_TYPES_ATMOSPHERE_MIE_G);
}
