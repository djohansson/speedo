// world's slang that C++ shares (world/shaders: the air's media, the sea's waves), a module that declares its types and
// constants once, which world's and gfx's shaders import (`import world.shaders;`); C++ includes the headers (see
// asset/shaders/shared.h)
module "world/shaders";

#include <world/shaders/air.h>
#include <world/shaders/sea.h>
