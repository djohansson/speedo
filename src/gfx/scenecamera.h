#pragma once

#include <glm/vec3.hpp>

#include <array>
#include <string>

namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
{

// a camera a model file defines (gltf cameras), in world space: what the views can be set to (see Views::SetScene)
struct SceneCamera
{
	std::string name;
	glm::vec3 position{0.0F};
	glm::vec3 forward{0.0F, 0.0F, -1.0F}; // unit length, where it looks
	glm::vec3 up{0.0F, 1.0F, 0.0F}; // unit length: its roll about forward
	bool orthographic = false;
	float yfov = 0.0F; // perspective: the vertical field of view, in radians
	float ymag = 0.0F; // orthographic: half the view's height. its width follows the view's aspect ratio
	float znear = 0.0F;
	float zfar = 0.0F; // 0: none given (gltf perspective cameras may be infinite), the views fit it to the bounds
	// width / height (gltf aspectRatio, or xmag / ymag): the views letterbox to it. 0: none given, the view's own
	float aspectRatio = 0.0F;
	// its node's transform is a reflection (pbrt's Scale -1 1 1 in a converted scene, the glTF research set's bmw-m6): the
	// image is mirrored across, as Blender and pbrt render it (see SHADER_TYPES_VIEW_FLAG_MIRRORED); without, the scene came out the
	// wrong way round
	bool mirrored = false;
	// the file's node and camera (gltf indices), for animations to find. animated: an animation moves its node (or one
	// above it) or sets its values (KHR_animation_pointer): Model::Animate updates it, and the views follow it
	int32_t node = -1;
	uint32_t source = ~0U;
	bool animated = false;
};

} // namespace gfx::inline SPEEDO_GRAPHICS_API_NAMESPACE
