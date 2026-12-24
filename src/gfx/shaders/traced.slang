// the traced reflections and refractions (PushConstants::traced, SHADER_TYPES_TRACED_*; View > Rendering Features > Ray Traced Reflections and
// Refractions; through the device's ray queries or gfx's BVHs, see bvhtrace.slang): the radiance along a smooth surface's reflection
// (TracedReflection, see Shade) and the light through a transmissive one (see TransmittedLight), traced
// through the model's structures (BvhTraceScene) and shaded where the ray meets something
// (TracedHitRadiance), the environment where it meets nothing. a fragment's (Main's blended surfaces, the transmissive
// ones, the forward path) sharp: a ray along the reflection's dominant direction (or the refracted ray), all of the
// reflection below kTracedRoughnessFull, faded into the glossy one the probes and the environment give (or the
// transmission texture's mips) by kTracedRoughnessEnd. the visibility buffer's glossy: a ray a pixel of the GGX lobe
// (TracedGlossyDirection), up to kTracedGlossyRoughnessEnd, which its shading records and the Reflection Trace pass
// traces (ComputeReflectionTrace, with the clearcoat's), filtered over the surface and over frames by the Reflection
// passes (ComputeReflectionX, Y and Temporal), which add it to the main color. a part of shaders.slang

implementing speedo;

#include "bindings.h"

// the roughness up to which a reflection (or a transmission's blur, see TransmittedLight) is all traced, and from which
// none of it is: a ray along the dominant direction is a mirror's reflection, too sharp for a glossy surface
static const float kTracedRoughnessFull = 0.15;
static const float kTracedRoughnessEnd = 0.4;
// how far the rays go, in the scene's units (any scene's: what they meet is nearer)
static const float kTracedFar = 1.0e30;
// the forward path's sharp rays (Main's blended and transmissive surfaces, every surface without the visibility buffer),
// traced in one loop (TracedFragmentRays): a fragment's base and clearcoat reflections (see Shade), then its refraction
// (see TransmittedLight), a ray for each color where dispersion refracts each by its own ior
static const uint kTracedFragmentBase = 0u;
static const uint kTracedFragmentCoat = 1u;
static const uint kTracedFragmentRefraction = 2u;
static const uint kTracedFragmentRayCount = 5u;
// how many transmissive surfaces a fragment's sharp reflection goes through (see TracedFragmentRays; the visibility
// buffer's glossy reflections, TracedRadiance's, as many as GlassSurfaceCount says), the one it met first among them:
// past them the caller keeps what it would have taken untraced. a glass's own reflection through more glass cost
// glass-of-water's Main Transmissive 3.65 ms at 1440p with 8 and showed little; the floor's glossy reflection through its
// glass, 0.95 ms in Reflection Trace, made its reflection of the glass light where it was black
static const uint kTracedReflectionGlassSurfaceCount = 2u;
// (how many metals a path goes on off along their lobes: MetalBounceCount, below)
// the most roughness a reflection goes on off a metal at (as the glossy reflections are traced up to,
// kTracedGlossyRoughnessFull): rougher, its blur is the lookups' as well
static const float kTracedMirrorRoughnessMost = 0.45;
// the emitters' highlights at a traced path's last hit (see TracedPath's lobes): sampled where the hit's specular takes at
// least this share of the light (the split sum's terms, as luminance: a dielectric's 0.04 at normal incidence, a metal's
// most of it)
static const float kTracedEmitterSpecularLeast = 0.1;
// the candidates a hit's diffuse light sample is resampled from where the screen hides it (see TracedEmitterHidden)
static const uint kTracedEmitterCandidateCount = 2u;
// the candidates a glossy reflection's light sample is resampled from (see TracedGlossyEmitters: one, the tree's pick
// alone; two cost Bistro at night 0.17 ms a frame more at 1440p and measured the same, settled and at 8 frames), and
// below how much of white at the view's exposure (of what the pixel takes of it) its shadow ray is traced only at random,
// as often as its share of this (Russian roulette: what it gives, divided by that chance, is the same on average; the ray
// traced always cost Bistro at night 0.3 ms more)
static const uint kTracedGlossyEmitterCandidateCount = 1u;
static const float kTracedGlossyEmitterTracedLeast = 0.25;

// what the last traced path's hit emits toward it (TracedHitRadiance's emission, less what the glass on the way kept: see
// TracedPath), where it is, and whether the emitters' light samples could have picked it (where emitters are lights,
// whether it moves or not: see emitters::Build): what the Reflection Trace pass weighs against its light sample
static float3 gTracedHitEmission;
static float3 gTracedHitPoint;
static bool gTracedHitEmitter;
// a specular lobe along a traced path, where the emitters' highlights are a light sample (see TracedPath): its point, the
// geometry's normal (the shadow ray leaves along it), the lobe's normal, the way back along the path (view), its alpha,
// how far off the surface the shadow ray starts (push), the path's throughput there by the specular's share (through: 0,
// no sample), and the direction the path went on along where it was drawn from the lobe (drawn: a glossy reflection's ray,
// a metal's bounce; its light sample weighed against the path's own hit of an emitter by the balance heuristic, where an
// undrawn one's, the last hit's, is all of its highlights)
struct TracedLobe
{
	float3 position;
	float3 geometryNormal;
	float3 normal;
	float3 view;
	float alpha;
	float push;
	float3 through;
	float3 direction;
	bool drawn;
};

TracedLobe TracedLobeNone()
{
	TracedLobe lobe;
	lobe.position = 0.0;
	lobe.geometryNormal = float3(0.0, 0.0, 1.0);
	lobe.normal = float3(0.0, 0.0, 1.0);
	lobe.view = float3(0.0, 0.0, 1.0);
	lobe.alpha = 1.0;
	lobe.push = 0.0;
	lobe.through = 0.0;
	lobe.direction = float3(0.0, 0.0, 1.0);
	lobe.drawn = false;
	return lobe;
}

// the lobes a path takes light samples at: the glossy ray's own, each metal it goes on off, and the last hit's
static const uint kTracedLobeCount = SHADER_TYPES_METAL_BOUNCE_MOST + 2u;
// the share of a reflection's light the specular takes (the split sum's terms by the occlusion, as luminance) below which
// none of it is traced, and from which all of it: below, what a trace changes wouldn't show. a dielectric's is about 0.04
// at normal incidence (glass, water: traced), and grows toward grazing angles; an obj material of a faint Ks (its Ns
// smooth, San Miguel's walls, floors and trees) a few thousandths, which traced cost San Miguel 1.85 ms a frame
static const float kTracedStrengthNone = 0.005;
static const float kTracedStrengthFull = 0.015;

// how much of a reflection (or transmission) of a roughness is traced
float TracedShare(float roughness)
{
	return 1.0 - smoothstep(kTracedRoughnessFull, kTracedRoughnessEnd, roughness);
}

// and of a reflection of a roughness whose light the specular takes a share of (strength, see kTracedStrengthNone)
float TracedShare(float roughness, float strength)
{
	return TracedShare(roughness) * smoothstep(kTracedStrengthNone, kTracedStrengthFull, strength);
}

// the roughness up to which the visibility buffer's reflections are all traced (glossy: a ray a pixel sampled from the
// GGX lobe, filtered over the surface and over frames, see TracedGlossyDirection), and from which none of them: rougher,
// the probes' glossy reflection is as good, and the rays' noise more than the filter takes out
static const float kTracedGlossyRoughnessFull = 0.45;
static const float kTracedGlossyRoughnessEnd = 0.6;
// where a glossy ray meets nothing, the hit distance its filter takes (the sky's blur as wide as the filter reaches; a
// half float holds it)
static const float kTracedMissDistance = 60000.0;
// how many frames the glossy reflections' history holds, from a mirror's (what it reflects moves across the surface as
// the eye does, which reprojecting the surface doesn't follow: a longer history trails) to the roughest traced (whose
// rays' noise needs them)
static const float kReflectionFramesSharp = 2.0;
static const float kReflectionFramesRough = 24.0;
// and where what the surface reflects didn't slide across it (a still view, or one turned about the eye) and nothing
// else may change what the reflections see (SHADER_TYPES_TRACED_SETTLED, and no ray around met what moves), unclamped: the frame's
// filtered 3x3 is smooth, so its box held the history to the frame's own noise, and ChronographWatch's strap, its rays
// meeting the sky in some weave cells and the case in others, changed by ten times as much as untraced every frame
static const float kReflectionFramesStill = 64.0;
static const float4 kReflectionUnknown = float4(0.0, 0.0, 0.0, -1.0);

// a glossy sample's alpha (and its filtered ones'): its hit distance, or -2 less it where what it met moves, whose
// reflection a still view's history mustn't hold (see ComputeReflectionTemporal); kReflectionUnknown's -1 where none is
// traced
float ReflectionPackDistance(float distance, bool moving)
{
	return moving ? -2.0 - distance : distance;
}

bool ReflectionUnknown(float packed)
{
	return packed > -1.5 && packed < 0.0;
}

bool ReflectionMoving(float packed)
{
	return packed <= -1.5;
}

float ReflectionDistance(float packed)
{
	return ReflectionMoving(packed) ? -2.0 - packed : packed;
}

// a glossy pixel's weight's alpha: its roughness, 2 more where its normal map turns its normal from the geometry's by more
// than about 6 degrees (its reflection is its own direction's, which the image of a mirror doesn't follow: see
// ComputeReflectionTemporal, which takes any in the 3x3 around), and 4 more where its ray goes through the surface (the
// sea's seen from under the water, see ShadeSeaBelow: ComputeReflectionTrace starts it on the other side); -1 where none is
// traced
float ReflectionPackRoughness(float roughness, bool bumpy, bool through = false)
{
	return roughness + (bumpy ? 2.0 : 0.0) + (through ? 4.0 : 0.0);
}

float ReflectionRoughness(float packed)
{
	return packed - 2.0 * floor(0.5 * packed);
}

bool ReflectionBumpy(float packed)
{
	return (uint(floor(0.5 * packed)) & 1u) != 0u;
}

bool ReflectionThrough(float packed)
{
	return packed >= 4.0;
}
// the brightest light a pixel takes of a glossy ray's sample (by its weight), in multiples of white at the view's exposure
// (see ComputeReflectionTrace)
static const float kReflectionMostWhite = 8.0;
// and of the emitters' highlights where the surface moves (the stencil's bit, see ComputeReflectionTrace)
static const float kReflectionMovingHighlightMostWhite = 1.0;
// what the glossy reflections take a sample as a share of (see Shade) is what the probes and the environment predict
// along the ray and this much of white at the view's exposure: below it the prediction is too dark for its detail to show,
// and the share is the sample itself (at night, a lit window met by rays where the sky predicts nothing)
static const float kReflectionPredictionLeast = 0.02;

float TracedGlossyShare(float roughness, float strength)
{
	return (1.0 - smoothstep(kTracedGlossyRoughnessFull, kTracedGlossyRoughnessEnd, roughness)) *
		   smoothstep(kTracedStrengthNone, kTracedStrengthFull, strength);
}

bool TracedReflectionsOn()
{
	return (gPushConstants.traced & SHADER_TYPES_TRACED_REFLECTIONS) != 0u;
}

bool TracedRefractionsOn()
{
	return (gPushConstants.traced & SHADER_TYPES_TRACED_REFRACTIONS) != 0u;
}

// the frames the glossy reflections have run (their rays' sampling, their history's parity)
uint TracedFrame()
{
	return gPushConstants.traced >> SHADER_TYPES_TRACED_FRAME_SHIFT;
}

// how many transmissive surfaces a refraction's path, the visibility buffer's glossy reflection's, a caustic's photon and an
// emitter's ray through glass go through at most (SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT; View > Ray Tracing..., Glass Surfaces, 1 to
// SHADER_TYPES_GLASS_SURFACE_MOST): past them a path keeps what it would have taken untraced, a photon is dropped. the
// default's SHADER_TYPES_CAUSTIC_SURFACE_COUNT where the constants don't say
uint GlassSurfaceCount()
{
	uint count = (gPushConstants.traced >> SHADER_TYPES_TRACED_GLASS_SURFACE_SHIFT) & 15u;
	return count == 0u ? SHADER_TYPES_CAUSTIC_SURFACE_COUNT : min(count, SHADER_TYPES_GLASS_SURFACE_MOST);
}

// how many metals a reflection's (reflection) or a refraction's path goes on off along their lobes
// (SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT, SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT; View > Ray Tracing..., Metal Bounces under
// each; see TracedMirror), 0 to SHADER_TYPES_METAL_BOUNCE_MOST: what a metal shows is its own reflection, which the lookups
// along it gave as the voxels' blur of the room, and an enclosed metal's as the room's light where it mirrors what is
// around it: the metal trays under the desks of the glTF research set's classroom, whose floors at a grazing view mirror
// their back walls, which mirror the wood above, came out grey where the reference's are the wood's orange (the user's
// report). past them a metal is shaded where the path met it. a refraction's are none by default: they cost glass-of-water's
// Main Transmissive 3.7 ms a frame at 1440p, its refractions nearly all ending on its metal table and backdrop
// whether a traced path takes light samples at its lobes (TracedPath; SHADER_TYPES_LAYERS_PATH_SAMPLES): the fragments'
// pipelines are specialized without where no refraction goes on off a metal, their last hits sampled as hits
// (TracedHitRadiance)
bool PathSamples()
{
	return !Skipped(SHADER_TYPES_LAYERS_PATH_SAMPLES);
}

// whether a path takes the reflection of every glass surface it goes into (TracedPath, a step of its loop each;
// SHADER_TYPES_TRACED_GLASS_REFLECTIONS, Scene::Settings::glassReflections), where the pipeline has the code for it
// (SHADER_TYPES_LAYERS_GLASS_REFLECTIONS)
bool GlassReflectionsOn()
{
	return !Skipped(SHADER_TYPES_LAYERS_GLASS_REFLECTIONS) && (gPushConstants.traced & SHADER_TYPES_TRACED_GLASS_REFLECTIONS) != 0u;
}

uint MetalBounceCount(bool reflection)
{
	uint shift = reflection ? SHADER_TYPES_TRACED_REFLECTION_METAL_BOUNCE_SHIFT : SHADER_TYPES_TRACED_REFRACTION_METAL_BOUNCE_SHIFT;
	return min((gPushConstants.traced >> shift) & 3u, SHADER_TYPES_METAL_BOUNCE_MOST);
}

// the glossy reflections' ray budget (SHADER_TYPES_TRACED_STRIDE_SHIFT; View > Ray Tracing...): a ray every stride-th pixel each way,
// 1, 2 or 4. the traced pixel of each stride's square is another every frame (ReflectionOffset), so that a still view's
// history holds a ray of every pixel in the end; the pixels between take the traced ones' around them
// (ReflectionFilter), which their history trusts as far as their lobe blurs that much anyway (ComputeReflectionTemporal)
uint ReflectionStride()
{
	return 1u << ((gPushConstants.traced >> SHADER_TYPES_TRACED_STRIDE_SHIFT) & 3u);
}

// the pixel of each stride's square traced this frame: in an order that puts a frame's far from the last's (a Bayer
// matrix's)
uint2 ReflectionOffset()
{
	static const uint kOrder4[16] = { 0u, 10u, 2u, 8u, 5u, 15u, 7u, 13u, 1u, 11u, 3u, 9u, 4u, 14u, 6u, 12u };
	static const uint kOrder2[4] = { 0u, 3u, 1u, 2u };
	uint stride = ReflectionStride();
	if (stride == 4u)
	{
		uint index = kOrder4[TracedFrame() & 15u];
		return uint2(index & 3u, index >> 2u);
	}
	if (stride == 2u)
	{
		uint index = kOrder2[TracedFrame() & 3u];
		return uint2(index & 1u, index >> 1u);
	}
	return uint2(0u, 0u);
}

bool ReflectionTracedAt(int2 pixel)
{
	uint stride = ReflectionStride();
	return stride == 1u || all((uint2(pixel) & (stride - 1u)) == ReflectionOffset());
}

// whether the shading here is the visibility buffer's (compute), whose reflections are glossy and left to the Reflection
// passes, rather than a fragment's (sharp: see TracedFragmentRays)
bool TracedGlossyHere()
{
	__stage_switch
	{
	case compute:
		return true;
	default:
		return false;
	}
}

// the visibility buffer's shading's glossy reflection at a pixel, which the Reflection Trace pass traces (see
// ComputeReflectionTrace): the ray's direction and the normal its lobe is about (octahedral, 32 bits each: the light
// sample's weight against the ray takes the lobe's density, which a mirror's narrow lobe makes sensitive to a normal's
// rounding, see TracedGlossyEmitters), and the indirect lighting's part of what is predicted along it (expected:
// ReflectionPredictedIndirect's, the trace adding the environment's; where it then writes the ray's radiance as a share
// of the prediction and its hit distance), and the specular's weight of the pixel's own
// prediction with the surface's roughness (see Shade; ComputeReflectionTemporal adds the filtered share's product with it
// to the main color); kReflectionUnknown in both where none is traced. in compute only: a fragment shader's storage
// writes turn its early depth test off, even on a path never taken (see GiMarch's cap)
void TracedReflectionRecord(uint2 pixel, float3 direction, float3 normal, float4 expected, float4 weight)
{
	__stage_switch
	{
	case compute:
		gRWTextures[SHADER_TYPES_REFLECTION_RAW_RW_TEXTURE][pixel] = expected;
		gRWTextures[SHADER_TYPES_REFLECTION_WEIGHT_RW_TEXTURE][pixel] = weight;
		gRWTextures[SHADER_TYPES_REFLECTION_RAY_RW_TEXTURE][pixel] = float4(GiOctahedral(direction), GiOctahedral(normal));
		return;
	case fragment:
		return;
	}
}

// and its clearcoat's reflection, which the pass traces sharp, as a fragment's (see Shade): the coat's dominant direction
// and roughness (the environment's prefiltering, which the trace stands in for), and the weight of the difference the
// trace makes to the coat's light (0 where none is traced)
void TracedCoatRecord(uint2 pixel, float3 direction, float roughness, float weight)
{
	__stage_switch
	{
	case compute:
		gRWTextures[SHADER_TYPES_REFLECTION_COAT_RW_TEXTURE][pixel] = float4(GiOctahedral(direction), roughness, weight);
		return;
	case fragment:
		return;
	}
}

// a ray cone (Akenine-Moller et al., "Texture Level of Detail Strategies for Real-Time Ray Tracing"): its width where it
// starts and how fast it widens along the ray (radians), which picks the mip level its hit samples textures at: without,
// a reflected texture's every texel shimmers as the camera moves
struct TracedCone
{
	float width;
	float spread;
};

// the cone of the pixel the shading's view sees position at: as wide as the pixel there, widening as the pixel's angle
// does (a mirror's reflection keeps it; a curved surface's would widen it more, which is left out)
TracedCone TracedPixelCone(float3 position)
{
	ViewData view = gViewData[gPushConstants.frameIndex][gShadingViewId];
	float4 clip = mul(view.viewProjection, float4(position, 1.0));
	float3 ndc = clip.xyz / clip.w;
	float4 beside = mul(view.inverseViewProjection, float4(ndc.x, ndc.y + 2.0 / max(view.viewport.w, 1.0), ndc.z, 1.0));
	TracedCone cone;
	cone.width = max(distance(beside.xyz / beside.w, position), 1e-6);
	cone.spread = cone.width / max(distance(view.eyePosition.xyz, position), 1e-6);
	return cone;
}

// the mip level a cone as wide as width (in world space) samples a texture view at, on a triangle of a world area whose
// corners' texcoords are texCoords: the texels across the width, by the triangle's texels per world area, plus the view's
// lod bias (as the main pass's, see SampleView)
float TracedConeLevel(TextureView view, float4 texCoords[3], float worldArea, float width)
{
	float2 uv0 = ViewTexCoord(view, texCoords[0]);
	float2 uv1 = ViewTexCoord(view, texCoords[1]);
	float2 uv2 = ViewTexCoord(view, texCoords[2]);
	float uvArea = abs((uv1.x - uv0.x) * (uv2.y - uv0.y) - (uv2.x - uv0.x) * (uv1.y - uv0.y)) * 0.5;
	uint textureWidth;
	uint textureHeight;
	uint levels;
	gTextures[NonUniformResourceIndex(view.textureId)].GetDimensions(0, textureWidth, textureHeight, levels);
	float texelsPerMeter = sqrt(uvArea * float(textureWidth) * float(textureHeight) / max(worldArea, 1e-12));
	return log2(max(width * texelsPerMeter, 1.0)) + gViewData[gPushConstants.frameIndex][gShadingViewId].textureLodBias;
}

// a texture view sampled at a hit's texcoords, at the level a cone of width samples it at
float4 TracedSample(uint viewId, float4 texCoords[3], float3 weights, float worldArea, float width)
{
	TextureView view = gTextureViews[viewId];
	float4 texCoord01 = texCoords[0] * weights.x + texCoords[1] * weights.y + texCoords[2] * weights.z;
	return SampleViewLevel(view, ViewTexCoord(view, texCoord01), TracedConeLevel(view, texCoords, worldArea, width));
}

// the lights that light a point a ray met: those of its cell of the finest clip whose box around the eye holds it (as
// the voxels are lit; cells: the range is of gGiLightIndices), else every one (the range is of gLights)
uint2 TracedLightRange(float3 position, out bool cells)
{
	uint frameIndex = gPushConstants.frameIndex;
	GiData gi = GiClip(0);
	cells = gi.enabled != 0u;
	if (!cells)
		return uint2(0u, gPushConstants.lightCount);
	uint clipIt = 0;
	for (; clipIt + 1u < gi.clipCount; clipIt++)
	{
		GiClipView clipView = GiClipViewAt(clipIt);
		if (all(abs(position - clipView.fadeCenter.xyz) < clipView.fadeExtent.xyz))
			break;
	}
	gi = GiClip(clipIt);
	float3 size = float3(GiLevelSize(gi, 0));
	float3 at = clamp((position - gi.volumeOrigin.xyz) / gi.volumeOrigin.w, 0.0, size - 1e-3);
	uint3 cell = min(uint3(at / size * float(SHADER_TYPES_GI_LIGHT_GRID)), uint3(SHADER_TYPES_GI_LIGHT_GRID - 1));
	return gGiLightCells[frameIndex][gi.lightCellFirst + (cell.z * SHADER_TYPES_GI_LIGHT_GRID + cell.y) * SHADER_TYPES_GI_LIGHT_GRID + cell.x];
}

// the radiance off what a ray (along direction) met, toward where it came from: the hit's material at its texcoords (its
// base color, metallic and roughness, the specular-glossiness model's too; not the extensions' layers, nor its normal
// map), lit as the voxels are (the lights of its cell of the finest clip holding it, see GiDirectRadiance, each with a
// shadow ray; every light where the indirect lighting is off) and by the indirect lighting at it (the probes' diffuse,
// and the environment's specular as much as they see of it, as Shade's), plus its emission. not the emissive surfaces'
// light where they are lights (see EmitterIrradiance, a screen's worth of traced pixels). a double sided triangle's back
// face as its front (see TracedRadiance for a single sided one's). coneWidth: the ray's cone's width at the hit.
// the indirect lighting at it is not in the result but asked for (indirect: TracedIndirectRequest), for the path to take
// with what else it asks for there (TracedPath)
float3 TracedHitRadiance(float3 direction, BvhHit hit, float3 position, float coneWidth, out TracedIndirectRequest indirect)
{
	indirect = TracedIndirectNone();
	uint frameIndex = gPushConstants.frameIndex;
	MaterialData material = gMaterialData[hit.flags >> SHADER_TYPES_BVH_TRIANGLE_MATERIAL_SHIFT];
	VertexP3fN3fTa4fT014fC4f corners[3] = {
		gVertexBuffer[gIndexBuffer[hit.firstIndex]],
		gVertexBuffer[gIndexBuffer[hit.firstIndex + 1u]],
		gVertexBuffer[gIndexBuffer[hit.firstIndex + 2u]],
	};
	float3 weights = float3(1.0 - hit.barycentrics.x - hit.barycentrics.y, hit.barycentrics.x, hit.barycentrics.y);
	float4 texCoords[3] = { corners[0].texCoord01, corners[1].texCoord01, corners[2].texCoord01 };
	// the triangle's area in world space (what moves: in the mesh's, at rest), and its vertices' normal placed by its
	// instance, facing the side the ray came from (what moves: the triangle's own, as the frame placed it)
	float3 positions[3] = { corners[0].position, corners[1].position, corners[2].position };
	float3 normal = hit.normal;
	if (hit.modelInstance != ~0u)
	{
		ModelInstance instance = gModelInstances[frameIndex][hit.modelInstance];
		for (uint cornerIt = 0; cornerIt < 3u; cornerIt++)
			positions[cornerIt] = mul(instance.modelTransform, float4(positions[cornerIt], 1.0)).xyz;
		float3 interpolated = corners[0].normal * weights.x + corners[1].normal * weights.y + corners[2].normal * weights.z;
		if (dot(interpolated, interpolated) > 1e-8)
		{
			float3 placed = normalize(mul(instance.inverseTransposeModelTransform, float4(interpolated, 0.0)).xyz);
			normal = dot(placed, hit.normal) < 0.0 ? -placed : placed;
		}
	}
	float worldArea = length(cross(positions[1] - positions[0], positions[2] - positions[0])) * 0.5;

	// the material, as ShadeFragment takes it (the vertex colors hold the diffuse color)
	float4 color = (corners[0].color * weights.x + corners[1].color * weights.y + corners[2].color * weights.z) * material.color;
	if ((material.flags & SHADER_TYPES_MATERIAL_FLAG_TEXTURE) != 0u)
		color *= TracedSample(material.baseColorView, texCoords, weights, worldArea, coneWidth);
	float3 emission = material.emissive.rgb;
	if (any(emission > 0.0) && (material.flags & SHADER_TYPES_MATERIAL_FLAG_EMISSIVE_TEXTURE) != 0u)
		emission *= EmissiveTexel(TracedSample(material.emissiveView, texCoords, weights, worldArea, coneWidth).rgb);
	if ((material.flags & SHADER_TYPES_MATERIAL_FLAG_UNLIT) != 0u)
		return color.rgb;
	Surface surface;
	surface.occlusion = 1.0;
	surface.normal = normal;
	surface.geometryNormal = hit.normal;
	surface.clearcoat = 0.0;
	surface.clearcoatRoughness = 0.0;
	surface.clearcoatNormal = normal;
	surface.sheenColor = 0.0;
	surface.sheenRoughness = 0.0;
	surface.transmitted = 0.0;
	surface.anisotropy = 0.0;
	surface.anisotropyT = 0.0;
	surface.anisotropyB = 0.0;
	surface.iridescence = 0.0;
	surface.iridescenceFresnel = 0.0;
	surface.diffuseTransmission = 0.0;
	surface.diffuseTransmissionColor = 0.0;
	surface.retroreflection = 0.0;
	surface.sea = 0.0;
	surface.seaUp = float3(0.0, 1.0, 0.0);
	surface.seaPlace = 0.0;
	surface.seaWide = 0.0;
	surface.seaFoam = 0.0;
	float4 specularColor = float4(material.specularColor.rgb, 1.0);
	if ((material.flags & SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS) != 0u)
	{
		surface.f0 = specularColor.rgb;
		surface.f90 = 1.0;
		surface.diffuseColor = color.rgb;
		surface.roughness = 1.0 - saturate(material.roughness);
	}
	else
	{
		float metallic = material.metallic;
		float roughness = material.roughness;
		if ((material.flags & SHADER_TYPES_MATERIAL_FLAG_METALLIC_ROUGHNESS_TEXTURE) != 0u)
		{
			float2 sample = TracedSample(material.metallicRoughnessView, texCoords, weights, worldArea, coneWidth).rg;
			roughness *= sample.r;
			metallic *= sample.g;
		}
		float3 dielectricF0 = DielectricFresnel0(material.specularColor.a, SurroundingIor(position), specularColor.rgb, material.specular);
		surface.f0 = lerp(dielectricF0, color.rgb, metallic);
		surface.f90 = lerp(material.specular, 1.0, metallic);
		surface.diffuseColor = lerp(color.rgb, float3(0.0), metallic);
		surface.roughness = roughness;
	}

	float3 view = -direction;
	float nDotV = max(dot(normal, view), 1e-4);
	// (the diffuse under the specular, as Shade's: SurfaceUnderSpecular)
	float3 specularShare = EnvironmentBrdf(surface.f0, surface.f90, surface.roughness, nDotV);
	SurfaceUnderSpecular(surface, specularShare);
	float3 radiance = emission;
	gTracedHitEmission = emission;
	gTracedHitPoint = position;
	gTracedHitEmitter = any(emission > 0.0) && EmittersLight();

	bool cells;
	uint2 range = TracedLightRange(position, cells);
	// the shadow rays start off the surface toward the light, by the cone's width there and a ten thousandth of the
	// distance (the hit's rounding). they meet no glass (its structure is the caustics' and the refractions' own), so
	// what the transmissive surfaces let through to the hit, and the caustics' light, are the shadow transmittance's where
	// the light's views hold the hit (see ShadowTransmittance), as the main pass takes them: without, the ground seen
	// through CausticSpheres' clear sphere was lit as if the sphere weren't there, neither its shadow nor its caustic
	bool transmittance = (gPushConstants.shadows & SHADER_TYPES_SHADOWS_TRANSMITTANCE) != 0u;
	float push = max(1.5 * coneWidth, 1e-4 * hit.t);
	for (uint lightIt = 0; lightIt < range.y; lightIt++)
	{
		uint lightIndex = cells ? gGiLightIndices[frameIndex][range.x + lightIt] : lightIt;
		LightData light = gLights[lightIndex];
		// (the light the sea's surface reflects up to the hit, over the water, see LightMirror: a second way in, from under
		// the mean level)
		float3 toMirror;
		float3 mirrored = LightMirror(lightIndex, light, position, hit.normal, toMirror);
		float mirrorNDotL = dot(normal, toMirror);
		if (any(mirrored > 0.0) && mirrorNDotL > 0.0)
			radiance += BaseLobe(surface, view, toMirror, mirrorNDotL) * mirrorNDotL * light.intensity.rgb * mirrored;
		float3 toLight;
		float falloff = LightFalloff(light, position, toLight);
		float nDotL = dot(normal, toLight);
		if (falloff <= 0.0 || nDotL <= 0.0)
			continue;
		// (its own shadow, where the Ocean Light volume's doesn't take its place under the sea, see LightWater)
		float3 through = 1.0;
		if (LightWaterHeld(lightIndex, light, position) < 1.0)
		{
			float side = dot(hit.normal, toLight) >= 0.0 ? 1.0 : -1.0;
			float reach = light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL ? kTracedFar : distance(light.positionRange.xyz, position) - push;
			if (ShadowOccluder(position + hit.normal * side * push, toLight, reach, true) >= 0.0)
				through = 0.0;
			ShadowMapPlace place;
			if (any(through > 0.0) && transmittance && PlaceInShadowMap(lightIndex, light, position, hit.normal, toLight, place) == kShadowMapPlaced)
				through = ShadowTransmittance(place, true);
		}
		// (under the sea: what it lets through, the light bent, see LightWater)
		through = LightWater(lightIndex, light, position, hit.normal, toLight, through);
		if (all(through <= 0.0))
			continue;
		nDotL = dot(normal, toLight);
		if (nDotL <= 0.0)
			continue;
		radiance += BaseLobe(surface, view, toLight, nDotL) * nDotL * light.intensity.rgb * falloff * through;
	}
	// the emissive surfaces' light. the diffuse: where the hit is on the screen, what the main pass gathered at its pixel
	// (TracedEmitterSeen: filtered and over frames), else what the hit's voxel keeps (TracedEmitterKept). the specular
	// (their highlights) is the path's light sample at the hit's lobe (see TracedPath), where the hit's specular takes at
	// least kTracedEmitterSpecularLeast of the light (metals, and what grazing angles make a mirror of): without, what the
	// emitters light was lit by the probes alone wherever a ray met it, and the glTF research set's glass-of-water, whose
	// backdrop and floor are rough metals an emissive quad lights, was black through the glass, 2.9 stops off its
	// reference (docs/research-scenes-plan.md, B1)
	if (EmittersLight())
	{
		// (none for a metal, which has no diffuse to take it). where the screen hides the hit while the emitters' caustics
		// are traced, the caustics' cells and the voxel's light but what solid glass gathers on its way
		// (TracedEmitterHidden): the voxels' light is the emitters' straight through the glass, which the caustics take
		// the place of
		if (any(surface.diffuseColor > 0.0))
		{
			bool hidden;
			float3 seen = TracedEmitterSeen(position, normal, hidden);
			if (seen.x < 0.0)
			{
				bool kept;
				seen = TracedEmitterKept(position, normal, hit.normal, kept);
				if (hidden && EmitterCausticsTraced())
				{
					float nearest = max(coneWidth, push);
					seen = TracedEmitterHidden(position, normal, hit.normal, push, nearest * nearest, seen, kept);
				}
			}
			radiance += surface.diffuseColor * seen;
		}
		// (where the path takes no light samples of its own, PathSamples: the hit's highlights, a point resampled from
		// candidates down the light tree, EmitterCandidates, and its shadow ray, EmitterShade, by the specular lobe)
		if (!PathSamples() && Luminance(specularShare) >= kTracedEmitterSpecularLeast)
		{
			EmitterRandom random = EmitterRandomAt(gFragmentPixel ^ uint2(0x2545u, 0xf491u), gEmitterData[frameIndex][0].frame);
			float nearest = max(coneWidth, push);
			EmitterReservoir reservoir = EmitterCandidates(position, normal, kTracedEmitterCandidateCount, nearest * nearest, random);
			bool visible;
			bool throughGlass; // (the highlights keep the light straight through glass, see EmitterGatheredByGlass)
			float3 irradiance = EmitterShade(reservoir, position, normal, push, nearest * nearest, true, true, false, visible, throughGlass);
			if (visible)
			{
				Surface specular = surface;
				specular.diffuseColor = 0.0;
				float3 toPoint = normalize(EmitterPointAt(reservoir.triangle, reservoir.barycentrics).position - position);
				radiance += BaseLobe(specular, view, toPoint, max(dot(normal, toPoint), 1e-4)) * irradiance;
			}
		}
	}

	indirect.wanted = true;
	indirect.position = position;
	indirect.normal = normal;
	indirect.direction = direction;
	indirect.roughness = surface.roughness;
	indirect.nearNormal = hit.normal;
	indirect.nearBias = push;
	indirect.width = coneWidth;
	indirect.diffuse = surface.diffuseColor;
	indirect.specular = specularShare;
	return radiance;
}

// the indirect lighting a path is still to take at a point it met (TracedIndirect's arguments), and by how much: its
// diffuse and its specular radiance, each by a weight (the hit's diffuse color and specular share, a glass surface's
// specular share alone). a path asks for it at up to two points, the first glass surface a reflection meets and what it
// meets of the opaque scene in the end, and takes both through one call after its queries (TracedPath). called where
// each was met, TracedIndirect was in the kernels twice, and it is half of what a traced hit's code is: the lookup of
// the hit's voxel and its sight rays, the lookup with masks, the near field's rays with their own hits' voxels and
// shadow rays, five copies of the BVHs' traversal each time. KosmicKrisp inlines every call, and the forward fragment
// kernels, which hold all of it, were 12 MB of Metal source with the default's groups skipped and 18 without, a minute
// or two to compile cold each (docs/backlog.md, "The forward fragment kernels' size")
struct TracedIndirectRequest
{
	bool wanted;
	float3 position;
	float3 normal;
	float3 direction;
	float roughness;
	float3 nearNormal;
	float nearBias;
	float width;
	float3 diffuse;
	float3 specular;
};

TracedIndirectRequest TracedIndirectNone()
{
	TracedIndirectRequest request = (TracedIndirectRequest)0;
	request.wanted = false;
	return request;
}

// the indirect light a traced ray's hit (at position; normal: its surface's) has where the view shows it: what the main
// pass's final gather has at the pixel the hit is in (GI Near Temporal's shown light, as GiNearAtFragment's, over its
// rays' known share, and the environment's as the clips let go of the point, as the main pass takes it), where that
// pixel's surface is the hit's (the near field's history's surfaces: its distance from the eye within a hundredth, its
// normal within 25 degrees) and its rays' light stands whole there (a tenth of them known, as the main pass's gathered);
// false where the hit is off the screen, something else is there, or the gather isn't on. a pixel's light is gathered
// where the point is, by rays from it: no voxel around it is read, so no rule about which of them it may take light from
// applies. a hit's own lookup reads the voxels around it, and where one of them holds the light of a place the hit
// doesn't see, it takes it: veach-ajar's left teapot (the glTF research set) stands on the table with its inside, closed
// by the lid, in the voxels at its foot, whose entries gather that inside's dark (their rays start on the pot's inner
// floor, seen from the voxel's center, which is in the pot); the hit's voxel is refused for it (GiHitVoxel's sight test of
// the marked ones), and the lookup without masks it falls back to took them and left out the table's own as far sides
// (GiFarSides): the glossy base reflected two dark spots where the reference shows the table's light (the user's report,
// 2026-12-09). the lookup's masks at such hits (a sight ray each of the 8 voxels of the clips) cost Bistro 0.65 to 2.8 ms
// a frame at 1440p, its Reflection Trace 0.26 to 2.06 of them; the pixel's light none (Reflection Trace 2.08 ms to 1.99,
// veach-ajar's at the user's pose 0.199 to 0.193). and it is the pixel's own light, where the lookup's is a voxel's, flat
// across it. a hit the view doesn't show (behind the eye, off the screen, hidden) takes the lookup still
bool TracedIndirectSeen(float3 position, float3 normal, out float3 light)
{
	light = 0.0;
	ViewData view = gViewData[gPushConstants.frameIndex][gShadingViewId];
	GiData gi = GiClip(0);
	if (gi.enabled == 0u || !GiNearAccumulated(gi) || gi.nearShow != 0u)
		return false;
	float4 clip = mul(view.viewProjection, float4(position, 1.0));
	if (clip.w <= 0.0)
		return false;
	float2 at = (clip.xy / clip.w * 0.5 + 0.5) * view.viewport.zw + view.viewport.xy;
	if (any(at < view.viewport.xy) || any(at >= view.viewport.xy + view.viewport.zw))
		return false;
	int2 texel = int2(at);
	uint current = gi.nearFrame & 1u;
	GiNearSurface surface = GiNearSurfaceLoad(gTextures[SHADER_TYPES_GI_NEAR_HISTORY_DISTANCE_TEXTURE + current], texel);
	float expected = distance(view.eyePosition.xyz, position);
	if (surface.distance < 0.0 || abs(surface.distance - expected) > 0.01 * expected || dot(surface.normal, normal) < 0.9)
		return false;
	float4 near = gTextures[SHADER_TYPES_GI_NEAR_SHOWN_TEXTURE + current].Load(int3(texel, 0));
	if (!(near.a >= kGiNearGatheredShare))
		return false;
	light = lerp(EnvironmentIrradiance(gEnvironment[0], normal, position.y), near.rgb / near.a, GiHeld(position));
	return true;
}

// the indirect lighting at a hit at position (normal, met along direction, of a roughness), as Shade takes it: the probes'
// diffuse where they cover it (none where a clip holds it but no probe sees it), else the environment's (indirect); and
// their light along the reflection where they cover it, else the environment's prefiltered for the roughness
// (specularRadiance). where the lookup barely sees its probes (GiLookupTrust), the light of near field rays of the hit's
// own (TracedNearLight: from its surface, nearNormal toward the ray, off it by nearBias; 0 for none) stands in for its
// second try, as the near field's does for the main pass's fragments (see GiNearIrradiance): the floor in front of
// Sponza's curtains, lit by that try from the courtyard beyond them, was the light the gold strip at their foot reflected
// in orange flames and blocks
void TracedIndirect(
	float3 position, float3 normal, float3 direction, float roughness, float3 nearNormal, float nearBias, float width, out float3 indirect,
	out float3 specularRadiance)
{
	EnvironmentData environment = gEnvironment[0];
	float3 reflected = DominantDirection(normal, reflect(direction, normal), roughness);
	specularRadiance = EnvironmentRadiance(environment, reflected, roughness);
	// (where the view shows the hit, the main pass's light at its pixel, TracedIndirectSeen, and no lookup: the specular
	// as Shade predicts it, the environment's along the reflection by how much of its irradiance that light reaches, and
	// that light itself as the hit gets rough. the pixel's light for the shiny specular as well put the diffuse light
	// where the reflection's is: the glTF research set's coffee-maker 0.371 blurred from its reference for 0.281, dragon
	// 0.133 for 0.110; this 0.280 and 0.110, as the lookup's specular, at a Reflection Trace in Bistro of 1.99 ms a frame
	// for that one's 2.08. the Reflection Trace pass's hits)
	if (TracedIndirectSeen(position, normal, indirect))
	{
		float3 irradiance = EnvironmentIrradiance(environment, normal, position.y);
		float seen = saturate(Luminance(indirect) / max(Luminance(irradiance), 1e-4));
		specularRadiance = lerp(specularRadiance * seen, indirect, ReflectionIndirectShare(roughness, EnvironmentSeenWhole(indirect, irradiance)));
		if (TracedGlossyHere())
			return;
		// (the fragments' hits, the sharp reflections' and the refractions': the specular the probes' light along the
		// reflection of the one voxel half a voxel off the hit along its normal, in the finest clip that holds it, which
		// the cache's entries light from the surface (see GiSurfaceBias); the prediction where that voxel holds none. the
		// prediction alone, or that light itself, left out the probes' light these hits reflect: the glTF research set's
		// glass-of-water, its table seen through the puddles darker, 0.288 blurred from its reference for 0.281, crown
		// 0.361 or 0.359 for 0.357; this 0.281 and 0.358. the lookup's 8 voxels for it, without their masks, cost what the
		// rest saves: Main Transmissive at 1440p in crown 7.05 ms a frame for 6.97, vintage-car 3.98 for 4.07; the one
		// voxel 6.54 for 6.79 and 3.87 for 4.04, as no read at all)
		uint clipCount = GiClip(0).clipCount;
		for (uint clipIt = 0; clipIt < clipCount; clipIt++)
		{
			GiData clip = GiClip(clipIt);
			int3 at = int3(floor(GiVoxelCoordinate(clip, position + normal * (0.5 * clip.volumeOrigin.w), 0)));
			if (!GiInside(at, GiLevelSize(clip, 0)))
				continue;
			GiSample held = GiSampleVoxel(GiClipViewAt(clipIt), at);
			if (held.valid)
				specularRadiance = GiEvaluate(held, reflected);
			break;
		}
		return;
	}
	GiData gi = GiClip(0);
	float voxel = nearBias > 0.0 && gi.enabled != 0u && gi.nearReach > 0.0 && GiTracesBvh(gi) ? GiNearVoxelSize(position) : 0.0;
	// (the clipmap's light alone, not the world cache's: at the reflections' and the refractions' hits its lookups took
	// 0.6 and 0.9 ms more a frame in Bistro at night, for a light they show blurred; docs/world-cache-plan.md, step 5)
	bool moving = false;
	// (where the surface cache lights the voxels: the light of the one voxel that stands for the hit, GiHitSample, and
	// where none does the lookup's 8 without their sides' masks. a mask is a sight ray for each of a lookup's voxels in
	// each of two clips, GiSeenAt: at every hit they were most of the Reflection Trace pass, in the glTF research set's
	// bathroom 18.3 ms a frame at 1440p balanced for 10.2, in its classroom 19.4 for 17.5, where choosing the voxel
	// traces as much, and the lookup without them alone showed what is behind the hit's surface, the window's casing in
	// the bathroom's mirror blown out. the fragments' hits too, the sharp reflections' and the refractions': Main
	// Transmissive 36.2 ms for 47.7 in vintage-car, 22.0 for 34.4 in crown, 17.0 for 25.5 in coffee-maker, 19.9 for 27.8
	// in cornell-caustic, 14.3 for 22.3 in bmw-m6, the images within 0.3 of 255 of what they were)
	bool single = gi.enabled != 0u && gi.trace == SHADER_TYPES_GI_TRACE_BVH && gi.cacheRayCount != 0u;
	GiSample sample;
	if (!(single && GiHitSample(gi, position, nearNormal, position - direction, sample)))
	{
		GiSeen seen = GiSeenNone();
		if (!single)
			seen = GiSeenAt(position, normal);
		sample = GiSampleSurface(position, normal, -direction, seen, voxel <= 0.0, moving, false);
	}
	// (and the blocks it reads are the cache's to trace and filter, as those the view's pixels read: GiMarkSeenHit;
	// width: the ray's cone's at the hit, negative for none. the visibility buffer's reflections' alone: in the
	// transmissive fragments' shader the stamps cost Bistro's Main Transmissive 1.7 ms a frame at 1440p, 5.7 to 7.4)
	if (TracedGlossyHere() && width >= 0.0 && !moving)
		GiMarkSeenHit(position, GiSurfaceBias(normal, -direction, false), width);
	float trust = voxel > 0.0 ? GiLookupTrust(sample) : 1.0;
	indirect = sample.valid ? GiEvaluate(sample, normal) : (sample.inside ? 0.0 : -1.0);
	if (indirect.x >= 0.0)
	{
		if (trust < 1.0)
			indirect = lerp(TracedNearLight(gi, position, nearNormal, nearBias, voxel, indirect), indirect, trust);
		// (the probes' light along the reflection whatever the roughness: the environment's by how much of its irradiance
		// the indirect light reaches, as Shade predicts a pixel's, was all of the sky wherever the light bounced indoors
		// outweighed what the sky gives that side, which facing down it always does: the metal trays under the desks of
		// the glTF research set's classroom reflect the desks' undersides, met at grazing angles, where the wood's Fresnel
		// made them mirrors of the sky, blue grey where the reference's are the wood's orange)
		specularRadiance = lerp(indirect, GiEvaluate(sample, reflected), trust);
	}
	else
		indirect = EnvironmentIrradiance(environment, normal, position.y);
}

// the emitters' light where a traced hit is on the screen (see TracedHitRadiance): what the main pass gathered at the
// pixel there (Emitter Temporal's history, the irradiance over pi, as EmitterIrradiance takes it: filtered and over
// frames, no ray), where that pixel's surface is the hit's (Emitter Temporal's pixel surfaces: its distance from the eye
// within a hundredth, its normal within 25 degrees); -1 where the hit is off the screen or something else is there
// (hidden: on the screen, behind what the pixel shows, which a refraction or a reflection shows: see TracedEmitterHidden).
// most of a refraction's hits are what the view shows behind the glass, and a mirror's what it shows in front: their
// own sample each cost Bistro at night 2.2 ms a frame at 1440p
float3 TracedEmitterSeen(float3 position, float3 normal, out bool hidden)
{
	hidden = false;
	EmitterData data = gEmitterData[gPushConstants.frameIndex][0];
	ViewData view = gViewData[gPushConstants.frameIndex][gShadingViewId];
	float4 clip = mul(view.viewProjection, float4(position, 1.0));
	if (clip.w <= 0.0)
		return -1.0;
	float2 at = (clip.xy / clip.w * 0.5 + 0.5) * view.viewport.zw + view.viewport.xy;
	if (any(at < view.viewport.xy) || any(at >= view.viewport.xy + view.viewport.zw))
		return -1.0;
	int2 texel = int2(at);
	uint current = data.frame & 1u;
	float2 seen = gTextures[SHADER_TYPES_EMITTER_PIXEL_SURFACE_TEXTURE + current].Load(int3(texel, 0)).xy;
	float expected = distance(view.eyePosition.xyz, position);
	hidden = seen.x < 0.0 || abs(seen.x - expected) > 0.01 * expected || dot(EmitterUnpackNormal(seen.y), normal) < 0.9;
	if (hidden)
		return -1.0;
	float4 light = gTextures[SHADER_TYPES_EMITTER_HISTORY_TEXTURE + current].Load(int3(texel, 0));
	return light.a >= 0.0 ? light.rgb + EmitterCausticsAt(texel) : -1.0;
}

// the light a refraction's hit (at position; normal: its triangle's, toward the ray) has where the view shows it (see
// TracedPath): the opaque scene's at the pixel the hit is in, which the Transmission pass copied before the transmissive
// phase drew (SHADER_TYPES_TRANSMISSION_TEXTURE: decompressed, and the air between the eye and it, which the copy has,
// taken back out, as TransmittedLight takes it), where that pixel's surface is the hit's (the Transmission pass's
// surfaces: its distance from the eye within a hundredth, its normal within 25 degrees); false where the hit is off the
// screen or something else is there. the light toward the eye, not along the ray (direction): only where the two are
// within the hit's specular lobe (its GGX alpha, the material's roughness factor's, which a texture can only lower: none
// where one does) or, for a dielectric, whose light is mostly its diffuse, within 30 degrees, and for a metal within 2.
// through a flat pane the ray leaves along the eye's own line; curved glass bends it, and a mirror shows the ray other
// things than the eye: the glTF research set's glass-of-water (rough metals behind a glass of water) 1.339 stops from its
// reference, blurred, by the eye's light alone, 1.262 by the lobe. shaded itself, a hit took the
// indirect lighting's voxels' light, which changes from one voxel to the next where the view sees a space a few of them
// across: the pontiac-gto's seats seen through its windows (the glTF research set) were blocks of a voxel's size, where
// the main pass's pixels have the near field's rays of their own
bool TracedScreenSeen(float3 position, float3 normal, float3 direction, uint materialIndex, out float3 radiance)
{
	radiance = 0.0;
	ViewData view = gViewData[gPushConstants.frameIndex][gShadingViewId];
	MaterialData material = gMaterialData[materialIndex];
	bool metal = (material.flags & SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS) != 0u || material.metallic >= 0.5;
	bool textured = (material.flags & (SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS | SHADER_TYPES_MATERIAL_FLAG_METALLIC_ROUGHNESS_TEXTURE)) != 0u;
	float alpha = textured ? 0.0 : material.roughness * material.roughness;
	float allowed = max(alpha, metal ? 0.035 : 0.52);
	if (dot(direction, normalize(position - view.eyePosition.xyz)) < cos(allowed))
		return false;
	float4 clip = mul(view.viewProjection, float4(position, 1.0));
	if (clip.w <= 0.0)
		return false;
	float2 local = clip.xy / clip.w * 0.5 + 0.5;
	float2 at = local * view.viewport.zw + view.viewport.xy;
	if (any(at < view.viewport.xy) || any(at >= view.viewport.xy + view.viewport.zw))
		return false;
	int3 texel = int3(int2(at), 0);
	float2 seen = gTextures[SHADER_TYPES_TRANSMISSION_SURFACE_TEXTURE].Load(texel).xy;
	float expected = distance(view.eyePosition.xyz, position);
	if (seen.x < 0.0 || abs(seen.x - expected) > 0.01 * expected || dot(EmitterUnpackNormal(seen.y), normal) < 0.9)
		return false;
	float4 copied = gTextures[SHADER_TYPES_TRANSMISSION_TEXTURE].Load(texel);
	radiance = TransmissionDecompress(copied.rgb, view.exposure);
	AerialPerspectiveData aerial = gAerialPerspectiveData[gPushConstants.frameIndex][0];
	if (aerial.enabled != 0u)
	{
		float3 airLight;
		float3 airTransmittance;
		AerialPerspectiveAt(aerial, local, gShadingViewId, expected, airLight, airTransmittance);
		radiance = max(radiance - copied.a * airLight, 0.0) / max(airTransmittance, 1e-6);
	}
	return true;
}

// the emitters' light at a traced hit the screen hides (TracedEmitterSeen's hidden) while their caustics are traced: the
// caustics' from the cells of the world the photons land in (EmitterCausticCellLight; geometryNormal: the hit's, toward
// the ray), and a light sample of the rest, its shadow ray stopping at solid glass as the screen's diffuse's do
// (EmitterShade; nearest2: how near an emitter point counts, squared). the voxels' light (TracedEmitterKept), which it
// took before, is the emitters' straight through the glass: cornell-caustic's back wall beside its cubes, seen through
// the water's front face where the screen has the cube, was lit straight through the waves and shadowed by the cube as if
// the water weren't there (the user's report, 2026-11-23: "an additional light"); the light the screen gathered nearest
// it on its own plane in its place, rings of taps around its place, drew blocks of the wall's caustics from elsewhere
// among patches of the voxels' where no ring met the wall ("broken and corrupted"). the irradiance over pi
// where the voxels keep light for the hit (kept, found: TracedEmitterKept's), the sample only says whether solid glass
// gathers its emitter's light on the way to the hit, shadowed or not (EmitterGatheredByGlass along the whole way), and
// where none does the light is the voxels', not the sample's own: a sample a pixel a frame is grain in a sharp
// reflection, which nothing filters, beside the voxels' smooth light where the hit is off the screen. the glTF research
// set's bathroom's wall in its mirror, where the bath hides it on the screen, was a patch of white grain beside the
// rest of the wall (the user's report, 2026-11-23: "bright speckled noise"), its lamps in glass globes that gather
// nothing. (by the sample's own answer, which is none where it is shadowed, the voxels' light came back in what
// cornell-caustic's cubes shadow)
float3 TracedEmitterHidden(float3 position, float3 normal, float3 geometryNormal, float push, float nearest2, float3 kept, bool found)
{
	float3 light = EmitterCausticCellLight(position, geometryNormal, false, 1);
	EmitterRandom random = EmitterRandomAt(gFragmentPixel ^ uint2(0x9e37u, 0x79b9u), gEmitterData[gPushConstants.frameIndex][0].frame);
	EmitterReservoir reservoir = EmitterCandidates(position, normal, kTracedEmitterCandidateCount, nearest2, random);
	if (reservoir.triangle == ~0u)
		return light + (found ? kept : 0.0);
	float3 origin = position + normal * push;
	float3 direction = EmitterPointAt(reservoir.triangle, reservoir.barycentrics).position - origin;
	float span = sqrt(dot(direction, direction));
	if (EmitterGatheredByGlass(origin, direction / max(span, 1e-30), span * 0.999))
		return light;
	if (found)
		return light + kept;
	bool visible;
	bool throughGlass;
	return light + EmitterShade(reservoir, position, normal, push, nearest2, true, true, false, visible, throughGlass) / kPi;
}

// the emitters' light a clip's voxels at a traced hit keep (see TracedEmitterKept): the 4 columns of voxels around it
// across its normal's main axis, each by its share; over pi. weights: the shares of those that keep any (0: none)
float3 TracedEmitterKeptIn(GiClipView clip, bool moves, float3 position, float3 normal, float3 geometryNormal, out float weights)
{
	uint3 size = clip.volumeSize.xyz;
	float3 along = abs(geometryNormal);
	int3 axis = int3(along.x >= along.y && along.x >= along.z, along.y > along.x && along.y >= along.z, along.z > along.x && along.z > along.y);
	int3 out = axis * int3(sign(geometryNormal));
	int3 acrossA = axis.x != 0 ? int3(0, 1, 0) : int3(1, 0, 0);
	int3 acrossB = axis.z != 0 ? int3(0, 1, 0) : int3(0, 0, 1);
	float3 coordinate = (position - clip.volumeOrigin.xyz) / clip.volumeOrigin.w - geometryNormal * 0.05;
	float3 tap = coordinate - 0.5;
	// (the columns' first voxels: the taps' across the axis, the hit's own along it)
	int3 base = int3(floor(tap)) * (1 - axis) + int3(floor(coordinate)) * axis;
	float2 fraction = float2(dot(tap - floor(tap), float3(acrossA)), dot(tap - floor(tap), float3(acrossB)));
	float3 light = 0.0;
	weights = 0.0;
	for (uint columnIt = 0; columnIt < 4u; columnIt++)
	{
		float weight = ((columnIt & 1u) != 0u ? fraction.x : 1.0 - fraction.x) * ((columnIt & 2u) != 0u ? fraction.y : 1.0 - fraction.y);
		if (weight <= 0.0)
			continue;
		int3 at = base + acrossA * int(columnIt & 1u) + acrossB * int(columnIt >> 1);
		for (uint tryIt = 0; tryIt < 2u; tryIt++, at += out)
		{
			if (any(at < 0) || any(at >= int3(size)))
				continue;
			uint index = clip.voxelFirst + GiVoxelIndex(uint3(at), size);
			GiVoxel voxel = GiLoadVoxel(index);
			if ((voxel.albedo >> 24) == 0u || dot(GiVoxelNormal(voxel.normal), geometryNormal) < 0.5)
				continue;
			bool still = true;
			if (moves)
			{
				GiVoxelSurface kept = gGiStaticVoxels[index];
				still = kept.albedo == voxel.albedo && kept.normal == voxel.normal;
			}
			uint2 kept = gGiKept[index];
			if (still && !GiKeptInside(kept))
			{
				light += weight * GiKeptIrradiance(kept, normal);
				weights += weight;
			}
			break;
		}
	}
	return weights > 0.0 ? light / (weights * kPi) : 0.0;
}

// the emitters' light the voxels at a traced hit keep (gGiKept: what arrives there and the way it arrives from, taken at
// a static voxel's voxelizing, GiEmitterKept, and made since by its entry of the surface cache), as the indirect
// lighting's rays' hits take it (GiHitLitAt): what arrives at the hit's normal, over pi. of the clips that light the hit,
// blended as their lookups are (GiSampleAt), the 4 columns of voxels around it across its normal's main axis
// (geometryNormal: the hit's, toward the ray), each by its share: in each the voxel at the hit's depth (a twentieth of
// a voxel into its surface) where it holds a surface facing the hit's way, else the one beside it out along the axis. a
// double sided sheet's two sides are each a voxel's, the one on its side (see GiVoxelSided), and the voxel a twentieth
// in is the other side's wherever the sheet is by a voxel's face: the glTF research set's bathroom's wallpaper is such
// a sheet, and all of it in the mirror took no emitters' light where the screen doesn't show it. the one voxel alone
// showed as squares of the last level's voxels' size while their light settled, 5 seconds there, and the finest clip
// alone a step where the next takes over (the user's report, 2026-11-23, "bright speckled noise" on the wall in the
// mirror). none (found) where every column moves (its light isn't kept apart), holds nothing facing so or an entry
// inside something. the voxel that stands for the hit by GiHitVoxel's search of the voxels beside it cost Bistro at
// night 1.2 ms a frame at 1440p
float3 TracedEmitterKept(float3 position, float3 normal, float3 geometryNormal, out bool found)
{
	found = false;
	GiData gi = GiClip(0);
	if (gi.enabled == 0u)
		return 0.0;
	bool moves = gi.moving != 0u;
	float3 light = 0.0;
	float remaining = 1.0;
	float covered = 0.0;
	for (uint clipIt = 0; clipIt < gi.clipCount && remaining > 0.0; clipIt++)
	{
		GiClipView clip = GiClipViewAt(clipIt);
		float weight = GiClipWeight(clip, position);
		if (weight <= 0.0)
			continue;
		float share = remaining * weight;
		remaining -= share;
		float weights;
		float3 kept = TracedEmitterKeptIn(clip, moves, position, normal, geometryNormal, weights);
		if (weights <= 0.0)
			continue;
		light += share * kept;
		covered += share;
	}
	found = covered > 0.0;
	return found ? light / covered : 0.0;
}

// the near field rays a traced hit's light takes where its lookup is weak (see TracedIndirect): one, a frame's of the
// frames' that the Reflection passes filter for the visibility buffer's glossy reflections and the upscaler averages for
// a fragment's sharp ones and its refractions (four a fragment showed nothing more, still or moving, nor sixteen, and
// were half of what Bistro's panes cost the transmissive phase through the BVHs)
static const uint kTracedNearRayCount = 1u;

// the light near field rays from a traced hit gather (at position, normal toward the side the ray came from, off it by
// bias, in voxels voxel big; GiNearTrace), cosine distributed about the normal by the pixel and the frame (TracedRandom,
// offset from the glossy lobe's); fallback where none knows
float3 TracedNearLight(GiData gi, float3 position, float3 normal, float bias, float voxel, float3 fallback)
{
	uint count = kTracedNearRayCount;
	float2 first = TracedRandom(gFragmentPixel + uint2(17u, 59u));
	float3 t;
	float3 b;
	ShadowBasis(normal, t, b);
	float3 light = 0.0;
	float known = 0.0;
	for (uint rayIt = 0; rayIt < count; rayIt++)
	{
		float2 u = frac(first + float(rayIt) * kR2);
		float2 disk = sqrt(u.x) * float2(cos(kTwoPi * u.y), sin(kTwoPi * u.y));
		float3 direction = normalize(disk.x * t + disk.y * b + sqrt(max(1.0 - dot(disk, disk), 0.0)) * normal);
		float4 ray = GiNearTrace<kGiHitTraced>(gi, position, normal, direction, bias, voxel, false, GiScreenNone());
		if (ray.a < 0.0)
			continue;
		light += ray.rgb;
		known += 1.0;
	}
	return known > 0.0 ? light / known : fallback;
}

// the radiance along a ray from origin: what it meets of the acceleration structures (what moves too, alpha masks cut
// out), shaded, else the environment along it, prefiltered for the roughness of the surface it leaves (as Shade looks
// it up: the sky's sun, and a panorama's dominant lights, only where that is under the first prefiltered level's, see
// EnvironmentRadiance; a rougher surface's highlight is theirs as lights, and a glossy ray meeting the sun's disk took
// it twice, a sample thousands of times the sky's). cone: the ray's at origin. t: how far it met something
// (kTracedMissDistance where nothing). valid: false where it met a single sided triangle's back, which says it started
// inside something or looks where the triangle isn't drawn from, so what it would show isn't known here: the callers keep
// what the shading would have taken without it. shaded, such a hit was black (from inside, every light's shadowed and the
// probes see nothing): USDShaderBallForGltf's glass shell, its refraction leaving at its thickness inside the core.
// moving: whether what it met moves (BvhHit::moves).
//
// without ray queries (a Mac by default) the BVHs are traversed instead (see BvhTraceInstances): a hit is shaded as a
// ray query's (what moves by its triangle's own normal: the moving BVH's hit names no instance), and a traversal that
// hit its step cap isn't known (valid false)
//
// a transmissive surface gives its reflection of what is around it, as a hit's specular is taken (TracedIndirect: the
// environment as much as the probes see of it; not its own traced reflections), and the light through it (TracedPath, as
// the traced refractions take it), from inside its volume out of it (what is in the glass, a mosquito in amber,
// reflecting); valid as the path's. the opaque scene's structures hold no glass, and the rays passed through it: glass was
// missing from every reflection, CausticSpheres' amber sphere from its clear sphere's
//
// lobe, take, least, highlights, own: the emitters' highlights, as TracedPath's
float3 TracedRadiance(
	float3 origin, float3 direction, TracedCone cone, float roughness, TracedLobe lobe, float3 take, float least, out float t, out bool valid,
	out bool moving, out float3 highlights, out float3 own)
{
	GlassPath path;
	path.origin = origin;
	path.direction = direction;
	path.throughput = 1.0;
	path.inside = false;
	path.attenuationColor = 1.0;
	path.attenuationDistance = 0.0;
	return TracedPath(
		path, cone, 0.0, roughness, 1u + GlassSurfaceCount() + MetalBounceCount(true), true, lobe, take, least, t, valid, moving,
		highlights, own);
}

// whether a path goes on off what it met (see TracedPath): an opaque metal up to a glossy roughness (at the hit, its
// material's factors by its texture, as TracedHitRadiance takes them, metallic at least a half and roughness up to
// kTracedMirrorRoughnessMost) met from its front; along a direction of its lobe about its vertices' normal there
// (TracedLobeReflection, as a glossy reflection's ray is drawn: the mirror's for a smooth one; above the triangle,
// TracedAboveGeometry), its throughput by the metal's specular (its base color, the vertex colors' by its texture,
// Fresnel's to white toward grazing), the lobe's average of what it meets as the split sum takes it. by the factors alone,
// MetalRoughSpheres' (whose metallic and roughness are a texture's, the factors 1) were no mirror, and a sphere's
// reflection of another showed it shaded by the probes' light, grey and blurred where the sky beside it was sharp.
// coneWidth: the ray's cone's width at the hit (the
// textures' level). lobe: where it went on, for the path's
// light sample there, the metal's highlights (but its push, which the path's cone gives). reflected as a mirror, a rough
// metal's highlights were left out: the glTF research set's glass-of-water, whose floor mirrors its backdrop, both metals
// of a roughness of 0.32 an emissive quad lights by their highlights alone, showed the floor near black where the
// reference's is a light grey. bounce: how many the path went on off before, for numbers of its own
bool TracedMirror(inout GlassPath path, BvhHit hit, uint bounce, float coneWidth, out TracedLobe lobe)
{
	lobe = TracedLobeNone();
	if (!BvhHitSomething(hit) || hit.capped || (!hit.frontFace && (hit.flags & SHADER_TYPES_BVH_TRIANGLE_FLAG_DOUBLE_SIDED) == 0u))
		return false;
	MaterialData material = gMaterialData[hit.flags >> SHADER_TYPES_BVH_TRIANGLE_MATERIAL_SHIFT];
	// (a texture only lowers the factors: a metallic factor under a half is no metal wherever the texture is)
	if (material.metallic < 0.5 || (material.flags & SHADER_TYPES_MATERIAL_FLAG_SPECULAR_GLOSSINESS) != 0u)
		return false;
	VertexP3fN3fTa4fT014fC4f corners[3] = {
		gVertexBuffer[gIndexBuffer[hit.firstIndex]],
		gVertexBuffer[gIndexBuffer[hit.firstIndex + 1u]],
		gVertexBuffer[gIndexBuffer[hit.firstIndex + 2u]],
	};
	float3 weights = float3(1.0 - hit.barycentrics.x - hit.barycentrics.y, hit.barycentrics.x, hit.barycentrics.y);
	float4 texCoords[3] = { corners[0].texCoord01, corners[1].texCoord01, corners[2].texCoord01 };
	float3 positions[3] = { corners[0].position, corners[1].position, corners[2].position };
	float3 view = -path.direction;
	float3 geometryNormal = dot(hit.normal, view) >= 0.0 ? hit.normal : -hit.normal;
	float3 normal = geometryNormal;
	if (hit.modelInstance != ~0u)
	{
		ModelInstance instance = gModelInstances[gPushConstants.frameIndex][hit.modelInstance];
		for (uint cornerIt = 0; cornerIt < 3u; cornerIt++)
			positions[cornerIt] = mul(instance.modelTransform, float4(positions[cornerIt], 1.0)).xyz;
		float3 interpolated = corners[0].normal * weights.x + corners[1].normal * weights.y + corners[2].normal * weights.z;
		if (dot(interpolated, interpolated) > 1e-8)
		{
			float3 placed = normalize(mul(instance.inverseTransposeModelTransform, float4(interpolated, 0.0)).xyz);
			normal = dot(placed, geometryNormal) < 0.0 ? -placed : placed;
		}
	}
	float worldArea = length(cross(positions[1] - positions[0], positions[2] - positions[0])) * 0.5;
	float metallic = material.metallic;
	float roughness = material.roughness;
	if ((material.flags & SHADER_TYPES_MATERIAL_FLAG_METALLIC_ROUGHNESS_TEXTURE) != 0u)
	{
		float2 sample = TracedSample(material.metallicRoughnessView, texCoords, weights, worldArea, coneWidth).rg;
		roughness *= sample.r;
		metallic *= sample.g;
	}
	if (metallic < 0.5 || roughness > kTracedMirrorRoughnessMost)
		return false;
	float3 color = (corners[0].color.rgb * weights.x + corners[1].color.rgb * weights.y + corners[2].color.rgb * weights.z) * material.color.rgb;
	if ((material.flags & SHADER_TYPES_MATERIAL_FLAG_TEXTURE) != 0u)
		color *= TracedSample(material.baseColorView, texCoords, weights, worldArea, coneWidth).rgb;
	float3 position = path.origin + path.direction * hit.t;
	float nDotV = max(dot(normal, view), 1e-4);
	float3 specular = EnvironmentBrdf(lerp(float3(0.04), color, metallic), 1.0, roughness, nDotV);
	float alpha = max(roughness * roughness, 1e-3);
	// (numbers of their own, each bounce's: the pixel's glossy ray's are TracedRandom's of the frame, which would tie the
	// directions)
	EmitterRandom random = EmitterRandomAt(gFragmentPixel ^ uint2(0x3c6eu + bounce * 0x9e37u, 0xa54fu), TracedFrame());
	float2 u = float2(random.Next(), random.Next());
	path.throughput *= specular;
	path.direction = TracedAboveGeometry(TracedLobeReflection(normal, view, alpha, u), geometryNormal);
	path.origin = position + geometryNormal * max(1e-4 * hit.t, 1e-4);
	lobe.position = position;
	lobe.geometryNormal = geometryNormal;
	lobe.normal = normal;
	lobe.view = view;
	lobe.alpha = alpha;
	lobe.through = path.throughput;
	lobe.direction = path.direction;
	lobe.drawn = true;
	return true;
}

// the lights' highlights at a metal a path went on off (its lobe, TracedMirror's): each light of its place
// (TracedLightRange) by the lobe's density toward it (TracedGlossyDensity: the lobe's average of the light, as the
// emitters' highlights are taken, TracedGlossyEmitters) and what the path takes of the lobe (its through), with a shadow
// ray where that is a thousandth of white at the view's exposure or more (a smooth metal's highlight is a spot: few of
// its points trace one). what the path goes on to meets no light of these (a ray meets no point or direction), and
// without, the metals a reflection showed had no highlights: MetalRoughSpheres' in each other, where shaded at the hit
// (TracedHitRadiance) they had the sun's. not what transmissive surfaces let through to it (ShadowTransmittance)
float3 TracedLobeLights(TracedLobe at)
{
	uint frameIndex = gPushConstants.frameIndex;
	bool cells;
	uint2 range = TracedLightRange(at.position, cells);
	float least = 1e-3 / max(gViewData[frameIndex][gShadingViewId].exposure, 1e-6);
	float3 total = 0.0;
	for (uint lightIt = 0; lightIt < range.y; lightIt++)
	{
		uint lightIndex = cells ? gGiLightIndices[frameIndex][range.x + lightIt] : lightIt;
		LightData light = gLights[lightIndex];
		float3 toLight;
		float falloff = LightFalloff(light, at.position, toLight);
		if (falloff <= 0.0 || dot(at.geometryNormal, toLight) <= 0.0)
			continue;
		float3 gives = at.through * TracedGlossyDensity(at.normal, at.view, at.alpha, toLight) * light.intensity.rgb * falloff;
		if (!(Luminance(gives) >= least))
			continue;
		// (its own shadow, where the Ocean Light volume's doesn't take its place under the sea, see LightWater)
		float shadow = 1.0;
		if (LightWaterHeld(lightIndex, light, at.position) < 1.0)
		{
			float reach = light.type == SHADER_TYPES_LIGHT_TYPE_DIRECTIONAL ? kTracedFar : distance(light.positionRange.xyz, at.position) - at.push;
			if (ShadowOccluder(at.position + at.geometryNormal * at.push, toLight, reach, true) >= 0.0)
				shadow = 0.0;
		}
		// (under the sea: what it lets through, the light bent, see LightWater)
		float3 water = LightWater(lightIndex, light, at.position, at.geometryNormal, toLight, float3(shadow));
		if (all(water <= 0.0))
			continue;
		total += any(water != 1.0) ? at.through * TracedGlossyDensity(at.normal, at.view, at.alpha, toLight) * light.intensity.rgb * falloff * water : gives;
	}
	return total;
}

// the light along a path (see GlassPath) from where it is, through the transmissive surfaces (GlassPathStep), to what it
// meets of the opaque scene (TracedShade) or the environment (prefiltered for roughness), less what the surfaces keep, in
// at most queryCount queries. cone: the ray's where it started, traveled along the path to its origin. reflection: a
// reflection's ray (TracedRadiance), which may start inside a volume (where it meets its back), and takes the first
// surface's reflection; else the path's inside says. t: as TracedRadiance's, of its first query. valid: as TracedRadiance's,
// and false where its last query met glass still. moving: as TracedRadiance's, or the glass crossed moves.
//
// the emitters' highlights, where emissive surfaces are lights (EmittersLight), apart from the rest (the Reflection Trace
// pass caps the rest alone): a light sample at each of the path's specular lobes (TracedGlossyEmitters, through one call in
// a loop the compiler doesn't unroll): lobe, the one its first direction was drawn from where it has one (the visibility
// buffer's glossy ray's: ComputeReflectionTrace; else TracedLobeNone), each metal it went on off (TracedMirror), and what
// it met in the end, where its specular takes at least kTracedEmitterSpecularLeast of the light; and what it met of the
// emitters, weighed against the light sample of the lobe its last direction was drawn from by the balance heuristic (all
// of it where none was). one way for every path: the forward pass's refractions went on off the metals behind glass with
// no light sample there, their highlights left to the few rays that met an emitter, which the upscaler's history took as
// noise (glass-of-water's glass grey and grainy where its backdrop shows through). take and least: the light samples'
// Russian roulette (TracedGlossyEmitters'; least 0, none). highlights: theirs along the path; own: the first lobe's,
// which the air between the eye and the surface alone dims
//
// one loop of queries the compiler doesn't unroll (one BvhTraceInstances call), and what shades a hit (TracedShade: the
// hit's lights and their shadow rays, the probes, the near field's rays) and the indirect light (TracedIndirect) once after
// it: a reflection's first query and the path through the glass after it each had a copy, which made the kernels tracing
// them megabytes of Metal source on KosmicKrisp (see ComputeReflectionTrace), and shaded in the loop, the lanes whose
// paths ended at different queries took turns (glass-of-water's frame 21.4 ms to 24.3 at 1440p). where a path takes the
// reflection of every glass surface it goes into (GlassReflectionsOn), the query after the surface's is its reflection's
// (a ray along the mirror direction from the surface's side, through the opaque scene), whose hit is shaded where the
// path's last is, before it, the queries going on after (an outer loop, which runs once where they are off). as a
// function of its own, called at the surface, it put a second copy of all that in the kernels, and D3D12's (without
// specialization constants, which leave it out elsewhere while it is off) became more than WARP runs: its device was
// lost drawing them
float3 TracedPath(
	GlassPath path, TracedCone cone, float traveled, float roughness, uint queryCount, bool reflection, TracedLobe lobe, float3 take,
	float least, out float t, out bool valid, out bool moving, out float3 highlights, out float3 own)
{
	uint frameIndex = gPushConstants.frameIndex;
	float3 light = 0.0;
	t = kTracedMissDistance;
	valid = false;
	moving = false;
	bool going = true;
	// whether the path's last stretch leaves a transmissive surface (TracedShade's fromGlass): a refraction's from its
	// start, a reflection's once it crossed glass, neither once it went on off a metal since
	bool fromGlass = !reflection;
	BvhHit hit = BvhNothing(kTracedFar);
	gTracedHitEmission = 0.0;
	gTracedHitEmitter = false;
	// the lobes the light samples are taken at (see above), and the last one a direction was drawn from (~0u, none)
	TracedLobe lobes[kTracedLobeCount];
	lobes[0] = lobe;
	uint lobeCount = 1u;
	uint lastDrawn = lobe.drawn ? 0u : ~0u;
	uint bouncesLeft = MetalBounceCount(reflection);
	// a glass surface's reflection, which the query after the surface's traces before the path goes on
	// (GlassReflectionsOn): from origin along direction, its light by weight, the cone there
	bool mirroring = false;
	float3 mirrorOrigin = 0.0;
	float3 mirrorDirection = 0.0;
	float3 mirrorWeight = 0.0;
	TracedCone mirrorCone = cone;
	// the indirect light asked for (TracedIndirectRequest): at a reflection's first glass surface, and at what is shaded,
	// both taken after the queries, through one call
	TracedIndirectRequest requests[2] = {TracedIndirectNone(), TracedIndirectNone()};
	uint queryIt = 0;
	// what is shaded in turn: the path's last hit, after each glass surface's reflection it took before it (none where
	// they are off, and then this runs once: not marked [loop], so that the compiler makes it straight code there; where
	// they may be on its count isn't known, and it isn't unrolled)
	for (;;)
	{
		// the queries up to what is shaded next: the path's last (the opaque scene, or nothing met), or a glass surface's
		// reflection's, the query after the surface's, which the surface adds to the queries (so that the path keeps its
		// count; a loop over every query, as it was: one counting the path's alone, a reflection's query uncounted, took the
		// Reflection Trace kernel from 168 registers to 128 on NVIDIA's driver, more spilled, coffee-maker's pass 1.21 ms
		// to 1.55)
		bool mirror = false;
		bool reached = false;
		[loop]
		for (; queryIt < queryCount && (going || mirroring); queryIt++)
		{
			mirror = GlassReflectionsOn() && mirroring;
			mirroring = false;
			float3 origin = mirror ? mirrorOrigin : path.origin;
			float3 direction = mirror ? mirrorDirection : path.direction;
			// (the path's queries meet the glass too where the pipeline has it, a reflection's the opaque scene alone; where
			// it hasn't, none is met, which the constants say, and what is done at glass is left out)
			bool glassLayer = (kSkippedLayers & SHADER_TYPES_LAYERS_GLASS) == 0u;
			uint mask = SHADER_TYPES_BVH_TRACE_MASK_STATIC | SHADER_TYPES_BVH_TRACE_MASK_MOVING |
				(glassLayer && !mirror ? SHADER_TYPES_BVH_TRACE_MASK_GLASS : 0u);
			uint instance;
			hit = BvhTraceInstances(origin, direction, kTracedFar, false, mask, GiAlphaMask(), instance);
			bool glass = glassLayer &&
				(instance == SHADER_TYPES_BVH_TRACE_INSTANCE_GLASS || instance == SHADER_TYPES_BVH_TRACE_INSTANCE_MOVING_GLASS);
			reached = mirror || !glass;
			// (the reflection's hit shaded next, its query counted)
			if (mirror)
			{
				queryIt++;
				break;
			}
			uint query = queryIt;
			if (query == 0u && BvhHitSomething(hit))
				t = hit.t;
			going = glass;
			// (a path goes on off a metal it met, a reflection's and a refraction's each as many times as theirs say:
			// MetalBounceCount, TracedMirror)
			TracedLobe bounce;
			if (!glass && bouncesLeft > 0u && query + 1u < queryCount && TracedMirror(path, hit, lobeCount - 1u, cone.width + cone.spread * (traveled + hit.t), bounce))
			{
				bouncesLeft--;
				moving = moving || hit.moves;
				fromGlass = false;
				// (the cone widens by the metal's lobe from there, as the glossy ray's does by the pixel's; the shadow ray
				// leaves by its width there, as a hit's does)
				cone.width += cone.spread * (traveled + hit.t);
				bounce.push = max(1.5 * cone.width, 1e-4 * hit.t);
				cone.spread += bounce.alpha;
				traveled = 0.0;
				lastDrawn = lobeCount;
				lobes[lobeCount] = bounce;
				lobeCount++;
				reached = false;
				going = true;
				continue;
			}
			if (glass)
			{
				fromGlass = true;
				moving = moving || hit.moves;
				GlassSurface surface = GlassSurfaceAt(path.origin, path.direction, hit, frameIndex);
				if (reflection && query == 0u)
				{
					path.inside = TransmissionSolid(surface.material.transmission.y) && !hit.frontFace;
					// (inside, it absorbs as the volume it met the back of does, from where it started)
					path.attenuationColor = path.inside ? surface.material.attenuationColor.rgb : float3(1.0);
					path.attenuationDistance = path.inside ? surface.material.transmission.z : 0.0;
					// (the surface's reflection from the indirect lighting, where it isn't traced: GlassReflectionsOn, below)
					if (!path.inside && !GlassReflectionsOn())
					{
						float glassRoughness = surface.material.roughness;
						if ((surface.material.flags & SHADER_TYPES_MATERIAL_FLAG_METALLIC_ROUGHNESS_TEXTURE) != 0u)
						{
							TextureView textureView = gTextureViews[surface.material.metallicRoughnessView];
							glassRoughness *= SampleViewLevel(textureView, ViewTexCoord(textureView, surface.texCoord01), 0.0).r;
						}
						float nDotV = max(dot(surface.normal, -path.direction), 1e-4);
						requests[0].wanted = true;
						requests[0].position = surface.position;
						requests[0].normal = surface.normal;
						requests[0].direction = path.direction;
						requests[0].roughness = glassRoughness;
						requests[0].nearNormal = surface.normal;
						requests[0].nearBias = 0.0;
						requests[0].width = -1.0;
						requests[0].diffuse = 0.0;
						requests[0].specular = EnvironmentBrdf(float3(surface.f0), 1.0, glassRoughness, nDotV);
					}
				}
				traveled += hit.t;
				// going into the surface (not out of a volume, whose reflection goes back inside), its reflection, by the
				// Fresnel GlassPathStep leaves out of what goes through (a thin wall's two faces: twice that, less what goes
				// back and forth between them), traced the next step: what a glass's far surfaces mirror, which a path took
				// none of past the first, the light panels beside the glTF research set's coffee-maker on its carafe's back wall
				if (GlassReflectionsOn() && !path.inside)
				{
					float fresnel = FresnelSchlick(float3(surface.f0), 1.0, saturate(dot(-path.direction, surface.normal))).r;
					float share = TransmissionSolid(surface.material.transmission.y) ? fresnel : 2.0 * fresnel / (1.0 + fresnel);
					mirroring = true;
					queryCount++;
					mirrorOrigin = surface.position + surface.normal * surface.eps;
					mirrorDirection = reflect(path.direction, surface.normal);
					mirrorWeight = path.throughput * share;
					mirrorCone = cone;
					mirrorCone.width += cone.spread * traveled;
				}
				if (!GlassPathStep(path, surface, frameIndex, true))
				{
					valid = true;
					going = false;
				}
			}
		}
		requests[1] = TracedIndirectNone();
		if (reached)
		{
			float3 origin = mirror ? mirrorOrigin : path.origin;
			float3 direction = mirror ? mirrorDirection : path.direction;
			// (a refraction's hit the view shows: the light the main pass gave it, TracedScreenSeen, and no shading of its
			// own; not once the path went on off a metal, whose lobe's light sample the hit's emission would then be counted
			// beside)
			float3 seen;
			if (!mirror && !reflection && lobeCount == 1u && BvhHitSomething(hit) && !hit.capped && TracedScreenSeen(origin + direction * hit.t, hit.normal, direction, hit.flags >> SHADER_TYPES_BVH_TRIANGLE_MATERIAL_SHIFT, seen))
			{
				valid = true;
				moving = moving || hit.moves;
				light += path.throughput * seen;
			}
			else
			{
				if (!mirror)
					cone.width += cone.spread * traveled;
				float shadedT;
				bool shadedValid;
				bool shadedMoving;
				float3 radiance = TracedShade(
					hit, origin, direction, mirror ? mirrorCone : cone, mirror ? 0.0 : roughness, mirror || fromGlass, shadedT, shadedValid,
					shadedMoving, requests[1]);
				moving = moving || shadedMoving;
				if (mirror)
				{
					// (by its share, none where what it met isn't known; the hit's emission, point and whether it is an
					// emitter are the path's last hit's, which follows, none until then: see highlights below)
					light += shadedValid ? mirrorWeight * radiance : float3(0.0);
					requests[1].wanted = requests[1].wanted && shadedValid;
					requests[1].diffuse *= mirrorWeight;
					requests[1].specular *= mirrorWeight;
					gTracedHitEmission = 0.0;
					gTracedHitEmitter = false;
				}
				else
				{
					valid = shadedValid;
					light += path.throughput * radiance;
					gTracedHitEmission *= path.throughput;
					// (what it met's own lobe, the last: see TracedHitRadiance's request)
					if (PathSamples() && requests[1].wanted && Luminance(requests[1].specular) >= kTracedEmitterSpecularLeast)
					{
						TracedLobe last;
						last.position = requests[1].position;
						last.geometryNormal = requests[1].nearNormal;
						last.normal = requests[1].normal;
						last.view = -requests[1].direction;
						last.alpha = max(requests[1].roughness * requests[1].roughness, 1e-3);
						last.push = requests[1].nearBias;
						last.through = requests[1].specular * path.throughput;
						last.direction = requests[1].direction;
						last.drawn = false;
						lobes[lobeCount] = last;
						lobeCount++;
					}
					requests[1].diffuse *= path.throughput;
					requests[1].specular *= path.throughput;
				}
			}
		}
		[loop]
		for (uint requestIt = 0; requestIt < 2u; requestIt++)
		{
			TracedIndirectRequest request = requests[requestIt];
			if (!request.wanted)
				continue;
			float3 indirect;
			float3 specularRadiance;
			TracedIndirect(
				request.position, request.normal, request.direction, request.roughness, request.nearNormal, request.nearBias, request.width,
				indirect, specularRadiance);
			light += request.diffuse * indirect + request.specular * specularRadiance;
		}
		requests[0] = TracedIndirectNone();
		// (on after a reflection's hit, the path itself still to shade; done after the path's, or where its queries ran out,
		// and at once where the reflections are off, the pipeline's constants saying so where they can)
		if (!GlassReflectionsOn() || !reached || !mirror)
			break;
	}
	// the lights' highlights at the metals it went on off (the lobes after the first, which directions were drawn from:
	// the first is the pixel's own, whose shading has them, the last hit's lobe TracedHitRadiance's)
	[loop]
	for (uint bounceIt = 1u; bounceIt < lobeCount; bounceIt++)
	{
		TracedLobe at = lobes[bounceIt];
		if (at.drawn && any(at.through > 0.0))
			light += TracedLobeLights(at);
	}
	highlights = 0.0;
	own = 0.0;
	if (PathSamples() && EmittersLight())
	{
		// what the path met of the emitters, by its share against the light sample of the lobe its last direction was drawn
		// from (the lobe's density toward it against the light samples', EmitterDensity)
		if (gTracedHitEmitter)
		{
			float share = 1.0;
			if (lastDrawn != ~0u)
			{
				TracedLobe drawn = lobes[lastDrawn];
				float lobeDensity = TracedGlossyDensity(drawn.normal, drawn.view, drawn.alpha, drawn.direction);
				float lightDensity = EmitterDensity(drawn.position, drawn.normal, gTracedHitPoint);
				share = lobeDensity + lightDensity > 0.0 ? lobeDensity / (lobeDensity + lightDensity) : 1.0;
			}
			light -= gTracedHitEmission;
			highlights += gTracedHitEmission * share;
		}
		[loop]
		for (uint lobeIt = 0; lobeIt < lobeCount; lobeIt++)
		{
			TracedLobe at = lobes[lobeIt];
			if (!any(at.through > 0.0))
				continue;
			float3 sampled = at.through * TracedGlossyEmitters(
											  at.position, at.geometryNormal, at.normal, at.view, at.alpha, at.push, at.push * at.push, take * at.through, least,
											  gFragmentPixel ^ (uint2(0x9e37u, 0x79b9u) * lobeIt), at.drawn);
			if (lobeIt == 0u)
				own += sampled;
			else
				highlights += sampled;
		}
	}
	return light;
}

// what TracedRadiance gives of a ray's hit (or of nothing met). fromGlass: the ray leaves a transmissive surface (a
// refraction's, or a reflection's once it crossed glass), so a single sided triangle's back it meets is of something the
// glass is set into, whose inside isn't modelled, and is shaded as its front: ABeautifulGame's glass balls are sunk into
// their pawns and brass collars, modelled by their outsides alone. dropped as unknown, what the bottoms of the balls
// refract took the screen space lookup, which fades to the environment toward the view's edges; passed, as the rasterizer
// culls them, the pawns' tops showed through them in jagged holes (MosquitoInAmber's body, some of whose triangles face
// inward, comes out in lit facets instead). a ray leaving an opaque surface keeps the rule: it may have started inside
// something
float3 TracedShade(
	BvhHit hit, float3 origin, float3 direction, TracedCone cone, float roughness, bool fromGlass, out float t, out bool valid,
	out bool moving, out TracedIndirectRequest indirect)
{
	indirect = TracedIndirectNone();
	valid = true;
	moving = false;
	// (a BVH's traversal that ran into its step cap: what the ray would have met isn't known)
	if (hit.capped)
	{
		t = kTracedMissDistance;
		valid = false;
		return 0.0;
	}
	if (!BvhHitSomething(hit))
	{
		t = kTracedMissDistance;
		// (under the sea, the water's environment: EnvironmentUnderWater)
		float3 water;
		if (EnvironmentUnderWater(gEnvironment[0], origin, direction, water))
			return water;
		// through the fog near the ground toward the sky along the ray (FogToSkyFrom), as the shading's environment is
		float3 fogLight;
		float3 fogTransmittance;
		FogToSkyFrom(gAerialPerspectiveData[gPushConstants.frameIndex][0], direction, origin, roughness, fogLight, fogTransmittance);
		return EnvironmentRadiance(gEnvironment[0], direction, roughness) * fogTransmittance + fogLight;
	}
	t = hit.t;
	moving = hit.moves;
	if (!fromGlass && !hit.frontFace && (hit.flags & SHADER_TYPES_BVH_TRIANGLE_FLAG_DOUBLE_SIDED) == 0u)
	{
		valid = false;
		return 0.0;
	}
	return TracedHitRadiance(direction, hit, origin + direction * hit.t, cone.width + cone.spread * hit.t, indirect);
}

// a reflection a normal map turned below the geometry, turned to skim it instead (see TracedReflection)
float3 TracedAboveGeometry(float3 direction, float3 geometryNormal)
{
	float below = dot(direction, geometryNormal) - 0.02;
	return below < 0.0 ? normalize(direction - geometryNormal * below) : direction;
}

// the radiance a surface at position reflects along direction from (its reflection's dominant direction, see Shade, or
// a direction of its lobe, see TracedGlossyDirection, whose width widens the cone: spread). the ray starts off the
// surface on the side it goes to (the geometry's, facing the viewer), by a pixel and a half and a ten thousandth of the
// distance from the eye (the depth's and the structures' rounding), as the traced shadows' rays do; a normal map that
// turns it below the geometry has it skim the surface instead, which it would otherwise meet at once. roughness, t,
// valid, moving, take, least, highlights, own: as TracedRadiance's; lobe: the surface's, where the direction was drawn
// from it (its push, the ray's own, set here), else TracedLobeNone
float3 TracedReflection(
	float3 position, float3 geometryNormal, float3 direction, float spread, float roughness, TracedLobe lobe, float3 take, float least,
	out float t, out bool valid, out bool moving, out float3 highlights, out float3 own)
{
	TracedCone cone = TracedPixelCone(position);
	cone.spread += spread;
	direction = TracedAboveGeometry(direction, geometryNormal);
	float3 eye = gViewData[gPushConstants.frameIndex][gShadingViewId].eyePosition.xyz;
	float push = max(1.5 * cone.width, 1e-4 * distance(eye, position));
	lobe.push = push;
	lobe.direction = direction;
	return TracedRadiance(position + geometryNormal * push, direction, cone, roughness, lobe, take, least, t, valid, moving, highlights, own);
}

// a pixel's point of the unit square for the frame: Roberts' R2 sequence over the frames, offset per pixel by interleaved
// gradient noise (each coordinate its own), so that neighbors sample other directions and each pixel all of them in turn
float2 TracedRandom(uint2 pixel)
{
	return TracedRandom(pixel, TracedFrame());
}

// and its index-th point (several a frame: see TransmittedLobeRay)
float2 TracedRandom(uint2 pixel, uint index)
{
	float2 at = float2(pixel);
	float2 offset = float2(
		InterleavedGradientNoise(at),
		InterleavedGradientNoise((at + 17.0).yx));
	return frac(offset + float(index & 0xffffu) * kR2);
}

// a microfacet normal of the GGX lobe of alpha about +z, by the normals visible from view (in the same frame, z up):
// Heitz, "Sampling the GGX Distribution of Visible Normals" (2018). u: a point of the unit square
float3 TracedVisibleNormal(float3 view, float alpha, float2 u)
{
	float3 stretched = normalize(float3(alpha * view.x, alpha * view.y, view.z));
	float lengthSquared = stretched.x * stretched.x + stretched.y * stretched.y;
	float3 t1 = lengthSquared > 0.0 ? float3(-stretched.y, stretched.x, 0.0) * rsqrt(lengthSquared) : float3(1.0, 0.0, 0.0);
	float3 t2 = cross(stretched, t1);
	float r = sqrt(u.x);
	float phi = kTwoPi * u.y;
	float p1 = r * cos(phi);
	float p2 = r * sin(phi);
	float s = 0.5 * (1.0 + stretched.z);
	p2 = (1.0 - s) * sqrt(max(1.0 - p1 * p1, 0.0)) + s * p2;
	float3 normal = p1 * t1 + p2 * t2 + sqrt(max(1.0 - p1 * p1 - p2 * p2, 0.0)) * stretched;
	return normalize(float3(alpha * normal.x, alpha * normal.y, max(normal.z, 1e-6)));
}

// the visibility buffer's glossy reflection's direction at its pixel (see Shade): view reflected about a normal of the GGX
// lobe of the roughness (TracedVisibleNormal; the mirror direction where that falls below the surface), whose ray the
// Reflection Trace pass traces: one sample, which the Reflection passes filter over the surface and over frames, and the
// average of which is the lobe's (what the split sum's first term prefilters the environment by)
float3 TracedGlossyDirection(float3 geometryNormal, float3 normal, float3 view, float roughness, uint2 pixel)
{
	float alpha = max(roughness * roughness, 1e-3);
	// as traced, for what is predicted along it (see Shade): along the direction below the geometry, the prediction saw
	// the ground where the ray skimming it saw the sky, and the edges of Bistro's lamp posts and scooter came out bright
	return TracedAboveGeometry(TracedLobeReflection(normal, view, alpha, TracedRandom(pixel)), geometryNormal);
}

// a glossy ray's direction through the surface instead (see ShadeSeaBelow): view refracted through a normal of the GGX lobe
// of the roughness about normal (on view's side), by the normals visible from view, index the index on view's side over the
// other's; along fallback where that facet reflects all of it
float3 TracedGlossyRefraction(float3 normal, float3 view, float roughness, float index, float3 fallback, uint2 pixel)
{
	float alpha = max(roughness * roughness, 1e-3);
	float3 tangent = normalize(abs(normal.z) < 0.999 ? cross(float3(0.0, 0.0, 1.0), normal) : cross(float3(1.0, 0.0, 0.0), normal));
	float3 bitangent = cross(normal, tangent);
	float3 local = normalize(float3(dot(view, tangent), dot(view, bitangent), max(dot(view, normal), 1e-4)));
	float3 h = TracedVisibleNormal(local, alpha, TracedRandom(pixel));
	float3 direction = refract(-view, h.x * tangent + h.y * bitangent + h.z * normal, index);
	return dot(direction, normal) < 0.0 ? direction : fallback;
}

// view reflected about a normal of the GGX lobe of alpha about normal, by the normals visible from view
// (TracedVisibleNormal, u a point of the unit square); the mirror direction where that falls below the surface. the
// glossy reflections' rays (TracedGlossyDirection) and a reflection's path off a metal (TracedMirror), whose density
// toward a direction is TracedGlossyDensity's
float3 TracedLobeReflection(float3 normal, float3 view, float alpha, float2 u)
{
	float3 tangent = normalize(abs(normal.z) < 0.999 ? cross(float3(0.0, 0.0, 1.0), normal) : cross(float3(1.0, 0.0, 0.0), normal));
	float3 bitangent = cross(normal, tangent);
	float3 local = normalize(float3(dot(view, tangent), dot(view, bitangent), max(dot(view, normal), 1e-4)));
	float3 h = TracedVisibleNormal(local, alpha, u);
	float3 direction = reflect(-view, h.x * tangent + h.y * bitangent + h.z * normal);
	return dot(direction, normal) > 0.0 ? direction : reflect(-view, normal);
}

// the density, per solid angle, of a glossy ray's direction (TracedGlossyDirection: view reflected about a normal of the
// GGX lobe of alpha about normal, by the normals visible from view) toward direction: the visible normals' density at the
// half vector over the reflection's Jacobian, G1(view) D(h) / (4 n.v); 0 below the surface
float TracedGlossyDensity(float3 normal, float3 view, float alpha, float3 direction)
{
	if (dot(normal, direction) <= 0.0)
		return 0.0;
	float nDotV = max(dot(normal, view), 1e-4);
	float nDotH = saturate(dot(normal, normalize(view + direction)));
	float alpha2 = alpha * alpha;
	float d = nDotH * nDotH * (alpha2 - 1.0) + 1.0;
	float g1 = 2.0 * nDotV / (nDotV + sqrt(alpha2 + (1.0 - alpha2) * nDotV * nDotV));
	return g1 * alpha2 / (kPi * d * d) / (4.0 * nDotV);
}

// the emitters' highlights in a glossy reflection (docs/research-scenes-plan.md, C1): a light sample beside its ray, an
// emitter point resampled (RIS) from kTracedGlossyEmitterCandidateCount candidates (EmitterPick's, a point of each) by
// what it gives the lobe (its emission's luminance by the lobe's density toward it, TracedGlossyDensity, and its area's
// solid angle), shadowed by a ray from off the surface (push, along geometryNormal), weighed against the ray meeting it by
// chance by the balance heuristic (the light's density EmitterDensity's, the lobe's its own: see ComputeReflectionTrace
// for the ray's share). its estimate of the lobe's average of the emitters' light, as the ray's radiance is of all of it.
// a point nearer than nearest (squared) is taken as that far, as the emitters' samples take it. take: what the pixel
// takes of the estimate (its weight over the ray's prediction, see ComputeReflectionTrace), least: kTracedGlossyEmitterTracedLeast
// of white at the view's exposure, below which the shadow ray is a gamble (by the estimate unshadowed, as the pixel takes it).
// balanced: weighed against a ray drawn from the lobe (see TracedPath's lobes); else the estimate is all of the highlights
// (the last hit's lobe, which nothing is drawn from)
float3 TracedGlossyEmitters(
	float3 position, float3 geometryNormal, float3 normal, float3 view, float alpha, float push, float nearest2, float3 take, float least, uint2 pixel,
	bool balanced)
{
	EmitterRandom random = EmitterRandomAt(pixel ^ uint2(0x7f4au, 0x1b87u), TracedFrame());
	EmitterReservoir reservoir = EmitterEmpty();
	// the chosen candidate's point, the lobe's density toward it, and what it gives the lobe unshadowed (by its emission)
	EmitterPoint chosen;
	chosen.position = 0.0;
	chosen.normal = 0.0;
	chosen.emission = 0.0;
	chosen.area = 0.0;
	chosen.doubleSided = false;
	float chosenLobe = 0.0;
	float chosenGives = 0.0;
	for (uint candidateIt = 0; candidateIt < kTracedGlossyEmitterCandidateCount; candidateIt++)
	{
		float probability;
		uint triangle = EmitterPick(random, position, normal, probability);
		float2 barycentrics = EmitterBarycentrics(random);
		if (triangle == ~0u)
			continue;
		EmitterPoint point = EmitterPointAt(triangle, barycentrics);
		float3 offset = point.position - position;
		float distance2 = dot(offset, offset);
		float3 toPoint = offset * rsqrt(max(distance2, 1e-30));
		float emitted = -dot(point.normal, toPoint);
		if (point.doubleSided)
			emitted = abs(emitted);
		float lobe = dot(geometryNormal, toPoint) > 0.0 ? TracedGlossyDensity(normal, view, alpha, toPoint) : 0.0;
		float gives = lobe * max(emitted, 0.0) / max(distance2, nearest2);
		float target = Luminance(point.emission) * gives;
		// its density per area: the triangle's probability, uniformly over it
		if (reservoir.Add(triangle, barycentrics, target, target * point.area / max(probability, 1e-30), random))
		{
			chosen = point;
			chosenLobe = lobe;
			chosenGives = gives;
		}
	}
	reservoir.count = float(kTracedGlossyEmitterCandidateCount);
	reservoir.Finish();
	if (reservoir.triangle == ~0u)
		return 0.0;
	float3 estimate = chosen.emission * chosenGives * reservoir.weight;
	if (balanced)
	{
		float light = EmitterDensity(position, normal, chosen.position);
		estimate *= light / (light + chosenLobe);
	}
	// Russian roulette on the shadow ray, by what the pixel would take of the estimate
	float takes = Luminance(take * estimate);
	if (takes < least)
	{
		float chance = takes / least;
		if (!(random.Next() < chance))
			return 0.0;
		estimate /= chance;
	}
	float3 origin = position + geometryNormal * push;
	float3 ray = chosen.position - origin;
	float span = length(ray);
	if (ShadowOccluder(origin, ray / max(span, 1e-30), span * 0.999, gEmitterData[gPushConstants.frameIndex][0].movingBvh != 0u) >= 0.0)
		return 0.0;
	return estimate;
}

// a fragment's sharp rays from its point at position (see kTracedFragmentBase), those traced says (none in compute):
// light their light (rgb, and in a 1 where what it met is known, see TracedRadiance's valid; 0 where none is traced).
// the reflections leave the surface as TracedReflection's ray does. the refractions from the surface along their
// directions (into its volume, refracted: volume; through a thin wall, as the view goes), through the transmissive
// surfaces as the caustics' photons go (TracedPath, GlassPathStep: out of the volume where it meets its back, refracted,
// or reflected back in where it can't leave; into or through the glass beyond), to what they meet of the opaque scene,
// less what the surfaces past this one keep (this one's own attenuation and Fresnel are TransmittedLight's). the opaque
// scene's structures hold no glass, and the ray used to pass through its own volume without leaving it: a ball showed what
// is behind it shifted rather than turned upside down, CausticSpheres' clear sphere the ground beyond its shadow, lit. the
// glass that moves is in a structure of its own, refit each frame (see AccelerationStructures). from the surface, not from
// where the screen space lookup has the ray leave the volume (at the material's thickness along the ray, see
// TransmittedLight): USDShaderBallForGltf's glass shell has a thickness of up to 8.9 in a model a tenth of a unit
// across, which put the exit inside the core (its back met: black) or past everything (the environment's), a wavy border
// between the two.
//
// all through one loop the compiler doesn't unroll, so that what shades a hit (TracedPath) is in the fragment shader
// once: traced where each was taken, every ray (the base's and the clearcoat's reflections, the refraction, a refraction
// of each color in dispersion's loop) had a copy, and the main pass's fragment shader was 22.5 MB of Metal source on
// KosmicKrisp, its pipeline half a minute to make cold
void TracedFragmentRays(
	float3 position, float3 geometryNormal, float3 directions[kTracedFragmentRayCount], bool traced[kTracedFragmentRayCount],
	bool volume, float3 attenuationColor, float attenuationDistance, out float4 light[kTracedFragmentRayCount])
{
	TracedCone cone = TracedPixelCone(position);
	float3 eye = gViewData[gPushConstants.frameIndex][gShadingViewId].eyePosition.xyz;
	float rounding = 1e-4 * distance(eye, position);
	[loop]
	for (uint rayIt = 0; rayIt < kTracedFragmentRayCount; rayIt++)
	{
		light[rayIt] = 0.0;
		if (traced[rayIt])
		{
			bool refraction = rayIt >= kTracedFragmentRefraction;
			GlassPath path;
			path.direction = refraction ? directions[rayIt] : TracedAboveGeometry(directions[rayIt], geometryNormal);
			// (into a solid from just inside its surface, as a glass step leaves one (GlassRounding), not a pixel's
			// width along the ray, which started past the back of a pane about as thick or just before it: the
			// pontiac-gto's side windows' rays (a pixel some 4 mm there) met no glass in some places and went straight
			// on, and in others met it within a millimetre and were still in it when their queries ran out, the screen
			// space lookup's light then: squares of the one among the other)
			float push = max((refraction ? 1.0 : 1.5) * cone.width, rounding);
			if (refraction && volume)
				push = GlassRounding(position, eye);
			path.origin = position + (refraction ? path.direction : geometryNormal) * push;
			path.throughput = 1.0;
			path.inside = refraction && volume;
			// (a refraction into the volume absorbs as the surface's material has it, along the path to where it leaves:
			// see GlassPathStep's alongPath; TransmittedLight leaves the thickness's absorption out of it)
			path.attenuationColor = path.inside ? attenuationColor : float3(1.0);
			path.attenuationDistance = path.inside ? attenuationDistance : 0.0;
			float t;
			bool valid;
			bool moving;
			// (sharp, drawn from no lobe of the surface's; the highlights along the path all taken, no roulette)
			float3 highlights;
			float3 own;
			float3 radiance = TracedPath(
				path, cone, refraction ? push : 0.0, 0.0,
				(refraction ? GlassSurfaceCount() : 1u + kTracedReflectionGlassSurfaceCount) + MetalBounceCount(!refraction), !refraction, TracedLobeNone(),
				float3(1.0), 0.0, t, valid, moving, highlights, own);
			radiance += highlights;
			// through the air between the surface and what the ray met, as if that lay along the eye's ray that much
			// farther (AerialPerspectiveBetween); a miss has the fog toward the sky (TracedShade)
			if (valid && t < kTracedMissDistance)
			{
				float3 airLight;
				float3 airTransmittance;
				float near = distance(eye, position);
				AerialPerspectiveBetween(near, near + t, airLight, airTransmittance);
				radiance = radiance * airTransmittance + airLight;
			}
			light[rayIt] = float4(radiance, valid ? 1.0 : 0.0);
		}
	}
}

// the Reflection List pass: the pixels whose reflection rays the Reflection Trace pass traces (gReflectionList, see
// SHADER_TYPES_REFLECTION_LIST_FIRST_PIXEL_WORD), a thread per pixel traced this frame: on a budget (ReflectionStride) each
// stride's square's pixel of the frame (the filter fills the pixels between), and of them those with a ray recorded,
// the glossy one or the clearcoat's (whose sharp ray, its light going straight to the main color, is recorded at every
// pixel's stride alone: see Shade). a wave's listed together (one atomic), its indirect dispatch's group count raised to
// take them. a thread per pixel of the frame, the trace's lanes waited on the few of their warps that had a ray: three
// quarters of its groups at a ray every 2nd pixel each way had none in reach, and of the warps with any, 64% of their lanes
// were busy in Bistro at night and 32% in San Miguel
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeReflectionList(uint3 dispatchThreadId: SV_DispatchThreadID)
{
	uint2 extent;
	gTextures[SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE].GetDimensions(extent.x, extent.y);
	int2 pixel = int2(dispatchThreadId.xy) * int(ReflectionStride()) + int2(ReflectionOffset());
	bool listed = false;
	if (all(pixel < int2(extent)))
		listed = gTextures[SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE].Load(int3(pixel, 0)).a >= 0.0 ||
				 gTextures[SHADER_TYPES_REFLECTION_COAT_TEXTURE].Load(int3(pixel, 0)).w > 0.0;
	// (the lanes listed below this one: WavePrefixCountBits, which slang's Metal target doesn't have, as GiVoxelizeSampleTogether)
	uint below = WavePrefixSum(listed ? 1u : 0u);
	uint count = WaveActiveSum(listed ? 1u : 0u);
	if (count == 0u)
		return;
	uint first = 0u;
	if (WaveIsFirstLane())
	{
		InterlockedAdd(gReflectionList[SHADER_TYPES_REFLECTION_LIST_PIXEL_COUNT_WORD], count, first);
		InterlockedMax(
			gReflectionList[0],
			(first + count + SHADER_TYPES_REFLECTION_TRACE_GROUP_THREAD_COUNT - 1u) / SHADER_TYPES_REFLECTION_TRACE_GROUP_THREAD_COUNT);
	}
	first = WaveReadLaneFirst(first);
	if (listed)
		gReflectionList[SHADER_TYPES_REFLECTION_LIST_FIRST_PIXEL_WORD + first + below] = uint(pixel.x) | (uint(pixel.y) << 16u);
}

// the visibility buffer's reflections, traced (the Reflection Trace pass, after Main Visibility, whose shading records
// their rays: see TracedReflectionRecord, TracedCoatRecord), from each pixel's point (its depth) off its geometry (the
// pre-pass's normal): the glossy ray's radiance as a share of what was predicted along it (the prediction itself where
// what it met isn't known), and its hit distance, which the Reflection passes filter; and the clearcoat's sharp
// reflection's difference from the environment prefiltered along it, by its weight, added to the main color. both rays go
// through one call in a loop the compiler doesn't unroll, so that what shades a hit (TracedPath: the glass, the hit's
// lights and their shadow rays, the probes, the near field's rays) is in the kernel once: traced in the shading itself, a
// copy for each ray made the visibility buffer's generic kernel 31.5 MB of Metal source on KosmicKrisp, which took two
// minutes to compile. a thread per pixel the Reflection List pass listed (see ComputeReflectionList)
[shader("compute")]
[numthreads(SHADER_TYPES_REFLECTION_TRACE_GROUP_THREAD_COUNT, 1, 1)]
void ComputeReflectionTrace(uint3 dispatchThreadId: SV_DispatchThreadID)
{
	if (dispatchThreadId.x >= gReflectionList[SHADER_TYPES_REFLECTION_LIST_PIXEL_COUNT_WORD])
		return;
	uint packed = gReflectionList[SHADER_TYPES_REFLECTION_LIST_FIRST_PIXEL_WORD + dispatchThreadId.x];
	int2 pixel = int2(packed & 0xffffu, packed >> 16u);
	float4 weight = gTextures[SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE].Load(int3(pixel, 0));
	bool glossy = weight.a >= 0.0;
	float4 coat = gTextures[SHADER_TYPES_REFLECTION_COAT_TEXTURE].Load(int3(pixel, 0));
	ViewData view;
	uint viewId;
	ShadowSurface surface;
	if ((!glossy && coat.w <= 0.0) || !ViewAt(pixel, view, viewId) || !ShadowSurfaceAt(pixel, view, surface))
		return;
	gShadingViewId = viewId;
	gFragmentPixel = uint2(pixel);
	float4 ray = gTextures[SHADER_TYPES_REFLECTION_RAY_TEXTURE].Load(int3(pixel, 0));
	uint rayEnd = coat.w > 0.0 ? 2u : 1u;
	[loop]
	for (uint rayIt = glossy ? 0u : 1u; rayIt < rayEnd; rayIt++)
	{
		bool isCoat = rayIt == 1u;
		float3 direction = GiFromOctahedral(isCoat ? coat.xy : ray.xy);
		// the glossy ray's cone widens by its lobe (as its alpha); the coat's is a mirror's, as a fragment's sharp one
		float roughness = isCoat ? 0.0 : ReflectionRoughness(weight.a);
		float spread = isCoat ? 0.0 : max(roughness * roughness, 1e-3);
		// (a ray through the surface, the sea's seen from under the water (ShadeSeaBelow, ReflectionThrough): it starts off the
		// surface on its other side, and the lobe's light samples are a reflection's, none)
		bool through = !isCoat && ReflectionThrough(weight.a);
		// what was predicted along the glossy ray (see Shade), which its sample is a share of (below): the environment's
		// through the fog, and the lookup's part the shading recorded (ReflectionPredicted's parts; a ray through the sea's
		// surface the sky's alone, SeaBelowSky's); the lobe it was drawn from, the pixel's, whose light sample is the path's
		// first (TracedPath; the coat's is a mirror's, none); and what the pixel takes of the light, for the light samples'
		// Russian roulette
		float3 expected = 0.0;
		if (!isCoat)
			expected = ReflectionPredictedFrom(
				ReflectionPredictedEnvironment(
					gEnvironment[0], gAerialPerspectiveData[gPushConstants.frameIndex][0], surface.position, direction, roughness, !through),
				gRWTextures[SHADER_TYPES_REFLECTION_RAW_RW_TEXTURE][pixel]);
		float3 predicted = expected + kReflectionPredictionLeast / max(view.exposure, 1e-6);
		float3 side = through ? -surface.normal : surface.normal;
		TracedLobe lobe = TracedLobeNone();
		if (!isCoat && !through)
		{
			lobe.position = surface.position;
			lobe.geometryNormal = surface.normal;
			lobe.normal = GiFromOctahedral(ray.zw);
			lobe.view = normalize(view.eyePosition.xyz - surface.position);
			lobe.alpha = max(roughness * roughness, 1e-3);
			lobe.through = 1.0;
			lobe.drawn = true;
		}
		float3 take = isCoat ? float3(coat.w) : weight.rgb / predicted;
		float t;
		bool valid;
		bool moving;
		float3 highlights;
		float3 own;
		float3 radiance = TracedReflection(
			surface.position, side, direction, spread, roughness, lobe, take, kTracedGlossyEmitterTracedLeast / max(view.exposure, 1e-6), t,
			valid, moving, highlights, own);
		// through the air between the surface and what the ray met, as if that lay along the eye's ray that much farther
		// (AerialPerspectiveBetween; the pixel's own light sample isn't along it); a miss has the fog toward the sky
		// (TracedShade). (not a ray through the surface, which goes on in the other medium than the eye's ray: none between)
		if (valid && t < kTracedMissDistance && !through)
		{
			float3 airLight;
			float3 airTransmittance;
			float near = distance(view.eyePosition.xyz, surface.position);
			AerialPerspectiveBetween(near, near + t, airLight, airTransmittance);
			radiance = radiance * airTransmittance + airLight;
			highlights *= airTransmittance;
		}
		if (isCoat)
		{
			if (valid)
				gMainColor[pixel] += float4(coat.w * (radiance + highlights + own - EnvironmentRadiance(gEnvironment[0], direction, coat.z)), 0.0);
		}
		else
		{
			// where what the ray met isn't known (see TracedRadiance), what they predict, unblurred. a sample whose light
			// the pixel takes (by the weight, as ComputeReflectionTemporal adds it) is far brighter than white at the view's
			// exposure is taken as a few times that: one that met what is very bright (a lamp's bulb, the sun's glint off a
			// mirror), which the filter spread into a square, alone among its neighbors'; tonemapped, they look the same. by
			// the light the pixel takes, not the sample's own: a lobe's average of what it met, a bright window over a part
			// of it, is what a faint specular takes a share of, and bathroom2's wooden floor (a coat reflecting some 5% of
			// it) lost most of the emissive window's glossy reflection, whose samples were taken as 8 times white. the
			// emitters' highlights (TracedPath's: what the ray met of them by the balance heuristic's share, the light
			// samples the rest) aren't capped, a small bright light's highlight being theirs (the cap had the smooth plate's
			// image of veach-mis's smallest sphere dark in its center), but where the surface moves, as white at most
			// (kReflectionMovingHighlightMostWhite): there the history holds a sample for a frame or two
			// (ComputeReflectionTemporal), and the few of a smooth sea's rays that met a buoy's small lamp showed as squares of
			// its light, new ones every frame (OceanPier at the user's buoy pose, the waves at 30 frames a second: 2060 and
			// 2788 pixels popping orange over 30 frames, uncapped 4026 to 4686, at 8 times white 3266 and 3582 with a square
			// still; the light on the water under the buoy the same within 0.1%)
			float4 sample = float4(expected, 0.0);
			if (valid)
			{
				float luminance = Luminance(weight.rgb * radiance / predicted);
				float most = kReflectionMostWhite / max(view.exposure, 1e-6);
				if (luminance > most)
					radiance *= most / luminance;
				if ((gMainStencil.Load(int3(pixel, 0)) & 1u) != 0u)
				{
					float lit = Luminance(weight.rgb * highlights / predicted);
					float mostLit = kReflectionMovingHighlightMostWhite / max(view.exposure, 1e-6);
					if (lit > mostLit)
						highlights *= mostLit / lit;
				}
				sample = float4(radiance + highlights + own, ReflectionPackDistance(min(t, kTracedMissDistance), moving));
			}
			sample.rgb /= predicted;
			gRWTextures[SHADER_TYPES_REFLECTION_RAW_RW_TEXTURE][pixel] = sample;
		}
	}
}

// the blur a glossy reflection's lobe makes at a pixel, in pixels: its width where the rays meet something (the hit
// distance by the lobe's angle, about alpha) as the surface shows it, over the pixel's width on the surface, at most 16
// (the filter's reach). a step along the surface moves where its ray meets something by that step, by the eye's rays
// spreading over the hit distance (the step over the eye's distance) and by the surface's normal turning (twice the step
// by its curvature, ReflectionCurvature: convex, the image of what it reflects is smaller): 1 + t / d + 2 k t times the
// step, which the width is over (its size where a concave surface turns the image over; a quarter at least, about its
// focus). as a flat mirror's of something near (the width over the pixel's alone), a sphere's reflections of what was
// around it were blurred several times the lobe's width, the sky in it (the prediction's, prefiltered for the roughness)
// as sharp as the lobe: MetalRoughSpheres' in each other were blobs under a sharp sky
float ReflectionBlurPixels(float roughness, float hitDistance, float metersPerPixel, float eyeDistance, float curvature)
{
	float spread = 1.0 + hitDistance / max(eyeDistance, 1e-6) + 2.0 * curvature * hitDistance;
	return min(hitDistance * roughness * roughness / (max(metersPerPixel, 1e-6) * max(abs(spread), 0.25)), 16.0);
}

// a pass of the glossy reflections' filter: the rays' shares and hit distance (or the rows' result) averaged along the
// row (or column) over the blur the pixel's lobe makes there (ReflectionBlurPixels, by its roughness and its own sample's
// hit distance), by a gaussian, weighed by how much each tap is on the pixel's surface (as the near field's, see
// GiNearFilter) and of its roughness, leaving out what wasn't traced. a mirror's (under half a pixel) is its own
float4 ReflectionFilter(int2 pixel, int2 step, uint source)
{
	// what wasn't traced first: most of a frame, whose surface needn't be found
	Texture2D weights = gTextures[SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE];
	Texture2D input = gTextures[source];
	float roughness = weights.Load(int3(pixel, 0)).a;
	if (roughness < 0.0)
		return kReflectionUnknown;
	// on a budget (ReflectionStride) the input holds a sample every stride-th pixel along the pass's way, at the frame's
	// offset (the rows' pass: in the traced rows alone, the others left to the columns' pass, which finds the rows' results
	// in them); a pixel between takes those around it, as far as the stride at least, by the hit distance of the nearest
	int stride = int(ReflectionStride());
	int2 traced = int2(ReflectionOffset());
	bool rows = step.x != 0;
	if (rows && (pixel.y & (stride - 1)) != traced.y)
		return kReflectionUnknown;
	int along = rows ? traced.x : traced.y;
	bool sampled = ((rows ? pixel.x : pixel.y) & (stride - 1)) == along;
	float4 own = input.Load(int3(pixel, 0));
	if (!sampled)
	{
		own = kReflectionUnknown;
		for (int away = 1; away < stride && ReflectionUnknown(own.a); away++)
			for (int side = -1; side <= 1 && ReflectionUnknown(own.a); side += 2)
			{
				int2 at = pixel + step * (away * side);
				if ((((rows ? at.x : at.y)) & (stride - 1)) == along && all(at >= 0))
					own = input.Load(int3(at, 0));
			}
	}
	if (ReflectionUnknown(own.a))
		return kReflectionUnknown;
	roughness = ReflectionRoughness(roughness);
	ViewData view;
	ShadowSurface center;
	if (!ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, center))
		return kReflectionUnknown;
	// (the curvature where a flat surface's blur would be something: a mirror's is its own whatever its shape)
	float eyeDistance = distance(view.eyePosition.xyz, center.position);
	float radius = ReflectionBlurPixels(roughness, ReflectionDistance(own.a), center.metersPerPixel, eyeDistance, 0.0);
	if (radius >= 0.5)
		radius = ReflectionBlurPixels(roughness, ReflectionDistance(own.a), center.metersPerPixel, eyeDistance, ReflectionCurvature(pixel, view, center));
	if (sampled && radius < 0.5)
		return own;
	if (!sampled)
		radius = max(radius, float(stride));
	int reach = int(ceil(radius));
	float sigma = max(0.5 * radius, 0.5);
	float2 low = view.viewport.xy;
	float2 high = view.viewport.xy + view.viewport.zw;
	float3 total = 0.0;
	float hitDistance = 0.0;
	float moving = 0.0;
	float sum = 0.0;
	for (int offset = -reach; offset <= reach; offset++)
	{
		int2 at = pixel + step * offset;
		if (any(float2(at) < low) || any(float2(at) >= high) || ((rows ? at.x : at.y) & (stride - 1)) != along)
			continue;
		float4 value = input.Load(int3(at, 0));
		float tapRoughness = weights.Load(int3(at, 0)).a;
		if (ReflectionUnknown(value.a) || tapRoughness < 0.0)
			continue;
		tapRoughness = ReflectionRoughness(tapRoughness);
		float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(at, 0)).r;
		if (depth <= 0.0)
			continue;
		float3 position = ShadowPosition(view, float2(at), depth);
		float3 normal = gTextures[SHADER_TYPES_PREPASS_NORMAL_TEXTURE].Load(int3(at, 0)).xyz * 2.0 - 1.0;
		float plane = abs(dot(position - center.position, center.normal)) / (2.0 * center.metersPerPixel);
		float facing = saturate(dot(normal, center.normal) * rsqrt(max(dot(normal, normal), 1e-8)));
		float w = exp(-0.5 * float(offset * offset) / (sigma * sigma)) * exp(-plane) * pow(facing, 8.0) *
				  exp(-20.0 * abs(tapRoughness - roughness));
		total += w * value.rgb;
		hitDistance += w * ReflectionDistance(value.a);
		moving += ReflectionMoving(value.a) ? w : 0.0;
		sum += w;
	}
	if (sum > 0.0)
		return float4(total / sum, ReflectionPackDistance(hitDistance / sum, moving > 1e-3 * sum));
	return sampled ? own : kReflectionUnknown;
}

[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeReflectionX(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	uint2 extent;
	gRWTextures[SHADER_TYPES_REFLECTION_ROWS_RW_TEXTURE].GetDimensions(extent.x, extent.y);
	int2 pixel = int2(dispatchThreadId.xy);
	if (any(pixel >= int2(extent)))
		return;
	gRWTextures[SHADER_TYPES_REFLECTION_ROWS_RW_TEXTURE][pixel] = ReflectionFilter(pixel, int2(1, 0), SHADER_TYPES_REFLECTION_RAW_TEXTURE);
}

[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeReflectionY(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	uint2 extent;
	gRWTextures[SHADER_TYPES_REFLECTION_FILTERED_RW_TEXTURE].GetDimensions(extent.x, extent.y);
	int2 pixel = int2(dispatchThreadId.xy);
	if (any(pixel >= int2(extent)))
		return;
	gRWTextures[SHADER_TYPES_REFLECTION_FILTERED_RW_TEXTURE][pixel] = ReflectionFilter(pixel, int2(0, 1), SHADER_TYPES_REFLECTION_ROWS_TEXTURE);
}

// the glossy reflections' history where what a pixel reflects was seen last frame (virtual motion, as NVIDIA's ReBLUR has
// it): at the image of what the reflection met, the hit distance behind the surface along the view, through the view's
// last view projection, which is exact for a flat mirror; bilinear over the 4 pixels there, each only if its surface faced
// as this one's does and its own image was the same point (else the image was another surface's, or of something else):
// what its reflection met was about as far (within a fifth of hitDistance), and its image as far from the last eye as
// this pixel's is (expected: the pixel's surface's distance and its image's depth behind it, its hit distance by the
// surface's curvature as the pixel's own). by the hit distances alone, what a thing had hidden took the thing's
// reflection as it came into sight, and kept it for the history's frames: a mirror showed a trail of the ceiling lamps
// beside each of them after a move aside, a stripe a frame (the glTF research set's bathroom, the user's report), most
// on a ray budget, whose pixels between keep what they hold. by the image alone, a small sphere's reflections of the sky
// and of the sphere beside it passed for each other, their images both under half its radius deep
// (MetalRoughSpheresNoTextures: streaks beside the highlights)
float4 ReflectionVirtualHistory(
	Texture2D last, Texture2D lastSurfaces, ViewData view, float2 at, float3 normal, float hitDistance, float curvature, float expected,
	float tolerance, out float weights, out float held)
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
		float3 seen = lastSurfaces.Load(int3(tap, 0)).xyz;
		if (value.a < 0.0 || seen.x < 0.0 || dot(EmitterUnpackNormal(seen.y), normal) < 0.95 || abs(value.a - hitDistance) > 0.2 * hitDistance)
			continue;
		float focus = 1.0 + 2.0 * curvature * value.a;
		if (focus <= 0.25 || abs(seen.x + value.a / focus - expected) > tolerance)
			continue;
		float w = (offset.x != 0 ? f.x : 1.0 - f.x) * (offset.y != 0 ? f.y : 1.0 - f.y);
		total += w * value;
		weights += w;
		held += w * seen.z;
	}
	return total;
}

// a surface's curvature at a pixel, signed (convex positive, 1 over its radius): how its normal turns along the surface
// toward the pixels beside it on the same surface (not across a step: one off its tangent plane by more than 30 degrees)
float ReflectionCurvature(int2 pixel, ViewData view, ShadowSurface center)
{
	float total = 0.0;
	float count = 0.0;
	for (int side = 0; side < 4; side++)
	{
		int2 at = pixel + (side < 2 ? int2(side * 2 - 1, 0) : int2(0, side * 2 - 5));
		ShadowSurface beside;
		if (any(float2(at) < view.viewport.xy) || any(float2(at) >= view.viewport.xy + view.viewport.zw) || !ShadowSurfaceAt(at, view, beside))
			continue;
		float3 along = beside.position - center.position;
		float lengthSquared = dot(along, along);
		if (lengthSquared <= 0.0 || abs(dot(along, center.normal)) > 0.5 * sqrt(lengthSquared))
			continue;
		total += dot(beside.normal - center.normal, along) / lengthSquared;
		count += 1.0;
	}
	return count > 0.0 ? total / count : 0.0;
}

// the glossy reflections over frames, and into the main color: the frame's filtered shares (see Shade) blended into the
// last frame's history where the pixel's point was (PixelHistory, as the near field's: by its surface, through the view's
// last view projection, or for what moves the pre-pass's motion), clamped to the box of the frame's 3x3 around as far as
// what the surface reflects slid across it (as the eye travels, which reprojecting the surface doesn't follow: kept, it trailed), by 1 over the
// frames it holds, from kReflectionFramesSharp at a mirror to kReflectionFramesRough (kReflectionFramesStill where nothing
// slid); then the specular's weight of it
// added to the main color (see Shade, which left that share out), before the passes that draw over it or read it
// (Main's blended surfaces, the transmission texture). a pixel whose frame has no sample (on a budget, ReflectionStride,
// a surface narrower than the stride, which no traced pixel of its own surface reaches in most frames: the filter leaves
// out the others') keeps its history, a new sample not counted, and takes it; where it has none, the share 1, shaded as
// untraced. it took nothing, its history started over and its specular (left out by Shade) was missing: the classroom's
// window bars' undersides, a smooth metal a pixel or two tall, were black in most frames, a single sample in the others
// (dashes of black and white along them, a new pattern every frame)
[shader("compute")]
[numthreads(8, 8, 1)]
void ComputeReflectionTemporal(uint3 dispatchThreadId : SV_DispatchThreadID)
{
	uint current = TracedFrame() & 1u;
	RWTexture2D history = gRWTextures[SHADER_TYPES_REFLECTION_HISTORY_RW_TEXTURE + current];
	RWTexture2D surfaces = gRWTextures[SHADER_TYPES_REFLECTION_SURFACE_RW_TEXTURE + current];
	uint2 extent;
	history.GetDimensions(extent.x, extent.y);
	int2 pixel = int2(dispatchThreadId.xy);
	if (any(pixel >= int2(extent)))
		return;
	ViewData view;
	ShadowSurface surface;
	float4 weight = gTextures[SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE].Load(int3(pixel, 0));
	Texture2D filtered = gTextures[SHADER_TYPES_REFLECTION_FILTERED_TEXTURE];
	float4 now = filtered.Load(int3(pixel, 0));
	if (weight.a < 0.0 || !ViewAt(pixel, view) || !ShadowSurfaceAt(pixel, view, surface))
	{
		history[pixel] = kReflectionUnknown;
		surfaces[pixel] = float4(-1.0, 0.0, 0.0, 0.0);
		return;
	}
	// whether the frame has a sample for the pixel; the history holds the distance alone (PixelHistory takes a negative
	// alpha for none)
	bool fresh = !ReflectionUnknown(now.a);
	bool movingSeen = fresh && ReflectionMoving(now.a);
	now.a = fresh ? ReflectionDistance(now.a) : -1.0;
	float roughness = ReflectionRoughness(weight.a);
	bool bumpy = ReflectionBumpy(weight.a);
	// the frame's box (empty where neither the pixel nor any around has a sample)
	float3 low = fresh ? now.rgb : float3(1e30);
	float3 high = fresh ? now.rgb : float3(-1e30);
	for (int y = -1; y <= 1; y++)
		for (int x = -1; x <= 1; x++)
		{
			int2 at = clamp(pixel + int2(x, y), int2(0), int2(extent) - 1);
			float4 value = filtered.Load(int3(at, 0));
			if (ReflectionUnknown(value.a))
				continue;
			low = min(low, value.rgb);
			high = max(high, value.rgb);
			bumpy = bumpy || ReflectionBumpy(gTextures[SHADER_TYPES_REFLECTION_WEIGHT_TEXTURE].Load(int3(at, 0)).a);
		}
	bool boxed = all(low <= high);
	float3 toEye = view.eyePosition.xyz - surface.position;
	float count = fresh ? 1.0 : 0.0; // the frames the history holds
	float4 result = fresh ? now : kReflectionUnknown;
	bool moves = (gMainStencil.Load(int3(pixel, 0)) & 1u) != 0u;
	// (what moves too: where the pre-pass's motion says its point was, by the looser tolerance the near field's history
	// takes it by, always clamped to the frame's box. none for it, the sea's reflections were each frame's alone: a narrow
	// lobe's few rays that met a buoy's small lamp showed as specks of its light all over the waves, new ones every frame)
	if ((gPushConstants.traced & SHADER_TYPES_TRACED_REFLECTION_HISTORY) != 0u && view.previousEyePosition.w > 0.0)
	{
		Texture2D lastHistory = gTextures[SHADER_TYPES_REFLECTION_HISTORY_TEXTURE + (current ^ 1u)];
		Texture2D lastSurfaces = gTextures[SHADER_TYPES_REFLECTION_SURFACE_TEXTURE + (current ^ 1u)];
		// how far what the surface reflects slid across it since the last frame, by the blur its lobe makes there: the eye
		// travelling dt, the image of what the reflection met (hit distance t, behind the surface at distance d) slides
		// against the surface by dt t / (d + t) (a turn of the view about the eye slides nothing: the reflection is the eye's
		// place's), in pixels over the pixel's width there. what slid by less than its blur is the history's still; by more,
		// it is clamped to the frame's box, which a slide trailed without (a mirror's far reflection). clamped wherever the
		// view moved, ChronographWatch's strap under small turns of the view was as noisy as a frame (a mean second
		// difference of 4.49 of 255 over the frames, untraced 0.60)
		float4 total = 0.0;
		float weights = 0.0;
		float held = 0.0;
		float4 clip = mul(view.previousViewProjection, float4(surface.position, 1.0));
		if (clip.w > 0.0)
		{
			float expected = distance(surface.position, view.previousEyePosition.xyz);
			float2 at = moves ? float2(pixel) + gTextures[SHADER_TYPES_PREPASS_MOTION_TEXTURE].Load(int3(pixel, 0)).xy : PixelHistoryAt(view, clip);
			total = PixelHistory(lastHistory, lastSurfaces, view, at, expected, GiNearHistoryTolerance(surface, view, expected, moves), surface.normal, weights, held);
		}
		// (a pixel without a sample: the distance its history holds)
		float travel = EmitterViewStill(view) ? 0.0 : distance(view.eyePosition.xyz, view.previousEyePosition.xyz);
		float hitDistance = fresh ? now.a : (weights > 1e-3 ? total.a / weights : kTracedMissDistance);
		float slide = travel * hitDistance / ((length(toEye) + hitDistance) * max(surface.metersPerPixel, 1e-6)) /
					  max(ReflectionBlurPixels(roughness, hitDistance, surface.metersPerPixel, 1e30, 0.0), 1.0);
		bool settled = (gPushConstants.traced & SHADER_TYPES_TRACED_SETTLED) != 0u && !movingSeen && !moves;
		float clamping = settled ? saturate(slide) : 1.0;
		// where it slid, the history where it was seen last frame instead (ReflectionVirtualHistory), unclamped: clamped,
		// a step aside close to the watch's case slid the strap's reflection across it by tens of pixels a frame, and it
		// was as noisy as a frame again (a mean second difference over the frames of 0.92 of 255, untraced 0.09, now 0.18).
		// the image is as deep behind the surface as a curved mirror puts it (1 / v = 1 / t + 2 k, k the curvature): as a
		// flat mirror's, MetalRoughSpheresNoTextures' glossy spheres smeared their reflections as the eye walked, the image
		// of what a convex mirror reflects being nearer (half its radius deep, of what is far). none where a concave surface
		// focuses it in front of itself, nor where a normal map turns the normal (ReflectionPackRoughness): each cell of
		// ChronographWatch's woven strap reflects along its own direction, the image of a mirror was another cell's, and it
		// trailed along the move (its last frame 3.68 of 255 from a still render of its pose, 2.09 clamped)
		bool traced = ReflectionTracedAt(pixel);
		bool imaged = clamping > 0.0 && settled && !bumpy;
		float curvature = imaged ? ReflectionCurvature(pixel, view, surface) : 0.0;
		// how far what the pixel reflects is, which says where its image was: its own ray's hit distance, or on a budget
		// (ReflectionStride), for a pixel not traced this frame, whose filtered distance is a mean of those around it, each
		// of the distances of the 4 traced pixels around it too, the nearest first (what is nearer hides what is farther).
		// a guess that finds its own image in the last frame is right: the image is a point on the pixel's own line of
		// sight (ReflectionVirtualHistory's test). by the mean alone, beside a lamp in front of a ceiling the image was
		// looked for between the two, where neither was
		float distances[5] = {hitDistance, 0.0, 0.0, 0.0, 0.0};
		uint distanceCount = 1u;
		if (imaged && !traced)
		{
			int stride = int(ReflectionStride());
			int2 first = int2(ReflectionOffset());
			int2 base = ((pixel - first) & ~(stride - 1)) + first;
			for (int corner = 0; corner < 4; corner++)
			{
				int2 at = base + int2(corner & 1, corner >> 1) * stride;
				if (any(at < 0) || any(at >= int2(extent)))
					continue;
				float around = filtered.Load(int3(at, 0)).a;
				if (ReflectionUnknown(around))
					continue;
				around = ReflectionDistance(around);
				uint slot = distanceCount++;
				for (; slot > 0u && distances[slot - 1u] > around; slot--)
					distances[slot] = distances[slot - 1u];
				distances[slot] = around;
			}
		}
		bool found = false;
		for (uint distanceIt = 0u; imaged && !found && distanceIt < distanceCount; distanceIt++)
		{
			float guess = distances[distanceIt];
			float focus = 1.0 + 2.0 * curvature * guess;
			if (focus <= 0.25 || (distanceIt > 0u && guess - distances[distanceIt - 1u] <= 0.005 * guess))
				continue;
			float depth = guess / focus;
			float3 image = surface.position - normalize(toEye) * depth;
			float4 clipImage = mul(view.previousViewProjection, float4(image, 1.0));
			if (clipImage.w <= 0.0)
				continue;
			// (the same point's image: within a hundredth of its distance, and as much of its depth as the lobe is wide,
			// a rough reflection's hit distance being a mean over its lobe)
			float imageExpected = distance(image, view.previousEyePosition.xyz);
			float imageTolerance = 0.01 * imageExpected + min(roughness * roughness, 0.2) * depth;
			// 0 where there is no image to take: ReflectionVirtualHistory writes them only where there is
			float imageWeights = 0.0;
			float imageHeld = 0.0;
			float4 imageTotal = ReflectionVirtualHistory(
				lastHistory, lastSurfaces, view, PixelHistoryAt(view, clipImage), surface.normal, guess, curvature, imageExpected, imageTolerance,
				imageWeights, imageHeld);
			// (a guess needs half the pixels there to hold its image: a pixel from a nearer thing's edge finds the thing's
			// in one of them)
			if (imageWeights > (traced ? 1e-3 : 0.5))
			{
				total = imageTotal;
				weights = imageWeights;
				held = imageHeld;
				clamping = 0.0;
				found = true;
			}
		}
		if (weights > 1e-3)
		{
			float4 kept = total / weights;
			// (with no box, as far as it would be clamped, what is predicted: a history that slid is another point's)
			kept.rgb = lerp(kept.rgb, boxed ? clamp(kept.rgb, low, high) : float3(1.0), clamping);
			float frames = lerp(kReflectionFramesStill, lerp(kReflectionFramesSharp, kReflectionFramesRough, smoothstep(0.05, 0.5, roughness)), clamping);
			// on a budget (ReflectionStride), a pixel not traced this frame holds the traced ones' around it
			// (ReflectionFilter): a sample as far as its lobe blurs over the stride anyway, and nothing new to a mirror,
			// which keeps what its own rays found. but where what it reflects slid and no image of it was found, what it
			// holds is of another point: the traced ones' around it are all there is, a sample as any
			float sample = traced ? 1.0 : saturate(ReflectionBlurPixels(roughness, hitDistance, surface.metersPerPixel, 1e30, 0.0) / float(ReflectionStride()));
			if (imaged && !found)
				sample = lerp(sample, 1.0, clamping);
			if (!fresh)
				sample = 0.0;
			count = min(max(held / weights, 1.0) + sample, frames);
			result = lerp(kept, now, sample / count);
		}
	}
	history[pixel] = result;
	surfaces[pixel] = float4(length(toEye), EmitterPackNormal(surface.normal), count, 0.0);
	float4 color = gMainColor[pixel];
	gMainColor[pixel] = float4(color.rgb + weight.rgb * (ReflectionUnknown(result.a) ? float3(1.0) : result.rgb), color.a);
}
