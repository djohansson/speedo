#pragma once

// the main layout's ray query switches, which the parts of shaders.slang that test them include (through bindings.h, or
// bindings.slang alone, which declares the fields bindings.h names); slang only

// whether the shaders' rays query the device's structures rather than traverse gfx's BVHs (gfx::Scene compiles them with
// it where DeviceLimits::rayQuery): how a ray is traced, in bvhtrace.slang, never whether a feature is there; and the ray
// queries' watch, a diagnostic (SPEEDO_RAY_QUERY_WATCH=1, see gfx/rayquerywatch.h and SHADER_TYPES_RAY_QUERY_WATCH_*)
#ifndef HARDWARE_RAY_QUERY
#define HARDWARE_RAY_QUERY 0
#endif
#ifndef HARDWARE_RAY_QUERY_WATCH
#define HARDWARE_RAY_QUERY_WATCH 0
#endif
