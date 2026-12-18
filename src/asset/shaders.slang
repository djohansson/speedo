// asset's slang (asset/shaders): the vertices C++ shares, and the numbers every library's slang uses (math.h), a module
// that declares them once, which world's and gfx's shaders import (`import asset.shaders;`); C++ includes the shared
// headers (see asset/shaders/shared.h)
module "asset/shaders";

#include <asset/shaders/vertex.h>
#include <asset/shaders/math.h>
