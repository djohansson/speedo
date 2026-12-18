module speedo;

__include types;

// the main layout's shaders, in parts by area, included into one translation unit (so the declarations of types/ and
// asset's vertices exist once): a part may use what any other declares

#include <asset/shaders/vertex.h>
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
