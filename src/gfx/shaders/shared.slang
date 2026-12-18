// gfx's slang that more than one layout or tool uses, pure functions with no bindings: a vertex's clip space (clip.h), a
// color's luminance (color.h), the environment's spherical harmonics (harmonics.h), sampling's steps and noise
// (sampling.h), the sky (sky.h), the ocean's look (ocean.h); a module that declares them once, which the layouts and the
// tools' kernels import (`import gfx.shaders.shared;`)
module "gfx/shaders/shared";

import asset.shaders;
import world.shaders;
import gfx.shaders.types;

#include <gfx/shaders/clip.h>
#include <gfx/shaders/color.h>
#include <gfx/shaders/harmonics.h>
#include <gfx/shaders/sampling.h>
#include <gfx/shaders/sky.h>
#include <gfx/shaders/ocean.h>
