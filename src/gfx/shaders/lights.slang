// which lights reach a point (its cluster's, see SHADER_TYPES_CLUSTER_COUNT) and how much of each: LightAttenuation. a
// part of shaders.slang

implementing speedo;

#include "bindings.h"

// the direction from position towards a light (toLight), and how much of its intensity reaches there: by distance (inverse
// square, windowed to 0 at the range, KHR_lights_punctual's recommendation), a spot light's cone, and its shadows
// the lights that may reach position, in the view shaded (gShadingViewId): its cluster's, as a range of gClusterLights (true),
// or all of gLights if the view has no clusters (false: first 0, count the light count)
bool ClusterLights(float3 position, out uint first, out uint count)
{
	uint frameIndex = gPushConstants.frameIndex;
	uint viewId = gShadingViewId;
	ClusterView cluster = gClusterViews[frameIndex][viewId];
	first = 0;
	count = gPushConstants.lightCount;
	if (cluster.enabled == 0)
		return false;

	float4 clip = mul(gViewData[frameIndex][viewId].viewProjection, float4(position, 1.0));
	float2 tiles = float2(SHADER_TYPES_CLUSTER_TILES_X, SHADER_TYPES_CLUSTER_TILES_Y);
	uint2 tile = uint2(clamp(floor((clip.xy / clip.w * 0.5 + 0.5) * tiles), 0.0, tiles - 1.0));
	float distance = max(dot(cluster.depthPlane.xyz, position) + cluster.depthPlane.w, 0.0);
	uint slice = uint(clamp(floor(log2(1.0 + distance * cluster.depthInverseUnit) * cluster.depthScale), 0.0, float(SHADER_TYPES_CLUSTER_SLICES - 1)));
	uint2 range = gClusters[frameIndex][viewId * SHADER_TYPES_CLUSTER_COUNT +
										 (slice * SHADER_TYPES_CLUSTER_TILES_Y + tile.y) * SHADER_TYPES_CLUSTER_TILES_X + tile.x];
	first = range.x;
	count = range.y;
	return true;
}

// whether position is past a light's range (a point or spot light's: a directional light has none, see Scene's
// UpdateLights), by its position and range alone, where none of it reaches (LightFalloff's window, 0 from the range on):
// a loop over a cluster's lights skips the rest of the record of each that doesn't reach the point. ThousandsOfLights'
// clusters list 46 lights a pixel, 4 of which reach it: Main Visibility 2.13 -> 1.78 ms at 2560x1440
bool LightOutOfRange(uint lightIndex, float3 position)
{
	float4 positionRange = gLights[lightIndex].positionRange;
	float3 offset = positionRange.xyz - position;
	return positionRange.w > 0.0 && dot(offset, offset) >= positionRange.w * positionRange.w;
}

float3 LightAttenuation(uint lightIndex, LightData light, float3 position, float3 geometryNormal, out float3 toLight)
{
	float attenuation = LightFalloff(light, position, toLight);
	if (attenuation <= 0.0)
		return 0.0;
	return attenuation * ShadowFactor(lightIndex, light, position, geometryNormal, toLight);
}

// how much of a light's intensity the fog near the ground lets through to position (see AerialPerspectiveData::fog, where
// the air is drawn), toward it (toLight): a directional light's through the layer above, a point or spot light's along
// the way from it
float LightFog(LightData light, float3 position, float3 toLight)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	if (data.enabled == 0u || data.fog.x <= 0.0)
		return 1.0;
	float altitude = AerialPerspectiveAltitude(data, position.y);
	if (light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
		return exp(-FogDepthToSky(data, altitude, toLight.y));
	float km = distance(light.positionRange.xyz, position) * data.metersPerUnit * 1e-3;
	return exp(-FogDepthAlong(data, altitude, AerialPerspectiveAltitude(data, light.positionRange.y), km));
}

// the point the main pass shades (see LightWaterAt) and how far it is under the sea's surface over it, the waves'
// (OceanDepthAt's), found once for all its lights
static bool gLightWaterKnown = false;
static float3 gLightWaterAt = 0.0;
static float gLightWaterDepth = 0.0;

// the waterline on the point the main pass shades moves with the waves (its pass has their images, see OceanDepthAt):
// what is under the sea there and what is over it (SurroundingIor, LightWater, LightMirror) goes by the surface over it
void LightWaterAt(float3 position)
{
	if (Skipped(SHADER_TYPES_LAYERS_OCEAN))
		return;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (ocean.present == 0u)
		return;
	gLightWaterKnown = true;
	gLightWaterAt = position;
	gLightWaterDepth = OceanDepthAt(ocean, position, true);
}

// how far position is under the sea's surface (m; over it, negative): the waves' where it is the point the main pass shades
// (LightWaterAt), else its mean level's (another pass's, or what a ray met)
float LightWaterDepth(OceanData ocean, float3 position)
{
	if (gLightWaterKnown && all(position == gLightWaterAt))
		return gLightWaterDepth;
	return OceanDepthAt(ocean, position, false);
}

// the ior of what surrounds position: the sea's water under its surface (LightWaterDepth), where the scene stands on it (a
// surface there reflects by its own over the water's, so it loses its sheen: a dielectric's 4% head on becomes 0.3%),
// else the air's
float SurroundingIor(float3 position)
{
	if (Skipped(SHADER_TYPES_LAYERS_OCEAN))
		return 1.0;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	return ocean.present != 0u && LightWaterDepth(ocean, position) > 0.0 ? kOceanWaterIndex : 1.0;
}

// how much of a light's intensity the sea lets through to position under its surface (LightWaterDepth; where the scene
// stands on it, OceanData::present), and the way it comes from there (toLight, bent where the light came in through the
// surface): a directional light's (the sky's) in through the mean surface, Fresnel's share of it, bent by Snell's law
// and narrowed as much (so that a level surface under the water takes what went in, the cosine's of the bent way), and
// what the water leaves of it over the way down to position (OceanWaterLeft); a point or spot light's what it leaves over
// the part of its straight way under the level, Fresnel's share where that crosses it. times the point's own shadow
// (shadow: the caller's, by the light's way in the air), but for the directional light of the Ocean Light volume (by its
// gLights index, lightIndex) where the volume holds the point: there the volume's light takes its place, the waves'
// focusing times what the scene lets through of the beam that came in where it did (OceanLightAt, of which the rest is
// the mean; looked up off a wall along geometryNormal, see kOceanLightAwayTexels), and between them at the volume's edges
// (see LightWaterHeld, which says where the caller needn't make its own) and the part of it the volume's own light scales
// (unfocused: the light is the rest plus unfocused times the volume's OceanLightFocusing), and how far that is from its
// mean over the waves' time (swing, OceanLightFocusing's; none of either where the volume's light isn't the point's)
float3 LightWater(uint lightIndex, LightData light, float3 position, float3 geometryNormal, inout float3 toLight, float3 shadow, out float3 unfocused, out float swing)
{
	unfocused = 0.0;
	swing = 0.0;
	if (Skipped(SHADER_TYPES_LAYERS_OCEAN))
		return shadow;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (ocean.present == 0u)
		return shadow;
	float metersPerUnit = gPushConstants.metersPerUnit;
	// (under the surface over it, LightWaterDepth's: the volume's slices too)
	float depth = LightWaterDepth(ocean, position);
	if (light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
	{
		if (!(depth > 0.0))
			return shadow;
		float cosine = saturate(toLight.y);
		float2 across = toLight.xz / kOceanWaterIndex;
		float bent = sqrt(max(1.0 - dot(across, across), 1e-6));
		toLight = float3(across.x, bent, across.y);
		float3 through = (OceanLightMean(cosine) / bent) * OceanWaterLeft(ocean, depth / bent);
		if (lightIndex != ocean.light)
			return through * shadow;
		float rest;
		float focusing = OceanLightFocusing(ocean, lightIndex, 0u, position.xz * metersPerUnit, depth, geometryNormal.xz, rest, swing);
		unfocused = through;
		return through * (focusing + (shadow - 1.0) * rest);
	}
	float lightDepth = (ocean.surface.x - light.positionRange.y) * metersPerUnit;
	if (!(depth > 0.0) && !(lightDepth > 0.0))
		return shadow;
	float meters = distance(light.positionRange.xyz, position) * metersPerUnit;
	float under = depth > 0.0 && lightDepth > 0.0 ? 1.0 : max(depth, lightDepth) / max(abs(depth - lightDepth), 1e-6);
	float3 left = OceanWaterLeft(ocean, meters * under);
	return (depth > 0.0 && lightDepth > 0.0 ? left : (1.0 - OceanFresnelIn(abs(toLight.y))) * left) * shadow;
}

float3 LightWater(uint lightIndex, LightData light, float3 position, float3 geometryNormal, inout float3 toLight, float3 shadow)
{
	float3 unfocused;
	float swing;
	return LightWater(lightIndex, light, position, geometryNormal, toLight, shadow, unfocused, swing);
}

// how much the Ocean Light volume's light takes the place of a point's own shadow of a light (see LightWater): 1 where
// the caller needn't make it, 0 where all of it is the caller's
float LightWaterHeld(uint lightIndex, LightData light, float3 position)
{
	if (Skipped(SHADER_TYPES_LAYERS_OCEAN) || light.type != SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
		return 0.0;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (ocean.present == 0u)
		return 0.0;
	float depth = LightWaterDepth(ocean, position);
	return depth > 0.0 ? OceanLightHeld(ocean, lightIndex, 0u, position.xz * gPushConstants.metersPerUnit, depth) : 0.0;
}

// LightAttenuation's under the sea (LightWater's), the light's way bent there (toLight), its own shadow made only where
// the Ocean Light volume doesn't take its place; and the part of it the volume's own light scales (as LightWater's)
float3 LightAttenuationWater(uint lightIndex, LightData light, float3 position, float3 geometryNormal, out float3 toLight, out float3 unfocused, out float swing)
{
	unfocused = 0.0;
	swing = 0.0;
	float falloff = LightFalloff(light, position, toLight);
	if (falloff <= 0.0)
		return 0.0;
	float3 shadow = LightWaterHeld(lightIndex, light, position) < 1.0 ? ShadowFactor(lightIndex, light, position, geometryNormal, toLight) : float3(1.0);
	float3 attenuation = LightWater(lightIndex, light, position, geometryNormal, toLight, shadow, unfocused, swing);
	unfocused *= falloff;
	return falloff * attenuation;
}

float3 LightAttenuationWater(uint lightIndex, LightData light, float3 position, float3 geometryNormal, out float3 toLight)
{
	float3 unfocused;
	float swing;
	return LightAttenuationWater(lightIndex, light, position, geometryNormal, toLight, unfocused, swing);
}

// the light the sea's surface reflects up to position over it (LightWaterDepth; where the scene stands on it,
// OceanData::present), of the Ocean Light volume's directional light (by its gLights index, lightIndex): the way it comes
// from (toMirror: the light's mirrored in the mean level, from under it), and how much of the light's intensity: the
// light's falloff at the point (LightFalloff), Fresnel's share at the mean surface, and the mirror's light (OceanLightAt:
// the waves' focusing times what the scene lets through of the beam that left the surface where it did, looked up off a
// wall along geometryNormal as LightWater's is). where the mirror doesn't hold the point, the mean, times the shadow over
// the water where the mean way comes from (what is between not known). none for another light, none to a surface facing
// away (geometryNormal), and none where the caustics above are off (its pipeline specialized without them,
// SHADER_TYPES_LAYERS_OCEAN_MIRROR; the volume made without its mirror, OceanData::lightSideCount). and the part of it the
// mirror's own light scales (as LightWater's)
float3 LightMirror(uint lightIndex, LightData light, float3 position, float3 geometryNormal, out float3 toMirror, out float3 unfocused, out float swing)
{
	toMirror = float3(0.0, -1.0, 0.0);
	unfocused = 0.0;
	swing = 0.0;
	if (Skipped(SHADER_TYPES_LAYERS_OCEAN | SHADER_TYPES_LAYERS_OCEAN_MIRROR))
		return 0.0;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (ocean.present == 0u || ocean.lightSideCount < SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT || lightIndex != ocean.light)
		return 0.0;
	// (over the surface under it, LightWaterDepth's: the mirror's slices too)
	float over = -LightWaterDepth(ocean, position);
	if (!(over > 0.0))
		return 0.0;
	float metersPerUnit = gPushConstants.metersPerUnit;
	float3 toLight;
	float falloff = LightFalloff(light, position, toLight);
	toMirror = float3(toLight.x, -toLight.y, toLight.z);
	if (falloff <= 0.0 || dot(geometryNormal, toMirror) <= 0.0)
		return 0.0;
	float2 place = position.xz * metersPerUnit;
	float outside = 1.0;
	if (OceanLightHeld(ocean, lightIndex, 1u, place, over) < 1.0)
	{
		// (the volume is made for a light over the horizon: its height is at least ocean::kLightLeastHeight)
		float3 sea = position + toMirror * (over / (toLight.y * metersPerUnit));
		ShadowMapPlace mapPlace;
		if (gPushConstants.shadows != 0u && PlaceInShadowMap(lightIndex, light, sea, float3(0.0, 1.0, 0.0), toLight, mapPlace) == kShadowMapPlaced)
			outside = ShadowMapFilter(mapPlace.uv, mapPlace.depth);
	}
	float rest;
	float focusing = OceanLightFocusing(ocean, lightIndex, 1u, place, over, geometryNormal.xz, rest, swing);
	unfocused = falloff * OceanFresnelIn(toLight.y);
	return unfocused * (focusing + (outside - 1.0) * rest);
}

float3 LightMirror(uint lightIndex, LightData light, float3 position, float3 geometryNormal, out float3 toMirror)
{
	float3 unfocused;
	float swing;
	return LightMirror(lightIndex, light, position, geometryNormal, toMirror, unfocused, swing);
}

// how much of a light's intensity the clouds let through to position, toward it (toLight): the air's light's (the sky's
// sun's or moon's: a directional light from where AerialPerspectiveData::sun is), by the clouds' shadow's map
// (CloudShadowAt); the other lights' all of it (they are under the clouds, or not the sky's)
float LightClouds(LightData light, float3 position, float3 toLight)
{
	// (none where the pipeline is specialized without the clouds, SHADER_TYPES_LAYERS_CLOUDS)
	if (Skipped(SHADER_TYPES_LAYERS_CLOUDS))
		return 1.0;
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	if (!(data.cloudShadow.x > 0.0) || light.type != SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL || dot(toLight, data.sun.xyz) < 0.9995)
		return 1.0;
	return CloudShadowAt(data, position, toLight);
}

// the direction from position towards a light (toLight), and how much of its intensity reaches there unshadowed: by
// distance and a spot light's cone, through the fog near the ground (LightFog) and the clouds (LightClouds)
float LightFalloff(LightData light, float3 position, out float3 toLight)
{
	float attenuation = 1.0;
	if (light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
	{
		toLight = -light.direction.xyz;
	}
	else
	{
		float3 offset = light.positionRange.xyz - position;
		float distance2 = max(dot(offset, offset), 1e-8);
		toLight = offset * rsqrt(distance2);
		// the inverse square in meters (candela over meters squared): the scene's unit, View > Units, see
		// PushConstants::metersPerUnit; the range stays the file's units, as the position is
		float metersPerUnit = gPushConstants.metersPerUnit;
		attenuation = 1.0 / max(distance2 * metersPerUnit * metersPerUnit, 1e-10);
		if (light.positionRange.w > 0.0)
		{
			float ratio = sqrt(distance2) / light.positionRange.w;
			float window = saturate(1.0 - ratio * ratio * ratio * ratio);
			attenuation *= window * window;
		}
		if (light.type == SHADER_TYPES_LIGHT_TYPE_SPOT)
		{
			float cone = saturate(dot(light.direction.xyz, -toLight) * light.spotScale + light.spotOffset);
			attenuation *= cone * cone;
		}
	}
	return attenuation > 0.0 ? attenuation * LightFog(light, position, toLight) * LightClouds(light, position, toLight) : 0.0;
}
