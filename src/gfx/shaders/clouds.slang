// the clouds (docs/volumetrics-plan.md, step 7; AerialPerspectiveData::clouds): a layer of the air over the planet
// between two altitudes, its density a weather over the ground (the share of it under cloud, and the clouds' type) by a
// height's profile, shaped by a tiling simplex-Worley noise and eroded by a finer Worley's at its edges (Schneider's
// Nubis, 2015 to 2017), drifting with the wind; marched along a ray a block of pixels a frame, a pixel of it in turn, lit
// by the sun or the moon through the cloud toward it and the atmosphere (the light scattered more than once as
// Wrenninge's octaves, Hillaire 2016's, and diffused) and by the sky around, the air in front of them from the aerial
// perspective's volume, kept over frames at every pixel; the composite lays them over the backdrop. a part of
// shaders.slang, which includes it after fogvolume.slang and noise.slang

// v from [low, high] to [newLow, newHigh]
float CloudRemap(float v, float low, float high, float newLow, float newHigh)
{
	return newLow + (v - low) / max(high - low, 1e-6) * (newHigh - newLow);
}

// a fractal sum's values spread evenly over 0 to 1: they lie about its middle as a normal distribution does, of the
// spread given (its standard deviation), which its cumulative distribution (a logistic's, close to it) takes to a uniform
// one. the weather's are kCloudCoverSpread and kCloudTypeSpread, measured over its texels: spread so, their percentiles
// from the 1st to the 99th are within 0.024 of a uniform distribution's
static const float kCloudCoverSpread = 0.123;
static const float kCloudTypeSpread = 0.129;

float CloudSpread(float v, float spread)
{
	return 1.0 / (1.0 + exp(-1.702 * (v - 0.5) / spread));
}

// the clouds' heaps over the ground (the weather's b): a heap a cell at random, of cells cells a tile each way (tiling),
// each a paraboloid of a height (kCloudHeapLeast to 1) and a radius (kCloudHeapRadiusLeast to kCloudHeapRadiusMost of a
// cell) at random, the larger the taller, their greatest at each point (0 to 1); the cells' hashes by seed
static const uint kCloudHeapCellCount = 40u; // 1.5 km apart over SHADER_TYPES_CLOUD_WEATHER_TILE
static const float kCloudHeapLeast = 0.4;
static const float kCloudHeapRadiusLeast = 0.6;
static const float kCloudHeapRadiusMost = 1.2;

float CloudHeaps(float2 uv, int cells, int seed)
{
	float2 at = uv * float(cells);
	int2 cell = int2(floor(at));
	float most = 0.0;
	for (int y = -2; y <= 2; y++)
		for (int x = -2; x <= 2; x++)
		{
			int2 place = cell + int2(x, y);
			int2 wrapped = NoiseWrap(int3(place, 0), cells).xy;
			float3 hash = NoiseHash(int3(wrapped, seed));
			float radius = lerp(kCloudHeapRadiusLeast, kCloudHeapRadiusMost, hash.z);
			float height = lerp(kCloudHeapLeast, 1.0, 0.7 * hash.z + 0.3 * NoiseHash(int3(wrapped, seed + 1)).x);
			float2 away = (at - (float2(place) + hash.xy)) / radius;
			most = max(most, height * saturate(1.0 - dot(away, away)));
		}
	return most;
}

// the heaps' field cut where a coverage covers its share of the ground: the field's quantiles at 1 - coverage, for
// coverages of 0, 0.1 ... 1, measured over the weather's texels (kCloudHeapCellCount's heaps and twice as many half as
// high, kCloudSmallHeapShare; of the field as it is without the irregularity's push, which moves it about without
// changing much how much of it is how high), between them linearly
static const float kCloudSmallHeapShare = 0.6;
// what pushes the heaps' field (see ComputeCloudNoise): a simplex noise's two octaves, kCloudPushPeriod cells a tile, by
// kCloudPush heaps' cells at an irregularity of 1 and the noise's farthest (half)
static const int kCloudPushPeriod = 30;
static const float kCloudPush = 1.6;
static const float kCloudHeapCuts[11] = {0.9882, 0.78, 0.7147, 0.6616, 0.6133, 0.5657, 0.5199, 0.4764, 0.4301, 0.3688, 0.0};

float CloudHeapCut(float coverage)
{
	float at = saturate(coverage) * 10.0;
	uint index = min(uint(at), 9u);
	return lerp(kCloudHeapCuts[index], kCloudHeapCuts[index + 1u], at - float(index));
}

// the clouds' noises (gCloudNoiseImages) and their weather (SHADER_TYPES_CLOUD_WEATHER_RW_TEXTURE), made together: a thread per
// texel, z the shape's slices, then the detail's, then the weather's one. the shape: r simplex-Worley (simplex noise's
// fractal sum, 3 cells a tile, four octaves, cut by Worley's: billows), g, b and a Worley's fractal sums at 4, 8 and 16
// cells a tile; the detail: Worley's at 4, 8 and 16; the weather: r the coverage's regions and g the clouds' type (0 flat,
// 1 tall), each spread evenly over 0 to 1 (CloudSpread; simplex's fractal sums at 6 cells a tile, five octaves, and at 3,
// three: simplex's periods are multiples of 3, see SimplexNoise), b the clouds' heaps (CloudHeaps), pushed by the
// shape's irregularity (AerialPerspectiveData::cloudShape's w: the weather is made again when it changes), and a how far
// their base is lifted over the layer's (0 to 1, see CloudDensity; simplex's at 12 cells a tile, three octaves, spread
// as the type's, of as many)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeCloudNoise(uint3 id : SV_DispatchThreadID)
{
	const uint shapeSize = SHADER_TYPES_CLOUD_SHAPE_SIZE;
	const uint detailSize = SHADER_TYPES_CLOUD_DETAIL_SIZE;
	if (id.z < shapeSize)
	{
		if (id.x >= shapeSize || id.y >= shapeSize)
			return;
		float3 p = (float3(id) + 0.5) / float(shapeSize);
		float simplex = SimplexFbm<4>(p * 3.0, 3);
		float worley = WorleyFbm(p * 4.0, 4);
		float simplexWorley = saturate(CloudRemap(simplex, worley - 1.0, 1.0, 0.0, 1.0));
		gCloudNoiseImages[0][id] = float4(simplexWorley, worley, WorleyFbm(p * 8.0, 8), WorleyFbm(p * 16.0, 16));
	}
	else if (id.z < shapeSize + detailSize)
	{
		uint3 texel = uint3(id.xy, id.z - shapeSize);
		if (texel.x >= detailSize || texel.y >= detailSize)
			return;
		float3 p = (float3(texel) + 0.5) / float(detailSize);
		gCloudNoiseImages[1][texel] = float4(WorleyFbm(p * 4.0, 4), WorleyFbm(p * 8.0, 8), WorleyFbm(p * 16.0, 16), 1.0);
	}
	else if (id.z == shapeSize + detailSize)
	{
		if (id.x >= SHADER_TYPES_CLOUD_WEATHER_SIZE || id.y >= SHADER_TYPES_CLOUD_WEATHER_SIZE)
			return;
		float2 uv = (float2(id.xy) + 0.5) / float(SHADER_TYPES_CLOUD_WEATHER_SIZE);
		float3 p = float3(uv, 0.5);
		float cover = CloudSpread(SimplexFbm<5>(p * 6.0, 6), kCloudCoverSpread);
		float type = CloudSpread(SimplexFbm<3>(p * 3.0 + 7.3, 3), kCloudTypeSpread);
		// (the heaps' field where a smooth noise pushes the point, by the shape's irregularity: lumpy outlines and heaps
		// run together rather than the paraboloids' rounds. smooth and no farther than it is: a push that turns a
		// neighbourhood inside out folds the field, a heap's side then a sheet with a crease)
		int cells = int(kCloudHeapCellCount);
		float3 pushed = float3(uv * float(kCloudPushPeriod), 0.5);
		float2 push = float2(SimplexFbm<2>(pushed, kCloudPushPeriod), SimplexFbm<2>(pushed + float3(0.0, 0.0, 7.0), kCloudPushPeriod)) - 0.5;
		float2 at = uv + push * (gAerialPerspectiveData[gPushConstants.frameIndex][0].cloudShape.w * kCloudPush / float(cells));
		float heaps = max(CloudHeaps(at, cells, 11), kCloudSmallHeapShare * CloudHeaps(at, cells * 2, 13));
		float lift = CloudSpread(SimplexFbm<3>(p * 12.0 + 3.1, 12), kCloudTypeSpread);
		gRWTextures[SHADER_TYPES_CLOUD_WEATHER_RW_TEXTURE][id.xy] = float4(cover, type, heaps, lift);
	}
}

// the clouds' shape's settings (AerialPerspectiveData::cloudShape, cloudDetail; View > Environment > Environment... >
// Clouds > Shape): how far their formations are separate heaps rather than masses (0 to 1), the heaps' size (km between
// them) and height (km), their outlines' irregularity (0 to 1), how deep the billows cut a heap (the share of its
// height), the billows' size (km: the shape's tile), how much the finer noise erodes their edges (0 to 1), and their
// edges' softness (the density under which they fade)
struct CloudShape
{
	float formation;
	float heapSize;
	float heapHeight;
	float irregularity;
	float billows;
	float billowSize;
	float detail;
	float softness;
};

CloudShape CloudShapeOf(AerialPerspectiveData data)
{
	CloudShape shape;
	shape.formation = data.cloudShape.x;
	shape.heapSize = data.cloudShape.y;
	shape.heapHeight = data.cloudShape.z;
	shape.irregularity = data.cloudShape.w;
	shape.billows = data.cloudDetail.x;
	shape.billowSize = data.cloudDetail.y;
	shape.detail = data.cloudDetail.z;
	shape.softness = data.cloudDetail.w;
	return shape;
}

// the clouds' density at a point (km from the planet's center, the world's frame, +y up) at a height in their layer (0 at
// its base, 1 at its top), 0 to 1, as Schneider's Nubis's: the shape's billows, by a height's profile that rises about a
// base over kCloudBaseFade of the layer (as far below it as above) and falls to a top over it (1 - (h / top)^3, so that
// only a billow's strongest reach high; no higher than the layer), cut by a cover and scaled by it. the base is lifted
// over the layer's by the weather's a, up to kCloudBaseLift of the layer (kilometers across: clouds near each other have
// theirs at about one height, those farther apart not); in the profile's rise the strongest billows reach lowest, so that
// a base undulates with them rather than lying on a plane (over 4% of the layer from its own base, as it rose, the bases
// of all the clouds in the sky were one plane, seen as a straight line in the distance; a rise from the base up, rather
// than about it, took off the clouds' lowest band, and with it a few percent of the sky they covered toward the horizon).
// the cover and the top are between two formations', by the shape's formation:
// - masses (0): the cover is the coverage (AerialPerspectiveData::clouds' x) from half less to half more over the
//   weather's regions, the top the clouds' type's there (a share of the layer): formations kilometers across, widest at
//   their base.
// - heaps (1): a cloud is a heap's dome (CloudHeaps, where it rises over the cut of the coverage there, more or less by
//   kCloudCoverRegions over the weather's regions), its top the heaps' height times the root of how far it rises (an
//   ellipsoid's cap: tallest at its middle, rounded to its edges, over the flat base), by the type; the cover is full
//   (but for the billows' share, which is how deep they cut it) deep inside the dome and falls to none at its surface,
//   over kCloudHeapRim of rise.
//   the heaps' field is made pushed by the irregularity (see ComputeCloudNoise).
// toward the heaps the masses wear away where no heap stands and gather on those that do. with detail, eroded at their
// edges by the finer noise at two sizes (wisps at the bottom, billows above), before the cover's scale, so that it
// erodes as much of a thin cover's cloud as of a full one's. (a heap as a dome the billows only dented, as it was, was a
// smooth bun: the masses' recipe within it gives it their structure at every size.) each of the noises' Worley sums goes
// toward its mean where the march's steps (reach, km) are longer than half its cells, which they would sample as noise
// (grain over far clouds and fine shapes, each pixel's ray at its own offset): see CloudResolved. so the finest detail
// is there as far as the clouds' quality's steps resolve it
static const float kCloudCoverRegions = 0.5;
static const float kCloudHeapSpacing = SHADER_TYPES_CLOUD_WEATHER_TILE / float(kCloudHeapCellCount); // km, as they are made
static const float kCloudHeapRim = 0.2;
static const float kCloudBaseLift = 0.15;
static const float kCloudBaseFade = 0.12;

static const float kCloudFinerDetail = 3.1;
// (the finer's frame turned from the tile's, about an axis askew: a noise that tiles shows its period where its lattice
// lines up with itself across sizes, and with the view; the detail's tile is 4 of its coarsest cells for the same)
static const float3x3 kCloudFinerTurn = float3x3(0.7373, -0.5544, 0.3857, 0.6417, 0.7559, -0.1300, -0.2195, 0.3433, 0.9132);
static const float kCloudFinerShare = 0.35;
static const float kCloudWorleyMean = 0.48; // Worley's fractal sums', measured (0.476 to 0.494 by their cells a tile)
static const float3 kCloudOctaves = float3(0.625, 0.25, 0.125); // the Worley sums' shares of what they make
static const float3 kCloudShapeCells = float3(4.0, 8.0, 16.0); // the shape's g, b and a's cells a tile (their coarsest)
static const float3 kCloudDetailCells = float3(4.0, 8.0, 16.0); // the detail's r, g and b's

// how much of each of three noises of cells cells a tile (of tile km) steps of reach km resolve: all of it where a step is
// half a cell or less, none where it is a cell or more
float3 CloudResolved(float reach, float3 cells, float tile)
{
	return saturate(2.0 - reach * cells * (2.0 / tile));
}

float CloudDensity(AerialPerspectiveData data, float3 p, float height, bool detail, float reach, float wider = 0.0)
{
	CloudShape settings = CloudShapeOf(data);
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	float3 drifted = p - data.cloudPlace.xyz;
	float2 place = drifted.xz / SHADER_TYPES_CLOUD_WEATHER_TILE;
	Texture2D weatherMap = gTextures[SHADER_TYPES_CLOUD_WEATHER_TEXTURE];
	float4 weather = weatherMap.SampleLevel(wrap, place, 0.0);
	// the base (the middle of the profile's rise) and the point's height over it, shares of the layer
	float base = 0.5 * kCloudBaseFade + weather.a * kCloudBaseLift;
	float above = height - base;
	// the masses' cover and top (a share of the layer over the base)
	float cover = saturate(data.clouds.x + weather.r - 0.5);
	float top = lerp(0.25, 1.0, weather.g);
	// toward the heaps'
	if (settings.formation > 0.0)
	{
		float heaps = weatherMap.SampleLevel(wrap, place * (kCloudHeapSpacing / settings.heapSize), 0.0).b;
		float rise = max(heaps - CloudHeapCut(saturate(data.clouds.x + (weather.r - 0.5) * kCloudCoverRegions)), 0.0);
		// (its cover by how far inside the dome the point is: the heap's rise less what the dome's surface takes at this
		// height, so that a heap narrows as it rises and its sides lean in. by the rise alone, the same at every
		// height, a heap's sides stood straight up from its foot's outline)
		float tall = settings.heapHeight * lerp(0.5, 2.0, weather.g); // km
		float under = max(above, 0.0) * data.clouds.z / tall;
		cover = lerp(cover, (1.0 - settings.billows) * saturate((rise - under * under) / kCloudHeapRim), settings.formation);
		top = lerp(top, tall * sqrt(rise) / data.clouds.z, settings.formation);
	}
	float rise = saturate(above / max(min(top, 1.0 - base), 1e-4));
	float profile = smoothstep(-0.5 * kCloudBaseFade, 0.5 * kCloudBaseFade, above) * (1.0 - rise * rise * rise);
	if (!(cover * profile > 0.0))
		return 0.0;
	// (drifted with how far the billows have risen through the cloud as its height, AerialPerspectiveData::cloudPlace's y:
	// the noises rise, changing the cloud as they go through what bounds it, the weather's and the profile's)
	float4 shape = gCloudNoise[0].SampleLevel(wrap, drifted / settings.billowSize, 0.0);
	float3 worleys = lerp(kCloudWorleyMean, shape.gba, CloudResolved(reach, kCloudShapeCells, settings.billowSize));
	float billows = CloudRemap(shape.r, dot(worleys, kCloudOctaves) - 1.0, 1.0, 0.0, 1.0);
	// (cut at the cover and scaled by it, as Nubis's: cut alone, the thin cover's few billows over it left a little density
	// all over, and the long ways through the layer took it to a veil over the whole sky)
	// (wider: the cover that much fuller, for the march's search, which is after whether there is cloud about the point)
	float density = saturate(CloudRemap(billows * profile, 1.0 - saturate(cover + wider), 1.0, 0.0, 1.0));
	if (detail && density > 0.0)
	{
		// (the detail's noise at its tile's size and kCloudFinerDetail times finer, the finer kCloudFinerShare of it)
		float3 at = drifted / SHADER_TYPES_CLOUD_DETAIL_TILE;
		float3 seen = CloudResolved(reach, kCloudDetailCells, SHADER_TYPES_CLOUD_DETAIL_TILE);
		float3 seenFiner = CloudResolved(reach, kCloudDetailCells, SHADER_TYPES_CLOUD_DETAIL_TILE / kCloudFinerDetail);
		float coarser = kCloudWorleyMean;
		float finest = kCloudWorleyMean;
		if (seen.x > 0.0)
			coarser = dot(lerp(kCloudWorleyMean, gCloudNoise[1].SampleLevel(wrap, at, 0.0).rgb, seen), kCloudOctaves);
		if (seenFiner.x > 0.0)
			finest = dot(lerp(kCloudWorleyMean, gCloudNoise[1].SampleLevel(wrap, mul(kCloudFinerTurn, at) * kCloudFinerDetail + 0.37, 0.0).rgb, seenFiner), kCloudOctaves);
		float erosion = lerp(coarser, finest, kCloudFinerShare);
		erosion = lerp(erosion, 1.0 - erosion, saturate(above * 4.0));
		density = saturate(CloudRemap(density, erosion * settings.detail, 1.0, 0.0, 1.0));
	}
	density *= cover;
	// (its thinnest, below the softness, thinner still, so that a cloud's edge fades in over its fringe rather than reading
	// as a cutout's; a wide fade blurs the edges of clouds kilometers away, which are crisp)
	return density * smoothstep(0.0, max(settings.softness, 1e-3), density);
}

// where a ray (from origin, a unit direction) crosses a sphere around the planet's center: its two distances (the nearer
// first), false if it doesn't
bool CloudSphere(float3 origin, float3 direction, float radius, out float near, out float far)
{
	float b = dot(origin, direction);
	float c = dot(origin, origin) - radius * radius;
	float discriminant = b * b - c;
	near = 0.0;
	far = 0.0;
	if (discriminant < 0.0)
		return false;
	float root = sqrt(discriminant);
	near = -b - root;
	far = -b + root;
	return true;
}

// the clouds' phase: a strong forward lobe and a weak back one (water droplets' Mie, as two Henyey-Greenstein lobes), its
// asymmetries scaled by a share (the octaves' flattening, see CloudSunScattering)
float CloudHenyeyGreenstein(float cosine, float g)
{
	float g2 = g * g;
	return (1.0 - g2) / (4.0 * kPi * pow(max(1.0 + g2 - 2.0 * g * cosine, 1e-6), 1.5));
}

float CloudPhase(float cosine, float share)
{
	return lerp(CloudHenyeyGreenstein(cosine, 0.8 * share), CloudHenyeyGreenstein(cosine, -0.3 * share), 0.3);
}

// the sun's light a cloud scatters toward the eye at a point, per unit of the sun's light there and of what the cloud
// scatters, by the optical depths of cloud from the point toward the sun (toSun), away from it (away), above it (up) and
// below it (down), the sun's height (sunHeight: the sine of its elevation) and the cosine between the eye's ray and the
// sun: once, and kCloudScatteringOctaveCount - 1 times more, each half as strong, through half the depth toward the sun
// and by half the phase's asymmetries (Wrenninge's octaves): a cloud's inside is lit by its light scattered on, rather
// than black past its edge
static const uint kCloudScatteringOctaveCount = 3u;
// and the light diffused through it, which their exponentials lose in a thick cloud though it scatters without
// absorbing, as much more as it holds over what the octaves do: the diffusion approximation's, in transport depths
// (optical depths times 1 - g, kCloudTransport, g the phase's mean cosine: CloudPhase's lobes', 0.7 0.8 - 0.3 0.3. by
// droplets', 0.85, as it was, the light diffused three and a half times as deep, and the clouds were brighter than
// their path traced reference, ComputeCloudReference, by a third and more). the cloud about the point as a layer across the
// sun's way, lit on its face toward the sun, the point s deep from it and a from the other: with Marshak's boundaries,
// its fluence there is 4 E (a + 2/3) / (s + a + 4/3) and its flux on, away from the sun, E (4/3) / (s + a + 4/3), the
// radiance toward the eye (fluence + 3 flux cosine) / (4 pi), the flux's part only what is scattered (what comes
// straight from the sun, exp(-depth), is the octaves'): a thin cloud's edge lit from behind the eye sends back less than
// a thick body's, and the light falls across a cloud from its lit side to the other. the layer is no wider across the
// sun's way than the cloud from its top to its base (the width: theirs over the cosine of the sun's elevation), through
// which the light leaks out as it goes in: the fundamental mode across it, the fluence 4 sinh(k (a + 2/3)) / sinh(k (s +
// a + 4/3)), k pi over the width and its boundaries' 4/3 (by the layer alone, the light of a low sun went kilometres
// into a cloud, and the sun's light on the clouds was half again the reference's). and no less than the light its top
// takes (the sun's height of it) diffused down to the point, a layer's lit from above, 4 (d + 2/3) / (u + d + 4/3): deep
// in a wide cloud under a low sun, where the light from its side is gone, it is lit from above (by the side's alone,
// near black)
static const float kCloudTransport = 1.0 - 0.47;

float CloudSunScattering(float cosine, float toSun, float away, float up, float down, float sunHeight)
{
	float scattering = 0.0;
	float octaves = 0.0;
	float share = 1.0;
	for (uint octaveIt = 0; octaveIt < kCloudScatteringOctaveCount; octaveIt++)
	{
		float through = share * exp(-toSun * share);
		scattering += CloudPhase(cosine, share) * through;
		octaves += through;
		share *= 0.5;
	}
	float s = kCloudTransport * toSun;
	float a = kCloudTransport * away;
	float u = kCloudTransport * up;
	float d = kCloudTransport * down;
	float width = (u + d) / max(sqrt(max(1.0 - sunHeight * sunHeight, 0.0)), 0.05);
	float k = max(kPi / (width + 4.0 / 3.0), 1e-3);
	// (the sinhs' ratios by exponentials that fall, which a float holds however wide the cloud)
	float x = a + 2.0 / 3.0;
	float across = s + a + 4.0 / 3.0;
	float fall = exp(k * (x - across)) / (1.0 - exp(-2.0 * k * across));
	float fluence = 4.0 * fall * (1.0 - exp(-2.0 * k * x));
	float flux = max(4.0 / 3.0 * k * fall * (1.0 + exp(-2.0 * k * x)) - exp(-toSun), 0.0);
	float diffused = max(fluence + 3.0 * flux * cosine, max(sunHeight, 0.0) * 4.0 * (d + 2.0 / 3.0) / (u + d + 4.0 / 3.0));
	return scattering + max(diffused - octaves, 0.0) / (4.0 * kPi);
}

// the sky's light a cloud scatters toward the eye at a point, per unit of what it scatters, by the optical depths of
// cloud above the point (up) and below it (down): the diffusion approximation's in a layer lit on both faces, by the
// sky's upper half (above: its light's mean, cosine weighted) and its lower (below: the ground's), each by its share of
// the fluence as the sun's ((d + 2/3) / (u + d + 4/3) the upper's, the two shares together all of it), isotropic. a thin
// cloud has the sky's mean, as the light around was; a thick one's top the sky's above, and its base the ground's. (by
// the height in the layer, as it was, a cloud darkened toward its base whatever stood over it, and a billow's underside
// was lit as its top)
float3 CloudSkyScattering(float3 above, float3 below, float up, float down)
{
	float u = kCloudTransport * up;
	float d = kCloudTransport * down;
	return lerp(below, above, (d + 2.0 / 3.0) / (u + d + 4.0 / 3.0));
}

// the steps along a ray through the layer, as fine as the clouds' quality (AerialPerspectiveData::cloudQuality): looking
// for cloud by its density without the detail in steps as long as a share of the distance from the eye (its x) over
// kCloudFineShare (a cloud twice as far is half as large in the view; a count of steps over the way through the layer,
// as it was, made them hundreds of meters toward the horizon, longer than the billows), no shorter than its y's; where
// they find some, from the step before in steps kCloudFineShare as long, until kCloudEmptyStepCount of those find none
// (more than a coarse step's worth, so that a coarse step's cloud the detail erodes away is passed rather than found
// again), its z at most, the last eighth of them as long as it takes to reach the way's end (a ray along the tops of a
// field of clouds, from over them, ran out of steps in their thin fringe and let the ground's dark through in a line
// along them; every step at least as long as the way left over the steps left, as it was, made a ray toward the
// horizon's 0.3 km, a cloud's lit surface found anywhere within one: a comb along the shaded edges of far clouds), lit
// its w together. the farthest a ray goes (km: one along the horizon would cross hundreds), and the steps toward the sun
// from each point that has cloud (their lengths growing, to the layer's top)
static const float kCloudFineShare = 1.0 / 12.0;
// the pixels (of the frame, across) a noise's half cell is at least, where the steps are finer than that: finer, its
// shapes are smaller than the pixels that sample them, a pixel at a time every 16th frame: grain that crawls with the wind
static const float kCloudPixelReach = 1.5;
static const float kCloudSearchWider = 1.5; // the search's cover fuller by this, per the step's length over the billows' size
static const uint kCloudEmptyStepCount = 15u;
// the search's steps no longer than a ray's way through the layer over this: a way shorter than a few of its steps (from in
// the layer near its base or top, looking out of it) took two or three looks at it, and a wisp was found or missed by
// where they fell, each ray's own: holes in the clouds in the noise's diagonal pattern, slow to fill (a ray a pixel every
// 16th frame), from over the layer's base looking down
static const float kCloudSearchStepCount = 16.0;
static const float kCloudFarthestPath = 60.0;
static const uint kCloudSunStepCount = 6u;

// the optical depth of the clouds from a point (km from the planet's center) toward the sun (a unit vector) to their
// layer's top, by kCloudSunStepCount steps growing as the cubes (the first a 216th of the way, 23 m of 5 km), by the
// density with its detail as fine as each step resolves (the first steps all of it, so that a cloud's billows shade each
// other; the long ones the detail's mean: without it they took the thin of a cloud the detail erodes away for cloud, as
// the shadow's map did, see ComputeCloudShadow); the clouds where the planet's frame has moved over the ground (shift: the eye's place across it, km; see CloudMarch). (as the squares, the first
// step 0.14 km of 5, the billows 0.1 to 0.3 km across took no shade of their own: a cloud was shaded as a smooth heap)


float CloudDepthToSun(AerialPerspectiveData data, float3 p, float3 shift, float3 toSun, float bottom, float top)
{
	float near;
	float far;
	if (!CloudSphere(p, toSun, top, near, far) || !(far > 0.0))
		return 0.0;
	float way = min(far, kCloudFarthestPath * 0.25);
	float depth = 0.0;
	float previous = 0.0;
	for (uint stepIt = 0; stepIt < kCloudSunStepCount; stepIt++)
	{
		float along = way * pow(float(stepIt + 1u) / float(kCloudSunStepCount), 3.0);
		float3 at = p + toSun * (0.5 * (previous + along));
		float height = (length(at) - bottom) / (top - bottom);
		if (height >= 0.0 && height <= 1.0)
			depth += CloudDensity(data, at + shift, height, true, along - previous) * (along - previous);
		previous = along;
	}
	return depth * data.clouds.w;
}

// the clouds' volume (gCloudVolume): their density about the first view's eye and their columns' depths through it, for
// the light's lookups that reach farther than the billows (CloudLightAt: the cloud above a point and below it, and away
// from the sun), each a texture's lookup where the density's takes several of the noises'. in
// SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT levels about the eye, the finest first (their texels SHADER_TYPES_CLOUD_VOLUME_TEXEL
// km), each SHADER_TYPES_CLOUD_VOLUME_SIZE texels each way over the ground and SHADER_TYPES_CLOUD_VOLUME_LEVEL_SCALE times
// as far across as the one before, and SHADER_TYPES_CLOUD_VOLUME_BAND_COUNT bands up through the layer. its texels are the
// clouds' frame's (the world's less AerialPerspectiveData::cloudShadowPlace's xy, which the wind takes along), a level's
// those about the eye's place in it (cloudVolume's xy) snapped to its texels. a texel holds the density at its middle
// with the detail as fine as the texel resolves (see CloudDensity's reach), and the column's depths from the layer's base
// to the middle and from there to its top (km of density: optical depths over AerialPerspectiveData::clouds' w). a level
// is read to kCloudVolumeLevelReach of its half extent from the eye, blending into the next from kCloudVolumeLevelBlend
static const float kCloudVolumeLevelBlend = 0.7;
static const float kCloudVolumeLevelReach = 0.9;

// a level's texels (km across: the finest's times the scale's power, by products, which are exact, so that the kernel
// that makes the volume and the lookups take the same texels however their compilers fold them)
float CloudVolumeTexel(uint level)
{
	float texel = SHADER_TYPES_CLOUD_VOLUME_TEXEL;
	for (uint levelIt = 0; levelIt < level; levelIt++)
		texel *= SHADER_TYPES_CLOUD_VOLUME_LEVEL_SCALE;
	return texel;
}

// where a level's first texel's corner is in the clouds' frame (km)
float2 CloudVolumeCorner(AerialPerspectiveData data, uint level)
{
	float texel = CloudVolumeTexel(level);
	return (floor(data.cloudVolume.xy / texel) - float(SHADER_TYPES_CLOUD_VOLUME_SIZE / 2u)) * texel;
}

// a thread per column of the volume's levels (the levels side by side along x), made all of it when what it holds changes
// (the settings, the weather made again, the eye in another of the finest texels: the renderer's Cloud Volume pass): the
// density at the middle of each of its bands, from the layer's base up, at the place the march from the first view's eye
// looks it up (see CloudMarchFrom: the planet's frame keeps the eye over its pole, the noises are the world's), and the
// column's depths below and above each middle
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeCloudVolume(uint3 id : SV_DispatchThreadID)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	const uint size = SHADER_TYPES_CLOUD_VOLUME_SIZE;
	const uint bandCount = SHADER_TYPES_CLOUD_VOLUME_BAND_COUNT;
	uint level = id.x / size;
	uint2 texel = uint2(id.x % size, id.y);
	if (level >= SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT || texel.y >= size)
		return;
	float side = CloudVolumeTexel(level);
	float2 place = CloudVolumeCorner(data, level) + (float2(texel) + 0.5) * side;
	float2 fromEye = place - data.cloudVolume.xy;
	float2 world = place + data.cloudShadowPlace.xy;
	float bottom = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + data.clouds.y;
	float band = data.clouds.z / float(bandCount);
	float densities[bandCount];
	float sum = 0.0;
	[unroll]
	for (uint bandIt = 0; bandIt < bandCount; bandIt++)
	{
		float r = bottom + (float(bandIt) + 0.5) * band;
		float3 at = float3(world.x, sqrt(max(r * r - dot(fromEye, fromEye), 0.0)), world.y);
		densities[bandIt] = CloudDensity(data, at, (float(bandIt) + 0.5) / float(bandCount), true, side);
		sum += densities[bandIt];
	}
	float under = 0.0;
	[unroll]
	for (uint bandIt = 0; bandIt < bandCount; bandIt++)
	{
		float within = 0.5 * densities[bandIt] * band;
		under += within;
		gCloudVolumeImage[uint3(texel, level * bandCount + bandIt)] = float4(densities[bandIt], under, sum * band - under, 0.0);
		under += within;
	}
}

// the volume's level at a place (the clouds' frame, km) and a height in the layer (0 at its base, 1 at its top): the
// density, and the depths below and above (km of density), trilinearly; past the first band's middle or the last's,
// the depths go on by its density
float3 CloudVolumeLevel(AerialPerspectiveData data, uint level, float2 place, float height)
{
	const float bandCount = float(SHADER_TYPES_CLOUD_VOLUME_BAND_COUNT);
	float2 uv = (place - CloudVolumeCorner(data, level)) / (CloudVolumeTexel(level) * float(SHADER_TYPES_CLOUD_VOLUME_SIZE));
	float band = clamp(height * bandCount, 0.5, bandCount - 0.5);
	float w = (float(level) * bandCount + band) / (bandCount * float(SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT));
	float3 volume = gCloudVolume.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], float3(uv, w), 0.0).rgb;
	float beyond = (height * bandCount - band) * (data.clouds.z / bandCount);
	return float3(volume.x, max(volume.y + volume.x * beyond, 0.0), max(volume.z - volume.x * beyond, 0.0));
}

// the volume at a point (km from the planet's center; shift: the eye's place across the ground, km, see CloudMarch): the
// finest level that holds it, blended into the next toward its edge
float3 CloudVolumeAt(AerialPerspectiveData data, float3 p, float3 shift, float bottom, float top)
{
	float2 place = (p + shift).xz - data.cloudShadowPlace.xy;
	float height = (length(p) - bottom) / (top - bottom);
	float2 fromEye = abs(place - data.cloudVolume.xy);
	float away = max(fromEye.x, fromEye.y);
	const uint last = SHADER_TYPES_CLOUD_VOLUME_LEVEL_COUNT - 1u;
	for (uint level = 0; level < last; level++)
	{
		float reach = 0.5 * CloudVolumeTexel(level) * float(SHADER_TYPES_CLOUD_VOLUME_SIZE);
		if (away < reach * kCloudVolumeLevelReach)
		{
			float3 volume = CloudVolumeLevel(data, level, place, height);
			float next = smoothstep(reach * kCloudVolumeLevelBlend, reach * kCloudVolumeLevelReach, away);
			if (next > 0.0)
				volume = lerp(volume, CloudVolumeLevel(data, level + 1u, place, height), next);
			return volume;
		}
	}
	return CloudVolumeLevel(data, last, place, height);
}

// the optical depth of the clouds from a point (km from the planet's center) along a direction (a unit vector) to where
// it leaves their layer, no farther than reach (km), by count steps growing as the cubes, as CloudDepthToSun's, by the
// volume's density
float CloudVolumeDepthAlong(AerialPerspectiveData data, float3 p, float3 shift, float3 direction, float bottom, float top, uint count, float reach)
{
	float near;
	float far;
	if (!CloudSphere(p, direction, top, near, far) || !(far > 0.0))
		return 0.0;
	float way = far;
	if (CloudSphere(p, direction, bottom, near, far) && near > 0.0)
		way = near;
	way = min(way, reach);
	float depth = 0.0;
	float previous = 0.0;
	for (uint stepIt = 0; stepIt < count; stepIt++)
	{
		float share = float(stepIt + 1u) / float(count);
		float along = way * share * share * share;
		float3 at = p + direction * (0.5 * (previous + along));
		float height = (length(at) - bottom) / (top - bottom);
		if (height >= 0.0 && height <= 1.0)
			depth += CloudVolumeAt(data, at, shift, bottom, top).x * (along - previous);
		previous = along;
	}
	return depth * data.clouds.w;
}

// from each point lit the steps away from the sun through the volume (for the light diffused through the cloud, see
// CloudSunScattering), no farther than kCloudDiffusionReach (km): the light diffuses over a few transport depths, a
// kilometre or two of cloud
static const uint kCloudAwayStepCount = 3u;
static const float kCloudDiffusionReach = 2.0;

// the light a point of cloud (km from the planet's center) scatters toward the eye (cosine: between the eye's ray and the
// sun), per unit of what it scatters: the sun's (or the moon's) through the atmosphere and the cloud (CloudSunScattering:
// the cloud toward it by the density's steps, CloudDepthToSun, for the billows' shade; away from it, above and below by
// the volume, CloudVolumeAt) and the sky's (CloudSkyScattering, by the cloud above and below; above and below the sky's
// halves' light)
float3 CloudLightAt(AerialPerspectiveData data, float3 p, float3 shift, float cosine, float bottom, float top, float3 above, float3 below)
{
	float3 sun = data.sun.xyz;
	float r = length(p);
	float3 up = p / r;
	float3 volume = CloudVolumeAt(data, p, shift, bottom, top);
	float upDepth = volume.z * data.clouds.w;
	float downDepth = volume.y * data.clouds.w;
	float3 light = CloudSkyScattering(above, below, upDepth, downDepth);
	float3 sunLight = SkyTransmittance(gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], gSamplers[SHADER_TYPES_CLAMP_SAMPLER], r, dot(up, sun)) * SkySunVisible(p, sun) * data.sun.w;
	if (any(sunLight > 0.0))
	{
		float toSun = CloudDepthToSun(data, p, shift, sun, bottom, top);
		float away = CloudVolumeDepthAlong(data, p, shift, -sun, bottom, top, kCloudAwayStepCount, kCloudDiffusionReach);
		light += sunLight * CloudSunScattering(cosine, toSun, away, upDepth, downDepth, dot(up, sun));
	}
	return light;
}

// the clouds' shadow (docs/volumetrics-plan.md, step 7b): a map over the ground (SHADER_TYPES_CLOUD_SHADOW_TEXTURE) of what
// the layer lets through of the air's light (the sun's or the moon's, AerialPerspectiveData::sun), by where the light's
// ray leaves the layer's base: under the layer every point's ray toward the light passes all of it, from there, so the
// map is two dimensional (the planet's curve aside: flat over the tens of kilometers it holds). in
// SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT levels about the first view's eye, the finest first, each
// SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE times as far across as the one before (CloudShadowExtent), so that its texels are
// small where they are seen from near (one map over the weather's tile had them 29 m everywhere: blocks across the
// ground under the eye). a level's texels are the world's (km across the ground over its extent, repeating), each made
// for its place nearest the eye, so that the eye's moving moves nothing in it; past the last level's half extent, the
// clouds a tile over. the texel of each block of SHADER_TYPES_CLOUD_SHADOW_TURN each way whose turn it is in a frame (an
// order that spreads them: the frame's number's bits reversed, every other one each way)
uint2 CloudShadowTurn(uint frame)
{
	uint turn = reversebits(frame % (SHADER_TYPES_CLOUD_SHADOW_TURN * SHADER_TYPES_CLOUD_SHADOW_TURN)) >> 26u;
	return uint2((turn & 1u) | ((turn >> 1u) & 2u) | ((turn >> 2u) & 4u), ((turn >> 1u) & 1u) | ((turn >> 2u) & 2u) | ((turn >> 3u) & 4u));
}

// how far across a level of the map is (km)
float CloudShadowExtent(uint level)
{
	return SHADER_TYPES_CLOUD_WEATHER_TILE / pow(SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE, float(SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT - 1u - level));
}

// the light's direction the map is made along and read by: the light's, no lower than kCloudShadowLeastRise over the
// horizon (lower, its way through the layer is tens of kilometers, and its light on the ground next to none)
static const float kCloudShadowLeastRise = 0.08;
static const uint kCloudShadowStepCount = 32u;
// a level is read to kCloudShadowLevelReach of its half extent from the eye (the square about it), blending into the next
// from kCloudShadowLevelBlend: the margin past it is what the eye may move (a tenth of the half extent: 0.11 km at the
// finest) while a texel waits its turn, the texels across the level's edge from the eye being the other side's until then
static const float kCloudShadowLevelBlend = 0.7;
static const float kCloudShadowLevelReach = 0.9;
// how far about the eye the shadow's change is counted (km: see ComputeCloudShadow): the ground whose light the scene
// about the eye is lit by, and the shadows a few seconds of wind from it
static const float kCloudShadowNear = 0.3;

float3 CloudShadowDirection(float3 toLight)
{
	return normalize(float3(toLight.x, max(toLight.y, kCloudShadowLeastRise), toLight.z));
}

// what the layer lets through of the air's light at a level's texel: the texel's place (the clouds' frame's: the
// world's less AerialPerspectiveData::cloudShadowPlace, where the wind has taken them) nearest the levels' middle
// (cloudShadowMiddle: the first view's eye's place in the map) of those the level's extent apart, km across the
// ground (place: the world's, where the light's ray leaves the layer's base), and the layer's optical depth from its
// base toward the light in kCloudShadowStepCount steps, by the density with its detail, as fine as the steps resolve
float CloudShadowThrough(AerialPerspectiveData data, uint level, uint2 texel, out float2 place)
{
	float extent = CloudShadowExtent(level);
	float2 middle = data.cloudShadowMiddle.xy;
	place = (float2(texel) + 0.5) * (extent / float(SHADER_TYPES_CLOUD_SHADOW_SIZE));
	place = middle + (frac((place - middle) / extent + 0.5) - 0.5) * extent + data.cloudShadowPlace.xy;
	float bottom = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + data.clouds.y;
	float3 toLight = CloudShadowDirection(data.sun.xyz);
	float step = data.clouds.z / toLight.y / float(kCloudShadowStepCount);
	float depth = 0.0;
	for (uint stepIt = 0; stepIt < kCloudShadowStepCount; stepIt++)
	{
		float3 at = float3(place.x, bottom, place.y) + toLight * ((float(stepIt) + 0.5) * step);
		depth += CloudDensity(data, at, (at.y - bottom) / data.clouds.z, true, step);
	}
	return exp(-depth * step * data.clouds.w);
}

// a thread per texel of the levels made this frame, the levels side by side along x: a texel of each block in turn
// (CloudShadowTurn), or every texel where the map isn't whole (AerialPerspectiveData::cloudShadow's y: the first frame, a
// change of the clouds' settings, a jump of the light or of the eye). the layer's optical depth from its base toward the
// light in kCloudShadowStepCount steps, by the density with its detail, as fine as the steps resolve (see CloudDensity's
// reach: the detail's noises at their means where the steps are longer than their cells). without the detail, which
// erodes away the thin of a cloud, the shadows were those of clouds larger than the ones seen: sunlit ground under a
// clear sky toward the sun was in shadow (the user's report; against a march from each point of the ground, the map held
// shadow over a few times the ground the march did)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeCloudShadow(uint3 id : SV_DispatchThreadID)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	const uint size = SHADER_TYPES_CLOUD_SHADOW_SIZE;
	bool whole = data.cloudShadow.y > 0.0;
	uint across = whole ? size / SHADER_TYPES_CLOUD_SHADOW_TURN : size;
	uint level = id.x / across;
	uint2 texel = uint2(id.x % across, id.y);
	if (whole)
		texel = texel * SHADER_TYPES_CLOUD_SHADOW_TURN + CloudShadowTurn(data.frame);
	if (level >= SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT || texel.x >= size || texel.y >= size)
		return;
	float2 place;
	float through = CloudShadowThrough(data, level, texel, place);
	// how much the shadow changes about the eye as the wind takes it over the ground, for what follows it (the indirect
	// lighting's histories, see Renderer::myCloudShadowRate): what the finest level holds
	// SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH either side of a texel within kCloudShadowNear of the eye along the wind
	// (the shadow that was over it and the one that will be), summed for the host with the texels counted
	// (gGiStatistics, which it reads frames later). none while all of the map is made, nor without wind
	float2 wind = data.cloudMotion.xz;
	float speed = length(wind);
	float2 fromEye = place - data.cloudShadowPlace.xy - data.cloudShadowMiddle.xy; // (from the eye's place in the map: the ground about it)
	if (whole && level == 0u && speed > 0.0 && dot(fromEye, fromEye) < kCloudShadowNear * kCloudShadowNear)
	{
		int2 reach = int2(round(wind / speed * (SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH * float(size) / CloudShadowExtent(0u))));
		RWTexture2D<float4> finest = gRWTextures[SHADER_TYPES_CLOUD_SHADOW_RW_TEXTURE];
		float change = abs(finest[uint2(int2(texel) + reach + int(size)) % size].r - finest[uint2(int2(texel) - reach + int(size)) % size].r);
		InterlockedAdd(gGiStatistics[gPushConstants.frameIndex][SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW], uint(change * SHADER_TYPES_CLOUD_SHADOW_CHANGE_SCALE + 0.5));
		InterlockedAdd(gGiStatistics[gPushConstants.frameIndex][SHADER_TYPES_GI_STATISTIC_CLOUD_SHADOW + 1u], 1u);
	}
	gRWTextures[SHADER_TYPES_CLOUD_SHADOW_RW_TEXTURE + level][texel] = float4(through, 0.0, 0.0, 0.0);
}

// the texels that entered a level of the map at its seams this frame: the map is in the clouds' frame, through which
// the first view's eye goes (its own moving, and the wind's against it), and a texel is the place nearest the eye of
// those a level's extent apart, another one once the eye has passed the seam half an extent from it. a thread per
// texel of a band either side of each seam (AerialPerspectiveData::cloudShadow's z texels, as many as the eye went of
// the finest level's; a coarser level's fewer), per level and axis (the levels' bands side by side along x, the axes'
// within them): those whose place is another than last frame's are made now, so that a level holds what its lookups
// read however fast the eye or the wind goes (a share of the map a frame alone, a time lapse's shadows were the
// turns' texels' of a second's drift, a kilometre apart: a dither over the ground)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeCloudShadowSeam(uint3 id : SV_DispatchThreadID)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	const uint size = SHADER_TYPES_CLOUD_SHADOW_SIZE;
	uint band = uint(data.cloudShadow.z);
	if (band == 0u || id.y >= size)
		return;
	uint level = id.x / (4u * band);
	uint axis = (id.x % (4u * band)) / (2u * band);
	int beside = int(id.x % (2u * band)) - int(band);
	if (level >= SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT)
		return;
	float extent = CloudShadowExtent(level);
	float eye = data.cloudShadowMiddle.xy[axis];
	float went = data.cloudShadowPlace.zw[axis];
	int seam = int(floor(frac(eye / extent + 0.5) * float(size)));
	uint column = uint(seam + beside + int(size)) % size;
	float along = (float(column) + 0.5) * (extent / float(size));
	if (floor((along - eye) / extent + 0.5) == floor((along - (eye - went)) / extent + 0.5))
		return;
	uint2 texel = axis == 0u ? uint2(column, id.y) : uint2(id.y, column);
	float2 place;
	gRWTextures[SHADER_TYPES_CLOUD_SHADOW_RW_TEXTURE + level][texel] = float4(CloudShadowThrough(data, level, texel, place), 0.0, 0.0, 0.0);
}

// what the clouds let through of the air's light (from toLight, a unit vector) to a point (the world's, the scene's
// units) under their layer: the finest level that holds its place, blended into the next toward its edge; all of it in
// the layer or over it (not yet: the layer's part above the point)
float CloudShadowAt(AerialPerspectiveData data, float3 position, float3 toLight)
{
	if (!(data.cloudShadow.x > 0.0))
		return 1.0;
	float under = data.clouds.y - AerialPerspectiveAltitude(data, position.y); // km
	if (!(under > 0.0))
		return 1.0;
	float3 along = CloudShadowDirection(toLight);
	float km = data.metersPerUnit * 1e-3;
	float2 place = position.xz * km + along.xz * (under / along.y) - data.cloudShadowPlace.xy; // (the map's frame: the clouds')
	float2 fromEye = abs(place - data.cloudShadowMiddle.xy); // (from the levels' middle, the eye's place in the map)
	float away = max(fromEye.x, fromEye.y);
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	const uint last = SHADER_TYPES_CLOUD_SHADOW_LEVEL_COUNT - 1u;
	for (uint level = 0; level < last; level++)
	{
		float extent = CloudShadowExtent(level);
		float half = 0.5 * extent;
		if (away < half * kCloudShadowLevelReach)
		{
			float shadow = gTextures[SHADER_TYPES_CLOUD_SHADOW_TEXTURE + level].SampleLevel(wrap, place / extent, 0.0).r;
			float next = smoothstep(half * kCloudShadowLevelBlend, half * kCloudShadowLevelReach, away);
			if (next > 0.0)
				shadow = lerp(
					shadow,
					gTextures[SHADER_TYPES_CLOUD_SHADOW_TEXTURE + level + 1u].SampleLevel(wrap, place / (extent * SHADER_TYPES_CLOUD_SHADOW_LEVEL_SCALE), 0.0).r,
					next);
			return shadow;
		}
	}
	return gTextures[SHADER_TYPES_CLOUD_SHADOW_TEXTURE + last].SampleLevel(wrap, place / SHADER_TYPES_CLOUD_WEATHER_TILE, 0.0).r;
}

// the clouds' shadow in the air and the fog, their shafts (and the fog's light from the ground under them, see
// FogAround): CloudShadowAt where Light Shafts are on (AerialPerspectiveData::cloudShafts), else none, as the scene's
// shadow views' shafts go by them
float CloudShaftAt(AerialPerspectiveData data, float3 position, float3 toLight)
{
	return data.cloudShafts != 0u ? CloudShadowAt(data, position, toLight) : 1.0;
}

// how many frames the clouds' shadow at a place (the world's, the scene's units) takes to change by
// kCloudShadowFollowChange of the air's light as the wind takes it over the place (AerialPerspectiveData::cloudMotion,
// a frame's drift): by what the map holds SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH (km) either side of it along the wind,
// the shadow that was there and the one that will be (wider than a frame's drift: what keeps a place's indirect light
// gathers it from that far around, and the map's texels are metres across); kCloudShadowStill where it doesn't change
// (no shadow, no wind, an even one). what keeps light over frames at a place (the surface cache's entries, the near
// field's pixels) holds no more frames than these: it follows a shadow's edge as it passes, and keeps its whole
// history everywhere else, and under an overcast or a clear sky. a cloud's edge at 10 m/s and 60 frames a second: 60
static const float kCloudShadowFollowChange = 0.25;
static const float kCloudShadowStill = 65535.0;
float CloudShadowFrames(AerialPerspectiveData data, float3 position)
{
	// (its way this frame's, its pace the frames' usual one, AerialPerspectiveData::cloudShadow's w: by one frame's,
	// a long frame cut every history under a shadow's edge)
	// (none where the pipeline is specialized without the clouds, SHADER_TYPES_LAYERS_CLOUDS)
	if (Skipped(SHADER_TYPES_LAYERS_CLOUDS))
		return kCloudShadowStill;
	float2 drift = data.cloudMotion.xz;
	float speed = data.cloudShadow.w;
	if (!(data.cloudShadow.x > 0.0) || !(speed > 0.0) || !any(drift != 0.0))
		return kCloudShadowStill;
	const float kReach = SHADER_TYPES_CLOUD_SHADOW_FOLLOW_REACH;
	float3 reach = float3(drift.x, 0.0, drift.y) * (kReach / (length(drift) * data.metersPerUnit * 1e-3));
	float change = abs(CloudShadowAt(data, position + reach, data.sun.xyz) - CloudShadowAt(data, position - reach, data.sun.xyz));
	return min(kCloudShadowFollowChange * 2.0 * kReach / (speed * max(change, 1e-6)), kCloudShadowStill);
}

// what the clouds let through along a pixel's ray (from the eye of view, a unit direction) of the sun's or the moon's
// disk behind them, by all of their optical depth along it in kCloudDiskStepCount steps: the march (CloudMarch) holds a
// cloud opaque past a hundredth let through, and its image is a ray per 4x4 pixels kept over frames, while a disk shows
// through a thousand times less. for the few pixels on a disk (see BackdropRadiance)
static const uint kCloudDiskStepCount = 48u;

float CloudDiskTransmittance(AerialPerspectiveData data, ViewData view, float3 ray)
{
	if (!(data.clouds.x > 0.0))
		return 1.0;
	float3 origin;
	float bottom;
	float top;
	float start;
	float end;
	if (!CloudSpan(data, view.eyePosition.xyz, ray, origin, bottom, top, start, end))
		return 1.0;
	float3 shift = float3(view.eyePosition.x, 0.0, view.eyePosition.z) * (data.metersPerUnit * 1e-3);
	float step = (end - start) / float(kCloudDiskStepCount);
	float depth = 0.0;
	for (uint stepIt = 0; stepIt < kCloudDiskStepCount; stepIt++)
	{
		float3 p = origin + ray * (start + (float(stepIt) + 0.5) * step);
		depth += CloudDensity(data, p + shift, (length(p) - bottom) / (top - bottom), true, step);
	}
	return exp(-depth * step * data.clouds.w);
}

// where a ray from an eye (its position, the scene's; a unit direction) passes through the clouds' layer: from start to
// end (km, no farther than kCloudFarthestPath), with the planet's center under the eye (origin, km: the planet's frame
// keeps the eye over its pole) and the layer's spheres' radii (bottom, top); false where it doesn't (from under the
// layer, a ray that meets the ground first)
bool CloudSpan(AerialPerspectiveData data, float3 eyePosition, float3 ray, out float3 origin, out float bottom, out float top, out float start, out float end)
{
	const float radius = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	origin = float3(0.0, radius + AerialPerspectiveAltitude(data, eyePosition.y), 0.0);
	bottom = radius + data.clouds.y;
	top = bottom + data.clouds.z;
	start = 0.0;
	end = 0.0;
	float eye = length(origin);
	float innerNear;
	float innerFar;
	float outerNear;
	float outerFar;
	bool inner = CloudSphere(origin, ray, bottom, innerNear, innerFar);
	if (!CloudSphere(origin, ray, top, outerNear, outerFar))
		return false;
	if (eye < bottom)
	{
		// under the layer: from where it leaves the inner sphere to where it leaves the outer, unless the planet is first
		float ground = SkySphere(origin, ray, radius);
		if (ground >= 0.0 && ground < innerFar)
			return false;
		start = innerFar;
		end = outerFar;
	}
	else if (eye < top)
		end = inner && innerNear > 0.0 ? innerNear : outerFar;
	else
	{
		start = outerNear;
		end = inner && innerNear > 0.0 ? innerNear : outerFar;
	}
	end = min(end, start + kCloudFarthestPath);
	return end > start && start >= 0.0;
}

// how far (km) what was drawn at a place of view (local: 0 to 1 across its viewport) is from its eye, by its depth
// (reversed); kCloudNothingDrawn where nothing was
static const float kCloudNothingDrawn = 1e30;

float CloudSurfaceDistance(AerialPerspectiveData data, ViewData view, float2 local, float depth)
{
	if (!(depth > 0.0))
		return kCloudNothingDrawn;
	float4 world = mul(view.inverseViewProjection, float4(local * 2.0 - 1.0, depth, 1.0));
	return length(world.xyz / world.w - view.eyePosition.xyz) * data.metersPerUnit * 1e-3;
}

// what a ray (from an eye, its position the scene's; a unit direction) passes through of the clouds: the light they add
// (rgb, without the air in front of them), what they let through of what is behind (a), and their mean distance (km, by
// what each step adds; 0 where there are none), marched through their layer in steps offset by a share of one (offset's
// x), lit several together at a point of one of them (by offset's y: a step as likely as what it adds, and within it as
// likely as the light it adds comes from there, deeper in a dense step, less; at its start, a step deep in a dense cloud
// would take the light of its inside for its edge's; the march toward the sun is most of a step's cost) by the sun's
// light (the sun's or the moon's through the atmosphere and the cloud about the point) and the sky's above and below
// (CloudLightAt), as finely as quality (as AerialPerspectiveData::cloudQuality); nothing below the horizon. what was
// drawn (surface: its distance, km) within the layer or past where the ray enters it ends the march there (pixelAngle:
// the angle between the view's neighbouring pixels' rays there, radians); what stands nearer is in front of the clouds,
// which the composite doesn't lay over it (CloudsOverSurface)
float4 CloudMarchFrom(AerialPerspectiveData data, float3 eyePosition, float3 ray, float2 offset, float surface, float pixelAngle, float4 quality, out float distance)
{
	distance = 0.0;
	float3 origin;
	float bottom;
	float top;
	float start;
	float end;
	if (!CloudSpan(data, eyePosition, ray, origin, bottom, top, start, end))
		return float4(0.0, 0.0, 0.0, 1.0);
	if (surface > start)
		end = min(end, surface);
	// (the clouds are where the eye is across the ground: km)
	float3 shift = float3(eyePosition.x, 0.0, eyePosition.z) * (data.metersPerUnit * 1e-3);
	float cosine = dot(ray, data.sun.xyz);
	// (the sky's light from above and below: the irradiance a white surface facing up or down reflects, the halves'
	// cosine weighted means, by the clear sky's coefficients, without what the clouds change of them, see
	// ComputeCloudIrradiance; the basis at the zenith and the nadir, which the environment's turning about the vertical
	// keeps)
	float3 even = gEnvironment[0].irradiance[0].rgb * 0.282095 - gEnvironment[0].irradiance[6].rgb * 0.315392 - gEnvironment[0].irradiance[8].rgb * 0.546274;
	float3 odd = gEnvironment[0].irradiance[1].rgb * 0.488603;
	float3 above = max(even + odd, 0.0) * gPushConstants.environmentIntensity;
	float3 below = max(even - odd, 0.0) * gPushConstants.environmentIntensity;
	float3 light = 0.0;
	float transmittance = 1.0;
	float distanceSum = 0.0;
	float weightSum = 0.0;
	// (how finely: as AerialPerspectiveData::cloudQuality)
	float stepRate = quality.x;
	float nearStep = quality.y;
	uint stepCount = uint(quality.z);
	uint litStepCount = uint(quality.w);
	uint closingStepCount = stepCount / 8u;
	float longestSearch = max((end - start) / kCloudSearchStepCount, nearStep);
	float along = start + min(max(start * stepRate, nearStep) / kCloudFineShare, longestSearch) * offset.x;
	bool inside = false;
	uint emptyCount = 0;
	float searched = start; // as far as the fine steps have been
	// (the density at the last step and how far back it is: a step adds the cloud between it and the last, at their mean)
	float densityBehind = 0.0;
	float behind = 0.0;
	// (the steps lit together: what they add, and the point one of them is lit at, each as likely as what it adds)
	float groupWeight = 0.0;
	float3 groupAt = 0.0;
	uint groupCount = 0;
	float pick = offset.y;
	for (uint stepIt = 0; stepIt < stepCount && along < end; stepIt++)
	{
		float3 p = origin + ray * along;
		float height = (length(p) - bottom) / (top - bottom);
		// (the last steps reach the way's end, however long)
		uint left = stepCount - stepIt;
		float least = left <= closingStepCount ? (end - along) / float(left) : 0.0;
		float fine = max(along * stepRate, nearStep);
		float coarse = min(fine / kCloudFineShare, max(longestSearch, fine));
		if (!inside)
		{
			// (looking for cloud: back a step where there is some, to take it from its edge, no farther than the fine steps
			// have been. with a cover fuller by the step's length over the billows' size: at the cover's own, a fringe or
			// a small cloud thinner than a step was found or missed by where the steps fell, each ray's own, and the
			// clouds' edges were hatched with the rays that missed them)
			if (CloudDensity(data, p + shift, height, false, coarse, kCloudSearchWider * coarse / data.cloudDetail.y) > 0.0)
			{
				inside = true;
				emptyCount = 0;
				densityBehind = 0.0;
				behind = 0.0;
				along = max(along - coarse, searched);
			}
			else
				along += max(coarse, least);
			continue;
		}
		float step = max(fine, least);
		// (its noises as fine as the steps and the pixels resolve: kCloudPixelReach pixels across there, at least)
		float density = CloudDensity(data, p + shift, height, true, max(step, along * pixelAngle * kCloudPixelReach));
		// (the cloud between the last step and this one at the mean of their densities, a line between them: at this
		// step's alone, a wisp a step or two deep was there or not by where the steps fell, each ray's own: grain)
		float between = 0.5 * (densityBehind + density);
		bool opaque = false;
		if (between > 1e-3 && behind > 0.0)
		{
			float extinction = between * data.clouds.w; // per km
			float through = exp(-extinction * behind);
			// (what the step scatters toward the eye: its source over its depth, the cloud's albedo 1)
			float weight = transmittance * (1.0 - through);
			groupWeight += weight;
			pick = frac(pick + 0.6180339887);
			if (pick * groupWeight < weight)
			{
				// (within the step by the light's share that comes from each depth, exp(-extinction x), from its near end)
				float within = frac(pick * groupWeight / weight * 7.0 + offset.y);
				groupAt = p + ray * (-log(1.0 - within * (1.0 - through)) / extinction - behind);
			}
			groupCount++;
			distanceSum += (along - 0.5 * behind) * weight;
			weightSum += weight;
			transmittance *= through;
			// (and opaque past that: the sun's disk is a hundred thousand times as bright as a cloud, and a hundredth of it
			// would show through)
			opaque = transmittance < 0.01;
		}
		if (density > 1e-3)
			emptyCount = 0;
		else if (++emptyCount >= kCloudEmptyStepCount)
		{
			inside = false;
			searched = along + step;
		}
		if (groupCount > 0u && (groupCount >= litStepCount || opaque || !inside))
		{
			light += groupWeight * CloudLightAt(data, groupAt, shift, cosine, bottom, top, above, below);
			groupWeight = 0.0;
			groupCount = 0u;
		}
		if (opaque)
		{
			transmittance = 0.0;
			break;
		}
		densityBehind = density;
		behind = step;
		along += step;
	}
	// (the steps not yet lit, where the way or the steps ended)
	if (groupCount > 0u)
	{
		light += groupWeight * CloudLightAt(data, groupAt, shift, cosine, bottom, top, above, below);
	}
	if (!(weightSum > 0.0))
		return float4(0.0, 0.0, 0.0, 1.0);
	distance = distanceSum / weightSum;
	return float4(light, transmittance);
}

// a view's pixel's ray's (its place in the view's viewport local, of the view index'th view): CloudMarchFrom its eye as
// finely as the clouds' quality, with the air in front from the aerial perspective's volume at the clouds' mean distance
// (the light they add seen through it, the air's own where they hide what is behind), the air alone (AerialPerspectiveAirAt):
// the composite lays the fog in front of them per pixel, as over the backdrop (CloudsOver)
float4 CloudMarch(AerialPerspectiveData data, ViewData view, float3 ray, float2 local, uint viewIndex, float2 offset, float surface, float pixelAngle, out float distance)
{
	float4 clouds = CloudMarchFrom(data, view.eyePosition.xyz, ray, offset, surface, pixelAngle, data.cloudQuality, distance);
	if (!(distance > 0.0))
		return clouds;
	float3 airLight;
	float3 airTransmittance;
	AerialPerspectiveAirAt(data, local, viewIndex, view.eyePosition.xyz, ray, distance * 1e3 / data.metersPerUnit, airLight, airTransmittance);
	return float4(airTransmittance * clouds.rgb + (1.0 - clouds.a) * airLight, clouds.a);
}

// the pixel of each block of SHADER_TYPES_CLOUD_DOWNSCALE by SHADER_TYPES_CLOUD_DOWNSCALE (4x4) whose turn it is in a
// frame: the frame's ray of the block goes through it (ComputeClouds), and its image takes it (ComputeCloudsResolve). the
// 16 in turn, in an order that spreads them
static const uint kCloudTurnCount = SHADER_TYPES_CLOUD_DOWNSCALE * SHADER_TYPES_CLOUD_DOWNSCALE;

uint2 CloudTurn(uint frame)
{
	const uint kOrder[kCloudTurnCount] = {0u, 10u, 2u, 8u, 5u, 15u, 7u, 13u, 1u, 11u, 3u, 9u, 4u, 14u, 6u, 12u};
	uint turn = kOrder[frame % kCloudTurnCount];
	return uint2(turn % SHADER_TYPES_CLOUD_DOWNSCALE, turn / SHADER_TYPES_CLOUD_DOWNSCALE);
}

// the nearest a ray from an eye (its position, the scene's) may enter the clouds' layer (CloudSpan's start), km: the
// layer's base above it, its top below it; none within it
float CloudLayerNearest(AerialPerspectiveData data, float3 eyePosition)
{
	float altitude = AerialPerspectiveAltitude(data, eyePosition.y);
	return max(max(data.clouds.y - altitude, altitude - (data.clouds.y + data.clouds.z)), 0.0);
}

// a ray is marched where a pixel the resolve filters it into (those within kCloudSkipReach pixels of the ray's own each
// way, see ComputeCloudsResolve) shows what is as far as the clouds' layer may start or past it (CloudLayerNearest, less
// kCloudSkipMargin of it for the spheres' rounding: or nothing drawn), which only those show the clouds over
// (CloudsOverSurface); the others, a street's walls and ground below a sky the layer's base is a kilometer or two up, are
// left out (their distance -1). marched, as each was, they were half of the Clouds pass's time in Bistro: rays for no
// pixel but the history's, which the resolve now leaves without (see there). the group's rays' pixels and those about them
// as cells of kCloudSkipCellSide pixels each way, from kCloudSkipReach before its first ray's, a row's in a word's bits
// (gCloudFarCells): whether any of a cell's shows that far
static const uint kCloudGroupSide = 8u;
static const int kCloudSkipReach = 6;
static const float kCloudSkipMargin = 0.05;
static const uint kCloudSkipCellSide = 2u;
static const uint kCloudSkipCellCount =
	((kCloudGroupSide - 1u) * SHADER_TYPES_CLOUD_DOWNSCALE + 2u * uint(kCloudSkipReach)) / kCloudSkipCellSide; // each way
groupshared uint gCloudFarCells[kCloudSkipCellCount];

// whether a pixel shows what is as far as the clouds' layer may start or past it (see kCloudSkipReach): false past the
// frame or the views
bool CloudPixelFar(AerialPerspectiveData data, int2 pixel, uint2 frameSize)
{
	uint index;
	if (any(pixel < 0) || any(pixel >= int2(frameSize)) || !ViewIndexAt(pixel, index))
		return false;
	float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(pixel, 0)).r;
	if (!(depth > 0.0))
		return true;
	ViewData view = gViewData[gPushConstants.frameIndex][index];
	float2 local = (float2(pixel) + 0.5 - view.viewport.xy) / view.viewport.zw;
	return CloudSurfaceDistance(data, view, local, depth) >= CloudLayerNearest(data, view.eyePosition.xyz) * (1.0 - kCloudSkipMargin);
}

// the frame's rays through the clouds (SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE: their light and what they let through, and their
// mean distance): a thread per block of the frame's pixels, its ray through the pixel whose turn it is (CloudTurn), at a
// point within it that moves each time its turn comes (the R2 sequence), so that the image's history gathers the pixel
// rather than a point of it (the upscaler's jitter, 8 points at the output's size, was at the same one every 16th frame),
// to what was drawn there (the main depth); its steps offset by interleaved gradient noise turned by the golden ratio, and
// the points they are lit at by the plastic number's (see CloudMarch). where no pixel about it shows that far, none
// (kCloudSkipReach)
[shader("compute")]
[numthreads(kCloudGroupSide, kCloudGroupSide, 1)]
void ComputeClouds(uint3 id : SV_DispatchThreadID, uint3 groupId : SV_GroupID, uint3 groupThreadId : SV_GroupThreadID, uint groupIndex : SV_GroupIndex)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	RWTexture2D<float4> rays = gRWTextures[SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE];
	RWTexture2D<float4> distances = gRWTextures[SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE + 1u];
	uint2 size;
	rays.GetDimensions(size.x, size.y);
	uint2 frameSize;
	gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].GetDimensions(frameSize.x, frameSize.y);
	uint2 turn = CloudTurn(data.frame);
	// (the cells' far pixels, every thread of the group through the barriers)
	if (groupIndex < kCloudSkipCellCount)
		gCloudFarCells[groupIndex] = 0u;
	GroupMemoryBarrierWithGroupSync();
	int2 cellOrigin = int2(groupId.xy * kCloudGroupSide * SHADER_TYPES_CLOUD_DOWNSCALE + turn) - kCloudSkipReach;
	for (uint cellIt = groupIndex; cellIt < kCloudSkipCellCount * kCloudSkipCellCount; cellIt += kCloudGroupSide * kCloudGroupSide)
	{
		uint2 cell = uint2(cellIt % kCloudSkipCellCount, cellIt / kCloudSkipCellCount);
		bool far = false;
		for (uint pixelIt = 0; pixelIt < kCloudSkipCellSide * kCloudSkipCellSide && !far; pixelIt++)
			far = CloudPixelFar(data, cellOrigin + int2(cell * kCloudSkipCellSide + uint2(pixelIt % kCloudSkipCellSide, pixelIt / kCloudSkipCellSide)), frameSize);
		if (far)
			InterlockedOr(gCloudFarCells[cell.y], 1u << cell.x);
	}
	GroupMemoryBarrierWithGroupSync();
	if (id.x >= size.x || id.y >= size.y)
		return;
	uint2 pixel = id.xy * SHADER_TYPES_CLOUD_DOWNSCALE + turn;
	// (the ray's pixels' cells: from its own less the reach to its own plus it, each way)
	const uint kRayCellCount = 2u * uint(kCloudSkipReach) / kCloudSkipCellSide;
	uint firstCell = groupThreadId.x * SHADER_TYPES_CLOUD_DOWNSCALE / kCloudSkipCellSide;
	uint farCells = 0u;
	for (uint rowIt = 0; rowIt < kRayCellCount; rowIt++)
		farCells |= gCloudFarCells[groupThreadId.y * SHADER_TYPES_CLOUD_DOWNSCALE / kCloudSkipCellSide + rowIt] >> firstCell;
	if ((farCells & ((1u << kRayCellCount) - 1u)) == 0u)
	{
		rays[id.xy] = float4(0.0, 0.0, 0.0, 1.0);
		distances[id.xy] = float4(-1.0, 0.0, 0.0, 0.0);
		return;
	}
	ViewData view;
	uint viewIndex;
	if (!ViewAt(int2(pixel), view, viewIndex))
	{
		rays[id.xy] = float4(0.0, 0.0, 0.0, 1.0);
		distances[id.xy] = float4(0.0, 0.0, 0.0, 0.0);
		return;
	}
	gShadingViewId = viewIndex;
	float2 within = frac(float(data.frame / kCloudTurnCount) * float2(0.7548776662, 0.5698402910) + 0.5);
	float2 local = (float2(pixel) + within - view.viewport.xy) / view.viewport.zw;
	// (the view's rays without the upscaler's jitter: the image is the same pixels' every frame, see ComputeCloudsResolve)
	float3 ray = ViewRay(view, local * 2.0 - 1.0 + view.jitter.xy);
	float surface = CloudSurfaceDistance(data, view, local, gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(pixel, 0)).r);
	// (the steps' offset and the points they are lit at: interleaved gradient noise by the pixel, so that neighbours'
	// differ evenly, turned each time the pixel's turn comes by the golden ratio and the plastic number's, so that what
	// its history gathers is spread evenly too. by the block and the frame, as it was, a block's rows' pixels held
	// offsets close to each other's (the frames of their turns' apart by the golden ratio's multiples): the march's
	// slices showed as stripes 4 pixels apart up the image)
	float2 noise = float2(
		frac(52.9829189 * frac(dot(float2(pixel), float2(0.06711056, 0.00583715)))),
		frac(52.9829189 * frac(dot(float2(pixel) + float2(37.0, 17.0), float2(0.06711056, 0.00583715)))));
	float turns = float((data.frame / kCloudTurnCount) % 1024u);
	float pixelAngle = length(ViewRay(view, (local + float2(1.0 / view.viewport.z, 0.0)) * 2.0 - 1.0 + view.jitter.xy) - ray);
	float distance;
	rays[id.xy] = CloudMarch(data, view, ray, local, viewIndex, frac(noise + turns * float2(0.6180339887, 0.7548776662)), surface, pixelAngle, distance);
	distances[id.xy] = float4(distance, 0.0, 0.0, 0.0);
}

// the clouds' image (SHADER_TYPES_CLOUD_RW_TEXTURE + AerialPerspectiveData::historySlot), at the frame's size: a thread per
// pixel. each keeps its history, and the pixel whose turn it is takes its block's ray into it by kCloudRayShare, so that
// the image holds the clouds at every pixel (as Schneider's Nubis does: a ray a block, blended in a block's image as
// before, blurred the clouds over 8 pixels); without history, the rays about the pixel, filtered. the history is where
// the clouds the pixel sees were in the last frame's view (at the rays' mean distance about it: as the eye moves, nearer
// clouds move across the view more than far ones), and within what the rays about it (3x3 of them) see now, so that what
// the reprojection missed or what changed (a cloud seen through from a new place, a setting) isn't kept for the frames
// until each pixel's turn comes round (fast turns and flights left brighter and darker patches, fading slowly). the
// wind's drift is left to that range: followed, a few hundredths of a pixel a frame, the history was filtered again every
// frame and blurred between each pixel's turns, a comb along the clouds' edges; but for a drift that carries the clouds
// half a pixel a frame or more (AerialPerspectiveData::cloudMotion's w: a time lapse's), which the history follows as
// it does the view's moving: left, each pixel held the clouds of its own last turn, streaks as long as a turn's drift
static const float kCloudRayShare = 0.25;
// a pixel's clouds where none of its rays was marched and it has no history (see kCloudSkipReach)
static const float4 kCloudUnknown = float4(0.0, 0.0, 0.0, -1.0);

[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeCloudsResolve(uint3 id : SV_DispatchThreadID)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	RWTexture2D<float4> image = gRWTextures[SHADER_TYPES_CLOUD_RW_TEXTURE + data.historySlot];
	uint2 size;
	image.GetDimensions(size.x, size.y);
	if (id.x >= size.x || id.y >= size.y)
		return;
	uint2 pixel = id.xy;
	ViewData view;
	uint viewIndex;
	if (!ViewAt(int2(pixel), view, viewIndex))
	{
		image[pixel] = float4(0.0, 0.0, 0.0, 1.0);
		return;
	}
	// (the rays went through the turn's pixel of each block: a ray's texel is about the pixel (t * downscale + turn)'s
	// middle)
	Texture2D rays = gTextures[SHADER_TYPES_CLOUD_RAYS_TEXTURE];
	Texture2D distances = gTextures[SHADER_TYPES_CLOUD_RAYS_TEXTURE + 1u];
	uint2 raysSize;
	rays.GetDimensions(raysSize.x, raysSize.y);
	uint2 turn = CloudTurn(data.frame);
	bool own = all(pixel % SHADER_TYPES_CLOUD_DOWNSCALE == turn);
	float2 about = (float2(pixel) - float2(turn)) / float(SHADER_TYPES_CLOUD_DOWNSCALE) + 0.5;
	// (the rays about the pixel, 3x3 of them, that went through its view: their light by a tent (the bilinear filter's
	// weights), the range of what they see, and their clouds' distance, by the tent over those that have some. a view
	// whose size isn't a multiple of the downscale has rays in its last blocks whose turn's pixel is past its edge,
	// where no view is (no cloud, all let through) or the next one: filtered with the rest, as the sampler did, they
	// blended the sky into the pixels at the edge, which the view turning took into the history as lines of a pixel,
	// fading as the turns came round)
	int2 nearest = int2(floor(about));
	// (the texels whose ray's pixel, t * downscale + turn, is in the view, each way: from first to last)
	int2 first = max(int2(ceil((view.viewport.xy - float2(turn)) / float(SHADER_TYPES_CLOUD_DOWNSCALE))), int2(0, 0));
	int2 last = min(int2(ceil((view.viewport.xy + view.viewport.zw - float2(turn)) / float(SHADER_TYPES_CLOUD_DOWNSCALE))) - 1, int2(raysSize) - 1);
	float4 low = 1e30;
	float4 high = -1e30;
	float4 raySum = 0.0;
	float tentSum = 0.0;
	float distanceSum = 0.0;
	float weightSum = 0.0;
	for (int y = -1; y <= 1; y++)
		for (int x = -1; x <= 1; x++)
		{
			int2 texel = nearest + int2(x, y);
			int2 at = clamp(texel, first, last);
			float4 ray = rays.Load(int3(at, 0));
			float distance = distances.Load(int3(at, 0)).r;
			// (and was marched: see kCloudSkipReach)
			bool through = all(texel >= first) && all(texel <= last) && distance >= 0.0;
			low = through ? min(low, ray) : low;
			high = through ? max(high, ray) : high;
			float2 tent = max(1.0 - abs(float2(texel) + 0.5 - about), 0.0);
			float share = through ? tent.x * tent.y : 0.0;
			raySum += ray * share;
			tentSum += share;
			float weight = distance > 0.0 ? share : 0.0;
			distanceSum += distance * weight;
			weightSum += weight;
		}
	// (the pixel whose turn it is: its own ray, the tent's alone. none: a pixel whose rays were all left out, which shows
	// what is nearer than the layer, as every pixel within a few of it does (kCloudSkipReach), so that the composite's
	// filter never reads it; the clouds there are unknown, kept so (kCloudUnknown) where it has no history, which a
	// pixel's history read from there then isn't either)
	bool known = tentSum > 0.0;
	float4 current = known ? raySum / tentSum : kCloudUnknown;
	float4 clouds = current;
	if (data.cloudPlace.w > 0.0 && view.previousEyePosition.w > 0.0)
	{
		float2 local = (float2(pixel) + 0.5 - view.viewport.xy) / view.viewport.zw;
		float3 ray = ViewRay(view, local * 2.0 - 1.0 + view.jitter.xy);
		// (the clouds' point from the last frame's eye: at infinity, where none are about; and where the wind had it
		// then, where the history follows the drift, AerialPerspectiveData::cloudMotion's w: a time lapse's, which
		// carries the clouds pixels across the view a frame)
		bool follows = data.cloudMotion.w > 0.0;
		float3 seen = ray;
		if (weightSum > 0.0)
		{
			seen = ray * (distanceSum / weightSum * 1e3 / data.metersPerUnit) + (view.eyePosition.xyz - view.previousEyePosition.xyz);
			if (follows)
				seen -= data.cloudMotion.xyz * (1e3 / data.metersPerUnit);
		}
		float4 clip = mul(view.previousViewProjection, float4(seen, 0.0));
		if (clip.w > 0.0)
		{
			float2 uv = (clip.xy / clip.w - view.jitter.zw) * 0.5 + 0.5;
			if (all(uv >= 0.0) && all(uv <= 1.0))
			{
				// (filtered by hand: the pass holds both images as storage, the frame's written)
				RWTexture2D<float4> last = gRWTextures[SHADER_TYPES_CLOUD_RW_TEXTURE + (data.historySlot ^ 1u)];
				float2 texel = view.viewport.xy + uv * view.viewport.zw - 0.5;
				int2 base = int2(floor(texel));
				float2 share = texel - float2(base);
				float4 kept = 0.0;
				float keptLeast = 0.0; // (the corners' least of what they let through: below 0 where one is unknown)
				for (uint cornerIt = 0; cornerIt < 4u; cornerIt++)
				{
					uint2 offset = uint2(cornerIt & 1u, cornerIt >> 1u);
					int2 corner = clamp(base + int2(offset), int2(0, 0), int2(size) - 1);
					float2 weights = lerp(1.0 - share, share, float2(offset));
					float4 held = last[corner];
					kept += held * (weights.x * weights.y);
					keptLeast = min(keptLeast, held.a);
				}
				if (keptLeast >= 0.0)
				{
					// (within the range of what the rays about see, and half as much either side of it: a range of nine rays
					// is narrower than what the pixels between them hold of fine shapes, which it cut to blocks 4 pixels
					// across; and not at all where the view hasn't moved, each pixel's own rays its history then)
					if ((view.previousEyePosition.w < 2.0 || follows) && all(low <= high))
					{
						float4 slack = (high - low) * 0.5;
						kept = clamp(kept, low - slack, high + slack);
					}
					clouds = own && known ? lerp(kept, current, kCloudRayShare) : kept;
				}
			}
		}
	}
	image[pixel] = clouds;
}

// the clouds' path traced reference (SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE): what their lighting should come to, to
// fit the march's against (CloudMarchFrom's) at the same pose. in the Clouds and Clouds Resolve passes' place while its view
// shows, a path a pixel a frame through the clouds' density as the march resolves it at the pixel (its steps' and
// kCloudPixelReach pixels' reach where the path first meets cloud, the same for the rest of the path), by delta
// tracking (Woodcock's: free flights by the densest extinction, AerialPerspectiveData::clouds' w, each a collision as
// likely as the density there over its densest, else passed), the space between clouds passed in steps of
// kCloudReferenceSearch where the density without its detail and with a fuller cover finds none (as the march's
// search: its fringes thinner than a step may be missed). at each collision, the sun's light (or the moon's) by the
// phase (CloudPhase) where a shadow ray toward it meets no cloud to the layer's top; then on in a direction by the
// phase (its two lobes sampled by their shares), the cloud scattering without absorbing, until the path leaves the
// layer, where it takes the clear sky's light along its way (SkyGlow: the sky without its disks, the sun's light
// being the shadow rays'; the ground's below the horizon). the air in front of the cloud where the path first met it
// (AerialPerspectiveAt), as the march takes it at the clouds' mean distance. the paths' lookups of the density are
// kCloudReferenceLookupCount at most (a dense cloud's paths scatter hundreds of times): one that runs out is magenta
static const float kCloudReferenceSearch = 0.05; // km
static const uint kCloudReferenceLookupCount = 8192u;

// a random number, 0 to 1, from a state that moves on (pcg)
float CloudRandom(inout uint state)
{
	state = state * 747796405u + 2891336453u;
	uint word = ((state >> ((state >> 28u) + 4u)) ^ state) * 277803737u;
	return float(((word >> 22u) ^ word) >> 8u) * (1.0 / 16777216.0);
}

// a direction (a unit vector) scattered from a path's (the way it went, a unit vector) by the clouds' phase
// (CloudPhase's: its forward lobe 0.7 of the time, its back one 0.3, each a Henyey-Greenstein's sampled by its
// inverse)
float3 CloudReferenceScatter(float3 direction, inout uint state)
{
	float g = CloudRandom(state) < 0.7 ? 0.8 : -0.3;
	float u = CloudRandom(state);
	float square = (1.0 - g * g) / (1.0 - g + 2.0 * g * u);
	float cosine = clamp((1.0 + g * g - square * square) / (2.0 * g), -1.0, 1.0);
	float sine = sqrt(max(1.0 - cosine * cosine, 0.0));
	float angle = 2.0 * kPi * CloudRandom(state);
	float3 side = normalize(abs(direction.y) < 0.9 ? cross(direction, float3(0.0, 1.0, 0.0)) : cross(direction, float3(1.0, 0.0, 0.0)));
	float3 other = cross(direction, side);
	return normalize(direction * cosine + (side * cos(angle) + other * sin(angle)) * sine);
}

// how far a path from a point (km from the planet's center) along a direction (a unit vector) goes through the clouds to
// where it first collides with one (t, km), within way km, by delta tracking through their density as fine as reach
// (km, for along: from alongStart km on, the larger of alongStart + t times reachRate and reachLeast); false where it
// meets none, or its lookups (the path's left) run out
bool CloudReferenceTrack(
	AerialPerspectiveData data, float3 p, float3 direction, float3 shift, float bottom, float top, float way, float reachRate, float reachLeast, float alongStart,
	inout uint state, inout uint lookups, out float t)
{
	float densest = data.clouds.w; // per km
	float wider = kCloudSearchWider * kCloudReferenceSearch / data.cloudDetail.y;
	t = 0.0;
	float searched = 0.0; // (as far as the search found cloud about the path)
	while (lookups > 0u)
	{
		if (t >= searched)
		{
			// (the space between clouds, a search step at a time)
			float3 at = p + direction * t;
			float height = (length(at) - bottom) / (top - bottom);
			lookups--;
			if (!(height >= 0.0 && height <= 1.0 && CloudDensity(data, at + shift, height, false, kCloudReferenceSearch, wider) > 0.0))
			{
				t += kCloudReferenceSearch;
				if (t >= way)
					return false;
				continue;
			}
			searched = t + kCloudReferenceSearch;
		}
		t -= log(1.0 - CloudRandom(state)) / densest;
		if (t >= way)
			return false;
		float3 at = p + direction * t;
		float height = (length(at) - bottom) / (top - bottom);
		lookups--;
		float reach = max((alongStart + t) * reachRate, reachLeast);
		if (height >= 0.0 && height <= 1.0 && CloudRandom(state) < CloudDensity(data, at + shift, height, true, reach))
			return true;
	}
	return false;
}

// how far a path from a point (km from the planet's center) goes along a direction (a unit vector) before it leaves the
// clouds' layer: out through its top, or its base where it goes down to it; no farther than kCloudFarthestPath / 4 (a
// path along the layer, as the sun's steps, CloudDepthToSun)
float CloudReferenceWay(float3 p, float3 direction, float bottom, float top)
{
	float near;
	float far;
	if (!CloudSphere(p, direction, top, near, far))
		return 0.0;
	float way = far;
	if (CloudSphere(p, direction, bottom, near, far) && near > 0.0)
		way = near;
	return clamp(way, 0.0, kCloudFarthestPath * 0.25);
}

// a path from an eye (its position the scene's) along a pixel's ray (a unit direction) through the clouds: the light it
// brings (rgb, without the air in front of the clouds) and whether it went through them unscattered (a: 1, else 0), and
// where it first met them (distance, km; 0 where it didn't), as the march (CloudMarchFrom: surface, pixelAngle and
// quality as its); a: -1 where its lookups ran out
float4 CloudReferencePath(AerialPerspectiveData data, float3 eyePosition, float3 ray, float surface, float pixelAngle, float4 quality, inout uint state, out float distance)
{
	distance = 0.0;
	float3 origin;
	float bottom;
	float top;
	float start;
	float end;
	if (!CloudSpan(data, eyePosition, ray, origin, bottom, top, start, end))
		return float4(0.0, 0.0, 0.0, 1.0);
	if (surface > start)
		end = min(end, surface);
	float3 shift = float3(eyePosition.x, 0.0, eyePosition.z) * (data.metersPerUnit * 1e-3);
	uint lookups = kCloudReferenceLookupCount;
	// (the density as the march's at the pixel: its steps' reach, and kCloudPixelReach pixels')
	float reachRate = max(quality.x, pixelAngle * kCloudPixelReach);
	float t;
	if (!CloudReferenceTrack(data, origin + ray * start, ray, shift, bottom, top, end - start, reachRate, quality.y, start, state, lookups, t))
		return float4(0.0, 0.0, 0.0, lookups > 0u ? 1.0 : -1.0);
	distance = start + t;
	float reach = max(distance * reachRate, quality.y);
	float3 p = origin + ray * distance;
	float3 direction = ray;
	float3 sun = data.sun.xyz;
	float3 light = 0.0;
	SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	while (lookups > 0u)
	{
		float r = length(p);
		float3 sunLight = SkyTransmittance(gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], linear, r, dot(p / r, sun)) * SkySunVisible(p, sun) * data.sun.w;
		float shadow;
		if (any(sunLight > 0.0) &&
			!CloudReferenceTrack(data, p, sun, shift, bottom, top, CloudReferenceWay(p, sun, bottom, top), 0.0, reach, 0.0, state, lookups, shadow))
			light += sunLight * CloudPhase(dot(direction, sun), 1.0);
		direction = CloudReferenceScatter(direction, state);
		float s;
		if (!CloudReferenceTrack(data, p, direction, shift, bottom, top, CloudReferenceWay(p, direction, bottom, top), 0.0, reach, 0.0, state, lookups, s))
		{
			if (lookups == 0u)
				break;
			light += SkyGlow(gEnvironment[0], EnvironmentDirection(direction)) * gPushConstants.environmentIntensity;
			return float4(light, 0.0);
		}
		p += direction * s;
	}
	return float4(light, -1.0);
}

// a value (each of a vector's) rounded to one of the two half floats about it, each as likely as the value is near it:
// its float's mantissa past a half float's 10 bits, 13, cleared after a number under them at random is added (which
// carries into the bits kept as likely as they are worth). for a half float's normal values (from 2^-14), which a
// smaller one is in any case
float4 CloudRoundHalf(float4 value, uint random)
{
	return asfloat((asuint(value) + (random & 0x1FFFu)) & ~0x1FFFu);
}

// a thread per pixel of the frame: a path through a point of the pixel at random (CloudReferencePath, as finely as the
// clouds' quality), with the air in front of the clouds where it first met them, into the clouds' image, which keeps the
// mean of the frames its view has held still and the reference shown (AerialPerspectiveData::cloudReferenceFrameCount,
// ViewData::stillFrameCount; the composite lays it over the backdrop as the march's)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeCloudReference(uint3 id : SV_DispatchThreadID)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	RWTexture2D<float4> image = gRWTextures[SHADER_TYPES_CLOUD_RW_TEXTURE + data.historySlot];
	uint2 size;
	image.GetDimensions(size.x, size.y);
	if (id.x >= size.x || id.y >= size.y)
		return;
	uint2 pixel = id.xy;
	ViewData view;
	uint viewIndex;
	if (!ViewAt(int2(pixel), view, viewIndex))
	{
		image[pixel] = float4(0.0, 0.0, 0.0, 1.0);
		return;
	}
	gShadingViewId = viewIndex;
	float3 hash = NoiseHash(int3(int2(pixel), int(data.frame)));
	uint state = uint(hash.x * 16777216.0) ^ (uint(hash.y * 16777216.0) << 8u);
	float2 within = float2(CloudRandom(state), CloudRandom(state));
	float2 local = (float2(pixel) + within - view.viewport.xy) / view.viewport.zw;
	// (the view's rays without the upscaler's jitter, as the march's: see ComputeClouds)
	float3 ray = ViewRay(view, local * 2.0 - 1.0 + view.jitter.xy);
	float surface = CloudSurfaceDistance(data, view, local, gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(pixel, 0)).r);
	float pixelAngle = length(ViewRay(view, (local + float2(1.0 / view.viewport.z, 0.0)) * 2.0 - 1.0 + view.jitter.xy) - ray);
	float distance;
	float4 clouds = CloudReferencePath(data, view.eyePosition.xyz, ray, surface, pixelAngle, data.cloudQuality, state, distance);
	if (clouds.a < 0.0)
		clouds = float4(1.0, 0.0, 1.0, 0.0) * data.sun.w;
	else if (distance > 0.0)
	{
		float3 airLight;
		float3 airTransmittance;
		AerialPerspectiveAirAt(data, local, viewIndex, view.eyePosition.xyz, ray, distance * 1e3 / data.metersPerUnit, airLight, airTransmittance);
		clouds.rgb = airTransmittance * clouds.rgb + airLight;
	}
	uint frames = min(data.cloudReferenceFrameCount, view.stillFrameCount);
	if (frames > 0u)
		clouds = lerp(gRWTextures[SHADER_TYPES_CLOUD_RW_TEXTURE + (data.historySlot ^ 1u)][pixel], clouds, 1.0 / float(frames + 1u));
	// (the image holds half floats, whose steps near 1 are 2^-11: a frame's share of the mean, a few hundredths of a step
	// after hundreds of frames, was lost rounded to the nearest where it went up and kept where it went down, and the
	// mean of paths that either pass or meet the cloud drifted to the dark, a tenth after 512 frames. rounded at random,
	// each way as likely as the mean is near it, the image keeps the frames' mean: exactly so, as the mean takes back
	// only a frame's share of what a frame's rounding moves it, and so holds hundreds of frames' worth of any lean the
	// rounding has)
	image[pixel] = CloudRoundHalf(clouds, uint(CloudRandom(state) * 8192.0));
}

// what the clouds do to the backdrop at a pixel (of the render target) of view (the view index'th): its color through them,
// and the light they add. the image is the view's without the upscaler's jitter, the pixel's ray with it: read where the
// ray is in it, filtered, so that the upscaler gathers the image's detail from its jittered frames as it does the scene's.
// the backdrop is seen through the fog already, the image's clouds without it (see CloudMarch); fogLight and
// fogTransmittance, the part of it in front of them (FogToSkyFromEye's whole from under their layer, CloudFogAbove's from
// in or over it): what they add goes through it, and what they hide of what is behind takes its share of it, not its light
float3 CloudsOver(AerialPerspectiveData data, ViewData view, uint2 pixel, float3 backdrop, float3 fogLight, float3 fogTransmittance)
{
	if (!(data.clouds.x > 0.0))
		return backdrop;
	Texture2D image = gTextures[SHADER_TYPES_CLOUD_TEXTURE + data.historySlot];
	uint2 size;
	image.GetDimensions(size.x, size.y);
	float2 at = float2(pixel) + 0.5 - view.jitter.xy * 0.5 * view.viewport.zw;
	float4 clouds = image.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], at / float2(size), 0.0);
	return backdrop * clouds.a + fogTransmittance * clouds.rgb + (1.0 - clouds.a) * fogLight;
}

// and to what was drawn there (its color after the air in front of it, its depth, reversed), of view: where it stands past
// where the pixel's ray enters their layer (seen from in or over them), they hide it as they do the backdrop (the march
// stopped at it, see CloudMarch); nearer, it is in front of them
float3 CloudsOverSurface(AerialPerspectiveData data, ViewData view, uint viewIndex, uint2 pixel, float depth, float3 color)
{
	if (!(data.clouds.x > 0.0))
		return color;
	float2 local = (float2(pixel) + 0.5 - view.viewport.xy) / view.viewport.zw;
	float3 origin;
	float bottom;
	float top;
	float start;
	float end;
	if (!CloudSpan(data, view.eyePosition.xyz, ViewRay(view, local * 2.0 - 1.0), origin, bottom, top, start, end) ||
		!(CloudSurfaceDistance(data, view, local, depth) > start))
		return color;
	// (the fog in front of them as the backdrop's: the surface's own is in its color, past them)
	float3 fogLight = 0.0;
	float3 fogTransmittance = 1.0;
	if (data.fog.x > 0.0)
	{
		float3 ray = ViewRay(view, local * 2.0 - 1.0);
		float sunShade = BackdropShadowsAt(local, viewIndex).a;
		if (CloudEyeUnder(data, view.eyePosition.xyz))
			FogToSkyFromEye(data, view, viewIndex, local, ray, sunShade, fogLight, fogTransmittance);
		else
			CloudFogAbove(data, view, viewIndex, local, ray, sunShade, fogLight, fogTransmittance);
	}
	return CloudsOver(data, view, pixel, color, fogLight, fogTransmittance);
}

// whether an eye (its position, the scene's) is under the clouds' layer, where the fog near the ground is in front of
// what it sees of them, the whole of it along the ray (FogToSkyFromEye); from in or over the layer, the fog is under them,
// behind them but for what is between the eye and the layer (CloudFogAbove). the whole of it laid in front of them from
// over them, the clouds seen from above took the fog under them, a dense bank's to the near volume's cells, as their own:
// darkened in blocks
bool CloudEyeUnder(AerialPerspectiveData data, float3 eyePosition)
{
	return AerialPerspectiveAltitude(data, eyePosition.y) < data.clouds.y;
}

// the fog in front of the clouds along a pixel's ray (local, in view, the view index'th) from in or over their layer: up
// to where the ray enters it (CloudSpan's start: none from inside it), the near volume's to there, then in closed form
// past its reach (FogBetween), by the share of the sun's light the shadows leave, sunShade
void CloudFogAbove(AerialPerspectiveData data, ViewData view, uint viewIndex, float2 local, float3 ray, float sunShade, out float3 light, out float3 transmittance)
{
	light = 0.0;
	transmittance = 1.0;
	float3 origin;
	float bottom;
	float top;
	float start;
	float end;
	if (!CloudSpan(data, view.eyePosition.xyz, ray, origin, bottom, top, start, end) || !(start > 0.0))
		return;
	float meters = start * 1e3;
	float nearTransmittance;
	FogVolumeAt(data, local, viewIndex, meters, light, nearTransmittance);
	transmittance = nearTransmittance;
	float reach = data.fogVolume != 0u ? data.fogReach[min(viewIndex, 3u)] : 0.0;
	if (meters > reach)
	{
		float3 farLight;
		float3 farTransmittance;
		FogBetween(data, ray, view.eyePosition.y + ray.y * (reach / data.metersPerUnit), meters - reach, sunShade, farLight, farTransmittance);
		light += nearTransmittance * farLight;
		transmittance *= farTransmittance;
	}
}

// the clouds in the environment (docs/volumetrics-plan.md, step 7c): a map of the sky's upper half as the first view's
// eye sees it (SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE, with mips), of the light the clouds add along each direction and
// what they let through of the sky behind, which the environment's lookups take (EnvironmentRadiance: reflections, the
// indirect lighting's rays, the fog's light around) with what they change of its irradiance (ComputeCloudIrradiance).
// a direction's place in it (the world's, y up; below the horizon, the horizon's) and a place's direction: the
// hemisphere's octahedral map, the zenith at its middle, the horizon along its edges
float2 CloudEnvironmentUv(float3 d)
{
	d.y = max(d.y, 0.0);
	float2 p = d.xz / max(abs(d.x) + d.y + abs(d.z), 1e-6);
	return float2(p.x + p.y, p.x - p.y) * 0.5 + 0.5;
}

float3 CloudEnvironmentDirection(float2 uv)
{
	float2 e = uv * 2.0 - 1.0;
	float2 p = float2(e.x + e.y, e.x - e.y) * 0.5;
	return normalize(float3(p.x, max(1.0 - abs(p.x) - abs(p.y), 0.0), p.y));
}

// the texel of each block of side each way (SHADER_TYPES_CLOUD_ENVIRONMENT_TURN, or a smaller power of two) whose turn
// it is in a frame (the frame's number's bits reversed, every other one each way: an order that spreads them; a
// block of 2's corners across, then the other two)
uint2 CloudEnvironmentTurn(uint frame, uint side)
{
	if (side < SHADER_TYPES_CLOUD_ENVIRONMENT_TURN)
	{
		uint few = frame % (side * side);
		return uint2(((few + 1u) >> 1u) & 1u, few & 1u) % side;
	}
	uint turn = reversebits(frame % (SHADER_TYPES_CLOUD_ENVIRONMENT_TURN * SHADER_TYPES_CLOUD_ENVIRONMENT_TURN)) >> 28u;
	return uint2((turn & 1u) | ((turn >> 1u) & 2u), ((turn >> 1u) & 1u) | ((turn >> 2u) & 2u));
}

// how finely the map's rays are marched (as AerialPerspectiveData::cloudQuality: half the low quality's steps, twice as
// long: the pass's time is its longest ray's, a few thousand rays not filling the gpu, and the map is seen blurred),
// and the angle between its neighbouring texels' directions, about (radians)
static const float4 kCloudEnvironmentQuality = float4(0.012, 0.03, 64.0, 4.0);
static const float kCloudEnvironmentTexelAngle = 2.5 / float(SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE);
// half the width of a lookup's lobe at half its peak, per alpha (radians: a GGX lobe's reflection is 2.6 alpha wide
// there), for the share of it under the sea's horizon (CloudEnvironmentAt)
static const float kCloudLobeHalfWidth = 1.3;

// a thread per texel of the map's first level made this frame: a texel of each block in turn, of blocks as small as
// the clouds' drift asks, every texel where the map isn't whole (AerialPerspectiveData::cloudEnvironment's y: the
// blocks' side). its direction's ray from the first view's eye through
// the clouds (CloudMarchFrom, its steps' offset the texel's own, the same every time: nothing gathers it over frames),
// and the air in front of them: the light they add through what the atmosphere lets through from the eye to their mean
// distance (SkyTransmittanceAlong), and as much of
// the clear sky's radiance along the direction as it doesn't, where they hide the sky: far clouds fade into the sky's
// colour toward the horizon, as the backdrop's do into the aerial perspective's
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeCloudEnvironment(uint3 id : SV_DispatchThreadID)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	const uint size = SHADER_TYPES_CLOUD_ENVIRONMENT_SIZE;
	uint side = max(uint(data.cloudEnvironment.y), 1u);
	uint2 texel = id.xy * side + CloudEnvironmentTurn(data.frame, side);
	if (texel.x >= size || texel.y >= size)
		return;
	ViewData view = gViewData[frameIndex][0];
	gShadingViewId = 0u; // the sky from the first view's eye (see SkyGlow)
	float3 direction = CloudEnvironmentDirection((float2(texel) + 0.5) / float(size));
	float2 offset = float2(frac(52.9829189 * frac(dot(float2(texel), float2(0.06711056, 0.00583715)))), 0.5);
	float distance;
	float4 clouds = CloudMarchFrom(data, view.eyePosition.xyz, direction, offset, kCloudNothingDrawn, kCloudEnvironmentTexelAngle, kCloudEnvironmentQuality, distance);
	if (distance > 0.0)
	{
		float r = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(data, view.eyePosition.y);
		float3 air = SkyTransmittanceAlong(r, direction.y, distance, gEnvironment[0].skyAtmosphere.x);
		float3 sky = SkyGlow(gEnvironment[0], EnvironmentDirection(direction)) * gPushConstants.environmentIntensity;
		clouds.rgb = clouds.rgb * air + sky * (1.0 - air) * (1.0 - clouds.a);
	}
	gRWTextures[SHADER_TYPES_CLOUD_ENVIRONMENT_RW_TEXTURE][texel] = clouds;
}

// the clouds along a direction (the world's) as the environment's lookups take them, for a roughness: the map's level
// whose texels are as wide as the roughness's lobe (a GGX lobe's reflection is 2.6 alpha wide at half its peak, alpha
// the roughness squared; the levels are the map's averages, a texel kCloudEnvironmentTexelAngle wide at the first: the
// last, the whole sky's, at a roughness of 1), the light they add (rgb) and what they let through (a). by the roughness
// alone, as the environment's own levels go (which are prefiltered for it, a level a roughness), a roughness of 0.3 took
// texels 2 degrees wide for a lobe of 13, and MetalRoughSpheres' rough spheres showed the clouds with sharp edges where
// what they reflected of each other was a blur. none below the horizon, fading in over as much of it as the roughness (a
// lobe across the horizon takes its upper part's); over the sea (EnvironmentData::skySea), there the clouds mirrored about
// it, by the sea's mean reflectance, their shade on its water's light (see SkySeaRadiance), for the share of the lobe
// under the horizon (the lobe as wide as at half its peak about the direction, kCloudLobeHalfWidth, each side's lookup
// for its share: the horizon's on the other). by the direction's side of the horizon alone, the fog's light around
// (FogAround: a lobe 54 degrees wide) took the clouds whole just over it and under it their mirror by the sea's
// reflectance at grazing, a fraction of them, and the horizon under the fog's banks was a line, sharper with the clouds
// than without
float4 CloudEnvironmentAt(float3 direction, float roughness)
{
	Texture2D map = gTextures[SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE];
	uint width;
	uint height;
	uint levelCount;
	map.GetDimensions(0u, width, height, levelCount);
	float level = clamp(log2(max(2.6 * roughness * roughness / kCloudEnvironmentTexelAngle, 1.0)), 0.0, float(levelCount - 1u));
	EnvironmentData environment = gEnvironment[0];
	if (SkySeaOn(environment))
	{
		// (the sine of the lobe's half width, no more than a quarter turn: a sharp lookup's side is its direction's)
		float reach = sin(min(kCloudLobeHalfWidth * roughness * roughness, 0.5 * kPi));
		float under = reach > 1e-6 ? saturate(0.5 - 0.5 * direction.y / reach) : (direction.y < 0.0 ? 1.0 : 0.0);
		float4 seen = 0.0;
		if (under < 1.0)
			seen += (1.0 - under) * map.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], CloudEnvironmentUv(direction), level);
		if (under > 0.0)
		{
			float fall = max(-direction.y, 0.0);
			float4 mirrored = map.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], CloudEnvironmentUv(float3(direction.x, fall, direction.z)), level);
			seen += under * float4(mirrored.rgb * SkySeaReflectance(fall, environment.skySea.w), mirrored.a);
		}
		return seen;
	}
	float4 clouds = map.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], CloudEnvironmentUv(direction), level);
	return lerp(float4(0.0, 0.0, 0.0, 1.0), clouds, saturate(1.0 + direction.y / max(roughness, 0.05)));
}

// what the clouds change of the environment's irradiance (SHADER_TYPES_CLOUD_IRRADIANCE_RW_TEXTURE, a texel a
// coefficient, as EnvironmentData::irradiance: see EnvironmentIrradiance, which adds them): the sum, over the texels of
// the map's SHADER_TYPES_CLOUD_IRRADIANCE_LEVEL-th level, of the light the clouds add less the clear sky's they hide, by
// the coefficient's basis function along the direction (in the panorama's space, as the environment's are) and the
// texel's solid angle (the octahedron's face's point's distance cubed, inverted; the hemisphere's 2 pi in all), by the
// cosine lobe's share of its band (1, 2/3, 1/4), per unit of the environment's intensity. a group, a thread per texel
// for its change (the lookups), then a thread per coefficient for the sum
groupshared float4 gCloudIrradianceChanges[SHADER_TYPES_CLOUD_IRRADIANCE_SIZE * SHADER_TYPES_CLOUD_IRRADIANCE_SIZE];

// a texel of the level's point on the octahedron's face (its direction, the world's, once normalized)
float3 CloudIrradiancePoint(uint2 texel)
{
	float2 e = (float2(texel) + 0.5) / float(SHADER_TYPES_CLOUD_IRRADIANCE_SIZE) * 2.0 - 1.0;
	float2 p = float2(e.x + e.y, e.x - e.y) * 0.5;
	return float3(p.x, max(1.0 - abs(p.x) - abs(p.y), 0.0), p.y);
}

[shader("compute")]
[numthreads(SHADER_TYPES_CLOUD_IRRADIANCE_SIZE, SHADER_TYPES_CLOUD_IRRADIANCE_SIZE, 1)]
void ComputeCloudIrradiance(uint3 id : SV_DispatchThreadID, uint3 groupId : SV_GroupID, uint index : SV_GroupIndex)
{
	const uint size = SHADER_TYPES_CLOUD_IRRADIANCE_SIZE;
	gShadingViewId = 0u;
	{
		float3 onFace = CloudIrradiancePoint(id.xy);
		float away = length(onFace);
		float weight = 1.0 / (away * away * away);
		float4 clouds = gTextures[SHADER_TYPES_CLOUD_ENVIRONMENT_TEXTURE].Load(int3(id.xy, SHADER_TYPES_CLOUD_IRRADIANCE_LEVEL));
		float3 change = clouds.rgb / max(gPushConstants.environmentIntensity, 1e-6) - SkyGlow(gEnvironment[0], EnvironmentDirection(onFace / away)) * (1.0 - clouds.a);
		gCloudIrradianceChanges[index] = any(groupId != 0u) ? float4(0.0, 0.0, 0.0, 0.0) : float4(change * weight, weight);
	}
	GroupMemoryBarrierWithGroupSync();
	if (index >= 9u || any(groupId != 0u))
		return;
	float3 sum = 0.0;
	float solidAngle = 0.0;
	for (uint texelIt = 0; texelIt < size * size; texelIt++)
	{
		float3 n = EnvironmentDirection(normalize(CloudIrradiancePoint(uint2(texelIt % size, texelIt / size))));
		float basis[9] = {
			0.282095,
			0.488603 * n.y,
			0.488603 * n.z,
			0.488603 * n.x,
			1.092548 * n.x * n.y,
			1.092548 * n.y * n.z,
			0.315392 * (3.0 * n.z * n.z - 1.0),
			1.092548 * n.x * n.z,
			0.546274 * (n.x * n.x - n.y * n.y),
		};
		sum += gCloudIrradianceChanges[texelIt].rgb * basis[index];
		solidAngle += gCloudIrradianceChanges[texelIt].a;
	}
	float band = index == 0u ? 1.0 : (index < 4u ? 2.0 / 3.0 : 0.25);
	gRWTextures[SHADER_TYPES_CLOUD_IRRADIANCE_RW_TEXTURE][uint2(index, 0u)] = float4(sum * (2.0 * kPi / solidAngle) * band, 0.0);
}