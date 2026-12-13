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
// (OceanResolve) into the cascade's images' buffers (gOceanImages, its SHADER_TYPES_OCEAN_IMAGE_COUNT in a row: the
// displacement and its divergence squared, the slopes and the displacement's derivatives along x and z, the slopes' moments
// and the derivative across; see SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE): the divergence's mean and mean square filtered
// by the mips are what the whitecaps' coverage takes (OceanWhitecaps)
[shader("compute")]
[numthreads(SHADER_TYPES_OCEAN_SIZE / 2, 1, 1)]
void ComputeOceanColumns(uint3 groupId: SV_GroupID, uint3 threadId: SV_GroupThreadID)
{
	const uint size = SHADER_TYPES_OCEAN_SIZE;
	uint column = groupId.x;
	uint cascade = groupId.y;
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
		float divergence = surface.derivatives.x + surface.derivatives.y;
		uint texelIndex = texel.y * size + texel.x;
		uint image = cascade * SHADER_TYPES_OCEAN_IMAGE_COUNT;
		gOceanImages[image][texelIndex] = OceanPackHalf4(float4(surface.displacement, divergence * divergence));
		gOceanImages[image + 1u][texelIndex] = OceanPackHalf4(float4(surface.slope, surface.derivatives.xy));
		gOceanImages[image + 2u][texelIndex] = OceanPackHalf4(
			float4(surface.slope.x * surface.slope.x, surface.slope.y * surface.slope.y, surface.slope.x * surface.slope.y, surface.derivatives.z));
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
		float2 uv = place / size;
		float2 copyUv = uv + kOceanRepeatShift;
		float lod = max(log2(spacing * (1.0 + morph) * float(SHADER_TYPES_OCEAN_SIZE) / size), 0.0);
		OceanRepeat repeat = OceanRepeatAt(place, cascade, size);
		float4 patch = gTextures[current + cascade].SampleLevel(wrap, uv, lod);
		float4 copy = gTextures[current + cascade].SampleLevel(wrap, copyUv, lod);
		displacement += repeat.weights.x * patch.xyz + repeat.weights.y * copy.xyz;
		if (vertexStage)
		{
			lastDisplacement += repeat.weights.x * gTextures[last + cascade].SampleLevel(wrap, uv, lod).xyz +
								repeat.weights.y * gTextures[last + cascade].SampleLevel(wrap, copyUv, lod).xyz;
			float4 turn = OceanRepeatTurn(repeat, patch, copy);
			float2 gradient = repeat.gradient;
			slopes += repeat.weights.x * gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleLevel(wrap, uv, lod) +
					  repeat.weights.y * gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleLevel(wrap, copyUv, lod) +
					  float4(turn.y * gradient.x, turn.y * gradient.y, turn.x * gradient.x, turn.z * gradient.y);
			dxz += repeat.weights.x * gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleLevel(wrap, uv, lod).w +
				   repeat.weights.y * gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleLevel(wrap, copyUv, lod).w +
				   0.5 * (turn.x * gradient.y + turn.z * gradient.x);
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
// strength that stretches it along, and the direction along, along the world's x and z), the share of it foam covers, and
// the mean surface's normal there (the planet's)
struct OceanPixel
{
	float3 normal;
	float roughness;
	float anisotropy;
	float2 along;
	float foam;
	float3 up;
};

// the foam's albedo: whitecaps' reflectance, about 40% and flat across the visible (Dierssen 2019's measurements, which put
// Whitlock et al. 1982's 55% too high)
static const float kOceanFoamAlbedo = 0.4;

// a cascade's image at uv (its own: one a repeat) by Catmull-Rom's bicubic of its finest mip's texels, in five bilinear taps
// (the four corners' weights, under 0.6% each, left out and the rest's renormalized): smooth across the texels' edges, where
// the bilinear filter has kinks that a footprint under a texel shows (the foam's edges straight and cornered, the glints'
// creases), and the texels' own values at their centers, as the bilinear filter's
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

// one of a cascade's two repeats at a pixel (the patch or its copy, see OceanRepeat), at uv in it over the footprint dx, dy: its
// displacement (and divergence squared), the means of its slopes and derivatives and of its derivative across (Catmull-Rom's
// as far as smooth says), and the covariance of its slopes and the variance of its divergence the footprint averages away (as
// far as footprint says)
struct OceanPixelRepeat
{
	float4 displacement;
	float4 slopes;
	float dxz;
	float3 covariance;
	float divergenceVariance;
};

OceanPixelRepeat OceanPixelRepeatAt(uint displacementImage, uint cascade, SamplerState wrap, float2 uv, float2 dx, float2 dy, float footprint, float smooth)
{
	OceanPixelRepeat repeat;
	repeat.displacement = gTextures[displacementImage].SampleGrad(wrap, uv, dx, dy);
	float4 slopes = gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade].SampleGrad(wrap, uv, dx, dy);
	float4 moments = gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade].SampleGrad(wrap, uv, dx, dy);
	repeat.covariance = footprint * float3(max(moments.x - slopes.x * slopes.x, 0.0), max(moments.y - slopes.y * slopes.y, 0.0), moments.z - slopes.x * slopes.y);
	float divergence = slopes.z + slopes.w;
	repeat.divergenceVariance = footprint * max(repeat.displacement.w - divergence * divergence, 0.0);
	repeat.slopes = slopes;
	repeat.dxz = moments.w;
	if (smooth > 0.0)
	{
		repeat.slopes = lerp(slopes, OceanCatmullRom(gTextures[SHADER_TYPES_OCEAN_SLOPES_TEXTURE + cascade], wrap, uv), smooth);
		repeat.dxz = lerp(moments.w, OceanCatmullRom(gTextures[SHADER_TYPES_OCEAN_MOMENTS_TEXTURE + cascade], wrap, uv).w, smooth);
	}
	return repeat;
}

// the sea at a pixel of its surface, at its undisplaced place (m across the sea): its normal by every cascade's slopes over the
// pixel's footprint there (filtered as the textures are, anisotropically, the view's lod bias taken), so that what the
// geometry can't hold is in the normals as far as a pixel resolves it; and its lobe by the slopes' covariance the footprint
// averages away (each cascade's mean squares and product of the slopes, its moments' mips, less the mean slopes'), and the
// waves' too short for the finest cascade (OceanData::surface's z, more of it along the wind by its w): Bruneton et al.
// 2010's seamless sea, its waves geometry near, normals farther and the lobe of a rough mirror toward the horizon,
// stretched as the slopes are (OceanLobe). and the share of the footprint whitecaps cover
// (OceanWhitecaps): by the Jacobian of the filtered derivatives and the variance of their divergence the footprint averages
// away (each cascade's mean square, its displacement image's w at the frame's parity, less its mean squared)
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
	float divergenceVariance = 0.0;
	uint current = SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE + ocean.parity * SHADER_TYPES_OCEAN_CASCADE_COUNT;
	[unroll]
	for (uint cascade = 0u; cascade < SHADER_TYPES_OCEAN_CASCADE_COUNT; cascade++)
	{
		float size = ocean.cascadeSizes[cascade];
		float2 uv = place / size;
		float2 dx = derivatives.xy / size;
		float2 dy = derivatives.zw / size;
		// (a footprint under a texel across, the footprint's size in texels squared under 1: the bilinear filter's mean square
		// less its mean squared is then the spread of the texel's corners, not the footprint's, which a smooth field's is a
		// share of, that size squared; and the slopes and derivatives Catmull-Rom's, from half a texel down, where the
		// bilinear filter's kinks show)
		float texels2 = max(dot(dx, dx), dot(dy, dy)) * float(SHADER_TYPES_OCEAN_SIZE * SHADER_TYPES_OCEAN_SIZE);
		float footprint = saturate(texels2);
		float smooth = saturate(2.0 - 2.0 * sqrt(texels2));
		// (the patch and its copy blended, the means by the weights and the angle's gradient, the variances by the weights squared)
		OceanRepeat repeat = OceanRepeatAt(place, cascade, size);
		OceanPixelRepeat patch = OceanPixelRepeatAt(current + cascade, cascade, wrap, uv, dx, dy, footprint, smooth);
		OceanPixelRepeat copy = OceanPixelRepeatAt(current + cascade, cascade, wrap, uv + kOceanRepeatShift, dx, dy, footprint, smooth);
		float2 weights = repeat.weights;
		float2 gradient = repeat.gradient;
		float4 turn = OceanRepeatTurn(repeat, patch.displacement, copy.displacement);
		slopes += weights.x * patch.slopes + weights.y * copy.slopes + float4(turn.y * gradient.x, turn.y * gradient.y, turn.x * gradient.x, turn.z * gradient.y);
		dxz += weights.x * patch.dxz + weights.y * copy.dxz + 0.5 * (turn.x * gradient.y + turn.z * gradient.x);
		covariance += weights.x * weights.x * patch.covariance + weights.y * weights.y * copy.covariance;
		divergenceVariance += weights.x * weights.x * patch.divergenceVariance + weights.y * weights.y * copy.divergenceVariance;
	}
	OceanPixel pixel;
	pixel.normal = OceanSurfaceNormal(slopes, dxz, place, ocean.surface.y);
	float4 lobe = OceanLobe(covariance);
	pixel.roughness = lobe.x;
	pixel.anisotropy = lobe.y;
	pixel.along = lobe.zw;
	pixel.foam = OceanWhitecaps(ocean.whitecapThreshold, OceanJacobian(float3(slopes.zw, dxz)), divergenceVariance);
	pixel.up = normalize(float3(place.x, ocean.surface.y, place.y));
	return pixel;
}
