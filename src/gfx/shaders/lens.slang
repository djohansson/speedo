// the camera's lens (see LensData, gfx/lens.h): the Lens pass, ComputeLens, makes of the frame at the output's size what
// the lens does to it, between its reconstruction (or its composite, without temporal upscaling) and the final pass:
// the vignetting over the field, the lateral chromatic aberration and the distortion, each from the prescription. then
// the glare: the Bloom pass veils the lens's image over itself (ComputeBloomDown, ComputeBloomUp: a chain of blurs at
// half the output's size and down, summed back into the first level, a share of which the final pass adds), the Flare
// Sources pass finds the bright blobs the frame holds (ComputeFlareSources: the sun's disk, lamps, lit windows), and the
// Flare pass draws their ghosts and starbursts over the lens's image (flare.slang, a layout of its own). a part of
// shaders.slang, which includes it after types/'s headers and sky.h

// a blob is a source of glare from this many times white at the view's exposure, where its texel is this many times
// its surroundings' mean (compact: the sun's disk, a lamp's bulb, a glint; a sunlit wall or a window by day isn't), and
// a ghost or a starburst is drawn from this share of white (see ComputeFlareSources, VertexFlare)
static const float kFlareSourceLeastLuminance = 64.0;
static const float kFlareSourceLeastContrast = 4.0;
static const float kFlareLeastVisible = 1e-3;
// the sources tracked from frame to frame (see ComputeFlareTrack): a candidate within this many output pixels of where a
// source's point of the world projects now is the same, its light blended in by this share (its place taken whole), and a
// source's strength rises or falls by this much a frame as it is found again or not
static const float kFlareTrackReach = 32.0;
static const float kFlareTrackBlend = 0.2;
static const float kFlareTrackRamp = 0.15;
// and a source stays where its point projects while the candidate strays within this many pixels of it (the centroid
// moves with the frames' jitter, and a streak a pixel wide with it)
static const float kFlareTrackDeadZone = 1.5;

float LensLuminance(float3 color)
{
	return dot(color, float3(0.2126, 0.7152, 0.0722));
}

// the sensor's millimeters per output pixel of a view, each way: the sensor's half diagonal is the view's corner from
// its center, and an anamorphic lens's image is squeezed across onto the sensor, the view showing it unsqueezed, so a
// pixel across is a squeeze less on the sensor (see Views::SetLens; FlareSensorMmPerPixel in flare.slang is the same)
float2 LensSensorMmPerPixel(LensData lens, float4 viewport)
{
	float2 toSensor = float2(1.0 / max(lens.squeeze, 1.0), 1.0);
	float halfDiagonalPixels = 0.5 * length(viewport.zw * toSensor);
	return toSensor * lens.halfDiagonal / max(halfDiagonalPixels, 1.0);
}

// the vignetting at a point of the sensor (mm from its center): the light it gets as a share of the axis's, by its
// field angle, over the lens's table from the axis to the corner
float LensVignetting(LensData lens, float2 sensor)
{
	float tangent = length(sensor) / max(lens.focalLength, 1e-3);
	float angle = atan(tangent);
	float sample = saturate(angle / max(lens.fieldAngle, 1e-6)) * float(SHADER_TYPES_LENS_VIGNETTING_COUNT - 1u);
	uint below = uint(floor(sample));
	uint above = min(below + 1u, SHADER_TYPES_LENS_VIGNETTING_COUNT - 1u);
	return lerp(lens.vignetting[below / 4u][below % 4u], lens.vignetting[above / 4u][above % 4u], frac(sample));
}

// the lens's image of the frame at a pixel of the output (see ComputeLens), in a view: the pixel's place in the lens's
// field, by its distance from the view's center over the view's half diagonal (the sensor's half diagonal, at the view's
// corner; on the sensor, which an anamorphic lens's image is squeezed across onto, the view shown unsqueezed, so the
// pixel's offset across is the squeeze more on the view than on the sensor); the distortion maps the pixel, on the
// lens's image, to the point of the ideal image the frame rendered (the ideal radius of a distorted one, the third order
// inverted once: r (1 - k r^2)), which the frame holds wider by the margin so that barrel distortion leaves no corner
// empty; the lateral aberration takes the red and the blue from the ideal points at their images' scale; and the
// vignetting at the field angle scales what the three read
float3 LensSample(Texture2D source, SamplerState linear, LensData lens, float4 viewport, uint2 pixel, uint2 size)
{
	float2 viewportOrigin = viewport.xy;
	float2 viewportSize = viewport.zw;
	float2 center = viewportOrigin + 0.5 * viewportSize;
	float2 toSensor = float2(1.0 / max(lens.squeeze, 1.0), 1.0);
	float halfDiagonalPixels = 0.5 * length(viewportSize * toSensor);
	float2 fromCenter = (float2(pixel) + 0.5 - center) * toSensor / halfDiagonalPixels; // the corner at 1
	float distorted = length(fromCenter);
	float ideal = distorted * (1.0 - lens.distortion * distorted * distorted);
	float2 direction = distorted > 1e-6 ? fromCenter / distorted : float2(0.0, 0.0);
	// the source, the frame rendered: its radius over the margin, per channel over its image's scale
	float3 scales = float3(lens.redScale, 1.0, lens.blueScale) * lens.margin;
	float3 color;
	[unroll]
	for (uint channel = 0; channel < 3; channel++)
	{
		float radius = ideal / max(scales[channel], 1e-3);
		float2 at = center + direction * radius * halfDiagonalPixels / toSensor;
		// within the view's viewport (the sampler clamps at the image's edge, not a split view's)
		at = clamp(at, viewportOrigin + 0.5, viewportOrigin + viewportSize - 0.5);
		color[channel] = source.SampleLevel(linear, at / float2(size), 0.0)[channel];
	}
	// the vignetting where the pixel is on the lens's image (the distorted radius, in mm)
	float vignetting = LensVignetting(lens, fromCenter * lens.halfDiagonal);
	return color * (vignetting * lens.transmittance);
}

// the view's viewport in the output's pixels (ViewData's is in the render target's)
float4 LensOutputViewport(ViewData view, uint2 size)
{
	float2 scale = float2(size) / float2(UpscaleRenderSize());
	return float4(view.viewport.xy * scale, view.viewport.zw * scale);
}

// a point of the sensor (mm from the view's center) as a point of the frame rendered (the output's pixels, continuous:
// the Lens pass's ideal image, the distortion undone and over the margin, the green's; see LensSample), and back (the
// distortion's third order inverted by Newton's method)
float2 LensSensorToFrame(LensData lens, float4 viewport, float2 sensor)
{
	float2 toSensor = float2(1.0 / max(lens.squeeze, 1.0), 1.0);
	float halfDiagonalPixels = 0.5 * length(viewport.zw * toSensor);
	float2 fromCenter = sensor / max(lens.halfDiagonal, 1e-6);
	float distorted = length(fromCenter);
	float ideal = distorted * (1.0 - lens.distortion * distorted * distorted);
	float2 direction = distorted > 1e-6 ? fromCenter / distorted : float2(0.0, 0.0);
	return viewport.xy + 0.5 * viewport.zw + direction * (ideal / max(lens.margin, 1e-3)) * halfDiagonalPixels / toSensor;
}

float2 LensFrameToSensor(LensData lens, float4 viewport, float2 frame)
{
	float2 toSensor = float2(1.0 / max(lens.squeeze, 1.0), 1.0);
	float halfDiagonalPixels = 0.5 * length(viewport.zw * toSensor);
	float2 idealVector = (frame - (viewport.xy + 0.5 * viewport.zw)) * toSensor / max(halfDiagonalPixels, 1.0) * lens.margin;
	float ideal = length(idealVector);
	float distorted = ideal;
	[unroll]
	for (uint stepIt = 0; stepIt < 4; stepIt++)
	{
		float error = distorted * (1.0 - lens.distortion * distorted * distorted) - ideal;
		distorted -= error / max(1.0 - 3.0 * lens.distortion * distorted * distorted, 0.1);
	}
	float2 direction = ideal > 1e-6 ? idealVector / ideal : float2(0.0, 0.0);
	return direction * distorted * lens.halfDiagonal;
}

// the point of the world at a point of the frame rendered (output pixels, the output's viewport of the view), at a depth
// (reversed: 0 is infinitely far, where the point is a direction, w 0), homogeneous; through the jittered projection the
// frame was rendered with (the reconstruction it was lensed from has the jitter taken out)
float4 LensFrameToWorld(ViewData view, float4 viewport, float2 frame, float depth)
{
	float2 ndc = (frame - viewport.xy) / viewport.zw * 2.0 - 1.0 + view.jitter.xy;
	float4 world = mul(view.inverseViewProjection, float4(ndc, depth, 1.0));
	return world.w < 0.0 ? -world : world;
}

// and where a point of the world is in the frame rendered now (output pixels), if in front of the view
bool LensWorldToFrame(ViewData view, float4 viewport, float4 world, out float2 frame)
{
	float4 clip = mul(view.viewProjection, world);
	frame = 0.0;
	if (clip.w <= 1e-9)
		return false;
	float2 ndc = clip.xy / clip.w - view.jitter.xy;
	frame = viewport.xy + (ndc + 1.0) * 0.5 * viewport.zw;
	return true;
}

// the view a source was found in, if it is still there (its output viewport the source's)
bool LensViewOfSource(LensSource source, uint2 outputSize, out ViewData view)
{
	view = gViewData[gPushConstants.frameIndex][min(source.view, SHADER_TYPES_SPLIT_VIEW_COUNT - 1u)];
	return source.view < gPushConstants.viewCount && all(LensOutputViewport(view, outputSize) == source.viewport);
}

// the frame the lens takes, at the output's size: reconstructed (the parity's), or composited at it without temporal
// upscaling (the gTextures slot)
uint LensFrameTexture()
{
	bool upscaled = (gPushConstants.upscale & SHADER_TYPES_UPSCALE_SHARPEN) != 0u;
	return upscaled ? SHADER_TYPES_UPSCALE_COLOR_TEXTURE + UpscaleParity() : SHADER_TYPES_COMPOSITE_TEXTURE;
}

// the frame through the depth of field and the motion blur where their passes ran (see ComputeDofComposite,
// ComputeMotionBlur: a view whose lens draws neither passes through them)
uint LensSourceTexture()
{
	uint ran = gPushConstants.lens;
	return (ran & SHADER_TYPES_LENS_MOTION_BLUR) != 0u ? SHADER_TYPES_MOTION_BLUR_TEXTURE : (ran & SHADER_TYPES_LENS_DOF) != 0u ? SHADER_TYPES_DOF_TEXTURE : LensFrameTexture();
}

[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeLens(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	RWTexture2D lensed = gRWTextures[SHADER_TYPES_LENSED_RW_TEXTURE];
	uint2 size;
	lensed.GetDimensions(size.x, size.y);
	uint2 pixel = dispatchThreadId.xy;
	if (any(pixel >= size))
		return;
	Texture2D source = gTextures[LensSourceTexture()];
	// the pixel's view's lens; outside the views, or where the view's camera is a pinhole, the frame as it is
	ViewData view;
	uint viewIndex;
	bool inView = UpscaleViewAtUv((float2(pixel) + 0.5) / float2(size), view, viewIndex);
	LensData lens = LensOfView(viewIndex);
	if (!inView || lens.enabled == 0u)
	{
		lensed[pixel] = source.Load(int3(pixel, 0));
		return;
	}
	float4 viewport = LensOutputViewport(view, size);
	float3 color = LensSample(source, gSamplers[SHADER_TYPES_CLAMP_SAMPLER], lens, viewport, pixel, size);
	lensed[pixel] = float4(color, 1.0);
}

// the bloom's chain, a level down (see SHADER_TYPES_BLOOM_TEXTURE: PushConstants::depthPyramidLevel says which): the
// level above, the lens's image for the first, filtered over 13 taps a texel of it apart (Jimenez 2014: the 2x2 at half
// a texel weighing half, the 3x3 at a texel the rest; its weights sum to 1, so the light is kept: not the partial Karis
// average, which weighs a tap down by its brightness and dropped the sun's disk, thousands of times white, from the
// chain, with the glare it is the source of)
[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeBloomDown(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	uint level = gPushConstants.depthPyramidLevel;
	RWTexture2D<float4> destination = gBloomLevels[level];
	uint2 size;
	destination.GetDimensions(size.x, size.y);
	uint2 pixel = dispatchThreadId.xy;
	if (any(pixel >= size))
		return;
	float3 result;
	if (level == 0u)
	{
		// the lens's image, sampled: twice this level's size (but for rounding), so the taps are half a texel of this
		// level apart
		float2 uv = (float2(pixel) + 0.5) / float2(size);
		float2 texel = 0.5 / float2(size);
		Texture2D source = gTextures[SHADER_TYPES_LENSED_TEXTURE];
		SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
		float3 taps[13];
		const float2 kOffsets[13] = {
			float2(-2.0, -2.0), float2(0.0, -2.0), float2(2.0, -2.0),
			float2(-2.0, 0.0), float2(0.0, 0.0), float2(2.0, 0.0),
			float2(-2.0, 2.0), float2(0.0, 2.0), float2(2.0, 2.0),
			float2(-1.0, -1.0), float2(1.0, -1.0), float2(-1.0, 1.0), float2(1.0, 1.0)};
		[unroll]
		for (uint tapIt = 0; tapIt < 13; tapIt++)
			taps[tapIt] = max(source.SampleLevel(linear, uv + kOffsets[tapIt] * texel, 0.0).rgb, 0.0);
		result = taps[4] * 0.125 + (taps[0] + taps[2] + taps[6] + taps[8]) * 0.03125 + (taps[1] + taps[3] + taps[5] + taps[7]) * 0.0625 +
				 (taps[9] + taps[10] + taps[11] + taps[12]) * 0.125;
	}
	else
	{
		// the level above through its storage view (written by the dispatch before, in this pass: a sampled view of
		// the chain read what its memory held before the pass on KosmicKrisp), a 4x4 tent over the 2x2 it holds
		RWTexture2D<float4> source = gBloomLevels[level - 1u];
		uint2 sourceSize;
		source.GetDimensions(sourceSize.x, sourceSize.y);
		int2 base = int2(2u * pixel);
		const float kWeights[4] = {1.0, 3.0, 3.0, 1.0};
		result = 0.0;
		[unroll]
		for (int y = -1; y <= 2; y++)
			[unroll]
			for (int x = -1; x <= 2; x++)
			{
				int2 at = clamp(base + int2(x, y), int2(0, 0), int2(sourceSize) - 1);
				result += kWeights[x + 1] * kWeights[y + 1] * max(source[uint2(at)].rgb, 0.0);
			}
		result /= 64.0;
	}
	destination[pixel] = float4(result, 1.0);
}

// the bloom's chain, a level up: the level below (coarser), filtered over a 3x3 tent a texel of it apart, added to this
// level, so that the first holds every level's blur (SHADER_TYPES_BLOOM_LEVEL_COUNT of them, which the final pass
// divides by)
[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeBloomUp(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	uint level = gPushConstants.depthPyramidLevel;
	RWTexture2D<float4> destination = gBloomLevels[level];
	uint2 size;
	destination.GetDimensions(size.x, size.y);
	uint2 pixel = dispatchThreadId.xy;
	if (any(pixel >= size))
		return;
	// the level below through its storage view (see ComputeBloomDown): the 3x3 tent where this texel's center is in it, a
	// quarter of its texel off the center of the texel this one is in, toward this one's side (the tent at the nearer
	// texel and at the farther, bilinearly: [1, 5, 7, 3] / 16 along each axis over the four texels, mirrored for an odd
	// texel). the tent around the texel this one is in gave each 2x2 the same, and the levels' blocks showed as a grid
	// around the sun under a stronger glare
	RWTexture2D<float4> source = gBloomLevels[level + 1u];
	uint2 sourceSize;
	source.GetDimensions(sourceSize.x, sourceSize.y);
	int2 odd = int2(pixel & 1u);
	int2 first = int2(pixel / 2u) - 2 + odd;
	float3 sum = 0.0;
	const float kWeights[4] = {1.0, 5.0, 7.0, 3.0};
	[unroll]
	for (int y = 0; y < 4; y++)
		[unroll]
		for (int x = 0; x < 4; x++)
		{
			int2 at = clamp(first + int2(x, y), int2(0, 0), int2(sourceSize) - 1);
			float weight = kWeights[odd.x != 0 ? 3 - x : x] * kWeights[odd.y != 0 ? 3 - y : y];
			sum += weight * max(source[uint2(at)].rgb, 0.0);
		}
	destination[pixel] = float4(destination[pixel].rgb + sum / 256.0, 1.0);
}

// the glare's sources (see LensSource, the Flare pass): a thread per texel of the bloom's third level (an eighth of the
// output each way) in a view whose lens draws flares finds the blobs brighter than kFlareSourceLeastLuminance at the
// view's exposure whose texel is the brightest of their 5x5 (ties by place), and lists each (gLensSources, counted in
// gLensSourceCount, the first SHADER_TYPES_LENS_CANDIDATE_COUNT kept, with its view): where it is on the sensor (the
// luminance weighted centroid of the 5x5's bright texels, mm from the view's center) and its light at the lens (the
// texels' radiance times their solid angle, over the vignetting the lens's image was darkened by there), if its
// brightest ghost or its starburst would show
[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeFlareSources(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	const uint kLevel = 2u;
	RWTexture2D<float4> bloom = gBloomLevels[kLevel];
	uint2 outputSize;
	gTextures[SHADER_TYPES_LENSED_TEXTURE].GetDimensions(outputSize.x, outputSize.y);
	uint2 size;
	bloom.GetDimensions(size.x, size.y);
	uint2 texel = dispatchThreadId.xy;
	if (any(texel >= size))
		return;
	ViewData view;
	uint viewIndex;
	if (!UpscaleViewAtUv((float2(texel) + 0.5) / float2(size), view, viewIndex))
		return;
	LensData lens = LensOfView(viewIndex);
	if (lens.enabled == 0u || lens.flares == 0u)
		return;
	float4 viewport = LensOutputViewport(view, outputSize);
	float exposure = view.exposure;
	float3 here = max(bloom[texel].rgb, 0.0);
	float luminance = LensLuminance(here) * exposure;
	if (luminance < kFlareSourceLeastLuminance)
		return;
	float3 fluxSum = 0.0;
	float2 centroid = 0.0;
	float weightSum = 0.0;
	float ringSum = 0.0;
	for (int y = -2; y <= 2; y++)
		for (int x = -2; x <= 2; x++)
		{
			int2 at = clamp(int2(texel) + int2(x, y), int2(0, 0), int2(size) - 1);
			float3 color = max(bloom[uint2(at)].rgb, 0.0);
			float there = LensLuminance(color) * exposure;
			bool before = at.y < int(texel.y) || (at.y == int(texel.y) && at.x < int(texel.x));
			if (any(at != int2(texel)) && (there > luminance || (there == luminance && before)))
				return;
			if (max(abs(x), abs(y)) == 2)
				ringSum += there;
			if (there >= 0.25 * kFlareSourceLeastLuminance)
			{
				fluxSum += color;
				centroid += there * (float2(at) + 0.5);
				weightSum += there;
			}
		}
	// compact: well above the ring around it
	if (luminance < kFlareSourceLeastContrast * ringSum / 16.0)
		return;
	centroid /= max(weightSum, 1e-6);
	// on the sensor, and the light: the texels' radiance times their solid angle (each texelPixels squared pixels of
	// (a pixel's mm over the focal length) squared steradians)
	float2 texelPixels = float2(outputSize) / float2(size);
	float2 mmPerPixel = LensSensorMmPerPixel(lens, viewport);
	float2 sensor = (centroid * texelPixels - (viewport.xy + 0.5 * viewport.zw)) * mmPerPixel;
	float2 texelMm = texelPixels * mmPerPixel;
	float solidAngle = texelMm.x * texelMm.y / max(lens.focalLength * lens.focalLength, 1e-6);
	float3 flux = fluxSum * solidAngle / max(LensVignetting(lens, sensor) * lens.transmittance, 1e-3);
	// worth drawing: its brightest ghost, or its starburst where its far field begins (the near field is every pixel's,
	// see ComputeStarburst: half the reach, in half texels of two pixels each), above kFlareLeastVisible at the exposure
	float farField = float(SHADER_TYPES_STAR_REACH) * min(mmPerPixel.x, mmPerPixel.y);
	float light = LensLuminance(flux) * exposure;
	if (light * max(lens.ghostGain, lens.starGain / (farField * farField)) < kFlareLeastVisible)
		return;
	// and bright enough to be among the brightest the sources keep (half the least of a full list's, last frame, see
	// ComputeFlareTrack), so that a frame of glints doesn't fill the candidates with arbitrary ones
	if (light < 0.5 * asfloat(gLensSourceCount[3]))
		return;
	// a candidate (see ComputeFlareTrack)
	uint index;
	InterlockedAdd(gLensSourceCount[SHADER_TYPES_LENS_SOURCE_CANDIDATES], 1u, index);
	if (index >= SHADER_TYPES_LENS_CANDIDATE_COUNT)
		return;
	LensSource source;
	source.position = float4(sensor, exposure, 0.0);
	source.flux = float4(flux, 0.0);
	source.viewport = viewport;
	source.view = viewIndex;
	source.padding0 = 0u;
	source.padding1 = 0u;
	source.padding2 = 0u;
	// the point of the world under it (the frame's depth there, at the render's size), for the tracking
	float2 frame = LensSensorToFrame(lens, viewport, sensor);
	int2 renderSize = UpscaleRenderSize();
	int2 renderPixel = clamp(int2(frame * float2(renderSize) / float2(outputSize)), int2(0, 0), renderSize - 1);
	source.world = LensFrameToWorld(view, viewport, frame, gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(renderPixel, 0)).r);
	gLensSources[SHADER_TYPES_LENS_SOURCE_CANDIDATES * SHADER_TYPES_LENS_SOURCE_COUNT + index] = source;
}

// the frame's sources from the last frame's and the candidates (one thread: at most SHADER_TYPES_LENS_SOURCE_COUNT of
// the last frame's, SHADER_TYPES_LENS_CANDIDATE_COUNT candidates): each of the last frame's matched to the nearest
// candidate of its view within kFlareTrackReach, its place and light blended toward it and its strength up by
// kFlareTrackRamp, or, unmatched, its strength down by as much and dropped at 0 (at once where its view is gone or its
// lens draws no flares now); then the candidates left, the brightest first, as new sources of that strength, while there
// is room. so a flare fades in over a few frames and out over a few, and never jumps between the blobs a bright frame
// holds. a full list keeps its least light at the exposure, which the next frame's candidates must reach half of
// (gLensSourceCount's fourth word)
[shader("compute")]
[numthreads(1, 1, 1)]
void ComputeFlareTrack(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	// (every view's lens has the frame's grain frame, the lists' parity)
	uint parity = LensOfView(0u).grainFrame & 1u;
	uint previousParity = parity ^ 1u;
	uint previousFirst = previousParity * SHADER_TYPES_LENS_SOURCE_COUNT;
	uint candidateFirst = SHADER_TYPES_LENS_SOURCE_CANDIDATES * SHADER_TYPES_LENS_SOURCE_COUNT;
	uint currentFirst = parity * SHADER_TYPES_LENS_SOURCE_COUNT;
	uint previousCount = min(gLensSourceCount[previousParity], SHADER_TYPES_LENS_SOURCE_COUNT);
	uint candidateCount = min(gLensSourceCount[SHADER_TYPES_LENS_SOURCE_CANDIDATES], SHADER_TYPES_LENS_CANDIDATE_COUNT);
	bool taken[SHADER_TYPES_LENS_CANDIDATE_COUNT];
	for (uint candidateIt = 0; candidateIt < SHADER_TYPES_LENS_CANDIDATE_COUNT; candidateIt++)
		taken[candidateIt] = false;
	uint2 outputSize;
	gTextures[SHADER_TYPES_LENSED_TEXTURE].GetDimensions(outputSize.x, outputSize.y);
	uint count = 0;
	for (uint previousIt = 0; previousIt < previousCount; previousIt++)
	{
		LensSource source = gLensSources[previousFirst + previousIt];
		LensData lens = LensOfView(source.view);
		float2 mmPerPixel = LensSensorMmPerPixel(lens, source.viewport);
		// where it is now: its point of the world through this frame's projection (the camera turned or moved since; the
		// sun a direction, a lamp at the depth it was found at), dropped where its view is gone, its lens draws no flares
		// or it is behind
		ViewData view;
		float2 frame;
		if (!LensViewOfSource(source, outputSize, view) || lens.enabled == 0u || lens.flares == 0u || !LensWorldToFrame(view, source.viewport, source.world, frame))
			continue;
		source.position.xy = LensFrameToSensor(lens, source.viewport, frame);
		float reach = kFlareTrackReach * max(mmPerPixel.x, mmPerPixel.y);
		uint nearest = SHADER_TYPES_LENS_CANDIDATE_COUNT;
		float nearestDistance = reach;
		for (uint candidateIt = 0; candidateIt < candidateCount; candidateIt++)
		{
			if (taken[candidateIt])
				continue;
			LensSource candidate = gLensSources[candidateFirst + candidateIt];
			if (candidate.view != source.view || any(candidate.viewport != source.viewport))
				continue;
			float distance = length(candidate.position.xy - source.position.xy);
			if (distance < nearestDistance)
			{
				nearest = candidateIt;
				nearestDistance = distance;
			}
		}
		if (nearest < SHADER_TYPES_LENS_CANDIDATE_COUNT)
		{
			taken[nearest] = true;
			LensSource candidate = gLensSources[candidateFirst + nearest];
			// where the candidate is, unless within the dead zone of where it was projected to (the centroid moves with the
			// frames' jitter); not blended toward it, which trailed the camera by a few frames' motion (the user's
			// anamorphic pose on ABeautifulGame, 2026-11-06)
			if (nearestDistance > kFlareTrackDeadZone * max(mmPerPixel.x, mmPerPixel.y))
			{
				source.position.xy = candidate.position.xy;
				source.world = candidate.world;
			}
			source.position.z = candidate.position.z;
			source.position.w = min(source.position.w + kFlareTrackRamp, 1.0);
			source.flux.rgb = lerp(source.flux.rgb, candidate.flux.rgb, kFlareTrackBlend);
		}
		else
		{
			source.position.w -= kFlareTrackRamp;
			if (source.position.w <= 0.0)
				continue;
		}
		if (count < SHADER_TYPES_LENS_SOURCE_COUNT)
			gLensSources[currentFirst + count++] = source;
	}
	// the candidates left, the brightest first
	while (count < SHADER_TYPES_LENS_SOURCE_COUNT)
	{
		uint brightest = SHADER_TYPES_LENS_CANDIDATE_COUNT;
		float brightestLight = 0.0;
		for (uint candidateIt = 0; candidateIt < candidateCount; candidateIt++)
		{
			if (taken[candidateIt])
				continue;
			LensSource candidate = gLensSources[candidateFirst + candidateIt];
			float light = LensLuminance(candidate.flux.rgb) * candidate.position.z;
			if (brightest == SHADER_TYPES_LENS_CANDIDATE_COUNT || light > brightestLight)
			{
				brightest = candidateIt;
				brightestLight = light;
			}
		}
		if (brightest == SHADER_TYPES_LENS_CANDIDATE_COUNT)
			break;
		taken[brightest] = true;
		LensSource source = gLensSources[candidateFirst + brightest];
		source.position.w = kFlareTrackRamp;
		gLensSources[currentFirst + count++] = source;
	}
	gLensSourceCount[parity] = count;
	// a full list's least light, for the next frame's candidates (none while there is room)
	float least = 0.0;
	if (count == SHADER_TYPES_LENS_SOURCE_COUNT)
	{
		least = 3.0e38;
		for (uint sourceIt = 0; sourceIt < count; sourceIt++)
		{
			LensSource source = gLensSources[currentFirst + sourceIt];
			least = min(least, LensLuminance(source.flux.rgb) * source.position.z);
		}
	}
	gLensSourceCount[3] = asuint(least);
}

// each source's size (after ComputeFlareTrack, a group of 16x16 threads a source of the frame's list): the disk as large
// as the lens's image's pixels above half the brightest, within kFlareSizeWindow output pixels each way around it (the
// sun's disk is uniform, a lamp's bulb near it), its radius on the sensor (mm, in LensSource::flux.w). the sprites spread
// a spike across by it (see FlareStarburst): an extended source's spikes are bands as wide as it, as the near field
// gathers them (ComputeStarburst), and drawn as lines from a point the sun's turned thin where the far field began
static const uint kFlareSizeWindow = 64u;
groupshared float gFlareSizeShared[256];

[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeFlareSize(uint3 groupThreadId : SV_GroupThreadID, uint3 groupId : SV_GroupID)
{
	uint parity = LensOfView(0u).grainFrame & 1u;
	uint sourceIndex = groupId.x;
	if (sourceIndex >= min(gLensSourceCount[parity], SHADER_TYPES_LENS_SOURCE_COUNT))
		return;
	uint index = parity * SHADER_TYPES_LENS_SOURCE_COUNT + sourceIndex;
	LensSource source = gLensSources[index];
	LensData lens = LensOfView(source.view);
	Texture2D lensed = gTextures[SHADER_TYPES_LENSED_TEXTURE];
	uint2 outputSize;
	lensed.GetDimensions(outputSize.x, outputSize.y);
	float2 mmPerPixel = LensSensorMmPerPixel(lens, source.viewport);
	float2 center = source.viewport.xy + 0.5 * source.viewport.zw + source.position.xy / mmPerPixel;
	int2 first = int2(floor(center)) - int(kFlareSizeWindow / 2u);
	// each thread a 4x4 of the window: the brightest, then how many are above half of it
	const uint kCell = kFlareSizeWindow / 16u;
	float values[kCell * kCell];
	float brightest = 0.0;
	for (uint y = 0; y < kCell; y++)
		for (uint x = 0; x < kCell; x++)
		{
			int2 at = first + int2(groupThreadId.xy * kCell + uint2(x, y));
			bool inside = all(at >= int2(source.viewport.xy)) && all(at < int2(source.viewport.xy + source.viewport.zw)) && all(at < int2(outputSize));
			float value = inside ? LensLuminance(max(lensed.Load(int3(at, 0)).rgb, 0.0)) : 0.0;
			values[y * kCell + x] = value;
			brightest = max(brightest, value);
		}
	uint thread = groupThreadId.y * 16u + groupThreadId.x;
	gFlareSizeShared[thread] = brightest;
	GroupMemoryBarrierWithGroupSync();
	for (uint stride = 128u; stride > 0u; stride /= 2u)
	{
		if (thread < stride)
			gFlareSizeShared[thread] = max(gFlareSizeShared[thread], gFlareSizeShared[thread + stride]);
		GroupMemoryBarrierWithGroupSync();
	}
	float halfPeak = 0.5 * gFlareSizeShared[0];
	GroupMemoryBarrierWithGroupSync();
	float count = 0.0;
	for (uint cellIt = 0; cellIt < kCell * kCell; cellIt++)
		count += values[cellIt] >= halfPeak && halfPeak > 0.0 ? 1.0 : 0.0;
	gFlareSizeShared[thread] = count;
	GroupMemoryBarrierWithGroupSync();
	for (uint stride = 128u; stride > 0u; stride /= 2u)
	{
		if (thread < stride)
			gFlareSizeShared[thread] += gFlareSizeShared[thread + stride];
		GroupMemoryBarrierWithGroupSync();
	}
	if (thread == 0u)
	{
		// the disk of that area, on the sensor (an anamorphic lens's pixels are narrower there across: the area's)
		float radiusPixels = sqrt(gFlareSizeShared[0] / 3.14159265);
		gLensSources[index].flux.w = radiusPixels * sqrt(mmPerPixel.x * mmPerPixel.y);
	}
}

// the starburst's near field (the Starburst pass, see ComputeStarburst): each tile's brightest, SHADER_TYPES_STAR_TILE_SIZE
// half texels each way (twice as many output pixels), the largest channel at the view's exposure: a group per tile, a
// thread per half texel, its 2x2 of the lens's image
groupshared float gStarTileBrightest[SHADER_TYPES_STAR_TILE_SIZE * SHADER_TYPES_STAR_TILE_SIZE];

[shader("compute")]
[numthreads(SHADER_TYPES_STAR_TILE_SIZE, SHADER_TYPES_STAR_TILE_SIZE, 1)]
void ComputeStarTiles(uint3 dispatchThreadId : SV_DispatchThreadID, uint3 groupThreadId : SV_GroupThreadID, uint3 groupId : SV_GroupID)
{
	Texture2D lensed = gTextures[SHADER_TYPES_LENSED_TEXTURE];
	uint2 outputSize;
	lensed.GetDimensions(outputSize.x, outputSize.y);
	uint2 pixel = 2u * dispatchThreadId.xy;
	float brightest = 0.0;
	float3 sum = 0.0;
	ViewData view;
	if (all(pixel < outputSize) && UpscaleViewAtUv((float2(pixel) + 1.0) / float2(outputSize), view))
	{
		[unroll]
		for (uint y = 0; y < 2; y++)
			[unroll]
			for (uint x = 0; x < 2; x++)
			{
				uint2 at = min(pixel + uint2(x, y), outputSize - 1u);
				float3 color = max(lensed.Load(int3(at, 0)).rgb, 0.0);
				sum += color;
				brightest = max(brightest, max(color.r, max(color.g, color.b)) * view.exposure);
			}
	}
	// and the image the gather takes, at half the output's size (each half texel its 2x2's mean, black outside the views):
	// sampling the lens's image at the output's size cost twice as much at the reach (6.5 ms more at 1440p, 8 blades)
	RWTexture2D source = gRWTextures[SHADER_TYPES_STAR_SOURCE_RW_TEXTURE];
	uint2 sourceSize;
	source.GetDimensions(sourceSize.x, sourceSize.y);
	if (all(dispatchThreadId.xy < sourceSize))
		source[dispatchThreadId.xy] = float4(0.25 * sum, 1.0);
	uint thread = groupThreadId.y * SHADER_TYPES_STAR_TILE_SIZE + groupThreadId.x;
	gStarTileBrightest[thread] = brightest;
	GroupMemoryBarrierWithGroupSync();
	for (uint stride = SHADER_TYPES_STAR_TILE_SIZE * SHADER_TYPES_STAR_TILE_SIZE / 2u; stride > 0u; stride /= 2u)
	{
		if (thread < stride)
			gStarTileBrightest[thread] = max(gStarTileBrightest[thread], gStarTileBrightest[thread + stride]);
		GroupMemoryBarrierWithGroupSync();
	}
	if (thread == 0u)
	{
		RWTexture2D tiles = gRWTextures[SHADER_TYPES_STAR_TILES_RW_TEXTURE];
		uint2 tileCount;
		tiles.GetDimensions(tileCount.x, tileCount.y);
		if (all(groupId.xy < tileCount))
			tiles[groupId.xy] = float4(min(gStarTileBrightest[0], 65000.0), 0.0, 0.0, 0.0);
	}
}

// an anamorphic lens's streaks' running sums (the Streak Scan pass, see ComputeStarburst): each row of the lens's image at
// half the output's size summed from its left, a group a row (each thread a run of it, the runs' totals scanned in
// groupshared memory, Hillis and Steele), so that a streak's box along the row is two reads
groupshared float3 gStreakRuns[SHADER_TYPES_STREAK_SCAN_THREAD_COUNT];

[shader("compute")]
[numthreads(SHADER_TYPES_STREAK_SCAN_THREAD_COUNT, 1, 1)]
void ComputeStreakScan(uint3 groupThreadId : SV_GroupThreadID, uint3 groupId : SV_GroupID)
{
	RWTexture2D sum = gRWTextures[SHADER_TYPES_STREAK_SUM_RW_TEXTURE];
	uint2 size;
	sum.GetDimensions(size.x, size.y);
	uint row = groupId.y;
	if (row >= size.y)
		return;
	Texture2D source = gTextures[SHADER_TYPES_STAR_SOURCE_TEXTURE];
	uint thread = groupThreadId.x;
	uint run = (size.x + SHADER_TYPES_STREAK_SCAN_THREAD_COUNT - 1u) / SHADER_TYPES_STREAK_SCAN_THREAD_COUNT;
	uint first = thread * run;
	float3 total = 0.0;
	for (uint it = 0; it < run; it++)
	{
		uint x = first + it;
		if (x < size.x)
			total += max(source.Load(int3(int(x), int(row), 0)).rgb, 0.0);
	}
	gStreakRuns[thread] = total;
	GroupMemoryBarrierWithGroupSync();
	for (uint offset = 1u; offset < SHADER_TYPES_STREAK_SCAN_THREAD_COUNT; offset *= 2u)
	{
		float3 before = thread >= offset ? gStreakRuns[thread - offset] : float3(0.0, 0.0, 0.0);
		GroupMemoryBarrierWithGroupSync();
		gStreakRuns[thread] += before;
		GroupMemoryBarrierWithGroupSync();
	}
	float3 running = thread > 0u ? gStreakRuns[thread - 1u] : float3(0.0, 0.0, 0.0);
	for (uint it = 0; it < run; it++)
	{
		uint x = first + it;
		if (x < size.x)
		{
			running += max(source.Load(int3(int(x), int(row), 0)).rgb, 0.0);
			sum[uint2(x, row)] = float4(running, 1.0);
		}
	}
}

// an anamorphic lens's streaks at a half texel (see lens::Streak): per pair of its cylinders' surfaces, the reflectances'
// product times the row's mean over the line's half length either way (output pixels across: the sensor's mm over the
// view's mm per pixel across), within the view's viewport (the running sums' difference)
float3 StreakLight(LensData lens, uint2 texel, float2 mmPerPixel, float4 viewport)
{
	Texture2D sum = gTextures[SHADER_TYPES_STREAK_SUM_TEXTURE];
	int low = int(floor(0.5 * viewport.x));
	int high = int(ceil(0.5 * (viewport.x + viewport.z))) - 1;
	float3 light = 0.0;
	for (uint streakIt = 0; streakIt < min(lens.streakCount, SHADER_TYPES_LENS_STREAK_COUNT); streakIt++)
	{
		float4 streak = lens.streaks[streakIt];
		float halfTexels = 0.5 * streak.w / max(mmPerPixel.x, 1e-6);
		if (halfTexels < 1.0)
			continue;
		int left = max(int(texel.x) - int(halfTexels), low);
		int right = min(int(texel.x) + int(halfTexels), high);
		if (right < left)
			continue;
		float3 before = left > 0 ? sum.Load(int3(left - 1, int(texel.y), 0)).rgb : float3(0.0, 0.0, 0.0);
		float3 through = sum.Load(int3(right, int(texel.y), 0)).rgb;
		light += streak.rgb * (through - before) / (2.0 * halfTexels + 1.0);
	}
	return light;
}

// the blades' polygon's edges' straight length (mm; FlareEdgeLength in flare.slang, lens::StraightEdgeLength): the
// stop's radius its apothem, its edge 2 a tan(pi / N), or the chord the round opening leaves of it (none wide open)
float StarEdgeLength(LensData lens)
{
	if (lens.bladeCount < 3u)
		return 0.0;
	float open = lens.openRadius > 0.0 ? lens.openRadius : 1.0e30;
	float edge = 2.0 * lens.stopRadius * tan(3.14159265 / float(lens.bladeCount));
	float chord = 2.0 * sqrt(max(open * open - lens.stopRadius * lens.stopRadius, 0.0));
	return min(edge, chord);
}

// a straight edge's far field over the image, per channel (mm): the edge's length times the f-number squared times the
// wavelength over pi cubed times the focal length (see FlareStarburst: the streak of a source of light F at a distance r
// along the edge's normal holds F times the edge's length squared times the f-number squared over pi cubed, times the
// wavelength times the focal length over the edge, over r squared, across it; spread over every point of the image, a
// pixel takes from the points along each direction their radiance times that over the focal length squared, times the
// step over r squared: this over the step, over the step's count squared)
float3 StarCoefficient(LensData lens, float edge)
{
	float fNumber = lens.focalLength / max(2.0 * lens.pupilRadius, 1e-3);
	const float3 kWavelengths = float3(650.0e-6, 550.0e-6, 450.0e-6); // mm (lens::kWavelengths)
	return edge * fNumber * fNumber * kWavelengths / (31.0062767 * max(lens.focalLength, 1e-3));
}

// the sum of the starburst's gather's weights over its steps past the first-th to the last-th (see ComputeStarburst: the
// fade over the distance squared, a step a half texel): the first few as they are, the rest by their integral (the
// steps' weights as the midpoints' of unit spans), the faded half of the reach in four pieces
float StarTail(float first, float last)
{
	const float reach = float(SHADER_TYPES_STAR_REACH);
	last = min(last, reach);
	if (!(last > first))
		return 0.0;
	float sum = 0.0;
	float at = first;
	float plain = min(last, 0.5 * reach);
	while (at < 3.0 && at < plain)
	{
		at += 1.0;
		sum += 1.0 / (at * at);
	}
	if (plain > at)
		sum += 1.0 / (at + 0.5) - 1.0 / (plain + 0.5);
	float from = max(at, 0.5 * reach) + 0.5;
	float to = last + 0.5;
	if (to > from)
		for (uint pieceIt = 0; pieceIt < 4u; pieceIt++)
		{
			float x = from + (float(pieceIt) + 0.5) * (to - from) * 0.25;
			sum += (1.0 - smoothstep(0.5 * reach, reach, x)) / (x * x) * ((to - from) * 0.25);
		}
	return sum;
}

// the starburst's near field (the aperture's blades' diffraction, and an anamorphic lens's cylinder's streak across, see
// FlareStarburst), of every point of the image: a thread per half texel gathers along each of the spikes' directions (the
// blades' edges' normals either way: an even count's opposite edges share a line, twice as bright; an odd count's 2N
// spikes) the lens's image a half texel a step, each step's radiance times StarCoefficient over the step on the sensor
// over the step's count squared, as far as the brightest tile around would show (kFlareLeastVisible at the exposure) and
// at most SHADER_TYPES_STAR_REACH steps, fading out over the second half, where the sources' sprites take over (the far
// field, see VertexFlare). so a frame of glints, each a pixel, has a star on each, whatever their number; the final pass
// adds it
[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeStarburst(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	RWTexture2D star = gRWTextures[SHADER_TYPES_STAR_RW_TEXTURE];
	uint2 size;
	star.GetDimensions(size.x, size.y);
	uint2 texel = dispatchThreadId.xy;
	if (any(texel >= size))
		return;
	Texture2D lensed = gTextures[SHADER_TYPES_LENSED_TEXTURE];
	uint2 outputSize;
	lensed.GetDimensions(outputSize.x, outputSize.y);
	// the half texel's center, the corner of its 2x2 of output pixels (a linear tap there is their mean), and its view's
	// lens: none outside the views, or where the view's lens draws no flares
	float2 pixel = 2.0 * float2(texel) + 1.0;
	ViewData view;
	uint viewIndex;
	bool inView = UpscaleViewAtUv(pixel / float2(outputSize), view, viewIndex);
	LensData lens = LensOfView(viewIndex);
	float edge = StarEdgeLength(lens);
	bool cylinder = lens.squeeze > 1.0;
	if (!inView || lens.enabled == 0u || lens.flares == 0u || (edge <= 0.0 && !cylinder))
	{
		star[texel] = float4(0.0, 0.0, 0.0, 0.0);
		return;
	}
	float4 viewport = LensOutputViewport(view, outputSize);
	float2 mmPerPixel = LensSensorMmPerPixel(lens, viewport);
	// an anamorphic lens's streaks, every point's (see StreakLight)
	float3 streaks = lens.streakCount != 0u ? StreakLight(lens, texel, mmPerPixel, viewport) : float3(0.0, 0.0, 0.0);
	bool evenBlades = (lens.bladeCount & 1u) == 0u;
	float3 bladeCoefficient = edge > 0.0 ? StarCoefficient(lens, edge) * (evenBlades ? 2.0 : 1.0) : 0.0;
	// the cylinder's edge, the lens's whole clear aperture, tinted blue as its coatings reflect it (FlareStarburst's)
	float3 cylinderCoefficient = cylinder ? StarCoefficient(lens, 2.0 * lens.entranceRadius) * float3(0.55, 0.75, 1.0) : 0.0;
	// the reach: the brightest tile within it, its spikes to kFlareLeastVisible at the shortest step
	Texture2D tiles = gTextures[SHADER_TYPES_STAR_TILES_TEXTURE];
	uint2 tileCount;
	tiles.GetDimensions(tileCount.x, tileCount.y);
	int2 tile = int2(texel / SHADER_TYPES_STAR_TILE_SIZE);
	const int kTileReach = int(SHADER_TYPES_STAR_REACH / SHADER_TYPES_STAR_TILE_SIZE);
	float brightest = 0.0;
	for (int y = -kTileReach; y <= kTileReach; y++)
		for (int x = -kTileReach; x <= kTileReach; x++)
			brightest = max(brightest, tiles.Load(int3(clamp(tile + int2(x, y), int2(0, 0), int2(tileCount) - 1), 0)).r);
	float strongest = max(max(bladeCoefficient.r, cylinderCoefficient.r), max(max(bladeCoefficient.g, cylinderCoefficient.g), max(bladeCoefficient.b, cylinderCoefficient.b)));
	float shortestStep = 2.0 * min(mmPerPixel.x, mmPerPixel.y);
	float reach = min(float(SHADER_TYPES_STAR_REACH), sqrt(brightest * strongest / (shortestStep * kFlareLeastVisible)));
	uint stepCount = reach < 1.0 ? 0u : uint(ceil(reach));
	uint bladeDirectionCount = edge > 0.0 ? (evenBlades ? lens.bladeCount : 2u * lens.bladeCount) : 0u;
	uint directionCount = bladeDirectionCount + (cylinder ? 2u : 0u);
	float sector = bladeDirectionCount > 0u ? 2.0 * 3.14159265 / float(bladeDirectionCount) : 0.0;
	// the lens's image at half the output's size (see ComputeStarTiles), in half texels, within the view's viewport
	Texture2D source = gTextures[SHADER_TYPES_STAR_SOURCE_TEXTURE];
	SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	float2 center = float2(texel) + 0.5;
	float2 low = 0.5 * viewport.xy + 0.5;
	float2 high = 0.5 * (viewport.xy + viewport.zw) - 0.5;
	// (the half texel's own radiance: what the steps past the reach are taken to hold, at most, see below)
	float3 own = max(source.SampleLevel(linear, center / float2(size), 0.0).rgb, 0.0);
	float3 sum = 0.0;
	for (uint directionIt = 0; directionIt < directionCount; directionIt++)
	{
		bool blade = directionIt < bladeDirectionCount;
		// the spike's direction on the sensor (an edge's normal, or across), on the view (an anamorphic lens's image is
		// squeezed across onto the sensor), a half texel a step there, and the step on the sensor
		float2 normal = blade ? float2(cos(float(directionIt) * sector), sin(float(directionIt) * sector)) : float2(directionIt == bladeDirectionCount ? 1.0 : -1.0, 0.0);
		float2 onView = normalize(normal / mmPerPixel);
		float stepMm = length(2.0 * onView * mmPerPixel);
		float3 coefficient = (blade ? bladeCoefficient : cylinderCoefficient) / stepMm;
		float3 along = 0.0;
		float3 last = own;
		uint taken = 0u;
		for (uint stepIt = 1u; stepIt <= stepCount; stepIt++)
		{
			float2 at = center - float(stepIt) * onView;
			if (any(at < low) || any(at > high))
				break;
			float distance = float(stepIt);
			float fade = 1.0 - smoothstep(0.5 * float(SHADER_TYPES_STAR_REACH), float(SHADER_TYPES_STAR_REACH), distance);
			last = max(source.SampleLevel(linear, at / float2(size), 0.0).rgb, 0.0);
			along += last * (fade / (distance * distance));
			taken = stepIt;
		}
		// the steps past the reach, to SHADER_TYPES_STAR_REACH or the view's edge: taken to hold what the last step did, no
		// more than the half texel's own (a lone bright point at the last step isn't what is past it), by their weights'
		// sum (StarTail). the reach is as far as the brightest point around would show, a tile's; what is evenly bright
		// (a sky) adds as much again from each step past it, less with each but together a few percent of itself at
		// f/16, more or less of which each tile took by its reach: the sky in blocks, a tile each (the user's report)
		float2 toEdge = abs(center - lerp(low, high, step(onView, float2(0.0, 0.0)))) / max(abs(onView), 1e-6);
		float within = min(float(SHADER_TYPES_STAR_REACH), floor(min(toEdge.x, toEdge.y)));
		along += min(own, last) * StarTail(float(taken), within);
		sum += along * coefficient;
	}
	star[texel] = float4(sum + streaks, 1.0);
}
