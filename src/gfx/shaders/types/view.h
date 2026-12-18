#pragma once

// the views: how many a frame has and split screen's, and what each draws with (ViewData)

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

SHADER_CONSTANT(SHADER_TYPES_VIEW_INDEX_BITS, 4u);
SHADER_CONSTANT(SHADER_TYPES_VIEW_COUNT, (1u << SHADER_TYPES_VIEW_INDEX_BITS));
// the main views split screen has at most (View > Layout's 2x2): each with its own exposure and look distance (see
// SHADER_TYPES_EXPOSURE_BINS)
SHADER_CONSTANT(SHADER_TYPES_SPLIT_VIEW_COUNT, 4u);

// caution: don't change the alignment unless you know what you are doing.
SHADER_PUBLIC struct ViewData
{
	alignas(16) FLOAT4X4(viewProjection);
	alignas(16) FLOAT4(eyePosition); // xyz: the camera's position, in world space (for the specular lighting)
	alignas(16) FLOAT4X4(inverseViewProjection); // for the environment backdrop's rays (see ComputeMain)
	alignas(16) FLOAT4(viewport); // x, y, width, height: where it is drawn in the render target, in pixels
	// the last frame's view projection and eye (w: 1 if there was one, with the same viewport, 2 if the view hasn't moved
	// since: its view projection without the jitter the same), for what is accumulated over frames to reproject (see
	// ComputeGiNearTemporal)
	alignas(16) FLOAT4X4(previousViewProjection);
	alignas(16) FLOAT4(previousEyePosition);
	// how far its projection is offset, in normalized device coordinates, for temporal upscaling (see Views::Upload): xy this
	// frame's, zw the last frame's (0 without)
	alignas(16) FLOAT4(jitter);
	// the bias of its textures' mip levels: with temporal upscaling, those of the output's size, a little sharper still,
	// since the resolve averages what the jittered frames sampled (see Views::Upload)
	alignas(4) FLOAT1(textureLodBias);
	// what its image is scaled by before tonemapping: the exposure in stops (the camera popup > Compensation) and its auto exposure's (by its
	// own pixels, see SHADER_TYPES_EXPOSURE_BINS), as a factor
	alignas(4) FLOAT1(exposure);
	// how much its scene is seen by the eye's night vision (0 by a lit street's light, 1 by moonlight: see Scotopic), by
	// its luminance, whether or not its exposure follows it
	alignas(4) FLOAT1(scotopic);
	alignas(4) UINT1(flags); // SHADER_TYPES_VIEW_FLAG_*
	// how many frames in a row the view hasn't moved (previousEyePosition's w 2 in each; counted to kStillFrameCount, see
	// Views::Upload): 0 where it moved since the last frame or has none, for the near field's filter to narrow back over
	// the frames after it stops (see GiNearReach)
	alignas(4) UINT1(stillFrameCount);
	alignas(4) UINT1(padding0);
	alignas(4) UINT1(padding1);
	alignas(4) UINT1(padding2); // to the struct's 16 byte alignment, explicit (see asset/shaders/shared.h)
};
// the view shows its camera's image mirrored across (a scene camera whose node is a reflection, SceneCamera::mirrored):
// the Sharpen pass, which writes the output, reads each pixel from across its view
SHADER_CONSTANT(SHADER_TYPES_VIEW_FLAG_MIRRORED, 1u);

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
