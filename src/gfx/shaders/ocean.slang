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

// a row's or column's four fields as the stages pass them on (from one half to the other), and the stages of the first
// kFieldCount of them: a thread's two texels' fields in rows[0] beforehand, the transformed in the half returned afterward
groupshared float2 gOceanRows[2][SHADER_TYPES_OCEAN_FIELD_COUNT][SHADER_TYPES_OCEAN_SIZE];

uint OceanTransform<let kFieldCount : uint>(uint thread)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint source = 0u;
	[unroll]
	for (uint span = 1u; span < size; span <<= 1u)
	{
		uint destination = OceanButterflyDestination(thread, span);
		[unroll]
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
	float patchSize = ocean.cascadeSizes[cascade];
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(threadId.x + halfIt * (size / 2u), row);
		float4 h0 = gOceanSpectrum[(cascade * size + texel.y) * size + texel.x];
		float2 k = OceanWaveVector(texel, size, patchSize);
		OceanFields fields = OceanEvolve(ocean, k, h0.xy, h0.zw);
		if (whitecaps)
		{
			bool longer = length(k) < ocean.whitecapWaveNumber;
			gOceanRows[0][0][texel.x] = longer ? fields.fields[2] : 0.0;
			gOceanRows[0][1][texel.x] = longer ? fields.fields[3] : 0.0;
		}
		else
		{
			[unroll]
			for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
				gOceanRows[0][fieldIt][texel.x] = fields.fields[fieldIt];
		}
	}
	GroupMemoryBarrierWithGroupSync();
	uint fieldCount = whitecaps ? SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT : SHADER_TYPES_OCEAN_FIELD_COUNT;
	uint result = whitecaps ? OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x) : OceanTransform<SHADER_TYPES_OCEAN_FIELD_COUNT>(threadId.x);
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint x = threadId.x + halfIt * (size / 2u);
		[unroll]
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
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint y = threadId.x + halfIt * (size / 2u);
		[unroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_FIELD_COUNT; fieldIt++)
			if (fieldIt < fieldCount)
				gOceanRows[0][fieldIt][y] = gOceanFft[((block * SHADER_TYPES_OCEAN_FIELD_COUNT + fieldIt) * size + y) * size + column];
	}
	GroupMemoryBarrierWithGroupSync();
	uint result = whitecaps ? OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x) : OceanTransform<SHADER_TYPES_OCEAN_FIELD_COUNT>(threadId.x);
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(column, threadId.x + halfIt * (size / 2u));
		uint texelIndex = texel.y * size + texel.x;
		OceanFields fft;
		[unroll]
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
	ocean.timeSteps = (ocean.foamFirstStep + step) & (SHADER_TYPES_OCEAN_TIME_STEPS - 1u);
	ocean.timeRest = 0.0;
	float patchSize = ocean.cascadeSizes[cascade];
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint2 texel = uint2(threadId.x + halfIt * (size / 2u), row);
		float4 h0 = gOceanSpectrum[(cascade * size + texel.y) * size + texel.x];
		float2 k = OceanWaveVector(texel, size, patchSize);
		OceanFields fields = OceanEvolve(ocean, k, h0.xy, h0.zw);
		bool longer = length(k) < ocean.whitecapWaveNumber;
		gOceanRows[0][0][texel.x] = longer ? fields.fields[2] : 0.0;
		gOceanRows[0][1][texel.x] = longer ? fields.fields[3] : 0.0;
	}
	GroupMemoryBarrierWithGroupSync();
	uint result = OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x);
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint x = threadId.x + halfIt * (size / 2u);
		[unroll]
		for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT; fieldIt++)
			gOceanFft[(((step * SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT + cascade) * SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT + fieldIt) * size + row) * size + x] =
				gOceanRows[result][fieldIt][x];
	}
}

// the foam's steps (see OceanData::foamFirstStep): a column of a cascade that breaks into foam (a group each: the column, the
// cascade; none of a cascade that doesn't), each step in turn transformed along z and its texels' whitecaps' Jacobians made
// (OceanResolve's, as the frame's whitecaps' image has them at that time), each texel's steps since its surface was a whitecap
// (that Jacobian under the threshold, see OceanWhitecaps) counted on, kept in its foam texel (gOceanFoam, as the image's b),
// with what its foam covers at the last step, apart by its age (OceanFoamCover): a texel is a point of the water, so the foam
// it keeps moves with the waves, stretched and squeezed as they stretch and squeeze the surface. the same steps make the same
// foam however the frames took them, from none at most SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS before (OceanData::foamReset)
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
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint texelIndex = (threadId.x + halfIt * (size / 2u)) * size + column;
		steps[halfIt] = ocean.foamReset != 0u ? SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS : min(uint(f16tof32(gOceanFoam[cascade][texelIndex].y)), SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS);
	}
	for (uint step = 0u; step < ocean.foamStepCount; step++)
	{
		// (each thread's texels' fields where it read the last step's results: the transform's sources are read only after
		// the barrier)
		[unroll]
		for (uint halfIt = 0u; halfIt < 2u; halfIt++)
		{
			uint y = threadId.x + halfIt * (size / 2u);
			[unroll]
			for (uint fieldIt = 0u; fieldIt < SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT; fieldIt++)
				gOceanRows[0][fieldIt][y] =
					gOceanFft[(((step * SHADER_TYPES_OCEAN_FOAM_CASCADE_COUNT + cascade) * SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT + fieldIt) * size + y) * size + column];
		}
		GroupMemoryBarrierWithGroupSync();
		uint result = OceanTransform<SHADER_TYPES_OCEAN_WHITECAP_FIELD_COUNT>(threadId.x);
		[unroll]
		for (uint halfIt = 0u; halfIt < 2u; halfIt++)
		{
			uint2 texel = uint2(column, threadId.x + halfIt * (size / 2u));
			OceanFields fft;
			fft.fields[0] = 0.0;
			fft.fields[1] = 0.0;
			fft.fields[2] = gOceanRows[result][0][texel.y];
			fft.fields[3] = gOceanRows[result][1][texel.y];
			float jacobian = OceanJacobian(OceanResolve(texel, fft).derivatives);
			steps[halfIt] = jacobian < ocean.whitecapThreshold ? 0u : min(steps[halfIt] + 1u, SHADER_TYPES_OCEAN_FOAM_LIFE_STEPS);
		}
	}
	[unroll]
	for (uint halfIt = 0u; halfIt < 2u; halfIt++)
	{
		uint texelIndex = (threadId.x + halfIt * (size / 2u)) * size + column;
		float3 cover = OceanFoamCover(steps[halfIt], ocean.foamLives[cascade]);
		gOceanFoam[cascade][texelIndex] = OceanPackHalf4(float4(cover.xy, float(steps[halfIt]), cover.z));
	}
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
	OceanData ocean = gOceanData[frameIndex][0];
	float metersPerUnit = gPushConstants.metersPerUnit;
	uint level = draw.firstIndex + instance;
	float finest = ocean.finestSpacings[min(viewId, SHADER_TYPES_SPLIT_VIEW_COUNT - 1u)];
	float spacing = finest * exp2(float(level));
	float2 eye = gViewData[frameIndex][viewId].eyePosition.xz * metersPerUnit;
	int2 eyeCell = int2(floor(eye / finest));
	int2 hole = level > 0u ? OceanLevelHole(eyeCell, level) : int2(0);
	int2 grid = OceanLevelFirst(eyeCell, level) + OceanLevelQuad(vertexId / 6u, level > 0u, hole) + OceanQuadCorner(vertexId % 6u);
	float morph = OceanMorph(float2(grid) * spacing, eye, spacing);
	float2 place = OceanSnap(grid, morph) * spacing;

	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	uint last = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + (ocean.parity ^ 1u) * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	float3 displacement = 0.0;
	float3 lastDisplacement = 0.0;
	float4 slopes = 0.0;
	float dxz = 0.0;
	[unroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.cascadeSizes[cascade];
		float lod = max(log2(spacing * (1.0 + morph) * float(SHADER_TYPES_OCEAN_SIZE) / size), 0.0);
		OceanTiles tiles = OceanTilesAt(place, cascade, size);
		[unroll]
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
// normal there (the planet's)
struct OceanPixel
{
	float3 normal;
	float roughness;
	float anisotropy;
	float2 along;
	float foam;
	float bubbles;
	float3 up;
};

// the foam's albedo: whitecaps' reflectance, about 40% and flat across the visible (Dierssen 2019's measurements, which put
// Whitlock et al. 1982's 55% too high)
static const float kOceanFoamAlbedo = 0.4;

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
// it cuts its band (its whitecaps' image's), and its rim's, SHADER_TYPES_OCEAN_WHITECAP_RIM) and of what its texels keep of the
// whitecaps before (the foam's image, faded since its step: the young's, and the middle's and the old's spread over
// kOceanFoamSpread's texels, streaked along the wind), all at the place moved a little, so that their edges are ragged
// (kOceanFoamRagged), its copies' by their weights squared as the variances; the whitecaps and their young foam dense, the rest
// lace, foam where any cascade's is, by its texture (OceanFoam); and bubbles under the whitecaps and their young and middle
// foam, spread
OceanPixel OceanPixelAt(float2 place)
{
	uint frameIndex = gPushConstants.frameIndex;
	OceanData ocean = gOceanData[frameIndex][0];
	SamplerState wrap = gSamplers[SHADER_TYPES_DEFAULT_SAMPLER];
	float4 derivatives = FirstTexCoordDerivatives(place) * exp2(gViewData[frameIndex][gShadingViewId].textureLodBias);
	float4 slopes = 0.0;
	float dxz = 0.0;
	// (the shorter waves' covariance: half their variance each way, and the share more along the wind on it)
	float2 wind = ocean.wind.xy;
	float3 covariance = 0.5 * ocean.surface.z * (1.0 - ocean.surface.w) * float3(1.0, 1.0, 0.0) +
						ocean.surface.z * ocean.surface.w * float3(wind.x * wind.x, wind.y * wind.y, wind.x * wind.y);
	float4 slopesAcross = 0.0;
	float denseBare = 1.0;
	float laceBare = 1.0;
	float bubblesBare = 1.0;
	float2 ragged = OceanFoamRagged(place);
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	uint cut = OceanWhitecapCut(ocean);
	[unroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.cascadeSizes[cascade];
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
		float bubbles = 0.0;
		// (what the texels keep, faded since their last step: as from 1 by their lives, near enough over a frame's steps; the
		// middle's and the old's spread, as the footprint's sides, along the wind and across it; and the whitecaps' footprint,
		// each side at least kOceanWhitecapBlur texels)
		bool breaks = OceanBreaks(ocean, cascade);
		float life = breaks ? ocean.foamLives[cascade] : 0.0;
		float fade = life > 0.0 ? exp(-ocean.foamAge / life) : 0.0;
		float2 along = wind * (kOceanFoamStreak / float(SHADER_TYPES_OCEAN_SIZE));
		float2 across = float2(-wind.y, wind.x) / float(SHADER_TYPES_OCEAN_SIZE);
		const float blur = kOceanWhitecapBlur / float(SHADER_TYPES_OCEAN_SIZE);
		float2 blurX = dx * max(1.0, blur / max(length(dx), 1e-12));
		float2 blurY = dy * max(1.0, blur / max(length(dy), 1e-12));
		[unroll]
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
			if (breaks)
			{
				// (at the ragged place: the copy's Jacobian there over the whitecaps' footprint, and the variance of its
				// divergence that footprint averages away, of its derivatives and its displacement image's w, or of the cut
				// cascade's whitecaps' image)
				float2 at = ragged / size + tiles.offsets[corner];
				float4 blurred;
				if (cascade == cut)
					blurred = gTextures[SHADER_TYPES_OCEAN_WHITECAP_TEXTURE].SampleGrad(wrap, at, blurX, blurY);
				else
					blurred = float4(
						gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleGrad(wrap, at, blurX, blurY).zw,
						gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleGrad(wrap, at, blurX, blurY).w,
						gTextures[current + cascade].SampleGrad(wrap, at, blurX, blurY).w);
				float divergence = blurred.x + blurred.y;
				float whitecap = OceanWhitecaps(
					ocean.whitecapThreshold, OceanJacobian(blurred.xyz), max(blurred.w - divergence * divergence, 0.0) + SHADER_TYPES_OCEAN_WHITECAP_RIM);
				float young = gTextures[SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascade].SampleGrad(wrap, at, dx, dy).x;
				float2 spread = gTextures[SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascade].SampleGrad(wrap, at, dx + along * kOceanFoamSpread.x, dy + across * kOceanFoamSpread.x).xy;
				float old = gTextures[SHADER_TYPES_OCEAN_FOAM_TEXTURE + cascade].SampleGrad(wrap, at, dx + along * kOceanFoamSpread.y, dy + across * kOceanFoamSpread.y).w;
				dense += weight * weight * (1.0 - (1.0 - whitecap) * (1.0 - young * fade));
				lace += weight * weight * (spread.y + old) * fade;
				bubbles += weight * weight * max(whitecap, (spread.x + spread.y) * fade);
			}
		}
		denseBare *= 1.0 - dense;
		laceBare *= 1.0 - lace;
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
	pixel.foam = OceanFoam(place, wind, 1.0 - denseBare, 1.0 - laceBare, max(length(derivatives.xy), length(derivatives.zw)), ocean.timeSteps, ocean.timeRest);
	pixel.bubbles = 1.0 - bubblesBare;
	pixel.up = normalize(float3(place.x, ocean.surface.y, place.y));
	return pixel;
}
