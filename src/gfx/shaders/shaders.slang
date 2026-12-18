module speedo;

// the main layout's shaders, in parts by area, each a file of this module (`implementing speedo`): a part may use what
// any other declares, and what the modules imported here make public (asset's, world's and gfx's: what C++ shares and the
// functions other layouts use too). macros don't cross a module's files: a part includes those it uses (bindings.h)

import asset.shaders;
import world.shaders;
import gfx.shaders.types;
import gfx.shaders.shared;
import gfx.shaders.bvh;

__include interfaces;

__include bindings;
__include common;
__include debug;
__include packing;
__include vertex;
__include texturing;
__include ibl;
__include brdf;
__include shading;
__include shadows;
__include lights;
__include transmission;
__include caustics;
__include scatter;
__include fragment;
__include tonemap;
__include composite;
__include aerialperspective;
__include fogvolume;
__include clouds;
__include ocean;
__include oceanreference;
__include uiblur;
__include cull;
__include bvhtrace;
__include gi;
__include giworld;
__include tracedshadows;
__include traced;
__include ginear;
__include emitters;
__include upscale;
__include lens;
__include dof;
__include motionblur;
