#pragma once

// a linear color's luminance, Rec. 709's (the renderer's primaries): its weights, and the luminance of a color or a
// radiance. in gfx's shared module (gfx/shaders/shared.slang)

public static const float3 kLuminance = float3(0.2126, 0.7152, 0.0722);

public float Luminance(float3 color)
{
	return dot(color, kLuminance);
}
