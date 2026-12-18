#pragma once

// the ui: imgui's draws (ImGuiConstants and imgui's vertex as the shader reads it) and the frosted panels' blur (UiBlurRect)

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

// the ui's frosted panels' blur (see SHADER_TYPES_UI_BLUR_SOURCE_TEXTURE), a gaussian of this radius in pixels
SHADER_CONSTANT(SHADER_TYPES_UI_BLUR_RADIUS, 24u);

SHADER_CONSTANT(SHADER_TYPES_UI_BLUR_RECT_COUNT, 32u);
SHADER_CONSTANT(SHADER_TYPES_UI_BLUR_GROUP_SIZE, 64u);

// the ui's draws (the ImGui layout, imgui.slang, see gfx::ImGuiRenderer): imgui's coordinates to clip space (scale, then
// translate), the frame slot whose vertices are drawn, the draw's texture (its slot of gImGuiTextures) and its first vertex
// (added to the indices: the draws' vertex offset is 0, so that SV_VertexID is the index on every backend)
SHADER_CONSTANT(SHADER_TYPES_IMGUI_TEXTURE_COUNT, 256u);
// imgui's vertex (ImDrawVert) as gImGuiVertices holds it, in 32 bit words: the position (2 floats), the texture
// coordinates (2 floats) and the color (8 bits a channel, each at its shift), checked against imgui's at compile time
// (see imguirenderer.cpp), so that a change of imgui's layout (IMGUI_OVERRIDE_DRAWVERT_STRUCT_LAYOUT, or
// IMGUI_USE_BGRA_PACKED_COLOR's channels) fails the build rather than drawing garbage
SHADER_CONSTANT(SHADER_TYPES_IMGUI_VERTEX_WORD_COUNT, 5u);
SHADER_CONSTANT(SHADER_TYPES_IMGUI_VERTEX_POSITION_WORD, 0u);
SHADER_CONSTANT(SHADER_TYPES_IMGUI_VERTEX_UV_WORD, 2u);
SHADER_CONSTANT(SHADER_TYPES_IMGUI_VERTEX_COLOR_WORD, 4u);
SHADER_CONSTANT(SHADER_TYPES_IMGUI_COLOR_R_SHIFT, 0u);
SHADER_CONSTANT(SHADER_TYPES_IMGUI_COLOR_G_SHIFT, 8u);
SHADER_CONSTANT(SHADER_TYPES_IMGUI_COLOR_B_SHIFT, 16u);
SHADER_CONSTANT(SHADER_TYPES_IMGUI_COLOR_A_SHIFT, 24u);
SHADER_PUBLIC struct ImGuiConstants
{
	alignas(8) FLOAT2(scale);
	alignas(8) FLOAT2(translate);
	alignas(4) UINT1(frame);
	alignas(4) UINT1(texture);
	alignas(4) UINT1(vertexBase);
	alignas(4) UINT1(padding0);
};

// a frosted panel of the ui (gUiBlurRects[frame], PushConstants::uiBlurRectCount of them): where the output's backdrop is
// blurred, a rectangle with rounded corners in pixels of the output. the UI Blur passes run a thread per pixel of each
// (ComputeUiBlurX over it and the blur's reach above and below, ComputeUiBlurY over it), from its first thread
SHADER_PUBLIC struct UiBlurRect
{
	alignas(16) FLOAT4(rect); // xy: its top left corner, zw: its bottom right (exclusive), in pixels
	alignas(4) FLOAT1(radius); // its corners' radius, in pixels
	alignas(4) UINT1(firstThreadX); // ascending with the panels: each panel's threads follow the one's before
	alignas(4) UINT1(firstThreadY);
	alignas(4) FLOAT1(opacity); // how much of the blur shows (the ui fading, see platform::ImGuiLayer::Fade)
};

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
