// the fog's near volume (docs/volumetrics-plan.md, step 3; SHADER_TYPES_FOG_VOLUME_*, AerialPerspectiveData::fogReach):
// the fog between the eye and the scene's reach, in cells finer than the aerial perspective's, each lit on its own at a
// point of it every frame and kept over frames (ComputeFogScattering), then summed along each cell's ray
// (ComputeFogIntegrate) into what the fog scatters toward the eye up to each slice and what it lets through, which
// AerialPerspectiveAt takes before the aerial perspective's volume (whose fog starts at the reach), as volumetric fog
// is made in Frostbite (Hillaire 2015) and Unreal (Wronski 2014). the aerial perspective's volume, a ray marched per cell
// of 160x90 with its lights at each slice's middle, had the lamps' light in the fog no nearer than a slice's length (2 m at
// 10 m) and every pick of the emitters' at the same point: no halo about a lamp, and the picks' colours in dots over
// Bistro's night fog. a part of shaders.slang, which includes it after aerialperspective.slang

// the slice (fractional, 0 at the eye, SHADER_TYPES_FOG_VOLUME_SLICE_COUNT - 1 at the reach) of a distance from the eye
// (meters) in a view's volume that goes reach meters, and back: about _KNEE meters apart near the eye, and in proportion
// to the distance past it, as the cells across grow
float FogVolumeRate(float reach)
{
	return log(max(reach, 1e-3) / SHADER_TYPES_FOG_VOLUME_KNEE + 1.0) / float(SHADER_TYPES_FOG_VOLUME_SLICE_COUNT - 1u);
}

float FogVolumeSlice(float meters, float reach)
{
	return log(max(meters, 0.0) / SHADER_TYPES_FOG_VOLUME_KNEE + 1.0) / FogVolumeRate(reach);
}

float FogVolumeDistance(float slice, float reach)
{
	return SHADER_TYPES_FOG_VOLUME_KNEE * (exp(slice * FogVolumeRate(reach)) - 1.0);
}

// what the fog's near volume holds at what a pixel sees a distance from the eye (meters): at local, its place in its view's
// viewport (0 to 1), of the view index'th volume; past its reach, the whole of it. light: what the fog scatters toward the
// eye up to it, transmittance: what it lets through of it. nothing where it isn't made
void FogVolumeAt(AerialPerspectiveData data, float2 local, uint viewIndex, float meters, out float3 light, out float transmittance)
{
	light = 0.0;
	transmittance = 1.0;
	if (data.fogVolume == 0u)
		return;
	float reach = data.fogReach[min(viewIndex, 3u)];
	if (reach <= 0.0)
		return;
	float slice = FogVolumeSlice(min(meters, reach), reach);
	float depth = float(SHADER_TYPES_FOG_VOLUME_SLICE_COUNT * SHADER_TYPES_SPLIT_VIEW_COUNT);
	float3 uvw = float3(saturate(local), (float(viewIndex * SHADER_TYPES_FOG_VOLUME_SLICE_COUNT) + slice + 0.5) / depth);
	float4 stored = gFogVolume.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], uvw, 0.0);
	light = stored.rgb;
	transmittance = stored.a;
}

// the fog over the backdrop along a pixel's ray (ray, from the eye): the near volume's to its reach, then the fog past it
// in closed form (FogToSky, from where the ray leaves the volume)
void FogToSkyFromEye(AerialPerspectiveData data, ViewData view, uint viewIndex, float2 local, float3 ray, out float3 light, out float3 transmittance)
{
	float3 nearLight;
	float nearTransmittance;
	FogVolumeAt(data, local, viewIndex, SHADER_TYPES_FOG_VOLUME_FAR, nearLight, nearTransmittance);
	float reach = data.fogVolume != 0u ? data.fogReach[min(viewIndex, 3u)] : 0.0;
	FogToSky(data, ray, view.eyePosition.y + ray.y * (reach / data.metersPerUnit), light, transmittance);
	light = nearLight + nearTransmittance * light;
	transmittance *= nearTransmittance;
}

// how far the pixels of a cell of the near volume see (gFogScatteringImages[AerialPerspectiveData::historySlot]'s first
// slice, the eye's, which holds no fog: its a, in meters along the rays, the farthest of them; past the reach where
// nothing was drawn): a thread per cell and view, the main depth's farthest over the cell's pixels, at the cell's corners
// (the farthest of the rays there). ComputeFogScattering lights the cells past what their pixels and their neighbours'
// see (which a pixel's lookup blends) by the light around alone: nothing in front of the eye shows them but the rays
// that take the air past a surface as the eye's ray's farther (AerialPerspectiveBetween)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeFogCull(uint3 id : SV_DispatchThreadID)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	if (id.x >= SHADER_TYPES_FOG_VOLUME_WIDTH || id.y >= SHADER_TYPES_FOG_VOLUME_HEIGHT || id.z >= data.viewCount)
		return;
	ViewData view = gViewData[frameIndex][id.z];
	float2 size = float2(SHADER_TYPES_FOG_VOLUME_WIDTH, SHADER_TYPES_FOG_VOLUME_HEIGHT);
	float2 low = view.viewport.xy + float2(id.xy) / size * view.viewport.zw;
	float2 high = view.viewport.xy + float2(id.xy + 1u) / size * view.viewport.zw;
	int2 first = int2(floor(low));
	int2 last = min(int2(ceil(high)) - 1, int2(gPushConstants.framebufferWidth, gPushConstants.framebufferHeight) - 1);
	float farthest = 1.0; // depth reversed: the farthest is the smallest
	Texture2D depths = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE];
	for (int y = first.y; y <= last.y; y++)
		for (int x = first.x; x <= last.x; x++)
			farthest = min(farthest, depths.Load(int3(x, y, 0)).r);
	float reach = SHADER_TYPES_FOG_VOLUME_FAR * 2.0;
	if (farthest > 0.0)
	{
		reach = 0.0;
		for (uint cornerIt = 0; cornerIt < 4; cornerIt++)
		{
			float2 corner = float2(id.xy + uint2(cornerIt & 1u, cornerIt >> 1u)) / size * 2.0 - 1.0;
			float4 world = mul(view.inverseViewProjection, float4(corner, farthest, 1.0));
			reach = max(reach, length(world.xyz / world.w - view.eyePosition.xyz) * data.metersPerUnit);
		}
	}
	gFogScatteringImages[data.historySlot][uint3(id.xy, id.z * SHADER_TYPES_FOG_VOLUME_SLICE_COUNT)] = float4(0.0, 0.0, 0.0, reach);
}

// a cell's place over frames: its own offset (by its place, the same every frame) turned every frame along the R3
// sequence (Roberts 2018: its offsets cover the cell evenly as the frames go on), and how much of a cell's history it
// keeps each frame (AerialPerspectiveData::fogHistoryBlend)
static const float3 kFogVolumeSequence = float3(0.819172513, 0.671043529, 0.549700478);

// the emitters' candidates a block of the near volume's cells shares (see ComputeFogScattering): kFogBlockCandidateCount
// points picked down the light tree (EmitterPick) at the block's middle, each's place (xyz) and density per area there (w;
// 0 for none), its normal (xyz; w 1 where it emits both ways) and radiance, and whether a cell of the block takes them
static const uint kFogBlockCandidateCount = 16u;
groupshared float4 gFogCandidatePlaces[kFogBlockCandidateCount];
groupshared float4 gFogCandidateNormals[kFogBlockCandidateCount];
groupshared float3 gFogCandidateEmissions[kFogBlockCandidateCount];
groupshared uint gFogBlockLit;

// the near volume's cells (gFogScatteringImages[AerialPerspectiveData::historySlot]): a thread per cell and view, in blocks
// of SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE cells each way across and a slice deep, offset every frame (the dispatch a block
// wider each way across, z the views' slices, a view after another: the blocks' edges move, so that what they share isn't
// seen as their squares; a slice deep, so that a pixel's ray goes through as many blocks as slices, whose errors average
// out: blocks of 4 cells each way, 4 slices deep, sharing 8 candidates, left blotches 4 cells wide and doubled the
// frames' difference in Bistro's night fog), each the
// light the fog scatters there per meter toward the eye (rgb) and its extinction per meter (a), at a point of the cell,
// turned every frame (kFogVolumeSequence), so that the cell's history gathers its mean: the fog's medium there (the layer
// near the ground, its density by the altitude); the sky's sun's or moon's light through the atmosphere and the fog above
// (or the strongest directional light's where the physical sky doesn't light the scene), shadowed by its shadow views where
// it casts light shafts; the light around, the indirect lighting's probes' where they hold the point, else the
// environment's (FogAround); the punctual lights (FogLightsAt), their inverse square no nearer than half the cell's width;
// and an emitter point resampled by its light there from the block's kFogBlockCandidateCount (picked at the block's middle
// rather than kFogEmitterCandidateCount down the tree at every cell: those walks were 3.5 ms of 4.9 at Bistro's night fog
// at 2240x1260), shadowed by a ray through the BVHs. a cell past what its pixels and its neighbours' see (ComputeFogCull)
// takes the sun's light unshadowed and the environment's alone. the history is where the cell's middle was in the last
// frame's view, blended in by fogHistoryBlend. the first slice is the eye's, which ComputeFogCull writes
[shader("compute")]
[numthreads(SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE, SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE, 1)]
void ComputeFogScattering(uint3 id : SV_DispatchThreadID, uint3 group : SV_GroupID, uint local : SV_GroupIndex)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	// the cell this thread is, by the blocks' offset this frame, and whether it is one
	const int side = int(SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE);
	uint viewId = min(id.z / SHADER_TYPES_FOG_VOLUME_SLICE_COUNT, max(data.viewCount, 1u) - 1u);
	uint slice = id.z % SHADER_TYPES_FOG_VOLUME_SLICE_COUNT;
	uint shifts = ShadowHash(uint2(data.frame, 0x9e3779b9u));
	int2 shift = int2(shifts % uint(side), (shifts >> 8u) % uint(side));
	int2 cellId = int2(id.xy) - shift;
	bool inside = id.z / SHADER_TYPES_FOG_VOLUME_SLICE_COUNT < data.viewCount && all(cellId >= 0) &&
				  cellId.x < int(SHADER_TYPES_FOG_VOLUME_WIDTH) && cellId.y < int(SHADER_TYPES_FOG_VOLUME_HEIGHT);
	uint3 cellAt = uint3(uint2(max(cellId, 0)), viewId * SHADER_TYPES_FOG_VOLUME_SLICE_COUNT + slice);
	RWTexture3D<float4> cells = gFogScatteringImages[data.historySlot];
	float reach = data.fogReach[min(viewId, 3u)];
	// (the first slice: how far the cell's pixels see, ComputeFogCull's)
	bool lit = inside && slice > 0u && reach > 0.0;
	if (inside && slice > 0u && reach <= 0.0)
		cells[cellAt] = float4(0.0, 0.0, 0.0, 0.0);
	// (the view whose clusters the lights are found in, ClusterLights; no pixel's traced shadow mask)
	gShadingViewId = viewId;
	gFragmentShadowMask = false;
	ViewData view = gViewData[frameIndex][viewId];
	float metersPerUnit = data.metersPerUnit;
	float3 eye = view.eyePosition.xyz;
	float2 size = float2(SHADER_TYPES_FOG_VOLUME_WIDTH, SHADER_TYPES_FOG_VOLUME_HEIGHT);

	// the cell's point this frame, and the lights' picks (per cell and frame)
	uint2 place = uint2(cellAt.x + viewId * SHADER_TYPES_FOG_VOLUME_WIDTH, cellAt.y + slice * SHADER_TYPES_FOG_VOLUME_HEIGHT);
	EmitterRandom own = EmitterRandomAt(place, 0u);
	float3 offset = float3(own.Next(), own.Next(), own.Next());
	float3 jitter = frac(offset + float(data.frame % 4096u) * kFogVolumeSequence);
	EmitterRandom random = EmitterRandomAt(place, data.frame + 1u);
	float2 ndc = (float2(cellAt.xy) + jitter.xy) / size * 2.0 - 1.0;
	float3 ray = ViewRay(view, ndc);
	float start = FogVolumeDistance(max(float(slice) - 1.0, 0.0), reach);
	float end = FogVolumeDistance(float(slice), reach);
	float at = lerp(start, end, jitter.z); // meters
	float3 point = eye + ray * (at / metersPerUnit);

	// the medium (the planet's center straight below the eye: the vertical is +y), km as the sky's
	float3 origin = float3(0.0, SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(data, eye.y), 0.0);
	float3 position = origin + ray * (at * 1e-3);
	float r = length(position);
	float altitude = r - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	float extinction = FogExtinction(data, altitude) * 1e-3; // per meter

	// whether the cell is past what its pixels and its neighbours' see (ComputeFogCull)
	float seen = 0.0;
	if (lit)
	{
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				int2 neighbour = clamp(int2(cellAt.xy) + int2(x, y), int2(0, 0), int2(SHADER_TYPES_FOG_VOLUME_WIDTH, SHADER_TYPES_FOG_VOLUME_HEIGHT) - 1);
				seen = max(seen, cells[uint3(uint2(neighbour), viewId * SHADER_TYPES_FOG_VOLUME_SLICE_COUNT)].a);
			}
	}
	bool hidden = start > seen;
	bool emitters = EmittersLight();

	// the block's emitter candidates, where one of its cells takes them: picked at its middle (its cells' middle, within the
	// volume), each by a thread
	if (local == 0u)
		gFogBlockLit = 0u;
	GroupMemoryBarrierWithGroupSync();
	if (lit && !hidden && extinction > 0.0 && emitters)
		gFogBlockLit = 1u;
	GroupMemoryBarrierWithGroupSync();
	bool blockLit = gFogBlockLit != 0u;
	if (blockLit && local < kFogBlockCandidateCount)
	{
		float2 middleCell = float2(int2(group.xy * SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE) - shift) + 0.5 * float(side);
		float2 middleNdc = clamp(middleCell / size, 0.0, 1.0) * 2.0 - 1.0;
		// (cell n is between slices n - 1 and n)
		float3 middle = eye + ViewRay(view, middleNdc) * (FogVolumeDistance(float(slice) - 0.5, reach) / metersPerUnit);
		EmitterRandom pickRandom = EmitterRandomAt(uint2(group.x + group.y * 1024u, group.z * kFogBlockCandidateCount + local), data.frame + 2u);
		float probability;
		uint triangle = EmitterPick(pickRandom, middle, float3(0.0), probability);
		float2 barycentrics = EmitterBarycentrics(pickRandom);
		gFogCandidatePlaces[local] = float4(0.0);
		if (triangle != ~0u && probability > 0.0)
		{
			EmitterPoint candidate = EmitterPointAt(triangle, barycentrics);
			gFogCandidatePlaces[local] = float4(candidate.position, probability / max(candidate.area, 1e-30));
			gFogCandidateNormals[local] = float4(candidate.normal, candidate.doubleSided ? 1.0 : 0.0);
			gFogCandidateEmissions[local] = candidate.emission;
		}
	}
	GroupMemoryBarrierWithGroupSync();
	if (!lit)
		return;

	// the sky's sun's or moon's light, or the directional light's (see ComputeAerialPerspective), and the light around
	float3 sun = data.sun.xyz;
	float muSun = dot(position / r, sun);
	SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	float3 sunLight = data.skyLighting != 0u
						  ? SkyTransmittance(gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], linear, r, muSun) * SkySunVisible(position, sun)
						  : data.airColor.rgb;
	sunLight *= exp(-FogDepthToSky(data, altitude, muSun));
	float4 cell = float4(0.0, 0.0, 0.0, extinction);
	if (extinction > 0.0 && hidden)
	{
		float3 light = sunLight * (SkyCornetteShanksPhase(dot(ray, sun), data.fogScattering.w) * data.sun.w) + FogAround(gEnvironment[0], ray, data.fogForwardShare);
		cell.rgb = min(data.fogScattering.rgb * (extinction * light), 60000.0);
	}
	else if (extinction > 0.0)
	{
		if (data.shaftLight != SHADER_TYPES_NO_SHADOW && any(sunLight > 0.0))
			sunLight *= AerialPerspectiveShadow(data.shaftLight, point);
		float3 light = sunLight * (SkyCornetteShanksPhase(dot(ray, sun), data.fogScattering.w) * data.sun.w);
		float4 ambient = AerialPerspectiveAmbient(point);
		light += ambient.rgb + (1.0 - ambient.a) * FogAround(gEnvironment[0], ray, data.fogForwardShare);
		// the lights', no nearer than half the cell's width
		float width = length(ViewRay(view, ndc + float2(2.0 / size.x, 0.0)) - ray) * at;
		float nearest = 0.5 * max(width, 1e-3) / metersPerUnit;
		light += FogLightsAt(data, point, ray, nearest * nearest, random);
		// the emitters': a point of the block's candidates, resampled by its light here (its luminance over its density at
		// the block's middle), shadowed
		if (blockLit)
		{
			float total = 0.0;
			uint chosen = ~0u;
			float chosenTarget = 0.0;
			float3 chosenLight = 0.0;
			float3 chosenToPoint = 0.0;
			float chosenSpan = 0.0;
			for (uint candidateIt = 0; candidateIt < kFogBlockCandidateCount; candidateIt++)
			{
				float4 candidatePlace = gFogCandidatePlaces[candidateIt];
				if (!(candidatePlace.w > 0.0))
					continue;
				EmitterPoint candidate;
				candidate.position = candidatePlace.xyz;
				candidate.normal = gFogCandidateNormals[candidateIt].xyz;
				candidate.doubleSided = gFogCandidateNormals[candidateIt].w > 0.5;
				candidate.emission = gFogCandidateEmissions[candidateIt];
				candidate.area = 0.0;
				float3 toPoint;
				float span;
				float geometry = EmitterGeometry(point, float3(0.0), candidate, nearest * nearest, toPoint, span);
				float3 candidateLight = candidate.emission * (geometry * SkyCornetteShanksPhase(dot(ray, toPoint), data.fogScattering.w));
				float target = EmitterLuminance(candidateLight);
				float weight = target / candidatePlace.w;
				total += weight;
				if (weight > 0.0 && random.Next() * total < weight)
				{
					chosen = candidateIt;
					chosenTarget = target;
					chosenLight = candidateLight;
					chosenToPoint = toPoint;
					chosenSpan = span;
				}
			}
			if (chosen != ~0u && ShadowOccluder(point, chosenToPoint, chosenSpan * 0.999, gEmitterData[frameIndex][0].movingBvh != 0u) < 0.0)
				light += chosenLight * (total / (float(kFogBlockCandidateCount) * chosenTarget));
		}
		cell.rgb = min(data.fogScattering.rgb * (extinction * light), 60000.0);
	}

	// the history: where the cell's middle was in the last frame's view
	if (data.fogHistory != 0u && view.previousEyePosition.w > 0.0)
	{
		float3 middle = eye + ViewRay(view, (float2(cellAt.xy) + 0.5) / size * 2.0 - 1.0) * (FogVolumeDistance(float(slice) - 0.5, reach) / metersPerUnit);
		float4 clip = mul(view.previousViewProjection, float4(middle, 1.0));
		float previousReach = data.fogPreviousReach[min(viewId, 3u)];
		if (clip.w > 0.0 && previousReach > 0.0)
		{
			float2 uv = clip.xy / clip.w * 0.5 + 0.5;
			float previousSlice = FogVolumeSlice(length(middle - view.previousEyePosition.xyz) * metersPerUnit, previousReach);
			if (all(uv >= 0.0) && all(uv <= 1.0) && previousSlice <= float(SHADER_TYPES_FOG_VOLUME_SLICE_COUNT - 1u))
			{
				// (the cells' middles: cell n's is slice n - 0.5; the first, the eye's, left out)
				float last = clamp(previousSlice, 0.5, float(SHADER_TYPES_FOG_VOLUME_SLICE_COUNT) - 1.5);
				float depth = float(SHADER_TYPES_FOG_VOLUME_SLICE_COUNT * SHADER_TYPES_SPLIT_VIEW_COUNT);
				float3 uvw = float3(uv, (float(viewId * SHADER_TYPES_FOG_VOLUME_SLICE_COUNT) + last + 1.0) / depth);
				float4 kept = gFogScattering[data.historySlot ^ 1u].SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], uvw, 0.0);
				cell = lerp(cell, kept, data.fogHistoryBlend);
			}
		}
	}
	cells[cellAt] = cell;
}

// the near volume (gFogVolumeImage): a thread per cell of a view's viewport (z the view), summing its cells along its ray
// from the eye, each's light constant over its slice and its transmittance exponential (Hillaire 2015's integration): what
// reaches the eye from up to each slice (rgb) and what the fog lets through up to it (a)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeFogIntegrate(uint3 id : SV_DispatchThreadID)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	if (id.x >= SHADER_TYPES_FOG_VOLUME_WIDTH || id.y >= SHADER_TYPES_FOG_VOLUME_HEIGHT || id.z >= data.viewCount)
		return;
	uint first = id.z * SHADER_TYPES_FOG_VOLUME_SLICE_COUNT;
	float reach = data.fogReach[min(id.z, 3u)];
	Texture3D<float4> cells = gFogScattering[data.historySlot];
	float3 light = 0.0;
	float transmittance = 1.0;
	float previous = 0.0;
	gFogVolumeImage[uint3(id.xy, first)] = float4(light, transmittance);
	for (uint slice = 1; slice < SHADER_TYPES_FOG_VOLUME_SLICE_COUNT; slice++)
	{
		float distance = FogVolumeDistance(float(slice), reach);
		float length = distance - previous;
		float4 cell = cells.Load(int4(id.xy, first + slice, 0));
		float through = exp(-cell.a * length);
		// (where it lets nearly all through, the light over the length: 1 - through rounds to nothing)
		light += transmittance * (cell.a * length > 1e-4 ? cell.rgb * ((1.0 - through) / cell.a) : cell.rgb * length);
		transmittance *= through;
		gFogVolumeImage[uint3(id.xy, first + slice)] = float4(light, transmittance);
		previous = distance;
	}
}
