// the aerial perspective (see AerialPerspectiveData): the light the sky's atmosphere scatters toward the eye between it and
// what it sees, and what it lets through of that, as Hillaire 2020's aerial perspective volume (the sky's own tables and
// medium, see sky.h, so that what is drawn fades into the sky as the sky's horizon has it), lit by the sky's sun through its
// shadow views (light shafts): ComputeAerialPerspective makes it, AerialPerspectiveApply applies it. a part of
// shaders.slang

implementing speedo;

#include "bindings.h"

// the slice (fractional, 0 at the eye) of a distance from it in meters, and back: SHADER_TYPES_AERIAL_PERSPECTIVE_NEAR at
// slice 1, then a constant factor farther each slice, to _FAR at the last (past it, the last)
float AerialPerspectiveSlice(float meters)
{
	float near = SHADER_TYPES_AERIAL_PERSPECTIVE_NEAR;
	float last = float(SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT - 1u);
	if (meters <= near)
		return max(meters, 0.0) / near;
	return min(1.0 + log2(meters / near) / log2(SHADER_TYPES_AERIAL_PERSPECTIVE_FAR / near) * (last - 1.0), last);
}

float AerialPerspectiveDistance(float slice)
{
	float near = SHADER_TYPES_AERIAL_PERSPECTIVE_NEAR;
	float last = float(SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT - 1u);
	if (slice <= 1.0)
		return slice * near;
	return near * exp2((slice - 1.0) / (last - 1.0) * log2(SHADER_TYPES_AERIAL_PERSPECTIVE_FAR / near));
}

// the altitude (km over the planet's surface) of a height in the scene (its y): the scene's lowest point is on the surface,
// where an eye is SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE up, the sky's (see AerialPerspectiveData::groundHeight)
float AerialPerspectiveAltitude(AerialPerspectiveData data, float y)
{
	return SHADER_TYPES_ATMOSPHERE_EYE_ALTITUDE + max(y - data.groundHeight, 0.0) * data.metersPerUnit * 1e-3;
}

// the fog's medium is world's (world/shaders/fog.h, the cpu's too), over the aerial perspective's fields of it
FogMedium FogMediumOf(AerialPerspectiveData data)
{
	FogMedium medium;
	medium.fog = data.fog;
	medium.fogBanks = data.fogBanks;
	medium.fogBankPlace = data.fogBankPlace;
	return medium;
}

float FogExtinction(AerialPerspectiveData data, float altitude)
{
	return FogExtinction(FogMediumOf(data), altitude);
}

float FogDepthToSky(AerialPerspectiveData data, float altitude, float rise)
{
	return FogDepthToSky(FogMediumOf(data), altitude, rise);
}

float FogDepthToGround(AerialPerspectiveData data, float altitude, float fall)
{
	return FogDepthToGround(FogMediumOf(data), altitude, fall);
}

float FogDepthAlong(AerialPerspectiveData data, float from, float to, float length)
{
	return FogDepthAlong(FogMediumOf(data), from, to, length);
}

float FogBankExtinction(AerialPerspectiveData data, float3 meters, float altitude, uint octaveCount)
{
	return FogBankExtinction(FogMediumOf(data), meters, altitude, octaveCount);
}

float FogBankDepthToSun(AerialPerspectiveData data, float3 meters, float altitude, float3 toSun, float offset)
{
	return FogBankDepthToSun(FogMediumOf(data), meters, altitude, toSun, offset);
}

// how much of the sun's light reaches a point in the air (in the world), by the light's shadow views (a directional
// light's cascades, finest first, as PlaceInShadowMap takes them, without its normal offset: the air has no surface): a
// bilinear comparison in the finest that holds it, lit where none does (past the scene, whose casters they hold)
float AerialPerspectiveShadow(uint lightIndex, float3 position)
{
	uint frameIndex = gPushConstants.frameIndex;
	uint first = gLightShadows[frameIndex][lightIndex];
	if (first == SHADER_TYPES_NO_SHADOW)
		return 1.0;
	Texture2D atlas = gTextures[SHADER_TYPES_SHADOW_ATLAS_TEXTURE];
	float2 atlasSize;
	atlas.GetDimensions(atlasSize.x, atlasSize.y);
	uint viewCount = SHADER_TYPES_SHADOW_CASCADE_COUNT * max(gPushConstants.mainViewCount, 1u);
	for (uint cascade = 0; cascade < viewCount; cascade++)
	{
		ShadowData shadow = gShadowViews[frameIndex][first + cascade];
		float4 clip = mul(shadow.viewProjection, float4(position, 1.0));
		if (clip.w <= 0.0)
			continue;
		float3 ndc = clip.xyz / clip.w;
		float2 local = ndc.xy * 0.5 + 0.5;
		// the comparison's texels inside the tile
		float2 margin = 1.0 / (atlasSize * shadow.atlasRect.zw);
		if (any(local < margin) || any(local > 1.0 - margin) || ndc.z < 0.0)
			continue; // past its far plane (depth reversed: 0 there), or outside it
		if (ndc.z > 1.0)
			return 1.0; // nearer the light than anything it holds
		float2 st = (shadow.atlasRect.xy + local * shadow.atlasRect.zw) * atlasSize - 0.5;
		float2 base = floor(st);
		float2 f = st - base;
		// the four texels around: x (0, 1), y (1, 1), z (1, 0), w (0, 0)
		float4 stored = atlas.GatherRed(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], (base + 1.0) / atlasSize);
		float4 visible = select(stored <= ndc.z, float4(1.0), float4(0.0)); // depth reversed: farther is smaller
		return lerp(lerp(visible.w, visible.z, f.x), lerp(visible.x, visible.y, f.x), f.y);
	}
	return 1.0;
}

// how much of a punctual light's light reaches a point in the air (toLight: toward it from the point), by its shadow views
// (PlaceInShadowMap without a normal: the air has no surface, so no offset), a bilinear comparison as the sun's
// (AerialPerspectiveShadow) rather than the surfaces' filter (ShadowMapSoft, its 3x3 lookups at every step of every
// light); lit where no view holds the point, as its surfaces would be
float AerialPerspectiveLightShadow(uint lightIndex, LightData light, float3 position, float3 toLight)
{
	if (gPushConstants.shadows == 0u)
		return 1.0;
	ShadowMapPlace place;
	if (PlaceInShadowMap(lightIndex, light, position, float3(0.0), toLight, place) != kShadowMapPlaced)
		return 1.0;
	Texture2D atlas = gTextures[SHADER_TYPES_SHADOW_ATLAS_TEXTURE];
	float2 atlasSize;
	atlas.GetDimensions(atlasSize.x, atlasSize.y);
	float2 st = place.uv * atlasSize - 0.5;
	float2 base = floor(st);
	float2 f = st - base;
	// the four texels around: x (0, 1), y (1, 1), z (1, 0), w (0, 0)
	float4 stored = atlas.GatherRed(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], (base + 1.0) / atlasSize);
	float4 visible = select(stored <= place.depth, float4(1.0), float4(0.0)); // depth reversed: farther is smaller
	return lerp(lerp(visible.w, visible.z, f.x), lerp(visible.x, visible.y, f.x), f.y);
}

// the light around a point in the air (rgb: its radiance's mean over the sphere, which the air scatters toward the eye by
// its isotropic share, as the multiple scattering's light), from the indirect lighting rather than the open sky's: what a
// roofed corridor's air has is the dim light within it, and what its sunlit floor throws back. in each clip that holds it
// (blended as GiSampleAt blends them, by GiClipWeight), the 8 probes of the point's voxel's cell, trilinear, each the mean
// of its faces (irradiance over pi along the axes: the mean radiance, for light from all around), those that traced and
// aren't inside something, by which of them the voxel sees (gGiVisibility, what the resolve made of it: a ray from each to
// the voxel, the triangles' rays). blended whatever was between them and the point, a corridor's air took the courtyard's
// light through its wall where the coarser clips' probes, meters apart, light it: its fog glowed from a few arches on.
// - a voxel whose probes are traced (near a surface): those it sees, blended by the logarithm of their light (below, where
//   it is done, why); the hidden ones' shares go to the least of the seen ones' light, and a voxel that sees none takes
//   the least of the hidden ones', as the resolve has it (a pocket no probe sees into is a shadowed one)
// - a voxel in open air, of a block that isn't near any surface (kGiVisibilityOpen): every probe counts as seen
// - any other (near a surface and not traced yet, behind a side that is never drawn, in a block that spans two of the
//   probes' cells): none counts as seen, and the voxel takes the least of their light. with every probe counted as seen
//   there, those outside a wall lit the air at its foot
// - where the rays walk the voxels no visibility is traced: the voxels' resolved light around the point (GiSampleClipAt),
//   the mean of its faces, by its weight against kAirSeenWeight, less what hasn't settled (GiYoung), and every probe as
//   seen for the rest. not the resolved light where the probes are traced: the resolve weighs a voxel's probes by how
//   they face the surface beside it, the lookups it is made for, and a voxel in mid air has the light of a probe that
//   faces it well, wherever that one is (a spot at the end of Sponza's corridor in a thick fog, seen along it)
// a: how much of the point they hold (0 outside the clips, and where no probe traced, which the sky's light then takes)
float4 AerialPerspectiveAmbient(float3 position)
{
	// (the voxels' weight from which their resolved light is taken whole: a probe straight ahead of a voxel's open side
	// weighs its trilinear share, one beside it a sixteenth of that, a hidden one a thousandth)
	const float kAirSeenWeight = 0.1;
	// (the least a seen probe's light counts as, of the most of those seen: a black one doesn't make the mean black)
	const float kAirLeastShare = 1e-3;
	uint frameIndex = gPushConstants.frameIndex;
	if (gGi[frameIndex][0].enabled == 0 || (gGi[frameIndex][0].probes & 0xFFu) == 0u)
		return 0.0;
	uint clipCount = gGi[frameIndex][0].clipCount;
	float3 light = 0.0;
	float held = 0.0;
	float remaining = 1.0;
	for (uint clipIt = 0; clipIt < clipCount && remaining > 0.0; clipIt++)
	{
		GiClipView view = GiClipViewAt(clipIt);
		float weight = GiClipWeight(view, position);
		if (weight <= 0.0)
			continue;
		float take = remaining * weight;
		float3 coordinate = (position - view.volumeOrigin.xyz) / view.volumeOrigin.w;
		GiData gi = GiClip(clipIt);
		// which of its probes the point's voxel sees (2 bits each, see kGiVisible), where the resolve traced them: its block's
		// cell's (the cells' boundaries are on the blocks'), clamped to the lattice, as ComputeGiResolve has them
		uint3 voxel = uint3(clamp(int3(floor(coordinate)), int3(0), int3(view.volumeSize.xyz) - 1));
		uint visibility = gGiVisibility[gi.visibilityFirst + GiVoxelIndex(voxel, view.volumeSize.xyz)];
		bool traced = (visibility & kGiVisibilityValid) != 0u;
		// (where the rays walk the voxels no visibility is traced)
		bool walked = !GiTracesBvh(gi);
		// every probe counts as seen: in open air, far from any surface (kGiVisibilityOpen), and where none is traced
		bool open = walked || (visibility & kGiVisibilityOpen) != 0u;
		float seen = 0.0;
		if (walked)
		{
			GiSample resolved = GiSampleClipAt(view, coordinate);
			seen = resolved.valid ? saturate(resolved.last.w / kAirSeenWeight) * (1.0 - GiYoung(resolved.last.z)) : 0.0;
			float3 faces = float3(
				resolved.r.x + resolved.r.y + resolved.r.z + resolved.r.w + resolved.z.x + resolved.z.y,
				resolved.g.x + resolved.g.y + resolved.g.z + resolved.g.w + resolved.z.z + resolved.z.w,
				resolved.b.x + resolved.b.y + resolved.b.z + resolved.b.w + resolved.last.x + resolved.last.y);
			light += take * seen * max(faces, 0.0) / 6.0;
			held += take * seen;
			remaining -= take * seen;
		}
		if (seen >= 1.0)
			continue;
		float rest = take * (1.0 - seen);
		float3 fraction;
		int3 base = GiProbeBase(gi, gi.volumeOrigin.xyz + (float3((voxel / 4u) * 4u) + 0.5) * gi.volumeOrigin.w, fraction);
		fraction = saturate((position - GiProbeLatticePosition(gi, uint3(max(base, int3(0))))) / gi.probeOrigin.w);
		float3 seenLights[8];
		float seenShares[8];
		uint seenCount = 0u;
		float sumWeight = 0.0;
		float3 mostSeen = 0.0;
		float3 leastSeen = 1e30;
		float3 leastHidden = 1e30;
		float hiddenWeight = 0.0;
		bool hidden = false;
		for (uint cornerIt = 0; cornerIt < 8; cornerIt++)
		{
			int3 offset = int3(cornerIt & 1, (cornerIt >> 1) & 1, cornerIt >> 2);
			uint3 probe = uint3(clamp(base + offset, int3(0), int3(gi.probeSize.xyz) - 1));
			uint first = (gi.probeFirst + GiProbeIndex(probe, gi.probeSize)) * SHADER_TYPES_GI_IRRADIANCE_COUNT;
			float4 face0 = gGiIrradiance[first];
			float4 face5 = gGiIrradiance[first + 5];
			// (a voxel near a surface whose probes aren't traced, not yet or a side never drawn: none counts as seen)
			uint state = traced ? (visibility >> (cornerIt * 2u)) & 3u : (open ? kGiVisible : kGiHidden);
			if (face0.w <= 0.0 || face5.w > kGiInsideShare || state == kGiBehind)
				continue; // traced nothing (see ComputeGiProbeUpdate), inside something, or behind a surface
			float3 faces = face0.rgb + gGiIrradiance[first + 1].rgb + gGiIrradiance[first + 2].rgb + gGiIrradiance[first + 3].rgb +
						   gGiIrradiance[first + 4].rgb + face5.rgb;
			faces = max(faces, 0.0) / 6.0;
			float3 weights = select(offset != 0, fraction, 1.0 - fraction);
			float corner = weights.x * weights.y * weights.z;
			if (state != kGiVisible)
			{
				leastHidden = min(leastHidden, faces);
				hiddenWeight += corner;
				hidden = true;
				continue;
			}
			leastSeen = min(leastSeen, faces);
			mostSeen = max(mostSeen, faces);
			seenLights[seenCount] = faces;
			seenShares[seenCount] = corner;
			seenCount++;
			sumWeight += corner;
		}
		// the seen ones' light blended by its logarithm (their geometric mean by their shares; no light less than
		// kAirLeastShare of the most of them), and the hidden probes' share at the least of the seen ones': that a voxel
		// sees a probe says light has a way between them, not that the probe's light is the voxel's. a coarse clip's probes
		// are meters apart, the row over a corridor's air in the gallery above it, hidden, and the one of that row it sees
		// out in the courtyard, through the gap over an arch's curtain, a hundred times the corridor's own probes' light,
		// which have what comes through that gap in theirs: by its share of the sum, and more so standing for its row,
		// the corridor's air was the courtyard's in patches, a bright spot in its fog seen along it.
		// a clip whose probes there traced nothing leaves the rest of the point to the coarser ones
		if (sumWeight > 1e-3)
		{
			float3 leastCounted = max(mostSeen * kAirLeastShare, 1e-20);
			float3 logSum = hiddenWeight * log(max(leastSeen, leastCounted));
			for (uint seenIt = 0; seenIt < seenCount; seenIt++)
				logSum += seenShares[seenIt] * log(max(seenLights[seenIt], leastCounted));
			light += rest * exp(logSum / (sumWeight + hiddenWeight));
		}
		else if (hidden)
			light += rest * leastHidden;
		else
			continue;
		held += rest;
		remaining -= rest;
	}
	return float4(light, held);
}

// the light around the fog near the ground under an open sky along a direction, which it scatters by its phase: mostly
// forward, so mostly what comes from behind it that way, the environment's radiance along the direction (the sky's
// without its sun, a directional light, over the ground lit by it; its second prefiltered level, roughness 0.2, which
// resolves the horizon's bright band: prefiltered to about the phase's width, roughness 0.5, the band was blurred into
// the darker sky above it and the ground below, and the fog's horizon came out at half the clear sky's, a dark band over
// the ground plane's horizon; a thin layer's light scattered twice or more, which the single scattering here leaves out,
// is what makes a real haze's horizon as bright as the clear sky's or brighter), for forwardShare of it (three quarters
// at the default asymmetry, by the phase's weight within 60 degrees of forward at others: AerialPerspectiveData::
// fogForwardShare), and the sky's and the ground's mean for the rest (the
// environment's irradiance over pi, its mean over the sphere: the spherical harmonics' first coefficient, the others
// averaging to nothing over it). not the air's multiple scattering alone, which the clear air takes (the fog isn't in
// the sky's tables, so the sky's whole light is light the fog scatters again): by the table alone, or the mean alone, a
// fog along the ground darkened the horizon a tenth to a third below the clear sky's, a gray line between the sky and
// the lit ground, the air's phase scattering a high sun sideways four times as much as the fog's.
// ground: its part that is the sun's light on surfaces (the environment's alpha, which whatever makes it writes: the
// sky's ground, the sea's water, see EnvironmentSky), which the clouds' shadow over the point takes (FogAroundShaded):
// the surfaces about a point near them, most of the lower half's solid angle within ten times its height, are under the
// same shadow, kilometres across. each lookup's by its share of the luminance, in its own colour, so that what the
// shadow leaves is the lookup's colour too: the sky's light, and what mirrors it, it leaves. a lookup of the ground
// straight down, taken whole over the sea (most of it the sky mirrored), took the sky's blue off the fog in the clouds'
// shadows, brown there and changing with the view
float3 FogAround(EnvironmentData environment, float3 direction, float forwardShare, out float3 ground)
{
	const float kForwardRoughness = 0.2;
	// (the clouds behind it as wide as the phase's forward lobe, a roughness of 0.6: the cloud map's lobe 54 degrees across.
	// as fine as the horizon's band, the fog repeated the clouds at the horizon 6 degrees a texel, and under the horizon,
	// where the map holds none and a lookup takes the horizon's along the direction, each of them drawn out downward:
	// streaks in the fog over the ground, as far below the horizon as the roughness fades them)
	const float kForwardCloudRoughness = 0.6;
	float3 mean = EnvironmentMean(environment);
	// (prefiltered: that roughness is the second level's, never sharper)
	float4 forward = EnvironmentRadianceSunLit(environment, direction, kForwardRoughness, kForwardCloudRoughness, true);
	ground = forwardShare * forward.rgb * FogSunLitShare(forward.rgb, forward.a) +
			 (1.0 - forwardShare) * mean * FogSunLitShare(mean, EnvironmentMeanSunLit(environment));
	return forwardShare * forward.rgb + (1.0 - forwardShare) * mean;
}

// the share of a radiance that is the sun's light on surfaces, from that part's luminance (the environment's alpha)
float FogSunLitShare(float3 radiance, float sunLit)
{
	return saturate(sunLit / max(Luminance(radiance), 1e-12));
}

// the light around the fog with the clouds' shadow over the point, shade (CloudShadowAt), on the ground about it
float3 FogAroundShaded(EnvironmentData environment, float3 direction, float forwardShare, float shade)
{
	float3 ground;
	float3 around = FogAround(environment, direction, forwardShare, ground);
	return around - (1.0 - shade) * ground;
}

// a step's punctual lights in the fog (see ComputeAerialPerspective), of its point's cluster: every one where it holds
// kFogLightEveryCount or fewer, else kFogLightCandidateCount at random (resampled importance sampling: each by its light at
// the point unshadowed, its phase toward the eye; one kept by its weight, shadowed, by the weights' mean over its own), the
// volume's history averaging the frames' picks. every one of ThousandsOfLights' (4000 lights) clusters' at every step took
// the pass from 0.16 ms to 0.67 at 2560x1440 with the default haze; 8 at random of ManyLights' clusters' (32 lights) left
// blotches about its spots' beams in dense fog, most of a cluster's lights giving a point nothing
static const uint kFogLightEveryCount = 32u;
static const uint kFogLightCandidateCount = 16u;
// and the emitters' light in the fog (docs/volumetrics-plan.md, step 5), a slice at a time: a point of theirs resampled
// from this many of the light tree's candidates at the slice's middle (EmitterCandidates without a normal: the air takes
// light whichever way, as the voxels' samples do), shadowed by a ray through the BVHs, by the fog's phase toward the eye,
// the history averaging the frames' points. kFogEmitterSampleCount points where the fog there is as dense as
// kFogEmitterDenseExtinction or denser, fewer in a thinner fog, one in the default haze: what the points' noise shows is the
// fog's light, which its density scales. one in the glTF research set's bathroom in a 0.1 km fog, whose emitter lights the
// room through its window's blind, left bright blotches all over the fog; four everywhere took McGuire's CornellBox's
// frame in the default haze from 6.13 ms to 6.47 at 2560x1440
static const uint kFogEmitterCandidateCount = 4u;
static const uint kFogEmitterSampleCount = 4u;
static const float kFogEmitterDenseExtinction = 1.0; // per km: a visibility of 3.9 km
// and a point's shadow ray is traced by chance where the light it would give unshadowed, as the frame shows it (shown:
// white's units at the view's exposure, what its slice adds to a pixel), is below this share of EmitterData::roulette
// (the emitters' own, for a surface's light; 0 traces every ray), in proportion, the light it finds weighed up by as
// much (Russian roulette). a share: a pixel's ray sums many slices' light, each's noise; and under the near volume's
// kFogFireflyFloor, which bounds what a frame adds to a cell
static const float kFogEmitterRouletteShare = 0.25;
float FogEmitterChance(float shown, float roulette)
{
	return roulette > 0.0 ? saturate(shown / (roulette * kFogEmitterRouletteShare)) : 1.0;
}

// the punctual lights' light at a point in the fog toward the eye (ray: from the eye), per unit of what the fog scatters:
// each of the point's cluster but the air's own (AerialPerspectiveData::airLight), by its falloff and the fog along the
// way (LightFalloff), its shadows at the point (AerialPerspectiveLightShadow) and the fog's phase toward the eye; every one
// where the cluster holds kFogLightEveryCount or fewer, else kFogLightCandidateCount of them resampled. a point or spot
// light's inverse square no nearer than nearest (squared, the scene's units: the cell the point stands for, whose mean
// the history gathers, 0 for none: a point beside the light would be a firefly)
// water: the point is under the sea (OceanWaterInVolume's cells), and the light the water's, scattered there toward the
// eye per meter: each light's way through the water (LightWater, which bends a directional light's way in) and the water's
// scattering at the angle (OceanScatteredAfter), not the fog's phase
float3 FogLightsAt(AerialPerspectiveData data, float3 point, float3 ray, float nearest2, inout EmitterRandom random, bool water = false)
{
	uint frameIndex = gPushConstants.frameIndex;
	uint lightFirst;
	uint lightCount;
	bool clustered = ClusterLights(point, lightFirst, lightCount);
	bool every = lightCount <= kFogLightEveryCount;
	float3 lightsLight = 0.0;
	uint chosen = SHADER_TYPES_NO_SHADOW;
	float3 chosenLight = 0.0;
	float3 chosenToLight = 0.0;
	float chosenTarget = 0.0;
	float total = 0.0;
	for (uint candidateIt = 0; candidateIt < (every ? lightCount : kFogLightCandidateCount); candidateIt++)
	{
		uint pick = every ? candidateIt : min(uint(random.Next() * float(lightCount)), lightCount - 1u);
		uint lightIndex = clustered ? gClusterLights[frameIndex][lightFirst + pick] : pick;
		if (lightIndex == data.airLight)
			continue;
		LightData light = gLights[lightIndex];
		float3 toLight;
		float falloff = LightFalloff(light, point, toLight);
		if (falloff <= 0.0)
			continue;
		if (light.type != SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL && nearest2 > 0.0)
		{
			float3 offset = light.positionRange.xyz - point;
			float distance2 = dot(offset, offset);
			falloff *= distance2 / max(distance2, nearest2);
		}
		float3 unshadowed;
		if (water)
		{
			float3 through = LightWater(lightIndex, light, point, float3(0.0), toLight, float3(1.0));
			unshadowed = light.intensity.rgb * falloff * through * OceanScatteredAfter(gOceanData[frameIndex][0], dot(ray, toLight), 0.0);
		}
		else
			unshadowed = light.intensity.rgb * (falloff * SkyCornetteShanksPhase(dot(ray, toLight), data.fogScattering.w));
		if (every)
		{
			lightsLight += unshadowed * AerialPerspectiveLightShadow(lightIndex, light, point, toLight);
			continue;
		}
		// (its weight: its target, the luminance, over its density, 1 over the cluster's count)
		float target = Luminance(unshadowed);
		float weight = target * float(lightCount);
		total += weight;
		if (weight > 0.0 && random.Next() * total < weight)
		{
			chosen = lightIndex;
			chosenLight = unshadowed;
			chosenToLight = toLight;
			chosenTarget = target;
		}
	}
	if (!every && chosen != SHADER_TYPES_NO_SHADOW && chosenTarget > 0.0)
		lightsLight = chosenLight *
					  (AerialPerspectiveLightShadow(chosen, gLights[chosen], point, chosenToLight) * total / (float(kFogLightCandidateCount) * chosenTarget));
	return lightsLight;
}

// and the emitters' at a point in the fog toward the eye, per unit of what the fog scatters: sampleCount emitter points,
// each resampled from kFogEmitterCandidateCount of the light tree's candidates there (EmitterCandidates without a normal:
// the air takes light whichever way, as the voxels' samples do), no nearer than nearest (squared, the scene's units),
// shadowed by a ray through the BVHs (moving: the moving one's too), by the fog's phase toward the eye
// each's ray by chance where its light unshadowed, as the frame shows it (shown: what a unit of the light returned shows
// as, in white's units at the view's exposure), is below the roulette's share (FogEmitterChance), weighed up by as much
float3 FogEmittersAt(AerialPerspectiveData data, float3 point, float3 ray, float nearest2, uint sampleCount, bool moving, float shown, float roulette,
					 inout EmitterRandom random)
{
	float3 emittersLight = 0.0;
	float share = 1.0 / float(max(sampleCount, 1u));
	for (uint sampleIt = 0; sampleIt < sampleCount; sampleIt++)
	{
		EmitterReservoir reservoir = EmitterCandidates(point, float3(0.0), kFogEmitterCandidateCount, nearest2, random);
		if (reservoir.triangle == ~0u)
			continue;
		EmitterPoint emitter = EmitterPointAt(reservoir.triangle, reservoir.barycentrics);
		float3 toPoint;
		float span;
		float geometry = EmitterGeometry(point, float3(0.0), emitter, nearest2, toPoint, span);
		if (!(geometry > 0.0))
			continue;
		float3 unshadowed = emitter.emission * (geometry * reservoir.weight * share * SkyCornetteShanksPhase(dot(ray, toPoint), data.fogScattering.w));
		float chance = FogEmitterChance(Luminance(unshadowed) * shown, roulette);
		if ((chance >= 1.0 || random.Next() < chance) && ShadowOccluder(point, toPoint, span * 0.999, moving) < 0.0)
			emittersLight += unshadowed / chance;
	}
	return emittersLight;
}

// how far over the planet's surface (km) the horizon's ray of a cell whose ray meets it passes (see ComputeAerialPerspective's
// horizonRay): over it by more than the rounding of altitudes at the planet's radius, which under it would lose the sun
static const float kAerialPerspectiveGraze = 0.001;

// the volume (gAerialPerspectiveLightImages, gAerialPerspectiveTransmittanceImage): a thread per cell of a view's
// viewport (z the view), marching its ray from the eye
// through the atmosphere (the eye at its altitude over the planet's surface, see AerialPerspectiveData::groundHeight; the
// planet's center straight below it, +y up) slice by slice, each in SHADER_TYPES_AERIAL_PERSPECTIVE_STEP_COUNT steps,
// integrated as the sky's (SkyScatteredLight: the source constant over a step, the transmittance exponential): the sun's
// single scattering by each phase function, shadowed by its shadow views where it casts light shafts, and the light
// scattered more than once: the indirect lighting's around the air where its probes hold it (AerialPerspectiveAmbient),
// else the sky's multiple scattering (as under an open sky: in a roofed corridor, the air glowed with skylight it has
// none of). in the renderer's units. the steps are offset per cell by interleaved gradient noise, the same every frame,
// so that a shaft's edge dithers across cells rather than banding along slices; the volume's slices store what reaches
// the eye from up to each, past the planet's surface where the ray meets it along the horizon's ray as far as the rays
// of the cells about it reach (groundReach, horizonRay, marchReach). the fog near the ground
// (AerialPerspectiveData::fog) is part of the air, and the sun's light reaching a point comes through it (FogDepthToSky);
// the backdrop takes the fog in closed form (FogToSky). where the physical sky doesn't light the scene the volume holds the
// fog alone (AerialPerspectiveData::skyAir, skyLighting), lit by the strongest directional light in its colour (airColor)
// rather than the sun through the atmosphere. and the punctual lights scatter in the fog (FogLightsAt), and the emitters a
// slice at a time (FogEmittersAt), within the scene's reach (docs/volumetrics-plan.md, steps 2, 4 and 5). where the fog's
// near volume is made (see ComputeFogScattering), the fog here starts at its reach (fogStart): the air alone before it, and
// what is drawn takes the fog past it per pixel (AerialPerspectiveAt), so that here it is for what the shadows take of the
// backdrop alone (gBackdropShadows), without the lights and the emitters
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeAerialPerspective(uint3 id : SV_DispatchThreadID)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	if (id.x >= SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH || id.y >= SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT || id.z >= data.viewCount)
		return;
	// (the view whose clusters the lights are found in, ClusterLights; no pixel's traced shadow mask)
	gShadingViewId = id.z;
	gFragmentShadowMask = false;
	// (the punctual lights' and the emitters' picks, per cell and frame: kFogLightCandidateCount, kFogEmitterCandidateCount)
	EmitterRandom lightRandom = EmitterRandomAt(uint2(id.x + id.z * SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, id.y), data.frame);
	bool emitters = EmittersLight();
	bool emittersMoving = gEmitterData[frameIndex][0].movingBvh != 0u;
	float emitterRoulette = gEmitterData[frameIndex][0].roulette;
	bool skyAir = data.skyAir != 0u;
	bool skyLighting = data.skyLighting != 0u;

	ViewData view = gViewData[frameIndex][id.z];
	float2 ndc = (float2(id.xy) + 0.5) / float2(SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT) * 2.0 - 1.0;
	float3 ray = ViewRay(view, ndc);
	float3 eye = view.eyePosition.xyz;

	float metersPerUnit = data.metersPerUnit;
	float3 origin = float3(0.0, SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(data, eye.y), 0.0); // km
	bool fog = data.fog.x > 0.0;
	float3 sun = data.sun.xyz;
	float cosine = dot(ray, sun);
	float rayleighPhase = SkyRayleighPhase(cosine);
	float miePhase = SkyMiePhase(cosine);
	float fogPhase = SkyCornetteShanksPhase(cosine, data.fogScattering.w);
	float3 fogAlbedo = data.fogScattering.rgb;
	Texture2D transmittanceTable = gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE];
	Texture2D multipleTable = gTextures[SHADER_TYPES_SKY_MULTIPLE_SCATTERING_TEXTURE];
	SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	float aerosols = gEnvironment[0].skyAtmosphere.x; // as the sky's tables were made for
	bool shafts = data.shaftLight != SHADER_TYPES_NO_SHADOW;
	// the light around the fog under an open sky, and its ground's share, which a step under the clouds' shadow loses by it
	// (see FogAround)
	float3 skyGround = 0.0;
	float3 skyAround = fog ? FogAround(gEnvironment[0], ray, data.fogForwardShare, skyGround) : 0.0;
	// the steps' offset within a slice: per cell by interleaved gradient noise, so that a shaft's edge dithers across
	// cells rather than banding along slices, and turned every frame by the golden ratio, so that the frames' samples
	// differ, which the history averages (the same every frame, the steps aliased against the shadows' edges in dense fog,
	// dotted arcs across FogHall's sheets); the slices past the history take the middle
	float noise = InterleavedGradientNoise(float2(id.xy) + float(id.z) * 17.0);
	float offset = frac(noise + float(data.frame % 64u) * kInverseGoldenRatio);
	// the scene's reach along the ray, in meters (the view's depth over the ray's share of it): past it, no shadow view
	// nor probe holds anything
	float3 forward = ViewRay(view, float2(0.0, 0.0));
	float sceneReach = data.sceneDepths[min(id.z, 3u)] / max(dot(ray, forward), 1e-3) * metersPerUnit;
	// where the fog starts (meters): past the near volume's reach where it is made, which holds the fog before it (see
	// ComputeFogScattering), the air's alone here
	float fogStart = data.fogVolume != 0u ? data.fogReach[min(id.z, 3u)] : 0.0;
	// where the ray meets the planet's surface (meters; none where it doesn't, groundReach): past it the march goes on
	// along the horizon's ray (horizonRay: the ray raised in its vertical plane until it grazes the planet,
	// kAerialPerspectiveGraze over its surface), the air a far point just over the horizon is seen through, as far as the
	// rays of the cells about it reach (marchReach, the farthest of the 3x3's: a lookup filters between neighbouring
	// cells, which for a cell the air's coarser volume keeps are that volume's, airScale apart: by the next cells alone, a
	// pixel's just under the horizon had the air's light only to where the kept cell's ray meets the surface, and what
	// lets through to its ground tens of kilometres off, next to nothing, AerialPerspectiveAirAt: a dark line along the
	// ground plane's horizon), and ends there, the slices past it holding what reached the eye from there. nothing drawn is past the surface
	// but where its distance's rounding puts it (the scene's ground is the surface's tangent plane, which a ray meets
	// first): the slices past it are what the pixels over the horizon next to the cell read of what they see far off. ended
	// at the surface, they held the air up to it alone, and a far cloud or model over the horizon took up to half of that
	// rather than of the far air: a bright line along the horizon. marched on through the planet, a cell's ray below the
	// horizon crossed air of the surface's density for 200 km, denser still by the exponential layers' negative
	// altitudes, with no sun (the planet is in the way of every point under its surface): a saturated, dark fog, a dark
	// band over the ground plane's horizon
	const float kNoGround = SHADER_TYPES_AERIAL_PERSPECTIVE_FAR * 2.0;
	// (the air's light alone in its coarser volume, from the cells it keeps: see SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE)
	const uint airScale = SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE;
	bool airCell = all(id.xy % airScale == 0u);
	float groundDistance = SkySphere(origin, ray, SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS);
	float groundReach = groundDistance >= 0.0 ? groundDistance * 1e3 : kNoGround;
	float marchReach = groundReach;
	float3 horizonRay = ray;
	if (groundDistance >= 0.0)
	{
		int apart = airCell ? int(airScale) : 1;
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				float2 aboutNdc = (float2(int2(id.xy) + int2(x, y) * apart) + 0.5) / float2(SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT) * 2.0 - 1.0;
				float aboutGround = SkySphere(origin, ViewRay(view, aboutNdc), SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS);
				marchReach = max(marchReach, aboutGround >= 0.0 ? aboutGround * 1e3 : kNoGround);
			}
		// (grazing the sphere graze over the surface: the cosine of the ray's dip below the horizontal is that sphere's
		// radius over the eye's, its sine by the altitudes, which keep their precision)
		float altitude = AerialPerspectiveAltitude(data, eye.y);
		float graze = min(0.5 * altitude, kAerialPerspectiveGraze);
		float dip = sqrt(max((altitude - graze) * (2.0 * SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + altitude + graze), 0.0)) /
					(SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + altitude);
		float across = length(ray.xz);
		float2 level = across > 1e-6 ? ray.xz / across : float2(1.0, 0.0);
		horizonRay = float3(level.x, 0.0, level.y) * sqrt(1.0 - dip * dip) - float3(0.0, dip, 0.0);
	}
	// the history (gAerialPerspectiveHistory): each of the first SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT
	// slices' light per meter and the fog's share of it, from where its middle was in the last frame's view (the last view
	// projection and eye, where the view was at this place then), blended in by historyBlend; per meter, since the slices
	// there are of other lengths; none for a slice the last frame's volume doesn't hold (behind its eye, outside its view,
	// past its history)
	uint first = id.z * SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT;
	uint historyFirst = id.z * SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT;
	float historyDepth = float(SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT * max(data.viewCount, 1u));
	bool viewHeld = data.history != 0u && view.previousEyePosition.w > 0.0;
	Texture3D<float4> history = gAerialPerspectiveHistory[data.historySlot ^ 1u];
	RWTexture3D<float4> historyImage = gAerialPerspectiveHistoryImages[data.historySlot];

	uint airFirst = id.z * (SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT / airScale);
	gAerialPerspectiveLightImages[0].Store(uint3(id.xy, first), float4(0.0, 0.0, 0.0, 0.0));
	gAerialPerspectiveTransmittanceImage[uint3(id.xy, first)] = float4(1.0, 1.0, 1.0, 1.0);
	if (airCell)
		gAerialPerspectiveLightImages[1].Store(uint3(id.xy / airScale, airFirst), float4(0.0, 0.0, 0.0, 0.0));
	float3 light = 0.0; // in the renderer's units
	float3 transmittance = 1.0;
	// and the air's alone, without the fog (gAerialPerspective[2], see AerialPerspectiveAirAt): the clouds take the fog in
	// front of them per pixel, as the backdrop does (CloudsOver); from the volume, its cells too coarse for a thin dense layer
	// seen along the horizon (the banks' few metres), they stood out against the backdrop between them, dark dashes along the
	// horizon, which a turning view smeared through the clouds' history
	float3 airLight = 0.0;
	float3 airTransmittance = 1.0;
	float previous = 0.0; // meters
	float4 ambient = 0.0;
	// what the shadows take of the backdrop along the ray (gBackdropShadows): the air's light, and the sun's light the fog
	// scatters with them and without (its luminance)
	float3 airTaken = 0.0;
	float fogShaded = 0.0;
	float fogOpen = 0.0;
	for (uint slice = 1; slice < SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT; slice++)
	{
		float distance = AerialPerspectiveDistance(float(slice));
		float sliceLength = distance - previous;
		float step = sliceLength / float(SHADER_TYPES_AERIAL_PERSPECTIVE_STEP_COUNT);
		bool held = slice <= SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT;
		float stepOffset = held ? offset : 0.5;
		// the light around the air in the scene, the indirect lighting's at the slice's middle (it changes slowly: taken
		// every other slice, for two, the 8 probes' 6 faces each being most of a slice's reads), where its probes hold it
		float middle = 0.5 * (previous + distance);
		float3 middleRay = middle < groundReach ? ray : horizonRay;
		if ((slice & 1u) != 0u)
			ambient = middle <= sceneReach ? AerialPerspectiveAmbient(eye + middleRay * (middle / metersPerUnit)) : 0.0;
		// the emitters' light at the slice's middle, for its steps' fog to scatter (kFogEmitterCandidateCount), no nearer than
		// the slice is long: a slice at a time rather than a step, a ray each
		// (none where the near volume is made: fogStart)
		float3 emittersLight = 0.0;
		if (fog && emitters && middle <= sceneReach && fogStart <= 0.0)
		{
			float3 point = eye + middleRay * (middle / metersPerUnit);
			float nearest = sliceLength / metersPerUnit;
			float density = FogExtinction(data, length(origin + middleRay * (middle * 1e-3)) - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS) / kFogEmitterDenseExtinction;
			uint sampleCount = 1u + uint(float(kFogEmitterSampleCount - 1u) * saturate(density));
			// (in a thinner fog, a frame at random in proportion, its light weighed up by as much: Russian roulette, by a
			// number the cell's 8x8 group shares, so that its threads skip the points together. a point every frame at every
			// slice in the default haze took the pass from 0.16 ms to 1.98 at Bistro's night, its emitters' light in the haze
			// hardly any; by a number per cell, still 1.26: a group with any cell to sample waited for it)
			float chance = saturate(density);
			uint draw = ShadowHash(uint2((id.x >> 3u) + (id.y >> 3u) * 64u + id.z * 4096u, slice ^ (data.frame * 0x9e3779b9u)));
			if (chance >= 1.0 || float(draw >> 8u) * (1.0 / 16777216.0) < chance)
			{
				// (what a unit of the points' light shows as: the fog's scattering over the slice, through the air before it)
				float shown = Luminance(fogAlbedo) * density * kFogEmitterDenseExtinction * (sliceLength * 1e-3) * Luminance(transmittance) *
							  view.exposure / max(chance, 1e-6);
				emittersLight = FogEmittersAt(data, point, middleRay, nearest * nearest, sampleCount, emittersMoving, shown, emitterRoulette, lightRandom) /
								max(chance, 1e-6);
			}
		}
		// the slice's own: what it scatters toward its start, and what it lets through (and the air's alone)
		float3 sliceLight = 0.0;
		float3 sliceTransmittance = 1.0;
		float3 sliceAirLight = 0.0;
		float3 sliceAirTransmittance = 1.0;
		for (uint stepIt = 0; stepIt < SHADER_TYPES_AERIAL_PERSPECTIVE_STEP_COUNT; stepIt++)
		{
			// the step (meters), past the surface along the horizon's ray, cut where the march ends
			float stepStart = previous + float(stepIt) * step;
			float stepEnd = min(stepStart + step, marchReach);
			if (stepEnd <= stepStart)
				break;
			float stepLength = (stepEnd - stepStart) * 1e-3; // km
			float at = lerp(stepStart, stepEnd, stepOffset);
			float3 toward = at < groundReach ? ray : horizonRay;
			float3 position = origin + toward * (at * 1e-3);
			float r = length(position);
			float muSun = dot(position / r, sun);
			float altitude = r - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
			// the medium over the step, its exponential layers' mean between the altitudes of the step's ends
			// (SkyMediumAlong, FogDepthAlong): taken at a point, a far step kilometres long from above the fog, crossing
			// the layer where it lands, had its density there, another each row of cells, stripes across the sky at the
			// horizon from 500 m up
			float altitudeStart = length(origin + (stepStart < groundReach ? ray : horizonRay) * (stepStart * 1e-3)) - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
			float altitudeEnd = length(origin + (stepEnd < groundReach ? ray : horizonRay) * (stepEnd * 1e-3)) - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
			// (none of the sky's where it doesn't light the scene, or its aerial perspective is off: the fog alone)
			SkyMedium medium = skyAir ? SkyMediumAlong(altitudeStart, altitudeEnd, aerosols) : (SkyMedium)0;
			// the fog: it scatters what it takes by its albedo (its colour, white for water and haze), by a phase of its own
			// (AerialPerspectiveData::fogScattering)
			float fogExtinction = fog ? FogDepthAlong(data, altitudeStart, altitudeEnd, stepLength) / stepLength : 0.0;
			// (past fogStart alone: a step across it takes its share past it)
			if (fogStart > stepStart)
				fogExtinction *= saturate((stepEnd - fogStart) / (stepEnd - stepStart));
			float3 extinction = medium.extinction + fogExtinction;
			// (the sky's sun's through the atmosphere, or the directional light's as it reaches the ground, its colour)
			float3 sunLight = skyLighting ? SkyTransmittance(transmittanceTable, linear, r, muSun) * SkySunVisible(position, sun) : data.airColor.rgb;
			if (fog)
				sunLight *= exp(-FogDepthToSky(data, altitude, muSun));
			float3 openLight = sunLight; // (without the shadows, for what they take of the backdrop)
			if (shafts && at <= sceneReach && any(sunLight > 0.0))
				sunLight *= AerialPerspectiveShadow(data.shaftLight, eye + toward * (at / metersPerUnit));
			// (and the clouds' shadow: their shafts in the air and the fog under them)
			float cloudShade = CloudShaftAt(data, eye + toward * (at / metersPerUnit), sun);
			sunLight *= cloudShade;
			// the light scattered more than once: the sky's, as under an open sky, where the probes don't hold the air (the
			// fog's the sky's whole light, see skyAround, its ground's under the clouds' shadow)
			float3 around = ambient.rgb + (1.0 - ambient.a) * SkyMultipleScattering(multipleTable, linear, r, muSun) * data.sun.w;
			float3 fogAround = ambient.rgb + (1.0 - ambient.a) * (skyAround - (1.0 - cloudShade) * skyGround);
			float3 source = sunLight * (medium.rayleigh * rayleighPhase + medium.mie * miePhase + fogAlbedo * (fogExtinction * fogPhase)) * data.sun.w +
							around * medium.scattering + fogAlbedo * fogAround * fogExtinction;
			// the punctual lights' in the fog, within the scene's reach (where their shadow views and clusters are): every one
			// of the point's cluster, or kFogLightCandidateCount of them resampled
			if (fogExtinction > 0.0 && at <= sceneReach && fogStart <= 0.0)
				source += fogAlbedo * (fogExtinction * FogLightsAt(data, eye + toward * (at / metersPerUnit), toward, 0.0, lightRandom));
			source += fogAlbedo * (fogExtinction * emittersLight);
			float3 through = exp(-extinction * stepLength);
			sliceLight += sliceTransmittance * (source - source * through) / max(extinction, 1e-9);
			float3 airSource = sunLight * (medium.rayleigh * rayleighPhase + medium.mie * miePhase) * data.sun.w + around * medium.scattering;
			float3 airThrough = exp(-medium.extinction * stepLength);
			sliceAirLight += sliceAirTransmittance * (airSource - airSource * airThrough) / max(medium.extinction, 1e-9);
			sliceAirTransmittance *= airThrough;
			// (what reaches the eye of a unit source over the step, as the light's)
			float3 reaching = transmittance * sliceTransmittance * (1.0 - through) / max(extinction, 1e-9);
			airTaken += reaching * (openLight - sunLight) * (medium.rayleigh * rayleighPhase + medium.mie * miePhase) * data.sun.w;
			fogShaded += Luminance(reaching * sunLight) * fogExtinction;
			fogOpen += Luminance(reaching * openLight) * fogExtinction;
			sliceTransmittance *= through;
		}
		if (held)
		{
			float4 stored = float4(sliceLight / sliceLength, 0.0);
			if (viewHeld)
			{
				// (the slice's place in the history is half a slice before its end, which is where its texel's middle is: slice
				// n's is the history's texel n - 1. taken at the middle of its length, a little short of that by the slices'
				// growing, and read half a texel nearer the eye than that, a still view's slice took half of its history
				// from the slice before it every frame: at historyBlend what the slices held lagged what they are lit by along
				// the ray, 0.19 of it a slice, and past the fog's near volume's reach, where the fog starts here, the first
				// slices of it held a fifth, a third, half of its light: a settled view's far fog darker than a view's new to
				// it, and than the backdrop's, with the clouds past it dark shapes against the fog that hides them)
				float3 point = eye + ray * (AerialPerspectiveDistance(float(slice) - 0.5) / metersPerUnit);
				float4 clip = mul(view.previousViewProjection, float4(point, 1.0));
				if (clip.w > 0.0)
				{
					float2 uv = clip.xy / clip.w * 0.5 + 0.5;
					float previousSlice = AerialPerspectiveSlice(length(point - view.previousEyePosition.xyz) * metersPerUnit);
					if (all(uv >= 0.0) && all(uv <= 1.0) && previousSlice <= float(SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT))
					{
						// (within the view's texels' middles: the views' histories are stacked)
						float along = clamp(previousSlice, 0.5, float(SHADER_TYPES_AERIAL_PERSPECTIVE_HISTORY_SLICE_COUNT) - 0.5);
						float3 uvw = float3(uv, (float(historyFirst) + along) / historyDepth);
						stored = lerp(stored, history.SampleLevel(linear, uvw, 0.0), data.historyBlend);
					}
				}
			}
			historyImage[uint3(id.xy, historyFirst + slice - 1u)] = stored;
			sliceLight = stored.rgb * sliceLength;
		}
		light += transmittance * sliceLight;
		transmittance *= sliceTransmittance;
		airLight += airTransmittance * sliceAirLight;
		airTransmittance *= sliceAirTransmittance;
		previous = distance;
		gAerialPerspectiveLightImages[0].Store(uint3(id.xy, first + slice), float4(light, 0.0));
		gAerialPerspectiveTransmittanceImage[uint3(id.xy, first + slice)] = float4(transmittance, 1.0);
		if (airCell && slice % airScale == 0u)
			gAerialPerspectiveLightImages[1].Store(uint3(id.xy / airScale, airFirst + slice / airScale), float4(airLight, 0.0));
	}
	gRWTextures[SHADER_TYPES_BACKDROP_SHADOWS_RW_TEXTURE][uint2(id.x, id.z * SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT + id.y)] =
		float4(airTaken, fogOpen > 0.0 ? saturate(fogShaded / fogOpen) : 1.0);
}

// what the shadows take of the backdrop along a pixel's ray (local, its place in the view index'th view's viewport, 0 to
// 1), between the volume's cells (see SHADER_TYPES_BACKDROP_SHADOWS_TEXTURE)
float4 BackdropShadowsAt(float2 local, uint viewIndex)
{
	const float2 size = float2(SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT);
	float2 cell = clamp(local * size, 0.5, size - 0.5) + float2(0.0, float(viewIndex) * size.y);
	float2 uv = cell / float2(size.x, size.y * float(SHADER_TYPES_SPLIT_VIEW_COUNT));
	return gTextures[SHADER_TYPES_BACKDROP_SHADOWS_TEXTURE].SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], uv, 0.0);
}

// the sky's view of itself from each split view's eye (SHADER_TYPES_SKY_EYE_VIEW_RW_TEXTURE, the views' tables stacked
// along y): as the environment's table (EnvironmentSkyView, from half a metre up, which lights the scene), but from the
// eye's altitude over the planet's surface (AerialPerspectiveAltitude), so that from high over the ground the sky's
// horizon dips as the ground's does, with the air below it as the aerial perspective has it over the ground (by the
// ground's table the sky's horizon stayed where the surface's is, above the air's); a thread per texel and view, of the
// views AerialPerspectiveData::skyEyeViewRedraw says (the eye's altitude, the sun or the air changed), in the renderer's
// units. the sun's disk is the environment's, from the ground (SkyRadiance)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeSkyEyeView(uint3 id : SV_DispatchThreadID)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	if (id.x >= SHADER_TYPES_SKY_VIEW_WIDTH || id.y >= SHADER_TYPES_SKY_VIEW_HEIGHT || id.z >= data.viewCount ||
		(data.skyEyeViewRedraw & (1u << id.z)) == 0u)
		return;
	float2 uv = (float2(id.xy) + 0.5) / float2(SHADER_TYPES_SKY_VIEW_WIDTH, SHADER_TYPES_SKY_VIEW_HEIGHT);
	float r = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(data, gViewData[frameIndex][id.z].eyePosition.y);
	float viewZenithCos;
	float sunViewCos;
	SkyViewParametersFrom(uv, r, viewZenithCos, sunViewCos);
	float muSun = clamp(gEnvironment[0].skySun.y, -1.0, 1.0);
	float3 sunDirection = float3(sqrt(max(1.0 - muSun * muSun, 0.0)), muSun, 0.0);
	float sinZenith = sqrt(max(1.0 - viewZenithCos * viewZenithCos, 0.0));
	float3 direction = float3(sinZenith * sunViewCos, viewZenithCos, sinZenith * sqrt(max(1.0 - sunViewCos * sunViewCos, 0.0)));
	float3 sunLit;
	float3 light = SkyScatteredLight(
		gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], gTextures[SHADER_TYPES_SKY_MULTIPLE_SCATTERING_TEXTURE], gSamplers[SHADER_TYPES_CLAMP_SAMPLER],
		float3(0.0, r, 0.0), direction, sunDirection, 32, gEnvironment[0].skyAtmosphere.x, sunLit);
	gRWTextures[SHADER_TYPES_SKY_EYE_VIEW_RW_TEXTURE][uint2(id.x, id.z * SHADER_TYPES_SKY_VIEW_HEIGHT + id.y)] =
		float4(light, Luminance(sunLit)) * SHADER_TYPES_ATMOSPHERE_SUN_ILLUMINANCE;
}

// how a view's ray at ndc rises: its direction's y (ViewRay's) times a positive factor, which keeps its sign: the two
// rows of the unprojected points it takes
float AerialPerspectiveRise(ViewData view, float2 ndc)
{
	float4 nearPoint = mul(view.inverseViewProjection, float4(ndc, 1.0, 1.0));
	float4 farPoint = mul(view.inverseViewProjection, float4(ndc, 0.0, 1.0));
	return farPoint.y * nearPoint.w - nearPoint.y * farPoint.w;
}

// where to read the volume for what a pixel sees at a slice (AerialPerspectiveSlice's, of the volume's slices) at local, its
// place in its view's viewport (0 to 1), of the view index'th volume: the slice's place between its 2x2 cells about it, each
// by its bilinear weight, of those whose rays rise as the pixel's does, or fall. scale: the image's cells', each way and
// along the rays, in the volume's (1, or the air's SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE: its cells are the volume's
// every scale'th, whose middles are its own's less half a volume's cell). cells across the horizon from it see another air:
// a cell's ray rising a fraction of a degree is tens of metres over a bank a few metres deep kilometres away, where a
// pixel's falling one, on the sea, is in it, and the sea's first rows under the horizon took the cell above's fog at the
// sea's distance by its weight, a dark line along it (with the cells' place on the screen, another each frame as the view
// turned). most pixels read the four as one filtered tap
struct AerialPerspectiveTaps
{
	float3 uvw[4];
	float4 weights;
	uint count;
};

AerialPerspectiveTaps AerialPerspectiveTapsAt(AerialPerspectiveData data, float2 local, uint viewIndex, float slice, uint scale)
{
	AerialPerspectiveTaps taps;
	const float2 cells = float2(SHADER_TYPES_AERIAL_PERSPECTIVE_WIDTH, SHADER_TYPES_AERIAL_PERSPECTIVE_HEIGHT);
	float2 size = cells / float(scale);
	uint sliceCount = SHADER_TYPES_AERIAL_PERSPECTIVE_SLICE_COUNT / scale;
	// (the views' volumes stacked along z, as many as there are views: see Renderer::InternalFitVolumes)
	float depth = float(sliceCount * max(data.viewCount, 1u));
	float w = (float(viewIndex * sliceCount) + min(slice / float(scale), float(sliceCount - 1u)) + 0.5) / depth;
	float2 cell = clamp((local * cells - 0.5) / float(scale), 0.0, size - 1.0); // (between the cells' middles)
	taps.uvw[0] = float3((cell + 0.5) / size, w);
	taps.weights = float4(1.0, 0.0, 0.0, 0.0);
	taps.count = 1u;
	ViewData view = gViewData[gPushConstants.frameIndex][viewIndex];
	bool rises = AerialPerspectiveRise(view, local * 2.0 - 1.0) >= 0.0;
	float2 base = min(floor(cell), size - 2.0);
	float2 f = cell - base;
	float4 weights = float4((1.0 - f.x) * (1.0 - f.y), f.x * (1.0 - f.y), (1.0 - f.x) * f.y, f.x * f.y);
	float3 uvw[4];
	bool across = false;
	for (uint tapIt = 0; tapIt < 4u; tapIt++)
	{
		float2 at = base + float2(float(tapIt & 1u), float(tapIt >> 1u));
		uvw[tapIt] = float3((at + 0.5) / size, w);
		if ((AerialPerspectiveRise(view, (at * float(scale) + 0.5) / cells * 2.0 - 1.0) >= 0.0) != rises)
		{
			weights[tapIt] = 0.0;
			across = true;
		}
	}
	float total = weights.x + weights.y + weights.z + weights.w;
	if (!across || !(total > 0.0))
		return taps;
	taps.uvw = uvw;
	taps.weights = weights / total;
	taps.count = 4u;
	return taps;
}

float3 AerialPerspectiveRead(uint image, AerialPerspectiveTaps taps)
{
	SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	float3 value = 0.0;
	for (uint tapIt = 0; tapIt < taps.count; tapIt++)
		if (taps.weights[tapIt] > 0.0)
			value += taps.weights[tapIt] * gAerialPerspective[image].SampleLevel(linear, taps.uvw[tapIt], 0.0).rgb;
	return value;
}

// the air alone in front of what a pixel sees a distance from the eye (in the scene's units), without the fog, for the
// clouds (see CloudMarch): at local, its place in its view's viewport (0 to 1), of the view index'th volume, along ray
// from eye. light: the volume's air's (gAerialPerspective[2]); transmittance: the air's along the ray from the eye to
// there (SkyTransmittanceAlong), as the clouds' environment has it (ComputeCloudEnvironment); none where the sky's
// air is off (skyAir)
void AerialPerspectiveAirAt(AerialPerspectiveData data, float2 local, uint viewIndex, float3 eye, float3 ray, float distance, out float3 light, out float3 transmittance)
{
	light = 0.0;
	transmittance = 1.0;
	if (data.skyAir == 0u)
		return;
	float slice = AerialPerspectiveSlice(distance * data.metersPerUnit);
	light = AerialPerspectiveRead(2u, AerialPerspectiveTapsAt(data, local, viewIndex, slice, SHADER_TYPES_AERIAL_PERSPECTIVE_AIR_SCALE));
	float r = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(data, eye.y);
	transmittance = SkyTransmittanceAlong(r, ray.y, distance * data.metersPerUnit * 1e-3, gEnvironment[0].skyAtmosphere.x);
}

// how long the fog's way past the near volume (FogWayBetween's, meters) is where its sun's light is lit as the backdrop's
// fog (BackdropShadowsAt's mean along the ray) rather than at its middle (see AerialPerspectiveAt), in proportion up to it
static const float kFogShadeWay = 1000.0;

// the aerial perspective at what a pixel sees a distance from the eye (in the scene's units): at local, its place in its
// view's viewport (0 to 1), of the view index'th volume. light: what the air scatters toward the eye up to it, transmittance:
// what it lets through of it. the fog's near volume's first, where it is made (FogVolumeAt; its air from the eye: within
// the near volume's reach the air's light is a sliver of the fog's, and it lets through as much either way round), then
// the volume's, whose fog starts past it. where the near volume is made, the fog past it is per pixel, in closed form
// (FogWayBetween, FogLightAlong), with the air alone (AerialPerspectiveAirAt, FogWithAir): a dense layer a few metres deep
// is in a slice or two of the volume, and the volume's light and transmittance between its slices are linear along the
// ray. seen from above, the sea took the fog of the slice it is in by its place along it, rather than all of the banks
// just above it: rings about the eye, a slice apart, moving with it. its sun's light by the shadows'
// share at the fog's middle (the clouds', CloudShaftAt, and the scene's, AerialPerspectiveShadow), and toward the
// backdrop's along the ground (kFogShadeWay): the volume's cells' mean along the ray drew the clouds' shadows on the
// banks seen from above in blocks 12 pixels wide. the scene's lights and emitters scatter in the near volume's fog, not
// past it
void AerialPerspectiveAt(AerialPerspectiveData data, float2 local, uint viewIndex, float distance, out float3 light, out float3 transmittance)
{
	float meters = distance * data.metersPerUnit;
	// (from an eye under the sea the water's, in the air's place: OceanWaterAlong)
	if (OceanWaterInVolume(data, viewIndex))
	{
		OceanWaterAlong(data, local, viewIndex, meters, light, transmittance);
		return;
	}
	float3 fogLight;
	float fogTransmittance;
	FogVolumeAt(data, local, viewIndex, meters, fogLight, fogTransmittance);
	float reach = data.fogVolume != 0u ? data.fogReach[min(viewIndex, 3u)] : 0.0;
	if (reach > 0.0)
	{
		ViewData view = gViewData[gPushConstants.frameIndex][viewIndex];
		float3 eye = view.eyePosition.xyz;
		float3 ray = ViewRay(view, local * 2.0 - 1.0);
		AerialPerspectiveAirAt(data, local, viewIndex, eye, ray, min(meters, reach) / data.metersPerUnit, light, transmittance);
		if (meters > reach)
		{
			float3 farAirLight;
			float3 farAirTransmittance;
			AerialPerspectiveAirAt(data, local, viewIndex, eye, ray, distance, farAirLight, farAirTransmittance);
			float y = eye.y + ray.y * (reach / data.metersPerUnit);
			float way;
			float middle;
			float depth = FogWayBetween(data, ray, y, meters - reach, way, middle);
			float wayShare = saturate(way / kFogShadeWay);
			float3 point = eye + ray * ((reach + middle) / data.metersPerUnit);
			float sunShade = CloudShaftAt(data, point, data.sun.xyz);
			if (data.shaftLight != SHADER_TYPES_NO_SHADOW)
				sunShade *= AerialPerspectiveShadow(data.shaftLight, point);
			if (wayShare > 0.0)
				sunShade = lerp(sunShade, BackdropShadowsAt(local, viewIndex).a, wayShare);
			float3 pastFogLight;
			float3 pastFogTransmittance;
			FogLightAlong(data, ray, y, depth, sunShade, pastFogLight, pastFogTransmittance);
			float3 pastLight;
			float3 pastTransmittance;
			FogWithAir(pastFogLight, depth, saturate(way / (meters - reach)), max(farAirLight - light, 0.0) / max(transmittance, 1e-6),
				saturate(farAirTransmittance / max(transmittance, 1e-6)), pastLight, pastTransmittance);
			light += transmittance * pastLight;
			transmittance *= pastTransmittance;
		}
	}
	else
	{
		AerialPerspectiveTaps taps = AerialPerspectiveTapsAt(data, local, viewIndex, AerialPerspectiveSlice(meters), 1u);
		light = AerialPerspectiveRead(0u, taps);
		transmittance = AerialPerspectiveRead(1u, taps);
	}
	light = fogLight + fogTransmittance * light;
	transmittance *= fogTransmittance;
}

// the exponential integral E1 (Abramowitz and Stegun 5.1.53 and 5.1.56: a polynomial under 1, a rational function by
// exp(-x) / x from there), x above 0
float FogExponentialIntegral(float x)
{
	if (x < 1.0)
		return -log(max(x, 1e-30)) - 0.57721566 + x * (0.99999193 + x * (-0.24991055 + x * (0.05519968 + x * (-0.00976004 + x * 0.00107857))));
	return exp(-x) / x * (x * (x + 2.334733) + 0.250621) / (x * (x + 3.330657) + 1.681534);
}

// the integral, over the sine of a direction's rise (or fall) from 0 to one of at most 1, of what the fog lets through
// that way, exp(-depth / max(sine, least)): depth, its optical depth straight up (or down); least, the sine under which
// the way through it is no longer (see FogLayerDepthToSky, FogLayerDepthToGround). the sine by what it lets through,
// less the depth by E1 of the depth over the sine, from least on; what it lets through at least, up to it
float FogThroughIntegral(float depth, float least, float sine)
{
	if (!(depth > 0.0))
		return sine;
	least = clamp(least, 1e-6, 1.0);
	float total = min(sine, least) * exp(-depth / least);
	if (sine > least)
		total += sine * exp(-depth / sine) - least * exp(-depth / least) - depth * (FogExponentialIntegral(depth / sine) - FogExponentialIntegral(depth / least));
	return total;
}

// the fog's optical depth along a direction from an altitude (km) in closed form: rising, to the sky; falling, down to
// the surface where the direction meets it (the environment's ground is the surface). from up in the air the planet's
// horizon is under the horizontal, by dip's sine, and a direction between them passes over it: down to its lowest point
// over the surface, and from there out through the layer as a level ray, which is that twice less the way from the eye
// out the other way. to the surface there as well, as it was, the sky over the ocean's horizon showed through a fog that
// hid the far clouds next to it, from 100 m up. lowest: the lowest altitude along the way (km); sky: whether it ends in
// the sky
float FogDepthAlongDirection(AerialPerspectiveData data, float3 direction, float altitude, out float lowest, out bool sky)
{
	const float radius = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	float fall = -direction.y;
	float dip = sqrt(altitude * (2.0 * radius + altitude)) / (radius + altitude);
	lowest = altitude;
	sky = fall <= dip;
	if (fall <= 0.0)
		return FogDepthToSky(data, altitude, direction.y);
	if (fall <= dip)
	{
		lowest = max(altitude - (radius + altitude) * fall * fall / (1.0 + sqrt(1.0 - fall * fall)), 0.0);
		return 2.0 * FogDepthToSky(data, lowest, 0.0) - FogDepthToSky(data, altitude, fall);
	}
	return FogDepthToGround(data, altitude, fall);
}

// the sun's share of what the fog scatters toward a direction's start at an altitude (km), per unit of its optical depth
// over its albedo, in closed form: the sun's light through the layer above by the fog's phase, by the share the shadows
// leave of it, sunShade
float3 FogSunToward(AerialPerspectiveData data, float3 direction, float altitude, float sunShade)
{
	float3 sun = data.sun.xyz;
	float r = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + altitude; // the planet's center straight below: the vertical is +y
	// (the sky's sun's through the atmosphere, or the directional light's colour where the sky doesn't light the scene)
	float3 sunLight = (data.skyLighting != 0u ? SkyTransmittance(gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], gSamplers[SHADER_TYPES_CLAMP_SAMPLER], r, sun.y) *
												   SkySunVisible(float3(0.0, r, 0.0), sun)
											 : data.airColor.rgb) *
					  exp(-FogDepthToSky(data, altitude, sun.y));
	return sunLight * (SkyCornetteShanksPhase(dot(direction, sun), data.fogScattering.w) * data.sun.w * sunShade);
}

// what the fog scatters toward a direction's start at an altitude (km), per unit of its optical depth over its albedo,
// in closed form: the sun's (FogSunToward) and the light around (FogAround)
float3 FogSourceToward(AerialPerspectiveData data, float3 direction, float altitude, float sunShade)
{
	return FogSunToward(data, direction, altitude, sunShade) + FogAroundShaded(gEnvironment[0], direction, data.fogForwardShare, sunShade);
}

// the fog between a height y in the scene and a distance (meters) farther along a direction, in closed form: its optical
// depth, from there less from the farther point (FogDepthAlongDirection). way: how long it is (meters), its depth over its
// densest extinction along it; middle: where it is (meters from the start), the way's half in from its lowest point (the
// farther end, falling to a surface; the start, rising; where the direction passes over the planet's curve, from high up)
float FogWayBetween(AerialPerspectiveData data, float3 direction, float y, float meters, out float way, out float middle)
{
	way = 0.0;
	middle = 0.0;
	if (data.enabled == 0u || data.fog.x <= 0.0 || !(meters > 0.0))
		return 0.0;
	float altitude = AerialPerspectiveAltitude(data, y);
	// (the farther point's altitude over the planet's curve, the planet's center straight below the start)
	const float radius = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	float farAltitude = length(float3(0.0, radius + altitude, 0.0) + direction * (meters * 1e-3)) - radius;
	float lowest;
	float farLowest;
	bool sky;
	float depth = max(FogDepthAlongDirection(data, direction, altitude, lowest, sky) - FogDepthAlongDirection(data, direction, farAltitude, farLowest, sky), 0.0);
	float fall = -direction.y;
	float over = fall > 0.0 ? (radius + altitude) * fall * 1e3 : 0.0; // (where it passes over the curve, meters)
	float least = altitude;
	float at = 0.0;
	if (over > 0.0 && meters > over)
	{
		least = lowest;
		at = over;
	}
	else if (farAltitude < altitude)
	{
		least = farAltitude;
		at = meters;
	}
	way = depth / max(FogExtinction(data, least), 1e-12) * 1e3;
	float half = 0.5 * min(way, meters);
	middle = clamp(at, half, meters - half);
	return depth;
}

// what a depth of the fog along a direction from a height y in the scene scatters toward its start, and lets through
// (FogWayBetween's), in closed form, the light around the same along the way. the sun's light reaches the fog farther
// down through more of it: falling, the sun's at the start by its mean over the way, as through a level layer (a step
// down the way as much deeper in for the sun as its fall over the sun's rise), as the aerial perspective's volume has it
// a step at a time; at the start's alone, the banks seen from above took their tops' light all through, deep in brighter
// by the sun's rise and the way's fall over the sun's rise. sunShade: the share the shadows leave of the sun's light
void FogLightAlong(AerialPerspectiveData data, float3 direction, float y, float depth, float sunShade, out float3 light, out float3 transmittance)
{
	light = 0.0;
	transmittance = 1.0;
	if (!(depth > 0.0))
		return;
	float altitude = AerialPerspectiveAltitude(data, y);
	float through = exp(-depth);
	float fall = -direction.y;
	float sunShare = 1.0;
	float muSun = data.sun.y;
	if (fall > 0.0 && muSun > 0.0 && depth > 1e-4)
	{
		float deeper = 1.0 + fall / muSun;
		sunShare = (1.0 - exp(-depth * deeper)) / (deeper * (1.0 - through));
	}
	light = data.fogScattering.rgb * (FogSunToward(data, direction, altitude, sunShade) * sunShare + FogAroundShaded(gEnvironment[0], direction, data.fogForwardShare, sunShade)) *
			(1.0 - through);
	transmittance = float3(through);
}

// the fog between a height y in the scene and a distance (meters) farther along a direction, in closed form
// (FogWayBetween, FogLightAlong): for what is in front of the clouds seen from in or over their layer (CloudFogAbove), where
// the fog near the ground is behind them, and the air's share of the fog's light at the horizon (FogToSky) is past them
void FogBetween(AerialPerspectiveData data, float3 direction, float y, float meters, float sunShade, out float3 light, out float3 transmittance)
{
	float way;
	float middle;
	FogLightAlong(data, direction, y, FogWayBetween(data, direction, y, meters, way, middle), sunShade, light, transmittance);
}

// x over 1 - exp(-x): the mean source over a depth x along a way, per the light it scatters (1 at none)
float3 FogSourceShare(float3 x)
{
	return select(x < 1e-4, 1.0 + 0.5 * x, x / (1.0 - exp(-x)));
}

// the fog and the air along the same way, each's light and depth over it alone given: the air's in front of the fog for
// as much of the way as isn't the fog's (the fog's way over the whole, share), and the two mixed over the rest, the light
// there their sources' mean by their depths (as FogToSky has them at the horizon). seen from above the fog is at the way's
// end, where a surface stands in it, the air in front; along the ground the two are along the whole of it
void FogWithAir(float3 fogLight, float fogDepth, float share, float3 airLight, float3 airTransmittance, out float3 light, out float3 transmittance)
{
	float3 airDepth = -log(max(airTransmittance, 1e-6));
	float3 frontDepth = airDepth * (1.0 - share);
	float3 frontTransmittance = exp(-frontDepth);
	float3 mixedDepth = fogDepth + airDepth * share;
	float3 mixedLight = (fogLight * FogSourceShare(float3(fogDepth)) + airLight * share * FogSourceShare(airDepth)) / FogSourceShare(mixedDepth);
	float3 frontLight = airLight * (1.0 - share) * FogSourceShare(airDepth) / FogSourceShare(frontDepth);
	light = frontLight + frontTransmittance * mixedLight;
	transmittance = frontTransmittance * exp(-mixedDepth);
}

// what the fog near the ground does to the environment seen along a direction from a height y in the scene, in closed
// form (no shadows but sunShade's, the share of the sun's light they leave, over it and the ground's in the light
// around: the aerial perspective's for the backdrop, see FogToSkyFromEye): what it lets through, exp of the optical depth
// through the layer that way (FogDepthToSky, rising; FogDepthToGround, falling: the environment's ground is the
// surface), and what it scatters toward the eye, its source
// (the sun's light through the layer above by the fog's phase, and the light around, FogAround) over the depth, the
// source constant along the way. for the backdrop, the sky a ray or a refraction shows, and the environment the shading
// reflects (the sky has the rest of the air already); nothing where the air isn't drawn. the backdrop took the volume's
// slice of the fog alone along the whole ray until 2026-11-05: its cells, 16 pixels apart, straddle the horizon, and the
// sky's last rows took half of the cells below it (through the planet then, see ComputeAerialPerspective), a dark band
// over the ground plane's horizon; per pixel the fog's horizon is a line, as the sky's.
//
// roughness: of the surface that reflects it (0: a ray's, the backdrop's), what it lets through the mean over the
// roughness's lobe, as the environment it is over is prefiltered for it: over the sines of the directions' rise within
// twice alpha of the direction's (a GGX lobe's reflection is 2.6 alpha wide at half its peak), in closed form
// (FogThroughIntegral). the fog is a bright band a few degrees tall over the horizon above a ground it barely covers
// from a few metres up: along the direction alone, MetalRoughSpheres' roughest spheres had the band's edge across them
// as a hard line, as a mirror's
void FogToSky(AerialPerspectiveData data, float3 direction, float y, float roughness, float sunShade, out float3 light, out float3 transmittance)
{
	light = 0.0;
	transmittance = 1.0;
	if (data.enabled == 0u || data.fog.x <= 0.0)
		return;
	float altitude = AerialPerspectiveAltitude(data, y);
	float through;
	float depth = 0.0;
	float3 airDepth = 0.0;
	float width = min(2.0 * roughness * roughness, 1.0);
	if (width < 1e-3)
	{
		// (along the direction alone: FogDepthAlongDirection)
		float lowest;
		bool sky;
		depth = FogDepthAlongDirection(data, direction, altitude, lowest, sky);
		through = exp(-depth);
		// (the air's optical depth along the fog's way, where the direction is the sky's and the volume holds the air: the
		// way as long as the fog's depth over its extinction where it is densest along it)
		if (sky && data.skyAir != 0u && depth > 1e-6)
			airDepth = SkyMediumAlong(lowest, lowest, gEnvironment[0].skyAtmosphere.x).extinction * (depth / max(FogExtinction(data, lowest), 1e-12));
	}
	else
	{
		// (each way's depth is its depth straight up or down over the sine, the sine no less than where the layer's ways
		// end: the two layers' as one, by their depths along the ground)
		float up = FogDepthToSky(data, altitude, 1.0);
		float down = FogDepthToGround(data, altitude, 1.0);
		float upLeast = up / max(FogDepthToSky(data, altitude, 0.0), 1e-12);
		float downLeast = down / max(FogDepthToGround(data, altitude, 0.0), 1e-12);
		float low = max(direction.y - width, -1.0);
		float high = min(direction.y + width, 1.0);
		float total = FogThroughIntegral(up, upLeast, max(high, 0.0)) - FogThroughIntegral(up, upLeast, max(low, 0.0)) +
					  FogThroughIntegral(down, downLeast, max(-low, 0.0)) - FogThroughIntegral(down, downLeast, max(-high, 0.0));
		through = saturate(total / max(high - low, 1e-6));
	}
	float3 source = FogSourceToward(data, direction, altitude, sunShade);
	light = data.fogScattering.rgb * source * (1.0 - through);
	transmittance = float3(through);
	// the air is along the same way as the fog, not behind it: where both are deep (toward the horizon) what shows is
	// their sources' mean by their extinctions, as the volume has it for what stands far off (ComputeAerialPerspective),
	// not the fog's alone. so the fog's light by its share of the two's depth, and the sky's glow (which is the air's
	// light along the whole direction: its source along the way taken as that) for the air's share of what the two
	// hide, less what the fog alone was taken to hide of it: with the sky all behind the fog, as it was, the sky at the
	// horizon was the fog's light, and a far cloud or shore next to it the volume's mean, a fifth brighter by day in the
	// default haze (the gaps between the far clouds at the ocean's horizon dark dashes: the user's report). what is past
	// the air (the disks, the stars) through the fog alone, as transmittance has it
	if (any(airDepth > 0.0))
	{
		float3 both = airDepth + depth;
		float3 hidden = 1.0 - exp(-both);
		float3 glow = SkyGlow(gEnvironment[0], EnvironmentDirection(direction)) * gPushConstants.environmentIntensity;
		light = data.fogScattering.rgb * source * (depth / both) * hidden + glow * (airDepth / both * hidden + exp(-both) - through);
	}
}

// the fog toward the sky along a direction from a point in the scene (FogToSky), its sun's light under the clouds' shadow
// there (CloudShaftAt): what a surface reflects or a ray from it misses, whose way out of the layer is about it. lit
// whole, the sea in a cloud's shadow under the banks glittered with the bright fog its waves reflect, where without the
// banks it is dark
void FogToSkyFrom(AerialPerspectiveData data, float3 direction, float3 position, float roughness, out float3 light, out float3 transmittance)
{
	FogToSky(data, direction, position.y, roughness, CloudShaftAt(data, position, data.sun.xyz), light, transmittance);
}

// the height in the scene of one of the fog's levels of the irradiance (see FogIrradianceAt): where its optical depth
// straight up is the level's share of the ground's, by bisection (the depth falls with the altitude) up to where both
// layers are thirty of their scale heights below
float FogIrradianceLevelHeight(AerialPerspectiveData data, uint level)
{
	float groundAltitude = AerialPerspectiveAltitude(data, data.groundHeight);
	float target = FogDepthToSky(data, groundAltitude, 1.0) * (1.0 - float(level) / float(SHADER_TYPES_FOG_IRRADIANCE_LEVEL_COUNT - 1u));
	float low = groundAltitude;
	float high = groundAltitude + 30.0 * max(data.fog.y, data.fog.w) + max(data.fogBankPlace.w, 0.0);
	for (uint stepIt = 0; stepIt < 32u; stepIt++)
	{
		float middle = 0.5 * (low + high);
		if (FogDepthToSky(data, middle, 1.0) > target)
			low = middle;
		else
			high = middle;
	}
	return data.groundHeight + (low - groundAltitude) * (1e3 / data.metersPerUnit);
}

// a point of the octahedral map of the sphere (the world's directions, once normalized) at e, -1 to 1 each way: the
// upper half inside the diamond, the lower folded out to the corners
float3 FogIrradiancePoint(float2 e)
{
	float3 p = float3(e.x, 1.0 - abs(e.x) - abs(e.y), e.y);
	if (p.y < 0.0)
	{
		p.x = (1.0 - abs(e.y)) * (e.x >= 0.0 ? 1.0 : -1.0);
		p.z = (1.0 - abs(e.x)) * (e.y >= 0.0 ? 1.0 : -1.0);
	}
	return p;
}

// what the fog near the ground changes of the environment's irradiance seen from each of its levels below the last
// (SHADER_TYPES_IRRADIANCE_CHANGES_RW_TEXTURE's rows after the clouds', a texel a coefficient, as
// EnvironmentData::irradiance: see EnvironmentIrradiance), the light a ray from there that meets nothing takes
// (EnvironmentRadianceSeenFrom) less the environment's without the fog, over the whole sphere (downward, the
// environment's ground through the fog below), by the coefficient's basis function along the direction (in the
// panorama's space, as the environment's are) and its solid angle (the octahedron's point's distance cubed, inverted;
// the sphere's 4 pi in all), by the cosine lobe's share of its band (1, 2/3, 1/4), per unit of the environment's
// intensity. a group a level, a thread a texel of 2 by 2 directions, the coefficients summed one after another
groupshared float4 gFogIrradianceSums[SHADER_TYPES_FOG_IRRADIANCE_SIZE * SHADER_TYPES_FOG_IRRADIANCE_SIZE];

[shader("compute")]
[numthreads(SHADER_TYPES_FOG_IRRADIANCE_SIZE, SHADER_TYPES_FOG_IRRADIANCE_SIZE, 1)]
void ComputeFogIrradiance(uint3 groupId : SV_GroupID, uint3 local : SV_GroupThreadID, uint index : SV_GroupIndex)
{
	const uint size = SHADER_TYPES_FOG_IRRADIANCE_SIZE;
	const uint threadCount = size * size;
	gShadingViewId = 0u;
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	EnvironmentData environment = gEnvironment[0];
	uint level = groupId.x;
	float y = FogIrradianceLevelHeight(data, level);
	float scale = 1.0 / max(gPushConstants.environmentIntensity, 1e-6);
	float3 sums[9];
	float weights = 0.0;
	[ForceUnroll]
	for (uint i = 0; i < 9; i++)
		sums[i] = 0.0;
	[ForceUnroll]
	for (uint sampleIt = 0; sampleIt < 4u; sampleIt++)
	{
		float2 at = float2(local.xy * 2u + uint2(sampleIt & 1u, sampleIt >> 1u)) + 0.5;
		float3 onOctahedron = FogIrradiancePoint(at / float(2u * size) * 2.0 - 1.0);
		float away = length(onOctahedron);
		float weight = 1.0 / (away * away * away);
		float3 direction = onOctahedron / away;
		float3 fogLight;
		float3 fogTransmittance;
		FogToSky(data, direction, y, 0.0, 1.0, fogLight, fogTransmittance);
		float3 change = (EnvironmentRadianceWithoutLights(environment, direction) * (fogTransmittance - 1.0) + fogLight) * (scale * weight);
		float basis[9] = ShBasis(EnvironmentDirection(direction));
		[ForceUnroll]
		for (uint i = 0; i < 9; i++)
			sums[i] += change * basis[i];
		weights += weight;
	}
	// (the weights' sum alongside the first coefficient's)
	float solidAngle = 0.0;
	[ForceUnroll]
	for (uint i = 0; i < 9; i++)
	{
		gFogIrradianceSums[index] = float4(sums[i], weights);
		GroupMemoryBarrierWithGroupSync();
		for (uint stride = threadCount / 2u; stride > 0u; stride /= 2u)
		{
			if (index < stride)
				gFogIrradianceSums[index] += gFogIrradianceSums[index + stride];
			GroupMemoryBarrierWithGroupSync();
		}
		if (index == 0u)
		{
			float4 sum = gFogIrradianceSums[0];
			if (i == 0u)
				solidAngle = sum.a;
			float band = i == 0u ? 1.0 : (i < 4u ? 2.0 / 3.0 : 0.25);
			gRWTextures[SHADER_TYPES_IRRADIANCE_CHANGES_RW_TEXTURE][uint2(i, 1u + level)] = float4(sum.rgb * (4.0 * kPi / solidAngle) * band, 0.0);
		}
		GroupMemoryBarrierWithGroupSync();
	}
}

// the air between two distances from the eye (the scene's units) along the shading pixel's ray (gFragmentPixel, in
// gShadingViewId's view), by the volume: what it lets through of what is at the farther and what it adds, from the
// integrals from the eye (the farther's light is the nearer's plus the nearer's transmittance times the air's between).
// for what a ray from a surface shows, as if that lay along the eye's ray that much farther: the air is nearly the same
// within the scene's reach, the shadows and the probes aside. nothing where the air isn't drawn
void AerialPerspectiveBetween(float near, float far, out float3 light, out float3 transmittance)
{
	light = 0.0;
	transmittance = 1.0;
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	if (data.enabled == 0u)
		return;
	ViewData view = gViewData[frameIndex][gShadingViewId];
	float2 local = (float2(gFragmentPixel) + 0.5 - view.viewport.xy) / view.viewport.zw;
	float3 nearLight;
	float3 nearTransmittance;
	float3 farLight;
	float3 farTransmittance;
	AerialPerspectiveAt(data, local, gShadingViewId, near, nearLight, nearTransmittance);
	AerialPerspectiveAt(data, local, gShadingViewId, far, farLight, farTransmittance);
	transmittance = farTransmittance / max(nearTransmittance, 1e-6);
	light = max(farLight - nearLight, 0.0) / max(nearTransmittance, 1e-6);
}

// the same at what a pixel sees at a depth (reversed, the main depth's): a surface's color is then its color times
// transmittance, plus light (where something was drawn: the backdrop, the sky, has it already)
void AerialPerspectiveAtDepth(
	AerialPerspectiveData data, ViewData view, uint viewIndex, uint2 pixel, float depth, out float3 light, out float3 transmittance)
{
	float2 local = (float2(pixel) + 0.5 - view.viewport.xy) / view.viewport.zw;
	float4 world = mul(view.inverseViewProjection, float4(local * 2.0 - 1.0, depth, 1.0));
	float distance = length(world.xyz / world.w - view.eyePosition.xyz);
	AerialPerspectiveAt(data, local, viewIndex, distance, light, transmittance);
}
