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
// three: simplex's periods are multiples of 3, see SimplexNoise), and b the clouds' heaps (CloudHeaps), pushed by the
// shape's irregularity (AerialPerspectiveData::cloudShape's w: the weather is made again when it changes)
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
		gRWTextures[SHADER_TYPES_CLOUD_WEATHER_RW_TEXTURE][id.xy] = float4(cover, type, heaps, 1.0);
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
// its base, 1 at its top), 0 to 1, as Schneider's Nubis's: the shape's billows, by a height's profile that falls from a
// sharp base to a top (1 - (h / top)^3, so that only a billow's strongest reach high), cut by a cover and scaled by it.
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
	// the masses' cover and top (a share of the layer)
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
		float under = height * data.clouds.z / tall;
		cover = lerp(cover, (1.0 - settings.billows) * saturate((rise - under * under) / kCloudHeapRim), settings.formation);
		top = lerp(top, tall * sqrt(rise) / data.clouds.z, settings.formation);
	}
	float rise = saturate(height / max(top, 1e-4));
	float profile = smoothstep(0.0, 0.04, height) * (1.0 - rise * rise * rise);
	if (!(cover * profile > 0.0))
		return 0.0;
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
		erosion = lerp(erosion, 1.0 - erosion, saturate(height * 4.0));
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
// scatters, through an optical depth of cloud toward the sun: once, and kCloudScatteringOctaveCount - 1 times more, each
// half as strong, through half the depth and by half the phase's asymmetries (Wrenninge's octaves): a cloud's inside is
// lit by its light scattered on, rather than black past its edge
static const uint kCloudScatteringOctaveCount = 3u;
// and the light diffused through it, which their exponentials lose in a thick cloud though it scatters without
// absorbing: at its lit edge, all it takes in, as a white diffuse surface sends back (1/pi of it per steradian, 4 times
// the isotropic phase's: kCloudDiffuseEdge), and deeper, through an optical depth, its transmittance 1 / (1 + 3/4 (1 - g)
// depth) (a thick layer's, by the diffusion approximation; droplets' g 0.85), isotropic, as much more as it holds over
// what the octaves do. (with the octaves alone, a cumulus's sides at noon were darker than the sky about them)
static const float kCloudDiffuseEdge = 4.0;
static const float kCloudDiffusion = 0.75 * (1.0 - 0.85);

float CloudSunScattering(float cosine, float depth)
{
	float scattering = 0.0;
	float octaves = 0.0;
	float share = 1.0;
	for (uint octaveIt = 0; octaveIt < kCloudScatteringOctaveCount; octaveIt++)
	{
		float through = share * exp(-depth * share);
		scattering += CloudPhase(cosine, share) * through;
		octaves += through;
		share *= 0.5;
	}
	float diffused = kCloudDiffuseEdge / (1.0 + kCloudDiffusion * depth);
	return scattering + max(diffused - octaves, 0.0) / (4.0 * kPi);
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

float3 CloudShadowDirection(float3 toLight)
{
	return normalize(float3(toLight.x, max(toLight.y, kCloudShadowLeastRise), toLight.z));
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
	// (the texel's place nearest the first view's eye, km across the ground)
	float extent = CloudShadowExtent(level);
	float2 eye = gViewData[gPushConstants.frameIndex][0].eyePosition.xz * (data.metersPerUnit * 1e-3);
	float2 place = (float2(texel) + 0.5) * (extent / float(size));
	place = eye + (frac((place - eye) / extent + 0.5) - 0.5) * extent;
	float bottom = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + data.clouds.y;
	float3 toLight = CloudShadowDirection(data.sun.xyz);
	float step = data.clouds.z / toLight.y / float(kCloudShadowStepCount);
	float depth = 0.0;
	for (uint stepIt = 0; stepIt < kCloudShadowStepCount; stepIt++)
	{
		float3 at = float3(place.x, bottom, place.y) + toLight * ((float(stepIt) + 0.5) * step);
		depth += CloudDensity(data, at, (at.y - bottom) / data.clouds.z, true, step);
	}
	gRWTextures[SHADER_TYPES_CLOUD_SHADOW_RW_TEXTURE + level][texel] = float4(exp(-depth * step * data.clouds.w), 0.0, 0.0, 0.0);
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
	float2 place = position.xz * km + along.xz * (under / along.y);
	float2 fromEye = abs(place - gViewData[gPushConstants.frameIndex][0].eyePosition.xz * km);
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
	if (!CloudSpan(data, view, ray, origin, bottom, top, start, end))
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

// where a ray from the eye of view (a unit direction) passes through the clouds' layer: from start to end (km, no farther
// than kCloudFarthestPath), with the planet's center under the eye (origin, km: the planet's frame keeps the eye over its
// pole) and the layer's spheres' radii (bottom, top); false where it doesn't (from under the layer, a ray that meets the
// ground first)
bool CloudSpan(AerialPerspectiveData data, ViewData view, float3 ray, out float3 origin, out float bottom, out float top, out float start, out float end)
{
	const float radius = SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	origin = float3(0.0, radius + AerialPerspectiveAltitude(data, view.eyePosition.y), 0.0);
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

// what a pixel's ray (from the eye of view, a unit direction; its place in its view's viewport local, of the view index'th
// view) passes through of the clouds: the light they and the air in front of them add (rgb), what they let through of
// what is behind (a), and their mean distance (km, by what each step adds; 0 where there are none), marched through their
// layer in steps offset by a share of one (offset's x), lit several together at a point of one of them (by
// offset's y: a step as likely as what it adds, and within it as likely as the light it adds comes from there, deeper in
// a dense step, less; at its start, a step deep in a dense cloud would take the light of its inside for its edge's; the
// march toward the sun is most of a step's cost) by the sun's light (the sun's or the moon's through the atmosphere and the cloud
// toward it: CloudDepthToSun, CloudSunScattering) and the sky's around (the environment's mean, brighter toward the
// layer's top), the air in front from the aerial perspective's volume at the clouds' mean distance (the light they add
// seen through it, the air's own where they hide what is behind); nothing below the horizon. what was drawn (surface: its
// distance, km) within the layer or past where the ray enters it ends the march there (pixelAngle: the angle between the
// view's neighbouring pixels' rays there, radians); what stands nearer is in front of
// the clouds, which the composite doesn't lay over it (CloudsOverSurface)
float4 CloudMarch(AerialPerspectiveData data, ViewData view, float3 ray, float2 local, uint viewIndex, float2 offset, float surface, float pixelAngle, out float distance)
{
	distance = 0.0;
	float3 origin;
	float bottom;
	float top;
	float start;
	float end;
	if (!CloudSpan(data, view, ray, origin, bottom, top, start, end))
		return float4(0.0, 0.0, 0.0, 1.0);
	if (surface > start)
		end = min(end, surface);
	// (the clouds are where the eye is across the ground: km)
	float3 shift = float3(view.eyePosition.x, 0.0, view.eyePosition.z) * (data.metersPerUnit * 1e-3);
	float3 sun = data.sun.xyz;
	float cosine = dot(ray, sun);
	SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	float3 around = max(gEnvironment[0].irradiance[0].rgb * 0.282095, 0.0) * gPushConstants.environmentIntensity;
	float3 light = 0.0;
	float transmittance = 1.0;
	float distanceSum = 0.0;
	float weightSum = 0.0;
	// (how finely: see AerialPerspectiveData::cloudQuality)
	float stepRate = data.cloudQuality.x;
	float nearStep = data.cloudQuality.y;
	uint stepCount = uint(data.cloudQuality.z);
	uint litStepCount = uint(data.cloudQuality.w);
	uint closingStepCount = stepCount / 8u;
	float along = start + max(start * stepRate, nearStep) / kCloudFineShare * offset.x;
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
		float coarse = fine / kCloudFineShare;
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
			float r = length(groupAt);
			float3 sunLight = SkyTransmittance(gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], linear, r, dot(groupAt / r, sun)) * SkySunVisible(groupAt, sun) * data.sun.w;
			light += groupWeight * (sunLight * CloudSunScattering(cosine, CloudDepthToSun(data, groupAt, shift, sun, bottom, top)) +
									around * lerp(0.4, 1.0, saturate((r - bottom) / (top - bottom))));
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
		float r = length(groupAt);
		float3 sunLight = SkyTransmittance(gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], linear, r, dot(groupAt / r, sun)) * SkySunVisible(groupAt, sun) * data.sun.w;
		light += groupWeight * (sunLight * CloudSunScattering(cosine, CloudDepthToSun(data, groupAt, shift, sun, bottom, top)) +
								around * lerp(0.4, 1.0, saturate((r - bottom) / (top - bottom))));
	}
	if (!(weightSum > 0.0))
		return float4(0.0, 0.0, 0.0, 1.0);
	distance = distanceSum / weightSum;
	float3 airLight;
	float3 airTransmittance;
	AerialPerspectiveAt(data, local, viewIndex, distance * 1e3 / data.metersPerUnit, airLight, airTransmittance);
	return float4(airTransmittance * light + (1.0 - transmittance) * airLight, transmittance);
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

// the frame's rays through the clouds (SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE: their light and what they let through, and their
// mean distance): a thread per block of the frame's pixels, its ray through the pixel whose turn it is (CloudTurn), at a
// point within it that moves each time its turn comes (the R2 sequence), so that the image's history gathers the pixel
// rather than a point of it (the upscaler's jitter, 8 points at the output's size, was at the same one every 16th frame),
// to what was drawn there (the main depth); its steps offset by interleaved gradient noise turned by the golden ratio, and
// the points they are lit at by the plastic number's (see CloudMarch)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeClouds(uint3 id : SV_DispatchThreadID)
{
	AerialPerspectiveData data = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	RWTexture2D<float4> rays = gRWTextures[SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE];
	RWTexture2D<float4> distances = gRWTextures[SHADER_TYPES_CLOUD_RAYS_RW_TEXTURE + 1u];
	uint2 size;
	rays.GetDimensions(size.x, size.y);
	if (id.x >= size.x || id.y >= size.y)
		return;
	uint2 pixel = id.xy * SHADER_TYPES_CLOUD_DOWNSCALE + CloudTurn(data.frame);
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
// frame and blurred between each pixel's turns, a comb along the clouds' edges
static const float kCloudRayShare = 0.25;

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
	float4 current = own ? rays.Load(int3(pixel / SHADER_TYPES_CLOUD_DOWNSCALE, 0))
						 : rays.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], about / float2(raysSize), 0.0);
	float4 clouds = current;
	if (data.cloudPlace.w > 0.0 && view.previousEyePosition.w > 0.0)
	{
		// (the rays about the pixel: the range of what they see, and their clouds' distance, by a tent over those that have
		// some)
		int2 nearest = int2(floor(about));
		float4 low = 1e30;
		float4 high = -1e30;
		float distanceSum = 0.0;
		float weightSum = 0.0;
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				int2 texel = clamp(nearest + int2(x, y), int2(0, 0), int2(raysSize) - 1);
				float4 ray = rays.Load(int3(texel, 0));
				low = min(low, ray);
				high = max(high, ray);
				float distance = distances.Load(int3(texel, 0)).r;
				float2 tent = max(1.0 - abs(float2(nearest + int2(x, y)) + 0.5 - about), 0.0);
				float weight = distance > 0.0 ? tent.x * tent.y : 0.0;
				distanceSum += distance * weight;
				weightSum += weight;
			}
		float2 local = (float2(pixel) + 0.5 - view.viewport.xy) / view.viewport.zw;
		float3 ray = ViewRay(view, local * 2.0 - 1.0 + view.jitter.xy);
		// (the clouds' point from the last frame's eye: at infinity, where none are about)
		float3 seen = weightSum > 0.0
						  ? ray * (distanceSum / weightSum * 1e3 / data.metersPerUnit) + (view.eyePosition.xyz - view.previousEyePosition.xyz)
						  : ray;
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
				for (uint cornerIt = 0; cornerIt < 4u; cornerIt++)
				{
					uint2 offset = uint2(cornerIt & 1u, cornerIt >> 1u);
					int2 corner = clamp(base + int2(offset), int2(0, 0), int2(size) - 1);
					float2 weights = lerp(1.0 - share, share, float2(offset));
					kept += last[corner] * (weights.x * weights.y);
				}
				// (within the range of what the rays about see, and half as much either side of it: a range of nine rays is
				// narrower than what the pixels between them hold of fine shapes, which it cut to blocks 4 pixels across; and
				// not at all where the view hasn't moved, each pixel's own rays its history then)
				if (view.previousEyePosition.w < 2.0)
				{
					float4 slack = (high - low) * 0.5;
					kept = clamp(kept, low - slack, high + slack);
				}
				clouds = own ? lerp(kept, current, kCloudRayShare) : kept;
			}
		}
	}
	image[pixel] = clouds;
}

// what the clouds do to the backdrop at a pixel (of the render target) of view: its color through them, and the light
// they add. the image is the view's without the upscaler's jitter, the pixel's ray with it: read where the ray is in it,
// filtered, so that the upscaler gathers the image's detail from its jittered frames as it does the scene's
float3 CloudsOver(AerialPerspectiveData data, ViewData view, uint2 pixel, float3 backdrop)
{
	if (!(data.clouds.x > 0.0))
		return backdrop;
	Texture2D image = gTextures[SHADER_TYPES_CLOUD_TEXTURE + data.historySlot];
	uint2 size;
	image.GetDimensions(size.x, size.y);
	float2 at = float2(pixel) + 0.5 - view.jitter.xy * 0.5 * view.viewport.zw;
	float4 clouds = image.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], at / float2(size), 0.0);
	return backdrop * clouds.a + clouds.rgb;
}

// and to what was drawn there (its color after the air in front of it, its depth, reversed), of view: where it stands past
// where the pixel's ray enters their layer (seen from in or over them), they hide it as they do the backdrop (the march
// stopped at it, see CloudMarch); nearer, it is in front of them
float3 CloudsOverSurface(AerialPerspectiveData data, ViewData view, uint2 pixel, float depth, float3 color)
{
	if (!(data.clouds.x > 0.0))
		return color;
	float2 local = (float2(pixel) + 0.5 - view.viewport.xy) / view.viewport.zw;
	float3 origin;
	float bottom;
	float top;
	float start;
	float end;
	if (!CloudSpan(data, view, ViewRay(view, local * 2.0 - 1.0), origin, bottom, top, start, end) ||
		!(CloudSurfaceDistance(data, view, local, depth) > start))
		return color;
	return CloudsOver(data, view, pixel, color);
}