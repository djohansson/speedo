// asset's slang that C++ shares (asset/shaders: the vertices), a module that declares its types once, which world's and
// gfx's shaders import (`import asset.shaders;`); C++ includes the headers (see asset/shaders/shared.h)
module "asset/shaders";

#include <asset/shaders/vertex.h>
