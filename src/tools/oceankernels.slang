// the ocean's simulation on the cpu (see src/tools/oceankernelsbridge.h): shaders/ocean.h's functions as the gpu's kernels
// (ocean.slang) call them, compiled by slang's c++ target, for assettest's checks against references of their own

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
	gAmplitudes[index] = OceanAmplitude2(gOcean[0], cascade, texel, size);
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
			OceanFields evolved = OceanEvolve(ocean, OceanWaveVector(uint2(x, y), size, ocean.cascadeSizes[0]), h0.xy, h0.zw);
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
