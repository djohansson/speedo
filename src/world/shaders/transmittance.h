#pragma once

// what a point sees of another (docs/ocean-plan.md, step 10, 3c): the transmittance of the air between them, the
// atmosphere's, the fog's and the clouds' (AirMedium, air.h), as the gpu renders them and the cpu's air (world/air.h)
// asks it, the server's too. slang alone, the one source of both: no bindings. points in meters, the world's (+y up)

#include <world/shaders/atmosphere.h>
#include <world/shaders/clouds.h>
#include <world/shaders/fog.h>

// the steps the fog's banks and the clouds are marched in along a segment (where there are any: the banks below three of
// their scale heights over their floor, the clouds within their layer), each at its middle
public static const uint kAirBankStepCount = 64u;
public static const uint kAirCloudStepCount = 64u;

// a point's altitude (km over the planet's surface), as the sky's eye's: SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE on the
// scene's ground (AirMedium::sky's y), none lower
public float AirAltitude(AirMedium medium, float3 meters)
{
	return SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE + max(meters.y - medium.sky.y, 0.0) * 1e-3;
}

// the clouds' optical depth along a segment from origin (km from the planet's center, the planet's frame: the segment's
// start over its pole) along a unit direction, a way (km): kAirCloudStepCount steps through the nearer of its
// pieces within their layer, at their density with its detail as fine as each step resolves. shift: the start's place
// across the ground (km, the world's x and z), which the planet's frame leaves out
public float AirCloudDepth<Images : ICloudImages>(Images images, CloudMedium medium, float3 origin, float3 direction, float way, float3 shift)
{
	if (!(medium.clouds.x > 0.0))
		return 0.0;
	float bottom = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + medium.clouds.y;
	float top = bottom + medium.clouds.z;
	float near;
	float far;
	if (!CloudSphere(origin, direction, top, near, far) || !(far > 0.0))
		return 0.0;
	float start = max(near, 0.0);
	float end = min(far, way);
	float innerNear;
	float innerFar;
	if (CloudSphere(origin, direction, bottom, innerNear, innerFar))
	{
		// (from under the layer the way out of its base; from in or over it the way to its base)
		if (length(origin) < bottom)
			start = max(start, innerFar);
		else if (innerNear > 0.0)
			end = min(end, innerNear);
	}
	if (!(end > start))
		return 0.0;
	float step = (end - start) / float(kAirCloudStepCount);
	float depth = 0.0;
	for (uint stepIt = 0u; stepIt < kAirCloudStepCount; stepIt++)
	{
		float3 p = origin + direction * (start + (float(stepIt) + 0.5) * step);
		float height = (length(p) - bottom) / (top - bottom);
		if (height >= 0.0 && height <= 1.0)
			depth += CloudDensity(images, medium, p + shift, height, true, step);
	}
	return depth * step * medium.clouds.w;
}

// the fog's banks' optical depth along a segment (from and to, meters; their altitudes, km): kAirBankStepCount steps
// through the piece of it below three of their scale heights over their floor
public float AirBankDepth(FogMedium medium, float3 from, float3 to, float fromAltitude, float toAltitude)
{
	if (!(medium.fogBanks.x > 0.0))
		return 0.0;
	float ceiling = medium.fogBankPlace.w + 3.0 * medium.fogBanks.y;
	float low = min(fromAltitude, toAltitude);
	float high = max(fromAltitude, toAltitude);
	if (!(low < ceiling))
		return 0.0;
	// (the share of the way below the ceiling, from the lower end: altitudes along a segment are linear to a metre's
	// curve over kilometres)
	float below = high > ceiling ? (ceiling - low) / (high - low) : 1.0;
	float start = fromAltitude <= toAltitude ? 0.0 : 1.0 - below;
	float way = distance(from, to) * 1e-3 * below;
	float step = way / float(kAirBankStepCount);
	float depth = 0.0;
	for (uint stepIt = 0u; stepIt < kAirBankStepCount; stepIt++)
	{
		float share = start + below * (float(stepIt) + 0.5) / float(kAirBankStepCount);
		float3 meters = lerp(from, to, share);
		float altitude = lerp(fromAltitude, toAltitude, share);
		depth += FogBankExtinction(medium, meters, altitude, kFogBankOctaveCount) * step;
	}
	return depth;
}

// the transmittance (rgb) of the air from a point to another (meters, the world's): the atmosphere's along the way
// (SkyTransmittanceAlong, in the planet's frame from the first point over its pole), the fog's layers' (FogDepthAlong;
// where it has banks, its haze's and the banks' marched in place of their mean), and the clouds'
public float3 AirTransmittance<Images : ICloudImages>(Images images, AirMedium medium, float3 from, float3 to)
{
	float way = length(to - from) * 1e-3;
	if (!(way > 0.0))
		return float3(1.0, 1.0, 1.0);
	float3 direction = (to - from) * (1e-3 / way);
	float altitude = AirAltitude(medium, from);
	float radius = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + altitude;
	float3 origin = float3(0.0, radius, 0.0);
	float toAltitude = SkyAltitudeAlong(radius, direction.y, way);
	float3 air = SkyTransmittanceAlong(radius, direction.y, way, medium.sky.x);
	float fog = medium.fog.fogBanks.x > 0.0
					? FogLayerDepthAlong(medium.fog.fog.x, medium.fog.fog.y, altitude, toAltitude, way) +
						  AirBankDepth(medium.fog, from, to, altitude, toAltitude)
					: FogDepthAlong(medium.fog, altitude, toAltitude, way);
	float3 shift = float3(from.x, 0.0, from.z) * 1e-3;
	float clouds = AirCloudDepth(images, medium.clouds, origin, direction, way, shift);
	return air * exp(-(fog + clouds));
}

// the segments the gpu's air is checked against the cpu's at (SPEEDO_AIR_DUMP, assettest --air-dump): from an eye
// (meters, the world's), each a direction (its rise, degrees, and its heading, degrees from +x toward +z) and a length
// (m): up through the clouds, slanting through them every way, along the ground and rising out of the fog's banks, and
// (the last, falling) from as far above the eye down through the clouds to it
public static const float3 kAirProbes[SHADER_TYPES_AIR_PROBE_COUNT] = {
	float3(90.0, 0.0, 6000.0), float3(20.0, 0.0, 20000.0), float3(10.0, 90.0, 30000.0), float3(40.0, 180.0, 8000.0),
	float3(5.0, 270.0, 30000.0), float3(2.0, 45.0, 2000.0), float3(0.5, 135.0, 300.0), float3(-90.0, 0.0, 5000.0),
};

public void AirProbe(uint index, float3 eye, out float3 from, out float3 to)
{
	float3 probe = kAirProbes[index];
	float rise = probe.x * (kSkyPi / 180.0);
	float heading = probe.y * (kSkyPi / 180.0);
	float3 direction = float3(cos(rise) * cos(heading), sin(rise), cos(rise) * sin(heading));
	from = eye;
	to = eye + direction * probe.z;
	// (the last, down to the eye from as far above it)
	if (probe.x < 0.0)
	{
		from = eye - direction * probe.z;
		to = eye;
	}
}
