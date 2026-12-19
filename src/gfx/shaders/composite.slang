// ComputeMain: the frame's composite (transparency, backdrop, exposure, tonemapping) into the output. a part of shaders.slang

implementing speedo;

#include "bindings.h"

// the group's share of the frame's histograms (per view, the exposure's then the distances': a group may straddle views),
// added to gExposureHistogram once the group is done
groupshared uint gGroupHistogram[SHADER_TYPES_FRAME_HISTOGRAM_BINS];

[shader("compute")]
[numthreads(16, 16, 1)]
void ComputeMain(
	uint3 groupId : SV_GroupID,
	uint3 groupThreadId : SV_GroupThreadID,
	uint3 dispatchThreadId : SV_DispatchThreadID,
	uint groupIndex : SV_GroupIndex)
{
	uint frameIndex = gPushConstants.frameIndex;

	Texture2D src = gTextures[SHADER_TYPES_RENDER_TARGET_TEXTURE];
	// with temporal upscaling (SHADER_TYPES_UPSCALE_COMPOSITE), the composite at the render size, linear and before exposure, which the
	// Upscale passes reconstruct at the output's size (see upscale.slang)
	bool composite = (gPushConstants.upscale & SHADER_TYPES_UPSCALE_COMPOSITE) != 0u;
	RWTexture2D dst = gRWTextures[composite ? SHADER_TYPES_COMPOSITE_RW_TEXTURE : gPushConstants.outputIndex];

	uint2 dstDim;
	dst.GetDimensions(dstDim.x, dstDim.y);

	for (uint binIt = groupIndex; binIt < SHADER_TYPES_FRAME_HISTOGRAM_BINS; binIt += 256u)
		gGroupHistogram[binIt] = 0;
	GroupMemoryBarrierWithGroupSync();

	// a thread per pixel: a thread per 16x16 pixels, as it was, ran too few threads to hide its reads' latency
	uint x = dispatchThreadId.x;
	uint y = dispatchThreadId.y;
	if (x < dstDim.x && y < dstDim.y)
	{
		uint2 xy = uint2(x, y);

		// the render target is linear, the swapchain (a storage image, so not an srgb format) is not: exposed,
		// tonemapped, and then the srgb curve
		float4 color = src.Load(int3(xy, 0));
		// the light the waves' focusing scales, where the main pass keeps it apart (see OceanBeamApart): through what the
		// pixel's light goes through below, to its share of the composite
		bool beamApart = composite && OceanBeamApart();
		float2 away = 0.0;
		float3 beam = beamApart && color.a != 0.0 ? OceanBeamLoad(xy, away) : float3(0.0);
		// the view the pixel is in, whose histograms it counts in and whose exposure it takes (none where a view is letterboxed)
		ViewData pixelView;
		uint pixelViewIndex;
		bool inView = ViewAt(int2(xy), pixelView, pixelViewIndex) && pixelViewIndex < SHADER_TYPES_SPLIT_VIEW_COUNT;
		float exposure = inView ? pixelView.exposure : gPushConstants.exposure;
		uint histogramFirst = pixelViewIndex * SHADER_TYPES_HISTOGRAM_BINS;

		// the environment where nothing opaque was drawn, in the view the pixel is in (outside them, e.g. where a view
		// is letterboxed, or without the backdrop, a gray): along the ray through the pixel, between two depths of it
		// a debug view of values (see DebugViewIsData) is shown as it is, over a dark backdrop
		bool data = DebugViewIsData(gPushConstants.debugView);
		if (color.a == 0.0)
			color.rgb = data ? 0.005 : 0.2;
		// a letterbox is black (its gray, exposed as the first view, was white at night: an anamorphic lens's bars in
		// Bistro, 2026-11-06)
		if (color.a == 0.0 && !inView)
			color.rgb = 0.0;
		// (the sun's and the moon's disks apart where there are clouds, and the pixel's ray: see BackdropRadiance)
		float3 disks = 0.0;
		float3 diskRay = 0.0;
		// (from an eye under the sea's surface, the waves' over it, where the scene stands on the sea: the water's
		// environment, without the air's shadows, fog and clouds over it)
		bool underWater = false;
		if (color.a == 0.0 && gPushConstants.environmentBackdrop != 0u && !data)
		{
			for (uint viewIt = 0; viewIt < gPushConstants.viewCount; viewIt++)
			{
				ViewData view = gViewData[frameIndex][viewIt];
				float2 local = (float2(xy) + 0.5 - view.viewport.xy) / view.viewport.zw;
				if (any(local < 0.0) || any(local >= 1.0))
					continue;
				float2 ndc = local * 2.0 - 1.0;
				float3 ray = ViewRay(view, ndc);
				gShadingViewId = viewIt; // the sky from this view's eye (see SkyRadiance)
				if (!Skipped(SHADER_TYPES_LAYERS_OCEAN) && gOceanData[frameIndex][0].present != 0u)
				{
					OceanData ocean = gOceanData[frameIndex][0];
					float eyeDepth = OceanEyeDepth(viewIt);
					underWater = eyeDepth > 0.0;
					if (underWater)
					{
						// (the near volume's water in front of it where it holds it, its shafts: OceanBackdropFromEye)
						AerialPerspectiveData aerial = gAerialPerspectiveData[frameIndex][0];
						color.rgb = OceanWaterInVolume(aerial, viewIt) ? OceanBackdropFromEye(aerial, local, viewIt, ray) : OceanEnvironmentAt(ocean, eyeDepth, ray);
						break;
					}
				}
				if (gAerialPerspectiveData[frameIndex][0].clouds.x > 0.0)
				{
					color.rgb = BackdropRadiance(gEnvironment[0], ray, disks);
					diskRay = ray;
				}
				else
					color.rgb = EnvironmentRadianceClear(gEnvironment[0], ray, 0.0);
				break;
			}
		}

		// the voxel world (SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD*): every pixel's ray through the voxels, in place of what was drawn
		uint debugView = gPushConstants.debugView;
		bool voxelWorld = debugView >= SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD && debugView <= SHADER_TYPES_DEBUG_VIEW_GI_VOXEL_WORLD_NORMAL;
		if (voxelWorld)
		{
			ViewData view;
			if (ViewAt(int2(xy), view))
			{
				float2 local = (float2(xy) + 0.5 - view.viewport.xy) / view.viewport.zw;
				float2 ndc = local * 2.0 - 1.0;
				float3 ray = ViewRay(view, ndc);
				color.rgb = GiVoxelWorldDebug(view.eyePosition.xyz, ray, debugView);
			}
		}

		// the aerial perspective (see AerialPerspectiveData): the air between the eye and what was drawn, which the sky's
		// own (the backdrop) has already but for the fog near the ground; the light alone, not the debug views (but the
		// clouds' reference and the sea's, the light with them path traced)
		AerialPerspectiveData aerial = gAerialPerspectiveData[frameIndex][0];
		bool aerialOn = aerial.enabled != 0u && inView && (debugView == SHADER_TYPES_DEBUG_VIEW_NONE || debugView == SHADER_TYPES_DEBUG_VIEW_CLOUD_REFERENCE || debugView == SHADER_TYPES_DEBUG_VIEW_OCEAN_REFERENCE) && !voxelWorld;
		// (the fog over the backdrop, which the clouds in front of it take too: see CloudsOver)
		float3 fogLight = 0.0;
		float3 fogTransmittance = 1.0;
		if (aerialOn && color.a != 0.0)
		{
			float3 light;
			float3 transmittance;
			float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(xy, 0)).r;
			AerialPerspectiveAtDepth(aerial, pixelView, pixelViewIndex, xy, depth, light, transmittance);
			color.rgb = color.rgb * transmittance + light;
			beam *= transmittance;
			// and the clouds in front of it, where it stands in or past their layer (see CloudsOverSurface; what they let
			// through of the beam not known apart from their light, which a sea a cloud's layer away hardly shows)
			color.rgb = CloudsOverSurface(aerial, pixelView, pixelViewIndex, xy, depth, color.rgb);
		}
		else if (aerialOn && gPushConstants.environmentBackdrop != 0u && !underWater)
		{
			// the backdrop's air under the shadows, their shafts in the sky (what they take of its light along the pixel's
			// ray, see ComputeAerialPerspective), then the fog near the ground over it, per pixel's ray (the near volume's,
			// then FogToSky, the sun's light it scatters past the near volume by the share the shadows leave)
			float2 local = (float2(xy) + 0.5 - pixelView.viewport.xy) / pixelView.viewport.zw;
			float4 shadows = BackdropShadowsAt(local, pixelViewIndex);
			color.rgb = max(color.rgb - shadows.rgb, 0.0);
			if (aerial.fog.x > 0.0)
			{
				float3 ray = ViewRay(pixelView, local * 2.0 - 1.0);
				FogToSkyFromEye(aerial, pixelView, pixelViewIndex, local, ray, shadows.a, fogLight, fogTransmittance);
				color.rgb = color.rgb * fogTransmittance + fogLight;
				disks *= fogTransmittance;
				// (from in or over the clouds' layer, the fog in front of them is what lies between the eye and it alone)
				if (!CloudEyeUnder(aerial, pixelView.eyePosition.xyz))
					CloudFogAbove(aerial, pixelView, pixelViewIndex, local, ray, shadows.a, fogLight, fogTransmittance);
			}
		}
		// and the clouds over the backdrop (see ComputeCloudsResolve), after its fog: they have the air in front of them
		// already (see CloudMarch), and take the fog in front of them here (CloudsOver)
		if (color.a == 0.0 && inView && gPushConstants.environmentBackdrop != 0u && !data && !voxelWorld && !underWater)
			color.rgb = CloudsOver(aerial, pixelView, xy, color.rgb, fogLight, fogTransmittance);
		// (and the disks through the clouds, where the pixel is on one)
		if (any(disks > 0.0) && !voxelWorld)
			color.rgb += disks * CloudDiskTransmittance(aerial, pixelView, diskRay);

		// how much of the pixel the blended layers cover, temporal upscaling's reactive mask (see UpscaleReactiveMask): they
		// draw no motion of their own, so their history would follow what is behind them; so does a transmissive surface,
		// which says how reactive its pixel is where it moves in its alpha past 1 (see TransmissiveMotionReactivity)
		float coverage = saturate(color.a - 1.0);
		// the sea's spray over what is behind it (see FragmentSpray: its drops' layer, weighted blended): their light's mean by
		// their coverages over what they don't let through, before the blended fragments, which are mostly nearer than it
		if (gOceanData[frameIndex][0].spray > 0.0 && inView && !voxelWorld)
		{
			float4 spray = gTextures[SHADER_TYPES_OCEAN_SPRAY_TEXTURE].Load(int3(xy, 0));
			float alpha = 1.0 - gTextures[SHADER_TYPES_OCEAN_SPRAY_TEXTURE + 1u].Load(int3(xy, 0)).r;
			if (alpha > 0.0 && spray.a > 0.0)
			{
				color.rgb = color.rgb * (1.0 - alpha) + spray.rgb * (alpha / (spray.a * kOceanSprayLightScale));
				beam *= 1.0 - alpha;
				coverage = coverage + alpha - coverage * alpha;
			}
		}
		// the blended fragments over the rest: the pixel's list, its nearest layers sorted near to far (by insertion),
		// then blended far to near
		uint node = gOitHeads[y * gPushConstants.framebufferWidth + x];
		if (node != SHADER_TYPES_OIT_NONE && !voxelWorld)
		{
			// slang can't see that layerCount guards every read of the layers and their keys: it warns of a possible use of
			// an uninitialized variable (E41035) at each. zeroing them would add 32 stores to every pixel with a list, so the
			// warning is off for the gathering alone (as for bvh.slang's traversals' stacks)
#pragma warning(push)
#pragma warning(disable : 41035)
			uint layers[SHADER_TYPES_OIT_MAX_LAYERS];
			uint keys[SHADER_TYPES_OIT_MAX_LAYERS];
			uint layerCount = 0;
			for (uint visited = 0; node != SHADER_TYPES_OIT_NONE && node < gPushConstants.oitNodeCapacity && visited < 4096u; visited++)
			{
				OitNode current = gOitNodes[node];
				uint depth = current.alphaDepth & 0xffffffu;
				if (layerCount < SHADER_TYPES_OIT_MAX_LAYERS || depth < keys[layerCount - 1])
				{
					// past the last kept layer if there is room, else over it (the farthest drops out)
					uint slot = layerCount < SHADER_TYPES_OIT_MAX_LAYERS ? layerCount++ : layerCount - 1;
					while (slot > 0 && keys[slot - 1] > depth)
					{
						keys[slot] = keys[slot - 1];
						layers[slot] = layers[slot - 1];
						slot--;
					}
					keys[slot] = depth;
					layers[slot] = node;
				}
				node = current.next;
			}
#pragma warning(pop)
			for (uint layerIt = layerCount; layerIt > 0; layerIt--)
			{
				OitNode layer = gOitNodes[layers[layerIt - 1]];
				float alpha = float(layer.alphaDepth >> 24) / 255.0;
				float3 layerColor = UnpackR11G11B10(layer.color);
				// through the air in front of it: what is behind already has the air up to the layer, as the layer's light
				// is seen through it, and its coverage hides the air's light behind it (see FragmentTransparent's depth key)
				if (aerialOn)
				{
					float3 light;
					float3 transmittance;
					AerialPerspectiveAtDepth(
						aerial, pixelView, pixelViewIndex, xy, asfloat(0x3f800000u - ((layer.alphaDepth & 0xffffffu) << 6)), light, transmittance);
					layerColor = layerColor * transmittance + alpha * light;
				}
				color.rgb = color.rgb * (1.0 - alpha) + layerColor;
				beam *= 1.0 - alpha;
				coverage = coverage + alpha - coverage * alpha;
			}
		}

		// auto exposure counts the scene's luminance, before exposure
		float luminance = Luminance(max(color.rgb, 0.0));
		float position = (log2(max(luminance, 1e-8)) - SHADER_TYPES_EXPOSURE_LOG2_MIN) /
						 (SHADER_TYPES_EXPOSURE_LOG2_MAX - SHADER_TYPES_EXPOSURE_LOG2_MIN);
		uint bin = uint(clamp(position * float(SHADER_TYPES_EXPOSURE_BINS), 0.0, float(SHADER_TYPES_EXPOSURE_BINS - 1)));
		if (inView)
			InterlockedAdd(gGroupHistogram[histogramFirst + bin], 1u);
		// and how far what the pixel shows is from the eye, where something was drawn (the main depth unprojected in
		// the pixel's view)
		if (color.a != 0.0)
		{
			ViewData view = pixelView;
			if (inView)
			{
				float depth = gTextures[SHADER_TYPES_MAIN_DEPTH_TEXTURE].Load(int3(xy, 0)).r;
				float2 local = (float2(xy) + 0.5 - view.viewport.xy) / view.viewport.zw;
				float4 world = mul(view.inverseViewProjection, float4(local * 2.0 - 1.0, depth, 1.0));
				// the world position under the pixel dumped, for the indirect lighting's dump (see GiData::dumpPixel)
				float4 dumpPixel = gGi[frameIndex][0].dumpPixel;
				if (dumpPixel.w != 0.0 && all(xy == uint2(dumpPixel.xy)))
				{
					float3 at = world.xyz / world.w;
					gGiStatistics[frameIndex][SHADER_TYPES_GI_STATISTIC_DUMP_POINT] = asuint(at.x);
					gGiStatistics[frameIndex][SHADER_TYPES_GI_STATISTIC_DUMP_POINT + 1] = asuint(at.y);
					gGiStatistics[frameIndex][SHADER_TYPES_GI_STATISTIC_DUMP_POINT + 2] = asuint(at.z);
					gGiStatistics[frameIndex][SHADER_TYPES_GI_STATISTIC_DUMP_POINT + 3] = 1u;
				}
				// the indirect lighting's blocks the pixel's lookup reads, for its surface cache (see GiMarkSeen)
				float3 normal = gTextures[SHADER_TYPES_PREPASS_NORMAL_TEXTURE].Load(int3(xy, 0)).xyz * 2.0 - 1.0;
				if (dot(normal, normal) > 0.25)
					GiMarkSeen(world.xyz / world.w, normalize(normal), normalize(view.eyePosition.xyz - world.xyz / world.w));
				float distance = length(world.xyz / world.w - view.eyePosition.xyz);
				float at = (log2(max(distance, 1e-8)) - SHADER_TYPES_DISTANCE_LOG2_MIN) / (SHADER_TYPES_DISTANCE_LOG2_MAX - SHADER_TYPES_DISTANCE_LOG2_MIN);
				uint distanceBin = uint(clamp(at * float(SHADER_TYPES_DISTANCE_BINS), 0.0, float(SHADER_TYPES_DISTANCE_BINS - 1)));
				InterlockedAdd(gGroupHistogram[histogramFirst + SHADER_TYPES_EXPOSURE_BINS + distanceBin], 1u);
				// and under the view's center spot and zone, for the autofocus (see SHADER_TYPES_FOCUS_BINS)
				if (all(abs(local - 0.5) < SHADER_TYPES_FOCUS_SPOT))
					InterlockedAdd(gGroupHistogram[histogramFirst + SHADER_TYPES_EXPOSURE_BINS + SHADER_TYPES_DISTANCE_BINS + distanceBin], 1u);
				if (all(abs(local - 0.5) < SHADER_TYPES_FOCUS_ZONE))
					InterlockedAdd(gGroupHistogram[histogramFirst + SHADER_TYPES_EXPOSURE_BINS + SHADER_TYPES_DISTANCE_BINS + SHADER_TYPES_FOCUS_BINS + distanceBin], 1u);
			}
		}

		// (the beam's share of the pixel's light, every pixel's: the Upscale Caustics pass reads it where an output pixel's
		// nearest sample is, see ComputeUpscaleCaustics)
		if (beamApart)
			OceanBeamStore(xy, min(beam / max(color.rgb, 1e-6), kOceanBeamShareMost), away);
		if (composite)
			dst.Store(xy, float4(max(color.rgb, 0.0), coverage));
		else
		{
			float3 mapped = data ? max(color.rgb, 0.0) : Tonemap(Scotopic(max(color.rgb, 0.0) * exposure, inView ? pixelView.scotopic : 0.0));
			dst.Store(xy, float4(ApplySRGBCurve(saturate(mapped)), 1.0));

			// the ui's frosted panels' backdrop: under them and within the blur's reach, linear, for the UI Blur passes
			if (gPushConstants.uiBlurRectCount != 0u && UiBlurReaches(xy))
				gRWTextures[SHADER_TYPES_UI_BLUR_SOURCE_RW_TEXTURE].Store(xy, float4(saturate(mapped), 1.0));
		}
	}

	GroupMemoryBarrierWithGroupSync();
	for (uint binIt = groupIndex; binIt < SHADER_TYPES_FRAME_HISTOGRAM_BINS; binIt += 256u)
		if (gGroupHistogram[binIt] > 0)
			InterlockedAdd(gExposureHistogram[frameIndex * SHADER_TYPES_FRAME_HISTOGRAM_BINS + binIt], gGroupHistogram[binIt]);
}
