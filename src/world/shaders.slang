// world's slang (world/shaders): what C++ shares (the air's media, the sea's waves' parameters) and the functions the gpu
// and the cpu run alike (the atmosphere, the fog, the clouds and their noise, the transmittance between points, the
// waves), a module that declares them once, which world's kernels and gfx's shaders import (`import world.shaders;`);
// C++ includes the shared headers (see asset/shaders/shared.h)
module "world/shaders";

import asset.shaders;

#include <world/shaders/air.h>
#include <world/shaders/sea.h>
#include <world/shaders/noise.h>
#include <world/shaders/atmosphere.h>
#include <world/shaders/fog.h>
#include <world/shaders/clouds.h>
#include <world/shaders/transmittance.h>
#include <world/shaders/waves.h>
