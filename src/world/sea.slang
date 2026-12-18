// the sea on the cpu (see world/sea.h): the waves' functions (shaders/waves.h), the gpu's own, compiled to C++ by slang's c++
// target, the math of core (world/slangmath.cpp), so that it is the same to the bit on every platform. its cascades hold the
// central gSeaSizes.x texels each way of the gpu's spectra (the same waves to that many's Nyquist frequency), made as the
// gpu makes its surface; its places are read as the gpu's surface's vertices read the cascades' images

module sea;

#include <world/shaders/waves.h>

StructuredBuffer<OceanWaves> gSeaWaves;
// x: the cascades' texels each way (a power of 2, at most SHADER_TYPES_OCEAN_SIZE); y: how many steps a height takes
// (SeaHeights)
StructuredBuffer<uint4> gSeaSizes;
// per texel of the cascades (the cascades one after the other, gSeaSizes.x each way, row by row): its initial amplitude and
// its mirror's conjugate (as the gpu's gOceanSpectrum)
RWStructuredBuffer<float4> gSeaSpectrum;
// per cascade, its SHADER_TYPES_OCEAN_FIELD_COUNT fields (each a cascade's texels), transformed along x (SeaRows)
RWStructuredBuffer<float2> gSeaFields;
// per texel of the cascades, its displacement (xyz, m: along x, up, along z)
RWStructuredBuffer<float4> gSeaDisplacements;
// per query, a place (xy, m across the sea; SeaDisplacements) or a point (xy, m; SeaHeights), and what it is (written)
RWStructuredBuffer<float4> gSeaQueries;

// the texel of the gpu's spectrum (SHADER_TYPES_OCEAN_SIZE each way) at one of the cascades' (size each way): its central ones
uint2 SeaTexel(uint2 texel, uint size)
{
	return texel + (SHADER_TYPES_OCEAN_SIZE - size) / 2u;
}

// the cascades' spectra, a group a row of a cascade
[shader("compute")]
[numthreads(1, 1, 1)]
void SeaSpectrum(uint3 groupId: SV_GroupID)
{
	uint size = gSeaSizes[0].x;
	uint cascade = groupId.x / size;
	uint y = groupId.x % size;
	OceanWaves waves = gSeaWaves[0];
	for (uint x = 0u; x < size; x++)
	{
		uint2 texel = SeaTexel(uint2(x, y), size);
		float2 h0 = OceanInitial(waves, cascade, texel, SHADER_TYPES_OCEAN_SIZE);
		float2 mirror = OceanInitial(waves, cascade, OceanMirror(texel, SHADER_TYPES_OCEAN_SIZE), SHADER_TYPES_OCEAN_SIZE);
		gSeaSpectrum[(cascade * size + y) * size + x] = float4(h0, mirror.x, -mirror.y);
	}
}

// a row of a cascade at the waves' time, a group each: its texels' fields (OceanEvolve), transformed along x
[shader("compute")]
[numthreads(1, 1, 1)]
void SeaRows(uint3 groupId: SV_GroupID)
{
	uint size = gSeaSizes[0].x;
	uint cascade = groupId.x / size;
	uint y = groupId.x % size;
	OceanWaves waves = gSeaWaves[0];
	float2 lines[SHADER_TYPES_OCEAN_FIELD_COUNT][SHADER_TYPES_OCEAN_SIZE];
	for (uint x = 0u; x < size; x++)
	{
		float4 h0 = gSeaSpectrum[(cascade * size + y) * size + x];
		float2 k = OceanWaveVector(SeaTexel(uint2(x, y), size), SHADER_TYPES_OCEAN_SIZE, waves.cascadeSizes[cascade]);
		OceanFields fields = OceanEvolve(waves, k, h0.xy, h0.zw);
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			lines[fieldIt][x] = fields.fields[fieldIt];
	}
	for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
	{
		OceanTransformLine(lines[fieldIt], size);
		for (uint x = 0u; x < size; x++)
			gSeaFields[((cascade * SHADER_TYPES_OCEAN_FIELD_COUNT + fieldIt) * size + y) * size + x] = lines[fieldIt][x];
	}
}

// a column of a cascade, a group each: its fields transformed along z, and its texels' surfaces resolved (OceanResolve)
[shader("compute")]
[numthreads(1, 1, 1)]
void SeaColumns(uint3 groupId: SV_GroupID)
{
	uint size = gSeaSizes[0].x;
	uint cascade = groupId.x / size;
	uint x = groupId.x % size;
	float2 lines[SHADER_TYPES_OCEAN_FIELD_COUNT][SHADER_TYPES_OCEAN_SIZE];
	for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
	{
		for (uint y = 0u; y < size; y++)
			lines[fieldIt][y] = gSeaFields[((cascade * SHADER_TYPES_OCEAN_FIELD_COUNT + fieldIt) * size + y) * size + x];
		OceanTransformLine(lines[fieldIt], size);
	}
	for (uint y = 0u; y < size; y++)
	{
		OceanFields fft;
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			fft.fields[fieldIt] = lines[fieldIt][y];
		gSeaDisplacements[(cascade * size + y) * size + x] = float4(OceanResolve(uint2(x, y), fft).displacement, 0.0);
	}
}

// the cascades' displacements as the gpu's images hold them: its texel i (of SHADER_TYPES_OCEAN_SIZE) the surface at i of
// its spacing, its texture coordinates' at its middle, (i + 0.5) / SHADER_TYPES_OCEAN_SIZE; read bilinearly, repeating (the
// gpu's sampler's, but for its filter's fixed point weights), from the cascades' texels at the same places of the sea
struct SeaCascades : IOceanCascades
{
	uint size;

	float3 Displacement(uint cascade, float2 uv)
	{
		float2 at = (uv * float(SHADER_TYPES_OCEAN_SIZE) - 0.5) * (float(size) / float(SHADER_TYPES_OCEAN_SIZE));
		float2 cell = floor(at);
		float2 f = at - cell;
		int2 first = int2(cell);
		float3 corners[4];
		for (uint corner = 0u; corner < 4u; corner++)
		{
			int2 texel = (first + int2(corner & 1u, corner >> 1u)) & int(size - 1u);
			corners[corner] = gSeaDisplacements[(cascade * size + uint(texel.y)) * size + uint(texel.x)].xyz;
		}
		return lerp(lerp(corners[0], corners[1], f.x), lerp(corners[2], corners[3], f.x), f.y);
	}
};

// the displacement at places, a group each
[shader("compute")]
[numthreads(1, 1, 1)]
void SeaDisplacements(uint3 groupId: SV_GroupID)
{
	SeaCascades cascades = { gSeaSizes[0].x };
	gSeaQueries[groupId.x] = float4(OceanDisplacementAt(cascades, gSeaWaves[0], gSeaQueries[groupId.x].xy), 0.0);
}

// the surface's height at points across the sea, a group each: where the place displaced to the point is (the place less
// its displacement, again, gSeaSizes.y steps from the point itself), its height there (x), and how far the last step left
// the place's displaced point from it (y, m)
[shader("compute")]
[numthreads(1, 1, 1)]
void SeaHeights(uint3 groupId: SV_GroupID)
{
	SeaCascades cascades = { gSeaSizes[0].x };
	OceanWaves waves = gSeaWaves[0];
	float2 point = gSeaQueries[groupId.x].xy;
	float2 place = point;
	float3 displacement = OceanDisplacementAt(cascades, waves, place);
	for (uint step = 0u; step < gSeaSizes[0].y; step++)
	{
		place = point - displacement.xz;
		displacement = OceanDisplacementAt(cascades, waves, place);
	}
	gSeaQueries[groupId.x] = float4(displacement.y, length(place + displacement.xz - point), 0.0, 0.0);
}
