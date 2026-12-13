#pragma once

#include <gfx/shaders/capi.h>

#include <core/std_extra.h>

#include <array>
#include <cstdint>
#include <span>
#include <vector>

// the ocean's simulation (shaders/ocean.h) runs on the cpu (src/tools/oceankernels.slang, compiled to c++), behind an
// interface of plain types, as the environment kernels' (see environmentkernelsbridge.h): slang's prelude declares many
// names globally
namespace oceankernels::bridge
{

using Complex = std::array<float, 2>;

// calls body(index) for each index below count, on several threads (the other side's core::TaskExecutor::ForEach)
using ForEach = core::std_extra::function_ref<void(uint32_t count, core::std_extra::function_ref<void(uint32_t index)> body)>;

// the cascades' mean square amplitudes (OceanAmplitude2) per texel, the cascades one after the other, SHADER_TYPES_OCEAN_SIZE
// each way
[[nodiscard]] std::vector<float> Amplitudes(const OceanData& ocean, ForEach forEach);
// rows of size complex numbers each (a power of 2, at most SHADER_TYPES_OCEAN_SIZE), inverse transformed in place as the gpu's
// stages do (OceanButterfly): x_j = sum of X_k e^(2 pi i jk / size)
void Transform(std::span<Complex> rows, uint32_t size);

// a texel of a surface (OceanSurface): its displacement (x, up, z), its height's slopes (x, z), and its horizontal
// displacement's derivatives (xx, zz, xz) and their Jacobian
struct SurfaceTexel
{
	std::array<float, 3> displacement{};
	std::array<float, 2> slope{};
	std::array<float, 3> derivatives{};
	float jacobian = 0.0F;
};
// the surface of the first cascade's patch, size texels each way (a power of 2, at most 16), at the ocean's time, from its
// texels' initial amplitudes and their mirrors' conjugates (gOceanSpectrum's), as the gpu's passes make it
[[nodiscard]] std::vector<SurfaceTexel> Surface(const OceanData& ocean, std::span<const std::array<float, 4>> spectrum, uint32_t size);

} // namespace oceankernels::bridge
