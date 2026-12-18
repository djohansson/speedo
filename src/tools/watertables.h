#pragma once

#include <core/std_extra.h>

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

// the tables of the diffuse light under the sea (gfx::ocean's kDiffuseScattered and kDiffuseSeen, oceandiffuse.h), made by
// the water's Monte Carlo (watercarlo.h): assettest --water-tables writes them, and its check holds them to a fresh run
namespace watertables
{

// calls body(index) for each index below count, on several threads
using ForEach = core::std_extra::function_ref<void(uint32_t count, core::std_extra::function_ref<void(uint32_t index)> body)>;

// a water type's tables as gfx::ocean lays them out (DiffuseIndex), and each value's standard error by its chunks' spread
struct Tables
{
	std::vector<double> scattered;
	std::vector<double> seen;
	std::vector<double> scatteredError;
	std::vector<double> seenError;
};

// a water type's (an index of gfx::ocean::kWaterTypes): chunkCount chunks of chunkPhotonCount photons each a wavelength and a
// source (the sun overhead, the sky). each scattering adds its light toward each direction to the depths about it (a tent
// over the two between which it is, by its area: what a depth holds is the tent's mean, taken back to the depth's own where
// the light falls, by its slope there as an exponential's); the way's light is the scattered light's along it (between the
// depths as an exponential, past the deepest as its last), less the water's over the way to it, each wavelength's own,
// before they are summed to rgb
[[nodiscard]] Tables Make(size_t water, uint32_t chunkCount, size_t chunkPhotonCount, ForEach forEach);
// oceandiffuse.h's text: each type's tables (in kWaterTypes' order) as floats, made as made says
[[nodiscard]] std::string Header(std::span<const Tables> tables, std::string_view made);

} // namespace watertables
