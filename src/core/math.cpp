#include <core/math.h>//NOLINT(modernize-deprecated-headers)

// LLVM libc's math functions (the llvm-libc-math port: libc/shared/math, header only), each function's header alone (the
// whole of shared/math.h is 1086 headers). configured as the toolchain's flags have it: no errno, no floating point
// exception flags (nothing reads them), round to nearest only (nothing sets another mode; it saves the query each call).
// not LIBC_MATH_SKIP_ACCURATE_PASS, which is what rounds them correctly
#define LIBC_MATH (LIBC_MATH_NO_ERRNO | LIBC_MATH_NO_EXCEPT | LIBC_MATH_ASSUME_ROUND_NEAREST_ONLY)
#include <shared/math/acos.h>
#include <shared/math/acosf.h>
#include <shared/math/asin.h>
#include <shared/math/asinf.h>
#include <shared/math/atan.h>
#include <shared/math/atan2.h>
#include <shared/math/atan2f.h>
#include <shared/math/atanf.h>
#include <shared/math/cbrt.h>
#include <shared/math/cbrtf.h>
#include <shared/math/cos.h>
#include <shared/math/cosf.h>
#include <shared/math/coshf.h>
#include <shared/math/exp.h>
#include <shared/math/exp2.h>
#include <shared/math/exp2f.h>
#include <shared/math/expf.h>
#include <shared/math/log.h>
#include <shared/math/log10.h>
#include <shared/math/log10f.h>
#include <shared/math/log2.h>
#include <shared/math/log2f.h>
#include <shared/math/logf.h>
#include <shared/math/pow.h>
#include <shared/math/powf.h>
#include <shared/math/sin.h>
#include <shared/math/sinf.h>
#include <shared/math/tan.h>
#include <shared/math/tanf.h>
#include <shared/math/tanhf.h>

namespace core
{

uint32_t RoundUp(uint32_t numToRound, uint32_t multiple)
{
	if (multiple == 0)
		return numToRound;

	auto remainder = numToRound % multiple;
	if (remainder == 0)
		return numToRound;

	return numToRound + multiple - remainder;
}

namespace libc = LIBC_NAMESPACE::shared;

float Sin(float value) noexcept { return libc::sinf(value); }
double Sin(double value) noexcept { return libc::sin(value); }
float Cos(float value) noexcept { return libc::cosf(value); }
double Cos(double value) noexcept { return libc::cos(value); }
float Tan(float value) noexcept { return libc::tanf(value); }
double Tan(double value) noexcept { return libc::tan(value); }
float Asin(float value) noexcept { return libc::asinf(value); }
double Asin(double value) noexcept { return libc::asin(value); }
float Acos(float value) noexcept { return libc::acosf(value); }
double Acos(double value) noexcept { return libc::acos(value); }
float Atan(float value) noexcept { return libc::atanf(value); }
double Atan(double value) noexcept { return libc::atan(value); }
float Atan2(float ordinate, float abscissa) noexcept { return libc::atan2f(ordinate, abscissa); }
double Atan2(double ordinate, double abscissa) noexcept { return libc::atan2(ordinate, abscissa); }
float Exp(float value) noexcept { return libc::expf(value); }
double Exp(double value) noexcept { return libc::exp(value); }
float Exp2(float value) noexcept { return libc::exp2f(value); }
double Exp2(double value) noexcept { return libc::exp2(value); }
float Log2(float value) noexcept { return libc::log2f(value); }
double Log2(double value) noexcept { return libc::log2(value); }
float Log10(float value) noexcept { return libc::log10f(value); }
double Log10(double value) noexcept { return libc::log10(value); }
float Pow(float base, float exponent) noexcept { return libc::powf(base, exponent); }
double Pow(double base, double exponent) noexcept { return libc::pow(base, exponent); }
float Cbrt(float value) noexcept { return libc::cbrtf(value); }
double Cbrt(double value) noexcept { return libc::cbrt(value); }
float Log(float value) noexcept { return libc::logf(value); }
double Log(double value) noexcept { return libc::log(value); }
float Cosh(float value) noexcept { return libc::coshf(value); }
float Tanh(float value) noexcept { return libc::tanhf(value); }

namespace
{

// erfc(x) e^(x^2) for x of 0 and up: below 1.5, e^(x^2) less 2 / sqrt(pi) times erf's series without its e^(-x^2), the sum of
// 2^n x^(2n+1) / (2n+1)!! (30 terms hold it to 1e-15 there); from 1.5, Laplace's continued fraction 1 / (sqrt(pi) (x + (1/2) /
// (x + 1 / (x + (3/2) / ...)))), backward from a depth that holds it to 1e-15 (77 at 1.5, 50 at 2, 27 at 3, 15 at 5)
double ErfcScaledPositive(double value) noexcept
{
	constexpr double kTwoOverRootPi = 1.1283791670955126;
	constexpr double kRootPi = 1.7724538509055160;
	if (value < 1.5)
	{
		double square = value * value;
		double term = value;
		double sum = value;
		for (int termIt = 1; termIt < 30; termIt++)
		{
			term *= 2.0 * square / static_cast<double>((2 * termIt) + 1);
			sum += term;
		}
		return Exp(square) - (kTwoOverRootPi * sum);
	}
	int depth = value < 2.0 ? 80 : (value < 3.0 ? 52 : (value < 5.0 ? 30 : 16));
	double fraction = 0.0;
	for (int termIt = depth; termIt >= 1; termIt--)
		fraction = 0.5 * static_cast<double>(termIt) / (value + fraction);
	return 1.0 / (kRootPi * (value + fraction));
}

} // namespace

double Erfc(double value) noexcept
{
	return value >= 0.0 ? ErfcScaledPositive(value) * Exp(-value * value) : 2.0 - (ErfcScaledPositive(-value) * Exp(-value * value));
}

double ErfcScaled(double value) noexcept
{
	return value >= 0.0 ? ErfcScaledPositive(value) : (2.0 * Exp(value * value)) - ErfcScaledPositive(-value);
}

} // namespace core
