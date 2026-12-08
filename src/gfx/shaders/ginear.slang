// the indirect lighting's near field: what a pixel's surface sees within a few voxels of it, which the volume's voxels
// can't hold. where a sphere rests on a floor, the floor's voxels at the contact are also the sphere's never drawn inside,
// which gets no light (see ComputeGiResolve), and the gap beside it is thinner than a voxel, all its surfaces lit by the
// gap's own unlit voxels: the volume's lookups there find no light, in blocks a voxel wide (the user's CornellBox poses,
// black rectangles under the spheres). per pixel of the pre-pass's depth, a ray from the surface through the BVHs, as far
// as GiData::nearReach voxels of the clips that light the point (GI Near, ComputeGiNear), its direction one of 16 over
// the 4x4 tile it is in (cosine distributed): the radiance of what it meets (the voxels' there, see GiHitLitAt), or
// where it meets nothing, the volume's light along it from its end; filtered over the pixels around on the same surface
// (GI Near X and Y, ComputeGiNearX and Y): the light the pixel gathers, and the share of its rays that met nothing near;
// upsampled to every pixel and accumulated over frames there (GI Near Temporal), which the main pass's opaque fragments
// take in place of the volume's lookup by how much is near (GiNearIrradiance). a part of shaders.slang, which includes
// it after tracedshadows.slang

// the size of the voxels of the clips that light a point, as the shading blends them (see GiSampleAt); 0 outside them
float GiNearVoxelSize(float3 position)
{
	uint clipCount = gGi[gPushConstants.frameIndex][0].clipCount;
	float remaining = 1.0;
	float size = 0.0;
	for (uint clipIt = 0; clipIt < clipCount && remaining > 0.0; clipIt++)
	{
		GiClipView clip = GiClipViewAt(clipIt);
		float weight = GiClipWeight(clip, position);
		if (weight <= 0.0)
			continue;
		float share = remaining * weight;
		remaining -= share;
		size += share * clip.volumeOrigin.w;
	}
	return remaining < 1.0 ? size / (1.0 - remaining) : 0.0;
}

// a traced pixel's ray (every stride-th pixel each way, GiData::nearStride, see ComputeGiNear): one of 16 directions
// over the 4x4 tile of traced pixels it is in, cosine distributed about the normal (a point of the unit disk lifted onto
// the hemisphere, Malley's method): the disk's points as the traced shadows' (ShadowDiskPoint, every row and column of
// a tile all four bands of the radius and quarters of the circle), turned per tile by a hash of its own. accumulated over
// frames (turn: the frame, see GiData::nearTemporal), each frame's are another set: shifted within the tile, so that each
// pixel takes all 16 over 16 frames, and turned by another hash (fixed, the rays' grain was fixed to the screen, which
// moved over the scene with the camera), and the tile's radii moved within their sixteenths by a hash of the tile and
// the frame (at their middles, a surface's rays left it at 16 angles from its normal alone, whatever the frame: a small
// bright thing was met only from where it lay at one of those angles, so the light it gave a wall came in rings around
// it, veach-bidir's walls around its wall lamp's beam in the glTF research set: the user's report, 2026-12-01)
float3 GiNearDirection(int2 pixel, float3 normal, uint turn, uint stride)
{
	int2 tiled = (pixel / int(stride)) + int2(turn & 3u, (turn >> 2) & 3u);
	uint seed = 0x9e3779b9u + turn * 0x632be5abu;
	float within = float(ShadowHash((uint2(tiled) >> 2u) ^ uint2(seed * 5u, seed * 7u)) & 0xffffu) / 65536.0;
	float2 disk = ShadowDiskPoint(tiled, seed, within);
	float3 t;
	float3 b;
	ShadowBasis(normal, t, b);
	return normalize(disk.x * t + disk.y * b + sqrt(max(1.0 - dot(disk, disk), 0.0)) * normal);
}

// which pixel of each stride's square is traced this frame (ComputeGiNear, the filter's passes, GiNearUpsample): the
// first, but the final gather's (GiData::nearGather) another every frame, in an order that puts a frame's far from the
// last's (a Bayer matrix's, as the reflections' ReflectionOffset), so that every pixel has rays of its own within 4
// frames at a stride of 2 and 16 at 4. on a fixed grid a pixel between the traced ones only ever took its neighbours',
// and where those are other surfaces every time (a blind's slats a few pixels apart, the bathroom's of the glTF
// research set) what it took depended on where it lay among them: a moiré over the blind, fixed to the screen
// (frame: GiData::nearFrame, or the one before for the last frame's)
int2 GiNearOffset(GiData gi, uint frame)
{
	static const uint kOrder4[16] = { 0u, 10u, 2u, 8u, 5u, 15u, 7u, 13u, 1u, 11u, 3u, 9u, 4u, 14u, 6u, 12u };
	static const uint kOrder2[4] = { 0u, 3u, 1u, 2u };
	if (gi.nearGather == 0u || gi.nearTemporal == 0u)
		return int2(0, 0);
	if (gi.nearStride == 4u)
	{
		uint index = kOrder4[frame & 15u];
		return int2(index & 3u, index >> 2u);
	}
	if (gi.nearStride == 2u)
	{
		uint index = kOrder2[frame & 3u];
		return int2(index & 1u, index >> 1u);
	}
	return int2(0, 0);
}

int2 GiNearOffset(GiData gi)
{
	return GiNearOffset(gi, gi.nearFrame);
}

// a pixel's ray (see ComputeGiNear): rgb its radiance, a 0 where it met something nearer than a contact
// (GiData::nearContact), else how far the volume's lookup at the pixel is to be taken (GiLookupTrust), -1 where there is
// nothing to know (no surface, outside the clips, or the volume's lookup at its end saw no probe). the filter and the
// frames spread a as they do the light, over the pixels around on the same surface, so the shading hands over to the
// near field's light smoothly where the lookups fail (see GiNearIrradiance)
static const float4 kGiNearUnknown = float4(0.0, 0.0, 0.0, -1.0);

// whether the final gather's far light (its rays' that went past the near field's reach or met nothing, see GiNearTrace)
// is filtered apart (SHADER_TYPES_GI_NEAR_GATHER_FAR_APART, see GiNearFilter)
bool GiNearFarApart(GiData gi)
{
	return (gi.nearGather & SHADER_TYPES_GI_NEAR_GATHER_FAR_APART) != 0u && gi.nearReach > 0.0;
}

// whether the final gather accumulates its rays over frames before it filters them (SVGF's order: Schied et al.,
// "Spatiotemporal Variance-Guided Filtering", 2017), as it does but for the path traced reference: the rays' pass blends
// each traced pixel's ray into what the history holds of its surface (GiNearKeptLast), the filter's passes take that,
// each tap by the frames it holds, and GI Near Temporal keeps every pixel's history of the rays unfiltered
// (GiNearUpsampleBoth) and makes what the main pass shows of the filter's (kGiNearShownBlend), which goes into no
// history. the far light has a history of its own beside it (SHADER_TYPES_GI_NEAR_FAR_HISTORY_TEXTURE), so the near
// light keeps the narrow reach, contacts and corners. a history of the filtered light took each frame's filter into the
// frames after, and while the view moved the filter's reach, wide and guided by where the light had been, left fans of
// light in it that the frames after kept: across the floor of Sponza's corridor after a quick turn (the user's report,
// -6.6204,0.8144,-2.7297,7.307,264.730 to -8.0101,0.7000,-3.2974,6.656,213.383 over a handful of frames)
bool GiNearAccumulated(GiData gi)
{
	return (gi.nearGather & (SHADER_TYPES_GI_NEAR_GATHER_ON | SHADER_TYPES_GI_NEAR_GATHER_REFERENCE)) == SHADER_TYPES_GI_NEAR_GATHER_ON;
}

// the most frames a tap of the filter counts for
static const float kGiNearTapFrameCount = 32.0;
// the frames under which a pixel's history takes the traced pixels' around in place of its own
static const float kGiNearYoungFrameCount = 8.0;
// and the share of them any pixel's takes a frame, so that what a pixel's history holds apart from the traced pixels'
// around, which only its own rays correct (a frame in sixteen at a stride of 4), doesn't build up
static const float kGiNearSpreadShare = 1.0 / 16.0;
// the frames at which its filter's guide holds a pixel by twice kGiNearGuideStops (see GiNearFilter)
static const float kGiNearGuideYoungFrameCount = 16.0;
// what marks, in the alpha of a traced pixel's change, that its history held nothing
static const float kGiNearNoHistory = 4.0;
// the frames under which the filter takes a pixel's taps further off its plane and its normal, as many times as its
// history's frames are fewer (kGiNearRelaxScale at most): on fine relief few taps are of a pixel's facet, and for its
// first frames the few rays of those were what it showed, a bright speck on Sponza's lion's head where one of them had
// met the sunlit floor
static const float kGiNearRelaxFrameCount = 32.0;
static const float kGiNearRelaxScale = 4.0;

// the least a frame is blended into the history by (see ComputeGiNearTemporal)
float GiNearLeastBlend(GiData gi, ViewData view, float3 position, bool moves, float movedPixelCount)
{
	float least = gi.nearBlend;
	if (EmitterViewStill(view))
		least = min(max(gi.nearStillBlend, 1.0 / CloudShadowFrames(gAerialPerspectiveData[gPushConstants.frameIndex][0], position)), gi.nearBlend);
	if (moves)
		least = max(least, 1.0 / GiNearMovingFrameCount(gi, movedPixelCount));
	return least;
}

// what the last frame's histories hold of a traced pixel's surface, the near light's and the far light's (found as
// ComputeGiNearTemporal finds them), and how far the frame's ray is blended into them; false where they hold nothing
bool GiNearKeptLast(GiData gi, int2 pixel, float movedPixelCount, out float4 kept, out float4 keptFar, out float blend)
{
	kept = 0.0;
	keptFar = 0.0;
	blend = 1.0;
	ViewData view;
	ShadowSurface surface;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, surface))
		return false;
	float4 clip = mul(view.previousViewProjection, float4(surface.position, 1.0));
	if (!(gi.nearBlend < 1.0 && view.previousEyePosition.w > 0.0 && clip.w > 0.0))
		return false;
	float2 at = PixelHistoryAt(view, clip);
	bool moves = (gMainStencil.Load(int3(pixel, 0)) & 1u) != 0u;
	if (moves)
		at = float2(pixel) + gTextures[SHADER_TYPES_PREPASS_MOTION_TEXTURE].Load(int3(pixel, 0)).xy;
	uint lastFrame = (gi.nearFrame & 1u) ^ 1u;
	float expected = distance(surface.position, view.previousEyePosition.xyz);
	float weights;
	float held;
	float4 total = GiNearHistory(gTextures[SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE + lastFrame], gTextures[SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE + lastFrame],
		view, at, expected, GiNearHistoryTolerance(surface, view, expected, moves), surface.normal, moves ? 1.0 : 0.0, weights, held);
	if (weights <= 1e-3)
		return false;
	kept = total / weights;
	if (kept.a < 0.0)
		return false;
	{
		float farWeights;
		float farHeld;
		float4 farTotal = GiNearHistory(gTextures[SHADER_TYPES_GI_NEAR_FAR_HISTORY_TEXTURE + lastFrame], gTextures[SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE + lastFrame],
			view, at, expected, GiNearHistoryTolerance(surface, view, expected, moves), surface.normal, moves ? 1.0 : 0.0, farWeights, farHeld);
		if (farWeights <= 1e-3)
			return false;
		keptFar = farTotal / farWeights;
	}
	float least = GiNearLeastBlend(gi, view, surface.position, moves, movedPixelCount);
	blend = max(1.0 / min(max(held / weights, 0.02) + 1.0, 1.0 / least), least);
	return true;
}

// (uncovered: the last frame showed another surface where the pixel's was, GiNearUncovered. rayIndex: which of the
// pixel's rays of the frame, each another of the 16 directions of its 4x4 of traced pixels: what moves takes
// several, GiNearMovingRayCount. far: the final gather's ray is of its far light, see GiNearTrace)
float4 GiNearRay(int2 pixel, bool uncovered, uint rayIndex, out bool far)
{
	far = false;
	ViewData view;
	ShadowSurface surface;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, surface))
		return kGiNearUnknown;
	GiData gi = GiClip(0);
	// the final gather (GiData::nearGather): the same ray as far as there is anything to meet, whose light the shading
	// takes whole (see Shade), so nothing is asked of the volume's lookup at the pixel
	bool gather = gi.nearGather != 0u;
	if (gi.enabled == 0u || (gi.nearReach <= 0.0 && !gather) || !GiTracesBvh(gi))
		return kGiNearUnknown;
	float voxel = GiNearVoxelSize(surface.position);
	if (voxel <= 0.0)
		return kGiNearUnknown;
	// (a pixel's further rays as the frames 69, 138 and 207 on would turn its first: the 4x4's diagonal)
	float3 direction = GiNearDirection(pixel, surface.normal, (gi.nearTemporal != 0u ? gi.nearFrame : 0u) + rayIndex * 69u, max(gi.nearStride, 1u));
	// off the surface by a pixel and a half (more far from the eye), as the traced shadows' rays, against the depth's
	// and the BVH's rounding
	float bias = max(1.5 * surface.metersPerPixel, 1e-4 * distance(surface.position, view.eyePosition.xyz));
	// (the gather's: what its rays meet that no voxel can light takes its light from the screen, see GiScreen)
	GiScreen screen = GiScreenNone();
	if (gather)
	{
		screen.valid = (gi.nearGather & SHADER_TYPES_GI_NEAR_GATHER_SCREEN) != 0u;
		screen.view = view;
		screen.pixel = pixel;
		screen.position = surface.position;
		screen.normal = surface.normal;
		screen.metersPerPixel = surface.metersPerPixel;
		screen.turn = gi.nearFrame;
		// (none where there is no history, GiData::nearBlend 1, as after a reset, nor where the last frame showed another
		// surface there: what a moving thing uncovers took the light that had reached the thing, MovingInterior's wall the
		// bright sphere's as it left, a bright sliver behind it)
		if (gi.nearBlend < 1.0 && !uncovered)
		{
			float4 last = gTextures[SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE + ((gi.nearFrame & 1u) ^ 1u)].Load(int3(pixel, 0));
			// (what the last frame showed, where the history holds the rays unfiltered, GiNearAccumulated: a bright ray in it
			// lit what the pixel's next rays met nearby, which kept it bright, specks on Sponza's lion's head)
			if (GiNearAccumulated(gi))
				last = gTextures[SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE + ((gi.nearFrame & 1u) ^ 1u)].Load(int3(pixel, 0));
			screen.around = last.a > 0.0 ? last.rgb / last.a : float3(0.0);
		}
	}
	float4 ray = GiNearTrace<kGiHitThorough>(gi, surface.position, surface.normal, direction, bias, voxel, gather, screen, far);
	if (ray.a > 0.0 && !gather)
	{
		bool moving;
		GiSample lookup = GiSampleSurface(surface.position, surface.normal, normalize(view.eyePosition.xyz - surface.position), GiSeenNone(), false, moving);
		ray.a *= GiLookupTrust(lookup, moving);
	}
	return ray;
}

// a near field ray from a surface at position (its normal toward the side the ray goes) along direction, off it by bias,
// in the clips whose voxels are voxel big there: as GiNearRay's (the traced reflections' and refractions' hits trace
// them too, see TracedNearIrradiance). kTests: how the voxels its hits take light from are tested (GiHitVoxel's mask: the main
// pass's, GiNearRay). gather (the final gather's, GiData::nearGather): as far as there is anything to meet, and where there
// is nothing the environment along the ray, as the probes' and the cache's rays take it (prefiltered: a sharp sky's
// bright spots are a few rays'). screen (the gather's, GiScreen): where what a hit takes its light from when no voxel
// can give it its own (what no voxel stands for, what faces the pixel across a gap thinner than the voxels). far (the
// gather's, where its far light is apart: GiNearFarApart): the ray went past the near field's reach (GiData::nearReach
// voxels) or met nothing, so that the filter takes its light wider (see GiNearFilter)
static const float kGiGatherReach = 60000.0;
// how near, in the voxels at the pixel, a gather's hit takes its bounced light from the screen rather than its voxel
// (see GiNearTrace's close)
static const float kGiGatherCloseVoxelCount = 1.5;

// what the final gather's rays read of the screen, from the screen's own light rather than the voxels', so that it
// holds whatever their size: the last frame's composite (what the scene's surfaces sent the eye, linear and before
// exposure: SHADER_TYPES_GI_NEAR_GATHER_SCREEN where it holds it) and the light that reached the ray's own surface as its pixel
// gathered it the frame before (around: its history; none below 0). a hit that no voxel can light, where the screen
// shows it, sent what the composite holds there; where it doesn't (a desk's underside, a slot's wall), it is lit by
// what leaves the ray's own surface around the pixel, as far as it faces that surface (a desk's underside the floor
// under it, the sunlit patches beside it too), and by what reaches it for the rest (a slot's walls, which face each
// other, as the ceiling the slot is in is lit)
struct GiScreen
{
	bool valid;
	ViewData view;
	int2 pixel;
	float3 position;
	float3 normal;
	float metersPerPixel;
	uint turn; // the frame, for where around the pixel it looks (GiScreenAround)
	float3 around;
};

GiScreen GiScreenNone()
{
	GiScreen screen = (GiScreen)0;
	screen.valid = false;
	screen.around = float3(-1.0);
	return screen;
}

// what the last frame's composite holds where a pixel's point was then (its motion: the pre-pass's)
float3 GiScreenLast(GiScreen screen, int2 pixel)
{
	float2 last = float2(pixel) + gTextures[SHADER_TYPES_PREPASS_MOTION_TEXTURE].Load(int3(pixel, 0)).xy;
	int2 at = int2(clamp(last, screen.view.viewport.xy, screen.view.viewport.xy + screen.view.viewport.zw - 1.0));
	return gTextures[SHADER_TYPES_COMPOSITE_TEXTURE].Load(int3(at, 0)).rgb;
}

// whether the screen shows a point (of a surface of normal facing), and the light it sent the eye the last frame
bool GiScreenAt(GiScreen screen, float3 point, float3 facing, out float3 light)
{
	light = 0.0;
	if (!screen.valid)
		return false;
	float4 clip = mul(screen.view.viewProjection, float4(point, 1.0));
	if (clip.w <= 0.0)
		return false;
	float2 ndc = clip.xy / clip.w;
	if (any(abs(ndc) >= 1.0))
		return false;
	int2 pixel = int2(screen.view.viewport.xy + (ndc * 0.5 + 0.5) * screen.view.viewport.zw);
	ShadowSurface there;
	if (!ShadowSurfaceAt(pixel, screen.view, there))
		return false;
	// (the same surface: within a few pixels of its plane, facing about the same way)
	if (abs(dot(there.position - point, facing)) > 3.0 * there.metersPerPixel || dot(there.normal, facing) < 0.5)
		return false;
	light = GiScreenLast(screen, pixel);
	return true;
}

// the light that leaves the ray's own surface around its pixel, within reach (in the scene's units) of it: the last
// frame's composite at a few pixels of that surface (a disc turned by the frame), false where none is
bool GiScreenAround(GiScreen screen, float reach, out float3 light)
{
	light = 0.0;
	if (!screen.valid)
		return false;
	// (as far as a surface reach away sees most of it: within 60 degrees of facing, 1.7 times as far)
	float radius = clamp(1.7 * reach / screen.metersPerPixel, 1.0, 256.0);
	uint count = 0u;
	for (uint tapIt = 0u; tapIt < 4u; tapIt++)
	{
		float angle = (float(tapIt) + frac(float(screen.turn) * 0.618034)) * 1.5707963;
		float distance = radius * sqrt((float(tapIt) + 0.5) / 4.0);
		int2 pixel = screen.pixel + int2(round(float2(cos(angle), sin(angle)) * distance));
		if (any(float2(pixel) < screen.view.viewport.xy) || any(float2(pixel) >= screen.view.viewport.xy + screen.view.viewport.zw))
			continue;
		ShadowSurface there;
		if (!ShadowSurfaceAt(pixel, screen.view, there))
			continue;
		if (abs(dot(there.position - screen.position, screen.normal)) > max(0.1 * reach, 3.0 * screen.metersPerPixel) ||
			dot(there.normal, screen.normal) < 0.8)
			continue;
		light += GiScreenLast(screen, pixel);
		count++;
	}
	if (count == 0u)
		return false;
	light /= float(count);
	return true;
}

// what a hit that no voxel can light takes from the screen (see GiScreen): the composite where the screen shows it,
// else bounced, by its albedo, what leaves the ray's surface around the pixel as far as it faces it and what reaches
// that surface for the rest; the emission taken out (the emissive surfaces' light is the emitters' own, see
// GiNearTrace's return). false where the screen has none of these (then: nothing bounced)
bool GiScreenHit(GiScreen screen, BvhHit hit, float3 point, float3 albedo, float3 emission, out float3 radiance, out bool shown)
{
	radiance = 0.0;
	shown = false;
	float3 light;
	if (GiScreenAt(screen, point, hit.normal, light))
	{
		radiance = max(light - emission, 0.0);
		shown = true;
		return true;
	}
	float faces = saturate(-dot(hit.normal, screen.normal));
	float3 leaving;
	bool left = faces > 0.0 && GiScreenAround(screen, hit.t, leaving);
	if (!left && screen.around.x < 0.0)
		return false;
	float3 reaching = max(screen.around, 0.0);
	radiance = albedo * (left ? lerp(reaching, leaving, faces) : reaching);
	return true;
}

float4 GiNearTrace<let kTests : int>(
	GiData gi, float3 position, float3 normal, float3 direction, float bias, float voxel, bool gather, GiScreen screen, out bool far)
{
	float reach = gather ? kGiGatherReach : gi.nearReach * voxel;
	float3 origin = position + normal * bias;
	BvhHit hit = GiTraceTriangles(gi, origin, direction, reach, false, true, false);
	far = gather && GiNearFarApart(gi) && (!BvhHitSomething(hit) || hit.t >= gi.nearReach * voxel);
	if (BvhHitSomething(hit))
	{
		// (the gather's: 1 where what the ray met is known, 0 where it isn't, see below)
		float clear = gather || hit.t >= gi.nearContact * voxel ? 1.0 : 0.0;
		// a single sided surface seen from behind: the ray is inside what it bounds, where no light is. the gather's: not
		// known, as the surface cache's rays leave such a hit out (GiCacheUpdate)
		if (!hit.frontFace && (hit.flags & SHADER_TYPES_BVH_TRIANGLE_FLAG_DOUBLE_SIDED) == 0u)
			return float4(0.0, 0.0, 0.0, gather ? 0.0 : clear);
		if (gi.nearShow == 4u)
			return float4(0.0, 0.0, 0.0, clear);
		// the radiance of what it met, the voxels' there (see GiHitLitAt). within a voxel and a half of the pixel's
		// tangent plane, the voxels at the hit are the pixel's surface's too (a contact, a corner), holding whichever's
		// light won them (the floor's, lit, under a sphere resting on it): read a voxel and a half off the plane instead,
		// along the hit's surface (the pixel's normal in its tangent plane), as far as it takes to get there (the reads
		// half a voxel and a voxel along the hit's normal then stay half a voxel off the plane at least). a surface facing
		// the pixel's that doesn't get there within 3 voxels that way (a sphere's underside near the floor it rests on) is
		// in a gap thinner than the voxels, which hold neither side's light there, and which little light reaches: none.
		// moved a voxel and a half whatever the slope, as it was, the reads under CornellBox's spheres crossed the floor
		// into its underside's voxels, lit by the gap between it and the box under it, a bright crescent around each
		// sphere's contact; and reading the floor's own voxel there instead, the sun's patch beside a sphere lit its
		// contact
		float3 point = origin + direction * hit.t;
		float needed = max(1.5 * voxel - dot(point - position, normal), 0.0);
		// (the gather's rays, whose light is all of the pixel's: what faces it across such a gap reflects what the lights
		// and the emitters give it at the hit itself, GiHitLitAt's bounce off, and none of what its voxel holds bounced.
		// with none at all, the slats of the bathroom's blind in the glTF research set, a few centimetres apart before an
		// emissive panel, were lit by the few rays that pass between them into the room: grey where the reference has them
		// white, the scene 0.21 stops under its reference for the lookups' 0.07; and with the hit's voxel read as any
		// other's, the gaps between the vanity's drawers lit up)
		bool gap = false;
		if (needed > 0.0)
		{
			float3 along = normal - hit.normal * dot(normal, hit.normal);
			float alongLength = length(along);
			float move = alongLength > 1e-3 ? needed / alongLength : 3.0 * voxel + 1.0;
			if (move > 3.0 * voxel)
			{
				if (dot(hit.normal, normal) < 0.0)
				{
					if (!gather)
						return float4(0.0, 0.0, 0.0, clear);
					gap = true;
				}
				move = 3.0 * voxel;
			}
			if (alongLength > 1e-3 && !gap)
				point += along * (move / alongLength);
		}
		// the light it reflects alone (GiHitLitAt): an emitter's is the volume's, which averages it over its probes'
		// rays and frames. a small one met by one ray in four pixels is a firefly: Bistro's lantern bulbs, a few
		// centimetres of 3.5, speckled the walls around them white, where they give a hundredth of the daylight
		// and its lights' light taken at the point itself, by a shadow ray from it (GiHitLitAt, as the surface cache's rays'
		// hits): a voxel's own takes it from a voxel out along its open side, which the sun coming down through
		// MovingInterior's window lit higher up the walls than their sunlit band reaches (by about a fifth of the room's
		// height), and the rays from either wall by the corner, meeting the other at once, read those voxels: a bright
		// line up the corner over the band, 30 of 255 above the walls beside it (the user's report, 2026-11-20)
		uint seed = (asuint(direction.x) * 0x9E3779B1u) ^ (asuint(direction.y) * 0x85EBCA6Bu) ^ (asuint(direction.z) * 0xC2B2AE35u);
		seed ^= seed >> 15;
		seed *= 0x2C1B3C6Du;
		seed ^= seed >> 12;
		float3 emission;
		// (the voxel read at the point moved off the corner, the shadow ray from the hit: from the moved point, which along
		// a surface sloping into the corner can pass the other surface, the rays by the ceiling's edges of MovingInterior's
		// room saw the sun from behind the wall, white speckles a few voxels apart along the edge that never settled, the
		// user's report, 2026-11-21)
		// (the gather's hits nearer than a voxel and a half, kGiGatherCloseVoxelCount: the voxel standing for such a hit
		// covers space the ray crossed, or the other side of something smaller than it, and holds that light: the inside
		// of the box behind the open hatch in the beam of the glTF research set's classroom, about a voxel big, took the
		// room's light from the voxels of its walls, bright where the reference has it dark, the user's report,
		// 2026-11-28. its bounced light comes from the screen instead, as a gap's, beside the lights' light at the hit)
		bool close = gather && hit.t < kGiGatherCloseVoxelCount * voxel;
		float3 lit = GiHitLitAt<kTests>(gi, point, origin + direction * hit.t, hit, origin, float(seed & 0xFFFFFFu) / 16777216.0, emission, false, true, !(gap || close));
		// (and across a gap, or close, from the screen, GiScreen: what the composite holds there whole, where it shows the
		// hit, else what is bounced beside the lights' light)
		if ((gap || close) && GiHitKnown(lit) && gather)
		{
			float3 fromScreen;
			bool shown;
			if (GiScreenHit(screen, hit, origin + direction * hit.t, GiHitAlbedo(hit), emission, fromScreen, shown))
				lit = shown ? fromScreen + emission : lit + fromScreen;
		}
		// (what it met has no voxel to stand for it, kGiHitUnknown: nothing known of the pixel by this ray)
		// (the gather's rays keep count of them: no light, and none known, so that what the filter and the frames make of
		// the pixel's rays is their light with the share of them that is known beside it, which the shading divides by, and
		// where few are known takes the volume's lookup instead, see Shade. left out, as the near field's, what a thing
		// thinner than the voxels reflects onto itself went missing without a trace: the slats of the bathroom's blind,
		// whose rays mostly meet the next slat, were lit by the few that pass between them into the room alone)
		// the gather's, since: what no voxel stands for (the thin metal of the classroom's ceiling lamps in the glTF research
		// set, the walls of the slots between its ceiling panels) takes its light from the screen (GiScreen): what the last
		// frame's composite holds there, where the screen shows it, else, by its own albedo (GiHitAlbedo, as the voxelizer
		// takes a triangle's), what the lights give it at the hit and what is bounced from the screen, as a gap's facing
		// surface does: it is known. not known, a pixel most of whose rays met such things (a lamp's reflector, a
		// seam) took the volume's lookup at the pixel by as much, which has no sides while the gather is on (GI Sides
		// doesn't run), and took the light of what the point doesn't see: a bright patch on the beam under a lamp where the
		// reference has none, the user's report, 2026-11-28; and where the rest were few, their light alone, divided by
		// their share, made the seams bright. with the lights' light alone, every interior of the research set lost light
		// (classroom 0.07 stops, the bathroom 0.03), so many of their rays meet such things (chairs', desks' and lamps'
		// metal), and the beam under the lamp came out dark; the volume's lookup at the hit, for the bounced light, read the
		// room's voxels from inside a seam too, and lit them again; and the light reaching the ray's own surface alone (no
		// screen) left the floor under the classroom's desks darker, which the sunlit floor beside lights
		if (!GiHitKnown(lit) && gather)
		{
			float3 hitAt = origin + direction * hit.t;
			float3 albedo = GiHitAlbedo(hit);
			float3 fromScreen;
			bool shown;
			bool bounced = GiScreenHit(screen, hit, hitAt, albedo, GiHitEmission(hit), fromScreen, shown);
			if (shown)
				return float4(fromScreen, 1.0);
			float3 irradiance = GiHitIrradiance(gi, hitAt, hit.normal, float(seed & 0xFFFFFFu) / 16777216.0, max(dot(origin - hitAt, hit.normal), 0.0));
			return float4(albedo * irradiance / 3.14159265 + (bounced ? fromScreen : float3(0.0)), 1.0);
		}
		if (!GiHitKnown(lit))
			return gather ? float4(0.0, 0.0, 0.0, 0.0) : kGiNearUnknown;
		return float4(max(lit - emission, 0.0), clear);
	}
	if (gi.nearShow == 3u)
		return float4(0.0, 0.0, 0.0, 1.0);
	if (hit.capped)
		return float4(0.0, 0.0, 0.0, 0.0); // in something its traversal couldn't get through
	if (gather)
		return float4(EnvironmentRadianceSeenFrom(gEnvironment[0], direction, origin.y), 1.0);
	// nothing near: the light the volume holds along the ray where it ends (the irradiance over pi of a surface facing
	// back along it, see GiEvaluate), the environment's outside every clip
	GiSample end = GiSampleAt(origin + direction * reach, direction, float3(0.0), GiSeenNone());
	if (end.valid)
		return float4(GiEvaluate(end, direction), 1.0);
	if (end.inside)
		return kGiNearUnknown;
	return float4(EnvironmentIrradiance(gEnvironment[0], direction), 1.0);
}

float4 GiNearTrace<let kTests : int>(
	GiData gi, float3 position, float3 normal, float3 direction, float bias, float voxel, bool gather, GiScreen screen)
{
	bool far;
	return GiNearTrace<kTests>(gi, position, normal, direction, bias, voxel, gather, screen, far);
}

// the surface cache's blocks the frame's pixels' lookups will read, stamped before the indirect lighting's resolve (GI
// Seen, at every pixel of the pre-pass's depth: GiMarkSeen), so that the filter runs in a block the frame it is first
// read. the stamps were the main pass's alone, of the frame before: a block read for the first time (the finest clip's
// voxels the camera walks into, what a turn brings into view) showed its entries unfiltered for a frame, each voxel
// its own few samples' mean. walking towards MovingInterior's corner, the wall ahead was specked with bright voxels for
// a frame as the finest clip's lookups reached it (the user's report, 2026-11-18: "unwanted bright artifacts are
// popping up sharply during a few frames"). what the late pre-pass draws (what the frame before hid) is the main pass's
// to stamp still
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiSeen(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	int2 pixel = int2(dispatchThreadId.xy);
	ViewData view;
	ShadowSurface surface;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, surface))
		return;
	GiMarkSeen(surface.position, surface.normal, normalize(view.eyePosition.xyz - surface.position), true);
}

// how far from where the last frame's eye saw a point a pixel of the frames' history may have seen its own and be the
// point's (see ComputeGiNearTemporal): a fifth of a percent of the distance expected and the depth two pixels make along
// the surface, and for what moves half the distance more
float GiNearHistoryTolerance(ShadowSurface surface, ViewData view, float expected, bool moves)
{
	float slant = abs(dot(surface.normal, normalize(view.eyePosition.xyz - surface.position)));
	float tolerance = 0.002 * expected + 2.0 * surface.metersPerPixel * sqrt(max(1.0 - slant * slant, 0.0)) / max(slant, 0.05);
	return moves ? tolerance + 0.5 * expected : tolerance;
}

// whether the last frame showed another surface where a traced pixel's was, by what GiNearGuideLast gave for it: in that
// frame's view, and its history holding nothing of the surface (what a moving thing uncovers, or the view's own motion)
bool GiNearUncovered(float2 last)
{
	return last.y == 1.0;
}

// what the last frame holds for a traced pixel of the final gather's filter (see GiNearFilter). x: the last frames'
// guide (-1 where the last frame left none, GiNearGuideKnown), bilinear over that frame's traced pixels around where the
// pixel's surface showed then (what moves by the pre-pass's motion: as the frames' history is found, see
// ComputeGiNearTemporal). y: 0 where it was out of that frame's view, else 1 and the frames the history held of its
// surface there (none where that frame showed something else), by which the filter reaches (GiNearReach). read where
// the pixel is now, the guide was a frame's motion off its surface while the view
// moved, 20 pixels in a turn of 25 degrees over 40 frames at 2560x1440, and held the filter to where the light's edges
// had been. bilinear: a still view's pixel lies midway between that frame's traced pixels (another of each stride's
// square, GiNearOffset), and the nearest one was the one to the same side every frame, which walked the guide's mean
// over the frames (kGiNearGuideBlend) across the picture, a few pixels behind the light's edges. what was out of that
// frame's view takes the guide at its edge nearest: with none, the strip a turn brings into view was filtered without
// a guide beside pixels filtered with one, the light under a curtain's hem spread over the one and not the other, and
// the step between them was taken for the light's own (GiNearEdgeChange), a bright patch at the screen's edge that the
// still frames kept. what showed there is checked against the pixel's surface only as far as the history held it at
// all: the guide is the light over the filter's reach around it
// movedPixelCount: how far what moves there moved over the frame by its own motion, in pixels (from where the view's
// motion alone would have shown its point to where the pre-pass's says it showed), 0 for what is still
float2 GiNearGuideLast(GiData gi, int2 pixel, out float movedPixelCount)
{
	movedPixelCount = 0.0;
	ViewData view;
	ShadowSurface surface;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, surface))
		return float2(-1.0, 0.0);
	float4 clip = mul(view.previousViewProjection, float4(surface.position, 1.0));
	if (!(view.previousEyePosition.w > 0.0 && clip.w > 0.0))
		return float2(-1.0, 0.0);
	float2 at = PixelHistoryAt(view, clip);
	bool moves = (gMainStencil.Load(int3(pixel, 0)) & 1u) != 0u;
	if (moves)
	{
		float2 was = float2(pixel) + gTextures[SHADER_TYPES_PREPASS_MOTION_TEXTURE].Load(int3(pixel, 0)).xy;
		movedPixelCount = length(was - at);
		at = was;
	}
	// (the frames the history held of the surface there, found as ComputeGiNearTemporal finds its history, GiNearHistory:
	// by the nearest pixel alone, a pixel along a silhouette, another surface's with every frame's jitter, held none
	// every other frame, and the line a curtain's hem draws on the floor lost its guide and spread again.
	// where the frames keep no history, GiData::nearBlend 1, as many as never narrow the reach: the view's alone do)
	bool history = gi.nearBlend < 1.0;
	float frames = history ? 0.0 : 1e4;
	if (history)
	{
		uint lastFrame = (gi.nearFrame & 1u) ^ 1u;
		float expected = distance(surface.position, view.previousEyePosition.xyz);
		float weights;
		float held;
		GiNearHistory(gTextures[SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE + lastFrame], gTextures[SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE + lastFrame],
			view, at, expected, GiNearHistoryTolerance(surface, view, expected, moves), surface.normal, moves ? 1.0 : 0.0, weights, held);
		if (weights > 1e-3)
			frames = held / weights;
	}
	// (in that frame's traced pixels: cell, the stride's square)
	int stride = int(max(gi.nearStride, 1u));
	int2 first = GiNearOffset(gi, gi.nearFrame - 1u);
	float2 low = ceil((view.viewport.xy - float2(first)) / float(stride));
	float2 high = floor((view.viewport.xy + view.viewport.zw - 1.0 - float2(first)) / float(stride));
	float2 cell = (at - float2(first)) / float(stride);
	bool showed = all(cell >= low - 0.5) && all(cell <= high + 0.5);
	float held = showed ? 1.0 + frames : 0.0;
	// (no guide where that frame showed something else there, what a moving thing uncovers: the guide there is of the
	// light around what covered it, and the taps beside the pixel that share it, the strip uncovered this frame, were
	// the only ones it let weigh)
	if (!GiNearGuideKnown(gi) || GiNearUncovered(float2(-1.0, held)))
		return float2(-1.0, held);
	cell = clamp(cell, low, high);
	int2 base = int2(floor(cell));
	float2 within = cell - float2(base);
	Texture2D guide = gTextures[SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE];
	float total = 0.0;
	float weights = 0.0;
	for (int cornerIt = 0; cornerIt < 4; cornerIt++)
	{
		int2 corner = int2(cornerIt & 1, cornerIt >> 1);
		float w = (corner.x != 0 ? within.x : 1.0 - within.x) * (corner.y != 0 ? within.y : 1.0 - within.y);
		float there = guide.Load(int3(min(base + corner, int2(high)) * stride + first, 0)).r;
		if (w > 0.0 && there >= 0.0)
		{
			total += w * there;
			weights += w;
		}
	}
	return float2(weights > 0.0 ? total / weights : -1.0, held);
}

// the rays of every stride-th pixel each way (GiData::nearStride: a thread each), a quarter of the pixels at 2, a
// sixteenth at 4, which the filter gathers over its reach (Bistro's street took 3.4 ms with a ray a pixel). the final
// gather's light from past the near field's reach apart (SHADER_TYPES_GI_NEAR_FAR_RAW_TEXTURE), the ray counted known
// beside the nearer light still, and the last frame's guide for its filter where one is kept (GiNearGuideLast)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiNear(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	RWTexture2D raw = gRWTextures[SHADER_TYPES_GI_NEAR_RAW_RW_TEXTURE];
	uint2 extent;
	raw.GetDimensions(extent.x, extent.y);
	GiData gi = GiClip(0);
	int2 pixel = int2(dispatchThreadId.xy) * int(max(gi.nearStride, 1u)) + GiNearOffset(gi);
	if (any(pixel >= int2(extent)))
		return;
	float movedPixelCount = 0.0;
	float2 last = gi.nearGather != 0u ? GiNearGuideLast(gi, pixel, movedPixelCount) : float2(-1.0, 0.0);
	// (what moves: as many rays as make up for the frames its history can't hold, GiNearMovingRayCount, their mean
	// the pixel's; and how many it wanted counted, for the frames after to keep them within their share, see
	// GiData::nearMovingRayCount)
	uint rayCount = 1u;
	if (movedPixelCount > 0.0 && gi.nearTemporal != 0u && gi.nearBlend < 1.0)
	{
		uint wanted = GiNearMovingRayCount(movedPixelCount, SHADER_TYPES_GI_NEAR_MOVING_RAY_COUNT);
		for (uint wantedIt = 2u; wantedIt <= wanted; wantedIt++)
			InterlockedAdd(gGiStatistics[gPushConstants.frameIndex][SHADER_TYPES_GI_STATISTIC_NEAR_MOVING_RAYS + wantedIt - 2u], 1u);
		rayCount = min(wanted, max(gi.nearMovingRayCount, 1u));
	}
	float4 nearTotal = 0.0;
	float4 farTotal = 0.0;
	bool known = true;
	[loop]
	for (uint rayIt = 0u; rayIt < rayCount; rayIt++)
	{
		bool far;
		float4 ray = GiNearRay(pixel, GiNearUncovered(last), rayIt, far);
		if (ray.a < 0.0)
		{
			known = false;
			break;
		}
		nearTotal += far ? float4(0.0, 0.0, 0.0, ray.a) : ray;
		farTotal += far ? ray : float4(0.0, 0.0, 0.0, 0.0);
	}
	// (the rays blended into the histories first, GiNearAccumulated: the raw images hold what they make, and the change
	// images how the rays changed what the histories held, or the rays where they held nothing)
	if (GiNearAccumulated(gi) && known)
	{
		float4 value = nearTotal / float(rayCount);
		float4 valueFar = farTotal / float(rayCount);
		float4 kept;
		float4 keptFar;
		float blend;
		bool has = GiNearKeptLast(gi, pixel, movedPixelCount, kept, keptFar, blend);
		float4 change = has ? value - kept : float4(value.rgb, value.a + kGiNearNoHistory);
		raw[pixel] = has ? kept + blend * (value - kept) : value;
		gRWTextures[SHADER_TYPES_GI_NEAR_CHANGE_RW_TEXTURE][pixel] = change;
		gRWTextures[SHADER_TYPES_GI_NEAR_FAR_CHANGE_RW_TEXTURE][pixel] = has ? valueFar - keptFar : float4(valueFar.rgb, valueFar.a + kGiNearNoHistory);
		gRWTextures[SHADER_TYPES_GI_NEAR_FAR_RAW_RW_TEXTURE][pixel] = has ? keptFar + blend * (valueFar - keptFar) : valueFar;
		gRWTextures[SHADER_TYPES_GI_NEAR_GUIDE_LAST_RW_TEXTURE][pixel] = float4(last, 0.0, 0.0);
		return;
	}
	raw[pixel] = known ? nearTotal / float(rayCount) : kGiNearUnknown;
	gRWTextures[SHADER_TYPES_GI_NEAR_FAR_RAW_RW_TEXTURE][pixel] = known ? farTotal / float(rayCount) : kGiNearUnknown;
	if (gi.nearGather != 0u)
		gRWTextures[SHADER_TYPES_GI_NEAR_GUIDE_LAST_RW_TEXTURE][pixel] = float4(last, 0.0, 0.0);
}

// the path traced reference (SHADER_TYPES_DEBUG_VIEW_GI_PATH_REFERENCE; GiData::nearGather's
// SHADER_TYPES_GI_NEAR_GATHER_REFERENCE): the indirect light a white surface at the pixel reflects, by a path from the
// pixel's own surface through the triangles, kGiPathFrameSampleCount of them a frame. each of a path's rays is cosine
// distributed about the surface it leaves; what it meets adds its emission and the lights' light it reflects
// (GiHitIrradiance: one light, with a shadow ray from the hit, a 32nd of its bias off it), by the path's albedos so far
// (GiHitAlbedo: what the surface reflects of a hemisphere's light, its specular with it, as diffuse); what meets nothing
// adds the environment's radiance there, as sharp as it is and without the sun's and the moon's disks, which are lights
// (EnvironmentRadianceWithoutLights), through the fog toward the sky (FogToSky). nothing of the voxels, the probes,
// the surface cache or the screen is read, and nothing is filtered: the surface reference (GiPixelReference) starts its
// rays two voxels off the surface and takes the voxels' light where they meet something, which judges the probes and
// not what the final gather adds within those two voxels (beside MovingInterior's box its rays started inside the box,
// black, and single voxels' light showed as blocks). every bounce to kGiPathSureBounceCount, then each by the chance of
// what the path still carries (its throughput's most, at least a twentieth; the rest scaled up by it), to
// kGiPathBounceCount at most. the emitters where they are lights (EmittersLight) by a sample of them at what a ray meets
// (GiPathEmitters), and none of their emission where a ray meets them: at the path's first hit that is the pixel's
// direct light, the emitters' own pass's, and after it what the sample before took (by meeting them alone, the glTF
// research set's cornell box, whose light one ray in seventy finds, held a tenth of its light as grain after 8192
// paths a pixel); where they are no lights, their emission where a ray meets them, the first too (as the final
// gather's rays take it), from a single sided triangle's front alone, as the emitters emit (the box's light, a sheet
// below the ceiling, lit the ceiling from its back, and the walls by it: 1.23 to 1.54 times Cycles' diffuse indirect
// pass on the back and side walls and the floor). known limits: the triangles' own normals (flat), a single sided
// triangle's back lit as its front, nothing through glass, no fog between surfaces
static const uint kGiPathBounceCount = 16u;
static const uint kGiPathSureBounceCount = 3u;
// the paths a pixel takes a frame, their mean its sample
static const uint kGiPathFrameSampleCount = 8u;
// the most frames a still view's mean of them counts (see ComputeGiNearTemporal)
static const float kGiNearReferenceFrameCount = 65536.0;
// the emitters' points a path's sample of them is resampled from
static const uint kGiPathEmitterCandidateCount = 8u;

// the emitters' irradiance at a point a path's ray met (normal: toward the ray's side): GiHitEmitters' sample, a point
// of one of their triangles resampled from kGiPathEmitterCandidateCount candidates and shadowed by a ray from the point,
// with the point's own random numbers, and its distance as it is: the candidates' target takes an emitter no nearer
// than a voxel (EmitterGeometry's nearest), which weighs them alone, and what the chosen one gives is not held to it
float3 GiPathEmitters(GiData gi, float3 position, float3 normal, inout EmitterRandom random)
{
	float voxel = gi.volumeOrigin.w;
	EmitterReservoir reservoir = EmitterCandidates(position, normal, kGiPathEmitterCandidateCount, voxel * voxel, random);
	if (reservoir.triangle == ~0u)
		return 0.0;
	EmitterPoint point = EmitterPointAt(reservoir.triangle, reservoir.barycentrics);
	float3 toPoint;
	float distance;
	float geometry = EmitterGeometry(position, normal, point, 1e-12, toPoint, distance);
	float bias = gi.cacheAnchorBias / 32.0;
	if (geometry <= 0.0 || distance <= bias)
		return 0.0;
	return point.emission * (geometry * reservoir.weight) * GiVisibility(gi, position + normal * bias, toPoint, distance * 0.999 - bias, true);
}

float4 GiNearPath(int2 pixel)
{
	ViewData view;
	ShadowSurface surface;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, surface))
		return kGiNearUnknown;
	GiData gi = GiClip(0);
	if (gi.enabled == 0u || !GiTracesBvh(gi))
		return kGiNearUnknown;
	EmitterRandom random = EmitterRandomAt(uint2(pixel), gi.nearFrame);
	EnvironmentData environment = gEnvironment[0];
	bool emittersLight = EmittersLight();
	float3 first = surface.position + surface.normal * max(1.5 * surface.metersPerPixel, 1e-4 * distance(surface.position, view.eyePosition.xyz));
	float3 radiance = 0.0;
	[loop]
	for (uint sampleIt = 0u; sampleIt < kGiPathFrameSampleCount; sampleIt++)
	{
		float3 normal = surface.normal;
		float3 origin = first;
		float3 throughput = 1.0;
		float3 path = 0.0;
		[loop]
		for (uint bounceIt = 0u; bounceIt < kGiPathBounceCount; bounceIt++)
		{
			float3 tangent;
			float3 bitangent;
			ShadowBasis(normal, tangent, bitangent);
			float u = random.Next();
			float phi = 6.28318531 * random.Next();
			float radius = sqrt(u);
			float3 direction = normalize(tangent * (radius * cos(phi)) + bitangent * (radius * sin(phi)) + normal * sqrt(max(1.0 - u, 0.0)));
			BvhHit hit = GiTraceTriangles(gi, origin, direction, kGiGatherReach, false, true, false);
			if (!BvhHitSomething(hit))
			{
				// (the environment through the fog near the ground toward the sky, as a traced reflection's miss takes it;
				// none for a capped ray, which was in something its traversal couldn't get through)
				if (!hit.capped)
					path += throughput * EnvironmentRadianceSeenFrom(environment, direction, origin.y);
				break;
			}
			float3 at = origin + direction * hit.t;
			float3 albedo = GiHitAlbedo(hit);
			float3 irradiance = GiHitIrradiance(gi, at, hit.normal, random.Next(), 0.0);
			if (emittersLight)
				irradiance += GiPathEmitters(gi, at, hit.normal, random);
			else if (hit.frontFace || (hit.flags & SHADER_TYPES_BVH_TRIANGLE_FLAG_DOUBLE_SIDED) != 0u)
				path += throughput * GiHitEmission(hit);
			path += throughput * albedo * irradiance / 3.14159265;
			throughput *= albedo;
			if (bounceIt + 1u >= kGiPathSureBounceCount)
			{
				float survive = clamp(max(throughput.r, max(throughput.g, throughput.b)), 0.05, 1.0);
				if (random.Next() >= survive)
					break;
				throughput /= survive;
			}
			normal = hit.normal;
			origin = at + normal * max(1e-4 * hit.t, 1e-4);
		}
		radiance += path;
	}
	return float4(radiance / float(kGiPathFrameSampleCount), 1.0);
}

// the path traced reference's sample at every pixel (see GiNearPath), in GI Near's place while its view shows: the
// filter then passes it on as it is (GiNearReach: none), and GI Near Temporal keeps its mean over the frames the view
// holds still
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiNearReference(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	RWTexture2D raw = gRWTextures[SHADER_TYPES_GI_NEAR_RAW_RW_TEXTURE];
	uint2 extent;
	raw.GetDimensions(extent.x, extent.y);
	int2 pixel = int2(dispatchThreadId.xy);
	if (any(pixel >= int2(extent)))
		return;
	raw[pixel] = GiNearPath(pixel);
}

// the lookups' sides at every pixel of the pre-pass's depth (see GiSidesMask), for the main pass's opaque fragments'
// lookups (GiSidesHidden): rays only where a voxel around the pixel's point is marked apart, and only for the masks the
// last frame doesn't hold. a mask is a sight ray to each of a lookup's voxels, of geometry that doesn't move, and made at
// every pixel every frame they were 1.7 to 7.2 million rays a frame in the glTF research set's scenes at 2560x1440
// balanced, 7 to 62 times the probes' (a thread group paid for about a third more: little to gain by keeping its
// threads busy). so a pixel takes the masks its point had the last frame (SHADER_TYPES_GI_SIDES_HISTORY_TEXTURE: found
// through the view's last view projection, on the same surface by its distance and normal, of the same voxels by
// GiSidesKey), which most have: the bathroom's 7.2 million rays a frame came to 0.5 million, the pass's 6.7 ms to 2.2,
// classroom's 8.0 to 1.9. see the tiles' turns below for what keeps them fresh
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiSides(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	GiData gi = GiClip(0);
	uint current = gi.sidesFrame & 1u;
	RWTexture2D sides = gRWTextures[SHADER_TYPES_GI_SIDES_RW_TEXTURE];
	RWTexture2D history = gRWTextures[SHADER_TYPES_GI_SIDES_HISTORY_RW_TEXTURE + current];
	uint2 extent;
	sides.GetDimensions(extent.x, extent.y);
	int2 pixel = int2(dispatchThreadId.xy);
	float4 kept = float4(0.0, 0.0, -1.0, 0.0);
	if (all(pixel < int2(extent)))
	{
		ViewData view;
		ShadowSurface surface;
		if (ViewAt(pixel, view) && ShadowSurfaceAt(pixel, view, surface))
		{
			uint clips[2];
			GiSidesClips(surface.position, surface.normal, clips);
			uint masks[2] = {0u, 0u};
			uint keys[2] = {0u, 0u};
			bool found[2] = {clips[0] == ~0u, clips[1] == ~0u};
			for (uint keyIt = 0; keyIt < 2u; keyIt++)
			{
				if (found[keyIt])
					continue;
				GiClipView clip = GiClipViewAt(clips[keyIt]);
				keys[keyIt] = GiSidesKey(clip, int3(floor(GiSidesTap(clip, surface.position, surface.normal))));
			}
			float3 toEye = view.eyePosition.xyz - surface.position;
			// (a tile of 8 by 8 pixels makes its masks again every sidesKeepFrameCount-th frame whatever it holds, a
			// diagonal of tiles a frame: what a mask goes by changes as the cache settles, the voxels' marks and where
			// their light is gathered, and a thread group traces as one)
			uint2 tile = uint2(pixel) >> 3u;
			bool keep = gi.sidesKeepFrameCount != 0u && (tile.x + tile.y * 3u + gi.sidesFrame) % gi.sidesKeepFrameCount != 0u;
			float4 was = mul(view.previousViewProjection, float4(surface.position, 1.0));
			if (keep && view.previousEyePosition.w > 0.0 && was.w > 0.0)
			{
				// (the last frame's pixels around where the point was then, the nearest first: one whose surface is the
				// point's, as the near field's history tells, ComputeGiNearTemporal, holds its masks, and where the point
				// is by a voxel's face the pixel beside it does)
				float2 at = PixelHistoryAt(view, was);
				float expected = distance(surface.position, view.previousEyePosition.xyz);
				float slant = abs(dot(surface.normal, normalize(toEye)));
				float tolerance = 0.002 * expected + 2.0 * surface.metersPerPixel * sqrt(max(1.0 - slant * slant, 0.0)) / max(slant, 0.05);
				Texture2D last = gTextures[SHADER_TYPES_GI_SIDES_HISTORY_TEXTURE + (current ^ 1u)];
				int2 nearest = int2(floor(at + 0.5));
				static const int2 kTaps[9] = {int2(0, 0), int2(1, 0), int2(-1, 0), int2(0, 1), int2(0, -1), int2(1, 1), int2(-1, 1), int2(1, -1), int2(-1, -1)};
				for (uint tapIt = 0; tapIt < 9u && !(found[0] && found[1]); tapIt++)
				{
					int2 tap = nearest + kTaps[tapIt];
					if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
						continue;
					float4 then = last.Load(int3(tap, 0));
					if (then.b < 0.0 || abs(then.b - expected) > tolerance || dot(EmitterUnpackNormal(then.a), surface.normal) < 0.9)
						continue;
					uint old[2] = {asuint(then.r), asuint(then.g)};
					for (uint slotIt = 0; slotIt < 2u; slotIt++)
						for (uint oldIt = 0; oldIt < 2u; oldIt++)
							if (!found[slotIt] && (old[oldIt] & kGiSidesKeyMask) == keys[slotIt])
							{
								masks[slotIt] = old[oldIt];
								found[slotIt] = true;
							}
				}
			}
			for (uint slotIt = 0; slotIt < 2u; slotIt++)
			{
				if (found[slotIt])
					continue;
				masks[slotIt] = (GiSidesMaskFacing(GiClipViewAt(clips[slotIt]), surface.position, surface.normal) & ~(0x3Fu << kGiSidesKeyShift)) | keys[slotIt];
			}
			kept = float4(asfloat(masks[0]), asfloat(masks[1]), length(toEye), EmitterPackNormal(surface.normal));
		}
		sides[pixel] = float4(kept.rg, 0.0, 0.0);
		history[pixel] = kept;
	}
}

// how far the near field's filter reaches each way, in pixels
static const int kGiNearFilterReach = 16;
// and with the final gather while the view moves: what comes into view, and what the history holds of the frames while
// it moves (no more than SPEEDO_GI_NEAR_HISTORY_FRAME_COUNT), was cloudy with the sparse rays' noise over the reach, the
// dark ceilings most (the user's pose in the classroom, -0.3639,1.3453,-1.0646,-17.746,39.820, turning). a mean as wide
// at every pixel, per pixel rather than at the traced pixels, took GI Near Temporal from 1.6 ms to 3.6 there while turning
// (2560x1440 balanced, software BVHs)
static const int kGiNearFilterMovingReach = 48;
// and how many frames' worth of history it narrows back from that by once the view stops (see GiNearReach)
static const float kGiNearFilterSettleFrameCount = 8.0;
// how many times wider the final gather's far light is filtered than the rest (see GiNearFilter), at most
static const int kGiNearFarFilterScale = 3;
// and how much of the far rays' least length its wider reach takes in at most, settled (see GiNearFarReach)
static const float kGiNearFarFootprintShare = 0.7;
// the final gather's filter's guide (see GiNearFilter): how many stops apart the guide's light at a tap and at the pixel
// weigh the tap by 1 / e, and the light they are both lit by more, a share of the frame's white (what is too dark to see
// stops nothing)
static const float kGiNearGuideStops = 0.5;
static const float kGiNearGuideFloor = 1.0 / 64.0;
// and the frame's weight in the guide, which is the mean of the last frames' where their surfaces were (GiNearGuideLast):
// one frame's alone is as noisy as the frame's rays over the reach, and where few of them find the light (the sky's
// through a gap) its noise narrowed the taps' weights at random, a mottle the size of the reach in the guided light
// that the still frames took hundreds of frames to even out
static const float kGiNearGuideBlend = 1.0 / 8.0;

// whether the final gather's filter keeps a guide for the next frame (SHADER_TYPES_GI_NEAR_GATHER_GUIDED), and whether
// the last frame left it one
bool GiNearGuideKept(GiData gi)
{
	return (gi.nearGather & SHADER_TYPES_GI_NEAR_GATHER_GUIDED) != 0u;
}

bool GiNearGuideKnown(GiData gi)
{
	return (gi.nearGather & SHADER_TYPES_GI_NEAR_GATHER_GUIDE_KNOWN) != 0u;
}

// how far the near field's filter reaches at a view: kGiNearFilterReach, and with the final gather
// kGiNearFilterMovingReach while the view moves, narrowing back once it stops by the square root of
// kGiNearFilterSettleFrameCount over that and the frames since (to kGiNearFilterReach in 64 frames), as the frames the
// history gathers take the place of what the reach does. narrowed at once, what came into view while the view moved,
// a few frames deep, took each still frame's noise over the narrow reach as a mottle, the light that few rays find most,
// which evened out only as the history's frames grew (the band of sky light through the gaps on the floor of Sponza's
// corridor, held still after the user's pitch down: -8.6086,0.6047,2.5003,57.342,-632.995 at 10:30 in a 0.05 km fog)
//
// frames: no more than the frames the history holds of the pixel's surface (GiNearGuideLast), which stand for the frames
// since the view stopped where they are fewer: what a moving thing uncovers, which holds none, and what moves, which holds
// few (kGiNearMovingFrameCount), in a view that is still. at the still reach, what MovingInterior's sphere uncovered of the
// wall behind it took each frame's noise over the narrow reach, a strip a frame in the outline's shape, each as many
// frames deep as it was old, and the sphere left its outline's copies behind it on the wall, fading (the user's report)
int GiNearReach(GiData gi, ViewData view, float frames)
{
	if (gi.nearGather == 0u)
		return kGiNearFilterReach;
	// (the path traced reference's samples as they are: a pixel's own alone, see ComputeGiNearReference)
	if ((gi.nearGather & SHADER_TYPES_GI_NEAR_GATHER_REFERENCE) != 0u)
		return 0;
	float narrowing = sqrt(kGiNearFilterSettleFrameCount / (kGiNearFilterSettleFrameCount + min(float(view.stillFrameCount), frames)));
	return clamp(int(round(float(kGiNearFilterMovingReach) * narrowing)), kGiNearFilterReach, kGiNearFilterMovingReach);
}

// (at a view, whatever its pixels' history holds)
int GiNearReach(GiData gi, ViewData view)
{
	return GiNearReach(gi, view, 1e9);
}

// how far the near field's filter takes the final gather's far light at a surface (see GiNearFilter): settled, no farther
// than kGiNearFarFootprintShare of the far rays' least length there (GiData::nearReach voxels of the clips that light it)
// takes in its pixels, between the still reach and kGiNearFarFilterScale times it; widened as the reach is while the view
// moves and settles (GiNearReach). the far light's mean over the wider reach stands for a pixel's own where it changes
// little across it, which it does over less than its rays' length: in a small room seen at a low resolution, much of the
// room within three times the still reach, it smeared the light the walls give each other, and the picture stayed further
// from a path tracer's however long it settled (visualtest's research cornell box, at 256x256: 0.15 stops blurred for
// 0.12). where the pixels are fine against the far rays' length, as along Sponza's corridor at 1280x720 short of its far
// end, it is the whole three times
int GiNearFarReach(GiData gi, ShadowSurface center, int reach)
{
	float least = gi.nearReach * GiNearVoxelSize(center.position);
	float settled = clamp(kGiNearFarFootprintShare * least / max(center.metersPerPixel, 1e-8), float(kGiNearFilterReach),
		float(kGiNearFilterReach * kGiNearFarFilterScale));
	return max(int(settled * float(reach) / float(kGiNearFilterReach)), reach);
}

// a pass of the near field's filter (see GiNearFilter)
struct GiNearFiltered
{
	float4 near; // the rays' radiance (the far ones' left out where it is apart) and whether they met no contact
	float4 far; // where the far light is apart: the far rays' radiance and their share, over the wider reach
	float farShare; // and the far rays' share over the reach
	float frames; // the frames the taps hold, their mean over the reach (GiNearAccumulated)
	// the same without the guide, where one is kept (GiNearGuideKept), which the next frame's is made of: the
	// luminances of near's and far's light with their a (near's, near's a, far's, far's a), and the far share
	float4 plain;
	float plainFarShare;
};

// a pass of the near field's filter: the rays' radiance and whether they met no contact (or the rows' result) averaged
// along the row (or column) over the traced pixels within the reach, by a tent of their distance (the same kernel whatever the
// pixel's parity: a box of the 17 traced pixels around a traced one and the 16 around the others made neighbors' sums
// differ, stripes a pixel wide, fixed to the screen, and drew a bright ray as a square), weighed by how much each is on
// the pixel's surface (its distance off the pixel's tangent plane, against a pixel's width, and how its normal agrees, as the
// traced shadows' filter), leaving out what is unknown. the final gather's far light apart (GiNearFarApart: source holds
// the rest, farSource that light, both known or neither), over kGiNearFarFilterScale times the reach: what few rays find,
// most of all the sky through the gaps between curtains, pillars and arches into a roofed space, is a bright ray among
// many dark ones, which over the reach was a mottle of blobs, drawn out into streaks while the view moved, and which the
// frames' firefly clamp (HistoryFireflyClamp) cut: the band of sky light on the floor of Sponza's corridor held about a
// fifth of it (the user's pose, -8.6086,0.6047,2.5003,57.342,-632.995 at 10:30 in a 0.05 km fog). the columns' pass
// (rows: the rows' far share in farShareSource) adds that light back where its rays are, by their share over the reach
// (the mean of the far rays' light over the wider reach, in place of their own), so that the nearer light, contacts and
// corners, keeps its own reach.
//
// guided (the final gather's, GiNearGuideKnown): each tap weighed besides by how the guide's light at it agrees with the
// guide's at the pixel (kGiNearGuideStops), the guide the last frame's rays filtered without one
// (SHADER_TYPES_GI_NEAR_GUIDE_TEXTURE, taken where each traced pixel's surface was then: GiNearGuideLast, the rays'
// pass's), which the passes sum beside the guided light from the same taps (GiNearFiltered::plain, where
// GiNearGuideKept: the luminances alone, which is all the guide is read for; as passes of their own, the filter once
// more, the guide took 0.67 ms of Sponza's frame at 2560x1440). the surface's plane and normal alone tell nothing of where the light changes on
// one surface: across the line a curtain's hem draws on the floor of Sponza's arcade, the sky's light outside it was
// spread over the reach into the floor under the curtain, 8.7 times the path traced reference's there settled (the
// user's pose 4.0618,0.7091,-3.9331,28.533,-516.943 at 10:30, 2560x1440), wider while the view moved. the guide holds
// that line as a ramp as wide as the reach, and a tap up or down the ramp weighs little, so the pixel's mean is of the
// rays on its own side; where the light changes evenly the taps either way balance, and where it doesn't change all
// weigh alike. the last frame's rays and not this frame's: a guide made of the rays it weighs holds each bright ray as
// a rise around it, which weighs that ray down wherever it is rare (the open floor's light 0.73 to 0.79 of the
// reference's, tried). and not the history, which is what the guided filter itself made: guided by that it sharpened
// every soft edge into a hard one over the frames (tried). it is where the last frame showed it, a frame's motion off
// while the view moves, which is little against the reach it is filtered over then
GiNearFiltered GiNearFilter(int2 pixel, int2 step, uint source, uint farSource, uint farShareSource, bool rows)
{
	GiNearFiltered filtered;
	filtered.near = kGiNearUnknown;
	filtered.far = kGiNearUnknown;
	filtered.farShare = 0.0;
	filtered.plain = float4(0.0, -1.0, 0.0, 0.0);
	filtered.frames = 1.0;
	filtered.plainFarShare = 0.0;
	ViewData view;
	ShadowSurface center;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, center))
		return filtered;
	Texture2D input = gTextures[source];
	Texture2D farInput = gTextures[farSource];
	Texture2D farShareInput = gTextures[farShareSource];
	float2 low = view.viewport.xy;
	float2 high = view.viewport.xy + view.viewport.zw;
	float4 total = 0.0;
	float weights = 0.0;
	float4 farTotal = 0.0;
	float farWeights = 0.0;
	float farShare = 0.0;
	int axis = dot(pixel, step);
	GiData gi = GiClip(0);
	// (each tap by the frames it holds, where the rays were accumulated first: the rows' mean of them beside the far share)
	bool accumulated = GiNearAccumulated(gi);
	float frameTotal = 0.0;
	float frameWeights = 0.0;
	// what the last frame holds where the pixel's surface was then (GiNearGuideLast, the rays' pass's): the frames of its
	// history, by which the filter reaches, and the guide
	Texture2D guide = gTextures[SHADER_TYPES_GI_NEAR_GUIDE_LAST_TEXTURE];
	float2 lastAtPixel = gi.nearGather != 0u ? guide.Load(int3(pixel, 0)).rg : float2(-1.0, 0.0);
	int reach = GiNearReach(gi, view, max(lastAtPixel.y - 1.0, 0.0));
	bool apart = GiNearFarApart(gi);
	int farReach = apart ? GiNearFarReach(gi, center, reach) : reach;
	// (what moves: its plane as many times wider as its history's frames are fewer than kGiNearMovingPlaneFrameCount)
	float planeScale = 1.0;
	if (gi.nearGather != 0u && (gMainStencil.Load(int3(pixel, 0)) & 1u) != 0u)
		planeScale = clamp(kGiNearMovingPlaneFrameCount / max(lastAtPixel.y - 1.0, 1.0), 1.0, kGiNearMovingPlaneScale);
	// (a young history's further off its plane and its normal too: kGiNearRelaxFrameCount)
	float facingPower = 8.0;
	if (accumulated)
	{
		float relax = clamp(kGiNearRelaxFrameCount / (max(lastAtPixel.y - 1.0, 0.0) + 1.0), 1.0, kGiNearRelaxScale);
		planeScale *= relax;
		facingPower /= relax;
	}
	bool kept = GiNearGuideKept(gi);
	Texture2D guideRows = gTextures[SHADER_TYPES_GI_NEAR_GUIDE_ROWS_TEXTURE];
	Texture2D guideShareRows = gTextures[SHADER_TYPES_GI_NEAR_GUIDE_SHARE_ROWS_TEXTURE];
	float guideDark = kGiNearGuideFloor / max(view.exposure, 1e-6);
	float guideAtPixel = kept ? lastAtPixel.x : -1.0;
	bool guided = guideAtPixel >= 0.0;
	float guideHere = guided ? log2(guideAtPixel + guideDark) : 0.0;
	// (the guide holds a pixel by as many stops more as its history's frames are few, where the rays were accumulated
	// first: the guide of a pixel a frame old is that frame's noise, and it drew the strips a turn brings into view apart
	// from the pixels beside them, a wedge where the view arrived)
	float guideStops = kGiNearGuideStops;
	if (accumulated)
		guideStops *= 1.0 + kGiNearGuideYoungFrameCount / (max(lastAtPixel.y - 1.0, 0.0) + 1.0);
	float4 plainTotal = 0.0;
	float plainWeights = 0.0;
	float plainFarWeights = 0.0;
	float plainFarShare = 0.0;
	// the traced pixels along the axis within the reach: every stride-th, so the first is the one at or past -reach
	// congruent to the pixel's place
	// (the frame's of each stride's square, GiNearOffset)
	int stride = int(max(gi.nearStride, 1u));
	int first = -farReach + ((farReach - axis + dot(GiNearOffset(gi), step)) % stride + stride) % stride;
	[loop]
	for (int offset = first; offset <= farReach; offset += stride)
	{
		int2 at = pixel + step * offset;
		if (any(float2(at) < low) || any(float2(at) >= high))
			continue;
		bool near = abs(offset) <= reach;
		// (every traced pixel past the reach too: every other one, each for itself and the next one out, left a pixel's
		// neighbours each another half of the far rays, a grid of stripes over the band)
		float4 far = apart ? farInput.Load(int3(at, 0)) : float4(0.0);
		if (far.a < 0.0)
			continue;
		float4 value = near ? input.Load(int3(at, 0)) : float4(0.0);
		if (value.a < 0.0)
			continue;
		float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(at, 0)).r;
		if (depth <= 0.0)
			continue;
		float3 position = ShadowPosition(view, float2(at), depth);
		float3 normal = gTextures[SHADER_TYPES_PREPASS_NORMAL_TEXTURE].Load(int3(at, 0)).xyz * 2.0 - 1.0;
		float plane = abs(dot(position - center.position, center.normal)) / (2.0 * center.metersPerPixel);
		float facing = saturate(dot(normal, center.normal) * rsqrt(max(dot(normal, normal), 1e-8)));
		float surface = exp(-plane / planeScale) * pow(facing, facingPower);
		if (accumulated)
		{
			float held = rows ? farShareInput.Load(int3(at, 0)).g : max(guide.Load(int3(at, 0)).g - 1.0, 0.0) + 1.0;
			float tapFrames = clamp(held, 0.02, kGiNearTapFrameCount);
			if (near)
			{
				float tent = float(reach + 1) - abs(float(offset));
				frameTotal += surface * tent * tapFrames;
				frameWeights += surface * tent;
			}
			surface *= tapFrames;
		}
		float nearTent = float(reach + 1) - abs(float(offset));
		float farTent = float(farReach + 1) - abs(float(offset));
		if (kept)
		{
			float4 plain = rows ? guideRows.Load(int3(at, 0)) : float4(EmitterLuminance(value.rgb), value.a, EmitterLuminance(far.rgb), far.a);
			if (near)
			{
				float w = surface * nearTent;
				plainTotal.xy += w * plain.xy;
				plainWeights += w;
				plainFarShare += w * (rows ? guideShareRows.Load(int3(at, 0)).r : far.a);
			}
			if (apart)
			{
				float w = surface * farTent;
				plainTotal.zw += w * plain.zw;
				plainFarWeights += w;
			}
		}
		if (guided)
		{
			float there = guide.Load(int3(at, 0)).r;
			if (there >= 0.0)
			{
				float stops = (log2(there + guideDark) - guideHere) / guideStops;
				surface *= exp(-stops * stops);
			}
		}
		if (near)
		{
			float w = surface * nearTent;
			total += w * value;
			weights += w;
			if (apart)
				farShare += w * (rows ? farShareInput.Load(int3(at, 0)).r : far.a);
		}
		if (apart)
		{
			float w = surface * farTent;
			farTotal += w * far;
			farWeights += w;
		}
	}
	if (plainWeights > 0.0)
	{
		filtered.plain.xy = plainTotal.xy / plainWeights;
		filtered.plainFarShare = plainFarShare / plainWeights;
		if (apart)
			filtered.plain.zw = plainTotal.zw / plainFarWeights;
	}
	// (the far light only where the rest is known, whose weights its own include: the columns' pass finds both known or
	// neither)
	if (accumulated)
		filtered.frames = frameWeights > 0.0 ? frameTotal / frameWeights : 1.0;
	if (weights > 0.0)
	{
		filtered.near = total / weights;
		if (apart)
		{
			filtered.far = farTotal / farWeights;
			filtered.farShare = farShare / weights;
		}
	}
	return filtered;
}

// the filter's rows at a traced pixel (GI Near X), the guide's with them where one is kept
void GiNearFilterRows(GiData gi, int2 pixel)
{
	GiNearFiltered filtered = GiNearFilter(
		pixel, int2(1, 0), SHADER_TYPES_GI_NEAR_RAW_TEXTURE, SHADER_TYPES_GI_NEAR_FAR_RAW_TEXTURE, SHADER_TYPES_GI_NEAR_FAR_RAW_TEXTURE, false);
	gRWTextures[SHADER_TYPES_GI_NEAR_ROWS_RW_TEXTURE][pixel] = filtered.near;
	if (GiNearAccumulated(gi)) // (and the taps' frames beside it)
		gRWTextures[SHADER_TYPES_GI_NEAR_FAR_SHARE_ROWS_RW_TEXTURE][pixel] = float4(filtered.farShare, filtered.frames, 0.0, 0.0);
	if (GiNearFarApart(gi))
	{
		gRWTextures[SHADER_TYPES_GI_NEAR_FAR_ROWS_RW_TEXTURE][pixel] = filtered.far;
		if (!GiNearAccumulated(gi))
			gRWTextures[SHADER_TYPES_GI_NEAR_FAR_SHARE_ROWS_RW_TEXTURE][pixel] = float4(filtered.farShare, 0.0, 0.0, 0.0);
	}
	if (GiNearGuideKept(gi))
	{
		gRWTextures[SHADER_TYPES_GI_NEAR_GUIDE_ROWS_RW_TEXTURE][pixel] = filtered.plain;
		gRWTextures[SHADER_TYPES_GI_NEAR_GUIDE_SHARE_ROWS_RW_TEXTURE][pixel] = float4(filtered.plainFarShare, 0.0, 0.0, 0.0);
	}
}

// and its columns (GI Near Y): the filtered light, the far light with it, and the guide for the next frame where one is
// kept: the luminance of the same without the guide, over the share known, as the shading takes the light (see Shade)
float4 GiNearFilterColumns(GiData gi, int2 pixel)
{
	GiNearFiltered filtered = GiNearFilter(
		pixel, int2(0, 1), SHADER_TYPES_GI_NEAR_ROWS_TEXTURE, SHADER_TYPES_GI_NEAR_FAR_ROWS_TEXTURE, SHADER_TYPES_GI_NEAR_FAR_SHARE_ROWS_TEXTURE, true);
	float4 near = filtered.near;
	// (far.a: the far rays' share over the wider reach, which the light is the mean of their light by)
	if (near.a >= 0.0 && filtered.far.a > 0.0)
		near.rgb += filtered.farShare * filtered.far.rgb / filtered.far.a;
	if (GiNearGuideKept(gi))
	{
		float4 plain = filtered.plain;
		float light = plain.x + (plain.w > 0.0 ? filtered.plainFarShare * plain.z / plain.w : 0.0);
		float guide = plain.y > 0.0 ? light / plain.y : -1.0;
		// (over the last frames, where the pixel's surface showed in them: see kGiNearGuideBlend)
		float2 last = gTextures[SHADER_TYPES_GI_NEAR_GUIDE_LAST_TEXTURE].Load(int3(pixel, 0)).rg;
		if (guide >= 0.0 && last.x >= 0.0 && last.y > 0.0)
			guide = lerp(last.x, guide, GiNearAccumulated(gi) ? max(kGiNearGuideBlend, 1.0 / max(last.y - 1.0, 1.0)) : kGiNearGuideBlend);
		else if (guide < 0.0)
			guide = last.x;
		gRWTextures[SHADER_TYPES_GI_NEAR_GUIDE_RW_TEXTURE][pixel] = float4(guide, 0.0, 0.0, 0.0);
	}
	return near;
}

// the traced pixel of a thread of the filter's passes (a thread each: the columns' pass, the frames' and the main pass's
// upsampling read nothing else. at every pixel, as they were, the filter and the frames cost 5 to 9 ms of Bistro's and
// San Miguel's frames), false past the image
bool GiNearFilterPixel(GiData gi, uint3 thread, out int2 pixel)
{
	uint2 extent;
	gRWTextures[SHADER_TYPES_GI_NEAR_RW_TEXTURE].GetDimensions(extent.x, extent.y);
	pixel = int2(thread.xy) * int(max(gi.nearStride, 1u)) + GiNearOffset(gi);
	return all(pixel < int2(extent));
}

[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiNearX(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	GiData gi = GiClip(0);
	int2 pixel;
	if (GiNearFilterPixel(gi, dispatchThreadId, pixel))
		GiNearFilterRows(gi, pixel);
}

[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiNearY(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	GiData gi = GiClip(0);
	int2 pixel;
	if (GiNearFilterPixel(gi, dispatchThreadId, pixel))
		gRWTextures[SHADER_TYPES_GI_NEAR_RW_TEXTURE][pixel] = GiNearFilterColumns(gi, pixel);
}

// the frame's filtered near field at a pixel (its surface, the pre-pass's), from the traced pixels around (their
// surfaces from the pre-pass's depth and normals there): bilinear over the 2x2 of them around, each by how much it is on
// the pixel's surface (its distance off the pixel's tangent plane and its normal's agreement, as EmitterUpsample), else
// the 3x3 by that alone, else (thin geometry between the traced pixels) by how their normals agree; kGiNearUnknown where
// none is known. first: the traced pixel of each stride's square (GiNearOffset). own: how much of it is the pixel's own
// surface's (the bilinear weights of the traced pixels that are on it: 1 at a traced pixel, 0 where it took the others)
float4 GiNearUpsample(int2 pixel, ShadowSurface surface, ViewData view, int stride, int2 first, out float own)
{
	Texture2D light = gTextures[SHADER_TYPES_GI_NEAR_TEXTURE];
	float2 low = view.viewport.xy;
	float2 high = view.viewport.xy + view.viewport.zw;
	float scale = max(0.01 * distance(surface.position, view.eyePosition.xyz), 1e-6);
	float2 at = float2(pixel - first) / float(stride);
	int2 base = int2(floor(at));
	float2 f = at - float2(base);
	float4 total = 0.0;
	float weights = 0.0;
	for (int corner = 0; corner < 4; corner++)
	{
		int2 offset = int2(corner & 1, corner >> 1);
		int2 tap = (base + offset) * stride + first;
		if (any(float2(tap) < low) || any(float2(tap) >= high))
			continue;
		float4 value = light.Load(int3(tap, 0));
		float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(tap, 0)).r;
		if (value.a < 0.0 || depth <= 0.0)
			continue;
		float3 position = ShadowPosition(view, float2(tap), depth);
		float3 normal = normalize(gTextures[SHADER_TYPES_PREPASS_NORMAL_TEXTURE].Load(int3(tap, 0)).xyz * 2.0 - 1.0);
		float similar = exp(-abs(dot(position - surface.position, surface.normal)) / scale) * pow(saturate(dot(normal, surface.normal)), 8.0);
		float w = (offset.x != 0 ? f.x : 1.0 - f.x) * (offset.y != 0 ? f.y : 1.0 - f.y) * similar;
		total += w * value;
		weights += w;
	}
	own = saturate(weights);
	if (weights < 1e-4)
	{
		total = 0.0;
		weights = 0.0;
		float4 alikeTotal = 0.0;
		float alikeWeights = 0.0;
		int2 nearest = int2(round(at));
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				int2 tap = (nearest + int2(x, y)) * stride + first;
				if (any(float2(tap) < low) || any(float2(tap) >= high))
					continue;
				float4 value = light.Load(int3(tap, 0));
				float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(tap, 0)).r;
				if (value.a < 0.0 || depth <= 0.0)
					continue;
				float3 position = ShadowPosition(view, float2(tap), depth);
				float3 normal = normalize(gTextures[SHADER_TYPES_PREPASS_NORMAL_TEXTURE].Load(int3(tap, 0)).xyz * 2.0 - 1.0);
				float facing = saturate(dot(normal, surface.normal));
				float w = exp(-abs(dot(position - surface.position, surface.normal)) / scale) * pow(facing, 8.0);
				total += w * value;
				weights += w;
				alikeTotal += (facing + 0.01) * value;
				alikeWeights += facing + 0.01;
			}
		if (weights <= 1e-6)
		{
			total = alikeTotal;
			weights = alikeWeights;
		}
	}
	return weights > 0.0 ? total / weights : kGiNearUnknown;
}

// with the rays accumulated first (GiNearAccumulated): GiNearUpsample's light, and as it what the rays' pass blended at
// the traced pixels around (SHADER_TYPES_GI_NEAR_RAW_TEXTURE, and the far light's) and how their rays changed what the
// histories held there, in one pass over the traced pixels: the same taps by the same weights, each tap's surface loaded
// once, from the 2x2 alone where it is on the pixel's surface (the 3x3 only where none of it is), each image's light by
// the taps that know it. where a traced pixel held no history its change is toward its rays from the pixel's own
// history, which isn't read yet: so the light of those taps goes into the change, and their share of the weights out
// (GiNearUpsampled.noHistoryShare, the far light's too), kept times it taken off once the history is known
struct GiNearUpsampled
{
	float4 now; // GiNearUpsample's
	float own;
	bool known; // the rays' light: false where none is known
	float4 accumulated;
	float4 change; // less kept * noHistoryShare
	float noHistoryShare;
	float4 accumulatedFar;
	float4 changeFar; // less keptFar * noHistoryShareFar
	float noHistoryShareFar;
};

struct GiNearUpsampleSums
{
	float4 now;
	float nowWeights;
	float4 accumulated;
	float4 change;
	float noHistory;
	float4 accumulatedFar;
	float4 changeFar;
	float noHistoryFar;
	float weights;
};

GiNearUpsampleSums GiNearUpsampleSumsNone()
{
	GiNearUpsampleSums sums;
	sums.now = 0.0;
	sums.nowWeights = 0.0;
	sums.accumulated = 0.0;
	sums.change = 0.0;
	sums.noHistory = 0.0;
	sums.accumulatedFar = 0.0;
	sums.changeFar = 0.0;
	sums.noHistoryFar = 0.0;
	sums.weights = 0.0;
	return sums;
}

// a traced pixel's tap of the images, its surface's agreement with the pixel's (similar) and its normal's (facing)
struct GiNearUpsampleTap
{
	float4 now;
	float4 accumulated;
	float4 change;
	float4 accumulatedFar;
	float4 changeFar;
	float similar;
	float facing;
};

bool GiNearUpsampleTapAt(int2 tap, ShadowSurface surface, ViewData view, float scale, out GiNearUpsampleTap value)
{
	value.now = gTextures[SHADER_TYPES_GI_NEAR_TEXTURE].Load(int3(tap, 0));
	value.accumulated = gTextures[SHADER_TYPES_GI_NEAR_RAW_TEXTURE].Load(int3(tap, 0));
	value.change = 0.0;
	value.accumulatedFar = 0.0;
	value.changeFar = 0.0;
	value.similar = 0.0;
	value.facing = 0.0;
	float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(tap, 0)).r;
	if ((value.now.a < 0.0 && value.accumulated.a < 0.0) || depth <= 0.0)
		return false;
	if (value.accumulated.a >= 0.0)
	{
		value.change = gTextures[SHADER_TYPES_GI_NEAR_CHANGE_TEXTURE].Load(int3(tap, 0));
		value.accumulatedFar = gTextures[SHADER_TYPES_GI_NEAR_FAR_RAW_TEXTURE].Load(int3(tap, 0));
		value.changeFar = gTextures[SHADER_TYPES_GI_NEAR_FAR_CHANGE_TEXTURE].Load(int3(tap, 0));
	}
	float3 position = ShadowPosition(view, float2(tap), depth);
	float3 normal = normalize(gTextures[SHADER_TYPES_PREPASS_NORMAL_TEXTURE].Load(int3(tap, 0)).xyz * 2.0 - 1.0);
	value.facing = saturate(dot(normal, surface.normal));
	value.similar = exp(-abs(dot(position - surface.position, surface.normal)) / scale) * pow(value.facing, 8.0);
	return true;
}

void GiNearUpsampleAdd(inout GiNearUpsampleSums sums, GiNearUpsampleTap value, float w)
{
	if (value.now.a >= 0.0)
	{
		sums.now += w * value.now;
		sums.nowWeights += w;
	}
	if (value.accumulated.a >= 0.0)
	{
		sums.accumulated += w * value.accumulated;
		sums.weights += w;
		// (no history there: the change is its light less the pixel's own history, see GiNearUpsampled)
		bool none = value.change.a > 0.5 * kGiNearNoHistory;
		sums.change += w * (none ? value.accumulated : value.change);
		sums.noHistory += none ? w : 0.0;
		bool noneFar = value.changeFar.a > 0.5 * kGiNearNoHistory;
		sums.accumulatedFar += w * value.accumulatedFar;
		sums.changeFar += w * (noneFar ? value.accumulatedFar : value.changeFar);
		sums.noHistoryFar += noneFar ? w : 0.0;
	}
}

GiNearUpsampled GiNearUpsampleBoth(int2 pixel, ShadowSurface surface, ViewData view, int stride, int2 first)
{
	float2 low = view.viewport.xy;
	float2 high = view.viewport.xy + view.viewport.zw;
	float scale = max(0.01 * distance(surface.position, view.eyePosition.xyz), 1e-6);
	float2 at = float2(pixel - first) / float(stride);
	int2 base = int2(floor(at));
	float2 f = at - float2(base);
	// (the 2x2 by its bilinear weights and the surface)
	GiNearUpsampleSums bilinear = GiNearUpsampleSumsNone();
	for (int corner = 0; corner < 4; corner++)
	{
		int2 offset = int2(corner & 1, corner >> 1);
		int2 tap = (base + offset) * stride + first;
		GiNearUpsampleTap value;
		if (any(float2(tap) < low) || any(float2(tap) >= high) || !GiNearUpsampleTapAt(tap, surface, view, scale, value))
			continue;
		GiNearUpsampleAdd(bilinear, value, (offset.x != 0 ? f.x : 1.0 - f.x) * (offset.y != 0 ? f.y : 1.0 - f.y) * value.similar);
	}
	GiNearUpsampleSums now = bilinear;
	GiNearUpsampleSums rays = bilinear;
	// (then where either image's is none, the 3x3 by the surface, then by the normals alone)
	if (bilinear.nowWeights < 1e-4 || bilinear.weights < 1e-4)
	{
		GiNearUpsampleSums surfaces = GiNearUpsampleSumsNone();
		GiNearUpsampleSums normals = GiNearUpsampleSumsNone();
		int2 nearest = int2(round(at));
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				int2 tap = (nearest + int2(x, y)) * stride + first;
				GiNearUpsampleTap value;
				if (any(float2(tap) < low) || any(float2(tap) >= high) || !GiNearUpsampleTapAt(tap, surface, view, scale, value))
					continue;
				GiNearUpsampleAdd(surfaces, value, value.similar);
				GiNearUpsampleAdd(normals, value, value.facing + 0.01);
			}
		if (bilinear.nowWeights < 1e-4)
			now = surfaces.nowWeights > 1e-6 ? surfaces : normals;
		if (bilinear.weights < 1e-4)
			rays = surfaces.weights > 1e-6 ? surfaces : normals;
	}
	GiNearUpsampled result;
	result.own = saturate(bilinear.nowWeights);
	result.now = now.nowWeights > 0.0 ? now.now / now.nowWeights : kGiNearUnknown;
	result.known = rays.weights > 0.0;
	float inverse = result.known ? 1.0 / rays.weights : 0.0;
	result.accumulated = rays.accumulated * inverse;
	result.change = rays.change * inverse;
	result.noHistoryShare = rays.noHistory * inverse;
	result.accumulatedFar = rays.accumulatedFar * inverse;
	result.changeFar = rays.changeFar * inverse;
	result.noHistoryShareFar = rays.noHistoryFar * inverse;
	return result;
}

// what the filter makes of the accumulated rays is blended into what the last frame showed where the pixel's surface
// was then (GiNearHistories: bilinear over the pixels of its surface, none where under a quarter of it is) by
// kGiNearShownBlend (GiNearAccumulated), since it changes with which pixels the frame traced wherever the light differs
// between them, on fine geometry (Sponza's lion's head, the foot of its walls) a flicker that the history no longer
// smooths. read and written in images of their own by the frame's parity: in one image the taps were some of them this
// frame's already while the view moved, blocks and copies of the lion's head over the turn
static const float kGiNearShownBlend = 0.25;

// the fewest frames the history of what moves holds (see ComputeGiNearTemporal), where its traced pixels take a ray a
// frame: by as many as they take, fewer (GiNearMovingFrameCount)
static const float kGiNearMovingFrameCount = 8.0;
// the filter's plane of what moves (GiNearFilter: how far off the pixel's tangent plane a tap may lie) is wider by as
// much as its history's frames are fewer than this, kGiNearMovingPlaneScale times at most. what curves leaves a pixel's
// plane within a few traced pixels of it (a sphere 60 pixels in radius by the plane's 2 pixels 15 from the pixel), and
// the few frames its history holds while it moves were of those pixels' rays alone: blotches over MovingInterior's
// sphere that changed every frame (the user's report, 2026-12-07; -1.0066,1.9512,-1.5912,16.883,-237.796 playing). what
// the wider plane blurs is no finer than what its motion blurs
static const float kGiNearMovingPlaneFrameCount = 32.0;
static const float kGiNearMovingPlaneScale = 4.0;

// how many frames its own motion, movedPixelCount pixels a frame (the view's taken out), takes to carry what moves the
// filter's reach: its history holds no more (see ComputeGiNearTemporal)
float GiNearMovingReachFrameCount(float movedPixelCount)
{
	return float(kGiNearFilterReach) / max(movedPixelCount, 1e-3);
}

// the rays a frame a traced pixel of what moves takes (ComputeGiNear), most at most: as many as make up for the frames
// its history holds fewer than kGiNearMovingRayFrameCount, what is still's while the view moves
// (SPEEDO_GI_NEAR_HISTORY_FRAME_COUNT's 64), as far as the frame's share of rays goes (GiData::nearMovingRayCount).
// with a ray a frame and kGiNearMovingFrameCount frames at least, what moves fast carried the light of where it had
// been: MovingInterior's sphere, leaving the lit side of its room for a dark corner at some 4.5 pixels a frame of
// 1280x720, loses 3% of its light a frame, and showed a quarter more than the paused frame has there, a glow (the
// user's report, 2026-12-07; -1.0066,1.9512,-1.5912,16.883,-237.796 playing); with fewer frames of a ray each it
// flickered as much more. and with only as many rays as held kGiNearMovingFrameCount frames' worth, an eighth of what
// is still's, their noise, smoothed over the filter's reach, was patches that travelled over it as it moved, brightest
// along its edges: the same sphere in that room's dark end at 2 pixels a frame, a ray a frame for its 8 frames (the
// user's report, 2026-12-07; -1.8583,1.9208,-1.2053,10.072,-251.798 at SPEEDO_ANIMATION_TIME=1.9159546 playing)
static const float kGiNearMovingRayFrameCount = 64.0;
uint GiNearMovingRayCount(float movedPixelCount, uint most)
{
	return uint(clamp(ceil(kGiNearMovingRayFrameCount / GiNearMovingReachFrameCount(movedPixelCount)), 1.0, float(most)));
}

// and the frames its history holds: those its motion takes over the filter's reach, kGiNearMovingFrameCount's worth of
// its rays at least
float GiNearMovingFrameCount(GiData gi, float movedPixelCount)
{
	float rays = float(GiNearMovingRayCount(movedPixelCount, max(gi.nearMovingRayCount, 1u)));
	return max(GiNearMovingReachFrameCount(movedPixelCount), kGiNearMovingFrameCount / rays);
}

// how far inside the last frame's edge a pixel that came into view past it takes its history from, in pixels (see
// ComputeGiNearTemporal)
static const float kGiNearEdgeInsetPixelCount = 2.0;
// and the share of the frames that history held it holds for it, by the share of the pixels it is the mean of on the
// pixel's surface: turning, a strip a frame, as 9 frames (0.9 of what the strip before it held a frame ago and that frame)
static const float kGiNearEdgeHeldShare = 0.9;
// and how many pixels along the edge it is the mean of, and how many pixels apart
static const int kGiNearEdgeTapCount = 5;
static const float kGiNearEdgeTapPixelCount = 4.0;
// and how far off the pixel's plane they may be, in pixels' widths there: within a hundredth of the distance, a lamp's
// underside a few centimetres below the ceiling passed, and its light went out over the ceiling beside it with the turn,
// a fan of streaks from the lamp's edge (the user's pose in the classroom)
static const float kGiNearEdgePlanePixelCount = 4.0;
// and the light below which how this frame's light changes from there to the pixel doesn't count, a share of the frame's
// white, and the most that scales the history either way (see GiNearEdgeChange)
static const float kGiNearEdgeChangeFloor = 0.0625;
static const float kGiNearEdgeChangeRange = 8.0;

// this frame's filtered near field (GI Near) at the traced pixel nearest a pixel, where that is on the plane of surface
// (within kGiNearEdgePlanePixelCount pixels' widths of it), else kGiNearUnknown. first: the traced pixel of each stride's
// square (GiNearOffset)
float4 GiNearTracedOnPlane(int2 at, ShadowSurface surface, ViewData view, int stride, int2 first)
{
	int2 tap = int2(round(float2(at - first) / float(stride))) * stride + first;
	if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
		return kGiNearUnknown;
	float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(tap, 0)).r;
	if (depth <= 0.0 || abs(dot(ShadowPosition(view, float2(tap), depth) - surface.position, surface.normal)) >= kGiNearEdgePlanePixelCount * surface.metersPerPixel)
		return kGiNearUnknown;
	return gTextures[SHADER_TYPES_GI_NEAR_TEXTURE].Load(int3(tap, 0));
}

// how this frame's light changes from where an edge pixel takes its history to the pixel (see ComputeGiNearTemporal):
// the ratio of the pixel's filtered rays' luminance (here) to the mean of those by the history's pixels (there), both
// lit by kGiNearEdgeChangeFloor of the frame's white more (the white the view's exposure makes) so that what is too dark
// to see doesn't scale it, within kGiNearEdgeChangeRange either way
float GiNearEdgeChange(float here, float there, float exposure)
{
	float dark = kGiNearEdgeChangeFloor / max(exposure, 1e-6);
	return clamp((here + dark) / (there + dark), 1.0 / kGiNearEdgeChangeRange, kGiNearEdgeChangeRange);
}

// the most frames an edge pixel holds of the history it takes from separation pixels inside, scaled by GiNearEdgeChange
// (see ComputeGiNearTemporal): this frame's light at the two is the filter's mean over the rays within reach pixels of
// each, a tent each way, so they share the noise of the rays the tents overlap on, and what the scale takes of the rest
// of it is the history's noise; held by as many frames as weigh that as much as the pixel's own frame (half the inverse
// of the share of the noise the tents don't share, one less a tent's autocorrelation at that lag): all of them within a
// pixel or two of the edge, about 9 a fifth of the reach inside, 1 at two thirds and two thirds at the reach
float GiNearEdgeHeldCount(float separation, float reach)
{
	float u = separation / max(reach, 1.0);
	float rest = 2.0 - min(u, 2.0);
	float apart = u < 1.0 ? u * u * (1.5 - 0.75 * u) : 1.0 - 0.25 * rest * rest * rest;
	return 0.5 / max(apart, 1e-4);
}

// a pixel's surface as the near field's history keeps it (SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE), which the next
// frame checks its history by: how far it was from the eye, its normal, the frames its history holds and whether it moves
struct GiNearSurface
{
	float distance; // negative where the pixel had no surface
	float3 normal;
	float frames;
	float mark; // 1 where it moves
};

// the frames a surface's history holds are kept to a 128th of a frame under this many (a pixel between surfaces counts
// its frames by fiftieths: see ComputeGiNearTemporal) and whole from there on, to kGiNearReferenceFrameCount
static const float kGiNearSurfaceFineFrameCount = 256.0;

// in two 32 bit floats: the distance, and in the other's bits the frames (17 bits), the normal (an octahedral map's 6 bits
// each way: a history's surface is only told from one facing 25 degrees another way), a bit that is always set and one
// that never is (so that the bits are an ordinary float's, neither a denormal's nor a nan's, which a device need not
// keep as they are) and in the sign whether it moves. in four floats, the normal in one and the frames and the mark a
// float each, the pair of images took 32 bytes a pixel for 16
float2 GiNearSurfacePack(float distance, float3 normal, float frames, bool moves)
{
	uint2 quantized = uint2(round(saturate(GiOctahedral(normal) * 0.5 + 0.5) * 63.0));
	uint code = frames < kGiNearSurfaceFineFrameCount
		? uint(round(max(frames, 0.0) * 128.0))
		: 32768u + uint(round(min(frames, kGiNearReferenceFrameCount) - kGiNearSurfaceFineFrameCount));
	return float2(distance, asfloat(0x20000000u | (moves ? 0x80000000u : 0u) | (quantized.y << 23u) | (quantized.x << 17u) | code));
}

GiNearSurface GiNearSurfaceUnpack(float2 packed)
{
	uint bits = asuint(packed.y);
	uint code = bits & 0x1FFFFu;
	GiNearSurface surface;
	surface.distance = packed.x;
	surface.normal = GiFromOctahedral(float2((bits >> 17u) & 63u, (bits >> 23u) & 63u) / 63.0 * 2.0 - 1.0);
	surface.frames = code < 32768u ? float(code) / 128.0 : float(code - 32768u) + kGiNearSurfaceFineFrameCount;
	surface.mark = (bits & 0x80000000u) != 0u ? 1.0 : 0.0;
	return surface;
}

GiNearSurface GiNearSurfaceLoad(Texture2D surfaces, int2 pixel)
{
	return GiNearSurfaceUnpack(surfaces.Load(int3(pixel, 0)).xy);
}

// the most frames what a moving thing covers keeps the history it held (SHADER_TYPES_GI_NEAR_BEHIND_RW_TEXTURE; see
// ComputeGiNearTemporal): the still history's length, after which its light is as old as any the history would hold
static const float kGiNearBehindFrameCount = 256.0;

// its surface as kept beside it, in two 32 bit floats: the distance from the eye of the frame the entry is of (0: none
// kept), and in the other's bits (an ordinary
// float's, as GiNearSurfacePack's) the frame it was kept (GiData::nearFrame's low 16 bits), the frames its history held
// (5 bits, to 8 frames) and its normal (an octahedral map's 4 bits each way)
float2 GiNearBehindPack(float distance, float3 normal, float frames, uint frame)
{
	uint2 quantized = uint2(round(saturate(GiOctahedral(normal) * 0.5 + 0.5) * 15.0));
	uint held = uint(round(min(frames, 248.0) / 8.0));
	return float2(distance, asfloat(0x20000000u | (quantized.y << 25u) | (quantized.x << 21u) | (held << 16u) | (frame & 0xFFFFu)));
}

// and as read back in the frame frame: frames, the frames its history held; age, the frames since it was kept
GiNearSurface GiNearBehindUnpack(float2 packed, uint frame, out float age)
{
	uint bits = asuint(packed.y);
	GiNearSurface surface;
	surface.distance = packed.x;
	surface.normal = GiFromOctahedral(float2((bits >> 21u) & 15u, (bits >> 25u) & 15u) / 15.0 * 2.0 - 1.0);
	surface.frames = float((bits >> 16u) & 31u) * 8.0;
	surface.mark = 0.0;
	age = float((frame - bits) & 0xFFFFu);
	return surface;
}

// a pixel's near field history as PixelHistory's (see there), but of the pixels whose surfaces' mark was mark alone (1
// where the surface moves, so that what moves takes no history from what it passed in front of, nor the other way)
float4 GiNearHistory(Texture2D last, Texture2D lastSurfaces, ViewData view, float2 at, float expected, float tolerance, float3 normal, float mark, out float weights, out float held)
{
	int2 base = int2(floor(at));
	float2 f = at - float2(base);
	float4 total = 0.0;
	weights = 0.0;
	held = 0.0;
	for (int corner = 0; corner < 4; corner++)
	{
		int2 offset = int2(corner & 1, corner >> 1);
		int2 tap = base + offset;
		if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
			continue;
		float4 value = last.Load(int3(tap, 0));
		GiNearSurface seen = GiNearSurfaceLoad(lastSurfaces, tap);
		if (value.a < 0.0 || seen.distance < 0.0 || abs(seen.distance - expected) > tolerance || dot(seen.normal, normal) < 0.9 || seen.mark != mark)
			continue;
		float w = (offset.x != 0 ? f.x : 1.0 - f.x) * (offset.y != 0 ? f.y : 1.0 - f.y);
		total += w * value;
		weights += w;
		held += w * seen.frames;
	}
	if (weights > 1e-3)
		return total;
	total = 0.0;
	weights = 0.0;
	held = 0.0;
	int2 center = int2(round(at));
	for (int y = -1; y <= 1; y++)
		for (int x = -1; x <= 1; x++)
		{
			int2 tap = center + int2(x, y);
			if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
				continue;
			float4 value = last.Load(int3(tap, 0));
			GiNearSurface seen = GiNearSurfaceLoad(lastSurfaces, tap);
			if (value.a < 0.0 || seen.distance < 0.0 || abs(seen.distance - expected) > tolerance || dot(seen.normal, normal) < 0.9 || seen.mark != mark)
				continue;
			float2 d = float2(tap) - at;
			float w = 1.0 / (1.0 + dot(d, d));
			total += w * value;
			weights += w;
			held += w * seen.frames;
		}
	return total;
}

// GiNearHistory, and where the rays were accumulated first (GiNearAccumulated) the same bilinear of what the last frame
// showed (kGiNearShownBlend) and of the far light's history, none where under a quarter of it is, in one pass over
// the 2x2 around: the three are of the same pixels of the surface, whose surfaces were each loaded and unpacked once a
// history. the far light's only where the near light's history is known (farKnown false otherwise), as it is taken
// only beside it
float4 GiNearHistories(Texture2D last, Texture2D lastSurfaces, RWTexture2D lastShown, RWTexture2D lastFar, bool accumulated, ViewData view, float2 at,
	float expected, float tolerance, float3 normal, float mark, out float weights, out float held, out bool shownKnown, out float4 shownKept,
	out bool farKnown, out float4 keptFar)
{
	int2 base = int2(floor(at));
	float2 f = at - float2(base);
	float4 total = 0.0;
	float4 shownTotal = 0.0;
	float4 farTotal = 0.0;
	float shownWeights = 0.0;
	float farWeights = 0.0;
	weights = 0.0;
	held = 0.0;
	for (int corner = 0; corner < 4; corner++)
	{
		int2 offset = int2(corner & 1, corner >> 1);
		int2 tap = base + offset;
		float w = (offset.x != 0 ? f.x : 1.0 - f.x) * (offset.y != 0 ? f.y : 1.0 - f.y);
		if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
			continue;
		GiNearSurface seen = GiNearSurfaceLoad(lastSurfaces, tap);
		if (seen.distance < 0.0 || abs(seen.distance - expected) > tolerance || dot(seen.normal, normal) < 0.9 || seen.mark != mark)
			continue;
		float4 value = last.Load(int3(tap, 0));
		if (value.a >= 0.0)
		{
			total += w * value;
			weights += w;
			held += w * seen.frames;
		}
		if (accumulated && w > 0.0)
		{
			float4 shownValue = lastShown[tap];
			if (shownValue.a >= 0.0)
			{
				shownTotal += w * shownValue;
				shownWeights += w;
			}
			float4 farValue = lastFar[tap];
			if (farValue.a >= 0.0)
			{
				farTotal += w * farValue;
				farWeights += w;
			}
		}
	}
	shownKnown = shownWeights > 0.25;
	shownKept = shownKnown ? shownTotal / shownWeights : float4(0.0);
	if (weights <= 1e-3)
	{
		total = 0.0;
		weights = 0.0;
		held = 0.0;
		int2 center = int2(round(at));
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				int2 tap = center + int2(x, y);
				if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
					continue;
				float4 value = last.Load(int3(tap, 0));
				GiNearSurface seen = GiNearSurfaceLoad(lastSurfaces, tap);
				if (value.a < 0.0 || seen.distance < 0.0 || abs(seen.distance - expected) > tolerance || dot(seen.normal, normal) < 0.9 || seen.mark != mark)
					continue;
				float2 d = float2(tap) - at;
				float w = 1.0 / (1.0 + dot(d, d));
				total += w * value;
				weights += w;
				held += w * seen.frames;
			}
	}
	farKnown = weights > 1e-3 && farWeights > 0.25;
	keptFar = farKnown ? farTotal / farWeights : float4(0.0);
	return total;
}

// the last frame's kept entries (see GiNearBehindCarry) around a place among its 2x2s (at: in 2x2s, a 2x2's middle its
// index), bilinear over those that keep one of the surface the nearest that does keeps: their light, their distance
// from that frame's eye, and that nearest one's surface as packed. false where none keeps any
bool GiNearBehindLast(GiData gi, float2 at, int2 blocks, out float4 light, out float distance, out float2 packed, out float4 farLight)
{
	uint last = (gi.nearFrame & 1u) ^ 1u;
	RWTexture2D kept = gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_RW_TEXTURE + last];
	RWTexture2D keptFar = gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_FAR_RW_TEXTURE + last];
	farLight = 0.0;
	RWTexture2D keptSurfaces = gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_SURFACE_RW_TEXTURE + last];
	light = 0.0;
	distance = 0.0;
	packed = 0.0;
	int2 base = int2(floor(at));
	float2 within = at - float2(base);
	float2 entries[4];
	float weights[4];
	int nearest = -1;
	for (int cornerIt = 0; cornerIt < 4; cornerIt++)
	{
		int2 corner = int2(cornerIt & 1, cornerIt >> 1);
		int2 block = base + corner;
		entries[cornerIt] = 0.0;
		weights[cornerIt] = (corner.x != 0 ? within.x : 1.0 - within.x) * (corner.y != 0 ? within.y : 1.0 - within.y);
		if (any(block < 0) || any(block >= blocks))
			continue;
		float2 entry = keptSurfaces[block].xy;
		float age;
		GiNearSurface surface = GiNearBehindUnpack(entry, gi.nearFrame, age);
		if (!(surface.distance > 0.0 && age <= kGiNearBehindFrameCount))
			continue;
		entries[cornerIt] = entry;
		if (nearest < 0 || weights[cornerIt] > weights[nearest])
			nearest = cornerIt;
	}
	if (nearest < 0)
		return false;
	float age;
	GiNearSurface first = GiNearBehindUnpack(entries[nearest], gi.nearFrame, age);
	float total = 0.0;
	for (int cornerIt = 0; cornerIt < 4; cornerIt++)
	{
		if (entries[cornerIt].x <= 0.0)
			continue;
		GiNearSurface surface = GiNearBehindUnpack(entries[cornerIt], gi.nearFrame, age);
		if (dot(surface.normal, first.normal) < 0.9 || abs(surface.distance - first.distance) > 0.05 * first.distance)
			continue;
		// (the nearest one alone where the place is on it: a still view's)
		float w = max(weights[cornerIt], cornerIt == nearest ? 1e-4 : 0.0);
		light += w * kept[base + int2(cornerIt & 1, cornerIt >> 1)];
		if (GiNearAccumulated(gi))
			farLight += w * keptFar[base + int2(cornerIt & 1, cornerIt >> 1)];
		distance += w * surface.distance;
		total += w;
	}
	light /= total;
	farLight /= total;
	distance /= total;
	packed = entries[nearest];
	return true;
}

// what a moving thing covers keeps the history it held (see ComputeGiNearTemporal): a 2x2's entry of the frame
// (SHADER_TYPES_GI_NEAR_BEHIND_RW_TEXTURE, the images the frame's parity says), by its first pixel. none where nothing
// that moves covers the 2x2. else the last frame's where the surface behind it was then: its point is on the view's ray
// through the 2x2's middle as far as that surface is, which is found from a first distance (the last frame's entry
// there or beside it; else what the last frame showed there, where that was still; else the plane of something still
// that shows near it now) by where the point at that distance was the last frame and how far the surface there was from
// that frame's eye, twice. what is there is the last frame's entry (GiNearBehindLast), or where that frame kept none,
// since it showed the surface itself there, its history and surface (newly covered, by the thing's motion or the
// view's). while the view is still that is the 2x2's own entry, or its own history as it is newly covered; while it
// moves, the entries follow their surfaces across the screen: kept only in a still view, what something moving
// uncovered while the camera moved started over, and the floor behind MovingInterior's box and the wall behind its
// sphere held a band of pixels a few frames old as long as the camera moved (the user's report, 2026-12-07: "the
// trails usually show up more clearly in those conditions"). known: the last frame's images hold its entries
static const int kGiNearBehindNearTapCount = 8;
void GiNearBehindCarry(GiData gi, int2 block, int2 extent, bool known)
{
	uint current = gi.nearFrame & 1u;
	RWTexture2D kept = gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_RW_TEXTURE + current];
	RWTexture2D keptSurfaces = gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_SURFACE_RW_TEXTURE + current];
	keptSurfaces[block] = float4(0.0, 0.0, 0.0, 0.0);
	int2 pixel = block * 2;
	ViewData view;
	if (!known || gi.nearBlend >= 1.0 || !ViewAt(pixel, view) || !(view.previousEyePosition.w > 0.0))
		return;
	bool covers = false;
	for (int pixelIt = 0; pixelIt < 4; pixelIt++)
	{
		int2 other = min(pixel + int2(pixelIt & 1, pixelIt >> 1), extent - 1);
		covers = covers || (gMainStencil.Load(int3(other, 0)) & 1u) != 0u;
	}
	if (!covers)
		return;
	int2 blocks = (extent + 1) / 2;
	float2 middle = float2(pixel) + 0.5;
	float3 eye = view.eyePosition.xyz;
	float3 direction = normalize(ShadowPosition(view, middle, 0.5) - eye);
	Texture2D lastHistory = gTextures[SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE + (current ^ 1u)];
	Texture2D lastSurfaces = gTextures[SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE + (current ^ 1u)];
	// the first distance
	float4 farLight = 0.0; // (the far light's history beside it: GiNearAccumulated)
	float range = -1.0;
	float4 light;
	float lastDistance;
	float2 packed;
	for (int besideIt = 0; besideIt < 5 && range < 0.0; besideIt++)
	{
		int2 beside = besideIt == 0 ? int2(0, 0) : int2(besideIt < 3 ? besideIt * 2 - 3 : 0, besideIt < 3 ? 0 : besideIt * 2 - 7);
		if (GiNearBehindLast(gi, float2(block + beside), blocks, light, lastDistance, packed, farLight))
			range = lastDistance;
	}
	for (int pixelIt = 0; pixelIt < 4 && range < 0.0; pixelIt++)
	{
		GiNearSurface seen = GiNearSurfaceLoad(lastSurfaces, min(pixel + int2(pixelIt & 1, pixelIt >> 1), extent - 1));
		if (seen.distance > 0.0 && seen.mark == 0.0)
			range = seen.distance;
	}
	for (int tapIt = 0; tapIt < 2 * kGiNearBehindNearTapCount && range < 0.0; tapIt++)
	{
		float angle = float(tapIt) * (6.2831853 / float(kGiNearBehindNearTapCount));
		int2 near = int2(round(middle + float2(cos(angle), sin(angle)) * (tapIt < kGiNearBehindNearTapCount ? 4.0 : 12.0)));
		ShadowSurface shown;
		if (any(near < 0) || any(near >= extent) || (gMainStencil.Load(int3(near, 0)) & 1u) != 0u || !ShadowSurfaceAt(near, view, shown))
			continue;
		float facing = dot(direction, shown.normal);
		float along = dot(shown.position - eye, shown.normal) / (abs(facing) > 1e-3 ? facing : 1.0);
		if (abs(facing) > 1e-3 && along > 0.0)
			range = along;
	}
	if (range < 0.0)
		return;
	bool found = false;
	float3 normal = 0.0;
	float frames = 0.0;
	bool entry = false;
	float off = 0.0;
	for (int stepIt = 0; stepIt < 3; stepIt++)
	{
		float3 position = eye + direction * range;
		float4 clip = mul(view.previousViewProjection, float4(position, 1.0));
		found = false;
		if (clip.w <= 0.0)
			break;
		float2 at = PixelHistoryAt(view, clip);
		float expected = distance(position, view.previousEyePosition.xyz);
		entry = GiNearBehindLast(gi, (at - 0.5) * 0.5, blocks, light, lastDistance, packed, farLight);
		if (!entry)
		{
			int2 tap = int2(round(at));
			if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
				break;
			GiNearSurface seen = GiNearSurfaceLoad(lastSurfaces, tap);
			light = lastHistory.Load(int3(tap, 0));
			if (GiNearAccumulated(gi))
				farLight = gRWTextures[SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE + (current ^ 1u)][tap];
			if (!(seen.distance > 0.0 && seen.mark == 0.0 && light.a >= 0.0))
				break;
			lastDistance = seen.distance;
			normal = seen.normal;
			frames = seen.frames;
		}
		found = true;
		off = lastDistance - expected;
		range += off;
	}
	// (not where the surface found is not where the ray meets it: another one's, past an edge of it)
	if (!found || abs(off) > 0.01 * range)
		return;
	kept[block] = min(light, 65504.0);
	if (GiNearAccumulated(gi))
		gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_FAR_RW_TEXTURE + current][block] = min(farLight, 65504.0);
	keptSurfaces[block] = float4(entry ? float2(range, packed.y) : GiNearBehindPack(range, normal, frames, gi.nearFrame), 0.0, 0.0);
}

// GI Near Behind: each 2x2's entry of what a moving thing covers, made from the last frame's (GiNearBehindCarry), a
// thread a 2x2. before GI Near Temporal, which gives the last frame's entries back to what the thing uncovers
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiNearBehind(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	GiData gi = GiClip(0);
	uint2 extent;
	gRWTextures[SHADER_TYPES_GI_NEAR_HISTORY_RW_TEXTURE + (gi.nearFrame & 1u)].GetDimensions(extent.x, extent.y);
	int2 block = int2(dispatchThreadId.xy);
	if (any(block * 2 >= int2(extent)))
		return;
	uint behindBits = gi.nearGather & (SHADER_TYPES_GI_NEAR_GATHER_BEHIND | SHADER_TYPES_GI_NEAR_GATHER_BEHIND_KNOWN);
	GiNearBehindCarry(gi, block, int2(extent), behindBits == (SHADER_TYPES_GI_NEAR_GATHER_BEHIND | SHADER_TYPES_GI_NEAR_GATHER_BEHIND_KNOWN));
}

// the near field over frames (GI Near Temporal; GiData::nearTemporal), per pixel of the pre-pass's depth: the frame's
// filtered rays upsampled from the traced pixels around (GiNearUpsample), blended into what the last frame's history
// holds where the pixel's point was then (by the view's last view projection, ViewData::previousViewProjection, the
// jitters taken out: see PixelHistoryAt), by GiData::nearBlend (1 where there is no history, or the frames are off: the
// frame's alone). the history is bilinear over the 4 pixels around that place, each only if its point was as far from
// the last frame's eye as this pixel's is now (within a fifth of a percent and the depth two pixels make along the
// surface: else it saw something else there, revealed or moved) and its normal within 25 degrees, else the 3x3 around
// that are (see PixelHistory); what moves (the main depth's stencil) by its own motion (the pre-pass's), from the pixels
// of what moved alone and the rest from the rest's alone (the surfaces' mark), so neither ghosts. the frame's
// history and its pixels' surfaces (distance and normal, as the emitters', and whether it moves) go to the images the frame's parity says
// (SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE). per pixel rather than per traced pixel, as the
// emitters' (see ComputeEmitterTemporal): under temporal upscaling's jitter, the pixels upsampled from a traced pixel at
// an edge changed as a block, which the upscaler passed on (the near field's light alone, the indirect diffuse debug view
// with SPEEDO_GI_NEAR_SHOW=1, at the user's San Miguel pose 7.6715,4.3834,1.7963,-22.087,-88.462 at performance, a
// stride of 4 and resolution 64: 870 pixels a frame changed by more than 32 of 255, 447 per pixel; by more than 64, 200
// and 41)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeGiNearTemporal(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	GiData gi = GiClip(0);
	uint current = gi.nearFrame & 1u;
	RWTexture2D history = gRWTextures[SHADER_TYPES_GI_NEAR_HISTORY_RW_TEXTURE + current];
	RWTexture2D surfaces = gRWTextures[SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_RW_TEXTURE + current];
	uint2 extent;
	history.GetDimensions(extent.x, extent.y);
	int2 pixel = int2(dispatchThreadId.xy);
	if (any(pixel >= int2(extent)))
		return;
	// (what a moving thing covers keeps its history, GI Near Behind's: given back below, where the last frame's images
	// hold it)
	uint behindBits = gi.nearGather & (SHADER_TYPES_GI_NEAR_GATHER_BEHIND | SHADER_TYPES_GI_NEAR_GATHER_BEHIND_KNOWN);
	bool behind = behindBits == (SHADER_TYPES_GI_NEAR_GATHER_BEHIND | SHADER_TYPES_GI_NEAR_GATHER_BEHIND_KNOWN);
	ViewData view;
	ShadowSurface surface;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, surface))
	{
		history[pixel] = kGiNearUnknown;
		if (GiNearAccumulated(gi))
		{
			gRWTextures[SHADER_TYPES_GI_NEAR_SHOWN_RW_TEXTURE + current][pixel] = kGiNearUnknown;
			gRWTextures[SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE + current][pixel] = kGiNearUnknown;
		}
		surfaces[pixel] = float4(-1.0, 0.0, 0.0, 0.0);
		return;
	}
	float3 toEye = view.eyePosition.xyz - surface.position;
	bool accumulated = GiNearAccumulated(gi);
	float own;
	GiNearUpsampled upsampled;
	float4 now;
	if (accumulated)
	{
		upsampled = GiNearUpsampleBoth(pixel, surface, view, int(max(gi.nearStride, 1u)), GiNearOffset(gi));
		now = upsampled.now;
		own = upsampled.own;
	}
	else
		now = GiNearUpsample(pixel, surface, view, int(max(gi.nearStride, 1u)), GiNearOffset(gi), own);
	// the frames the history holds (the gather's: as much as this one is of the pixel's own surface, see below)
	float count = gi.nearGather != 0u ? max(own, 0.02) : 1.0;
	float4 result = now;
	bool fresh = true;
	float4 kept = 0.0;
	float prior = 0.0;
	float movedPixelCount = 0.0;
	bool shownKnown = false; // (what the last frame showed, and the far light's history: GiNearAccumulated)
	float4 shownKept = 0.0;
	bool farKnown = false;
	float4 keptFar = 0.0;
	bool moves = (gMainStencil.Load(int3(pixel, 0)) & 1u) != 0u;
	float4 clip = mul(view.previousViewProjection, float4(surface.position, 1.0));
	if (now.a >= 0.0 && gi.nearBlend < 1.0 && view.previousEyePosition.w > 0.0 && clip.w > 0.0)
	{
		float2 at = PixelHistoryAt(view, clip);
		float expected = distance(surface.position, view.previousEyePosition.xyz);
		float tolerance = GiNearHistoryTolerance(surface, view, expected, moves);
		// what moves by where its point was (the pre-pass's motion, as temporal upscaling reprojects it), from the pixels
		// of what moved last frame alone (their surfaces' mark, below), within half its distance (where it was isn't
		// known, only where it showed: MovingInterior's sphere comes 7.5 cm nearer a frame at 60 frames a second, a
		// quarter of its distance 30 cm from the lens; within a tenth, it lost its history under 75 cm, grainy patches as
		// it passed the camera).
		// it took none, and its near field was the frame's rays alone, a sixteenth of the pixels: a blotchy light, which
		// the shading let through wherever its lookup saw its probes a little less (a tenth of it at a trust of 0.9),
		// and the sphere flickered dark in patches whenever it crossed a row of probes (the user's report, 2026-11-18)
		if (moves)
		{
			float2 was = float2(pixel) + gTextures[SHADER_TYPES_PREPASS_MOTION_TEXTURE].Load(int3(pixel, 0)).xy;
			// (how far its own motion took it over the frame, the view's taken out)
			movedPixelCount = length(was - at);
			at = was;
		}
		Texture2D last = gTextures[SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE + (current ^ 1u)];
		Texture2D lastSurfaces = gTextures[SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE + (current ^ 1u)];
		float weights;
		float held;
		// (and with the rays accumulated first, what the last frame showed and the far light's history, the latter where the
		// near light's is the pixel's own)
		float4 total = GiNearHistories(last, lastSurfaces, gRWTextures[SHADER_TYPES_GI_NEAR_SHOWN_RW_TEXTURE + (current ^ 1u)],
			gRWTextures[SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE + (current ^ 1u)], accumulated, view, at, expected, tolerance, surface.normal,
			moves ? 1.0 : 0.0, weights, held, shownKnown, shownKept, farKnown, keptFar);
		// the frame blended in by 1 over the frames the history holds, at least the blend, or while the view is still and
		// nothing may change its light the still blend (GiData::nearStillBlend), as the emitters' light (see
		// ComputeEmitterTemporal): a mean of the last 16 frames' rays never settles, and what was left of their noise
		// wandered at the pace the frames replaced it, the light in a lit window's opening never still (the user's pose over
		// Bistro's facades, 724.7479,659.6074,-2775.4233,-21.034,93.844 at 02:14)
		// and a frame far brighter than what the history holds taken as at most a few times that (HistoryFireflyClamp, as
		// the emitters' light): a traced pixel's ray of the frame that meets what is bright, the voxels by a lit window's
		// interior from a window frame's side across the opening, is a sixteenth of what the pixels around take (at a
		// stride of 4), and faded over the history's 16 frames: white fireflies along the window frames at night (the
		// same pose)
		if (weights > 1e-3)
		{
			kept = total / weights;
			prior = held / weights;
			fresh = false;
		}
		// (what a moving thing uncovers takes back the history its surface held when the thing covered it, kept beside the
		// history then and carried along with its surface since (GiNearBehindCarry), holding the frames it held less its
		// age's share of
		// kGiNearBehindFrameCount: while covered, the pixel's history was the thing's, so uncovered it started over, and
		// behind the thing lay a trail of pixels a few frames old, as noisy as their few rays, where all around held
		// 64 frames or more: behind MovingInterior's sphere, the user's poses -1.0066,1.9512,-1.5912,16.883,-237.796 and
		// 4.4148,1.0595,-0.8283,4.678,-102.493. the last frame's entry of the 2x2 its point was in then, or where that is
		// another surface's (along an edge, whose pixels otherwise stayed new, specks along it) the first of its surface
		// among the three 2x2s on that side)
		if (fresh && !moves && behind)
		{
			int2 was = int2(round(at));
			int2 toward = (was & 1) * 2 - 1;
			for (int blockIt = 0; blockIt < 4 && fresh; blockIt++)
			{
				int2 block = (was >> 1) + toward * int2(blockIt & 1, blockIt >> 1);
				if (any(block < 0) || any(block * 2 >= int2(extent)))
					continue;
				float age;
				GiNearSurface covered =
					GiNearBehindUnpack(gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_SURFACE_RW_TEXTURE + (current ^ 1u)][block].xy, gi.nearFrame, age);
				if (!(covered.distance > 0.0 && abs(covered.distance - expected) <= tolerance && dot(covered.normal, surface.normal) >= 0.9 &&
						age >= 1.0 && age <= kGiNearBehindFrameCount))
					continue;
				kept = gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_RW_TEXTURE + (current ^ 1u)][block];
				if (accumulated)
				{
					keptFar = gRWTextures[SHADER_TYPES_GI_NEAR_BEHIND_FAR_RW_TEXTURE + (current ^ 1u)][block];
					farKnown = keptFar.a >= 0.0;
				}
				prior = covered.frames * (1.0 - age / kGiNearBehindFrameCount);
				fresh = false;
			}
		}
		// (what came into view past the last frame's edge: the history of the pixel as far inside as it is past, where that
		// is on the same surface, holding kGiNearEdgeHeldShare of the frames it held by the share of the pixels that are,
		// so that each frame's strip goes on from the one before it and its own rays take over. from its own frame alone,
		// each strip started from another frame's noise, the filter's wide while the view moves, and the strips stood
		// apart as bands along the edge, fading as their frames grew: the user's pose in the classroom,
		// -0.3639,1.3453,-1.0646,-17.746,39.820, turning. holding at most 8 frames, what came into view after the turn
		// began went to the frames' light 8 times as fast as what was in view before, which held 64, and the place the
		// turn began stood as a line; and on thin geometry, the lamps, where one of the pixels along the edge was on its
		// surface, that one's row went out with the turn, streaks along it)
		float2 low = view.viewport.xy + kGiNearEdgeInsetPixelCount;
		float2 high = view.viewport.xy + view.viewport.zw - 1.0 - kGiNearEdgeInsetPixelCount;
		float2 inside = clamp(at, low, high);
		// (not where the rays were accumulated first, GiNearAccumulated: the filter's taps by their frames give what comes
		// into view the light of what was in view beside it)
		if (fresh && !moves && any(inside != at) && !accumulated)
		{
			// (the mean of kGiNearEdgeTapCount pixels along the edge, kGiNearEdgeTapPixelCount apart: the one pixel inward
			// alone carried its row's light out with the turn, streaks along it)
			float2 inward = inside - at;
			float2 along = normalize(float2(-inward.y, inward.x));
			float4 sum = 0.0;
			float sumWeights = 0.0;
			float sumHeld = 0.0;
			float sumThere = 0.0;
			int stride = int(max(gi.nearStride, 1u));
			int2 first = GiNearOffset(gi);
			[loop]
			for (int tapIt = 0; tapIt < kGiNearEdgeTapCount; tapIt++)
			{
				float spread = (float(tapIt) - 0.5 * float(kGiNearEdgeTapCount - 1)) * kGiNearEdgeTapPixelCount;
				int2 other = int2(round(float2(pixel) + inward + along * spread));
				// (its point by the depth there, on the pixel's plane, and the last frame's history at the pixel nearest where it
				// was, if that saw a point as far and facing the same way: GiNearHistory and ShadowSurfaceAt a second time,
				// the kernel's code alone took GI Near Temporal from 1.12 ms to 1.29 a frame still there at 2560x1440 balanced)
				if (any(float2(other) < low) || any(float2(other) > high))
					continue;
				float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(other, 0)).r;
				if (depth <= 0.0)
					continue;
				float3 position = ShadowPosition(view, float2(other), depth);
				float4 besideClip = mul(view.previousViewProjection, float4(position, 1.0));
				if (abs(dot(position - surface.position, surface.normal)) >= kGiNearEdgePlanePixelCount * surface.metersPerPixel || besideClip.w <= 0.0)
					continue;
				int2 tap = int2(round(PixelHistoryAt(view, besideClip)));
				if (any(float2(tap) < view.viewport.xy) || any(float2(tap) >= view.viewport.xy + view.viewport.zw))
					continue;
				float4 value = last.Load(int3(tap, 0));
				GiNearSurface seen = GiNearSurfaceLoad(lastSurfaces, tap);
				if (value.a < 0.0 || seen.distance < 0.0 || seen.mark != 0.0 || abs(seen.distance - distance(position, view.previousEyePosition.xyz)) > tolerance ||
					dot(seen.normal, surface.normal) < 0.9)
					continue;
				// (and this frame's light at the traced pixel nearest it, if that is on the pixel's plane too: see
				// GiNearEdgeChange)
				float4 there = GiNearTracedOnPlane(other, surface, view, stride, first);
				if (there.a < 0.0)
					continue;
				sum += value;
				sumWeights += 1.0;
				sumHeld += seen.frames;
				sumThere += EmitterLuminance(there.rgb);
			}
			if (sumWeights > 1e-3)
			{
				// (scaled by how this frame's light changes from there to the pixel, GiNearEdgeChange, holding no more frames
				// than that change is known for at the distance, GiNearEdgeHeldCount: taken as it was, each frame's strip took
				// the one before's, which had taken the one before that's, so the light at the edge as the turn began went out
				// over everything that came into view after it, and the still frames after it took long to outweigh it, a
				// bright arc down the floor from the sunlit floor by a pillar's foot after the view pitched down in Sponza's
				// corridor, the user's report; held only as far as it agreed with the pixel's own light this frame, the frame's
				// noise decided where, and the strips stood apart in blocks)
				kept = sum / sumWeights;
				kept.rgb *= GiNearEdgeChange(EmitterLuminance(now.rgb), sumThere / sumWeights, view.exposure);
				prior = kGiNearEdgeHeldShare * (sumWeights / float(kGiNearEdgeTapCount)) * sumHeld / sumWeights;
				prior = min(prior, GiNearEdgeHeldCount(length(inward), float(GiNearReach(gi, view))));
				fresh = false;
			}
		}
	}
	result = now;
	if ((gi.nearGather & SHADER_TYPES_GI_NEAR_GATHER_REFERENCE) != 0u)
	{
		// (the path traced reference: the mean of every frame's sample since the view held still, each weighing the same
		// and none clamped, to kGiNearReferenceFrameCount of them; started over by a frame that moves the view. what an
		// animation moves with the rest: its mean is of the poses the frames showed, so the animation is to be paused)
		bool still = !fresh && EmitterViewStill(view);
		count = still ? min(prior + 1.0, kGiNearReferenceFrameCount) : 1.0;
		if (still)
			result = lerp(kept, now, 1.0 / count);
	}
	else if (!fresh)
	{
		// (what moves by the still blend too, which is the blend's own until the model's pose has stayed as it was, see
		// GiData::nearStillBlend: a paused thing's light is as still as a wall's. while it moves, by no more frames than
		// its own motion takes to carry it the filter's reach, kGiNearMovingFrameCount's worth of its rays at least
		// (GiNearMovingFrameCount): the history follows its surface, so
		// what it holds is the light of where the surface was over its frames. MovingInterior's sphere crossing the room at
		// 23 pixels a frame at 2560x1440 was as dark as where it had been a second before, and the turning box it passed
		// in front of kept the sphere's shade on what the sphere hadn't covered, a step across its faces along the
		// sphere's outline where it met what was uncovered and started over)
		// (nor by more frames than the clouds' shadow takes to change at the surface, as the wind takes it over it:
		// CloudShadowFrames)
		float least = GiNearLeastBlend(gi, view, surface.position, moves, movedPixelCount);
		// (the gather's frames count by how much of the frame is the pixel's own surface's, GiNearUpsample's own: its rays
		// move over the pixels, GiNearOffset, so a pixel between surfaces, whose neighbours' light is another surface's,
		// keeps what the frames with rays of its own gave it)
		float sample = gi.nearGather != 0u ? max(own, 0.02) : 1.0;
		count = min(max(prior, gi.nearGather != 0u ? 0.02 : 1.0) + sample, 1.0 / least);
		if (!accumulated)
			result = lerp(kept, float4(HistoryFireflyClamp(now.rgb, kept.rgb, view.exposure), now.a), max(sample / count, least * sample));
	}
	// (where the rays were accumulated first, GiNearAccumulated: the histories from the rays as the rays' pass blended
	// them, unfiltered, the pixel's own by the change at the traced pixels around, by its own frames; under
	// kGiNearYoungFrameCount frames, and where it holds none, the traced pixels' around in its place. what the filter made
	// of them goes to the main pass alone, blended into what the last frame showed)
	if (accumulated && now.a >= 0.0)
	{
		float4 resultFar = kGiNearUnknown;
		if (upsampled.known)
		{
			float4 light = upsampled.accumulated;
			float4 change = upsampled.change - kept * upsampled.noHistoryShare;
			float4 lightFar = upsampled.accumulatedFar;
			float4 changeFar = upsampled.changeFar - keptFar * upsampled.noHistoryShareFar;
			resultFar = lightFar;
			if (fresh)
				result = light;
			else
			{
				float least = GiNearLeastBlend(gi, view, surface.position, moves, movedPixelCount);
				float sample = max(own, 0.02);
				float rate = max(sample / count, least * sample);
				float taken = max(saturate(1.0 - prior / kGiNearYoungFrameCount), kGiNearSpreadShare);
				result = lerp(kept + rate * change, light, taken);
				if (farKnown)
					resultFar = lerp(keptFar + rate * changeFar, lightFar, taken);
			}
			result = float4(max(result.rgb, 0.0), saturate(result.a));
			resultFar = float4(max(resultFar.rgb, 0.0), saturate(resultFar.a));
		}
		gRWTextures[SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE + current][pixel] = resultFar;
		gRWTextures[SHADER_TYPES_GI_NEAR_SHOWN_RW_TEXTURE + current][pixel] = shownKnown ? lerp(shownKept, now, max(kGiNearShownBlend, 1.0 / (prior + 1.0))) : now;
	}
	else if (accumulated)
	{
		gRWTextures[SHADER_TYPES_GI_NEAR_SHOWN_RW_TEXTURE + current][pixel] = kGiNearUnknown;
		gRWTextures[SHADER_TYPES_GI_NEAR_FAR_HISTORY_RW_TEXTURE + current][pixel] = kGiNearUnknown;
	}
	history[pixel] = result;
	surfaces[pixel] = float4(GiNearSurfacePack(length(toEye), surface.normal, count, moves), 0.0, 0.0);
}

// what the near field's rays gathered at the main pass's opaque fragment's pixel (over frames, its history there, whose
// surface the fragment is: see ComputeGiNearTemporal), kGiNearUnknown where it has none (other fragments, or no ray)
float4 GiNearAtFragment()
{
	if (!gFragmentGiNear)
		return kGiNearUnknown;
	// (what the filter made of the accumulated rays, steadied over frames: GiNearAccumulated, kGiNearShownBlend)
	if (GiNearAccumulated(GiClip(0)))
		return gTextures[SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE + (GiClip(0).nearFrame & 1u)].Load(int3(gFragmentPixel, 0));
	return gTextures[SHADER_TYPES_GI_NEAR_HISTORY_TEXTURE + (GiClip(0).nearFrame & 1u)].Load(int3(gFragmentPixel, 0));
}

// the weight of a volume's lookup (GiSample::last.w, how much its voxels see of the probes around them) from which it is
// taken whole where the near field's light stands in for it (GiLookupTrust): where the lookups see their probes it is a
// half or more (92 to 97% of the pixels at Sponza's, Bistro's and salle_de_bain's poses), and where they barely do under a
// tenth; between, almost none
static const float kGiNearTrustedWeight = 0.2;

// how far a volume's lookup is to be taken where the near field's light can stand in for it: by its weight, none where it
// sees no probe. normalized by its weight, a lookup that barely sees one probe takes all of that probe's light: on the
// floor in front of Sponza's curtains, which hang a few centimetres over it (the user's pose
// -3.0027,0.2878,2.2588,9.549,338.778), the voxels beside the hem barely see the probes beyond it, in the sunlit
// courtyard, and lit the floor along it in jagged white patches, which the gold strip at the curtains' foot reflected
float GiLookupTrust(GiSample sample)
{
	return sample.valid ? saturate(sample.last.w / kGiNearTrustedWeight) : 0.0;
}

// and of something moving's surface (GiSurfaceBias's moving), from a tenth of that weight: its voxels and the air's beside
// it hold the probes' light alone, at the probes' weight (their facing's 4th power, about a tenth where they see it
// well), where a still surface's hold the cache's at its confidence, 1 once settled; a probe hidden counts a thousandth.
// by the still surfaces' line, MovingInterior's sphere was half the near field's light over its outer third (flat, the
// volume's along its rays' ends: 96 of 255 where the lookup's shading along its normal held 38 to 60), by a share that
// changed every frame with where it stood among the voxels: its rim 59, 57 and 45 in three frames at 60 a second,
// dark rings and patches flickering over it (the user's report, 2026-11-18); the lookup alone held 38, 37, 38
static const float kGiNearTrustedMovingWeight = 0.02;

float GiLookupTrust(GiSample sample, bool moving)
{
	return sample.valid ? saturate(sample.last.w / (moving ? kGiNearTrustedMovingWeight : kGiNearTrustedWeight)) : 0.0;
}

// the main pass's opaque fragments' diffuse indirect light (see Shade): the volume's lookup (indirect, -1 outside the
// clips; trust: how far it is to be taken, GiLookupTrust) where no other surface is nearer than a contact
// (GiData::nearContact), what the near field's rays gathered (near, GiNearAtFragment) where all of them are, between them
// by the power of the share of the rays that met no contact (GiData::nearPower), which is times the trust of the traced
// pixels' lookups around (see GiNearRay). the floor in front of a curtain over a gap of a few centimetres isn't at a
// contact, a tenth of its rays meeting the curtain, and kept the lookup's light; the lookup's second try
// (GiSampleSurface's retry, twice as far off the surface), where the first saw no probe, found the voxels lit from the
// courtyard there: where the near field's light is, it stands in for that instead (see Shade). by the fragment's own
// trust alone, the region where the lookups fail kept its outline, a staircase of voxels, where a lookup's weight jumps
// from 0 to a tenth
float3 GiNearIrradiance(float4 near, float3 indirect, float trust)
{
	if (near.a < 0.0 || indirect.x < 0.0)
		return indirect;
	uint show = gGi[gPushConstants.frameIndex][0].nearShow;
	if (show == 1u || show == 3u || show == 4u)
		return near.rgb;
	if (show == 2u)
		return float3(pow(saturate(near.a), 2.2));
	return lerp(near.rgb, indirect, pow(saturate(near.a), gGi[gPushConstants.frameIndex][0].nearPower) * trust);
}
