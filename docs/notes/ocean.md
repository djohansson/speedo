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
- **Tiles.** A cascade's patch still repeats every size. The eye follows a line of its repeats toward the horizon, which
  averages the sea along the line into a profile across it that repeats as the patch does: lines toward the vanishing point.
  A blend of a fixed few copies keeps such lines (a copy half the size over halves their spacing), so each cascade is tiled
  stochastically (Heitz and Neyret 2018, Mikkelsen 2022): a lattice of equilateral triangles whose edges are the size, each
  lattice point an offset into the patch of its own (by hash and cascade), and each place the blend of its triangle's three
  corners' copies (`OceanTilesAt`). A corner's weight is (1 - (d / reach)^2)^3 at a distance d under its reach, 0.8 of an
  edge: past the farthest a place is from its nearest corner, short of its triangle's opposite edge, so the weights are
  smooth across the edges to their second derivatives. Divided by their squares' sum's root, they blend independent seas of
  one spectrum, so the waves' heights, slopes and whitecaps keep their statistics (the linear waves are Gaussian); a line's
  repeats are copies at unrelated offsets, and its average flattens. The vertex blends the displacements; the shading
  blends the means and takes the weights' gradients into the derivatives (`OceanTileSlopes`), and the variances by the
  weights squared. A copy out of its corner's reach isn't sampled, but in the vertex stage, where the branch costs more.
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
- **Images.** The storage image slots (`gRWTextures`) are nearly all taken, so `ComputeOceanColumns` writes each cascade's three images'
  texels as half floats into buffers (`gOceanImages`). The Ocean Images pass copies them into the images
  (`SHADER_TYPES_OCEAN_DISPLACEMENT_TEXTURE` and after) and makes their mips. The displacement has two images by the
  frame's parity, the last frame's kept for the motion vectors. The slopes' moments are kept besides the slopes, and the
  displacement's w is its divergence squared, so the mips average them into the slopes' and the divergence's variances.

## The surface

The sea is drawn where the model's ground plane would be (`ModelGround::kOcean`: the model gets no ground triangles, only an
"Ocean" material, its last, `Model::GetOceanMaterial`), at the model's floor (`ModelDesc::floor`) as the sea level. It has
no vertex or index buffer: a vertex is made from its index (`OceanPlaceVertex`), by the vertex stage and by the visibility
buffer's shading alike.

- **The clipmap.** About each view's eye, levels of `SHADER_TYPES_OCEAN_GRID_SIZE` quads each way, each twice as coarse as
  the one inside it. The finest spacing goes by the eye's height over the sea (`ocean::FinestSpacing`: a share of it, at
  least the finest cascade's texel and a power of two times it), so the nearest quads are about as large on the screen from
  any height, and as the eye climbs the grid goes to the next spacing whole. The levels reach past the horizon's distance
  (`ocean::LevelCount`), where the crests over it show. Each level is centered on an even cell of its spacing, so it moves by
  twice its spacing; over its outer quarter its odd grid points go toward the even ones under them (`OceanMorph`,
  `OceanSnap`), which are the next coarser level's, so the levels meet without cracks and nothing swims.
- **Draws.** Two, without an index buffer, each with a draw record of its own after the lists' (flagged
  `SHADER_TYPES_DRAW_FLAG_OCEAN`, its `firstIndex` its first level): the finest level's whole grid, and the rings, an
  instance a level, each with its middle left out (`OceanLevelQuad`). The visibility buffer's primitive is the triangle and
  its instance the ring. The pre-pass's first phase draws them, never culled and seen from either side; without the
  visibility buffer the main pass draws them again and shades them. They are marked as what moves.
- **A vertex.** Each cascade's displacement is sampled at the mip whose texels are the vertex's spacing (the next level's at
  a level's edge), so the waves a level's grid can't hold average out, continuously across the levels. The vertex is curved
  onto the planet about the world's origin (`OceanDrop`), so the sea's horizon meets the sky's. Its motion is the last
  frame's displacement at the same place (the images of the other parity).
- **Shading.** `texCoord01` carries the undisplaced place (m). The shading's normal is every cascade's slopes and the
  displacement's derivatives over the pixel's footprint there (`OceanPixelAt`, where `MaterialData::ocean` is set), not the
  vertex's; the displaced surface's, tilted by the planet's curve. Where a footprint is under a cascade's texel, the
  bilinear filter's kinks at the texels' edges would show (the foam's edges straight and cornered, the glints' creases), so
  from half a texel down the slopes and derivatives are Catmull-Rom's bicubic of the finest mip (`OceanCatmullRom`). The
  material is a dielectric of water's index of refraction, its base color the water's (below, as the vertex color), lit as
  any surface, its roughness the pixel's own (below).
- **The lobe** (Bruneton et al. 2010): what a pixel doesn't resolve is its roughness, so the waves are geometry near, normals
  farther and a rough mirror toward the horizon, with no seam. Its slopes' covariance (along x and z, and across) is each
  cascade's the footprint averages away (the moments' mean squares and product of the slopes less the mean slopes', filtered
  as the slopes are; under a texel that difference is the spread of the texel's corners, not the footprint's, so it is scaled
  by the footprint's size in texels squared, as a smooth field's variance over it goes) and the waves' shorter than the
  finest cascade's: Elfouhaily et al. 1997's short waves past the finest band, integrated on the cpu by the wind
  (`ocean::UnresolvedSlopeVariance`), along the wind and across it by their spreading function (`OceanData::surface`'s z the
  variance both ways, w how much more of it is along the wind). JONSWAP's tail, which the cascades end on, is too thin there
  to meet Cox and Munk's measured slopes, the more so the stronger the wind; Elfouhaily's short waves were made to meet them,
  and a swell has none. Each principal direction's variance makes Beckmann's alpha, taken as GGX's, held as
  KHR_materials_anisotropy holds a stretched lobe (`OceanLobe`: the roughness across, the strength that stretches it along
  the larger variance), so the sun's glitter stretches along the wind as Cox and Munk's did. Far off, a rough sea reflects
  less of the sky at grazing angles than a mirror (the facets it shows face the eye, at steeper angles, and mask each other),
  as Bruneton's mean Fresnel has it, so the far sea is darker than the sky over it; the sun's glitter widens toward the eye.
- **Under the sky.** Below the horizon the sky's environment is the sea's (docs/notes/sky.md, "The sea under it"): the
  sky mirrored by the mean reflectance of a sea of the whole slope variance (`ocean::SlopeVariance`: the spectrum's,
  integrated on the cpu as the cascades hold it, and the shorter waves'), and the water's light. So what reflects or
  scatters light from below sees the sea, the sea's own lobe and its rays that leave downward included.
- **The water's light.** The light the water scatters back up from under the surface is its base color, under the
  specular's share (`ocean::WaterColor`): its remote sensing reflectance (the radiance it sends up over the irradiance on
  the sea) times pi: under the surface by pure water's and the particles' backscattering over the absorption and
  backscattering, apart, as Lee et al. 2011 keep them, its coefficients fitted to the checks' Monte Carlo of it (Gordon et
  al. 1988's single polynomial of their sum misses the clearest waters, where pure water's backscattering leads), and out
  through a flat surface of seawater's index. The absorption and scattering are its type's, Jerlov's (Solonenko and
  Mobley 2015, every 25 nm), the backscattering half of pure water's scattering and Petzold's average share of the
  particles'; the reflectance is made linear sRGB under D65 by the CIE 1931 observer, folded into a weight a wavelength. A
  type fixes the absorption and scattering but not the backscattering, which depends on the particles' phase function;
  Petzold's is the forward phase the plan's single scattering takes. That is the light of a deep sea seen straight down
  with the sun overhead. At other angles, under each punctual light (`OceanWaterAngles`), pure water's and the
  particles' single scattering (their phase functions at the angle between the light's and the eye's ways under the
  surface, over the attenuation the light seen at an angle goes by, a + bb + 0.3 (b - bb): `ocean::WaterLightOf`) and the
  rest of the light, which takes what the fit leaves at the sun overhead, are both slanted as single scattering is (over
  the sum of those ways' cosines), times what Fresnel's lets in at the light's angle; per color, as the color weighs the
  wavelengths (`OceanData::waterPure`, `waterParticles`). The light goes in through the mean surface (the planet's normal
  at the sea level) and out through the facet toward the eye (`OceanWaterLight`): the water is lit as a whole, as
  Bruneton et al. 2010 light it, not through each facet's plane, so the waves' sides away from the light keep their color
  (the traced shadows take the sea as lit from behind, as they do diffuse transmission, and trace those sides).
  It holds the clear waters to the checks' Monte Carlo; in turbid ones the light scattered many times leans toward the
  sun, which it leaves out, so it falls short looking toward a low sun. It applies to the water's share of the diffuse
  (`Surface::sea`, the foam's apart). The sky's light takes its mean over a sky alike in every direction, weighted by the
  directions' cosines (`OceanWaterSky`): linear in the two coefficients, it is three functions of the eye's way's cosine
  under the surface alone, tabulated by quadrature (`kOceanWaterSky`), which the sky's irradiance takes for the water in
  place of its color straight down. The sea rays see still take its light straight down.
- **Whitecaps** (Dupuy and Bruneton 2012): the surface is foam where its Jacobian is under a threshold
  (`OceanData::whitecapThreshold`), which the cpu finds so that whitecaps cover the share of the sea Monahan and
  O'Muircheartaigh 1980 measured by the wind (3.84e-6 U^3.41, a fraction), times the Foam setting
  (`ocean::WhitecapThreshold`). A pixel's share (`OceanWhitecaps`) is of the Jacobian its filtered derivatives make plus a
  sea of the divergence's variance its footprint averages away (the displacement's w through the mips, less the filtered
  divergence squared, scaled under a texel as the lobe's). That sea's derivatives are taken as Gaussian and alike every way:
  its Jacobian is (1 + X/2)^2 - E, X the divergence, normal, and E the rest of the second order, exponential and independent
  of X, whose share under a threshold has a closed form (`OceanWhitecapShares`); the cpu's threshold is found on that sea, of
  the divergence variance the cascades resolve (the choppiness squared times their slope variance). The shares are of the
  surface as the waves move it, each part by its Jacobian, which is what a view from above sees and photographs of the sea
  measure: whitecaps sit where the surface is squeezed, so their share of the unmoved surface is larger. Near, the surface is
  foam or not; far off, a pixel's share is the sea's, the same from any height. Foam is lit as a rough diffuse surface of
  albedo 0.4, flat across the visible (Dierssen 2019's measured whitecaps), with no specular. It lasts only while the surface
  is squeezed: no trails yet.

## Settings

The Environment window's Ocean section, the `SPEEDO_OCEAN_*` variables and Copy Scene (`Scene::Settings::oceanWindSpeed` and
the rest, `ocean::Waves`; `Scene::Settings::oceanWater`).

- **Ocean** loads the installed model again on the ocean, or off on the ground plane (`Scene::LoadModelAgain`'s ground), the
  views kept; where the scene starts or stops reaching the horizon (from no ground), `Views::SetScene` gives the kept
  perspective views no far plane, or one past the bounds from where they are.
- **Beaufort**: the force of the wind's speed (`ocean::BeaufortOf`, WMO's bands). Picking one sets the wind to the force's
  mean (the Met Office's table) and the fetch to where that wind's sea has the table's probable wave height as its
  significant height (`ocean::BeaufortFetch`, bisected on the analytic JONSWAP's), or to the fully developed sea's fetch
  where it can't reach it (the lightest winds: the table's ripples there are more than a wind sea of that speed makes).
  The swell is left as it is: it comes from elsewhere.
- **Time**: the waves' time is the scene's (`Scene::GetOceanTime`). `Settings::oceanTime` asks for a time, which the next
  frame takes (`SPEEDO_OCEAN_TIME`, written by Copy Scene to the millisecond, and the section's Time, to scrub through the
  waves while the time stands still); NaN asks for none, so a pose without it leaves the time going.
- **Foam**: the whitecaps' coverage as a multiple of Monahan's (0 none, 1 theirs).
- **Water**: the water's type (`ocean::kWaterTypes`, Jerlov's), whose light the sea gives back (above). Their coastal 3C
  and 5C are left out: Solonenko and Mobley's red rows for them repeat their ultraviolet's, and the absorption there is
  lost.

## Checks

assettest's `ocean` check runs the kernels on the cpu:
- the inverse FFT against a direct DFT;
- the default wind's sea's and a swell's significant heights over the cascades against their spectra's;
- one wave's surface, made as the gpu makes it, against its closed form, a day apart;
- the Beaufort presets: each force's sea over the cascades against the table's probable height (or under it, fully
  developed), and each force's winds at its band's edges;
- the lobe's slope variance (the cascades' and the shorter waves') against Cox and Munk's mean square slope at the presets of
  5, 10 and 15 m/s, both ways together, along the wind and across it, each within a quarter, and the cpu's integral of the spectrum's against the cascades' (the default sea, a
  swell over shallow water) within 3%;
- the whitecaps' threshold at the presets of forces 3, 5 and 7: the share of the sea's area (each place's by its Jacobian)
  whose Jacobian is under it, the cascades' derivatives sampled as a Gaussian of the covariance their amplitudes make,
  against Monahan's coverage within 15%;
- the water's light: a Monte Carlo of a deep sea under a flat surface, the sun overhead (pure water's phase function and
  Fournier and Forand's of Petzold's backscattering share for the particles, tabulated: it integrates to 1 with that share;
  Fresnel's surface both ways; local estimates toward each view, within 5 degrees of the particles' forward peak its mean
  over that cone, which keeps the estimate's variance finite), against the fitted reflectance where pure water's
  backscattering leads, where the particles' does and in the default type's blue, within 4%; and, the sun 60 degrees from
  overhead, against the light by angle (`OceanWaterAngles`, the shader's own) in the clearest water's blue, seen straight
  down, toward the sun, away from it and across, within 4%;
- the water's light under a sky alike in every direction: the shader's table (`OceanWaterSkyAt`) against the light by
  angle's mean over the sky by quadrature, at the table's cosines and halfway between, each part's error times the largest
  coefficient a water type gives it within 0.5% of the rest;
- the cascades' tiles: their weights none under 0 and their squares summing to 1, and each weight's gradient against
  central differences, at places up to a hundred sizes out, on a triangle's edge and by a lattice point, for each cascade,
  within 0.5% of one over the size;
- the water's color: the default type's against its reflectance made linear sRGB with the CIE's tables at 1 nm (that the
  folded weights make a flat spectrum white is checked when compiling);
- the clipmap's levels about several eyes: each ring covers its grid around the level inside it, the inner level's edge lands
  whole on the ring's hole's edge's grid points, and those are the ring's own, unmoved.
