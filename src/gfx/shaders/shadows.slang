// the punctual lights' shadows from the atlas, or the traced ones (see tracedshadows.slang): ShadowFactor. a part of
// shaders.slang

implementing speedo;

#include "bindings.h"

// the fragment being shaded's pixel, and whether it takes the traced shadows, the indirect lighting's near field and the
// emitters' light there (the main pass's opaque fragments, at the depth the pre-pass drew: PushConstants::prepassImages),
// set by the fragment entry points
static uint2 gFragmentPixel;
// and the view it is in (the push constants' viewId where a draw is a view's, the pixel's view in the visibility buffer's
// shading, which shades every view's pixels at once: see ComputeMainVisibility)
static uint gShadingViewId;
static bool gFragmentShadowMask;
static bool gFragmentGiNear;
static bool gFragmentEmitters;
// whether the surface being shaded is transmissive (set by ShadeFragment), which the caustics' photons don't land on
static bool gShadingTransmissive = false;

// which of the frame's traced shadows' slots a light is (see ShadowTraceData), or -1
int TracedShadowSlot(uint lightIndex)
{
	uint4 lights = gShadowTrace[gPushConstants.frameIndex][0].lights;
	return lights.x == lightIndex ? 0 : lights.y == lightIndex ? 1 : lights.z == lightIndex ? 2 : lights.w == lightIndex ? 3 : -1;
}

// where a point is in a light's shadow views (see ShadowData): the view (a directional light's nearest cascade whose
// filter stays in its tile, a point light's cube face), and the point's atlas coordinates and depth in it. the point is
// pushed off its surface along the geometry's normal by up to 3 texels of the view (normal offset), against acne, on the
// side facing the light. kShadowMapNone where the light has no views or none covers the point, kShadowMapNearer where it
// is nearer the light than anything its view saw
static const uint kShadowMapPlaced = 0u;
static const uint kShadowMapNone = 1u;
static const uint kShadowMapNearer = 2u;
struct ShadowMapPlace
{
	ShadowData view;
	float2 uv; // in the atlas
	float depth;
};

uint PlaceInShadowMap(uint lightIndex, LightData light, float3 position, float3 geometryNormal, float3 toLight, out ShadowMapPlace place)
{
	place = (ShadowMapPlace)0;
	uint frameIndex = gPushConstants.frameIndex;
	uint first = gLightShadows[frameIndex][lightIndex];
	if (first == SHADER_TYPES_NO_SHADOW)
		return kShadowMapNone;

	uint viewIndex = first;
	if (light.type == SHADER_TYPES_LIGHT_TYPE_POINT)
	{
		// the cube face the point is in
		float3 d = position - light.positionRange.xyz;
		float3 a = abs(d);
		uint face = a.x >= a.y && a.x >= a.z ? (d.x >= 0.0 ? 0u : 1u) : a.y >= a.z ? (d.y >= 0.0 ? 2u : 3u) : (d.z >= 0.0 ? 4u : 5u);
		viewIndex = first + face;
	}

	Texture2D atlas = gTextures[SHADER_TYPES_SHADOW_ATLAS_TEXTURE];
	float2 atlasSize;
	atlas.GetDimensions(atlasSize.x, atlasSize.y);
	float2 texel = 1.0 / atlasSize;

	// a directional light's cascades: each main view's (split screen's), finest first over all of them (see shadows::Plan),
	// so the first that covers the point is the finest any view has (fitted to the first view alone, the other views'
	// points were only where its far cascades reached)
	uint viewCount = light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL ? SHADER_TYPES_SHADOW_CASCADE_COUNT * max(gPushConstants.mainViewCount, 1u) : 1u;
	for (uint cascade = 0; cascade < viewCount; cascade++)
	{
		ShadowData shadow = gShadowViews[frameIndex][viewIndex + cascade];
		float texelSize = shadow.params.x;
		if (shadow.params.y > 0.0)
			texelSize *= length(position - light.positionRange.xyz);
		// far enough for the filter's reach (2 texels) at the angle the surface makes with the light, off the side facing
		// it: a surface lit from behind (diffuse transmission, the scattering's light from behind) pushed the other way was
		// behind itself as the light sees it, and shadowed its own transmitted light in the pattern of the point light's
		// cube faces (a star where they meet)
		float nDotL = dot(geometryNormal, toLight);
		float3 offsetNormal = nDotL >= 0.0 ? geometryNormal : -geometryNormal;
		nDotL = min(abs(nDotL), 1.0);
		float3 offsetPosition = position + offsetNormal * (texelSize * (1.0 + 2.0 * sqrt(1.0 - nDotL * nDotL)));
		float4 clip = mul(shadow.viewProjection, float4(offsetPosition, 1.0));
		if (clip.w <= 0.0)
			continue;
		float3 ndc = clip.xyz / clip.w;
		float2 local = ndc.xy * 0.5 + 0.5;
		// a cascade covers the point if its filter stays inside the tile: else the next (farther) one
		float2 margin = 2.5 * texel / shadow.atlasRect.zw;
		if (any(local < margin) || any(local > 1.0 - margin) || ndc.z < 0.0)
			continue; // past its far plane (depth reversed: 0 there)
		if (ndc.z > 1.0)
			return kShadowMapNearer;
		place.view = shadow;
		place.uv = shadow.atlasRect.xy + local * shadow.atlasRect.zw;
		place.depth = ndc.z;
		return kShadowMapPlaced;
	}
	return kShadowMapNone;
}

// the share of a light's atlas texels around a point (atlas coordinates) that see past it: 4x4 texels, as 3x3 bilinear
// lookups of four comparisons each (percentage closer filtering)
float ShadowMapFilter(float2 uv, float depth)
{
	Texture2D atlas = gTextures[SHADER_TYPES_SHADOW_ATLAS_TEXTURE];
	float2 atlasSize;
	atlas.GetDimensions(atlasSize.x, atlasSize.y);
	float2 texel = 1.0 / atlasSize;
	float lit = 0.0;
	for (int y = -1; y <= 1; y++)
		for (int x = -1; x <= 1; x++)
		{
			float2 st = (uv + float2(x, y) * texel) * atlasSize - 0.5;
			float2 base = floor(st);
			float2 f = st - base;
			// the four texels around: x (0, 1), y (1, 1), z (1, 0), w (0, 0)
			float4 stored = atlas.GatherRed(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], (base + 1.0) * texel);
			float4 visible = select(stored <= depth, float4(1.0), float4(0.0)); // depth reversed: farther is smaller
			lit += lerp(lerp(visible.w, visible.z, f.x), lerp(visible.x, visible.y, f.x), f.y);
		}
	return lit / 9.0;
}

// the meters a texel of a shadow view covers at a distance from its light (along its view, for a perspective one)
float ShadowTexelSize(ShadowData view, float toLightDistance)
{
	return view.params.x * (view.params.y > 0.0 ? toLightDistance : 1.0);
}

// how the depth of a point's tangent plane changes across the atlas (per atlas coordinate) where its view sees it: two
// points on the plane a texel's size from it, projected. a texel compared with the plane where the texel is, rather
// than with the point's depth, isn't the surface's own blocker where it slopes toward the light
float2 ShadowReceiverGradient(ShadowMapPlace place, float3 position, float3 normal, float texelSize)
{
	float3 t;
	float3 b;
	ShadowBasis(normal, t, b);
	float3 placeAt[3] = {position, position + t * texelSize, position + b * texelSize};
	float3 projected[3];
	for (uint i = 0; i < 3; i++)
	{
		float4 clip = mul(place.view.viewProjection, float4(placeAt[i], 1.0));
		float3 ndc = clip.xyz / max(clip.w, 1e-6);
		projected[i] = float3(place.view.atlasRect.xy + (ndc.xy * 0.5 + 0.5) * place.view.atlasRect.zw, ndc.z);
	}
	float2 du = projected[1].xy - projected[0].xy;
	float2 dv = projected[2].xy - projected[0].xy;
	float determinant = du.x * dv.y - du.y * dv.x;
	if (abs(determinant) <= 1e-12)
		return 0.0;
	float dzU = projected[1].z - projected[0].z;
	float dzV = projected[2].z - projected[0].z;
	return float2(dzU * dv.y - dzV * du.y, dzV * du.x - dzU * dv.x) / determinant;
}

static const uint kShadowSoftTapCount = 16u;
static const float kShadowSoftMostTexels = 16.0;

// the shadow of a light of a size (LightData::size) from its atlas, where its rays aren't traced (the lights past the
// traced ones, the fragments that don't take the traced shadows, a model without a BVH): percentage closer soft shadows
// (Fernando 2005). the blockers around the point within the widest penumbra it can have (a blocker at its view's near
// plane), each compared with the point's tangent plane where it is (ShadowReceiverGradient), the penumbra their mean
// distance makes (ShadowPenumbraHalfWidth, as the traced shadows' filter has it), and the share of the texels within that
// which see past the point: bilinear comparisons at a Vogel spiral of taps turned per pixel (interleaved gradient
// noise; the blockers' taps aren't, their mean distance being all they give), at most 16 texels out. a light without a
// size, or a penumbra under a texel and a half, takes the 3x3 filter. it costs Sponza's inside and Bistro's street 2.7
// to 2.9 ms a frame more than the 3x3 filter where nothing is traced (19.3 against 16.7 ms; 26 against 23.1), the
// blockers' taps most of it
float ShadowMapSoft(ShadowMapPlace place, LightData light, float3 position, float3 geometryNormal)
{
	float toLightDistance = light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL ? 1e9 : length(light.positionRange.xyz - position);
	float texelSize = ShadowTexelSize(place.view, toLightDistance);
	float planeDistance = ShadowViewDistance(place.view, place.depth);
	float widest = ShadowPenumbraHalfWidth(light, max(planeDistance - place.view.params.z, 0.0), toLightDistance) / texelSize;
	if (light.size <= 0.0 || widest < 1.5)
		return ShadowMapFilter(place.uv, place.depth);

	Texture2D atlas = gTextures[SHADER_TYPES_SHADOW_ATLAS_TEXTURE];
	float2 atlasSize;
	atlas.GetDimensions(atlasSize.x, atlasSize.y);
	float2 texel = 1.0 / atlasSize;
	float2 low = place.view.atlasRect.xy + texel;
	float2 high = place.view.atlasRect.xy + place.view.atlasRect.zw - texel;
	float2 gradient = ShadowReceiverGradient(place, position, geometryNormal, texelSize);
	float slack = abs(dot(abs(gradient), texel)) * 2.0 + 1e-5;
	float turn = InterleavedGradientNoise(float2(gFragmentPixel)) * kTwoPi;

	float searchRadius = min(widest, kShadowSoftMostTexels);
	float blockerSum = 0.0;
	float blockerCount = 0.0;
	for (uint tapIt = 0; tapIt < kShadowSoftTapCount; tapIt++)
	{
		float radius = searchRadius * sqrt((float(tapIt) + 0.5) / float(kShadowSoftTapCount));
		float angle = float(tapIt) * kGoldenAngle;
		float2 uv = clamp(place.uv + radius * float2(cos(angle), sin(angle)) * texel, low, high);
		float stored = atlas.Load(int3(int2(uv * atlasSize), 0)).r;
		float plane = place.depth + dot(gradient, uv - place.uv);
		if (stored > plane + slack)
		{
			blockerSum += max(ShadowViewDistance(place.view, plane) - ShadowViewDistance(place.view, stored), 0.0);
			blockerCount += 1.0;
		}
	}
	// none of the taps blocking within the widest penumbra the point can have: lit; all of them: in the umbra (most of a
	// shadowed interior, where the filter after cost Sponza's inside 4 ms a frame)
	if (blockerCount <= 0.0)
		return 1.0;
	if (blockerCount >= float(kShadowSoftTapCount))
		return 0.0;
	float filterRadius = min(ShadowPenumbraHalfWidth(light, blockerSum / blockerCount, toLightDistance) / texelSize, kShadowSoftMostTexels);
	if (filterRadius < 1.5)
		return ShadowMapFilter(place.uv, place.depth);

	float lit = 0.0;
	for (uint tapIt = 0; tapIt < kShadowSoftTapCount; tapIt++)
	{
		float radius = filterRadius * sqrt((float(tapIt) + 0.5) / float(kShadowSoftTapCount));
		float angle = float(tapIt) * kGoldenAngle + turn;
		float2 uv = clamp(place.uv + radius * float2(cos(angle), sin(angle)) * texel, low, high);
		float2 st = uv * atlasSize - 0.5;
		float2 base = floor(st);
		float2 f = st - base;
		// the four texels around: x (0, 1), y (1, 1), z (1, 0), w (0, 0), each against the plane where it is
		float2 corner = (base + 0.5) * texel - place.uv;
		float4 plane = place.depth + float4(
			dot(gradient, corner + float2(0.0, texel.y)), dot(gradient, corner + texel), dot(gradient, corner + float2(texel.x, 0.0)),
			dot(gradient, corner));
		float4 stored = atlas.GatherRed(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], (base + 1.0) * texel);
		float4 visible = select(stored <= plane + slack, float4(1.0), float4(0.0));
		lit += lerp(lerp(visible.w, visible.z, f.x), lerp(visible.x, visible.y, f.x), f.y);
	}
	return lit / float(kShadowSoftTapCount);
}

// what the transmissive surfaces between a light and a point let through (SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE, at
// the point's place in its shadow view): the 4x4 texels around by a cubic B-spline, each where the point is behind the
// nearest layer it saw (the normal offset of PlaceInShadowMap keeps a layer's own lit surface in front of it), else all
// let through. its texels are the atlas's halved, so its coordinates are the atlas's. bilinear over the 2x2 texels, its
// shadows' edges were steps a texel wide, as long again where they fall across a surface at a slant
//
// with caustics (SHADER_TYPES_SHADOWS_CAUSTICS) its rgb is the light the photons brought to a texel's nearest opaque
// surface instead: a point behind a transmissive surface takes none straight through it, and the point a texel's nearest
// opaque surface (not one well in front of it, a transmissive surface itself) takes the photons'. receives: whether the
// point is an opaque surface's, which the photons land on (a transmissive one's own light is what goes straight through
// what is in front of it: by its depth against the atlas's, the normal offset put a point at a slant to the light 8
// texels in front of the surface the atlas has, which then took none)
float3 ShadowTransmittance(ShadowMapPlace place, bool receives)
{
	Texture2D transmittance = gTextures[SHADER_TYPES_SHADOW_TRANSMITTANCE_TEXTURE];
	float2 size;
	transmittance.GetDimensions(size.x, size.y);
	bool caustics = (gPushConstants.shadows & SHADER_TYPES_SHADOWS_CAUSTICS) != 0u;
	float2 low = place.view.atlasRect.xy * size;
	float2 high = (place.view.atlasRect.xy + place.view.atlasRect.zw) * size - 1.0;
	float2 st = place.uv * size - 0.5;
	float2 base = floor(st);
	float2 f = st - base;
	// the cubic B-spline's weights of the texels at -1, 0, 1 and 2 from base
	float2 inverse = 1.0 - f;
	float2 weights[4] = {
		inverse * inverse * inverse / 6.0, (4.0 - 6.0 * f * f + 3.0 * f * f * f) / 6.0,
		(1.0 + 3.0 * f + 3.0 * f * f - 3.0 * f * f * f) / 6.0, f * f * f / 6.0};
	float3 through = 0.0;
	for (int y = 0; y < 4; y++)
		for (int x = 0; x < 4; x++)
		{
			float4 texel = transmittance.Load(int3(int2(clamp(base + float2(x - 1, y - 1), low, high)), 0));
			bool behind = place.depth < texel.a; // depth reversed: behind is smaller
			float3 value = caustics ? (behind ? 0.0 : 1.0) + (receives ? texel.rgb : 0.0) : (behind ? texel.rgb : float3(1.0));
			through += weights[x].x * weights[y].y * value;
		}
	return through;
}

// how much of a light reaches a point: the traced shadows' where the fragment takes them (filtered over the penumbra's
// width, see ComputeShadowDenoiseY), else its shadow views' (see PlaceInShadowMap, ShadowMapSoft): 1 without any. and
// tinted by what transmissive surfaces let through (ShadowTransmittance), where any are drawn in the views and the
// shadow lets some light through: the tint scales the shadow, so a point in the umbra is spared it, its place in the
// shadow views too where the traced shadow is the fragment's (Bistro by day, a few windows of glass: the sun's tint at
// every pixel cost Main Visibility 0.175 of its 1.41 ms, of which the shadowed pixels' 0.08 to 0.09)
float3 ShadowFactor(uint lightIndex, LightData light, float3 position, float3 geometryNormal, float3 toLight)
{
	if (gPushConstants.shadows == 0u)
		return 1.0;
	bool transmittance = (gPushConstants.shadows & SHADER_TYPES_SHADOWS_TRANSMITTANCE) != 0u;
	int slot = gFragmentShadowMask ? TracedShadowSlot(lightIndex) : -1;
	float shadow = slot >= 0 ? gTextures[SHADER_TYPES_SHADOW_MASK_TEXTURE].Load(int3(int2(gFragmentPixel), 0))[slot] : 1.0;
	if (slot >= 0 && (!transmittance || shadow <= 0.0))
		return shadow;
	ShadowMapPlace place;
	if (PlaceInShadowMap(lightIndex, light, position, geometryNormal, toLight, place) != kShadowMapPlaced)
		return shadow;
	if (slot < 0)
		shadow = ShadowMapSoft(place, light, position, geometryNormal);
	return transmittance && shadow > 0.0 ? shadow * ShadowTransmittance(place, !gShadingTransmissive) : float3(shadow);
}
