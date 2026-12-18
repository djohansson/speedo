// gfx's slang that C++ shares (gfx/shaders/types: the main layout's slots, a frame's and a view's data, the materials,
// draws, lights, sky, ocean, lens, indirect lighting and ui), a module that declares its types and constants once, which
// gfx's shaders import (`import gfx.shaders.types;`); C++ includes the headers (see asset/shaders/shared.h)
module "gfx/shaders/types";

import world.shaders;

#include <gfx/shaders/types/slots.h>
#include <gfx/shaders/types/frame.h>
#include <gfx/shaders/types/view.h>
#include <gfx/shaders/types/materials.h>
#include <gfx/shaders/types/draws.h>
#include <gfx/shaders/types/lights.h>
#include <gfx/shaders/types/sky.h>
#include <gfx/shaders/types/ocean.h>
#include <gfx/shaders/types/lens.h>
#include <gfx/shaders/types/gi.h>
#include <gfx/shaders/types/ui.h>
