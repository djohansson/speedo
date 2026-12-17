// the ocean's simulation on the cpu (see src/tools/oceankernelsbridge.h): world/shaders/waves.h's and shaders/ocean.h's
// functions as the gpu's kernels (ocean.slang) call them, compiled by slang's c++ target, for assettest's checks against
// references of their own

#include "capi.h"
#include "ocean.h"

static const uint kMostSize = SHADER_TYPES_OCEAN_SIZE;

StructuredBuffer<OceanData> gOcean;
// per texel of the cascades (the cascades one after the other, SHADER_TYPES_OCEAN_SIZE each way): its mean square amplitude
RWStructuredBuffer<float> gAmplitudes;
// rows of complex numbers transformed in place (OceanTransformRows), gSizes.x each
RWStructuredBuffer<float2> gRows;
// x: a row's length (a power of 2, at most SHADER_TYPES_OCEAN_SIZE); y: the surface's texels each way (OceanSurfaceCheck,
// a power of 2 of at most 16)
StructuredBuffer<uint4> gSizes;
// a surface's texels: first each's initial amplitude and its mirror's conjugate (as gOceanSpectrum's), then (written) its
// displacement, its slopes and its derivatives, a float4 each (OceanSurface's, the last w its Jacobian)
RWStructuredBuffer<float4> gSurface;

// an inverse FFT of a row of size, as the gpu's stages run it (OceanButterfly)
void Transform(inout float2 data[kMostSize], uint size)
{
	for (uint span = 1u; span < size; span <<= 1u)
	{
		float2 next[kMostSize];
		for (uint j = 0u; j < size / 2u; j++)
		{
			float2 first;
			float2 second;
			OceanButterfly(j, span, data[j], data[j + size / 2u], first, second);
			uint destination = OceanButterflyDestination(j, span);
			next[destination] = first;
			next[destination + span] = second;
		}
		for (uint i = 0u; i < size; i++)
			data[i] = next[i];
	}
}

// the cascades' amplitudes, a thread per texel
[shader("compute")]
[numthreads(64, 1, 1)]
void OceanAmplitudes(uint3 dispatchId: SV_DispatchThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint index = dispatchId.x;
	uint cascade = index / (size * size);
	uint2 texel = uint2(index % size, (index / size) % size);
	gAmplitudes[index] = OceanAmplitude2(gOcean[0].waves, cascade, texel, size);
}

// rows transformed, a thread each
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanTransformRows(uint3 dispatchId: SV_DispatchThreadID)
{
	uint size = gSizes[0].x;
	uint first = dispatchId.x * size;
	float2 data[kMostSize];
	for (uint i = 0u; i < size; i++)
		data[i] = gRows[first + i];
	Transform(data, size);
	for (uint i = 0u; i < size; i++)
		gRows[first + i] = data[i];
}

// a surface of the first cascade's patch at the time, as the gpu's passes make it: its texels' fields (OceanEvolve), their rows
// and columns transformed, and resolved (OceanResolve). one thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanSurfaceCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	const uint kMostTexels = 16u;
	uint size = gSizes[0].y;
	OceanData ocean = gOcean[0];
	float2 fields[SHADER_TYPES_OCEAN_FIELD_COUNT][kMostTexels * kMostTexels];
	for (uint y = 0u; y < size; y++)
		for (uint x = 0u; x < size; x++)
		{
			float4 h0 = gSurface[y * size + x];
			OceanFields evolved = OceanEvolve(ocean.waves, OceanWaveVector(uint2(x, y), size, ocean.waves.cascadeSizes[0]), h0.xy, h0.zw);
			for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
				fields[fieldIt][y * size + x] = evolved.fields[fieldIt];
		}
	for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
	{
		float2 line[kMostSize];
		for (uint y = 0u; y < size; y++)
		{
			for (uint x = 0u; x < size; x++)
				line[x] = fields[fieldIt][y * size + x];
			Transform(line, size);
			for (uint x = 0u; x < size; x++)
				fields[fieldIt][y * size + x] = line[x];
		}
		for (uint x = 0u; x < size; x++)
		{
			for (uint y = 0u; y < size; y++)
				line[y] = fields[fieldIt][y * size + x];
			Transform(line, size);
			for (uint y = 0u; y < size; y++)
				fields[fieldIt][y * size + x] = line[y];
		}
	}
	uint count = size * size;
	for (uint texelIt = 0u; texelIt < count; texelIt++)
	{
		OceanFields transformed;
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			transformed.fields[fieldIt] = fields[fieldIt][texelIt];
		OceanSurface surface = OceanResolve(uint2(texelIt % size, texelIt / size), transformed);
		gSurface[count + texelIt * 3u] = float4(surface.displacement, 0.0);
		gSurface[count + texelIt * 3u + 1u] = float4(surface.slope, 0.0, 0.0);
		gSurface[count + texelIt * 3u + 2u] = float4(surface.derivatives, OceanJacobian(surface.derivatives));
	}
}

// the clipmap's check (OceanClipmapCheck): an eye (x, y: its place across the sea, m; z: the finest spacing, m) and what the
// kernel makes of a level about it
StructuredBuffer<float4> gClipmapEye;
RWStructuredBuffer<float4> gClipmap;

// the i-th grid point around the edge of a square of side quads (each way from its first: the bottom row, the right column, the
// top row back, the left column back), 4 side of them
int2 OceanEdgePoint(uint i, uint side)
{
	int n = int(side);
	int t = int(i % side);
	switch (i / side)
	{
	case 0u: return int2(t, 0);
	case 1u: return int2(n, t);
	case 2u: return int2(n - t, n);
	default: return int2(0, n - t);
	}
}

// a level past the finest (gSizes.z) about the eye, as the surface's vertices place it (OceanPlaceVertex): its ring's quads
// (each's first grid point: x, y each way in its spacing from the world's origin), then the grid points around the edge of the
// level inside it (in that level's spacing) and around its own hole's edge, each moved toward its coarser level's place (x, y:
// where it is, in its level's spacing; z: how far). one thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanClipmapCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	const uint n = SHADER_TYPES_OCEAN_GRID_SIZE;
	uint level = gSizes[0].z;
	float2 eye = gClipmapEye[0].xy;
	float finest = gClipmapEye[0].z;
	int2 eyeCell = int2(floor(eye / finest));
	int2 first = OceanLevelFirst(eyeCell, level);
	int2 hole = OceanLevelHole(eyeCell, level);
	uint quadCount = n * n * 3u / 4u;
	for (uint quad = 0u; quad < quadCount; quad++)
		gClipmap[quad] = float4(float2(first + OceanLevelQuad(quad, true, hole)), 0.0, 0.0);
	uint next = quadCount;
	float innerSpacing = finest * exp2(float(level - 1u));
	int2 innerFirst = OceanLevelFirst(eyeCell, level - 1u);
	for (uint i = 0u; i < 4u * n; i++)
	{
		int2 grid = innerFirst + OceanEdgePoint(i, n);
		float morph = OceanMorph(float2(grid) * innerSpacing, eye, innerSpacing);
		gClipmap[next++] = float4(OceanSnap(grid, morph), morph, 0.0);
	}
	float spacing = 2.0 * innerSpacing;
	for (uint i = 0u; i < 2u * n; i++)
	{
		int2 grid = first + hole + OceanEdgePoint(i, n / 2u);
		float morph = OceanMorph(float2(grid) * spacing, eye, spacing);
		gClipmap[next++] = float4(OceanSnap(grid, morph), morph, 0.0);
	}
}

// the water's light by angle (OceanWaterAngles) over a flat surface, its normal up (y): per case (gSizes.w of them) a view and a
// light's way (unit vectors above it, xyz), then (written, after the cases) each case's light (rgb)
RWStructuredBuffer<float4> gWater;

// the cases' lights. one thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanWaterCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	uint count = gSizes[0].w;
	OceanData ocean = gOcean[0];
	for (uint i = 0u; i < count; i++)
	{
		float3 light = OceanWaterAngles(ocean.waterPure.rgb, ocean.waterMany.rgb, float3(0.0, 1.0, 0.0), float3(0.0, 1.0, 0.0), gWater[2u * i].xyz, gWater[2u * i + 1u].xyz);
		gWater[2u * count + i] = float4(light, 0.0);
	}
}

// the sea's lobe (OceanLobeDistribution, OceanLobeSeen): per case (gSizes.w of them, two each, in gWater) a facet's
// normal (xyz, in the lobe's frame; w the alpha along x) and a direction (xyz; w the alpha along y), then (written,
// after the cases) the lobe's density of the facet (x) and the share of the direction's facets seen (y). one thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanLobeCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	uint count = gSizes[0].w;
	for (uint i = 0u; i < count; i++)
	{
		float2 alphas = float2(gWater[2u * i].w, gWater[2u * i + 1u].w);
		gWater[2u * count + i] = float4(OceanLobeDistribution(alphas, gWater[2u * i].xyz), OceanLobeSeen(alphas, gWater[2u * i + 1u].xyz), 0.0, 0.0);
	}
}

// the water's light through a sea's waves (OceanWaterLit): per case (gSizes.w of them, four each) a view, a light's way
// (unit vectors, xyz; the light's w the deviation of the shorter waves' slopes along its azimuth), the facet the eye
// sees through and the surface the light comes in through (their normals), then (written, after the cases) each case's
// light (rgb). one thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanWaterLitCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	uint count = gSizes[0].w;
	OceanData ocean = gOcean[0];
	for (uint i = 0u; i < count; i++)
	{
		float3 light = OceanWaterLit(
			ocean.waterPure.rgb, ocean.waterMany.rgb, gWater[4u * i + 2u].xyz, gWater[4u * i + 3u].xyz, gWater[4u * i].xyz, gWater[4u * i + 1u].xyz, gWater[4u * i + 1u].w);
		gWater[4u * count + i] = float4(light, 0.0);
	}
}

// the water's light under a sky alike in every direction (OceanWaterSkyAt) apart: per case (gSizes.w of them, in gWater) the
// cosine of the eye's way under the surface from the mean surface's normal (x), then (written, after the cases) the light
// of a water whose light straight down is all pure water's, of one whose is all the particles', and what a unit of the
// light scattered many times adds (xyz). one thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanSkyCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	uint count = gSizes[0].w;
	for (uint i = 0u; i < count; i++)
	{
		float particles = OceanWaterSkyAt(0.0, 0.0, gWater[i].x).x;
		gWater[count + i] = float4(OceanWaterSkyAt(1.0, 0.0, gWater[i].x).x, particles, OceanWaterSkyAt(0.0, 1.0, gWater[i].x).x - particles, 0.0);
	}
}

// a cascade's tiles (OceanTilesAt): per case (gSizes.w of them, in gWater) the place (xy, m) and the cascade's size (z) and
// index (w), then (written, after the cases, four each) the corners (the first's xy and zw, the second's xy), the weights
// (the second's zw, the third's x) and their gradients along x and z (the third's yz and w, the fourth's x, y and z). one
// thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanTilesCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	uint count = gSizes[0].w;
	for (uint i = 0u; i < count; i++)
	{
		OceanTiles tiles = OceanTilesAt(gWater[i].xy, uint(gWater[i].w), gWater[i].z);
		uint at = count + 4u * i;
		gWater[at] = float4(float2(tiles.corners[0]), float2(tiles.corners[1]));
		gWater[at + 1u] = float4(float2(tiles.corners[2]), tiles.weights.xy);
		gWater[at + 2u] = float4(tiles.weights.z, tiles.gradientsX.x, tiles.gradientsZ.x, tiles.gradientsX.y);
		gWater[at + 3u] = float4(tiles.gradientsZ.y, tiles.gradientsX.z, tiles.gradientsZ.z, 0.0);
	}
}

// what the reference's paths scatter by: per case (gSizes.w of them, in gWater) the cosine of an angle from the way the
// light goes (x) and a number drawn (y), then a water's optics (xyz, as OceanData::waterOptics'). written after them: per
// case the particles' phase function as a scattering sees it and how densely their angles are drawn at the cosine (xy:
// OceanParticlePhaseSeen's and OceanParticleDrawn's) and the cosines drawn for the number (zw: OceanParticleCosine's and
// OceanPureCosine's); the optics as a scattering sees them (xyz: OceanSeenOptics') and the cone's angle (w); the
// particles' table's node count (x) and the cone's node (y) and share (z); and the table, a node each (x), as many as
// gSizes.x holds. one thread
[shader("compute")]
[numthreads(1, 1, 1)]
void OceanScatterCheck(uint3 dispatchId: SV_DispatchThreadID)
{
	uint count = gSizes[0].w;
	for (uint i = 0u; i < count; i++)
		gWater[count + 1u + i] = float4(OceanParticlePhaseSeen(gWater[i].x), OceanParticleDrawn(gWater[i].x), OceanParticleCosine(gWater[i].y), OceanPureCosine(gWater[i].y));
	gWater[2u * count + 1u] = float4(OceanSeenOptics(gWater[count].xyz), kOceanParticleCone);
	gWater[2u * count + 2u] = float4(float(kOceanParticleNodeCount), float(kOceanParticleConeNode), kOceanParticleConeShare, 0.0);
	for (uint node = 0u; node < min(kOceanParticleNodeCount, gSizes[0].x); node++)
		gWater[2u * count + 3u + node] = float4(kOceanParticleCumulative[node], 0.0, 0.0, 0.0);
}
