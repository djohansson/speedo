// the header only libraries gfx uses, their implementations compiled once: gfx itself is compiled once per graphics api
// (CMakeLists.txt's speedo_graphics_api_libraries), and two copies of a library's functions in one executable don't link.
// each is configured as the gfx sources that include it configure it (tinybvh by gfx/tinybvh.h; the others by nothing).
// the importers' (cgltf, tinyobjloader, stb's image decoders, resizer and block compressor) are asset's
// (asset/libraries.cpp)

#define TINYBVH_IMPLEMENTATION
#include <gfx/tinybvh.h>

// (the client's: a view's capture's png, see client/framecapture.cpp)
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include <stb_image_write.h>
