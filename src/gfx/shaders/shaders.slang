module speedo;

__include interfaces;

// the main layout's shaders, in parts by area, included into one translation unit: a part may use what any other
// declares. what C++ shares, the modules of asset's, world's and gfx's shared headers, imported (shared.h for its
// macros alone)

import asset.shaders;
import world.shaders;
import gfx.shaders.types;

#include <asset/shaders/shared.h>

// whether the shaders' rays query the device's structures rather than traverse gfx's BVHs (gfx::Scene compiles them with
// it where DeviceLimits::rayQuery): how a ray is traced, in bvhtrace.slang, never whether a feature is there; and the ray
// queries' watch, a diagnostic (SPEEDO_RAY_QUERY_WATCH=1, see gfx/rayquerywatch.h and SHADER_TYPES_RAY_QUERY_WATCH_*)
#ifndef HARDWARE_RAY_QUERY
#define HARDWARE_RAY_QUERY 0
#endif
#ifndef HARDWARE_RAY_QUERY_WATCH
#define HARDWARE_RAY_QUERY_WATCH 0
#endif

#include <gfx/shaders/clip.h>
#include <gfx/shaders/sky.h>

#include "bindings.slang"
#include "common.slang"
#include "debug.slang"
#include "packing.slang"
#include "vertex.slang"
#include "texturing.slang"
#include "ibl.slang"
#include "brdf.slang"
#include "shading.slang"
#include "shadows.slang"
#include "lights.slang"
#include "transmission.slang"
#include "caustics.slang"
#include "scatter.slang"
#include "fragment.slang"
#include "tonemap.slang"
#include "composite.slang"
#include "aerialperspective.slang"
#include "fogvolume.slang"
#include <world/shaders/noise.h>
#include "clouds.slang"
#include <gfx/shaders/ocean.h>
#include "ocean.slang"
#include "oceanreference.slang"
#include "uiblur.slang"
#include "cull.slang"
#include "bvh.slang"
#include "bvhtrace.slang"
#include "gi.slang"
#include "tracedshadows.slang"
#include "traced.slang"
#include "ginear.slang"
#include "emitters.slang"
#include "upscale.slang"
#include "lens.slang"
#include "dof.slang"
#include "motionblur.slang"
