// the surface a fragment shades (Surface), and its light: Shade. a part of shaders.slang

implementing speedo;

#include "bindings.h"

// what Shade lights: the Lambertian diffuse color, and the specular's Fresnel at normal incidence (f0) and at grazing
// angles (f90): the metallic-roughness model's mix of a dielectric (f0 from the ior, tinted by KHR_materials_specular's
// color, both scaled by its strength) and a metal (f0 the base color), or a specular-glossiness material's
struct Surface
{
	float3 diffuseColor;
	float3 f0;
	float f90;
	float roughness;
	float occlusion;
	float3 normal;
	// KHR_materials_clearcoat: a dielectric layer (f0 0.04) of a strength, roughness and normal over the rest, which
	// keeps what the layer's fresnel leaves; 0 for none
	float clearcoat;
	float clearcoatRoughness;
	float3 clearcoatNormal;
	// KHR_materials_sheen: its color (black for none) and roughness
	float3 sheenColor;
	float sheenRoughness;
	// KHR_materials_transmission: the light through the dielectric (the scene behind it, by its base color, transmission
	// factor and volume attenuation), which the specular reflection lets through
	float3 transmitted;
	// KHR_materials_anisotropy: the strength (0 for none), and the direction it stretches the specular along (t) and
	// across it (b), unit vectors perpendicular to the normal
	float anisotropy;
	float3 anisotropyT;
	float3 anisotropyB;
	// KHR_materials_iridescence: how much of the specular's fresnel is the thin film's (seen from the view)
	float iridescence;
	float3 iridescenceFresnel;
	// KHR_materials_diffuse_transmission: how much of the diffuse is lit from the back instead (0 for none), and its
	// tint
	float diffuseTransmission;
	float3 diffuseTransmissionColor;
	// KHR_materials_retroreflection: the blend from the specular (and the diffuse it leaves) seen from the view to the
	// same seen from the view mirrored about the normal, which turns the lobe back towards the light (0 for none)
	float retroreflection;
	// the geometry's normal, facing the viewer (for the shadows' normal offset)
	float3 geometryNormal;
	// the sea's: its water's share of the diffuse, lit through the sea's surface whichever way its facet faces
	// (OceanWaterLight), the rest (its foam's) as any diffuse; 0 for none. the mean surface's normal (the planet's, at the
	// sea level), the point's place across the sea (m: its undisplaced one, as OceanPixelAt takes it) and how wide the
	// pixel's footprint is there (m, OceanPixel::wide)
	float sea;
	float3 seaUp;
	float2 seaPlace;
	float seaWide;
	// the sea's foam's: how much of the rest of its diffuse (its foam's) the lights light through the mean surface instead
	// of its facet (OceanFoamLight, kOceanFoamLevel); 0 off the sea
	float seaFoam;
};

// the specular's Fresnel at the cosine of the light's angle from a facet: Schlick's of the surface's f0 and f90. the sea's
// (all of it has Surface::seaFoam) is Fresnel's own of seawater's index, of what its foam leaves of the specular (its
// f90): water's f0 is so low that Schlick's rise toward grazing misses its reflectance by a quarter at 50 degrees from
// the normal, and the sea is mostly the sky's mirror
float3 SpecularFresnel(Surface surface, float cosine)
{
	if (surface.seaFoam > 0.0)
		return surface.f90 * OceanFresnelIn(cosine);
	return FresnelSchlick(surface.f0, surface.f90, cosine);
}

// the base layers' light (the diffuse, and the specular: GGX, height correlated Smith, Schlick; anisotropic if the surface
// is; its multiple scattering given back, SpecularEnergyCompensation; the sea's Beckmann's, by Fresnel's own) from a
// light along toLight, seen from view, per unit of irradiance (times n.l). without sheen, clearcoat or transmission. the
// diffuse color is what the specular above it leaves already (SurfaceUnderSpecular)
float3 BaseLobe(Surface surface, float3 view, float3 toLight, float nDotL)
{
	float3 normal = surface.normal;
	float alpha = max(surface.roughness * surface.roughness, 1e-3);
	float nDotV = max(dot(normal, view), 1e-4);
	float3 halfway = normalize(toLight + view);
	float vDotH = saturate(dot(view, halfway));
	float nDotH = saturate(dot(normal, halfway));
	float3 fresnel = lerp(SpecularFresnel(surface, vDotH), surface.iridescenceFresnel, surface.iridescence);
	// (the sea's water's share lit apart, OceanWaterLight)
	float3 diffuse = (1.0 - surface.diffuseTransmission) * (1.0 - surface.sea) * surface.diffuseColor / kPi;
	float3 specular;
	if (surface.seaFoam > 0.0)
	{
		// the sea's: Beckmann's lobe, its slopes Gaussian as the sea's are, and Smith's height correlated masking of
		// it (OceanLobeDistribution, OceanLobeSeen), in the lobe's frame (stretched along t; any, where it is round)
		float2 alphas = alpha;
		float3 h = float3(sqrt(max(1.0 - nDotH * nDotH, 0.0)), 0.0, nDotH);
		float3 v = float3(sqrt(max(1.0 - nDotV * nDotV, 0.0)), 0.0, nDotV);
		float3 l = float3(sqrt(max(1.0 - nDotL * nDotL, 0.0)), 0.0, nDotL);
		if (surface.anisotropy > 0.0)
		{
			float3 t = surface.anisotropyT;
			float3 b = surface.anisotropyB;
			alphas.x = lerp(alpha, 1.0, surface.anisotropy * surface.anisotropy);
			h = float3(dot(t, halfway), dot(b, halfway), nDotH);
			v = float3(dot(t, view), dot(b, view), nDotV);
			l = float3(dot(t, toLight), dot(b, toLight), nDotL);
		}
		// (the sea's own shadow on its glitter: the eye's share of the facets is the lobe's, since the waves the pixel
		// resolves hide each other from the eye as geometry; nothing hides them from the light, so its share is the
		// whole sea's slopes', OceanData::slopeVariance, about the pixel's normal: a facet of a wave's side away from a
		// low sun is in the next wave's shadow the sooner)
		float2 seen = float2(OceanLobeSeen(alphas, v), OceanLobeSeen(max(alphas, sqrt(2.0 * gOceanData[gPushConstants.frameIndex][0].slopeVariance)), l));
		float both = seen.x > 0.0 && seen.y > 0.0 ? 1.0 / (1.0 / seen.x + 1.0 / seen.y - 1.0) : 0.0;
		specular = fresnel * OceanLobeDistribution(alphas, h) * both / (4.0 * max(nDotL, 1e-4) * nDotV);
	}
	else if (surface.anisotropy > 0.0)
	{
		// stretched along t: its roughness there goes from the surface's toward 1 by the strength squared
		float alphaT = lerp(alpha, 1.0, surface.anisotropy * surface.anisotropy);
		float3 t = surface.anisotropyT;
		float3 b = surface.anisotropyB;
		specular = fresnel * DistributionGgxAnisotropic(nDotH, dot(t, halfway), dot(b, halfway), alphaT, alpha) *
				   VisibilityGgxAnisotropic(nDotL, nDotV, dot(t, view), dot(b, view), dot(t, toLight), dot(b, toLight), alphaT, alpha);
	}
	else
	{
		specular = fresnel * DistributionGgx(nDotH, alpha) * VisibilitySmithGgxCorrelated(nDotL, nDotV, alpha);
	}
	return diffuse + specular * SpecularEnergyCompensation(surface.f0, EnvironmentBrdfTerms(surface.roughness, nDotV));
}

// the facet the eye sees into the sea's water through, on the mean: the pixel's normal leant toward the eye as the lobe's
// facets it sees are (OceanSeenSlope, by the lobe's slopes along the eye's azimuth: Beckmann's alpha is the root of twice
// their variance). from high up the normal itself; along the horizon the eye sees the waves' sides toward it, and through
// them farther along under the surface than through a flat sea
float3 OceanSeenNormal(Surface surface, float3 view)
{
	float nDotV = dot(surface.normal, view);
	float3 flat = view - nDotV * surface.normal;
	float flatLength = length(flat);
	if (flatLength < 1e-4)
		return surface.normal;
	float3 toward = flat / flatLength;
	float alpha = max(surface.roughness * surface.roughness, 1e-3);
	float alphaT = lerp(alpha, 1.0, surface.anisotropy * surface.anisotropy);
	float cosine = dot(toward, surface.anisotropyT);
	float sigma = sqrt(0.5 * lerp(alpha * alpha, alphaT * alphaT, cosine * cosine));
	return normalize(surface.normal + OceanSeenSlope(sigma, max(nDotV, 0.0) / flatLength) * toward);
}

// the least width of the surface a light comes into the water through, as a share of the light's reach in it
// (OceanData::water's a): the light the eye sees comes down to its way from the surface over it, as far along the two
// ways as the reach takes them (twice the mean of that, which grows from none where the eye looks straight down at the
// sun overhead), and under any of the surface the water spreads it about as far
static const float kOceanWaterEntryWide = 0.5;

// the sea's water's light (Surface::sea's share of its diffuse) from a light along toLight, seen from view, per unit of the
// light's irradiance across its way: the light let in through the surface, scattered back up and out toward the eye
// through the facets it sees (OceanSeenNormal, OceanWaterLit). the water is lit as a whole, as Bruneton et al. 2010 light
// it, not through each facet's plane: the waves' sides away from the light keep their color. a light far away (distant:
// the sun's, the moon's) comes in through the sea's surface where the light the eye sees came down, as wide as that
// light is spread and no narrower than the pixel (OceanSmoothAt: its normal there, and the slopes it averages away the
// lobe, by their deviation along the light's azimuth): a rough sea takes in more of a low sun's light than a flat one
// and sends it on flatter, nearer the eye's way, and the water behind a crest that faces the sun glows. a light near
// takes the mean surface, flat
float3 OceanWaterLight(Surface surface, float3 view, float3 toLight, bool distant)
{
	float3 up = surface.seaUp;
	float upDotL = dot(up, toLight);
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	float3 into = up;
	float deviation = 0.0;
	float3 seenNormal = OceanSeenNormal(surface, view);
	if (distant && upDotL > 0.0)
	{
		// (where: from the eye's way under the facet at the mean of how far the light seen comes from along it, back
		// along the light's way to the surface, both as a flat sea bends them)
		const float eta = 1.0 / kOceanWaterIndex;
		float seenUp;
		float3 seen = OceanSeen(seenNormal, up, view, seenUp);
		float underL = sqrt(1.0 - eta * eta * (1.0 - upDotL * upDotL));
		float3 back = eta * toLight + (underL - eta * upDotL) * up;
		float3 along = ocean.water.a / (underL + seenUp) * (seenUp * back - underL * seen);
		along -= dot(along, up) * up;
		float wide = max(max(2.0 * length(along), kOceanWaterEntryWide * ocean.water.a), surface.seaWide);
		OceanSmooth entry = OceanSmoothAt(ocean, surface.seaPlace + along.xz, wide);
		into = entry.normal;
		float3 flat = toLight - dot(into, toLight) * into;
		float2 azimuth = flat.xz / max(length(flat.xz), 1e-6);
		deviation = sqrt(max(entry.covariance.x * azimuth.x * azimuth.x + entry.covariance.y * azimuth.y * azimuth.y + 2.0 * entry.covariance.z * azimuth.x * azimuth.y, 0.0));
	}
	return surface.sea * surface.diffuseColor / kPi * OceanWaterLit(ocean.waterPure.rgb, ocean.waterMany.rgb, seenNormal, into, view, toLight, deviation);
}

// the sea's foam's light from a light along toLight, n.l from its facet, per unit of the light's irradiance across its way:
// what BaseLobe's diffuse times n.l leaves out of it, Surface::seaFoam of it lit by the mean surface's cosine in place of
// the facet's (foam is translucent: the light that enters it anywhere near comes out of every side)
float3 OceanFoamLight(Surface surface, float3 toLight, float nDotL)
{
	return surface.seaFoam * (1.0 - surface.sea) * surface.diffuseColor / kPi * (saturate(dot(surface.seaUp, toLight)) - saturate(nDotL));
}

// how much of what is below a clearcoat layer it reflects instead, seen from view (the spec's approximation, by the
// layer's normal)
float ClearcoatFresnel(Surface surface, float3 view)
{
	return surface.clearcoat * FresnelSchlick(float3(0.04), 1.0, max(dot(surface.clearcoatNormal, view), 1e-4)).r;
}

// the specular's share of the environment's light, seen from view: the split sum's terms (n.v of the surface's normal),
// the iridescent film's Fresnel mixed in. the sea's is its lobe's own integral of Fresnel's (the table's third channel,
// as SpecularFresnel has it a facet), of what its foam leaves of the specular
float3 EnvironmentSpecular(Surface surface, float3 view)
{
	float nDotV = max(dot(surface.normal, view), 1e-4);
	if (surface.seaFoam > 0.0)
	{
		float3 texel = EnvironmentBrdfTexel(surface.roughness, nDotV).rgb;
		return surface.f90 * texel.z * SpecularEnergyCompensation(surface.f0, texel.xy);
	}
	return lerp(EnvironmentBrdf(surface.f0, surface.f90, surface.roughness, nDotV), surface.iridescenceFresnel, surface.iridescence);
}

// the diffuse under the specular takes what the specular doesn't reflect of the light, seen from view (specular: its
// share, EnvironmentSpecular's), whatever the light: Cycles' Principled BSDF's layering, energy conserving, of the glTF
// research set's references. by the Fresnel toward each punctual light alone, and whole under the indirect light and the
// emitters' (the glTF spec's mix), with the specular's share on top: a wall of base color 0.5 under the default specular,
// roughness 0.5, seen head on, reflected 0.537 of the indirect light, 0.518 so, and the light it passed on
// (GiReflectance) was another again. for a surface without a specular (KHR_materials_specular's 0: the research set's
// diffuse), all of it
void SurfaceUnderSpecular(inout Surface surface, float3 specular)
{
	surface.diffuseColor *= 1.0 - specular;
	surface.diffuseTransmissionColor *= 1.0 - specular;
}

// the normal the environment is reflected about, seen from view: anisotropy bends it toward the direction across the
// stretch (as the Khronos sample viewer). the sea's lobe is its slopes' (OceanLobe), so its normal leans as the facets the
// eye sees do on the mean (OceanSeenSlope), by the slopes its stretch adds along it: by how wide the lobe is there, not by
// its strength alone, which is whole for a mirror stretched to a hair (the sample viewer's bend took a calm sea's reflection's
// normal a third of the way toward the eye for a lobe a hundredth wide, and turned with its direction texel by texel)
float3 ReflectionNormal(Surface surface, float3 view)
{
	if (surface.anisotropy <= 0.0)
		return surface.normal;
	if (surface.sea > 0.0)
	{
		float alpha = max(surface.roughness * surface.roughness, 1e-3);
		float alphaT = lerp(alpha, 1.0, surface.anisotropy * surface.anisotropy);
		float sigma = sqrt(0.5 * max(alphaT * alphaT - alpha * alpha, 0.0));
		float along = dot(surface.anisotropyT, view);
		if (sigma * abs(along) < 1e-6)
			return surface.normal;
		float lean = OceanSeenSlope(sigma, max(dot(surface.normal, view), 0.0) / abs(along));
		return normalize(surface.normal + sign(along) * lean * surface.anisotropyT);
	}
	float3 anisotropicTangent = cross(surface.anisotropyB, view);
	float3 anisotropicNormal = cross(anisotropicTangent, surface.anisotropyB);
	float bend = 1.0 - surface.anisotropy * (1.0 - surface.roughness);
	return normalize(lerp(anisotropicNormal, surface.normal, bend * bend * bend * bend));
}

// the clearcoat's reflection along its dominant direction, seen from view, and its specular's share of the light along it
// (strength: by the layer's strength and the occlusion)
float3 ClearcoatReflected(Surface surface, float3 view, out float strength)
{
	float coatNDotV = max(dot(surface.clearcoatNormal, view), 1e-4);
	strength = surface.occlusion * surface.clearcoat * EnvironmentBrdf(float3(0.04), 1.0, surface.clearcoatRoughness, coatNDotV).g;
	return DominantDirection(surface.clearcoatNormal, reflect(-view, surface.clearcoatNormal), surface.clearcoatRoughness);
}

// what the probes and the environment predict a reflection of a roughness sees along direction from position (as Shade's
// environmentRadiance along the base's dominant direction): the environment's, through the fog toward the sky, and where
// the indirect lighting covers the point (indirect.x >= 0), as much of it as that sees (seen), and as the surface gets
// rough, the indirect light's own around the direction (the lookup's faces as far as it is trusted, the near field's
// diffuse light beyond), but where the point sees all of the environment (whole, see ReflectionIndirectShare)
float3 ReflectionPredicted(
	EnvironmentData environment, AerialPerspectiveData aerial, float3 position, float3 direction, float roughness, GiSample gi,
	float3 indirect, float seen, float giTrust, float whole)
{
	return ReflectionPredictedFrom(
		ReflectionPredictedEnvironment(environment, aerial, position, direction, roughness),
		ReflectionPredictedIndirect(gi, indirect, seen, giTrust, ReflectionIndirectShare(roughness, whole), direction));
}

// its parts: the environment's through the fog (under the sea the water's in its place, where water), what a glossy ray's
// prediction needs of the shading's lookup (its light around the direction by its share, and in a the environment's
// share, by how much of it the point sees: -1 where the lookup doesn't cover the point, all of the environment's), and
// the two put together. apart, so that the shading records the lookup's
// part alone and the Reflection Trace pass adds the environment's for the pixels it traces (see ComputeReflectionTrace):
// the shading's took Bistro's Main Visibility from 1.42 to 1.69 ms at 2560x1440, at every pixel with a glossy share,
// where the pass traces one in each stride's square
float3 ReflectionPredictedEnvironment(
	EnvironmentData environment, AerialPerspectiveData aerial, float3 position, float3 direction, float roughness, bool water = true)
{
	float3 predicted = EnvironmentRadiance(environment, direction, roughness);
	float3 fogLight;
	float3 fogTransmittance;
	FogToSkyFrom(aerial, direction, position, roughness, fogLight, fogTransmittance);
	predicted = predicted * fogTransmittance + fogLight;
	float3 under;
	if (water && EnvironmentUnderWater(environment, position, direction, under))
		predicted = under;
	return predicted;
}

float4 ReflectionPredictedIndirect(GiSample gi, float3 indirect, float seen, float giTrust, float share, float3 direction)
{
	return indirect.x >= 0.0 ? float4(lerp(indirect, GiEvaluate(gi, direction), giTrust) * share, seen * (1.0 - share))
							 : float4(0.0, 0.0, 0.0, -1.0);
}

float3 ReflectionPredictedFrom(float3 environmentPart, float4 indirectPart)
{
	return indirectPart.a >= 0.0 ? environmentPart * indirectPart.a + indirectPart.rgb : environmentPart;
}

// how much of a specular's light is the indirect lighting's own rather than the environment's by what the point sees of
// it: more the rougher, but none where the point sees all of the environment (whole, EnvironmentSeenWhole). by the
// roughness alone the open ground around a model took its diffuse light for its specular up to where the clips end, and
// the environment's past it: the sky's glare about the sun cut off there, in the flickering blocks of the near field's
// stride (faded by how much the clips hold the point instead, a soft edge around the model)
float ReflectionIndirectShare(float roughness, float whole)
{
	return smoothstep(0.2, 0.9, roughness) * (1.0 - whole);
}

// whether a point sees all of the environment, by its indirect light (indirect) being the environment's irradiance there:
// 1 where they agree in every channel, 0 from kEnvironmentWholeStopCount apart in any, darker or brighter. what the
// scene bounces is of another brightness and color than the sky's light, as much of it as there may be: the sky's glare
// stays out of a bright room
static const float kEnvironmentWholeStopCount = 0.5;

float EnvironmentSeenWhole(float3 indirect, float3 irradiance)
{
	float3 stops = abs(log2(max(indirect, 1e-6) / max(irradiance, 1e-6)));
	return 1.0 - smoothstep(0.0, kEnvironmentWholeStopCount, max(stops.r, max(stops.g, stops.b)));
}

// the sharp reflections a fragment traces (see Shade, TracedFragmentRays): the base's and the clearcoat's, along their
// dominant directions, each by its share of the light it stands in for (0: not traced; none in compute, whose glossy
// reflections the Reflection Trace pass traces)
void SharpReflections(Surface surface, float3 view, out float3 base, out float baseShare, out float3 coat, out float coatShare)
{
	float3 reflectionNormal = ReflectionNormal(surface, view);
	base = DominantDirection(reflectionNormal, reflect(-view, reflectionNormal), surface.roughness);
	float coatStrength;
	coat = ClearcoatReflected(surface, view, coatStrength);
	bool traced = TracedReflectionsOn() && !TracedGlossyHere() && (gPushConstants.traced & SHADER_TYPES_TRACED_FRAGMENT_REFLECTIONS) != 0u;
	baseShare = traced ? TracedShare(surface.roughness, Luminance(EnvironmentSpecular(surface, view)) * surface.occlusion) : 0.0;
	coatShare = traced && surface.clearcoat > 0.0 ? TracedShare(surface.clearcoatRoughness, coatStrength) : 0.0;
}

// the light of what Shade shades that the Ocean Light volume's own light scales (the lights' attenuations' unfocused
// part, see LightWater: a light's is the rest plus that times the volume's focusing at the point), and what the focusing
// adds to it over its mean over the waves' time (that times the swing): the part of the light that changes with the waves
// from frame to frame, which temporal upscaling takes out of the frame and puts back at the output's size (see MainColor,
// OceanBeamApart)
static float3 gShadingBeam = 0.0;
static float3 gShadingFocused = 0.0;
// and the shaded surface's geometry normal across the sea, which moves the volume's lookup off a wall (see OceanLightFocusing)
static float2 gShadingAway = 0.0;

// the light a surface reflects towards view: from gLights, and the environment (by occlusion). linear, before exposure.
// tracedBase, tracedCoat: a fragment's sharp reflections, traced (TracedFragmentRays, where SharpReflections says: rgb,
// and in a 1 where what they met is known)
float3 Shade(Surface surface, float3 view, float3 position, float4 tracedBase, float4 tracedCoat)
{
	float3 normal = surface.normal;
	float roughness = surface.roughness;
	float alpha = max(roughness * roughness, 1e-3);
	float nDotV = max(dot(normal, view), 1e-4);

	float3 environmentSpecular = EnvironmentSpecular(surface, view);
	SurfaceUnderSpecular(surface, environmentSpecular);
	EnvironmentData environment = gEnvironment[0];
	float3 reflectionNormal = ReflectionNormal(surface, view);
	float3 reflected = DominantDirection(reflectionNormal, reflect(-view, reflectionNormal), roughness);
	// KHR_materials_retroreflection: the view mirrored about the normal, whose reflection is the view itself, so the
	// retroreflective lobe sees the environment behind the viewer (the split sum's terms are the same: n.v is)
	float3 retroView = 2.0 * nDotV * normal - view;
	float3 environmentRadiance = EnvironmentRadiance(environment, reflected, roughness);
	if (surface.retroreflection > 0.0)
		environmentRadiance = lerp(
			environmentRadiance,
			EnvironmentRadiance(environment, DominantDirection(reflectionNormal, view, roughness), roughness),
			surface.retroreflection);
	// through the fog near the ground toward the sky along the reflection (FogToSkyFrom: the sky has the rest of the air)
	AerialPerspectiveData aerial = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	{
		float3 fogLight;
		float3 fogTransmittance;
		FogToSkyFrom(aerial, reflected, position, roughness, fogLight, fogTransmittance);
		environmentRadiance = environmentRadiance * fogTransmittance + fogLight;
	}
	// (under the sea, the water's environment in the sky's place: EnvironmentUnderWater)
	{
		float3 water;
		if (EnvironmentUnderWater(environment, position, reflected, water))
			environmentRadiance = water;
	}
	// KHR_materials_diffuse_transmission: that much of the diffuse is lit from the back instead, tinted by the
	// transmission color alone (the spec's diffuse_btdf(diffuseTransmissionColor): not the base color)
	// the indirect lighting's (see GiIrradiance), where its probes cover the point: the environment occluded, and the light
	// the scene bounces. else the environment's
	uint debugView = DebugView();
	if (DebugViewGi(debugView) != 0u)
	{
		float3 debug = GiIrradiance(position, normal, GiDebug(), view);
		return debug.x >= 0.0 ? debug : float3(1.0, 0.0, 1.0);
	}
	// what the near field's rays gathered at the pixel (the main pass's opaque fragments, see GiNearIrradiance), which
	// stands in for the lookup's second try where the first sees no probe
	float4 near = GiNearAtFragment();
	// (the path traced reference, SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE: the mean of its frames' samples there, which
	// GI Near Temporal keeps in the near field's place while the view shows, see GiNearPath)
	if (debugView == SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE)
		return near.a > 0.0 ? near.rgb / near.a : float3(1.0, 0.0, 1.0);
	// the final gather (GiData::nearGather): what the pixel's rays gathered, as far as they go, is its indirect light
	// whole, and the volumes are not looked up at all (their light reaches it through what the rays met, GiHitLitAt): no
	// voxel around the point is read, so none of the rules about which of them a point may take light from apply (the
	// lookups' sides, their masks, the GI Sides pass). the rough specular takes the same light (the trust 0)
	// of the rays whose hits are known (near.a: their share, GiNearTrace): their light alone wherever a tenth of them are,
	// and the lookup's only where next to none is (a point inside something, whose rays meet backs). the lookup has no
	// sides here (GI Sides doesn't run), so it takes the light of what its point doesn't see: blended in from three
	// quarters known down, it lit a patch on the beam under a ceiling lamp of the glTF research set's classroom (the
	// user's report, 2026-11-28), where most rays met the lamp's thin metal, which no voxel stood for (known since)
	bool gather = near.a >= 0.0 && gGi[gPushConstants.frameIndex][0].nearGather != 0u;
	float gatherShare = gather ? smoothstep(0.02, kGiNearGatheredShare, near.a) : 0.0;
	bool gathered = gatherShare >= 1.0;
	bool giMoving = false;
	GiSample gi = (GiSample)0;
	gi.inside = true;
	gi.held = 1.0;
	if (!gathered)
		gi = GiSampleSurface(position, normal, view, GiSeenFragment(), near.a < 0.0 || gather, giMoving);
	// (the lookup only as far as it holds anything: where it sees no probe the rays' light stands whole, however few
	// are known, rather than fade to none)
	float giTrust = gather ? (gi.valid ? 1.0 - gatherShare : 0.0) : (near.a >= 0.0 ? GiLookupTrust(gi, giMoving) : 1.0);
	// where a clip holds the point but no probe is seen around it, none of its light: the environment's there (the sky
	// unoccluded) shone into dark interiors along their edges
	float3 indirect = gi.valid ? GiEvaluate(gi, normal) : (gi.inside ? 0.0 : -1.0);
	// and the environment's as the clips let go of the point (the last one's margin: the ground plane past the model, where
	// the light changed from the clips' to the environment's at once, a seam around the model)
	if (gi.inside && gi.held < 1.0)
		indirect = lerp(EnvironmentIrradiance(environment, normal, position.y), indirect, gi.held);
	if (gather)
	{
		uint show = gGi[gPushConstants.frameIndex][0].nearShow;
		float3 light = near.rgb / max(near.a, 1e-3);
		// and the environment's as the clips let go of the point, as the lookup's (gi.held): the rays start only where a
		// clip holds the point (GiNearVoxelSize), so past the last clip the environment's took over at once, the ground
		// plane's patch under the model lit apart from its rings beyond, its edge in the blocks of the rays' stride and as
		// wide as their filter (ScatteringSkull's halo, wider while moving: the user's report, 2026-11-29)
		if (show == 0u)
			light = lerp(EnvironmentIrradiance(environment, normal, position.y), light, gathered ? GiHeld(position) : gi.held);
		// (SPEEDO_GI_NEAR_SHOW: 1 the rays' light alone, 2 the share of them that is known)
		if (show == 2u)
			indirect = float3(pow(saturate(near.a), 2.2));
		else
			indirect = show == 1u || !gi.valid ? light : lerp(indirect, light, gatherShare);
	}
	else
	{
		indirect = GiNearIrradiance(near, indirect, giTrust);
	}
	// the emissive surfaces' light (the main pass's opaque fragments, see EmitterIrradiance): what a white surface reflects
	// of it, -1 where it isn't gathered
	float3 emitted = EmitterIrradiance();
	if (debugView == SHADER_TYPES_DEBUG_VIEW_EMITTERS || debugView == SHADER_TYPES_DEBUG_VIEW_EMITTERS_RAW || debugView == SHADER_TYPES_DEBUG_VIEW_EMITTERS_REFERENCE)
		return emitted.x >= 0.0 ? emitted : float3(1.0, 0.0, 1.0);
	// the debug views of the ambient light: a white surface's diffuse, whatever lights it (the indirect lighting where
	// it covers the point, else the environment)
	if (debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT_DIFFUSE)
		return indirect.x >= 0.0 ? indirect : EnvironmentIrradiance(environment, normal, position.y);
	// and the specular: the environment as much as the indirect light sees of it (its share of the environment's
	// irradiance, which is all of it unoccluded), and, as the surface gets rough, the indirect light's radiance around the
	// reflection (its harmonics along it: a cosine lobe, as wide as the roughest): glossy reflections of the scene, without
	// the sky reflected inside a building
	float seen = 1.0;
	float whole = 1.0;
	if (indirect.x >= 0.0)
	{
		float3 irradiance = EnvironmentIrradiance(environment, normal, position.y);
		seen = saturate(Luminance(indirect) / max(Luminance(irradiance), 1e-4));
		whole = EnvironmentSeenWhole(indirect, irradiance);
		// the lookup's faces as far as it is trusted, the near field's diffuse light beyond
		environmentRadiance = ReflectionPredictedFrom(
			environmentRadiance, ReflectionPredictedIndirect(gi, indirect, seen, giTrust, ReflectionIndirectShare(roughness, whole), reflected));
	}
	// with the traced reflections (View > Rendering Features > Ray Traced Reflections): what the reflection meets, traced, where the
	// specular takes enough of it to show. the visibility buffer's (compute): glossy, a ray of the lobe whose sample the
	// Reflection passes filter and add to the main color by the weight stored here, its share left out of this
	// (TracedGlossyDirection: the Reflection Trace pass traces it); only in the views that show the reflection. the sample is stored as a share of what the
	// probes and the environment give along the ray (as environmentRadiance along the reflection, above), and the weight
	// takes this pixel's environmentRadiance: where the ray sees what they predict (the sky) the share is 1 and the pixel is
	// shaded as untraced, its normal map's detail and all, and what the ray met that they don't predict (a surface, a
	// shadow) comes in at the scale the filter keeps, without noise where it doesn't (a ratio estimator, as Heitz et al.'s
	// for shadows). the radiance itself was filtered and taken by every pixel alike: ChronographWatch's carbon fiber, a
	// gold metal of roughness 0.4 under a fine normal map, came out a blur of blotches where its rays met the strap, its
	// fibers gone, and its frames changed 0.258 of 255 at the user's pose, 0.021 untraced. a fragment's: sharp, traced
	// before (tracedBase)
	float tracedShare = 0.0;
	// and the clearcoat's share its glossy ray traces, where the coat takes the pixel's (0 else; see below)
	float coatGlossyShare = 0.0;
	if (TracedReflectionsOn())
	{
		float strength = Luminance(environmentSpecular) * surface.occlusion;
		if (TracedGlossyHere())
		{
			bool shown = debugView == SHADER_TYPES_DEBUG_VIEW_NONE || debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT || debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT_SPECULAR ||
						 debugView == SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS;
			tracedShare = shown ? TracedGlossyShare(roughness, strength) : 0.0;
			// a pixel traces one glossy ray: the clearcoat's where the coat is rougher than a sharp ray stands for (all of it
			// traced sharp below kTracedRoughnessFull) and its traced light outweighs the base's, sampled from the coat's lobe
			// about its own normal (in the views that show the coat's light), the base's untraced then. the coat's was traced
			// as a fragment's, sharp along its dominant direction (TracedCoatRecord, which stays where the base takes the ray):
			// bathroom2's wooden floor, a coat of roughness 0.32 (GGX alpha 0.1, from pbrt's coateddiffuse) over a base without
			// specular, reflected the emissive window as sharp as a mirror, at a quarter of the coat's light. a smooth coat's
			// sharp ray is its reflection: given the glossy ray where its Fresnel outweighed the base's toward the rim,
			// ClearCoatCarPaint's (roughness 0, over metallic flakes of roughness 0.4) left the flakes' reflection of the
			// ground untraced there, and the sphere's lower half darker
			float coatStrength = 0.0;
			float3 coatReflected = 0.0;
			if (surface.clearcoat > 0.0)
				coatReflected = ClearcoatReflected(surface, view, coatStrength);
			bool coatShown = debugView == SHADER_TYPES_DEBUG_VIEW_NONE || debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT || debugView == SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS;
			float coatShare = coatShown && surface.clearcoat > 0.0 ? TracedGlossyShare(surface.clearcoatRoughness, coatStrength) : 0.0;
			// (on a ray budget, ReflectionStride, a smooth coat takes the pixel's ray too where it outweighs the base: its
			// own sharp ray, whose light goes straight to the main color every pixel, isn't recorded then, see below, and
			// through the Reflection passes a mirror's ray sharpens over the frames)
			bool coat = (surface.clearcoatRoughness > kTracedRoughnessFull || ReflectionStride() > 1u) && coatShare * coatStrength > tracedShare * strength;
			float share = coat ? coatShare : tracedShare;
			if (share > 0.0)
			{
				// the ray, which the Reflection Trace pass traces (ComputeReflectionTrace), and what is predicted along it
				float glossyRoughness = coat ? surface.clearcoatRoughness : roughness;
				float3 glossyNormal = coat ? surface.clearcoatNormal : normal;
				float3 direction = TracedGlossyDirection(surface.geometryNormal, glossyNormal, view, glossyRoughness, gFragmentPixel);
				// (its environment's part the pass adds, see ReflectionPredictedEnvironment)
				float4 expected = ReflectionPredictedIndirect(gi, indirect, seen, giTrust, ReflectionIndirectShare(glossyRoughness, whole), direction);
				// and what is predicted along the pixel's own reflection (the base's: environmentRadiance), by the specular's
				// share of it (the coat's: its strength)
				float3 own = coat ? ReflectionPredicted(environment, aerial, position, coatReflected, glossyRoughness, gi, indirect, seen, giTrust, whole)
								  : environmentRadiance;
				float3 specular = coat ? float3(coatStrength) : surface.occlusion * environmentSpecular;
				float least = kReflectionPredictionLeast / max(gViewData[gPushConstants.frameIndex][gShadingViewId].exposure, 1e-6);
				float3 weight = (debugView == SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS ? float3(share) : specular * share) * (own + least);
				TracedReflectionRecord(
					gFragmentPixel, direction, glossyNormal, expected,
					float4(weight, ReflectionPackRoughness(glossyRoughness, dot(glossyNormal, surface.geometryNormal) < 0.995)));
				if (coat)
				{
					coatGlossyShare = coatShare;
					tracedShare = 0.0;
				}
				else
				{
					environmentRadiance *= 1.0 - tracedShare;
				}
			}
		}
		else
		{
			tracedShare = TracedShare(roughness, strength);
			if (tracedBase.a > 0.0)
				environmentRadiance = lerp(environmentRadiance, tracedBase.rgb, tracedShare);
			else
				tracedShare = 0.0;
		}
	}
	if (debugView == SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS)
		return tracedShare > 0.0 || coatGlossyShare > 0.0 ? (TracedGlossyHere() ? float3(0.0) : environmentRadiance) : float3(1.0, 0.0, 1.0);
	if (debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT_SPECULAR)
		return surface.occlusion * environmentSpecular * environmentRadiance;
	float3 diffuseEnvironment = surface.diffuseColor * (indirect.x >= 0.0 ? indirect : EnvironmentIrradiance(environment, normal, position.y));
	// (the sea's water, its share of the diffuse: its light under the sky by the eye's angle, through the facets it sees,
	// in place of its color straight down, as the lights' by their angles, OceanWaterLight)
	if (surface.sea > 0.0)
	{
		OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
		diffuseEnvironment *= 1.0 - surface.sea + surface.sea * OceanWaterSky(ocean.waterPure.rgb, ocean.waterMany.rgb, OceanSeenNormal(surface, view), surface.seaUp, view);
	}
	if (surface.diffuseTransmission > 0.0)
	{
		// (without the debug views, which returned above: asked for with them, the kernel held their traced ones a second
		// time, the reference view's rays and the probes' state's, 4 more copies of the BVHs' traversal)
		float3 behind = GiIrradiance(position, -normal, 0u);
		diffuseEnvironment = lerp(
			diffuseEnvironment,
			surface.diffuseTransmissionColor * (behind.x >= 0.0 ? behind : EnvironmentIrradiance(environment, -normal, position.y)),
			surface.diffuseTransmission);
	}
	float3 result = surface.occlusion * (diffuseEnvironment +
										 environmentSpecular * environmentRadiance);
	result += surface.transmitted * (1.0 - environmentSpecular);

	// the sheen over that, which takes its albedo of it, lit by the environment prefiltered for its lobe
	float sheenMax = max(surface.sheenColor.r, max(surface.sheenColor.g, surface.sheenColor.b));
	float sheenAlbedoView = SheenAlbedo(nDotV, surface.sheenRoughness);
	if (sheenMax > 0.0)
		result = result * (1.0 - sheenMax * sheenAlbedoView) +
				 surface.occlusion * surface.sheenColor * sheenAlbedoView *
					 EnvironmentSheenRadiance(environment, reflect(-view, normal), surface.sheenRoughness);

	// and the clearcoat over all of it
	float coatFresnel = ClearcoatFresnel(surface, view);
	float coatNDotV = max(dot(surface.clearcoatNormal, view), 1e-4);
	float coatAlpha = max(surface.clearcoatRoughness * surface.clearcoatRoughness, 1e-3);
	// (the layer's multiple scattering given back, as the base's: see BaseLobe)
	float coatCompensation = surface.clearcoat > 0.0 ? SpecularEnergyCompensation(float3(0.04), EnvironmentBrdfTerms(surface.clearcoatRoughness, coatNDotV)).r : 1.0;
	if (surface.clearcoat > 0.0)
	{
		float coatStrength;
		float3 coatReflected = ClearcoatReflected(surface, view, coatStrength);
		float3 coatRadiance = EnvironmentRadiance(environment, coatReflected, surface.clearcoatRoughness);
		// traced as the base's reflection is (a car's paint: a smooth coat over a rougher base)
		float coatTraced = TracedReflectionsOn() ? TracedShare(surface.clearcoatRoughness, coatStrength) : 0.0;
		if (TracedGlossyHere())
		{
			// the visibility buffer's: where the coat took the pixel's glossy ray (above), its share left out of this, which
			// the Reflection passes add; else its sharp ray, recorded, and the Reflection Trace pass adds the difference the
			// trace makes to the main color (ComputeReflectionTrace), in the views whose result has the coat's light
			if (coatGlossyShare > 0.0)
				coatRadiance *= 1.0 - coatGlossyShare;
			// (not on a ray budget, ReflectionStride: its light goes straight to the main color, every pixel's own)
			else if (coatTraced > 0.0 && ReflectionStride() == 1u && (debugView == SHADER_TYPES_DEBUG_VIEW_NONE || debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT))
				TracedCoatRecord(gFragmentPixel, coatReflected, surface.clearcoatRoughness, coatTraced * coatStrength);
		}
		else if (tracedCoat.a > 0.0)
		{
			coatRadiance = lerp(coatRadiance, tracedCoat.rgb, coatTraced);
		}
		result = result * (1.0 - coatFresnel) +
				 surface.occlusion * surface.clearcoat * EnvironmentBrdf(float3(0.04), 1.0, surface.clearcoatRoughness, coatNDotV) *
					 coatRadiance;
	}
	if (debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT)
		return result;
	if (debugView == SHADER_TYPES_DEBUG_VIEW_DIRECT)
		result = 0.0;
	// the emitters' light on the diffuse, as the indirect light's; and on the specular where the glossy rays don't take
	// it (their untraced share, and all of it past kTracedGlossyRoughnessEnd: see EmitterSpecular), over frames
	// (EmitterSpecularOverFrames)
	{
		float untraced = TracedGlossyHere() ? 1.0 - tracedShare : 1.0 - TracedGlossyShare(roughness, 1.0);
		bool highlights = emitted.x >= 0.0 && untraced > 0.0 && coatGlossyShare <= 0.0;
		float3 specular = EmitterSpecularOverFrames(highlights ? EmitterSpecular(surface, view, position) : float3(0.0), highlights);
		if (emitted.x >= 0.0)
			result += surface.diffuseColor * emitted;
		if (highlights)
			result += untraced * specular;
	}

	uint clusterFirst;
	uint clusterCount;
	bool clustered = ClusterLights(position, clusterFirst, clusterCount);
	// the debug view of the lights looped over: a heat map of their count, by its log (1 a dark blue, 15 cyan to green,
	// 255 and more red)
	if (debugView == SHADER_TYPES_DEBUG_VIEW_LIGHT_COUNT)
		return clusterCount == 0u ? float3(0.0) : DebugHeat(log2(1.0 + float(clusterCount)) / 8.0);
	// the debug view of the shadows: of the direct light that would reach the point unshadowed (each light's luminance,
	// falloff and n.l), the share that does
	if (debugView == SHADER_TYPES_DEBUG_VIEW_SHADOWS)
	{
		float reaching = 0.0;
		float unshadowed = 0.0;
		for (uint clusterIt = 0; clusterIt < clusterCount; clusterIt++)
		{
			uint lightIt = clustered ? gClusterLights[gPushConstants.frameIndex][clusterFirst + clusterIt] : clusterIt;
			LightData light = gLights[lightIt];
			float3 toLight;
			float weight = LightFalloff(light, position, toLight) * saturate(dot(normal, toLight)) *
						   Luminance(light.intensity.rgb);
			if (weight <= 0.0)
				continue;
			unshadowed += weight;
			reaching += weight * Luminance(ShadowFactor(lightIt, light, position, surface.geometryNormal, toLight));
		}
		// no light faces the point: a dark blue, apart from shadowed black
		return unshadowed > 0.0 ? pow(reaching / unshadowed, 2.2) : float3(0.0, 0.0, 0.05);
	}
	gShadingAway = surface.geometryNormal.xz;
	for (uint clusterIt = 0; clusterIt < clusterCount; clusterIt++)
	{
		uint lightIt = clustered ? gClusterLights[gPushConstants.frameIndex][clusterFirst + clusterIt] : clusterIt;
		if (LightOutOfRange(lightIt, position))
			continue;
		LightData light = gLights[lightIt];
		float3 toLight;
		// (under the sea: what it lets through, the light bent; the sea's own surface, its foam too, is lit as it is above
		// it: its troughs are under its mean level)
		// (and the part of it the Ocean Light volume's own light scales, see gShadingBeam)
		float3 unfocused = 0.0;
		float swing = 0.0;
		float3 attenuation = surface.sea > 0.0 || surface.seaFoam > 0.0 ? LightAttenuation(lightIt, light, position, surface.geometryNormal, toLight)
																		  : LightAttenuationWater(lightIt, light, position, surface.geometryNormal, toLight, unfocused, swing);
		// and the light the sea's surface reflects up to the point, over the water (LightMirror): a second way in, from under
		// the mean level (not to the sea's own surface or its foam; none where the pipeline is specialized without it)
		float3 toMirror = 0.0;
		float3 mirroredUnfocused = 0.0;
		float mirroredSwing = 0.0;
		float3 mirrored = surface.sea > 0.0 || surface.seaFoam > 0.0 ? float3(0.0)
																	 : LightMirror(lightIt, light, position, surface.geometryNormal, toMirror, mirroredUnfocused, mirroredSwing);
		uint wayCount = Skipped(SHADER_TYPES_LAYERS_OCEAN | SHADER_TYPES_LAYERS_OCEAN_MIRROR) ? 1u : 2u;
		for (uint wayIt = 0u; wayIt < wayCount; wayIt++)
		{
			if (wayIt == 1u)
			{
				attenuation = mirrored;
				toLight = toMirror;
				unfocused = mirroredUnfocused;
				swing = mirroredSwing;
			}
			if (all(attenuation <= 0.0))
				continue;

			float3 halfway = normalize(toLight + view);
			float vDotH = saturate(dot(view, halfway));
			float3 lit = 0.0;
			float nDotL = dot(normal, toLight);
			if (nDotL > 0.0)
			{
				float nDotH = saturate(dot(normal, halfway));
				lit = BaseLobe(surface, view, toLight, nDotL);
				// KHR_materials_retroreflection (the minimal retroreflective microfacet model): the same lobe seen from the
				// view mirrored about the normal, which peaks where the light is the viewer
				if (surface.retroreflection > 0.0)
					lit = lerp(lit, BaseLobe(surface, retroView, toLight, nDotL), surface.retroreflection);
				lit *= nDotL;
				if (sheenMax > 0.0)
				{
					float scaling = min(1.0 - sheenMax * sheenAlbedoView, 1.0 - sheenMax * SheenAlbedo(nDotL, surface.sheenRoughness));
					lit = lit * scaling + surface.sheenColor * DistributionCharlie(nDotH, surface.sheenRoughness) *
											  VisibilitySheen(nDotL, nDotV, surface.sheenRoughness) * nDotL;
				}
			}
			// the sea's water: lit through the sea's surface, whichever way its facet faces
			if (surface.sea > 0.0)
				lit += OceanWaterLight(surface, view, toLight, light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL);
			// and its foam, mostly so too
			if (surface.seaFoam > 0.0)
				lit += OceanFoamLight(surface, toLight, nDotL);
			// KHR_materials_diffuse_transmission: lights behind the surface shine through its diffuse
			if (surface.diffuseTransmission > 0.0 && nDotL < 0.0)
				lit += surface.diffuseTransmission * surface.diffuseTransmissionColor / kPi * -nDotL;
			float coatNDotL = dot(surface.clearcoatNormal, toLight);
			if (surface.clearcoat > 0.0)
			{
				lit *= 1.0 - coatFresnel;
				if (coatNDotL > 0.0)
					lit += surface.clearcoat * coatCompensation * FresnelSchlick(float3(0.04), 1.0, vDotH) *
						   DistributionGgx(saturate(dot(surface.clearcoatNormal, halfway)), coatAlpha) *
						   VisibilitySmithGgxCorrelated(coatNDotL, coatNDotV, coatAlpha) * coatNDotL;
			}
			result += lit * light.intensity.rgb * attenuation;
			float3 beam = lit * light.intensity.rgb * unfocused;
			gShadingBeam += beam;
			gShadingFocused += beam * swing;
		}
	}

	return result;
}

// the sky along direction from position on the sea's surface, as a roughness sees it, through the fog toward it (as
// ReflectionPredicted's, without the water's environment, which a point on the surface is at the edge of)
float3 SeaBelowSky(EnvironmentData environment, AerialPerspectiveData aerial, float3 position, float3 direction, float roughness)
{
	return ReflectionPredictedEnvironment(environment, aerial, position, direction, roughness, false);
}

// a direction in the sea's lobe's frame about z (its normal on either side: x along its stretch, Surface::anisotropyT; any
// way where it is round), for OceanLobeDistribution and OceanLobeSeen
float3 SeaBelowLocal(Surface surface, float3 z, float3 direction)
{
	float along = dot(z, direction);
	if (surface.anisotropy > 0.0)
		return float3(dot(surface.anisotropyT, direction), dot(surface.anisotropyB, direction), along);
	return float3(sqrt(max(1.0 - along * along, 0.0)), 0.0, along);
}

// the sea's surface seen from under the water (a back face of the sea, surface.normal toward the eye under it; foam: the
// share of it foam covers): a dielectric's boundary from its denser side, Fresnel's own out of seawater into the air at each
// facet of the sea's lobe. what the lobe reflects of a uniform environment (the table's fourth channel: all of it past the
// critical angle, 48 degrees from the normal) is the water's environment under the surface (OceanEnvironmentAt), the rest
// goes through to the sky: Snell's window, the sky squeezed into the cone within the critical angle, its radiance n^2 the
// air's (the same light in a solid angle n^2 smaller), blurred by the lobe as refraction spreads it: a facet's tilt turns
// the way through by n cos_i / cos_t - 1 of it and a reflection by 2, so the sky is sharp straight up and blurs toward the
// window's edge. what is above takes the glossy ray where it is traced (the visibility buffer's, through the surface:
// TracedGlossyRefraction). a light above shines through by Walter et al. 2007's transmission through the lobe (Beckmann's
// with Smith's masking, as BaseLobe's sea), a light under the water is reflected. foam lets no view through: lit by the
// water's light from below, which it reflects (kOceanFoamAlbedo), and by the sky's and the lights' from above, which it
// lets through (kOceanFoamThrough), diffuse both ways
float3 ShadeSeaBelow(Surface surface, float3 view, float3 position, float foam)
{
	uint frameIndex = gPushConstants.frameIndex;
	float3 normal = surface.normal;
	float3 up = -surface.geometryNormal;
	float roughness = surface.roughness;
	float alpha = max(roughness * roughness, 1e-3);
	float nDotV = max(dot(normal, view), 1e-4);
	float index2 = kOceanWaterIndex * kOceanWaterIndex;
	EnvironmentData environment = gEnvironment[0];
	AerialPerspectiveData aerial = gAerialPerspectiveData[frameIndex][0];
	OceanData ocean = gOceanData[frameIndex][0];
	uint debugView = DebugView();
	gShadingAway = surface.geometryNormal.xz;

	// the reflection, under the water
	float reflectedShare = EnvironmentBrdfTexel(roughness, nDotV).w;
	float3 reflected = OceanEnvironmentAt(ocean, 0.0, DominantDirection(normal, reflect(-view, normal), roughness));
	// and the way through, as wide as the lobe spreads it (along the surface where the mean facet reflects all of it: the
	// lobe's facets that let some out there send it low)
	float throughShare = 1.0 - reflectedShare;
	float3 through = refract(-view, normal, kOceanWaterIndex);
	float throughRoughness = 1.0;
	if (dot(through, normal) < 0.0)
		throughRoughness = sqrt(min(alpha * 0.5 * (kOceanWaterIndex * nDotV / max(-dot(through, normal), 1e-4) - 1.0), 1.0));
	else
		through = normalize(normal * nDotV - view);
	float3 sky = SeaBelowSky(environment, aerial, position, through, throughRoughness);
	// with the traced reflections: what is above, the glossy ray through the surface (see Shade's), its share left out of this
	float tracedShare = 0.0;
	if (TracedReflectionsOn() && TracedGlossyHere())
	{
		bool shown = debugView == SHADER_TYPES_DEBUG_VIEW_NONE || debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT || debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT_SPECULAR ||
					 debugView == SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS;
		float strength = (1.0 - foam) * surface.occlusion * throughShare;
		tracedShare = shown ? TracedGlossyShare(throughRoughness, strength) : 0.0;
		if (tracedShare > 0.0)
		{
			float3 direction = TracedGlossyRefraction(normal, view, roughness, kOceanWaterIndex, through, gFragmentPixel);
			float least = kReflectionPredictionLeast / max(gViewData[frameIndex][gShadingViewId].exposure, 1e-6);
			float3 weight = (debugView == SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS ? tracedShare : strength * index2 * tracedShare) * (sky + least);
			// (what is predicted along it the sky's alone, SeaBelowSky's, which the pass adds: no lookup's part)
			TracedReflectionRecord(
				gFragmentPixel, direction, normal, float4(0.0, 0.0, 0.0, -1.0), float4(weight, ReflectionPackRoughness(throughRoughness, true, true)));
			sky *= 1.0 - tracedShare;
		}
	}
	if (debugView == SHADER_TYPES_DEBUG_VIEW_TRACED_REFLECTIONS)
		return tracedShare > 0.0 ? float3(0.0) : float3(1.0, 0.0, 1.0);
	float3 water = (1.0 - foam) * surface.occlusion * (reflectedShare * reflected + throughShare * index2 * sky);
	if (debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT_SPECULAR)
		return water;
	float3 result = water + foam * surface.occlusion * (kOceanFoamAlbedo * OceanEnvironmentAt(ocean, 0.0, -up) + kOceanFoamThrough * EnvironmentIrradiance(environment, up, position.y));
	if (debugView == SHADER_TYPES_DEBUG_VIEW_INDIRECT)
		return result;
	if (debugView == SHADER_TYPES_DEBUG_VIEW_DIRECT)
		result = 0.0;

	// the lights: through the lobe from above, its masking of the light the whole sea's (as BaseLobe's), or reflected
	float2 alphas = alpha;
	if (surface.anisotropy > 0.0)
		alphas.x = lerp(alpha, 1.0, surface.anisotropy * surface.anisotropy);
	float2 lightAlphas = max(alphas, sqrt(2.0 * ocean.slopeVariance));
	uint clusterFirst;
	uint clusterCount;
	bool clustered = ClusterLights(position, clusterFirst, clusterCount);
	for (uint clusterIt = 0; clusterIt < clusterCount; clusterIt++)
	{
		uint lightIt = clustered ? gClusterLights[frameIndex][clusterFirst + clusterIt] : clusterIt;
		LightData light = gLights[lightIt];
		float3 toLight;
		if (LightFalloff(light, position, toLight) <= 0.0)
			continue;
		float3 lit = 0.0;
		float3 attenuation;
		if (dot(toLight, up) > 0.0)
		{
			attenuation = LightAttenuation(lightIt, light, position, up, toLight);
			// (the facet that refracts the light to the eye, toward the air: -(i + n o), Walter et al.'s h_t)
			float3 facet = -(toLight + kOceanWaterIndex * view);
			facet = normalize(dot(facet, up) < 0.0 ? -facet : facet);
			float iDotH = dot(toLight, facet);
			float oDotH = dot(view, facet);
			if (iDotH > 0.0 && oDotH < 0.0)
			{
				float2 seen = float2(OceanLobeSeen(alphas, SeaBelowLocal(surface, up, view)), OceanLobeSeen(lightAlphas, SeaBelowLocal(surface, up, toLight)));
				float both = seen.x > 0.0 && seen.y > 0.0 ? 1.0 / (1.0 / seen.x + 1.0 / seen.y - 1.0) : 0.0;
				float denominator = iDotH + kOceanWaterIndex * oDotH;
				lit = (1.0 - foam) * iDotH * -oDotH / nDotV * index2 * (1.0 - OceanFresnelIn(iDotH)) * both *
					  OceanLobeDistribution(alphas, SeaBelowLocal(surface, up, facet)) / max(denominator * denominator, 1e-8);
			}
			lit += foam * kOceanFoamThrough / kPi * dot(toLight, up);
		}
		else
		{
			attenuation = LightAttenuationWater(lightIt, light, position, surface.geometryNormal, toLight);
			float nDotL = dot(normal, toLight);
			if (nDotL > 0.0)
			{
				float3 halfway = normalize(toLight + view);
				float2 seen = float2(OceanLobeSeen(alphas, SeaBelowLocal(surface, normal, view)), OceanLobeSeen(lightAlphas, SeaBelowLocal(surface, normal, toLight)));
				float both = seen.x > 0.0 && seen.y > 0.0 ? 1.0 / (1.0 / seen.x + 1.0 / seen.y - 1.0) : 0.0;
				lit = (1.0 - foam) * OceanFresnelOut(saturate(dot(view, halfway))) * OceanLobeDistribution(alphas, SeaBelowLocal(surface, normal, halfway)) * both /
					  (4.0 * nDotV);
			}
			lit += foam * kOceanFoamAlbedo / kPi * saturate(-dot(toLight, up));
		}
		result += lit * light.intensity.rgb * attenuation;
	}
	return result;
}
