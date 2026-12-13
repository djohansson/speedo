// the ocean's waves (docs/ocean-plan.md, see OceanData, ocean.h): their spectrum, made where its settings change, and each frame
// its evolution to the frame's time with the rows' inverse FFTs, then the columns' with the cascades' surfaces resolved, into
// buffers the renderer copies into the cascades' images (SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE and after) and makes their
// mips of. a part of shaders.slang

// a cascade's spectrum (gOceanSpectrum, texel by texel, the cascades one after the other): each texel's initial amplitude and its
// mirror's conjugate (see OceanEvolve), a thread each
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeOceanSpectrum(uint3 dispatchId: SV_DispatchThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint2 texel = dispatchId.xy % size;
	uint cascade = dispatchId.y / size;
	if (dispatchId.x >= size || cascade >= SHADER_TYPES_OCEAN_CASCADE_COUNT)
		return;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	float2 h0 = OceanInitial(ocean, cascade, texel, size);
	float2 mirror = OceanInitial(ocean, cascade, OceanMirror(texel, size), size);
	gOceanSpectrum[(cascade * size + texel.y) * size + texel.x] = float4(h0, mirror.x, -mirror.y);
}

// a row's or column's four fields as the stages pass them on (from one half to the other), and the stages: a thread's two
// texels' fields in rows[0] beforehand, the transformed in the half returned afterward
groupshared float2 gOceanRows[2][SHADER_TYPES_OCEAN_FIELD_COUNT][SHADER_TYPES_OCEAN_SIZE];

uint OceanTransform(uint thread)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint source = 0u;
	[unroll]
	for (uint span = 1u; span < size; span <<= 1u)
	{
		uint destination = OceanButterflyDestination(thread, span);
		[unroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
		{
			float2 first;
			float2 second;
			OceanButterfly(thread, span, gOceanRows[source][fieldIt][thread], gOceanRows[source][fieldIt][thread + size / 2u], first, second);
			gOceanRows[source ^ 1u][fieldIt][destination] = first;
			gOceanRows[source ^ 1u][fieldIt][destination + span] = second;
		}
		source ^= 1u;
		GroupMemoryBarrierWithGroupSync();
	}
	return source;
}

// a row of a cascade (a group each: the row, the cascade): its texels' fields at the frame's time (OceanEvolve), transformed
// along x into gOceanFft (a field's texels after the other's, the cascades' one after the other)
[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SIZE / 2, 1, 1)]
void ComputeOceanRows(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint row = groupId.x;
	uint cascade = groupId.y;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	float patchSize = ocean.cascadeSizes[cascade];
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(threadId.x + halfIt * (size / 2u), row);
		float4 h0 = gOceanSpectrum[(cascade * size + texel.y) * size + texel.x];
		OceanFields fields = OceanEvolve(ocean, OceanWaveVector(texel, size, patchSize), h0.xy, h0.zw);
		[unroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			gOceanRows[0][fieldIt][texel.x] = fields.fields[fieldIt];
	}
	GroupMemoryBarrierWithGroupSync();
	uint result = OceanTransform(threadId.x);
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint x = threadId.x + halfIt * (size / 2u);
		[unroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			gOceanFft[((cascade * SHADER_TYPES_OCEAN_FIELD_COUNT + fieldIt) * size + row) * size + x] = gOceanRows[result][fieldIt][x];
	}
}

// four floats as half floats, as an RGBA16F texel's bytes
uint2 OceanPackHalf4(float4 value)
{
	uint4 bits = f32tof16(value);
	return uint2(bits.x | (bits.y << 16u), bits.z | (bits.w << 16u));
}

// a column of a cascade (a group each: the column, the cascade): transformed along z, its texels' surfaces resolved
// (OceanResolve) with their foam (OceanFoam, kept in gOceanFoam), into the cascade's images' buffers (gOceanImages, its
// SHADER_TYPES_OCEAN_IMAGE_COUNT in a row: the displacement and foam, the slopes, their moments; see
// SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE)
[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SIZE / 2, 1, 1)]
void ComputeOceanColumns(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint column = groupId.x;
	uint cascade = groupId.y;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint y = threadId.x + halfIt * (size / 2u);
		[unroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			gOceanRows[0][fieldIt][y] = gOceanFft[((cascade * SHADER_TYPES_OCEAN_FIELD_COUNT + fieldIt) * size + y) * size + column];
	}
	GroupMemoryBarrierWithGroupSync();
	uint result = OceanTransform(threadId.x);
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(column, threadId.x + halfIt * (size / 2u));
		OceanFields fft;
		[unroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			fft.fields[fieldIt] = gOceanRows[result][fieldIt][texel.y];
		OceanSurface surface = OceanResolve(texel, fft);
		uint index = (cascade * size + texel.y) * size + texel.x;
		float foam = OceanFoam(ocean, OceanJacobian(surface.derivatives), ocean.foamHistory != 0u ? gOceanFoam[index] : 0.0);
		gOceanFoam[index] = foam;
		uint texelIndex = texel.y * size + texel.x;
		uint image = cascade * SHADER_TYPES_OCEAN_IMAGE_COUNT;
		gOceanImages[image][texelIndex] = OceanPackHalf4(float4(surface.displacement, foam));
		gOceanImages[image + 1u][texelIndex] = OceanPackHalf4(float4(surface.slope, surface.derivatives.xy));
		gOceanImages[image + 2u][texelIndex] = OceanPackHalf4(
			float4(surface.slope.x * surface.slope.x, surface.slope.y * surface.slope.y, surface.slope.x * surface.slope.y, surface.derivatives.z));
	}
}
