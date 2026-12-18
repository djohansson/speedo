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
#	define FLOAT4X4(name) public float4x4 name
#	define FLOAT4_ARRAY(name, count) public float4 name[count]
#	define FLOAT4(name) public float4 name
#	define FLOAT3(name) public float3 name
#	define FLOAT2(name) public float2 name
#	define FLOAT1(name) public float name
#	define UINT1(name) public uint name
#	define UINT2(name) public uint2 name
#	define UINT3(name) public uint3 name
#	define UINT4(name) public uint4 name
#	define INT1(name) public int name
#	define INT2(name) public int2 name
#	define INT3(name) public int3 name
#	define INT4(name) public int4 name
#endif

// a constant both share, SHADER_CONSTANT(SHADER_TYPES_X, 4u): C++'s an inline constexpr of its value's own type (as the
// literal a #define gave), slang's a public constant of the module that includes the header (asset/shaders.slang,
// world/shaders.slang, gfx/shaders/types.slang), which its importers see, as no macro is seen across an import (its
// type the literal's: 32 bits, a float without a suffix too; none used before it is defined). and what slang's importers
// see of a type: its fields are public by their macros above, the type and a field of a struct's type by SHADER_PUBLIC
// (nothing in C++)
#if !defined(SHADERTYPES_H_GPU_TARGET)
#	define SHADER_CONSTANT(name, value) inline constexpr auto name = value
#	define SHADER_PUBLIC
#else
#	define SHADER_CONSTANT(name, value) public static const let name = value
#	define SHADER_PUBLIC public
#endif
