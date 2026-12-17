// the math of world's slang compiled to C++ (sea.generated.cpp, built with SLANG_LLVM: slang's prelude then declares these
// rather than calling the platform's libm), core's (core/math.h), correctly rounded, so that what world's kernels compute is
// the same to the bit on every platform. the rest IEEE 754 rounds exactly, anywhere: std::'s. those the kernels don't call
// are left out (sinh and the inverse hyperbolics, frexp, modf, remainder: LLVM libc's float sinh is there to add)

#include <core/math.h>

#include <cmath>

//NOLINTBEGIN(readability-identifier-naming): slang's names
extern "C"
{
float F32_ceil(float f) { return std::ceil(f); }
float F32_floor(float f) { return std::floor(f); }
float F32_round(float f) { return std::round(f); }
float F32_trunc(float f) { return std::trunc(f); }
float F32_abs(float f) { return std::fabs(f); }
float F32_sqrt(float f) { return std::sqrt(f); }
bool F32_isnan(float f) { return std::isnan(f); }
bool F32_isfinite(float f) { return std::isfinite(f); }
bool F32_isinf(float f) { return std::isinf(f); }
float F32_fmod(float a, float b) { return std::fmod(a, b); }
float F32_sin(float f) { return core::Sin(f); }
float F32_cos(float f) { return core::Cos(f); }
float F32_tan(float f) { return core::Tan(f); }
float F32_asin(float f) { return core::Asin(f); }
float F32_acos(float f) { return core::Acos(f); }
float F32_atan(float f) { return core::Atan(f); }
float F32_atan2(float a, float b) { return core::Atan2(a, b); }
float F32_cosh(float f) { return core::Cosh(f); }
float F32_tanh(float f) { return core::Tanh(f); }
float F32_exp(float f) { return core::Exp(f); }
float F32_exp2(float f) { return core::Exp2(f); }
float F32_log(float f) { return core::Log(f); }
float F32_log2(float f) { return core::Log2(f); }
float F32_log10(float f) { return core::Log10(f); }
float F32_pow(float a, float b) { return core::Pow(a, b); }
}
//NOLINTEND(readability-identifier-naming)
