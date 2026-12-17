// the fog's near volume (docs/volumetrics-plan.md, step 3; SHADER_TYPES_FOG_VOLUME_*, AerialPerspectiveData::fogReach):
// the fog between the eye and the scene's reach, in cells finer than the aerial perspective's, each lit on its own at a
// point of it every frame and kept over frames (ComputeFogScattering), then summed along each cell's ray
// (ComputeFogIntegrate) into what the fog scatters toward the eye up to each slice and what it lets through, which
// AerialPerspectiveAt takes before the aerial perspective's volume (whose fog starts at the reach), as volumetric fog
// is made in Frostbite (Hillaire 2015) and Unreal (Wronski 2014). the aerial perspective's volume, a ray marched per cell
// of 160x90 with its lights at each slice's middle, had the lamps' light in the fog no nearer than a slice's length (2 m at
// 10 m) and every pick of the emitters' at the same point: no halo about a lamp, and the picks' colours in dots over
// Bistro's night fog. a part of shaders.slang, which includes it after aerialperspective.slang

// the slice (fractional, 0 at the eye, sliceCount - 1 at the reach: AerialPerspectiveData::fogVolumeSize's z) of a distance from the eye
// (meters) in a view's volume that goes reach meters, and back: about _KNEE meters apart near the eye, and in proportion
// to the distance past it, as the cells across grow
float FogVolumeRate(float reach, uint sliceCount)
{
	return log(max(reach, 1e-3) / SHADER_TYPES_FOG_VOLUME_KNEE + 1.0) / float(sliceCount - 1u);
}

float FogVolumeSlice(float meters, float reach, uint sliceCount)
{
	return log(max(meters, 0.0) / SHADER_TYPES_FOG_VOLUME_KNEE + 1.0) / FogVolumeRate(reach, sliceCount);
}

float FogVolumeDistance(float slice, float reach, uint sliceCount)
{
	return SHADER_TYPES_FOG_VOLUME_KNEE * (exp(slice * FogVolumeRate(reach, sliceCount)) - 1.0);
}

// the fog's banks (AerialPerspectiveData::fogBanks; docs/volumetrics-plan.md, step 6): a value noise over the world's
// lattice of whole numbers, smooth (quintic between the corners' hashes, pcg3d's), 0 to 1
float FogNoise(float3 p)
{
	float3 cell = floor(p);
	float3 f = p - cell;
	float3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	int3 i = int3(cell);
	float corners[8];
	for (uint cornerIt = 0; cornerIt < 8u; cornerIt++)
	{
		uint3 v = uint3(i + int3(cornerIt & 1u, (cornerIt >> 1u) & 1u, cornerIt >> 2u)) * 1664525u + 1013904223u;
		v.x += v.y * v.z;
		v.y += v.z * v.x;
		v.z += v.x * v.y;
		v ^= v >> 16u;
		v.x += v.y * v.z;
		corners[cornerIt] = float(v.x >> 8u) * (1.0 / 16777216.0);
	}
	float x0 = lerp(lerp(corners[0], corners[1], u.x), lerp(corners[2], corners[3], u.x), u.y);
	float x1 = lerp(lerp(corners[4], corners[5], u.x), lerp(corners[6], corners[7], u.x), u.y);
	return lerp(x0, x1, u.z);
}

// and its octaves summed, each twice as fine and half as strong (fractal Brownian motion), 0 to 1, about a half on average
float FogFbm(float3 p, uint octaveCount)
{
	float sum = 0.0;
	float weight = 0.5;
	float total = 0.0;
	for (uint octaveIt = 0; octaveIt < octaveCount; octaveIt++)
	{
		sum += weight * FogNoise(p);
		total += weight;
		p = p * 2.03 + 17.17;
		weight *= 0.5;
	}
	return sum / total;
}

// the octaves the banks' density takes (FogBankExtinction): the cells' and their rays'; the sun's few steps through them
// take fewer (FogBankDepthToSun)
static const uint kFogBankOctaveCount = 4u;
static const uint kFogBankSunOctaveCount = 2u;
static const uint kFogBankSunStepCount = 4u;

// where the banks are at a point (meters, the world's): 0 to 1, the noise cut at the share of the ground they cover
// (fogBanks' z: the noise's fractal sums lie about a half, a few tenths either way, so that the cut at its coverage's
// place there leaves about that share of the ground in them), its frame carried by the wind (fogBankPlace's xyz) and its places
// pushed about by a coarser noise of their own (a domain warp: wisps and curls rather than round blobs), the banks flatter
// than they are wide
float FogBankMask(AerialPerspectiveData data, float3 meters, uint octaveCount)
{
	float3 p = (meters - data.fogBankPlace.xyz) / data.fogBanks.w * float3(1.0, 2.5, 1.0);
	float3 warp = float3(FogNoise(p * 0.5 + 11.3), FogNoise(p * 0.5 + 47.9), FogNoise(p * 0.5 + 83.1)) - 0.5;
	float noise = FogFbm(p + warp * 1.2, octaveCount);
	float cut = lerp(0.72, 0.28, data.fogBanks.z);
	return smoothstep(cut - 0.08, cut + 0.08, noise);
}

// and their extinction there (per km), at an altitude (km): their density within a bank on their floor (fogBankPlace's
// w), falling by their scale height over it, where they are
float FogBankExtinction(AerialPerspectiveData data, float3 meters, float altitude, uint octaveCount)
{
	if (!(data.fogBanks.x > 0.0))
		return 0.0;
	float layer = FogLayerExtinction(data.fogBanks.x, data.fogBanks.y, altitude - data.fogBankPlace.w);
	return layer > 1e-4 * data.fogBanks.x ? layer * FogBankMask(data, meters, octaveCount) : 0.0;
}

// their optical depth from a point (meters, the world's, at an altitude, km) toward the sun (toSun, a unit vector): a few
// steps up through them to three of their scale heights above the point's altitude, the steps' places offset by a share of
// a step (turned every frame by the cell, see ComputeFogScattering), so that a bank's top is lit and its inside shaded by
// what lies between, as they are; the steps no longer than the banks' height over a sine of a tenth toward a low sun
float FogBankDepthToSun(AerialPerspectiveData data, float3 meters, float altitude, float3 toSun, float offset)
{
	if (!(data.fogBanks.x > 0.0))
		return 0.0;
	float above = 3.0 * data.fogBanks.y - max(altitude - data.fogBankPlace.w, 0.0); // km
	if (!(above > 0.0))
		return 0.0;
	float way = above / max(toSun.y, 0.1) * 1e3; // meters
	float step = way / float(kFogBankSunStepCount);
	float depth = 0.0;
	for (uint stepIt = 0; stepIt < kFogBankSunStepCount; stepIt++)
	{
		float along = (float(stepIt) + offset) * step;
		depth += FogBankExtinction(data, meters + toSun * along, altitude + toSun.y * along * 1e-3, kFogBankSunOctaveCount);
	}
	return depth * step * 1e-3; // per km over meters
}

// the sun's light the fog scatters toward the eye at a point, per unit of the sun's light and of what it scatters: once,
// by the phase at the angle's cosine (cosine, the asymmetry g) through the fog toward the sun (depth, its optical depth),
// and in a thick fog more often, as Wrenninge's octaves (2013; Hillaire 2016's clouds): kFogScatteringOctaveCount - 1 more,
// each half as strong, through half the depth and by half the asymmetry, weighed by how thick the fog is about the point
// (thickness, 0 to 1: its optical depth across a bank's size, 1 - exp of it), so that a haze scatters once and a bank
// glows milky inside rather than darkening what is behind it (the light it scattered once is a fraction of what reaches
// its inside, by its depth toward the sun)
static const uint kFogScatteringOctaveCount = 3u;

float FogSunScattering(float cosine, float g, float depth, float thickness)
{
	float scattering = SkyCornetteShanksPhase(cosine, g) * exp(-depth);
	float weight = 1.0;
	for (uint octaveIt = 1; octaveIt < kFogScatteringOctaveCount; octaveIt++)
	{
		weight *= 0.5;
		scattering += thickness * weight * SkyCornetteShanksPhase(cosine, g * weight) * exp(-depth * weight);
	}
	return scattering;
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
	uint3 volume = data.fogVolumeSize.xyz;
	float slice = FogVolumeSlice(min(meters, reach), reach, volume.z);
	// (the cells in use are the image's first each way: within their middles across, as the sampler clamps at the image's edge)
	float3 extent = float3(SHADER_TYPES_FOG_VOLUME_WIDTH, SHADER_TYPES_FOG_VOLUME_HEIGHT, SHADER_TYPES_FOG_VOLUME_SLICE_COUNT * max(data.viewCount, 1u));
	float2 across = clamp(local * float2(volume.xy), 0.5, float2(volume.xy) - 0.5);
	float3 uvw = float3(across, float(viewIndex * volume.z) + slice + 0.5) / extent;
	float4 stored = gFogVolume.SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], uvw, 0.0);
	light = stored.rgb;
	transmittance = stored.a;
}

// the fog over the backdrop along a pixel's ray (ray, from the eye): the near volume's to its reach, then the fog past it
// in closed form (FogToSky, from where the ray leaves the volume), its sun's light by the share the shadows leave of it
// along the way, sunShade (the aerial perspective's, see BackdropShadowsAt: past a scene tens of metres deep, the fog seen
// over the ground is nearly all of it this)
void FogToSkyFromEye(AerialPerspectiveData data, ViewData view, uint viewIndex, float2 local, float3 ray, float sunShade, out float3 light, out float3 transmittance)
{
	float3 nearLight;
	float nearTransmittance;
	FogVolumeAt(data, local, viewIndex, SHADER_TYPES_FOG_VOLUME_FAR, nearLight, nearTransmittance);
	float reach = data.fogVolume != 0u ? data.fogReach[min(viewIndex, 3u)] : 0.0;
	FogToSky(data, ray, view.eyePosition.y + ray.y * (reach / data.metersPerUnit), 0.0, sunShade, light, transmittance);
	light = nearLight + nearTransmittance * light;
	transmittance *= nearTransmittance;
}

// how far the pixels of a cell of the near volume see (gFogScatteringImages[AerialPerspectiveData::historySlot]'s first
// slice, the eye's, which holds no fog: its a, in meters along the rays, the farthest of them; past the reach where
// nothing was drawn): a thread per cell and view, the main depth's farthest over the cell's pixels, at the cell's corners
// (the farthest of the rays there). the cells past what their pixels and their neighbours' see (which a pixel's lookup
// blends) aren't lit (ComputeFogScattering): nothing in front of the eye shows them but the rays that take the air past
// a surface as the eye's ray's farther (AerialPerspectiveBetween), for which ComputeFogIntegrate goes on with the air
// before the surface
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeFogCull(uint3 id : SV_DispatchThreadID)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	uint3 volume = data.fogVolumeSize.xyz;
	if (id.x >= volume.x || id.y >= volume.y || id.z >= data.viewCount)
		return;
	ViewData view = gViewData[frameIndex][id.z];
	float2 size = float2(volume.xy);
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
	gFogScatteringImages[data.historySlot][uint3(id.xy, id.z * volume.z)] = float4(0.0, 0.0, 0.0, reach);
}

// a cell's place over frames: its own offset (by its place, the same every frame) turned every frame along the R3
// sequence (Roberts 2018: its offsets cover the cell evenly as the frames go on), and how much of a cell's history it
// keeps each frame (AerialPerspectiveData::fogHistoryBlend)
static const float3 kFogVolumeSequence = float3(0.819172513, 0.671043529, 0.549700478);
// the most frames a cell counts (past 1 / (1 - fogHistoryBlend) the blend keeps the same share), and those it holds before
// a frame's light is bounded by what it and its neighbours hold (kFogFireflyRise times it, or kFogFireflyFloor of white at
// the view's exposure more)
static const float kFogFrameCountMost = 255.0;
static const float kFogFireflyFrameCount = 8.0;
static const float kFogFireflyRise = 8.0;
static const float kFogFireflyFloor = 1.0 / 64.0;
// how far short of the surface its pixel sees a cell's point is at most, in meters (see ComputeFogScattering): off the
// surface for the shadows' lookups and the rays from it
static const float kFogSurfaceMargin = 0.05;
// the most of a cell's light a frame takes for how far the cell moved (see ComputeFogScattering's history): all of it
// walking through Bistro's night fog, the cells near the eye a cell or more a frame, showed each frame's lone samples,
// the fog in blotches
static const float kFogHistoryMotionMost = 0.25;

// the emitters' candidates a block of the near volume's cells shares (see ComputeFogScattering): kFogBlockCandidateCount
// points picked down the light tree (EmitterPickAt) at the block's middle, each's place (xyz) and density per area there (w;
// 0 for none), its normal (xyz; w 1 where it emits both ways) and radiance, and whether a cell of the block takes them
static const uint kFogBlockCandidateCount = 64u;
groupshared float4 gFogCandidatePlaces[kFogBlockCandidateCount];
groupshared float4 gFogCandidateNormals[kFogBlockCandidateCount];
groupshared float3 gFogCandidateEmissions[kFogBlockCandidateCount];
groupshared uint gFogBlockLit;
// each cell resamples every kFogCandidateStride-th of them, from an offset in a 2x2 pattern, and its light is blended over
// its neighbours' (every share among a cell's 3x3)
static const uint kFogCandidateStride = 4u;
groupshared float4 gFogEmitterLights[SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE * SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE];

// the near volume's cells (gFogScatteringImages[AerialPerspectiveData::historySlot]): a thread per cell and view, in blocks
// of SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE cells each way across and a slice deep, offset every frame (the dispatch a block
// wider each way across, z the views' slices, a view after another: the blocks' edges move, so that what they share isn't
// seen as their squares; a slice deep, so that a pixel's ray goes through as many blocks as slices, whose errors average
// out: blocks of 4 cells each way, 4 slices deep, sharing 8 candidates, left blotches 4 cells wide and doubled the
// frames' difference in Bistro's night fog), each the
// light the fog scatters there per meter toward the eye (rgb) and the frames it gathers (a), at a point of the cell,
// turned every frame (kFogVolumeSequence), so that the cell's history gathers its mean: the fog's medium there (the layer
// near the ground, its density by the altitude); the sky's sun's or moon's light through the atmosphere and the fog above
// (or the strongest directional light's where the physical sky doesn't light the scene), shadowed by its shadow views where
// it casts light shafts; the light around, the indirect lighting's probes' where they hold the point, else the
// environment's (FogAround); the punctual lights (FogLightsAt), their inverse square no nearer than half the cell's width;
// and an emitter point resampled by its light there from its share of the block's kFogBlockCandidateCount (picked at the
// block's middle rather than kFogEmitterCandidateCount down the tree at every cell: those walks were 3.5 ms of 4.9 at
// Bistro's night fog at 2240x1260), shadowed by a ray through the BVHs, blended over its neighbours. a cell past what its
// pixels and its neighbours' see (ComputeFogCull, hidden) isn't lit: it holds what it gathered while it was seen, if
// anything, and ComputeFogIntegrate goes on past the surface with the air before it. the history is where the cell's
// middle was in the last frame's view. the first slice is the eye's, which ComputeFogCull writes
[shader("compute")]
[numthreads(SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE, SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE, 1)]
void ComputeFogScattering(uint3 id : SV_DispatchThreadID, uint3 group : SV_GroupID, uint local : SV_GroupIndex)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	// the cell this thread is, by the blocks' offset this frame, and whether it is one
	const int side = int(SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE);
	// (the volume's cells across and its slices: the quality's, AerialPerspectiveData::fogVolumeSize)
	uint3 volume = data.fogVolumeSize.xyz;
	uint viewId = min(id.z / volume.z, max(data.viewCount, 1u) - 1u);
	uint slice = id.z % volume.z;
	// (the blocks' offset per slice as well: offset alike, a pixel's ray took every slice's blocks' errors on the same squares)
	uint shifts = ShadowHash(uint2(data.frame, slice * 0x9e3779b9u + 0x7f4a7c15u));
	int2 shift = int2(shifts % uint(side), (shifts >> 8u) % uint(side));
	int2 cellId = int2(id.xy) - shift;
	bool inside = id.z / volume.z < data.viewCount && all(cellId >= 0) && cellId.x < int(volume.x) && cellId.y < int(volume.y);
	uint3 cellAt = uint3(uint2(max(cellId, 0)), viewId * volume.z + slice);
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
	float2 size = float2(volume.xy);

	// the cell's point this frame, and the lights' picks (per cell and frame)
	uint2 place = uint2(cellAt.x + viewId * SHADER_TYPES_FOG_VOLUME_WIDTH, cellAt.y + slice * SHADER_TYPES_FOG_VOLUME_HEIGHT);
	EmitterRandom own = EmitterRandomAt(place, 0u);
	float3 offset = float3(own.Next(), own.Next(), own.Next());
	float3 jitter = frac(offset + float(data.frame % 4096u) * kFogVolumeSequence);
	EmitterRandom random = EmitterRandomAt(place, data.frame + 1u);
	float2 ndc = (float2(cellAt.xy) + jitter.xy) / size * 2.0 - 1.0;
	float3 ray = ViewRay(view, ndc);
	float start = FogVolumeDistance(max(float(slice) - 1.0, 0.0), reach, volume.z);
	float end = FogVolumeDistance(float(slice), reach, volume.z);

	// whether the cell is past what its pixels and its neighbours' see (ComputeFogCull), and how far its own see
	float seen = 0.0;
	float seenOwn = 0.0;
	if (lit)
	{
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				int2 neighbour = clamp(int2(cellAt.xy) + int2(x, y), int2(0, 0), int2(volume.xy) - 1);
				float theirs = cells[uint3(uint2(neighbour), viewId * volume.z)].a;
				seen = max(seen, theirs);
				seenOwn = x == 0 && y == 0 ? theirs : seenOwn;
			}
	}
	bool hidden = start > seen;

	// the point, no farther than what its pixel sees, short of it by kFogSurfaceMargin: of the part of the cell before the
	// surface there where the cell holds it, so that the history gathers the mean of what shows of the cell, and what is
	// behind a surface lights none of it: under a floor or outside a wall the light around is the open sky's and the
	// probes' out there, which the cells a surface goes through took with the points past it, and with them the cells
	// past the surface, which go on as the last of these (ComputeFogIntegrate).
	// covered: the point's pixel sees nothing of the cell, and others of the cell's pixels do (a floor seen at a grazing
	// angle, a thin thing's edge with the space behind it): no point of what shows of it, so the cell keeps what it holds
	// this frame, if anything (below). a cell none of its own pixels see, which its neighbours' lookups blend, takes the
	// point at the surface every frame
	float at = lerp(start, end, jitter.z); // meters
	bool covered = false;
	if (lit && !hidden)
	{
		float2 pixel = view.viewport.xy + (float2(cellAt.xy) + jitter.xy) / size * view.viewport.zw;
		int2 texel = clamp(int2(floor(pixel)), int2(0, 0), int2(gPushConstants.framebufferWidth, gPushConstants.framebufferHeight) - 1);
		float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(texel, 0)).r;
		if (depth > 0.0) // (reversed: 0 where nothing was drawn)
		{
			float4 world = mul(view.inverseViewProjection, float4(ndc, depth, 1.0));
			float surface = max(length(world.xyz / world.w - eye) * metersPerUnit - kFogSurfaceMargin, 0.0);
			covered = surface <= start && start < seenOwn;
			at = surface <= start ? surface : lerp(start, min(end, surface), jitter.z);
		}
	}
	float3 point = eye + ray * (at / metersPerUnit);

	// the medium (the planet's center straight below the eye: the vertical is +y), km as the sky's
	float3 origin = float3(0.0, SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(data, eye.y), 0.0);
	float3 position = origin + ray * (at * 1e-3);
	float r = length(position);
	float altitude = r - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	// (the haze's, and its banks' by their noise, at a place of the cell: the point where it is in the cell, else where the
	// point would be. a cell past the surface its pixel sees is lit at the surface, but its medium is its own: the pixels
	// beside that see past the surface read it along their rays, and ComputeFogIntegrate weighs its light by the medium at
	// its middle. with the banks' at the point, a pier's post's cells past it took the dense bank at the water for the thin
	// air up there, a bright halo about the posts against the sky)
	float inCell = at < start ? lerp(start, end, jitter.z) : at; // meters
	float inCellAltitude = length(origin + ray * (inCell * 1e-3)) - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
	float3 inCellPoint = eye + ray * (inCell / metersPerUnit);
	float extinction = (FogLayerExtinction(data.fog.x, data.fog.y, inCellAltitude) + FogBankExtinction(data, inCellPoint * metersPerUnit, inCellAltitude, kFogBankOctaveCount)) * 1e-3; // per meter

	bool emitters = EmittersLight();

	// the block's emitter candidates, where one of its cells takes them: picked at its middle (its cells' middle, within the
	// volume), each by a thread. in a thin fog, a frame at random in proportion to the densest of its cells' fog against
	// kFogEmitterDenseExtinction, its light weighed up by as much (Russian roulette: the emitters' light in the fog scales
	// with its density, and what would hardly show isn't worth the block's candidates and its cells' rays; every frame,
	// the default haze, 30 km, took 2.42 ms of Bistro's night at 2560x1440, the frame 19.7 ms against 16.7 without fog)
	if (local == 0u)
		gFogBlockLit = 0u;
	GroupMemoryBarrierWithGroupSync();
	if (lit && !hidden && extinction > 0.0 && emitters)
		InterlockedMax(gFogBlockLit, asuint(extinction));
	GroupMemoryBarrierWithGroupSync();
	float blockChance = saturate(asfloat(gFogBlockLit) * 1e3 / kFogEmitterDenseExtinction);
	uint blockDraw = ShadowHash(uint2(group.x + group.y * 1024u, group.z ^ (data.frame * 0x9e3779b9u)));
	bool blockLit = gFogBlockLit != 0u && float(blockDraw >> 8u) * (1.0 / 16777216.0) < blockChance;
	if (blockLit && local < kFogBlockCandidateCount)
	{
		float2 middleCell = float2(int2(group.xy * SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE) - shift) + 0.5 * float(side);
		float2 middleNdc = clamp(middleCell / size, 0.0, 1.0) * 2.0 - 1.0;
		// (cell n is between slices n - 1 and n)
		float3 middle = eye + ViewRay(view, middleNdc) * (FogVolumeDistance(float(slice) - 0.5, reach, volume.z) / metersPerUnit);
		// (the candidates' numbers spread evenly over [0, 1), from an offset per block turned every frame by the golden ratio,
		// so that the block's candidates spread evenly over the tree's picks, and the frames' between each other's: picked
		// at random, they bunched, and every cell of the block took the same bunch, the fog's flicker in Bistro's night fog)
		EmitterRandom pickRandom = EmitterRandomAt(uint2(group.x + group.y * 1024u, group.z * kFogBlockCandidateCount + local), data.frame + 2u);
		uint blockHash = ShadowHash(uint2(group.x + group.y * 1024u, group.z));
		float turn = frac(float(blockHash >> 8u) * (1.0 / 16777216.0) + float(data.frame % 4096u) * 0.618033989);
		float probability;
		uint triangle = EmitterPickAt((float(local) + turn) / float(kFogBlockCandidateCount), middle, float3(0.0), probability);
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

	// the sky's sun's or moon's light, or the directional light's (see ComputeAerialPerspective), and the light around
	float3 sun = data.sun.xyz;
	float muSun = dot(position / r, sun);
	SamplerState linear = gSamplers[SHADER_TYPES_CLAMP_SAMPLER];
	float3 sunLight = data.skyLighting != 0u
						  ? SkyTransmittance(gTextures[SHADER_TYPES_SKY_TRANSMITTANCE_TEXTURE], linear, r, muSun) * SkySunVisible(position, sun)
						  : data.airColor.rgb;
	// (under the clouds' shadow: their shafts in the fog, and the ground's share of the light around, see FogAround)
	float cloudShade = CloudShaftAt(data, point, sun);
	sunLight *= cloudShade;
	// (through the haze above, and the banks: their mean for a hidden cell, else their noise a few steps toward the sun)
	float bankDepth = hidden ? FogLayerDepthToSky(data.fog.z, data.fog.w, altitude - data.fogBankPlace.w, muSun)
							 : FogBankDepthToSun(data, point * metersPerUnit, altitude, sun, jitter.z);
	float sunDepth = FogLayerDepthToSky(data.fog.x, data.fog.y, altitude, muSun) + bankDepth;
	// (a: the frames the cell's light gathers, this one's; none for a hidden cell's, which isn't lit)
	float4 cell = float4(0.0, 0.0, 0.0, hidden ? 0.0 : 1.0);
	// and the emitters' light here (per meter as the cell's), and whether the cell has it
	float3 emitted = 0.0;
	float emittedCount = 0.0;
	// (the sun's light scattered once, and more often in a thick fog: FogSunScattering)
	float thickness = 1.0 - exp(-extinction * data.fogBanks.w);
	float sunScattering = FogSunScattering(dot(ray, sun), data.fogScattering.w, sunDepth, thickness) * data.sun.w;
	if (lit && !hidden && extinction > 0.0)
	{
		if (data.shaftLight != SHADER_TYPES_NO_SHADOW && any(sunLight > 0.0))
			sunLight *= AerialPerspectiveShadow(data.shaftLight, point);
		float3 light = sunLight * sunScattering;
		float4 ambient = AerialPerspectiveAmbient(point);
		light += ambient.rgb + (1.0 - ambient.a) * FogAroundShaded(gEnvironment[0], ray, data.fogForwardShare, cloudShade);
		// the lights', no nearer than half the cell's width
		float width = length(ViewRay(view, ndc + float2(2.0 / size.x, 0.0)) - ray) * at;
		float nearest = 0.5 * max(width, 1e-3) / metersPerUnit;
		light += FogLightsAt(data, point, ray, nearest * nearest, random);
		// the emitters': a point of the cell's share of the block's candidates (every kFogCandidateStride-th, from an offset
		// that differs between neighbours and turns every frame: spread evenly over the tree's picks as the block's are),
		// resampled by its light here (its luminance over its density at the block's middle), shadowed
		if (blockLit)
		{
			emittedCount = 1.0;
			uint share = ((cellAt.x & 1u) + 2u * (cellAt.y & 1u) + data.frame) % kFogCandidateStride;
			float total = 0.0;
			uint chosen = ~0u;
			float chosenTarget = 0.0;
			float3 chosenLight = 0.0;
			float3 chosenToPoint = 0.0;
			float chosenSpan = 0.0;
			for (uint candidateIt = share; candidateIt < kFogBlockCandidateCount; candidateIt += kFogCandidateStride)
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
			uint candidateCount = kFogBlockCandidateCount / kFogCandidateStride;
			if (chosen != ~0u)
			{
				// its ray by chance where the light it would give unshadowed, as the frame shows it (over the slice's length,
				// times the view's exposure), is below the roulette's share (FogEmitterChance), in proportion, and the light
				// it finds weighed up by as much (Russian roulette, as ComputeEmitterShade's): where the lamps' light in the
				// fog doesn't show, by day beside the sun's or far from them at night, its rays were most of the pass
				float3 unshadowed = data.fogScattering.rgb * (extinction * chosenLight * (total / (float(candidateCount) * chosenTarget * blockChance)));
				float chance = FogEmitterChance(EmitterLuminance(unshadowed) * (end - start) * view.exposure, gEmitterData[frameIndex][0].roulette);
				if ((chance >= 1.0 || random.Next() < chance) &&
					ShadowOccluder(point, chosenToPoint, chosenSpan * 0.999, gEmitterData[frameIndex][0].movingBvh != 0u) < 0.0)
					emitted = min(unshadowed / chance, 60000.0);
			}
		}
		cell.rgb = min(data.fogScattering.rgb * (extinction * light), 60000.0);
	}

	// the emitters' light over the cell's neighbours in its block (a tent over the 3x3 that have it), whose shares of the
	// candidates are the others: what a frame adds to a cell's history stands for the block's candidates whole, at the
	// cost of a share. the block's candidates were nearly all of the fog's flicker in Bistro's night fog (its frames'
	// difference, the fog's light alone at a held pose: 0.0087 with the emitters, 0.0005 without; each cell resampling 16
	// candidates shared with its block 0.0080, 64 of them 0.0039, but 2.70 ms rather than 1.78), not the cells' own picks
	// and points (four picks a cell 0.0083, a point fixed per cell 0.0079)
	gFogEmitterLights[local] = float4(emitted, emittedCount);
	GroupMemoryBarrierWithGroupSync();
	if (!lit)
		return;
	if (emittedCount > 0.0)
	{
		int2 at = int2(local % SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE, local / SHADER_TYPES_FOG_VOLUME_BLOCK_SIDE);
		float4 sum = 0.0;
		for (int y = -1; y <= 1; y++)
			for (int x = -1; x <= 1; x++)
			{
				int2 neighbour = at + int2(x, y);
				if (any(neighbour < 0) || any(neighbour >= side))
					continue;
				float4 other = gFogEmitterLights[uint(neighbour.y * side + neighbour.x)];
				sum += float4(other.rgb, 1.0) * (float((2 - abs(x)) * (2 - abs(y))) * other.a);
			}
		cell.rgb += sum.rgb / max(sum.a, 1e-6);
	}

	// the history: where the cell's middle was in the last frame's view, its frames averaged alike until it holds as many as
	// fogHistoryBlend keeps (a cell new to the view, or seen again past a surface that hid it, took a twentieth of its first
	// frame's lone sample after it, and kept its noise for as many frames)
	if (data.fogHistory != 0u && view.previousEyePosition.w > 0.0)
	{
		float3 middle = eye + ViewRay(view, (float2(cellAt.xy) + 0.5) / size * 2.0 - 1.0) * (FogVolumeDistance(float(slice) - 0.5, reach, volume.z) / metersPerUnit);
		float4 clip = mul(view.previousViewProjection, float4(middle, 1.0));
		float previousReach = data.fogPreviousReach[min(viewId, 3u)];
		if (clip.w > 0.0 && previousReach > 0.0)
		{
			float2 uv = clip.xy / clip.w * 0.5 + 0.5;
			float previousSlice = FogVolumeSlice(length(middle - view.previousEyePosition.xyz) * metersPerUnit, previousReach, volume.z);
			if (all(uv >= 0.0) && all(uv <= 1.0) && previousSlice <= float(volume.z - 1u))
			{
				// (the cells' middles: cell n's is slice n - 0.5; the first, the eye's, left out)
				float last = clamp(previousSlice, 0.5, float(volume.z) - 1.5);
				// (within the cells in use, the image's first each way: see FogVolumeAt)
				float3 extent = float3(SHADER_TYPES_FOG_VOLUME_WIDTH, SHADER_TYPES_FOG_VOLUME_HEIGHT, SHADER_TYPES_FOG_VOLUME_SLICE_COUNT * max(data.viewCount, 1u));
				float3 uvw = float3(clamp(uv * size, 0.5, size - 0.5), float(viewId * volume.z) + last + 1.0) / extent;
				float4 kept = gFogScattering[data.historySlot ^ 1u].SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], uvw, 0.0);
				// (a hidden cell holds what it gathered as it is, its frames too, while it has any: the main depth's jitter
				// moves a thin surface's edge from frame to frame, a baluster's or a window's frame, and a cell past it
				// hidden in one frame and not the next started over from a lone sample each time it was seen, a bright
				// splotch fading over the frames after, popping up over Bistro's lit facades in its night fog)
				// (and so does a cell whose point this frame is of no part of it that shows: covered, above)
				if ((hidden || covered) && kept.a > 0.0)
					cell = kept;
				else
				{
					// (and no less than how far the cell's middle moved since the last frame, in cells: once the view moves the
					// history is read between cells, each frame's lookup a mix of the cell's neighbours, which builds up over
					// the frames the blend keeps. a layer a few metres deep, a fog bank's seen from above, was smeared and
					// trailed the view, its clouds' shadows where they had been, and settled for half a second after a stop)
					float3 moved = float3(uv * size - (float2(cellAt.xy) + 0.5), last - (float(slice) - 0.5));
					float weight = max(max(1.0 / (kept.a + 1.0), 1.0 - data.fogHistoryBlend), min(length(moved), kFogHistoryMotionMost));
					// (a frame's light no more than kFogFireflyRise times the most the cell and its neighbours across hold,
					// or kFogFireflyFloor of white at the view's exposure more, by the light the slice adds over its length,
					// once it holds kFogFireflyFrameCount frames: an emitter point far brighter here than its density at the
					// block's middle had it came in a twentieth and faded over twenty frames, a splotch beside the lamps)
					if (kept.a >= kFogFireflyFrameCount)
					{
						float most = EmitterLuminance(kept.rgb);
						float2 across = 1.0 / extent.xy;
						for (uint neighbourIt = 0; neighbourIt < 4u; neighbourIt++)
						{
							float2 step = neighbourIt < 2u ? float2(neighbourIt == 0u ? -across.x : across.x, 0.0) : float2(0.0, neighbourIt == 2u ? -across.y : across.y);
							float2 beside = clamp(uvw.xy + step, 0.5 * across, (size - 0.5) * across);
							most = max(most, EmitterLuminance(gFogScattering[data.historySlot ^ 1u].SampleLevel(gSamplers[SHADER_TYPES_CLAMP_SAMPLER], float3(beside, uvw.z), 0.0).rgb));
						}
						float bound = max(kFogFireflyRise * most, EmitterLuminance(kept.rgb) + kFogFireflyFloor / (max(view.exposure, 1e-6) * max(end - start, 1e-6)));
						float luminance = EmitterLuminance(cell.rgb);
						if (luminance > bound)
							cell.rgb *= bound / luminance;
					}
					cell.rgb = lerp(kept.rgb, cell.rgb, weight);
					if (!hidden)
						cell.a = min(kept.a + 1.0, kFogFrameCountMost);
				}
			}
		}
	}
	cells[cellAt] = cell;
}

// the near volume (gFogVolumeImage): a thread per cell of a view's viewport (z the view), summing its cells along its ray
// from the eye, each's light constant over its slice and its transmittance exponential (Hillaire 2015's integration), its
// extinction the medium's at its middle: what reaches the eye from up to each slice (rgb) and what the fog lets through up
// to it (a). past what the cell's pixels and their neighbours see (ComputeFogCull: the cells ComputeFogScattering doesn't
// light) it goes on with the last cell before, its light and its medium: nothing shows that part but a ray from the
// surface there (AerialPerspectiveBetween), which goes through the air before the surface, not through what is behind
// it. lit at their own places, under a floor or outside a wall, by the open sky or the probes out there, those cells
// put a thick fog's daylight into whatever is glossy indoors: a light band at the foot of Sponza's corridor's far wall,
// its bricks speckled white; and what they held from an earlier view, or from before the scene was drawn, stayed
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeFogIntegrate(uint3 id : SV_DispatchThreadID)
{
	uint frameIndex = gPushConstants.frameIndex;
	AerialPerspectiveData data = gAerialPerspectiveData[frameIndex][0];
	uint3 volume = data.fogVolumeSize.xyz;
	if (id.x >= volume.x || id.y >= volume.y || id.z >= data.viewCount)
		return;
	uint first = id.z * volume.z;
	float reach = data.fogReach[min(id.z, 3u)];
	Texture3D<float4> cells = gFogScattering[data.historySlot];
	ViewData view = gViewData[frameIndex][id.z];
	float3 ray = ViewRay(view, (float2(id.xy) + 0.5) / float2(volume.xy) * 2.0 - 1.0);
	float3 origin = float3(0.0, SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS + AerialPerspectiveAltitude(data, view.eyePosition.y), 0.0); // km
	float3 light = 0.0;
	float transmittance = 1.0;
	float previous = 0.0;
	float seen = 0.0;
	for (int y = -1; y <= 1; y++)
		for (int x = -1; x <= 1; x++)
		{
			int2 neighbour = clamp(int2(id.xy) + int2(x, y), int2(0, 0), int2(volume.xy) - 1);
			seen = max(seen, cells.Load(int4(neighbour, first, 0)).a);
		}
	float3 lastLight = 0.0;
	float lastExtinction = 0.0;
	gFogVolumeImage[uint3(id.xy, first)] = float4(light, transmittance);
	for (uint slice = 1; slice < volume.z; slice++)
	{
		float distance = FogVolumeDistance(float(slice), reach, volume.z);
		float span = distance - previous;
		float3 cellLight = cells.Load(int4(id.xy, first + slice, 0)).rgb;
		float middle = 0.5 * (previous + distance); // meters
		float altitude = length(origin + ray * (middle * 1e-3)) - SHADER_TYPES_ATMOSPHERE_BOTTOM_RADIUS;
		float3 meters = (view.eyePosition.xyz + ray * (middle / data.metersPerUnit)) * data.metersPerUnit;
		float extinction = (FogLayerExtinction(data.fog.x, data.fog.y, altitude) + FogBankExtinction(data, meters, altitude, kFogBankOctaveCount)) * 1e-3; // per meter
		// (hidden, as ComputeFogScattering has it: the slice before it is past what is seen)
		if (previous > seen)
		{
			cellLight = lastLight;
			extinction = lastExtinction;
		}
		lastLight = cellLight;
		lastExtinction = extinction;
		float through = exp(-extinction * span);
		// (where it lets nearly all through, the light over the span: 1 - through rounds to nothing)
		light += transmittance * (extinction * span > 1e-4 ? cellLight * ((1.0 - through) / extinction) : cellLight * span);
		transmittance *= through;
		gFogVolumeImage[uint3(id.xy, first + slice)] = float4(light, transmittance);
		previous = distance;
	}
}
