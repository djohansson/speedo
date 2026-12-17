// the sea's path traced reference (SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE; docs/ocean-plan.md, "A reference"): what the
// sea's light should come to, to fit the shading's against at the same pose. a part of shaders.slang, which includes it
// after ocean.slang.
//
// a path a sea pixel a frame, from the eye (a large frame's pixels in turn: kOceanReferencePathCount), each pixel's mean
// kept while the view and the sea hold still. a path starts on the surface as the pixel resolves it (the shading's own
// normal and lobe there, OceanPixelAt: what the pixel's footprint averages away of the waves is the lobe's roughness,
// as the shading has it) and goes on through the waves' heights as fine as the pixel's footprint (the cascades'
// displacement at that mip, the rest of their slopes and the waves shorter than the finest cascade's a lobe at every
// surface it meets after), and through the water under them:
// - at a surface the path takes a facet of the lobe (Beckmann's: Gaussian slopes, as the sea's are; drawn by GGX's
//   visible normals, Heitz 2018, and counted by the two's ratio) and is reflected or refracted by Fresnel's of seawater's
//   index, either way from either side (all of it reflected past the critical angle from under), a reflection kept by
//   Smith's height correlated masking, the form the shading's has (OceanReferenceSeenBoth);
// - in the water it flies on by its type's attenuation at one wavelength (OceanData::waterOptics: a path takes one of the
//   type's 13 as it first enters the water, and its light the wavelength's share of red, green and blue, so the water's
//   colors come of its spectra, not of a coefficient a channel), is scattered by pure water's phase function or the
//   particles' (Fournier and Forand's, by their shares) and weighted by the albedo, until it leaves through the surface
//   or is ended (Russian roulette);
// - in the air it meets the sea again, or leaves it for the sky: the environment's light there without the sun's and the
//   moon's disks, through the fog (EnvironmentRadianceSeenFrom).
// the sun's light (or the moon's: the air's light, a direction) comes three ways, each path of light by one of them: off
// or through a surface the path met coming from another surface or the eye, by the lobe there (the glitter; and the sun
// through a thin crest); onto the foam; and to each scattering in the water through the surface above it (a way up drawn
// from the lobe of the surface the sun's light comes down to it by, or the mean sea's, traced to the surface it does
// meet, whose own lobe says how much of the sun's light it sends down that way: so a crest's thin water is lit through
// its back). each is shadowed by the waves (a ray from the surface toward the sun), the clouds and the fog (LightFalloff).
// the water's particles send most of their light on within a few degrees. what they send on within kOceanParticleCone,
// over half of it, is taken as not scattered at all (OceanParticlePhaseSeen, the water that much clearer:
// OceanSeenOptics); and each scattering of a path sends a branch up or about the sun's way besides its own way on
// (kOceanReferenceBranchSun). the sky's light that comes straight in through the surface to a scattering's way on is
// taken by how much of its light gets there, not by the paths that do.
//
// what it leaves out: the model (its shadow on the sea, and the sea's rays meeting it), the bubbles under the foam (the
// foam itself is a Lambertian of its albedo where the first surface has it, its share of the paths), the spray, light
// polarized by the sky or the surface, and a facet's light scattered a second time by the lobe it is of. the water is as
// deep as a path goes.
//
// its lobes are Beckmann's where the shading's specular is GGX's of the same alphas (see OceanLobe): the sea's slopes
// are Gaussian (Cox and Munk 1954), and GGX's tails are far longer than theirs (of a lobe of alpha 0.25, a fifth of
// GGX's facets are steeper than 0.5, under a fiftieth of Beckmann's). that is light the sea doesn't send: glitter wide
// of the sun's path and across from it, and water lit through steep facets toward a low sun

// the most vertices a path has with its branches (a turbid water's scatter many times; one that has more is ended, its
// light so far kept), and the most steps a ray takes to the surface, then to within a part of its last step of it (one
// that runs out of them is magenta; many steps, since a ray that leaves the sea low over it gains clearance, and its
// steps length with it, by a few percent a step: one toward a sun 10 degrees up by 9%, from a part of the footprint's
// spacing to clear of the sea's bounds)
static const uint kOceanReferenceVertexCount = 128u;
static const uint kOceanReferenceStepCount = 1024u;
static const uint kOceanReferenceRefineCount = 5u;
// about how many paths a frame traces: a frame of more pixels traces one tile of each block of its tiles in turn (2, 4,
// 8 or 16 tiles each way: see ComputeOceanReference), since a path takes microseconds and all of a large frame's would
// take seconds, in one dispatch. a tile is one of the kernel's thread groups, which then either traces or doesn't: the
// same paths traced a pixel of every group, the rest of its threads idle beside it, took longer. and the most paths a
// pixel's mean counts
static const uint kOceanReferencePathCount = 65536u;
static const uint kOceanReferenceTileSize = 8u;
static const uint kOceanReferenceMostBlockSize = 16u;
static const uint kOceanReferenceMostCount = 1024u;
// how many times the root of the sea's slope variance (all its waves', the mean sea's lobe's) its steepest slope is taken
// to be, at most 2 (see OceanReferenceCross): a ray steps as far as a surface that steep lets it. a statistical bound, as
// OceanData::seaHeight is, and not one of a crest the chop has sharpened past it, which a ray's step may miss
static const float kOceanReferenceSteepDeviations = 8.0;
// how far under the water a ray looks for the surface, in the water's attenuation lengths: light from farther is under a
// thousandth
static const float kOceanReferenceReach = 7.0;
// the narrowest lobe a surface has (GGX's alpha): a calm sea's is a mirror's, whose light toward a direction has no value
static const float kOceanReferenceLeastAlpha = 0.004;
// the shares of a scattering's ways up toward the sun's light (see OceanReferencePath) that are drawn from the lobe of the
// surface its light comes down to the scattering by, where one was found, and over the whole sky above it (by their
// cosines): the rest from the mean sea's lobe (all its waves' slopes'). where the surface a way meets leans otherwise
// than the one found, its light is counted by the others, and a way a lobe all but never draws weighs no more than they
// let it
static const float kOceanReferenceNear = 0.5;
static const float kOceanReferenceWide = 0.1;
// the share of a scattering's branches that are drawn about the sun's way under a flat sea (by the water's phase
// functions), the rest up over the whole sky (by their cosines). the particles send most of their light on within a few
// degrees, so the light a path brings up from the water is mostly that of the few that are turned back up once,
// whichever scattering does it, and the sun's light at a scattering is many times stronger for a path that came along
// its way than for another: a path that waits for either does so once in thirty scatterings or far fewer. so each
// scattering of a path sends a branch that way besides the path's own way on, which goes about the way it came by the
// phase functions alone (a way drawn more often than they would, in their place, weighs more, and such a path's light
// grows without bound as it goes down); the light that goes on along a way is shared between the two by how densely each
// draws the way, so that neither weighs more than the scattering's own light. a branch sends none of its own
static const float kOceanReferenceBranchSun = 0.5;

// the sea at a place (see OceanReferenceSurfaceAt): how far its surface is displaced from there (m: along x, up, along z);
// and its facet's normal, its lobe's tangent (the direction along its larger slope variance, across the normal) and
// GGX's alphas along it and across; and the root of the slope variance the lobe is of (both ways together)
struct OceanReferenceSurface
{
	float3 displacement;
	float3 normal;
	float3 along;
	float2 alphas;
	float slope;
};

// a facet of a normal and the shading's lobe (OceanLobe's: the roughness across, the strength that stretches it along, the
// direction along across the sea)
void OceanReferenceLobe(inout OceanReferenceSurface surface, float3 normal, float roughness, float strength, float2 along)
{
	float across = roughness * roughness;
	surface.normal = normal;
	surface.alphas = max(float2(across + strength * strength * (1.0 - across), across), kOceanReferenceLeastAlpha);
	float3 flat = float3(along.x, 0.0, along.y);
	surface.along = normalize(flat - normal * dot(flat, normal));
}

// the sea at a place (m across it), its cascades' texels at least spacing (m) across (their mips'): its displacement, and
// where facet says so its normal and lobe there, as OceanPixelAt has them over a footprint that wide (the cascades' slopes
// and derivatives, the slope covariance their mips average away, counted from a texel across, and the shorter waves')
OceanReferenceSurface OceanReferenceSurfaceAt(OceanData ocean, float2 place, float spacing, bool facet)
{
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	OceanReferenceSurface surface;
	surface.displacement = 0.0;
	surface.normal = float3(0.0, 1.0, 0.0);
	surface.along = float3(1.0, 0.0, 0.0);
	surface.alphas = kOceanReferenceLeastAlpha;
	surface.slope = 0.0;
	float4 slopes = 0.0;
	float dxz = 0.0;
	float2 wind = ocean.wind.xy;
	float3 covariance = 0.5 * ocean.surface.z * (1.0 - ocean.surface.w) * float3(1.0, 1.0, 0.0) +
						ocean.surface.z * ocean.surface.w * float3(wind.x * wind.x, wind.y * wind.y, wind.x * wind.y);
	[loop]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.cascadeSizes[cascade];
		float wide = spacing * float(SHADER_TYPES_OCEAN_SIZE) / size;
		float lod = max(log2(max(wide, 1e-6)), 0.0);
		float texels = saturate(wide - 1.0);
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		[loop]
		for (uint corner = 0u; corner < 3u; corner++)
		{
			float weight = tiles.weights[corner];
			if (weight <= 0.0)
				continue;
			float2 uv = place / size + tiles.offsets[corner];
			float3 copy = gTextures[current + cascade].SampleLevel(wrap, uv, lod).xyz;
			surface.displacement += weight * copy;
			if (facet)
			{
				float4 copySlopes = gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleLevel(wrap, uv, lod);
				float4 moments = gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleLevel(wrap, uv, lod);
				float tileDxz;
				slopes += weight * copySlopes + OceanTileSlopes(copy, float2(tiles.gradientsX[corner], tiles.gradientsZ[corner]), tileDxz);
				dxz += weight * moments.w + tileDxz;
				covariance += weight * weight * texels *
							  float3(max(moments.x - copySlopes.x * copySlopes.x, 0.0), max(moments.y - copySlopes.y * copySlopes.y, 0.0), moments.z - copySlopes.x * copySlopes.y);
			}
		}
	}
	if (facet)
	{
		float4 lobe = OceanLobe(covariance);
		surface.slope = sqrt(max(covariance.x + covariance.y, 0.0));
		OceanReferenceLobe(surface, OceanSurfaceNormal(slopes, dxz, place, ocean.surface.y), lobe.x, lobe.y, lobe.zw);
	}
	return surface;
}

// the surface over a point across the sea (its x and z, m): its height (m over the sea's level, the planet's curve taken)
// and the place it is displaced from, which is the point less the displacement there: found from a first guess of that
// displacement (offset, left better: a ray's steps pass theirs on) in two rounds
float OceanReferenceHeight(OceanData ocean, float2 across, float spacing, inout float2 offset, out float2 place)
{
	float3 displacement = 0.0;
	place = across;
	[loop]
	for (uint roundIt = 0u; roundIt < 2u; roundIt++)
	{
		place = across - offset;
		displacement = OceanReferenceSurfaceAt(ocean, place, spacing, false).displacement;
		offset = displacement.xz;
	}
	return displacement.y - OceanDrop(length(place), ocean.surface.y);
}

// the steepest slope the rays take the sea's surface to have (set by ComputeOceanReference: see OceanReferenceCross)
static float gOceanReferenceSteep = 2.0;

// where a ray from a point (m: across the sea and over its level) along a direction (a unit vector) first crosses the
// surface, from the water's side (under) or the air's, within reach m of it: 1 and how far (t) and the surface's place
// there, 0 where it doesn't, 2 where its steps ran out. it starts where it comes within the surface's bounds
// (OceanData::seaHeight of the mean sea, and a step more: clear of a calm sea too) and steps as far as a surface no
// steeper than gOceanReferenceSteep lets it for its clearance of the surface over or under it, so a flat sea's in one step
// (at least half the spacing, or the finest cascade's texel), then narrows the step that crossed by where its ends'
// clearances say the surface is; a ray that starts on the surface is not clear of it at first, and has crossed where it
// isn't within a few least steps (it went into the surface it left)
uint OceanReferenceCross(OceanData ocean, float3 origin, float3 direction, bool under, float spacing, float reach, out float t, out float2 place)
{
	t = 0.0;
	place = origin.xz;
	float side = under ? -1.0 : 1.0;
	float radius = ocean.surface.y;
	float least = 0.5 * max(spacing, ocean.cascadeSizes[SHADER_TYPES_OCEAN_CASCADE_COUNT - 1u] / float(SHADER_TYPES_OCEAN_SIZE));
	float bound = ocean.seaHeight + 2.0 * least;
	float away = side * direction.y;
	float beyond = side * (origin.y + OceanDrop(length(origin.xz), radius)) - bound;
	if (beyond > 0.0)
	{
		if (away >= 0.0)
			return 0u;
		t = beyond / -away;
		if (t >= reach)
			return 0u;
	}
	// (how fast the clearance can shrink along the ray: by the surface's slope across the sea, and the ray's own way to it)
	float closing = max(gOceanReferenceSteep * sqrt(max(1.0 - direction.y * direction.y, 0.0)) + max(-away, 0.0), 1e-4);
	float2 offset = 0.0;
	float low = t;
	float high = t;
	float lowClear = 0.0;
	float highClear = 0.0;
	bool begun = false;
	bool bracketed = false;
	uint refined = 0u;
	uint waited = 0u;
	[loop]
	for (uint stepIt = 0u; stepIt < kOceanReferenceStepCount; stepIt++)
	{
		float3 p = origin + direction * t;
		float2 at;
		float clear = side * (p.y - OceanReferenceHeight(ocean, p.xz, spacing, offset, at));
		if (bracketed || (clear <= 0.0 && begun))
		{
			bracketed = true;
			if (clear > 0.0)
			{
				low = t;
				lowClear = clear;
			}
			else
			{
				high = t;
				highClear = clear;
				place = at;
			}
			if (++refined > kOceanReferenceRefineCount || high - low <= 1e-3 * least)
			{
				t = high;
				return 1u;
			}
			// (toward where the two clearances say it is, kept off the ends, which the surface's curve would hold it at)
			t = lerp(low, high, clamp(lowClear / max(lowClear - highClear, 1e-12), 0.1, 0.9));
			continue;
		}
		if (clear <= 0.0)
		{
			place = at;
			if (++waited > 8u)
				return 1u;
			t += least;
			if (t >= reach)
				return 0u;
			continue;
		}
		begun = true;
		low = t;
		lowClear = clear;
		if (t >= reach || (away >= 0.0 && side * (p.y + OceanDrop(length(p.xz), radius)) > bound))
			return 0u;
		t = min(t + max(clear / closing, least), reach);
	}
	return 2u;
}

// a direction in a surface's frame (x along its lobe's tangent, z along its normal on the air's side, or the water's
// where side is -1), and one of that frame in the world's
float3 OceanReferenceLocal(OceanReferenceSurface surface, float3 direction, float side)
{
	return float3(dot(direction, surface.along), dot(direction, cross(surface.normal, surface.along)), side * dot(direction, surface.normal));
}

float3 OceanReferenceWorld(OceanReferenceSurface surface, float3 local, float side)
{
	return local.x * surface.along + local.y * cross(surface.normal, surface.along) + side * local.z * surface.normal;
}

// Beckmann's distribution of a lobe's facets' normals (per steradian, in its frame): their slopes Gaussian, as the sea's
// are (Cox and Munk 1954) and as OceanLobe takes the alphas from their covariance; and Smith's share of a direction's
// facets that the others don't hide, for such slopes (Walter et al. 2007's: 1 over 1 plus lambda, which is
// (erf(a) - 1) / 2 + exp(-a^2) / (2 a root pi) at a, the direction's steepness over the alpha along it), from either
// side of the lobe's surface
float OceanReferenceDistribution(float2 alphas, float3 m)
{
	if (m.z <= 0.0)
		return 0.0;
	float z2 = m.z * m.z;
	float slope2 = (m.x * m.x / (alphas.x * alphas.x) + m.y * m.y / (alphas.y * alphas.y)) / z2;
	return exp(-slope2) / (kOceanPi * alphas.x * alphas.y * z2 * z2);
}

float OceanReferenceSeen(float2 alphas, float3 direction)
{
	float z = abs(direction.z);
	if (z <= 0.0)
		return 0.0;
	float across = sqrt(alphas.x * alphas.x * direction.x * direction.x + alphas.y * alphas.y * direction.y * direction.y);
	if (across <= 1e-9 * z)
		return 1.0;
	float a = z / across;
	float lambda = OceanNormalCdf(a * sqrt(2.0)) - 1.0 + exp(-a * a) / (2.0 * a * sqrt(kOceanPi));
	return 1.0 / (1.0 + max(lambda, 0.0));
}

// GGX's of the same alphas, which the facets are drawn by (OceanReferenceFacet): its tails are the longer, so it draws
// every facet the lobe has
float OceanReferenceDistributionDrawn(float2 alphas, float3 m)
{
	float d = m.x * m.x / (alphas.x * alphas.x) + m.y * m.y / (alphas.y * alphas.y) + m.z * m.z;
	return 1.0 / (kOceanPi * alphas.x * alphas.y * d * d);
}

float OceanReferenceSeenDrawn(float2 alphas, float3 direction)
{
	float z2 = direction.z * direction.z;
	if (z2 <= 0.0)
		return 0.0;
	return 2.0 / (1.0 + sqrt(1.0 + (alphas.x * alphas.x * direction.x * direction.x + alphas.y * alphas.y * direction.y * direction.y) / z2));
}

// what a facet drawn of those a direction sees (OceanReferenceFacet's) counts for: the lobe's density of the facets the
// direction sees over the one it was drawn by (the two distributions' ratio, at most 4 / e, times the two shares', at
// most 1.8: a steep facet of GGX's tail, which the lobe has next to none of, counts for next to nothing)
float OceanReferenceFacetWeight(float2 alphas, float3 direction, float3 facet)
{
	float drawn = OceanReferenceDistributionDrawn(alphas, facet) * OceanReferenceSeenDrawn(alphas, direction);
	return drawn > 0.0 ? OceanReferenceDistribution(alphas, facet) * OceanReferenceSeen(alphas, direction) / drawn : 0.0;
}

// Smith's share of the facets two directions over the lobe's surface both see, the heights they are hidden at taken as
// one (Heitz 2014's height correlated form, as the shading's own of GGX's: VisibilityGgxAnisotropic,
// VisibilitySmithGgxCorrelated), which is what a reflection off a height field keeps: a facet low in a trough is hidden
// from both at once, and the two shares' product counts it twice, a tenth too few at grazing angles over a rough sea
float OceanReferenceSeenBoth(float2 alphas, float3 first, float3 second)
{
	float2 seen = float2(OceanReferenceSeen(alphas, first), OceanReferenceSeen(alphas, second));
	if (seen.x <= 0.0 || seen.y <= 0.0)
		return 0.0;
	return 1.0 / (1.0 / seen.x + 1.0 / seen.y - 1.0);
}

// a facet's normal of those a direction (in the lobe's frame, over it) sees, by two numbers (0 to 1) drawn evenly: GGX's
// of the alphas (Heitz, "Sampling the GGX Distribution of Visible Normals", 2018), which the lobe's own counts by
// OceanReferenceFacetWeight
float3 OceanReferenceFacet(float2 alphas, float3 direction, float2 numbers)
{
	float3 stretched = normalize(float3(alphas * direction.xy, direction.z));
	float across2 = dot(stretched.xy, stretched.xy);
	float3 first = across2 > 0.0 ? float3(-stretched.y, stretched.x, 0.0) * rsqrt(across2) : float3(1.0, 0.0, 0.0);
	float3 second = cross(stretched, first);
	float r = sqrt(numbers.x);
	float angle = 2.0 * kOceanPi * numbers.y;
	float2 disk = r * float2(cos(angle), sin(angle));
	float share = 0.5 * (1.0 + stretched.z);
	disk.y = (1.0 - share) * sqrt(max(1.0 - disk.x * disk.x, 0.0)) + share * disk.y;
	float3 facet = disk.x * first + disk.y * second + sqrt(max(1.0 - dot(disk, disk), 0.0)) * stretched;
	return normalize(float3(alphas * facet.xy, max(facet.z, 1e-6)));
}

// the share of light a facet reflects, at the cosine of its way from the facet's normal, going from a medium of index from
// toward one of index to (Fresnel's, unpolarized): all of it past the critical angle
float OceanReferenceFresnel(float cosine, float from, float to)
{
	float sine = from / to * sqrt(max(1.0 - cosine * cosine, 0.0));
	if (sine >= 1.0)
		return 1.0;
	float cosineOut = sqrt(1.0 - sine * sine);
	float s = (from * cosine - to * cosineOut) / (from * cosine + to * cosineOut);
	float p = (from * cosineOut - to * cosine) / (from * cosineOut + to * cosine);
	return 0.5 * (s * s + p * p);
}

// a light's way through a surface from the air (toLight: toward it, over the surface) into the water (onward: the way its
// light goes on, under it), both in the surface's frame: the radiance sent on per unit of the light's irradiance across its
// own way (the lobe's transmission, Walter et al. 2007's, times the cosine of the light's angle), and how densely (per
// steradian) onward is drawn for that light by a facet it sees refracting it (OceanReferenceFacet's)
float OceanReferenceThrough(float2 alphas, float3 toLight, float3 onward, out float density)
{
	density = 0.0;
	if (toLight.z <= 0.0 || onward.z >= 0.0)
		return 0.0;
	float3 facet = normalize(-(toLight + kOceanWaterIndex * onward));
	float lightCosine = dot(toLight, facet);
	float onwardCosine = dot(onward, facet);
	if (facet.z <= 0.0 || lightCosine <= 0.0 || onwardCosine >= 0.0)
		return 0.0;
	float bend = lightCosine + kOceanWaterIndex * onwardCosine;
	float shape = lightCosine * -onwardCosine * kOceanWaterIndex * kOceanWaterIndex / (bend * bend);
	density = shape * OceanReferenceSeenDrawn(alphas, toLight) * OceanReferenceDistributionDrawn(alphas, facet) / toLight.z;
	float both = shape * OceanReferenceSeen(alphas, toLight) * OceanReferenceDistribution(alphas, facet);
	return both * (1.0 - OceanReferenceFresnel(lightCosine, 1.0, kOceanWaterIndex)) * OceanReferenceSeen(alphas, onward) / -onward.z;
}

// the way light goes on through a facet (a unit vector, in any frame: under the facet), from v (toward where it comes
// from, over the facet), by eta: the index it comes through over the one it goes on through
float3 OceanReferenceRefracted(float3 v, float3 facet, float eta)
{
	float cosine = dot(v, facet);
	return -eta * v + (eta * cosine - sqrt(max(1.0 - eta * eta * (1.0 - cosine * cosine), 0.0))) * facet;
}

// the way toward a light (toLight, a unit vector over a facet of normal) as the water under the facet has it: its light's
// way refracted into the water, turned back
float3 OceanReferenceBent(float3 toLight, float3 normal)
{
	return -OceanReferenceRefracted(toLight, normal, 1.0 / kOceanWaterIndex);
}

// a way up from under a surface toward a light's (sunLocal: toward it, in the surface's frame, over it): the way a facet
// of its lobe that the light sees refracts its light down by, turned back (OceanReferenceThrough's density); none (0)
// where that isn't down through the lobe's own surface
float3 OceanReferenceUp(OceanReferenceSurface surface, float3 sunLocal, inout uint state)
{
	float3 facet = OceanReferenceFacet(surface.alphas, sunLocal, float2(CloudRandom(state), CloudRandom(state)));
	float3 up = OceanReferenceBent(sunLocal, facet);
	return up.z > 0.0 ? OceanReferenceWorld(surface, up, 1.0) : float3(0.0);
}

// how densely (per steradian) a scattering's way on is drawn at an angle's cosine from the way it is drawn about: by pure
// water's phase function and the particles' as drawn (OceanParticleDrawn), by pure water's share of the scattering
float OceanReferencePhase(float pure, float cosine)
{
	return pure * OceanPurePhase(cosine) + (1.0 - pure) * OceanParticleDrawn(cosine);
}

// the sky's light that comes straight in through a surface along a way under it (up: the way to the surface, a unit
// vector, which meets it at from), per unit of what the way brings on: through a facet of the surface's lobe that the way
// sees, by what Fresnel's lets through, as much denser in the water as its index squared, where no wave is in the facet's
// way to the sky (none where there is, or the facet sends it all back); failed where the ray's steps ran out
float3 OceanReferenceSky(OceanData ocean, EnvironmentData environment, OceanReferenceSurface surface, float3 from, float3 up, float spacing, inout uint state, inout bool failed)
{
	float3 v = OceanReferenceLocal(surface, -up, -1.0);
	v = normalize(float3(v.xy, max(v.z, 0.02)));
	float3 facet = OceanReferenceFacet(surface.alphas, v, float2(CloudRandom(state), CloudRandom(state)));
	float reflected = OceanReferenceFresnel(dot(v, facet), kOceanWaterIndex, 1.0);
	float3 onward = OceanReferenceRefracted(v, facet, kOceanWaterIndex);
	if (reflected >= 1.0 || onward.z >= 0.0)
		return 0.0;
	float3 air = OceanReferenceWorld(surface, onward, -1.0);
	float way;
	float2 place;
	uint crossed = OceanReferenceCross(ocean, from, air, false, spacing, 1e9, way, place);
	if (crossed == 2u)
		failed = true;
	if (crossed != 0u)
		return 0.0;
	return OceanReferenceFacetWeight(surface.alphas, v, facet) * (1.0 - reflected) * kOceanWaterIndex * kOceanWaterIndex * OceanReferenceSeen(surface.alphas, onward) *
		   EnvironmentRadianceSeenFrom(environment, air, from.y / gPushConstants.metersPerUnit + ocean.surface.x);
}

// a way up over the sea (a unit vector), drawn by its cosine from straight up
float3 OceanReferenceSkyward(inout uint state)
{
	float r = sqrt(CloudRandom(state));
	float angle = 2.0 * kOceanPi * CloudRandom(state);
	return float3(r * cos(angle), sqrt(max(1.0 - r * r, 0.0)), r * sin(angle));
}

// how densely (per steradian) a scattering's branch is drawn (see kOceanReferenceBranchSun) along a way: about the sun's
// way under a flat sea (back, sun's share of them) by the water's phase functions as drawn (pure water's share pure), and
// up (OceanReferenceSkyward) for the rest
float OceanReferenceBranched(float pure, float3 back, float sun, float3 way)
{
	return sun * OceanReferencePhase(pure, dot(back, way)) + (1.0 - sun) * max(way.y, 0.0) / kOceanPi;
}

// a direction about another (unit vectors) at an angle's cosine from it, turned about it by a number (0 to 1)
float3 OceanReferenceTurned(float3 direction, float cosine, float number)
{
	float sine = sqrt(max(1.0 - cosine * cosine, 0.0));
	float angle = 2.0 * kOceanPi * number;
	float3 side = normalize(abs(direction.y) < 0.9 ? cross(direction, float3(0.0, 1.0, 0.0)) : cross(direction, float3(1.0, 0.0, 0.0)));
	float3 other = cross(direction, side);
	return normalize(direction * cosine + (side * cos(angle) + other * sin(angle)) * sine);
}

// the air's light among the scene's (the sky's sun, or its moon: the directional light from where
// AerialPerspectiveData::sun is; else the first directional one), false where there is none
bool OceanReferenceSun(out LightData sun)
{
	AerialPerspectiveData aerial = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	bool found = false;
	sun = (LightData)0;
	for (uint lightIt = 0u; lightIt < gPushConstants.lightCount; lightIt++)
	{
		LightData light = gLights[lightIt];
		if (light.type != SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL)
			continue;
		bool airs = dot(-light.direction.xyz, aerial.sun.xyz) >= 0.9995;
		if (!found || airs)
			sun = light;
		found = true;
		if (airs)
			break;
	}
	return found;
}

// the light a path brings the eye from a point of the sea's surface (position: m across the sea and over its level; its
// facet and lobe there first's, the share of it foam covers foam's) seen from toEye (a unit vector), its waves as fine as
// spacing (m), its light in the water of the type's wavelength'th wavelength; mean is the mean sea's surface (its lobe all
// the waves' slopes'), and choice a number (0 to 1) that says whether the path goes off the first surface or through it;
// failed where a ray's steps ran out
float3 OceanReferencePath(
	OceanData ocean, LightData sun, bool sunOn, float3 position, OceanReferenceSurface first, OceanReferenceSurface mean, float foam, float3 toEye, float spacing,
	uint wavelength, float choice, inout uint state, out bool failed)
{
	failed = false;
	EnvironmentData environment = gEnvironment[0];
	float metersPerUnit = gPushConstants.metersPerUnit;
	float3 toSun = -sun.direction.xyz;
	// (the sun over the mean sea, its way there as the water under a flat sea has it, and in the mean sea's frame)
	float3 back = OceanReferenceBent(toSun, float3(0.0, 1.0, 0.0));
	float3 meanSun = OceanReferenceLocal(mean, toSun, 1.0);
	bool sunOver = sunOn && toSun.y > 0.0 && meanSun.z > 0.0;
	float branchSun = sunOver ? kOceanReferenceBranchSun : 0.0;
	float3 light = 0.0;
	// the path walked: what it brings on of the light it meets (and what is left of that but its color, since it began,
	// which the roulette goes by), where it is and the way it goes, the medium it is in, the vertex it is at (a surface's,
	// else a scattering in the water), whether the vertex before was a surface's or the eye, and whether the sky's light
	// straight in through the surface it has come to from a scattering is taken already (see the way on to a vertex)
	float3 throughput = 1.0;
	float left = 1.0;
	float3 p = position;
	float3 d = -toEye;
	float2 place = 0.0;
	bool under = false;
	bool atSurface = true;
	bool surfaceBefore = true;
	bool skyTaken = false;
	// whether it has been in the water (its wavelength taken: the water's attenuation there, its albedo, and pure water's
	// share of its scattering)
	bool entered = false;
	float3 optics = 0.0;
	// the path set aside at a scattering while a branch of it from there is walked (see kOceanReferenceBranchSun)
	bool branch = false;
	float3 asideThroughput = 0.0;
	float asideLeft = 0.0;
	float3 asideP = 0.0;
	float3 asideD = 0.0;
	OceanReferenceSurface surface = first;
	[loop]
	for (uint vertex = 0u; vertex < kOceanReferenceVertexCount; vertex++)
	{
		bool ended = false;
		if (vertex > 0u)
		{
			// (on to the vertex: the surface the path meets, or in the water a scattering before that; the sky where it
			// leaves the sea)
			float flight = under ? -log(max(1.0 - CloudRandom(state), 1e-12)) / optics.x : 1e9;
			bool scattered = under && !atSurface;
			float way;
			uint crossed = OceanReferenceCross(ocean, p, d, under, spacing, scattered ? max(flight, kOceanReferenceReach / optics.x) : flight, way, place);
			if (crossed == 2u)
			{
				failed = true;
				break;
			}
			if (scattered && crossed == 1u)
			{
				// (a scattering's way on that meets the surface: the sky's light straight in through it there is taken
				// here, by how much of the scattering's light gets that far and through, not by the few paths that do,
				// which then leave it out)
				OceanReferenceSurface leaving = OceanReferenceSurfaceAt(ocean, place, spacing, true);
				light += throughput * exp(-optics.x * way) * OceanReferenceSky(ocean, environment, leaving, p + d * way, d, spacing, state, failed);
				if (failed)
					break;
				skyTaken = flight >= way;
				if (!skyTaken)
					crossed = 0u;
			}
			if (crossed == 0u && !under)
			{
				if (!skyTaken)
					light += throughput * EnvironmentRadianceSeenFrom(environment, d, p.y / metersPerUnit + ocean.surface.x);
				ended = true;
			}
			else
			{
				atSurface = crossed == 1u;
				p += d * (atSurface ? way : flight);
			}
		}
		// (the sun's light the vertex takes, but for its shadow and its strength at the surface it comes through or off)
		float3 sunLight = 0.0;
		float3 sunFrom = p;
		if (!ended && atSurface)
		{
			if (vertex > 0u)
				surface = OceanReferenceSurfaceAt(ocean, place, spacing, true);
			float side = under ? -1.0 : 1.0;
			bool taken = skyTaken;
			skyTaken = false;
			// (a facet the path could not have met from its side, by what the footprint averages: as met along it)
			float3 v = OceanReferenceLocal(surface, -d, side);
			v = normalize(float3(v.xy, max(v.z, 0.02)));
			float3 sunLocal = OceanReferenceLocal(surface, toSun, 1.0);
			if (vertex == 0u && CloudRandom(state) < foam)
			{
				// (the foam: a Lambertian of its albedo)
				if (sunOn && sunLocal.z > 0.0)
					sunLight = throughput * (kOceanFoamAlbedo / kOceanPi) * sunLocal.z;
				throughput *= kOceanFoamAlbedo;
				left *= kOceanFoamAlbedo;
				float r = sqrt(CloudRandom(state));
				float angle = 2.0 * kOceanPi * CloudRandom(state);
				d = OceanReferenceWorld(surface, float3(r * cos(angle), r * sin(angle), sqrt(max(1.0 - r * r, 0.0))), 1.0);
			}
			else
			{
				if (sunOn && surfaceBefore && sunLocal.z > 0.0)
				{
					if (under)
					{
						float density;
						sunLight = throughput * OceanReferenceThrough(surface.alphas, sunLocal, float3(v.xy, -v.z), density);
					}
					else
					{
						float3 halfway = normalize(v + sunLocal);
						sunLight = throughput * (OceanReferenceFresnel(dot(v, halfway), 1.0, kOceanWaterIndex) * OceanReferenceDistribution(surface.alphas, halfway) *
												 OceanReferenceSeenBoth(surface.alphas, v, sunLocal) / (4.0 * v.z));
					}
				}
				float3 facet = OceanReferenceFacet(surface.alphas, v, float2(CloudRandom(state), CloudRandom(state)));
				float from = under ? kOceanWaterIndex : 1.0;
				float to = under ? 1.0 : kOceanWaterIndex;
				float cosine = dot(v, facet);
				float reflected = OceanReferenceFresnel(cosine, from, to);
				// (off the eye's own surface at least as often as through it, by choice, which takes them in turn over the
				// frames: the sky's light off it is most of what a sea seen from above sends the eye, a twentieth of its paths
				// by Fresnel's alone, and has none of the water's noise)
				float share = vertex == 0u ? max(reflected, 0.5) : reflected;
				float3 onward;
				bool off = (vertex == 0u ? choice : CloudRandom(state)) < share;
				if (off)
				{
					// (off it; under the lobe's own surface: a second facet's, left out)
					onward = 2.0 * cosine * facet - v;
					ended = onward.z <= 0.0;
					throughput *= reflected / share;
					left *= reflected / share;
				}
				else
				{
					// (through it: the radiance along a path is as much denser in the water as its index squared)
					float eta = from / to;
					onward = OceanReferenceRefracted(v, facet, eta);
					ended = onward.z >= 0.0;
					if (!ended)
					{
						throughput *= eta * eta * (1.0 - reflected) / (1.0 - share);
						left *= (1.0 - reflected) / (1.0 - share);
						under = !under;
						skyTaken = taken && !under;
						if (!entered)
						{
							entered = true;
							optics = OceanSeenOptics(ocean.waterOptics[wavelength].xyz);
							throughput *= float(SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT) * ocean.waterRgb[wavelength].rgb;
						}
					}
				}
				// (what the lobe's other facets leave of it: off it by the heights the eye's way and the way on are both seen at,
				// the eye's own share in the facet drawn; through it, the two on either side of it, by the way on's alone; and
				// what the facet drawn counts for in the lobe)
				float seen = off ? OceanReferenceSeenBoth(surface.alphas, v, onward) / OceanReferenceSeen(surface.alphas, v) : OceanReferenceSeen(surface.alphas, onward);
				seen *= OceanReferenceFacetWeight(surface.alphas, v, facet);
				throughput *= seen;
				left *= seen;
				d = OceanReferenceWorld(surface, onward, side);
			}
			surfaceBefore = true;
		}
		else if (!ended)
		{
			throughput *= optics.y;
			left *= optics.y;
			if (left < 0.05)
			{
				// (Russian roulette)
				ended = CloudRandom(state) >= 0.25;
				throughput *= 4.0;
				left *= 4.0;
			}
			if (!ended && sunOver)
			{
				// (the sun's light through the surface over the scattering, by a way up. the surface it comes down to the
				// scattering by: where the sun's way under a flat sea leaves the water, then where its way under the facet
				// there does, which is the surface itself where the waves are long for how deep the scattering is, and one
				// of many that send it light where they aren't)
				float way;
				float2 over;
				OceanReferenceSurface near = OceanReferenceSurfaceAt(ocean, p.xz + back.xz * (max(-p.y, 0.0) / back.y), spacing, true);
				float3 nearSun = OceanReferenceLocal(near, toSun, 1.0);
				float nearShare = 0.0;
				if (nearSun.z > 0.0)
				{
					float3 bent = OceanReferenceBent(toSun, near.normal);
					uint found = bent.y > 0.0 ? OceanReferenceCross(ocean, p, bent, true, spacing, kOceanReferenceReach / optics.x, way, over) : 0u;
					if (found == 2u)
					{
						failed = true;
						break;
					}
					if (found == 1u)
					{
						near = OceanReferenceSurfaceAt(ocean, over, spacing, true);
						nearSun = OceanReferenceLocal(near, toSun, 1.0);
						nearShare = nearSun.z > 0.0 ? kOceanReferenceNear : 0.0;
					}
				}
				float meanShare = 1.0 - kOceanReferenceWide - nearShare;
				// (the way up: the way a facet the sun sees refracts its light by, of that surface's lobe or the mean sea's,
				// or one of the whole sky's)
				float number = CloudRandom(state);
				float3 up;
				if (number < nearShare)
				{
					up = OceanReferenceUp(near, nearSun, state);
				}
				else if (number < nearShare + meanShare)
				{
					up = OceanReferenceUp(mean, meanSun, state);
				}
				else
				{
					up = OceanReferenceSkyward(state);
				}
				uint crossed = up.y > 0.0 ? OceanReferenceCross(ocean, p, up, true, spacing, kOceanReferenceReach / optics.x, way, over) : 0u;
				if (crossed == 2u)
				{
					failed = true;
					break;
				}
				if (crossed == 1u)
				{
					// (the surface it does meet, whose own lobe says how much of the sun's light it sends down that way,
					// over how densely the way was drawn)
					OceanReferenceSurface above = OceanReferenceSurfaceAt(ocean, over, spacing, true);
					float density;
					float through = OceanReferenceThrough(above.alphas, OceanReferenceLocal(above, toSun, 1.0), OceanReferenceLocal(above, -up, 1.0), density);
					float nearDrawn = 0.0;
					float meanDrawn;
					if (nearShare > 0.0)
						OceanReferenceThrough(near.alphas, nearSun, OceanReferenceLocal(near, -up, 1.0), nearDrawn);
					OceanReferenceThrough(mean.alphas, meanSun, OceanReferenceLocal(mean, -up, 1.0), meanDrawn);
					float drawn = nearShare * nearDrawn + meanShare * meanDrawn + kOceanReferenceWide * up.y / kOceanPi;
					float cosine = dot(d, up);
					float phase = optics.z * OceanPurePhase(cosine) + (1.0 - optics.z) * OceanParticlePhaseSeen(cosine);
					sunLight = throughput * (phase * exp(-optics.x * way) * through / drawn);
					sunFrom = p + up * way;
				}
			}
			if (!ended)
			{
				// (the way on, about the way it came by the water's phase functions; and from the path itself, not from a
				// branch of it, a branch as well, up or about the sun's way, each with its share of the light that goes on
				// along its way: see kOceanReferenceBranchSun. the path is set aside until the branch has ended)
				float turn = CloudRandom(state) < optics.z ? OceanPureCosine(CloudRandom(state)) : OceanParticleCosine(CloudRandom(state));
				float3 on = OceanReferenceTurned(d, turn, CloudRandom(state));
				if (!branch)
				{
					float3 off;
					if (CloudRandom(state) < branchSun)
					{
						float offTurn = CloudRandom(state) < optics.z ? OceanPureCosine(CloudRandom(state)) : OceanParticleCosine(CloudRandom(state));
						off = OceanReferenceTurned(back, offTurn, CloudRandom(state));
					}
					else
					{
						off = OceanReferenceSkyward(state);
					}
					float own = OceanReferencePhase(optics.z, dot(d, on));
					float share = own / (own + OceanReferenceBranched(optics.z, back, branchSun, on));
					float offOwn = OceanReferencePhase(optics.z, dot(d, off));
					float offShare = offOwn / (offOwn + OceanReferenceBranched(optics.z, back, branchSun, off));
					branch = true;
					asideThroughput = throughput * share;
					asideLeft = left * share;
					asideP = p;
					asideD = on;
					throughput *= offShare;
					left = 1.0;
					on = off;
				}
				d = on;
				surfaceBefore = false;
			}
		}
		// (the sun's light there, where no wave is in its way from the surface it comes through or off)
		if (any(sunLight != 0.0))
		{
			float way;
			float2 over;
			uint crossed = OceanReferenceCross(ocean, sunFrom, toSun, false, spacing, 1e9, way, over);
			if (crossed == 2u)
			{
				failed = true;
				break;
			}
			if (crossed == 0u)
			{
				float3 toLight;
				float3 world = sunFrom / metersPerUnit + float3(0.0, ocean.surface.x, 0.0);
				light += sunLight * sun.intensity.rgb * LightFalloff(sun, world, toLight);
			}
		}
		if (ended)
		{
			// (a branch's end: on with the path it left, from its scattering)
			if (!branch)
				break;
			branch = false;
			throughput = asideThroughput;
			left = asideLeft;
			p = asideP;
			d = asideD;
			under = true;
			atSurface = false;
			surfaceBefore = false;
			skyTaken = false;
		}
	}
	return light;
}

// a tile's turn among its block's (size tiles each way, a power of 2; see ComputeOceanReference): Bayer's order, in
// which the tiles traced after any number of frames are spread evenly over the block
uint OceanReferenceTurn(uint2 tile, uint size)
{
	uint turn = 0u;
	for (uint bit = 1u; bit < size; bit <<= 1u)
	{
		uint x = (tile.x & bit) != 0u ? 1u : 0u;
		uint y = (tile.y & bit) != 0u ? 1u : 0u;
		turn = (turn << 2u) | ((x ^ y) << 1u) | y;
	}
	return turn;
}

// a thread per pixel of the frame: where the visibility buffer has the sea's surface and it is the pixel's turn, a path
// from it (OceanReferencePath, from the pixel's point of the triangle the pre-pass drew, put on the surface the path's
// rays meet: the cascades at the pixel's footprint), into the reference's image, which keeps the mean of the pixel's
// paths (rgb) and how many they are (a) while its view holds still and the reference is shown with the sea as it is
// (OceanData::referenceFrameCount, ViewData::stillFrameCount), and from there into the main color in the shading's
// place. a frame of more pixels than kOceanReferencePathCount traces one tile of each block of its tiles, in turn (a
// tile a thread group, kOceanReferenceTileSize each way), so that its time doesn't grow with its size; a pixel whose
// turn it isn't shows its mean so far, or with none yet the shading's. after Main Visibility, which shaded the pixel
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeOceanReference(uint3 id : SV_DispatchThreadID)
{
	uint2 extent;
	gMainColor.GetDimensions(extent.x, extent.y);
	if (any(id.xy >= extent))
		return;
	int2 pixel = int2(id.xy);
	uint frameIndex = gPushConstants.frameIndex;
	// (a pixel without the sea keeps no paths: none of an earlier frame's are taken for the sea's when it shows there)
	float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(pixel, 0)).r;
	uint viewId;
	if (depth <= 0.0 || !ViewIndexAt(pixel, viewId))
	{
		gOceanReference[pixel] = 0.0;
		return;
	}
	uint2 visibility = gVisibility.Load(int3(pixel, 0));
	uint record = visibility.x & ~SHADER_TYPES_VISIBILITY_EXTENDED;
	DrawRecord draw = gDrawRecords[frameIndex][record];
	if ((draw.flags & SHADER_TYPES_DRAW_FLAG_OCEAN) == 0u)
	{
		gOceanReference[pixel] = 0.0;
		return;
	}
	OceanData ocean = gOceanData[frameIndex][0];
	ViewData view = gViewData[frameIndex][viewId];
	// (the pixels' turns, and what the pixel holds: nothing from before the view or the sea changed)
	uint size = 1u;
	while (size < kOceanReferenceMostBlockSize && extent.x * extent.y > kOceanReferencePathCount * size * size)
		size *= 2u;
	bool kept = min(ocean.referenceFrameCount, view.stillFrameCount) > 0u;
	float4 held = kept ? gOceanReference[pixel] : 0.0;
	if (OceanReferenceTurn(uint2(pixel) / kOceanReferenceTileSize, size) != ocean.referenceFrameCount % (size * size))
	{
		if (!kept)
			gOceanReference[pixel] = 0.0;
		else if (held.a > 0.0)
			gMainColor[pixel] = float4(max(held.rgb, 0.0), gMainColor[pixel].a);
		return;
	}
	// (the pixel's point of its triangle and its place across the sea, as the visibility buffer's shading has them: see
	// ShadeVisibility)
	uint primitive = visibility.y & ((1u << draw.primitiveBits) - 1u);
	uint instance = visibility.y >> draw.primitiveBits;
	VertexOutput corners[3];
	float4 clip[3];
	for (uint cornerIt = 0u; cornerIt < 3u; cornerIt++)
	{
		corners[cornerIt] = OceanPlaceVertex(draw, record, 3u * primitive + cornerIt, instance, viewId, frameIndex, false);
		clip[cornerIt] = mul(view.viewProjection, float4(corners[cornerIt].vertex.position, 1.0));
	}
	float2 ndc = (float2(pixel) + 0.5 - view.viewport.xy) / view.viewport.zw * 2.0 - 1.0;
	Barycentrics b = PixelBarycentrics(clip[0], clip[1], clip[2], ndc, view.viewport.zw);
	float3 world = b.lambda.x * corners[0].vertex.position + b.lambda.y * corners[1].vertex.position + b.lambda.z * corners[2].vertex.position;
	float2 place = (b.lambda.x * corners[0].vertex.texCoord01 + b.lambda.y * corners[1].vertex.texCoord01 + b.lambda.z * corners[2].vertex.texCoord01).xy;
	gShadingViewId = viewId;
	gTexCoordDx = b.dx.x * corners[0].vertex.texCoord01 + b.dx.y * corners[1].vertex.texCoord01 + b.dx.z * corners[2].vertex.texCoord01;
	gTexCoordDy = b.dy.x * corners[0].vertex.texCoord01 + b.dy.y * corners[1].vertex.texCoord01 + b.dy.z * corners[2].vertex.texCoord01;
	OceanPixel shaded = OceanPixelAt(place);
	float spacing = min(length(gTexCoordDx.xy), length(gTexCoordDy.xy));
	OceanReferenceSurface first = OceanReferenceSurfaceAt(ocean, place, spacing, false);
	OceanReferenceLobe(first, shaded.normal, shaded.roughness, shaded.anisotropy, shaded.along);
	float3 position = float3(place.x + first.displacement.x, first.displacement.y - OceanDrop(length(place), ocean.surface.y), place.y + first.displacement.z);

	AerialPerspectiveData aerial = gAerialPerspectiveData[frameIndex][0];
	float3 hash = NoiseHash(int3(pixel, int(aerial.frame)));
	uint state = uint(hash.x * 16777216.0) ^ (uint(hash.y * 16777216.0) << 8u);
	// (the wavelengths in turn over the pixel's paths, from one by the pixel: each as often as the others)
	uint lap = ocean.referenceFrameCount / (size * size);
	uint wavelength = (uint(NoiseHash(int3(pixel, 0)).z * float(SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT)) + lap) % SHADER_TYPES_OCEAN_WATER_SAMPLE_COUNT;
	// (off the first surface or through it in turn too, by steps of the square root of 2, which share any number of
	// paths between the two as the path's choice has them, and each wavelength's paths as well: 13 of its steps are
	// 5.38 turns. not the golden ratio's, 13 of which are 8.03 turns: a wavelength's paths would all go the same way
	// for hundreds of them)
	float choice = frac(NoiseHash(int3(pixel, 1)).z + float(lap) * 0.41421356237);
	// (the mean sea: the cascades at their coarsest, where their slopes are all in the lobe; and the steepest the rays
	// take the surface to be, so many times those slopes' root, at most what they step by without them)
	OceanReferenceSurface mean = OceanReferenceSurfaceAt(ocean, place, 1e6, true);
	gOceanReferenceSteep = min(kOceanReferenceSteepDeviations * mean.slope, 2.0);
	LightData sun;
	bool sunOn = OceanReferenceSun(sun);
	bool failed;
	float3 light = OceanReferencePath(
		ocean, sun, sunOn, position, first, mean, shaded.foam, normalize(view.eyePosition.xyz - world), spacing, wavelength, choice, state, failed);
	if (failed)
		light = float3(1.0, 0.0, 1.0) * (0.05 * dot(sun.intensity.rgb, float3(1.0 / 3.0)));
	// (the mean with this path: of at most kOceanReferenceMostCount, past which it is that of about so many of the last)
	float count = min(held.a, float(kOceanReferenceMostCount - 1u));
	light = lerp(held.rgb, light, 1.0 / (count + 1.0));
	// (half floats, rounded at random as the clouds' reference's are, so that the paths' mean is kept: see
	// CloudRoundHalf, which leaves the count, a whole number a half float holds, as it is)
	gOceanReference[pixel] = CloudRoundHalf(float4(light, count + 1.0), uint(CloudRandom(state) * 8192.0));
	// (a wavelength's share of a color is under zero where the color is past sRGB's gamut: none of it shown)
	gMainColor[pixel] = float4(max(light, 0.0), gMainColor[pixel].a);
}
