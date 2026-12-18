#pragma once

// the clouds' medium (docs/ocean-plan.md, step 10, 3c; docs/volumetrics-plan.md, step 7): a layer of the air over the
// planet between two altitudes (CloudMedium, air.h), its density a weather over the ground by a height's profile, shaped
// by a tiling simplex-Worley noise and eroded by a finer Worley's at its edges (Schneider's Nubis): the functions its
// images' texels are made of, and its density at a point, which samples them through ICloudImages. slang alone, the one
// source of the gpu's clouds and the cpu's air: no bindings. km, the planet's center at the origin, +y up

#include <world/shaders/noise.h>

// v from [low, high] to [newLow, newHigh]
public float CloudRemap(float v, float low, float high, float newLow, float newHigh)
{
	return newLow + (v - low) / max(high - low, 1e-6) * (newHigh - newLow);
}

// a fractal sum's values spread evenly over 0 to 1: they lie about its middle as a normal distribution does, of the
// spread given (its standard deviation), which its cumulative distribution (a logistic's, close to it) takes to a uniform
// one. the weather's are kCloudCoverSpread and kCloudTypeSpread, measured over its texels: spread so, their percentiles
// from the 1st to the 99th are within 0.024 of a uniform distribution's
public static const float kCloudCoverSpread = 0.123;
public static const float kCloudTypeSpread = 0.129;

public float CloudSpread(float v, float spread)
{
	return 1.0 / (1.0 + exp(-1.702 * (v - 0.5) / spread));
}

// the clouds' heaps over the ground (the weather's b): a heap a cell at random, of cells cells a tile each way (tiling),
// each a paraboloid of a height (kCloudHeapLeast to 1) and a radius (kCloudHeapRadiusLeast to kCloudHeapRadiusMost of a
// cell) at random, the larger the taller, their greatest at each point (0 to 1); the cells' hashes by seed
public static const uint kCloudHeapCellCount = 40u; // 1.5 km apart over SHADER_TYPES_CLOUD_WEATHER_TILE
public static const float kCloudHeapLeast = 0.4;
public static const float kCloudHeapRadiusLeast = 0.6;
public static const float kCloudHeapRadiusMost = 1.2;

public float CloudHeaps(float2 uv, int cells, int seed)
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
public static const float kCloudSmallHeapShare = 0.6;
// what pushes the heaps' field (see ComputeCloudNoise): a simplex noise's two octaves, kCloudPushPeriod cells a tile, by
// kCloudPush heaps' cells at an irregularity of 1 and the noise's farthest (half)
public static const int kCloudPushPeriod = 30;
public static const float kCloudPush = 1.6;
public static const float kCloudHeapCuts[11] = {0.9882, 0.78, 0.7147, 0.6616, 0.6133, 0.5657, 0.5199, 0.4764, 0.4301, 0.3688, 0.0};

public float CloudHeapCut(float coverage)
{
	float at = saturate(coverage) * 10.0;
	uint index = min(uint(at), 9u);
	return lerp(kCloudHeapCuts[index], kCloudHeapCuts[index + 1u], at - float(index));
}

// the clouds' images' texels (gfx's ComputeCloudNoise makes them): the shape's at a point of its tile (0 to 1 each way),
// r simplex-Worley (simplex noise's fractal sum, 3 cells a tile, four octaves, cut by Worley's: billows), g, b and a
// Worley's fractal sums at 4, 8 and 16 cells a tile; the detail's, Worley's at 4, 8 and 16; the weather's at a point of
// its tile (uv): r the coverage's regions and g the clouds' type (0 flat, 1 tall), each spread evenly over 0 to 1
// (CloudSpread; simplex's fractal sums at 6 cells a tile, five octaves, and at 3, three: simplex's periods are multiples of
// 3, see SimplexNoise), b the clouds' heaps (CloudHeaps), pushed by the shape's irregularity (CloudMedium::cloudShape's w),
// and a how far their base is lifted over the layer's (0 to 1, see CloudDensity; simplex's at 12 cells a tile, three
// octaves, spread as the type's, of as many)
public float4 CloudShapeNoise(float3 p)
{
	float simplex = SimplexFbm<4>(p * 3.0, 3);
	float worley = WorleyFbm(p * 4.0, 4);
	float simplexWorley = saturate(CloudRemap(simplex, worley - 1.0, 1.0, 0.0, 1.0));
	return float4(simplexWorley, worley, WorleyFbm(p * 8.0, 8), WorleyFbm(p * 16.0, 16));
}

public float4 CloudDetailNoise(float3 p)
{
	return float4(WorleyFbm(p * 4.0, 4), WorleyFbm(p * 8.0, 8), WorleyFbm(p * 16.0, 16), 1.0);
}

public float4 CloudWeather(float2 uv, float irregularity)
{
	float3 p = float3(uv, 0.5);
	float cover = CloudSpread(SimplexFbm<5>(p * 6.0, 6), kCloudCoverSpread);
	float type = CloudSpread(SimplexFbm<3>(p * 3.0 + 7.3, 3), kCloudTypeSpread);
	// (the heaps' field where a smooth noise pushes the point, by the shape's irregularity: lumpy outlines and heaps
	// run together rather than the paraboloids' rounds. smooth and no farther than it is: a push that turns a
	// neighbourhood inside out folds the field, a heap's side then a sheet with a crease)
	int cells = int(kCloudHeapCellCount);
	float3 pushed = float3(uv * float(kCloudPushPeriod), 0.5);
	float2 push = float2(SimplexFbm<2>(pushed, kCloudPushPeriod), SimplexFbm<2>(pushed + float3(0.0, 0.0, 7.0), kCloudPushPeriod)) - 0.5;
	float2 at = uv + push * (irregularity * kCloudPush / float(cells));
	float heaps = max(CloudHeaps(at, cells, 11), kCloudSmallHeapShare * CloudHeaps(at, cells * 2, 13));
	float lift = CloudSpread(SimplexFbm<3>(p * 12.0 + 3.1, 12), kCloudTypeSpread);
	return float4(cover, type, heaps, lift);
}

// the clouds' images as CloudDensity samples them at a texture coordinate, bilinearly and repeating: the weather's (2d,
// SHADER_TYPES_CLOUD_WEATHER_SIZE texels each way), the shape's and the detail's (3d, _SHAPE_SIZE and _DETAIL_SIZE).
// gfx's are its textures through the default sampler
public interface ICloudImages
{
	float4 Weather(float2 uv);
	float4 Shape(float3 uvw);
	float4 Detail(float3 uvw);
};

// where a ray (from origin, a unit direction) crosses a sphere around the planet's center: its two distances (the nearer
// first), false if it doesn't
public bool CloudSphere(float3 origin, float3 direction, float radius, out float near, out float far)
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

// the clouds' shape's settings (CloudMedium::cloudShape, cloudDetail; View > Environment > Environment... >
// Clouds > Shape): how far their formations are separate heaps rather than masses (0 to 1), the heaps' size (km between
// them) and height (km), their outlines' irregularity (0 to 1), how deep the billows cut a heap (the share of its
// height), the billows' size (km: the shape's tile), how much the finer noise erodes their edges (0 to 1), and their
// edges' softness (the density under which they fade)
public struct CloudShape
{
	public float formation;
	public float heapSize;
	public float heapHeight;
	public float irregularity;
	public float billows;
	public float billowSize;
	public float detail;
	public float softness;
};

public CloudShape CloudShapeOf(CloudMedium medium)
{
	CloudShape shape;
	shape.formation = medium.cloudShape.x;
	shape.heapSize = medium.cloudShape.y;
	shape.heapHeight = medium.cloudShape.z;
	shape.irregularity = medium.cloudShape.w;
	shape.billows = medium.cloudDetail.x;
	shape.billowSize = medium.cloudDetail.y;
	shape.detail = medium.cloudDetail.z;
	shape.softness = medium.cloudDetail.w;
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
// - masses (0): the cover is the coverage (CloudMedium::clouds' x) from half less to half more over the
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
public static const float kCloudCoverRegions = 0.5;
public static const float kCloudHeapSpacing = SHADER_TYPES_CLOUD_WEATHER_TILE / float(kCloudHeapCellCount); // km, as they are made
public static const float kCloudHeapRim = 0.2;
public static const float kCloudBaseLift = 0.15;
public static const float kCloudBaseFade = 0.12;

public static const float kCloudFinerDetail = 3.1;
// (the finer's frame turned from the tile's, about an axis askew: a noise that tiles shows its period where its lattice
// lines up with itself across sizes, and with the view; the detail's tile is 4 of its coarsest cells for the same)
public static const float3x3 kCloudFinerTurn = float3x3(0.7373, -0.5544, 0.3857, 0.6417, 0.7559, -0.1300, -0.2195, 0.3433, 0.9132);
public static const float kCloudFinerShare = 0.35;
public static const float kCloudWorleyMean = 0.48; // Worley's fractal sums', measured (0.476 to 0.494 by their cells a tile)
public static const float3 kCloudOctaves = float3(0.625, 0.25, 0.125); // the Worley sums' shares of what they make
public static const float3 kCloudShapeCells = float3(4.0, 8.0, 16.0); // the shape's g, b and a's cells a tile (their coarsest)
public static const float3 kCloudDetailCells = float3(4.0, 8.0, 16.0); // the detail's r, g and b's

// how much of each of three noises of cells cells a tile (of tile km) steps of reach km resolve: all of it where a step is
// half a cell or less, none where it is a cell or more
public float3 CloudResolved(float reach, float3 cells, float tile)
{
	return saturate(2.0 - reach * cells * (2.0 / tile));
}

public float CloudDensity<Images : ICloudImages>(Images images, CloudMedium medium, float3 p, float height, bool detail, float reach, float wider = 0.0)
{
	CloudShape settings = CloudShapeOf(medium);
	float3 drifted = p - medium.cloudPlace.xyz;
	float2 place = drifted.xz / SHADER_TYPES_CLOUD_WEATHER_TILE;
	float4 weather = images.Weather(place);
	// the base (the middle of the profile's rise) and the point's height over it, shares of the layer
	float base = 0.5 * kCloudBaseFade + weather.a * kCloudBaseLift;
	float above = height - base;
	// the masses' cover and top (a share of the layer over the base)
	float cover = saturate(medium.clouds.x + weather.r - 0.5);
	float top = lerp(0.25, 1.0, weather.g);
	// toward the heaps'
	if (settings.formation > 0.0)
	{
		float heaps = images.Weather(place * (kCloudHeapSpacing / settings.heapSize)).b;
		float rise = max(heaps - CloudHeapCut(saturate(medium.clouds.x + (weather.r - 0.5) * kCloudCoverRegions)), 0.0);
		// (its cover by how far inside the dome the point is: the heap's rise less what the dome's surface takes at this
		// height, so that a heap narrows as it rises and its sides lean in. by the rise alone, the same at every
		// height, a heap's sides stood straight up from its foot's outline)
		float tall = settings.heapHeight * lerp(0.5, 2.0, weather.g); // km
		float under = max(above, 0.0) * medium.clouds.z / tall;
		cover = lerp(cover, (1.0 - settings.billows) * saturate((rise - under * under) / kCloudHeapRim), settings.formation);
		top = lerp(top, tall * sqrt(rise) / medium.clouds.z, settings.formation);
	}
	float rise = saturate(above / max(min(top, 1.0 - base), 1e-4));
	float profile = smoothstep(-0.5 * kCloudBaseFade, 0.5 * kCloudBaseFade, above) * (1.0 - rise * rise * rise);
	if (!(cover * profile > 0.0))
		return 0.0;
	// (drifted with how far the billows have risen through the cloud as its height, CloudMedium::cloudPlace's y:
	// the noises rise, changing the cloud as they go through what bounds it, the weather's and the profile's)
	float4 shape = images.Shape(drifted / settings.billowSize);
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
			coarser = dot(lerp(kCloudWorleyMean, images.Detail(at).rgb, seen), kCloudOctaves);
		if (seenFiner.x > 0.0)
			finest = dot(lerp(kCloudWorleyMean, images.Detail(mul(kCloudFinerTurn, at) * kCloudFinerDetail + 0.37).rgb, seenFiner), kCloudOctaves);
		float erosion = lerp(coarser, finest, kCloudFinerShare);
		erosion = lerp(erosion, 1.0 - erosion, saturate(above * 4.0));
		density = saturate(CloudRemap(density, erosion * settings.detail, 1.0, 0.0, 1.0));
	}
	density *= cover;
	// (its thinnest, below the softness, thinner still, so that a cloud's edge fades in over its fringe rather than reading
	// as a cutout's; a wide fade blurs the edges of clouds kilometers away, which are crisp)
	return density * smoothstep(0.0, max(settings.softness, 1e-3), density);
}
