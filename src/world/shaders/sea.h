#pragma once

//NOLINTBEGIN(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)

#include <asset/shaders/shared.h>

#ifdef __cplusplus
extern "C"
{
#endif

// the sea's waves (docs/ocean-plan.md; see waves.h): SHADER_TYPES_OCEAN_CASCADE_COUNT cascades, square patches
// of the sea SHADER_TYPES_OCEAN_SIZE texels each way, each holding the waves of a band of wave numbers, made by inverse FFTs
// of SHADER_TYPES_OCEAN_FIELD_COUNT complex fields (pairs of the real ones the surface is made of, see OceanEvolve). the gpu
// makes them each frame (gfx's ocean.slang)
SHADER_CONSTANT(SHADER_TYPES_OCEAN_CASCADE_COUNT, 4u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_SIZE, 256u);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_FIELD_COUNT, 4u);
// the period the sea repeats over (s), 2^16: its waves' frequencies are whole multiples of its own, so that their phases
// stay exact however long the sea runs (see OceanPhase); its time is given in SHADER_TYPES_OCEAN_TIME_STEPS steps of the
// period, 2^20 (OceanWaves::timeSteps), and what is left of one
SHADER_CONSTANT(SHADER_TYPES_OCEAN_PERIOD, 65536.0);
SHADER_CONSTANT(SHADER_TYPES_OCEAN_TIME_STEPS, 1048576u);

// the waves (see waves.h): their spectrum (the first seven: what the cascades' initial amplitudes are made of, see
// OceanInitial), their time and their choppiness: OceanData's first
SHADER_PUBLIC struct OceanWaves
{
	// per cascade: its patch's size (m: the sea repeats by it along x and z), and the band of wave numbers it holds (rad/m: from
	// bandLow up to bandHigh): the bands join, the coarsest's from 0, the finest's up to its texels' Nyquist frequency
	alignas(16) FLOAT4(cascadeSizes);
	alignas(16) FLOAT4(bandLow);
	alignas(16) FLOAT4(bandHigh);
	// the wind's sea (JONSWAP, spread by Donelan-Banner's, see OceanSpectrum): xy toward where the wind blows (a unit vector along
	// the world's x and z), z its speed 10 m over the sea (m/s), w the fetch (m: how far it has blown over the sea); windSpectrum:
	// x its energy (JONSWAP's alpha, 0: none), y its peak's angular frequency (rad/s), z its peak's enhancement (gamma), w the
	// water's depth (m; 0: deep, bottomless), which shapes the swell's too
	alignas(16) FLOAT4(wind);
	alignas(16) FLOAT4(windSpectrum);
	// the swell (the waves of a storm far away: a JONSWAP of its own by its height and period, spread by cos^2s, see
	// OceanSwellSpread): xy toward where it travels, z its alpha (0: none), w its peak's angular frequency; swellShape: x its
	// gamma, y its spread's s at the peak (the more, the narrower); and its z the wind's sea's chop (how many times JONSWAP's
	// energy its short waves hold, see OceanChop, ocean::Waves::chop), w unused
	alignas(16) FLOAT4(swell);
	alignas(16) FLOAT4(swellShape);
	// the time (see OceanPhase): its whole steps of SHADER_TYPES_OCEAN_PERIOD (0 to SHADER_TYPES_OCEAN_TIME_STEPS - 1) and what
	// is left of a step as a share of the period
	alignas(4) UINT1(timeSteps);
	alignas(4) FLOAT1(timeRest);
	// how far the horizontal displacement goes (Tessendorf's lambda: the crests sharpen, the troughs widen)
	alignas(4) FLOAT1(choppiness);
	alignas(4) UINT1(padding0); // to the struct's alignment, explicit (see asset/shaders/shared.h)
};

#ifdef __cplusplus
}
#endif

//NOLINTEND(readability-magic-numbers, modernize-avoid-c-arrays, readability-uppercase-literal-suffix)
