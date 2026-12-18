#pragma once

// what C++ and Slang share (world's sea.h and air.h, asset's vertex.h, gfx's shaders/types): the macros that declare a
// struct's fields alike in both. the lowest library's with slang (asset's), which world's and gfx's shaders include by its
// path from the sources' root (src, an include path of C++'s and of every slang compile: gfx::ShaderLoader::IncludePaths,
// CMake's slangc commands)

#ifdef __cplusplus
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	include <cstdint>
#	include <climits>
#endif
#else
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	include <stdint.h>
#	include <limits.h>
#endif
#endif

// the scalars are FLOAT1, UINT1 and INT1, not FLOAT, UINT and INT: windows.h writes its typedefs of those names as
// `UINT (CALLBACK *YIELDPROC)(...)`, which a function like macro of the same name rewrites
//
// a struct a buffer holds pads explicitly where std430 would (a field after a FLOAT3 or a smaller one before a 16 byte
// aligned one, and the tail up to the struct's alignment), with padding fields: slang lays out every buffer of Metal's
// packed (each value at its scalar's alignment, a struct's size not rounded up), Vulkan's std430, and the C++ side as
// std430 by its alignas, so the backends read the same bytes only where the two agree. the shader compiler checks every
// buffer of every layout it compiles (gfx/shadercompiler.cpp, CheckPackedLayout)
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	define FLOAT4X4(name) float name[4][4]
#	define FLOAT4_ARRAY(name, count) float name[count][4]
#	define FLOAT4(name) float name[4]
#	define FLOAT3(name) float name[3]
#	define FLOAT2(name) float name[2]
#	define FLOAT1(name) float name
#	define UINT1(name) uint32_t name
#	define UINT2(name) uint32_t name[2]
#	define UINT3(name) uint32_t name[3]
#	define UINT4(name) uint32_t name[4]
#	define INT1(name) int32_t name
#	define INT2(name) int32_t name[2]
#	define INT3(name) int32_t name[3]
#	define INT4(name) int32_t name[4]
#else
#	define alignas(x)
#	define FLT_MAX 3.402823466e+38
#	define FLT_MIN 1.175494351e-38
#	define DBL_MAX 1.7976931348623158e+308
#	define DBL_MIN 2.2250738585072014e-308
#	define FLOAT4X4(name) float4x4 name
#	define FLOAT4_ARRAY(name, count) float4 name[count]
#	define FLOAT4(name) float4 name
#	define FLOAT3(name) float3 name
#	define FLOAT2(name) float2 name
#	define FLOAT1(name) float name
#	define UINT1(name) uint name
#	define UINT2(name) uint2 name
#	define UINT3(name) uint3 name
#	define UINT4(name) uint4 name
#	define INT1(name) int name
#	define INT2(name) int2 name
#	define INT3(name) int3 name
#	define INT4(name) int4 name
#endif
