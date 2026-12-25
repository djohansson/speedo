// image based lighting: environment lookups (prefiltered radiance, sheen, irradiance), the sky. a part of shaders.slang

implementing speedo;

#include "bindings.h"

// the environment (see EnvironmentData): a world direction in the panorama's space, turned back by its rotation
float3 EnvironmentDirection(float3 d)
{
	float angle = -gPushConstants.environmentRotation;
	float c = cos(angle);
	float s = sin(angle);
	return float3(c * d.x + s * d.z, d.y, -s * d.x + c * d.z);
}

// where a direction (in the panorama's space) is in the panorama (as gfx::environment::Panorama)
float2 EnvironmentCoordinates(float3 d)
{
	return float2(0.5 + atan2(d.z, d.x) / kTwoPi, acos(clamp(d.y, -1.0, 1.0)) / kPi);
}

// where a height y in the scene is among the fog's levels of the irradiance (see ComputeFogIrradiance): they are evenly
// spaced in the fog's optical depth straight up from them over the ground's, so that they follow both its layers wherever
// they lie, the last above it all; level: the one at or below y, along: how far toward the next. false where there is
// no fog (FogToSky's)
bool FogIrradianceAt(AerialPerspectiveData data, float y, out uint level, out float along)
{
	const uint levelCount = SHADER_TYPES_FOG_IRRADIANCE_LEVEL_COUNT;
	level = 0u;
	along = 0.0;
	if (data.enabled == 0u || data.fog.x <= 0.0 || data.fogIrradiance == 0u)
		return false;
	float ground = FogDepthToSky(data, AerialPerspectiveAltitude(data, data.groundHeight), 1.0);
	if (!(ground > 0.0))
		return false;
	float above = FogDepthToSky(data, AerialPerspectiveAltitude(data, y), 1.0) / ground;
	float at = (1.0 - saturate(above)) * float(levelCount - 1u);
	level = min(uint(at), levelCount - 2u);
	along = saturate(at - float(level));
	return true;
}

// the radiance a white Lambertian surface of normal n at a height y in the scene reflects (as
// gfx::environment::EvaluateIrradiance), scaled by the intensity: the sky's, what the clouds change of it (see
// ComputeCloudIrradiance; none where the pipeline is specialized without them), and the fog near the ground seen from y
// (between its levels, see FogIrradianceAt), as the indirect lighting's rays that meet nothing take it
// (EnvironmentRadianceSeenFrom): the clips' light faded into the sky's without the fog, brighter by the banks' light it
// leaves out (a square of the clipmap's on the ground alone, voxels of it in the banks), and what stands above the fog
// takes the sky clear
float3 EnvironmentIrradiance(EnvironmentData environment, float3 n, float y)
{
	const uint levelCount = SHADER_TYPES_FOG_IRRADIANCE_LEVEL_COUNT;
	float basis[9] = ShBasis(EnvironmentDirection(n));
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	bool clouds = !Skipped(SHADER_TYPES_LAYERS_CLOUDS) && data.cloudEnvironment.x > 0.0;
	uint level;
	float along;
	bool fog = FogIrradianceAt(data, y, level, along);
	float3 result = 0.0;
	[ForceUnroll]
	for (uint i = 0; i < 9; i++)
	{
		float3 coefficient = environment.irradiance[i].rgb;
		if (clouds)
			coefficient += gTextures[SHADER_TYPES_IRRADIANCE_CHANGES_TEXTURE].Load(int3(i, 0, 0)).rgb;
		if (fog)
		{
			float3 below = gTextures[SHADER_TYPES_IRRADIANCE_CHANGES_TEXTURE].Load(int3(i, 1 + level, 0)).rgb;
			float3 next = level + 2u < levelCount ? gTextures[SHADER_TYPES_IRRADIANCE_CHANGES_TEXTURE].Load(int3(i, 2 + level, 0)).rgb : float3(0.0);
			coefficient += lerp(below, next, along);
		}
		result += coefficient * basis[i];
	}
	return max(result, 0.0) * gPushConstants.environmentIntensity;
}

// the environment's mean radiance (its irradiance's first term's), with the clouds', scaled by the intensity
float3 EnvironmentMean(EnvironmentData environment)
{
	float3 coefficient = environment.irradiance[0].rgb;
	if (!Skipped(SHADER_TYPES_LAYERS_CLOUDS) && gAerialPerspectiveData[gPushConstants.frameIndex][0].cloudEnvironment.x > 0.0)
		coefficient += gTextures[SHADER_TYPES_IRRADIANCE_CHANGES_TEXTURE].Load(int3(0, 0, 0)).rgb;
	return max(coefficient * kShL0, 0.0) * gPushConstants.environmentIntensity;
}

// the luminance of that mean's part that is the sun's light on surfaces (the environment's alpha, projected with the
// irradiance: see EnvironmentSky)
float EnvironmentMeanSunLit(EnvironmentData environment)
{
	return max(environment.irradiance[0].w * kShL0, 0.0) * gPushConstants.environmentIntensity;
}

// the moon's disk along d (see EnvironmentData::skyMoon): a sphere lit by the sun on its phase, its normal at the disk's
// point facing the viewer at the middle (the moon's direction, reversed) and leaning out to its edge, Lambertian (its
// radiance by the normal's cosine to the sun), skyMoonRadiance being the disk's mean over the share of a lit sphere's
// light the phase shows, so that the disk gives the moon's illuminance; its edge soft over a fifth of its radius, as the
// sun's. not yet: the earthshine on its dark side, its maria
float3 SkyMoonDisk(EnvironmentData environment, float3 d)
{
	float3 moon = environment.skyMoon.xyz;
	float radius = acos(clamp(environment.skyMoon.w, -1.0, 1.0));
	if (radius <= 0.0 || environment.skyMoonRadiance.w <= 0.0)
		return 0.0;
	float angle = 2.0 * asin(min(0.5 * length(d - moon), 1.0));
	float disk = 1.0 - smoothstep(radius * 0.9, radius * 1.1, angle);
	if (disk <= 0.0)
		return 0.0;
	float3 across = (d - moon * dot(d, moon)) / max(sin(radius), 1e-6); // the disk's point from its middle, in radii
	float3 normal = normalize(across - moon * sqrt(saturate(1.0 - dot(across, across))));
	return environment.skyMoonRadiance.rgb * saturate(dot(normal, environment.skySun.xyz)) * disk;
}

uint SkyStarHash(uint2 cell)
{
	uint hash = (cell.x * 0x8da6b343u) ^ (cell.y * 0xd8163841u);
	hash ^= hash >> 13;
	hash *= 0x7feb352du;
	hash ^= hash >> 15;
	return hash;
}

// the stars along d, once the sun is below the horizon (by day the sky outshines them a thousand to one): the celestial
// sphere's octahedral grid of SHADER_TYPES_SKY_STAR_CELL_COUNT cells a side (GiOctahedral, the north celestial pole at its
// middle), a cell in eighty or so holding a star (by its hash) at a point of it, of a magnitude drawn so that their count
// grows with faintness as the sky's does (three times a magnitude, from the brightest, -1.5, to the eye's faintest, 6.5:
// some twelve thousand, seven of them brighter than 0), each a Gaussian as wide as a pixel of the shading view (ViewRay
// a pixel apart) carrying the illuminance a star of its magnitude gives (2.5 microlux at magnitude 0), the 3x3 cells about
// the direction's searched so that a star near a cell's edge isn't missed (a cell past the map's edge folded back onto
// it: an edge's two halves are the same meridian, mirrored). in the equatorial frame: the direction's hour angle and
// declination by the latitude, its right ascension by the local sidereal time (skyNight.xy; the panorama's +x east, +y
// up, -z north), so the sky turns through the night and with the latitude. not yet: the real catalogue, the air dimming
// them toward the horizon, the Milky Way, the planets
float3 SkyStars(EnvironmentData environment, float3 d)
{
	if (environment.skySun.y > 0.0 || environment.skySunRadiance.w <= 0.0)
		return 0.0;
	float latitude = environment.skyNight.y;
	float3 local = float3(d.x, d.y, -d.z); // east, up, north
	float sinDeclination = local.y * sin(latitude) + local.z * cos(latitude);
	float hourAngle = atan2(-local.x, local.y * cos(latitude) - local.z * sin(latitude));
	float ascension = environment.skyNight.x - hourAngle;
	float cosDeclination = sqrt(saturate(1.0 - sinDeclination * sinDeclination));
	float3 equatorial = float3(cosDeclination * cos(ascension), cosDeclination * sin(ascension), sinDeclination);
	int cells = int(SHADER_TYPES_SKY_STAR_CELL_COUNT);
	int2 cell = int2(floor((GiOctahedral(equatorial) * 0.5 + 0.5) * float(cells)));
	ViewData view = gViewData[gPushConstants.frameIndex][min(gShadingViewId, SHADER_TYPES_SPLIT_VIEW_COUNT - 1u)];
	float pixelAngle = max(length(ViewRay(view, float2(0.0, 2.0 / max(view.viewport.w, 1.0))) - ViewRay(view, float2(0.0, 0.0))), 1e-5);
	float sigma = 0.7 * pixelAngle;
	float3 light = 0.0;
	for (int y = -1; y <= 1; y++)
		for (int x = -1; x <= 1; x++)
		{
			int2 other = cell + int2(x, y);
			if (other.x < 0)
				other = int2(0, cells - 1 - other.y);
			else if (other.x >= cells)
				other = int2(cells - 1, cells - 1 - other.y);
			if (other.y < 0)
				other = int2(cells - 1 - other.x, 0);
			else if (other.y >= cells)
				other = int2(cells - 1 - other.x, cells - 1);
			uint hash = SkyStarHash(uint2(other));
			if ((hash & 0xffu) >= 3u)
				continue;
			float2 point = (float2(other) + float2(float((hash >> 8) & 0xffu), float((hash >> 16) & 0xffu)) / 255.0) / float(cells) * 2.0 - 1.0;
			float3 star = GiFromOctahedral(point);
			float u = (float(SkyStarHash(uint2(hash, 0x9e3779b9u))) + 0.5) / 4294967296.0;
			float magnitude = max(6.5 + 2.0 * log10(u), -1.5);
			float illuminance = 2.5e-6 * SHADER_TYPES_ATMOSPHERE_LUX * pow(10.0, -0.4 * magnitude);
			float angle = length(star - equatorial);
			light += illuminance / (kTwoPi * sigma * sigma) * exp(-0.5 * angle * angle / (sigma * sigma));
		}
	return light;
}

// the sky's glow along a direction (in the panorama's space): its view of itself (see sky.h) lit by the sun (from the
// shading view's eye at its altitude, where the sky's views from the eyes are made, ComputeSkyEyeView, else from the
// ground: the environment's own table, half a metre up, which lights the scene), by the moon where it is up (from the
// ground), and the night's glow; without the sun's and the moon's disks and the stars, which SkyRadiance adds. as the views
// show it, the planet's ground below the horizon (see SkyGlow)
float3 SkyGlowSeen(EnvironmentData environment, float3 d)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData aerial = gAerialPerspectiveData[frameIndex][0];
	float3 color;
	if (aerial.skyEyeView != 0u && gShadingViewId < SHADER_TYPES_SPLIT_VIEW_COUNT)
	{
		float r = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(aerial, gViewData[frameIndex][gShadingViewId].eyePosition.y);
		color = SkyViewRadianceFrom(
			gTextures[SHADER_TYPES_SKY_EYE_VIEW_TEXTURE], gSamplers[environment.samplerId], d, environment.skySun.xyz, r, gShadingViewId,
			SHADER_TYPES_SPLIT_VIEW_COUNT);
	}
	else
		color = SkyViewRadiance(gTextures[SHADER_TYPES_SKY_VIEW_TEXTURE], gSamplers[environment.samplerId], d, environment.skySun.xyz);
	color += environment.skyNight.z;
	if (environment.skyMoonRadiance.w > 0.0)
		color += SkyViewRadiance(gTextures[SHADER_TYPES_SKY_MOON_VIEW_TEXTURE], gSamplers[environment.samplerId], d, environment.skyMoon.xyz);
	return color;
}

// the same, below the horizon over the sea the sea's (SkySeaRadiance, as the environment's panorama has it: EnvironmentSky):
// where the direction from the eye the sky is seen from (SkyGlowSeen's) meets the planet, the sky mirrored about the sea
// there (the cosine of the direction's angle from its normal, by the eye's radius; the direction's own height from the
// ground). an eye up in the air has its horizon under the horizontal, and what it sees between them is the sky past the
// planet's edge: taken as the sea from the horizontal down, as it was, that was a dark band over the ocean's horizon from
// 100 m up, as tall as the horizon's dip, wherever far clouds didn't hide it (the user's report)
//
// one way out, and the sky looked up once, along the way found for it: returned early from, each return had its copy of the
// lookups wherever the sky is, which is dozens of places in the kernels that shade
float3 SkyGlow(EnvironmentData environment, float3 d)
{
	float cosView = SkySeaOn(environment) ? -d.y : 0.0; // above 0 only where the direction meets the sea
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData aerial = gAerialPerspectiveData[frameIndex][0];
	if (cosView > 0.0 && aerial.skyEyeView != 0u && gShadingViewId < SHADER_TYPES_SPLIT_VIEW_COUNT)
	{
		// (the planet's radius squared less the direction's line's distance from its center squared: by the altitude, which
		// keeps its precision)
		const float radius = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
		float altitude = AerialPerspectiveAltitude(aerial, gViewData[frameIndex][gShadingViewId].eyePosition.y);
		float r = radius + altitude;
		float under = r * d.y * r * d.y - altitude * (2.0 * radius + altitude);
		cosView = under > 0.0 ? min(sqrt(under) / radius, 1.0) : 0.0;
	}
	bool sea = cosView > 0.0;
	float3 seen = d;
	if (sea)
	{
		float across = length(d.xz);
		float2 level = across > 1e-6 ? d.xz / across : float2(1.0, 0.0);
		seen = float3(level.x * sqrt(1.0 - cosView * cosView), cosView, level.y * sqrt(1.0 - cosView * cosView));
	}
	float3 glow = SkyGlowSeen(environment, seen);
	if (sea)
		glow = SkySeaRadiance(environment.skySea, glow, cosView, SkySunIrradiance(environment), environment.skySun.y);
	return glow;
}

// the sky's radiance in a direction, sun included (see EnvironmentData::skySun): its glow, and the sun's disk through the
// atmosphere, its edge soft over a fifth of its radius (a pixel or two; the angle as twice the asin of half the chord,
// which keeps its precision where acos of the cosine loses it); then the night's: the moon's disk on its phase and the
// stars
float3 SkySunDisk(EnvironmentData environment, float3 d)
{
	float radius = acos(environment.skySun.w);
	float angle = 2.0 * asin(min(0.5 * length(d - environment.skySun.xyz), 1.0));
	return environment.skySunRadiance.rgb * (1.0 - smoothstep(radius * 0.9, radius * 1.1, angle));
}

float3 SkyRadiance(EnvironmentData environment, float3 d)
{
	float3 color = SkyGlow(environment, d);
	color += SkySunDisk(environment, d);
	if (environment.skyMoonRadiance.w > 0.0)
		color += SkyMoonDisk(environment, d);
	return color + SkyStars(environment, d);
}

// what the backdrop shows at the horizon in a direction's azimuth: the sky's glow there (the environment's panorama,
// where the environment is a file's), through the fog near the ground along the horizon, from a height y in the scene
// (FogToSky); the gray clear color without the backdrop. for the ground plane's horizon (see GroundHorizonHaze)
float3 BackdropHorizon(EnvironmentData environment, float3 direction, float y)
{
	if (gPushConstants.environmentBackdrop == 0u)
		return 0.2;
	float across = length(direction.xz);
	float3 horizon = across > 1e-6 ? float3(direction.x, 0.0, direction.z) / across : float3(0.0, 0.0, -1.0);
	float3 d = EnvironmentDirection(horizon);
	float3 glow = environment.skySunRadiance.w > 0.0
					  ? SkyGlow(environment, d)
					  : gTextures[environment.textureId].SampleLevel(gSamplers[environment.samplerId], EnvironmentCoordinates(d), 0.0).rgb;
	glow *= gPushConstants.environmentIntensity;
	float3 fogLight;
	float3 fogTransmittance;
	FogToSky(gAerialPerspectiveData[gPushConstants.frameIndex][0], horizon, y, 0.0, 1.0, fogLight, fogTransmittance);
	return glow * fogTransmittance + fogLight;
}

// the radiance reflected along r, prefiltered for a roughness (the split sum's first term), scaled by the intensity.
// roughness 0 is the panorama itself, as the backdrop shows it. the sky is evaluated where it is sharper than its
// panorama: below the first prefiltered level's roughness, blending into it. without the clouds (EnvironmentRadiance
// has them). prefiltered: the caller's roughness is the first prefiltered level's or more (kLevelCount in
// gfx/environment.h), whose lookup leaves the sky's evaluation out of its code
float3 EnvironmentRadianceClear(EnvironmentData environment, float3 r, float roughness)
{
	return EnvironmentRadianceClearSunLit(environment, r, roughness).rgb;
}

// the same, and in a the luminance of its part that is the sun's light on surfaces (the environment's alpha, see
// EnvironmentSky; below the first level, where the sky is evaluated sharper, the levels')
float4 EnvironmentRadianceClearSunLit(EnvironmentData environment, float3 r, float roughness, constexpr bool prefiltered = false)
{
	float lod = roughness * (environment.levelCount - 1.0);
	float3 d = EnvironmentDirection(r);
	float2 uv = EnvironmentCoordinates(d);
	float4 sampled = gTextures[environment.textureId].SampleLevel(gSamplers[environment.samplerId], uv, lod);
	if (!prefiltered && environment.skySunRadiance.w > 0.0 && lod < 1.0)
		sampled.rgb = lerp(SkyRadiance(environment, d), sampled.rgb, lod);
	return sampled * gPushConstants.environmentIntensity;
}

// the backdrop along r under the clouds: the environment's radiance as the backdrop shows it (EnvironmentRadiance at
// roughness 0), with the sky's sun's and moon's disks apart (disks), for the composite to take them through the clouds
// by all of what is in their way (see CloudDiskTransmittance): a disk is a hundred thousand times as bright as the
// cloud its light falls on, and shows through what the clouds' image holds as opaque
float3 BackdropRadiance(EnvironmentData environment, float3 r, out float3 disks)
{
	disks = 0.0;
	if (!(environment.skySunRadiance.w > 0.0))
		return EnvironmentRadianceClear(environment, r, 0.0);
	float3 d = EnvironmentDirection(r);
	disks = SkySunDisk(environment, d);
	if (environment.skyMoonRadiance.w > 0.0)
		disks += SkyMoonDisk(environment, d);
	disks *= gPushConstants.environmentIntensity;
	return (SkyGlow(environment, d) + SkyStars(environment, d)) * gPushConstants.environmentIntensity;
}

// the environment's radiance along r for a roughness with the clouds in front of it (CloudEnvironmentAt: what they let
// through of it and the light they add, from their map of the sky as the eye sees it): what reflections, the indirect
// lighting's rays and the fog take of the environment. the backdrop has the clouds themselves (see BackdropRadiance)
// (the clouds as wide as cloudRoughness has them, where a lookup takes them wider than the environment behind them: the
// fog's, see FogAround)
float3 EnvironmentRadiance(EnvironmentData environment, float3 r, float roughness, float cloudRoughness)
{
	return EnvironmentRadianceSunLit(environment, r, roughness, cloudRoughness).rgb;
}

// the same, and in a the luminance of its part that is the sun's light on surfaces (EnvironmentRadianceClearSunLit's,
// what the clouds before it let through: theirs is the sky's). prefiltered: as EnvironmentRadianceClearSunLit's
float4 EnvironmentRadianceSunLit(EnvironmentData environment, float3 r, float roughness, float cloudRoughness, constexpr bool prefiltered = false)
{
	float4 clear = EnvironmentRadianceClearSunLit(environment, r, roughness, prefiltered);
	// (none where the pipeline is specialized without them, SHADER_TYPES_LAYERS_CLOUDS)
	if (Skipped(SHADER_TYPES_LAYERS_CLOUDS))
		return clear;
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	if (!(data.cloudEnvironment.x > 0.0))
		return clear;
	float4 clouds = CloudEnvironmentAt(r, cloudRoughness);
	return float4(clear.rgb * clouds.a + clouds.rgb, clear.a * clouds.a);
}

float3 EnvironmentRadiance(EnvironmentData environment, float3 r, float roughness)
{
	return EnvironmentRadiance(environment, r, roughness, roughness);
}

// the environment's radiance along r without what lights the scene as lights, with the clouds in front of it: the sky as
// sharp as it is without its sun's and moon's disks; a file's panorama at its first prefiltered level, the sharpest
// that is without its dominant lights (level 0 is the panorama with them, see gfx/environment.h). what a ray that
// takes the lights' light at what it meets takes where it meets nothing: with the disks (EnvironmentRadiance at a
// roughness of 0, SkyRadiance) the few paths of the path traced reference that left toward the sun took its light a
// second time, white specks that grew in number with its frames (MovingInterior's pose)
float3 EnvironmentRadianceWithoutLights(EnvironmentData environment, float3 r)
{
	if (!(environment.skySunRadiance.w > 0.0))
		return EnvironmentRadiance(environment, r, 1.0 / max(environment.levelCount - 1.0, 1.0));
	float3 disks;
	float3 clear = BackdropRadiance(environment, r, disks);
	if (Skipped(SHADER_TYPES_LAYERS_CLOUDS))
		return clear;
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	if (!(data.cloudEnvironment.x > 0.0))
		return clear;
	float4 clouds = CloudEnvironmentAt(r, 0.0);
	return clear * clouds.a + clouds.rgb;
}

// that radiance as it is seen from a height y in the scene, through the fog near the ground toward the sky (FogToSky,
// as a traced reflection's miss takes it): what the indirect lighting's rays that meet nothing take (the probes', the
// surface cache's, the final gather's, and the references'), the light the eye would see that way. they took the
// environment prefiltered at a roughness of 0.6 and nothing of the fog until 2026-12-06: a lobe 54 degrees across,
// which brings the bright sky a wall hides into the gap a ray leaves through, as a thick fog's scattering does and
// clear air doesn't. against the path traced reference at the user's pose in Sponza's arcade
// (4.0618,0.7091,-3.9331,28.533,-516.943 at 10:30) the floor's indirect light in the sky's light was 2.0 to 2.2 times
// the reference's in the default haze and 0.99 to 1.07 in a 0.05 km fog; so it is 1.06 to 1.07 times and 0.95 to 1.03
float3 EnvironmentRadianceSeenFrom(EnvironmentData environment, float3 r, float y)
{
	float3 fogLight;
	float3 fogTransmittance;
	FogToSky(gAerialPerspectiveData[gPushConstants.frameIndex][0], r, y, 0.0, 1.0, fogLight, fogTransmittance);
	return EnvironmentRadianceWithoutLights(environment, r) * fogTransmittance + fogLight;
}

// the diffuse light under the sea from its tables (SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE, the water type's from
// OceanData::diffuseRow), per unit of the irradiance on the sea: a table's (0 what a point scatters toward the eye, per m per
// sr; 1 the light along the eye's way, per sr) of a source (0 the sun overhead less its direct beam's first scattering, 1 an
// even sky) at a depth (m: between the table's depths, dense near the surface, log-linear; none deeper than the deepest's,
// OceanData::waterPure's a) and the cosine of the eye's way from straight up (between its directions, 15 degrees apart,
// linear)
float3 OceanDiffuseSeen(OceanData ocean, uint table, uint source, float depth, float up)
{
	const uint depthCount = SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT;
	const uint directionCount = SHADER_TYPES_OCEAN_DIFFUSE_DIRECTION_COUNT;
	float scale = ocean.waterPure.w;
	float share = saturate(max(depth, 0.0) / scale);
	uint near = min(uint(float(depthCount - 1u) * pow(share, 1.0 / 3.0)), depthCount - 2u);
	float nearDepth = scale * pow(float(near) / float(depthCount - 1u), 3.0);
	float farDepth = scale * pow(float(near + 1u) / float(depthCount - 1u), 3.0);
	float along = saturate((share * scale - nearDepth) / (farDepth - nearDepth));
	float way = acos(clamp(up, -1.0, 1.0)) / kPi * float(directionCount - 1u);
	uint first = min(uint(way), directionCount - 2u);
	float across = saturate(way - float(first));
	uint row = ocean.diffuseRow + (table * SHADER_TYPES_OCEAN_DIFFUSE_SOURCE_COUNT + source) * depthCount + near;
	Texture2D tables = gTextures[SHADER_TYPES_OCEAN_DIFFUSE_TEXTURE];
	float3 nearLight = lerp(tables.Load(int3(first, row, 0)).rgb, tables.Load(int3(first + 1u, row, 0)).rgb, across);
	float3 farLight = lerp(tables.Load(int3(first, row + 1u, 0)).rgb, tables.Load(int3(first + 1u, row + 1u, 0)).rgb, across);
	return exp(lerp(log(max(nearLight, 1e-30)), log(max(farLight, 1e-30)), along));
}

// what a directional light's beam under the sea scatters once toward an eye along an endless way from depth (m) in direction
// (a unit vector, the eye's), or to the surface where it looks up, per unit of the light's intensity: its beam bent in through
// the mean surface (toLight, the way to it bent, and through, what is let in over the beam's area at the surface,
// LightWater's), each of the water type's wavelengths dimmed by the water over its way down and over the eye's way
// (OceanSeenOptics': the particles' forward cone stays in the beam), scattered by the two phase functions at the angle,
// summed as the water's color weighs them (OceanData::waterRgb). in closed form: along the eye's way the beam's light
// falls by exp(-c depth / bent), the eye's by exp(-c t)
float3 OceanBeamSeen(OceanData ocean, float3 toLight, float through, float depth, float3 direction)
{
	float cosine = dot(toLight, direction);
	float pure = OceanPurePhase(cosine);
	float particles = OceanParticlePhaseSeen(cosine);
	float bent = toLight.y;
	// (looking up the way ends at the surface, after reach; the light falls along it by c (1 - up / bent))
	float up = direction.y;
	float reach = up > 0.0 ? depth / up : 0.0;
	float3 light = 0.0;
	// ([unroll], not [ForceUnroll]: a long loop over the water's samples in a buffer, faster rolled in the kernels that call it;
	// it indexes nothing local by its counter, see docs/notes/core.md, "Shader loops")
	[unroll]
	for (uint it = 0u; it < SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT; it++)
	{
		float3 optics = OceanSeenOptics(ocean.waterOptics[it].xyz);
		float scattering = optics.x * optics.y * (optics.z * pure + (1.0 - optics.z) * particles);
		float down = optics.x * depth / bent;
		float rate = optics.x * (1.0 - up / bent);
		float sum;
		if (up > 0.0)
		{
			float gap = rate * reach;
			sum = abs(gap) < 1e-3 ? exp(-down) * reach * (1.0 - 0.5 * gap) : (exp(-down) - exp(-optics.x * reach)) / rate;
		}
		else
			sum = exp(-down) / rate;
		light += ocean.waterRgb[it].rgb * (scattering * sum);
	}
	return max(light * through, 0.0);
}

// what the water scatters toward an eye looking along a way per meter and steradian, per unit of a beam's light at the
// angle's cosine between the beam's way back toward its light and the eye's way (as OceanBeamSeen's), after the beam went
// a length (m) through the water: each of the water type's wavelengths dimmed over the length and scattered by the two
// phase functions (OceanSeenOptics': the particles' forward cone stays in the beam), summed as the water's color weighs them.
// within the cone the particles' as at its edge (OceanParticlePhaseAt's, as OceanParticlePhaseSeen's outside it): the light
// they send on there the seen optics take as the beam's own, but an eye looking along the beam sees it as a glow around the
// light, not in its disc (with OceanParticlePhaseSeen's none, a dark disc of the cone around the sun seen from under the waves)
float3 OceanScatteredAfter(OceanData ocean, float cosine, float length)
{
	float pure = OceanPurePhase(cosine);
	float particles = OceanParticlePhaseAt(cosine) / (1.0 - kOceanParticleConeShare);
	float3 light = 0.0;
	// ([unroll], not [ForceUnroll]: a long loop over the water's samples in a buffer, faster rolled in the kernels that call it;
	// it indexes nothing local by its counter, see docs/notes/core.md, "Shader loops")
	[unroll]
	for (uint it = 0u; it < SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT; it++)
	{
		float3 optics = OceanSeenOptics(ocean.waterOptics[it].xyz);
		light += ocean.waterRgb[it].rgb * (optics.x * optics.y * (optics.z * pure + (1.0 - optics.z) * particles) * exp(-optics.x * length));
	}
	return max(light, 0.0);
}

// the light the water takes from the air, the air's light (AerialPerspectiveData::airLight) where it is a directional light
// over the horizon, and the way to it (toLight)
bool OceanAirLight(out LightData light, out float3 toLight)
{
	toLight = float3(0.0, 1.0, 0.0);
	light = (LightData)0;
	uint airLight = gAerialPerspectiveData[gPushConstants.frameIndex][0].airLight;
	if (airLight == SHADER_TYPES_NO_SHADOW)
		return false;
	light = gLights[airLight];
	toLight = -light.direction.xyz;
	return light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL && toLight.y > 0.0;
}

// the diffuse light under the sea at depth (m) toward an eye looking along direction (a unit vector), per unit of the air's
// light's (OceanAirLight's) intensity and of the sky's, from a table of its (OceanDiffuseSeen's: 0 what a point scatters toward
// the eye, per m per sr; 1 the light along the eye's way, per sr): the sun's by the light's irradiance on the sea and what
// Fresnel's lets in over what it lets in overhead, the sky's by its irradiance
float3 OceanDiffuseLight(OceanData ocean, EnvironmentData environment, uint table, float depth, float3 direction)
{
	float3 light = OceanDiffuseSeen(ocean, table, 1u, depth, direction.y) * (kPi * EnvironmentIrradiance(environment, float3(0.0, 1.0, 0.0), ocean.surface.x));
	LightData sun;
	float3 toLight;
	if (!OceanAirLight(sun, toLight))
		return light;
	float cosine = toLight.y;
	return light + OceanDiffuseSeen(ocean, table, 0u, depth, direction.y) * (sun.intensity.rgb * cosine * (1.0 - OceanFresnelIn(cosine)) / (1.0 - OceanFresnelIn(1.0)));
}

// the light under the sea along an eye's way from depth (m) in direction (a unit vector) where the way meets nothing, per
// unit of the light's (OceanAirLight's) intensity and of the sky's: the diffuse light's (OceanDiffuseLight's along the way)
// and the light's beam's scattered once (OceanBeamSeen)
float3 OceanWaterLight(OceanData ocean, EnvironmentData environment, float depth, float3 direction)
{
	float3 light = OceanDiffuseLight(ocean, environment, 1u, depth, direction);
	LightData sun;
	float3 toLight;
	if (!OceanAirLight(sun, toLight))
		return light;
	float2 across = toLight.xz / kOceanWaterIndex;
	float bent = sqrt(max(1.0 - dot(across, across), 1e-6));
	return light + sun.intensity.rgb * OceanBeamSeen(ocean, float3(across.x, bent, across.y), OceanLightMean(toLight.y) / bent, depth, direction);
}

// the water's environment: what a way under the sea from depth (m) in direction (a unit vector) sees where it meets
// nothing, in the sky's place (where the scene stands on the sea, OceanData::present). the water's light along it
// (OceanWaterLight), and where it looks up what the surface sends down at its end, dimmed by the water over the way
// (OceanWaterLeft): the mean surface's, through the slopes' spread (the angle of OceanData::slopeVariance's deviation either
// side, the window's edge as soft), the sky in Snell's window by what Fresnel's lets out (its radiance n squared over the
// air's: the window's solid angle is as much smaller), with what the surface reflects back down, the water's light mirrored
// (all of it past the critical angle, 48 degrees from straight up). the sky without the lights' disks, through the fog over
// the sea's level (EnvironmentRadianceSeenFrom's): the lights' light comes apart, through the surface (LightWater). made
// into an image each frame (ComputeOceanEnvironment), which the rest look up (OceanEnvironmentAt)
float3 OceanWaterEnvironment(OceanData ocean, EnvironmentData environment, float depth, float3 direction)
{
	float3 light = OceanWaterLight(ocean, environment, depth, direction);
	float up = direction.y;
	if (!(up > 0.0))
		return light;
	// (Fresnel's from the water into the air at the way's angle, as much as it is from the air at the bent way's: the
	// mean of the way's and of the way tilted by the slopes' deviation either side)
	float spread = sqrt(2.0 * ocean.slopeVariance);
	float angle = acos(saturate(up));
	float letOut = 0.0;
	[ForceUnroll]
	for (int side = -1; side <= 1; side++)
	{
		float sine = sin(clamp(angle + float(side) * spread, 0.0, 0.5 * kPi)) * kOceanWaterIndex;
		letOut += sine < 1.0 ? (1.0 - OceanFresnelIn(sqrt(1.0 - sine * sine))) / 3.0 : 0.0;
	}
	float3 mirrored = float3(direction.x, -up, direction.z);
	float3 surface = (1.0 - letOut) * OceanWaterLight(ocean, environment, 0.0, mirrored);
	if (letOut > 0.0)
	{
		float2 bentAcross = direction.xz * kOceanWaterIndex;
		float3 refracted = float3(bentAcross.x, sqrt(max(1.0 - dot(bentAcross, bentAcross), 0.0)), bentAcross.y);
		surface += letOut * kOceanWaterIndex * kOceanWaterIndex * EnvironmentRadianceSeenFrom(environment, refracted, ocean.surface.x);
	}
	return light + surface * OceanWaterLeft(ocean, depth / up);
}

// the water's environment's image (SHADER_TYPES_OCEAN_ENVIRONMENT_RW_TEXTURE, the Ocean Environment pass, each frame the
// scene stands on the sea): OceanWaterEnvironment's at each depth of the diffuse light's tables (a slice each, see
// OceanDiffuseSeen), in the direction of each texel's middle (x around straight up from +x toward +z, y down from
// straight up)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeOceanEnvironment(uint3 id : SV_DispatchThreadID)
{
	const uint width = SHADER_TYPES_OCEAN_ENVIRONMENT_WIDTH;
	const uint height = SHADER_TYPES_OCEAN_ENVIRONMENT_HEIGHT;
	if (id.x >= width || id.y >= height * SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT)
		return;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	uint slice = id.y / height;
	float depth = ocean.waterPure.w * pow(float(slice) / float(SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT - 1u), 3.0);
	float around = (float(id.x) + 0.5) / float(width) * kTwoPi;
	float down = (float(id.y - slice * height) + 0.5) / float(height) * kPi;
	float3 direction = float3(sin(down) * cos(around), cos(down), sin(down) * sin(around));
	float3 light = OceanWaterEnvironment(ocean, gEnvironment[0], depth, direction);
	// (and in the first row's alpha each view's eye's depth under the waves, OceanEyeDepth's: OceanEyeDepthAt's)
	float eye = id.y == 0u && id.x < gPushConstants.viewCount ? OceanEyeDepthAt(ocean, gViewData[gPushConstants.frameIndex][id.x].eyePosition.xyz) : 0.0;
	gRWTextures[SHADER_TYPES_OCEAN_ENVIRONMENT_RW_TEXTURE][id.xy] = float4(light, eye);
}

// how far a view's eye (an index under PushConstants::viewCount) is under the sea's surface, the waves' over it (m; over it,
// negative: OceanDepthAt's), as the Ocean Environment pass found it once for the frame (ComputeOceanEnvironment)
float OceanEyeDepth(uint view)
{
	return gTextures[SHADER_TYPES_OCEAN_ENVIRONMENT_TEXTURE].Load(int3(view, 0, 0)).a;
}

// the water's environment from depth (m) in direction (a unit vector), from its image (ComputeOceanEnvironment's):
// filtered within the slices either side of the depth, between them log-linearly by depth (the light falls about
// exponentially), the deepest's past it
float3 OceanEnvironmentAt(OceanData ocean, float depth, float3 direction)
{
	const uint depthCount = SHADER_TYPES_OCEAN_DIFFUSE_DEPTH_COUNT;
	const float height = float(SHADER_TYPES_OCEAN_ENVIRONMENT_HEIGHT);
	float scale = ocean.waterPure.w;
	float share = saturate(max(depth, 0.0) / scale);
	uint near = min(uint(float(depthCount - 1u) * pow(share, 1.0 / 3.0)), depthCount - 2u);
	float nearDepth = scale * pow(float(near) / float(depthCount - 1u), 3.0);
	float farDepth = scale * pow(float(near + 1u) / float(depthCount - 1u), 3.0);
	float along = saturate((share * scale - nearDepth) / (farDepth - nearDepth));
	float u = frac(atan2(direction.z, direction.x) / kTwoPi);
	// (within its slice, half a texel from its edges)
	float v = clamp(acos(clamp(direction.y, -1.0, 1.0)) / kPi * height, 0.5, height - 0.5);
	float atlasHeight = height * float(depthCount);
	Texture2D image = gTextures[SHADER_TYPES_OCEAN_ENVIRONMENT_TEXTURE];
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	float3 nearLight = image.SampleLevel(wrap, float2(u, (float(near) * height + v) / atlasHeight), 0.0).rgb;
	float3 farLight = image.SampleLevel(wrap, float2(u, (float(near + 1u) * height + v) / atlasHeight), 0.0).rgb;
	return exp(lerp(log(max(nearLight, 1e-20)), log(max(farLight, 1e-20)), along));
}

// whether origin is under the sea's surface (where the scene stands on the sea), and if so the water's environment along r
// from there (OceanEnvironmentAt's): for the reflections and the traced rays that meet nothing, whose sky this takes the
// place of. under the waves where origin is the point the main pass shades
// (LightWaterDepth's); elsewhere (the passes that haven't the waves' images) under the mean level, and a way up only past
// the waves' reach under it (OceanData::seaHeight): the sea's own pixels and its reflections' rays start on its surface,
// in a trough under the mean level, and see the sky
bool EnvironmentUnderWater(EnvironmentData environment, float3 origin, float3 r, out float3 radiance)
{
	radiance = 0.0;
	if (Skipped(SHADER_TYPES_LAYERS_OCEAN))
		return false;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (ocean.present == 0u)
		return false;
	float depth = LightWaterDepth(ocean, origin);
	if (!(gLightWaterKnown && all(origin == gLightWaterAt)) && r.y >= 0.0 && depth <= ocean.seaHeight)
		return false;
	if (!(depth > 0.0))
		return false;
	radiance = OceanEnvironmentAt(ocean, depth, r);
	return true;
}

// the light a way from origin in direction (a unit vector) that meets nothing sees, for the indirect lighting's rays (the
// lights apart): under the sea's mean level where the scene stands on it the water's environment (OceanEnvironmentAt),
// else the sky through the fog (EnvironmentRadianceSeenFrom)
float3 EnvironmentRadianceSeenAt(EnvironmentData environment, float3 r, float3 origin)
{
	if (!Skipped(SHADER_TYPES_LAYERS_OCEAN))
	{
		OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
		float depth = (ocean.surface.x - origin.y) * gPushConstants.metersPerUnit;
		if (ocean.present != 0u && depth > 0.0)
			return OceanEnvironmentAt(ocean, depth, r);
	}
	return EnvironmentRadianceSeenFrom(environment, r, origin.y);
}

// the radiance the sheen (KHR_materials_sheen's Charlie lobe) reflects along r for a sheen roughness, scaled by the
// intensity: its directional albedo times this is the environment's sheen
float3 EnvironmentSheenRadiance(EnvironmentData environment, float3 r, float roughness)
{
	float lod = roughness * (environment.sheenLevelCount - 1.0);
	float2 uv = EnvironmentCoordinates(EnvironmentDirection(r));
	return gTextures[SHADER_TYPES_ENVIRONMENT_SHEEN_TEXTURE].SampleLevel(gSamplers[environment.samplerId], uv, lod).rgb *
		   gPushConstants.environmentIntensity;
}

// the direction to look the prefiltered environment up along for a reflection r about n: the GGX lobe's peak leans from
// r toward n as the roughness grows (Frostbite's dominant direction, Lagarde and de Rousiers), which matters at grazing
// angles, where r skims the horizon but most of a rough lobe's light comes from above it
float3 DominantDirection(float3 n, float3 r, float roughness)
{
	float a = roughness * roughness;
	return normalize(lerp(n, r, (1.0 - a) * (sqrt(1.0 - a) + a)));
}
