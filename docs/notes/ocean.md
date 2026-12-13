# The ocean

An open sea in place of the ground plane ([plan](../ocean-plan.md)): what is built of it so far.

## The simulation

The waves are random but deterministic: the same settings and the same time give the same sea. They are Tessendorf's FFT
synthesis over spectra from oceanography, as Horvath ("Empirical Directional Wave Spectra for Computer Graphics", 2015) lays
them out. `gfx/ocean.h` holds the settings and what the gpu gets of them (`OceanData`). `shaders/ocean.h` holds the pure
functions, which both the gpu's kernels (`ocean.slang`) and the cpu's checks (`src/tools/oceankernels.slang`) call.

- **Cascades.** Four square patches of 256 texels each way (`ocean::kCascadeSizes`), each holding a band of wave numbers
  (`OceanData::bandLow`, `bandHigh`). A band ends 6 of the finer cascade's steps up, where its coarse steps would draw its
  longest waves poorly. The finest goes up to its Nyquist frequency; the waves shorter than that are left to the shading's
  slope variance. No size is a multiple of another, so their repeats don't line up.
- **The spectrum.** The wind's sea is JONSWAP: its alpha and peak come from the wind 10 m over the sea and the fetch
  (Hasselmann et al.), capped where the sea is fully developed. It is spread over directions by Donelan-Banner's sech².
  The swell is a JONSWAP of its own: its alpha is found from its significant height by integrating it numerically
  (`ocean::JonswapVariance`). It is spread by cos^2s of half the angle, with s narrowing toward the peak (Mitsuyasu) and
  normalized through log-gamma. A depth scales both by TMA's factor and slows their dispersion, which includes surface tension.
  In k-space the variance density is S(ω) D(θ) (dω/dk) / k.
- **Amplitudes.** A texel's initial amplitude h0 is complex normal (pcg3d on the texel and cascade, then Box-Muller), its
  mean square S dk² / 2. `ComputeOceanSpectrum` writes each texel's h0 and its mirror's conjugate, and runs only when the
  spectrum's parameters change (the renderer compares the first seven vectors of `OceanData`).
- **Time.** Each wave's angular frequency is rounded to a whole multiple of 2π over 2^16 s, so the sea repeats over that
  period and a phase stays exact however long it runs. The cpu passes the time as whole steps of 1/16 s, modulo 2^20, plus
  what is left of one (`ocean::SetTime`); `OceanPhase` multiplies the steps in integers. The time is the scene's
  (`Scene::UpdateSky`): it stands still when the time of day does.
- **Fields.** `OceanEvolve` turns h0 forward and its mirror back. It forms eight real fields from the height: the height, the
  horizontal displacement λ i k/|k| h (toward the crests, as a Gerstner wave's), the height's slopes and the displacement's
  three derivatives. It packs them two to a complex field (a + ib, with a and b Hermitian), so four inverse FFTs make all
  eight.
- **The FFT.** Stockham's radix 2 (`OceanButterfly`, as Govindaraju et al. lay it out), in group shared memory: `ComputeOceanRows`
  runs a group per row and cascade, `ComputeOceanColumns` a group per column and cascade. The spectrum is centered, so the
  results take (-1)^(x+y) (`OceanResolve`).
- **Foam.** Where the surface folds (its Jacobian under a threshold) foam is made. What was there fades by 1/e over its life
  in the sea's time. The texel is a point of the water, so the foam is kept per texel in `gOceanFoam`, read and written by
  the same thread.
- **Images.** The storage image slots (`gRWTextures`) are nearly all taken, so `ComputeOceanColumns` writes each cascade's three images'
  texels as half floats into buffers (`gOceanImages`). The Ocean Images pass copies them into the images
  (`SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE` and after) and makes their mips. The displacement has two images by the
  frame's parity, the last frame's kept for the motion vectors. The slopes' moments are kept besides the slopes, so the
  mips average them into the slopes' variance.

## Checks

assettest's `ocean` check runs the kernels on the cpu:
- the inverse FFT against a direct DFT;
- the default wind's sea's and a swell's significant heights over the cascades against their spectra's;
- one wave's surface, made as the gpu makes it, against its closed form, a day apart.
