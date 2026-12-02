module speedo;

__include types;

// the main layout's shaders, in parts by area, included into one translation unit (so capi.h's declarations exist
// once): a part may use what any other declares

#include "capi.h"
#include "clip.h"
#include "sky.h"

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
