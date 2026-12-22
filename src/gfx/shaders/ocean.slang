// the ocean's waves (docs/ocean-plan.md, see OceanData, ocean.h): their spectrum, made where its settings change, and each frame
// its evolution to the frame's time with the rows' inverse FFTs, then the columns' with the cascades' surfaces resolved, into
// buffers the renderer copies into the cascades' images (SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE and after) and makes their
// mips of. a part of shaders.slang

implementing speedo;

#include "bindings.h"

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
	float2 h0 = OceanInitial(ocean.waves, cascade, texel, size);
	float2 mirror = OceanInitial(ocean.waves, cascade, OceanMirror(texel, size), size);
	gOceanSpectrum[(cascade * size + texel.y) * size + texel.x] = float4(h0, mirror.x, -mirror.y);
}

// a row's or column's four fields as the stages pass them on (from one half to the other), and the stages of the first
// kFieldCount of them: a thread's two texels' fields in rows[0] beforehand, the transformed in the half returned afterward
groupshared float2 gOceanRows[2][SHADER_TYPES_OCEAN_FIELD_COUNT][SHADER_TYPES_OCEAN_SIZE];

uint OceanTransform<let kFieldCount : uint>(uint thread)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint source = 0u;
	[ForceUnroll]
	for (uint span = 1u; span < size; span <<= 1u)
	{
		uint destination = OceanButterflyDestination(thread, span);
		[ForceUnroll]
		for (uint fieldIt = 0u; fieldIt < kFieldCount; fieldIt++)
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
// along x into gOceanFft (a field's texels after the other's, the cascades' one after the other); and past the cascades (the
// last groups), of the cascade whose band the whitecap scale cuts (OceanWhitecapCut: none where it cuts none), its whitecaps'
// fields, its derivatives' (OceanEvolve's third and fourth) of the waves longer than the scale (the shorter's none), its
// SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT in the place of a cascade's after the cascades'
[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SIZE / 2, 1, 1)]
void ComputeOceanRows(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint row = groupId.x;
	uint block = groupId.y;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	bool whitecaps = block == SHADER_TYPES_OCEAN_CASCADE_COUNT;
	uint cascade = whitecaps ? OceanWhitecapCut(ocean) : block;
	if (cascade >= SHADER_TYPES_OCEAN_CASCADE_COUNT)
		return;
	float patchSize = ocean.waves.cascadeSizes[cascade];
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(threadId.x + halfIt * (size / 2u), row);
		float4 h0 = gOceanSpectrum[(cascade * size + texel.y) * size + texel.x];
		float2 k = OceanWaveVector(texel, size, patchSize);
		OceanFields fields = OceanEvolve(ocean.waves, k, h0.xy, h0.zw);
		if (whitecaps)
		{
			bool longer = length(k) < ocean.whitecapWaveNumber;
			gOceanRows[0][0][texel.x] = longer ? fields.fields[2] : 0.0;
			gOceanRows[0][1][texel.x] = longer ? fields.fields[3] : 0.0;
		}
		else
		{
			[ForceUnroll]
			for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
				gOceanRows[0][fieldIt][texel.x] = fields.fields[fieldIt];
		}
	}
	GroupMemoryBarrierWithGroupSync();
	uint fieldCount = whitecaps ? SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT : SHADER_TYPES_OCEAN_FIELD_COUNT;
	uint result = whitecaps ? OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x) : OceanTransform<SHADER_TYPES_OCEAN_FIELD_COUNT>(threadId.x);
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint x = threadId.x + halfIt * (size / 2u);
		[ForceUnroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			if (fieldIt < fieldCount)
				gOceanFft[((block * SHADER_TYPES_OCEAN_FIELD_COUNT + fieldIt) * size + row) * size + x] = gOceanRows[result][fieldIt][x];
	}
}

// four floats as half floats, as an RGBA16F texel's bytes
uint2 OceanPackHalf4(float4 value)
{
	uint4 bits = f32tof16(value);
	return uint2(bits.x | (bits.y << 16u), bits.z | (bits.w << 16u));
}

// a column of a cascade (a group each: the column, the cascade): transformed along z, its texels' surfaces resolved
// (OceanResolve) into the cascade's images' buffers (gOceanImages, its SHADER_TYPES_OCEAN_IMAGE_COUNT in a row: the
// displacement, the slopes and the displacement's derivatives along x and z, the slopes' moments and the derivative across;
// see SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE); and the whitecaps' fields of the cascade the whitecap scale cuts
// (ComputeOceanRows', the last groups'), their derivatives and divergence squared resolved into its whitecaps' image's
// buffer (past the cascades', see SHADER_TYPES_OCEAN_WHITECAP_TEXTURE). the divergence's mean and mean square filtered by the
// mips are what the whitecaps' coverage takes (OceanWhitecaps)
[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SIZE / 2, 1, 1)]
void ComputeOceanColumns(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint column = groupId.x;
	uint block = groupId.y;
	bool whitecaps = block == SHADER_TYPES_OCEAN_CASCADE_COUNT;
	uint cascade = whitecaps ? OceanWhitecapCut(gOceanData[gPushConstants.frameIndex][0]) : block;
	if (cascade >= SHADER_TYPES_OCEAN_CASCADE_COUNT)
		return;
	uint fieldCount = whitecaps ? SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT : SHADER_TYPES_OCEAN_FIELD_COUNT;
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint y = threadId.x + halfIt * (size / 2u);
		[ForceUnroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			if (fieldIt < fieldCount)
				gOceanRows[0][fieldIt][y] = gOceanFft[((block * SHADER_TYPES_OCEAN_FIELD_COUNT + fieldIt) * size + y) * size + column];
	}
	GroupMemoryBarrierWithGroupSync();
	uint result = whitecaps ? OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x) : OceanTransform<SHADER_TYPES_OCEAN_FIELD_COUNT>(threadId.x);
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(column, threadId.x + halfIt * (size / 2u));
		uint texelIndex = texel.y * size + texel.x;
		OceanFields fft;
		[ForceUnroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			fft.fields[fieldIt] = gOceanRows[result][fieldIt][texel.y];
		if (whitecaps)
		{
			fft.fields[0] = 0.0;
			fft.fields[1] = 0.0;
			fft.fields[2] = gOceanRows[result][0][texel.y];
			fft.fields[3] = gOceanRows[result][1][texel.y];
		}
		OceanSurface surface = OceanResolve(texel, fft);
		float divergence = surface.derivatives.x + surface.derivatives.y;
		if (whitecaps)
		{
			gOceanImages[SHADER_TYPES_OCEAN_CASCADE_COUNT * SHADER_TYPES_OCEAN_IMAGE_COUNT][texelIndex] =
				OceanPackHalf4(float4(surface.derivatives, divergence * divergence));
		}
		else
		{
			uint image = cascade * SHADER_TYPES_OCEAN_IMAGE_COUNT;
			gOceanImages[image][texelIndex] = OceanPackHalf4(float4(surface.displacement, divergence * divergence));
			gOceanImages[image + 1u][texelIndex] = OceanPackHalf4(float4(surface.slope, surface.derivatives.xy));
			gOceanImages[image + 2u][texelIndex] = OceanPackHalf4(
				float4(surface.slope.x * surface.slope.x, surface.slope.y * surface.slope.y, surface.slope.x * surface.slope.y, surface.derivatives.z));
		}
	}
}

// the foam's steps (see OceanData::foamFirstStep): a row of a cascade that breaks into foam at one of the frame's steps (a
// group each: the row, the cascade and the step; none of a cascade that doesn't), its whitecaps' fields at the step's time
// (its derivatives' of the waves longer than the whitecap scale, as ComputeOceanRows' of the cascade it cuts), transformed
// along x into gOceanFft (as ComputeOceanRows', the steps' one after the other)
[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SIZE / 2, 1, 1)]
void ComputeOceanFoamRows(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint row = groupId.x;
	uint cascade = groupId.y % SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT;
	uint step = groupId.y / SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (step >= ocean.foamStepCount || !OceanBreaks(ocean, cascade))
		return;
	ocean.waves.timeSteps = (ocean.foamFirstStep + step) & (SHADER_TYPES_OCEAN_TIME_STEPS - 1u);
	ocean.waves.timeRest = 0.0;
	float patchSize = ocean.waves.cascadeSizes[cascade];
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(threadId.x + halfIt * (size / 2u), row);
		float4 h0 = gOceanSpectrum[(cascade * size + texel.y) * size + texel.x];
		float2 k = OceanWaveVector(texel, size, patchSize);
		OceanFields fields = OceanEvolve(ocean.waves, k, h0.xy, h0.zw);
		bool longer = length(k) < ocean.whitecapWaveNumber;
		gOceanRows[0][0][texel.x] = longer ? fields.fields[2] : 0.0;
		gOceanRows[0][1][texel.x] = longer ? fields.fields[3] : 0.0;
	}
	GroupMemoryBarrierWithGroupSync();
	uint result = OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x);
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint x = threadId.x + halfIt * (size / 2u);
		[ForceUnroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT; fieldIt++)
			gOceanFft[(((step * SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT + cascade) * SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT + fieldIt) * size + row) * size + x] =
				gOceanRows[result][fieldIt][x];
	}
}

// a foam texel's last whitecap as gOceanBreaks keeps it, 10 bits each (SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS at most): the steps
// since it, the steps from its first step to its last (its run: a whitecap within SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS of the
// last goes on), and how many steps old the texel's foam was as it began
uint OceanBreakPack(uint steps, uint run, uint prior)
{
	return steps | (run << 10u) | (prior << 20u);
}
uint OceanBreakSteps(uint kept)
{
	return kept & 0x3ffu;
}
uint OceanBreakRun(uint kept)
{
	return (kept >> 10u) & 0x3ffu;
}
uint OceanBreakPrior(uint kept)
{
	return kept >> 20u;
}

// the foam's steps (see OceanData::foamFirstStep): a column of a cascade that breaks into foam (a group each: the column, the
// cascade; none of a cascade that doesn't), each step in turn transformed along z and its texels' whitecaps' Jacobians made
// (OceanResolve's, as the frame's whitecaps' image has them at that time), each texel's last whitecap (that Jacobian under the
// threshold, see OceanWhitecaps) kept on (gOceanBreaks), which the spray is born in; and what its foam covers at the frame's
// time, apart by its age (OceanFoamCover), into its foam texel (gOceanFoam): a texel is a point of the water, so the foam it
// keeps moves with the waves, stretched and squeezed as they stretch and squeeze the surface. it runs on every frame the time
// moves, with no steps on most: the same steps make the same foam however the frames took them, from none at most
// SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS before (OceanData::foamReset)
[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SIZE / 2, 1, 1)]
void ComputeOceanFoamColumns(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint column = groupId.x;
	uint cascade = groupId.y;
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (!OceanBreaks(ocean, cascade))
		return;
	uint steps[2];
	uint runs[2];
	uint priors[2];
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint kept = ocean.foamReset != 0u ? OceanBreakPack(SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS, 0u, SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS)
										  : gOceanBreaks[cascade * size * size + (threadId.x + halfIt * (size / 2u)) * size + column];
		steps[halfIt] = min(OceanBreakSteps(kept), SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS);
		runs[halfIt] = min(OceanBreakRun(kept), SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS);
		priors[halfIt] = min(OceanBreakPrior(kept), SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS);
	}
	for (uint step = 0u; step < ocean.foamStepCount; step++)
	{
		// (each thread's texels' fields where it read the last step's results: the transform's sources are read only after
		// the barrier)
		[ForceUnroll]
		for (uint halfIt = 0u; halfIt < 2u; halfIt++)
		{
			uint y = threadId.x + halfIt * (size / 2u);
			[ForceUnroll]
			for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT; fieldIt++)
				gOceanRows[0][fieldIt][y] =
					gOceanFft[(((step * SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT + cascade) * SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT + fieldIt) * size + y) * size + column];
		}
		GroupMemoryBarrierWithGroupSync();
		uint result = OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x);
		[ForceUnroll]
		for (uint halfIt = 0u; halfIt < 2u; halfIt++)
		{
			uint2 texel = uint2(column, threadId.x + halfIt * (size / 2u));
			OceanFields fft;
			fft.fields[0] = 0.0;
			fft.fields[1] = 0.0;
			fft.fields[2] = gOceanRows[result][0][texel.y];
			fft.fields[3] = gOceanRows[result][1][texel.y];
			// (a whitecap within SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS steps of the last goes on, its run that much longer; else a
			// new one begins)
			bool whitecap = OceanJacobian(OceanResolve(texel, fft).derivatives) < ocean.whitecapThreshold;
			if (whitecap)
			{
				if (steps[halfIt] <= SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS)
				{
					runs[halfIt] = min(runs[halfIt] + steps[halfIt] + 1u, SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS);
				}
				else
				{
					priors[halfIt] = steps[halfIt];
					runs[halfIt] = 0u;
				}
			}
			steps[halfIt] = whitecap ? 0u : min(steps[halfIt] + 1u, SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS);
		}
	}
	// (the cover at the frame's time: the steps and what is left of one since the texels' last step. a whitecap's foam
	// arrives over the time its cascade's breaking waves take to cross a texel, in place of the foam the texel had: the
	// texels around it that the front hasn't reached hold none of it yet, so their filter would show a whole texel of it at
	// once, ahead of the front; arriving, it follows the front across the texel)
	float rest = ocean.foamAge * kOceanStepsPerSecond;
	float arrival = max(ocean.waves.cascadeSizes[cascade] * kOceanStepsPerSecond / (float(size) * max(ocean.breakingSpeeds[cascade], 1e-3)), 1.0);
	[ForceUnroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint texelIndex = (threadId.x + halfIt * (size / 2u)) * size + column;
		float life = ocean.foamLives[cascade];
		float began = float(steps[halfIt] + runs[halfIt]) + rest;
		float arrived = saturate(began / arrival);
		float4 cover = OceanFoamCover(max(float(steps[halfIt]) + rest - 1.0, 0.0), life);
		if (arrived < 1.0)
			cover = lerp(OceanFoamCover(float(priors[halfIt]) + began, life), cover, arrived);
		gOceanFoam[cascade][texelIndex] = OceanPackHalf4(float4(cover.xy, cover.w, cover.z));
		gOceanBreaks[cascade * size * size + texelIndex] = OceanBreakPack(steps[halfIt], runs[halfIt], priors[halfIt]);
	}
}

// a vertex of the surface's clipmap in a view (see OceanPlaceVertex): its undisplaced place (m across the sea), its level's
// (the record's first and the instance) quad and corner (OceanLevelQuad), moved toward the next coarser level near the
// level's edge (OceanSnap); and that level's spacing (m) and how far the vertex went toward the coarser grid (morph, 0 to 1)
float2 OceanGridPlace(
	OceanData ocean, DrawRecord draw, uint vertexId, uint instance, uint viewId, uint frameIndex, out float spacing, out float morph)
{
	uint level = draw.firstIndex + instance;
	float finest = ocean.finestSpacings[min(viewId, SHADER_TYPES_SPLIT_VIEW_COUNT - 1u)];
	spacing = finest * exp2(float(level));
	float2 eye = gViewData[frameIndex][viewId].eyePosition.xz * gPushConstants.metersPerUnit;
	int2 eyeCell = int2(floor(eye / finest));
	int2 hole = level > 0u ? OceanLevelHole(eyeCell, level) : int2(0);
	int2 grid = OceanLevelFirst(eyeCell, level) + OceanLevelQuad(vertexId / 6u, level > 0u, hole) + OceanQuadCorner(vertexId % 6u);
	morph = OceanMorph(float2(grid) * spacing, eye, spacing);
	return OceanSnap(grid, morph) * spacing;
}

// the seabed (docs/ocean-plan.md, step 4): sand at the sea level less the water's depth (the Depth setting, OceanWaves'
// windSpectrum's w; 0: none, the sea bottomless), drawn by the scene as the sea is, on its clipmap laid flat
// (SHADER_TYPES_DRAW_FLAG_SEABED), curved onto the planet as it is; its ripples per pixel (SeabedNormal)
float SeabedDepth(OceanData ocean)
{
	return ocean.waves.windSpectrum.w;
}

// the seabed at a vertex of one of its draws, as OceanPlaceVertex places the sea's: texCoord01's xy its place (m across the
// sea); it stays where it is (no motion of its own)
VertexOutput SeabedPlaceVertex(DrawRecord draw, uint drawRecord, uint vertexId, uint instance, uint viewId, uint frameIndex)
{
	OceanData ocean = gOceanData[frameIndex][0];
	float spacing;
	float morph;
	float2 place = OceanGridPlace(ocean, draw, vertexId, instance, viewId, frameIndex, spacing, morph);
	float radius = ocean.surface.y;
	float3 position = float3(place.x, -OceanDrop(length(place), radius) - SeabedDepth(ocean), place.y) / gPushConstants.metersPerUnit;
	position.y += ocean.surface.x;

	VertexOutput output = (VertexOutput)0;
	output.vertex.position = position;
	output.vertex.normal = OceanSurfaceNormal(float4(0.0), 0.0, place, radius);
	output.vertex.tangent = float4(1.0, 0.0, 0.0, 1.0);
	output.vertex.texCoord01 = float4(place, 0.0, 0.0);
	output.vertex.color = 1.0;
	output.modelScale = 1.0;
	output.materialId = draw.materialId;
	output.drawRecord = drawRecord;
	output.visibilityInstance = instance << draw.primitiveBits;
	output.previousPosition = position;
	return output;
}

// the seabed's ripples (what the waves over it leave in the sand: crests across the way the longest waves go, the swell's
// where there is one, else the wind sea's, kSeabedRippleLength apart, kSeabedRippleHeight high, bent by a noise as wide as
// a few of them) at a pixel (place: m across the sea): its normal, tilted by their slopes, the ripples fading out where the
// pixel's footprint (its texcoords' derivatives, as SampleView's mips take them) is wider than half their length
static const float kSeabedRippleLength = 0.1;
static const float kSeabedRippleHeight = 0.012;
static const float kSeabedRippleBendCell = 0.3;
static const float kSeabedRippleBend = 2.0;
float3 SeabedNormal(float2 place)
{
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	float2 across = ocean.waves.swell.z > 0.0 ? ocean.waves.swell.xy : ocean.waves.wind.xy;
	float4 d = FirstTexCoordDerivatives(place);
	float scale = exp2(gViewData[gPushConstants.frameIndex][gShadingViewId].textureLodBias);
	float footprint = max(length(d.xy), length(d.zw)) * scale;
	float fade = saturate(1.0 - footprint * (2.0 / kSeabedRippleLength));
	float2 slopes = 0.0;
	if (fade > 0.0)
	{
		float2 bendGradient;
		float bend = kSeabedRippleBend * SeabedValueNoise(place / kSeabedRippleBendCell, bendGradient);
		float k = 2.0 * kPi / kSeabedRippleLength;
		float phase = k * dot(place, across) + bend;
		// (the height 0.5 h sin(phase): its gradient by the phase's)
		slopes = (0.5 * kSeabedRippleHeight * cos(phase) * fade) * (k * across + (kSeabedRippleBend / kSeabedRippleBendCell) * bendGradient);
	}
	return OceanSurfaceNormal(float4(slopes, 0.0, 0.0), 0.0, place, ocean.surface.y);
}

// a value noise over a point in cells, -1 to 1, smooth (quintic) between the lattice's hashes, and its gradient (in cells)
float SeabedValueNoise(float2 p, out float2 gradient)
{
	int2 cell = int2(floor(p));
	float2 f = p - float2(cell);
	float2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float2 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	float a = NoiseHash(int3(cell, 0)).x;
	float b = NoiseHash(int3(cell + int2(1, 0), 0)).x;
	float c = NoiseHash(int3(cell + int2(0, 1), 0)).x;
	float e = NoiseHash(int3(cell + int2(1, 1), 0)).x;
	float value = a + (b - a) * u.x + (c - a) * u.y + (a - b - c + e) * u.x * u.y;
	gradient = 2.0 * du * float2(b - a + (a - b - c + e) * u.y, c - a + (a - b - c + e) * u.x);
	return 2.0 * value - 1.0;
}

// the sea's surface at a vertex of one of its draws (see SHADER_TYPES_DRAW_FLAG_OCEAN) in a view, as the vertex stage places it
// and the visibility buffer's shading places its pixel's triangle's corners (see PlaceVertex): its level's (the record's first
// and the instance) quad and corner (OceanLevelQuad), moved toward the next coarser level near the level's edge (OceanSnap),
// curved onto the planet (OceanDrop) at the sea level and displaced by each cascade at the level of its mips whose texels are
// the vertex's spacing (the waves the grid can't hold averaged out, continuously across the levels: an edge's grid points have
// the coarser level's spacing). texCoord01's xy: the undisplaced place (m across the sea), which the shading samples the
// cascades at per pixel (see OceanPixelAt); its color the water's. the vertex stage's (vertexStage): its normal by the cascades'
// slopes at its place (the pre-pass's geometry normal), and where the surface was in the last frame (the last frame's
// displacement at the same place, where the passes ran then), its motion
VertexOutput OceanPlaceVertex(DrawRecord draw, uint drawRecord, uint vertexId, uint instance, uint viewId, uint frameIndex, bool vertexStage)
{
	if ((draw.flags & SHADER_TYPES_DRAW_FLAG_SEABED) != 0u)
		return SeabedPlaceVertex(draw, drawRecord, vertexId, instance, viewId, frameIndex);
	OceanData ocean = gOceanData[frameIndex][0];
	float metersPerUnit = gPushConstants.metersPerUnit;
	float spacing;
	float morph;
	float2 place = OceanGridPlace(ocean, draw, vertexId, instance, viewId, frameIndex, spacing, morph);

	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	uint last = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + (ocean.parity ^ 1u) * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	float3 displacement = 0.0;
	float3 lastDisplacement = 0.0;
	float4 slopes = 0.0;
	float dxz = 0.0;
	[ForceUnroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.waves.cascadeSizes[cascade];
		float lod = max(log2(spacing * (1.0 + morph) * float(SHADER_TYPES_OCEAN_SIZE) / size), 0.0);
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		[ForceUnroll]
		for (uint corner = 0u; corner < 3u; corner++)
		{
			// (a copy out of its corner's reach, its weight and gradient 0, not sampled but in the vertex stage, whose vertices
			// spread across the triangles, where the branch costs more than it saves)
			float weight = tiles.weights[corner];
			if (weight <= 0.0 && !vertexStage)
				continue;
			float2 uv = place / size + tiles.offsets[corner];
			float3 copy = gTextures[current + cascade].SampleLevel(wrap, uv, lod).xyz;
			displacement += weight * copy;
			if (vertexStage)
			{
				lastDisplacement += weight * gTextures[last + cascade].SampleLevel(wrap, uv, lod).xyz;
				float tileDxz;
				slopes += weight * gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleLevel(wrap, uv, lod) +
						  OceanTileSlopes(copy, float2(tiles.gradientsX[corner], tiles.gradientsZ[corner]), tileDxz);
				dxz += weight * gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleLevel(wrap, uv, lod).w + tileDxz;
			}
		}
	}
	float radius = ocean.surface.y;
	float drop = OceanDrop(length(place), radius);
	float3 position = float3(place.x + displacement.x, displacement.y - drop, place.y + displacement.z) / metersPerUnit;
	position.y += ocean.surface.x;

	VertexOutput output = (VertexOutput)0;
	output.vertex.position = position;
	output.vertex.normal = vertexStage ? OceanSurfaceNormal(slopes, dxz, place, radius) : float3(0.0, 1.0, 0.0);
	output.vertex.tangent = float4(1.0, 0.0, 0.0, 1.0);
	output.vertex.texCoord01 = float4(place, 0.0, 0.0);
	output.vertex.color = float4(ocean.water.rgb, 1.0);
	output.modelScale = 1.0;
	output.materialId = draw.materialId;
	output.drawRecord = drawRecord;
	output.visibilityInstance = instance << draw.primitiveBits;
	output.previousPosition = position;
	if (vertexStage && ocean.history != 0u)
	{
		output.previousPosition = float3(place.x + lastDisplacement.x, lastDisplacement.y - drop, place.y + lastDisplacement.z) / metersPerUnit;
		output.previousPosition.y += ocean.surface.x;
	}
	return output;
}

// the sea at a pixel of its surface (see MaterialData::ocean): its normal, its lobe (OceanLobe's: the roughness across, the
// strength that stretches it along, and the direction along, along the world's x and z), the share of it foam covers and
// how dense the bubbles under it are (0 to 1, the water's color toward OceanData::bubbleWater's), and the mean surface's
// normal there (the planet's) and how wide the pixel's footprint is there (m, the longer of its sides)
struct OceanPixel
{
	float3 normal;
	float roughness;
	float anisotropy;
	float2 along;
	float foam;
	float bubbles;
	float3 up;
	float wide;
};

// the foam's albedo: whitecaps' reflectance, about 40% and flat across the visible (Dierssen 2019's measurements, which put
// Whitlock et al. 1982's 55% too high)
static const float kOceanFoamAlbedo = 0.4;
// and the share of the light that comes to it it lets through to the other side, as diffuse as what it reflects: what it
// doesn't reflect, the air and water it is made of absorbing next to nothing over its depth (seen from under the water, see
// ShadeSeaBelow)
static const float kOceanFoamThrough = 1.0 - kOceanFoamAlbedo;
// how much of the foam's light it takes through the mean surface, whichever way its facet faces (Surface::seaFoam): a heap
// of bubbles the light goes far through, so a wave's side away from the sun is nearly as bright as the one toward it; the
// rest by its facet
static const float kOceanFoamLevel = 0.8;


// a cascade's image at uv (its own: one copy's, see OceanTiles) by Catmull-Rom's bicubic of its finest mip's texels, in five
// bilinear taps (the four corners' weights, under 0.6% each, left out and the rest's renormalized): smooth across the texels'
// edges, where the bilinear filter has kinks that a footprint under a texel shows (the foam's edges straight and cornered,
// the glints' creases), and the texels' own values at their centers, as the bilinear filter's
float4 OceanCatmullRom(Texture2D image, SamplerState wrap, float2 uv)
{
	const float size = float(SHADER_TYPES_OCEAN_SIZE);
	float2 position = frac(uv) * size;
	float2 center = floor(position - 0.5) + 0.5;
	float2 f = position - center;
	float2 w0 = f * (-0.5 + f * (1.0 - 0.5 * f));
	float2 w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
	float2 w2 = f * (0.5 + f * (2.0 - 1.5 * f));
	float2 w3 = f * f * (-0.5 + 0.5 * f);
	float2 w12 = w1 + w2;
	float2 at0 = (center - 1.0) / size;
	float2 at12 = (center + w2 / w12) / size;
	float2 at3 = (center + 2.0) / size;
	float4 sum = image.SampleLevel(wrap, float2(at12.x, at0.y), 0.0) * (w12.x * w0.y) + image.SampleLevel(wrap, float2(at0.x, at12.y), 0.0) * (w0.x * w12.y) +
				 image.SampleLevel(wrap, at12, 0.0) * (w12.x * w12.y) + image.SampleLevel(wrap, float2(at3.x, at12.y), 0.0) * (w3.x * w12.y) +
				 image.SampleLevel(wrap, float2(at12.x, at3.y), 0.0) * (w12.x * w3.y);
	return sum / (w12.x * w0.y + w0.x * w12.y + w12.x * w12.y + w3.x * w12.y + w12.x * w3.y);
}

// one of a cascade's copies at a pixel (see OceanTiles), at uv in it over the footprint dx, dy: its displacement (and
// divergence squared), the means of its slopes and derivatives and of its derivative across (Catmull-Rom's as far as smooth
// says), the covariance of its slopes among the texels the footprint averages (as far as texels says), and how far its
// slopes go across the footprint's two sides (xy along dx, zw along dy: the slopes' differences a texel apart each way, by
// the sides in texels, each at most one; as far as texels leaves), which is what a footprint within a texel averages away
struct OceanPixelCopy
{
	float4 displacement;
	float4 slopes;
	float dxz;
	float3 covariance;
	float4 across;
};

OceanPixelCopy OceanPixelCopyAt(uint displacementImage, uint cascade, SamplerState wrap, float2 uv, float2 dx, float2 dy, float texels, float smooth)
{
	OceanPixelCopy copy;
	copy.displacement = gTextures[displacementImage].SampleGrad(wrap, uv, dx, dy);
	float4 slopes = gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleGrad(wrap, uv, dx, dy);
	float4 moments = gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleGrad(wrap, uv, dx, dy);
	copy.covariance = texels * float3(max(moments.x - slopes.x * slopes.x, 0.0), max(moments.y - slopes.y * slopes.y, 0.0), moments.z - slopes.x * slopes.y);
	copy.across = 0.0;
	if (texels < 1.0)
	{
		const float size = float(SHADER_TYPES_OCEAN_SIZE);
		Texture2D image = gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade];
		float2 alongX = image.SampleLevel(wrap, uv + float2(0.5 / size, 0.0), 0.0).xy - image.SampleLevel(wrap, uv - float2(0.5 / size, 0.0), 0.0).xy;
		float2 alongZ = image.SampleLevel(wrap, uv + float2(0.0, 0.5 / size), 0.0).xy - image.SampleLevel(wrap, uv - float2(0.0, 0.5 / size), 0.0).xy;
		float2 sideX = dx * size / max(length(dx) * size, 1.0);
		float2 sideY = dy * size / max(length(dy) * size, 1.0);
		copy.across = sqrt(1.0 - texels) * float4(alongX * sideX.x + alongZ * sideX.y, alongX * sideY.x + alongZ * sideY.y);
	}
	copy.slopes = slopes;
	copy.dxz = moments.w;
	if (smooth > 0.0)
	{
		copy.slopes = lerp(slopes, OceanCatmullRom(gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade], wrap, uv), smooth);
		copy.dxz = lerp(moments.w, OceanCatmullRom(gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade], wrap, uv).w, smooth);
	}
	return copy;
}

// the sea's surface as a footprint wide (m) across smooths it, at a place (m across the sea): what the light that comes
// into the water takes for the surface it comes in through (OceanWaterLight). its normal, by the cascades' slopes at the
// mips that wide (their copies blended as OceanPixelAt blends them; the blend's own slopes, the weights' gradients times
// the displacements, a hundredth of the waves', left out), and the covariance of the slopes the footprint averages away
// (as OceanLobe takes it: the mips' moments less the slopes' squares, counted from a texel across, and the waves' too
// short for the finest cascade). a cascade whose patch is no wider than the footprint is all averaged away: its moments'
// last mip, one texel, whichever copy
struct OceanSmooth
{
	float3 normal;
	float3 covariance;
};

OceanSmooth OceanSmoothAt(OceanData ocean, float2 place, float wide)
{
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	float4 slopes = 0.0;
	float dxz = 0.0;
	float2 wind = ocean.waves.wind.xy;
	OceanSmooth smooth;
	smooth.covariance = 0.5 * ocean.surface.z * (1.0 - ocean.surface.w) * float3(1.0, 1.0, 0.0) +
						ocean.surface.z * ocean.surface.w * float3(wind.x * wind.x, wind.y * wind.y, wind.x * wind.y);
	[ForceUnroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.waves.cascadeSizes[cascade];
		if (wide >= size)
		{
			smooth.covariance += gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleLevel(wrap, 0.5, log2(float(SHADER_TYPES_OCEAN_SIZE))).xyz;
			continue;
		}
		float texelsWide = wide * float(SHADER_TYPES_OCEAN_SIZE) / size;
		float lod = max(log2(texelsWide), 0.0);
		float texels = saturate(texelsWide - 1.0);
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		[ForceUnroll]
		for (uint corner = 0u; corner < 3u; corner++)
		{
			float weight = tiles.weights[corner];
			if (weight <= 0.0)
				continue;
			float2 uv = place / size + tiles.offsets[corner];
			float4 copySlopes = gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleLevel(wrap, uv, lod);
			float4 moments = gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleLevel(wrap, uv, lod);
			slopes += weight * copySlopes;
			dxz += weight * moments.w;
			smooth.covariance += weight * weight * texels *
								 float3(max(moments.x - copySlopes.x * copySlopes.x, 0.0), max(moments.y - copySlopes.y * copySlopes.y, 0.0), moments.z - copySlopes.x * copySlopes.y);
		}
	}
	smooth.normal = OceanSurfaceNormal(slopes, dxz, place, ocean.surface.y);
	return smooth;
}

// the sea at a pixel of its surface, at its undisplaced place (m across the sea): its normal by every cascade's slopes over the
// pixel's footprint there (filtered as the textures are, anisotropically, the view's lod bias taken), so that what the geometry
// can't hold is in the normals as far as a pixel resolves it; and its lobe by the slopes' covariance the footprint averages
// away (each cascade's mean squares and product of the slopes, its moments' mips, less the mean slopes'; within a texel the
// slopes' own change across the footprint, so that a glint narrower than a pixel is as bright as the share of the pixel it
// covers wherever in it a sample falls, and holds still under the upscaler's jitter), and the waves' too
// short for the finest cascade (OceanData::surface's z, more of it along the wind by its w): Bruneton et al. 2010's seamless
// sea, its waves geometry near, normals farther and the lobe of a rough mirror toward the horizon, stretched as the slopes are
// (OceanLobe). and the share of the footprint foam covers, and the bubbles under it: each cascade that breaks into foam its
// own, of each copy where its own surface is a whitecap now (OceanWhitecaps: by the Jacobian of its derivatives filtered over a
// footprint at least kOceanWhitecapBlur texels across, so that its edges are soft, and the variance of their divergence that
// footprint averages away, its displacement image's w less its mean squared, of its waves longer than the whitecap scale where
// it cuts its band (its whitecaps' image's): no softer than that, or crests that come near the threshold and never cross it
// would carry foam along that their texels never keep, and leave none behind) and of what its texels keep of the
// whitecaps before (the foam's image, faded since its step: the young's, and the middle's and the old's spread over
// kOceanFoamSpread's texels, streaked along the wind), all at the place moved a little, so that their edges are ragged
// (kOceanFoamRagged), its copies' by their weights squared as the variances; the whitecaps and their young foam dense, the rest
// lace, foam where any cascade's is, by its texture (OceanFoam), its dense share gathered first on the crests of the waves
// too short to break (OceanFoamGathered); and bubbles under the whitecaps and their young and middle foam, spread
OceanPixel OceanPixelAt(float2 place)
{
	uint frameIndex = gPushConstants.frameIndex;
	OceanData ocean = gOceanData[frameIndex][0];
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	float4 derivatives = FirstTexCoordDerivatives(place) * exp2(gViewData[frameIndex][gShadingViewId].textureLodBias);
	float4 slopes = 0.0;
	float dxz = 0.0;
	// (the shorter waves' covariance: half their variance each way, and the share more along the wind on it)
	float2 wind = ocean.waves.wind.xy;
	float3 covariance = 0.5 * ocean.surface.z * (1.0 - ocean.surface.w) * float3(1.0, 1.0, 0.0) +
						ocean.surface.z * ocean.surface.w * float3(wind.x * wind.x, wind.y * wind.y, wind.x * wind.y);
	float4 slopesAcross = 0.0;
	float2 shorter = 0.0;
	float denseBare = 1.0;
	float laceBare = 1.0;
	float streaksBare = 1.0;
	float newBare = 1.0;
	float bubblesBare = 1.0;
	// (at least as much as the Ocean section asks, OceanData::foamTrailStreaks: under kOceanFoamDrawnWinds.x the wind
	// draws none, and no other setting of the trails made a streak there)
	float drawn = max(OceanFoamDrawn(ocean.waves.wind.z), ocean.foamTrailStreaks);
	float2 ragged = OceanFoamRagged(place);
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	uint cut = OceanWhitecapCut(ocean);
	[ForceUnroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.waves.cascadeSizes[cascade];
		float2 uv = place / size;
		float2 dx = derivatives.xy / size;
		float2 dy = derivatives.zw / size;
		// (a footprint under a texel across averages no texels: the bilinear filter's mean square less its mean squared is
		// then the spread of the texel's corners, by where in the texel the place is, none at its center. so the texels'
		// covariance counts from a texel across, whole from two, where the mips hold it, and what is left of it is the
		// slopes' own change across the footprint (OceanPixelCopy::across); and the slopes and derivatives are Catmull-Rom's,
		// from half a texel down, where the bilinear filter's kinks show)
		float wide = sqrt(max(dot(dx, dx), dot(dy, dy))) * float(SHADER_TYPES_OCEAN_SIZE);
		float texels = saturate(wide - 1.0);
		float smooth = saturate(2.0 - 2.0 * wide);
		// (the triangle's corners' copies blended, the means by the weights and their gradients, the variances by the weights
		// squared; a copy out of its corner's reach, its weight and gradient 0, not sampled)
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		float dense = 0.0;
		float lace = 0.0;
		float streaks = 0.0;
		float newest = 0.0;
		float bubbles = 0.0;
		// (what the texels keep, faded since their last step: as from 1 by their lives, near enough over a frame's steps; the
		// middle's and the old's spread, as the footprint's sides, along the wind and across it; and the whitecaps' footprint,
		// each side at least kOceanWhitecapBlur texels)
		bool breaks = OceanBreaks(ocean, cascade);
		float2 alongStill = wind * (kOceanFoamStreak / float(SHADER_TYPES_OCEAN_SIZE));
		float2 acrossStill = float2(-wind.y, wind.x) / float(SHADER_TYPES_OCEAN_SIZE);
		// (drawn by the wind, the aged foam's spread longer along it and narrower across, over the same area; and a coarse
		// cascade's foam looked up at a place moved by its texels' size, OceanFoamRaggedTexels)
		float longer = 1.0 + kOceanFoamDrawnSpread * drawn;
		float2 along = alongStill * longer;
		float2 across = acrossStill / sqrt(longer);
		// (the front's depth, of the cascade's breaking waves' length, downwind)
		float2 ahead = wind * (kOceanFoamFront * kTwoPi * ocean.breakingSpeeds[cascade] * ocean.breakingSpeeds[cascade] / (kOceanGravity * size));
		// (and by the breakers' lead: what its texels hold shows the way its breaking waves go in that time downwind of them,
		// OceanData::breakLead)
		float2 raggedTexels = ragged;
		if (breaks)
			raggedTexels += OceanFoamRaggedTexels(place, size / float(SHADER_TYPES_OCEAN_SIZE), cascade) - wind * (ocean.breakLead * ocean.breakingSpeeds[cascade]);
		const float blur = kOceanWhitecapBlur / float(SHADER_TYPES_OCEAN_SIZE);
		float2 blurX = dx * max(1.0, blur / max(length(dx), 1e-12));
		float2 blurY = dy * max(1.0, blur / max(length(dy), 1e-12));
		[ForceUnroll]
		for (uint corner = 0u; corner < 3u; corner++)
		{
			float weight = tiles.weights[corner];
			if (weight <= 0.0)
				continue;
			OceanPixelCopy copy = OceanPixelCopyAt(current + cascade, cascade, wrap, uv + tiles.offsets[corner], dx, dy, texels, smooth);
			float tileDxz;
			slopes += weight * copy.slopes + OceanTileSlopes(copy.displacement.xyz, float2(tiles.gradientsX[corner], tiles.gradientsZ[corner]), tileDxz);
			dxz += weight * copy.dxz + tileDxz;
			covariance += weight * weight * copy.covariance;
			slopesAcross += weight * copy.across;
			// (the waves too short to break: their divergence over the footprint and its variance the footprint averages away,
			// the cascades' that don't break and the rest of the one the whitecap scale cuts, its own less its whitecaps' image's)
			if ((!breaks || cascade == cut) && cascade + 1u < SHADER_TYPES_OCEAN_CASCADE_COUNT)
			{
				float2 divergence = float2(copy.slopes.z + copy.slopes.w, copy.displacement.w);
				if (breaks)
				{
					float4 longer = gTextures[SHADER_TYPES_OCEAN_WHITECAP_TEXTURE].SampleGrad(wrap, uv + tiles.offsets[corner], dx, dy);
					divergence -= float2(longer.x + longer.y, longer.w);
					divergence.y -= 2.0 * (longer.x + longer.y) * divergence.x;
				}
				shorter += float2(weight * divergence.x, weight * weight * max(divergence.y - divergence.x * divergence.x, 0.0));
			}
			if (breaks)
			{
				// (at the ragged place: the copy's Jacobian there over the whitecaps' footprint, and the variance of its
				// divergence that footprint averages away, of its derivatives and its displacement image's w, or of the cut
				// cascade's whitecaps' image)
				float2 at = raggedTexels / size + tiles.offsets[corner];
				float4 blurred;
				if (cascade == cut)
					blurred = gTextures[SHADER_TYPES_OCEAN_WHITECAP_TEXTURE].SampleGrad(wrap, at, blurX, blurY);
				else
					blurred = float4(
						gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleGrad(wrap, at, blurX, blurY).zw,
						gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleGrad(wrap, at, blurX, blurY).w,
						gTextures[current + cascade].SampleGrad(wrap, at, blurX, blurY).w);
				float divergence = blurred.x + blurred.y;
				float away = max(blurred.w - divergence * divergence, 0.0);
				float whitecap = OceanWhitecaps(ocean.whitecapThreshold, OceanJacobian(blurred.xyz), away);
				// (its front: where the surface the front's depth ahead isn't a whitecap; the rest of it wake)
				float3 beyond;
				if (cascade == cut)
					beyond = gTextures[SHADER_TYPES_OCEAN_WHITECAP_TEXTURE].SampleGrad(wrap, at + ahead, blurX, blurY).xyz;
				else
					beyond = float3(
						gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleGrad(wrap, at + ahead, blurX, blurY).zw,
						gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleGrad(wrap, at + ahead, blurX, blurY).w);
				float front = whitecap * (1.0 - OceanWhitecaps(ocean.whitecapThreshold, OceanJacobian(beyond), away));
				float crest = front + kOceanFoamWake * (whitecap - front);
				float4 plain = gTextures[SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascade].SampleGrad(wrap, at, dx, dy);
				float young = plain.x;
				float fresh = plain.z;
				float2 spread = gTextures[SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascade].SampleGrad(wrap, at, dx + along * kOceanFoamSpread.x, dy + across * kOceanFoamSpread.x).xy;
				float old = gTextures[SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascade].SampleGrad(wrap, at, dx + along * kOceanFoamSpread.y, dy + across * kOceanFoamSpread.y).w;
				// (the wake: the young foam, but what the wind has drawn of it past its fresh part, which is streaks as the
				// aged foam it draws is; the rest of the aged lace. and what is new, which the streaks under it give way to)
				// (the wake's dense share is of what the breakers leave behind too: as much of it as OceanData::foamTrails
				// says, at most all. left whole, the trails' setting did nothing to the white streaks behind the breakers
				// of a heavy swell, which are the most of what they leave: the user's report)
				float wake = fresh + (young - fresh) * (1.0 - drawn);
				dense += weight * weight * (1.0 - (1.0 - crest) * (1.0 - kOceanFoamWake * saturate(ocean.foamTrails) * wake));
				lace += weight * weight * saturate((1.0 - kOceanFoamWake) * wake + (1.0 - drawn) * (spread.y + old));
				streaks += weight * weight * saturate(drawn * (young - fresh + spread.y + old));
				newest += weight * weight * max(whitecap, fresh);
				// (the bubbles under it: the young foam's, which rise and are gone as it ages)
				float under = spread.x;
				if (drawn > 0.0)
					under = gTextures[SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascade].SampleGrad(wrap, at, dx + alongStill * kOceanFoamSpread.x, dy + acrossStill * kOceanFoamSpread.x).x;
				bubbles += weight * weight * max(whitecap * whitecap, under * under);
			}
		}
		denseBare *= 1.0 - dense;
		laceBare *= 1.0 - lace;
		streaksBare *= 1.0 - streaks;
		newBare *= 1.0 - newest;
		bubblesBare *= 1.0 - bubbles;
	}
	// (the slopes across the footprint, a pixel's two sides: as a field going evenly across each, a twelfth of its change
	// squared)
	covariance += float3(
					  dot(slopesAcross.xz, slopesAcross.xz), dot(slopesAcross.yw, slopesAcross.yw),
					  slopesAcross.x * slopesAcross.y + slopesAcross.z * slopesAcross.w) /
				  12.0;
	OceanPixel pixel;
	pixel.normal = OceanSurfaceNormal(slopes, dxz, place, ocean.surface.y);
	float4 lobe = OceanLobe(covariance);
	pixel.roughness = lobe.x;
	pixel.anisotropy = lobe.y;
	pixel.along = lobe.zw;
	float3 crests = float3(kOceanFoamCrests * shorter.x, kOceanFoamCrests * kOceanFoamCrests * float2(shorter.y, ocean.shorterDivergence));
	// (gathered: the dense foam alone, the whitecaps' and their wakes'; the lace and the streaks stay as the wind drew them)
	// (and as much of them as the breakers leave behind, OceanData::foamTrails)
	float lace = saturate((1.0 - laceBare) * ocean.foamTrails);
	float streaks = saturate((1.0 - streaksBare) * newBare * ocean.foamTrails);
	float dense = OceanFoamGathered(1.0 - denseBare, crests);
	pixel.foam = OceanFoam(
		place, wind, kTwoPi / (ocean.whitecapWaveNumber * kOceanFoamTextureScale), dense, lace, streaks, float2(ocean.foamTrailBlur, ocean.foamTrailCurl),
		max(length(derivatives.xy), length(derivatives.zw)), ocean.waves.timeSteps, ocean.waves.timeRest);
	pixel.bubbles = 1.0 - bubblesBare;
	pixel.up = normalize(float3(place.x, ocean.surface.y, place.y));
	pixel.wide = sqrt(max(dot(derivatives.xy, derivatives.xy), dot(derivatives.zw, derivatives.zw)));
	return pixel;
}

// the spray (see SHADER_TYPES_OCEAN_SPRAY_LEVEL_COUNT, docs/ocean-plan.md): water thrown up along the front of a breaking crest.
// a slot's burst begins as the front of a whitecap passes its place (OceanSprayBurstAt, from the foam texels' gOceanBreaks)
// and lives SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS steps; its sprites (OceanSprayVertex) leave over kOceanSprayEmit s, each on a
// flight of its own in closed form from the burst's point of the surface now: the same time makes the same spray, however the
// frames took it. a burst is thrown downwind at kOceanSprayThrow of its breaker's speed and up at kOceanSprayLift of it, its
// way within kOceanSprayTurn radians of the wind, as strongly as a noise along the front says (jets: cells kOceanSprayJets of
// its breaking waves' speed squared over g across); each sprite from half to one and a half of that, plus kOceanSprayScatter
// of its speed any way, and then falls: gravity, and the air's drag toward the wind's drift (kOceanSprayDrift of the wind's
// speed downwind). its sprites are its mist, the first kOceanSprayMistSprites, and clumps of droplets. a clump's drag is
// kOceanSprayDrag (1/s) up to twice it, the smaller clumps the more, and it is drawn as a streak along its way over
// kOceanSprayShutter s. a wisp of mist is of radius kOceanSprayMistRadius of the breaking waves' speed squared over g (from 0.6
// to 1.4 of it), growing by kOceanSpraySpread of it a second and thinning as it does, of drag kOceanSprayMistDrag up to twice
// it, settling at kOceanSprayMistFall (m/s) at last, worn away over kOceanSprayMistLife of the breaking waves' speed over g
// (twice that in a gale), as much of it as the wind is between kOceanSprayMistWind's speeds (m/s at 10 m; a quarter of it
// below them), and smeared along its way over kOceanSprayMistSmear s
static const float kOceanSprayThrow = 0.5;
static const float kOceanSprayLift = 0.45;
// (a clump's speed upward from kOceanSprayRise.x of that to its y more, the higher the fewer: most roll over the crest
// low and fall onto the water ahead, a few fly)
static const float2 kOceanSprayRise = float2(0.15, 1.1);
static const float kOceanSprayScatter = 0.25;
// (the scatter's part upward this much of it: the water goes forward off the crest, not up out of it; how high it is thrown
// goes by the wind, which tears it off and carries it: its speed upward times the wind's over kOceanSprayLoft.x (m/s at
// 10 m), within its y and z; and by its own breaker: the front's speed between the texels it passed, within
// kOceanSprayFrontSpeeds of its cascade's breaking waves')
static const float kOceanSprayScatterUp = 0.3;
// (a burst begins this long (s) before the front reaches its place, as it passes the place its cascade's breaking waves go
// in that time upwind: the spray is there first, and the foam comes up under it)
static const float kOceanSprayLead = 0.3;
static const float3 kOceanSprayLoft = float3(22.0, 0.25, 1.0);
static const float2 kOceanSprayFrontSpeeds = float2(0.6, 1.25);
// (a front faster than this many times its cascade's breaking waves' speed throws from its leading edge alone, where the
// texel downwind didn't break with it: a whitecap that comes up all at once throws nothing from its middle)
static const float kOceanSprayFastest = 3.0;
// (a clump leaves from a place of its own about its burst's, within kOceanSpraySpot of its cells each way: a front throws
// along its length, not from points. it splashes onto the water: where it falls back it bounces kOceanSprayBounces times,
// the first off at kOceanSprayBounce.x to y of the speed it hit the water at, each later one kOceanSprayBounceKeep of the
// one before, kOceanSprayBounceAngles.x to y radians up from the water and turned up to kOceanSprayBounceTurn radians,
// splashed kOceanSpraySplash wider each time (twice at most); then it skids on in the foam, slowing at kOceanSpraySkid a
// second and curling up to kOceanSprayCurl radians aside, and is gone after up to kOceanSprayLie s, each its own time. its
// height is over the water under it, its hops without the air's drag, which its speed upward is less by kOceanSprayHop for)
static const float kOceanSpraySpot = 1.5;
static const uint kOceanSprayBounces = 2u;
static const float2 kOceanSprayBounce = float2(0.5, 0.8);
static const float2 kOceanSprayBounceAngles = float2(0.7, 1.2);
static const float kOceanSprayBounceKeep = 0.7;
static const float kOceanSprayBounceTurn = 1.2;
static const float kOceanSpraySplash = 0.35;
static const float kOceanSprayLie = 1.5;
static const float kOceanSpraySkid = 3.0;
static const float kOceanSprayCurl = 1.5;
static const float kOceanSprayHop = 0.85;
// (a clump is foam in the air: this much of its light is the foam's where it falls (OceanSprayBurst::settled) from the
// start, the rest its drops' kOceanSprayClumpLight times the mist's (many of them together scatter it many times), and all
// of it the foam's once it has bounced)
static const float kOceanSprayFoamLight = 0.75;
static const float kOceanSprayClumpLight = 1.4;
static const float kOceanSprayTurn = 0.8;
static const float kOceanSprayEmit = 0.6;
static const float kOceanSprayDrift = 0.25;
// (its water flies in clumps, each a sprite of droplets: of radius kOceanSprayClump (m) down to kOceanSprayClumpFiner octaves
// under it, the smaller the more, and as much larger as its level's bursts are fewer; its droplets a cell of
// kOceanSprayDropCell (m) each, of radius kOceanSprayDropRadius.x to y of that, which fly apart by kOceanSprayClumpSpread of
// the clump's radius a second (for a second) and fewer by kOceanSprayClumpWorn of them over its life)
static const float kOceanSprayClump = 0.5;
// (and no larger than this of its breaking waves' speed squared over g: small waves throw small clumps)
static const float kOceanSprayClumpWaves = 0.08;
static const float kOceanSprayClumpFiner = 4.0;
static const float kOceanSprayClumpSpread = 0.4;
static const float kOceanSprayClumpWorn = 0.5;
static const float kOceanSprayDropCell = 0.035;
static const float2 kOceanSprayDropRadius = float2(0.08, 0.5);
// (the mean area of a droplet in its cell: of a radius kOceanSprayDropRadius.x to y by a uniform roll cubed)
static const float kOceanSprayDropMean = kPi * (kOceanSprayDropRadius.x * kOceanSprayDropRadius.x +
	0.5 * kOceanSprayDropRadius.x * (kOceanSprayDropRadius.y - kOceanSprayDropRadius.x) +
	(kOceanSprayDropRadius.y - kOceanSprayDropRadius.x) * (kOceanSprayDropRadius.y - kOceanSprayDropRadius.x) / 7.0);
// (a droplet is up to 1 + kOceanSprayDropLonger times as long as wide, over the same area, turned up to kOceanSprayDropTurn
// radians from its clump's way; a clump fades into what is behind it over twice its radius, kOceanSprayDropSoft (m) at most)
static const float kOceanSprayDropLonger = 2.0;
static const float kOceanSprayDropTurn = 1.0;
static const float kOceanSprayDropSoft = 0.12;
// (droplets a pixel can't tell apart are drawn as flecks of them: cells twice as large each level, so that a cell is
// kOceanSprayFleckPixels pixels at least, a level fading into the next, and no fewer than kOceanSprayFleckFewest a clump's
// radius: past that, the next level is the droplets' mean cover (else a clump far off were one droplet its size)
static const float kOceanSprayFleckPixels = 5.0;
static const float kOceanSprayFleckFewest = 2.0;
// (a fleck of so many merged cells each way is that to this power wider than a droplet of its cell, and as much fainter
// by its area: far off, droplets a mottled veil, not larger droplets)
static const float kOceanSprayFleckSpread = 0.5;
// (a clump has more droplets toward some of its corners than others: each corner's share of them 1 more or less by
// hash, of this deviation, within none and all)
static const float kOceanSprayLobes = 0.85;
static const float kOceanSprayDrag = 1.2;
static const float kOceanSprayShutter = 1.0 / 70.0;
static const float kOceanSprayMistRadius = 0.1;
static const float kOceanSpraySpread = 2.0;
static const float kOceanSprayMistDrag = 3.0;
static const float kOceanSprayMistFall = 0.6;
static const float kOceanSprayMistSmear = 0.06;
// (a wisp shows nothing farther than this of its radius from its streak, see FragmentSpray: its density, at most
// (1 - r^2)^2, is over its cut (a sixth while it is new, more as it wears) inside r = (1 - 6^-1/2)^1/2 = 0.7693 alone)
static const float kOceanSprayWispReach = 0.77;
static const float kOceanSprayMistLife = 0.9;
static const float2 kOceanSprayMistWind = float2(6.0, 20.0);
static const float kOceanSprayJets = 0.6;
// a clump's droplets' coverage and a wisp's at its birth; a sprite's fade in (s); how many of a burst's sprites are mist, its
// first
static const float kOceanSprayCoverage = 1.0;
static const float kOceanSprayMist = 0.25;
static const float kOceanSprayFadeIn = 0.03;
static const uint kOceanSprayMistSprites = SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES / 32u;
// PROTOTYPE (splashes): the next so many of a burst's sprites are splashes, the white water's mass: large sprites drawn out
// along their way, each a texture of its own: a core of lumps (a noise's folds, churning, lit as a surface of their heights
// is), threads about it where the sheet tears, and fine droplets off its rim; the core worn away into the threads and the
// droplets as it ages
static const uint kOceanSprayBillowSprites = 12u;
static const float kOceanSprayBillowRadius = 0.06;
static const float kOceanSprayBillowSpread = 0.5;
static const float kOceanSprayBillowDrag = 1.2;
static const float kOceanSprayBillowLife = 1.1;
static const float kOceanSprayBillowDensity = 0.08;
static const float kOceanSprayBillowCover = 1.0;
// (a mound on the water: seen level this high of its width, round from above; its hops this of a clump's. its lumps so
// many a radius, as rough, their edge this of the dome's height, churning at so many radians a second; lit by how its
// height falls toward the sun over bump.x of a cell, bump.y strong, from shade.x to y, its folds darker by fold)
static const float kOceanSprayBillowFlat = 0.35;
static const float kOceanSprayBillowHop = 0.15;
static const float kOceanSprayBillowCells = 4.0;
static const float kOceanSprayBillowRough = 0.55;
static const float kOceanSprayBillowEdge = 0.05;
static const float kOceanSprayBillowSwirl = 2.0;
static const float2 kOceanSprayBillowBump = float2(0.12, 1.2);
static const float2 kOceanSprayBillowShade = float2(0.6, 1.2);
static const float kOceanSprayBillowFold = 0.3;
// (a coarser level keeps its clumps of droplets up to clumpLevels.x times the finest cells, none from its y: far off the
// splashes alone)
static const float2 kOceanSprayClumpLevels = float2(2.0, 4.0);
// (a coarser level's billows no smaller than this of its cells, and each from a place of its own about its burst's)
static const float kOceanSprayBillowCell = 0.4;
static const float kOceanSprayBillowSoft = 0.3;
// (its core where the lumps stand over this of the dome's height when it leaves, and over that worn away: ragged and with
// holes from the start)
static const float2 kOceanSprayBillowWear = float2(0.3, 2.3);
// (it rides the water as a clump does, hop by hop, its middle this of its radius over it)
static const float kOceanSprayBillowLift = 0.25;
// (and rolls on with its breaker: this of a turn's angle for its way over the water a radius, about the level axis across
// its way, as much of it as the eye looks along that axis)
static const float kOceanSprayBillowRoll = 0.6;
// PROTOTYPE: a fragment's weight in its pixel's mean, by its distance: the square of nearer.x (m) over it, nearer.y at
// least, 1 at most (times nearer.z, for the layer's precision): a near sprite's light shows before a far one's
static const float3 kOceanSprayNearer = float3(4.0, 1e-4, 64.0);
// (a burst of a coarser level draws as many fewer of its clumps as its cells are larger, kOceanSprayFewest at least, each
// as much larger: far off a few large ones, their droplets flecks, lying along the water)
static const float kOceanSprayFewest = 6.0;
// a sprite's radius at least (pixels: a smaller one grown to it, fainter by the area it gained, so a far one doesn't shimmer)
static const float kOceanSprayLeastPixels = 0.75;
// how many of the cascades, the longest first, make the surface a sprite ends on (the rest are ripples on it)
static const uint kOceanSprayHeightCascades = 2u;
// a front slower than this many steps a texel is none (a whitecap that stands)
static const float kOceanSprayPace = 32.0;
// water's drops scatter nearly all the light they take: by their phase function (per steradian), a forward lobe
// (Cornette and Shanks', large drops' diffraction and refraction) and the light a cloud of them scatters many times, as a
// Lambertian sphere does (a dense clump bright on its sun's side, as foam is)
static const float kOceanSprayAlbedo = 0.95;
static const float kOceanSprayForward = 0.6;
static const float kOceanSprayAnisotropy = 0.75;
// the layer's sum of light is kept at this share of it, so that the drops toward the sun don't overflow its half floats
static const float kOceanSprayLightScale = 1.0 / 16.0;

float OceanSprayPhase(float cosine)
{
	float back = clamp(-cosine, -1.0, 1.0);
	float phase = acos(back);
	float sphere = 2.0 / (3.0 * kPi * kPi) * (sin(phase) + (kPi - phase) * back);
	return kOceanSprayForward * SkyCornetteShanksPhase(cosine, kOceanSprayAnisotropy) + (1.0 - kOceanSprayForward) * sphere;
}

// a foam texel's last whitecap (see gOceanBreaks), the texel wrapped
uint OceanBreakAt(uint cascade, int2 texel)
{
	uint2 wrapped = uint2(texel) & (SHADER_TYPES_OCEAN_SIZE - 1u);
	return gOceanBreaks[(cascade * SHADER_TYPES_OCEAN_SIZE + wrapped.y) * SHADER_TYPES_OCEAN_SIZE + wrapped.x];
}

// the surface's displacement at a place (m; x and z across the sea, y up), of its first so many cascades, each's texels at
// least spacing (m) across: for the spray, which is thrown from the surface and ends on it
float3 OceanSprayDisplacement(OceanData ocean, float2 place, float spacing, uint cascadeCount)
{
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	float3 displacement = 0.0;
	[ForceUnroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		if (cascade >= cascadeCount)
			break;
		float size = ocean.waves.cascadeSizes[cascade];
		float lod = max(log2(spacing * float(SHADER_TYPES_OCEAN_SIZE) / size), 0.0);
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		[ForceUnroll]
		for (uint corner = 0u; corner < 3u; corner++)
			if (tiles.weights[corner] > 0.0)
				displacement += tiles.weights[corner] * gTextures[current + cascade].SampleLevel(wrap, place / size + tiles.offsets[corner], lod).xyz;
	}
	return displacement;
}

// how far a point (world space) is under the sea's surface (m; over it, negative): under its mean level, or, with the
// waves (where the caller's pass has their images) and within their reach of that level (OceanData::seaHeight), under
// the surface over it, so that the waterline on what stands in the sea moves with them and what goes by the depth (the
// water's light, the Ocean Light volume's slices) follows the surface, not a level a crest stands over: the undisplaced
// place whose point is over it found in two steps of the cascades that carry the surface's height (as a sprite's, see
// kOceanSprayHeightCascades), its height all of theirs: whole within half the waves' reach of the mean level (three of
// the height's standard deviations: a crest higher about one place in a thousand), less past that, none at their reach
// (no seam where the height stops being looked up)
float OceanDepthAt(OceanData ocean, float3 position, bool waves)
{
	float metersPerUnit = gPushConstants.metersPerUnit;
	float depth = (ocean.surface.x - position.y) * metersPerUnit;
	if (waves && abs(depth) < ocean.seaHeight)
	{
		float2 over = position.xz * metersPerUnit;
		float2 from = over - OceanSprayDisplacement(ocean, over, 0.0, kOceanSprayHeightCascades).xz;
		from = over - OceanSprayDisplacement(ocean, from, 0.0, kOceanSprayHeightCascades).xz;
		depth += OceanSprayDisplacement(ocean, from, 0.0, SHADER_TYPES_OCEAN_CASCADE_COUNT).y * saturate(2.0 - 2.0 * abs(depth) / ocean.seaHeight);
	}
	return depth;
}

// how far a view's eye (world space) is under the sea's surface as it is drawn (m; over it, negative; see
// OceanPlaceVertex): the undisplaced place whose point is over it found by every cascade's push across, its height all of
// theirs less the planet's drop there, for the frame's one answer to whether the eye is under (OceanEyeDepth). by
// OceanDepthAt's two cascades the shorter waves' push was left out, and the eye was found under a crest's side a hand
// over the surface drawn: the water's look drawn over the air's for as long as the eye took to rise through that
// (OceanPier, the eye rising 1 cm a frame: 8 frames)
float OceanEyeDepthAt(OceanData ocean, float3 eye)
{
	float metersPerUnit = gPushConstants.metersPerUnit;
	float depth = (ocean.surface.x - eye.y) * metersPerUnit;
	if (!(abs(depth) < ocean.seaHeight))
		return depth;
	float2 over = eye.xz * metersPerUnit;
	float2 from = over;
	for (uint it = 0u; it < 4u; it++)
		from = over - OceanSprayDisplacement(ocean, from, 0.0, SHADER_TYPES_OCEAN_CASCADE_COUNT).xz;
	return depth + OceanSprayDisplacement(ocean, from, 0.0, SHADER_TYPES_OCEAN_CASCADE_COUNT).y - OceanDrop(length(from), ocean.surface.y);
}

// whether a view may see a burst's sprites (see OceanSprayVertex): the box about its point (m) that holds every place they
// go, as large as they get, outside none of a view's planes (the eye's and the four sides, Gribb and Hartmann's from its
// matrix). they drift with the wind's drift all their life, and fly on at the fastest a sprite leaves at (half again its
// launch and the scatter's), slowed by the least drag, on each of a clump's flights (its throw, its hops) and its skid, from
// as far as a clump's own place is; as high as that and the drift (which a hop turns up) throws one, and the sea's surface
// within OceanData::seaHeight of its level, curved by the planet as far out as they go; mist falling at its pace below that
bool OceanSprayInView(OceanData ocean, float3 position, float2 place, float3 launch, float cell)
{
	float metersPerUnit = gPushConstants.metersPerUnit;
	float speed = length(launch) / length(float2(kOceanSprayThrow, kOceanSprayLift * ocean.sprayHeight));
	float fastest = 1.5 * length(launch) + kOceanSprayScatter * speed;
	float drift = kOceanSprayDrift * ocean.waves.wind.z;
	const float life = float(SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS + 1u) / kOceanStepsPerSecond;
	float scale = speed * speed / kOceanGravity;
	float coarser = max(cell / max(ocean.sprayCell, 1e-6), 1.0);
	float clump = min(kOceanSprayClump, kOceanSprayClumpWaves * scale) * coarser * (1.0 + kOceanSprayClumpSpread) * (1.0 + 2.0 * kOceanSpraySplash);
	float wisp = 1.4 * kOceanSprayMistRadius * scale * (1.0 + kOceanSpraySpread * life);
	float froth = 1.4 * max(kOceanSprayBillowRadius * ocean.frothSize * scale, kOceanSprayBillowCell * cell) * (1.0 + kOceanSprayBillowSpread * kOceanSprayBillowLife * speed / kOceanGravity);
	float size = max(max(clump, wisp), froth) + (fastest + drift) * kOceanSprayMistSmear;
	float flights = float(kOceanSprayBounces + 1u) * (fastest + 2.0 * drift) / kOceanSprayDrag + (fastest + drift) * kOceanSprayBounceKeep / kOceanSpraySkid;
	float reach = kOceanSpraySpot * cell + drift * life + flights + size;
	float up = max((fastest + drift) * (fastest + drift) / (2.0 * kOceanGravity), (fastest + kOceanSprayMistFall) / kOceanSprayMistDrag);
	float from = length(place);
	float level = ocean.surface.x * metersPerUnit - OceanDrop(from, ocean.surface.y);
	float bend = reach * (from + reach) / ocean.surface.y;
	float3 low = float3(position.x * metersPerUnit - reach, level - ocean.seaHeight - bend - size - kOceanSprayMistFall * life, position.z * metersPerUnit - reach);
	float3 high = float3(position.x * metersPerUnit + reach, level + ocean.seaHeight + bend + size + up, position.z * metersPerUnit + reach);
	low /= metersPerUnit;
	high /= metersPerUnit;
	uint frameIndex = gPushConstants.frameIndex;
	for (uint viewIt = 0u; viewIt < max(gPushConstants.viewCount, 1u); viewIt++)
	{
		float4x4 m = gViewData[frameIndex][viewIt].viewProjection;
		float4 planes[5] = { m[3], m[3] + m[0], m[3] - m[0], m[3] + m[1], m[3] - m[1] };
		bool outside = false;
		[ForceUnroll]
		for (uint planeIt = 0u; planeIt < 5u; planeIt++)
		{
			float3 corner = select(planes[planeIt].xyz >= 0.0, high, low);
			outside = outside || dot(planes[planeIt].xyz, corner) + planes[planeIt].w < 0.0;
		}
		if (!outside)
			return true;
	}
	return false;
}

// the burst of a slot (a level's cells row by row, the levels one after the other), if it lives: its level's cell about the
// first view's eye (0 at the eye to 1 at the level's edge: faded out across its outer quarter, and in where the finer level
// fades out, as the surface's rings are), its place there by hash; begun when a whitecap's front passed that place
// kOceanSprayLead s on: of the first cascade that breaks (at the ragged place and by the breakers' lead, as the foam is
// looked up: the front is the foam's as it is drawn, OceanData::breakLead; in a copy picked by
// its weight squared), the texel whose middle is just upwind of the place and the one upwind of that, both broken, the nearer
// after the farther and while it still broke: the front went from one to the other in the steps between their whitecaps'
// first steps, and on to the place at that pace, which is when the burst begins (so a front sweeps its texels' places one
// after the other, however coarse they are, and a whitecap that grows back upwind throws nothing, nor one that came up all
// at once but at its leading edge, see kOceanSprayFastest). at its point of the surface now (the cascades' displacement
// there, at the level of its cells), where a view may see its sprites (OceanSprayInView); lit by the air's light (through
// the clouds, the fog and the shadows) by the drops' phase and by the environment's around, isotropically (its mean
// radiance, EnvironmentMean), and the foam there as the sea's surface is (Lambertian, level, of kOceanFoamAlbedo:
// OceanSprayBurst::settled), both seen through the air (the aerial perspective's, at its place in the first view)
bool OceanSprayBurstAt(OceanData ocean, uint slot, out OceanSprayBurst burst)
{
	burst = (OceanSprayBurst)0;
	if (!(ocean.spray > 0.0))
		return false;
	uint frameIndex = gPushConstants.frameIndex;
	const uint cells = SHADER_TYPES_OCEAN_SPRAY_CELLS;
	uint level = slot / (cells * cells);
	uint2 cell = uint2(slot % cells, (slot / cells) % cells);
	float metersPerUnit = gPushConstants.metersPerUnit;
	ViewData view = gViewData[frameIndex][0];
	float2 eye = view.eyePosition.xz * metersPerUnit;
	float spacing = ocean.sprayCell * exp2(float(level));
	int2 grid = int2(floor(eye / spacing)) - int2(cells / 2u) + int2(cell);
	float2 fromEye = (float2(grid) + 0.5) * spacing - eye;
	float away = max(abs(fromEye.x), abs(fromEye.y)) / (0.5 * float(cells) * spacing);
	float weight = saturate(4.0 * (1.0 - away)) * (level > 0u ? saturate(8.0 * away - 3.0) : 1.0);
	if (weight <= 0.0)
		return false;

	// (the slot's hashes: its birth's share of its step, whether it lives, its place in the cell, its copy, its turn, its
	// sprites')
	uint3 cellHash = OceanPcg3d(uint3(asuint(grid), level + 0x632be5abu));
	uint3 b = OceanPcg3d(uint3(cellHash.y, cellHash.x, level));
	uint3 c = OceanPcg3d(b ^ cellHash.zxy);
	uint3 d = OceanPcg3d(c ^ b.yzx);
	const float unit = 1.0 / 16777216.0;
	if (float(b.y >> 8u) * unit >= ocean.spray)
		return false;
	float2 place = (float2(grid) + float2(b.z >> 8u, c.x >> 8u) * unit) * spacing;
	float pick = float(c.y >> 8u) * unit;
	float2 wind = ocean.waves.wind.xy;
	int2 upwind = -int2(round(1.2 * wind));
	float between = -dot(float2(upwind), wind);
	uint broke = SHADER_TYPES_OCEAN_CASCADE_COUNT;
	float steps = 0.0;
	float paced = 0.0;
	[ForceUnroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT; cascade++)
	{
		if (broke < SHADER_TYPES_OCEAN_CASCADE_COUNT || !OceanBreaks(ocean, cascade))
			continue;
		float size = ocean.waves.cascadeSizes[cascade];
		float2 led = place - wind * (kOceanSprayLead * ocean.breakingSpeeds[cascade]);
		OceanTiles tiles = OceanTilesAt(led, cascade, size);
		float3 shares = tiles.weights * tiles.weights;
		uint corner = pick < shares.x ? 0u : (pick < shares.x + shares.y ? 1u : 2u);
		float2 raggedTexels = OceanFoamRagged(led) + OceanFoamRaggedTexels(led, size / float(SHADER_TYPES_OCEAN_SIZE), cascade) -
							  wind * (ocean.breakLead * ocean.breakingSpeeds[cascade]);
		float2 at = frac(raggedTexels / size + tiles.offsets[corner]) * float(SHADER_TYPES_OCEAN_SIZE) - 0.5;
		int2 texel = int2(floor(at - 0.7 * wind + 0.5));
		float ahead = dot(at - float2(texel), wind);
		uint2 kept = uint2(OceanBreakAt(cascade, texel), OceanBreakAt(cascade, texel + upwind));
		uint2 since = kept & 0x3ffu;
		uint2 began = since + ((kept >> 10u) & 0x3ffu);
		if (since.x >= SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS || began.y < began.x || since.y > began.x + SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS)
			continue;
		float pace = float(began.y - began.x) / between;
		float passed = float(began.x) - ahead * pace;
		float least = size * kOceanStepsPerSecond / (float(SHADER_TYPES_OCEAN_SIZE) * kOceanSprayFastest * max(ocean.breakingSpeeds[cascade], 1e-3));
		if (pace < least)
		{
			uint lee = OceanBreakAt(cascade, texel - upwind);
			uint leeSince = lee & 0x3ffu;
			float leeBegan = float(leeSince + ((lee >> 10u) & 0x3ffu));
			if (leeSince < SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS && leeSince <= began.x + SHADER_TYPES_OCEAN_SPRAY_GAP_STEPS && leeBegan + least * between > float(began.x))
				continue;
		}
		if (pace <= kOceanSprayPace && passed > -1.0 && passed < float(SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS))
		{
			broke = cascade;
			steps = passed;
			paced = pace * float(SHADER_TYPES_OCEAN_SIZE) / (size * kOceanStepsPerSecond);
		}
	}
	if (broke >= SHADER_TYPES_OCEAN_CASCADE_COUNT)
		return false;
	// (the texels' steps are the foam's last step's: the time since it, OceanData::foamAge, on top)
	float age = (steps - float(b.x >> 8u) * unit) / kOceanStepsPerSecond + ocean.foamAge;
	if (age <= 0.0)
		return false;

	float3 displacement = OceanSprayDisplacement(ocean, place, spacing, SHADER_TYPES_OCEAN_CASCADE_COUNT);
	float curve = OceanDrop(length(place), ocean.surface.y);
	float3 position = float3(place.x + displacement.x, displacement.y - curve, place.y + displacement.z) / metersPerUnit;
	position.y += ocean.surface.x;
	// (none past the spray's distance from the eye, where its sprites have faded out: see OceanSprayVertex)
	if (distance(position, view.eyePosition.xyz) * metersPerUnit >= ocean.sprayDistance)
		return false;

	// (its breaker's speed: the front's, a texel in so many steps, as far as its cascade's breaking waves' goes)
	float speed = ocean.breakingSpeeds[broke];
	if (paced > 0.0)
		speed = clamp(1.0 / paced, kOceanSprayFrontSpeeds.x * speed, kOceanSprayFrontSpeeds.y * speed);
	float jet = saturate(0.5 + OceanFoamNoise(place / (kOceanSprayJets * speed * speed / kOceanGravity), 33u).x / (2.0 * kOceanNoiseSigma));
	jet *= 2.0 * jet;
	if (jet < 0.02)
		return false;
	float turn = (float(c.z >> 8u) * unit - 0.5) * kOceanSprayTurn;
	float2 forward = float2(wind.x * cos(turn) - wind.y * sin(turn), wind.x * sin(turn) + wind.y * cos(turn));
	float3 launch = float3(forward.x * kOceanSprayThrow, kOceanSprayLift * ocean.sprayHeight, forward.y * kOceanSprayThrow) * (speed * (0.5 + 0.5 * jet));
	if (!OceanSprayInView(ocean, position, place, launch, spacing))
		return false;

	gShadingViewId = 0u;
	gFragmentShadowMask = false;
	float3 toEye = normalize(view.eyePosition.xyz - position);
	float3 light = 0.0;
	// (and the foam's there, which a clump settles into: a Lambertian surface's, level, of the foam's albedo)
	float3 settled = 0.0;
	AerialPerspectiveData air = gAerialPerspectiveData[frameIndex][0];
	if (air.airLight != SHADER_TYPES_NO_SHADOW)
	{
		LightData sun = gLights[air.airLight];
		float3 toLight;
		float3 attenuation = LightAttenuation(air.airLight, sun, position, float3(0.0, 1.0, 0.0), toLight);
		light += sun.intensity.rgb * attenuation * OceanSprayPhase(dot(toLight, -toEye));
		settled += sun.intensity.rgb * attenuation * (saturate(toLight.y) / kPi);
	}
	light += EnvironmentMean(gEnvironment[0]);
	light *= kOceanSprayAlbedo;
	settled += EnvironmentIrradiance(gEnvironment[0], float3(0.0, 1.0, 0.0), position.y);
	settled *= kOceanFoamAlbedo;
	if (air.enabled != 0u)
	{
		float4 clip = mul(view.viewProjection, float4(position, 1.0));
		float2 local = clip.w > 0.0 ? saturate(clip.xy / clip.w * 0.5 + 0.5) : 0.5;
		float3 airLight;
		float3 transmittance;
		AerialPerspectiveAt(air, local, 0u, distance(position, view.eyePosition.xyz), airLight, transmittance);
		light = light * transmittance + airLight;
		settled = settled * transmittance + airLight;
	}

	burst.position = position;
	burst.age = age;
	burst.launch = launch;
	burst.cell = spacing;
	burst.light = light;
	burst.settled = settled;
	burst.coverageHash = f32tof16(weight * max(ocean.spray, 1.0) * min(jet, 1.0)) | (d.x & 0xffff0000u);
	return true;
}

// the slots' bursts (see OceanSprayBurstAt), a thread a slot: each group's live ones gathered at the start of its slots in
// the slots' order (a scan of the group's), and counted (gOceanSprayCounts), so that the spray draws the same bursts in the
// same order each time
groupshared uint gsOceanSprayScan[SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE];

[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE, 1, 1)]
void ComputeOceanSpray(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	uint slot = groupId.x * SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE + threadId.x;
	OceanSprayBurst burst;
	bool live = OceanSprayBurstAt(gOceanData[gPushConstants.frameIndex][0], slot, burst);
	gsOceanSprayScan[threadId.x] = live ? 1u : 0u;
	GroupMemoryBarrierWithGroupSync();
	for (uint offset = 1u; offset < SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE; offset <<= 1u)
	{
		uint before = threadId.x >= offset ? gsOceanSprayScan[threadId.x - offset] : 0u;
		GroupMemoryBarrierWithGroupSync();
		gsOceanSprayScan[threadId.x] += before;
		GroupMemoryBarrierWithGroupSync();
	}
	uint through = gsOceanSprayScan[threadId.x];
	if (live)
		gOceanSpray[groupId.x * SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE + through - 1u] = burst;
	if (threadId.x == SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE - 1u)
		gOceanSprayCounts[groupId.x] = through;
}

// the groups' counts of bursts into where each group's start among the drawn (SHADER_TYPES_OCEAN_SPRAY_STARTS, in the groups'
// order: a thread's run of groups each, its runs' sums scanned), and the draw's arguments (gOceanSprayDraw: an instance
// SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES sprites of six indices, SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES a burst, enough of
// them for all, its record OceanData::sprayRecord)
static const uint kOceanSprayCountRun = (SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT + SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE - 1u) / SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE;

[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE, 1, 1)]
void ComputeOceanSprayCount(uint3 threadId: SV_GroupThreadID)
{
	uint first = threadId.x * kOceanSprayCountRun;
	uint sum = 0u;
	for (uint groupIt = first; groupIt < min(first + kOceanSprayCountRun, SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT); groupIt++)
		sum += gOceanSprayCounts[groupIt];
	gsOceanSprayScan[threadId.x] = sum;
	GroupMemoryBarrierWithGroupSync();
	for (uint offset = 1u; offset < SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE; offset <<= 1u)
	{
		uint before = threadId.x >= offset ? gsOceanSprayScan[threadId.x - offset] : 0u;
		GroupMemoryBarrierWithGroupSync();
		gsOceanSprayScan[threadId.x] += before;
		GroupMemoryBarrierWithGroupSync();
	}
	uint start = gsOceanSprayScan[threadId.x] - sum;
	for (uint groupIt = first; groupIt < min(first + kOceanSprayCountRun, SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT); groupIt++)
	{
		gOceanSprayCounts[SHADER_TYPES_OCEAN_SPRAY_STARTS + groupIt] = start;
		start += gOceanSprayCounts[groupIt];
	}
	if (threadId.x == SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE - 1u)
	{
		const uint sprites = SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES;
		gOceanSprayDraw[0] = 6u * sprites;
		gOceanSprayDraw[1] = (start * SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES + sprites - 1u) / sprites;
		gOceanSprayDraw[2] = 0u;
		gOceanSprayDraw[3] = 0u;
		gOceanSprayDraw[4] = gOceanData[gPushConstants.frameIndex][0].sprayRecord;
	}
}

// a corner of a sprite of a burst's (see SHADER_TYPES_DRAW_FLAG_SPRAY) in a view: the burst (its group's, the last whose bursts
// start at or before it; none past its group's count, the last instance's beyond all of them: a point, which draws nothing);
// the sprite a wisp of its mist (its first kOceanSprayMistSprites) or a clump of droplets (as many of them as its level
// keeps, see kOceanSprayFewest), left at a share of kOceanSprayEmit s after the burst began, its flight since and its
// velocity now in closed form (its throw and its drag its own, by hash: see kOceanSprayThrow; a clump's hops on the water
// too, see kOceanSpraySpot); a quad facing the eye, long along its velocity across the view by what it moves in its
// shutter's time (fainter by the area that adds), and kOceanSprayLeastPixels wide at least; a coarser level's clump, which
// stands for those around it on the water, as flat as that looks from the eye, along the view's horizontal. to the
// fragment: its corner, its hash (16 bits, a wisp's above them), how much longer than wide it is (texCoord01.w), how worn
// a wisp is or a clump's droplets' share of its cells (tangent.x), a clump's cells a radius, and how much it has grown
// (tangent.y, z), the depth it fades into what is behind it over (tangent.w), how flat it is (normal.x), how many more
// of a clump's droplets are toward this corner (normal.y, see kOceanSprayLobes), and the offset of the view's depths
// (modelScale, see FragmentSpray's fade)
VertexOutput OceanSprayVertex(DrawRecord draw, uint drawRecord, uint vertexId, uint instance, uint viewId, uint frameIndex)
{
	uint sprite = instance * SHADER_TYPES_OCEAN_SPRAY_INSTANCE_SPRITES + vertexId / 4u;
	uint index = sprite / SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES;
	uint part = sprite % SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES;
	uint low = 0u;
	uint high = SHADER_TYPES_OCEAN_SPRAY_GROUP_COUNT - 1u;
	while (low < high)
	{
		uint probe = (low + high + 1u) / 2u;
		if (gOceanSprayCounts[SHADER_TYPES_OCEAN_SPRAY_STARTS + probe] <= index)
			low = probe;
		else
			high = probe - 1u;
	}
	uint within = index - gOceanSprayCounts[SHADER_TYPES_OCEAN_SPRAY_STARTS + low];
	OceanSprayBurst burst = (OceanSprayBurst)0;
	if (within < gOceanSprayCounts[low])
		burst = gOceanSpray[low * SHADER_TYPES_OCEAN_SPRAY_GROUP_SIZE + within];

	ViewData view = gViewData[frameIndex][viewId];
	OceanData ocean = gOceanData[frameIndex][0];
	float metersPerUnit = gPushConstants.metersPerUnit;
	const float unit = 1.0 / 16777216.0;
	uint3 hash = OceanPcg3d(uint3(burst.coverageHash >> 16u, part, 0x5bd1e995u));
	uint3 more = OceanPcg3d(hash ^ uint3(0x9e3779b9u, part, burst.coverageHash >> 16u));
	uint3 last = OceanPcg3d(more ^ hash.yzx);
	bool mist = part < kOceanSprayMistSprites;
	const uint airySprites = kOceanSprayMistSprites + kOceanSprayBillowSprites;
	bool billow = !mist && part < airySprites;
	bool airy = mist || billow;
	// (of a coarser level's burst the first so many clumps, each as much larger as the level's bursts and its clumps are
	// fewer; the rest, and those of no burst, a point)
	const float clumps = float(SHADER_TYPES_OCEAN_SPRAY_BURST_SPRITES - airySprites);
	float coarser = max(burst.cell / max(ocean.sprayCell, 1e-6), 1.0);
	float kept = max(clumps / coarser, kOceanSprayFewest) * saturate((kOceanSprayClumpLevels.y - coarser) / (kOceanSprayClumpLevels.y - kOceanSprayClumpLevels.x));
	if (within >= gOceanSprayCounts[low] || (!airy && float(part - airySprites) >= kept))
	{
		VertexOutput none = (VertexOutput)0;
		none.vertex.position = view.eyePosition.xyz;
		none.modelScale = 1.0;
		none.materialId = draw.materialId;
		none.drawRecord = drawRecord;
		none.previousPosition = none.vertex.position;
		return none;
	}
	uint3 extra = OceanPcg3d(last ^ more.zxy);
	float time = burst.age - float(hash.x >> 8u) * unit * kOceanSprayEmit;
	float fine = float(hash.y >> 8u) * unit;
	float drag = mist ? kOceanSprayMistDrag * (1.0 + fine) : (billow ? kOceanSprayBillowDrag * (1.0 + fine) : kOceanSprayDrag * exp2(fine));
	float3 rolls = float3(more >> 8u) * unit;
	float height = 2.0 * rolls.x - 1.0;
	float around = kTwoPi * rolls.y;
	float3 scatter = float3(sqrt(saturate(1.0 - height * height)) * float2(cos(around), sin(around)), height).xzy * pow(rolls.z, 1.0 / 3.0);
	float speed = length(burst.launch) / length(float2(kOceanSprayThrow, kOceanSprayLift * ocean.sprayHeight));
	float scale = speed * speed / kOceanGravity;
	scatter.y *= kOceanSprayScatterUp;
	float3 launch = burst.launch * ((mist ? 0.15 : 0.5) + (mist ? 1.2 : (billow ? 0.7 : 1.0)) * float(hash.z >> 8u) * unit);
	float rise = float(last.y >> 8u) * unit;
	if (!mist)
		launch.y = burst.launch.y * (kOceanSprayRise.x + kOceanSprayRise.y * rise * rise);
	launch += scatter * (kOceanSprayScatter * speed);
	launch.y = abs(launch.y) * clamp(ocean.waves.wind.z / kOceanSprayLoft.x, kOceanSprayLoft.y, kOceanSprayLoft.z);
	float2 wind = ocean.waves.wind.xy * (kOceanSprayDrift * ocean.waves.wind.z);
	float3 flight;
	float3 velocity;
	// (how long of kOceanSprayLie a clump lies, its own: they go one by one)
	float lasting = float(last.x >> 8u) * unit;
	// (a clump's: how high over the water, how many times it has bounced (going from one to the next over its splash),
	// and how long it has lain)
	float above = 0.0;
	float splashed = 0.0;
	float lain = 0.0;
	float fallen = 0.0;
	float rolled = 0.0;
	if (mist)
	{
		float3 drift = float3(wind.x, -kOceanSprayMistFall, wind.y);
		float decay = exp(-drag * max(time, 0.0));
		flight = drift * time + (launch - drift) * ((1.0 - decay) / drag);
		velocity = drift + (launch - drift) * decay;
	}
	else
	{
		float2 spot = (float2(extra.xy >> 8u) * unit - 0.5) * (kOceanSpraySpot * burst.cell);
		float2 turns = float2(extra.z >> 8u, extra.z & 0xffu) * float2(unit, 1.0 / 256.0);
		float up = launch.y * kOceanSprayHop * (billow ? kOceanSprayBillowHop : 1.0);
		float2 along = launch.xz;
		float left = max(time, 0.0);
		float2 moved = spot;
		bool done = false;
		velocity = 0.0;
		[ForceUnroll]
		for (uint hop = 0u; hop <= kOceanSprayBounces; hop++)
		{
			if (done)
				continue;
			float span = 2.0 * up / kOceanGravity;
			float flown = min(left, span);
			float decay = exp(-drag * flown);
			moved += wind * flown + (along - wind) * ((1.0 - decay) / drag);
			float2 onward = wind + (along - wind) * decay;
			if (left < span || hop == kOceanSprayBounces)
			{
				above = max(up * flown - 0.5 * kOceanGravity * flown * flown, 0.0);
				lain = max(left - span, 0.0);
				velocity = lain > 0.0 ? 0.0 : float3(onward.x, up - kOceanGravity * flown, onward.y);
				if (lain > 0.0)
				{
					float slowed = 1.0 - exp(-kOceanSpraySkid * lain);
					float curl = (turns.x - 0.5) * kOceanSprayCurl * slowed;
					moved += float2(onward.x * cos(curl) - onward.y * sin(curl), onward.x * sin(curl) + onward.y * cos(curl)) * (kOceanSprayBounceKeep * slowed / kOceanSpraySkid);
				}
				splashed = hop > 0u ? float(hop) - 1.0 + saturate(flown / 0.08) : 0.0;
				fallen = hop > 0u ? 1.0 : saturate(2.0 * flown / max(span, 1e-4) - 1.0);
				done = true;
			}
			else
			{
				left -= span;
				float turn = (frac(turns.x + 0.618 * float(hop)) - 0.5) * 2.0 * kOceanSprayBounceTurn;
				float off = length(float3(onward, up)) * lerp(kOceanSprayBounce.x, kOceanSprayBounce.y, frac(turns.y + 0.618 * float(hop))) * pow(kOceanSprayBounceKeep, float(hop));
				float steep = lerp(kOceanSprayBounceAngles.x, kOceanSprayBounceAngles.y, frac(turns.x + turns.y + 0.382 * float(hop)));
				up = off * sin(steep);
				along = float2(onward.x * cos(turn) - onward.y * sin(turn), onward.x * sin(turn) + onward.y * cos(turn)) * (off * cos(steep) / max(length(onward), 1e-4));
			}
		}
		flight = float3(moved.x, 0.0, moved.y);
		rolled = length(moved - spot);
	}
	float3 center = burst.position + flight / metersPerUnit;

	const float life = float(SHADER_TYPES_OCEAN_SPRAY_LIFE_STEPS) / kOceanStepsPerSecond - kOceanSprayEmit;
	// (fading out over the outer half of the spray's distance from the first view's eye, the grids': far off and from high
	// over the sea its sprites are specks that shimmer, and the foam on the water is the breaker)
	float closeBy = saturate(2.0 - 2.0 * distance(burst.position, gViewData[frameIndex][0].eyePosition.xyz) * metersPerUnit / max(ocean.sprayDistance, 1e-3));
	float coverage = f16tof32(burst.coverageHash & 0xffffu) * saturate(time / kOceanSprayFadeIn) * closeBy;
	float radius = min(kOceanSprayClump, kOceanSprayClumpWaves * scale) * exp2(-kOceanSprayClumpFiner * fine);
	float shutter = kOceanSprayShutter;
	float worn = 0.0;
	float cells = 0.0;
	float grown = 1.0;
	float drops = 0.0;
	// (how many times larger a clump is for the clumps its level leaves out)
	float larger = 1.0;
	if (billow)
	{
		float grown = 1.0 + kOceanSprayBillowSpread * max(time, 0.0);
		float own = max(kOceanSprayBillowRadius * ocean.frothSize * scale, 1e-6);
		float born = max(own, kOceanSprayBillowCell * burst.cell);
		radius = born * (0.6 + 0.8 * float(last.x >> 8u) * unit) * grown;
		larger = born / own;
		shutter = 0.0;
		worn = 1.0 - (1.0 - saturate(time / (kOceanSprayBillowLife * speed / kOceanGravity))) * closeBy;
		float share = f16tof32(burst.coverageHash & 0xffffu);
		coverage = saturate(time / kOceanSprayFadeIn) * kOceanSprayBillowCover;
		if (float(last.y >> 8u) * unit * born * born >= kOceanSprayBillowDensity * ocean.froth * share * burst.cell * burst.cell)
			coverage = 0.0;
	}
	else if (mist)
	{
		float grown = 1.0 + kOceanSpraySpread * max(time, 0.0);
		float born = kOceanSprayMistRadius * scale;
		radius = born * (0.6 + 0.8 * float(last.x >> 8u) * unit) * grown;
		shutter = kOceanSprayMistSmear;
		float windy = saturate((ocean.waves.wind.z - kOceanSprayMistWind.x) / (kOceanSprayMistWind.y - kOceanSprayMistWind.x));
		worn = saturate(time / (kOceanSprayMistLife * speed / kOceanGravity * (1.0 + windy)));
		coverage *= kOceanSprayMist * (0.25 + 0.75 * windy) * (1.0 - worn) / grown;
		if (float(last.y >> 8u) * unit * born * born >= burst.cell * burst.cell)
			coverage = 0.0;
	}
	else
	{
		// (a clump: how many of its cells hold a droplet by the burst's coverage, its own by how it fades in and out)
		float more = sqrt(coarser * clumps / max(clumps / coarser, kOceanSprayFewest));
		grown = (1.0 + kOceanSprayClumpSpread * clamp(time, 0.0, 1.0)) * (1.0 + kOceanSpraySplash * min(splashed, 2.0));
		cells = max(radius * more / kOceanSprayDropCell, 0.5);
		radius *= more * grown;
		larger = more;
		drops = coverage * kOceanSprayCoverage * (1.0 - kOceanSprayClumpWorn * saturate(time / life));
		coverage = saturate(time / kOceanSprayFadeIn) * saturate((life - time) / 0.2) * saturate(1.0 - lain / (kOceanSprayLie * (0.2 + 0.8 * lasting * lasting)));
	}
	// (the sea under it now: the surface of the cascades that carry its height, the undisplaced place whose point is
	// under it found in two steps. a clump is as high over it as its hop is; a wisp ends where it meets it, gone from its
	// radius under it, whole from as far over it)
	if (coverage > 0.0)
	{
		float2 over = center.xz * metersPerUnit;
		float2 from = over - OceanSprayDisplacement(ocean, over, 0.0, kOceanSprayHeightCascades).xz;
		float3 under = OceanSprayDisplacement(ocean, over - OceanSprayDisplacement(ocean, from, 0.0, kOceanSprayHeightCascades).xz, 0.0, kOceanSprayHeightCascades);
		float level = ocean.surface.x * metersPerUnit + under.y - OceanDrop(length(over), ocean.surface.y);
		if (mist)
			coverage *= saturate(0.5 + 0.5 * (center.y * metersPerUnit - level) / radius);
		else
			center.y = (level + above + (billow ? kOceanSprayBillowLift * kOceanSprayBillowFlat * radius / larger : 0.0)) / metersPerUnit;
	}
	radius /= metersPerUnit;

	float3 toEye = normalize(view.eyePosition.xyz - center);
	float4 middle = mul(view.inverseViewProjection, float4(0.0, 0.0, 0.5, 1.0));
	float4 aside = mul(view.inverseViewProjection, float4(1.0, 0.0, 0.5, 1.0));
	float3 right = aside.xyz / aside.w - middle.xyz / middle.w;
	right = normalize(right - toEye * dot(right, toEye));
	float roll = 0.0;
	if (billow)
	{
		float2 way = burst.launch.xz / max(length(burst.launch.xz), 1e-6);
		roll = dot(cross(float3(0.0, 1.0, 0.0), float3(way.x, 0.0, way.y)), toEye) * kOceanSprayBillowRoll * rolled * larger / max(radius * metersPerUnit, 1e-6);
	}
	float3 streak = velocity * (0.5 * shutter / metersPerUnit);
	streak -= toEye * dot(streak, toEye);

	float reach = length(streak);
	float3 side = reach > 1e-6 * radius ? streak / reach : right;
	// (a larger clump stands for the clumps around it on the water, not over it: as wide, and as high as that looks
	// from the eye, no higher than itself seen level; it lies along the horizon, unstreaked)
	float flat = 1.0;
	if (billow)
		flat = lerp(kOceanSprayBillowFlat / larger, 1.0, abs(toEye.y));
	else if (larger > 1.0)
	{
		flat = lerp(1.0, larger, abs(toEye.y)) / larger;
		side = right;
		reach = 0.0;
		drops /= sqrt(flat);
	}
	float3 across = cross(toEye, side);
	float wide = radius;
	float4 clip = mul(view.viewProjection, float4(center, 1.0));
	float4 beside = mul(view.viewProjection, float4(center + across * radius, 1.0));
	if (clip.w > 0.0 && beside.w > 0.0)
	{
		float pixels = length((beside.xy / beside.w - clip.xy / clip.w) * view.viewport.zw * 0.5);
		wide *= max(kOceanSprayLeastPixels / max(pixels, 1e-3), 1.0);
	}
	// (as much fainter as it is drawn larger: a wisp over its streak too, a clump of as many fewer droplets, each as long)
	if (billow)
		coverage *= radius * radius / (wide * wide);
	else if (mist)
		coverage *= radius * radius / (wide * (wide + reach));
	else
	{
		coverage *= radius * radius / (wide * wide);
		drops *= wide / (wide + reach);
	}
	// (none where what is drawn hides all of it: the main depth nearer than its middle there and at its quad's corners. its
	// fragments show only in front of it, see FragmentSpray: a sprite behind a wave's crest is most of the draw's)
	if (coverage > 0.0 && clip.w > 0.0)
	{
		bool hidden = true;
		// ([unroll], not [ForceUnroll]: slang can't unroll for HLSL a loop that breaks out with a texture read in it, E56019; it
		// indexes nothing by its counter, see docs/notes/core.md, "Shader loops")
		[unroll]
		for (uint cornerIt = 0u; cornerIt < 5u; cornerIt++)
		{
			float2 at = cornerIt == 4u ? 0.0 : float2((cornerIt & 1u) != 0u ? 1.0 : -1.0, (cornerIt & 2u) != 0u ? 1.0 : -1.0);
			float4 seen = mul(view.viewProjection, float4(center + side * (at.x * (wide + reach)) + across * (at.y * wide * flat), 1.0));
			if (!(seen.w > 0.0))
			{
				hidden = false;
				break;
			}
			float2 there = clamp(view.viewport.xy + (seen.xy / seen.w * 0.5 + 0.5) * view.viewport.zw, view.viewport.xy, view.viewport.xy + view.viewport.zw - 1.0);
			hidden = hidden && gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(int2(there), 0)).r > clip.z / clip.w;
		}
		if (hidden)
			coverage = 0.0;
	}
	if (!(coverage > 0.0) || time <= 0.0)
	{
		coverage = 0.0;
		wide = 0.0;
		reach = 0.0;
	}
	float2 corner = float2((vertexId & 1u) != 0u ? 1.0 : -1.0, (vertexId & 2u) != 0u ? 1.0 : -1.0);
	// (a wisp's quad as far as any of it shows, kOceanSprayWispReach of its radius about its streak, see FragmentSpray)
	if (mist && wide > 0.0)
		corner *= float2((reach / wide + kOceanSprayWispReach) / (1.0 + reach / wide), kOceanSprayWispReach);

	VertexOutput output = (VertexOutput)0;
	output.vertex.position = center + side * (corner.x * (wide + reach)) + across * (corner.y * wide * flat);
	// (a clump's droplets are more toward some of its corners than others: each corner's share of them by hash, three
	// rolls' sum (of deviation 1) times kOceanSprayLobes)
	uint3 lobes = OceanPcg3d(extra ^ uint3(vertexId & 3u, 0x51ed270bu, 0x2545f491u));
	float lobe = (float(lobes.x >> 8u) + float(lobes.y >> 8u) + float(lobes.z >> 8u)) * unit * 2.0 - 3.0;
	output.vertex.normal = float3(flat, kOceanSprayLobes * lobe, 0.0);
	if (billow)
	{
		// (toward the sun in the sprite's frame: along its side, across it, toward the eye)
		AerialPerspectiveData air = gAerialPerspectiveData[frameIndex][0];
		float3 toSun = float3(0.0, 1.0, 0.0);
		if (air.airLight != SHADER_TYPES_NO_SHADOW)
			toSun = -gLights[air.airLight].direction.xyz;
		output.vertex.normal = float3(dot(toSun, side), dot(toSun, across), dot(toSun, toEye)) * larger;
	}
	float soft = mist ? wide : (billow ? min(kOceanSprayBillowSoft * wide, kOceanSprayBillowSoft / metersPerUnit) : min(2.0 * wide, kOceanSprayDropSoft / metersPerUnit));
	output.vertex.tangent = float4(airy ? worn : drops, billow ? roll : cells, billow ? flat : grown, soft);
	output.vertex.texCoord01 = float4(corner, float((last.z >> 16u) + (mist ? 65536u : 0u) + (billow ? 131072u : 0u)), wide > 0.0 ? reach / wide : 0.0);
	// (a clump's light: its own in the air, the foam's from where it falls: half of it as it lands, all after its first
	// bounce)
	float3 light = burst.light;
	if (billow)
		light = burst.settled;
	else if (!mist)
		light = lerp(light * kOceanSprayClumpLight, burst.settled, lerp(kOceanSprayFoamLight, 1.0, 0.5 * fallen + 0.5 * saturate(splashed)));
	output.vertex.color = float4(light, coverage);
	// (the view's depths: B / z - A of a distance z along its axis, whatever its projection's planes)
	float4 ahead = mul(view.viewProjection, float4(normalize(middle.xyz / middle.w - view.eyePosition.xyz), 0.0));
	output.modelScale = -ahead.z / ahead.w;
	output.materialId = draw.materialId;
	output.drawRecord = drawRecord;
	output.previousPosition = output.vertex.position;
	return output;
}

// a sprite's fragment, into the spray's layer (see SHADER_TYPES_OCEAN_SPRAY_TEXTURE): its shape a disc drawn out along its
// streak; a clump's its droplets (OceanSprayDroplets), a wisp's thinning from its middle and broken by two octaves of noise
// of its own (left out where a pixel can't resolve them), worn away to its densest parts as it ages; faded as it nears what
// is drawn behind it (it goes into the water softly), its light (at kOceanSprayLightScale) and coverage added, and what it
// lets through multiplied
struct OceanSprayOutput
{
	float4 light : SV_Target0;
	float4 through : SV_Target1;
};

static const float kOceanSprayWispCells = 2.5;

// what a clump's droplets cover of a place in its sprite (its corner's, drawn out by its streak: see FragmentSpray), its
// cells so many a radius: a droplet a cell, at a place and of a radius in it by hash (kOceanSprayDropRadius of the cell,
// less as the clump has grown, and no more than fits inside the clump), there by the clump's share of them, thinning
// toward its edge; the cells as much longer along the streak as it is to a cell, and as much taller as the sprite is flat.
// where a pixel (its footprint in the sprite) can't resolve a droplet, the cell's mean cover. a cell merged from so many
// of the finest each way (see kOceanSprayFleckPixels) holds a fleck of their droplets: wider and fainter than one droplet
// of its cell would be, by kOceanSprayFleckSpread, over the same area (so as much water as many small droplets, not one
// large one). and how bright the droplet is, by hash
float OceanSprayDroplets(float2 local, float2 footprint, float longer, float flat, float cells, float merged, float grown, float share, uint code, out float bright)
{
	const float2 radius = kOceanSprayDropRadius;
	float drawn = 1.0 + longer * cells;
	float2 at = float2(local.x / drawn, local.y * flat) * cells + 0.5;
	float2 cell = floor(at);
	uint3 hash = OceanPcg3d(uint3(uint(int(cell.x)), uint(int(cell.y)), code));
	// (its place in the cell 12 bits each way, its size 12, how long it is and its turn 10 each, whether it is there 16,
	// how bright 8)
	float3 rolls = float3(hash.x >> 20u, (hash.x >> 8u) & 0xfffu, hash.y >> 20u) / 4096.0;
	float2 rollsMore = float2((hash.y >> 10u) & 0x3ffu, hash.y & 0x3ffu) / 1024.0;
	float size = lerp(radius.x, radius.y, rolls.z * rolls.z * rolls.z) / grown;
	float aspect = sqrt(1.0 + kOceanSprayDropLonger * rollsMore.x * rollsMore.x);
	float spread = clamp(pow(merged, kOceanSprayFleckSpread), 1.0, max(0.5 / (size * aspect), 1.0));
	size *= spread;
	float turn = (rollsMore.y - 0.5) * 2.0 * kOceanSprayDropTurn;
	float2 way = float2(cos(turn), sin(turn));
	float2 middle = 0.5 + (rolls.xy - 0.5) * (1.0 - 2.0 * min(size * aspect, 0.5));
	float2 place = (cell + middle - 0.5) / cells;
	place.x *= drawn;
	place.y /= flat;
	float edge = length(float2(max(abs(place.x) - longer, 0.0), place.y));
	float chance = share * saturate(1.6 * (1.0 - edge * edge));
	size = min(size, (1.0 - edge) * cells);
	float there = float(hash.z >> 16u) / 65536.0 < chance ? 1.0 : 0.0;
	float pixel = max(length(float2(footprint.x / drawn, footprint.y)) * cells, 1e-5);
	bright = 0.8 + 0.4 * float(hash.x & 0xffu) / 255.0;
	if (size <= 0.0)
		return 0.0;
	float2 from = at - cell - middle;
	from = float2(dot(from, way) / aspect, (way.x * from.y - way.y * from.x) * aspect);
	float droplet = there * saturate((size - length(from)) / pixel + 0.5) / (spread * spread);
	return lerp(saturate(chance) * kOceanSprayDropMean / (grown * grown), droplet, saturate(1.5 - pixel / size));
}

[shader("fragment")]
OceanSprayOutput FragmentSpray(VertexOutput input)
{
	uint frameIndex = gPushConstants.frameIndex;
	ViewData view = gViewData[frameIndex][gPushConstants.viewId];
	OceanSprayOutput output = (OceanSprayOutput)0;
	float2 corner = input.vertex.texCoord01.xy;
	uint code = uint(round(input.vertex.texCoord01.z));
	float longer = input.vertex.texCoord01.w;
	float2 local = float2(corner.x * (1.0 + longer), corner.y);
	// (a pixel's footprint in the sprite, across and down: taken here, before any of its fragments is left)
	float4 pixel = float4(ddx(local), ddy(local));
	float2 past = float2(max(abs(local.x) - longer, 0.0), local.y);
	float r2 = dot(past, past);
	if (r2 >= 1.0)
		return output;
	// (how far it is in front of what is drawn there, over the depth it fades into it across: behind it, nothing of it
	// shows, and its shape isn't worked out. what is drawn is as much farther along the pixel's ray as its distance along
	// the view's axis is larger, which is B / (d + A) of a depth d: A the view's, see OceanSprayVertex)
	float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(int2(input.hPos.xy), 0)).r;
	float away = distance(input.vertex.position, view.eyePosition.xyz);
	float soft = 1.0;
	if (depth > 0.0)
		soft = saturate(away * (input.hPos.z - depth) / ((depth + input.modelScale) * input.vertex.tangent.w));
	if (!(soft > 0.0))
		return output;
	float shape;
	float bright = 1.0;
	float3 tint = 1.0;
	if (code >= 131072u)
	{
		// PROTOTYPE (a splash, see kOceanSprayBillowSprites: a mound of lumps, the folds of a churning noise under a dome, cut
		// where they stand over what has worn away; lit by how its height falls toward the sun, and darker in its folds)
		OceanData ocean = gOceanData[frameIndex][0];
		float worn = input.vertex.tangent.x;
		float dome = 1.0 - dot(local, local);
		float2 seed = float2(code & 0xffu, (code >> 8u) & 0xffu);
		float larger = max(length(input.vertex.normal), 1.0);
		float3 sun = input.vertex.normal / larger;
		float squash = max(input.vertex.tangent.z, 1e-3);
		float2 level = float2(local.x, local.y * squash);
		float2 turn = float2(cos(input.vertex.tangent.y), sin(input.vertex.tangent.y));
		float2 at = float2(turn.x * level.x + turn.y * level.y, turn.x * level.y - turn.y * level.x) * (kOceanSprayBillowCells * larger) + seed;
		float2 atSun = at + float2(turn.x * sun.x + turn.y * sun.y, turn.x * sun.y - turn.y * sun.x) * kOceanSprayBillowBump.x;
		// (a pixel's footprint in its lumps' cells, the sprite's turned and squashed as the place is)
		float4 levelPixel = float4(pixel.x, pixel.y * squash, pixel.z, pixel.w * squash);
		float2 atPixel = abs(float2(turn.x * levelPixel.x + turn.y * levelPixel.y, turn.x * levelPixel.y - turn.y * levelPixel.x)) +
						 abs(float2(turn.x * levelPixel.z + turn.y * levelPixel.w, turn.x * levelPixel.w - turn.y * levelPixel.z));
		float resolved = saturate(1.5 - length(atPixel) * (kOceanSprayBillowCells * larger));
		float2 folds = abs(float2(
			OceanFoamNoise(at, 31u, kOceanSprayBillowSwirl, ocean.waves.timeSteps, ocean.waves.timeRest).x,
			OceanFoamNoise(2.1 * at, 32u, kOceanSprayBillowSwirl, ocean.waves.timeSteps, ocean.waves.timeRest).x));
		float2 foldsSun = abs(float2(
			OceanFoamNoise(atSun, 31u, kOceanSprayBillowSwirl, ocean.waves.timeSteps, ocean.waves.timeRest).x,
			OceanFoamNoise(2.1 * atSun, 32u, kOceanSprayBillowSwirl, ocean.waves.timeSteps, ocean.waves.timeRest).x));
		float2 fine = abs(float2(
			OceanFoamNoise(4.3 * at, 34u, kOceanSprayBillowSwirl, ocean.waves.timeSteps, ocean.waves.timeRest).x,
			OceanFoamNoise(4.3 * atSun, 34u, kOceanSprayBillowSwirl, ocean.waves.timeSteps, ocean.waves.timeRest).x));
		const float mean = 0.798 * kOceanNoiseSigma;
		float lumps = lerp(1.0, (folds.x + 0.6 * folds.y + 0.4 * fine.x) / (2.0 * mean), resolved);
		float falls = (folds.x + 0.6 * folds.y + 0.4 * fine.x - foldsSun.x - 0.6 * foldsSun.y - 0.4 * fine.y) / (2.0 * mean) * resolved;
		float height = dome * (1.0 + kOceanSprayBillowRough * 1.5 * (lumps - 1.0)) - lerp(kOceanSprayBillowWear.x, kOceanSprayBillowWear.y, worn * sqrt(worn));
		float lit = saturate(0.5 + 0.5 * kOceanSprayBillowBump.y * falls);
		shape = saturate(height / kOceanSprayBillowEdge);
		bright = lerp(kOceanSprayBillowShade.x, kOceanSprayBillowShade.y, lit) * (1.0 - kOceanSprayBillowFold * saturate(1.0 - lumps));
		tint = lerp(float3(0.8, 0.9, 1.0), 1.0, lit);
	}
	else if (code < 65536u)
	{
		// (a clump: its droplets (OceanSprayDroplets), more toward the corners its hash picks (see kOceanSprayLobes), so that
		// no two have a shape; at the level of detail whose cells the pixel resolves, fading into the next)
		float cells = input.vertex.tangent.y;
		float share = input.vertex.tangent.x * saturate(1.0 + input.vertex.normal.y);
		float flat = max(input.vertex.normal.x, 1e-3);
		// (the place's footprint in the sprite, a pixel's, as flat as the sprite is)
		float2 footprint = float2(abs(pixel.x) + abs(pixel.z), (abs(pixel.y) + abs(pixel.w)) * flat);
		float level = max(log2(max(length(footprint) * cells * kOceanSprayFleckPixels, 1e-6)), 0.0);
		// (its flecks no coarser than kOceanSprayFleckFewest cells a radius: past that, the droplets' mean cover, thinning
		// toward its edge as they do)
		float fewest = log2(max(cells / kOceanSprayFleckFewest, 1.0));
		float blur = saturate(level - fewest);
		float grown = input.vertex.tangent.z;
		shape = saturate(share * saturate(1.6 * (1.0 - r2))) * kOceanSprayDropMean / (grown * grown);
		if (blur < 1.0)
		{
			level = min(level, fewest);
			float coarse = min(floor(level), 16.0);
			float coarser = level - coarse;
			float2 levelCells = max(cells * exp2(-coarse) * float2(1.0, 0.5), 0.5);
			float2 brights = 1.0;
			float2 covers = 0.0;
			float2 merged = cells / levelCells;
			covers.x = OceanSprayDroplets(local, footprint, longer, flat, levelCells.x, merged.x, grown, share, code + uint(coarse) * 0x9e3779b9u, brights.x);
			if (coarser > 0.0)
				covers.y = OceanSprayDroplets(local, footprint, longer, flat, levelCells.y, merged.y, grown, share, code + (uint(coarse) + 1u) * 0x9e3779b9u, brights.y);
			shape = lerp(lerp(covers.x, covers.y, coarser), shape, blur);
			bright = lerp(lerp(brights.x, brights.y, coarser), 1.0, blur);
		}
	}
	else
	{
		float2 at = float2(0.5 * local.x, local.y) * kOceanSprayWispCells + float2(code & 0xffu, (code >> 8u) & 0xffu);
		float resolved = saturate(1.5 - length(float2(0.5 * (abs(pixel.x) + abs(pixel.z)), abs(pixel.y) + abs(pixel.w))) * kOceanSprayWispCells);
		float noise = (OceanFoamNoise(at, 31u).x + 0.5 * OceanFoamNoise(2.3 * at, 32u).x) / (1.118 * kOceanNoiseSigma);
		float worn = input.vertex.tangent.x;
		float dense = (1.0 - r2) * (1.0 - r2) * saturate(0.5 + 0.7 * noise * resolved);
		shape = saturate(dense * (1.5 + worn) - 0.25 - 0.75 * worn);
	}
	// (nothing of it here: most of a clump's fragments are between its droplets)
	if (!(input.vertex.color.a * shape > 0.0))
		return output;
	float coverage = saturate(input.vertex.color.a * shape * soft);
	float nearer = kOceanSprayNearer.x / max(away * gPushConstants.metersPerUnit, 1e-3);
	float weight = kOceanSprayNearer.z * clamp(nearer * nearer, kOceanSprayNearer.y, 1.0);
	output.light = float4(input.vertex.color.rgb * tint * (bright * coverage * weight * kOceanSprayLightScale), coverage * weight);
	output.through = coverage;
	return output;
}

// the Ocean Light volume (see OceanData::light; docs/notes/ocean.md, "Under the surface"): the waves' focusing of a
// directional light's beam under the surface, as a share of its mean (LightWater's). made each frame from the sea's state
// alone: a grid of the surface's points at its texels' spacing (ComputeOceanLightGrid), the light refracted at each by its
// normal with Fresnel's share, and each grid cell's beam drawn into every slice where it lands (VertexOceanLight), its light
// spread over the area it covers there (FragmentOceanLight): where the beams converge they brighten, and where they fold
// over each other they add, the bright lines. each beam dimmed by what the scene lets through of it, its shadows. read by
// LightWater (OceanLightAt). and its mirror image over the water (SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT), its levels after
// the under side's: the light reflected at each point, Fresnel's share, its slices going up, read by LightMirror

// the volume's edges fade to the mean over this many texels (its grid's margin takes in the beams that land inside them)
static const float kOceanLightFade = 8.0;

// the volume's sizes as its quality has them (OceanData::lightLevelCount, lightSize, lightSliceCount): a level's grid's
// points each way (its slices' texels and the margin on both sides), and its image's columns (a level's slices' tiles side
// by side) and rows (each level's tiles under the finer one's, the sides' made one after the other, the under side's first:
// OceanData::lightSideCount)
uint OceanLightGridSize(OceanData ocean)
{
	return ocean.lightSize + 2u * SHADER_TYPES_OCEAN_LIGHT_MARGIN;
}
uint OceanLightImageWidth(OceanData ocean)
{
	return ocean.lightSize * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT;
}
uint OceanLightImageHeight(OceanData ocean)
{
	return ocean.lightSize * (ocean.lightSliceCount / SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT) * ocean.lightLevelCount * ocean.lightSideCount;
}

// a level's OceanData::lightLevels entry (a side's levels SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT apart, the most there are) by
// its place among the levels made (the grids', the beams' and the image's: the under side's, then the mirror's)
uint OceanLightLevelEntry(OceanData ocean, uint level)
{
	return (level / ocean.lightLevelCount) * SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT + level % ocean.lightLevelCount;
}

// a level's slice's depth (m under the mean level, the mirror's height over it; shape: the level's
// OceanData::lightLevels entry; of sliceCount, OceanData::lightSliceCount): from a texel off it, closer together near the
// surface, where the finer waves focus. (where the level is known only as the shader runs, its entry is read from
// gOceanData itself: an OceanData copied and indexed so goes to memory whole, at every thread)
float OceanLightDepth(float4 shape, float slice, uint sliceCount)
{
	float share = slice / float(sliceCount - 1u);
	return lerp(shape.z, shape.w, share * share);
}

// the share of a directional light the mean surface lets in, over a level surface's area, at the cosine of the light's
// height: the beam's mean, which the volume holds its focusing as a share of
float OceanLightMean(float cosine)
{
	return cosine * (1.0 - OceanFresnelIn(cosine));
}

// and the share it reflects, the mirror's
float OceanMirrorMean(float cosine)
{
	return cosine * OceanFresnelIn(cosine);
}

// the surface at a place (m across the sea), each cascade's texels at least spacing (m) across (the waves its grid can't
// hold averaged out): its displacement (m; x and z across the sea, y up), and its normal (OceanSurfaceNormal's)
float3 OceanSurfaceAt(OceanData ocean, float2 place, float spacing, out float3 normal)
{
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	float3 displacement = 0.0;
	float4 slopes = 0.0;
	float dxz = 0.0;
	[ForceUnroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.waves.cascadeSizes[cascade];
		float lod = max(log2(spacing * float(SHADER_TYPES_OCEAN_SIZE) / size), 0.0);
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		[ForceUnroll]
		for (uint corner = 0u; corner < 3u; corner++)
		{
			float weight = tiles.weights[corner];
			if (weight <= 0.0)
				continue;
			float2 uv = place / size + tiles.offsets[corner];
			float3 copy = gTextures[current + cascade].SampleLevel(wrap, uv, lod).xyz;
			displacement += weight * copy;
			float tileDxz;
			slopes += weight * gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleLevel(wrap, uv, lod) +
					  OceanTileSlopes(copy, float2(tiles.gradientsX[corner], tiles.gradientsZ[corner]), tileDxz);
			dxz += weight * gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleLevel(wrap, uv, lod).w + tileDxz;
		}
	}
	normal = OceanSurfaceNormal(slopes, dxz, place, ocean.surface.y);
	return displacement;
}

// the thread groups' width each way of the volume's grid and blurs (their numthreads'), for their indirect dispatches
static const uint kOceanLightGroupWidth = 8u;

// whether the air lets a beam to speak of through to the sea about the eye, and so what the volume's passes do this frame
// (gOceanLightArgs, see SHADER_TYPES_OCEAN_LIGHT_ARGS_GRID): the light through the fog near the ground and the clouds
// (LightFog, LightClouds) at kOceanLightTestSize points each way over its coarsest level, at the sea level (the clouds'
// shadow is kilometres across, these points tens of meters apart). where no point has kOceanLightLeastAir of it (an
// overcast sky, thick fog), the grid, the beams and Blur X have none of their work (no thread groups, no instances) and
// Blur Y writes the mean: what so little light lights under the water takes no pattern from the waves
static const float kOceanLightLeastAir = 0.01;
static const uint kOceanLightTestSize = 16u; // (its numthreads' each way, a thread a point)
groupshared uint gsOceanLightLit;
[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeOceanLightTest(uint3 threadId: SV_DispatchThreadID, uint threadIndex: SV_GroupIndex)
{
	if (threadIndex == 0u)
		gsOceanLightLit = 0u;
	GroupMemoryBarrierWithGroupSync();
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	LightData light = gLights[ocean.light];
	float3 toLight = -light.direction.xyz;
	float4 shape = gOceanData[gPushConstants.frameIndex][0].lightLevels[ocean.lightLevelCount - 1u];
	float spacing = float(ocean.lightSize) * shape.z / float(kOceanLightTestSize);
	float2 place = shape.xy + (float2(threadId.xy) + 0.5) * spacing;
	float3 position = float3(place.x, 0.0, place.y) / gPushConstants.metersPerUnit;
	position.y = ocean.surface.x;
	if (LightFog(light, position, toLight) * LightClouds(light, position, toLight) >= kOceanLightLeastAir)
		InterlockedOr(gsOceanLightLit, 1u);
	GroupMemoryBarrierWithGroupSync();
	if (threadIndex != 0u)
		return;
	uint lit = gsOceanLightLit;
	uint grid = OceanLightGridSize(ocean);
	uint levelCount = ocean.lightLevelCount * ocean.lightSideCount;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_GRID] = lit * ((grid + kOceanLightGroupWidth - 1u) / kOceanLightGroupWidth);
	uint groupsDown = (grid * levelCount + kOceanLightGroupWidth - 1u) / kOceanLightGroupWidth; // (the levels' grids along y)
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_GRID + 1u] = lit * groupsDown;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_GRID + 2u] = 1u;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_BLUR] = lit * (OceanLightImageWidth(ocean) / kOceanLightGroupWidth);
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_BLUR + 1u] = lit * (OceanLightImageHeight(ocean) / kOceanLightGroupWidth);
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_BLUR + 2u] = 1u;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_DRAW] = 6u * (grid - 1u) * (grid - 1u); // (two triangles a cell)
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_DRAW + 1u] = lit * ocean.lightSliceCount * levelCount;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_DRAW + 2u] = 0u;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_DRAW + 3u] = 0u;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_DRAW + 4u] = 0u;
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_LIT] = lit;
	// (and how deep under the surface anything reads it: what its under side lights (OceanData::lightReach), but where a
	// view's eye is under the waves, as OceanEyeDepthAt has it for the near volume's water too (see OceanWaterInVolume),
	// as deep as it goes, that water lit down its slices)
	float reach = ocean.lightReach.x;
	for (uint view = 0u; view < gPushConstants.viewCount; view++)
		if (OceanEyeDepthAt(ocean, gViewData[gPushConstants.frameIndex][view].eyePosition.xyz) > 0.0)
			reach = asfloat(0x7f7fffffu); // (the largest float)
	gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_DEPTH] = asuint(reach);
}

// whether nothing reads a slice of the volume this frame (instance: the beams' instance of it, its tile's place in the
// image): one of the under side's whose slice before it is deeper than anything reads it (ComputeOceanLightTest's
// SHADER_TYPES_OCEAN_LIGHT_ARGS_DEPTH; a point between the two slices about it is read off both). its beams are left
// undrawn and unblurred, and it holds the mean. a model on the sea whose lowest point is at its level, which has no
// floor and so the slices as deep as they go, drew them all from an eye in it: 2.11 ms of the classroom's Ocean Light
// Draw at 1080p, 0.55 ms so
bool OceanLightSliceUnread(OceanData ocean, uint instance)
{
	uint level = instance / ocean.lightSliceCount;
	uint slice = instance % ocean.lightSliceCount;
	if (level >= ocean.lightLevelCount || slice == 0u)
		return false;
	float4 shape = gOceanData[gPushConstants.frameIndex][0].lightLevels[level];
	return OceanLightDepth(shape, float(slice - 1u), ocean.lightSliceCount) > asfloat(gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_DEPTH]);
}

// the volume's grids (see gOceanLightGrid): a thread a point, OceanLightGridSize each way from
// SHADER_TYPES_OCEAN_LIGHT_MARGIN texels outside a level's slices' corner, the levels' grids one after the other along y,
// each at its level's spacing (the cascades at the mips whose texels are as wide). a point's beam's share: what goes in
// through the surface at its normal (its cosine to the light past Fresnel's share) over the level area its part of the
// surface covers (the normal's height: the displaced grid's cells' level areas are the derivatives' in
// FragmentOceanLight), over the mean's; over the sea that is the mean, the slopes' mean none. where the light is behind
// the surface none goes in (its beam refracted as the mean's, to land somewhere). and what the scene lets through of it:
// the light's shadow views' at the point (what is over the water), and how far down its refracted way it goes before it
// meets the scene (what is in the water; OceanData::lightCasterMin and lightCasterMax: a ray through the scene's
// structures, where the way passes the model's bounds). the mirror's levels' grids after the under side's: the light
// reflected at the point, what the surface reflects of it (Fresnel's share) over the mean's, and how far up its way it goes
// before it meets the scene; none where the surface reflects it down, into the water, its beam the mean's, as where the
// light is behind the surface
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeOceanLightGrid(uint3 threadId: SV_DispatchThreadID)
{
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	uint gridSize = OceanLightGridSize(ocean);
	uint level = threadId.y / gridSize;
	uint2 node = uint2(threadId.x, threadId.y % gridSize);
	if (node.x >= gridSize || level >= ocean.lightLevelCount * ocean.lightSideCount)
		return;
	bool mirror = level >= ocean.lightLevelCount;
	float4 shape = gOceanData[gPushConstants.frameIndex][0].lightLevels[OceanLightLevelEntry(ocean, level)];
	LightData light = gLights[ocean.light];
	float3 toLight = -light.direction.xyz;
	float2 offset = (float2(node) - float(SHADER_TYPES_OCEAN_LIGHT_MARGIN)) * shape.z;
	float3 normal;
	float3 displacement = OceanSurfaceAt(ocean, shape.xy + offset, shape.z, normal);
	float cosine = dot(normal, toLight);
	bool lit = cosine > 0.0;
	float share;
	float3 refracted; // (the mirror's: reflected)
	if (mirror)
	{
		float3 reflected = reflect(-toLight, normal);
		lit = lit && reflected.y > 0.0;
		share = lit ? cosine * OceanFresnelIn(cosine) / (normal.y * OceanMirrorMean(toLight.y)) : 0.0;
		refracted = lit ? reflected : float3(-toLight.x, toLight.y, -toLight.z);
	}
	else
	{
		share = lit ? cosine * (1.0 - OceanFresnelIn(cosine)) / (normal.y * OceanLightMean(toLight.y)) : 0.0;
		refracted = refract(-toLight, lit ? normal : float3(0.0, 1.0, 0.0), 1.0 / kOceanWaterIndex);
	}

	float metersPerUnit = gPushConstants.metersPerUnit;
	float3 position = float3(shape.x + offset.x + displacement.x, 0.0, shape.y + offset.y + displacement.z) / metersPerUnit;
	position.y = ocean.surface.x + displacement.y / metersPerUnit;
	float over = 1.0;
	ShadowMapPlace place;
	if (gPushConstants.shadows != 0u && PlaceInShadowMap(ocean.light, light, position, normal, toLight, place) == kShadowMapPlaced)
		over = ShadowMapFilter(place.uv, place.depth);
	float reach = 3.4e38;
	float way = (mirror ? shape.w - displacement.y : shape.w + displacement.y) / max(abs(refracted.y), 1e-3) / metersPerUnit; // to the last slice
	if (ocean.lightCasterMin.w > 0.0 && OceanLightMeetsCasters(ocean, position, refracted, way))
	{
		BvhHit hit = BvhTraceScene(position, refracted, way, false, ocean.lightCasterMax.w > 0.0, GiAlphaMask());
		if (BvhHitSomething(hit))
			reach = hit.t * metersPerUnit;
		else if (hit.capped)
			reach = 0.0; // something its traversal couldn't get through
	}
	uint index = 2u * ((level * gridSize + node.y) * gridSize + node.x);
	gOceanLightGrid[index] = float4(offset.x + displacement.x, displacement.y, offset.y + displacement.z, share);
	gOceanLightGrid[index + 1u] = float4(refracted.x, refracted.z, over, reach);
}

// whether a way from a point along a direction (unit) for a length passes the model's bounds (OceanData::lightCasterMin
// and lightCasterMax), where the scene can end a beam: elsewhere no ray is traced
bool OceanLightMeetsCasters(OceanData ocean, float3 position, float3 direction, float length)
{
	float3 safe = select(abs(direction) < 1e-8, float3(1e-8), direction);
	float3 inverse = 1.0 / safe;
	float3 t0 = (ocean.lightCasterMin.xyz - position) * inverse;
	float3 t1 = (ocean.lightCasterMax.xyz - position) * inverse;
	float3 low = min(t0, t1);
	float3 high = max(t0, t1);
	float enter = max(max(low.x, low.y), max(low.z, 0.0));
	float leave = min(min(high.x, high.y), high.z);
	return enter <= leave && enter <= length;
}

// a grid point's neighbors along its cells' triangles' edges (see Renderer's myOceanLightIndices: a cell's corners 0, 1,
// across and across + 1, its triangles 0, 1, across and across, 1, across + 1)
static const int2 kOceanLightNeighbors[6] = { int2(1, 0), int2(-1, 0), int2(0, 1), int2(0, -1), int2(1, -1), int2(-1, 1) };

// where a grid point's beam (grid and light: its gOceanLightGrid entries) lands in a level's slice (depth: the slice's, the
// mirror's its height): m from the level's corner, at its sheared place (OceanData::lightShear); and how far down the
// slice is from the point (down, the mirror's how far up), where it isn't past the point, the point's own place
float2 OceanLightLanded(OceanData ocean, bool mirror, float4 grid, float4 light, float depth, out float down)
{
	float rise = sqrt(saturate(1.0 - dot(light.xy, light.xy)));
	down = (mirror ? -grid.y : grid.y) + depth;
	float2 shear = mirror ? ocean.lightShear.zw : ocean.lightShear.xy;
	return down > 0.0 ? grid.xz + light.xy * (down / max(rise, 1e-3)) + shear * depth : grid.xz;
}

// a vertex of the volume's beams as the Ocean Light Draw pass gives it: a point of its level's grid (the renderer's grid
// indices'), and its instance, a slice (the level's slices one after the other, the levels' too)
struct OceanLightInputStream : IInputStream
{
	uint vertexId : SV_VertexID;
	uint instanceId : SV_InstanceID;
};

// and what it gives its fragments (each field with a semantic: Metal links the stages by their names, see VertexOutput):
// where it lands (hPos, clip space, not a view's); its point's place (m, from the level's corner: the cell's level area, see
// FragmentOceanLight); its share times what the scene lets through; and in a word, its instance (from the eighth bit), its
// level's OceanData::lightLevels entry (the next four) and its slice's tile's texels each way (a power of two: its exponent
// in the low four), for the fragments to keep to their tile and divide by their level's texel area with no more than that
// entry read (each wider interpolant, or the division made at the vertex instead, measured a slower draw)
struct OceanLightInterpolants : IInterpolants
{
	float4 hPos : SV_Position;
	float2 place : OCEAN_LIGHT_PLACE;
	float light : OCEAN_LIGHT;
	nointerpolation uint tile : OCEAN_LIGHT_TILE;
};

// a vertex of the volume's beams (the main layout's second vertex entry point, all its fragments need and no more: the
// beams are millions of vertices a frame): its grid point's beam where it lands in the instance's slice, at its sheared
// place (OceanData::lightShear) in the slice's tile of the image. its light its share times what the scene lets through:
// the shadow over the water, and none past where its way met the scene (the cells across that edge fade over the cell).
// where the slice is above the surface there (a trough's air, which LightWater takes for the water's, as it does all
// under the mean level) the mean: it lands at its own place, its share whole. the mirror's as much, its beams going up to
// its slices over the surface (where a slice is under the surface there, a crest's water, the mean). its beams fan out:
// a reflection turns one by twice its facet's tilt, a refraction by a quarter of it. where one lands further than the
// grid's margin from its own place, or from a neighbor's (along the cells' edges), its light is spread too thin to hold a
// pattern: the mean, at its own place. so no cell's triangle is wider than the margin, which bounds what the draw fills
// (unbounded, the triangles of the beams a low sun's reflection sends far across filled for over 10 ms)
[shader("vertex")]
OceanLightInterpolants VertexOceanLight(OceanLightInputStream input)
{
	uint frameIndex = gPushConstants.frameIndex;
	uint vertexId = input.vertexId;
	uint instance = input.instanceId;
	OceanData ocean = gOceanData[frameIndex][0];
	uint sliceCount = ocean.lightSliceCount;
	uint gridSize = OceanLightGridSize(ocean);
	uint level = instance / sliceCount;
	uint slice = instance % sliceCount;
	OceanLightInterpolants output;
	// (none of a slice nothing reads: outside the image, every corner of its triangles, culled before they are rasterized)
	if (OceanLightSliceUnread(ocean, instance))
	{
		output.hPos = float4(-2.0, -2.0, 0.0, 1.0);
		output.place = 0.0;
		output.light = 0.0;
		output.tile = 0u;
		return output;
	}
	bool mirror = level >= ocean.lightLevelCount;
	uint first = level * gridSize * gridSize;
	uint node = first + vertexId;
	uint entry = OceanLightLevelEntry(ocean, level);
	float4 shape = gOceanData[frameIndex][0].lightLevels[entry];
	float4 grid = gOceanLightGrid[2u * node];
	float4 light = gOceanLightGrid[2u * node + 1u];
	float rise = sqrt(saturate(1.0 - dot(light.xy, light.xy)));
	float depth = OceanLightDepth(shape, float(slice), sliceCount);
	float down;
	float2 landed = OceanLightLanded(ocean, mirror, grid, light, depth, down);
	float share = down > 0.0 ? grid.w : 1.0;
	if (mirror && down > 0.0)
	{
		float most = float(SHADER_TYPES_OCEAN_LIGHT_MARGIN) * shape.z;
		bool fanned = any(abs(landed - grid.xz) > most);
		int2 at = int2(vertexId % gridSize, vertexId / gridSize);
		for (uint it = 0u; it < 6u && !fanned; it++)
		{
			int2 other = at + kOceanLightNeighbors[it];
			if (any(other < 0) || any(other >= int(gridSize)))
				continue;
			uint otherNode = first + uint(other.y) * gridSize + uint(other.x);
			float otherDown;
			float2 otherLanded = OceanLightLanded(ocean, true, gOceanLightGrid[2u * otherNode], gOceanLightGrid[2u * otherNode + 1u], depth, otherDown);
			fanned = any(abs(otherLanded - landed) > most);
		}
		if (fanned)
		{
			landed = grid.xz;
			share = 1.0;
		}
	}
	// (what the scene lets through: over the water, and in it to the first slice past where the beam's way met the scene:
	// the lookup blends the slices about a point, so what the beam met, lit at its depth, takes the slice past it lit too)
	float above = slice > 0u ? max((mirror ? -grid.y : grid.y) + OceanLightDepth(shape, float(slice - 1u), sliceCount), 0.0) / max(rise, 1e-3) : 0.0;
	float through = light.z * (above < light.w ? 1.0 : 0.0);
	uint2 tile = uint2(instance % SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT, instance / SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT);
	float2 pixel = float2(tile * ocean.lightSize) + landed / shape.z;
	float2 clip = pixel * (2.0 / float2(OceanLightImageWidth(ocean), OceanLightImageHeight(ocean))) - 1.0;

	output.hPos = ClipSpace(float4(clip, 0.0, 1.0));
	output.place = grid.xz;
	output.light = share * through;
	output.tile = (instance << 8u) | (entry << 4u) | firstbithigh(ocean.lightSize);
	return output;
}

// the most a beam's light focuses on a texel of the volume (FragmentOceanLight): a grid cell's triangle is half a texel
// of the surface, so one focused more than twice is smaller than a texel where it lands, and the rasterizer either missed
// it or gave its whole focus to the one texel whose middle it covered: right over many, but a few bright texels that came
// and went with the waves, specks on what the caustics lit (OceanPier under the water at high Caustics Quality, the waves
// running: 1546 pixels popping over 40 frames; at most 8 times, 268, the light on a lit pillar 0.8% less; 4 times 28 and
// 1.6%; a blur of a texel at least, 172 with the light kept, but the pattern on the pillars washed out. with the light
// followed over a sixtieth of a second, see kOceanLightFollowTime, 25 uncapped, 9 at 16 times, 1 at 8)
static const float kOceanLightFocusMost = 8.0;

// a texel of a slice the beam of a grid cell's triangle covers (added): its share times the level area of the surface it
// came from over the area it covers (the texel's: the place's derivatives across the texel are the triangle's, its places
// and where they land both linear in it), at most kOceanLightFocusMost times as bright. within its slice's tile alone
[shader("fragment")]
float4 FragmentOceanLight(OceanLightInterpolants input) : SV_Target0
{
	float2 dx = ddx(input.place);
	float2 dy = ddy(input.place);
	float area = abs(dx.x * dy.y - dx.y * dy.x);
	uint instance = input.tile >> 8u;
	uint2 tile = uint2(instance % SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT, instance / SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT);
	if (any(uint2(input.hPos.xy) >> (input.tile & 15u) != tile))
		discard;
	float texel = gOceanData[gPushConstants.frameIndex][0].lightLevels[(input.tile >> 4u) & 15u].z;
	return float4(input.light * min(area / (texel * texel), kOceanLightFocusMost), 0.0, 0.0, 0.0);
}

// the volume's blur (see OceanData::lightBlurs), separable: along x, a thread a texel of the drawn slices (the image's
// second slot), within its slice's tile (its edge texels repeated past it: the lookup fades there): both Gaussians' sums
// (gOceanLightBlur), to three of their standard deviations
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeOceanLightBlurX(uint3 threadId: SV_DispatchThreadID)
{
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	uint size = ocean.lightSize;
	uint width = OceanLightImageWidth(ocean);
	uint2 texel = threadId.xy;
	if (texel.x >= width || texel.y >= OceanLightImageHeight(ocean))
		return;
	uint2 tile = texel / size;
	if (OceanLightSliceUnread(ocean, tile.y * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT + tile.x))
		return;
	float2 deviations = gOceanData[gPushConstants.frameIndex][0].lightBlurs[tile.y * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT + tile.x].xy;
	float2 spreads = -0.5 / max(deviations * deviations, 1e-6);
	int first = int(tile.x * size);
	int reach = int(ceil(3.0 * max(deviations.x, deviations.y)));
	Texture2D drawn = gTextures[SHADER_TYPES_OCEAN_LIGHT_TEXTURE + 1u];
	float2 sums = 0.0;
	float2 weights = 0.0;
	for (int it = -reach; it <= reach; it++)
	{
		int x = clamp(int(texel.x) + it, first, first + int(size) - 1);
		float2 weight = exp(spreads * float(it * it));
		sums += weight * drawn.Load(int3(x, texel.y, 0)).x;
		weights += weight;
	}
	float2 blurred = sums / weights;
	gOceanLightBlur[texel.y * width + texel.x] = f32tof16(blurred.x) | (f32tof16(blurred.y) << 16u);
}

// the time over which the volume's light's mean follows it (s of the waves' time, see OceanLightMeansAfter)
static const float kOceanLightMeanTime = 1.0;
// and the least share of the way a frame draws it, where the waves' time stands still or crawls: a mean kept from its first
// frames (the light before the scene's shadows of it are made) would stay off from the light it is the mean of
static const float kOceanLightMeanLeast = 1.0 / 64.0;
// how far a wall's lookup in the volume moves out along its normal, in a level's texels (see OceanLightFocusing): a
// texel's light is of what it covers, the inside of a pillar the light doesn't reach too, and as the slices get deeper a
// wall's own texels darkened with it: a ring on a sunlit pillar under the surface. one texel for the filter's
// reach, half of one more for the texel the wall crosses, its center up to half a texel inside it
static const float kOceanLightAwayTexels = 1.5;

// the waves' time over which the volume's light follows the light its beams drew (s, see OceanLightMeansAfter): the slices
// are few, and where the waves focus the light at one's depth in a frame its peak, interpolated over the depths between it
// and the next, lit a streak down a pillar for that frame alone; at high quality, 16 slices, specks (and see
// kOceanLightFocusMost). OceanPier under the water, the waves at 30 frames a second, the 99.9th percentile of the pixels'
// second difference over 30 frames (of 255): low quality 10.86, followed over a twentieth of a second 4.00, a tenth 2.50;
// high 20.26, 7.99 and 4.42, the light the same within 0.1%. over a tenth the pattern on the pillars blurred with the
// waves' motion, over a twentieth less
static const float kOceanLightFollowTime = 0.05;

// the mean over the waves' time of the volume's light at two texels side by side of its image (texel: the left one;
// lights: theirs this frame, made the light the image keeps: the last frame's drawn toward them over
// kOceanLightFollowTime), which the caustics kept apart from temporal upscaling take out (see OceanBeamApart): the
// last frame's (the image's y) at the place the texels cover, drawn toward this frame's over kOceanLightMeanTime. a
// level's corner snaps to its texels as it follows the eye, so the place was at the texel as many texels on as the
// corner moved (OceanData::lightLevelsBefore; the shear's change as the light moves not followed). this frame's light
// where the last frame had none there: where the level is new, resized or moved past it, and where the image was
// remade (the renderer's before-corners none then)
float2 OceanLightMeansAfter(OceanData ocean, uint2 texel, inout float2 lights)
{
	uint size = ocean.lightSize;
	uint2 tile = texel / size;
	uint level = (tile.y * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT + tile.x) / ocean.lightSliceCount;
	uint entry = OceanLightLevelEntry(ocean, level);
	float4 shape = gOceanData[gPushConstants.frameIndex][0].lightLevels[entry];
	float4 before = gOceanData[gPushConstants.frameIndex][0].lightLevelsBefore[entry];
	if (before.z != shape.z)
		return lights;
	int2 at = int2(texel - tile * size) + int2(round((shape.xy - before.xy) / shape.z));
	float weight = max(1.0 - exp(-ocean.timeStep / kOceanLightMeanTime), kOceanLightMeanLeast);
	float follow = 1.0 - exp(-ocean.timeStep / kOceanLightFollowTime);
	Texture2D image = gTextures[SHADER_TYPES_OCEAN_LIGHT_TEXTURE];
	float2 means = lights;
	[ForceUnroll]
	for (int it = 0; it < 2; it++)
	{
		int2 from = at + int2(it, 0);
		if (any(from < 0) || any(from >= int(size)))
			continue;
		float2 last = image.Load(int3(int2(tile * size) + from, 0)).xy;
		// (not a value the blur writes: the image remade, its texels any)
		if (all(last >= 0.0) && all(last < 65000.0))
		{
			means[it] = lerp(last.y, lights[it], weight);
			lights[it] = lerp(last.x, lights[it], follow);
		}
	}
	return means;
}

// and along y, a thread two texels side by side (a gOceanLightTexels word each: the light, then its mean over the waves'
// time, OceanLightMeansAfter): both Gaussians' sums, the beam the sharp part's by its share and the halo's by the rest. the
// mean where the air lets no beam through (ComputeOceanLightTest), the other passes' work none, and in a slice nothing reads
// (OceanLightSliceUnread)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeOceanLightBlurY(uint3 threadId: SV_DispatchThreadID)
{
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	uint size = ocean.lightSize;
	uint width = OceanLightImageWidth(ocean);
	uint2 texel = uint2(2u * threadId.x, threadId.y);
	if (texel.x >= width || texel.y >= OceanLightImageHeight(ocean))
		return;
	float2 beams = 1.0;
	uint2 tile = texel / size;
	if (gOceanLightArgs[SHADER_TYPES_OCEAN_LIGHT_ARGS_LIT] != 0u && !OceanLightSliceUnread(ocean, tile.y * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT + tile.x))
	{
		float4 blur = gOceanData[gPushConstants.frameIndex][0].lightBlurs[tile.y * SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT + tile.x];
		float2 spreads = -0.5 / max(blur.xy * blur.xy, 1e-6);
		int first = int(tile.y * size);
		int reach = int(ceil(3.0 * max(blur.x, blur.y)));
		float4 sums = 0.0; // the left texel's sharp and halo, the right's
		float2 weights = 0.0;
		for (int it = -reach; it <= reach; it++)
		{
			uint y = uint(clamp(int(texel.y) + it, first, first + int(size) - 1));
			float2 weight = exp(spreads * float(it * it));
			uint2 pair = uint2(gOceanLightBlur[y * width + texel.x], gOceanLightBlur[y * width + texel.x + 1u]);
			sums += weight.xyxy * f16tof32(uint4(pair.x, pair.x >> 16u, pair.y, pair.y >> 16u) & 0xffffu);
			weights += weight;
		}
		float4 parts = sums / weights.xyxy;
		beams = lerp(parts.yw, parts.xz, blur.z);
	}
	float2 means = OceanLightMeansAfter(ocean, texel, beams);
	uint index = texel.y * width + texel.x;
	gOceanLightTexels[index] = f32tof16(beams.x) | (f32tof16(means.x) << 16u);
	gOceanLightTexels[index + 1u] = f32tof16(beams.y) | (f32tof16(means.y) << 16u);
}

// how much a level of the volume holds a point (side: 0 under the surface, 1 its mirror; level: of the side's, the finest
// 0; place: m across the sea; depth: as OceanLightLevelAt's): 1 within it, fading to 0 over
// its outer texels and, where the level around it goes deeper, over its last slices' span (that level takes over there;
// where both end on the floor, as deep, the finer one holds it), 0 past it; and where it is in a slice's tile (texels)
float OceanLightLevelHeld(OceanData ocean, uint side, uint level, float2 place, float depth, out float2 at)
{
	float size = float(ocean.lightSize);
	uint entry = side * SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT + level;
	float4 shape = ocean.lightLevels[entry];
	float2 shear = side == 0u ? ocean.lightShear.xy : ocean.lightShear.zw;
	at = (place + shear * depth - shape.xy) / shape.z;
	if (!(depth < shape.w))
		return 0.0;
	float held = saturate(min(min(at.x, at.y), size - max(at.x, at.y)) / kOceanLightFade);
	if (level + 1u < ocean.lightLevelCount && shape.w < ocean.lightLevels[entry + 1u].w)
	{
		float last = OceanLightDepth(shape, float(ocean.lightSliceCount - 2u), ocean.lightSliceCount);
		held *= saturate((shape.w - depth) / (shape.w - last));
	}
	return held;
}

// how much the volume's side (0 under the surface, 1 its mirror) holds a point for the light of the given gLights index:
// the most any of its levels does (0 for another light)
float OceanLightHeld(OceanData ocean, uint lightIndex, uint side, float2 place, float depth)
{
	if (lightIndex != ocean.light)
		return 0.0;
	float held = 0.0;
	[ForceUnroll]
	for (uint level = 0u; level < SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT; level++)
	{
		float2 at;
		if (level < ocean.lightLevelCount)
			held = max(held, OceanLightLevelHeld(ocean, side, level, place, depth, at));
	}
	return held;
}

// a level's light at a point within it (side and level as OceanLightLevelHeld's; at: its place in a slice's tile, texels;
// depth: m under the surface over it, the mirror's height over the surface under it, see OceanDepthAt), and its mean over
// the waves' time (y, see OceanLightMeansAfter): between the slices about its depth, and toward the mean over its first
// texel, where the waves haven't focused the light yet. (the slices are made under the mean level, but looked up under the
// surface: by the mean level, which a crest stands over, the light under a crest stepped on a flat line. and from the
// mean, not 1: the mean holds the scene's shadow of the beam, and from 1 a shadowed pillar had a lit ring under the surface)
float2 OceanLightLevelAt(OceanData ocean, uint side, uint level, float2 at, float depth)
{
	float size = float(ocean.lightSize);
	uint sliceCount = ocean.lightSliceCount;
	float4 shape = ocean.lightLevels[side * SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT + level];
	float slice = float(sliceCount - 1u) * sqrt(saturate((depth - shape.z) / (shape.w - shape.z)));
	uint first = min(uint(slice), sliceCount - 2u);
	float2 inTile = clamp(at, 0.5, size - 0.5);
	SamplerState clamped = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	float2 image = float2(OceanLightImageWidth(ocean), OceanLightImageHeight(ocean));
	float2 focusings[2];
	[ForceUnroll]
	for (uint it = 0u; it < 2u; it++)
	{
		uint instance = (side * ocean.lightLevelCount + level) * sliceCount + first + it;
		uint2 tile = uint2(instance % SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT, instance / SHADER_TYPES_OCEAN_LIGHT_TILE_COUNT);
		focusings[it] = gTextures[SHADER_TYPES_OCEAN_LIGHT_TEXTURE].SampleLevel(clamped, (float2(tile) * size + inTile) / image, 0.0).xy;
	}
	float2 focusing = lerp(focusings[0], focusings[1], saturate(slice - float(first)));
	return float2(lerp(focusing.y, focusing.x, saturate(depth / shape.z)), focusing.y);
}

// the volume's side's light at a point (side: 0 under the surface, 1 its mirror; place: m across the sea; depth: m under
// the surface, the mirror's height over it, as OceanLightLevelAt's) for the light of the given gLights index,
// with 1 where no level holds the point (OceanLightAt's of an outside of 1), the share of an outside's light it keeps
// (rest: 1 where no level holds the point, and for another light, whose light is 1), and how far the light is from its
// mean over the waves' time (swing: the levels' means blended as their lights are, see OceanLightMeansAfter; 0 where no
// level holds the point). away: the surface's normal across the sea, along which the lookup moves off a wall by as many
// of each level's texels as kOceanLightAwayTexels says (0 for none). (its levels unrolled to the most there are, those its
// quality hasn't holding none: OceanData::lightLevels is indexed by numbers known as it compiles)
float OceanLightFocusing(OceanData ocean, uint lightIndex, uint side, float2 place, float depth, float2 away, out float rest, out float swing)
{
	rest = 1.0;
	swing = 0.0;
	if (lightIndex != ocean.light)
		return 1.0;
	float helds[SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT];
	float2 ats[SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT];
	[ForceUnroll]
	for (uint level = 0u; level < SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT; level++)
	{
		helds[level] = 0.0;
		ats[level] = 0.0;
		if (level < ocean.lightLevelCount)
		{
			helds[level] = OceanLightLevelHeld(ocean, side, level, place, depth, ats[level]);
			ats[level] += away * kOceanLightAwayTexels;
		}
	}
	float2 light = 1.0;
	[ForceUnroll]
	for (uint it = 0u; it < SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT; it++)
	{
		uint level = SHADER_TYPES_OCEAN_LIGHT_LEVEL_COUNT - 1u - it;
		// (not where the level inside holds the point wholly: its light takes this one's place)
		if (helds[level] > 0.0 && !(level > 0u && helds[level - 1u] >= 1.0))
		{
			light = lerp(light, OceanLightLevelAt(ocean, side, level, ats[level], depth), helds[level]);
			rest *= 1.0 - helds[level];
		}
	}
	swing = light.x - light.y;
	return light.x;
}

float OceanLightFocusing(OceanData ocean, uint lightIndex, uint side, float2 place, float depth, out float rest)
{
	float swing;
	return OceanLightFocusing(ocean, lightIndex, side, place, depth, 0.0, rest, swing);
}

// the volume's side's light at a point (as OceanLightFocusing's) for the light of the given gLights index: the waves'
// focusing there times what the scene lets through of the beam, each level's where it holds the point, a finer one's over
// the coarser's, over outside (where no level holds the point, and for another light). each level's lerp over the
// light before it is affine in outside, so the light is OceanLightFocusing's plus outside's difference from 1 by the
// share of it the levels keep
float3 OceanLightAt(OceanData ocean, uint lightIndex, uint side, float2 place, float depth, float3 outside)
{
	if (lightIndex != ocean.light)
		return outside;
	float rest;
	float focusing = OceanLightFocusing(ocean, lightIndex, side, place, depth, rest);
	return focusing + (outside - 1.0) * rest;
}

// how far the volume's light at a point of the scene is from its mean over the waves' time (OceanLightFocusing's swing,
// of the side the point is on: under the surface over it, or over it where the volume has its mirror, as the shading has
// it with the waves, see OceanDepthAt; the caller's pass has their images; away as the shading had it, see
// OceanBeamStore), 0 where it holds none
float OceanSwingAt(float3 position, float2 away)
{
	OceanData ocean = gOceanData[gPushConstants.frameIndex][0];
	if (ocean.present == 0u)
		return 0.0;
	float2 place = position.xz * gPushConstants.metersPerUnit;
	float under = OceanDepthAt(ocean, position, true);
	float rest;
	float swing = 0.0;
	if (under > 0.0)
		OceanLightFocusing(ocean, ocean.light, 0u, place, under, away, rest, swing);
	else if (under < 0.0 && ocean.lightSideCount >= SHADER_TYPES_OCEAN_LIGHT_SIDE_COUNT)
		OceanLightFocusing(ocean, ocean.light, 1u, place, -under, away, rest, swing);
	return swing;
}

// the caustics apart from temporal upscaling's history (SHADER_TYPES_UPSCALE_CAUSTICS). the waves' focusing changes the
// light under and over the sea every frame on what holds still, which a history can't follow: it lags, and trails what
// was focused where it no longer is. so the main pass takes the focusing's swing out of its color (MainColor: the
// volume's light at its mean over the waves' time where it holds the point, gShadingFocused) and keeps per pixel the
// light the focusing scales (gShadingBeam), which the composite makes its share of the pixel's composited light (the
// air's and the blended layers' part of it through them); the reconstruction at the output's size is then times 1 plus
// that share times the swing, the volume's at the point the output pixel shows (ComputeUpscaleCaustics). it holds no
// history of its own, so it works with any upscaler's. per render pixel (gOceanBeam, see OceanBeamStore): what the main pass
// keeps, then its share. (the mean, not 1: the volume's light holds the scene's shadow of the beam, so at 1 the frame
// was sunlit under the pier's deck, and where the reconstruction showed what the frame's own samples didn't, its share
// lost, it showed that: sharp blocks of sun and shadow on the pillars, moving each frame. at the mean, the swing alone)
//
// the share may pass 1 (the focusing's light is all of the pixel's but for the scene's shadow of the beam at the volume's
// edge, which the share isn't of), but its product with the swing doesn't by much: the cap keeps a pixel whose light is
// all but none finite
static const float kOceanBeamShareMost = 64.0;

bool OceanBeamApart()
{
	return (gPushConstants.upscale & SHADER_TYPES_UPSCALE_CAUSTICS) != 0u;
}

// a render pixel's in gOceanBeam: rgb as halves, and away (the surface's normal across the sea, as OceanLightFocusing's,
// in [-1, 1]) as bytes in the second word's high half, so that the passes after look the swing up where the shading did
void OceanBeamStore(uint2 pixel, float3 value, float2 away)
{
	uint3 halves = f32tof16(clamp(value, 0.0, 65000.0));
	uint2 bytes = uint2(round(saturate(away * 0.5 + 0.5) * 255.0));
	gOceanBeam[pixel.y * gPushConstants.framebufferWidth + pixel.x] = uint2(halves.x | (halves.y << 16u), halves.z | (bytes.x << 16u) | (bytes.y << 24u));
}

float3 OceanBeamLoad(uint2 pixel, out float2 away)
{
	uint2 halves = gOceanBeam[pixel.y * gPushConstants.framebufferWidth + pixel.x];
	away = float2(uint2(halves.y >> 16u, halves.y >> 24u) & 0xffu) / 127.5 - 1.0;
	return f16tof32(uint3(halves.x, halves.x >> 16u, halves.y) & 0xffffu);
}
